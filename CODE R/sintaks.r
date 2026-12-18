# ANALISIS SDG 10: GINI RATIO PROVINSI (VERSI SIMPEL)

library(readxl)
library(dplyr)
library(ggplot2)
library(ggrepel)
library(sf)
library(geodata)
library(car)      # vif()
library(lmtest)   # bptest(), resettest()

alpha <- 0.05
file_data  <- "C:/Users/Advan/Downloads/Data_Gabungan_Gini (1).xlsx"
folder_out <- "output_SDG10"
dir.create(folder_out, showWarnings = FALSE)


# 2-3 DATA: BACA, VALIDASI, TRANSFORMASI
data <- read_excel(file_data)
names(data) <- c("provinsi", "gini", "pdrb", "tpt", "kepadatan")
data$provinsi <- trimws(as.character(data$provinsi))
data[-1] <- lapply(data[-1], as.numeric)

colSums(is.na(data))            # missing value
sum(duplicated(data$provinsi))  # provinsi duplikat
summary(data)

# Log untuk PDRB dan kepadatan (rentang sangat lebar)
data$ln_pdrb      <- log(data$pdrb)
data$ln_kepadatan <- log(data$kepadatan)
write.csv(data, file.path(folder_out, "data_bersih.csv"), row.names = FALSE)

# Peta GADM dan penyamaan nama provinsi
peta <- st_as_sf(gadm("IDN", level = 1, path = tempdir()))
nama_beda <- c(
  "North Sumatra" = "Sumatera Utara", "West Sumatra" = "Sumatera Barat",
  "South Sumatra" = "Sumatera Selatan",
  "Bangka-Belitung Islands" = "Kepulauan Bangka Belitung",
  "Bangka Belitung" = "Kepulauan Bangka Belitung",
  "Riau Islands" = "Kepulauan Riau",
  "Jakarta" = "DKI Jakarta", "Jakarta Raya" = "DKI Jakarta",
  "West Java" = "Jawa Barat", "Central Java" = "Jawa Tengah",
  "East Java" = "Jawa Timur",
  "Yogyakarta" = "DI Yogyakarta",
  "Special Region of Yogyakarta" = "DI Yogyakarta",
  "West Nusa Tenggara" = "Nusa Tenggara Barat",
  "East Nusa Tenggara" = "Nusa Tenggara Timur",
  "West Kalimantan" = "Kalimantan Barat", "Central Kalimantan" = "Kalimantan Tengah",
  "South Kalimantan" = "Kalimantan Selatan", "East Kalimantan" = "Kalimantan Timur",
  "North Kalimantan" = "Kalimantan Utara",
  "North Sulawesi" = "Sulawesi Utara", "Central Sulawesi" = "Sulawesi Tengah",
  "South Sulawesi" = "Sulawesi Selatan", "Southeast Sulawesi" = "Sulawesi Tenggara",
  "West Sulawesi" = "Sulawesi Barat",
  "North Maluku" = "Maluku Utara",
  "West Papua" = "Papua Barat", "Southwest Papua" = "Papua Barat Daya",
  "South Papua" = "Papua Selatan", "Central Papua" = "Papua Tengah",
  "Highland Papua" = "Papua Pegunungan", "Papua Highlands" = "Papua Pegunungan"
)
peta$provinsi <- ifelse(peta$NAME_1 %in% names(nama_beda),
                        nama_beda[peta$NAME_1], peta$NAME_1)
peta_data <- left_join(peta, data, by = "provinsi")
cat("Provinsi di data yang tidak ada di peta:\n")
print(setdiff(data$provinsi, peta$provinsi))


# 4 EKSPLORASI DAN VISUALISASI
cat("\nGini tertinggi:\n")
print(head(arrange(data, desc(gini))[, c("provinsi", "gini")], 5))
cat("\nGini terendah:\n")
print(head(arrange(data, gini)[, c("provinsi", "gini")], 5))

simpan <- function(grafik, nama, w, h) {
  print(grafik)
  ggsave(file.path(folder_out, nama), grafik, width = w, height = h, dpi = 300,
         bg = "white")
}
sumber <- "Sumber: BPS; Kelompok 4"

# Peta Gini
simpan(
  ggplot(peta_data) +
    geom_sf(aes(fill = gini), color = "white") +
    scale_fill_viridis_c(option = "C", direction = -1, na.value = "grey85",
                         name = "Gini Ratio") +
    labs(title = "Persebaran Gini Ratio Menurut Provinsi di Indonesia",
         caption = paste0(sumber, "; Peta: GADM")) +
    theme_void(),
  "01_peta_gini.png", 10, 7)

