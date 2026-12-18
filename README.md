# VISDAT-kel-4
## Deskripsi Proyek

Proyek ini merupakan tugas akhir mata kuliah Visualisasi Data dan Informasi, Program Studi Statistika, Fakultas Matematika dan Ilmu Pengetahuan Alam, Universitas Jenderal Soedirman. Tujuan dari proyek ini adalah memvisualisasikan dan menganalisis tingkat ketimpangan pengeluaran (Gini Ratio) antarprovinsi di Indonesia (38 provinsi) berdasarkan Produk Domestik Regional Bruto (PDRB) per kapita, Tingkat Pengangguran Terbuka (TPT), dan kepadatan penduduk. Seluruh proses pengolahan data, visualisasi (peta choropleth, diagram batang, scatter plot, dan heatmap korelasi), serta analisis statistik (statistika deskriptif, korelasi Pearson, regresi linear sederhana, dan uji asumsi) dilakukan menggunakan bahasa pemrograman R dengan data sekunder dari Badan Pusat Statistik (BPS).

## Tujuan SDGs yang Dipilih

Proyek ini berfokus pada SDGs Tujuan ke-10: Berkurangnya Kesenjangan (Reduced Inequalities). Tujuan ini menekankan pentingnya mengurangi ketimpangan di dalam suatu negara maupun antarnegara, baik dari aspek ekonomi, sosial, maupun kesempatan memperoleh akses terhadap sumber daya dan pelayanan publik. Melalui analisis Gini Ratio pada 38 provinsi di Indonesia, proyek ini diharapkan dapat memberikan gambaran kondisi pemerataan ekonomi sebagai bahan evaluasi pencapaian SDGs 10.

## Anggota Kelompok

1. Sabrina Nastiti Aulia Kinasih (K1D025024)
2. Syahsiya Kamila (K1D025025)
3. Fachri Rafa Khaerulloh (K1D025030)
4. Lanang Tegar Harsono (K1D025040)
5. Azka Aulia Haris (K1D025102)

## Struktur Repository

```
VISDAT-kel-4/
│
├── CODE R/
│   └── sintaks.r
│
├── DATASET/
│   └── Dataset gini.xlsx
│
├── LAPORAN/
│   └── LAPORAN PROJECT AKHIR VISDAT KELOMPOK 4.pdf
│
├── POSTER/
│   └── Poster (1).png
│
├── PRESENTATION/
│   └── Visdat kelompok 4.pdf 
│
└── README.md
```

* `CODE R/`: berisi kode/sintaks bahasa pemrograman R untuk pengolahan data, visualisasi, dan analisis statistik.
* `DATASET/`: berisi dataset sekunder dari BPS yang mencakup 38 provinsi di Indonesia (variabel Y: Gini Ratio, serta variabel X: PDRB per kapita, TPT, dan Kepadatan Penduduk).
* `LAPORAN/`: berisi dokumen laporan akhir proyek analisis dan visualisasi data.
* `POSTER/`: berisi file poster infografis yang merangkum temuan utama proyek.
* `PRESENTATION/`: berisi file presentasi proyek dalam format PDF.
* `README.md`: berisi informasi umum proyek, struktur repositori, dan petunjuk menjalankan kode R.

## Petunjuk Menjalankan Kode R
Untuk menjalankan sintaks R pada proyek ini, ikuti langkah-langkah berikut:
# 1. Unduh atau Clone Repository GitHub
- Kunjungi repository GitHub: https://github.com/azkauliahrs/VISDAT-kel-4
- Klik tombol Code → Download ZIP, lalu ekstrak di laptop/komputer (atau gunakan perintah git clone https://github.com/azkauliahrs/VISDAT-kel-4.git).

# 2. Buka File di RStudio
- Pastikan R dan RStudio sudah terinstal di laptop/komputer.
- Buka file sintaks R yang ada di dalam folder CODE R/ melalui menu File → Open File... di RStudio.

# 3. Install Package yang Diperlukan
Pastikan seluruh package R yang digunakan sudah terinstal. Jika belum, jalankan perintah berikut pada Console RStudio:
install.packages(c("readxl", "dplyr", "ggplot2", "ggrepel", "sf", "geodata", "car", "lmtest"))

# 4. Sesuaikan Lokasi (Path) Dataset 
- Pastikan file dataset Excel dari folder DATASET/ sudah tersimpan di direktori kerja (working directory) laptop/komputer pribadi.
- Sesuaikan path pembacaan file di dalam sintaks R agar mengarah ke lokasi penyimpanan file tersebut.

# 5. Jalankan Sintaks
- Jalankan seluruh baris kode secara berurutan dengan memblok semua kode lalu menekan Ctrl + Enter (Windows) atau Cmd + Enter (Mac), atau klik tombol Source / Run di kanan atas editor RStudio.
- Pastikan tidak terdapat error selama proses eksekusi hingga seluruh output visualisasi (peta choropleth, diagram batang, scatter plot, heatmap) dan hasil uji statistik muncul.
