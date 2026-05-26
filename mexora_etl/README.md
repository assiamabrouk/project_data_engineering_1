# Mexora ETL — Pipeline ETL & Data Warehouse

**Pipeline ETL complet et Data Warehouse** construit avec Python, PostgreSQL et visualisations interactives pour l'analyse de données e-commerce.

## Vue d'ensemble du projet

Mexora ETL est un projet de **modélisation dimensionnelle** qui implémente un pipeline ETL (Extract, Transform, Load) complet pour transformer des données brutes en un Data Warehouse optimisé pour l'analyse décisionnelle. Le projet couvre la **modélisation en étoile (Star Schema)**, l'**extraction/transformation/chargement** avec Python, la **persistance** PostgreSQL, et la préparation des données pour les **dashboards** analytiques.

### Architecture et Structure

Le pipeline suit une architecture en couches stricte pour garantir la maintenabilité :

```
Données brutes → Extraction → Transformation → Chargement → Analyse
(CSV/JSON)       (extract/)   (transform/)    (load/)      (Vues/Dashboard)
```

**Dimensions du Data Warehouse :**
- `DIM_TEMPS` : Référentiel calendaire
- `DIM_PRODUIT` : Catalogue produits avec gestion **SCD de Type 2**
- `DIM_CLIENT` : Segmentation clients avec gestion **SCD de Type 2**
- `DIM_REGION` : Zones géographiques
- `DIM_LIVREUR` : Logistique et livraison

**Table de faits :**
- `FAIT_VENTES` : Transaction au grain le plus fin (produit vendu à un client, à une date précise, livré par un livreur dans une région).

### Structure des répertoires
```
mexora_etl/
├── main.py                 # Point d'entrée principal orchestrant le pipeline
├── config/                 # Configuration (BD, chemins, paramètres)
├── data/                   # Données brutes (CSV, JSON)
├── extract/                # Scripts d'extraction des données sources
├── transform/              # Logique de nettoyage et transformation (Pandas)
├── load/                   # Chargement vers la base de données PostgreSQL
├── sql/                    # Scripts DDL pour créer le Data Warehouse
├── utils/                  # Utilitaires (connexion BD, logging)
├── logs/                   # Fichiers de logs générés par le pipeline
└── latex/                  # Documentation et livrables justifiant les choix
```

---

## Outils requis

- **Python 3.10+**
- **PostgreSQL 15+** (installation locale)
- **Git**

---

## Installation et configuration

### 1. Cloner le projet
```bash
git clone https://github.com/votre-username/mexora_etl.git
cd mexora_etl
```

### 2. Configuration de l'environnement Python

#### Sous Linux / macOS :
```bash
# Créer l'environnement virtuel
python3 -m venv .venv

# Activer l'environnement
source .venv/bin/activate

# Installer les dépendances
pip install pandas psycopg2-binary sqlalchemy jsonschema
```

#### Sous Windows :
```powershell
# Créer l'environnement virtuel
python -m venv .venv

# Activer l'environnement
.venv\Scripts\activate

# Installer les dépendances
pip install pandas psycopg2-binary sqlalchemy jsonschema
```

### 3. Configurer la base de données (PostgreSQL)

Assurez-vous d'avoir une instance PostgreSQL locale active. 
Créez une base de données pour le projet :

```bash
# Créer la base de données locale
createdb mexora_db
```

*Modifiez les identifiants de connexion dans le fichier `config/settings.py` pour qu'ils correspondent à votre installation locale de PostgreSQL (utilisateur, mot de passe, hôte).*

---

## Exécution du Pipeline ETL

### Lancer le pipeline complet

Une fois la base de données prête et l'environnement virtuel activé, vous pouvez lancer le pipeline complet (Extract $\rightarrow$ Transform $\rightarrow$ Load) en une seule commande :

#### Sous Linux / macOS :
```bash
python3 main.py
```

#### Sous Windows :
```powershell
python main.py
```

### Ce que fait `main.py` :
1. **Initialisation :** Exécute le script `sql/create_dwh.sql` pour créer les schémas (`staging_mexora`, `dwh_mexora`, `reporting_mexora`), les tables et les vues matérialisées.
2. **Extraction :** Lit les fichiers depuis le dossier `data/` (Clients, Commandes, Régions, Produits).
3. **Transformation :** 
   - Nettoie les données (gestion des dates, emails, valeurs nulles, typages).
   - Construit les DataFrames de dimensions.
4. **Chargement :** 
   - Gère les clés de substitution (Surrogate Keys).
   - Insère les dimensions (avec gestion des changements lents - SCD Type 2 pour Produits et Clients).
   - Insère les faits (`fait_ventes`) en respectant l'intégrité référentielle.
5. **Logs :** Toutes les étapes sont enregistrées dans le dossier `logs/`.

---

## Vérification des données

Après l'exécution, vous pouvez vous connecter à la base de données pour vérifier les résultats :

**Via terminal :**
```bash
psql -U votre_utilisateur -d mexora_db
```

**Exemples de requêtes de vérification :**
```sql
-- Vérifier le nombre de faits chargés
SELECT COUNT(*) FROM dwh_mexora.fait_ventes;

-- Vérifier l'historisation SCD Type 2 pour les produits
SELECT id_produit_nk, nom_produit, categorie, date_debut, date_fin, est_actif 
FROM dwh_mexora.dim_produit 
ORDER BY id_produit_nk, date_debut;

-- Visualiser le CA mensuel via la vue matérialisée
SELECT * FROM reporting_mexora.mv_ca_mensuel LIMIT 10;
```

---

## Dépannage (Troubleshooting)

- **Erreur `psycopg2.OperationalError: FATAL: password authentication failed`** : Vérifiez que les identifiants (utilisateur et mot de passe) dans `config/settings.py` sont corrects pour votre serveur PostgreSQL local.
- **Erreur `ModuleNotFoundError`** : Assurez-vous d'avoir bien activé votre environnement virtuel (`.venv`) avant d'exécuter `main.py`.
- **Erreur `psycopg2.OperationalError: could not connect to server`** : Vérifiez que le service PostgreSQL est bien démarré sur votre machine (ex: `sudo systemctl start postgresql` sous Linux, ou via l'outil Services sous Windows).

---

## Licence
Projet académique — Libre d'utilisation.