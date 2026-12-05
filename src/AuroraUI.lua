--[[
    AuroraUI  v1.0.0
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
    Version = "1.0.0",
    Flags = {},
    Windows = {},
    ThemeName = "Dark",
    Folder = "AuroraUI",
}

---------------------------------------------------------------------------
-- Themes
---------------------------------------------------------------------------
local function rgb(r, g, b)
    return Color3.fromRGB(r, g, b)
end

local function makeTheme(bg, side, element, hover, stroke, text, sub, accent)
    return {
        Background = bg, Sidebar = side, Element = element, Hover = hover,
        Stroke = stroke, Text = text, SubText = sub, Accent = accent,
    }
end

Library.Themes = {
    Dark = makeTheme(rgb(17, 17, 21), rgb(22, 22, 27), rgb(29, 29, 36), rgb(39, 39, 48), rgb(50, 50, 62), rgb(240, 240, 245), rgb(150, 150, 165), rgb(99, 102, 241)),
    Midnight = makeTheme(rgb(11, 14, 26), rgb(15, 19, 34), rgb(22, 28, 48), rgb(31, 39, 66), rgb(43, 53, 87), rgb(232, 238, 255), rgb(135, 148, 190), rgb(56, 139, 253)),
    Rose = makeTheme(rgb(24, 15, 19), rgb(31, 19, 25), rgb(42, 26, 34), rgb(55, 34, 45), rgb(74, 45, 60), rgb(255, 238, 244), rgb(190, 145, 162), rgb(244, 80, 130)),
    Emerald = makeTheme(rgb(12, 19, 17), rgb(16, 25, 22), rgb(23, 35, 31), rgb(31, 47, 41), rgb(44, 66, 57), rgb(235, 250, 244), rgb(137, 172, 160), rgb(16, 185, 129)),
    Light = makeTheme(rgb(246, 246, 249), rgb(236, 236, 241), rgb(255, 255, 255), rgb(240, 240, 246), rgb(214, 214, 224), rgb(28, 28, 36), rgb(105, 105, 122), rgb(79, 70, 229)),
}

-- Every themed property is recorded so SetTheme can repaint live.
-- Entries are removed when the instance is destroyed.
local themed = {}

local function theme()
    return Library.Themes[Library.ThemeName] or Library.Themes.Dark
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
        instance.Font = Enum.Font.GothamMedium
        instance.TextSize = 13
        instance.Text = ""
    end
    local parent
    for key, value in pairs(props or {}) do
        if key == "Parent" then
            parent = value
        elseif key == "Theme" then
            paint(instance, value)
        else
            instance[key] = value
        end
    end
    for _, child in ipairs(children or {}) do
        child.Parent = instance
    end
    instance.Parent = parent
    return instance
end

local function corner(radius)
    return create("UICorner", { CornerRadius = UDim.new(0, radius or 8) })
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
        TweenInfo.new(duration or 0.2, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        props
    )
    t:Play()
    return t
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
        if began then
            began(input)
        end
        moveConnection = UserInputService.InputChanged:Connect(function(change)
            local mouseMove = input.UserInputType == Enum.UserInputType.MouseButton1
                and change.UserInputType == Enum.UserInputType.MouseMovement
            if mouseMove or change == input then
                moved(change, input)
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
    icon(config.Icon or "bell", 18, "Accent", { Parent = card })
    local column = create("Frame", {
        Parent = card,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(28, 0),
        Size = UDim2.new(1, -28, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, { list(3) })
    textLabel(config.Title or "Notification", { Parent = column, Font = Enum.Font.GothamBold })
    if config.Content then
        textLabel(config.Content, { Parent = column, TextSize = 12, Theme = { TextColor3 = "SubText" } })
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

function Library:SaveConfig(name)
    if not hasFiles() then
        return false, "file API unavailable"
    end
    local data = {}
    for flag, element in pairs(self.Flags) do
        local value = element:Get()
        if element.Type == "Colorpicker" then
            data[flag] = { hex = value:ToHex(), alpha = element.Transparency }
        elseif element.Type == "Keybind" then
            data[flag] = value and value.Name or "None"
        else
            data[flag] = value
        end
    end
    local ok, err = pcall(function()
        ensureFolder()
        writefile(Library.Folder .. "/" .. name .. ".json", HttpService:JSONEncode(data))
    end)
    return ok, err
end

function Library:LoadConfig(name)
    if not hasFiles() then
        return false, "file API unavailable"
    end
    local ok, err = pcall(function()
        local data = HttpService:JSONDecode(readfile(Library.Folder .. "/" .. name .. ".json"))
        for flag, value in pairs(data) do
            local element = self.Flags[flag]
            if element then
                if element.Type == "Colorpicker" then
                    element:Set(Color3.fromHex(value.hex), value.alpha)
                else
                    element:Set(value)
                end
            end
        end
    end)
    return ok, err
end

---------------------------------------------------------------------------
-- Themes API
---------------------------------------------------------------------------
local themeListeners = {}

function Library:SetTheme(name)
    if not self.Themes[name] then
        return false
    end
    self.ThemeName = name
    for instance, map in pairs(themed) do
        for property, key in pairs(map) do
            instance[property] = theme()[key]
        end
    end
    for _, listener in pairs(themeListeners) do
        listener()
    end
    return true
end

function Library:AddTheme(name, values)
    local merged = {}
    for k, v in pairs(self.Themes.Dark) do
        merged[k] = v
    end
    for k, v in pairs(values) do
        merged[k] = v
    end
    self.Themes[name] = merged
end

function Library:GetThemes()
    local names = {}
    for name in pairs(self.Themes) do
        table.insert(names, name)
    end
    table.sort(names)
    return names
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

    local card = create("TextButton", {
        Parent = container.Frame,
        LayoutOrder = nextOrder(container),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Theme = { BackgroundColor3 = "Element" },
    }, { corner(10), stroke("Stroke", 0.4), padding(12, 10), list(10) })

    local header = create("Frame", {
        Parent = card,
        LayoutOrder = 1,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    })

    local offset = 0
    if config.Icon then
        offset = 28
        icon(config.Icon, 18, "Text", { Parent = header, Position = UDim2.fromOffset(0, 5) })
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

    element.Card, element.Header, element.TitleLabel = card, header, title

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
    local offset = 0
    if config.Icon then
        offset = 24
        icon(config.Icon, 16, "Accent", { Parent = head, Position = UDim2.fromOffset(2, 4) })
    end
    local title = textLabel(config.Title or "Section", {
        Parent = head, Font = Enum.Font.GothamBold, TextSize = 14,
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
    create("Frame", {
        Parent = frame,
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(1, 0, 0, 1),
        Theme = { BackgroundColor3 = "Stroke" },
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

function Elements:Paragraph(config)
    return baseElement(self, config, "Paragraph")
end

function Elements:Label(text)
    return baseElement(self, { Title = text }, "Label")
end

function Elements:Button(config)
    config = config or {}
    local element = baseElement(self, config, "Button", 30)
    hover(element.Card)
    local box = rightBox(element, 18, 18)
    box.BackgroundTransparency = 1
    icon(config.RightIcon or "mouse-pointer-click", 18, "SubText", { Parent = box })

    function element:Fire()
        if not self.Locked then
            safeCall(config.Callback)
        end
    end
    element.Card.Activated:Connect(function()
        element:Fire()
    end)
    return element
end

function Elements:Toggle(config)
    config = config or {}
    local element = baseElement(self, config, "Toggle", 52)
    local track = rightBox(element, 40, 22)
    corner(11).Parent = track
    local knob = create("Frame", {
        Parent = track,
        Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = Color3.new(1, 1, 1),
    }, { corner(8) })
    local value = config.Value == true

    local function render()
        tween(track, { BackgroundColor3 = value and theme().Accent or theme().Stroke })
        tween(knob, { Position = UDim2.fromOffset(value and 21 or 3, 3) })
    end
    themeListeners[track] = render
    track.Destroying:Connect(function()
        themeListeners[track] = nil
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
    local fill = create("Frame", { Parent = bar, Theme = { BackgroundColor3 = "Accent" } }, { corner(3) })
    create("Frame", {
        Parent = fill,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(1, 0.5),
        Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = Color3.new(1, 1, 1),
    }, { corner(7) })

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
    local fill = create("Frame", { Parent = bar, Size = UDim2.fromScale(0, 1), Theme = { BackgroundColor3 = "Accent" } }, { corner(3) })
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
        Font = Enum.Font.Code, TextSize = 12,
        BackgroundTransparency = 0,
        Theme = { BackgroundColor3 = "Background" },
    })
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
        Parent = head, Font = Enum.Font.GothamBold, TextSize = 15,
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
    local title = config.Title or "AuroraUI"

    if config.KeySystem and not runKeySystem(config.KeySystem, title) then
        return nil
    end

    local window = {
        Tabs = {},
        ActiveTab = nil,
        ToggleKey = config.ToggleKey or Enum.KeyCode.RightShift,
        Connections = {},
        Visible = true,
    }
    local size = config.Size or UDim2.fromOffset(580, 400)
    local width, height = size.X.Offset, size.Y.Offset
    local sidebarWidth = config.SidebarWidth or 150

    local gui = newScreen("AuroraUI", 100)
    window.Gui = gui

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
    local scale = create("UIScale", { Parent = main, Scale = fit * 0.9 })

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
    local function oneLine(text, order, textSize, colorKey, font)
        return create("TextLabel", {
            Parent = names, LayoutOrder = order, BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.new(),
            Text = text, TextSize = textSize, Font = font,
            TextXAlignment = Enum.TextXAlignment.Left,
            Theme = { TextColor3 = colorKey },
        })
    end
    local titleLabel = oneLine(title, 1, 14, "Text", Enum.Font.GothamBold)
    if config.Author then
        oneLine(config.Author, 2, 11, "SubText", Enum.Font.Gotham)
    end

    local function windowButton(iconName, offset)
        local button = create("TextButton", {
            Parent = top,
            Position = UDim2.new(1, offset, 0, 10),
            Size = UDim2.fromOffset(28, 28),
            Theme = { BackgroundColor3 = "Background" },
        }, { corner(7) })
        icon(iconName, 16, "SubText", { Parent = button, Position = UDim2.fromOffset(6, 6) })
        hover(button, "Background")
        return button
    end
    local minimize = windowButton("minus", -70)
    local closeButton = windowButton("x", -38)

    create("Frame", {
        Parent = main, Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(1, 0, 0, 1), Theme = { BackgroundColor3 = "Stroke" },
    })

    local sidebar = create("ScrollingFrame", {
        Parent = main,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(0, sidebarWidth, 1, -49),
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Theme = { BackgroundColor3 = "Sidebar" },
    }, { padding(8), list(4) })

    local content = create("Frame", {
        Parent = main, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(sidebarWidth, 49),
        Size = UDim2.new(1, -sidebarWidth, 1, -49),
        ClipsDescendants = true,
    })

    -- floating button shown while hidden (mobile friendly)
    local opener = create("TextButton", {
        Parent = gui, Visible = false,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 8),
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 34),
        Text = title,
        Theme = { BackgroundColor3 = "Element", TextColor3 = "Text" },
    }, { corner(17), stroke("Accent"), padding(16, 0) })

    function window:SetVisible(visible)
        self.Visible = visible
        opener.Visible = not visible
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
    function window:Toggle()
        self:SetVisible(not self.Visible)
    end
    function window:SetToggleKey(key)
        self.ToggleKey = key
    end
    function window:SetTitle(text)
        titleLabel.Text = text
        opener.Text = text
    end
    function window:Notify(options)
        return Library:Notify(options)
    end
    function window:Destroy()
        for _, connection in ipairs(self.Connections) do
            connection:Disconnect()
        end
        gui:Destroy()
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

    -- Tabs / channels / sidebar ----------------------------------------
    local sideState = { Order = 0 }

    function window:SelectTab(tab)
        if self.ActiveTab == tab then
            return
        end
        for _, other in ipairs(self.Tabs) do
            local active = other == tab
            other.Page.Visible = active
            other.Active = active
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
        tab.Render = function()
            tween(button, { BackgroundTransparency = tab.Active and 0 or 1 })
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
        tab.Render()
        if not window.ActiveTab then
            window:SelectTab(tab)
        end
        return tab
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
            Font = Enum.Font.GothamBold, TextSize = 11, Theme = { TextColor3 = "SubText" },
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
            Font = Enum.Font.GothamBold, TextSize = 11,
            Theme = { TextColor3 = "SubText" },
        })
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
        textLabel(options.Title or "Dialog", { Parent = card, LayoutOrder = 1, Font = Enum.Font.GothamBold, TextSize = 15 })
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
    end, function(change, start)
        local delta = change.Position - start.Position
        main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end)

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
        end, function(change, start)
            local delta = change.Position - start.Position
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
        window:SetVisible(true)
    end)
    table.insert(window.Connections, UserInputService.InputBegan:Connect(function(input, processed)
        if not processed and window.ToggleKey and input.KeyCode == window.ToggleKey then
            window:Toggle()
        end
    end))

    tween(scale, { Scale = fit }, 0.4, Enum.EasingStyle.Back)
    table.insert(self.Windows, window)
    return window
end

return Library
