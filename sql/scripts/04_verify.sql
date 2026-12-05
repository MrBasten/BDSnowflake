DO $$
DECLARE
    source_rows bigint;
    fact_rows bigint;
    unmatched_rows bigint;
BEGIN
    SELECT count(*) INTO source_rows FROM staging.mock_data;
    SELECT count(*) INTO fact_rows FROM mart.fact_sale;

    IF source_rows <> 10000 OR fact_rows <> source_rows THEN
        RAISE EXCEPTION 'Expected 10000 rows. Source: %, facts: %', source_rows, fact_rows;
    END IF;

    IF EXISTS (
        SELECT FROM staging.mock_data GROUP BY source_file HAVING count(*) <> 1000
    ) OR (SELECT sum(quantity) <> 54623 OR sum(total_price) <> 2529852.12 FROM mart.fact_sale) THEN
        RAISE EXCEPTION 'Unexpected file sizes, units sold or revenue for the supplied CSVs';
    END IF;

    -- Reconstruct each CSV record by joining the fact to all its dimensions.
    SELECT count(*) INTO unmatched_rows
    FROM (
        TABLE staging.mock_data
        EXCEPT ALL
        SELECT
            sale.source_file, sale.source_id,
            customer.first_name, customer.last_name, customer.age, customer.email,
            customer_country.name, customer.postal_code, customer_pet.pet_type,
            customer.pet_name, customer_pet.breed,
            seller.first_name, seller.last_name, seller.email,
            seller_country.name, seller.postal_code,
            product.name, category.name, product.price, product.stock_quantity,
            sale.sale_date, sale.customer_id, sale.seller_id, sale.product_id,
            sale.quantity, sale.total_price,
            store.name, store.location, store_city.name, store_city.state_code,
            store_country.name, store.phone, store.email,
            product_pet.name, product.weight, product.color, product.size, brand.name,
            product.material, product.description, product.rating, product.review_count,
            product.release_date, product.expiry_date,
            supplier.name, supplier.contact_name, supplier.email, supplier.phone,
            supplier.address, supplier_city.name, supplier_country.name
        FROM mart.fact_sale AS sale
        JOIN mart.dim_customer AS customer USING (source_file, customer_id)
        JOIN mart.dim_country AS customer_country ON customer_country.country_id = customer.country_id
        JOIN mart.dim_pet_profile AS customer_pet ON customer_pet.pet_profile_id = customer.pet_profile_id
        JOIN mart.dim_seller AS seller USING (source_file, seller_id)
        JOIN mart.dim_country AS seller_country ON seller_country.country_id = seller.country_id
        JOIN mart.dim_product AS product USING (source_file, product_id)
        JOIN mart.dim_product_category AS category ON category.category_id = product.category_id
        JOIN mart.dim_pet_category AS product_pet ON product_pet.pet_category_id = product.pet_category_id
        JOIN mart.dim_brand AS brand ON brand.brand_id = product.brand_id
        JOIN mart.dim_supplier AS supplier ON supplier.supplier_id = product.supplier_id
        JOIN mart.dim_city AS supplier_city ON supplier_city.city_id = supplier.city_id
        JOIN mart.dim_country AS supplier_country ON supplier_country.country_id = supplier_city.country_id
        JOIN mart.dim_store AS store ON store.store_id = sale.store_id
        JOIN mart.dim_city AS store_city ON store_city.city_id = store.city_id
        JOIN mart.dim_country AS store_country ON store_country.country_id = store_city.country_id
    ) AS missing_from_mart;

    IF unmatched_rows <> 0 THEN
        RAISE EXCEPTION '% source rows could not be reconstructed from the mart', unmatched_rows;
    END IF;
END;
$$;

SELECT count(*) AS sale_count, sum(quantity) AS units_sold, sum(total_price) AS sale_total
FROM mart.fact_sale;
