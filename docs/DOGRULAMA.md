# SIS sürüm doğrulaması · 17 Aralık 2026

[Kaynak sürümü](https://github.com/ibrahimAcar20/System-Programing/tree/e5f6841) · [GitHub Actions sonucu](https://github.com/ibrahimAcar20/System-Programing/actions/runs/49859891770) · [Kurulum](../INSTALL.md) · [Canlı demo](../MANUAL.md)

## Doğrulanan davranışlar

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
| add | Commit sonrasında öğrenci yeni bir sorguda görünür. |
| list | İki kayıt öğrenci numarası sırasıyla döner. |
| update | Numara aynı kalırken ad ve bölüm güncellenir. |
| delete | Silinen kayıt sonraki sorguda görünmez. |
| missing | Var olmayan numarada güncelleme ve silme başarısız olur. |
| duplicate | Aynı numara ikinci defa eklenemez. |
| rollback | İkinci yazma başarısız olunca aynı işlemdeki ilk yazma da geri alınır. |
| invalid_id | Boş, negatif, harf içeren veya fazla uzun numaralar reddedilir. |
| invalid_text | Boş, kontrol karakteri içeren veya fazla uzun alanlar reddedilir. |
| parameters | Kesme işareti ve SQL benzeri içerik veri olarak saklanır. |

## Yeniden doğrulama

Proje kökünde Docker çalışırken aşağıdaki komutları sırayla uygulayın. PostgreSQL testleri yalnızca kendi oturumlarında geçerli tablolar kullanır.

```bash
./scripts/start.sh
./scripts/status.sh
./scripts/sis.sh build
./scripts/sis.sh test
./scripts/push.sh --check
```

Test özeti 10 başarılı senaryo göstermelidir. Son komut yerel imajı derleyip yardım metnini açar. Kalıcılığı elle kontrol etmek için [demo adımlarını](../MANUAL.md) izleyin.
