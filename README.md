# InFlight Chores

A lightweight World of Warcraft addon (**WoW: Forever 1.60.1** & **Classic Era 1.15.9**) that turns flight paths into quick, practical real-life housework sprints — complete with flight countdowns, expert tips on how to actually get great at each chore, and smart follow-up reminders.

> *Standalone addon — no external libraries or other addons required.*

## Features
- **Flight time countdown & route learning:** Comes with 150+ Classic Azeroth flight times built in, estimates unknown routes from map distance on the first flight, and automatically learns exact times upon landing. Also shows estimated flight time right in the Flight Map tooltip before you click.
- **37 everyday chores + real pro tips:** Matched to your remaining flight time (from 45 seconds to 5+ minutes) across Laundry, Kitchen, Bathroom, Tidying, and Maintenance — each paired with genuinely useful domestic craft tips (e.g., how to read laundry care labels, 8-fold microfiber wiping, why modern dishwashers clean better when you scrape instead of pre-rinsing).
- **Daily essentials first:** Prioritizes everyday must-dos (dishwasher, laundry, kitchen counters, dining table, trash, hallway) before surfacing longer-term maintenance tasks (kettle descaling, dishwasher filters, door handles).
- **Multi-step follow-up chains:** Mark *"Start a load of laundry"* as done, and a later flight path (~65 min later) will remind you to *"Hang up the laundry"* — followed by folding the next day. Works the same way for dishwasher venting/unloading, soaking burnt pans, kettle descaling, trash bags, and airing out the bedroom.
- **Track progress in WoW style:** Classic `Housework 1/300` skill bar counts completed chores, while the footer tracks total minutes invested (`Today` and `Total`).
- **Landing chime & stay-open UI:** Plays an optional chime 15 seconds before landing and upon arrival so you hear it from the kitchen, and stays open after landing so you still have time to click **"I have done that"**.
- **English & Norwegian:** Switch anytime via `/language en`, `/language no`, or the `En`/`No` button in the header.
- **Hand-painted Warcraft-style art:** Custom gryphon-and-broom medallion crest, classic parchment backdrop, and bronze-riveted leather header banner.

## Slash Commands
- `/ifc` (or `/chores`) — show/hide the window
- `/ifc test [sec]` — simulate a flight (e.g. `/ifc test 90`)
- `/ifc done` — mark current chore done & immediately get a new tip
- `/ifc next` — skip to another tip without logging completion
- `/language [en|no]` — switch language (`en` or `no`)
- `/ifc laundry [min]` — manually queue a laundry hang-up reminder
- `/ifc sound` — toggle landing chimes
- `/ifc status` — print skill, minutes spent, and active follow-ups
- `/ifc resetpos` — re-center the window

## License
MIT — see [LICENSE](LICENSE).
