# Pardus Kullanıcı ve Grup Yönetim Paneli

## 1. Proje Hakkında

Bu proje, Bursa Teknik Üniversitesi Bilgisayar Mühendisliği Bölümü Linux Araçları ve Kabuk Programlama dersi kapsamında geliştirilmiştir.

Projenin amacı, Pardus işletim sisteminde kullanıcı ve grup yönetimi işlemlerinin kolay, kontrollü ve anlaşılır bir şekilde gerçekleştirilmesini sağlayan bir yönetim aracı geliştirmektir.

Proje Bash kabuk programlama dili kullanılarak modüler bir yapıda geliştirilmiştir. Kullanıcılar aynı yönetim işlemlerini üç farklı arayüz üzerinden gerçekleştirebilmektedir:

- CLI: Komut satırı arayüzü
- TUI: Whiptail tabanlı terminal arayüzü
- GUI: Zenity tabanlı grafiksel kullanıcı arayüzü

Üç arayüz de ortak yönetim fonksiyonlarını kullanmaktadır. Böylece kod tekrarının azaltılması, bakım kolaylığı ve tutarlı çalışma sağlanmıştır.

## 2. Proje Özellikleri

### Kullanıcı Yönetimi

- Sistemdeki tüm kullanıcıları listeleme
- Normal kullanıcıları listeleme
- Kullanıcı bilgilerini görüntüleme
- Yeni kullanıcı oluşturma
- Kullanıcı açıklama bilgilerini güncelleme
- Kullanıcı silme
- Kullanıcı parolasını kilitleme
- Kullanıcı parola kilidini açma
- CSV dosyasından toplu kullanıcı oluşturma

### Grup Yönetimi

- Sistemdeki grupları listeleme
- Grup bilgilerini görüntüleme
- Yeni grup oluşturma
- Grup silme
- Kullanıcının üye olduğu grupları görüntüleme
- Kullanıcıyı gruba ekleme
- Kullanıcıyı gruptan çıkarma

### Raporlama

- Normal kullanıcı raporu
- Oturum açma uygunluğu raporu
- Kullanıcı hesap durumları raporu
- Kilitli hesaplar raporu
- Sudo grubu üyelik raporu
- Mevcut kullanıcının sudo yetki raporu
- Genel kullanıcı raporu

### Zamanlanmış Görevler

- Cron ile otomatik kullanıcı raporu oluşturma
- Varsayılan veya özel saat belirleme
- Zamanlanmış görevleri listeleme
- Zamanlanmış raporlama görevini kaldırma
- Rapor ve hata çıktılarının ayrı dosyalara kaydedilmesi

### Güvenlik ve Hata Yönetimi

- Kullanıcı ve grup adı doğrulama
- UID ve GID aralıklarının kontrol edilmesi
- Korunan kullanıcı ve grupların değiştirilmesinin engellenmesi
- Birincil grup kontrolleri
- Yönetim yetkisi kontrolü
- Eksik bağımlılıkların kontrol edilmesi
- Geçersiz parametrelerin kontrol edilmesi
- Tarih ve saat bilgisi içeren işlem kayıtları
- Başarılı ve başarısız işlemler için dönüş kodları

## 3. Kullanılan Teknolojiler

| Teknoloji | Kullanım Amacı |
|---|---|
| Pardus 25.2 | Geliştirme ve test ortamı |
| Bash | Temel programlama dili |
| Zenity | Grafiksel kullanıcı arayüzü |
| Whiptail | Terminal tabanlı kullanıcı arayüzü |
| Cron | Zamanlanmış raporlama |
| AWK | Veri işleme ve raporlama |
| Grep | Veri arama ve filtreleme |
| Git | Sürüm kontrolü |
| GitHub | Kaynak kod yönetimi |
| ShellCheck | Bash kodlarının statik analizi |
| VirtualBox | Sanal geliştirme ortamı |

## 4. Proje Dosya Yapısı

