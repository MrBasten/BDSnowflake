\set ON_ERROR_STOP on

BEGIN;
SELECT pg_advisory_xact_lock(41001);

SELECT to_regclass('mart.fact_sale') IS NULL AS needs_import \gset
\if :needs_import
\ir scripts/01_import.sql
\ir scripts/02_ddl.sql
\ir scripts/03_dml.sql
\else
-- Older Windows checkouts inserted CRLF inside quoted CSV descriptions.
UPDATE staging.mock_data SET product_description = replace(product_description, E'\r\n', E'\n')
WHERE strpos(product_description, E'\r\n') > 0;
UPDATE mart.dim_product SET description = replace(description, E'\r\n', E'\n')
WHERE strpos(description, E'\r\n') > 0;
\endif
\ir scripts/04_verify.sql

COMMIT;
\echo Snowflake ready
