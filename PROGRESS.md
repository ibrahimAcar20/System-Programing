# SIS ilerleme kaydı

## 15 Aralık 2026 — Mevcut durum

- Aktif dal `feature/docker-bash-setup`. İlk kontrolde main, develop ve feature dalı yerelde ve GitHub'da aynı commit üzerindeydi (`6aa7f75`). GitHub okuma bağlantısı doğrulandı. Yazma yetkisi henüz sınanmadı.
- Öğrencinin bildirdiğine göre MacBook Air M3 üzerinde Homebrew, Docker Desktop, Git, ShellCheck ve VS Code kurulu. GitHub ve Docker Hub hesapları hazır.
- İlk incelemede 21 proje dosyasından yalnızca .gitignore doluydu. Önceden yapılmış 20 satırlık yerel ekleme henüz commit edilmedi.
- AGENTS.md ve PROGRESS.md oluşturuldu. Kalıcı çalışma kuralları ile değişen proje durumu ayrı tutuluyor.
- git check-ignore -v .env çıktısı .gitignore dosyasının 3. satırını gösterdi. git ls-files .env.example ile boş şablonun Git tarafından izlendiği doğrulandı.

- .gitignore ve .env.example hazırlandı. git check-ignore ile .env ve .env.local dışlandı, .env.example istisnası doğrulandı. bash -n ve git diff --check geçti. POSTGRES_PASSWORD boş bırakıldı. Başlatma sırasında parola güvenli biçimde alınmalı.

**Sıradaki iş** — Commit kapsamını onaylat, ardından Dockerfile aşamasına geç. Docker henüz çalıştırılmadı.

## Aralık 2026 takvimi

18 Aralık teslim tarihi tahmini. Blackboard üzerinden kesin tarih ve saati doğrula. 17 Aralık akşamı teslim edilebilir sürüm hedefleniyor. İlerlemeye göre planı güncelle.

| Gün | Plan |
| --- | --- |
| 15 | GitHub süreci, Docker, Bash ve PostgreSQL |
| 16 | C++, CRUD, transaction, doğrulama, hata yönetimi ve logging |
| 17 | Testler, CI/CD, Docker Hub ve belgeler |
| 18 | Son kontroller ve Blackboard teslimi |
| 19 | Kod ve teknoloji tekrarı |
| 20 | Sunum provası ve olası sorular |
| 21 | Sunum ve canlı demo |

## GitHub süreci — 20 puan

Önceki özetteki asgari sayılar resmî yönergeden henüz doğrulanmadı. Sayıları yalnızca kanıtla güncelle.

| Etkinlik | Hedef | İlk kontrol |
| --- | ---: | --- |
| Commit | 20 | Aktif dal geçmişinde 1 |
| Issue | 8 | Kontrol edilmedi |
| Pull Request | 6 | Kontrol edilmedi |
| Kod incelemesi | 5 | Kontrol edilmedi |
| Wiki sayfası veya güncellemesi | 10 | Kontrol edilmedi |
| Project Board güncellemesi | 15 | Kontrol edilmedi |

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
