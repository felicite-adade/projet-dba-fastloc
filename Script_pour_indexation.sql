-- ===================================================================
-- PHASE FINALE : CRÉATION DES INDEX POUR L'OPTIMISATION
-- ===================================================================

SET search_path TO fastloc, public;

-- Index sur les colonnes de recherche les plus fréquentes et critiques
-- --------------------------------------------------------------------

-- Pour trouver un véhicule disponible (VOTRE MEILLEUR INDEX !)
CREATE INDEX idx_vehicules_recherche_dispo ON vehicules(agence_id, type_id, statut);

-- Pour rechercher des réservations par dates (INDISPENSABLE)
CREATE INDEX idx_reservations_dates ON reservations(date_debut, date_fin);

-- Pour trouver rapidement un client par son nom
CREATE INDEX idx_clients_nom ON clients(nom);


-- Index sur les clés étrangères les plus importantes
-- ----------------------------------------------------

-- Table: CLIENTS
CREATE INDEX idx_clients_auth_id ON clients(auth_id);

-- Table: EMPLOYES
CREATE INDEX idx_employes_auth_id ON employes(auth_id);

-- Table: VEHICULES
-- Note : idx_vehicules_agence_id est déjà couvert en partie par l'index composite,
-- mais il reste utile pour les requêtes qui ne filtrent QUE par agence.
CREATE INDEX idx_vehicules_agence_id ON vehicules(agence_id);
CREATE INDEX idx_vehicules_type_id ON vehicules(type_id);

-- Table: RESERVATIONS (Le cœur du système)
CREATE INDEX idx_reservations_client_id ON reservations(client_id);
CREATE INDEX idx_reservations_vehicule_id ON reservations(vehicule_id);
CREATE INDEX idx_reservations_employe_id ON reservations(employe_id);

-- Table: PAIEMENTS
CREATE INDEX idx_paiements_reservation_id ON paiements(reservation_id);

-- Table: MAINTENANCES
CREATE INDEX idx_maintenances_vehicule_id ON maintenances(vehicule_id);

-- AJOUT : Table: FRAIS_SUPPLEMENTAIRES
-- Pour retrouver rapidement les frais liés à une réservation.
CREATE INDEX idx_frais_supplementaires_reservation_id ON frais_supplementaires(reservation_id);


-- Index sur les clés étrangères des tables de jonction
-- -------------------------------------------------------

-- Table: AFFECTATIONS (Votre sélection était parfaite ici)
CREATE INDEX idx_affectations_employe_id ON affectations(employe_id);
CREATE INDEX idx_affectations_agence_id ON affectations(agence_id);
CREATE INDEX idx_affectations_role_id ON affectations(role_id);

-- AJOUT : Table: RESERVATION_PRESTATIONS
-- Pour retrouver toutes les réservations qui contiennent une prestation spécifique.
CREATE INDEX idx_reservation_prestations_prestation_id ON reservation_prestations(id_prestation);

-- AJOUT : Table: MAINTENANCE_EMPLOYES
-- Pour retrouver toutes les maintenances effectuées par un employé.
CREATE INDEX idx_maintenance_employes_employe_id ON maintenance_employes(employe_id);