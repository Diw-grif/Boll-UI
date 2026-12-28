--[[
    Boll UI Gen 2 v0.91
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

local BollUI = { Version = "0.91" }
BollUI._windows = {}

local rgb = Color3.fromRGB
local T = {
    Background = rgb(33, 38, 82), Panel = rgb(48, 56, 112), Panel2 = rgb(65, 75, 142),
    Stroke = rgb(14, 16, 38), Text = rgb(255, 255, 255), Muted = rgb(192, 200, 238),
    Accent = rgb(124, 94, 222), Accent2 = rgb(255, 218, 86),
    Good = rgb(110, 224, 104), Bad = rgb(232, 84, 96),
}
local ICONS = {
    chevron = "77490218766792", coins = "135353403732714", gear = "139156449041287",
    eye = "108704045792795", robot = "121708350174969", terminal = "134907687201651",
    dashboard = "97960780264418", search = "111991130230601",
}
local WIN_W, WIN_H = 680, 440

---------------------------------------------------------------- помощники

local Themes = {
    Terra = {},
    Midnight = { Background = rgb(27, 29, 41), Panel = rgb(33, 35, 49), Panel2 = rgb(43, 46, 63),
        Stroke = rgb(12, 13, 20), Text = rgb(244, 244, 252), Muted = rgb(160, 163, 188),
        Accent = rgb(105, 135, 255), Accent2 = rgb(180, 160, 255) },
    Crimson = { Background = rgb(28, 14, 18), Panel = rgb(44, 22, 28), Panel2 = rgb(64, 32, 40),
        Stroke = rgb(14, 6, 8), Text = rgb(255, 238, 240), Muted = rgb(205, 155, 165),
        Accent = rgb(196, 48, 76), Accent2 = rgb(255, 160, 90) },
}
for key, value in pairs(T) do Themes.Terra[key] = value end

local function paint(object, property, key)
    object:SetAttribute("Boll_" .. property, key)
    object[property] = T[key]
end

local function make(class, props, parent)
    local object = Instance.new(class)
    for key, value in pairs(props or {}) do
        object[key] = value
        for name, color in pairs(T) do
            if rawequal(color, value) then object:SetAttribute("Boll_" .. key, name) end
        end
    end
    object.Parent = parent
    return object
end

local function frame(parent, props)
    props.BorderSizePixel = 0
    return make("Frame", props, parent)
end

local function corner(object) make("UICorner", { CornerRadius = UDim.new(0, 2) }, object) end

local function border(object, color)
    return make("UIStroke", { Color = color or T.Stroke, Thickness = 2,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object)
end

local function textProps(props, text, size, color)
    props.Text = tostring(text or "")
    props.TextSize = size or 11
    props.TextColor3 = color or T.Text
    props.Font = Enum.Font.Arcade
    props.TextStrokeColor3 = rgb(10, 10, 26)
    props.TextStrokeTransparency = 0.15
    props.BorderSizePixel = 0
    return props
end

local function label(parent, text, size, color)
    return make("TextLabel", textProps({ BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 20), TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd }, text, size, color), parent)
end

local function button(parent, text, height, color)
    local object = make("TextButton", textProps({ AutoButtonColor = false,
        BackgroundColor3 = color or T.Panel2, Size = UDim2.new(1, 0, 0, height or 32),
        TextTruncate = Enum.TextTruncate.AtEnd }, text), parent)
    corner(object)
    border(object)
    return object
end

local function list(parent, padding)
    return make("UIListLayout", { Padding = UDim.new(0, padding), SortOrder = Enum.SortOrder.LayoutOrder }, parent)
end

local function padding(parent, x, y)
    make("UIPadding", { PaddingLeft = UDim.new(0, x), PaddingRight = UDim.new(0, x),
        PaddingTop = UDim.new(0, y), PaddingBottom = UDim.new(0, y) }, parent)
end

local function scroller(parent, position, size)
    return make("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = position, Size = size, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
        ScrollBarImageColor3 = T.Accent }, parent)
end

local function fire(callback, ...)
    if callback then task.spawn(callback, ...) end
end

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
end

local function track(window, connection)
    table.insert(window._connections, connection)
    return connection
end

local function guiParent()
    if type(gethui) == "function" then
        local ok, parent = pcall(gethui)
        if ok and parent then return parent end
    end
    local ok = pcall(function() make("Folder", {}, CoreGui):Destroy() end)
    if ok then return CoreGui end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

---------------------------------------------------------------- уведомления

local toasts = {}

function BollUI:Notify(title, message, duration)
    local window = self._windows[#self._windows]
    if not window then return end
    local toast = frame(window.Gui, { AnchorPoint = Vector2.new(1, 1), BackgroundColor3 = T.Panel,
        Size = UDim2.fromOffset(260, 58), Position = UDim2.new(1, -12, 1, -12 - #toasts * 66) })
    corner(toast)
    border(toast)
    padding(toast, 10, 6)
    label(toast, title or "Boll UI", 12, T.Accent2)
    local body = label(toast, message, 10)
    body.Position = UDim2.fromOffset(0, 22)
    table.insert(toasts, toast)
    task.delay(tonumber(duration) or 3, function()
        local index = table.find(toasts, toast)
        if index then table.remove(toasts, index) end
        toast:Destroy()
        for i, other in ipairs(toasts) do
            other.Position = UDim2.new(1, -12, 1, -12 - (i - 1) * 66)
        end
    end)
end

---------------------------------------------------------------- элементы

local Section = {}
Section.__index = Section

function Section:CreateLabel(options)
    options = options or {}
    local item = label(self.Frame, options.Text or options.Name or "Label", 11)
    return { Set = function(_, value) item.Text = tostring(value) end }
end

function Section:CreateParagraph(options)
    options = options or {}
    local item = label(self.Frame, options.Content, 10, T.Muted)
    item.TextWrapped = true
    item.TextTruncate = Enum.TextTruncate.None
    item.AutomaticSize = Enum.AutomaticSize.Y
    return { Set = function(_, value) item.Text = tostring(value) end }
end

function Section:CreateDivider()
    return frame(self.Frame, { BackgroundColor3 = T.Stroke, Size = UDim2.new(1, 0, 0, 2) })
end

function Section:CreateButton(options)
    options = options or {}
    local item = button(self.Frame, options.Name or "Button", 32, T.Accent)
    self.Window:_text(item, item.Text)
    item.Activated:Connect(function() fire(options.Callback) end)
    return { Button = item, SetText = function(_, value) item.Text = tostring(value) end }
end

function Section:CreateToggle(options)
    options = options or {}
    local value = options.Default == true
    local row = frame(self.Frame, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30) })
    local name = label(row, options.Name or "Toggle")
    name.Size = UDim2.new(1, -60, 1, 0)
    local box = button(row, "", 24)
    box.Size = UDim2.fromOffset(52, 24)
    box.Position = UDim2.new(1, -52, 0, 3)
    local function show()
        box.Text = value and "ON" or "OFF"
        paint(box, "BackgroundColor3", value and "Good" or "Panel2")
    end
    local function set(new, notify)
        value = new == true
        show()
        if notify then fire(options.Callback, value) end
    end
    show()
    self.Window:_text(name, name.Text)
    self.Window:_save(self, options, options.Name or "Toggle",
        { get = function() return value end, set = function(v) set(v, true) end })
    box.Activated:Connect(function() set(not value, true) end)
    return { Set = function(_, new) set(new, false) end, Get = function() return value end }
end

local function slider(window, parent, name, min, max, start, callback)
    local value = math.clamp(tonumber(start) or min, min, max)
    local row = frame(parent, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40) })
    local title = label(row, name)
    title.Size = UDim2.new(1, -60, 0, 20)
    window:_text(title, name)
    local number = label(row, "", 11, T.Accent2)
    number.Size = UDim2.fromOffset(60, 20)
    number.Position = UDim2.new(1, -60, 0, 0)
    number.TextXAlignment = Enum.TextXAlignment.Right
    local rail = make("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = T.Panel2,
        BorderSizePixel = 0, Position = UDim2.fromOffset(2, 24), Size = UDim2.new(1, -4, 0, 12) }, row)
    border(rail)
    local fill = frame(rail, { BackgroundColor3 = T.Accent })
    local function set(new, notify)
        value = math.clamp(tonumber(new) or min, min, max)
        fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
        number.Text = tostring(math.floor(value * 100 + 0.5) / 100)
        if notify then fire(callback, value) end
    end
    local function fromX(x)
        local alpha = math.clamp((x - rail.AbsolutePosition.X) / math.max(1, rail.AbsoluteSize.X), 0, 1)
        set(min + (max - min) * alpha, true)
    end
    local dragging = false
    rail.InputBegan:Connect(function(input)
        if isPress(input) then dragging = true fromX(input.Position.X) end
    end)
    track(window, UserInputService.InputChanged:Connect(function(input)
        if dragging and isMove(input) then fromX(input.Position.X) end
    end))
    track(window, UserInputService.InputEnded:Connect(function(input)
        if isPress(input) then dragging = false end
    end))
    set(value, false)
    return set, function() return value end
