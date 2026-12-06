-- ============================================================================
-- Supabase Schema for Smart Budget & Appliance Energy Optimizer
-- Egyptian Residential Electricity Tiers & Appliances Catalog
-- ============================================================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm"; -- For fast case-insensitive ilike search

-- ----------------------------------------------------------------------------
-- 1. Table: appliances_catalog
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.appliances_catalog (
    id TEXT PRIMARY KEY DEFAULT uuid_generate_v4()::text,
    brand TEXT,
    model_code TEXT,
    display_name_ar TEXT NOT NULL,
    category TEXT NOT NULL CHECK (category IN ('essential', 'comfort', 'leisure')),
    behavior TEXT NOT NULL CHECK (behavior IN ('hourly', 'cycleBased')),
    kwh_per_unit NUMERIC NOT NULL CHECK (kwh_per_unit > 0),
    is_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for lightning fast case-insensitive search (ilike)
CREATE INDEX IF NOT EXISTS idx_appliances_brand_trgm ON public.appliances_catalog USING gin (brand gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_appliances_model_trgm ON public.appliances_catalog USING gin (model_code gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_appliances_name_trgm ON public.appliances_catalog USING gin (display_name_ar gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_appliances_category ON public.appliances_catalog(category);
CREATE INDEX IF NOT EXISTS idx_appliances_verified ON public.appliances_catalog(is_verified);

-- Row Level Security (RLS)
ALTER TABLE public.appliances_catalog ENABLE ROW LEVEL SECURITY;

-- Policy 1: Anyone (anon and authenticated) can search and read all appliances
DROP POLICY IF EXISTS "Public read access for appliances catalog" ON public.appliances_catalog;
CREATE POLICY "Public read access for appliances catalog"
    ON public.appliances_catalog
    FOR SELECT
    TO public
    USING (true);

-- Policy 2: Anyone can contribute new detected/scanned models (is_verified must be false)
DROP POLICY IF EXISTS "Allow user contributions with unverified status" ON public.appliances_catalog;
CREATE POLICY "Allow user contributions with unverified status"
    ON public.appliances_catalog
    FOR INSERT
    TO public
    WITH CHECK (is_verified = FALSE OR is_verified IS NULL);

-- Policy 3: Only service_role can update or delete verified catalog items
DROP POLICY IF EXISTS "Service role admin full management" ON public.appliances_catalog;
CREATE POLICY "Service role admin full management"
    ON public.appliances_catalog
    FOR ALL
    TO service_role
    USING (true)
    WITH CHECK (true);

-- ----------------------------------------------------------------------------
-- 2. Table: tariff_config
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.tariff_config (
    id SERIAL PRIMARY KEY,
    version INT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    tiers_json JSONB NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_tariff_version ON public.tariff_config(version DESC);

-- Row Level Security (RLS)
ALTER TABLE public.tariff_config ENABLE ROW LEVEL SECURITY;

-- Policy 1: Anyone can read active tariffs for background synchronization
DROP POLICY IF EXISTS "Public read access for tariff config" ON public.tariff_config;
CREATE POLICY "Public read access for tariff config"
    ON public.tariff_config
    FOR SELECT
    TO public
    USING (is_active = TRUE);

-- Policy 2: Only service_role can manage tariff versions
DROP POLICY IF EXISTS "Service role admin tariff management" ON public.tariff_config;
CREATE POLICY "Service role admin tariff management"
    ON public.tariff_config
    FOR ALL
    TO service_role
    USING (true)
    WITH CHECK (true);

-- ----------------------------------------------------------------------------
-- 3. Seed Data: Default Egyptian Electricity Tariff (2024/2025/2026)
-- ----------------------------------------------------------------------------
INSERT INTO public.tariff_config (version, name, tiers_json, is_active)
VALUES (
    202401,
    'Egyptian Residential Electricity Tariff 2024/2025',
    '[
        {"from_kwh": 0, "to_kwh": 50, "rate_per_kwh": 0.68, "customer_service_charge": 1.0},
        {"from_kwh": 50, "to_kwh": 100, "rate_per_kwh": 0.78, "customer_service_charge": 2.0},
        {"from_kwh": 100, "to_kwh": 200, "rate_per_kwh": 0.95, "customer_service_charge": 6.0},
        {"from_kwh": 200, "to_kwh": 350, "rate_per_kwh": 1.55, "customer_service_charge": 11.0},
        {"from_kwh": 350, "to_kwh": 650, "rate_per_kwh": 1.95, "customer_service_charge": 15.0},
        {"from_kwh": 650, "to_kwh": 1000, "rate_per_kwh": 2.10, "customer_service_charge": 25.0},
        {"from_kwh": 1000, "to_kwh": null, "rate_per_kwh": 2.23, "customer_service_charge": 40.0}
    ]'::jsonb,
    TRUE
)
ON CONFLICT (version) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 4. Seed Data: ~20 Built-in Verified Egyptian Household Appliances
-- ----------------------------------------------------------------------------
INSERT INTO public.appliances_catalog (id, brand, model_code, display_name_ar, category, behavior, kwh_per_unit, is_verified)
VALUES
    ('ac_1_5hp', 'Sharp / Carrier', 'AH-A12UCE', 'تكييف 1.5 حصان (بارد/ساخن)', 'comfort', 'hourly', 1.10, TRUE),
    ('ac_2_25hp', 'Sharp / Carrier / LG', 'AH-A18UCE', 'تكييف 2.25 حصان', 'comfort', 'hourly', 1.65, TRUE),
    ('ac_3hp', 'Carrier / Gree', '53QHCT24', 'تكييف 3 حصان', 'comfort', 'hourly', 2.20, TRUE),
    ('water_heater_50l', 'Olympic / Ariston', 'EG-50L', 'سخان مياه كهربائي 50 لتر', 'essential', 'hourly', 1.20, TRUE),
    ('water_heater_80l', 'Olympic / Tornado', 'EG-80L', 'سخان مياه كهربائي 80 لتر', 'essential', 'hourly', 1.50, TRUE),
    ('washing_machine_auto', 'LG / Zanussi', 'F4R3TYG6P', 'غسالة ملابس فول أوتوماتيك', 'comfort', 'cycleBased', 1.30, TRUE),
    ('washing_machine_top', 'Toshiba / Fresh', 'AEW-8460', 'غسالة ملابس فوق أوتوماتيك', 'comfort', 'cycleBased', 0.40, TRUE),
    ('dishwasher', 'Beko / Bosch', 'DFS05024W', 'غسالة أطباق 14 فرد', 'comfort', 'cycleBased', 1.15, TRUE),
    ('kettle_electric', 'Mienta / Tefal', 'EK-200', 'غلاية مياه كهربائية (كاتيل)', 'leisure', 'cycleBased', 0.09, TRUE),
    ('microwave', 'Sharp / Samsung', 'R-200CS', 'ميكروويف 25 لتر', 'leisure', 'cycleBased', 0.08, TRUE),
    ('electric_oven', 'Fresh / Tornado', 'FR-45L', 'فرن كهربائي منزلي', 'essential', 'hourly', 2.00, TRUE),
    ('air_fryer', 'Philips / Tefal', 'HD9252', 'قلاية هوائية (Air Fryer)', 'comfort', 'cycleBased', 0.60, TRUE),
    ('clothes_iron', 'Philips / Braun', 'GC1740', 'مكواة ملابس بخارية', 'essential', 'hourly', 1.50, TRUE),
    ('vacuum_cleaner', 'Panasonic / Toshiba', 'MC-CL561', 'مكنسة كهربائية', 'comfort', 'hourly', 1.60, TRUE),
    ('fan_stand', 'Toshiba / Fresh', 'EFS-74', 'مروحة عمودية / سقف', 'essential', 'hourly', 0.065, TRUE),
    ('smart_tv_55', 'Samsung / LG', 'CU7000-55', 'شاشة تلفزيون سمارت 55-65 بوصة', 'leisure', 'hourly', 0.12, TRUE),
    ('desktop_gaming_pc', 'Custom / HP / Dell', 'PC-RIG-500', 'كمبيوتر مكتبي / ألعاب', 'leisure', 'hourly', 0.35, TRUE),
    ('soundbar', 'Samsung / Sony', 'HW-C450', 'نظام صوتي / ساوند بار', 'leisure', 'hourly', 0.08, TRUE),
    ('water_dispenser', 'Berjan / Fresh', 'WD-300', 'موزع مياه (كولمن ساخن/بارد)', 'comfort', 'hourly', 0.40, TRUE),
    ('espresso_machine', 'DeLonghi / Nespresso', 'EC685', 'ماكينة قهوة إسبريسو', 'leisure', 'cycleBased', 0.07, TRUE)
ON CONFLICT (id) DO UPDATE SET
    brand = EXCLUDED.brand,
    model_code = EXCLUDED.model_code,
    display_name_ar = EXCLUDED.display_name_ar,
    category = EXCLUDED.category,
    behavior = EXCLUDED.behavior,
    kwh_per_unit = EXCLUDED.kwh_per_unit,
    is_verified = EXCLUDED.is_verified;
