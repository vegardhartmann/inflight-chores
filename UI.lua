-- InFlight Chores: World of Warcraft: Forever & Classic Era UI, Taxi tooltip hook,
-- language switcher (/language and /ifc language), and slash commands.

local ADDON_NAME, NS = ...

NS.UI = {}

local MEDIA_PATH = "Interface\\AddOns\\" .. ADDON_NAME .. "\\Media\\"
local FRAME_WIDTH = 382
local MAX_SKILL = 300

local mainFrame
local currentChore
local currentFollowUp

local INK_DARK   = { 0.16, 0.09, 0.03 }
local INK_BODY   = { 0.22, 0.13, 0.06 }
local INK_MUTED  = { 0.42, 0.27, 0.14 }
local GOLD_TEXT  = { 1.00, 0.82, 0.00 }
local CREAM_TEXT = { 0.96, 0.91, 0.78 }

local function ApplyFramePosition(f)
    f:ClearAllPoints()
    local pos = NS.db and NS.db.pos
    if pos and pos.point and pos.x and pos.y then
        f:SetPoint(pos.point, UIParent, pos.relPoint or pos.point, pos.x, pos.y)
    else
        -- Default: dead center of screen (slightly above vertical middle)
        f:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
    end
end

local function SaveFramePosition(f)
    if not NS.db then return end
    local point, _, relPoint, x, y = f:GetPoint(1)
    if point then
        NS.db.pos = { point = point, relPoint = relPoint, x = x, y = y }
    end
end

