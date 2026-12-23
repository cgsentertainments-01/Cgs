-- =============================================================================
-- CGS ENTERTAINMENTS - RLS HARDENING (registrations, payments, participants)
-- =============================================================================
-- Problem: full_schema.sql created SELECT policies with USING (true) on
-- public.registrations and public.registration_payments. The anon key is public
-- (it ships to every browser), so anyone could read every registration (document
-- URLs, QR tokens, extra participants, notes) and every payment record straight
-- from the Supabase REST API, bypassing the app's API checks.
--
-- Fix: signed-in users can read only their own rows (matched by the email on their
-- participant record, which is how /my-registrations looks them up); admins keep
-- full access through the existing "Admins manage ..." policies (public.is_admin()).
-- Server routes use the service-role key and are unaffected by RLS, so QR
-- verification, registration-success and payments keep working.
--
-- Run in the Supabase SQL editor. Safe to re-run.
-- Check current policies first if you like:
--   SELECT tablename, policyname, cmd, qual FROM pg_policies
--   WHERE schemaname = 'public' AND tablename IN ('registrations','registration_payments','participants');
-- =============================================================================

BEGIN;

ALTER TABLE public.registrations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.registration_payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.participants ENABLE ROW LEVEL SECURITY;

-- 1. Remove the world-readable policies
DROP POLICY IF EXISTS "Public view registration by qr token" ON public.registrations;
DROP POLICY IF EXISTS "Public read payment record" ON public.registration_payments;

-- 2. Participants: a signed-in user can read their own participant record
DROP POLICY IF EXISTS "Users read own participant profile" ON public.participants;
CREATE POLICY "Users read own participant profile" ON public.participants
    FOR SELECT TO authenticated
    USING (lower(email) = lower(auth.jwt() ->> 'email'));

-- 3. Registrations: a signed-in user can read registrations of their own participant record
DROP POLICY IF EXISTS "Users read own registrations" ON public.registrations;
CREATE POLICY "Users read own registrations" ON public.registrations
    FOR SELECT TO authenticated
    USING (
        participant_id IN (
            SELECT p.id FROM public.participants p
            WHERE lower(p.email) = lower(auth.jwt() ->> 'email')
        )
    );

-- 4. Payments: a signed-in user can read payments for their own registrations
DROP POLICY IF EXISTS "Users read own payment records" ON public.registration_payments;
CREATE POLICY "Users read own payment records" ON public.registration_payments
    FOR SELECT TO authenticated
    USING (
        registration_id IN (
            SELECT r.id FROM public.registrations r
            JOIN public.participants p ON p.id = r.participant_id
            WHERE lower(p.email) = lower(auth.jwt() ->> 'email')
        )
    );

COMMIT;

NOTIFY pgrst, 'reload schema';
