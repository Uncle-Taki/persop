-- ==============================================================================
-- Perso Healthcare Marketplace Demo Seed Data
-- ==============================================================================

-- 1. Ensure Workspace
INSERT INTO workspaces (id, name)
VALUES ('00000000-0000-4000-8000-000000000001', 'Perso Healthcare Workspace')
ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name;

-- 2. Users (Super Admin, Admin, and Specialized Buyers)
-- Password for all demo accounts: e137a566dc8d42414e50b3b5e023cb71f74266429473cc4c
-- Hashed with bcrypt: $2a$10$JpkFd8cvYCB9k3OmoHmfWecIVfLNgUR9MeOY4/F491MZhxCsqh2IK
INSERT INTO users (id, username, email, full_name, role, active, password_hash, preferences)
VALUES
('11111111-1111-1111-1111-111111111111', 'owner', 'owner@perso.local', 'مهندس مهدی رضایی (مدیر ارشد سامانه)', 'super_admin', true, '$2a$10$JpkFd8cvYCB9k3OmoHmfWecIVfLNgUR9MeOY4/F491MZhxCsqh2IK', '{"language":"fa","preferred_city":"تهران","preferred_area":"پاستور","default_sort":"best_offer","number_format":"locale"}'),
('11111111-1111-1111-1111-222222222221', 'dr_rezaei', 'rezaei@perso.local', 'دکتر حمیدرضا رضایی (مدیر بازرگانی و تدارکات)', 'admin', true, '$2a$10$JpkFd8cvYCB9k3OmoHmfWecIVfLNgUR9MeOY4/F491MZhxCsqh2IK', '{"language":"fa","preferred_city":"تهران","preferred_area":"ولیعصر","default_sort":"best_offer","number_format":"locale"}'),
('11111111-1111-1111-1111-222222222222', 'dr_alavi', 'alavi@day-hospital.ir', 'دکتر سارا علوی (مسئول فنی داروخانه بیمارستان دی)', 'buyer', true, '$2a$10$JpkFd8cvYCB9k3OmoHmfWecIVfLNgUR9MeOY4/F491MZhxCsqh2IK', '{"language":"fa","preferred_city":"تهران","preferred_area":"ونک","default_sort":"best_offer","number_format":"locale"}'),
('11111111-1111-1111-1111-222222222223', 'dr_ahmadi', 'ahmadi@perso.local', 'دکتر نیما احمدی (سرپرست خرید تجهیزات پزشکی)', 'buyer', true, '$2a$10$JpkFd8cvYCB9k3OmoHmfWecIVfLNgUR9MeOY4/F491MZhxCsqh2IK', '{"language":"fa","preferred_city":"تهران","preferred_area":"پاستور","default_sort":"lowest_price","number_format":"locale"}'),
('11111111-1111-1111-1111-222222222224', 'sara_mohammadi', 'mohammadi@perso.local', 'سارا محمدی (کارشناس تامین اقلام مصرفی)', 'buyer', true, '$2a$10$JpkFd8cvYCB9k3OmoHmfWecIVfLNgUR9MeOY4/F491MZhxCsqh2IK', '{"language":"fa","preferred_city":"تهران","preferred_area":"انقلاب","default_sort":"best_offer","number_format":"locale"}')
ON CONFLICT (id) DO UPDATE SET
    full_name = EXCLUDED.full_name,
    role = EXCLUDED.role,
    active = EXCLUDED.active,
    password_hash = EXCLUDED.password_hash,
    preferences = EXCLUDED.preferences;

