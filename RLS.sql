SET search_path TO fastloc, public;

--RLS 1 : Le Client ne voit que ses propres données
--Rôle Cible : app_client
--A. Sur la table clients

-- 1. Activer la RLS sur la table
ALTER TABLE clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE clients FORCE ROW LEVEL SECURITY; -- Bonne pratique

-- 2. Créer la politique
CREATE POLICY client_access_own_record
ON clients
FOR ALL -- S'applique au SELECT, UPDATE, etc.
TO app_client
USING (
    -- La condition : l'auth_id de la ligne doit correspondre à l'auth_id de l'utilisateur connecté
    auth_id = (SELECT auth_id FROM authentifications WHERE email = current_user)
);

--B. Sur la table reservations
-- 1. Activer la RLS
ALTER TABLE reservations ENABLE ROW LEVEL SECURITY;
ALTER TABLE reservations FORCE ROW LEVEL SECURITY;

-- 2. Créer la politique
CREATE POLICY client_access_own_reservations
ON reservations
FOR ALL
TO app_client
USING (
    client_id = (SELECT client_id FROM clients WHERE auth_id = (SELECT auth_id FROM authentifications WHERE email = current_user))
)
-- Pour INSERT, on s'assure que le client ne crée une réservation que pour lui-même
WITH CHECK (
    client_id = (SELECT client_id FROM clients WHERE auth_id = (SELECT auth_id FROM authentifications WHERE email = current_user))
);

--C. Sur la table paiements
-- 1. Activer la RLS
ALTER TABLE paiements ENABLE ROW LEVEL SECURITY;
ALTER TABLE paiements FORCE ROW LEVEL SECURITY;

-- 2. Créer la politique
CREATE POLICY client_access_own_paiements
ON paiements
FOR ALL
TO app_client
USING (
    -- On vérifie que la réservation du paiement appartient bien au client connecté
    reservation_id IN (SELECT reservation_id FROM reservations WHERE client_id = (
        SELECT client_id FROM clients WHERE auth_id = (SELECT auth_id FROM authentifications WHERE email = current_user)
    ))
);


--RLS 2 : Le Directeur d'Agence ne voit que les données de son agence
--Rôle Cible : role_directeur_agence

--A. Sur la table reservations
-- La RLS est déjà activée, on ajoute juste une nouvelle politique
CREATE POLICY directeur_access_own_agency_reservations
ON reservations
FOR SELECT -- On applique cette politique uniquement pour la lecture
TO role_directeur_agence
USING (
    -- La condition : l'agence de départ de la réservation doit être celle où le directeur est actuellement affecté
    agence_depart_id = (
        SELECT agence_id FROM affectations WHERE employe_id = (
            SELECT employe_id FROM employes WHERE auth_id = (
                SELECT auth_id FROM authentifications WHERE email = current_user
            )
        ) AND date_fin IS NULL -- On prend bien son affectation actuelle
    )
);


--B. Sur la table vehicules
-- 1. Activer la RLS
ALTER TABLE vehicules ENABLE ROW LEVEL SECURITY;
ALTER TABLE vehicules FORCE ROW LEVEL SECURITY;

-- 2. Créer la politique
CREATE POLICY directeur_access_own_agency_vehicules
ON vehicules
FOR ALL
TO role_directeur_agence
USING (
    -- La condition : l'agence de rattachement du véhicule doit être celle du directeur
    agence_id = (
        SELECT agence_id FROM affectations WHERE employe_id = (
            SELECT employe_id FROM employes WHERE auth_id = (
                SELECT auth_id FROM authentifications WHERE email = current_user
            )
        ) AND date_fin IS NULL
    )
);

