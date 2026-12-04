# AFRICA BUSINESS SARL
## Analyse fonctionnelle, modélisation UML et conception de la base de données

**Cours :** Génie Logiciel  
**Enseignant :** Dr CAPO-CHICHI Gilbert  
**Étudiant :** GANGNEHESSOU Christanel Dègnon Rodicard  
**Système étudié :** dispositif intégré de gestion commerciale  
**Version :** 1.0 - 4 décembre 2026

---

## Résumé

AFRICA BUSINESS SARL commercialise du matériel informatique et des outils bureautiques. Les ventes, clients, stocks, factures, recettes et dossiers des employés sont actuellement suivis dans des cahiers et des fichiers Excel. Cette organisation expose l’entreprise aux pertes de données, aux doublons, aux retards de mise à jour et à une visibilité financière insuffisante.

Le présent dossier transforme les besoins de l’énoncé en exigences fonctionnelles vérifiables. Il délimite les acteurs et leurs responsabilités, décrit les opérations et les états attendus, justifie les principales relations UML, propose un modèle de données relationnel normalisé et fournit un script SQL commenté pour MySQL 8.0+ ou un MariaDB compatible. Le modèle sépare ventes, lignes, factures et paiements afin de conserver le détail historique et de traiter correctement les règlements partiels. Le stock courant est accompagné d’un journal des mouvements.

Les diagrammes UML éditables sont réunis dans un document Lucid à plusieurs pages. Les classes sont réparties sur deux vues pour garder les relations lisibles. Les classes sont réparties sur deux vues pour garder les relations lisibles. Le MCD/ERD Lucid est présenté en trois vues fonctionnelles pour garder les associations lisibles; les entités Produits et Employés répétées servent de repères communs. Les choix non imposés par l’énoncé sont signalés dans la section des hypothèses.

## 1. Cadre de l’étude

### 1.1 Contexte et problème

La société vend des ordinateurs, des souris et d’autres équipements informatiques ou bureautiques. Les données circulent entre la Direction générale, les services Commercial, Achats, Magasin, Comptabilité et Ressources humaines. Le dispositif cible est une application de gestion centralisée, accessible aux employés selon leur fonction, avec une base MySQL.

### 1.2 Problèmes et conséquences

| Problème observé dans l’énoncé | À court terme | À moyen terme | À long terme |
|---|---|---|---|
| Informations clients perdues | Recherche lente, ressaisie | Historique client incomplet, suivi commercial dégradé | Perte de fidélité et décisions commerciales peu fiables |
| Stock difficile à suivre | Écart entre stock réel et fichier | Ruptures ou achats en excès | Pertes financières et réputation détériorée |
| Ventes mal enregistrées | Oublis et doublons | Chiffre d’affaires incertain, litiges | Comptes inexacts et impossibilité d’audit fiable |
| Factures manuelles | Retards et erreurs de calcul | Factures égarées, paiements mal rapprochés | Risque de contestation et d’impayés non suivis |
| Recettes journalières/mensuelles difficiles à établir | Attente avant consolidation | Pilotage tardif de trésorerie | Décisions prises sur des données périmées |
| Situation financière non actualisée | Visibilité limitée sur le jour | Prévisions imprécises | Incapacité à contrôler la performance et la solvabilité |
| Plusieurs employés saisissent les mêmes informations | Conflits de versions | Incohérences et absence de traçabilité | Responsabilités difficiles à établir |

### 1.3 Pourquoi l’entreprise demande l’informatisation

La demande vise à disposer d’une source de données cohérente et partagée, à sécuriser les opérations, à connaître le stock disponible, à facturer les ventes, à suivre les paiements et à produire des états de gestion rapidement. L’automatisation doit réduire la ressaisie, préserver l’historique et attribuer chaque opération à un employé identifié.

### 1.4 Objectifs

- Centraliser les données sur les clients, employés, produits, fournisseurs et transactions.
- Sécuriser l’enregistrement d’une vente par un contrôle du stock.
- Générer une facture à partir du détail de la vente.
- Enregistrer un ou plusieurs règlements par facture et connaître le solde.
- Organiser les commandes fournisseurs, les réceptions et les mouvements de stock.
- Produire les rapports demandés sur les ventes, clients, produits, fournisseurs et paiements.
- Contrôler les accès et conserver des sauvegardes restaurables.

### 1.5 Périmètre

**Inclus :** gestion des employés et de leurs comptes, clients, produits, fournisseurs, ventes, factures, paiements, commandes fournisseurs, réception des articles, stock, rapports de gestion, rôles et sauvegarde/restauration.

