INSERT INTO mart.dim_country (name)
SELECT customer_country FROM staging.mock_data
UNION
SELECT seller_country FROM staging.mock_data
UNION
SELECT store_country FROM staging.mock_data
UNION
SELECT supplier_country FROM staging.mock_data;

INSERT INTO mart.dim_city (country_id, name, state_code)
SELECT country.country_id, locations.city, locations.state_code
FROM (
    SELECT store_country AS country, store_city AS city, store_state AS state_code
    FROM staging.mock_data
    UNION
    SELECT supplier_country, supplier_city, NULL
    FROM staging.mock_data
) AS locations
JOIN mart.dim_country AS country ON country.name = locations.country;

INSERT INTO mart.dim_pet_profile (pet_type, breed)
SELECT DISTINCT customer_pet_type, customer_pet_breed
FROM staging.mock_data;

INSERT INTO mart.dim_product_category (name)
SELECT DISTINCT product_category FROM staging.mock_data;

INSERT INTO mart.dim_pet_category (name)
SELECT DISTINCT pet_category FROM staging.mock_data;

INSERT INTO mart.dim_brand (name)
SELECT DISTINCT product_brand FROM staging.mock_data;

INSERT INTO mart.dim_date (calendar_date)
SELECT dates.first_date + days.day_offset
FROM (SELECT min(sale_date) AS first_date, max(sale_date) AS last_date FROM staging.mock_data) AS dates
CROSS JOIN LATERAL generate_series(0, dates.last_date - dates.first_date) AS days(day_offset);

INSERT INTO mart.dim_customer (
    source_file, customer_id, first_name, last_name, age, email,
    country_id, postal_code, pet_profile_id, pet_name
)
SELECT DISTINCT src.source_file, src.sale_customer_id, src.customer_first_name,
       src.customer_last_name, src.customer_age, src.customer_email,
       country.country_id, src.customer_postal_code, pet.pet_profile_id, src.customer_pet_name
FROM staging.mock_data AS src
JOIN mart.dim_country AS country ON country.name = src.customer_country
JOIN mart.dim_pet_profile AS pet
    ON pet.pet_type = src.customer_pet_type AND pet.breed = src.customer_pet_breed;

INSERT INTO mart.dim_seller (
    source_file, seller_id, first_name, last_name, email, country_id, postal_code
)
SELECT DISTINCT src.source_file, src.sale_seller_id, src.seller_first_name,
       src.seller_last_name, src.seller_email, country.country_id, src.seller_postal_code
FROM staging.mock_data AS src
JOIN mart.dim_country AS country ON country.name = src.seller_country;

INSERT INTO mart.dim_store (name, location, city_id, phone, email)
SELECT DISTINCT src.store_name, src.store_location, city.city_id, src.store_phone, src.store_email
FROM staging.mock_data AS src
JOIN mart.dim_country AS country ON country.name = src.store_country
JOIN mart.dim_city AS city
    ON city.country_id = country.country_id
    AND city.name = src.store_city
    AND city.state_code IS NOT DISTINCT FROM src.store_state;

INSERT INTO mart.dim_supplier (name, contact_name, email, phone, address, city_id)
SELECT DISTINCT src.supplier_name, src.supplier_contact, src.supplier_email,
       src.supplier_phone, src.supplier_address, city.city_id
FROM staging.mock_data AS src
JOIN mart.dim_country AS country ON country.name = src.supplier_country
JOIN mart.dim_city AS city
    ON city.country_id = country.country_id AND city.name = src.supplier_city
    AND city.state_code IS NULL;

INSERT INTO mart.dim_product (
    source_file, product_id, name, category_id, pet_category_id, brand_id,
    supplier_id, price, stock_quantity, weight, color, size, material,
    description, rating, review_count, release_date, expiry_date
)
SELECT DISTINCT src.source_file, src.sale_product_id, src.product_name,
       category.category_id, pet.pet_category_id, brand.brand_id, supplier.supplier_id,
       src.product_price, src.product_quantity, src.product_weight, src.product_color,
       src.product_size, src.product_material, src.product_description, src.product_rating,
       src.product_reviews, src.product_release_date, src.product_expiry_date
FROM staging.mock_data AS src
JOIN mart.dim_product_category AS category ON category.name = src.product_category
JOIN mart.dim_pet_category AS pet ON pet.name = src.pet_category
JOIN mart.dim_brand AS brand ON brand.name = src.product_brand
JOIN mart.dim_supplier AS supplier ON supplier.email = src.supplier_email;

INSERT INTO mart.fact_sale (
    source_file, source_id, sale_date, customer_id, seller_id, product_id,
    store_id, quantity, total_price
)
SELECT src.source_file, src.id, src.sale_date, src.sale_customer_id, src.sale_seller_id,
       src.sale_product_id, store.store_id, src.sale_quantity, src.sale_total_price
FROM staging.mock_data AS src
JOIN mart.dim_store AS store ON store.email = src.store_email;