end

function Section:CreateSlider(options)
    options = options or {}
    local min = tonumber(options.Min) or 0
    local max = tonumber(options.Max) or 100
    if max <= min then max = min + 1 end
    local set, get = slider(self.Window, self.Frame, options.Name or "Slider", min, max,
        options.Default, options.Callback)
    self.Window:_save(self, options, options.Name or "Slider",
        { get = get, set = function(v) set(v, true) end })
    return { Set = function(_, new) set(new, false) end, Get = get }
end

function Section:CreateStepper(options)
    options = options or {}
    local min, max = tonumber(options.Min) or 0, tonumber(options.Max) or 100
    local step = tonumber(options.Step) or 1
    local value = math.clamp(tonumber(options.Default) or min, min, max)
    local row = frame(self.Frame, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30) })
    local title = label(row, "")
    title.Size = UDim2.new(1, -76, 1, 0)
    local function set(new, notify)
        value = math.clamp(tonumber(new) or value, min, max)
        title.Text = self.Window:Tr(options.Name or "Value") .. ": " .. value
        if notify then fire(options.Callback, value) end
    end
    for index, sign in ipairs({ "-", "+" }) do
        local item = button(row, sign, 26)
        item.Size = UDim2.fromOffset(32, 26)
        item.Position = UDim2.new(1, -70 + (index - 1) * 38, 0, 2)
        item.Activated:Connect(function() set(value + (sign == "+" and step or -step), true) end)
    end
    set(value, false)
    table.insert(self.Window._repaint, function() set(value, false) end)
    self.Window:_save(self, options, options.Name or "Value",
        { get = function() return value end, set = function(v) set(v, true) end })
    return { Set = function(_, new) set(new, false) end, Get = function() return value end }
end

function Section:CreateTextbox(options)
    options = options or {}
    local row = frame(self.Frame, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 54) })
    label(row, options.Name or "Text input")
    local input = make("TextBox", textProps({ ClearTextOnFocus = false,
        PlaceholderText = options.Placeholder or "...", PlaceholderColor3 = T.Muted,
        BackgroundColor3 = T.Panel2, Position = UDim2.fromOffset(2, 22),
        Size = UDim2.new(1, -4, 0, 30), TextXAlignment = Enum.TextXAlignment.Left },
        options.Default), row)
    corner(input)
    border(input)
    make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, input)
    input.FocusLost:Connect(function(enter) fire(options.Callback, input.Text, enter) end)
    self.Window:_save(self, options, options.Name or "Text input", {
        get = function() return input.Text end,
        set = function(v) input.Text = tostring(v) fire(options.Callback, input.Text, false) end,
    })
    return { Set = function(_, v) input.Text = tostring(v) end, Get = function() return input.Text end }
end

function Section:CreateKeybind(options)
    options = options or {}
    local current = options.Default or Enum.KeyCode.RightShift
    local listening = false
    local name = options.Name or "Keybind"
    local item = button(self.Frame, "")
    local function show() item.Text = self.Window:Tr(name) .. ": " .. (listening and "..." or current.Name) end
    show()
    table.insert(self.Window._repaint, show)
    self.Window:_save(self, options, name, {
        get = function() return current.Name end,
        set = function(v) current = Enum.KeyCode[v] show() end,
    })
    item.Activated:Connect(function() listening = true show() end)
    track(self.Window, UserInputService.InputBegan:Connect(function(input, processed)
        if processed or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if listening then
            current, listening = input.KeyCode, false
            show()
            fire(options.Callback, current)
        elseif input.KeyCode == current then
            fire(options.Callback, current)
        end
    end))
    return {
        Set = function(_, key) current = key show() end,
        Get = function() return current end,
    }
end

-- общий выпадающий список
local function dropdownBase(section, name)
    local holder = frame(section.Frame, { BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 32), ClipsDescendants = true })
    local head = button(holder, name, 30)
    head.Position = UDim2.fromOffset(2, 1)
    head.Size = UDim2.new(1, -4, 0, 30)
    local items = scroller(holder, UDim2.fromOffset(2, 36), UDim2.new(1, -4, 1, -37))
    list(items, 5)
    padding(items, 2, 2)
    local state = { open = false, count = 0 }
    function state.resize()
        local rows = math.min(state.count, 5)
        holder.Size = UDim2.new(1, 0, 0, state.open and (40 + rows * 33) or 32)
    end
    head.Activated:Connect(function()
        state.open = not state.open
        state.resize()
    end)
    return holder, head, items, state
end

