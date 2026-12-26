--[[
    Boll UI Gen 3 v7.20 — Standalone AutoStart + Personalization Pack
    Standalone Roblox Luau UI framework for Delta Android / Xeno Windows-style runtimes
    Inspired by modern tabbed dashboards; original implementation.
    Safe UI layer only: no targeting, remote interception, executor APIs,
    gameplay automation, or external library loading.
    Main is built in and protected. Its player carousel/spectating feature is
    intended for Roblox experiences you own/control, using standard APIs.
    Load this source in a supported Roblox Luau client runtime. The GUI
    parent is selected at runtime: gethui/hidden GUI when available, then
    CoreGui, then LocalPlayer.PlayerGui. No anti-cheat bypass, remote
    interception, gameplay automation, or external code loading is included.

    Usage from a LocalScript:
        local BollUI = require(path.to.Boll_UI_Gen3) -- Studio/module workflow
        local Window = BollUI:CreateWindow({
            Title = "Boll UI",
            Subtitle = "Custom Control Panel",
            Theme = "Midnight"
        })

        local Main = Window:GetTab("Main") -- built in; do not recreate it
        local Section = Main:CreateSection("General")
        Section:CreateButton({Name="Test notification", Callback=function()
            BollUI:Notify("Boll UI", "The interface is working.")
        end})
        Section:CreateToggle({Name="Example toggle", Default=false})

    Boll UI v6.1 Gen 3 — feature overview
    --------------------------------
    Window = BollUI:CreateWindow({Title, Subtitle, Theme, ["прозрачность"]=0..1000, Palette="Violet", RPG=5|10|15|20, Particles={Preset=1..10}, Images={{Id, X, Y, Width, Height}}})
    Tab = Window:CreateTab(name, iconText)
    Main = Window:GetTab("Main") -- protected built-in tab
    Section = Tab:CreateSection(name)

    Section widgets:
      CreateParagraph({Content})
      CreateButton({Name, Callback})
      CreateToggle({Id, Name, Default, Callback})
      CreateSlider({Id, Name, Min, Max, Default, Callback})
      CreateDropdown({Id, Name, Options, Default, Callback})
      CreateMultiDropdown({Id, Name, Options, Default, Callback})
      CreateTextbox({Id, Name, Default, Placeholder, Callback})
      CreateKeybind({Name, Default, Callback})
      CreateColorPreset({Name, Presets, Default, Callback})
      CreateColorPicker({Id, Name, Default: Color3, Callback}) -- HSV controls
      CreateDivider()
      CreateLabel({Text, TextSize, Color, Bold})
      CreateProgressBar({Name, Min, Max, Default})
      CreateStepper({Id, Name, Min, Max, Step, Default, Callback})
      CreateButtonGroup({Buttons, Callback})
      CreateRadioGroup({Id, Name, Options, Default, Callback})
      CreateSearchBox({Placeholder, Default, Callback})
      CreateConfirmButton({Name, ConfirmText, Callback})
      CreateCollapsible({Name, Height})
      CreateStatusCard({Title, Description, Color})
      CreateInfoCard({Title, Description, Height})
      CreateSegmentedControl({Id, Options, Default, Callback})
      CreateSwitchGroup({Items})
      CreateNotificationButton({Title, Message, Duration})
      CreateKeybindHint({Name, Key})
      CreatePlayerSpectator({Title})

    v6.2.0: final API, animation, storage, diagnostics and compatibility audit; targeted fixes and expanded regression checks.
    Delta/Xeno live runtime verification is not claimed.
    v6.1.8 Gen 3: performance metrics, configurable notification limits and expanded diagnostics.
    v6.1.6 Gen 3: validated profile storage, optional executor file adapter and profile listing.
    v6.1.5 Gen 3: animation preset layering, category-aware configuration,
    reduced-motion support, per-instance tween replacement and live theme refresh.
    v6.1 Gen 3: lifecycle events, semantic theme bindings, animation categories,
    safer cleanup, responsive camera handling, diagnostics and self-tests.
    v5.0: live theme propagation, storage adapter, modal confirms, filter search.
    v4.1: potato logo, built-in Credits tab (Window:RemoveTab("Credits")),
    Boll UI Doctor (Window:OpenDoctor()), reliable spectating.

    Window utilities:
      OpenDoctor()
      RegisterCommand(name, callback, description)
      OpenCommandPalette()
      CreateThemeStudio(section)
      CreateMotionStudio(section)
      CreateProfileManager(section)
      SelectTab(name), GetTab(name), RemoveTab(name)
      SetTitle(title, subtitle), Destroy()
      SetTransparency(value) -- accepts 0..1 (legacy) or 0..1000
      CreateWindow({["прозрачность"] = 350}) -- aliases: Transparency / transparency

    Profile utilities:
      BollUI:CreateProfile(name)
      BollUI:LoadProfile(name)
      BollUI:ExportProfile() -> JSON string
      BollUI:ImportProfile(jsonString)
      BollUI:GetProfiles(), BollUI:DeleteProfile(name)
      BollUI:SetProfileStorage(adapter), BollUI:CreateFileProfileStorage(options)
      BollUI:SavePersistentProfile(name), LoadPersistentProfile(name), DeletePersistentProfile(name)

    Theme utilities:
      Themes propagate to existing Boll UI controls; BindTheme adds semantic bindings for custom instances.
      BollUI:RegisterTheme(name, colorTable, optionalBaseTheme)
      BollUI:ValidateTheme(colorTable, optionalBaseTheme)
      BollUI:GetThemeSnapshot(name)
      BollUI:GetTheme(name), BollUI:GetThemes()
      BollUI:SetTheme(name), BollUI:SetBranding(title, subtitle)

    Personalization commands (all optional):
      ["прозрачность"] = 0..1000 (also Transparency / transparency)
      Palette = "Violet" (also ["цвет"]; 60+ named shades or #RRGGBB)
      RPG = 5 | 10 | 15 | 20 (rainbow UIStroke coverage; 0 disables)
      Particles = {Preset=1..10, Count=12, Speed=1, Color="Ice", ImageId=123}
      Images = {{Id=123, X=500, Y=300, Width=100, Height=100, ZIndex=81}}
      Coordinates use a 0..1000 top-left-origin canvas; offsets are pixels.

    Motion settings:
      BollUI:SetMotion({Enabled, Reduced, Speed})
      BollUI:GetMotion()

    Profile JSON is returned as text. Window:CreateProfileManager(section)
    creates a small profile panel with save/load/export/import controls.
    Persistent storage is supplied through BollUI:SetProfileStorage(adapter).
    Optional CreateFileProfileStorage() uses guarded readfile/writefile/delfile APIs;
    profile contents are JSON data only and are never executed.

]]

-- Re-executing the same build reuses the published library. A copy left by an
-- older build is destroyed and replaced, so an updated file really takes effect.
local BOLL_BUILD = "7.20-r3"
local previousBollUI
pcall(function()
    local environment = _G
    if type(getgenv) == "function" then
        local ok, executorEnvironment = pcall(getgenv)
        if ok and type(executorEnvironment) == "table" then
            environment = executorEnvironment
        end
    end
    if type(environment) == "table" then
        previousBollUI = environment.BollUI
    end
end)

if type(previousBollUI) == "table"
    and previousBollUI._bollUiGen3Singleton == true
    and type(previousBollUI.Initialize) == "function" then
    if rawget(previousBollUI, "_bollBuild") == BOLL_BUILD then
        pcall(function()
            local window = previousBollUI:Initialize()
            if window and window.Root and not window._bollSplash then
                window.Root.Visible = true
                if window.ToggleButton then window.ToggleButton.Visible = false end
            end
        end)
        return previousBollUI
    end
    pcall(function()
        setmetatable(previousBollUI, nil) -- old builds had the looping metatable
        previousBollUI:Destroy()
    end)
end

local BollUI = {}
BollUI.__index = BollUI

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")

local function getCurrentLocalPlayer()
    local current = Players.LocalPlayer
    if current then LocalPlayer = current end
    return current or LocalPlayer
end

-- Runtime detection is informational; UI construction still uses standard
-- Roblox Instances and services. Executor-only APIs are optional and guarded.
local function safeGlobalCall(name)
    local fn
    local ok, value = pcall(function() return _G[name] end)
    if ok and type(value) == "function" then fn = value end
    if not fn then
        local envOk, env = pcall(function()
            if type(getgenv) == "function" then return getgenv() end
            return nil
        end)
        if envOk and type(env) == "table" and type(env[name]) == "function" then
            fn = env[name]
        end
    end
    if not fn then return nil end
    local callOk, result = pcall(fn)
    if callOk then return result end
    return nil
end

local function detectRuntimeName()
    local name = safeGlobalCall("identifyexecutor") or safeGlobalCall("getexecutorname")
    if type(name) == "string" and name ~= "" then return name end
    if safeGlobalCall("gethui") then return "Executor (gethui)" end
    return "Roblox client"
end

local function resolveGuiParent(preferred)
    if preferred then
        local ok, valid = pcall(function() return preferred:IsA("Instance") end)
        if ok and valid then return preferred, "Custom" end
    end
    local hidden = safeGlobalCall("gethui") or safeGlobalCall("get_hidden_gui")
    if hidden then
        local ok, valid = pcall(function() return hidden:IsA("Instance") end)
        if ok and valid then return hidden, "HiddenGui" end
    end
    if CoreGui then return CoreGui, "CoreGui" end
    local player = getCurrentLocalPlayer()
    if player then
        local ok, playerGui = pcall(function()
            return player:FindFirstChildOfClass("PlayerGui")
        end)
        if ok and playerGui then return playerGui, "PlayerGui" end
    end
    return nil, "Unavailable"
end

-- Connections to global services outlive their UI instances unless explicitly
-- disconnected. Keep those subscriptions in one per-library registry.
local function trackConnection(library, connection)
    if library and connection then
        library._connections = library._connections or {}
        -- Prune disconnected subscriptions as camera/input sources are rebound.
        for index = #library._connections, 1, -1 do
            local current = library._connections[index]
            local ok, connected = pcall(function() return current.Connected end)
            if not ok or not connected then
                table.remove(library._connections, index)
            end
        end
        table.insert(library._connections, connection)
    end
    return connection
end

local function disconnectAll(library)
    for _, connection in ipairs(library._connections or {}) do
        pcall(function() connection:Disconnect() end)
    end
    library._connections = {}
end

local Themes = {
    Midnight = {
        Background = Color3.fromRGB(27, 29, 41),
        Panel = Color3.fromRGB(33, 35, 49),
        Panel2 = Color3.fromRGB(43, 46, 63),
        Stroke = Color3.fromRGB(66, 69, 94),
        Text = Color3.fromRGB(244, 244, 252),
        Muted = Color3.fromRGB(160, 163, 188),
        Accent = Color3.fromRGB(142, 62, 232),
        Accent2 = Color3.fromRGB(180, 110, 255),
        Good = Color3.fromRGB(64, 205, 125),
        Bad = Color3.fromRGB(245, 91, 112),
    },
    Crimson = {
        Background = Color3.fromRGB(18, 15, 20),
        Panel = Color3.fromRGB(28, 22, 29),
        Panel2 = Color3.fromRGB(39, 29, 38),
        Stroke = Color3.fromRGB(76, 49, 64),
        Text = Color3.fromRGB(248, 239, 243),
        Muted = Color3.fromRGB(177, 148, 163),
        Accent = Color3.fromRGB(255, 76, 112),
        Accent2 = Color3.fromRGB(255, 126, 91),
        Good = Color3.fromRGB(72, 205, 145),
        Bad = Color3.fromRGB(255, 91, 112),
    },
    Terra = {
        Background = Color3.fromRGB(33, 38, 82),
        Panel = Color3.fromRGB(48, 56, 112),
        Panel2 = Color3.fromRGB(65, 75, 142),
        Stroke = Color3.fromRGB(14, 16, 38),
        Text = Color3.fromRGB(255, 255, 255),
        Muted = Color3.fromRGB(192, 200, 238),
        Accent = Color3.fromRGB(124, 94, 222),
        Accent2 = Color3.fromRGB(255, 218, 86),
        Good = Color3.fromRGB(110, 224, 104),
        Bad = Color3.fromRGB(232, 84, 96),
    },
    Aurora = {
        Background = Color3.fromRGB(17, 22, 34),
        Panel = Color3.fromRGB(23, 30, 45),
        Panel2 = Color3.fromRGB(31, 40, 58),
        Stroke = Color3.fromRGB(56, 70, 98),
        Text = Color3.fromRGB(218, 228, 238),
        Muted = Color3.fromRGB(142, 157, 180),
        Accent = Color3.fromRGB(76, 190, 184),
        Accent2 = Color3.fromRGB(164, 140, 240),
        Good = Color3.fromRGB(104, 200, 160),
        Bad = Color3.fromRGB(226, 120, 138),
    },
}

local function make(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function corner(parent, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, parent)
end

local function stroke(parent, color, transparency)
    return make("UIStroke", {
        Color = color,
        Transparency = transparency or 0,
        Thickness = 1,
    }, parent)
end

-- PNG icons (asset ids). Replace an id here to change an icon everywhere.
local ICONS = { bell = "0", chevron = "77490218766792", coins = "135353403732714",
    gear = "139156449041287", eye = "108704045792795", robot = "121708350174969",
    terminal = "134907687201651", dashboard = "97960780264418", search = "111991130230601",
}
local GLYPHS = {potato = "", chevron = "v", coins = "$", gear = "S", eye = "V",
    robot = "A", terminal = ">_", dashboard = "M", search = "?", frame = ""}

-- Local PNGs from the injector's workspace (BollUI/ folder), no Roblox upload needed.
local EMBEDDED = {
    loading = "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WGxBK6VplqVOgUeYkYhNWSwXbEoX2wgLVnfGNjQDyNVUZOTuft+6PNQ3pS1zuEl8cjsJcIMLTdVbq57sFThkW83/MFHGXeTGtLfzLJEGdEmu4/7bLxOllDGGhTXRp598f28yK01ZX8Cyv7/39Omz33/++9VqVVwUv/xvv5ztzf7dz//mH/7u728f33r86BEArFar23fufPrppz/49NMXJye//7ffPnvyVCwjy2wy/fnP/vpgOvv2m/tnJ6emKCdpVm126XTy4vmLP/7p809/8P2/+fnPP/r4g7t3b1/MLxKdKI2HR/vvf/DuP/2Hf6xMZZqmH7z//rvvvZdl2ee//d0//1//1/npmXbJy5YTpUxREIBYRgGFmCltSwPGpjrRRBT2B8eFzJL0qy++/M3de+/ee+fTTz89LQwYzpKUEyPWisjnv/1dqpNf/OIXP/rRjyaTyUcfffT48eN8udrf3//4448/+eST6XT663/919/99rePHz9OdOJItf/pP/2nT7/3/T/84fMXL56n80SUOjw8/J//5//3rVu3nz59+v/53/635y+eHx4e/vjHP/qnf/qnd95558GDb//8xR93fJt0+VXjlTr45efPa1xHL7+CXtfzCo5ciTffmDtynyf+MIpS6AVVG2vyUrOUEQCIOwfYtilY3uvJrPcne+yA90W59cciPfAWNoKwyubstpCcMb9aJEu20F6kV+Z9jm1srxgA+o6XQ0bszWzDAXuI0JKL8/pH30WEe00S0LXHeSIIkKbp0fHxbG8PBObzxXx+ked5pfvjWEu10Y5+3uZtKVJKqTRNEMmUZVEUrljMTv10EZEiNZ1OJ5OJiJTGuv+zbF2pmuseK8uWSyDKIcsmk8lkMmHmxXy+WC5Xq5XLvwDeLCY51vYa29jGFm2daIy5OD2D997/7CefffaTz+JMKKXVbDr73e9/9/jx4798/ZckSV48f/F//Jf/n+Tl9z/99LPPPvvFL34hIolOAMBY8+z58//7v/23//rLXz789tvJdJplWZIk9+7de3Fy8vDRo8V8nmhtmauj7PPzcwAoVvmjR48Wn/7gzu07H3744a/+5Vd6T/vqYB99/IOPPqn6M9vbW61W33777bfffvvLX/7y4cOHLtlqNpvBYiEiRFSWpVIqSRIRSdM0y7KiLI0xpiydnRSlQNWHPQ8ePPj1r3/9/nvvzxdzy5attcyKeblcWmt/+9vfJlr/zd/97ccff/z973/6/PkzApxOJpZ5uVz++te//m+//OUXX35p8mIymZRlefv27Xv37t29e/fJkyez2V6antnC3Dq+9c4777z//gdaq/2Dg/RZikiTyeSdd975+OOPjbHjPBzb2N5kL1oQSa6uCCy/tlikUZCw6SqPDKCxje1GAkDjEGxh18AjHVEJpO18ZL7k/V/yKNvzjDohO755/mKzOFY1VJhl2fHx8Wx/n61dLpfz+eLs7CxN06iiJGA1Arhb7ShFSic6yzIAzvO8yHOXxgUAuKnqHCEBgCMKKVKuePxkMgGAoiiKshAWRFSkXm421nFYND7U2x8ByPPcGuP0kowx88ViuVxYy4TIvgRDXUEMG5WFbSim08KAeuctbKj32VgXfB1lmMb23bDG13P3G1m3gm+e/8wigMjMz54///z3v7cgzOwShSt4KMuyh99+u1wtkUUsr4rF+dnZf/7P//nHn332k88+u33njohkWbaYz588efKb3/zm/oMHFxcXk+lUay0iBwcHjx49evbs2ddff22ZtVJNEyJZkiwXyy//+Kfjg8Msy5I0QcTD/f37f/n6xdPnBwf7HOEj5+fnJycnX3zxxZdffGGsBYDVapUmCSFOJpPVavX5558T4rOnTx3Wk1trjHnw4AGFooXQyTf/8osvROTo6EgplS+Wq8UyXy7Z2IODfcv8zTffPH369A9//OPPfvazjz76CACstaenpy9evHj86PH/+O//9+NHj9M0PT4+zperVCfA8vnvfm9L8/XXXz958uTs7EyjOj8//8PnfyhL86c//SnP8yzLAOCbb775t3/7t+fPXzy4f3+0CDd/He3OWRiZPm9n88VPEesqNIRAKEaIrkoykbefP25FEG4D1Qz5e6o/3mmU1uMeH370OUa7OrbX3XD24d+9SRDAyz+wbHf/wHbuS7ni/osHDKj0QkLh/tQpIr6e6LtVCpj7hgj08IkqVwQAxUHRdZctbBQ1Z3SfTCaTo6Nbh4eHFmS5WJyfL5bLRZ7naZpWG6uI+JLhTXiipVvRIvX4quTMt27dYublalHkubEmuqB/n65iAwcAWbaImOhkMp1MpzMRXswXq9XKHTWHx+HBOenwI2hrPLm5EV/fKEMmJCLd+WCBXZmzLMv29vattRcXF0VRNF4ocjUsFDZ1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",
    plate = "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jFLq/fff//DDDwHg66++/uOtP+oVmxoqrRSp77777h9//Y+//MUv33nnHUIycSGc+fU337z99ttvvfXWz372c2vtvXv3oigCUJZ5OhyySBAE/9NPf7qzs3P37t3HTx6vV9R6rMdaKa7HD2GISC1cJmkvdkYQlul0eufOnT/84Q83btz46KOPTo6O/v6TT1yfqVYYjo15++13fvzjjz/66KMnB0+++eab48NDQtREb9y4oYjufn/73p070/F4PB7njqnQ8fHx/Xv33nrrrY2Njd3d3U6n02q1LFuttVIuC1QFSrl2vr3+xka/f/36jZ/9/Gd7e3tfffXV5599puo8y6x3OQkgAAmgJE2VFSAhibUHjx5/+83vb1y99uMf/wWznRU7XRwfHX3zzTfbOzsff/xRt9v57LPPvvvu1mAwYGPCMLxy5cr169d/9atfddrtT2/dOjw8XC+k9ViPtVI8Lx/mB3lX1BDnOI/zL68OlVLGGBbWRDdvvNFrd2OTdz0Tln6/9+TJwdfffD2dTqNh9Mk/fNLtdf/iox///Cc/3d3eefTwIQBMp9Pdvb2bN2++efPm0fHx17/78uDxE7GMLN1256MPPtzodO/fuTs4PjFR3A5bWfgn7LSPDo++/cM3N99848cffXTt+pULF3aHo2GgA6Vxc6t/+cprv/rFL7OQSRiGVy5ffu3SpVar9c2XX/3d//f/nZ4MNBIAiOVAKRNFBCCWUUAhtpS2sQFjQx1ooqwu09U+toLwT9/d+uLC/mv7F2/evHkSGTDcCkIOjFgrIt98+VWog48//vjtt99ut9vXrl179OjRbDLt9/vXr1+/ceNGp9P5/Le//erLLx89etSqiUZVV/Kyxyx6mvT0u0bqu5G/Krk8Z9ZP8QXdr+APuQRurRTX45UfiGiMGZ4M4NLld99799333vVRRKVVt9P96uuvHj169P3t74MgODo8+k//8f+VWfzGzZvvvvvuxx9/LCKuUYax5uDw8H/8wz/8/SefPLh/v93ptFqtIAj29/ePjo8fPHw4Ho0CrS0zShLLdG00ouns4cOH45tv7u3uXb169bPffKZ7OslKvXb9zWs3suvp9nrT6fT+/fv379//5JNPHjxIuhl3u10Yj0WEiOI4VkoFQeAIB1qtVhTHxhgTxw7jFaVctyw37t279/nnn1++dHk0Hlm2bK1lVsyTycRa++WXXwZa//gnf3n9+vU33rh5eHhAgJ122zJPJpPPP//8Hz755Ltbt8wsaulgvZzWY+0prsfL6AtWrciXwQrml4/wnEUAkZkPDg+/+fprC8LsaGTyxqStVuvB/fuT6QRZxPI0Gp8OBv/+3//7d9599713393d2xORVqs1Ho0eP378xRdf3L13bzgctjsdrbWIbGxsPHz48ODg4Pbt25ZZq0KpBrK0gmAyntz69g/bG5utVisIA0Tc7Pfvfn/76MnhxkafvWTU09PT4+Pj77777tZ33xlrnZMaBgEhumr6b775hhAPnjxx+m9mrTHm3r17ROSX9vvXcOu770Rka2tLKTUbT6bjyWwyYWM3NvqW+c6dO0+ePPn9t99+8MEH165dAwBr7cnJydHR0aOHj/7x0//x6OGjMAy3t7ftOtfmB72PVqdI/XMkRcG3fvY3NVLmTB7A+bCaiYhjsUHglb7lrK+Hz/X8z64UVz0+e+4vUPsu/9Xs9Z0nRMtsDRORCgNrbMZoao0VkVBrl41pTEyArohQKzWbzbZ3dsIwDIPAWDudTqfT6Ww2I6Jup0NKDQaDzc1NYe71+wAwGg6RKI5jX8q4qOFkOmVrh6PRRn/D1QW2220bxUrrKIpc4WBywdY6frjhcLi9teV6QGqloihyxYKxMZ1OJ4oiQiSliEgRudwcSOspM73o/rXWdjodE8etIDw9Pe10uwAwGY8BQGvNIiJ8cnyyvbPT7/V2Luwx89HR0WQy0UjMPBqP2LJY3uv3lxCLTwexlp9vnWKYJ4ILJRnLwKdyvmV2y+z3YpnBUk1UGj5bwEUW7pfV7lyebz1iA/RK59wmefkWRq+SUsybQLlKZLHnp3qfwm569iuZbz+eh1Is1C1V+iP61+Nen12ftrO3HqwnV3wKtywHx1irlQIuNFFzohaRAJIcltIWyl5Uny9j4YAkAzYtk0ciBcgiroqxtswOPb5vtrZ6jCLltiTVdPfE+mcH9e9nrxkL8+M/i9YCwcRLiNzyMSRPs9qr51mgDHDVDojPX76V67Dn+23YUN/5LP3paEE9Ipfn8zzm8KVXiq8efCqcOAHr1oXr4csLqXVYJO9NG7iu9CpVcryUUJPmBo3zBZlPMrLUZ+u05qoWaulLfWFqi3NStXJWveD1WI8f5FjHFM/O3jnTnmZpZ+16y/pFIZwvwzWs6ok2Wdz2jL7F88sAEDl1CPI6CsTqvC0TVUJc1k5vukeBxnvPfsU1+9rzt+zxFdm/vpSTPxfWt1dDKTrXULgQRFx3T1yPspaqKAP0Xq/O/fiKmGfi3eOq7ul6D63HerxaSrGk+dATeC94O9fYTWd5RX+e0gqfYTaV9wn2fCwqcDYWHDGVfk0WNoQs9lB9vUgTA2CJQ0C83KXc7UN3tdWbpNoFlV7DvLlS2W9YOAsXHc/8eMkvBqXprDXnqL/OxjpFrvVRVjnPfPuH5+yaP4cNRCvO3ZqT/QfkKWY+onhqch3/WI/1WI/1WI8fvFIspMzxanUX6/FnO4o5KXjmS7Hxe4sHV7NVlw8NvvBha+7XBbfZm1Vb8jyKiUjLcNmsx3q8Gv73eqzHeqzHerx4SbuO9b7A8f8DkMvO2ZA3kjwAAAAASUVORK5CYII=",
}
local function decode64(data)
    local map = {}
    local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    for i = 1, 64 do map[string.byte(alphabet, i)] = i - 1 end
    local out = {}
    for i = 1, #data, 4 do
        local a, b, c, d = string.byte(data, i, i + 3)
        local v = map[a] * 262144 + map[b] * 4096 + (map[c] or 0) * 64 + (map[d] or 0)
        out[#out + 1] = string.char(v // 65536, v // 256 % 256, v % 256)
    end
    local padding = string.sub(data, -2) == "==" and 2 or (string.sub(data, -1) == "=" and 1 or 0)
    local joined = table.concat(out)
    return string.sub(joined, 1, #joined - padding)
end
local LOCAL_RECTS = {
    search = {31, 143, 91},
    dashboard = {154, 146, 85},
    terminal = {269, 143, 91},
    robot = {387, 142, 95},
    eye = {29, 275, 96},
    gear = {150, 278, 91},
    coins = {270, 278, 91},
    chevron = {393, 282, 83},
}
local function localImage(key)
    local file = LOCAL_RECTS[key] and "icons" or key
    local ok, uri = pcall(function()
        local env = type(getgenv) == "function" and getgenv() or _G
        local load = env.getcustomasset or env.getsynasset or getcustomasset or getsynasset
        if not load or not EMBEDDED[file] then return nil end
        -- the pictures are stored inside this script and unpacked once
        local path = "BollUI_720_" .. file .. ".png"
        if not isfile(path) then writefile(path, decode64(EMBEDDED[file])) end
        return load(path)
    end)
    if ok and type(uri) == "string" then return uri, LOCAL_RECTS[key] end
    return nil
end

-- Picks an icon from a tab or section name (English and Russian). Order matters.
local ICON_WORDS = {
    {"bell", {"notif", "уведом", "Уведом"}},
    {"search", {"search", "find", "поиск", "Поиск"}},
    {"chevron", {"more", "extra", "advanced", "additional", "дополн", "Дополн", "ещё", "Ещё"}},
    {"coins", {"credit", "feedback", "coin", "shop", "money", "donat", "отзыв", "Отзыв", "кредит", "Кредит", "монет", "Монет", "автор", "Автор", "магаз", "Магаз", "донат", "Донат"}},
    {"terminal", {"script", "command", "code", "console", "скрипт", "Скрипт", "команд", "Команд", "консол", "Консол"}},
    {"eye", {"visual", "esp", "view", "render", "graphic", "визуал", "Визуал", "график", "График"}},
    {"robot", {"auto", "bot", "farm", "авто", "Авто", "бот", "Бот", "фарм", "Фарм"}},
    {"gear", {"setting", "config", "option", "настро", "Настро", "конфиг", "Конфиг"}},
    {"dashboard", {"main", "home", "dashboard", "misc", "other", "глав", "Глав", "меню", "Меню", "разное", "Разное", "прочее", "Прочее"}},
}
local function iconForName(name)
    local lowered = string.lower(tostring(name))
    for _, entry in ipairs(ICON_WORDS) do
        for _, word in ipairs(entry[2]) do
            if string.find(lowered, word, 1, true) then return entry[1] end
        end
    end
    return nil
end

-- Pixel art traced from the supplied PNGs: visible in every injector.
local ART = {
    bell = {gw=16, gh=16, colors={{72,32,140},{146,82,226},{205,150,255}}, data="7,1,2,1,1;6,2,1,1,1;7,2,1,1,3;8,2,1,1,2;9,2,1,1,1;7,3,2,1,1;5,4,6,1,1;4,5,1,1,1;5,5,3,1,3;8,5,3,1,2;11,5,1,1,1;3,6,1,1,1;4,6,2,1,3;6,6,6,1,2;12,6,1,1,1;3,7,1,1,1;4,7,1,1,3;5,7,7,1,2;12,7,1,1,1;3,8,1,1,1;4,8,1,1,3;5,8,7,1,2;12,8,1,1,1;3,9,1,1,1;4,9,1,1,3;5,9,7,1,2;12,9,1,1,1;2,10,1,1,1;3,10,1,1,3;4,10,9,1,2;13,10,1,1,1;1,11,1,1,1;2,11,9,1,3;11,11,3,1,2;14,11,1,1,1;1,12,14,1,1;6,13,1,1,1;7,13,2,1,2;9,13,1,1,1;7,14,2,1,1"},
    potato = {gw=44, gh=44, colors={{242,206,136},{233,186,104},{229,174,94},{225,169,81},{217,168,97},{213,154,83},{206,143,68},{203,118,169},{171,127,99},{174,113,73},{205,89,244},{179,90,195},{142,68,142},{90,57,79},{59,38,63}}, data="21,0,6,1,11;19,1,1,1,12;20,1,1,1,13;21,1,6,1,14;27,1,2,1,13;29,1,1,1,12;16,2,1,1,11;17,2,2,1,13;19,2,2,1,9;21,2,6,1,2;27,2,1,1,9;28,2,1,1,10;29,2,1,1,14;30,2,1,1,13;15,3,1,1,12;16,3,1,1,14;17,3,1,1,5;18,3,3,1,2;21,3,5,1,3;26,3,3,1,4;29,3,1,1,6;30,3,1,1,10;31,3,1,1,13;14,4,1,1,12;15,4,1,1,9;16,4,1,1,1;17,4,1,1,2;18,4,3,1,1;21,4,1,1,3;22,4,2,1,2;24,4,2,1,3;26,4,2,1,6;28,4,2,1,4;30,4,1,1,6;31,4,1,1,10;32,4,1,1,13;13,5,1,1,12;14,5,1,1,9;15,5,1,1,1;16,5,1,1,2;17,5,5,1,1;22,5,3,1,2;25,5,2,1,3;27,5,3,1,4;30,5,2,1,6;32,5,1,1,10;33,5,1,1,13;12,6,1,1,12;13,6,1,1,9;14,6,9,1,1;23,6,2,1,2;25,6,3,1,3;28,6,2,1,4;31,6,2,1,7;33,6,1,1,10;34,6,1,1,13;30,6,1,2,6;12,7,1,1,13;13,7,1,1,5;14,7,2,1,2;16,7,5,1,1;21,7,5,1,2;29,7,1,1,10;32,7,2,1,7;34,7,1,1,14;35,7,1,1,12;26,7,2,2,3;28,7,1,2,4;31,7,1,2,4;11,8,1,1,12;12,8,1,1,10;13,8,2,1,2;15,8,5,1,1;20,8,6,1,2;29,8,2,1,7;32,8,1,1,6;33,8,1,1,7;34,8,1,1,9;35,8,1,1,14;11,9,1,1,14;14,9,3,1,2;17,9,2,1,1;19,9,6,1,2;25,9,1,1,4;26,9,5,1,3;31,9,2,1,4;36,9,1,1,12;12,9,1,2,2;13,9,1,2,3;33,9,2,2,7;35,9,1,2,10;10,10,1,1,12;14,10,12,1,2;26,10,3,1,3;29,10,3,1,4;32,10,1,1,6;36,10,1,1,13;11,10,1,2,9;6,11,4,1,12;10,11,1,1,13;12,11,1,1,6;13,11,2,1,5;15,11,12,1,2;27,11,3,1,3;30,11,1,1,4;31,11,1,1,6;32,11,1,1,4;35,11,1,1,6;36,11,1,1,14;37,11,1,1,11;5,12,1,1,13;6,12,3,1,14;9,12,5,1,15;15,12,2,1,10;17,12,1,1,5;18,12,5,1,2;23,12,1,1,7;24,12,6,1,10;30,12,1,1,6;31,12,2,1,4;36,12,1,1,10;37,12,1,1,13;33,11,1,3,7;34,11,1,3,10;14,12,1,2,14;35,12,1,2,7;5,13,1,1,14;6,13,1,1,8;7,13,2,1,14;9,13,1,1,13;10,13,1,1,9;11,13,1,1,8;12,13,2,1,9;15,13,2,1,15;17,13,1,1,14;18,13,4,1,3;22,13,5,1,14;27,13,3,1,15;30,13,3,1,14;36,13,1,2,9;37,13,1,2,14;5,14,1,1,15;6,14,1,1,14;7,14,1,1,15;8,14,1,1,8;9,14,3,1,1;12,14,2,1,2;14,14,2,1,5;16,14,2,1,14;18,14,4,1,15;22,14,2,1,14;24,14,1,1,9;25,14,1,1,13;26,14,4,1,14;30,14,2,1,15;32,14,1,1,14;33,14,2,1,15;35,14,1,1,10;5,15,1,1,13;6,15,2,1,15;8,15,3,1,1;12,15,1,1,9;13,15,1,1,14;14,15,1,1,9;15,15,1,1,1;16,15,1,1,9;18,15,2,1,14;20,15,1,1,15;21,15,2,1,14;23,15,3,1,1;26,15,3,1,2;29,15,1,1,5;30,15,1,1,9;31,15,1,1,14;33,15,1,1,13;34,15,1,1,14;35,15,1,1,15;36,15,2,1,14;11,15,1,2,2;32,15,1,2,15;6,16,1,1,15;7,16,1,1,14;8,16,1,1,1;9,16,1,1,9;10,16,1,1,1;12,16,1,1,13;13,16,1,1,1;18,16,3,1,14;23,16,2,1,1;25,16,1,1,9;26,16,2,1,14;28,16,3,1,2;33,16,1,1,14;34,16,3,1,15;37,16,1,1,14;38,16,1,1,13;14,16,1,2,15;15,16,2,2,9;22,16,1,2,5;31,16,1,2,5;6,17,2,1,15;8,17,1,1,8;9,17,1,1,5;10,17,2,1,2;12,17,1,1,15;13,17,1,1,14;18,17,1,1,14;19,17,1,1,4;20,17,1,1,10;23,17,1,1,1;25,17,2,1,8;27,17,1,1,15;29,17,2,1,2;34,17,1,1,14;35,17,1,1,10;36,17,2,1,15;38,17,1,1,14;39,17,1,1,13;17,15,1,4,15;5,16,1,3,12;32,17,2,2,15;6,18,2,1,14;12,18,3,1,15;15,18,1,1,9;16,18,1,1,10;18,18,1,1,6;22,18,1,1,9;29,18,3,1,2;34,18,3,1,10;37,18,1,1,15;38,18,2,1,14;21,16,1,4,15;24,17,1,3,9;28,17,1,3,5;8,18,1,2,9;9,18,3,2,2;19,18,1,2,2;20,18,1,2,9;23,18,1,2,2;25,18,3,2,15;12,19,1,1,10;13,19,1,1,15;14,19,1,1,14;15,19,1,1,5;16,19,2,1,15;18,19,1,1,3;22,19,1,1,14;29,19,1,1,2;30,19,2,1,1;34,19,1,1,10;35,19,1,1,7;36,19,1,1,10;37,19,3,1,14;6,19,1,2,13;7,19,1,2,15;33,19,1,2,14;8,20,1,1,14;9,20,1,1,9;10,20,1,1,3;11,20,2,1,2;13,20,1,1,1;14,20,1,1,9;15,20,1,1,14;16,20,1,1,15;17,20,1,1,10;18,20,3,1,2;21,20,1,1,14;23,20,1,1,9;25,20,1,1,9;26,20,1,1,10;27,20,1,1,9;28,20,2,1,2;30,20,1,1,1;31,20,1,1,9;34,20,3,1,10;38,20,1,1,11;32,19,1,3,15;22,20,1,2,15;24,20,1,2,2;6,21,1,1,11;7,21,3,1,15;10,21,4,1,14;14,21,2,1,15;16,21,1,1,10;17,21,4,1,2;21,21,1,1,6;23,21,1,1,14;25,21,1,1,1;26,21,3,1,2;29,21,1,1,1;30,21,1,1,5;31,21,1,1,14;33,21,4,1,10;8,22,1,1,10;9,22,6,1,14;15,22,1,1,10;16,22,2,1,5;20,22,1,1,3;21,22,1,1,5;22,22,1,1,10;23,22,2,1,15;25,22,1,1,10;26,22,4,1,9;30,22,3,1,14;33,22,3,1,10;6,22,1,2,13;7,22,1,2,5;18,22,2,2,2;5,23,1,1,12;8,23,3,1,4;11,23,4,1,3;15,23,1,1,2;16,23,1,1,10;17,23,1,1,14;20,23,1,1,14;21,23,1,1,10;22,23,1,1,2;23,23,1,1,10;24,23,6,1,15;30,23,1,1,14;31,23,1,1,10;32,23,2,1,7;34,23,2,1,10;5,24,1,1,13;6,24,1,1,9;7,24,1,1,3;8,24,1,1,4;9,24,1,1,3;10,24,7,1,2;17,24,1,1,10;18,24,2,1,14;20,24,1,1,10;21,24,1,1,2;24,24,1,1,4;25,24,8,1,7;37,20,1,6,14;22,24,2,2,3;5,25,1,1,14;6,25,1,1,2;11,25,11,1,2;24,25,7,1,4;31,25,1,1,6;36,22,1,5,9;33,24,3,3,10;8,25,1,2,2;9,25,2,2,3;32,25,1,2,7;4,26,1,1,12;5,26,1,1,10;6,26,1,1,3;11,26,10,1,2;21,26,2,1,3;30,26,2,1,6;37,26,1,1,13;7,25,1,3,4;23,26,7,2,4;8,27,1,1,3;9,27,1,1,4;10,27,2,1,3;12,27,8,1,2;20,27,3,1,3;30,27,1,1,5;31,27,2,1,7;33,27,2,1,10;6,27,1,2,6;35,27,1,2,7;36,27,1,2,14;37,27,1,2,11;7,28,5,1,4;12,28,1,1,3;13,28,4,1,2;17,28,5,1,3;22,28,3,1,4;25,28,1,1,6;26,28,3,1,4;29,28,2,1,6;31,28,1,1,7;32,28,3,1,10;5,27,1,3,5;6,29,2,1,6;8,29,5,1,4;13,29,7,1,3;20,29,9,1,4;29,29,1,1,6;30,29,2,1,7;32,29,4,1,10;36,29,1,1,13;5,30,3,1,6;8,30,2,1,7;22,30,2,1,6;24,30,3,1,4;27,30,2,1,6;29,30,2,1,7;31,30,5,1,10;10,30,12,2,4;36,30,1,2,12;6,31,2,1,6;8,31,1,1,7;9,31,1,1,10;22,31,1,1,6;23,31,3,1,4;26,31,2,1,7;28,31,1,1,6;29,31,1,1,7;30,31,5,1,10;4,27,1,6,13;5,31,1,2,10;35,31,1,2,13;6,32,1,1,7;7,32,1,1,6;8,32,17,1,4;25,32,1,1,7;26,32,1,1,10;27,32,3,1,7;30,32,4,1,10;34,32,1,1,9;4,33,1,1,11;6,33,2,1,7;8,33,1,1,6;9,33,6,1,4;15,33,1,1,3;16,33,8,1,4;25,33,1,1,10;26,33,1,1,7;27,33,1,1,6;28,33,1,1,7;29,33,4,1,10;33,33,1,1,6;34,33,1,1,14;35,33,1,1,11;5,33,1,2,14;24,33,1,2,7;6,34,1,1,10;7,34,2,1,7;9,34,2,1,6;11,34,1,1,4;12,34,1,1,6;13,34,1,1,7;14,34,8,1,4;22,34,2,1,6;25,34,2,1,6;27,34,1,1,7;28,34,6,1,10;34,34,1,1,13;5,35,1,1,12;6,35,1,1,14;7,35,1,1,10;8,35,3,1,7;11,35,1,1,6;12,35,8,1,4;20,35,3,1,6;23,35,4,1,7;27,35,5,1,10;32,35,1,1,9;33,35,1,1,14;34,35,1,1,12;7,36,2,1,10;9,36,3,1,7;12,36,6,1,6;18,36,7,1,7;25,36,6,1,10;31,36,1,1,9;32,36,1,1,14;33,36,1,1,12;6,36,1,2,13;7,37,1,1,14;8,37,3,1,10;11,37,8,1,7;19,37,2,1,10;21,37,1,1,7;22,37,8,1,10;30,37,1,1,9;31,37,1,1,13;32,37,1,1,12;7,38,1,1,13;8,38,6,1,10;14,38,7,1,7;21,38,6,1,10;29,38,1,1,9;30,38,1,1,14;31,38,1,1,12;27,38,1,2,7;28,38,1,2,10;8,39,1,1,13;9,39,1,1,14;10,39,17,1,10;29,39,1,1,14;30,39,1,1,12;9,40,1,1,12;10,40,1,1,13;11,40,1,1,14;12,40,14,1,10;26,40,1,1,9;27,40,1,1,14;28,40,1,1,13;29,40,1,1,12;11,41,1,1,11;12,41,2,1,14;14,41,2,1,10;16,41,7,1,7;23,41,1,1,9;24,41,1,1,10;25,41,1,1,14;26,41,1,1,13;27,41,1,1,11;13,42,1,1,12;14,42,1,1,13;15,42,8,1,14;23,42,2,1,13;25,42,1,1,12;16,43,7,1,11"},
    search = {gw=24, gh=24, colors={{210,175,242},{165,123,220},{177,93,226},{158,94,218},{146,71,207}}, data="7,1,6,1,5;5,2,1,1,5;6,2,1,1,4;7,2,5,1,1;12,2,1,1,2;13,2,1,1,4;14,2,1,1,5;4,3,1,1,5;5,3,3,1,1;8,3,2,1,2;10,3,1,1,4;11,3,1,1,2;12,3,2,1,1;14,3,1,1,2;15,3,1,1,5;3,4,1,1,5;4,4,2,1,1;6,4,1,1,2;7,4,1,1,5;8,4,1,1,4;9,4,2,1,2;11,4,2,1,5;13,4,1,1,4;14,4,2,1,1;16,4,1,1,5;2,5,1,1,5;3,5,2,1,1;5,5,1,1,4;6,5,1,1,5;7,5,3,1,1;13,5,2,1,5;15,5,1,1,1;16,5,1,1,2;17,5,1,2,5;2,6,1,1,4;4,6,1,1,2;5,6,1,1,5;6,6,3,1,1;14,6,1,1,5;15,6,2,1,2;3,6,1,2,1;2,7,1,1,2;16,7,1,1,2;17,7,1,1,4;5,7,2,2,1;2,8,2,1,2;16,8,2,1,2;2,9,1,1,1;3,9,1,2,3;16,9,1,2,4;17,9,1,2,2;2,10,1,1,2;1,7,1,5,5;18,8,1,4,5;2,11,2,1,2;16,11,1,1,2;17,11,1,1,4;4,7,1,6,5;15,7,1,6,5;2,12,1,1,4;3,12,1,1,3;16,12,1,1,3;17,12,1,2,5;2,13,1,1,5;3,13,2,1,3;5,13,1,1,5;14,13,1,1,5;15,13,2,1,4;4,14,1,1,3;5,14,1,1,4;6,14,1,1,5;12,14,1,1,4;13,14,1,1,5;14,14,2,1,4;16,14,2,1,5;3,14,1,2,5;4,15,1,1,4;5,15,1,1,3;6,15,1,1,4;7,15,6,1,5;13,15,1,1,4;14,15,1,1,5;15,15,1,1,4;16,15,1,1,2;17,15,2,1,5;4,16,2,1,5;6,16,8,1,4;14,16,2,1,5;16,16,1,1,4;17,16,1,1,2;18,16,1,1,3;19,16,1,1,5;6,17,8,1,5;15,17,3,1,5;18,17,2,1,3;20,17,1,1,5;8,18,4,1,5;15,18,4,1,5;19,18,1,1,3;20,18,1,1,2;21,18,1,1,5;16,19,4,1,5;20,19,2,1,3;22,19,1,2,5;17,20,4,1,5;21,20,1,1,3;18,21,5,1,5;19,22,3,1,5"},
    dashboard = {gw=24, gh=24, colors={{189,118,230},{170,98,229},{159,85,223},{139,70,209},{118,57,191}}, data="3,1,7,1,5;14,1,7,1,5;2,2,1,1,4;3,2,7,1,1;10,2,1,1,4;13,2,1,1,5;14,2,7,1,1;21,2,1,1,5;11,3,1,1,4;13,3,5,1,1;18,3,4,1,2;2,3,9,2,1;11,4,2,1,4;15,4,4,1,2;19,4,1,1,3;1,5,1,1,4;2,5,5,1,1;7,5,3,1,2;10,5,1,1,1;15,5,3,1,2;18,5,2,1,3;13,4,2,3,1;20,4,2,3,2;2,6,4,1,1;6,6,5,1,2;15,6,2,1,2;17,6,3,1,3;13,7,1,1,1;14,7,1,1,2;15,7,6,1,3;21,7,1,1,2;22,4,1,5,5;11,5,1,4,5;12,5,1,4,4;1,6,1,3,5;2,7,2,2,1;4,7,7,2,2;13,8,2,1,2;15,8,7,1,3;2,9,1,1,3;3,9,2,1,1;5,9,4,1,2;9,9,1,1,1;10,9,1,1,4;13,9,1,1,4;14,9,1,1,1;15,9,1,1,2;16,9,4,1,3;20,9,1,1,2;21,9,1,1,4;2,10,1,1,5;3,10,1,1,4;4,10,1,1,3;5,10,5,1,4;10,10,1,1,5;13,10,1,1,5;14,10,6,1,4;20,10,2,1,5;5,11,1,1,5;3,12,7,1,5;14,12,7,1,5;2,13,1,1,5;3,13,6,1,1;10,13,1,1,5;13,13,1,1,5;14,13,7,1,2;21,13,1,1,5;9,13,1,2,2;2,14,1,1,2;3,14,1,1,1;4,14,4,1,2;8,14,1,1,3;10,14,1,1,3;13,14,1,1,2;14,14,1,1,1;15,14,1,1,2;16,14,4,1,3;20,14,1,1,2;21,14,1,1,3;13,15,2,1,2;15,15,2,1,3;17,15,3,1,4;20,15,2,1,3;13,16,1,1,2;14,16,2,1,3;16,16,5,1,4;21,16,1,1,3;2,15,2,3,2;4,15,7,3,3;13,17,2,2,3;15,17,7,2,4;2,18,1,1,2;3,18,2,1,3;5,18,4,1,4;11,15,2,5,5;22,15,1,5,5;9,18,2,2,3;2,19,2,1,3;4,19,5,1,4;13,19,9,1,4;2,20,1,1,4;3,20,1,1,3;4,20,1,1,4;5,20,1,1,3;6,20,3,1,4;9,20,1,1,3;10,20,1,1,4;13,20,1,1,4;14,20,1,1,3;15,20,5,1,4;20,20,1,1,3;21,20,1,1,4;2,21,1,1,5;3,21,7,1,4;10,21,1,1,5;13,21,1,1,5;14,21,7,1,4;21,21,1,1,5;4,22,5,1,5;15,22,5,1,5"},
    terminal = {gw=24, gh=24, colors={{187,121,231},{161,85,217},{164,75,224},{136,73,205},{97,47,154},{49,29,82}}, data="2,2,2,1,4;4,2,10,1,2;14,2,7,1,4;21,2,1,1,5;2,3,19,1,1;21,3,1,1,2;4,4,12,1,4;16,4,4,1,5;20,4,2,1,1;5,5,14,1,6;19,5,1,1,5;2,4,2,3,1;20,5,1,2,2;5,6,15,1,6;6,7,1,1,5;7,7,1,1,4;8,7,12,1,6;1,4,1,5,4;6,8,1,1,4;7,8,1,1,1;8,8,1,1,2;9,8,11,1,6;5,7,1,3,6;6,9,1,1,5;7,9,2,1,1;9,9,1,1,4;10,9,10,1,6;5,10,2,1,6;7,10,1,1,5;8,10,2,1,1;10,10,1,1,4;11,10,9,1,6;21,5,1,7,1;8,11,1,1,5;9,11,2,1,1;11,11,1,1,5;12,11,8,1,6;4,5,1,8,5;5,11,3,2,6;8,12,1,1,4;9,12,1,1,1;10,12,1,1,2;11,12,9,1,6;21,12,1,1,2;3,7,1,7,2;4,13,3,1,6;7,13,1,1,5;8,13,2,1,2;10,13,10,1,6;4,14,2,1,6;6,14,1,1,5;7,14,2,1,2;9,14,3,1,6;12,14,6,1,5;2,7,1,9,1;18,14,2,2,6;4,15,3,1,6;7,15,1,1,4;8,15,3,1,6;11,15,1,1,5;12,15,1,1,2;13,15,2,1,1;15,15,1,1,2;16,15,1,1,3;17,15,1,1,4;4,16,9,1,6;13,16,4,1,5;17,16,3,1,6;20,7,1,12,4;21,13,1,6,3;3,14,1,5,4;4,17,16,2,6;22,3,1,17,5;1,9,1,11,5;2,16,1,4,2;3,19,19,1,4;2,20,1,1,5;3,20,1,1,4;4,20,5,1,2;9,20,11,1,3;20,20,1,1,4;21,20,1,1,5;3,21,18,1,5"},
    robot = {gw=24, gh=24, colors={{204,144,238},{168,103,223},{171,84,222},{147,83,216},{137,65,201},{44,22,86}}, data="11,1,2,1,5;10,2,1,1,5;13,2,1,1,5;11,2,2,2,1;10,3,1,1,2;13,3,1,1,2;11,4,1,1,1;12,4,1,1,2;10,4,1,2,5;13,4,1,2,5;11,5,2,2,4;5,6,6,1,5;13,6,6,1,5;4,7,1,1,5;5,7,14,1,1;19,7,1,1,5;4,8,1,1,2;5,8,6,1,1;11,8,9,1,2;4,9,12,1,1;16,9,4,1,2;3,9,1,2,5;4,10,3,1,1;7,10,10,1,5;17,10,3,1,2;2,11,2,1,2;6,11,2,1,5;8,11,1,1,4;9,11,1,1,5;14,11,2,1,5;16,11,1,1,6;17,11,1,1,5;18,11,2,1,2;21,11,1,1,4;4,11,2,2,1;3,12,1,1,2;6,12,1,1,6;7,12,1,1,5;8,12,2,1,1;14,12,2,1,1;21,12,1,1,1;10,11,4,3,6;16,12,1,2,5;17,12,1,2,6;18,12,1,2,2;19,12,1,2,4;3,13,1,1,4;4,13,1,1,2;5,13,1,1,1;6,13,2,1,5;8,13,1,1,1;9,13,1,1,2;14,13,2,1,2;2,12,1,3,1;21,13,1,2,2;7,14,10,1,6;4,14,3,2,2;17,14,3,2,4;2,15,1,1,2;7,15,1,1,1;8,15,5,1,2;13,15,3,1,4;16,15,1,1,2;20,9,1,8,5;1,11,1,6,5;22,11,1,6,5;3,14,1,3,5;21,15,1,2,4;2,16,1,1,3;4,16,9,1,2;13,16,5,1,4;18,16,1,1,5;2,17,2,1,5;8,17,8,1,5;16,17,1,1,4;17,17,2,1,5;20,17,2,1,5;19,16,1,3,4;4,17,1,2,2;5,17,3,2,4;3,18,1,1,5;8,18,11,1,5;20,18,1,1,5;4,19,11,1,4;15,19,5,1,5;4,20,1,1,5;5,20,1,1,3;6,20,12,1,4;18,20,1,1,3;19,20,1,1,5;5,21,14,1,5"},
    eye = {gw=24, gh=24, colors={{195,148,234},{167,99,223},{163,83,218},{118,56,181}}, data="11,4,2,1,4;7,5,2,1,4;9,5,1,1,2;10,5,4,1,1;14,5,1,1,2;15,5,2,1,4;6,6,1,1,4;7,6,10,1,1;17,6,1,1,4;4,7,1,1,4;5,7,1,1,2;6,7,3,1,1;9,7,1,1,3;10,7,5,1,4;15,7,1,1,2;16,7,2,1,1;18,7,1,1,3;19,7,1,1,4;3,8,1,1,4;4,8,3,1,1;7,8,3,1,4;10,8,1,1,2;11,8,2,1,1;13,8,1,1,2;14,8,3,1,4;17,8,3,1,2;20,8,1,1,4;2,9,1,1,4;3,9,1,1,2;4,9,1,1,1;5,9,1,1,2;6,9,1,1,4;8,9,1,1,4;9,9,2,1,1;11,9,4,1,2;15,9,1,1,4;17,9,1,1,4;18,9,2,1,2;20,9,1,1,3;21,9,1,1,4;2,10,1,1,2;3,10,1,1,1;4,10,1,1,2;5,10,1,1,4;8,10,1,1,3;9,10,3,1,1;12,10,2,1,4;18,10,1,1,4;19,10,1,1,3;20,10,1,1,2;21,10,1,1,3;2,11,1,1,1;3,11,1,1,2;8,11,2,1,2;10,11,1,1,3;11,11,3,1,4;16,11,1,1,4;20,11,1,1,3;21,11,1,1,2;14,10,1,3,2;15,10,1,3,3;1,11,1,2,4;4,11,1,2,4;19,11,1,2,4;22,11,1,2,4;2,12,1,1,2;3,12,1,1,1;8,12,2,1,3;10,12,4,1,4;20,12,2,1,2;2,13,1,1,4;3,13,2,1,2;5,13,1,1,4;9,13,1,1,2;10,13,1,1,3;11,13,2,1,4;13,13,2,1,2;18,13,1,1,4;19,13,2,1,3;21,13,1,1,4;8,13,1,2,4;15,13,1,2,4;3,14,1,1,4;4,14,2,1,2;6,14,1,1,4;9,14,1,1,3;10,14,1,1,2;11,14,1,1,3;12,14,2,1,2;14,14,1,1,3;17,14,1,1,4;18,14,2,1,3;20,14,1,1,4;3,15,2,1,4;5,15,2,1,2;7,15,4,1,4;11,15,2,1,3;13,15,4,1,4;17,15,2,1,3;19,15,2,1,4;5,16,1,1,4;6,16,1,1,3;7,16,2,1,2;9,16,6,1,4;15,16,3,1,3;18,16,1,1,4;6,17,2,1,4;8,17,8,1,3;16,17,2,1,4;8,18,8,1,4"},
    gear = {gw=24, gh=24, colors={{189,145,223},{179,105,229},{165,86,219},{156,77,217},{147,68,206},{94,45,157}}, data="10,1,1,1,5;11,1,2,1,3;13,1,1,1,5;10,2,1,1,2;11,2,1,1,1;12,2,1,1,2;14,2,1,1,5;13,2,1,2,1;5,3,2,1,6;9,3,1,1,5;11,3,2,1,2;14,3,1,1,6;17,3,2,1,6;10,3,1,2,1;4,4,1,1,5;5,4,2,1,1;7,4,1,1,4;8,4,1,1,5;9,4,1,1,2;11,4,4,1,2;15,4,2,1,5;17,4,1,1,2;18,4,1,1,1;19,4,1,1,5;4,5,1,1,1;5,5,2,1,2;7,5,2,1,1;9,5,11,1,2;3,5,1,2,6;20,5,1,2,6;4,6,11,1,2;15,6,4,1,3;19,6,1,1,2;6,7,3,1,2;9,7,2,1,1;11,7,2,1,3;13,7,3,1,2;18,7,1,1,2;4,7,1,2,5;5,7,1,2,1;16,7,1,2,3;17,7,1,2,4;19,7,1,2,5;6,8,2,1,2;8,8,1,1,1;9,8,1,1,3;10,8,1,1,6;13,8,1,1,6;14,8,1,1,5;15,8,1,1,1;18,8,1,1,3;2,9,2,1,6;4,9,4,1,2;8,9,1,1,3;9,9,1,1,5;15,9,1,1,5;19,9,1,1,2;20,9,2,1,6;16,9,1,2,2;17,9,2,2,4;2,10,3,1,1;5,10,2,1,2;7,10,1,1,1;15,10,1,1,6;19,10,1,1,3;20,10,1,1,2;21,10,1,1,3;22,10,1,1,6;3,11,2,1,2;5,11,1,1,3;6,11,2,1,2;16,11,4,1,4;20,11,1,1,5;21,11,1,1,4;22,11,1,1,5;2,11,1,2,1;3,12,1,1,2;4,12,3,1,3;16,12,2,1,4;18,12,2,1,5;20,12,2,1,4;1,10,1,4,6;8,10,1,4,6;7,12,1,2,2;15,12,1,2,6;22,12,1,2,6;2,13,1,1,5;3,13,1,1,3;4,13,1,1,2;5,13,2,1,3;16,13,1,1,2;17,13,1,1,4;18,13,1,1,5;19,13,2,1,4;21,13,1,1,5;3,14,1,1,6;4,14,1,1,5;5,14,1,1,3;6,14,1,1,4;7,14,1,1,3;8,14,1,1,2;9,14,1,1,6;14,14,1,1,6;15,14,1,1,4;16,14,1,1,3;17,14,3,1,5;20,14,1,1,6;6,15,2,1,4;8,15,1,1,3;9,15,1,1,2;10,15,4,1,6;14,15,2,1,3;16,15,2,1,5;18,15,1,1,4;4,15,1,2,6;5,15,1,2,2;19,15,1,2,6;6,16,1,1,4;7,16,1,1,5;8,16,2,1,4;10,16,2,1,2;12,16,1,1,3;13,16,1,1,2;14,16,1,1,4;15,16,4,1,5;4,17,1,1,3;5,17,1,1,4;6,17,13,1,5;3,17,1,2,6;19,17,1,2,4;20,17,1,2,6;4,18,2,1,4;6,18,1,1,5;7,18,2,1,3;9,18,1,1,4;10,18,5,1,5;15,18,2,1,4;17,18,2,1,5;4,19,1,1,6;5,19,2,1,4;7,19,3,1,6;10,19,1,1,4;11,19,2,1,5;14,19,1,1,5;15,19,2,1,6;17,19,1,1,5;18,19,1,1,4;19,19,1,1,6;13,19,1,2,4;5,20,2,1,6;9,20,1,1,6;10,20,3,1,5;17,20,2,1,6;14,20,1,2,6;10,21,1,1,6;11,21,2,1,4;13,21,1,1,5;10,22,4,1,6"},
    coins = {gw=24, gh=24, colors={{202,145,236},{181,109,233},{162,87,219},{155,72,214},{122,60,193},{64,29,111}}, data="11,1,7,1,5;9,2,1,1,5;10,2,1,1,3;11,2,6,1,1;17,2,1,1,2;18,2,1,1,3;19,2,2,1,5;7,3,1,1,5;8,3,1,1,3;9,3,1,1,1;10,3,2,1,2;12,3,2,1,1;14,3,2,1,2;16,3,3,1,3;19,3,2,1,2;21,3,1,1,5;7,4,1,1,4;8,4,1,1,1;9,4,1,1,2;10,4,2,1,1;12,4,6,1,2;18,4,1,1,3;19,4,1,1,4;20,4,1,1,2;21,4,1,1,3;22,4,1,2,5;7,5,1,1,3;8,5,2,1,1;10,5,7,1,2;17,5,3,1,3;20,5,2,1,2;7,6,1,1,5;8,6,3,1,1;11,6,6,1,2;17,6,1,1,3;18,6,3,1,2;21,6,2,1,5;7,7,2,1,5;9,7,1,1,3;10,7,8,1,1;18,7,1,1,2;19,7,1,1,4;20,7,1,1,5;21,7,1,1,6;22,7,1,1,5;4,8,2,1,5;6,8,1,1,4;7,8,4,1,3;11,8,1,1,4;12,8,1,1,5;13,8,2,1,4;15,8,3,1,5;18,8,2,1,6;20,8,3,1,5;3,9,1,1,5;4,9,1,1,2;5,9,3,1,1;8,9,4,1,2;12,9,1,1,1;13,9,1,1,2;14,9,2,1,5;16,9,2,1,6;18,9,1,1,5;19,9,2,1,4;21,9,2,1,5;2,10,1,1,4;3,10,1,1,1;4,10,2,1,2;6,10,3,1,1;9,10,2,1,2;11,10,3,1,3;14,10,1,1,2;15,10,1,1,3;16,10,1,1,5;17,10,1,1,4;18,10,5,1,5;2,11,1,1,1;3,11,1,1,2;4,11,1,1,1;5,11,6,1,2;11,11,4,1,3;15,11,1,1,2;16,11,4,1,5;20,11,1,1,6;21,11,2,1,5;1,11,1,2,5;2,12,3,1,1;5,12,5,1,2;10,12,4,1,3;14,12,2,1,2;16,12,1,1,5;17,12,3,1,6;20,12,1,1,5;21,12,1,1,4;22,12,1,1,5;1,13,2,1,5;3,13,4,1,1;7,13,8,1,2;15,13,1,1,5;16,13,1,1,6;17,13,6,1,5;1,14,3,1,5;4,14,1,1,4;5,14,1,1,2;6,14,5,1,1;11,14,1,1,2;12,14,1,1,3;13,14,1,1,5;14,14,1,1,6;15,14,2,1,5;17,14,1,1,4;18,14,3,1,5;21,14,1,1,6;1,15,1,1,5;2,15,1,1,2;3,15,1,1,3;4,15,7,1,5;11,15,3,1,6;14,15,1,1,5;15,15,1,1,4;16,15,4,1,5;20,15,1,1,6;1,16,2,1,5;3,16,1,1,2;6,16,1,1,2;7,16,2,1,3;9,16,1,1,4;10,16,1,1,5;11,16,3,1,4;14,16,2,1,5;16,16,1,1,6;17,16,1,1,5;4,16,2,2,1;1,17,3,1,5;6,17,2,1,2;8,17,1,1,3;9,17,2,1,4;11,17,4,1,5;15,17,2,1,6;1,18,1,1,6;2,18,1,1,2;3,18,1,1,4;4,18,9,1,5;13,18,1,1,6;14,18,1,1,5;15,18,1,2,4;16,18,1,2,5;1,19,1,1,5;2,19,1,1,4;3,19,1,1,2;5,19,1,1,2;6,19,1,1,3;7,19,8,1,5;4,19,1,2,1;2,20,1,1,5;3,20,1,1,4;5,20,3,1,2;8,20,2,1,3;10,20,1,1,4;11,20,5,1,5;3,21,3,1,5;6,21,3,1,4;9,21,6,1,5;7,22,1,1,5;8,22,2,1,6;10,22,2,1,5"},
    chevron = {gw=24, gh=24, colors={{185,159,220},{174,104,228},{152,84,219},{130,61,194}}, data="2,5,3,1,4;19,5,3,1,4;2,6,3,1,1;5,6,1,1,4;18,6,1,1,4;19,6,3,1,1;3,7,2,1,2;5,7,1,1,1;6,7,1,1,4;17,7,1,1,4;18,7,1,1,1;19,7,3,1,2;1,6,1,3,4;22,6,1,3,4;2,7,1,2,1;3,8,3,1,2;6,8,1,1,1;7,8,1,1,4;16,8,1,1,4;17,8,1,1,1;18,8,1,1,2;19,8,2,1,3;21,8,1,1,2;2,9,1,1,4;3,9,1,1,1;4,9,3,1,2;7,9,1,1,1;8,9,1,1,4;15,9,1,1,4;16,9,1,1,1;17,9,1,1,2;18,9,2,1,3;20,9,1,1,2;21,9,1,1,4;3,10,1,1,4;4,10,4,1,2;8,10,1,1,1;9,10,1,1,4;14,10,1,1,4;15,10,2,1,2;17,10,2,1,3;19,10,1,1,2;20,10,2,1,4;4,11,1,1,4;5,11,5,1,2;10,11,2,1,4;13,11,1,1,4;14,11,1,1,2;15,11,3,1,3;18,11,1,1,2;19,11,2,1,4;5,12,1,1,4;6,12,2,1,2;8,12,2,1,3;10,12,1,1,2;11,12,2,1,4;13,12,1,1,2;14,12,3,1,3;17,12,1,1,2;18,12,2,1,4;6,13,1,1,4;7,13,1,1,2;8,13,3,1,3;11,13,2,1,2;13,13,3,1,3;16,13,1,1,2;17,13,1,1,4;7,14,1,1,4;8,14,1,1,2;9,14,6,1,3;15,14,1,1,2;16,14,1,1,4;8,15,1,1,4;9,15,1,1,2;10,15,1,1,3;11,15,2,1,4;13,15,2,1,3;15,15,1,1,4;9,16,1,1,4;10,16,2,1,3;12,16,1,1,4;13,16,1,1,3;14,16,1,1,4;10,17,1,1,4;11,17,2,1,3;13,17,1,1,4;11,18,2,1,4"},
    corner = {gw=50, gh=42, colors={{175,94,231},{171,85,229},{165,76,235},{128,65,197},{79,46,142}}, data="6,1,22,1,3;28,1,19,1,4;5,2,22,1,3;46,2,2,1,4;4,3,3,1,3;47,3,2,1,4;3,4,3,1,3;48,4,2,2,4;2,5,3,1,3;7,5,2,1,4;9,5,12,1,5;21,5,22,1,4;43,5,5,1,5;1,6,3,1,3;6,6,1,1,4;7,6,19,1,5;26,6,7,1,4;33,6,1,1,2;34,6,1,1,1;36,6,4,1,1;41,6,1,1,4;42,6,5,1,5;5,7,1,1,4;6,7,20,1,5;26,7,6,1,4;32,7,1,1,2;33,7,1,1,1;35,7,4,1,1;41,7,5,1,5;40,7,1,2,4;5,8,18,1,5;23,8,8,1,4;31,8,1,1,2;32,8,1,1,1;34,8,4,1,1;41,8,4,1,5;5,9,7,1,5;12,9,1,1,4;13,9,10,1,3;23,9,9,1,1;34,9,3,1,1;40,9,4,1,4;5,10,6,1,5;11,10,1,1,4;5,11,5,1,5;10,11,1,1,4;9,12,1,1,4;5,12,4,5,5;4,8,1,11,4;5,17,3,2,5;8,17,1,7,4;6,19,2,5,5;4,19,2,6,4;6,24,1,1,5;7,24,1,1,4;1,7,2,19,3;8,24,1,2,2;4,25,4,2,4;1,26,1,1,3;8,26,1,1,1;4,27,3,1,4;7,27,1,2,1;4,28,2,1,4;6,28,1,1,3;4,29,1,1,4;5,29,1,1,3;6,29,1,1,2;8,29,1,1,3;4,30,2,1,4;7,30,1,1,3;8,30,1,1,4;4,31,3,1,4;7,31,2,1,5;4,32,2,1,4;6,32,3,1,5;5,33,4,1,5;5,34,3,1,5;8,34,1,1,4;5,35,2,1,5;7,35,1,1,4;4,33,1,4,4;5,36,1,1,5;6,36,1,1,4;1,27,1,12,4;4,37,2,3,4;2,39,1,1,4;3,40,3,1,4;4,41,1,1,4"},
}
local function drawArt(holder, key)
    local a = ART[key]
    for x, y, w, h, c in string.gmatch(a.data, "(%d+),(%d+),(%d+),(%d+),(%d+)") do
        local rgb = a.colors[tonumber(c)]
        local cell = Instance.new("Frame")
        cell.Name = "Px"
        cell.BorderSizePixel = 0
        cell.BackgroundColor3 = Color3.fromRGB(rgb[1], rgb[2], rgb[3])
        cell.Position = UDim2.fromScale(x / a.gw, y / a.gh)
        cell.Size = UDim2.new(w / a.gw, 0.3, h / a.gh, 0.3)
        cell.Parent = holder
    end
end

local function pngIcon(parent, key, position, size)
    local holder = make("Frame", {Name = "Icon", BackgroundTransparency = 1,
        Position = position, Size = UDim2.fromOffset(size, size)}, parent)
    local function set(newKey)
        holder:ClearAllChildren()
        if ART[newKey] then
            drawArt(holder, newKey)
        else
            local id = string.match(tostring(newKey), "%d+")
            if id then
                make("ImageLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
                    Image = "rbxassetid://" .. id, ScaleType = Enum.ScaleType.Fit}, holder)
            end
        end
    end
    set(key)
    return holder, set
end

local Motion = {
    Speed = 1,
    Enabled = true,
    Reduced = false,
    Config = {},
    ActiveTweens = {},
    ActiveTweenOwners = setmetatable({}, {__mode = "k"}),
    ActiveTweenByObject = setmetatable({}, {__mode = "k"}),
    PresetName = "Default",
    Preset = {DurationMultiplier = 1, Enabled = true},
}

local function getOwningScreenGui(object)
    if not object then return nil end
    local ok, screen = pcall(function()
        if object:IsA("ScreenGui") then return object end
        return object:FindFirstAncestorOfClass("ScreenGui")
    end)
    return ok and screen or nil
end

local function cancelTweensForGui(gui)
    if not gui then return 0 end
    local cancelled = 0
    local pending = {}
    for activeTween, owner in pairs(Motion.ActiveTweenOwners) do
        if owner == gui then table.insert(pending, activeTween) end
    end
    for _, activeTween in ipairs(pending) do
        pcall(function() activeTween:Cancel() end)
        Motion.ActiveTweens[activeTween] = nil
        Motion.ActiveTweenOwners[activeTween] = nil
        -- Remove the weak object mapping immediately; Completed may not fire
        -- after cancellation in every runtime.
        for object, mappedTween in pairs(Motion.ActiveTweenByObject) do
            if mappedTween == activeTween then
                Motion.ActiveTweenByObject[object] = nil
            end
        end
        cancelled += 1
    end
    return cancelled
end

local function resolveEnum(enumType, value, fallback)
    if typeof(value) == "EnumItem" then return value end
    if type(value) == "string" then
        local ok, result = pcall(function() return enumType[value] end)
        if ok and result then return result end
    end
    return fallback
end

local function resolveTweenConfig(category, fallbackDuration)
    local config = {}
    local function merge(source)
        if type(source) == "table" then
            for key, value in pairs(source) do config[key] = value end
        end
    end
    -- Precedence: built-in defaults -> category preset -> selected global preset -> user default -> user category.
    merge(BollUI._animationPresets and BollUI._animationPresets.Default)
    if category then merge(BollUI._animationPresets and BollUI._animationPresets[category]) end
    merge(Motion.Preset)
    merge(Motion.Config.Default)
    if category then merge(Motion.Config[category]) end
    if config.Duration == nil then config.Duration = fallbackDuration or 0.18 end
    if config.Enabled == nil then config.Enabled = true end
    return config
end

local function tween(object, duration, properties, category)
    if not object or not properties then return nil end
    local objectOk, parent = pcall(function() return object.Parent end)
    if not objectOk or parent == nil then return nil end

    local config = resolveTweenConfig(category, duration)
    local enabled = Motion.Enabled and config.Enabled ~= false and Motion.Preset.Enabled ~= false
    local multiplier = math.clamp(tonumber(config.DurationMultiplier) or 1, 0.05, 5)
    local baseDuration = math.max(0, tonumber(config.Duration) or duration or 0.18)
    local actualDuration = enabled and (Motion.Reduced and 0.06 or (baseDuration * multiplier / math.max(0.1, Motion.Speed))) or 0
    local style = resolveEnum(Enum.EasingStyle, config.EasingStyle, Enum.EasingStyle.Quart)
    local direction = resolveEnum(Enum.EasingDirection, config.EasingDirection, Enum.EasingDirection.Out)
    local delayTime = enabled and math.clamp(tonumber(config.Delay) or 0, 0, 10) or 0
    local info = TweenInfo.new(actualDuration, style, direction, 0, false, delayTime)

    -- Prevent competing tweens on the same instance from fighting over properties.
    local previous = Motion.ActiveTweenByObject[object]
    if previous then
        pcall(function() previous:Cancel() end)
        Motion.ActiveTweens[previous] = nil
        Motion.ActiveTweenOwners[previous] = nil
        if Motion.ActiveTweenByObject[object] == previous then
            Motion.ActiveTweenByObject[object] = nil
        end
    end

    local ok, tw = pcall(TweenService.Create, TweenService, object, info, properties)
    if not ok then return nil end
    Motion.ActiveTweens[tw] = true
    Motion.ActiveTweenOwners[tw] = getOwningScreenGui(object)
    Motion.ActiveTweenByObject[object] = tw
    local completedConnection
    completedConnection = tw.Completed:Connect(function()
        Motion.ActiveTweens[tw] = nil
        Motion.ActiveTweenOwners[tw] = nil
        if Motion.ActiveTweenByObject[object] == tw then
            Motion.ActiveTweenByObject[object] = nil
        end
        if completedConnection then
            completedConnection:Disconnect()
            completedConnection = nil
        end
    end)
    tw:Play()
    return tw
end

local function label(parent, text, size, color, font)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(text or ""),
        TextColor3 = color,
        TextSize = size or 14,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, 20),
        TextWrapped = true,
    }, parent)
