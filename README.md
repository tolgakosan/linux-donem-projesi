# Yedekleme ve Geri Yükleme Aracı

BLM0365 Linux Araçları ve Kabuk Programlama dersi, 2026-2027 Güz dönemi projesi.
Hazırlayan: Tolga Koşan

## Tanıtım

Pardus üzerinde çalışan, Bash ile yazılmış bir yedekleme ve geri yükleme aracıdır.
Seçilen dizinin tarihli ve sıkıştırılmış (tar.gz) yedeğini alır, belirlenen sayıdan eski
yedekleri siler, seçilen yedeği geri yükler, yedeğin içeriğini listeler, yedek raporu üretir
ve raporu cron ile zamanlayabilir. Araç üç kipte kullanılabilir: arayüzsüz komut satırı (CLI),
terminal menüsü (TUI, whiptail) ve pencereli arayüz (GUI, zenity). Üç kip de aynı fonksiyonları
çağırır.

Tanıtım videosu: <VIDEO_BAĞLANTISI>

## Özellikler

- Dizinin tarihli tar.gz yedeğini alma (`yedek_2026-12-16.tar.gz` biçiminde)
- Belirlenen sayıdan eski yedekleri otomatik silme
- Seçilen yedeği ayrı bir klasöre geri yükleme
- Yedeğin içindeki dosyaları listeleme
- Yedekleri, boyutlarını ve kalan disk alanını gösteren rapor
- Cron ile rapor zamanlama
- Tarihli log kaydı (işlemler ve hatalar)
- Ayar dosyasıyla yapılandırma
- Eksik program, yazma izni ve hatalı girdi kontrolleri

## Gereksinimler ve bağımlılıklar

| Bileşen | Kullanım | Kurulum (Pardus) |
|---|---|---|
| bash, tar, gzip, coreutils | Temel işlevler | Pardus ile gelir |
| whiptail | TUI menüsü | `sudo apt install whiptail` |
| zenity | GUI penceresi | `sudo apt install zenity` |
| cron | Zamanlama | `sudo apt install cron` |
| git | Depoyu indirmek için | `sudo apt install git` |

Test edildiği ortam: Pardus 25.2 (VirtualBox üzerinde).

## Kurulum

```bash
git clone git@github.com:tolgakosan/linux-donem-projesi.git
cd linux-donem-projesi
chmod +x yedekle.sh
mkdir -p ~/belgeler ~/yedekler
```

`~/belgeler` yedeği alınacak dizin, `~/yedekler` yedeklerin saklanacağı dizindir. İstenirse
`yedekle.conf` dosyasından değiştirilebilir.

## Ayarlar (`yedekle.conf`)

| Ayar | Anlamı | Varsayılan |
|---|---|---|
| `KAYNAK_DIZIN` | Yedeği alınacak dizin | `$HOME/belgeler` |
| `YEDEKLER_DIZIN` | Yedeklerin saklanacağı dizin | `$HOME/yedekler` |
| `SAKLANACAK_YEDEK` | Saklanacak en fazla yedek sayısı | `3` |
| `GERI_YUKLEME_DIZIN` | Yedeğin açılacağı dizin | `$HOME/geri_yuklenen` |
| `LOG_DOSYASI` | İşlem ve hata günlüğü | `$HOME/yedekle.log` |
| `GECICI_DOSYA` | TUI menüsünün geçici dosyası | `/tmp/yedekle_secim.txt` |
| `CRON_ZAMAN` | Cron zaman ifadesi | `0 9 * * *` (her gün 09:00) |
| `CRON_LOG` | Cron çıktısının yazılacağı dosya | `$HOME/yedekle_cron.log` |

## Kullanım

### CLI (arayüzsüz)

```bash
./yedekle.sh --yedekle      # yedek alır, eski yedekleri siler
./yedekle.sh --geri-yukle   # yedek listesi gösterir, seçileni geri yükler
./yedekle.sh --icerik       # seçilen yedeğin içindeki dosyaları listeler
./yedekle.sh --rapor        # yedekleri, boyutları ve disk durumunu gösterir
./yedekle.sh --cron-ekle    # raporu cron'a ekler
./yedekle.sh --cron-kaldir  # cron görevini kaldırır
./yedekle.sh --yardim       # kullanım bilgisi
```

![CLI](ekran_goruntuleri/cli.png)

### TUI (whiptail)

```bash
./yedekle.sh --tui
```

![TUI](ekran_goruntuleri/tui.png)

### GUI (zenity)

```bash
./yedekle.sh --gui
```

![GUI](ekran_goruntuleri/gui.png)

### Cron

`--cron-ekle`, ayardaki zamanda `--rapor`'u çalıştıran bir satırı crontab'a ekler. Çıktı
`CRON_LOG` dosyasına yazılır. `--cron-kaldir` aynı satırı siler, diğer cron görevlerine dokunmaz.

