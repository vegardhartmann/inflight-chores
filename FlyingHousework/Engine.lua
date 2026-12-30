-- Flying Housework: Intern logikk for flysporing, smart valg av husarbeid,
-- oppfølgingskjeder, historikk og Husarbeid-ferdighet (1–300).

local ADDON_NAME, NS = ...

local MAX_SKILL = 300
local TAXI_POLL_SEC = 0.5
local LANDING_WARNING_SEC = 15

-- ===========================================================================
-- Standard lagret database
-- ===========================================================================
local function EnsureDB()
    FlyingHouseworkDB = FlyingHouseworkDB or {}
    local db = FlyingHouseworkDB
    db.version = 1
    db.flightTimes = db.flightTimes or { Alliance = {}, Horde = {} }
    db.flightTimes.Alliance = db.flightTimes.Alliance or {}
    db.flightTimes.Horde = db.flightTimes.Horde or {}
    db.secPerUnit = db.secPerUnit or 380
    db.secPerUnitSamples = db.secPerUnitSamples or 0
    db.lastDone = db.lastDone or {}         -- [choreId] = unix time()
    db.doneCount = db.doneCount or {}       -- [choreId] = antall
    db.pendingFollowUps = db.pendingFollowUps or {} -- liste av { choreId, readyAt, expiresAt, triggeredAt, reason }
    db.recentCategories = db.recentCategories or {}
    db.skill = db.skill or 1
    db.totalCompleted = db.totalCompleted or 0
    db.todayDate = db.todayDate or date("%Y-%m-%d")
    db.todayCompleted = db.todayCompleted or 0
    db.settings = db.settings or {}
    if db.settings.sound == nil then db.settings.sound = true end
    if db.settings.autoShow == nil then db.settings.autoShow = true end
    if db.settings.showTooltip == nil then db.settings.showTooltip = true end

    -- Nullstill dagens teller ved nytt døgn
    local today = date("%Y-%m-%d")
    if db.todayDate ~= today then
        db.todayDate = today
        db.todayCompleted = 0
    end

    NS.db = db
    return db
end