end

local function button(parent, text, theme, height)
    local b = make("TextButton", {
        AutoButtonColor = false,
        BackgroundColor3 = theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, height or 38),
        Text = text or "",
        TextColor3 = theme.Text,
        TextSize = 13,
        Font = Enum.Font.GothamMedium,
    }, parent)
    corner(b, 8)
    local outline = stroke(b, theme.Stroke, 0.2)
    b.MouseEnter:Connect(function()
        tween(outline, 0.14, {Color = theme.Accent, Transparency = 0}, "ButtonHover")
    end)
    b.MouseLeave:Connect(function()
        tween(outline, 0.14, {Color = theme.Stroke, Transparency = 0.2}, "ButtonHover")
    end)
    return b
end

function BollUI:Notify(title, message, duration, options)
    if not self.Screen or not self.Screen.Parent then return end
    options = options or {}
    local t = self.Theme
    local life = math.max(1.2, tonumber(duration) or 3.2)
    self._notifications = self._notifications or {}
    local performanceOptions = self._performanceOptions or {}
    local notificationLimit = math.clamp(math.floor(tonumber(performanceOptions.MaxNotifications) or 6), 1, 20)
    while #self._notifications >= notificationLimit do
        local oldest = table.remove(self._notifications, 1)
        if oldest then pcall(function() oldest:Destroy() end) end
    end
    local stackIndex = #self._notifications
    local toast = make("Frame", {
        Name = "BollNotification",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 360, 1, -(94 + stackIndex * 88)),
        Size = UDim2.fromOffset(320, 76),
        BackgroundColor3 = t.Panel,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, self.Screen)
    table.insert(self._notifications, toast)
    self._history = self._history or {}
    table.insert(self._history, tostring(title or "Boll UI") .. ": " .. tostring(message or ""))
    if #self._history > 30 then table.remove(self._history, 1) end
    if self._onNotify then task.defer(self._onNotify) end
    corner(toast, 13)
    stroke(toast, options.Color or t.Accent, 0.18)

    local rail = make("Frame", {
        BackgroundColor3 = options.Color or t.Accent,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 4, 1, -18),
        Position = UDim2.fromOffset(9, 9),
    }, toast)
    corner(rail, 3)

    pngIcon(toast, "bell", UDim2.fromOffset(20, 9), 22)

    local titleLabel = label(toast, title or "Boll UI", 13, t.Text, Enum.Font.GothamMedium)
    titleLabel.Position = UDim2.fromOffset(48, 10)
    titleLabel.Size = UDim2.new(1, -60, 0, 20)

    local msg = label(toast, message or "", 11, t.Muted)
    msg.Position = UDim2.fromOffset(22, 35)
    msg.Size = UDim2.new(1, -34, 0, 26)

    local progressBack = make("Frame", {
        BackgroundColor3 = t.Panel2,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 22, 1, -7),
        Size = UDim2.new(1, -34, 0, 2),
    }, toast)
    corner(progressBack, 2)
    local progress = make("Frame", {
        BackgroundColor3 = options.Color or t.Accent,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
    }, progressBack)
    corner(progress, 2)

    tween(toast, 0.32, {Position = UDim2.new(1, -18, 1, -(94 + stackIndex * 88))}, "NotificationIn")
    tween(progress, life, {Size = UDim2.new(0, 0, 1, 0)}, "NotificationTimer")

    task.delay(life, function()
        if toast and toast.Parent then
            tween(toast, 0.22, {Position = UDim2.new(1, 360, 1, toast.Position.Y.Offset)}, "NotificationOut")
            task.delay(0.24, function()
                if toast then toast:Destroy() end
                for i, item in ipairs(self._notifications or {}) do
                    if item == toast then
                        table.remove(self._notifications, i)
                        break
                    end
                end
                for i, item in ipairs(self._notifications or {}) do
                    if item and item.Parent then
                        tween(item, 0.2, {Position = UDim2.new(1, -18, 1, -(94 + (i - 1) * 88))}, "NotificationReflow")
                    end
                end
            end)
        end
    end)
    return toast
