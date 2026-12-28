# Boll UI

A pixel-style Roblox UI library inspired by Terraria.

Пиксельная UI-библиотека для Roblox в духе Terraria.

**Gen 3 v7.22** · **Gen 2 v0.91**

[English](#english) | [Русский](#русский)

## English

New in Gen 3 7.22: `Swallow`, which runs scripts made for 11 UI libraries in the Boll UI look.

Added in 7.21: Terra-style sliders, premium lock, four new icons, tab groups, avatars in dropdowns, Custom Search.

Two separate libraries. Pick one and follow only its part.

| | Gen 3 v7.22 | Gen 2 v0.91 |
|---|---|---|
| For | large hubs | beginners, small hubs |
| Color picker | Hue, Saturation, Brightness | R, G, B, Alpha, HEX |
| Config saves | toggles and sliders | almost all values |
| Key system | yes | yes |

### Boll UI Gen 3 v7.22

#### Quick start

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.22.lua"))()
BollUI:Ignite()

local Window = BollUI:CreateWindow({ Name = "My Hub" })
```

#### Example

A ready template for beginners or for those who don't feel like writing it. It is optional.

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.22.lua"))()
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

#### Tutorial: your first Gen 3 hub

**Step 1. Load the library.**

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.22.lua"))()
BollUI:Ignite()
```

**Step 2. Create a window.**

```lua
local Window = BollUI:CreateWindow({ Name = "My Hub", Theme = "Terra" })
```

**Step 3. Add a tab and two sections.** The second argument of `CreateSection` is `"Left"`, `"Right"` or `"Full"`.

```lua
local Tab = Window:CreateTab("Visuals", "eye")
local Colors = Tab:CreateSection("Colors", "Left")
local Info = Tab:CreateSection("Info", "Right")
```

**Step 4. Highlight your character in any color.** The Gen 3 picker passes one value, `color`.

```lua
local Players = game:GetService("Players")
local highlight = Instance.new("Highlight")
highlight.Parent = Players.LocalPlayer.Character

Colors:CreateColorPicker({
    Name = "ESP",
    Default = Color3.fromRGB(255, 60, 60),
    Callback = function(color)
        highlight.FillColor = color
    end,
})
```

**Step 5. Show progress and status.**

```lua
local bar = Info:CreateProgressBar({ Name = "Loading", Min = 0, Max = 100 })
local card = Info:CreateStatusCard({ Title = "Status", Description = "Starting" })

for i = 0, 100, 20 do
    bar:Set(i)
    task.wait(0.2)
end
card:SetStatus("Ready", Color3.fromRGB(110, 224, 104))
```

**Step 6. Ask before a dangerous action.**

```lua
Info:CreateButton({ Name = "Reset", Callback = function()
    Window:Confirm({
        Title = "Reset",
        Message = "Are you sure?",
        ConfirmText = "Yes",
        CancelText = "No",
        OnConfirm = function() bar:Set(0) end,
    })
end })
```

**Step 7. Save the settings.**

```lua
Info:CreateButton({ Name = "Save", Callback = function() Window:SaveConfig() end })
Info:CreateButton({ Name = "Load", Callback = function() Window:LoadConfig() end })
```

> In Gen 3 `SaveConfig` stores **toggles and sliders** (including the three sliders of a color picker) in `BollUI_config.json`. For dropdowns and text fields use profiles with an `Id`.

**Step 8. A toggle and a slider for the highlight.** `highlight` comes from step 4.

```lua
Colors:CreateToggle({ Id = "ShowEsp", Name = "Show highlight", Default = true,
    Callback = function(on) highlight.Enabled = on end })
Colors:CreateSlider({ Id = "EspFill", Name = "Transparency %", Min = 0, Max = 100, Default = 50,
    Callback = function(value) highlight.FillTransparency = value / 100 end })
```

**Step 9. A dropdown that changes the theme.**

```lua
Info:CreateDropdown({ Id = "MyTheme", Name = "Theme", Options = BollUI:GetThemes(), Default = "Terra",
    Callback = function(name) BollUI:SetTheme(name) end })
```

**Step 10. Your own search tab.** `Search` receives the text and returns a list.

```lua
Window:CreateCustomSearch({
    Name = "Item search",
    Placeholder = "Type a name...",
    Search = function(query)
        local found = {}
        for _, name in ipairs({ "Sword", "Shield", "Potion" }) do
            if string.find(string.lower(name), string.lower(query), 1, true) then
                table.insert(found, { Title = name })
            end
        end
        return found
    end,
    OnSelect = function(item) print(item.Title) end,
})
```

**Step 11. Lock a paid element.** More in the Premium section below.

```lua
Window:SetPremium({ Link = "https://example.com/buy" })
Info:CreateSlider({ Name = "Paid slider", Premium = true })
```

**Step 12. The whole hub in one script.**

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.22.lua"))()
BollUI:Ignite()

local Window = BollUI:CreateWindow({ Name = "My Hub", Theme = "Terra" })
local Tab = Window:CreateTab("Visuals", "eye")
local Colors = Tab:CreateSection("Main", "Left")
local Info = Tab:CreateSection("Info", "Right")

local highlight = Instance.new("Highlight")
highlight.Parent = game:GetService("Players").LocalPlayer.Character

Colors:CreateColorPicker({ Name = "ESP", Default = Color3.fromRGB(255, 60, 60),
    Callback = function(color) highlight.FillColor = color end })
Colors:CreateToggle({ Id = "ShowEsp", Name = "Show highlight", Default = true,
    Callback = function(on) highlight.Enabled = on end })
Colors:CreateSlider({ Id = "EspFill", Name = "Transparency %", Min = 0, Max = 100, Default = 50,
    Callback = function(value) highlight.FillTransparency = value / 100 end })

Info:CreateDropdown({ Id = "MyTheme", Name = "Theme", Options = BollUI:GetThemes(), Default = "Terra",
    Callback = function(name) BollUI:SetTheme(name) end })
Info:CreateButton({ Name = "Save", Callback = function() Window:SaveConfig() end })
Info:CreateButton({ Name = "Load", Callback = function() Window:LoadConfig() end })

Window:CreateCustomSearch({
    Name = "Item search",
    Placeholder = "Type a name...",
    Search = function(query)
        local found = {}
        for _, name in ipairs({ "Sword", "Shield", "Potion" }) do
            if string.find(string.lower(name), string.lower(query), 1, true) then
                table.insert(found, { Title = name })
            end
        end
        return found
    end,
    OnSelect = function(item) print(item.Title) end,
})
```


#### Lock

The menu and the Boll button can be **moved right away**. Lock them with the command below or with the "Lock menu" switch in Settings.

```lua
Window:Lock()              -- fixed in place
Window:Unlock()            -- can be moved again
print(Window:IsLocked())   -- true / false
```

#### Premium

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

#### Tab icons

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
| `filter` | filters |
| `shield` | protection, anti |
| `home` | house, base |
| `player` | player, character |
| `teleport` | teleport |
| `world` | world, server |
| `heart` | health, favorites |
| `bolt` | speed, movement |
| `fire` | troll, fling |
| `car` | vehicles |
| `key` | keys |
| `folder` | files |
| `flag` | quests |
| `gift` | rewards |
| `music` | music, sound |
| `info` | information |
| `trophy` | wins, rank |

#### Tab groups

Tabs with the same icon are merged into **one button**. Inside it there are text sub-tabs and a purple frame divider. For example, "Emotes", "Animations" and "Dances" become one button. Built-in tabs are never merged.

#### Window options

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

#### Key system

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

#### Removing tabs

```lua
Window:RemoveMain()                        -- removes Main
Window:RemoveTabs({ "Main", "Search" })    -- removes several tabs by name

BollUI:Swallow("YOUR_SCRIPT_LINK", { "Main", "Combat" })  -- remove tabs while porting
```

Letter case does not matter. `Settings` and `Notifications` stay. In `Swallow` the tabs are removed after the script has run, so features that are on by default still start.

#### Swallow: scripts for other UI libraries (new in 7.22, beta)

**Tutorial**

1. Load Boll UI Gen 3 (see Quick start).
2. Put the link to your script for a supported library (or its code) in place of `YOUR_SCRIPT_LINK`.
3. Run with `DryRun = true` first and read `report.Error`.
4. If there is no error, run without `DryRun`.

`BollUI:Swallow(source, options)` takes a script (code as text, or a link) made for a supported library and runs it with a Boll UI window.

```lua
local report = BollUI:Swallow("YOUR_SCRIPT_LINK", { DryRun = true })  -- check only
print(report.Ok, report.Library, report.Error)

BollUI:Swallow("YOUR_SCRIPT_LINK")  -- run
```

| Option | What it does |
|---|---|
| `DryRun` (beta) | analyses the script and does not run it |
| `AllowRisky` (beta) | runs even if suspicious text was found |
| `OnStage` (beta) | `function(number, name)` for the five stages (names are in Russian) |

| In `report` | Meaning |
|---|---|
| `Ok, Error` (beta) | result and the reason of a failure |
| `Stage` (beta) | stage reached, 1–5 |
| `Library` (beta) | name of the detected library |
| `Translated` (beta) | number of translated elements |
| `Missing` (beta) | calls that have no translation |
| `Warnings` (beta) | warnings |
| `Window` (beta) | the created window |

**Beta support (11):** Rayfield, ArrayField, Orion, Fluent, Linoria, Obsidian, Kavo, WindUI, Venyx, Mercury, Wizard.

Limits: the library link must contain its name and be loaded with `game:HttpGet`. Library configs, theme and save managers and dialogs are not carried over. Mouse keybinds, hold-to-interact and refreshing multi-choice lists are not supported. Check `report.Missing` and `report.Warnings`. The adapters were tested with a simulation, not in Roblox.

**Run only scripts you trust.** The check looks for a few strings (Discord webhooks, Telegram API, cookies) and hidden code can get past it. Leave `AllowRisky` off.

#### Custom Search (Gen 2 and Gen 3)

A separate tab that shows results from your own source. The window method is `CreateCustomSearch(options)`; it returns a handle with `:Search(query)` and `:Clear()`.

| Option | What it does |
|---|---|
| `Name` | tab name |
| `Icon` | tab icon |
| `Placeholder` | text in the input |
| `ButtonText` | search button text |
| `Provider` | `"ScriptBlox"` |
| `Search` | your function `query -> list` |
| `OnSelect` | called when a result is tapped |
| `Max` | result limit (ScriptBlox: up to 20) |

With `Provider = "ScriptBlox"` and no `OnSelect`, tapping a result copies the script to the clipboard. It is not run.

#### All commands

##### Setup and window

| Command | What it does |
|---|---|
| `BollUI:Ignite()` | turns the library on |
| `BollUI:CreateWindow(options)` | creates the menu |
| `BollUI:Initialize(options)` | opens the default window |
| `BollUI:GetVersion()` | version |
| `BollUI:Swallow(source, options)` | runs a script made for another UI library |
| `Window:CreateCustomSearch(options)` | own search tab |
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

##### Lock

| Command | What it does |
|---|---|
| `Window:Lock(reason)` | fixes the menu and the Boll button |
| `Window:Unlock()` | allows moving them |
| `Window:IsLocked()` | true or false |
| `Window:GetLockState()` | lock details |
| `Window:LockMenu(reason)` | same as Lock |
| `Window:UnlockMenu()` | same as Unlock |

##### Tabs and sections

| Command | What it does |
|---|---|
| `Window:CreateTab(name, icon, {Premium})` | new tab, icon and premium are optional |
| `Window:GetTab(name)` | finds a tab |
| `Window:SelectTab(name)` | opens a tab |
| `Window:RemoveTab(name)` | removes a tab (built-in ones stay) |
| `Tab:CreateSection(name, side)` | new section |

##### Elements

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
| `Section:CreateColorPicker({Id, Name, Default, Callback})` | color: Hue, Saturation, Brightness sliders |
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

##### Themes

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

##### Animations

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

##### Saving and profiles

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

##### Dialogs and commands

| Command | What it does |
|---|---|
| `Window:Confirm(options)` | confirmation window |
| `Window:CreateConfirmDialog(section, options)` | confirmation in a section |
| `Window:RegisterCommand(name, callback, description)` | your command |
| `Window:OpenCommandPalette()` | command list |
| `BollUI:CreateConfirmDialog(window, options)` | dialog for a window |

##### Keys

| Command | What it does |
|---|---|
| `BollUI:CreateKeySystem(settings)` | shows the key window, returns true/false |
| `BollUI:MakeUserKey(userId, secret)` | personal key |

##### Events and diagnostics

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

#### Player avatars in a dropdown: `AllowAvatars`

The command lets a `CreateDropdown` list show an avatar next to each nickname. Until you call it, the list looks and works as usual. It works in the current `Boll_UI_Gen3_v7.22.lua`.

```lua
dropdown:AllowAvatars()       -- on
dropdown:AllowAvatars(false)  -- off
```

Or right at creation:

```lua
local dropdown = Section:CreateDropdown({
    Name = "Player",
    Options = {"nick1", "nick2"},
    Avatars = true,
})
```

**Full example: the list of players on the server.** `Section` is a section made with `Tab:CreateSection(...)`.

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

local picker = Section:CreateDropdown({
    Name = "Player",
    Options = getNicks(),
    Default = "none",
    Callback = function(nick)
        selectedNick = nick
        print(nick)
    end,
})

picker:AllowAvatars()

-- refresh when someone joins or leaves
Players.PlayerAdded:Connect(function()
    picker:Refresh(getNicks())
end)

Players.PlayerRemoving:Connect(function(player)
    if selectedNick == player.Name then
        selectedNick = nil
        picker:Set("none")
    end
    picker:Refresh(getNicks(player))
end)
```

| In `Options` | Result |
|---|---|
| Nickname (`player.Name`) | player's avatar |
| `DisplayName` | avatar, if only one player has that name |
| `Name (@nick)` | avatar by nickname |
| Plain text such as `All` | circle with the first letter |

Nicknames are the safest choice: they never repeat. If your list has its own captions, give the library a `UserId`; when the function returns `nil`, the normal nickname search is used.

```lua
dropdown:AllowAvatars(true, {
    GetUserId = function(item)
        local ids = { ["My friend"] = 1 } -- caption = UserId
        return ids[item]
    end,
})
```

- `AllowAvatars` exists only on `CreateDropdown`, not on `CreateMultiDropdown`.
- Send a new list with `dropdown:Refresh(list)`.
- The selected player is shown as an avatar to the left of the list button.

---

### Boll UI Gen 2 v0.91

A small, beginner-friendly edition in the same pixel style. It has fewer functions than Gen 3, and **this part applies only to Gen 2**.

#### Tutorial: your first Gen 2 hub

**Step 1. Load the library and create a window.**

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/BollUI_Gen2_v0.91.lua"))()
BollUI:Ignite()

local window = BollUI:CreateWindow({ Name = "My Hub" })
```

**Step 2. Add a tab and a section.**

```lua
local tab = window:CreateTab("Visuals", "eye")
local section = tab:CreateSection("Main")
```

**Step 3. A button and a toggle.**

```lua
section:CreateButton({ Name = "Hello", Callback = function()
    BollUI:Notify("My Hub", "It works!", 3)
end })

section:CreateToggle({ Id = "MyToggle", Name = "Enabled", Default = false,
    Callback = function(on) print(on) end })
```

**Step 4. Pick a color for ESP.** The Gen 2 picker passes `color` and `alpha` (1 = solid).

```lua
local highlight = Instance.new("Highlight")
highlight.Parent = game:GetService("Players").LocalPlayer.Character

section:CreateColorPicker({
    Id = "EspColor",
    Name = "ESP color",
    Default = Color3.fromRGB(80, 230, 90),
    Alpha = 0.5,
    Callback = function(color, alpha)
        highlight.FillColor = color
        highlight.FillTransparency = 1 - alpha
    end,
})
```

**Step 5. A slider and a dropdown.**

```lua
section:CreateSlider({ Id = "EspFill", Name = "Transparency %", Min = 0, Max = 100, Default = 50,
    Callback = function(value) highlight.FillTransparency = value / 100 end })

section:CreateDropdown({ Id = "MyList", Name = "Selected", Options = { "Sword", "Shield", "Potion" },
    Callback = function(item) print(item) end })
```

**Step 6. Progress and status.**

```lua
local bar = section:CreateProgressBar({ Name = "Loading", Min = 0, Max = 100 })
local card = section:CreateStatusCard({ Title = "Status" })
bar:Set(100)
card:SetStatus("Ready", Color3.fromRGB(110, 224, 104))
```

**Step 7. Your own search tab.**

```lua
window:CreateCustomSearch({
    Name = "Item search",
    Placeholder = "Type a name...",
    Search = function(query)
        local found = {}
        for _, name in ipairs({ "Sword", "Shield", "Potion" }) do
            if string.find(string.lower(name), string.lower(query), 1, true) then
                table.insert(found, { Title = name })
            end
        end
        return found
    end,
    OnSelect = function(item) print(item.Title) end,
})
```

**Step 8. Load saved settings.** Put this line at the end of the script, after all elements. Skip it if the player should press the button in Settings.

```lua
window:LoadConfig()
```

**Step 9. The whole hub in one script.**

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/BollUI_Gen2_v0.91.lua"))()
BollUI:Ignite()

local window = BollUI:CreateWindow({ Name = "My Hub" })
local section = window:CreateTab("Visuals", "eye"):CreateSection("Main", "Full")

local highlight = Instance.new("Highlight")
highlight.Parent = game:GetService("Players").LocalPlayer.Character

section:CreateButton({ Name = "Hello", Callback = function()
    BollUI:Notify("My Hub", "It works!", 3)
end })
section:CreateToggle({ Id = "MyToggle", Name = "Show highlight", Default = true,
    Callback = function(on) highlight.Enabled = on end })
section:CreateColorPicker({ Id = "EspColor", Name = "ESP color", Alpha = 0.5,
    Callback = function(color, alpha)
        highlight.FillColor = color
        highlight.FillTransparency = 1 - alpha
    end })

window:CreateCustomSearch({
    Name = "Item search",
    Placeholder = "Type a name...",
    Search = function(query)
        local found = {}
        for _, name in ipairs({ "Sword", "Shield", "Potion" }) do
            if string.find(string.lower(name), string.lower(query), 1, true) then
                table.insert(found, { Title = name })
            end
        end
        return found
    end,
    OnSelect = function(item) print(item.Title) end,
})

window:LoadConfig()
```


#### Window options

| Option | What it does |
|---|---|
| `Name / Title, Subtitle` | name and subtitle |
| `Theme` | `Terra`, `Midnight`, `Crimson` |
| `Language` | `"ru"` (default) or `"en"` |
| `Premium` | `{ Link, Unlocked }` |
| `KeySystem, KeySettings` | key system |
| `Splash, SplashDuration, SplashColor, SplashShade` | signature loading animation (on by default, `Splash = false` turns it off); colors: `red`, `green`, `yellow`, `purple` |

#### Elements

| Command | Notes |
|---|---|
| `CreateButton({Name, Callback})` | `:SetText(text)` |
| `CreateToggle({Name, Default, Callback})` | `:Set(bool)`, `:Get()` |
| `CreateSlider({Name, Min, Max, Default, Callback})` | `:Set(n)`, `:Get()` |
| `CreateStepper({Name, Min, Max, Step, Default, Callback})` | plus and minus |
| `CreateDropdown({Name, Options, Default, Callback})` | `:Set`, `:Get`, `:Refresh(list)`, `:AllowAvatars()` |
| `CreateMultiDropdown({Name, Options, Default, Callback})` | callback gets a list |
| `CreateTextbox({Name, Placeholder, Default, Callback})` | `Callback(text, enter)` |
| `CreateKeybind({Name, Default, Callback})` | `Callback(key)` |
| `CreateColorPicker({Name, Default, Alpha, Callback})` | `Callback(color, alpha)`; `:Get()`, `:Set(color, alpha)` |
| `CreateProgressBar({Name, Min, Max, Default, Color})` | `:Set(n)`, `:Get()` |
| `CreateStatusCard({Title, Description, Color})` | `:SetStatus(text, color)`, `:SetTitle(text)` |
| `CreateLabel({Text})` | `:Set(text)` |
| `CreateParagraph({Content})` | `:Set(text)` |
| `CreateDivider()` | divider |

All commands are called on a section: `section:CreateButton(...)`. `Set` changes the value without calling `Callback`.

Avatars in Gen 2 are found by **nickname** only. For your own captions pass `GetUserId = function(item) ... end` to `CreateDropdown`.

#### Window and tabs

| Command | What it does |
|---|---|
| `window:CreateTab(name, icon, {Premium = true})` | new tab |
| `tab:CreateSection(name, side)` | `"Left"`, `"Right"`, `"Full"` |
| `window:GetTab(name)` / `window:SelectTab(name)` | find / open |
| `window:RemoveTab(name)` | `Main` and `Settings` stay |
| `window:Lock()` / `window:Unlock()` / `window:IsLocked()` | the menu is movable by default |
| `window:SetScale(1.2)` | 0.7–1.4 |
| `window:Center()` | back to the center |
| `window:SetHotkey(Enum.KeyCode.RightShift)` | show key, `RightControl` by default |
| `window:SetVisible(false)` | hide; the `Boll` button brings it back |
| `window:Destroy()` / `BollUI:Destroy()` | close for good |

`Main` is created automatically. The gear in the header opens `Settings`: size, lock, theme, language, save and load. Icons: `dashboard`, `terminal`, `eye`, `robot`, `coins`, `gear`, `search`, `chevron`, or an image ID as a string.

#### Themes and colors

```lua
BollUI:SetTheme("Midnight")
BollUI:SetColor("Accent", Color3.fromRGB(0, 170, 120))

BollUI:RegisterTheme("Forest", { Background = Color3.fromRGB(20, 40, 28) })
BollUI:SetTheme("Forest")
```

Color keys: `Background`, `Panel`, `Panel2`, `Stroke`, `Text`, `Muted`, `Accent`, `Accent2`, `Good`, `Bad`. Missing keys in your theme come from Terra. Register a theme **before** `CreateWindow` to see it in the Settings list. `BollUI:GetThemes()` returns the names.

#### Saving

`window:SaveConfig()` and `window:LoadConfig()` use `BollConfig_<window name>.json`. Saved: toggles, sliders, steppers, lists, text fields, keybinds and colors. Loading runs the callbacks (a keybind is only assigned). Give elements a unique `Id` if names repeat. Your executor must support `writefile` and `readfile`.

#### Language

```lua
window:SetLanguage("en")
window:SetLanguage({ ["Speed"] = "Скорость" })  -- your own words
```

The built-in texts are translated automatically. Your own names need your own table; it works for tabs, sections, buttons, toggles, sliders, steppers, lists, keybinds, color pickers and progress bars.

#### Premium

```lua
window:SetPremium({ Link = "https://example.com/buy" })
section:CreateSlider({ Name = "Paid slider", Premium = true })
local vip = window:CreateTab("VIP", "coins", { Premium = true })

window:SetPremium({ Unlocked = true }) -- only in the script for buyers
```

Anyone who can edit the script can remove the lock, so keep paid code out of the free script.

#### Key system

```lua
local window = BollUI:CreateWindow({
    Name = "My Hub",
    KeySystem = true,
    KeySettings = {
        Key = {"MY-KEY"},
        KeyLink = "https://example.com/getkey",
        SaveKey = true,
        MaxAttempts = 5,
    },
})
if not window then return end
```

`KeySettings`: `Title`, `Subtitle`, `Note`, `Key`, `UserKeys`, `Secret`, `Validate`, `SaveKey`, `FileName`, `KeyLink`, `MaxAttempts` (same meaning as in Gen 3; there is no `Theme`). `BollUI:MakeUserKey(userId, secret)` makes a personal key, `BollUI:CreateKeySystem(settings)` shows only the key window. The check runs on the player's side and can be bypassed.

#### Not in Gen 2

Picture loading style, built-in Credits / Search / Notifications tabs, profiles, confirmation windows, search and collapsible blocks, button / radio / segmented groups, player spectator, particles, RPG mode, easter egg, events and diagnostics. A script that calls them needs Gen 3.

---

### Useful links

- [Boll UI on GitHub](https://github.com/Diw-grif/Boll-UI)
- [Luau в документации Roblox](https://create.roblox.com/docs/en-us/luau) — the scripting language
- [Luau: Getting Started](https://luau.org/getting-started)
- [Lua 5.1 Reference Manual](https://www.lua.org/manual/5.1/) — Luau is based on it
- [Color3](https://create.roblox.com/docs/reference/engine/datatypes/Color3) — colors
- [Highlight](https://create.roblox.com/docs/reference/engine/classes/Highlight) — highlighting objects

#### Tutorials

- [Coding fundamentals](https://create.roblox.com/docs/tutorials/fundamentals/coding-1/coding-fundamentals) — official beginner lessons
- [Users and players](https://create.roblox.com/docs/players) — players and characters, useful for player pickers
- [Players](https://create.roblox.com/docs/reference/engine/classes/Players) — the player list service
- [Scripting Basics](https://devforum.roblox.com/t/scripting-basics-beginner-guide-to-lua-and-roblox/359838) — community guide, unofficial
- [How to start scripting](https://devforum.roblox.com/t/how-to-start-scripting/1054322) — variables, tables, functions, events; community, unofficial
- [Lua Scripting Starter Guide](https://devforum.roblox.com/t/lua-scripting-starter-guide/394618) — community, unofficial
- [How to highlight parts, models, players](https://devforum.roblox.com/t/how-to-highlight-parts-models-players-more/2310607) — Highlight tutorial, unofficial

The Roblox and Luau pages are in English.

## Русский

Новое в Gen 3 7.22: `Swallow` — запускает скрипты на 11 UI-библиотеках в оформлении Boll UI.

Появилось в 7.21: ползунки в стиле Terra, премиум-замок, четыре новые иконки, объединение вкладок, аватарки в списках, Custom Search.

Это две отдельные библиотеки. Выбери одну и пользуйся только её частью.

| | Gen 3 v7.22 | Gen 2 v0.91 |
|---|---|---|
| Кому | большие хабы | новичкам и маленьким хабам |
| Выбор цвета | Hue, Saturation, Brightness | R, G, B, Alpha, HEX |
| Конфиг хранит | переключатели и ползунки | почти все значения |
| Кей-система | есть | есть |

### Boll UI Gen 3 v7.22

#### Быстрый старт

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.22.lua"))()
BollUI:Ignite()

local Window = BollUI:CreateWindow({ Name = "Мой хаб" })
```

#### Пример

Готовый шаблон для тех, кто не разбирается или кому лень писать самому. Он не обязателен.

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.22.lua"))()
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

#### Туториал: первый хаб на Gen 3

**Шаг 1. Загрузи библиотеку.**

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.22.lua"))()
BollUI:Ignite()
```

**Шаг 2. Создай окно.**

```lua
local Window = BollUI:CreateWindow({ Name = "My Hub", Theme = "Terra" })
```

**Шаг 3. Добавь вкладку и две секции.** Второй аргумент `CreateSection`: `"Left"`, `"Right"` или `"Full"`.

```lua
local Tab = Window:CreateTab("Visuals", "eye")
local Colors = Tab:CreateSection("Цвета", "Left")
local Info = Tab:CreateSection("Информация", "Right")
```

**Шаг 4. Подсвети персонажа любым цветом.** Выбор цвета в Gen 3 передаёт одно значение, `color`.

```lua
local Players = game:GetService("Players")
local highlight = Instance.new("Highlight")
highlight.Parent = Players.LocalPlayer.Character

Colors:CreateColorPicker({
    Name = "ESP",
    Default = Color3.fromRGB(255, 60, 60),
    Callback = function(color)
        highlight.FillColor = color
    end,
})
```

**Шаг 5. Покажи прогресс и статус.**

```lua
local bar = Info:CreateProgressBar({ Name = "Загрузка", Min = 0, Max = 100 })
local card = Info:CreateStatusCard({ Title = "Статус", Description = "Запуск" })

for i = 0, 100, 20 do
    bar:Set(i)
    task.wait(0.2)
end
card:SetStatus("Готово", Color3.fromRGB(110, 224, 104))
```

**Шаг 6. Спроси перед опасным действием.**

```lua
Info:CreateButton({ Name = "Сброс", Callback = function()
    Window:Confirm({
        Title = "Сброс",
        Message = "Точно?",
        ConfirmText = "Да",
        CancelText = "Нет",
        OnConfirm = function() bar:Set(0) end,
    })
end })
```

**Шаг 7. Сохрани настройки.**

```lua
Info:CreateButton({ Name = "Сохранить", Callback = function() Window:SaveConfig() end })
Info:CreateButton({ Name = "Загрузить", Callback = function() Window:LoadConfig() end })
```

> В Gen 3 `SaveConfig` сохраняет **переключатели и ползунки** (включая три ползунка выбора цвета) в файл `BollUI_config.json`. Для списков и полей ввода используй профили и `Id`.

**Шаг 8. Переключатель и ползунок для подсветки.** `highlight` взят из шага 4.

```lua
Colors:CreateToggle({ Id = "ShowEsp", Name = "Показывать подсветку", Default = true,
    Callback = function(on) highlight.Enabled = on end })
Colors:CreateSlider({ Id = "EspFill", Name = "Прозрачность %", Min = 0, Max = 100, Default = 50,
    Callback = function(value) highlight.FillTransparency = value / 100 end })
```

**Шаг 9. Список, который меняет тему.**

```lua
Info:CreateDropdown({ Id = "MyTheme", Name = "Тема", Options = BollUI:GetThemes(), Default = "Terra",
    Callback = function(name) BollUI:SetTheme(name) end })
```

**Шаг 10. Своя вкладка поиска.** `Search` получает текст и возвращает список.

```lua
Window:CreateCustomSearch({
    Name = "Поиск предметов",
    Placeholder = "Введи название...",
    Search = function(query)
        local found = {}
        for _, name in ipairs({ "Меч", "Щит", "Зелье" }) do
            if string.find(string.lower(name), string.lower(query), 1, true) then
                table.insert(found, { Title = name })
            end
        end
        return found
    end,
    OnSelect = function(item) print(item.Title) end,
})
```

**Шаг 11. Закрой платный элемент замком.** Подробнее в разделе про премиум ниже.

```lua
Window:SetPremium({ Link = "https://example.com/buy" })
Info:CreateSlider({ Name = "Платный ползунок", Premium = true })
```

**Шаг 12. Весь хаб одним скриптом.**

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/Boll_UI_Gen3_v7.22.lua"))()
BollUI:Ignite()

local Window = BollUI:CreateWindow({ Name = "My Hub", Theme = "Terra" })
local Tab = Window:CreateTab("Визуал", "eye")
local Colors = Tab:CreateSection("Основное", "Left")
local Info = Tab:CreateSection("Info", "Right")

local highlight = Instance.new("Highlight")
highlight.Parent = game:GetService("Players").LocalPlayer.Character

Colors:CreateColorPicker({ Name = "ESP", Default = Color3.fromRGB(255, 60, 60),
    Callback = function(color) highlight.FillColor = color end })
Colors:CreateToggle({ Id = "ShowEsp", Name = "Показывать подсветку", Default = true,
    Callback = function(on) highlight.Enabled = on end })
Colors:CreateSlider({ Id = "EspFill", Name = "Прозрачность %", Min = 0, Max = 100, Default = 50,
    Callback = function(value) highlight.FillTransparency = value / 100 end })

Info:CreateDropdown({ Id = "MyTheme", Name = "Тема", Options = BollUI:GetThemes(), Default = "Terra",
    Callback = function(name) BollUI:SetTheme(name) end })
Info:CreateButton({ Name = "Сохранить", Callback = function() Window:SaveConfig() end })
Info:CreateButton({ Name = "Загрузить", Callback = function() Window:LoadConfig() end })

Window:CreateCustomSearch({
    Name = "Поиск предметов",
    Placeholder = "Введи название...",
    Search = function(query)
        local found = {}
        for _, name in ipairs({ "Меч", "Щит", "Зелье" }) do
            if string.find(string.lower(name), string.lower(query), 1, true) then
                table.insert(found, { Title = name })
            end
        end
        return found
    end,
    OnSelect = function(item) print(item.Title) end,
})
```


#### Блокировка (Lock)

Меню и кнопку Boll **можно двигать сразу**. Закрепить их можно командой ниже или переключателем «Закрепить меню» (Lock menu) в настройках.

```lua
Window:Lock()              -- закрепить
Window:Unlock()            -- снова можно двигать
print(Window:IsLocked())   -- true / false
```

#### Премиум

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

#### Иконки вкладок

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
| `filter` | фильтры |
| `shield` | защита, анти |
| `home` | дом, база |
| `player` | игрок, персонаж |
| `teleport` | телепорт |
| `world` | мир, сервер |
| `heart` | здоровье, избранное |
| `bolt` | скорость, движение |
| `fire` | троллинг |
| `car` | транспорт |
| `key` | ключи |
| `folder` | файлы |
| `flag` | квесты |
| `gift` | награды |
| `music` | музыка, звук |
| `info` | информация |
| `trophy` | победы, рейтинг |

#### Объединение вкладок

Вкладки с одинаковой иконкой собираются в **одну кнопку**. Внутри есть текстовые подвкладки и фиолетовая полоса-рамка. Например, «Эмоции», «Анимации» и «Танцы» станут одной кнопкой. Встроенные вкладки не объединяются.

#### Настройки окна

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

#### Кей-система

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

#### Удаление вкладок

```lua
Window:RemoveMain()                        -- убирает Main
Window:RemoveTabs({ "Main", "Search" })    -- убирает несколько вкладок по названиям

BollUI:Swallow("ССЫЛКА_НА_ТВОЙ_СКРИПТ", { "Main", "Combat" })  -- убрать вкладки при переносе
```

Регистр букв не важен. `Settings` и `Notifications` остаются. В `Swallow` вкладки удаляются после запуска скрипта, поэтому функции, включённые по умолчанию, всё равно сработают.

#### Swallow: скрипты на других UI-библиотеках (новое в 7.22, бета)

**Туториал**

1. Загрузи Boll UI Gen 3 (см. «Быстрый старт»).
2. Вместо `ССЫЛКА_НА_ТВОЙ_СКРИПТ` вставь ссылку на свой скрипт на поддерживаемой библиотеке (или его код).
3. Сначала запусти с `DryRun = true` и посмотри `report.Error`.
4. Если ошибки нет, запускай без `DryRun`.

`BollUI:Swallow(source, options)` берёт скрипт (код строкой или ссылку), написанный под поддерживаемую библиотеку, и запускает его с окном Boll UI.

```lua
local report = BollUI:Swallow("ССЫЛКА_НА_ТВОЙ_СКРИПТ", { DryRun = true })  -- только проверка
print(report.Ok, report.Library, report.Error)

BollUI:Swallow("ССЫЛКА_НА_ТВОЙ_СКРИПТ")  -- запуск
```

| Параметр | Что делает |
|---|---|
| `DryRun` (бета) | разбирает скрипт и не запускает |
| `AllowRisky` (бета) | запускает, даже если найден подозрительный текст |
| `OnStage` (бета) | `function(номер, название)` для пяти этапов |

| В `report` | Значение |
|---|---|
| `Ok, Error` (бета) | итог и причина ошибки |
| `Stage` (бета) | до какого этапа дошли, 1–5 |
| `Library` (бета) | какую библиотеку нашёл |
| `Translated` (бета) | сколько элементов переведено |
| `Missing` (бета) | вызовы без перевода |
| `Warnings` (бета) | предупреждения |
| `Window` (бета) | созданное окно |

**Бета-поддержка (11):** Rayfield, ArrayField, Orion, Fluent, Linoria, Obsidian, Kavo, WindUI, Venyx, Mercury, Wizard.

Ограничения: в ссылке на библиотеку должно быть её название, а загружаться она должна через `game:HttpGet`. Конфиги, менеджеры тем и сохранений и диалоги не переносятся. Не поддерживаются клавиши мыши, удержание клавиши и обновление списков с несколькими выборами. Смотри `report.Missing` и `report.Warnings`. Переходники проверены на имитации, не в Roblox.

**Запускай только скрипты, которым доверяешь.** Проверка ищет лишь несколько строк (вебхуки Discord, API Telegram, cookie), и скрытый код может её обойти. Не включай `AllowRisky`.

#### Custom Search (Gen 2 и Gen 3)

Отдельная вкладка с результатами из твоего источника. Метод окна — `CreateCustomSearch(options)`; он возвращает объект с `:Search(query)` и `:Clear()`.

| Параметр | Что делает |
|---|---|
| `Name` | название вкладки |
| `Icon` | иконка вкладки |
| `Placeholder` | текст в поле ввода |
| `ButtonText` | текст кнопки поиска |
| `Provider` | `"ScriptBlox"` |
| `Search` | твоя функция `query -> список` |
| `OnSelect` | вызывается при нажатии на результат |
| `Max` | лимит результатов (ScriptBlox: до 20) |

С `Provider = "ScriptBlox"` и без `OnSelect` нажатие на результат копирует скрипт в буфер обмена. Он не запускается.

#### Все команды

##### Запуск и окно

| Команда | Что делает |
|---|---|
| `BollUI:Ignite()` | включает библиотеку |
| `BollUI:CreateWindow(options)` | создаёт меню |
| `BollUI:Initialize(options)` | открывает стандартное окно |
| `BollUI:GetVersion()` | версия |
| `BollUI:Swallow(source, options)` | запускает скрипт на другой UI-библиотеке |
| `Window:CreateCustomSearch(options)` | своя вкладка поиска |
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

##### Блокировка

| Команда | Что делает |
|---|---|
| `Window:Lock(reason)` | закрепляет меню и кнопку Boll |
| `Window:Unlock()` | разрешает их двигать |
| `Window:IsLocked()` | true или false |
| `Window:GetLockState()` | подробности блокировки |
| `Window:LockMenu(reason)` | то же, что Lock |
| `Window:UnlockMenu()` | то же, что Unlock |

##### Вкладки и секции

| Команда | Что делает |
|---|---|
| `Window:CreateTab(name, icon, {Premium})` | новая вкладка, значок и премиум по желанию |
| `Window:GetTab(name)` | находит вкладку |
| `Window:SelectTab(name)` | открывает вкладку |
| `Window:RemoveTab(name)` | удаляет вкладку (встроенные остаются) |
| `Tab:CreateSection(name, side)` | новая секция |

##### Элементы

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
| `Section:CreateColorPicker({Id, Name, Default, Callback})` | цвет: ползунки Hue, Saturation, Brightness |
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

##### Темы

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

##### Анимации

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

##### Сохранение и профили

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

##### Диалоги и команды

| Команда | Что делает |
|---|---|
| `Window:Confirm(options)` | окно подтверждения |
| `Window:CreateConfirmDialog(section, options)` | подтверждение в секции |
| `Window:RegisterCommand(name, callback, description)` | своя команда |
| `Window:OpenCommandPalette()` | список команд |
| `BollUI:CreateConfirmDialog(window, options)` | диалог для окна |

##### Ключи

| Команда | Что делает |
|---|---|
| `BollUI:CreateKeySystem(settings)` | показывает окно ключа, возвращает true/false |
| `BollUI:MakeUserKey(userId, secret)` | личный ключ |

##### События и диагностика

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

#### Аватарки в выборе игрока: `AllowAvatars`

Команда разрешает списку `CreateDropdown` показывать аватарку рядом с каждым ником. Пока она не вызвана, список выглядит и работает как обычно. Работает в текущем `Boll_UI_Gen3_v7.22.lua`.

```lua
dropdown:AllowAvatars()       -- включить
dropdown:AllowAvatars(false)  -- выключить
```

Или сразу при создании:

```lua
local dropdown = Section:CreateDropdown({
    Name = "Игрок",
    Options = {"nick1", "nick2"},
    Avatars = true,
})
```

**Полный пример: список игроков сервера.** `Section` — это секция, созданная через `Tab:CreateSection(...)`.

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

local picker = Section:CreateDropdown({
    Name = "Игрок",
    Options = getNicks(),
    Default = "не выбран",
    Callback = function(nick)
        selectedNick = nick
        print(nick)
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

| Что лежит в `Options` | Результат |
|---|---|
| Ник (`player.Name`) | аватарка игрока |
| `DisplayName` | аватарка, если такое имя на сервере только у одного |
| `Имя (@ник)` | аватарка по нику |
| Обычный текст, например `Все` | кружок с первой буквой |

Надёжнее всего класть в список ники: они не повторяются. Если подписи свои, подскажи библиотеке `UserId`; когда функция вернула `nil`, работает обычный поиск по нику.

```lua
dropdown:AllowAvatars(true, {
    GetUserId = function(item)
        local ids = { ["Мой друг"] = 1 } -- подпись = UserId
        return ids[item]
    end,
})
```

- `AllowAvatars` есть только у `CreateDropdown`, у `CreateMultiDropdown` её нет.
- Новый состав списка передавай через `dropdown:Refresh(список)`.
- Выбранный игрок показывается аватаркой слева от кнопки списка.

---

### Boll UI Gen 2 v0.91

Маленькая версия для новичков в том же пиксельном стиле. Функций меньше, чем в Gen 3, и **эта часть относится только к Gen 2**.

#### Туториал: первый хаб на Gen 2

**Шаг 1. Загрузи библиотеку и создай окно.**

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/BollUI_Gen2_v0.91.lua"))()
BollUI:Ignite()

local window = BollUI:CreateWindow({ Name = "My Hub" })
```

**Шаг 2. Добавь вкладку и секцию.**

```lua
local tab = window:CreateTab("Visuals", "eye")
local section = tab:CreateSection("Основное")
```

**Шаг 3. Кнопка и переключатель.**

```lua
section:CreateButton({ Name = "Привет", Callback = function()
    BollUI:Notify("My Hub", "Работает!", 3)
end })

section:CreateToggle({ Id = "MyToggle", Name = "Включено", Default = false,
    Callback = function(on) print(on) end })
```

**Шаг 4. Выбери цвет для ESP.** Выбор цвета в Gen 2 передаёт `color` и `alpha` (1 = непрозрачный).

```lua
local highlight = Instance.new("Highlight")
highlight.Parent = game:GetService("Players").LocalPlayer.Character

section:CreateColorPicker({
    Id = "EspColor",
    Name = "Цвет ESP",
    Default = Color3.fromRGB(80, 230, 90),
    Alpha = 0.5,
    Callback = function(color, alpha)
        highlight.FillColor = color
        highlight.FillTransparency = 1 - alpha
    end,
})
```

**Шаг 5. Ползунок и список.**

```lua
section:CreateSlider({ Id = "EspFill", Name = "Прозрачность %", Min = 0, Max = 100, Default = 50,
    Callback = function(value) highlight.FillTransparency = value / 100 end })

section:CreateDropdown({ Id = "MyList", Name = "Выбрано", Options = { "Меч", "Щит", "Зелье" },
    Callback = function(item) print(item) end })
```

**Шаг 6. Прогресс и статус.**

```lua
local bar = section:CreateProgressBar({ Name = "Загрузка", Min = 0, Max = 100 })
local card = section:CreateStatusCard({ Title = "Статус" })
bar:Set(100)
card:SetStatus("Готово", Color3.fromRGB(110, 224, 104))
```

**Шаг 7. Своя вкладка поиска.**

```lua
window:CreateCustomSearch({
    Name = "Поиск предметов",
    Placeholder = "Введи название...",
    Search = function(query)
        local found = {}
        for _, name in ipairs({ "Меч", "Щит", "Зелье" }) do
            if string.find(string.lower(name), string.lower(query), 1, true) then
                table.insert(found, { Title = name })
            end
        end
        return found
    end,
    OnSelect = function(item) print(item.Title) end,
})
```

**Шаг 8. Загрузи сохранённые настройки.** Поставь строку в конец скрипта, после всех элементов. Можно не ставить, тогда игрок нажмёт кнопку в настройках.

```lua
window:LoadConfig()
```

**Шаг 9. Весь хаб одним скриптом.**

```lua
local BollUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Diw-grif/Boll-UI/refs/heads/main/BollUI_Gen2_v0.91.lua"))()
BollUI:Ignite()

local window = BollUI:CreateWindow({ Name = "My Hub" })
local section = window:CreateTab("Визуал", "eye"):CreateSection("Основное", "Full")

local highlight = Instance.new("Highlight")
highlight.Parent = game:GetService("Players").LocalPlayer.Character

section:CreateButton({ Name = "Привет", Callback = function()
    BollUI:Notify("My Hub", "Работает!", 3)
end })
section:CreateToggle({ Id = "MyToggle", Name = "Показывать подсветку", Default = true,
    Callback = function(on) highlight.Enabled = on end })
section:CreateColorPicker({ Id = "EspColor", Name = "Цвет ESP", Alpha = 0.5,
    Callback = function(color, alpha)
        highlight.FillColor = color
        highlight.FillTransparency = 1 - alpha
    end })

window:CreateCustomSearch({
    Name = "Поиск предметов",
    Placeholder = "Введи название...",
    Search = function(query)
        local found = {}
        for _, name in ipairs({ "Меч", "Щит", "Зелье" }) do
            if string.find(string.lower(name), string.lower(query), 1, true) then
                table.insert(found, { Title = name })
            end
        end
        return found
    end,
    OnSelect = function(item) print(item.Title) end,
})

window:LoadConfig()
```


#### Настройки окна

| Параметр | Что делает |
|---|---|
| `Name / Title, Subtitle` | название и подзаголовок |
| `Theme` | `Terra`, `Midnight`, `Crimson` |
| `Language` | `"ru"` (по умолчанию) или `"en"` |
| `Premium` | `{ Link, Unlocked }` |
| `KeySystem, KeySettings` | кей-система |
| `Splash, SplashDuration, SplashColor, SplashShade` | фирменная анимация включения (включена по умолчанию, `Splash = false` выключает); цвета: `red`, `green`, `yellow`, `purple` |

#### Элементы

| Команда | Что важно |
|---|---|
| `CreateButton({Name, Callback})` | `:SetText(text)` |
| `CreateToggle({Name, Default, Callback})` | `:Set(bool)`, `:Get()` |
| `CreateSlider({Name, Min, Max, Default, Callback})` | `:Set(n)`, `:Get()` |
| `CreateStepper({Name, Min, Max, Step, Default, Callback})` | плюс и минус |
| `CreateDropdown({Name, Options, Default, Callback})` | `:Set`, `:Get`, `:Refresh(list)`, `:AllowAvatars()` |
| `CreateMultiDropdown({Name, Options, Default, Callback})` | в колбэк приходит список |
| `CreateTextbox({Name, Placeholder, Default, Callback})` | `Callback(text, enter)` |
| `CreateKeybind({Name, Default, Callback})` | `Callback(key)` |
| `CreateColorPicker({Name, Default, Alpha, Callback})` | `Callback(color, alpha)`; `:Get()`, `:Set(color, alpha)` |
| `CreateProgressBar({Name, Min, Max, Default, Color})` | `:Set(n)`, `:Get()` |
| `CreateStatusCard({Title, Description, Color})` | `:SetStatus(text, color)`, `:SetTitle(text)` |
| `CreateLabel({Text})` | `:Set(text)` |
| `CreateParagraph({Content})` | `:Set(text)` |
| `CreateDivider()` | разделитель |

Все команды вызываются у секции: `section:CreateButton(...)`. `Set` меняет значение и не вызывает `Callback`.

Аватарки в Gen 2 находятся только по **нику**. Для своих подписей передай `GetUserId = function(item) ... end` в `CreateDropdown`.

#### Окно и вкладки

| Команда | Что делает |
|---|---|
| `window:CreateTab(name, icon, {Premium = true})` | новая вкладка |
| `tab:CreateSection(name, side)` | `"Left"`, `"Right"`, `"Full"` |
| `window:GetTab(name)` / `window:SelectTab(name)` | найти / открыть |
| `window:RemoveTab(name)` | `Main` и `Settings` остаются |
| `window:Lock()` / `window:Unlock()` / `window:IsLocked()` | по умолчанию меню можно двигать |
| `window:SetScale(1.2)` | 0.7–1.4 |
| `window:Center()` | вернуть в центр |
| `window:SetHotkey(Enum.KeyCode.RightShift)` | клавиша показа, сначала `RightControl` |
| `window:SetVisible(false)` | спрятать; вернуть кнопкой `Boll` |
| `window:Destroy()` / `BollUI:Destroy()` | закрыть совсем |

Вкладка `Main` создаётся сама. Шестерёнка в шапке открывает `Settings`: размер, закрепление, тема, язык, сохранение и загрузка. Значки: `dashboard`, `terminal`, `eye`, `robot`, `coins`, `gear`, `search`, `chevron` или ID картинки строкой.

#### Темы и цвета

```lua
BollUI:SetTheme("Midnight")
BollUI:SetColor("Accent", Color3.fromRGB(0, 170, 120))

BollUI:RegisterTheme("Forest", { Background = Color3.fromRGB(20, 40, 28) })
BollUI:SetTheme("Forest")
```

Ключи цветов: `Background`, `Panel`, `Panel2`, `Stroke`, `Text`, `Muted`, `Accent`, `Accent2`, `Good`, `Bad`. Чего нет в твоей теме, берётся из Terra. Регистрируй тему **до** `CreateWindow`, чтобы она была в списке настроек. Названия даёт `BollUI:GetThemes()`.

#### Сохранение

`window:SaveConfig()` и `window:LoadConfig()` работают с файлом `BollConfig_<название окна>.json`. Сохраняются переключатели, ползунки, степперы, списки, поля ввода, клавиши и цвета. Загрузка запускает колбэки (клавиша только назначается). Если названия повторяются, задай элементам разные `Id`. Инжектор должен поддерживать `writefile` и `readfile`.

#### Язык

```lua
window:SetLanguage("en")
window:SetLanguage({ ["Speed"] = "Скорость" })  -- свои слова
```

Встроенные тексты переводятся сами. Для своих названий нужна своя таблица; она действует на вкладки, секции, кнопки, переключатели, ползунки, степперы, списки, клавиши, выбор цвета и прогресс.

#### Premium

```lua
window:SetPremium({ Link = "https://example.com/buy" })
section:CreateSlider({ Name = "Платный ползунок", Premium = true })
local vip = window:CreateTab("VIP", "coins", { Premium = true })

window:SetPremium({ Unlocked = true }) -- только в скрипте для купивших
```

Замок может убрать любой, кто умеет менять скрипт, поэтому не клади платный код в бесплатный скрипт.

#### Кей-система

```lua
local window = BollUI:CreateWindow({
    Name = "My Hub",
    KeySystem = true,
    KeySettings = {
        Key = {"MY-KEY"},
        KeyLink = "https://example.com/getkey",
        SaveKey = true,
        MaxAttempts = 5,
    },
})
if not window then return end
```

`KeySettings`: `Title`, `Subtitle`, `Note`, `Key`, `UserKeys`, `Secret`, `Validate`, `SaveKey`, `FileName`, `KeyLink`, `MaxAttempts` (значение как в Gen 3; параметра `Theme` нет). `BollUI:MakeUserKey(userId, secret)` делает личный ключ, `BollUI:CreateKeySystem(settings)` показывает только окно ключа. Проверка идёт на стороне игрока, и её можно обойти.

#### Чего нет в Gen 2

Загрузка с картинкой, вкладки Credits / Search / Уведомления, профили, окна подтверждения, поиск и сворачиваемые блоки, группы кнопок / радио / сегменты, наблюдение за игроками, частицы, RPG-режим, пасхалка, события и диагностика. Скрипту с такими командами нужна Gen 3.

---

### Полезные ссылки

- [Boll UI на GitHub](https://github.com/Diw-grif/Boll-UI)
- [Luau в документации Roblox](https://create.roblox.com/docs/en-us/luau) — язык скриптов
- [Luau: Getting Started](https://luau.org/getting-started)
- [Lua 5.1 Reference Manual](https://www.lua.org/manual/5.1/) — на нём основан Luau
- [Color3](https://create.roblox.com/docs/reference/engine/datatypes/Color3) — цвета
- [Highlight](https://create.roblox.com/docs/reference/engine/classes/Highlight) — подсветка объектов

#### Туториалы

- [Coding fundamentals](https://create.roblox.com/docs/tutorials/fundamentals/coding-1/coding-fundamentals) — официальные уроки для новичков
- [Users and players](https://create.roblox.com/docs/players) — игроки и персонажи, пригодится для выбора игрока
- [Players](https://create.roblox.com/docs/reference/engine/classes/Players) — сервис со списком игроков
- [Scripting Basics](https://devforum.roblox.com/t/scripting-basics-beginner-guide-to-lua-and-roblox/359838) — гайд от сообщества, неофициальный
- [How to start scripting](https://devforum.roblox.com/t/how-to-start-scripting/1054322) — переменные, таблицы, функции, события; неофициальный
- [Lua Scripting Starter Guide](https://devforum.roblox.com/t/lua-scripting-starter-guide/394618) — от сообщества, неофициальный
- [How to highlight parts, models, players](https://devforum.roblox.com/t/how-to-highlight-parts-models-players-more/2310607) — туториал по подсветке, неофициальный

Страницы Roblox и Luau на английском.
