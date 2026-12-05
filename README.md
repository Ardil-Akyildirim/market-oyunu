# 🏪 VILLAGE MARKET

Gündüz marketini yönet, gece savun! **Flutter** ile yapılmış, pixel-art tarzında bir market yönetimi ve hayatta kalma oyunu. Android (yatay mod) için tasarlandı, Windows ve Chrome'da da çalışır.

> Pebble Hollow'un küçük marketi Mega Mart tarafından yıkılmak üzere. **20 gün** içinde Land Deed'i (arsa tapusunu) satın al ve marketi kurtar!

---

## 🚀 Oyunu Başlatma

**Windows'ta:**

1. `flutter build web --release` komutuyla oyunu bir kez derle (ya da `oyunu_baslat.bat` açılırken **R** tuşuna basarak derletin).
2. `Market Oyunu.exe` veya `oyunu_baslat.bat` dosyasına çift tıkla. Oyun, yerel sunucu üzerinden tarayıcıda açılır.

**Geliştirme için:**

```
flutter pub get
flutter run                          # bağlı cihaz / emülatör
flutter run -d chrome                # tarayıcıda
flutter build apk --release          # Android APK
```

APK şurada oluşur: `build\app\outputs\flutter-apk\app-release.apk`

---

## 🎮 Kontroller

| Platform | Kontrol |
| :--- | :--- |
| **Telefon** | Sol D-pad ile yürü, sağdaki **ACT** ile etkileşim, **DROP** ile elindekini bırak, gece **SWING** ile vur |
| **Klavye** | **WASD / ok tuşları** ile yürü, **E / Space / Enter** ile etkileşim, **F** (veya **J**) ile sopayı salla |
| **Ayarlar** | D-pad stili, buton boyutu, solak modu, ses seviyesi |

ACT butonu, erişim mesafesinde bir şey olduğunda yeşile döner.

---

## 🔁 Oyun Döngüsü

Her gün iki bölümden oluşur: **gündüz (2:00)** sakin yönetim, **gece (0:50)** aksiyon.

### ☀️ Gündüz

- **Kasa mini oyunu:** Müşteriler raflardan ürün alıp kasada sıraya girer. Kasaya yürü, ürünleri tarat, ödemeyi al. Her kasa için bir kasiyer işe alınabilir.
- **Rafları doldur:** Bilgisayardan toptan koli sipariş et. Kamyon kolileri kaldırıma bırakır. Aynı anda **tek çeşit** ürün taşırsın (en fazla 4 adet), ilgili rafa yürüyüp ACT'ye basarak diz.
- **Çiftlikler:** Süt, yumurta, buğday ve meyve çiftliklerini satın al. Çiftliğe girince aleti otomatik alırsın, hazır noktalarda durarak hasat edersin.
- **Courier Service:** Store level 4 ve gün 8'den sonra Staff sekmesinden açılır. Büyük paket siparişlerini sen paketleyip kuryeye verirsin.
- **Manager menüsü:** Marketi büyüt, personel al, geliştirme ve mobilya satın al. Personel her şafakta maaş alır.

### 🌙 Gece

- Hırsızlar ve yaratıklar önden ya da arkadan sızar. Her yaratığın bir zaafı var (rakun yumurtayı, hayalet sütü sever).
- Sopayla vurup kaçır. Kovalanan hırsızlar ganimeti bırakır ve ödül öder.
- Yaratıklar karşılık verir: canın sıfırlanınca bir süre bayılırsın, elindekini düşürür, itibar ve skor kaybedersin. Can her sabah dolar.
- **Her 5. gece bir BOSS** saldırır.
- Gece bekçileri (Night Guard) de savaşır; 6 canları var ve bayılabilirler.

### 🎲 Rastgele Olaylar

Gündüz ve gece olayları her oyunu farklı yapar: festival, yağmur, sağlık müfettişi, rakunlar, UFO gecesi (bir çiftliği ertesi güne kadar çalar), eldritch rift, blood moon…

---

## 🏬 Market Seviyeleri ve Personel

Market **5 seviyeye** çıkar (level-up bedelleri: $500, $900, $1,500, $2,600).

| Seviye | Açılanlar |
| :--- | :--- |
| 1 | Küçük dükkan, tek kasa |
| 2 | 2. kasa, Stocker, daha fazla geliştirme |
| 3 | 3. kasa, kasiyer alımı |
| 4 | Riot Shield, Salt Lines, Courier Service (gün 8+) |
| 5 | 2. Stocker, 2. Farmer, 2. Night Guard (gün 10+) |

**Personel:**

- **Cashier:** Her kasa için bir kasiyer.
- **Stocker:** Kolileri raflara taşır, bir seferde tek çeşit ürün.
- **Farmer:** Çiftlikleri sırayla dolaşır, hasadı arka kapıdaki sandığa bırakır.
- **Night Guard:** Hırsızlarla savaşır.
- **Courier Service:** Bir kerelik ücret, maaşı yok.

Stocker, Farmer ve Night Guard Staff sekmesinden açılıp kapatılabilir. 10. günden sonra personel rastgele izin alabilir (en fazla 2 kişi, çoğu zaman kimse), o gün maaş ödenmez.

---

## 🏆 Kazanma ve Kaybetme

- **Kazanmak:** Manager > Mega Mart menüsünden Land Deed'i (taksitle de olur) öde. İtibar yüksekse tapu daha ucuz.
- **Kaybetmek:** Süre biter, itibar sıfırlanır ya da bir güne **$0'ın altında** başlarsın.
- İlk 10 gün sakin geçer, sonra müşteri akışı ve zorluk artar.
- Skor ve rekorlar online liderlik tablosuna gönderilir.

---

## ☁️ Online Özellikler

- Ana menüden **LOG IN / SIGN UP** ile hesap oluştur, istatistiklerin kaydedilsin.
- **LEADERBOARD** ile en iyi 30 oyuncuyu gör.
- Kurulum için `FIREBASE_SETUP.md` dosyasına bak (Firebase Auth + Firestore).

---

## 🛠️ Teknik Yapı

| Parça | Kullanılan |
| :--- | :--- |
| Çatı | Flutter / Dart |
| Durum yönetimi | Provider + ChangeNotifier |
| Çizim | CustomPainter (pixel renderer, her karede çizilir) |
| Kayıt | shared_preferences (her günün başında otomatik) |
| Ses | audioplayers (müzik geçişleri ve efektler) |
| Online | Firebase REST (hesap ve liderlik tablosu) |

Önemli dosyalar: `lib/simulation/simulation_engine.dart` (oyunun akışı), `lib/simulation/game_rules.dart` (kurallar ve denge), `lib/simulation/pixel_painter.dart` (çizim).

---

## 👥 Geliştiriciler

CENG318 Mobile Application Development dersi projesi: **Ardıl Akyıldırım** ve **Azizcan Güzel**.
