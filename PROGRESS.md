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
- **Sıradaki iş** — Onayla container’ları yeniden oluşturup kapanışı ve kayıt kalıcılığını doğrula. 16 Aralık'ta CLI ve testler.

## Aralık 2026 takvimi

15 Aralık kararıyla çalışma üç güne planlandı. 18 Aralık çalışma planına dahil değil. Blackboard’daki kesin son tarih ve saat henüz doğrulanmadı. Her gün ilgili testleri ve GitHub incelemelerini o işin parçası olarak yürüt.

| Gün | Plan |
| --- | --- |
| 15 Aralık | Docker, PostgreSQL, Bash, iki container arasında bağlantı ve yeniden başlatma kontrolleri |
| 16 Aralık | C++ CLI, CMake, libpqxx, CRUD, transaction, doğrulama, günlükleme ve uygulama testleri |
| 17 Aralık | Testleri tamamla, CI/CD, Docker Hub, belgeler, kod incelemeleri, canlı demo provası ve teslim |

## GitHub süreci — 20 puan

Önceki özetteki asgari sayılar resmî yönergeden henüz doğrulanmadı. Sayıları yalnızca kanıtla güncelle.

| Etkinlik | Hedef | Son kontrol |
| --- | ---: | --- |
| Commit | 20 | Aktif dal geçmişinde 7 |
| Issue | 8 | 1 açık (#1) |
| Pull Request | 6 | 0 |
| Kod incelemesi | 5 | Kontrol edilmedi |
| Wiki sayfası veya güncellemesi | 10 | Kontrol edilmedi |
| Project Board güncellemesi | 15 | #1 eklendi ve durumu değiştirildi. Puanlama sayımı teyit bekliyor. |

## Teslim kontrol listesi

### Bash ve Docker — 15 puan

- [x] .gitignore ve güvenli .env.example şablonu
- [ ] Dockerfile, ayrı uygulama ve postgres:latest container'ları, özel bridge ağ ve named volume
- [ ] Docker Compose kullanmadan start.sh, stop.sh, reset.sh, status.sh ve push.sh
- [ ] set -euo pipefail, trap, .env okuma, tekrarlı çalıştırma, hazır olma kontrolü ve ShellCheck
- [ ] Yeniden başlatma sonrası verilerin korunduğunu doğrula

### C++ ve testler — 25 puan

- [ ] C++11 veya üstü, CMake, libpqxx ve PostgreSQL bağlantısı
- [ ] Komut satırında add, list, update ve delete
- [ ] Başarılı işlemde commit, başarısız işlemde rollback
- [ ] Giriş doğrulama, hata yönetimi ve günlükleme
- [ ] 8–10 birim veya entegrasyon testi ve sonuçları

### CI/CD, Docker Hub ve belgeler — 10 puan

- [ ] GitHub Actions ile derleme, test ve yayınlama
- [ ] Herkese açık Docker Hub imajını çekip çalıştırma
- [ ] README.md, INSTALL.md, MANUAL.md ve LICENSE

### Sunum ve canlı demo — 30 puan

- [ ] Her geliştirme aşamasında kodu açıklama pratiği
- [ ] Temiz başlangıç, CRUD, hatalı giriş, rollback ve veri kalıcılığı demosu
- [ ] Süreli prova ve hoca soruları

### Teslim

- [ ] Kesin son tarihi ve istenen teslim biçimini doğrula
- [ ] Blackboard teslimini tamamla ve teslim kaydını kontrol et
