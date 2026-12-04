-- AFRICA BUSINESS SARL 
-- Schéma physique, vues de gestion, requêtes de l'énoncé et rôles de base.
-- Étudiant : GANGNEHESSOU Christanel Dègnon Rodicard

CREATE DATABASE IF NOT EXISTS africa_business
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE africa_business;

-- Référentiel des services de l'entreprise.
CREATE TABLE IF NOT EXISTS services (
  service_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nom_service VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- Employés et service de rattachement.
CREATE TABLE IF NOT EXISTS employes (
  employe_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  matricule VARCHAR(30) NOT NULL UNIQUE,
  nom VARCHAR(100) NOT NULL,
  prenoms VARCHAR(150) NOT NULL,
  adresse VARCHAR(255),
  telephone VARCHAR(30),
  fonction VARCHAR(100) NOT NULL,
  service_id BIGINT UNSIGNED NOT NULL,
  actif BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT fk_employe_service FOREIGN KEY (service_id)
    REFERENCES services(service_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Comptes applicatifs : stocker uniquement un hash fort, jamais le mot de passe.
CREATE TABLE IF NOT EXISTS comptes_utilisateurs (
  compte_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  employe_id BIGINT UNSIGNED NOT NULL UNIQUE,
  nom_utilisateur VARCHAR(80) NOT NULL UNIQUE,
  hash_mot_de_passe VARCHAR(255) NOT NULL,
  actif BOOLEAN NOT NULL DEFAULT TRUE,
  derniere_connexion DATETIME,
  CONSTRAINT fk_compte_employe FOREIGN KEY (employe_id)
    REFERENCES employes(employe_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Rôles applicatifs distincts des rôles MySQL.
CREATE TABLE IF NOT EXISTS roles_application (
  role_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nom_role VARCHAR(50) NOT NULL UNIQUE,
  description VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS comptes_roles (
  compte_id BIGINT UNSIGNED NOT NULL,
  role_id BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (compte_id, role_id),
  CONSTRAINT fk_compterole_compte FOREIGN KEY (compte_id)
    REFERENCES comptes_utilisateurs(compte_id) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_compterole_role FOREIGN KEY (role_id)
    REFERENCES roles_application(role_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Tiers commerciaux.
CREATE TABLE IF NOT EXISTS clients (
  client_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  code_client VARCHAR(30) NOT NULL UNIQUE,
  nom_complet VARCHAR(180) NOT NULL,
  telephone VARCHAR(30),
  email VARCHAR(160),
  adresse VARCHAR(255),
  date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actif BOOLEAN NOT NULL DEFAULT TRUE,
  INDEX ix_client_nom (nom_complet)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS fournisseurs (
  fournisseur_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  code_fournisseur VARCHAR(30) NOT NULL UNIQUE,
  raison_sociale VARCHAR(180) NOT NULL,
  telephone VARCHAR(30),
  email VARCHAR(160),
  adresse VARCHAR(255),
  actif BOOLEAN NOT NULL DEFAULT TRUE,
  INDEX ix_fournisseur_nom (raison_sociale)
) ENGINE=InnoDB;

-- Stock courant maintenu dans la même transaction que chaque mouvement.
CREATE TABLE IF NOT EXISTS produits (
  produit_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  reference VARCHAR(50) NOT NULL UNIQUE,
  libelle VARCHAR(180) NOT NULL,
  description TEXT,
  prix_vente DECIMAL(14,2) NOT NULL,
  seuil_alerte INT UNSIGNED NOT NULL DEFAULT 0,
  stock_disponible INT NOT NULL DEFAULT 0,
  actif BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT ck_produit_prix CHECK (prix_vente >= 0),
  CONSTRAINT ck_produit_stock CHECK (stock_disponible >= 0),
  INDEX ix_produit_libelle (libelle)
) ENGINE=InnoDB;

-- En-tête de vente. Une vente annulée reste conservée pour l'audit.
CREATE TABLE IF NOT EXISTS ventes (
  vente_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  client_id BIGINT UNSIGNED NOT NULL,
  commercial_id BIGINT UNSIGNED NOT NULL,
  date_vente DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  statut ENUM('CONFIRMEE','ANNULEE') NOT NULL DEFAULT 'CONFIRMEE',
  remarque VARCHAR(500),
  CONSTRAINT fk_vente_client FOREIGN KEY (client_id)
    REFERENCES clients(client_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_vente_commercial FOREIGN KEY (commercial_id)
    REFERENCES employes(employe_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX ix_vente_date (date_vente),
  INDEX ix_vente_commercial_date (commercial_id, date_vente)
) ENGINE=InnoDB;

-- Détail de vente. Le prix unitaire est figé à la date de vente.
CREATE TABLE IF NOT EXISTS lignes_vente (
  ligne_vente_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  vente_id BIGINT UNSIGNED NOT NULL,
  produit_id BIGINT UNSIGNED NOT NULL,
  quantite INT UNSIGNED NOT NULL,
  prix_unitaire DECIMAL(14,2) NOT NULL,
  CONSTRAINT uq_ligne_vente_produit UNIQUE (vente_id, produit_id),
  CONSTRAINT ck_ligne_vente_quantite CHECK (quantite > 0),
  CONSTRAINT ck_ligne_vente_prix CHECK (prix_unitaire >= 0),
  CONSTRAINT fk_lignevente_vente FOREIGN KEY (vente_id)
    REFERENCES ventes(vente_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_lignevente_produit FOREIGN KEY (produit_id)
    REFERENCES produits(produit_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX ix_lignevente_produit (produit_id)
) ENGINE=InnoDB;

-- Une facture par vente confirmée. Le total est calculé à partir des lignes.
CREATE TABLE IF NOT EXISTS factures (
  facture_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  vente_id BIGINT UNSIGNED NOT NULL UNIQUE,
  numero_facture VARCHAR(40) NOT NULL UNIQUE,
  date_emission DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  date_echeance DATE,
  CONSTRAINT fk_facture_vente FOREIGN KEY (vente_id)
    REFERENCES ventes(vente_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX ix_facture_date (date_emission)
) ENGINE=InnoDB;

-- Plusieurs paiements peuvent régler une facture, en totalité ou en partie.
CREATE TABLE IF NOT EXISTS paiements (
  paiement_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  facture_id BIGINT UNSIGNED NOT NULL,
  enregistre_par BIGINT UNSIGNED NOT NULL,
  date_paiement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  montant DECIMAL(14,2) NOT NULL,
  mode_paiement ENUM('ESPECES','MOBILE_MONEY','VIREMENT','CHEQUE','AUTRE') NOT NULL,
  reference_paiement VARCHAR(100),
  CONSTRAINT ck_paiement_montant CHECK (montant > 0),
  CONSTRAINT fk_paiement_facture FOREIGN KEY (facture_id)
    REFERENCES factures(facture_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_paiement_employe FOREIGN KEY (enregistre_par)
    REFERENCES employes(employe_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX ix_paiement_date (date_paiement)
) ENGINE=InnoDB;

-- Commandes adressées aux fournisseurs.
CREATE TABLE IF NOT EXISTS commandes_fournisseurs (
  commande_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  fournisseur_id BIGINT UNSIGNED NOT NULL,
  cree_par BIGINT UNSIGNED NOT NULL,
  date_commande DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  date_livraison_prevue DATE,
  statut ENUM('BROUILLON','VALIDEE','PARTIELLEMENT_RECUE','RECUE','ANNULEE')
    NOT NULL DEFAULT 'BROUILLON',
  CONSTRAINT fk_commande_fournisseur FOREIGN KEY (fournisseur_id)
    REFERENCES fournisseurs(fournisseur_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_commande_employe FOREIGN KEY (cree_par)
    REFERENCES employes(employe_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX ix_commande_date (date_commande)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS lignes_commande_fournisseur (
  ligne_commande_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  commande_id BIGINT UNSIGNED NOT NULL,
  produit_id BIGINT UNSIGNED NOT NULL,
  quantite_commandee INT UNSIGNED NOT NULL,
  quantite_recue INT UNSIGNED NOT NULL DEFAULT 0,
  cout_unitaire DECIMAL(14,2) NOT NULL,
  CONSTRAINT uq_ligne_commande_produit UNIQUE (commande_id, produit_id),
  CONSTRAINT ck_ligne_commande_qte CHECK (quantite_commandee > 0),
  CONSTRAINT ck_ligne_commande_recue CHECK (quantite_recue <= quantite_commandee),
  CONSTRAINT ck_ligne_commande_cout CHECK (cout_unitaire >= 0),
  CONSTRAINT fk_lignecommande_commande FOREIGN KEY (commande_id)
    REFERENCES commandes_fournisseurs(commande_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_lignecommande_produit FOREIGN KEY (produit_id)
    REFERENCES produits(produit_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Journal des entrées, sorties et corrections de stock.
-- Vente : quantité négative et ligne_vente_id renseignée.
-- Réception : quantité positive et ligne_commande_id renseignée.
-- Ajustement : une référence nulle et commentaire obligatoire côté application.
CREATE TABLE IF NOT EXISTS mouvements_stock (
  mouvement_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  produit_id BIGINT UNSIGNED NOT NULL,
  employe_id BIGINT UNSIGNED NOT NULL,
  ligne_vente_id BIGINT UNSIGNED,
  ligne_commande_id BIGINT UNSIGNED,
  type_mouvement ENUM('VENTE','RECEPTION','AJUSTEMENT') NOT NULL,
  quantite_delta INT NOT NULL,
  date_mouvement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  commentaire VARCHAR(255),
  CONSTRAINT ck_mouvement_delta CHECK (quantite_delta <> 0),
  CONSTRAINT ck_mouvement_source CHECK (
    (type_mouvement = 'VENTE' AND quantite_delta < 0 AND ligne_vente_id IS NOT NULL AND ligne_commande_id IS NULL)
    OR (type_mouvement = 'RECEPTION' AND quantite_delta > 0 AND ligne_commande_id IS NOT NULL AND ligne_vente_id IS NULL)
    OR (type_mouvement = 'AJUSTEMENT' AND ligne_vente_id IS NULL AND ligne_commande_id IS NULL)
  ),
  CONSTRAINT fk_mouvement_produit FOREIGN KEY (produit_id)
    REFERENCES produits(produit_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_mouvement_employe FOREIGN KEY (employe_id)
    REFERENCES employes(employe_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_mouvement_lignevente FOREIGN KEY (ligne_vente_id)
    REFERENCES lignes_vente(ligne_vente_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_mouvement_lignecommande FOREIGN KEY (ligne_commande_id)
    REFERENCES lignes_commande_fournisseur(ligne_commande_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX ix_mouvement_produit_date (produit_id, date_mouvement)
) ENGINE=InnoDB;

-- Vue de synthèse : le statut de règlement est dérivé des paiements.
CREATE OR REPLACE VIEW v_factures_solde AS
SELECT f.facture_id, f.numero_facture, f.date_emission, f.date_echeance,
       v.vente_id, v.client_id,
       CAST(SUM(lv.quantite * lv.prix_unitaire) AS DECIMAL(14,2)) AS montant_facture,
       CAST(COALESCE(p.total_paye, 0) AS DECIMAL(14,2)) AS montant_paye,
       CAST(SUM(lv.quantite * lv.prix_unitaire) - COALESCE(p.total_paye, 0)
         AS DECIMAL(14,2)) AS solde,
       CASE
         WHEN COALESCE(p.total_paye, 0) = 0 THEN 'IMPAYEE'
         WHEN COALESCE(p.total_paye, 0) < SUM(lv.quantite * lv.prix_unitaire) THEN 'PARTIELLEMENT_PAYEE'
         ELSE 'PAYEE'
       END AS etat_paiement
FROM factures f
JOIN ventes v ON v.vente_id = f.vente_id
JOIN lignes_vente lv ON lv.vente_id = v.vente_id
LEFT JOIN (
  SELECT facture_id, SUM(montant) AS total_paye
  FROM paiements GROUP BY facture_id
) p ON p.facture_id = f.facture_id
WHERE v.statut = 'CONFIRMEE'
GROUP BY f.facture_id, f.numero_facture, f.date_emission, f.date_echeance,
         v.vente_id, v.client_id, p.total_paye;

-- 1. Les cinq produits ayant la plus grande quantité vendue.
SELECT p.produit_id, p.reference, p.libelle, SUM(lv.quantite) AS quantite_vendue
FROM produits p
JOIN lignes_vente lv ON lv.produit_id = p.produit_id
JOIN ventes v ON v.vente_id = lv.vente_id AND v.statut = 'CONFIRMEE'
GROUP BY p.produit_id, p.reference, p.libelle
ORDER BY quantite_vendue DESC, p.libelle ASC
LIMIT 5;

-- 2. Clients ayant réalisé moins de trois ventes confirmées, y compris zéro.
SELECT c.client_id, c.code_client, c.nom_complet,
       COUNT(DISTINCT v.vente_id) AS nombre_achats
FROM clients c
LEFT JOIN ventes v ON v.client_id = c.client_id AND v.statut = 'CONFIRMEE'
GROUP BY c.client_id, c.code_client, c.nom_complet
HAVING COUNT(DISTINCT v.vente_id) < 3
ORDER BY nombre_achats, c.nom_complet;

-- 3. Montant total des ventes confirmées par commercial.
SELECT e.employe_id, e.matricule, CONCAT(e.prenoms, ' ', e.nom) AS commercial,
       COALESCE(SUM(lv.quantite * lv.prix_unitaire), 0) AS chiffre_affaires
FROM employes e
JOIN services s ON s.service_id = e.service_id AND s.nom_service = 'Commercial'
LEFT JOIN ventes v ON v.commercial_id = e.employe_id AND v.statut = 'CONFIRMEE'
LEFT JOIN lignes_vente lv ON lv.vente_id = v.vente_id
GROUP BY e.employe_id, e.matricule, e.prenoms, e.nom
ORDER BY chiffre_affaires DESC;

-- 4. Répertoire des fournisseurs actifs.
SELECT fournisseur_id, code_fournisseur, raison_sociale, telephone, email, adresse
FROM fournisseurs
WHERE actif = TRUE
ORDER BY raison_sociale;

-- 5. Produits sans vente confirmée.
SELECT p.produit_id, p.reference, p.libelle, p.stock_disponible
FROM produits p
WHERE NOT EXISTS (
  SELECT 1
  FROM lignes_vente lv
  JOIN ventes v ON v.vente_id = lv.vente_id
  WHERE lv.produit_id = p.produit_id AND v.statut = 'CONFIRMEE'
)
ORDER BY p.libelle;

-- 6. Factures impayées ou partiellement payées.
SELECT numero_facture, date_emission, montant_facture, montant_paye, solde, etat_paiement
FROM v_factures_solde
WHERE etat_paiement IN ('IMPAYEE', 'PARTIELLEMENT_PAYEE')
ORDER BY date_echeance, date_emission;

-- 7. Montant global des encaissements enregistrés.
SELECT COALESCE(SUM(montant), 0) AS total_paiements_recus
FROM paiements;

-- 8. Ventes entre deux dates (borne de fin exclusive pour couvrir toute la journée).
SET @date_debut = '2026-01-01 00:00:00';
SET @date_fin_exclue = '2026-02-01 00:00:00';
SELECT v.vente_id, v.date_vente, c.nom_complet AS client,
       CONCAT(e.prenoms, ' ', e.nom) AS commercial,
       SUM(lv.quantite * lv.prix_unitaire) AS montant_vente
FROM ventes v
JOIN clients c ON c.client_id = v.client_id
JOIN employes e ON e.employe_id = v.commercial_id
JOIN lignes_vente lv ON lv.vente_id = v.vente_id
WHERE v.statut = 'CONFIRMEE'
  AND v.date_vente >= @date_debut AND v.date_vente < @date_fin_exclue
GROUP BY v.vente_id, v.date_vente, c.nom_complet, e.prenoms, e.nom
ORDER BY v.date_vente;

-- 9. Meilleur client selon le montant cumulé de ses ventes confirmées.
SELECT c.client_id, c.code_client, c.nom_complet,
       SUM(lv.quantite * lv.prix_unitaire) AS montant_total_achats
FROM clients c
JOIN ventes v ON v.client_id = c.client_id AND v.statut = 'CONFIRMEE'
JOIN lignes_vente lv ON lv.vente_id = v.vente_id
GROUP BY c.client_id, c.code_client, c.nom_complet
ORDER BY montant_total_achats DESC
LIMIT 1;

-- 10. Chiffre d'affaires mensuel par commercial (service Commercial).
SELECT e.employe_id, e.matricule, CONCAT(e.prenoms, ' ', e.nom) AS commercial,
       DATE_FORMAT(v.date_vente, '%Y-%m') AS mois,
       SUM(lv.quantite * lv.prix_unitaire) AS chiffre_affaires
FROM employes e
JOIN services s ON s.service_id = e.service_id AND s.nom_service = 'Commercial'
JOIN ventes v ON v.commercial_id = e.employe_id AND v.statut = 'CONFIRMEE'
JOIN lignes_vente lv ON lv.vente_id = v.vente_id
GROUP BY e.employe_id, e.matricule, e.prenoms, e.nom, DATE_FORMAT(v.date_vente, '%Y-%m')
ORDER BY mois, chiffre_affaires DESC;

-- Administration MariaDB : appliquer une politique de moindre privilège.
-- Exécuter cette section avec un compte administrateur MariaDB dédié.
CREATE ROLE IF NOT EXISTS role_direction;
CREATE ROLE IF NOT EXISTS role_commercial;
CREATE ROLE IF NOT EXISTS role_achats;
CREATE ROLE IF NOT EXISTS role_magasin;
CREATE ROLE IF NOT EXISTS role_comptabilite;
CREATE ROLE IF NOT EXISTS role_rh;

-- Direction : consultation globale pour le pilotage.
GRANT SELECT ON africa_business.* TO role_direction;
-- Commercial : gestion du portefeuille client et des ventes.
GRANT SELECT, INSERT, UPDATE ON africa_business.clients TO role_commercial;
GRANT SELECT, INSERT, UPDATE ON africa_business.ventes TO role_commercial;
GRANT SELECT, INSERT, UPDATE ON africa_business.lignes_vente TO role_commercial;
GRANT SELECT ON africa_business.produits TO role_commercial;
GRANT SELECT, INSERT ON africa_business.factures TO role_commercial;
-- Achats : fournisseurs et commandes, sans accès aux paiements clients.
GRANT SELECT, INSERT, UPDATE ON africa_business.fournisseurs TO role_achats;
GRANT SELECT ON africa_business.produits TO role_achats;
GRANT SELECT, INSERT, UPDATE ON africa_business.commandes_fournisseurs TO role_achats;
GRANT SELECT, INSERT, UPDATE ON africa_business.lignes_commande_fournisseur TO role_achats;
-- Magasin : stock et mouvements. Les écritures sont contrôlées par l'application.
GRANT SELECT ON africa_business.produits TO role_magasin;
GRANT UPDATE (stock_disponible) ON africa_business.produits TO role_magasin;
GRANT SELECT, INSERT ON africa_business.mouvements_stock TO role_magasin;
GRANT SELECT ON africa_business.lignes_vente TO role_magasin;
GRANT SELECT, UPDATE ON africa_business.lignes_commande_fournisseur TO role_magasin;
-- Comptabilité : consultation des ventes/factures et saisie des paiements.
GRANT SELECT ON africa_business.ventes TO role_comptabilite;
GRANT SELECT ON africa_business.lignes_vente TO role_comptabilite;
GRANT SELECT ON africa_business.factures TO role_comptabilite;
GRANT SELECT, INSERT ON africa_business.paiements TO role_comptabilite;
GRANT SELECT ON africa_business.v_factures_solde TO role_comptabilite;
-- RH : dossiers du personnel et services, sans privilège sur les ventes.
GRANT SELECT, INSERT, UPDATE ON africa_business.employes TO role_rh;
GRANT SELECT ON africa_business.services TO role_rh;

-- Créer un compte distinct par personne, restreindre l'hôte et définir un secret fort.
-- Remplacer chaque mot de passe fictif avant exécution; ne jamais publier le secret dans Git.
CREATE USER IF NOT EXISTS 'ab_direction'@'10.%' IDENTIFIED BY 'A_REMPLACER_DIRECTION';
CREATE USER IF NOT EXISTS 'ab_commercial'@'10.%' IDENTIFIED BY 'A_REMPLACER_COMMERCIAL';
CREATE USER IF NOT EXISTS 'ab_achats'@'10.%' IDENTIFIED BY 'A_REMPLACER_ACHATS';
CREATE USER IF NOT EXISTS 'ab_magasin'@'10.%' IDENTIFIED BY 'A_REMPLACER_MAGASIN';
CREATE USER IF NOT EXISTS 'ab_comptabilite'@'10.%' IDENTIFIED BY 'A_REMPLACER_COMPTABILITE';
CREATE USER IF NOT EXISTS 'ab_rh'@'10.%' IDENTIFIED BY 'A_REMPLACER_RH';
GRANT role_direction TO 'ab_direction'@'10.%';
GRANT role_commercial TO 'ab_commercial'@'10.%';
GRANT role_achats TO 'ab_achats'@'10.%';
GRANT role_magasin TO 'ab_magasin'@'10.%';
GRANT role_comptabilite TO 'ab_comptabilite'@'10.%';
GRANT role_rh TO 'ab_rh'@'10.%';
SET DEFAULT ROLE role_direction FOR 'ab_direction'@'10.%';
SET DEFAULT ROLE role_commercial FOR 'ab_commercial'@'10.%';
SET DEFAULT ROLE role_achats FOR 'ab_achats'@'10.%';
SET DEFAULT ROLE role_magasin FOR 'ab_magasin'@'10.%';
SET DEFAULT ROLE role_comptabilite FOR 'ab_comptabilite'@'10.%';
SET DEFAULT ROLE role_rh FOR 'ab_rh'@'10.%';

-- Contrôles périodiques conseillés : SHOW GRANTS FOR 'ab_commercial'@'10.%';
-- Les suppressions physiques restent restreintes : privilégier la désactivation logique.