# Diagram batang peringkat
data_bar <- arrange(data, gini)
data_bar$provinsi <- factor(data_bar$provinsi, levels = data_bar$provinsi)
simpan(
  ggplot(data_bar, aes(provinsi, gini, fill = gini)) +
    geom_col() + coord_flip() +
    scale_fill_viridis_c(option = "C", direction = -1, guide = "none") +
    labs(title = "Peringkat Gini Ratio di 38 Provinsi", x = NULL,
         y = "Gini Ratio", caption = sumber) +
    theme_minimal(),
  "02_batang_gini.png", 8, 10)

# Scatter plot X vs Gini
scatter <- function(x, judul, xlab, warna, log_x = FALSE) {
  g <- ggplot(data, aes(.data[[x]], gini)) +
    geom_smooth(method = "lm", formula = y ~ x, color = "firebrick") +
    geom_point(color = warna, size = 3) +
    geom_text_repel(aes(label = provinsi), size = 3, max.overlaps = Inf) +
    labs(title = judul, x = xlab, y = "Gini Ratio", caption = sumber) +
    theme_minimal()
  if (log_x) g <- g + scale_x_log10()
  g
}
simpan(scatter("pdrb", "Hubungan PDRB Per Kapita dengan Gini Ratio",
               "PDRB per kapita (Rp; skala log)", "darkgreen", TRUE),
       "03a_scatter_pdrb_gini.png", 12, 8)
simpan(scatter("tpt", "Hubungan TPT dengan Gini Ratio",
               "TPT Agustus (%)", "tomato"),
       "03b_scatter_tpt_gini.png", 12, 8)
simpan(scatter("kepadatan", "Hubungan Kepadatan Penduduk dan Gini Ratio",
               "Kepadatan (jiwa/km2; skala log)", "steelblue", TRUE),
       "03c_scatter_kepadatan_gini.png", 12, 8)

# Heatmap korelasi
korelasi <- as.data.frame(as.table(
  cor(data[, c("gini", "pdrb", "tpt", "kepadatan")])))
names(korelasi) <- c("var_x", "var_y", "r")
simpan(
  ggplot(korelasi, aes(var_x, var_y, fill = r)) +
    geom_tile(color = "white") +
    geom_text(aes(label = round(r, 2))) +
    scale_fill_gradient2(low = "#2166AC", mid = "white", high = "#B2182B",
                         limits = c(-1, 1), name = "Korelasi") +
    labs(title = "Heatmap Korelasi Pearson", x = NULL, y = NULL,
         caption = sumber) +
    coord_equal() + theme_minimal(),
  "04_heatmap_korelasi.png", 7, 6)


# 5 KORELASI PEARSON
# Normalitas (skala asli dan log)
for (v in c("gini", "pdrb", "tpt", "kepadatan", "ln_pdrb", "ln_kepadatan")) {
  cat("Shapiro-Wilk", v, ": p =", shapiro.test(data[[v]])$p.value, "\n")
}

# Fungsi: uji Pearson untuk beberapa pasangan variabel
uji_pearson <- function(a, b, d = data) {
  hasil <- lapply(seq_along(a), function(i)
    cor.test(d[[a[i]]], d[[b[i]]], method = "pearson"))
  tabel <- data.frame(
    pasangan = paste(a, "-", b),
    r        = sapply(hasil, function(h) unname(h$estimate)),
    p_value  = sapply(hasil, function(h) h$p.value)
  )
  tabel$kekuatan <- cut(abs(tabel$r), c(0, .2, .4, .6, .8, 1),
                        c("sangat lemah", "lemah", "sedang", "kuat",
                          "sangat kuat"), include.lowest = TRUE)
  tabel$signifikan <- ifelse(tabel$p_value < alpha, "Ya", "Tidak")
  tabel
}

x_var <- c("pdrb", "ln_pdrb", "tpt", "kepadatan", "ln_kepadatan")

# Gini vs setiap X
pearson_gini <- uji_pearson(rep("gini", 5), x_var)
print(pearson_gini, digits = 3)
write.csv(pearson_gini, file.path(folder_out, "hasil_korelasi_pearson.csv"),
          row.names = FALSE)

# Antar-X (cek multikolinearitas awal)
pearson_x <- uji_pearson(c("pdrb", "pdrb", "tpt"),
                         c("tpt", "kepadatan", "kepadatan"))
print(pearson_x, digits = 3)
write.csv(pearson_x, file.path(folder_out, "hasil_korelasi_antar_x.csv"),
          row.names = FALSE)

