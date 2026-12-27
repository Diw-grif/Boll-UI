# Boll UI v7.21

[English](#english) | [Русский](#русский)

## English

A pixel-style Roblox UI library inspired by Terraria.

### Quick start

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.21.lua"))()
BollUI:Ignite()

local Window = BollUI:CreateWindow({ Name = "My Hub" })
```

### Example

A ready template for those who are new or don't feel like writing it themselves. It is optional.

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.21.lua"))()
BollUI:Ignite()

local Window = BollUI:CreateWindow({
    Name = "My Hub",
})

local Tab = Window:CreateTab("Main Features")
local Section = Tab:CreateSection("Section")

Section:CreateButton({
    Name = "Button",
    Callback = function()
        BollUI:Notify("My Hub", "It works")
    end,
})

Section:CreateToggle({
    Name = "Toggle",
    Default = false,
    Callback = function(on) print(on) end,
})

Section:CreateSlider({
    Name = "Slider",
    Min = 0, Max = 100, Default = 50,
    Callback = function(value) print(value) end,
})
```

### Key system (optional)

```lua
local Window = BollUI:CreateWindow({
    Name = "My Hub",
    KeySystem = true,
    KeySettings = {
        Key = "MY-KEY",
        SaveKey = true,
        KeyLink = "https://example.com/getkey",
    },
})
if not Window then return end
```

For personal keys use one of: `UserKeys = { [userId] = "key" }`, `Secret = "text"` or `Validate = function(key, player) ... end`.

Checks inside a script can be bypassed by anyone who edits it.

### Themes

Terra is the main style. Midnight, Crimson and Aurora can be picked in Settings.

| Command (before `CreateWindow`) | What it does |
|---|---|
| `BollUI:RemoveTheme("Crimson")` | removes one theme from the list |
| `BollUI:RemoveAllThemes()` | keeps only Terra |
| `BollUI:AddTheme("Name", colors)` | adds your own theme |

### More commands

| Command | What it does |
|---|---|
| `Window:SaveConfig()` / `Window:LoadConfig()` | saves and loads settings |
| `Window:AllOff()` | turns off all toggles |
| `Window:SetScale(1.2)` | menu size |
| `Window:SetHotkey(Enum.KeyCode.X)` | show/hide key |
| `Window:SetLanguage("ru")` | Russian built-in text |
| `BollUI:Notify(title, message, seconds)` | notification |

Tap the number next to a slider to type a value.

## Русский

Пиксельная UI-библиотека для Roblox в духе Terraria.

### Быстрый старт

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.21.lua"))()
BollUI:Ignite()

local Window = BollUI:CreateWindow({ Name = "My Hub" })
```

### Пример (Boll Example)

Готовый шаблон для тех, кто не разбирается или кому лень писать самому. Он не обязателен.

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.21.lua"))()
BollUI:Ignite()

local Window = BollUI:CreateWindow({
    Name = "My Hub",
})

local Tab = Window:CreateTab("Main Features")
local Section = Tab:CreateSection("Section")

Section:CreateButton({
    Name = "Button",
    Callback = function()
        BollUI:Notify("My Hub", "It works")
    end,
})

Section:CreateToggle({
    Name = "Toggle",
    Default = false,
    Callback = function(on) print(on) end,
})

Section:CreateSlider({
    Name = "Slider",
    Min = 0, Max = 100, Default = 50,
    Callback = function(value) print(value) end,
})
```

### Кей-система (по желанию)

```lua
local Window = BollUI:CreateWindow({
    Name = "My Hub",
    KeySystem = true,
    KeySettings = {
        Key = "MY-KEY",
        SaveKey = true,
        KeyLink = "https://example.com/getkey",
    },
})
if not Window then return end
```

Для личных ключей выберите одно: `UserKeys = { [userId] = "ключ" }`, `Secret = "текст"` или `Validate = function(key, player) ... end`.

Проверку внутри скрипта может обойти тот, кто умеет его менять.

### Темы

Terra — основной стиль. Midnight, Crimson и Aurora выбираются в Settings.

| Команда (до `CreateWindow`) | Что делает |
|---|---|
| `BollUI:RemoveTheme("Crimson")` | убирает одну тему из списка |
| `BollUI:RemoveAllThemes()` | оставляет только Terra |
| `BollUI:AddTheme("Name", colors)` | добавляет свою тему |

### Другие команды

| Команда | Что делает |
|---|---|
| `Window:SaveConfig()` / `Window:LoadConfig()` | сохраняет и загружает настройки |
| `Window:AllOff()` | выключает все тогглы |
| `Window:SetScale(1.2)` | размер меню |
| `Window:SetHotkey(Enum.KeyCode.X)` | клавиша показа меню |
| `Window:SetLanguage("ru")` | русские встроенные тексты |
| `BollUI:Notify(title, message, seconds)` | уведомление |

Нажмите на число у ползунка, чтобы вписать значение вручную.
