-- InFlight Chores: Localization (EN/NO), flight time database, and route estimator
-- for World of Warcraft: Forever and Classic Era.

local _, NS = ...

-- ===========================================================================
-- Localization (English default + Norwegian)
-- ===========================================================================
NS.Strings = {
    en = {
        ADDON_TITLE        = "InFlight Chores",
        ROUTE_READY        = "Ready for your next flight",
        NO_ACTIVE_FLIGHT   = "No active flight",
        BTN_DONE           = "I have done that",
        BTN_NEXT           = "New tip",
        SKILL_BAR          = "Housework %d/%d",
        STATS_MINUTES      = "Today: %s  ·  Total: %s",
        UPCOMING_READY     = "Follow-up ready: %s",
        UPCOMING_WAIT      = "Next follow-up: %s (in ~%d min)",
        FOLLOWUP_BADGE     = "Follow-up  ·  %s (%s)",
        FOLLOWUP_DEFAULT   = "Follow-up",
        META_NEW           = "not done yet",
        META_LAST          = "last %s",
        PROTIP_DEFAULT     = "Pro tip",
        FLIGHT_UNKNOWN     = "Timing new route — est. %s",
        FLIGHT_START       = "Flight time: %s (%s)",
        FLIGHT_REMAINING   = "Time left: %s",
        FLIGHT_SOON        = "Landing soon! %s",
        FLIGHT_OVERRUN     = "Landing soon · elapsed %s",
        FLIGHT_LANDED      = "Landed in %s (%s) — did you make it?",
        ORIGIN_FALLBACK    = "Departure",
        DEST_FALLBACK      = "Destination",
        TOOLTIP_FLIGHT     = "Flight time: %s (%s)  ·  InFlight Chores",
        SOUND_TT_TITLE     = "Landing chime",
        SOUND_TT_ON        = "On: plays a sound 15s before and upon landing.",
        SOUND_TT_OFF       = "Off: click to enable landing chimes.",
        LANG_TT_TITLE      = "Language / Språk",
        LANG_TT_BODY       = "Current: English. Click to switch to Norwegian (or use /language).",
        CHAT_SKILL_UP      = "|cff6699ffYour skill in Housework has increased to %d.|r",
        CHAT_FOLLOWUP_ADD  = "|cffffd100InFlight Chores:|r Queued follow-up \"%s\" in ~%d min.",
        CHAT_SOUND_ON      = "|cffffd100InFlight Chores:|r Landing sound is now ON.",
        CHAT_SOUND_OFF     = "|cffffd100InFlight Chores:|r Landing sound is now OFF.",
        CHAT_LANG_SET      = "|cffffd100InFlight Chores:|r Language set to English.",
        CHAT_LANG_USAGE    = "|cffffd100InFlight Chores:|r Current language: English. Use /language en or /language no.",
        CHAT_TEST_START    = "|cffffd100InFlight Chores:|r Started test flight (%d sec).",
        CHAT_NO_OPEN_CHORE = "|cffffd100InFlight Chores:|r No chore open. Type /ifc to show one.",
        CHAT_LAUNDRY_SET   = "|cffffd100InFlight Chores:|r Follow-up \"Hang up the laundry\" ready in ~%d min.",
        CHAT_POS_RESET     = "|cffffd100InFlight Chores:|r Window position reset to center.",
        CHAT_STATUS_HEAD   = "|cffffd100InFlight Chores:|r Housework %d/%d · Time today: %s (total %s) · Learned routes: %d",
        CHAT_STATUS_NONE   = "  No active follow-ups right now.",
        CHAT_STATUS_ITEM   = "  · Follow-up: %s (%s)",
        CHAT_READY_NOW     = "ready now!",
        CHAT_IN_MIN        = "in ~%d min",
        CHAT_HELP_HEADER   = "|cffffd100InFlight Chores commands:|r",
        CHAT_HELP_1        = "  /ifc               – show/hide window (also /chores)",
        CHAT_HELP_2        = "  /ifc test [sec]    – simulate a flight (e.g. /ifc test 90)",
        CHAT_HELP_3        = "  /ifc done          – mark chore done & get a new tip",
        CHAT_HELP_4        = "  /ifc next          – skip to another tip",
        CHAT_HELP_5        = "  /language [en|no]  – switch language (or /ifc language)",
        CHAT_HELP_6        = "  /ifc laundry [min] – queue a laundry hang-up reminder",
        CHAT_HELP_7        = "  /ifc sound         – toggle landing chime",
        CHAT_HELP_8        = "  /ifc status        – show skill, minutes and follow-ups",
        CHAT_HELP_9        = "  /ifc resetpos      – re-center the window",
        AGO_MIN            = "%d min ago",
        AGO_HR_MIN         = "%dh %dm ago",
        AGO_HR             = "%dh ago",
        AGO_DAYS           = "%d days ago",
        DUR_MIN            = "%d min",
        DUR_HR_MIN         = "%dh %dm",
        DUR_HR             = "%dh",
        LAUNDRY_REASON     = "You started the laundry",
        CAT_klesvask       = "Laundry",
        CAT_kjokken        = "Kitchen",
        CAT_bad            = "Bathroom",
        CAT_rydding        = "Tidying",
        CAT_vedlikehold    = "Maintenance",
    },
    no = {
        ADDON_TITLE        = "InFlight Chores",
        ROUTE_READY        = "Klar for neste flytur",
        NO_ACTIVE_FLIGHT   = "Ingen aktiv flytur",
        BTN_DONE           = "Har gjort det",
        BTN_NEXT           = "Nytt tips",
        SKILL_BAR          = "Husarbeid %d/%d",
        STATS_MINUTES      = "I dag: %s  ·  Totalt: %s",
        UPCOMING_READY     = "Oppfølging klar: %s",
        UPCOMING_WAIT      = "Neste oppfølging: %s (om ca. %d min)",
        FOLLOWUP_BADGE     = "Oppfølging  ·  %s (%s)",
        FOLLOWUP_DEFAULT   = "Oppfølging",
        META_NEW           = "ny oppgave",
        META_LAST          = "sist %s",
        PROTIP_DEFAULT     = "Profftips",
        FLIGHT_UNKNOWN     = "Måler ny rute — ca. %s",
        FLIGHT_START       = "Flytid: %s (%s)",
        FLIGHT_REMAINING   = "Flytid igjen: %s",
        FLIGHT_SOON        = "Snart framme! %s",
        FLIGHT_OVERRUN     = "Snart framme · fløyet %s",
        FLIGHT_LANDED      = "Landet i %s (%s) — rakk du det?",
        ORIGIN_FALLBACK    = "Avgang",
        DEST_FALLBACK      = "Destinasjon",
        TOOLTIP_FLIGHT     = "Flytid: %s (%s)  ·  InFlight Chores",
        SOUND_TT_TITLE     = "Landingslyd",
        SOUND_TT_ON        = "På: spiller lyd 15 sek før og ved landing.",
        SOUND_TT_OFF       = "Av: klikk for å slå på landingsvarsel.",
        LANG_TT_TITLE      = "Språk / Language",
        LANG_TT_BODY       = "Valgt: Norsk. Klikk for å bytte til engelsk (eller bruk /language).",
        CHAT_SKILL_UP      = "|cff6699ffFerdigheten din i Husarbeid har økt til %d.|r",
        CHAT_FOLLOWUP_ADD  = "|cffffd100InFlight Chores:|r Lagt inn oppfølging «%s» om ca. %d min.",
        CHAT_SOUND_ON      = "|cffffd100InFlight Chores:|r Landingslyd er nå PÅ.",
        CHAT_SOUND_OFF     = "|cffffd100InFlight Chores:|r Landingslyd er nå AV.",
        CHAT_LANG_SET      = "|cffffd100InFlight Chores:|r Språk satt til norsk.",
        CHAT_LANG_USAGE    = "|cffffd100InFlight Chores:|r Valgt språk: Norsk. Bruk /language en eller /language no.",
        CHAT_TEST_START    = "|cffffd100InFlight Chores:|r Startet testflytur (%d sek).",
        CHAT_NO_OPEN_CHORE = "|cffffd100InFlight Chores:|r Ingen oppgave oppe. Skriv /ifc for å åpne.",
        CHAT_LAUNDRY_SET   = "|cffffd100InFlight Chores:|r Oppfølging «Heng opp klesvasken» klar om ca. %d min.",
        CHAT_POS_RESET     = "|cffffd100InFlight Chores:|r Vinduet er sentrert igjen.",
        CHAT_STATUS_HEAD   = "|cffffd100InFlight Chores:|r Husarbeid %d/%d · Tid i dag: %s (totalt %s) · Lærte ruter: %d",
        CHAT_STATUS_NONE   = "  Ingen aktive oppfølginger akkurat nå.",
        CHAT_STATUS_ITEM   = "  · Oppfølging: %s (%s)",
        CHAT_READY_NOW     = "klar nå!",
        CHAT_IN_MIN        = "om ca. %d min",
        CHAT_HELP_HEADER   = "|cffffd100InFlight Chores kommandoer:|r",
        CHAT_HELP_1        = "  /ifc               – åpne/lukk vinduet (også /chores)",
        CHAT_HELP_2        = "  /ifc test [sek]    – test en flytur (f.eks. /ifc test 90)",
        CHAT_HELP_3        = "  /ifc done          – marker ferdig og få nytt tips",
        CHAT_HELP_4        = "  /ifc next          – hopp til et nytt tips",
        CHAT_HELP_5        = "  /language [en|no]  – bytt språk (eller /ifc language)",
        CHAT_HELP_6        = "  /ifc vask [min]    – legg inn påminnelse om å henge opp vask",
        CHAT_HELP_7        = "  /ifc lyd           – slå landingsvarsel av/på",
        CHAT_HELP_8        = "  /ifc status        – vis ferdighet, minutter og oppfølginger",
        CHAT_HELP_9        = "  /ifc resetpos      – sentrer vinduet igjen",
        AGO_MIN            = "%d min siden",
        AGO_HR_MIN         = "%d t %d min siden",
        AGO_HR             = "%d t siden",
        AGO_DAYS           = "%d dager siden",
        DUR_MIN            = "%d min",
        DUR_HR_MIN         = "%d t %d min",
        DUR_HR             = "%d t",
        LAUNDRY_REASON     = "Du satte på klesvasken",
        CAT_klesvask       = "Klesvask",
        CAT_kjokken        = "Kjøkken",
        CAT_bad            = "Bad",
        CAT_rydding        = "Rydding",
        CAT_vedlikehold    = "Vedlikehold",
    },
}

