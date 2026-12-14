#!/bin/bash
# Configura um projetor Android (Amlogic) para ligar com o contraste mais alto.
# Uso: ./configurar-projetor.sh [ip] [contraste]   (padrão: acha na rede, contraste 400)
set -e
DIR=$(dirname "$(readlink -f "$0")")
IP=${1:-$("$DIR/achar-projetor.sh" --ip)}
C=${2:-400}
D="$IP:5555"
RC=/system/etc/init/lsa-contraste.rc
sh() { adb -s "$D" shell "$@"; }

echo "== Conectando em $D"
adb connect "$D" | grep -q connected || { echo "ADB não respondeu. Ative a depuração (ADB por rede) no projetor." >&2; exit 1; }
sh getprop ro.product.model
[ "$(sh id -u | tr -d '\r')" = 0 ] || { adb -s "$D" root >/dev/null; sleep 3; adb connect "$D" >/dev/null; }
[ "$(sh id -u | tr -d '\r')" = 0 ] || { echo "Sem root no ADB: não dá para fixar o contraste." >&2; exit 1; }
sh test -e /sys/class/amvecm/contrast || { echo "Este aparelho não tem /sys/class/amvecm/contrast (não é Amlogic?)." >&2; exit 1; }

echo "== Liberando escrita no /system"
if ! sh "touch /system/.teste && rm /system/.teste" 2>/dev/null; then
  adb -s "$D" disable-verity || true
  adb -s "$D" remount || true
  if ! sh "touch /system/.teste && rm /system/.teste" 2>/dev/null; then
    echo "Precisa reiniciar para liberar o /system. Reiniciando; rode este script de novo quando ele ligar." >&2
    adb -s "$D" reboot; exit 2
  fi
fi

echo "== Instalando $RC (contraste $C)"
sed "s/contrast [0-9-]*/contrast $C/" "$DIR/projetor/lsa-contraste.rc" > /tmp/lsa-contraste.rc.$$
adb -s "$D" push /tmp/lsa-contraste.rc.$$ "$RC" >/dev/null; rm -f /tmp/lsa-contraste.rc.$$
sh "chmod 644 $RC; chcon u:object_r:system_file:s0 $RC 2>/dev/null; echo $C > /sys/class/amvecm/contrast"
echo "Contraste agora: $(sh cat /sys/class/amvecm/contrast)"

echo "== Receptor AirPlay"
if sh pm list packages | grep -q com.waxrain.airplaydmr2; then echo "AirPin instalado."; else echo "AirPin NÃO está instalado: instale um receptor AirPlay para espelhar."; fi
echo "Pronto. Para desfazer: adb -s $D shell rm $RC"
