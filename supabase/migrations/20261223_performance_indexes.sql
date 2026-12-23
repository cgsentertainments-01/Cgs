-- Migration: Additional performance indexes identified during query audit
CREATE INDEX IF NOT EXISTS idx_events_slug ON public.events(slug);
CREATE INDEX IF NOT EXISTS idx_registrations_reg_number ON public.registrations(registration_number);
CREATE INDEX IF NOT EXISTS idx_event_results_participant_id ON public.event_results(participant_id);
CREATE INDEX IF NOT EXISTS idx_participant_documents_participant_id ON public.participant_documents(participant_id);