end

function BollUI:RegisterTheme(name, values)
    assert(type(name) == "string" and name ~= "", "Theme name must be a non-empty string")
    assert(type(values) == "table", "Theme values must be a table")
    local theme = {}
    for key, defaultValue in pairs(Themes.Midnight) do
        theme[key] = values[key] ~= nil and values[key] or defaultValue
    end
    Themes[name] = theme
    return theme
end

function BollUI:GetTheme(name)
    return Themes[name or self.ThemeName]
end

function BollUI:GetThemes()
    local names = {}
    for name in pairs(Themes) do table.insert(names, name) end
    table.sort(names)
    return names
end

function BollUI:SetTheme(name)
    local selected = Themes[name]
    if not selected then return false end
    self.ThemeName = name
    self.Theme = selected
    if self._onThemeChanged then self._onThemeChanged() end
    self:Notify("Boll UI", "Theme selected: " .. name, 2)
    return true
end

-- Profile system: serializes registered UI control values to JSON strings.
-- The caller decides where/how to store the returned string in their own game.
function BollUI:RegisterControl(controlId, control)
    assert(type(controlId) == "string" and controlId ~= "", "Control ID is required")
    self._controls = self._controls or {}
    self._seenIds = self._seenIds or {}
    self._seenIds[controlId] = (self._seenIds[controlId] or 0) + 1
    if self._seenIds[controlId] > 1 then
        warn("[Boll UI] Duplicate control ID '" .. controlId .. "'; profile registration uses the latest control.")
    end
    self._controls[controlId] = control
end

function BollUI:CaptureProfile()
    local data = {
        Library = "Boll UI",
        Version = self.Version or "4.1.0",
        Theme = self.ThemeName or "Terra",
        Controls = {},
    }
    for id, control in pairs(self._controls or {}) do
        if type(control.Get) == "function" then
            local ok, value = pcall(control.Get)
            if ok then data.Controls[id] = value end
        end
    end
    return data
end

function BollUI:ExportProfile()
    local HttpService = game:GetService("HttpService")
    local ok, result = pcall(function()
        return HttpService:JSONEncode(self:CaptureProfile())
    end)
    if not ok then
        return nil, tostring(result)
    end
    return result
end

function BollUI:ImportProfile(jsonText)
    local HttpService = game:GetService("HttpService")
    local ok, data = pcall(function()
        return HttpService:JSONDecode(jsonText)
    end)
    if not ok or type(data) ~= "table" or type(data.Controls) ~= "table" then
        return false, "Invalid Boll UI profile"
    end
    if data.Library ~= nil and data.Library ~= "Boll UI" then
        return false, "Profile belongs to a different library"
    end
    if data.Controls == nil then return false, "Profile has no Controls table" end
    if data.Theme and Themes[data.Theme] then
        self:SetTheme(data.Theme)
    end
    local applied, skipped = 0, 0
    for id, value in pairs(data.Controls) do
        local control = self._controls and self._controls[id]
        if control and type(control.Set) == "function" then
            local success = pcall(control.Set, control, value)
            if success then applied = applied + 1 else skipped = skipped + 1 end
        else
            skipped = skipped + 1
        end
    end
    return true, {Applied = applied, Skipped = skipped}
end

function BollUI:CreateProfile(name)
    local profile = self:CaptureProfile()
    profile.Name = tostring(name or "Default")
    self._profiles = self._profiles or {}
    self._profiles[profile.Name] = profile
    return profile
end

function BollUI:LoadProfile(name)
    local profile = self._profiles and self._profiles[name]
    if not profile then return false, "Profile not found" end
    if profile.Theme and self.Themes[profile.Theme] then self:SetTheme(profile.Theme) end
    local applied = 0
    for id, value in pairs(profile.Controls or {}) do
        local control = self._controls and self._controls[id]
        if control and type(control.Set) == "function" then
            local ok = pcall(control.Set, control, value)
            if ok then applied = applied + 1 end
        end
    end
    return true, applied
end

function BollUI:DeleteProfile(name)
    if not self._profiles or not self._profiles[name] then return false end
    self._profiles[name] = nil
    return true
end

function BollUI:GetProfiles()
    local names = {}
    for name in pairs(self._profiles or {}) do table.insert(names, name) end
    table.sort(names)
    return names
end

function BollUI:SetMotion(options)
    if options ~= nil and type(options) ~= "table" then
        return false, "SetMotion expects an options table"
    end
    options = options or {}
    if options.Enabled ~= nil and type(options.Enabled) ~= "boolean" then
        return false, "Enabled must be a boolean"
    end
    if options.Reduced ~= nil and type(options.Reduced) ~= "boolean" then
        return false, "Reduced must be a boolean"
    end
    if options.Speed ~= nil then
        local speed = tonumber(options.Speed)
        if not speed or speed ~= speed or speed == math.huge or speed == -math.huge then
            return false, "Speed must be a finite number"
        end
        Motion.Speed = math.clamp(speed, 0.1, 5)
    end
    if options.Enabled ~= nil then
        self:SetAnimationsEnabled(options.Enabled)
    end
    if options.Reduced ~= nil then Motion.Reduced = options.Reduced end
    return {
        Enabled = Motion.Enabled,
        Reduced = Motion.Reduced,
        Speed = Motion.Speed,
    }
end

function BollUI:GetMotion()
    return {Enabled = Motion.Enabled, Reduced = Motion.Reduced, Speed = Motion.Speed}
end

function BollUI:SetBranding(name, subtitle)
    self.BrandName = tostring(name or "Boll UI")
    self.BrandSubtitle = tostring(subtitle or "Custom Interface Library")
end

function BollUI:GetRuntimeInfo()
    local parent, parentKind = resolveGuiParent()
    return {
        Runtime = detectRuntimeName(),
        GuiParent = parentKind,
        HasLocalPlayer = getCurrentLocalPlayer() ~= nil,
        HasCoreGui = CoreGui ~= nil,
        HasHiddenGui = parentKind == "HiddenGui",
        Platform = (UserInputService.TouchEnabled and UserInputService.MouseEnabled) and "Hybrid"
            or (UserInputService.TouchEnabled and "Touch")
            or (UserInputService.MouseEnabled and "Desktop")
            or "Unknown",
    }
end


-- Compatibility Engine (read-only): reports available Roblox services and
-- optional runtime capabilities. It deliberately performs no writes, input
-- synthesis, remote calls, or game/player state changes.
local function compatibilityService(name)
    local ok, service = pcall(function()
        return game:GetService(name)
    end)
    if ok and service ~= nil then
        return {Available = true, Service = service}
    end
    return {Available = false, Reason = ok and "Service unavailable" or tostring(service)}
end

local getOptionalRuntimeFunction -- defined below

local function compatibilityFunction(name)
    local fn = getOptionalRuntimeFunction(name)
    return type(fn) == "function"
end

function BollUI:GetCompatibilityReport()
    local services = {}
    local requiredServices = {
        "Players", "TweenService", "UserInputService",
        "RunService", "GuiService", "HttpService",
    }
    for _, serviceName in ipairs(requiredServices) do
        local result = compatibilityService(serviceName)
        services[serviceName] = {Available = result.Available, Reason = result.Reason}
    end

    local playerGuiAvailable = false
    local currentPlayer = getCurrentLocalPlayer()
    if currentPlayer then
        local ok, playerGui = pcall(function()
            return currentPlayer:FindFirstChildOfClass("PlayerGui")
        end)
        playerGuiAvailable = ok and playerGui ~= nil
    end

    local hiddenGuiAvailable = compatibilityFunction("gethui")
        or compatibilityFunction("get_hidden_gui")
    local screenGuiOk, screenGuiAvailable = pcall(function()
        local probe = Instance.new("ScreenGui")
        probe:Destroy()
        return true
    end)
    local gui = {
        ScreenGui = screenGuiOk and screenGuiAvailable == true,
        CoreGui = CoreGui ~= nil,
        PlayerGui = playerGuiAvailable,
        HiddenGuiParent = hiddenGuiAvailable,
        PreferredParent = select(2, resolveGuiParent()),
    }

    local input = {
        UserInputService = services.UserInputService.Available,
        TouchEnabled = false,
        MouseEnabled = false,
        KeyboardEnabled = false,
        GamepadEnabled = false,
        ActivationEvent = "GuiButton.Activated",
    }
    if services.UserInputService.Available then
        local ok, touch, mouse, keyboard, gamepad = pcall(function()
            return UserInputService.TouchEnabled, UserInputService.MouseEnabled,
                UserInputService.KeyboardEnabled, UserInputService.GamepadEnabled
        end)
        if ok then
            input.TouchEnabled, input.MouseEnabled = touch == true, mouse == true
            input.KeyboardEnabled, input.GamepadEnabled = keyboard == true, gamepad == true
        end
    end
    input.Platform = (input.TouchEnabled and input.MouseEnabled) and "Hybrid"
        or (input.TouchEnabled and "Touch")
        or (input.MouseEnabled and "Desktop")
        or (input.GamepadEnabled and "Gamepad")
        or "Unknown"

    local storageFunctions = {
        readfile = compatibilityFunction("readfile"),
        writefile = compatibilityFunction("writefile"),
        isfile = compatibilityFunction("isfile"),
        makefolder = compatibilityFunction("makefolder"),
        isfolder = compatibilityFunction("isfolder"),
        delfile = compatibilityFunction("delfile"),
        listfiles = compatibilityFunction("listfiles"),
    }
    local storage = {
        HttpServiceJSON = services.HttpService.Available,
        ProfileAdapterConfigured = type(self._profileStorage) == "table",
        OptionalFileFunctions = storageFunctions,
        FileAdapterAvailable = storageFunctions.readfile
            and storageFunctions.writefile and storageFunctions.delfile,
    }

    local animation = {
        TweenService = services.TweenService.Available,
        Create = false,
        PlaybackState = false,
        EnumEasingStyles = false,
        ReducedMotionSetting = type(self.GetMotion) == "function",
    }
    if services.TweenService.Available then
        local createOk, createAvailable = pcall(function()
            return type(TweenService.Create) == "function"
        end)
        local stateOk, stateAvailable = pcall(function()
            return Enum.PlaybackState.Completed ~= nil
        end)
        local easingOk, easingAvailable = pcall(function()
            return Enum.EasingStyle.Quad ~= nil
        end)
        animation.Create = createOk and createAvailable == true
        animation.PlaybackState = stateOk and stateAvailable == true
        animation.EnumEasingStyles = easingOk and easingAvailable == true
    end

    local runtime = {
        Name = detectRuntimeName(),
        IsStudio = false,
        IsClient = false,
    }
    local runService = compatibilityService("RunService")
    if runService.Available then
        pcall(function()
            runtime.IsStudio = runService.Service:IsStudio()
            runtime.IsClient = runService.Service:IsClient()
        end)
    end

    local warnings = {}
    local missingOptional = {}
    local function warnIfMissing(label, available)
        if not available then
            table.insert(missingOptional, label)
            table.insert(warnings, label .. " is unavailable; related optional features may be limited.")
        end
    end
    warnIfMissing("Hidden GUI parent API", gui.HiddenGuiParent)
    warnIfMissing("Persistent file storage APIs", storage.FileAdapterAvailable)
    warnIfMissing("Gamepad input", input.GamepadEnabled)
    warnIfMissing("TweenService", animation.TweenService)

    local requiredAvailable = true
    for _, item in pairs(services) do
        if not item.Available then requiredAvailable = false end
    end

    return {
        Version = self.Version,
        Runtime = runtime,
        TargetProfiles = {
            DeltaAndroid = "Best-effort capability profile; exact runtime version is not identified or certified.",
            XenoWindows = "Best-effort capability profile; exact runtime version is not identified or certified.",
        },
        Overall = requiredAvailable and "Core services available" or "Some required services unavailable",
        RequiredServices = services,
        GUI = gui,
        Input = input,
        Storage = storage,
        Animation = animation,
        OptionalCapabilities = {
            IdentifyExecutor = compatibilityFunction("identifyexecutor"),
            HiddenGuiParent = gui.HiddenGuiParent,
            FileStorage = storage.FileAdapterAvailable,
        },
        MissingOptionalCapabilities = missingOptional,
        Warnings = warnings,
        Safety = {
            ReadOnly = true,
            MutatesGameState = false,
            SendsNetworkRequests = false,
            SynthesizesInput = false,
        },
    }
end

local WIN_W, WIN_H = 680, 440

local Window = {}
Window.__index = Window
local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section

-- The potato from the supplied PNG.
local function potatoLogo(parent, position, size)
    local holder = pngIcon(parent, "potato", position, size)
    holder.Name = "PotatoLogo"
    return holder
end

local CREDIT_NAMES = {"Kokofanto337", "kokofanto339", "hojshreka"}

local function headshot(userId)
    return "rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=150&h=150"
end

local function buildCredits(window, t)
    local tab = window:CreateTab("Credits", "coins")
    local section = tab:CreateSection("Developers", "Full")
    for _, userName in ipairs(CREDIT_NAMES) do
        local card = make("Frame", {Name = "CreditCard", BackgroundColor3 = t.Panel2,
            BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 62)}, section.Frame)
        corner(card, 10)
        stroke(card, t.Stroke, 0.3)
        local avatar = make("ImageLabel", {BackgroundColor3 = t.Panel, BorderSizePixel = 0,
            Position = UDim2.fromOffset(8, 7), Size = UDim2.fromOffset(48, 48), Image = ""}, card)
        corner(avatar, 24)
        stroke(avatar, t.Accent, 0.1)
        local nameLabel = label(card, userName, 14, t.Text, Enum.Font.GothamMedium)
        nameLabel.Position = UDim2.fromOffset(68, 11)
        nameLabel.Size = UDim2.new(1, -80, 0, 20)
        local status = label(card, "Boll UI contributor", 11, t.Muted)
        status.Position = UDim2.fromOffset(68, 33)
        status.Size = UDim2.new(1, -80, 0, 18)
        task.spawn(function()
            local ok, userId = pcall(function() return Players:GetUserIdFromNameAsync(userName) end)
            if ok and userId and avatar.Parent then avatar.Image = headshot(userId) end
        end)
    end
end

