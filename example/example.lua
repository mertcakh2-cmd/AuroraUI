--[[
    AuroraUI  v2.2.0
    A modern, smooth interface library for Roblox.
    https://github.com/mertcakh2-cmd/AuroraUI
    Icons: https://github.com/Footagesus/Icons (MIT)
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local ICONS_URL = "https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua"

local Library = {
    Version = "2.2.0",
    Radius = 6,           -- corner roundness: 0 = square, 8 = soft, 14 = very round
    FontName = "Gotham",
    Animation = 1,        -- tween speed multiplier: 0 = instant
    AccentOverride = nil,
    Shading = 1,          -- gradient strength: 0 = flat, 1 = default, 2 = strong
    Shadow = true,        -- soft drop shadow behind windows
    Scale = 1,
    Transparency = 0,
    Flags = {},
    Windows = {},
    ThemeName = "Dark",
    Folder = "AuroraUI",
    PremiumState = { Unlocked = false, Config = nil, Key = nil, Hooks = {}, Listeners = {}, Failures = 0, BlockedUntil = 0 },
}
local premium = Library.PremiumState

---------------------------------------------------------------------------
-- Themes
---------------------------------------------------------------------------
local function rgb(r, g, b)
    return Color3.fromRGB(r, g, b)
end

local function makeTheme(bg, side, element, hover, stroke, text, sub, accent, accent2)
    return {
        Background = bg, Sidebar = side, Element = element, Hover = hover,
        Stroke = stroke, Text = text, SubText = sub, Accent = accent, Accent2 = accent2,
    }
end

Library.Themes = {
    Dark = makeTheme(rgb(17, 17, 21), rgb(22, 22, 27), rgb(29, 29, 36), rgb(39, 39, 48), rgb(50, 50, 62), rgb(240, 240, 245), rgb(150, 150, 165), rgb(99, 102, 241), rgb(168, 85, 247)),
    Midnight = makeTheme(rgb(11, 14, 26), rgb(15, 19, 34), rgb(22, 28, 48), rgb(31, 39, 66), rgb(43, 53, 87), rgb(232, 238, 255), rgb(135, 148, 190), rgb(56, 139, 253), rgb(99, 102, 241)),
    Graphite = makeTheme(rgb(20, 22, 26), rgb(26, 29, 34), rgb(34, 38, 45), rgb(45, 50, 58), rgb(60, 66, 76), rgb(236, 240, 246), rgb(148, 156, 170), rgb(96, 165, 250), rgb(129, 140, 248)),
    Rose = makeTheme(rgb(24, 15, 19), rgb(31, 19, 25), rgb(42, 26, 34), rgb(55, 34, 45), rgb(74, 45, 60), rgb(255, 238, 244), rgb(190, 145, 162), rgb(244, 80, 130), rgb(251, 113, 133)),
    Sunset = makeTheme(rgb(22, 13, 17), rgb(29, 17, 22), rgb(40, 24, 30), rgb(53, 32, 40), rgb(72, 43, 54), rgb(255, 240, 236), rgb(190, 152, 150), rgb(251, 113, 60), rgb(236, 72, 153)),
    Crimson = makeTheme(rgb(18, 10, 10), rgb(24, 13, 13), rgb(34, 19, 19), rgb(46, 26, 26), rgb(66, 36, 36), rgb(255, 236, 236), rgb(184, 142, 142), rgb(239, 68, 68), rgb(249, 115, 22)),
    Emerald = makeTheme(rgb(12, 19, 17), rgb(16, 25, 22), rgb(23, 35, 31), rgb(31, 47, 41), rgb(44, 66, 57), rgb(235, 250, 244), rgb(137, 172, 160), rgb(16, 185, 129), rgb(34, 211, 238)),
    Carbon = makeTheme(rgb(10, 10, 10), rgb(15, 15, 15), rgb(22, 22, 22), rgb(34, 34, 34), rgb(46, 46, 46), rgb(245, 245, 245), rgb(145, 145, 145), rgb(255, 115, 40), rgb(251, 191, 36)),
    Ocean = makeTheme(rgb(7, 20, 28), rgb(10, 27, 37), rgb(15, 37, 50), rgb(22, 52, 69), rgb(34, 72, 92), rgb(230, 248, 255), rgb(128, 170, 188), rgb(14, 165, 200), rgb(45, 212, 191)),
    Amethyst = makeTheme(rgb(18, 13, 28), rgb(24, 17, 37), rgb(33, 24, 50), rgb(45, 33, 68), rgb(63, 47, 92), rgb(244, 238, 255), rgb(167, 150, 196), rgb(147, 84, 240), rgb(217, 70, 239)),
    Neon = makeTheme(rgb(10, 8, 20), rgb(14, 11, 28), rgb(21, 17, 40), rgb(30, 25, 56), rgb(52, 42, 92), rgb(240, 236, 255), rgb(150, 140, 190), rgb(0, 229, 255), rgb(217, 70, 239)),
    Sakura = makeTheme(rgb(252, 244, 247), rgb(247, 235, 240), rgb(255, 255, 255), rgb(252, 240, 245), rgb(236, 214, 224), rgb(60, 30, 42), rgb(150, 110, 128), rgb(236, 72, 153), rgb(244, 114, 182)),
    Light = makeTheme(rgb(246, 246, 249), rgb(236, 236, 241), rgb(255, 255, 255), rgb(240, 240, 246), rgb(214, 214, 224), rgb(28, 28, 36), rgb(105, 105, 122), rgb(79, 70, 229), rgb(139, 92, 246)),
}

local builtinThemes = {}
for name in pairs(Library.Themes) do
    builtinThemes[name] = true
end

-- Every themed property is recorded so SetTheme can repaint live.
-- Entries are removed when the instance is destroyed.
local themed = {}

local function theme()
    local base = Library.Themes[Library.ThemeName] or Library.Themes.Dark
    local override = Library.AccentOverride
    if not override and base.Accent2 then
        return base
    end
    local copy = {}
    for key, color in pairs(base) do
        copy[key] = color
    end
    if override then
        copy.Accent = override
        local h, s, v = override:ToHSV()
        copy.Accent2 = Color3.fromHSV((h + 0.07) % 1, s, v)
    end
    copy.Accent2 = copy.Accent2 or copy.Accent
    return copy
end

-- Fonts and corner radius are tracked too, so they can change live.
local FONTS = {
    Gotham = { Regular = "Gotham", Medium = "GothamMedium", Bold = "GothamBold" },
    SourceSans = { Regular = "SourceSans", Medium = "SourceSansSemibold", Bold = "SourceSansBold" },
    BuilderSans = { Regular = "BuilderSans", Medium = "BuilderSansMedium", Bold = "BuilderSansBold" },
    Mono = { Regular = "Code", Medium = "Code", Bold = "Code" },
}
local fonted, cornered = {}, {}

local function font(weight)
    local family = FONTS[Library.FontName] or FONTS.Gotham
    return Enum.Font[family[weight]]
end

local function radiusFor(base)
    return UDim.new(0, math.floor(base * Library.Radius / 8 + 0.5))
end

local function track(registry, instance, value)
    registry[instance] = value
    instance.Destroying:Connect(function()
        registry[instance] = nil
    end)
end

local function paint(instance, map)
    if not themed[instance] then
        themed[instance] = {}
        instance.Destroying:Connect(function()
            themed[instance] = nil
        end)
    end
    for property, key in pairs(map) do
        themed[instance][property] = key
        instance[property] = theme()[key]
    end
end

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
local function create(class, props, children)
    local instance = Instance.new(class)
    if instance:IsA("GuiObject") then
        instance.BorderSizePixel = 0
    end
    if class == "TextButton" or class == "ImageButton" then
        instance.AutoButtonColor = false
    end
    if class == "TextButton" or class == "TextLabel" or class == "TextBox" then
        instance.Font = font("Medium")
        track(fonted, instance, "Medium")
        instance.TextSize = 13
        instance.Text = ""
    end
    local parent
    for key, value in pairs(props or {}) do
        if key == "Parent" then
            parent = value
        elseif key == "Weight" then
            -- applied below so it always wins over the default
        elseif key == "Theme" then
            paint(instance, value)
        else
            instance[key] = value
        end
    end
    if props and props.Weight then
        fonted[instance] = props.Weight
        instance.Font = font(props.Weight)
    end
    for _, child in ipairs(children or {}) do
        child.Parent = instance
    end
    instance.Parent = parent
    return instance
end

local function corner(base)
    base = base or 8
    local instance = create("UICorner", { CornerRadius = radiusFor(base) })
    track(cornered, instance, base)
    return instance
end

local function stroke(key, transparency)
    return create("UIStroke", {
        Theme = { Color = key or "Stroke" },
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
end

local function padding(x, y)
    return create("UIPadding", {
        PaddingLeft = UDim.new(0, x), PaddingRight = UDim.new(0, x),
        PaddingTop = UDim.new(0, y or x), PaddingBottom = UDim.new(0, y or x),
    })
end

local function list(gap, horizontal, extra)
    local props = {
        Padding = UDim.new(0, gap or 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
    }
    for k, v in pairs(extra or {}) do
        props[k] = v
    end
    return create("UIListLayout", props)
end

local function tween(instance, props, duration, style)
    local t = TweenService:Create(
        instance,
        TweenInfo.new((duration or 0.2) * Library.Animation, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        props
    )
    t:Play()
    return t
end

-- Gradients are registered so theme, accent and shading changes repaint them.
local gradients = {}

local function gradient(instance, rotation, getColors)
    local object = create("UIGradient", { Rotation = rotation or 0, Parent = instance })
    local function apply()
        object.Color = getColors()
    end
    gradients[object] = apply
    object.Destroying:Connect(function()
        gradients[object] = nil
    end)
    apply()
    return object
end

-- Accent -> Accent2. The object's own colour must be white.
local function accentGradient(instance, rotation)
    return gradient(instance, rotation or 0, function()
        local colors = theme()
        return ColorSequence.new(colors.Accent, colors.Accent2)
    end)
end

-- Soft shading: multiplies the base colour (never brightens it). Strength follows Library.Shading.
local function shadeGradient(instance, amount, rotation)
    return gradient(instance, rotation or 90, function()
        local d = math.clamp(1 - amount * Library.Shading, 0, 1)
        return ColorSequence.new(Color3.new(1, 1, 1), Color3.new(d, d, d))
    end)
end

local function safeCall(callback, ...)
    if not callback then
        return
    end
    task.spawn(function(...)
        local ok, err = pcall(callback, ...)
        if not ok then
            warn("[AuroraUI] callback error: " .. tostring(err))
        end
    end, ...)
end

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

-- Mouse + touch dragging. Connections only live while the finger is down.
local function onDrag(handle, began, moved, ended)
    handle.InputBegan:Connect(function(input)
        if not isPress(input) then
            return
        end
        local moveConnection, endConnection
        local origin = input.Position
        if began then
            began(input)
        end
        moveConnection = UserInputService.InputChanged:Connect(function(change)
            local mouseMove = input.UserInputType == Enum.UserInputType.MouseButton1
                and change.UserInputType == Enum.UserInputType.MouseMovement
            if mouseMove or change == input then
                moved(change, input, origin)
            end
        end)
        endConnection = UserInputService.InputEnded:Connect(function(finished)
            if finished == input or (input.UserInputType == Enum.UserInputType.MouseButton1
                and finished.UserInputType == Enum.UserInputType.MouseButton1) then
                moveConnection:Disconnect()
                endConnection:Disconnect()
                if ended then
                    ended(finished)
                end
            end
        end)
    end)
end

local function hover(button, normalKey, hoverKey)
    button.MouseEnter:Connect(function()
        tween(button, { BackgroundColor3 = theme()[hoverKey or "Hover"] }, 0.15)
    end)
    button.MouseLeave:Connect(function()
        tween(button, { BackgroundColor3 = theme()[normalKey or "Element"] }, 0.15)
    end)
end

local function getGuiParent()
    if type(gethui) == "function" then
        return gethui()
    end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function copyText(text)
    if type(setclipboard) == "function" then
        setclipboard(text)
        return true
    end
    return false
end

---------------------------------------------------------------------------
-- Icons
---------------------------------------------------------------------------
local iconModule, iconTried = nil, false

-- Use your own icon module (needed in Studio, where loadstring/HttpGet are unavailable).
function Library:SetIconProvider(module)
    iconModule, iconTried = module, true
end

local function loadIcons()
    if not iconTried then
        iconTried = true
        local ok, result = pcall(function()
            return loadstring(game:HttpGet(ICONS_URL))()
        end)
        if ok then
            iconModule = result
        else
            warn("[AuroraUI] icons unavailable: " .. tostring(result))
        end
    end
    return iconModule
end

-- name: "house", "solar:wind-bold", "rbxassetid://123" or a number
local function applyIcon(label, name)
    label.Image = ""
    label.ImageRectOffset = Vector2.new(0, 0)
    label.ImageRectSize = Vector2.new(0, 0)
    if type(name) == "number" then
        label.Image = "rbxassetid://" .. name
        return true
    end
    if type(name) ~= "string" or name == "" then
        return false
    end
    if name:find("^rbxasset") or name:find("^rbxthumb") then
        label.Image = name
        return true
    end
    local module = loadIcons()
    if not module then
        return false
    end
    local ok, data = pcall(module.Icon2, name)
    if not ok or not data then
        return false
    end
    if type(data) == "string" then
        label.Image = data
    else
        label.Image = data[1]
        label.ImageRectSize = data[2].ImageRectSize
        label.ImageRectOffset = data[2].ImageRectPosition
    end
    return true
end

local function icon(name, size, colorKey, props)
    local label = create("ImageLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(size or 18, size or 18),
        Theme = { ImageColor3 = colorKey or "Text" },
    })
    for k, v in pairs(props or {}) do
        label[k] = v
    end
    applyIcon(label, name)
    return label
end

local function textLabel(text, props)
    local label = create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        Theme = { TextColor3 = "Text" },
    })
    label.Text = text or ""
    for k, v in pairs(props or {}) do
        if k == "Theme" then
            paint(label, v)
        elseif k == "Weight" then
            fonted[label] = v
            label.Font = font(v)
        else
            label[k] = v
        end
    end
    return label
end

---------------------------------------------------------------------------
-- ScreenGui + notifications
---------------------------------------------------------------------------
local function newScreen(name, order)
    local gui = create("ScreenGui", {
        Name = name,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = order or 100,
    })
    gui.Parent = getGuiParent()
    return gui
end

local notifyHolder

function Library:Notify(config)
    config = config or {}
    if not notifyHolder or not notifyHolder.Parent then
        local gui = newScreen("AuroraUI_Notifications", 200)
        notifyHolder = create("Frame", {
            Parent = gui,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -14, 1, -14),
            Size = UDim2.new(0, 280, 1, -28),
        }, {
            list(8, false, { VerticalAlignment = Enum.VerticalAlignment.Bottom }),
        })
    end

    local wrapper = create("Frame", {
        Parent = notifyHolder,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    })
    local card = create("TextButton", {
        Parent = wrapper,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.new(1.2, 0, 0, 0),
        Theme = { BackgroundColor3 = "Element" },
    }, { corner(10), stroke(), padding(12) })
    shadeGradient(card, 0.16)
    local kinds = {
        Success = { rgb(34, 197, 94), "circle-check" },
        Warning = { rgb(250, 190, 20), "triangle-alert" },
        Error = { rgb(239, 68, 68), "circle-x" },
    }
    local kind = kinds[config.Type]
    local image = icon(config.Icon or (kind and kind[2]) or "bell", 18, "Accent", { Parent = card })
    if kind then
        themed[image] = nil
        image.ImageColor3 = kind[1]
    end
    local accentBar = create("Frame", {
        Parent = card,
        Position = UDim2.new(0, -12, 0, 1),
        Size = UDim2.fromOffset(3, 22),
        BackgroundColor3 = Color3.new(1, 1, 1),
    }, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    if kind then
        accentBar.BackgroundColor3 = kind[1]
    else
        accentGradient(accentBar, 90)
    end
    local column = create("Frame", {
        Parent = card,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(28, 0),
        Size = UDim2.new(1, -28, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, { list(3) })
    textLabel(config.Title or "Notification", { Parent = column, LayoutOrder = 1, Weight = "Bold" })
    if config.Content then
        textLabel(config.Content, { Parent = column, LayoutOrder = 2, TextSize = 12, Theme = { TextColor3 = "SubText" } })
    end

    local closed = false
    local function close()
        if closed then
            return
        end
        closed = true
        tween(card, { Position = UDim2.new(1.2, 0, 0, 0) }, 0.3)
        task.delay(0.3, function()
            wrapper:Destroy()
        end)
    end
    card.Activated:Connect(close)
    local timer = create("Frame", {
        Parent = column,
        LayoutOrder = 10,
        Size = UDim2.new(1, 0, 0, 2),
        Theme = { BackgroundColor3 = "Accent" },
    })
    if kind then
        themed[timer] = nil
        timer.BackgroundColor3 = kind[1]
    end
    TweenService:Create(timer, TweenInfo.new(config.Duration or 4, Enum.EasingStyle.Linear), {
        Size = UDim2.new(0, 0, 0, 2),
    }):Play()
    tween(card, { Position = UDim2.new(0, 0, 0, 0) }, 0.4)
    task.delay(config.Duration or 4, close)
    return { Close = close }
end

---------------------------------------------------------------------------
-- Config files (only where the environment provides a file API)
---------------------------------------------------------------------------
local function hasFiles()
    return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

local function ensureFolder()
    if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder(Library.Folder) then
        makefolder(Library.Folder)
    end
end

---------------------------------------------------------------------------
-- Themes API
---------------------------------------------------------------------------
local themeListeners = {}
local settingsListeners = {}

-- Controls built by ThemeManager / SettingsTab register here to stay in sync.
function Library:OnSettingsChanged(callback)
    table.insert(settingsListeners, callback)
end

local function settingsChanged()
    for _, callback in ipairs(settingsListeners) do
        pcall(callback)
    end
end

local function repaint()
    for _, apply in pairs(gradients) do
        apply()
    end
    local colors = theme()
    for instance, map in pairs(themed) do
        for property, key in pairs(map) do
            instance[property] = colors[key]
        end
    end
    for _, listener in pairs(themeListeners) do
        listener()
    end
end

function Library:SetTheme(name)
    if not self.Themes[name] then
        return false
    end
    self.ThemeName = name
    repaint()
    settingsChanged()
    return true
end

-- Override the accent of every theme. Pass nil to go back to the theme colour.
function Library:SetAccent(color)
    self.AccentOverride = color
    repaint()
    settingsChanged()
end

function Library:SetRadius(radius)
    self.Radius = math.clamp(radius, 0, 16)
    for instance, base in pairs(cornered) do
        instance.CornerRadius = radiusFor(base)
    end
    settingsChanged()
end

function Library:SetFont(name)
    if not FONTS[name] then
        return false
    end
    self.FontName = name
    for instance, weight in pairs(fonted) do
        instance.Font = font(weight)
    end
    settingsChanged()
    return true
end

function Library:GetFonts()
    local names = {}
    for name in pairs(FONTS) do
        table.insert(names, name)
    end
    table.sort(names)
    return names
end

function Library:SetAnimationSpeed(multiplier)
    self.Animation = math.clamp(multiplier, 0, 3)
    settingsChanged()
end

-- 0 = flat colours, 1 = default, 2 = strong gradients
function Library:SetShading(amount)
    self.Shading = math.clamp(amount, 0, 2)
    repaint()
    settingsChanged()
end

function Library:SetShadow(enabled)
    self.Shadow = enabled == true
    for _, window in ipairs(self.Windows) do
        window:SetShadow(self.Shadow)
    end
    settingsChanged()
end

function Library:SetScale(value)
    self.Scale = math.clamp(value, 0.5, 1.5)
    for _, window in ipairs(self.Windows) do
        window:SetScale(self.Scale)
    end
    settingsChanged()
end

function Library:SetTransparency(value)
    self.Transparency = math.clamp(value, 0, 0.6)
    for _, window in ipairs(self.Windows) do
        window:SetTransparency(self.Transparency)
    end
    settingsChanged()
end

function Library:AddTheme(name, values)
    local merged = {}
    for k, v in pairs(self.Themes.Dark) do
        merged[k] = v
    end
    for k, v in pairs(values) do
        merged[k] = v
    end
    if values.Accent and not values.Accent2 then
        merged.Accent2 = values.Accent
    end
    self.Themes[name] = merged
    if name == self.ThemeName then
        repaint()
        settingsChanged()
    end
end

function Library:GetThemes()
    local names = {}
    for name in pairs(self.Themes) do
        table.insert(names, name)
    end
    table.sort(names)
    return names
end

-- Edit one colour of the active theme. The edit lives in a theme called "Custom".
function Library:SetThemeColor(key, color)
    if self.ThemeName ~= "Custom" then
        local copy = {}
        for k, v in pairs(theme()) do
            copy[k] = v
        end
        self.Themes.Custom = copy
        self.ThemeName = "Custom"
        self.AccentOverride = nil
    end
    if key == "Accent" then
        self.AccentOverride = nil
    end
    self.Themes.Custom[key] = color
    repaint()
    settingsChanged()
end

---------------------------------------------------------------------------
-- JSON: themes, configs, auto-load, auto-save
---------------------------------------------------------------------------
local THEME_KEYS = { "Background", "Sidebar", "Element", "Hover", "Stroke", "Text", "SubText", "Accent", "Accent2" }
Library.ThemeKeys = THEME_KEYS

local function toHex(color)
    return "#" .. color:ToHex():upper()
end

local function parseHex(text)
    if type(text) ~= "string" then
        return nil
    end
    local clean = text:gsub("^#", "")
    if #clean == 6 and not clean:find("%X") then
        return Color3.fromHex(clean)
    end
    return nil
end

local function themeToTable(colors)
    local out = {}
    for _, key in ipairs(THEME_KEYS) do
        if colors[key] then
            out[key] = toHex(colors[key])
        end
    end
    return out
end

local function themeFromTable(data)
    local out = {}
    if type(data) == "table" then
        for _, key in ipairs(THEME_KEYS) do
            local color = parseHex(data[key])
            if color then
                out[key] = color
            end
        end
    end
    return out
end

local function cleanName(name)
    name = tostring(name or ""):gsub("[^%w%-_ ]", ""):gsub("^%s+", ""):gsub("%s+$", "")
    return name
end

local function ensurePath(sub)
    if type(makefolder) ~= "function" or type(isfolder) ~= "function" then
        return
    end
    if not isfolder(Library.Folder) then
        makefolder(Library.Folder)
    end
    local path = Library.Folder .. "/" .. sub
    if not isfolder(path) then
        makefolder(path)
    end
end

local function listJson(sub)
    local names = {}
    if type(listfiles) ~= "function" then
        return names
    end
    local ok, files = pcall(listfiles, Library.Folder .. "/" .. sub)
    if not ok or type(files) ~= "table" then
        return names
    end
    for _, path in ipairs(files) do
        local name = tostring(path):match("([^/\\]+)%.json$")
        if name then
            table.insert(names, name)
        end
    end
    table.sort(names)
    return names
end

function Library:GetSettings()
    return {
        theme = self.ThemeName,
        accent = self.AccentOverride and toHex(self.AccentOverride) or nil,
        radius = self.Radius,
        font = self.FontName,
        animation = self.Animation,
        shading = self.Shading,
        shadow = self.Shadow,
        scale = self.Scale,
        transparency = self.Transparency,
    }
end

function Library:ApplySettings(data)
    if type(data) ~= "table" then
        return
    end
    if type(data.theme) == "string" and self.Themes[data.theme] then
        self:SetTheme(data.theme)
    end
    self:SetAccent(parseHex(data.accent))
    if type(data.radius) == "number" then
        self:SetRadius(data.radius)
    end
    if type(data.font) == "string" then
        self:SetFont(data.font)
    end
    if type(data.animation) == "number" then
        self:SetAnimationSpeed(data.animation)
    end
    if type(data.shading) == "number" then
        self:SetShading(data.shading)
    end
    if type(data.shadow) == "boolean" then
        self:SetShadow(data.shadow)
    end
    if type(data.scale) == "number" then
        self:SetScale(data.scale)
    end
    if type(data.transparency) == "number" then
        self:SetTransparency(data.transparency)
    end
end

-- Elements that hold no user value are never saved.
local NOT_SAVED = { Button = true, Paragraph = true, Label = true, Stat = true, ProgressBar = true, Code = true }

local function collectFlags()
    local data = {}
    for flag, element in pairs(Library.Flags) do
        local blocked = element.IsPremiumBlocked and element.IsPremiumBlocked()
        if not NOT_SAVED[element.Type] and type(element.Get) == "function" and not blocked then
            local ok, value = pcall(element.Get, element)
            if ok then
                if element.Type == "Colorpicker" then
                    data[flag] = { hex = value:ToHex(), alpha = element.Transparency }
                elseif element.Type == "Keybind" then
                    data[flag] = value and value.Name or "None"
                elseif value ~= nil then
                    data[flag] = value
                end
            end
        end
    end
    return data
end

local function applyFlags(data)
    for flag, value in pairs(data) do
        local element = Library.Flags[flag]
        if element and type(element.Set) == "function" then
            pcall(function()
                if element.Type == "Colorpicker" then
                    local color = type(value) == "table" and parseHex("#" .. tostring(value.hex))
                    if color then
                        element:Set(color, value.alpha)
                    end
                else
                    element:Set(value)
                end
            end)
        end
    end
end

local function buildConfig()
    local data = {
        version = 2,
        library = Library.Version,
        flags = collectFlags(),
        settings = Library:GetSettings(),
    }
    if not builtinThemes[Library.ThemeName] then
        data.themeData = themeToTable(theme())
    end
    return data
end

local function applyConfig(data)
    if type(data) ~= "table" then
        error("not a config file", 0)
    end
    local flags = data.flags
    if type(flags) ~= "table" then
        flags = data -- 1.x files kept the flags at the top level
    end
    if type(data.settings) == "table" then
        local colors = themeFromTable(data.themeData)
        if type(data.settings.theme) == "string" and next(colors) ~= nil then
            Library:AddTheme(data.settings.theme, colors)
        end
        Library:ApplySettings(data.settings)
    end
    applyFlags(flags)
end

local function configPath(name)
    return Library.Folder .. "/configs/" .. name .. ".json"
end

-- Config as a JSON string. Works everywhere, with or without a file API.
function Library:ExportConfig()
    return HttpService:JSONEncode(buildConfig())
end

function Library:ImportConfig(text)
    return pcall(function()
        applyConfig(HttpService:JSONDecode(text))
    end)
end

function Library:SaveConfig(name)
    name = cleanName(name)
    if name == "" then
        return false, "enter a config name"
    end
    if not hasFiles() then
        return false, "file API unavailable"
    end
    return pcall(function()
        ensurePath("configs")
        writefile(configPath(name), HttpService:JSONEncode(buildConfig()))
    end)
end

function Library:LoadConfig(name)
    name = cleanName(name)
    if name == "" then
        return false, "enter a config name"
    end
    if not hasFiles() then
        return false, "file API unavailable"
    end
    return pcall(function()
        local path = configPath(name)
        if not isfile(path) then
            local legacy = Library.Folder .. "/" .. name .. ".json" -- where 1.x saved
            if not isfile(legacy) then
                error("config '" .. name .. "' not found", 0)
            end
            path = legacy
        end
        applyConfig(HttpService:JSONDecode(readfile(path)))
    end)
end

function Library:GetConfigs()
    return listJson("configs")
end

function Library:DeleteConfig(name)
    name = cleanName(name)
    if type(delfile) ~= "function" then
        return false, "delete is not supported here"
    end
    return pcall(function()
        local path = configPath(name)
        if not isfile(path) then
            error("config '" .. name .. "' not found", 0)
        end
        delfile(path)
    end)
end

local function autoloadPath()
    return Library.Folder .. "/autoload.json"
end

-- Remember which config to load on start. Pass nil to turn it off.
function Library:SetAutoLoad(name)
    if not hasFiles() then
        return false, "file API unavailable"
    end
    return pcall(function()
        ensurePath("configs")
        if name then
            writefile(autoloadPath(), HttpService:JSONEncode({ config = cleanName(name) }))
        elseif type(delfile) == "function" and isfile(autoloadPath()) then
            delfile(autoloadPath())
        end
    end)
end

function Library:GetAutoLoad()
    if not hasFiles() or not isfile(autoloadPath()) then
        return nil
    end
    local ok, data = pcall(function()
        return HttpService:JSONDecode(readfile(autoloadPath()))
    end)
    if ok and type(data) == "table" and type(data.config) == "string" then
        return data.config
    end
    return nil
end

-- Call once, after your UI is built.
function Library:AutoLoad()
    local name = self:GetAutoLoad()
    if not name then
        return false, "no auto-load config set"
    end
    return self:LoadConfig(name)
end

-- Save the config whenever something changed. Pass nil to stop.
local autoSaveToken = 0
function Library:SetAutoSave(name, interval)
    autoSaveToken = autoSaveToken + 1
    self.AutoSaveName = name
    if not name then
        return true
    end
    name = cleanName(name)
    if name == "" then
        return false, "enter a config name"
    end
    if not hasFiles() then
        return false, "file API unavailable"
    end
    local token, last = autoSaveToken, nil
    interval = interval or 3
    local started, initial = pcall(function()
        return HttpService:JSONEncode(buildConfig())
    end)
    last = started and initial or nil

    local function tick()
        if token ~= autoSaveToken then
            return
        end
        local ok, encoded = pcall(function()
            return HttpService:JSONEncode(buildConfig())
        end)
        if ok and encoded ~= last then
            last = encoded
            pcall(function()
                ensurePath("configs")
                writefile(configPath(name), encoded)
            end)
        end
        task.delay(interval, tick)
    end
    task.delay(interval, tick)
    return true
end

-- Themes ------------------------------------------------------------------
local function themePath(name)
    return Library.Folder .. "/themes/" .. name .. ".json"
end

function Library:ExportTheme(name)
    local colors = name and self.Themes[name] or (not name and theme()) or nil
    if not colors then
        return nil
    end
    return HttpService:JSONEncode({ name = name or self.ThemeName, colors = themeToTable(colors) })
end

function Library:ImportTheme(text, nameOverride)
    return pcall(function()
        local data = HttpService:JSONDecode(text)
        if type(data) ~= "table" then
            error("not a theme", 0)
        end
        local colors = themeFromTable(data.colors or data)
        if next(colors) == nil then
            error("no colors found", 0)
        end
        local name = cleanName(nameOverride or data.name)
        if name == "" then
            name = "Imported"
        end
        if builtinThemes[name] then
            name = name .. " 2"
        end
        self.AccentOverride = nil
        self:AddTheme(name, colors)
        self:SetTheme(name)
        return name
    end)
end

function Library:SaveTheme(name)
    name = cleanName(name)
    if name == "" then
        return false, "enter a theme name"
    end
    if builtinThemes[name] then
        return false, "that name belongs to a built-in theme"
    end
    if not hasFiles() then
        return false, "file API unavailable"
    end
    local colors = themeToTable(theme())
    local ok, err = pcall(function()
        ensurePath("themes")
        writefile(themePath(name), HttpService:JSONEncode({ name = name, colors = colors }))
    end)
    if ok then
        self.AccentOverride = nil
        self:AddTheme(name, themeFromTable(colors))
        self:SetTheme(name)
    end
    return ok, err
end

function Library:GetSavedThemes()
    return listJson("themes")
end

function Library:LoadTheme(name)
    name = cleanName(name)
    if not hasFiles() then
        return false, "file API unavailable"
    end
    local ok, text = pcall(function()
        if not isfile(themePath(name)) then
            error("theme '" .. name .. "' not found", 0)
        end
        return readfile(themePath(name))
    end)
    if not ok then
        return false, text
    end
    return self:ImportTheme(text, name)
end

function Library:DeleteTheme(name)
    name = cleanName(name)
    if type(delfile) ~= "function" then
        return false, "delete is not supported here"
    end
    return pcall(function()
        if not isfile(themePath(name)) then
            error("theme '" .. name .. "' not found", 0)
        end
        delfile(themePath(name))
    end)
end

-- Load every saved theme file so they appear in the theme list. Returns how many.
function Library:LoadSavedThemes()
    local count = 0
    for _, name in ipairs(self:GetSavedThemes()) do
        local ok, text = pcall(function()
            return readfile(themePath(name))
        end)
        if ok then
            local parsed, data = pcall(function()
                return HttpService:JSONDecode(text)
            end)
            local colors = parsed and type(data) == "table" and themeFromTable(data.colors or data)
            if colors and next(colors) ~= nil and not builtinThemes[name] then
                self:AddTheme(name, colors)
                count = count + 1
            end
        end
    end
    return count
end

---------------------------------------------------------------------------
-- Elements
---------------------------------------------------------------------------
local Elements = {}
Elements.__index = Elements

local function nextOrder(container)
    container.Order = container.Order + 1
    return container.Order
end

local function newContainer(frame, window)
    return setmetatable({ Frame = frame, Window = window, Order = 0 }, Elements)
end

-- Base card shared by most elements.
local function baseElement(container, config, kind, rightWidth)
    config = config or {}
    rightWidth = rightWidth or 0
    local element = { Type = kind, Locked = false }

    local cardStroke = stroke("Stroke", 0.4)
    local card = create("TextButton", {
        Parent = container.Frame,
        LayoutOrder = nextOrder(container),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Theme = { BackgroundColor3 = "Element" },
    }, { corner(10), cardStroke, padding(12, 10), list(10) })
    element.Shade = shadeGradient(card, 0.14)
    card.MouseEnter:Connect(function()
        tween(cardStroke, { Color = theme().Accent, Transparency = 0.5 }, 0.18)
    end)
    card.MouseLeave:Connect(function()
        tween(cardStroke, { Color = theme().Stroke, Transparency = 0.4 }, 0.25)
    end)

    local header = create("Frame", {
        Parent = card,
        LayoutOrder = 1,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    })

    local offset = 0
    local headerIcon
    if config.Icon then
        offset = 28
        headerIcon = icon(config.Icon, 18, "Text", { Parent = header, Position = UDim2.fromOffset(0, 5) })
    end

    local column = create("Frame", {
        Parent = header,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(offset, 0),
        Size = UDim2.new(1, -(offset + rightWidth), 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, {
        list(2, false, { VerticalAlignment = Enum.VerticalAlignment.Center }),
        create("UISizeConstraint", { MinSize = Vector2.new(0, 28) }),
    })

    local title = textLabel(config.Title or kind, { Parent = column, LayoutOrder = 1 })
    local desc = textLabel(config.Desc or "", {
        Parent = column, LayoutOrder = 2, TextSize = 12,
        Theme = { TextColor3 = "SubText" },
    })
    desc.Visible = (config.Desc or "") ~= ""

    element.Card, element.Header, element.TitleLabel, element.DescLabel = card, header, title, desc
    element.Column, element.ColumnOffset, element.HeaderIcon = column, offset, headerIcon

    function element:SetTitle(text)
        title.Text = text
    end
    function element:SetDesc(text)
        desc.Text = text or ""
        desc.Visible = (text or "") ~= ""
    end
    function element:SetVisible(visible)
        card.Visible = visible
    end
    function element:Lock()
        self.Locked = true
        title.TextTransparency = 0.55
        desc.TextTransparency = 0.55
    end
    function element:Unlock()
        self.Locked = false
        title.TextTransparency = 0
        desc.TextTransparency = 0
    end
    function element:Destroy()
        if config.Flag then
            Library.Flags[config.Flag] = nil
        end
        card:Destroy()
    end

    if config.Flag then
        Library.Flags[config.Flag] = element
    end
    if config.Locked then
        element:Lock()
    end
    return element
end

local function rightBox(element, width, height, class)
    return create(class or "Frame", {
        Parent = element.Header,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, math.floor((28 - height) / 2)),
        Size = UDim2.fromOffset(width, height),
    })
end

function Elements:Section(config)
    config = config or {}
    local holder = create("Frame", {
        Parent = self.Frame,
        LayoutOrder = nextOrder(self),
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, { list(8) })

    local head = create("TextButton", {
        Parent = holder, LayoutOrder = 1,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 24),
    })
    local offset = 8
    local pillMark = create("Frame", {
        Parent = head, Position = UDim2.fromOffset(0, 5), Size = UDim2.fromOffset(3, 14),
        BackgroundColor3 = Color3.new(1, 1, 1),
    }, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    accentGradient(pillMark, 90)
    if config.Icon then
        offset = 32
        icon(config.Icon, 16, "Accent", { Parent = head, Position = UDim2.fromOffset(10, 4) })
    end
    local title = textLabel(config.Title or "Section", {
        Parent = head, Weight = "Bold", TextSize = 14,
        AutomaticSize = Enum.AutomaticSize.None,
        Position = UDim2.fromOffset(offset + 2, 0),
        Size = UDim2.new(1, -(offset + 24), 1, 0),
    })
    local arrow = icon("chevron-down", 16, "SubText", { Parent = head, Position = UDim2.new(1, -18, 0, 4) })

    local body = create("Frame", {
        Parent = holder, LayoutOrder = 2,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, { list(8) })

    local section = newContainer(body, self.Window)
    local opened = config.Opened ~= false

    function section:SetOpened(value)
        opened = value
        body.Visible = value
        tween(arrow, { Rotation = value and 0 or -90 })
    end
    function section:SetTitle(text)
        title.Text = text
    end
    head.Activated:Connect(function()
        section:SetOpened(not opened)
    end)
    section:SetOpened(opened)
    return section
end

function Elements:Divider(config)
    config = config or {}
    local frame = create("Frame", {
        Parent = self.Frame, LayoutOrder = nextOrder(self),
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, config.Title and 18 or 9),
    })
    local line = create("Frame", {
        Parent = frame,
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(1, 0, 0, 1),
        Theme = { BackgroundColor3 = "Stroke" },
    })
    create("UIGradient", {
        Parent = line,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.9),
            NumberSequenceKeypoint.new(0.5, 0),
            NumberSequenceKeypoint.new(1, 0.9),
        }),
    })
    if config.Title then
        create("TextLabel", {
            Parent = frame,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.new(0, 0, 1, 0),
            Text = "  " .. config.Title .. "  ",
            TextSize = 11,
            Theme = { TextColor3 = "SubText", BackgroundColor3 = "Background" },
        })
    end
    return frame
end

function Elements:Space(height)
    return create("Frame", {
        Parent = self.Frame, LayoutOrder = nextOrder(self),
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, height or 8),
    })
end

-- Buttons = { { Title = "Discord", Icon = "message-circle", Callback = fn, Primary = true } }
function Elements:Paragraph(config)
    config = config or {}
    local element = baseElement(self, config, "Paragraph")
    if type(config.Buttons) == "table" and #config.Buttons > 0 then
        local row = create("Frame", {
            Parent = element.Card, LayoutOrder = 2,
            BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30),
        }, { list(8, true) })
        for index, data in ipairs(config.Buttons) do
            local button = create("TextButton", {
                Parent = row, LayoutOrder = index,
                AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30),
                Theme = { BackgroundColor3 = data.Primary and "Accent" or "Background" },
            }, {
                corner(8), stroke("Stroke", 0.4), padding(12, 0),
                list(6, true, { VerticalAlignment = Enum.VerticalAlignment.Center }),
            })
            if not data.Primary then
                hover(button, "Background")
            end
            if data.Icon then
                local image = icon(data.Icon, 14, data.Primary and "Text" or "SubText", { Parent = button, LayoutOrder = 1 })
                if data.Primary then
                    themed[image] = nil
                    image.ImageColor3 = Color3.new(1, 1, 1)
                end
            end
            local label = create("TextLabel", {
                Parent = button, LayoutOrder = 2, BackgroundTransparency = 1,
                AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0),
                Text = data.Title or "Button", TextSize = 12,
                Theme = { TextColor3 = "Text" },
            })
            if data.Primary then
                themed[label].TextColor3 = nil
                label.TextColor3 = Color3.new(1, 1, 1)
            end
            button.Activated:Connect(function()
                safeCall(data.Callback)
            end)
        end
    end
    return element
