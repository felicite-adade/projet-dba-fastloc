-- ===================================================================
-- Creation des TABLES
-- ===================================================================

SET search_path TO fastloc, public;

-- creation des enums 
CREATE TYPE piece_type AS ENUM ('passeport', 'permis de conduire', 'CNI');
CREATE TYPE employee_status AS ENUM ('congé', 'actif', 'permission');
CREATE TYPE vehicle_status AS ENUM ('disponible', 'loué', 'en_maintenance', 'hors_service');
CREATE TYPE reservation_status AS ENUM ('en attente', 'confirmée', 'en cours', 'terminée', 'annulée');
CREATE TYPE statut_caution_type AS ENUM ('En attente', 'Versee', 'Restituee', 'Utilisee_partiellement', 'Utilisee_totalement');

CREATE TABLE roles (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE
);

-- NOUVELLE TABLE DE RÉFÉRENCE POUR LES PAIEMENTS (remplace l'ENUM)
CREATE TABLE methodes_paiement (
    methode_id SERIAL PRIMARY KEY,
    nom_methode VARCHAR(50) NOT NULL UNIQUE
);


-- TABLE D'AUTHENTIFICATION (On la garde comme demandé)
CREATE TABLE authentifications (
    auth_id SERIAL PRIMARY KEY,
    email TEXT NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    last_login TIMESTAMP,
    user_type VARCHAR(10) NOT NULL CHECK (user_type IN ('client', 'employe'))
);

-- TABLES PRINCIPALES
CREATE TABLE agences (
    agence_id SERIAL PRIMARY KEY,
    nom VARCHAR(150) NOT NULL,
    adresse VARCHAR(100) NOT NULL,
    ville VARCHAR(50) NOT NULL,
    telephone VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE types_vehicule (
    type_id SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL UNIQUE,
    prix_jour DECIMAL(10,2) NOT NULL CHECK (prix_jour > 0)
);

-- TABLE DES ÉTATS DE VÉHICULE (pour les rapports de retour)
CREATE TABLE etats_vehicule (
    etat_id SERIAL PRIMARY KEY,
    description VARCHAR(100) NOT NULL UNIQUE
);


-- La liaison avec l'authentification est UNIQUE et NON NULLE.
-- Un client DOIT avoir un compte pour exister dans le système.
CREATE TABLE clients (
    client_id SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    date_naissance DATE,
    adresse TEXT NOT NULL,
    telephone VARCHAR(20) NOT NULL,
    type_piece piece_type NOT NULL,
    numero_piece VARCHAR(100) NOT NULL UNIQUE,
    date_emission_piece DATE, -- On la met nullable (peut être vide)
    date_expiration_piece DATE, -- On la met nullable aussi
    date_creation_compte TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- La liaison est maintenant stricte : un client = un compte.
    auth_id INT NOT NULL UNIQUE REFERENCES authentifications(auth_id) ON DELETE CASCADE
    -- ON DELETE CASCADE: Si on supprime le compte, le client est supprimé aussi.
);

-- NOUVELLE TABLE: TYPE_PRESTATION
CREATE TABLE TYPE_PRESTATION (
    id_prestation SERIAL PRIMARY KEY, 
    Nom_prestation VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    necessite_vehicule BOOLEAN NOT NULL,
    prix_unitaire_jour DECIMAL(10,2) NOT NULL CHECK (prix_unitaire_jour > 0)
);

-- NOUVELLE TABLE: PROMOTIONS
CREATE TABLE PROMOTIONS (
    id_promotion SERIAL PRIMARY KEY, -- Use SERIAL for auto-incrementing integer PK
    code_promo VARCHAR(20) NOT NULL UNIQUE,
    description TEXT,
    pourcentage_reduction NUMERIC(5,2) NOT NULL CHECK (pourcentage_reduction >= 0 AND pourcentage_reduction <= 100),
    date_debut DATE NOT NULL,
    date_fin DATE NOT NULL,
    actif BOOLEAN NOT NULL DEFAULT TRUE,
    CHECK (date_debut <= date_fin)
);

CREATE TABLE employes (
    employe_id SERIAL PRIMARY KEY,
    nom VARCHAR(50) NOT NULL,
    prenom VARCHAR(50) NOT NULL,
    date_naissance DATE NOT NULL,
    adresse TEXT NOT NULL,
    telephone VARCHAR(20) NOT NULL,
    -- role_id INT NOT NULL REFERENCES roles(role_id), 
    type_piece piece_type NOT NULL,
    numero_piece VARCHAR(50) NOT NULL UNIQUE,
    date_obtention_piece DATE NOT NULL,
    date_expiration_piece DATE NOT NULL,
    date_embauche DATE NOT NULL,
    status employee_status NOT NULL,
    auth_id INT NOT NULL UNIQUE REFERENCES authentifications(auth_id) ON DELETE CASCADE
);

CREATE TABLE paie_employes (
    paie_id SERIAL PRIMARY KEY,
    employe_id INT NOT NULL UNIQUE REFERENCES employes(employe_id) ON DELETE CASCADE,
    salaire_base_mensuel NUMERIC(10, 2) NOT NULL CHECK (salaire_base_mensuel >= 0),
    date_derniere_augmentation DATE
);

CREATE TABLE vehicules (
    vehicule_id SERIAL PRIMARY KEY,
    immatriculation VARCHAR(50) NOT NULL UNIQUE,
    kilometrage INT NOT NULL DEFAULT 0 CHECK (kilometrage >= 0),
    mise_en_circulation DATE NOT NULL,
    -- On utilise directement l'ENUM ici
    statut vehicle_status NOT NULL DEFAULT 'disponible',
    agence_id INT NOT NULL REFERENCES agences(agence_id),
    etat_id INT NOT NULL REFERENCES etats_vehicule(etat_id),
    type_id INT NOT NULL REFERENCES types_vehicule(type_id)
);

-- TABLE DE JONCTION 'AFFECTATIONS' 
-- Gère l'historique des postes d'un employé.
CREATE TABLE affectations (
    affectation_id SERIAL PRIMARY KEY, -- C'est mieux d'avoir un ID propre pour une table historique
    employe_id INT NOT NULL REFERENCES employes(employe_id),
    agence_id INT NOT NULL REFERENCES agences(agence_id),
    role_id INT NOT NULL REFERENCES roles(role_id), -- Le rôle peut dépendre de l'affectation (ex: manager dans une agence, puis simple agent dans une autre)
    date_debut DATE NOT NULL,
    date_fin DATE, -- NULL signifie que c'est l'affectation actuelle
    CHECK (date_fin IS NULL OR date_fin >= date_debut)
);
-- La liaison avec les employés se fait via la table de jonction.
-- La table elle-même décrit juste le travail à faire.

CREATE TABLE maintenances (
    maintenance_id SERIAL PRIMARY KEY,
    date_maintenance DATE NOT NULL,
    type_maintenance VARCHAR(100) NOT NULL, -- Plus explicite que 'type'
    cout DECIMAL(10,2) NOT NULL CHECK (cout >= 0),
    description TEXT,
    vehicule_id INT NOT NULL REFERENCES vehicules(vehicule_id)
);


-- TABLE DE JONCTION 'MAINTENANCE_EMPLOYEES' (Maintenant utile)
-- Permet d'assigner un ou plusieurs employés à une tâche de maintenance.
CREATE TABLE maintenance_employes (
    maintenance_id INT NOT NULL REFERENCES maintenances(maintenance_id),
    employe_id INT NOT NULL REFERENCES employes(employe_id),
    -- Clé primaire composite pour assurer l'unicité
    PRIMARY KEY (maintenance_id, employe_id)
);


CREATE TABLE reservations (
    reservation_id SERIAL PRIMARY KEY,
    date_reservation TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_debut TIMESTAMP NOT NULL,
    date_fin TIMESTAMP NOT NULL,
    -- Le montant total peut être NULL au début, et calculé par l'application ensuite.
    montant_total DECIMAL(10,2) CHECK (montant_total >= 0),
    remise DECIMAL(10,2) DEFAULT 0, -- J'ajoute la remise pour la cohérence
    montant_caution NUMERIC(10, 2),
    statut_caution statut_caution_type NOT NULL DEFAULT 'En attente',
    kilometrage_depart INT NOT NULL CHECK (kilometrage_depart >= 0),
    kilometrage_retour INT CHECK (kilometrage_retour IS NULL OR kilometrage_retour >= kilometrage_depart),
    statut reservation_status NOT NULL DEFAULT 'en attente',
    -- 'rapport' est supprimé car trop vague. 'etat_retour_id' est suffisant.

    -- Les clés étrangères
    client_id INT NOT NULL REFERENCES clients(client_id),
    vehicule_id INT NOT NULL REFERENCES vehicules(vehicule_id),
    employe_id INT NOT NULL REFERENCES employes(employe_id), -- L'employé qui a créé la réservation

    -- Agence de départ et de retour (correction demandée)
    agence_depart_id INT NOT NULL REFERENCES agences(agence_id),
    agence_retour_id INT NOT NULL REFERENCES agences(agence_id),

    etat_retour_id INT REFERENCES etats_vehicule(etat_id), -- État physique constaté au retour
    id_promotion INT REFERENCES PROMOTIONS(id_promotion), -- Peut être NULL

    CHECK (date_debut < date_fin)
);

-- NOUVELLE TABLE DE JONCTION 'RESERVATION_PRESTATIONS' (LA CORRECTION CLÉ)
CREATE TABLE reservation_prestations (
    reservation_id INT NOT NULL REFERENCES reservations(reservation_id) ON DELETE CASCADE,
    id_prestation INT NOT NULL REFERENCES TYPE_PRESTATION(id_prestation),
    -- On peut ajouter le prix au moment de la vente pour l'historique
    prix_prestation_facture NUMERIC(10,2) NOT NULL,
    PRIMARY KEY (reservation_id, id_prestation)
);


CREATE TABLE paiements (
    paiement_id SERIAL PRIMARY KEY,
    date_paiement TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    montant DECIMAL(10,2) NOT NULL,
    employe_id INT REFERENCES employes(employe_id),
    reservation_id INT NOT NULL REFERENCES reservations(reservation_id),
    methode_id INT NOT NULL REFERENCES methodes_paiement(methode_id)
);

-- TABLE VEHICULES (Utilise l'ENUM et non la table 'statuts_vehicule' qui doit être supprimée)

CREATE TABLE frais_supplementaires (
    frais_id SERIAL PRIMARY KEY,
    reservation_id INT NOT NULL REFERENCES reservations(reservation_id),
    employe_id_creation INT NOT NULL REFERENCES employes(employe_id), -- L'employé qui a constaté et créé le frais
    type_frais VARCHAR(100) NOT NULL, -- Ex: 'Pénalité de retard', 'Dommage carrosserie', 'Frais de nettoyage'
    montant_frais NUMERIC(10, 2) NOT NULL CHECK (montant_frais > 0),
    date_creation TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    description TEXT,
    paye BOOLEAN NOT NULL DEFAULT FALSE -- Pour savoir si ce frais a été réglé
);

CREATE TABLE remboursements (
    remboursement_id SERIAL PRIMARY KEY,
    
    -- Un remboursement peut être lié soit à une réservation, soit à un frais, mais pas forcément aux deux.
    reservation_id INT REFERENCES reservations(reservation_id),
    frais_id INT REFERENCES frais_supplementaires(frais_id),
    employe_id_traitement INT NOT NULL REFERENCES employes(employe_id),
    
    montant_rembourse NUMERIC(10, 2) NOT NULL CHECK (montant_rembourse > 0),
    methode_remboursement_id INT NOT NULL REFERENCES methodes_paiement(methode_id),
    date_remboursement TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    motif TEXT NOT NULL, -- Très important pour la traçabilité (ex: 'Annulation client', 'Trop-perçu caution')
    
    -- Contrainte pour s'assurer qu'un remboursement est lié à au moins une chose
    CONSTRAINT chk_remboursement_source CHECK (reservation_id IS NOT NULL OR frais_id IS NOT NULL)
);



CREATE TABLE archives_reservations (
    -- On reprend les colonnes de 'reservations' mais sans les contraintes FK
    reservation_id INT NOT NULL, -- C'est la clé primaire, mais pas SERIAL car on copie l'ID existant
    date_reservation TIMESTAMP NOT NULL,
    date_debut TIMESTAMP NOT NULL,
    date_fin TIMESTAMP NOT NULL,
    montant_total DECIMAL(10,2),
    remise DECIMAL(10,2),
    montant_caution NUMERIC(10, 2),
    statut_caution statut_caution_type,
    kilometrage_depart INT NOT NULL,
    kilometrage_retour INT,
    statut reservation_status NOT NULL, -- On peut garder le type ENUM

    -- Les valeurs des anciens IDs sont conservées comme de simples nombres
    client_id INT NOT NULL,
    vehicule_id INT NOT NULL,
    employe_id INT NOT NULL,
    agence_depart_id INT NOT NULL,
    agence_retour_id INT NOT NULL,
    etat_retour_id INT,
    id_promotion INT,

    -- On ajoute la date d'archivage
    date_archivage TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- On définit la clé primaire de la table d'archive
    PRIMARY KEY (reservation_id)
);
