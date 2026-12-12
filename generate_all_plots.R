# Script R complet pour generer tous les graphiques du TP
# Optionnel : charger une bibliotheque locale si presente
if (dir.exists("R_lib")) {
  .libPaths(c("R_lib", .libPaths()))
}

library(ggplot2)
library(FactoMineR)
library(factoextra)
library(randomForest)
library(psych)
library(corrplot)
library(scales)

# Repertoire de sortie pour les graphiques (relatif a la racine du projet)
out_dir <- "plots"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# Chargement et nettoyage des donnees
df <- read.csv("iot_serre_agricole.csv", stringsAsFactors = TRUE)
clean_df <- na.omit(df)

quanti_cols <- c("temp_air", "humidite_air", "humidite_sol", "luminosite_lux", "co2_ppm", "ph_sol", "conso_kwh", "score_stress")
quanti_df <- clean_df[, quanti_cols]
datascaled <- scale(quanti_df)

cat("1. Generation des graphiques de correlations...\n")
png(file.path(out_dir, "01_correlations_corrplot.png"), width = 900, height = 800, res = 120)
corr_mat <- cor(quanti_df)
corrplot(corr_mat, method = "color", type = "upper", addCoef.col = "black", 
         tl.col = "black", tl.srt = 45, title = "Matrice de corrélation linéaire de Pearson", mar = c(0,0,2,0))
dev.off()

png(file.path(out_dir, "02_correlations_pairs_panels.png"), width = 1100, height = 1000, res = 120)
pairs.panels(quanti_df, hist.col = "#6baed6", ellipses = FALSE, main = "Matrice de dispersion, histogrammes et corrélations")
dev.off()

cat("2. Generation des 5 graphiques ggplot2 de l'Etape 4...\n")
# (a) temp_air seule (histogramme + densite)
p_a <- ggplot(clean_df, aes(x = temp_air)) +
  geom_histogram(aes(y = after_stat(density)), bins = 20, fill = "#3182bd", color = "white", alpha = 0.8) +
  geom_density(color = "#de2d26", linewidth = 1.2) +
  labs(title = "Étape 4 (a) : Distribution de temp_air", 
       subtitle = "Histogramme et courbe de densité estimée",
       x = "Température de l'air (°C)", y = "Densité") +
  theme_minimal(base_size = 13)
ggsave(file.path(out_dir, "03_ggplot_temp_air_density.png"), plot = p_a, width = 8, height = 6, dpi = 150)

# (b) etat_panne seul (diagramme en barres)
p_b <- ggplot(clean_df, aes(x = etat_panne, fill = etat_panne)) +
  geom_bar(alpha = 0.85, color = "black") +
  geom_text(stat = "count", aes(label = after_stat(count)), vjust = -0.5, fontface = "bold", size = 4.5) +
  scale_fill_brewer(palette = "Set2") +
  labs(title = "Étape 4 (b) : Fréquence des diagnostics d'état de panne", 
       x = "État de panne diagnostiqué", y = "Effectif (heures de mesure)") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "none", axis.text.x = element_text(angle = 25, hjust = 1))
ggsave(file.path(out_dir, "04_ggplot_etat_panne_bar.png"), plot = p_b, width = 8, height = 6, dpi = 150)

# (c) temp_air vs score_stress colore par etat_panne
p_c <- ggplot(clean_df, aes(x = temp_air, y = score_stress, color = etat_panne)) +
  geom_point(size = 3, alpha = 0.85) +
  geom_smooth(method = "lm", se = FALSE, color = "black", linetype = "dashed", linewidth = 0.8) +
  scale_color_brewer(palette = "Dark2") +
  labs(title = "Étape 4 (c) : Score de stress vs Température de l'air",
       subtitle = "Nuage de points coloré selon l'état de panne avec droite de régression",
       x = "Température de l'air (°C)", y = "Score de stress de la plante (0-100)", color = "État de panne") +
  theme_minimal(base_size = 13)
ggsave(file.path(out_dir, "05_ggplot_temp_vs_stress.png"), plot = p_c, width = 9, height = 6, dpi = 150)

# (d) boxplot de humidite_sol selon etat_panne
p_d <- ggplot(clean_df, aes(x = etat_panne, y = humidite_sol, fill = etat_panne)) +
  geom_boxplot(alpha = 0.8, outlier.colour = "red", outlier.size = 2.5) +
  geom_jitter(width = 0.15, alpha = 0.3, size = 1.5) +
  scale_fill_brewer(palette = "Set3") +
  labs(title = "Étape 4 (d) : Humidité du sol selon le type d'anomalie",
       x = "Diagnostic d'état", y = "Humidité du sol (%)") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "none", axis.text.x = element_text(angle = 25, hjust = 1))
