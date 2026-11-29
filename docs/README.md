# Pepsi 560 documentation

Complete API for the 560x300 rework of Pepsi's UI library. Every control, every option key, every method, the layout numbers, the bounds rules and the steps to add a new control.

The library is one file, `Pepsi.lua`. It builds a ScreenGui from Frames, TextLabels, TextButtons and TextBoxes. No images, no Drawing API, no external asset.

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/cenobium/pepsi-rework/main/Pepsi.lua"))()
```

`loadstring` runs the file and the file returns the library table. There is no `:init()` step: the first `CreateWindow` builds the ScreenGui, the cursor, the input hooks and the notification layer.

## Layout numbers

All of these live in `Library.metrics` and are read at build time.

```lua
Library.metrics = {
    width = 560,     -- window width
    height = 300,    -- window height
    title = 24,      -- title bar height
    rail = 90,       -- left tab rail width
    pad = 6,         -- inner padding
    gap = 6,         -- gap between the two section columns
    column = 228,    -- one column width
    row = 20,        -- default control row height
    rowgap = 2,      -- vertical gap between rows
    header = 18,     -- section header height
    scroll = 6,      -- gap between stacked sections
    popup = 150,     -- maximum popup height
    rowin = 12,      -- toggle box size
}
```

Derived sizes:

```lua
body      = 558 x 298      -- window minus 1px border
title bar = 558 x 24
rail      = 89  x 274
content   = 468 x 274      -- 560 - 90 - 2, 300 - 24 - 2
column    = 228 x 270      -- content column, clipped, vertical scroll
left x    = 6
right x   = 240            -- pad + column + gap
```

```lua
6 + 228 + 6 + 228 + 6 = 474   -- pad, column, gap, column, right margin
```

## Load and window

```lua
local Library = loadstring(game:HttpGet(".../Pepsi.lua"))()

local Window = Library:CreateWindow({
    Name = "My UI",
    Themeable = {
        Info = "shown in the designer tab",
        Credit = true,
    },
})
```

`CreateWindow` options:

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Name` | string | `"Pepsi"` | title bar text |
| `Themeable` | table | nil | designer info block |
| `Themeable.Info` | string | `"560 x 300"` | extra designer line |
| `Themeable.Credit` | boolean | true | show the credit line |

Window fields:

```lua
Window.Name         -- title
Window.Width        -- 560
Window.Height       -- 300
Window.Position     -- Vector2, clamped
Window.Visible      -- boolean
Window.Tabs         -- array of tabs
Window.ActiveTab    -- current tab
Window.Sections     -- every section of every tab
Window.Gui          -- ScreenGui
Window.Main         -- root frame, 560x300
Window.Body         -- inner frame, 558x298
Window.TitleBar     -- drag handle
Window.Rail         -- tab column
Window.Content      -- tab page holder
Window.Overlay      -- popup layer, clipped to the window
Window.TabSlider    -- 2px accent under the active tab
Window.Flags        -- same table as Library.flags
```

Window methods:

```lua
Window:SetPosition(x, y)        -- clamps into the viewport, returns x, y
Window:Show()
Window:Hide()
Window:Visibility(state)        -- nil reads, boolean writes
Window:Toggle(state)            -- nil flips
Window:GoHome()                 -- selects the first tab
Window:MoveTabSlider(tab)       -- reposition the accent bar
Window:UpdateAll()              -- relayout every section
Window:CreateTab({ Name = "..", Image = nil })
Window:OpenPanel(anchor, width, height)  -- bounded popup, returns a panel
Window:ClosePanel()                      -- closes the open popup
Window:CreateDesigner({ Info = "..", Credit = true, Background = nil })
```

## Bounds

Four rules are enforced by the library, not by the script using it.

1. Window drag is clamped to the viewport. `SetPosition` floors and clamps to `0 .. viewport - size`. On a viewport smaller than the window the limit is `0`, so the window sits at the top left instead of going off screen.
2. The window is centered on creation with the same clamp, so a 560x300 window on a 800x600 viewport starts at `(120, 150)`.
3. Columns clip. Each column is a `ScrollingFrame` with `ClipsDescendants = true` and a computed `CanvasSize`, so a section taller than 270 scrolls inside the column instead of growing the window.
4. Popups are clamped. `Window:OpenPanel` measures the anchor row, flips the panel above the row when it does not fit below, then clamps `x` and `y` into `2 .. window - size - 2`. Every dropdown, colorpicker, search result and prompt therefore stays inside the 560x300 frame.

