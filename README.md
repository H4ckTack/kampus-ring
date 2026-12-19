# Kampüs Ring — NÖHÜ Merkez Yerleşke

**Niğde Ömer Halisdemir Üniversitesi (NÖHÜ) Merkez Yerleşkesi (Bor Yolu 7. km)** için geliştirilen, simülasyon tabanlı kampüs içi otobüs takip mobil uygulaması.

> **Durum:** Aşama 1 — Kapsam, fonksiyonel gereksinimler, arayüz taslakları ve gezinme diyagramı hazır. Flutter kaynak kodu geliştirme aşamasına geçilmek üzeredir.

---

## 1. Projenin Adı
**Kampüs Ring** (Niğde Ömer Halisdemir Üniversitesi Merkez Yerleşke Kampüs İçi Otobüs Takip Uygulaması)

## 2. Projenin Amacı ve Kısa Açıklaması
Geniş bir alana yayılmış olan NÖHÜ Merkez Yerleşkesi içerisinde öğrencilerin ve personelin otobüs duraklarını, otobüslerin simüle edilmiş anlık konumlarını, duraklara **en yakın ve diğer tüm aktif otobüslerin tahmini varış sürelerini**, **anlık doluluk oranlarını**, **kampüse giren / kampüsten çıkan otobüs analizini** ve **kart/bilet bakiye yükleme noktalarını** tek bir mobil arayüzde görmelerini sağlamaktır.

Uygulama yalnızca NÖHÜ Merkez Yerleşke kapsamındadır ve statik bir saat tablosu değildir; canlı simülasyon, yön bazlı yoğunluk analizi, arama/filtreleme, REST API veri akışı ve cihaz içi kalıcı veri yönetimi içerir.

## 3. Grup Adı ve Grup Üyeleri

**Grup Adı:** `EZ`