ggsave(file.path(out_dir, "06_ggplot_boxplot_humidite_sol.png"), plot = p_d, width = 8, height = 6, dpi = 150)

# (e) barres empilees normalisees (position = 'fill') de zone_serre x etat_panne
p_e <- ggplot(clean_df, aes(x = zone_serre, fill = etat_panne)) +
  geom_bar(position = "fill", alpha = 0.9, color = "black") +
  scale_y_continuous(labels = scales::percent) +
  scale_fill_brewer(palette = "Spectral") +
  labs(title = "Étape 4 (e) : Proportion des états de panne par zone de serre",
       subtitle = "Barres empilées normalisées (position = 'fill')",
       x = "Zone de serre", y = "Pourcentage (%)", fill = "État de panne") +
  theme_minimal(base_size = 13)
ggsave(file.path(out_dir, "07_ggplot_zone_vs_panne_fill.png"), plot = p_e, width = 9, height = 6, dpi = 150)

cat("3. Generation des graphiques ACP (Etape 5)...\n")
res_pca <- PCA(quanti_df, scale.unit = TRUE, ncp = 4, graph = FALSE)

p_pca_scree <- fviz_eig(res_pca, addlabels = TRUE, ylim = c(0, 30), barfill = "#41b6c4", barcolor = "black") +
  labs(title = "Étape 5 : Éboulis des valeurs propres (Scree Plot)", x = "Dimensions", y = "% de variance expliquée") +
  theme_minimal(base_size = 13)
ggsave(file.path(out_dir, "08_pca_scree_plot.png"), plot = p_pca_scree, width = 8, height = 5, dpi = 150)

p_pca_var <- fviz_pca_var(res_pca, col.var = "cos2", gradient.cols = c("#00AFBB", "#E7B800", "#FC4E07"), repel = TRUE) +
  labs(title = "Étape 5 : Cercle des corrélations des variables (Axes 1 et 2)", color = "Qualité cos²") +
  theme_minimal(base_size = 13)
ggsave(file.path(out_dir, "09_pca_correlation_circle.png"), plot = p_pca_var, width = 8, height = 7, dpi = 150)

p_pca_ind <- fviz_pca_ind(res_pca, geom.ind = "point", col.ind = clean_df$etat_panne, 
                          palette = "Dark2", addEllipses = TRUE, ellipse.level = 0.95,
                          legend.title = "État de panne") +
  labs(title = "Étape 5 : Projection des individus et ellipses de confiance (Axes 1 et 2)") +
  theme_minimal(base_size = 13)
ggsave(file.path(out_dir, "10_pca_individuals_projection.png"), plot = p_pca_ind, width = 9, height = 7, dpi = 150)

cat("4. Generation du biplot AFC (Etape 6)...\n")
contingency_tab <- table(clean_df$zone_serre, clean_df$etat_panne)
res_ca <- CA(contingency_tab, graph = FALSE)

p_ca <- fviz_ca_biplot(res_ca, repel = TRUE, col.row = "#2b8cbe", col.col = "#e41a1c",
                       shape.row = 17, shape.col = 19) +
  labs(title = "Étape 6 : Carte factorielle de l'AFC (zone_serre × etat_panne)",
       subtitle = "Inertie cumulée des 2 premiers axes = 98.35 %") +
  theme_minimal(base_size = 13)
ggsave(file.path(out_dir, "11_afc_biplot.png"), plot = p_ca, width = 8, height = 6, dpi = 150)

cat("5. Generation des graphiques de Clustering (Etapes 8, 9, 10)...\n")
# Elbow K-Means
p_elbow <- fviz_nbclust(datascaled, kmeans, method = "wss") +
  geom_vline(xintercept = 4, linetype = "dashed", color = "red", linewidth = 1) +
  labs(title = "Étape 8 : Détermination du nombre optimal de clusters k (Méthode du coude)",
       subtitle = "Point d'inflexion identifié à k = 4", x = "Nombre de clusters k", y = "Inertie intra-classe totale (WSS)") +
  theme_minimal(base_size = 13)
