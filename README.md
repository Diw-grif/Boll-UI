# Boll UI Gen 3 (v7.21)

UI-библиотека для Roblox в пиксельном стиле Террарии: окно на верёвках, свой кристалл-логотип, кей-система.
A Terraria-style pixel UI library for Roblox: a window on ropes, a crystal logo and a built-in key system.

[Русский](#русский) · [English](#english)

---

## Русский

### Быстрый старт   

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.21.lua))()

local Window = BollUI:Ignite():CreateWindow({ Name = "Мой хаб", Language = "ru" })
```

Нужны две команды: `Ignite()` запускает библиотеку, `CreateWindow()` создаёт меню. Без `Ignite()` будет ошибка.

### Первая вкладка

```lua
local Tab = Window:CreateTab("Функции", "gear")
local Section = Tab:CreateSection("Основное")

Section:CreateButton({ Name = "Кнопка", Callback = function() print("Нажато") end })

local Toggle = Section:CreateToggle({
    Id = "MyToggle", Name = "Переключатель", Default = false,
    Callback = function(value) print(value) end,
})

Section:CreateSlider({
    Id = "MySlider", Name = "Слайдер", Min = 0, Max = 100, Default = 50,
    Callback = function(value) print(value) end,
})

Section:CreateDropdown({
    Id = "MyList", Name = "Список", Options = { "Один", "Два" }, Default = "Один",
    Callback = function(value) print(value) end,
})

Section:CreateTextbox({
    Name = "Текст", Placeholder = "Напиши что-нибудь",
    Callback = function(value) print(value) end,
})

Section:CreateColorPicker({ Name = "Цвет", Callback = function(color) print(color) end })

Section:CreateKeybind({ Name = "Клавиша", Default = Enum.KeyCode.E, Callback = function() print("E") end })