-- ===========================================================================
-- Build main WoW: Forever frame
-- ===========================================================================
local function BuildMainFrame()
    if mainFrame then return mainFrame end

    local template = BackdropTemplateMixin and "BackdropTemplate" or nil
    local f = CreateFrame("Frame", "InFlightChoresFrame", UIParent, template)
    f:SetWidth(FRAME_WIDTH)
    f:SetHeight(340)
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SaveFramePosition(self)
    end)

    if f.SetBackdrop then
        f:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
            tile = true,
            tileSize = 32,
            edgeSize = 28,
            insets = { left = 8, right = 8, top = 8, bottom = 8 },
        })
        f:SetBackdropColor(0.11, 0.08, 0.05, 0.96)
        f:SetBackdropBorderColor(0.95, 0.88, 0.72, 1)
    end

    -- Hand-painted Classic Quest parchment background
    local parchment = f:CreateTexture(nil, "BACKGROUND", nil, 1)
    parchment:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -54)
    parchment:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -10, 10)
    parchment:SetTexture(MEDIA_PATH .. "parchment_bg.tga")
    parchment:SetTexCoord(0.02, 0.98, 0.02, 0.98)
    f.parchment = parchment

    -- Hand-painted dark leather & bronze header plate
    local headerBg = f:CreateTexture(nil, "ARTWORK", nil, 1)
    headerBg:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -10)
    headerBg:SetPoint("TOPRIGHT", f, "TOPRIGHT", -10, -10)
    headerBg:SetHeight(46)
    headerBg:SetTexture(MEDIA_PATH .. "header_banner.tga")
    headerBg:SetTexCoord(0.02, 0.98, 0.06, 0.94)
    f.headerBg = headerBg

    local headerLine = f:CreateTexture(nil, "ARTWORK", nil, 2)
    headerLine:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -55)
    headerLine:SetPoint("TOPRIGHT", f, "TOPRIGHT", -10, -55)
    headerLine:SetHeight(2)
    headerLine:SetColorTexture(0.62, 0.45, 0.16, 0.85)

    -- Custom gryphon + broom medallion crest
    local crest = f:CreateTexture(nil, "OVERLAY", nil, 3)
    crest:SetSize(62, 62)
    crest:SetPoint("TOPLEFT", f, "TOPLEFT", -6, 6)
    crest:SetTexture(MEDIA_PATH .. "crest.tga")
    f.crest = crest

    local titleText = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    titleText:SetPoint("TOPLEFT", f, "TOPLEFT", 62, -16)
    titleText:SetPoint("RIGHT", f, "RIGHT", -92, 0)
    titleText:SetJustifyH("LEFT")
    titleText:SetTextColor(GOLD_TEXT[1], GOLD_TEXT[2], GOLD_TEXT[3])
    titleText:SetText(NS.T("ADDON_TITLE"))
    f.titleText = titleText

    local routeText = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    routeText:SetPoint("TOPLEFT", titleText, "BOTTOMLEFT", 0, -2)
    routeText:SetPoint("RIGHT", f, "RIGHT", -92, 0)
    routeText:SetJustifyH("LEFT")
    routeText:SetTextColor(CREAM_TEXT[1], CREAM_TEXT[2], CREAM_TEXT[3])
    routeText:SetText(NS.T("ROUTE_READY"))
    f.routeText = routeText

    -- Close button
    local closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", f, "TOPRIGHT", -4, -4)
    closeBtn:SetScript("OnClick", function() f:Hide() end)
    f.closeBtn = closeBtn

    -- Landing bell sound toggle
    local soundBtn = CreateFrame("Button", nil, f)
    soundBtn:SetSize(20, 20)
    soundBtn:SetPoint("RIGHT", closeBtn, "LEFT", -3, 0)
    local soundTex = soundBtn:CreateTexture(nil, "ARTWORK")
    soundTex:SetAllPoints()
    soundTex:SetTexture("Interface\\Icons\\INV_Misc_Bell_01")
    soundTex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    soundBtn.tex = soundTex
    soundBtn:SetScript("OnClick", function()
        if not NS.db then return end
        NS.db.settings.sound = not NS.db.settings.sound
        NS.UI.UpdateHeaderControls()
        print(NS.db.settings.sound and NS.T("CHAT_SOUND_ON") or NS.T("CHAT_SOUND_OFF"))
    end)
    soundBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(NS.T("SOUND_TT_TITLE"), 1, 0.82, 0)
        local on = NS.db and NS.db.settings.sound
        GameTooltip:AddLine(on and NS.T("SOUND_TT_ON") or NS.T("SOUND_TT_OFF"), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    soundBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f.soundBtn = soundBtn

    -- Compact language toggle button (En / No)
    local langBtn = CreateFrame("Button", nil, f, template)
    langBtn:SetSize(28, 20)
    langBtn:SetPoint("RIGHT", soundBtn, "LEFT", -5, 0)
    if langBtn.SetBackdrop then
        langBtn:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 8,
            insets = { left = 2, right = 2, top = 2, bottom = 2 },
        })
        langBtn:SetBackdropColor(0.14, 0.10, 0.06, 0.9)
        langBtn:SetBackdropBorderColor(0.72, 0.56, 0.24, 0.9)
    end
    local langLabel = langBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    langLabel:SetPoint("CENTER", langBtn, "CENTER", 0, 0)
    langLabel:SetTextColor(1, 0.88, 0.52)
    langBtn.label = langLabel
    langBtn:SetScript("OnClick", function()
        local nextLang = (NS.GetLang() == "en") and "no" or "en"
        NS.SetLanguage(nextLang)
    end)
    langBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(NS.T("LANG_TT_TITLE"), 1, 0.82, 0)
        GameTooltip:AddLine(NS.T("LANG_TT_BODY"), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    langBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f.langBtn = langBtn

    -- =======================================================================
    -- Flight countdown bar
    -- =======================================================================
    local timerHolder = CreateFrame("Frame", nil, f, template)
    timerHolder:SetPoint("TOPLEFT", f, "TOPLEFT", 20, -66)
    timerHolder:SetPoint("TOPRIGHT", f, "TOPRIGHT", -20, -66)
    timerHolder:SetHeight(24)
    if timerHolder.SetBackdrop then
        timerHolder:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 12,
            insets = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        timerHolder:SetBackdropColor(0.10, 0.07, 0.04, 0.92)
        timerHolder:SetBackdropBorderColor(0.68, 0.52, 0.24, 0.95)
    end

    local timerBar = CreateFrame("StatusBar", nil, timerHolder)
    timerBar:SetPoint("TOPLEFT", timerHolder, "TOPLEFT", 3, -3)
    timerBar:SetPoint("BOTTOMRIGHT", timerHolder, "BOTTOMRIGHT", -3, 3)
    timerBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    timerBar:SetMinMaxValues(0, 1)
    timerBar:SetValue(1)
    timerBar:SetStatusBarColor(0.16, 0.48, 0.78, 0.95)
    f.timerBar = timerBar

    local timerText = timerBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    timerText:SetPoint("CENTER", timerBar, "CENTER", 0, 0)
    timerText:SetShadowOffset(1, -1)
    timerText:SetText(NS.T("NO_ACTIVE_FLIGHT"))
    f.timerText = timerText

    -- =======================================================================
    -- Follow-up badge
    -- =======================================================================
    local badgeFrame = CreateFrame("Frame", nil, f, template)
    badgeFrame:SetPoint("TOPLEFT", timerHolder, "BOTTOMLEFT", 0, -8)
    badgeFrame:SetPoint("TOPRIGHT", timerHolder, "BOTTOMRIGHT", 0, -8)
    badgeFrame:SetHeight(22)
    if badgeFrame.SetBackdrop then
        badgeFrame:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 10,
            insets = { left = 2, right = 2, top = 2, bottom = 2 },
        })
        badgeFrame:SetBackdropColor(0.46, 0.29, 0.06, 0.90)
        badgeFrame:SetBackdropBorderColor(0.92, 0.72, 0.22, 0.95)
    end
    local badgeText = badgeFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    badgeText:SetPoint("LEFT", badgeFrame, "LEFT", 8, 0)
    badgeText:SetPoint("RIGHT", badgeFrame, "RIGHT", -8, 0)
    badgeText:SetJustifyH("LEFT")
    badgeText:SetTextColor(1, 0.92, 0.65)
    badgeFrame.text = badgeText
    badgeFrame:Hide()
    f.badgeFrame = badgeFrame

    -- =======================================================================
    -- Chore header & action
    -- =======================================================================
    local choreAnchor = CreateFrame("Frame", nil, f)
    choreAnchor:SetPoint("TOPLEFT", timerHolder, "BOTTOMLEFT", 0, -10)
    choreAnchor:SetPoint("TOPRIGHT", timerHolder, "BOTTOMRIGHT", 0, -10)
    choreAnchor:SetHeight(44)
    f.choreAnchor = choreAnchor

    local iconBg = CreateFrame("Frame", nil, choreAnchor, template)
    iconBg:SetSize(42, 42)
    iconBg:SetPoint("TOPLEFT", choreAnchor, "TOPLEFT", 0, 0)
    if iconBg.SetBackdrop then
        iconBg:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 12,
            insets = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        iconBg:SetBackdropColor(0.08, 0.06, 0.04, 1)
        iconBg:SetBackdropBorderColor(0.75, 0.58, 0.26, 1)
    end
    local choreIcon = iconBg:CreateTexture(nil, "ARTWORK")
    choreIcon:SetPoint("TOPLEFT", iconBg, "TOPLEFT", 3, -3)
    choreIcon:SetPoint("BOTTOMRIGHT", iconBg, "BOTTOMRIGHT", -3, 3)
    choreIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    choreIcon:SetTexture("Interface\\Icons\\INV_Misc_Broom_01")
    f.choreIcon = choreIcon

    local choreTitle = choreAnchor:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    choreTitle:SetPoint("TOPLEFT", iconBg, "TOPRIGHT", 10, -2)
    choreTitle:SetWidth(FRAME_WIDTH - 94)
    choreTitle:SetJustifyH("LEFT")
    choreTitle:SetWordWrap(true)
    choreTitle:SetShadowOffset(0, 0)
    choreTitle:SetTextColor(INK_DARK[1], INK_DARK[2], INK_DARK[3])
    f.choreTitle = choreTitle

    local choreMeta = choreAnchor:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    choreMeta:SetPoint("TOPLEFT", choreTitle, "BOTTOMLEFT", 0, -2)
    choreMeta:SetWidth(FRAME_WIDTH - 94)
    choreMeta:SetJustifyH("LEFT")
    choreMeta:SetShadowOffset(0, 0)
    choreMeta:SetTextColor(INK_MUTED[1], INK_MUTED[2], INK_MUTED[3])
    f.choreMeta = choreMeta

    local choreAction = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    choreAction:SetPoint("TOPLEFT", choreAnchor, "BOTTOMLEFT", 2, -6)
    choreAction:SetWidth(FRAME_WIDTH - 44)
    choreAction:SetJustifyH("LEFT")
    choreAction:SetWordWrap(true)
    choreAction:SetShadowOffset(0, 0)
    choreAction:SetTextColor(INK_BODY[1], INK_BODY[2], INK_BODY[3])
    f.choreAction = choreAction

    -- =======================================================================
    -- Pro tip box
    -- =======================================================================
    local tipBox = CreateFrame("Frame", nil, f, template)
    tipBox:SetPoint("TOPLEFT", choreAction, "BOTTOMLEFT", -2, -10)
    tipBox:SetWidth(FRAME_WIDTH - 40)
    if tipBox.SetBackdrop then
        tipBox:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 12,
            insets = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        tipBox:SetBackdropColor(0.32, 0.21, 0.09, 0.16)
        tipBox:SetBackdropBorderColor(0.56, 0.40, 0.18, 0.72)
    end
    f.tipBox = tipBox

    local tipIcon = tipBox:CreateTexture(nil, "ARTWORK")
    tipIcon:SetSize(16, 16)
    tipIcon:SetPoint("TOPLEFT", tipBox, "TOPLEFT", 10, -9)
    tipIcon:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
    tipIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local tipHeading = tipBox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    tipHeading:SetPoint("LEFT", tipIcon, "RIGHT", 6, 0)
    tipHeading:SetPoint("RIGHT", tipBox, "RIGHT", -10, 0)
    tipHeading:SetJustifyH("LEFT")
    tipHeading:SetShadowOffset(0, 0)
    tipHeading:SetTextColor(0.38, 0.20, 0.04)
    f.tipHeading = tipHeading

    local tipBody = tipBox:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    tipBody:SetPoint("TOPLEFT", tipIcon, "BOTTOMLEFT", 0, -5)
    tipBody:SetWidth(FRAME_WIDTH - 62)
    tipBody:SetJustifyH("LEFT")
    tipBody:SetWordWrap(true)
    tipBody:SetShadowOffset(0, 0)
    tipBody:SetTextColor(INK_BODY[1], INK_BODY[2], INK_BODY[3])
    f.tipBody = tipBody

    -- =======================================================================
    -- Action buttons
    -- =======================================================================
    local doneBtn = CreateFrame("Button", "InFlightChoresDoneButton", f, "UIPanelButtonTemplate")
    doneBtn:SetSize(196, 28)
    doneBtn:SetPoint("TOPLEFT", tipBox, "BOTTOMLEFT", 0, -12)
    doneBtn:SetText(NS.T("BTN_DONE"))
    doneBtn:SetScript("OnClick", function()
        NS.UI.HandleDoneClick()
    end)
    f.doneBtn = doneBtn

    local skipBtn = CreateFrame("Button", "InFlightChoresNextButton", f, "UIPanelButtonTemplate")
    skipBtn:SetSize(134, 28)
    skipBtn:SetPoint("LEFT", doneBtn, "RIGHT", 12, 0)
    skipBtn:SetText(NS.T("BTN_NEXT"))
    skipBtn:SetScript("OnClick", function()
        NS.UI.HandleSkipClick()
    end)
    f.skipBtn = skipBtn

    -- =======================================================================
    -- Footer: Housework 1–300 skill bar (times) + Total minutes spent
    -- =======================================================================
    local divider = f:CreateTexture(nil, "ARTWORK")
    divider:SetPoint("TOPLEFT", doneBtn, "BOTTOMLEFT", 0, -10)
    divider:SetWidth(FRAME_WIDTH - 40)
    divider:SetHeight(1)
    divider:SetColorTexture(0.45, 0.30, 0.14, 0.45)
    f.divider = divider

    local skillHolder = CreateFrame("Frame", nil, f, template)
    skillHolder:SetPoint("TOPLEFT", divider, "BOTTOMLEFT", 0, -8)
    skillHolder:SetSize(166, 16)
    if skillHolder.SetBackdrop then
        skillHolder:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 8,
            insets = { left = 2, right = 2, top = 2, bottom = 2 },
        })
        skillHolder:SetBackdropColor(0.08, 0.06, 0.04, 0.85)
        skillHolder:SetBackdropBorderColor(0.55, 0.42, 0.20, 0.85)
    end
    local skillBar = CreateFrame("StatusBar", nil, skillHolder)
    skillBar:SetPoint("TOPLEFT", skillHolder, "TOPLEFT", 2, -2)
    skillBar:SetPoint("BOTTOMRIGHT", skillHolder, "BOTTOMRIGHT", -2, 2)
    skillBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    skillBar:SetMinMaxValues(0, MAX_SKILL)
    skillBar:SetStatusBarColor(0.18, 0.36, 0.78, 0.95)
    f.skillBar = skillBar

    local skillText = skillBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    skillText:SetPoint("CENTER", skillBar, "CENTER", 0, 0)
    skillText:SetShadowOffset(1, -1)
    f.skillText = skillText

    local minutesText = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    minutesText:SetPoint("RIGHT", divider, "RIGHT", 0, -16)
    minutesText:SetJustifyH("RIGHT")
    minutesText:SetShadowOffset(0, 0)
    minutesText:SetTextColor(INK_MUTED[1], INK_MUTED[2], INK_MUTED[3])
    f.minutesText = minutesText

    local upcomingText = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    upcomingText:SetPoint("TOPLEFT", skillHolder, "BOTTOMLEFT", 0, -6)
    upcomingText:SetWidth(FRAME_WIDTH - 40)
    upcomingText:SetJustifyH("LEFT")
    upcomingText:SetWordWrap(true)
    upcomingText:SetShadowOffset(0, 0)
    upcomingText:SetTextColor(INK_MUTED[1], INK_MUTED[2], INK_MUTED[3])
    f.upcomingText = upcomingText

    ApplyFramePosition(f)
    if UISpecialFrames then
        table.insert(UISpecialFrames, "InFlightChoresFrame")
    end
    f:Hide()
    mainFrame = f
    return f