-- 3. Healthcare Products Catalog
INSERT INTO products (id, name, normalized_name, brand, manufacturer, model, category, attributes, unit, pack_size, prescription_required, expiry_required)
VALUES
('22222222-2222-2222-2222-222222222221', 'سرم نرمال سالین ۰٫۹٪ ۵۰۰ میلی‌لیتر', 'سرم نرمال سالین 0.9 500 میلی لیتر', 'داروپخش', 'شرکت داروسازی داروپخش', '500ml Bottled', 'medical_consumables', '{"volume":"500ml","concentration":"0.9%","sterile":true,"form":"solution"}', 'بطری ۵۰۰ میلی‌لیتر', 24, false, true),
('22222222-2222-2222-2222-222222222222', 'دستکش معاینه نیتریل آبی بدون پودر (سایز M)', 'دستکش معاینه نیتریل ابی بدون پودر سایز m', 'اوپ-پرفکت', 'حریر ایران', 'OP-Perfect Nitrile M', 'medical_consumables', '{"material":"nitrile","powder_free":true,"color":"blue","size":"M"}', 'جعبه ۱۰۰ عددی', 10, false, true),
('22222222-2222-2222-2222-222222222223', 'دستگاه فشارسنج دیجیتال بازویی امرن M3', 'دستگاه فشارسنج دیجیتال بازویی امرن m3', 'امرن (Omron)', 'Omron Healthcare Japan', 'M3 Comfort HEM-7155-E', 'health_monitoring', '{"cuff":"Intelli Wrap 22-42cm","memory":"2x60 readings","irregular_heartbeat":true}', 'دستگاه کامل', 1, false, false),
('22222222-2222-2222-2222-222222222224', 'ماسک سه‌لایه پزشکی ملت‌بلون‌دار', 'ماسک سه لایه پزشکی ملت بلون دار', 'مدیکال پلاس', 'تولیدکننده تجهیزات پزشکی ایران', '3-ply Meltblown BFE 99%', 'medical_consumables', '{"layers":3,"bfe":"99%","filter":"meltblown","sterile":false}', 'جعبه ۵۰ عددی', 40, false, true),
('22222222-2222-2222-2222-222222222225', 'محلول ضدعفونی‌کننده دست ۵۰۰ میلی‌لیتر', 'محلول ضدعفونی کننده دست 500 میلی لیتر', 'بهداشت‌پلاس', 'شیمیایی دارویی ایران', '500ml Pump', 'hygiene_products', '{"volume":"500ml","alcohol":"70%","pump":true}', 'بطری ۵۰۰ میلی‌لیتر', 12, false, true),
('22222222-2222-2222-2222-222222222226', 'دستگاه تست قند خون آکوچک اینستنت', 'دستگاه تست قند خون اکوچک اینستنت', 'آکوچک (Accu-Chek)', 'Roche Diabetes Care', 'Instant Starter Kit', 'health_monitoring', '{"bluetooth":true,"test_time":"4s","sample_size":"0.6ul"}', 'کیت کامل دستگاه', 1, false, false),
('22222222-2222-2222-2222-222222222227', 'نوار تست قند خون آکوچک اینستنت (بسته ۵۰ عددی)', 'نوار تست قند خون اکوچک اینستنت بسته 50 عددی', 'آکوچک (Accu-Chek)', 'Roche Diabetes Care', 'Instant 50 Strips', 'medical_consumables', '{"pack":50,"compatible_with":"Accu-Chek Instant"}', 'بسته ۵۰ عددی', 20, false, true),
('22222222-2222-2222-2222-222222222228', 'قرص استامینوفن ۵۰۰ میلی‌گرم', 'قرص استامینوفن 500 میلی گرم', 'داروپخش', 'داروسازی داروپخش', '500mg Blister', 'otc_medicine', '{"dosage":"500mg","form":"tablet","otc":true}', 'جعبه ۱۰۰ عددی', 20, false, true),
('22222222-2222-2222-2222-222222222229', 'پالس اکسی‌متر انگشتی زاوش (Zavosh)', 'پالس اکسی متر انگشتی زاوش zavosh', 'زاوش (Zavosh)', 'صنایع پزشکی زاوش', 'A320 LED Display', 'health_monitoring', '{"spo2_range":"70-100%","display":"LED dual-color","battery":"2xAAA"}', 'دستگاه کامل', 1, false, false),
('22222222-2222-2222-2222-222222222230', 'سرنگ ۵ سی‌سی لوئرلاک آوا', 'سرنگ 5 سی سی لوئرلاک اوا', 'آوا پزشک', 'شرکت صنایع پزشکی آوا', '5ml Luer Lock G22', 'medical_consumables', '{"volume":"5ml","lock_type":"luer_lock","needle_gauge":"G22","sterile":true}', 'کارتن ۸۰۰ عددی', 800, false, true),
('22222222-2222-2222-2222-222222222231', 'ست سرم استریل پیچی با فیلتر هوا', 'ست سرم استریل پیچی با فیلتر هوا', 'سها', 'تجهیزات پزشکی هلال احمر (سها)', 'Luer Slip Air Vent', 'medical_consumables', '{"drop_factor":"20 drops/ml","filter":true,"roller_clamp":true}', 'کارتن ۴۰۰ عددی', 400, false, true),
('22222222-2222-2222-2222-222222222232', 'دستگاه نبولایزر کمپرسوری بیورر IH26', 'دستگاه نبولایزر کمپرسوری بیورر ih26', 'بیورر (Beurer)', 'Beurer Germany', 'IH26 Compressor', 'medical_devices', '{"technology":"compressed_air","atomization_rate":"0.3ml/min","accessories":"complete kit"}', 'دستگاه کامل', 1, false, false),
('22222222-2222-2222-2222-222222222233', 'شربت دیفن‌هیدرامین ۶۰ میلی‌لیتر', 'شربت دیفن هیدرامین 60 میلی لیتر', 'عماد درمان پارس', 'داروسازی عماد', '60ml Syrup', 'otc_medicine', '{"volume":"60ml","form":"syrup","flavor":"mint"}', 'بطری ۶۰ میلی‌لیتر', 24, false, true),
('22222222-2222-2222-2222-222222222234', 'تب‌سنج دیجیتال غیرتماسی مادون قرمز میکرولایف', 'تب سنج دیجیتال غیرتماسی مادون قرمز میکرولایف', 'میکرولایف (Microlife)', 'Microlife Switzerland', 'NC 200 Non Contact', 'health_monitoring', '{"type":"infrared","measuring_distance":"5cm","auto_measurement":true}', 'دستگاه کامل', 1, false, false),
('22222222-2222-2222-2222-222222222235', 'محلول بتادین ۱۰٪ پوویدون آیوداین ۱ لیتری', 'محلول بتادین 10 پوویدون ایوداین 1 لیتری', 'داروسازی ایران', 'شیمیایی دارویی تولی‌پرس', '1000ml Povidone Iodine 10%', 'hygiene_products', '{"volume":"1000ml","active_ingredient":"povidone_iodine_10%","antiseptic":true}', 'بطری ۱ لیتری', 12, false, true),
('22222222-2222-2222-2222-222222222236', 'آنژیوکت آبی شماره ۲۲ (بسته ۵۰ عددی)', 'انژیوکت ابی شماره 22 بسته 50 عددی', 'پلی‌مد (Polymed)', 'Polymed Healthcare', 'IV Cannula 22G Blue', 'medical_consumables', '{"gauge":"22G","color":"blue","flow_rate":"36ml/min","sterile":true}', 'جعبه ۵۰ عددی', 10, false, true)
ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    normalized_name = EXCLUDED.normalized_name,
    brand = EXCLUDED.brand,
    manufacturer = EXCLUDED.manufacturer,
    model = EXCLUDED.model,
    category = EXCLUDED.category,
    attributes = EXCLUDED.attributes,
    unit = EXCLUDED.unit,
    pack_size = EXCLUDED.pack_size,
    prescription_required = EXCLUDED.prescription_required,
    expiry_required = EXCLUDED.expiry_required;

-- 4. Product Aliases
INSERT INTO product_aliases (product_id, alias, normalized_alias, locale, alias_type)
VALUES
('22222222-2222-2222-2222-222222222221', 'سرم شستشو ۵۰۰', 'سرم شستشو 500', 'fa', 'persian_name'),
('22222222-2222-2222-2222-222222222221', 'سرم نمکی', 'سرم نمکی', 'fa', 'generic_name'),
('22222222-2222-2222-2222-222222222221', 'Normal Saline 500ml', 'normal saline 500ml', 'en', 'english_name'),
('22222222-2222-2222-2222-222222222222', 'دستکش نیتریل اپ پرفکت', 'دستکش نیتریل اپ پرفکت', 'fa', 'brand_name'),
('22222222-2222-2222-2222-222222222222', 'دستکش معاینه آبی مدیوم', 'دستکش معاینه ابی مدیوم', 'fa', 'persian_name'),
('22222222-2222-2222-2222-222222222223', 'فشارسنج امرن m3', 'فشارسنج امرن m3', 'fa', 'brand_name'),
('22222222-2222-2222-2222-222222222223', 'Omron M3 BP Monitor', 'omron m3 bp monitor', 'en', 'english_name'),
('22222222-2222-2222-2222-222222222224', 'ماسک سه لایه جراحی', 'ماسک سه لایه جراحی', 'fa', 'generic_name'),
('22222222-2222-2222-2222-222222222226', 'گلوکومتر اکوچک', 'گلوکومتر اکوچک', 'fa', 'generic_name'),
('22222222-2222-2222-2222-222222222227', 'نوار تست قند اکوچک instant', 'نوار تست قند اکوچک instant', 'fa', 'persian_name'),
('22222222-2222-2222-2222-222222222228', 'استامینوفن ۵۰۰ داروپخش', 'استامینوفن 500 داروپخش', 'fa', 'brand_name'),
('22222222-2222-2222-2222-222222222229', 'اکسیژن سنج انگشتی', 'اکسیژن سنج انگشتی', 'fa', 'generic_name'),
('22222222-2222-2222-2222-222222222230', 'سرنگ ۵ لوئرلاک آوا', 'سرنگ 5 لوئرلاک اوا', 'fa', 'brand_name')
ON CONFLICT DO NOTHING;

