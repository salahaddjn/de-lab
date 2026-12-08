-- Lab 1: tự hoàn thiện DDL theo business requirements và data contract.
-- Viết CREATE SCHEMA core, CREATE TABLE cho 6 entity, PK/FK/CHECK/UNIQUE,
-- index, và các câu SELECT kiểm chứng. Không nạp seed data ở Lab 1.

CREATE SCHEMA IF NOT EXISTS core;
SET search_path TO core;


-- TODO: categories
CREATE TABLE IF NOT EXISTS "categories" (
    "category_id" VARCHAR(32) NOT NULL PRIMARY KEY,
    "category_name" VARCHAR(100) NOT NULL UNIQUE,

)

-- TODO: customers
-- TODO: products
-- TODO: orders
-- TODO: order_items
-- TODO: payments
-- TODO: indexes and verification queries