```lua
-- verification without the engine, see tests/run.lua
Window:SetPosition(9999, 9999)
assert(Window.Position.X == 1920 - 560)
assert(Window.Position.Y == 1080 - 300)
```

## Tabs

```lua
local Tab = Window:CreateTab({ Name = "Main", Image = nil })
```

| Key | Type | Default |
| --- | --- | --- |
| `Name` | string | `"Tab N"` |
| `Image` | string or number | nil, reserved |

Tab fields and methods:

```lua
Tab.Name
Tab.Index
Tab.Button      -- rail button
Tab.Label       -- rail text
Tab.Page        -- 468x274 frame holding both columns
Tab.Columns     -- { Left = column, Right = column }
Tab.Sections
Tab:Select()
Tab:UpdateAll()
Tab:CreateSection({ Name = "General", Side = "Left" })
```

The first tab is selected on creation. `Side` accepts `"Left"`, `"Right"`, `"left"`, `"right"` or nil (left).

## Sections

```lua
local Section = Tab:CreateSection({ Name = "Farming", Side = "Left" })
```

Sections stack inside their column in creation order. A section is an 18px header plus its rows, with 6px between sections. The header text is `Section.Name`.

```lua
Section.Name
Section.Side
Section.Width        -- 228
Section.Cursor       -- current row offset
Section.Rows         -- row count
Section.Frame        -- section frame
Section.Content      -- row holder
Section.Headline     -- header TextLabel
Section:Row(height)  -- internal row allocator
Section:Update()     -- relayout column and canvas
Section:UpdateAll()
Section:SetName(text)
```

## Cross cutting behavior

Every control accepts these keys unless its table says otherwise.

| Key | Type | Meaning |
| --- | --- | --- |
| `Name` | string | label text |
| `Flag` | string | writes the value into `Library.flags[Flag]` and `Library.elements[Flag]` |
| `Callback` | function | `(newValue, oldValue)` after a change |
| `AllowDuplicateCalls` | boolean | default true, false skips the callback when the value did not move |
| `Location` + `LocationFlag` | table + string | mirror the value into your own table |
| `UnloadValue` + `UnloadFunc` | any + function | applied by `Library:unload()` |

Flags are the state bus:

```lua
Library.flags.my_toggle          -- live value
Library.elements.my_toggle       -- control object
Library.flags.my_toggle = false  -- writing the raw table skips the control
Library.elements.my_toggle:Set(false)  -- writes the control and the flag
```

`Set` fires the callback, `RawSet` does not. `Get`/`Update` read, `Reset` restores the default.

## Controls

### AddLabel

```lua
local Label = Section:AddLabel({
    Text = "Session",
    Flag = "session_label",
})

Label:Set("Session 2")
Label:RawSet("Session 3")
Label:Get()          -- current text, Update is an alias
Label:Reset()        -- back to the default text
```

| Key | Type |
| --- | --- |
| `Text` / `Value` / `Name` | string |

Row height 20.

### AddToggle

```lua
local Toggle = Section:AddToggle({
    Name = "Aim",
    Flag = "aim",
    Value = false,
    Locked = false,
    Keybind = {
        Value = Enum.KeyCode.F,
        Flag = "aim_key",
        Mode = "Toggle",
        DynamicTime = 0.65,
        KeyNames = { [Enum.KeyCode.F] = "F" },
    },
    Callback = function(state, old) end,
    Condition = function(state, old) return true end,
})
```

| Key | Type | Default |
| --- | --- | --- |
| `Name` | string | required |
| `Value` / `Enabled` | boolean | false |
| `Flag` | string | nil |
| `Locked` | boolean | false |
| `Condition` | function | nil, return false to block |
| `Keybind` / `Key` / `KeyBind` | table, keycode or false | nil |

`Keybind` is only drawn when the key is present. It adds a 46x12 key button left of the checkbox.

```lua
Toggle:Get()
Toggle:Set(true)          -- blocked while Locked or while Condition returns false
Toggle:RawSet(true)       -- writes without the callback, ignores Locked
Toggle:Reset()
Toggle:Lock()
Toggle:Unlock()
Toggle:SetLocked(true)
Toggle:SetCondition(fn)
Toggle.Keybind:Get()      -- keycode
Toggle.Keybind:Set(Enum.KeyCode.G)
```

