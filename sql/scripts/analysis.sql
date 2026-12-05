-- Rows and local identifiers by file.
SELECT source_file, count(*) AS row_count, count(DISTINCT id) AS distinct_ids,
       min(id) AS first_id, max(id) AS last_id
FROM staging.mock_data
GROUP BY source_file
ORDER BY source_file;

-- Repeated labels, distinct contacts and independently generated sale amounts.
SELECT count(*) AS row_count,
       count(DISTINCT id) AS distinct_ids_without_file,
       count(DISTINCT product_name) AS product_names,
       count(DISTINCT store_name) AS store_names,
       count(DISTINCT store_email) AS store_emails,
       count(DISTINCT supplier_name) AS supplier_names,
       count(DISTINCT supplier_email) AS supplier_emails,
       count(*) FILTER (WHERE sale_total_price <> product_price * sale_quantity) AS price_mismatches
FROM staging.mock_data;

-- Compare quantity and amount in the source and in the fact table.
SELECT 'staging.mock_data' AS relation, count(*) AS sale_count,
       sum(sale_quantity) AS units_sold, sum(sale_total_price) AS sale_total
FROM staging.mock_data
UNION ALL
SELECT 'mart.fact_sale', count(*), sum(quantity), sum(total_price)
FROM mart.fact_sale;

-- Monthly sales by product category through the date, product and category dimensions.
SELECT calendar.calendar_year, calendar.calendar_month, category.name AS category,
       count(*) AS sale_count, sum(sale.quantity) AS units_sold, sum(sale.total_price) AS sale_total
FROM mart.fact_sale AS sale
JOIN mart.dim_date AS calendar ON calendar.calendar_date = sale.sale_date
JOIN mart.dim_product AS product USING (source_file, product_id)
JOIN mart.dim_product_category AS category ON category.category_id = product.category_id
GROUP BY calendar.calendar_year, calendar.calendar_month, category.name
ORDER BY calendar.calendar_year, calendar.calendar_month, category.name;
