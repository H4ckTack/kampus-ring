# Kampüs Ring — NÖHÜ Merkez Yerleşke

**Niğde Ömer Halisdemir Üniversitesi (NÖHÜ) Merkez Yerleşkesi** için geliştirilen, simülasyon tabanlı kampüs içi otobüs takip mobil uygulaması.

> **Durum:** Aşama 1 — Kapsam, fonksiyonel gereksinimler (`FG1–FG13`), gerçek krokiye dayalı 6 ekran taslağı ve gezinme diyagramı hazır. Flutter kaynak kodu geliştirme aşamasına (Faz 0) geçiliyor.

---

## 1. Projenin Adı
**Kampüs Ring** (Niğde Ömer Halisdemir Üniversitesi Merkez Yerleşke Kampüs İçi Otobüs Takip Uygulaması)

## 2. Projenin Amacı ve Kısa Açıklaması
NÖHÜ Merkez Yerleşkesi'nde **Kampüse Giriş (Yeşil Hat)** ve **Kampüsten Çıkış (Bordo Hat)** güzergâhlarında çalışan otobüslerin duraklarını, simüle edilmiş anlık konumlarını, her durağa **en yakın ve diğer tüm aktif otobüslerin tahmini varış sürelerini**, **anlık doluluk oranlarını**, **giriş/çıkış yön analizini** ve **Eğitim Fakültesi kart para yükleme noktasını** tek bir mobil arayüzde sunmaktır.

## 3. Grup Adı ve Grup Üyeleri

**Grup Adı:** `EZ`

