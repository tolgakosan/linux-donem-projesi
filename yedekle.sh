#!/bin/bash
#Yazar: Tolga Koşan
#Amaç: Seçilen dizinlerin yedeğini alır, geri yükler ve rapor verir.

source yedekle.conf

log_yaz(){
  echo "$(date '+%F %T') - $1" >> "$LOG_DOSYASI"
}


yedek_al(){
   tar -czf "$YEDEKLER_DIZIN/yedek_$(date +%F).tar.gz" "$KAYNAK_DIZIN"
   log_yaz "Yedek alındı.."
}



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



geri_yukle(){
    YEDEKLER=("$YEDEKLER_DIZIN"/yedek_*.tar.gz)
    echo "Geri yüklenecek yedeği seçin:"
    for ((i=0; i<${#YEDEKLER[@]}; i++))
    do
       echo "$((i+1))) ${YEDEKLER[$i]}"
    done

    read -p "Numara: " SECIM

    echo "Seçtiğiniz dosya: ${YEDEKLER[$((SECIM-1))]}"
    

   SECILEN="${YEDEKLER[$((SECIM-1))]}"
   mkdir -p "$GERI_YUKLEME_DIZIN"
   tar -xzf "$SECILEN" -C "$GERI_YUKLEME_DIZIN"
   log_yaz "Geri yüklendi: $SECILEN"
}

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


case "$1" in
     --yedekle)
        yedek_al
	eski_yedekleri_sil
	;;
     --geri-yukle)
        geri_yukle
	;;
     --yardim)
        echo "Kullanım: ./yedekle.sh [seçenek]"
        echo "  --yedekle      yedek alır ve eski yedekleri siler"
        echo "  --geri-yukle   seçilen yedeği geri yükler"
        echo "  --yardim       bu yardım metnini gösterir"
	echo "  --rapor        yedeklerin listesini, boyutunu ve disk durumunu gösterir"
        ;;
     --rapor)
	rapor
	;;
     *)
        echo "Kullanım: ./yedekle.sh [seçenek]"
        echo "  --yedekle      yedek alır ve eski yedekleri siler"
        echo "  --geri-yukle   seçilen yedeği geri yükler"
        echo "  --yardim       bu yardım metnini gösterir"
	echo "  --rapor        yedeklerin listesini, boyutunu ve disk durumunu gösterir"
        ;;
esac
