--[[
    Boll UI Gen 2 v0.90
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local BollUI = { Version = "0.90" }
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

local function make(class, props, parent)
    local object = Instance.new(class)
    for key, value in pairs(props or {}) do object[key] = value end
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
    local function paint()
        box.Text = value and "ON" or "OFF"
        box.BackgroundColor3 = value and T.Good or T.Panel2
    end
    local function set(new, notify)
        value = new == true
        paint()
        if notify then fire(options.Callback, value) end
    end
    paint()
    box.Activated:Connect(function() set(not value, true) end)
    return { Set = function(_, new) set(new, false) end, Get = function() return value end }
end

function Section:CreateSlider(options)
    options = options or {}
    local min = tonumber(options.Min) or 0
    local max = tonumber(options.Max) or 100
    if max <= min then max = min + 1 end
    local value = math.clamp(tonumber(options.Default) or min, min, max)
    local row = frame(self.Frame, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40) })
    local title = label(row, options.Name or "Slider")
    title.Size = UDim2.new(1, -60, 0, 20)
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
        if notify then fire(options.Callback, value) end
    end
    local function fromX(x)
        local alpha = math.clamp((x - rail.AbsolutePosition.X) / math.max(1, rail.AbsoluteSize.X), 0, 1)
        set(min + (max - min) * alpha, true)
    end
    local dragging = false
    rail.InputBegan:Connect(function(input)
        if isPress(input) then dragging = true fromX(input.Position.X) end
    end)
    track(self.Window, UserInputService.InputChanged:Connect(function(input)
        if dragging and isMove(input) then fromX(input.Position.X) end
    end))
    track(self.Window, UserInputService.InputEnded:Connect(function(input)
        if isPress(input) then dragging = false end
    end))
    set(value, false)
    return { Set = function(_, new) set(new, false) end, Get = function() return value end }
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
        title.Text = (options.Name or "Value") .. ": " .. value
        if notify then fire(options.Callback, value) end
    end
    for index, sign in ipairs({ "-", "+" }) do
        local item = button(row, sign, 26)
        item.Size = UDim2.fromOffset(32, 26)
        item.Position = UDim2.new(1, -70 + (index - 1) * 38, 0, 2)
        item.Activated:Connect(function() set(value + (sign == "+" and step or -step), true) end)
    end
    set(value, false)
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
    return { Set = function(_, v) input.Text = tostring(v) end, Get = function() return input.Text end }
end

function Section:CreateKeybind(options)
    options = options or {}
    local current = options.Default or Enum.KeyCode.RightShift
    local listening = false
    local name = options.Name or "Keybind"
    local item = button(self.Frame, "")
    local function paint() item.Text = name .. ": " .. (listening and "..." or current.Name) end
    paint()
    item.Activated:Connect(function() listening = true paint() end)
    track(self.Window, UserInputService.InputBegan:Connect(function(input, processed)
        if processed or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if listening then
            current, listening = input.KeyCode, false
            paint()
            fire(options.Callback, current)
        elseif input.KeyCode == current then
            fire(options.Callback, current)
        end
    end))
    return {
        Set = function(_, key) current = key paint() end,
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
        head.Text = name .. ": " .. tostring(selected)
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
        head.Text = name .. ": " .. #get()
    end
    refresh()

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
    label(box, name or "Section", 12, T.Accent2)
    return setmetatable({ Frame = box, Window = self.Window }, Section)
end

---------------------------------------------------------------- окно

local Window = {}
Window.__index = Window

function Window:CreateTab(name, icon)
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
    local asset = ICONS[icon] or string.match(tostring(icon), "%d%d%d%d%d+") or ICONS.terminal
    make("ImageLabel", { BackgroundTransparency = 1, Image = "rbxassetid://" .. asset,
        Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(10, 8) }, nav)
    nav.Visible = name ~= "Settings"

    local tab = setmetatable({ Name = name, Page = page, Button = nav, Window = self, Order = 0 }, Tab)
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
        other.Button.BackgroundColor3 = other == tab and T.Accent or T.Panel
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

---------------------------------------------------------------- запуск

function BollUI:Ignite()
    self._ignited = true
    return self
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

    local window, top = buildWindow({ Title = title, Subtitle = options.Subtitle })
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
    return window
end

function BollUI:Destroy()
    for i = #self._windows, 1, -1 do self._windows[i]:Destroy() end
end

local environment = type(getgenv) == "function" and getgenv() or _G
if environment.BollUIMini then pcall(function() environment.BollUIMini:Destroy() end) end
environment.BollUIMini = BollUI

return BollUI