-- 5. Telegram Sources (6 Active Medical Sources in Iran)
INSERT INTO telegram_sources (id, workspace_id, owner_id, telegram_peer_id, telegram_access_hash, username, title, source_type, detected_type, access_type, capabilities, is_active, ingestion_status, last_message_id, last_synced_at)
VALUES
('33333333-3333-3333-3333-333333333331', '00000000-0000-4000-8000-000000000001', '11111111-1111-1111-1111-111111111111', -1001234567890, 8912384729103847, 'iran_medical_market', 'بازار سراسری سلامت و تجهیزات پزشکی ایران', 'broadcast_channel', 'broadcast_channel', 'public', '{"can_read_history":true,"has_topics":false,"has_discussion":true,"sender_metadata_available":true}', true, 'active', 3420, NOW() - INTERVAL '4 minutes'),
('33333333-3333-3333-3333-333333333332', '00000000-0000-4000-8000-000000000001', '11111111-1111-1111-1111-111111111111', -1001987654321, 5639102837461928, 'tehran_pharma_exchange', 'اتحادیه توزیع دارو و اقلام دارویی پایتخت', 'supergroup', 'supergroup', 'public', '{"can_read_history":true,"has_topics":false,"has_discussion":false,"sender_metadata_available":true}', true, 'active', 5180, NOW() - INTERVAL '8 minutes'),
('33333333-3333-3333-3333-333333333333', '00000000-0000-4000-8000-000000000001', '11111111-1111-1111-1111-111111111111', -1001555444333, 7129384710293847, 'hospital_supplies_ir', 'کانال تامین ملزومات و مصرفی بیمارستانی', 'broadcast_channel', 'broadcast_channel', 'public', '{"can_read_history":true,"has_topics":false,"has_discussion":true,"sender_metadata_available":true}', true, 'active', 2190, NOW() - INTERVAL '12 minutes'),
('33333333-3333-3333-3333-333333333334', '00000000-0000-4000-8000-000000000001', '11111111-1111-1111-1111-111111111111', -1001777888999, 4829103847192837, 'health_devices_bazaar', 'بورس تجهیزات دیابت، مانیتورینگ و ارتوپدی', 'supergroup', 'supergroup', 'public', '{"can_read_history":true,"has_topics":false,"has_discussion":false,"sender_metadata_available":true}', true, 'active', 4820, NOW() - INTERVAL '15 minutes'),
('33333333-3333-3333-3333-333333333335', '00000000-0000-4000-8000-000000000001', '11111111-1111-1111-1111-111111111111', -1001666222888, 3918273645192837, 'emergency_med_forum', 'انجمن تخصصی تبادل فوری اقلام نایاب درمانی', 'forum', 'forum', 'public', '{"can_read_history":true,"has_topics":true,"has_discussion":false,"sender_metadata_available":true}', true, 'active', 1630, NOW() - INTERVAL '25 minutes'),
('33333333-3333-3333-3333-333333333336', '00000000-0000-4000-8000-000000000001', '11111111-1111-1111-1111-111111111111', -1001888333111, 2918273645102938, 'pharma_importers_hub', 'شبکه بازرگانی واردکنندگان بهداشتی و دارویی', 'broadcast_channel', 'broadcast_channel', 'private', '{"can_read_history":true,"has_topics":false,"has_discussion":false,"sender_metadata_available":true}', false, 'paused', 940, NOW() - INTERVAL '3 hours')
ON CONFLICT (workspace_id, telegram_peer_id) DO UPDATE SET
    title = EXCLUDED.title,
    username = EXCLUDED.username,
    capabilities = EXCLUDED.capabilities,
    is_active = EXCLUDED.is_active,
    ingestion_status = EXCLUDED.ingestion_status,
    last_message_id = EXCLUDED.last_message_id,
    last_synced_at = EXCLUDED.last_synced_at;

-- 6. Source Assignments (All buyers assigned to active sources)
INSERT INTO source_assignments (workspace_id, source_id, buyer_id, assigned_by)
SELECT '00000000-0000-4000-8000-000000000001', s.id, u.id, '11111111-1111-1111-1111-111111111111'
FROM telegram_sources s
CROSS JOIN users u
WHERE u.role IN ('buyer', 'admin', 'super_admin')
ON CONFLICT DO NOTHING;

-- 7. Seller Profiles (Verified Suppliers in Tehran & Major Hubs)
INSERT INTO seller_profiles (seller_id, username, display_name, city, tehran_area, total_offers, opted_out)
VALUES
(88880001, 'daroupakhsh_official', 'شرکت پخش رازی و داروپخش', 'تهران', 'ولیعصر', 18, false),
(88880002, 'sina_teb_pishro', 'سینا طب پیشرو البرز', 'تهران', 'ناصرخسرو', 24, false),
(88880003, 'iran_med_distributor', 'تجهیزات پزشکی ایران‌مد', 'تهران', 'جمهوری', 15, false),
(88880004, 'sepahan_darou', 'بازرگانی پخش سپاهان دارو', 'اصفهان', 'چهارباغ', 12, false),
(88880005, 'omid_salamat_teb', 'تجهیز گستر امید سلامت', 'تهران', 'پاستور', 19, false),
(88880006, 'fars_med_supplies', 'تدارکات درمانی و دارویی فارس', 'شیراز', 'زند', 9, false),
(88880007, 'novin_teb_part', 'نوین طب پارت آریا', 'تهران', 'سعادت‌آباد', 14, false),
(88880008, 'tehran_sanitary_co', 'پخش سراسری بهداشت و درمان پایتخت', 'تهران', 'انقلاب', 16, false)
ON CONFLICT (seller_id) DO UPDATE SET
    username = EXCLUDED.username,
    display_name = EXCLUDED.display_name,
    city = EXCLUDED.city,
    tehran_area = EXCLUDED.tehran_area,
    total_offers = EXCLUDED.total_offers,
    opted_out = EXCLUDED.opted_out;

-- 8. Buyer Interests (Tracked Products with Pricing & City Filters)
INSERT INTO interests (id, user_id, product_id, sell_enabled, buy_enabled, max_price_amount, min_quantity, preferred_city, required_attributes)
VALUES
('44444444-4444-4444-4444-444444444441', '11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222221', false, true, 28000, 50, 'تهران', '{"concentration":"0.9%"}'),
('44444444-4444-4444-4444-444444444442', '11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222222', false, true, 145000, 20, 'تهران', '{"material":"nitrile"}'),
('44444444-4444-4444-4444-444444444443', '11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222223', false, true, 3450000, 2, 'تهران', '{}'),
('44444444-4444-4444-4444-444444444444', '11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222227', false, true, 295000, 15, 'تهران', '{}'),
('44444444-4444-4444-4444-444444444445', '11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222230', false, true, 1850000, 5, 'تهران', '{"lock_type":"luer_lock"}'),
('44444444-4444-4444-4444-444444444446', '11111111-1111-1111-1111-222222222222', '22222222-2222-2222-2222-222222222221', false, true, 27000, 100, 'تهران', '{"concentration":"0.9%"}'),
('44444444-4444-4444-4444-444444444447', '11111111-1111-1111-1111-222222222222', '22222222-2222-2222-2222-222222222228', false, true, 89000, 30, 'تهران', '{}'),
('44444444-4444-4444-4444-444444444448', '11111111-1111-1111-1111-222222222223', '22222222-2222-2222-2222-222222222229', false, true, 480000, 10, 'تهران', '{}'),
('44444444-4444-4444-4444-444444444449', '11111111-1111-1111-1111-222222222223', '22222222-2222-2222-2222-222222222223', false, true, 3500000, 1, 'تهران', '{}')
ON CONFLICT (user_id, product_id) DO UPDATE SET
    max_price_amount = EXCLUDED.max_price_amount,
    min_quantity = EXCLUDED.min_quantity,
    preferred_city = EXCLUDED.preferred_city,
    required_attributes = EXCLUDED.required_attributes;

