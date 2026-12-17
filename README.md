# SIS • Öğrenci Bilgi Sistemi

SIS, öğrenci numarası, ad, soyad, bölüm ve e-posta bilgilerini PostgreSQL'de saklayan bir C++17 komut satırı uygulamasıdır. Öğrencileri ekler, listeler, günceller ve açık onayla siler.

## Hazır uygulama imajı

[Docker Hub · ibrahimacr20/sis-project-app](https://hub.docker.com/r/ibrahimacr20/sis-project-app)

`v1.0` ve `latest` etiketleri Linux AMD64 ve ARM64 için yayımlandı. Belirli bir sürümü denemek için aşağıdaki komutları çalıştırın.

```bash
docker pull ibrahimacr20/sis-project-app:v1.0
docker run --rm --network none ibrahimacr20/sis-project-app:v1.0 --help
```

Yardım ekranı veritabanı gerektirmez. Öğrenci işlemlerinden önce proje kökünde `./scripts/start.sh` çalıştırın. Bu adım eski tablolara soyad ve e-posta sütunlarını da ekler.

## İlk çalıştırma

Docker Desktop veya Docker Engine çalışırken, Bash bulunan bir terminalde proje kökünden çalıştırın. İlk kurulumda internet bağlantısı gerekir.

```bash
./scripts/start.sh
./scripts/sis.sh list
./scripts/sis.sh test
```

İlk liste boşsa yalnızca sütun başlıklarını görürsünüz. Testlerde beklenen sonuç `100% tests passed, 0 tests failed out of 10`. Çalışmanız bittiğinde `./scripts/stop.sh` ile iki container'ı ve ağı kaldırabilirsiniz. Kayıtlar volume içinde saklanır.

[Kurulum ve yapılandırma](INSTALL.md) · [Öğrenci işlemleri ve canlı demo](MANUAL.md)

## Bir komut nasıl çalışır?

```text
Terminal → scripts/sis.sh → sis-app (C++17 ve libpqxx)
                                │
                         sis-net üzerinden TCP
                                ↓
                           sis-db (PostgreSQL) → sis-data
```

`sis.sh` derlenmiş programı uygulama container'ında çalıştırır. Program girişleri doğrular ve değerleri SQL sorgusuna ayrı parametreler olarak verir. PostgreSQL verileri kalıcı Docker volume'unda tutar. Bu kurulumda bilgisayarın 5432 portunu açmak gerekmez.

| Dosya | Sorumluluk |
| --- | --- |
| `src/main.cpp` | Komut seçimi, işlem sınırları, günlük ve çıkış kodları |
| `src/database.cpp` | Bağlantı için parola dosyası ve tablo oluşturma |
| `src/student_service.cpp` | Giriş doğrulaması ve SQL sorguları |
| `tests/test_main.cpp` | Geçici tablolarda işlem testleri ve giriş doğrulama |
| `Dockerfile` | Geliştirme, derleme ve çalıştırma imajları |

## Otomatik kontroller

GitHub Actions, bu iş akışını içeren `feature/**`, `develop` ve `main` dallarına gönderimlerde ve `develop` veya `main` hedefli PR'larda Bash betiklerini denetler, CMake ile derler ve testleri çalıştırır. Yayın imajını ayrıca geçici veritabanına bağlar. Docker Hub yayını için [kurulum belgesindeki](INSTALL.md) ayrı yayın adımı gerekir.

[Doğrulama raporu ve test kapsamı](docs/DOGRULAMA.md)

[Sunum ve beş dakikalık demo provası](docs/DEMO.md)

## Teknik başvuru kaynakları

- [Docker volume yönetimi](https://docs.docker.com/engine/storage/volumes/) — PostgreSQL verilerinin container yeniden oluşturulduğunda korunması.
- [PostgreSQL pg_isready](https://www.postgresql.org/docs/current/app-pg-isready.html) — başlangıç sırasında sunucunun bağlantı kabul edip etmediğinin denetlenmesi.
- [PostgreSQL işlemleri](https://www.postgresql.org/docs/current/tutorial-transactions.html) — aynı işlemdeki değişikliklerin birlikte kaydedilmesi veya geri alınması.
- [CTest komut kılavuzu](https://cmake.org/cmake/help/latest/manual/ctest.1.html) — derlenmiş testleri çalıştırma ve hata çıktısını inceleme.