| Üye | Öğrenci No | GitHub Hesabı | Sorumluluk Alanı |
| --- | --- | --- | --- |
| **Zekeriya Hekimhan** | `242601032` | [@H4ckTack](https://github.com/H4ckTack) | Çekirdek UI, Harita & Simülasyon, Giriş/Çıkış Analizi, REST API & Durum Yönetimi |
| **Ertuğrul Sarı** | `240508026` | [@Rainbow23ss](https://github.com/Rainbow23ss) | Arama & Filtreleme, Dolum Noktaları, Favoriler & Notlar, Ayarlar, Taslaklar, SQLite & SharedPreferences |

*Testler, hata düzeltme, GitHub Pull Request birleştirme ve dokümantasyon her iki grup üyesinin ortak sorumluluğundadır.*

## 4. Uygulamanın Temel Özellikleri

- **Gerçek NÖHÜ Merkez Yerleşke Durakları (10 Durak):**
  1. `D-01` Kampüs Başlangıç / Kapı Giriş Durağı *(giren otobüslerin ilk durağı)*
  2. `D-02` Eğitim Durağı *(Eğitim Fakültesi çevresi)*
  3. `D-03` Laboratuvar Durağı *(Merkezi Araştırma Laboratuvarı)*
  4. `D-04` Yabancı Diller Durağı *(Yabancı Diller YO)*
  5. `D-05` Fen-Edebiyat Durağı *(Fen-Edebiyat Fakültesi)*
  6. `D-06` Mühendislik / İİBF Durağı *(Mühendislik İBB / İİBF)*
  7. `D-07` Merkez Kütüphane & Yemekhane Durağı
  8. `D-08` Fadımana Durağı *(sosyal tesisler & geçiş)*
  9. `D-09` Kılıç Aslan / Kapı Çıkış Durağı *(çıkan otobüslerin son durağı)*
  10. `D-10` KYK / Yurtlar Bölgesi Durağı *(Ayhan Şahenk Yurdu çevresi)*
- **En Yakın ve Diğer Tüm Otobüslerin Varış Tahminleri:** Her durak için yalnızca en yakın araç değil, kampüsteki diğer tüm aktif otobüslerin de kaç dakika içinde geleceği sıralı gösterilir.
- **Doluluk Oranı Göstergesi:** Yüzde (%) ve renk kodu (`%0–40` Rahat / Yeşil, `%41–75` Orta / Turuncu, `%76–100` Yoğun / Kırmızı).
- **Kampüse Giren & Kampüsten Çıkan Otobüs Analizi (`FG12`):** Kapı Giriş ve Kapı Çıkış / Kılıç Aslan duraklarında bekleyen öğrenciler için yön bazlı aktif araç sayısı, varış dakikaları, ortalama doluluk ve pik saat bekleme önerisi.
- **Kart / Bilet Para Yükleme ve ATM Noktaları:** Rektörlük & İİBF Ortak ATM Bölgesi (Garanti BBVA 7/24 Kentkart dolum ATM'si), Merkezi Yemekhane Kiosku, Kapı Giriş / Nizamiye, Fen-Edebiyat / Mühendislik Kantin & ATM çevresi ve dijital kanal yönlendirmesi (**Kentkart Mobil**, **e-Kampüs / SoliClub**).
- **Arama, Filtreleme & Favoriler:** Durak/fakülte/dolum arama, favori duraklar ve form doğrulamalı kişisel zamanlama notları (SQLite kalıcılığı).
- **Hava Durumu, Tema & Duyurular:** Open-Meteo API ile anlık NÖHÜ hava durumu, Açık/Koyu tema & simülasyon hızı (`1x / 2x`, SharedPreferences) ve kampüs ulaşım duyuruları.

### Fonksiyonel Gereksinimler Özeti (`FG1` – `FG12`)
- **FG1:** NÖHÜ Merkez Yerleşke 10 durağının REST API üzerinden harita ve listede görüntülenmesi.
- **FG2:** Simüle edilen otobüslerin anlık konumlarının harita üzerinde takibi.
- **FG3:** Seçili durağa en yakın ve diğer tüm aktif otobüslerin tahmini varış sürelerinin (dk) sıralı gösterimi.
- **FG4:** Her otobüsün simüle edilmiş doluluk oranının (%) ve renk kodunun gösterimi.
- **FG5:** Kampüs içi kart/bilet bakiye yükleme, kiosk, ATM ve dijital kanal bilgilerinin gösterimi.
- **FG6:** Durak, fakülte veya dolum noktasına göre canlı arama ve filtreleme.
- **FG7:** Open-Meteo REST API üzerinden NÖHÜ anlık hava durumunun gösterimi.
- **FG8:** Favori durak yönetimi ve form doğrulamalı kişisel zamanlama notları.
- **FG9:** Favoriler, notlar ve son aramaların SQLite ile kalıcı saklanması.
- **FG10:** Tema (Açık/Koyu), varsayılan durak ve simülasyon hızının SharedPreferences ile saklanması.
- **FG11:** Kampüs içi ulaşım duyurularının listelenmesi ve detayının görüntülenmesi.
- **FG12:** Kampüse giren ve kampüsten çıkan otobüslerin yön bazlı analizi (araç sayısı, ETA, ortalama doluluk ve yoğunluk önerisi).

### Aşama 1 Ekran Taslakları & Gezinme Diyagramı
Taslak görseller [`docs/taslaklar/`](docs/taslaklar/) klasöründe yer almaktadır:
- `ekran_1_ana_harita.png` — Ana Ekran (Kampüs Haritası & Canlı Ring Takibi)
- `ekran_2_duraklar_arama.png` — Duraklar & Arama / Filtreleme
- `ekran_3_durak_detay.png` — Durak Detay & Tüm Otobüs Tahminleri
- `ekran_4_dolum_noktalari.png` — Kart Para Yükleme Noktaları
- `ekran_5_favoriler.png` — Favorilerim & Zamanlama Notları
- `ekran_6_ayarlar_duyurular.png` — Ayarlar & Ulaşım Duyuruları
- `gezinme_diyagrami.png` — Ekranlar Arası Gezinme (Navigation) Diyagramı

## 5. Kullanılması Planlanan Teknolojiler

- **Çatı ve Dil:** Flutter 3.47.5 & Dart, Material Design 3
- **Durum Yönetimi:** `provider`
- **Ağ İletişimi & REST API:** `http`, MockAPI.io / Supabase REST (durak, araç, dolum noktası, duyuru) + **Open-Meteo API** (anahtarsız hava durumu)
- **Yerel Veri Depolama:** `sqflite` + `path` (SQLite) ve `shared_preferences`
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

> **Geliştirici Notu:** Her grup üyesi kendi özelliğini ayrı bir branch üzerinde geliştirip Pull Request ile `main` dalına birleştirmelidir. `build/` çıktıları, `.docx` belgeleri ve gizli anahtarlar `.gitignore` ile depo dışında tutulur.

---

### Kaynak ve Yapay Zeka Kullanım Beyanı
Proje planlaması, NÖHÜ durak doğrulamaları, ekran taslağı şablonları ve dokümantasyon düzenlemelerinde Flutter resmi dokümantasyonu, açık web kaynakları ve Google Antigravity (yapay zeka asistanı) desteğinden yararlanılmıştır.
