-- ===================================================================
-- SCRIPT DE CRÉATION DES RÔLES POUR FASTLOC
-- ===================================================================
-- On s'assure de travailler dans le bon schéma pour les GRANTs
SET search_path TO fastloc, public;

-- ===================================================================
-- SECTION 1 : RÔLES STRUCTURAUX (Briques de permissions, sans login)
-- ===================================================================

-- Rôle pour les opérations de base sur les réservations et clients
CREATE ROLE role_gestion_reservations NOINHERIT NOLOGIN;
GRANT USAGE ON SCHEMA fastloc TO role_gestion_reservations;
GRANT SELECT, INSERT, UPDATE ON fastloc.clients, fastloc.reservations, fastloc.paiements TO role_gestion_reservations;
GRANT SELECT ON fastloc.vehicules, fastloc.agences, fastloc.types_vehicule, fastloc.etats_vehicule, fastloc.promotions, fastloc.type_prestation, fastloc.reservation_prestations, fastloc.frais_supplementaires TO role_gestion_reservations;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA fastloc TO role_gestion_reservations;

-- Rôle pour la gestion de la flotte
CREATE ROLE role_gestion_flotte NOINHERIT NOLOGIN;
GRANT USAGE ON SCHEMA fastloc TO role_gestion_flotte;
GRANT SELECT, UPDATE ON fastloc.vehicules TO role_gestion_flotte;
GRANT SELECT, INSERT, UPDATE ON fastloc.maintenances, fastloc.maintenance_employes, fastloc.frais_supplementaires TO role_gestion_flotte;

-- Rôle pour la comptabilité et les finances
CREATE ROLE role_comptabilite NOINHERIT NOLOGIN;
GRANT USAGE ON SCHEMA fastloc TO role_comptabilite;
GRANT SELECT ON ALL TABLES IN SCHEMA fastloc TO role_comptabilite;
GRANT UPDATE ON fastloc.paiements, fastloc.frais_supplementaires TO role_comptabilite;
GRANT SELECT, UPDATE ON fastloc.paie_employes TO role_comptabilite;
GRANT SELECT, INSERT, UPDATE ON fastloc.remboursements TO role_comptabilite;

-- Rôle pour la gestion des employés (création/modification)
CREATE ROLE role_gestion_employes NOINHERIT NOLOGIN;
GRANT USAGE ON SCHEMA fastloc TO role_gestion_employes;
GRANT SELECT, INSERT, UPDATE ON fastloc.employes, fastloc.affectations TO role_gestion_employes;

-- Rôle pour l'administration générale (incluant le droit de suppression)
CREATE ROLE role_administration_generale NOINHERIT NOLOGIN;
GRANT USAGE ON SCHEMA fastloc TO role_administration_generale;
GRANT SELECT, INSERT, UPDATE, DELETE ON fastloc.employes, fastloc.agences, fastloc.affectations TO role_administration_generale;
GRANT SELECT, INSERT, UPDATE, DELETE ON fastloc.promotions TO role_administration_generale;

CREATE ROLE role_gestion_remboursements_locaux NOINHERIT NOLOGIN;
GRANT USAGE ON SCHEMA fastloc TO role_gestion_remboursements_locaux;
GRANT SELECT, INSERT ON fastloc.remboursements TO role_gestion_remboursements_locaux;
-- Un directeur peut créer un remboursement, mais seul un comptable peut le modifier/valider plus tard.



-- ===================================================================
-- SECTION 2 : RÔLES MÉTIERS (Utilisateurs finaux, avec login)
-- ===================================================================
-- NOTE DE SÉCURITÉ : Les mots de passe sont pour le développement.
-- En production, ils doivent être remplacés par des chaînes complexes et uniques.

-- 1. L'ADMINISTRATEUR DE LA BASE DE DONNÉES
CREATE ROLE admin_fastloc LOGIN PASSWORD 'admin123';

-- 2. LE PRÉSIDENT / PROPRIÉTAIRE (PDG)
CREATE ROLE role_president LOGIN PASSWORD 'president123';
GRANT CONNECT ON DATABASE fastloc_db TO role_president;
GRANT role_gestion_reservations, role_gestion_flotte, role_comptabilite, role_administration_generale TO role_president;

-- 3. LE DIRECTEUR D'AGENCE / MANAGER
CREATE ROLE role_directeur_agence LOGIN PASSWORD 'manager123';
GRANT CONNECT ON DATABASE fastloc_db TO role_directeur_agence;
GRANT role_gestion_reservations, role_gestion_flotte TO role_directeur_agence;
GRANT SELECT ON fastloc.employes, fastloc.affectations TO role_directeur_agence;
GRANT SELECT, INSERT, UPDATE, DELETE ON fastloc.promotions TO role_directeur_agence;
GRANT role_gestion_remboursements_locaux TO role_directeur_agence;

-- 4. LE COMPTABLE
CREATE ROLE role_comptable LOGIN PASSWORD 'comptable123';
GRANT CONNECT ON DATABASE fastloc_db TO role_comptable;
GRANT role_comptabilite TO role_comptable;

-- 5. L'ASSISTANT(E) RH / SECRÉTAIRE
CREATE ROLE role_assistant_rh LOGIN PASSWORD 'rh123';
GRANT CONNECT ON DATABASE fastloc_db TO role_assistant_rh;
GRANT role_gestion_employes TO role_assistant_rh; -- Hérite des droits de création/modification des employés

-- 6. L'AGENT DE RÉSERVATION / CAISSIER (Opérationnel en agence)
CREATE ROLE role_agent_agence LOGIN PASSWORD 'agent123';
GRANT CONNECT ON DATABASE fastloc_db TO role_agent_agence;
GRANT role_gestion_reservations TO role_agent_agence;