Row height 20, checkbox 12x12 at the right edge.

### AddButton

```lua
local Button = Section:AddButton({
    Name = "Rejoin",
    Locked = false,
    Callback = function(presses) end,
    Condition = function(presses) return true end,
})

Button:Press()
Button:RawPress()         -- callback only, no press count
Button:Get()              -- callback, pressCount
Button:SetText("Leave")
Button:SetCallback(fn)
Button:Lock()
Button:Unlock()
Button:SetLocked(true)
Button:SetCondition(fn)
Button:Reset()            -- press count to 0
```

Row height 20, button 212x16 with a 2px inset.

### AddTextbox

```lua
local Box = Section:AddTextbox({
    Name = "Amount",
    Value = 5,
    Type = "number",
    Min = 0,
    Max = 100,
    Decimals = 2,
    Placeholder = "amount",
    Hex = false,
    Binary = false,
    Base = 10,
    Flag = "amount",
    Callback = function(value, old) end,
})
```

| Key | Type | Default |
| --- | --- | --- |
| `Name` | string | required |
| `Value` | string or number | `""` |
| `Type` | `"number"` or nil | nil, free text |
| `Min` / `Max` | number | nil |
| `Decimals` / `Precision` / `Precise` | number | nil |
| `Hex` / `Binary` | boolean | false |
| `Base` | number | 10 |
| `Placeholder` | string | `Name` |
| `Rich` / `RichText` / `RichTextBox` | boolean | false |
| `Lines` / `MultiLine` | boolean | false |
| `Scaled` / `TextScaled` | boolean | false |
| `Font` / `TextFont` | Enum.Font | Gotham |
| `PreFormat` / `PostFormat` | function | nil |
| `CustomProperties` | table | nil, raw instance properties |

```lua
Box:Get()
Box:Set("42")    -- number mode parses, clamps and rounds
Box:RawSet("42")
Box:Reset()
```

Row height 22, the box is 212x18 and the name sits in the placeholder.

### AddKeybind

```lua
local Bind = Section:AddKeybind({
    Name = "Menu key",
    Value = Enum.KeyCode.K,
    Flag = "menu_key",
    KeyNames = { [Enum.KeyCode.K] = "K" },
    Pressed = function(input, processed) end,
    Callback = function(newKey, oldKey) end,
})

Bind:Get()
Bind:Set(Enum.KeyCode.L)
Bind:RawSet(Enum.KeyCode.L)
Bind:StartListening()   -- next key press is captured
Bind:StopListening()
Bind:IsListening()
Bind:Reset()
```

Row height 20. Clicking the key button starts listening; the next keyboard input sets the value and stops listening.

### AddSlider

```lua
local Slider = Section:AddSlider({
    Name = "FOV",
    Flag = "fov",
    Min = 10,
    Max = 400,
    Value = 120,
    Decimals = 0,
    Format = function(value) return value .. " fov" end,
    Textbox = true,
    IllegalInput = false,
    Callback = function(value, old) end,
})
```

| Key | Type | Default |
| --- | --- | --- |
| `Min` / `Max` | number | 0 / 100 |
| `Value` | number | `Min` |
| `Decimals` / `Precision` / `Precise` | number | nil |
| `Format` | string pattern or function | nil |
| `Textbox` / `InputBox` / `CustomInput` | boolean or table | false |
| `IllegalInput` | boolean | false |

```lua
Slider:Get()
Slider:Set(55.5)        -- clamped to Min/Max, rounded to Decimals
Slider:RawSet(55.5)
Slider:SetConstraints(0, 50)
Slider:SetMin(5)
Slider:SetMax(60)
Slider:Reset()
Slider.Slide(input)     -- drive it from your own input object
```

Row height 24: 14px label line, 4px track with a 6x10 knob, optional 44x14 value box.

### AddDropdown

