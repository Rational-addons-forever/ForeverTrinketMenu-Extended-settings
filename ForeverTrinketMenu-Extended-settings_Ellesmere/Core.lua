-- Shared by the two frontends. The first loaded copy owns the hooks.
if ForeverTrinketStyle then return end
local S = {}
local expressway
if C_AddOns.DoesAddOnExist("EllesmereUI") then
    local fontDir = "Interface\\AddOns\\EllesmereUI\\media\\fonts\\"
    expressway = fontDir .. "Expressway.TTF"
    if EllesmereUI and EllesmereUI.CurrentFontPath then
        expressway = EllesmereUI.CurrentFontPath(expressway)
    elseif not EllesmereUI then
        -- Disabled addons still supply media, but their Lua resolver is unavailable.
        local probe = CreateFrame("Frame"):CreateFontString()
        local highway = fontDir .. "EUI Highway.ttf"
        if probe:SetFont(highway, 12, "") then expressway = highway end
    end
elseif C_AddOns.DoesAddOnExist("Details") then
    expressway = "Interface\\AddOns\\Details\\fonts\\Expressway.TTF"
end
ForeverTrinketStyle = S
local base = ForeverTrinketMenuEventFrame
local defaults = { font = expressway and "expressway" or "friz", fontSize = 14, barGap = 4, listGap = 4,
    useGlobalFont = true, hideTooltips = true, showCooldownSweep = true, disablePopup = false,
    disableReadyGlow = false }
S.fontNames = { expressway = "Expressway", friz = "Friz Quadrata", arial = "Arial Narrow" }
S.fontOrder = { "expressway", "friz", "arial" }
if not expressway then
    S.fontNames.expressway = nil
    table.remove(S.fontOrder, 1)
end
local fonts = { expressway = expressway, friz = "Fonts\\FRIZQT__.TTF", arial = "Fonts\\ARIALN.TTF" }
local limits = { fontSize = { 6, 32 }, barGap = { 2, 24 }, listGap = { 2, 24 } }
local styled = setmetatable({}, { __mode = "k" })

function S.Get(key)
    local db = TrinketMenuDB and TrinketMenuDB.extendedStyle
    if type(db) == "table" and db[key] ~= nil then return db[key] end
    return defaults[key]
end

local function HideDisabledPopup()
    local menu = base.itemMenu
    if menu and (menu.slotID == 13 or menu.slotID == 14) and S.Get("disablePopup") then
        menu:Hide()
        return true
    end
end

local function HideDisabledReadyGlow()
    if not S.Get("disableReadyGlow") then return end
    if base.centerAlertFrame and base.centerAlertFrame:IsShown() then
        base.centerAlertFrame:Hide()
    end
    if base.slotButtons then
        for _, slot in pairs(base.slotButtons) do
            if slot.flashTex and slot.flashTex:IsShown() then slot.flashTex:Hide() end
        end
    end
end

function S.Set(key, value)
    if defaults[key] == nil then return end
    if limits[key] then
        value = tonumber(value)
        if not value or value ~= value then return end
        value = math.floor(math.max(limits[key][1], math.min(limits[key][2], value)) + 0.5)
    elseif key == "font" then
        if not fonts[value] then return end
    else
        value = value == true
    end
    TrinketMenuDB.extendedStyle = TrinketMenuDB.extendedStyle or {}
    TrinketMenuDB.extendedStyle[key] = value
    -- The source addon also gates hover tooltips. Keep its switch in sync when
    -- the user explicitly changes ours, so turning tooltips on really works.
    if key == "hideTooltips" then TrinketMenuDB.hideTooltips = value end
    S.Refresh()
    if S.RefreshStandalone then S.RefreshStandalone() end
    if S.SettingsChanged then S.SettingsChanged() end
end

function S.SelectedFont()
    return S.fontProvider and S.Get("useGlobalFont") and "global" or S.Get("font")
end

function S.SelectFont(key)
    if key == "global" then
        S.Set("useGlobalFont", true)
    elseif fonts[key] then
        if S.fontProvider then TrinketMenuDB.extendedStyle.useGlobalFont = false end
        S.Set("font", key)
    end
end

function S.Reset()
    TrinketMenuDB.extendedStyle = {}
    S.Refresh()
    if S.RefreshStandalone then S.RefreshStandalone() end
    if S.SettingsChanged then S.SettingsChanged() end
end

local function InCombat()
    return InCombatLockdown and InCombatLockdown()
