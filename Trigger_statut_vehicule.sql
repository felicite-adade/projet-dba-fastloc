
SET search_path TO fastloc, public;

--Mettre à jour automatiquement le statut du véhicule
--Objectif : Quand une réservation passe au statut "en cours", le véhicule associé doit automatiquement passer au --statut "loué". Quand elle passe à "terminée", il redevient "disponible" (ou "en nettoyage" si on veut être plus fin).

CREATE OR REPLACE FUNCTION update_vehicule_status_on_reservation()
RETURNS TRIGGER AS $$
BEGIN
    -- On s'assure que le statut de la réservation a bien changé
    IF (TG_OP = 'UPDATE' AND OLD.statut IS DISTINCT FROM NEW.statut) OR (TG_OP = 'INSERT') THEN

        -- Cas 1: La réservation commence
        IF NEW.statut = 'en cours' THEN
            UPDATE vehicules SET statut = 'loué' WHERE vehicule_id = NEW.vehicule_id;
        
        -- Cas 2: La réservation est terminée (on le remet en 'disponible')
        -- Dans un cas réel, on le mettrait peut-être en 'en_nettoyage'
        ELSIF NEW.statut = 'terminée' THEN
            UPDATE vehicules SET statut = 'disponible' WHERE vehicule_id = NEW.vehicule_id;
        
        -- Cas 3: La réservation est annulée alors qu'elle était confirmée
        -- et que la voiture était peut-être bloquée.
        ELSIF NEW.statut = 'annulée' AND OLD.statut = 'confirmée' THEN
             UPDATE vehicules SET statut = 'disponible' WHERE vehicule_id = NEW.vehicule_id;
        END IF;

    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Attacher le trigger à la table reservations
CREATE TRIGGER set_vehicule_status_trigger
AFTER INSERT OR UPDATE ON reservations
FOR EACH ROW
EXECUTE FUNCTION update_vehicule_status_on_reservation();
