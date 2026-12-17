# SIS sürüm doğrulaması · 17 Aralık 2026

## Son kod değişiklikleri ve teslim denemesi

[Kaynak b1a064c](https://github.com/ibrahimAcar20/System-Programing/tree/b1a064c) · [Dal kontrolleri](https://github.com/ibrahimAcar20/System-Programing/actions/runs/50108394561) · [PR kontrolleri](https://github.com/ibrahimAcar20/System-Programing/actions/runs/50108410727)

Teslim arşivinden açılan uygulama ayrı bir Docker ağı ve volume üzerinde sınandı. On test geçti. Mükerrer numara, yalnızca özel boşluk içeren ad, hatalı e-posta ve onaysız silme reddedildi. Güncel bölüm ve e-posta hem yeniden başlatma hem de container’ları yeniden oluşturma sonrasında korundu.

Eksik kaynaklarla derleme başarısız olduğunda başlangıç betiği yalnızca kendi oluşturduğu container’ları ve ağı kaldırdı. Önceden çalışan iki container’ın kimlikleri ve başlangıç zamanları aynı kaldı. Geçici volume için ikinci sıfırlama çağrısı başarıyla sonuçlandı.

[Docker Hub etiketleri](https://hub.docker.com/r/ibrahimacr20/sis-project-app/tags) için doğrulanan AMD64 ve ARM64 imaj dizini aşağıdadır. Etiket daha sonra değişirse aynı sürümü seçmek için bu kimlik kullanılabilir.

```bash
docker run --rm --network none ibrahimacr20/sis-project-app@sha256:3b8ede60a123daf92683cb71be3e148d7a328caf2d94fd72aea29e77f3c04712 --help
```

## Beş alanlı sürümün ilk denemesi

[Kaynak 4a80dbc](https://github.com/ibrahimAcar20/System-Programing/tree/4a80dbc) · [Dal kontrolleri](https://github.com/ibrahimAcar20/System-Programing/actions/runs/50062330188) · [PR kontrolleri](https://github.com/ibrahimAcar20/System-Programing/actions/runs/50062339141)

10 CTest senaryosu geçti. Ayrıca CI, hatalı e-posta için çıkış kodu 2 döndüğünü, günlüğe adresin yazılmadığını ve kayıtlı adresin değişmediğini doğruladı. Geçici ortamda iki başlatma, iki durdurma ve aynı veriyi yeniden okuma başarılı oldu. Tam temizleme yalnızca geçici test kaynaklarında denendi. Bu koşudan sonra [Docker Hub · ibrahimacr20/sis-project-app](https://hub.docker.com/r/ibrahimacr20/sis-project-app) üzerinde v1.0 ve latest yayımlandı. İki etiketin anonim erişimi ve v1.0 ile PostgreSQL listelemesi doğrulandı.

## Önceki sürümün arşiv denemesi

[Kaynak sürümü](https://github.com/ibrahimAcar20/System-Programing/tree/e5f6841) · [GitHub Actions sonucu](https://github.com/ibrahimAcar20/System-Programing/actions/runs/49859891770) · [Kurulum](../INSTALL.md) · [Canlı demo](../MANUAL.md)

### Önceki sürümde doğrulanan davranışlar

| Kontrol | Yöntem | Sonuç |
| --- | --- | --- |
| Derleme | Kaynak ZIP'i ayrı bir dizine açıldı. CMake ile uygulama ve test programı derlendi. | Başarılı |
| PostgreSQL | Özel ağ ve ayrı volume ile geçici veritabanı başlatıldı. | Bağlantı hazır |
| Otomatik testler | CTest ile 10 ayrı senaryo çalıştırıldı. | 10 geçti, 0 başarısız |
| Kalıcılık | Örnek kayıt oluşturuldu, iki container yeniden oluşturuldu ve uygulama yeniden derlendi. | Aynı kayıt listelendi |
| Yayın imajı | Çalıştırma imajındaki CLI aynı geçici veritabanına bağlandı. | Örnek kayıt okundu |
| Taşınabilirlik | Linux ARM64 imajı arşivlendi, Docker'a geri yüklendi ve ağ kapalıyken yardım komutu denendi. | Kullanım bilgisi gösterildi |

Yerel denemede geliştirme imajı önbellekten kullanıldı. GitHub Actions üzerindeki ayrı koşu Docker derlemesini ve yayın imajıyla okumayı doğruladı. Docker Hub'a gönderim bu koşuda atlandı.

## Testlerin kapsamı

| CTest | Kontrol edilen koşul |
| --- | --- |
| add | Eski tablo iki kez güncellenir. Eski kayıt korunur ve yeni ekleme commit sonrasında görünür. |
| list | İki kayıt öğrenci numarası sırasıyla döner. |
| update | Ad, soyad ve bölüm güncellenir. Ardından tek başına e-posta değişir. |
| delete | Silinen kayıt sonraki sorguda görünmez. |
| missing | Var olmayan numarada güncelleme ve silme başarısız olur. |
| duplicate | Aynı numara ikinci defa eklenemez. |
| rollback | İkinci yazma başarısız olunca aynı işlemdeki ilk yazma da geri alınır. |
| invalid_id | Boş, negatif, harf içeren veya fazla uzun numaralar reddedilir. |
| invalid_text | Boş soyad, hatalı e-posta, kontrol karakterleri ve çok uzun alanlar reddedilir. |
| parameters | Kesme işareti ve SQL benzeri içerik veri olarak saklanır. |

## Yeniden doğrulama

Proje kökünde Docker çalışırken aşağıdaki komutları sırayla uygulayın. PostgreSQL testleri yalnızca kendi oturumlarında geçerli tablolar kullanır.

```bash
./scripts/start.sh
./scripts/status.sh
./scripts/sis.sh test
./scripts/push.sh --check
```

Test özeti 10 başarılı senaryo göstermelidir. Son komut yerel imajı derleyip yardım metnini açar. Kalıcılığı elle kontrol etmek için [demo adımlarını](../MANUAL.md) izleyin.
