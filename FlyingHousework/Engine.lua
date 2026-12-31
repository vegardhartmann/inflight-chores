-- Flying Housework: Flight tracking, priority-tiered chore engine, follow-up chains,
-- time-spent tracking (minutes) and Housework skill (1–300 completions).

local ADDON_NAME, NS = ...

local MAX_SKILL = 300
local TAXI_POLL_SEC = 0.5
local LANDING_WARNING_SEC = 15

-- ===========================================================================
-- SavedVariables setup & migration
-- ===========================================================================
local function EnsureDB()
    FlyingHouseworkDB = FlyingHouseworkDB or {}
    local db = FlyingHouseworkDB
    local prevVersion = db.version or 0

    db.flightTimes = db.flightTimes or { Alliance = {}, Horde = {} }
    db.flightTimes.Alliance = db.flightTimes.Alliance or {}
    db.flightTimes.Horde = db.flightTimes.Horde or {}
    db.secPerUnit = db.secPerUnit or 380
    db.secPerUnitSamples = db.secPerUnitSamples or 0
    db.lastDone = db.lastDone or {}
    db.doneCount = db.doneCount or {}
    db.pendingFollowUps = db.pendingFollowUps or {}
    db.recentCategories = db.recentCategories or {}
    db.skill = db.skill or 1
    db.totalCompleted = db.totalCompleted or 0
    db.todayDate = db.todayDate or date("%Y-%m-%d")
    db.todayCompleted = db.todayCompleted or 0
    db.totalMinutes = db.totalMinutes or ((db.totalCompleted or 0) * 2)
    db.todayMinutes = db.todayMinutes or ((db.todayCompleted or 0) * 2)
    db.settings = db.settings or {}
    if db.settings.sound == nil then db.settings.sound = true end
    if db.settings.autoShow == nil then db.settings.autoShow = true end
    if db.settings.showTooltip == nil then db.settings.showTooltip = true end
    if db.settings.lang == nil then db.settings.lang = "en" end

    -- Migration to v2: switch default to English and re-center window once
    if prevVersion < 2 then
        db.settings.lang = "en"
        db.pos = nil
        db.version = 2
    end

    -- Reset daily counters at midnight
    local today = date("%Y-%m-%d")
    if db.todayDate ~= today then
        db.todayDate = today
        db.todayCompleted = 0
        db.todayMinutes = 0
    end

    NS.db = db
    return db
end

function NS.SetLanguage(lang)
    local db = EnsureDB()
    if lang ~= "en" and lang ~= "no" then return false end
    db.settings.lang = lang
    if NS.UI and NS.UI.RefreshLanguage then
        NS.UI.RefreshLanguage()
    end
    print(NS.T("CHAT_LANG_SET"))
    return true
end

-- ===========================================================================
-- Follow-up queue (e.g. started laundry -> hang up in ~65 min)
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

function NS.QueueFollowUp(choreId, delayMin, expireMin, reasonEn, reasonNo)
    local db = EnsureDB()
    if not NS.ChoresById[choreId] then return end
    local now = time()
    for _, item in ipairs(db.pendingFollowUps) do
        if item.choreId == choreId then
            item.triggeredAt = now
            item.readyAt = now + (delayMin or 60) * 60
            item.expiresAt = now + (expireMin or 720) * 60
            item.reasonEn = reasonEn or item.reasonEn
            item.reasonNo = reasonNo or item.reasonNo
            return
        end
    end
    db.pendingFollowUps[#db.pendingFollowUps + 1] = {
        choreId = choreId,
        triggeredAt = now,
        readyAt = now + (delayMin or 60) * 60,
        expiresAt = now + (expireMin or 720) * 60,
        reasonEn = reasonEn or "Follow-up",
        reasonNo = reasonNo or "Oppfølging",
    }
end

function NS.GetFollowUpReason(item)
    if not item then return NS.T("FOLLOWUP_DEFAULT") end
    if NS.GetLang() == "no" then
        return item.reasonNo or item.reason or item.reasonEn or NS.T("FOLLOWUP_DEFAULT")
    end
    return item.reasonEn or item.reason or item.reasonNo or NS.T("FOLLOWUP_DEFAULT")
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
        return NS.T("AGO_MIN", mins)
    end
    local hours = math.floor(mins / 60)
    local rem = mins % 60
    if hours < 24 then
        if rem >= 10 then
            return NS.T("AGO_HR_MIN", hours, rem)
        end
        return NS.T("AGO_HR", hours)
    end
    local days = math.floor(hours / 24)
    return NS.T("AGO_DAYS", days)
end

-- ===========================================================================
-- Smart chore selector (Follow-ups -> Tier 1 daily -> Tier 2 regular -> Tier 3 maintenance)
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
    if n >= 1 and db.recentCategories[n] == cat then penalty = penalty + 30 end
    if n >= 2 and db.recentCategories[n - 1] == cat then penalty = penalty + 15 end
    return penalty
end

local TIER_BONUS = {
    [1] = 120,  -- Daily must-dos (dishwasher, laundry, counters, table, trash, hallway)
    [2] = 50,   -- Regular every-few-days tasks
    [3] = 0,    -- Longer-term maintenance (kettle, filters, handles, drawers)
}

