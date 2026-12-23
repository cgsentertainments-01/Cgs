-- =============================================================================
-- CGS ENTERTAINMENTS - CONSOLIDATED & OPTIMIZED SUPABASE SETUP SCRIPT
-- =============================================================================
-- Combines full_schema.sql + all migrations + performance indexes + RLS
-- hardening + admin auth sync into a single clean script for Supabase SQL Editor.
-- =============================================================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =============================================================================
-- SECTION A: TABLES & CONSTRAINTS (25 TABLES IN DEPENDENCY ORDER)
-- =============================================================================

-- 1. ADMINS
CREATE TABLE IF NOT EXISTS public.admins (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    auth_user_id UUID UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    phone TEXT,
    role TEXT NOT NULL DEFAULT 'admin' CHECK (role IN ('super_admin', 'admin', 'manager')),
    avatar TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    last_login TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 2. EVENT CATEGORIES
CREATE TABLE IF NOT EXISTS public.event_categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE,
    description TEXT,
    image TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    display_order INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 3. DANCE STYLES
CREATE TABLE IF NOT EXISTS public.dance_styles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 4. EVENTS
CREATE TABLE IF NOT EXISTS public.events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE,
    short_description TEXT,
    description TEXT,
    category_id UUID NOT NULL REFERENCES public.event_categories(id) ON DELETE RESTRICT,
    event_date TIMESTAMPTZ NOT NULL,
    registration_start_date TIMESTAMPTZ,
    registration_deadline TIMESTAMPTZ,
    venue TEXT NOT NULL,
    address TEXT,
    city TEXT NOT NULL,
    state TEXT NOT NULL,
    pincode VARCHAR(10) NOT NULL,
    banner_image TEXT,
    thumbnail_image TEXT,
    registration_fee NUMERIC(10, 2) NOT NULL DEFAULT 0.00 CHECK (registration_fee >= 0),
    max_participants INT CHECK (max_participants IS NULL OR max_participants > 0),
    current_participants INT NOT NULL DEFAULT 0 CHECK (current_participants >= 0),
    status TEXT NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'published', 'registration_open', 'registration_closed', 'ongoing', 'completed', 'cancelled')),
    event_type TEXT NOT NULL DEFAULT 'published' CHECK (event_type IN ('published', 'upcoming')),
    is_featured BOOLEAN NOT NULL DEFAULT false,
    is_published BOOLEAN NOT NULL DEFAULT false,
    terms_conditions TEXT,
    rules_regulations TEXT,
    mobile_banner_image TEXT,
    min_age INT DEFAULT 5,
    max_age INT DEFAULT 60,
    registration_type TEXT DEFAULT 'individual',
    max_team_size INT DEFAULT 10,
    allow_multiple_categories BOOLEAN DEFAULT false,
    registration_form_type TEXT DEFAULT 'standard',
    participation_categories JSONB DEFAULT '["Solo", "Duo", "Group"]'::jsonb,
    dance_styles JSONB DEFAULT '["Classical", "Hip Hop", "Western"]'::jsonb,
    required_documents JSONB DEFAULT '["Profile Photo", "ID Proof", "Dance Video"]'::jsonb,
    payment_required BOOLEAN DEFAULT true,
    currency TEXT DEFAULT 'INR',
    refund_policy TEXT,
    schedule JSONB DEFAULT '[]'::jsonb,
    judges JSONB DEFAULT '[]'::jsonb,
    contact_info JSONB DEFAULT '{}'::jsonb,
    seo JSONB DEFAULT '{}'::jsonb,
    homepage_settings JSONB DEFAULT '{}'::jsonb,
    form_config JSONB,
    created_by UUID REFERENCES public.admins(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 5. PARTICIPANTS
CREATE TABLE IF NOT EXISTS public.participants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    participant_number VARCHAR(30) NOT NULL UNIQUE,
    full_name TEXT NOT NULL,
    email TEXT NOT NULL,
    phone VARCHAR(20) NOT NULL,
    date_of_birth DATE,
    gender TEXT CHECK (gender IN ('male', 'female', 'other', 'prefer_not_to_say')),
    address TEXT,
    city TEXT,
    state TEXT,
    pincode VARCHAR(10),
    profile_photo TEXT,
    video_path TEXT,
    video_url TEXT,
    emergency_contact_name TEXT,
    emergency_contact_phone VARCHAR(20),
    emergency_contact_relation TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 6. PARTICIPANT DOCUMENTS
CREATE TABLE IF NOT EXISTS public.participant_documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    participant_id UUID NOT NULL REFERENCES public.participants(id) ON DELETE CASCADE,
    document_type TEXT NOT NULL CHECK (document_type IN ('id_proof', 'participant_photo', 'dance_video', 'music_track', 'other')),
    document_url TEXT NOT NULL,
    file_name TEXT NOT NULL,
    file_size BIGINT,
    mime_type TEXT,
    verification_status TEXT NOT NULL DEFAULT 'pending' CHECK (verification_status IN ('pending', 'verified', 'rejected')),
    uploaded_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    verified_at TIMESTAMPTZ,
    verified_by UUID REFERENCES public.admins(id) ON DELETE SET NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 7. REGISTRATIONS
CREATE TABLE IF NOT EXISTS public.registrations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    registration_number VARCHAR(30) NOT NULL UNIQUE,
    event_id UUID NOT NULL REFERENCES public.events(id) ON DELETE RESTRICT,
    participant_id UUID NOT NULL REFERENCES public.participants(id) ON DELETE RESTRICT,
    category_id UUID REFERENCES public.event_categories(id) ON DELETE RESTRICT,
    dance_style_id UUID REFERENCES public.dance_styles(id) ON DELETE SET NULL,
    registration_status TEXT NOT NULL DEFAULT 'pending' CHECK (registration_status IN ('pending', 'payment_pending', 'confirmed', 'cancelled', 'rejected', 'completed')),
    payment_status TEXT NOT NULL DEFAULT 'unpaid' CHECK (payment_status IN ('unpaid', 'pending', 'paid', 'failed', 'refunded')),
    registration_date TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    amount NUMERIC(10, 2) NOT NULL DEFAULT 0.00 CHECK (amount >= 0),
    participation_type TEXT,
    team_name TEXT,
    team_leader TEXT,
    team_contact TEXT,
    participant_count INT DEFAULT 1,
    custom_fields JSONB DEFAULT '{}'::jsonb,
    form_config_snapshot JSONB DEFAULT NULL,
    additional_participants JSONB DEFAULT '[]'::jsonb,
    document_urls JSONB DEFAULT '{}'::jsonb,
    notes TEXT,
    qr_token VARCHAR(64) NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    CONSTRAINT unique_event_participant UNIQUE (event_id, participant_id)
);

