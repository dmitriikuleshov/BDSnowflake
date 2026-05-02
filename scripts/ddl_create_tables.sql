CREATE TABLE staging_sales
(
    id                    SERIAL NOT NULL PRIMARY KEY,
    external_id           INTEGER,
    customer_inner_id     SERIAL NOT NULL,
    customer_first_name   TEXT,
    customer_last_name    TEXT,
    customer_age          INTEGER,
    customer_email        TEXT,
    customer_country      TEXT,
    customer_postal_code  TEXT,
    customer_pet_inner_id SERIAL NOT NULL,
    customer_pet_type     TEXT,
    customer_pet_name     TEXT,
    customer_pet_breed    TEXT,
    seller_inner_id       SERIAL NOT NULL,
    seller_first_name     TEXT,
    seller_last_name      TEXT,
    seller_email          TEXT,
    seller_country        TEXT,
    seller_postal_code    TEXT,
    product_inner_id      SERIAL NOT NULL,
    product_name          TEXT,
    product_category      TEXT,
    product_price         DOUBLE PRECISION,
    product_quantity      INTEGER,
    sale_date             DATE,
    sale_customer_id      INTEGER,
    sale_seller_id        INTEGER,
    sale_product_id       INTEGER,
    sale_quantity         INTEGER,
    sale_total_price      DOUBLE PRECISION,
    store_inner_id        SERIAL NOT NULL,
    store_name            TEXT,
    store_location        TEXT,
    store_city            TEXT,
    store_state           TEXT,
    store_country         TEXT,
    store_phone           TEXT,
    store_email           TEXT,
    pet_category          TEXT,
    product_weight        DOUBLE PRECISION,
    product_color         TEXT,
    product_size          TEXT,
    product_brand         TEXT,
    product_material      TEXT,
    product_description   TEXT,
    product_rating        DOUBLE PRECISION,
    product_reviews       INTEGER,
    product_release_date  DATE,
    product_expiry_date   DATE,
    supplier_inner_id     SERIAL NOT NULL,
    supplier_name         TEXT,
    supplier_contact      TEXT,
    supplier_email        TEXT,
    supplier_phone        TEXT,
    supplier_address      TEXT,
    supplier_city         TEXT,
    supplier_country      TEXT
);

CREATE TABLE dim_location
(
    id            SERIAL NOT NULL PRIMARY KEY,
    country       TEXT   NOT NULL,
    city          TEXT,
    state         TEXT,
    postal_code   TEXT,
    address       TEXT,
    location_name TEXT
);

CREATE TABLE dim_customer_pet
(
    id    SERIAL NOT NULL PRIMARY KEY,
    name  TEXT   NOT NULL,
    breed TEXT   NOT NULL,
    type  TEXT   NOT NULL
);

CREATE TABLE dim_customer
(
    id          SERIAL  NOT NULL PRIMARY KEY,
    first_name  TEXT    NOT NULL,
    last_name   TEXT    NOT NULL,
    email       TEXT    NOT NULL UNIQUE,
    age         INTEGER NOT NULL,
    pet_id      INTEGER REFERENCES dim_customer_pet (id),
    location_id INTEGER REFERENCES dim_location (id)
);

CREATE TABLE dim_seller
(
    id          SERIAL NOT NULL PRIMARY KEY,
    first_name  TEXT   NOT NULL,
    last_name   TEXT   NOT NULL,
    email       TEXT   NOT NULL UNIQUE,
    location_id INTEGER REFERENCES dim_location (id)
);

CREATE TABLE dim_supplier
(
    id          SERIAL NOT NULL PRIMARY KEY,
    contact     TEXT   NOT NULL,
    email       TEXT   NOT NULL UNIQUE,
    name        TEXT   NOT NULL,
    phone       TEXT   NOT NULL UNIQUE,
    location_id INTEGER REFERENCES dim_location (id)
);

CREATE TABLE dim_product_category
(
    id   SERIAL NOT NULL PRIMARY KEY,
    name TEXT   NOT NULL UNIQUE
);

CREATE TABLE dim_product_brand
(
    id   SERIAL NOT NULL PRIMARY KEY,
    name TEXT   NOT NULL UNIQUE
);

CREATE TABLE dim_product_material
(
    id   SERIAL NOT NULL PRIMARY KEY,
    name TEXT   NOT NULL UNIQUE
);

CREATE TABLE dim_product_color
(
    id   SERIAL NOT NULL PRIMARY KEY,
    name TEXT   NOT NULL UNIQUE
);

CREATE TABLE dim_product_size
(
    id   SERIAL NOT NULL PRIMARY KEY,
    name TEXT   NOT NULL UNIQUE
);

CREATE TABLE dim_product
(
    id           SERIAL           NOT NULL PRIMARY KEY,
    name         TEXT             NOT NULL,
    description  TEXT             NOT NULL,
    price        DOUBLE PRECISION NOT NULL,
    quantity     INTEGER          NOT NULL,
    weight       DOUBLE PRECISION NOT NULL,
    rating       DOUBLE PRECISION NOT NULL,
    reviews      INTEGER          NOT NULL,
    release_date DATE             NOT NULL,
    expiry_date  DATE             NOT NULL,
    category_id  INTEGER          NOT NULL REFERENCES dim_product_category (id),
    brand_id     INTEGER          NOT NULL REFERENCES dim_product_brand (id),
    material_id  INTEGER          NOT NULL REFERENCES dim_product_material (id),
    color_id     INTEGER          NOT NULL REFERENCES dim_product_color (id),
    size_id      INTEGER          NOT NULL REFERENCES dim_product_size (id)
);

CREATE TABLE dim_store
(
    id          SERIAL NOT NULL PRIMARY KEY,
    email       TEXT   NOT NULL UNIQUE,
    name        TEXT   NOT NULL,
    phone       TEXT   NOT NULL UNIQUE,
    location_id INTEGER REFERENCES dim_location (id)
);

CREATE TABLE dim_pet_category
(
    id   SERIAL NOT NULL PRIMARY KEY,
    name TEXT   NOT NULL UNIQUE
);

CREATE TABLE fact_sale
(
    id              SERIAL           NOT NULL PRIMARY KEY,
    customer_id     INTEGER          NOT NULL REFERENCES dim_customer (id),
    date            DATE             NOT NULL,
    product_id      INTEGER          NOT NULL REFERENCES dim_product (id),
    quantity        INTEGER          NOT NULL,
    seller_id       INTEGER          NOT NULL REFERENCES dim_seller (id),
    store_id        INTEGER          NOT NULL REFERENCES dim_store (id),
    total_price     DOUBLE PRECISION NOT NULL,
    pet_category_id INTEGER          NOT NULL REFERENCES dim_pet_category (id),
    supplier_id     INTEGER          NOT NULL REFERENCES dim_supplier (id)
);
