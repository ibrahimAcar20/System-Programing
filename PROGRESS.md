# SIS ilerleme kaydı

## 15 Aralık 2026 — Mevcut durum

- Aktif dal `feature/docker-bash-setup`. İlk kontrolde main, develop ve feature dalı yerelde ve GitHub'da aynı commit üzerindeydi (`6aa7f75`). GitHub okuma bağlantısı doğrulandı. Yazma yetkisi henüz sınanmadı.
- Öğrencinin bildirdiğine göre MacBook Air M3 üzerinde Homebrew, Docker Desktop, Git, ShellCheck ve VS Code kurulu. GitHub ve Docker Hub hesapları hazır.
- İlk incelemede 21 proje dosyasından yalnızca .gitignore doluydu. Önceden yapılmış 20 satırlık yerel ekleme henüz commit edilmedi.
- AGENTS.md ve PROGRESS.md oluşturuldu. Kalıcı çalışma kuralları ile değişen proje durumu ayrı tutuluyor.
- git check-ignore -v .env çıktısı .gitignore dosyasının 3. satırını gösterdi. git ls-files .env.example ile boş şablonun Git tarafından izlendiği doğrulandı.

- .gitignore ve .env.example hazırlandı. git check-ignore ile .env ve .env.local dışlandı, .env.example istisnası doğrulandı. bash -n ve git diff --check geçti. POSTGRES_PASSWORD boş bırakıldı. Başlatma sırasında parola güvenli biçimde alınmalı.

- 90e87a6 ve 6b634c4 commit’leri feature/docker-bash-setup dalına gönderildi. git ls-remote ile uzak dalın 6b634c4 olduğu, main ve develop dallarının 6aa7f75 üzerinde kaldığı doğrulandı. git rev-list --count HEAD sonucu 3.

- Homebrew ile GitHub CLI kuruldu. gh --version çıktısı 2.106.1. CLI oturumu sonraki adımda doğrulandı.
- 15 Aralık 2026 — Yeniden başlatma sonrası GitHub cihaz giriş sayfası ve API üçer kez HTTP 200 döndürdü. gh issue list oturum açılmasını istedi. Pano henüz doğrulanmadı.

