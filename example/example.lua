--[[ AuroraUI - full example ]]

local AuroraUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/mertcakh2-cmd/AuroraUI/main/src/AuroraUI.lua"
))()

-- In Roblox Studio use this instead (put AuroraUI.lua in a ModuleScript):
-- local AuroraUI = require(game:GetService("ReplicatedStorage").AuroraUI)

local Window = AuroraUI:CreateWindow({
    Title = "Aurora Hub",
    Author = "by mertcakh2-cmd",
    Icon = "sparkles",
    Theme = "Dark",
    Radius = 6,            -- 0 for square corners
    Font = "Gotham",
    Search = true,         -- tab search box
    User = true,           -- avatar footer
    Size = UDim2.fromOffset(580, 400),
    ToggleKey = Enum.KeyCode.RightShift,
    Folder = "AuroraHub",
    -- Remove this table if you do not want a key.
    KeySystem = {
        Title = "Aurora Key System",
        Description = "Demo key: aurora-123",
        Key = { "aurora-123" },
        GetKeyLink = "https://github.com/mertcakh2-cmd/AuroraUI",
        SaveKey = true,
    },
})

if not Window then
    return -- the key prompt was closed
end

Window:Tag({ Title = "v2.0.0", Icon = "tag" })
Window:Tag({ Title = "Beta", Color = Color3.fromRGB(250, 204, 21) })

---------------------------------------------------------------- Tabs
local Main = Window:Tab({ Title = "Main", Icon = "house" })

local Basics = Main:Section({ Title = "Basics", Icon = "zap" })
Basics:Paragraph({ Title = "Welcome", Desc = "Everything AuroraUI can do, in one place.", Icon = "info" })

Basics:Button({
    Title = "Notify",
    Desc = "Show a notification",
    Icon = "bell",
    Callback = function()
        Window:Notify({ Title = "Hello!", Content = "AuroraUI is working.", Icon = "check", Duration = 3 })
    end,
})

Basics:Toggle({
    Title = "Show FPS message",
    Flag = "fpsToggle",
    Value = false,
    Callback = function(on)
        print("Toggle:", on)
    end,
})

Basics:Slider({
    Title = "Field of view",
    Flag = "fov",
    Step = 1,
    Value = { Min = 50, Max = 120, Default = 70 },
    Callback = function(value)
        local camera = workspace.CurrentCamera
        if camera then
            camera.FieldOfView = value
        end
    end,
})

Basics:Divider({ Title = "Inputs" })

Basics:Input({
    Title = "Nickname",
    Placeholder = "Type a name",
    Flag = "nickname",
    Callback = function(text)
        print("Input:", text)
    end,
})

Basics:Dropdown({
    Title = "Map",
    Values = { "Forest", "Desert", "City", "Space" },
    Value = "Forest",
    Search = true,
    Flag = "map",
    Callback = function(choice)
        print("Dropdown:", choice)
    end,
})

Basics:Dropdown({
    Title = "Effects",
    Multi = true,
    Values = { "Bloom", "Blur", "Sun rays" },
    Value = { "Bloom" },
    Flag = "effects",
    Callback = function(choices)
        print("Multi:", table.concat(choices, ", "))
    end,
})

Basics:Colorpicker({
    Title = "Highlight color",
    Default = Color3.fromRGB(99, 102, 241),
    Transparency = 0,
    Flag = "highlight",
    Callback = function(color, transparency)
        print("Color:", color:ToHex(), transparency)
    end,
})

Basics:Keybind({
    Title = "Quick action",
    Value = "G",
    Flag = "quickKey",
    Callback = function()
        Window:Notify({ Title = "Keybind pressed", Icon = "keyboard" })
    end,
})

local Progress = Basics:ProgressBar({ Title = "Loading", Value = 10 })
Basics:Button({
    Title = "Advance progress",
    Callback = function()
        Progress:Set(Progress:Get() + 15)
    end,
})

---------------------------------------------------------------- New controls
local Extra = Window:Tab({ Title = "Extras", Icon = "boxes", Badge = "NEW" })