![Cron](ekran_goruntuleri/cron.png)

## Hata durumları

| Durum | Aracın davranışı |
|---|---|
| Ayar dosyası yok | Hata mesajı verir ve çıkar |
| Yedeklenecek dizin yok | Hata mesajı verir, log'a yazar, eski yedeklere dokunmaz |
| Yedek klasörüne yazma izni yok | Hata mesajı verir, log'a yazar |
| `tar`, `whiptail`, `zenity` ya da `crontab` kurulu değil | Eksik programı ve kurulum komutunu yazar |
| Geçersiz yedek numarası (harf, 0, çok büyük sayı, boş) | Hata mesajı verir, log'a yazar |
| Tanınmayan parametre | Kullanım bilgisini yazar, hata koduyla (1) çıkar |

## Dosyalar

| Dosya | Açıklama |
|---|---|
| `yedekle.sh` | Ana betik: bütün fonksiyonlar ve kip seçimi |
| `yedekle.conf` | Ayar dosyası |
| `ekran_goruntuleri/` | README'deki ekran görüntüleri |
| `README.md` | Bu belge |

## Zorunlu özellikler tablosu

| No | Özellik | Dosya ve satır | Nasıl karşılandı |
|---|---|---|---|
| 1 | Üç çalışma kipi | `yedekle.sh`: 139, 164, 240 | Dosya sonundaki `case "$1"` (240) ile CLI parametreleri, `--tui` için `tui_menu` (139, whiptail) ve `--gui` için `gui_menu` (164, zenity) |
| 2 | Cron ile zamanlama | `yedekle.sh`: 197, 206 | `cron_ekle` (197) ve `cron_kaldir` (206) fonksiyonları crontab'a satır ekler ve siler |
| 3 | Günlük (log) tutma | `yedekle.sh`: 15-16, 41, 199 | `log_yaz` (15) tarihli satırı `>>` ile ekler (16); `tar` hataları `2>>` ile log'a yazılır (41); cron çıktısı `>> ... 2>&1` ile yönlendirilir (199) |
| 4 | Fonksiyonlar | `yedekle.sh`: 15, 21, 33, 54, 67, 75, 84, 109, 118, 139, 164, 197, 206, 214, 229 | 15 fonksiyon: `log_yaz`, `izin_kontrol`, `yedek_al`, `eski_yedekleri_sil`, `geri_yukle`, `icerik`, `yedek_sec`, `geri_yukle_dosya`, `rapor`, `tui_menu`, `gui_menu`, `cron_ekle`, `cron_kaldir`, `kullanim`, `komut_var_mi` |
| 5 | Koşul ve döngüler | `yedekle.sh`: 42, 98, 240 (`if`, `case`); 58, 93, 123 (`for`); 140, 165 (`while`) | `if` ile hata kontrolleri, `case` ile parametre seçimi, `for` ile yedek listesi gezme, `while true` ile menüler |
| 6 | Dizi | `yedekle.sh`: 55, 85, 120, 177 | `YEDEKLER=("$YEDEKLER_DIZIN"/yedek_*.tar.gz)` dizisi yedek dosyalarını tutar, `${#YEDEKLER[@]}` ile sayılır |
| 7 | Pipe zinciri | `yedekle.sh`: 78 | `icerik` fonksiyonunda `tar -tzf "$SECILEN" \| grep -v '/$' \| sort` (3 komut); ayrıca `cron_ekle` (200) ve `cron_kaldir` (208) içinde `crontab -l \| grep -v \| crontab -` |
| 8 | Düzenli ifade | `yedekle.sh`: 98, 78 | `yedek_sec` içinde `grep -Eq '^[0-9]+$'` ile numara doğrulama (98); `icerik` içinde `grep -v '/$'` ile dizin satırlarını eleme (78) |
| 9 | Ayarlar | `yedekle.conf`, `yedekle.sh`: 11 | Betik `source "$AYAR"` (11) ile ayar dosyasını okur |
| 10 | Hata kontrolü | `yedekle.sh`: 6, 23, 42, 98, 229 | Ayar dosyası kontrolü (6), `izin_kontrol` içinde yazma izni (23), `$?` ile `tar` sonucu (42), `yedek_sec` içinde hatalı girdi (98), `komut_var_mi` (229) eksik program kontrolü |

## Geliştirme süreci

Proje adım adım, her anlamlı değişiklikten sonra commit atılarak geliştirilmiştir: iskelet
betik, ayar dosyası, log, yedek alma, eski yedekleri silme, geri yükleme, CLI parametreleri,
rapor, TUI, GUI, cron, hata kontrolleri, kod yorumları ve dokümantasyon.