ggsave(file.path(out_dir, "12_kmeans_elbow_wss.png"), plot = p_elbow, width = 8, height = 5, dpi = 150)

# K-Means clusters visualization
set.seed(2026)
km4 <- kmeans(datascaled, centers = 4, nstart = 25)
p_km_clust <- fviz_cluster(km4, data = datascaled, geom = "point", ellipse.type = "convex",
                           palette = "Set1", ggtheme = theme_minimal(base_size = 13)) +
  labs(title = "Étape 8 : Partitionnement K-Means (k = 4) sur les données standardisées")
ggsave(file.path(out_dir, "13_kmeans_clusters_viz.png"), plot = p_km_clust, width = 9, height = 7, dpi = 150)

# CAH Dendrogram
d_euc <- dist(datascaled, method = "euclidean")
hc <- hclust(d_euc, method = "ward.D2")
p_dend <- fviz_dend(hc, k = 4, k_colors = c("#2ca02c", "#1f77b4", "#ff7f0e", "#d62728"),
                    show_labels = FALSE, rect = TRUE, rect_border = "gray30", rect_fill = TRUE,
                    main = "Étape 9 : Dendrogramme de la CAH (Distance euclidienne, Ward.D2, k = 4)") +
  theme_minimal(base_size = 13)
ggsave(file.path(out_dir, "14_cah_dendrogram_ward.png"), plot = p_dend, width = 9, height = 6, dpi = 150)

# HCPC 3D Dendrogram / Factor Map
res_hcpc <- HCPC(res_pca, nb.clust = 4, graph = FALSE)
png(file.path(out_dir, "15_hcpc_3d_map.png"), width = 900, height = 750, res = 120)
plot(res_hcpc, choice = "3D.map", title = "Étape 10 : Dendrogramme 3D et carte factorielle HCPC")
dev.off()

cat("6. Generation des graphiques Random Forest (Etapes 11 et 12)...\n")
set.seed(2026)
train_idx <- sample(1:nrow(clean_df), size = round(0.75 * nrow(clean_df)))
train_df  <- clean_df[train_idx, ]
test_df   <- clean_df[-train_idx, ]

# Classification
rf_clf <- randomForest(etat_panne ~ temp_air + humidite_air + humidite_sol + 
                         luminosite_lux + co2_ppm + ph_sol + conso_kwh + score_stress,
                       data = train_df, ntree = 300, importance = TRUE)
pred_clf <- predict(rf_clf, test_df)
conf_mat <- table(Reel = test_df$etat_panne, Predit = pred_clf)

# Heatmap Matrice de Confusion
conf_df <- as.data.frame(conf_mat)
p_conf <- ggplot(conf_df, aes(x = Predit, y = Reel, fill = Freq)) +
  geom_tile(color = "white", linewidth = 1) +
  geom_text(aes(label = Freq), fontface = "bold", size = 6, color = ifelse(conf_df$Freq > 8, "white", "black")) +
  scale_fill_gradient(low = "#f7fbff", high = "#084594") +
  labs(title = "Étape 11 : Matrice de confusion Random Forest (Jeu de test N = 43)",
       subtitle = paste0("Accuracy globale = ", round(sum(diag(conf_mat)) / sum(conf_mat) * 100, 1), " %"),
       x = "Diagnostic Prédit", y = "Diagnostic Réel") +
  theme_minimal(base_size = 13) +
  theme(axis.text.x = element_text(angle = 25, hjust = 1))
ggsave(file.path(out_dir, "16_randomforest_confusion_matrix.png"), plot = p_conf, width = 8, height = 6.5, dpi = 150)

# Regression
rf_reg <- randomForest(score_stress ~ temp_air + humidite_air + humidite_sol + 
                         luminosite_lux + co2_ppm + ph_sol + conso_kwh + etat_panne,
                       data = train_df, ntree = 300, importance = TRUE)

# Importance des variables comparee
png(file.path(out_dir, "17_variable_importance_rf.png"), width = 1000, height = 550, res = 120)
par(mfrow = c(1, 2), mar = c(4.5, 7, 3, 1))
varImpPlot(rf_clf, type = 1, main = "Importance : etat_panne (Clf)", pch = 19, col = "#08519c")
varImpPlot(rf_reg, type = 1, main = "Importance : score_stress (Reg)", pch = 19, col = "#a50f15")
dev.off()

cat("TOUS LES GRAPHIQUES ONT ETE GENERES AVEC SUCCES DANS :\n", out_dir, "\n")
