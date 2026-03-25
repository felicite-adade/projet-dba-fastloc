-- ===================================================================
-- CRÉATION DE LA VUE GLOBALE D'ACTIVITÉ
-- ===================================================================
-- On s'assure de travailler dans le bon schéma
SET search_path TO fastloc, public;

CREATE OR REPLACE VIEW vue_globale_reservations AS
SELECT
    -- Informations principales de la réservation
    r.reservation_id,
    r.statut AS statut_reservation,
    r.date_debut,
    r.date_fin,

    -- Informations sur le client
    c.nom || ' ' || c.prenom AS client,
    c.telephone AS telephone_client,

    -- Informations sur le véhicule
    v.immatriculation,
    tv.nom AS type_vehicule,

    -- Informations sur les agences
    dep.nom AS agence_depart,
    ret.nom AS agence_retour,

    -- Informations sur l'employé responsable
    e.nom || ' ' || e.prenom AS employe_createur,

    -- Informations financières calculées
    r.montant_total AS montant_facture_initial,
    COALESCE(fs.total_frais, 0) AS frais_supplementaires,
    (r.montant_total + COALESCE(fs.total_frais, 0)) AS montant_total_a_payer,
    COALESCE(p.total_paye, 0) AS montant_deja_paye,
    -- Calcul du solde restant
    (r.montant_total + COALESCE(fs.total_frais, 0) - COALESCE(p.total_paye, 0)) AS solde_restant_a_payer,

    -- Informations sur la caution
    r.montant_caution,
    r.statut_caution,

    -- Informations promotionnelles
    promo.code_promo

FROM
    reservations r

-- Jointure pour obtenir les informations du client
JOIN clients c ON r.client_id = c.client_id

-- Jointures pour obtenir les informations du véhicule
JOIN vehicules v ON r.vehicule_id = v.vehicule_id
JOIN types_vehicule tv ON v.type_id = tv.type_id

-- Jointures pour les agences (avec des alias différents car on joint deux fois)
JOIN agences dep ON r.agence_depart_id = dep.agence_id
JOIN agences ret ON r.agence_retour_id = ret.agence_id

-- Jointure pour l'employé
JOIN employes e ON r.employe_id = e.employe_id

-- Jointure (LEFT JOIN) pour les promotions (car une réservation peut ne pas en avoir)
LEFT JOIN promotions promo ON r.id_promotion = promo.id_promotion

-- Sous-requête pour calculer le total payé pour chaque réservation
LEFT JOIN (
    SELECT reservation_id, SUM(montant) as total_paye
    FROM paiements
    GROUP BY reservation_id
) p ON r.reservation_id = p.reservation_id

-- Sous-requête pour calculer le total des frais supplémentaires
LEFT JOIN (
    SELECT reservation_id, SUM(montant_frais) as total_frais
    FROM frais_supplementaires
    GROUP BY reservation_id
) fs ON r.reservation_id = fs.reservation_id;





