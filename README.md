# Nexo UI

A smooth, modern UI library for Roblox executors. It comes with tabs, categories, every control you'd expect, a config system, themes, search, notifications and a ready-made settings page.

## Contents

- [Getting started](#getting-started)
- [Window](#window)
- [Tabs](#tabs)
- [Categories](#categories)
- [Components](#components)
- [Notifications](#notifications)
- [Dialogs](#dialogs)
- [Tooltips](#tooltips)
- [Icons](#icons)
- [Themes](#themes)
- [Background effects](#background-effects)
- [Configs](#configs)
- [Tab bar](#tab-bar)
- [Other window methods](#other-window-methods)
- [Built-in settings tab](#built-in-settings-tab)
- [What users get for free](#what-users-get-for-free)
- [Files](#files)

---

## Getting started

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/corapluz/uilib/refs/heads/main/lib.lua"))()
```

Everything follows one simple chain: **Window → Tab → Category → Components**.

```lua
local Window = Library.CreateWindow({ Title = "My Hub", Icon = "rocket" })

local Main = Window:AddTab({ Title = "Main", Icon = "home" })
local Farming = Main:AddCategory({ Title = "Farming", Icon = "wheat" })

Farming:AddToggle({
    Title = "Auto Farm",
    Flag = "AutoFarm",
    Callback = function(value)
        print("Auto Farm:", value)
    end,
})

Window:LoadAutoloadConfig() -- put this at the very end of your script
```

> `CreateWindow` is called with a **dot**, not a colon.

---

## Window

```lua
local Window = Library.CreateWindow({
    Title = "My Hub",                    -- also used as the save folder name
    Icon = "rocket",                     -- optional, see Icons
    Size = UDim2.fromOffset(720, 520),   -- optional, this is the default
    NavPosition = "Top",                 -- "Top", "Bottom", "Left" or "Right"
    Theme = { Accent = Color3.fromRGB(255, 120, 80) }, -- optional overrides, see Themes
    SaveLayout = true,                   -- remember position, size and tab bar
    ShowOpenButton = false,              -- floating button to reopen (on by default on mobile)
    Intro = true,                        -- set false to skip the intro animation
    IntroSpeed = 1,                      -- 0.6 (slow) to 1.6 (fast)
})
```

With `SaveLayout` on, the saved size, position and tab bar side take priority over `Size` and `NavPosition` on later runs.

---

## Tabs

```lua
local Tab = Window:AddTab({ Title = "Main", Icon = "home" })
```

| Method | What it does |
|---|---|
| `Tab:SetTitle(text)` | Renames the tab |
| `Tab:SetIcon(icon)` | Changes the icon |
| `Window:SelectTab(Tab)` | Switches to it |

The first tab you add is selected automatically.

---

## Categories

Categories are the boxes inside a tab. Each tab has a left and a right column.

```lua
local Category = Tab:AddCategory({
    Title = "Combat",
    Icon = "swords",        -- optional
    Side = "Left",          -- or "Right"
    Collapsed = false,      -- start folded
    Detachable = true,      -- set false to hide the pop-out button
})
```

| Method | What it does |
|---|---|
| `Category:SetTitle(text)` | Renames it |
| `Category:SetIcon(icon)` | Changes the icon |
| `Category:SetVisible(bool)` | Shows / hides it |
| `Category:SetCollapsed(bool)` | Folds / unfolds it |
| `Category:Detach()` | Pops it out as a floating panel |
| `Category:Dock()` | Puts it back into the window |
| `Category:IsDetached()` | `true` if it is floating |
| `Category:Destroy()` | Removes it |

---

## Components

A few things are shared by almost every component:

- **`Flag`**: a unique name. Give a component a flag and its value gets saved in configs.
- **`Tooltip`**: text shown on hover.
- **`:SetTitle(text)`**, **`:SetDescription(text)`**, **`:SetVisible(bool)`**, **`:Destroy()`**
- **`:Set(value, true)`**: passing `true` as the second argument changes the value without firing the callback.
- Titles and descriptions support RichText.

### Button

```lua
local Button = Category:AddButton({
    Title = "Teleport",
    Description = "Goes to spawn",
    Icon = "map-pin",
    Confirm = false,   -- true = must be clicked twice
    Tooltip = "Hover text",
    Callback = function() end,
})
```

Extra method: `Button:SetIcon(icon)`

### Toggle

```lua
local Toggle = Category:AddToggle({
    Title = "Auto Farm",
    Description = "Farms for you",
    Default = false,
    Group = "FarmMode",   -- optional: only one toggle in the same group can be on
    Flag = "AutoFarm",
    Callback = function(value) end,
})
```

Methods: `Toggle:Set(bool)`, `Toggle:Get()`

### Slider

```lua
local Slider = Category:AddSlider({
    Title = "Walk Speed",
    Description = "How fast you move",
    Min = 16,
    Max = 200,
    Default = 16,
    Increment = 1,        -- decimals work too, e.g. 0.1
    Suffix = " studs",
    Flag = "WalkSpeed",
    Watch = function()    -- optional: slider follows this value live
        return humanoid.WalkSpeed
    end,
    Callback = function(value) end,
})
```

Methods: `Slider:Set(number)`, `Slider:Get()`

Users can click the number to type a value, and right-click the slider to reset it.

### Input

```lua
local Input = Category:AddInput({
    Title = "Target",
    Description = "Player name",
    Placeholder = "Username",
    Default = "",
    ClearOnFocus = false,
    Flag = "TargetName",
    Callback = function(text) end,   -- fires when the box loses focus
})
```

Methods: `Input:Set(text)`, `Input:Get()`

### Keybind

```lua
local Keybind = Category:AddKeybind({
    Title = "Fly",
    Description = "Toggles flight",
    Default = Enum.KeyCode.F,
    Mode = "Toggle",       -- "Press" (default), "Toggle", "Hold" or "Always"
    ModeSwitch = true,     -- false = user can't change the mode
    Flag = "FlyKey",
    Callback = function(value) end,
    Pressed = function(key) end,          -- key went down
    Released = function(key) end,         -- key went up
    ChangedCallback = function(key) end,  -- user picked a new key
    ModeChanged = function(mode) end,
})
```

What `Callback` receives depends on the mode:

| Mode | Callback |
|---|---|
| `Press` | The key, every time it is pressed |
| `Toggle` | `true` / `false`, flips on each press |
| `Hold` | `true` while held, `false` on release |
| `Always` | Stays `true` |

| Method | What it does |
|---|---|
| `Keybind:Set(keyCode)` / `:Get()` | Change / read the key |
| `Keybind:GetState()` | Current on/off state |
| `Keybind:SetState(bool)` | Force the state (Toggle and Hold modes) |
| `Keybind:GetMode()` / `:SetMode(mode)` | Read / change the mode (not for `Press` keybinds) |

For the user: click the key to rebind, `Esc` cancels, `Backspace` clears it. Click the mode label (or right-click the key) to switch modes. Keybinds don't fire while typing in a textbox.

### Dropdown

```lua
local Dropdown = Category:AddDropdown({
    Title = "Weapon",
    Description = "Pick one",
    Values = { "Sword", "Bow", "Staff" },
    Default = "Sword",     -- use a table when Multi is on
    Multi = false,         -- allow several selections
    Searchable = true,     -- search box inside the list
    Flag = "Weapon",
    Callback = function(selected) end,   -- a value, or a list when Multi is on
})
```

| Method | What it does |
|---|---|
| `Dropdown:Set(value)` | Select a value (or a list) |
| `Dropdown:Get()` | Current selection |
| `Dropdown:SetValues(list)` | Replace the options |
| `Dropdown:Refresh()` | Re-read a live list (see below) |

**Live lists:** `Values` can also be a function. It is re-read whenever the dropdown opens, and whenever one of the `RefreshOn` signals fires.

```lua
Category:AddDropdown({
    Title = "Team",
    Values = function()
        local names = {}
        for _, team in ipairs(game.Teams:GetTeams()) do
            table.insert(names, team.Name)
        end
        return names
    end,
    RefreshOn = { game.Teams.ChildAdded, game.Teams.ChildRemoved },
})
```

### Player dropdown

A dropdown that lists players and keeps itself up to date. Takes the same options as a normal dropdown.

```lua
Category:AddPlayerDropdown({
    Title = "Player",
    IncludeSelf = false,   -- true = list yourself too
    Callback = function(name) end,
})
```

### Color picker

```lua
local Picker = Category:AddColorPicker({
    Title = "ESP Color",
    Description = "Box color",
    Default = Color3.fromRGB(255, 0, 0),
    Flag = "EspColor",
    Callback = function(color) end,
})
```

Methods: `Picker:Set(color3)`, `Picker:Get()`

It has a palette, a hue bar, preset swatches and a hex box. Right-clicking the header resets it.

### Separator

```lua
local Separator = Category:AddSeparator({ Text = "Advanced" })
```

Methods: `Separator:SetText(text)`, `:SetVisible(bool)`, `:Destroy()`

### Paragraph

```lua
local Paragraph = Category:AddParagraph({
    Title = "Info",
    Content = "Any text you like. It wraps automatically.",
})
```

Methods: `Paragraph:SetTitle(text)`, `Paragraph:SetContent(text)`, `:SetVisible(bool)`, `:Destroy()`

---

## Notifications

```lua
local Notification = Window:Notify({
    Title = "Saved",
    Content = "Your settings were saved.",
    Type = "Success",      -- "Info" (default), "Success", "Warning" or "Error"
    Icon = "bell",         -- optional, overrides the type icon
    Duration = 5,          -- seconds; 0 = stays until closed
    Callback = function() end,   -- runs when the notification is clicked
    Actions = {            -- optional buttons
        { Title = "Undo", Primary = true, Callback = function() end },
        { Title = "Dismiss" },
    },
})
```

Methods: `Notification:Close()`, `Notification:SetTitle(text)`, `Notification:SetContent(text)`

Hovering pauses the timer, clicking closes it, and at most 5 are shown at once.

---

## Dialogs

A small popup inside the window that asks the user something.

```lua
local Dialog = Window:Dialog({
    Title = "Are you sure?",
    Content = "This can't be undone.",
    Buttons = {
        { Title = "Cancel" },
        {
            Title = "Delete",
            Primary = true,
            Color = Color3.fromRGB(235, 87, 87),   -- optional
            Callback = function() end,
        },
    },
})

Dialog.Close() -- close it from code
```

Clicking outside the dialog closes it. Without `Buttons` you get a single "OK".

---

## Tooltips

Most components take a `Tooltip` option. You can also attach one to any GUI object:

```lua
Window:AttachTooltip(someGuiObject, "Hello!")
Window:AttachTooltip(someGuiObject, function()
    return "Dynamic text"
end)
```

---

## Icons

Anywhere an icon is accepted, you can pass:

- A [Lucide](https://lucide.dev/icons) icon name: `"home"`, `"settings"`, `"swords"`
- An asset id: `10734950309` or `"10734950309"`
- A full asset string: `"rbxassetid://10734950309"`

The Lucide set is downloaded once and then cached.

---

## Themes

### Presets

`Default`, `Dark`, `Light`, `Midnight`, `Amoled`, `Ocean`, `Rose`, `Nord`, `Mocha`, `Tokyo`, `Gruvbox`

```lua
Window:SetThemePreset("Midnight")
```

### Changing colors

```lua
Window:SetAccent(Color3.fromRGB(255, 120, 80))
Window:SetThemeColor("WindowBackground", Color3.fromRGB(15, 15, 18))
```

You can also pass a `Theme` table to `CreateWindow` to override any key from the start.

### Theme keys

| Key | Used for |
|---|---|
| `Accent` | Highlight color |
| `WindowBackground` | Main window |
| `CategoryBackground` | Category boxes |
| `GradientTop` | Dialog background |
| `GradientBottom` | Popups, notifications, tooltips |
| `Stroke`, `MainStroke` | Outlines and dividers |
| `TitleText`, `PrimaryText`, `SecondaryText`, `NavText` | Text colors |
| `IconColor` | Icons |
| `ToggleKnob`, `ToggleKnobActive` | Toggle knob off / on |
| `SliderEmpty` | Empty part of sliders |
| `HolderColor`, `HolderTransparency` | Component rows |
| `HoverColor`, `HoverTransparency` | Hover highlight |

### Sharing themes

```lua
local json = Window:ExportTheme()   -- returns a JSON string
Window:ImportTheme(json)            -- applies one
```

The exported theme also carries the background effect and its density.

---

## Background effects

Animated backdrops behind the content.

`None`, `Particles`, `Snow`, `Rain`, `Bubbles`, `Fireflies`, `Embers`, `Stars`, `Comets`, `Bokeh`, `Aurora`, `Confetti`

```lua
Window:SetBackgroundEffect("Snow")
Window:SetEffectDensity(40)   -- 8 to 80
```

The choice is remembered between sessions.

---

## Configs

Every component with a `Flag` is saved: toggles, sliders, inputs, dropdowns, color pickers and keybinds (key and mode).

Users can manage configs from the Settings tab, so you usually only need one line at the end of your script:

```lua
Window:LoadAutoloadConfig()
```

If you want to control it from code:

| Method | What it does |
|---|---|
| `Window:SaveConfig(name)` | Saves all flagged values |
| `Window:LoadConfig(name)` | Loads a config |
| `Window:DeleteConfig(name)` | Deletes a config |
| `Window:GetConfigs()` | List of saved config names |
| `Window:ResetConfig()` | Puts every flagged value back to its default |
| `Window:ExportConfig()` | Returns the current config as JSON |
| `Window:ImportConfig(json)` | Applies a JSON config |
| `Window:SetAutoSave(bool)` | Keeps the active config updated automatically |
| `Window:SetAutoload(name)` | Config(s) to load on startup; accepts a name or a list |
| `Window:GetAutoload()` / `GetAutoloads()` | First autoload name / all of them |
| `Window:LoadAutoloadConfig()` | Loads the autoload configs, in order |

Good to know:

- `SaveConfig` and `LoadConfig` without a name use the active config (the last one saved or loaded).
- Pass `true` as the second argument to `SaveConfig`, `LoadConfig` or `ImportConfig` to skip the notification.
- Config names can contain letters, numbers, spaces, `_` and `-`.
- If auto save is on, `ResetConfig` detaches the active config so your saved file isn't overwritten with defaults.
- If the executor has no file functions, configs are kept in memory for the session.

---

## Tab bar

The tab bar can sit on any edge. On the left or right it becomes a sidebar that can be collapsed to icons and resized.

| Method | What it does |
|---|---|
| `Window:SetNavPosition(side)` | `"Top"`, `"Bottom"`, `"Left"` or `"Right"` |
| `Window:GetNavPosition()` | Current side |
| `Window:SetNavCollapsed(bool)` | Icons-only sidebar (left/right only) |
| `Window:IsNavCollapsed()` | `true` if collapsed |
| `Window:SetNavWidth(number)` | Sidebar width, 112 to 260 |

---

## Other window methods

| Method | What it does |
|---|---|
| `Window:Show()` / `Hide()` / `ToggleVisibility()` | Show or hide the window |
| `Window:SetTitle(text)` | Changes the title |
| `Window:SetIcon(icon)` | Changes the logo |
| `Window:SetMaximized(bool)` / `IsMaximized()` | Fullscreen mode |
| `Window:FocusSearch()` | Puts the cursor in the search bar |
| `Window:OpenSettings()` | Opens the settings page |
| `Window:GetSettingsTab()` | Returns the settings tab |
| `Window:SetKeybindListVisible(bool)` | On-screen list of all keybinds |
| `Window:UnloadGui()` | Removes the UI with an animation; pass `true` to remove it instantly |

If you need the raw instances: `Window.ScreenGui`, `Window.Main`, `Window.TitleLabel`.

---

## Built-in settings tab

The gear button in the top bar opens a settings page that is already filled in:

- **Interface:** accent color, theme preset, tab bar position, compact sidebar, window opacity, background effect, effect density
- **Behavior:** toggle-UI keybind (RightShift by default), keybind list, keep the window on screen, reset layout, unload
- **Configs:** save, load, delete, autoload, auto save, reset to defaults, JSON import/export
- **Custom Theme:** background and text colors, holder opacity, theme import/export

You can add your own categories to it:

```lua
local Settings = Window:GetSettingsTab()
local Extra = Settings:AddCategory({ Title = "Extra", Side = "Left" })
```

---

## What users get for free

No code needed for any of these:

- **Move:** drag the top bar. Double-click it to minimize.
- **Resize:** drag any edge or corner.
- **Top bar buttons:** settings, minimize, maximize, close (close only hides the window).
- **Show / hide:** RightShift, changeable in Settings. Mobile users get a floating open button.
- **Search:** `Ctrl + F`. It searches every tab at once; click a result (or press Enter) to jump to it.
- **Switch tabs:** `Ctrl + Tab` and `Ctrl + Shift + Tab`.
- **Move the tab bar:** drag it to any edge of the window.
- **Sidebar:** collapse it with the button at the bottom, or drag its divider to resize.
- **Categories:** click the header to fold, right-click to fold or unfold all of them, and use the pop-out button to turn one into a floating panel you can drag anywhere.
- **Reset a value:** right-click a slider or a color picker header.
- **Keybind list:** a draggable on-screen list showing every keybind and its state.
- **Remembered layout:** position, size and tab bar are restored next time.
- Smooth scrolling, tooltips, plus intro and unload animations.

---

## Files

Everything is stored in a `NexoUI` folder in the executor's workspace:

| Path | Content |
|---|---|
| `NexoUI/<Title>.layout` | Window position, size and tab bar |
| `NexoUI/<Title>/<name>.json` | Saved configs |
| `NexoUI/<Title>/_meta.cfg` | Autoload, auto save and effect preferences |
| `NexoUI/*.cache` | Icon cache |

`<Title>` is the window title, so two scripts with different titles never share configs.