-- ===========================================================================
-- Oppfølgingskø (f.eks. satt på klesvask -> heng opp om ~65 min)
-- ===========================================================================
function NS.PruneFollowUps()
    local db = EnsureDB()
    local now = time()
    local kept = {}
    for _, item in ipairs(db.pendingFollowUps) do
        if item.expiresAt and item.expiresAt > now and NS.ChoresById[item.choreId] then
            kept[#kept + 1] = item
        end
    end
    db.pendingFollowUps = kept
end

function NS.QueueFollowUp(choreId, delayMin, expireMin, reason)
    local db = EnsureDB()
    if not NS.ChoresById[choreId] then return end
    local now = time()
    -- Unngå duplikater for samme oppfølgingsoppgave: oppdater eksisterende
    for _, item in ipairs(db.pendingFollowUps) do
        if item.choreId == choreId then
            item.triggeredAt = now
            item.readyAt = now + (delayMin or 60) * 60
            item.expiresAt = now + (expireMin or 720) * 60
            item.reason = reason or item.reason
            return
        end
    end
    db.pendingFollowUps[#db.pendingFollowUps + 1] = {
        choreId = choreId,
        triggeredAt = now,
        readyAt = now + (delayMin or 60) * 60,
        expiresAt = now + (expireMin or 720) * 60,
        reason = reason or "Oppfølging",
    }
end

function NS.RemoveFollowUp(choreId)
    local db = EnsureDB()
    local kept = {}
    for _, item in ipairs(db.pendingFollowUps) do
        if item.choreId ~= choreId then
            kept[#kept + 1] = item
        end
    end
    db.pendingFollowUps = kept
end

function NS.GetNextUpcomingFollowUp()
    NS.PruneFollowUps()
    local db = EnsureDB()
    local now = time()
    local soonest = nil
    for _, item in ipairs(db.pendingFollowUps) do
        if not soonest or item.readyAt < soonest.readyAt then
            soonest = item
        end
    end
    if not soonest then return nil end
    local chore = NS.ChoresById[soonest.choreId]
    local waitMin = math.max(0, math.ceil((soonest.readyAt - now) / 60))
    return soonest, chore, waitMin
end

function NS.FormatTimeAgo(unixTs)
    if not unixTs then return "" end
    local diff = math.max(60, time() - unixTs)
    local mins = math.floor(diff / 60)
    if mins < 60 then
        return string.format("%d min siden", mins)
    end
    local hours = math.floor(mins / 60)
    local rem = mins % 60
    if hours < 24 then
        if rem >= 10 then
            return string.format("%d t %d min siden", hours, rem)
        end
        return string.format("%d t siden", hours)
    end
    local days = math.floor(hours / 24)
    return string.format("%d dager siden", days)
end

-- ===========================================================================
-- Smart oppgavevelger
-- ===========================================================================
NS.sessionExcluded = {}

function NS.ResetSessionExclusions()
    NS.sessionExcluded = {}
end

local function IsCategoryRecent(cat)
    local db = NS.db
    if not db or not db.recentCategories then return 0 end
    local n = #db.recentCategories
    local penalty = 0
    if n >= 1 and db.recentCategories[n] == cat then penalty = penalty + 35 end
    if n >= 2 and db.recentCategories[n - 1] == cat then penalty = penalty + 15 end
    return penalty
end

-- Velger beste oppgave for gjenværende flytid (sekunder).
-- Returnerer: chore, followUpInfo (eller nil)
function NS.PickNextChore(remainingSec)
    local db = EnsureDB()
    NS.PruneFollowUps()
    local now = time()
    local budget = remainingSec or 180

    -- 1. Sjekk om en oppfølging er klar!
    local bestFollowUp, bestFollowUpScore = nil, -1
    for _, item in ipairs(db.pendingFollowUps) do
        if item.readyAt <= now and not NS.sessionExcluded[item.choreId] then
            local chore = NS.ChoresById[item.choreId]
            if chore then
                -- Oppfølginger prioriteres høyt, selv om flyturen er litt kortere enn ideelt
                local fitBonus = (budget >= chore.minSec * 0.65) and 200 or 40
                local overdueMin = math.floor((now - item.readyAt) / 60)
                local score = 1000 + fitBonus + math.min(overdueMin, 240)
                if score > bestFollowUpScore then
                    bestFollowUpScore = score
                    bestFollowUp = item
                end
            end
        end
    end
    if bestFollowUp then
        return NS.ChoresById[bestFollowUp.choreId], bestFollowUp
    end

    -- 2. Evaluer vanlige oppgaver etter flytid, hvor lenge siden sist, og variasjon
    local function CollectCandidates(ignoreCooldown, ignoreSession)
        local list = {}
        for _, chore in ipairs(NS.Chores) do
            if not chore.followUpOnly then
                local excluded = (not ignoreSession) and NS.sessionExcluded[chore.id]
                local lastTs = db.lastDone[chore.id]
                local hoursSince = lastTs and ((now - lastTs) / 3600) or 9999
                local onCooldown = (not ignoreCooldown) and (hoursSince < (chore.cooldownHours or 16))

                if not excluded and not onCooldown then
                    -- Tidsmatch: oppgaver som passer i flytiden får god poengsum
                    local timeScore = 0
                    if budget >= chore.minSec and budget <= chore.maxSec then
                        timeScore = 100
                    elseif budget > chore.maxSec then
                        -- Kortere oppgaver funker fint på lange flyturer, men foretrekk litt mer matnyttige
                        timeScore = 62
                    elseif budget >= chore.minSec * 0.72 then
                        timeScore = 45
                    else
                        -- Oppgaven tar for lang tid for denne korte flyturen
                        timeScore = -120
                    end

                    -- Hvor lenge siden sist (aldri gjort får ekstra løft, men blandes med gamle)
                    local staleScore
                    if not lastTs then
                        staleScore = 78
                    else
                        staleScore = math.min(115, 25 + hoursSince * 1.1)
                    end

                    local catPenalty = IsCategoryRecent(chore.category)
                    local jitter = math.random(0, 26)
                    local total = timeScore + staleScore - catPenalty + jitter

                    list[#list + 1] = { chore = chore, score = total }
                end
            end
        end
        return list
    end

    local candidates = CollectCandidates(false, false)
    if #candidates == 0 then
        candidates = CollectCandidates(true, false)
    end
    if #candidates == 0 then
        NS.ResetSessionExclusions()
        candidates = CollectCandidates(true, true)
    end

    table.sort(candidates, function(a, b) return a.score > b.score end)
    if candidates[1] then
        return candidates[1].chore, nil
    end
    return NS.Chores[1], nil
end

-- ===========================================================================
-- Fullføring og hopping over oppgaver
-- ===========================================================================
function NS.CompleteChore(chore)
    if not chore then return nil end
    local db = EnsureDB()
    local now = time()

    db.lastDone[chore.id] = now
    db.doneCount[chore.id] = (db.doneCount[chore.id] or 0) + 1
    db.totalCompleted = (db.totalCompleted or 0) + 1
    db.todayCompleted = (db.todayCompleted or 0) + 1
    NS.sessionExcluded[chore.id] = true

    -- Logg kategori for variasjon
    db.recentCategories[#db.recentCategories + 1] = chore.category
    while #db.recentCategories > 6 do
        table.remove(db.recentCategories, 1)
    end

    -- Rydd eventuell oppfølging som nettopp ble løst
    NS.RemoveFollowUp(chore.id)

    -- Kød opp neste steg i kjeden hvis oppgaven har oppfølging
    local queuedFollowUp = nil
    if chore.followUp then
        local fu = chore.followUp
        NS.QueueFollowUp(fu.choreId, fu.delayMin, fu.expireMin, fu.reason)
        queuedFollowUp = fu
    end

    -- Øk Husarbeid-ferdighet (klassisk WoW-stil 1–300!)
    local skillIncreased = false
    if db.skill < MAX_SKILL then
        db.skill = db.skill + 1
        skillIncreased = true
    end

    -- Klassisk WoW-lyd og chatmelding
    if db.settings.sound and PlaySound and SOUNDKIT and SOUNDKIT.IG_QUEST_LIST_COMPLETE then
        PlaySound(SOUNDKIT.IG_QUEST_LIST_COMPLETE)
    end

    if skillIncreased then
        print(string.format("|cff6699ffFerdigheten din i Husarbeid har økt til %d.|r", db.skill))
    end
    if queuedFollowUp and NS.ChoresById[queuedFollowUp.choreId] then
        local nextTitle = NS.ChoresById[queuedFollowUp.choreId].title
        print(string.format("|cffffd100Flying Housework:|r Lagt inn oppfølging «%s» om ca. %d min.",
            nextTitle, queuedFollowUp.delayMin))
    end

    return {
        skill = db.skill,
        skillIncreased = skillIncreased,
        queuedFollowUp = queuedFollowUp,
    }
end

function NS.SkipChore(chore)
    if chore then
        NS.sessionExcluded[chore.id] = true
    end
end

-- ===========================================================================
-- Flysporing (Taxi Map + UnitOnTaxi + Simulert testflytur)
-- ===========================================================================
NS.taxiCache = {
    currentSlot = nil,
    currentName = nil,
    nodes = {},
}
NS.pendingFlight = nil
NS.activeFlight = nil
NS.wasOnTaxi = false

local function ScanTaxiMap()
    if not NumTaxiNodes then return end
    local count = NumTaxiNodes() or 0
    NS.taxiCache.currentSlot = nil
    NS.taxiCache.currentName = nil
    NS.taxiCache.nodes = {}

    for i = 1, count do
        local t = TaxiNodeGetType and TaxiNodeGetType(i)
        local name = TaxiNodeName and TaxiNodeName(i)
        local x, y = 0, 0
        if TaxiNodePosition then
            x, y = TaxiNodePosition(i)
        end
        NS.taxiCache.nodes[i] = { name = name, x = x or 0, y = y or 0, nodeType = t }
        if t == "CURRENT" then
            NS.taxiCache.currentSlot = i
            NS.taxiCache.currentName = name
        end
    end
end

function NS.ComputeRouteDistance(slot)
    if not slot then return nil end
    local totalDist = 0
    local numRoutes = GetNumRoutes and GetNumRoutes(slot) or 0
    if numRoutes > 0 and TaxiGetSrcX and TaxiGetSrcY and TaxiGetDestX and TaxiGetDestY then
        for r = 1, numRoutes do
            local sx = TaxiGetSrcX(slot, r)
            local sy = TaxiGetSrcY(slot, r)
            local dx = TaxiGetDestX(slot, r)
            local dy = TaxiGetDestY(slot, r)
            if sx and sy and dx and dy then
                local ddx, ddy = dx - sx, dy - sy
                totalDist = totalDist + math.sqrt(ddx * ddx + ddy * ddy)
            end
        end
        if totalDist > 0.001 then
            return totalDist
        end
    end

    -- Reserve: rett linje fra nåværende node til målnode
    local cur = NS.taxiCache.currentSlot and NS.taxiCache.nodes[NS.taxiCache.currentSlot]
    local dst = NS.taxiCache.nodes[slot]
    if cur and dst then
        local ddx, ddy = (dst.x or 0) - (cur.x or 0), (dst.y or 0) - (cur.y or 0)
        local d = math.sqrt(ddx * ddx + ddy * ddy)
        if d > 0.001 then return d end
    end
    return nil
end

local function OnTakeTaxiNode(slot)
    if not slot then return end
    if not NS.taxiCache.currentName then
        ScanTaxiMap()
    end
    local src = NS.taxiCache.currentName or (GetZoneText and GetZoneText()) or "Avgang"
    local dst = (TaxiNodeName and TaxiNodeName(slot)) or "Destinasjon"
    local dist = NS.ComputeRouteDistance(slot)
    local faction = UnitFactionGroup and UnitFactionGroup("player") or "Alliance"
    local estSec, source = NS.LookupFlightDuration(faction, src, dst, dist)

    NS.pendingFlight = {
        src = src,
        dst = dst,
        faction = faction,
        routeDist = dist,
        estSec = estSec,
        source = source,
        createdAt = GetTime(),
        cleanStart = true,
    }
end

local function RecordLearnedFlight(flight, actualSec)
    local db = EnsureDB()
    if not flight or not flight.cleanStart or flight.isTest then return end
    if not flight.src or not flight.dst then return end
    if actualSec < 15 or actualSec > 1800 then return end

    local faction = flight.faction or (UnitFactionGroup and UnitFactionGroup("player")) or "Alliance"
    local key = NS.MakeRouteKey(flight.src, flight.dst)
    db.flightTimes[faction] = db.flightTimes[faction] or {}
    db.flightTimes[faction][key] = actualSec

    -- Kalibrer sekunder per kart-enhet for fremtidige ukjente WoW: Forever-ruter
    if flight.routeDist and flight.routeDist > 0.03 then
        local ratio = actualSec / flight.routeDist
        if ratio >= 150 and ratio <= 900 then
            local n = math.min(db.secPerUnitSamples or 0, 12)
            db.secPerUnit = ((db.secPerUnit or 380) * n + ratio) / (n + 1)
            db.secPerUnitSamples = (db.secPerUnitSamples or 0) + 1
        end
    end
end

function NS.StartTestFlight(durationSec)
    local sec = tonumber(durationSec) or 180
    sec = math.max(20, math.min(900, sec))
    NS.ResetSessionExclusions()
    NS.activeFlight = {
        src = "Auberdine",
        dst = "Astranaar (Test)",
        faction = UnitFactionGroup and UnitFactionGroup("player") or "Alliance",
        estSec = sec,
        source = "known",
        startTime = GetTime(),
        isTest = true,
        cleanStart = false,
        warningPlayed = false,
        landed = false,
    }
    if NS.UI and NS.UI.OnFlightStart then
        NS.UI.OnFlightStart(NS.activeFlight)
    end
end

local function PlayLandingAlert(isFinalLanding)
    local db = NS.db
    if not db or not db.settings.sound then return end
    if not PlaySound or not SOUNDKIT then return end
    if isFinalLanding then
        local snd = SOUNDKIT.READY_CHECK or SOUNDKIT.IG_QUEST_LIST_OPEN
        if snd then PlaySound(snd) end
    else
        local snd = SOUNDKIT.IG_QUEST_LIST_OPEN or SOUNDKIT.MAP_PING
        if snd then PlaySound(snd) end
    end
end

local function CheckTaxiState()
    local onTaxi = UnitOnTaxi and UnitOnTaxi("player") and true or false

    -- 1. Håndter pågående simulert testflytur
    if NS.activeFlight and NS.activeFlight.isTest and not NS.activeFlight.landed then
        local elapsed = GetTime() - NS.activeFlight.startTime
        local rem = NS.activeFlight.estSec - elapsed
        if rem <= LANDING_WARNING_SEC and NS.activeFlight.estSec >= 40 and not NS.activeFlight.warningPlayed then
            NS.activeFlight.warningPlayed = true
            PlayLandingAlert(false)
        end
        if rem <= 0 then
            NS.activeFlight.landed = true
            PlayLandingAlert(true)
            if NS.UI and NS.UI.OnFlightEnd then
                NS.UI.OnFlightEnd(NS.activeFlight, NS.activeFlight.estSec)
            end
        elseif NS.UI and NS.UI.OnFlightTick then
            NS.UI.OnFlightTick(NS.activeFlight, elapsed, rem)
        end
        return
    end

    -- 2. Ekte flight path: avgang oppdaget
    if onTaxi and not NS.wasOnTaxi then
        NS.wasOnTaxi = true
        NS.ResetSessionExclusions()

        local flight
        if NS.pendingFlight and (GetTime() - NS.pendingFlight.createdAt) < 20 then
            flight = NS.pendingFlight
            NS.pendingFlight = nil
        else
            flight = {
                src = (GetZoneText and GetZoneText()) or "Avgang",
                dst = "Destinasjon",
                faction = UnitFactionGroup and UnitFactionGroup("player") or "Alliance",
                estSec = 180,
                source = "unknown",
                cleanStart = false,
            }
        end
        flight.startTime = GetTime()
        flight.warningPlayed = false
        flight.landed = false
        NS.activeFlight = flight

        if NS.db and NS.db.settings.autoShow and NS.UI and NS.UI.OnFlightStart then
            NS.UI.OnFlightStart(flight)
        end
        return
    end

    -- 3. Ekte flight path: underveis
    if onTaxi and NS.wasOnTaxi and NS.activeFlight then
        local elapsed = GetTime() - NS.activeFlight.startTime
        local rem = NS.activeFlight.estSec - elapsed
        if NS.activeFlight.source ~= "unknown"
            and rem <= LANDING_WARNING_SEC
            and NS.activeFlight.estSec >= 45
            and not NS.activeFlight.warningPlayed
        then
            NS.activeFlight.warningPlayed = true
            PlayLandingAlert(false)
        end
        if NS.UI and NS.UI.OnFlightTick then
            NS.UI.OnFlightTick(NS.activeFlight, elapsed, rem)
        end
        return
    end

    -- 4. Ekte flight path: landing!
    if not onTaxi and NS.wasOnTaxi then
        NS.wasOnTaxi = false
        local flight = NS.activeFlight
        if flight and not flight.landed then
            flight.landed = true
            local actualSec = math.floor(GetTime() - flight.startTime + 0.5)
            RecordLearnedFlight(flight, actualSec)
            PlayLandingAlert(true)
            if NS.UI and NS.UI.OnFlightEnd then
                NS.UI.OnFlightEnd(flight, actualSec)
            end
        end
    end
end

-- ===========================================================================
-- Init og WoW-hendelser
-- ===========================================================================
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("TAXIMAP_OPENED")
eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")

eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        EnsureDB()
        NS.PruneFollowUps()
    elseif event == "PLAYER_LOGIN" then
        EnsureDB()
        if TakeTaxiNode and hooksecurefunc then
            hooksecurefunc("TakeTaxiNode", OnTakeTaxiNode)
        end
        if NS.UI and NS.UI.Init then
            NS.UI.Init()
        end
        if C_Timer and C_Timer.NewTicker then
            C_Timer.NewTicker(TAXI_POLL_SEC, CheckTaxiState)
        end
    elseif event == "TAXIMAP_OPENED" then
        ScanTaxiMap()
    elseif event == "PLAYER_REGEN_DISABLED" then
        -- Skjul vinduet ryddig hvis du havner i kamp etter landing
        if NS.UI and NS.UI.HideForCombat then
            NS.UI.HideForCombat()
        end
    end
end)
