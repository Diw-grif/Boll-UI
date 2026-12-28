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