```lua
local Dropdown = Section:AddDropdown({
    Name = "Mode",
    Flag = "mode",
    List = { "alpha", "beta", "gamma" },
    Value = "alpha",
    Sort = true,
    Filter = nil,
    Method = nil,
    Multi = false,
    BlankValue = "None",
    Search = true,
    ScrollUpButton = Enum.KeyCode.Up,
    ScrollDownButton = Enum.KeyCode.Down,
    ScrollButtonRate = 5,
    ItemAdded = function(item, items) end,
    ItemRemoved = function(item, items) end,
    ItemChanged = function(item, selected, items) end,
    ItemsCleared = function(items, previous) end,
    Callback = function(value, old) end,
})
```

`List` accepts an array table, an `Enum`, an Instance or a function returning any of those. `Filter` is a string match, a predicate or a table of terms with `filter[0] = true` to invert. `Method` selects the Instance method, as a string, a function or `{ "GetDescendants", arg1, arg2 }`.

`Multi` turns the value into an array. The popup stays open while items are toggled.

```lua
Dropdown:Get()                          -- value or array in multi mode
Dropdown:Set("beta")
Dropdown:RawSet("beta")
Dropdown:Open()                         -- popup, clamped inside the window
Dropdown:Close()
Dropdown:UpdateList({ "one", "two" }, true)
Dropdown:Validate("alpha")              -- fallback when the value left the list
Dropdown.Items                          -- resolved list
Dropdown.Selected                       -- set of selected values, multi mode
Dropdown:Reset()
```

Row height 20. The popup is 212 wide, 16 per item, capped at 150 and flipped above the row when it does not fit below.

### AddSearchBox

```lua
local Search = Section:AddSearchBox({
    Name = "Find player",
    Flag = "find_player",
    List = { "alpha", "bravo" },
    Value = "alpha",
    Placeholder = "name",
    Filter = nil,
    Method = nil,
    Sort = true,
    Callback = function(value, old) end,
})

Search:Get()
Search:Set("bravo")
Search:RawSet("bravo")
Search:UpdateList({ "a", "b" }, true)
Search:Validate("alpha")
Search:Reset()
```

Row height 22, 212x18 text field. Typing filters the list; the first eight matches show in a clamped popup. Enter picks the first match.

### AddColorpicker

```lua
local Picker = Section:AddColorpicker({
    Name = "Accent",
    Flag = "accent",
    Value = Color3.fromRGB(255, 39, 39),   -- or "ff2727", "rainbow", "random"
    Rainbow = false,
    Random = false,
    Callback = function(color, old) end,
})

Picker:Get()                -- Color3
Picker:Set(Color3.new(0, 1, 0))
Picker:Set("#00ff00")
Picker:RawSet(color)
Picker:SetRainbow(true)
Picker:StartRainbow()
Picker:StopRainbow()
Picker:Open()
Picker:Reset()
```

Row height 20 with an 18x12 swatch. The popup is 208x128: 120x92 saturation/value square, 14x92 hue bar, 48x30 preview, hex field, rainbow toggle. Every position is computed from `AbsolutePosition` and `AbsoluteSize`, so it tracks scrolling and never leaves the window.

### AddPersistence

```lua
local Store = Section:AddPersistence({
    Name = "Config",
    Value = "default",
    Flag = "persist",
    Workspace = "Configs",
    Suffix = "Mods",
    Callback = function(name, old) end,
})

Store:Get()
Store:Set("other")
Store:SaveFile("other")
Store:LoadFile("other")
Store:LoadJSON(json)
Store:LoadFileRaw("other")
Store:LoadJSONRaw(json)
Store:GetJSON(function(json) end)
Store:Reset()
```

Row height 20: name, 56x16 file field, and `save`, `load`, `del` buttons. Files land in `Pepsi Lib/Configs/<name>.json`.

## Library object

```lua
Library.Version                                   -- "1.0.0"
Library.WorkspaceName                             -- "Pepsi Lib"
Library.Width, Library.Height                     -- 560, 300
Library.flags, Library.Flags                      -- flag table
Library.elements                                  -- flag to control
Library.registry                                  -- every control, creation order
Library.colors                                    -- theme table
Library.defaultColors                             -- theme snapshot for reset
Library.metrics                                   -- layout numbers
Library.configuration                             -- toggled, hideKeybind, easing
Library.subs, Library.Subs                        -- helpers
Library.windows                                   -- created windows
Library.designer                                  -- designer when created
Library.unloaded
```

Methods:

