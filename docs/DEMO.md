# Canlı demo ve soru provası

[Sunum](SIS-Sunum.pdf) · [Komutların tamamı](../MANUAL.md)

Örnek veri tabanı kullan. Başlamadan önce Docker çalışmalı. Sunumda gerçek öğrenci kayıtlarını gösterme.

| Süre | Gösterilecek adım | Beklenen sonuç |
| --- | --- | --- |
| 0–1 dk | `./scripts/start.sh` komutunu iki kez çalıştır. Ardından `./scripts/status.sh` çalıştır. | İki container çalışır. Ağ ve volume adları görünür. |
| 1–2 dk | `./scripts/sis.sh list` ile boş bir numara seç. Kılavuzdan öğrenci ekle, sonra aynı numarayla yeniden dene. | İlk kayıt korunur. İkinci ekleme 4 kodunu döndürür. |
| 2–3 dk | E-postayı güncelle. Sonra geçersiz bir adres dene ve tekrar listele. | Son geçerli adres görünür. |
| 3–4 dk | `./scripts/stop.sh` ve `./scripts/start.sh` çalıştır, sonra listele. | Yeni container aynı volume üzerinden örnek kaydı okur. |
| 4–5 dk | `./scripts/sis.sh test` çalıştır. Sonra yalnızca kendi örnek kaydını onayla sil ve listele. | On test geçer. Demo kaydı artık görünmez. |

## Olası sorular

**Neden iki container var?** Uygulama ve veritabanı ayrı güncellenebilir. Uygulama, özel ağdaki veritabanını adıyla bulur.

**pg_isready neden tek başına yeterli olmayabilir?** Sunucunun bağlantı kabul ettiğini bildirir. SELECT 1 ile hedef veritabanına oturum açılabildiğini de doğrularız.

**Tekrarlı ekleme rollback kanıtı mı?** Tek başına yetersizdir. Rollback testinde aynı transaction içinde önce geçerli, sonra mükerrer bir satır eklenir. Yeni sorgu ilk eklemenin de geri alındığını gösterir.

**SQL parametreleri ne işe yarar?** Sorgu ile değerleri ayrı göndeririz. O'Neil gibi kesme işareti içeren adlar sorgunun yapısını değiştirmez.

**İmaj ve volume arasındaki fark nedir?** İmaj, container oluşturmak için kullanılan programı ve bağımlılıkları içerir. Volume ise PostgreSQL'in değişen verilerini saklar.