**Hors périmètre faute d’exigence :** paie et congés, comptabilité générale complète, TVA et règles fiscales, gestion multi-entrepôt, livraison, retours/avoirs, devis, commandes clients, achats fournisseurs avec paiement, portail client, intégration bancaire et application mobile. Ces extensions nécessitent des règles métier et des validations supplémentaires.

## 2. Hypothèses et décisions de modélisation

L’énoncé ne précise pas les règles ci-dessous. Elles servent à rendre les modèles et le SQL cohérents et devront être validées par la direction avant une mise en production.

1. Une vente confirmée porte sur un seul client, un commercial et au moins une ligne produit.
2. Une vente confirmée déclenche une facture unique. « Gérer une facture » est décomposé en émission, consultation et suivi du paiement.
3. Une facture peut être réglée par plusieurs paiements. Son état (impayée, partielle ou payée) est calculé à partir du total facturé et des paiements enregistrés.
4. Le prix de vente est conservé dans la ligne de vente au moment de la transaction. Les changements ultérieurs du tarif produit ne réécrivent pas l’historique.
5. Un produit a un stock courant non négatif. Le contrôle, la décrémentation du stock et l’ajout du mouvement sont réalisés dans une même transaction avec verrouillage de la ligne produit.
6. Une commande fournisseur peut être reçue en une ou plusieurs livraisons. Seule la quantité effectivement réceptionnée augmente le stock.
7. Le système est mono-devise et sans calcul de taxes explicite, car la devise et les règles fiscales ne figurent pas dans le sujet. Les montants sont en décimal fixe ; la devise doit être définie avant exploitation.
8. Les suppressions de transactions sont restreintes. Une annulation ou correction est tracée plutôt qu’effacée physiquement.
9. L’application authentifie les employés et applique les rôles métier. En production, les employés ne se connectent pas directement au serveur MySQL : le serveur applicatif utilise un compte technique à privilèges limités. Les rôles SQL du script illustrent l’attribution demandée et doivent être ajustés au mode de déploiement.

## 3. Analyse fonctionnelle

### 3.1 Acteurs et responsabilités

| Acteur | Responsabilités principales | Données principales manipulées |
|---|---|---|
| Direction générale | Superviser l’activité et consulter les indicateurs | Rapports de ventes, recettes, stock et performance |
| Commercial | Rechercher/créer un client, préparer et valider une vente, remettre la facture | Clients, ventes, lignes de vente, factures |
| Achats | Gérer les fournisseurs, préparer et valider une commande fournisseur | Fournisseurs, commandes, lignes commandées |
| Magasinier / responsable magasin | Consulter les quantités, réceptionner les produits, enregistrer les ajustements autorisés | Produits, réceptions, mouvements de stock |
| Comptable | Consulter les factures, enregistrer les règlements et suivre les soldes | Factures, paiements, rapports de recettes |
| Responsable RH | Gérer les employés et leur rattachement à un service | Employés, services, comptes applicatifs selon habilitation |
| Administrateur de base de données | Créer les comptes techniques, attribuer les privilèges, sauvegarder et restaurer | Utilisateurs MySQL, rôles, journaux et sauvegardes |
| Client (acteur externe) | Acheter et recevoir la facture ; payer selon les modalités acceptées | Identité client, vente, facture et paiements associés |
| Fournisseur (acteur externe) | Livrer les produits correspondant à une commande | Commande et réception fournisseur |

Les acteurs humains de l’entreprise sont des utilisateurs authentifiés. Client et fournisseur sont représentés comme acteurs externes dans le diagramme de cas d’utilisation ; aucune connexion à l’application par ces tiers n’est supposée.

### 3.2 Besoins d’information par utilisateur

- **Direction :** ventes par période et par commercial, total des recettes encaissées, factures en attente, meilleurs clients, produits à réapprovisionner et articles invendus.
- **Commercial :** fiche et historique du client, catalogue et prix des produits, disponibilité du stock, lignes de vente, numéro et état de la facture.
- **Achats :** coordonnées des fournisseurs, produits à réapprovisionner, quantités commandées/reçues, coût d’achat et état des commandes.
- **Magasin :** référence et libellé du produit, stock courant, seuil d’alerte, quantités reçues/vendues/ajustées et origine du mouvement.
- **Comptabilité :** facture, échéance, montant facturé, paiements (date, montant, mode, référence), cumul payé et solde restant dû.
- **RH :** matricule, nom, prénoms, coordonnées, fonction, service, état actif du personnel et compte applicatif associé.
- **Administrateur :** comptes et rôles, résultats des sauvegardes, journaux techniques et preuve de restauration.