end

function Elements:Label(text)
    return baseElement(self, { Title = text }, "Label")
end

function Elements:Button(config)
    config = config or {}
    local element = baseElement(self, config, "Button", 30)
    local box = rightBox(element, 18, 18)
    box.BackgroundTransparency = 1
    local image = icon(config.RightIcon or "chevron-right", 18, "SubText", { Parent = box })

    -- Variant: "Primary" | "Danger" | nil.  Color: any Color3.
    local fill = config.Color or (config.Variant == "Danger" and rgb(220, 55, 65)) or nil
    if config.Variant == "Primary" or fill then
        if fill then
            themed[element.Card].BackgroundColor3 = nil
            element.Card.BackgroundColor3 = fill
        else
            themed[element.Card].BackgroundColor3 = nil
            element.Card.BackgroundColor3 = Color3.new(1, 1, 1)
            element.Shade:Destroy()
            accentGradient(element.Card, 15)
        end
        for _, child in ipairs({ element.TitleLabel, element.DescLabel }) do
            themed[child].TextColor3 = nil
            child.TextColor3 = Color3.new(1, 1, 1)
        end
        themed[image].ImageColor3 = nil
        image.ImageColor3 = Color3.new(1, 1, 1)
    else
        hover(element.Card)
    end

    local press = create("UIScale", { Parent = element.Card })
    local armed = false
    local original = element.TitleLabel.Text

    function element:Fire()
        if not self.Locked then
            safeCall(config.Callback)
        end
    end
    element.Card.Activated:Connect(function()
        if element.Locked then
            return
        end
        press.Scale = 0.98
        tween(press, { Scale = 1 }, 0.25)
        -- Confirm = true asks for a second press within 3 seconds
        if config.Confirm and not armed then
            armed = true
            original = element.TitleLabel.Text
            element.TitleLabel.Text = "Press again to confirm"
            task.delay(3, function()
                if armed then
                    armed = false
                    element.TitleLabel.Text = original
                end
            end)
            return
        end
        if armed then
            armed = false
            element.TitleLabel.Text = original
        end
        element:Fire()
    end)
    return element