```lua
Library:CreateWindow(options)                     -- Window
Library:Notify({ Title = "", Text = "", Duration = 3 })  -- notification
Library:Prompt({ Title = "", Options = {}, Multi = false, Callback = function(value, index) end })
Library:GetFlags()                                -- serializable flag table
Library:ApplyFlags(flags)
Library:GetJSON(callback)                         -- string, true copies to clipboard
Library:SaveFile(name, folder, suffix)            -- path
Library:LoadFile(name, folder, suffix)            -- boolean
Library:LoadFileRaw(name, folder, suffix)
Library:LoadJSON(text)                            -- boolean, fires no callbacks
Library:LoadJSONRaw(text)
Library:DeleteFile(name, folder)
Library:ListFiles(folder)
Library:ResetAll()                                -- every control back to default
Library:unload()                                  -- alias Library:Unload()
Library:IsGuiValid()
Library:SetOpen(state)
Library:IsOpen()
Library:init()                                    -- Input() + self
Library:Input()                                   -- keybind dispatcher, idempotent
Library:SetColor(instance, property, themeKey, shade)
Library:Solid(props, parent, themeKey, shade)     -- borderless themed Frame
```

`Library:unload()` disconnects every tracked signal, destroys every tracked object and the ScreenGui, clears the tables and sets `unloaded`. `Library.subs.Wait(t)` returns false after that, so `while Library.subs.Wait() do ... end` loops stop with the UI.

## Notifications

```lua
local note = Library:Notify({
    Title = "Config",
    Text = "saved",
    Duration = 4,
})

note:SetText("saved to disk")
note:AddTime(2)
note:Hide()
note:Show()
note:SetVisible(true)
note:Remove()
```

Notifications live in their own ScreenGui, 220x40, stacked bottom right, independent of the window visibility.

## Prompts

```lua
local prompt = Library:Prompt({
    Title = "Pick a target",
    Options = { "alpha", "bravo", "charlie" },
    Multi = false,
    Callback = function(value, index) end,
})

prompt:Close()
prompt:PressAll()
prompt:ReOrder(function(a, b) return a < b end)
```

300x210 centered dialog with a search field, a 128px scrolling list and its own click catcher. Bounded to the viewport.

## Theme

`Library.colors` holds every color. Assign a key, then call `Library.subs.updatecolors(tweenTime)`.

| Key | Used by |
| --- | --- |
| `main` | accent bar, checkbox fill, slider fill, active tab text |
| `background` | window fill |
| `outerBorder` | window border |
| `innerBorder` | section top line, scrollbar |
| `topGradient` | title bar |
| `bottomGradient` | tab rail |
| `sectionBackground` | section, popup and notification body |
| `section` | section header text, title text |
| `elementText` | control text |
| `otherElementText` | values, hints |
| `elementBorder` | row borders, checkbox border, slider track |
| `selectedOption` | selected dropdown row, active tab button |
| `unselectedOption` | buttons, inputs, inactive rows |
| `tabText` | inactive tab text |
| `hoveredOptionTop`, `unhoveredOptionTop` | option gradients, reserved |
| `hoveredOptionBottom`, `unhoveredOptionBottom` | option gradients, reserved |
| `shadow` | reserved |

```lua
Library.colors.main = Color3.fromRGB(0, 170, 255)
Library.subs.updatecolors(0.2)
```

The designer tab exposes one colorpicker per key. `Library:ResetAll()` resets controls, not colors; `Library.defaultColors` is the snapshot the designer's reset button restores.

## Config format

```json
{
    "Version": "1.0.0",
    "Flags": {
        "aim": true,
        "fov": 120,
        "menu_key": "Enum.K",
        "accent": "#00ff00"
    }
}
```

Keycodes are written as `Enum.<Name>`, colors as `#rrggbb`, everything else as JSON. `Library:LoadJSON` decodes and calls each control's `RawSet`, so loading a config never fires user callbacks.

## Adding a control

A control is a row plus a flag binding. This is the whole pattern, using the same helpers the shipped controls use.

