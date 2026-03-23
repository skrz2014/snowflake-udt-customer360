-- =============================================================
-- 03_load_data.sql
-- Sample data: 10 realistic Indian banking customers
-- Two customers (CUST-1004, CUST-1008) have Pending KYC status
-- Author: Satish Kumar | https://medium.com/@snowflakechronicles
-- =============================================================

USE SCHEMA EMPLOYEE_DB.CUSTOMER_360;

-- Load CRM customers
INSERT INTO crm_customers VALUES
    ('CUST-1001', 'Rajesh Sharma',  45, 'rajesh.sharma@gmail.com',   '+91-9876543210', 'Premium',  '2020-03-15'),
    ('CUST-1002', 'Priya Nair',     32, 'priya.nair@outlook.com',    '+91-8765432109', 'Gold',     '2021-07-22'),
    ('CUST-1003', 'Amit Verma',     58, 'amit.verma@yahoo.com',      '+91-7654321098', 'Platinum', '2018-01-10'),
    ('CUST-1004', 'Sneha Patil',    27, 'sneha.patil@gmail.com',     '+91-6543210987', 'Silver',   '2023-05-01'),
    ('CUST-1005', 'Vikram Reddy',   39, 'vikram.reddy@hotmail.com',  '+91-5432109876', 'Gold',     '2019-11-30'),
    ('CUST-1006', 'Ananya Iyer',    41, 'ananya.iyer@gmail.com',     '+91-4321098765', 'Premium',  '2022-02-14'),
    ('CUST-1007', 'Suresh Kumar',   53, 'suresh.kumar@yahoo.com',    '+91-3210987654', 'Platinum', '2017-09-05'),
    ('CUST-1008', 'Deepika Menon',  29, 'deepika.menon@outlook.com', '+91-2109876543', 'Silver',   '2024-01-20'),
    ('CUST-1009', 'Karthik Bhat',   36, 'karthik.bhat@gmail.com',    '+91-1098765432', 'Gold',     '2020-08-11'),
    ('CUST-1010', 'Meera Joshi',    47, 'meera.joshi@gmail.com',     '+91-9087654321', 'Premium',  '2019-04-25');

-- Load KYC records
-- Note: addr2 is NULL for some customers — preserved intentionally
INSERT INTO kyc_records VALUES
    ('CUST-1001', '42 MG Road',          'Apt 301',  'Mumbai',    'Maharashtra', 'India', '400001', 'Verified', '2020-03-20'),
    ('CUST-1002', '15 Brigade Road',     NULL,        'Bangalore', 'Karnataka',   'India', '560001', 'Verified', '2021-07-28'),
    ('CUST-1003', '88 Park Street',      'Floor 2',  'Kolkata',   'West Bengal', 'India', '700016', 'Verified', '2018-01-15'),
    ('CUST-1004', '23 FC Road',          NULL,        'Pune',      'Maharashtra', 'India', '411005', 'Pending',  '2023-05-05'),
    ('CUST-1005', '7 Jubilee Hills',     'Villa 12', 'Hyderabad', 'Telangana',   'India', '500033', 'Verified', '2019-12-05'),
    ('CUST-1006', '56 Anna Salai',       NULL,        'Chennai',   'Tamil Nadu',  'India', '600002', 'Verified', '2022-02-20'),
    ('CUST-1007', '101 Connaught Place', 'Block A',  'New Delhi', 'Delhi',       'India', '110001', 'Verified', '2017-09-10'),
    ('CUST-1008', '33 Marine Drive',     NULL,        'Mumbai',    'Maharashtra', 'India', '400002', 'Pending',  '2024-01-25'),
    ('CUST-1009', '9 Koramangala',       'Suite 5',  'Bangalore', 'Karnataka',   'India', '560034', 'Verified', '2020-08-15'),
    ('CUST-1010', '67 SG Highway',       NULL,        'Ahmedabad', 'Gujarat',     'India', '380015', 'Verified', '2019-05-01');
