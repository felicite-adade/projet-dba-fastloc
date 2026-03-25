-- ===================================================================
-- PARTIE 1 : AUDIT GÉNÉRIQUE DES OPÉRATIONS
-- ===================================================================

SET search_path TO fastloc, public;

CREATE OR REPLACE FUNCTION generic_audit_trigger_func()
RETURNS TRIGGER AS $$
DECLARE
    old_row_json jsonb;
    new_row_json jsonb;
    details_json jsonb := '{}'::jsonb;
    key TEXT;
    value JSONB;
    primary_key_column_name TEXT;
    primary_key_value INT;
BEGIN
    IF (TG_OP = 'UPDATE') THEN
        old_row_json := to_jsonb(OLD);
        new_row_json := to_jsonb(NEW);
        FOR key, value IN SELECT * FROM jsonb_each(old_row_json) LOOP
            IF new_row_json -> key IS DISTINCT FROM value THEN
                details_json := details_json || jsonb_build_object(key, jsonb_build_array(value, new_row_json -> key));
            END IF;
        END LOOP;
    ELSIF (TG_OP = 'DELETE') THEN
        details_json := jsonb_build_object('row_deleted', to_jsonb(OLD));
    END IF;

    -- =========================================================
    -- CORRECTION ICI : Remplacer la vérification du tableau
    -- =========================================================
    -- Ancienne ligne (buggée) : IF jsonb_object_keys(details_json)::text[] = '{}'::text[] THEN
    -- Nouvelle ligne (robuste) : On vérifie simplement si le JSON est toujours vide.
    IF details_json = '{}'::jsonb THEN
        RETURN COALESCE(NEW, OLD); -- S'il n'y a rien à logger, on sort.
    END IF;
    -- =========================================================

    -- Récupération dynamique de la valeur de la clé primaire
    primary_key_column_name := TG_ARGV[0];
    
    IF (TG_OP = 'DELETE') THEN
        EXECUTE format('SELECT ($1).%I', primary_key_column_name) INTO primary_key_value USING OLD;
    ELSE
        EXECUTE format('SELECT ($1).%I', primary_key_column_name) INTO primary_key_value USING NEW;
    END IF;

    -- Insertion de la ligne de log dans la table d'audit
    INSERT INTO audit_logs (
        utilisateur_db, type_op, nom_schema, nom_table, 
        id_enregistrement_affecte, details_modification
    )
    VALUES (
        current_user, TG_OP, TG_TABLE_SCHEMA, TG_TABLE_NAME,
        primary_key_value, details_json::text
    );

    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

-- ÉTAPE C : Association du trigger aux tables avec le bon argument

-- CORRECTION 2 : On passe le nom de la clé primaire en argument

-- Attacher le trigger générique aux réservations
CREATE TRIGGER audit_generic_reservations_trigger
AFTER UPDATE OR DELETE ON reservations
FOR EACH ROW
EXECUTE FUNCTION generic_audit_trigger_func('reservation_id');

-- Attacher LE MÊME trigger générique aux véhicules
CREATE TRIGGER audit_generic_vehicules_trigger
AFTER UPDATE ON vehicules
FOR EACH ROW
EXECUTE FUNCTION generic_audit_trigger_func('vehicule_id');