### 3.3 Fonctionnalités attendues

| ID | Fonctionnalité | Acteur principal | Résultat / règle de contrôle |
|---|---|---|---|
| F01 | Se connecter et se déconnecter | Tous les employés | Vérifier le compte, enregistrer l’accès, appliquer les rôles |
| F02 | Gérer les clients | Commercial | Créer, consulter, modifier, désactiver ; prévenir les doublons utiles |
| F03 | Gérer les produits | Magasin, Direction | Référence unique, prix, seuil d’alerte et quantité disponible |
| F04 | Consulter le stock | Commercial, Magasin, Achats | Afficher le stock courant ; signaler le seuil d’alerte |
| F05 | Enregistrer une vente | Commercial | Vérifier client, lignes, quantités et stock avant validation |
| F06 | Mettre à jour le stock | Système, Magasin | Décrémenter sur vente, incrémenter sur réception ; tracer chaque mouvement |
| F07 | Émettre et consulter une facture | Commercial, Comptabilité | Numéro unique ; total établi à partir des lignes de vente |
| F08 | Enregistrer un paiement | Comptabilité | Saisir date, montant, mode et référence ; recalculer le solde |
| F09 | Gérer fournisseurs et commandes | Achats | Créer une commande et suivre ses états jusqu’à réception/annulation |
| F10 | Réceptionner une commande | Magasin | Enregistrer les quantités reçues ; mettre à jour commande et stock |
| F11 | Gérer les employés | RH | Maintenir les informations personnelles, fonction et service |
| F12 | Gérer comptes et habilitations | Administrateur / RH autorisé | Activer/désactiver les comptes et attribuer des rôles selon habilitation |
| F13 | Produire les rapports de gestion | Direction, Comptabilité, Magasin | Filtrer sur une période et afficher les indicateurs demandés |
| F14 | Sauvegarder et restaurer la base | Administrateur | Produire une sauvegarde complète et contrôler la restauration dans une base test |

### 3.4 Règles métier principales

- **RM01 :** une vente n’est confirmée que si son client existe, comporte au moins une ligne et si les quantités sont positives.
- **RM02 :** pour chaque ligne, la quantité demandée doit être disponible au moment de la validation. Le contrôle et la décrémentation sont atomiques pour éviter deux ventes concurrentes de la dernière unité.
- **RM03 :** le montant d’une ligne = quantité × prix unitaire figé ; le total de vente et de facture = somme des lignes (hors taxes non spécifiées).
- **RM04 :** une facture ne peut être émise qu’une fois pour une vente confirmée ; son numéro est unique.
- **RM05 :** un paiement doit être strictement positif et être rattaché à une facture existante. Le cumul des paiements détermine le solde ; toute règle contre le trop-perçu est à valider.
- **RM06 :** une quantité reçue ne peut pas dépasser la quantité commandée sans validation spécifique.
- **RM07 :** chaque mouvement de stock indique le produit, l’employé, la date, la quantité signée et son motif/source.
- **RM08 :** les ventes annulées restent consultables pour audit et ne sont pas incluses dans le chiffre d’affaires courant.
- **RM09 :** l’accès aux fonctions et données dépend du rôle ; chaque action sensible conserve l’identité de son auteur.

### 3.5 Rapports attendus

Le rapport de chiffre d’affaires par commercial ne retient que les employés rattachés au service Commercial. Le dispositif doit produire : top 5 des produits par quantité vendue, clients ayant moins de trois achats, total des ventes par commercial, liste des fournisseurs, produits jamais vendus, factures impayées ou partiellement réglées, montant cumulé des paiements reçus, ventes entre deux dates, meilleur client par montant d’achats et chiffre d’affaires par commercial. Le script SQL contient les dix requêtes correspondantes.

**Définitions utilisées :** « achat » correspond à une vente confirmée distincte ; « chiffre d’affaires » est la somme des lignes de vente confirmées ; « paiements reçus » est le montant des paiements effectivement enregistrés. Ces indicateurs sont différents et ne doivent pas être confondus.

### 3.6 Exigences non fonctionnelles

