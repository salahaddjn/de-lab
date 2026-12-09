-- Lab 1: tự hoàn thiện DDL theo business requirements và data contract.
-- Viết CREATE SCHEMA core, CREATE TABLE cho 6 entity, PK/FK/CHECK/UNIQUE,
-- index, và các câu SELECT kiểm chứng. Không nạp seed data ở Lab 1.

CREATE SCHEMA IF NOT EXISTS core;
SET search_path TO core;

-- TODO: categories
CREATE TABLE IF NOT EXISTS "categories" (
    "id" VARCHAR(10) NOT NULL PRIMARY KEY,
    "category_name" VARCHAR(50) NOT NULL UNIQUE
);

CREATE TYPE "product_statuses" AS ENUM ('active', 'inactive', 'discontinued');

CREATE TABLE IF NOT EXISTS "products" (
    "id" VARCHAR(10) NOT NULL PRIMARY KEY,
    "category_id" VARCHAR(10) NOT NULL,
    "product_name" VARCHAR(50) NOT NULL,
    "selling_price" NUMERIC(14, 2) NOT NULL CHECK ("selling_price" >= 0),
    "cost_price" NUMERIC(12, 2) NOT NULL CHECK ("cost_price" >= 0),
    "product_status" product_statuses NOT NULL DEFAULT 'active',
    FOREIGN KEY ("category_id") REFERENCES "categories" ("id")
);

-- TODO: customers
-- TODO: products
-- TODO: orders
-- TODO: order_items
-- TODO: payments
-- TODO: indexes and verification queries