end

-- A UI unit is not necessarily a screen pixel, especially on scaled lists.
local function Pixel(frame)
    local _, height = GetPhysicalScreenSize()
    return 768 / math.max(1, height or 768) / math.max(0.01, frame:GetEffectiveScale())
end

function S.Font()
    if S.fontProvider and S.Get("useGlobalFont") then
        local path = S.fontProvider()
        if path then return path, "OUTLINE" end
    end
    return fonts[S.Get("font")] or fonts.friz, "OUTLINE"
end

function S.StyleText(text)
    if not text then return end
    local path, flags = S.Font()
    text:SetFont(path, S.Get("fontSize"), flags)
    text:SetTextColor(1, 1, 1, 1)
end

local function HideOwnedTooltip()
    if not S.Get("hideTooltips") or not GameTooltip then return end
    local owner = GameTooltip:GetOwner()
    while owner do
        if styled[owner] or owner == base.window or owner == base.gearFrame
            or owner == base.itemMenu or owner == base.pinned or owner == base.pinnedGear then
            GameTooltip:Hide()
            return
        end
        owner = owner:GetParent()
    end
end

local function TrackTooltip(button)
    if not button or styled[button] then return end
    styled[button] = true
    button:HookScript("OnEnter", HideOwnedTooltip)
end

local function StyleSweep(cooldown)
    -- Use CooldownFrameTemplate's own swipe texture and tint.
    cooldown:SetDrawSwipe(S.Get("showCooldownSweep"))
    cooldown:SetDrawEdge(false)
    if cooldown.SetDrawBling then cooldown:SetDrawBling(false) end
end

local function StyleEnemyTimers()
    -- Preserve the enemy tracker's labels for active effects and unknown durations.
    for _, holder in ipairs(base.enemy and base.enemy.holders or {}) do
        if holder:IsShown() then
            for _, icon in ipairs(holder.icons) do
                if icon:IsShown() then
                    StyleSweep(icon.cooldown)
                    S.StyleText(icon.time)
                end
            end
        end
    end
end

function S.StyleButton(button)
    if not button then return end
    -- Creating or anchoring regions on secure buttons waits until combat ends.
    if InCombat() and button:IsProtected() then S.pending = true; return end
    TrackTooltip(button)
    TrackTooltip(button.holdBadge)
    local normal = button:GetNormalTexture()
    if normal then normal:SetAlpha(0) end
    if button.flatBorder then
        local px = Pixel(button)
        button.flatBorder:ClearAllPoints()
        button.flatBorder:SetPoint("TOPLEFT", button, "TOPLEFT", -px, px)
        button.flatBorder:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", px, -px)
        button.flatBorder:SetColorTexture(0, 0, 0, 1)
        button.flatBorder:Show()
    end
    if button.icon then button.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
    for _, key in ipairs({ "timeText", "hotkey", "rankText", "slotText" }) do
        S.StyleText(button[key])
    end
    if button.hotkey then button.hotkey:SetHeight(S.Get("fontSize") + 2) end
    if button.cooldown then
        local cooldown = button.cooldown
        StyleSweep(cooldown)
        if cooldown.GetCountdownFontString and cooldown.SetHideCountdownNumbers and button.timeText then
            cooldown:SetHideCountdownNumbers(TrinketMenuDB.hideCooldownText == true)
            local nativeText = cooldown:GetCountdownFontString()
            if nativeText then
                S.StyleText(nativeText)
                button.timeText:Hide()
            else
                cooldown:SetHideCountdownNumbers(true)
                button.timeText:Show()
            end
        end
    end
end

function S.StyleAll()
    if not S.ready then return end
    if InCombat() then S.pending = true; return end
    base:ForEachSlotButton(function(_, button) S.StyleButton(button) end)
    for _, key in ipairs({ "itemMenu", "pinned", "pinnedGear" }) do
        local frame = base[key]
        if frame then
            for _, button in pairs(frame.buttons or {}) do S.StyleButton(button) end
        end
    end
    for _, frame in pairs(base.combatLists or {}) do
        for _, button in ipairs(frame.buttons or {}) do S.StyleButton(button) end
    end
end

