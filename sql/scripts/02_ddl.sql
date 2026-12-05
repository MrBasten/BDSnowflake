CREATE SCHEMA mart;

CREATE TABLE mart.dim_country (
    country_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL UNIQUE
);

CREATE TABLE mart.dim_city (
    city_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    country_id integer NOT NULL REFERENCES mart.dim_country,
    name text NOT NULL,
    state_code text,
    UNIQUE NULLS NOT DISTINCT (country_id, name, state_code)
);

CREATE TABLE mart.dim_pet_profile (
    pet_profile_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pet_type text NOT NULL,
    breed text NOT NULL,
    UNIQUE (pet_type, breed)
);

CREATE TABLE mart.dim_product_category (
    category_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL UNIQUE
);

CREATE TABLE mart.dim_pet_category (
    pet_category_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL UNIQUE
);

CREATE TABLE mart.dim_brand (
    brand_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL UNIQUE
);

CREATE TABLE mart.dim_date (
    calendar_date date PRIMARY KEY,
    calendar_year integer GENERATED ALWAYS AS (extract(year FROM calendar_date)) STORED,
    calendar_quarter integer GENERATED ALWAYS AS (extract(quarter FROM calendar_date)) STORED,
    calendar_month integer GENERATED ALWAYS AS (extract(month FROM calendar_date)) STORED,
    iso_weekday integer GENERATED ALWAYS AS (extract(isodow FROM calendar_date)) STORED
);

CREATE TABLE mart.dim_customer (
    source_file smallint NOT NULL,
    customer_id integer NOT NULL,
    first_name text NOT NULL,
    last_name text NOT NULL,
    age smallint NOT NULL,
    email text NOT NULL,
    country_id integer NOT NULL REFERENCES mart.dim_country,
    postal_code text,
    pet_profile_id integer NOT NULL REFERENCES mart.dim_pet_profile,
    pet_name text NOT NULL,
    PRIMARY KEY (source_file, customer_id)
);

CREATE TABLE mart.dim_seller (
    source_file smallint NOT NULL,
    seller_id integer NOT NULL,
    first_name text NOT NULL,
    last_name text NOT NULL,
    email text NOT NULL,
    country_id integer NOT NULL REFERENCES mart.dim_country,
    postal_code text,
    PRIMARY KEY (source_file, seller_id)
);

CREATE TABLE mart.dim_store (
    store_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL,
    location text NOT NULL,
    city_id integer NOT NULL REFERENCES mart.dim_city,
    phone text NOT NULL,
    email text NOT NULL UNIQUE
);

CREATE TABLE mart.dim_supplier (
    supplier_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL,
    contact_name text NOT NULL,
    email text NOT NULL UNIQUE,
    phone text NOT NULL,
    address text NOT NULL,
    city_id integer NOT NULL REFERENCES mart.dim_city
);

CREATE TABLE mart.dim_product (
    source_file smallint NOT NULL,
    product_id integer NOT NULL,
    name text NOT NULL,
    category_id integer NOT NULL REFERENCES mart.dim_product_category,
    pet_category_id integer NOT NULL REFERENCES mart.dim_pet_category,
    brand_id integer NOT NULL REFERENCES mart.dim_brand,
    supplier_id integer NOT NULL REFERENCES mart.dim_supplier,
    price numeric(12, 2) NOT NULL,
    stock_quantity integer NOT NULL,
    weight numeric(8, 1) NOT NULL,
    color text NOT NULL,
    size text NOT NULL,
    material text NOT NULL,
    description text NOT NULL,
    rating numeric(2, 1) NOT NULL,
    review_count integer NOT NULL,
    release_date date NOT NULL,
    expiry_date date NOT NULL,
    PRIMARY KEY (source_file, product_id)
);

CREATE TABLE mart.fact_sale (
    source_file smallint NOT NULL,
    source_id integer NOT NULL,
    sale_date date NOT NULL REFERENCES mart.dim_date,
    customer_id integer NOT NULL,
    seller_id integer NOT NULL,
    product_id integer NOT NULL,
    store_id integer NOT NULL REFERENCES mart.dim_store,
    quantity integer NOT NULL CHECK (quantity > 0),
    total_price numeric(12, 2) NOT NULL CHECK (total_price >= 0),
    PRIMARY KEY (source_file, source_id),
    FOREIGN KEY (source_file, customer_id) REFERENCES mart.dim_customer,
    FOREIGN KEY (source_file, seller_id) REFERENCES mart.dim_seller,
    FOREIGN KEY (source_file, product_id) REFERENCES mart.dim_product
);