end

-- ===========================================================================
-- Dynamic layout & localized rendering
-- ===========================================================================
function NS.UI.UpdateHeaderControls()
    if not mainFrame then return end
    local on = NS.db and NS.db.settings.sound
    if mainFrame.soundBtn then
        if on then
            mainFrame.soundBtn.tex:SetVertexColor(1, 0.88, 0.45, 1)
        else
            mainFrame.soundBtn.tex:SetVertexColor(0.45, 0.40, 0.35, 0.55)
        end
    end
    if mainFrame.langBtn then
        mainFrame.langBtn.label:SetText(NS.GetLang() == "no" and "No" or "En")
    end
    mainFrame.doneBtn:SetText(NS.T("BTN_DONE"))
    mainFrame.skipBtn:SetText(NS.T("BTN_NEXT"))
end

local function UpdateFooter()
    if not mainFrame or not NS.db then return end
    local skill = NS.db.skill or 1
    mainFrame.skillBar:SetValue(skill)
    mainFrame.skillText:SetText(NS.T("SKILL_BAR", skill, MAX_SKILL))

    local todayStr = NS.FormatDurationMinutes(NS.db.todayMinutes or 0)
    local totalStr = NS.FormatDurationMinutes(NS.db.totalMinutes or 0)
    mainFrame.minutesText:SetText(NS.T("STATS_MINUTES", todayStr, totalStr))

    local item, chore, waitMin = NS.GetNextUpcomingFollowUp()
    if item and chore then
        local txt = NS.GetChoreText(chore)
        local title = txt and txt.title or ""
        if waitMin <= 0 then
            mainFrame.upcomingText:SetText(NS.T("UPCOMING_READY", title))
        else
            mainFrame.upcomingText:SetText(NS.T("UPCOMING_WAIT", title, waitMin))
        end
        mainFrame.upcomingText:Show()
    else
        mainFrame.upcomingText:SetText("")
        mainFrame.upcomingText:Hide()
    end
