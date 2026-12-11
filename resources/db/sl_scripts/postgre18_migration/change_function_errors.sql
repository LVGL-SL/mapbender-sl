BEGIN;

CREATE OR REPLACE FUNCTION mapbender.f_get_responsible_organization_for_ressource(
    i_ressource_id integer,
    s_ressource_type character varying
)
RETURNS integer
LANGUAGE plpgsql
STRICT
SET search_path TO 'pg_catalog', 'public', 'mapbender', 'django', 'pg_temp'
AS $function$
DECLARE
  -- s_ressource_type is 'metadata', 'wms' or 'wfs'
  -- select f_get_responsible_organization_for_ressource(1,'metadata');
  i_resp_orga_id INTEGER;

BEGIN

IF s_ressource_type='metadata' THEN
     i_resp_orga_id := fkey_mb_group_id FROM mb_metadata WHERE metadata_id = i_ressource_id;
     IF i_resp_orga_id IS NULL OR i_resp_orga_id = 0 THEN
        --get primary group for fkey_user_id
        i_resp_orga_id := fkey_mb_group_id FROM mb_user_mb_group WHERE mb_user_mb_group_type = 2 AND fkey_mb_user_id = (SELECT fkey_mb_user_id FROM mb_metadata WHERE metadata_id = i_ressource_id) LIMIT 1;
        --get primary group for fkey_user_id
     END IF;
ELSIF s_ressource_type='wms' THEN
     i_resp_orga_id := fkey_mb_group_id FROM wms WHERE wms_id = i_ressource_id;
     IF i_resp_orga_id IS NULL OR i_resp_orga_id = 0 THEN
        --get primary group for fkey_user_id
        i_resp_orga_id := fkey_mb_group_id FROM mb_user_mb_group WHERE mb_user_mb_group_type = 2 AND fkey_mb_user_id = (SELECT wms_owner FROM wms WHERE wms_id = i_ressource_id) LIMIT 1;
        --get primary group for fkey_user_id
     END IF;
ELSIF s_ressource_type='wfs' THEN
     i_resp_orga_id := fkey_mb_group_id FROM wfs WHERE wfs_id = i_ressource_id;
     IF i_resp_orga_id IS NULL OR i_resp_orga_id = 0 THEN
        --get primary group for fkey_user_id
        i_resp_orga_id := fkey_mb_group_id FROM mb_user_mb_group WHERE mb_user_mb_group_type = 2 AND fkey_mb_user_id = (SELECT wfs_owner FROM wfs WHERE wfs_id = i_ressource_id) LIMIT 1;
        --get primary group for fkey_user_id
     END IF;
END IF;

RETURN i_resp_orga_id;

END;
$function$;

COMMIT;