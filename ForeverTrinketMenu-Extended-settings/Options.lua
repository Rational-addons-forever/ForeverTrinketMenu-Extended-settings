local S = ForeverTrinketStyle
local panel

local function Label(parent, text, x, y)
    local label = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    label:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    label:SetText(text)
    return label
end

function S.OpenStandalone()
    if not S.ready then return end
    if panel then panel:Show(); return end
    panel = CreateFrame("Frame", "ForeverTrinketExtendedOptions", UIParent, "BackdropTemplate")
    panel:SetSize(420, 450)
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")
    panel:SetClampedToScreen(true)
    panel:SetMovable(true)
    panel:EnableMouse(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", panel.StartMoving)
    panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
    panel:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    panel:SetBackdropColor(0.06, 0.06, 0.06, 0.98)
    panel:SetBackdropBorderColor(0, 0, 0, 1)
    table.insert(UISpecialFrames, "ForeverTrinketExtendedOptions")
    local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -2, -2)
    Label(panel, "Trinket Menu extended settings", 18, -18)
    Label(panel, "Icon borders stay one screen pixel wide.", 18, -46)
    local refreshers = {}
    local function Button(text, x, y, width, click)
        local button = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        button:SetPoint("TOPLEFT", panel, "TOPLEFT", x, y)
        button:SetSize(width, 24)
        button:SetText(text)
        button:SetScript("OnClick", click)
        return button
    end
    Label(panel, "Font", 18, -83)
    local dropdown = CreateFrame("DropdownButton", nil, panel, "WowStyle1DropdownTemplate")
    dropdown:SetSize(205, 24)
    dropdown:SetPoint("TOPLEFT", panel, "TOPLEFT", 190, -77)
    dropdown:SetupMenu(function(_, root)
        for _, key in ipairs(S.fontOrder) do
            root:CreateRadio(S.fontNames[key], function(value)
                return S.SelectedFont() == value
            end, S.SelectFont, key)
        end
    end)
    refreshers[#refreshers + 1] = function() dropdown:SetText(S.fontNames[S.SelectedFont()]) end
    local function Number(key, title, y, low, high)
        Label(panel, title, 18, y - 5)
        local edit = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
        edit:SetSize(65, 24)
        edit:SetPoint("TOPLEFT", panel, "TOPLEFT", 275, y)
        edit:SetAutoFocus(false)
        edit:SetNumeric(true)
        edit:SetMaxLetters(2)
        local function save(self)
            S.Set(key, tonumber(self:GetText()) or S.Get(key))
            self:SetText(tostring(S.Get(key)))
        end
        edit:SetScript("OnEnterPressed", function(self) save(self); self:ClearFocus() end)
        edit:SetScript("OnEditFocusLost", save)
        edit:SetScript("OnEscapePressed", function(self)
            self:SetText(tostring(S.Get(key))); self:ClearFocus()
        end)
        Button("-", 240, y, 24, function() S.Set(key, math.max(low, S.Get(key) - 1)) end)
        Button("+", 350, y, 24, function() S.Set(key, math.min(high, S.Get(key) + 1)) end)
        refreshers[#refreshers + 1] = function() edit:SetText(tostring(S.Get(key))) end
    end
    Number("fontSize", "Font size", -112, 6, 32)
    Number("barGap", "Equipped trinket spacing", -147, 2, 24)
    Number("listGap", "Swap list spacing", -182, 2, 24)
    local function Toggle(key, title, y)
        local check = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
        check:SetPoint("TOPLEFT", panel, "TOPLEFT", 15, y)
        check:SetSize(26, 26)
        Label(panel, title, 48, y - 6)
        check:SetScript("OnClick", function(self) S.Set(key, self:GetChecked() == true) end)
        refreshers[#refreshers + 1] = function() check:SetChecked(S.Get(key)) end
    end
    Toggle("hideTooltips", "Disable item tooltips, including Shift-hover", -223)
    Toggle("showCooldownSweep", "Show cooldown sweep", -253)
    Toggle("disableReadyGlow", "Disable cooldown-ready glow", -283)
    Toggle("disablePopup", "Disable trinket swap popup", -313)
    Label(panel, "Layout changes wait until combat ends.", 18, -355)
    Button("Original addon settings", 18, -395, 220, function()
        panel:Hide()
        ForeverTrinketMenuEventFrame:OpenOptions()
    end)
    Button("Reset appearance", 250, -395, 145, S.Reset)
    local function Refresh()
        for _, fn in ipairs(refreshers) do fn() end
    end
    S.RefreshStandalone = Refresh
    panel:SetScript("OnShow", Refresh)
    Refresh()
end

SLASH_FOREVERTRINKETEXTENDED1 = "/ftmextended"
SlashCmdList.FOREVERTRINKETEXTENDED = S.OpenStandalone

-- A discoverable entry in the game's AddOns settings, with a slash fallback.
local category = CreateFrame("Frame")
category.name = "Trinket Menu extended settings"
Label(category, category.name, 16, -16)
local open = CreateFrame("Button", nil, category, "UIPanelButtonTemplate")
open:SetSize(240, 28)
open:SetPoint("TOPLEFT", 16, -50)
open:SetText("Open extended settings")
open:SetScript("OnClick", function()
    if SettingsPanel and HideUIPanel then HideUIPanel(SettingsPanel) end
    if InterfaceOptionsFrame and HideUIPanel then HideUIPanel(InterfaceOptionsFrame) end
    S.OpenStandalone()
end)
if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
    Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(category, category.name))
elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(category)
end
