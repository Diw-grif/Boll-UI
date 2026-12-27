Boll UI Gen 3 (v7.21)

A Terraria-inspired pixel UI library for Roblox.

Boll UI Gen 3 is a customizable interface library featuring a distinctive Terraria-inspired pixel-art style, animated rope mechanics, a custom crystal logo, built-in key system, and a wide collection of UI components.

Библиотека интерфейса для Roblox в уникальном пиксельном стиле Terraria.

Boll UI Gen 3 объединяет оригинальный дизайн, анимации, гибкую настройку внешнего вида, встроенную кей-систему и большой набор компонентов для создания пользовательских интерфейсов.

"Русский" (#русский) · "English" (#english)

---

Русский

О библиотеке

Boll UI Gen 3 — это UI-библиотека для Roblox, созданная с акцентом на индивидуальный визуальный стиль и удобство использования.

В основе дизайна лежит пиксельная эстетика Terraria: декоративные верёвки, кристаллический логотип, оригинальный экран загрузки и анимированные элементы интерфейса.

Библиотека включает инструменты для создания вкладок, кнопок, переключателей, списков, слайдеров, цветовых настроек, уведомлений и других интерактивных компонентов.

Основные возможности

- Уникальный дизайн: пиксельный интерфейс в стиле Terraria.
- Анимированные верёвки: окно появляется с помощью двух декоративных верёвок.
- Кристаллический логотип: собственная графика, созданная непосредственно в коде.
- Система тем: несколько готовых вариантов оформления и возможность создавать собственные.
- Кей-система: встроенная система проверки ключей с дополнительными настройками.
- Большой набор компонентов: инструменты для создания интерактивных интерфейсов.
- Настройка окна: изменение масштаба, положения, языка и внешнего вида.
- Пасхалки: скрытые элементы и секретные взаимодействия.
- Boll UI Doctor: инструмент для поиска проблем интерфейса.

Первая вкладка

Для создания вкладки используется метод "CreateTab", а для добавления секции — "CreateSection".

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

Переключатели, слайдеры и выпадающие списки поддерживают методы ":Get()" и ":Set(значение)", позволяющие получать и изменять их текущие значения программно.

Настройки окна

При создании окна доступны следующие параметры:

Параметр| Описание
"Name", "Subtitle"| Название окна и дополнительная подпись
"Theme"| Выбор темы: "Terra", "Midnight", "Crimson", "Aurora"
"Language = "ru""| Русский язык интерфейса
"Splash = false"| Отключение экрана загрузки
"SplashColor"| Цвет экрана загрузки: "red", "green", "yellow", "purple"
"SplashShade"| Настройка оттенка от 1 до 6
"SplashDuration"| Продолжительность экрана загрузки в секундах
"EasterEgg = false"| Отключение пиксельного персонажа
"KeySystem", "KeySettings"| Настройки встроенной кей-системы

Кей-система

Boll UI Gen 3 включает встроенную систему проверки ключей. Она поддерживает несколько вариантов организации доступа.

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

Варианты проверки

Вместо параметра "Key" можно использовать:

- Secret — создание индивидуального ключа для каждого игрока с помощью "BollUI:MakeUserKey(userId, secret)".
- UserKeys — таблица индивидуальных ключей в формате "[UserId] = ключ".
- Validate — пользовательская функция проверки, которая должна возвращать "true" при успешной проверке.

Дополнительные параметры позволяют настроить сохранение ключа, ссылку для его получения, информационное сообщение и максимальное количество попыток.

Важно: проверка выполняется на стороне клиента. Поэтому кей-система предназначена для организации доступа в интерфейсе, а не для полноценной защиты от вмешательства.

Все элементы секции

Библиотека предоставляет широкий набор компонентов для создания интерфейсов.

Метод| Назначение
"CreateButton", "CreateConfirmButton"| Обычные кнопки и кнопки с подтверждением
"CreateButtonGroup"| Группы кнопок
"CreateToggle", "CreateSwitchGroup"| Переключатели и группы переключателей
"CreateSlider", "CreateStepper"| Управление числовыми значениями
"CreateDropdown", "CreateMultiDropdown"| Выпадающие списки с одним или несколькими вариантами
"CreateRadioGroup", "CreateSegmentedControl"| Выбор одного из нескольких вариантов
"CreateTextbox", "CreateSearchBox", "CreateSearchFilter"| Поля ввода и инструменты поиска
"CreateColorPicker", "CreateColorPreset"| Выбор цвета и готовые цветовые наборы
"CreateKeybind", "CreateKeybindHint"| Назначение клавиш и отображение подсказок
"CreateLabel", "CreateParagraph", "CreateDivider"| Текстовые элементы и разделители
"CreateProgressBar"| Индикатор прогресса
"CreateStatusCard", "CreateInfoCard"| Информационные карточки
"CreateCollapsible"| Сворачиваемые блоки
"CreateNotificationButton"| Кнопки с уведомлениями
"CreatePlayerSpectator"| Компонент наблюдения за игроками

Управление окном

Для управления созданным окном предусмотрены следующие методы:

Команда| Описание
"Window:SelectTab(name)", "Window:RemoveTab(name)"| Выбор или удаление вкладки
"Window:SetScale(1.2)"| Изменение масштаба от 0.7 до 1.4
"Window:Center()", "Window:ResetPosition()"| Центрирование и сброс положения окна
"Window:SetHotkey(Enum.KeyCode.K)"| Назначение клавиши скрытия окна (по умолчанию правый Ctrl)
"Window:SetLanguage("ru")"| Изменение языка интерфейса
"Window:SaveConfig()", "Window:LoadConfig()"| Сохранение и загрузка настроек
"Window:AllOff()"| Выключение всех переключателей
"Window:Confirm({ Message = "Точно?" })"| Отображение окна подтверждения
"Window:RegisterCommand(name, fn, desc)"| Регистрация пользовательской команды
"Window:OpenCommandPalette()"| Открытие палитры команд
"Window:Destroy()"| Уничтожение окна

Темы и внешний вид

Внешний вид библиотеки можно настраивать с помощью следующих методов:

- "BollUI:SetTheme(name)" — выбор темы.
- "BollUI:AddTheme(name, colors)" — добавление пользовательской темы.
- "BollUI:RemoveTheme(name)" — удаление темы.
- "BollUI:SetColor(key, color)" — изменение отдельного цвета.
- "BollUI:SetLogo("rbxassetid://ID")" — установка логотипа.
- "BollUI:SetCornerRadius(n)" — настройка скругления углов.
- "BollUI:SetTransparency(n)" — изменение прозрачности.
- "BollUI:SetAnimationsEnabled(false)" — управление анимациями.

Профили

Для работы с профилями предусмотрены:

"CreateProfile", "LoadProfile", "DeleteProfile", "ExportProfile", "ImportProfile".

Они позволяют создавать, загружать, удалять, экспортировать и импортировать профили настроек.

Анимации и особенности интерфейса

Анимация появления окна

Окно появляется с помощью двух декоративных верёвок, состоящих из пиксельных звеньев.

Это одна из главных визуальных особенностей Boll UI Gen 3.

Секретная анимация верёвок

В настройках можно увеличить масштаб окна выше 100%.

При определённых условиях запускается специальная анимация: окно начинает дрожать, верёвки обрываются, а само окно падает и возвращается обратно.

Кристаллический логотип

Логотип библиотеки нарисован непосредственно в коде. Для его отображения не требуется загружать отдельное изображение.

Встроенные разделы

В библиотеке предусмотрены готовые вкладки и элементы:

- Main
- Credits
- Search
- Settings
- Notifications

Boll UI Doctor

Встроенный инструмент для поиска проблем интерфейса — Boll UI Doctor.

Пасхалки

В Boll UI Gen 3 предусмотрены несколько скрытых взаимодействий.

- Пиксельный персонаж: иногда выглядывает из-за края окна. Дважды нажми на него, чтобы активировать секретное взаимодействие.
- Секрет логотипа: три нажатия на логотип в течение двух секунд открывают Doctor.
- Ручной вызов: "Window:ShowEasterEgg()" позволяет вызвать пасхалку напрямую.

История создания

Boll UI Gen 3 создавалась с идеей сделать библиотеку, которую можно узнать с первого взгляда.

Вместо очередного стандартного интерфейса хотелось получить собственный визуальный стиль, интересные анимации и детали, которые делают окно живым.

Разработка проходила через множество версий и изменений. Сначала основой оформления была тема Aurora, но со временем дизайн перешёл к пиксельной эстетике Terraria.

Особое внимание уделялось экрану загрузки, анимациям верёвок, кристаллическому логотипу и общему ощущению интерфейса.

Каждая следующая версия становилась результатом экспериментов, исправлений и постепенного развития библиотеки.

---

English

About the Library

Boll UI Gen 3 is a Roblox UI library designed around a distinctive visual identity and a flexible component system.

Inspired by Terraria's pixel-art aesthetic, the interface features decorative ropes, a custom crystal logo, an original loading screen, and animated visual elements.

The library provides tools for creating tabs, buttons, toggles, dropdowns, sliders, color pickers, notifications, and many other interactive components.

Main Features

- Unique Design: Terraria-inspired pixel-art interface.
- Animated Ropes: The window appears using two decorative ropes.
- Crystal Logo: Custom artwork drawn directly in code.
- Theme System: Multiple built-in themes and custom theme support.
- Key System: Built-in key validation with additional configuration options.
- Component Library: A wide selection of interactive UI elements.
- Window Customization: Scale, position, language, and appearance settings.
- Easter Eggs: Hidden elements and secret interactions.
- Boll UI Doctor: A built-in interface diagnostics tool.

Your First Tab

Use "CreateTab" to create a tab and "CreateSection" to organize its components.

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

Toggles, sliders, and dropdowns support ":Get()" and ":Set(value)", allowing their current values to be retrieved and changed programmatically.

Window Options

The following options are available when creating a window:

Option| Description
"Name", "Subtitle"| Window title and subtitle
"Theme"| Theme selection: "Terra", "Midnight", "Crimson", "Aurora"
"Language = "ru""| Russian interface language
"Splash = false"| Disable the loading screen
"SplashColor"| Loading screen color: "red", "green", "yellow", "purple"
"SplashShade"| Shade selection from 1 to 6
"SplashDuration"| Loading screen duration in seconds
"EasterEgg = false"| Disable the pixel character
"KeySystem", "KeySettings"| Built-in key system configuration

Key System

Boll UI Gen 3 includes a built-in key validation system with several supported configuration methods.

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

Validation Methods

Instead of "Key", you can use:

- Secret — generates an individual key for each player using "BollUI:MakeUserKey(userId, secret)".
- UserKeys — a table containing individual keys in the "[UserId] = key" format.
- Validate — a custom validation function that must return "true" when validation succeeds.

Additional settings allow you to configure key saving, the key retrieval link, informational messages, and the maximum number of attempts.

Important: Validation runs on the client side. The key system is intended for interface access management, not as tamper-proof security.

All Section Elements

Boll UI Gen 3 provides a wide range of components for building custom interfaces.

Method| Description
"CreateButton", "CreateConfirmButton"| Standard and confirmation buttons
"CreateButtonGroup"| Button groups
"CreateToggle", "CreateSwitchGroup"| Toggles and toggle groups
"CreateSlider", "CreateStepper"| Numeric controls
"CreateDropdown", "CreateMultiDropdown"| Single-select and multi-select dropdowns
"CreateRadioGroup", "CreateSegmentedControl"| Selection controls
"CreateTextbox", "CreateSearchBox", "CreateSearchFilter"| Text input and search tools
"CreateColorPicker", "CreateColorPreset"| Color selection and presets
"CreateKeybind", "CreateKeybindHint"| Key assignments and hints
"CreateLabel", "CreateParagraph", "CreateDivider"| Text elements and dividers
"CreateProgressBar"| Progress indicator
"CreateStatusCard", "CreateInfoCard"| Information cards
"CreateCollapsible"| Collapsible sections
"CreateNotificationButton"| Notification buttons
"CreatePlayerSpectator"| Player spectator component

Window Control

The following methods are available for controlling a created window:

Method| Description
"Window:SelectTab(name)", "Window:RemoveTab(name)"| Select or remove a tab
"Window:SetScale(1.2)"| Change scale from 0.7 to 1.4
"Window:Center()", "Window:ResetPosition()"| Center or reset the window position
"Window:SetHotkey(Enum.KeyCode.K)"| Set the window visibility hotkey (Right Ctrl by default)
"Window:SetLanguage("ru")"| Change the interface language
"Window:SaveConfig()", "Window:LoadConfig()"| Save and load settings
"Window:AllOff()"| Turn off all toggles
"Window:Confirm({ Message = "Sure?" })"| Display a confirmation dialog
"Window:RegisterCommand(name, fn, desc)"| Register a custom command
"Window:OpenCommandPalette()"| Open the command palette
"Window:Destroy()"| Destroy the window

Themes and Appearance

The library's appearance can be customized using the following methods:

- "BollUI:SetTheme(name)" — select a theme.
- "BollUI:AddTheme(name, colors)" — add a custom theme.
- "BollUI:RemoveTheme(name)" — remove a theme.
- "BollUI:SetColor(key, color)" — change an individual color.
- "BollUI:SetLogo("rbxassetid://ID")" — set a custom logo.
- "BollUI:SetCornerRadius(n)" — adjust corner radius.
- "BollUI:SetTransparency(n)" — adjust transparency.
- "BollUI:SetAnimationsEnabled(false)" — control animations.

Profiles

The following profile methods are available:

"CreateProfile", "LoadProfile", "DeleteProfile", "ExportProfile", "ImportProfile".

They provide profile creation, loading, deletion, exporting, and importing.

Animations and Interface Details

Window Entrance Animation

The window appears using two decorative ropes made of pixel-style links.

This is one of the defining visual features of Boll UI Gen 3.

Secret Rope Animation

Increasing the window scale above 100% in Settings can trigger a special animation.

The window begins to shake, the ropes snap, and the window falls before returning to its original state.

Crystal Logo

The library's crystal logo is drawn directly in code. No external image upload is required.

Built-in Sections

The library includes the following ready-made tabs and elements:

- Main
- Credits
- Search
- Settings
- Notifications

Boll UI Doctor

An integrated diagnostic tool designed to identify interface problems.

Easter Eggs

Boll UI Gen 3 includes several hidden interactions.

- Pixel Character: Occasionally appears from behind the edge of the window. Tap it twice to activate the hidden interaction.
- Logo Secret: Tap the logo three times within two seconds to open the Doctor.
- Manual Activation: "Window:ShowEasterEgg()" allows the Easter egg to be triggered directly.

Development Story

Boll UI Gen 3 was created with the goal of building a library that stands out immediately.

Rather than creating another standard interface, the idea was to develop a recognizable visual style with interesting animations and details that make the window feel alive.

Development went through multiple versions and design changes. The original visual direction started with the Aurora theme before gradually evolving into a Terraria-inspired pixel-art style.

Special attention was given to the loading screen, rope animations, crystal logo, and the overall feel of the interface.

Each new version represents another step in the library's development through experimentation, improvements, and continuous refinement.

---

Boll UI Gen 3 — Made with creativity, built pixel by pixel.
