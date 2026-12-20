-- =====================================================================
-- LeadFlow Home v1.0 — P08 RFQ Token Store (DEC-07)
-- PostgreSQL 13+ (uses built-in gen_random_uuid() and sha256()).
-- Zero-cost: run as a local Docker container next to self-hosted n8n.
--
-- Purpose: make supplier RFQ tokens single-use under concurrency and
-- make "consume token + save bid" one atomic step, so a token can never
-- be consumed without its bid being saved (and vice versa).
--
-- Raw tokens are NEVER stored. Only a SHA-256 hash and a 4-character
-- hint (for admin lookup) are kept.
--
-- Safe to re-run: every object uses IF NOT EXISTS / CREATE OR REPLACE.
-- =====================================================================

CREATE SCHEMA IF NOT EXISTS p08;

-- ---------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------

-- One row per RFQ link sent to one supplier for one opportunity.
CREATE TABLE IF NOT EXISTS p08.rfq_tokens (
    token_id        bigserial PRIMARY KEY,
    token_hash      text        NOT NULL UNIQUE,          -- sha256(raw token), hex
    token_hint      text        NOT NULL,                 -- last 4 chars, admin lookup only
    rfq_id          text        NOT NULL,                 -- GHL opportunity ID
    contact_id      text        NOT NULL,                 -- GHL contact ID (never shown publicly)
    supplier_id     text        NOT NULL,                 -- e.g. SUP-001
    supplier_name   text        NOT NULL,
    project_type    text        NOT NULL,
    status          text        NOT NULL DEFAULT 'Open'
                    CHECK (status IN ('Open','Submitted','Revoked')),
    issued_at       timestamptz NOT NULL DEFAULT now(),
    expires_at      timestamptz NOT NULL,
    submitted_at    timestamptz,
    revoked_at      timestamptz,
    revoked_reason  text,
    email_status    text        NOT NULL DEFAULT 'Pending'
                    CHECK (email_status IN ('Pending','Sent','Failed'))
);

-- At most ONE open token per supplier per RFQ (blocks double issuing on re-runs).
CREATE UNIQUE INDEX IF NOT EXISTS rfq_tokens_one_open_per_supplier
    ON p08.rfq_tokens (rfq_id, supplier_id) WHERE status = 'Open';

-- One row per accepted bid. The bid is the system of record;
-- the Google Sheets "Supplier Bids" tab is only a mirror.
CREATE TABLE IF NOT EXISTS p08.supplier_bids (
    bid_id          bigserial PRIMARY KEY,
    token_id        bigint      NOT NULL UNIQUE REFERENCES p08.rfq_tokens(token_id),
    rfq_id          text        NOT NULL,
    contact_id      text        NOT NULL,
    supplier_id     text        NOT NULL,
    supplier_name   text        NOT NULL,
    project_type    text        NOT NULL,
    quoted_price    numeric(12,2) NOT NULL CHECK (quoted_price > 0),
    lead_time_days  integer     NOT NULL CHECK (lead_time_days BETWEEN 0 AND 365),
    submitted_at    timestamptz NOT NULL DEFAULT now(),
    sheet_mirrored_at timestamptz,
    UNIQUE (rfq_id, supplier_id)                          -- one bid per supplier per RFQ
);

-- Per-contact GHL sync bookkeeping. bids_version goes up with every new bid;
-- GHL is up to date when synced_version = bids_version.
CREATE TABLE IF NOT EXISTS p08.contact_sync (
    contact_id      text        PRIMARY KEY,
    bids_version    integer     NOT NULL DEFAULT 0,
    synced_version  integer     NOT NULL DEFAULT 0,
    lease_id        uuid,
    lease_until     timestamptz,
    last_sync_at    timestamptz,
    last_error      text,
    failed_attempts integer     NOT NULL DEFAULT 0
);

-- Every public form submission, accepted or not. Never stores the raw token.
CREATE TABLE IF NOT EXISTS p08.submission_log (
    attempt_id      bigserial PRIMARY KEY,
    received_at     timestamptz NOT NULL DEFAULT now(),
    token_hint      text,
    outcome         text        NOT NULL,
    token_id        bigint,
    bid_id          bigint
);

-- ---------------------------------------------------------------------
-- issue_token: called by Part A once per matched supplier.
-- Returns the RAW token exactly once (for the email) or no row when this
-- supplier already has an open token or a bid for this RFQ.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION p08.issue_token(
    p_rfq_id text, p_contact_id text, p_supplier_id text,
    p_supplier_name text, p_project_type text, p_valid_days integer DEFAULT 7)