```text
pardus-user-group-manager/
├── arac.sh
├── config.conf
├── README.md
├── .gitignore
├── examples/
│   ├── users.csv
│   └── invalid_users.csv
├── interfaces/
│   ├── cli.sh
│   ├── tui.sh
│   └── gui.sh
├── lib/
│   ├── common.sh
│   ├── users.sh
│   ├── groups.sh
│   ├── reports.sh
│   ├── cron.sh
│   └── logging.sh
├── logs/
├── screenshots/
└── tests/
    ├── run_all_tests.sh
    ├── test_cli.sh
    ├── test_tui.sh
    ├── test_tui_actions.sh
    ├── test_gui.sh
    └── test_cron.sh
```

| Dosya | Görevi |
|---|---|
| arac.sh | Programın başlangıç noktası ve arayüz seçimi |
| config.conf | Genel yapılandırma ayarları |
| lib/common.sh | Ortak doğrulama ve yardımcı fonksiyonlar |
| lib/users.sh | Kullanıcı yönetimi işlemleri |
| lib/groups.sh | Grup yönetimi işlemleri |
| lib/reports.sh | Kullanıcı ve yetki raporları |
| lib/cron.sh | Zamanlanmış görev yönetimi |
| lib/logging.sh | İşlem ve hata kayıtları |
| interfaces/cli.sh | Komut satırı arayüzü |
| interfaces/tui.sh | Whiptail arayüzü |
| interfaces/gui.sh | Zenity arayüzü |
| examples/ | Örnek CSV dosyaları |
| tests/ | Otomatik test dosyaları |
| logs/ | Çalışma sırasında oluşturulan kayıt dosyaları |

## 5. Kurulum

### Sistem Gereksinimleri

- Pardus veya uyumlu Debian tabanlı Linux dağıtımı
- Bash kabuğu
- Git
- Zenity
- Whiptail
- Cron
- Yönetim işlemleri için yetkili kullanıcı hesabı
- GUI kullanımı için grafiksel masaüstü ortamı

Proje Pardus 25.2 işletim sisteminde geliştirilmiş ve test edilmiştir.

### Gerekli Paketlerin Kurulması

```bash
sudo apt update
sudo apt install git zenity whiptail cron shellcheck
```

ShellCheck, geliştirme ve kod kontrolü amacıyla kullanılmaktadır.

### Projenin İndirilmesi

```bash
git clone https://github.com/irempkr/pardus-user-group-manager.git
cd pardus-user-group-manager
```

Depo özel erişimli ise GitHub üzerinden erişim yetkisi gereklidir.

### Çalıştırma İzninin Verilmesi

```bash
chmod +x arac.sh
```

### Cron Servisinin Kontrol Edilmesi

```bash
systemctl is-active cron
```

### Programın Çalıştırılması

```bash
./arac.sh --cli help
```

## 6. Kullanım

Program üç farklı arayüz üzerinden çalıştırılabilmektedir.

### 6.1. CLI — Komut Satırı Arayüzü

```bash
./arac.sh --cli help
```

Programın sürüm bilgisini görüntülemek için:

```bash
./arac.sh --cli version
```

Kullanıcıları listelemek için:

```bash
./arac.sh --cli user list
```

Normal kullanıcıları listelemek için:

```bash
./arac.sh --cli user list-normal
```

Kullanıcı bilgilerini görüntülemek için:

```bash
./arac.sh --cli user info irem
```

Grupları listelemek için:

```bash
./arac.sh --cli group list
```

Kullanıcıya ait grup üyeliklerini görüntülemek için:

```bash
./arac.sh --cli membership list irem
```

Yönetim işlemleri öncesinde yetkili kullanıcı tarafından sudo oturumunun doğrulanması gerekmektedir.

```bash
sudo -v
```

Programın tamamının root olarak çalıştırılması gerekli değildir.

### 6.2. TUI — Terminal Kullanıcı Arayüzü

```bash
./arac.sh --tui
```

Whiptail kullanılarak geliştirilen terminal arayüzü sayesinde kullanıcılar komutları ezberlemeden menüler üzerinden işlem gerçekleştirebilmektedir.

TUI arayüzünde kullanıcı yönetimi, grup yönetimi, grup üyeliği, log görüntüleme, raporlama ve Cron işlemleri bulunmaktadır.

### 6.3. GUI — Grafiksel Kullanıcı Arayüzü

