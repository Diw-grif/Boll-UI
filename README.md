# BOLL UI v7.20 — Latest Release

A Terraria-inspired pixel-style UI library for Roblox. Built with creativity, dedication, and countless hours of development.

---

🇬🇧 BOLL UI — ENGLISH VERSION

About Boll UI

Boll UI is my own pixel-style Roblox UI library inspired by Terraria. It features a custom loading screen, Boll UI Doctor, automatic tab icons, notifications, configuration support, and a hidden easter egg.

I wanted to create more than just another UI library. I wanted something with its own personality, visual identity, and atmosphere.

Development Journey

I didn't want to release an empty library. I wanted it to feel complete from the beginning, with a main tab, player spectator, credits, and search functionality. I tested different versions privately because I always felt there was something more I could improve.

1. 6.5.2 — The foundation: tabs, Main with player spectator, Credits, and Doctor.
2. 6.6.0 — Softer colors and typography, Aurora theme, automatic icons, and fullscreen loading.
3. 6.7.0 — Animated loading screen with a progress bar and percentages.
4. 6.8.0 — Pixel potato, custom icons, minimalist Boll button, and function search.
5. 6.9.0 — Full Terraria-inspired design, with Settings and Notifications at the top.
6. 7.15 — Five built-in commands.
7. 7.16 — Rope-based menu design, resizing, and language support.
8. 7.20 — A complete review of previous versions and a new Terraria-inspired easter egg.

My goal is to create a library that can compete with — and hopefully surpass — Rayfield.

What's Inside

- Animated Loading Screen: The Boll UI logo appears, launches upward, and breaks through the ceiling. Four color families with six shades each.
- Terra Theme: Pixel-style buttons, toggles, and sliders.
- Automatic Tab Icons: Icons are selected based on tab content.
- Built-in Tabs: Main (player spectator), Credits, and Search.
- Notifications: Notification history accessible through the bell icon.
- Settings: Menu scaling from 70% to 140%.
- Floating Boll Button: Movable and pinnable through Doctor.
- Boll UI Doctor: Opened by tapping the potato logo three times within two seconds.
- Hidden Easter Egg: Something occasionally peeks out from behind the menu. Tap it twice quickly to interact!

What's Coming Next

The Case System is not included in v7.20 yet.

I've spent a very long time developing this library, carefully working on its features, appearance, and details. A lot of time and effort went into making this release what it is today.

After such a long development process, I need a little time to rest.

But the next update is already planned!

I'm preparing a dedicated Case System, and I plan to release the update within the next few hours.

Thank you for your patience and for supporting Boll UI. More improvements are coming soon!

Quick Start

getgenv().BollUI_NoAutoStart = true
local BollUI = loadstring(readfile("Boll_UI_Gen3_v7.20.lua"))()
local Window = BollUI:CreateWindow({Title = "Boll UI"})
local Section = Window:CreateTab("Scripts"):CreateSection("Example")

Section:CreateButton({
    Name = "Hello",
    Callback = function()
        BollUI:Notify("Boll UI", "Hello!", 3)
    end
})

Tutorial

In all examples, "BollUI" and "Window" refer to the library and window objects created during initialization.

1. Tabs and Sections

local Tab = Window:CreateTab("Scripts")
local Shop = Window:CreateTab("Shop", "coins")
local Section = Tab:CreateSection("Main stuff")

Icons: "dashboard", "search", "terminal", "robot", "eye", "gear", "coins", "chevron", "bell".

Section positions can be ""Left"", ""Right"", or ""Full"".

2. Elements

Section:CreateButton({Name = "Click", Callback = function() print("click") end})

local Toggle = Section:CreateToggle({
    Name = "Auto",
    Default = false,
    Callback = function(on) print(on) end
})

Toggle:Set(true)
print(Toggle:Get())

Section:CreateSlider({
    Name = "Value",
    Min = 0,
    Max = 100,
    Default = 50,
    Callback = function(value) print(value) end
})

Section:CreateDropdown({
    Name = "Mode",
    Options = {"Easy", "Hard"},
    Default = "Easy",
    Callback = function(choice) print(choice) end
})

