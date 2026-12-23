BEGIN;

GRANT USAGE ON SCHEMA public TO anon, authenticated;

-- 1. PUBLIC.ADMINS
ALTER TABLE public.admins ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.admins FROM PUBLIC, anon;
GRANT SELECT ON TABLE public.admins TO authenticated;

DROP POLICY IF EXISTS "Allow authenticated read own admin profile" ON public.admins;
DROP POLICY IF EXISTS "Admins full management" ON public.admins;

CREATE POLICY "Allow authenticated read own admin profile"
    ON public.admins
    FOR SELECT
    TO authenticated
    USING (
        auth_user_id = auth.uid()
        OR id = auth.uid()
        OR lower(email) = lower(auth.jwt() ->> 'email')
    );

CREATE POLICY "Admins full management"
    ON public.admins
    FOR ALL
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

-- 2. PUBLIC.PARTICIPANTS
ALTER TABLE public.participants ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.participants FROM PUBLIC, anon;
GRANT INSERT ON TABLE public.participants TO anon, authenticated;
GRANT SELECT, UPDATE, DELETE ON TABLE public.participants TO authenticated;

DROP POLICY IF EXISTS "Public insert participant profile" ON public.participants;
DROP POLICY IF EXISTS "Users read own participant profile" ON public.participants;
DROP POLICY IF EXISTS "Admins manage participants" ON public.participants;

CREATE POLICY "Public insert participant profile"
    ON public.participants
    FOR INSERT
    TO anon, authenticated
    WITH CHECK (true);

CREATE POLICY "Users read own participant profile"
    ON public.participants
    FOR SELECT
    TO authenticated
    USING (lower(email) = lower(auth.jwt() ->> 'email'));

CREATE POLICY "Admins manage participants"
    ON public.participants
    FOR ALL
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

-- 3. PUBLIC.REGISTRATIONS
ALTER TABLE public.registrations ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.registrations FROM PUBLIC, anon;
GRANT INSERT ON TABLE public.registrations TO anon, authenticated;
GRANT SELECT, UPDATE, DELETE ON TABLE public.registrations TO authenticated;

DROP POLICY IF EXISTS "Public create registration" ON public.registrations;
DROP POLICY IF EXISTS "Public view registration by qr token" ON public.registrations;
DROP POLICY IF EXISTS "Users read own registrations" ON public.registrations;
DROP POLICY IF EXISTS "Admins manage registrations" ON public.registrations;

CREATE POLICY "Public create registration"
    ON public.registrations
    FOR INSERT
    TO anon, authenticated
    WITH CHECK (true);

CREATE POLICY "Users read own registrations"
    ON public.registrations
    FOR SELECT
    TO authenticated
    USING (
        participant_id IN (
            SELECT p.id
            FROM public.participants p
            WHERE lower(p.email) = lower(auth.jwt() ->> 'email')
        )
    );

CREATE POLICY "Admins manage registrations"
    ON public.registrations
    FOR ALL
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

-- 4. PUBLIC.NOTIFICATIONS
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.notifications FROM PUBLIC, anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.notifications TO authenticated;

DROP POLICY IF EXISTS "Admins view notifications" ON public.notifications;
DROP POLICY IF EXISTS "Admins manage notifications" ON public.notifications;

CREATE POLICY "Admins manage notifications"
    ON public.notifications
    FOR ALL
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

-- 5. PUBLIC FRONTEND READ TABLES
ALTER TABLE public.events ENABLE ROW LEVEL SECURITY;
GRANT SELECT ON TABLE public.events TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON TABLE public.events TO authenticated;

ALTER TABLE public.event_categories ENABLE ROW LEVEL SECURITY;
GRANT SELECT ON TABLE public.event_categories TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON TABLE public.event_categories TO authenticated;

ALTER TABLE public.website_settings ENABLE ROW LEVEL SECURITY;
GRANT SELECT ON TABLE public.website_settings TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON TABLE public.website_settings TO authenticated;

DO $$
BEGIN
    IF to_regclass('public.newsletter_subscriptions') IS NOT NULL THEN
        ALTER TABLE public.newsletter_subscriptions ENABLE ROW LEVEL SECURITY;
        REVOKE ALL ON TABLE public.newsletter_subscriptions FROM PUBLIC, anon;
        GRANT INSERT ON TABLE public.newsletter_subscriptions TO anon, authenticated;
        GRANT SELECT, UPDATE, DELETE ON TABLE public.newsletter_subscriptions TO authenticated;

        DROP POLICY IF EXISTS "Public subscribe newsletter" ON public.newsletter_subscriptions;
        CREATE POLICY "Public subscribe newsletter"
            ON public.newsletter_subscriptions
            FOR INSERT
            TO anon, authenticated
            WITH CHECK (true);

        DROP POLICY IF EXISTS "Admins manage newsletter" ON public.newsletter_subscriptions;
        CREATE POLICY "Admins manage newsletter"
            ON public.newsletter_subscriptions
            FOR ALL
            TO authenticated
            USING (public.is_admin())
            WITH CHECK (public.is_admin());
    END IF;
END $$;

COMMIT;

NOTIFY pgrst, 'reload schema';
