#!/bin/bash
# Xera as capturas das tendas a partir de stores/orixinais. Precisa Google Chrome.
cd "$(dirname "$0")/.."
CH=${CHROME:-google-chrome}
pezas=(
 "01-capitulos|Aprende galego rindo|13 capítulos con moita retranca|bandeira"
 "02-seccions|Seis seccións para ir ao choio|Adiviñas, modismos, historia e literatura|atlantico"
 "03-adivina|Atopa a palabra agochada|E mira a solución cando o teñas claro|millo"
 "04-reprodutor|Segue onde o deixaches|Velocidade e saltos de 15 segundos|bandeira"
)
saida() { # plataforma carpeta w h
  mkdir -p "$2"
  for p in "${pezas[@]}"; do IFS='|' read -r n t s f <<<"$p"
    u="file://$PWD/xerar/captura.html?w=$3&h=$4&img=../orixinais/$1/$n.png&t=$(python3 -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1]))' "$t")&s=$(python3 -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1]))' "$s")&fondo=$f"
    "$CH" --headless --no-sandbox --disable-gpu --hide-scrollbars --force-device-scale-factor=1 --allow-file-access-from-files --virtual-time-budget=3000 --window-size=$3,$4 --screenshot="$2/$n.png" "$u" 2>/dev/null
  done
}
saida android android/capturas 1080 1920
saida ios ios/capturas-6.3 1206 2622
saida ios ios/capturas-6.9 1320 2868
saida ios ios/capturas-6.5 1284 2778
