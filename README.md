# Boll UI v7.20 — последний релиз

Пиксельная UI-библиотека для Roblox в духе Terraria. Это моя юишка.

*English: Boll UI is my pixel-style Roblox UI library with a loading screen, Boll UI Doctor, auto tab icons, notifications, configs and a hidden easter egg. Put the file into your injector's `workspace` folder and see "Быстрый старт" for the code.*

## Как я над ней работал

Мне хотелось не пустую библиотеку, а уже готовую: с главной вкладкой, спектатором игроков, авторами и поиском. Все версии я проверял у себя и не выкладывал, потому что мне казалось, что этого мало.

1. **6.5.2** — основа: вкладки, Main со спектатором, Credits, Doctor.
2. **6.6.0** — мягче цвета и текст, тема Aurora, авто-иконки, загрузка на весь экран.
3. **6.7.0** — моя картинка загрузки ожила: бегущая полоска и проценты.
4. **6.8.0** — пиксельная картошка, свои иконки, минималистичная кнопка Boll, поиск функций.
5. **6.9.0** — всё в стиле Terraria, Settings и Notifications вверху. Тут мне самому очень понравилось.
6. **7.15** — пять команд.
7. **7.16** — меню на верёвках, которые рвутся при увеличении, изменение размера, перевод.
8. **7.20** — я проверил все версии и решил добавить одну пасхалку в духе Terraria.

Моя цель — библиотека даже лучше Rayfield.

## Что внутри

- Экран загрузки: надпись Boll UI появляется, взлетает и пробивает потолок. 4 цвета по 6 оттенков.
- Тема Terra, пиксельные кнопки, тогглы и ползунки.
- Иконки вкладок подбираются по содержимому.
- Вкладки Main (спектатор игроков), Credits и Search.
- Уведомления с историей под колокольчиком.
- Settings с размером меню (70–140%).
- Кнопка Boll, которую можно двигать и закрепить в Doctor.
- Boll UI Doctor: 3 тапа по картошке за 2 секунды.
- Пасхалка. Иногда кто-то выглядывает из-за меню. Тапни по нему дважды за секунду.

## Быстрый старт

```lua
getgenv().BollUI_NoAutoStart = true
local BollUI = loadstring(readfile("Boll_UI_Gen3_v7.20.lua"))()
local Window = BollUI:CreateWindow({Title = "Boll UI"})
local Section = Window:CreateTab("Scripts"):CreateSection("Example")
Section:CreateButton({Name = "Hello", Callback = function()
    BollUI:Notify("Boll UI", "Hello!", 3)
end})
```

## Туториал

Во всех примерах `BollUI` и `Window` взяты из «Быстрого старта».

### 1. Вкладки и секции

```lua
local Tab = Window:CreateTab("Scripts")          -- иконка подберётся сама
local Shop = Window:CreateTab("Shop", "coins")   -- или задайте свою
local Section = Tab:CreateSection("Main stuff")  -- "Left", "Right" или "Full" вторым аргументом
```

Иконки: `dashboard`, `search`, `terminal`, `robot`, `eye`, `gear`, `coins`, `chevron`, `bell`.

### 2. Элементы

```lua
Section:CreateButton({Name = "Click", Callback = function() print("click") end})

local Toggle = Section:CreateToggle({Name = "Auto", Default = false,
    Callback = function(on) print(on) end})
Toggle:Set(true)      -- изменить из кода (без вызова Callback)
print(Toggle:Get())

Section:CreateSlider({Name = "Value", Min = 0, Max = 100, Default = 50,
    Callback = function(value) print(value) end})

Section:CreateDropdown({Name = "Mode", Options = {"Easy", "Hard"}, Default = "Easy",
    Callback = function(choice) print(choice) end})

Section:CreateMultiDropdown({Name = "Items", Options = {"A", "B", "C"},
    Callback = function(list) print(table.concat(list, ", ")) end})

Section:CreateTextbox({Name = "Nickname", Placeholder = "Type here",
    Callback = function(text) print(text) end})

Section:CreateKeybind({Name = "Action key", Default = Enum.KeyCode.E,
    Callback = function(key) print(key.Name) end})

Section:CreateColorPicker({Name = "Color", Default = Color3.new(1, 0, 0),
    Callback = function(color) print(color) end})

Section:CreateParagraph({Content = "Any long text."})
Section:CreateDivider()
```

