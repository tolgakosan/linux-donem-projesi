#!/bin/bash
#Yazar: Tolga Koşan
#Amaç: Seçilen dizinlerin yedeğini alır, geri yükler ve rapor verir.

AYAR="$(dirname "$(realpath "$0")")/yedekle.conf"
if [ ! -f "$AYAR" ]
then
    echo "Hata: ayar dosyası bulunamadı: $AYAR"
    exit 1
fi
source "$AYAR"

# Tarihli mesajı log dosyasına ekler

log_yaz(){
  echo "$(date '+%F %T') - $1" >> "$LOG_DOSYASI"
}

# Yedek klasörüne yazma iznini kontrol eder

izin_kontrol(){
    mkdir -p "$YEDEKLER_DIZIN" 2>/dev/null
    if [ ! -w "$YEDEKLER_DIZIN" ]
    then
        echo "Hata: yedek klasörüne yazma izniniz yok: $YEDEKLER_DIZIN"
        log_yaz "HATA: yedek klasörüne yazma izni yok: $YEDEKLER_DIZIN"
        return 1
    fi
}

# Kaynak dizinin tarihli tar.gz yedeğini alır

yedek_al(){
    if [ ! -d "$KAYNAK_DIZIN" ]
    then
        echo "Hata: yedeklenecek dizin bulunamadı: $KAYNAK_DIZIN"
        log_yaz "HATA: yedeklenecek dizin bulunamadı: $KAYNAK_DIZIN"
        return 1
    fi
    izin_kontrol || return 1
    tar -czf "$YEDEKLER_DIZIN/yedek_$(date +%F).tar.gz" "$KAYNAK_DIZIN" 2>> "$LOG_DOSYASI"
    if [ $? -eq 0 ]
    then
        log_yaz "Yedek alındı.."
    else
        echo "Hata: yedek alınamadı"
        log_yaz "HATA: yedek alınamadı"
        return 1
    fi
}

# Saklanacak sayıdan fazla eski yedekleri siler

eski_yedekleri_sil(){
    YEDEKLER=("$YEDEKLER_DIZIN"/yedek_*.tar.gz)
    TOPLAM=${#YEDEKLER[@]}
    SILINECEK=$(( TOPLAM - SAKLANACAK_YEDEK ))
    for ((i=0; i<SILINECEK; i++))
    do
        rm "${YEDEKLER[$i]}"
        log_yaz "Silinen dosya: ${YEDEKLER[$i]}"
    done
}

# Yedek seçtirip geri yükleme dizinine açar

geri_yukle(){
    yedek_sec || return 1
    geri_yukle_dosya "$SECILEN"
    echo "Yedek şuraya açıldı: $GERI_YUKLEME_DIZIN"
}

# Seçilen yedeğin içindeki dosyaları listeler

icerik(){
    yedek_sec || return 1
    echo "Yedeğin içeriği: $SECILEN"
    tar -tzf "$SECILEN" | grep -v '/$' | sort
    log_yaz "Yedek içeriği listelendi: $SECILEN"
}

# Yedekleri numaralı listeler, geçerli numarayı seçtirir

yedek_sec(){
    YEDEKLER=("$YEDEKLER_DIZIN"/yedek_*.tar.gz)
    if [ ! -e "${YEDEKLER[0]}" ]
    then
        echo "Hata: hiç yedek bulunamadı: $YEDEKLER_DIZIN"
        log_yaz "HATA: hiç yedek bulunamadı"
        return 1
    fi
    echo "Yedeği seçin:"
    for ((i=0; i<${#YEDEKLER[@]}; i++))
    do
        echo "$((i+1))) ${YEDEKLER[$i]}"
    done
    read -p "Numara: " SECIM
    if ! echo "$SECIM" | grep -Eq '^[0-9]+$' || [ "$SECIM" -lt 1 ] || [ "$SECIM" -gt "${#YEDEKLER[@]}" ]
    then
        echo "Hata: geçersiz numara: $SECIM"
        log_yaz "HATA: geçersiz numara girildi: $SECIM"
        return 1
    fi
    SECILEN="${YEDEKLER[$((SECIM-1))]}"
}

# Verilen yedek dosyasını geri yükleme dizinine açar

geri_yukle_dosya(){
    SECILEN="$1"
    mkdir -p "$GERI_YUKLEME_DIZIN"
    tar -xzf "$SECILEN" -C "$GERI_YUKLEME_DIZIN"
    log_yaz "Geri yüklendi: $SECILEN"
}

# Yedekleri, boyutlarını ve disk durumunu gösterir

rapor(){

YEDEKLER=("$YEDEKLER_DIZIN"/yedek_*.tar.gz)
echo "Yedek raporu"

for ((i=0; i<${#YEDEKLER[@]}; i++))
do
   du -h "${YEDEKLER[$i]}"

done

echo "Toplam yedek sayısı: ${#YEDEKLER[@]}"

df -h "$YEDEKLER_DIZIN"

log_yaz "Rapor alındı"

}

# whiptail ile terminal menüsünü açar

tui_menu(){
    while true
    do
        whiptail --title "Yedekleme Aracı" --menu "Bir işlem seçin:" 15 50 4 \
            "1" "Yedek al" \
            "2" "Geri yükle" \
            "3" "Rapor" \
            "4" "Çıkış" 2> "$GECICI_DOSYA"
        if [ $? -ne 0 ]
        then
            break
        fi
        SECIM=$(cat "$GECICI_DOSYA")
        case "$SECIM" in
            1) yedek_al && eski_yedekleri_sil ;;
            2) geri_yukle ;;
            3) rapor ;;
            4) break ;;
        esac
        read -p "Devam etmek için Enter'a basın "
    done
}

# zenity ile pencereli menüyü açar

gui_menu(){
    while true
    do
        SECIM=$(zenity --list --title="Yedekleme Aracı" --text="Bir işlem seçin:" --column="İşlem" "Yedek al" "Rapor" "Geri yükle" "Çıkış")
        if [ $? -ne 0 ]
        then
            break
        fi
        case "$SECIM" in
            "Yedek al")
                yedek_al && eski_yedekleri_sil && zenity --info --text="Yedek alındı."
                ;;
	    "Geri yükle")
                YEDEKLER=("$YEDEKLER_DIZIN"/yedek_*.tar.gz)
                SECILEN=$(zenity --list --title="Geri yükle" --text="Yedek seçin:" --column="Yedek" "${YEDEKLER[@]}")
                if [ $? -eq 0 ]
                then
                  geri_yukle_dosya "$SECILEN"
                  zenity --info --text="Yedek geri yüklendi."
                fi
                ;;
            "Rapor")
                rapor | zenity --text-info --title="Rapor" --width=600 --height=400
                ;;
            "Çıkış")
                break
                ;;
        esac
    done
}