Section:CreateMultiDropdown({
    Name = "Items",
    Options = {"A", "B", "C"},
    Callback = function(list) print(table.concat(list, ", ")) end
})

Section:CreateTextbox({
    Name = "Nickname",
    Placeholder = "Type here",
    Callback = function(text) print(text) end
})

Section:CreateKeybind({
    Name = "Action key",
    Default = Enum.KeyCode.E,
    Callback = function(key) print(key.Name) end
})

Section:CreateColorPicker({
    Name = "Color",
    Default = Color3.new(1, 0, 0),
    Callback = function(color) print(color) end
})

Section:CreateParagraph({Content = "Any long text."})
Section:CreateDivider()

3. Notifications

BollUI:Notify("Title", "Message", 4)

The notification lasts four seconds and is also stored in the notification history.

4. Library Colors — 69 Shades

Set a palette when creating the window:

local Window = BollUI:CreateWindow({
    Title = "Boll UI",
    Palette = "Ruby"
})

Or change it while running:

BollUI:CreatePaletteTheme("Mint")
BollUI:CreatePaletteTheme("#FF8800")

Examples: "Ruby", "Coral", "Pink", "Orange", "Gold", "Lemon", "Emerald", "Mint", "Teal", "Navy", "Sky", "Cyan", "Indigo", "Violet", "Lavender".

Print the complete palette:

for name, hex in pairs(BollUI:GetColorPalette()) do
    print(name, hex)
end

Available themes:

BollUI:SetTheme("Terra")
BollUI:SetTheme("Midnight")
BollUI:SetTheme("Crimson")
BollUI:SetTheme("Aurora")

To let users customize their theme, add Theme Studio:

Window:CreateThemeStudio(Section)

5. Custom PNG Images

"X" and "Y" represent screen positions from 0 to 1000. The position "(500, 500)" is the center.

Window:AddImages({
    {
        Id = 123456789,
        X = 100,
        Y = 100,
        Width = 80,
        Height = 80
    }
})

For custom PNG assets:

Window:AddImages({
    {
        Id = getcustomasset("my.png"),
        X = 900,
        Y = 100,
        Width = 80,
        Height = 80,
        Transparency = 0.2
    }
})

Replace "123456789" with your image ID. Images remain visible even when the menu is closed.

6. Window Appearance

local Window = BollUI:CreateWindow({
    Title = "My Hub",
    Subtitle = "by me",
    Palette = "Emerald",
    TabPosition = "Top",
    Transparency = 200,
    Particles = true,
    RPG = 10,
    SplashColor = "green",
    SplashShade = 3,
})

BollUI:SetTitle("New name", "new subtitle")
BollUI:SetMotion({Speed = 1.5})

Commands and Settings

Code| Description
"Window:SaveConfig()" / "Window:LoadConfig()"| Save and load toggles and sliders
"Window:AllOff()"| Turn off all toggles
"Window:ResetPosition()"| Reset the window and floating button
"Window:SetHotkey(Enum.KeyCode.X)"| Set the menu hotkey
"Window:SetScale(1.2)"| Change menu scale
"Window:SetLanguage("ru")"| Set Russian interface texts
"SizeSetting = false"| Disable the size setting
"EasterEgg = false"| Disable the easter egg
"SplashColor = "red""| Loading screen color
"SplashShade = 1"| Shade from 1 (light) to 6 (dark)
"LoadingStyle = "Picture""| Use the previous picture loading style

Executor Requirements

"getcustomasset" and "writefile" are used for custom image loading. "readfile" and "writefile" are used for configurations.

---

🇷🇺 BOLL UI — РУССКАЯ ВЕРСИЯ

О библиотеке

Boll UI — моя собственная пиксельная UI-библиотека для Roblox в тематике Terraria. В ней есть авторский экран загрузки, Boll UI Doctor, автоматические иконки вкладок, уведомления, конфигурации и скрытая пасхалка.

Мне хотелось создать не очередную обычную библиотеку, а интерфейс со своим характером, стилем и атмосферой.