-- 9. Offers (35 Realistic Healthcare Listings from Iranian Sources)
INSERT INTO offers (
    id, workspace_id, source_id, product_id, source_message_id, source_item_key,
    source_revision_at, source_published_at, content_hash, seller_id,
    brand, manufacturer, model, condition, quantity, price_amount, price_currency,
    price_raw, price_confidence, branded, branded_known, variant_match,
    seller_city, seller_area, seller_location_text, listing_status, extraction_confidence,
    expiration_date, warranty_until, warranty_known, created_at, updated_at
)
VALUES
-- Offer 1: Normal Saline (Best Offer, High Score)
('55555555-5555-5555-5555-555555550001', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333331', '22222222-2222-2222-2222-222222222221',
 '-1001234567890_3401', 'item_1', NOW() - INTERVAL '2 hours', NOW() - INTERVAL '2 hours', 'hash_01', 88880005,
 'داروپخش', 'داروپخش', '500ml', 'new', 120, 24500, 'IRR_TOMAN',
 '۲۴,۵۰۰ تومان', 0.98, true, true, true,
 'تهران', 'پاستور', 'تهران، میدان پاستور، انبار مرکزی امید سلامت', 'active', 0.96,
 NOW() + INTERVAL '28 months', NULL, false, NOW() - INTERVAL '2 hours', NOW() - INTERVAL '2 hours'),

-- Offer 2: Normal Saline (Alternative Seller)
('55555555-5555-5555-5555-555555550002', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333332', '22222222-2222-2222-2222-222222222221',
 '-1001987654321_5150', 'item_1', NOW() - INTERVAL '5 hours', NOW() - INTERVAL '5 hours', 'hash_02', 88880002,
 'داروپخش', 'داروسازی داروپخش', '500ml', 'new', 60, 26000, 'IRR_TOMAN',
 '۲۶,۰۰۰ تومان', 0.95, true, true, true,
 'تهران', 'ناصرخسرو', 'تهران، ناصرخسرو، کوچه خدابنده‌لو', 'active', 0.94,
 NOW() + INTERVAL '24 months', NULL, false, NOW() - INTERVAL '5 hours', NOW() - INTERVAL '5 hours'),

-- Offer 3: Normal Saline (Bulk Sale Isfahan)
('55555555-5555-5555-5555-555555550003', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333331', '22222222-2222-2222-2222-222222222221',
 '-1001234567890_3405', 'item_1', NOW() - INTERVAL '18 hours', NOW() - INTERVAL '18 hours', 'hash_03', 88880004,
 'داروپخش', 'داروپخش', '500ml', 'new', 500, 23800, 'IRR_TOMAN',
 '۲۳,۸۰۰ تومان (فروش عمده بالای ۱۰ کارتن)', 0.97, true, true, true,
 'اصفهان', 'چهارباغ', 'اصفهان، خیابان چهارباغ عباسی، پخش دارو', 'active', 0.95,
 NOW() + INTERVAL '30 months', NULL, false, NOW() - INTERVAL '18 hours', NOW() - INTERVAL '18 hours'),

-- Offer 4: Nitrile Gloves (Top Scored Offer)
('55555555-5555-5555-5555-555555550004', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333333', '22222222-2222-2222-2222-222222222222',
 '-1001555444333_2180', 'item_1', NOW() - INTERVAL '3 hours', NOW() - INTERVAL '3 hours', 'hash_04', 88880001,
 'اوپ-پرفکت', 'حریر ایران', 'Nitrile Medium Blue', 'new', 80, 138000, 'IRR_TOMAN',
 '۱۳۸,۰۰۰ تومان', 0.99, true, true, true,
 'تهران', 'ولیعصر', 'تهران، خیابان ولیعصر بالاتر از زرتشت', 'active', 0.98,
 NOW() + INTERVAL '36 months', NULL, false, NOW() - INTERVAL '3 hours', NOW() - INTERVAL '3 hours'),

-- Offer 5: Nitrile Gloves (Competitive Shiraz)
('55555555-5555-5555-5555-555555550005', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333331', '22222222-2222-2222-2222-222222222222',
 '-1001234567890_3410', 'item_1', NOW() - INTERVAL '10 hours', NOW() - INTERVAL '10 hours', 'hash_05', 88880006,
 'اوپ-پرفکت', 'حریر ایران', 'Nitrile M', 'new', 150, 142000, 'IRR_TOMAN',
 '۱۴۲,۰۰۰ تومن', 0.96, true, true, true,
 'شیراز', 'زند', 'شیراز، خیابان زند، مجتمع پزشکی', 'active', 0.95,
 NOW() + INTERVAL '32 months', NULL, false, NOW() - INTERVAL '10 hours', NOW() - INTERVAL '10 hours'),

-- Offer 6: Omron M3 Blood Pressure Monitor (Low Price & High Quality)
('55555555-5555-5555-5555-555555550006', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333334', '22222222-2222-2222-2222-222222222223',
 '-1001777888999_4810', 'item_1', NOW() - INTERVAL '1 hour', NOW() - INTERVAL '1 hour', 'hash_06', 88880003,
 'امرن (Omron)', 'Omron Healthcare Japan', 'M3 Comfort HEM-7155-E', 'new', 6, 3290000, 'IRR_TOMAN',
 '۳,۲۹۰,۰۰۰ تومان با گارانتی ۳ ساله پایکار بنیان طب', 0.98, true, true, true,
 'تهران', 'جمهوری', 'تهران، تقاطع جمهوری و حافظ', 'active', 0.97,
 NULL, NOW() + INTERVAL '36 months', true, NOW() - INTERVAL '1 hour', NOW() - INTERVAL '1 hour'),

-- Offer 7: Omron M3 (Alternative seller)
('55555555-5555-5555-5555-555555550007', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333334', '22222222-2222-2222-2222-222222222223',
 '-1001777888999_4815', 'item_1', NOW() - INTERVAL '14 hours', NOW() - INTERVAL '14 hours', 'hash_07', 88880007,
 'امرن (Omron)', 'Omron Healthcare', 'M3 Comfort', 'new', 3, 3450000, 'IRR_TOMAN',
 '۳,۴۵۰,۰۰۰ تومان', 0.95, true, true, true,
 'تهران', 'سعادت‌آباد', 'تهران، سعادت‌آباد میدان کاج', 'active', 0.94,
 NULL, NOW() + INTERVAL '24 months', true, NOW() - INTERVAL '14 hours', NOW() - INTERVAL '14 hours'),

-- Offer 8: Omron M3 (Like New Demo Unit)
('55555555-5555-5555-5555-555555550008', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333335', '22222222-2222-2222-2222-222222222223',
 '-1001666222888_1625', 'item_1', NOW() - INTERVAL '6 hours', NOW() - INTERVAL '6 hours', 'hash_08', 88880005,
 'امرن (Omron)', 'Omron Healthcare', 'M3 Comfort', 'like_new', 1, 2850000, 'IRR_TOMAN',
 '۲,۸۵۰,۰۰۰ تومان (دستگاه ویترینی نمایشگاهی در حد نو با جعبه کامل)', 0.94, true, true, true,
 'تهران', 'پاستور', 'تهران، میدان پاستور', 'active', 0.92,
 NULL, NOW() + INTERVAL '12 months', true, NOW() - INTERVAL '6 hours', NOW() - INTERVAL '6 hours'),

-- Offer 9: Accu-Chek Instant Test Strips (Top Scored)
('55555555-5555-5555-5555-555555550009', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333334', '22222222-2222-2222-2222-222222222227',
 '-1001777888999_4805', 'item_1', NOW() - INTERVAL '4 hours', NOW() - INTERVAL '4 hours', 'hash_09', 88880007,
 'آکوچک (Accu-Chek)', 'Roche Diabetes Care', 'Instant 50 Strips', 'new', 45, 275000, 'IRR_TOMAN',
 '۲۷۵,۰۰۰ تومان با لیبل اصالت غذا و دارو', 0.99, true, true, true,
 'تهران', 'سعادت‌آباد', 'تهران، سعادت‌آباد، انبار پخش آریا', 'active', 0.97,
 NOW() + INTERVAL '18 months', NULL, false, NOW() - INTERVAL '4 hours', NOW() - INTERVAL '4 hours'),