local function clearButtons(parent)
    for _, child in ipairs(parent:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
end

function Section:CreateDropdown(options)
    options = options or {}
    local name = options.Name or "Dropdown"
    local values = options.Options or {}
    local selected = options.Default or values[1] or "None"
    local holder, head, items, state = dropdownBase(self, name)
    local avatarsOn, getUserId, headImage = false, options.GetUserId, nil

    local function userIdOf(item)
        if getUserId then
            local ok, id = pcall(getUserId, item)
            if ok and type(id) == "number" then return id end
        end
        for _, player in ipairs(Players:GetPlayers()) do
            if player.Name == item then return player.UserId end
        end
        return nil
    end

    local function avatar(parent, id, size, position)
        local image = make("ImageLabel", { BackgroundColor3 = T.Panel, BorderSizePixel = 0,
            Size = UDim2.fromOffset(size, size), Position = position, ZIndex = 3,
            Image = "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150" }, parent)
        corner(image)
        return image
    end

    local function paintHead()
        head.Text = self.Window:Tr(name) .. ": " .. tostring(selected)
        if headImage then headImage:Destroy() headImage = nil end
        local id = avatarsOn and userIdOf(selected)
        head.Position = UDim2.fromOffset(id and 36 or 2, 1)
        head.Size = UDim2.new(1, id and -38 or -4, 0, 30)
        if id then headImage = avatar(holder, id, 30, UDim2.fromOffset(2, 1)) end
    end

    local function refresh()
        clearButtons(items)
        for _, value in ipairs(values) do
            local row = button(items, tostring(value), 28)
            local id = avatarsOn and userIdOf(value)
            if id then avatar(row, id, 22, UDim2.fromOffset(4, 3)) end
            row.Activated:Connect(function()
                selected, state.open = value, false
                state.resize()
                paintHead()
                fire(options.Callback, selected)
            end)
        end
        state.count = #values
        state.resize()
        paintHead()
    end
    refresh()

    local api = {
        Set = function(_, value) selected = value paintHead() end,
        Get = function() return selected end,
        Refresh = function(_, new) values = new or {} refresh() end,
    }
    function api:AllowAvatars(enabled)
        avatarsOn = enabled ~= false
        refresh()
        return self
    end
    if options.Avatars then api:AllowAvatars() end
    table.insert(self.Window._repaint, paintHead)
    if not options.NoSave then
        self.Window:_save(self, options, name, {
            get = function() return selected end,
            set = function(v) selected = v paintHead() fire(options.Callback, v) end,
        })
    end
    return api
end

function Section:CreateMultiDropdown(options)
    options = options or {}
    local name = options.Name or "Select"
    local values = options.Options or {}
    local chosen = {}
    for _, value in ipairs(options.Default or {}) do chosen[value] = true end
    local _, head, items, state = dropdownBase(self, name)

    local function get()
        local result = {}
        for _, value in ipairs(values) do
            if chosen[value] then table.insert(result, value) end
        end
        return result
    end

    local function refresh()
        clearButtons(items)
        for _, value in ipairs(values) do
            local row = button(items, tostring(value), 28, chosen[value] and T.Accent or T.Panel2)
            row.Activated:Connect(function()
                chosen[value] = not chosen[value]
                refresh()
                fire(options.Callback, get())
            end)
        end
        state.count = #values
        state.resize()
        head.Text = self.Window:Tr(name) .. ": " .. #get()
    end
    refresh()
    table.insert(self.Window._repaint, refresh)
    self.Window:_save(self, options, name, {
        get = get,
        set = function(v)
            chosen = {}
            for _, value in ipairs(v) do chosen[value] = true end
            refresh()
            fire(options.Callback, get())
        end,
    })

    return {
        Get = get,
        Set = function(_, new)
            chosen = {}
            for _, value in ipairs(new or {}) do chosen[value] = true end
            refresh()
        end,
        Refresh = function(_, new) values = new or {} refresh() end,
    }
end

---------------------------------------------------------------- цвет, прогресс, статус

local SWATCHES = {
    rgb(255, 60, 60), rgb(255, 150, 40), rgb(255, 230, 60), rgb(80, 230, 90),
    rgb(60, 220, 255), rgb(70, 110, 255), rgb(190, 90, 255), rgb(255, 255, 255),
}

local function channels(color)
    return math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5)
end

function Section:CreateColorPicker(options)
    options = options or {}
    local name = options.Name or "Color"
    local r, g, b = channels(options.Default or SWATCHES[1])
    local alpha = math.clamp(tonumber(options.Alpha) or 1, 0, 1)
    local open, sliders = false, {}
    local holder = frame(self.Frame, { BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 32), ClipsDescendants = true })
    local head = button(holder, "", 30)
    head.Position, head.Size = UDim2.fromOffset(2, 1), UDim2.new(1, -4, 0, 30)
    local title = label(head, name)
    title.Position, title.Size = UDim2.fromOffset(34, 0), UDim2.new(1, -38, 1, 0)
    self.Window:_text(title, name)
    local preview = frame(head, { Position = UDim2.fromOffset(6, 5), Size = UDim2.fromOffset(20, 20) })
    border(preview)

    local body = frame(holder, { BackgroundTransparency = 1, Position = UDim2.fromOffset(2, 38),
        Size = UDim2.new(1, -4, 0, 232) })
    list(body, 4)
    local swatches = frame(body, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), LayoutOrder = 1 })
    local hex

    local function show(notify)
        local color = rgb(r, g, b)
        preview.BackgroundColor3 = color
        preview.BackgroundTransparency = 1 - alpha
        hex.Text = string.format("#%02X%02X%02X", r, g, b)
        if notify then fire(options.Callback, color, alpha) end
    end
    local function setColor(color, notify)
        r, g, b = channels(color)
        sliders.R(r) sliders.G(g) sliders.B(b)
        show(notify)
    end

    for index, color in ipairs(SWATCHES) do
        local item = make("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0,
            BackgroundColor3 = color, Size = UDim2.new(1 / #SWATCHES, -4, 0, 20),
            Position = UDim2.new((index - 1) / #SWATCHES, 2, 0, 1) }, swatches)
        border(item)
        item.Activated:Connect(function() setColor(color, true) end)
    end

    local function channel(key, order, max, start, apply)
        local wrap = frame(body, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = order })
        sliders[key] = slider(self.Window, wrap, key, 0, max, start, function(value)
            apply(value)
            show(true)
        end)
    end
    channel("R", 2, 255, r, function(v) r = math.floor(v + 0.5) end)
    channel("G", 3, 255, g, function(v) g = math.floor(v + 0.5) end)
    channel("B", 4, 255, b, function(v) b = math.floor(v + 0.5) end)
    channel("Alpha", 5, 1, alpha, function(v) alpha = v end)

    hex = make("TextBox", textProps({ ClearTextOnFocus = false, BackgroundColor3 = T.Panel2,
        Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 6 }, ""), body)
    border(hex)
    hex.FocusLost:Connect(function()
        local cr, cg, cb = string.match(hex.Text, "^#?(%x%x)(%x%x)(%x%x)$")
        if cr then
            setColor(rgb(tonumber(cr, 16), tonumber(cg, 16), tonumber(cb, 16)), true)
        else
            show(false)
        end
    end)
    head.Activated:Connect(function()
        open = not open
        holder.Size = UDim2.new(1, 0, 0, open and 272 or 32)
    end)
    show(false)

    local api = {
        Get = function() return rgb(r, g, b), alpha end,
        Set = function(_, color, newAlpha)
            if newAlpha then alpha = math.clamp(newAlpha, 0, 1) sliders.Alpha(alpha) end
            setColor(color, false)
        end,
    }
    self.Window:_save(self, options, name, {
        get = function() return { r, g, b, alpha } end,
        set = function(v)
            alpha = v[4] or 1
            sliders.Alpha(alpha)
            setColor(rgb(v[1], v[2], v[3]), true)
        end,
    })
    return api
end

function Section:CreateProgressBar(options)
    options = options or {}
    local min = tonumber(options.Min) or 0
    local max = tonumber(options.Max) or 100
    if max <= min then max = min + 1 end
    local name = options.Name or "Progress"
    local value
    local row = frame(self.Frame, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36) })
    local title = label(row, name)
    title.Size = UDim2.new(1, -60, 0, 18)
    self.Window:_text(title, name)
    local number = label(row, "", 11, T.Accent2)
    number.Size, number.Position = UDim2.fromOffset(60, 18), UDim2.new(1, -60, 0, 0)
    number.TextXAlignment = Enum.TextXAlignment.Right
    local rail = frame(row, { BackgroundColor3 = T.Panel2, Position = UDim2.fromOffset(2, 22),
        Size = UDim2.new(1, -4, 0, 10) })
    border(rail)
    local fill = frame(rail, { BackgroundColor3 = options.Color or T.Accent })
    local function set(new)
        value = math.clamp(tonumber(new) or min, min, max)
        fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
        number.Text = tostring(math.floor(value * 100 + 0.5) / 100)
    end
    set(options.Default or min)
    return { Set = function(_, v) set(v) end, Get = function() return value end }
