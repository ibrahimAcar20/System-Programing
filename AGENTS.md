# Student Information System çalışma kuralları

Her yeni oturumda önce PROGRESS.md dosyasını oku. Aktif branch'i ve
çalışma dizinini git status -sb ile kontrol et. Yerel değişiklikleri koru.

## Birlikte çalışma

- Türkçe konuş. Öğrenci üçüncü sınıfta ve sistem programlama, Docker, Bash ve GitHub konularında başlangıç seviyesinde.
- Her aşamada ne yaptığımızı, nedenini, nasıl çalıştığını ve sektördeki kullanımını sade bir örnekle açıkla. Bir sunum sorusu ve kısa örnek cevap ekle.
- Küçük, test edilebilir adımlarla ilerle. Önemli değişikliklerin kapsamını ve etkisini önceden anlatıp onay al. Verilen onayı aynı işlem için tekrar isteme.
- Dosyaları ve GitHub işlemlerini mümkün olduğunca kendin yönet. Yayınlama, push, PR, birleştirme ve veri silme gibi işlemler için açık onay al.
- Token ve şifre isteme, görüntüleme veya proje dosyalarına yazma. Gerçek .env içeriğini yazdırma. .env.example yalnızca güvenli örnekler içersin.
- Her önemli aşamadan sonra PROGRESS.md içinde tarihi, sonucu, doğrulama yöntemini, teknik kararları ve sıradaki işi güncelle. Başarısız ya da doğrulanmamış işleri tamamlandı sayma.

## GitHub

- Depo https://github.com/ibrahimAcar20/System-Programing
- feature/* → develop → main akışını kullan. main ve develop dallarına doğrudan push yasak. Birleştirme için Pull Request ve gerçek kod incelemesi gerekli.
- İşe başlamadan ilgili Issue ve Project Board durumunu kontrol et. Anlamlı değişiklikleri test ederek commit et. PR içinde amacı, ilgili Issue'yu ve test sonuçlarını belirt.
- Yapay commit, geriye dönük tarih, göstermelik inceleme veya sırf sayıyı artıran güncelleme oluşturma. Bireysel projede hangi incelemelerin sayıldığını yönergeden doğrula.
- PROGRESS.md içindeki süreç hedeflerini ve teslim listesini izle. Resmî yönerge sağlandığında önceki özetle karşılaştır ve farklılıkları bildir.

## Teknik sınırlar

- Komut satırı uygulaması için C++11 veya üstü, CMake, PostgreSQL ve libpqxx kullan.
- Öğrenci ekleme, listeleme, güncelleme ve silme işlemlerini destekle. Transaction commit ve rollback davranışını, giriş doğrulamayı, hata yönetimini ve günlüklemeyi test et. Toplam 8–10 birim veya entegrasyon testi hedefle.
- Docker Compose kesinlikle yasak. C++ uygulaması ve PostgreSQL ayrı iki container içinde çalışmalı. Resmî postgres:latest imajı, named volume ve özel bridge ağı kullan.
- scripts altında start.sh, stop.sh, reset.sh, status.sh ve push.sh bulunmalı. set -euo pipefail, trap, güvenli .env okuma, tekrarlı çalıştırma güvenliği ve veritabanı hazır olana kadar bekleme gereksinimlerini ilgili işlemlerde uygula. Tüm scriptleri ShellCheck ile denetle.
- GitHub Actions CI/CD, herkese açık Docker Hub imajı, belgeler, Blackboard teslimi ve canlı demo hazırlığını takip et.
