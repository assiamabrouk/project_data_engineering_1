-- 1.A. Vérifier s'il y a plusieurs enregistrements "actifs" pour un même produit
SELECT id_produit_nk, COUNT(*) as nb_actifs
FROM dwh_mexora.dim_produit
WHERE est_actif = TRUE
GROUP BY id_produit_nk
HAVING COUNT(*) > 1;

-- 1.B. Vérifier s'il y a plusieurs enregistrements "actifs" pour un même client
SELECT id_client_nk, COUNT(*) as nb_actifs
FROM dwh_mexora.dim_client
WHERE est_actif = TRUE
GROUP BY id_client_nk
HAVING COUNT(*) > 1;

-- 1.C. Vérifier les chevauchements de dates (SCD 2) pour les produits
SELECT a.id_produit_nk, a.id_produit_sk, a.date_debut, a.date_fin, b.id_produit_sk, b.date_debut, b.date_fin
FROM dwh_mexora.dim_produit a
JOIN dwh_mexora.dim_produit b 
  ON a.id_produit_nk = b.id_produit_nk 
  AND a.id_produit_sk != b.id_produit_sk
WHERE a.date_debut < b.date_fin AND a.date_fin > b.date_debut;

-- 1.D. Vérifier les chevauchements de dates (SCD 2) pour les clients
SELECT a.id_client_nk, a.id_client_sk, a.date_debut, a.date_fin, b.id_client_sk, b.date_debut, b.date_fin
FROM dwh_mexora.dim_client a
JOIN dwh_mexora.dim_client b 
  ON a.id_client_nk = b.id_client_nk 
  AND a.id_client_sk != b.id_client_sk
WHERE a.date_debut < b.date_fin AND a.date_fin > b.date_debut;


-- --------------------------------------------------------------------
-- 2. VÉRIFICATION DES DOUBLONS DANS LES AUTRES DIMENSIONS
-- --------------------------------------------------------------------

-- 2.A. Doublons dans la dimension Temps
SELECT id_date, COUNT(*) as nb_doublons
FROM dwh_mexora.dim_temps
GROUP BY id_date
HAVING COUNT(*) > 1;

-- 2.B. Doublons dans la dimension Région (une région doit être unique)
SELECT ville, province, region_admin, COUNT(*) as nb_doublons
FROM dwh_mexora.dim_region
GROUP BY ville, province, region_admin
HAVING COUNT(*) > 1;

-- 2.C. Doublons dans la dimension Livreur
SELECT id_livreur_nk, COUNT(*) as nb_doublons
FROM dwh_mexora.dim_livreur
GROUP BY id_livreur_nk
HAVING COUNT(*) > 1;


-- --------------------------------------------------------------------
-- 3. VÉRIFICATION DE LA TABLE DE FAITS
-- --------------------------------------------------------------------

-- 3.A. Vérifier les clés étrangères orphelines (Normalement bloqué par les FK)
-- Faits sans date valide
SELECT COUNT(*) as faits_sans_date
FROM dwh_mexora.fait_ventes f
LEFT JOIN dwh_mexora.dim_temps d ON f.id_date = d.id_date
WHERE d.id_date IS NULL;

-- Faits sans client valide
SELECT COUNT(*) as faits_sans_client
FROM dwh_mexora.fait_ventes f
LEFT JOIN dwh_mexora.dim_client d ON f.id_client = d.id_client_sk
WHERE d.id_client_sk IS NULL;

-- Faits sans produit valide
SELECT COUNT(*) as faits_sans_produit
FROM dwh_mexora.fait_ventes f
LEFT JOIN dwh_mexora.dim_produit d ON f.id_produit = d.id_produit_sk
WHERE d.id_produit_sk IS NULL;

-- 3.B. Vérifier les anomalies sur les mesures additives
-- Quantité vendue négative ou à zéro
SELECT id_vente, quantite_vendue 
FROM dwh_mexora.fait_ventes 
WHERE quantite_vendue <= 0;

-- Montants incohérents (HT > TTC)
SELECT id_vente, montant_ht, montant_ttc 
FROM dwh_mexora.fait_ventes 
WHERE montant_ht > montant_ttc;

-- Montants négatifs
SELECT id_vente, montant_ht, montant_ttc 
FROM dwh_mexora.fait_ventes 
WHERE montant_ht < 0 OR montant_ttc < 0;

-- 3.C. Vérifier les lignes parfaitement en double dans la table de faits
SELECT id_date, id_produit, id_client, id_region, id_livreur, statut_commande, COUNT(*) as nb_lignes_identiques
FROM dwh_mexora.fait_ventes
GROUP BY id_date, id_produit, id_client, id_region, id_livreur, statut_commande
HAVING COUNT(*) > 1;


-- --------------------------------------------------------------------
-- 4. MÉTRIQUES GLOBALES (POUR VALIDATION RAPIDE)
-- --------------------------------------------------------------------

SELECT 
    'dim_temps' AS table_name, COUNT(*) AS total_rows FROM dwh_mexora.dim_temps
UNION ALL
SELECT 
    'dim_produit', COUNT(*) FROM dwh_mexora.dim_produit
UNION ALL
SELECT 
    'dim_client', COUNT(*) FROM dwh_mexora.dim_client
UNION ALL
SELECT 
    'dim_region', COUNT(*) FROM dwh_mexora.dim_region
UNION ALL
SELECT 
    'dim_livreur', COUNT(*) FROM dwh_mexora.dim_livreur
UNION ALL
SELECT 
    'fait_ventes', COUNT(*) FROM dwh_mexora.fait_ventes;
