#!/bin/bash
#Yazar: Tolga Koşan
#Amaç: Seçilen dizinlerin yedeğini alır, geri yükler ve rapor verir.
echo "Kod çalışıyor.."
source yedekle.conf

log_yaz(){
  echo "$(date '+%F %T') - $1" >> "$LOG_DOSYASI"
}

log_yaz "Yedekleme aracı çalıştı"

echo "Yedeklenecek dizin: $KAYNAK_DIZIN"
echo "Yedeklerin yazılacağı dizin: $YEDEKLER_DIZIN"