# Raporu cron görevi olarak ekler

cron_ekle(){
    BETIK="$(realpath "$0")"
    SATIR="$CRON_ZAMAN $BETIK --rapor >> $CRON_LOG 2>&1"
    (crontab -l 2>/dev/null | grep -v "$BETIK --rapor"; echo "$SATIR") | crontab -
    log_yaz "Cron görevi eklendi: $SATIR"
}

# Cron görevini kaldırır

cron_kaldir(){
    BETIK="$(realpath "$0")"
    crontab -l 2>/dev/null | grep -v "$BETIK --rapor" | crontab -
    log_yaz "Cron görevi kaldırıldı"
}

# Kullanım bilgisini yazar

kullanim(){
    echo "Kullanım: ./yedekle.sh [seçenek]"
    echo "  --yedekle      yedek alır ve eski yedekleri siler"
    echo "  --geri-yukle   seçilen yedeği geri yükler"
    echo "  --icerik       seçilen yedeğin içindeki dosyaları listeler"
    echo "  --yardim       bu yardım metnini gösterir"
    echo "  --rapor        yedeklerin listesini, boyutunu ve disk durumunu gösterir"
    echo "  --tui          metin menüsünü açar"
    echo "  --gui          pencereli menüyü açar"
    echo "  --cron-ekle    raporu her gün otomatik üretecek cron görevini ekler"
    echo "  --cron-kaldir  bu cron görevini kaldırır"
}

# Gerekli programın kurulu olup olmadığını kontrol eder

komut_var_mi(){
    if ! command -v "$1" > /dev/null 2>&1
    then
        echo "Hata: $1 kurulu değil. Kurmak için: sudo apt install $1"
        log_yaz "HATA: $1 kurulu değil"
        return 1
    fi
}



case "$1" in
    --yedekle)
        komut_var_mi tar && yedek_al && eski_yedekleri_sil
        ;;
    --geri-yukle)
        geri_yukle
        ;;
    --icerik)
        icerik
        ;;
    --yardim)
        kullanim
        ;;
    --rapor)
        rapor
        ;;
    --tui)
        komut_var_mi whiptail && tui_menu
        ;;
    --gui)
        komut_var_mi zenity && gui_menu
        ;;
    --cron-ekle)
        komut_var_mi crontab && cron_ekle
        ;;
    --cron-kaldir)
        cron_kaldir
        ;;
    *)
        kullanim
        exit 1
        ;;
esac
