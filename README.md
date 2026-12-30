# Kampüs Ring — NÖHÜ Kampüs İçi Otobüs Takip Uygulaması

Niğde Ömer Halisdemir Üniversitesi (**NÖHÜ**) Merkez Yerleşkesi içerisindeki kampüs içi ring otobüslerinin simülasyon ve **gerçek REST API** tabanlı takibini sağlayan Flutter mobil uygulaması.

## Grup Bilgileri
- **Grup Adı:** EZ
- **Ders:** Mobil Uygulama Geliştirme — Dönem Projesi (Aşama 1 & Aşama 2)
- **Grup Üyeleri:**
  - **Zekeriya Hekimhan** — `242601032` — [@H4ckTack](https://github.com/H4ckTack)
  - **Ertuğrul Sarı** — `240508026` — [@Rainbow23ss](https://github.com/Rainbow23ss)

## Kullanılan REST API'ler (Aşama 2)
Tüm servisler API anahtarı gerektirmeyen canlı HTTPS `GET` istekleriyle çalışır ve `lib/services/` katmanında izole edilmiştir:

| REST API | Base URL / Dokümantasyon | Endpoint | Kullanım Amacı |
| :--- | :--- | :--- | :--- |
| **Open-Meteo Forecast API** | `https://api.open-meteo.com/v1` ([Dokümantasyon](https://open-meteo.com/en/docs)) | `GET /forecast` | NÖHÜ yerleşkesi anlık ve saatlik hava durumu |
| **OSM Nominatim Search API** | `https://nominatim.openstreetmap.org` ([Dokümantasyon](https://nominatim.org/release-docs/latest/api/Search/)) | `GET /search` | Kampüs sınırları içinde sunucu taraflı bina/yer arama |
| **Kampüs Ring JSON API** | `https://raw.githubusercontent.com/H4ckTack/kampus-ring/main/api` | `GET /stops.json` | 16 gerçek NÖHÜ durağı (Yeşil Giriş & Bordo Çıkış) |
| **Kampüs Ring JSON API** | `https://raw.githubusercontent.com/H4ckTack/kampus-ring/main/api` | `GET /vehicles.json` | 4 aktif ring otobüsü başlangıç konum & ETA verileri |
| **Kampüs Ring JSON API** | `https://raw.githubusercontent.com/H4ckTack/kampus-ring/main/api` | `GET /topup_point.json` | Eğitim Fakültesi (C-05) tek fiziksel dolum noktası |
| **Kampüs Ring JSON API** | `https://raw.githubusercontent.com/H4ckTack/kampus-ring/main/api` | `GET /announcements.json` | Kampüs ulaşım duyuruları |

## Temel Özellikler
- **Canlı Harita (OpenStreetMap + Kroki):** Yeşil (Kampüse Giriş) ve Bordo (Kampüsten Çıkış) hatları, 16 durak, `TL` Eğitim dolum pini ve canlı hareket eden 4 ring otobüsü (`Timer` tabanlı simülasyon).
- **En Yakın ve Diğer Tüm Otobüslerin ETA & Doluluk Analizi:** Her durak için varış dakikaları ve `%0–40` Rahat / `%41–75` Orta / `%76–100` Yoğun renk göstergeleri.
- **Gerçek Hava Durumu:** Ana harita ve durak detay ekranlarında Open-Meteo anlık sıcaklık, nem, rüzgâr ve saatlik tahmin çipleri.
- **Dinamik Listeleme, Türkçe Arama & Canlı Yer Arama:** Durak filtreleri (`Tümü / Giriş / Çıkış / Dolum`), Türkçe büyük/küçük harf duyarsız arama ve OSM Nominatim ile kampüs içi bina/yer arayıp en yakın durağı bulma.
- **Provider Durum Yönetimi:** `MultiProvider`, `TransitProvider`, `CampusSearchProvider` ve `AppState` (`ChangeNotifier`, `notifyListeners`, `Consumer`, `context.watch/read`).
- **4 Asenkron UI Durumu & Hata Yönetimi:** `Loading`, `Success`, `Empty`, `Error` (`Tekrar Dene` butonu). İnternet yokken veya HTTP/JSON hatasında uygulama çökmez.
- **Giriş/Çıkış Analizi, GPS En Yakın Durak, Favoriler & Zamanlama Notları, Ayarlar & Duyurular** *(kalıcı yerel depolama — SQLite/SharedPreferences — Aşama 3'te eklenecektir)*.

## Teknolojiler ve Paketler
- **Flutter & Dart** (`SDK ^3.13.4`)
- `http: ^1.2.2` — REST API HTTP istekleri, durum kodu ve timeout kontrolü
- `provider: ^6.1.2` — `ChangeNotifier` tabanlı durum yönetimi
- `flutter_map: ^8.4.0` & `latlong2: ^0.10.1` — OpenStreetMap kampüs haritası
- `intl: ^0.20.3` — Tarih/saat biçimlendirme

## Klasör Yapısı
```text
lib/
├── main.dart                          # MultiProvider, tema, NavigationBar
├── theme/app_theme.dart               # Material 3 Açık/Koyu tema ve renk paleti
├── data/
│   ├── app_state.dart                 # Ortak tercihler, favoriler, notlar (ChangeNotifier)
│   └── mock_data.dart                 # OSM rota koordinatları ve Haversine yardımcıları
├── models/                            # Null-safe fromJson/toJson Dart modelleri (7 sınıf)
├── services/                          # ApiException, KampusApiService, WeatherService, CampusSearchService
├── providers/                         # TransitProvider, CampusSearchProvider
├── screens/                           # 6 işlevsel ekran (Harita, Duraklar, Analiz, Favoriler, Detay, Ayarlar)
└── widgets/                           # CampusMapWidget, BusEtaCard, AsyncStateWidgets, StopListCard vb.
api/                                   # Uzak JSON veri uç noktaları (stops, vehicles, topup_point, announcements)
docs/
├── taslaklar/                         # Aşama 1 tasarım taslakları ve gezinme diyagramı
├── ekran_goruntuleri/                 # Aşama 1 gerçek ekran görüntüleri
└── ekran_goruntuleri_asama2/          # Aşama 2 canlı API ekran görüntüleri
test/                                  # 31 birim ve widget testi
```

## Kurulum ve Çalıştırma
```bash
git clone https://github.com/H4ckTack/kampus-ring.git
cd kampus-ring
flutter pub get
flutter run -d web-server --web-port=8080   # veya Android cihaz/emülatör: flutter run
```

## Test ve Doğrulama
```bash
dart analyze lib test
flutter test
```
Aşama 2 doğrulama sonucu: `dart analyze lib test` → **No issues found!**, `flutter test` → **31/31 All tests passed!**

## Şeffaf Yapay Zekâ ve Kaynak Beyanı
- Açık kaynak kaynaklar: Flutter/Dart dokümantasyonu, OpenStreetMap (`openstreetmap.org`), Open-Meteo API (`open-meteo.com`), Nominatim Search API (`nominatim.org`).
- Yapay zekâ araçları: **Google Antigravity (Gemini)** (Zekeriya Hekimhan — mimari planlama, `KampusApiService`, `WeatherService`, `TransitProvider`, harita/detay/analiz ekranları, testler ve dokümantasyon) ve **Anthropic Claude Code** (Ertuğrul Sarı — `CampusSearchService`, `CampusSearchProvider`, duraklar/favoriler/ayarlar ekranları ve testleri). Tüm kodlar incelenmiş ve yerel ortamda çalıştırılarak doğrulanmıştır.
