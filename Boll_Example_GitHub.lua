-- Boll UI v7.21: готовый шаблон для тех, кому лень писать самому или кто не разбирается.
-- Он не обязателен: библиотека работает и без него.
-- Поменяйте название, вкладки и кнопки под себя.

local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.21.lua"))()
BollUI:Ignite()

local Window = BollUI:CreateWindow({
    Name = "Мой хаб",
})

local Tab = Window:CreateTab("Главная")
local Section = Tab:CreateSection("Раздел")

Section:CreateButton({
    Name = "Кнопка",
    Callback = function()
        BollUI:Notify("Мой хаб", "Работает")
    end,
})
