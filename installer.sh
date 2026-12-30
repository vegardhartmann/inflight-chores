#!/bin/zsh
# Kopierer Flying Housework inn i World of Warcraft: Forever.
set -e
SRC="${0:A:h}/FlyingHousework"
DST="/Applications/World of Warcraft/_forever_/Interface/AddOns/FlyingHousework"
rm -rf "$DST"
cp -R "$SRC" "$DST"
echo "Flying Housework installert i $DST. Skriv /reload i WoW."