end

function Section:CreateStatusCard(options)
    options = options or {}
    local card = frame(self.Frame, { BackgroundColor3 = T.Panel2, Size = UDim2.new(1, 0, 0, 46) })
    border(card)
    local dot = frame(card, { BackgroundColor3 = options.Color or T.Good,
        Position = UDim2.fromOffset(10, 18), Size = UDim2.fromOffset(10, 10) })
    local title = label(card, options.Title or "Status")
    title.Position, title.Size = UDim2.fromOffset(30, 5), UDim2.new(1, -36, 0, 18)
    local detail = label(card, options.Description or "", 9, T.Muted)
    detail.Position, detail.Size = UDim2.fromOffset(30, 25), UDim2.new(1, -36, 0, 16)
    return {
        SetStatus = function(_, text, color)
            detail.Text = tostring(text)
            if color then
                dot:SetAttribute("Boll_BackgroundColor3", nil)
                dot.BackgroundColor3 = color
            end
        end,
        SetTitle = function(_, text) title.Text = tostring(text) end,
    }
end

-- Premium: замок поверх элемента
local function lockRow(window, row)
    local cover = make("TextButton", textProps({ Name = "BollLock", AutoButtonColor = false,
        BackgroundColor3 = T.Stroke, BackgroundTransparency = 0.25, Size = UDim2.fromScale(1, 1),
        ZIndex = 20 }, "PREMIUM", 11, T.Accent2), row)
    cover.Activated:Connect(function() window:_premiumClicked() end)
    table.insert(window._locks, function() cover:Destroy() end)
end

local creators = {}
for name, method in pairs(Section) do
    if type(method) == "function" and string.sub(name, 1, 6) == "Create" then creators[name] = method end
end
for name, method in pairs(creators) do
    Section[name] = function(self, options)
        local window = self.Window
        if window.PremiumUnlocked or not (self.Premium or (options and options.Premium)) then
            return method(self, options)
        end
        if options then
            local copy = {}
            for key, value in pairs(options) do copy[key] = value end
            local callback = copy.Callback
            if callback then
                copy.Callback = function(...)
                    if window.PremiumUnlocked then return callback(...) end
                end
            end
            options = copy
        end
        local before = {}
        for _, child in ipairs(self.Frame:GetChildren()) do before[child] = true end
        local api = method(self, options)
        for _, child in ipairs(self.Frame:GetChildren()) do
            if not before[child] then lockRow(window, child) end
        end
        return api
    end
end

---------------------------------------------------------------- вкладки

local Tab = {}
Tab.__index = Tab

