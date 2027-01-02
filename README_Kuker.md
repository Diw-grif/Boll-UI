# Boll UI Gen 4 v0.1R

## Запуск

Проверить меню (откроется пробное окно с загрузкой):

```lua
loadstring(game:HttpGet("ССЫЛКА"))()
```

Вместо `ССЫЛКА` вставь raw-ссылку на `Boll_UI_Gen4_v0.1R.lua`.

## Свои функции

Сразу после загрузки вызови `Boll:Ignite()`, тогда пробное меню не откроется.

```lua
local Boll = loadstring(game:HttpGet("ССЫЛКА"))()
Boll:Ignite()

local Window = Boll:CreateWindow({Name = "Мой хаб", Theme = "Midnight"})
local Home = Window:CreateTab("Главная", "home")

Home:CreateButton({Name = "Привет", Callback = function()
    Window:Notify({Title = "Boll UI", Content = "Привет!", Duration = 4})
end})
```

Все примеры ниже пиши после этого кода.

## Окно

| Настройка | Что делает |
|---|---|
| `Name` | название хаба |
| `Theme` | `"Midnight"`, `"Crimson"` или `"Terra"` |
| `Logo` | свой большой логотип |
| `Icon` | значок рядом с названием |
| `Splash = false` | без экрана загрузки |
| `ToggleKey` | клавиша скрытия (обычно `RightShift`) |
| `ConfigName` | имя файла настроек |

## Элементы

```lua
Home:CreateSection("ОСНОВНОЕ")
Home:CreateDivider()
Home:CreateLabel("Просто надпись")
Home:CreateParagraph({Title = "Заголовок", Content = "Длинный текст"})

Home:CreateToggle({Name = "Переключатель", CurrentValue = false,
    Callback = function(on) print(on) end})
Home:CreateSlider({Name = "Скорость", Range = {16, 100}, Increment = 1, CurrentValue = 16,
    Callback = function(value) print(value) end})
Home:CreateDropdown({Name = "Список", Options = {"A", "B"}, CurrentOption = "A",
    Callback = function(choice) print(choice) end})
Home:CreateDropdown({Name = "Несколько", Options = {"A", "B"}, MultipleOptions = true,
    Callback = function(list) print(#list) end})
Home:CreateInput({Name = "Текст", Placeholder = "напиши...",
    Callback = function(text) print(text) end})
Home:CreateKeybind({Name = "Клавиша", CurrentKeybind = Enum.KeyCode.F,
    Callback = function(key) print(key) end})
Home:CreateColorPicker({Name = "Цвет", Color = Color3.fromRGB(140, 72, 226), Alpha = 1,
    Callback = function(color, alpha) print(color, alpha) end})
Home:CreateImage({Image = "trophy", Height = 72})
```

## Ещё элементы

```lua
Home:CreateStepper({Name = "Число", Min = 0, Max = 10, Increment = 1, Callback = print})
Home:CreateSegment({Name = "Режим", Options = {"Мягко", "Быстро"}, Callback = print})
Home:CreateChecklist({Name = "Выбор", Options = {"ESP", "Имена"}, Callback = print})
local bar = Home:CreateProgress({Name = "Прогресс", CurrentValue = 30})
bar:Set(80)
Home:CreateGraph({Name = "График", Interval = 1, Source = function() return math.random(1, 100) end})
Home:CreateHoldButton({Name = "Держи", HoldTime = 1, Callback = function() print("готово") end})
Home:CreateCopyBox({Name = "Ссылка", Text = "моя ссылка"})
Home:CreatePlayerCard({})
Home:CreateCountdown({Name = "Таймер", Seconds = 60, Callback = function() print("время") end})
```

## Управление элементом

```lua
local toggle = Home:CreateToggle({Name = "Премиум"})
toggle:Set(true)
print(toggle.Value)
toggle:Lock("Только premium")
toggle:Unlock()
toggle:SetVisible(false)
toggle:Destroy()
```

Дополнительно: `Button:Set("текст")`, `Dropdown:SetOptions({...})`, `Label:Set("текст")`, `Paragraph:Set("заголовок", "текст")`. У секции и разделителя методов нет, абзац нельзя заблокировать.

## Картинки

Подходят имя встроенной иконки, номер ассета, ссылка `https://...png` или файл инжектора. Ссылки и файлы работают только с `getcustomasset`.

```lua
Window:SetLogo("star")
Window:SetIcon("bolt")
Window:SetName("Новое имя")
Home:SetIcon("heart")
```

Встроенные иконки: `filter shield home player teleport world heart bolt fire car key folder flag gift music info trophy lock star masks sword bell search dashboard terminal robot eye gear coins chevron`.

## Окна, кнопки и виджеты

```lua
Window:Dialog({Title = "Точно?", Content = "Подтверди действие",
    Confirm = "Да", Cancel = "Нет", Callback = function() print("да") end})
Window:AddAction("Свернуть", function() Window:Toggle() end)
local widget = Window:CreateWidget({Text = "Полёт", Icon = "bolt", Type = "Toggle", Callback = print})
widget:SetText("Полёт 2")
Window:SetTheme("Crimson")
Window:SetVisibility(true)
```

Без `Type = "Toggle"` виджет работает как обычная кнопка. Окно перетаскивается за логотип.

## Сохранение настроек

Сохраняются только элементы с `Flag`. Нужны файловые функции инжектора.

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

## Ключ-система

```lua
local Window = Boll:CreateWindow({Name = "Мой хаб", KeySystem = true,
    KeySettings = {Title = "Мой хаб", Key = {"123"}, Note = "Введи ключ", SaveKey = true}})
```

Ключ проверяется прямо в скрипте, поэтому это слабая защита.

## Закрыть меню

```lua
Window:Destroy()
```