```bash
./arac.sh --gui
```

Zenity kullanılarak geliştirilen grafiksel arayüz; seçim menüleri, veri giriş pencereleri, onay pencereleri ve işlem sonucu ekranlarından oluşmaktadır.

GUI ve TUI arayüzleri, CLI arayüzü ile aynı ortak Bash fonksiyonlarını kullanmaktadır.

## 7. CSV ile Toplu Kullanıcı Oluşturma

CSV desteği sayesinde birden fazla kullanıcı tek bir dosya üzerinden işlenebilmektedir.

Örnek CSV dosyası:

```csv
username
csv_test1
csv_test2
csv_test3
```

CSV dosyasında her satırda bir kullanıcı adı bulunmaktadır. İlk satırdaki username başlığı isteğe bağlıdır.

Toplu kullanıcı oluşturma özelliği CLI, TUI ve GUI arayüzlerinden kullanılabilmektedir.
CLI üzerinden toplu kullanıcı oluşturma komutu:

```bash
sudo -v
./arac.sh --cli user import-csv examples/users.csv
```

Mevcut kullanıcı adları tekrar oluşturulmaz ve hata olarak raporlanır.

İşlem sonunda aşağıdaki bilgiler görüntülenmektedir:

- Toplam işlenen kullanıcı sayısı
- Başarılı işlem sayısı
- Başarısız işlem sayısı

Geçersiz kullanıcı adları, mevcut kullanıcılar ve okunamayan dosyalar için hata kontrolleri bulunmaktadır.

CSV dosyalarında parola bilgisi tutulmamaktadır.

## 8. Raporlama İşlemleri

```bash
./arac.sh --cli report users
./arac.sh --cli report login
./arac.sh --cli report status
./arac.sh --cli report locked
./arac.sh --cli report sudo
./arac.sh --cli report current-sudo
./arac.sh --cli report all
```

Raporlama fonksiyonları sistemdeki kullanıcı bilgilerini, parola durumlarını, hesap geçerlilik tarihlerini ve grup üyeliklerini incelemektedir.

Oturum açma uygunluğu raporu; kabuk bilgisi, parola durumu ve hesap geçerlilik tarihleri üzerinden değerlendirme yapmaktadır.

Parola kilitleme işlemi parola tabanlı kimlik doğrulamayı hedeflemektedir. SSH anahtarları ve diğer kimlik doğrulama yöntemlerinin tamamını engellediği varsayılmamalıdır.

Sudo grubu raporu grup üyeliğini esas almaktadır. Özel sudoers kurallarının tamamını kapsamaz. Mevcut kullanıcıya ait sudo yetkileri ayrı bir rapor üzerinden görüntülenebilmektedir.

Yetki eksikliği nedeniyle okunamayan hesap bilgileri bilinmeyen durum olarak değerlendirilmektedir.

## 9. Cron ile Zamanlanmış Raporlama

Varsayılan raporlama zamanı her gün saat 08.00 olarak yapılandırılmıştır.

Varsayılan zamanda raporlama görevi ekleme:

```bash
./arac.sh --cli cron add
```

Özel bir raporlama zamanı belirleme:

```bash
./arac.sh --cli cron add 14 30
```

Zamanlanmış görevleri listeleme:

```bash
./arac.sh --cli cron list
```

Raporlama görevini kaldırma:

```bash
./arac.sh --cli cron remove
```

Mevcut Cron görevlerini görüntüleme:

```bash
crontab -l
```

Cron raporlama sistemi, mevcut diğer zamanlanmış görevleri koruyarak yalnızca projeye ait raporlama görevini yönetmektedir.

Aynı raporlama görevinin tekrar eklenmesi engellenmektedir.

Rapor çıktıları ve hata çıktıları ayrı dosyalara yönlendirilmektedir.

```text
logs/cron_report.log
logs/cron_error.log
```

Cron görevleri için kullanılan proje ve çıktı dosyası yollarında boşluk veya desteklenmeyen özel karakterler bulunmamalıdır.

Cron raporlama işlemi Pardus ortamında gerçek zamanlanmış görev oluşturularak test edilmiştir.

## 10. Yapılandırma Dosyası