end

local function RelayoutFrame()
    if not mainFrame then return end
    local f = mainFrame

    f.choreAnchor:ClearAllPoints()
    if f.badgeFrame:IsShown() then
        f.choreAnchor:SetPoint("TOPLEFT", f.badgeFrame, "BOTTOMLEFT", 0, -8)
        f.choreAnchor:SetPoint("TOPRIGHT", f.badgeFrame, "BOTTOMRIGHT", 0, -8)
    else
        f.choreAnchor:SetPoint("TOPLEFT", f.timerBar:GetParent(), "BOTTOMLEFT", 0, -10)
        f.choreAnchor:SetPoint("TOPRIGHT", f.timerBar:GetParent(), "BOTTOMRIGHT", 0, -10)
    end

    local headerH = math.max(42, (f.choreTitle:GetStringHeight() or 18) + (f.choreMeta:GetStringHeight() or 12) + 8)
    f.choreAnchor:SetHeight(headerH)

    local tipH = (f.tipBody:GetStringHeight() or 36) + 36
    f.tipBox:SetHeight(math.max(64, tipH))

    local badgeH = f.badgeFrame:IsShown() and 30 or 0
    local actionH = f.choreAction:GetStringHeight() or 30
    local upcomingH = (f.upcomingText:IsShown() and ((f.upcomingText:GetStringHeight() or 12) + 8)) or 0

    local totalH = 102 + badgeH + headerH + 6 + actionH + 10 + f.tipBox:GetHeight() + 12 + 28 + 10 + 26 + upcomingH + 18
    f:SetHeight(math.max(290, math.ceil(totalH)))
