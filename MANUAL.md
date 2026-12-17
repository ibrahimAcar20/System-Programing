# Kullanım ve canlı demo

[Kurulum](INSTALL.md) adımlarını tamamlayın. Proje kökünden `./scripts/sis.sh --help` ile komutları görüntüleyin.

## 1. Kayıt ekleme ve listeleme

Önce `./scripts/sis.sh list` ile **00942** numarasının boş olduğunu kontrol edin. Doluysa aşağıdaki tüm adımlarda farklı bir boş numara kullanın. Yalnızca bu demo için eklediğiniz kaydı değiştirin.

```bash
./scripts/sis.sh add 00942 Deniz Kaya "Bilgisayar Mühendisliği" deniz@example.org
./scripts/sis.sh list
```

Numara 1–12 rakamdan oluşur. Baştaki sıfırlar korunur. E-posta için deniz@example.org biçimini kullanın. Ad, soyad ve bölüm 1–100 karakter olmalı, yalnızca boşluk içermemelidir. Birden fazla kelimeyi çift tırnak içine alın. Liste numaraya göre metin sırasındadır.

## 2. Hata ve güncelleme

Aynı numarayı tekrar eklemeyi deneyin. İlk komutun hata vermesi beklenir. `echo $?` son komutun çıkış kodunu gösterir.

```bash
./scripts/sis.sh add 00942 Başka Öğrenci Fizik baska@example.org
echo $?
```

Beklenen kod `4`. Mevcut öğrencinin adı değişmez. İlk komut tüm alanları günceller. İkinci komut yalnızca e-postayı değiştirir.

```bash
./scripts/sis.sh update 00942 Deniz Kaya "Yazılım Mühendisliği" deniz@example.org
./scripts/sis.sh update 00942 --email deniz.kaya@example.org
./scripts/sis.sh list
```

## 3. Kalıcılık ve işlem güvenliği

Bu adım iki container'ı kısa süreliğine durdurur. Devam eden başka bir işlem yokken uygulayın.

```bash
./scripts/stop.sh
./scripts/start.sh
./scripts/sis.sh list
./scripts/sis.sh test
```

Listede güncellenmiş bölüm görünmeli. CTest çıktısında `rollback` dahil 10 testin geçtiğini kontrol edin. PostgreSQL testleri oturuma özel geçici tablolar kullanır.

**Sunum sorusu:** İki öğrenci tek işlemde kaydedilirken ikinci kayıt başarısız olursa ilk kayıt ne olur?

**Örnek cevap:** Rollback testinde önce yeni bir numara, ardından zaten var olan bir numara eklenir. İkinci ekleme hata verince işlem nesnesi commit çağrılmadan kapanır. PostgreSQL ilk eklemeyi de geri alır. Test, yeni bir sorguyla yalnızca başlangıçtaki kaydın kaldığını kontrol eder. Ayrı CLI çağrıları ise ayrı işlemlerdir.

## 4. Onaylı silme

Önce onaysız komutu deneyin. Çıkış kodu `2` olur ve kayıt korunur.

```bash
./scripts/sis.sh delete 00942
echo $?
```

Sadece bu demoda oluşturduğunuz kaydı silmek istiyorsanız numarayı doğrulayıp çalıştırın.

```bash
./scripts/sis.sh delete 00942 --confirm
./scripts/sis.sh list
```

## Sorun giderme

Uygulama günlükleri standart hata akışına UTC zamanıyla yazılır. Örneğin `action=list status=0` listelemenin başarılı olduğunu gösterir. Günlük satırlarında öğrenci adı bulunmaz. Liste çıktısı öğrenci bilgileri içerdiğinden ekran görüntülerinde örnek kayıtlar kullanın.

| Çıkış kodu | Anlamı ve izlenecek yol |
| --- | --- |
| 0 | İşlem başarılı. |
| 2 | Numarayı, alanları, tırnakları ve silme onayını kontrol edin. |
| 3 | Öğrenci bulunamadı. Baştaki sıfırlar dahil numarayı listeden doğrulayın. |
| 4 | Numara kullanımda. Yeni bir numara seçin veya mevcut kaydı güncelleyin. |
| 5 | PostgreSQL bağlantısı kurulamadı. Docker'ı ve `./scripts/status.sh` çıktısını kontrol edin. |
| 6 | SQL hatası. Tablo eksikse `./scripts/sis.sh init` çalıştırın. |
| 7 | Beklenmeyen uygulama hatası. Komutu ve günlükteki işlem adını kontrol edin. |

Bunlar C++ komutlarının kodlarıdır. Bash betikleri, Docker ve CTest kendi hata kodlarını döndürebilir. Derlenmiş program bulunamazsa önce `./scripts/start.sh`, ardından `./scripts/sis.sh build` çalıştırın.
