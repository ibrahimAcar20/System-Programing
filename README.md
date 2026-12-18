# Student Information System (SIS)

Bu proje, Sistem Programlama dersi için geliştirilen bir öğrenci bilgi sistemidir. Terminalden öğrenci ekleyebilir, kayıtları listeleyebilir, güncelleyebilir ve silebilirsiniz. Her kayıtta öğrenci numarası, ad, soyad, bölüm ve e-posta adresi bulunur.

## İlk çalıştırma

Docker Desktop veya Docker Engine çalışırken proje klasöründe bir Bash terminali açın. İlk kurulum için internet bağlantısı gerekir.

```bash
./scripts/start.sh
./scripts/status.sh
./scripts/sis.sh list
```

`start.sh` veritabanını başlatır, bağlantıyı kontrol eder ve C++ uygulamasını derler. `status.sh` ile iki container'ın durumunu görebilirsiniz. Henüz öğrenci eklemediyseniz listede yalnızca sütun başlıkları görünür.

## Örnek öğrenci kaydı

Listede `00942` numarası boşsa aşağıdaki örneği deneyebilirsiniz. Numara kullanılıyorsa tüm komutlarda başka bir boş numara seçin.

```bash
./scripts/sis.sh add 00942 Deniz Kaya "Bilgisayar Mühendisliği" deniz@example.org
./scripts/sis.sh update 00942 --email deniz.kaya@example.org
./scripts/sis.sh list
```

Son komutun çıktısında Deniz Kaya'nın yeni e-posta adresini görmeniz gerekir. Aynı numarayı tekrar eklemeyi denerseniz program hata verir ve mevcut kayıt korunur.

Yalnızca kendi eklediğiniz örnek kaydı silmek için numarayı kontrol edin. Silme işlemi açık onay gerektirir.

```bash
./scripts/sis.sh delete 00942 --confirm
```

## Veriler nerede tutuluyor?

C++17 uygulaması `sis-app` içinde, PostgreSQL ise `sis-db` içinde çalışır. Bash betikleri bu iki container'ı Docker Compose kullanmadan aynı özel ağa (`sis-net`) bağlar. Uygulama, PostgreSQL'e libpqxx ile bağlanır.

Program girişleri kontrol eder ve öğrenci bilgilerini SQL sorgusuna ayrı parametreler olarak gönderir. Bir işlemdeki değişiklikler başarılı olursa birlikte kaydedilir (commit). Hata oluşursa işlem geri alınır (rollback). Program işlem adını ve sonuç kodunu günlüğe yazar.

İşiniz bittiğinde `./scripts/stop.sh` ile container'ları ve ağı kaldırabilirsiniz. Kayıtlar `sis-data` adlı Docker volume'unda kalır. Tekrar `./scripts/start.sh` çalıştırdığınızda aynı kayıtları görebilirsiniz.

## Testler

Sistem çalışırken testleri başlatın.

```bash
./scripts/sis.sh test
```

Testler geçici tablolar kullanır. Beklenen sonuç `100% tests passed, 0 tests failed out of 10`. GitHub Actions da Bash betiklerini ShellCheck ile kontrol eder, projeyi CMake ile derler ve testleri çalıştırır.

## Docker Hub

[Uygulama imajı](https://hub.docker.com/r/ibrahimacr20/sis-project-app) Linux AMD64 ve ARM64 için `v1.0` ve `latest` etiketleriyle yayımlandı. Veritabanına bağlanmadan yardım ekranını görmek için şu komutları kullanabilirsiniz.

```bash
docker pull ibrahimacr20/sis-project-app:v1.0
docker run --rm --network none ibrahimacr20/sis-project-app:v1.0 --help
```

## Proje dosyaları

- `src/main.cpp` terminal komutlarını işler ve veritabanı işlemlerini yönetir.
- `src/database.cpp` bağlantıyı ve öğrenci tablosunu hazırlar.
- `src/student_service.cpp` girişleri kontrol eder ve SQL sorgularını çalıştırır.
- `tests/test_main.cpp` öğrenci işlemlerini, hata durumlarını ve rollback davranışını sınar.
- `Dockerfile` geliştirme, derleme ve çalıştırma ortamlarını tanımlar.

[Kurulum](INSTALL.md) · [Kullanım kılavuzu](MANUAL.md) · [Test sonuçları](docs/DOGRULAMA.md) · [Canlı demo](docs/DEMO.md) · [Sunum](docs/SIS-Sunum.pdf)

## Kaynaklar

[Docker volumes](https://docs.docker.com/engine/storage/volumes/) · [PostgreSQL pg_isready](https://www.postgresql.org/docs/current/app-pg-isready.html) · [PostgreSQL transactions](https://www.postgresql.org/docs/current/tutorial-transactions.html) · [CTest](https://cmake.org/cmake/help/latest/manual/ctest.1.html)