Programın genel ayarları config.conf dosyasında bulunmaktadır.

| Ayar | Varsayılan Değer |
|---|---|
| APP_VERSION | 1.0.0 |
| DEFAULT_INTERFACE | cli |
| LOG_FILE | logs/arac.log |
| USER_UID_MIN | 1000 |
| USER_UID_MAX | 60000 |
| GROUP_GID_MIN | 1000 |
| GROUP_GID_MAX | 60000 |
| CRON_REPORT_HOUR | 8 |
| CRON_REPORT_MINUTE | 0 |
| CRON_REPORT_FILE | logs/cron_report.log |
| CRON_ERROR_FILE | logs/cron_error.log |

Bu yapı sayesinde temel program ayarları kaynak kod değiştirilmeden düzenlenebilmektedir.

## 11. Loglama ve Hata Yönetimi

Program tarafından gerçekleştirilen işlemler logs/arac.log dosyasına kaydedilmektedir.

Log kayıtlarında aşağıdaki bilgiler bulunmaktadır:

- Tarih ve saat
- Kayıt seviyesi
- İşlem veya hata açıklaması

Log dosyasını görüntülemek için:

```bash
tail -n 20 logs/arac.log
```

Programın kullandığı temel kayıt seviyeleri INFO, ERROR ve WARNING seviyeleridir.

Cron işlemlerinde standart çıktı için `>>`, standart hata çıktısı için `2>>` yönlendirmeleri kullanılmaktadır.

Log dosyaları çalışma sırasında oluşturulmaktadır ve Git sürüm kontrolüne dahil edilmemektedir.

## 12. Otomatik Testler

Projenin komut yönlendirmeleri, giriş doğrulamaları, hata durumları, arayüz davranışları ve Cron işlemleri için otomatik testler hazırlanmıştır.

Tüm testleri çalıştırmak için:

```bash
bash tests/run_all_tests.sh
```

### Test Sonuçları

| Test Dosyası | Toplam | Başarılı | Başarısız |
|---|---:|---:|---:|
| test_cli.sh | 57 | 57 | 0 |
| test_tui.sh | 23 | 23 | 0 |
| test_tui_actions.sh | 38 | 38 | 0 |
| test_gui.sh | 57 | 57 | 0 |
| test_cron.sh | 39 | 39 | 0 |
| Toplam | 214 | 214 | 0 |

Son gerçekleştirilen otomatik test çalıştırmasında 214 testin tamamı başarıyla sonuçlanmıştır.

Otomatik testlerin bir bölümünde gerçek sistem hesaplarının değiştirilmesini önlemek amacıyla taklit fonksiyonlar kullanılmaktadır. Ayrıca geliştirme sürecinde Pardus ortamında gerçek kullanıcı, grup, arayüz ve Cron işlemleri manuel olarak test edilmiştir.

### Statik Kod Analizi

```bash
shellcheck -x arac.sh lib/*.sh interfaces/*.sh tests/*.sh
```

Bash sözdizimi ve ShellCheck kontrolleri geliştirme sürecinde uygulanmıştır.

## 13. Zorunlu Proje Gereksinimleri

| No | Gereksinim | Gerçekleştirildiği Dosya ve Satır | Açıklama |
|---|---|---|---|
| 1 | CLI, TUI ve GUI arayüzleri | arac.sh:64-104 | Üç farklı arayüzün komut satırı parametresi ile seçilmesi |
| 2 | Cron görev yönetimi | lib/cron.sh:66, 128, 149 | Zamanlanmış raporlama görevi ekleme ve kaldırma |
| 3 | Tarihli loglama ve çıktı yönlendirme | lib/logging.sh:31, lib/cron.sh:128 | İşlem kayıtları ve ayrı rapor/hata çıktıları |
| 4 | En az üç Bash fonksiyonu | lib/users.sh:44, 63, 92 | Kullanıcı ekleme, silme ve güncelleme fonksiyonları |
| 5 | if, case ve döngü kullanımı | lib/groups.sh:83, arac.sh:64, lib/users.sh:236 | Koşul, seçim ve döngü yapıları |
| 6 | Bash dizisi kullanımı | lib/common.sh:124-132 | Gerekli sistem komutlarının dizi içerisinde tutulması |
| 7 | En az üç komutlu pipe kullanımı | lib/groups.sh:134 | id, tr ve grep komutlarının birlikte kullanılması |
| 8 | Grep, sed veya awk ile düzenli ifade kullanımı | lib/reports.sh:176-186 | AWK ve gsub ile düzenli ifade kullanılarak hesap tarihi alanlarının işlenmesi |
| 9 | Yapılandırma dosyası kullanımı | arac.sh:16, config.conf | Program ayarlarının harici dosyadan yüklenmesi |
| 10 | Hata yönetimi ve dönüş kodları | lib/common.sh:120-152, lib/users.sh:53 | Eksik bağımlılık, yönetim yetkisi ve dönüş kodu kontrolleri |

