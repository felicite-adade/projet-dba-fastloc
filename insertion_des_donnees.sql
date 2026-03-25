-- ===================================================================
-- SCRIPT D'INSERTION DE DONNÉES DE DÉMONSTRATION FINAL POUR FASTLOC
-- ===================================================================
-- On s'assure de travailler dans le bon schéma
SET search_path TO fastloc, public;

-- ===================================================================
-- ÉTAPE 0 : NETTOYAGE COMPLET DE LA BASE (Permet de relancer le script sans erreurs)
-- ===================================================================
-- On vide les tables en respectant l'ordre inverse des dépendances. CASCADE gère le reste.
TRUNCATE TABLE 
    remboursements, frais_supplementaires, maintenance_employes, maintenances, 
    paiements, reservation_prestations, reservations, 
    affectations, paie_employes, clients, employes, vehicules, authentifications,
    agences, promotions, roles, type_prestation, types_vehicule, methodes_paiement, etats_vehicule
RESTART IDENTITY CASCADE;


-- ===================================================================
-- ÉTAPE 1 : INSERTION DANS LES TABLES DE RÉFÉRENCE
-- ===================================================================

-- Table: roles (La liste complète des postes de l'entreprise)
INSERT INTO roles (role_name) VALUES
('Président'), ('Directeur Agence'), ('Comptable'), ('Assistant RH'), ('Secrétaire de Direction'),
('Agent de Réservation'), ('Caissier'), ('Agent de Comptoir Polyvalent'), ('Support Client'),
('Analyste BI'), ('Chef d''Atelier'), ('Mécanicien'), ('Laveur de Véhicules'), ('Agent de Sécurité'), ('Gardien');

-- Table: agences (10 agences au Togo)
INSERT INTO agences (nom, adresse, ville, telephone) VALUES
('FastLoc Siège Central', 'Boulevard du 13 Janvier, près de la Colombe de la Paix', 'Lomé', '+228 90010203'),
('FastLoc Aéroport LFW', 'Hall des arrivées, Aéroport Gnassingbé Eyadéma', 'Lomé', '+228 90010204'),
('FastLoc Hanoukopé', 'Rue de la gare, non loin du Grand Marché', 'Lomé', '+228 90010205'),
('FastLoc Port Autonome', 'Zone Portuaire, Guichet 7', 'Lomé', '+228 90010206'),
('FastLoc Kégué', 'Près du Stade de Kégué', 'Lomé', '+228 90010207'),
('FastLoc Centre', 'Avenue de la Libération, en face de la Mairie', 'Kara', '+228 91020304'),
('FastLoc Kpalimé Cascades', 'Route des Cascades, Kpimé', 'Kpalimé', '+228 92030405'),
('FastLoc Atakpamé Centre', 'Route Nationale N1, près du marché', 'Atakpamé', '+228 93040506'),
('FastLoc Sokodé Marché', 'Rue Centrale, à côté de la grande mosquée', 'Sokodé', '+228 94050607'),
('FastLoc Aného Plage', 'Route d''Aného, près de l''Hôtel le Lac', 'Aného', '+228 96070809');

-- Table: types_vehicule (Modèles variés)
INSERT INTO types_vehicule (nom, prix_jour) VALUES
('Toyota Yaris (Citadine)', 22000), ('Suzuki Swift (Citadine)', 20000), ('Hyundai Grand i10 (Citadine)', 21000),
('Toyota Corolla (Berline)', 30000), ('Hyundai Elantra (Berline)', 28000), ('Kia Cerato (Berline)', 29000),
('Toyota RAV4 (SUV)', 45000), ('Hyundai Tucson (SUV)', 42000), ('Kia Sportage (SUV)', 44000),
('Toyota Hilux (4x4 Pick-up)', 55000), ('Mitsubishi L200 (4x4 Pick-up)', 52000), ('Ford Ranger (4x4 Pick-up)', 58000),
('Toyota Hiace (Minibus)', 70000), ('Renault Master (Utilitaire)', 48000);

-- Table: etats_vehicule
INSERT INTO etats_vehicule (description) VALUES
('Bon état'), ('Dommages mineurs (rayures)'), ('Dommages majeurs (accident)'), ('Propre'), ('Sale'), ('Non conforme');

-- Table: methodes_paiement
INSERT INTO methodes_paiement (nom_methode) VALUES
('Espèce'), ('Carte bancaire'), ('Tmoney'), ('Flooz'), ('Gozem Money'), ('Coris Money');

-- Table: TYPE_PRESTATION
INSERT INTO TYPE_PRESTATION (Nom_prestation, description, necessite_vehicule, prix_unitaire_jour) VALUES
('Chauffeur privé (journée)', 'Mise à disposition d''un chauffeur professionnel.', FALSE, 15000),
('Siège bébé (0-3 ans)', 'Siège homologué pour la sécurité des tout-petits.', TRUE, 2500),
('Rehausseur enfant (4-10 ans)', 'Rehausseur pour la sécurité des enfants.', TRUE, 2000),
('Conducteur additionnel', 'Autorisation pour un second conducteur.', TRUE, 3000),
('Service aéroport LFW (frais unique)', 'Livraison ou retour du véhicule à l''aéroport.', FALSE, 5000),
('Assurance Premium (zéro franchise)', 'Rachat total de la franchise en cas de dommage.', TRUE, 7500),
('Permis sortie territoire (frais unique)', 'Documents pour voyager au Ghana, Bénin, Burkina.', TRUE, 25000);

-- Table: PROMOTIONS
INSERT INTO PROMOTIONS (code_promo, description, pourcentage_reduction, date_debut, date_fin, actif) VALUES
('WEEKEND20', '20% de réduction pour les locations de week-end', 20.00, '2023-01-01', '2024-12-31', TRUE),
('SEMAINE15', '15% de réduction pour toute location de 7 jours ou plus', 15.00, '2023-01-01', '2024-12-31', TRUE),
('FASTLOC10', '10% de bienvenue pour les nouveaux clients', 10.00, '2023-01-01', '2024-12-31', TRUE),
('VACANCES_ETE', '25% sur les SUV et 4x4 pour Juillet-Août', 25.00, '2024-07-01', '2024-08-31', TRUE);


-- ===================================================================
-- ÉTAPE 2 : AUTHENTIFICATIONS ET PROFILS (CLIENTS, EMPLOYES)
-- ===================================================================

-- Création des comptes pour les employés
INSERT INTO authentifications (email, password_hash, user_type) VALUES
('president@fastloc.tg', '$2a$10$wOKi2v.1f3yH4.L4.5o.6e8g7H8i9J0k1L2m3N4o5P6q7R8s9T0u', 'employe'),
('dir.lome@fastloc.tg', '$2a$10$xPLoI2v.3g4H5.M5.6p.7f9h8I9j0K1l2M3n4O5p6Q7r8S9t0U1v', 'employe'),
('dir.kara@fastloc.tg', '$2a$10$yQMoJ3w.4h5I6.N6.7q.8g0i9J0k1L2m3N4o5P6q7R8s9T0u2W2x', 'employe'),
('comptable.chef@fastloc.tg', '$2a$10$zRNpK4x.5i6J7.O7.8r.9h1j0K1l2M3n4O5p6Q7r8S9t0U3w3Y4z', 'employe'),
('rh.ass@fastloc.tg', '$2a$10$aSNoL5y.6j7K8.P8.9s.0i2k1L2m3N4o5P6q7R8s9T0u4X4y5Z6a', 'employe'),
('resa.lome@fastloc.tg', '$2a$10$bTOpM6z.7k8L9.Q9.0t.1j3l2M3n4O5p6Q7r8S9t0U5y5Z6a7B8b', 'employe'),
('caisse.lome@fastloc.tg', '$2a$10$cUQqN7a.8l9M0.R0.1u.2k4m3N4o5P6q7R8s9T0u6A6b7C8c9C9c', 'employe'),
('agent.kara@fastloc.tg', '$2a$10$dVWrO8b.9m0N1.S1.2v.3l5n4O5p6Q7r8S9t0U7b7C8d9D0d1D1d', 'employe'),
('support.client@fastloc.tg', '$2a$10$eWXrP9c.0n1O2.T2.3w.4m6o5P6q7R8s9T0u8C8d9E1e2E2e3E3e', 'employe'),
('chef.atelier.lome@fastloc.tg', '$2a$10$fXYsQ0d.1o2P3.U3.4x.5n7p6Q7r8S9t0U9d9E1f2F3f4F4f5F5f', 'employe'),
('meca.lome@fastloc.tg', '$2a$10$gYZtR1e.2p3Q4.V4.5y.6o8q7R8s9T0u0E1f2G3g4G5g6G6g7G7g', 'employe'),
('gardien.lome.jour@fastloc.tg', '$2a$10$hZAtS2f.3q4R5.W5.6z.7p9r8S9t0U1f2G3h4H5h6H7h8H8h9H9h', 'employe');

-- Création des fiches employés correspondantes
INSERT INTO employes (nom, prenom, date_naissance, adresse, telephone, type_piece, numero_piece, date_obtention_piece, date_expiration_piece, date_embauche, status, auth_id) VALUES
('AYI', 'Charles', '1970-01-01', 'Cité du Millenium, Lomé', '+228 99010101', 'passeport', 'P010101A', '2020-01-15', '2030-01-14', '2010-01-01', 'actif', (SELECT auth_id FROM authentifications WHERE email='president@fastloc.tg')),
('ADJAKLI', 'Komi', '1975-03-12', '123, Rue des Ecoles, Lomé', '+228 90102030', 'CNI', 'TG12345678', '2018-05-20', '2028-05-19', '2019-01-10', 'actif', (SELECT auth_id FROM authentifications WHERE email='dir.lome@fastloc.tg')),
('TCHAO', 'Abiratou', '1982-11-25', '45, Avenue de la Paix, Kara', '+228 91203040', 'CNI', 'TG87654321', '2019-02-11', '2029-02-10', '2020-03-15', 'actif', (SELECT auth_id FROM authentifications WHERE email='dir.kara@fastloc.tg')),
('DOSSEH', 'Martine', '1980-08-17', '78, Boulevard du Mono, Lomé', '+228 90304050', 'passeport', 'P11223344', '2015-07-30', '2025-07-29', '2018-02-01', 'actif', (SELECT auth_id FROM authentifications WHERE email='comptable.chef@fastloc.tg')),
('LAWSON', 'Nadège', '1990-05-20', 'Siège Central, Lomé', '+228 90405060', 'CNI', 'TG22334455', '2017-04-12', '2027-04-11', '2021-06-20', 'actif', (SELECT auth_id FROM authentifications WHERE email='rh.ass@fastloc.tg')),
('AMOUZOU', 'Elom', '1995-01-20', 'Agence Aéroport, Lomé', '+228 90405061', 'permis de conduire', 'PC55667788', '2017-04-12', '2027-04-11', '2021-06-20', 'actif', (SELECT auth_id FROM authentifications WHERE email='resa.lome@fastloc.tg')),
('BIO', 'Fatim', '1996-07-30', 'Agence Aéroport, Lomé', '+228 90506070', 'permis de conduire', 'PC88776655', '2018-09-01', '2028-08-31', '2021-06-20', 'actif', (SELECT auth_id FROM authentifications WHERE email='caisse.lome@fastloc.tg')),
('KOMBATE', 'Larissa', '1997-02-18', 'Agence Centre, Kara', '+228 91304050', 'CNI', 'TG33445566', '2019-08-14', '2029-08-13', '2022-04-01', 'actif', (SELECT auth_id FROM authentifications WHERE email='agent.kara@fastloc.tg')),
('APETI', 'Akouvi', '1993-06-22', '256, Avenue du 24 Janvier, Lomé', '+228 90809000', 'passeport', 'P99887766', '2021-02-28', '2031-02-27', '2022-01-01', 'actif', (SELECT auth_id FROM authentifications WHERE email='support.client@fastloc.tg')),
('AKUE', 'Georges', '1985-12-15', 'Atelier Central, Lomé', '+228 90708091', 'CNI', 'TG44556678', '2014-11-20', '2024-11-19', '2019-05-15', 'actif', (SELECT auth_id FROM authentifications WHERE email='chef.atelier.lome@fastloc.tg')),
('ALFA', 'Ismaïl', '1988-09-05', 'Atelier Central, Lomé', '+228 90708090', 'CNI', 'TG44556677', '2014-11-20', '2024-11-19', '2019-05-15', 'actif', (SELECT auth_id FROM authentifications WHERE email='meca.lome@fastloc.tg')),
('AGBO', 'Koffi', '1980-02-03', 'Entrée principale, Siège, Lomé', '+228 90000001', 'CNI', 'TG99999999', '2015-01-01', '2025-01-01', '2018-01-01', 'actif', (SELECT auth_id FROM authentifications WHERE email='gardien.lome.jour@fastloc.tg'));

-- Création de 20 comptes clients
INSERT INTO authentifications (email, password_hash, user_type) VALUES
('k.akoto@gmail.com', '$2a$10$wOKi2v.1f3yH4.L4.5o.6e8g7H8i9J0k1L2m3N4o5P6q7R8s9T0u', 'client'),
('sandra_dovi@yahoo.fr', '$2a$10$xPLoI2v.3g4H5.M5.6p.7f9h8I9j0K1l2M3n4O5p6Q7r8S9t0U1v', 'client'),
('marc.lawson@hotmail.com', '$2a$10$yQMoJ3w.4h5I6.N6.7q.8g0i9J0k1L2m3N4o5P6q7R8s9T0u2W2x', 'client'),
('essoh.dalmeida@outlook.com', '$2a$10$zRNpK4x.5i6J7.O7.8r.9h1j0K1l2M3n4O5p6Q7r8S9t0U3w3Y4z', 'client'),
('afiavi.g@protonmail.com', '$2a$10$aSNoL5y.6j7K8.P8.9s.0i2k1L2m3N4o5P6q7R8s9T0u4X4y5Z6a', 'client'),
('pierre.martin.ong@dev.org', '$2a$10$bTOpM6z.7k8L9.Q9.0t.1j3l2M3n4O5p6Q7r8S9t0U5y5Z6a7B8b', 'client'),
('marie.dupont.touriste@orange.fr', '$2a$10$cUQqN7a.8l9M0.R0.1u.2k4m3N4o5P6q7R8s9T0u6A6b7C8c9C9c', 'client'),
('john.smith.expat@gmail.com', '$2a$10$dVWrO8b.9m0N1.S1.2v.3l5n4O5p6Q7r8S9t0U7b7C8d9D0d1D1d', 'client'),
('jl.kouassi.biz@africamail.com', '$2a$10$eWXrP9c.0n1O2.T2.3w.4m6o5P6q7R8s9T0u8C8d9E1e2E2e3E3e', 'client'),
('mawuli.agbedanu@univ-lome.tg', '$2a$10$fXYsQ0d.1o2P3.U3.4x.5n7p6Q7r8S9t0U9d9E1f2F3f4F4f5F5f', 'client'),
('adjele.mensah@email.com', '$2a$10$fXYsQ0d.1o2P3.U3.4x.5n7p6Q7r8S9t0U9d9E1f2F3f4F4f5F5g', 'client'),
('b.sow@email.com', '$2a$10$fXYsQ0d.1o2P3.U3.4x.5n7p6Q7r8S9t0U9d9E1f2F3f4F4f5F5h', 'client'),
('c.amouzou@email.com', '$2a$10$fXYsQ0d.1o2P3.U3.4x.5n7p6Q7r8S9t0U9d9E1f2F3f4F4f5F5i', 'client'),
('d.tchao@email.com', '$2a$10$fXYsQ0d.1o2P3.U3.4x.5n7p6Q7r8S9t0U9d9E1f2F3f4F4f5F5j', 'client'),
('e.bio@email.com', '$2a$10$fXYsQ0d.1o2P3.U3.4x.5n7p6Q7r8S9t0U9d9E1f2F3f4F4f5F5k', 'client'),
('f.agboh@email.com', '$2a$10$fXYsQ0d.1o2P3.U3.4x.5n7p6Q7r8S9t0U9d9E1f2F3f4F4f5F5l', 'client'),
('g.kombate@email.com', '$2a$10$fXYsQ0d.1o2P3.U3.4x.5n7p6Q7r8S9t0U9d9E1f2F3f4F4f5F5m', 'client'),
('h.alfa@email.com', '$2a$10$fXYsQ0d.1o2P3.U3.4x.5n7p6Q7r8S9t0U9d9E1f2F3f4F4f5F5n', 'client'),
('i.apeti@email.com', '$2a$10$fXYsQ0d.1o2P3.U3.4x.5n7p6Q7r8S9t0U9d9E1f2F3f4F4f5F5o', 'client'),
('j.bassabi@email.com', '$2a$10$fXYsQ0d.1o2P3.U3.4x.5n7p6Q7r8S9t0U9d9E1f2F3f4F4f5F5p', 'client');

-- Création des fiches clients correspondantes
INSERT INTO clients (nom, prenom, date_naissance, adresse, telephone, type_piece, numero_piece, date_emission_piece, date_expiration_piece, auth_id) VALUES
('AKOTO', 'Komlan', '1988-03-15', '15, rue des manguiers, Lomé', '+228 90123456', 'CNI', 'TG11223344', '2021-08-10', '2031-08-09', (SELECT auth_id FROM authentifications WHERE email='k.akoto@gmail.com')),
('DOVI', 'Sandra', '1995-11-22', '22, avenue du Golfe, Lomé', '+228 91234567', 'passeport', 'P22334455', '2019-05-01', '2029-04-30', (SELECT auth_id FROM authentifications WHERE email='sandra_dovi@yahoo.fr')),
('LAWSON', 'Marc', '1975-01-10', 'Villa Body, Kodjoviakopé, Lomé', '+228 92345678', 'permis de conduire', 'PC33445566', '2022-01-20', '2032-01-19', (SELECT auth_id FROM authentifications WHERE email='marc.lawson@hotmail.com')),
('D''ALMEIDA', 'Essohanam', '1992-09-05', 'Rue 15, Kpalimé', '+228 93456789', 'CNI', 'TG44556677', '2018-02-14', '2028-02-13', (SELECT auth_id FROM authentifications WHERE email='essoh.dalmeida@outlook.com')),
('GADEGBEKU', 'Afiavi', '2000-07-30', 'Cité OUA, Lomé', '+228 94567890', 'passeport', 'P55667788', '2023-06-01', '2033-05-31', (SELECT auth_id FROM authentifications WHERE email='afiavi.g@protonmail.com')),
('MARTIN', 'Pierre', '1985-04-12', 'c/o ONG "Action Solidarité", Kara', '+33 612345678', 'passeport', 'FR66778899', '2020-10-15', '2030-10-14', (SELECT auth_id FROM authentifications WHERE email='pierre.martin.ong@dev.org')),
('DUPONT', 'Marie', '1998-08-20', 'Hôtel Sarakawa, Lomé', '+33 789012345', 'passeport', 'FR77889900', '2021-11-05', '2031-11-04', (SELECT auth_id FROM authentifications WHERE email='marie.dupont.touriste@orange.fr')),
('SMITH', 'John', '1978-12-01', 'Résidence du Bénin, Lomé', '+1 2125550123', 'passeport', 'US88990011', '2019-03-25', '2029-03-24', (SELECT auth_id FROM authentifications WHERE email='john.smith.expat@gmail.com')),
('KOUASSI', 'Jean-Luc', '1989-02-28', 'Immeuble "Le Plateau", Lomé', '+225 0708091011', 'passeport', 'CI99001122', '2018-07-20', '2028-07-19', (SELECT auth_id FROM authentifications WHERE email='jl.kouassi.biz@africamail.com')),
('AGBEDANU', 'Mawuli', '2002-05-19', 'Campus Universitaire, Lomé', '+228 95678901', 'CNI', 'TG00112233', '2022-09-01', '2032-08-31', (SELECT auth_id FROM authentifications WHERE email='mawuli.agbedanu@univ-lome.tg')),
('MENSAH', 'Adjele', '1993-04-18', 'Avenue de la Victoire, Lomé', '+228 96112233', 'CNI', 'TG12121212', '2020-11-15', '2030-11-14', (SELECT auth_id FROM authentifications WHERE email='adjele.mensah@email.com')),
('SOW', 'Binta', '1985-12-03', 'Route de Kpalimé, Lomé', '+228 97223344', 'passeport', 'P34343434', '2019-01-20', '2029-01-19', (SELECT auth_id FROM authentifications WHERE email='b.sow@email.com')),
('AMOUZOU', 'Cécile', '1999-02-25', 'Rue des Eglises, Lomé', '+228 98334455', 'permis de conduire', 'PC45454545', '2021-06-10', '2031-06-09', (SELECT auth_id FROM authentifications WHERE email='c.amouzou@email.com')),
('TCHAO', 'Djima', '1982-10-11', 'Boulevard Eyadema, Kara', '+228 99445566', 'CNI', 'TG56565656', '2017-09-05', '2027-09-04', (SELECT auth_id FROM authentifications WHERE email='d.tchao@email.com')),
('BIO', 'Emmanuel', '1991-06-01', 'Rue de l''Hôtel de Ville, Sokodé', '+228 90556677', 'passeport', 'P67676767', '2022-03-12', '2032-03-11', (SELECT auth_id FROM authentifications WHERE email='e.bio@email.com')),
('AGBOH', 'Ferdinand', '1979-08-09', 'Avenue des Alliés, Lomé', '+228 91667788', 'CNI', 'TG78787878', '2016-07-22', '2026-07-21', (SELECT auth_id FROM authentifications WHERE email='f.agboh@email.com')),
('KOMBATE', 'Gisèle', '2001-01-28', 'Cité des Professeurs, Kara', '+228 92778899', 'CNI', 'TG89898989', '2023-01-18', '2033-01-17', (SELECT auth_id FROM authentifications WHERE email='g.kombate@email.com')),
('ALFA', 'Habib', '1986-09-14', 'Rue du Commerce, Sokodé', '+228 93889900', 'passeport', 'P90909090', '2018-04-25', '2028-04-24', (SELECT auth_id FROM authentifications WHERE email='h.alfa@email.com')),
('APETI', 'Irène', '1994-07-23', 'Avenue de la Chance, Kpalimé', '+228 94990011', 'permis de conduire', 'PC01010101', '2020-08-30', '2030-08-29', (SELECT auth_id FROM authentifications WHERE email='i.apeti@email.com')),
('BASSABI', 'Jérôme', '1980-11-02', 'Boulevard de la République, Lomé', '+228 95001122', 'CNI', 'TG10101010', '2015-02-11', '2025-02-10', (SELECT auth_id FROM authentifications WHERE email='j.bassabi@email.com'));


-- ===================================================================
-- ÉTAPE 3 : INSERTION DE LA FLOTTE DE VÉHICULES ET DES DONNÉES CONFIDENTIELLES
-- ===================================================================

-- Création de 50 véhicules
INSERT INTO vehicules (immatriculation, kilometrage, mise_en_circulation, statut, agence_id, etat_id, type_id)
SELECT 
    'TG ' || (1000 + v.id)::INT || ' ' || CHR(65 + (v.id % 26)) || CHR(65 + ((v.id * 3) % 26)),
    (10000 + (RANDOM() * 140000))::INT, '2021-01-01'::DATE + (RANDOM() * 730)::INT, 'disponible',
    CASE WHEN v.id <= 20 THEN 2 WHEN v.id <= 30 THEN 1 WHEN v.id <= 35 THEN 6 ELSE (3 + (RANDOM()*7))::INT END,
    1,
    CASE WHEN v.id <= 15 THEN 1 WHEN v.id <= 25 THEN 4 WHEN v.id <= 35 THEN 7 WHEN v.id <= 45 THEN 10 ELSE 13 END
FROM generate_series(1, 50) AS v(id);

-- Ajout des fiches de paie pour les employés
INSERT INTO paie_employes (employe_id, salaire_base_mensuel, date_derniere_augmentation) VALUES
(1, 5000000, '2023-01-01'), (2, 1200000, '2023-01-01'), (3, 950000, '2023-01-01'),
(4, 750000, '2023-03-01'), (5, 450000, '2023-06-01'), (6, 250000, '2023-06-01'),
(7, 220000, '2023-06-01'), (8, 275000, '2023-04-01'), (9, 300000, '2023-01-01'),
(10, 500000, '2022-05-01'), (11, 350000, '2022-05-01'), (12, 120000, '2022-01-01');


-- ===================================================================
-- ÉTAPE 4 : AFFECTATIONS ET SIMULATION D'ACTIVITÉ
-- ===================================================================

-- Affectation des employés à leurs postes et agences
INSERT INTO affectations (employe_id, agence_id, role_id, date_debut) VALUES
(1, 1, 1, '2010-01-01'), (2, 1, 2, '2019-01-10'), (3, 6, 2, '2020-03-15'),
(4, 1, 3, '2018-02-01'), (5, 1, 4, '2021-06-20'), (6, 2, 6, '2021-06-20'),
(7, 2, 7, '2021-06-20'), (8, 6, 8, '2022-04-01'), (9, 1, 9, '2022-01-01'),
(10, 1, 11, '2019-05-15'), (11, 1, 12, '2019-05-15'),(12, 1, 15, '2018-01-01');

-- Création de 25 réservations terminées
WITH random_reservations AS (
    SELECT g AS id, ('2023-01-01'::timestamp + floor(random() * 330) * '1 day'::interval) as start_date
    FROM generate_series(1, 25) g
)
INSERT INTO reservations (client_id, vehicule_id, employe_id, agence_depart_id, agence_retour_id, date_debut, date_fin, kilometrage_depart, kilometrage_retour, statut, montant_total, montant_caution, statut_caution, id_promotion)
SELECT
    (1 + rr.id % 20), v.vehicule_id, 6, v.agence_id, CASE WHEN random() > 0.8 THEN 6 ELSE v.agence_id END,
    rr.start_date, rr.start_date + (3 + floor(random()*10)) * '1 day'::interval,
    v.kilometrage, v.kilometrage + (200 + floor(random()*2000))::int, 'terminée',
    (50000 + floor(random()*300000))::int, 150000, 'Restituee', CASE WHEN random() > 0.5 THEN 2 ELSE NULL END
FROM random_reservations rr JOIN vehicules v ON v.vehicule_id = rr.id;

-- Création de 15 réservations en cours
WITH random_reservations AS (
    SELECT g AS id, (NOW() - (floor(random() * 3) * '1 day'::interval)) as start_date
    FROM generate_series(26, 40) g
)
INSERT INTO reservations (client_id, vehicule_id, employe_id, agence_depart_id, agence_retour_id, date_debut, date_fin, kilometrage_depart, statut, montant_total, montant_caution, statut_caution)
SELECT
    (1 + rr.id % 20), v.vehicule_id, 7, v.agence_id, v.agence_id,
    rr.start_date, rr.start_date + (4 + floor(random()*5)) * '1 day'::interval,
    v.kilometrage, 'en cours', (40000 + floor(random()*150000))::int, 200000, 'Versee'
FROM random_reservations rr JOIN vehicules v ON v.vehicule_id = rr.id;
UPDATE vehicules SET statut = 'loué' WHERE vehicule_id BETWEEN 26 AND 40;

-- Création de 10 réservations confirmées pour le futur
WITH random_reservations AS (
    SELECT g AS id, (NOW() + (5 + floor(random() * 10)) * '1 day'::interval) as start_date
    FROM generate_series(41, 50) g
)
INSERT INTO reservations (client_id, vehicule_id, employe_id, agence_depart_id, agence_retour_id, date_debut, date_fin, kilometrage_depart, statut, montant_total, montant_caution, statut_caution)
SELECT
    (1 + rr.id % 20), v.vehicule_id, 8, v.agence_id, v.agence_id,
    rr.start_date, rr.start_date + (3 + floor(random()*12)) * '1 day'::interval,
    v.kilometrage, 'confirmée', (60000 + floor(random()*250000))::int, 100000, 'En attente'
FROM random_reservations rr JOIN vehicules v ON v.vehicule_id = rr.id;

-- Ajout de paiements (acompte + solde pour les terminées, acompte pour les en cours)
INSERT INTO paiements (reservation_id, employe_id, montant, methode_id)
SELECT reservation_id, 7, montant_total * 0.5, 2 FROM reservations WHERE statut = 'en cours' UNION ALL
SELECT reservation_id, 6, montant_total * 0.4, 1 FROM reservations WHERE statut = 'terminée' UNION ALL
SELECT reservation_id, 6, montant_total * 0.6, 3 FROM reservations WHERE statut = 'terminée';

-- Ajout de quelques prestations
INSERT INTO reservation_prestations (reservation_id, id_prestation, prix_prestation_facture) VALUES
(1, 1, 15000), (1, 2, 2500), (5, 5, 7500), (10, 4, 3000), (27, 2, 2500);

-- Ajout de quelques maintenances
INSERT INTO maintenances (vehicule_id, type_maintenance, cout, description, date_maintenance) VALUES
(3, 'Vidange complète + filtres', 75000, 'Entretien des 60.000 km', '2023-05-10'),
(10, 'Changement plaquettes de frein avant', 45000, 'Usure normale', '2023-08-22'),
(35, 'Contrôle technique', 25000, 'Visite périodique obligatoire', '2023-09-01');
UPDATE vehicules SET statut = 'en_maintenance' WHERE vehicule_id = 35;
INSERT INTO maintenance_employes (maintenance_id, employe_id) VALUES (1, 11), (2, 11), (3, 11);

-- Ajout d'un frais supplémentaire
INSERT INTO frais_supplementaires (reservation_id, employe_id_creation, type_frais, montant_frais, description)
VALUES (12, 2, 'Dommage carrosserie', 80000, 'Rayure profonde sur l''aile arrière droite. Constaté au retour.');
UPDATE reservations SET statut_caution = 'Utilisee_partiellement' WHERE reservation_id = 12;

-- Ajout d'un remboursement
INSERT INTO remboursements (reservation_id, employe_id_traitement, montant_rembourse, methode_remboursement_id, motif)
VALUES (15, 4, 10000, 1, 'Trop-perçu sur le paiement initial du client');