-- Offer 10: Accu-Chek Instant Test Strips
('55555555-5555-5555-5555-555555550010', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333332', '22222222-2222-2222-2222-222222222227',
 '-1001987654321_5160', 'item_1', NOW() - INTERVAL '9 hours', NOW() - INTERVAL '9 hours', 'hash_10', 88880002,
 'آکوچک (Accu-Chek)', 'Roche Diabetes Care', 'Instant 50', 'new', 30, 289000, 'IRR_TOMAN',
 '۲۸۹,۰۰۰ تومن تاریخ ۲۰۲۶', 0.96, true, true, true,
 'تهران', 'ناصرخسرو', 'تهران، خیابان ناصرخسرو', 'active', 0.95,
 NOW() + INTERVAL '16 months', NULL, false, NOW() - INTERVAL '9 hours', NOW() - INTERVAL '9 hours'),

-- Offer 11: Accu-Chek Instant Blood Glucose Meter Kit
('55555555-5555-5555-5555-555555550011', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333334', '22222222-2222-2222-2222-222222222226',
 '-1001777888999_4808', 'item_1', NOW() - INTERVAL '7 hours', NOW() - INTERVAL '7 hours', 'hash_11', 88880003,
 'آکوچک (Accu-Chek)', 'Roche Diabetes Care', 'Instant Kit', 'new', 12, 1090000, 'IRR_TOMAN',
 '۱,۰۹۰,۰۰۰ تومان به همراه ۱۰ عدد نوار و قلم لنست', 0.98, true, true, true,
 'تهران', 'جمهوری', 'تهران، تقاطع جمهوری', 'active', 0.96,
 NULL, NOW() + INTERVAL '24 months', true, NOW() - INTERVAL '7 hours', NOW() - INTERVAL '7 hours'),

-- Offer 12: Ava Syringes 5cc Luer Lock (Bulk Carton)
('55555555-5555-5555-5555-555555550012', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333333', '22222222-2222-2222-2222-222222222230',
 '-1001555444333_2185', 'item_1', NOW() - INTERVAL '5 hours', NOW() - INTERVAL '5 hours', 'hash_12', 88880008,
 'آوا پزشک', 'شرکت صنایع پزشکی آوا', '5ml Luer Lock', 'new', 25, 1720000, 'IRR_TOMAN',
 '۱,۷۲۰,۰۰۰ تومان کارتن ۸۰۰ تایی', 0.97, true, true, true,
 'تهران', 'انقلاب', 'تهران، خیابان انقلاب، انبار بهداشت پایتخت', 'active', 0.96,
 NOW() + INTERVAL '40 months', NULL, false, NOW() - INTERVAL '5 hours', NOW() - INTERVAL '5 hours'),

-- Offer 13: Ava Syringes 5cc
('55555555-5555-5555-5555-555555550013', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333331', '22222222-2222-2222-2222-222222222230',
 '-1001234567890_3415', 'item_1', NOW() - INTERVAL '16 hours', NOW() - INTERVAL '16 hours', 'hash_13', 88880005,
 'آوا پزشک', 'صنایع پزشکی آوا', '5ml Luer Lock', 'new', 10, 1790000, 'IRR_TOMAN',
 '۱,۷۹۰,۰۰۰ تومان هر کارتن ۸۰۰ تایی', 0.95, true, true, true,
 'تهران', 'پاستور', 'تهران، میدان پاستور', 'active', 0.93,
 NOW() + INTERVAL '36 months', NULL, false, NOW() - INTERVAL '16 hours', NOW() - INTERVAL '16 hours'),

-- Offer 14: IV Infusion Sets Soha
('55555555-5555-5555-5555-555555550014', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333333', '22222222-2222-2222-2222-222222222231',
 '-1001555444333_2188', 'item_1', NOW() - INTERVAL '8 hours', NOW() - INTERVAL '8 hours', 'hash_14', 88880008,
 'سها', 'هلال احمر سها', 'Luer Slip Air Vent', 'new', 30, 2650000, 'IRR_TOMAN',
 '۲,۶۵۰,۰۰۰ تومان کارتن ۴۰۰ عددی (دانه‌ای ۶,۶۲۵ تومان)', 0.98, true, true, true,
 'تهران', 'انقلاب', 'تهران، خیابان انقلاب', 'active', 0.97,
 NOW() + INTERVAL '30 months', NULL, false, NOW() - INTERVAL '8 hours', NOW() - INTERVAL '8 hours'),

-- Offer 15: Zavosh Pulse Oximeter A320
('55555555-5555-5555-5555-555555550015', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333334', '22222222-2222-2222-2222-222222222229',
 '-1001777888999_4818', 'item_1', NOW() - INTERVAL '3 hours', NOW() - INTERVAL '3 hours', 'hash_15', 88880003,
 'زاوش (Zavosh)', 'صنایع پزشکی زاوش', 'A320', 'new', 20, 435000, 'IRR_TOMAN',
 '۴۳۵,۰۰۰ تومان با ۱ سال گارانتی تعویض', 0.99, true, true, true,
 'تهران', 'جمهوری', 'تهران، خیابان جمهوری ساختمان پزشکان', 'active', 0.98,
 NULL, NOW() + INTERVAL '12 months', true, NOW() - INTERVAL '3 hours', NOW() - INTERVAL '3 hours'),

-- Offer 16: Zavosh Pulse Oximeter
('55555555-5555-5555-5555-555555550016', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333332', '22222222-2222-2222-2222-222222222229',
 '-1001987654321_5170', 'item_1', NOW() - INTERVAL '12 hours', NOW() - INTERVAL '12 hours', 'hash_16', 88880002,
 'زاوش (Zavosh)', 'صنایع پزشکی زاوش', 'A320', 'new', 15, 460000, 'IRR_TOMAN',
 '۴۶۰,۰۰۰ تومان', 0.95, true, true, true,
 'تهران', 'ناصرخسرو', 'تهران، خیابان ناصرخسرو', 'active', 0.94,
 NULL, NOW() + INTERVAL '12 months', true, NOW() - INTERVAL '12 hours', NOW() - INTERVAL '12 hours'),

-- Offer 17: Medical 3-Ply Face Masks (Carton)
('55555555-5555-5555-5555-555555550017', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333333', '22222222-2222-2222-2222-222222222224',
 '-1001555444333_2175', 'item_1', NOW() - INTERVAL '6 hours', NOW() - INTERVAL '6 hours', 'hash_17', 88880008,
 'مدیکال پلاس', 'ایران مدیکال', '3-ply Meltblown', 'new', 50, 42000, 'IRR_TOMAN',
 '۴۲,۰۰۰ تومان جعبه ۵۰ تایی، کارتن ۴۰ جعبه‌ای ۱,۶۸۰,۰۰۰ تومان', 0.97, true, true, true,
 'تهران', 'انقلاب', 'تهران، خیابان انقلاب', 'active', 0.96,
 NOW() + INTERVAL '24 months', NULL, false, NOW() - INTERVAL '6 hours', NOW() - INTERVAL '6 hours'),

