#!/bin/bash
# Configura um projetor Android (Amlogic) igual ao da LSA:
# contraste no boot, AirPin, LSA OS como tela inicial e apps de fábrica removidos.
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

instalar_apk() {  # pacote arquivo
  local v_repo v_proj
  v_repo=$(aapt dump badging "$2" 2>/dev/null | grep -o "versionCode='[0-9]*'" | tr -dc 0-9)
  v_proj=$(sh dumpsys package "$1" | grep -m1 -o 'versionCode=[0-9]*' | tr -dc 0-9)
  if [ -n "$v_proj" ] && [ -n "$v_repo" ] && [ "$v_proj" -ge "$v_repo" ]; then
    echo "$1 já instalado (versão $v_proj)."
  elif [ -n "$v_proj" ] && [ -z "$v_repo" ]; then
    echo "$1 já instalado."
  else
    echo "Instalando $1..."; adb -s "$D" install -r -g "$2"
  fi
}

echo "== Apps"
instalar_apk com.waxrain.airplaydmr2 "$DIR/apps/airpin.apk"
instalar_apk com.sangalli.lsaos "$DIR/apps/lsaos.apk"

echo "== LSA OS como tela inicial"
sh cmd package set-home-activity com.sangalli.lsaos/.Inicio >/dev/null
grep -v '^#' "$DIR/projetor/desativar.txt" | while read -r p; do
  [ -n "$p" ] && sh pm disable-user --user 0 "$p" >/dev/null 2>&1 && echo "desativado: $p" || true
done

echo "== Removendo apps de fábrica"
grep -v '^#' "$DIR/projetor/remover.txt" | while read -r p; do
  [ -n "$p" ] && sh pm list packages "$p" | grep -qx "package:$p" && sh pm uninstall --user 0 "$p" >/dev/null && echo "removido: $p" || true
done
echo "(os que não aparecem acima já estavam removidos ou não existem neste modelo)"

echo "Pronto. Para desfazer o contraste: adb -s $D shell rm $RC"