- **Intégrité :** clés primaires et étrangères, contraintes de quantité/montant, transactions ACID sur vente, réception et paiement.
- **Sécurité :** authentification nominative, secrets hachés, autorisations selon le besoin d’en connaître, transport chiffré, journalisation et révocation rapide d’un compte.
- **Disponibilité :** procédure de sauvegarde planifiée et test régulier de restauration ; on ne déduit pas un objectif chiffré de disponibilité du sujet.
- **Performance :** index sur dates, clés étrangères, références et colonnes de recherche courantes ; rapports périodiques bornés par date.
- **Évolutivité :** modèle préparé pour faire évoluer les rôles, le catalogue et les rapports ; multi-site et multi-devise restent à concevoir si nécessaire.
- **Ergonomie :** formulaires guidés, messages de validation compréhensibles, affichage du stock avant validation et confirmation explicite des annulations.
- **Traçabilité :** conserver auteur et date sur les ventes, paiements, commandes et mouvements de stock ; limiter les suppressions physiques.

## 4. Modélisation UML

### 4.1 Relations entre « Enregistrer une vente » et « Gérer une facture »

La relation retenue est `<<include>>` entre **Enregistrer une vente** et **Émettre la facture** : l’énoncé affirme qu’une vente donne lieu à une facture, donc cette étape est obligatoire dans le scénario nominal. Le comportement inclus doit être le cas d’utilisation précis « Émettre la facture », et non une fonction générique couvrant toutes les opérations possibles sur une facture. La consultation, le suivi du solde et l’enregistrement d’un paiement sont des cas distincts, déclenchés selon le besoin. Une relation `<<extend>>` ne conviendrait que si l’émission de facture était optionnelle ou conditionnelle, ce que le texte ne dit pas.

### 4.2 Diagramme de cas d’utilisation

Il montre la frontière du système et les interactions entre chaque rôle et les fonctionnalités. Le cas « Enregistrer une vente » inclut « Vérifier disponibilité du stock » et « Émettre la facture ». Le client intervient dans l’achat sans être un compte utilisateur de l’application. Les rôles du personnel sont séparés pour rendre les responsabilités et habilitations lisibles.

### 4.3 Classes et attributs principaux

| Classe | Attributs essentiels | Opérations principales |
|---|---|---|
| Service | serviceId, nom | ajouterEmploye(), modifier() |
| Employe | employeId, matricule, nom, prenoms, adresse, telephone, fonction, actif | authentifier(), consulterProfil() |
| CompteUtilisateur | compteId, nomUtilisateur, hashMotDePasse, actif | verifierSecret(), desactiver() |
| RoleApplication | roleId, nomRole, description | autoriser(action) |
| Client | clientId, codeClient, nomComplet, telephone, email, adresse | creer(), mettreAJour(), consulterHistorique() |
| Fournisseur | fournisseurId, codeFournisseur, raisonSociale, telephone, email, adresse | creerCommande() |
| Produit | produitId, reference, libelle, prixVente, seuilAlerte, stockDisponible | verifierDisponibilite(), ajusterStock() |
| Vente | venteId, dateVente, statut, client, commercial | ajouterLigne(), calculerTotal(), confirmer(), annuler() |
| LigneVente | ligneVenteId, quantite, prixUnitaire | calculerSousTotal() |
| Facture | factureId, numeroFacture, dateEmission, dateEcheance | calculerTotal(), calculerSolde(), emettre() |
| Paiement | paiementId, datePaiement, montant, modePaiement, reference | enregistrer(), rapprocher() |
| CommandeFournisseur | commandeId, dateCommande, dateLivraisonPrevue, statut | ajouterLigne(), valider(), mettreAJourEtat() |
| LigneCommandeFournisseur | ligneCommandeId, quantiteCommandee, quantiteRecue, coutUnitaire | enregistrerReception() |
| MouvementStock | mouvementId, typeMouvement, quantiteDelta, dateMouvement, commentaire | tracer(), annulerParContreMouvement() |

### 4.4 Associations, multiplicités et compositions

- Un **Service** rattache `0..*` employés ; un employé dépend de `1` service.
- Un **Employé** peut avoir `0..1` compte nominatif ; un compte appartient à `1` employé. Un compte peut recevoir plusieurs rôles et un rôle peut être attribué à plusieurs comptes.
- Un **Client** réalise `0..*` ventes ; une vente appartient à `1` client.
- Un **Employé commercial** réalise `0..*` ventes ; une vente est enregistrée par `1` commercial.
- Une **Vente** est composée de `1..*` lignes de vente ; chaque ligne concerne `1` produit. La ligne n’a pas de sens sans la vente, donc composition.
- Une **Vente confirmée** donne lieu à `1` facture ; la facture référence une vente unique. Dans le modèle de données, l’association est 1 à 0..1 pendant le brouillon et devient 1:1 après émission.
- Une **Facture** peut recevoir `0..*` paiements ; chaque paiement ne règle qu’une facture. Une facture existe avant son premier paiement.
- Un **Fournisseur** reçoit `0..*` commandes ; chaque commande vise `1` fournisseur. Une commande contient `1..*` lignes, en composition.
- Un **Produit** figure dans plusieurs lignes de ventes et de commandes ; les quantités et prix se trouvent dans les lignes d’association.
- Un **MouvementStock** concerne `1` produit et `1` employé ; il référence une ligne de vente ou de commande pour une sortie ou une réception, ou porte un motif pour un ajustement.

