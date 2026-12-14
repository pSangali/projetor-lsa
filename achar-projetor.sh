#!/bin/bash
# Lista projetores (receptores AirPlay tipo Apple TV) na rede local (nome e IP).
# Uso: ./achar-projetor.sh          -> lista "nome ip"
#      ./achar-projetor.sh --ip     -> só o IP do primeiro encontrado
command -v avahi-browse >/dev/null || { echo "Instale o avahi-utils (avahi-browse)." >&2; exit 1; }
# Só receptores que se anunciam como Apple TV (é como os projetores aparecem); ignora Macs.
lista=$(timeout 6 avahi-browse -rtp _airplay._tcp 2>/dev/null \
  | awk -F';' '$1=="=" && $3=="IPv4" && $8 ~ /^[0-9.]+$/ && $10 ~ /model=AppleTV/ {gsub(/\\032/," ",$4); print $4, $8}' | sort -u)
[ -n "$lista" ] || { echo "Nenhum receptor AirPlay encontrado. O PC está na mesma rede do projetor?" >&2; exit 1; }
if [ "$1" = "--ip" ]; then echo "$lista" | head -1 | awk '{print $NF}'; else echo "$lista"; fi
