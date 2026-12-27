-- Тест BOLL UI 7.21. Загружает библиотеку с GitHub.
local URL = "https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.21.lua"
local BollUI = loadstring(game:HttpGet(URL))():Ignite()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local store = type(getgenv) == "function" and getgenv() or _G
if store.BollTestStop then pcall(store.BollTestStop) end

local speedOn, speed = false, 32
local jumpOn, jump = false, 80
local noclipOn = false
local normalSpeed, normalJump, normalUseJump = nil, nil, nil
local changedParts = {}

local function humanoid()
    local character = player.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function restoreSpeed()
    local h = humanoid()
    if h and normalSpeed then h.WalkSpeed = normalSpeed end
    normalSpeed = nil
end

local function restoreJump()
    local h = humanoid()
    if h and normalJump then
        h.JumpPower = normalJump
        h.UseJumpPower = normalUseJump
    end
    normalJump = nil
end

local function restoreCollision()
    for part in pairs(changedParts) do
        if part.Parent then part.CanCollide = true end
    end
    table.clear(changedParts)
end

local function allOff()
    speedOn, jumpOn, noclipOn = false, false, false
    restoreSpeed()
    restoreJump()
    restoreCollision()
end

local connections = {
    RunService.Heartbeat:Connect(function()
        local h = humanoid()
        if not h then return end
        if speedOn then
            normalSpeed = normalSpeed or h.WalkSpeed
            h.WalkSpeed = speed
        end
        if jumpOn then
            if not normalJump then
                normalJump, normalUseJump = h.JumpPower, h.UseJumpPower
            end
            h.UseJumpPower = true
            h.JumpPower = jump
        end
    end),
    RunService.Stepped:Connect(function()
        local character = noclipOn and player.Character
        if not character then return end
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                changedParts[part] = true
                part.CanCollide = false
            end
        end
    end),
    player.CharacterAdded:Connect(function()
        normalSpeed, normalJump = nil, nil
        table.clear(changedParts)
    end),
}

store.BollTestStop = function()
    allOff()
    for _, connection in ipairs(connections) do connection:Disconnect() end
end

-- окно кей-системы со случайным тестовым ключом прямо на экране
local function testKey()
    local key = "TEST-" .. math.random(1000, 9999)
    return BollUI:CreateKeySystem({
        Title = "Проверка кей-системы",
        Note = "Тестовый ключ: " .. key .. "  |  Введите его и нажмите «Проверить».",
        Key = key,
        KeyLink = key, -- в тесте кнопка ссылки копирует сам ключ (Get Key)
        SaveKey = false,
    })
end

local function buildHub()
    local Window = BollUI:CreateWindow({ Name = "Тестовый хаб", Subtitle = "BOLL UI 7.21" })
    if not Window then return end

    local tab = Window:CreateTab("Тест", "T")

    local move = tab:CreateSection("Движение")
    move:CreateToggle({ Id = "TestSpeed", Name = "Ускорение", Default = false, Callback = function(on)
        speedOn = on
        if not on then restoreSpeed() end
    end })
    move:CreateSlider({ Id = "TestSpeedValue", Name = "Скорость", Min = 16, Max = 100, Default = speed,
        Callback = function(value) speed = value end })
    move:CreateToggle({ Id = "TestJump", Name = "Супер прыжок", Default = false, Callback = function(on)
        jumpOn = on
        if not on then restoreJump() end
    end })
    move:CreateSlider({ Id = "TestJumpValue", Name = "Сила прыжка", Min = 50, Max = 200, Default = jump,
        Callback = function(value) jump = value end })
    move:CreateToggle({ Id = "TestNoclip", Name = "Noclip", Default = false, Callback = function(on)
        noclipOn = on
        if not on then restoreCollision() end
    end })

    local writing = tab:CreateSection("Ввод текста")
    writing:CreateTextbox({ Id = "TestText", Name = "Напишите текст", Placeholder = "Текст",
        Callback = function(text)
            if text ~= "" then BollUI:Notify("Вы написали", text) end
        end })

    local check = tab:CreateSection("Проверки")
    check:CreateButton({ Name = "Протестировать кей-систему", Callback = function()
        task.defer(function()
            allOff()
            Window:Destroy()
            local passed = testKey()
            buildHub()
            BollUI:Notify("Кей-система", passed and "Проверка пройдена" or "Проверка не пройдена")
        end)
    end })
    check:CreateButton({ Name = "Показать скорость и прыжок", Callback = function()
        local h = humanoid()
        BollUI:Notify("Тест", h and ("WalkSpeed = " .. h.WalkSpeed .. ", JumpPower = " .. h.JumpPower)
            or "Персонаж не найден")
    end })
    check:CreateButton({ Name = "Выключить всё", Callback = function()
        allOff()
        BollUI:Notify("Тест", "Функции выключены")
    end })
end

if testKey() then buildHub() end