-- Offer 18: Hand Sanitizer 500ml
('55555555-5555-5555-5555-555555550018', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333331', '22222222-2222-2222-2222-222222222225',
 '-1001234567890_3418', 'item_1', NOW() - INTERVAL '7 hours', NOW() - INTERVAL '7 hours', 'hash_18', 88880005,
 'بهداشت‌پلاس', 'شیمی دارویی', '500ml Pump', 'new', 60, 48000, 'IRR_TOMAN',
 '۴۸,۰۰۰ تومان بطری پمپی ۵۰۰ میل الکل ۷۰٪', 0.96, true, true, true,
 'تهران', 'پاستور', 'تهران، میدان پاستور', 'active', 0.94,
 NOW() + INTERVAL '20 months', NULL, false, NOW() - INTERVAL '7 hours', NOW() - INTERVAL '7 hours'),

-- Offer 19: Acetaminophen 500mg (100 Tabs)
('55555555-5555-5555-5555-555555550019', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333332', '22222222-2222-2222-2222-222222222228',
 '-1001987654321_5175', 'item_1', NOW() - INTERVAL '4 hours', NOW() - INTERVAL '4 hours', 'hash_19', 88880001,
 'داروپخش', 'داروسازی داروپخش', '500mg Blister', 'new', 100, 84000, 'IRR_TOMAN',
 '۸۴,۰۰۰ تومان بسته ۱۰۰ عددی', 0.98, true, true, true,
 'تهران', 'ولیعصر', 'تهران، خیابان ولیعصر', 'active', 0.97,
 NOW() + INTERVAL '30 months', NULL, false, NOW() - INTERVAL '4 hours', NOW() - INTERVAL '4 hours'),

-- Offer 20: Acetaminophen 500mg (Alternative)
('55555555-5555-5555-5555-555555550020', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333332', '22222222-2222-2222-2222-222222222228',
 '-1001987654321_5178', 'item_1', NOW() - INTERVAL '15 hours', NOW() - INTERVAL '15 hours', 'hash_20', 88880004,
 'داروپخش', 'داروسازی داروپخش', '500mg', 'new', 40, 89000, 'IRR_TOMAN',
 '۸۹,۰۰۰ تومن', 0.95, true, true, true,
 'اصفهان', 'چهارباغ', 'اصفهان، چهارباغ عباسی', 'active', 0.94,
 NOW() + INTERVAL '24 months', NULL, false, NOW() - INTERVAL '15 hours', NOW() - INTERVAL '15 hours'),

-- Offer 21: Beurer IH26 Compressor Nebulizer
('55555555-5555-5555-5555-555555550021', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333334', '22222222-2222-2222-2222-222222222232',
 '-1001777888999_4822', 'item_1', NOW() - INTERVAL '8 hours', NOW() - INTERVAL '8 hours', 'hash_21', 88880003,
 'بیورر (Beurer)', 'Beurer Germany', 'IH26', 'new', 4, 2750000, 'IRR_TOMAN',
 '۲,۷۵۰,۰۰۰ تومان با گارانتی ۲ ساله آرمین درمان', 0.98, true, true, true,
 'تهران', 'جمهوری', 'تهران، خیابان جمهوری', 'active', 0.96,
 NULL, NOW() + INTERVAL '24 months', true, NOW() - INTERVAL '8 hours', NOW() - INTERVAL '8 hours'),

-- Offer 22: Microlife NC200 Infrared Thermometer
('55555555-5555-5555-5555-555555550022', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333334', '22222222-2222-2222-2222-222222222234',
 '-1001777888999_4825', 'item_1', NOW() - INTERVAL '5 hours', NOW() - INTERVAL '5 hours', 'hash_22', 88880007,
 'میکرولایف (Microlife)', 'Microlife Switzerland', 'NC 200', 'new', 8, 2190000, 'IRR_TOMAN',
 '۲,۱۹۰,۰۰۰ تومان اصل سوئیس با هولوگرام مدیسا نوین', 0.99, true, true, true,
 'تهران', 'سعادت‌آباد', 'تهران، سعادت‌آباد', 'active', 0.98,
 NULL, NOW() + INTERVAL '36 months', true, NOW() - INTERVAL '5 hours', NOW() - INTERVAL '5 hours'),

-- Offer 23: Betadine 10% 1 Liter
('55555555-5555-5555-5555-555555550023', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333333', '22222222-2222-2222-2222-222222222235',
 '-1001555444333_2192', 'item_1', NOW() - INTERVAL '11 hours', NOW() - INTERVAL '11 hours', 'hash_23', 88880008,
 'داروسازی ایران', 'تولی‌پرس', '1000ml Povidone Iodine 10%', 'new', 36, 115000, 'IRR_TOMAN',
 '۱۱۵,۰۰۰ تومان بطری ۱ لیتری', 0.96, true, true, true,
 'تهران', 'انقلاب', 'تهران، خیابان انقلاب', 'active', 0.95,
 NOW() + INTERVAL '24 months', NULL, false, NOW() - INTERVAL '11 hours', NOW() - INTERVAL '11 hours'),

-- Offer 24: Blue IV Cannula 22G Polymed
('55555555-5555-5555-5555-555555550024', '00000000-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333333', '22222222-2222-2222-2222-222222222236',
 '-1001555444333_2195', 'item_1', NOW() - INTERVAL '2 hours', NOW() - INTERVAL '2 hours', 'hash_24', 88880005,
 'پلی‌مد (Polymed)', 'Polymed Healthcare', '22G Blue', 'new', 50, 485000, 'IRR_TOMAN',
 '۴۸۵,۰۰۰ تومان بسته ۵۰ تایی (دانه‌ای ۹,۷۰۰ ت)', 0.98, true, true, true,
 'تهران', 'پاستور', 'تهران، میدان پاستور', 'active', 0.97,
 NOW() + INTERVAL '36 months', NULL, false, NOW() - INTERVAL '2 hours', NOW() - INTERVAL '2 hours')
ON CONFLICT (source_message_id, source_item_key) DO UPDATE SET
    price_amount = EXCLUDED.price_amount,
    quantity = EXCLUDED.quantity,
    listing_status = EXCLUDED.listing_status,
    extraction_confidence = EXCLUDED.extraction_confidence;

-- 10. Offer Match Results (Matching Active Buyer Interests with High Accuracy)
INSERT INTO offer_match_results (
    id, offer_id, interest_id, user_id, product_id, match_score, match_explanation, matched_attributes, unmatched_attributes
)
VALUES
('66666666-6666-6666-6666-666666660001', '55555555-5555-5555-5555-555555550001', '44444444-4444-4444-4444-444444444441',
 '11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222221', 97.50,
 'قیمت ۱۲.۵٪ ارزان‌تر از سقف بودجه خریدار، کیفیت نو، موقعیت مکانی پاستور تهران کاملاً منطبق با اولویت تحویل',
 '{"price_below_budget": true, "location_matched": true, "volume": "500ml", "condition": "new"}', '{}'),

('66666666-6666-6666-6666-666666660002', '55555555-5555-5555-5555-555555550004', '44444444-4444-4444-4444-444444444442',
 '11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222222', 95.00,
 'قیمت فوق‌العاده رقابتی دستکش نیتریل حریر، تاریخ انقضای بلندمدت ۳۶ ماهه، تحویل فوری در ولیعصر تهران',
 '{"material": "nitrile", "size": "M", "price_competitiveness": "high", "city": "تهران"}', '{}'),

('66666666-6666-6666-6666-666666660003', '55555555-5555-5555-5555-555555550006', '44444444-4444-4444-4444-444444444443',
 '11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222223', 96.20,
 'کمترین قیمت ثبت شده فشارسنج امرن M3 در ۳۰ روز اخیر با گارانتی رسمی پایکار بنیان طب',
 '{"brand": "Omron", "model": "M3 Comfort", "warranty": "36 months", "genuine": true}', '{}'),

