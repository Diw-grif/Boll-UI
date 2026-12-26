-- Boll UI test v7.20. Put Boll_UI_Gen3_v7.20.lua into the injector's "workspace" folder,
-- then run this script.
local FILE = "Boll_UI_Gen3_v7.20.lua"

local function show(message) -- error on screen, even if the console is empty
    warn("[Boll Test] " .. message)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification",
            {Title = "Boll Test", Text = string.sub(message, 1, 200), Duration = 20})
    end)
end

local ok, err = pcall(function()
    local env = getgenv and getgenv() or _G
    env.BollUI = nil -- drop any old copy
    env.BollUI_NoAutoStart = true

    assert(readfile, "this injector has no readfile")
    local chunk, compileError = loadstring(readfile(FILE))
    assert(chunk, "compile error: " .. tostring(compileError))
    local BollUI = chunk()

    if not (getcustomasset or getsynasset or env.getcustomasset) then
        show("no getcustomasset: pictures will use the old Roblox IDs")
    end
    local window = BollUI:CreateWindow({Title = "Boll UI", SplashDuration = 5})
    local tab = window:CreateTab("Scripts")
    local section = tab:CreateSection("Function test")
    local function notify(text) BollUI:Notify("Test", text, 4) end
    local function setSpeed(value) -- use in your own place
        local character = game:GetService("Players").LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.WalkSpeed = value else notify("No character yet") end
    end
    section:CreateButton({Name = "Send notification", Callback = function() notify("The button works!") end})
    section:CreateToggle({Name = "Speed x2", Default = false, Callback = function(on)
        setSpeed(on and 32 or 16)
        notify(on and "Speed is 32" or "Speed is 16")
    end})
    section:CreateSlider({Name = "WalkSpeed", Min = 16, Max = 60, Default = 16, Callback = setSpeed})
    for _, name in ipairs({"Visual", "Auto Farm", "Extra"}) do
        window:CreateTab(name):CreateSection(name):CreateToggle({Name = name .. " test"})
    end
    section:CreateButton({Name = "Call the visitor", Callback = function() window:ShowEasterEgg() end})
    window:SelectTab("Main")
end)

if not ok then show(tostring(err)) end
