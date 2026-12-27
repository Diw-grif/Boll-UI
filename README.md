# Boll UI v7.21

A pixel-style Roblox UI library inspired by Terraria.

New: Terra-style sliders, premium lock, four new icons, tab groups.

[English](#english) | [Русский](#русский)

## English

### Quick start

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.21.lua"))()
BollUI:Ignite()

local Window = BollUI:CreateWindow({ Name = "My Hub" })
```

### Example

A ready template for beginners or for those who don't feel like writing it. It is optional.

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.21.lua"))()
BollUI:Ignite()

local Window = BollUI:CreateWindow({ Name = "My Hub" })
local Tab = Window:CreateTab("Main Features")
local Section = Tab:CreateSection("Section")

Section:CreateButton({ Name = "Button", Callback = function()
    BollUI:Notify("My Hub", "It works")
end })
Section:CreateToggle({ Id = "MyToggle", Name = "Toggle", Default = false,
    Callback = function(on) print(on) end })
Section:CreateSlider({ Id = "MySlider", Name = "Speed", Min = 0, Max = 100, Default = 50,
    Callback = function(value) print(value) end })
```

### Lock

The menu and the Boll button are **locked by default**. Unlock the menu to drag it by the top bar.

```lua
Window:Unlock()            -- the menu can be moved
Window:Lock()              -- fixed again
print(Window:IsLocked())   -- true / false
```

### Premium

A lock covers paid features. Tapping it copies **your** purchase link. No server and no ID lists.

Free script (for everyone):

```lua
Window:SetPremium({ Link = "https://example.com/buy" })

Section:CreateSlider({ Name = "Normal slider" })
Section:CreateSlider({ Name = "Paid slider", Premium = true })

local Vip = Window:CreateTab("VIP", nil, { Premium = true })  -- the whole tab is locked
```

Script for buyers: the same script with one line changed.

```lua
Window:SetPremium({ Unlocked = true })
```

`Premium = true` works with any element. A buyer can still share the unlocked script, and a lock can be removed by editing a script. So do not put paid code into the free script: leave the `Callback` there empty.

### Tab icons

The icon is picked from the tab name and content, or set as the second argument of `CreateTab`.

| Icon | For |
|---|---|
| `dashboard` | main |
| `search` | search |
| `terminal` | scripts, commands |
| `eye` | visuals |
| `robot` | auto, farm |
| `gear` | settings |
| `coins` | shop, credits |
| `bell` | notifications |
| `chevron` | more |
| `lock` | premium, VIP |
| `star` | bonus, extra |
| `masks` | emotes, animations, dances |
| `sword` | combat, weapons |

### Tab groups

Tabs with the same icon are merged into **one button**. Inside it there are text sub-tabs and a purple frame divider. For example, "Emotes", "Animations" and "Dances" become one button. Built-in tabs are never merged.

### Window options

| Option | What it does |
|---|---|
| `Name / Title, Subtitle` | hub name and subtitle |
| `Theme` | Terra, Midnight, Crimson, Aurora |
| `KeySystem, KeySettings` | key system |
| `Premium` | `{ Link, Unlocked }`, same as `SetPremium` |
| `Splash, SplashDuration, SplashColor, SplashShade` | loading screen |
| `LoadingStyle, SplashImage` | loading style and picture |
| `EasterEgg` | `false` turns the guest off |
| `Language` | `"ru"` for Russian |
| `SizeSetting` | `false` hides "Size %" |
| `Scale, Responsive` | size and screen fitting |
| `Transparency, Palette, Particles, Images, RPG` | personalization |

### Key system

```lua
local Window = BollUI:CreateWindow({
    Name = "My Hub",
    KeySystem = true,
    KeySettings = {
        Key = "MY-KEY",
        SaveKey = true,
        KeyLink = "https://example.com/getkey",
        MaxAttempts = 5,
    },
})
if not Window then return end
```

| KeySettings | What it does |
|---|---|
| `Title, Subtitle, Note` | key window texts |
| `Key` | one key or a list |
| `UserKeys` | `{ [userId] = "key" }` |
| `Secret` | personal keys from `MakeUserKey` |
| `Validate` | `function(key, player)` returns true/false |
| `SaveKey, FileName` | remember the key |
| `KeyLink` | "copy key link" button |
| `MaxAttempts` | tries, 5 by default |
| `Theme` | key window theme |

Checks inside a script can be bypassed by anyone who edits it.

### All commands

#### Setup and window

| Command | What it does |
|---|---|
| `BollUI:Ignite()` | turns the library on |
| `BollUI:CreateWindow(options)` | creates the menu |
| `BollUI:Initialize(options)` | opens the default window |
| `BollUI:GetVersion()` | version |
| `BollUI:Destroy()` | removes the library |
| `BollUI:Notify(title, message, seconds, options)` | notification |
| `BollUI:SetTitle(title, subtitle)` | menu title |
| `BollUI:SetBranding(name, subtitle)` | brand name |
| `BollUI:SetLogo(asset)` | image for logo objects |
| `BollUI:SetTransparency(value)` | transparency |
| `BollUI:SetCornerRadius(radius)` | corner radius |
| `Window:SetTitle(title, subtitle)` | window title |
| `Window:Center()` | centers the menu |
| `Window:ResetPosition()` | resets positions |
| `Window:SetScale(value)` | size, 1 = 100% |
| `Window:SetResponsiveEnabled(enabled)` | fit to screen |
| `Window:GetResponsiveInfo()` | screen fit info |
| `Window:SetTabPosition("Left")` | tabs: Left, Top, Bottom |
| `Window:SetHotkey(Enum.KeyCode.X)` | show/hide key |
| `Window:SetLanguage("ru")` | built-in text language |
| `Window:SetTransparency(value)` | window transparency |
| `Window:SetRPG(value)` | RPG style |
| `Window:SetParticles(config)` | particles |
| `Window:AddImages(list)` | your images |
| `Window:RemoveSizeSetting()` | hides "Size %" |
| `Window:ShowEasterEgg()` | calls the guest |
| `Window:SetPremium({Link, Unlocked})` | purchase link or unlock |
| `Window:OpenDoctor()` | Boll UI Doctor |
| `Window:Destroy()` | closes the window for good |
| `Window:ForceDestroy()` | same as Destroy |

#### Lock

| Command | What it does |
|---|---|
| `Window:Lock(reason)` | fixes the menu and the Boll button |
| `Window:Unlock()` | allows moving them |
| `Window:IsLocked()` | true or false |
| `Window:GetLockState()` | lock details |
| `Window:LockMenu(reason)` | same as Lock |
| `Window:UnlockMenu()` | same as Unlock |

#### Tabs and sections

| Command | What it does |
|---|---|
| `Window:CreateTab(name, icon, {Premium})` | new tab, icon and premium are optional |
| `Window:GetTab(name)` | finds a tab |
| `Window:SelectTab(name)` | opens a tab |
| `Window:RemoveTab(name)` | removes a tab (built-in ones stay) |
| `Tab:CreateSection(name, side)` | new section |

#### Elements

| Command | What it does |
|---|---|
| `Section:CreateButton({Name, Callback})` | button |
| `Section:CreateToggle({Id, Name, Default, Callback})` | switch |
| `Section:CreateSlider({Id, Name, Min, Max, Default, Callback})` | slider, the number can be typed |
| `Section:CreateStepper({Id, Name, Min, Max, Step, Default, Callback})` | plus and minus |
| `Section:CreateDropdown({Id, Name, Options, Default, Callback})` | list |
| `Section:CreateMultiDropdown({Id, Name, Options, Default, Callback})` | multi choice list |
| `Section:CreateTextbox({Id, Name, Placeholder, Default, Callback})` | text input |
| `Section:CreateKeybind({Name, Default, Callback})` | key binding |
| `Section:CreateColorPicker({Id, Name, Default, Callback})` | color |
| `Section:CreateColorPreset({Id, Name, Presets, Default, Callback})` | ready colors |
| `Section:CreateButtonGroup({Buttons, Callback})` | row of buttons |
| `Section:CreateRadioGroup({Id, Options, Default, Callback})` | one of several |
| `Section:CreateSegmentedControl({Id, Options, Default, Callback})` | segments |
| `Section:CreateSwitchGroup({Items})` | group of switches |
| `Section:CreateConfirmButton({Name, ConfirmText, Callback})` | button with confirmation |
| `Section:CreateNotificationButton({Name, Title, Message, Duration})` | shows a notification |
| `Section:CreateSearchBox({Placeholder, Default, Callback})` | search field |
| `Section:CreateSearchFilter({Items, Placeholder, Callback})` | filter a list |
| `Section:CreateParagraph({Content})` | long text |
| `Section:CreateLabel({Text, TextSize, Color, Bold, Alignment})` | label |
| `Section:CreateDivider()` | divider line |
| `Section:CreateProgressBar({Name, Min, Max, Default, Color})` | progress |
| `Section:CreateStatusCard({Title, Description, Color})` | status card |
| `Section:CreateInfoCard({Title, Description, Height})` | info card |
| `Section:CreateCollapsible({Name, Height})` | collapsible block |
| `Section:CreateKeybindHint({Name, Key})` | key hint |
| `Section:CreatePlayerSpectator({Title})` | player list |

#### Themes

| Command | What it does |
|---|---|
| `BollUI:SetTheme(name)` | changes the theme |
| `BollUI:GetThemes()` | theme names |
| `BollUI:GetTheme(name)` | theme colors |
| `BollUI:GetThemeSnapshot(name)` | copy of a theme |
| `BollUI:RegisterTheme(name, values, baseName)` | registers a theme |
| `BollUI:AddTheme(name, colors)` | adds it to the selector |
| `BollUI:RemoveTheme(name)` | removes from the selector |
| `BollUI:RemoveAllThemes()` | keeps only Terra |
| `BollUI:ValidateTheme(values, baseName)` | checks a theme |
| `BollUI:SetColor(key, color)` | one color |
| `BollUI:GetColorPalette()` | palette |
| `BollUI:CreatePaletteTheme(color, baseTheme)` | theme from one color |
| `BollUI:BindTheme(instance, map)` | your object follows the theme |
| `BollUI:UnbindTheme(instance)` | removes the binding |
| `BollUI:RefreshThemeBindings()` | refreshes bindings |
| `Window:CreateThemeStudio(section)` | theme picker |

#### Animations

| Command | What it does |
|---|---|
| `BollUI:SetMotion({Enabled, Reduced, Speed})` | animation settings |
| `BollUI:GetMotion()` | current settings |
| `BollUI:SetAnimation(name, config)` | one animation |
| `BollUI:SetAnimationSpeed(speed)` | speed |
| `BollUI:SetAnimationsEnabled(enabled)` | on or off |
| `BollUI:SetAnimationPreset(name)` | preset |
| `BollUI:GetAnimationPreset()` | current preset |
| `BollUI:GetAnimationConfig(category)` | animation details |
| `Window:CreateMotionStudio(section)` | animation settings panel |

#### Saving and profiles

| Command | What it does |
|---|---|
| `Window:SaveConfig()` | saves settings to a file |
| `Window:LoadConfig()` | loads them |
| `Window:AllOff()` | all toggles off |
| `Window:CreateProfileManager(section)` | profile panel |
| `BollUI:RegisterControl(id, control)` | adds your element to profiles |
| `BollUI:CaptureProfile()` | current values |
| `BollUI:ExportProfile()` | profile as JSON |
| `BollUI:ImportProfile(json)` | loads JSON |
| `BollUI:ValidateProfile(json)` | checks JSON |
| `BollUI:CreateProfile(name)` | profile in memory |
| `BollUI:LoadProfile(name)` | loads it |
| `BollUI:DeleteProfile(name)` | deletes it |
| `BollUI:GetProfiles()` | profiles list |
| `BollUI:CreateFileProfileStorage(options)` | file storage |
| `BollUI:SetProfileStorage(adapter)` | your storage |
| `BollUI:GetProfileStorageInfo()` | storage info |
| `BollUI:SavePersistentProfile(name)` | saves to storage |
| `BollUI:LoadPersistentProfile(name)` | loads from storage |
| `BollUI:DeletePersistentProfile(name)` | deletes from storage |
| `BollUI:ListPersistentProfiles()` | stored profiles |

#### Dialogs and commands

| Command | What it does |
|---|---|
| `Window:Confirm(options)` | confirmation window |
| `Window:CreateConfirmDialog(section, options)` | confirmation in a section |
| `Window:RegisterCommand(name, callback, description)` | your command |
| `Window:OpenCommandPalette()` | command list |
| `BollUI:CreateConfirmDialog(window, options)` | dialog for a window |

#### Keys

| Command | What it does |
|---|---|
| `BollUI:CreateKeySystem(settings)` | shows the key window, returns true/false |
| `BollUI:MakeUserKey(userId, secret)` | personal key |

#### Events and diagnostics

| Command | What it does |
|---|---|
| `BollUI:On(event, callback)` | subscribes, returns a handle |
| `BollUI:Off(handle)` | unsubscribes |
| `BollUI:SafeCall(source, callback, ...)` | call with error logging |
| `BollUI:LogError(source, message, metadata)` | adds an error |
| `BollUI:GetErrorLog(limit)` | error log |
| `BollUI:ClearErrorLog()` | clears it |
| `BollUI:GetDiagnostics()` | diagnostics |
| `BollUI:RunSelfTests()` | self tests |
| `BollUI:GetRuntimeInfo()` | environment |
| `BollUI:GetCompatibilityReport()` | compatibility |
| `BollUI:SetPerformanceOptions(options)` | performance settings |
| `BollUI:GetPerformanceInfo()` | performance data |
| `BollUI:Measure(label, callback, ...)` | measures time |

## Русский

Пиксельная UI-библиотека для Roblox в духе Terraria.

Новое: ползунки в стиле Terra, премиум-замок, четыре новые иконки, объединение вкладок.

### Быстрый старт

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.21.lua"))()
BollUI:Ignite()

local Window = BollUI:CreateWindow({ Name = "Мой хаб" })
```

### Пример

Готовый шаблон для тех, кто не разбирается или кому лень писать самому. Он не обязателен.

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.21.lua"))()
BollUI:Ignite()

local Window = BollUI:CreateWindow({ Name = "Мой хаб" })
local Tab = Window:CreateTab("Главная")
local Section = Tab:CreateSection("Раздел")

Section:CreateButton({ Name = "Кнопка", Callback = function()
    BollUI:Notify("Мой хаб", "Работает")
end })
Section:CreateToggle({ Id = "MyToggle", Name = "Toggle", Default = false,
    Callback = function(on) print(on) end })
Section:CreateSlider({ Id = "MySlider", Name = "Значение", Min = 0, Max = 100, Default = 50,
    Callback = function(value) print(value) end })
```

### Блокировка (Lock)

Меню и кнопка Boll **по умолчанию закреплены**. Чтобы двигать меню за верхнюю панель, разблокируйте его.

```lua
Window:Unlock()            -- можно двигать
Window:Lock()              -- снова закрепить
print(Window:IsLocked())   -- true / false
```

### Премиум

Замок закрывает платные функции. Нажатие на него копирует **твою** ссылку на покупку. Без сервера и списков ID.

Бесплатный скрипт (для всех):

```lua
Window:SetPremium({ Link = "https://example.com/buy" })

Section:CreateSlider({ Name = "Обычный ползунок" })
Section:CreateSlider({ Name = "Платный ползунок", Premium = true })

local Vip = Window:CreateTab("VIP", nil, { Premium = true })  -- закрыта вся вкладка
```

Скрипт для купивших: тот же скрипт с одной изменённой строкой.

```lua
Window:SetPremium({ Unlocked = true })
```

`Premium = true` работает с любым элементом. Открытый скрипт покупатель может переслать другим, а замок можно убрать, отредактировав скрипт. Поэтому не клади платный код в бесплатный скрипт: оставь там `Callback` пустым.

### Иконки вкладок

Иконка подбирается по названию и содержимому вкладки или задаётся вторым аргументом `CreateTab`.

| Иконка | Для чего |
|---|---|
| `dashboard` | главная |
| `search` | поиск |
| `terminal` | скрипты, команды |
| `eye` | визуал |
| `robot` | авто, фарм |
| `gear` | настройки |
| `coins` | магазин, авторы |
| `bell` | уведомления |
| `chevron` | ещё |
| `lock` | премиум, VIP |
| `star` | бонусы, дополнительно |
| `masks` | эмоции, анимации, танцы |
| `sword` | бой, оружие |

### Объединение вкладок

Вкладки с одинаковой иконкой собираются в **одну кнопку**. Внутри есть текстовые подвкладки и фиолетовая полоса-рамка. Например, «Эмоции», «Анимации» и «Танцы» станут одной кнопкой. Встроенные вкладки не объединяются.

### Настройки окна

| Параметр | Что делает |
|---|---|
| `Name / Title, Subtitle` | название и подзаголовок хаба |
| `Theme` | Terra, Midnight, Crimson, Aurora |
| `KeySystem, KeySettings` | кей-система |
| `Premium` | `{ Link, Unlocked }`, то же, что `SetPremium` |
| `Splash, SplashDuration, SplashColor, SplashShade` | экран загрузки |
| `LoadingStyle, SplashImage` | стиль и картинка загрузки |
| `EasterEgg` | `false` выключает гостя |
| `Language` | `"ru"` для русского |
| `SizeSetting` | `false` убирает «Size %» |
| `Scale, Responsive` | размер и подгонка под экран |
| `Transparency, Palette, Particles, Images, RPG` | персонализация |

### Кей-система

```lua
local Window = BollUI:CreateWindow({
    Name = "My Hub",
    KeySystem = true,
    KeySettings = {
        Key = "MY-KEY",
        SaveKey = true,
        KeyLink = "https://example.com/getkey",
        MaxAttempts = 5,
    },
})
if not Window then return end
```

| KeySettings | Что делает |
|---|---|
| `Title, Subtitle, Note` | тексты окна ключа |
| `Key` | один ключ или список |
| `UserKeys` | `{ [userId] = "ключ" }` |
| `Secret` | личные ключи из `MakeUserKey` |
| `Validate` | `function(key, player)` возвращает true/false |
| `SaveKey, FileName` | запомнить ключ |
| `KeyLink` | кнопка копирования ссылки |
| `MaxAttempts` | число попыток, по умолчанию 5 |
| `Theme` | тема окна ключа |

Проверку внутри скрипта может обойти тот, кто умеет его менять.

### Все команды

#### Запуск и окно

| Команда | Что делает |
|---|---|
| `BollUI:Ignite()` | включает библиотеку |
| `BollUI:CreateWindow(options)` | создаёт меню |
| `BollUI:Initialize(options)` | открывает стандартное окно |
| `BollUI:GetVersion()` | версия |
| `BollUI:Destroy()` | удаляет библиотеку |
| `BollUI:Notify(title, message, seconds, options)` | уведомление |
| `BollUI:SetTitle(title, subtitle)` | заголовок меню |
| `BollUI:SetBranding(name, subtitle)` | название бренда |
| `BollUI:SetLogo(asset)` | картинка для логотипа |
| `BollUI:SetTransparency(value)` | прозрачность |
| `BollUI:SetCornerRadius(radius)` | скругление углов |
| `Window:SetTitle(title, subtitle)` | заголовок окна |
| `Window:Center()` | ставит меню по центру |
| `Window:ResetPosition()` | сбрасывает позицию |
| `Window:SetScale(value)` | размер, 1 = 100% |
| `Window:SetResponsiveEnabled(enabled)` | подгонка под экран |
| `Window:GetResponsiveInfo()` | сведения о подгонке |
| `Window:SetTabPosition("Left")` | вкладки: Left, Top, Bottom |
| `Window:SetHotkey(Enum.KeyCode.X)` | клавиша показа меню |
| `Window:SetLanguage("ru")` | язык встроенных текстов |
| `Window:SetTransparency(value)` | прозрачность окна |
| `Window:SetRPG(value)` | RPG-оформление |
| `Window:SetParticles(config)` | частицы |
| `Window:AddImages(list)` | свои картинки |
| `Window:RemoveSizeSetting()` | убирает «Size %» |
| `Window:ShowEasterEgg()` | вызывает гостя |
| `Window:SetPremium({Link, Unlocked})` | ссылка на покупку или открытие |
| `Window:OpenDoctor()` | Boll UI Doctor |
| `Window:Destroy()` | полностью закрывает окно |
| `Window:ForceDestroy()` | то же, что Destroy |

#### Блокировка

| Команда | Что делает |
|---|---|
| `Window:Lock(reason)` | закрепляет меню и кнопку Boll |
| `Window:Unlock()` | разрешает их двигать |
| `Window:IsLocked()` | true или false |
| `Window:GetLockState()` | подробности блокировки |
| `Window:LockMenu(reason)` | то же, что Lock |
| `Window:UnlockMenu()` | то же, что Unlock |

#### Вкладки и секции

| Команда | Что делает |
|---|---|
| `Window:CreateTab(name, icon, {Premium})` | новая вкладка, значок и премиум по желанию |
| `Window:GetTab(name)` | находит вкладку |
| `Window:SelectTab(name)` | открывает вкладку |
| `Window:RemoveTab(name)` | удаляет вкладку (встроенные остаются) |
| `Tab:CreateSection(name, side)` | новая секция |

#### Элементы

| Команда | Что делает |
|---|---|
| `Section:CreateButton({Name, Callback})` | кнопка |
| `Section:CreateToggle({Id, Name, Default, Callback})` | переключатель |
| `Section:CreateSlider({Id, Name, Min, Max, Default, Callback})` | ползунок, число можно вписать |
| `Section:CreateStepper({Id, Name, Min, Max, Step, Default, Callback})` | плюс и минус |
| `Section:CreateDropdown({Id, Name, Options, Default, Callback})` | список |
| `Section:CreateMultiDropdown({Id, Name, Options, Default, Callback})` | список с несколькими выборами |
| `Section:CreateTextbox({Id, Name, Placeholder, Default, Callback})` | ввод текста |
| `Section:CreateKeybind({Name, Default, Callback})` | назначение клавиши |
| `Section:CreateColorPicker({Id, Name, Default, Callback})` | выбор цвета |
| `Section:CreateColorPreset({Id, Name, Presets, Default, Callback})` | готовые цвета |
| `Section:CreateButtonGroup({Buttons, Callback})` | группа кнопок |
| `Section:CreateRadioGroup({Id, Options, Default, Callback})` | один из нескольких |
| `Section:CreateSegmentedControl({Id, Options, Default, Callback})` | сегменты |
| `Section:CreateSwitchGroup({Items})` | группа переключателей |
| `Section:CreateConfirmButton({Name, ConfirmText, Callback})` | кнопка с подтверждением |
| `Section:CreateNotificationButton({Name, Title, Message, Duration})` | показывает уведомление |
| `Section:CreateSearchBox({Placeholder, Default, Callback})` | поле поиска |
| `Section:CreateSearchFilter({Items, Placeholder, Callback})` | фильтр списка |
| `Section:CreateParagraph({Content})` | абзац |
| `Section:CreateLabel({Text, TextSize, Color, Bold, Alignment})` | надпись |
| `Section:CreateDivider()` | разделитель |
| `Section:CreateProgressBar({Name, Min, Max, Default, Color})` | полоса прогресса |
| `Section:CreateStatusCard({Title, Description, Color})` | карточка статуса |
| `Section:CreateInfoCard({Title, Description, Height})` | информационная карточка |
| `Section:CreateCollapsible({Name, Height})` | сворачиваемый блок |
| `Section:CreateKeybindHint({Name, Key})` | подсказка клавиши |
| `Section:CreatePlayerSpectator({Title})` | список игроков |

#### Темы

| Команда | Что делает |
|---|---|
| `BollUI:SetTheme(name)` | меняет тему |
| `BollUI:GetThemes()` | список тем |
| `BollUI:GetTheme(name)` | цвета темы |
| `BollUI:GetThemeSnapshot(name)` | копия темы |
| `BollUI:RegisterTheme(name, values, baseName)` | регистрирует тему |
| `BollUI:AddTheme(name, colors)` | добавляет в переключатель |
| `BollUI:RemoveTheme(name)` | убирает из переключателя |
| `BollUI:RemoveAllThemes()` | оставляет только Terra |
| `BollUI:ValidateTheme(values, baseName)` | проверяет тему |
| `BollUI:SetColor(key, color)` | один цвет |
| `BollUI:GetColorPalette()` | палитра |
| `BollUI:CreatePaletteTheme(color, baseTheme)` | тема из одного цвета |
| `BollUI:BindTheme(instance, map)` | свой объект следует теме |
| `BollUI:UnbindTheme(instance)` | убирает привязку |
| `BollUI:RefreshThemeBindings()` | обновляет привязки |
| `Window:CreateThemeStudio(section)` | выбор темы |

#### Анимации

| Команда | Что делает |
|---|---|
| `BollUI:SetMotion({Enabled, Reduced, Speed})` | настройки анимаций |
| `BollUI:GetMotion()` | текущие настройки |
| `BollUI:SetAnimation(name, config)` | одна анимация |
| `BollUI:SetAnimationSpeed(speed)` | скорость |
| `BollUI:SetAnimationsEnabled(enabled)` | включить или выключить |
| `BollUI:SetAnimationPreset(name)` | набор настроек |
| `BollUI:GetAnimationPreset()` | текущий набор |
| `BollUI:GetAnimationConfig(category)` | параметры анимации |
| `Window:CreateMotionStudio(section)` | панель настроек анимаций |

#### Сохранение и профили

| Команда | Что делает |
|---|---|
| `Window:SaveConfig()` | сохраняет настройки в файл |
| `Window:LoadConfig()` | загружает их |
| `Window:AllOff()` | выключает все тогглы |
| `Window:CreateProfileManager(section)` | панель профилей |
| `BollUI:RegisterControl(id, control)` | добавляет свой элемент в профили |
| `BollUI:CaptureProfile()` | текущие значения |
| `BollUI:ExportProfile()` | профиль в JSON |
| `BollUI:ImportProfile(json)` | загружает JSON |
| `BollUI:ValidateProfile(json)` | проверяет JSON |
| `BollUI:CreateProfile(name)` | профиль в памяти |
| `BollUI:LoadProfile(name)` | загружает его |
| `BollUI:DeleteProfile(name)` | удаляет его |
| `BollUI:GetProfiles()` | список профилей |
| `BollUI:CreateFileProfileStorage(options)` | файловое хранилище |
| `BollUI:SetProfileStorage(adapter)` | своё хранилище |
| `BollUI:GetProfileStorageInfo()` | сведения о хранилище |
| `BollUI:SavePersistentProfile(name)` | сохраняет в хранилище |
| `BollUI:LoadPersistentProfile(name)` | загружает из хранилища |
| `BollUI:DeletePersistentProfile(name)` | удаляет из хранилища |
| `BollUI:ListPersistentProfiles()` | сохранённые профили |

#### Диалоги и команды

| Команда | Что делает |
|---|---|
| `Window:Confirm(options)` | окно подтверждения |
| `Window:CreateConfirmDialog(section, options)` | подтверждение в секции |
| `Window:RegisterCommand(name, callback, description)` | своя команда |
| `Window:OpenCommandPalette()` | список команд |
| `BollUI:CreateConfirmDialog(window, options)` | диалог для окна |

#### Ключи

| Команда | Что делает |
|---|---|
| `BollUI:CreateKeySystem(settings)` | показывает окно ключа, возвращает true/false |
| `BollUI:MakeUserKey(userId, secret)` | личный ключ |

#### События и диагностика

| Команда | Что делает |
|---|---|
| `BollUI:On(event, callback)` | подписка, возвращает handle |
| `BollUI:Off(handle)` | отписка |
| `BollUI:SafeCall(source, callback, ...)` | вызов с записью ошибок |
| `BollUI:LogError(source, message, metadata)` | записывает ошибку |
| `BollUI:GetErrorLog(limit)` | журнал ошибок |
| `BollUI:ClearErrorLog()` | очищает его |
| `BollUI:GetDiagnostics()` | диагностика |
| `BollUI:RunSelfTests()` | самопроверка |
| `BollUI:GetRuntimeInfo()` | окружение |
| `BollUI:GetCompatibilityReport()` | совместимость |
| `BollUI:SetPerformanceOptions(options)` | настройки производительности |
| `BollUI:GetPerformanceInfo()` | данные производительности |
| `BollUI:Measure(label, callback, ...)` | замеряет время |
---

## 🖼️ Аватарки в выборе игрока — `AllowAvatars`

Команда разрешает выпадающему списку (`CreateDropdown`) показывать аватарку рядом с каждым ником. Пока команда не вызвана, список выглядит и работает как обычно.

> Нужен файл `Boll_UI_Gen3_v7.21_avatars.lua` (сборка `7.21-r12`).

### Включить и выключить

```lua
dropdown:AllowAvatars()       -- включить
dropdown:AllowAvatars(false)  -- выключить
```

Можно включить сразу при создании:

```lua
local dropdown = section:CreateDropdown({
    Name = "Игрок",
    Options = {"ник1", "ник2"},
    Avatars = true,
})
```

### Полный пример: список игроков сервера

`section` — это твоя секция, созданная через `tab:CreateSection(...)`.

```lua
local Players = game:GetService("Players")

local function getNicks(leaving)
    local nicks = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= Players.LocalPlayer and player ~= leaving then
            table.insert(nicks, player.Name)
        end
    end
    table.sort(nicks)
    return nicks
end

local selectedNick = nil

local picker = section:CreateDropdown({
    Name = "Игрок",
    Options = getNicks(),
    Default = "не выбран",
    Callback = function(nick)
        selectedNick = nick
        print("Выбран игрок:", nick)
    end,
})

picker:AllowAvatars()

-- обновляем список, когда кто-то заходит или выходит
Players.PlayerAdded:Connect(function()
    picker:Refresh(getNicks())
end)

Players.PlayerRemoving:Connect(function(player)
    if selectedNick == player.Name then
        selectedNick = nil
        picker:Set("не выбран")
    end
    picker:Refresh(getNicks(player))
end)
```

### Как определяется аватарка

| Что лежит в `Options` | Результат |
|---|---|
| Ник (`player.Name`) | Аватарка игрока |
| Отображаемое имя (`DisplayName`) | Аватарка, если такое имя на сервере только у одного |
| Строка вида `Имя (@ник)` | Аватарка по нику |
| Обычный текст (например, `Все`) | Кружок с первой буквой |

Надёжнее всего класть в список ники: они не повторяются.

### Своя логика поиска

Если в списке свои подписи, подскажи библиотеке `UserId`:

```lua
dropdown:AllowAvatars(true, {
    GetUserId = function(item)
        local ids = { ["Мой друг"] = 1 } -- подпись = UserId
        return ids[item]
    end,
})
```

Если функция вернула `nil`, сработает обычный поиск по нику.

### Важно

- `AllowAvatars` есть только у `CreateDropdown` (у `CreateMultiDropdown` её нет).
- Новый состав списка передавай через `dropdown:Refresh(список)`.
- Выбранный игрок показывается аватаркой слева от кнопки списка.
# Boll UI Gen 2 — v0.90

Минималистичное меню для Roblox: одна тема (Terra), вкладки, настройки и кей-система.

## 1. Запуск

```lua
local BollUI = loadstring(game:HttpGet("ТВОЯ_ССЫЛКА/BollUI_Gen2_v0.90.lua"))()
BollUI:Ignite()

local window = BollUI:CreateWindow({ Name = "Мой хаб" })
local tab = window:CreateTab("Бой", "terminal")
local section = tab:CreateSection("Основное")

section:CreateButton({ Name = "Привет", Callback = function()
    BollUI:Notify("Мой хаб", "Работает!")
end })
```

Замени `ТВОЯ_ССЫЛКА` на адрес, где лежит файл.

## 2. Вкладки и секции

- Вкладка `Main` создаётся сама: `window:GetTab("Main")`.
- Настройки открываются шестерёнкой в шапке. Добавить туда своё: `window:GetTab("Settings"):CreateSection("Имя", "Full")`.
- Секции встают в две колонки. Сторону можно задать: `"Left"`, `"Right"` или `"Full"`.
- Значки: `dashboard`, `terminal`, `eye`, `robot`, `coins`, `gear`, `search`, `chevron` или ID картинки строкой.

## 3. Элементы

```lua
section:CreateToggle({ Name = "Вкл", Default = false, Callback = function(on) end })
section:CreateSlider({ Name = "Скорость", Min = 16, Max = 100, Default = 16, Callback = function(v) end })
section:CreateStepper({ Name = "Шаг", Min = 0, Max = 10, Step = 1, Callback = function(v) end })
section:CreateDropdown({ Name = "Режим", Options = {"А", "Б"}, Callback = function(v) end })
section:CreateMultiDropdown({ Name = "Список", Options = {"А", "Б"}, Callback = function(list) end })
section:CreateTextbox({ Name = "Текст", Placeholder = "...", Callback = function(text) end })
section:CreateKeybind({ Name = "Клавиша", Default = Enum.KeyCode.F, Callback = function(key) end })
section:CreateLabel({ Text = "Надпись" })
section:CreateParagraph({ Content = "Длинный текст" })
section:CreateDivider()
```

### Выбор игрока с аватарками

```lua
local nicks = {}
for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
    table.insert(nicks, player.Name)
end

local picker = section:CreateDropdown({ Name = "Игрок", Options = nicks, Callback = print })
picker:AllowAvatars()       -- включить
-- picker:AllowAvatars(false) -- выключить
```

Обновить список: `picker:Refresh(новыйСписок)`.

## 4. Кей-система

```lua
local window = BollUI:CreateWindow({
    Name = "Мой хаб",
    KeySystem = true,
    KeySettings = {
        Key = {"мой-ключ"},
        KeyLink = "https://example.com/key", -- где взять ключ
        SaveKey = true,
        MaxAttempts = 5,
    },
})
if not window then return end -- ключ не принят
```

Личные ключи по игроку: вместо `Key` укажи `Secret = "секрет"`, а ключ выдавай через `BollUI:MakeUserKey(userId, "секрет")`. Ещё есть `UserKeys = { [userId] = "ключ" }` и своя проверка `Validate = function(key, player) return true end`.

Проверка ключа идёт на стороне игрока, поэтому опытный человек может её обойти.

## 5. Окно

| Команда | Что делает |
|---|---|
| `window:Unlock()` / `window:Lock()` | разрешить или запретить перетаскивание |
| `window:SetScale(1.2)` | размер меню (0.7–1.4) |
| `window:Center()` | вернуть в центр |
| `window:SetHotkey(Enum.KeyCode.RightShift)` | клавиша показа (сначала `RightControl`) |
| `window:SelectTab("Бой")` | открыть вкладку |
| `window:RemoveTab("Бой")` | удалить вкладку |
| `window:Destroy()` | закрыть меню совсем |

Крестик только прячет меню. Вернуть его можно кнопкой `Boll`.

## Чего нет по сравнению с Boll UI

Других тем, заставки, вкладок Credits, Search и уведомлений, профилей и конфигов, премиум-замков, частиц, радуги, пасхалки, выбора цвета и списка наблюдения за игроками. Скрипт, который вызывает такие функции, нужно поправить.