function NS.PickNextChore(remainingSec)
    local db = EnsureDB()
    NS.PruneFollowUps()
    local now = time()
    local budget = remainingSec or 180

    -- 1. Due follow-ups always take top priority
    local bestFollowUp, bestFollowUpScore = nil, -1
    for _, item in ipairs(db.pendingFollowUps) do
        if item.readyAt <= now and not NS.sessionExcluded[item.choreId] then
            local chore = NS.ChoresById[item.choreId]
            if chore then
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

    -- 2. Score eligible chores by priority tier, flight time fit, staleness, and variety
    local function CollectCandidates(ignoreCooldown, ignoreSession)
        local list = {}
        for _, chore in ipairs(NS.Chores) do
            if not chore.followUpOnly then
                local excluded = (not ignoreSession) and NS.sessionExcluded[chore.id]
                local lastTs = db.lastDone[chore.id]
                local hoursSince = lastTs and ((now - lastTs) / 3600) or 9999
                local onCooldown = (not ignoreCooldown) and (hoursSince < (chore.cooldownHours or 16))

                if not excluded and not onCooldown then
                    local tierScore = TIER_BONUS[chore.tier or 2] or 50

                    local timeScore = 0
                    if budget >= chore.minSec and budget <= chore.maxSec then
                        timeScore = 100
                    elseif budget > chore.maxSec then
                        timeScore = 64
                    elseif budget >= chore.minSec * 0.72 then
                        timeScore = 45
                    else
                        timeScore = -150
                    end

                    -- Staleness score capped so Tier 1 daily essentials still come before Tier 3 maintenance
                    local staleScore
                    if not lastTs then
                        staleScore = 55
                    else
                        staleScore = math.min(80, 20 + hoursSince * 0.8)
                    end

                    local catPenalty = IsCategoryRecent(chore.category)
                    local jitter = math.random(0, 18)
                    local total = tierScore + timeScore + staleScore - catPenalty + jitter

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
-- Completion & skipping
-- ===========================================================================
function NS.CompleteChore(chore)
    if not chore then return nil end
    local db = EnsureDB()
    local now = time()
    local mins = chore.estMin or 2

    db.lastDone[chore.id] = now
    db.doneCount[chore.id] = (db.doneCount[chore.id] or 0) + 1
    db.totalCompleted = (db.totalCompleted or 0) + 1
    db.todayCompleted = (db.todayCompleted or 0) + 1
    db.totalMinutes = (db.totalMinutes or 0) + mins
    db.todayMinutes = (db.todayMinutes or 0) + mins
    NS.sessionExcluded[chore.id] = true

    db.recentCategories[#db.recentCategories + 1] = chore.category
    while #db.recentCategories > 6 do
        table.remove(db.recentCategories, 1)
    end

    NS.RemoveFollowUp(chore.id)

    local queuedFollowUp = nil
    if chore.followUp then
        local fu = chore.followUp
        NS.QueueFollowUp(fu.choreId, fu.delayMin, fu.expireMin, fu.reasonEn, fu.reasonNo)
        queuedFollowUp = fu
    end

    -- 1–300 Housework skill counts number of completed chores
    local skillIncreased = false
    if db.skill < MAX_SKILL then
        db.skill = db.skill + 1
        skillIncreased = true
    end

    if db.settings.sound and PlaySound and SOUNDKIT and SOUNDKIT.IG_QUEST_LIST_COMPLETE then
        PlaySound(SOUNDKIT.IG_QUEST_LIST_COMPLETE)
    end

    if skillIncreased then
        print(NS.T("CHAT_SKILL_UP", db.skill))
    end
    if queuedFollowUp and NS.ChoresById[queuedFollowUp.choreId] then
        local nextText = NS.GetChoreText(NS.ChoresById[queuedFollowUp.choreId])
        if nextText then
            print(NS.T("CHAT_FOLLOWUP_ADD", nextText.title, queuedFollowUp.delayMin))
        end
    end

    return {
        skill = db.skill,
        skillIncreased = skillIncreased,
        queuedFollowUp = queuedFollowUp,
        minutesAdded = mins,
    }
end

function NS.SkipChore(chore)
    if chore then
        NS.sessionExcluded[chore.id] = true
    end
end

-- ===========================================================================
-- Flight path tracking (Taxi Map + UnitOnTaxi + Test flight)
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
    local src = NS.taxiCache.currentName or (GetZoneText and GetZoneText()) or NS.T("ORIGIN_FALLBACK")
    local dst = (TaxiNodeName and TaxiNodeName(slot)) or NS.T("DEST_FALLBACK")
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

    if onTaxi and not NS.wasOnTaxi then
        NS.wasOnTaxi = true
        NS.ResetSessionExclusions()

        local flight
        if NS.pendingFlight and (GetTime() - NS.pendingFlight.createdAt) < 20 then
            flight = NS.pendingFlight
            NS.pendingFlight = nil
        else
            flight = {
                src = (GetZoneText and GetZoneText()) or NS.T("ORIGIN_FALLBACK"),
                dst = NS.T("DEST_FALLBACK"),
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
-- Init & WoW events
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
        if NS.UI and NS.UI.HideForCombat then
            NS.UI.HideForCombat()
        end
    end
end)