end

function NS.UI.DisplayChore(chore, followUpInfo)
    local f = BuildMainFrame()
    currentChore = chore
    currentFollowUp = followUpInfo
    if not chore then return end

    local txt = NS.GetChoreText(chore)
    if not txt then return end

    if followUpInfo then
        local ago = NS.FormatTimeAgo(followUpInfo.triggeredAt)
        local reason = NS.GetFollowUpReason(followUpInfo)
        f.badgeFrame.text:SetText(NS.T("FOLLOWUP_BADGE", reason, ago))
        f.badgeFrame:Show()
    else
        f.badgeFrame:Hide()
    end

    f.choreIcon:SetTexture(chore.icon or "Interface\\Icons\\INV_Misc_Broom_01")
    f.choreTitle:SetText(txt.title)

    local catLabel = NS.GetCategoryLabel(chore.category)
    local lastTs = NS.db and NS.db.lastDone and NS.db.lastDone[chore.id]
    local historyStr = lastTs and NS.T("META_LAST", NS.FormatTimeAgo(lastTs)) or NS.T("META_NEW")
    f.choreMeta:SetText(string.format("%s  ·  %s  ·  %s", catLabel, txt.durationLabel or "2 min", historyStr))

    f.choreAction:SetText(txt.action)
    f.tipHeading:SetText(txt.proTipTitle or NS.T("PROTIP_DEFAULT"))
    f.tipBody:SetText(txt.proTip or "")

    NS.UI.UpdateHeaderControls()
    UpdateFooter()
    RelayoutFrame()
    if C_Timer and C_Timer.After then
        C_Timer.After(0, RelayoutFrame)
    end