-- Boll UI Doctor: every reported issue comes from a check run on the live UI.
local function installDoctor(window, gui, t, root, scale)
    local library = window.Library
    local issues, selected, previewed = {}, nil, nil
    local history = {}
    local scanning, watching, pending = false, false, false
    local checksRun = 0

    local panel = make("Frame", {
        Name = "BollDoctor",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(520, 430),
        BackgroundColor3 = t.Panel,
        BorderSizePixel = 0,
        Visible = false,
        Active = true,
        ZIndex = 60,
    }, gui)
    corner(panel, 15)
    stroke(panel, t.Accent, 0.15)
    local panelScale = make("UIScale", {Scale = 1}, panel)

    potatoLogo(panel, UDim2.fromOffset(12, 10), 30)
    local heading = label(panel, "Boll UI Doctor", 16, t.Text, Enum.Font.GothamMedium)
    heading.Position = UDim2.fromOffset(50, 14)
    heading.Size = UDim2.fromOffset(200, 22)
    local status = label(panel, "Not scanned", 13, t.Muted, Enum.Font.GothamMedium)
    status.Position = UDim2.fromOffset(366, 14)
    status.Size = UDim2.fromOffset(98, 22)
    status.TextXAlignment = Enum.TextXAlignment.Right

    local function act(text, x, y, w)
        local b = button(panel, text, t, 30)
        b.Position = UDim2.fromOffset(x, y)
        b.Size = UDim2.fromOffset(w, 30)
        b.TextSize = 12
        return b
    end
    local close = act("×", 472, 10, 36)
    local lock = act(library.FloatLocked and "Position locked" or "Lock Position", 208, 10, 150)
    lock.Activated:Connect(function()
        library.FloatLocked = not library.FloatLocked
        lock.Text = library.FloatLocked and "Position locked" or "Lock Position"
    end)
    local run = act("Run Diagnostics", 12, 50, 180)
    local again = act("Scan Again", 198, 50, 150)
    local watch = act("Watch: Off", 354, 50, 154)

    local rail = make("Frame", {
        BackgroundColor3 = t.Panel2, BorderSizePixel = 0,
        Position = UDim2.fromOffset(12, 88), Size = UDim2.fromOffset(496, 4),
    }, panel)
    local fill = make("Frame", {
        BackgroundColor3 = t.Accent, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1),
    }, rail)
    local summary = label(panel, "Press Run Diagnostics.", 11, t.Muted)
    summary.Position = UDim2.fromOffset(12, 96)
    summary.Size = UDim2.fromOffset(496, 18)

    local function scroller(y, h)
        local s = make("ScrollingFrame", {
            BackgroundColor3 = t.Background, BorderSizePixel = 0,
            Position = UDim2.fromOffset(12, y), Size = UDim2.fromOffset(496, h),
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 4, ScrollBarImageColor3 = t.Accent,
        }, panel)
        make("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, s)
        return s
    end
    local list = scroller(118, 150)
    local detail = scroller(274, 108)
    local detailText = label(detail, "Select an issue to see its cause.", 11, t.Text)
    detailText.Size = UDim2.new(1, -10, 0, 20)
    detailText.TextYAlignment = Enum.TextYAlignment.Top

    local previewButton = act("Preview Fix", 12, 390, 160)
    local applyButton = act("Apply Fix", 180, 390, 160)
    local undoButton = act("Undo", 348, 390, 160)

    local function enable(b, on)
        b.Active = on
        b.TextTransparency = on and 0 or 0.55
    end
    local function refreshButtons()
        enable(previewButton, selected ~= nil and selected.Fix ~= nil)
        enable(applyButton, previewed ~= nil and previewed == selected)
        enable(undoButton, #history > 0)
    end

    local function describe(issue)
        return "[" .. issue.Severity .. "] " .. issue.Component
            .. "\nCause: " .. issue.Cause
            .. "\nHow to fix: " .. issue.Advice
            .. (issue.Fix and "\nSafe Fix is available." or "\nManual fix only.")
    end

    local function nameOf(object)
        local parts, current = {}, object
        while current and current ~= gui do
            local text = current.Name
            if current:IsA("TextButton") and current.Text ~= "" then
                text = "Button '" .. string.sub(current.Text, 1, 24) .. "'"
            end
            table.insert(parts, 1, text)
            current = current.Parent
        end
        while #parts > 4 do table.remove(parts, 1) end
        return table.concat(parts, " > ")
    end

    local function shown(object)
        local current = object
        while current and current ~= gui do
            if current:IsA("GuiObject") and not current.Visible then return false end
            current = current.Parent
        end
        return true
    end

    local function insideScroller(object)
        local current = object.Parent
        while current and current ~= root do
            if current:IsA("ScrollingFrame") then return current end
            current = current.Parent
        end
        return nil
    end

    local function luminance(c)
        local function channel(v)
            return v <= 0.03928 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4
        end
        return 0.2126 * channel(c.R) + 0.7152 * channel(c.G) + 0.0722 * channel(c.B)
    end
    local function contrast(a, b)
        local x, y = luminance(a), luminance(b)
        return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05)
    end
    local function backgroundOf(object)
        local current = object
        while current and current:IsA("GuiObject") do
            if current.BackgroundTransparency < 0.5 then return current.BackgroundColor3 end
            current = current.Parent
        end
        return nil
    end

    local function add(severity, component, cause, advice, fix)
        table.insert(issues, {Severity = severity, Component = component,
            Cause = cause, Advice = advice, Fix = fix})
    end

    local function checkScreen()
        checksRun += 1
        if not root.Visible then
            add("Info", "Window", "The window is hidden, so layout checks were skipped.",
                "Show the window and scan again.")
            return
        end
        local screen = gui.AbsoluteSize
        local p, s = root.AbsolutePosition - gui.AbsolutePosition, root.AbsoluteSize
        if p.X < -1 or p.Y < -1 or p.X + s.X > screen.X + 1 or p.Y + s.Y > screen.Y + 1 then
            local fit = math.min(scale.Scale, screen.X / root.Size.X.Offset, screen.Y / root.Size.Y.Offset)
            add("Error", "Window", "The window extends past the screen edge.",
                "Center the window and scale it to fit.", {
                    {root, "Position", UDim2.fromScale(0.5, 0.5)},
                    {scale, "Scale", fit},
                })
        end
    end

    local function checkTabs()
        checksRun += 1
        if not window.Tabs.Main then
            add("Error", "Tabs", "The built-in Main tab is missing.", "Recreate the window.")
            return
        end
        local visible, broken = 0, false
        for name, tab in pairs(window.Tabs) do
            checksRun += 1
            if not (tab.Page.Parent and tab.Button.Parent) then
                broken = true
                add("Error", "Tab " .. name, "Its page or navigation button was destroyed.",
                    "Remove it with Window:RemoveTab and create it again.")
            else
                if tab.Page.Visible then visible += 1 end
                if not tab.Page:FindFirstChildWhichIsA("GuiObject") then
                    add("Warning", "Tab " .. name, "The tab has no content.",
                        "Add a section with Tab:CreateSection, or remove the tab.")
                end
            end
        end
        local active = window.ActiveTab
        if not broken and (visible ~= 1 or not active or not active.Page.Visible) then
            local fix = {{window, "ActiveTab", window.Tabs.Main}}
            for name, tab in pairs(window.Tabs) do
                table.insert(fix, {tab.Page, "Visible", name == "Main"})
            end
            add("Error", "Tabs", "Visible pages do not match the active tab.",
                "Show only the Main page.", fix)
        end
    end

    local function checkIds()
        checksRun += 1
        for id, count in pairs(library._seenIds or {}) do
            if count > 1 then
                add("Error", "Control ID '" .. id .. "'", "Registered " .. count
                    .. " times; only the last control is saved in profiles.",
                    "Give each control a unique Id in your code.")
            end
        end
        checksRun += 1
        if library.Theme ~= t then
            add("Info", "Theme", "The selected theme differs from the one this window was built with.",
                "Create the window again with the new Theme to restyle it.")
        end
    end

    local function checkElement(object)
        if not object:IsA("GuiObject") or not object.Parent then return end
        checksRun += 1
        if object:GetAttribute("BollMissingHandler") then
            add("Warning", nameOf(object), "The button has no Callback, so pressing it does nothing.",
                "Pass a Callback when creating it.")
        end
        if object.Name == "Section" then
            local widgets = 0
            for _, child in ipairs(object:GetChildren()) do
                if child:IsA("GuiObject") then widgets += 1 end
            end
            if widgets <= 1 then
                add("Info", nameOf(object), "The section only has a heading.", "Add widgets or remove it.")
            end
        end
        if not root.Visible or not shown(object) then return end

        local size = object.AbsoluteSize
        local interactive = object:IsA("GuiButton") or object:IsA("TextBox")
        if interactive then
            if size.X <= 0 or size.Y <= 0 then
                add("Error", nameOf(object), "The control has zero size and cannot be used.",
                    "Give it a positive size.", {{object, "Size", UDim2.fromOffset(120, 32)}})
                return
            elseif size.Y < 18 and UserInputService.TouchEnabled then
                add("Info", nameOf(object), "Small touch target (" .. math.floor(size.Y) .. " px high).",
                    "Make it taller for phones and tablets.")
            end
            for _, other in ipairs(object.Parent:GetChildren()) do
                if other ~= object and (other:IsA("GuiButton") or other:IsA("TextBox")) and other.Visible then
                    local a, b = object.AbsolutePosition, other.AbsolutePosition
                    local w = math.min(a.X + size.X, b.X + other.AbsoluteSize.X) - math.max(a.X, b.X)
                    local h = math.min(a.Y + size.Y, b.Y + other.AbsoluteSize.Y) - math.max(a.Y, b.Y)
                    -- report each pair once
                    if w > 4 and h > 4 and (a.Y < b.Y or (a.Y == b.Y and a.X < b.X)) then
                        add("Warning", nameOf(object), "Overlaps " .. nameOf(other) .. ".",
                            "Change the Position or Size of one of them.")
                    end
                end
            end
        end

        local scrolling = insideScroller(object)
        local bounds = scrolling or root
        local over = object.AbsolutePosition.X + size.X - (bounds.AbsolutePosition.X + bounds.AbsoluteSize.X)
        if over > 2 and object.Rotation == 0 then
            local current = object.Size
            add("Warning", nameOf(object), "Sticks out " .. math.floor(over) .. " px past the right edge of its container.",
                "Reduce its width.", {{object, "Size", UDim2.new(current.X.Scale,
                    current.X.Offset - math.ceil(over / math.max(0.1, scale.Scale)),
                    current.Y.Scale, current.Y.Offset)}})
        end

        if object:IsA("ImageLabel") and object.Image == "" then
            add("Info", nameOf(object), "The image is empty (still loading or failed to load).",
                "Scan again later, or check the image source.")
        end

        if (object:IsA("TextLabel") or object:IsA("TextButton")) and object.Text ~= "" then
            if not object.TextFits and not object.TextScaled and size.X > 0 then
                local limit = Instance.new("UITextSizeConstraint")
                limit.MaxTextSize = object.TextSize
                limit.MinTextSize = 8
                add("Warning", nameOf(object), "The text does not fit and is cut off.",
                    "Let the text shrink to fit.", {
                        {limit, "Parent", object},
                        {object, "TextScaled", true},
                    })
            end
            local background = backgroundOf(object)
            if background and contrast(object.TextColor3, background) < 2.2 then
                local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
                add("Warning", nameOf(object), "Text is hard to read on this background.",
                    "Use a text color with more contrast.", {{object, "TextColor3",
                        contrast(white, background) > contrast(black, background) and white or black}})
            end
        end
    end

    local function select(issue)
        selected, previewed = issue, nil
        detailText.Text = describe(issue)
        refreshButtons()
    end

    local function render()
        for _, child in ipairs(list:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        local errors, warnings = 0, 0
        local rank = {Error = 1, Warning = 2, Info = 3}
        table.sort(issues, function(a, b) return rank[a.Severity] < rank[b.Severity] end)
        for index, issue in ipairs(issues) do
            if issue.Severity == "Error" then errors += 1 end
            if issue.Severity == "Warning" then warnings += 1 end
            local item = button(list, " [" .. issue.Severity .. "] " .. issue.Component, t, 28)
            item.Size = UDim2.new(1, -8, 0, 28)
            item.LayoutOrder = index
            item.TextSize = 11
            item.TextXAlignment = Enum.TextXAlignment.Left
            item.TextTruncate = Enum.TextTruncate.AtEnd
            item.Activated:Connect(function() select(issue) end)
        end
        status.Text = errors > 0 and "Error" or (warnings > 0 and "Warning" or "Healthy")
        status.TextColor3 = errors > 0 and t.Bad
            or (warnings > 0 and Color3.fromRGB(255, 190, 80) or t.Good)
        summary.Text = "Checks: " .. checksRun .. "   Issues: " .. #issues
            .. "   (geometry: visible tab only)"
        selected, previewed = nil, nil
        detailText.Text = #issues > 0 and "Select an issue to see its cause." or "No issues found."
        refreshButtons()
    end

    local function scan()
        if scanning or not gui.Parent then return end
        scanning = true
        task.spawn(function()
            local ok, err = pcall(function()
                issues, checksRun = {}, 0
                status.Text = "Scanning..."
                status.TextColor3 = t.Muted
                fill.Size = UDim2.fromScale(0, 1)
                task.wait() -- let layout settle
                checkScreen()
                checkTabs()
                checkIds()
                local objects = root:GetDescendants()
                for index, object in ipairs(objects) do
                    checkElement(object)
                    if index % 100 == 0 then
                        fill.Size = UDim2.fromScale(index / #objects, 1)
                        task.wait()
                    end
                end
                fill.Size = UDim2.fromScale(1, 1)
                render()
            end)
            scanning = false
            if not ok then
                status.Text = "Scan failed"
                summary.Text = tostring(err)
            end
        end)
    end

    -- Debounced, event-driven re-check: no polling loop.
    local function changed()
        if not watching or pending or not panel.Visible then return end
        pending = true
        task.delay(0.6, function()
            pending = false
            if watching and panel.Visible then scan() end
        end)
    end

    local function fitPanel()
        local screen = gui.AbsoluteSize
        if screen.X > 0 then
            panelScale.Scale = math.clamp(math.min(screen.X / 540, screen.Y / 450), 0.5, 1)
        end
        changed()
    end
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitPanel)
    root:GetPropertyChangedSignal("AbsoluteSize"):Connect(changed)
    library._onThemeChanged = changed
    window._onTabChanged = changed

    run.Activated:Connect(scan)
    again.Activated:Connect(scan)
    watch.Activated:Connect(function()
        watching = not watching
        watch.Text = watching and "Watch: On" or "Watch: Off"
    end)
    close.Activated:Connect(function() panel.Visible = false end)

    previewButton.Activated:Connect(function()
        if not (selected and selected.Fix) then return end
        local lines = {"Preview (nothing changed yet):"}
        for _, change in ipairs(selected.Fix) do
            local object, property, value = change[1], change[2], change[3]
            local target = object == window and "Window" or object.ClassName
            local function show(v)
                if type(v) == "table" then return v.Name end
                if typeof(v) == "Instance" then return v.Name end
                return tostring(v)
            end
            table.insert(lines, target .. "." .. property .. ": " .. show(object[property]) .. "  →  " .. show(value))
        end
        previewed = selected
        detailText.Text = table.concat(lines, "\n")
        refreshButtons()
    end)

    applyButton.Activated:Connect(function()
        if not previewed or previewed ~= selected or scanning then return end
        local undo = {}
        local ok = pcall(function()
            for _, change in ipairs(selected.Fix) do
                local object, property, value = change[1], change[2], change[3]
                local old = object[property]
                object[property] = value
                table.insert(undo, {object, property, old})
            end
        end)
        if #undo > 0 then table.insert(history, undo) end
        library:Notify("Boll UI Doctor", ok and "Fix applied." or "Fix could not be fully applied; use Undo.", 3)
        scan()
    end)

    undoButton.Activated:Connect(function()
        if scanning then return end
        local undo = table.remove(history)
        if not undo then return end
        for index = #undo, 1, -1 do
            pcall(function() undo[index][1][undo[index][2]] = undo[index][3] end)
        end
        library:Notify("Boll UI Doctor", "Last fix undone.", 3)
        scan()
    end)

    function window:OpenDoctor()
        root.Visible = true
        if library.ToggleButton then library.ToggleButton.Visible = false end
        panel.Visible = true
        fitPanel()
        refreshButtons()
    end
end

function BollUI:CreateWindow(options)
    options = options or {}
    local themeName = options.Theme or "Terra"
    self.ThemeName = Themes[themeName] and themeName or "Terra"
    self.Theme = Themes[self.ThemeName]
    local t = self.Theme
    self._seenIds = {} -- duplicate IDs are tracked per window

    local gui = make("ScreenGui", {
        Name = "Boll_UI",
        ResetOnSpawn = false,
        IgnoreGuiInset = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 50,
    }, nil)

    local guiParent, guiParentKind = resolveGuiParent(options.GuiParent)
    local parented = false
    if guiParent then
        local ok = pcall(function() gui.Parent = guiParent end)
        parented = ok and gui.Parent == guiParent
    end
    local currentPlayer = getCurrentLocalPlayer()
    if not parented and currentPlayer then
        local fallbackOk, playerGui = pcall(function()
            return currentPlayer:FindFirstChildOfClass("PlayerGui")
                or currentPlayer:WaitForChild("PlayerGui", 8)
        end)
        if fallbackOk and playerGui then
            local ok = pcall(function() gui.Parent = playerGui end)
            parented = ok and gui.Parent == playerGui
            if parented then guiParentKind = "PlayerGui" end
        end
    end
    if not parented then
        pcall(function() gui:Destroy() end)
        error("Boll UI: no supported GUI parent was available (gethui/CoreGui/PlayerGui)")
    end
    self.RuntimeInfo = {
        Runtime = detectRuntimeName(),
        GuiParent = guiParentKind,
        Platform = (UserInputService.TouchEnabled and UserInputService.MouseEnabled) and "Hybrid"
            or (UserInputService.TouchEnabled and "Touch")
            or (UserInputService.MouseEnabled and "Desktop")
            or "Unknown",
    }
    -- Shared press feedback for every TextButton created inside this window.
    -- Exactly three variants are selected independently of the active theme.
    local pressRandom = Random.new()
    local pressState = setmetatable({}, {__mode = "k"})
    local function bindPressAnimation(target)
        if not target or not target:IsA("TextButton") then return end
        if target:GetAttribute("BollPressAnimationBound") then return end
        target:SetAttribute("BollPressAnimationBound", true)

        local scale = target:FindFirstChild("BollPressScale")
        if not scale then
            scale = Instance.new("UIScale")
            scale.Name = "BollPressScale"
            scale.Scale = 1
            scale.Parent = target
        end

        target.Activated:Connect(function()
            if not target.Parent then return end
            local previous = pressState[target]
            if previous then
                for _, activeTween in ipairs(previous) do
                    pcall(function() activeTween:Cancel() end)
                end
            end

            local variant = pressRandom:NextInteger(1, 3)
            local state = {}
            pressState[target] = state

            local function playSequence(object, firstGoal, secondGoal)
                local first = TweenService:Create(
                    object,
                    TweenInfo.new(0.085, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    firstGoal
                )
                state[#state + 1] = first
                first.Completed:Connect(function(playbackState)
                    if playbackState ~= Enum.PlaybackState.Completed
                        or pressState[target] ~= state or not object.Parent then
                        return
                    end
                    local second = TweenService:Create(
                        object,
                        TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                        secondGoal
                    )
                    state[#state + 1] = second
                    second:Play()
                end)
                first:Play()
            end

            if variant == 1 then
                -- Soft compression and recovery.
                playSequence(scale, {Scale = 0.965}, {Scale = 1})
            elseif variant == 2 then
                -- Small scale impulse and recovery.
                playSequence(scale, {Scale = 1.035}, {Scale = 1})
            else
                -- Brief transparency pulse, then restore the exact prior value.
                local originalTransparency = target.BackgroundTransparency
                playSequence(target,
                    {BackgroundTransparency = math.clamp(originalTransparency + 0.13, 0, 1)},
                    {BackgroundTransparency = originalTransparency}
                )
            end
        end)
    end

    local function scanPressButtons(container)
        for _, descendant in ipairs(container:GetDescendants()) do
            bindPressAnimation(descendant)
        end
    end
    scanPressButtons(gui)
    local pressAddedConnection = gui.DescendantAdded:Connect(bindPressAnimation)
    gui.Destroying:Connect(function()
        if pressAddedConnection then pressAddedConnection:Disconnect() end
        for _, state in pairs(pressState) do
            for _, activeTween in ipairs(state) do
                pcall(function() activeTween:Cancel() end)
            end
        end
        table.clear(pressState)
    end)

    self.Screen = gui
    gui.Destroying:Connect(function()
        if self.Screen == gui then
            disconnectAll(self)
            self.Screen = nil
            self.ToggleButton = nil
        end
        for instance in pairs(self._themeBindings or {}) do
            local belongsToGui = false
            if instance then
                local ok, result = pcall(function()
                    return instance == gui or instance:IsDescendantOf(gui)
                end)
                belongsToGui = ok and result
            end
            if belongsToGui then
                self._themeBindings[instance] = nil
            end
        end
    end)

    local root = make("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(WIN_W, WIN_H),
        BackgroundColor3 = t.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    corner(root, self.CornerRadius or 16)
    root.BackgroundTransparency = self.Transparency or 0
    local rim = stroke(root, Color3.new(1, 1, 1), 0)
    rim.Thickness = 2
    make("UIGradient", {Rotation = 35, Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, t.Accent2),
        ColorSequenceKeypoint.new(0.5, t.Accent),
        ColorSequenceKeypoint.new(1, t.Accent2),
    })}, rim)

    -- Soft entrance animation.
    root.Size = UDim2.fromOffset(WIN_W - 30, WIN_H - 20)
    tween(root, 0.32, {Size = UDim2.fromOffset(WIN_W, WIN_H)}, "Open")

    local scale = make("UIScale", {Scale = 1}, root)

    -- Soft glow: three outlines that follow the window.
    local glows = {}
    for index, layer in ipairs({{3, 0.55}, {6, 0.75}, {10, 0.86}, {15, 0.93}}) do
        local glow = make("Frame", {
            Name = "Glow" .. index, BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 0,
        }, gui)
        corner(glow, 16 + layer[1] / 2)
        local edge = stroke(glow, t.Accent, layer[2])
        edge.Thickness = layer[1]
        glows[index] = {Frame = glow, Scale = make("UIScale", {Scale = 1}, glow)}
    end
    -- Corners traced from the supplied frame PNG.
    local corners = {}
    if options.FramePNG ~= false then
        local unit = WIN_W * 3 / 978 -- one traced cell in window pixels
        for index, side in ipairs({{0, 0}, {1, 0}, {0, 1}, {1, 1}}) do
            local holder = make("Frame", {Name = "Corner" .. index, BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 5,
                Size = UDim2.fromOffset(50 * unit, 42 * unit)}, gui)
            drawArt(holder, "corner")
            -- mirror the top-left corner for the other three
            for _, cell in ipairs(holder:GetChildren()) do
                local p, z = cell.Position, cell.Size
                cell.Position = UDim2.fromScale(side[1] == 1 and 1 - p.X.Scale - z.X.Scale or p.X.Scale,
                    side[2] == 1 and 1 - p.Y.Scale - z.Y.Scale or p.Y.Scale)
            end
            corners[index] = {Frame = holder, X = side[1] * 2 - 1, Y = side[2] * 2 - 1,
                W = 50 * unit, H = 42 * unit, Pad = 5 * unit, Scale = make("UIScale", {}, holder)}
        end
    end
    local function syncGlow()
        for _, item in ipairs(corners) do
            local k = scale.Scale
            local dx = item.X * (root.Size.X.Offset / 2 - item.W / 2 + item.Pad) * k
            local dy = item.Y * (root.Size.Y.Offset / 2 - item.H / 2 + item.Pad) * k
            item.Frame.Position = root.Position + UDim2.fromOffset(dx, dy)
            item.Frame.Visible = root.Visible and root.Rotation == 0
            item.Scale.Scale = k
        end
        for _, glow in ipairs(glows) do
            glow.Frame.Position = root.Position
            glow.Frame.Size = root.Size
            glow.Frame.Visible = root.Visible and root.Rotation == 0
            glow.Scale.Scale = scale.Scale
        end
    end
    for _, property in ipairs({"Position", "Size", "Visible", "Rotation"}) do
        root:GetPropertyChangedSignal(property):Connect(syncGlow)
    end
    scale:GetPropertyChangedSignal("Scale"):Connect(syncGlow)
    syncGlow()
    local responsiveEnabled = options.Responsive ~= false
    local responsiveMinScale = math.clamp(tonumber(options.MinScale) or 0.35, 0.25, 1)
    local responsivePadding = math.max(8, tonumber(options.ResponsivePadding) or 16)
    local lastViewport = Vector2.new(0, 0)

    local function currentViewport()
        local camera = workspace.CurrentCamera
        if not camera then return nil end
        return camera.ViewportSize
    end

    local function clampRootToViewport(viewport)
        viewport = viewport or currentViewport()
        if not viewport or not root.Parent then return end
        local absolute = root.AbsoluteSize
        local halfX, halfY = absolute.X * 0.5, absolute.Y * 0.5
        local minX, maxX = halfX + responsivePadding, viewport.X - halfX - responsivePadding
        local minY, maxY = halfY + responsivePadding, viewport.Y - halfY - responsivePadding
        local position = root.Position
        local centerX = viewport.X * position.X.Scale + position.X.Offset
        local centerY = viewport.Y * position.Y.Scale + position.Y.Offset
        if minX <= maxX then
            centerX = math.clamp(centerX, minX, maxX)
        else
            centerX = viewport.X * 0.5
        end
        if minY <= maxY then
            centerY = math.clamp(centerY, minY, maxY)
        else
            centerY = viewport.Y * 0.5
        end
        root.Position = UDim2.fromOffset(math.floor(centerX), math.floor(centerY))
    end

    local userScale = 1
    local function fitScale()
        local viewport = currentViewport()
        if not viewport then return end
        lastViewport = viewport
        if responsiveEnabled then
            local availableX = math.max(1, viewport.X - responsivePadding * 2)
            local availableY = math.max(1, viewport.Y - responsivePadding * 2)
            local fit = math.min(availableX / WIN_W, availableY / WIN_H)
            scale.Scale = math.clamp(fit, responsiveMinScale, 1) * userScale
        else
            scale.Scale = math.clamp(tonumber(options.Scale) or 1, 0.25, 2)
        end
        task.defer(function()
            if root.Parent then clampRootToViewport(viewport) end
        end)
    end
    fitScale()
    local viewportConnection
    local function bindViewportCamera()
        if viewportConnection then
            pcall(function() viewportConnection:Disconnect() end)
            viewportConnection = nil
        end
        local camera = workspace.CurrentCamera
        if camera then
            viewportConnection = trackConnection(self, camera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale))
        end
        fitScale()
    end
    trackConnection(self, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindViewportCamera))
    bindViewportCamera()

    local top = make("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 54),
        BackgroundColor3 = t.Panel,
        BorderSizePixel = 0,
    }, root)
    corner(top, 16)
    make("Frame", {BackgroundColor3 = t.Panel, BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 0, 1, -18)}, top)
    make("Frame", {BackgroundColor3 = t.Stroke, BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1)}, top)
    local brandName = options.Title or options.Brand or self.BrandName or "Boll UI"
    local brandSubtitle = options.Subtitle or self.BrandSubtitle or "v" .. tostring(BollUI.Version)
    potatoLogo(top, UDim2.fromOffset(14, 9), 36)
    local secret = make("TextButton", {Name = "Secret", BackgroundTransparency = 1, Text = "",
        Position = UDim2.fromOffset(14, 9), Size = UDim2.fromOffset(36, 36), ZIndex = 8}, top)
    local taps = {}
    secret.Activated:Connect(function()
        table.insert(taps, os.clock())
        while taps[1] and os.clock() - taps[1] > 2 do table.remove(taps, 1) end
        if #taps >= 3 and self.CurrentWindow then
            table.clear(taps)
            self.CurrentWindow:OpenDoctor()
        end
    end)

    local brandRow = make("Frame", {BackgroundTransparency = 1,
        Position = UDim2.fromOffset(60, 0), Size = UDim2.new(1, -190, 1, 0), ClipsDescendants = true}, top)
    make("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 9)}, brandRow)
    local function headerText(value, size, color, font, order)
        return make("TextLabel", {BackgroundTransparency = 1, Text = tostring(value),
            TextSize = size, TextColor3 = color, Font = font, LayoutOrder = order,
            AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 24)}, brandRow)
    end
    local title = headerText(brandName, 19, t.Text, Enum.Font.GothamBold, 1)
    local subtitle = headerText(brandSubtitle, 13, t.Accent2, Enum.Font.GothamMedium, 2)

    local function headerButton(glyph, offset)
        local b = button(top, glyph, t, 30)
        b.Size = UDim2.fromOffset(32, 30)
        b.Position = UDim2.new(1, offset, 0, 12)
        b.BackgroundColor3 = t.Panel
        b.TextSize = 20
        return b
    end
    local close = headerButton("×", -42)
    local function hideWindow()
        tween(root, 0.18, {Size = UDim2.fromOffset(WIN_W - 30, WIN_H - 20)}, "Close")
        task.delay(0.2, function()
            if root.Parent then
                root.Visible = false
                root.Size = UDim2.fromOffset(WIN_W, WIN_H)
            end
            if self.ToggleButton then self.ToggleButton.Visible = true end
        end)
    end
    close.Activated:Connect(hideWindow)

    local nav = make("Frame", {
        Name = "Navigation",
        Position = UDim2.fromOffset(0, 54),
        Size = UDim2.new(0, 156, 1, -82),
        BackgroundColor3 = t.Panel,
        BorderSizePixel = 0,
    }, root)
    local navList = make("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 10),
        Size = UDim2.new(1, -16, 1, -16),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 0,
    }, nav)
    make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, navList)
    make("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 2)}, navList)

    local content = make("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(156, 54),
        Size = UDim2.new(1, -156, 1, -82),
        BackgroundColor3 = t.Background,
        BorderSizePixel = 0,
    }, root)

    -- footer with real FPS and ping
    local footer = make("Frame", {Name = "Footer", BackgroundColor3 = t.Panel, BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 1, -28), Size = UDim2.new(1, 0, 0, 28)}, root)
    corner(footer, 16)
    make("Frame", {BackgroundColor3 = t.Panel, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 14)}, footer)
    make("Frame", {BackgroundColor3 = t.Stroke, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 1)}, footer)
    local stats = make("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
        Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = t.Muted, Text = tostring(brandName)}, footer)
    local frames, elapsed = 0, 0
    trackConnection(self, game:GetService("RunService").Heartbeat:Connect(function(dt)
        frames, elapsed = frames + 1, elapsed + dt
        if elapsed < 0.5 or not stats.Parent then return end
        local text = title.Text .. "  •  FPS: " .. math.floor(frames / elapsed + 0.5)
        local ok, ping = pcall(function() return Players.LocalPlayer:GetNetworkPing() end)
        if ok and type(ping) == "number" then text = text .. "  |  Ping: " .. math.floor(ping * 1000) .. "ms" end
        stats.Text = text
        frames, elapsed = 0, 0
    end))

    local toggle = make("TextButton", {Name = "Reopen", AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0, 30), Size = UDim2.fromOffset(104, 36),
        BackgroundColor3 = Color3.fromRGB(18, 20, 28), BackgroundTransparency = 0.35,
        Text = "Boll", TextColor3 = Color3.fromRGB(235, 238, 245), TextSize = 15,
        Font = Enum.Font.GothamMedium, Visible = false, AutoButtonColor = false}, gui)
    corner(toggle, 18)
    local pillEdge = stroke(toggle, Color3.new(1, 1, 1), 0.82)
    pillEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    local press, pressStart, pillStart, moved
    toggle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            press, pressStart, pillStart, moved = input, input.Position, toggle.Position, false
        end
    end)
    trackConnection(self, UserInputService.InputChanged:Connect(function(input)
        if not press or self.FloatLocked then return end
        if input == press or (press.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - pressStart
            if delta.Magnitude > 6 then moved = true end
            if moved then
                toggle.Position = UDim2.new(pillStart.X.Scale, pillStart.X.Offset + delta.X,
                    pillStart.Y.Scale, pillStart.Y.Offset + delta.Y)
            end
        end
    end))
    trackConnection(self, UserInputService.InputEnded:Connect(function(input)
        if press and input.UserInputType == press.UserInputType then press = nil end
    end))
    toggle.Activated:Connect(function()
        if moved then moved = false return end
        root.Visible = true
        root.Size = UDim2.fromOffset(WIN_W - 30, WIN_H - 20)
        tween(root, 0.32, {Size = UDim2.fromOffset(WIN_W, WIN_H)}, "Open")
        toggle.Visible = false
    end)
    self.ToggleButton = toggle

    -- Dragging by the top bar; supports mouse and touch.
    local dragging, dragInput, dragTouch, dragStart, startPos
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragTouch = input
            dragStart = input.Position
            startPos = root.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    top.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    trackConnection(self, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input == dragTouch or (input == dragInput and input.UserInputType == Enum.UserInputType.MouseMovement)) then
            local delta = input.Position - dragStart
            root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            clampRootToViewport(lastViewport)
        end
    end))

    local window = setmetatable({
        Library = self,
        Gui = gui,
        Root = root,
        Nav = navList,
        Content = content,
        Tabs = {},
        ActiveTab = nil,
    }, Window)
    window.TitleLabel = title
    self.CurrentWindow = window
    window.SubtitleLabel = subtitle
    window.Topbar = top
    window.ToggleButton = toggle
    window.LogoObjects = {}

    -- Public responsive controls. Defaults preserve the original centered layout;
    -- callers can opt out or request a new fit after changing the viewport.
    function window:SetResponsiveEnabled(enabled)
        if type(enabled) ~= "boolean" then
            return false, "Enabled must be a boolean"
        end
        responsiveEnabled = enabled
        fitScale()
        return true
    end

    function window:GetResponsiveInfo()
        local viewport = currentViewport() or lastViewport
        return {
            Enabled = responsiveEnabled,
            Scale = scale.Scale,
            Viewport = viewport,
            Platform = self.Library:GetRuntimeInfo().Platform,
            MinScale = responsiveMinScale,
            Padding = responsivePadding,
        }
    end

    function window:SetScale(value)
        userScale = math.clamp(tonumber(value) or 1, 0.7, 1.4)
        fitScale()
        if self._onScale then self._onScale(userScale) end
    end

    function window:Center()
        local viewport = currentViewport()
        if not viewport then return false end
        root.Position = UDim2.fromScale(0.5, 0.5)
        task.defer(function()
            if root.Parent then clampRootToViewport(viewport) end
        end)
        return true
    end

    function window:CreateTab(tabName, iconText)
        assert(type(tabName) == "string" and tabName ~= "", "Tab name is required")
        if self.Tabs[tabName] then
            return self.Tabs[tabName]
        end
        local tabPage = make("ScrollingFrame", {
            Name = tabName:gsub("%W", "") .. "Page",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(12, 10),
            Size = UDim2.new(1, -20, 1, -18),
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = t.Accent,
            Visible = false,
        }, self.Content)
        local pageList = make("UIListLayout", {
            Padding = UDim.new(0, 12),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, tabPage)

        local shownName = tabName
        local navButton = button(self.Nav, "", t, 40)
        local navTitle = label(navButton, shownName, 14, t.Text, Enum.Font.GothamMedium)
        navTitle.Name = "Title"
        navTitle.AutomaticSize = Enum.AutomaticSize.None
        navTitle.TextWrapped = false
        navTitle.TextTruncate = Enum.TextTruncate.AtEnd
        navTitle.Position = UDim2.fromOffset(40, 0)
        navTitle.Size = UDim2.new(1, -46, 1, 0)
        -- icon: explicit ("eye", "gear", an asset id) or guessed from the name
        local chosen = iconText and (ICONS[iconText] and iconText or string.match(tostring(iconText), "%d%d%d%d%d+"))
        chosen = chosen or iconForName(tabName)
        local iconImage, setIcon = pngIcon(navButton, chosen or "terminal", UDim2.new(0, 10, 0.5, -11), 22)
        navButton.BackgroundColor3 = t.Panel
        local outline = navButton:FindFirstChildOfClass("UIStroke")
        outline.Color = t.Panel
        local bar = make("Frame", {Name = "ActiveBar", BackgroundColor3 = t.Accent2, BorderSizePixel = 0,
            Position = UDim2.fromOffset(0, 8), Size = UDim2.fromOffset(3, 24), Visible = false}, navButton)
        navButton.MouseLeave:Connect(function()
            tween(outline, 0.14, {Color = bar.Visible and t.Accent or t.Panel, Transparency = 0}, "ButtonHover")
        end)

        local tabObject = setmetatable({
            Name = tabName,
            Page = tabPage,
            Button = navButton,
            Window = self,
            SetIcon = setIcon,
            AutoIcon = chosen == nil,
            Theme = t,
        }, Tab)

        navButton.Activated:Connect(function()
            self:SelectTab(tabName)
        end)
        make("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 10)}, tabPage)
        local search = make("TextBox", {Name = "Search", Text = "", PlaceholderText = "Search...",
            ClearTextOnFocus = false, BackgroundColor3 = t.Panel2, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 34), Font = Enum.Font.Gotham, TextSize = 13,
            TextColor3 = t.Text, PlaceholderColor3 = t.Muted,
            TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 0}, tabPage)
        corner(search, 6)
        stroke(search, t.Stroke, 0.1)
        make("UIPadding", {PaddingLeft = UDim.new(0, 34), PaddingRight = UDim.new(0, 11)}, search)
        pngIcon(search, "search", UDim2.new(0, -26, 0.5, -9), 18)
        search:GetPropertyChangedSignal("Text"):Connect(function()
            local query = string.lower(search.Text)
            for _, frame in ipairs(tabObject.Sections or {}) do
                local found = query == ""
                for _, item in ipairs(frame:GetDescendants()) do
                    if found then break end
                    if (item:IsA("TextLabel") or item:IsA("TextButton"))
                        and string.find(string.lower(item.Text), query, 1, true) then
                        found = true
                    end
                end
                frame.Visible = found
            end
        end)
        navButton.LayoutOrder = tabName == "Main" and 1 or (tabName == "Credits" and 1000 or 2)
        self.Tabs[tabName] = tabObject
        self:SetTabPosition(self.TabPosition)
        if not self.ActiveTab then self:SelectTab(tabName) end
        return tabObject
    end

    -- Where the tab buttons are: "Left", "Top" or "Bottom".
    function window:SetTabPosition(position)
        local names = {left = "Left", top = "Top", bottom = "Bottom",
            ["слева"] = "Left", ["влево"] = "Left", ["сверху"] = "Top", ["вверху"] = "Top",
            ["снизу"] = "Bottom", ["внизу"] = "Bottom"}
        local chosen = names[position] or names[string.lower(tostring(position))]
        if not chosen then return false, "Use \"Left\", \"Top\" or \"Bottom\"" end
        self.TabPosition = chosen
        local side = chosen == "Left"
        if side then
            nav.Position, nav.Size = UDim2.fromOffset(0, 54), UDim2.new(0, 156, 1, -82)
            content.Position, content.Size = UDim2.fromOffset(156, 54), UDim2.new(1, -156, 1, -82)
        else
            local top_ = chosen == "Top"
            nav.Position = top_ and UDim2.fromOffset(0, 54) or UDim2.new(0, 0, 1, -76)
            nav.Size = UDim2.new(1, 0, 0, 48)
            content.Position = UDim2.fromOffset(0, top_ and 102 or 54)
            content.Size = UDim2.new(1, 0, 1, -130)
        end
        navList.Position = UDim2.fromOffset(8, side and 10 or 4)
        navList.Size = UDim2.new(1, -16, 1, side and -16 or -6)
        navList.ScrollingDirection = side and Enum.ScrollingDirection.Y or Enum.ScrollingDirection.X
        navList.AutomaticCanvasSize = side and Enum.AutomaticSize.Y or Enum.AutomaticSize.X
        navList.CanvasSize = UDim2.new()
        navList.CanvasPosition = Vector2.new(0, 0)
        navList:FindFirstChildOfClass("UIListLayout").FillDirection =
            side and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
        for _, tabObject in pairs(self.Tabs) do
            tabObject.Button.Size = side and UDim2.new(1, 0, 0, 40) or UDim2.fromOffset(132, 38)
            local bar = tabObject.Button:FindFirstChild("ActiveBar")
            if bar then
                bar.Position = side and UDim2.fromOffset(0, 8) or UDim2.new(0, 10, 1, -3)
                bar.Size = side and UDim2.fromOffset(3, 24) or UDim2.new(1, -20, 0, 3)
            end
        end
        return true
    end
    window.TabPosition = "Left"
    window:SetTabPosition(options.TabPosition or options["вкладки"] or "Left")

    function window:SelectTab(tabName)
        local chosen = self.Tabs[tabName]
        if not chosen then return false end
        for name, tabObject in pairs(self.Tabs) do
            local active = name == tabName
            if active then
                tabObject.Page.Visible = true
                tabObject.Page.Position = UDim2.fromOffset(20, 10)
                tween(tabObject.Page, 0.22, {Position = UDim2.fromOffset(12, 10)}, "TabSwitch")
            else
                tabObject.Page.Visible = false
            end
            tween(tabObject.Button, 0.18, {
                BackgroundColor3 = active and t.Accent:Lerp(t.Panel, 0.72) or t.Panel
            }, "TabButton")
            tabObject.Button:FindFirstChild("ActiveBar").Visible = active
            tween(tabObject.Button:FindFirstChildOfClass("UIStroke"), 0.18,
                {Color = active and t.Accent or t.Panel, Transparency = 0}, "TabButton")
        end
        self.ActiveTab = chosen
        if self._onTabChanged then self._onTabChanged() end
        return true
    end

    function window:CreateThemeStudio(section)
        -- Adds a theme picker to a section. Themes are registered by user code.
        local themeNames = self.Library:GetThemes()
        return section:CreateDropdown({
            Name = "Theme Studio",
            Options = themeNames,
            Default = self.Library.ThemeName or "Terra",
            Callback = function(themeName)
                self.Library:SetTheme(themeName)
                self.Library:Notify("Theme Studio", "Theme applied to existing controls and future elements.", 4)
            end,
        })
    end

    function window:CreateProfileManager(section)
        local profileName = section:CreateTextbox({
            Name = "Profile name",
            Default = "My Profile",
            Placeholder = "Enter profile name",
        })
        local profileData = section:CreateTextbox({
            Name = "Profile JSON",
            Default = "",
            Placeholder = "Exported profile JSON appears here",
        })
        local selectedProfile = nil
        local function collectProfileNames()
            local names, seen = {}, {}
            for _, name in ipairs(self.Library:GetProfiles()) do
                if not seen[name] then seen[name] = true; table.insert(names, name) end
            end
            local persistentOk, persistentNames = self.Library:ListPersistentProfiles()
            if persistentOk then
                for _, name in ipairs(persistentNames) do
                    if not seen[name] then seen[name] = true; table.insert(names, name) end
                end
            end
            table.sort(names)
            return names
        end
        local profilePicker = section:CreateDropdown({
            Name = "Saved profiles",
            Options = collectProfileNames(),
            Default = "None",
            Callback = function(value) selectedProfile = value end,
        })
        section:CreateButton({
            Name = "Save current profile",
            Callback = function()
                local name = profileName:Get()
                if name == "" then
                    self.Library:Notify("Profiles", "Enter a profile name first.", 2)
                    return
                end
                self.Library:CreateProfile(name)
                profilePicker:Refresh(self.Library:GetProfiles())
                profilePicker:Set(name)
                selectedProfile = name
                self.Library:Notify("Profiles", "Saved: " .. name, 2)
            end,
        })
        section:CreateButton({
            Name = "Load selected profile",
            Callback = function()
                if not selectedProfile then
                    self.Library:Notify("Profiles", "Choose a profile first.", 2)
                    return
                end
                local ok, result = self.Library:LoadProfile(selectedProfile)
                self.Library:Notify("Profiles", ok and ("Loaded " .. selectedProfile) or tostring(result), 2)
            end,
        })
        section:CreateButton({
            Name = "Export profile to JSON",
            Callback = function()
                local json, err = self.Library:ExportProfile()
                if json then
                    profileData:Set(json)
                    self.Library:Notify("Profiles", "JSON is ready in the field.", 2)
                else
                    self.Library:Notify("Profiles", tostring(err), 3)
                end
            end,
        })
        section:CreateButton({
            Name = "Import JSON from field",
            Callback = function()
                local ok, result = self.Library:ImportProfile(profileData:Get())
                if ok then
                    self.Library:Notify("Profiles", "Imported. Controls applied: " .. tostring(result.Applied), 3)
                else
                    self.Library:Notify("Profiles", tostring(result), 3)
                end
            end,
        })
        section:CreateButton({
            Name = "Save persistent profile",
            Callback = function()
                local ok, result = self.Library:SavePersistentProfile(profileName:Get())
                if ok then
                    profilePicker:Refresh(collectProfileNames())
                    self.Library:Notify("Profiles", "Persistent profile saved.", 2)
                else
                    self.Library:Notify("Profiles", tostring(result), 3)
                end
            end,
        })
        section:CreateButton({
            Name = "Load persistent profile",
            Callback = function()
                if not selectedProfile then
                    self.Library:Notify("Profiles", "Choose a profile first.", 2)
                    return
                end
                local ok, result = self.Library:LoadPersistentProfile(selectedProfile)
                if ok then
                    self.Library:Notify("Profiles", "Persistent profile loaded. Controls applied: " .. tostring(result.Applied), 3)
                else
                    self.Library:Notify("Profiles", tostring(result), 3)
                end
            end,
        })
        section:CreateButton({
            Name = "Delete persistent profile",
            Callback = function()
                if not selectedProfile then
                    self.Library:Notify("Profiles", "Choose a profile first.", 2)
                    return
                end
                local ok, result = self.Library:DeletePersistentProfile(selectedProfile)
                if ok then
                    selectedProfile = nil
                    profilePicker:Refresh(collectProfileNames())
                    self.Library:Notify("Profiles", "Persistent profile deleted.", 2)
                else
                    self.Library:Notify("Profiles", tostring(result), 3)
                end
            end,
        })
        return {
            NameInput = profileName,
            JsonInput = profileData,
            Refresh = function()
                profilePicker:Refresh(collectProfileNames())
            end,
        }
    end

    function window:CreateMotionStudio(section)
        local enabled = section:CreateToggle({
            Name = "Smooth animations",
            Default = true,
            Callback = function(value) self.Library:SetMotion({Enabled = value}) end,
        })
        local reduced = section:CreateToggle({
            Name = "Reduced motion",
            Default = false,
            Callback = function(value) self.Library:SetMotion({Reduced = value}) end,
        })
        local speed = section:CreateSlider({
            Name = "Animation speed",
            Min = 0.5,
            Max = 2,
            Default = 1,
            Callback = function(value) self.Library:SetMotion({Speed = value}) end,
        })
        return {Enabled = enabled, Reduced = reduced, Speed = speed}
    end

    function window:SetTitle(newTitle, newSubtitle)
        self.TitleLabel.Text = tostring(newTitle or "Boll UI")
        if newSubtitle ~= nil then self.SubtitleLabel.Text = tostring(newSubtitle) end
        self.Library:SetBranding(newTitle, newSubtitle)
    end

    function window:GetTab(tabName)
        return self.Tabs[tabName]
    end

    -- Main is a protected built-in tab. Removing it can break core navigation
    -- and the player carousel; extend it with CreateSection instead.
    function window:RemoveTab(tabName)
        if tabName == "Main" or tabName == "Mine" then
            warn("[Boll UI] Main is a protected built-in tab and cannot be removed.")
            self.Library:Notify("Boll UI", "Main is protected. Add your own sections instead.", 3)
            return false
        end
        local tabObject = self.Tabs[tabName]
        if not tabObject then return false end
        local wasActive = self.ActiveTab == tabObject
        if wasActive then
            self.ActiveTab = nil
        end
        tabObject.Page:Destroy()
        tabObject.Button:Destroy()
        self.Tabs[tabName] = nil
        if wasActive then
            self:SelectTab("Main")
        elseif self._onTabChanged then
            self._onTabChanged()
        end
        return true
    end

    function window:Destroy()
        if self._destroyed or self._destroying then return false end
        self._destroying = true
        self._destroyed = true

        local library = self.Library
        local ownedGui = self.Gui or gui
        cancelTweensForGui(ownedGui)

        -- Remove only notifications belonging to this window's ScreenGui.
        local remainingNotifications = {}
        for _, toast in ipairs(library._notifications or {}) do
            local belongsToWindow = false
            if toast then
                local ok, result = pcall(function()
                    return toast == ownedGui or toast:IsDescendantOf(ownedGui)
                end)
                belongsToWindow = ok and result
                if belongsToWindow then
                    pcall(function() toast:Destroy() end)
                elseif toast.Parent then
                    table.insert(remainingNotifications, toast)
                end
            end
        end
        library._notifications = remainingNotifications

        -- Remove this window from the library registry without resetting
        -- unrelated entries as the previous implementation did.
        for index = #(library._windows or {}), 1, -1 do
            if library._windows[index] == self then
                table.remove(library._windows, index)
            end
        end

        if ownedGui and ownedGui.Parent then
            pcall(function() ownedGui:Destroy() end)
        end

        local hasLiveWindow = false
        for index = #(library._windows or {}), 1, -1 do
            local candidate = library._windows[index]
            local candidateGui = candidate and candidate.Gui
            if candidate and not candidate._destroyed and candidateGui and candidateGui.Parent then
                hasLiveWindow = true
            else
                table.remove(library._windows, index)
            end
        end

        if not hasLiveWindow then
            library._controls = {}
            library._windows = {}
            library._notifications = {}
            if library.Screen == ownedGui or not (library.Screen and library.Screen.Parent) then
                library.Screen = nil
                library.ToggleButton = nil
            end
            disconnectAll(library)
        elseif library.Screen == ownedGui then
            local replacement = library._windows[#library._windows]
            library.Screen = replacement and replacement.Gui or nil
            library.ToggleButton = replacement and replacement.ToggleButton or nil
        end

        self._destroying = nil
        return true
    end

    -- Command Palette: register actions and invoke them from a searchable overlay.
    window.Commands = {}
    function window:RegisterCommand(commandName, callback, description)
        assert(type(commandName) == "string" and type(callback) == "function", "Command name and callback are required")
        self.Commands[commandName] = {Callback = callback, Description = description or ""}
    end

    function window:OpenCommandPalette()
        if self.Palette and self.Palette.Parent then
            self.Palette.Visible = true
            if self.PaletteSearch then self.PaletteSearch:CaptureFocus() end
            return
        end
        local overlay = make("Frame", {
            Name = "CommandPalette",
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.38,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 100,
        }, gui)
        local panel = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, -320),
            Size = UDim2.fromOffset(470, 330),
            BackgroundColor3 = t.Panel,
            BorderSizePixel = 0,
            ZIndex = 101,
        }, overlay)
        corner(panel, 15)
        stroke(panel, t.Accent, 0.15)
        tween(panel, 0.25, {Position = UDim2.new(0.5, 0, 0, 70)}, "CommandPalette")
        local search = make("TextBox", {
            PlaceholderText = "Search commands...",
            ClearTextOnFocus = false,
            Text = "",
            Position = UDim2.fromOffset(14, 14),
            Size = UDim2.new(1, -28, 0, 40),
            BackgroundColor3 = t.Panel2,
            BorderSizePixel = 0,
            TextColor3 = t.Text,
            PlaceholderColor3 = t.Muted,
            TextSize = 13,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 102,
        }, panel)
        corner(search, 9)
        make("UIPadding", {PaddingLeft = UDim.new(0, 12)}, search)
        local results = make("ScrollingFrame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(14, 64),
            Size = UDim2.new(1, -28, 1, -78),
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = t.Accent,
            ZIndex = 102,
        }, panel)
        make("UIListLayout", {Padding = UDim.new(0, 6)}, results)

        local function rebuild()
            for _, child in ipairs(results:GetChildren()) do
                if child:IsA("TextButton") then child:Destroy() end
            end
            local query = string.lower(search.Text)
            local names = {}
            for name in pairs(self.Commands) do table.insert(names, name) end
            table.sort(names)
            for _, name in ipairs(names) do
                local command = self.Commands[name]
                if query == "" or string.find(string.lower(name), query, 1, true)
                    or string.find(string.lower(command.Description), query, 1, true) then
                    local item = button(results, name .. (command.Description ~= "" and "   —   " .. command.Description or ""), t, 36)
                    item.TextXAlignment = Enum.TextXAlignment.Left
                    item.ZIndex = 103
                    item.Activated:Connect(function()
                        overlay:Destroy()
                        task.spawn(command.Callback)
                    end)
                end
            end
        end
        search:GetPropertyChangedSignal("Text"):Connect(rebuild)
        search.FocusLost:Connect(function(enterPressed)
            if enterPressed then
                local first
                for name, command in pairs(self.Commands) do
                    if string.find(string.lower(name), string.lower(search.Text), 1, true) then
                        first = command
                        break
                    end
                end
                if first then overlay:Destroy(); task.spawn(first.Callback) end
            end
        end)
        self.Palette = overlay
        self.PaletteSearch = search
        rebuild()
        search:CaptureFocus()
    end

    installDoctor(window, gui, t, root, scale)
    window:RegisterCommand("Toggle UI", function()
        root.Visible = not root.Visible
        toggle.Visible = not root.Visible
    end, "Show or hide the main window")
    window:RegisterCommand("Open Main", function() window:SelectTab("Main"); root.Visible = true end, "Open the built-in page")
    window:RegisterCommand("Close Palette", function()
        if window.Palette then window.Palette:Destroy(); window.Palette = nil; window.PaletteSearch = nil end
    end, "Close the command search")

    -- Built-in Main tab: always created first and protected from removal.
    local mainTab = window:CreateTab("Main", "dashboard")
    local playerSection = mainTab:CreateSection("Player Overview")
    playerSection:CreatePlayerSpectator({
        Title = "Players in this server",
    })
    local welcomeSection = mainTab:CreateSection("Welcome")
    welcomeSection:CreateParagraph({
        Content = "Welcome to Boll UI. Add your own sections to Main, or create additional tabs for your project settings.",
    })

    buildCredits(window, t)

    -- Search tab: finds functions in every tab; tap a result to open its tab.
    local searchTab = window:CreateTab("Search", "search")
    searchTab.Button.LayoutOrder = 999
    local results = searchTab:CreateSection("Results", "Full")
    local query = searchTab.Page:FindFirstChild("Search")
    query.PlaceholderText = "Search all functions..."
    query:GetPropertyChangedSignal("Text"):Connect(function()
        for _, child in ipairs(results.Frame:GetChildren()) do
            if child.Name == "Result" then child:Destroy() end
        end
        results.Frame.Visible = true
        local wanted, count = string.lower(query.Text), 0
        if wanted == "" then return end
        for name, tab in pairs(window.Tabs) do
            if tab ~= searchTab then
                for _, frame in ipairs(tab.Sections or {}) do
                    for _, item in ipairs(frame:GetDescendants()) do
                        if count < 25 and (item:IsA("TextLabel") or item:IsA("TextButton"))
                            and item.Name ~= "Heading"
                            and string.find(string.lower(item.Text), wanted, 1, true) then
                            count += 1
                            local hit = button(results.Frame, item.Text .. "  ·  " .. name, t, 32)
                            hit.Name = "Result"
                            hit.LayoutOrder = count
                            hit.TextTruncate = Enum.TextTruncate.AtEnd
                            hit.Activated:Connect(function() window:SelectTab(name) end)
                        end
                    end
                end
            end
        end
    end)

    return window
end

function Tab:CreateSection(sectionName, side)
    local t = self.Theme
    if self.AutoIcon and not self._iconWatch then
        -- the icon follows what is inside the tab: the most frequent topic wins
        local pending = false
        local function refresh()
            pending = false
            local score, best, top = {}, nil, 0
            for _, item in ipairs(self.Page:GetDescendants()) do
                if item:IsA("TextLabel") or item:IsA("TextButton") then
                    local key = iconForName(item.Text)
                    if key then
                        score[key] = (score[key] or 0) + (item.Name == "Heading" and 3 or 1)
                        if score[key] > top then best, top = key, score[key] end
                    end
                end
            end
            if best and best ~= self._iconKey then
                self._iconKey = best
                self.SetIcon(best)
            end
        end
        self._iconWatch = self.Page.DescendantAdded:Connect(function()
            if not pending then
                pending = true
                task.defer(refresh)
            end
        end)
    end
    -- side: nil (alternate), "Left", "Right" or "Full"
    self.Sections = self.Sections or {}
    self.Order = (self.Order or 0) + 1
    local parent = self.Page
    if side == "Full" or self.Name == "Main" then
        self.Columns = nil
    else
        if not self.Columns then
            local row = make("Frame", {Name = "Columns", BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = self.Order}, self.Page)
            local columns = {Count = 0}
            for index, key in ipairs({"Left", "Right"}) do
                columns[key] = make("Frame", {Name = key, BackgroundTransparency = 1,
                    Position = UDim2.new((index - 1) * 0.5, (index - 1) * 5, 0, 0),
                    Size = UDim2.new(0.5, -5, 0, 0), AutomaticSize = Enum.AutomaticSize.Y}, row)
                make("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, columns[key])
            end
            self.Columns = columns
        end
        self.Columns.Count += 1
        parent = self.Columns[side or (self.Columns.Count % 2 == 1 and "Left" or "Right")] or self.Columns.Left
    end
    local frame = make("Frame", {
        Name = "Section",
        BackgroundColor3 = t.Panel,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 60),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = self.Order,
    }, parent)
    table.insert(self.Sections, frame)
    corner(frame, 11)
    stroke(frame, t.Stroke, 0.1)
    local padding = make("UIPadding", {
        PaddingTop = UDim.new(0, 12),
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 13),
        PaddingRight = UDim.new(0, 13),
    }, frame)
    local list = make("UIListLayout", {
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, frame)
    local heading = label(frame, sectionName or "Section", 14, t.Text, Enum.Font.GothamMedium)
    heading.Size = UDim2.new(1, 0, 0, 22)
    heading.Name = "Heading"
    return setmetatable({Frame = frame, Theme = t, Library = self.Window.Library}, Section)
end

local function accentButton(b, theme)
    b.BackgroundColor3 = theme.Accent
    b.TextColor3 = Color3.new(1, 1, 1)
    b.TextTruncate = Enum.TextTruncate.AtEnd
    local outline = b:FindFirstChildOfClass("UIStroke")
    outline.Color = theme.Accent2
    b.MouseEnter:Connect(function() tween(outline, 0.14, {Color = Color3.new(1, 1, 1), Transparency = 0.3}, "ButtonHover") end)
    b.MouseLeave:Connect(function() tween(outline, 0.14, {Color = theme.Accent2, Transparency = 0}, "ButtonHover") end)
end

function Section:CreateParagraph(options)
    options = options or {}
    local wrap = make("Frame", {
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 54),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, self.Frame)
    corner(wrap, 8)
    local pad = make("UIPadding", {
        PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9),
        PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
    }, wrap)
    local txt = label(wrap, options.Content or "", 12, self.Theme.Muted)
    txt.Size = UDim2.new(1, 0, 0, 0)
    return {Set = function(_, value) txt.Text = tostring(value) end}