end

function Elements:Toggle(config)
    config = config or {}
    local element = baseElement(self, config, "Toggle", 52)
    local track = rightBox(element, 40, 22)
    paint(track, { BackgroundColor3 = "Stroke" })
    local pill = UDim.new(1, 0)
    create("UICorner", { CornerRadius = pill, Parent = track })
    local fillOn = create("Frame", {
        Parent = track, Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1,
    }, { create("UICorner", { CornerRadius = pill }) })
    accentGradient(fillOn, 0)
    local knob = create("Frame", {
        Parent = track, ZIndex = 2,
        Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = Color3.new(1, 1, 1),
    }, { create("UICorner", { CornerRadius = pill }) })
    local value = config.Value == true

    local function render()
        tween(fillOn, { BackgroundTransparency = value and 0 or 1 }, 0.2)
        tween(knob, { Position = UDim2.fromOffset(value and 21 or 3, 3) }, 0.28, Enum.EasingStyle.Back)
    end

    function element:Set(newValue, silent)
        value = newValue == true
        render()
        if not silent then
            safeCall(config.Callback, value)
        end
    end
    function element:Get()
        return value
    end
    element.Card.Activated:Connect(function()
        if not element.Locked then
            element:Set(not value)
        end
    end)
    render()
    return element
end

function Elements:Slider(config)
    config = config or {}
    local range = config.Value or {}
    local min = range.Min or config.Min or 0
    local max = range.Max or config.Max or 100
    local step = config.Step or 1
    local suffix = config.Suffix or ""
    local value = range.Default or config.Default or min
    local element = baseElement(self, config, "Slider", 72)

    local box = rightBox(element, 62, 24, "TextBox")
    box.ClearTextOnFocus = false
    paint(box, { BackgroundColor3 = "Background", TextColor3 = "Text" })
    corner(6).Parent = box

    local hit = create("TextButton", {
        Parent = element.Card, LayoutOrder = 2,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 16),
    })
    local bar = create("Frame", {
        Parent = hit,
        Position = UDim2.new(0, 7, 0.5, -3),
        Size = UDim2.new(1, -14, 0, 6),
        Theme = { BackgroundColor3 = "Stroke" },
    }, { corner(3) })
    local fill = create("Frame", { Parent = bar, BackgroundColor3 = Color3.new(1, 1, 1) }, { corner(3) })
    accentGradient(fill, 0)
    create("Frame", {
        Parent = fill,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(1, 0.5),
        Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = Color3.new(1, 1, 1),
    }, { corner(7), stroke("Accent", 0.2) })

    local function snap(number)
        number = math.clamp(number, min, max)
        number = min + math.floor((number - min) / step + 0.5) * step
        -- trim floating point noise
        number = math.floor(number * 10000 + 0.5) / 10000
        return math.clamp(number, min, max)
    end

    local function render()
        local alpha = (max == min) and 0 or (value - min) / (max - min)
        tween(fill, { Size = UDim2.fromScale(alpha, 1) }, 0.1)
        box.Text = tostring(value) .. suffix
    end

    function element:Set(newValue, silent)
        local snapped = snap(tonumber(newValue) or value)
        local changed = snapped ~= value
        value = snapped
        render()
        if changed and not silent then
            safeCall(config.Callback, value)
        end
    end
    function element:Get()
        return value
    end

    local function fromInput(input)
        if element.Locked then
            return
        end
        local alpha = (input.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1)
        element:Set(min + (max - min) * math.clamp(alpha, 0, 1))
    end
    local page
    onDrag(hit, function(input)
        page = element.Card:FindFirstAncestorWhichIsA("ScrollingFrame")
        if page then
            page.ScrollingEnabled = false
        end
        fromInput(input)
    end, fromInput, function()
        if page then
            page.ScrollingEnabled = true
        end
    end)

    box.FocusLost:Connect(function()
        if not element.Locked then
            element:Set(tonumber((box.Text:match("-?[%d%.]+"))) or value)
        end
        render()
    end)

    value = snap(value)
    render()
    return element
end

function Elements:Input(config)
    config = config or {}
    local multiline = config.MultiLine == true
    local element = baseElement(self, config, "Input")
    local box = create("TextBox", {
        Parent = element.Card, LayoutOrder = 2,
        Size = UDim2.new(1, 0, 0, multiline and 80 or 32),
        ClearTextOnFocus = false,
        MultiLine = multiline,
        TextWrapped = true,
        ClipsDescendants = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = multiline and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
        PlaceholderText = config.Placeholder or "Type here...",
        Theme = { BackgroundColor3 = "Background", TextColor3 = "Text", PlaceholderColor3 = "SubText" },
    }, { corner(7), stroke(), padding(10, 6) })
    local value = tostring(config.Value or "")
    box.Text = value

    function element:Set(newValue, silent)
        value = tostring(newValue)
        if config.Numeric then
            value = tostring(tonumber(value) or "")
        end
        box.Text = value
        if not silent then
            safeCall(config.Callback, value)
        end
    end
    function element:Get()
        return value
    end
    box.FocusLost:Connect(function()
        if element.Locked then
            box.Text = value
        else
            element:Set(box.Text)
        end
    end)
    return element
end