RETURNS TABLE (token_id bigint, raw_token text, expires_at timestamptz)
LANGUAGE plpgsql AS $$
#variable_conflict use_column
DECLARE
    v_raw text := gen_random_uuid()::text;   -- 122 random bits
BEGIN
    IF EXISTS (SELECT 1 FROM p08.supplier_bids b
               WHERE b.rfq_id = p_rfq_id AND b.supplier_id = p_supplier_id) THEN
        RETURN;                               -- already bid: never re-invite
    END IF;
    RETURN QUERY
    INSERT INTO p08.rfq_tokens AS t
        (token_hash, token_hint, rfq_id, contact_id, supplier_id,
         supplier_name, project_type, expires_at)
    VALUES (encode(sha256(convert_to(v_raw,'UTF8')),'hex'), right(v_raw,4),
            p_rfq_id, p_contact_id, p_supplier_id, p_supplier_name,
            p_project_type, now() + make_interval(days => p_valid_days))
    ON CONFLICT (rfq_id, supplier_id) WHERE status = 'Open' DO NOTHING
    RETURNING t.token_id, v_raw, t.expires_at;
END $$;

-- Part A records whether the RFQ email for a token was sent.
CREATE OR REPLACE FUNCTION p08.mark_email(p_token_id bigint, p_sent boolean)
RETURNS void LANGUAGE sql AS $$
    UPDATE p08.rfq_tokens SET email_status = CASE WHEN p_sent THEN 'Sent' ELSE 'Failed' END
    WHERE token_id = p_token_id;
$$;

-- ---------------------------------------------------------------------
-- submit_bid: called by Part B for every public form submission.
-- ONE call = ONE transaction. The token is consumed and the bid is saved
-- in the same statement, so either both happen or neither does.
-- Concurrency: the UPDATE takes a row lock; a second concurrent call
-- waits, re-checks status = 'Open' after the first commits, matches 0
-- rows and is classified as already_submitted.
-- Outcomes: accepted | already_submitted | invalid | missing | expired |
--           revoked | bad_input | duplicate_bid
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION p08.submit_bid(
    p_raw_token text, p_quoted_price text, p_lead_time_days text)
RETURNS TABLE (outcome text, bid_id bigint, contact_id text,
               supplier_name text, quoted_price numeric, submitted_at timestamptz)
LANGUAGE plpgsql AS $$
#variable_conflict use_column
DECLARE
    v_token  text := btrim(coalesce(p_raw_token,''));
    v_hash   text;
    v_hint   text;
    v_price  numeric;
    v_lead   integer;
    v_tok    p08.rfq_tokens%ROWTYPE;
    v_bid    p08.supplier_bids%ROWTYPE;