-- 8. REGISTRATION PAYMENTS
CREATE TABLE IF NOT EXISTS public.registration_payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    registration_id UUID NOT NULL REFERENCES public.registrations(id) ON DELETE RESTRICT,
    razorpay_order_id VARCHAR(100) UNIQUE,
    razorpay_payment_id VARCHAR(100) UNIQUE,
    razorpay_signature TEXT,
    amount NUMERIC(10, 2) NOT NULL CHECK (amount >= 0),
    currency VARCHAR(10) NOT NULL DEFAULT 'INR',
    status TEXT NOT NULL DEFAULT 'created' CHECK (status IN ('created', 'pending', 'paid', 'failed', 'refunded')),
    payment_method TEXT,
    paid_at TIMESTAMPTZ,
    failure_reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 9. PAYMENT TRANSACTIONS
CREATE TABLE IF NOT EXISTS public.payment_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    registration_id UUID NOT NULL REFERENCES public.registrations(id) ON DELETE RESTRICT,
    payment_id UUID REFERENCES public.registration_payments(id) ON DELETE SET NULL,
    transaction_type TEXT NOT NULL CHECK (transaction_type IN ('payment', 'refund', 'adjustment')),
    amount NUMERIC(10, 2) NOT NULL,
    currency VARCHAR(10) NOT NULL DEFAULT 'INR',
    gateway TEXT NOT NULL DEFAULT 'Razorpay',
    gateway_transaction_id VARCHAR(100),
    status TEXT NOT NULL CHECK (status IN ('pending', 'success', 'failed')),
    gateway_response JSONB,
    processed_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 10. COMPETITION ROUNDS
CREATE TABLE IF NOT EXISTS public.competition_rounds (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID NOT NULL REFERENCES public.events(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    round_number INT NOT NULL,
    status TEXT NOT NULL DEFAULT 'upcoming' CHECK (status IN ('draft', 'active', 'upcoming', 'completed')),
    round_date TIMESTAMPTZ,
    fee NUMERIC(10, 2) DEFAULT 0.00 CHECK (fee >= 0),
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    CONSTRAINT unique_event_round_number UNIQUE (event_id, round_number)
);

-- 11. COMPETITION ROUND PARTICIPANTS
CREATE TABLE IF NOT EXISTS public.competition_round_participants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    round_id UUID NOT NULL REFERENCES public.competition_rounds(id) ON DELETE CASCADE,
    registration_id UUID NOT NULL REFERENCES public.registrations(id) ON DELETE CASCADE,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'qualified', 'eliminated', 'withdrawn', 'winner', 'runner_up', 'finalist')),
    result_notes TEXT,
    promoted_at TIMESTAMPTZ DEFAULT statement_timestamp(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    CONSTRAINT unique_round_registration UNIQUE (round_id, registration_id)
);

-- 12. EVENT RESULTS
CREATE TABLE IF NOT EXISTS public.event_results (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID NOT NULL REFERENCES public.events(id) ON DELETE CASCADE,
    participant_id UUID NOT NULL REFERENCES public.participants(id) ON DELETE CASCADE,
    registration_id UUID REFERENCES public.registrations(id) ON DELETE CASCADE,
    category_id UUID REFERENCES public.event_categories(id) ON DELETE SET NULL,
    result_type TEXT NOT NULL DEFAULT 'pending' CHECK (result_type IN ('winner', 'first_place', 'second_place', 'third_place', 'runner_up', 'finalist', 'special_mention', 'qualified', 'eliminated', 'participant', 'disqualified', 'pending')),
    position INT DEFAULT 99,
    score NUMERIC(10,2) DEFAULT NULL,
    is_published BOOLEAN NOT NULL DEFAULT false,
    selected_by UUID REFERENCES public.admins(id) ON DELETE SET NULL,
    selected_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    notify_sent BOOLEAN NOT NULL DEFAULT false,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    CONSTRAINT unique_event_participant_result UNIQUE (event_id, participant_id)
);

-- 13. CERTIFICATE TEMPLATES
CREATE TABLE IF NOT EXISTS public.certificate_templates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    certificate_type TEXT NOT NULL DEFAULT 'winner',
    background_url TEXT NOT NULL,
    orientation TEXT NOT NULL DEFAULT 'landscape' CHECK (orientation IN ('landscape', 'portrait')),
    is_active BOOLEAN NOT NULL DEFAULT true,
    is_default BOOLEAN NOT NULL DEFAULT false,
    text_elements JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 14. CERTIFICATES
CREATE TABLE IF NOT EXISTS public.certificates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    certificate_number VARCHAR(50) NOT NULL UNIQUE,
    registration_id UUID NOT NULL REFERENCES public.registrations(id) ON DELETE RESTRICT,
    participant_id UUID NOT NULL REFERENCES public.participants(id) ON DELETE RESTRICT,
    event_id UUID NOT NULL REFERENCES public.events(id) ON DELETE RESTRICT,
    round_id UUID REFERENCES public.competition_rounds(id) ON DELETE SET NULL,
    template_id UUID,
    certificate_type TEXT NOT NULL DEFAULT 'participation' CHECK (certificate_type IN ('participation', 'merit', 'winner', 'runner_up', 'appreciation')),
    certificate_url TEXT NOT NULL,
    verification_token VARCHAR(64) NOT NULL UNIQUE,
    issued_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    status TEXT NOT NULL DEFAULT 'generated' CHECK (status IN ('draft', 'pending', 'issued', 'revoked', 'generated')),
    revoke_reason TEXT,
    reissued_from_id UUID REFERENCES public.certificates(id) ON DELETE SET NULL,
    history JSONB NOT NULL DEFAULT '[]'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 15. GALLERY