### 4.5 Diagramme de séquence : vente de deux ordinateurs et de trois souris

Le scénario suit les participants explicitement demandés : Commercial, Interface de vente, Service de vente, Base de données, Gestionnaire de compte et Service de facturation. Le commercial s’authentifie ; le système contrôle le compte et renvoie le profil/rôle. Il recherche le client, sélectionne les deux produits et saisit le panier prévu dans l’énoncé : deux ordinateurs et trois souris. Le service vérifie la disponibilité de chaque produit en base. En cas de stock insuffisant pour l’une des deux lignes, l’interface affiche le refus et aucune vente n’est validée. Sinon, le commercial confirme ; le service enregistre la vente et ses lignes, décrémente les stocks et ajoute les mouvements dans une transaction ; le service de facturation émet la facture puis l’interface affiche le résultat.

### 4.6 Diagrammes d’activité

Trois diagrammes reprennent les activités demandées :

1. **Approvisionnement / réception produit :** analyser le seuil, préparer et valider la commande fournisseur, attendre la livraison, contrôler les quantités, enregistrer réception et mouvement, mettre à jour le stock ; traiter les écarts en réception partielle ou anomalie.
2. **Enregistrement d’un paiement :** retrouver la facture, saisir le paiement, vérifier la validité et la référence, enregistrer le règlement, recalculer le solde et afficher impayée/partielle/payée.
3. **Gestion d’une commande fournisseur :** créer le brouillon, ajouter les produits et quantités, vérifier puis valider, transmettre au fournisseur, suivre les réceptions partielles jusqu’à réception complète ou annulation autorisée.

### 4.7 Diagramme de composants

Les composants suivent le découpage de l’énoncé : Interface utilisateur, Gestion des clients, Gestion des ventes, Gestion des stocks, Facturation, Comptabilité et Base de données. Le composant de vente sollicite les composants client et stock, puis la facturation ; la facturation et la comptabilité consultent les ventes/paiements. Les modules utilisent la base via le serveur applicatif, qui contrôle les droits et les transactions.

### 4.8 Diagramme de déploiement et équipements

Le déploiement proposé comprend : postes clients (un ou plusieurs par service), réseau local sécurisé, commutateur/routeur avec pare-feu, serveur applicatif hébergeant l’interface et les services métier, serveur MySQL dans un segment privé, imprimante réseau pour les factures, alimentation secourue pour les équipements critiques et support de sauvegarde distinct du serveur de production. Une sauvegarde chiffrée hors site est recommandée. Les caractéristiques CPU, RAM, capacité et rétention dépendent du nombre de postes et du volume réel ; l’énoncé ne fournit pas de charge permettant de les dimensionner scientifiquement.

### 4.9 Cartes Lucid publiques - index des douze diagrammes

Les quatre documents Lucid contiennent chacun trois pages-diagrammes. Les liens ci-dessous sont en consultation anonyme et ouvrent directement le diagramme numéroté. Le fichier `01_INDEX_DIAGRAMMES_LUCID.docx` et son équivalent Markdown regroupent le même index.

#### Carte 01 - Besoins, structure métier et approvisionnement