end

function NS.UI.RefreshLanguage()
    if not mainFrame then return end
    NS.UI.UpdateHeaderControls()
    if not NS.activeFlight then
        mainFrame.routeText:SetText(NS.T("ROUTE_READY"))
        mainFrame.timerText:SetText(NS.T("NO_ACTIVE_FLIGHT"))
    elseif NS.activeFlight.landed then
        local dst = NS.NormalizeNodeName(NS.activeFlight.dst)
        mainFrame.timerText:SetText(NS.T("FLIGHT_LANDED", dst ~= "" and dst or NS.T("DEST_FALLBACK"),
            NS.FormatCountdown(NS.activeFlight.estSec or 0, false)))
    end
    if currentChore then
        NS.UI.DisplayChore(currentChore, currentFollowUp)
    else
        UpdateFooter()
    end
end

local function GetCurrentRemainingSec()
    local fl = NS.activeFlight
    if fl and not fl.landed and fl.startTime and fl.estSec then
        return math.max(30, fl.estSec - (GetTime() - fl.startTime))
    end
    return 180
end

function NS.UI.ShowSuggestion(remainingSec)
    local f = BuildMainFrame()
    local chore, fu = NS.PickNextChore(remainingSec or GetCurrentRemainingSec())
    f:Show()
    NS.UI.DisplayChore(chore, fu)
end

function NS.UI.HandleDoneClick()
    if not currentChore then return end
    NS.CompleteChore(currentChore)
    local rem = GetCurrentRemainingSec()
    local nextChore, nextFu = NS.PickNextChore(rem)
    NS.UI.DisplayChore(nextChore, nextFu)
end

function NS.UI.HandleSkipClick()
    if currentChore then
        NS.SkipChore(currentChore)
    end
    local rem = GetCurrentRemainingSec()
    local nextChore, nextFu = NS.PickNextChore(rem)
    NS.UI.DisplayChore(nextChore, nextFu)
end

-- ===========================================================================
-- Flight events from Engine.lua
-- ===========================================================================
function NS.UI.OnFlightStart(flight)
    local f = BuildMainFrame()
    local src = NS.NormalizeNodeName(flight.src)
    local dst = NS.NormalizeNodeName(flight.dst)
    f.routeText:SetText(string.format("%s  →  %s",
        src ~= "" and src or NS.T("ORIGIN_FALLBACK"),
        dst ~= "" and dst or NS.T("DEST_FALLBACK")))

    f.timerBar:SetMinMaxValues(0, math.max(1, flight.estSec or 180))
    f.timerBar:SetValue(flight.estSec or 180)
    f.timerBar:SetStatusBarColor(0.16, 0.48, 0.78, 0.95)

    local isEst = (flight.source == "estimated" or flight.source == "unknown")
    local label
    if flight.source == "unknown" then
        label = NS.T("FLIGHT_UNKNOWN", NS.FormatMinutesUp(flight.estSec))
    else
        label = NS.T("FLIGHT_START", NS.FormatCountdown(flight.estSec, isEst), NS.FormatMinutesUp(flight.estSec))
    end
    f.timerText:SetText(label)

    NS.UI.ShowSuggestion(flight.estSec or 180)
