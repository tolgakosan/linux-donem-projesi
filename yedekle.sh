#!/bin/bash
#Yazar: Tolga Koşan
#Amaç: Seçilen dizinlerin yedeğini alır, geri yükler ve rapor verir.
echo "Kod çalışıyor.."
source yedekle.conf

log_yaz(){
  echo "$(date '+%F %T') - $1" >> "$LOG_DOSYASI"
}

log_yaz "Yedekleme aracı çalıştı"

yedek_al(){
   tar -czf "$YEDEKLER_DIZIN/yedek_$(date +%F).tar.gz" "$KAYNAK_DIZIN"
   log_yaz "Yedek alındı.."
}

yedek_al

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

eski_yedekleri_sil



echo "Yedeklenecek dizin: $KAYNAK_DIZIN"
echo "Yedeklerin yazılacağı dizin: $YEDEKLER_DIZIN"