# Pencilan (aturan 1,5 x IQR)
for (v in c("gini", "pdrb", "tpt", "kepadatan")) {
  batas <- quantile(data[[v]], c(.25, .75)) + c(-1, 1) * 1.5 * IQR(data[[v]])
  cat("Pencilan", v, ":",
      data$provinsi[data[[v]] < batas[1] | data[[v]] > batas[2]], "\n")
}

# Sensitivitas: tanpa DKI Jakarta
cat("\nKorelasi tanpa DKI Jakarta:\n")
print(uji_pearson(rep("gini", 5), x_var,
                  d = subset(data, provinsi != "DKI Jakarta")), digits = 3)


# 6 REGRESI LINEAR BERGANDA
# Gini = b0 + b1*ln(PDRB) + b2*TPT + b3*ln(Kepadatan)
model <- lm(gini ~ ln_pdrb + tpt + ln_kepadatan, data = data)
print(summary(model))   # koefisien, uji t, uji F, R-squared
confint(model)


# 7 ASUMSI REGRESI LINEAR BERGANDA
shapiro.test(residuals(model))   # normalitas residual
bptest(model)                    # heteroskedastisitas
vif(model)                       # multikolinearitas (VIF < 5)

cooks <- cooks.distance(model)   # pengamatan berpengaruh (> 4/n)
data.frame(provinsi = data$provinsi, cooks_d = cooks)[cooks > 4 / nrow(data), ]


# 8 REGRESI LINEAR SEDERHANA (RLS): UJI DAN ASUMSI
daftar_rls <- list(
  pdrb         = lm(gini ~ pdrb,         data = data),
  tpt          = lm(gini ~ tpt,          data = data),
  kepadatan    = lm(gini ~ kepadatan,    data = data),
  ln_pdrb      = lm(gini ~ ln_pdrb,      data = data),
  ln_kepadatan = lm(gini ~ ln_kepadatan, data = data)
)
batas_cook <- 4 / nrow(data)

hasil_rls <- do.call(rbind, lapply(names(daftar_rls), function(nama) {
  m <- daftar_rls[[nama]]
  s <- summary(m)
  f <- s$fstatistic

  cat("\n########## Gini ~", nama, "##########\n")
  # Uji RLS: uji t, uji F, R-squared, selang kepercayaan
  print(s)
  print(confint(m))

  # Uji asumsi
  reset <- resettest(m, power = 2:3, type = "fitted")  # linearitas
  sw    <- shapiro.test(residuals(m))                   # normalitas residual
  bp    <- bptest(m)                                    # homoskedastisitas
  print(reset); print(sw); print(bp)

  cooks_m <- cooks.distance(m)
  pencilan <- abs(rstudent(m)) > 2
  cat("Pencilan (|stud. residual| > 2):", data$provinsi[pencilan], "\n")
  cat("Berpengaruh (Cook's D >", round(batas_cook, 4), "):",
      data$provinsi[cooks_m > batas_cook], "\n")

  data.frame(
    model         = nama,
    b1            = coef(m)[2],
    p_uji_t       = s$coefficients[2, 4],
    p_uji_F       = pf(f[1], f[2], f[3], lower.tail = FALSE),
    r_squared     = s$r.squared,
    adj_r_squared = s$adj.r.squared,
    p_reset       = reset$p.value,
    p_shapiro     = sw$p.value,
    p_bp          = bp$p.value,
    n_pencilan    = sum(pencilan),
    n_berpengaruh = sum(cooks_m > batas_cook),
    row.names     = NULL
  )
}))

hasil_rls$signifikan <- ifelse(hasil_rls$p_uji_t < alpha, "Ya", "Tidak")
cat("\n===== RINGKASAN RLS: UJI DAN ASUMSI =====\n")
print(hasil_rls, digits = 4, row.names = FALSE)
write.csv(hasil_rls, file.path(folder_out, "hasil_rls.csv"), row.names = FALSE)


# 9 PETA CHOROPLETH 38 PROVINSI (FILE SHP)
# File .shp harus satu folder dengan .shx, .dbf, dan .prj yang bernama sama.
lokasi_shp         <- "C:/Users/Advan/Downloads/SHP/provinsi_38.shp"
kolom_provinsi     <- "PROVINSI"
sumber_shp         <- "denyherianto, GitHub (CC BY 4.0), dikonversi ke SHP"
gabung_baris_ganda <- FALSE   # TRUE hanya jika 1 provinsi terpecah > 1 baris
koreksi_nama_shp   <- c()     # bila perlu: "Nama di SHP" = "Nama di Excel"

