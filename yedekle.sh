#!/bin/bash
#Yazar: Tolga Koşan
#Amaç: Seçilen dizinlerin yedeğini alır, geri yükler ve rapor verir.
echo "Kod calisiyor.."
source yedekle.conf
echo "Yedeklenecek dizin: $KAYNAK_DIZIN"
echo "Yedeklerin yazılacağı dizin: $YEDEKLER_DIZIN"
