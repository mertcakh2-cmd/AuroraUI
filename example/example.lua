--[[
    AuroraUI 2.2 - full example
    Press RightShift to hide or show the window.

    Demo keys
      key system (opens the hub) ........ aurora-123
      premium (unlocks locked things) ... premium-123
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
    Folder = "AuroraHub",      -- configs/*.json, themes/*.json and premium.txt are saved in here
    Size = UDim2.fromOffset(600, 420),
    Radius = 8,                -- 0 = square, 16 = very round
    Search = true,             -- tab search box
    User = true,               -- avatar footer
    ToggleKey = Enum.KeyCode.RightShift,

    -- The floating button that brings the window back. Drag it anywhere.
    OpenButton = {
        Title = "Aurora",
        Icon = "sparkles",
        Draggable = true,
        Color = ColorSequence.new(Color3.fromRGB(99, 102, 241), Color3.fromRGB(168, 85, 247)),
    },
    -- Blur = true,                      -- blur the game behind the window
    -- Background = "rbxassetid://0",    -- picture behind the content

    -- Remove this table if you do not want a key. (Client-side only: not real security.)
    KeySystem = {
        Title = "Aurora Key System",
        Description = "Demo key: aurora-123",
        Key = { "aurora-123" },
        GetKeyLink = "https://github.com/mertcakh2-cmd/AuroraUI",
        SaveKey = true,
    },

    -- Premium: anything with `Premium = true` stays locked until a key is entered.
    -- The tag in the top bar shows FREE / PREMIUM. Use KeyValidator instead of Key to ask
    -- your own server (see the docs). Client-side keys are not real security.
    Premium = {
        Title = "Unlock Aurora Premium",
        Description = "Enter your premium key to unlock every locked feature. Demo key: premium-123",
        Perks = { "Silent aim and aim smoothing", "Pro visuals and the Premium tab", "Priority support" },
        Key = { "premium-123" },
        GetKeyLink = "https://github.com/mertcakh2-cmd/AuroraUI",
        SaveKey = true,        -- remembered in AuroraHub/premium.txt
        MaxAttempts = 5,       -- then wait Cooldown seconds
        Cooldown = 30,
    },
})

if not Window then
    return -- the key prompt was closed
end

Window:Tag({ Title = "v2.2.0", Icon = "tag" })
Window:Tag({ Title = "Beta", Color = Color3.fromRGB(250, 204, 21) })

-- A button in the top bar: cycle through the themes.
local themeIndex = 1
Window:TopbarButton({
    Icon = "palette",
    Callback = function()
        local names = AuroraUI:GetThemes()
        themeIndex = themeIndex % #names + 1
        AuroraUI:SetTheme(names[themeIndex])
    end,
})

-- Make themes you saved earlier show up in the theme list.
AuroraUI:LoadSavedThemes()

-- Run something when premium turns on or off.
AuroraUI:OnPremiumChanged(function(unlocked)
    print("Premium is now", unlocked and "unlocked" or "locked")
end)

---------------------------------------------------------------- Home
local Home = Window:Tab({ Title = "Home", Icon = "house" })

-- Redeem box with perks. Shows LOCKED / ACTIVE and a Deactivate button.
Home:PremiumCard({ Title = "Aurora Premium" })

local Overview = Home:Section({ Title = "Overview", Icon = "layout-dashboard" })
Overview:Paragraph({
    Title = "Welcome",
    Desc = "Everything AuroraUI can do. Gold PREMIUM tags mark what needs a key.",
    Icon = "info",
    Buttons = {
        { Title = "GitHub", Icon = "github", Primary = true, Callback = function()
            if setclipboard then
                setclipboard("https://github.com/mertcakh2-cmd/AuroraUI")
            end
            Window:Notify({ Title = "Link copied", Icon = "copy", Duration = 2 })
        end },
        { Title = "Enter key", Icon = "key-round", Callback = function()
            AuroraUI:PromptPremium(Window)
        end },
    },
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

-- Premium elements: the title stays visible, the controls are hidden behind a gold lock.
-- Clicking one opens the key prompt. Callbacks never run while locked.
local Pro = Combat:Section({ Title = "Premium", Icon = "gem" })
Pro:Toggle({
    Title = "Silent aim",
    Desc = "Needs a premium key",
    Icon = "crosshair",
    Premium = true,
    Flag = "silentAim",
    Callback = function(on)
        print("Silent aim:", on)
    end,
})
Pro:Slider({
    Title = "Aim smoothing",
    Premium = "VIP",                 -- a string changes the label on the tag
    Flag = "smoothing",
    Value = { Min = 0, Max = 100, Default = 35 },
})
Pro:Button({
    Title = "Teleport to spawn",
    Icon = "map-pin",
    Premium = true,
    Callback = function()
        Window:Notify({ Title = "Teleported", Type = "Success", Duration = 2 })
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

-- A whole section behind the lock: one strip instead of the body.
local ProVisuals = Visuals:Section({ Title = "Pro visuals", Icon = "sparkles", Premium = true })
ProVisuals:Toggle({ Title = "Chams", Flag = "chams", Value = false })
ProVisuals:Colorpicker({ Title = "Chams color", Flag = "chamsColor", Default = Color3.fromRGB(250, 204, 21) })

---------------------------------------------------------------- Premium tab
-- A locked tab shows a lock icon in the sidebar and a "this tab is Premium" page.
local Vip = Window:Tab({ Title = "Premium", Icon = "crown", Premium = true })
local Tools = Vip:Section({ Title = "Pro tools", Icon = "wrench" })
Tools:Paragraph({ Title = "You are in", Desc = "Everything on this tab only exists once a key is entered." })
Tools:Toggle({ Title = "Auto farm", Flag = "autoFarm", Value = false })
Tools:Dropdown({ Title = "Farm target", Flag = "farmTarget", Values = { "Coins", "Gems", "XP" }, Value = "Coins" })
Tools:Button({
    Title = "Claim daily reward",
    Icon = "gift",
    Variant = "Primary",
    Callback = function()
        Window:Notify({ Title = "Reward claimed", Content = "Thanks for supporting the project.", Type = "Success" })
    end,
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
-- A normal button that asks for the key first and then runs: handy for your own checks.
Feedback:Button({
    Title = "Run premium script",
    Desc = "Asks for a key if you have not entered one",
    Icon = "play",
    Callback = function()
        AuroraUI:RequirePremium(function()
            Window:Notify({ Title = "Premium script running", Type = "Success", Duration = 3 })
        end, Window)
    end,
})

local Mark = AuroraUI:Watermark({ Text = "Aurora Hub | v2.2.0" })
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
News:Paragraph({ Title = "Release 2.2.0", Desc = "Premium elements, tabs and sections, a key prompt, draggable open button and top bar buttons." })
local Chat = Community:Tab({ Title = "general" })
Chat:Paragraph({ Title = "Channels", Desc = "Collapsible groups of tabs, like Discord." })

---------------------------------------------------------------- Settings
-- One call: interface options, themes (with JSON files) and configs (with JSON files).
Window:Divider()
Window:SettingsTab({ Title = "Settings", Icon = "settings" })

Window:Notify({ Title = "Aurora Hub loaded", Content = "Press RightShift to hide.", Type = "Success" })

-- Load the config marked "Load this config on start" (if any). Keep this last.
AuroraUI:AutoLoad()
