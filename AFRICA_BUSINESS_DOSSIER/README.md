# AFRICA BUSINESS SARL - dossier de conception

Dossier de cours : **Génie Logiciel** - **Dr CAPO-CHICHI Gilbert**.

Étudiant : **GANGNEHESSOU Christanel Dègnon Rodicard**.

## Contenu

- `01_RAPPORT_ANALYSE.pdf` : rapport final en Montserrat, avec couverture personnalisée, sommaire, numérotation et liens Lucid cliquables.
- Le nom complet de l’étudiant apparaît en pied de page sur chaque page des deux PDF.
- `ANALYSE_FONCTIONNELLE.md` : version Markdown du rapport, adaptée à la lecture et au suivi des changements dans GitHub.
- `02_INDEX_DIAGRAMMES_LUCID.pdf` et `01_INDEX_DIAGRAMMES_LUCID.md` : index numéroté et annoté des douze diagrammes, groupés par trois dans quatre cartes Lucid publiques. Le PDF utilise la même couverture personnalisée.
- `01_schema_et_requetes.sql` : script SQL placé à la racine du dossier, préparé pour MariaDB. Il utilise `utf8mb4_unicode_ci` et la syntaxe MariaDB des rôles. Il contient le schéma, une vue de solde, dix requêtes de gestion, des rôles et comptes exemples, ainsi que la procédure de sauvegarde/restauration en commentaires.
- Les créations de tables utilisent `IF NOT EXISTS` afin qu’une relance après une exécution partielle ne bloque pas sur les tables déjà présentes. Cette option ne modifie pas une table existante si sa structure diffère.
- `diagrams/` : réservé aux exports d’images si vous souhaitez les ajouter ultérieurement. Les vues MCD éditables sont accessibles par les liens Lucid ci-dessous.

## Diagrammes Lucid publics

**Partage :** consultation publique anonyme en lecture seule, sans échéance. Chaque lien ouvre directement sa page. Chaque document Lucid regroupe trois diagrammes. Consultez également le rapport et les index PDF et Markdown présents dans le dossier.

### Carte 01 - Besoins, structure métier et approvisionnement

