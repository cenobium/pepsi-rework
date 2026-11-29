# Pepsi 560

Rework of Pepsi's UI library for Roblox, rebuilt at 560x300 with bounded dragging, clipped scrolling columns and clamped popups.

![preview](assets/preview.png)

## Files

| File | Content |
| --- | --- |
| `Pepsi.lua` | the library, one file |
| `Example.lua` | showcase using every control |
| `docs/README.md` | full API, layout numbers, bounds rules, how to add a control |
| `tests/` | Lua 5.4 sandbox that loads the library and drives every control |
| `assets/preview.png` | upstream preview, mirrored |

## Load

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/cenobium/pepsi-rework/main/Pepsi.lua"))()

local Window = Library:CreateWindow({ Name = "My UI" })
local Main = Window:CreateTab({ Name = "Main" })
local General = Main:CreateSection({ Name = "General", Side = "Left" })

General:AddToggle({ Name = "Aim", Flag = "aim", Value = true })
General:AddSlider({ Name = "FOV", Flag = "fov", Min = 10, Max = 400, Value = 120 })
General:AddDropdown({ Name = "Mode", Flag = "mode", List = { "legit", "rage" }, Value = "legit" })
General:AddButton({ Name = "Save", Callback = function() Library:SaveFile("default") end })

Window:CreateDesigner()
```

## Run the showcase

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/cenobium/pepsi-rework/main/Example.lua"))()
```

## Size and bounds

```text
window      560 x 300
title bar    24
tab rail     90
column      228 x 270, two columns, 6 gap
row          20 with 2 gap
```

- Drag clamps to the viewport, including viewports smaller than the window.
- Columns clip and scroll instead of resizing the window.
- Dropdown, colorpicker, search and prompt panels flip and clamp inside the 560x300 frame.

## Test

The library has no engine dependency at parse time, so a plain Lua 5.4 host runs it against stubs.

```bash
lua5.4 tests/run.lua
lua5.4 tests/example.lua
```

```text
checks 112, failures 0
example ok: tabs 5, sections 10, elements 46
```

## Original

Pepsi's UI Library v0.36 by ThisIsPepsi and Unidentified, from `Eazvy/UILibs`, `Librarys/Pepsi`. The upstream folder holds only an example and a preview; the source was distributed as Roblox model `7657867786`, which the CDN serves only with an authenticated session. This rework is a clean rewrite of the documented API, not a copy of that model.

## License

MIT, see `LICENSE`.