### 3. Уведомления

```lua
BollUI:Notify("Title", "Message", 4)  -- 4 секунды, копия попадёт под колокольчик
```

### 4. Цвет библиотеки: 69 оттенков

Сразу при запуске:

```lua
local Window = BollUI:CreateWindow({Title = "Boll UI", Palette = "Ruby"})
```

Или на ходу:

```lua
BollUI:CreatePaletteTheme("Mint")     -- по названию
BollUI:CreatePaletteTheme("#FF8800")  -- или свой HEX
```

Несколько примеров: `Ruby`, `Coral`, `Pink`, `Orange`, `Gold`, `Lemon`, `Emerald`, `Mint`, `Teal`, `Navy`, `Sky`, `Cyan`, `Indigo`, `Violet`, `Lavender`. Весь список:

```lua
for name, hex in pairs(BollUI:GetColorPalette()) do print(name, hex) end
```

Готовые темы: `BollUI:SetTheme("Terra")`, а также `Midnight`, `Crimson`, `Aurora`. Чтобы дать выбор игроку, добавьте `Window:CreateThemeStudio(Section)`.

### 5. Своя PNG-картинка

`X` и `Y` — место на экране от 0 до 1000 (500, 500 — центр).

```lua
-- картинка из Roblox
Window:AddImages({{Id = 123456789, X = 100, Y = 100, Width = 80, Height = 80}})

-- свой PNG из папки workspace (нужен getcustomasset)
Window:AddImages({{Id = getcustomasset("my.png"), X = 900, Y = 100, Width = 80, Height = 80,
    Transparency = 0.2}})
```

Замените `123456789` на ID своей картинки. Картинка остаётся на экране, даже когда меню закрыто.

### 6. Оформление окна

```lua
local Window = BollUI:CreateWindow({
    Title = "My Hub",
    Subtitle = "by me",
    Palette = "Emerald",
    TabPosition = "Top",     -- "Left", "Top" или "Bottom"
    Transparency = 200,      -- от 0 до 1000
    Particles = true,        -- частицы
    RPG = 10,                -- радужные рамки: 5, 10, 15 или 20
    SplashColor = "green",
    SplashShade = 3,
})

BollUI:SetTitle("New name", "new subtitle")  -- сменить название на ходу
BollUI:SetMotion({Speed = 1.5})              -- скорость анимаций
```

## Команды и настройки

| Код | Что делает |
|---|---|
| `Window:SaveConfig()` / `Window:LoadConfig()` | сохраняет и загружает тогглы и ползунки |
| `Window:AllOff()` | выключает все тогглы |
| `Window:ResetPosition()` | возвращает окно и кнопку на место |
| `Window:SetHotkey(Enum.KeyCode.X)` | клавиша показа меню (по умолчанию RightControl) |
| `Window:SetScale(1.2)` | размер меню |
| `Window:SetLanguage("ru")` | русские встроенные тексты, можно передать свою таблицу |
| `SizeSetting = false` | убрать настройку размера |
| `EasterEgg = false` | отключить пасхалку |
| `SplashColor = "red"` | цвет загрузки: red, green, yellow, purple |
| `SplashShade = 1` | оттенок от 1 (светлый) до 6 (тёмный) |
| `LoadingStyle = "Picture"` | прежний экран загрузки с картинкой |

## Нужно от инжектора

`getcustomasset` и `writefile` только для загрузки с картинкой, `readfile` и `writefile` для конфигов.
 