# Menyamakan penulisan nama provinsi (huruf besar, tanpa spasi/tanda baca)
kunci_provinsi <- function(x) {
  bersih <- function(z) {
    z <- gsub("[^A-Z]", "", toupper(trimws(as.character(z))))
    sub("^(PROVINSI|PROPINSI|PROV)", "", z)
  }
  alias <- c(
    nama_beda,
    "Daerah Khusus Ibukota Jakarta" = "DKI Jakarta",
    "Daerah Khusus Jakarta" = "DKI Jakarta",
    "DK Jakarta" = "DKI Jakarta",
    "Daerah Istimewa Yogyakarta" = "DI Yogyakarta",
    "D.I. Yogyakarta" = "DI Yogyakarta",
    "DIY" = "DI Yogyakarta",
    "Nanggroe Aceh Darussalam" = "Aceh",
    "DI Aceh" = "Aceh",
    "Kep. Bangka Belitung" = "Kepulauan Bangka Belitung",
    "Kep. Riau" = "Kepulauan Riau",
    "NTB" = "Nusa Tenggara Barat",
    "NTT" = "Nusa Tenggara Timur",
    "Irian Jaya Barat" = "Papua Barat",
    koreksi_nama_shp
  )
  peta_alias <- setNames(bersih(alias), bersih(names(alias)))
  k <- bersih(x)
  ganti <- k %in% names(peta_alias)
  k[ganti] <- peta_alias[k[ganti]]
  k
}

buat_peta_38 <- function() {
  henti <- function(pesan) {
    cat("\n[Peta SHP dilewati]", pesan, "\n")
    invisible(NULL)
  }

  # Baca SHP
  if (!file.exists(lokasi_shp)) return(henti("Isi `lokasi_shp` dengan lokasi file .shp."))
  shp <- st_read(lokasi_shp, quiet = TRUE)
  cat("\nKolom atribut pada SHP:", names(shp), "\n")
  if (!kolom_provinsi %in% names(shp))
    return(henti("Isi `kolom_provinsi` dengan nama kolom provinsi pada SHP."))

  shp <- st_make_valid(shp)
  shp$nama_shp <- as.character(shp[[kolom_provinsi]])
  shp$kunci    <- kunci_provinsi(shp$nama_shp)
  if (any(is.na(shp$nama_shp) | shp$kunci %in% c("", NA)))
    return(henti("Ada poligon tanpa nama provinsi."))

  # Provinsi ganda pada SHP
  ganda <- unique(shp$nama_shp[duplicated(shp$kunci)])
  if (length(ganda) > 0) {
    cat("Provinsi yang muncul lebih dari sekali:", ganda, "\n")
    if (!gabung_baris_ganda)
      return(henti("Jika hanya pecahan pulau, set gabung_baris_ganda <- TRUE."))
    shp <- shp %>% group_by(kunci) %>%
      summarise(nama_shp = first(nama_shp), .groups = "drop")
  }

  # Gabung dengan data Gini
  data_gabung <- data[, c("provinsi", "gini")]
  data_gabung$kunci <- kunci_provinsi(data_gabung$provinsi)
  peta_38 <- left_join(shp, data_gabung, by = "kunci")

  cocok <- data_gabung$kunci %in% shp$kunci
  cat("\nProvinsi di data yang TIDAK ada di SHP:", data_gabung$provinsi[!cocok], "\n")
  cat("Nama di SHP yang TIDAK ada di data:",
      shp$nama_shp[!shp$kunci %in% data_gabung$kunci], "\n")

  # Peta hanya dibuat jika ke-38 provinsi lengkap
  if (!(nrow(shp) == 38 && nrow(data_gabung) == 38 && all(cocok) &&
        !anyNA(peta_38$gini)))
    return(henti("Belum lengkap 38 provinsi. Periksa daftar di atas."))

  grafik <- ggplot(peta_38) +
    geom_sf(aes(fill = gini), color = "grey30", linewidth = 0.1) +
    scale_fill_viridis_c(option = "C", direction = -1, name = "Gini Ratio") +
    labs(title = "Persebaran Gini Ratio di 38 Provinsi Indonesia",
         subtitle = "Warna lebih gelap menunjukkan Gini Ratio lebih tinggi",
         caption = paste0("Sumber data: BPS; Batas wilayah: ", sumber_shp,
                          "; Kelompok 4")) +
    theme_void() +
    theme(legend.position = "bottom", legend.key.width = unit(1.5, "cm"),
          plot.title = element_text(face = "bold"))
  simpan(grafik, "01b_peta_gini_38_provinsi.png", 12, 6.5)
  cat("\nPeta 38 provinsi tersimpan.\n")
  invisible(peta_38)
}

peta_38_provinsi <- buat_peta_38()


# 10 SELESAI
list.files(folder_out)
cat("\nSelesai. Hasil tersimpan di folder:", folder_out, "\n")
