# Kurulum

## Gereksinimler

- Linux veya macOS üzerinde Bash, Git, OpenSSL, tar (`--no-xattrs` desteğiyle) ve Docker CLI.
- Çalışan Docker Desktop ya da Docker Engine ve yerel Docker erişimi.
- İlk derleme için internet. CMake, g++ ve libpqxx geliştirme imajına kurulur. Betikleri denetlemek için ayrıca ShellCheck kullanabilirsiniz.

Bu sürümü içeren dalı açın. Proje kökünde `CMakeLists.txt`, `Dockerfile` ve `scripts/sis.sh` bulunmalı. Aşağıdaki komutlar Docker Compose kullanmaz.

```bash
docker version
./scripts/start.sh
./scripts/status.sh
./scripts/sis.sh list
```

`docker version` çıktısında sunucu bilgisi görünmelidir. Durum kontrolünde iki container için `running` ve PostgreSQL için `accepting connections` beklenir. Başlatma betiği veritabanının hazır olmasını bekler ve SQL sorgusuyla bağlantıyı doğrular. Başlatma sırasında uygulama derlenir ve `init` eski kayıtları korur. Eksik soyad ve e-posta alanları güncellenene kadar boş görünür.

## Ayarlar ve kalıcılık

Varsayılanlar için dosya oluşturmanız gerekmez. Özelleştirme gerekiyorsa ilk çalıştırmadan önce `cp -n .env.example .env` ile yerel bir kopya oluşturun. Ayarları her satırda bir `ANAHTAR=değer` olacak şekilde, tırnaksız yazın.

| Ayar | Varsayılan | İşlev |
| --- | --- | --- |
| APP_CONTAINER | sis-app | C++ geliştirme ortamı |
| DB_CONTAINER | sis-db | PostgreSQL sunucusu ve ağ adı |
| DOCKER_NETWORK | sis-net | Özel bridge ağı |
| DB_VOLUME | sis-data | Kalıcı veri alanı |
| POSTGRES_DB | sis | Veritabanı |
| POSTGRES_USER | sis_admin | İlk kurulum kullanıcısı |

`POSTGRES_PASSWORD` alanını boş bırakın. Parola ilk çalıştırmada proje dışında `~/.config/sis/<volume>.password` dosyasına yazılır. Bu dosyayı koruyun, paylaşmayın ve Git'e eklemeyin. Mevcut volume kullanılırken kullanıcı ve veritabanı adlarını değiştirmek eski verileri taşımaz.

## Başlatma kesilirse

Derleme veya tablo hazırlığı başarısız olursa betik kendi oluşturduğu container’ları ve ağı kaldırır. Önceden var olan kaynakları, veritabanı volume’unu ve parola dosyasını korur. Hatanın nedenini düzelttikten sonra `./scripts/start.sh` komutunu yeniden çalıştırın.

## Günlük kullanım

- Kaynak değişince `./scripts/sis.sh build` ile yeniden derleyin.
- `./scripts/stop.sh` container'ları ve ağı kaldırır. Geçici dosyalar kaybolur. `./scripts/start.sh` aynı volume ile yeni container’lar oluşturur.
- `./scripts/reset.sh --recreate` iki container'ı kaldırıp yeniden oluşturur. **Container içindeki geçici dosyalar silinir.** Veritabanı volume'u korunur. Derleme ve tablo hazırlığı otomatik yapılır.
- **Kalıcı veri kaybı riski.** `reset.sh --purge VOLUME_ADI` yalnızca yapılandırmadaki volume adını aynen onayladığınızda veritabanını da siler. Aynı onayla tekrar çağrıldığında volume zaten yoksa başarıyla çıkar. Demo sırasında kullanmayın.
- Dockerfile içindeki geliştirme bağımlılıkları değişirse önce `docker build --target development -t sis-dev:local .` çalıştırın. Yeni imajın mevcut container'a uygulanması için yeniden oluşturma gerekir.

## Docker Hub imajı

[Docker Hub · ibrahimacr20/sis-project-app](https://hub.docker.com/r/ibrahimacr20/sis-project-app)

`v1.0` ve `latest` etiketleri Linux AMD64 ve ARM64 için yayımlandı. Belirli bir sürümü denemek için aşağıdaki komutları çalıştırın.

```bash
docker pull ibrahimacr20/sis-project-app:v1.0
docker run --rm --network none ibrahimacr20/sis-project-app:v1.0 --help
```

Yardım ekranı veritabanı gerektirmez. Öğrenci işlemlerinden önce proje kökünde `./scripts/start.sh` çalıştırın. Bu adım eski tablolara soyad ve e-posta sütunlarını da ekler.

## Yayın imajını yerelde doğrulama

```bash
./scripts/push.sh --check
docker run --rm --network none sis-release:check --help
```

Bu komutlar imajı yüklemez. Varsayılan ayarlarla, çalışan veritabanındaki kayıtları yayın imajından okumak için aşağıdaki komutu kullanın. Dosyanın sahibi olan normal kullanıcı hesabıyla çalıştırın.

```bash
docker run --rm --network sis-net --user "$(id -u):$(id -g)" \
  --mount "type=bind,src=$HOME/.config/sis/sis-data.password,dst=/run/secrets/sis_password,readonly" \
  -e PGHOST=sis-db -e PGDATABASE=sis -e PGUSER=sis_admin -e PGCONNECT_TIMEOUT=5 \
  ibrahimacr20/sis-project-app:v1.0 list
```

## Yayın sorumlusu için

İş akışı `main` dalına ulaştığında GitHub Actions değişkenlerine `DOCKERHUB_USERNAME` ve yalnızca depo adını içeren `DOCKERHUB_REPOSITORY` tanımlanır. `DOCKERHUB_TOKEN` GitHub Actions sırrı olarak saklanır. Herkese açık teslim için hedef deponun görünürlüğünü kontrol edin.

Yayın onayından sonra Actions altında SIS CI iş akışını `main` üzerinden elle başlatın. `publish` seçeneğini işaretleyin ve yeni sürüm etiketini girin. `v1.0` zaten iki mimari için yayımlandı. Tek mimarili bir derlemeyle bu etiketin üzerine yazmayın. `v1.0` için hem Actions hem yerel yayın komutu `latest` etiketini de günceller. Hedef `<okul-kullanıcı-adı>/sis-project-app` olmalıdır. Kontroller geçince aynı imaj gönderilir. Başka bir ortamda oturum açmadan sürümlü imajı çekip yardım komutunu doğrulayın. Yerel `push.sh` betiğindeki `--publish` seçeneği de gerçek yükleme yapar.
