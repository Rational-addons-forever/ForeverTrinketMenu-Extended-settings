# Forever Trinket Menu - Extended Settings

Appearance settings for Forever Trinket Menu on WoW Forever. Choose the standalone settings panel or the EllesmereUI integration. Both plugins share your settings and use Forever Trinket Menu for item swaps, cooldowns and queues.

## Install

1. Install and enable **Forever Trinket Menu**. The plugins were tested against version 1.8.23 on interface 16001.
2. Extract the two folders from the addon ZIP into `Interface/AddOns`.
3. Enable **Forever Trinket Menu - Extended Settings** for the standalone panel, **Forever Trinket Menu - Extended Settings (EllesmereUI)** for the EllesmereUI page, or both. The EllesmereUI plugin requires EllesmereUI.
4. Reload the UI. Open the original Trinket Menu settings and click **Extended settings**. If both plugins are enabled, this button opens the standalone panel. The EllesmereUI page is also available under **Trinket Menu**.

When upgrading from 1.2.3 or earlier, remove the old plugin folders
`ForeverTrinketMenu_Extended` and `ForeverTrinketMenu_Ellesmere`.
Keep `ForeverTrinketMenu` enabled. It stores your existing preferences.

## Appearance

- Choose a font from the dropdown and set its size from 6 to 32. Labels are white with a black outline.
- Expressway is available from an installed copy of EllesmereUI or Details. Standalone installations without either use Friz Quadrata by default. The EllesmereUI plugin can also follow your global font.
- Adjust equipped trinket spacing and swap list spacing independently. Each icon has a one-screen-pixel black border.
- Check **Disable cooldown-ready glow** to hide the center icon and equipped trinket flash when a cooldown ends. The original addon still controls the ready sound and chat message.
- Toggle item tooltips and the dark cooldown sweep. The sweep uses the game’s default swipe texture and tint with the yellow edge disabled. WoW formats the countdown on equipped trinkets and list items. Cooldown numbers remain available with the sweep hidden.

To keep the swap popup closed on hover and right-click, check **Disable trinket swap popup**
in the original addon's **List** tab or either extended settings panel.
The equipped trinkets and any separately pinned list remain available.

## Development

Both folders ship the same `Core.lua`. After editing the shared code, copy it into the other folder.
Run the source-backed test with LuaJIT and a local copy of the original addon:

```sh
luajit tests/forever-trinket-style-test.lua '/path/to/Interface/AddOns' standalone
```

Supported test modes are `standalone`, `eui`, `both`, and `reverse`. The optional third argument selects a simulated Expressway provider: `EllesmereUI`, `Details`, or `none`.
