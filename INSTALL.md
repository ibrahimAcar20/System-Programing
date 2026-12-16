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
./scripts/sis.sh build
./scripts/sis.sh init
./scripts/sis.sh list
```

`docker version` çıktısında sunucu bilgisi görünmelidir. Durum kontrolünde iki container için `running` ve PostgreSQL için `accepting connections` beklenir. Başlatma betiği veritabanının hazır olmasını bekler ve SQL sorgusuyla bağlantıyı doğrular. `init` mevcut tabloyu korur.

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

## Günlük kullanım

- Kaynak değişince `./scripts/sis.sh build` ile yeniden derleyin.
- `./scripts/stop.sh` ve ardından `./scripts/start.sh` mevcut container'ları kullanır.
- `./scripts/reset.sh --recreate` iki container'ı kaldırıp yeniden oluşturur. **Container içindeki geçici dosyalar silinir.** Veritabanı volume'u korunur. Ardından tekrar derleyin.
- Dockerfile içindeki geliştirme bağımlılıkları değişirse önce `docker build --target development -t sis-dev:local .` çalıştırın. Yeni imajın mevcut container'a uygulanması için yeniden oluşturma gerekir.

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
  sis-release:check list
```

## Yayın sorumlusu için

İş akışı `main` dalına ulaştığında GitHub Actions değişkenlerine `DOCKERHUB_USERNAME` ve yalnızca depo adını içeren `DOCKERHUB_REPOSITORY` tanımlanır. `DOCKERHUB_TOKEN` GitHub Actions sırrı olarak saklanır. Herkese açık teslim için hedef deponun görünürlüğünü kontrol edin.

Yayın onayından sonra Actions altında SIS CI iş akışını `main` üzerinden elle başlatın. `publish` seçeneğini işaretleyin ve daha önce kullanılmamış bir `vX.Y.Z` etiketi girin. Kontroller geçince aynı imaj gönderilir. Başka bir ortamda oturum açmadan sürümlü imajı çekip yardım komutunu doğrulayın. Yerel `push.sh` betiğindeki `--publish` seçeneği de gerçek yükleme yapar.