## 14. Ekran Görüntüleri

### 14.1. CLI Yardım Ekranı

Komut satırı arayüzünde kullanılabilen komutlar ve parametreler.

![CLI Yardım Ekranı](screenshots/cli_help.png)

### 14.2. CLI Kullanıcı Raporu

Sistemdeki normal kullanıcıların UID, GID, ev dizini ve kabuk bilgileri.

![CLI Kullanıcı Raporu](screenshots/cli_report.png)

### 14.3. Whiptail Ana Menü

Terminal tabanlı kullanıcı arayüzünün ana menüsü.

![TUI Ana Menü](screenshots/tui_main.png)

### 14.4. Whiptail Kullanıcı Yönetimi

Terminal arayüzü üzerinden gerçekleştirilebilen kullanıcı yönetimi işlemleri.

![TUI Kullanıcı Yönetimi](screenshots/tui_users.png)

### 14.5. Zenity Ana Menü

Grafiksel kullanıcı arayüzünün ana menüsü.

![GUI Ana Menü](screenshots/gui_main.png)

### 14.6. Zenity Kullanıcı Raporu

Grafiksel arayüz üzerinden oluşturulan kullanıcı raporu.

![GUI Kullanıcı Raporu](screenshots/gui_report.png)

### 14.7. Cron Zamanlanmış Raporlama

Cron servisi ve otomatik oluşturulan rapor dosyaları.

![Cron Raporlama](screenshots/cron_report.png)

### 14.8. Otomatik Test Sonuçları

CLI, TUI, GUI ve Cron bileşenlerine ait otomatik test sonuçları.

![Otomatik Test Sonuçları](screenshots/tests.png)

## 15. Proje Tanıtım Videosu

Projenin kurulum aşamaları, CLI, TUI ve GUI arayüzleri, raporlama, Cron, loglama ve otomatik test özellikleri aşağıdaki tanıtım videosunda açıklanmaktadır.

**YouTube Video Bağlantısı:**

[Pardus Kullanıcı ve Grup Yönetim Paneli - Proje Tanıtım Videosu](https://youtu.be/vUelj8YyM2A)

## 16. Geliştirme Süreci

Proje, modüler yazılım geliştirme yaklaşımıyla aşamalı olarak geliştirilmiştir.

Her geliştirme aşamasında gerçekleştirilen değişiklikler Git üzerinden kayıt altına alınmış ve GitHub deposuna aktarılmıştır.

Kullanıcı yönetimi, grup yönetimi, ortak doğrulama fonksiyonları, arayüzler, raporlama, loglama, Cron ve otomatik testler ayrı bileşenler halinde geliştirilmiştir.

## 17. Yapay Zekâ Kullanımı

Projenin geliştirilmesi sırasında yapay zekâ araçlarından kodlama desteği, hata analizi, Bash komutlarının açıklanması, test senaryolarının hazırlanması ve dokümantasyon düzenleme amacıyla yararlanılmıştır.

Kodlar Pardus ortamında çalıştırılarak kontrol edilmiş, karşılaşılan hatalar incelenmiş ve geliştirme süreci Git commit kayıtları ile takip edilmiştir.

## 18. Geliştirici

**İrem Rana Peker**

Bursa Teknik Üniversitesi

Bilgisayar Mühendisliği

Linux Araçları ve Kabuk Programlama

2026-2027 Güz Dönemi
