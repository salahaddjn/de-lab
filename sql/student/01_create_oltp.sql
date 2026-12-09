-- Lab 1: tự hoàn thiện DDL theo business requirements và data contract.
-- Viết CREATE SCHEMA core, CREATE TABLE cho 6 entity, PK/FK/CHECK/UNIQUE,
-- index, và các câu SELECT kiểm chứng. Không nạp seed data ở Lab 1.

CREATE SCHEMA IF NOT EXISTS core;
SET search_path TO core;
DROP TABLE IF EXISTS "payments";
DROP TABLE IF EXISTS "order_items";
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS "orders";
DROP TABLE IF EXISTS customers;

DROP TYPE IF EXISTS product_statuses;
DROP TYPE IF EXISTS "customer_status";
DROP TYPE IF EXISTS "order_statuses";
DROP TYPE IF EXISTS "sales_channel";
DROP FUNCTION IF EXISTS core.check_payment_date();
DROP TYPE IF EXISTS "payment_statuses";
DROP TYPE IF EXISTS "payment_methods";

-- TODO: categories
CREATE TABLE IF NOT EXISTS "categories" (
    "id" VARCHAR(10) NOT NULL PRIMARY KEY,
    "category_name" VARCHAR(50) NOT NULL UNIQUE,
    "source_system" VARCHAR(64) NOT NULL,
    "ingested_at" TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMPTZ NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- TODO: customers
CREATE TYPE "customer_status" AS ENUM ('active', 'inactive');
CREATE TABLE "customers" (
    "id" VARCHAR(10) NOT NULL PRIMARY KEY,
    "first_name" VARCHAR(32) NOT NULL,
    "last_name" VARCHAR(32) NOT NULL,
    "email" VARCHAR(64) NOT NULL UNIQUE,
    "status" "customer_status" NOT NULL DEFAULT 'active',
    "source_system" VARCHAR(64) NOT NULL,
    "ingested_at" TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMPTZ NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- TODO: products

CREATE TYPE "product_statuses" AS ENUM ('active', 'inactive', 'discontinued');

CREATE TABLE IF NOT EXISTS "products" (
    "id" VARCHAR(10) NOT NULL PRIMARY KEY,
    "category_id" VARCHAR(10) NOT NULL,
    "product_name" VARCHAR(50) NOT NULL,
    "product_price" NUMERIC(14, 2) NOT NULL CHECK ("product_price" >= 0),
    "cost_price" NUMERIC(14, 2) NOT NULL CHECK ("cost_price" >= 0),
    "product_status" product_statuses NOT NULL DEFAULT 'active',
    "source_system" VARCHAR(64) NOT NULL,
    "ingested_at" TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMPTZ NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    FOREIGN KEY ("category_id") REFERENCES "categories" ("id")
);

-- TODO: orders

CREATE TYPE "order_statuses" AS ENUM ('pending', 'confirmed', 'completed', 'shipped', 'cancelled');
CREATE TYPE "sales_channel" AS ENUM ('web', 'mobile_app', 'social');
CREATE TABLE IF NOT EXISTS "orders" (
    "id" VARCHAR(10) NOT NULL PRIMARY KEY,
    "customer_id" VARCHAR(10) NOT NULL,
    "order_date" TIMESTAMPTZ NOT NULL,
    "status" "order_statuses" NOT NULL,
    "channel" "sales_channel" NOT NULL,
    "source_system" VARCHAR(64) NOT NULL,
    "ingested_at" TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMPTZ NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    FOREIGN KEY ("customer_id") REFERENCES "customers" ("id")
);


-- TODO: order_items
CREATE TABLE IF NOT EXISTS "order_items" (
    "id" VARCHAR(11) NOT NULL PRIMARY KEY,
    "order_id" VARCHAR(10) NOT NULL,
    "product_id" VARCHAR(10) NOT NULL,
    "quantity" INT NOT NULL CHECK("quantity" > 0),
    "selling_price" NUMERIC(14, 2) NOT NULL CHECK ("selling_price" >= 0),
    "discount" NUMERIC(14, 2) NOT NULL CHECK ("discount" <= "selling_price" * "quantity" AND "discount" >= 0),
    "source_system" VARCHAR(64) NOT NULL,
    "ingested_at" TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMPTZ NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    FOREIGN KEY ("order_id") REFERENCES "orders" ("id"),
    FOREIGN KEY ("product_id") REFERENCES "products" ("id")
);

-- TODO: payments
CREATE TYPE "payment_statuses" AS ENUM ('pending', 'success', 'failed', 'refunded');
CREATE TYPE "payment_methods" AS ENUM ('cash', 'bank_transfer', 'card', 'e_wallet');
CREATE TABLE "payments" (
    "id" VARCHAR(10) NOT NULL PRIMARY KEY,
    "order_id" VARCHAR(10) NOT NULL,
    "payment_date" TIMESTAMPTZ NOT NULL,
    "payment_method" "payment_methods" NOT NULL,
    "payment_status" "payment_statuses" NOT NULL,
    "source_system" VARCHAR(64) NOT NULL,
    "ingested_at" TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    "updated_at" TIMESTAMPTZ NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    FOREIGN KEY ("order_id") REFERENCES "orders" ("id")
);

CREATE FUNCTION core.check_payment_date() RETURNS TRIGGER AS $$
    DECLARE
    v_order_date TIMESTAMPTZ;
        BEGIN
        SELECT "order_date" INTO v_order_date
        FROM core."orders"
        WHERE "id" = NEW."order_id";

        IF NEW."payment_date" < v_order_date THEN
            RAISE EXCEPTION 'payment_date must not be earlier than order_date of order %', NEW."order_id"
                USING ERRCODE = 'check_violation';
        END IF;

        RETURN NEW;
        END;
    $$ LANGUAGE plpgsql;

CREATE TRIGGER "trg_payments_check_date"
    BEFORE INSERT OR UPDATE OF "payment_date" ON "payments"
    FOR EACH ROW EXECUTE FUNCTION core."check_payment_date"();

-- TODO: indexes and verification queries
CREATE INDEX IF NOT EXISTS idx_products_category_id   ON products (category_id);
CREATE INDEX IF NOT EXISTS idx_orders_customer_id     ON orders (customer_id);
CREATE INDEX IF NOT EXISTS idx_order_items_order_id   ON order_items (order_id);
CREATE INDEX IF NOT EXISTS idx_order_items_product_id ON order_items (product_id);
CREATE INDEX IF NOT EXISTS idx_payments_order_id      ON payments (order_id);
CREATE INDEX IF NOT EXISTS idx_orders_order_date      ON orders (order_date);

SELECT count(*) FROM information_schema.tables
WHERE table_schema='core' AND table_type='BASE TABLE';

SELECT conrelid::regclass AS bang_con, confrelid::regclass AS bang_cha, conname
FROM pg_constraint WHERE contype='f' AND connamespace='core'::regnamespace;

BEGIN;
INSERT INTO core.products (id, category_id, product_name, product_price, cost_price, source_system, updated_at)
VALUES ('PRD000001','CAT999','Test',100,50,'manual',NOW());
ROLLBACK;