-- 7. LE SUPPORT CLIENT
CREATE ROLE role_support_client LOGIN PASSWORD 'support';
GRANT CONNECT ON DATABASE fastloc_db TO role_support_client;
GRANT USAGE ON SCHEMA fastloc TO role_support_client;
GRANT SELECT ON fastloc.clients, fastloc.reservations TO role_support_client;
GRANT SELECT, UPDATE ON fastloc.authentifications TO role_support_client;

-- 8. LE CLIENT AUTHENTIFIÉ (VIA LE WEB)
CREATE ROLE app_client LOGIN PASSWORD 'app_client';
GRANT CONNECT ON DATABASE fastloc_db TO app_client;
GRANT USAGE ON SCHEMA fastloc TO app_client;
GRANT SELECT, UPDATE (nom, prenom, adresse, telephone, date_naissance) ON fastloc.clients TO app_client;
GRANT SELECT, INSERT ON fastloc.reservations, fastloc.paiements, fastloc.reservation_prestations TO app_client;
GRANT SELECT ON fastloc.vehicules, fastloc.agences, fastloc.types_vehicule, fastloc.etats_vehicule, fastloc.type_prestation, fastloc.promotions TO app_client;

-- 9. LE VISITEUR PUBLIC (NON CONNECTÉ)
CREATE ROLE app_public LOGIN PASSWORD 'app_public';
GRANT CONNECT ON DATABASE fastloc_db TO app_public;
GRANT USAGE ON SCHEMA fastloc TO app_public;
GRANT SELECT ON fastloc.vehicules, fastloc.agences, fastloc.types_vehicule, fastloc.promotions TO app_public;

-- 10. L'ANALYSTE BI (USAGE INTERNE)
CREATE ROLE role_analyste_bi LOGIN PASSWORD 'analyste';
GRANT CONNECT ON DATABASE fastloc_db TO role_analyste_bi;
GRANT USAGE ON SCHEMA fastloc TO role_analyste_bi;
GRANT SELECT ON ALL TABLES IN SCHEMA fastloc TO role_analyste_bi;
REVOKE SELECT ON fastloc.authentifications, fastloc.paie_employes FROM role_analyste_bi;

-- 11 NOUVEAU ROLE : Agent de Réservation
CREATE ROLE role_agent_reservation LOGIN PASSWORD 'DEV_reservation_password';
GRANT CONNECT ON DATABASE fastloc_db TO role_agent_reservation;
-- Il a seulement besoin de créer/voir les réservations et les clients
GRANT role_gestion_reservations TO role_agent_reservation;
REVOKE UPDATE ON paiements FROM role_agent_reservation; -- Il ne touche pas à l'argent

-- 12 NOUVEAU ROLE : Caissier
CREATE ROLE role_caissier LOGIN PASSWORD 'caissier';
GRANT CONNECT ON DATABASE fastloc_db TO role_caissier;
-- Il a besoin de tout voir sur la réservation, mais surtout de gérer l'argent
GRANT role_gestion_reservations TO role_caissier;
REVOKE INSERT, UPDATE ON clients FROM role_caissier; -- Il ne crée pas de clients

-- 13 NOUVEAU ROLE : Mécanicien
CREATE ROLE role_mecanicien LOGIN PASSWORD 'mecanicien';
GRANT CONNECT ON DATABASE fastloc_db TO role_mecanicien;
-- Il a besoin des droits de gestion de la flotte
GRANT role_gestion_flotte TO role_mecanicien;


-- ===================================================================
-- SECTION 3 : CONFIGURATION DES PRIVILÈGES SPÉCIAUX POUR L'ADMINISTRATEUR
-- ===================================================================
-- Ces commandes garantissent que le rôle administrateur (admin_fastloc)
-- a un contrôle total sur le schéma fastloc pour les tâches de
-- maintenance et de sauvegarde, y compris le contournement de la RLS.
-- Ces droits sont à donner avec précaution.

-- 1. Donner le droit d'utiliser le schéma et de s'y connecter.
GRANT USAGE, CREATE ON SCHEMA fastloc TO admin_fastloc;

-- 2. Donner tous les privilèges sur toutes les tables existantes et futures dans le schéma.
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA fastloc TO admin_fastloc;
-- Pour les tables qui seront créées dans le futur :
ALTER DEFAULT PRIVILEGES IN SCHEMA fastloc GRANT ALL ON TABLES TO admin_fastloc;

-- 3. Donner tous les privilèges sur toutes les séquences (pour les SERIAL).
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA fastloc TO admin_fastloc;
-- Pour les séquences futures :
ALTER DEFAULT PRIVILEGES IN SCHEMA fastloc GRANT ALL ON SEQUENCES TO admin_fastloc;

-- 4. Donner la permission de contourner la Row-Level Security (INDISPENSABLE pour les sauvegardes).
ALTER ROLE admin_fastloc BYPASSRLS;

-- Message de confirmation
SELECT 'Privilèges spéciaux pour le rôle admin_fastloc configurés avec succès.';

--- gestion des vues
-- Accès à la direction et à la comptabilité
GRANT SELECT ON vue_globale_reservations TO role_president, role_comptable, role_analyste_bi;

-- Le directeur d'agence peut aussi la voir, mais la RLS s'appliquera sur la table 'reservations' sous-jacente,
-- donc il ne verra que les lignes de son agence. C'est magique !
GRANT SELECT ON vue_globale_reservations TO role_directeur_agence;