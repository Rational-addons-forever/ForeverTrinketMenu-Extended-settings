-- Run with LuaJIT and the installed Interface/AddOns path. No game files are written.
local addons = assert(arg[1], "Pass Interface/AddOns")
local mode = arg[2] or "both"
local provider = arg[3] or "EllesmereUI"
local euiInstalled = provider:match("^EllesmereUI") ~= nil
local legacy = provider:find("legacy", 1, true) ~= nil
local euiDisabled = provider:find("disabled", 1, true) ~= nil
local euiFontDir = "Interface\\AddOns\\EllesmereUI\\media\\fonts\\"
local euiFilename = legacy and "Expressway.TTF" or "EUI Highway.ttf"
C_AddOns = { DoesAddOnExist = function(name)
    return name == provider or (name == "EllesmereUI" and euiInstalled)
end }
local combat, shift = false, false
local objects, hooks = {}, 0
local unpack = unpack or table.unpack
local noop = function() end
local M = {}
local function frame(parent, protected)
    local obj = setmetatable({ parent = parent, protected = protected, shown = true,
        scale = 1, width = 36, height = 36, scripts = {}, scriptHooks = {}, points = {},
        font = { "Fonts\\ARIALN.TTF", 12, "" }, attributes = {} }, { __index = M })
    objects[#objects + 1] = obj
    return obj
end
function M:IsProtected() return self.protected or self.parent and self.parent:IsProtected() or false end
function M:CheckLayout() assert(not (combat and self:IsProtected()), "Protected layout changed in combat") end
function M:SetSize(w, h) self:CheckLayout(); self.width, self.height = w, h end
function M:SetWidth(w) self:CheckLayout(); self.width = w end
function M:SetHeight(h) self:CheckLayout(); self.height = h end
function M:GetWidth() return self.width end
function M:GetHeight() return self.height end
function M:SetScale(s) self:CheckLayout(); self.scale = s end
function M:GetScale() return self.scale end
function M:GetEffectiveScale() return self.scale * (self.parent and self.parent:GetEffectiveScale() or 1) end
function M:SetPoint(...) self:CheckLayout(); self.points[#self.points + 1] = { ... } end
function M:GetPoint(i) return unpack(self.points[i or 1] or {}) end
function M:ClearAllPoints() self:CheckLayout(); self.points = {} end
function M:SetAllPoints() self:CheckLayout() end
function M:GetParent() return self.parent end
function M:GetName() return self.name end
function M:Show()
    local before = self.shown
    self.shown = true
    if self == GameTooltip and not before then self:Run("OnShow") end
end
function M:Hide() self.shown = false end
function M:IsShown() return self.shown end
function M:SetShown(shown) self.shown = shown end
function M:SetScript(key, fn) self.scripts[key] = fn end
function M:GetScript(key) return self.scripts[key] end
function M:HookScript(key, fn)
    self.scriptHooks[key] = self.scriptHooks[key] or {}
    table.insert(self.scriptHooks[key], fn)
end
function M:Run(key, ...)
    if self.scripts[key] then self.scripts[key](self, ...) end
    for _, fn in ipairs(self.scriptHooks[key] or {}) do fn(self, ...) end
end
function M:CreateTexture() return frame(self) end
function M:CreateFontString() return frame(self) end
function M:SetFont(path, ...)
    if path:sub(1, #euiFontDir) == euiFontDir and path ~= euiFontDir .. euiFilename then return false end
    self.font = {path, ...}
    return true
end
function M:GetFont() return unpack(self.font) end
function M:SetText(s) self.text = s end
function M:GetText() return self.text end
function M:SetChecked(v) self.checked = v end
function M:GetChecked() return self.checked end
function M:SetTexture(s) self.texture = s end
function M:SetColorTexture(...) self.color = { ... } end
function M:SetAlpha(a) self.alpha = a end
function M:SetNormalTexture(s) self.normal = frame(self); self.normal:SetTexture(s) end
function M:GetNormalTexture() return self.normal end
function M:GetPushedTexture() return nil end
function M:SetBackdrop(b) self.backdrop = b end
function M:SetBackdropBorderColor(...) self.borderColor = { ... } end
function M:SetSwipeColor(...) self.swipeColor = { ... } end
function M:SetHideCountdownNumbers(v) self.hideNumbers = v end
function M:GetCountdownFontString()
    if not self.nativeText then self.nativeText = frame(self) end
    return self.nativeText
end
function M:SetDrawSwipe(v) self.drawSwipe = v end
function M:SetDrawEdge(v) self.drawEdge = v end
function M:SetDrawBling(v) self.drawBling = v end
function M:SetCooldown(start, duration) self.start, self.duration = start, duration end
function M:SetOwner(owner) self.owner = owner end
function M:GetOwner() return self.owner end
function M:GetFrameLevel() return 1 end
function M:SetAttribute(k, v) self:CheckLayout(); self.attributes[k] = v end
function M:GetAttribute(k) return self.attributes[k] end
function M:ClearFocus() self:Run("OnEditFocusLost") end
for _, name in ipairs({ "RegisterEvent", "RegisterUnitEvent", "SetClampedToScreen", "SetMovable", "EnableMouse",
    "RegisterForDrag", "SetBackdropColor", "SetPushedTexture", "SetHighlightTexture",
    "SetFrameLevel", "SetTextColor", "SetTexCoord", "SetBlendMode", "SetJustifyH", "RegisterForClicks",
    "SetFrameStrata", "SetDesaturated", "SetAutoFocus", "SetNumeric", "SetMaxLetters", "StartMoving",
    "StopMovingOrSizing", "SetInventoryItem", "SetHyperlink", "ClearLines", "AddLine", "SetVertexColor" }) do M[name] = noop end
function M:SetTextColor(...) self.textColor = {...} end
function M:SetupMenu(builder) self.menuBuilder = builder end
function CreateFrame(_, name, parent, template)
    local obj = frame(parent, template and template:find("Secure") ~= nil)
    obj.name = name
    if name then _G[name] = obj end
    return obj
end
UIParent = frame()
GameTooltip = frame(UIParent); GameTooltip:Hide()
SlashCmdList, UISpecialFrames = {}, {}
GetLocale = function() return "enUS" end
GetTime = function() return 100 end
GetPhysicalScreenSize = function() return 2560, 1440 end
InCombatLockdown = function() return combat end
IsShiftKeyDown = function() return shift end
IsAltKeyDown, IsControlKeyDown = function() return false end, function() return false end
GetInventoryItemID = function(_, slot) if slot == 13 then return 101 elseif slot == 14 then return 102 end end
GetInventoryItemTexture = function(_, slot) return "icon" .. slot end
GetInventoryItemLink = function(_, slot) return "item:" .. (slot + 88) end
GetInventoryItemCooldown = function() return 90, 120, 1 end
GetItemCooldown = function() return 90, 120, 1 end
GetItemInfo = function(id) return "Trinket " .. id, "item:" .. id, 3, 60, 1, "Armor", "Misc", 1, "INVTYPE_TRINKET", "icon", 10 end
GetItemInfoInstant = function(id) return id, "Armor", "Misc", "INVTYPE_TRINKET", "icon" end
GetItemSpell = function() return "Use trinket", 999 end
GetContainerNumSlots = function(bag) return bag == 0 and 3 or 0 end
GetContainerItemID = function(_, slot) return 102 + slot end
GetContainerItemLink = function(_, slot) return "item:" .. (102 + slot) end
GetContainerItemInfo = function() return "icon", 1, false, 3 end
NUM_BAG_SLOTS = 4
C_Timer = { After = function() end }
function hooksecurefunc(target, key, fn)
    local original = assert(target[key], key)
    hooks = hooks + 1
    target[key] = function(...)
        local result = { original(...) }
        fn(...)
        return unpack(result)
    end
end

assert(loadfile(addons .. "/ForeverTrinketMenu/Locales.lua"))("ForeverTrinketMenu")
assert(loadfile(addons .. "/ForeverTrinketMenu/TrinketMenu.lua"))("ForeverTrinketMenu")
local base = ForeverTrinketMenuEventFrame
local equip, queue = base.EquipByHand, base.CheckAutoQueue
TrinketMenuDB = { horizontal = true, columns = 2, skin = "classic", pinnedList = true, extendedStyle = { hideAnimation = true } }
base:CreateWindow()
base.window:Show()
local click = base.slotButtons[13]:GetAttribute("*macrotext1")
local function Load(name, file) assert(loadfile(name .. "/" .. file .. ".lua"))(name) end
local registeredID
local globalFont = "EUI-global-font.ttf"
EllesmereUI = {
    GetFontPath = function() return globalFont end, GetFontOutlineFlag = function() return "" end,
    RegisterPlugin = function(id, spec)
        assert(#id <= 40 and id:match("^%a[%w_%-]*$"), "Invalid EllesmereUI plugin ID: " .. id)
        registeredID, EllesmereUI.plugin = id, spec
        return true
    end,
    OpenPlugin = function(id, key)
        assert(id == registeredID and key == "Appearance")
        EllesmereUI.open = true
        return true
    end,
    GetPluginModuleKey = function(id, key)
        assert(id == registeredID and key == "Appearance")
        return "plugin:" .. id .. ":" .. key
    end,
}
local W = {}
EllesmereUI.Widgets = W
for _, name in ipairs({ "Toggle", "Dropdown", "Slider", "WideButton" }) do W[name] = function() return {}, 40 end end
if not legacy then
    EllesmereUI.CurrentFontPath = function(path)
        assert(path == euiFontDir .. "Expressway.TTF")
        return euiFontDir .. euiFilename
    end
end
if euiDisabled then
    assert(mode == "standalone", "The companion requires an enabled EllesmereUI")
    EllesmereUI = nil
end
if mode ~= "eui" and mode ~= "reverse" then
    Load("ForeverTrinketMenu-Extended-settings", "Core"); Load("ForeverTrinketMenu-Extended-settings", "Options")
end
if mode ~= "standalone" then
    Load("ForeverTrinketMenu-Extended-settings_Ellesmere", "Core"); Load("ForeverTrinketMenu-Extended-settings_Ellesmere", "Bridge")
end
if mode == "reverse" then Load("ForeverTrinketMenu-Extended-settings", "Core"); Load("ForeverTrinketMenu-Extended-settings", "Options") end
local S = ForeverTrinketStyle
S.events:Run("OnEvent", "PLAYER_LOGIN")
local hookCount = hooks
Load("ForeverTrinketMenu-Extended-settings_Ellesmere", "Core")
assert(hooks == hookCount, "Loading second core adds duplicate hooks")
assert(base.EquipByHand == equip and base.CheckAutoQueue == queue, "Swap or rotation methods replaced")
assert(base.slotButtons[13]:GetAttribute("*macrotext1") == click, "Secure click changed")
S.Set("useGlobalFont", false)
S.Set("fontSize", 17)
S.Set("barGap", 9)
S.Set("listGap", 7)
local button = base.slotButtons[13]
local expectedFont = euiInstalled and euiFontDir .. euiFilename
    or provider == "Details" and "Interface\\AddOns\\Details\\fonts\\Expressway.TTF"
    or "Fonts\\FRIZQT__.TTF"
assert(button.timeText.font[1] == expectedFont and button.timeText.font[2] == 17, "Wrong trinket font")
base:SetSkin("flat")
base:SetBarBorder("none")
base:ApplyScale()
base:UpdateLockAppearance()
S.Refresh()
assert(base.window.backdrop == nil, "Plugin restored the disabled outer bar border")
assert(button.flatBorder:IsShown(), "None must preserve individual icon outlines")
base:SetSkin("classic")
base:SetBarBorder("thin")
local thinWidth, thinEdge = base.window:GetWidth(), base.window.backdrop.edgeSize
base:SetBarBorder("normal")
assert(base.window:GetWidth() > thinWidth and base.window.backdrop.edgeSize > thinEdge)
assert(base.window:GetWidth() == 105)
local function CheckDarkSwipe(cd)
    assert(cd.drawSwipe and not cd.drawEdge and not cd.drawBling, "Expected visible sweep without yellow edge")
    assert(cd.swipeColor == nil, "Native swipe tint was overwritten")
    local text = cd:GetCountdownFontString()
    assert(cd.hideNumbers == false and not cd:GetParent().timeText:IsShown(), "Expected just the native countdown")
    assert(text.font[3] == "OUTLINE" and table.concat(text.textColor, ",") == "1,1,1,1")

end
CheckDarkSwipe(button.cooldown)
base:ShowItemMenu(button, 13)
local menu = base.itemMenu
assert(#menu.buttons >= 3, "Fixture must create real popup buttons")
assert(menu:GetWidth() == 99, "List spacing or native padding lost")
assert(menu.buttons[1].timeText.font[2] == 17 and menu.buttons[1].normal.alpha == 0)
base:SetMenuBorder("none")
S.Refresh()
assert(menu.backdrop == nil and base.pinned.backdrop == nil)
assert(menu.buttons[1].flatBorder:IsShown() and base.window.backdrop)
-- The popup frame encloses each icon outline. Its outer corner should touch
-- the selected slot's outline even when the popup has a different UI scale.
local corners = {
    left = {"TOPRIGHT", "TOPLEFT"}, right = {"TOPLEFT", "TOPRIGHT"},
    up = {"BOTTOMLEFT", "TOPLEFT"}, down = {"TOPLEFT", "BOTTOMLEFT"},
}
local function CheckDock(anchor, side)
    local point, relative, relativePoint, x, y = menu:GetPoint()
    assert(relative == anchor.flatBorder and point == corners[side][1] and relativePoint == corners[side][2]
        and x == 0 and y == 0, "Borderless popup detached on " .. side)
    local _, _, _, inset, top = menu.buttons[1]:GetPoint()
    local _, _, _, leftEdge, topEdge = menu.buttons[1].flatBorder:GetPoint()
    assert(math.abs(inset + leftEdge) < 1e-8 and math.abs(top + topEdge) < 1e-8,
        "Popup bounds do not match the visible icon borders")
end
local second = base.slotButtons[14]
for side in pairs(corners) do
    TrinketMenuDB.menuSide = side
    base:ShowItemMenu(second, 14)
    CheckDock(second, side)
end
TrinketMenuDB.menuSide, TrinketMenuDB.menuFixed = "left", true
base:ShowItemMenu(second, 14)
TrinketMenuDB.listScale = 0.7
base:ApplyScale()
CheckDock(button, "left")
TrinketMenuDB.menuSide, TrinketMenuDB.menuFixed, TrinketMenuDB.listScale = nil, nil, 1
base:SetMenuBorder("thin")
local thinListEdge = menu.backdrop.edgeSize
base:SetMenuBorder("normal")
assert(menu.backdrop.edgeSize > thinListEdge and base.pinned.backdrop.edgeSize == menu.backdrop.edgeSize)
TrinketMenuDB.scale, TrinketMenuDB.listScale = 1.4, 0.7
base:ApplyScale()
local _, _, _, listEdge = menu.buttons[1].flatBorder:GetPoint()
local px = -listEdge * menu:GetEffectiveScale() * 1440 / 768
assert(math.abs(px - 1) < 1e-9, "List icon border is not one physical pixel")
local _, _, _, x = button.flatBorder:GetPoint()
assert(math.abs(-x * button:GetEffectiveScale() * 1440 / 768 - 1) < 1e-9)
shift = true
button:Run("OnEnter")
assert(not GameTooltip:IsShown(), "Shift bypassed disabled tooltips")
assert(menu:IsShown(), "Disabling tooltips broke hover menu")
TrinketMenuDB.hideTooltips = true
S.Set("hideTooltips", false)
button:Run("OnEnter")
assert(GameTooltip:IsShown(), "Tooltip toggle cannot restore tooltips")
S.Set("hideTooltips", true)
assert(not GameTooltip:IsShown(), "Visible tooltip was not hidden")
GameTooltip:SetOwner(frame(UIParent)); GameTooltip:Show()
assert(GameTooltip:IsShown(), "Plugin hid another addon's tooltip")
CheckDarkSwipe(menu.buttons[1].cooldown)
S.Set("showCooldownSweep", false)
assert(not button.cooldown.drawSwipe and not menu.buttons[1].cooldown.drawSwipe)
base:UpdateCooldowns()
assert(button.timeText.text ~= "" and not button.cooldown.drawEdge, "Countdown or animation setting lost")
S.Set("showCooldownSweep", true)
base:RefreshPinned()
CheckDarkSwipe(base.pinned.buttons[1].cooldown)
assert(base.pinned.buttons[1].timeText.font[2] == 17)
base:SetHideCooldownText(true)
assert(button.cooldown.hideNumbers and not button.timeText:IsShown(), "Hide numbers must hide both labels")
base:SetHideCooldownText(false)
CheckDarkSwipe(button.cooldown)
local width = base.window:GetWidth()
combat = true
S.Set("barGap", 20)
assert(base.window:GetWidth() == width and S.pending, "Combat layout not deferred")
base:ShowItemMenu(button, 13)
menu.buttons[1]:Run("OnEnter")
assert(not GameTooltip:IsShown(), "Combat popup showed disabled tooltip")
combat = false
S.events:Run("OnEvent", "PLAYER_REGEN_ENABLED")
assert(base.window:GetWidth() == 116 and not S.pending)
TrinketMenuDB.horizontal = false
base:ApplyLayout()
assert(base.window:GetHeight() == 116 and base.window:GetWidth() == 60)
TrinketMenuDB.showSlot14 = false
base:ApplyLayout()
assert(base.window:GetHeight() == 60, "Hidden slot still occupies space")
if mode ~= "standalone" then
    S.Set("useGlobalFont", true)
    assert(button.timeText.font[1] == globalFont)
    globalFont = "changed-global-font.ttf"
    for _, object in ipairs(objects) do object:Run("OnUpdate", 0.6) end
    assert(button.timeText.font[1] == globalFont, "Global font did not update")
    assert(EllesmereUI.plugin.modules[1].buildPage("Appearance", frame(UIParent), -10) > 0)
end
if S.OpenStandalone then
    S.OpenStandalone()
    S.Set("fontSize", 99)
    assert(S.Get("fontSize") == 32)
end
-- Use the original toggle method with an existing options window.
base.options = frame(UIParent)
base.options:SetWidth(500)
base.options.title = frame(base.options)
base.options.title:SetWidth(146)
function base.options.title:GetStringWidth() return self:GetWidth() end
function M:GetFontString() return self end
function M:GetUnboundedStringWidth() return self.text == "Extended settings" and 112 or 62 end
base.options.panelList = frame(base.options)
base:ToggleOptions()
base:OpenOptions()
local entry, count = nil, 0
for _, obj in ipairs(objects) do
    if obj.parent == base.options and obj.text == "Extended settings" then
        entry, count = obj, count + 1
    end
end
assert(count == 1, "Expected one settings button after reopening")
local point, parent, relative, x, y = entry:GetPoint()
assert(point == "TOPRIGHT" and parent == base.options and relative == "TOPRIGHT")
assert(x <= -34 and y - entry:GetHeight() > -36, "Button overlaps close control or tabs")
assert(500 + x - entry:GetWidth() >= 250 + 73 + 6, "Button overlaps the title")
base.options.title:SetWidth(190)
base:ToggleOptions()
base:OpenOptions()
assert(entry.text == "Extended" and 500 + x - entry:GetWidth() >= 250 + 95 + 6)
base.options.title:SetWidth(146)
base:ToggleOptions()
base:OpenOptions()
assert(entry.text == "Extended settings")
local toggle = assert(S.popupCheck, "Missing popup switch in native List settings")
base:ShowItemMenu(button, 13)
toggle:SetChecked(true)
toggle:Run("OnClick")
assert(not menu:IsShown(), "An open popup must close immediately")
for _, fighting in ipairs({false, true}) do
    combat = fighting
    button:Run("OnEnter")
    assert(not menu:IsShown(), "Hover reopened the disabled popup")
    button:Run("OnClick", "RightButton", false)
    assert(not menu:IsShown(), "Right click reopened the disabled popup")
end
combat = false
assert(base.pinned:IsShown() and button:IsShown())
toggle:SetChecked(false)
toggle:Run("OnClick")
button:Run("OnEnter")
assert(menu:IsShown(), "Enabling the popup should restore hover")
entry:Run("OnClick")
assert(not base.options:IsShown())
if S.OpenStandalone then
    assert(ForeverTrinketExtendedOptions:IsShown())
    local choices = {}
    for _, obj in ipairs(objects) do
        if obj.parent == ForeverTrinketExtendedOptions and obj.menuBuilder then
            obj.menuBuilder(obj, { CreateRadio = function(_, label, selected, choose, key)
                choices[key] = function() choose(key); assert(selected(key)) end
            end })
        end
    end
    choices.arial()
    assert(button.timeText.font[1] == "Fonts\\ARIALN.TTF")
    if S.fontProvider then choices.global(); assert(button.timeText.font[1] == globalFont) end
else
    assert(EllesmereUI.open)
end
for _, label in ipairs({button.cooldown:GetCountdownFontString(), button.hotkey, menu.buttons[1].rankText, base.pinned.buttons[1].slotText}) do
    assert(label.font[3] == "OUTLINE" and table.concat(label.textColor, ",") == "1,1,1,1")
end
-- Drive both equipped trinkets through a real ready transition in the base addon.
do
    local activeCooldown = GetInventoryItemCooldown
    local sounds, messages = 0, 0
    PlaySound = function() sounds = sounds + 1 end
    DEFAULT_CHAT_FRAME = { AddMessage = function() messages = messages + 1 end }
    local function FinishCooldowns()
        GetInventoryItemCooldown = activeCooldown
        base:UpdateCooldowns()
        GetInventoryItemCooldown = function() return 0, 0, 1 end
        base:UpdateCooldowns()
    end
    local function CheckVisuals(shown)
        assert(base.centerAlertFrame:IsShown() == shown, "Unexpected center ready icon")
        for _, slot in pairs(base.slotButtons) do
            assert(slot.flashTex:IsShown() == shown, "Unexpected equipped trinket flash")
        end
    end
    FinishCooldowns()
    CheckVisuals(true)
    combat = true
    S.Set("disableReadyGlow", true)
    CheckVisuals(false)
    FinishCooldowns()
    CheckVisuals(false)
    assert(sounds == 4 and messages == 4, "Hiding the glow changed ready notifications")
    combat = false
    S.Set("disableReadyGlow", false)
    FinishCooldowns()
    CheckVisuals(true)
    GetInventoryItemCooldown = activeCooldown
    DEFAULT_CHAT_FRAME, PlaySound = nil, nil
end
-- Enemy effects use a separate timer and the source rewrites its color every tick.
UnitExists = function() return false end
base.enemy.testUntil = GetTime() + 20
base.enemy.records.test = {{item = 101, start = GetTime(), effect = 17, cooldown = 240}}
base:UpdateEnemyIcons()
local enemyIcon = base.enemy.holders[1].icons[1]
assert(enemyIcon.time.text == "17" and table.concat(enemyIcon.time.textColor, ",") == "1,1,1,1")
assert(enemyIcon.cooldown.drawSwipe and enemyIcon.cooldown.drawEdge == false)
S.Reset()
assert(S.Get("fontSize") == 14 and S.Get("showCooldownSweep") == true)
assert(TrinketMenuDB.skin == "classic", "Plugin changed original skin preference")
assert(base.EquipByHand == equip and base.CheckAutoQueue == queue)
print("PASS: " .. mode .. ": real FTM creation, popup, pinned list, scale, fonts, tooltips, combat and unchanged swap logic")
