# Berber Randevu Uygulaması

BLM4587 iOS ile Mobil Uygulama Geliştirme I (Flutter) dönem projesi. Müşterilerin telefonlarından berber randevusu almasını sağlayan bir mobil uygulama ve bu uygulamaya veri sağlayan Web API.

Hazırlayan: Yalçın Gülşen (bireysel) · GitHub: [yalcingulsen](https://github.com/yalcingulsen)

## Klasör yapısı

| Klasör | İçerik |
|---|---|
| `/api` | ASP.NET Core Web API (C#) |
| `/mobile` | Flutter mobil uygulama (Dart) |

## Kullanılan teknolojiler

- Mobil: Flutter (Dart), dio, go_router, flutter_secure_storage. Android ve Chrome (web)
- Web API: ASP.NET Core (.NET 10), Swagger, JWT (Microsoft.AspNetCore.Authentication.JwtBearer)
- Veritabanı: Microsoft SQL Server (geliştirmede LocalDB), Entity Framework Core 10 (code-first, migration)

## Veritabanı tabloları

| Tablo | İlişki |
|---|---|
| Kullanicilar | Randevular ve Yorumlar ile bire-çok |
| Berberler | Randevular, Yorumlar ve CalismaSaatleri ile bire-çok |
| Hizmetler | Randevular ile bire-çok |
| Randevular | Kullanici, Berber ve Hizmet ile çok-bir |
| Yorumlar | Kullanici ve Berber ile çok-bir |
| CalismaSaatleri | Berber ile çok-bir |

Örnek (seed) veriler: 4 hizmet, 3 berber ve her berber için Pazartesi-Cumartesi 09:00-19:00 çalışma saatleri.

## Veritabanı kurulumu

Gereken: .NET 10 SDK ve SQL Server (Express veya LocalDB).

1. EF Core komut aracını kur (bir kez):

```bash
dotnet tool install --global dotnet-ef
```

2. Bağlantı dizesini **user-secrets** ile ayarla. Bağlantı dizesi depoya konmaz, sadece geliştiricinin bilgisayarında saklanır:

```bash
cd api
dotnet user-secrets set "ConnectionStrings:BerberDb" "Server=(localdb)\MSSQLLocalDB;Database=BerberRandevuDb;Trusted_Connection=True;TrustServerCertificate=True"
```

SQL Server Express kullanılıyorsa `Server=(localdb)\MSSQLLocalDB` yerine `Server=.\SQLEXPRESS` yazılır.

3. JWT anahtarını ve Admin şifresini ayarla (bunlar da depoya konmaz):

```bash
dotnet user-secrets set "Jwt:Anahtar" "<en az 32 karakterlik rastgele bir metin>"
dotnet user-secrets set "Admin:Sifre" "<admin şifresi>"
```

API ilk açıldığında veritabanında hiç Admin yoksa `admin@berberrandevu.com` e-postasıyla, bu şifreyle bir Admin kullanıcısı oluşturur.

4. Migration'ları veritabanına uygula (tablolar ve örnek veriler oluşur):

```bash
dotnet ef database update
```

## Web API'yi çalıştırma

```bash
cd api
dotnet run --urls "http://localhost:5000"
```

Swagger arayüzü: http://localhost:5000/swagger

Veritabanı kontrolü: `GET /api/Saglik/veritabani` her tablodaki kayıt sayısını gösterir.

### Uç noktalar (endpoints)

| Yöntem | Adres | Ne yapar |
|---|---|---|
| GET | `/api/Berberler` | Aktif berberleri listeler (`?tumu=true` ile pasifler de gelir) |
| GET | `/api/Berberler/{id}` | Tek berberi çalışma saatleriyle getirir |
| POST | `/api/Berberler` | Berber ekler (Pzt-Cmt 09:00-19:00 çalışma saatleri otomatik eklenir) |
| PUT | `/api/Berberler/{id}` | Berberi günceller |
| DELETE | `/api/Berberler/{id}` | Berberi siler (randevusu varsa 409 döner) |
| GET | `/api/Hizmetler` | Hizmetleri listeler |
| GET | `/api/Hizmetler/{id}` | Tek hizmeti getirir |
| POST | `/api/Hizmetler` | Hizmet ekler (aynı adla ikinci hizmet eklenemez) |
| PUT | `/api/Hizmetler/{id}` | Hizmeti günceller |
| DELETE | `/api/Hizmetler/{id}` | Hizmeti siler (randevuda kullanıldıysa 409 döner) |
| POST | `/api/Auth/kayit` | Yeni kullanıcı kaydı (her zaman Müşteri rolüyle), token döner |
| POST | `/api/Auth/giris` | E-posta ve şifreyle giriş, token döner |
| GET | `/api/Auth/ben` | Token sahibinin bilgileri (giriş gerekli) |
| GET | `/api/Kullanicilar` | Tüm kullanıcılar (sadece Admin) |
| GET | `/api/Randevular/bos-saatler?berberId=1&hizmetId=1&tarih=2026-12-15` | Seçilen gün için boş saatler (giriş gerekmez) |
| POST | `/api/Randevular` | Randevu alır (giriş gerekli) |
| GET | `/api/Randevular/benim` | Giriş yapan kullanıcının randevuları |
| PUT | `/api/Randevular/{id}/iptal` | Randevuyu iptal eder (sahibi veya Admin) |
| GET | `/api/Saglik` | API çalışıyor mu |
| GET | `/api/Saglik/veritabani` | Veritabanı bağlantısı ve kayıt sayıları |

Ekleme ve güncellemede veriler DTO sınıflarıyla alınır (`api/Dtos`) ve DataAnnotations ile doğrulanır. Hatalı veri gelirse API `400 Bad Request` ile hangi alanın neden hatalı olduğunu Türkçe olarak döner.

Örnek doğrulama kuralları:

- Berber: ad soyad zorunlu (3-100 karakter), telefon `0555 111 22 33` biçiminde, fotoğraf adresi geçerli bir bağlantı
- Hizmet: ad zorunlu (2-100 karakter), süre 5-240 dakika, fiyat 1-10000 TL

### Randevu kuralları

- Boş saatler berberin o günkü çalışma saatlerine göre 30 dakikada bir listelenir (09:00, 09:30, ...). Hizmetin süresi kapanış saatini geçiyorsa o saat gösterilmez.
- **Çakışma kontrolü:** Yeni randevunun başlangıç-bitiş aralığı, o berberin o günkü iptal edilmemiş bir randevusuyla üst üste biniyorsa API `409 Conflict` döner. Örnek: 10:00'da 45 dakikalık "Saç + Sakal" varsa 10:30'a randevu alınamaz, 11:00'e alınabilir.
- Geçmiş bir saate ve çalışma saatleri dışına randevu alınamaz (`400`).
- İptal edilen randevu silinmez, durumu `Iptal` olur ve o saat tekrar boşa çıkar. Sadece gelecekteki `Bekliyor`/`Onaylandi` randevular iptal edilebilir. Müşteri sadece kendi randevusunu iptal edebilir.
- Veritabanında aynı berber, gün ve saat için tekil (unique) indeks var. İptal edilenler bu indekse dahil değil (`RandevuIptalIndeksi` migration'ı).

### Giriş, JWT ve roller

- Şifreler veritabanında düz yazı olarak değil, ASP.NET Core'un `PasswordHasher` sınıfıyla hash'lenmiş olarak saklanır.
- Giriş ve kayıttan sonra API 7 gün geçerli bir JWT döner. İçinde kullanıcı id'si, adı, e-postası ve rolü vardır.
- Korunan uç noktalara istek atarken başlığa `Authorization: Bearer <token>` eklenir. Token yoksa `401`, rol yetmiyorsa `403` döner.
- İki rol var: `Musteri` (kayıt olan herkes) ve `Admin` (açılışta user-secrets'taki şifreyle oluşturulur).

## Mobil uygulamayı çalıştırma

Gereken: Flutter SDK (geliştirmede kullanılan sürüm: `3.47.8`). Önce API çalışıyor olmalı.

```bash
cd mobile
flutter pub get
flutter run -d chrome
```

Android emülatöründe çalıştırmak için `flutter run` yeterli.

Kullanılan paketler: `dio` (API istekleri), `go_router` (ekranlar arası geçiş), `flutter_secure_storage` (token'ın güvenli saklanması).

### API adresinin ayarlanması

API adresi tek dosyada: `mobile/lib/ayarlar/api_ayarlari.dart`

- Chrome'da: `http://localhost:5000`
- Android emülatöründe: `http://10.0.2.2:5000` (emülatör bilgisayara bu adresle ulaşır)

Uygulama hangisinde çalıştığını kendisi anlar ve doğru adresi seçer. Chrome'dan gelen istekler için API'de CORS açıktır (sadece geliştirme ortamında).

### Mobil klasör yapısı

| Klasör | İçerik |
|---|---|
| `lib/ayarlar` | API adresi, Türkçe tarih yazımı |
| `lib/modeller` | Berber, CalismaSaati, Hizmet, Kullanici, Randevu sınıfları (JSON'dan okuma) |
| `lib/servisler` | `ApiServisi`: dio ile API'ye istek atan tek sınıf, token'ı her isteğe ekler. `OturumServisi`: giriş yapan kullanıcı ve token'ın saklanması |
| `lib/dogrulama` | Form kuralları (API'deki kurallarla aynı) |
| `lib/yonlendirme` | go_router ile ekran adresleri |
| `lib/ekranlar` | Karşılama, giriş, kayıt, profil, kullanıcılar, berber listesi, berber detayı, randevu al, randevularım |
| `lib/bilesenler` | Ortak parçalar (hata kutusu) |

### Ekranlar ve adresleri

| Adres | Ekran |
|---|---|
| `/` | Karşılama (giriş yapıldıysa "Hoş geldin", Randevularım ve Profilim) |
| `/giris` | Giriş formu |
| `/kayit` | Kayıt formu (ad soyad, e-posta, telefon, şifre, şifre tekrar) |
| `/profil` | Profil ve çıkış (giriş gerekli) |
| `/profil/kullanicilar` | Kayıtlı kullanıcılar (sadece Admin) |
| `/berberler` | Aktif berberlerin listesi (`GET /api/Berberler`) |
| `/berberler/{id}` | Berber detayı, çalışma saatleri ve hizmetler (`GET /api/Berberler/{id}`, `GET /api/Hizmetler`) |
| `/berberler/{id}/randevu` | Randevu alma: berber, hizmet, gün (önümüzdeki 14 gün) ve boş saat seçimi (giriş gerekli) |
| `/randevularim` | Kullanıcının randevuları ve iptal (giriş gerekli) |

## Haftalık ilerleme

- [x] 1. hafta: Depo yapısı, Flutter karşılama ekranı, Web API iskeleti ve Swagger
- [x] 2. hafta: Veritabanı tasarımı, EF Core varlık sınıfları ve ilişkiler, ilk migration, örnek veriler, user-secrets
- [x] 3. hafta: Berber ve Hizmet için tam CRUD, DTO ve veri doğrulama
- [x] 4. hafta: Flutter klasör yapısı, model sınıfları, API servis katmanı (dio), go_router, berber listesi ve detay ekranları
- [x] 5. hafta: Kayıt ve giriş uç noktaları, şifre hash, JWT, Admin/Müşteri rolleri. Flutter giriş, kayıt ve profil ekranları, form doğrulama, token'ın güvenli saklanması
- [x] 6. hafta: Randevu uç noktaları (boş saatler, çakışma kontrolü, iptal). Flutter randevu alma ve Randevularım ekranları