function NS.GetLang()
    if NS.db and NS.db.settings and NS.db.settings.lang == "no" then
        return "no"
    end
    return "en"
end

function NS.T(key, ...)
    local lang = NS.GetLang()
    local tbl = NS.Strings[lang] or NS.Strings.en
    local str = tbl[key] or NS.Strings.en[key] or key
    if select("#", ...) > 0 then
        return string.format(str, ...)
    end
    return str
end

function NS.FormatDurationMinutes(totalMins)
    local mins = math.max(0, math.floor(totalMins or 0))
    if mins < 60 then
        return NS.T("DUR_MIN", mins)
    end
    local h = math.floor(mins / 60)
    local m = mins % 60
    if m == 0 then
        return NS.T("DUR_HR", h)
    end
    return NS.T("DUR_HR_MIN", h, m)
end

-- ===========================================================================
-- Flight node normalization & Classic Azeroth duration database
-- ===========================================================================
function NS.NormalizeNodeName(name)
    if not name or name == "" then return "" end
    local short = name:match("^([^,]+)") or name
    short = short:gsub("^%s+", ""):gsub("%s+$", "")
    short = short:gsub("%s+City$", "")
    return short
end

function NS.MakeRouteKey(src, dst)
    return NS.NormalizeNodeName(src) .. "->" .. NS.NormalizeNodeName(dst)