function Elements:Dropdown(config)
    config = config or {}
    local multi = config.Multi == true
    local values = config.Values or {}
    local selected = {}
    local opened = false
    local element = baseElement(self, config, "Dropdown", 132)

    local button = rightBox(element, 122, 28, "TextButton")
    paint(button, { BackgroundColor3 = "Background", TextColor3 = "Text" })
    corner(7).Parent = button
    stroke().Parent = button
    local current = textLabel("", {
        Parent = button, AutomaticSize = Enum.AutomaticSize.None,
        Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -30, 1, 0),
        TextSize = 12, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local arrow = icon("chevron-down", 14, "SubText", { Parent = button, Position = UDim2.new(1, -20, 0, 7) })

    local menu = create("Frame", {
        Parent = element.Card, LayoutOrder = 2, Visible = false,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, { list(6) })
    local search = create("TextBox", {
        Parent = menu, LayoutOrder = 1,
        Visible = config.Search == true,
        Size = UDim2.new(1, 0, 0, 28),
        ClearTextOnFocus = false,
        PlaceholderText = "Search...",
        Theme = { BackgroundColor3 = "Background", TextColor3 = "Text", PlaceholderColor3 = "SubText" },
    }, { corner(7) })
    local scroller = create("ScrollingFrame", {
        Parent = menu, LayoutOrder = 2,
        BackgroundTransparency = 1,
        ScrollBarThickness = 2,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, { list(4) })

    local options = {}

    local function output()
        if multi then
            local result = {}
            for _, item in ipairs(values) do
                if selected[item] then
                    table.insert(result, item)
                end
            end
            return result
        end
        for _, item in ipairs(values) do
            if selected[item] then
                return item
            end
        end
        return nil
    end

    local function render()
        local names = {}
        for _, item in ipairs(values) do
            if selected[item] then
                table.insert(names, tostring(item))
            end
        end
        current.Text = #names > 0 and table.concat(names, ", ") or (config.Placeholder or "Select...")
        for item, option in pairs(options) do
            option.BackgroundColor3 = selected[item] and theme().Accent or theme().Background
            option.TextColor3 = selected[item] and Color3.new(1, 1, 1) or theme().Text
        end
    end
    themeListeners[scroller] = render
    scroller.Destroying:Connect(function()
        themeListeners[scroller] = nil
    end)

    local function setSelection(newValue)
        selected = {}
        if type(newValue) == "table" then
            for _, item in ipairs(newValue) do
                selected[item] = true
                if not multi then
                    break
                end
            end
        elseif newValue ~= nil then
            selected[newValue] = true
        end
    end

    local function toggleMenu(state)
        opened = state
        menu.Visible = state
        tween(arrow, { Rotation = state and 180 or 0 })
    end

    local function build()
        for _, option in pairs(options) do
            option:Destroy()
        end
        options = {}
        for index, item in ipairs(values) do
            local option = create("TextButton", {
                Parent = scroller, LayoutOrder = index,
                Size = UDim2.new(1, -4, 0, 28),
                Text = tostring(item),
                TextSize = 12,
            }, { corner(6) })
            option.Activated:Connect(function()
                if element.Locked then
                    return
                end
                if multi then
                    selected[item] = not selected[item] or nil
                else
                    selected = { [item] = true }
                    toggleMenu(false)
                end
                render()
                safeCall(config.Callback, output())
            end)
            options[item] = option
        end
        scroller.Size = UDim2.new(1, 0, 0, math.min(#values * 32, 160))
        render()
    end

    search:GetPropertyChangedSignal("Text"):Connect(function()
        local query = search.Text:lower()
        for item, option in pairs(options) do
            option.Visible = tostring(item):lower():find(query, 1, true) ~= nil
        end
    end)

    function element:Set(newValue, silent)
        setSelection(newValue)
        render()
        if not silent then
            safeCall(config.Callback, output())
        end
    end
    function element:Get()
        return output()
    end
    function element:Refresh(newValues)
        values = newValues
        local kept = {}
        for _, item in ipairs(values) do
            if selected[item] then
                kept[item] = true
            end
        end
        selected = kept
        build()
    end
    button.Activated:Connect(function()
        if not element.Locked then
            toggleMenu(not opened)
        end
    end)

    setSelection(config.Value)
    build()
    return element
end

function Elements:Colorpicker(config)
    config = config or {}
    local value = config.Default or Color3.fromRGB(99, 102, 241)
    local hue, sat, val = value:ToHSV()
    local useAlpha = config.Transparency ~= nil
    local element = baseElement(self, config, "Colorpicker", 52)
    element.Transparency = config.Transparency or 0

    local swatch = rightBox(element, 40, 24, "TextButton")
    corner(7).Parent = swatch
    stroke().Parent = swatch

    local panel = create("Frame", {
        Parent = element.Card, LayoutOrder = 2, Visible = false,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, { list(10) })

    -- saturation / value square
    local square = create("TextButton", {
        Parent = panel, LayoutOrder = 1,
        Size = UDim2.new(1, 0, 0, 120),
    }, { corner(8) })
    local function overlay(color, rotation)
        create("Frame", {
            Parent = square,
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = color,
        }, {
            corner(8),
            create("UIGradient", {
                Rotation = rotation,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, rotation == 0 and 0 or 1),
                    NumberSequenceKeypoint.new(1, rotation == 0 and 1 or 0),
                }),
            }),
        })
    end
    overlay(Color3.new(1, 1, 1), 0)
    overlay(Color3.new(0, 0, 0), 90)
    local cursor = create("Frame", {
        Parent = square, ZIndex = 3,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(12, 12),
        BackgroundTransparency = 1,
    }, { corner(6), create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }) })

    local function strip(order)
        local frame = create("TextButton", {
            Parent = panel, LayoutOrder = order,
            Size = UDim2.new(1, 0, 0, 14),
            BackgroundColor3 = Color3.new(1, 1, 1),
        }, { corner(7) })
        local knob = create("Frame", {
            Parent = frame, ZIndex = 2,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(8, 18),
            BackgroundColor3 = Color3.new(1, 1, 1),
        }, { corner(4), create("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.5 }) })
        return frame, knob
    end

    local hueBar, hueKnob = strip(2)
    local keypoints = {}
    for i = 0, 6 do
        table.insert(keypoints, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 % 1, 1, 1)))
    end
    create("UIGradient", { Parent = hueBar, Color = ColorSequence.new(keypoints) })

    local alphaBar, alphaKnob, alphaGradient
    if useAlpha then
        alphaBar, alphaKnob = strip(3)
        alphaGradient = create("UIGradient", {
            Parent = alphaBar,
            Color = ColorSequence.new(value),
        })
    end

    local fields = create("Frame", {
        Parent = panel, LayoutOrder = 4,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 28),
    }, { list(6, true) })
    local function field(order)
        return create("TextBox", {
            Parent = fields, LayoutOrder = order,
            Size = UDim2.new(0.5, -3, 1, 0),
            ClearTextOnFocus = false,
            Theme = { BackgroundColor3 = "Background", TextColor3 = "Text" },
        }, { corner(7) })
    end
    local hexBox, rgbBox = field(1), field(2)

    local function render()
        value = Color3.fromHSV(hue, sat, val)
        swatch.BackgroundColor3 = value
        swatch.BackgroundTransparency = element.Transparency
        square.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
        cursor.Position = UDim2.fromScale(sat, 1 - val)
        hueKnob.Position = UDim2.fromScale(hue, 0.5)
        if useAlpha then
            alphaGradient.Color = ColorSequence.new(value, theme().Background)
            alphaKnob.Position = UDim2.fromScale(element.Transparency, 0.5)
        end
        hexBox.Text = "#" .. value:ToHex():upper()
        rgbBox.Text = string.format("%d, %d, %d",
            math.floor(value.R * 255 + 0.5), math.floor(value.G * 255 + 0.5), math.floor(value.B * 255 + 0.5))
    end

    local function fire()
        safeCall(config.Callback, value, element.Transparency)
    end

    function element:Set(color, transparency, silent)
        hue, sat, val = color:ToHSV()
        self.Transparency = transparency or self.Transparency
        render()
        if not silent then
            fire()
        end
    end
    function element:Get()
        return value
    end

    local function dragArea(area, apply)
        local page
        local function move(input)
            if element.Locked then
                return
            end
            local x = math.clamp((input.Position.X - area.AbsolutePosition.X) / math.max(area.AbsoluteSize.X, 1), 0, 1)
            local y = math.clamp((input.Position.Y - area.AbsolutePosition.Y) / math.max(area.AbsoluteSize.Y, 1), 0, 1)
            apply(x, y)
            render()
            fire()
        end
        onDrag(area, function(input)
            page = element.Card:FindFirstAncestorWhichIsA("ScrollingFrame")
            if page then
                page.ScrollingEnabled = false
            end
            move(input)
        end, move, function()
            if page then
                page.ScrollingEnabled = true
            end
        end)
    end
    dragArea(square, function(x, y)
        sat, val = x, 1 - y
    end)
    dragArea(hueBar, function(x)
        hue = math.min(x, 0.999)
    end)
    if useAlpha then
        dragArea(alphaBar, function(x)
            element.Transparency = x
        end)
    end

    hexBox.FocusLost:Connect(function()
        local hex = hexBox.Text:gsub("#", "")
        if not element.Locked and #hex == 6 and not hex:find("%X") then
            element:Set(Color3.fromHex(hex))
        else
            render()
        end
    end)
    rgbBox.FocusLost:Connect(function()
        local r, g, b = rgbBox.Text:match("(%d+)%D+(%d+)%D+(%d+)")
        if not element.Locked and r then
            element:Set(Color3.fromRGB(math.min(tonumber(r), 255), math.min(tonumber(g), 255), math.min(tonumber(b), 255)))
        else
            render()
        end
    end)
    swatch.Activated:Connect(function()
        if not element.Locked then
            panel.Visible = not panel.Visible
        end
    end)

    render()
    return element
end

function Elements:Keybind(config)
    config = config or {}
    local value = config.Value
    if type(value) == "string" then
        value = value ~= "None" and Enum.KeyCode[value] or nil
    end
    local listening = false
    local element = baseElement(self, config, "Keybind", 92)
    local button = rightBox(element, 82, 26, "TextButton")
    paint(button, { BackgroundColor3 = "Background", TextColor3 = "Text" })
    corner(7).Parent = button
    stroke().Parent = button

    local function render()
        button.Text = listening and "..." or (value and value.Name or "None")
    end

    function element:Set(key)
        if type(key) == "string" then
            key = key ~= "None" and Enum.KeyCode[key] or nil
        end
        value = key
        render()
        safeCall(config.ChangedCallback, value)
    end
    function element:Get()
        return value
    end

    button.Activated:Connect(function()
        if not element.Locked then
            listening = true
            render()
        end
    end)
    local connection = UserInputService.InputBegan:Connect(function(input, processed)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then
            return
        end
        if listening then
            listening = false
            if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
                element:Set(nil)
            else
                element:Set(input.KeyCode)
            end
        elseif not processed and value and input.KeyCode == value and not element.Locked then
            safeCall(config.Callback, value)
        end
    end)
    element.Card.Destroying:Connect(function()
        connection:Disconnect()
    end)

    render()
    return element
end

function Elements:ProgressBar(config)
    config = config or {}
    local element = baseElement(self, config, "ProgressBar", 52)
    local percent = rightBox(element, 46, 20, "TextLabel")
    percent.BackgroundTransparency = 1
    paint(percent, { TextColor3 = "SubText" })
    local bar = create("Frame", {
        Parent = element.Card, LayoutOrder = 2,
        Size = UDim2.new(1, 0, 0, 6),
        Theme = { BackgroundColor3 = "Stroke" },
    }, { corner(3) })
    local fill = create("Frame", { Parent = bar, Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1) }, { corner(3) })
    accentGradient(fill, 0)
    local value = 0

    function element:Set(newValue)
        value = math.clamp(tonumber(newValue) or 0, 0, 100)
        percent.Text = math.floor(value + 0.5) .. "%"
        tween(fill, { Size = UDim2.fromScale(value / 100, 1) }, 0.3)
    end
    function element:Get()
        return value
    end
    element:Set(config.Value or 0)
    return element
end

function Elements:Code(config)
    config = config or {}
    local element = baseElement(self, { Title = config.Title or "Code" }, "Code", 40)
    local copy = rightBox(element, 28, 28, "TextButton")
    paint(copy, { BackgroundColor3 = "Background" })
    corner(7).Parent = copy
    icon("copy", 14, "SubText", { Parent = copy, Position = UDim2.fromOffset(7, 7) })
    local code = textLabel(config.Code or "", {
        Parent = element.Card, LayoutOrder = 2,
        TextSize = 12,
        BackgroundTransparency = 0,
        Theme = { BackgroundColor3 = "Background" },
    })
    fonted[code] = nil
    code.Font = Enum.Font.Code
    corner(7).Parent = code
    padding(10, 8).Parent = code

    function element:Set(text)
        code.Text = text
    end
    function element:Get()
        return code.Text
    end
    copy.Activated:Connect(function()
        local ok = copyText(code.Text)
        Library:Notify({ Title = ok and "Copied" or "Clipboard unavailable", Icon = "copy", Duration = 2 })
    end)
    return element
end

function Elements:Checkbox(config)
    config = config or {}
    local element = baseElement(self, config, "Checkbox", 34)
    local box = rightBox(element, 22, 22)
    corner(6).Parent = box
    stroke().Parent = box
    local mark = icon("check", 16, "Text", { Parent = box, Position = UDim2.fromOffset(3, 3) })
    themed[mark] = nil
    mark.ImageColor3 = Color3.new(1, 1, 1)
    local value = config.Value == true

    local function render()
        box.BackgroundColor3 = value and theme().Accent or theme().Background
        mark.Visible = value
    end
    themeListeners[box] = render
    box.Destroying:Connect(function()
        themeListeners[box] = nil
    end)

    function element:Set(newValue, silent)
        value = newValue == true
        render()
        if not silent then
            safeCall(config.Callback, value)
        end
    end
    function element:Get()
        return value
    end
    element.Card.Activated:Connect(function()
        if not element.Locked then
            element:Set(not value)
        end
    end)
    render()
    return element
end

