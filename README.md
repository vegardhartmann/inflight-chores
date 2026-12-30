# Flying Housework (WoW: Forever-addon)

Addon til World of Warcraft: Forever (`Interface: 16001`) som gjør flight paths om til små, nyttige husarbeidsøkter med ekte profftips og oppfølgingslogikk.

## Installasjon
```bash
~/Kode/flying-housework/installer.sh
```
Skriv deretter `/reload` i WoW (eller start spillet på nytt).

## Funksjoner
- **Flytid og nedtelling:** Kjenner over 150 Classic Azeroth-ruter, estimerer nye WoW: Forever-ruter fra kartavstand første gang, og lærer eksakt tid automatisk når du lander. Viser også flytid i tooltip på Flight Map før du klikker.
- **37 hverdagsoppgaver med profftips:** Tilpasset flytiden (fra 45 sek til 5+ min) innen klesvask, kjøkken, bad, rydding og vedlikehold — med konkrete fagtips for å bli skikkelig god på hvert enkelt gjøremål.
- **Oppfølgingskjeder og historikk:** Setter du på en klesvask, foreslår addonet å henge den opp på en senere flight path (~65 min senere), og deretter å brette den dagen etter. Samme prinsipp for oppvaskmaskin, bløtlegging, vannkoker-avkalking, søppelpose og lufting av soverom. Prioriterer ellers oppgaver det er lenge siden du gjorde.
- **«Har gjort det» og «Nytt tips»:** Klikker du «Har gjort det», logges oppgaven, eventuell oppfølging settes i kø, din `Husarbeid`-ferdighet øker (1–300), og du får et nytt tips som passer gjenværende flytid.
- **Landingsvarsel med lyd:** Spiller lyd 15 sek før og ved landing (kan slås av/på med bjelleikonet eller `/fh lyd`), og holder vinduet åpent etter landing så du rekker å klikke «Har gjort det» når du kommer tilbake til pulten.

## Slash-kommandoer
- `/fh` – åpne/lukk vinduet
- `/fh test [sek]` – start simulert flytur (standard 180 sek)
- `/fh done` – marker oppgaven ferdig og få nytt tips (fint til makro / Xbox-kontroll)
- `/fh next` – hopp til nytt tips uten å logge som gjort
- `/fh vask [min]` – start vaskemaskin-oppfølging manuelt
- `/fh lyd` – slå landingsvarsel av/på
- `/fh status` – vis ferdighet, fullførte og aktive oppfølginger
- `/fh resetpos` – tilbakestill vindusposisjonen

## Grafikk
Spesiallaget håndmalt Warcraft-grafikk i `art/`, konvertert til 32-bits ukomprimert `.tga` i `FlyingHousework/Media/` med `scripts/convert_tga.py`:
- `crest.tga` (256×256) – gyllen griff-medaljong med kost og såpebobler
- `parchment_bg.tga` (512×512) – pergamentbakgrunn i Classic Quest Log-stil
- `header_banner.tga` (512×128) – mørkt lær- og bronsebanner med nagler
