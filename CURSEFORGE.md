# CurseForge Upload Kit – InFlight Chores

Alt du trenger for å opprette prosjektsiden på [authors.curseforge.com](https://authors.curseforge.com/).

## Filer klare til opplasting
- **Logo (512×512 PNG, gjennomsiktig bakgrunn):** `release/logo-512.png`
- **Addon-zip (Release v1.1.0):** `release/InFlightChores-1.1.0.zip`

## Feltene på CurseForge
- **Game:** World of Warcraft
- **Project Name:** `InFlight Chores`
- **Category:** `Miscellaneous` (ev. sekundær: `Map & Minimap`)
- **License:** `MIT License`
- **Supported Game Versions (på filen):** `Forever 1.60.1` og `Classic Era 1.15.9`
- **Release Type:** `Release` *(viktig for at den skal vises i CurseForge-appen!)*

## Summary (kort tekst til søkeresultat)
```
Shows your flight path countdown and suggests quick real-life housework with pro tips and follow-up reminders while you fly.
```

## Description (Markdown – lim rett inn)
```markdown
**Turn Azeroth flight paths into quick, satisfying real-life housework wins.**

Every time you hop on a gryphon, hippogryph, bat, or wyvern, **InFlight Chores** pops up in the center of your screen with your remaining flight time, a practical everyday chore that fits the flight, and a genuinely useful pro tip to help you get better at it.

*(Standalone addon — independent project, does not require InFlight or any external libraries.)*

### Features
- **Flight countdown & route learning:** Includes 150+ Classic Azeroth flight times out of the box, estimates new/custom routes from map distance on your first trip, and learns exact durations automatically on landing. Also adds estimated flight time to the Flight Map tooltip.
- **37 everyday chores + real pro tips:** Sized from 45 seconds to 5+ minutes across Laundry, Kitchen, Bathroom, Tidying, and Maintenance. Example: a 3-minute flight suggests starting a load of laundry, paired with a quick guide to reading wash-care labels.
- **Daily essentials first:** Prioritizes everyday must-dos (dishwasher, laundry, counters, dining table, trash) before longer-term maintenance tasks (kettle descaling, filters, door handles).
- **Smart follow-up chains:** Mark *"Start a load of laundry"* as done, and a later flight (~65 min later) suggests *"Hang up the laundry"* — followed by folding once it's dry. Includes chains for the dishwasher, soaking pans, descaling the kettle, trash, and airing out the bedroom.
- **"I have done that" & "New tip":** Click **"I have done that"** to log the chore, queue any follow-up, level your **Housework (1–300)** skill, add to your total minutes spent, and immediately get another tip for the rest of the flight.
- **Landing chime:** Optional sound 15 seconds before landing and on arrival so you hear it from across the room — and the panel stays open after landing until you click done or enter combat.
- **English & Norwegian built in:** Switch live with `/language en`, `/language no`, or the `En`/`No` header button.

### Commands
- `/ifc` or `/chores` — toggle the window
- `/ifc test 90` — test with a simulated 90-second flight
- `/ifc done` / `/ifc next` — keyboard/gamepad-macro friendly triggers
- `/language en` or `/language no` — switch language
- `/ifc laundry` — manually queue a laundry hang-up reminder
- `/ifc sound` — toggle landing chime
- `/ifc status` — show skill, total minutes, and active follow-ups
- `/ifc resetpos` — re-center the window
```

## Koble på automatisk publisering senere (valgfritt)
Når prosjektsiden er opprettet på CurseForge:
1. Kopier **Project ID** fra høyre kolonne på prosjektsiden og legg den inn på `## X-Curse-Project-ID:` i `InFlightChores.toc`.
2. Lag en API-token på `authors.curseforge.com/account/api-tokens` og legg den inn som GitHub Secret `CF_API_KEY` under `Settings → Secrets and variables → Actions` på `vegardhartmann/inflight-chores`.
3. Etter det vil hver `git tag v1.2.0 && git push --tags` pakke og publisere automatisk!