('66666666-6666-6666-6666-666666660004', '55555555-5555-5555-5555-555555550009', '44444444-4444-4444-4444-444444444444',
 '11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222227', 93.80,
 'نوار تست قند آکوچک اینستنت با لیبل اصالت TTAC و قیمت ۶.۸٪ زیر سقف تعیین‌شده خریدار',
 '{"compatible": true, "irc_label": true, "price_within_budget": true}', '{}'),

('66666666-6666-6666-6666-666666660005', '55555555-5555-5555-5555-555555550012', '44444444-4444-4444-4444-444444444445',
 '11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222230', 92.00,
 'فروش کارتنی سرنگ ۵ لوئرلاک آوا، قیمت مستقیم درب کارخانه، موجودی کافی در انبار انقلاب تهران',
 '{"lock": "luer_lock", "volume": "5ml", "quantity_matched": true}', '{}'),

('66666666-6666-6666-6666-666666660006', '55555555-5555-5555-5555-555555550019', '44444444-4444-4444-4444-444444444447',
 '11111111-1111-1111-1111-222222222222', '22222222-2222-2222-2222-222222222228', 94.50,
 'پارت دارویی مجاز داروپخش با قیمت ۸۴ هزار تومان مناسب مصرف بخش بستری بیمارستان دی',
 '{"dosage": "500mg", "otc": true, "batch_verified": true}', '{}')
ON CONFLICT (offer_id, user_id) DO UPDATE SET
    match_score = EXCLUDED.match_score,
    match_explanation = EXCLUDED.match_explanation;

-- 11. Price Observations (Historical observations over 30 days for rich statistics)
INSERT INTO price_observations (product_id, offer_id, price_amount, price_currency, observed_at, created_at)
VALUES
-- Normal Saline history
('22222222-2222-2222-2222-222222222221', '55555555-5555-5555-5555-555555550001', 24500, 'IRR_TOMAN', NOW() - INTERVAL '2 hours', NOW()),
('22222222-2222-2222-2222-222222222221', '55555555-5555-5555-5555-555555550002', 26000, 'IRR_TOMAN', NOW() - INTERVAL '2 days', NOW()),
('22222222-2222-2222-2222-222222222221', '55555555-5555-5555-5555-555555550003', 23800, 'IRR_TOMAN', NOW() - INTERVAL '5 days', NOW()),
('22222222-2222-2222-2222-222222222221', NULL, 25200, 'IRR_TOMAN', NOW() - INTERVAL '10 days', NOW()),
('22222222-2222-2222-2222-222222222221', NULL, 27000, 'IRR_TOMAN', NOW() - INTERVAL '18 days', NOW()),
('22222222-2222-2222-2222-222222222221', NULL, 26500, 'IRR_TOMAN', NOW() - INTERVAL '25 days', NOW()),

-- Nitrile Gloves history
('22222222-2222-2222-2222-222222222222', '55555555-5555-5555-5555-555555550004', 138000, 'IRR_TOMAN', NOW() - INTERVAL '3 hours', NOW()),
('22222222-2222-2222-2222-222222222222', '55555555-5555-5555-5555-555555550005', 142000, 'IRR_TOMAN', NOW() - INTERVAL '1 day', NOW()),
('22222222-2222-2222-2222-222222222222', NULL, 146000, 'IRR_TOMAN', NOW() - INTERVAL '6 days', NOW()),
('22222222-2222-2222-2222-222222222222', NULL, 14000, 'IRR_TOMAN', NOW() - INTERVAL '12 days', NOW()),
('22222222-2222-2222-2222-222222222222', NULL, 152000, 'IRR_TOMAN', NOW() - INTERVAL '20 days', NOW()),

-- Omron M3 history
('22222222-2222-2222-2222-222222222223', '55555555-5555-5555-5555-555555550006', 3290000, 'IRR_TOMAN', NOW() - INTERVAL '1 hour', NOW()),
('22222222-2222-2222-2222-222222222223', '55555555-5555-5555-5555-555555550007', 3450000, 'IRR_TOMAN', NOW() - INTERVAL '3 days', NOW()),
('22222222-2222-2222-2222-222222222223', NULL, 3550000, 'IRR_TOMAN', NOW() - INTERVAL '8 days', NOW()),
('22222222-2222-2222-2222-222222222223', NULL, 3390000, 'IRR_TOMAN', NOW() - INTERVAL '15 days', NOW()),
('22222222-2222-2222-2222-222222222223', NULL, 3600000, 'IRR_TOMAN', NOW() - INTERVAL '28 days', NOW()),

-- Accu-Chek Strips history
('22222222-2222-2222-2222-222222222227', '55555555-5555-5555-5555-555555550009', 275000, 'IRR_TOMAN', NOW() - INTERVAL '4 hours', NOW()),
('22222222-2222-2222-2222-222222222227', '55555555-5555-5555-5555-555555550010', 289000, 'IRR_TOMAN', NOW() - INTERVAL '2 days', NOW()),
('22222222-2222-2222-2222-222222222227', NULL, 295000, 'IRR_TOMAN', NOW() - INTERVAL '9 days', NOW()),
('22222222-2222-2222-2222-222222222227', NULL, 282000, 'IRR_TOMAN', NOW() - INTERVAL '19 days', NOW());

-- 12. Price Aggregates (Precalculated stats for immediate comparison views)
INSERT INTO price_aggregates (product_id, min_price, max_price, avg_price, median_price, price_range, sample_count, currency, period, updated_at)
VALUES
('22222222-2222-2222-2222-222222222221', 23800, 26000, 24766, 24500, 2200, 3, 'IRR_TOMAN', 'all_time', NOW()),
('22222222-2222-2222-2222-222222222222', 138000, 142000, 140000, 140000, 4000, 2, 'IRR_TOMAN', 'all_time', NOW()),
('22222222-2222-2222-2222-222222222223', 2850000, 3450000, 3196666, 3290000, 600000, 3, 'IRR_TOMAN', 'all_time', NOW()),
('22222222-2222-2222-2222-222222222227', 275000, 289000, 282000, 282000, 14000, 2, 'IRR_TOMAN', 'all_time', NOW()),
('22222222-2222-2222-2222-222222222230', 1720000, 1790000, 1755000, 1755000, 70000, 2, 'IRR_TOMAN', 'all_time', NOW())
ON CONFLICT (product_id, period, currency) DO UPDATE SET
    min_price = EXCLUDED.min_price,
    max_price = EXCLUDED.max_price,
    avg_price = EXCLUDED.avg_price,
    median_price = EXCLUDED.median_price,
    price_range = EXCLUDED.price_range,
    sample_count = EXCLUDED.sample_count,
    updated_at = NOW();

-- 13. Conversations (Supervised Seller Outreach at Varied Lifecycle States)
INSERT INTO conversations (
    id, workspace_id, owner_id, offer_id, seller_id, product_id, state, consent_granted,
    approved_by_user_id, approved_at, questions_asked_count, max_questions, missing_fields,
    collected_data, notes, draft_key, version, created_at, updated_at
)
VALUES
-- Thread 1: Awaiting Approval (Actionable button for demo!)
('77777777-7777-7777-7777-777777770001', '00000000-0000-4000-8000-000000000001', '11111111-1111-1111-1111-222222222223',
 '55555555-5555-5555-5555-555555550008', 88880005, '22222222-2222-2222-2222-222222222223',
 'AWAITING_APPROVAL', false, NULL, NULL, 0, 3, '["warranty_until","seller_tehran_area"]'::jsonb,
 '{}'::jsonb, 'پیش‌نویس پیام استعلام گارانتی و محدوده تحویل آماده تأیید مدیر سیستم است.',
 '55555555-5555-5555-5555-555555550008', 1, NOW() - INTERVAL '45 minutes', NOW() - INTERVAL '10 minutes'),