end

function NS.UI.OnFlightTick(flight, elapsed, remaining)
    if not mainFrame or not mainFrame:IsShown() then return end
    local est = math.max(1, flight.estSec or 180)
    local isEst = (flight.source == "estimated" or flight.source == "unknown")

    if remaining > 0 then
        mainFrame.timerBar:SetMinMaxValues(0, est)
        mainFrame.timerBar:SetValue(remaining)
        if remaining <= 15 and flight.source ~= "unknown" then
            mainFrame.timerBar:SetStatusBarColor(0.85, 0.58, 0.12, 0.95)
            mainFrame.timerText:SetText(NS.T("FLIGHT_SOON", NS.FormatCountdown(remaining, isEst)))
        else
            mainFrame.timerBar:SetStatusBarColor(0.16, 0.48, 0.78, 0.95)
            mainFrame.timerText:SetText(NS.T("FLIGHT_REMAINING", NS.FormatCountdown(remaining, isEst)))
        end
    else
        mainFrame.timerBar:SetMinMaxValues(0, 1)
        mainFrame.timerBar:SetValue(1)
        mainFrame.timerBar:SetStatusBarColor(0.55, 0.45, 0.18, 0.95)
        mainFrame.timerText:SetText(NS.T("FLIGHT_OVERRUN", NS.FormatCountdown(elapsed, false)))
    end
end

function NS.UI.OnFlightEnd(flight, actualSec)
    if not mainFrame then return end
    mainFrame.timerBar:SetMinMaxValues(0, 1)
    mainFrame.timerBar:SetValue(1)
    mainFrame.timerBar:SetStatusBarColor(0.18, 0.62, 0.28, 0.95)
    local dst = NS.NormalizeNodeName(flight.dst)
    local mins = NS.FormatCountdown(actualSec or 0, false)
    mainFrame.timerText:SetText(NS.T("FLIGHT_LANDED", dst ~= "" and dst or NS.T("DEST_FALLBACK"), mins))
    UpdateFooter()
end

function NS.UI.HideForCombat()
    if mainFrame and mainFrame:IsShown() then
        if not (UnitOnTaxi and UnitOnTaxi("player")) then
            mainFrame:Hide()
        end
    end
end

-- ===========================================================================
-- Flight Map tooltip hook
-- ===========================================================================
local function HookTaxiTooltip()
    if not TaxiNodeOnButtonEnter or not hooksecurefunc then return end
    hooksecurefunc("TaxiNodeOnButtonEnter", function(button)
        if not NS.db or not NS.db.settings.showTooltip then return end
        if not button or not button.GetID then return end
        local slot = button:GetID()
        if not slot or not TaxiNodeGetType then return end
        local nodeType = TaxiNodeGetType(slot)
        if nodeType ~= "REACHABLE" then return end

        local src = NS.taxiCache and NS.taxiCache.currentName
        local dst = TaxiNodeName and TaxiNodeName(slot)
        if not src or not dst then return end

        local dist = NS.ComputeRouteDistance(slot)
        local faction = UnitFactionGroup and UnitFactionGroup("player") or "Alliance"
        local sec, source = NS.LookupFlightDuration(faction, src, dst, dist)
        local isEst = (source == "estimated" or source == "unknown")

        if GameTooltip and GameTooltip:IsShown() then
            GameTooltip:AddLine(NS.T("TOOLTIP_FLIGHT",
                NS.FormatCountdown(sec, isEst), NS.FormatMinutesUp(sec)), 1, 0.85, 0.35)
            GameTooltip:Show()
        end
    end)
end

-- ===========================================================================
-- Slash commands (/fh, /housework, /language)
-- ===========================================================================
local function HandleLanguageArg(arg)
    local choice = strlower(strtrim(arg or ""))
    if choice == "en" or choice == "eng" or choice == "english" or choice == "engelsk" then
        NS.SetLanguage("en")
    elseif choice == "no" or choice == "nb" or choice == "nor" or choice == "norsk" or choice == "norwegian" then
        NS.SetLanguage("no")
    elseif choice == "toggle" then
        NS.SetLanguage(NS.GetLang() == "en" and "no" or "en")
    else
        print(NS.T("CHAT_LANG_USAGE"))
    end