Extra:Checkbox({ Title = "Auto save", Flag = "autoSave", Callback = function(on) print(on) end })
Extra:Segmented({ Title = "Quality", Values = { "Low", "Medium", "High" }, Value = "Medium", Flag = "quality" })
Extra:Stepper({ Title = "Squad size", Min = 1, Max = 8, Value = 4, Flag = "squad" })
local Coins = Extra:Stat({ Title = "Coins", Icon = "coins", Value = 0 })
Extra:Button({ Title = "Add coins", Variant = "Primary", Callback = function() Coins:Set(Coins:Get() + 10) end })
Extra:Button({
    Title = "Reset coins",
    Variant = "Danger",
    Confirm = true,
    Callback = function() Coins:Set(0) end,
})
Extra:ButtonGroup({
    Buttons = {
        { Title = "Success", Primary = true, Callback = function()
            Window:Notify({ Title = "Done", Type = "Success" })
        end },
        { Title = "Error", Callback = function()
            Window:Notify({ Title = "Failed", Type = "Error" })
        end },
    },
})

local Mark = AuroraUI:Watermark({ Text = "Aurora Hub | v2.0.0" })

---------------------------------------------------------------- Channels
Window:Divider()
local Community = Window:Channel({ Title = "Community" })

local News = Community:Tab({ Title = "announcements", Icon = "megaphone" })
News:Paragraph({ Title = "Release 1.0.0", Desc = "First public version." })
News:Code({ Title = "Loader", Code = 'loadstring(game:HttpGet("<raw url>"))()' })

local Chat = Community:Tab({ Title = "general" })
Chat:Label("Channels are collapsible groups of tabs.")

---------------------------------------------------------------- Settings
Window:Divider()
local Settings = Window:Tab({ Title = "Settings", Icon = "settings" })

Settings:Dropdown({
    Title = "Theme",
    Values = AuroraUI:GetThemes(),
    Value = "Dark",
    Callback = function(name)
        AuroraUI:SetTheme(name)
    end,
})

Settings:Section({ Title = "Customize" }):Colorpicker({
    Title = "Accent color",
    Default = Color3.fromRGB(99, 102, 241),
    Callback = function(color) AuroraUI:SetAccent(color) end,
})
Settings:Slider({
    Title = "Corner radius",
    Value = { Min = 0, Max = 14, Default = 6 },
    Callback = function(radius) AuroraUI:SetRadius(radius) end,
})
Settings:Dropdown({
    Title = "Font",
    Values = AuroraUI:GetFonts(),
    Value = "Gotham",
    Callback = function(name) AuroraUI:SetFont(name) end,
})
Settings:Slider({
    Title = "Interface scale", Suffix = "%", Step = 5,
    Value = { Min = 60, Max = 140, Default = 100 },
    Callback = function(percent) Window:SetScale(percent / 100) end,
})
Settings:Slider({
    Title = "Transparency", Suffix = "%", Step = 5,
    Value = { Min = 0, Max = 60, Default = 0 },
    Callback = function(percent) Window:SetTransparency(percent / 100) end,
})
Settings:Toggle({
    Title = "Watermark", Value = true,
    Callback = function(on) Mark:SetVisible(on) end,
})

Settings:Keybind({
    Title = "Toggle interface",
    Value = Enum.KeyCode.RightShift,
    ChangedCallback = function(key)
        Window:SetToggleKey(key)
    end,
})

Settings:Button({
    Title = "Save config",
    Icon = "save",
    Callback = function()
        local ok, err = AuroraUI:SaveConfig("default")
        Window:Notify({ Title = ok and "Saved" or "Not saved", Content = not ok and tostring(err) or nil })
    end,
})

Settings:Button({
    Title = "Load config",
    Icon = "folder-open",
    Callback = function()
        local ok, err = AuroraUI:LoadConfig("default")
        Window:Notify({ Title = ok and "Loaded" or "Not loaded", Content = not ok and tostring(err) or nil })
    end,
})

Settings:Button({
    Title = "Unload",
    Icon = "trash-2",
    Callback = function()
        Window:Dialog({
            Title = "Unload AuroraUI?",
            Content = "This removes the window.",
            Buttons = {
                { Title = "Cancel" },
                { Title = "Unload", Primary = true, Callback = function()
                    Mark:Destroy()
                    Window:Destroy()
                end },
            },
        })
    end,
})

Main:Select()
