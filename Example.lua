local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/cenobium/pepsi-rework/main/Pepsi.lua"))()

local Window = Library:CreateWindow({
    Name = "Pepsi 560",
    Themeable = {
        Info = "560 x 300",
        Credit = true,
    },
})

local Player = game:GetService("Players").LocalPlayer

local Main = Window:CreateTab({ Name = "Main" })
local Combat = Window:CreateTab({ Name = "Combat" })
local Visual = Window:CreateTab({ Name = "Visual" })
local Config = Window:CreateTab({ Name = "Config" })

local Farm = Main:CreateSection({ Name = "Farming", Side = "Left" })
local Status = Main:CreateSection({ Name = "Status", Side = "Right" })
local Aim = Combat:CreateSection({ Name = "Aim", Side = "Left" })
local Trigger = Combat:CreateSection({ Name = "Trigger", Side = "Right" })
local Colors = Visual:CreateSection({ Name = "Colors", Side = "Left" })
local Files = Config:CreateSection({ Name = "Files", Side = "Right" })
local Prefs = Config:CreateSection({ Name = "Preferences", Side = "Left" })

local Grind = Farm:AddToggle({
    Name = "Auto grind",
    Flag = "auto_grind",
    Value = true,
    Callback = function(state)
        Library:Notify({ Title = "Grind", Text = state and "started" or "stopped" })
    end,
})

Farm:AddToggle({
    Name = "Collect coins",
    Flag = "collect_coins",
    Value = false,
    Keybind = { Value = Enum.KeyCode.C, Flag = "collect_key" },
})

Farm:AddSlider({
    Name = "Walk speed",
    Flag = "walk_speed",
    Min = 16,
    Max = 200,
    Value = 32,
    Textbox = true,
    Format = function(value)
        return string.format("%d sp", value)
    end,
})

Farm:AddDropdown({
    Name = "Route",
    Flag = "route",
    List = { "loop", "sweep", "spiral" },
    Value = "loop",
})

Status:AddLabel({ Text = "Session", Flag = "session_label" })
Status:AddLabel({ Text = "Player: " .. tostring(Player) })
Status:AddButton({
    Name = "Rejoin",
    Callback = function()
        Library:Notify({ Title = "Rejoin", Text = "queued" })
    end,
})

Aim:AddSlider({
    Name = "FOV",
    Flag = "fov",
    Min = 10,
    Max = 400,
    Value = 120,
    Decimals = 0,
})

Aim:AddDropdown({
    Name = "Hit part",
    Flag = "hit_part",
    List = { "Head", "Torso", "Nearest" },
    Value = "Head",
})

Aim:AddKeybind({
    Name = "Aim key",
    Flag = "aim_key",
    Value = Enum.KeyCode.Q,
})

Trigger:AddToggle({
    Name = "Auto trigger",
    Flag = "auto_trigger",
    Keybind = { Value = Enum.KeyCode.E, Flag = "trigger_key" },
})

Trigger:AddSlider({
    Name = "Delay",
    Flag = "trigger_delay",
    Min = 0,
    Max = 1,
    Value = 0.12,
    Decimals = 2,
})

Trigger:AddColorpicker({
    Name = "Highlight",
    Flag = "highlight",
    Value = "ff2727",
})

Colors:AddColorpicker({
    Name = "Accent",
    Flag = "accent",
    Value = Library.colors.main,
    Callback = function(color)
        Library.colors.main = color
        Library.subs.updatecolors(0.1)
    end,
})

Colors:AddColorpicker({
    Name = "Enemy fill",
    Flag = "enemy_fill",
    Value = "rainbow",
})

Colors:AddToggle({
    Name = "Rainbow accent",
    Flag = "rainbow_accent",
})

Visual:CreateSection({ Name = "Filter", Side = "Right" }):AddSearchBox({
    Name = "Find player",
    Flag = "find_player",
    List = { "alpha", "bravo", "charlie", "delta" },
    Placeholder = "name",
})

Prefs:AddTextbox({
    Name = "Config name",
    Flag = "config_name",
    Value = "default",
    Placeholder = "default",
})

Prefs:AddButton({
    Name = "Save config",
    Callback = function()
        Library:SaveFile(Library.flags.config_name or "default")
        Library:Notify({ Title = "Config", Text = "saved" })
    end,
})

Prefs:AddButton({
    Name = "Load config",
    Callback = function()
        Library:LoadFile(Library.flags.config_name or "default")
        Library:Notify({ Title = "Config", Text = "loaded" })
    end,
})

Prefs:AddButton({
    Name = "Reset all",
    Callback = function()
        Library:ResetAll()
    end,
})

Files:AddPersistence({
    Name = "Quick",
    Flag = "quick_file",
    Value = "quick",
})

Files:AddButton({
    Name = "Unload",
    Callback = function()
        Library:unload()
    end,
})

Window:CreateDesigner({ Info = "Pepsi 560 theme editor" })

Library:Notify({ Title = "Pepsi 560", Text = "loaded" })