CREATE TABLE IF NOT EXISTS public.gallery (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID REFERENCES public.events(id) ON DELETE SET NULL,
    title TEXT NOT NULL,
    description TEXT,
    media_type TEXT NOT NULL DEFAULT 'image' CHECK (media_type IN ('image', 'video')),
    media_url TEXT NOT NULL,
    thumbnail_url TEXT,
    is_featured BOOLEAN NOT NULL DEFAULT false,
    is_published BOOLEAN NOT NULL DEFAULT true,
    display_order INT NOT NULL DEFAULT 0,
    created_by UUID REFERENCES public.admins(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 16. BANNERS
CREATE TABLE IF NOT EXISTS public.banners (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    subtitle TEXT,
    description TEXT,
    image_url TEXT NOT NULL,
    mobile_image_url TEXT,
    link_url TEXT,
    button_text TEXT,
    target_blank BOOLEAN NOT NULL DEFAULT false,
    banner_type TEXT NOT NULL DEFAULT 'hero' CHECK (banner_type IN ('hero', 'event', 'promotional', 'announcement')),
    display_order INT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT true,
    start_date TIMESTAMPTZ,
    end_date TIMESTAMPTZ,
    created_by UUID REFERENCES public.admins(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 17. SPONSORS
CREATE TABLE IF NOT EXISTS public.sponsors (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    logo_url TEXT NOT NULL,
    website_url TEXT,
    description TEXT,
    display_order INT NOT NULL DEFAULT 0,
    is_featured BOOLEAN NOT NULL DEFAULT false,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 18. PARTNERS
CREATE TABLE IF NOT EXISTS public.partners (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    logo_url TEXT NOT NULL,
    website_url TEXT,
    description TEXT,
    display_order INT NOT NULL DEFAULT 0,
    is_featured BOOLEAN NOT NULL DEFAULT false,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 19. GUESTS & JUDGES
CREATE TABLE IF NOT EXISTS public.guests_judges (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'Judge' CHECK (role IN ('Guest', 'Judge', 'Chief Guest')),
    designation TEXT,
    organization TEXT,
    bio TEXT,
    photo_url TEXT,
    social_links JSONB NOT NULL DEFAULT '{}'::jsonb,
    display_order INT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 20. CONTACT MESSAGES
CREATE TABLE IF NOT EXISTS public.contact_messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    email TEXT NOT NULL,
    phone VARCHAR(20),
    subject TEXT NOT NULL,
    message TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'unread' CHECK (status IN ('unread', 'read', 'replied', 'archived')),
    replied_at TIMESTAMPTZ,
    replied_by UUID REFERENCES public.admins(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 21. EMAIL LOGS
CREATE TABLE IF NOT EXISTS public.email_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    recipient_email TEXT NOT NULL,
    recipient_name TEXT,
    email_type TEXT NOT NULL,
    subject TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'sent', 'failed')),
    provider_message_id TEXT,
    error_message TEXT,
    sent_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 22. WHATSAPP LOGS
CREATE TABLE IF NOT EXISTS public.whatsapp_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone VARCHAR(20) NOT NULL,
    message_type TEXT NOT NULL,
    message TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'sent', 'delivered', 'failed')),
    provider_message_id TEXT,
    error_message TEXT,
    sent_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 23. NOTIFICATIONS
CREATE TABLE IF NOT EXISTS public.notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    participant_id UUID REFERENCES public.participants(id) ON DELETE CASCADE,
    admin_id UUID REFERENCES public.admins(id) ON DELETE CASCADE,
    recipient_id UUID REFERENCES public.admins(id) ON DELETE CASCADE,
    event_id UUID REFERENCES public.events(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    notification_type TEXT NOT NULL DEFAULT 'system' CHECK (notification_type IN ('result', 'message', 'registration', 'payment', 'contact', 'certificate', 'event', 'system')),
    reference_type TEXT,
    reference_id UUID,
    entity_type TEXT,
    entity_id UUID,
    link_url TEXT,
    is_read BOOLEAN NOT NULL DEFAULT false,
    read_at TIMESTAMPTZ,
    deduplicate_key TEXT UNIQUE,
    metadata JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 24. MESSAGES (ADMIN TO PARTICIPANT)
CREATE TABLE IF NOT EXISTS public.messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sender_id UUID REFERENCES public.admins(id) ON DELETE SET NULL,
    recipient_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    participant_id UUID REFERENCES public.participants(id) ON DELETE CASCADE,
    event_id UUID REFERENCES public.events(id) ON DELETE CASCADE,
    subject TEXT NOT NULL,
    message TEXT NOT NULL,
    is_read BOOLEAN NOT NULL DEFAULT false,
    read_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 25. REPORTS
CREATE TABLE IF NOT EXISTS public.reports (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    report_type TEXT NOT NULL CHECK (report_type IN ('registrations', 'payments', 'events', 'participants', 'revenue')),
    title TEXT NOT NULL,
    file_url TEXT,
    generated_by UUID REFERENCES public.admins(id) ON DELETE SET NULL,
    generated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    parameters JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);

-- 26. WEBSITE SETTINGS
CREATE TABLE IF NOT EXISTS public.website_settings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    setting_key VARCHAR(100) NOT NULL UNIQUE,
    setting_value TEXT,
    setting_type TEXT NOT NULL DEFAULT 'text' CHECK (setting_type IN ('text', 'number', 'boolean', 'json')),
    description TEXT,
    updated_by UUID REFERENCES public.admins(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT statement_timestamp()
);


-- =============================================================================
-- SECTION B: OPTIMIZED INDEXES
-- =============================================================================

-- Admins
CREATE INDEX IF NOT EXISTS idx_admins_email ON public.admins(email);
CREATE INDEX IF NOT EXISTS idx_admins_auth_user_id ON public.admins(auth_user_id);
CREATE INDEX IF NOT EXISTS idx_admins_role ON public.admins(role);
CREATE INDEX IF NOT EXISTS idx_admins_auth_active ON public.admins(auth_user_id, is_active);

-- Event Categories & Dance Styles
CREATE INDEX IF NOT EXISTS idx_event_categories_slug ON public.event_categories(slug);
CREATE INDEX IF NOT EXISTS idx_event_categories_is_active ON public.event_categories(is_active);
CREATE INDEX IF NOT EXISTS idx_dance_styles_slug ON public.dance_styles(slug);

-- Events
CREATE INDEX IF NOT EXISTS idx_events_slug ON public.events(slug);
CREATE INDEX IF NOT EXISTS idx_events_category_id ON public.events(category_id);
CREATE INDEX IF NOT EXISTS idx_events_event_date ON public.events(event_date);
CREATE INDEX IF NOT EXISTS idx_events_status ON public.events(status);
CREATE INDEX IF NOT EXISTS idx_events_is_published ON public.events(is_published);
CREATE INDEX IF NOT EXISTS idx_events_is_featured ON public.events(is_featured);
CREATE INDEX IF NOT EXISTS idx_events_status_published_date ON public.events(status, is_published, event_date DESC);
CREATE INDEX IF NOT EXISTS idx_events_category_published ON public.events(category_id, is_published);
CREATE INDEX IF NOT EXISTS idx_events_participation_cats ON public.events USING gin (participation_categories);
CREATE INDEX IF NOT EXISTS idx_events_dance_styles ON public.events USING gin (dance_styles);

-- Participants & Documents
CREATE INDEX IF NOT EXISTS idx_participants_participant_number ON public.participants(participant_number);
CREATE INDEX IF NOT EXISTS idx_participants_email ON public.participants(email);
CREATE INDEX IF NOT EXISTS idx_participants_phone ON public.participants(phone);
CREATE INDEX IF NOT EXISTS idx_participants_email_phone ON public.participants(email, phone);
CREATE INDEX IF NOT EXISTS idx_participants_created_at_desc ON public.participants(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_participant_documents_participant_id ON public.participant_documents(participant_id);
CREATE INDEX IF NOT EXISTS idx_participant_documents_verification_status ON public.participant_documents(verification_status);

-- Registrations
CREATE INDEX IF NOT EXISTS idx_registrations_registration_number ON public.registrations(registration_number);
CREATE INDEX IF NOT EXISTS idx_registrations_event_id ON public.registrations(event_id);
CREATE INDEX IF NOT EXISTS idx_registrations_participant_id ON public.registrations(participant_id);
CREATE INDEX IF NOT EXISTS idx_registrations_category_id ON public.registrations(category_id);
CREATE INDEX IF NOT EXISTS idx_registrations_dance_style_id ON public.registrations(dance_style_id);
CREATE INDEX IF NOT EXISTS idx_registrations_status ON public.registrations(registration_status);
CREATE INDEX IF NOT EXISTS idx_registrations_payment_status ON public.registrations(payment_status);
CREATE INDEX IF NOT EXISTS idx_registrations_qr_token ON public.registrations(qr_token);
CREATE INDEX IF NOT EXISTS idx_registrations_participation_type ON public.registrations(participation_type);
CREATE INDEX IF NOT EXISTS idx_registrations_team_name ON public.registrations(team_name);
CREATE INDEX IF NOT EXISTS idx_registrations_event_status ON public.registrations(event_id, registration_status);
CREATE INDEX IF NOT EXISTS idx_registrations_participant_event ON public.registrations(participant_id, event_id);
CREATE INDEX IF NOT EXISTS idx_registrations_created_at_desc ON public.registrations(created_at DESC);

-- Payments & Transactions
CREATE INDEX IF NOT EXISTS idx_registration_payments_registration_id ON public.registration_payments(registration_id);
CREATE INDEX IF NOT EXISTS idx_registration_payments_razorpay_order_id ON public.registration_payments(razorpay_order_id);
CREATE INDEX IF NOT EXISTS idx_registration_payments_razorpay_payment_id ON public.registration_payments(razorpay_payment_id);
CREATE INDEX IF NOT EXISTS idx_registration_payments_status ON public.registration_payments(status);
CREATE INDEX IF NOT EXISTS idx_payment_transactions_registration_id ON public.payment_transactions(registration_id);
CREATE INDEX IF NOT EXISTS idx_payment_transactions_payment_id ON public.payment_transactions(payment_id);
CREATE INDEX IF NOT EXISTS idx_payment_transactions_gateway_tx_id ON public.payment_transactions(gateway_transaction_id);

-- Competition Rounds & Results
CREATE INDEX IF NOT EXISTS idx_competition_rounds_event_id ON public.competition_rounds(event_id);
CREATE INDEX IF NOT EXISTS idx_competition_rounds_status ON public.competition_rounds(status);
CREATE INDEX IF NOT EXISTS idx_competition_rounds_round_number ON public.competition_rounds(round_number);
CREATE INDEX IF NOT EXISTS idx_comp_round_parts_round_id ON public.competition_round_participants(round_id);
CREATE INDEX IF NOT EXISTS idx_comp_round_parts_reg_id ON public.competition_round_participants(registration_id);
CREATE INDEX IF NOT EXISTS idx_comp_round_parts_status ON public.competition_round_participants(status);
CREATE INDEX IF NOT EXISTS idx_event_results_event_id ON public.event_results(event_id);
CREATE INDEX IF NOT EXISTS idx_event_results_participant_id ON public.event_results(participant_id);
CREATE INDEX IF NOT EXISTS idx_event_results_category_id ON public.event_results(category_id);
CREATE INDEX IF NOT EXISTS idx_event_results_result_type ON public.event_results(result_type);

-- Certificates & Templates
CREATE INDEX IF NOT EXISTS idx_certificates_cert_number ON public.certificates(certificate_number);
CREATE INDEX IF NOT EXISTS idx_certificates_verification_token ON public.certificates(verification_token);
CREATE INDEX IF NOT EXISTS idx_certificates_registration_id ON public.certificates(registration_id);
CREATE INDEX IF NOT EXISTS idx_certificates_participant_id ON public.certificates(participant_id);
CREATE INDEX IF NOT EXISTS idx_certificates_event_id ON public.certificates(event_id);
CREATE INDEX IF NOT EXISTS idx_certificates_round_id ON public.certificates(round_id);
CREATE INDEX IF NOT EXISTS idx_certificates_status ON public.certificates(status);
CREATE INDEX IF NOT EXISTS idx_certificates_event_participant ON public.certificates(event_id, participant_id);
CREATE INDEX IF NOT EXISTS idx_certificates_status_created ON public.certificates(status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_certificate_templates_is_default ON public.certificate_templates(is_default);

-- Content, Banners, Gallery, Guests, Sponsors, Partners
CREATE INDEX IF NOT EXISTS idx_gallery_event_id ON public.gallery(event_id);
CREATE INDEX IF NOT EXISTS idx_gallery_is_published ON public.gallery(is_published);
CREATE INDEX IF NOT EXISTS idx_banners_is_active ON public.banners(is_active);
CREATE INDEX IF NOT EXISTS idx_banners_display_order ON public.banners(display_order);
CREATE INDEX IF NOT EXISTS idx_banners_banner_type ON public.banners(banner_type);
CREATE INDEX IF NOT EXISTS idx_banners_active_type_order ON public.banners(is_active, banner_type, display_order ASC);
CREATE INDEX IF NOT EXISTS idx_sponsors_is_active ON public.sponsors(is_active);
CREATE INDEX IF NOT EXISTS idx_partners_is_active ON public.partners(is_active);
CREATE INDEX IF NOT EXISTS idx_guests_judges_active_order ON public.guests_judges(is_active, display_order ASC, created_at DESC);

-- Contact, Logs, Notifications, Messages, Reports, Settings
CREATE INDEX IF NOT EXISTS idx_contact_messages_status ON public.contact_messages(status);
CREATE INDEX IF NOT EXISTS idx_contact_messages_email ON public.contact_messages(email);
CREATE INDEX IF NOT EXISTS idx_email_logs_recipient_email ON public.email_logs(recipient_email);
CREATE INDEX IF NOT EXISTS idx_email_logs_status ON public.email_logs(status);
CREATE INDEX IF NOT EXISTS idx_whatsapp_logs_phone ON public.whatsapp_logs(phone);
CREATE INDEX IF NOT EXISTS idx_whatsapp_logs_status ON public.whatsapp_logs(status);
CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON public.notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_participant_id ON public.notifications(participant_id);
CREATE INDEX IF NOT EXISTS idx_notifications_admin_id ON public.notifications(admin_id);
CREATE INDEX IF NOT EXISTS idx_notifications_recipient_id ON public.notifications(recipient_id);
CREATE INDEX IF NOT EXISTS idx_notifications_event_id ON public.notifications(event_id);
CREATE INDEX IF NOT EXISTS idx_notifications_is_read ON public.notifications(is_read);
CREATE INDEX IF NOT EXISTS idx_notifications_dedup_key ON public.notifications(deduplicate_key);
CREATE INDEX IF NOT EXISTS idx_notifications_admin_unread ON public.notifications(admin_id, is_read, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_notifications_created_at_desc ON public.notifications(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_messages_recipient_id ON public.messages(recipient_id);
CREATE INDEX IF NOT EXISTS idx_messages_participant_id ON public.messages(participant_id);
CREATE INDEX IF NOT EXISTS idx_messages_event_id ON public.messages(event_id);
CREATE INDEX IF NOT EXISTS idx_reports_report_type ON public.reports(report_type);
CREATE INDEX IF NOT EXISTS idx_reports_generated_at ON public.reports(generated_at DESC);
CREATE INDEX IF NOT EXISTS idx_website_settings_key ON public.website_settings(setting_key);


-- =============================================================================
-- SECTION C: TRIGGERS AND FUNCTIONS
-- =============================================================================

CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = statement_timestamp();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_admins_updated_at ON public.admins;
CREATE TRIGGER trg_admins_updated_at BEFORE UPDATE ON public.admins FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_event_categories_updated_at ON public.event_categories;
CREATE TRIGGER trg_event_categories_updated_at BEFORE UPDATE ON public.event_categories FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_dance_styles_updated_at ON public.dance_styles;
CREATE TRIGGER trg_dance_styles_updated_at BEFORE UPDATE ON public.dance_styles FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_events_updated_at ON public.events;
CREATE TRIGGER trg_events_updated_at BEFORE UPDATE ON public.events FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_participants_updated_at ON public.participants;
CREATE TRIGGER trg_participants_updated_at BEFORE UPDATE ON public.participants FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_participant_documents_updated_at ON public.participant_documents;
CREATE TRIGGER trg_participant_documents_updated_at BEFORE UPDATE ON public.participant_documents FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_registrations_updated_at ON public.registrations;
CREATE TRIGGER trg_registrations_updated_at BEFORE UPDATE ON public.registrations FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_registration_payments_updated_at ON public.registration_payments;
CREATE TRIGGER trg_registration_payments_updated_at BEFORE UPDATE ON public.registration_payments FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_competition_rounds_updated_at ON public.competition_rounds;
CREATE TRIGGER trg_competition_rounds_updated_at BEFORE UPDATE ON public.competition_rounds FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_comp_round_parts_updated_at ON public.competition_round_participants;
CREATE TRIGGER trg_comp_round_parts_updated_at BEFORE UPDATE ON public.competition_round_participants FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_gallery_updated_at ON public.gallery;
CREATE TRIGGER trg_gallery_updated_at BEFORE UPDATE ON public.gallery FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_banners_updated_at ON public.banners;
CREATE TRIGGER trg_banners_updated_at BEFORE UPDATE ON public.banners FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_sponsors_updated_at ON public.sponsors;
CREATE TRIGGER trg_sponsors_updated_at BEFORE UPDATE ON public.sponsors FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_partners_updated_at ON public.partners;
CREATE TRIGGER trg_partners_updated_at BEFORE UPDATE ON public.partners FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_certificates_updated_at ON public.certificates;
CREATE TRIGGER trg_certificates_updated_at BEFORE UPDATE ON public.certificates FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_contact_messages_updated_at ON public.contact_messages;
CREATE TRIGGER trg_contact_messages_updated_at BEFORE UPDATE ON public.contact_messages FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_website_settings_updated_at ON public.website_settings;
CREATE TRIGGER trg_website_settings_updated_at BEFORE UPDATE ON public.website_settings FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_guests_judges_updated_at ON public.guests_judges;
CREATE TRIGGER trg_guests_judges_updated_at BEFORE UPDATE ON public.guests_judges FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- Number Generators
CREATE SEQUENCE IF NOT EXISTS public.seq_participant_number START WITH 1 INCREMENT BY 1;
CREATE OR REPLACE FUNCTION public.generate_participant_number()
RETURNS TEXT AS $$
BEGIN
    RETURN 'CGS-P-' || LPAD(nextval('public.seq_participant_number')::text, 6, '0');
END;
$$ LANGUAGE plpgsql;

CREATE SEQUENCE IF NOT EXISTS public.seq_registration_number START WITH 1 INCREMENT BY 1;
CREATE OR REPLACE FUNCTION public.generate_registration_number()
RETURNS TEXT AS $$
BEGIN
    RETURN 'CGS-REG-' || TO_CHAR(CURRENT_DATE, 'YYYY') || '-' || LPAD(nextval('public.seq_registration_number')::text, 6, '0');
END;
$$ LANGUAGE plpgsql;

CREATE SEQUENCE IF NOT EXISTS public.seq_certificate_number START WITH 1 INCREMENT BY 1;
CREATE OR REPLACE FUNCTION public.generate_certificate_number()
RETURNS TEXT AS $$
BEGIN
    RETURN 'CGS-CERT-' || TO_CHAR(CURRENT_DATE, 'YYYY') || '-' || LPAD(nextval('public.seq_certificate_number')::text, 6, '0');
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION public.generate_secure_token()
RETURNS TEXT AS $$
BEGIN
    RETURN encode(gen_random_bytes(32), 'hex');
END;
$$ LANGUAGE plpgsql;

-- Auto-populate triggers
CREATE OR REPLACE FUNCTION public.trg_auto_participant_number()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.participant_number IS NULL OR NEW.participant_number = '' THEN
        NEW.participant_number := public.generate_participant_number();
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_participants_auto_num ON public.participants;
CREATE TRIGGER trg_participants_auto_num
BEFORE INSERT ON public.participants
FOR EACH ROW EXECUTE FUNCTION public.trg_auto_participant_number();

CREATE OR REPLACE FUNCTION public.trg_auto_registration_details()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.registration_number IS NULL OR NEW.registration_number = '' THEN
        NEW.registration_number := public.generate_registration_number();
    END IF;
    IF NEW.qr_token IS NULL OR NEW.qr_token = '' THEN
        NEW.qr_token := public.generate_secure_token();
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_registrations_auto_details ON public.registrations;
CREATE TRIGGER trg_registrations_auto_details
BEFORE INSERT ON public.registrations
FOR EACH ROW EXECUTE FUNCTION public.trg_auto_registration_details();

CREATE OR REPLACE FUNCTION public.trg_auto_certificate_details()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.certificate_number IS NULL OR NEW.certificate_number = '' THEN
        NEW.certificate_number := public.generate_certificate_number();
    END IF;
    IF NEW.verification_token IS NULL OR NEW.verification_token = '' THEN
        NEW.verification_token := public.generate_secure_token();
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_certificates_auto_details ON public.certificates;
CREATE TRIGGER trg_certificates_auto_details
BEFORE INSERT ON public.certificates
FOR EACH ROW EXECUTE FUNCTION public.trg_auto_certificate_details();

-- Event participant count sync
CREATE OR REPLACE FUNCTION public.update_event_participant_count()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'INSERT') THEN
        IF (NEW.registration_status = 'confirmed') THEN
            UPDATE public.events SET current_participants = current_participants + 1 WHERE id = NEW.event_id;
        END IF;
    ELSIF (TG_OP = 'UPDATE') THEN
        IF (OLD.registration_status <> 'confirmed' AND NEW.registration_status = 'confirmed') THEN
            UPDATE public.events SET current_participants = current_participants + 1 WHERE id = NEW.event_id;
        ELSIF (OLD.registration_status = 'confirmed' AND NEW.registration_status <> 'confirmed') THEN
            UPDATE public.events SET current_participants = GREATEST(0, current_participants - 1) WHERE id = NEW.event_id;
        END IF;
    ELSIF (TG_OP = 'DELETE') THEN
        IF (OLD.registration_status = 'confirmed') THEN
            UPDATE public.events SET current_participants = GREATEST(0, current_participants - 1) WHERE id = OLD.event_id;
        END IF;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_registrations_count_sync ON public.registrations;
CREATE TRIGGER trg_registrations_count_sync
AFTER INSERT OR UPDATE OR DELETE ON public.registrations
FOR EACH ROW EXECUTE FUNCTION public.update_event_participant_count();


-- =============================================================================
-- SECTION D: ADMIN SYNC & HARDENED ROW LEVEL SECURITY (RLS)
-- =============================================================================

-- Link existing admin profiles with Supabase Auth users by email
UPDATE public.admins a
SET auth_user_id = u.id
FROM auth.users u
WHERE LOWER(a.email) = LOWER(u.email)
  AND (a.auth_user_id IS NULL OR a.auth_user_id <> u.id);

-- Security definer admin check (supports auth_user_id, id, and email fallback)
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
    SELECT EXISTS (
        SELECT 1 FROM public.admins
        WHERE (
            auth_user_id = auth.uid()
            OR id = auth.uid()
            OR LOWER(email) = LOWER((SELECT email FROM auth.users WHERE id = auth.uid()))
        )
        AND is_active = true
    );
$$;

-- Enable RLS across all tables
ALTER TABLE public.admins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.event_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dance_styles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.participants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.participant_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.registrations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.registration_payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payment_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.competition_rounds ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.competition_round_participants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.event_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.certificate_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.certificates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gallery ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.banners ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sponsors ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.partners ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.guests_judges ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.contact_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.email_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.whatsapp_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.website_settings ENABLE ROW LEVEL SECURITY;

-- Admins
DROP POLICY IF EXISTS "Allow authenticated read own admin profile" ON public.admins;
CREATE POLICY "Allow authenticated read own admin profile" ON public.admins
    FOR SELECT TO authenticated
    USING (auth_user_id = auth.uid() OR id = auth.uid() OR LOWER(email) = LOWER((SELECT email FROM auth.users WHERE id = auth.uid())));

DROP POLICY IF EXISTS "Admins full management" ON public.admins;
CREATE POLICY "Admins full management" ON public.admins
    FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Event Categories
DROP POLICY IF EXISTS "Public read active categories" ON public.event_categories;
CREATE POLICY "Public read active categories" ON public.event_categories FOR SELECT TO public USING (is_active = true);
DROP POLICY IF EXISTS "Admins manage categories" ON public.event_categories;
CREATE POLICY "Admins manage categories" ON public.event_categories FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Dance Styles
DROP POLICY IF EXISTS "Public read active dance styles" ON public.dance_styles;
CREATE POLICY "Public read active dance styles" ON public.dance_styles FOR SELECT TO public USING (is_active = true);
DROP POLICY IF EXISTS "Admins manage dance styles" ON public.dance_styles;
CREATE POLICY "Admins manage dance styles" ON public.dance_styles FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Events
DROP POLICY IF EXISTS "Public read published events" ON public.events;
CREATE POLICY "Public read published events" ON public.events FOR SELECT TO public USING (is_published = true);
DROP POLICY IF EXISTS "Admins manage events" ON public.events;
CREATE POLICY "Admins manage events" ON public.events FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Participants (Hardened: users read own profile; public insert; admin full access)
DROP POLICY IF EXISTS "Public insert participant profile" ON public.participants;
CREATE POLICY "Public insert participant profile" ON public.participants FOR INSERT TO public WITH CHECK (true);
DROP POLICY IF EXISTS "Users read own participant profile" ON public.participants;
CREATE POLICY "Users read own participant profile" ON public.participants FOR SELECT TO authenticated USING (lower(email) = lower(auth.jwt() ->> 'email'));
DROP POLICY IF EXISTS "Admins manage participants" ON public.participants;
CREATE POLICY "Admins manage participants" ON public.participants FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Participant Documents
DROP POLICY IF EXISTS "Public upload participant document" ON public.participant_documents;
CREATE POLICY "Public upload participant document" ON public.participant_documents FOR INSERT TO public WITH CHECK (true);
DROP POLICY IF EXISTS "Admins manage participant documents" ON public.participant_documents;
CREATE POLICY "Admins manage participant documents" ON public.participant_documents FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Registrations (Hardened: users read own registrations; public insert; admin full access)
DROP POLICY IF EXISTS "Public create registration" ON public.registrations;
CREATE POLICY "Public create registration" ON public.registrations FOR INSERT TO public WITH CHECK (true);
DROP POLICY IF EXISTS "Public view registration by qr token" ON public.registrations;
DROP POLICY IF EXISTS "Users read own registrations" ON public.registrations;
CREATE POLICY "Users read own registrations" ON public.registrations FOR SELECT TO authenticated
    USING (participant_id IN (SELECT p.id FROM public.participants p WHERE lower(p.email) = lower(auth.jwt() ->> 'email')));
DROP POLICY IF EXISTS "Admins manage registrations" ON public.registrations;
CREATE POLICY "Admins manage registrations" ON public.registrations FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Registration Payments (Hardened: users read own payments; public insert; admin full access)
DROP POLICY IF EXISTS "Public insert payment record" ON public.registration_payments;
CREATE POLICY "Public insert payment record" ON public.registration_payments FOR INSERT TO public WITH CHECK (true);
DROP POLICY IF EXISTS "Public read payment record" ON public.registration_payments;
DROP POLICY IF EXISTS "Users read own payment records" ON public.registration_payments;
CREATE POLICY "Users read own payment records" ON public.registration_payments FOR SELECT TO authenticated
    USING (registration_id IN (
        SELECT r.id FROM public.registrations r
        JOIN public.participants p ON p.id = r.participant_id
        WHERE lower(p.email) = lower(auth.jwt() ->> 'email')
    ));
DROP POLICY IF EXISTS "Admins manage registration payments" ON public.registration_payments;
CREATE POLICY "Admins manage registration payments" ON public.registration_payments FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Payment Transactions
DROP POLICY IF EXISTS "Public insert payment transaction" ON public.payment_transactions;
CREATE POLICY "Public insert payment transaction" ON public.payment_transactions FOR INSERT TO public WITH CHECK (true);
DROP POLICY IF EXISTS "Admins manage payment transactions" ON public.payment_transactions;
CREATE POLICY "Admins manage payment transactions" ON public.payment_transactions FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Competition Rounds & Participants
DROP POLICY IF EXISTS "Public read competition_rounds" ON public.competition_rounds;
CREATE POLICY "Public read competition_rounds" ON public.competition_rounds FOR SELECT TO public USING (true);
DROP POLICY IF EXISTS "Admins full management competition_rounds" ON public.competition_rounds;
CREATE POLICY "Admins full management competition_rounds" ON public.competition_rounds FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Public read competition_round_participants" ON public.competition_round_participants;
CREATE POLICY "Public read competition_round_participants" ON public.competition_round_participants FOR SELECT TO public USING (true);
DROP POLICY IF EXISTS "Admins full management competition_round_participants" ON public.competition_round_participants;
CREATE POLICY "Admins full management competition_round_participants" ON public.competition_round_participants FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Event Results
DROP POLICY IF EXISTS "Public read event_results" ON public.event_results;
CREATE POLICY "Public read event_results" ON public.event_results FOR SELECT TO public USING (true);
DROP POLICY IF EXISTS "Admins full management event_results" ON public.event_results;
CREATE POLICY "Admins full management event_results" ON public.event_results FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Certificate Templates & Certificates
DROP POLICY IF EXISTS "Public read active templates" ON public.certificate_templates;
CREATE POLICY "Public read active templates" ON public.certificate_templates FOR SELECT TO public USING (is_active = true);
DROP POLICY IF EXISTS "Admins manage certificate_templates" ON public.certificate_templates;
CREATE POLICY "Admins manage certificate_templates" ON public.certificate_templates FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Public verify certificates" ON public.certificates;
CREATE POLICY "Public verify certificates" ON public.certificates FOR SELECT TO public USING (status = 'issued');
DROP POLICY IF EXISTS "Admins manage certificates" ON public.certificates;
CREATE POLICY "Admins manage certificates" ON public.certificates FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Gallery, Banners, Sponsors, Partners, Guests/Judges
DROP POLICY IF EXISTS "Public read published gallery" ON public.gallery;
CREATE POLICY "Public read published gallery" ON public.gallery FOR SELECT TO public USING (is_published = true);
DROP POLICY IF EXISTS "Admins manage gallery" ON public.gallery;
CREATE POLICY "Admins manage gallery" ON public.gallery FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Public read active banners" ON public.banners;
CREATE POLICY "Public read active banners" ON public.banners FOR SELECT TO public
    USING (is_active = true AND (start_date IS NULL OR start_date <= statement_timestamp()) AND (end_date IS NULL OR end_date >= statement_timestamp()));
DROP POLICY IF EXISTS "Admins manage banners" ON public.banners;
CREATE POLICY "Admins manage banners" ON public.banners FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Public read active sponsors" ON public.sponsors;
CREATE POLICY "Public read active sponsors" ON public.sponsors FOR SELECT TO public USING (is_active = true);
DROP POLICY IF EXISTS "Admins manage sponsors" ON public.sponsors;
CREATE POLICY "Admins manage sponsors" ON public.sponsors FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Public read active partners" ON public.partners;
CREATE POLICY "Public read active partners" ON public.partners FOR SELECT TO public USING (is_active = true);
DROP POLICY IF EXISTS "Admins manage partners" ON public.partners;
CREATE POLICY "Admins manage partners" ON public.partners FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Public read active guests_judges" ON public.guests_judges;
CREATE POLICY "Public read active guests_judges" ON public.guests_judges FOR SELECT TO public USING (is_active = true);
DROP POLICY IF EXISTS "Admins manage guests_judges" ON public.guests_judges;
CREATE POLICY "Admins manage guests_judges" ON public.guests_judges FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Contact Messages, Logs, Reports, Website Settings
DROP POLICY IF EXISTS "Public submit contact message" ON public.contact_messages;
CREATE POLICY "Public submit contact message" ON public.contact_messages FOR INSERT TO public WITH CHECK (true);
DROP POLICY IF EXISTS "Admins manage contact messages" ON public.contact_messages;
CREATE POLICY "Admins manage contact messages" ON public.contact_messages FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Admins view email logs" ON public.email_logs;
CREATE POLICY "Admins view email logs" ON public.email_logs FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Admins view whatsapp logs" ON public.whatsapp_logs;
CREATE POLICY "Admins view whatsapp logs" ON public.whatsapp_logs FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Admins access reports" ON public.reports;
CREATE POLICY "Admins access reports" ON public.reports FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Public read website settings" ON public.website_settings;
CREATE POLICY "Public read website settings" ON public.website_settings FOR SELECT TO public USING (true);
DROP POLICY IF EXISTS "Admins manage website settings" ON public.website_settings;
CREATE POLICY "Admins manage website settings" ON public.website_settings FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Notifications & Messages
DROP POLICY IF EXISTS "Users read own notifications" ON public.notifications;
CREATE POLICY "Users read own notifications" ON public.notifications FOR SELECT TO authenticated
    USING (
        user_id = auth.uid()
        OR admin_id = auth.uid()
        OR participant_id IN (SELECT id FROM public.participants WHERE LOWER(email) = LOWER(auth.jwt() ->> 'email'))
    );
DROP POLICY IF EXISTS "Admins view notifications" ON public.notifications;
DROP POLICY IF EXISTS "Admins manage notifications" ON public.notifications;
DROP POLICY IF EXISTS "Admins full management notifications" ON public.notifications;
CREATE POLICY "Admins manage notifications" ON public.notifications FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Users read own messages" ON public.messages;
CREATE POLICY "Users read own messages" ON public.messages FOR SELECT TO authenticated
    USING (
        recipient_id = auth.uid()
        OR participant_id IN (SELECT id FROM public.participants WHERE LOWER(email) = LOWER(auth.jwt() ->> 'email'))
    );
DROP POLICY IF EXISTS "Admins full management messages" ON public.messages;
CREATE POLICY "Admins full management messages" ON public.messages FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());


-- =============================================================================
-- SECTION E: STORAGE BUCKETS, STORAGE POLICIES & REALTIME
-- =============================================================================

INSERT INTO storage.buckets (id, name, public)
VALUES
    ('event-banners', 'event-banners', true),
    ('participant-photos', 'participant-photos', false),
    ('id-proofs', 'id-proofs', false),
    ('dance-videos', 'dance-videos', false),
    ('music-tracks', 'music-tracks', false),
    ('payment-screenshots', 'payment-screenshots', false),
    ('gallery', 'gallery', true),
    ('certificates', 'certificates', true),
    ('website-assets', 'website-assets', true)
ON CONFLICT (id) DO UPDATE SET public = EXCLUDED.public;

DROP POLICY IF EXISTS "Public Read Access for Public Storage Buckets" ON storage.objects;
CREATE POLICY "Public Read Access for Public Storage Buckets" ON storage.objects
    FOR SELECT TO public
    USING (bucket_id IN ('event-banners', 'gallery', 'certificates', 'website-assets'));

DROP POLICY IF EXISTS "Public Upload Access for Registration Storage Buckets" ON storage.objects;
CREATE POLICY "Public Upload Access for Registration Storage Buckets" ON storage.objects
    FOR INSERT TO public
    WITH CHECK (bucket_id IN ('participant-photos', 'id-proofs', 'dance-videos', 'music-tracks', 'payment-screenshots'));

DROP POLICY IF EXISTS "Admin Full Access for Storage Objects" ON storage.objects;
CREATE POLICY "Admin Full Access for Storage Objects" ON storage.objects
    FOR ALL TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

-- Enable Realtime for notifications if publication exists
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.notifications;
    END IF;
EXCEPTION
    WHEN OTHERS THEN NULL;
END $$;

NOTIFY pgrst, 'reload schema';