function S.LayoutBar()
    if not S.ready or not base.window then return end
    if InCombat() then S.pending = true; return end
    local buttons = {}
    for _, id in ipairs({ 13, 14 }) do
        local button = base.slotButtons and base.slotButtons[id]
        if button and button:IsShown() then buttons[#buttons + 1] = button end
    end
    if #buttons == 0 then return end
    -- The original layout anchors the first icon at the inset for its skin and
    -- border mode. Only the distance between icons belongs to this plugin.
    local _, _, _, firstX, firstY = buttons[1]:GetPoint()
    local pad = TrinketMenuDB.horizontal and firstX or -firstY
    local size, gap = buttons[1]:GetWidth(), S.Get("barGap")
    local length = #buttons * size + (#buttons - 1) * gap + pad * 2
    local horizontal = TrinketMenuDB.horizontal
    base.window:SetSize(horizontal and length or size + pad * 2,
        horizontal and size + pad * 2 or length)
    for index, button in ipairs(buttons) do
        button:ClearAllPoints()
        if horizontal then
            button:SetPoint("LEFT", base.window, "LEFT", pad + (index - 1) * (size + gap), 0)
        else
            button:SetPoint("TOP", base.window, "TOP", 0, -pad - (index - 1) * (size + gap))
        end
    end
    S.StyleAll()
end

-- Keep the opening side and target chosen by the original addon (including Fixed list).
function S.LayoutList(frame, pinned)
    if not S.ready or not frame then return end
    if InCombat() and frame:IsProtected() then S.pending = true; return end
    local docked = frame == base.itemMenu and TrinketMenuDB.hideMenuBorder
    if docked then
        local point, anchor, relativePoint = frame:GetPoint()
        if anchor and anchor.flatBorder then
            frame:ClearAllPoints()
            frame:SetPoint(point, anchor.flatBorder, relativePoint, 0, 0)
        end
    end
    local buttons = {}
    for _, button in ipairs(frame.buttons or {}) do
        if button:IsShown() then buttons[#buttons + 1] = button end
    end
    local count = #buttons
    if count > 0 then
        local db = TrinketMenuDB
        local pad = db.hideMenuBorder and (pinned and 4 or 0)
            or (db.skin == "flat" and 4) or (db.menuBorder == "thin" and 5) or 10
        -- The popup's outer corners coincide with the one-pixel icon outlines.
        pad = docked and Pixel(frame) or math.max(2 * Pixel(frame), pad)
        local cols = math.max(1, db.columns or 4)
        local size, gap = buttons[1]:GetWidth(), S.Get("listGap")
        for index, button in ipairs(buttons) do
            button:ClearAllPoints()
            button:SetPoint("TOPLEFT", frame, "TOPLEFT",
                pad + ((index - 1) % cols) * (size + gap),
                -pad - math.floor((index - 1) / cols) * (size + gap))
        end
        local columns, rows = math.min(count, cols), math.ceil(count / cols)
        frame:SetSize(columns * size + (columns - 1) * gap + 2 * pad,
            rows * size + (rows - 1) * gap + 2 * pad)
    end
    for _, button in ipairs(frame.buttons or {}) do S.StyleButton(button) end
end

function S.Refresh()
    if not S.ready then return end
    HideDisabledPopup()
    HideDisabledReadyGlow()
    if S.popupCheck then S.popupCheck:SetChecked(S.Get("disablePopup")) end
    if InCombat() then S.pending = true; return end
    S.pending = nil
    S.LayoutBar()
    S.LayoutList(base.itemMenu)
    S.LayoutList(base.pinned, true)
    S.StyleAll()
    StyleEnemyTimers()
    HideOwnedTooltip()
end

local settingsButton
local closeInset = 34
local function FitSettingsButton()
    local options = base.options
    if not settingsButton then return end
    -- The centered title changes width with the selected language.
    local available = (options:GetWidth() - options.title:GetStringWidth()) / 2 - closeInset - 6
    settingsButton:SetText("Extended settings")
    local label = settingsButton:GetFontString()
    local width = math.ceil(label:GetUnboundedStringWidth()) + 16
    if width > available then
        settingsButton:SetText("Extended")
        width = math.ceil(label:GetUnboundedStringWidth()) + 16
    end
    settingsButton:SetWidth(width)
end

local function AddSettingsButton()
    local options = base.options
    if not options then return end
    if settingsButton then return FitSettingsButton() end
    if options.panelList then
        local check = CreateFrame("CheckButton", nil, options.panelList, "UICheckButtonTemplate")
        check:SetPoint("TOPRIGHT", options.panelList, "TOPRIGHT", -175, 1)
        check:SetSize(23, 23)
        local label = check:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        label:SetPoint("LEFT", check, "RIGHT", 1, 0)
        label:SetText("Disable trinket swap popup")
        check:SetChecked(S.Get("disablePopup"))
        check:SetScript("OnClick", function(self) S.Set("disablePopup", self:GetChecked() == true) end)
        S.popupCheck = check
    end
    settingsButton = CreateFrame("Button", nil, options, "UIPanelButtonTemplate")
    settingsButton:SetSize(136, 22)
    settingsButton:SetPoint("TOPRIGHT", options, "TOPRIGHT", -closeInset, -8)
    FitSettingsButton()
    settingsButton:SetScript("OnClick", function()
        if S.OpenStandalone then
            S.OpenStandalone()
        elseif not S.OpenEllesmere or not S.OpenEllesmere() then
            return
        end
        options:Hide()
    end)
end

local events = CreateFrame("Frame")
S.events = events
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("UI_SCALE_CHANGED")
events:RegisterEvent("DISPLAY_SIZE_CHANGED")
events:SetScript("OnEvent", function(_, event)
    if event ~= "PLAYER_LOGIN" then S.Refresh(); return end
    if not (base and base.StyleButtonText and base.ForEachSlotButton and base.ShowItemMenu
        and base.ApplyLayout and base.RefreshPinned) then
        print("Trinket Menu settings: unsupported Forever Trinket Menu version.")
        return
    end
    S.ready = true
    -- The base addon's existing SavedVariables stores both frontends' preferences.
    -- Neither plugin needs the other plugin's SavedVariables file to be enabled.
    if type(TrinketMenuDB.extendedStyle) ~= "table" then TrinketMenuDB.extendedStyle = {} end
    for key, value in pairs(defaults) do
        local saved = S.Get(key)
        if limits[key] then
            local n = tonumber(saved)
            TrinketMenuDB.extendedStyle[key] = n and n == n
                and math.floor(math.max(limits[key][1], math.min(limits[key][2], n)) + 0.5) or value
        elseif key == "font" and not fonts[saved] then TrinketMenuDB.extendedStyle[key] = value
        elseif type(value) == "boolean" and type(saved) ~= "boolean" then TrinketMenuDB.extendedStyle[key] = value end
    end
    hooksecurefunc(base, "StyleButtonText", function(_, button) S.StyleButton(button) end)
    hooksecurefunc(base, "StyleFontString", function(_, text) S.StyleText(text) end)
    if base.UpdateOptionsText then hooksecurefunc(base, "UpdateOptionsText", FitSettingsButton) end
    hooksecurefunc(base, "ToggleOptions", AddSettingsButton)
    AddSettingsButton()
    -- The center alert can also be previewed. The slot flash starts separately in UpdateCooldowns.
    if base.ShowCenterAlert then hooksecurefunc(base, "ShowCenterAlert", HideDisabledReadyGlow) end
    if base.UpdateCooldowns then hooksecurefunc(base, "UpdateCooldowns", HideDisabledReadyGlow) end
    if base.UpdateEnemyIcons then hooksecurefunc(base, "UpdateEnemyIcons", StyleEnemyTimers) end
    if base.SetHideCooldownText then hooksecurefunc(base, "SetHideCooldownText", S.StyleAll) end
    hooksecurefunc(base, "ApplyLayout", S.LayoutBar)
    hooksecurefunc(base, "ShowItemMenu", function()
        if not HideDisabledPopup() then S.LayoutList(base.itemMenu) end
    end)
    hooksecurefunc(base, "RefreshPinned", function() S.LayoutList(base.pinned, true) end)
    hooksecurefunc(base, "ApplyScale", function()
        S.StyleAll()
        local menu = base.itemMenu
        if menu and menu:IsShown() and TrinketMenuDB.hideMenuBorder then S.LayoutList(menu) end
    end)
    for _, method in ipairs({ "ApplySkin", "UpdateLockAppearance", "PrepareCombatLists",
        "RefreshPinnedGear", "UpdateGearBar" }) do
        if base[method] then hooksecurefunc(base, method, S.StyleAll) end
    end
    if GameTooltip then GameTooltip:HookScript("OnShow", HideOwnedTooltip) end
    S.Refresh()
end)

SLASH_FOREVERTRINKETSTYLE1 = "/ftmx"
SlashCmdList.FOREVERTRINKETSTYLE = function()
    if S.OpenEllesmere then S.OpenEllesmere()
    elseif S.OpenStandalone then S.OpenStandalone() end
end