BEGIN
    IF v_token = '' THEN
        INSERT INTO p08.submission_log(token_hint,outcome) VALUES (NULL,'missing');
        RETURN QUERY SELECT 'missing'::text, NULL::bigint, NULL::text, NULL::text, NULL::numeric, NULL::timestamptz;
        RETURN;
    END IF;
    v_hash := encode(sha256(convert_to(v_token,'UTF8')),'hex');
    v_hint := right(v_token,4);

    BEGIN
        v_price := p_quoted_price::numeric;
        v_lead  := p_lead_time_days::integer;
    EXCEPTION WHEN others THEN
        v_price := NULL; v_lead := NULL;
    END;
    IF v_price IS NULL OR v_price <= 0 OR v_price > 10000000
       OR v_lead IS NULL OR v_lead < 0 OR v_lead > 365 THEN
        INSERT INTO p08.submission_log(token_hint,outcome) VALUES (v_hint,'bad_input');
        RETURN QUERY SELECT 'bad_input'::text, NULL::bigint, NULL::text, NULL::text, NULL::numeric, NULL::timestamptz;
        RETURN;                                -- token NOT consumed: supplier can correct and resubmit
    END IF;

    BEGIN
        -- Atomic compare-and-set + bid insert (single statement).
        WITH claimed AS (
            UPDATE p08.rfq_tokens t
               SET status = 'Submitted', submitted_at = now()
             WHERE t.token_hash = v_hash
               AND t.status = 'Open'
               AND t.expires_at > now()
            RETURNING t.*
        ), ins AS (
            INSERT INTO p08.supplier_bids
                (token_id, rfq_id, contact_id, supplier_id, supplier_name,
                 project_type, quoted_price, lead_time_days)
            SELECT c.token_id, c.rfq_id, c.contact_id, c.supplier_id, c.supplier_name,
                   c.project_type, v_price, v_lead
              FROM claimed c
            RETURNING *
        )
        SELECT * INTO v_bid FROM ins;
    EXCEPTION WHEN unique_violation THEN
        -- A bid for this supplier+RFQ already exists (e.g. admin re-issued a token).
        -- The whole sub-block rolls back, so the token stays Open; admin decides.
        INSERT INTO p08.submission_log(token_hint,outcome) VALUES (v_hint,'duplicate_bid');
        RETURN QUERY SELECT 'duplicate_bid'::text, NULL::bigint, NULL::text, NULL::text, NULL::numeric, NULL::timestamptz;
        RETURN;
    END;

    IF v_bid.bid_id IS NOT NULL THEN
        INSERT INTO p08.contact_sync AS s (contact_id, bids_version)
        VALUES (v_bid.contact_id, 1)
        ON CONFLICT (contact_id) DO UPDATE SET bids_version = s.bids_version + 1;
        INSERT INTO p08.submission_log(token_hint,outcome,token_id,bid_id)
        VALUES (v_hint,'accepted',v_bid.token_id,v_bid.bid_id);
        RETURN QUERY SELECT 'accepted'::text, v_bid.bid_id, v_bid.contact_id,
                            v_bid.supplier_name, v_bid.quoted_price, v_bid.submitted_at;
        RETURN;
    END IF;

    -- Nothing claimed: classify why (internal log + a generic public message).
    SELECT * INTO v_tok FROM p08.rfq_tokens t WHERE t.token_hash = v_hash;
    IF v_tok.token_id IS NULL THEN
        INSERT INTO p08.submission_log(token_hint,outcome) VALUES (v_hint,'invalid');
        RETURN QUERY SELECT 'invalid'::text, NULL::bigint, NULL::text, NULL::text, NULL::numeric, NULL::timestamptz;
    ELSIF v_tok.status = 'Submitted' THEN
        SELECT * INTO v_bid FROM p08.supplier_bids b WHERE b.token_id = v_tok.token_id;
        INSERT INTO p08.submission_log(token_hint,outcome,token_id,bid_id)
        VALUES (v_hint,'already_submitted',v_tok.token_id,v_bid.bid_id);
        RETURN QUERY SELECT 'already_submitted'::text, v_bid.bid_id, NULL::text,
                            v_bid.supplier_name, v_bid.quoted_price, v_bid.submitted_at;
    ELSIF v_tok.status = 'Revoked' THEN
        INSERT INTO p08.submission_log(token_hint,outcome,token_id) VALUES (v_hint,'revoked',v_tok.token_id);
        RETURN QUERY SELECT 'revoked'::text, NULL::bigint, NULL::text, NULL::text, NULL::numeric, NULL::timestamptz;
    ELSE
        INSERT INTO p08.submission_log(token_hint,outcome,token_id) VALUES (v_hint,'expired',v_tok.token_id);
        RETURN QUERY SELECT 'expired'::text, NULL::bigint, NULL::text, NULL::text, NULL::numeric, NULL::timestamptz;
    END IF;
END $$;

-- ---------------------------------------------------------------------
-- GHL sync (Part B best-effort + Part C retry job).
-- claim_sync: take a 2-minute lease on ONE contact that needs syncing
-- (atomic compare-and-set). Returns the version being synced and every
-- bid for that contact, lowest price first. No row = nothing to do or
-- another run holds the lease.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION p08.claim_sync(p_contact_id text DEFAULT NULL,
                                          p_lease_seconds integer DEFAULT 120)
RETURNS TABLE (lease_id uuid, contact_id text, version integer, bids jsonb)
LANGUAGE plpgsql AS $$
#variable_conflict use_column
DECLARE
    v_lease uuid := gen_random_uuid();
    v_contact text;
    v_version integer;
