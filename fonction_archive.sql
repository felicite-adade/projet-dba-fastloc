SET search_path TO fastloc, public;

--Créer la Fonction d'Archivage
--Cette fonction va contenir toute la logique pour copier les vieilles réservations et ensuite les supprimer de la --table active. C'est le cœur de l'opération.

CREATE OR REPLACE FUNCTION archiver_vieilles_reservations()
RETURNS VOID AS $$
DECLARE
    -- On définit une date limite. On archive tout ce qui est terminé ou annulé
    -- depuis plus de 14 jours, pour laisser le temps à la comptabilité de finaliser les dossiers.
    date_limite TIMESTAMP WITH TIME ZONE := NOW() - INTERVAL '14 days';
    lignes_archivees INT;
    lignes_supprimees INT;
BEGIN
    -- Pour la sécurité dans un environnement à forte activité, on verrouille les tables
    -- pour la durée de la transaction afin d'éviter les conditions de concurrence.
    LOCK TABLE reservations IN EXCLUSIVE MODE;
    LOCK TABLE archives_reservations IN EXCLUSIVE MODE;

    RAISE NOTICE 'Début du processus d''archivage. Date limite pour archivage : %', date_limite;

    -- Étape 1 : On copie les réservations éligibles (terminées ou annulées) vers la table d'archives.
    -- ON CONFLICT (reservation_id) DO NOTHING est une sécurité pour éviter une erreur
    -- si une réservation que l'on essaie d'archiver existe déjà dans l'archive (cas très rare).
    WITH moved_rows AS (
        INSERT INTO archives_reservations (
            reservation_id, date_reservation, date_debut, date_fin,
            montant_total, remise, kilometrage_depart, kilometrage_retour,
            statut, client_id, vehicule_id, employe_id, agence_depart_id,
            agence_retour_id, etat_retour_id, id_promotion,
            -- Colonnes de caution ajoutées
            montant_caution, statut_caution
            -- La colonne 'date_archivage' sera remplie par son DEFAULT CURRENT_TIMESTAMP
        )
        SELECT
            reservation_id, date_reservation, date_debut, date_fin,
            montant_total, remise, kilometrage_depart, kilometrage_retour,
            statut, client_id, vehicule_id, employe_id, agence_depart_id,
            agence_retour_id, etat_retour_id, id_promotion,
            -- Colonnes de caution ajoutées
            montant_caution, statut_caution
        FROM reservations
        WHERE
            (statut = 'terminée' OR statut = 'annulée')
            AND date_fin < date_limite
        ON CONFLICT (reservation_id) DO NOTHING
        RETURNING reservation_id -- On récupère les IDs des lignes qu'on a réussi à insérer
    )
    -- On compte combien de lignes ont été insérées
    SELECT count(*) INTO lignes_archivees FROM moved_rows;
    RAISE NOTICE '% lignes ont été copiées avec succès vers la table d''archives.', lignes_archivees;

    -- Étape 2 : On supprime UNIQUEMENT les lignes qui ont été archivées avec succès.
    -- C'est beaucoup plus sûr que de répéter la même condition WHERE.
    IF lignes_archivees > 0 THEN
        DELETE FROM reservations
        WHERE reservation_id IN (SELECT reservation_id FROM moved_rows);

        -- On compte combien de lignes ont été supprimées pour vérification
        GET DIAGNOSTICS lignes_supprimees = ROW_COUNT;
        RAISE NOTICE '% lignes correspondantes ont été supprimées de la table active.', lignes_supprimees;
    ELSE
        RAISE NOTICE 'Aucune nouvelle réservation à archiver.';
    END IF;

    RAISE NOTICE 'Processus d''archivage terminé.';

-- La transaction est implicitement validée ici si aucune erreur n'est survenue.
-- En cas d'erreur (ex: problème de disque), tout est annulé (ROLLBACK).
END;
$$ LANGUAGE plpgsql;
