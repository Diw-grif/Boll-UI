🚀 Boll UI Gen 3 — Version 7.23!

🇬🇧 ENGLISH

Hey everyone! I've released Boll UI Gen 3 v7.23!
I made this update in a hurry, so here's a quick tutorial about the new Search system and its API commands.

🔎 NEW: Automatic Function Search

Search automatically finds functions while you type. It can open the correct tab, smoothly scroll to the function and highlight it. If it finds a possible match, it displays a suggestion.

📚 SEARCH API — QUICK TUTORIAL

1. SetSearchSuggestionText(text)

window:SetSearchSuggestionText("Your custom suggestion")

Changes the text displayed when the search system finds a possible match.

2. SetSearchSuggestionEnabled(boolean)

window:SetSearchSuggestionEnabled(true)

Enables or disables approximate-match suggestions. true enables them; false disables them.

3. SetSearchDelay(seconds)

window:SetSearchDelay(0.32)

Sets how long the search waits after you stop typing before searching.

4. SearchFunctions(query)

window:SearchFunctions("Kill Aura")

Manually searches for a function, opens its tab, scrolls to it and highlights it.

---

🇷🇺 РУССКАЯ ВЕРСИЯ

Всем привет! Я выпустил Boll UI Gen 3 версии 7.23!
Я делал это обновление на скорую руку, поэтому подготовил небольшой туториал по новой системе Search и её API-командам.

🔎 НОВИНКА: Автоматический поиск функций

Поиск автоматически находит функции во время ввода текста. Он может открыть нужную вкладку, плавно прокрутить страницу до функции и подсветить её. Если найдено приблизительное совпадение, система покажет подсказку.

📚 SEARCH API — БЫСТРЫЙ ТУТОРИАЛ

1. SetSearchSuggestionText(text)

window:SetSearchSuggestionText("Your custom suggestion")

Изменяет текст подсказки, которая появляется при обнаружении возможного совпадения.

2. SetSearchSuggestionEnabled(boolean)

window:SetSearchSuggestionEnabled(true)

Включает или отключает подсказки при приблизительном совпадении. true — включить, false — отключить.

3. SetSearchDelay(seconds)

window:SetSearchDelay(0.32)

Устанавливает время ожидания после окончания ввода текста перед началом поиска.

4. SearchFunctions(query)

window:SearchFunctions("Kill Aura")

Вручную запускает поиск функции, открывает её вкладку, плавно прокручивает страницу до неё и подсвечивает результат.

Спасибо за поддержку! Это небольшое обновление, и дальнейшие улучшения ещё впереди.

#BollUI #BollUIv723 #Roblox #Luau #RobloxScripting #SearchAPI #UILibrary #NewUpdate #OpenSource
## Что нового в Boll UI 7.24R / What's new in Boll UI 7.24R

### Загрузка / Loading
```lua
-- свои тексты уведомлений, ДО загрузки / custom notification texts, BEFORE loading
getgenv().BollMessages = { Loaded = "Ready to go" }

local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.24R.lua"))()

-- или после загрузки / or after loading
BollUI.Messages.Translated = "Elements moved: "
BollUI.Messages.Failed = "Failed at stage "
```

### Swallow
🇷🇺 Принимает raw-ссылки, GitHub blob, Gist, Pastebin, ScriptBlox и страницы, где код есть прямо в HTML. Хаб до 32 500 строк.

🇬🇧 Accepts raw links, GitHub blob, Gist, Pastebin, ScriptBlox and pages with the code right in the HTML. Hubs up to 32,500 lines.

```lua
local report = BollUI:Swallow("link", {
    Quiet = 2,    -- тишина после конца скрипта, с / silence after the script ends, s
    Stall = 8,    -- тишина, если скрипт в цикле / silence while the script loops
    Timeout = 90, -- максимум ожидания / maximum wait
})

print(report.Ok, report.Library, report.Translated)
print(report.Lines, report.SourceURL)
print(report.Error)
print(table.concat(report.Missing, ", "))
print(table.concat(report.Warnings, "\n"))
```

### Код без запуска / Get code without running
```lua
local code, err, final = BollUI.FetchSource("link")

BollUI.NormalizeURL("link")      -- raw-адрес / raw address
BollUI.IsHTML(text)              -- веб-страница? / is it a web page?
BollUI.ExtractLuaFromHTML(page)  -- Lua из страницы / Lua from the page, or nil
```

### Компактный режим / Compact mode
🇷🇺 Во вкладке с большим числом функций они становятся в две колонки.

🇬🇧 Tabs with many functions switch to two columns.

```lua
BollUI.CompactAt = 12       -- порог, по умолчанию 8 / threshold, default 8
BollUI.CompactMode = false  -- выключить / turn off
```

### Пасхалки / Easter eggs
```lua
window:ShowEasterEgg("hero")
window:ShowEasterEgg("wizard")
-- после Swallow / after Swallow: report.Window:ShowEasterEgg("wizard")
```

### Ещё / Also
- 🇷🇺 Тема по умолчанию Midnight. Swallow переносит картинки и элементы из DependencyBox. Меню открывается и закрывается плавнее.
- 🇬🇧 Default theme is Midnight. Swallow carries over images and DependencyBox elements. The menu opens and closes more smoothly.