- 15 Aralık 2026 — GitHub CLI ile ibrahimAcar20 hesabı doğrulandı. [Issue #1](https://github.com/ibrahimAcar20/System-Programing/issues/1) açıldı. Depoya bağlı özel SIS Development projesine eklendi ve In Progress yapıldı. GitHub API ile durum ve [SIS Board](https://github.com/users/ibrahimAcar20/projects/1/views/2) görünümü doğrulandı. Hocanın erişimi teslimden önce kontrol edilmeli.

### 15 Aralık 2026 — Issue #1, Docker geliştirme ortamı

- Dockerfile ve .dockerignore hazırlandı. Debian bookworm-slim tabanlı geliştirme imajı `docker build -t sis-dev:local .` ile ARM64 üzerinde oluşturuldu. /app altında yalnızca beklenen 8 proje dosyası bulundu.
- Ağsız geçici container içinde CMake 3.25.1 ve g++ 12.2.0 ile C++17 örneği derlendi. pkg-config libpqxx 6.4.5 buldu. ldd bağlantıyı doğruladı ve örnek `Student ID = 42` yazdı. Bu ortam kontrolü 8–10 uygulama testine dahil değil.
- Uygulama ve CMake hedefi henüz boş olduğu için imaj Bash ile açılıyor. CLI hazır olduğunda derleme ve çalıştırma aşamalarını ayırıp giriş komutunu güncelle. PostgreSQL bağlantısı henüz sınanmadı. Issue #1 açık ve In Progress.

- Docker Desktop bağlantısı `docker version` ile doğrulandı (desktop-linux, Engine 29.10.1). `docker image inspect` yerel sis-dev:local imajını doğruladı. Henüz sis-app veya sis-db container'ı yok.

- Docker geliştirme ortamı ffd9c0a ile feature/docker-bash-setup dalına gönderildi. git ls-remote ile uzak commit doğrulandı. main ve develop 6aa7f75 üzerinde kaldı.

### 15 Aralık 2026 — Issue #1, start.sh ilk aşaması

- scripts/start.sh Docker erişimini kontrol ediyor. .env yoksa yalnızca ağ ve volume adları için .env.example kullanılıyor. Bash komutları olarak çalıştırılmadan okunan adlar doğrulanıyor. Kaynaklarda sis.project etiketi ve sürücü kontrol ediliyor.
- Docker Desktop üzerinde sis-net (bridge) ve sis-data (local) oluşturuldu. Proje kökünden ve scripts dizininden çalıştırıldığında docker inspect ile ağ kimliğinin ve volume oluşturma zamanının aynı kaldığı doğrulandı. Ağa bağlı container yok. Veritabanı kalıcılığı henüz test edilmedi.
- Bash 3.2 ile sözdizimi kontrolü ve ShellCheck geçti. Geçici yapılandırmalarla geçersiz ağ adı, eksik volume adı ve Docker bağlantı hatası denendi. Üçünde de script hata koduyla durdu.

- İlk aşama `1c91803` ile feature/docker-bash-setup dalına gönderildi. git ls-remote ile doğrulandı. main ve develop hâlâ `6aa7f75` üzerinde.

### 15 Aralık 2026 — Issue #1, PostgreSQL

- Yerel start.sh, resmî postgres:latest (19.0, ARM64) ile sis-db başlatıyor. sis-data, /var/lib/postgresql dizinine bağlı. Mac üzerinde port yayımlanmıyor. Parola proje dışında ~/.config/sis/sis-data.password dosyasında tutuluyor (600). Bu dosyayı volume ile birlikte koru. Container dosyayı salt okunur kullanıyor.
- pg_isready için 60 saniyelik bekleme ve ardından SELECT 1 kontrolü geçti. Ayrı bir geçici container sis-net üzerinden sis-db adına bağlandı ve current_database() ile current_user() sonuçları sis ve sis_admin oldu.
- İlk tekrar denemesi Docker Desktop’ın /host_mnt ön eki nedeniyle durdu. Yol kontrolü düzeltildi. docker stop sonrası betikle yeniden başlatma ve tekrar çalıştırma geçti. Container kimliği ve pg_control_system() içindeki sistem kimliği değişmedi. Öğrenci kaydıyla kalıcılık sınaması henüz yapılmadı.
- start.sh için bash -n ve ShellCheck geçti. git diff --check temiz. Toplu ShellCheck kontrolünde henüz boş olan stop.sh, status.sh, reset.sh ve push.sh için SC2148 alındı. Bu kontroller uygulama testlerine dahil değil. sis-db çalışıyor, kalıcı sis-app henüz yok. Issue #1 açık ve In Progress.

### 15 Aralık 2026 — Issue #1, iki container ve Bash

- PostgreSQL aşaması 47153d2 ile feature/docker-bash-setup dalına gönderildi. git ls-remote ile doğrulandı. Issue açık ve panoda In Progress.
- Yerel common.sh yapılandırma ve sahiplik kontrollerini paylaştırıyor. start.sh sis-app geliştirme container’ını sis-net ağına ekliyor. Geçici C++17/libpqxx programı sis-db üzerinden SELECT ile 42 döndürdü. CLI henüz geliştirilmedi.
- stop.sh ve start.sh ikişer kez çalıştırıldı. status.sh önce iki durmuş, sonra iki çalışan container gösterdi. Yeniden başlatma sonrası aynı sorgu geçti. Bu test kayıt kalıcılığını doğrulamıyor.
- İlk sis-app 30 saniye sonunda 137 ile kapandı. Yeni container’lar için --init eklendi. Ayrı denemede SIGTERM ile 0,11 saniyede kapandı (143). Mevcut sis-app eski ayarla çalışıyor.
- Altı Bash dosyası bash -n ve shellcheck -x kontrolünden geçti. reset.sh ve push.sh argümansız çalışmayı reddetti. Gerçek yeniden oluşturma ve Docker Hub yayını yapılmadı. reset.sh volume ve parola dosyasını koruyacak şekilde tasarlandı.
- 15 Aralık 2026 — 7. commit için altı Bash dosyasında sözdizimi, ShellCheck ve git diff --check başarılı. status.sh iki container’ın çalıştığını ve PostgreSQL’in bağlantı kabul ettiğini doğruladı. Issue #1 açık.

### 15 Aralık 2026 — Issue #1, veri kalıcılığı

- 7. commit `c4ae370` GitHub'daki feature/docker-bash-setup dalında doğrulandı. Issue #1 açık ve In Progress.
- Ayrı bir Docker ağında, geçici bir named volume ile çalıştırılan PostgreSQL'e psql üzerinden persistence_probe tablosunda 42 numaralı örnek kayıt eklendi. stop.sh ve start.sh sonrasında, ardından reset.sh --recreate sonrasında aynı kayıt okundu. İki container'ın kimliği değişti, volume oluşturma zamanı aynı kaldı.
- Yeni uygulama container’ı --init ile SIGTERM aldı (143), PostgreSQL normal kapandı (0). Geçici Docker kaynakları temizlendi. Asıl sis-app ve sis-db kimlikleri değişmedi, status.sh bağlantıyı doğruladı. Bu bir altyapı testi. CLI üzerinden öğrenci işlemleri ve Docker Hub yayını henüz sınanmadı.
### 16 Aralık 2026 — C++ öğrenci uygulaması

- Aktif dal `feature/student-cli`, Docker altyapısını içeren `c4ae370` üzerinden oluşturuldu. GitHub kontrolünde yalnızca Docker Issue #1 açık ve In Progress durumundaydı. C++ için ayrı Issue henüz açılmadı.
- CMake, C++17 ve libpqxx ile sis uygulaması derlendi. Öğrenci numarası baştaki sıfırları korumak için 1–12 basamaklı metin. Ad ve bölüm en fazla 100 karakter. Alanlar resmî yönerge geldiğinde karşılaştırılacak.
- Özel karakterler parametreli sorgularla aktarılıyor. Başarıda commit, hata durumunda transaction nesnesinin ömrü bitince rollback uygulanıyor. Günlükler standart hata akışında UTC zaman, işlem ve sonuç koduyla tutuluyor. Kalıcı günlük dosyası oluşturulmuyor.
- Geçici PostgreSQL container'ında 10 CTest geçti. CRUD, bulunamayan kayıt, mükerrer numara, iki yazmanın geri alınması, numara ve metin doğrulaması, özel karakterler kontrol edildi. CLI ile tekrar init, onaysız silme, hatalı bağlantı ve günlük çıktıları ayrıca denendi. Asıl sis veritabanında init ve list çalıştı, tabloda 0 kayıt var.
- Çalıştırma sırası `./scripts/start.sh`, `./scripts/sis.sh build`, `./scripts/sis.sh init`, `./scripts/sis.sh list`. Kaynak değiştiğinde veya container yeniden oluşturulduğunda build tekrarlanır. `./scripts/sis.sh test` geçici tablolar kullanır. Örnek ekleme komutu `./scripts/sis.sh add 001 "İpek Kaya" "Yazılım"`. Silmek için `delete 001 --confirm` gerekir.
- **Sıradaki iş** — GitHub incelemelerini planla. Docker imajında CLI derlemesini ve CI testlerini otomatikleştir. Docker Hub yayını, belgeler ve demo hazırlığı bekliyor.

### 16 Aralık 2026 — GitHub görevleri ve taslak PR

- [Taslak PR #2](https://github.com/ibrahimAcar20/System-Programing/pull/2) Docker ve Bash için feature/docker-bash-setup dalından develop dalına açıldı. Issue #1 ile ilişkili. 12 dosya, 0 inceleme. Birleştirme yapılmadı.
- [SIS Board](https://github.com/users/ibrahimAcar20/projects/1/views/2) üzerinde #1 In Progress. C++ incelemesi #3, GitHub Actions #4, Docker Hub #5 ve belgeler/demo #6 Todo. GitHub CLI ile görev ve pano kayıtları doğrulandı.
- Sıradaki iş #2 için gerçek inceleme. C++ dalı Docker değişikliklerini içerdiğinden Docker PR'ı birleştikten sonra develop ile C++ farkını yeniden kontrol et. #4 için CI hazırlığı paralel ilerleyebilir.

### 16 Aralık 2026 — Issue #4, GitHub Actions

- Yerel `feature/ci` dalı öğrenci uygulamasının 5f25bfe sürümünden açıldı. İş akışı feature dallarına, develop ve main'e gönderimlerde ve develop ya da main hedefli PR'larda çalışacak. Depo erişimi salt okunur. Docker Hub yayını kapsam dışında.
- actionlint, Bash sözdizimi, ShellCheck ve git diff --check geçti. Ayrı Docker kaynaklarında mevcut geliştirme imajı kullanılarak CMake derlemesi, 10/10 CTest ve örnek öğrenci ekleme/listeleme doğrulandı. Geçici ortamda kasıtlı test hatası ve boş test kümesi ayrı ayrı 8 çıkış kodu verdi. Bu denemeler proje testlerini değiştirmedi.
- #4 panoda In Progress olarak doğrulandı. 9. commit `cf32194` feature/ci dalına gönderildi. 16 Aralık 2026 tarihinde [GitHub Actions çalışması](https://github.com/ibrahimAcar20/System-Programing/actions/runs/49855444039) başarılı oldu. verify işi 33 saniyede tamamlandı. GitHub kayıtlarında Bash, PostgreSQL, CMake, 10/10 CTest ve CLI ekleme/listeleme adımları doğrulandı.
- Sıradaki iş, #2 incelemesi ve bağımlı dalların develop akışına alınması. Docker Hub yayını ve CD henüz yapılmadı.

### 16 Aralık 2026 — Issue #5, Docker yayın imajı

- Yerel `feature/docker-release` dalı `cf32194` üzerinden açıldı. Dockerfile geliştirme, derleme ve çalıştırma aşamalarına ayrıldı. start.sh geliştirme hedefini seçiyor. Yayın imajı varsayılan olarak yetkisiz kullanıcıyla CLI yardımını açıyor.
- `./scripts/push.sh --check` yayın yapmadan imajı oluşturdu. ARM64 üzerinde ShellCheck, actionlint, 10 CTest ve geçici PostgreSQL üzerinden örnek öğrenci okuma geçti. Çalıştırma imajında g++, /app/src ve parola dosyası yoktu. Sürümsüz latest etiketi reddedildi.
- Actions yayını yalnızca main üzerinde elle başlatılan, publish seçili ve vX.Y.Z sürümü girilmiş başarılı çalışmaya bağlı. DOCKERHUB_USERNAME ve DOCKERHUB_REPOSITORY değişkenleri ile DOCKERHUB_TOKEN sırrı gerekiyor. Docker Hub yayını ve anonim çekme henüz doğrulanmadı.

### 16 Aralık 2026 — Issue #6, kurulum ve demo

- README.md, INSTALL.md ve MANUAL.md yerelde hazırlandı. Lisans seçimi açık, LICENSE boş. #6 panoda Todo olarak kaldı.
- Ayrı Docker ağı, container'lar ve volume ile mevcut geliştirme imajından yeniden derlendi. 00942 numaralı örnek kayıt eklendi, mükerrer ekleme 4 koduyla reddedildi. Güncellenen bölüm durdurma ve başlatmadan sonra korundu. 10/10 test geçti. Onaysız silme 2 döndürdü ve kaydı korudu. Onaylı silme sonrası geçici tabloda 0 kayıt doğrulandı.
- Docker ve belge değişiklikleri feature/docker-release dalında. 17 Aralık için sıradaki işler #2 incelemesi, lisans seçimi, Docker Hub hedefi ve onay sonrası yayın ile temiz imaj çekme denemesi. Teslim saatini Blackboard üzerinden doğrula.

### 17 Aralık 2026 — Teslim denemesi ve incelemeler

- #2 Docker, #7 öğrenci CLI, #8 CI ve #9 yayın imajı ile belgeler için develop hedefli taslak PR'lar. Önceki dalın değişiklikleri sonraki dalda da bulunduğundan bu sırayla incelenmeli. GitHub incelemesi ve birleştirme bekleniyor.
- #1, #3, #4, #5 ve #6 panoda In Progress. Doğrulama ayrıntıları docs/DOGRULAMA.md içinde. Yerel ARM64 imaj arşivi docker load ile açıldı. Docker Hub yayını ertelendi.
- Wiki için 11 Markdown dosyası hazırlandı. Wiki Git deposu bulunamadığı için yayımlanamadı. Lisans kararı ve güncel Blackboard yönergesi bekleniyor. 2025 tarihli duyuru kopyası 2026 teslim tarihini doğrulamıyor.
- Sıradaki işler gerçek inceleme, onaylı birleştirme, Wiki açılışı, lisans ve yayın kararı, README imaj bağlantısı ve teslim kontrolü.

### 17 Aralık 2026 — #10, yeniden oluşturma öncesi doğrulama

- feature/safe-reset dalında iki container durdurulmadan önce ağ, salt okunur parola bağlantısı ve volume denetleniyor. Yanlış etiketli veya yanlış ağdaki kaynaklarla devam edilmiyor.
- Ayrı bir test ağında yanlış yapılandırma reddedildi. Kimlikler ve başlatma zamanları aynı kaldı. Doğru yapılandırma ile yeniden oluşturma sonrasında örnek kayıt hem geliştirme hem yayın imajında okundu. 10 CTest, ShellCheck ve actionlint geçti. GitHub Actions iş akışına aynı ağ ve kalıcılık kontrolü eklendi.
- Sıradaki adım yeni kontrolü GitHub üzerinde doğrulamak. Yönergeyle uyumlu gerçek inceleme ve Wiki başlangıcı bekleniyor.

### 17 Aralık 2026 — GitHub doğrulaması

- #10 kartı In Progress. 978a79a düzeltmesi develop hedefli [taslak #11](https://github.com/ibrahimAcar20/System-Programing/pull/11) içinde. Push 50042704309 ve PR 50042716602 kontrolleri başarılı. 10/10 CTest geçti ve yanlış ağda reset işlemi durdu. İnceleme sırası #2, #7, #8, #9, #11.
- [Wiki](https://github.com/ibrahimAcar20/System-Programing/wiki) açıldı. Ana sayfa ve 10 rehberin commit kimliği 8e1fe26 uzak Wiki deposunda doğrulandı. Ana sayfa oturumsuz erişime açık.
- Yönergeye uygun inceleme bekleniyor. Henüz merge veya Docker Hub yayını yapılmadı. Sonraki aşamada gerçek inceleme kaydı ve birleştirme onayı gerekiyor.

### 17 Aralık 2026 — Yönerge karşılaştırması ve taslak #14

- Word §11 tüm proje için büyük harfli öğrenci numarası, ad ve soyad içeren ZIP istiyor. Blackboard ayrıca depo ve gerekli bağlantıları istiyor. Her iki kaynakta 18 Aralık 2025 yazıyor. Bu dönem için kesin tarih ve saat doğrulanmadı. Hesapların okul e-postasıyla açılmış olması zorunlu.
- #12 ve #13 ile eski kayıtları koruyan soyad ve e-posta sütunları, e-posta doğrulaması ve kısmi güncelleme eklendi. Başlangıç otomatik derliyor ve tabloyu hazırlıyor. Stop ağı ve iki container’ı kaldırıp volume’u koruyor. Tam silme yalnızca açık purge seçeneği ve doğru volume adıyla çalışıyor.
- Yalıtılmış ortamda iki başlangıç ve iki durdurma, kalıcılık, geçersiz e-posta, yeniden oluşturma, hatalı silme onayının reddi ve geçici volume temizliği geçti. ShellCheck, actionlint ve yerel ARM64 imaj derlemesi geçti. [Actions](https://github.com/ibrahimAcar20/System-Programing/actions/runs/50062330188) 10/10 CTest ve hatalı e-postanın günlüğe yazılmadığını doğruladı. [PR koşusu](https://github.com/ibrahimAcar20/System-Programing/actions/runs/50062339141) başarılı.
- feature/student-fields-lifecycle dalındaki #14 önceki beş PR’a bağlı. Sekiz görev SIS v1.0 kilometre taşında. Wiki 3e53e08 ile haftalık not ve komutlar güncellendi. Sunum PDF ve demo soru listesi docs altında.
- Sırada gerçek öz incelemeler, onaylı birleştirme, v1.0 etiketi, okul hesabıyla sis-project-app için v1.0 ve latest yayını, anonim indirme, README bağlantısı ve güncel teslim paketi var. Docker Hub ve Blackboard gönderilmedi.

- Doğrulama raporu c895e6e ile güncellendi. Öğrenci kararıyla LICENSE şimdilik boş. Son push 50062747724 ve PR 50062755991 başarılı. PR günlüğü 10/10 CTest gösteriyor. Yerel ZIP adayında izlenen proje dosyaları, sunum ve demo var.

### 17 Aralık 2026 — Kaynak ZIP denemesi ve teknik inceleme notları

- c895e6e sürümünün teslim ZIP’i ayrı bir dizine açıldı. Geçici ağ, iki container ve ayrı volume ile ShellCheck, iki başlangıç, durum sorgusu ve 10/10 CTest geçti. Örnek öğrenci eklendi, e-postası değiştirildi. Durdurma ve yeniden başlatmadan sonra güncel adres listede bulundu. Örnek silindi ve test kaynakları temizlendi.
- #2 ve #11. İlk sürüm yeniden oluştururken yalnızca veritabanı volume’unu doğruluyordu. #11 iki container’ın ağını ve bağlı parola dosyasını da kontrol ediyor. #14 bu denetimleri stop.sh içine taşıyor.
- #7 ve #14. İşlem commit edilmeden kapanırsa PostgreSQL yazmaları geri alır. Eski şemada ayrı soyad ve e-posta yoktu. #14 mevcut satırları koruyup eksik sütunları ekliyor.
- #8 ve #9. Derleme ve test ile imaj yayını ayrı. Yerel imaj kontrolü herkese açık indirmeyi kanıtlamaz. Yayın ve anonim çekme bekliyor.
- Bu teknik notlar öğrenci öz incelemesi olarak sayılmadı. Sonraki adım PR kontrol listelerini öğrenciyle gözden geçirmek.

### 17 Aralık 2026 — Docker Hub yayını (#5)

- Öğrenci okul e-postası kullanımını ve herkese açık yayını onayladı. 6736479 kaynaklarından Buildx ile Linux AMD64 ve ARM64 için runtime imajı üretildi. İki mimaride yardım çıktısı doğrulandı.
- [Docker Hub · ibrahimacr20/sis-project-app](https://hub.docker.com/r/ibrahimacr20/sis-project-app) üzerinde v1.0 ve latest aynı dizini gösteriyor. Digest `sha256:0384239c5089f82dbf30ef2ba5a967380562e22a9e1a04e1309b9361ac638bb6`. Docker Hub API oturumsuz yanıt verdi. Boş Docker ayarlarıyla iki pull ve yardım testi geçti. Katmanlar yerel önbellekteydi.
- Eski üç sütunlu tabloda list ilk denemede 6 döndürdü. start.sh eksik sütunları ekledi. Önceki üç alanın sıralı özeti değişmedi. Yayımlanan imajla list 0 döndürdü ve 10/10 CTest geçti.
- Sırada öz incelemeler ve onaylı birleştirme var. Docker etiketi ile Git sürüm etiketi ayrı işlemlerdir.

### 17 Aralık 2026 — İlk iki PR’ın ayrı ortamda doğrulanması

- Altı taslak develop hedefli. #8, #9, #11 ve #14 için ikişer başarılı kontrol görünüyor. #2 ve #7 CI kurulmadan önce oluşturuldu. #5 kapalı ve panoda Done.
- Git arşivlerinden c4ae370, 5f25bfe ve 850fe62 sürümleri ayrı klasörlere açıldı. Üçünde ShellCheck geçti. Denemeye özel ağ, volume ve container adları kullanıldı.
- #2 üzerinde ikinci start sonrası iki container kimliği ve başlangıç zamanı korundu. stop sonrasında ikisi de exited durumundaydı ve ağ hâlâ vardı. #7 ile aynı ortam yeniden başlatıldı, derleme ve 10/10 CTest geçti. #14 stop ağı kaldırdı, volume korundu. Yalnızca deneme volume’u temizlendi.
- Bunlar teknik doğrulama sonuçlarıdır. Sıradaki iş öğrencinin #2 için başlangıç ve kalıcılık davranışını kendi sözleriyle değerlendirmesi. Birleştirme yapılmadı.

### 17 Aralık 2026 — Teslim öncesi denetim

- Word §6–12 ile GitHub ve ZIP karşılaştırıldı. ZIP içindeki 29 dosya 850fe62 ile birebir aynı. Ayrı ortamda ShellCheck, iki kez başlatma, 10/10 CTest, CRUD, geçersiz e-posta ve yeniden başlatma sonrası veri kalıcılığı geçti. Docker Hub iki etiket için aynı AMD64/ARM64 imaj dizinini döndürdü.
- Ek testler üç açık nokta gösterdi. Kaynakları eksik kopyada başlangıç hatası iki yeni container’ı çalışır bıraktı. İkinci purge olmayan volume için hata verdi. Sadece U+00A0 içeren ad kabul edildi. Test kaynakları temizlendi. Sırada bu durumlar için güvenli düzeltme ve regresyon testleri var.
- main ve develop hâlâ 6aa7f75 üzerindeki boş dosyaları içeriyor. PR’lar taslak, öz incelemeler bekliyor. Git v1.0 etiketi yok. Pano özel. Blackboard tarihi ve teslimi doğrulanmadı. Bu denetim sırasında kod veya uzak depo değiştirilmedi.

### 17 Aralık 2026 — Denetim bulgularının giderilmesi (#12, #13)

- start.sh bu çağrının oluşturduğu container ve ağ kimliklerini saklıyor. EXIT tuzağı başarısızlık durumunda sadece bunları temizliyor. Kalıcı volume ve parola dosyası korunuyor. Eksik kaynaklarla yapılan iki ayrı denemede yeni container ve ağ kaldırıldı, mevcut container kimlikleri, başlangıç zamanları ve örnek satır korundu.
- reset.sh doğrulanmış adla ikinci purge çağrısında 0 döndürdü. Yanlış ad reddedildi. Docker listeleme hatası kaynağın yokluğu olarak yorumlanmıyor.
- Ad, soyad ve bölümde yalnızca Unicode boşluklarından oluşan girişler reddedildi. İki kelime arasındaki boşluğu içeren geçerli ad kabul edildi. CTest 10/10, ShellCheck ve actionlint geçti. ARM64 ve AMD64 yerel çalışma imajları U+00A0 için 2 döndürdü.
- b1a064c için Actions 50108394561 ve 50108410727 geçti. Onayla v1.0 ve latest güncellendi. Docker Hub API her iki etikette AMD64 ve ARM64 için aynı imaj dizinini gösterdi. Yeni digest `sha256:3b8ede60a123daf92683cb71be3e148d7a328caf2d94fd72aea29e77f3c04712`. Boş Docker ayarlarıyla pull başarılı oldu, yerel katmanlar önbellekteydi. İki etikette de U+00A0 reddedildi. v1.0 PostgreSQL listelemesi başarılı oldu.
- ARM64 arşivi ve teslim adayı yenilendi. ZIP içindeki 29 dosya b1a064c ile karşılaştırıldı. Sonraki aşama öz inceleme ve birleştirme onayı.

### 17 Aralık 2026 — Güncel ZIP ve uzak depo kontrolü

- Teslim ZIP’indeki 29 dosya b1a064c ile aynı. Ayrı ağda Bash sözdizimi ve ShellCheck, iki başlangıç, 10/10 CTest, CRUD, mükerrer numara, özel boşluk, geçersiz e-posta, onaysız silme ve olmayan kaydı silme kontrolleri geçti. Güncel bölüm ve adres hem stop/start hem --recreate sonrasında okundu. Geçici volume için iki purge çağrısı da başarılı oldu.
- Docker Hub iki etikette de aynı AMD64 ve ARM64 dizinini döndürdü. Uzak main ve develop hâlâ 6aa7f75 üzerinde, 21 dosya boş. Git v1.0 etiketi yok. Altı PR taslak, kayıtlı inceleme yok. Pano özel. Sırada öz inceleme ve onaylı birleştirme, ardından son dal ve teslim doğrulaması var.

### 17 Aralık 2026 — Yayın öncesi inceleme

- SIS panosu herkese açıldı ve görünürlük GitHub üzerinden doğrulandı. Altı dalın teknik incelemesinde ilk stop davranışı için #11 ve #14, öğrenci alanları ve sürüm etiketi için #14 kontrol edildi. Kişisel öz incelemeler ayrıca kaydedilmeli.
- ShellCheck ve 10 CTest geçti. İzole bir başarısız CTest örneği 8 döndürdü ve sonraki adım çalışmadı. README kaynakları ve doğrulama raporu güncellendi. LICENSE sahibinin kararıyla boş kalıyor.
- Sırada PR kontrolleri, sırayla birleştirme ve main üzerinden sürüm doğrulaması var.

## Aralık 2026 takvimi

15 Aralık kararıyla çalışma üç güne planlandı. 18 Aralık çalışma planına dahil değil. Blackboard’daki kesin son tarih ve saat henüz doğrulanmadı. Her gün ilgili testleri ve GitHub incelemelerini o işin parçası olarak yürüt.

| Gün | Plan |
| --- | --- |
| 15 Aralık | Docker, PostgreSQL, Bash, iki container arasında bağlantı ve yeniden başlatma kontrolleri |
| 16 Aralık | C++ CLI, CMake, libpqxx, CRUD, transaction, doğrulama, günlükleme ve uygulama testleri |
| 17 Aralık | Testleri tamamla, CI/CD, Docker Hub, belgeler, kod incelemeleri, canlı demo provası ve teslim |

## GitHub süreci — 20 puan

Word yönergesi §6–7 asgari sayıları doğruluyor. Her PR için öz inceleme listesi gerekli, akran incelemesi isteğe bağlı. §10 puan tablosu beş ölçüt sayarken §7 ayrıca 15 pano güncellemesi istiyor.

| Etkinlik | Hedef | Son kontrol |
| --- | ---: | --- |
| Commit | 20 | b1a064c itibarıyla 23 |
| Issue | 8 | 8 açıldı, 6 tamamlandı, #3 ve #6 açık |
| Pull Request | 6 | 6 taslak (#2, #7–#9, #11, #14) |
| Kod incelemesi | 5 | 6 PR için kontrol listesi var, kişisel öz incelemeler teyit bekliyor |
| Wiki sayfası veya güncellemesi | 10 | 12 sayfa, 4 Wiki commit’i ve toplam 22 sayfa değişikliği. Düzenleme sayım yöntemi belirsiz. |
| Project Board güncellemesi | 15 | Pano açık, 6 Done, 3 In Progress. Puanlama sayımı teyit bekliyor. |

## Teslim kontrol listesi

### Bash ve Docker — 15 puan

- [x] .gitignore ve güvenli .env.example şablonu
- [x] Dockerfile, ayrı uygulama ve postgres:latest container'ları, özel bridge ağ ve named volume
- [x] Docker Compose kullanmadan start.sh, stop.sh, reset.sh, status.sh ve push.sh
- [x] set -euo pipefail, .env okuma, hazır olma kontrolü ve ShellCheck
- [x] Hata halinde yeni kaynakların temizliği ve tekrarlı purge davranışı
- [x] Yeniden başlatma sonrası verilerin korunduğunu doğrula

### C++ ve testler — 25 puan

- [x] C++11 veya üstü, CMake, libpqxx ve PostgreSQL bağlantısı
- [x] Komut satırında add, list, update ve delete
- [x] Başarılı işlemde commit, başarısız işlemde rollback
- [x] Giriş doğrulama, hata yönetimi ve günlükleme
- [x] 8–10 birim veya entegrasyon testi ve sonuçları

### CI/CD, Docker Hub ve belgeler — 10 puan

- [x] GitHub Actions ile derleme ve test
- [ ] İsteğe bağlı Actions yayın adımı denenmedi. Docker Hub yayını yerel Buildx ile yapıldı.
- [x] Herkese açık Docker Hub imajını çekip çalıştırma
- [ ] README.md, INSTALL.md, MANUAL.md ve LICENSE

### Sunum ve canlı demo — 30 puan

- [ ] Her geliştirme aşamasında kodu açıklama pratiği
- [x] Temiz başlangıç, CRUD, hatalı giriş, rollback ve veri kalıcılığı demosu
- [ ] Süreli prova ve hoca soruları

### Teslim

- [ ] Kesin son tarihi ve istenen teslim biçimini doğrula
- [ ] Blackboard teslimini tamamla ve teslim kaydını kontrol et
