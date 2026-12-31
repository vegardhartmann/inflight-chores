# Endringslogg – InFlight Chores

- **2026-12-31 02:15** – Døpt om til **InFlight Chores** (`InFlightChores`), lagt til støtte for både WoW: Forever (`16001`) og Classic Era (`11509`), MIT-lisens, `.pkgmeta`, GitHub Actions med BigWigs Packager, 512×512 PNG-logo, ferdig CurseForge-zip og opplastingsguide (`CURSEFORGE.md`). Publisert til offentlig repo `vegardhartmann/inflight-chores`.
- **2026-12-31 01:18** – v1.1.0 etter første test i WoW: Forever:
  - Oversatt hele addonet til engelsk som standard (inkludert alle 37 oppgaver og profftips), med norsk som valgfritt språk via `/language [en|no]`, `/fh language [en|no]` og en `En`/`No`-knapp i toppbanneret.
  - Lagt inn prioritetsnivåer (`tier 1–3`) slik at vanlige hverdagsoppgaver (oppvaskmaskin, klesvask, benker, spisebord, søppel, gang) alltid foreslås før mer langsiktig vedlikehold (avkalking, filtre, dørhåndtak).
  - Sentrert vinduet som standard (`CENTER`, `0, 40`), inkludert automatisk flytting ved migrering fra v1.
  - Byttet bunntelleren fra antall oppgaver til totale minutter brukt på husarbeid (`Today: X min · Total: Y min`), mens `Housework 1/300` teller antall fullførte oppgaver.
- **2026-12-31 00:56** – Første versjon (v1.0.0) bygget og installert i WoW: Forever (`Interface: 16001`). Laget flytid-database med selvlæring og avstandsestimat (`FlightTimes.lua`), 37 norske husarbeidsoppgaver med profftips og oppfølgingskjeder (`Chores.lua`), intern poeng-/oppfølgingsmotor og Husarbeid-ferdighet 1–300 (`Engine.lua`), WoW-grensesnitt med spesialtegnet `.tga`-grafikk, Flight Map-tooltip og slash-kommandoer (`UI.lua`).