end

function Section:CreateButton(options)
    options = options or {}
    local b = button(self.Frame, options.Name or "Button", self.Theme, 34)
    accentButton(b, self.Theme)
    if not options.Callback then b:SetAttribute("BollMissingHandler", true) end
    b.Activated:Connect(function()
        if options.Callback then task.spawn(options.Callback) end
    end)
    return {Button = b, SetText = function(_, value) b.Text = tostring(value) end}
end

function Section:CreateToggle(options)
    options = options or {}
    local value = options.Default == true
    local row = make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 38),
    }, self.Frame)
    local name = label(row, options.Name or "Toggle", 13, self.Theme.Text, Enum.Font.GothamMedium)
    name.Size = UDim2.new(1, -70, 1, 0)
    local track = make("TextButton", {
        AutoButtonColor = false,
        Text = "",
        BackgroundColor3 = value and self.Theme.Accent or self.Theme.Panel2,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(48, 26),
    }, row)
    corner(track, 13)
    local knob = make("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(20, 20),
        Position = value and UDim2.new(1, -23, 0.5, -10) or UDim2.fromOffset(3, 3),
    }, track)
    corner(knob, 10)
    local api = {}
    local function set(nextValue, fire)
        value = nextValue == true
        tween(track, 0.15, {BackgroundColor3 = value and self.Theme.Accent or self.Theme.Panel2}, "Toggle")
        tween(knob, 0.15, {Position = value and UDim2.new(1, -23, 0.5, -10) or UDim2.fromOffset(3, 3)}, "Toggle")
        if fire and options.Callback then task.spawn(options.Callback, value) end
    end
    track.Activated:Connect(function() set(not value, true) end)
    api.Set = function(_, nextValue) set(nextValue, false) end
    api.Get = function() return value end
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateSlider(options)
    options = options or {}
    local min = tonumber(options.Min) or 0
    local max = tonumber(options.Max) or 100
    if max <= min then max = min + 1 end
    local value = math.clamp(tonumber(options.Default) or min, min, max)
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 58)}, self.Frame)
    local title = label(row, options.Name or "Slider", 12, self.Theme.Text, Enum.Font.GothamMedium)
    title.Size = UDim2.new(1, -70, 0, 20)
    local valueText = make("TextLabel", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(65, 20),
        Text = tostring(value), TextColor3 = self.Theme.Accent,
        TextSize = 12, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Right,
    }, row)
    local rail = make("TextButton", {
        AutoButtonColor = false, Text = "", BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0, Position = UDim2.fromOffset(0, 32),
        Size = UDim2.new(1, 0, 0, 7),
    }, row)
    corner(rail, 5)
    local fill = make("Frame", {
        BackgroundColor3 = self.Theme.Accent, BorderSizePixel = 0,
        Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
    }, rail)
    corner(fill, 5)
    local knob = make("Frame", {BackgroundColor3 = self.Theme.Accent2, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5),
        Size = UDim2.fromOffset(15, 15)}, fill)
    corner(knob, 8)
    local dragging = false
    local function set(v, fire)
        value = math.clamp(tonumber(v) or min, min, max)
        local alpha = (value - min) / (max - min)
        tween(fill, 0.08, {Size = UDim2.new(alpha, 0, 1, 0)}, "SliderDrag")
        valueText.Text = tostring(math.floor(value * 100 + 0.5) / 100)
        if fire and options.Callback then task.spawn(options.Callback, value) end
    end
    local function fromX(x)
        local alpha = math.clamp((x - rail.AbsolutePosition.X) / rail.AbsoluteSize.X, 0, 1)
        set(min + (max - min) * alpha, true)
    end
    rail.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            fromX(input.Position.X)
        end
    end)
    trackConnection(self.Library, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            fromX(input.Position.X)
        end
    end))
    trackConnection(self.Library, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
    local api = {
        Set = function(_, v) set(v, false) end,
        Get = function() return value end,
    }
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateDropdown(options)
    options = options or {}
    local values = options.Options or {}
    local selected = options.Default or values[1] or "None"
    local open = false
    local holder = make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 38),
        ClipsDescendants = true,
    }, self.Frame)
    local head = button(holder, (options.Name or "Dropdown") .. "   •   " .. tostring(selected), self.Theme, 36)
    local arrow
    head.TextTruncate = Enum.TextTruncate.AtEnd
    arrow = pngIcon(head, "chevron", UDim2.new(1, -24, 0.5, -7), 14)
    head.Activated:Connect(function()
        open = not open
        arrow.Rotation = open and 180 or 0
        holder.Size = UDim2.new(1, 0, 0, open and (40 + math.min(#values, 5) * 34) or 38)
        head.Text = (options.Name or "Dropdown") .. "   •   " .. tostring(selected)
    end)
    local list = make("ScrollingFrame", {
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 1, -40),
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3, ScrollBarImageColor3 = self.Theme.Accent,
    }, holder)
    make("UIListLayout", {Padding = UDim.new(0, 4)}, list)
    local function refresh()
        for _, child in ipairs(list:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        for _, item in ipairs(values) do
            local opt = button(list, tostring(item), self.Theme, 30)
            opt.Activated:Connect(function()
                selected = item
                open = false
                arrow.Rotation = 0
                holder.Size = UDim2.new(1, 0, 0, 38)
                head.Text = (options.Name or "Dropdown") .. "   •   " .. tostring(selected)
                if options.Callback then task.spawn(options.Callback, selected) end
            end)
        end
    end
    refresh()
    local api = {
        Set = function(_, v)
            selected = v
            head.Text = (options.Name or "Dropdown") .. "   •   " .. tostring(selected)
        end,
        Get = function() return selected end,
        Refresh = function(_, newValues) values = newValues or {}; refresh() end,
    }
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

-- Built-in player carousel + local camera spectating.
-- Intended for experiences you own/control. It uses standard Roblox APIs only.
function Section:CreatePlayerSpectator(options)
    options = options or {}
    local t = self.Theme
    local localPlayer = Players.LocalPlayer
    local currentPlayers = {}
    local selectedPlayer = nil
    local spectatingPlayer = nil
    local previousCameraSubject = nil
    local followConnection = nil
    local rows = {}

    local header = label(self.Frame, options.Title or "Players in this server", 12, t.Muted, Enum.Font.GothamMedium)
    local list = make("ScrollingFrame", {Name = "PlayerList", BackgroundTransparency = 1,
        BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 216), CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
        ScrollBarImageColor3 = t.Accent}, self.Frame)
    make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, list)

    local function subjectOf(player)
        local character = player and player.Character
        if not character then return nil end
        return character:FindFirstChildOfClass("Humanoid")
            or character:FindFirstChild("HumanoidRootPart")
            or character.PrimaryPart
    end

    local function refreshButtons()
        for player, row in pairs(rows) do
            if row.Button then
                local watching = player == spectatingPlayer
                row.Button.Text = watching and "Stop" or "Spectate"
                row.Button.BackgroundColor3 = watching and t.Bad or t.Accent
            end
        end
    end

    local function restoreCamera()
        if followConnection then
            followConnection:Disconnect()
            followConnection = nil
        end
        spectatingPlayer = nil
        refreshButtons()
        local camera = workspace.CurrentCamera
        if not camera then return end
        camera.CameraSubject = subjectOf(localPlayer) or previousCameraSubject
        camera.CameraType = Enum.CameraType.Custom
    end

    -- runs only while spectating, so respawns do not drop the view
    local function follow()
        local camera = workspace.CurrentCamera
        local subject = subjectOf(spectatingPlayer)
        if not camera or not subject then return end
        if camera.CameraSubject ~= subject then camera.CameraSubject = subject end
        if camera.CameraType ~= Enum.CameraType.Custom then camera.CameraType = Enum.CameraType.Custom end
    end

    local function toggleSpectate(player)
        selectedPlayer = player
        if spectatingPlayer == player then return restoreCamera() end
        local camera = workspace.CurrentCamera
        if not camera then return end
        if not spectatingPlayer then previousCameraSubject = camera.CameraSubject end
        spectatingPlayer = player
        if not followConnection then
            followConnection = trackConnection(self.Library, game:GetService("RunService").RenderStepped:Connect(follow))
        end
        follow()
        refreshButtons()
    end

    local function addRow(player, order)
        local isMe = player == localPlayer
        local card = make("Frame", {Name = "PlayerRow", BackgroundColor3 = t.Panel2,
            BorderSizePixel = 0, Size = UDim2.new(1, -8, 0, 48), LayoutOrder = order}, list)
        corner(card, 10)
        local avatar = make("ImageLabel", {BackgroundColor3 = t.Panel, BorderSizePixel = 0,
            Position = UDim2.fromOffset(6, 5), Size = UDim2.fromOffset(38, 38),
            Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(player.UserId) .. "&w=150&h=150"}, card)
        corner(avatar, 19)
        stroke(avatar, t.Accent, 0.1)
        local name = label(card, player.DisplayName .. (isMe and " (you)" or ""), 13, t.Text, Enum.Font.GothamMedium)
        name.Position = UDim2.fromOffset(52, 5)
        name.Size = UDim2.new(1, -150, 0, 20)
        name.TextTruncate = Enum.TextTruncate.AtEnd
        local user = label(card, "@" .. player.Name, 11, t.Muted)
        user.Position = UDim2.fromOffset(52, 25)
        user.Size = UDim2.new(1, -150, 0, 18)
        local action
        if not isMe then
            action = button(card, "Spectate", t, 30)
            action.Size = UDim2.fromOffset(86, 30)
            action.Position = UDim2.new(1, -94, 0, 9)
            action.BackgroundColor3 = t.Accent
            action.Activated:Connect(function() toggleSpectate(player) end)
        end
        rows[player] = {Card = card, Button = action}
    end

    local function render(leaving)
        if not list.Parent then return end
        for _, row in pairs(rows) do row.Card:Destroy() end
        rows, currentPlayers = {}, {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer and player ~= leaving then
                table.insert(currentPlayers, player)
            end
        end
        table.sort(currentPlayers, function(a, b)
            return string.lower(a.DisplayName) < string.lower(b.DisplayName)
        end)
        if localPlayer then addRow(localPlayer, 0) end
        for index, player in ipairs(currentPlayers) do addRow(player, index) end
        header.Text = (options.Title or "Players in this server") .. "  (" .. (#currentPlayers + 1) .. ")"
        refreshButtons()
    end

    trackConnection(self.Library, Players.PlayerAdded:Connect(function() render() end))
    trackConnection(self.Library, Players.PlayerRemoving:Connect(function(player)
        if player == spectatingPlayer then restoreCamera() end
        if player == selectedPlayer then selectedPlayer = nil end
        render(player)
    end))
    self.Library.Screen.Destroying:Connect(function()
        if spectatingPlayer then restoreCamera() end
    end)

    render()
    return {
        Refresh = function() render() end,
        GetSelectedPlayer = function() return selectedPlayer end,
        StopSpectating = restoreCamera,
    }
end

function Section:CreateDivider()
    local line = make("Frame", {
        BackgroundColor3 = self.Theme.Stroke,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 1),
    }, self.Frame)
    return line
end

function Section:CreateMultiDropdown(options)
    options = options or {}
    local values = options.Options or {}
    local selected = {}
    for _, item in ipairs(options.Default or {}) do selected[item] = true end
    local holder = make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 38),
        ClipsDescendants = true,
    }, self.Frame)
    local head = button(holder, options.Name or "Select items", self.Theme, 36)
    local list = make("ScrollingFrame", {
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 1, -40),
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3, ScrollBarImageColor3 = self.Theme.Accent,
    }, holder)
    make("UIListLayout", {Padding = UDim.new(0, 4)}, list)
    local function getValues()
        local result = {}
        for _, item in ipairs(values) do if selected[item] then table.insert(result, item) end end
        return result
    end
    local function updateTitle()
        local chosen = getValues()
        head.Text = (options.Name or "Select items") .. " • " .. (#chosen > 0 and table.concat(chosen, ", ") or "None")
    end
    local updaters = {}
    for _, item in ipairs(values) do
        local optionButton = button(list, tostring(item), self.Theme, 30)
        local function updateOption()
            optionButton.Text = (selected[item] and "✓  " or "＋  ") .. tostring(item)
            optionButton.BackgroundColor3 = selected[item] and self.Theme.Accent:Lerp(self.Theme.Panel2, 0.55) or self.Theme.Panel2
        end
        updateOption()
        table.insert(updaters, updateOption)
        optionButton.Activated:Connect(function()
            selected[item] = not selected[item]
            updateOption()
            updateTitle()
            if options.Callback then task.spawn(options.Callback, getValues()) end
        end)
    end
    local expanded = false
    head.Activated:Connect(function()
        expanded = not expanded
        holder.Size = UDim2.new(1, 0, 0, expanded and (40 + math.min(#values, 5) * 34) or 38)
    end)
    updateTitle()
    local api = {
        Get = getValues,
        Set = function(_, newSelection)
            selected = {}
            for _, item in ipairs(newSelection or {}) do selected[item] = true end
            for _, updateOption in ipairs(updaters) do updateOption() end
            updateTitle()
        end,
        Refresh = function() end,
    }
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateColorPicker(options)
    options = options or {}
    local initial = typeof(options.Default) == "Color3" and options.Default or Color3.fromRGB(157, 91, 255)
    local hue, saturation, brightness = initial:ToHSV()
    local row = make("Frame", {
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 34),
    }, self.Frame)
    corner(row, 8)
    local swatch = make("Frame", {
        BackgroundColor3 = initial,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(7, 7),
        Size = UDim2.fromOffset(20, 20),
    }, row)
    corner(swatch, 6)
    local caption = label(row, options.Name or "Color", 12, self.Theme.Text)
    caption.Position = UDim2.fromOffset(36, 0)
    caption.Size = UDim2.new(1, -44, 1, 0)

    local updating = false
    local hueControl, saturationControl, brightnessControl
    local function currentColor()
        return Color3.fromHSV(hue, saturation, brightness)
    end
    local function update(fire)
        local color = currentColor()
        swatch.BackgroundColor3 = color
        if options.Callback and fire then task.spawn(options.Callback, color) end
        return color
    end
    hueControl = self:CreateSlider({
        Name = (options.Name or "Color") .. " · Hue",
        Min = 0, Max = 360, Default = hue * 360,
        Callback = function(v)
            if updating then return end
            hue = (v % 360) / 360
            update(true)
        end,
    })
    saturationControl = self:CreateSlider({
        Name = (options.Name or "Color") .. " · Saturation",
        Min = 0, Max = 1, Default = saturation,
        Callback = function(v)
            if updating then return end
            saturation = v
            update(true)
        end,
    })
    brightnessControl = self:CreateSlider({
        Name = (options.Name or "Color") .. " · Brightness",
        Min = 0, Max = 1, Default = brightness,
        Callback = function(v)
            if updating then return end
            brightness = v
            update(true)
        end,
    })
    local api = {
        Get = function() return currentColor() end,
        Set = function(_, color)
            if typeof(color) ~= "Color3" then return false end
            hue, saturation, brightness = color:ToHSV()
            updating = true
            hueControl:Set(hue * 360)
            saturationControl:Set(saturation)
            brightnessControl:Set(brightness)
            updating = false
            update(false)
            return true
        end,
        Object = row,
    }
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateColorPreset(options)
    options = options or {}
    local presets = options.Presets or {
        {Name = "Violet", Color = Color3.fromRGB(157, 91, 255)},
        {Name = "Ocean", Color = Color3.fromRGB(65, 160, 255)},
        {Name = "Rose", Color = Color3.fromRGB(255, 91, 143)},
        {Name = "Mint", Color = Color3.fromRGB(65, 218, 175)},
    }
    local selected = options.Default or presets[1]
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 42)}, self.Frame)
    local title = label(row, options.Name or "Accent preset", 12, self.Theme.Text, Enum.Font.GothamMedium)
    title.Size = UDim2.new(0.45, 0, 1, 0)
    local choices = make("Frame", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0.55, 0, 0, 30),
    }, row)
    local layout = make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 7),
    }, choices)
    for _, preset in ipairs(presets) do
        local swatch = make("TextButton", {
            AutoButtonColor = false, Text = "", BackgroundColor3 = preset.Color,
            BorderSizePixel = 0, Size = UDim2.fromOffset(26, 26),
        }, choices)
        corner(swatch, 13)
        stroke(swatch, self.Theme.Text, 0.55)
        swatch.Activated:Connect(function()
            selected = preset
            if options.Callback then task.spawn(options.Callback, preset.Color, preset.Name) end
        end)
    end
    local api = {
        Get = function() return selected end,
        Set = function(_, value)
            for _, preset in ipairs(presets) do
                if preset.Name == value or preset == value then selected = preset break end
            end
        end,
    }
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateLabel(options)
    options = options or {}
    local txt = label(self.Frame, options.Text or options.Name or "Label", options.TextSize or 12,
        options.Color or self.Theme.Muted, options.Bold and Enum.Font.GothamMedium or Enum.Font.Gotham)
    txt.Size = UDim2.new(1, 0, 0, options.Height or 22)
    txt.TextXAlignment = options.Alignment or Enum.TextXAlignment.Left
    local api = {
        Set = function(_, value) txt.Text = tostring(value) end,
        Get = function() return txt.Text end,
        Object = txt,
    }
    return api
end

function Section:CreateProgressBar(options)
    options = options or {}
    local min = tonumber(options.Min) or 0
    local max = tonumber(options.Max) or 100
    if max <= min then max = min + 1 end
    local value = math.clamp(tonumber(options.Default) or min, min, max)
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 48)}, self.Frame)
    local title = label(row, options.Name or "Progress", 12, self.Theme.Text, Enum.Font.GothamMedium)
    title.Size = UDim2.new(1, -70, 0, 18)
    local valueLabel = make("TextLabel", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(65, 18),
        Text = tostring(value), TextColor3 = self.Theme.Muted, TextSize = 11,
        Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Right,
    }, row)
    local rail = make("Frame", {
        BackgroundColor3 = self.Theme.Panel2, BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 27), Size = UDim2.new(1, 0, 0, 8),
    }, row)
    corner(rail, 5)
    local fill = make("Frame", {
        BackgroundColor3 = options.Color or self.Theme.Accent,
        BorderSizePixel = 0,
        Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
    }, rail)
    corner(fill, 5)
    local function set(v)
        value = math.clamp(tonumber(v) or min, min, max)
        tween(fill, 0.22, {Size = UDim2.new((value - min) / (max - min), 0, 1, 0)}, "SliderUpdate")
        valueLabel.Text = tostring(math.floor(value * 100 + 0.5) / 100)
    end
    return {Set = function(_, v) set(v) end, Get = function() return value end}
end

function Section:CreateStepper(options)
    options = options or {}
    local min = tonumber(options.Min) or 0
    local max = tonumber(options.Max) or 10
    local step = math.max(tonumber(options.Step) or 1, 0.001)
    if max < min then max = min end
    local value = math.clamp(tonumber(options.Default) or min, min, max)
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38)}, self.Frame)
    local title = label(row, options.Name or "Value", 12, self.Theme.Text, Enum.Font.GothamMedium)
    title.Size = UDim2.new(1, -132, 1, 0)
    local minus = button(row, "−", self.Theme, 30)
    minus.Size = UDim2.fromOffset(32, 30)
    minus.Position = UDim2.new(1, -112, 0, 4)
    local valueLabel = make("TextLabel", {
        BackgroundColor3 = self.Theme.Panel2, BorderSizePixel = 0,
        Position = UDim2.new(1, -76, 0, 4), Size = UDim2.fromOffset(40, 30),
        Text = tostring(value), TextColor3 = self.Theme.Text, TextSize = 12,
        Font = Enum.Font.GothamMedium,
    }, row)
    corner(valueLabel, 7)
    local plus = button(row, "+", self.Theme, 30)
    plus.Size = UDim2.fromOffset(32, 30)
    plus.Position = UDim2.new(1, -32, 0, 4)
    local function set(v, fire)
        value = math.clamp(math.floor((v - min) / step + 0.5) * step + min, min, max)
        valueLabel.Text = tostring(value)
        if fire and options.Callback then task.spawn(options.Callback, value) end
    end
    minus.Activated:Connect(function() set(value - step, true) end)
    plus.Activated:Connect(function() set(value + step, true) end)
    local api = {Set = function(_, v) set(v, false) end, Get = function() return value end}
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateButtonGroup(options)
    options = options or {}
    local items = options.Buttons or {}
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38)}, self.Frame)
    local layout = make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        Padding = UDim.new(0, 7),
    }, row)
    local refs = {}
    local width = (#items > 0) and (1 / #items) or 1
    for index, item in ipairs(items) do
        local name = type(item) == "table" and item.Name or tostring(item)
        local callback = type(item) == "table" and item.Callback or nil
        local b = button(row, name, self.Theme, 36)
        b.Size = UDim2.new(width, -7, 0, 34)
        accentButton(b, self.Theme)
        if not callback and not options.Callback then b:SetAttribute("BollMissingHandler", true) end
        b.Activated:Connect(function()
            if callback then task.spawn(callback) end
            if options.Callback then task.spawn(options.Callback, name, index) end
        end)
        refs[index] = b
    end
    return refs
end

function Section:CreateRadioGroup(options)
    options = options or {}
    local values = options.Options or {}
    local selected = options.Default or values[1]
    local row = make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, math.max(1, #values) * 34),
    }, self.Frame)
    local layout = make("UIListLayout", {Padding = UDim.new(0, 4)}, row)
    local buttons = {}
    local function refresh()
        for value, b in pairs(buttons) do
            b.BackgroundColor3 = value == selected and self.Theme.Accent:Lerp(self.Theme.Panel2, 0.45) or self.Theme.Panel2
            b.Text = (value == selected and "◉   " or "○   ") .. tostring(value)
        end
    end
    for _, value in ipairs(values) do
        local b = button(row, tostring(value), self.Theme, 30)
        b.TextXAlignment = Enum.TextXAlignment.Left
        buttons[value] = b
        b.Activated:Connect(function()
            selected = value
            refresh()
            if options.Callback then task.spawn(options.Callback, selected) end
        end)
    end
    refresh()
    local api = {
        Get = function() return selected end,
        Set = function(_, value) selected = value; refresh() end,
    }
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateSearchBox(options)
    options = options or {}
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40)}, self.Frame)
    local input = make("TextBox", {
        ClearTextOnFocus = false,
        PlaceholderText = options.Placeholder or "Search...",
        Text = options.Default or "",
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        TextColor3 = self.Theme.Text,
        PlaceholderColor3 = self.Theme.Muted,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    corner(input, 9)
    make("UIPadding", {PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11)}, input)
    local connection = input:GetPropertyChangedSignal("Text"):Connect(function()
        if options.Callback then task.spawn(options.Callback, input.Text) end
    end)
    return {
        Get = function() return input.Text end,
        Set = function(_, value) input.Text = tostring(value) end,
        Disconnect = function() connection:Disconnect() end,
    }
end

function Section:CreateConfirmButton(options)
    options = options or {}
    local state = false
    local b = button(self.Frame, options.Name or "Confirm action", self.Theme, 38)
    if not options.Callback then b:SetAttribute("BollMissingHandler", true) end
    b.Activated:Connect(function()
        if not state then
            state = true
            b.Text = options.ConfirmText or "Tap again to confirm"
            b.BackgroundColor3 = self.Theme.Bad
            task.delay(options.ConfirmWindow or 3, function()
                if b and b.Parent and state then
                    state = false
                    b.Text = options.Name or "Confirm action"
                    b.BackgroundColor3 = self.Theme.Panel2
                end
            end)
            return
        end
        state = false
        b.Text = options.Name or "Confirm action"
        b.BackgroundColor3 = self.Theme.Panel2
        if options.Callback then task.spawn(options.Callback) end
    end)
    return b
end

function Section:CreateCollapsible(options)
    options = options or {}
    local heading = button(self.Frame, (options.Name or "More settings") .. "   ▾", self.Theme, 36)
    local body = make("Frame", {
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        ClipsDescendants = true,
    }, self.Frame)
    corner(body, 9)
    local opened = false
    heading.Activated:Connect(function()
        opened = not opened
        local targetHeight = opened and (options.Height or 120) or 0
        tween(body, 0.2, {Size = UDim2.new(1, 0, 0, targetHeight)}, "SectionExpand")
        heading.Text = (options.Name or "More settings") .. (opened and "   ▴" or "   ▾")
    end)
    return body
end

function Section:CreateStatusCard(options)
    options = options or {}
    local card = make("Frame", {
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 68),
    }, self.Frame)
    corner(card, 10)
    stroke(card, self.Theme.Stroke, 0.35)
    local dot = make("Frame", {
        BackgroundColor3 = options.Color or self.Theme.Good,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(12, 24),
        Size = UDim2.fromOffset(10, 10),
    }, card)
    corner(dot, 5)
    local title = label(card, options.Title or "System status", 12, self.Theme.Text, Enum.Font.GothamMedium)
    title.Position = UDim2.fromOffset(32, 12)
    title.Size = UDim2.new(1, -44, 0, 18)
    local detail = label(card, options.Description or "Everything is running normally.", 11, self.Theme.Muted)
    detail.Position = UDim2.fromOffset(32, 34)
    detail.Size = UDim2.new(1, -44, 0, 18)
    return {
        SetStatus = function(_, text, color)
            detail.Text = tostring(text)
            if color then tween(dot, 0.18, {BackgroundColor3 = color}, "StatusColor") end
        end,
        SetTitle = function(_, text) title.Text = tostring(text) end,
        Object = card,
    }
end

function Section:CreateInfoCard(options)
    options = options or {}
    local card = make("Frame", {
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, options.Height or 82),
    }, self.Frame)
    corner(card, 10)
    stroke(card, self.Theme.Stroke, 0.4)
    local heading = label(card, options.Title or "Information", 13, self.Theme.Text, Enum.Font.GothamMedium)
    heading.Position = UDim2.fromOffset(12, 9)
    heading.Size = UDim2.new(1, -24, 0, 20)
    local body = label(card, options.Description or "", 11, self.Theme.Muted)
    body.Position = UDim2.fromOffset(12, 32)
    body.Size = UDim2.new(1, -24, 0, options.Height and options.Height - 38 or 40)
    return {
        SetTitle = function(_, value) heading.Text = tostring(value) end,
        SetDescription = function(_, value) body.Text = tostring(value) end,
        Object = card,
    }
end

function Section:CreateSegmentedControl(options)
    options = options or {}
    local values = options.Options or {}
    local selected = options.Default or values[1]
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38)}, self.Frame)
    local layout = make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        Padding = UDim.new(0, 5),
    }, row)
    local buttons = {}
    local function refresh()
        for value, item in pairs(buttons) do
            local active = value == selected
            tween(item, 0.12, {
                BackgroundColor3 = active and self.Theme.Accent or self.Theme.Panel2,
            }, "SegmentedSwitch")
            item.TextColor3 = active and Color3.new(1, 1, 1) or self.Theme.Text
        end
    end
    for _, value in ipairs(values) do
        local item = button(row, tostring(value), self.Theme, 36)
        item.Size = UDim2.new(1 / math.max(1, #values), -5, 0, 36)
        buttons[value] = item
        item.Activated:Connect(function()
            selected = value
            refresh()
            if options.Callback then task.spawn(options.Callback, value) end
        end)
    end
    refresh()
    local api = {
        Get = function() return selected end,
        Set = function(_, value) selected = value; refresh() end,
    }
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateSwitchGroup(options)
    options = options or {}
    local row = make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, math.max(1, # (options.Items or {})) * 38),
    }, self.Frame)
    make("UIListLayout", {Padding = UDim.new(0, 2)}, row)
    local controls = {}
    for _, item in ipairs(options.Items or {}) do
        local toggle = Section.CreateToggle({
            Frame = row,
            Theme = self.Theme,
            Library = self.Library,
        }, {
            Id = item.Id,
            Name = item.Name,
            Default = item.Default,
            Callback = item.Callback,
        })
        controls[item.Id or item.Name] = toggle
    end
    return controls
end

function Section:CreateNotificationButton(options)
    options = options or {}
    local b = button(self.Frame, options.Name or "Show notification", self.Theme, 38)
    b.Activated:Connect(function()
        self.Library:Notify(
            options.Title or "Boll UI",
            options.Message or "This is a themed notification.",
            options.Duration or 3,
            options.NotificationOptions or {}
        )
    end)
    return b
end

function Section:CreateKeybindHint(options)
    options = options or {}
    local card = make("Frame", {
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 42),
    }, self.Frame)
    corner(card, 8)
    local title = label(card, options.Name or "Shortcut", 11, self.Theme.Muted)
    title.Position = UDim2.fromOffset(10, 0)
    title.Size = UDim2.new(1, -90, 1, 0)
    local key = make("TextLabel", {
        BackgroundColor3 = self.Theme.Panel,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -8, 0.5, 0),
        Size = UDim2.fromOffset(68, 26),
        Text = options.Key or "CTRL + P",
        TextColor3 = self.Theme.Text,
        TextSize = 10,
        Font = Enum.Font.GothamMedium,
    }, card)
    corner(key, 6)
    return {SetKey = function(_, value) key.Text = tostring(value) end, Object = card}
end