BollUI:Notify("Мой хаб", "Всё загружено", 3)
```

У переключателя, слайдера и списка есть `:Get()` и `:Set(значение)`.

### Настройки окна

| Параметр | Что делает |
|---|---|
| `Name`, `Subtitle` | Название и подпись |
| `Theme` | `Terra`, `Midnight`, `Crimson`, `Aurora` |
| `Language = "ru"` | Русский интерфейс |
| `Splash = false` | Без экрана загрузки |
| `SplashColor` | `red`, `green`, `yellow`, `purple` |
| `SplashShade` | Оттенок от 1 до 6 |
| `SplashDuration` | Длительность загрузки в секундах |
| `EasterEgg = false` | Выключить пиксельного человечка |
| `KeySystem`, `KeySettings` | Кей-система |

### Кей-система

```lua
local Window = BollUI:Ignite():CreateWindow({
    Name = "Мой хаб",
    KeySystem = true,
    KeySettings = {
        Key = { "MY-KEY" },
        SaveKey = true,
        KeyLink = "https://example.com/key",
        Note = "Получи ключ по ссылке",
        MaxAttempts = 5,
    },
})
if not Window then return end
```

Вместо `Key` можно использовать `Secret` (свой ключ для каждого игрока, его выдаёт `BollUI:MakeUserKey(userId, secret)`), `UserKeys` (таблица `[UserId] = ключ`) или `Validate` (своя функция проверки, должна вернуть `true`).

Проверка идёт на стороне игрока, поэтому это не защита от взлома.

### Все элементы секции

| Метод | Элемент |
|---|---|
| `CreateButton`, `CreateConfirmButton` | Кнопка и кнопка с подтверждением |
| `CreateButtonGroup` | Несколько кнопок |
| `CreateToggle`, `CreateSwitchGroup` | Переключатели |
| `CreateSlider`, `CreateStepper` | Числа |
| `CreateDropdown`, `CreateMultiDropdown` | Списки с одним или несколькими выборами |
| `CreateRadioGroup`, `CreateSegmentedControl` | Выбор варианта |
| `CreateTextbox`, `CreateSearchBox`, `CreateSearchFilter` | Ввод и поиск |
| `CreateColorPicker`, `CreateColorPreset` | Цвета |
| `CreateKeybind`, `CreateKeybindHint` | Клавиши |
| `CreateLabel`, `CreateParagraph`, `CreateDivider` | Текст и разделители |
| `CreateProgressBar` | Полоса прогресса |
| `CreateStatusCard`, `CreateInfoCard` | Карточки |
| `CreateCollapsible` | Сворачиваемый блок |
| `CreateNotificationButton` | Кнопка с уведомлением |
| `CreatePlayerSpectator` | Наблюдение за игроками |

### Управление окном

| Команда | Что делает |
|---|---|
| `Window:SelectTab(name)`, `Window:RemoveTab(name)` | Открыть или убрать вкладку |
| `Window:SetScale(1.2)` | Размер от 0.7 до 1.4 |
| `Window:Center()`, `Window:ResetPosition()` | Вернуть на место |
| `Window:SetHotkey(Enum.KeyCode.K)` | Клавиша скрытия (по умолчанию правый Ctrl) |
| `Window:SetLanguage("ru")` | Русский язык |
| `Window:SaveConfig()`, `Window:LoadConfig()` | Сохранить и загрузить настройки |
| `Window:AllOff()` | Выключить все переключатели |
| `Window:Confirm({ Message = "Точно?" })` | Окно подтверждения |
| `Window:RegisterCommand(name, fn, desc)` | Своя команда |
| `Window:OpenCommandPalette()` | Палитра команд |
| `Window:Destroy()` | Закрыть меню |

### Темы и внешний вид

`BollUI:SetTheme(name)`, `BollUI:AddTheme(name, colors)`, `BollUI:RemoveTheme(name)`, `BollUI:SetColor(key, color)`, `BollUI:SetLogo("rbxassetid://ID")`, `BollUI:SetCornerRadius(n)`, `BollUI:SetTransparency(n)`, `BollUI:SetAnimationsEnabled(false)`.

Профили: `CreateProfile`, `LoadProfile`, `DeleteProfile`, `ExportProfile`, `ImportProfile`.

### Фишки

- Окно спускается на двух верёвках из пиксельных звеньев.
- Увеличь размер выше 100% в настройках: окно задёргается, верёвки порвутся, окно упадёт и вернётся.
- Кристалл нарисован прямо в коде, загружать картинку не нужно.
- Готовые вкладки: Main, Credits, Search, Settings и уведомления.
- Boll UI Doctor находит проблемы интерфейса.

### Пасхалки

- Иногда из-за края окна выглядывает пиксельный человечек. Нажми на него два раза подряд.
- Нажми три раза на логотип за две секунды: откроется Doctor.
- Нетерпеливым: `Window:ShowEasterEgg()`.

### Как я это делал

Я хотел библиотеку, которую узнаёшь с первого взгляда, а не очередное плоское меню. Делал версию за версией: пробовал, смотрел, что не нравится, и переделывал. Сначала была тема Aurora, потом я пришёл к пиксельному стилю Террарии. Отдельно доводил экран загрузки, верёвки и логотип, чтобы окно ощущалось живым.

---

## English

### Quick start

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.21.lua"))()

local Window = BollUI:Ignite():CreateWindow({ Name = "My Hub" })
```

It takes two calls: `Ignite()` starts the library and `CreateWindow()` builds the menu. Without `Ignite()` you get an error.

### Your first tab

```lua
local Tab = Window:CreateTab("Features", "gear")
local Section = Tab:CreateSection("Basics")

Section:CreateButton({ Name = "Button", Callback = function() print("Clicked") end })

local Toggle = Section:CreateToggle({
    Id = "MyToggle", Name = "Toggle", Default = false,
    Callback = function(value) print(value) end,
})

Section:CreateSlider({
    Id = "MySlider", Name = "Slider", Min = 0, Max = 100, Default = 50,
    Callback = function(value) print(value) end,
})

Section:CreateDropdown({
    Id = "MyList", Name = "List", Options = { "One", "Two" }, Default = "One",
    Callback = function(value) print(value) end,
})

Section:CreateTextbox({
    Name = "Text", Placeholder = "Type something",
    Callback = function(value) print(value) end,
})

Section:CreateColorPicker({ Name = "Color", Callback = function(color) print(color) end })

Section:CreateKeybind({ Name = "Key", Default = Enum.KeyCode.E, Callback = function() print("E") end })

BollUI:Notify("My Hub", "Loaded", 3)
```

Toggles, sliders and dropdowns have `:Get()` and `:Set(value)`.

### Window options