end

NS.DefaultFlightTimes = {
    Alliance = {
        -- Kalimdor
        ["Rut'theran Village->Auberdine"] = 85,
        ["Auberdine->Rut'theran Village"] = 84,
        ["Auberdine->Astranaar"] = 167,
        ["Astranaar->Auberdine"] = 148,
        ["Auberdine->Moonglade"] = 151,
        ["Moonglade->Auberdine"] = 142,
        ["Auberdine->Everlook"] = 276,
        ["Everlook->Auberdine"] = 281,
        ["Auberdine->Talonbranch Glade"] = 189,
        ["Talonbranch Glade->Auberdine"] = 188,
        ["Auberdine->Stonetalon Peak"] = 181,
        ["Stonetalon Peak->Auberdine"] = 177,
        ["Auberdine->Nijel's Point"] = 291,
        ["Nijel's Point->Auberdine"] = 282,
        ["Auberdine->Feathermoon"] = 472,
        ["Feathermoon->Auberdine"] = 468,
        ["Auberdine->Theramore"] = 676,
        ["Theramore->Auberdine"] = 617,
        ["Auberdine->Ratchet"] = 432,
        ["Ratchet->Auberdine"] = 430,
        ["Auberdine->Gadgetzan"] = 695,
        ["Gadgetzan->Auberdine"] = 692,
        ["Rut'theran Village->Astranaar"] = 261,
        ["Astranaar->Rut'theran Village"] = 231,
        ["Rut'theran Village->Moonglade"] = 236,
        ["Moonglade->Rut'theran Village"] = 226,
        ["Rut'theran Village->Everlook"] = 362,
        ["Everlook->Rut'theran Village"] = 365,
        ["Rut'theran Village->Nijel's Point"] = 376,
        ["Nijel's Point->Rut'theran Village"] = 366,
        ["Rut'theran Village->Theramore"] = 761,
        ["Theramore->Rut'theran Village"] = 701,
        ["Astranaar->Stonetalon Peak"] = 153,
        ["Stonetalon Peak->Astranaar"] = 154,
        ["Astranaar->Talrendis Point"] = 150,
        ["Talrendis Point->Astranaar"] = 153,
        ["Astranaar->Ratchet"] = 283,
        ["Ratchet->Astranaar"] = 284,
        ["Astranaar->Theramore"] = 381,
        ["Theramore->Astranaar"] = 383,
        ["Astranaar->Nijel's Point"] = 279,
        ["Nijel's Point->Astranaar"] = 273,
        ["Astranaar->Feathermoon"] = 510,
        ["Feathermoon->Astranaar"] = 505,
        ["Astranaar->Everlook"] = 319,
        ["Everlook->Astranaar"] = 329,
        ["Stonetalon Peak->Nijel's Point"] = 127,
        ["Nijel's Point->Stonetalon Peak"] = 126,
        ["Nijel's Point->Feathermoon"] = 232,
        ["Feathermoon->Nijel's Point"] = 227,
        ["Nijel's Point->Theramore"] = 308,
        ["Theramore->Nijel's Point"] = 334,
        ["Feathermoon->Thalanaar"] = 159,
        ["Thalanaar->Feathermoon"] = 179,
        ["Feathermoon->Cenarion Hold"] = 174,
        ["Cenarion Hold->Feathermoon"] = 175,
        ["Thalanaar->Theramore"] = 160,
        ["Theramore->Thalanaar"] = 162,
        ["Thalanaar->Gadgetzan"] = 171,
        ["Gadgetzan->Thalanaar"] = 177,
        ["Theramore->Ratchet"] = 115,
        ["Ratchet->Theramore"] = 106,
        ["Theramore->Gadgetzan"] = 157,
        ["Gadgetzan->Theramore"] = 154,
        ["Theramore->Talrendis Point"] = 241,
        ["Talrendis Point->Theramore"] = 235,
        ["Ratchet->Talrendis Point"] = 135,
        ["Talrendis Point->Ratchet"] = 135,
        ["Talrendis Point->Everlook"] = 178,
        ["Everlook->Talrendis Point"] = 176,
        ["Talrendis Point->Talonbranch Glade"] = 282,
        ["Talonbranch Glade->Talrendis Point"] = 288,
        ["Everlook->Moonglade"] = 134,
        ["Moonglade->Everlook"] = 131,
        ["Everlook->Talonbranch Glade"] = 122,
        ["Talonbranch Glade->Everlook"] = 121,
        ["Gadgetzan->Marshal's Refuge"] = 108,
        ["Marshal's Refuge->Gadgetzan"] = 105,
        ["Gadgetzan->Cenarion Hold"] = 197,
        ["Cenarion Hold->Gadgetzan"] = 200,
        ["Marshal's Refuge->Cenarion Hold"] = 100,
        ["Cenarion Hold->Marshal's Refuge"] = 96,

        -- Eastern Kingdoms
        ["Stormwind->Ironforge"] = 205,
        ["Ironforge->Stormwind"] = 210,
        ["Stormwind->Sentinel Hill"] = 78,
        ["Sentinel Hill->Stormwind"] = 86,
        ["Stormwind->Lakeshire"] = 113,
        ["Lakeshire->Stormwind"] = 113,
        ["Stormwind->Darkshire"] = 116,
        ["Darkshire->Stormwind"] = 88,
        ["Stormwind->Booty Bay"] = 245,
        ["Booty Bay->Stormwind"] = 220,
        ["Stormwind->Nethergarde Keep"] = 176,
        ["Nethergarde Keep->Stormwind"] = 189,
        ["Stormwind->Morgan's Vigil"] = 157,
        ["Morgan's Vigil->Stormwind"] = 151,
        ["Stormwind->Thorium Point"] = 250,
        ["Thorium Point->Stormwind"] = 242,
        ["Stormwind->Menethil Harbor"] = 342,
        ["Menethil Harbor->Stormwind"] = 260,
        ["Stormwind->Southshore"] = 411,
        ["Southshore->Stormwind"] = 367,
        ["Stormwind->Refuge Pointe"] = 447,
        ["Refuge Pointe->Stormwind"] = 389,
        ["Stormwind->Aerie Peak"] = 508,
        ["Aerie Peak->Stormwind"] = 429,
        ["Stormwind->Chillwind Camp"] = 506,
        ["Chillwind Camp->Stormwind"] = 432,
        ["Stormwind->Light's Hope Chapel"] = 563,
        ["Light's Hope Chapel->Stormwind"] = 491,
        ["Sentinel Hill->Darkshire"] = 97,
        ["Darkshire->Sentinel Hill"] = 93,
        ["Sentinel Hill->Lakeshire"] = 130,
        ["Lakeshire->Sentinel Hill"] = 133,
        ["Sentinel Hill->Booty Bay"] = 185,
        ["Booty Bay->Sentinel Hill"] = 181,
        ["Darkshire->Lakeshire"] = 60,
        ["Lakeshire->Darkshire"] = 60,
        ["Darkshire->Booty Bay"] = 171,
        ["Booty Bay->Darkshire"] = 175,
        ["Darkshire->Nethergarde Keep"] = 97,
        ["Nethergarde Keep->Darkshire"] = 91,
        ["Lakeshire->Morgan's Vigil"] = 61,
        ["Morgan's Vigil->Lakeshire"] = 64,
        ["Ironforge->Thelsamar"] = 101,
        ["Thelsamar->Ironforge"] = 109,
        ["Ironforge->Menethil Harbor"] = 128,
        ["Menethil Harbor->Ironforge"] = 89,
        ["Ironforge->Thorium Point"] = 87,
        ["Thorium Point->Ironforge"] = 94,
        ["Ironforge->Morgan's Vigil"] = 172,
        ["Morgan's Vigil->Ironforge"] = 187,
        ["Ironforge->Southshore"] = 206,
        ["Southshore->Ironforge"] = 206,
        ["Ironforge->Refuge Pointe"] = 253,
        ["Refuge Pointe->Ironforge"] = 271,
        ["Ironforge->Aerie Peak"] = 298,
        ["Aerie Peak->Ironforge"] = 256,
        ["Ironforge->Chillwind Camp"] = 294,
        ["Chillwind Camp->Ironforge"] = 260,
        ["Ironforge->Light's Hope Chapel"] = 349,
        ["Light's Hope Chapel->Ironforge"] = 369,
        ["Ironforge->Booty Bay"] = 440,
        ["Booty Bay->Ironforge"] = 466,
        ["Thelsamar->Menethil Harbor"] = 152,
        ["Menethil Harbor->Thelsamar"] = 163,
        ["Thelsamar->Refuge Pointe"] = 164,
        ["Refuge Pointe->Thelsamar"] = 171,
        ["Menethil Harbor->Southshore"] = 107,
        ["Southshore->Menethil Harbor"] = 110,
        ["Menethil Harbor->Refuge Pointe"] = 113,
        ["Refuge Pointe->Menethil Harbor"] = 125,
        ["Menethil Harbor->Aerie Peak"] = 176,
        ["Aerie Peak->Menethil Harbor"] = 176,
        ["Menethil Harbor->Chillwind Camp"] = 187,
        ["Chillwind Camp->Menethil Harbor"] = 194,
        ["Southshore->Refuge Pointe"] = 74,
        ["Refuge Pointe->Southshore"] = 86,
        ["Southshore->Aerie Peak"] = 71,
        ["Aerie Peak->Southshore"] = 67,
        ["Southshore->Chillwind Camp"] = 81,
        ["Chillwind Camp->Southshore"] = 85,
        ["Aerie Peak->Chillwind Camp"] = 54,
        ["Chillwind Camp->Aerie Peak"] = 66,
        ["Aerie Peak->Light's Hope Chapel"] = 163,
        ["Light's Hope Chapel->Aerie Peak"] = 175,
        ["Chillwind Camp->Light's Hope Chapel"] = 147,
        ["Light's Hope Chapel->Chillwind Camp"] = 151,
        ["Thorium Point->Morgan's Vigil"] = 96,
        ["Morgan's Vigil->Thorium Point"] = 104,
    },
    Horde = {
        -- Kalimdor
        ["Orgrimmar->Crossroads"] = 110,
        ["Crossroads->Orgrimmar"] = 142,
        ["Orgrimmar->Thunder Bluff"] = 207,
        ["Thunder Bluff->Orgrimmar"] = 207,
        ["Orgrimmar->Ratchet"] = 148,
        ["Ratchet->Orgrimmar"] = 171,
        ["Orgrimmar->Splintertree Post"] = 89,
        ["Splintertree Post->Orgrimmar"] = 96,
        ["Orgrimmar->Valormok"] = 99,
        ["Valormok->Orgrimmar"] = 101,
        ["Orgrimmar->Everlook"] = 240,
        ["Everlook->Orgrimmar"] = 250,
        ["Orgrimmar->Gadgetzan"] = 417,
        ["Gadgetzan->Orgrimmar"] = 417,
        ["Crossroads->Camp Taurajo"] = 73,
        ["Camp Taurajo->Crossroads"] = 79,
        ["Crossroads->Ratchet"] = 52,
        ["Ratchet->Crossroads"] = 68,
        ["Crossroads->Thunder Bluff"] = 182,
        ["Thunder Bluff->Crossroads"] = 159,
        ["Crossroads->Freewind Post"] = 184,
        ["Freewind Post->Crossroads"] = 194,
        ["Crossroads->Gadgetzan"] = 303,
        ["Gadgetzan->Crossroads"] = 304,
        ["Crossroads->Sun Rock Retreat"] = 150,
        ["Sun Rock Retreat->Crossroads"] = 150,
        ["Thunder Bluff->Camp Taurajo"] = 87,
        ["Camp Taurajo->Thunder Bluff"] = 114,
        ["Thunder Bluff->Freewind Post"] = 204,
        ["Freewind Post->Thunder Bluff"] = 225,
        ["Thunder Bluff->Gadgetzan"] = 290,
        ["Gadgetzan->Thunder Bluff"] = 304,
        ["Thunder Bluff->Shadowprey Village"] = 159,
        ["Shadowprey Village->Thunder Bluff"] = 178,
        ["Thunder Bluff->Camp Mojache"] = 252,
        ["Camp Mojache->Thunder Bluff"] = 259,
        ["Freewind Post->Gadgetzan"] = 93,
        ["Gadgetzan->Freewind Post"] = 87,
        ["Gadgetzan->Marshal's Refuge"] = 108,
        ["Marshal's Refuge->Gadgetzan"] = 105,
        ["Gadgetzan->Cenarion Hold"] = 197,
        ["Cenarion Hold->Gadgetzan"] = 200,
        -- Eastern Kingdoms
        ["Undercity->Tarren Mill"] = 139,
        ["Tarren Mill->Undercity"] = 139,
        ["Undercity->The Sepulcher"] = 106,
        ["The Sepulcher->Undercity"] = 112,
        ["Undercity->Hammerfall"] = 301,
        ["Hammerfall->Undercity"] = 259,
        ["Undercity->Light's Hope Chapel"] = 261,
        ["Light's Hope Chapel->Undercity"] = 262,
        ["Undercity->Kargath"] = 488,
        ["Kargath->Undercity"] = 497,
        ["Undercity->Grom'gol"] = 665,
        ["Grom'gol->Undercity"] = 670,
        ["Undercity->Booty Bay"] = 740,
        ["Booty Bay->Undercity"] = 745,
        ["Grom'gol->Booty Bay"] = 81,
        ["Booty Bay->Grom'gol"] = 75,
        ["Grom'gol->Stonard"] = 179,
        ["Stonard->Grom'gol"] = 180,
        ["Grom'gol->Kargath"] = 236,
        ["Kargath->Grom'gol"] = 230,
        ["Kargath->Flame Crest"] = 87,
        ["Flame Crest->Kargath"] = 86,
        ["Kargath->Thorium Point"] = 56,
        ["Thorium Point->Kargath"] = 56,
        ["Kargath->Booty Bay"] = 298,
        ["Booty Bay->Kargath"] = 304,
        ["Tarren Mill->Hammerfall"] = 117,
        ["Hammerfall->Tarren Mill"] = 117,
        ["Hammerfall->Kargath"] = 259,
        ["Kargath->Hammerfall"] = 263,
    },
}

