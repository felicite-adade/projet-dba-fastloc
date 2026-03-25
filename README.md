# Projet d'Administration de Base de Données : FastLoc

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white) ![SQL](https://img.shields.io/badge/Code-SQL-informational?style=for-the-badge)

Bienvenue sur le dépôt du projet **FastLoc**, une simulation professionnelle de conception et d'administration d'un SGBD PostgreSQL pour une entreprise de location de véhicules. Ce projet a été réalisé dans le cadre de l'UE "Administration de base de données" (INF 1620).

Le rapport complet est disponible ici : `rapport_projet_final_DBA.pdf`.

<br>

##  L'Objectif

Construire une base de données pour **FastLoc** qui soit non seulement fonctionnelle, mais aussi **robuste, sécurisée, performante et hautement disponible**, en appliquant les meilleures pratiques d'administration.

<br>

##  Piliers Techniques du Projet

Ce projet met en œuvre un large éventail de compétences en administration de bases de données, articulées autour de cinq piliers fondamentaux.

| Pilier                      | Concepts Mis en Œuvre                                                                                                                              |
| :-------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------- |
| **1. Conception & Modélisation**  | Modélisation MCD/MLD, Schéma dédié `fastloc`, Choix de types de données optimisés (`SERIAL`, `NUMERIC`, `TIMESTAMPTZ`, `ENUM`).                   |
| **2. Sécurité & Accès**           | **Hiérarchie de rôles** (métiers et structuraux), Principe du moindre privilège, **Row-Level Security (RLS)** pour compartimenter l'accès. |
| **3. Automatisation & Cohérence** | **Triggers** pour la synchronisation des statuts (véhicule/réservation) et pour l'**audit complet** des modifications (table `audit_logs`).     |
| **4. Performance & Maintenabilité**| **Stratégie d'indexation** ciblée (clés étrangères, index composites), **Archivage automatique** des anciennes réservations.                    |
| **5. Fiabilité & Continuité**     | **Plan de sauvegarde et restauration** (script `pg_dump` automatisé), Simulation de **haute disponibilité** (Réplication Master/Standby).         |

<br>

##  Guide des Scripts SQL

Ce dépôt est organisé en plusieurs scripts SQL modulaires. Voici à quoi sert chaque fichier :

| Fichier                                     | Description                                                                                       |
| :------------------------------------------ | :------------------------------------------------------------------------------------------------ |
| `script_de_creation_des_tables_fastloc.sql` | **Point de départ.** Crée le schéma `fastloc`, les types `ENUM` et toutes les tables.            |
| `insertion_des_donnees.sql`                 | Peuple la base avec un jeu de données réaliste pour les tests.                                    |
| `Les_roles.sql`                             | Crée toute la hiérarchie des rôles (utilisateurs) et leur assigne les permissions.                |
| `RLS.sql`                                   | Active et définit les politiques de sécurité au niveau des lignes (Row-Level Security).           |
| `les_vues.sql`                              | Contient les définitions des vues simplifiant les requêtes complexes.                             |
| `fonction_archive.sql`                      | Définit la fonction `archiver_vieilles_reservations()` pour la maintenance.                       |
| `Trigger_audit_logs.sql`                    | Crée le trigger générique d'audit qui historise les modifications `UPDATE` et `DELETE`.           |
| `Trigger_statut_vehicule.sql`               | Crée le trigger qui synchronise le statut d'un véhicule avec celui de sa réservation.             |
| `Script_pour_indexation.sql`                | Applique tous les index de performance sur les tables.                                           |
| `script_de_sauvegarde.bat`                  | *(Exemple Windows)* Script pour automatiser la sauvegarde quotidienne de la base de données.      |

<br>

##  Démarrage Rapide

Suivez ces étapes pour déployer la base de données **FastLoc** sur votre environnement PostgreSQL.

###  Prérequis
Assurez-vous que **PostgreSQL** (version 16 ou supérieure) et l'outil de ligne de commande `psql` sont installés.

<br>

## Auteurs

ADADE Félécité (LF-IABD-S6)
AMEGAN Séna Malson (LF-IABD-S6)
BITORI Essoham Martin (LF-IS-S6)
TOSSIM Tissiou Essowaza Salomon (LF-IABD-S6)

## Encadrement
Projet supervisé par le Dr. ANKPA Manawa.