| Option | Effect |
|---|---|
| `Name`, `Subtitle` | Title and subtitle |
| `Theme` | `Terra`, `Midnight`, `Crimson`, `Aurora` |
| `Language = "ru"` | Russian interface |
| `Splash = false` | No loading screen |
| `SplashColor` | `red`, `green`, `yellow`, `purple` |
| `SplashShade` | Shade from 1 to 6 |
| `SplashDuration` | Loading time in seconds |
| `EasterEgg = false` | Hide the pixel guy |
| `KeySystem`, `KeySettings` | Key system |

### Key system

```lua
local Window = BollUI:Ignite():CreateWindow({
    Name = "My Hub",
    KeySystem = true,
    KeySettings = {
        Key = { "MY-KEY" },
        SaveKey = true,
        KeyLink = "https://example.com/key",
        Note = "Get your key from the link",
        MaxAttempts = 5,
    },
})
if not Window then return end
```

Instead of `Key` you can use `Secret` (a personal key per player, made by `BollUI:MakeUserKey(userId, secret)`), `UserKeys` (a `[UserId] = key` table) or `Validate` (your own function that returns `true`).

The check runs on the player's side, so it is not tamper-proof.

### All section elements

| Method | Element |
|---|---|
| `CreateButton`, `CreateConfirmButton` | Button and confirm button |
| `CreateButtonGroup` | Several buttons |
| `CreateToggle`, `CreateSwitchGroup` | Toggles |
| `CreateSlider`, `CreateStepper` | Numbers |
| `CreateDropdown`, `CreateMultiDropdown` | Single and multi select |
| `CreateRadioGroup`, `CreateSegmentedControl` | Pick one |
| `CreateTextbox`, `CreateSearchBox`, `CreateSearchFilter` | Input and search |
| `CreateColorPicker`, `CreateColorPreset` | Colors |
| `CreateKeybind`, `CreateKeybindHint` | Keys |
| `CreateLabel`, `CreateParagraph`, `CreateDivider` | Text and dividers |
| `CreateProgressBar` | Progress bar |
| `CreateStatusCard`, `CreateInfoCard` | Cards |
| `CreateCollapsible` | Collapsible block |
| `CreateNotificationButton` | Button with a notification |
| `CreatePlayerSpectator` | Player spectator |

### Window control

| Call | Effect |
|---|---|
| `Window:SelectTab(name)`, `Window:RemoveTab(name)` | Open or remove a tab |
| `Window:SetScale(1.2)` | Size from 0.7 to 1.4 |
| `Window:Center()`, `Window:ResetPosition()` | Move the window back |
| `Window:SetHotkey(Enum.KeyCode.K)` | Hide key (Right Ctrl by default) |
| `Window:SetLanguage("ru")` | Switch to Russian |
| `Window:SaveConfig()`, `Window:LoadConfig()` | Save and load settings |
| `Window:AllOff()` | Turn every toggle off |
| `Window:Confirm({ Message = "Sure?" })` | Confirmation dialog |
| `Window:RegisterCommand(name, fn, desc)` | Custom command |
| `Window:OpenCommandPalette()` | Command palette |
| `Window:Destroy()` | Close the menu |

### Themes and looks

`BollUI:SetTheme(name)`, `BollUI:AddTheme(name, colors)`, `BollUI:RemoveTheme(name)`, `BollUI:SetColor(key, color)`, `BollUI:SetLogo("rbxassetid://ID")`, `BollUI:SetCornerRadius(n)`, `BollUI:SetTransparency(n)`, `BollUI:SetAnimationsEnabled(false)`.

Profiles: `CreateProfile`, `LoadProfile`, `DeleteProfile`, `ExportProfile`, `ImportProfile`.

### Features

- The window drops in on two ropes made of pixel links.
- Set the size above 100% in Settings: the window shakes, the ropes snap, it falls and comes back.
- The crystal logo is drawn in code, so there is no image to upload.
- Ready-made tabs: Main, Credits, Search, Settings and notifications.
- Boll UI Doctor finds interface problems.

### Easter eggs

- Sometimes a pixel guy peeks out from behind the window. Tap him twice.
- Tap the logo three times within two seconds to open the Doctor.
- Impatient? `Window:ShowEasterEgg()`.

### How I made it

I wanted a library you recognize at a glance, not another flat menu. I built it version by version: tried it, noticed what I did not like and reworked it. It started with the Aurora theme and then moved to a Terraria pixel style. I spent extra time on the loading screen, the ropes and the logo so the window feels alive.