function Section:CreateTextbox(options)
    options = options or {}
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 62)}, self.Frame)
    local title = label(row, options.Name or "Text input", 12, self.Theme.Text, Enum.Font.GothamMedium)
    title.Size = UDim2.new(1, 0, 0, 18)
    local input = make("TextBox", {
        ClearTextOnFocus = false,
        Text = options.Default or "",
        PlaceholderText = options.Placeholder or "Enter text...",
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 23),
        Size = UDim2.new(1, 0, 0, 36),
        TextColor3 = self.Theme.Text,
        PlaceholderColor3 = self.Theme.Muted,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    corner(input, 8)
    make("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, input)
    input.FocusLost:Connect(function(enterPressed)
        if options.Callback then task.spawn(options.Callback, input.Text, enterPressed) end
    end)
    local api = {Set = function(_, v) input.Text = tostring(v) end, Get = function() return input.Text end}
    if options.Id then self.Library:RegisterControl(options.Id, api) end
    return api
end

function Section:CreateKeybind(options)
    options = options or {}
    local current = options.Default or Enum.KeyCode.RightShift
    local listening = false
    local b = button(self.Frame, (options.Name or "Keybind") .. "   •   " .. current.Name, self.Theme, 38)
    b.Activated:Connect(function()
        listening = true
        b.Text = (options.Name or "Keybind") .. "   •   press a key"
    end)
    local connection
    connection = trackConnection(self.Library, UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if listening and input.UserInputType == Enum.UserInputType.Keyboard then
            current = input.KeyCode
            listening = false
            b.Text = (options.Name or "Keybind") .. "   •   " .. current.Name
            if options.Callback then task.spawn(options.Callback, current) end
        elseif not listening and input.KeyCode == current then
            if options.Callback then task.spawn(options.Callback, current) end
        end
    end))
    return {
        Set = function(_, key)
            if typeof(key) == "EnumItem" then current = key end
            b.Text = (options.Name or "Keybind") .. "   •   " .. current.Name
        end,
        Get = function() return current end,
        Disconnect = function() if connection then connection:Disconnect() end end,
    }
end


--[[
    Boll UI 5.0 extension layer
    --------------------------
    Live palette propagation, optional persistence adapter, modal confirmation,
    searchable target filtering, responsive camera replacement handling and
    runtime diagnostics. The public v4.x widget API remains available.
]]

local function paletteColor(value, oldTheme, newTheme)
    if typeof(value) ~= "Color3" then return value end
    for key, oldColor in pairs(oldTheme or {}) do
        if typeof(oldColor) == "Color3" and value == oldColor and newTheme[key] then
            return newTheme[key]
        end
    end
    return value
end

local function recolorTree(root, oldTheme, newTheme)
    if not root or not root.Parent then return end
    local function recolor(instance)
        -- Use a bounded property list, guarded per property for class compatibility.
        local candidates = {
            "BackgroundColor3", "TextColor3", "ImageColor3", "BorderColor3",
            "ScrollBarImageColor3", "PlaceholderColor3", "Color",
        }
        for _, property in ipairs(candidates) do
            local success, current = pcall(function() return instance[property] end)
            if success and typeof(current) == "Color3" then
                local nextColor = paletteColor(current, oldTheme, newTheme)
                if nextColor ~= current then
                    pcall(function() instance[property] = nextColor end)
                end
            end
        end
    end
    recolor(root)
    for _, descendant in ipairs(root:GetDescendants()) do
        recolor(descendant)
    end
end

local _originalSetTheme = BollUI.SetTheme
function BollUI:SetTheme(name)
    local nextTheme = Themes[name]
    if not nextTheme then return false, "Unknown theme: " .. tostring(name) end
    local previous = self.Theme or Themes[self.ThemeName] or Themes.Midnight
    self.ThemeName = name
    self.Theme = nextTheme

    local windows = self._windows or {}
    for index = #windows, 1, -1 do
        local window = windows[index]
        if not window or not window.Library or not window.Library.Screen or not window.Library.Screen.Parent then
            table.remove(windows, index)
        else
            recolorTree(window.Library.Screen, window._appliedTheme or previous, nextTheme)
            window._appliedTheme = nextTheme
            window.Theme = nextTheme
            for _, tab in pairs(window.Tabs or {}) do
                tab.Theme = nextTheme
            end
            for _, section in ipairs(window._sections or {}) do
                section.Theme = nextTheme
            end
        end
    end

    if self._onThemeChanged then
        local ok, err = pcall(self._onThemeChanged, name, nextTheme, previous)
        if not ok then warn("[Boll UI] Theme change callback failed: " .. tostring(err)) end
    end
    self:Notify("Boll UI", "Theme applied: " .. name, 2)
    return true
end

-- Persistence is adapter-based. The library never assumes a filesystem API exists.
-- Adapter methods use the legacy dot-call contract: Save(name, json), Load(name), Delete(name).
local PROFILE_NAME_MAX = 48
local PROFILE_JSON_MAX = 1024 * 1024

local function normalizeProfileName(value)
    local name = tostring(value or "")
    name = name:gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then return nil, "Profile name is required" end
    if #name > PROFILE_NAME_MAX then return nil, "Profile name is too long (max 48 characters)" end
    if name == "." or name == ".." then return nil, "Invalid profile name" end
    if name:find("[/\\:%*%?%\"<>|%c]") then
        return nil, "Profile name contains unsupported characters"
    end
    return name
end

function getOptionalRuntimeFunction(name)
    local fn
    pcall(function()
        if type(_G) == "table" and type(_G[name]) == "function" then fn = _G[name] end
    end)
    if not fn then
        pcall(function()
            if type(getgenv) == "function" then
                local env = getgenv()
                if type(env) == "table" and type(env[name]) == "function" then fn = env[name] end
            end
        end)
    end
    return fn
end

function BollUI:ValidateProfile(jsonText)
    if type(jsonText) ~= "string" then return false, "Profile data must be a JSON string" end
    if #jsonText > PROFILE_JSON_MAX then return false, "Profile JSON exceeds the 1 MB safety limit" end
    local ok, data = pcall(function()
        return game:GetService("HttpService"):JSONDecode(jsonText)
    end)
    if not ok or type(data) ~= "table" then return false, "Invalid Boll UI profile JSON" end
    if data.Library ~= nil and data.Library ~= "Boll UI" then
        return false, "Profile belongs to a different library"
    end
    if type(data.Controls) ~= "table" then return false, "Profile has no Controls table" end
    if data.Theme ~= nil and type(data.Theme) ~= "string" then
        return false, "Profile Theme must be a string"
    end
    for id in pairs(data.Controls) do
        if type(id) ~= "string" then return false, "Profile control IDs must be strings" end
    end
    return true, data
end

function BollUI:SetProfileStorage(adapter)
    if adapter == nil then
        self._profileStorage = nil
        return true
    end
    if type(adapter) ~= "table"
        or type(adapter.Save) ~= "function"
        or type(adapter.Load) ~= "function"
        or type(adapter.Delete) ~= "function" then
        return false, "Storage adapter must implement Save(name, json), Load(name), and Delete(name)"
    end
    if adapter.List ~= nil and type(adapter.List) ~= "function" then
        return false, "Optional adapter List() must be a function"
    end
    self._profileStorage = adapter
    return true
end

function BollUI:GetProfileStorageInfo()
    local adapter = self._profileStorage
    return {
        Configured = type(adapter) == "table",
        CanSave = type(adapter) == "table" and type(adapter.Save) == "function",
        CanLoad = type(adapter) == "table" and type(adapter.Load) == "function",
        CanDelete = type(adapter) == "table" and type(adapter.Delete) == "function",
        CanList = type(adapter) == "table" and type(adapter.List) == "function",
        Backend = type(adapter) == "table" and (adapter.Name or "Custom adapter") or "None",
    }
end

function BollUI:ListPersistentProfiles()
    local adapter = self._profileStorage
    if not adapter then return false, "No profile storage adapter configured" end
    if type(adapter.List) ~= "function" then
        return false, "The configured storage adapter does not support listing profiles"
    end
    local ok, result = pcall(adapter.List)
    if not ok then return false, tostring(result) end
    if type(result) ~= "table" then return false, "Storage adapter List() must return a table" end
    local names, seen = {}, {}
    for _, value in ipairs(result) do
        local name = normalizeProfileName(value)
        if name and not seen[name] then
            seen[name] = true
            table.insert(names, name)
        end
    end
    table.sort(names)
    return true, names
end

function BollUI:SavePersistentProfile(name)
    if not self._profileStorage then return false, "No profile storage adapter configured" end
    local safeName, nameError = normalizeProfileName(name)
    if not safeName then return false, nameError end
    local profile = self:CaptureProfile()
    profile.Name = safeName
    local ok, jsonOrError = pcall(function()
        return game:GetService("HttpService"):JSONEncode(profile)
    end)
    if not ok then return false, tostring(jsonOrError) end
    if type(jsonOrError) ~= "string" or #jsonOrError > PROFILE_JSON_MAX then
        return false, "Encoded profile exceeds the 1 MB safety limit"
    end
    local saved, result = pcall(self._profileStorage.Save, safeName, jsonOrError)
    if not saved then return false, tostring(result) end
    if result == false then return false, "Storage adapter rejected the save operation" end
    return true, result
end

function BollUI:LoadPersistentProfile(name)
    if not self._profileStorage then return false, "No profile storage adapter configured" end
    local safeName, nameError = normalizeProfileName(name)
    if not safeName then return false, nameError end
    local ok, jsonOrError = pcall(self._profileStorage.Load, safeName)
    if not ok then return false, tostring(jsonOrError) end
    local valid, dataOrError = self:ValidateProfile(jsonOrError)
    if not valid then return false, dataOrError end
    return self:ImportProfile(jsonOrError)
end

function BollUI:DeletePersistentProfile(name)
    if not self._profileStorage then return false, "No profile storage adapter configured" end
    local safeName, nameError = normalizeProfileName(name)
    if not safeName then return false, nameError end
    local ok, result = pcall(self._profileStorage.Delete, safeName)
    if not ok then return false, tostring(result) end
    if result == false then return false, "Storage adapter rejected the delete operation" end
    return true, result
end

-- Optional adapter for executors that expose the common file functions.
-- It only reads/writes JSON profile files; it never loads or executes file contents.
function BollUI:CreateFileProfileStorage(options)
    options = options or {}
    if type(options) ~= "table" then return nil, "Options must be a table" end
    local readfileFn = getOptionalRuntimeFunction("readfile")
    local writefileFn = getOptionalRuntimeFunction("writefile")
    local isfileFn = getOptionalRuntimeFunction("isfile")
    local makefolderFn = getOptionalRuntimeFunction("makefolder")
    local isfolderFn = getOptionalRuntimeFunction("isfolder")
    local delfileFn = getOptionalRuntimeFunction("delfile")
    local listfilesFn = getOptionalRuntimeFunction("listfiles")
    if not readfileFn or not writefileFn or not delfileFn then
        return nil, "This runtime does not expose the required readfile/writefile/delfile functions"
    end

    local folder = tostring(options.Folder or "BollUI_Profiles")
    folder = folder:gsub("\\", "/"):gsub("^/+", ""):gsub("/+$", "")
    if folder == "" or folder:find("//", 1, true) or folder:find("[%c:*?\"<>|]") then
        return nil, "Invalid profile storage folder"
    end
    for segment in folder:gmatch("[^/]+") do
        if segment == "." or segment == ".." then
            return nil, "Invalid profile storage folder"
        end
    end

    local function ensureFolder()
        if not makefolderFn then
            if isfolderFn then
                local ok, exists = pcall(isfolderFn, folder)
                if ok and exists then return true end
            end
            return false, "makefolder is unavailable and the profile folder may not exist"
        end
        local current = ""
        for segment in folder:gmatch("[^/]+") do
            current = current == "" and segment or (current .. "/" .. segment)
            local exists = false
            if isfolderFn then
                local checkOk, result = pcall(isfolderFn, current)
                exists = checkOk and result == true
            end
            if not exists then
                local makeOk, makeResult = pcall(makefolderFn, current)
                if not makeOk or makeResult == false then
                    if isfolderFn then
                        local checkOk, result = pcall(isfolderFn, current)
                        if checkOk and result == true then
                            exists = true
                        else
                            return false, tostring(makeResult)
                        end
                    else
                        return false, makeOk and "makefolder returned false" or tostring(makeResult)
                    end
                end
            end
        end
        return true
    end

    local adapter = {Name = "Executor filesystem"}
    function adapter.Save(name, json)
        local safeName, err = normalizeProfileName(name)
        if not safeName then return false, err end
        local folderOk, folderError = ensureFolder()
        if not folderOk then error(folderError) end
        local path = folder .. "/" .. safeName .. ".json"
        local ok, writeResult = pcall(writefileFn, path, json)
        if not ok then error(writeResult) end
        if writeResult == false then error("writefile returned false") end
        return true
    end
    function adapter.Load(name)
        local safeName, err = normalizeProfileName(name)
        if not safeName then error(err) end
        local path = folder .. "/" .. safeName .. ".json"
        if isfileFn then
            local ok, exists = pcall(isfileFn, path)
            if not ok or not exists then return nil end
        end
        local readOk, contents = pcall(readfileFn, path)
        if not readOk then error(contents) end
        return contents
    end
    function adapter.Delete(name)
        local safeName, err = normalizeProfileName(name)
        if not safeName then error(err) end
        local path = folder .. "/" .. safeName .. ".json"
        if isfileFn then
            local ok, exists = pcall(isfileFn, path)
            if ok and not exists then return false end
        end
        local deleteOk, deleteError = pcall(delfileFn, path)
        if not deleteOk then error(deleteError) end
        return true
    end
    if listfilesFn then
        function adapter.List()
            local folderOk = ensureFolder()
            if not folderOk then return {} end
            local listOk, paths = pcall(listfilesFn, folder)
            if not listOk then return {} end
            local names = {}
            if type(paths) == "table" then
                for _, path in ipairs(paths) do
                    if type(path) == "string" then
                        local base = path:match("([^/\\]+)%.json$")
                        local safeName = base and normalizeProfileName(base)
                        if safeName then table.insert(names, safeName) end
                    end
                end
            end
            return names
        end
    end
    return adapter
end

function BollUI:RunSelfTests()
    local results = {}
    local function test(name, callback)
        local ok, detail = pcall(callback)
        table.insert(results, {Name = name, Passed = ok and detail ~= false, Detail = ok and (detail or "OK") or tostring(detail)})
    end
    test("Theme registry", function()
        return type(self:GetThemes()) == "table" and self:GetTheme(self.ThemeName or "Terra") ~= nil
    end)
    test("Profile capture", function()
        local data = self:CaptureProfile()
        return type(data) == "table" and type(data.Controls) == "table"
    end)
    test("JSON codec", function()
        local json, err = self:ExportProfile()
        assert(json, err)
        local decoded = game:GetService("HttpService"):JSONDecode(json)
        return type(decoded) == "table" and type(decoded.Controls) == "table"
    end)
    test("Profile validation", function()
        local sample = game:GetService("HttpService"):JSONEncode({Library = "Boll UI", Controls = {}})
        local valid = self:ValidateProfile(sample)
        local invalid = self:ValidateProfile("not-json")
        return valid == true and invalid == false
    end)
    test("Profile storage info", function()
        local info = self:GetProfileStorageInfo()
        return type(info) == "table" and type(info.Configured) == "boolean"
    end)
    test("Control registry", function()
        return type(self._controls or {}) == "table"
    end)
    test("GUI root", function()
        return self.Screen == nil or (self.Screen:IsA("ScreenGui") and self.Screen.Parent ~= nil)
    end)
    local passed = 0
    for _, item in ipairs(results) do
        if item.Passed then passed = passed + 1 end
    end
    return {Passed = passed, Failed = #results - passed, Total = #results, Results = results}
end

local _originalCreateWindow = BollUI.CreateWindow
function BollUI:CreateWindow(options)
    local window = _originalCreateWindow(self, options)
    window._appliedTheme = self.Theme
    window.Theme = self.Theme
    window._sections = {}
    self._windows = self._windows or {}
    table.insert(self._windows, window)
    if self.Logo then
        local function applyLogo(parent, position, size)
            local image = make("ImageLabel", {
                Name = "BollCustomLogo",
                BackgroundTransparency = 1,
                Position = position,
                Size = UDim2.fromOffset(size, size),
                Image = self.Logo,
                ScaleType = Enum.ScaleType.Fit,
            }, parent)
            table.insert(window.LogoObjects, image)
        end
        applyLogo(window.Topbar, UDim2.fromOffset(14, 11), 42)
    end

    -- Camera replacement and viewport subscriptions are handled by the
    -- original CreateWindow implementation above; do not install a second
    -- CurrentCamera watcher here.

    local originalCreateTab = window.CreateTab
    function window:CreateTab(name, iconText)
        local tab = originalCreateTab(self, name, iconText)
        tab.Theme = self.Library.Theme
        return tab
    end

    function window:Confirm(options)
        options = options or {}
        local guiRoot = self.Library.Screen
        if not guiRoot or not guiRoot.Parent then return false, "Window is closed" end
        local overlay = make("Frame", {
            Name = "ConfirmOverlay",
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.42,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 220,
        }, guiRoot)
        local panel = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(360, 178),
            BackgroundColor3 = self.Library.Theme.Panel,
            BorderSizePixel = 0,
            ZIndex = 221,
        }, overlay)
        corner(panel, 13)
        stroke(panel, self.Library.Theme.Stroke, 0.1)
        local title = label(panel, options.Title or "Confirm action", 15, self.Library.Theme.Text, Enum.Font.GothamMedium)
        title.Position = UDim2.fromOffset(16, 13)
        title.Size = UDim2.new(1, -32, 0, 24)
        title.ZIndex = 222
        local body = label(panel, options.Message or "Are you sure you want to continue?", 12, self.Library.Theme.Muted)
        body.Position = UDim2.fromOffset(16, 43)
        body.Size = UDim2.new(1, -32, 0, 64)
        body.TextYAlignment = Enum.TextYAlignment.Top
        body.ZIndex = 222
        local cancel = button(panel, options.CancelText or "Cancel", self.Library.Theme, 34)
        cancel.Position = UDim2.new(0, 16, 1, -48)
        cancel.Size = UDim2.new(0.5, -22, 0, 34)
        cancel.ZIndex = 223
        local accept = button(panel, options.ConfirmText or "Confirm", self.Library.Theme, 34)
        accept.Position = UDim2.new(0.5, 6, 1, -48)
        accept.Size = UDim2.new(0.5, -22, 0, 34)
        accept.BackgroundColor3 = self.Library.Theme.Accent
        accept.ZIndex = 223
        local finished = false
        local function close(confirmed)
            if finished then return end
            finished = true
            overlay:Destroy()
            local callback = confirmed and options.OnConfirm or options.OnCancel
            if callback then task.spawn(callback) end
        end
        cancel.Activated:Connect(function() close(false) end)
        accept.Activated:Connect(function() close(true) end)
        return {Close = function() close(false) end, Object = overlay}
    end

    function window:CreateConfirmDialog(section, options)
        options = options or {}
        local trigger = section:CreateButton({
            Name = options.ButtonText or "Open confirmation",
            Callback = function()
                self:Confirm(options)
            end,
        })
        return trigger
    end

    return window
end

local _originalCreateSection = Tab.CreateSection
function Tab:CreateSection(name, side)
    local section = _originalCreateSection(self, name, side)
    self.Window._sections = self.Window._sections or {}
    table.insert(self.Window._sections, section)
    section.Theme = self.Window.Library.Theme
    return section
end