01. **[Cas d’utilisation](https://lucid.app/lucidchart/a9476904-9c6d-493f-972b-3021f2c245d5/edit?invitationId=inv_653768c5-8825-4c30-8e6b-0ac98050b445&referringApp=chatgpt&page=0_0)** - Acteurs, frontière du système et fonctionnalités selon leurs rôles.
02. **[Classes métier](https://lucid.app/lucidchart/a9476904-9c6d-493f-972b-3021f2c245d5/edit?invitationId=inv_653768c5-8825-4c30-8e6b-0ac98050b445&referringApp=chatgpt&page=oKASyx3YgIlU)** - Classes principales, attributs, opérations et associations du noyau commercial.
03. **[Activité - approvisionnement](https://lucid.app/lucidchart/a9476904-9c6d-493f-972b-3021f2c245d5/edit?invitationId=inv_653768c5-8825-4c30-8e6b-0ac98050b445&referringApp=chatgpt&page=ZKASX7BXHFGz)** - Analyse du besoin, commande fournisseur, contrôle et réception des produits.

### Carte 02 - Encaissement, commande et architecture applicative

04. **[Activité - paiement de facture](https://lucid.app/lucidchart/8572547a-875e-4203-8fc3-cf96c3386de7/edit?invitationId=inv_0445f1f1-8b27-4630-bf22-9c70790bbbb6&referringApp=chatgpt&page=ZKAS0G8_ouo5)** - Saisie, validation du paiement et mise à jour de l’état de règlement.
05. **[Activité - commande fournisseur](https://lucid.app/lucidchart/8572547a-875e-4203-8fc3-cf96c3386de7/edit?invitationId=inv_0445f1f1-8b27-4630-bf22-9c70790bbbb6&referringApp=chatgpt&page=0KASPdaPXNv6)** - Création, validation, suivi des réceptions et clôture de la commande.
06. **[Composants](https://lucid.app/lucidchart/8572547a-875e-4203-8fc3-cf96c3386de7/edit?invitationId=inv_0445f1f1-8b27-4630-bf22-9c70790bbbb6&referringApp=chatgpt&page=pLASZiSA4wbX)** - Modules applicatifs et dépendances entre les services métier et la base.

### Carte 03 - Infrastructure, classes d’achat et scénario de vente

07. **[Déploiement](https://lucid.app/lucidchart/bc36d961-c250-4941-9819-d74dc9f2cb32/edit?invitationId=inv_d3e0c0e1-2990-4885-abfd-4b7567241bcf&referringApp=chatgpt&page=pLASxm30~iX-)** - Postes, réseau, serveurs, impression, alimentation secourue et sauvegarde.
08. **[Classes - achats et stock](https://lucid.app/lucidchart/bc36d961-c250-4941-9819-d74dc9f2cb32/edit?invitationId=inv_d3e0c0e1-2990-4885-abfd-4b7567241bcf&referringApp=chatgpt&page=1WASjdfDDKT~)** - Classes de commande fournisseur, lignes, produit et mouvement de stock.
09. **[Séquence - vente](https://lucid.app/lucidchart/bc36d961-c250-4941-9819-d74dc9f2cb32/edit?invitationId=inv_d3e0c0e1-2990-4885-abfd-4b7567241bcf&referringApp=chatgpt&page=yxBShxA_FggH)** - Vente de 2 ordinateurs et 3 souris, contrôle de stock, transaction et génération de facture.

### Carte 04 - Modèle relationnel en trois vues

10. **[MCD - ventes et facturation](https://lucid.app/lucidchart/7b13d23e-094e-49a8-8e8a-be4bd2cff7d0/edit?invitationId=inv_8eb525c2-02db-4b6e-b4f4-3641a938a2d2&referringApp=chatgpt&page=page1)** - Relations client, vente, lignes, produit, facture, paiement et sorties de stock.
11. **[MCD - achats et réceptions](https://lucid.app/lucidchart/7b13d23e-094e-49a8-8e8a-be4bd2cff7d0/edit?invitationId=inv_8eb525c2-02db-4b6e-b4f4-3641a938a2d2&referringApp=chatgpt&page=-zBSCz9rHiPp)** - Fournisseurs, commandes, lignes de commande, produits et réceptions.
12. **[MCD - employés et habilitations](https://lucid.app/lucidchart/7b13d23e-094e-49a8-8e8a-be4bd2cff7d0/edit?invitationId=inv_8eb525c2-02db-4b6e-b4f4-3641a938a2d2&referringApp=chatgpt&page=-zBS3HAxkP5o)** - Services, employés, comptes nominatifs, rôles et table d’association.

## Démarrage SQL

1. Installer MariaDB et ouvrir la base `africa_business` dans phpMyAdmin. Si votre base porte un autre nom, remplacer ce nom de manière cohérente dans tout le script avant exécution.
2. Ouvrir le fichier SQL et remplacer chaque secret `A_REMPLACER_*` et l’hôte `10.%` selon votre réseau avant l’exécution.
3. Exécuter le schéma avec un administrateur dédié. La section des rôles et comptes doit être revue par l’administrateur du serveur.
4. Adapter les dates d’exemple de la requête 8 à la période du rapport.
5. Suivre la procédure de sauvegarde et restaurer dans la base de test indiquée pour valider la reprise.

## Hypothèses à faire valider

La devise, les règles fiscales, la politique de crédit et de trop-perçu, les retours/avoirs, le dimensionnement serveur et la fréquence de sauvegarde ne sont pas précisés dans l’énoncé. Ils sont signalés dans le rapport et doivent être décidés avant la réalisation.

Le PDF indique « cinq types » de diagrammes tout en en énumérant six. Le dossier couvre les six types nommés, avec trois diagrammes d’activité séparés.

## Publication sur GitHub

Après validation par le groupe, initialiser un dépôt dans ce dossier, vérifier qu’aucun secret réel n’est présent, puis ajouter et pousser les fichiers. Ne pas versionner de mots de passe de production ni de données personnelles réelles.

## Acces Lucid

Les cartes 01 a 03 utilisent des liens publics anonymes avec droit de modification. Toute personne disposant de ces URL peut modifier les diagrammes. Lucid a refuse la creation ou modification du partage de la carte 04 (erreur 403). Elle reste accessible avec l'ancien lien de lecture; son proprietaire doit accorder les droits de partage pour activer l'edition publique.

