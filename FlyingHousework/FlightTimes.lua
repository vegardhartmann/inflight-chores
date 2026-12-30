-- Flying Housework: Flytid-database og ruteberegning for World of Warcraft: Forever.
-- Inneholder kjente flytider i Azeroth (Classic), og lærer automatisk nye ruter
-- første gang du flyr dem.

local _, NS = ...

-- Fjerner sone-suffiks etter komma (f.eks. "Auberdine, Darkshore" -> "Auberdine")
-- og normaliserer "City"-suffiks for stødig oppslag.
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

-- Kjente flytider i sekunder (Classic Azeroth).
-- Eventuelle WoW: Forever-spesifikke ruter estimeres ut fra avstand første gang
-- og lagres med eksakt målt tid når du lander.
NS.DefaultFlightTimes = {
    Alliance = {
        -- Kalimdor (spesielt grundig for nattalv / nordlige Kalimdor)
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

        -- Eastern Kingdoms (Alliance)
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
        -- Kalimdor (Horde)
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
        -- Eastern Kingdoms (Horde)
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

-- Slår opp flytid i prioritert rekkefølge:
-- 1) Lært fra dine egne flyturer i WoW: Forever
-- 2) Innebygd Classic Azeroth-tabell
-- 3) Avstandsbasert estimat fra taxi-kartet
-- Returnerer: sekunder, kilde ("learned" | "known" | "estimated" | "unknown")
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

    -- Fallback: sjekk begge faksjoner i tilfelle nøytrale noder (Ratchet, Booty Bay, Gadgetzan osv.)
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

-- Formaterer sekunder som "MM:SS" eller rundet opp til hele minutter for estimat.
function NS.FormatCountdown(sec, isEstimate)
    sec = math.max(0, math.ceil(sec or 0))
    local m = math.floor(sec / 60)
    local s = sec % 60
    if isEstimate then
        return string.format("~%d:%02d", m, s)
    end
    return string.format("%d:%02d", m, s)
end

-- Runder opp til hele minutter (f.eks. 130 sek -> "3 min") til lesbar tekst.
function NS.FormatMinutesUp(sec)
    local mins = math.max(1, math.ceil((sec or 60) / 60))
    return string.format("%d min", mins)
end
