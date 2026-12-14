#!/bin/bash
# Instala no projetor o script que põe o contraste em 400 ao ligar.
# Uso: ./instalar-contraste.sh [ip]
IP=${1:-192.168.0.104}
D="$IP:5555"
adb connect "$D"
adb -s "$D" push "$(dirname "$0")/projetor/lsa-contraste.rc" /system/etc/init/lsa-contraste.rc
adb -s "$D" shell 'chmod 644 /system/etc/init/lsa-contraste.rc; chcon u:object_r:system_file:s0 /system/etc/init/lsa-contraste.rc; echo 400 > /sys/class/amvecm/contrast; cat /sys/class/amvecm/contrast'