История разработки

Мне не хотелось выпускать пустую библиотеку. Я хотел, чтобы она уже с самого начала ощущалась полноценной: с главной вкладкой, спектатором игроков, информацией об авторах и поиском.

Я долго проверял разные версии и не публиковал их, потому что постоянно находил, что ещё можно улучшить.

1. 6.5.2 — Основа: вкладки, Main со спектатором игроков, Credits и Doctor.
2. 6.6.0 — Более мягкие цвета и текст, тема Aurora, автоматические иконки и полноэкранная загрузка.
3. 6.7.0 — Анимированный экран загрузки с полоской прогресса и процентами.
4. 6.8.0 — Пиксельная картошка, собственные иконки, минималистичная кнопка Boll и поиск функций.
5. 6.9.0 — Полностью Terraria-стиль, Settings и Notifications сверху. Одна из моих любимых версий.
6. 7.15 — Пять встроенных команд.
7. 7.16 — Меню на верёвках, которые рвутся при увеличении, изменение размера и поддержка перевода.
8. 7.20 — Проверка предыдущих версий и новая пасхалка в духе Terraria.

Моя цель — создать библиотеку, которая сможет конкурировать с Rayfield и, возможно, даже превзойти её.

Что внутри

- Экран загрузки: надпись Boll UI появляется, взлетает и пробивает потолок. Четыре цветовые гаммы по шесть оттенков.
- Тема Terra: пиксельные кнопки, тогглы и ползунки.
- Автоматические иконки: библиотека самостоятельно подбирает иконки для вкладок.
- Встроенные вкладки: Main (спектатор игроков), Credits и Search.
- Уведомления: история уведомлений под иконкой колокольчика.
- Settings: изменение размера меню от 70% до 140%.
- Плавающая кнопка Boll: её можно перемещать и закреплять через Doctor.
- Boll UI Doctor: открывается тремя нажатиями на картошку за две секунды.
- Скрытая пасхалка: иногда кто-то выглядывает из-за меню. Быстро нажми на него дважды, чтобы взаимодействовать!

Что появится в следующем обновлении

Кейс-система пока отсутствует в версии 7.20.

Я очень долго работал над этой библиотекой, постепенно создавая её внешний вид, функциональность и множество мелких деталей. В этот проект вложено действительно много времени и сил.

После такого долгого этапа разработки мне нужно немного отдохнуть.

Но это ненадолго!

Уже готовится следующая часть проекта — полноценная кейс-система. Планирую выпустить обновление в течение ближайших нескольких часов.

Спасибо всем, кто интересуется Boll UI и следит за развитием проекта. Это ещё не конец — впереди много интересного!

Быстрый старт

getgenv().BollUI_NoAutoStart = true
local BollUI = loadstring(readfile("Boll_UI_Gen3_v7.20.lua"))()
local Window = BollUI:CreateWindow({Title = "Boll UI"})
local Section = Window:CreateTab("Scripts"):CreateSection("Example")

Section:CreateButton({
    Name = "Hello",
    Callback = function()
        BollUI:Notify("Boll UI", "Hello!", 3)
    end
})

Туториал

Во всех примерах "BollUI" и "Window" — это объекты библиотеки и окна, созданные при инициализации.

1. Вкладки и секции

local Tab = Window:CreateTab("Scripts")
local Shop = Window:CreateTab("Shop", "coins")
local Section = Tab:CreateSection("Main stuff")

Иконки: "dashboard", "search", "terminal", "robot", "eye", "gear", "coins", "chevron", "bell".

Положение секции можно указать как ""Left"", ""Right"" или ""Full"".

2. Элементы

Section:CreateButton({Name = "Click", Callback = function() print("click") end})

local Toggle = Section:CreateToggle({
    Name = "Auto",
    Default = false,
    Callback = function(on) print(on) end
})

Toggle:Set(true)
print(Toggle:Get())

Section:CreateSlider({
    Name = "Value",
    Min = 0,
    Max = 100,
    Default = 50,
    Callback = function(value) print(value) end
})