BEGIN
    UPDATE p08.contact_sync s
       SET lease_id = v_lease, lease_until = now() + make_interval(secs => p_lease_seconds)
     WHERE s.contact_id = (
            SELECT c.contact_id FROM p08.contact_sync c
             WHERE c.bids_version > c.synced_version
               AND (c.lease_until IS NULL OR c.lease_until < now())
               AND (p_contact_id IS NULL OR c.contact_id = p_contact_id)
             ORDER BY c.contact_id
             LIMIT 1
             FOR UPDATE SKIP LOCKED)
       AND (s.lease_until IS NULL OR s.lease_until < now())
    RETURNING s.contact_id, s.bids_version INTO v_contact, v_version;

    IF v_contact IS NULL THEN RETURN; END IF;

    RETURN QUERY
    SELECT v_lease, v_contact, v_version,
           coalesce(jsonb_agg(jsonb_build_object(
                'supplier_name', b.supplier_name,
                'quoted_price',  b.quoted_price,
                'lead_time_days', b.lead_time_days)
             ORDER BY b.quoted_price, b.submitted_at), '[]'::jsonb)
      FROM p08.supplier_bids b WHERE b.contact_id = v_contact;
END $$;

-- complete_sync: record the result of the GHL PUT for a lease.
-- Success only advances synced_version to the version that was actually
-- written, so a bid that arrived during the PUT stays pending.
CREATE OR REPLACE FUNCTION p08.complete_sync(p_lease_id uuid, p_version integer,
                                             p_ok boolean, p_error text DEFAULT NULL)
RETURNS void LANGUAGE sql AS $$
    UPDATE p08.contact_sync
       SET synced_version  = CASE WHEN p_ok THEN GREATEST(synced_version, p_version) ELSE synced_version END,
           last_sync_at    = CASE WHEN p_ok THEN now() ELSE last_sync_at END,
           last_error      = CASE WHEN p_ok THEN NULL ELSE left(p_error, 500) END,
           failed_attempts = CASE WHEN p_ok THEN 0 ELSE failed_attempts + 1 END,
           lease_id = NULL, lease_until = NULL
     WHERE lease_id = p_lease_id;
$$;

-- ---------------------------------------------------------------------
-- Admin tools (run by hand in psql / Adminer — never from the public form)
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION p08.revoke_token(p_rfq_id text, p_supplier_id text, p_reason text)
RETURNS integer LANGUAGE sql AS $$
    WITH r AS (
        UPDATE p08.rfq_tokens SET status = 'Revoked', revoked_at = now(), revoked_reason = p_reason
         WHERE rfq_id = p_rfq_id AND supplier_id = p_supplier_id AND status = 'Open'
        RETURNING 1)
    SELECT count(*)::integer FROM r;
$$;

-- Re-issue = revoke any open token, then issue a fresh one (returns raw token once).
CREATE OR REPLACE FUNCTION p08.reissue_token(p_rfq_id text, p_supplier_id text,
                                             p_reason text DEFAULT 'reissued by admin')
RETURNS TABLE (token_id bigint, raw_token text, expires_at timestamptz)
LANGUAGE plpgsql AS $$
#variable_conflict use_column
DECLARE v_old p08.rfq_tokens%ROWTYPE;
BEGIN
    SELECT * INTO v_old FROM p08.rfq_tokens t
     WHERE t.rfq_id = p_rfq_id AND t.supplier_id = p_supplier_id
     ORDER BY t.token_id DESC LIMIT 1;
    IF v_old.token_id IS NULL THEN RAISE EXCEPTION 'No earlier token for % / %', p_rfq_id, p_supplier_id; END IF;
    PERFORM p08.revoke_token(p_rfq_id, p_supplier_id, p_reason);
    RETURN QUERY SELECT * FROM p08.issue_token(p_rfq_id, v_old.contact_id, p_supplier_id,
                                               v_old.supplier_name, v_old.project_type);
END $$;

-- Investigation views
CREATE OR REPLACE VIEW p08.v_rfq_status AS
SELECT t.rfq_id, t.supplier_id, t.supplier_name, t.token_hint, t.status, t.email_status,
       t.issued_at, t.expires_at, (t.status = 'Open' AND t.expires_at <= now()) AS is_expired,
       b.bid_id, b.quoted_price, b.lead_time_days, b.submitted_at
  FROM p08.rfq_tokens t LEFT JOIN p08.supplier_bids b ON b.token_id = t.token_id;

CREATE OR REPLACE VIEW p08.v_pending_sync AS
SELECT contact_id, bids_version, synced_version, lease_until, last_sync_at,
       failed_attempts, last_error
  FROM p08.contact_sync WHERE bids_version > synced_version;

CREATE OR REPLACE VIEW p08.v_recent_attempts AS
SELECT attempt_id, received_at, token_hint, outcome, token_id, bid_id
  FROM p08.submission_log ORDER BY attempt_id DESC;
