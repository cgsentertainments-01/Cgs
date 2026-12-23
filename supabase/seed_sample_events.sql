-- =============================================================================
-- CGS ENTERTAINMENTS - SAMPLE EVENTS SEED
-- =============================================================================
-- Adds 6 published sample events and 4 upcoming sample events (plus any missing
-- categories) so the full event experience can be demonstrated.
-- Run in the Supabase SQL editor.
--
-- Safe to re-run: categories and events are inserted with ON CONFLICT (slug)
-- DO NOTHING, so existing rows (including real events) are never overwritten and
-- no duplicates are created.
--
-- Posters are served from public/images/events/*.webp.
-- Every sample event is tagged form_config.extra.is_sample = true. To remove them:
--   DELETE FROM public.events WHERE form_config->'extra'->>'is_sample' = 'true';
-- =============================================================================

BEGIN;

-- 1. Categories used by the sample events (existing slugs are left untouched)
INSERT INTO public.event_categories (name, slug, description, is_active, display_order) VALUES
  ('Music', 'music', 'Instrumental, band and live music performances', true, 5),
  ('Comedy', 'comedy', 'Stand-up, improv and comedy shows', true, 20),
  ('Festival', 'festival', 'College fests and cultural celebrations', true, 21),
  ('Dance', 'dance', 'Dance competitions and showcases', true, 1),
  ('Special Event', 'special-event', 'Celebrity appearances and exclusive experiences', true, 22),
  ('Entertainment', 'entertainment', 'Nightlife, DJ nights and live entertainment', true, 23)
ON CONFLICT (slug) DO NOTHING;

-- 2. Sample events
-- Live Music Night (Hyderabad, 2027-01-16)
INSERT INTO public.events (title, slug, short_description, description, category_id, event_date, registration_start_date, registration_deadline, venue, address, city, state, pincode, banner_image, thumbnail_image, mobile_banner_image, registration_fee, max_participants, current_participants, status, event_type, is_featured, is_published, rules_regulations, terms_conditions, registration_type, payment_required, currency, refund_policy, schedule, contact_info, homepage_settings, seo, form_config, participation_categories, dance_styles, required_documents)
VALUES (
  'Live Music Night',
  'live-music-night-hyderabad-2027',
  'An evening of live indie, rock and Bollywood unplugged sets under the stars.',
  'Live Music Night brings together four of South India''s most exciting independent acts for one open-air evening. Expect soulful unplugged Bollywood covers, high-energy indie rock and a closing jam where the bands share the stage. Food stalls and a chill-out lounge open with the gates, so come early, grab a spot near the stage and stay for the encore.',
  (SELECT id FROM public.event_categories WHERE slug = 'music'),
  '2027-01-16T19:00:00+05:30'::timestamptz,
  '2026-12-10T10:00:00+05:30'::timestamptz,
  '2027-01-14T23:59:00+05:30'::timestamptz,
  'CGS Open-Air Amphitheatre',
  'Road No. 36, Jubilee Hills',
  'Hyderabad',
  'Telangana',
  '500033',
  '/images/events/live-music-night.webp',
  '/images/events/live-music-night.webp',
  '/images/events/live-music-night.webp',
  799,
  600,
  0,
  'registration_open',
  'published',
  true,
  true,
  'Entry for ages 12 and above; under-16s must be accompanied by an adult. Outside food, glass bottles and professional cameras are not allowed. Re-entry is not permitted.',
  'Entry for ages 12 and above; under-16s must be accompanied by an adult. Outside food, glass bottles and professional cameras are not allowed. Re-entry is not permitted.',
  'individual',
  true,
  'INR',
  'Tickets are non-refundable but can be transferred to another person up to 48 hours before the event by writing to the CGS team.',
  '[{"time": "06:00 PM", "activity": "Gates open, food stalls"}, {"time": "07:00 PM", "activity": "Opening unplugged set"}, {"time": "08:15 PM", "activity": "Indie rock headliner"}, {"time": "10:00 PM", "activity": "All-artist closing jam"}]'::jsonb,
  '{"name": "CGS Event Team", "phone": "+91 98765 43210", "email": "cgsentertainments01@gmail.com"}'::jsonb,
  '{"show_on_homepage": true, "is_featured": true}'::jsonb,
  '{"title": "Live Music Night | CGS Entertainments", "description": "An evening of live indie, rock and Bollywood unplugged sets under the stars."}'::jsonb,
  '{"basicFields": [{"id": "fullName", "label": "Full Name", "enabled": true, "required": true, "order": 1}, {"id": "dob", "label": "Date of Birth", "enabled": false, "required": false, "order": 2}, {"id": "gender", "label": "Gender", "enabled": false, "required": false, "order": 3}, {"id": "phone", "label": "Phone Number", "enabled": true, "required": true, "order": 4}, {"id": "email", "label": "Email Address", "enabled": true, "required": true, "order": 5}, {"id": "address", "label": "Address", "enabled": false, "required": false, "order": 6}, {"id": "photo", "label": "Passport-size Photo", "enabled": false, "required": false, "order": 7}], "customFields": [], "participationTypes": [{"id": "general", "name": "General Admission", "minParticipants": 1, "maxParticipants": 1, "fee": 799, "isActive": true, "order": 1}, {"id": "group4", "name": "Group of 4", "minParticipants": 4, "maxParticipants": 4, "fee": 2899, "isActive": true, "order": 2}], "teamSettings": {"allowTeamName": false, "teamNameRequired": false, "allowTeamLeader": false, "teamLeaderRequired": false, "allowTeamContact": false, "teamContactRequired": false}, "documents": [], "extra": {"event_start_time": "07:00 PM", "event_end_time": "10:30 PM", "timezone": "Asia/Kolkata (IST)", "is_sample": true}}'::jsonb,
  '["General Admission", "Group of 4"]'::jsonb,
  '[]'::jsonb,
  '[]'::jsonb
)
ON CONFLICT (slug) DO NOTHING;

-- Stand-Up Comedy Night (Bengaluru, 2027-01-23)
INSERT INTO public.events (title, slug, short_description, description, category_id, event_date, registration_start_date, registration_deadline, venue, address, city, state, pincode, banner_image, thumbnail_image, mobile_banner_image, registration_fee, max_participants, current_participants, status, event_type, is_featured, is_published, rules_regulations, terms_conditions, registration_type, payment_required, currency, refund_policy, schedule, contact_info, homepage_settings, seo, form_config, participation_categories, dance_styles, required_documents)
VALUES (
  'Stand-Up Comedy Night',
  'stand-up-comedy-night-bengaluru-2027',
  'Ninety minutes of fresh stand-up from three touring comics and a surprise headliner.',
  'Stand-Up Comedy Night is an intimate, seated show featuring three of the country''s sharpest touring comedians, each trying out brand-new material, followed by a surprise headliner. Humour ranges across office life, family WhatsApp groups and city traffic. The show is in English and Hindi and contains mild adult language.',
  (SELECT id FROM public.event_categories WHERE slug = 'comedy'),
  '2027-01-23T20:00:00+05:30'::timestamptz,
  '2026-12-10T10:00:00+05:30'::timestamptz,
  '2027-01-22T18:00:00+05:30'::timestamptz,
  'CGS Black Box Theatre',
  '100 Feet Road, Indiranagar',
  'Bengaluru',
  'Karnataka',
  '560038',
  '/images/events/stand-up-comedy-night.webp',
  '/images/events/stand-up-comedy-night.webp',
  '/images/events/stand-up-comedy-night.webp',
  499,
  220,
  0,
  'registration_open',
  'published',
  false,
  true,
  'Recommended for ages 16 and above. Recording of any kind is strictly prohibited. Latecomers will be seated at a suitable break.',
  'Recommended for ages 16 and above. Recording of any kind is strictly prohibited. Latecomers will be seated at a suitable break.',
  'individual',
  true,
  'INR',
  'Tickets are non-refundable but can be transferred to another person up to 48 hours before the event by writing to the CGS team.',
  '[{"time": "07:30 PM", "activity": "Doors open"}, {"time": "08:00 PM", "activity": "Opening acts"}, {"time": "09:00 PM", "activity": "Headliner"}]'::jsonb,
  '{"name": "CGS Event Team", "phone": "+91 98765 43210", "email": "cgsentertainments01@gmail.com"}'::jsonb,
  '{"show_on_homepage": true, "is_featured": false}'::jsonb,
  '{"title": "Stand-Up Comedy Night | CGS Entertainments", "description": "Ninety minutes of fresh stand-up from three touring comics and a surprise headliner."}'::jsonb,
  '{"basicFields": [{"id": "fullName", "label": "Full Name", "enabled": true, "required": true, "order": 1}, {"id": "dob", "label": "Date of Birth", "enabled": false, "required": false, "order": 2}, {"id": "gender", "label": "Gender", "enabled": false, "required": false, "order": 3}, {"id": "phone", "label": "Phone Number", "enabled": true, "required": true, "order": 4}, {"id": "email", "label": "Email Address", "enabled": true, "required": true, "order": 5}, {"id": "address", "label": "Address", "enabled": false, "required": false, "order": 6}, {"id": "photo", "label": "Passport-size Photo", "enabled": false, "required": false, "order": 7}], "customFields": [], "participationTypes": [{"id": "general", "name": "General Admission", "minParticipants": 1, "maxParticipants": 1, "fee": 499, "isActive": true, "order": 1}, {"id": "group4", "name": "Group of 4", "minParticipants": 4, "maxParticipants": 4, "fee": 1799, "isActive": true, "order": 2}], "teamSettings": {"allowTeamName": false, "teamNameRequired": false, "allowTeamLeader": false, "teamLeaderRequired": false, "allowTeamContact": false, "teamContactRequired": false}, "documents": [], "extra": {"event_start_time": "08:00 PM", "event_end_time": "09:45 PM", "timezone": "Asia/Kolkata (IST)", "is_sample": true}}'::jsonb,
  '["General Admission", "Group of 4"]'::jsonb,
  '[]'::jsonb,
  '[]'::jsonb
)
ON CONFLICT (slug) DO NOTHING;

-- College Cultural Fest (Visakhapatnam, 2027-02-06)
INSERT INTO public.events (title, slug, short_description, description, category_id, event_date, registration_start_date, registration_deadline, venue, address, city, state, pincode, banner_image, thumbnail_image, mobile_banner_image, registration_fee, max_participants, current_participants, status, event_type, is_featured, is_published, rules_regulations, terms_conditions, registration_type, payment_required, currency, refund_policy, schedule, contact_info, homepage_settings, seo, form_config)
VALUES (
  'College Cultural Fest',
  'college-cultural-fest-visakhapatnam-2027',
  'A two-day inter-college fest with dance, music, fashion and theatre competitions.',
  'The College Cultural Fest invites students from colleges across Andhra Pradesh and Telangana to compete across dance, singing, fashion walk, street play and battle-of-bands categories. Winners take home trophies, certificates and cash prizes, and every participant receives a participation certificate. Evenings close with a pro-show for all registered participants.',
  (SELECT id FROM public.event_categories WHERE slug = 'festival'),
  '2027-02-06T09:30:00+05:30'::timestamptz,
  '2026-12-12T10:00:00+05:30'::timestamptz,
  '2027-01-30T23:59:00+05:30'::timestamptz,
  'CGS Convention Grounds',
  'Beach Road, Siripuram',
  'Visakhapatnam',
  'Andhra Pradesh',
  '530003',
  '/images/events/college-cultural-fest.webp',
  '/images/events/college-cultural-fest.webp',
  '/images/events/college-cultural-fest.webp',
  299,
  1500,
  0,
  'registration_open',
  'published',
  true,
  true,
  'Open to students with a valid college ID. Each participant may enter up to two competitions. Judges'' decisions are final.',
  'Open to students with a valid college ID. Each participant may enter up to two competitions. Judges'' decisions are final.',
  'individual',
  true,
  'INR',
  'Tickets are non-refundable but can be transferred to another person up to 48 hours before the event by writing to the CGS team.',
  '[{"time": "09:30 AM", "activity": "Registration and inauguration"}, {"time": "11:00 AM", "activity": "Preliminary rounds"}, {"time": "04:00 PM", "activity": "Finals"}, {"time": "07:30 PM", "activity": "Pro-show and prize distribution"}]'::jsonb,
  '{"name": "CGS Event Team", "phone": "+91 98765 43210", "email": "cgsentertainments01@gmail.com"}'::jsonb,
  '{"show_on_homepage": true, "is_featured": true}'::jsonb,
  '{"title": "College Cultural Fest | CGS Entertainments", "description": "A two-day inter-college fest with dance, music, fashion and theatre competitions."}'::jsonb,
  '{"extra": {"event_start_time": "09:30 AM", "event_end_time": "09:00 PM", "timezone": "Asia/Kolkata (IST)", "is_sample": true, "prize_pool": "₹1,00,000", "event_end_date": "2027-02-07"}}'::jsonb
)
ON CONFLICT (slug) DO NOTHING;

-- Grand Dance Celebration (Hyderabad, 2027-02-20)
INSERT INTO public.events (title, slug, short_description, description, category_id, event_date, registration_start_date, registration_deadline, venue, address, city, state, pincode, banner_image, thumbnail_image, mobile_banner_image, registration_fee, max_participants, current_participants, status, event_type, is_featured, is_published, rules_regulations, terms_conditions, registration_type, payment_required, currency, refund_policy, schedule, contact_info, homepage_settings, seo, form_config)
VALUES (
  'Grand Dance Celebration',
  'grand-dance-celebration-hyderabad-2027',
  'Solo, duo and group dance competition across classical, hip hop, Bollywood and folk styles.',
  'The Grand Dance Celebration is CGS Entertainments'' flagship dance competition. Dancers of all ages compete in solo, duo, trio and group categories across classical, contemporary, hip hop, Bollywood and folk styles, judged by a panel of choreographers. Top performers win trophies, cash prizes and a showcase slot at the next CGS mega event.',
  (SELECT id FROM public.event_categories WHERE slug = 'dance'),
  '2027-02-20T10:00:00+05:30'::timestamptz,
  '2026-12-12T10:00:00+05:30'::timestamptz,
  '2027-02-12T23:59:00+05:30'::timestamptz,
  'CGS Grand Hall',
  'HITEC City Main Road, Madhapur',
  'Hyderabad',
  'Telangana',
  '500081',
  '/images/events/grand-dance-celebration.webp',
  '/images/events/grand-dance-celebration.webp',
  '/images/events/grand-dance-celebration.webp',
  999,
  400,
  0,
  'registration_open',
  'published',
  true,
  true,
  'Solo performances up to 3 minutes, group performances up to 5 minutes. Music must be submitted in MP3 format before the deadline. No fire, water or glitter props on stage.',
  'Solo performances up to 3 minutes, group performances up to 5 minutes. Music must be submitted in MP3 format before the deadline. No fire, water or glitter props on stage.',
  'individual',
  true,
  'INR',
  'Tickets are non-refundable but can be transferred to another person up to 48 hours before the event by writing to the CGS team.',
  '[{"time": "10:00 AM", "activity": "Junior solo rounds"}, {"time": "01:00 PM", "activity": "Duo and trio rounds"}, {"time": "04:00 PM", "activity": "Group finals"}, {"time": "07:00 PM", "activity": "Results and awards"}]'::jsonb,
  '{"name": "CGS Event Team", "phone": "+91 98765 43210", "email": "cgsentertainments01@gmail.com"}'::jsonb,
  '{"show_on_homepage": true, "is_featured": true}'::jsonb,
  '{"title": "Grand Dance Celebration | CGS Entertainments", "description": "Solo, duo and group dance competition across classical, hip hop, Bollywood and folk styles."}'::jsonb,
  '{"extra": {"event_start_time": "10:00 AM", "event_end_time": "08:00 PM", "timezone": "Asia/Kolkata (IST)", "is_sample": true, "prize_pool": "₹75,000"}}'::jsonb
)
ON CONFLICT (slug) DO NOTHING;

-- Celebrity Meet & Greet (Chennai, 2027-03-06)
INSERT INTO public.events (title, slug, short_description, description, category_id, event_date, registration_start_date, registration_deadline, venue, address, city, state, pincode, banner_image, thumbnail_image, mobile_banner_image, registration_fee, max_participants, current_participants, status, event_type, is_featured, is_published, rules_regulations, terms_conditions, registration_type, payment_required, currency, refund_policy, schedule, contact_info, homepage_settings, seo, form_config, participation_categories, dance_styles, required_documents)
VALUES (
  'Celebrity Meet & Greet',
  'celebrity-meet-and-greet-chennai-2027',
  'An exclusive afternoon with a celebrity guest: live Q&A, photo opportunity and autographs.',
  'Spend an afternoon up close with a celebrity guest from film and television. The session opens with a moderated Q&A, followed by a guided meet-and-greet line where every ticket holder gets a personal photo and an autograph. The celebrity guest will be announced on the CGS Entertainments social channels two weeks before the event.',
  (SELECT id FROM public.event_categories WHERE slug = 'special-event'),
  '2027-03-06T15:00:00+05:30'::timestamptz,
  '2026-12-12T10:00:00+05:30'::timestamptz,
  '2027-03-03T23:59:00+05:30'::timestamptz,
  'CGS Star Lounge',
  'Anna Salai, Teynampet',
  'Chennai',
  'Tamil Nadu',
  '600018',
  '/images/events/celebrity-meet-and-greet.webp',
  '/images/events/celebrity-meet-and-greet.webp',
  '/images/events/celebrity-meet-and-greet.webp',
  1499,
  150,
  0,
  'registration_open',
  'published',
  false,
  true,
  'One photo and one autograph per ticket. Gifts for the guest must be handed to event staff. Security checks apply at entry.',
  'One photo and one autograph per ticket. Gifts for the guest must be handed to event staff. Security checks apply at entry.',
  'individual',
  true,
  'INR',
  'Tickets are non-refundable but can be transferred to another person up to 48 hours before the event by writing to the CGS team.',
  '[{"time": "02:30 PM", "activity": "Check-in"}, {"time": "03:00 PM", "activity": "Moderated Q&A"}, {"time": "04:00 PM", "activity": "Photo and autograph line"}]'::jsonb,
  '{"name": "CGS Event Team", "phone": "+91 98765 43210", "email": "cgsentertainments01@gmail.com"}'::jsonb,
  '{"show_on_homepage": true, "is_featured": false}'::jsonb,
  '{"title": "Celebrity Meet & Greet | CGS Entertainments", "description": "An exclusive afternoon with a celebrity guest: live Q&A, photo opportunity and autographs."}'::jsonb,
  '{"basicFields": [{"id": "fullName", "label": "Full Name", "enabled": true, "required": true, "order": 1}, {"id": "dob", "label": "Date of Birth", "enabled": false, "required": false, "order": 2}, {"id": "gender", "label": "Gender", "enabled": false, "required": false, "order": 3}, {"id": "phone", "label": "Phone Number", "enabled": true, "required": true, "order": 4}, {"id": "email", "label": "Email Address", "enabled": true, "required": true, "order": 5}, {"id": "address", "label": "Address", "enabled": false, "required": false, "order": 6}, {"id": "photo", "label": "Passport-size Photo", "enabled": false, "required": false, "order": 7}], "customFields": [], "participationTypes": [{"id": "general", "name": "Meet & Greet Pass", "minParticipants": 1, "maxParticipants": 1, "fee": 1499, "isActive": true, "order": 1}, {"id": "group4", "name": "Group of 4", "minParticipants": 4, "maxParticipants": 4, "fee": 5499, "isActive": true, "order": 2}], "teamSettings": {"allowTeamName": false, "teamNameRequired": false, "allowTeamLeader": false, "teamLeaderRequired": false, "allowTeamContact": false, "teamContactRequired": false}, "documents": [], "extra": {"event_start_time": "03:00 PM", "event_end_time": "06:00 PM", "timezone": "Asia/Kolkata (IST)", "is_sample": true}}'::jsonb,
  '["Meet & Greet Pass", "Group of 4"]'::jsonb,
  '[]'::jsonb,
  '[]'::jsonb
)
ON CONFLICT (slug) DO NOTHING;

-- DJ Night Experience (Hyderabad, 2027-03-13)
INSERT INTO public.events (title, slug, short_description, description, category_id, event_date, registration_start_date, registration_deadline, venue, address, city, state, pincode, banner_image, thumbnail_image, mobile_banner_image, registration_fee, max_participants, current_participants, status, event_type, is_featured, is_published, rules_regulations, terms_conditions, registration_type, payment_required, currency, refund_policy, schedule, contact_info, homepage_settings, seo, form_config, participation_categories, dance_styles, required_documents)
VALUES (
  'DJ Night Experience',
  'dj-night-experience-hyderabad-2027',
  'A late-night EDM and Bollywood remix party with a full laser and light show.',
  'DJ Night Experience turns the arena into a club for one night, with back-to-back sets of EDM, house and Bollywood remixes, a full laser and LED production and a dedicated dance floor. Two resident DJs warm up the crowd before the headline set at 10 PM.',
  (SELECT id FROM public.event_categories WHERE slug = 'entertainment'),
  '2027-03-13T20:00:00+05:30'::timestamptz,
  '2026-12-12T10:00:00+05:30'::timestamptz,
  '2027-03-12T20:00:00+05:30'::timestamptz,
  'CGS Arena',
  'Gachibowli Stadium Road, Gachibowli',
  'Hyderabad',
  'Telangana',
  '500032',
  '/images/events/dj-night-experience.webp',
  '/images/events/dj-night-experience.webp',
  '/images/events/dj-night-experience.webp',
  999,
  800,
  0,
  'registration_open',
  'published',
  true,
  true,
  'Strictly 18+ with valid photo ID. No re-entry. The organisers reserve the right of admission.',
  'Strictly 18+ with valid photo ID. No re-entry. The organisers reserve the right of admission.',
  'individual',
  true,
  'INR',
  'Tickets are non-refundable but can be transferred to another person up to 48 hours before the event by writing to the CGS team.',
  '[{"time": "08:00 PM", "activity": "Warm-up sets"}, {"time": "10:00 PM", "activity": "Headline DJ set"}, {"time": "11:30 PM", "activity": "Close"}]'::jsonb,
  '{"name": "CGS Event Team", "phone": "+91 98765 43210", "email": "cgsentertainments01@gmail.com"}'::jsonb,
  '{"show_on_homepage": true, "is_featured": true}'::jsonb,
  '{"title": "DJ Night Experience | CGS Entertainments", "description": "A late-night EDM and Bollywood remix party with a full laser and light show."}'::jsonb,
  '{"basicFields": [{"id": "fullName", "label": "Full Name", "enabled": true, "required": true, "order": 1}, {"id": "dob", "label": "Date of Birth", "enabled": false, "required": false, "order": 2}, {"id": "gender", "label": "Gender", "enabled": false, "required": false, "order": 3}, {"id": "phone", "label": "Phone Number", "enabled": true, "required": true, "order": 4}, {"id": "email", "label": "Email Address", "enabled": true, "required": true, "order": 5}, {"id": "address", "label": "Address", "enabled": false, "required": false, "order": 6}, {"id": "photo", "label": "Passport-size Photo", "enabled": false, "required": false, "order": 7}], "customFields": [], "participationTypes": [{"id": "general", "name": "General Admission", "minParticipants": 1, "maxParticipants": 1, "fee": 999, "isActive": true, "order": 1}, {"id": "group4", "name": "Group of 4", "minParticipants": 4, "maxParticipants": 4, "fee": 3499, "isActive": true, "order": 2}], "teamSettings": {"allowTeamName": false, "teamNameRequired": false, "allowTeamLeader": false, "teamLeaderRequired": false, "allowTeamContact": false, "teamContactRequired": false}, "documents": [], "extra": {"event_start_time": "08:00 PM", "event_end_time": "11:30 PM", "timezone": "Asia/Kolkata (IST)", "is_sample": true}}'::jsonb,
  '["General Admission", "Group of 4"]'::jsonb,
  '[]'::jsonb,
  '[]'::jsonb
)
ON CONFLICT (slug) DO NOTHING;

-- 3. Sample upcoming events (shown in the Upcoming Events / Coming Soon section)
-- Summer Beats Music Festival (Hyderabad, 2027-04-17)
INSERT INTO public.events (title, slug, short_description, description, category_id, event_date, registration_start_date, registration_deadline, venue, address, city, state, pincode, banner_image, thumbnail_image, mobile_banner_image, registration_fee, max_participants, current_participants, status, event_type, is_featured, is_published, rules_regulations, terms_conditions, registration_type, payment_required, currency, refund_policy, schedule, contact_info, homepage_settings, seo, form_config, participation_categories, dance_styles, required_documents)
VALUES (
  'Summer Beats Music Festival',
  'summer-beats-music-festival-hyderabad-2027',
  'Two stages of live indie bands, acoustic sets and summer evening food pop-ups.',
  'Summer Beats Music Festival brings together emerging indie bands, singer-songwriters and acoustic ensembles for an open-air weekend celebration. Registrations open soon with early-bird passes for solo visitors and groups.',
  (SELECT id FROM public.event_categories WHERE slug = 'music'),
  '2027-04-17T17:30:00+05:30'::timestamptz,
  '2027-02-15T10:00:00+05:30'::timestamptz,
  '2027-04-14T23:59:00+05:30'::timestamptz,
  'CGS Open-Air Amphitheatre',
  'Road No. 36, Jubilee Hills',
  'Hyderabad',
  'Telangana',
  '500033',
  '/images/events/live-music-night.webp',
  '/images/events/live-music-night.webp',
  '/images/events/live-music-night.webp',
  699,
  800,
  0,
  'upcoming',
  'upcoming',
  false,
  true,
  'Entry for ages 12 and above; under-16s must be accompanied by an adult.',
  'Entry for ages 12 and above; under-16s must be accompanied by an adult.',
  'individual',
  true,
  'INR',
  'Tickets are non-refundable but can be transferred to another person up to 48 hours before the event.',
  '[{"time": "05:30 PM", "activity": "Gates open"}, {"time": "06:30 PM", "activity": "Acoustic showcase"}, {"time": "08:30 PM", "activity": "Main stage headliners"}]'::jsonb,
  '{"name": "CGS Event Team", "phone": "+91 98765 43210", "email": "cgsentertainments01@gmail.com"}'::jsonb,
  '{"show_on_homepage": true, "is_featured": false}'::jsonb,
  '{"title": "Summer Beats Music Festival | CGS Entertainments", "description": "Two stages of live indie bands, acoustic sets and summer evening food pop-ups."}'::jsonb,
  '{"extra": {"event_start_time": "05:30 PM", "event_end_time": "10:30 PM", "timezone": "Asia/Kolkata (IST)", "is_sample": true}}'::jsonb,
  '["General Admission"]'::jsonb,
  '[]'::jsonb,
  '[]'::jsonb
)
ON CONFLICT (slug) DO NOTHING;

-- All-India Street Dance Clash (Bengaluru, 2027-05-01)
INSERT INTO public.events (title, slug, short_description, description, category_id, event_date, registration_start_date, registration_deadline, venue, address, city, state, pincode, banner_image, thumbnail_image, mobile_banner_image, registration_fee, max_participants, current_participants, status, event_type, is_featured, is_published, rules_regulations, terms_conditions, registration_type, payment_required, currency, refund_policy, schedule, contact_info, homepage_settings, seo, form_config, participation_categories, dance_styles, required_documents)
VALUES (
  'All-India Street Dance Clash',
  'all-india-street-dance-clash-bengaluru-2027',
  'High-energy 1v1 and crew street dance battles across hip hop, popping, locking and breaking.',
  'All-India Street Dance Clash pits top street dancers and crews against each other in knockout cyphers and main-stage battles. Audition and crew registration dates will open shortly.',
  (SELECT id FROM public.event_categories WHERE slug = 'dance'),
  '2027-05-01T11:00:00+05:30'::timestamptz,
  '2027-03-01T10:00:00+05:30'::timestamptz,
  '2027-04-25T23:59:00+05:30'::timestamptz,
  'CGS Grand Hall',
  '100 Feet Road, Indiranagar',
  'Bengaluru',
  'Karnataka',
  '560038',
  '/images/events/grand-dance-celebration.webp',
  '/images/events/grand-dance-celebration.webp',
  '/images/events/grand-dance-celebration.webp',
  799,
  500,
  0,
  'upcoming',
  'upcoming',
  false,
  true,
  'Open to soloists and crews of 4 to 8 members. Clean footwear required on the battle floor.',
  'Open to soloists and crews of 4 to 8 members. Clean footwear required on the battle floor.',
  'individual',
  true,
  'INR',
  'Tickets are non-refundable but can be transferred to another person up to 48 hours before the event.',
  '[{"time": "11:00 AM", "activity": "Cypher qualifiers"}, {"time": "03:00 PM", "activity": "1v1 knockouts"}, {"time": "06:30 PM", "activity": "Crew finals"}]'::jsonb,
  '{"name": "CGS Event Team", "phone": "+91 98765 43210", "email": "cgsentertainments01@gmail.com"}'::jsonb,
  '{"show_on_homepage": true, "is_featured": false}'::jsonb,
  '{"title": "All-India Street Dance Clash | CGS Entertainments", "description": "High-energy 1v1 and crew street dance battles across hip hop, popping, locking and breaking."}'::jsonb,
  '{"extra": {"event_start_time": "11:00 AM", "event_end_time": "08:30 PM", "timezone": "Asia/Kolkata (IST)", "is_sample": true, "prize_pool": "₹1,50,000"}}'::jsonb,
  '["Solo Battle", "Crew Battle"]'::jsonb,
  '["Hip Hop", "Popping", "Locking", "Breaking"]'::jsonb,
  '[]'::jsonb
)
ON CONFLICT (slug) DO NOTHING;

-- Youth Comedy & Improv Showcase (Chennai, 2027-05-15)
INSERT INTO public.events (title, slug, short_description, description, category_id, event_date, registration_start_date, registration_deadline, venue, address, city, state, pincode, banner_image, thumbnail_image, mobile_banner_image, registration_fee, max_participants, current_participants, status, event_type, is_featured, is_published, rules_regulations, terms_conditions, registration_type, payment_required, currency, refund_policy, schedule, contact_info, homepage_settings, seo, form_config, participation_categories, dance_styles, required_documents)
VALUES (
  'Youth Comedy & Improv Showcase',
  'youth-comedy-improv-showcase-chennai-2027',
  'An evening of fresh stand-up sets, crowd-work improv games and campus comedy talent.',
  'Youth Comedy & Improv Showcase spotlights rising stand-up comics and improv troupes in an intimate theatre setting. Registration for audience passes and open-mic slots opens soon.',
  (SELECT id FROM public.event_categories WHERE slug = 'comedy'),
  '2027-05-15T19:30:00+05:30'::timestamptz,
  '2027-03-15T10:00:00+05:30'::timestamptz,
  '2027-05-12T23:59:00+05:30'::timestamptz,
  'CGS Black Box Theatre',
  'Anna Salai, Teynampet',
  'Chennai',
  'Tamil Nadu',
  '600018',
  '/images/events/stand-up-comedy-night.webp',
  '/images/events/stand-up-comedy-night.webp',
  '/images/events/stand-up-comedy-night.webp',
  449,
  250,
  0,
  'upcoming',
  'upcoming',
  false,
  true,
  'Recommended for ages 16 and above. No recording allowed inside the auditorium.',
  'Recommended for ages 16 and above. No recording allowed inside the auditorium.',
  'individual',
  true,
  'INR',
  'Tickets are non-refundable but can be transferred to another person up to 48 hours before the event.',
  '[{"time": "07:00 PM", "activity": "Doors open"}, {"time": "07:30 PM", "activity": "Improv showcase"}, {"time": "08:45 PM", "activity": "Headliner stand-up"}]'::jsonb,
  '{"name": "CGS Event Team", "phone": "+91 98765 43210", "email": "cgsentertainments01@gmail.com"}'::jsonb,
  '{"show_on_homepage": true, "is_featured": false}'::jsonb,
  '{"title": "Youth Comedy & Improv Showcase | CGS Entertainments", "description": "An evening of fresh stand-up sets, crowd-work improv games and campus comedy talent."}'::jsonb,
  '{"extra": {"event_start_time": "07:30 PM", "event_end_time": "09:45 PM", "timezone": "Asia/Kolkata (IST)", "is_sample": true}}'::jsonb,
  '["General Admission"]'::jsonb,
  '[]'::jsonb,
  '[]'::jsonb
)
ON CONFLICT (slug) DO NOTHING;

-- Neon Arena DJ & Laser Fest (Hyderabad, 2027-05-29)
INSERT INTO public.events (title, slug, short_description, description, category_id, event_date, registration_start_date, registration_deadline, venue, address, city, state, pincode, banner_image, thumbnail_image, mobile_banner_image, registration_fee, max_participants, current_participants, status, event_type, is_featured, is_published, rules_regulations, terms_conditions, registration_type, payment_required, currency, refund_policy, schedule, contact_info, homepage_settings, seo, form_config, participation_categories, dance_styles, required_documents)
VALUES (
  'Neon Arena DJ & Laser Fest',
  'neon-arena-dj-laser-fest-hyderabad-2027',
  'Electronic music, synchronized laser visuals and guest DJ sets under one roof.',
  'Neon Arena DJ & Laser Fest transforms the arena with a custom 360-degree lighting rig and back-to-back electronic and Bollywood remix sets. Early-bird passes will be released soon.',
  (SELECT id FROM public.event_categories WHERE slug = 'entertainment'),
  '2027-05-29T20:00:00+05:30'::timestamptz,
  '2027-04-01T10:00:00+05:30'::timestamptz,
  '2027-05-28T20:00:00+05:30'::timestamptz,
  'CGS Arena',
  'Gachibowli Stadium Road, Gachibowli',
  'Hyderabad',
  'Telangana',
  '500032',
  '/images/events/dj-night-experience.webp',
  '/images/events/dj-night-experience.webp',
  '/images/events/dj-night-experience.webp',
  899,
  900,
  0,
  'upcoming',
  'upcoming',
  false,
  true,
  'Strictly 18+ with valid photo ID. No re-entry permitted.',
  'Strictly 18+ with valid photo ID. No re-entry permitted.',
  'individual',
  true,
  'INR',
  'Tickets are non-refundable but can be transferred to another person up to 48 hours before the event.',
  '[{"time": "08:00 PM", "activity": "Warm-up DJ set"}, {"time": "09:30 PM", "activity": "Laser show & headliner"}, {"time": "11:30 PM", "activity": "Closing set"}]'::jsonb,
  '{"name": "CGS Event Team", "phone": "+91 98765 43210", "email": "cgsentertainments01@gmail.com"}'::jsonb,
  '{"show_on_homepage": true, "is_featured": false}'::jsonb,
  '{"title": "Neon Arena DJ & Laser Fest | CGS Entertainments", "description": "Electronic music, synchronized laser visuals and guest DJ sets under one roof."}'::jsonb,
  '{"extra": {"event_start_time": "08:00 PM", "event_end_time": "11:30 PM", "timezone": "Asia/Kolkata (IST)", "is_sample": true}}'::jsonb,
  '["General Admission"]'::jsonb,
  '[]'::jsonb,
  '[]'::jsonb
)
ON CONFLICT (slug) DO NOTHING;

COMMIT;

-- Ask PostgREST to pick up any schema changes (harmless if none).
NOTIFY pgrst, 'reload schema';
