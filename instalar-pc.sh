#!/bin/bash
# Instala o comando projetor-espelhar no PC (link em ~/bin apontando para este repositório).
DIR=$(dirname "$(readlink -f "$0")")
falta=""
for p in cosmic-screenshot ffmpeg curl avahi-browse adb; do command -v $p >/dev/null || falta="$falta $p"; done
[ -z "$falta" ] || echo "Falta instalar:$falta  (sudo apt install ffmpeg curl avahi-utils adb)"
mkdir -p ~/bin
ln -sf "$DIR/projetor-espelhar" ~/bin/projetor-espelhar
echo "Instalado: ~/bin/projetor-espelhar -> $DIR/projetor-espelhar"
case ":$PATH:" in *":$HOME/bin:"*) ;; *) echo "Adicione ~/bin ao PATH (ou abra um terminal novo).";; esac