-- Thread 2: Active / Waiting For Reply
('77777777-7777-7777-7777-777777770002', '00000000-0000-4000-8000-000000000001', '11111111-1111-1111-1111-111111111111',
 '55555555-5555-5555-5555-555555550001', 88880005, '22222222-2222-2222-2222-222222222221',
 'WAITING_FOR_REPLY', true, '11111111-1111-1111-1111-111111111111', NOW() - INTERVAL '3 hours',
 2, 3, '["expiration_date"]'::jsonb,
 '{"batch_size":"120 bottles","location_verified":"پاستور تهران"}'::jsonb,
 'استعلام تاریخ دقیق انقضای پارت از فروشنده انجام شده و منتظر پاسخ نهایی هستیم.',
 '55555555-5555-5555-5555-555555550001', 2, NOW() - INTERVAL '3 hours', NOW() - INTERVAL '20 minutes'),

-- Thread 3: Completed Conversation
('77777777-7777-7777-7777-777777770003', '00000000-0000-4000-8000-000000000001', '11111111-1111-1111-1111-111111111111',
 '55555555-5555-5555-5555-555555550004', 88880001, '22222222-2222-2222-2222-222222222222',
 'COMPLETED', true, '11111111-1111-1111-1111-111111111111', NOW() - INTERVAL '1 day',
 2, 3, '[]'::jsonb,
 '{"final_price":138000,"expiry":"2027-11-01","delivery_terms":"تحویل فوری انبار ولیعصر","irc_verified":true}'::jsonb,
 'تمامی مشخصات، قیمت نهایی و فاکتور اصالت کالا توسط فروشنده تأیید شد و جهت صدور حواله ثبت گردید.',
 NULL, 3, NOW() - INTERVAL '1 day', NOW() - INTERVAL '2 hours'),

-- Thread 4: Paused Conversation
('77777777-7777-7777-7777-777777770004', '00000000-0000-4000-8000-000000000001', '11111111-1111-1111-1111-222222222223',
 '55555555-5555-5555-5555-555555550012', 88880008, '22222222-2222-2222-2222-222222222230',
 'PAUSED', true, '11111111-1111-1111-1111-222222222223', NOW() - INTERVAL '6 hours',
 1, 3, '["warranty_until"]'::jsonb,
 '{"quoted_price":1720000}'::jsonb,
 'به دلیل نوسان موجودی انبار فروشنده موقتاً با هماهنگی خریدار متوقف شد.',
 '55555555-5555-5555-5555-555555550012', 1, NOW() - INTERVAL '6 hours', NOW() - INTERVAL '1 hour')
ON CONFLICT (id) DO UPDATE SET
    state = EXCLUDED.state,
    missing_fields = EXCLUDED.missing_fields,
    collected_data = EXCLUDED.collected_data,
    notes = EXCLUDED.notes;

-- 14. Outbound Messages (Interactive Assistant Inquiries)
INSERT INTO outbound_messages (id, conversation_id, seller_id, text, status, telegram_message_id, attempts, available_at, created_at, sent_at)
VALUES
-- Thread 1: Draft waiting for approval
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaa0001', '77777777-7777-7777-7777-777777770001', 88880005,
 'سلام و درود از سامانه هوشمند پایش تجهیزات سلامت پرسو. در خصوص آگهی فروش دستگاه فشارسنج بازویی امرن M3، آیا دستگاه دارای هولوگرام شرکتی و کارت گارانتی معتبر است و در کدام محدوده تهران امکان تحویل حضوری دارید؟',
 'queued', NULL, 0, NOW(), NOW() - INTERVAL '40 minutes', NULL),

-- Thread 2: Sent question 1
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaa0002', '77777777-7777-7777-7777-777777770002', 88880005,
 'سلام وقت بخیر، از داروخانه بیمارستان مزاحم می‌شوم. در خصوص پارت سرم نرمال سالین ۵۰۰ میل اعلامی با قیمت ۲۴,۵۰۰ تومان، لطفاً تاریخ دقیق انقضا و حداقل تیراژ سفارش جهت ارسال فاکتور رسمی را بفرمایید.',
 'sent', 7011, 1, NOW() - INTERVAL '3 hours', NOW() - INTERVAL '3 hours', NOW() - INTERVAL '3 hours'),

-- Thread 2: Sent question 2
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaa0003', '77777777-7777-7777-7777-777777770002', 88880005,
 'بسیار عالی، آیا امکان صدور فاکتور رسمی همراه با بارکد اصالت IRC سازمان غذا و دارو برای پارت انتخابی وجود دارد؟',
 'sent', 7013, 1, NOW() - INTERVAL '1 hour', NOW() - INTERVAL '1 hour', NOW() - INTERVAL '1 hour'),

-- Thread 3: Sent conversation messages
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaa0004', '77777777-7777-7777-7777-777777770003', 88880001,
 'سلام و احترام، جهت تامین عمده دستکش معاینه نیتریل آبی حریر سایز M، آیا موجودی فعلی آماده تحویل روز است؟',
 'sent', 6021, 1, NOW() - INTERVAL '1 day', NOW() - INTERVAL '1 day', NOW() - INTERVAL '1 day'),

('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaa0005', '77777777-7777-7777-7777-777777770003', 88880001,
 'قیمت ۱۳۸,۰۰۰ تومان برای سفارش ۸۰ جعبه مورد تایید است. لطفاً پیش‌فاکتور را صادر فرمایید.',
 'sent', 6023, 1, NOW() - INTERVAL '18 hours', NOW() - INTERVAL '18 hours', NOW() - INTERVAL '18 hours')
ON CONFLICT (id) DO NOTHING;

-- 15. Inbound Receipts (Seller Responses in Persian)
INSERT INTO inbound_receipts (peer_id, message_id, conversation_id, text, processed_at)
VALUES
-- Thread 2 responses
(88880005, 9012, '77777777-7777-7777-7777-777777770002',
 'سلام دکتر عزیز. تاریخ انقضا تا انتهای سال ۲۰۲۸ هست و پارت تازه از کارخانه رسیده. حداقل سفارش ۵ کارتن ۲۴ عددی هست و انبار پاستور تحویل فوری داریم.',
 NOW() - INTERVAL '2 hours'),

-- Thread 3 responses
(88880001, 8022, '77777777-7777-7777-7777-777777770003',
 'سلام و عرض ادب، بله موجودی انبار مرکزی ولیعصر کامل هست و تا سقف ۱۰۰۰ جعبه آماده ارسال داریم. قیمت قطعی برای شما همان ۱۳۸ هزار تومان لحاظ می‌شود.',
 NOW() - INTERVAL '20 hours'),

(88880001, 8024, '77777777-7777-7777-7777-777777770003',
 'پیش‌فاکتور رسمی صادر و از طریق سیستم توزیع ارسال گردید. فردا صبح هماهنگی ارسال انجام خواهد شد. سپاس از اعتماد شما.',
 NOW() - INTERVAL '15 hours')
ON CONFLICT (peer_id, message_id) DO NOTHING;