function Tab:CreateSection(name, side)
    self.Order = self.Order + 1
    local parent = self.Page
    if side == "Full" or self.Name == "Main" then
        self.Columns = nil
    else
        if not self.Columns then
            local row = frame(self.Page, { BackgroundTransparency = 1, LayoutOrder = self.Order,
                Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
            self.Columns = { Count = 0 }
            for index, key in ipairs({ "Left", "Right" }) do
                self.Columns[key] = frame(row, { BackgroundTransparency = 1,
                    Position = UDim2.new((index - 1) * 0.5, (index - 1) * 5, 0, 0),
                    Size = UDim2.new(0.5, -5, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
                list(self.Columns[key], 10)
            end
        end
        self.Columns.Count = self.Columns.Count + 1
        parent = self.Columns[side] or self.Columns[self.Columns.Count % 2 == 1 and "Left" or "Right"]
    end
    local box = frame(parent, { BackgroundColor3 = T.Panel, LayoutOrder = self.Order,
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
    corner(box)
    border(box)
    padding(box, 10, 10)
    list(box, 8)
    self.Window:_text(label(box, name or "Section", 12, T.Accent2), name or "Section")
    return setmetatable({ Frame = box, Window = self.Window, Premium = self.Premium,
        Key = self.Name .. "/" .. tostring(name) }, Section)
end

---------------------------------------------------------------- окно

local Window = {}
Window.__index = Window

function Window:CreateTab(name, icon, settings)
    assert(type(name) == "string" and name ~= "", "Tab name is required")
    if name == "Настройки" then name = "Settings" end
    if self.Tabs[name] then return self.Tabs[name] end

    local page = scroller(self.Content, UDim2.fromOffset(10, 8), UDim2.new(1, -16, 1, -16))
    page.Visible = false
    list(page, 10)
    padding(page, 4, 4)

    local nav = button(self.Nav, "", 36, T.Panel)
    local title = label(nav, name, 11)
    title.Position = UDim2.fromOffset(38, 0)
    title.Size = UDim2.new(1, -42, 1, 0)
    self:_text(title, name)
    local asset = ICONS[icon] or string.match(tostring(icon), "%d%d%d%d%d+") or ICONS.terminal
    make("ImageLabel", { BackgroundTransparency = 1, Image = "rbxassetid://" .. asset,
        Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(10, 8) }, nav)
    nav.Visible = name ~= "Settings"

    local tab = setmetatable({ Name = name, Page = page, Button = nav, Window = self, Order = 0 }, Tab)
    tab.Premium = settings ~= nil and settings.Premium == true
    self.Tabs[name] = tab
    nav.Activated:Connect(function() self:SelectTab(name) end)
    if not self.ActiveTab and name ~= "Settings" then self:SelectTab(name) end
    return tab
end

function Window:SelectTab(name)
    local tab = self.Tabs[name]
    if not tab then return false end
    for _, other in pairs(self.Tabs) do
        other.Page.Visible = other == tab
        paint(other.Button, "BackgroundColor3", other == tab and "Accent" or "Panel")
    end
    self.ActiveTab = tab
    return true
end

function Window:GetTab(name) return self.Tabs[name] end

function Window:RemoveTab(name)
    local tab = self.Tabs[name]
    if not tab or name == "Main" or name == "Settings" then return false end
    tab.Page:Destroy()
    tab.Button:Destroy()
    self.Tabs[name] = nil
    if self.ActiveTab == tab then self:SelectTab("Main") end
    return true
end

function Window:Fit()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local view = camera.ViewportSize
    -- пока камера не готова, размер экрана 1x1
    if view.X < 100 or view.Y < 100 then return end
    if not self.Moved then self.Root.Position = UDim2.fromScale(0.5, 0.5) end
    local fit = math.min((view.X - 32) / WIN_W, (view.Y - 32) / WIN_H)
    self.Scale.Scale = math.clamp(fit, 0.35, 1) * self.UserScale
end

function Window:SetScale(value)
    self.UserScale = math.clamp(tonumber(value) or 1, 0.7, 1.4)
    self:Fit()
end

function Window:Center()
    self.Moved = false
    self.Root.Position = UDim2.fromScale(0.5, 0.5)
end
function Window:Lock()
    self.Locked = true
    if self._lockToggle then self._lockToggle:Set(true) end
end

function Window:Unlock()
    self.Locked = false
    if self._lockToggle then self._lockToggle:Set(false) end
end

function Window:IsLocked() return self.Locked end

function Window:SetHotkey(key)
    self.Hotkey = key
end

function Window:SetVisible(visible)
    if self._splash then return end
    self.Root.Visible = visible
    self.ToggleButton.Visible = not visible
end

function Window:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    for _, connection in ipairs(self._connections) do connection:Disconnect() end
    local index = table.find(BollUI._windows, self)
    if index then table.remove(BollUI._windows, index) end
    self.Gui:Destroy()
end

local ENGLISH = {
    ["Настройки"] = "Settings", ["Размер меню"] = "Menu size", ["Размер %"] = "Size %",
    ["Положение меню"] = "Menu position", ["Закрепить меню"] = "Lock menu", ["Тема"] = "Theme",
    ["Язык"] = "Language", ["Конфиг"] = "Config", ["Сохранить настройки"] = "Save settings",
    ["Загрузить настройки"] = "Load settings",
}

function Window:Tr(text) return self._words[text] or text end

function Window:_text(object, source)
    table.insert(self._texts, { object, source })
    object.Text = self:Tr(source)
end

function Window:SetLanguage(language)
    if language == "ru" then
        self._words = {}
    elseif language == "en" then
        self._words = ENGLISH
    elseif type(language) == "table" then
        local words = {}
        for key, value in pairs(self._words) do words[key] = value end
        for key, value in pairs(language) do words[key] = value end
        self._words = words
    else
        return false
    end
    for _, item in ipairs(self._texts) do item[1].Text = self:Tr(item[2]) end
    for _, repaint in ipairs(self._repaint) do repaint() end
    return true
end

function Window:_save(section, options, name, control)
    control.key = options.Id or (section.Key .. "/" .. name)
    control.locked = section.Premium or options.Premium
    table.insert(self._controls, control)
end

local function configFile(window)
    return "BollConfig_" .. (string.gsub(window.Name, "[^%w_%-]", "_")) .. ".json"
end

function Window:SaveConfig()
    local data = {}
    for _, control in ipairs(self._controls) do data[control.key] = control.get() end
    local ok = pcall(function()
        writefile(configFile(self), game:GetService("HttpService"):JSONEncode(data))
    end)
    BollUI:Notify("Boll UI", ok and "Config saved" or "This injector cannot save files")
    return ok
end

function Window:LoadConfig()
    local ok, data = pcall(function()
        return game:GetService("HttpService"):JSONDecode(readfile(configFile(self)))
    end)
    if not ok or type(data) ~= "table" then
        BollUI:Notify("Boll UI", "No saved config")
        return false
    end
    for _, control in ipairs(self._controls) do
        local value = data[control.key]
        if value ~= nil and (self.PremiumUnlocked or not control.locked) then
            local applied, problem = pcall(control.set, value)
            if not applied then warn("Boll UI config: " .. tostring(problem)) end
        end
    end
    BollUI:Notify("Boll UI", "Config loaded")
    return true
end

function Window:SetPremium(settings)
    settings = settings or {}
    self._premiumLink = settings.Link or self._premiumLink
    if settings.Unlocked == true then
        self.PremiumUnlocked = true
        for _, unlock in ipairs(self._locks) do unlock() end
        self._locks = {}
    end
end

function Window:_premiumClicked()
    local text = "Premium"
    if self._premiumLink then
        if type(setclipboard) == "function" then setclipboard(self._premiumLink) end
        text = self._premiumLink
    end
    BollUI:Notify("Premium", text, 6)
end

local function recolor()
    for _, window in ipairs(BollUI._windows) do
        for _, object in ipairs(window.Gui:GetDescendants()) do
            for _, property in ipairs({ "BackgroundColor3", "TextColor3", "Color",
                "ScrollBarImageColor3", "PlaceholderColor3" }) do
                local key = object:GetAttribute("Boll_" .. property)
                if key then object[property] = T[key] end
            end
        end
    end
end

function BollUI:RegisterTheme(name, colors)
    local theme = {}
    for key, value in pairs(Themes.Terra) do theme[key] = colors[key] or value end
    Themes[name] = theme
end

function BollUI:SetTheme(name)
    local theme = Themes[name]
    if not theme then return false end
    for key, value in pairs(theme) do T[key] = value end
    self.ThemeName = name
    recolor()
    return true
end

function BollUI:SetColor(key, color)
    if not T[key] then return false end
    T[key] = color
    recolor()
    return true
end

function BollUI:GetThemes()
    local names = {}
    for name in pairs(Themes) do table.insert(names, name) end
    table.sort(names)
    return names
end

local function dragger(window, handle, target, onTap)
    local press, start, origin, moved
    handle.InputBegan:Connect(function(input)
        if isPress(input) then
            press, start, origin, moved = input, input.Position, target.Position, false
        end
    end)
    track(window, UserInputService.InputChanged:Connect(function(input)
        if not press or window.Locked or not isMove(input) then return end
        if press.UserInputType == Enum.UserInputType.Touch and input ~= press then return end
        local delta = input.Position - start
        if delta.Magnitude > 6 then moved = true end
        if moved then
            if target == window.Root then window.Moved = true end
            -- не даём утащить меню за край экрана
            local camera = workspace.CurrentCamera
            if camera then
                local view = camera.ViewportSize
                local x = origin.X.Scale * view.X + origin.X.Offset + delta.X
                local y = origin.Y.Scale * view.Y + origin.Y.Offset + delta.Y
                delta = Vector2.new(
                    math.clamp(x, 40, math.max(40, view.X - 40)) - origin.X.Scale * view.X - origin.X.Offset,
                    math.clamp(y, 30, math.max(30, view.Y - 30)) - origin.Y.Scale * view.Y - origin.Y.Offset)
            end
            target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + delta.X,
                origin.Y.Scale, origin.Y.Offset + delta.Y)
        end
    end))
    track(window, UserInputService.InputEnded:Connect(function(input)
        if isPress(input) then press = nil end
    end))
    if onTap then
        handle.Activated:Connect(function()
            if moved then moved = false return end
            onTap()
        end)
    end
end

local function buildWindow(options)
    local window = setmetatable({ Tabs = {}, _connections = {}, UserScale = 1,
        _texts = {}, _repaint = {}, _words = {}, _controls = {}, _locks = {},
        Name = options.Title or "Boll UI", PremiumUnlocked = false,
        Locked = false, Hotkey = Enum.KeyCode.RightControl }, Window)

    local gui = make("ScreenGui", { Name = "Boll_UI", ResetOnSpawn = false, DisplayOrder = 50,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, guiParent())
    local root = frame(gui, { BackgroundColor3 = T.Background, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(WIN_W, WIN_H) })
    corner(root)
    border(root)
    window.Gui, window.Root = gui, root
    window.Scale = make("UIScale", {}, root)

    local top = make("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0,
        BackgroundColor3 = T.Panel, Size = UDim2.new(1, 0, 0, 54) }, root)
    local title = label(top, options.Title or "Boll UI", 17)
    title.Position, title.Size = UDim2.fromOffset(16, 8), UDim2.new(1, -110, 0, 22)
    local subtitle = label(top, options.Subtitle or ("Gen 2  v" .. BollUI.Version), 10, T.Accent2)
    subtitle.Position, subtitle.Size = UDim2.fromOffset(16, 31), UDim2.new(1, -110, 0, 16)

    local close = button(top, "X", 30)
    close.Size = UDim2.fromOffset(32, 30)
    close.Position = UDim2.new(1, -42, 0, 12)
    close.Activated:Connect(function() window:SetVisible(false) end)

    window.Nav = scroller(root, UDim2.fromOffset(0, 54), UDim2.new(0, 156, 1, -54))
    window.Nav.ScrollBarThickness = 0
    list(window.Nav, 6)
    padding(window.Nav, 8, 10)
    window.Content = frame(root, { BackgroundTransparency = 1,
        Position = UDim2.fromOffset(156, 54), Size = UDim2.new(1, -156, 1, -54) })

    local reopen = button(gui, "Boll", 36, T.Panel)
    reopen.AnchorPoint = Vector2.new(0.5, 0.5)
    reopen.Position = UDim2.new(0.5, 0, 0, 30)
    reopen.Size = UDim2.fromOffset(104, 36)
    reopen.Visible = false
    window.ToggleButton = reopen

    dragger(window, top, root)
    dragger(window, reopen, reopen, function() window:SetVisible(true) end)
    track(window, UserInputService.InputBegan:Connect(function(input, processed)
        if not processed and input.KeyCode == window.Hotkey then
            window:SetVisible(not root.Visible)
        end
    end))
    if workspace.CurrentCamera then
        track(window, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            window:Fit()
        end))
    end
    window:Fit()
    table.insert(BollUI._windows, window)
    return window, top
end

---------------------------------------------------------------- кей-система

local function makeUserKey(userId, secret)
    local text = tostring(userId) .. ":" .. tostring(secret)
    local a, b = 5381, 52711
    for i = 1, #text do
        local c = string.byte(text, i)
        a = (a * 33 + c) % 2147483647
        b = (b * 131 + c) % 2147483647
    end
    return string.format("BOLL-%08X-%08X", a, b)
end

function BollUI:MakeUserKey(userId, secret) return makeUserKey(userId, secret) end

function BollUI:CreateKeySystem(settings)
    settings = settings or {}
    local player = Players.LocalPlayer
    local hubName = settings.Title or "BOLL HUB"
    local fileName = "BollKey_" .. (string.gsub(settings.FileName or hubName, "[^%w_%-]", "_")) .. ".txt"

    local function check(key)
        key = string.match(tostring(key), "^%s*(.-)%s*$")
        if key == "" then return false end
        if type(settings.Validate) == "function" then
            local ok, result = pcall(settings.Validate, key, player)
            return ok and result == true
        end
        if settings.Secret then return key == makeUserKey(player.UserId, settings.Secret) end
        if settings.UserKeys then return settings.UserKeys[player.UserId] == key end
        local keys = settings.Key
        if type(keys) == "string" then keys = { keys } end
        return type(keys) == "table" and table.find(keys, key) ~= nil
    end

    if settings.SaveKey and type(isfile) == "function" and type(readfile) == "function" then
        local ok, saved = pcall(function() return isfile(fileName) and readfile(fileName) or nil end)
        if ok and saved and check(saved) then return true end
    end

    local window = buildWindow({ Title = hubName, Subtitle = settings.Subtitle or "Введите ключ" })
    local section = window:CreateTab("Key", "terminal"):CreateSection("Кей-система", "Full")
    section:CreateParagraph({ Content = settings.Note or "Введите ключ и нажмите «Проверить»." })

    local result, attempts = nil, 0
    local maxAttempts = settings.MaxAttempts or 5
    local input = section:CreateTextbox({ Name = "Ключ", Placeholder = "Ваш ключ" })
    section:CreateButton({ Name = "Проверить", Callback = function()
        if result ~= nil then return end
        local typed = input:Get()
        if check(typed) then
            result = true
            if settings.SaveKey and type(writefile) == "function" then pcall(writefile, fileName, typed) end
        else
            attempts = attempts + 1
            self:Notify(hubName, "Неверный ключ (" .. attempts .. "/" .. maxAttempts .. ")")
            if attempts >= maxAttempts then result = false end
        end
    end })
    if settings.KeyLink then
        section:CreateButton({ Name = "Скопировать ссылку на ключ", Callback = function()
            if type(setclipboard) == "function" then setclipboard(settings.KeyLink) end
            self:Notify(hubName, settings.KeyLink)
        end })
    end
    if settings.Secret or settings.UserKeys or settings.Validate then
        section:CreateButton({ Name = "Скопировать мой UserId", Callback = function()
            if type(setclipboard) == "function" then setclipboard(tostring(player.UserId)) end
            self:Notify("UserId", tostring(player.UserId))
        end })
    end

    while result == nil do
        if not window.Gui.Parent then result = false break end
        task.wait(0.1)
    end
    window:Destroy()
    return result
end

---------------------------------------------------------------- фирменная анимация включения

local function splashTween(object, duration, properties, style, direction)
    TweenService:Create(object, TweenInfo.new(duration, style or Enum.EasingStyle.Quart,
        direction or Enum.EasingDirection.Out), properties):Play()
end

local SPLASH_COLORS = {
    red = rgb(232, 72, 84), green = rgb(88, 204, 92),
    yellow = rgb(246, 198, 52), purple = rgb(142, 92, 232),
}
local SPLASH_SHADES = { 0.5, 0.3, 0.14, 0, -0.18, -0.34 }

-- без make(): цвета анимации не должны перекрашиваться темой
local function piece(class, props, parent)
    local object = Instance.new(class)
    for key, value in pairs(props) do pcall(function() object[key] = value end) end
    object.Parent = parent
    return object
end

local function playSplash(window, options)
    local random = Random.new()
    local names = { "red", "green", "yellow", "purple" }
    local base = SPLASH_COLORS[options.SplashColor] or SPLASH_COLORS[names[random:NextInteger(1, 4)]]
    local amount = SPLASH_SHADES[tonumber(options.SplashShade) or random:NextInteger(1, 6)] or 0
    local color = base:Lerp(amount > 0 and Color3.new(1, 1, 1) or Color3.new(0, 0, 0), math.abs(amount))
    local dark = rgb(14, 14, 30)

    local gui = piece("ScreenGui", { Name = "Boll_UI_Loading", IgnoreGuiInset = true, ResetOnSpawn = false,
        DisplayOrder = 1000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        ScreenInsets = Enum.ScreenInsets.None }, window.Gui.Parent)
    local screen = piece("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, gui)
    window.Gui.Destroying:Connect(function() gui:Destroy() end)
    window._splash = screen
    window.Root.Visible = false

    local width = screen.AbsoluteSize.X > 0 and screen.AbsoluteSize.X or 800
    local size = math.floor(math.clamp(width / 11, 30, 60))
    local holder = piece("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3,
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size * 9, size * 2),
        BackgroundTransparency = 1 }, screen)
    local zoom = piece("UIScale", { Scale = 0.3 }, holder)

    local function words(value, textSize, y)
        local item = piece("TextLabel", { BackgroundTransparency = 1, Text = value, Font = Enum.Font.Arcade,
            TextSize = textSize, TextColor3 = Color3.new(1, 1, 1), TextTransparency = 1,
            Position = UDim2.fromScale(0, y), Size = UDim2.fromScale(1, 0.5), ZIndex = 3 }, holder)
        piece("UIGradient", { Rotation = 90,
            Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.45), color) }, item)
        local edge = piece("UIStroke", { Color = dark, Thickness = textSize > 24 and 4 or 2,
            Transparency = 1 }, item)
        splashTween(item, 0.5, { TextTransparency = 0 })
        splashTween(edge, 0.5, { Transparency = 0 })
        return item
    end

    local function block(x, y, w, h, tint)
        return piece("Frame", { BorderSizePixel = 0, BackgroundColor3 = tint, ZIndex = 2,
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x, 0, y),
            Size = UDim2.fromOffset(w, h) }, screen)
    end

    task.spawn(function()
        local ok, err = pcall(function()
            words("Boll UI", size, 0)
            local caption = words("loading...", math.floor(size * 0.3), 0.55)
            splashTween(zoom, 0.6, { Scale = 1 }, Enum.EasingStyle.Back)
            task.wait(math.clamp((tonumber(options.SplashDuration) or 3) - 1.4, 0.8, 8))

            caption.Visible = false
            splashTween(holder, 0.25, { Position = UDim2.new(0.5, 0, 0.5, 34) })
            task.wait(0.25)
            splashTween(holder, 0.32, { Position = UDim2.new(0.5, 0, 0, size * 0.4) },
                Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            task.wait(0.32)

            -- удар в потолок: трещины, осколки и тряска
            local cracks = {}
            for _, side in ipairs({ -1, -0.45, 0, 0.45, 1 }) do
                local x, y = side * size * 2.2, 2
                for _ = 1, 9 do
                    table.insert(cracks, block(x, y, 7, 11, dark))
                    x = x + side * 9 + random:NextInteger(-7, 7)
                    y = y + 9
                end
            end
            for i = 1, 36 do
                local x = random:NextInteger(-size * 3, size * 3)
                local edge = random:NextInteger(6, 16)
                local chip = block(x, random:NextInteger(0, 14), edge, edge,
                    i % 3 == 0 and color or rgb(122, 96, 82))
                splashTween(chip, random:NextNumber(0.7, 1.1), { Rotation = random:NextInteger(-200, 200),
                    Position = UDim2.new(0.5, x + random:NextInteger(-90, 90), 1, 40) },
                    Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            end
            splashTween(holder, 0.2, { Position = UDim2.new(0.5, 0, 0, -size * 3) })
            for _, shift in ipairs({ 12, -10, 7, -4, 0 }) do
                screen.Position = UDim2.fromOffset(0, shift)
                task.wait(0.05)
            end
            task.wait(0.5)
            for _, crack in ipairs(cracks) do splashTween(crack, 0.35, { BackgroundTransparency = 1 }) end
            task.wait(0.45)
        end)
        if not ok then warn("[Boll UI] Loading screen: " .. tostring(err)) end
        gui:Destroy()
        window._splash = nil
        if window.Gui.Parent and not window._destroyed then window.Root.Visible = true end
    end)
end

---------------------------------------------------------------- запуск

function BollUI:Ignite()
    self._ignited = true
    return self
end

---------------------------------------------------------------- Custom Search

do
    local ui = {}
    function ui.tab(window, name, icon)
        return window:CreateTab(name, icon)
    end
    function ui.input(section, placeholder)
        local input = make("TextBox", textProps({ ClearTextOnFocus = false,
            PlaceholderText = placeholder, PlaceholderColor3 = T.Muted,
            BackgroundColor3 = T.Panel2, Size = UDim2.new(1, 0, 0, 32) }, ""), section.Frame)
        corner(input)
        border(input)
        return input
    end
    function ui.button(section, text, order)
        local item = button(section.Frame, text, 32, T.Panel2)
        item.LayoutOrder = order
        return item
    end
    function ui.notify(_, title, text)
        BollUI:Notify(title, text, 4)
    end

    local HttpService = game:GetService("HttpService")

    local function scriptBlox(query, max)
        local url = "https://scriptblox.com/api/script/search?q=" .. HttpService:UrlEncode(query)
            .. "&max=" .. tostring(math.clamp(math.floor(max), 1, 20))
        local data = HttpService:JSONDecode(game:HttpGet(url))
        if not (data.result and data.result.scripts) then error(data.message or "bad response") end
        local found = {}
        for _, item in ipairs(data.result.scripts) do
            table.insert(found, {
                Title = item.title, Description = item.game and item.game.name,
                Script = item.script, Key = item.key, Verified = item.verified, Raw = item,
            })
        end
        return found
    end

    local function createCustomSearch(window, options)
        options = options or {}
        local name = options.Name or "Custom Search"
        local existing = window.Tabs[name]
        if existing then
            assert(existing.CustomSearch, "Boll UI: вкладка '" .. name .. "' уже занята")
            return existing.CustomSearch
        end
        local provider = options.Search
        if not provider then
            assert(options.Provider == "ScriptBlox", "Boll UI: укажите Search = function(query) или Provider = \"ScriptBlox\"")
            provider = function(query) return scriptBlox(query, options.Max or 20) end
        end

        local tab = ui.tab(window, name, options.Icon or "search")
        tab.IsCustomSearch = true
        local section = tab:CreateSection(options.Title or name, "Full")
        local input = ui.input(section, options.Placeholder or "Search...")
        input.LayoutOrder = 1
        local go = ui.button(section, options.ButtonText or "Найти", 2)
        local status = ui.button(section, "Введите запрос", 3)
        status.AutoButtonColor = false

        local rows, run = {}, 0
        local function clear()
            run += 1
            for _, row in ipairs(rows) do row:Destroy() end
            table.clear(rows)
            status.Text = "Введите запрос"
        end

        local function select(item)
            if options.OnSelect then
                task.spawn(options.OnSelect, item)
            elseif item.Script and type(setclipboard) == "function" then
                setclipboard(item.Script)
                ui.notify(window, name, "Скрипт скопирован")
            else
                ui.notify(window, name, item.Description or item.Title)
            end
        end

        local function search(query)
            query = string.match(tostring(query or input.Text), "^%s*(.-)%s*$")
            clear()
            if query == "" then return end
            local current = run
            status.Text = "Ищу..."
            task.spawn(function()
                local ok, found = pcall(provider, query)
                if current ~= run or not status.Parent then return end
                if not ok or type(found) ~= "table" then
                    warn("[Boll UI] Custom Search:", found)
                    status.Text = "Ошибка поиска"
                    return
                end
                for index, item in ipairs(found) do
                    if index > (options.Max or 20) then break end
                    if type(item) == "string" then item = {Title = item} end
                    local text = tostring(item.Title or "Без названия")
                    if item.Description then text = text .. "  ·  " .. tostring(item.Description) end
                    local row = ui.button(section, text, 3 + index)
                    row.TextTruncate = Enum.TextTruncate.AtEnd
                    row.Activated:Connect(function() select(item) end)
                    table.insert(rows, row)
                end
                status.Text = #rows == 0 and "Ничего не найдено" or ("Найдено: " .. #rows)
            end)
        end

        go.Activated:Connect(function() search() end)
        input.FocusLost:Connect(function(enter) if enter then search() end end)

        local handle = {Tab = tab}
        function handle:Search(query)
            if query ~= nil then input.Text = tostring(query) end
            search()
        end
        function handle:Clear()
            input.Text = ""
            clear()
        end
        tab.CustomSearch = handle
        return handle
    end

    Window.CreateCustomSearch = createCustomSearch
end

function BollUI:CreateWindow(options)
    assert(self._ignited, "Boll UI: сначала вызовите BollUI:Ignite()")
    options = options or {}
    local title = options.Name or options.Title
    if options.KeySystem then
        local settings = {}
        for key, value in pairs(options.KeySettings or {}) do settings[key] = value end
        settings.Title = settings.Title or title
        if not self:CreateKeySystem(settings) then return nil end
    end

    if options.Theme then self:SetTheme(options.Theme) end
    local window, top = buildWindow({ Title = title, Subtitle = options.Subtitle })
    if options.Premium then window:SetPremium(options.Premium) end
    window:CreateTab("Main", "dashboard")

    local settingsTab = window:CreateTab("Settings", "gear")
    local gear = button(top, "", 30)
    gear.Size = UDim2.fromOffset(32, 30)
    gear.Position = UDim2.new(1, -80, 0, 12)
    make("ImageLabel", { BackgroundTransparency = 1, Image = "rbxassetid://" .. ICONS.gear,
        Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(5, 4) }, gear)
    local back = "Main"
    gear.Activated:Connect(function()
        if window.ActiveTab == settingsTab then
            window:SelectTab(window.Tabs[back] and back or "Main")
        else
            back = window.ActiveTab.Name
            window:SelectTab("Settings")
        end
    end)
    settingsTab:CreateSection("Размер меню", "Full"):CreateStepper({
        Name = "Размер %", Min = 70, Max = 140, Step = 10, Default = 100,
        Callback = function(value) window:SetScale(value / 100) end,
    })
    window._lockToggle = settingsTab:CreateSection("Положение меню", "Full"):CreateToggle({
        Name = "Закрепить меню", Default = false,
        Callback = function(value)
            if value then window:Lock() else window:Unlock() end
        end,
    })
    local look = settingsTab:CreateSection("Тема", "Full")
    look:CreateDropdown({ Name = "Тема", Options = self:GetThemes(), Default = self.ThemeName or "Terra",
        Id = "BollTheme", Callback = function(value) self:SetTheme(value) end })
    look:CreateDropdown({ Name = "Язык", Options = { "Русский", "English" }, Id = "BollLanguage",
        Callback = function(value) window:SetLanguage(value == "English" and "en" or "ru") end })
    local config = settingsTab:CreateSection("Конфиг", "Full")
    config:CreateButton({ Name = "Сохранить настройки", Callback = function() window:SaveConfig() end })
    config:CreateButton({ Name = "Загрузить настройки", Callback = function() window:LoadConfig() end })
    if options.Language then window:SetLanguage(options.Language) end
    if options.Splash ~= false then playSplash(window, options) end
    return window
end

function BollUI:Destroy()
    for i = #self._windows, 1, -1 do self._windows[i]:Destroy() end
end

local environment = type(getgenv) == "function" and getgenv() or _G
if environment.BollUIMini then pcall(function() environment.BollUIMini:Destroy() end) end
environment.BollUIMini = BollUI

return BollUI