function Elements:Segmented(config)
    config = config or {}
    local values = config.Values or {}
    local value = config.Value or values[1]
    local element = baseElement(self, config, "Segmented")
    local row = create("Frame", {
        Parent = element.Card, LayoutOrder = 2,
        Size = UDim2.new(1, 0, 0, 30),
        Theme = { BackgroundColor3 = "Background" },
    }, { corner(8), padding(3, 3), list(3, true) })
    local buttons = {}

    local function render()
        for item, button in pairs(buttons) do
            local active = item == value
            button.BackgroundTransparency = active and 0 or 1
            button.BackgroundColor3 = theme().Accent
            button.TextColor3 = active and Color3.new(1, 1, 1) or theme().SubText
        end
    end
    themeListeners[row] = render
    row.Destroying:Connect(function()
        themeListeners[row] = nil
    end)

    function element:Set(newValue, silent)
        if not buttons[newValue] then
            return
        end
        value = newValue
        render()
        if not silent then
            safeCall(config.Callback, value)
        end
    end
    function element:Get()
        return value
    end

    for index, item in ipairs(values) do
        local button = create("TextButton", {
            Parent = row, LayoutOrder = index,
            Size = UDim2.new(1 / #values, -3, 1, 0),
            Text = tostring(item), TextSize = 12,
        }, { corner(6) })
        button.Activated:Connect(function()
            if not element.Locked then
                element:Set(item)
            end
        end)
        buttons[item] = button
    end
    render()
    return element
end

function Elements:Stepper(config)
    config = config or {}
    local min, max = config.Min or 0, config.Max or 10
    local step = config.Step or 1
    local value = math.clamp(config.Value or min, min, max)
    local element = baseElement(self, config, "Stepper", 112)
    local holder = rightBox(element, 102, 28)
    holder.BackgroundTransparency = 1

    local function side(text, x)
        return create("TextButton", {
            Parent = holder, Text = text, TextSize = 16,
            Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(28, 28),
            Theme = { BackgroundColor3 = "Background", TextColor3 = "Text" },
        }, { corner(7), stroke() })
    end
    local minus, plus = side("-", 0), side("+", 74)
    local readout = create("TextLabel", {
        Parent = holder, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(28, 0), Size = UDim2.fromOffset(46, 28),
        Theme = { TextColor3 = "Text" },
    })

    function element:Set(newValue, silent)
        local nextValue = math.clamp(tonumber(newValue) or value, min, max)
        local changed = nextValue ~= value
        value = nextValue
        readout.Text = tostring(value)
        if changed and not silent then
            safeCall(config.Callback, value)
        end
    end
    function element:Get()
        return value
    end
    minus.Activated:Connect(function()
        if not element.Locked then
            element:Set(value - step)
        end
    end)
    plus.Activated:Connect(function()
        if not element.Locked then
            element:Set(value + step)
        end
    end)
    readout.Text = tostring(value)
    return element
end

-- A row of small buttons: Buttons = { { Title, Callback, Primary }, ... }
function Elements:ButtonGroup(config)
    config = config or {}
    local row = create("Frame", {
        Parent = self.Frame, LayoutOrder = nextOrder(self),
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34),
    }, { list(8, true) })
    local buttons = config.Buttons or {}
    for index, data in ipairs(buttons) do
        local button = create("TextButton", {
            Parent = row, LayoutOrder = index,
            Size = UDim2.new(1 / #buttons, -8 * (#buttons - 1) / #buttons, 1, 0),
            Text = data.Title or "Button",
            Theme = { BackgroundColor3 = data.Primary and "Accent" or "Element", TextColor3 = "Text" },
        }, { corner(8), stroke("Stroke", 0.4) })
        if data.Primary then
            themed[button].TextColor3 = nil
            button.TextColor3 = Color3.new(1, 1, 1)
        end
        button.Activated:Connect(function()
            safeCall(data.Callback)
        end)
    end
    return row
end

-- Big number card, e.g. kills, coins, ping.
function Elements:Stat(config)
    config = config or {}
    local element = baseElement(self, config, "Stat", 100)
    local readout = rightBox(element, 96, 28, "TextLabel")
    readout.BackgroundTransparency = 1
    readout.TextXAlignment = Enum.TextXAlignment.Right
    readout.TextSize = 20
    fonted[readout] = "Bold"
    readout.Font = font("Bold")
    paint(readout, { TextColor3 = "Accent" })
    local value = config.Value or 0
    function element:Set(newValue)
        value = newValue
        readout.Text = tostring(newValue)
    end
    function element:Get()
        return value
    end
    element:Set(value)
    return element
end

function Elements:Image(config)
    config = config or {}
    local image = create("ImageLabel", {
        Parent = self.Frame, LayoutOrder = nextOrder(self),
        Size = UDim2.new(1, 0, 0, config.Height or 120),
        ScaleType = Enum.ScaleType.Crop,
        Theme = { BackgroundColor3 = "Element" },
    }, { corner(10) })
    image.Image = config.Image or ""
    return image
end

local function copyOrFill(text, box, label)
    if copyText(text) then
        Library:Notify({ Title = label .. " copied", Type = "Success", Duration = 2 })
    else
        box:Set(text, true)
        Library:Notify({ Title = "Clipboard unavailable", Content = "The JSON was put in the box below. Copy it from there.", Type = "Warning", Duration = 4 })
    end
end

local function report(ok, successTitle, err)
    Library:Notify({
        Title = ok and successTitle or "Failed",
        Content = (not ok) and tostring(err) or nil,
        Type = ok and "Success" or "Error",
        Duration = 3,
    })
end

-- Theme picker, accent, shading, shadow, per-colour editor and JSON theme files.
function Elements:ThemeManager(config)
    config = config or {}
    local section = self:Section({ Title = config.Title or "Appearance", Icon = config.Icon or "palette", Opened = config.Opened })
    local syncing = false
    local function user(callback)
        return function(value)
            syncing = true
            callback(value)
            syncing = false
        end
    end

    local themeDropdown = section:Dropdown({
        Title = "Theme", Desc = "Pick a preset", Search = true,
        Values = Library:GetThemes(), Value = Library.ThemeName,
        Callback = user(function(name)
            if type(name) == "string" and name ~= Library.ThemeName then
                Library:SetTheme(name)
            end
        end),
    })
    local accent = section:Colorpicker({
        Title = "Accent color", Desc = "Overrides the accent of any theme",
        Default = theme().Accent,
        Callback = user(function(color)
            Library:SetAccent(color)
        end),
    })
    local shading = section:Slider({
        Title = "Shading", Desc = "Gradient strength. 0% is flat.", Suffix = "%", Step = 5,
        Value = { Min = 0, Max = 200, Default = math.floor(Library.Shading * 100 + 0.5) },
        Callback = user(function(percent)
            Library:SetShading(percent / 100)
        end),
    })
    local shadow = section:Toggle({
        Title = "Window shadow", Value = Library.Shadow,
        Callback = user(function(on)
            Library:SetShadow(on)
        end),
    })

    local editor = section:Section({ Title = "Edit theme colors", Icon = "pipette", Opened = false })
    local pickers = {}
    for _, key in ipairs(Library.ThemeKeys) do
        pickers[key] = editor:Colorpicker({
            Title = key, Default = theme()[key],
            Callback = user(function(color)
                Library:SetThemeColor(key, color)
            end),
        })
    end

    local files = section:Section({ Title = "Theme files (.json)", Icon = "file-json", Opened = false })
    local nameBox = files:Input({ Title = "Theme name", Placeholder = "My theme" })
    local saved = files:Dropdown({
        Title = "Saved themes", Placeholder = "None saved", Values = Library:GetSavedThemes(),
        Callback = function(name)
            if type(name) == "string" then
                nameBox:Set(name, true)
            end
        end,
    })
    local importBox = files:Input({ Title = "Theme JSON", Desc = "Paste a theme here, then press Import", Placeholder = "{...}" })
    local function chosen()
        local typed = cleanName(nameBox:Get())
        if typed ~= "" then
            return typed
        end
        local picked = saved:Get()
        return type(picked) == "string" and picked or ""
    end
    local function refreshSaved()
        saved:Refresh(Library:GetSavedThemes())
    end
    files:ButtonGroup({ Buttons = {
        { Title = "Save", Primary = true, Callback = function()
            local name = chosen()
            local ok, err = Library:SaveTheme(name)
            report(ok, "Saved theme " .. name, err)
            if ok then
                refreshSaved()
                saved:Set(name, true)
            end
        end },
        { Title = "Load", Callback = function()
            local name = chosen()
            local ok, err = Library:LoadTheme(name)
            report(ok, "Loaded theme " .. name, err)
        end },
        { Title = "Delete", Callback = function()
            local name = chosen()
            local ok, err = Library:DeleteTheme(name)
            report(ok, "Deleted theme " .. name, err)
            if ok then
                refreshSaved()
            end
        end },
    } })
    files:ButtonGroup({ Buttons = {
        { Title = "Copy JSON", Callback = function()
            copyOrFill(Library:ExportTheme(), importBox, "Theme JSON")
        end },
        { Title = "Import", Callback = function()
            local ok, result = Library:ImportTheme(importBox:Get())
            report(ok, "Imported " .. tostring(result), result)
        end },
    } })

    local known = #Library:GetThemes()
    Library:OnSettingsChanged(function()
        local names = Library:GetThemes()
        if #names ~= known then
            known = #names
            themeDropdown:Refresh(names)
        end
        themeDropdown:Set(Library.ThemeName, true)
        if syncing then
            return
        end
        accent:Set(theme().Accent, nil, true)
        for key, picker in pairs(pickers) do
            picker:Set(theme()[key], nil, true)
        end
        shading:Set(Library.Shading * 100, true)
        shadow:Set(Library.Shadow, true)
    end)
    return section
end

-- Save, load, delete configs as .json, plus auto-load, auto-save and copy/paste export.
function Elements:ConfigManager(config)
    config = config or {}
    local section = self:Section({ Title = config.Title or "Configs", Icon = config.Icon or "save", Opened = config.Opened })
    if not hasFiles() then
        section:Paragraph({
            Title = "No file access here",
            Desc = "Saving to files needs an environment with a file API. Copy and import still work.",
            Icon = "info",
        })
    end

    local nameBox = section:Input({ Title = "Config name", Placeholder = "default", Value = config.Default or "" })
    local saved = section:Dropdown({
        Title = "Saved configs", Placeholder = "None saved", Search = true, Values = Library:GetConfigs(),
        Callback = function(name)
            if type(name) == "string" then
                nameBox:Set(name, true)
            end
        end,
    })
    local function chosen()
        local typed = cleanName(nameBox:Get())
        if typed ~= "" then
            return typed
        end
        local picked = saved:Get()
        return type(picked) == "string" and picked or ""
    end
    local function refresh()
        saved:Refresh(Library:GetConfigs())
    end

    section:ButtonGroup({ Buttons = {
        { Title = "Save", Primary = true, Callback = function()
            local name = chosen()
            local ok, err = Library:SaveConfig(name)
            report(ok, "Saved " .. name, err)
            if ok then
                refresh()
                saved:Set(name, true)
            end
        end },
        { Title = "Load", Callback = function()
            local name = chosen()
            local ok, err = Library:LoadConfig(name)
            report(ok, "Loaded " .. name, err)
        end },
        { Title = "Delete", Callback = function()
            local name = chosen()
            local ok, err = Library:DeleteConfig(name)
            report(ok, "Deleted " .. name, err)
            if ok then
                refresh()
            end
        end },
    } })

    local autoLoad
    autoLoad = section:Toggle({
        Title = "Load this config on start", Desc = "Run AuroraUI:AutoLoad() at the end of your script",
        Value = Library:GetAutoLoad() ~= nil,
        Callback = function(on)
            local ok, err
            if on then
                local name = chosen()
                if name == "" then
                    ok, err = false, "enter a config name"
                else
                    ok, err = Library:SetAutoLoad(name)
                end
            else
                ok, err = Library:SetAutoLoad(nil)
            end
            if not ok then
                report(false, "", err)
                autoLoad:Set(not on, true)
            end
        end,
    })
    local autoSave
    autoSave = section:Toggle({
        Title = "Auto save", Desc = "Saves the named config whenever something changes",
        Value = Library.AutoSaveName ~= nil,
        Callback = function(on)
            local ok, err = true, nil
            if on then
                ok, err = Library:SetAutoSave(chosen())
            else
                Library:SetAutoSave(nil)
            end
            if not ok then
                report(false, "", err)
                autoSave:Set(false, true)
            end
        end,
    })

    local jsonBox = section:Input({ Title = "Config JSON", Desc = "Paste a config here, then press Import", Placeholder = "{...}" })
    section:ButtonGroup({ Buttons = {
        { Title = "Copy JSON", Callback = function()
            copyOrFill(Library:ExportConfig(), jsonBox, "Config JSON")
        end },
        { Title = "Import", Callback = function()
            local ok, err = Library:ImportConfig(jsonBox:Get())
            report(ok, "Config imported", err)
        end },
    } })
    return section
end

---------------------------------------------------------------------------
-- Premium: key-locked buttons, elements, sections and tabs
---------------------------------------------------------------------------
-- Like the key system below, this only gates the interface on the client.
-- It keeps honest users on the free tier; real protection needs a
-- KeyValidator that asks your own server.
local GOLD_LIGHT, GOLD_DEEP, GOLD_INK = rgb(253, 224, 71), rgb(245, 158, 11), rgb(66, 38, 0)
local OK_GREEN, BAD_RED = rgb(74, 222, 128), rgb(248, 113, 113)

local function goldGradient(instance, rotation)
    return create("UIGradient", {
        Parent = instance,
        Rotation = rotation or 25,
        Color = ColorSequence.new(GOLD_LIGHT, GOLD_DEEP),
    })
end

local function trim(text)
    return (tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function maskKey(key)
    key = tostring(key or "")
    if #key <= 4 then
        return string.rep("*", #key)
    end
    return key:sub(1, 2) .. string.rep("*", math.min(#key - 4, 10)) .. key:sub(-2)
end

local function premiumFile()
    local cfg = premium.Config or {}
    return Library.Folder .. "/" .. (cfg.FileName or "premium") .. ".txt"
end

local function premiumAccepts(key)
    local cfg = premium.Config
    if not cfg then
        return false
    end
    if cfg.KeyValidator then
        local ok, result = pcall(cfg.KeyValidator, key)
        return ok and result == true
    end
    local accepted = cfg.Key
    if type(accepted) ~= "table" then
        accepted = { accepted }
    end
    for _, candidate in ipairs(accepted) do
        if candidate ~= nil and key == candidate then
            return true
        end
    end
    return false
end

local function setPremiumState(state)
    state = state == true
    if premium.Unlocked == state then
        return
    end
    premium.Unlocked = state
    local hooks = {}
    for _, hook in pairs(premium.Hooks) do
        table.insert(hooks, hook)
    end
    for _, hook in ipairs(hooks) do
        pcall(hook, state)
    end
    local listeners = {}
    for _, listener in ipairs(premium.Listeners) do
        table.insert(listeners, listener)
    end
    for _, listener in ipairs(listeners) do
        safeCall(listener, state)
    end
    if state and premium.Config then
        safeCall(premium.Config.OnUnlock)
    end
end

-- Set up (or replace) the premium rules. Re-uses a saved key when it is still valid.
--   Key / KeyValidator, SaveKey (default true), FileName, Title, Description,
--   Perks = { "..." }, GetKeyLink, MaxAttempts (5), Cooldown (30 s), OnUnlock
function Library:SetPremium(config)
    premium.Config = type(config) == "table" and config or {}
    premium.Failures, premium.BlockedUntil, premium.Key = 0, 0, nil
    setPremiumState(false)
    if premium.Config.SaveKey ~= false and hasFiles() then
        local ok, saved = pcall(function()
            local path = premiumFile()
            return isfile(path) and readfile(path) or nil
        end)
        saved = ok and trim(saved) or ""
        if saved ~= "" and premiumAccepts(saved) then
            premium.Key = saved
            setPremiumState(true)
        end
    end
    return premium.Unlocked
end

function Library:IsPremium()
    return premium.Unlocked
end

-- Returns ok, message. May yield when your KeyValidator does.
function Library:UnlockPremium(key)
    if not premium.Config then
        return false, "Premium is not set up."
    end
    if premium.Unlocked then
        return true, "Premium is already unlocked."
    end
    local now = os.clock()
    if now < premium.BlockedUntil then
        return false, ("Too many attempts. Try again in %ds."):format(math.ceil(premium.BlockedUntil - now))
    end
    key = trim(key)
    if key == "" then
        return false, "Enter your key first."
    end
    if premiumAccepts(key) then
        premium.Failures = 0
        premium.Key = key
        if premium.Config.SaveKey ~= false and hasFiles() then
            pcall(function()
                ensureFolder()
                writefile(premiumFile(), key)
            end)
        end
        setPremiumState(true)
        return true, "Premium unlocked."
    end
    premium.Failures = premium.Failures + 1
    if premium.Failures >= (premium.Config.MaxAttempts or 5) then
        local wait = premium.Config.Cooldown or 30
        premium.Failures = 0
        premium.BlockedUntil = os.clock() + wait
        return false, ("Too many attempts. Try again in %ds."):format(wait)
    end
    return false, "That key is not valid."
end

-- Re-locks everything. forget = false keeps the saved key file.
function Library:LockPremium(forget)
    premium.Key = nil
    if forget ~= false and hasFiles() then
        pcall(function()
            local path = premiumFile()
            if isfile(path) then
                if type(delfile) == "function" then
                    delfile(path)
                else
                    writefile(path, "")
                end
            end
        end)
    end
    setPremiumState(false)
end

function Library:OnPremiumChanged(callback)
    table.insert(premium.Listeners, callback)
    return {
        Disconnect = function()
            for index, listener in ipairs(premium.Listeners) do
                if listener == callback then
                    table.remove(premium.Listeners, index)
                    break
                end
            end
        end,
    }
end

-- Opens the key prompt on a window (the newest one when none is given).
function Library:PromptPremium(window, options)
    window = window or self.Windows[#self.Windows]
    if window and window.PremiumPrompt then
        return window:PremiumPrompt(options)
    end
    self:Notify({ Title = "Premium locked", Content = "Enter your premium key to use this.", Type = "Warning", Duration = 3 })
end

-- Runs callback now when premium is unlocked, otherwise asks for the key and runs it after.
function Library:RequirePremium(callback, window)
    if premium.Unlocked then
        safeCall(callback)
        return true
    end
    self:PromptPremium(window, { Callback = callback })
    return false
end

local function premiumLabel(value)
    if type(value) == "string" and value ~= "" then
        return value:upper()
    end
    return "PREMIUM"
end

local function blockedBy(gates)
    if premium.Unlocked then
        return false
    end
    for _, gate in ipairs(gates) do
        if gate.Required then
            return true
        end
    end
    return false
end

local function shake(frame)
    local origin = frame.Position
    task.spawn(function()
        for _, dx in ipairs({ 9, -9, 6, -6, 0 }) do
            tween(frame, { Position = UDim2.new(origin.X.Scale, origin.X.Offset + dx, origin.Y.Scale, origin.Y.Offset) }, 0.05)
            task.wait(0.05)
        end
    end)
end

local function premiumPill(parent, text, onClick)
    local pill = create("TextButton", {
        Parent = parent,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 3),
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 22),
        BackgroundColor3 = Color3.new(1, 1, 1),
    }, {
        corner(11), padding(8, 0),
        list(4, true, { VerticalAlignment = Enum.VerticalAlignment.Center }),
    })
    goldGradient(pill)
    local mark = icon("lock", 11, "Text", { Parent = pill, LayoutOrder = 1 })
    themed[mark] = nil
    mark.ImageColor3 = GOLD_INK
    create("TextLabel", {
        Parent = pill, LayoutOrder = 2, BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0),
        Text = text, TextSize = 10, TextColor3 = GOLD_INK, Weight = "Bold",
    })
    if onClick then
        pill.Activated:Connect(onClick)
    end
    return pill
end

-- A full-width "locked" strip with the gold pill on the right.
local function lockBar(parent, text, labelText, size, onClick)
    local bar = create("TextButton", {
        Parent = parent, Visible = false, ZIndex = 5,
        Size = size or UDim2.new(1, 0, 1, 0),
        Theme = { BackgroundColor3 = "Element" },
    }, {
        corner(10),
        create("UIStroke", { Color = GOLD_DEEP, Transparency = 0.55, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
    })
    local mark = icon("lock", 16, "Text", { Parent = bar, Position = UDim2.new(0, 12, 0.5, -8) })
    themed[mark] = nil
    mark.ImageColor3 = GOLD_DEEP
    textLabel(text, {
        Parent = bar, AutomaticSize = Enum.AutomaticSize.None,
        Position = UDim2.fromOffset(36, 0),
        Size = UDim2.new(1, -(36 + 40 + #labelText * 7), 1, 0),
        TextSize = 12, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd,
        Theme = { TextColor3 = "SubText" },
    })
    local pill = premiumPill(bar, labelText, onClick)
    pill.AnchorPoint = Vector2.new(1, 0.5)
    pill.Position = UDim2.new(1, -10, 0.5, 0)
    bar.Activated:Connect(onClick)
    return bar
end

-- Cards built with baseElement: keep the title, hide the controls, add the pill.
local function premiumCard(element, text, window, gate)
    local card, header, column = element.Card, element.Header, element.Column
    local columnSize = column.Size
    local active = false
    local hidden = {}
    local function prompt()
        Library:PromptPremium(window)
    end

    local goldStroke = create("UIStroke", {
        Parent = card, Enabled = false, Color = GOLD_DEEP, Transparency = 0.6,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
    local pill = premiumPill(header, text, prompt)
    pill.Visible = false
    -- the card is laid out by a UIListLayout, so the click catcher lives in the header
    local overlay = create("TextButton", {
        Parent = header, ZIndex = 5, Visible = false,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(-12, -10),
        Size = UDim2.new(1, 24, 1, 20),
    })
    overlay.Activated:Connect(prompt)
    overlay.MouseEnter:Connect(function()
        tween(goldStroke, { Transparency = 0.1 }, 0.15)
    end)
    overlay.MouseLeave:Connect(function()
        tween(goldStroke, { Transparency = 0.6 }, 0.2)
    end)

    local function lockDown()
        if active then
            return
        end
        active = true
        hidden = {}
        for _, child in ipairs(card:GetChildren()) do
            if child:IsA("GuiObject") and child ~= header then
                hidden[child] = child.Visible
                child.Visible = false
            end
        end
        for _, child in ipairs(header:GetChildren()) do
            if child:IsA("GuiObject") and child ~= column and child ~= element.HeaderIcon
                and child ~= pill and child ~= overlay then
                hidden[child] = child.Visible
                child.Visible = false
            end
        end
        column.Size = UDim2.new(1, -(element.ColumnOffset + 30 + #text * 7 + 12), 0, 0)
        goldStroke.Enabled = true
        pill.Visible = true
        overlay.Visible = true
        element.TitleLabel.TextTransparency = 0.3
        element.DescLabel.TextTransparency = 0.5
    end
    local function liftUp()
        if not active then
            return
        end
        active = false
        for child, wasVisible in pairs(hidden) do
            if child.Parent then
                child.Visible = wasVisible
            end
        end
        hidden = {}
        column.Size = columnSize
        goldStroke.Enabled = false
        pill.Visible = false
        overlay.Visible = false
        local fade = element.Locked and 0.55 or 0
        element.TitleLabel.TextTransparency = fade
        element.DescLabel.TextTransparency = fade
    end
    local function refresh()
        if gate.Required and not premium.Unlocked then
            lockDown()
        else
            liftUp()
        end
    end

    function element:SetPremium(required)
        gate.Required = required ~= false
        refresh()
    end
    track(premium.Hooks, card, refresh)
    refresh()
end

-- Collapsible sections: the body is swapped for a locked strip.
local function premiumSection(section, text, window, gate, startOpen)
    local body = section.Frame
    local holder = body.Parent
    local wantOpen = startOpen
    local originalSetOpened = section.SetOpened
    local banner = lockBar(holder, "Unlock Premium to use this section", text, UDim2.new(1, 0, 0, 40), function()
        Library:PromptPremium(window)
    end)
    banner.LayoutOrder = 3
    local function refresh()
        local locked = gate.Required and not premium.Unlocked
        banner.Visible = locked
        body.Visible = wantOpen and not locked
    end
    function section:SetOpened(value)
        wantOpen = value
        originalSetOpened(self, value)
        refresh()
    end
    function section:SetPremium(required)
        gate.Required = required ~= false
        refresh()
    end
    track(premium.Hooks, banner, refresh)
    refresh()
end

-- Bare instances (ButtonGroup, Image): children are hidden behind one locked strip.
local function premiumBare(instance, text, window, gate)
    local active = false
    local hidden = {}
    local bar = lockBar(instance, "Premium - click to unlock", text, nil, function()
        Library:PromptPremium(window)
    end)
    local function refresh()
        local locked = gate.Required and not premium.Unlocked
        if locked and not active then
            active = true
            hidden = {}
            for _, child in ipairs(instance:GetChildren()) do
                if child:IsA("GuiObject") and child ~= bar then
                    hidden[child] = child.Visible
                    child.Visible = false
                end
            end
            bar.Visible = true
        elseif not locked and active then
            active = false
            for child, wasVisible in pairs(hidden) do
                if child.Parent then
                    child.Visible = wasVisible
                end
            end
            hidden = {}
            bar.Visible = false
        end
    end
    track(premium.Hooks, bar, refresh)
    refresh()
end

-- Tabs: a lock icon in the sidebar and a "this tab is premium" page instead of the content.
local function premiumTab(window, tab, button, page, content, titleLabel, gate)
    local text = tab.Title
    local lockPage = create("Frame", {
        Parent = content, Visible = false,
        BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
    })
    local card = create("Frame", {
        Parent = lockPage,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, -40, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        Theme = { BackgroundColor3 = "Element" },
    }, {
        corner(14),
        create("UIStroke", { Color = GOLD_DEEP, Transparency = 0.55, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
        create("UISizeConstraint", { MaxSize = Vector2.new(320, 10000) }),
        padding(18),
        list(8, false, { HorizontalAlignment = Enum.HorizontalAlignment.Center }),
    })
    local badge = create("Frame", {
        Parent = card, LayoutOrder = 1,
        Size = UDim2.fromOffset(52, 52), BackgroundColor3 = Color3.new(1, 1, 1),
    }, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    goldGradient(badge)
    local badgeIcon = icon("lock", 24, "Text", { Parent = badge, Position = UDim2.fromOffset(14, 14) })
    themed[badgeIcon] = nil
    badgeIcon.ImageColor3 = GOLD_INK
    textLabel(text .. " is Premium", {
        Parent = card, LayoutOrder = 2, Weight = "Bold", TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    local cfg = premium.Config or {}
    textLabel(cfg.TabDescription or "Enter your key to unlock this tab and everything inside it.", {
        Parent = card, LayoutOrder = 3, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Center,
        Theme = { TextColor3 = "SubText" },
    })
    local unlock = create("TextButton", {
        Parent = card, LayoutOrder = 4,
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Color3.new(1, 1, 1),
        Text = "Unlock with key", TextColor3 = GOLD_INK, Weight = "Bold",
    }, { corner(8) })
    goldGradient(unlock)
    unlock.Activated:Connect(function()
        Library:PromptPremium(window)
    end)

    local mark = icon("lock", 12, "Text", {
        Parent = button,
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -9, 0.5, 0),
    })
    themed[mark] = nil
    mark.ImageColor3 = GOLD_DEEP

    local function locked()
        return gate.Required and not premium.Unlocked
    end
    function tab.SetPageVisible(active)
        local isLocked = locked()
        page.Visible = active and not isLocked
        lockPage.Visible = active and isLocked
    end
    local function refresh()
        local isLocked = locked()
        mark.Visible = isLocked
        titleLabel.Size = UDim2.new(1, isLocked and -56 or -38, 1, 0)
        tab.SetPageVisible(tab.Active)
    end
    function tab:SetPremium(required)
        gate.Required = required ~= false
        refresh()
    end
    tab.PremiumGates = { gate }
    track(premium.Hooks, lockPage, refresh)
    refresh()
end

-- The key prompt (a modal inside the window).
local function premiumPrompt(window, parent, options)
    options = options or {}
    if premium.Unlocked then
        Library:Notify({ Title = "Premium is already active", Duration = 2 })
        return
    end
    local cfg = premium.Config
    if not cfg then
        Library:Notify({ Title = "Premium is not set up", Content = "This script has no premium keys configured.", Type = "Warning", Duration = 4 })
        return
    end
    if window.PromptOpen then
        return
    end
    window.PromptOpen = true

    local shade = create("TextButton", {
        Parent = parent, ZIndex = 20,
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1,
    }, { corner(14) })
    tween(shade, { BackgroundTransparency = 0.4 })
    local card = create("Frame", {
        Parent = shade, Active = true,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(320, 0), AutomaticSize = Enum.AutomaticSize.Y,
        Theme = { BackgroundColor3 = "Background" },
    }, {
        corner(14),
        create("UIStroke", { Color = GOLD_DEEP, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
        padding(16), list(10),
    })
    local pop = create("UIScale", { Parent = card, Scale = 0.85 })
    tween(pop, { Scale = 1 }, 0.3, Enum.EasingStyle.Back)

    local head = create("Frame", {
        Parent = card, LayoutOrder = 1,
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44),
    })
    local badge = create("Frame", {
        Parent = head, Size = UDim2.fromOffset(44, 44), BackgroundColor3 = Color3.new(1, 1, 1),
    }, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    goldGradient(badge)
    local crown = icon("crown", 22, "Text", { Parent = badge, Position = UDim2.fromOffset(11, 11) })
    themed[crown] = nil
    crown.ImageColor3 = GOLD_INK
    textLabel(cfg.Title or "Unlock Premium", {
        Parent = head, Weight = "Bold", TextSize = 16,
        AutomaticSize = Enum.AutomaticSize.None,
        Position = UDim2.fromOffset(56, 0), Size = UDim2.new(1, -86, 1, 0),
        TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local closeX = create("TextButton", {
        Parent = head, BackgroundTransparency = 1,
        Position = UDim2.new(1, -24, 0, 0), Size = UDim2.fromOffset(24, 24),
    })
    icon("x", 16, "SubText", { Parent = closeX, Position = UDim2.fromOffset(4, 4) })

    textLabel(cfg.Description or "Enter your key to unlock every premium feature.", {
        Parent = card, LayoutOrder = 2, TextSize = 12, Theme = { TextColor3 = "SubText" },
    })
    if type(cfg.Perks) == "table" and #cfg.Perks > 0 then
        local perks = create("Frame", {
            Parent = card, LayoutOrder = 3, BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        }, { list(4) })
        for index, perk in ipairs(cfg.Perks) do
            local row = create("Frame", {
                Parent = perks, LayoutOrder = index,
                BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18),
            })
            local tick = icon("check", 14, "Text", { Parent = row, Position = UDim2.fromOffset(0, 2) })
            themed[tick] = nil
            tick.ImageColor3 = OK_GREEN
            textLabel(perk, {
                Parent = row, AutomaticSize = Enum.AutomaticSize.None,
                Position = UDim2.fromOffset(22, 0), Size = UDim2.new(1, -22, 1, 0),
                TextSize = 12, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd,
            })
        end
    end

    local box = create("TextBox", {
        Parent = card, LayoutOrder = 4,
        Size = UDim2.new(1, 0, 0, 36),
        ClearTextOnFocus = false, PlaceholderText = "Premium key...",
        Theme = { BackgroundColor3 = "Element", TextColor3 = "Text", PlaceholderColor3 = "SubText" },
    }, { corner(8), stroke(), padding(10, 0) })
    local status = textLabel("", { Parent = card, LayoutOrder = 5, TextSize = 12, Visible = false })
    themed[status] = nil

    local row = create("Frame", {
        Parent = card, LayoutOrder = 6,
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34),
    }, { list(8, true) })
    local count = cfg.GetKeyLink and 3 or 2
    local function cardButton(text, order, gold)
        local props = {
            Parent = row, LayoutOrder = order,
            Size = UDim2.new(1 / count, -8 * (count - 1) / count, 1, 0),
            Text = text,
        }
        if gold then
            props.BackgroundColor3 = Color3.new(1, 1, 1)
            props.TextColor3 = GOLD_INK
            props.Weight = "Bold"
        else
            props.Theme = { BackgroundColor3 = "Element", TextColor3 = "Text" }
        end
        local button = create("TextButton", props, { corner(8) })
        if gold then
            goldGradient(button)
        end
        return button
    end
    local linkButton = cfg.GetKeyLink and cardButton("Get Key", 1, false)
    local cancel = cardButton("Cancel", cfg.GetKeyLink and 2 or 1, false)
    local unlock = cardButton("Unlock", cfg.GetKeyLink and 3 or 2, true)

    local function close()
        window.PromptOpen = false
        if shade.Parent then
            shade:Destroy()
        end
    end
    local busy = false
    -- unlocked some other way (another prompt, the redeem card, a script): close this one
    track(premium.Hooks, shade, function(state)
        if state and not busy then
            close()
        end
    end)
    local function submit()
        if busy then
            return
        end
        busy = true
        status.Visible = true
        status.TextColor3 = theme().SubText
        status.Text = "Checking..."
        local ok, message = Library:UnlockPremium(box.Text)
        if shade.Parent then
            status.Text = message
            if ok then
                status.TextColor3 = OK_GREEN
                task.wait(0.7)
                close()
            else
                status.TextColor3 = BAD_RED
                shake(card)
            end
        end
        busy = false
        if ok then
            Library:Notify({
                Title = "Premium unlocked", Content = "Every premium feature is now available.",
                Type = "Success", Icon = "crown", Duration = 4,
            })
            safeCall(options.Callback)
        end
    end
    unlock.Activated:Connect(submit)
    box.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            submit()
        end
    end)
    cancel.Activated:Connect(close)
    closeX.Activated:Connect(close)
    shade.Activated:Connect(close)
    if linkButton then
        linkButton.Activated:Connect(function()
            status.Visible = true
            status.TextColor3 = theme().SubText
            status.Text = copyText(cfg.GetKeyLink) and "Link copied to clipboard." or cfg.GetKeyLink
        end)
    end
    pcall(function()
        box:CaptureFocus()
    end)
    return { Close = close }
end

-- Inline "redeem your key" card: perks, a key box and the current state.
function Elements:PremiumCard(config)
    config = config or {}
    local cfg = premium.Config or {}
    local frame = create("Frame", {
        Parent = self.Frame, LayoutOrder = nextOrder(self),
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Color3.new(1, 1, 1),
    }, {
        corner(12),
        create("UIStroke", { Color = GOLD_DEEP, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
        padding(14), list(8),
    })
    create("UIGradient", {
        Parent = frame, Rotation = 35,
        Color = ColorSequence.new(rgb(62, 47, 14), rgb(30, 24, 11)),
    })
    local soft = rgb(226, 214, 178)

    local head = create("Frame", {
        Parent = frame, LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26),
    })
    local crown = icon(config.Icon or "crown", 20, "Text", { Parent = head, Position = UDim2.fromOffset(0, 3) })
    themed[crown] = nil
    crown.ImageColor3 = GOLD_LIGHT
    local title = textLabel(config.Title or "AuroraUI Premium", {
        Parent = head, Weight = "Bold", TextSize = 15,
        AutomaticSize = Enum.AutomaticSize.None,
        Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -108, 1, 0),
        TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    themed[title] = nil
    title.TextColor3 = GOLD_LIGHT
    local chip = create("TextLabel", {
        Parent = head, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(66, 20), TextSize = 10, Weight = "Bold",
        BackgroundColor3 = rgb(96, 74, 24), TextColor3 = GOLD_LIGHT, Text = "LOCKED",
    }, { corner(10) })

    local desc = textLabel(config.Desc or cfg.Description or "Enter your key to unlock every premium feature.", {
        Parent = frame, LayoutOrder = 2, TextSize = 12,
    })
    themed[desc] = nil
    desc.TextColor3 = soft
    local perkList = config.Perks or cfg.Perks
    if type(perkList) == "table" and #perkList > 0 then
        local perks = create("Frame", {
            Parent = frame, LayoutOrder = 3, BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        }, { list(3) })
        for index, perk in ipairs(perkList) do
            local row = create("Frame", {
                Parent = perks, LayoutOrder = index,
                BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18),
            })
            local tick = icon("check", 14, "Text", { Parent = row, Position = UDim2.fromOffset(0, 2) })
            themed[tick] = nil
            tick.ImageColor3 = OK_GREEN
            local line = textLabel(perk, {
                Parent = row, AutomaticSize = Enum.AutomaticSize.None,
                Position = UDim2.fromOffset(22, 0), Size = UDim2.new(1, -22, 1, 0),
                TextSize = 12, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd,
            })
            themed[line] = nil
            line.TextColor3 = soft
        end
    end

    local redeemRow = create("Frame", {
        Parent = frame, LayoutOrder = 4, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34),
    })
    local box = create("TextBox", {
        Parent = redeemRow, Size = UDim2.new(1, -92, 1, 0),
        ClearTextOnFocus = false, PlaceholderText = "Paste your key...",
        BackgroundColor3 = rgb(24, 19, 9), TextColor3 = Color3.new(1, 1, 1),
        PlaceholderColor3 = rgb(150, 135, 95),
    }, {
        corner(8), padding(10, 0),
        create("UIStroke", { Color = GOLD_DEEP, Transparency = 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
    })
    local redeem = create("TextButton", {
        Parent = redeemRow, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 84, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1),
        Text = "Redeem", TextColor3 = GOLD_INK, Weight = "Bold",
    }, { corner(8) })
    goldGradient(redeem)

    local activeRow = create("Frame", {
        Parent = frame, LayoutOrder = 4, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34), Visible = false,
    })
    local keyLabel = create("TextLabel", {
        Parent = activeRow, BackgroundTransparency = 1,
        Size = UDim2.new(1, -110, 1, 0), TextXAlignment = Enum.TextXAlignment.Left,
        TextSize = 12, TextColor3 = soft, Text = "",
    })
    local release = create("TextButton", {
        Parent = activeRow, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 100, 1, 0), BackgroundColor3 = rgb(96, 74, 24),
        Text = "Deactivate", TextColor3 = GOLD_LIGHT,
    }, { corner(8) })

    local status = textLabel("", { Parent = frame, LayoutOrder = 5, TextSize = 12, Visible = false })
    themed[status] = nil
    status.TextColor3 = soft

    local function refresh()
        local on = premium.Unlocked
        redeemRow.Visible = not on
        activeRow.Visible = on
        chip.Text = on and "ACTIVE" or "LOCKED"
        chip.BackgroundColor3 = on and OK_GREEN or rgb(96, 74, 24)
        chip.TextColor3 = on and rgb(8, 48, 24) or GOLD_LIGHT
        keyLabel.Text = "Key  " .. maskKey(premium.Key)
        if on then
            status.Visible = false
        end
    end
    track(premium.Hooks, frame, refresh)
    refresh()

    local busy = false
    local function submit()
        if busy then
            return
        end
        busy = true
        status.Visible = true
        status.TextColor3 = soft
        status.Text = "Checking..."
        local ok, message = Library:UnlockPremium(box.Text)
        if frame.Parent then
            status.Text = message
            status.TextColor3 = ok and OK_GREEN or BAD_RED
            status.Visible = not ok
        end
        busy = false
        if ok then
            Library:Notify({
                Title = "Premium unlocked", Content = "Every premium feature is now available.",
                Type = "Success", Icon = "crown", Duration = 4,
            })
        end
    end
    redeem.Activated:Connect(submit)
    box.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            submit()
        end
    end)
    release.Activated:Connect(function()
        Library:LockPremium()
        Library:Notify({ Title = "Premium deactivated", Content = "Your saved key was removed.", Duration = 3 })
    end)

    return {
        Card = frame,
        SetVisible = function(_, visible)
            frame.Visible = visible
        end,
        Destroy = function()
            frame:Destroy()
        end,
    }
end

-- Wrap element constructors: `Premium = true` (or a label such as "VIP") locks one
-- element; containers (sections, premium tabs) pass the lock down to what they hold.
local function gatedConfig(config, gates)
    local copy = {}
    for key, value in pairs(config) do
        copy[key] = value
    end
    for _, key in ipairs({ "Callback", "ChangedCallback" }) do
        local callback = config[key]
        if type(callback) == "function" then
            copy[key] = function(...)
                if blockedBy(gates) then
                    return
                end
                return callback(...)
            end
        end
    end
    if type(config.Buttons) == "table" then
        copy.Buttons = {}
        for index, data in ipairs(config.Buttons) do
            local entry = {}
            for key, value in pairs(data) do
                entry[key] = value
            end
            local callback = data.Callback
            if type(callback) == "function" then
                entry.Callback = function(...)
                    if blockedBy(gates) then
                        return
                    end
                    return callback(...)
                end
            end
            copy.Buttons[index] = entry
        end
    end
    return copy
end

local PREMIUM_READY = {
    "Section", "Paragraph", "Button", "Toggle", "Slider", "Input", "Dropdown", "Colorpicker",
    "Keybind", "ProgressBar", "Code", "Checkbox", "Segmented", "Stepper", "ButtonGroup", "Stat", "Image",
}
for _, name in ipairs(PREMIUM_READY) do
    local original = Elements[name]
    Elements[name] = function(self, config, ...)
        local request = type(config) == "table" and config.Premium or nil
        if request == false then
            request = nil
        end
        local gates = {}
        for _, gate in ipairs(self.PremiumGates or {}) do
            table.insert(gates, gate)
        end
        local ownGate
        if request then
            ownGate = { Required = true }
            table.insert(gates, ownGate)
        end
        local options = config
        if #gates > 0 and type(config) == "table" then
            options = gatedConfig(config, gates)
        end
        local result = original(self, options, ...)
        if #gates == 0 or result == nil then
            return result
        end

        local text = premiumLabel(request)
        if typeof(result) == "Instance" then
            if ownGate then
                premiumBare(result, text, self.Window, ownGate)
            end
        elseif result.SetOpened and result.Frame then
            result.PremiumGates = gates
            if ownGate then
                premiumSection(result, text, self.Window, ownGate, config.Opened ~= false)
            end
        elseif result.Header then
            result.IsPremiumBlocked = function()
                return blockedBy(gates)
            end
            for _, method in ipairs({ "Set", "Fire" }) do
                local inner = result[method]
                if type(inner) == "function" then
                    result[method] = function(element, ...)
                        if blockedBy(gates) then
                            return
                        end
                        return inner(element, ...)
                    end
                end
            end
            if ownGate then
                premiumCard(result, text, self.Window, ownGate)
            end
        end
        return result
    end
end

---------------------------------------------------------------------------
-- Key system
---------------------------------------------------------------------------
-- Note: a client-side key check only gates the UI. It is NOT real security.
local function runKeySystem(config, windowTitle)
    local keyFile = Library.Folder .. "/" .. (config.FileName or "key") .. ".txt"

    local function validate(key)
        if config.KeyValidator then
            local ok, result = pcall(config.KeyValidator, key)
            return ok and result == true
        end
        local accepted = config.Key
        if type(accepted) ~= "table" then
            accepted = { accepted }
        end
        for _, candidate in ipairs(accepted) do
            if key == candidate then
                return true
            end
        end
        return false
    end

    if config.SaveKey and hasFiles() then
        local ok, saved = pcall(function()
            return isfile(keyFile) and readfile(keyFile) or nil
        end)
        if ok and saved and validate(saved) then
            return true
        end
    end

    local gui = newScreen("AuroraUI_KeySystem", 150)
    local result = nil

    local card = create("Frame", {
        Parent = gui,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(320, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Theme = { BackgroundColor3 = "Background" },
    }, { corner(14), stroke(), padding(18), list(10) })
    local scale = create("UIScale", { Parent = card, Scale = 0.85 })
    tween(scale, { Scale = 1 }, 0.35, Enum.EasingStyle.Back)

    local head = create("Frame", {
        Parent = card, LayoutOrder = 1,
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24),
    })
    icon(config.Icon or "key-round", 20, "Accent", { Parent = head, Position = UDim2.fromOffset(0, 2) })
    textLabel(config.Title or (windowTitle .. " - Key System"), {
        Parent = head, Weight = "Bold", TextSize = 15,
        AutomaticSize = Enum.AutomaticSize.None,
        Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -58, 1, 0),
        TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false,
    })
    local close = create("TextButton", {
        Parent = head, BackgroundTransparency = 1,
        Position = UDim2.new(1, -24, 0, 0), Size = UDim2.fromOffset(24, 24),
    })
    icon("x", 16, "SubText", { Parent = close, Position = UDim2.fromOffset(4, 4) })

    textLabel(config.Description or "Enter your key to continue.", {
        Parent = card, LayoutOrder = 2, TextSize = 12, Theme = { TextColor3 = "SubText" },
    })
    local box = create("TextBox", {
        Parent = card, LayoutOrder = 3,
        Size = UDim2.new(1, 0, 0, 36),
        ClearTextOnFocus = false,
        PlaceholderText = "Your key...",
        Theme = { BackgroundColor3 = "Element", TextColor3 = "Text", PlaceholderColor3 = "SubText" },
    }, { corner(8), stroke(), padding(10, 0) })
    local status = textLabel("", {
        Parent = card, LayoutOrder = 4, TextSize = 12, Visible = false,
        TextColor3 = rgb(248, 113, 113),
    })
    themed[status] = nil
    status.TextColor3 = rgb(248, 113, 113)

    local row = create("Frame", {
        Parent = card, LayoutOrder = 5,
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34),
    }, { list(8, true) })
    local function button(text, order, colorKey, width)
        return create("TextButton", {
            Parent = row, LayoutOrder = order,
            Size = width, Text = text,
            Theme = { BackgroundColor3 = colorKey, TextColor3 = "Text" },
        }, { corner(8) })
    end
    local hasLink = config.GetKeyLink ~= nil
    if hasLink then
        local link = button("Get Key", 1, "Element", UDim2.new(0.5, -4, 1, 0))
        link.Activated:Connect(function()
            status.Visible = true
            if copyText(config.GetKeyLink) then
                status.Text = "Link copied to clipboard."
            else
                status.Text = config.GetKeyLink
            end
        end)
    end
    local submit = button("Submit", 2, "Accent", UDim2.new(hasLink and 0.5 or 1, hasLink and -4 or 0, 1, 0))
    themed[submit].TextColor3 = nil
    submit.TextColor3 = Color3.new(1, 1, 1)

    local checking = false
    submit.Activated:Connect(function()
        if checking then
            return
        end
        checking = true
        status.Visible = true
        status.Text = "Checking..."
        local key = box.Text:gsub("^%s+", ""):gsub("%s+$", "")
        if validate(key) then
            if config.SaveKey and hasFiles() then
                pcall(function()
                    ensureFolder()
                    writefile(keyFile, key)
                end)
            end
            result = true
        else
            status.Text = "Invalid key."
        end
        checking = false
    end)
    close.Activated:Connect(function()
        result = false
    end)

    while result == nil and gui.Parent do
        task.wait(0.05)
    end
    gui:Destroy()
    return result == true
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------
function Library:CreateWindow(config)
    config = config or {}
    if config.Theme and self.Themes[config.Theme] then
        self:SetTheme(config.Theme)
    end
    if config.Folder then
        self.Folder = config.Folder
    end
    if config.Accent then
        self:SetAccent(config.Accent)
    end
    if config.Radius then
        self:SetRadius(config.Radius)
    end
    if config.Font then
        self:SetFont(config.Font)
    end
    local title = config.Title or "AuroraUI"

    if config.KeySystem and not runKeySystem(config.KeySystem, title) then
        return nil
    end
    if type(config.Premium) == "table" then
        self:SetPremium(config.Premium)
    end

    local window = {
        Tabs = {},
        ActiveTab = nil,
        ToggleKey = config.ToggleKey or Enum.KeyCode.RightShift,
        Connections = {},
        Visible = true,
        PromptOpen = false,
    }
    local size = config.Size or UDim2.fromOffset(580, 400)
    local width, height = size.X.Offset, size.Y.Offset
    local sidebarWidth = config.SidebarWidth or 150
    local sideRight = config.SidebarSide == "Right"
    local searchHeight = config.Search and 40 or 0
    local userHeight = config.User and 48 or 0

    local gui = newScreen("AuroraUI", 100)
    window.Gui = gui

    -- soft drop shadow: layered translucent frames, kept in sync with the window
    window.ShadowEnabled = config.Shadow ~= false and Library.Shadow == true
    local shadow = create("Frame", {
        Parent = gui, BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(width, height),
        Visible = window.ShadowEnabled,
    })
    local shadowScale = create("UIScale", { Parent = shadow })
    for layer = 1, 7 do
        create("Frame", {
            Parent = shadow, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 6),
            Size = UDim2.new(1, layer * 7, 1, layer * 7),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.93,
        }, { create("UICorner", { CornerRadius = UDim.new(0, 14 + layer * 3) }) })
    end

    local main = create("Frame", {
        Parent = gui,
        Active = true,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(width, height),
        ClipsDescendants = true,
        Theme = { BackgroundColor3 = "Background" },
    }, { corner(14), stroke() })

    -- shrink to fit small (phone) screens
    local fit = 1
    local camera = workspace.CurrentCamera
    if camera then
        local view = camera.ViewportSize
        fit = math.clamp(math.min(view.X / (width + 30), view.Y / (height + 30)), 0.5, 1)
    end
    local autoFit, userScale = fit, 1
    local scale = create("UIScale", { Parent = main, Scale = fit * 0.9 })
    shadeGradient(main, 0.1)

    local backdrop
    if config.Background then
        local bg = type(config.Background) == "table" and config.Background or { Image = config.Background }
        backdrop = create("ImageLabel", {
            Parent = main, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            Image = bg.Image or "", ImageTransparency = bg.Transparency or 0.85,
            ScaleType = Enum.ScaleType.Crop,
        }, { corner(14) })
    end

    local function syncShadow()
        shadow.Position = main.Position
        shadow.Size = main.Size
        shadowScale.Scale = scale.Scale
        shadow.Visible = window.ShadowEnabled and main.Visible
    end
    main:GetPropertyChangedSignal("Position"):Connect(syncShadow)
    main:GetPropertyChangedSignal("Size"):Connect(syncShadow)
    main:GetPropertyChangedSignal("Visible"):Connect(syncShadow)
    scale:GetPropertyChangedSignal("Scale"):Connect(syncShadow)
    syncShadow()

    -- top bar
    local top = create("Frame", {
        Parent = main, Active = true,
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 48),
    })
    local titleOffset = 14
    if config.Icon then
        icon(config.Icon, 22, "Accent", { Parent = top, Position = UDim2.fromOffset(14, 13) })
        titleOffset = 44
    end
    local heading = create("Frame", {
        Parent = top, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(titleOffset, 0),
        Size = UDim2.new(1, -(titleOffset + 80), 1, 0),
        ClipsDescendants = true,
    }, { list(10, true, { VerticalAlignment = Enum.VerticalAlignment.Center }) })
    local names = create("Frame", {
        Parent = heading, LayoutOrder = 1, BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.new(),
    }, { list(1) })
    local function oneLine(text, order, textSize, colorKey, weight)
        return create("TextLabel", {
            Parent = names, LayoutOrder = order, BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.new(),
            Text = text, TextSize = textSize, Weight = weight,
            TextXAlignment = Enum.TextXAlignment.Left,
            Theme = { TextColor3 = colorKey },
        })
    end
    local titleLabel = oneLine(title, 1, 14, "Text", "Bold")
    if config.Author then
        oneLine(config.Author, 2, 11, "SubText", "Regular")
    end

    local function windowButton(iconName, offset)
        local button = create("TextButton", {
            Parent = top,
            Position = UDim2.new(1, offset, 0, 10),
            Size = UDim2.fromOffset(28, 28),
            Theme = { BackgroundColor3 = "Background" },
        }, { corner(7) })
        local image = icon(iconName, 16, "SubText", { Parent = button, Position = UDim2.fromOffset(6, 6) })
        hover(button, "Background")
        return button, image
    end
    local minimize = windowButton("minus", -70)
    local closeButton = windowButton("x", -38)

    -- extra buttons left of minimize: window:TopbarButton({ Icon = "moon", Callback = fn })
    local topButtons = {}
    local function layoutTopButtons()
        for index, entry in ipairs(topButtons) do
            entry.Button.Position = UDim2.new(1, -70 - index * 32, 0, 10)
        end
        heading.Size = UDim2.new(1, -(titleOffset + 80 + #topButtons * 32), 1, 0)
    end
    function window:TopbarButton(options)
        options = options or {}
        local button, image = windowButton(options.Icon or "settings", -70)
        local entry = { Button = button }
        table.insert(topButtons, entry)
        layoutTopButtons()
        button.Activated:Connect(function()
            safeCall(options.Callback)
        end)
        return {
            SetIcon = function(_, name)
                applyIcon(image, name)
            end,
            Destroy = function()
                button:Destroy()
                for index, other in ipairs(topButtons) do
                    if other == entry then
                        table.remove(topButtons, index)
                        break
                    end
                end
                layoutTopButtons()
            end,
        }
    end

    create("Frame", {
        Parent = main, Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(1, 0, 0, 1), Theme = { BackgroundColor3 = "Stroke" },
    })

    local panelSide = create("Frame", {
        Parent = main,
        Position = sideRight and UDim2.new(1, -sidebarWidth, 0, 49) or UDim2.fromOffset(0, 49),
        Size = UDim2.new(0, sidebarWidth, 1, -49),
        Theme = { BackgroundColor3 = "Sidebar" },
    }, { corner(14) })
    shadeGradient(panelSide, 0.12)
    local sidebar = create("ScrollingFrame", {
        Parent = panelSide,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, searchHeight),
        Size = UDim2.new(1, 0, 1, -(searchHeight + userHeight)),
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    }, { padding(8), list(4) })

    local searchBox
    if config.Search then
        searchBox = create("TextBox", {
            Parent = panelSide,
            Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 30),
            ClearTextOnFocus = false, PlaceholderText = "Search tabs",
            TextSize = 12,
            Theme = { BackgroundColor3 = "Element", TextColor3 = "Text", PlaceholderColor3 = "SubText" },
        }, { corner(8), stroke("Stroke", 0.4) })
    end

    if config.User then
        local user = type(config.User) == "table" and config.User or {}
        local player = Players.LocalPlayer
        local footer = create("Frame", {
            Parent = panelSide, BackgroundTransparency = 1,
            Position = UDim2.new(0, 8, 1, -44), Size = UDim2.new(1, -16, 0, 36),
        })
        local avatar = create("ImageLabel", {
            Parent = footer, Position = UDim2.fromOffset(0, 3), Size = UDim2.fromOffset(30, 30),
            Theme = { BackgroundColor3 = "Element" },
        }, { corner(15) })
        if not user.Anonymous and player and player.UserId then
            avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"
        end
        textLabel(user.Name or (not user.Anonymous and player and player.DisplayName) or "Anonymous", {
            Parent = footer, AutomaticSize = Enum.AutomaticSize.None,
            Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -38, 1, 0),
            TextSize = 12, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd,
        })
    end

    local content = create("Frame", {
        Parent = main, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(sideRight and 0 or sidebarWidth, 49),
        Size = UDim2.new(1, -sidebarWidth, 1, -49),
        ClipsDescendants = true,
    })

    if config.AccentLine ~= false then
        local line = create("Frame", {
            Parent = main, ZIndex = 5,
            Size = UDim2.new(1, -28, 0, 2), Position = UDim2.fromOffset(14, 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
        })
        local glow = accentGradient(line, 0)
        glow.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0),
            NumberSequenceKeypoint.new(1, 1),
        })
    end

    -- floating, draggable button shown while the window is hidden (mobile friendly)
    local openConfig = type(config.OpenButton) == "table" and config.OpenButton or {}
    local opener = create("TextButton", {
        Parent = gui, Visible = false, Active = true,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = openConfig.Position or UDim2.new(0.5, 0, 0, 10),
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 38),
        BackgroundColor3 = Color3.new(1, 1, 1),
    }, {
        corner(19), padding(14, 0),
        list(8, true, { VerticalAlignment = Enum.VerticalAlignment.Center }),
        create("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.7, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
    })
    local openGradient = accentGradient(opener, 0)
    if openConfig.Color then
        openGradient.Color = openConfig.Color
        gradients[openGradient] = nil
    end
    local openIcon = icon(openConfig.Icon or config.Icon or "layout-grid", 16, "Text", { Parent = opener, LayoutOrder = 1 })
    themed[openIcon] = nil
    openIcon.ImageColor3 = Color3.new(1, 1, 1)
    local openText = create("TextLabel", {
        Parent = opener, LayoutOrder = 2, BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0),
        Text = openConfig.Title or title, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), Weight = "Bold",
    })
    local openDragged, openOrigin = false, nil
    onDrag(opener, function()
        openDragged = false
        openOrigin = opener.Position
    end, function(change, _, origin)
        if openConfig.Draggable == false then
            return
        end
        local delta = change.Position - origin
        if math.abs(delta.X) + math.abs(delta.Y) > 6 then
            openDragged = true
        end
        if openDragged then
            opener.Position = UDim2.new(
                openOrigin.X.Scale, openOrigin.X.Offset + delta.X,
                openOrigin.Y.Scale, openOrigin.Y.Offset + delta.Y)
        end
    end)

    -- optional background blur while the window is open
    local blur
    local blurSize = type(config.Blur) == "number" and config.Blur or 14
    local function applyBlur()
        if window.BlurEnabled and not blur then
            blur = Instance.new("BlurEffect")
            blur.Name = "AuroraUI_Blur"
            blur.Size = 0
            blur.Parent = game:GetService("Lighting")
        end
        if blur then
            tween(blur, { Size = (window.BlurEnabled and window.Visible) and blurSize or 0 }, 0.3)
        end
    end
    function window:SetBlur(enabled)
        self.BlurEnabled = enabled == true
        applyBlur()
    end

    function window:SetVisible(visible)
        self.Visible = visible
        opener.Visible = (not visible) and openConfig.Enabled ~= false
        applyBlur()
        if visible then
            main.Visible = true
            scale.Scale = fit * 0.9
            tween(scale, { Scale = fit }, 0.3, Enum.EasingStyle.Back)
        else
            tween(scale, { Scale = fit * 0.9 }, 0.15)
            task.delay(0.15, function()
                if not self.Visible then
                    main.Visible = false
                end
            end)
        end
    end
    function window:SetScale(value)
        userScale = math.clamp(value, 0.5, 1.5)
        Library.Scale = userScale
        fit = autoFit * userScale
        tween(scale, { Scale = fit })
    end
    -- 0 = solid, up to 0.6 = see-through
    function window:SetTransparency(value)
        value = math.clamp(value, 0, 0.6)
        Library.Transparency = value
        main.BackgroundTransparency = value
        panelSide.BackgroundTransparency = value
    end
    function window:SetShadow(enabled)
        self.ShadowEnabled = enabled == true
        syncShadow()
    end
    function window:SetSize(newSize)
        tween(main, { Size = newSize })
    end
    function window:Center()
        tween(main, { Position = UDim2.fromScale(0.5, 0.5) })
    end
    function window:Toggle()
        self:SetVisible(not self.Visible)
    end
    function window:SetToggleKey(key)
        self.ToggleKey = key
    end
    function window:SetTitle(text)
        titleLabel.Text = text
        openText.Text = text
    end
    -- { Title, Icon, Color = ColorSequence, Enabled, Draggable }
    function window:EditOpenButton(options)
        options = options or {}
        if options.Title then
            openText.Text = options.Title
        end
        if options.Icon then
            applyIcon(openIcon, options.Icon)
        end
        if options.Color then
            openGradient.Color = options.Color
            gradients[openGradient] = nil
        end
        if options.Draggable ~= nil then
            openConfig.Draggable = options.Draggable
        end
        if options.Enabled ~= nil then
            openConfig.Enabled = options.Enabled
            opener.Visible = (not self.Visible) and openConfig.Enabled ~= false
        end
    end
    function window:SetBackground(image, transparency)
        if not backdrop then
            backdrop = create("ImageLabel", {
                Parent = main, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
                ScaleType = Enum.ScaleType.Crop, ZIndex = 1,
            }, { corner(14) })
            backdrop.LayoutOrder = -1
        end
        backdrop.Image = image or ""
        backdrop.ImageTransparency = transparency or backdrop.ImageTransparency or 0.85
        backdrop.Visible = image ~= nil and image ~= ""
    end
    function window:Notify(options)
        return Library:Notify(options)
    end
    function window:Destroy()
        for _, connection in ipairs(self.Connections) do
            connection:Disconnect()
        end
        for index, other in ipairs(Library.Windows) do
            if other == self then
                table.remove(Library.Windows, index)
                break
            end
        end
        if blur then
            blur:Destroy()
        end
        gui:Destroy()
        shadow:Destroy()
        safeCall(config.OnClose)
    end

    -- Tags -------------------------------------------------------------
    local tagOrder = 1
    function window:Tag(options)
        options = options or {}
        tagOrder = tagOrder + 1
        local color = options.Color or theme().Accent
        local tag = create("Frame", {
            Parent = heading, LayoutOrder = tagOrder,
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 22),
            BackgroundColor3 = color,
        }, {
            corner(11), padding(8, 0),
            list(4, true, { VerticalAlignment = Enum.VerticalAlignment.Center }),
        })
        local light = color.R * 0.299 + color.G * 0.587 + color.B * 0.114 > 0.6
        local foreground = light and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
        if options.Icon then
            local image = icon(options.Icon, 12, "Text", { Parent = tag, LayoutOrder = 1 })
            themed[image] = nil
            image.ImageColor3 = foreground
        end
        local label = create("TextLabel", {
            Parent = tag, LayoutOrder = 2, BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0),
            Text = options.Title or "Tag", TextSize = 11, TextColor3 = foreground,
        })
        return {
            SetTitle = function(_, text)
                label.Text = text
            end,
            SetColor = function(_, newColor)
                tag.BackgroundColor3 = newColor
            end,
            Destroy = function()
                tag:Destroy()
            end,
        }
    end

    -- Premium ----------------------------------------------------------
    function window:PremiumPrompt(options)
        return premiumPrompt(self, main, options)
    end

    -- "FREE" / "PREMIUM" status tag in the top bar (click to enter a key or deactivate)
    if type(config.Premium) == "table" and config.Premium.StatusTag ~= false then
        local status = create("TextButton", {
            Parent = heading, LayoutOrder = 90,
            AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22),
            BackgroundColor3 = Color3.new(1, 1, 1),
        }, {
            corner(11), padding(8, 0),
            list(4, true, { VerticalAlignment = Enum.VerticalAlignment.Center }),
        })
        local statusGold = goldGradient(status)
        local statusIcon = icon("lock", 11, "Text", { Parent = status, LayoutOrder = 1 })
        local statusText = create("TextLabel", {
            Parent = status, LayoutOrder = 2, BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0),
            TextSize = 10, Weight = "Bold", Text = "FREE",
        })
        local function renderStatus()
            if premium.Unlocked then
                themed[status], themed[statusIcon], themed[statusText] = nil, nil, nil
                statusGold.Enabled = true
                status.BackgroundColor3 = Color3.new(1, 1, 1)
                statusIcon.ImageColor3 = GOLD_INK
                statusText.TextColor3 = GOLD_INK
                statusText.Text = premiumLabel(config.Premium.Label)
                applyIcon(statusIcon, "crown")
            else
                statusGold.Enabled = false
                paint(status, { BackgroundColor3 = "Hover" })
                paint(statusIcon, { ImageColor3 = "SubText" })
                paint(statusText, { TextColor3 = "SubText" })
                statusText.Text = "FREE"
                applyIcon(statusIcon, "lock")
            end
        end
        track(premium.Hooks, status, renderStatus)
        renderStatus()
        status.Activated:Connect(function()
            if premium.Unlocked then
                window:Dialog({
                    Title = "Premium is active",
                    Content = "Key: " .. maskKey(premium.Key),
                    Buttons = {
                        { Title = "Close" },
                        { Title = "Deactivate", Primary = true, Callback = function()
                            Library:LockPremium()
                        end },
                    },
                })
            else
                Library:PromptPremium(window)
            end
        end)
    end

    -- Tabs / channels / sidebar ----------------------------------------
    local sideState = { Order = 0 }

    function window:SelectTab(tab)
        if self.ActiveTab == tab then
            return
        end
        for _, other in ipairs(self.Tabs) do
            local active = other == tab
            other.Active = active
            other.SetPageVisible(active)
            other.Render()
        end
        self.ActiveTab = tab
        tab.Page.Position = UDim2.fromOffset(0, 14)
        tween(tab.Page, { Position = UDim2.fromOffset(0, 0) }, 0.3)
    end

    local function buildTab(options, parent, order, defaultIcon)
        options = options or {}
        local tab
        local button = create("TextButton", {
            Parent = parent, LayoutOrder = order,
            Size = UDim2.new(1, 0, 0, 32),
            Theme = { BackgroundColor3 = "Hover" },
            BackgroundTransparency = 1,
        }, { corner(8) })
        local image = icon(options.Icon or defaultIcon, 16, "SubText", { Parent = button, Position = UDim2.fromOffset(9, 8) })
        local label = textLabel(options.Title or "Tab", {
            Parent = button, AutomaticSize = Enum.AutomaticSize.None,
            Position = UDim2.fromOffset(33, 0), Size = UDim2.new(1, -38, 1, 0),
            TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd,
        })
        local page = create("ScrollingFrame", {
            Parent = content, Visible = false,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ScrollBarThickness = 3,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Theme = { ScrollBarImageColor3 = "Stroke" },
        }, { padding(12), list(8) })

        tab = newContainer(page, window)
        tab.Page = page
        tab.Active = false
        tab.SideButton = button
        tab.Title = options.Title or "Tab"
        tab.SetPageVisible = function(active)
            page.Visible = active
        end

        local badge
        function tab:SetBadge(text)
            if not badge then
                badge = create("TextLabel", {
                    Parent = button,
                    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0),
                    AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(16, 16),
                    TextSize = 10, TextColor3 = Color3.new(1, 1, 1),
                    Theme = { BackgroundColor3 = "Accent" },
                }, { corner(8), padding(4, 0) })
            end
            badge.Visible = text ~= nil and text ~= ""
            badge.Text = tostring(text or "")
        end
        local indicator = create("Frame", {
            Parent = button, AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 1, 0.5, 0), Size = UDim2.fromOffset(3, 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
        }, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
        accentGradient(indicator, 90)
        local hovering = false
        button.MouseEnter:Connect(function()
            hovering = true
            if not tab.Active then
                tween(button, { BackgroundTransparency = 0.6 }, 0.15)
            end
        end)
        button.MouseLeave:Connect(function()
            hovering = false
            if not tab.Active then
                tween(button, { BackgroundTransparency = 1 }, 0.2)
            end
        end)
        tab.Render = function()
            tween(button, { BackgroundTransparency = tab.Active and 0.1 or (hovering and 0.6 or 1) })
            tween(indicator, { Size = UDim2.fromOffset(3, tab.Active and 16 or 0) }, 0.25, Enum.EasingStyle.Back)
            paint(label, { TextColor3 = tab.Active and "Text" or "SubText" })
            paint(image, { ImageColor3 = tab.Active and "Accent" or "SubText" })
        end
        function tab:Select()
            window:SelectTab(self)
        end
        button.Activated:Connect(function()
            tab:Select()
        end)
        table.insert(window.Tabs, tab)
        if options.Premium then
            premiumTab(window, tab, button, page, content, label, { Required = true })
        end
        tab.Render()
        if not window.ActiveTab then
            window:SelectTab(tab)
        end
        if options.Badge then
            tab:SetBadge(options.Badge)
        end
        return tab
    end

    if searchBox then
        searchBox:GetPropertyChangedSignal("Text"):Connect(function()
            local query = searchBox.Text:lower()
            for _, tab in ipairs(window.Tabs) do
                tab.SideButton.Visible = tab.Title:lower():find(query, 1, true) ~= nil
            end
        end)
    end

    function window:Tab(options)
        return buildTab(options, sidebar, nextOrder(sideState), "layout-grid")
    end

    -- A channel is a collapsible sidebar group that holds its own tabs.
    function window:Channel(options)
        options = options or {}
        local holder = create("Frame", {
            Parent = sidebar, LayoutOrder = nextOrder(sideState),
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        }, { list(3) })
        local head = create("TextButton", {
            Parent = holder, LayoutOrder = 1,
            BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24),
        })
        local arrow = icon("chevron-down", 12, "SubText", { Parent = head, Position = UDim2.fromOffset(2, 6) })
        textLabel((options.Title or "Channel"):upper(), {
            Parent = head, AutomaticSize = Enum.AutomaticSize.None,
            Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -18, 1, 0),
            Weight = "Bold", TextSize = 11, Theme = { TextColor3 = "SubText" },
        })
        local body = create("Frame", {
            Parent = holder, LayoutOrder = 2, BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        }, { list(3) })

        local channel = { Order = 0, Opened = options.Opened ~= false }
        function channel:Tab(tabOptions)
            return buildTab(tabOptions, body, nextOrder(self), "hash")
        end
        function channel:SetOpened(value)
            self.Opened = value
            body.Visible = value
            tween(arrow, { Rotation = value and 0 or -90 })
        end
        head.Activated:Connect(function()
            channel:SetOpened(not channel.Opened)
        end)
        channel:SetOpened(channel.Opened)
        return channel
    end

    function window:Divider()
        return create("Frame", {
            Parent = sidebar, LayoutOrder = nextOrder(sideState),
            Size = UDim2.new(1, 0, 0, 1),
            Theme = { BackgroundColor3 = "Stroke" },
        })
    end

    function window:Section(options)
        return textLabel((options and options.Title) or "Section", {
            Parent = sidebar, LayoutOrder = nextOrder(sideState),
            Weight = "Bold", TextSize = 11,
            Theme = { TextColor3 = "SubText" },
        })
    end

    -- Ready-made settings page: interface options, themes and configs.
    function window:SettingsTab(options)
        options = options or {}
        local tab = self:Tab({ Title = options.Title or "Settings", Icon = options.Icon or "settings" })
        local ui = tab:Section({ Title = "Interface", Icon = "layout-dashboard" })
        local syncing = false
        local function user(callback)
            return function(value)
                syncing = true
                callback(value)
                syncing = false
            end
        end

        local scaleSlider = ui:Slider({
            Title = "Interface scale", Suffix = "%", Step = 5,
            Value = { Min = 50, Max = 150, Default = math.floor(Library.Scale * 100 + 0.5) },
            Callback = user(function(percent)
                Library:SetScale(percent / 100)
            end),
        })
        local seeThrough = ui:Slider({
            Title = "Transparency", Suffix = "%", Step = 5,
            Value = { Min = 0, Max = 60, Default = math.floor(Library.Transparency * 100 + 0.5) },
            Callback = user(function(percent)
                Library:SetTransparency(percent / 100)
            end),
        })
        local radiusSlider = ui:Slider({
            Title = "Corner radius", Step = 1,
            Value = { Min = 0, Max = 16, Default = Library.Radius },
            Callback = user(function(radius)
                Library:SetRadius(radius)
            end),
        })
        local fontDropdown = ui:Dropdown({
            Title = "Font", Values = Library:GetFonts(), Value = Library.FontName,
            Callback = user(function(name)
                if type(name) == "string" then
                    Library:SetFont(name)
                end
            end),
        })
        local speedSlider = ui:Slider({
            Title = "Animation speed", Desc = "0% turns animations off", Suffix = "%", Step = 10,
            Value = { Min = 0, Max = 200, Default = math.floor(Library.Animation * 100 + 0.5) },
            Callback = user(function(percent)
                Library:SetAnimationSpeed(percent / 100)
            end),
        })
        ui:Keybind({
            Title = "Toggle interface", Value = self.ToggleKey,
            ChangedCallback = function(key)
                if key then
                    self:SetToggleKey(key)
                end
            end,
        })

        tab:ThemeManager()
        tab:ConfigManager()

        Library:OnSettingsChanged(function()
            if syncing then
                return
            end
            scaleSlider:Set(Library.Scale * 100, true)
            seeThrough:Set(Library.Transparency * 100, true)
            radiusSlider:Set(Library.Radius, true)
            fontDropdown:Set(Library.FontName, true)
            speedSlider:Set(Library.Animation * 100, true)
        end)
        return tab
    end

    -- Dialog -----------------------------------------------------------
    function window:Dialog(options)
        options = options or {}
        local shade = create("TextButton", {
            Parent = main, ZIndex = 20,
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 1,
        }, { corner(14) })
        tween(shade, { BackgroundTransparency = 0.45 })
        local card = create("Frame", {
            Parent = shade, Active = true,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(300, 0), AutomaticSize = Enum.AutomaticSize.Y,
            Theme = { BackgroundColor3 = "Background" },
        }, { corner(12), stroke(), padding(16), list(10) })
        local pop = create("UIScale", { Parent = card, Scale = 0.85 })
        tween(pop, { Scale = 1 }, 0.3, Enum.EasingStyle.Back)
        textLabel(options.Title or "Dialog", { Parent = card, LayoutOrder = 1, Weight = "Bold", TextSize = 15 })
        if options.Content then
            textLabel(options.Content, { Parent = card, LayoutOrder = 2, TextSize = 12, Theme = { TextColor3 = "SubText" } })
        end
        local row = create("Frame", {
            Parent = card, LayoutOrder = 3, BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 32),
        }, { list(8, true, { HorizontalAlignment = Enum.HorizontalAlignment.Right }) })
        local buttons = options.Buttons or { { Title = "OK", Primary = true } }
        for index, data in ipairs(buttons) do
            local button = create("TextButton", {
                Parent = row, LayoutOrder = index,
                Size = UDim2.new(1 / #buttons, -8 * (#buttons - 1) / #buttons, 1, 0),
                Text = data.Title,
                Theme = { BackgroundColor3 = data.Primary and "Accent" or "Element", TextColor3 = "Text" },
            }, { corner(8) })
            if data.Primary then
                themed[button].TextColor3 = nil
                button.TextColor3 = Color3.new(1, 1, 1)
            end
            button.Activated:Connect(function()
                shade:Destroy()
                safeCall(data.Callback)
            end)
        end
        return { Close = function()
            shade:Destroy()
        end }
    end

    -- Dragging, resizing, buttons --------------------------------------
    local startPosition
    onDrag(top, function()
        startPosition = main.Position
    end, function(change, _, origin)
        local delta = change.Position - origin
        main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end)

    if config.Transparency then
        window:SetTransparency(config.Transparency)
    end
    if config.Scale then
        window:SetScale(config.Scale)
    end

    if config.Resizable ~= false then
        local grip = create("TextButton", {
            Parent = main, ZIndex = 10,
            AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1),
            Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1,
        })
        icon("move-diagonal-2", 12, "SubText", { Parent = grip, Position = UDim2.fromOffset(4, 4) })
        local startSize, startPos
        onDrag(grip, function()
            startSize, startPos = main.Size, main.Position
        end, function(change, _, origin)
            local delta = change.Position - origin
            local newWidth = math.clamp(startSize.X.Offset + delta.X / scale.Scale, 420, 900)
            local newHeight = math.clamp(startSize.Y.Offset + delta.Y / scale.Scale, 260, 650)
            main.Size = UDim2.fromOffset(newWidth, newHeight)
            -- keep the top-left corner fixed (anchor is centred)
            main.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + (newWidth - startSize.X.Offset) * scale.Scale / 2,
                startPos.Y.Scale, startPos.Y.Offset + (newHeight - startSize.Y.Offset) * scale.Scale / 2)
        end)
    end

    minimize.Activated:Connect(function()
        window:SetVisible(false)
    end)
    closeButton.Activated:Connect(function()
        window:Dialog({
            Title = "Close window?",
            Content = "The interface will be removed.",
            Buttons = {
                { Title = "Cancel" },
                { Title = "Close", Primary = true, Callback = function()
                    window:Destroy()
                end },
            },
        })
    end)
    opener.Activated:Connect(function()
        if openDragged then
            openDragged = false
            return
        end
        window:SetVisible(true)
    end)
    table.insert(window.Connections, UserInputService.InputBegan:Connect(function(input, processed)
        if not processed and window.ToggleKey and input.KeyCode == window.ToggleKey then
            window:Toggle()
        end
    end))

    if config.Blur then
        window:SetBlur(true)
    end
    tween(scale, { Scale = fit }, 0.4, Enum.EasingStyle.Back)
    table.insert(self.Windows, window)
    return window
end

-- Small draggable status pill. :SetText() to update it.
function Library:Watermark(config)
    config = config or {}
    local gui = newScreen("AuroraUI_Watermark", 90)
    local pill = create("TextLabel", {
        Parent = gui, Active = true,
        Position = config.Position or UDim2.fromOffset(12, 12),
        AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 28),
        Text = config.Text or "AuroraUI", TextSize = 12,
        Theme = { BackgroundColor3 = "Background", TextColor3 = "Text" },
    }, { corner(7), stroke("Accent"), padding(12, 0) })
    local start
    onDrag(pill, function()
        start = pill.Position
    end, function(change, _, origin)
        local delta = change.Position - origin
        pill.Position = UDim2.new(start.X.Scale, start.X.Offset + delta.X, start.Y.Scale, start.Y.Offset + delta.Y)
    end)
    return {
        SetText = function(_, text)
            pill.Text = text
        end,
        SetVisible = function(_, visible)
            gui.Enabled = visible
        end,
        Destroy = function()
            gui:Destroy()
        end,
    }
end

return Library