| Üye | Öğrenci No | GitHub Hesabı | Branch | Sorumlu Olduğu Ekranlar & Bileşenler |
| --- | --- | --- | --- | --- |
| **Zekeriya Hekimhan** | `242601032` | [@H4ckTack](https://github.com/H4ckTack) | `feat/zekeriya-harita-analiz` | Ana Harita, Giriş/Çıkış Analizi & Dolum, Durak Detay, `CampusMapWidget`, REST API & `BusSimulationProvider` |
| **Ertuğrul Sarı** | `240508026` | [@Rainbow23ss](https://github.com/Rainbow23ss) | `feat/ertugrul-duraklar-favoriler` | Duraklar & Arama, Favoriler & Notlar, Ayarlar & Duyurular, `StopListCard`, SQLite & `SharedPreferences` |

*Testler, hata düzeltme, Pull Request incelemesi ve dokümantasyon her iki grup üyesinin ortak sorumluluğundadır.*

## 4. Uygulamanın Temel Özellikleri

### Gerçek NÖHÜ Merkez Yerleşke Durakları (16 Durak Noktası)

**Yeşil Hat — Kampüse Giriş (`Giriş → Dolmuş Ana Merkez`):**
- `G-01` Kampüs Giriş Durağı (Nizamiye)
- `G-02` Mühendislik (Giriş) Durağı
- `G-03` Diş Hekimliği (Giriş) Durağı
- `G-04` Külçek Durağı
- `G-05` Spor Salonu Durağı
- `G-06` Kız Yurdu Giriş Durağı
- `M-00` **Dolmuş Ana Merkez (Hareket Merkezi)** *(Yeşil sonu / Bordo başlangıcı)*

**Bordo Hat — Kampüsten Çıkış (`Dolmuş Ana Merkez → Çıkış`):**
- `C-01` Kız Yurdu 2. Durak
- `C-02` Kız Yurdu 1. Durak
- `C-03` Merkez Yemekhane & Çarşı Durağı *(kız yurdundan sonraki ilk durak)*
- `C-04` Merkez Kütüphane & Fen-Edebiyat Durağı *(kız yurdundan sonraki 2. durak)*
- `C-05` **Eğitim Fakültesi Durağı (Kart Dolum Noktası)** *(tek fiziksel kart para yükleme noktası)*
- `C-06` Laboratuvar Durağı
- `C-07` Diş Hekimliği Durağı
- `C-08` Mühendislik Fakültesi Durağı
- `C-09` Kampüs Çıkış Durağı

### Öne Çıkan İşlevler (`FG1` – `FG13`)
- **En Yakın ve Diğer Tüm Otobüslerin Varış Tahmini:** Her durakta en yakın araç vurgulu, diğer tüm aktif otobüsler sıralı dakika listesiyle gösterilir.
- **Doluluk Oranı Göstergesi:** Yüzde (%) ve renk kodu (`%0–40` Rahat / Yeşil, `%41–75` Orta / Turuncu, `%76–100` Yoğun / Kırmızı).
- **Kampüse Giren & Çıkan Otobüs Analizi (`FG12`):** 3. sekmede yön bazlı aktif araç sayısı, kapılara en yakın/sonraki araç dakikaları, ortalama doluluk ve pik saat bekleme önerisi.
- **GPS Konum İzni & En Yakın Durak Analizi (`FG13`):** Kullanıcıdan GPS konum izni (`geolocator`) alınarak en yakın kampüs durağı otomatik bulunur, yürüyüş mesafesi hesaplanır ve o durağın otobüs/doluluk analizi öne çıkarılır (izin verilmezse manuel seçim çalışır).
- **Kart Para Yükleme Noktası:** Tek fiziksel nokta olan **Eğitim Fakültesi (`C-05`)** haritada mor `TL` piniyle gösterilir; çevrimiçi alternatif olarak **Kentkart Mobil** bilgisi sunulur.
- **Arama, Filtreleme & Favoriler:** Giriş/Çıkış/Dolum filtreleri, favori duraklar ve form doğrulamalı kişisel zamanlama notları (SQLite kalıcılığı).
- **Hava Durumu, Tema & Duyurular:** Open-Meteo anlık hava durumu, Açık/Koyu tema & simülasyon hızı (`1x / 2x`, SharedPreferences) ve kampüs ulaşım duyuruları.

### Aşama 1 Ekran Taslakları & Gezinme Diyagramı (`docs/taslaklar/`)
- `ekran_1_ana_harita.png` — Ana Ekran (Yeşil Giriş / Bordo Çıkış Haritası)
- `ekran_2_duraklar_arama.png` — Duraklar & Arama / Yön Filtreleme
- `ekran_3_durak_detay.png` — Durak Detay & Tüm Otobüs Tahminleri
- `ekran_4_giris_cikis_analiz.png` — Giriş / Çıkış Analizi & Eğitim Dolum Noktası
- `ekran_5_favoriler.png` — Favorilerim & Zamanlama Notları
- `ekran_6_ayarlar_duyurular.png` — Ayarlar & Ulaşım Duyuruları
- `gezinme_diyagrami.png` — Ekranlar Arası Gezinme (Navigation) Diyagramı

## 5. Kullanılması Planlanan Teknolojiler
- **Çatı ve Dil:** Flutter 3.47.5 & Dart, Material Design 3
- **Durum Yönetimi:** `provider`
- **Ağ İletişimi & REST API:** `http`, MockAPI.io / Supabase REST + **Open-Meteo API**
- **Yerel Veri Depolama:** `sqflite` + `path` (SQLite) ve `shared_preferences`
- **Harita Katmanı:** `flutter_map` + `latlong2` (gerçekçi OpenStreetMap kampüs haritası + şematik kroki görünümü)
- **Konum Servisi:** `geolocator` (GPS konum izni ve en yakın durak mesafe analizi)
- **Yardımcı Paketler:** `intl` (Türkçe tarih/saat biçimlendirme)

## 6. Kurulum ve Çalıştırma Adımları

```bash
# 1. Depoyu klonlayın
git clone https://github.com/H4ckTack/kampus-ring.git
cd kampus-ring

# 2. (Flutter kaynak kodu eklendikten sonra) paketleri yükleyin
flutter pub get

# 3. Bağlı cihaz veya emülatörde çalıştırın
flutter run
```

---

### Kaynak ve Yapay Zeka Kullanım Beyanı
Proje geliştirme ve dokümantasyon sürecinde kullanılan tüm kaynak ve yapay zeka araçları şeffaflık ilkesiyle aşağıda belirtilmiştir:
- **Google Antigravity (Gemini — Zekeriya Hekimhan):** Kapsam planlaması, gereksinim ifadeleri, ekran taslakları/gezinme diyagramı, doküman şablonu, Faz 0 proje iskeleti, OpenStreetMap kampüs haritası (`flutter_map`), durak detay ve giriş/çıkış analiz ekranlarının kodlanmasında destek.
- **Anthropic Claude Code (Ertuğrul Sarı):** Duraklar & Arama, Favoriler & Zamanlama Notları, Ayarlar & Duyurular ekranları ile `StopListCard`, `DolumInfoCard` ve `EmptyStateWidget` bileşenlerinin kodlanmasında destek (GitHub commit geçmişinde `Co-Authored-By` olarak kayıtlı).
- **OpenStreetMap & Flutter Resmi Dokümantasyonu:** NÖHÜ Merkez Yerleşkesi gerçek kampüs yol geometrisi, Kız Yurtları / Dolmuş Ana Merkez güzergâhı ve Material 3 widget dokümantasyonu.

*Yapay zeka araçlarıyla oluşturulan tüm kod ve doküman bölümleri grup üyeleri tarafından incelenmiş, yerel ortamda çalıştırılarak test edilmiş ve çalışma mantığı anlaşılmıştır.*
