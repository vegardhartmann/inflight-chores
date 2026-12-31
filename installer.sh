#!/bin/zsh
# Installerer InFlight Chores i World of Warcraft: Forever (og rydder bort gammel FlyingHousework).
set -e
ROOT="${0:A:h}"
ADDONS_DIR="/Applications/World of Warcraft/_forever_/Interface/AddOns"
DST="$ADDONS_DIR/InFlightChores"

rm -rf "$ADDONS_DIR/FlyingHousework" "$DST"
mkdir -p "$DST"
cp "$ROOT/InFlightChores.toc" "$ROOT/FlightTimes.lua" "$ROOT/Chores.lua" "$ROOT/Engine.lua" "$ROOT/UI.lua" "$ROOT/LICENSE" "$DST/"
cp -R "$ROOT/Media" "$DST/"

echo "InFlight Chores installert i $DST."
echo "Start WoW på nytt første gang etter navnebyttet (deretter holder /reload)."