01. **Cas d’utilisation** - Acteurs, frontière du système et fonctionnalités selon leurs rôles. [Ouvrir dans Lucid](https://lucid.app/lucidchart/a9476904-9c6d-493f-972b-3021f2c245d5/edit?invitationId=inv_0900cf4e-3c23-47e1-b575-7f0406e357a8&referringApp=chatgpt&page=0_0)
02. **Classes métier** - Classes principales, attributs, opérations et associations du noyau commercial. [Ouvrir dans Lucid](https://lucid.app/lucidchart/a9476904-9c6d-493f-972b-3021f2c245d5/edit?invitationId=inv_0900cf4e-3c23-47e1-b575-7f0406e357a8&referringApp=chatgpt&page=oKASyx3YgIlU)
03. **Activité - approvisionnement** - Analyse du besoin, commande fournisseur, contrôle et réception des produits. [Ouvrir dans Lucid](https://lucid.app/lucidchart/a9476904-9c6d-493f-972b-3021f2c245d5/edit?invitationId=inv_0900cf4e-3c23-47e1-b575-7f0406e357a8&referringApp=chatgpt&page=ZKASX7BXHFGz)

#### Carte 02 - Encaissement, commande et architecture applicative

04. **Activité - paiement de facture** - Saisie, validation du paiement et mise à jour de l’état de règlement. [Ouvrir dans Lucid](https://lucid.app/lucidchart/8572547a-875e-4203-8fc3-cf96c3386de7/edit?invitationId=inv_6507b4d4-aba5-4168-bd04-f0408486a43b&referringApp=chatgpt&page=ZKAS0G8_ouo5)
05. **Activité - commande fournisseur** - Création, validation, suivi des réceptions et clôture de la commande. [Ouvrir dans Lucid](https://lucid.app/lucidchart/8572547a-875e-4203-8fc3-cf96c3386de7/edit?invitationId=inv_6507b4d4-aba5-4168-bd04-f0408486a43b&referringApp=chatgpt&page=0KASPdaPXNv6)
06. **Composants** - Modules applicatifs et dépendances entre les services métier et la base. [Ouvrir dans Lucid](https://lucid.app/lucidchart/8572547a-875e-4203-8fc3-cf96c3386de7/edit?invitationId=inv_6507b4d4-aba5-4168-bd04-f0408486a43b&referringApp=chatgpt&page=pLASZiSA4wbX)

#### Carte 03 - Infrastructure, classes d’achat et scénario de vente

07. **Déploiement** - Postes, réseau, serveurs, impression, alimentation secourue et sauvegarde. [Ouvrir dans Lucid](https://lucid.app/lucidchart/bc36d961-c250-4941-9819-d74dc9f2cb32/edit?invitationId=inv_c1a15707-58a6-43d8-b79e-c73373709e6a&referringApp=chatgpt&page=pLASxm30~iX-)
08. **Classes - achats et stock** - Classes de commande fournisseur, lignes, produit et mouvement de stock. [Ouvrir dans Lucid](https://lucid.app/lucidchart/bc36d961-c250-4941-9819-d74dc9f2cb32/edit?invitationId=inv_c1a15707-58a6-43d8-b79e-c73373709e6a&referringApp=chatgpt&page=1WASjdfDDKT~)
09. **Séquence - vente** - Authentification, contrôle client/stock, transaction de vente et génération de facture. [Ouvrir dans Lucid](https://lucid.app/lucidchart/bc36d961-c250-4941-9819-d74dc9f2cb32/edit?invitationId=inv_c1a15707-58a6-43d8-b79e-c73373709e6a&referringApp=chatgpt&page=yxBShxA_FggH)

#### Carte 04 - Modèle relationnel en trois vues

10. **MCD - ventes et facturation** - Relations client, vente, lignes, produit, facture, paiement et sorties de stock. [Ouvrir dans Lucid](https://lucid.app/lucidchart/7b13d23e-094e-49a8-8e8a-be4bd2cff7d0/edit?invitationId=inv_8eb525c2-02db-4b6e-b4f4-3641a938a2d2&referringApp=chatgpt&page=page1)
11. **MCD - achats et réceptions** - Fournisseurs, commandes, lignes de commande, produits et réceptions. [Ouvrir dans Lucid](https://lucid.app/lucidchart/7b13d23e-094e-49a8-8e8a-be4bd2cff7d0/edit?invitationId=inv_8eb525c2-02db-4b6e-b4f4-3641a938a2d2&referringApp=chatgpt&page=-zBSCz9rHiPp)
12. **MCD - employés et habilitations** - Services, employés, comptes nominatifs, rôles et table d’association. [Ouvrir dans Lucid](https://lucid.app/lucidchart/7b13d23e-094e-49a8-8e8a-be4bd2cff7d0/edit?invitationId=inv_8eb525c2-02db-4b6e-b4f4-3641a938a2d2&referringApp=chatgpt&page=-zBS3HAxkP5o)

**Comptage de l’énoncé :** le livrable annonce « cinq types » mais cite diagramme de cas d’utilisation, classes, séquence, activité, composants et déploiement, soit six types. Le dossier inclut les six familles, avec trois activités séparées, pour couvrir toutes les consignes sans en omettre.

## 5. Conception de la base de données

### 5.1 MCD (entités et associations)

Entités : SERVICE, EMPLOYE, COMPTE_UTILISATEUR, ROLE_APPLICATION, CLIENT, FOURNISSEUR, PRODUIT, VENTE, LIGNE_VENTE, FACTURE, PAIEMENT, COMMANDE_FOURNISSEUR, LIGNE_COMMANDE_FOURNISSEUR et MOUVEMENT_STOCK. Les relations portent les cardinalités décrites en 4.4. Les associations plusieurs-à-plusieurs entre vente/produit et commande/produit sont résolues par les entités associatives LIGNE_VENTE et LIGNE_COMMANDE_FOURNISSEUR, qui portent respectivement quantité et prix historique/coût.

Le MCD visuel a été créé comme ERD éditable Lucid. Le schéma relationnel conserve des clés étrangères pour chaque relation et utilise des contraintes pour les règles locales vérifiables.

### 5.2 MLD relationnel

- SERVICE(**service_id**, nom_service)
- EMPLOYE(**employe_id**, matricule, nom, prenoms, adresse, telephone, fonction, actif, service_id → SERVICE)
- COMPTE_UTILISATEUR(**compte_id**, employe_id → EMPLOYE [unique], nom_utilisateur [unique], hash_mot_de_passe, actif, derniere_connexion)
- ROLE_APPLICATION(**role_id**, nom_role [unique], description)
- COMPTE_ROLE(**compte_id** → COMPTE_UTILISATEUR, **role_id** → ROLE_APPLICATION)
- CLIENT(**client_id**, code_client [unique], nom_complet, telephone, email, adresse, date_creation, actif)
- FOURNISSEUR(**fournisseur_id**, code_fournisseur [unique], raison_sociale, telephone, email, adresse, actif)
- PRODUIT(**produit_id**, reference [unique], libelle, description, prix_vente, seuil_alerte, stock_disponible, actif)
- VENTE(**vente_id**, client_id → CLIENT, commercial_id → EMPLOYE, date_vente, statut, remarque)
- LIGNE_VENTE(**ligne_vente_id**, vente_id → VENTE, produit_id → PRODUIT, quantite, prix_unitaire)
- FACTURE(**facture_id**, vente_id → VENTE [unique], numero_facture [unique], date_emission, date_echeance)
- PAIEMENT(**paiement_id**, facture_id → FACTURE, enregistre_par → EMPLOYE, date_paiement, montant, mode_paiement, reference_paiement)
- COMMANDE_FOURNISSEUR(**commande_id**, fournisseur_id → FOURNISSEUR, cree_par → EMPLOYE, date_commande, date_livraison_prevue, statut)
- LIGNE_COMMANDE_FOURNISSEUR(**ligne_commande_id**, commande_id → COMMANDE_FOURNISSEUR, produit_id → PRODUIT, quantite_commandee, quantite_recue, cout_unitaire)
- MOUVEMENT_STOCK(**mouvement_id**, produit_id → PRODUIT, employe_id → EMPLOYE, ligne_vente_id → LIGNE_VENTE [nullable], ligne_commande_id → LIGNE_COMMANDE_FOURNISSEUR [nullable], type_mouvement, quantite_delta, date_mouvement, commentaire)

Les clés primaires sont soulignées par `**`. Les clés étrangères sont indiquées par `→`. Les unicités sont précisées entre crochets. Les colonnes de total de facture ne sont pas stockées : elles sont calculées depuis les lignes, ce qui évite les incohérences de recalcul.

### 5.3 MPD et intégrité

Le fichier `01_schema_et_requetes.sql`, placé à la racine du dossier, matérialise le MPD pour MySQL 8.0+ ou MariaDB compatible avec InnoDB, `utf8mb4_unicode_ci`, types `DECIMAL` pour les montants, identifiants auto-incrémentés, index de recherche, clés étrangères et contraintes `CHECK`. La vue `v_factures_solde` calcule le montant facturé, les paiements, le solde et l’état du règlement. Les montants ne comportent pas de devise codée en dur.

Le serveur applicatif doit exécuter les étapes d’une vente dans une transaction : démarrer, verrouiller les lignes produit nécessaires (`SELECT ... FOR UPDATE`), vérifier le stock de chaque référence, créer la vente et ses lignes, mettre à jour le stock, inscrire les mouvements, créer la facture, puis valider. À la moindre erreur, annuler l’ensemble avec `ROLLBACK`. Le même principe transactionnel s’applique à une réception et à un paiement. Le SQL livré fournit le schéma et les requêtes de reporting ; il ne constitue pas à lui seul une application métier complète.

## 6. Administration et sécurité

### 6.1 Comptes et privilèges

Le script définit des rôles MySQL distincts pour Direction, Commercial, Achats, Magasin, Comptabilité et RH, puis des comptes individuels d’exemple. Le compte administrateur reste séparé du compte applicatif. Les hôtes `10.%` et mots de passe de remplacement sont des exemples : les remplacer par les sous-réseaux autorisés et des secrets uniques avant toute exécution. Ne jamais versionner les vrais secrets.

L’application doit également vérifier les rôles métier au niveau serveur. L’autorisation ne doit pas dépendre uniquement du masquage d’un bouton dans l’interface. La création/désactivation d’un employé ou d’un compte doit être réservée à l’administrateur/RH autorisé. Les privilèges et vues doivent être revus avec les besoins réels avant la mise en service.

### 6.2 Mesures minimales

- Hacher les mots de passe avec Argon2id ou bcrypt via une bibliothèque éprouvée ; ne pas chiffrer ou stocker les mots de passe en clair.
- Employer des comptes nominatifs, secrets robustes et uniques, verrouillage après tentatives répétées et révocation dès le départ d’un employé.
- Limiter les connexions MySQL au serveur applicatif et aux postes d’administration ; chiffrer les connexions selon l’infrastructure retenue.
- Accorder seulement les actions nécessaires, contrôler périodiquement `SHOW GRANTS`, séparer les rôles DBA et applicatifs.
- Journaliser les opérations sensibles et conserver les factures/transactions selon la politique de l’entreprise.
- Protéger les sauvegardes par chiffrement, contrôle d’accès et stockage distinct.

### 6.3 Sauvegarde complète et restauration de test

Exemple de procédure avec MySQL client, à exécuter sur le serveur ou un poste d’administration autorisé :

```bash
mysqldump --single-transaction --routines --triggers --events --databases africa_business > africa_business_backup.sql
mysql -e "CREATE DATABASE africa_business_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
mysql africa_business_test < africa_business_backup.sql
```

Pour restaurer sous un nom différent, produire le dump sans `--databases`, puis sélectionner la base test :

```bash
mysqldump --single-transaction --routines --triggers --events africa_business > africa_business_backup.sql
mysql -e "CREATE DATABASE africa_business_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
mysql africa_business_test < africa_business_backup.sql
```

Après restauration, vérifier le nombre de tables, la présence des vues, des contraintes et des comptes attendus ; comparer quelques totaux métier (ventes, factures, paiements et stock) au système source. Une sauvegarde n’est considérée exploitable qu’après un test de restauration réussi. Définir fréquence et rétention selon le volume et les objectifs de reprise validés par la Direction.

## 7. Livrables et traçabilité des consignes

| Consigne de l’énoncé | Réponse dans le dossier |
|---|---|
| Problèmes et conséquences à court/moyen/long terme | Section 1.2 |
| Motif de l’informatisation | Section 1.3 |
| Utilisateurs et responsabilités | Section 3.1 |
| Données à enregistrer par utilisateur | Section 3.2 |
| Opérations permises | Sections 3.3-3.4 |
| Informations des rapports | Sections 3.5 et script SQL |
| Tableau préalable des fonctionnalités | Section 3.3 |
| Relation enregistrer vente / facture justifiée | Section 4.1 |
| Classes, attributs, méthodes, associations et multiplicités | Sections 4.3-4.4 et diagramme Lucid |
| Diagramme de séquence selon scénario et objets imposés | Section 4.5 et diagramme Lucid |
| Activités d’approvisionnement, paiement, commande fournisseur | Section 4.6 et trois pages Lucid |
| Composants et équipements de déploiement | Sections 4.7-4.8 et diagrammes Lucid |
| MCD, MLD, MPD | Sections 5.1-5.3, ERD Lucid et SQL |
| Dix requêtes de gestion | Script SQL, requêtes numérotées 1 à 10 |
| Comptes, privilèges, sécurisation | Section 6.1 et SQL |
| Sauvegarde complète et restauration en base test | Section 6.3 |

## Conclusion

La solution proposée répond aux besoins de centralisation, de traçabilité, de suivi du stock, de facturation, de règlement et de pilotage formulés dans l’énoncé. La séparation entre vente, facture, paiements et mouvements de stock évite de confondre le chiffre d’affaires et l’argent encaissé et permet de conserver l’historique. Avant réalisation logicielle, la direction doit valider les hypothèses recensées, notamment devise, fiscalité, politique de crédit, règles contre le trop-perçu, gestion des retours et dimensionnement de l’infrastructure.

## Références de travail

- Énoncé fourni : *Mise en place d’un dispositif de gestion d’une entreprise*, exercice.pdf, pages 1-4.
- Modèle de données et script : livrable conçu à partir des exigences explicites de l’énoncé et des hypothèses listées ci-dessus.
