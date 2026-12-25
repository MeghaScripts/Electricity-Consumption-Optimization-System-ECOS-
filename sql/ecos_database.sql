-- ================================================================
--  ELECTRICITY CONSUMPTION OPTIMIZATION SYSTEM (ECOS)
--  Complete MySQL Database Schema + Sample Data
--  Run this file first before starting the application
-- ================================================================

CREATE DATABASE IF NOT EXISTS ecos_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ecos_db;

-- ================================================================
-- TABLE 1: users
-- ================================================================
CREATE TABLE IF NOT EXISTS users (
    user_id       INT AUTO_INCREMENT PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone         VARCHAR(15),
    address       TEXT,
    city          VARCHAR(50) DEFAULT 'Bangalore',
    role          ENUM('admin','user') DEFAULT 'user',
    energy_score  DECIMAL(5,2) DEFAULT 75.00,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login    TIMESTAMP NULL,
    is_active     BOOLEAN DEFAULT TRUE
);

-- ================================================================
-- TABLE 2: appliances
-- ================================================================
CREATE TABLE IF NOT EXISTS appliances (
    appliance_id  INT AUTO_INCREMENT PRIMARY KEY,
    user_id       INT NOT NULL,
    name          VARCHAR(100) NOT NULL,
    category      ENUM('cooling','heating','lighting','kitchen','entertainment','laundry','other') NOT NULL,
    wattage       DECIMAL(10,2) NOT NULL,
    room          VARCHAR(50),
    brand         VARCHAR(50),
    purchase_year YEAR,
    is_active     BOOLEAN DEFAULT TRUE,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ================================================================
-- TABLE 3: energy_usage
-- ================================================================
CREATE TABLE IF NOT EXISTS energy_usage (
    usage_id       INT AUTO_INCREMENT PRIMARY KEY,
    appliance_id   INT NOT NULL,
    user_id        INT NOT NULL,
    usage_date     DATE NOT NULL,
    start_time     TIME NOT NULL,
    end_time       TIME NOT NULL,
    hours_used     DECIMAL(5,2) NOT NULL,
    units_consumed DECIMAL(10,4) NOT NULL,
    cost_estimate  DECIMAL(10,2) NOT NULL,
    is_peak_hour   BOOLEAN DEFAULT FALSE,
    logged_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (appliance_id) REFERENCES appliances(appliance_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ================================================================
-- TABLE 4: billing
-- ================================================================
CREATE TABLE IF NOT EXISTS billing (
    bill_id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id         INT NOT NULL,
    billing_month   VARCHAR(7) NOT NULL,
    total_units     DECIMAL(10,4) NOT NULL DEFAULT 0,
    predicted_units DECIMAL(10,4) DEFAULT 0,
    actual_bill     DECIMAL(10,2) DEFAULT 0,
    predicted_bill  DECIMAL(10,2) DEFAULT 0,
    fixed_charges   DECIMAL(10,2) DEFAULT 50.00,
    taxes           DECIMAL(10,2) DEFAULT 0,
    status          ENUM('predicted','actual','paid') DEFAULT 'predicted',
    generated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_month (user_id, billing_month)
);

-- ================================================================
-- TABLE 5: optimization_rules
-- ================================================================
CREATE TABLE IF NOT EXISTS optimization_rules (
    rule_id         INT AUTO_INCREMENT PRIMARY KEY,
    rule_name       VARCHAR(100) NOT NULL,
    rule_category   ENUM('peak','appliance','behavioral','slab','seasonal') NOT NULL,
    condition_type  VARCHAR(100) NOT NULL,
    threshold_value DECIMAL(10,2),
    suggestion      TEXT NOT NULL,
    saving_estimate VARCHAR(50),
    icon            VARCHAR(10) DEFAULT '💡',
    priority        ENUM('high','medium','low') DEFAULT 'medium',
    is_active       BOOLEAN DEFAULT TRUE
);

-- ================================================================
-- TABLE 6: peak_hours_config
-- ================================================================
CREATE TABLE IF NOT EXISTS peak_hours_config (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    day_type    ENUM('weekday','weekend','all') DEFAULT 'all',
    start_hour  INT NOT NULL,
    end_hour    INT NOT NULL,
    multiplier  DECIMAL(3,2) DEFAULT 1.50,
    label       VARCHAR(50)
);

-- ================================================================
-- SAMPLE DATA: Admin + Users (password = "password123" hashed simply)
-- ================================================================
INSERT INTO users (full_name, email, password_hash, phone, city, role, energy_score) VALUES
('Admin ECOS',     'admin@ecos.com',   MD5('admin123'),    '9900000001', 'Bangalore', 'admin', 95.00),
('Rahul Sharma',   'rahul@ecos.com',   MD5('password123'), '9900000002', 'Bangalore', 'user',  72.50),
('Priya Patel',    'priya@ecos.com',   MD5('password123'), '9900000003', 'Mumbai',    'user',  88.00),
('Arjun Singh',    'arjun@ecos.com',   MD5('password123'), '9900000004', 'Delhi',     'user',  61.00),
('Sneha Reddy',    'sneha@ecos.com',   MD5('password123'), '9900000005', 'Hyderabad', 'user',  80.50);

-- ================================================================
-- SAMPLE DATA: Appliances
-- ================================================================
INSERT INTO appliances (user_id, name, category, wattage, room, brand, purchase_year) VALUES
(2, 'Split AC 1.5 Ton',    'cooling',       1500.00, 'Bedroom',     'Voltas',   2021),
(2, 'Refrigerator 300L',   'kitchen',        150.00, 'Kitchen',     'Samsung',  2019),
(2, 'LED TV 55 inch',      'entertainment',   80.00, 'Living Room', 'Sony',     2022),
(2, 'Washing Machine',     'laundry',        500.00, 'Utility',     'LG',       2020),
(2, 'Water Heater (Geyser)','heating',       2000.00, 'Bathroom',   'Havells',  2020),
(2, 'Ceiling Fan x3',      'cooling',        240.00, 'All Rooms',   'Orient',   2018),
(2, 'LED Bulbs x10',       'lighting',        60.00, 'All Rooms',   'Philips',  2022),
(2, 'Microwave Oven',      'kitchen',        900.00, 'Kitchen',     'LG',       2021),
(3, 'Window AC 1.5 Ton',   'cooling',       1400.00, 'Bedroom',     'Blue Star', 2020),
(3, 'Refrigerator 250L',   'kitchen',        120.00, 'Kitchen',     'Whirlpool', 2018),
(3, 'Laptop',              'entertainment',   65.00, 'Study Room',  'Dell',     2022),
(3, 'Ceiling Fan x2',      'cooling',        160.00, 'All Rooms',   'Havells',  2019),
(4, 'Desert Cooler',       'cooling',        200.00, 'Living Room', 'Symphony', 2021),
(4, 'Refrigerator 200L',   'kitchen',        100.00, 'Kitchen',     'Godrej',   2017),
(4, 'Iron',                'other',         1000.00, 'Utility',     'Philips',  2020),
(5, 'Inverter AC 1.0 Ton', 'cooling',        900.00, 'Bedroom',     'Daikin',  2022),
(5, 'Refrigerator 350L',   'kitchen',        200.00, 'Kitchen',     'LG',       2021),
(5, 'Dishwasher',          'kitchen',       1200.00, 'Kitchen',     'Bosch',    2022);

-- ================================================================
-- SAMPLE DATA: Energy Usage (last 30 days for user 2)
-- ================================================================
INSERT INTO energy_usage (appliance_id, user_id, usage_date, start_time, end_time, hours_used, units_consumed, cost_estimate, is_peak_hour) VALUES
(1, 2, CURDATE() - INTERVAL 1 DAY,  '22:00:00', '06:00:00', 8.0,  12.0000, 72.00, FALSE),
(1, 2, CURDATE() - INTERVAL 2 DAY,  '21:00:00', '06:00:00', 9.0,  13.5000, 81.00, TRUE),
(1, 2, CURDATE() - INTERVAL 3 DAY,  '22:00:00', '05:00:00', 7.0,  10.5000, 63.00, FALSE),
(2, 2, CURDATE() - INTERVAL 1 DAY,  '00:00:00', '23:59:59', 24.0,  3.6000, 21.60, FALSE),
(2, 2, CURDATE() - INTERVAL 2 DAY,  '00:00:00', '23:59:59', 24.0,  3.6000, 21.60, FALSE),
(3, 2, CURDATE() - INTERVAL 1 DAY,  '18:00:00', '22:00:00', 4.0,   0.3200,  1.92, TRUE),
(3, 2, CURDATE() - INTERVAL 2 DAY,  '19:00:00', '23:00:00', 4.0,   0.3200,  1.92, TRUE),
(4, 2, CURDATE() - INTERVAL 1 DAY,  '08:00:00', '09:00:00', 1.0,   0.5000,  3.00, FALSE),
(5, 2, CURDATE() - INTERVAL 1 DAY,  '06:00:00', '06:30:00', 0.5,   1.0000,  6.00, FALSE),
(5, 2, CURDATE() - INTERVAL 2 DAY,  '06:00:00', '06:30:00', 0.5,   1.0000,  6.00, FALSE),
(6, 2, CURDATE() - INTERVAL 1 DAY,  '08:00:00', '22:00:00', 14.0,  3.3600, 20.16, TRUE),
(7, 2, CURDATE() - INTERVAL 1 DAY,  '18:00:00', '22:00:00', 4.0,   0.2400,  1.44, TRUE),
(8, 2, CURDATE() - INTERVAL 1 DAY,  '19:00:00', '19:20:00', 0.3,   0.2700,  1.62, TRUE),
(1, 2, CURDATE() - INTERVAL 4 DAY,  '22:00:00', '06:00:00', 8.0,  12.0000, 72.00, FALSE),
(1, 2, CURDATE() - INTERVAL 5 DAY,  '21:00:00', '06:00:00', 9.0,  13.5000, 81.00, TRUE),
(2, 2, CURDATE() - INTERVAL 4 DAY,  '00:00:00', '23:59:59', 24.0,  3.6000, 21.60, FALSE),
(3, 2, CURDATE() - INTERVAL 5 DAY,  '18:00:00', '22:00:00', 4.0,   0.3200,  1.92, TRUE),
(5, 2, CURDATE() - INTERVAL 5 DAY,  '06:00:00', '06:30:00', 0.5,   1.0000,  6.00, FALSE),
(6, 2, CURDATE() - INTERVAL 5 DAY,  '08:00:00', '22:00:00', 14.0,  3.3600, 20.16, TRUE),
(1, 2, CURDATE() - INTERVAL 7 DAY,  '22:00:00', '06:00:00', 8.0,  12.0000, 72.00, FALSE),
(1, 2, CURDATE() - INTERVAL 10 DAY, '22:00:00', '05:00:00', 7.0,  10.5000, 63.00, FALSE),
(2, 2, CURDATE() - INTERVAL 7 DAY,  '00:00:00', '23:59:59', 24.0,  3.6000, 21.60, FALSE),
(4, 2, CURDATE() - INTERVAL 7 DAY,  '08:00:00', '09:00:00', 1.0,   0.5000,  3.00, FALSE),
(5, 2, CURDATE() - INTERVAL 7 DAY,  '06:00:00', '06:30:00', 0.5,   1.0000,  6.00, FALSE);

-- ================================================================
-- SAMPLE DATA: Billing
-- ================================================================
INSERT INTO billing (user_id, billing_month, total_units, predicted_units, actual_bill, predicted_bill, fixed_charges, taxes, status) VALUES
(2, DATE_FORMAT(NOW() - INTERVAL 2 MONTH, '%Y-%m'), 285.50, 290.00, 1456.50, 1480.00, 50.00, 145.65, 'paid'),
(2, DATE_FORMAT(NOW() - INTERVAL 1 MONTH, '%Y-%m'), 312.00, 308.00, 1623.50, 1600.00, 50.00, 162.35, 'actual'),
(2, DATE_FORMAT(NOW(), '%Y-%m'),                     145.00, 310.00,    0.00, 1590.00, 50.00,   0.00, 'predicted'),
(3, DATE_FORMAT(NOW() - INTERVAL 1 MONTH, '%Y-%m'), 198.00, 200.00,  980.00, 1000.00, 50.00,  98.00, 'actual'),
(3, DATE_FORMAT(NOW(), '%Y-%m'),                     95.00,  200.00,    0.00,  990.00, 50.00,   0.00, 'predicted');

-- ================================================================
-- SAMPLE DATA: Optimization Rules
-- ================================================================
INSERT INTO optimization_rules (rule_name, rule_category, condition_type, threshold_value, suggestion, saving_estimate, icon, priority) VALUES
('Peak Hour AC Alert',       'peak',        'peak_usage_high',   2.0,  'Your AC is running during peak hours (6PM-10PM). Shift usage to off-peak to save significantly.',  '₹150-200/month', '❄️', 'high'),
('AC Overuse Warning',       'appliance',   'ac_hours_high',     8.0,  'AC running more than 8 hrs/day detected. Reduce by 2 hours to cut your bill by 15%.',             '₹200-300/month', '🌡️', 'high'),
('Geyser Optimization',      'behavioral',  'geyser_peak',       0.5,  'Geyser uses 2kW! Use it before 6AM or after 10PM to avoid peak tariff charges.',                  '₹80-120/month',  '🚿', 'high'),
('Washing Machine Shift',    'behavioral',  'washing_peak',      1.0,  'Run washing machine on weekends in the morning (6AM-9AM) to avoid peak hour charges.',            '₹50-80/month',   '🫧', 'medium'),
('Refrigerator Efficiency',  'appliance',   'fridge_old',        5.0,  'Your refrigerator is over 5 years old. Cleaning coils and setting optimal temp can save 10%.',    '₹30-50/month',   '🧊', 'low'),
('Slab Limit Warning',       'slab',        'units_above_300',   300.0,'You are crossing the 300 unit slab! Each extra unit costs ₹6.60. Reduce now to save big.',        '₹100-400/month', '⚡', 'high'),
('LED Upgrade Suggestion',   'behavioral',  'non_led_detected',  60.0, 'Replace remaining non-LED bulbs. LED bulbs save 80% energy vs traditional bulbs.',               '₹20-40/month',   '💡', 'low'),
('Fan vs AC Trade-off',      'seasonal',    'fan_ac_combined',   3.0,  'Use ceiling fan with AC set to 26°C instead of 22°C. Each degree saves 6% on AC electricity.',   '₹120-180/month', '🌀', 'medium'),
('Standby Power Drain',      'behavioral',  'standby_detected',  0.1,  'Appliances on standby consume silent electricity. Unplug TV, chargers when not in use.',         '₹25-40/month',   '🔌', 'low'),
('High Bill Month Alert',    'slab',        'bill_above_2000',   2000.0,'Your bill is predicted above ₹2000! Immediate action needed. Review peak hour usage.',           '₹200-500/month', '🔴', 'high');

-- ================================================================
-- SAMPLE DATA: Peak Hours Configuration
-- ================================================================
INSERT INTO peak_hours_config (day_type, start_hour, end_hour, multiplier, label) VALUES
('weekday', 6,  9,  1.25, 'Morning Peak'),
('all',     18, 22, 1.50, 'Evening Peak'),
('weekday', 12, 14, 1.20, 'Afternoon Peak');

-- ================================================================
-- Useful views for reporting
-- ================================================================
CREATE OR REPLACE VIEW v_user_monthly_summary AS
SELECT 
    u.user_id,
    u.full_name,
    u.email,
    u.energy_score,
    DATE_FORMAT(eu.usage_date, '%Y-%m') AS month,
    COUNT(DISTINCT eu.appliance_id) AS appliances_used,
    SUM(eu.hours_used) AS total_hours,
    SUM(eu.units_consumed) AS total_units,
    SUM(eu.cost_estimate) AS total_cost,
    SUM(CASE WHEN eu.is_peak_hour = 1 THEN eu.units_consumed ELSE 0 END) AS peak_units
FROM users u
LEFT JOIN energy_usage eu ON u.user_id = eu.user_id
GROUP BY u.user_id, u.full_name, u.email, u.energy_score, month;

CREATE OR REPLACE VIEW v_appliance_usage_summary AS
SELECT 
    a.appliance_id,
    a.user_id,
    a.name AS appliance_name,
    a.category,
    a.wattage,
    DATE_FORMAT(eu.usage_date, '%Y-%m') AS month,
    SUM(eu.hours_used) AS total_hours,
    SUM(eu.units_consumed) AS total_units,
    SUM(eu.cost_estimate) AS total_cost
FROM appliances a
LEFT JOIN energy_usage eu ON a.appliance_id = eu.appliance_id
GROUP BY a.appliance_id, a.user_id, a.name, a.category, a.wattage, month;

-- Done!
SELECT 'ECOS Database setup complete!' AS Status;
