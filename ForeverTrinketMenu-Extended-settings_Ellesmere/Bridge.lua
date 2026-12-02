-- EllesmereUI limits plugin IDs to 40 characters.
local pluginID = "ForeverTrinketMenu_Extended"
local S = ForeverTrinketStyle
local E = EllesmereUI

S.fontProvider = function()
    return E.GetFontPath()
end

table.insert(S.fontOrder, 1, "global")
S.fontNames.global = "EllesmereUI global font"

local function Get(key) return function() return S.Get(key) end end
local function Set(key) return function(value) S.Set(key, value) end end

if E.RegisterPlugin then
    E.RegisterPlugin(pluginID, {
        label = "Trinket Menu",
        modules = {{
            key = "Appearance", title = "Trinket appearance",
            description = "Fonts, spacing and cooldown appearance. Icon borders stay one screen pixel wide.",
            pages = { "Appearance" },
            buildPage = function(_, parent, y)
                local W = E.Widgets
                local _, h
                _, h = W:Dropdown(parent, "Font", y, S.fontNames,
                    S.SelectedFont, S.SelectFont, S.fontOrder); y = y - h
                _, h = W:Slider(parent, "Font size", y, 6, 32, 1,
                    Get("fontSize"), Set("fontSize")); y = y - h
                _, h = W:Slider(parent, "Equipped trinket spacing", y, 2, 24, 1,
                    Get("barGap"), Set("barGap")); y = y - h
                _, h = W:Slider(parent, "Swap list spacing", y, 2, 24, 1,
                    Get("listGap"), Set("listGap")); y = y - h
                _, h = W:Toggle(parent, "Disable trinket swap popup", y,
                    Get("disablePopup"), Set("disablePopup"),
                    "Keep the trinket swap list closed on hover and right-click."); y = y - h
                _, h = W:Toggle(parent, "Disable item tooltips", y,
                    Get("hideTooltips"), Set("hideTooltips"),
                    "Also disables Shift-hover tooltips and the trinket hold badge tooltip."); y = y - h
                _, h = W:Toggle(parent, "Show cooldown sweep", y,
                    Get("showCooldownSweep"), Set("showCooldownSweep"),
                    "Countdown numbers keep working. Changes made in combat apply after combat."); y = y - h
                _, h = W:Toggle(parent, "Disable cooldown-ready glow", y,
                    Get("disableReadyGlow"), Set("disableReadyGlow"),
                    "Hide the center icon and equipped trinket flash when a cooldown ends."); y = y - h
                _, h = W:WideButton(parent, "Original addon settings", y, function()
                    if E.Hide then E:Hide() end
                    ForeverTrinketMenuEventFrame:OpenOptions()
                end); y = y - h
                return math.abs(y)
            end,
            onReset = S.Reset,
        }},
    })
end

function S.OpenEllesmere()
    if E.OpenPlugin then return E.OpenPlugin(pluginID, "Appearance") end
end

function S.SettingsChanged()
    local key = E.GetPluginModuleKey and E.GetPluginModuleKey(pluginID, "Appearance")
    if key and E.InvalidateModulePageCache then E:InvalidateModulePageCache(key) end
end

-- EUI has no public font-change subscription. Read its public resolver twice
-- per second and repaint only when the resolved face changes.
local watcher = CreateFrame("Frame")
local elapsed, previousPath = 0
watcher:SetScript("OnUpdate", function(_, dt)
    elapsed = elapsed + dt
    if elapsed < 0.5 or not S.ready then return end
    elapsed = 0
    local path = S.Font()
    if path ~= previousPath then
        previousPath = path
        S.Refresh()
    end
end)
