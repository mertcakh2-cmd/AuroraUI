--[[
    AuroraUI 2.1 - full example
    Press RightShift to hide or show the window.
]]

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
    Folder = "AuroraHub",      -- configs/*.json and themes/*.json are saved in here
    Size = UDim2.fromOffset(600, 420),
    Radius = 8,                -- 0 = square, 16 = very round
    Search = true,             -- tab search box
    User = true,               -- avatar footer
    ToggleKey = Enum.KeyCode.RightShift,
    -- Remove this table if you do not want a key. (Client-side only: not real security.)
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

Window:Tag({ Title = "v2.1.0", Icon = "tag" })
Window:Tag({ Title = "Beta", Color = Color3.fromRGB(250, 204, 21) })

-- Make themes you saved earlier show up in the theme list.
AuroraUI:LoadSavedThemes()

---------------------------------------------------------------- Home
local Home = Window:Tab({ Title = "Home", Icon = "house" })

local Overview = Home:Section({ Title = "Overview", Icon = "layout-dashboard" })
Overview:Paragraph({
    Title = "Welcome",
    Desc = "Everything AuroraUI can do. Open Settings to change the look and save configs as JSON.",
    Icon = "info",
})
local Coins = Overview:Stat({ Title = "Coins", Icon = "coins", Value = 0 })
local Progress = Overview:ProgressBar({ Title = "Daily goal", Value = 10 })
Overview:ButtonGroup({
    Buttons = {
        { Title = "+10 coins", Primary = true, Callback = function()
            Coins:Set(Coins:Get() + 10)
            Progress:Set(Progress:Get() + 10)
        end },
        { Title = "Reset", Callback = function()
            Coins:Set(0)
            Progress:Set(0)
        end },
    },
})

---------------------------------------------------------------- Combat
local Combat = Window:Tab({ Title = "Combat", Icon = "swords" })

local Main = Combat:Section({ Title = "Main", Icon = "zap" })
Main:Toggle({
    Title = "Enabled",
    Desc = "Master switch",
    Flag = "enabled",                -- Flags are saved in configs
    Value = false,
    Callback = function(on)
        print("Enabled:", on)
    end,
})
Main:Slider({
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
Main:Dropdown({
    Title = "Target",
    Flag = "target",
    Values = { "Closest", "Lowest health", "Random" },
    Value = "Closest",
    Search = true,
})
Main:Keybind({
    Title = "Quick action",
    Flag = "quickKey",
    Value = "G",
    Callback = function()
        Window:Notify({ Title = "Keybind pressed", Icon = "keyboard", Duration = 2 })
    end,
})

local Tuning = Combat:Section({ Title = "Tuning", Icon = "sliders-horizontal" })
Tuning:Segmented({ Title = "Quality", Flag = "quality", Values = { "Low", "Medium", "High" }, Value = "Medium" })
Tuning:Stepper({ Title = "Squad size", Flag = "squad", Min = 1, Max = 8, Value = 4 })
Tuning:Checkbox({ Title = "Show hints", Flag = "hints", Value = true })
Tuning:Input({ Title = "Nickname", Flag = "nickname", Placeholder = "Type a name" })

---------------------------------------------------------------- Visuals
local Visuals = Window:Tab({ Title = "Visuals", Icon = "eye", Badge = "NEW" })

local Colors = Visuals:Section({ Title = "Colors", Icon = "palette" })
Colors:Colorpicker({
    Title = "Highlight color",
    Flag = "highlight",
    Default = Color3.fromRGB(99, 102, 241),
    Transparency = 0,               -- shows the transparency bar
    Callback = function(color, transparency)
        print("Highlight:", color:ToHex(), transparency)
    end,
})
Colors:Dropdown({
    Title = "Effects",
    Flag = "effects",
    Multi = true,
    Values = { "Bloom", "Blur", "Sun rays", "Color grading" },
    Value = { "Bloom" },
})

---------------------------------------------------------------- Extras
local Extras = Window:Tab({ Title = "Extras", Icon = "boxes" })

local Feedback = Extras:Section({ Title = "Feedback", Icon = "bell" })
Feedback:ButtonGroup({
    Buttons = {
        { Title = "Success", Callback = function()
            Window:Notify({ Title = "Saved", Content = "Everything went well.", Type = "Success" })
        end },
        { Title = "Warning", Callback = function()
            Window:Notify({ Title = "Careful", Content = "Something needs attention.", Type = "Warning" })
        end },
        { Title = "Error", Callback = function()
            Window:Notify({ Title = "Failed", Content = "That did not work.", Type = "Error" })
        end },
    },
})
Feedback:Button({
    Title = "Delete everything",
    Desc = "Press twice to confirm",
    Icon = "trash-2",
    Variant = "Danger",
    Confirm = true,
    Callback = function()
        Window:Notify({ Title = "Deleted", Type = "Success" })
    end,
})
Feedback:Button({
    Title = "Open dialog",
    Icon = "message-square",
    Callback = function()
        Window:Dialog({
            Title = "Are you sure?",
            Content = "This is a modal dialog.",
            Buttons = {
                { Title = "Cancel" },
                { Title = "Continue", Primary = true, Callback = function()
                    Window:Notify({ Title = "Continued", Type = "Success", Duration = 2 })
                end },
            },
        })
    end,
})

local Mark = AuroraUI:Watermark({ Text = "Aurora Hub | v2.1.0" })
Extras:Toggle({
    Title = "Watermark",
    Value = true,
    Callback = function(on)
        Mark:SetVisible(on)
    end,
})
Extras:Code({ Title = "Loader", Code = 'loadstring(game:HttpGet("<raw url>"))()' })

---------------------------------------------------------------- Community channel
Window:Divider()
local Community = Window:Channel({ Title = "Community" })
local News = Community:Tab({ Title = "announcements", Icon = "megaphone" })
News:Paragraph({ Title = "Release 2.1.0", Desc = "Gradients, shadows, JSON themes and configs." })
local Chat = Community:Tab({ Title = "general" })
Chat:Paragraph({ Title = "Channels", Desc = "Collapsible groups of tabs, like Discord." })

---------------------------------------------------------------- Settings
-- One call: interface options, themes (with JSON files) and configs (with JSON files).
Window:Divider()
Window:SettingsTab({ Title = "Settings", Icon = "settings" })

Window:Notify({ Title = "Aurora Hub loaded", Content = "Press RightShift to hide.", Type = "Success" })

-- Load the config marked "Load this config on start" (if any). Keep this last.
AuroraUI:AutoLoad()
