# Boll UI Gen 4 v0.1R

[Русский](#ru) · [English](#en)

<a id="ru"></a>

# Русский

## 1. Запуск

Эта строка открывает пробное меню с экраном загрузки. Вместо `ССЫЛКА` вставь raw-ссылку на `Boll_UI_Gen4_v0.1R.lua`.

```lua
loadstring(game:HttpGet("ССЫЛКА"))()
```

## 2. Первый скрипт

Вызови `Boll:Ignite()` сразу после загрузки, тогда пробное меню не откроется. Все примеры ниже пиши после этого кода.

```lua
local Boll = loadstring(game:HttpGet("ССЫЛКА"))()
Boll:Ignite()

local Window = Boll:CreateWindow({Name = "Мой хаб", Theme = "Midnight"})
local Home = Window:CreateTab("Главная", "home")

Home:CreateButton({Name = "Привет", Callback = function()
    Window:Notify({Title = "Boll UI", Content = "Привет!", Duration = 4})
end})
```

## 3. Настройки окна

| Настройка | Что делает |
|---|---|
| `Name` | название хаба |
| `Theme` | `"Midnight"`, `"Crimson"`, `"Terra"` |
| `Logo` | свой большой логотип |
| `Icon` | значок рядом с названием |
| `Splash = false` | без экрана загрузки |
| `ToggleKey` | клавиша скрытия, обычно `RightShift` |
| `ConfigName` | имя файла настроек |
| `KeepStats = true` | не убирать свои FPS и пинг |
| `KeySystem`, `KeySettings` | вход по ключу (раздел 11) |

Размер окна подстраивается под экран сам. Крестик сворачивает меню в круглую кнопку, нажатие на неё открывает его снова. Окно перетаскивается за логотип, кнопку можно двигать пальцем.

Сверху слева видны пинг и FPS, справа время и длительность сессии. Поле поиска ищет по элементам открытой вкладки.

## 4. Вкладки и значки

Если не указать значок, он подберётся по названию. `SetTabIcon` ставит свою картинку, сколько угодно раз, до или после создания вкладки. Название должно совпадать буква в букву.

```lua
local Visual = Window:CreateTab("Визуал")
Window:SetTabIcon("Визуал", "eye")
Window:SetTabIcon("Главная", 1234567890)
Visual:SetIcon("star")
```

Картинка: имя встроенного значка, номер ассета, ссылка `https://...png` или файл инжектора. Ссылки и файлы работают только с `getcustomasset`.

Встроенные значки: `filter shield home player teleport world heart bolt fire car key folder flag gift music info trophy lock star masks sword bell search dashboard terminal robot eye gear coins chevron`.

```lua
Window:SetLogo("star")
Window:SetIcon("bolt")
Window:SetName("Новое имя")
```

## 5. Основные элементы

```lua
Home:CreateSection("ОСНОВНОЕ")
Home:CreateDivider()
Home:CreateLabel("Просто надпись")
Home:CreateParagraph({Title = "Заголовок", Content = "Длинный текст"})
```

**Переключатель и слайдер.** `Icon` работает у кнопки и переключателя, `Suffix` добавляет единицу к числу.

```lua
Home:CreateToggle({Name = "Полёт", CurrentValue = false, Icon = "bolt",
    Callback = function(on) print(on) end})
Home:CreateSlider({Name = "Скорость", Range = {16, 100}, Increment = 1, CurrentValue = 16,
    Suffix = "ед.", Callback = function(value) print(value) end})
```

**Списки.** С `MultipleOptions` можно выбрать несколько пунктов, тогда в `Callback` приходит таблица.

```lua
Home:CreateDropdown({Name = "Список", Options = {"A", "B"}, CurrentOption = "A",
    Callback = function(choice) print(choice) end})
Home:CreateDropdown({Name = "Несколько", Options = {"A", "B"}, MultipleOptions = true,
    Callback = function(list) print(#list) end})
```

**Текст, клавиша, цвет, картинка.** `Callback` клавиши срабатывает при её нажатии, выбор цвета передаёт цвет и прозрачность (альфу).

```lua
Home:CreateInput({Name = "Текст", Placeholder = "напиши...",
    Callback = function(text) print(text) end})
Home:CreateKeybind({Name = "Клавиша", CurrentKeybind = Enum.KeyCode.F,
    Callback = function(key) print(key) end})
Home:CreateColorPicker({Name = "Цвет", Color = Color3.fromRGB(140, 72, 226), Alpha = 1,
    Callback = function(color, alpha) print(color, alpha) end})
Home:CreateImage({Image = "trophy", Height = 72})
```

## 6. Дополнительные элементы

Число кнопками, выбор в одну строку и список с галочками:

```lua
Home:CreateStepper({Name = "Число", Min = 0, Max = 10, Increment = 1, Callback = print})
Home:CreateSegment({Name = "Режим", Options = {"Мягко", "Быстро"}, Callback = print})
Home:CreateChecklist({Name = "Выбор", Options = {"ESP", "Имена"}, Callback = print})
```

Прогресс (0–100) и живой график. График сам опрашивает `Source` раз в `Interval` секунд, или добавляй числа через `graph:Push(число)`.

```lua
local bar = Home:CreateProgress({Name = "Загрузка", CurrentValue = 30})
bar:Set(80)
local graph = Home:CreateGraph({Name = "Монеты"})
graph:Push(10)
```

Кнопка с удержанием, поле для копирования, карточка игрока и таймер:

```lua
Home:CreateHoldButton({Name = "Держи", HoldTime = 1, Callback = function() print("готово") end})
Home:CreateCopyBox({Name = "Ссылка", Text = "моя ссылка"})
local card = Home:CreatePlayerCard({})
card:Set(game.Players.LocalPlayer)
local timer = Home:CreateCountdown({Name = "Таймер", Seconds = 60, Callback = function() print("время") end})
timer:Start()
timer:Stop()
```

## 7. Управление элементом

```lua
local toggle = Home:CreateToggle({Name = "Премиум"})
toggle:Set(true)
print(toggle.Value)
toggle:Lock("Только premium")
toggle:Unlock()
toggle:SetVisible(false)
toggle:Destroy()
```

Ещё есть `Button:Set("текст")`, `Dropdown:SetOptions({...})` (или `Refresh`), `Label:Set("текст")`, `Paragraph:Set("заголовок", "текст")`. У секции и разделителя методов нет, абзац нельзя заблокировать.

## 8. Окна, уведомления, кнопки снизу

```lua
Window:Notify({Title = "Готово", Content = "Текст", Duration = 4, Image = "star"})
Window:Dialog({Title = "Точно?", Content = "Подтверди действие", Confirm = "Да", Cancel = "Нет",
    Callback = function() print("да") end, OnCancel = function() print("нет") end})
Window:AddAction("Свернуть", function() Window:Toggle() end)
Window:SetTheme("Crimson")
Window:SetVisibility(true)
print(Window:IsVisible())
```

## 9. Виджеты

Плавающие кнопки поверх игры, их можно перетаскивать. `Type = "Toggle"` делает переключатель, без него это обычная кнопка. Есть настройки `Position`, `Width`, `CurrentValue`.

```lua
local widget = Window:CreateWidget({Text = "Полёт", Icon = "bolt", Type = "Toggle", Callback = print})
widget:SetText("Полёт 2")
widget:Set(true)
widget:SetVisible(false)
widget:Destroy()
```

## 10. Сохранение настроек

Сохраняются только элементы с `Flag`. Нужны файловые функции инжектора. Загружай настройки после создания элементов.

```lua
Home:CreateToggle({Name = "Авто", Flag = "auto"})
Window:SaveConfig()
Window:LoadConfig()
Window:SaveProfile("пвп")
Window:LoadProfile("пвп")
Window:DeleteProfile("пвп")
local text = Window:ExportConfig()
Window:ImportConfig(text)
Window:ResetDefaults()
```

## 11. Ключ-система

Этим кодом замени обычную строку `CreateWindow`. Ключ проверяется прямо в скрипте, поэтому это слабая защита.

```lua
local Window = Boll:CreateWindow({Name = "Мой хаб", KeySystem = true,
    KeySettings = {Title = "Мой хаб", Key = {"123"}, Note = "Введи ключ", SaveKey = true}})
```

## 12. FPS и пинг на вкладке Home

Они уже показаны сверху. Поэтому на вкладке Home («Home», «Main», «Главная», «Дом») свои надписи, строки абзацев, графики и полосы прогресса про FPS и пинг убираются сами. Остальное остаётся, кнопки вроде «FPS Boost» тоже. Отключить: `KeepStats = true`.

## 13. Если что-то не так

- **Ничего не открылось:** проверь, что ссылка ведёт на raw-файл.
- **Не видно своих картинок:** инжектору нужен `getcustomasset`.
- **Настройки не сохраняются:** нужны `writefile`, `readfile`, `isfile`.

Закрыть меню полностью:

```lua
Window:Destroy()
```

---

<a id="en"></a>

# English

## 1. Launch

This line opens a demo menu with the loading screen. Replace `LINK` with the raw link to `Boll_UI_Gen4_v0.1R.lua`.

```lua
loadstring(game:HttpGet("LINK"))()
```

## 2. Your first script

Call `Boll:Ignite()` right after loading so the demo menu stays closed. Put all the examples below after this code.

```lua
local Boll = loadstring(game:HttpGet("LINK"))()
Boll:Ignite()

local Window = Boll:CreateWindow({Name = "My Hub", Theme = "Midnight"})
local Home = Window:CreateTab("Home", "home")

Home:CreateButton({Name = "Hello", Callback = function()
    Window:Notify({Title = "Boll UI", Content = "Hello!", Duration = 4})
end})
```

## 3. Window options

| Option | What it does |
|---|---|
| `Name` | hub name |
| `Theme` | `"Midnight"`, `"Crimson"`, `"Terra"` |
| `Logo` | your own large logo |
| `Icon` | icon next to the name |
| `Splash = false` | no loading screen |
| `ToggleKey` | hide key, `RightShift` by default |
| `ConfigName` | settings file name |
| `KeepStats = true` | keep your own FPS and ping |
| `KeySystem`, `KeySettings` | key system (section 11) |

The window sizes itself to the screen. The cross collapses the menu into a round button, and tapping it opens the menu again. Drag the window by its logo; the round button can be dragged too.

Ping and FPS are shown at the top left, the clock and session time at the top right. The search box filters the open tab.

## 4. Tabs and icons

Without an icon, one is picked from the tab name. `SetTabIcon` sets your own image, as many times as you like, before or after the tab is created. The name must match exactly.

```lua
local Visual = Window:CreateTab("Visual")
Window:SetTabIcon("Visual", "eye")
Window:SetTabIcon("Home", 1234567890)
Visual:SetIcon("star")
```

An image can be a built-in icon name, an asset id, an `https://...png` link or an executor file. Links and files need `getcustomasset`.

Built-in icons: `filter shield home player teleport world heart bolt fire car key folder flag gift music info trophy lock star masks sword bell search dashboard terminal robot eye gear coins chevron`.

```lua
Window:SetLogo("star")
Window:SetIcon("bolt")
Window:SetName("New name")
```

## 5. Basic elements

```lua
Home:CreateSection("MAIN")
Home:CreateDivider()
Home:CreateLabel("A simple label")
Home:CreateParagraph({Title = "Title", Content = "A longer text"})
```

**Toggle and slider.** `Icon` works on buttons and toggles; `Suffix` adds a unit to the number.

```lua
Home:CreateToggle({Name = "Fly", CurrentValue = false, Icon = "bolt",
    Callback = function(on) print(on) end})
Home:CreateSlider({Name = "Speed", Range = {16, 100}, Increment = 1, CurrentValue = 16,
    Suffix = "sps", Callback = function(value) print(value) end})
```

**Dropdowns.** With `MultipleOptions` you can pick several items, and `Callback` receives a table.

```lua
Home:CreateDropdown({Name = "List", Options = {"A", "B"}, CurrentOption = "A",
    Callback = function(choice) print(choice) end})
Home:CreateDropdown({Name = "Several", Options = {"A", "B"}, MultipleOptions = true,
    Callback = function(list) print(#list) end})
```

**Input, keybind, color, image.** The keybind `Callback` runs when the key is pressed; the color picker passes the color and alpha.

```lua
Home:CreateInput({Name = "Text", Placeholder = "type...",
    Callback = function(text) print(text) end})
Home:CreateKeybind({Name = "Key", CurrentKeybind = Enum.KeyCode.F,
    Callback = function(key) print(key) end})
Home:CreateColorPicker({Name = "Color", Color = Color3.fromRGB(140, 72, 226), Alpha = 1,
    Callback = function(color, alpha) print(color, alpha) end})
Home:CreateImage({Image = "trophy", Height = 72})
```

## 6. Extra elements

A stepper, a segmented choice and a checklist:

```lua
Home:CreateStepper({Name = "Number", Min = 0, Max = 10, Increment = 1, Callback = print})
Home:CreateSegment({Name = "Mode", Options = {"Soft", "Fast"}, Callback = print})
Home:CreateChecklist({Name = "Pick", Options = {"ESP", "Names"}, Callback = print})
```

A progress bar (0–100) and a live graph. The graph polls `Source` every `Interval` seconds, or you can add numbers with `graph:Push(number)`.

```lua
local bar = Home:CreateProgress({Name = "Loading", CurrentValue = 30})
bar:Set(80)
local graph = Home:CreateGraph({Name = "Coins"})
graph:Push(10)
```

A hold button, a copy box, a player card and a countdown:

```lua
Home:CreateHoldButton({Name = "Hold", HoldTime = 1, Callback = function() print("done") end})
Home:CreateCopyBox({Name = "Link", Text = "my link"})
local card = Home:CreatePlayerCard({})
card:Set(game.Players.LocalPlayer)
local timer = Home:CreateCountdown({Name = "Timer", Seconds = 60, Callback = function() print("time") end})
timer:Start()
timer:Stop()
```

## 7. Controlling an element

```lua
local toggle = Home:CreateToggle({Name = "Premium"})
toggle:Set(true)
print(toggle.Value)
toggle:Lock("Premium only")
toggle:Unlock()
toggle:SetVisible(false)
toggle:Destroy()
```

There are also `Button:Set("text")`, `Dropdown:SetOptions({...})` (or `Refresh`), `Label:Set("text")` and `Paragraph:Set("title", "text")`. Sections and dividers have no methods, and a paragraph cannot be locked.

## 8. Dialogs, notifications, bottom buttons

```lua
Window:Notify({Title = "Done", Content = "Text", Duration = 4, Image = "star"})
Window:Dialog({Title = "Sure?", Content = "Confirm the action", Confirm = "Yes", Cancel = "No",
    Callback = function() print("yes") end, OnCancel = function() print("no") end})
Window:AddAction("Hide", function() Window:Toggle() end)
Window:SetTheme("Crimson")
Window:SetVisibility(true)
print(Window:IsVisible())
```

## 9. Widgets

Floating buttons over the game that you can drag. `Type = "Toggle"` makes a switch; without it you get a plain button. `Position`, `Width` and `CurrentValue` are optional.

```lua
local widget = Window:CreateWidget({Text = "Fly", Icon = "bolt", Type = "Toggle", Callback = print})
widget:SetText("Fly 2")
widget:Set(true)
widget:SetVisible(false)
widget:Destroy()
```

## 10. Saving settings

Only elements with a `Flag` are saved. Your executor needs file functions. Load settings after the elements are created.

```lua
Home:CreateToggle({Name = "Auto", Flag = "auto"})
Window:SaveConfig()
Window:LoadConfig()
Window:SaveProfile("pvp")
Window:LoadProfile("pvp")
Window:DeleteProfile("pvp")
local text = Window:ExportConfig()
Window:ImportConfig(text)
Window:ResetDefaults()
```

## 11. Key system

Use this in place of the usual `CreateWindow` line. The key is checked inside the script, so this is weak protection.

```lua
local Window = Boll:CreateWindow({Name = "My Hub", KeySystem = true,
    KeySettings = {Title = "My Hub", Key = {"123"}, Note = "Enter the key", SaveKey = true}})
```

## 12. FPS and ping on the Home tab

They are already shown at the top. So on a Home tab ("Home", "Main", "Главная", "Дом") your own FPS and ping labels, paragraph lines, graphs and progress bars are removed automatically. Everything else stays, including buttons such as "FPS Boost". Turn this off with `KeepStats = true`.

## 13. Troubleshooting

- **Nothing opens:** check that the link points to the raw file.
- **Your images do not show:** your executor needs `getcustomasset`.
- **Settings are not saved:** `writefile`, `readfile` and `isfile` are required.

Close the menu completely:

```lua
Window:Destroy()
```