function NS.LookupFlightDuration(faction, src, dst, routeDist)
    local db = NS.db
    local key = NS.MakeRouteKey(src, dst)
    faction = faction or UnitFactionGroup("player") or "Alliance"

    if db and db.flightTimes and db.flightTimes[faction] and db.flightTimes[faction][key] then
        return db.flightTimes[faction][key], "learned"
    end

    local defaults = NS.DefaultFlightTimes[faction]
    if defaults and defaults[key] then
        return defaults[key], "known"
    end

    local other = (faction == "Alliance") and "Horde" or "Alliance"
    if NS.DefaultFlightTimes[other] and NS.DefaultFlightTimes[other][key] then
        return NS.DefaultFlightTimes[other][key], "known"
    end

    if routeDist and routeDist > 0.005 then
        local secPerUnit = (db and db.secPerUnit) or 380
        local est = math.floor(routeDist * secPerUnit + 0.5)
        est = math.max(40, math.min(720, est))
        return est, "estimated"
    end

    return 180, "unknown"
end

function NS.FormatCountdown(sec, isEstimate)
    sec = math.max(0, math.ceil(sec or 0))
    local m = math.floor(sec / 60)
    local s = sec % 60
    if isEstimate then
        return string.format("~%d:%02d", m, s)
    end
    return string.format("%d:%02d", m, s)
end

function NS.FormatMinutesUp(sec)
    local mins = math.max(1, math.ceil((sec or 60) / 60))
    return NS.T("DUR_MIN", mins)
end
