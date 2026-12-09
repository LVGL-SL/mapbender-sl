-- Change the search_path for all functions in schema mapbender due to issues 
-- with the new PostgreSQL version 18 when executing functions in materialized views. 
BEGIN;

DO $$
DECLARE
    r record;
    counter integer := 0;
BEGIN
    FOR r IN
        SELECT
            n.nspname AS schema_name,
            p.proname AS function_name,
            pg_get_function_identity_arguments(p.oid) AS args
        FROM pg_proc p
        JOIN pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname = 'mapbender'
          AND p.prokind = 'f'
        ORDER BY p.proname
    LOOP
        EXECUTE format(
            'ALTER FUNCTION %I.%I(%s)
             SET search_path TO pg_catalog, public, mapbender, django, pg_temp;',
            r.schema_name,
            r.function_name,
            r.args
        );

        counter := counter + 1;

        RAISE NOTICE 'Angepasst: %.%(%)',
            r.schema_name,
            r.function_name,
            r.args;
    END LOOP;

    RAISE NOTICE 'Insgesamt % Funktionen angepasst.', counter;
END $$;

COMMIT;