```lua
function Section:AddStepper(options)
    options = options or {}
    local library = self.Library
    local name = tostring(options.Name or "Stepper")
    local step = tonumber(options.Step or 1) or 1
    local min = tonumber(options.Min or 0)
    local max = tonumber(options.Max or 100)
    local value = clamp(tonumber(options.Value or min) or min, min, max)

    local row = self:Row(m.row)                      -- allocates and relayouts

    local label = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 0),
        Size = UDim2.fromOffset(self.Width - 60, m.row),
        Font = Enum.Font.Gotham,
        Text = name,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    }, row)
    library:SetColor(label, "TextColor3", "elementText")

    local minus = new("TextButton", {
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(self.Width - 48, 2),
        Size = UDim2.fromOffset(18, m.row - 4),
        Text = "-",
        TextSize = 10,
        Parent = row,
    }, row)
    local plus = new("TextButton", {
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(self.Width - 28, 2),
        Size = UDim2.fromOffset(18, m.row - 4),
        Text = "+",
        TextSize = 10,
        Parent = row,
    }, row)

    local element = {
        Options = options,
        Type = "Stepper",
        Name = name,
        Default = value,
        Parent = self,
        Instance = row,
    }

    function element:Get()
        return value
    end

    function element:RawSet(newValue)
        local old = value
        value = clamp(tonumber(newValue) or old, min, max)
        if options.Flag then
            library.flags[options.Flag] = value
        end
        writeLocation(options, value)
        return value, old
    end

    function element:Set(newValue, skipCallback)
        local old = value
        self:RawSet(newValue)
        if not skipCallback then
            fireCallback(self, options.Callback, value, old)
        end
        return value
    end

    element.Update = element.Get
    function element:Reset()
        return self:Set(self.Default, true)
    end

    connect(minus.MouseButton1Click, function()
        element:Set(value - step)
    end)
    connect(plus.MouseButton1Click, function()
        element:Set(value + step)
    end)

    registerElement(library, element, options.Flag)
    return element
end
```

Rules that keep it consistent:

- `Row(height)` allocates space and updates the column canvas. Never place controls with absolute window coordinates.
- `library:SetColor(instance, property, key, shade)` registers the instance for theme updates. Assigning a color directly skips theming.
- `registerElement` binds everything: `Flag` to `library.flags` and `library.elements`, and appends to `library.registry` so `ResetAll` sees it.
- `fireCallback` is `pcall`-wrapped and honors `AllowDuplicateCalls`.
- `RawSet` writes state and the flag, never the callback.
- Popups go through `window:OpenPanel(anchor, width, height)` so they flip and clamp inside the window.
- Document new options in this file and add one check to `tests/run.lua`.

## Test sandbox

`tests/sandbox.lua` implements the Roblox surface the library touches: `Instance`, `UDim2`, `Vector2`, `Color3`, `Enum`, `game:GetService`, signals, `task`. `tests/run.lua` builds a full UI, drives every control, checks the bounds, the config round trip and the unload path.

```bash
lua5.4 tests/run.lua       # 110 checks, 0 failures
lua5.4 tests/example.lua   # loads Example.lua, 5 tabs, 46 elements
```

Expected output:

```text
checks 112, failures 0
example ok: tabs 5, sections 10, elements 46
```

The sandbox is a plain Lua 5.4 host, so nothing in `Pepsi.lua` may use Luau-only syntax (`+=`, `continue`, `::types::`). Adding a control in the same portable style keeps the suite runnable.

## Provenance and assets

Original: Pepsi's UI Library v0.36 by ThisIsPepsi and Unidentified, `Eazvy/UILibs`, `Librarys/Pepsi`. The repository ships an example and a preview only; the library itself was distributed as Roblox model `7657867786`, which the CDN serves only to an authenticated session.

Assets referenced by the original source and replaced here with native frames:

| Asset | Original role |
| --- | --- |
| `rbxassetid://7483871523` | default window image |
| `rbxassetid://2454009026` | tab and title artwork |
| `rbxassetid://5492252477` | notification artwork |
| `rbxassetid://71659683` | textbox artwork |
| `rbxassetid://3570695787` | colorpicker artwork |
| `rbxassetid://4155801252` | colorpicker square |
| `rbxassetid://4427304036` | designer artwork |
| `rbxassetid://7484765651` | designer background |
| `rbxassetid://7484772919` | designer background |
| `rbxassetid://9064270627` | library logo |

`assets/preview.png` is the upstream preview, mirrored. The rework needs no image to run; `Designer:SetBackground(asset, transparency, visible)` accepts any `rbxassetid` or `http` image when you want one.