function Section:CreateSearchFilter(options)
    options = options or {}
    local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40)}, self.Frame)
    local input = make("TextBox", {
        ClearTextOnFocus = false,
        PlaceholderText = options.Placeholder or "Filter items...",
        Text = "",
        BackgroundColor3 = self.Theme.Panel2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        TextColor3 = self.Theme.Text,
        PlaceholderColor3 = self.Theme.Muted,
        TextSize = 12,
        Font = Enum.Font.Gotham,
    }, row)
    corner(input, 8)
    make("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, input)

    local targets = {}
    local function apply(query)
        local normalized = string.lower(tostring(query or ""))
        for _, item in ipairs(targets) do
            local object = item.Object
            if object and object.Parent then
                local searchable = string.lower(tostring(item.Text or object:GetAttribute("BollSearchText") or object.Name))
                object.Visible = normalized == "" or string.find(searchable, normalized, 1, true) ~= nil
            end
        end
        if options.Callback then task.spawn(options.Callback, query) end
    end
    local connection = input:GetPropertyChangedSignal("Text"):Connect(function()
        apply(input.Text)
    end)
    local api = {
        SetItems = function(_, items)
            targets = {}
            for _, item in ipairs(items or {}) do
                if typeof(item) == "Instance" then
                    table.insert(targets, {Object = item, Text = item:GetAttribute("BollSearchText") or item.Name})
                elseif type(item) == "table" and item.Object then
                    table.insert(targets, item)
                end
            end
            apply(input.Text)
        end,
        Set = function(_, value) input.Text = tostring(value or "") end,
        Get = function() return input.Text end,
        Disconnect = function() connection:Disconnect() end,
    }
    api:SetItems(options.Items or {})
    return api
end


-- Public customization API (Gen 2/3 compatibility layer).
BollUI._animationPresets = BollUI._animationPresets or {
    Default = {Duration = 0.18, EasingStyle = "Quart", EasingDirection = "Out"},
    Open = {Duration = 0.32, EasingStyle = "Back", EasingDirection = "Out"},
    Close = {Duration = 0.22, EasingStyle = "Quart", EasingDirection = "In"},
    TabSwitch = {Duration = 0.22, EasingStyle = "Quart", EasingDirection = "Out"},
    TabButton = {Duration = 0.18, EasingStyle = "Sine", EasingDirection = "Out"},
    ButtonHover = {Duration = 0.14, EasingStyle = "Sine", EasingDirection = "Out"},
    Notification = {Duration = 0.28, EasingStyle = "Quart", EasingDirection = "Out"},
    NotificationIn = {Duration = 0.32, EasingStyle = "Quart", EasingDirection = "Out"},
    NotificationOut = {Duration = 0.22, EasingStyle = "Quart", EasingDirection = "In"},
    NotificationReflow = {Duration = 0.20, EasingStyle = "Quart", EasingDirection = "Out"},
    NotificationTimer = {EasingStyle = "Linear", EasingDirection = "Out"},
    CommandPalette = {Duration = 0.25, EasingStyle = "Quart", EasingDirection = "Out"},
    Toggle = {Duration = 0.15, EasingStyle = "Sine", EasingDirection = "Out"},
    SliderDrag = {Duration = 0.08, EasingStyle = "Linear", EasingDirection = "Out"},
    SliderUpdate = {Duration = 0.22, EasingStyle = "Quart", EasingDirection = "Out"},
    SectionExpand = {Duration = 0.20, EasingStyle = "Quart", EasingDirection = "Out"},
    StatusColor = {Duration = 0.18, EasingStyle = "Sine", EasingDirection = "Out"},
    SegmentedSwitch = {Duration = 0.12, EasingStyle = "Sine", EasingDirection = "Out"},
}

function BollUI:SetColor(key, color)
    if type(key) ~= "string" or typeof(color) ~= "Color3" then
        return false, "SetColor expects a theme key and Color3"
    end
    local current = self.Theme or Themes[self.ThemeName] or Themes.Midnight
    local updated = table.clone(current)
    updated[key] = color
    self:RegisterTheme(self.ThemeName or "Custom", updated)
    return self:SetTheme(self.ThemeName or "Custom")
end

function BollUI:SetTitle(title, subtitle)
    self:SetBranding(title, subtitle)
    for _, window in ipairs(self._windows or {}) do
        if window and not window._destroyed then
            if window.TitleLabel then window.TitleLabel.Text = tostring(title or "Boll UI") end
            if window.SubtitleLabel and subtitle ~= nil then
                window.SubtitleLabel.Text = tostring(subtitle)
            end
        end
    end
    return true
end

function BollUI:SetLogo(asset)
    if type(asset) ~= "string" or asset == "" then
        return false, "Logo must be a non-empty asset URI"
    end
    if not (asset:match("^rbxassetid://%d+$") or asset:match("^https://")) then
        return false, "Logo must use rbxassetid:// or https://"
    end
    self.Logo = asset
    for _, window in ipairs(self._windows or {}) do
        if window and not window._destroyed then
            for _, object in ipairs(window.LogoObjects or {}) do
                if object and object.Parent then object.Image = asset end
            end
        end
    end
    return true
end

function BollUI:SetAnimation(name, config)
    if type(name) ~= "string" or type(config) ~= "table" then
        return false, "SetAnimation expects a name and configuration table"
    end
    local merged = table.clone(Motion.Config[name] or self._animationPresets[name] or {})
    for key, value in pairs(config) do merged[key] = value end
    if merged.Duration ~= nil then
        local value = tonumber(merged.Duration)
        if not value or value ~= value or value == math.huge or value == -math.huge or value < 0 or value > 10 then
            return false, "Animation Duration must be a finite number between 0 and 10 seconds"
        end
        merged.Duration = value
    end
    if merged.Delay ~= nil then
        local value = tonumber(merged.Delay)
        if not value or value ~= value or value == math.huge or value == -math.huge or value < 0 or value > 10 then
            return false, "Animation Delay must be a finite number between 0 and 10 seconds"
        end
        merged.Delay = value
    end
    if merged.Enabled ~= nil and type(merged.Enabled) ~= "boolean" then
        return false, "Animation Enabled must be a boolean"
    end
    if merged.EasingStyle and not resolveEnum(Enum.EasingStyle, merged.EasingStyle, nil) then
        return false, "Invalid EasingStyle"
    end
    if merged.EasingDirection and not resolveEnum(Enum.EasingDirection, merged.EasingDirection, nil) then
        return false, "Invalid EasingDirection"
    end
    Motion.Config[name] = merged
    return true
end

function BollUI:SetAnimationSpeed(speed)
    speed = tonumber(speed)
    if not speed or speed ~= speed or speed == math.huge or speed == -math.huge or speed < 0.1 or speed > 5 then
        return false, "Speed must be a finite number between 0.1 and 5"
    end
    Motion.Speed = speed
    return true
end

local function cancelActiveTweens()
    local active = {}
    for tw in pairs(Motion.ActiveTweens) do
        table.insert(active, tw)
    end
    for _, tw in ipairs(active) do
        pcall(function() tw:Cancel() end)
        Motion.ActiveTweens[tw] = nil
        Motion.ActiveTweenOwners[tw] = nil
    end
    for object, activeTween in pairs(Motion.ActiveTweenByObject) do
        if not Motion.ActiveTweens[activeTween] then
            Motion.ActiveTweenByObject[object] = nil
        end
    end
end

function BollUI:SetAnimationsEnabled(enabled)
    Motion.Enabled = enabled == true
    if not Motion.Enabled then
        cancelActiveTweens()
    end
    return Motion.Enabled
end

BollUI._motionPresets = BollUI._motionPresets or {
    Default = {DurationMultiplier = 1, Enabled = true, EasingStyle = "Quart", EasingDirection = "Out"},
    Smooth = {DurationMultiplier = 1.25, Enabled = true, EasingStyle = "Sine", EasingDirection = "Out"},
    Snappy = {DurationMultiplier = 0.72, Enabled = true, EasingStyle = "Quint", EasingDirection = "Out"},
    Soft = {DurationMultiplier = 1.05, Enabled = true, EasingStyle = "Quad", EasingDirection = "Out"},
    Reduced = {DurationMultiplier = 0.55, Enabled = true, EasingStyle = "Linear", EasingDirection = "Out", Reduced = true},
    Off = {DurationMultiplier = 0, Enabled = false, EasingStyle = "Linear", EasingDirection = "Out"},
}

function BollUI:SetAnimationPreset(name)
    if type(name) ~= "string" then return false, "Preset name must be a string" end
    local preset = self._motionPresets[name]
    if preset then
        Motion.PresetName = name
        Motion.Preset = table.clone(preset)
        Motion.Reduced = preset.Reduced == true
        if preset.Speed then Motion.Speed = math.clamp(preset.Speed, 0.1, 5) end
        if preset.Enabled == false then
            cancelActiveTweens()
        end
        return true
    end
    -- Backward compatibility: older builds treated category names as a default preset.
    local legacyPreset = self._animationPresets and self._animationPresets[name]
    if legacyPreset then
        Motion.PresetName = "Custom:" .. name
        Motion.Preset = {DurationMultiplier = 1, Enabled = true}
        Motion.Reduced = false
        Motion.Config.Default = table.clone(legacyPreset)
        return true
    end
    return false, "Unknown animation preset: " .. name
end

function BollUI:GetAnimationPreset()
    return Motion.PresetName or "Default"
end

function BollUI:GetAnimationConfig(category)
    if category ~= nil and type(category) ~= "string" then
        return nil, "Animation category must be a string"
    end
    return table.clone(resolveTweenConfig(category, nil))
end

local function normalizeBollTransparency(value)
    value = tonumber(value)
    if not value or value ~= value or value == math.huge or value == -math.huge or value < 0 then
        return nil
    end
    -- Backward compatibility: values in 0..1 retain the original fractional API.
    -- Values above 1 use the new 0..1000 command scale.
    if value <= 1 then return value end
    if value <= 1000 then return value / 1000 end
    return nil
end

local function applyBollTransparency(window, alpha)
    if not window then return end
    local gui = window.Gui or window.Screen or window.Root
    if not gui or not gui.Parent then return end

    local function applyObject(object)
        local splash = window._bollSplash
        if splash and (object == splash or object:IsDescendantOf(splash)) then return end
        if object:IsA("GuiObject") then
            local base = object:GetAttribute("BollBaseBackgroundTransparency")
            if base == nil then
                base = object.BackgroundTransparency
                object:SetAttribute("BollBaseBackgroundTransparency", base)
            end
            object.BackgroundTransparency = base + (1 - base) * alpha
        end
        if object:IsA("ImageLabel") or object:IsA("ImageButton") then
            local base = object:GetAttribute("BollBaseImageTransparency")
            if base == nil then
                base = object.ImageTransparency
                object:SetAttribute("BollBaseImageTransparency", base)
            end
            object.ImageTransparency = base + (1 - base) * alpha
        end
        if object:IsA("UIStroke") then
            local base = object:GetAttribute("BollBaseStrokeTransparency")
            if base == nil then
                base = object.Transparency
                object:SetAttribute("BollBaseStrokeTransparency", base)
            end
            object.Transparency = base + (1 - base) * alpha
        end
    end

    applyObject(gui)
    for _, descendant in ipairs(gui:GetDescendants()) do applyObject(descendant) end

    if window._bollTransparencyAdded then
        window._bollTransparencyAdded:Disconnect()
        window._bollTransparencyAdded = nil
    end
    window._bollTransparencyAdded = gui.DescendantAdded:Connect(function(descendant)
        task.defer(function()
            if descendant and descendant.Parent and gui.Parent then
                pcall(applyObject, descendant)
            end
        end)
    end)
end

function BollUI:SetTransparency(value)
    local alpha = normalizeBollTransparency(value)
    if alpha == nil then
        return false, "Transparency must be 0..1 or 0..1000 (for example 350)"
    end
    self.Transparency = alpha
    for _, window in ipairs(self._windows or {}) do
        if window and window.Root and window.Root.Parent then
            applyBollTransparency(window, alpha)
        end
    end
    if self.DefaultWindow and self.DefaultWindow.Root and self.DefaultWindow.Root.Parent then
        applyBollTransparency(self.DefaultWindow, alpha)
    end
    return true
end

function BollUI:SetCornerRadius(radius)
    radius = tonumber(radius)
    if not radius or radius ~= radius or radius == math.huge or radius == -math.huge or radius < 0 or radius > 40 then
        return false, "Radius must be a finite number between 0 and 40"
    end
    self.CornerRadius = radius
    for _, window in ipairs(self._windows or {}) do
        if window and window.Root and window.Root.Parent then
            local uiCorner = window.Root:FindFirstChildOfClass("UICorner")
            if uiCorner then uiCorner.CornerRadius = UDim.new(0, radius) end
        end
    end
    return true
end

function BollUI:CreateConfirmDialog(window, options)
    if not window or type(window.Confirm) ~= "function" then
        return nil, "A valid Boll UI window is required"
    end
    return window:Confirm(options or {})
end

function BollUI:GetVersion()
    return self.Version
end

BollUI.Themes = Themes


--[[
    Boll UI Gen 3 compatibility layer
    ---------------------------------
    Additive public APIs: event subscriptions and semantic theme bindings.
    Existing v4/v5 methods remain available. No HTTP or game-manipulation APIs.
]]

BollUI.Version = "7.20"
BollUI.Generation = "Gen 3"

local function ensureGen3State(library)
    library._gen3Events = library._gen3Events or {}
    library._themeBindings = library._themeBindings or {}
    library._gen3Destroyed = library._gen3Destroyed or false
    library._errorLog = library._errorLog or {}
    library._errorSequence = library._errorSequence or 0
    library._errorLogLimit = library._errorLogLimit or 100
end

local function emitGen3(library, eventName, ...)
    ensureGen3State(library)
    local listeners = library._gen3Events[eventName]
    if not listeners then return 0 end
    local snapshot = {}
    for handle in pairs(listeners) do
        if handle.Connected then
            table.insert(snapshot, handle)
        end
    end
    local called = 0
    for _, handle in ipairs(snapshot) do
        if handle.Connected then
            local ok, err = pcall(handle.Callback, ...)
            if not ok then
                if type(library.LogError) == "function" then
                    library:LogError("Event:" .. tostring(eventName), err)
                else
                    warn("[Boll UI] Event '" .. tostring(eventName) .. "' listener failed: " .. tostring(err))
                end
            else
                called += 1
            end
        end
    end
    return called
end

-- Subscribe to lifecycle events. Returns a small connection object with
-- Disconnect(), matching the familiar RBXScriptConnection pattern.
function BollUI:On(eventName, callback)
    if type(eventName) ~= "string" or eventName == "" then
        return nil, "Event name must be a non-empty string"
    end
    if type(callback) ~= "function" then
        return nil, "Event callback must be a function"
    end
    ensureGen3State(self)
    local listeners = self._gen3Events[eventName]
    if not listeners then
        listeners = {}
        self._gen3Events[eventName] = listeners
    end
    local handle = {Connected = true, Callback = callback}
    function handle:Disconnect()
        if not self.Connected then return end
        self.Connected = false
        self.Callback = nil
        listeners[self] = nil
    end
    listeners[handle] = true
    return handle
end

function BollUI:Off(handle)
    if type(handle) ~= "table" or type(handle.Disconnect) ~= "function" then
        return false, "A connection returned by BollUI:On is required"
    end
    handle:Disconnect()
    for _, listeners in pairs(self._gen3Events or {}) do
        listeners[handle] = nil
    end
    return true
end

-- Bind one or more GUI properties to semantic theme keys.
-- Example: BollUI:BindTheme(myFrame, {BackgroundColor3 = "Panel"})
function BollUI:BindTheme(instance, propertyMap)
    if typeof(instance) ~= "Instance" then
        return false, "BindTheme expects an Instance"
    end
    if type(propertyMap) ~= "table" then
        return false, "BindTheme expects a property-to-theme-key table"
    end
    local theme = self.Theme or Themes[self.ThemeName] or Themes.Midnight
    local validated = {}
    for propertyName, themeKey in pairs(propertyMap) do
        if type(propertyName) ~= "string" or type(themeKey) ~= "string" then
            return false, "Theme bindings must map property names to theme-key strings"
        end
        if theme[themeKey] == nil then
            return false, "Unknown theme key: " .. themeKey
        end
        local ok = pcall(function() return instance[propertyName] end)
        if not ok then
            return false, "Instance does not expose property: " .. propertyName
        end
        validated[propertyName] = themeKey
    end
    ensureGen3State(self)
    self._themeBindings[instance] = validated
    for propertyName, themeKey in pairs(validated) do
        pcall(function()
            instance[propertyName] = theme[themeKey]
        end)
    end
    return true
end

function BollUI:UnbindTheme(instance)
    ensureGen3State(self)
    if self._themeBindings[instance] == nil then return false end
    self._themeBindings[instance] = nil
    return true
end

function BollUI:RefreshThemeBindings()
    ensureGen3State(self)
    local theme = self.Theme or Themes[self.ThemeName] or Themes.Midnight
    local removed = 0
    for instance, propertyMap in pairs(self._themeBindings) do
        local alive = false
        if instance then
            local ok, parent = pcall(function() return instance.Parent end)
            alive = ok and parent ~= nil
        end
        if not alive then
            self._themeBindings[instance] = nil
            removed += 1
        else
            for propertyName, themeKey in pairs(propertyMap) do
                local value = theme[themeKey]
                if value ~= nil then
                    pcall(function() instance[propertyName] = value end)
                end
            end
        end
    end
    return true, removed
end

-- Strict theme registration: preserve unspecified base colors and reject
-- non-Color3 palette values so malformed themes cannot break UI creation.
local _gen3RegisterTheme = BollUI.RegisterTheme
function BollUI:ValidateTheme(values, baseName)
    if type(values) ~= "table" then
        return false, "Theme values must be a table"
    end
    local base = Themes[baseName or "Terra"]
    if not base then return false, "Unknown base theme: " .. tostring(baseName) end
    local merged = table.clone(base)
    for key, value in pairs(values) do
        if type(key) ~= "string" or typeof(value) ~= "Color3" then
            return false, "Theme entries must be string keys with Color3 values"
        end
        merged[key] = value
    end
    return true, merged
end

function BollUI:RegisterTheme(name, values, baseName)
    if type(name) ~= "string" or name == "" then
        return false, "Theme name must be a non-empty string"
    end
    local ok, merged = self:ValidateTheme(values, baseName or "Terra")
    if not ok then return false, merged end
    Themes[name] = merged
    -- Preserve the legacy API contract: successful registration returns the palette table.
    return table.clone(merged)
end

function BollUI:GetThemeSnapshot(name)
    local theme = Themes[name or self.ThemeName] or self.Theme
    if type(theme) ~= "table" then return nil end
    return table.clone(theme)
end

-- Lightweight, opt-in performance measurements. No polling loops or
-- background tasks are created; metrics are collected only around explicit calls.
local function ensurePerformanceState(library)
    library._performanceOptions = library._performanceOptions or {
        MetricsEnabled = true,
        MaxNotifications = 6,
        MetricSamples = 60,
    }
    library._performanceMetrics = library._performanceMetrics or {}
end

function BollUI:SetPerformanceOptions(options)
    if type(options) ~= "table" then return false, "Options must be a table" end
    ensurePerformanceState(self)

    -- Validate and normalize the entire request before mutating live state.
    local current = self._performanceOptions
    local nextOptions = table.clone(current)
    local function finiteNumber(value)
        local number = tonumber(value)
        if not number or number ~= number or number == math.huge or number == -math.huge then
            return nil
        end
        return number
    end

    if options.MetricsEnabled ~= nil then
        if type(options.MetricsEnabled) ~= "boolean" then
            return false, "MetricsEnabled must be boolean"
        end
        nextOptions.MetricsEnabled = options.MetricsEnabled
    end
    if options.MaxNotifications ~= nil then
        local value = finiteNumber(options.MaxNotifications)
        if not value then return false, "MaxNotifications must be a finite number" end
        nextOptions.MaxNotifications = math.clamp(math.floor(value), 1, 20)
    end
    if options.MetricSamples ~= nil then
        local value = finiteNumber(options.MetricSamples)
        if not value then return false, "MetricSamples must be a finite number" end
        nextOptions.MetricSamples = math.clamp(math.floor(value), 10, 200)
    end

    self._performanceOptions = nextOptions
    if options.MetricSamples ~= nil then
        for _, metric in pairs(self._performanceMetrics) do
            while #metric.Samples > nextOptions.MetricSamples do
                table.remove(metric.Samples, 1)
            end
        end
    end
    return true, table.clone(nextOptions)
end

function BollUI:GetPerformanceInfo()
    ensurePerformanceState(self)
    local metrics = {}
    for name, metric in pairs(self._performanceMetrics) do
        local total, maximum = 0, 0
        for _, sample in ipairs(metric.Samples) do
            total += sample
            if sample > maximum then maximum = sample end
        end
        metrics[name] = {
            Calls = metric.Calls,
            LastMs = metric.LastMs,
            AverageMs = #metric.Samples > 0 and (total / #metric.Samples) or 0,
            MaxMs = maximum,
            Samples = #metric.Samples,
        }
    end
    local activeTweens = 0
    for _ in pairs(Motion.ActiveTweens) do activeTweens += 1 end
    local activeNotifications = 0
    for _, notification in ipairs(self._notifications or {}) do
        if notification and notification.Parent then activeNotifications += 1 end
    end
    return {
        Enabled = self._performanceOptions.MetricsEnabled,
        Options = table.clone(self._performanceOptions),
        ActiveTweens = activeTweens,
        ActiveNotifications = activeNotifications,
        Metrics = metrics,
    }
end

function BollUI:Measure(labelName, callback, ...)
    if type(callback) ~= "function" then return false, "Callback must be a function" end
    ensurePerformanceState(self)
    local enabled = self._performanceOptions.MetricsEnabled
    local started = os.clock()
    local packed = table.pack(pcall(callback, ...))
    local elapsed = math.max(0, os.clock() - started)
    if enabled then
        local key = tostring(labelName or "Operation")
        local metric = self._performanceMetrics[key] or {Calls = 0, LastMs = 0, Samples = {}}
        metric.Calls += 1
        metric.LastMs = elapsed * 1000
        table.insert(metric.Samples, metric.LastMs)
        local limit = self._performanceOptions.MetricSamples
        while #metric.Samples > limit do table.remove(metric.Samples, 1) end
        self._performanceMetrics[key] = metric
    end
    if not packed[1] then error(packed[2], 0) end
    return table.unpack(packed, 2, packed.n)
end

-- Keep the existing tree recolor pass for legacy controls, then apply explicit
-- semantic bindings and publish a reliable event for application code.
local _gen3SetTheme = BollUI.SetTheme
function BollUI:SetTheme(name)
    return self:Measure("SetTheme", function()
        local previousName = self.ThemeName
        local previousTheme = self.Theme or Themes[previousName] or Themes.Midnight
        local ok, err = _gen3SetTheme(self, name)
        if not ok then return false, err end
        self:RefreshThemeBindings()
        emitGen3(self, "ThemeChanged", name, self.Theme, previousTheme, previousName)
        return true
    end)
end

function BollUI:SetColor(key, color)
    if type(key) ~= "string" or key == "" or typeof(color) ~= "Color3" then
        return false, "SetColor expects a theme key and Color3"
    end
    local current = self.Theme or Themes[self.ThemeName] or Themes.Midnight
    if current[key] == nil then
        return false, "Unknown theme color key: " .. key
    end
    local updated = table.clone(current)
    updated[key] = color
    local themeName = self.ThemeName or "Terra"
    local registered, result = self:RegisterTheme(themeName, updated)
    if not registered then return false, result end
    return self:SetTheme(themeName)
end

-- Bounded, in-memory error journal. Entries contain diagnostic text only;
-- no profile values, player data, or external files are collected.
function BollUI:LogError(source, message, metadata)
    ensureGen3State(self)
    self._errorSequence += 1
    local entry = {
        Id = self._errorSequence,
        Time = os.time(),
        Source = tostring(source or "Unknown"),
        Message = tostring(message or "Unknown error"),
        Metadata = type(metadata) == "table" and table.clone(metadata) or nil,
    }
    table.insert(self._errorLog, entry)
    local limit = math.clamp(tonumber(self._errorLogLimit) or 100, 1, 500)
    while #self._errorLog > limit do table.remove(self._errorLog, 1) end
    return entry.Id
end

function BollUI:GetErrorLog(limit)
    ensureGen3State(self)
    local result = {}
    local count = #self._errorLog
    local requested = tonumber(limit)
    local first = requested and math.max(1, count - math.clamp(math.floor(requested), 1, 500) + 1) or 1
    for index = first, count do
        local item = self._errorLog[index]
        table.insert(result, {
            Id = item.Id, Time = item.Time, Source = item.Source,
            Message = item.Message,
            Metadata = type(item.Metadata) == "table" and table.clone(item.Metadata) or nil,
        })
    end
    return result
end

function BollUI:ClearErrorLog()
    ensureGen3State(self)
    local removed = #self._errorLog
    table.clear(self._errorLog)
    return removed
end

-- Execute optional application callbacks without allowing one failure to
-- unwind the UI caller. Returns true plus callback values, or false plus error.
function BollUI:SafeCall(source, callback, ...)
    if type(callback) ~= "function" then
        local message = "SafeCall expects a function"
        self:LogError(source or "SafeCall", message)
        return false, message
    end
    local args = table.pack(...)
    local packed = table.pack(pcall(function()
        return callback(table.unpack(args, 1, args.n))
    end))
    if not packed[1] then
        self:LogError(source or "Callback", packed[2])
        return false, packed[2]
    end
    return true, table.unpack(packed, 2, packed.n)
end

function BollUI:GetDiagnostics()
    ensureGen3State(self)
    local eventCount = 0
    for _, listeners in pairs(self._gen3Events) do
        for handle in pairs(listeners) do
            if handle.Connected then eventCount += 1 end
        end
    end
    local bindingCount = 0
    for instance in pairs(self._themeBindings) do
        if instance and instance.Parent ~= nil then bindingCount += 1 end
    end
    local windowCount = 0
    for _, window in ipairs(self._windows or {}) do
        if window and not window._destroyed then windowCount += 1 end
    end
    return {
        Version = self.Version,
        Runtime = (self.RuntimeInfo and self.RuntimeInfo.Runtime) or detectRuntimeName(),
        GuiParent = (self.RuntimeInfo and self.RuntimeInfo.GuiParent) or "NotCreated",
        Theme = self.ThemeName,
        Windows = windowCount,
        ThemeBindings = bindingCount,
        EventListeners = eventCount,
        TrackedConnections = #(self._connections or {}),
        ErrorCount = #(self._errorLog or {}),
        LastError = (self._errorLog and self._errorLog[#self._errorLog]) and self._errorLog[#self._errorLog].Message or nil,
        ErrorLogLimit = self._errorLogLimit or 100,
        Performance = self:GetPerformanceInfo(),
        Compatibility = self:GetCompatibilityReport(),
        Controls = (function()
            local count = 0
            for _ in pairs(self._controls or {}) do count += 1 end
            return count
        end)(),
    }
end

-- Extend the previous self-test suite without claiming to perform visual or
-- live Roblox Studio interaction tests.
local _gen3RunSelfTests = BollUI.RunSelfTests
function BollUI:RunSelfTests()
    local report = _gen3RunSelfTests(self)
    local function add(name, callback)
        local ok, result = pcall(callback)
        table.insert(report.Results, {
            Name = name,
            Passed = ok and result ~= false,
            Detail = ok and (result or "OK") or tostring(result),
        })
    end
    add("Gen 3 event registry", function()
        ensureGen3State(self)
        return type(self._gen3Events) == "table"
    end)
    add("Gen 3 theme binding registry", function()
        ensureGen3State(self)
        return type(self._themeBindings) == "table"
    end)
    add("Gen 3 theme palette", function()
        local theme = self.Theme or Themes[self.ThemeName] or Themes.Midnight
        for key, value in pairs(theme) do
            assert(type(key) == "string" and typeof(value) == "Color3", "Invalid theme entry: " .. tostring(key))
        end
        return true
    end)
    add("Diagnostics error journal", function()
        ensureGen3State(self)
        return type(self._errorLog) == "table" and type(self.LogError) == "function"
            and type(self.GetErrorLog) == "function" and type(self.ClearErrorLog) == "function"
    end)
    add("Safe callback wrapper", function()
        local ok, value = self:SafeCall("SelfTest", function() return "OK" end)
        return ok == true and value == "OK"
    end)
    add("Performance metrics", function()
        local result = self:Measure("SelfTest", function() return 17 end)
        local info = self:GetPerformanceInfo()
        return result == 17 and type(info.Metrics) == "table" and info.Metrics.SelfTest ~= nil
    end)
    add("Performance option validation and atomic rejection", function()
        local before = table.clone(self:GetPerformanceInfo().Options)
        local ok = self:SetPerformanceOptions({MaxNotifications = 8, MetricSamples = 30})
        local info = self:GetPerformanceInfo()
        local rejectedNaN = self:SetPerformanceOptions({MetricsEnabled = not before.MetricsEnabled, MaxNotifications = 12, MetricSamples = 0/0})
        local afterRejected = self:GetPerformanceInfo().Options
        self:SetPerformanceOptions(before)
        return ok == true
            and info.Options.MaxNotifications == 8
            and info.Options.MetricSamples == 30
            and rejectedNaN == false
            and afterRejected.MetricsEnabled == info.Options.MetricsEnabled
            and afterRejected.MaxNotifications == info.Options.MaxNotifications
            and afterRejected.MetricSamples == info.Options.MetricSamples
    end)
    add("Runtime detection", function()
        local compatibility = self:GetCompatibilityReport()
        return type(compatibility.Runtime) == "table"
            and type(compatibility.Runtime.Name) == "string"
    end)
    add("GUI capability detection", function()
        local compatibility = self:GetCompatibilityReport()
        return type(compatibility.GUI) == "table"
            and type(compatibility.GUI.ScreenGui) == "boolean"
            and type(compatibility.GUI.CoreGui) == "boolean"
            and type(compatibility.GUI.PlayerGui) == "boolean"
    end)
    add("Input capability detection", function()
        local compatibility = self:GetCompatibilityReport()
        return type(compatibility.Input) == "table"
            and type(compatibility.Input.TouchEnabled) == "boolean"
            and type(compatibility.Input.MouseEnabled) == "boolean"
            and type(compatibility.Input.KeyboardEnabled) == "boolean"
            and type(compatibility.Input.GamepadEnabled) == "boolean"
    end)
    add("Storage capability detection", function()
        local compatibility = self:GetCompatibilityReport()
        return type(compatibility.Storage) == "table"
            and type(compatibility.Storage.OptionalFileFunctions) == "table"
            and type(compatibility.Storage.FileAdapterAvailable) == "boolean"
    end)
    add("Animation capability detection", function()
        local compatibility = self:GetCompatibilityReport()
        return type(compatibility.Animation) == "table"
            and type(compatibility.Animation.TweenService) == "boolean"
            and type(compatibility.Animation.Create) == "boolean"
    end)
    add("Required Roblox service detection", function()
        local compatibility = self:GetCompatibilityReport()
        for _, name in ipairs({"Players", "TweenService", "UserInputService", "RunService", "GuiService", "HttpService"}) do
            local item = compatibility.RequiredServices[name]
            if type(item) ~= "table" or type(item.Available) ~= "boolean" then
                return false
            end
        end
        return true
    end)
    add("Compatibility report shape", function()
        local compatibility = self:GetCompatibilityReport()
        return type(compatibility) == "table"
            and type(compatibility.RequiredServices) == "table"
            and type(compatibility.GUI) == "table"
            and type(compatibility.Input) == "table"
            and type(compatibility.Storage) == "table"
            and type(compatibility.Animation) == "table"
    end)
    add("Compatibility report is read-only", function()
        local compatibility = self:GetCompatibilityReport()
        return compatibility.Safety.ReadOnly == true
            and compatibility.Safety.MutatesGameState == false
            and compatibility.Safety.SendsNetworkRequests == false
            and compatibility.Safety.SynthesizesInput == false
    end)
    add("Missing optional capability list", function()
        local compatibility = self:GetCompatibilityReport()
        return type(compatibility.MissingOptionalCapabilities) == "table"
            and type(compatibility.Warnings) == "table"
    end)
    add("Animation preset Reduced-to-Default reset", function()
        local previousName = Motion.PresetName
        local previousPreset = table.clone(Motion.Preset)
        local previousReduced = Motion.Reduced
        local previousSpeed = Motion.Speed
        local previousEnabled = Motion.Enabled
        local reducedOk = self:SetAnimationPreset("Reduced")
        local defaultOk = self:SetAnimationPreset("Default")
        local resetCorrectly = reducedOk == true and defaultOk == true and Motion.Reduced == false
        Motion.PresetName = previousName
        Motion.Preset = previousPreset
        Motion.Reduced = previousReduced
        Motion.Speed = previousSpeed
        Motion.Enabled = previousEnabled
        return resetCorrectly
    end)
    add("Diagnostics compatibility field", function()
        local diagnostics = self:GetDiagnostics()
        return type(diagnostics) == "table"
            and type(diagnostics.Compatibility) == "table"
            and type(diagnostics.Performance) == "table"
            and diagnostics.Version == self.Version
    end)
    report.Passed = 0
    report.Failed = 0
    report.Total = #report.Results
    for _, item in ipairs(report.Results) do
        if item.Passed then report.Passed += 1 else report.Failed += 1 end
    end
    report.Generation = "Gen 3"
    return report
end

function BollUI:GetVersion()
    return self.Version
end

-- Publish window lifecycle events without replacing the underlying window
-- implementation. Destroy is wrapped once per returned window.
local _gen3CreateWindow = BollUI.CreateWindow
function BollUI:CreateWindow(options)
    local window = _gen3CreateWindow(self, options)
    emitGen3(self, "WindowCreated", window)
    if window and not window._gen3LifecycleWrapped then
        window._gen3LifecycleWrapped = true

        local originalDestroy = window.Destroy
        function window:Destroy(...)
            if self._destroyed or self._destroying then return false end
            emitGen3(self.Library, "WindowDestroyed", self)
            return originalDestroy(self, ...)
        end

        local originalSelectTab = window.SelectTab
        if type(originalSelectTab) == "function" then
            function window:SelectTab(tabName, ...)
                local previous = self.ActiveTab
                local result = originalSelectTab(self, tabName, ...)
                local current = self.ActiveTab
                if current ~= previous then
                    emitGen3(self.Library, "TabChanged", self, current, previous, tabName)
                end
                return result
            end
        end
    end
    return window
end


-- BOLL_UI_STAGE10_SPLASH_RUNTIME
-- Branded loading layer. Uses the user's original Boll UI artwork by default.
-- Optional split layers can be supplied through CreateWindow options:
-- SplashImage, SplashHatImage, SplashHatLayerReady (true only with a clean background).
local _bollCreateWindowBeforeSplash = BollUI.CreateWindow

local function bollMakeSplash(parent, className, properties)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        pcall(function() object[key] = value end)
    end
    object.Parent = parent
    return object
end

local function bollSplashTween(object, duration, properties, style, direction)
    local info = TweenInfo.new(
        duration,
        style or Enum.EasingStyle.Quart,
        direction or Enum.EasingDirection.Out
    )
    local tweenObject = TweenService:Create(object, info, properties)
    tweenObject:Play()
    return tweenObject
end

-- Title loading screen: "Boll UI" appears, jumps into the ceiling and breaks through it.
local SPLASH_COLORS = {
    red = Color3.fromRGB(232, 72, 84), green = Color3.fromRGB(88, 204, 92),
    yellow = Color3.fromRGB(246, 198, 52), purple = Color3.fromRGB(142, 92, 232),
}
local SPLASH_SHADES = {0.5, 0.3, 0.14, 0, -0.18, -0.34} -- light (1) to dark (6)

local function bollTitleSplash(window, options)
    local random = Random.new()
    local names = {"red", "green", "yellow", "purple"}
    local base = SPLASH_COLORS[options.SplashColor] or SPLASH_COLORS[names[random:NextInteger(1, 4)]]
    local amount = SPLASH_SHADES[tonumber(options.SplashShade) or random:NextInteger(1, 6)] or 0
    local color = base:Lerp(amount > 0 and Color3.new(1, 1, 1) or Color3.new(0, 0, 0), math.abs(amount))
    local dark = Color3.fromRGB(14, 14, 30)

    local splashGui = bollMakeSplash(window.Gui.Parent, "ScreenGui", {Name = "Boll_UI_Loading",
        IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 1000,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ScreenInsets = Enum.ScreenInsets.None})
    local screen = bollMakeSplash(splashGui, "Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1})
    window.Gui.Destroying:Connect(function() splashGui:Destroy() end)
    window._bollSplash = screen
    window.Root.Visible = false

    local width = screen.AbsoluteSize.X > 0 and screen.AbsoluteSize.X or 800
    local size = math.floor(math.clamp(width / 11, 30, 60))
    local holder = bollMakeSplash(screen, "Frame", {AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3,
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size * 9, size * 2), BackgroundTransparency = 1})
    local zoom = bollMakeSplash(holder, "UIScale", {Scale = 0.3})
    local function words(value, textSize, y)
        local item = bollMakeSplash(holder, "TextLabel", {BackgroundTransparency = 1, Text = value,
            Font = Enum.Font.Arcade, TextSize = textSize, TextColor3 = Color3.new(1, 1, 1),
            TextTransparency = 1, Position = UDim2.fromScale(0, y), Size = UDim2.fromScale(1, 0.5), ZIndex = 3})
        bollMakeSplash(item, "UIGradient", {Rotation = 90, Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.45), color)})
        local edge = bollMakeSplash(item, "UIStroke", {Color = dark, Thickness = textSize > 24 and 4 or 2, Transparency = 1})
        bollSplashTween(item, 0.5, {TextTransparency = 0})
        bollSplashTween(edge, 0.5, {Transparency = 0})
        return item
    end

    local function block(x, y, w, h, tint)
        return bollMakeSplash(screen, "Frame", {BorderSizePixel = 0, BackgroundColor3 = tint, ZIndex = 2,
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x, 0, y), Size = UDim2.fromOffset(w, h)})
    end

    task.spawn(function()
        local ok, err = pcall(function()
            words("Boll UI", size, 0)
            local caption = words("loading...", math.floor(size * 0.3), 0.55)
            bollSplashTween(zoom, 0.6, {Scale = 1}, Enum.EasingStyle.Back)
            task.wait(math.clamp((tonumber(options.SplashDuration) or 3) - 1.4, 0.8, 8))

            -- crouch, then fly into the ceiling
            caption.Visible = false
            bollSplashTween(holder, 0.25, {Position = UDim2.new(0.5, 0, 0.5, 34)})
            task.wait(0.25)
            bollSplashTween(holder, 0.32, {Position = UDim2.new(0.5, 0, 0, size * 0.4)},
                Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            task.wait(0.32)

            -- the ceiling breaks: cracks, falling blocks and a short shake
            local cracks = {}
            for _, side in ipairs({-1, -0.45, 0, 0.45, 1}) do
                local x, y = side * size * 2.2, 2
                for _ = 1, 9 do
                    table.insert(cracks, block(x, y, 7, 11, dark))
                    x += side * 9 + random:NextInteger(-7, 7)
                    y += 9
                end
            end
            for i = 1, 36 do
                local x = random:NextInteger(-size * 3, size * 3)
                local edge = random:NextInteger(6, 16)
                local piece = block(x, random:NextInteger(0, 14), edge, edge, i % 3 == 0 and color or Color3.fromRGB(122, 96, 82))
                bollSplashTween(piece, random:NextNumber(0.7, 1.1), {Rotation = random:NextInteger(-200, 200),
                    Position = UDim2.new(0.5, x + random:NextInteger(-90, 90), 1, 40)},
                    Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            end
            bollSplashTween(holder, 0.2, {Position = UDim2.new(0.5, 0, 0, -size * 3)})
            for _, shift in ipairs({12, -10, 7, -4, 0}) do
                screen.Position = UDim2.fromOffset(0, shift)
                task.wait(0.05)
            end
            task.wait(0.5)
            for _, piece in ipairs(cracks) do bollSplashTween(piece, 0.35, {BackgroundTransparency = 1}) end
            task.wait(0.45)
        end)
        if not ok then warn("[Boll UI] Loading screen: " .. tostring(err)) end
        splashGui:Destroy()
        window._bollSplash = nil
        if window.Gui.Parent and not window._destroyed then window.Root.Visible = true end
    end)
end


function BollUI:CreateWindow(options)
    options = options or {}
    local window = _bollCreateWindowBeforeSplash(self, options)

    if options.Splash == false or not window or not window.Gui or not window.Root then
        return window
    end

    -- LoadingStyle = "Picture" brings back the previous full-screen artwork.
    if options.LoadingStyle ~= "Picture" then
        bollTitleSplash(window, options)
        return window
    end

    local imageId = options.SplashImage or localImage("loading") or "rbxassetid://127674647132668"
    local duration = tonumber(options.SplashDuration) or 3.6
    duration = math.clamp(duration, 1.5, 12)

    local live = options.LiveBar ~= false -- extra animated bar drawn over the picture
    local splashGui = bollMakeSplash(window.Gui.Parent, "ScreenGui", {
        Name = "Boll_UI_Loading",
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        DisplayOrder = 1000,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        ScreenInsets = Enum.ScreenInsets.None,
    })
    window.Gui.Destroying:Connect(function() splashGui:Destroy() end)

    local splash = bollMakeSplash(splashGui, "Frame", {
        Name = "BollUI_BrandedSplash",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(5, 10, 25),
        BorderSizePixel = 0,
        Active = true, -- block clicks behind the loading screen
        ZIndex = 100,
    })
    -- Everything sits on one 16:9 stage, so the bar stays on the artwork on
    -- phones, tablets and PC alike.
    local stage = bollMakeSplash(splash, "Frame", {
        Name = "Stage",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        ZIndex = 101,
    })
    -- Cover the whole screen; on narrow screens keep the logo and hat visible.
    local function cover()
        local size = splash.AbsoluteSize
        local k = math.min(math.max(size.X / 1536, size.Y / 864), size.X / (1536 * 0.66))
        stage.Size = UDim2.fromOffset(math.ceil(1536 * k), math.ceil(864 * k))
    end
    splash:GetPropertyChangedSignal("AbsoluteSize"):Connect(cover)
    cover()
    local stageScale = bollMakeSplash(stage, "UIScale", {Scale = 1.08})

    local function box(name, x, y, w, h, color, z, radius, parent)
        local frame = bollMakeSplash(parent or stage, "Frame", {
            Name = name,
            Position = UDim2.fromScale(x, y),
            Size = UDim2.fromScale(w, h),
            BackgroundColor3 = color,
            BorderSizePixel = 0,
            ZIndex = z,
        })
        if radius then bollMakeSplash(frame, "UICorner", {CornerRadius = UDim.new(radius, 0)}) end
        return frame
    end
    local function text(name, value, x, y, w, h, color, font, z, parent)
        return bollMakeSplash(parent or stage, "TextLabel", {
            Name = name,
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(x, y),
            Size = UDim2.fromScale(w, h),
            Font = font,
            Text = value,
            TextColor3 = color,
            TextScaled = true,
            ZIndex = z,
        })
    end

    -- Drawn card: visible until the PNG arrives, or instead of it if it fails.
    local card = box("FallbackCard", 0.232, 0.245, 0.536, 0.51, Color3.fromRGB(33, 42, 66), 102, 0.06)
    bollMakeSplash(card, "UIStroke", {Color = Color3.fromRGB(95, 160, 255), Thickness = 2, Transparency = 0.25})
    text("FallbackTitle", "Boll UI", 0.15, 0.14, 0.7, 0.34, Color3.fromRGB(238, 244, 255), Enum.Font.GothamBold, 102, card)

    local art = bollMakeSplash(stage, "ImageLabel", {
        Name = "Artwork",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Image = imageId,
        ScaleType = Enum.ScaleType.Fit,
        ImageTransparency = 1,
        ZIndex = 103,
    })
    -- Live layer placed exactly over the bar painted in the picture (1536x864).
    local hud = bollMakeSplash(stage, "Frame", {Name = "Hud", Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, Visible = false, ZIndex = 104})
    local function at(x, y, w, h, color, z, radius)
        return box("Part", x / 1536, y / 864, w / 1536, h / 864, color, z, radius, hud)
    end
    bollMakeSplash(hud, "ImageLabel", {Name = "Plate", BackgroundTransparency = 1, ZIndex = 104,
        Position = UDim2.fromScale(466 / 1536, 482 / 864),
        Size = UDim2.fromScale(604 / 1536, 126 / 864), Image = localImage("plate") or ""})
    local glow = at(473, 521, 0, 29, Color3.fromRGB(90, 200, 255), 105, 1)
    glow.BackgroundTransparency = 0.75
    local fill = at(474, 524, 0, 23, Color3.new(1, 1, 1), 106, 1)
    bollMakeSplash(fill, "UIGradient", {Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(172, 80, 250)),
            ColorSequenceKeypoint.new(0.25, Color3.fromRGB(133, 79, 245)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(100, 138, 243)),
            ColorSequenceKeypoint.new(0.75, Color3.fromRGB(71, 200, 245)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(144, 243, 251)),
        })})
    local marker = at(859, 485, 2, 85, Color3.fromRGB(150, 235, 255), 107)
    marker.BackgroundTransparency = 0.25
    local percent = text("ProgressPercent", "0%", 0, 488 / 864, 50 / 1536, 21 / 864,
        Color3.fromRGB(125, 180, 205), Enum.Font.Gotham, 108, hud)
    local dots = {}
    for i = 1, 3 do
        dots[i] = at(807 + i * 7, 596, 3, 3, Color3.fromRGB(185, 198, 222), 108, 1)
    end
    -- the painted picture stops at 68%, the same spot the marker sits there
    local function progress(value)
        local width = math.max(23, 588 * value)
        fill.Size = UDim2.fromScale(width / 1536, 23 / 864)
        glow.Size = UDim2.fromScale((width + 2) / 1536, 29 / 864)
        local x = math.max(480, 473 + width - 14)
        marker.Position = UDim2.fromScale(x / 1536, 485 / 864)
        percent.Position = UDim2.fromScale((x + 9) / 1536, 488 / 864)
        percent.Text = tostring(math.floor(value * 100 + 0.5)) .. "%"
    end
    progress(0)

    bollSplashTween(stageScale, duration, {Scale = 1}, Enum.EasingStyle.Sine)

    -- Show the artwork only once it is really loaded. A Decal id does not render
    -- directly, so a thumbnail URL of the same asset is tried second.
    task.spawn(function()
        local ContentProvider = game:GetService("ContentProvider")
        local candidates = {imageId}
        local numericId = string.match(tostring(imageId), "%d+$")
        if numericId then
            table.insert(candidates, "rbxthumb://type=Asset&id=" .. numericId .. "&w=420&h=420")
        end
        for _, candidate in ipairs(candidates) do
            if not art.Parent then return end
            art.Image = candidate
            local failed = false
            pcall(function()
                ContentProvider:PreloadAsync({art}, function(_, status)
                    if status ~= Enum.AssetFetchStatus.Success then failed = true end
                end)
            end)
            local deadline = os.clock() + 1.2
            while not failed and art.Parent and not art.IsLoaded and os.clock() < deadline do task.wait(0.05) end
            if art.Parent and art.IsLoaded and not failed then
                -- a thumbnail is square with the 16:9 picture in its middle
                if string.match(candidate, "^rbxthumb") then
                    art.AnchorPoint = Vector2.new(0.5, 0.5)
                    art.Position = UDim2.fromScale(0.5, 0.5)
                    art.Size = UDim2.fromScale(1, 1536 / 864)
                end
                card.Visible = false
                hud.Visible = live and localImage("plate") ~= nil
                bollSplashTween(art, 0.5, {ImageTransparency = 0})
                return
            end
            art.Image = ""
        end
    end)

    -- Optional separately uploaded transparent hat layer. Only enable it when
    -- SplashImage is a clean plate with the original baked-in hat removed.
    local hatImage = options.SplashHatImage
    local hatLayerReady = options.SplashHatLayerReady == true
    if type(hatImage) == "string" and hatImage ~= "" and hatLayerReady then
        bollMakeSplash(stage, "ImageLabel", {
            Name = "SantaHat",
            BackgroundTransparency = 1,
            Image = hatImage,
            Position = UDim2.fromScale(0.18, 0.135),
            Size = UDim2.fromScale(0.19, 0.32),
            Rotation = -1,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 109,
        })
    end

    -- Ambient cyan/violet dust, kept lightweight and destroyed with the splash.
    local particles = {}
    local random = Random.new()
    for index = 1, (live and 18 or 0) do
        local diameter = random:NextInteger(2, 5)
        local particle = bollMakeSplash(splash, "Frame", {
            Name = "Dust_" .. index,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(random:NextNumber(0.04, 0.96), random:NextNumber(0.06, 0.94)),
            Size = UDim2.fromOffset(diameter, diameter),
            BackgroundColor3 = (index % 2 == 0)
                and Color3.fromRGB(67, 224, 255)
                or Color3.fromRGB(185, 88, 255),
            BackgroundTransparency = random:NextNumber(0.12, 0.42),
            BorderSizePixel = 0,
            ZIndex = 110,
        })
        bollMakeSplash(particle, "UICorner", {CornerRadius = UDim.new(1, 0)})
        particles[#particles + 1] = particle
    end

    window._bollSplash = splash
    window.Root.Visible = false

    task.spawn(function()
        local animationOk, animationError = pcall(function()
            local waitUntil = os.clock() + 3
            while splash.Parent and art.ImageTransparency >= 1 and os.clock() < waitUntil do task.wait(0.05) end
            local started = os.clock()
            local alive = true
            while alive and splash.Parent and window.Gui.Parent do
                local alpha = math.clamp((os.clock() - started) / duration, 0, 1)
                progress(alpha * alpha * (3 - 2 * alpha))
                local count = math.floor((os.clock() - started) * 3) % 4
                for i, dot in ipairs(dots) do dot.Visible = i <= count end
                for _, particle in ipairs(particles) do
                    if particle.Parent and random:NextNumber() < 0.045 then
                        local nextPosition = UDim2.fromScale(
                            math.clamp(particle.Position.X.Scale + random:NextNumber(-0.035, 0.035), 0.02, 0.98),
                            math.clamp(particle.Position.Y.Scale + random:NextNumber(-0.045, 0.045), 0.02, 0.98)
                        )
                        bollSplashTween(particle, random:NextNumber(0.7, 1.5), {
                            Position = nextPosition,
                            BackgroundTransparency = random:NextNumber(0.15, 0.7),
                        }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
                    end
                end
                if alpha >= 1 then break end
                task.wait(0.03)
            end

            if not splash.Parent or not window.Gui.Parent then return end
            progress(1)
            for _, dot in ipairs(dots) do dot.Visible = true end

            -- Scatter the dust away from the original artwork, then dissolve.
            for _, particle in ipairs(particles) do
                if particle.Parent then
                    local p = particle.Position
                    bollSplashTween(particle, 0.62, {
                        Position = UDim2.fromScale(
                            math.clamp(p.X.Scale + random:NextNumber(-0.18, 0.18), 0, 1),
                            math.clamp(p.Y.Scale + random:NextNumber(-0.18, 0.18), 0, 1)
                        ),
                        Size = UDim2.fromOffset(1, 1),
                        BackgroundTransparency = 1,
                    }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                end
            end

            task.wait(0.2)
            -- Fade the whole screen out, including the card and patches.
            local fading = splash:GetDescendants()
            table.insert(fading, splash)
            for _, object in ipairs(fading) do
                if string.sub(object.Name, 1, 5) ~= "Dust_" then
                    if object:IsA("UIStroke") then
                        bollSplashTween(object, 0.9, {Transparency = 1})
                    elseif object:IsA("GuiObject") then
                        local goal = {BackgroundTransparency = 1}
                        if object:IsA("TextLabel") then goal.TextTransparency = 1 end
                        if object:IsA("ImageLabel") then goal.ImageTransparency = 1 end
                        bollSplashTween(object, 0.9, goal)
                    end
                end
            end
            bollSplashTween(stageScale, 0.9, {Scale = 1.06})
            task.wait(0.95)

            splashGui:Destroy()
            window._bollSplash = nil
            if window.Gui.Parent and not window._destroyed then
                window.Root.Visible = true
                window.Root.Size = UDim2.fromOffset(WIN_W - 14, WIN_H - 10)
                bollSplashTween(window.Root, 0.28, {
                    Size = UDim2.fromOffset(WIN_W, WIN_H),
                }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
            end
        end)

        if not animationOk then
            warn("[Boll UI Gen 3] Splash animation failed: " .. tostring(animationError))
            pcall(function()
                splashGui:Destroy()
                window._bollSplash = nil
                if window.Gui and window.Gui.Parent and not window._destroyed then
                    window.Root.Visible = true
                    window.Root.Size = UDim2.fromOffset(WIN_W, WIN_H)
                end
            end)
        end
    end)

    -- Watchdog: an interrupted animation must never leave the main window hidden.
    task.delay(duration + 8, function()
        pcall(function()
            if window.Gui and window.Gui.Parent and not window._destroyed
                and window.Root and not window.Root.Visible then
                splashGui:Destroy()
                window.Root.Visible = true
                window.Root.Size = UDim2.fromOffset(WIN_W, WIN_H)
                warn("[Boll UI Gen 3] Splash watchdog revealed the main window.")
            end
        end)
    end)


    return window
end
-- END BOLL_UI_STAGE10_SPLASH_RUNTIME

function BollUI:Destroy()
    local windows = {}
    for _, window in ipairs(self._windows or {}) do
        if window and not window._destroyed then
            table.insert(windows, window)
        end
    end
    local destroyed = 0
    for _, window in ipairs(windows) do
        local ok, result = pcall(function() return window:Destroy() end)
        if ok and result ~= false then destroyed += 1 end
    end
    if #windows == 0 then
        if self.Screen and self.Screen.Parent then
            pcall(function() self.Screen:Destroy() end)
        end
        disconnectAll(self)
        self._controls = {}
        self._windows = {}
        self._notifications = {}
        self.Screen = nil
        self.ToggleButton = nil
    end
    return destroyed
end

BollUI.Events = {
    ThemeChanged = "ThemeChanged",
    WindowCreated = "WindowCreated",
    WindowDestroyed = "WindowDestroyed",
    TabChanged = "TabChanged",
}

-- Do NOT make BollUI its own metatable: reading any missing field would then
-- fail with "'__index' chain too long" and the library could never start.
local exportedBollUI = BollUI
exportedBollUI._bollUiGen3Singleton = true
exportedBollUI._bollBuild = BOLL_BUILD

-- BOLL UI TRANSPARENCY OPTION (final wrapper; keeps the original UI/API intact).
-- Usage: BollUI:CreateWindow({["прозрачность"] = 350})
-- English aliases: Transparency / transparency. Omitted option means the normal opaque UI.
local _bollCreateWindowBeforeTransparency = BollUI.CreateWindow
function BollUI:CreateWindow(options)
    options = type(options) == "table" and table.clone(options) or {}
    local requestedTransparency = options["прозрачность"]
    if requestedTransparency == nil then requestedTransparency = options.Transparency end
    if requestedTransparency == nil then requestedTransparency = options.transparency end

    local alpha = requestedTransparency ~= nil and normalizeBollTransparency(requestedTransparency) or nil
    if requestedTransparency ~= nil and alpha == nil then
        warn("[Boll UI] Invalid transparency option; expected 0..1 or 0..1000. Using normal UI opacity.")
    end

    local previousTransparency = self.Transparency
    -- Build from opaque base values, then apply one consistent alpha pass.
    self.Transparency = 0
    local window = _bollCreateWindowBeforeTransparency(self, options)
    local finalTransparency = requestedTransparency ~= nil and (alpha or 0)
        or previousTransparency or 0
    self.Transparency = finalTransparency
    if window then
        applyBollTransparency(window, finalTransparency)
    end
    return window
end

-- Standalone startup: executing this source creates the default interface.
-- Requiring it as a ModuleScript only returns the library API.
function exportedBollUI:Initialize(options)
    self._startupAttemptId = (self._startupAttemptId or 0) + 1
    if self.DefaultWindow and not self.DefaultWindow._destroyed
        and self.DefaultWindow.Gui and self.DefaultWindow.Gui.Parent then
        return self.DefaultWindow
    end

    local createOptions = type(options) == "table" and options or {
        Title = "Boll UI Gen 3",
        Subtitle = "Your interface. Your workspace.",
        Theme = "Terra",
        Splash = true,
    }

    self._initializing = true
    local ok, result = pcall(function()
        return self:CreateWindow(createOptions)
    end)
    self._initializing = false
    if not ok then
        -- remove a half-built interface so the next attempt starts clean
        if self.Screen then pcall(function() self.Screen:Destroy() end) end
        self.StartupError = tostring(result)
        warn("[Boll UI Gen 3] Startup failed: " .. self.StartupError)
        return nil, self.StartupError
    end
    if not result or not result.Gui or not result.Gui.Parent or not result.Root then
        self.StartupError = "CreateWindow returned an incomplete window (missing Gui or Root)."
        warn("[Boll UI Gen 3] Startup failed: " .. self.StartupError)
        return nil, self.StartupError
    end

    self.StartupError = nil
    self.DefaultWindow = result
    self.Window = result
    return result
end

-- Show a small diagnostic surface if construction fails, instead of failing silently.
local function showStartupError(message, attemptId)
    -- The diagnostic is intentionally delayed; a transient startup stall gets
    -- time to recover before the user sees the failure surface. A later retry
    -- invalidates this pending diagnostic.
    task.delay(1, function()
        if attemptId ~= exportedBollUI._startupAttemptId or not exportedBollUI.StartupError then
            return
        end
        local parent = select(1, resolveGuiParent())
        if not parent then
            warn("[Boll UI Gen 3] No GUI parent is available for the startup diagnostic.")
            return
        end

        pcall(function()
            local old = parent:FindFirstChild("BollUI_StartupDiagnostic")
            if old then old:Destroy() end

            local diagnostic = Instance.new("ScreenGui")
            diagnostic.Name = "BollUI_StartupDiagnostic"
            diagnostic.ResetOnSpawn = false
            diagnostic.IgnoreGuiInset = true
            diagnostic.DisplayOrder = 10000
            diagnostic.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            diagnostic.Parent = parent

            local panel = Instance.new("Frame")
            panel.Name = "Panel"
            panel.AnchorPoint = Vector2.new(0.5, 0.5)
            panel.Position = UDim2.fromScale(0.5, 0.5)
            panel.Size = UDim2.new(0.9, 0, 0, 360)
            panel.BackgroundColor3 = Color3.fromRGB(20, 23, 34)
            panel.BorderSizePixel = 0
            panel.Parent = diagnostic
            Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)
            local sizeLimit = Instance.new("UISizeConstraint")
            sizeLimit.MinSize = Vector2.new(260, 300)
            sizeLimit.MaxSize = Vector2.new(520, 360)
            sizeLimit.Parent = panel

            local heading = Instance.new("TextLabel")
            heading.BackgroundTransparency = 1
            heading.Position = UDim2.fromOffset(18, 14)
            heading.Size = UDim2.new(1, -58, 0, 28)
            heading.Font = Enum.Font.GothamMedium
            heading.Text = "Boll UI Gen 3"
            heading.TextColor3 = Color3.fromRGB(255, 115, 130)
            heading.TextSize = 17
            heading.TextXAlignment = Enum.TextXAlignment.Left
            heading.Parent = panel

            local close = Instance.new("TextButton")
            close.Name = "Close"
            close.AnchorPoint = Vector2.new(1, 0)
            close.Position = UDim2.new(1, -10, 0, 9)
            close.Size = UDim2.fromOffset(34, 34)
            close.BackgroundColor3 = Color3.fromRGB(54, 59, 78)
            close.BorderSizePixel = 0
            close.Font = Enum.Font.GothamMedium
            close.Text = "×"
            close.TextColor3 = Color3.new(1, 1, 1)
            close.TextSize = 22
            close.Parent = panel
            Instance.new("UICorner", close).CornerRadius = UDim.new(0, 9)
            close.Activated:Connect(function()
                if diagnostic and diagnostic.Parent then diagnostic:Destroy() end
            end)

            local detail = Instance.new("TextLabel")
            detail.Name = "Message"
            detail.BackgroundTransparency = 1
            detail.Position = UDim2.fromOffset(18, 54)
            detail.Size = UDim2.new(1, -36, 0, 224)
            detail.Font = Enum.Font.Gotham
            detail.Text = "Boll UI Gen 3 не удалось запустить.\n\nОшибка:\n" .. tostring(message)
                .. "\n\nСделайте скриншот этого окна, чтобы исправить причину."
            detail.TextColor3 = Color3.fromRGB(225, 230, 242)
            detail.TextSize = 12
            detail.TextWrapped = true
            detail.TextXAlignment = Enum.TextXAlignment.Left
            detail.TextYAlignment = Enum.TextYAlignment.Top
            detail.Parent = panel

            local ratingLabel = Instance.new("TextLabel")
            ratingLabel.BackgroundTransparency = 1
            ratingLabel.Position = UDim2.fromOffset(18, 286)
            ratingLabel.Size = UDim2.new(1, -36, 0, 20)
            ratingLabel.Font = Enum.Font.GothamMedium
            ratingLabel.Text = "Оцените Boll UI (необязательно)"
            ratingLabel.TextColor3 = Color3.fromRGB(190, 198, 215)
            ratingLabel.TextSize = 12
            ratingLabel.TextXAlignment = Enum.TextXAlignment.Left
            ratingLabel.Parent = panel

            local selectedRating = 0
            local starButtons = {}
            local starRow = Instance.new("Frame")
            starRow.Name = "Rating"
            starRow.BackgroundTransparency = 1
            starRow.Position = UDim2.fromOffset(16, 310)
            starRow.Size = UDim2.new(1, -32, 0, 38)
            starRow.Parent = panel

            local starLayout = Instance.new("UIListLayout")
            starLayout.FillDirection = Enum.FillDirection.Horizontal
            starLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
            starLayout.SortOrder = Enum.SortOrder.LayoutOrder
            starLayout.Padding = UDim.new(0, 5)
            starLayout.Parent = starRow

            local function refreshStars()
                for index, star in ipairs(starButtons) do
                    star.TextColor3 = index <= selectedRating
                        and Color3.fromRGB(255, 198, 72)
                        or Color3.fromRGB(105, 113, 132)
                end
            end

            for index = 1, 5 do
                local star = Instance.new("TextButton")
                star.Name = "Star" .. index
                star.LayoutOrder = index
                star.Size = UDim2.fromOffset(34, 34)
                star.BackgroundTransparency = 1
                star.BorderSizePixel = 0
                star.Font = Enum.Font.GothamMedium
                star.Text = "★"
                star.TextSize = 27
                star.TextColor3 = Color3.fromRGB(105, 113, 132)
                star.Parent = starRow
                star.Activated:Connect(function()
                    selectedRating = index
                    exportedBollUI.StartupRating = selectedRating -- local session only
                    refreshStars()
                end)
                starButtons[index] = star
            end
            refreshStars()

            exportedBollUI.StartupDiagnosticGui = diagnostic
        end)
    end)
end

-- BOLL UI GEN 3 v6.3.23 — PERSONALIZATION COMMAND PACK
-- Optional CreateWindow commands: Transparency/прозрачность, Palette/цвет,
-- RPG, Particles/частички, and Images. These are additive wrappers; the
-- existing window, tabs, widgets, startup and public methods remain intact.

BollUI.Version = BOLL_BUILD
BollUI.Generation = "Gen 3"

local BollColorPalette = {
    -- Neutral / monochrome
    Obsidian="#111318", Graphite="#252A33", Slate="#46505F", Steel="#718096", Silver="#AEB8C5", Pearl="#E8EDF2", Snow="#FFFFFF", Ivory="#FFF4D6",
    -- Reds / pinks
    Ruby="#9B1C31", Crimson="#D7263D", Scarlet="#F04438", Coral="#FF6F61", Salmon="#FA8E82", Rose="#E84A8A", Pink="#F28AB2", Blush="#F7C6D0", Magenta="#C026D3", Fuchsia="#E879F9",
    -- Oranges / yellows / browns
    Burgundy="#6D213C", Wine="#722F37", Maroon="#800000", Rust="#B45309", Terracotta="#C66B4E", Copper="#B87333", Amber="#D97706", Orange="#F97316", Peach="#FDBA9A", Gold="#EAB308", Lemon="#FDE047", Cream="#FFF1B8", Sand="#D6B98C", Chocolate="#6B4226", Coffee="#493323",
    -- Greens
    Forest="#14532D", Emerald="#059669", Jade="#0F9D78", Mint="#6EE7B7", Sage="#9CAF88", Olive="#68732F", Lime="#84CC16", Chartreuse="#A3E635", Seafoam="#80CBC4", Teal="#0F766E",
    -- Blues / cyans
    Navy="#172554", MidnightBlue="#1E3A8A", RoyalBlue="#3156C8", Cobalt="#2457C5", Azure="#168AAD", Sky="#38BDF8", Ice="#BAE6FD", Cyan="#06B6D4", Turquoise="#2DD4BF", Aqua="#67E8F9", Denim="#35618D",
    -- Purples
    Indigo="#4338CA", Violet="#7C3AED", Purple="#9333EA", Lavender="#B9A5F5", Lilac="#C8A2C8", Orchid="#DA70D6", Plum="#7E3F8F", Amethyst="#9966CC",
    -- Extra muted / pastel shades
    DustyBlue="#7895B2", DustyRose="#C08081", Mauve="#B784A7", Mushroom="#B6A89A", Moss="#667C4A", Arctic="#D9F0F2", Butter="#F5E6A8",
}
BollUI.ColorPalette = BollColorPalette

local function bollResolveColor(value)
    if typeof(value) == "Color3" then return value end
    if type(value) ~= "string" then return nil end
    local named = BollColorPalette[value] or BollColorPalette[string.gsub(value, "%s+", "")]
    if named then return Color3.fromHex(named) end
    local hex = string.match(value, "^#?(%x%x%x%x%x%x)$")
    if hex then return Color3.fromHex("#" .. hex) end
    return nil
end

function BollUI:GetColorPalette()
    local result = {}
    for name, hex in pairs(BollColorPalette) do result[name] = hex end
    return result
end

function BollUI:CreatePaletteTheme(colorValue, baseTheme)
    local color = bollResolveColor(colorValue)
    if not color then return false, "Unknown palette color or invalid hex color" end
    local baseName = baseTheme or self.ThemeName or "Terra"
    local base = Themes[baseName] or Themes.Midnight
    local values = table.clone(base)
    values.Accent = color
    values.Accent2 = color:Lerp(Color3.new(1, 1, 1), 0.22)
    values.Stroke = color:Lerp(values.Background, 0.58)
    local themeName = "BollCustom_" .. tostring(math.floor(color.R * 255)) .. "_" .. tostring(math.floor(color.G * 255)) .. "_" .. tostring(math.floor(color.B * 255))
    local registered, result = self:RegisterTheme(themeName, values, baseName)
    if not registered then return false, result end
    local ok, err = self:SetTheme(themeName)
    if not ok then return false, err end
    return true, themeName
end

local function bollNormalizePercent(value, defaultValue)
    local n = tonumber(value)
    if not n or n ~= n or n == math.huge or n == -math.huge then return defaultValue end
    return math.clamp(n, 0, 100) / 100
end

local function bollApplyTransparency(window, amount)
    if not window or not window.Gui then return false end
    applyBollTransparency(window, amount)
    return true
end

local function bollApplyRPG(window, level)
    if not window or not window.Gui then return false end
    local allowed = {[5]=true,[10]=true,[15]=true,[20]=true}
    local percent = tonumber(level) or 0
    if percent == 0 then
        if window._bollRPGConnection then pcall(function() window._bollRPGConnection:Disconnect() end) end
        window._bollRPGConnection = nil
        if window._bollRPGAddedConnection then window._bollRPGAddedConnection:Disconnect() end
        window._bollRPGAddedConnection = nil
        for _, strokeObject in ipairs(window._bollRPGStrokes or {}) do
            if strokeObject and strokeObject.Parent then
                local original = strokeObject:GetAttribute("BollRPGOriginalColor")
                if typeof(original) == "Color3" then strokeObject.Color = original end
            end
        end
        window._bollRPGStrokes = {}
        return true
    end
    if not allowed[percent] then return false, "RPG accepts only 5, 10, 15, 20 or 0 (off)" end
    if window._bollRPGConnection then pcall(function() window._bollRPGConnection:Disconnect() end) end
    local all = {}
    for _, item in ipairs(window.Gui:GetDescendants()) do
        if item:IsA("UIStroke") and not (window._bollSplash and item:IsDescendantOf(window._bollSplash)) then
            table.insert(all, item)
        end
    end
    local count = math.max(1, math.ceil(#all * percent / 100))
    window._bollRPGStrokes = {}
    local function rememberStroke(item)
        if item and item:IsA("UIStroke") and #window._bollRPGStrokes < count then
            if item:GetAttribute("BollRPGOriginalColor") == nil then
                item:SetAttribute("BollRPGOriginalColor", item.Color)
            end
            table.insert(window._bollRPGStrokes, item)
        end
    end
    for index = 1, count do
        local item = all[index]
        if item then rememberStroke(item) end
    end
    if window._bollRPGAddedConnection then pcall(function() window._bollRPGAddedConnection:Disconnect() end) end
    window._bollRPGAddedConnection = window.Gui.DescendantAdded:Connect(function(item)
        if #window._bollRPGStrokes < count then rememberStroke(item) end
    end)
    local hue = 0
    window._bollRPGConnection = game:GetService("RunService").Heartbeat:Connect(function(dt)
        if not window.Gui or not window.Gui.Parent then
            if window._bollRPGConnection then window._bollRPGConnection:Disconnect() end
            window._bollRPGConnection = nil
            return
        end
        hue = (hue + dt * 0.12) % 1
        local color = Color3.fromHSV(hue, 0.82, 1)
        for _, item in ipairs(window._bollRPGStrokes) do
            if item and item.Parent then item.Color = color end
        end
    end)
    window._bollRPGLevel = percent
    return true
end

local BollParticlePresets = {
    "✦", "✧", "•", "❋", "✿", "❄", "★", "◇", "＋", "♥",
}
BollUI.ParticlePresets = BollParticlePresets

local function bollStartParticles(window, config)
    config = type(config) == "table" and config or {}
    if not window or not window.Gui then return false end
    if window._bollParticleFolder then pcall(function() window._bollParticleFolder:Destroy() end) end
    local folder = Instance.new("Frame")
    folder.Name = "BollUI_CustomParticles"
    folder.BackgroundTransparency = 1
    folder.Size = UDim2.fromScale(1, 1)
    folder.ClipsDescendants = true
    folder.ZIndex = tonumber(config.ZIndex) or 2
    folder.Parent = window.Gui
    window._bollParticleFolder = folder
    local preset = math.clamp(math.floor(tonumber(config.Preset) or 1), 1, #BollParticlePresets)
    local imageId = config.ImageId or config.PNG or config.Image
    local amount = math.clamp(math.floor(tonumber(config.Count) or 12), 1, 30)
    local speed = math.clamp(tonumber(config.Speed) or 1, 0.25, 3)
    local tint = bollResolveColor(config.Color) or Color3.fromRGB(220, 225, 255)
    local rng = Random.new()
    local active = 0
    local function spawnParticle(prewarm)
        if not folder.Parent or active >= amount then return end
        active += 1
        local size = rng:NextInteger(10, 22)
        local x = rng:NextNumber(0.03, 0.97)
        local y = prewarm and rng:NextNumber(0.15, 1.0) or 1.05
        local object, transparencyKey
        if imageId then
            object = Instance.new("ImageLabel")
            local id = tostring(imageId)
            object.Image = string.match(id, "^rbx") and id or ("rbxassetid://" .. id)
            object.ImageColor3 = tint
            object.Size = UDim2.fromOffset(size, size)
            transparencyKey = "ImageTransparency"
        else
            object = Instance.new("TextLabel")
            object.Size = UDim2.fromOffset(size + 8, size + 8)
            object.Font = Enum.Font.GothamMedium
            object.Text = BollParticlePresets[preset]
            object.TextColor3 = tint
            object.TextSize = size
            transparencyKey = "TextTransparency"
        end
        object.BackgroundTransparency = 1
        object[transparencyKey] = 1
        object.AnchorPoint = Vector2.new(0.5, 0.5)
        object.Position = UDim2.fromScale(x, y)
        object.Rotation = rng:NextInteger(-35, 35)
        object.ZIndex = folder.ZIndex + 1
        object.Parent = folder
        local duration = math.max(1, (rng:NextNumber(7, 12) / speed) * (y + 0.1) / 1.15)
        TweenService:Create(object, TweenInfo.new(0.8), {[transparencyKey] = rng:NextNumber(0.2, 0.55)}):Play()
        TweenService:Create(object, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
            Position = UDim2.fromScale(math.clamp(x + rng:NextNumber(-0.1, 0.1), 0, 1), -0.1),
            Rotation = object.Rotation + rng:NextInteger(-90, 90),
        }):Play()
        task.delay(duration, function()
            active -= 1
            pcall(function() object:Destroy() end)
        end)
    end
    for _ = 1, amount do spawnParticle(true) end
    local running = true
    task.spawn(function()
        while running and folder.Parent and window.Gui and window.Gui.Parent do
            task.wait(math.clamp(0.6 / speed, 0.2, 2))
            folder.Visible = window.Root.Visible
            if folder.Visible then spawnParticle(false) end
        end
    end)
    window._bollStopParticles = function()
        running = false
        if folder and folder.Parent then folder:Destroy() end
    end
    return true
end

local function bollAddCustomImages(window, images)
    if not window or not window.Gui or type(images) ~= "table" then return false end
    local folder = window.Gui:FindFirstChild("BollUI_CustomImages")
    if not folder then
        folder = Instance.new("Frame")
        folder.Name = "BollUI_CustomImages"
        folder.BackgroundTransparency = 1
        folder.Size = UDim2.fromScale(1, 1)
        folder.ZIndex = 80
        folder.Parent = window.Gui
    end
    local created = {}
    for _, item in ipairs(images) do
        if type(item) == "table" and item.Id then
            local image = Instance.new("ImageLabel")
            image.Name = tostring(item.Name or "CustomImage")
            image.BackgroundTransparency = 1
            image.Image = tostring(item.Id):match("^rbx") and tostring(item.Id) or ("rbxassetid://" .. tostring(item.Id))
            image.AnchorPoint = Vector2.new(0.5, 0.5)
            -- Boll coordinates: X/Y are 0..1000, origin is top-left; optional
            -- OffsetX/OffsetY are pixels. This is intentionally separate from Roblox UDim2.
            local x = math.clamp(tonumber(item.X) or 500, 0, 1000) / 1000
            local y = math.clamp(tonumber(item.Y) or 500, 0, 1000) / 1000
            image.Position = UDim2.new(x, tonumber(item.OffsetX) or 0, y, tonumber(item.OffsetY) or 0)
            image.Size = UDim2.fromOffset(math.clamp(tonumber(item.Width) or 80, 8, 800), math.clamp(tonumber(item.Height) or 80, 8, 800))
            image.ScaleType = Enum.ScaleType.Fit
            image.ImageTransparency = math.clamp(tonumber(item.Transparency) or 0, 0, 1)
            image.ZIndex = math.clamp(math.floor(tonumber(item.ZIndex) or 81), 1, 200)
            image.Parent = folder
            table.insert(created, image)
        end
    end
    return created
end

local _bollPersonalizationCreateWindow = BollUI.CreateWindow
function BollUI:CreateWindow(options)
    options = type(options) == "table" and table.clone(options) or {}
    local transparency = options["прозрачность"]
    if transparency == nil then transparency = options.Transparency or options.transparency end
    local palette = options["цвет"] or options.Palette or options.palette or options.Color
    local rpg = options.RPG or options["радуга"] or options.Rgb or options.RGB
    local particles = options["частички"] or options.Particles or options.particles
    local images = options.Images or options["картинки"]
    if palette ~= nil then
        local color = bollResolveColor(palette)
        if color then
            local baseName = Themes[options.Theme] and options.Theme or "Terra"
            local values = table.clone(Themes[baseName])
            values.Accent = color
            values.Accent2 = color:Lerp(Color3.new(1, 1, 1), 0.22)
            values.Stroke = color:Lerp(values.Background, 0.58)
            options.Theme = "BollPalette_" .. color:ToHex()
            self:RegisterTheme(options.Theme, values, baseName)
        else
            warn("[Boll UI] Unknown palette color: " .. tostring(palette))
        end
    end

    -- One window only: a developer's own window replaces the autostart one.
    local default = self.DefaultWindow
    if default and not self._initializing and not default._destroyed then
        self.DefaultWindow, self.Window = nil, nil
        pcall(function() default:Destroy() end)
    end

    local window = _bollPersonalizationCreateWindow(self, options)
    if not window then return window end
    if transparency ~= nil then
        local raw = tonumber(transparency)
        if raw and raw > 1 then raw = raw / 1000 end
        if raw then bollApplyTransparency(window, math.clamp(raw, 0, 1)) end
    end
    if rpg ~= nil then
        local level = type(rpg) == "boolean" and (rpg and 20 or 0) or tonumber(rpg)
        local ok, err = bollApplyRPG(window, level or 0)
        if not ok then self:LogError("RPGCommand", err) end
    end
    if particles ~= nil and particles ~= false then
        bollStartParticles(window, type(particles) == "table" and particles or {})
    end
    if type(images) == "table" then window.CustomImages = bollAddCustomImages(window, images) end
    window.SetTransparency = function(_, value)
        local raw = tonumber(value)
        if not raw then return false end
        if raw > 1 then raw = raw / 1000 end
        return bollApplyTransparency(window, math.clamp(raw, 0, 1))
    end
    window.SetRPG = function(_, value) return bollApplyRPG(window, value) end
    window.SetParticles = function(_, config) return bollStartParticles(window, config) end
    window.AddImages = function(_, list) return bollAddCustomImages(window, list) end
    local oldDestroy = window.Destroy
    if type(oldDestroy) == "function" and not window._bollPersonalizationDestroyWrapped then
        window._bollPersonalizationDestroyWrapped = true
        function window:Destroy(...)
            if self._bollRPGConnection then pcall(function() self._bollRPGConnection:Disconnect() end) end
            if self._bollRPGAddedConnection then pcall(function() self._bollRPGAddedConnection:Disconnect() end) end
            if self._bollTransparencyConnection then pcall(function() self._bollTransparencyConnection:Disconnect() end) end
            if self._bollStopParticles then pcall(self._bollStopParticles) end
            return oldDestroy(self, ...)
        end
    end
    return window
end


-- Terraria-like pixel skin and the fixed Settings / Notifications tabs.
do
    local function pixelate(o)
        pcall(function()
            if o.Name == "Px" then return end
            if o:IsA("UICorner") then
                o.CornerRadius = UDim.new(0, 2)
            elseif o:IsA("UIStroke") then
                o.LineJoinMode = Enum.LineJoinMode.Miter
                if o.Parent:IsA("TextButton") or o.Parent:IsA("TextBox") then
                    o.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                    o.Thickness = 2
                end
            elseif o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
                o.Font = Enum.Font.Arcade
                o.TextSize = math.max(8, math.floor(o.TextSize * 0.76))
                o.TextStrokeColor3 = Color3.fromRGB(10, 10, 26)
                o.TextStrokeTransparency = 0.15
                if o:IsA("TextButton") and o.BackgroundTransparency < 1 and not o:FindFirstChildOfClass("UIGradient") then
                    local bevel = Instance.new("UIGradient")
                    bevel.Rotation = 90
                    bevel.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
                        ColorSequenceKeypoint.new(0.75, Color3.fromRGB(226, 226, 236)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 150, 172))})
                    bevel.Parent = o
                end
            end
        end)
    end

    local fixed = {Main = true, Search = true, Settings = true, Notifications = true}
    local base = BollUI.CreateWindow
    function BollUI:CreateWindow(options)
        self._sizeSetting = not options or options.SizeSetting ~= false
        local window = base(self, options)
        if not window then return window end
        local library, t = window.Library, self.Theme

        local createTab, removeTab = window.CreateTab, window.RemoveTab
        function window:CreateTab(name, icon)
            if name == "Настройки" then name = "Settings" end
            if name == "Уведомления" then name = "Notifications" end
            return createTab(self, name, icon)
        end
        function window:RemoveTab(name)
            if fixed[name] then return false end
            return removeTab(self, name)
        end

        local settings = window:CreateTab("Settings", "gear")
        local inbox = window:CreateTab("Notifications", "bell")
        local function headerTab(tab, icon, offset)
            tab.Button.Visible = false
            local b = button(window.Topbar, "", t, 30)
            b.Name = "Header" .. tab.Name
            b.Size = UDim2.fromOffset(32, 30)
            b.Position = UDim2.new(1, offset, 0, 12)
            pngIcon(b, icon, UDim2.fromOffset(5, 4), 22)
            b.Activated:Connect(function() window:SelectTab(tab.Name) end)
            return b
        end
        headerTab(settings, "gear", -118)
        local bell = headerTab(inbox, "bell", -80)
        local badge = make("Frame", {Name = "Badge", BackgroundColor3 = t.Bad, BorderSizePixel = 0,
            Size = UDim2.fromOffset(8, 8), Position = UDim2.new(1, -6, 0, -2), Visible = false}, bell)

        if self._sizeSetting ~= false then
            local menu = settings:CreateSection("Menu size", "Full")
            menu:CreateStepper({Name = "Size %", Min = 70, Max = 140, Step = 10, Default = 100,
                Callback = function(value) window:SetScale(value / 100) end})
            function window:RemoveSizeSetting()
                menu.Frame.Visible = false
            end
        end

        local history = inbox:CreateSection("History", "Full")
        local function refresh()
            if not history.Frame.Parent then return end
            for _, child in ipairs(history.Frame:GetChildren()) do
                if child.Name == "Entry" then child:Destroy() end
            end
            local items = library._history or {}
            for i = #items, 1, -1 do
                local row = label(history.Frame, items[i], 12, t.Text)
                row.Name = "Entry"
                row.TextWrapped = true
                row.AutomaticSize = Enum.AutomaticSize.Y
                row.Size = UDim2.new(1, 0, 0, 20)
                row.LayoutOrder = #items - i + 10
            end
        end
        history:CreateButton({Name = "Clear", Callback = function()
            library._history = {}
            refresh()
        end})
        library._onNotify = function()
            badge.Visible = window.ActiveTab ~= inbox
            refresh()
        end
        local selectTab = window.SelectTab
        function window:SelectTab(name)
            if name == "Notifications" then badge.Visible = false end
            return selectTab(self, name)
        end
        refresh()

        for _, o in ipairs(window.Gui:GetDescendants()) do
            if not (window._bollSplash and o:IsDescendantOf(window._bollSplash)) then pixelate(o) end
        end
        window.Gui.DescendantAdded:Connect(function(o) task.defer(pixelate, o) end)
        return window
    end
end

-- v7.15: five commands (SaveConfig, LoadConfig, AllOff, ResetPosition, SetHotkey).
do
    local CONFIG = "BollUI_config.json"
    local Http = game:GetService("HttpService")

    for _, method in ipairs({"CreateToggle", "CreateSlider"}) do
        local original = Section[method]
        Section[method] = function(self, options)
            options = options or {}
            local api = original(self, options)
            local heading = self.Frame:FindFirstChild("Heading")
            self.Library._controls = self.Library._controls or {}
            table.insert(self.Library._controls, {
                key = (heading and heading.Text or "") .. "/" .. tostring(options.Name or method),
                api = api, options = options, toggle = method == "CreateToggle", frame = self.Frame})
            return api
        end
    end

    local function apply(control, value)
        control.api:Set(value)
        if control.options.Callback then task.spawn(control.options.Callback, control.api:Get()) end
    end

    local base = BollUI.CreateWindow
    function BollUI:CreateWindow(options)
        options = options or {}
        self._controls = {}
        local window = base(self, options)
        if not window then return window end
        local library = window.Library
        local function say(text) library:Notify("Boll UI", text, 3) end
        local function alive(control) return control.frame:IsDescendantOf(window.Gui) end

        function window:SaveConfig()
            local data = {}
            for _, c in ipairs(library._controls) do
                if alive(c) then data[c.key] = c.api:Get() end
            end
            local ok = pcall(function() writefile(CONFIG, Http:JSONEncode(data)) end)
            say(ok and "Config saved" or "This injector cannot save files")
            return ok
        end

        function window:LoadConfig()
            local ok, data = pcall(function() return Http:JSONDecode(readfile(CONFIG)) end)
            if not ok or type(data) ~= "table" then say("No saved config yet") return false end
            for _, c in ipairs(library._controls) do
                if alive(c) and data[c.key] ~= nil then apply(c, data[c.key]) end
            end
            say("Config loaded")
            return true
        end

        function window:AllOff()
            for _, c in ipairs(library._controls) do
                if alive(c) and c.toggle and c.options.Name ~= "Lock Boll button" and c.api:Get() then
                    apply(c, false)
                end
            end
            say("All toggles are off")
        end

        function window:ResetPosition()
            self:Center()
            if self.ToggleButton then self.ToggleButton.Position = UDim2.new(0.5, 0, 0, 30) end
            say("Position reset")
        end

        local hotkey = Enum.KeyCode.RightControl
        function window:SetHotkey(key)
            if typeof(key) ~= "EnumItem" then return false end
            hotkey = key
            return true
        end
        local connection = UserInputService.InputBegan:Connect(function(input, processed)
            if processed or input.KeyCode ~= hotkey or window._bollSplash then return end
            window.Root.Visible = not window.Root.Visible
            window.ToggleButton.Visible = not window.Root.Visible
        end)
        window.Gui.Destroying:Connect(function() connection:Disconnect() end)

        return window
    end
end

-- Translation of the built-in texts, and the projector-screen ropes.
do
    local RU = {Main = "Главная", Credits = "Авторы", Search = "Поиск", Settings = "Настройки",
        Notifications = "Уведомления", ["Player Overview"] = "Игроки", Welcome = "Добро пожаловать",
        ["Players in this server"] = "Игроки на сервере", Developers = "Разработчики",
        ["Boll UI contributor"] = "Участник Boll UI", ["Menu size"] = "Размер меню", ["Size %"] = "Размер %",
        History = "История", Clear = "Очистить", Results = "Результаты", ["Search..."] = "Поиск...",
        ["Search all functions..."] = "Поиск по функциям...",
        ["Welcome to Boll UI. Add your own sections to Main, or create additional tabs for your project settings."] =
            "Добро пожаловать в Boll UI. Добавляй свои секции на Главную или создавай новые вкладки."}

    local base = BollUI.CreateWindow
    function BollUI:CreateWindow(options)
        options = options or {}
        local window = base(self, options)
        if not window then return window end
        local words = {}

        local function translate(o)
            local property = o:IsA("TextBox") and "PlaceholderText"
                or (o:IsA("TextLabel") or o:IsA("TextButton")) and "Text"
            if not property then return end
            local original = o:GetAttribute("BollSource") or o[property]
            if words[original] then
                o:SetAttribute("BollSource", original)
                o[property] = words[original]
            end
        end
        -- "ru", or your own table: {Main = "Inicio", Settings = "Ajustes"}
        function window:SetLanguage(language)
            local chosen = language == "ru" and RU or type(language) == "table" and language
            if not chosen then return false end
            for key, value in pairs(chosen) do words[key] = value end
            self._russian = chosen == RU
            for _, o in ipairs(self.Gui:GetDescendants()) do translate(o) end
            return true
        end
        window.Gui.DescendantAdded:Connect(function(o) task.defer(translate, o) end)
        if options.Language then
            window:SetLanguage(options.Language)
        else
            -- a tab with a Russian name switches the built-in texts to Russian
            local createTab = window.CreateTab
            function window:CreateTab(name, icon)
                if string.find(name, "[\208\209]") then self:SetLanguage("ru") end
                return createTab(self, name, icon)
            end
        end

        -- ropes: only at the normal size
        local root, gui = window.Root, window.Gui
        local scale, falling, home, drop = 1, false, nil, nil
        local ropes = {}
        local function part(parent, color, w, h)
            return make("Frame", {Name = "Px", BorderSizePixel = 0, BackgroundColor3 = color,
                Size = UDim2.fromOffset(w, h)}, parent)
        end
        for index, share in ipairs({0.14, 0.86}) do
            local line = part(gui, Color3.new(), 8, 0)
            line.BackgroundTransparency, line.ClipsDescendants = 1, true
            line.AnchorPoint, line.ZIndex = Vector2.new(0.5, 0), 6
            for i = 0, 89 do
                local knot = part(line, i % 2 == 0 and Color3.fromRGB(171, 122, 70) or Color3.fromRGB(116, 78, 44), 6, 8)
                knot.AnchorPoint, knot.Position = Vector2.new(0, 1), UDim2.new(0, i % 2 * 2, 1, -i * 8)
            end
            local bolt = part(gui, Color3.fromRGB(168, 176, 196), 16, 16)
            bolt.AnchorPoint, bolt.ZIndex = Vector2.new(0.5, 0.5), 7
            make("UICorner", {Name = "Px", CornerRadius = UDim.new(1, 0)}, bolt)
            make("UIStroke", {Name = "Px", Thickness = 2, Color = Color3.fromRGB(14, 16, 38)}, bolt)
            local dot = part(bolt, Color3.fromRGB(80, 86, 112), 6, 6)
            dot.Position = UDim2.fromOffset(5, 5)
            ropes[index] = {Line = line, Bolt = bolt, Share = share}
        end

        local function follow()
            local show = root.Visible and scale == 1 and not falling and not window._bollSplash
            for _, rope in ipairs(ropes) do
                rope.Line.Visible, rope.Bolt.Visible = show, show
                if show then
                    local x = root.AbsolutePosition.X - gui.AbsolutePosition.X + root.AbsoluteSize.X * rope.Share
                    local bottom = root.AbsolutePosition.Y - gui.AbsolutePosition.Y + 8
                    local top = -gui.AbsolutePosition.Y
                    rope.Line.Position = UDim2.fromOffset(x, top)
                    rope.Line.Size = UDim2.fromOffset(8, math.max(0, bottom - top))
                    rope.Bolt.Position = UDim2.fromOffset(x, bottom)
                end
            end
        end
        local heartbeat = game:GetService("RunService").Heartbeat:Connect(follow)
        gui.Destroying:Connect(function() heartbeat:Disconnect() end)

        local function play(seconds, style, direction, goal)
            local motion = TweenService:Create(root, TweenInfo.new(seconds, style, direction), goal)
            motion:Play()
            return motion
        end
        local function unroll()
            if scale ~= 1 or falling or not root.Visible then return end
            if drop then drop:Cancel() else home = root.Position end
            root.Position = home - UDim2.fromOffset(0, 600)
            drop = play(0.9, Enum.EasingStyle.Back, Enum.EasingDirection.Out, {Position = home})
            drop.Completed:Connect(function(state)
                if state == Enum.PlaybackState.Completed then drop = nil end
            end)
        end
        root:GetPropertyChangedSignal("Visible"):Connect(unroll)
        if not window._bollSplash then task.defer(unroll) end

        local function snap()
            falling = true
            if drop then drop:Cancel() drop = nil root.Position = home end
            local rest = root.Position
            for index, rope in ipairs(ropes) do
                local side = index == 1 and -1 or 1
                local piece = rope.Line:Clone()
                piece.Visible, piece.Parent = true, gui
                local info = TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                local fall = TweenService:Create(piece, info,
                    {Rotation = side * 35, Position = piece.Position + UDim2.fromOffset(side * 70, 500)})
                fall:Play()
                fall.Completed:Connect(function() piece:Destroy() end)
            end
            task.spawn(function()
                -- fall and tilt, then slowly levitate back
                play(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In,
                    {Rotation = 11, Position = rest + UDim2.fromOffset(0, 220)}).Completed:Wait()
                task.wait(0.2)
                play(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut,
                    {Rotation = 0, Position = rest}).Completed:Wait()
                falling = false
                unroll()
            end)
        end
        window._onScale = function(value)
            local before = scale
            scale = value
            if before <= 1 and value > 1 and root.Visible and not falling then
                snap()
            elseif before ~= 1 and value == 1 and not falling then
                unroll()
            end
        end
        return window
    end
end

-- Easter egg: a pixel visitor tumbles out from behind the menu now and then.
do
    -- o outline, h hat, b band, s skin, w eye white, e pupil, j jacket, c scarf, p pants, k boots
    local BODY = {
        "....oooo....", "...ohhhho...", "..ohhhhhho..", ".obbbbbbbbo.", "oooooooooooo",
        "..osssssso..", "..osssssso..", "..osssssso..", "...osssso...", "..occcccco..",
        ".ojjjcjjjjo.", "osojjjjjjoso", "..ojjjjjjo..", "..oppppppo..", "..oppooppo..", "..okkooKKo..",
    }
    local COLORS = {o = {24, 20, 36}, h = {222, 170, 52}, b = {122, 70, 40}, s = {244, 196, 150},
        w = {255, 255, 255}, e = {30, 30, 60}, j = {124, 94, 222}, c = {232, 84, 96},
        p = {62, 74, 128}, k = {90, 56, 40}, K = {90, 56, 40}}

    local base = BollUI.CreateWindow
    function BollUI:CreateWindow(options)
        options = options or {}
        local window = base(self, options)
        if not window or options.EasterEgg == false then return window end
        local root, gui = window.Root, window.Gui
        local busy = false

        local function russian()
            if options.Language == "ru" or window._russian then return true end
            local ok, locale = pcall(function() return game:GetService("LocalizationService").RobloxLocaleId end)
            return ok and string.sub(tostring(locale), 1, 2) == "ru"
        end

        function window:ShowEasterEgg()
            if busy or not root.Visible or self._bollSplash then return false end
            busy = true
            local hero = make("TextButton", {Name = "Px", Text = "", BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(48, 64), ZIndex = 0}, gui) -- behind the menu "wall"
            local function pixel(x, y, color, z)
                return make("Frame", {Name = "Px", BorderSizePixel = 0, ZIndex = z or 1,
                    BackgroundColor3 = Color3.fromRGB(color[1], color[2], color[3]),
                    Position = UDim2.fromOffset(x * 4, y * 4), Size = UDim2.fromOffset(4, 4)}, hero)
            end
            for y, row in ipairs(BODY) do
                for x = 1, #row do
                    local color = COLORS[string.sub(row, x, x)]
                    if color then pixel(x - 1, y - 1, color) end
                end
            end
            local pupils = {}
            for index, x in ipairs({3, 7}) do
                pixel(x, 6, COLORS.w, 2)
                pixel(x + 1, 6, COLORS.w, 2)
                pupils[index] = pixel(x + 1, 6, COLORS.e, 3)
            end

            -- come out from behind whichever side has more room
            local side = math.random(2) == 1 and -1 or 1
            local k = root.AbsoluteSize.X / math.max(1, root.Size.X.Offset)
            local center = root.AbsolutePosition - gui.AbsolutePosition + root.AbsoluteSize / 2
            local edge = center.X + side * root.AbsoluteSize.X / 2
            if edge + side * 56 < 0 or edge + side * 56 > gui.AbsoluteSize.X then
                side, edge = -side, center.X - side * root.AbsoluteSize.X / 2
            end
            local y = center.Y + math.random(-60, 60) * k
            local hidden = UDim2.fromOffset(edge - side * 30, y)
            local shown = UDim2.fromOffset(edge + side * 28, y)
            hero.Position, hero.Rotation = hidden, 0
            -- on a narrow screen there is no room outside, so he stands in front
            if edge + side * 56 < 0 or edge + side * 56 > gui.AbsoluteSize.X then
                shown, hero.ZIndex = UDim2.fromOffset(edge - side * 34, y), 20
            end
            TweenService:Create(hero, TweenInfo.new(0.6, Enum.EasingStyle.Bounce), {Position = shown}):Play()
            hero.Rotation = side * 40
            TweenService:Create(hero, TweenInfo.new(0.6, Enum.EasingStyle.Back), {Rotation = 0}):Play()

            local lastTap, found = 0, false
            hero.Activated:Connect(function()
                local now = os.clock()
                if not found and now - lastTap <= 1 then
                    found = true
                    local bubble = make("TextLabel", {BackgroundColor3 = Color3.fromRGB(48, 56, 112),
                        BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 1), ZIndex = 4,
                        Position = UDim2.new(0.5, 0, 0, -6), Size = UDim2.fromOffset(150, 28),
                        Text = russian() and "Ну, молодец!" or "Well done!",
                        TextColor3 = Color3.new(1, 1, 1), TextSize = 16, Font = Enum.Font.Gotham}, hero)
                    make("UIStroke", {Color = Color3.fromRGB(14, 16, 38), Thickness = 2,
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, bubble)
                    task.spawn(function() -- looking around
                        for _, shift in ipairs({0, 4, 0, 4, 0, 4}) do
                            if not hero.Parent then return end
                            for index, x in ipairs({3, 7}) do
                                pupils[index].Position = UDim2.fromOffset(x * 4 + shift, 24)
                            end
                            hero.Rotation = shift == 0 and -6 or 6
                            task.wait(0.45)
                        end
                    end)
                end
                lastTap = now
            end)

            task.spawn(function()
                local stay = 3
                while stay > 0 and hero.Parent and root.Visible do stay -= task.wait(0.1) end
                -- a tap near the end still gets the full three seconds of looking around
                if found and root.Visible then task.wait(3) end
                if hero.Parent then
                    TweenService:Create(hero, TweenInfo.new(0.35), {Position = hidden}):Play()
                    task.wait(0.4)
                    hero:Destroy()
                end
                busy = false
            end)
            return true
        end

        task.spawn(function()
            while gui.Parent do
                task.wait(math.random(45, 150))
                if gui.Parent then window:ShowEasterEgg() end
            end
        end)
        return window
    end
end

-- Publish the API before startup so the same environment can extend it later.
pcall(function()
    local environment = _G
    if type(getgenv) == "function" then
        local ok, executorEnvironment = pcall(getgenv)
        if ok and type(executorEnvironment) == "table" then
            environment = executorEnvironment
        end
    end
    if type(environment) == "table" then
        environment.BollUI = exportedBollUI
    end
end)

-- ModuleScripts remain opt-in. Standalone chunks wait briefly for the client GUI
-- context so an early execution cannot capture a nil LocalPlayer/PlayerGui.
local runningAsModule = false
pcall(function()
    -- some injectors hand scripts a fake, unparented ModuleScript
        runningAsModule = typeof(script) == "Instance" and script:IsA("ModuleScript") and script.Parent ~= nil
end)

-- Set getgenv().BollUI_NoAutoStart = true before loading to use only the API.
local autoStartDisabled = false
pcall(function()
    local environment = type(getgenv) == "function" and getgenv() or _G
    autoStartDisabled = environment.BollUI_NoAutoStart == true
end)

if not runningAsModule and not autoStartDisabled then
    local function startStandalone()
        local readyOk, readyError = pcall(function()
            pcall(function()
                if not game:IsLoaded() then game.Loaded:Wait() end
            end)

            local deadline = os.clock() + 12
            while not getCurrentLocalPlayer() and os.clock() < deadline do
                task.wait(0.1)
            end
        end)

        if not readyOk then
            warn("[Boll UI Gen 3] Readiness check warning: " .. tostring(readyError))
        end

        local window, startupError = exportedBollUI:Initialize()
        if not window then
            showStartupError(
                startupError or exportedBollUI.StartupError or "Unknown startup error",
                exportedBollUI._startupAttemptId
            )
        elseif exportedBollUI.StartupDiagnosticGui then
            pcall(function() exportedBollUI.StartupDiagnosticGui:Destroy() end)
            exportedBollUI.StartupDiagnosticGui = nil
        end
    end

    local spawnOk = pcall(function() task.spawn(startStandalone) end)
    if not spawnOk then startStandalone() end
end

return exportedBollUI
