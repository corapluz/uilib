# Nexo UI

A clean UI library for Roblox scripts. It has tabs, categories, the usual components, notifications, dialogs, themes and a config system.

## Contents

- [Getting started](#getting-started)
- [Window](#window)
- [Tabs](#tabs)
- [Categories](#categories)
- [Components](#components)
  - [Button](#button)
  - [Toggle](#toggle)
  - [Slider](#slider)
  - [Input](#input)
  - [Keybind](#keybind)
  - [Dropdown](#dropdown)
  - [Color Picker](#color-picker)
  - [Paragraph](#paragraph)
  - [Separator](#separator)
- [Notifications](#notifications)
- [Dialogs](#dialogs)
- [Icons](#icons)
- [Themes](#themes)
- [Flags and configs](#flags-and-configs)
- [Settings tab](#settings-tab)
- [Shortcuts and tips](#shortcuts-and-tips)
- [Full example](#full-example)

## Getting started

```lua
local URL = "https://raw.githubusercontent.com/corapluz/uilib/refs/heads/main/lib"
local Nexo = loadstring(game:HttpGet(URL))()

local window = Nexo.CreateWindow({ Title = "My Script" })
local tab = window:AddTab({ Title = "Main", Icon = "home" })
local category = tab:AddCategory({ Title = "Player", Icon = "user" })

category:AddButton({
    Title = "Say hi",
    Callback = function()
        print("hi!")
    end,
})
```

The structure is always **Window → Tab → Category → Components**.

## Window

```lua
local window = Nexo.CreateWindow({
    Title = "Example Title",
    Icon = "layers",
    Size = UDim2.fromOffset(720, 520),
    NavPosition = "Top",
    SaveLayout = true,
    ShowOpenButton = false,
    Theme = {
        Accent = Color3.fromRGB(94, 129, 244),
    },
})
```

| Option | Type | Default | What it does |
|---|---|---|---|
| `Title` | string | `"Nexo"` | Text in the top bar. Also used as the folder name for saved configs. |
| `Icon` | string / number | none | Logo next to the title. See [Icons](#icons). |
| `Size` | UDim2 | `760x520`-ish (`720, 520`) | Window size in offset pixels. |
| `NavPosition` | string | `"Top"` | Where the tab bar sits: `"Top"`, `"Bottom"`, `"Left"` or `"Right"`. |
| `SaveLayout` | boolean | `true` | Remembers window position, size and tab bar side between runs. |
| `ShowOpenButton` | boolean | auto | Shows a floating button to reopen the window after hiding it. On by default on touch-only devices. |
| `Theme` | table | default theme | Override any theme color. See [Themes](#themes). |

### Window methods

```lua
window:SetTitle("New title")
window:SetIcon("star")

window:Show()
window:Hide()
window:ToggleVisibility()
window:UnloadGui()                 -- removes everything

window:SelectTab(tab)              -- switch to a tab from code
window:FocusSearch()               -- focus the search box

window:SetNavPosition("Left")      -- "Top" | "Bottom" | "Left" | "Right"
print(window:GetNavPosition())     -- "Left"
window:SetNavCollapsed(true)       -- icon-only sidebar (Left/Right only)
print(window:IsNavCollapsed())     -- true

window:SetKeybindListVisible(true) -- small on-screen list of all keybinds
window:AttachTooltip(someGuiObject, "Tooltip text")
```

## Tabs

```lua
local mainTab = window:AddTab({ Title = "Main", Icon = "home" })

mainTab:SetTitle("Home")
mainTab:SetIcon("house")
```

The first tab you add is selected automatically.

## Categories

A category is a collapsible box inside a tab. Each tab has two columns.

```lua
local playerCat = mainTab:AddCategory({
    Title = "Player",
    Icon = "user",
    Side = "Left",      -- "Left" or "Right"
    Collapsed = false,  -- start collapsed
    Locked = false,     -- start locked (greyed out, not clickable)
})

playerCat:SetTitle("Local Player")
playerCat:SetIcon("user-round")
playerCat:SetVisible(false)
playerCat:SetCollapsed(true)
playerCat:SetLocked(true)
playerCat:Destroy()
```

## Components

Every component is added to a category and returns an object you can keep and use later.

Methods shared by almost all components:

```lua
component:SetTitle("New title")
component:SetDescription("New description")
component:SetVisible(false)
component:Destroy()
```

Components that hold a value also have `:Get()` and `:Set(value, silent)`. Pass `true` as the second argument to change the value **without** firing the callback.

Most components also accept `Tooltip = "text"`, shown when hovering.

### Button

```lua
local button = playerCat:AddButton({
    Title = "Reset Character",
    Description = "Kills your character",
    Icon = "skull",
    Tooltip = "Careful with this one",
    Confirm = true, -- needs a second click to run
    Callback = function()
        print("Button clicked")
    end,
})

button:SetIcon("heart")
```

With `Confirm = true` the first click changes the title to "Click again to confirm". If you don't click again within 2.5 seconds, it cancels.

### Toggle

```lua
local toggle = playerCat:AddToggle({
    Title = "Infinite Jump",
    Description = "Jump in the air",
    Default = false,
    Flag = "InfiniteJump",
    Callback = function(value)
        print("Infinite Jump:", value) -- true / false
    end,
})

toggle:Set(true)        -- fires the callback
toggle:Set(false, true) -- silent, no callback
print(toggle:Get())     -- false
```

`Default = true` only sets the starting state. It does not fire the callback.

**Groups.** Toggles with the same `Group` act like radio buttons. Turning one on turns the others off.

```lua
playerCat:AddToggle({
    Title = "Mode A",
    Group = "Modes",
    Callback = function(v) print("A:", v) end,
})

playerCat:AddToggle({
    Title = "Mode B",
    Group = "Modes",
    Callback = function(v) print("B:", v) end,
})
```

### Slider

```lua
local slider = playerCat:AddSlider({
    Title = "Walk Speed",
    Description = "How fast you walk",
    Min = 16,
    Max = 200,
    Default = 16,
    Increment = 1,
    Suffix = " sps",
    Flag = "WalkSpeed",
    Callback = function(value)
        print("Walk Speed:", value)
    end,
})

slider:Set(50)
print(slider:Get()) -- 50
```

| Option | Default | Notes |
|---|---|---|
| `Min` / `Max` | `0` / `100` | Range. |
| `Default` | `Min` | Starting value. Does not fire the callback. |
| `Increment` | `1` | Step size. Use `0.1`, `0.01` etc. for decimals. |
| `Suffix` | `""` | Text after the number, like `"%"`. |
| `Watch` | none | A function that returns a number. See below. |

You can click the number to type a value. Right-click the slider to reset it to its default.

**Watch.** If something else can change the real value (the game, another script), give the slider a function that returns it. The slider follows it without firing your callback.

```lua
playerCat:AddSlider({
    Title = "Walk Speed",
    Min = 16,
    Max = 200,
    Default = 16,
    Watch = function()
        local char = game.Players.LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        return hum and hum.WalkSpeed or 16
    end,
    Callback = function(value)
        print("Set speed to", value)
    end,
})
```

### Input

```lua
local input = playerCat:AddInput({
    Title = "Target Player",
    Description = "Type a username",
    Placeholder = "username",
    Default = "",
    ClearOnFocus = false,
    Flag = "TargetPlayer",
    Callback = function(text)
        print("Input:", text)
    end,
})

input:Set("Builderman")
print(input:Get()) -- "Builderman"
```

The callback fires when the text box loses focus (Enter or clicking away).

### Keybind

A keybind has three modes:

| Mode | Callback receives | Behavior |
|---|---|---|
| `"Press"` (default) | the `KeyCode` | Fires once every time the key is pressed. |
| `"Toggle"` | `true` / `false` | Each press flips the state. |
| `"Hold"` | `true` / `false` | `true` while held, `false` on release. |

```lua
-- Press
playerCat:AddKeybind({
    Title = "Dash",
    Default = Enum.KeyCode.Q,
    Callback = function(key)
        print("Dash pressed with", key.Name)
    end,
})

-- Toggle / Hold
local flyBind = playerCat:AddKeybind({
    Title = "Fly",
    Description = "Toggle flying",
    Default = Enum.KeyCode.F,
    Mode = "Toggle",
    Flag = "FlyKey",
    Callback = function(active)
        print("Fly active:", active)
    end,
    Pressed = function(key)
        print("Key down:", key.Name)
    end,
    Released = function(key)
        print("Key up:", key.Name)
    end,
    ChangedCallback = function(newKey)
        print("Rebound to:", newKey.Name)
    end,
    ModeChanged = function(mode)
        print("Mode is now:", mode)
    end,
})
```

In Toggle and Hold mode the user can click the small mode label to switch between the two. Set `ModeSwitch = false` to disable that.

```lua
flyBind:Set(Enum.KeyCode.G)  -- change the key
print(flyBind:Get())         -- Enum.KeyCode.G

flyBind:SetState(true)       -- turn it on from code (Toggle/Hold only)
print(flyBind:GetState())    -- true

flyBind:SetMode("Hold")      -- "Toggle" or "Hold"
print(flyBind:GetMode())     -- "Hold"
```

Rebinding in the UI: click the key chip, then press a key. `Esc` cancels and `Backspace` clears the bind. Keybinds don't fire while you're typing in chat or a text box.

### Dropdown

```lua
-- Single select
local dropdown = playerCat:AddDropdown({
    Title = "Team",
    Description = "Pick one",
    Values = { "Red", "Blue", "Green" },
    Default = "Red",
    Flag = "Team",
    Callback = function(selected)
        print("Selected:", selected) -- "Blue"
    end,
})

-- Multi select
local multi = playerCat:AddDropdown({
    Title = "Targets",
    Values = { "Players", "NPCs", "Bosses" },
    Default = { "Players" },
    Multi = true,
    Callback = function(list)
        print("Selected:", table.concat(list, ", "))
    end,
})
```

| Option | Default | Notes |
|---|---|---|
| `Values` | `{}` | List of options. |
| `Default` | none | A string, or a table of strings for multi. Does not fire the callback. |
| `Multi` | `false` | Allow more than one selection. |
| `Searchable` | `true` | Shows a search box inside the list. |

```lua
dropdown:Set("Green")
print(dropdown:Get())                    -- "Green"

multi:Set({ "NPCs", "Bosses" })
print(#multi:Get())                      -- 2

dropdown:SetValues({ "Yellow", "Pink" }) -- replace the options
```

`Get()` returns a string (or `nil`) for single select and a table for multi select.

### Color Picker

```lua
local picker = playerCat:AddColorPicker({
    Title = "ESP Color",
    Description = "Color of the boxes",
    Default = Color3.fromRGB(255, 80, 80),
    Flag = "ESPColor",
    Callback = function(color)
        print("Color:", color)
    end,
})

picker:Set(Color3.fromRGB(0, 255, 0))
print(picker:Get())
```

It has a palette, a hue bar, preset colors and a hex box. Right-click the row to reset it to the default.

### Paragraph

Plain text block. Rich text is supported.

```lua
local info = playerCat:AddParagraph({
    Title = "Welcome",
    Content = "This text wraps automatically. <b>Bold</b> works too.",
})

info:SetTitle("Status")
info:SetContent("Everything is running.")
```

### Separator

A small label with a line, for splitting a category into parts.

```lua
local sep = playerCat:AddSeparator({ Text = "Movement" })
sep:SetText("Combat")
```

## Notifications

```lua
window:Notify({
    Title = "Loaded",
    Content = "Script is ready to use.",
    Type = "Success",   -- "Info" | "Success" | "Warning" | "Error"
    Duration = 5,       -- seconds; 0 keeps it until closed
})
```

| Option | Default | Notes |
|---|---|---|
| `Title` | `"Notification"` | |
| `Content` | none | Body text. |
| `Type` | `"Info"` | Sets the color and icon. |
| `Icon` | by type | Custom icon. |
| `Duration` | `5` | `0` or less means it stays until dismissed. |
| `Callback` | none | Runs when the notification itself is clicked. |
| `Actions` | none | Buttons under the text. |

With buttons:

```lua
local notif = window:Notify({
    Title = "Update available",
    Content = "A new version is out.",
    Type = "Warning",
    Duration = 0,
    Actions = {
        {
            Title = "Update",
            Primary = true,
            Callback = function()
                print("Updating...")
            end,
        },
        {
            Title = "Later",
            Callback = function()
                print("Skipped")
            end,
        },
    },
})

notif:SetTitle("Still there?")
notif:SetContent("New text")
notif:Close()
```

Hovering a notification pauses its timer. At most 5 are shown at once; the oldest one gets removed.

## Dialogs

A popup in the middle of the window that the user has to answer.

```lua
local dialog = window:Dialog({
    Title = "Are you sure?",
    Content = "This will reset all your settings.",
    Buttons = {
        {
            Title = "Cancel",
            Callback = function()
                print("Cancelled")
            end,
        },
        {
            Title = "Reset",
            Primary = true,
            Color = Color3.fromRGB(235, 87, 87), -- optional, primary buttons only
            Callback = function()
                print("Confirmed")
            end,
        },
    },
})

dialog.Close() -- close it from code
```

Clicking outside the dialog closes it. If you leave `Buttons` out, you get a single "OK" button.

## Icons

Anywhere an `Icon` is accepted you can pass:

```lua
Icon = "home"                    -- a Lucide icon name (https://lucide.dev/icons)
Icon = 10734950309               -- a Roblox asset id
Icon = "rbxassetid://10734950309"
```

If a name can't be found, the icon is just left empty.

## Themes

### Presets

```lua
window:SetThemePreset("Midnight")
```

Available presets: `Default`, `Dark`, `Light`, `Midnight`, `Amoled`, `Teal`.

### Changing colors

```lua
window:SetAccent(Color3.fromRGB(255, 120, 80))
window:SetThemeColor("WindowBackground", Color3.fromRGB(15, 15, 18))
```

You can also pass colors when creating the window:

```lua
Nexo.CreateWindow({
    Title = "My Script",
    Theme = {
        Accent = Color3.fromRGB(255, 120, 80),
        WindowBackground = Color3.fromRGB(15, 15, 18),
    },
})
```

### Theme keys

| Key | Used for |
|---|---|
| `Accent` | Highlights, active toggles, slider fill, icons |
| `WindowBackground` | Main window |
| `CategoryBackground` | Category boxes |
| `GradientTop` | Notification and dialog background |
| `GradientBottom` | Tooltips, keybind list, reopen button |
| `Stroke` / `MainStroke` | Outlines and dividers |
| `TitleText` | Window and category titles |
| `PrimaryText` | Component titles |
| `SecondaryText` | Descriptions, values |
| `NavText` | Tab names |
| `IconColor` | Neutral icons |
| `ToggleKnob` / `ToggleKnobActive` | Toggle knob off / on |
| `SliderEmpty` | Empty part of the slider track |
| `HolderColor` / `HolderTransparency` | Component row background |
| `HoverColor` / `HoverTransparency` | Hover highlight |

### Sharing themes

```lua
local json = window:ExportTheme()
print(json)

window:ImportTheme(json)
```

## Flags and configs

Give a component a `Flag` and its value becomes part of the config. Flags must be unique.

```lua
playerCat:AddToggle({
    Title = "Auto Farm",
    Flag = "AutoFarm",
    Callback = function(v)
        print("Auto Farm:", v)
    end,
})
```

Toggles, sliders, inputs, keybinds (the key), dropdowns and color pickers can all be saved.

```lua
window:SaveConfig("legit")
window:LoadConfig("legit")
window:DeleteConfig("legit")

for _, name in ipairs(window:GetConfigs()) do
    print("Found config:", name)
end

window:ResetConfig()               -- everything back to defaults
```

Loading a config fires each component's callback with the loaded value, so your features turn on by themselves.

### Autoload and autosave

```lua
window:SetAutoload("legit")        -- load this one on startup
print(window:GetAutoload())        -- "legit"
window:SetAutoload(nil)            -- clear it

window:SetAutoSave(true)           -- keep the active config updated automatically
```

Autoload doesn't run by itself. Call this **once, at the very end of your script**, after all components exist:

```lua
window:LoadAutoloadConfig()
```

Autosave writes to the "active" config, which is the last one you saved or loaded.

### Import / export as text

```lua
local json = window:ExportConfig("legit")
print(json)

window:ImportConfig(json)
```

### Where files go

Configs are stored in `NexoUI/<window title>/<name>.json` in your executor's workspace folder. If the executor has no file functions, configs are kept in memory for the current session only.

## Settings tab

The gear button in the top bar opens a built-in settings page. It already has:

- **Interface**: accent color, theme preset, tab bar position, window opacity
- **Behavior**: UI toggle key, keybind list, reset layout, unload
- **Configs**: save, load, delete, autoload, autosave, JSON import/export
- **Custom Theme**: individual colors, theme import/export

You can add your own categories to it:

```lua
local settings = window:GetSettingsTab()
local extra = settings:AddCategory({ Title = "Extra", Icon = "wrench", Side = "Left" })

extra:AddButton({
    Title = "Join Discord",
    Callback = function()
        print("discord.gg/yourserver")
    end,
})
```

## Shortcuts and tips

| Action | How |
|---|---|
| Show / hide the window | `RightShift` (can be changed in settings) |
| Search | `Ctrl + F` |
| Next / previous tab | `Ctrl + Tab` / `Ctrl + Shift + Tab` |
| Minimize | Double-click the top bar, or the minus button |
| Resize | Drag the bottom-right corner |
| Move the tab bar | Drag it toward any edge of the window |
| Collapse a category | Click its header |
| Collapse / expand all categories | Right-click a category header |
| Lock a category | Click the lock icon in its header |
| Reset a slider or color picker | Right-click it |
| Type a slider value | Click the number |

## Full example

```lua
local URL = "https://raw.githubusercontent.com/corapluz/uilib/refs/heads/main/lib"
local Nexo = loadstring(game:HttpGet(URL))()

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local function humanoid()
    local char = player.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local window = Nexo.CreateWindow({
    Title = "Example Hub",
    Icon = "layers",
    Size = UDim2.fromOffset(760, 540),
    NavPosition = "Top",
})

-- Main tab
local mainTab = window:AddTab({ Title = "Main", Icon = "home" })
local playerCat = mainTab:AddCategory({ Title = "Player", Icon = "user", Side = "Left" })
local miscCat = mainTab:AddCategory({ Title = "Misc", Icon = "box", Side = "Right" })

playerCat:AddParagraph({
    Title = "Welcome",
    Content = "Right-click a slider or color picker to reset it.",
})

playerCat:AddSlider({
    Title = "Walk Speed",
    Min = 16,
    Max = 200,
    Default = 16,
    Flag = "WalkSpeed",
    Watch = function()
        local hum = humanoid()
        return hum and hum.WalkSpeed or 16
    end,
    Callback = function(value)
        local hum = humanoid()
        if hum then
            hum.WalkSpeed = value
        end
        print("Walk Speed:", value)
    end,
})

playerCat:AddToggle({
    Title = "Auto Farm",
    Description = "Example toggle",
    Flag = "AutoFarm",
    Callback = function(value)
        print("Auto Farm:", value)
    end,
})

playerCat:AddKeybind({
    Title = "Sprint",
    Default = Enum.KeyCode.LeftShift,
    Mode = "Hold",
    Flag = "SprintKey",
    Callback = function(active)
        print("Sprinting:", active)
    end,
})

miscCat:AddDropdown({
    Title = "Team",
    Values = { "Red", "Blue", "Green" },
    Default = "Red",
    Flag = "Team",
    Callback = function(selected)
        print("Team:", selected)
    end,
})

miscCat:AddColorPicker({
    Title = "ESP Color",
    Default = Color3.fromRGB(255, 80, 80),
    Flag = "ESPColor",
    Callback = function(color)
        print("ESP Color:", color)
    end,
})

miscCat:AddInput({
    Title = "Target",
    Placeholder = "username",
    Flag = "Target",
    Callback = function(text)
        print("Target:", text)
    end,
})

miscCat:AddSeparator({ Text = "Actions" })

miscCat:AddButton({
    Title = "Rejoin",
    Icon = "refresh-cw",
    Confirm = true,
    Callback = function()
        window:Dialog({
            Title = "Rejoin server?",
            Content = "You will be disconnected for a moment.",
            Buttons = {
                { Title = "Cancel" },
                {
                    Title = "Rejoin",
                    Primary = true,
                    Callback = function()
                        print("Rejoining...")
                    end,
                },
            },
        })
    end,
})

window:Notify({
    Title = "Example Hub",
    Content = "Loaded successfully.",
    Type = "Success",
    Duration = 4,
})

-- always last
window:LoadAutoloadConfig()
```