Section:CreateDropdown({
    Name = "Mode",
    Options = {"Easy", "Hard"},
    Default = "Easy",
    Callback = function(choice) print(choice) end
})

Section:CreateMultiDropdown({
    Name = "Items",
    Options = {"A", "B", "C"},
    Callback = function(list) print(table.concat(list, ", ")) end
})

Section:CreateTextbox({
    Name = "Nickname",
    Placeholder = "Type here",
    Callback = function(text) print(text) end
})

Section:CreateKeybind({
    Name = "Action key",
    Default = Enum.KeyCode.E,
    Callback = function(key) print(key.Name) end
})

Section:CreateColorPicker({
    Name = "Color",
    Default = Color3.new(1, 0, 0),
    Callback = function(color) print(color) end
})

Section:CreateParagraph({Content = "Any long text."})
Section:CreateDivider()

3. Уведомления

BollUI:Notify("Title", "Message", 4)

Уведомление отображается четыре секунды, а его копия сохраняется в истории под колокольчиком.

4. Цвета библиотеки — 69 оттенков

Установить палитру при создании окна:

local Window = BollUI:CreateWindow({
    Title = "Boll UI",
    Palette = "Ruby"
})

Или изменить её во время работы:

BollUI:CreatePaletteTheme("Mint")
BollUI:CreatePaletteTheme("#FF8800")

Примеры: "Ruby", "Coral", "Pink", "Orange", "Gold", "Lemon", "Emerald", "Mint", "Teal", "Navy", "Sky", "Cyan", "Indigo", "Violet", "Lavender".

Вывести всю палитру:

for name, hex in pairs(BollUI:GetColorPalette()) do
    print(name, hex)
end

Готовые темы:

BollUI:SetTheme("Terra")
BollUI:SetTheme("Midnight")
BollUI:SetTheme("Crimson")
BollUI:SetTheme("Aurora")

Чтобы дать пользователю возможность настраивать тему, добавьте Theme Studio:

Window:CreateThemeStudio(Section)

5. Свои PNG-картинки

"X" и "Y" — координаты на экране от 0 до 1000. Центр экрана — "(500, 500)".

Window:AddImages({
    {
        Id = 123456789,
        X = 100,
        Y = 100,
        Width = 80,
        Height = 80
    }
})

Свои PNG-файлы:

Window:AddImages({
    {
        Id = getcustomasset("my.png"),
        X = 900,
        Y = 100,
        Width = 80,
        Height = 80,
        Transparency = 0.2
    }
})

Замените "123456789" на ID своей картинки. Картинка остаётся на экране, даже когда меню закрыто.

6. Оформление окна

local Window = BollUI:CreateWindow({
    Title = "My Hub",
    Subtitle = "by me",
    Palette = "Emerald",
    TabPosition = "Top",
    Transparency = 200,
    Particles = true,
    RPG = 10,
    SplashColor = "green",
    SplashShade = 3,
})

BollUI:SetTitle("New name", "new subtitle")
BollUI:SetMotion({Speed = 1.5})

Команды и настройки

Код| Что делает
"Window:SaveConfig()" / "Window:LoadConfig()"| Сохраняет и загружает тогглы и ползунки
"Window:AllOff()"| Выключает все тогглы
"Window:ResetPosition()"| Возвращает окно и кнопку на место
"Window:SetHotkey(Enum.KeyCode.X)"| Назначает клавишу показа меню
"Window:SetScale(1.2)"| Изменяет размер меню
"Window:SetLanguage("ru")"| Включает русский язык интерфейса
"SizeSetting = false"| Убирает настройку размера
"EasterEgg = false"| Отключает пасхалку
"SplashColor = "red""| Цвет экрана загрузки
"SplashShade = 1"| Оттенок от 1 (светлый) до 6 (тёмный)
"LoadingStyle = "Picture""| Прежний экран загрузки с картинкой

Требования окружения

"getcustomasset" и "writefile" используются для загрузки собственных картинок. "readfile" и "writefile" используются для работы с конфигурациями.

---

BOLL UI v7.20 — это только начало. Спасибо, что следите за проектом!