end

local function PrintStatus()
    local db = NS.db
    if not db then return end
    local faction = UnitFactionGroup and UnitFactionGroup("player") or "Alliance"
    local learnedCount = 0
    for _ in pairs(db.flightTimes[faction] or {}) do
        learnedCount = learnedCount + 1
    end
    print(NS.T("CHAT_STATUS_HEAD",
        db.skill or 1,
        MAX_SKILL,
        NS.FormatDurationMinutes(db.todayMinutes or 0),
        NS.FormatDurationMinutes(db.totalMinutes or 0),
        learnedCount))

    NS.PruneFollowUps()
    if #db.pendingFollowUps == 0 then
        print(NS.T("CHAT_STATUS_NONE"))
    else
        local now = time()
        for _, item in ipairs(db.pendingFollowUps) do
            local chore = NS.ChoresById[item.choreId]
            if chore then
                local txt = NS.GetChoreText(chore)
                local waitMin = math.ceil((item.readyAt - now) / 60)
                local statusStr = (waitMin <= 0) and NS.T("CHAT_READY_NOW") or NS.T("CHAT_IN_MIN", waitMin)
                print(NS.T("CHAT_STATUS_ITEM", txt and txt.title or chore.id, statusStr))
            end
        end
    end
end

local function RegisterSlashCommands()
    SLASH_INFLIGHTCHORES1 = "/ifc"
    SLASH_INFLIGHTCHORES2 = "/chores"
    SLASH_INFLIGHTCHORES3 = "/inflightchores"
    SLASH_INFLIGHTCHORES4 = "/fh"
    SlashCmdList.INFLIGHTCHORES = function(msg)
        local cmd, arg = strtrim(msg or ""):match("^(%S*)%s*(.*)$")
        cmd = strlower(cmd or "")

        if cmd == "" then
            local f = BuildMainFrame()
            if f:IsShown() then
                f:Hide()
            else
                if not currentChore then
                    NS.UI.ShowSuggestion(180)
                else
                    NS.UI.UpdateHeaderControls()
                    UpdateFooter()
                    RelayoutFrame()
                    f:Show()
                end
            end
        elseif cmd == "test" then
            local sec = tonumber(arg) or 180
            NS.StartTestFlight(sec)
            print(NS.T("CHAT_TEST_START", sec))
        elseif cmd == "done" or cmd == "ferdig" then
            if mainFrame and mainFrame:IsShown() and currentChore then
                NS.UI.HandleDoneClick()
            else
                print(NS.T("CHAT_NO_OPEN_CHORE"))
            end
        elseif cmd == "next" or cmd == "ny" or cmd == "nytt" then
            if mainFrame and mainFrame:IsShown() then
                NS.UI.HandleSkipClick()
            else
                NS.UI.ShowSuggestion(180)
            end
        elseif cmd == "language" or cmd == "lang" or cmd == "sprak" or cmd == "språk" then
            HandleLanguageArg(arg)
        elseif cmd == "sound" or cmd == "lyd" then
            if NS.db then
                NS.db.settings.sound = not NS.db.settings.sound
                NS.UI.UpdateHeaderControls()
                print(NS.db.settings.sound and NS.T("CHAT_SOUND_ON") or NS.T("CHAT_SOUND_OFF"))
            end
        elseif cmd == "laundry" or cmd == "vask" then
            local min = tonumber(arg) or 65
            NS.QueueFollowUp("laundry_hang", min, 720, "You started the laundry", "Du satte på klesvasken")
            UpdateFooter()
            print(NS.T("CHAT_LAUNDRY_SET", min))
        elseif cmd == "status" or cmd == "logg" then
            PrintStatus()
        elseif cmd == "resetpos" then
            if NS.db then NS.db.pos = nil end
            if mainFrame then ApplyFramePosition(mainFrame) end
            print(NS.T("CHAT_POS_RESET"))
        else
            print(NS.T("CHAT_HELP_HEADER"))
            for i = 1, 9 do
                print(NS.T("CHAT_HELP_" .. i))
            end
        end
    end

    -- Dedicated /language command
    if not SlashCmdList.IFCLANGUAGE then
        SLASH_IFCLANGUAGE1 = "/language"
        SlashCmdList.IFCLANGUAGE = function(msg)
            HandleLanguageArg(msg)
        end
    end
end

function NS.UI.Init()
    BuildMainFrame()
    HookTaxiTooltip()
    RegisterSlashCommands()
end
