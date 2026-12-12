local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local Nexo = {}
Nexo.__index = Nexo

local DefaultTheme = {
    Accent = Color3.fromRGB(94, 129, 244),
    WindowBackground = Color3.fromRGB(17, 17, 20),
    TabBackground = Color3.fromRGB(22, 22, 26),
    CategoryBackground = Color3.fromRGB(28, 28, 33),
    CategoryTopBar = Color3.fromRGB(34, 34, 40),
    NavigationBackground = Color3.fromRGB(17, 17, 20),
    NavButtonBackground = Color3.fromRGB(34, 34, 40),
    Stroke = Color3.fromRGB(255, 255, 255),
    MainStroke = Color3.fromRGB(255, 255, 255),
    TitleText = Color3.fromRGB(236, 236, 241),
    PrimaryText = Color3.fromRGB(228, 228, 234),
    SecondaryText = Color3.fromRGB(140, 140, 152),
    NavText = Color3.fromRGB(225, 225, 232),
    ToggleKnob = Color3.fromRGB(165, 165, 175),
    ToggleKnobActive = Color3.fromRGB(255, 255, 255),
    ToggleActive = Color3.fromRGB(94, 129, 244),
    GradientTop = Color3.fromRGB(30, 30, 36),
    GradientBottom = Color3.fromRGB(24, 24, 29),
    SliderFill = Color3.fromRGB(94, 129, 244),
    SliderEmpty = Color3.fromRGB(48, 48, 56),
    HolderColor = Color3.fromRGB(255, 255, 255),
    HolderTransparency = 0.965,
    HoverColor = Color3.fromRGB(255, 255, 255),
    HoverTransparency = 0.95,
    PickerBackground = Color3.fromRGB(22, 22, 26),
    IconColor = Color3.fromRGB(215, 215, 225),
}

-- motion
local FAST = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local MEDIUM = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local SLOW = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local POP = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local DRAG = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local INSTANT = TweenInfo.new(0)
local DIALOG_IN = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local DIALOG_OUT = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

local function Tween(instance: Instance, info: TweenInfo, props: {[string]: any})
    local tween = TweenService:Create(instance, info, props)
    tween:Play()
    return tween
end

-- typography
local UI_FONT = "rbxasset://fonts/families/GothamSSm.json"
local Fonts = {
    Regular = Font.new(UI_FONT, Enum.FontWeight.Regular),
    Medium = Font.new(UI_FONT, Enum.FontWeight.Medium),
    Bold = Font.new(UI_FONT, Enum.FontWeight.Bold),
    Mono = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Regular),
}

-- layout
local ROW_H = 44
local CAT_HEADER = 36
local CAT_CHROME = CAT_HEADER + 10
local TOPBAR_H = 44

local ICON_MARK = "nexo-icon:"
local ApplyIcon: (instance: Instance, image: string) -> ()

local FIT_GEOMETRY = { "AnchorPoint", "Position", "Size", "LayoutOrder", "ZIndex" }
local FIT_BACK = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

-- text that is too long for its box fades out at the edge instead of ending in
-- dots, and slides across while the row is hovered so the rest can be read
local function FitText(label: any, props: {[string]: any})
    local clip: any = Instance.new("Frame")
    clip.Name = label.Name
    clip.BackgroundTransparency = 1
    clip.BorderSizePixel = 0
    clip.ClipsDescendants = true
    clip.Visible = label.Visible
    for _, key in ipairs(FIT_GEOMETRY) do
        if props[key] ~= nil then
            clip[key] = props[key]
        end
    end
    label.AnchorPoint = Vector2.zero
    label.Position = UDim2.new()
    label.Size = UDim2.fromScale(1, 1)
    label.AutomaticSize = Enum.AutomaticSize.X
    label.Parent = clip
    clip.Parent = props.Parent

    local fade: any = nil
    local slide: any = nil
    local token = 0

    local function overflow(): number
        return label.AbsoluteSize.X - clip.AbsoluteSize.X
    end

    local function measure()
        local room, width = clip.AbsoluteSize.X, label.AbsoluteSize.X
        if room <= 0 or width - room <= 1 then
            if fade then
                fade.Enabled = false
            end
            if label.AnchorPoint.X ~= 0 then
                token += 1
                if slide then
                    slide:Cancel()
                end
                label.AnchorPoint, label.Position = Vector2.zero, UDim2.new()
            end
            return
        end
        if not fade then
            fade = Instance.new("UIGradient")
            fade.Parent = label
        end
        local stop = math.min(room / width, 0.999)
        fade.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(math.max(stop - 20 / width, stop / 2), 0),
            NumberSequenceKeypoint.new(stop, 1),
            NumberSequenceKeypoint.new(1, 1),
        })
        fade.Enabled = label.AnchorPoint.X == 0
    end

    local host = props.Parent
    if typeof(host) == "Instance" and host:IsA("GuiObject") then
        host.MouseEnter:Connect(function()
            token += 1
            local mine = token
            if overflow() <= 1 then
                return
            end
            task.delay(0.45, function()
                local over = overflow()
                if mine ~= token or over <= 1 or not label.Parent then
                    return
                end
                if fade then
                    fade.Enabled = false
                end
                local pace = TweenInfo.new(math.clamp(over / 70, 0.6, 8), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
                slide = Tween(label, pace, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0) })
            end)
        end)
        host.MouseLeave:Connect(function()
            token += 1
            local mine = token
            if label.AnchorPoint.X == 0 then
                return
            end
            slide = Tween(label, FIT_BACK, { AnchorPoint = Vector2.zero, Position = UDim2.new() })
            slide.Completed:Once(function()
                if mine == token then
                    measure()
                end
            end)
        end)
    end

    label:GetPropertyChangedSignal("AbsoluteSize"):Connect(measure)
    clip:GetPropertyChangedSignal("AbsoluteSize"):Connect(measure)
    label:GetPropertyChangedSignal("Visible"):Connect(function()
        clip.Visible = label.Visible
    end)
end

local ClassTraits: {[string]: number} = {}

local function assign(instance: any, props: {[string]: any}, only: string?)
    for property, value in pairs(props) do
        if only == nil or property == only then
            if property == "Image" and type(value) == "string" and string.sub(value, 1, #ICON_MARK) == ICON_MARK then
                ApplyIcon(instance, value)
            elseif property ~= "Parent" and property ~= "Fit" then
                instance[property] = value
            end
        end
    end
end

-- applies props and parents last; a property this client doesn't know only warns.
-- Fit = true hands a text label to FitText
local function Create(className: string, props: {[string]: any}?): Instance
    local instance: any = Instance.new(className)
    local traits = ClassTraits[className]
    if not traits then
        traits = (instance:IsA("GuiObject") and 1 or 0)
            + (instance:IsA("GuiButton") and 2 or 0)
            + ((instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox")) and 4 or 0)
        ClassTraits[className] = traits
    end
    if traits % 2 == 1 then
        instance.BorderSizePixel = 0
    end
    if traits % 4 >= 2 then
        instance.AutoButtonColor = false
        instance.Selectable = false
    end
    if traits >= 4 then
        instance.Text = ""
    end
    if not props then
        return instance
    end

    if not pcall(assign, instance, props) then
        for property in pairs(props) do
            local ok, err = pcall(assign, instance, props, property)
            if not ok then
                warn(string.format("[Nexo] %s.%s couldn't apply: %s", className, property, tostring(err)))
            end
        end
    end
    if props.Fit then
        FitText(instance, props)
    elseif props.Parent then
        instance.Parent = props.Parent
    end
    return instance
end

local function Pad(parent: Instance, top: number, right: number, bottom: number, left: number): Instance
    return Create("UIPadding", {
        PaddingTop = UDim.new(0, top),
        PaddingRight = UDim.new(0, right),
        PaddingBottom = UDim.new(0, bottom),
        PaddingLeft = UDim.new(0, left),
        Parent = parent,
    })
end

-- one radius, or one per corner where the engine has them
local function ApplyCorner(parent: Instance, radius: number, tl: number?, tr: number?, br: number?, bl: number?)
    local corner = Create("UICorner", {
        CornerRadius = UDim.new(0, radius),
        Parent = parent,
    })
    pcall(function()
        local c = corner :: any
        c.TopLeftRadius = UDim.new(0, tl or radius)
        c.TopRightRadius = UDim.new(0, tr or radius)
        c.BottomRightRadius = UDim.new(0, br or radius)
        c.BottomLeftRadius = UDim.new(0, bl or radius)
    end)
    return corner
end

-- one gradient per object: darkens toward the end (depth) and/or fades alpha
local function Shade(parent: Instance, darken: number?, alphaFrom: number?, alphaTo: number?, rotation: number?)
    local d = darken or 0
    local a0, a1 = alphaFrom or 0, alphaTo or 0
    local function tone(x: number): Color3
        local k = 1 - d * x
        return Color3.new(k, k, k)
    end
    local function alpha(x: number): number
        return a0 + (a1 - a0) * x
    end
    return Create("UIGradient", {
        Name = "Shade",
        Rotation = rotation or 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, tone(0)),
            ColorSequenceKeypoint.new(0.35, tone(0.18)),
            ColorSequenceKeypoint.new(0.7, tone(0.6)),
            ColorSequenceKeypoint.new(1, tone(1)),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, alpha(0)),
            NumberSequenceKeypoint.new(0.35, alpha(0.22)),
            NumberSequenceKeypoint.new(0.7, alpha(0.62)),
            NumberSequenceKeypoint.new(1, alpha(1)),
        }),
        Parent = parent,
    })
end

local GLIDE = TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local PILL_STRETCH = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local PILL_SETTLE = TweenInfo.new(0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local RESIZE = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function StripTags(value: any): string
    return (string.gsub(tostring(value or ""), "<[^>]->", ""))
end

local ShadowSupported: boolean? = nil

local function AddShadow(parent: Instance, props: {[string]: any}): Instance?
    if ShadowSupported == false then
        return nil
    end
    local ok, shadow = pcall(Instance.new, "UIShadow")
    if not ok or not shadow then
        ShadowSupported = false
        return nil
    end
    ShadowSupported = true
    for key, value in pairs(props) do
        pcall(function()
            (shadow :: any)[key] = value
        end)
    end
    shadow.Parent = parent
    return shadow
end

local function ApplyShadow(parent: Instance, blur: number, offsetY: number?, transparency: number?, color: Color3?): Instance?
    return AddShadow(parent, {
        BlurRadius = UDim.new(0, blur),
        Offset = UDim2.fromOffset(0, offsetY or 0),
        Transparency = transparency or 0.5,
        Color = color or Color3.new(0, 0, 0),
        ShowBehindParent = false,
    })
end

-- three layers, the way an object throws them: a tight contact line, a key
-- shadow that gives the direction, and a wide ambient one
local function Elevate(parent: Instance, blur: number, offsetY: number?, transparency: number?): Instance?
    local drop = offsetY or 0
    local alpha = transparency or 0.5
    local function layer(radius: number, y: number, a: number, z: number): Instance?
        return AddShadow(parent, {
            BlurRadius = UDim.new(0, radius),
            Offset = UDim2.fromOffset(0, y),
            Transparency = a,
            Color = Color3.new(0, 0, 0),
            ShowBehindParent = false,
            ZIndex = z,
        })
    end
    layer(2, 1, 0.62, -1)
    layer(math.max(blur * 0.35, 4), math.max(drop * 0.4, 2), math.min(alpha + 0.12, 0.9), -2)
    return layer(blur, drop, alpha, -3)
end

local function Recess(parent: Instance, transparency: number?): Instance?
    return AddShadow(parent, {
        Inset = true,
        BlurRadius = UDim.new(0, 4),
        Offset = UDim2.fromOffset(0, 1),
        Color = Color3.new(0, 0, 0),
        Transparency = transparency or 0.65,
    })
end

local function TopLight(window, parent: Instance, transparency: number?): Instance?
    local light = AddShadow(parent, {
        Inset = true,
        BlurRadius = UDim.new(0, 0),
        Offset = UDim2.fromOffset(0, 1),
        Color = window._theme.HoverColor,
        Transparency = transparency or 0.93,
    })
    if light then
        window:_track(light, "Color", "HoverColor")
    end
    return light
end

local ICON_VERSION = "1"
local ICON_DIR = "NexoUI"
local ICON_MAP_FILE = ICON_DIR .. "/icons_v" .. ICON_VERSION .. ".cache"
local LUCIDE_FILE = ICON_DIR .. "/lucide_v" .. ICON_VERSION .. ".cache"
local LUCIDE_URL = "https://raw.githubusercontent.com/corapluz/uilib/refs/heads/main/icons.lua"

local Lucide: any = nil
local LucideLoading = false
local IconCache: {[string]: any} = {}
local IconWaiters: {[Instance]: string} = {}
local IconSaveQueued = false
local FlushIcons: () -> ()

local function ReadCache(path: string): string?
    local ok, data = pcall(function()
        return isfile(path) and readfile(path) or nil
    end)
    return (ok and type(data) == "string" and data ~= "") and data or nil
end

local function WriteCache(path: string, data: string)
    pcall(function()
        if not isfolder(ICON_DIR) then
            makefolder(ICON_DIR)
        end
        writefile(path, data)
    end)
end

do
    local raw = ReadCache(ICON_MAP_FILE)
    local ok, data = pcall(function()
        return raw and HttpService:JSONDecode(raw) or nil
    end)
    if ok and type(data) == "table" then
        for name, url in pairs(data) do
            if type(name) == "string" and (type(url) == "string" or url == false) then
                IconCache[name] = url
            end
        end
    end
end

local function QueueIconSave()
    if IconSaveQueued then
        return
    end
    IconSaveQueued = true
    task.delay(1, function()
        IconSaveQueued = false
        local ok, json = pcall(function()
            return HttpService:JSONEncode(IconCache)
        end)
        if ok then
            WriteCache(ICON_MAP_FILE, json)
        end
    end)
end

local function HttpFetch(url: string): string?
    local req = (typeof(request) == "function" and request)
        or (typeof(http_request) == "function" and http_request)
        or nil
    if req then
        local ok, res = pcall(req, { Url = url, Method = "GET" })
        if ok and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0
            and (res.StatusCode == nil or res.StatusCode == 200) then
            return res.Body
        end
    end
    local ok, body = pcall(function()
        return game:HttpGet(url)
    end)
    return (ok and type(body) == "string" and #body > 0) and body or nil
end

local function FindInSource(source: string, name: string): string?
    local section = string.find(source, '["256"]', 1, true)
    if not section then
        return nil
    end
    local _, to = string.find(source, '["' .. name .. '"] = ', section, true)
    if not to then
        return nil
    end
    return string.match(source, "^(%d+)", to + 1)
end

local function StartLucide()
    if Lucide ~= nil or LucideLoading then
        return
    end

    if RunService:IsStudio() then
        local ok, result = pcall(function()
            return require(Workspace:FindFirstChild("LucideRoblox"))
        end)
        Lucide = (ok and type(result) == "table") and result or false
        return
    end

    local cached = ReadCache(LUCIDE_FILE)
    if cached and string.find(cached, '["256"]', 1, true) then
        Lucide = { Source = cached }
        return
    end

    LucideLoading = true
    task.spawn(function()
        local source = HttpFetch(LUCIDE_URL)
        if source and string.find(source, '["256"]', 1, true) then
            WriteCache(LUCIDE_FILE, source)
            Lucide = { Source = source }
        else
            Lucide = false
        end
        LucideLoading = false
        FlushIcons()
    end)
end

local BuiltinIcons: {[string]: number} = {
    ["palette"] = 100351040581886,
    ["settings"] = 109359726031191,
    ["brush"] = 74725931765899,
    ["save"] = 120276525101398,
    ["keyboard"] = 98603421122301,
    ["x"] = 100080956736080,
    ["minus"] = 84654800799716,
    ["maximize-2"] = 80491448658727,
    ["maximize"] = 111695051684364,
    ["expand"] = 117607488800930,
    ["minimize-2"] = 81903696354868,
    ["shrink"] = 88574477996354,
    ["minimize"] = 125198845012867,
    ["rotate-ccw"] = 79188084452092,
    ["trash-2"] = 103192882273659,
    ["folder-open"] = 140480030211786,
    ["download"] = 117041801979980,
    ["upload"] = 79951770163266,
    ["refresh-cw"] = 138076182339928,
    ["eye-off"] = 121069022045286,
    ["info"] = 74673426045298,
    ["circle-check"] = 107136934971335,
    ["check"] = 86213075024021,
    ["triangle-alert"] = 93926924461368,
    ["circle-x"] = 123270060749402,
    ["square-arrow-out-up-right"] = 125217548225262,
    ["external-link"] = 98937921577822,
    ["picture-in-picture-2"] = 118597234329436,
    ["arrow-up-right"] = 111145515145621,
    ["square-arrow-out-down-left"] = 113425145266800,
    ["undo-2"] = 117122224091780,
    ["corner-down-left"] = 128327600758229,
    ["arrow-down-left"] = 133876592882725,
    ["panel-left-close"] = 78624677998247,
    ["panel-left-open"] = 106436427969678,
    ["panel-right-close"] = 104980727043029,
    ["panel-right-open"] = 101438702892583,
}

local function LookupIcon(name: string): any
    if string.lower(name) == "home" then
        name = "house"
    end
    local builtin = BuiltinIcons[string.lower(name)]
    if builtin then
        return "rbxassetid://" .. tostring(builtin)
    end
    local cached = IconCache[name]
    if cached ~= nil then
        return cached
    end

    StartLucide()
    if Lucide == nil then
        return nil
    end
    if Lucide == false then
        return false
    end

    local ok, url = pcall(function()
        if type(Lucide.Source) == "string" then
            local key = string.match(string.lower(name), "^%s*(.-)%s*$")
            local id = FindInSource(Lucide.Source, key)
            return id and ("rbxassetid://" .. id) or nil
        end
        if type(Lucide.GetAsset) == "function" then
            return Lucide.GetAsset(name, 256).Url
        end
        local key = string.match(string.lower(name), "^%s*(.-)%s*$")
        local id = Lucide["256"][key]
        return id and ("rbxassetid://" .. tostring(id)) or nil
    end)
    local result: any = (ok and type(url) == "string" and url ~= "") and url or false
    if result then
        IconCache[name] = result
        QueueIconSave()
    end
    return result
end

local function ResolveMarker(marker: string): string
    local list, fallback = string.match(string.sub(marker, #ICON_MARK + 1), "^(.-)>(.*)$")
    for name in string.gmatch(list or "", "[^|]+") do
        local url = LookupIcon(name)
        if url then
            return url
        end
    end
    return fallback or ""
end

ApplyIcon = function(instance: Instance, image: string)
    local pending = string.sub(image, 1, #ICON_MARK) == ICON_MARK
    if pending and Lucide ~= nil then
        image = ResolveMarker(image)
        pending = false
    end
    IconWaiters[instance] = pending and image or nil
    if pending then
        image = string.match(image, ">(.*)$") or ""
    end
    pcall(function()
        (instance :: any).Image = image
    end)
end

FlushIcons = function()
    local waiting = IconWaiters
    IconWaiters = {}
    for instance, marker in pairs(waiting) do
        ApplyIcon(instance, marker)
    end
end

local function ResolveIcon(icon: (string | number)?): string
    if type(icon) == "number" then
        return "rbxassetid://" .. tostring(icon)
    end
    if type(icon) ~= "string" or icon == "" then
        return ""
    end
    if string.match(icon, "^rbxassetid://") or string.sub(icon, 1, #ICON_MARK) == ICON_MARK then
        return icon
    end
    if string.match(icon, "^%d+$") then
        return "rbxassetid://" .. icon
    end

    local url = LookupIcon(icon)
    if url == nil then
        return ICON_MARK .. icon .. ">"
    end
    return url or ""
end

local function GetGuiParent(): Instance
    local ok, hui = pcall(function()
        return gethui()
    end)
    if ok and typeof(hui) == "Instance" then
        return hui
    end

    local player = Players.LocalPlayer
    if player then
        local pg = player:FindFirstChildOfClass("PlayerGui")
        if pg then
            return pg
        end
        return player:WaitForChild("PlayerGui")
    end

    return game:GetService("CoreGui")
end

local function IconOr(name: string, fallback: string): string
    local image = ResolveIcon(name)
    if image == "" then
        return fallback
    end
    return image
end
local function FirstIcon(names: {string}): string
    for _, name in ipairs(names) do
        local image = ResolveIcon(name)
        if image ~= "" then
            return image
        end
    end
    return ""
end

local function SoftTween(instance: Instance?, info: TweenInfo, props: {[string]: any})
    if instance then
        pcall(Tween, instance, info, props)
    end
end

local function EscapeRich(text: string): string
    text = string.gsub(text, "&", "&amp;")
    text = string.gsub(text, "<", "&lt;")
    text = string.gsub(text, ">", "&gt;")
    return text
end

local function ToHex(color: Color3): string
    return string.format("#%02x%02x%02x",
        math.floor(color.R * 255 + 0.5),
        math.floor(color.G * 255 + 0.5),
        math.floor(color.B * 255 + 0.5))
end

local function IsShown(object: Instance?): boolean
    local current = object
    while current do
        if current:IsA("GuiObject") and not (current :: GuiObject).Visible then
            return false
        end
        if current:IsA("ScreenGui") then
            return (current :: ScreenGui).Enabled
        end
        current = current.Parent
    end
    return false
end

local function Depth(object: Instance): number
    local count = 0
    local current = object.Parent
    while current do
        count += 1
        current = current.Parent
    end
    return count
end

local function BuildSections(window, page: Instance)
    local function column(name: string, xScale: number, padLeft: number, padRight: number)
        local section = Create("ScrollingFrame", {
            Name = name,
            Active = true,
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(xScale, 0),
            Size = UDim2.fromScale(0.5, 1),
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 0,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Parent = page,
        })
        Create("UIListLayout", {
            Padding = UDim.new(0, 8),
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = section,
        })
        Pad(section, 4, padRight, 8, padLeft)
        window:_addScroll(section)
        return section
    end

    return column("Section1", 0, 8, 4), column("Section2", 0.5, 4, 8)
end

local function IsPress(input: InputObject): boolean
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

-- one press, move, release cycle on a handle. nothing listens while the pointer is up
local function Drag(handle: GuiObject, began: (input: InputObject) -> any, moved: (input: InputObject) -> (), ended: (() -> ())?)
    local moveConn: RBXScriptConnection? = nil
    local endConn: RBXScriptConnection? = nil

    local function stop()
        if not moveConn then
            return
        end
        moveConn:Disconnect()
        if endConn then
            endConn:Disconnect()
        end
        moveConn, endConn = nil, nil
        if ended then
            ended()
        end
    end

    handle.InputBegan:Connect(function(input)
        if moveConn or not IsPress(input) or began(input) == false then
            return
        end
        local touch = input.UserInputType == Enum.UserInputType.Touch
        moveConn = UserInputService.InputChanged:Connect(function(change)
            if change == input or (not touch and change.UserInputType == Enum.UserInputType.MouseMovement) then
                moved(change)
            end
        end)
        endConn = UserInputService.InputEnded:Connect(function(finish)
            if finish == input or (not touch and finish.UserInputType == Enum.UserInputType.MouseButton1) then
                stop()
            end
        end)
    end)
    handle.Destroying:Connect(stop)
    return stop
end

local function MakeDraggable(window, handle: GuiObject, target: GuiObject)
    local origin, start

    Drag(handle, function(input)
        if (window._maximized or window._maxAnimating) and target == window.Main then
            return false
        end
        origin, start = input.Position, target.Position
        return true
    end, function(input)
        local delta = input.Position - origin
        local goal = UDim2.new(start.X.Scale, start.X.Offset + delta.X, start.Y.Scale, start.Y.Offset + delta.Y)
        if window._keepInside and window.ScreenGui then
            local view = window.ScreenGui.AbsoluteSize
            local size = target.AbsoluteSize
            local anchor = target.AnchorPoint
            local absX = goal.X.Scale * view.X + goal.X.Offset
            local absY = goal.Y.Scale * view.Y + goal.Y.Offset
            local minX, minY = anchor.X * size.X, anchor.Y * size.Y
            goal = UDim2.new(
                goal.X.Scale, goal.X.Offset + math.clamp(absX, minX, minX + math.max(view.X - size.X, 0)) - absX,
                goal.Y.Scale, goal.Y.Offset + math.clamp(absY, minY, minY + math.max(view.Y - size.Y, 0)) - absY
            )
        end
        Tween(target, DRAG, { Position = goal })
    end)
end

local function MakeGlassButton(window, parent: Instance, image: string, centerOffsetX: number, tint: Color3?)
    local button = Create("ImageButton", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = window._theme.HoverColor,
        BackgroundTransparency = 0.94,
        Position = UDim2.new(1, centerOffsetX, 0.5, 0),
        Size = UDim2.fromOffset(28, 28),
        Image = "",
        ZIndex = 3,
        Parent = parent,
    })
    ApplyCorner(button, 9)
    Create("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(1, 0.65),
        }),
        Parent = button,
    })

    local icon = Create("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(14, 14),
        Image = image,
        ImageTransparency = 0.25,
        Parent = button,
    })
    window:_track(icon, "ImageColor3", "IconColor")

    local scale = Create("UIScale", { Parent = button })
    local hovered, active = false, false

    local function render()
        local lit = hovered or active
        local fill = 0.94
        if hovered and tint then
            fill = 0.15
        elseif lit then
            fill = 0.8
        end
        Tween(button, MEDIUM, {
            BackgroundTransparency = fill,
            BackgroundColor3 = (hovered and tint) or window._theme.HoverColor,
        })
        Tween(icon, MEDIUM, { ImageTransparency = lit and 0 or 0.25 })
    end

    button.MouseEnter:Connect(function()
        hovered = true
        render()
    end)
    button.MouseLeave:Connect(function()
        hovered = false
        Tween(scale, POP, { Scale = 1 })
        render()
    end)
    button.MouseButton1Down:Connect(function()
        Tween(scale, FAST, { Scale = 0.88 })
    end)
    button.MouseButton1Up:Connect(function()
        Tween(scale, POP, { Scale = 1 })
    end)

    window:_onThemeChanged(button, render)

    return button, {
        SetActive = function(value: boolean)
            active = value
            render()
        end,
        SetImage = function(newImage: string)
            ApplyIcon(icon, newImage)
        end,
    }
end

local Category = {}
Category.__index = Category

-- every component ends here: flags, search, OnChanged, DependsOn
function Category:_register(api: any, config: {[string]: any}?)
    local window = self._window
    local holder = api._holder
    local cfg = config or {}
    local listeners, dependents = {}, {}
    local booting = true

    local function refreshSearch()
        if not window._unloaded and window._searchInput and window._searchInput.Text ~= "" then
            window:_runSearch()
        end
    end

    self._components = self._components or {}
    api._category = self
    api._window = window
    api._dependents = dependents
    api._wanted = holder == nil or holder.Visible
    api._userVisible = api._wanted
    api._flag = api._flag or cfg.Flag
    api._searchDescription = api._searchDescription or cfg.Description or ""

    if api._flag then
        local flags = window._flags or {}
        window._flags = flags
        if flags[api._flag] then
            warn("[Nexo] duplicate flag:", api._flag)
        end
        flags[api._flag] = api
        if api.Get then
            local ok, value = pcall(api.Get, api)
            if ok then
                api._defaultValue = value
            end
        end
    end

    -- whatever hangs off this value hears about every change, silent ones included
    local function changed()
        for _, sync in ipairs(dependents) do
            sync()
        end
    end

    local callback = cfg.Callback
    cfg.Callback = function(...)
        changed()
        for _, listener in ipairs(listeners) do
            task.spawn(listener, ...)
        end
        if callback then
            callback(...)
        end
    end
    if callback and not api.Get and not cfg.Confirm then
        api._run = cfg.Callback -- a plain button, search can fire it directly
    end

    function api:OnChanged(listener: (...any) -> ())
        table.insert(listeners, listener)
        return function()
            local index = table.find(listeners, listener)
            if index then
                table.remove(listeners, index)
            end
        end
    end

    local set = api.Set
    if set then
        api.Set = function(...)
            set(...)
            changed()
        end
    end

    local setVisible = api.SetVisible
    local function show()
        local visible = api._wanted and api._depOK ~= false
        if visible == api._userVisible then
            return
        end
        api._userVisible = visible
        if not booting then
            self._animateUntil = os.clock() + 0.1 -- the card follows with a tween
        end
        if setVisible then
            setVisible(api, visible)
        elseif holder then
            holder.Visible = visible
        end
        changed()
        refreshSearch()
    end
    api.SetVisible = function(_, visible: boolean)
        api._wanted = visible == true
        show()
    end

    -- DependsOn = other | "flag" | { other, value }: shown only while the other one is on
    -- (or equals / contains value), and hidden together with it
    local rule = cfg.DependsOn
    if rule ~= nil then
        local source, want = rule, nil
        if type(rule) == "table" and rule.Get == nil then
            source, want = rule[1], rule[2]
        end
        if type(source) == "string" then
            source = window._flags and window._flags[source]
        end
        if type(source) == "table" and source.Get and source._dependents then
            local function sync()
                local ok, value = pcall(source.Get, source)
                local met = ok and source._userVisible ~= false
                if met and want ~= nil then
                    if type(value) == "table" then
                        met = table.find(value, want) ~= nil
                    else
                        met = value == want
                    end
                elseif met and type(value) == "table" then
                    met = next(value) ~= nil
                elseif met then
                    met = value ~= nil and value ~= false
                end
                if met ~= api._depOK then
                    api._depOK = met
                    show()
                end
            end
            table.insert(source._dependents, sync)
            api._unlink = function()
                local index = table.find(source._dependents, sync)
                if index then
                    table.remove(source._dependents, index)
                end
            end
            sync()
        else
            warn("[Nexo] DependsOn has nothing to follow:", tostring(api._searchTitle))
        end
    end

    for method, field in pairs({ SetTitle = "_searchTitle", SetDescription = "_searchDescription" }) do
        local original = api[method]
        if original then
            api[method] = function(object, text: string)
                api[field] = text
                original(object, text)
                refreshSearch()
            end
        end
    end

    local destroy = api.Destroy
    api.Destroy = function(object)
        local index = table.find(self._components, api)
        if index then
            table.remove(self._components, index)
        end
        if api._flag and window._flags and window._flags[api._flag] == api then
            window._flags[api._flag] = nil
        end
        if cfg.Group then
            local group = window:_getToggleGroup(cfg.Group)
            local slot = table.find(group, api)
            if slot then
                table.remove(group, slot)
            end
        end
        if api._unlink then
            api._unlink()
        end
        table.clear(listeners)
        table.clear(dependents)
        if destroy then
            destroy(object)
        elseif holder then
            holder:Destroy()
        end
        refreshSearch()
    end

    if cfg.Tooltip and holder then
        window:AttachTooltip(holder:FindFirstChild("TopBar") or holder, cfg.Tooltip)
    end
    if cfg.Visible == false then
        api:SetVisible(false)
    end

    table.insert(self._components, api)
    booting = false
    if window._searchInput and window._searchInput.Text ~= "" then
        task.defer(refreshSearch)
    end
    return api
end

function Category:_recalcHeight(animate: boolean?)
    if self._collapsed or not self._visible then
        return
    end

    local content = self.ListLayout.AbsoluteContentSize.Y
    if self._floatCap then
        content = math.min(content, self._floatCap)
    end
    local target = UDim2.new(1, 0, 0, CAT_CHROME + content)
    local running = self._heightTween ~= nil
        and self._heightTween.PlaybackState == Enum.PlaybackState.Playing

    if self._heightTween then
        self._heightTween:Cancel()
        self._heightTween = nil
    end

    if animate or running then
        self._heightTween = Tween(self.Root, MEDIUM, { Size = target })
    else
        self.Root.Size = target
    end
end

function Category:SetTitle(text: string)
    self.Title.Text = text
end

function Category:SetVisible(visible: boolean)
    self._visible = visible
    self.Root.Visible = visible
end

function Category:SetCollapsed(collapsed: boolean, animate: boolean?)
    self._collapsed = collapsed
    local info = animate == false and INSTANT or MEDIUM

    Tween(self.CollapseBtn, info, { Rotation = collapsed and -90 or 0 })
    Tween(self.Divider, info, { BackgroundTransparency = collapsed and 1 or 0.93 })

    if self._heightTween then
        self._heightTween:Cancel()
        self._heightTween = nil
    end

    if collapsed then
        self._heightTween = Tween(self.Root, info, { Size = UDim2.new(1, 0, 0, CAT_HEADER) })
    else
        self:_recalcHeight(animate ~= false)
    end
end

local FLOAT_W = 300
local FLOAT_MAX_H = 460
local FLOAT_MARGIN = 8
local FLOAT_GAP = 8
local FLOAT_OUT = 0.62
local FLOAT_IN = 0.58
local FLOAT_ARC = 14
local FLOAT_HOVER = 12
local FLOAT_FADE = TweenInfo.new(FLOAT_IN, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

local function SetFloatShadow(cat, height: number, fade: number)
    local ambient, contact = cat._floatAmbient, cat._floatContact
    if ambient then
        ambient.BlurRadius = UDim.new(0, 26 + 22 * height)
        ambient.Offset = UDim2.fromOffset(0, 9 + 16 * height)
        ambient.Transparency = 1 - (0.5 - 0.12 * height) * fade
    end
    if contact then
        contact.Transparency = 1 - 0.3 * fade
    end
end

local function FloatGhost(window, slot: Frame)
    local accent = window._theme.Accent
    local ghost = Create("Frame", {
        Name = "Ghost",
        BackgroundColor3 = accent,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Parent = slot,
    })
    ApplyCorner(ghost, 8)
    local stroke = Create("UIStroke", { Color = accent, Transparency = 1, Parent = ghost })
    return ghost, stroke
end

local function FloatSpring(t: number): number
    local k, w = 11, 9
    return 1 - math.exp(-k * t) * (math.cos(w * t) + (k / w) * math.sin(w * t))
end

local function FloatSettle(t: number): number
    local k = 16
    local function f(x: number): number
        return 1 - math.exp(-k * x) * (1 + k * x)
    end
    return f(t) / f(FLOAT_IN)
end

local function FloatEase(alpha: number): number
    return TweenService:GetValue(math.clamp(alpha, 0, 1), Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
end

local function FloatCap(window): number
    local viewY = window.ScreenGui.AbsoluteSize.Y
    return math.max(math.min(FLOAT_MAX_H, viewY - 80) - CAT_CHROME, 80)
end

local function ClampFloat(window, x: number, y: number, w: number, h: number): (number, number)
    local view = window.ScreenGui.AbsoluteSize
    local m = FLOAT_MARGIN
    return math.clamp(x, m, math.max(view.X - w - m, m)),
        math.clamp(y, m, math.max(view.Y - h - m, m))
end

local function RaiseFloat(window, cat)
    local list = window._floats
    local index = table.find(list, cat)
    if index and index ~= #list then
        table.remove(list, index)
        table.insert(list, cat)
    end
    for i, other in ipairs(list) do
        if other._float then
            other._float.ZIndex = 50 + i
        end
    end
end

local function EnsureFloatInput(window)
    if window._floatReady then
        return
    end
    window._floatReady = true
    window._floats = window._floats or {}

    window:_connect(UserInputService.InputChanged, function(input)
        local drag = window._floatDrag
        if not drag then
            return
        end
        local isMouse = drag.input.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement
        if not isMouse and input ~= drag.input then
            return
        end

        local cat = drag.cat
        local panel = cat._float
        if not panel or cat._flight then
            window._floatDrag = nil
            return
        end

        local delta = input.Position - drag.start
        if not cat._dragged and math.abs(delta.X) + math.abs(delta.Y) < 5 then
            return
        end
        cat._dragged = true

        local size = cat.Root.AbsoluteSize
        local x, y = ClampFloat(window, drag.x + delta.X, drag.y + delta.Y, size.X, size.Y)
        Tween(panel, DRAG, { Position = UDim2.fromOffset(x, y) })
    end)

    window:_connect(UserInputService.InputEnded, function(input)
        local drag = window._floatDrag
        if drag and (input.UserInputType == Enum.UserInputType.MouseButton1 or input == drag.input) then
            window._floatDrag = nil
        end
    end)

    window:_connect(window.ScreenGui:GetPropertyChangedSignal("AbsoluteSize"), function()
        for _, cat in ipairs(window._floats) do
            cat._floatCap = FloatCap(window)
            cat:_recalcHeight(false)
            local panel = cat._float
            if panel and not cat._flight then
                local size = cat.Root.AbsoluteSize
                local x, y = ClampFloat(window, panel.Position.X.Offset, panel.Position.Y.Offset, size.X, size.Y)
                panel.Position = UDim2.fromOffset(x, y)
            end
        end
    end)
end

local function BeginFloatDrag(cat, input: InputObject)
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end
    cat._dragged = false

    local window, panel = cat._window, cat._float
    if not cat._detached or cat._flight or not panel then
        return
    end
    RaiseFloat(window, cat)
    window._floatDrag = {
        cat = cat,
        input = input,
        start = input.Position,
        x = panel.Position.X.Offset,
        y = panel.Position.Y.Offset,
    }
end

local function RunFlight(cat, duration: number, step: (t: number, alpha: number) -> (), done: () -> ())
    local window = cat._window
    local started = os.clock()
    local conn: RBXScriptConnection
    cat._flight = true
    conn = RunService.Heartbeat:Connect(function()
        if window._unloaded or not cat.Root.Parent then
            conn:Disconnect()
            cat._flight = nil
            return
        end
        local t = os.clock() - started
        if t < duration then
            step(t, t / duration)
        else
            conn:Disconnect()
            step(duration, 1)
            cat._flight = nil
            done()
        end
    end)
end

function Category:IsDetached(): boolean
    return self._detached == true
end

function Category:Detach()
    local window = self._window
    local root = self.Root
    local column = root.Parent
    if self._detached or self._flight or window._unloaded or not column or not self._visible then
        return
    end
    EnsureFloatInput(window)

    local gui = window.ScreenGui
    local origin = gui.AbsolutePosition
    local live = IsShown(root) and window._shown and not window._minimized

    for _, component in ipairs(self._components or {}) do
        local holder = component._holder
        if holder and holder.Parent then
            holder.Visible = component._userVisible ~= false
        end
    end
    root.Visible = true
    root.Active = true

    local startPos = root.AbsolutePosition - origin
    local startW = root.AbsoluteSize.X
    local slotH = root.Size.Y.Offset

    self._floatCap = FloatCap(window)
    local height = self._collapsed and CAT_HEADER
        or (CAT_CHROME + math.min(self.ListLayout.AbsoluteContentSize.Y, self._floatCap))

    local view = gui.AbsoluteSize
    local mp = window.Main.AbsolutePosition - origin
    local ms = window.Main.AbsoluteSize
    local goalX
    if mp.X + ms.X + 14 + FLOAT_W + FLOAT_MARGIN <= view.X then
        goalX = mp.X + ms.X + 14
    elseif mp.X - 14 - FLOAT_W >= FLOAT_MARGIN then
        goalX = mp.X - 14 - FLOAT_W
    else
        goalX = view.X - FLOAT_W - 24
    end
    local goalY = live and startPos.Y or (mp.Y + TOPBAR_H)

    for _ = 1, 6 do
        local bumped = false
        for _, other in ipairs(window._floats) do
            local p = other._float and other._float.Position
            if p and math.abs(p.X.Offset - goalX) < 24 and math.abs(p.Y.Offset - goalY) < 36 then
                goalX, goalY = p.X.Offset + 20, p.Y.Offset + 40
                bumped = true
            end
        end
        if not bumped then
            break
        end
    end
    goalX, goalY = ClampFloat(window, goalX, goalY, FLOAT_W, height)

    if not live then
        startPos = Vector2.new(goalX, goalY + 18)
        startW = FLOAT_W
    end

    local slot = Create("Frame", {
        Name = "DetachedSlot",
        BackgroundTransparency = 1,
        LayoutOrder = root.LayoutOrder,
        Size = UDim2.new(1, 0, 0, slotH),
        Parent = column,
    })
    local ghost, ghostStroke = FloatGhost(window, slot)
    ghost.BackgroundTransparency = 0.9
    ghostStroke.Transparency = 0.3
    Tween(ghost, MEDIUM, { BackgroundTransparency = 1 })
    Tween(ghostStroke, MEDIUM, { Transparency = 1 })

    local panel = Create("Frame", {
        Name = "FloatPanel",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(startPos.X, startPos.Y),
        Size = UDim2.fromOffset(startW, 0),
        Parent = gui,
    })
    root.Parent = panel
    root.Position = UDim2.new()

    self._detached = true
    self._float = panel
    self._slot = slot
    table.insert(window._floats, self)
    RaiseFloat(window, self)

    if not self._scrollEntry then
        self._scrollEntry = window:_addScroll(self.ContainerScroll)
    end
    self:_recalcHeight(true)
    if self._syncDetachIcon then
        self._syncDetachIcon()
    end

    self._floatSizeConn = root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        local drag = window._floatDrag
        if self._flight or (drag and drag.cat == self) then
            return
        end
        local size = root.AbsoluteSize
        local px, py = panel.Position.X.Offset, panel.Position.Y.Offset
        local x, y = ClampFloat(window, px, py, size.X, size.Y)
        if x ~= px or y ~= py then
            panel.Position = UDim2.fromOffset(x, y)
        end
    end)

    local theme = window._theme
    local black = Color3.new(0, 0, 0)
    Tween(root, MEDIUM, { BackgroundTransparency = 0.04 })
    if self.Stroke then
        self.Stroke.Color = theme.Accent
        self.Stroke.Transparency = 0.3
        Tween(self.Stroke, SLOW, { Color = theme.Stroke, Transparency = 0.88 })
    end
    self._floatContact = AddShadow(root, {
        Name = "FloatShadow",
        BlurRadius = UDim.new(0, 3),
        Offset = UDim2.fromOffset(0, 1),
        Color = black,
        Transparency = 1,
        ShowBehindParent = false,
        ZIndex = -1,
    })
    self._floatAmbient = AddShadow(root, {
        Name = "FloatShadow",
        BlurRadius = UDim.new(0, 26),
        Offset = UDim2.fromOffset(0, 9),
        Color = black,
        Transparency = 1,
        ShowBehindParent = false,
        ZIndex = -2,
    })

    local launch = 0.05

    RunFlight(self, FLOAT_OUT, function(t, alpha)
        local s = FloatSpring(math.max(t - launch, 0))
        local lift = math.sin(math.pi * (1 - (1 - alpha) ^ 2))
        panel.Position = UDim2.fromOffset(
            startPos.X + (goalX - startPos.X) * s,
            startPos.Y + (goalY - startPos.Y) * s - FLOAT_ARC * lift
        )
        panel.Size = UDim2.fromOffset(startW + (FLOAT_W - startW) * FloatEase(alpha), 0)
        SetFloatShadow(self, lift, math.min(t / 0.14, 1))

        local space = (slotH + FLOAT_GAP) * (1 - FloatEase(alpha * 1.8))
        if space > FLOAT_GAP then
            slot.Size = UDim2.new(1, 0, 0, space - FLOAT_GAP)
        elseif slot.Visible then
            slot.Visible = false
        end
    end, function()
        panel.Position = UDim2.fromOffset(goalX, goalY)
        panel.Size = UDim2.fromOffset(FLOAT_W, 0)
        SetFloatShadow(self, 0, 1)
        slot.Visible = false
        ghost:Destroy()
    end)
end

function Category:Dock()
    local window = self._window
    local root, panel, slot = self.Root, self._float, self._slot
    if not self._detached or self._flight or window._unloaded
        or not panel or not slot or not slot.Parent then
        return
    end
    local column = slot.Parent
    local gui = window.ScreenGui

    if window._floatDrag and window._floatDrag.cat == self then
        window._floatDrag = nil
    end
    if self._floatSizeConn then
        self._floatSizeConn:Disconnect()
        self._floatSizeConn = nil
    end

    if window._searchInput and window._searchInput.Text ~= "" then
        window._searchInput.Text = ""
    end
    if not window._shown then
        window:Show()
    end
    if window._minimized and window._toggleMinimize then
        window._toggleMinimize()
    end
    local tab = self._tab
    if tab == window._settingsTab then
        if not window._settingsOpen then
            window:OpenSettings()
        end
    elseif tab and (window._activeTab ~= tab or window._settingsOpen) then
        window:SelectTab(tab)
    end

    self._floatCap = nil
    self:_recalcHeight(true)
    slot.Size = UDim2.new(1, 0, 0, 0)
    slot.Visible = true

    local ghost, ghostStroke = FloatGhost(window, slot)
    Tween(ghost, MEDIUM, { BackgroundTransparency = 0.93 })
    Tween(ghostStroke, MEDIUM, { Transparency = 0.5 })

    local theme = window._theme
    Tween(root, FLOAT_FADE, { BackgroundTransparency = 0.2 })
    if self.Stroke then
        Tween(self.Stroke, FAST, { Color = theme.Accent, Transparency = 0.45 })
    end

    local fromPos = panel.AbsolutePosition - gui.AbsolutePosition
    local fromW = panel.AbsoluteSize.X
    local scrolled = false

    RunFlight(self, FLOAT_IN, function(t, alpha)
        if not slot.Parent then
            return
        end

        local travel = TweenService:GetValue(
            math.min(alpha / 0.86, 1), Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
        local lift, landing = 1, 0
        if alpha < 0.3 then
            lift = TweenService:GetValue(alpha / 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        elseif alpha > 0.7 then
            landing = (alpha - 0.7) / 0.3
            lift = 1 - TweenService:GetValue(landing, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        end

        local target = slot.AbsolutePosition - gui.AbsolutePosition
        local targetW = slot.AbsoluteSize.X
        if targetW < 40 then
            targetW = fromW
        end
        panel.Position = UDim2.fromOffset(
            fromPos.X + (target.X - fromPos.X) * travel,
            fromPos.Y + (target.Y - fromPos.Y) * travel - FLOAT_HOVER * lift
        )
        panel.Size = UDim2.fromOffset(fromW + (targetW - fromW) * travel, 0)
        SetFloatShadow(self, lift, 1 - landing)

        local space = (root.Size.Y.Offset + FLOAT_GAP) * FloatEase(alpha / 0.65)
        slot.Size = UDim2.new(1, 0, 0, math.max(space - FLOAT_GAP, 0))

        if not scrolled and t > 0.05 and column:IsA("ScrollingFrame") then
            scrolled = true
            local scale = math.max(window._scale and window._scale.Scale or 1, 0.01)
            local top = (slot.AbsolutePosition.Y - column.AbsolutePosition.Y) / scale + column.CanvasPosition.Y
            local viewH = column.AbsoluteWindowSize.Y / scale
            local height = self._collapsed and CAT_HEADER
                or (CAT_CHROME + self.ListLayout.AbsoluteContentSize.Y)
            local current = column.CanvasPosition.Y
            local goal = current
            if top - 6 < current then
                goal = top - 6
            elseif top + height + 10 > current + viewH then
                goal = math.min(top - 6, top + height + 10 - viewH)
            end
            goal = math.max(goal, 0)
            if math.abs(goal - current) > 1 then
                Tween(column, MEDIUM, { CanvasPosition = Vector2.new(0, goal) })
            end
        end
    end, function()
        root.Parent = column
        root.Position = UDim2.new()
        slot:Destroy()
        panel:Destroy()

        self._detached = false
        self._float = nil
        self._slot = nil
        local index = table.find(window._floats, self)
        if index then
            table.remove(window._floats, index)
        end

        if self._floatContact then
            self._floatContact:Destroy()
            self._floatContact = nil
        end
        if self._floatAmbient then
            self._floatAmbient:Destroy()
            self._floatAmbient = nil
        end

        root.BackgroundTransparency = 0.2
        if self.Stroke then
            local t = window._theme
            self.Stroke.Color = t.Accent
            self.Stroke.Transparency = 0.2
            Tween(self.Stroke, SLOW, { Color = t.Stroke, Transparency = 0.93 })
        end

        local header, holder = self.Header, self.Holder
        if header and holder then
            header.Position = UDim2.fromOffset(0, 3)
            holder.Position = UDim2.fromOffset(0, CAT_HEADER + 3)
            Tween(header, POP, { Position = UDim2.fromOffset(0, 0) })
            Tween(holder, POP, { Position = UDim2.fromOffset(0, CAT_HEADER) })
        end

        self:_recalcHeight(false)
        if self._syncDetachIcon then
            self._syncDetachIcon()
        end
        if window._searchInput and window._searchInput.Text ~= "" then
            window:_runSearch()
        end
    end)
end

function Category:Destroy()
    local window = self._window

    -- components own input connections and keybind entries, they go first
    for _, component in ipairs(table.clone(self._components)) do
        if component.Destroy then
            pcall(component.Destroy, component)
        end
    end
    if self._floatSizeConn then
        self._floatSizeConn:Disconnect()
        self._floatSizeConn = nil
    end
    if window._floatDrag and window._floatDrag.cat == self then
        window._floatDrag = nil
    end
    for _, list in ipairs({ window._floats or {}, self._tab._categories }) do
        local index = table.find(list, self)
        if index then
            table.remove(list, index)
        end
    end

    self.Root:Destroy()
    if self._slot then
        self._slot:Destroy()
    end
    if self._float then
        self._float:Destroy()
    end
    self._detached = false
end

-- tab

local Tab = {}
Tab.__index = Tab

function Tab:AddCategory(config: {
    Title: string?,
    Icon: (string | number)?,
    Side: string?,
    Collapsed: boolean?,
    Locked: boolean?,
    })
    config = table.clone(config or {})
    local window = self._window
    local theme = window._theme
    local side = config.Side == "Right" and self.Section2 or self.Section1

    local cat = setmetatable({}, Category)
    cat._window = window
    cat._tab = self
    cat._collapsed = false
    cat._locked = false
    cat._visible = true
    cat._components = {}

    local root = Create("Frame", {
        Name = "Category",
        LayoutOrder = #self._categories + 1,
        BackgroundColor3 = theme.CategoryBackground,
        BackgroundTransparency = 0.2,
        ClipsDescendants = true,
        Size = UDim2.new(1, 0, 0, CAT_HEADER),
        Parent = side,
    })
    ApplyCorner(root, 8)
    local rootStroke = Create("UIStroke", { Color = theme.Stroke, Transparency = 0.93, Parent = root })
    Shade(root, 0.1)
    TopLight(window, root)
    Shade(rootStroke, 0, 0, 0.6)
    window:_track(root, "BackgroundColor3", "CategoryBackground")
    window:_track(rootStroke, "Color", "Stroke")

    local header = Create("Frame", {
        Name = "TopBar",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, CAT_HEADER),
        Parent = root,
    })

    local iconImage = ResolveIcon(config.Icon)
    local hasIcon = iconImage ~= ""

    local icon = Create("ImageLabel", {
        Name = "CategoryIcon",
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0.5, 0),
        Size = UDim2.fromOffset(15, 15),
        Image = iconImage,
        ImageColor3 = theme.Accent,
        Visible = hasIcon,
        Parent = header,
    })
    window:_trackAccent(icon, function(accent)
        icon.ImageColor3 = accent
    end)

    local title = Create("TextLabel", {
        Name = "CategoryTitle",
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(0, hasIcon and 35 or 12, 0.5, 0),
        Size = UDim2.new(1, -(hasIcon and 100 or 77), 1, 0),
        FontFace = Fonts.Medium,
        Text = config.Title or "Category",
        TextColor3 = theme.TitleText,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Fit = true,
        RichText = true,
        Parent = header,
    })
    window:_track(title, "TextColor3", "TitleText")

    local headerButton = Create("TextButton", {
        Name = "HeaderButton",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 1,
        Parent = header,
    })

    local detachBtn = Create("ImageButton", {
        Name = "DetachButton",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -44, 0.5, 0),
        Size = UDim2.fromOffset(13, 13),
        ImageTransparency = 0.65,
        Visible = config.Detachable ~= false,
        ZIndex = 3,
        Parent = header,
    })
    window:_track(detachBtn, "ImageColor3", "IconColor")

    local collapseBtn = Create("ImageButton", {
        Name = "CollapseCategory",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -19, 0.5, 0),
        Size = UDim2.fromOffset(15, 15),
        Image = ResolveIcon(10709790948),
        ImageTransparency = 0.35,
        ZIndex = 3,
        Parent = header,
    })
    window:_track(collapseBtn, "ImageColor3", "IconColor")

    local divider = Create("Frame", {
        Name = "Divider",
        BackgroundColor3 = theme.Stroke,
        BackgroundTransparency = 0.93,
        Position = UDim2.new(0, 12, 0, CAT_HEADER - 1),
        Size = UDim2.new(1, -24, 0, 1),
        Parent = root,
    })
    window:_track(divider, "BackgroundColor3", "Stroke")

    local containerHolder = Create("Frame", {
        Name = "ContainerHolder",
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Position = UDim2.fromOffset(0, CAT_HEADER),
        Size = UDim2.new(1, 0, 1, -CAT_HEADER),
        Parent = root,
    })

    local containerInner = Create("Frame", {
        Name = "Container",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Parent = containerHolder,
    })
    Pad(containerInner, 3, 5, 5, 5)

    local scroll = Create("ScrollingFrame", {
        Name = "ContainerScroll",
        Active = true,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollingEnabled = false, -- only a popped out card scrolls on its own
        Parent = containerInner,
    })
    local listLayout = Create("UIListLayout", {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = scroll,
    })
    Pad(scroll, 1, 1, 1, 1)

    cat.Root = root
    cat.Title = title
    cat.Icon = icon
    cat.CollapseBtn = collapseBtn
    cat.Divider = divider
    cat.Stroke = rootStroke
    cat.ContainerScroll = scroll
    cat.ListLayout = listLayout
    cat.Header = header
    cat.Holder = containerHolder

    function cat:SetIcon(newIcon: (string | number)?)
        local image = ResolveIcon(newIcon)
        local visible = image ~= ""
        ApplyIcon(icon, image)
        icon.Visible = visible
        local box: any = title.Parent
        box.Position = UDim2.new(0, visible and 35 or 12, 0.5, 0)
        box.Size = UDim2.new(1, -(visible and 100 or 77), 1, 0)
    end

    local function syncDetachIcon()
        local icons = window._detachIcons
        if not icons then
            icons = {
                FirstIcon({ "square-arrow-out-up-right", "external-link", "picture-in-picture-2", "arrow-up-right" }),
                FirstIcon({ "square-arrow-out-down-left", "undo-2", "corner-down-left", "arrow-down-left" }),
            }
            window._detachIcons = icons
        end
        local image = cat._detached and icons[2] or icons[1]
        if image ~= "" then
            ApplyIcon(detachBtn, image)
            detachBtn.Rotation = 0
        else
            detachBtn.Image = ResolveIcon(10709790948)
            detachBtn.Rotation = cat._detached and 45 or 225
        end
    end
    cat._syncDetachIcon = syncDetachIcon
    syncDetachIcon()

    headerButton.InputBegan:Connect(function(input)
        BeginFloatDrag(cat, input)
    end)
    headerButton.MouseButton1Click:Connect(function()
        if cat._dragged then
            cat._dragged = false
            return
        end
        cat:SetCollapsed(not cat._collapsed)
    end)
    collapseBtn.MouseButton1Click:Connect(function()
        cat:SetCollapsed(not cat._collapsed)
    end)

    headerButton.MouseButton2Click:Connect(function()
        local target = not cat._collapsed
        if cat._detached then
            cat:SetCollapsed(target)
            return
        end
        for _, other in ipairs(self._categories) do
            if not other._detached then
                other:SetCollapsed(target)
            end
        end
    end)

    header.MouseEnter:Connect(function()
        Tween(collapseBtn, FAST, { ImageTransparency = 0 })
    end)
    header.MouseLeave:Connect(function()
        Tween(collapseBtn, FAST, { ImageTransparency = 0.35 })
    end)

    detachBtn.MouseEnter:Connect(function()
        Tween(detachBtn, FAST, { ImageTransparency = 0 })
    end)
    detachBtn.MouseLeave:Connect(function()
        Tween(detachBtn, FAST, { ImageTransparency = 0.65 })
    end)
    detachBtn.MouseButton1Click:Connect(function()
        if cat._detached then
            cat:Dock()
        else
            cat:Detach()
        end
    end)
    window:AttachTooltip(detachBtn, function()
        return cat._detached and "Put back into the window" or "Pop out of the window"
    end)

    listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        cat:_recalcHeight(os.clock() < (cat._animateUntil or 0))
    end)

    cat:SetCollapsed(config.Collapsed or false, false)

    table.insert(self._categories, cat)
    return cat
end

-- window

local Window = {}
Window.__index = Window

local function NormalizeSearchText(value: any): string
    local text = tostring(value or "")

    text = string.gsub(text, "<[^>]->", "")
    return string.lower(text)
end

function Window:_getSearchTarget()
    if self._settingsOpen then
        return self._settingsTab
    end

    return self._activeTab
end

function Window:_runSearch()
    if self._unloaded or not self._searchInput then
        return
    end

    local targetTab = self:_getSearchTarget()
    local query = NormalizeSearchText(self._searchInput.Text)
    local anyMatch = false

    local tabs = table.clone(self._tabs)
    if self._settingsTab then
        table.insert(tabs, self._settingsTab)
    end

    for _, tab in ipairs(tabs) do
        for _, category in ipairs(tab._categories or {}) do
            if category._detached then
                continue
            end
            local categoryMatched = query == ""
                or string.find(NormalizeSearchText(category.Title and category.Title.Text), query, 1, true) ~= nil
            local anyVisible = false

            for _, component in ipairs(category._components or {}) do
                local holder = component._holder
                if holder and holder.Parent then
                    local matched = categoryMatched
                        or string.find(NormalizeSearchText(component._searchTitle), query, 1, true) ~= nil
                        or string.find(NormalizeSearchText(component._searchDescription), query, 1, true) ~= nil
                    local visible = component._userVisible ~= false and matched
                    holder.Visible = visible
                    if visible then
                        anyVisible = true
                    end
                end
            end

            local show = category._visible and (query == "" or categoryMatched or anyVisible)
            category.Root.Visible = show

            if show then
                if tab == targetTab then
                    anyMatch = true
                end
                if not category._collapsed then
                    category:_recalcHeight()
                end
            end
        end
    end

    local others = self:_refreshSearchResults(query, targetTab)

    local emptyLabel = self._emptyLabel
    if emptyLabel then
        local showEmpty = targetTab ~= nil and query ~= "" and not anyMatch
        emptyLabel.Visible = showEmpty
        if showEmpty then
            if others > 0 then
                emptyLabel.Text = string.format('Nothing in this tab for "%s"  -  %d result%s in other tabs',
                    self._searchInput.Text, others, others == 1 and "" or "s")
            else
                emptyLabel.Text = 'No results for "' .. self._searchInput.Text .. '"'
            end
        end
    end
end

function Window:_collectSearchResults(query: string, currentTab: any)
    local results = {}
    if query == "" then
        return results
    end

    -- current tab first, then the rest, settings last
    local tabs = {}
    if currentTab then
        table.insert(tabs, currentTab)
    end
    for _, tab in ipairs(self._tabs) do
        if tab ~= currentTab then
            table.insert(tabs, tab)
        end
    end
    if self._settingsTab and self._settingsTab ~= currentTab then
        table.insert(tabs, self._settingsTab)
    end

    for _, tab in ipairs(tabs) do
        local tabName = tab == self._settingsTab and "Settings" or (tab._title or "Tab")

        for _, category in ipairs(tab._categories or {}) do
            if category._visible then
                local catName = StripTags(category.Title and category.Title.Text)

                if string.find(string.lower(catName), query, 1, true) then
                    table.insert(results, { tab = tab, category = category, title = catName, path = tabName })
                end

                for _, component in ipairs(category._components or {}) do
                    local holder = component._holder
                    if holder and holder.Parent
                        and component._searchable ~= false
                        and component._userVisible ~= false then
                        local title = StripTags(component._searchTitle)
                        if title ~= "" and (
                            string.find(string.lower(title), query, 1, true)
                            or string.find(NormalizeSearchText(component._searchDescription), query, 1, true)
                        ) then
                            table.insert(results, {
                                tab = tab,
                                category = category,
                                component = component,
                                title = title,
                                path = tabName .. "  /  " .. catName,
                            })
                        end
                    end
                end
            end
        end

        if #results >= 40 then
            break
        end
    end

    return results
end

function Window:_syncSearchPanel()
    local panel = self._searchPanel
    if not panel then
        return
    end

    local count = self._searchResults and #self._searchResults or 0
    local open = count > 0
        and (self._searchFocused or self._searchPanelHovered or (self._searchScroll and self._searchScroll.dragging))
        and not self._minimized
    local rows = math.min(count, 7)
    local height = rows * 40 + math.max(rows - 1, 0) * 2 + 12

    self._panelToken = (self._panelToken or 0) + 1
    local token = self._panelToken

    if open then
        panel.Visible = true
        Tween(panel, MEDIUM, { Size = UDim2.fromOffset(300, height) })
    else
        local tween = Tween(panel, FAST, { Size = UDim2.fromOffset(300, 0) })
        tween.Completed:Once(function()
            if token == self._panelToken then
                panel.Visible = false
            end
        end)
    end
end

function Window:_refreshSearchResults(query: string, currentTab: any): number
    local list = self._searchList
    if not list then
        return 0
    end

    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("GuiButton") then
            child:Destroy()
        end
    end

    local results = self:_collectSearchResults(query, currentTab)
    self._searchResults = results

    local theme = self._theme
    local accentHex = ToHex(theme.Accent)
    local chevron = ResolveIcon(10709790948)
    local others = 0

    for index, result in ipairs(results) do
        if result.tab ~= currentTab then
            others += 1
        end

        local plain = result.title
        local rich = EscapeRich(plain)
        local from, to = string.find(string.lower(plain), query, 1, true)
        if from and to then
            rich = EscapeRich(string.sub(plain, 1, from - 1))
                .. '<font color="' .. accentHex .. '">'
                .. EscapeRich(string.sub(plain, from, to))
                .. "</font>"
                .. EscapeRich(string.sub(plain, to + 1))
        end

        local isCategory = result.component == nil

        local row = Create("TextButton", {
            Name = "Result",
            BackgroundColor3 = theme.HoverColor,
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            LayoutOrder = index,
            Size = UDim2.new(1, 0, 0, 40),
            Parent = list,
        })
        ApplyCorner(row, 7)

        local marker = Create("Frame", {
            Name = "Marker",
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = theme.Accent,
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(3, 0),
            Parent = row,
        })
        ApplyCorner(marker, 999)

        Create("TextLabel", {
            Name = "Title",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 5),
            Size = UDim2.new(1, -(isCategory and 104 or 44), 0, 16),
            FontFace = Fonts.Medium,
            RichText = true,
            Text = rich,
            TextColor3 = theme.PrimaryText,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Fit = true,
            Parent = row,
        })
        Create("TextLabel", {
            Name = "Path",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 21),
            Size = UDim2.new(1, -44, 0, 14),
            FontFace = Fonts.Regular,
            Text = result.path,
            TextColor3 = theme.SecondaryText,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            Fit = true,
            Parent = row,
        })

        if isCategory then
            Create("TextLabel", {
                Name = "Kind",
                AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -30, 0, 6),
                Size = UDim2.fromOffset(64, 14),
                FontFace = Fonts.Medium,
                Text = "CATEGORY",
                TextColor3 = theme.SecondaryText,
                TextTransparency = 0.3,
                TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = row,
            })
        end

        local arrow = Create("ImageLabel", {
            Name = "Arrow",
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -4, 0.5, 0),
            Size = UDim2.fromOffset(12, 12),
            Image = chevron,
            ImageColor3 = theme.IconColor,
            ImageTransparency = 1,
            Rotation = -90,
            Parent = row,
        })

        row.MouseEnter:Connect(function()
            Tween(row, FAST, { BackgroundTransparency = math.clamp(self._theme.HoverTransparency - 0.02, 0, 1) })
            Tween(marker, MEDIUM, { Size = UDim2.fromOffset(3, 18) })
            Tween(arrow, MEDIUM, { ImageTransparency = 0.3, Position = UDim2.new(1, -10, 0.5, 0) })
        end)
        row.MouseLeave:Connect(function()
            Tween(row, FAST, { BackgroundTransparency = 1 })
            Tween(marker, MEDIUM, { Size = UDim2.fromOffset(3, 0) })
            Tween(arrow, MEDIUM, { ImageTransparency = 1, Position = UDim2.new(1, -4, 0.5, 0) })
        end)
        row.MouseButton1Click:Connect(function()
            self:_reveal(result)
        end)

        -- toggles and plain buttons work straight from the list, the row still jumps there
        local component = result.component
        local quick: any = nil
        if component and component._configKind == "toggle" then
            quick = Create("TextButton", {
                Name = "Switch",
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = theme.Stroke,
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.fromOffset(26, 14),
                ZIndex = 3,
                Parent = row,
            })
            ApplyCorner(quick, 999)
            local dot = Create("Frame", {
                Name = "Knob",
                AnchorPoint = Vector2.new(0, 0.5),
                Size = UDim2.fromOffset(10, 10),
                Parent = quick,
            })
            ApplyCorner(dot, 999)

            local function paint(info: TweenInfo)
                local t, on = self._theme, component:Get() == true
                Tween(quick, info, {
                    BackgroundColor3 = on and t.Accent or t.Stroke,
                    BackgroundTransparency = on and 0 or 0.88,
                })
                Tween(dot, info, {
                    AnchorPoint = Vector2.new(on and 1 or 0, 0.5),
                    Position = on and UDim2.new(1, -2, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
                    BackgroundColor3 = on and t.ToggleKnobActive or t.ToggleKnob,
                })
            end
            paint(INSTANT)
            -- follows the real toggle, whoever flips it
            row.Destroying:Connect(component:OnChanged(function()
                if quick.Parent then
                    paint(MEDIUM)
                end
            end))
            quick.MouseButton1Click:Connect(function()
                component:Set(not component:Get())
            end)
        elseif component and component._run then
            quick = Create("TextButton", {
                Name = "Run",
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = theme.Accent,
                BackgroundTransparency = 0.86,
                Position = UDim2.new(1, -8, 0.5, 0),
                Size = UDim2.fromOffset(36, 20),
                FontFace = Fonts.Medium,
                Text = "Run",
                TextColor3 = theme.Accent,
                TextSize = 11,
                ZIndex = 3,
                Parent = row,
            })
            ApplyCorner(quick, 6)
            quick.MouseEnter:Connect(function()
                Tween(quick, FAST, { BackgroundTransparency = 0.74 })
            end)
            quick.MouseLeave:Connect(function()
                Tween(quick, FAST, { BackgroundTransparency = 0.86 })
            end)
            quick.MouseButton1Click:Connect(function()
                task.spawn(component._run)
                quick.BackgroundTransparency = 0.45
                Tween(quick, SLOW, { BackgroundTransparency = 0.74 })
            end)
        end
        arrow.Visible = quick == nil
    end

    -- the list is rebuilt whenever a component changes, only a new query sends it back up
    if query ~= self._resultsQuery then
        self._resultsQuery = query
        list.CanvasPosition = Vector2.new(0, 0)
    end
    self:_syncSearchPanel()
    return others
end

function Window:_highlight(target: GuiObject)
    if not target or not target.Parent or target:FindFirstChildOfClass("UIListLayout") then
        return
    end

    local previous = target:FindFirstChild("SearchPulse")
    if previous then
        previous:Destroy()
    end

    local accent = self._theme.Accent
    local corner = target:FindFirstChildOfClass("UICorner")
    local radius = corner and corner.CornerRadius.Offset or 8

    local pulse = Create("Frame", {
        Name = "SearchPulse",
        BackgroundColor3 = accent,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = 40,
        Parent = target,
    })
    Create("UICorner", { CornerRadius = UDim.new(0, math.max(radius - 1, 0)), Parent = pulse })

    local sweep = Create("UIGradient", {
        Rotation = 18,
        Offset = Vector2.new(-0.7, 0),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.75),
            NumberSequenceKeypoint.new(0.5, 0),
            NumberSequenceKeypoint.new(1, 0.75),
        }),
        Parent = pulse,
    })
    local ring = Create("UIStroke", { Color = accent, Thickness = 1, Transparency = 1, Parent = pulse })

    local fadeIn = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local glide = TweenInfo.new(1.05, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
    local fadeOut = TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    Tween(pulse, fadeIn, { BackgroundTransparency = 0.78 })
    Tween(ring, fadeIn, { Transparency = 0.1 })
    Tween(sweep, glide, { Offset = Vector2.new(0.7, 0) })

    task.delay(1.15, function()
        if not pulse.Parent then
            return
        end
        Tween(pulse, fadeOut, { BackgroundTransparency = 1 })
        Tween(ring, fadeOut, { Transparency = 1 }).Completed:Once(function()
            pulse:Destroy()
        end)
    end)
end

function Window:_reveal(result)
    self._searchPanelHovered = false
    if self._searchInput then
        self._searchInput.Text = ""
    end
    self:_syncSearchPanel()

    if result.tab == self._settingsTab then
        self:OpenSettings()
    elseif result.tab ~= self._activeTab or self._settingsOpen then
        self:SelectTab(result.tab)
    end

    local category = result.category
    if category._collapsed then
        category:SetCollapsed(false)
    end

    local target = (result.component and result.component._holder) or category.Root

    task.delay(0.34, function()
        if self._unloaded or not target or not target.Parent then
            return
        end

        local column = category.Root.Parent
        if column and column:IsA("ScrollingFrame") then
            local scale = math.max(self._scale and self._scale.Scale or 1, 0.01)
            local y = (target.AbsolutePosition.Y - column.AbsolutePosition.Y) / scale
                + column.CanvasPosition.Y - 48
            Tween(column, MEDIUM, { CanvasPosition = Vector2.new(0, math.max(y, 0)) })
        end

        self:_highlight(target)
    end)
end

function Window:_track(instance: Instance, property: string, themeKey: string)
    table.insert(self._themed, { inst = instance, prop = property, key = themeKey })
    return instance
end

function Window:_onThemeChanged(inst: Instance, fn: () -> ())
    self._themeRefreshers = self._themeRefreshers or {}
    table.insert(self._themeRefreshers, { inst = inst, fn = fn })
    return inst
end

function Window:_trackAccent(inst: Instance, apply: (color: Color3) -> ())
    self._accentObjects = self._accentObjects or {}
    table.insert(self._accentObjects, { inst = inst, apply = apply })
    pcall(apply, self._theme.Accent)
    return inst
end

-- calls fn for every entry whose instance is still in the tree and drops the rest.
-- walks backwards, so anything registered from inside fn survives
local function sweepLive(list, fn)
    for index = #list, 1, -1 do
        local entry = list[index]
        if entry.inst.Parent then
            pcall(fn, entry)
        else
            table.remove(list, index)
        end
    end
end

function Window:_queueTheme()
    if self._themeQueued then
        return
    end
    self._themeQueued = true
    task.defer(function()
        self._themeQueued = false
        if not self._unloaded then
            self:ApplyTheme()
        end
    end)
end

function Window:ApplyTheme()
    local theme = self._theme
    sweepLive(self._themed, function(entry)
        local value = theme[entry.key]
        if value ~= nil then
            entry.inst[entry.prop] = value
        end
    end)
    sweepLive(self._themeRefreshers or {}, function(entry)
        entry.fn()
    end)
end

function Window:SetAccent(color: Color3)
    self._theme.Accent = color
    sweepLive(self._accentObjects or {}, function(entry)
        entry.apply(color)
    end)
    self:_queueTheme()
    self:_updateNav()
end

local function rgb(r, g, b)
    return Color3.fromRGB(r, g, b)
end

local function Preset(overrides)
    local t = table.clone(DefaultTheme)
    for k, v in pairs(overrides) do
        t[k] = v
    end
    return t
end

local ThemePresets = {
    Default = DefaultTheme,

    Dark = Preset({
        Accent = rgb(130, 140, 248),
        WindowBackground = rgb(20, 20, 22), CategoryBackground = rgb(30, 30, 33),
        GradientTop = rgb(34, 34, 38), GradientBottom = rgb(26, 26, 29), SliderEmpty = rgb(52, 52, 58),
        TitleText = rgb(240, 240, 243), PrimaryText = rgb(230, 230, 235), SecondaryText = rgb(145, 145, 155),
    }),

    Light = Preset({
        Accent = rgb(79, 110, 247),
        WindowBackground = rgb(244, 245, 248), CategoryBackground = rgb(232, 234, 239),
        GradientTop = rgb(250, 250, 252), GradientBottom = rgb(255, 255, 255), SliderEmpty = rgb(208, 212, 222),
        Stroke = rgb(15, 20, 35), MainStroke = rgb(15, 20, 35),
        TitleText = rgb(22, 24, 32), PrimaryText = rgb(30, 33, 43), SecondaryText = rgb(100, 105, 120),
        NavText = rgb(40, 44, 58), IconColor = rgb(55, 60, 78),
        ToggleKnob = rgb(150, 155, 170), ToggleKnobActive = rgb(255, 255, 255),
        HolderColor = rgb(20, 25, 40), HolderTransparency = 0.96,
        HoverColor = rgb(20, 25, 40), HoverTransparency = 0.94,
    }),

    Midnight = Preset({
        Accent = rgb(132, 112, 255),
        WindowBackground = rgb(13, 14, 26), CategoryBackground = rgb(22, 24, 42),
        GradientTop = rgb(26, 28, 48), GradientBottom = rgb(18, 19, 34), SliderEmpty = rgb(40, 43, 70),
        TitleText = rgb(232, 230, 255), PrimaryText = rgb(222, 220, 245), SecondaryText = rgb(138, 138, 175),
        NavText = rgb(210, 208, 240), ToggleKnob = rgb(150, 150, 190),
    }),

    Amoled = Preset({
        Accent = rgb(16, 185, 129),
        WindowBackground = rgb(0, 0, 0), CategoryBackground = rgb(12, 12, 12),
        GradientTop = rgb(16, 16, 16), GradientBottom = rgb(10, 10, 10), SliderEmpty = rgb(38, 38, 38),
        TitleText = rgb(245, 245, 245), PrimaryText = rgb(235, 235, 235), SecondaryText = rgb(140, 140, 140),
    }),

    Ocean = Preset({
        Accent = rgb(20, 184, 166),
        WindowBackground = rgb(11, 22, 26), CategoryBackground = rgb(17, 34, 40),
        GradientTop = rgb(20, 40, 47), GradientBottom = rgb(14, 28, 33), SliderEmpty = rgb(32, 58, 66),
        TitleText = rgb(228, 244, 244), PrimaryText = rgb(220, 238, 238), SecondaryText = rgb(125, 160, 165),
        NavText = rgb(205, 228, 230), ToggleKnob = rgb(140, 172, 176),
    }),

    Rose = Preset({
        Accent = rgb(235, 111, 146),
        WindowBackground = rgb(25, 23, 36), CategoryBackground = rgb(38, 35, 58),
        GradientTop = rgb(38, 35, 58), GradientBottom = rgb(31, 29, 46), SliderEmpty = rgb(64, 61, 82),
        TitleText = rgb(224, 222, 244), PrimaryText = rgb(224, 222, 244), SecondaryText = rgb(144, 140, 170),
        NavText = rgb(210, 207, 235), ToggleKnob = rgb(160, 156, 190),
    }),

    Nord = Preset({
        Accent = rgb(94, 129, 172),
        WindowBackground = rgb(46, 52, 64), CategoryBackground = rgb(59, 66, 82),
        GradientTop = rgb(67, 76, 94), GradientBottom = rgb(59, 66, 82), SliderEmpty = rgb(76, 86, 106),
        TitleText = rgb(236, 239, 244), PrimaryText = rgb(229, 233, 240), SecondaryText = rgb(160, 170, 190),
        NavText = rgb(216, 222, 233), ToggleKnob = rgb(170, 180, 198),
    }),

    Mocha = Preset({
        Accent = rgb(203, 166, 247),
        WindowBackground = rgb(24, 24, 37), CategoryBackground = rgb(36, 36, 54),
        GradientTop = rgb(49, 50, 68), GradientBottom = rgb(30, 30, 46), SliderEmpty = rgb(69, 71, 90),
        TitleText = rgb(205, 214, 244), PrimaryText = rgb(205, 214, 244), SecondaryText = rgb(147, 153, 178),
        NavText = rgb(186, 194, 222), ToggleKnob = rgb(147, 153, 178),
    }),

    Tokyo = Preset({
        Accent = rgb(122, 162, 247),
        WindowBackground = rgb(26, 27, 38), CategoryBackground = rgb(36, 40, 59),
        GradientTop = rgb(41, 46, 66), GradientBottom = rgb(31, 35, 53), SliderEmpty = rgb(59, 66, 97),
        TitleText = rgb(200, 210, 250), PrimaryText = rgb(192, 202, 245), SecondaryText = rgb(130, 139, 184),
        NavText = rgb(180, 190, 235), ToggleKnob = rgb(130, 139, 184),
    }),

    Gruvbox = Preset({
        Accent = rgb(254, 128, 25),
        WindowBackground = rgb(29, 32, 33), CategoryBackground = rgb(40, 40, 40),
        GradientTop = rgb(60, 56, 54), GradientBottom = rgb(40, 40, 40), SliderEmpty = rgb(80, 73, 69),
        TitleText = rgb(251, 241, 199), PrimaryText = rgb(235, 219, 178), SecondaryText = rgb(168, 153, 132),
        NavText = rgb(213, 196, 161), IconColor = rgb(213, 196, 161), ToggleKnob = rgb(168, 153, 132),
    }),
}

function Window:_syncThemeControls(presetName: string?)
    local t = self._theme
    if self._accentPicker then
        self._accentPicker:Set(t.Accent, true)
    end
    for key, picker in pairs(self._themePickers or {}) do
        if typeof(t[key]) == "Color3" then
            picker:Set(t[key], true)
        end
    end
    if self._holderSlider then
        self._holderSlider:Set(math.floor((1 - t.HolderTransparency) * 100 + 0.5), true)
    end
    if self._presetDropdown then
        self._presetDropdown:Set(presetName or "Custom", true)
    end
end

local THEME_TIME = 0.4

function Window:_transitionTheme(target: {[string]: any}, onDone: (() -> ())?)
    self._themeToken = (self._themeToken or 0) + 1
    local token = self._themeToken

    local from = table.clone(self._theme)
    local to = table.clone(from)
    for key, value in pairs(target) do
        to[key] = value
    end
    for key, value in pairs(DefaultTheme) do
        if to[key] == nil then
            to[key] = value
        end
    end
    -- nothing to cross-fade while the window is hidden or still assembling
    if self._loading or not self._shown then
        local theme = self._theme
        for key, value in pairs(to) do
            theme[key] = value
        end
        self._themeTarget = nil
        self:SetAccent(theme.Accent)
        self:ApplyTheme()
        if onDone then
            onDone()
        end
        return
    end

    self._themeTarget = to
    task.spawn(function()
        local started = os.clock()
        while true do
            if token ~= self._themeToken or self._unloaded then
                return
            end

            local linear = math.clamp((os.clock() - started) / THEME_TIME, 0, 1)
            local alpha = TweenService:GetValue(linear, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

            local theme = self._theme
            for key, goal in pairs(to) do
                local start = from[key]
                if typeof(goal) == "Color3" and typeof(start) == "Color3" then
                    theme[key] = start:Lerp(goal, alpha)
                elseif type(goal) == "number" and type(start) == "number" then
                    theme[key] = start + (goal - start) * alpha
                else
                    theme[key] = goal
                end
            end
            self:SetAccent(theme.Accent)

            if linear >= 1 then
                break
            end
            RunService.Heartbeat:Wait()
        end
        self._themeTarget = nil
        if onDone then
            onDone()
        end
    end)
end

function Window:SetThemePreset(presetName: string)
    local preset = ThemePresets[presetName]
    if not preset then
        warn("[Nexo] unknown theme preset:", presetName)
        return
    end

    self:_transitionTheme(preset, function()
        self:_syncThemeControls(presetName)
    end)
end

function Window:SetThemeColor(key: string, color: Color3)
    self._theme[key] = color
    if key == "Accent" then
        self:SetAccent(color)
    else
        self:_queueTheme()
        if self._presetDropdown and self._presetDropdown:Get() ~= "Custom" then
            self._presetDropdown:Set("Custom", true)
        end
    end
end

function Window:_connect(signal: RBXScriptSignal, fn)
    self._connections = self._connections or {}
    local connection = signal:Connect(fn)
    table.insert(self._connections, connection)
    return connection
end

function Window:_moveIndicator(animate: boolean?)
    local pill = self._navPill
    if not pill then
        return
    end
    local stroke, bar = self._navPillStroke, self._navBar
    local glow, barGlow = self._navPillGlow, self._navBarGlow
    local tab = (not self._settingsOpen) and self._activeTab or nil

    if not tab then
        if self._pillShown then
            Tween(pill, FAST, { BackgroundTransparency = 1 })
            Tween(stroke, FAST, { Transparency = 1 })
            Tween(bar, FAST, { BackgroundTransparency = 1 })
            SoftTween(glow, FAST, { Transparency = 1 })
            SoftTween(barGlow, FAST, { Transparency = 1 })
        end
        self._pillShown = false
        self._pillKey = nil
        self._pillToken = (self._pillToken or 0) + 1
        return
    end

    local accent = self._theme.Accent
    local side = self._navSide or "Top"
    local scale = math.max(self._scale and self._scale.Scale or 1, 0.01)
    local button = tab._navContainer
    local offset = (button.AbsolutePosition - self._navContainer.AbsolutePosition) / scale
    local size = button.AbsoluteSize / scale
    local x, y = math.floor(offset.X + 0.5), math.floor(offset.Y + 0.5)
    local w, h = math.max(math.floor(size.X + 0.5), 0), math.max(math.floor(size.Y + 0.5), 0)

    -- runs on every hover and layout pass, most of them change nothing
    local key = string.format("%d,%d,%d,%d,%s", x, y, w, h, side)
    local moved = key ~= self._pillKey
    if not moved and accent == self._pillAccent then
        return
    end

    self._pillAccent = accent
    pill.BackgroundColor3, stroke.Color, bar.BackgroundColor3 = accent, accent, accent
    if glow then
        glow.Color = accent
    end
    if barGlow then
        barGlow.Color = accent
    end
    if not self._pillShown then
        Tween(pill, FAST, { BackgroundTransparency = 0.76 })
        Tween(stroke, FAST, { Transparency = 0.7 })
        Tween(bar, FAST, { BackgroundTransparency = 0 })
        SoftTween(glow, FAST, { Transparency = 0.82 })
        SoftTween(barGlow, FAST, { Transparency = 0.35 })
    end
    if not moved then
        return
    end
    self._pillKey = key
    self._pillToken = (self._pillToken or 0) + 1
    local token = self._pillToken

    -- the bar sits under the label, or on the outer edge of a sidebar,
    -- and the fill fades away from it
    local barSize, rotation
    if self._navHorizontal ~= false then
        local below = side ~= "Bottom"
        bar.AnchorPoint = Vector2.new(0.5, below and 1 or 0)
        bar.Position = UDim2.new(0.5, 0, below and 1 or 0, below and -2 or 2)
        barSize, rotation = UDim2.fromOffset(18, 2), below and -90 or 90
    else
        local left = side ~= "Right"
        bar.AnchorPoint = Vector2.new(left and 0 or 1, 0.5)
        bar.Position = UDim2.new(left and 0 or 1, left and 4 or -4, 0.5, 0)
        barSize, rotation = UDim2.fromOffset(3, 16), left and 0 or 180
    end
    pill.Shade.Rotation = rotation
    stroke.Shade.Rotation = rotation

    local goalPos, goalSize = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
    if self._pillTween then
        self._pillTween:Cancel()
        self._pillTween = nil
    end

    if animate and self._pillShown then
        -- stretch over both tabs first, then let go of the old one
        local cx, cy = pill.Position.X.Offset, pill.Position.Y.Offset
        local cw, ch = pill.Size.X.Offset, pill.Size.Y.Offset
        local x0, y0 = math.min(cx, x), math.min(cy, y)
        local x1, y1 = math.max(cx + cw, x + w), math.max(cy + ch, y + h)

        local stretch = Tween(pill, PILL_STRETCH, {
            Position = UDim2.fromOffset(x0, y0),
            Size = UDim2.fromOffset(x1 - x0, y1 - y0),
        })
        self._pillTween = stretch
        stretch.Completed:Once(function(state)
            if token == self._pillToken and state == Enum.PlaybackState.Completed then
                self._pillTween = Tween(pill, PILL_SETTLE, { Position = goalPos, Size = goalSize })
            end
        end)

        bar.Size = UDim2.fromOffset(barSize.X.Offset > 3 and 4 or 3, barSize.Y.Offset > 2 and 4 or 2)
        Tween(bar, POP, { Size = barSize })
    else
        pill.Position, pill.Size = goalPos, goalSize
        bar.Size = barSize
    end

    self._pillShown = true
end

function Window:_updateNav()
    local theme = self._theme

    for _, tab in ipairs(self._tabs) do
        local active = (not self._settingsOpen) and (tab == self._activeTab)
        local alpha = active and 0 or (tab._hovered and 0.15 or 0.5)

        Tween(tab._navContainer, FAST, {
            BackgroundTransparency = (tab._hovered and not active) and 0.95 or 1,
        })
        Tween(tab._navText, FAST, { TextTransparency = alpha })
        Tween(tab._navIcon, FAST, {
            ImageTransparency = alpha,
            ImageColor3 = active and theme.Accent or theme.IconColor,
        })
        if tab._navGlow then
            tab._navGlow.Color = theme.Accent
            SoftTween(tab._navGlow, FAST, { Transparency = active and 0.5 or 1 })
        end
    end

    self:_moveIndicator(true)

    if self._settingsCtl then
        self._settingsCtl.SetActive(self._settingsOpen == true)
    end
end

function Window:_playPageIn(page: GuiObject, direction: number?)
    local dir = direction or 0
    local from
    if dir == 0 then
        from = UDim2.fromOffset(0, 14)
    elseif self._navHorizontal ~= false then
        from = UDim2.fromOffset(22 * dir, 0)
    else
        from = UDim2.fromOffset(0, 22 * dir)
    end

    page.Position = from
    Tween(page, GLIDE, { Position = UDim2.new(0, 0, 0, 0) })

    -- a curtain in the window colour lifts off the page, a cheap stand-in for a fade
    local curtain = self._pageCurtain
    if curtain then
        self._curtainToken = (self._curtainToken or 0) + 1
        local token = self._curtainToken
        curtain.BackgroundTransparency = math.clamp(self.Main.BackgroundTransparency + 0.12, 0, 1)
        curtain.Visible = true
        Tween(curtain, MEDIUM, { BackgroundTransparency = 1 }).Completed:Once(function()
            if token == self._curtainToken then
                curtain.Visible = false
            end
        end)
    end
end

function Window:_stagger(tab)
    local index = 0
    for _, cat in ipairs(tab._categories or {}) do
        local header, holder, root = cat.Header, cat.Holder, cat.Root
        if header and holder and root.Visible and not cat._detached then
            local wait = index * 0.04
            index += 1

            header.Position = UDim2.fromOffset(0, 14)
            holder.Position = UDim2.fromOffset(0, CAT_HEADER + 14)
            root.BackgroundTransparency = 1

            task.delay(wait, function()
                if not root.Parent then
                    return
                end
                Tween(header, GLIDE, { Position = UDim2.fromOffset(0, 0) })
                Tween(holder, GLIDE, { Position = UDim2.fromOffset(0, CAT_HEADER) })
                if not cat._detached then
                    Tween(root, GLIDE, { BackgroundTransparency = 0.2 })
                end
            end)
        end
    end
end

function Window:SelectTab(tab)
    local wasSettings = self._settingsOpen
    if wasSettings then
        self._settingsOpen = false
        if self._settingsPage then
            self._settingsPage.Visible = false
        end
    end

    local previous = self._activeTab
    self._activeTab = tab

    tab.Root.Visible = true
    if previous and previous ~= tab then
        previous.Root.Visible = false
    end

    if wasSettings then
        self:_playPageIn(tab.Root, 0)
    elseif previous ~= tab then
        local from = previous and table.find(self._tabs, previous)
        local to = table.find(self._tabs, tab)
        local dir = 0
        if from and to then
            dir = to > from and 1 or -1
        end
        self:_playPageIn(tab.Root, dir)
    end

    if wasSettings or previous ~= tab then
        self:_stagger(tab)
        tab._navIcon.Rotation = -14
        Tween(tab._navIcon, POP, { Rotation = 0 })
    end

    self:_updateNav()

    if self._searchInput and self._searchInput.Text ~= "" then
        self:_runSearch()
    end
end

function Window:OpenSettings()
    if self._settingsOpen or not self._settingsPage then
        return
    end

    self._settingsOpen = true
    for _, tab in ipairs(self._tabs) do
        tab.Root.Visible = false
    end

    self._settingsPage.Visible = true
    self:_playPageIn(self._settingsPage, 0)
    self:_stagger(self._settingsTab)
    self:_updateNav()
    self:_runSearch()
end

function Window:AddTab(config: { Title: string?, Icon: (string | number)? })
    config = config or {}
    local theme = self._theme

    local tab = setmetatable({}, Tab)
    tab._window = self
    tab._categories = {}
    tab._hovered = false

    local page = Create("Frame", {
        Name = "TabPage",
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        Parent = self._tabHolder,
    })
    local section1, section2 = BuildSections(self, page)

    local navButton = Create("TextButton", {
        Name = "NavigationButton",
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 0, 1, 0),
        Parent = self._navContainer,
    })
    navButton.BackgroundColor3 = theme.HoverColor
    ApplyCorner(navButton, 8)
    self:_track(navButton, "BackgroundColor3", "HoverColor")
    local navPad = Pad(navButton, 0, 12, 0, 10)
    Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = navButton,
    })

    local iconImage = ResolveIcon(config.Icon)

    local navIcon = Create("ImageLabel", {
        Name = "Icon",
        BackgroundTransparency = 1,
        LayoutOrder = 1,
        Size = UDim2.fromOffset(14, 14),
        Image = iconImage,
        ImageTransparency = 0.55,
        Visible = iconImage ~= "",
        Parent = navButton,
    })

    navIcon:GetPropertyChangedSignal("Image"):Connect(function()
        navIcon.Visible = navIcon.Image ~= ""
    end)

    local navText = Create("TextLabel", {
        Name = "Text",
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        LayoutOrder = 2,
        Size = UDim2.new(0, 0, 1, 0),
        FontFace = Fonts.Medium,
        Text = config.Title or "Tab",
        TextColor3 = theme.NavText,
        TextSize = 13,
        TextTransparency = 0.55,
        Parent = navButton,
    })
    tab._navGlow = AddShadow(navText, {
        Mode = "Text",
        BlurRadius = UDim.new(0, 8),
        Color = theme.Accent,
        Transparency = 1,
    })
    self:_track(navText, "TextColor3", "NavText")

    tab.Root = page
    tab.Section1 = section1
    tab.Section2 = section2
    tab._navContainer = navButton
    tab._navIcon = navIcon
    tab._navText = navText

    tab._title = config.Title or "Tab"

    local function initial(text: string): string
        local ok, ch = pcall(function()
            return utf8.char(utf8.codepoint(text, 1))
        end)
        return ok and string.upper(ch) or "?"
    end

    tab._applyNavLayout = function(horizontal: boolean, collapsed: boolean?)
        tab._navToken = (tab._navToken or 0) + 1
        local token = tab._navToken

        if horizontal then
            navButton.AutomaticSize = Enum.AutomaticSize.X
            navButton.Size = UDim2.new(0, 0, 1, 0)
            navPad.PaddingLeft = UDim.new(0, 10)
            navText.Text = tab._title
            navText.Visible = true
            return
        end

        navButton.AutomaticSize = Enum.AutomaticSize.None
        navButton.Size = UDim2.new(1, 0, 0, 30)
        navPad.PaddingLeft = UDim.new(0, 12)

        if collapsed then
            if navIcon.Visible then
                task.delay(0.4, function()
                    if tab._navToken == token then
                        navText.Visible = false
                    end
                end)
            else
                navText.Text = initial(tab._title)
                navText.Visible = true
            end
        else
            navText.Text = tab._title
            navText.Visible = true
        end
    end
    tab._applyNavLayout(self._navHorizontal ~= false, self._navCollapsed == true)

    navButton.MouseEnter:Connect(function()
        tab._hovered = true
        self:_updateNav()
    end)
    navButton.MouseLeave:Connect(function()
        tab._hovered = false
        self:_updateNav()
    end)
    navButton.MouseButton1Click:Connect(function()
        self:SelectTab(tab)
    end)
    navButton.InputBegan:Connect(function(input)
        self:_beginDockDrag(input)
    end)

    local function resync()
        if tab == self._activeTab and not self._settingsOpen then
            self:_moveIndicator(false)
        end
    end
    navButton:GetPropertyChangedSignal("AbsoluteSize"):Connect(resync)
    navButton:GetPropertyChangedSignal("AbsolutePosition"):Connect(resync)

    table.insert(self._tabs, tab)
    if not self._activeTab then
        self:SelectTab(tab)
    else
        self:_updateNav()
    end

    return tab
end

function Tab:SetIcon(icon: (string | number)?)
    if self._navIcon then
        local image = ResolveIcon(icon)
        ApplyIcon(self._navIcon, image)
        self._navIcon.Visible = image ~= ""
    end
    if self._applyNavLayout then
        self._applyNavLayout(self._window._navHorizontal ~= false, self._window._navCollapsed == true)
    end
end

function Tab:SetTitle(text: string)
    self._title = text
    if self._navText then
        self._navText.Text = text
    end
    if self._applyNavLayout then
        self._applyNavLayout(self._window._navHorizontal ~= false, self._window._navCollapsed == true)
    end
end

-- show / hide: dust streams in from the screen edges and settles into the
-- window while it fades in and grows. one clock drives both directions, so a
-- toggle half way turns the animation around instead of restarting it
do
    local DUST_PAD = 8
    local DUST_FLIGHT = 0.6 -- longest flight of one grain
    local DUST_GATHER = 0.4 -- grains land over this long, centre first
    local DUST_HEAD = 0.25  -- the window starts fading in this long before the first landing
    local DUST_LEAD = 0.1   -- shadows arrive last and leave first
    local DUST_GROW = 0.1   -- how much smaller the window starts out
    local DUST_RATE = 1.5   -- playback speed of a plain show / hide
    local DUST_HOLD = 1.2   -- longest the intro waits for the icon download
    local UNLOAD_FADE = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local RING_FADE = TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    local function dustPalette(theme): {Color3}
        local ink, accent = theme.PrimaryText, theme.Accent
        local base, card = theme.WindowBackground, theme.CategoryBackground
        return {
            base:Lerp(ink, 0.22), base:Lerp(ink, 0.4),
            card:Lerp(ink, 0.3), card:Lerp(ink, 0.5),
            theme.SecondaryText, ink,
            accent, accent:Lerp(Color3.new(1, 1, 1), 0.35),
        }
    end

    -- how far p can travel along d before it leaves [-margin, size + margin]
    local function exitDistance(p: number, d: number, size: number, margin: number): number
        if d > 1e-4 then
            return (size + margin - p) / d
        elseif d < -1e-4 then
            return (-margin - p) / d
        end
        return math.huge
    end

    function Window:_dustStage()
        if self._stage then
            return self._stage
        end

        local gui = self.ScreenGui
        local shadows = {}
        for _, child in ipairs(self.Main:GetChildren()) do
            if child.ClassName == "UIShadow" then
                table.insert(shadows, { inst = child, prop = "Transparency", base = (child :: any).Transparency })
            end
        end
        local glow = gui:FindFirstChild("MainShadow")
        if glow then
            table.insert(shadows, { inst = glow, prop = "ImageTransparency", base = (glow :: any).ImageTransparency })
        end

        self._stage = {
            canvas = self._fader,
            -- screen sized, so the window keeps its own Position inside the canvas
            origin = Create("Frame", { Name = "Origin", BackgroundTransparency = 1, Parent = self._fader }),
            layer = Create("Frame", {
                Name = "Dust",
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                ZIndex = 3,
                Parent = gui,
            }),
            shadows = shadows,
            grains = {},
            spare = {},
        }
        return self._stage
    end

    local function seedGrains(stage, run, main: GuiObject, view: Vector2)
        local random = Random.new()
        local grains = stage.grains
        local width, height = main.Size.X.Offset, main.Size.Y.Offset
        local cx = main.Position.X.Scale * view.X + main.Position.X.Offset + width / 2
        local cy = main.Position.Y.Scale * view.Y + main.Position.Y.Offset + height / 2
        local count = math.clamp(math.floor(width * height / 900), 160, 460)
        local curl = random:NextNumber() < 0.5 and -1 or 1 -- the whole cloud turns one way

        for index = 1, count do
            local grain = grains[index]
            if not grain then
                grain = {}
                grains[index] = grain
            end

            -- home is a point on the window, the launch point lies just past the screen edge
            local hx = (random:NextNumber() - 0.5) * width
            local hy = (random:NextNumber() - 0.5) * height
            local angle = random:NextNumber(0, math.pi * 2)
            local ux, uy = math.cos(angle), math.sin(angle)
            local far = math.max(math.min(
                exitDistance(cx + hx, ux, view.X, 24),
                exitDistance(cy + hy, uy, view.Y, 24)
            ), 160)
            local rim = math.sqrt((hx / width) ^ 2 + (hy / height) ^ 2) * 1.414 -- 0 centre, 1 corner

            grain.hx, grain.hy = hx, hy
            grain.dx, grain.dy = ux * far, uy * far
            grain.nx, grain.ny = -uy * curl, ux * curl
            grain.arrive = DUST_GATHER * (0.15 + 0.85 * (0.7 * rim + 0.3 * random:NextNumber()))
            grain.life = DUST_FLIGHT * random:NextNumber(0.55, 1)
            grain.bend = far * random:NextNumber(0.3, 1.2)
            grain.sway = random:NextNumber(3, 12)
            grain.phase = random:NextNumber(0, math.pi * 2)
            grain.freq = random:NextNumber(3, 8)
            grain.size = math.floor(1.5 + random:NextNumber() ^ 2 * 2)
            grain.alpha = random:NextNumber(0.55, 1)
            grain.tone = random:NextInteger(1, 8)
        end
        run.count, run.budget = count, count
    end

    local function finishDust(window, run)
        local stage, main = window._stage, window.Main

        run.conn:Disconnect()
        run.shield:Destroy()
        window._run = nil
        window._visAnimating = false
        window._loading = false
        window._veil = 0

        for index = 1, run.count do
            local grain = stage.grains[index]
            if grain.frame then
                grain.frame.Visible = false
                table.insert(stage.spare, grain.frame)
                grain.frame = nil
            end
        end
        for _, shadow in ipairs(stage.shadows) do
            shadow.inst[shadow.prop] = shadow.base
        end

        stage.layer.Visible = false
        stage.canvas.Visible = false
        stage.canvas.GroupTransparency = 0
        window._scale.Scale = 1
        main.Parent = window.ScreenGui
        main.Visible = run.dir > 0

        if run.dir > 0 then
            local ring = Create("Frame", {
                Name = "Flash",
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(1, 1),
                Size = UDim2.new(1, -2, 1, -2),
                ZIndex = 870,
                Parent = main,
            })
            ApplyCorner(ring, 9)
            local stroke = Create("UIStroke", {
                Color = window._theme.Accent,
                Thickness = 1.5,
                Transparency = 0.3,
                Parent = ring,
            })
            Tween(stroke, RING_FADE, { Transparency = 1 }).Completed:Once(function()
                ring:Destroy()
            end)
        end

        local done = run.onDone
        run.onDone = nil
        if done then
            done()
        end
    end

    local function stepDust(window, run, dt: number)
        local stage, main = window._stage, window.Main
        local canvas = stage.canvas
        local last = DUST_GATHER + DUST_LEAD
        local clock = math.clamp(run.clock + math.min(dt, 1 / 30) * run.rate * run.dir, -DUST_FLIGHT, last)
        run.clock = clock

        -- a device that keeps missing frames gets a thinner cloud, the timing stays
        run.load = run.load * 0.8 + dt * 0.2
        if run.load > 1 / 35 then
            run.budget = math.max(run.budget - 20, 120)
        end

        local build = math.clamp((clock + DUST_HEAD) / (DUST_GATHER + DUST_HEAD), 0, 1)
        local scale = 1 - DUST_GROW * (1 - build) ^ 3
        local staged = clock < DUST_GATHER
        if staged ~= run.staged then
            run.staged = staged
            canvas.Visible = staged
            main.Parent = staged and stage.origin or window.ScreenGui
        end
        if build > 0 and not run.woken then
            run.woken = true
            local page = window._settingsOpen and window._settingsTab or window._activeTab
            if page then
                window:_stagger(page)
            end
        end
        window._scale.Scale = scale
        canvas.GroupTransparency = 1 - build * build * (3 - 2 * build)
        main.Visible = build > 0

        local view = window.ScreenGui.AbsoluteSize
        local position, size = main.Position, main.Size
        local width, height = size.X.Offset, size.Y.Offset
        local left = math.floor(position.X.Scale * view.X + position.X.Offset)
        local top = math.floor(position.Y.Scale * view.Y + position.Y.Offset)
        if left ~= run.left or top ~= run.top or width ~= run.width or height ~= run.height then
            run.left, run.top, run.width, run.height = left, top, width, height
            canvas.Position = UDim2.fromOffset(left - DUST_PAD, top - DUST_PAD)
            canvas.Size = UDim2.fromOffset(width + DUST_PAD * 2, height + DUST_PAD * 2)
        end
        -- UIScale shrinks towards the top left corner, the origin moves to keep the centre still
        stage.origin.Size = UDim2.fromOffset(view.X, view.Y)
        stage.origin.Position = UDim2.fromOffset(
            DUST_PAD - left + width * (1 - scale) / 2,
            DUST_PAD - top + height * (1 - scale) / 2
        )

        -- shadows reach outside the canvas, so they are handled on their own
        local presence = math.clamp((clock - DUST_GATHER) / DUST_LEAD, 0, 1)
        window._veil = 1 - presence
        for _, shadow in ipairs(stage.shadows) do
            shadow.inst[shadow.prop] = 1 - (1 - shadow.base) * presence
        end

        local grains = stage.grains
        local theme = window._theme
        if theme.Accent ~= run.accent or theme.WindowBackground ~= run.base then
            run.accent, run.base = theme.Accent, theme.WindowBackground
            run.palette = dustPalette(theme)
            for index = 1, run.count do
                local grain = grains[index]
                if grain.frame then
                    grain.frame.BackgroundColor3 = run.palette[grain.tone]
                end
            end
        end

        -- every grain is a pure function of the clock: u = 0 at home, 1 at the screen edge
        local cx, cy = left + width / 2, top + height / 2
        local spare, palette, budget = stage.spare, run.palette, run.budget
        for index = 1, run.count do
            local grain = grains[index]
            local frame = grain.frame
            local u = (grain.arrive - clock) / grain.life
            if u > 0 and u < 1 and (frame or index <= budget) then
                if not frame then
                    frame = table.remove(spare)
                    if not frame then
                        frame = Instance.new("Frame")
                        frame.AnchorPoint = Vector2.new(0.5, 0.5)
                        frame.BorderSizePixel = 0
                        frame.Parent = stage.layer
                    end
                    frame.Size = UDim2.fromOffset(grain.size, grain.size)
                    frame.BackgroundColor3 = palette[grain.tone]
                    frame.Visible = true
                    grain.frame, grain.shown = frame, nil
                end
                local travel = u * math.sqrt(u)
                local drift = grain.bend * u * (1 - u) + math.sin(grain.phase + u * grain.freq) * grain.sway * u
                frame.Position = UDim2.fromOffset(
                    cx + grain.hx + grain.dx * travel + grain.nx * drift,
                    cy + grain.hy + grain.dy * travel + grain.ny * drift
                )
                local alpha = math.floor(grain.alpha * math.min(u * 9, 1) * math.min((1 - u) * 8, 1) * 32 + 0.5) / 32
                if alpha ~= grain.shown then
                    grain.shown = alpha
                    frame.BackgroundTransparency = 1 - alpha
                end
            elseif frame then
                frame.Visible = false
                spare[#spare + 1] = frame
                grain.frame = nil
            end
        end

        if (run.dir > 0 and clock >= last) or (run.dir < 0 and clock <= -DUST_FLIGHT) then
            finishDust(window, run)
        end
    end

    function Window:_dust(opening: boolean, rate: number?, onDone: (() -> ())?)
        local run = self._run
        if run then
            run.dir = opening and 1 or -1
            run.onDone = onDone
            return
        end

        local stage = self:_dustStage()
        run = {
            dir = opening and 1 or -1,
            rate = rate or DUST_RATE,
            clock = opening and -DUST_FLIGHT or DUST_GATHER + DUST_LEAD,
            load = 0,
            woken = not opening,
            onDone = onDone,
            shield = Create("TextButton", {
                Name = "Shield",
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                ZIndex = 900,
                Parent = self.Main,
            }),
        }
        self._run = run
        self._visAnimating = true

        seedGrains(stage, run, self.Main, self.ScreenGui.AbsoluteSize)
        stage.layer.Visible = true

        local function step(dt: number)
            local ok, err = pcall(stepDust, self, run, dt)
            if not ok then
                warn("[Nexo] dust animation failed: " .. tostring(err))
                pcall(finishDust, self, run)
            end
        end
        run.conn = RunService.Heartbeat:Connect(step)
        step(0)
    end

    function Window:_setShown(show: boolean)
        if self._unloaded or self._loading or self._shown == show then
            return
        end
        self._shown = show
        if show then
            self.ScreenGui.Enabled = true
        end
        self:_dust(show)
    end

    function Window:Show()
        self:_setShown(true)
    end

    function Window:Hide()
        self:_setShown(false)
    end

    function Window:ToggleVisibility()
        self:_setShown(not self._shown)
    end

    function Window:_playIntro(config)
        config = config or {}
        self._loading = true

        task.defer(function()
            if self._unloaded or not self.ScreenGui.Parent then
                self._loading = false
                return
            end
            self:_clampToScreen(false)

            -- a first run is still downloading icons, don't draw the window with holes in it
            local waited = 0
            while LucideLoading and waited < DUST_HOLD and not self._unloaded do
                waited += RunService.Heartbeat:Wait()
            end
            if self._unloaded then
                return
            end

            self._shown = true
            self:_dust(true, 0.85 * math.clamp(tonumber(config.IntroSpeed) or 1, 0.6, 1.6))
        end)
    end

    function Window:UnloadGui(instant: boolean?)
        if self._unloaded then
            return
        end
        self._unloaded = true
        self._loading = false
        self._capturing = true -- keybinds stop reacting from here on

        for _, connection in ipairs(self._connections or {}) do
            connection:Disconnect()
        end

        local gui, run = self.ScreenGui, self._run

        local function teardown()
            local tabs = table.clone(self._tabs)
            if self._settingsTab then
                table.insert(tabs, self._settingsTab)
            end
            for _, tab in ipairs(tabs) do
                for _, category in ipairs(tab._categories or {}) do
                    for _, component in ipairs(table.clone(category._components or {})) do
                        if component.Destroy then
                            pcall(component.Destroy, component)
                        end
                    end
                end
            end
            gui:Destroy()

            local notifyGui = self._notifyGui
            if notifyGui and instant then
                notifyGui:Destroy()
            elseif notifyGui then
                task.delay(0.8, function()
                    notifyGui:Destroy()
                end)
            end
        end

        if instant or not gui.Parent then
            if run then
                run.conn:Disconnect()
            end
            teardown()
            return
        end

        pcall(self._closeMenu, self)
        for _, entry in ipairs(table.clone(self._notifs or {})) do
            pcall(entry.dismiss)
        end

        -- floats, keybind list, tooltip: nothing to break up, they just fade
        local layer = self._stage and self._stage.layer
        local extras = Create("CanvasGroup", {
            Name = "UnloadFade",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 2,
            Parent = gui,
        })
        pcall(function()
            (extras :: any).Interactable = false
        end)
        for _, child in ipairs(gui:GetChildren()) do
            if child:IsA("GuiObject") and child.ZIndex >= 2 and child ~= extras and child ~= layer then
                child.Parent = extras
            end
        end
        Tween(extras, UNLOAD_FADE, { GroupTransparency = 1 })

        local wasShown = self._shown and self.Main.Visible
        self._shown = false
        if run then
            run.dir, run.onDone = -1, teardown
        elseif wasShown then
            self:_dust(false, 1, teardown)
        else
            task.delay(UNLOAD_FADE.Time + 0.03, teardown)
        end
    end
end

function Window:SetTitle(text: string)
    self.TitleLabel.Text = text
end

-- config system

local CONFIG_FOLDER = "NexoUI"

local function canUseFiles(): boolean
    return typeof(writefile) == "function"
        and typeof(readfile) == "function"
        and typeof(isfile) == "function"
        and typeof(isfolder) == "function"
        and typeof(makefolder) == "function"
        and typeof(listfiles) == "function"
end

local function ensureFolder()
    if canUseFiles() and not isfolder(CONFIG_FOLDER) then
        makefolder(CONFIG_FOLDER)
    end
end

local function hexToColor(hex: string): Color3?
    hex = string.gsub(hex, "#", "")
    if #hex ~= 6 then return nil end
    local r = tonumber(hex:sub(1, 2), 16)
    local g = tonumber(hex:sub(3, 4), 16)
    local b = tonumber(hex:sub(5, 6), 16)
    if r and g and b then
        return Color3.fromRGB(r, g, b)
    end
    return nil
end

function Window:_serializeFlags()
    local data = {}
    for flag, api in pairs(self._flags or {}) do
        local ok, value = pcall(function() return api:Get() end)
        if ok and value ~= nil then
            local kind = api._configKind
            if kind == "keybind" and typeof(value) == "EnumItem" then
                value = value.Name
            elseif kind == "colorpicker" and typeof(value) == "Color3" then
                value = ToHex(value)
            end
            local entry = { kind = kind, value = value }
            if kind == "keybind" and api.GetMode then
                entry.mode = api:GetMode()
            end
            data[flag] = entry
        end
    end
    return data
end

local CONFIG_VERSION = 1

local function sanitizeName(name: any): string
    local clean = string.gsub(tostring(name or ""), "[^%w _%-]", "")
    clean = string.gsub(clean, "^%s+", "")
    clean = string.gsub(clean, "%s+$", "")
    return clean
end

function Window:_configDir(): string
    local key = string.gsub(tostring(self._layoutKey or "window"), "[^%w_%-]", "_")
    return CONFIG_FOLDER .. "/" .. key
end

function Window:_configPath(name: string): string
    return self:_configDir() .. "/" .. name .. ".json"
end

function Window:_ensureConfigDir(): boolean
    if not canUseFiles() then
        return false
    end
    ensureFolder()
    local dir = self:_configDir()
    if not isfolder(dir) then
        makefolder(dir)
    end
    return true
end

function Window:_readMeta()
    if not canUseFiles() then
        return self._memoryMeta or {}
    end
    local path = self:_configDir() .. "/_meta.cfg"
    local ok, data = pcall(function()
        if isfile(path) then
            return HttpService:JSONDecode(readfile(path))
        end
        return nil
    end)
    return (ok and type(data) == "table") and data or {}
end

function Window:_writeMeta(patch: {[string]: any})
    local meta = self:_readMeta()
    for key, value in pairs(patch) do
        meta[key] = value
    end
    if self:_ensureConfigDir() then
        pcall(writefile, self:_configDir() .. "/_meta.cfg", HttpService:JSONEncode(meta))
    else
        self._memoryMeta = meta
    end
end

function Window:ExportConfig(name: string?): string
    return HttpService:JSONEncode({
        nexo = CONFIG_VERSION,
        name = name,
        saved = os.time(),
        flags = self:_serializeFlags(),
        theme = self._configTheme ~= false and self:_themeData() or nil,
    })
end

function Window:_applyConfigData(data): (number, number)
    local flags = (type(data.nexo) == "number" and type(data.flags) == "table") and data.flags or data
    local applied, unknown = 0, 0

    for flag, entry in pairs(flags) do
        if type(entry) == "table" then
            local api = self._flags and self._flags[flag]
            if api then
                local value = entry.value
                if entry.kind == "keybind" and type(value) == "string" then
                    local ok, key = pcall(function() return (Enum.KeyCode :: any)[value] end)
                    value = ok and key or nil
                elseif entry.kind == "colorpicker" and type(value) == "string" then
                    value = hexToColor(value)
                end
                if type(entry.mode) == "string" and api.SetMode then
                    pcall(function() api:SetMode(entry.mode) end)
                end
                if value ~= nil and pcall(function() api:Set(value) end) then
                    applied += 1
                end
            else
                unknown += 1
            end
        end
    end
    if self._configTheme ~= false and type(data.nexo) == "number" and type(data.theme) == "table" then
        self:_applyThemeData(data.theme)
    end
    return applied, unknown
end

function Window:ImportConfig(json: string, quiet: boolean?): boolean
    local ok, data = pcall(function()
        return HttpService:JSONDecode(json)
    end)
    if not ok or type(data) ~= "table" then
        self:Notify({ Title = "Config", Content = "That is not valid config JSON.", Type = "Error", Duration = 4 })
        return false
    end

    local applied, unknown = self:_applyConfigData(data)
    if not quiet then
        local text = string.format("Applied %d value%s.", applied, applied == 1 and "" or "s")
        if unknown > 0 then
            text ..= string.format(" %d unknown flag%s skipped.", unknown, unknown == 1 and "" or "s")
        end
        self:Notify({ Title = "Config", Content = text, Type = unknown > 0 and "Warning" or "Success", Duration = 3 })
    end
    return true
end

function Window:_configChanged()
    if self._onConfigChanged then
        pcall(self._onConfigChanged)
    end
end

function Window:_readConfig(name: string): string?
    if canUseFiles() then
        for _, path in ipairs({ self:_configPath(name), CONFIG_FOLDER .. "/" .. name .. ".json" }) do
            local ok, result = pcall(function()
                return isfile(path) and readfile(path) or nil
            end)
            if ok and result then
                return result
            end
        end
        return nil
    end
    return self._memoryConfigs and self._memoryConfigs[name] or nil
end

function Window:SaveConfig(name: string?, quiet: boolean?): boolean
    name = sanitizeName(name)
    if name == "" then
        name = self._activeConfig or ""
    end
    if name == "" then
        self:Notify({ Title = "Config", Content = "Enter a config name first.", Type = "Warning", Duration = 4 })
        return false
    end

    local json = self:ExportConfig(name)
    if self:_ensureConfigDir() then
        if not pcall(writefile, self:_configPath(name), json) then
            self:Notify({ Title = "Config", Content = "Failed to write the file.", Type = "Error", Duration = 4 })
            return false
        end
    else
        self._memoryConfigs = self._memoryConfigs or {}
        self._memoryConfigs[name] = json
    end

    self._activeConfig = name
    self:_configChanged()
    if not quiet then
        self:Notify({ Title = "Config", Content = 'Saved "' .. name .. '".', Type = "Success", Duration = 3 })
    end
    return true
end

function Window:LoadConfig(name: string?, quiet: boolean?, keepActive: boolean?): boolean
    name = sanitizeName(name)
    if name == "" then
        name = self._activeConfig or ""
    end
    if name == "" then
        self:Notify({ Title = "Config", Content = "Enter a config name first.", Type = "Warning", Duration = 4 })
        return false
    end

    local json = self:_readConfig(name)
    if not json then
        self:Notify({ Title = "Config", Content = 'Config "' .. name .. '" not found.', Type = "Error", Duration = 4 })
        return false
    end

    if not self:ImportConfig(json, true) then
        return false
    end

    if not keepActive then
        self._activeConfig = name
    end
    self:_configChanged()
    if not quiet then
        self:Notify({ Title = "Config", Content = 'Loaded "' .. name .. '".', Type = "Success", Duration = 3 })
    end
    return true
end

function Window:DeleteConfig(name: string?): boolean
    name = sanitizeName(name)
    if name == "" then
        return false
    end

    if canUseFiles() then
        local path = self:_configPath(name)
        if typeof(delfile) ~= "function" or not isfile(path) or not pcall(delfile, path) then
            self:Notify({ Title = "Config", Content = 'Could not delete "' .. name .. '".', Type = "Error", Duration = 4 })
            return false
        end
    elseif self._memoryConfigs and self._memoryConfigs[name] then
        self._memoryConfigs[name] = nil
    else
        return false
    end

    if self._activeConfig == name then
        self._activeConfig = nil
    end

    local autoloads = self:GetAutoloads()
    local index = table.find(autoloads, name)
    if index then
        table.remove(autoloads, index)
        self:SetAutoload(autoloads)
    else
        self:_configChanged()
    end

    self:Notify({ Title = "Config", Content = 'Deleted "' .. name .. '".', Type = "Success", Duration = 3 })
    return true
end

function Window:GetConfigs(): {string}
    local names = {}
    if self:_ensureConfigDir() then
        for _, path in ipairs(listfiles(self:_configDir())) do
            local name = string.match(path, "([^/\\]+)%.json$")
            if name then
                table.insert(names, name)
            end
        end
    elseif self._memoryConfigs then
        for name in pairs(self._memoryConfigs) do
            table.insert(names, name)
        end
    end
    table.sort(names)
    return names
end

function Window:GetAutoloads(): {string}
    local raw = self:_readMeta().autoload
    local list = {}
    if type(raw) == "string" and raw ~= "" then
        list[1] = raw
    elseif type(raw) == "table" then
        for _, name in ipairs(raw) do
            if type(name) == "string" and name ~= "" and not table.find(list, name) then
                table.insert(list, name)
            end
        end
    end
    return list
end

function Window:GetAutoload(): string?
    return self:GetAutoloads()[1]
end

function Window:SetAutoload(value: any)
    local list = {}
    if type(value) == "string" then
        value = { value }
    end
    if type(value) == "table" then
        for _, name in ipairs(value) do
            local clean = sanitizeName(name)
            if clean ~= "" and not table.find(list, clean) then
                table.insert(list, clean)
            end
        end
    end
    self:_writeMeta({ autoload = list })
    self:_configChanged()
end

function Window:LoadAutoloadConfig(): boolean
    local names = self:GetAutoloads()
    local loaded = {}

    for _, name in ipairs(names) do
        if self:_readConfig(name) and self:LoadConfig(name, true, true) then
            table.insert(loaded, name)
        end
    end

    if #loaded ~= #names then
        self:SetAutoload(loaded)
    end
    if #loaded == 0 then
        return false
    end

    self._activeConfig = #loaded == 1 and loaded[1] or nil
    self:_configChanged()
    self:Notify({
        Title = "Config",
        Content = "Auto-loaded " .. table.concat(loaded, ", ") .. ".",
        Type = "Success",
        Duration = 3,
    })
    return true
end

function Window:ResetConfig()
    for _, api in pairs(self._flags or {}) do
        if api._defaultValue ~= nil then
            pcall(function() api:Set(api._defaultValue) end)
        end
    end
    local detached = self._autoSave and self._activeConfig or nil
    if detached then
        self._activeConfig = nil
        self:_configChanged()
    end
    self:Notify({
        Title = "Config",
        Content = detached
            and ('Back to defaults. "' .. detached .. '" was detached so auto save will not overwrite it.')
            or "Everything is back to defaults.",
        Type = "Success",
        Duration = detached and 5 or 3,
    })
end

function Window:_configSignature(): string
    local parts = {}
    for flag, entry in pairs(self:_serializeFlags()) do
        local value = entry.value
        if type(value) == "table" then
            local ok, encoded = pcall(function() return HttpService:JSONEncode(value) end)
            value = ok and encoded or "?"
        end
        table.insert(parts, tostring(flag) .. "=" .. tostring(value) .. "|" .. tostring(entry.mode))
    end
    if self._configTheme ~= false then
        for key, value in pairs(self:_themeData()) do
            table.insert(parts, "~" .. tostring(key) .. "=" .. tostring(value))
        end
    end
    table.sort(parts)
    return table.concat(parts, ";")
end

-- writes the active config (last saved/loaded) whenever a flagged value changes
function Window:SetAutoSave(enabled: boolean)
    self._autoSave = enabled == true
    if not self._autoSave or self._autoSaveLoop then
        return
    end

    self._autoSaveLoop = true
    task.spawn(function()
        local last = self:_configSignature()
        while self._autoSave and not self._unloaded do
            task.wait(2)
            local name = self._activeConfig
            if name and self._autoSave and not self._unloaded then
                local now = self:_configSignature()
                if now ~= last then
                    last = now
                    self:SaveConfig(name, true)
                end
            end
        end
        self._autoSaveLoop = false
    end)
end

function Window:_themeData(): {[string]: any}
    local source = self._themeTarget or self._theme -- mid-transition: report where it is going
    local out = {}
    for k, v in pairs(source) do
        if typeof(v) == "Color3" then
            out[k] = ToHex(v)
        elseif type(v) == "number" then
            out[k] = math.floor(v * 1000 + 0.5) / 1000
        end
    end
    out.Effect = self._effectName or "None"
    out.EffectDensity = self._effectDensity
    if self._opacitySlider then
        out.WindowOpacity = self._opacitySlider:Get()
    end
    local preset = self._presetDropdown and self._presetDropdown:Get()
    if type(preset) == "string" then
        out.Preset = preset
    end
    return out
end

function Window:ExportTheme(): string
    return HttpService:JSONEncode(self:_themeData())
end

-- returns how many theme values were usable (0 = nothing applied)
function Window:_applyThemeData(data: {[string]: any}): number
    local current = self._themeTarget or self._theme
    local target, count, changed = {}, 0, false

    for key, value in pairs(data) do
        local base = DefaultTheme[key]
        if typeof(base) == "Color3" and type(value) == "string" then
            local color = hexToColor(value)
            if color then
                target[key] = color
                count += 1
                local now = current[key]
                if typeof(now) ~= "Color3" or ToHex(now) ~= ToHex(color) then
                    changed = true
                end
            end
        elseif type(base) == "number" and type(value) == "number" then
            local number = math.clamp(value, 0, 1)
            target[key] = number
            count += 1
            if type(current[key]) ~= "number" or math.abs(current[key] - number) > 0.0005 then
                changed = true
            end
        end
    end

    if count == 0 then
        return 0
    end

    if type(data.EffectDensity) == "number" and self.SetEffectDensity then
        self:SetEffectDensity(data.EffectDensity)
    end
    if type(data.Effect) == "string" and self.SetBackgroundEffect then
        self:SetBackgroundEffect(data.Effect)
    end
    if type(data.WindowOpacity) == "number" and self._opacitySlider then
        self._opacitySlider:Set(data.WindowOpacity)
    end

    local preset = (type(data.Preset) == "string" and ThemePresets[data.Preset]) and data.Preset or nil
    if changed then
        self:_transitionTheme(target, function()
            self:_syncThemeControls(preset)
        end)
    elseif preset and self._presetDropdown then
        self._presetDropdown:Set(preset, true)
    end
    return count
end

function Window:ImportTheme(json: string): boolean
    local ok, data = pcall(function()
        return HttpService:JSONDecode(json)
    end)
    if not ok or type(data) ~= "table" then
        self:Notify({ Title = "Theme", Content = "Invalid theme JSON!", Type = "Error", Duration = 4 })
        return false
    end
    if self:_applyThemeData(data) == 0 then
        self:Notify({ Title = "Theme", Content = "No usable theme values found.", Type = "Error", Duration = 4 })
        return false
    end
    self:Notify({ Title = "Theme", Content = "Theme imported.", Type = "Success", Duration = 3 })
    return true
end

-- keybind list

function Window:_ensureKeybindList()
    if self._keybindFrame then
        return self._keybindFrame
    end

    local theme = self._theme

    local frame = Create("Frame", {
        Name = "KeybindList",
        Active = true,
        AnchorPoint = Vector2.new(1, 0.5),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = theme.GradientBottom,
        BackgroundTransparency = 0.04,
        Position = UDim2.new(1, -16, 0.5, 0),
        Size = UDim2.fromOffset(210, 0),
        Visible = false,
        ZIndex = 100,
        Parent = self.ScreenGui,
    })
    ApplyCorner(frame, 10)
    Elevate(frame, 20, 6, 0.55)
    self:_track(frame, "BackgroundColor3", "GradientBottom")

    local stroke = Create("UIStroke", { Color = theme.Stroke, Transparency = 0.9, Parent = frame })
    self:_track(stroke, "Color", "Stroke")

    Create("UIListLayout", {
        Padding = UDim.new(0, 2),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = frame,
    })
    Pad(frame, 8, 10, 8, 12)

    local header = Create("Frame", {
        Name = "Header",
        BackgroundTransparency = 1,
        LayoutOrder = 0,
        Size = UDim2.new(1, 0, 0, 24),
        Parent = frame,
    })

    local iconImage = ResolveIcon("keyboard")
    if iconImage ~= "" then
        local headerIcon = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 0.5),
            Size = UDim2.fromOffset(14, 14),
            Image = iconImage,
            ImageColor3 = theme.Accent,
            Parent = header,
        })
        self:_trackAccent(headerIcon, function(accent)
            headerIcon.ImageColor3 = accent
        end)
    end

    local headerText = Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(iconImage ~= "" and 22 or 0, 0),
        Size = UDim2.new(1, -22, 1, 0),
        FontFace = Fonts.Medium,
        Text = "Keybinds",
        TextColor3 = theme.TitleText,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = header,
    })
    self:_track(headerText, "TextColor3", "TitleText")

    local divider = Create("Frame", {
        Name = "Divider",
        BackgroundColor3 = theme.Stroke,
        BackgroundTransparency = 0.92,
        LayoutOrder = 1,
        Size = UDim2.new(1, 0, 0, 1),
        Parent = frame,
    })
    self:_track(divider, "BackgroundColor3", "Stroke")

    MakeDraggable(self, frame, frame)

    self._keybindFrame = frame
    return frame
end

function Window:_refreshKeybindList()
    local frame = self:_ensureKeybindList()
    local theme = self._theme

    for _, child in ipairs(frame:GetChildren()) do
        if child.Name == "KeybindRow" then
            child:Destroy()
        end
    end

    for i, entry in ipairs(self._keybindEntries or {}) do
        local row = Create("Frame", {
            Name = "KeybindRow",
            BackgroundTransparency = 1,
            LayoutOrder = i + 1,
            Size = UDim2.new(1, 0, 0, 24),
            Parent = frame,
        })

        local label = Create("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -72, 1, 0),
            FontFace = Fonts.Regular,
            Text = entry.title,
            TextColor3 = theme.PrimaryText,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            Fit = true,
            Parent = row,
        })
        self:_track(label, "TextColor3", "PrimaryText")

        local chip = Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = theme.HoverColor,
            BackgroundTransparency = 0.92,
            Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(0, 18),
            FontFace = Fonts.Mono,
            Text = entry.get(),
            TextColor3 = theme.SecondaryText,
            TextSize = 11,
            Parent = row,
        })
        ApplyCorner(chip, 5)
        Pad(chip, 0, 6, 0, 6)
        self:_track(chip, "TextColor3", "SecondaryText")

        entry.chip = chip
        entry.label = label
        self:_renderKeybindEntry(entry, false)
    end
end

function Window:_renderKeybindEntry(entry, animate: boolean?)
    local chip = entry and entry.chip
    if not chip or not chip.Parent then
        return
    end
    local t = self._theme
    local info = animate == false and INSTANT or (entry.down and FAST or MEDIUM)
    local lit = entry.down or entry.active

    Tween(chip, info, {
        BackgroundColor3 = entry.active and t.Accent or t.HoverColor,
        BackgroundTransparency = entry.active and 0.75 or (entry.down and 0.84 or 0.92),
        TextColor3 = lit and t.PrimaryText or t.SecondaryText,
    })
    if entry.label and entry.label.Parent then
        Tween(entry.label, info, {
            TextTransparency = (entry.stateful and not lit) and 0.45 or 0,
        })
    end
end

function Window:SetKeybindListVisible(visible: boolean)
    local frame = self:_ensureKeybindList()
    if visible then
        self:_refreshKeybindList()
    end
    frame.Visible = visible
end

function Window:_registerKeybindEntry(title: string, get: () -> string)
    self._keybindEntries = self._keybindEntries or {}
    local entry = { title = title, get = get }
    table.insert(self._keybindEntries, entry)
    if self._keybindFrame and self._keybindFrame.Visible then
        self:_refreshKeybindList()
    end
    return entry
end

-- shared component pieces

local function BuildHolder(window, parent: Instance, theme, height: number, _withGradient: boolean?)
    local holder = Create("Frame", {
        Name = "ComponentHolder",
        BackgroundColor3 = theme.HolderColor,
        BackgroundTransparency = theme.HolderTransparency,
        ClipsDescendants = true,
        Size = UDim2.new(1, 0, 0, height),
        Parent = parent,
    })
    ApplyCorner(holder, 8)
    Shade(holder, 0, 0, 0.5) -- top catches a bit more light
    window:_track(holder, "BackgroundColor3", "HolderColor")
    window:_track(holder, "BackgroundTransparency", "HolderTransparency")
    local holderStroke = Create("UIStroke", { Color = theme.Stroke, Transparency = 0.955, Parent = holder })
    Shade(holderStroke, 0, 0, 0.8)
    window:_track(holderStroke, "Color", "Stroke")

    local bg = Create("Frame", {
        Name = "Background",
        BackgroundColor3 = theme.HoverColor,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 0,
        Parent = holder,
    })
    ApplyCorner(bg, 8)
    Shade(bg, 0, 0, 0.45)
    window:_track(bg, "BackgroundColor3", "HoverColor")

    return holder, bg
end

local function BuildInfo(window, parent: Instance, theme, title: string, description: string?, rightInset: number?)
    local inset = 10 + (rightInset or 60)

    local titleLabel = Create("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 7),
        Size = UDim2.new(1, -inset, 0, 16),
        FontFace = Fonts.Medium,
        Text = title,
        TextColor3 = theme.PrimaryText,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Fit = true,
        RichText = true,
        Parent = parent,
    })
    window:_track(titleLabel, "TextColor3", "PrimaryText")

    local descLabel = Create("TextLabel", {
        Name = "Description",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 24),
        Size = UDim2.new(1, -inset, 0, 14),
        FontFace = Fonts.Regular,
        Text = description or "",
        TextColor3 = theme.SecondaryText,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Fit = true,
        RichText = true,
        Parent = parent,
    })
    window:_track(descLabel, "TextColor3", "SecondaryText")

    local function layout()
        local hasDescription = descLabel.Text ~= ""
        descLabel.Visible = hasDescription
        local box: any = titleLabel.Parent
        box.Position = UDim2.fromOffset(10, hasDescription and 7 or (ROW_H - 16) / 2)
    end
    descLabel:GetPropertyChangedSignal("Text"):Connect(layout)
    layout()

    return titleLabel, descLabel
end

local GuiService = game:GetService("GuiService")

local function PointerPosition(input: InputObject): Vector2
    return Vector2.new(input.Position.X, input.Position.Y)
end

local function MousePoint(): Vector2
    return UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
end

local SCROLL = TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local SCROLL_STEP = 84

local BAR_IDLE = 0.9    -- how long the thumb lingers after the last movement
local BAR_MIN = 28      -- shortest thumb, in pixels
local WHEEL_LATCH = 0.4 -- a wheel gesture stays with the list it started on this long
local BAR_NUDGE = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- wheel smoothing plus our own bar, the engine one is never drawn. the thumb
-- shows while the canvas moves or the pointer is on its lane, and bumps against
-- the end of the lane when the wheel asks for more than there is
function Window:_addScroll(frame: ScrollingFrame, options: {[string]: any}?)
    local opts = options or {}
    self._scrolls = self._scrolls or {}

    local entry = {
        frame = frame,
        priority = opts.Priority or 0,
        guard = opts.Guard,
        token = 0,
        goal = nil,
        dragging = false,
    }
    table.insert(self._scrolls, entry)

    frame.ScrollBarThickness = 0
    frame.ScrollBarImageTransparency = 1
    frame.ScrollingEnabled = self._nativeScroll == true

    local rail: any = nil
    frame.Destroying:Connect(function()
        local index = table.find(self._scrolls, entry)
        if index then
            table.remove(self._scrolls, index)
        end
        if rail then
            rail:Destroy()
        end
    end)

    if opts.Bar == false then
        return entry
    end

    rail = Create("Frame", {
        Name = "ScrollRail",
        AnchorPoint = frame.AnchorPoint,
        BackgroundTransparency = 1,
        Position = frame.Position,
        Size = frame.Size,
        Visible = frame.Visible,
        ZIndex = frame.ZIndex + 5,
        Parent = frame.Parent,
    })
    local lane = Create("TextButton", {
        Name = "Lane",
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, 0, 0, 4),
        Size = UDim2.new(0, 10, 1, -8),
        Visible = false,
        Parent = rail,
    })
    local track = Create("Frame", {
        Name = "Track",
        AnchorPoint = Vector2.new(1, 0),
        BackgroundColor3 = self._theme.HoverColor,
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -2, 0, 0),
        Size = UDim2.new(0, 5, 1, 0),
        Parent = lane,
    })
    ApplyCorner(track, 999)
    self:_track(track, "BackgroundColor3", "HoverColor")
    -- thumb carries the geometry, grip is the part that is drawn
    local thumb = Create("Frame", {
        Name = "Thumb",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 0),
        Parent = lane,
    })
    local grip = Create("Frame", {
        Name = "Grip",
        AnchorPoint = Vector2.new(1, 0),
        BackgroundColor3 = self._theme.HoverColor,
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -2, 0, 0),
        Size = UDim2.new(0, 3, 1, 0),
        Parent = thumb,
    })
    ApplyCorner(grip, 999)

    local shown, hover, watching = false, false, false
    local lastMove, grab, nudge = 0, 0, 0

    local function paint(info: TweenInfo?)
        local t = self._theme
        local busy = entry.dragging or hover
        local alpha = 1
        if shown then
            alpha = entry.dragging and 0.15 or (hover and 0.5 or 0.74)
        end
        Tween(grip, info or FAST, {
            BackgroundColor3 = entry.dragging and t.Accent or t.HoverColor,
            BackgroundTransparency = alpha,
            Size = UDim2.new(0, busy and 5 or 3, 1, 0),
        })
        Tween(track, info or FAST, { BackgroundTransparency = (shown and busy) and 0.94 or 1 })
    end
    self:_onThemeChanged(grip, function()
        paint(INSTANT)
    end)

    local function reveal()
        lastMove = os.clock()
        if not shown then
            shown = true
            paint()
        end
        if watching then
            return
        end
        watching = true
        local function check()
            if not grip.Parent then
                return
            end
            local rest = BAR_IDLE - (os.clock() - lastMove)
            if entry.dragging or hover or rest > 0 then
                task.delay(math.max(rest, 0.2), check)
                return
            end
            watching = false
            if shown then
                shown = false
                paint(SLOW)
            end
        end
        task.delay(BAR_IDLE, check)
    end

    local function update(moved: boolean)
        local canvas, view = frame.AbsoluteCanvasSize.Y, frame.AbsoluteWindowSize.Y
        local range = canvas - view
        local scrollable = view > 0 and range > 1
        lane.Visible = scrollable
        if not scrollable then
            if shown then
                shown = false
                paint()
            end
            return
        end

        local length = math.clamp(math.max(view / canvas, BAR_MIN / math.max(lane.AbsoluteSize.Y, 1)), 0, 1)
        thumb.Size = UDim2.fromScale(1, length)
        thumb.Position = UDim2.fromScale(0, math.clamp(frame.CanvasPosition.Y / range, 0, 1) * (1 - length))
        if moved then
            reveal()
        end
    end

    local function dragTo(pointerY: number)
        local range = frame.AbsoluteCanvasSize.Y - frame.AbsoluteWindowSize.Y
        local travel = lane.AbsoluteSize.Y - thumb.AbsoluteSize.Y
        if range <= 1 or travel <= 0 then
            return
        end
        local alpha = math.clamp((pointerY - grab - lane.AbsolutePosition.Y) / travel, 0, 1)
        entry.goal = nil
        entry.token += 1
        Tween(frame, INSTANT, { CanvasPosition = Vector2.new(0, alpha * range) })
    end

    -- the wheel hit the end of this list: the thumb leans into the edge and settles back
    entry.bump = function(direction: number): boolean
        if not lane.Visible then
            return false
        end
        reveal()
        nudge += 1
        local mine = nudge
        Tween(grip, BAR_NUDGE, { Position = UDim2.new(1, -2, 0, 3 * direction) }).Completed:Once(function()
            if mine == nudge then
                Tween(grip, MEDIUM, { Position = UDim2.new(1, -2, 0, 0) })
            end
        end)
        return true
    end

    lane.MouseEnter:Connect(function()
        hover = true
        reveal()
        paint()
    end)
    lane.MouseLeave:Connect(function()
        hover = false
        lastMove = os.clock()
        paint()
    end)

    Drag(lane, function(input)
        local top, height = thumb.AbsolutePosition.Y, thumb.AbsoluteSize.Y
        local y = input.Position.Y
        grab = (y >= top and y <= top + height) and (y - top) or height / 2
        entry.dragging = true
        reveal()
        dragTo(y)
        paint()
        return true
    end, function(input)
        dragTo(input.Position.Y)
    end, function()
        entry.dragging = false
        lastMove = os.clock()
        paint()
        if entry.onRelease then
            entry.onRelease()
        end
    end)

    local function follow()
        rail.AnchorPoint, rail.Position, rail.Size, rail.Visible = frame.AnchorPoint, frame.Position, frame.Size, frame.Visible
    end
    for _, property in ipairs({ "Position", "Size", "Visible" }) do
        frame:GetPropertyChangedSignal(property):Connect(follow)
    end
    frame:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
        update(true)
    end)
    frame:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
        update(false)
    end)
    frame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
        update(false)
    end)

    return entry
end

function Window:_scrollBy(entry, delta: number): boolean
    local frame = entry.frame
    local horizontal = frame.ScrollingDirection == Enum.ScrollingDirection.X
    local range = frame.AbsoluteCanvasSize - frame.AbsoluteWindowSize
    local limit = math.max(horizontal and range.X or range.Y, 0)
    if limit < 1 then
        return false
    end

    local current = entry.goal or (horizontal and frame.CanvasPosition.X or frame.CanvasPosition.Y)
    current = math.clamp(current, 0, limit)
    local goal = math.clamp(current + delta, 0, limit)
    if math.abs(goal - current) < 0.5 then
        return false
    end

    entry.goal = goal
    entry.token += 1
    local token = entry.token

    local tween = Tween(frame, SCROLL, {
        CanvasPosition = horizontal and Vector2.new(goal, 0) or Vector2.new(0, goal),
    })
    tween.Completed:Once(function()
        if entry.token == token then
            entry.goal = nil
        end
    end)
    return true
end

function Window:_wheel(direction: number)
    if self._nativeScroll or self._unloaded then
        return
    end

    local point = MousePoint()
    local function within(object: GuiObject): boolean
        local p, s = object.AbsolutePosition, object.AbsoluteSize
        return point.X >= p.X and point.X <= p.X + s.X
            and point.Y >= p.Y and point.Y <= p.Y + s.Y
    end

    local scope: Instance? = nil
    local floats = self._floats or {}
    for index = #floats, 1, -1 do
        local root = floats[index].Root
        if root.Visible and within(root) then
            scope = root
            break
        end
    end
    if not scope and (not self._shown or self._minimized or self._dialogClose or not within(self.Main)) then
        return
    end

    local candidates = {}
    local top = -math.huge
    for _, entry in ipairs(self._scrolls or {}) do
        local frame = entry.frame
        if within(frame) and IsShown(frame)
            and (scope == nil or frame:IsDescendantOf(scope))
            and (not entry.guard or entry.guard()) then
            if entry.priority > top then
                top = entry.priority
                candidates = { entry }
            elseif entry.priority == top then
                table.insert(candidates, entry)
            end
        end
    end
    table.sort(candidates, function(a, b)
        return Depth(a.frame) > Depth(b.frame)
    end)

    -- ticks in quick succession travel further, long lists don't take forever
    local now = os.clock()
    local latch = self._wheelLatch
    local quick = latch ~= nil and latch.dir == direction and now - latch.at < 0.08
    local pace = quick and math.min(latch.pace + 0.2, 1.8) or 1
    local step = direction * SCROLL_STEP * pace

    -- one gesture belongs to the list it started on. at its end the wheel is
    -- swallowed instead of handed to the page behind, until the wheel rests
    if latch and now - latch.at < WHEEL_LATCH and table.find(candidates, latch.entry) then
        latch.at, latch.dir, latch.pace = now, direction, pace
        if not self:_scrollBy(latch.entry, step) and latch.entry.bump then
            latch.entry.bump(direction)
        end
        return
    end

    for _, entry in ipairs(candidates) do
        if self:_scrollBy(entry, step) then
            self._wheelLatch = { entry = entry, at = now, dir = direction, pace = pace }
            return
        end
    end
    for _, entry in ipairs(candidates) do
        if entry.bump and entry.bump(direction) then
            return
        end
    end
end

local function WireReset(holder: GuiObject, button: GuiButton?, fn: () -> ())
    holder.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton2 then
            fn()
        end
    end)
    if button then
        button.MouseButton2Click:Connect(fn)
    end
end

local function BuildField(window, parent: Instance, theme)
    local box = Create("Frame", {
        Name = "Field",
        BackgroundColor3 = theme.HoverColor,
        BackgroundTransparency = 0.94,
        ClipsDescendants = true,
        Parent = parent,
    })
    ApplyCorner(box, 7)
    Recess(box, 0.7)
    window:_track(box, "BackgroundColor3", "HoverColor")

    local stroke = Create("UIStroke", { Color = theme.Accent, Transparency = 1, Parent = box })
    local glow = AddShadow(box, {
        BlurRadius = UDim.new(0, 10),
        Color = theme.Accent,
        Transparency = 1,
        ShowBehindParent = false,
        ZIndex = -2,
    })
    local isFocused = false
    window:_trackAccent(stroke, function(accent)
        stroke.Color = accent
        if glow then
            glow.Color = accent
        end
    end)

    local function setFocused(focused: boolean)
        isFocused = focused
        stroke.Color = window._theme.Accent
        Tween(stroke, FAST, { Transparency = focused and 0.45 or 1 })
        Tween(box, FAST, { BackgroundTransparency = focused and 0.9 or 0.94 })
        if glow then
            glow.Color = window._theme.Accent
            Tween(glow, FAST, { Transparency = focused and 0.6 or 1 })
        end
    end

    box.MouseEnter:Connect(function()
        if not isFocused then
            Tween(box, FAST, { BackgroundTransparency = 0.91 })
        end
    end)
    box.MouseLeave:Connect(function()
        if not isFocused then
            Tween(box, FAST, { BackgroundTransparency = 0.94 })
        end
    end)

    return box, setFocused
end

local function WireHover(window, holder: GuiObject, bg: Frame)
    local stroke = holder:FindFirstChildOfClass("UIStroke")
    local hovered = false

    holder.MouseEnter:Connect(function()
        hovered = true
        Tween(bg, FAST, { BackgroundTransparency = window._theme.HoverTransparency })
        if stroke then
            Tween(stroke, FAST, { Color = window._theme.Accent, Transparency = 0.75 })
        end
    end)
    holder.MouseLeave:Connect(function()
        hovered = false
        Tween(bg, MEDIUM, { BackgroundTransparency = 1 })
        if stroke then
            Tween(stroke, MEDIUM, { Color = window._theme.Stroke, Transparency = 0.955 })
        end
    end)
    window:_onThemeChanged(holder, function()
        if not hovered then
            return
        end
        bg.BackgroundTransparency = window._theme.HoverTransparency
        if stroke then
            stroke.Color = window._theme.Accent
        end
    end)
end

local function WireHeader(window, holder: GuiObject, topBar: GuiObject, bg: Frame, isOpen: () -> boolean)
    local clip = Create("Frame", {
        Name = "BackgroundClip",
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Size = UDim2.new(1, 0, 0, ROW_H),
        ZIndex = 0,
        Parent = holder,
    })
    bg.Parent = clip
    bg.Size = UDim2.new(1, 0, 0, ROW_H)

    local hovered = false
    local lastOpen: boolean? = nil
    local lastHover: boolean? = nil

    local function render(force: boolean?)
        local open = isOpen()
        if not force and open == lastOpen and hovered == lastHover then
            return
        end
        lastOpen, lastHover = open, hovered

        local base = window._theme.HoverTransparency
        Tween(bg, MEDIUM, {
            Size = UDim2.new(1, 0, 0, open and ROW_H + 12 or ROW_H),
            BackgroundTransparency = hovered and base or (open and math.clamp(base + 0.02, 0, 1) or 1),
        })
    end

    topBar.MouseEnter:Connect(function()
        hovered = true
        render()
    end)
    topBar.MouseLeave:Connect(function()
        hovered = false
        render()
    end)
    holder:GetPropertyChangedSignal("Size"):Connect(function()
        render()
    end)
    window:_onThemeChanged(holder, function()
        render(true)
    end)

    render(true)
end

local RIPPLE = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function WireClick(window, button: GuiButton, bg: Frame)
    button.MouseButton1Down:Connect(function()
        Tween(bg, FAST, {
            BackgroundTransparency = math.clamp(window._theme.HoverTransparency - 0.04, 0, 1),
        })

        local host = button.Parent
        if not host or not host:IsA("GuiObject") then
            return
        end
        local scale = math.max(window._scale and window._scale.Scale or 1, 0.01)
        local point = (MousePoint() - host.AbsolutePosition) / scale
        local reach = host.AbsoluteSize.X / scale * 2.2

        local ripple = Create("Frame", {
            Name = "Ripple",
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = window._theme.Accent,
            BackgroundTransparency = 0.8,
            Position = UDim2.fromOffset(point.X, point.Y),
            Size = UDim2.fromOffset(0, 0),
            ZIndex = 0,
            Parent = host,
        })
        Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = ripple })
        Tween(ripple, RIPPLE, {
            Size = UDim2.fromOffset(reach, reach),
            BackgroundTransparency = 1,
        }).Completed:Once(function()
            ripple:Destroy()
        end)
    end)
    button.MouseButton1Up:Connect(function()
        Tween(bg, FAST, { BackgroundTransparency = window._theme.HoverTransparency })
    end)
end

-- tooltip

function Window:_ensureTooltip()
    if self._tooltip then
        return self._tooltip
    end

    local theme = self._theme

    local tip = Create("Frame", {
        Name = "Tooltip",
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = theme.GradientBottom,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(0, 0),
        Visible = false,
        ZIndex = 5000,
        Parent = self.ScreenGui,
    })
    ApplyCorner(tip, 7)
    self:_track(tip, "BackgroundColor3", "GradientBottom")

    local shadow = ApplyShadow(tip, 16, 5, 1)

    local stroke = Create("UIStroke", { Color = theme.Stroke, Transparency = 1, Parent = tip })
    Shade(stroke, 0, 0, 0.6)
    self:_track(stroke, "Color", "Stroke")

    Pad(tip, 6, 10, 7, 10)

    local scale = Create("UIScale", { Scale = 1, Parent = tip })
    tip.AnchorPoint = Vector2.new(0, -0.3)

    local label = Create("TextLabel", {
        Name = "Text",
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(0, 0),
        FontFace = Fonts.Regular,
        RichText = true,
        TextColor3 = theme.PrimaryText,
        TextTransparency = 1,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = tip,
    })
    Create("UISizeConstraint", { MaxSize = Vector2.new(240, math.huge), Parent = label })
    self:_track(label, "TextColor3", "PrimaryText")

    self._tooltip = tip
    self._tipLabel = label
    self._tipStroke = stroke
    self._tipScale = scale
    self._tipShadow = shadow
    return tip
end

function Window:AttachTooltip(guiObject: GuiObject, text: any)
    local tip = self:_ensureTooltip()
    local label, stroke, scale, shadow = self._tipLabel, self._tipStroke, self._tipScale, self._tipShadow
    local hovering = false

    local function place()
        local mouse = UserInputService:GetMouseLocation()
        local view = self.ScreenGui.AbsoluteSize
        local size = tip.AbsoluteSize
        local x = math.clamp(mouse.X + 14, 6, math.max(view.X - size.X - 6, 6))
        local y = mouse.Y + 18
        if y + size.Y + 6 > view.Y then
            y = mouse.Y - size.Y - 10
        end
        tip.Position = UDim2.fromOffset(x, math.max(y, 6))
    end

    local function hide()
        hovering = false
        self._tooltipToken = (self._tooltipToken or 0) + 1
        local token = self._tooltipToken

        local fade = Tween(tip, FAST, { BackgroundTransparency = 1 })
        Tween(label, FAST, { TextTransparency = 1 })
        Tween(stroke, FAST, { Transparency = 1 })
        Tween(tip, FAST, { AnchorPoint = Vector2.new(0, -0.3) })
        SoftTween(shadow, FAST, { Transparency = 1 })
        fade.Completed:Once(function()
            if token == self._tooltipToken then
                tip.Visible = false
            end
        end)
    end

    guiObject.MouseEnter:Connect(function()
        hovering = true
        self._tooltipToken = (self._tooltipToken or 0) + 1
        local token = self._tooltipToken

        task.delay(0.4, function()
            if not hovering or token ~= self._tooltipToken or not guiObject.Parent then
                return
            end
            local value = text
            if type(text) == "function" then
                local ok, result = pcall(text)
                value = ok and result or nil
            end
            if value == nil or value == "" then
                return
            end

            label.Text = tostring(value)
            tip.Visible = true
            place()
            task.defer(place)

            Tween(tip, MEDIUM, { BackgroundTransparency = 0.02 })
            Tween(label, MEDIUM, { TextTransparency = 0 })
            Tween(stroke, MEDIUM, { Transparency = 0.86 })
            Tween(tip, MEDIUM, { AnchorPoint = Vector2.new(0, 0) })
            SoftTween(shadow, MEDIUM, { Transparency = 0.6 })
        end)
    end)

    guiObject.MouseLeave:Connect(hide)

    guiObject.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            hide()
        end
    end)

    guiObject.MouseMoved:Connect(function()
        if hovering and tip.Visible then
            place()
        end
    end)
end

-- button

function Category:AddButton(config: {
    Title: string?,
    Description: string?,
    Icon: (string | number)?,
    Tooltip: string?,
    Confirm: boolean?,
    Callback: (() -> ())?,
    })
    config = table.clone(config or {})
    local window = self._window
    local theme = window._theme
    local holder, bg = BuildHolder(window, self.ContainerScroll, theme, ROW_H, false)

    local titleLabel, descLabel = BuildInfo(window, holder, theme, config.Title or "Button", config.Description, 36)

    local icon = Create("ImageLabel", {
        Name = "ButtonIcon",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -20, 0.5, 0),
        Size = UDim2.fromOffset(16, 16),
        Image = ResolveIcon(config.Icon or 10734898194),
        ImageTransparency = 0.4,
        Parent = holder,
    })
    window:_track(icon, "ImageColor3", "IconColor")

    local button = Create("TextButton", {
        Name = "Button",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 20,
        Parent = holder,
    })

    WireHover(window, holder, bg)
    WireClick(window, button, bg)

    local hovering = false

    holder.MouseEnter:Connect(function()
        hovering = true
        Tween(icon, FAST, {
            ImageTransparency = 0,
            ImageColor3 = window._theme.Accent,
            Position = UDim2.new(1, -16, 0.5, 0),
        })
    end)
    holder.MouseLeave:Connect(function()
        hovering = false
        Tween(icon, MEDIUM, {
            ImageTransparency = 0.4,
            ImageColor3 = window._theme.IconColor,
            Position = UDim2.new(1, -20, 0.5, 0),
        })
    end)

    local baseTitle = config.Title or "Button"
    local armed = false
    local armToken = 0

    local function disarm()
        armed = false
        titleLabel.Text = baseTitle
        Tween(titleLabel, FAST, { TextColor3 = window._theme.PrimaryText })
    end

    window:_onThemeChanged(holder, function()
        if hovering then
            icon.ImageColor3 = window._theme.Accent
        end
        if armed then
            titleLabel.TextColor3 = Color3.fromRGB(235, 87, 87)
        end
    end)

    button.MouseButton1Click:Connect(function()
        icon.Size = UDim2.fromOffset(11, 11)
        Tween(icon, POP, { Size = UDim2.fromOffset(16, 16) })

        if config.Confirm and not armed then
            armed = true
            armToken += 1
            local token = armToken
            titleLabel.Text = "Click again to confirm"
            Tween(titleLabel, FAST, { TextColor3 = Color3.fromRGB(235, 87, 87) })
            task.delay(2.5, function()
                if armed and token == armToken then
                    disarm()
                end
            end)
            return
        end

        if armed then
            armToken += 1
            disarm()
        end

        if config.Callback then
            task.spawn(config.Callback)
        end
    end)

    local api = {}
    function api:SetTitle(t: string)
        baseTitle = t
        if not armed then
            titleLabel.Text = t
        end
    end
    function api:SetDescription(d: string) descLabel.Text = d end
    function api:SetIcon(i) ApplyIcon(icon, ResolveIcon(i)) end
    function api:SetVisible(v: boolean) holder.Visible = v end
    function api:Destroy() holder:Destroy() end
    api._holder = holder
    api._searchTitle = config.Title or "Button"
    api._searchDescription = config.Description or ""

    return self:_register(api, config)
end

-- toggle

function Window:_getToggleGroup(name: string)
    self._toggleGroups = self._toggleGroups or {}
    if not self._toggleGroups[name] then
        self._toggleGroups[name] = {}
    end
    return self._toggleGroups[name]
end

function Category:AddToggle(config: {
    Title: string?,
    Description: string?,
    Default: boolean?,
    Group: string?,
    Flag: string?,
    Tooltip: string?,
    Callback: ((value: boolean) -> ())?,
    })
    config = table.clone(config or {})
    local window = self._window
    local theme = window._theme
    local holder, bg = BuildHolder(window, self.ContainerScroll, theme, ROW_H, false)

    local titleLabel, descLabel = BuildInfo(window, holder, theme, config.Title or "Toggle", config.Description, 52)

    local track = Create("Frame", {
        Name = "Toggle",
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundColor3 = theme.Stroke,
        BackgroundTransparency = 0.88,
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(34, 20),
        Parent = holder,
    })
    ApplyCorner(track, 999)
    Shade(track, 0.18)
    Recess(track, 0.6)

    local knob = Create("Frame", {
        Name = "Knob",
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = theme.ToggleKnob,
        Position = UDim2.new(0, 3, 0.5, 0),
        Size = UDim2.fromOffset(14, 14),
        Parent = track,
    })
    ApplyCorner(knob, 999)
    Shade(knob, 0.14)
    ApplyShadow(knob, 4, 1, 0.65)
    local glow = ApplyShadow(track, 10, 0, 1, theme.Accent)

    local button = Create("TextButton", {
        Name = "Button",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 20,
        Parent = holder,
    })

    WireHover(window, holder, bg)
    WireClick(window, button, bg)

    local state = false

    local function visualUpdate(animate: boolean)
        local info = animate and MEDIUM or INSTANT
        local t = window._theme
        Tween(track, info, {
            BackgroundColor3 = state and t.Accent or t.Stroke,
            BackgroundTransparency = state and 0 or 0.88,
        })
        Tween(knob, info, {
            AnchorPoint = Vector2.new(state and 1 or 0, 0.5),
            Position = state and UDim2.new(1, -3, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
            BackgroundColor3 = state and t.ToggleKnobActive or t.ToggleKnob,
        })
        if glow then
            (glow :: any).Color = t.Accent
            Tween(glow, info, { Transparency = state and 0.62 or 1 })
        end
    end

    window:_onThemeChanged(holder, function()
        visualUpdate(false)
    end)

    local api = {}

    function api:Set(value: boolean, silent: boolean?)
        value = value == true
        if state == value then return end
        state = value
        visualUpdate(true)

        if config.Group and value then
            local group = window:_getToggleGroup(config.Group)
            for _, other in ipairs(group) do
                if other ~= api and other:Get() then
                    other:Set(false)
                end
            end
        end

        if not silent and config.Callback then
            task.spawn(config.Callback, state)
        end
    end

    function api:Get(): boolean
        return state
    end

    function api:SetTitle(t: string) titleLabel.Text = t end
    function api:SetDescription(d: string) descLabel.Text = d end
    function api:SetVisible(v: boolean) holder.Visible = v end
    function api:Destroy() holder:Destroy() end
    api._holder = holder
    api._searchTitle = config.Title or "Toggle"
    api._searchDescription = config.Description or ""
    api._flag = config.Flag
    api._configKind = "toggle"

    button.MouseButton1Down:Connect(function()
        Tween(knob, FAST, { Size = UDim2.fromOffset(18, 14) })
    end)
    local function releaseKnob()
        Tween(knob, MEDIUM, { Size = UDim2.fromOffset(14, 14) })
    end
    button.MouseButton1Up:Connect(releaseKnob)
    button.MouseLeave:Connect(releaseKnob)

    button.MouseButton1Click:Connect(function()
        api:Set(not state)
    end)

    if config.Group then
        table.insert(window:_getToggleGroup(config.Group), api)
    end

    if config.Default then
        state = true
        visualUpdate(false)
    end

    return self:_register(api, config)
end

-- separator

function Category:AddSeparator(config: { Text: string? })
    config = table.clone(config or {})
    local window = self._window
    local theme = window._theme

    local holder = Create("Frame", {
        Name = "SeperatorHolder",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 22),
        Parent = self.ContainerScroll,
    })

    local text = Create("TextLabel", {
        Name = "SeperatorText",
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(0, 0, 1, 0),
        FontFace = Fonts.Medium,
        Text = string.upper(config.Text or "Separator"),
        TextColor3 = theme.SecondaryText,
        TextTransparency = 0.2,
        TextSize = 10,
        Parent = holder,
    })
    window:_track(text, "TextColor3", "SecondaryText")

    local line = Create("Frame", {
        Name = "SeperatorBar",
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundColor3 = theme.Stroke,
        BackgroundTransparency = 0.92,
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(1, -20, 0, 1),
        Parent = holder,
    })
    window:_track(line, "BackgroundColor3", "Stroke")

    local function updateLine()
        local width = text.AbsoluteSize.X
        local gap = width > 0 and (width + 10) or 0
        line.Size = UDim2.new(1, -(20 + gap), 0, 1)
    end
    text:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateLine)
    task.defer(updateLine)

    local api = {}
    function api:SetText(t: string)
        text.Text = string.upper(t)
    end
    function api:SetVisible(v: boolean) holder.Visible = v end
    function api:Destroy() holder:Destroy() end
    api._holder = holder
    api._searchTitle = config.Text or "Separator"
    api._searchable = false

    return self:_register(api, config)
end

Category.AddSeperator = Category.AddSeparator

function Category:AddParagraph(config: { Title: string?, Content: string? })
    config = table.clone(config or {})
    local window = self._window
    local theme = window._theme

    local holder = Create("Frame", {
        Name = "ComponentHolder",
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = theme.HolderColor,
        BackgroundTransparency = theme.HolderTransparency,
        Size = UDim2.new(1, 0, 0, 0),
        Parent = self.ContainerScroll,
    })
    ApplyCorner(holder, 8)
    Shade(holder, 0, 0, 0.5)
    window:_track(holder, "BackgroundColor3", "HolderColor")
    window:_track(holder, "BackgroundTransparency", "HolderTransparency")
    local paragraphStroke = Create("UIStroke", { Color = theme.Stroke, Transparency = 0.955, Parent = holder })
    Shade(paragraphStroke, 0, 0, 0.8)
    window:_track(paragraphStroke, "Color", "Stroke")

    Pad(holder, 9, 10, 10, 10)
    Create("UIListLayout", {
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = holder,
    })

    local titleLabel = Create("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        LayoutOrder = 1,
        Size = UDim2.new(1, 0, 0, 16),
        FontFace = Fonts.Medium,
        Text = config.Title or "",
        TextColor3 = theme.PrimaryText,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Fit = true,
        RichText = true,
        Visible = (config.Title or "") ~= "",
        Parent = holder,
    })
    window:_track(titleLabel, "TextColor3", "PrimaryText")

    local contentLabel = Create("TextLabel", {
        Name = "Content",
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 2,
        Size = UDim2.new(1, 0, 0, 0),
        FontFace = Fonts.Regular,
        Text = config.Content or "",
        TextColor3 = theme.SecondaryText,
        TextSize = 12,
        TextWrapped = true,
        RichText = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Parent = holder,
    })
    window:_track(contentLabel, "TextColor3", "SecondaryText")

    local api = {}
    function api:SetTitle(t: string)
        titleLabel.Text = t
        titleLabel.Visible = t ~= ""
    end
    function api:SetDescription(t: string) contentLabel.Text = t end
    function api:SetContent(t: string) api:SetDescription(t) end
    function api:SetVisible(v: boolean) holder.Visible = v end
    function api:Destroy() holder:Destroy() end
    api._holder = holder
    api._searchTitle = config.Title or ""
    api._searchDescription = config.Content or ""
    api._searchable = false

    return self:_register(api, config)
end

-- slider

function Category:AddSlider(config: {
    Title: string?,
    Description: string?,
    Min: number?,
    Max: number?,
    Default: (number | {number})?,
    Range: boolean?,
    Increment: number?,
    Suffix: string?,
    Flag: string?,
    Tooltip: string?,
    Watch: (() -> number)?,
    Callback: ((value: number, upper: number?) -> ())?,
    })
    config = table.clone(config or {})
    local window = self._window
    local theme = window._theme
    local HANDLE_W, TIP_H, BODY_H, BOX_GAP = 12, 12, 8, 14

    local minValue, maxValue = config.Min or 0, config.Max or 100
    if maxValue < minValue then
        minValue, maxValue = maxValue, minValue
    end
    if maxValue == minValue then
        maxValue = minValue + 1
    end
    local increment = math.abs(config.Increment or 1)
    if increment <= 0 then
        increment = 1
    end
    local suffix = config.Suffix or ""
    local default: any = config.Default
    local ranged = config.Range == true or type(default) == "table"
    local precision = math.min(#(string.match(tostring(increment), "%.(%d+)") or ""), 6)

    local function snap(raw: number): number
        local scale = 10 ^ precision
        local stepped = math.floor((math.clamp(raw, minValue, maxValue) - minValue) / increment + 0.5) * increment + minValue
        return math.clamp(math.floor(stepped * scale + 0.5) / scale, minValue, maxValue)
    end

    local function format(value: number): string
        if precision <= 0 then
            return tostring(math.floor(value + 0.5))
        end
        return string.format("%." .. precision .. "f", value)
    end

    -- a single slider is a range whose lower end is pinned to the minimum
    local lo, hi = minValue, snap(type(default) == "number" and default or minValue)
    if ranged then
        local pair = type(default) == "table" and default or {}
        lo, hi = snap(tonumber(pair[1]) or minValue), snap(tonumber(pair[2]) or maxValue)
        if lo > hi then
            lo, hi = hi, lo
        end
    end
    local defaultLo, defaultHi = lo, hi

    local longest = math.max(#format(minValue), #format(maxValue)) + (utf8.len(suffix) or #suffix)
    local boxW = math.clamp(math.floor(longest * 6.7 + 0.5) + 16, 40, 96)
    local reserved = ranged and boxW * 2 + BOX_GAP or boxW
    local rowH = ranged and 60 or 50

    local holder, background = BuildHolder(window, self.ContainerScroll, theme, rowH)

    local titleLabel = Create("TextLabel", {
        Name = "SliderTitle",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 8),
        Size = UDim2.new(1, -(reserved + 26), 0, 16),
        FontFace = Fonts.Medium,
        Text = config.Title or "Slider",
        TextColor3 = theme.PrimaryText,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        RichText = true,
        Fit = true,
        Parent = holder,
    })
    window:_track(titleLabel, "TextColor3", "PrimaryText")

    -- one value box, or one for each end of a range
    local boxes = {}
    local function makeBox(name: string, right: number, hint: string)
        local field, setFocused = BuildField(window, holder, theme)
        field.Name = "ValueField"
        field.AnchorPoint = Vector2.new(1, 0)
        field.Position = UDim2.new(1, -right, 0, 6)
        field.Size = UDim2.fromOffset(boxW, 20)
        field.ZIndex = 6
        local input = Create("TextBox", {
            Name = "ValueText",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            FontFace = Fonts.Mono,
            TextColor3 = theme.SecondaryText,
            TextSize = 11,
            ClearTextOnFocus = false,
            ZIndex = 6,
            Parent = field,
        })
        window:AttachTooltip(field, hint)
        boxes[name] = {
            input = input,
            stroke = field:FindFirstChildOfClass("UIStroke"),
            focus = setFocused,
            editing = false,
        }
    end
    makeBox("hi", 8, ranged and "Upper end, click to type" or "Click to type an exact value")
    if ranged then
        makeBox("lo", 8 + boxW + BOX_GAP, "Lower end, click to type")
        local dash = Create("Frame", {
            Name = "Dash",
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = theme.SecondaryText,
            BackgroundTransparency = 0.45,
            Position = UDim2.new(1, -(8 + boxW + BOX_GAP / 2), 0, 16),
            Size = UDim2.fromOffset(6, 1),
            Parent = holder,
        })
        window:_track(dash, "BackgroundColor3", "SecondaryText")
    end

    local descriptionLabel = Create("TextLabel", {
        Name = "SliderDescription",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 25),
        Size = UDim2.new(1, -20, 0, 14),
        FontFace = Fonts.Regular,
        Text = config.Description or "",
        TextColor3 = theme.SecondaryText,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        RichText = true,
        Fit = true,
        Parent = holder,
    })
    window:_track(descriptionLabel, "TextColor3", "SecondaryText")

    local sliderButton = Create("TextButton", {
        Name = "SliderBtn",
        AnchorPoint = Vector2.new(0, 1),
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 2, 1, -4),
        Size = UDim2.new(1, -4, 0, ranged and 30 or 20),
        ZIndex = 5,
        Parent = holder,
    })

    -- a range keeps room under the track for its handles and beside it for their width
    local inset = ranged and HANDLE_W + 4 or 8
    local track = Create("Frame", {
        Name = "Track",
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = theme.SliderEmpty,
        Position = ranged and UDim2.fromOffset(inset, 7) or UDim2.new(0, inset, 0.5, 0),
        Size = UDim2.new(1, -inset * 2, 0, 4),
        Parent = sliderButton,
    })
    ApplyCorner(track, 999)
    window:_track(track, "BackgroundColor3", "SliderEmpty")

    local fill = Create("Frame", {
        Name = "SliderFill",
        BackgroundColor3 = theme.Accent,
        Size = UDim2.fromScale(0, 1),
        Parent = track,
    })
    ApplyCorner(fill, 999)
    Shade(fill, 0.28, 0, 0, 180)
    window:_trackAccent(fill, function(accent)
        fill.BackgroundColor3 = accent
    end)

    local knob: any, knobGlow: any = nil, nil
    local handles = {}
    if ranged then
        -- text selection handles. each one hangs from its end of the range: a
        -- straight edge on the value, a slope falling away from the range, a
        -- square foot to hold. they face apart, so they never cover each other
        for name, inner in pairs({ lo = 1, hi = 0 }) do
            local handle = Create("Frame", {
                Name = "Handle",
                AnchorPoint = Vector2.new(inner, 0),
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(HANDLE_W, TIP_H + BODY_H),
                ZIndex = 2,
                Parent = track,
            })
            local tip = Create("Frame", {
                Name = "Tip",
                BackgroundColor3 = theme.Accent,
                Size = UDim2.fromOffset(HANDLE_W, TIP_H),
                Parent = handle,
            })
            -- the square loses the half above its diagonal
            Create("UIGradient", {
                Rotation = inner == 1 and 45 or 135,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(0.47, 1),
                    NumberSequenceKeypoint.new(0.53, 0),
                    NumberSequenceKeypoint.new(1, 0),
                }),
                Parent = tip,
            })
            local body = Create("Frame", {
                Name = "Body",
                BackgroundColor3 = theme.Accent,
                Position = UDim2.fromOffset(0, TIP_H - 1),
                Size = UDim2.fromOffset(HANDLE_W, BODY_H + 1),
                Parent = handle,
            })
            ApplyCorner(body, 0, 0, 0, 4, 4)
            ApplyShadow(body, 4, 2, 0.7)
            handles[name] = {
                frame = handle,
                tip = tip,
                body = body,
                glow = AddShadow(body, {
                    BlurRadius = UDim.new(0, 9),
                    Color = theme.Accent,
                    Transparency = 1,
                    ShowBehindParent = false,
                    ZIndex = -2,
                }),
            }
        end
    else
        knob = Create("Frame", {
            Name = "Knob",
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = theme.ToggleKnobActive,
            Position = UDim2.fromScale(0, 0.5),
            Size = UDim2.fromOffset(12, 12),
            ZIndex = 2,
            Parent = track,
        })
        ApplyCorner(knob, 999)
        Create("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.8, Parent = knob })
        ApplyShadow(knob, 5, 1, 0.6)
        knobGlow = AddShadow(knob, {
            BlurRadius = UDim.new(0, 10),
            Color = theme.Accent,
            Transparency = 1,
            ZIndex = -2,
        })
        window:_track(knob, "BackgroundColor3", "ToggleKnobActive")
    end

    local function layout()
        local hasDescription = descriptionLabel.Text ~= ""
        descriptionLabel.Visible = hasDescription
        holder.Size = UDim2.new(1, 0, 0, hasDescription and rowH + 14 or rowH)
    end
    descriptionLabel:GetPropertyChangedSignal("Text"):Connect(layout)
    layout()

    WireHover(window, holder, background)

    local held, hovering = false, false
    local grabbed: string? = nil -- "lo" or "hi" while a handle is held
    local offset = 0             -- pointer to handle edge, so a grabbed handle does not jump

    -- nothing changes size here, a handle that grows under the pointer looks like it slipped
    local function mood()
        local t = window._theme
        if knob then
            local size = held and 16 or (hovering and 14 or 12)
            Tween(knob, FAST, { Size = UDim2.fromOffset(size, size) })
            if knobGlow then
                knobGlow.Color = t.Accent
                Tween(knobGlow, FAST, { Transparency = held and 0.35 or (hovering and 0.7 or 1) })
            end
        end
        for name, handle in pairs(handles) do
            local active = grabbed == name
            local color = t.Accent:Lerp(Color3.new(1, 1, 1), active and 0.28 or (hovering and 0.1 or 0))
            Tween(handle.tip, FAST, { BackgroundColor3 = color })
            Tween(handle.body, FAST, { BackgroundColor3 = color })
            if handle.glow then
                handle.glow.Color = t.Accent
                Tween(handle.glow, FAST, { Transparency = active and 0.4 or (hovering and 0.78 or 1) })
            end
        end
        -- the box of the end being moved lights up with it
        for name, box in pairs(boxes) do
            local active = box.editing or (held and (not ranged or grabbed == name))
            Tween(box.input, FAST, { TextColor3 = active and t.PrimaryText or t.SecondaryText })
            if box.stroke then
                Tween(box.stroke, FAST, { Transparency = box.editing and 0.45 or ((hovering or active) and 0.8 or 1) })
            end
        end
    end
    window:_onThemeChanged(holder, mood)

    holder.MouseEnter:Connect(function()
        hovering = true
        mood()
    end)
    holder.MouseLeave:Connect(function()
        hovering = false
        mood()
    end)

    local function render(animate: boolean)
        local info = animate and FAST or INSTANT
        local span = maxValue - minValue
        local from, to = (lo - minValue) / span, (hi - minValue) / span
        Tween(fill, info, { Position = UDim2.fromScale(from, 0), Size = UDim2.fromScale(to - from, 1) })
        if knob then
            Tween(knob, info, { Position = UDim2.fromScale(to, 0.5) })
        else
            Tween(handles.lo.frame, info, { Position = UDim2.fromScale(from, 0) })
            Tween(handles.hi.frame, info, { Position = UDim2.fromScale(to, 0) })
        end
        for name, box in pairs(boxes) do
            if not box.editing then
                box.input.Text = format(name == "lo" and lo or hi) .. suffix
            end
        end
    end

    local function apply(newLo: number, newHi: number, silent: boolean?, animate: boolean?): boolean
        newLo, newHi = ranged and snap(newLo) or minValue, snap(newHi)
        if newLo > newHi then
            newLo, newHi = newHi, newLo
        end
        if newLo == lo and newHi == hi then
            return false
        end
        lo, hi = newLo, newHi
        render(animate == true)
        if not silent and config.Callback then
            if ranged then
                task.spawn(config.Callback, lo, hi)
            else
                task.spawn(config.Callback, hi)
            end
        end
        return true
    end

    for name, box in pairs(boxes) do
        local input = box.input
        input.Focused:Connect(function()
            box.editing = true
            box.focus(true)
            input.Text = format(name == "lo" and lo or hi)
            mood()
            task.defer(function()
                if box.editing and input:IsFocused() then
                    input.SelectionStart = 1
                    input.CursorPosition = #input.Text + 1
                end
            end)
        end)
        input.FocusLost:Connect(function(enterPressed)
            box.editing = false
            box.focus(false)
            local typed = tonumber((string.gsub(string.gsub(input.Text, ",", "."), "[^%d%.%-]", "")))
            local done = false
            if typed then
                typed = snap(typed)
                -- the typed number wins, the other end gives way instead of refusing it
                if name == "lo" then
                    done = apply(typed, math.max(hi, typed), false, true)
                else
                    done = apply(math.min(lo, typed), typed, false, true)
                end
            end
            if not done then
                render(false)
            end
            mood()
            if enterPressed and name == "lo" then
                task.defer(function()
                    boxes.hi.input:CaptureFocus()
                end)
            end
        end)
    end

    WireReset(holder, sliderButton, function()
        apply(defaultLo, defaultHi, false, true)
    end)

    -- screen x of a value on the track, and back
    local function edge(value: number): number
        return track.AbsolutePosition.X + (value - minValue) / (maxValue - minValue) * track.AbsoluteSize.X
    end

    local function valueAt(x: number): number
        local width = track.AbsoluteSize.X
        if width <= 0 then
            return hi
        end
        return snap(minValue + math.clamp((x - track.AbsolutePosition.X) / width, 0, 1) * (maxValue - minValue))
    end

    local function follow(input: InputObject)
        local value = valueAt(input.Position.X + offset)
        if grabbed == "lo" then
            apply(math.min(value, hi), hi, false, true)
        else
            apply(lo, math.max(value, lo), false, true)
        end
    end

    Drag(sliderButton, function(input)
        held, grabbed, offset = true, "hi", 0
        if ranged then
            local x = input.Position.X
            local loX, hiX = edge(lo), edge(hi)
            local below = input.Position.Y > track.AbsolutePosition.Y + track.AbsoluteSize.Y
            if below and x <= loX and x >= loX - HANDLE_W - 4 then
                grabbed, offset = "lo", loX - x
            elseif below and x >= hiX and x <= hiX + HANDLE_W + 4 then
                offset = hiX - x
            elseif x < loX or (x <= hiX and x - loX < hiX - x) then
                grabbed = "lo" -- a press on the track moves the nearer end there
            end
        end
        mood()
        follow(input)
        return true
    end, follow, function()
        held, grabbed = false, nil
        mood()
    end)

    local api = {}
    function api:Set(value: any, silent: boolean?)
        if ranged then
            if type(value) == "table" and type(value[1]) == "number" and type(value[2]) == "number" then
                apply(value[1], value[2], silent, true)
            end
        elseif type(value) == "number" then
            apply(minValue, value, silent, true)
        end
    end
    function api:Get(): any
        if ranged then
            return { lo, hi }
        end
        return hi
    end
    function api:SetTitle(text: string) titleLabel.Text = text end
    function api:SetDescription(text: string) descriptionLabel.Text = text end
    api._holder = holder
    api._searchTitle = config.Title or "Slider"
    api._configKind = "slider"

    if config.Watch and not ranged then
        local watch = RunService.Heartbeat:Connect(function()
            if held or boxes.hi.editing then
                return
            end
            local ok, current = pcall(config.Watch)
            if ok and type(current) == "number" then
                apply(minValue, current, true, true)
            end
        end)
        holder.Destroying:Connect(function()
            watch:Disconnect()
        end)
    end

    render(false)
    return self:_register(api, config)
end

-- input

function Category:AddInput(config: {
    Title: string?,
    Description: string?,
    Placeholder: string?,
    Default: string?,
    ClearOnFocus: boolean?,
    Flag: string?,
    Tooltip: string?,
    Callback: ((text: string) -> ())?,
    })
    config = table.clone(config or {})
    local window = self._window
    local theme = window._theme
    local holder, bg = BuildHolder(window, self.ContainerScroll, theme, ROW_H, false)

    local titleLabel, descLabel = BuildInfo(window, holder, theme, config.Title or "Input", config.Description, 146)

    local field, setFocused = BuildField(window, holder, theme)
    field.AnchorPoint = Vector2.new(1, 0.5)
    field.Position = UDim2.new(1, -10, 0.5, 0)
    field.Size = UDim2.fromOffset(130, 26)

    local textBox = Create("TextBox", {
        Name = "InputText",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 0),
        Size = UDim2.new(1, -16, 1, 0),
        FontFace = Fonts.Regular,
        PlaceholderText = config.Placeholder or "Input",
        PlaceholderColor3 = theme.SecondaryText,
        Text = config.Default or "",
        ClearTextOnFocus = config.ClearOnFocus or false,
        TextColor3 = theme.PrimaryText,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = field,
    })
    window:_track(textBox, "TextColor3", "PrimaryText")
    window:_track(textBox, "PlaceholderColor3", "SecondaryText")

    local function alignText()
        local overflow = textBox.TextBounds.X > textBox.AbsoluteSize.X
        textBox.TextXAlignment = overflow and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
    end
    textBox:GetPropertyChangedSignal("TextBounds"):Connect(alignText)

    WireHover(window, holder, bg)

    local api = {}
    function api:Set(text: string, silent: boolean?)
        textBox.Text = tostring(text)
        if not silent and config.Callback then
            task.spawn(config.Callback, textBox.Text)
        end
    end
    function api:Get(): string return textBox.Text end
    function api:SetTitle(t: string) titleLabel.Text = t end
    function api:SetDescription(d: string) descLabel.Text = d end
    function api:SetVisible(v: boolean) holder.Visible = v end
    function api:Destroy() holder:Destroy() end
    api._holder = holder
    api._searchTitle = config.Title or "Input"
    api._searchDescription = config.Description or ""
    api._flag = config.Flag
    api._configKind = "input"

    textBox.Focused:Connect(function()
        setFocused(true)
    end)
    textBox.FocusLost:Connect(function()
        setFocused(false)
        if config.Callback then
            task.spawn(config.Callback, textBox.Text)
        end
    end)

    return self:_register(api, config)
end

-- keybind

local KeyNames = {
    [Enum.KeyCode.Unknown] = "None",
    [Enum.KeyCode.LeftControl] = "LCtrl",
    [Enum.KeyCode.RightControl] = "RCtrl",
    [Enum.KeyCode.LeftShift] = "LShift",
    [Enum.KeyCode.RightShift] = "RShift",
    [Enum.KeyCode.LeftAlt] = "LAlt",
    [Enum.KeyCode.RightAlt] = "RAlt",
    [Enum.KeyCode.Space] = "Space",
    [Enum.KeyCode.Return] = "Enter",
    [Enum.KeyCode.Insert] = "Ins",
    [Enum.KeyCode.Delete] = "Del",
}

local KEYBIND_MODES = {
    { id = "Toggle", hint = "Press on / off" },
    { id = "Hold", hint = "While held" },
    { id = "Always", hint = "Always on" },
}

function Window:_closeMenu(outside: boolean?)
    local menu = self._menu
    if not menu then
        return
    end
    self._menu = nil
    self._menuClosedAt = os.clock()
    self._menuAnchor = outside and menu.anchor or nil
    menu.conn:Disconnect()

    local frame = menu.frame
    Tween(menu.scale, FAST, { Scale = 0.95 })
    Tween(frame, FAST, { GroupTransparency = 1 }).Completed:Once(function()
        frame:Destroy()
    end)
end

function Window:_openMenu(anchor: GuiObject, items: {{[string]: any}})
    if self._menuAnchor == anchor and os.clock() - (self._menuClosedAt or 0) < 0.3 then
        return
    end
    self:_closeMenu()

    local theme = self._theme
    local WIDTH, ROW = 156, 26

    local frame = Create("CanvasGroup", {
        Name = "Menu",
        Active = true,
        BackgroundColor3 = theme.GradientBottom,
        GroupTransparency = 1,
        Size = UDim2.fromOffset(WIDTH, #items * ROW + math.max(#items - 1, 0) * 2 + 8),
        ZIndex = 4000,
        Parent = self.ScreenGui,
    })
    ApplyCorner(frame, 9)
    local stroke = Create("UIStroke", { Color = theme.Stroke, Transparency = 0.86, Parent = frame })
    Shade(stroke, 0, 0, 0.6)
    local scale = Create("UIScale", { Scale = 0.95, Parent = frame })
    Pad(frame, 4, 4, 4, 4)
    Create("UIListLayout", {
        Padding = UDim.new(0, 2),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = frame,
    })

    for index, item in ipairs(items) do
        local selected = item.Selected == true
        local idle = selected and 0.84 or 1

        local row = Create("TextButton", {
            Name = "Item",
            BackgroundColor3 = selected and theme.Accent or theme.HoverColor,
            BackgroundTransparency = idle,
            LayoutOrder = index,
            Size = UDim2.new(1, 0, 0, ROW),
            Parent = frame,
        })
        ApplyCorner(row, 6)

        Create("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(9, 0),
            Size = UDim2.new(0.5, 0, 1, 0),
            FontFace = Fonts.Medium,
            Text = item.Text or "",
            TextColor3 = selected and theme.PrimaryText or theme.SecondaryText,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = row,
        })
        Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -9, 0, 0),
            Size = UDim2.new(0.6, 0, 1, 0),
            FontFace = Fonts.Regular,
            Text = item.Hint or "",
            TextColor3 = theme.SecondaryText,
            TextTransparency = 0.35,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = row,
        })

        row.MouseEnter:Connect(function()
            Tween(row, FAST, { BackgroundTransparency = selected and 0.78 or self._theme.HoverTransparency })
        end)
        row.MouseLeave:Connect(function()
            Tween(row, FAST, { BackgroundTransparency = idle })
        end)
        row.MouseButton1Click:Connect(function()
            self:_closeMenu()
            if item.Callback then
                task.spawn(item.Callback)
            end
        end)
    end

    local view = self.ScreenGui.AbsoluteSize
    local origin = self.ScreenGui.AbsolutePosition
    local ap = anchor.AbsolutePosition - origin
    local as = anchor.AbsoluteSize
    local height = frame.Size.Y.Offset
    local x = math.clamp(ap.X + as.X - WIDTH, 6, math.max(view.X - WIDTH - 6, 6))
    local y = ap.Y + as.Y + 6
    if y + height + 6 > view.Y then
        y = ap.Y - height - 6
    end
    frame.Position = UDim2.fromOffset(x, y)

    local conn = self:_connect(UserInputService.InputBegan, function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.MouseButton2
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        local p, s = frame.AbsolutePosition, frame.AbsoluteSize
        local point = input.Position
        if point.X < p.X or point.X > p.X + s.X or point.Y < p.Y or point.Y > p.Y + s.Y then
            self:_closeMenu(true)
        end
    end)

    self._menu = { frame = frame, scale = scale, conn = conn, anchor = anchor }
    Tween(scale, MEDIUM, { Scale = 1 })
    Tween(frame, MEDIUM, { GroupTransparency = 0 })
end

function Category:AddKeybind(config: {
    Title: string?,
    Description: string?,
    Default: Enum.KeyCode?,
    Mode: string?,
    ModeSwitch: boolean?,
    Flag: string?,
    Tooltip: string?,
    Callback: ((value: any) -> ())?,
    Pressed: ((key: Enum.KeyCode) -> ())?,
    Released: ((key: Enum.KeyCode) -> ())?,
    ChangedCallback: ((key: Enum.KeyCode) -> ())?,
    ModeChanged: ((mode: string) -> ())?,
    })
    config = table.clone(config or {})
    local window = self._window
    local theme = window._theme
    local holder, bg = BuildHolder(window, self.ContainerScroll, theme, ROW_H, false)

    local mode = (config.Mode == "Toggle" or config.Mode == "Hold" or config.Mode == "Always") and config.Mode or "Press"
    local stateful = mode ~= "Press"
    local canSwitch = stateful and config.ModeSwitch ~= false

    local titleLabel, descLabel = BuildInfo(window, holder, theme,
        config.Title or "Keybind", config.Description, stateful and 164 or 100)

    local cluster = Create("Frame", {
        Name = "KeybindCluster",
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(190, 24),
        ZIndex = 5,
        Parent = holder,
    })
    Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = cluster,
    })

    local modeTag = Create("TextButton", {
        Name = "Mode",
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = theme.HoverColor,
        BackgroundTransparency = 0.95,
        LayoutOrder = 2,
        Size = UDim2.fromOffset(0, 24),
        FontFace = Fonts.Medium,
        Text = mode,
        TextColor3 = theme.SecondaryText,
        TextSize = 11,
        Visible = stateful,
        ZIndex = 5,
        Parent = cluster,
    })
    ApplyCorner(modeTag, 6)
    Pad(modeTag, 0, canSwitch and 22 or 8, 0, 8)
    window:_track(modeTag, "TextColor3", "SecondaryText")
    window:_track(modeTag, "BackgroundColor3", "HoverColor")

    if canSwitch then
        local caret = Create("ImageLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, 16, 0.5, 0),
            Size = UDim2.fromOffset(10, 10),
            Image = ResolveIcon(10709790948),
            ImageTransparency = 0.4,
            Parent = modeTag,
        })
        window:_track(caret, "ImageColor3", "IconColor")
    end

    local chip = Create("TextButton", {
        Name = "SetKeybindBtn",
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = theme.HoverColor,
        BackgroundTransparency = 0.93,
        LayoutOrder = 3,
        Size = UDim2.fromOffset(0, 24),
        FontFace = Fonts.Mono,
        TextColor3 = theme.SecondaryText,
        TextSize = 12,
        ZIndex = 5,
        Parent = cluster,
    })
    ApplyCorner(chip, 6)
    Pad(chip, 0, 8, 0, 8)
    Create("UISizeConstraint", { MinSize = Vector2.new(28, 24), Parent = chip })
    local chipStroke = Create("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = theme.Stroke,
        Transparency = 0.92,
        Parent = chip,
    })

    WireHover(window, holder, bg)

    local currentKey = config.Default or Enum.KeyCode.K
    local listening = false
    local held = false
    local heldKey: Enum.KeyCode? = nil
    local active = mode == "Always"
    local chipHover = false
    local api = {}

    local function keyLabel(key: Enum.KeyCode): string
        return KeyNames[key] or key.Name
    end

    local kbEntry = window:_registerKeybindEntry(config.Title or "Keybind", function()
        return keyLabel(currentKey)
    end)

    local function render(animate: boolean?)
        local t = window._theme
        local info = animate == false and INSTANT or FAST

        chip.Text = listening and "Press a key" or keyLabel(currentKey)
        modeTag.Text = mode

        Tween(chip, info, {
            TextColor3 = listening and t.Accent or (active and t.PrimaryText or t.SecondaryText),
            BackgroundColor3 = active and t.Accent or t.HoverColor,
            BackgroundTransparency = active and 0.8 or ((held or chipHover) and 0.86 or 0.93),
        })
        Tween(chipStroke, info, {
            Color = (listening or active) and t.Accent or t.Stroke,
            Transparency = listening and 0.2 or (active and 0.5 or (held and 0.8 or 0.9)),
        })

        kbEntry.down = held
        kbEntry.active = active
        kbEntry.stateful = stateful
        window:_renderKeybindEntry(kbEntry, animate)
    end

    chip.MouseEnter:Connect(function()
        chipHover = true
        render(true)
    end)
    chip.MouseLeave:Connect(function()
        chipHover = false
        render(true)
    end)
    window:_onThemeChanged(holder, function()
        render(false)
    end)

    local function setActive(value: boolean, silent: boolean?)
        if active == value then
            render(true)
            return
        end
        active = value
        render(true)
        if not silent and config.Callback then
            task.spawn(config.Callback, active)
        end
    end

    local function stopListening()
        listening = false
        task.defer(function()
            if window._capturing == api then
                window._capturing = nil
            end
        end)
    end

    local function release()
        if not held then
            return
        end
        held = false
        if config.Released and heldKey then
            task.spawn(config.Released, heldKey)
        end
        heldKey = nil
        if mode == "Hold" then
            setActive(false)
        else
            render(true)
        end
    end

    function api:Set(key: Enum.KeyCode, silent: boolean?)
        if typeof(key) ~= "EnumItem" then return end
        currentKey = key
        render(true)
        if window._keybindFrame and window._keybindFrame.Visible then
            window:_refreshKeybindList()
        end
        if not silent and config.ChangedCallback then
            task.spawn(config.ChangedCallback, key)
        end
    end
    function api:Get(): Enum.KeyCode return currentKey end

    function api:GetState(): boolean return active end
    function api:SetState(value: boolean, silent: boolean?)
        if stateful and mode ~= "Always" then
            setActive(value == true, silent)
        end
    end

    function api:GetMode(): string return mode end
    function api:SetMode(newMode: string)
        if not stateful or newMode == mode then return end
        if newMode ~= "Toggle" and newMode ~= "Hold" and newMode ~= "Always" then return end
        mode = newMode
        if mode == "Always" then
            setActive(true)
        elseif mode == "Hold" then
            setActive(held)
        else
            render(true)
        end
        if config.ModeChanged then
            task.spawn(config.ModeChanged, mode)
        end
    end

    function api:SetTitle(t: string)
        titleLabel.Text = t
        kbEntry.title = t
        if window._keybindFrame and window._keybindFrame.Visible then
            window:_refreshKeybindList()
        end
    end
    function api:SetDescription(d: string) descLabel.Text = d end
    function api:SetVisible(v: boolean) holder.Visible = v end
    api._holder = holder
    api._searchTitle = config.Title or "Keybind"
    api._searchDescription = config.Description or ""
    api._flag = config.Flag
    api._configKind = "keybind"

    chip.MouseButton1Click:Connect(function()
        listening = true
        window._capturing = api
        render(true)
    end)

    if canSwitch then
        local function openModeMenu(anchor: GuiObject)
            local items = {}
            for _, option in ipairs(KEYBIND_MODES) do
                table.insert(items, {
                    Text = option.id,
                    Hint = option.hint,
                    Selected = option.id == mode,
                    Callback = function()
                        api:SetMode(option.id)
                    end,
                })
            end
            window:_openMenu(anchor, items)
        end

        modeTag.MouseEnter:Connect(function()
            Tween(modeTag, FAST, { BackgroundTransparency = 0.9 })
        end)
        modeTag.MouseLeave:Connect(function()
            Tween(modeTag, FAST, { BackgroundTransparency = 0.95 })
        end)
        modeTag.MouseButton1Click:Connect(function()
            openModeMenu(modeTag)
        end)
        chip.MouseButton2Click:Connect(function()
            openModeMenu(chip)
        end)
        window:AttachTooltip(modeTag, "Change how this keybind behaves")
    end

    local beganConn = UserInputService.InputBegan:Connect(function(input, processed)
        if listening then
            if input.UserInputType == Enum.UserInputType.Keyboard then
                stopListening()
                if input.KeyCode == Enum.KeyCode.Escape then
                    render(true)
                elseif input.KeyCode == Enum.KeyCode.Backspace then
                    api:Set(Enum.KeyCode.Unknown)
                else
                    api:Set(input.KeyCode)
                end
            elseif input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.MouseButton2
                or input.UserInputType == Enum.UserInputType.Touch then
                stopListening()
                render(true)
            end
            return
        end

        if processed or window._capturing then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard
            or currentKey == Enum.KeyCode.Unknown
            or input.KeyCode ~= currentKey then
            return
        end

        held = true
        heldKey = currentKey
        if config.Pressed then
            task.spawn(config.Pressed, currentKey)
        end

        if mode == "Toggle" then
            setActive(not active)
        elseif mode == "Hold" then
            setActive(true)
        elseif mode == "Always" then
            render(true)
        else
            render(true)
            if config.Callback then
                task.spawn(config.Callback, currentKey)
            end
        end
    end)

    local endedConn = UserInputService.InputEnded:Connect(function(input)
        if not held or input.UserInputType ~= Enum.UserInputType.Keyboard or input.KeyCode ~= heldKey then
            return
        end
        release()
    end)

    local focusConn = UserInputService.WindowFocusReleased:Connect(release)

    function api:Destroy()
        beganConn:Disconnect()
        endedConn:Disconnect()
        focusConn:Disconnect()
        if window._capturing == api then
            window._capturing = nil
        end
        if window._keybindEntries then
            for i, e in ipairs(window._keybindEntries) do
                if e == kbEntry then
                    table.remove(window._keybindEntries, i)
                    break
                end
            end
        end
        holder:Destroy()
    end

    render(false)
    return self:_register(api, config)
end

-- dropdown

function Category:AddDropdown(config: {
    Title: string?,
    Description: string?,
    Values: {string}?,
    Default: (string | {string})?,
    Multi: boolean?,
    Searchable: boolean?,
    Flag: string?,
    Tooltip: string?,
    Callback: ((selected: any) -> ())?,
    })
    config = table.clone(config or {})
    local window = self._window
    local theme = window._theme
    local provider = type(config.Values) == "function" and config.Values or nil
    local values = provider and {} or table.clone(config.Values or {})
    local multi = config.Multi or false
    local searchable = config.Searchable ~= false

    local OPT_H, OPT_GAP, MAX_LIST = 30, 2, 186
    local LIST_PAD = 6
    local SEARCH_H = searchable and 36 or 0

    local holder, bg = BuildHolder(window, self.ContainerScroll, theme, ROW_H, false)
    bg.Size = UDim2.new(1, 0, 0, ROW_H)

    local topBar = Create("Frame", {
        Name = "TopBar",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, ROW_H),
        Parent = holder,
    })
    local titleLabel, descLabel = BuildInfo(window, topBar, theme, config.Title or "Dropdown", config.Description, 136)

    local arrow = Create("ImageLabel", {
        Name = "DropdownCollapse",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -18, 0.5, 0),
        Size = UDim2.fromOffset(14, 14),
        Image = ResolveIcon(10709790948),
        ImageTransparency = 0.35,
        Parent = topBar,
    })
    window:_track(arrow, "ImageColor3", "IconColor")

    local valueLabel = Create("TextLabel", {
        Name = "Value",
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -32, 0.5, 0),
        Size = UDim2.fromOffset(100, 16),
        FontFace = Fonts.Regular,
        TextColor3 = theme.SecondaryText,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right,
        Fit = true,
        Parent = topBar,
    })
    window:_track(valueLabel, "TextColor3", "SecondaryText")

    local topClick = Create("TextButton", {
        Name = "TopClick",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 10,
        Parent = topBar,
    })

    local body = Create("Frame", {
        Name = "Body",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, ROW_H),
        Size = UDim2.new(1, 0, 1, -ROW_H),
        Visible = false,
        Parent = holder,
    })

    local searchInput
    if searchable then
        local field, setFocused = BuildField(window, body, theme)
        field.Position = UDim2.fromOffset(8, 2)
        field.Size = UDim2.new(1, -16, 0, 28)

        local searchIcon = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 8, 0.5, 0),
            Size = UDim2.fromOffset(13, 13),
            Image = ResolveIcon(10734943674),
            ImageTransparency = 0.4,
            Parent = field,
        })
        window:_track(searchIcon, "ImageColor3", "IconColor")

        searchInput = Create("TextBox", {
            Name = "DropdownSearchInput",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(28, 0),
            Size = UDim2.new(1, -36, 1, 0),
            FontFace = Fonts.Regular,
            PlaceholderText = "Search...",
            PlaceholderColor3 = theme.SecondaryText,
            ClearTextOnFocus = false,
            TextColor3 = theme.PrimaryText,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = field,
        })
        window:_track(searchInput, "TextColor3", "PrimaryText")
        window:_track(searchInput, "PlaceholderColor3", "SecondaryText")

        searchInput.Focused:Connect(function() setFocused(true) end)
        searchInput.FocusLost:Connect(function() setFocused(false) end)
    end

    local scroller = Create("ScrollingFrame", {
        Name = "DropdownScroller",
        Active = true,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, SEARCH_H),
        Size = UDim2.new(1, 0, 1, -(SEARCH_H + 6)),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
        ScrollBarImageTransparency = 0.8,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Parent = body,
    })
    Create("UIListLayout", {
        Padding = UDim.new(0, OPT_GAP),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = scroller,
    })
    Pad(scroller, LIST_PAD, 8, LIST_PAD, 8)

    local category = self
    window:_addScroll(scroller, {
        Guard = function()
            return not category._locked
        end,
    })

    local emptyLabel = Create("TextLabel", {
        Name = "Empty",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, SEARCH_H + LIST_PAD),
        Size = UDim2.new(1, 0, 0, 26),
        FontFace = Fonts.Regular,
        Text = "No options",
        TextColor3 = theme.SecondaryText,
        TextTransparency = 0.3,
        TextSize = 12,
        Visible = false,
        Parent = body,
    })
    window:_track(emptyLabel, "TextColor3", "SecondaryText")

    local expanded = false
    local expandToken = 0
    local selected = {} -- set: value -> true
    local optionButtons = {}
    local api = {}

    local function expandedHeight(): number
        local visibleCount = 0
        for _, opt in ipairs(optionButtons) do
            if opt.button.Visible then
                visibleCount += 1
            end
        end

        local listHeight = 26
        if visibleCount > 0 then
            listHeight = visibleCount * OPT_H + (visibleCount - 1) * OPT_GAP
        end
        return ROW_H + SEARCH_H + math.min(listHeight + LIST_PAD * 2, MAX_LIST) + 6
    end

    local function refreshSize()
        expandToken += 1
        local token = expandToken

        if expanded then
            body.Visible = true
            Tween(holder, MEDIUM, { Size = UDim2.new(1, 0, 0, expandedHeight()) })
        else
            local tween = Tween(holder, MEDIUM, { Size = UDim2.new(1, 0, 0, ROW_H) })
            tween.Completed:Once(function()
                if token == expandToken and not expanded then
                    body.Visible = false
                end
            end)
        end
    end

    local function setExpanded(state: boolean)
        if expanded == state then return end
        expanded = state
        Tween(arrow, MEDIUM, { Rotation = expanded and 180 or 0, ImageTransparency = expanded and 0 or 0.35 })
        refreshSize()
    end

    local function updateValueLabel()
        local list = {}
        for _, v in ipairs(values) do
            if selected[v] then
                table.insert(list, tostring(v))
            end
        end

        if #list == 0 then
            valueLabel.Text = "None"
        elseif #list == 1 then
            valueLabel.Text = list[1]
        else
            valueLabel.Text = tostring(#list) .. " selected"
        end
    end

    local function styleOption(opt, animate: boolean)
        local t = window._theme
        local info = animate and FAST or INSTANT
        local isSelected = selected[opt.value] == true

        local transparency = 1
        if isSelected then
            transparency = 0.86
        elseif opt.hovered then
            transparency = t.HoverTransparency
        end

        Tween(opt.button, info, {
            BackgroundColor3 = isSelected and t.Accent or t.HoverColor,
            BackgroundTransparency = transparency,
        })
        Tween(opt.label, info, {
            TextColor3 = (isSelected or opt.hovered) and t.PrimaryText or t.SecondaryText,
        })
        Tween(opt.dot, animate and POP or INSTANT, {
            Size = isSelected and UDim2.fromOffset(6, 6) or UDim2.fromOffset(0, 0),
            BackgroundColor3 = t.Accent,
        })
    end

    local function fireCallback()
        if not config.Callback then return end
        if multi then
            local list = {}
            for _, v in ipairs(values) do
                if selected[v] then table.insert(list, v) end
            end
            task.spawn(config.Callback, list)
        else
            local one
            for v in pairs(selected) do one = v end
            task.spawn(config.Callback, one)
        end
    end

    local function restyleAll(animate: boolean)
        for _, opt in ipairs(optionButtons) do
            styleOption(opt, animate)
        end
        updateValueLabel()
    end

    local function selectValue(v, silent: boolean?)
        if multi then
            selected[v] = not selected[v] or nil
        else
            selected = { [v] = true }
        end
        restyleAll(true)
        if not silent then fireCallback() end

        if not multi then
            setExpanded(false)
        end
    end

    local function applyFilter()
        local query = searchInput and string.lower(searchInput.Text) or ""
        local visibleCount = 0
        for _, opt in ipairs(optionButtons) do
            local match = query == "" or string.find(string.lower(tostring(opt.value)), query, 1, true) ~= nil
            opt.button.Visible = match
            if match then
                visibleCount += 1
            end
        end
        emptyLabel.Visible = visibleCount == 0
        if expanded then
            refreshSize()
        end
    end

    local function makeOption(index: number, value)
        local button = Create("TextButton", {
            Name = "Option",
            BackgroundColor3 = theme.HoverColor,
            BackgroundTransparency = 1,
            LayoutOrder = index,
            Size = UDim2.new(1, 0, 0, OPT_H),
            Parent = scroller,
        })
        ApplyCorner(button, 5)
        Shade(button, 0, 0, 0.7, 0)

        local label = Create("TextLabel", {
            Name = "OptionText",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -34, 1, 0),
            FontFace = Fonts.Regular,
            Text = tostring(value),
            TextColor3 = theme.SecondaryText,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Fit = true,
            Parent = button,
        })

        local dot = Create("Frame", {
            Name = "Dot",
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = theme.Accent,
            Position = UDim2.new(1, -14, 0.5, 0),
            Size = UDim2.fromOffset(0, 0),
            Parent = button,
        })
        ApplyCorner(dot, 999)

        local opt = { value = value, button = button, label = label, dot = dot, hovered = false }

        button.MouseEnter:Connect(function()
            opt.hovered = true
            styleOption(opt, true)
        end)
        button.MouseLeave:Connect(function()
            opt.hovered = false
            styleOption(opt, true)
        end)
        button.MouseButton1Click:Connect(function()
            selectValue(value)
        end)

        return opt
    end

    local function rebuild()
        for _, opt in ipairs(optionButtons) do
            opt.button:Destroy()
        end
        table.clear(optionButtons)

        local valid = {}
        for i, v in ipairs(values) do
            valid[v] = true
            local opt = makeOption(i, v)
            table.insert(optionButtons, opt)
            styleOption(opt, false)
        end

        for v in pairs(selected) do
            if not valid[v] then
                selected[v] = nil
            end
        end

        applyFilter()
        updateValueLabel()
    end

    -- live values: no polling, refreshed on open and on RefreshOn signals
    local stale = false
    local refreshQueued = false

    local function refresh(silent: boolean?)
        if not provider or not holder.Parent then
            return
        end
        local ok, list = pcall(provider)
        if not ok or type(list) ~= "table" then
            return
        end

        local same = #list == #values
        if same then
            for i, v in ipairs(list) do
                if values[i] ~= v then
                    same = false
                    break
                end
            end
        end
        if same then
            return
        end

        values = table.clone(list)
        local valid, dropped = {}, false
        for _, v in ipairs(values) do
            valid[v] = true
        end
        for v in pairs(selected) do
            if not valid[v] then
                selected[v] = nil
                dropped = true
            end
        end

        if expanded then
            stale = false
            rebuild()
        else
            stale = true -- rows are built when it opens
            updateValueLabel()
        end
        if dropped and not silent then
            fireCallback()
        end
    end

    local function queueRefresh()
        if refreshQueued then
            return
        end
        refreshQueued = true
        task.delay(0.1, function()
            refreshQueued = false
            refresh()
        end)
    end

    local refreshConns = {}
    for _, signal in ipairs(config.RefreshOn or {}) do
        table.insert(refreshConns, signal:Connect(queueRefresh))
    end
    holder.Destroying:Connect(function()
        for _, conn in ipairs(refreshConns) do
            conn:Disconnect()
        end
    end)

    window:_onThemeChanged(holder, function()
        restyleAll(false)
    end)

    WireHeader(window, holder, topBar, bg, function()
        return expanded
    end)
    topClick.MouseButton1Click:Connect(function()
        if not expanded then
            refresh()
            if stale then
                stale = false
                rebuild()
            end
        end
        setExpanded(not expanded)
    end)

    if searchInput then
        searchInput:GetPropertyChangedSignal("Text"):Connect(applyFilter)
    end

    function api:Set(value: (string | {string}), silent: boolean?)
        selected = {}
        if type(value) == "table" then
            for _, v in ipairs(value) do
                selected[v] = true
                if not multi then
                    break
                end
            end
        elseif value ~= nil then
            selected[value] = true
        end
        restyleAll(false)
        if not silent then fireCallback() end
    end

    function api:Get()
        if multi then
            local list = {}
            for _, v in ipairs(values) do
                if selected[v] then table.insert(list, v) end
            end
            return list
        else
            for v in pairs(selected) do return v end
            return nil
        end
    end

    function api:SetValues(newValues: any)
        if type(newValues) == "function" then
            provider = newValues
            refresh(true)
            return
        end
        provider = nil
        stale = false
        values = table.clone(newValues or {})
        rebuild()
    end

    function api:Refresh()
        refresh()
    end

    function api:SetTitle(t: string) titleLabel.Text = t end
    function api:SetDescription(d: string) descLabel.Text = d end
    function api:SetVisible(v: boolean) holder.Visible = v end
    function api:Destroy() holder:Destroy() end
    api._holder = holder
    api._searchTitle = config.Title or "Dropdown"
    api._searchDescription = config.Description or ""
    api._flag = config.Flag
    api._configKind = "dropdown"
    do
        local default = config.Default
        if type(default) == "table" then
            for _, v in ipairs(default) do
                selected[v] = true
                if not multi then
                    break
                end
            end
        elseif default ~= nil then
            selected[default] = true
        end
        if provider then
            local ok, list = pcall(provider)
            if ok and type(list) == "table" then
                values = table.clone(list)
            end
        end
        stale = true
        updateValueLabel()
    end

    return self:_register(api, config)
end

function Category:AddPlayerDropdown(config)
    config = table.clone(config or {})
    local includeSelf = config.IncludeSelf == true
    config.Title = config.Title or "Player"
    config.Values = function()
        local names = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if includeSelf or player ~= Players.LocalPlayer then
                table.insert(names, player.Name)
            end
        end
        table.sort(names)
        return names
    end
    config.RefreshOn = { Players.PlayerAdded, Players.PlayerRemoving }
    return self:AddDropdown(config)
end

-- color picker

local PRESET_COLORS = {
    Color3.fromRGB(245, 114, 66), Color3.fromRGB(245, 66, 191), Color3.fromRGB(124, 54, 245),
    Color3.fromRGB(202, 110, 255), Color3.fromRGB(250, 142, 239), Color3.fromRGB(214, 206, 92),
    Color3.fromRGB(255, 93, 48), Color3.fromRGB(255, 169, 56), Color3.fromRGB(0, 171, 0),
    Color3.fromRGB(0, 116, 224), Color3.fromRGB(120, 0, 76), Color3.fromRGB(255, 194, 245),
    Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 0, 0), Color3.fromRGB(171, 209, 255),
}

function Category:AddColorPicker(config: {
    Title: string?,
    Description: string?,
    Default: Color3?,
    Flag: string?,
    Tooltip: string?,
    Callback: ((color: Color3) -> ())?,
    })
    config = table.clone(config or {})
    local window = self._window
    local theme = window._theme
    local BODY_H = 240
    local default = config.Default or Color3.fromRGB(124, 163, 255)

    local holder, bg = BuildHolder(window, self.ContainerScroll, theme, ROW_H, false)
    bg.Size = UDim2.new(1, 0, 0, ROW_H)

    local topBar = Create("Frame", {
        Name = "TopBar",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, ROW_H),
        Parent = holder,
    })
    local titleLabel, descLabel = BuildInfo(window, topBar, theme, config.Title or "Color Picker", config.Description, 70)

    local arrow = Create("ImageLabel", {
        Name = "ColorPickerCollapse",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -18, 0.5, 0),
        Size = UDim2.fromOffset(14, 14),
        Image = ResolveIcon(10709790948),
        ImageTransparency = 0.35,
        Parent = topBar,
    })
    window:_track(arrow, "ImageColor3", "IconColor")

    local indicator = Create("Frame", {
        Name = "ColorIndicator",
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundColor3 = default,
        Position = UDim2.new(1, -32, 0.5, 0),
        Size = UDim2.fromOffset(30, 16),
        Parent = topBar,
    })
    ApplyCorner(indicator, 5)
    local indicatorStroke = Create("UIStroke", { Color = theme.Stroke, Transparency = 0.85, Parent = indicator })
    window:_track(indicatorStroke, "Color", "Stroke")
    local indicatorGlow = AddShadow(indicator, {
        BlurRadius = UDim.new(0, 8),
        Color = default,
        Transparency = 0.5,
        ShowBehindParent = false,
    })

    local topClick = Create("TextButton", {
        Name = "TopClick",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 10,
        Parent = topBar,
    })

    local body = Create("Frame", {
        Name = "ColorpickerWindow",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, ROW_H),
        Size = UDim2.new(1, -20, 0, BODY_H),
        Visible = false,
        Parent = holder,
    })

    local palette = Create("TextButton", {
        Name = "Palette",
        BackgroundColor3 = Color3.fromRGB(255, 0, 0),
        Position = UDim2.fromOffset(0, 2),
        Size = UDim2.new(1, 0, 0, 120),
        Parent = body,
    })
    ApplyCorner(palette, 6)

    local whiteGrad = Create("Frame", {
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Size = UDim2.fromScale(1, 1),
        Parent = palette,
    })
    ApplyCorner(whiteGrad, 6)
    Create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Parent = whiteGrad,
    })

    local blackGrad = Create("Frame", {
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        Size = UDim2.fromScale(1, 1),
        Parent = palette,
    })
    ApplyCorner(blackGrad, 6)
    Create("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Parent = blackGrad,
    })

    local circle = Create("Frame", {
        Name = "ColorPickerCircle",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = default,
        Size = UDim2.fromOffset(12, 12),
        ZIndex = 6,
        Parent = palette,
    })
    ApplyCorner(circle, 999)
    Create("UIStroke", { Color = Color3.fromRGB(255, 255, 255), Thickness = 2, Parent = circle })

    local hueHit = Create("TextButton", {
        Name = "ColorSlider",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 128),
        Size = UDim2.new(1, 0, 0, 20),
        Parent = body,
    })
    local hueBar = Create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.new(1, 0, 0, 8),
        Parent = hueHit,
    })
    ApplyCorner(hueBar, 999)
    Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
            ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
            ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
        }),
        Parent = hueBar,
    })
    local hueKnob = Create("Frame", {
        Name = "HueKnob",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(14, 14),
        ZIndex = 4,
        Parent = hueBar,
    })
    ApplyCorner(hueKnob, 999)
    Create("UIStroke", { Color = Color3.fromRGB(0, 0, 0), Transparency = 0.75, Parent = hueKnob })

    local presetScroller = Create("ScrollingFrame", {
        Name = "PresetColors",
        Active = true,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 154),
        Size = UDim2.new(1, 0, 0, 50),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 0,
        Parent = body,
    })
    Create("UIGridLayout", {
        CellSize = UDim2.fromOffset(20, 20),
        CellPadding = UDim2.fromOffset(8, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = presetScroller,
    })
    Pad(presetScroller, 1, 0, 0, 1)

    window:_addScroll(presetScroller, { Bar = false })
    local hexLabel = Create("TextLabel", {
        Name = "CustomText",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(2, 210),
        Size = UDim2.fromOffset(40, 24),
        FontFace = Fonts.Medium,
        Text = "HEX",
        TextColor3 = theme.SecondaryText,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = body,
    })
    window:_track(hexLabel, "TextColor3", "SecondaryText")

    local hexField, setHexFocused = BuildField(window, body, theme)
    hexField.AnchorPoint = Vector2.new(1, 0)
    hexField.Position = UDim2.new(1, 0, 0, 210)
    hexField.Size = UDim2.fromOffset(96, 24)

    local hexBox = Create("TextBox", {
        Name = "HexValue",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        FontFace = Fonts.Mono,
        TextColor3 = theme.PrimaryText,
        TextSize = 12,
        ClearTextOnFocus = false,
        Parent = hexField,
    })
    window:_track(hexBox, "TextColor3", "PrimaryText")

    -- state
    local h, s, v = default:ToHSV()
    local expanded = false
    local expandToken = 0
    local selectedPreset = nil
    local connections: {RBXScriptConnection} = {}

    local function currentColor(): Color3
        return Color3.fromHSV(h, s, v)
    end

    local function clearSelectedPreset()
        if selectedPreset then
            Tween(selectedPreset.stroke, MEDIUM, { Transparency = 1 })
            selectedPreset = nil
        end
    end

    local function updateVisuals(fire: boolean, keepPreset: boolean?)
        local col = currentColor()
        palette.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        indicator.BackgroundColor3 = col
        if indicatorGlow then
            (indicatorGlow :: any).Color = col
        end
        circle.BackgroundColor3 = col
        circle.Position = UDim2.fromScale(s, 1 - v)
        hueKnob.Position = UDim2.fromScale(h, 0.5)
        hexBox.Text = ToHex(col)

        if not keepPreset then
            clearSelectedPreset()
        end

        if fire and config.Callback then
            task.spawn(config.Callback, col)
        end
    end

    for i, presetColor in ipairs(PRESET_COLORS) do
        local btn = Create("TextButton", {
            Name = "Preset" .. i,
            BackgroundColor3 = presetColor,
            LayoutOrder = i,
            Parent = presetScroller,
        })
        ApplyCorner(btn, 6)
        local pStroke = Create("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = Color3.fromRGB(255, 255, 255),
            Transparency = 1,
            Parent = btn,
        })

        local presetEntry = { button = btn, stroke = pStroke, color = presetColor }

        btn.MouseEnter:Connect(function()
            if selectedPreset ~= presetEntry then
                Tween(pStroke, FAST, { Transparency = 0.6 })
            end
        end)
        btn.MouseLeave:Connect(function()
            if selectedPreset ~= presetEntry then
                Tween(pStroke, FAST, { Transparency = 1 })
            end
        end)
        btn.MouseButton1Click:Connect(function()
            clearSelectedPreset()
            selectedPreset = presetEntry
            Tween(pStroke, MEDIUM, { Transparency = 0 })
            h, s, v = presetColor:ToHSV()
            updateVisuals(true, true)
        end)
    end

    local function refreshSize()
        expandToken += 1
        local token = expandToken

        if expanded then
            body.Visible = true
            Tween(holder, MEDIUM, { Size = UDim2.new(1, 0, 0, ROW_H + BODY_H + 6) })
        else
            local tween = Tween(holder, MEDIUM, { Size = UDim2.new(1, 0, 0, ROW_H) })
            tween.Completed:Once(function()
                if token == expandToken and not expanded then
                    body.Visible = false
                end
            end)
        end
    end

    WireHeader(window, holder, topBar, bg, function()
        return expanded
    end)
    topClick.MouseButton1Click:Connect(function()
        expanded = not expanded
        Tween(arrow, MEDIUM, { Rotation = expanded and 180 or 0, ImageTransparency = expanded and 0 or 0.35 })
        refreshSize()
    end)

    -- dragging
    local draggingPalette, draggingHue = false, false

    local function updatePalette(input: InputObject)
        local pointer = PointerPosition(input)
        local abs, size = palette.AbsolutePosition, palette.AbsoluteSize
        if size.X <= 0 or size.Y <= 0 then
            return
        end
        s = math.clamp((pointer.X - abs.X) / size.X, 0, 1)
        v = 1 - math.clamp((pointer.Y - abs.Y) / size.Y, 0, 1)
        updateVisuals(true)
    end

    local function updateHue(input: InputObject)
        local pointer = PointerPosition(input)
        local width = hueBar.AbsoluteSize.X
        if width <= 0 then
            return
        end
        h = math.clamp((pointer.X - hueBar.AbsolutePosition.X) / width, 0, 1)
        updateVisuals(true)
    end

    topClick.MouseButton2Click:Connect(function()
        h, s, v = default:ToHSV()
        updateVisuals(true)
    end)

    local function isPress(input: InputObject): boolean
        return input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
    end

    palette.InputBegan:Connect(function(input)
        if isPress(input) then
            draggingPalette = true
            Tween(circle, FAST, { Size = UDim2.fromOffset(16, 16) })
            updatePalette(input)
        end
    end)
    hueHit.InputBegan:Connect(function(input)
        if isPress(input) then
            draggingHue = true
            Tween(hueKnob, FAST, { Size = UDim2.fromOffset(17, 17) })
            updateHue(input)
        end
    end)

    table.insert(connections, UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            if draggingPalette then updatePalette(input) end
            if draggingHue then updateHue(input) end
        end
    end))
    table.insert(connections, UserInputService.InputEnded:Connect(function(input)
        if isPress(input) then
            if draggingPalette then
                Tween(circle, POP, { Size = UDim2.fromOffset(12, 12) })
            end
            if draggingHue then
                Tween(hueKnob, POP, { Size = UDim2.fromOffset(14, 14) })
            end
            draggingPalette = false
            draggingHue = false
        end
    end))

    hexBox.Focused:Connect(function()
        setHexFocused(true)
    end)
    hexBox.FocusLost:Connect(function()
        setHexFocused(false)
        local typed = hexToColor(hexBox.Text)
        if typed then
            h, s, v = typed:ToHSV()
        end
        updateVisuals(typed ~= nil)
    end)

    local api = {}
    function api:Set(color: Color3, silent: boolean?)
        if typeof(color) ~= "Color3" then return end
        h, s, v = color:ToHSV()
        updateVisuals(not silent)
    end
    function api:Get(): Color3 return currentColor() end
    function api:SetTitle(t: string) titleLabel.Text = t end
    function api:SetDescription(d: string) descLabel.Text = d end
    function api:SetVisible(vis: boolean) holder.Visible = vis end
    function api:Destroy()
        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end
        table.clear(connections)
        holder:Destroy()
    end
    api._holder = holder
    api._searchTitle = config.Title or "Color Picker"
    api._searchDescription = config.Description or ""
    api._flag = config.Flag
    api._configKind = "colorpicker"

    updateVisuals(false)
    return self:_register(api, config)
end

-- notifications

local TextService = game:GetService("TextService")

local NOTIFY_KINDS = {
    Info = { icons = { "info" } }, -- uses the accent color
    Success = { color = Color3.fromRGB(72, 199, 142), icons = { "circle-check", "check-circle", "check" } },
    Warning = { color = Color3.fromRGB(240, 180, 70), icons = { "triangle-alert", "alert-triangle" } },
    Error = { color = Color3.fromRGB(235, 87, 87), icons = { "circle-x", "x-circle", "x" } },
}

function Window:Notify(config: {
    Title: string?,
    Content: string?,
    Type: string?,
    Icon: (string | number)?,
    Duration: number?,
    Actions: {{ Title: string?, Primary: boolean?, Callback: (() -> ())? }}?,
    Callback: (() -> ())?,
    })
    config = config or {}
    local theme = self._theme
    local kind = NOTIFY_KINDS[config.Type or "Info"] or NOTIFY_KINDS.Info
    local tint = kind.color or theme.Accent
    local duration = config.Duration or 5
    local persistent = duration <= 0 or duration == math.huge
    local actions = config.Actions or {}
    local hasActions = #actions > 0

    local key = table.concat({ tostring(config.Type or "Info"), tostring(config.Title), tostring(config.Content) }, "\0")
    if not hasActions then
        for _, other in ipairs(self._notifs or {}) do
            if other.key == key then
                other.bump()
                return other.api
            end
        end
    end

    self._notifyOrder = (self._notifyOrder or 0) + 1
    self._notifs = self._notifs or {}

    local WIDTH = 312
    local ROOM_L, ROOM_T, ROOM_B, EDGE = 28, 8, 16, 16
    local slotW = ROOM_L + WIDTH + EDGE
    local restX, hiddenX = ROOM_L, slotW + 8

    local iconImage = config.Icon and ResolveIcon(config.Icon) or ""
    if iconImage == "" then
        iconImage = FirstIcon(kind.icons)
    end
    local hasIcon = iconImage ~= ""
    local textX = hasIcon and 40 or 14
    local textW = WIDTH - textX - 36
    local contentStr = config.Content or ""

    local slot = Create("Frame", {
        Name = "NotificationSlot",
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        LayoutOrder = self._notifyOrder,
        Size = UDim2.fromOffset(slotW, 0),
        Parent = self._notifyHolder,
    })

    local card = Create("Frame", {
        Name = "Card",
        Active = true,
        BackgroundColor3 = theme.GradientBottom,
        BackgroundTransparency = 0.02,
        Position = UDim2.fromOffset(hiddenX, ROOM_T),
        Size = UDim2.fromOffset(WIDTH, 42),
        Parent = slot,
    })
    ApplyCorner(card, 10)
    Elevate(card, 22, 8, 0.58)
    AddShadow(card, {
        BlurRadius = UDim.new(0, 16),
        Color = tint,
        Transparency = 0.82,
        ShowBehindParent = false,
        ZIndex = -3,
    })

    local stroke = Create("UIStroke", { Color = theme.Stroke, Transparency = 0.9, Parent = card })
    Shade(stroke, 0, 0, 0.6)

    local wash = Create("Frame", {
        Name = "Wash",
        BackgroundColor3 = tint,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 0,
        Parent = card,
    })
    ApplyCorner(wash, 10)
    Shade(wash, 0, 0.86, 1, 0)

    if hasIcon then
        local chip = Create("Frame", {
            Name = "IconChip",
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = tint,
            BackgroundTransparency = 0.86,
            Position = UDim2.fromOffset(22, 21),
            Size = UDim2.fromOffset(26, 26),
            Parent = card,
        })
        ApplyCorner(chip, 8)
        Create("ImageLabel", {
            Name = "Icon",
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(16, 16),
            Image = iconImage,
            ImageColor3 = tint,
            Parent = chip,
        })
        -- the icon lands a beat after the card does
        local pop = Create("UIScale", { Scale = 0.4, Parent = chip })
        task.delay(0.18, function()
            Tween(pop, POP, { Scale = 1 })
        end)
    end

    local title = Create("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(textX, 12),
        Size = UDim2.fromOffset(textW, 18),
        FontFace = Fonts.Medium,
        Text = config.Title or "Notification",
        TextColor3 = theme.PrimaryText,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Fit = true,
        Parent = card,
    })

    local content = Create("TextLabel", {
        Name = "Content",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(textX, 32),
        Size = UDim2.fromOffset(textW, 1000),
        FontFace = Fonts.Regular,
        Text = contentStr,
        TextColor3 = theme.SecondaryText,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Visible = contentStr ~= "",
        Parent = card,
    })

    local contentH = 0
    if contentStr ~= "" then
        local measured = TextService:GetTextSize(contentStr, 12, Enum.Font.Gotham, Vector2.new(textW, 1000)).Y
        contentH = math.ceil(math.max(measured, content.TextBounds.Y)) + 2
    end
    content.Size = UDim2.fromOffset(textW, contentH)

    local height = 42
    if contentH > 0 or hasActions then
        height = 12 + 18
            + (contentH > 0 and contentH + 2 or 0)
            + (hasActions and 36 or 0)
            + 13
    end
    height = math.clamp(height, 42, 320)
    card.Size = UDim2.fromOffset(WIDTH, height)

    local timerBar: any = nil
    local timerTween: any = nil
    if not persistent then
        timerBar = Create("Frame", {
            Name = "Timer",
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = tint,
            BackgroundTransparency = 0.2,
            Position = UDim2.new(0, 10, 1, 0),
            Size = UDim2.new(1, -20, 0, 2),
            Parent = card,
        })
        ApplyCorner(timerBar, 999)
    end

    local clickBtn = Create("TextButton", {
        Name = "ClickToClose",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 10,
        Parent = card,
    })

    local closeBtn = Create("ImageButton", {
        Name = "Close",
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -12, 0, 15),
        Size = UDim2.fromOffset(12, 12),
        Image = IconOr("x", "rbxassetid://84425520427816"),
        ImageColor3 = theme.IconColor,
        ImageTransparency = 1,
        ZIndex = 12,
        Parent = card,
    })

    self:_track(card, "BackgroundColor3", "GradientBottom")
    self:_track(stroke, "Color", "Stroke")
    self:_track(title, "TextColor3", "PrimaryText")
    self:_track(content, "TextColor3", "SecondaryText")
    self:_track(closeBtn, "ImageColor3", "IconColor")

    local dismissed = false
    local entry = {}

    local function dismiss()
        if dismissed then
            return
        end
        dismissed = true
        if timerTween then
            timerTween:Cancel()
        end

        local index = table.find(self._notifs, entry)
        if index then
            table.remove(self._notifs, index)
        end

        local slideOut = Tween(card,
            TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
            { Position = UDim2.fromOffset(hiddenX, ROOM_T) }
        )
        slideOut.Completed:Once(function()
            local collapse = Tween(slot, MEDIUM, { Size = UDim2.fromOffset(slotW, 0) })
            collapse.Completed:Once(function()
                slot:Destroy()
            end)
        end)
    end
    entry.dismiss = dismiss

    if hasActions then
        local row = Create("Frame", {
            Name = "Actions",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(textX, height - 13 - 26),
            Size = UDim2.new(1, -(textX + 14), 0, 26),
            ZIndex = 12,
            Parent = card,
        })
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = row,
        })

        for i, action in ipairs(actions) do
            local primary = action.Primary == true
            local idle = primary and 0 or 0.92
            local button = Create("TextButton", {
                Name = "Action",
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = primary and tint or theme.HoverColor,
                BackgroundTransparency = idle,
                LayoutOrder = i,
                Size = UDim2.fromOffset(0, 26),
                FontFace = Fonts.Medium,
                Text = action.Title or "OK",
                TextColor3 = primary and Color3.new(1, 1, 1) or theme.PrimaryText,
                TextSize = 12,
                ZIndex = 12,
                Parent = row,
            })
            ApplyCorner(button, 7)
            if primary then
                AddShadow(button, {
                    BlurRadius = UDim.new(0, 10),
                    Offset = UDim2.fromOffset(0, 3),
                    Color = tint,
                    Transparency = 0.55,
                    ShowBehindParent = false,
                })
            end
            Pad(button, 0, 11, 0, 11)

            button.MouseEnter:Connect(function()
                Tween(button, FAST, { BackgroundTransparency = primary and 0.14 or 0.86 })
            end)
            button.MouseLeave:Connect(function()
                Tween(button, FAST, { BackgroundTransparency = idle })
            end)
            button.MouseButton1Click:Connect(function()
                if action.Callback then
                    task.spawn(action.Callback)
                end
                dismiss()
            end)
        end
    end

    Tween(slot, MEDIUM, { Size = UDim2.fromOffset(slotW, height + ROOM_T + ROOM_B) })
    Tween(card, SLOW, { Position = UDim2.fromOffset(restX, ROOM_T) })

    clickBtn.MouseButton1Click:Connect(function()
        if config.Callback then
            task.spawn(config.Callback)
        end
        dismiss()
    end)
    closeBtn.MouseButton1Click:Connect(dismiss)

    card.MouseEnter:Connect(function()
        if dismissed then
            return
        end
        if timerTween then
            timerTween:Pause()
        end
        Tween(stroke, FAST, { Transparency = 0.78 })
        Tween(closeBtn, FAST, { ImageTransparency = 0.35 })
    end)
    card.MouseLeave:Connect(function()
        if dismissed then
            return
        end
        if timerTween then
            timerTween:Play()
        end
        Tween(stroke, FAST, { Transparency = 0.9 })
        Tween(closeBtn, FAST, { ImageTransparency = 1 })
    end)

    local function startTimer()
        if not timerBar then
            return
        end
        if timerTween then
            timerTween:Cancel()
        end
        timerBar.Size = UDim2.new(1, -20, 0, 2)
        local tween = TweenService:Create(timerBar, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
            Size = UDim2.new(0, 0, 0, 2),
        })
        timerTween = tween
        tween.Completed:Once(function(state)
            if state == Enum.PlaybackState.Completed then
                dismiss()
            end
        end)
        tween:Play()
    end
    startTimer()

    -- the same message again restarts this card instead of stacking a copy
    local repeats = 1
    local badge: any, badgeScale: any = nil, nil
    entry.key = key
    entry.bump = function()
        repeats += 1
        if not badge then
            badge = Create("TextLabel", {
                Name = "Count",
                AnchorPoint = Vector2.new(1, 0.5),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = tint,
                Position = UDim2.new(1, -10, 0, 0),
                Size = UDim2.fromOffset(0, 16),
                FontFace = Fonts.Bold,
                TextColor3 = Color3.new(1, 1, 1),
                TextSize = 10,
                ZIndex = 13,
                Parent = card,
            })
            ApplyCorner(badge, 999)
            Pad(badge, 0, 6, 0, 6)
            badgeScale = Create("UIScale", { Parent = badge })
        end
        badge.Text = "x" .. repeats
        badgeScale.Scale = 1.35
        Tween(badgeScale, POP, { Scale = 1 })
        stroke.Color = tint
        stroke.Transparency = 0.35
        Tween(stroke, SLOW, { Color = self._theme.Stroke, Transparency = 0.9 })
        startTimer()
    end

    table.insert(self._notifs, entry)
    if #self._notifs > 5 then
        self._notifs[1].dismiss()
    end

    local api = {}
    function api:Close() dismiss() end
    entry.api = api
    function api:SetTitle(t: string) title.Text = t end
    function api:SetContent(t: string) content.Text = t end
    return api
end

function Window:Dialog(config: {
    Title: string?,
    Content: string?,
    Buttons: {{ Title: string?, Primary: boolean?, Color: Color3?, Callback: (() -> ())? }}?,
    })
    config = config or {}
    local theme = self._theme

    if self._dialogClose then
        self._dialogClose()
    end

    local overlay = Create("TextButton", {
        Name = "DialogOverlay",
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 500,
        Parent = self.Main,
    })
    ApplyCorner(overlay, 10)

    local card = Create("CanvasGroup", {
        Name = "Dialog",
        GroupTransparency = 1,
        Active = true,
        AnchorPoint = Vector2.new(0.5, 0.5),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = theme.GradientTop,
        Position = UDim2.new(0.5, 0, 0.5, 10),
        Size = UDim2.fromOffset(320, 0),
        Parent = overlay,
    })
    ApplyCorner(card, 12)
    Elevate(card, 30, 10, 0.4)
    Shade(card, 0.14)
    local stroke = Create("UIStroke", { Color = theme.Stroke, Transparency = 0.86, Parent = card })
    Shade(stroke, 0, 0, 0.7)
    local scale = Create("UIScale", { Scale = 0.97, Parent = card })

    Pad(card, 16, 16, 14, 16)
    Create("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = card,
    })

    Create("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        LayoutOrder = 1,
        Size = UDim2.new(1, 0, 0, 18),
        FontFace = Fonts.Bold,
        Text = config.Title or "Are you sure?",
        TextColor3 = theme.TitleText,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        Fit = true,
        Parent = card,
    })

    Create("TextLabel", {
        Name = "Content",
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 2,
        Size = UDim2.new(1, 0, 0, 0),
        FontFace = Fonts.Regular,
        Text = config.Content or "",
        TextColor3 = theme.SecondaryText,
        TextSize = 13,
        TextWrapped = true,
        RichText = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Visible = (config.Content or "") ~= "",
        Parent = card,
    })

    local row = Create("Frame", {
        Name = "Buttons",
        BackgroundTransparency = 1,
        LayoutOrder = 3,
        Size = UDim2.new(1, 0, 0, 38),
        Parent = card,
    })
    Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = row,
    })

    local closed = false
    local function close()
        if closed then
            return
        end
        closed = true
        if self._dialogClose == close then
            self._dialogClose = nil
        end
        Tween(overlay, DIALOG_OUT, { BackgroundTransparency = 1 })
        Tween(scale, DIALOG_OUT, { Scale = 0.97 })
        Tween(card, DIALOG_OUT, {
            GroupTransparency = 1,
            Position = UDim2.new(0.5, 0, 0.5, 6),
        }).Completed:Once(function()
            overlay:Destroy()
        end)
    end
    self._dialogClose = close

    overlay.MouseButton1Click:Connect(close)

    local buttons = config.Buttons or { { Title = "OK", Primary = true } }
    for i, info in ipairs(buttons) do
        local primary = info.Primary == true
        local idle = primary and 0 or 0.92
        local button = Create("TextButton", {
            Name = "DialogButton",
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = primary and (info.Color or theme.Accent) or theme.HoverColor,
            BackgroundTransparency = idle,
            LayoutOrder = i,
            Size = UDim2.fromOffset(0, 30),
            FontFace = Fonts.Medium,
            Text = info.Title or "OK",
            TextColor3 = primary and Color3.new(1, 1, 1) or theme.PrimaryText,
            TextSize = 13,
            Parent = row,
        })
        ApplyCorner(button, 8)
        Pad(button, 0, 14, 0, 14)
        if primary then
            Shade(button, 0.22)
            AddShadow(button, {
                BlurRadius = UDim.new(0, 10),
                Offset = UDim2.fromOffset(0, 3),
                Color = info.Color or theme.Accent,
                Transparency = 0.55,
                ShowBehindParent = false,
            })
        end

        button.MouseEnter:Connect(function()
            Tween(button, FAST, { BackgroundTransparency = primary and 0.12 or 0.86 })
        end)
        button.MouseLeave:Connect(function()
            Tween(button, FAST, { BackgroundTransparency = idle })
        end)
        button.MouseButton1Click:Connect(function()
            close()
            if info.Callback then
                task.spawn(info.Callback)
            end
        end)
    end

    Tween(overlay, DIALOG_IN, { BackgroundTransparency = 0.5 })
    Tween(scale, DIALOG_IN, { Scale = 1 })
    Tween(card, DIALOG_IN, { GroupTransparency = 0, Position = UDim2.fromScale(0.5, 0.5) })

    return { Close = close }
end

-- library entry

local NAV_H = 32
local SIDE_W = 148
local SIDE_W_MIN = 44
local SIDE_W_LO = 112
local SIDE_W_HI = 260
local NAV_SNAP = 84
local NAV_TOGGLE_H = 28
local NAV_GAP = 6

local NavLayouts = {
    Top = {
        horizontal = true,
        navPos = UDim2.new(0, 10, 0, 8),
        navSize = UDim2.new(1, -20, 0, NAV_H),
        pagePos = UDim2.new(0, 2, 0, NAV_H + 14),
        pageSize = UDim2.new(1, -4, 1, -(NAV_H + 16)),
    },
    Bottom = {
        horizontal = true,
        navPos = UDim2.new(0, 10, 1, -(NAV_H + 8)),
        navSize = UDim2.new(1, -40, 0, NAV_H),
        pagePos = UDim2.new(0, 2, 0, 6),
        pageSize = UDim2.new(1, -4, 1, -(NAV_H + 20)),
    },
    Left = { horizontal = false },
    Right = { horizontal = false },
}

function Window:_navGeometry(side: string)
    local base = NavLayouts[side] or NavLayouts.Top
    if base.horizontal then
        return base
    end

    local w = self._navCollapsed and SIDE_W_MIN
        or math.clamp(self._navWidth or SIDE_W, SIDE_W_LO, SIDE_W_HI)
    local left = side == "Left"
    local reserve = w + 8 + NAV_GAP * 2 -- nav + margin + resize handle

    return {
        horizontal = false,
        navPos = left and UDim2.new(0, 8, 0, 8) or UDim2.new(1, -(w + 8), 0, 8),
        navSize = UDim2.new(0, w, 1, -(16 + NAV_TOGGLE_H + 6)),
        pagePos = left and UDim2.new(0, reserve, 0, 6) or UDim2.new(0, 2, 0, 6),
        pageSize = UDim2.new(1, -(reserve + 2), 1, -8),
        togglePos = left and UDim2.new(0, 8, 1, -(8 + NAV_TOGGLE_H))
            or UDim2.new(1, -(w + 8), 1, -(8 + NAV_TOGGLE_H)),
        toggleSize = UDim2.fromOffset(w, NAV_TOGGLE_H),
        handlePos = left and UDim2.new(0, w + 8 + NAV_GAP, 0, 8)
            or UDim2.new(1, -(w + 8 + NAV_GAP), 0, 8),
    }
end

function Window:SetNavWidth(width: number, animate: boolean?)
    self._navWidth = math.clamp(width, SIDE_W_LO, SIDE_W_HI)
    if self._navSide and not NavLayouts[self._navSide].horizontal then
        self:SetNavPosition(self._navSide, animate)
    end
end

function Window:_applyNavOrientation(horizontal: boolean)
    self._navHorizontal = horizontal

    local scroller = self._navScroller
    local container = self._navContainer
    local layout = self._navLayout

    scroller.CanvasPosition = Vector2.new(0, 0)

    if horizontal then
        scroller.AutomaticCanvasSize = Enum.AutomaticSize.X
        scroller.ScrollingDirection = Enum.ScrollingDirection.X
        layout.FillDirection = Enum.FillDirection.Horizontal
        container.AutomaticSize = Enum.AutomaticSize.X
        container.Size = UDim2.new(0, 0, 1, 0)
    else
        scroller.AutomaticCanvasSize = Enum.AutomaticSize.Y
        scroller.ScrollingDirection = Enum.ScrollingDirection.Y
        layout.FillDirection = Enum.FillDirection.Vertical
        container.AutomaticSize = Enum.AutomaticSize.Y
        container.Size = UDim2.new(1, 0, 0, 0)
    end

    for _, tab in ipairs(self._tabs) do
        if tab._applyNavLayout then
            tab._applyNavLayout(horizontal, self._navCollapsed == true)
        end
    end
end

function Window:_syncNavControls()
    local dropdown = self._navSideDropdown
    if dropdown and dropdown:Get() ~= self._navSide then
        dropdown:Set(self._navSide, true)
    end
    local toggle = self._navCollapseToggle
    if toggle and toggle:Get() ~= (self._navCollapsed == true) then
        toggle:Set(self._navCollapsed == true, true)
    end
end

-- animate: false = instant, a TweenInfo = that speed, anything else = SLOW
function Window:SetNavPosition(side: string, animate: any, preview: boolean?)
    if not NavLayouts[side] or not self._navScroller then
        return
    end

    if NavLayouts[side].horizontal then
        self._navCollapsed = false
    end

    self._navSide = side
    local layout = self:_navGeometry(side)
    self:_applyNavOrientation(layout.horizontal)

    local info: TweenInfo? = nil
    if typeof(animate) == "TweenInfo" then
        info = animate
    elseif animate ~= false then
        info = SLOW
    end

    for _, tween in ipairs(self._navTweens or {}) do
        tween:Cancel()
    end
    self._navTweens = {}

    local function move(object: Instance, props: {[string]: any})
        if info then
            table.insert(self._navTweens, Tween(object, info, props))
        else
            for key, value in pairs(props) do
                (object :: any)[key] = value
            end
        end
    end

    move(self._navScroller, { Position = layout.navPos, Size = layout.navSize })
    move(self._tabHolder, { Position = layout.pagePos, Size = layout.pageSize })

    local toggle = self._navToggle
    if toggle then
        if layout.horizontal then
            toggle.Visible = false
        else
            local wasVisible = toggle.Visible
            toggle.Visible = true

            if not info or not wasVisible then
                toggle.Position = layout.togglePos
                toggle.Size = layout.toggleSize
            else
                move(toggle, { Position = layout.togglePos, Size = layout.toggleSize })
            end

            if self._syncNavToggle then
                self._syncNavToggle(side, info ~= nil and wasVisible)
            end
        end
    end

    local handle = self._navHandle
    if handle then
        if layout.horizontal then
            handle.Visible = false
        else
            if not handle.Visible or not info then
                handle.Position = layout.handlePos
            else
                move(handle, { Position = layout.handlePos })
            end
            handle.Visible = true
        end
    end

    task.defer(function()
        if not self._unloaded then
            self:_moveIndicator(false)
        end
    end)

    self:_syncNavControls()
    if not preview then
        self:_saveLayout()
    end
end

function Window:SetNavCollapsed(collapsed: boolean, animate: boolean?)
    local base = NavLayouts[self._navSide]
    if not base or base.horizontal then
        collapsed = false
    end
    collapsed = collapsed == true

    if self._navCollapsed == collapsed then
        self:_syncNavControls()
        return
    end

    self._navCollapsed = collapsed
    self:SetNavPosition(self._navSide, animate)
end

function Window:IsNavCollapsed(): boolean
    return self._navCollapsed == true
end

function Window:GetNavPosition(): string
    return self._navSide or "Top"
end

function Window:_beginDockDrag(input: InputObject)
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end
    if self._minimized then
        return
    end
    self._dock = {
        input = input,
        start = PointerPosition(input),
        active = false,
        side = self._navSide,
    }
end

function Window:_layoutPath(): string
    local name = string.gsub(tostring(self._layoutKey or "window"), "[^%w_%-]", "_")
    return CONFIG_FOLDER .. "/" .. name .. ".layout"
end

function Window:_saveLayout()
    if not self._layoutReady or self._unloaded or not self._saveLayoutEnabled or not canUseFiles() then
        return
    end

    local main = self.Main
    local size = (self._minimized and self._restoreSize) or main.Size
    local position = main.Position
    if self._maximized and self._preMax then
        size = self._preMax.Size
        position = self._preMax.Position
    end
    local data = {
        xs = position.X.Scale,
        x = position.X.Offset,
        ys = position.Y.Scale,
        y = position.Y.Offset,
        w = size.X.Offset,
        h = size.Y.Offset,
        nav = self._navSide,
        navc = self._navCollapsed == true,
        navw = self._navWidth,
    }

    pcall(function()
        ensureFolder()
        writefile(self:_layoutPath(), HttpService:JSONEncode(data))
    end)
end

function Window:_clampToScreen(animate: boolean?)
    if self._maximized then
        return
    end

    local main = self.Main
    if not main or not self.ScreenGui then
        return
    end

    local view = self.ScreenGui.AbsoluteSize
    if view.X < 200 or view.Y < 200 then
        return
    end

    local position = main.Position
    local size = main.AbsoluteSize
    local absX = position.X.Scale * view.X + position.X.Offset
    local absY = position.Y.Scale * view.Y + position.Y.Offset
    local clampedX, clampedY
    if self._keepInside then
        clampedX = math.clamp(absX, 0, math.max(view.X - size.X, 0))
        clampedY = math.clamp(absY, 0, math.max(view.Y - size.Y, 0))
    else
        clampedX = math.clamp(absX, 60 - size.X, view.X - 60)
        clampedY = math.clamp(absY, 0, view.Y - TOPBAR_H)
    end

    if clampedX == absX and clampedY == absY then
        return
    end

    local goal = UDim2.new(
        position.X.Scale, position.X.Offset + (clampedX - absX),
        position.Y.Scale, position.Y.Offset + (clampedY - absY)
    )

    if animate then
        Tween(main, MEDIUM, { Position = goal })
    else
        main.Position = goal
    end
end

function Window:FocusSearch()
    if self._searchInput and self._shown and not self._minimized then
        self._searchInput:CaptureFocus()
    end
end

-- theme of the autoload configs, read before anything is built
function Window:_savedTheme(): {[string]: any}?
    if self:_readMeta().configTheme == false then
        return nil
    end
    local merged = nil
    for _, name in ipairs(self:GetAutoloads()) do
        local json = self:_readConfig(name)
        local ok, data = pcall(function()
            return json and HttpService:JSONDecode(json)
        end)
        if ok and type(data) == "table" and type(data.nexo) == "number" and type(data.theme) == "table" then
            merged = merged or {}
            for key, value in pairs(data.theme) do
                merged[key] = value -- later configs win, same as loading them in order
            end
        end
    end
    return merged
end

function Nexo.CreateWindow(config: {
    Title: string?,
    Icon: (string | number)?,
    Size: UDim2?,
    Theme: {[string]: any}?,
    NavPosition: string?,
    SaveLayout: boolean?,
    ShowOpenButton: boolean?,
    })
    config = config or {}

    local theme = table.clone(DefaultTheme)
    if config.Theme then
        for k, v in pairs(config.Theme) do
            theme[k] = v
        end
    end

    local self_win = setmetatable({}, Window)
    self_win._theme = theme
    self_win._themed = {}
    self_win._tabs = {}
    self_win._connections = {}
    self_win._activeTab = nil
    self_win._minimized = false
    self_win._settingsOpen = false
    self_win._shown = false
    self_win._navSide = "Top"
    self_win._navHorizontal = true
    self_win._layoutKey = config.Title or "Nexo"
    self_win._layoutReady = false
    self_win._saveLayoutEnabled = config.SaveLayout ~= false

    -- start in the saved colours, the intro must not show the defaults first
    local boot = self_win:_savedTheme() or {}
    for key, value in pairs(boot) do
        local base = DefaultTheme[key]
        if typeof(base) == "Color3" and type(value) == "string" then
            theme[key] = hexToColor(value) or theme[key]
        elseif type(base) == "number" and type(value) == "number" then
            theme[key] = math.clamp(value, 0, 1)
        end
    end
    local bootOpacity = type(boot.WindowOpacity) == "number" and math.clamp(boot.WindowOpacity, 20, 100) or 97
    local bootPreset = (type(boot.Preset) == "string" and (ThemePresets[boot.Preset] or boot.Preset == "Custom"))
        and boot.Preset or "Default"

    local function syncScrollMode()
        local last = UserInputService:GetLastInputType()
        local native = last == Enum.UserInputType.Touch
            or string.find(last.Name, "Gamepad") ~= nil
            or not UserInputService.MouseEnabled
        self_win._nativeScroll = native
        for _, entry in ipairs(self_win._scrolls or {}) do
            if entry.frame.Parent then
                entry.frame.ScrollingEnabled = native
            end
        end
    end
    syncScrollMode()
    self_win:_connect(UserInputService.LastInputTypeChanged, syncScrollMode)
    self_win:_connect(UserInputService.InputChanged, function(input)
        if input.UserInputType == Enum.UserInputType.MouseWheel then
            self_win:_wheel(input.Position.Z > 0 and -1 or 1)
        end
    end)

    local notifyGui = Create("ScreenGui", {
        Name = "NexoNotify",
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 9999,
        Parent = GetGuiParent(),
    })
    local notifyHolder = Create("Frame", {
        Name = "NotificationsHolder",
        AnchorPoint = Vector2.new(1, 1),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, 0, 1, -12),
        Size = UDim2.new(0, 356, 1, -24),
        Parent = notifyGui,
    })
    Create("UIListLayout", {
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = notifyHolder,
    })

    self_win._notifyGui = notifyGui
    self_win._notifyHolder = notifyHolder
    self_win._notifyOrder = 0

    local screenGui = Create("ScreenGui", {
        Name = "NexoLib",
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        Parent = GetGuiParent(),
    })

    local saved = nil
    if self_win._saveLayoutEnabled and canUseFiles() then
        pcall(function()
            local path = self_win:_layoutPath()
            if isfile(path) then
                local data = HttpService:JSONDecode(readfile(path))
                if type(data) == "table" then
                    saved = data
                end
            end
        end)
    end

    local camera = Workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
    local requested = config.Size or UDim2.fromOffset(720, 520)
    local baseX = requested.X.Offset ~= 0 and requested.X.Offset or 720
    local baseY = requested.Y.Offset ~= 0 and requested.Y.Offset or 520
    baseX = math.max(320, math.min(baseX, viewport.X - 40))
    baseY = math.max(240, math.min(baseY, viewport.Y - 40))

    local sizeX, sizeY = baseX, baseY
    if saved and type(saved.w) == "number" and type(saved.h) == "number" then
        sizeX = math.max(320, math.min(saved.w, viewport.X - 40))
        sizeY = math.max(240, math.min(saved.h, viewport.Y - 40))
    end
    local defaultSize = UDim2.fromOffset(sizeX, sizeY)

    local startPosition = UDim2.new(0.5, -(sizeX / 2), 0.5, -(sizeY / 2))
    if saved and type(saved.x) == "number" and type(saved.y) == "number" then
        startPosition = UDim2.new(
            type(saved.xs) == "number" and saved.xs or 0.5, saved.x,
            type(saved.ys) == "number" and saved.ys or 0.5, saved.y
        )
    end

    local fader = Create("CanvasGroup", {
        Name = "Fader",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        Parent = screenGui,
    })
    self_win._fader = fader

    local main = Create("Frame", {
        Name = "Main",
        Active = true,
        BackgroundColor3 = theme.WindowBackground,
        BackgroundTransparency = 1 - bootOpacity / 100,
        ClipsDescendants = true,
        Position = startPosition,
        Size = defaultSize,
        Visible = false,
        Parent = screenGui,
    })
    ApplyCorner(main, 10)
    TopLight(self_win, main, 0.9)
    if not Elevate(main, 64, 20, 0.28) then
        local SHADOW_ALPHA = 0.36
        local PAD = 36
        local glow = Create("ImageLabel", {
            Name = "MainShadow",
            BackgroundTransparency = 1,
            Image = "rbxassetid://6014261993",
            ImageColor3 = Color3.new(0, 0, 0),
            ImageTransparency = SHADOW_ALPHA,
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(49, 49, 450, 450),
            Visible = false,
            ZIndex = 0,
            Parent = screenGui,
        })
        local function follow()
            local p = main.AbsolutePosition - screenGui.AbsolutePosition
            local s = main.AbsoluteSize
            local fade = self_win._veil or 0
            glow.Position = UDim2.fromOffset(p.X - PAD, p.Y - PAD + 12)
            glow.Size = UDim2.fromOffset(s.X + PAD * 2, s.Y + PAD * 2)
            glow.Visible = main.Visible
            glow.ImageTransparency = SHADOW_ALPHA + (1 - SHADOW_ALPHA) * fade
        end
        main:GetPropertyChangedSignal("AbsolutePosition"):Connect(follow)
        main:GetPropertyChangedSignal("AbsoluteSize"):Connect(follow)
        main:GetPropertyChangedSignal("Visible"):Connect(follow)
        main.AncestryChanged:Connect(follow)
    end
    local mainStroke = Create("UIStroke", { Color = theme.MainStroke, Transparency = 0.9, Parent = main })
    Shade(mainStroke, 0, 0, 0.6)
    self_win:_track(main, "BackgroundColor3", "WindowBackground")
    self_win:_track(mainStroke, "Color", "MainStroke")

    local mainScale = Create("UIScale", { Parent = main })

    local backdrop = Create("CanvasGroup", {
        Name = "Backdrop",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = -2,
        Parent = main,
    })
    ApplyCorner(backdrop, 10)

    local backdropFill = Create("Frame", {
        Name = "Fill",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, sizeY),
        Parent = backdrop,
    })
    main:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if self_win._minimized or self_win._minimizeAnimating then
            return
        end
        backdropFill.Size = UDim2.new(1, 0, 0, main.AbsoluteSize.Y / math.max(mainScale.Scale, 0.01))
    end)

    local function accentWash(rotation: number, strength: number)
        local layer = Create("Frame", {
            Name = "AccentWash",
            BackgroundColor3 = theme.Accent,
            Size = UDim2.fromScale(1, 1),
            Parent = backdropFill,
        })
        local function at(x: number): number
            return strength + (1 - strength) * x
        end
        Create("UIGradient", {
            Rotation = rotation,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, strength),
                NumberSequenceKeypoint.new(0.18, at(0.38)),
                NumberSequenceKeypoint.new(0.4, at(0.78)),
                NumberSequenceKeypoint.new(0.65, at(0.96)),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Parent = layer,
        })
        self_win:_trackAccent(layer, function(accent)
            layer.BackgroundColor3 = accent
        end)
    end
    accentWash(-165, 0.88)
    accentWash(15, 0.95)

    local depth = Create("Frame", {
        Name = "Depth",
        BackgroundColor3 = Color3.new(0, 0, 0),
        Size = UDim2.fromScale(1, 1),
        Parent = backdropFill,
    })
    Create("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.45, 1),
            NumberSequenceKeypoint.new(0.8, 0.9),
            NumberSequenceKeypoint.new(1, 0.78),
        }),
        Parent = depth,
    })

    local EFFECT_NAMES = {
        "None", "Particles", "Snow", "Rain", "Bubbles", "Fireflies",
        "Embers", "Stars", "Comets", "Bokeh", "Aurora", "Confetti",
    }
    local EFFECT_TWINKLE = { 0.8, 2 }
    local CONFETTI_HUES = { 0, 0.08, 0.33, 0.5, 0.58, 0.85 }

    local function hueShift(color: Color3, shift: number, minSat: number?, minVal: number?): Color3
        local hue, sat, val = color:ToHSV()
        return Color3.fromHSV((hue + shift) % 1, math.max(sat, minSat or 0), math.max(val, minVal or 0))
    end

    local EFFECTS = {
        Particles = {
            shape = "dot", color = "Accent", depth = true, wrap = true,
            size = { 1.5, 5 }, opacity = { 0.14, 0.55 }, vx = { -9, 9 }, vy = { -22, -6 },
            sway = 7, twinkle = 0.35,
        },
        Snow = {
            shape = "dot", color = "TitleText", depth = true, wrap = true,
            size = { 1.5, 6 }, opacity = { 0.2, 0.8 }, vx = { -3, 9 }, vy = { 18, 56 }, sway = 14,
        },
        Rain = {
            shape = "streak", color = "TitleText", depth = true, count = 1.4,
            size = { 1, 1.6 }, length = { 12, 30 }, opacity = { 0.12, 0.42 }, speed = { 380, 720 }, angle = 14,
        },
        Bubbles = {
            shape = "ring", color = "Accent", wrap = true, count = 0.7,
            size = { 6, 20 }, opacity = { 0.2, 0.55 }, vx = { -4, 4 }, vy = { -32, -10 },
            sway = 11, twinkle = 0.25,
        },
        Fireflies = {
            shape = "dot", color = "Accent", halo = true, wrap = true, count = 0.6,
            size = { 2, 4 }, opacity = { 0.6, 1 }, speed = { 7, 18 }, wander = 1.7,
            twinkle = 1, twinkleSpeed = { 1.1, 2.6 }, blink = true,
        },
        Embers = {
            shape = "dot", color = "Accent", wrap = true,
            size = { 1.5, 4 }, opacity = { 0.5, 1 }, vx = { -12, 12 }, vy = { -80, -30 }, sway = 9,
            life = { 1.8, 4.2 }, twinkle = 0.55, twinkleSpeed = { 7, 13 },
            tint = function(color: Color3, k: number): Color3
                return color:Lerp(Color3.fromRGB(255, 236, 200), k * 0.6)
            end,
        },
        Stars = {
            shape = "dot", color = "TitleText", still = true, count = 1.3,
            size = { 1, 3 }, opacity = { 0.3, 0.95 }, life = { 6, 18 },
            twinkle = 0.8, twinkleSpeed = { 0.7, 2.4 },
        },
        Comets = {
            shape = "streak", color = "Accent", count = 0.12, min = 2, max = 8,
            size = { 1.5, 2.4 }, length = { 70, 150 }, opacity = { 0.55, 0.95 }, speed = { 300, 520 },
            angle = -58, rest = { 0.4, 3.5 },
        },
        Bokeh = {
            shape = "dot", color = "Accent", wrap = true, fine = true, count = 0.35,
            size = { 28, 96 }, opacity = { 0.035, 0.1 }, vx = { -6, 6 }, vy = { -8, -2 },
            twinkle = 0.5, twinkleSpeed = { 0.3, 0.8 },
        },
        Aurora = {
            shape = "band", color = "Accent", wrap = true, bleed = true, fine = true,
            count = 0.1, min = 3, max = 7,
            opacity = { 0.06, 0.15 }, vx = { 5, 16 }, twinkle = 0.6, twinkleSpeed = { 0.25, 0.6 },
            tint = function(color: Color3, k: number): Color3
                return hueShift(color, (k - 0.5) * 0.22)
            end,
        },
        Confetti = {
            shape = "chip", color = "Accent", wrap = true,
            size = { 4, 7 }, opacity = { 0.45, 0.85 }, vx = { -16, 16 }, vy = { 28, 82 },
            sway = 16, spin = { 70, 260 },
            tint = function(color: Color3, k: number): Color3
                local index = math.min(math.floor(k * #CONFETTI_HUES) + 1, #CONFETTI_HUES)
                return hueShift(color, CONFETTI_HUES[index], 0.55, 0.9)
            end,
        },
    }

    local effectLayer = Create("Frame", {
        Name = "Effects",
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Size = UDim2.fromScale(1, 1),
        ZIndex = -1,
        Parent = main,
    })
    local effectPool = {}
    local effectRandom = Random.new()
    local effectW, effectH = sizeX, sizeY
    local effectBuilt: string? = nil
    local effectClock = 0

    local function effectBounds(): (number, number)
        if not (self_win._minimized or self_win._minimizeAnimating) then
            local size = main.AbsoluteSize / math.max(mainScale.Scale, 0.01)
            if size.X >= 10 and size.Y >= 10 then
                effectW, effectH = size.X, size.Y
            end
        end
        return effectW, effectH
    end

    local function between(range, alpha: number): number
        return range[1] + (range[2] - range[1]) * alpha
    end

    local function buildParticle(spec)
        local frame = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Parent = effectLayer,
        })
        local p = { frame = frame, hue = effectRandom:NextNumber() }
        local shape = spec.shape

        if shape == "dot" or shape == "ring" then
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = frame })
        elseif shape == "chip" then
            Create("UICorner", { CornerRadius = UDim.new(0, 1), Parent = frame })
        end

        if shape == "ring" then
            p.stroke = Create("UIStroke", { Thickness = 1, Transparency = 1, Parent = frame })
            Create("UIGradient", {
                Rotation = 50,
                Transparency = NumberSequence.new(0, 0.7),
                Parent = p.stroke,
            })
        elseif shape == "streak" then
            Create("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(0.6, 0.55),
                    NumberSequenceKeypoint.new(1, 0),
                }),
                Parent = frame,
            })
        elseif shape == "band" then
            Create("UIGradient", {
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(0.5, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = frame,
            })
        end

        if spec.halo then
            p.halo = Create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromScale(3.6, 3.6),
                Parent = frame,
            })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = p.halo })
        end
        return p
    end

    local function paintParticle(p, spec)
        local color = self_win._theme[spec.color]
        if spec.tint then
            color = spec.tint(color, p.hue)
        end
        p.frame.BackgroundColor3 = color
        if p.stroke then
            p.stroke.Color = color
        end
        if p.halo then
            p.halo.BackgroundColor3 = color
        end
    end

    local function fadeParticle(p, opacity: number)
        if p.stroke then
            p.stroke.Transparency = 1 - opacity
        else
            p.frame.BackgroundTransparency = 1 - opacity
        end
        if p.halo then
            p.halo.BackgroundTransparency = 1 - opacity * 0.16
        end
    end

    local function seedParticle(p, spec, w: number, h: number, fresh: boolean)
        local frame = p.frame
        local z = effectRandom:NextNumber()
        local zs = spec.depth and z * z or effectRandom:NextNumber()
        local pace = spec.depth and (0.45 + 0.8 * z) or 1
        local shape = spec.shape

        p.base = between(spec.opacity, spec.depth and z or effectRandom:NextNumber())
        p.phase = effectRandom:NextNumber(0, math.pi * 2)
        p.freq = effectRandom:NextNumber(0.4, 1.2)
        p.sway = (spec.sway or 0) * pace
        p.age = 0
        p.life = spec.life and between(spec.life, effectRandom:NextNumber()) or nil
        p.rest = spec.rest and between(spec.rest, effectRandom:NextNumber()) or nil
        p.pulse = spec.twinkle and between(spec.twinkleSpeed or EFFECT_TWINKLE, effectRandom:NextNumber()) or nil
        p.spin = nil
        p.shown = nil
        p.reach, p.pad = 0, 0
        p.vx, p.vy = 0, 0

        if shape == "streak" then
            local length = between(spec.length, zs)
            local speed = between(spec.speed, z)
            local angle = math.rad(spec.angle)
            p.vx, p.vy = -math.sin(angle) * speed, math.cos(angle) * speed
            p.reach, p.pad = length / 2, length / 2
            frame.Rotation = spec.angle
            frame.Size = UDim2.fromOffset(between(spec.size, zs), length)
        elseif shape == "band" then
            p.span = effectRandom:NextNumber(0.3, 0.58)
            p.vx = between(spec.vx, effectRandom:NextNumber()) * (effectRandom:NextNumber() < 0.5 and -1 or 1)
            frame.Size = UDim2.fromScale(p.span, 1)
        else
            local size = between(spec.size, zs)
            p.pad = size / 2
            if spec.wander then
                p.speed = between(spec.speed, effectRandom:NextNumber())
                p.heading = effectRandom:NextNumber(0, math.pi * 2)
            elseif not spec.still then
                p.vx = between(spec.vx, effectRandom:NextNumber()) * pace
                p.vy = between(spec.vy, effectRandom:NextNumber()) * pace
            end
            if shape == "chip" then
                p.reach = size
                p.spin = between(spec.spin, effectRandom:NextNumber()) * (effectRandom:NextNumber() < 0.5 and -1 or 1)
                p.rot = effectRandom:NextNumber(0, 360)
                frame.Size = UDim2.fromOffset(size, size * 1.5)
            else
                frame.Size = UDim2.fromOffset(size, size)
            end
        end

        if shape == "streak" then
            local shift = p.vx / p.vy * h
            p.x = effectRandom:NextNumber(math.min(0, -shift), math.max(w, w - shift))
        else
            p.x = effectRandom:NextNumber(0, w)
        end
        if (fresh and not spec.rest) or p.vy == 0 or spec.wander then
            p.y = effectRandom:NextNumber(0, h)
        else
            p.y = p.vy > 0 and -(p.pad + 6) or h + p.pad + 6
        end
    end

    -- most effects run on the engine's 2D emitter where the client has one: nothing
    -- is moved from Lua, and every particle fades in and out by itself. a recipe is
    -- split over a few emitters, dim slow ones behind brighter quick ones.
    -- mass: emitter particles that stand in for one of the old frames
    -- band: how far past the edges they spawn, so the upstream side does not thin out
    local EMIT = {
        scale = 1.3, -- the stock dot looks smaller than a frame of the same size
        list = {},
        flow = false,
        fill = 0,
        recipes = {
            Particles = {
                life = { 6, 11 }, speed = { 6, 22 }, spread = 50, size = { 0.75, 2.5 }, alpha = { 0.14, 0.55 },
                mass = 2.5, band = 0.3,
            },
            Snow = {
                life = { 5, 9 }, speed = { 18, 56 }, spread = 16, size = { 0.75, 3 }, alpha = { 0.2, 0.8 },
                color = "TitleText", fall = true, mass = 3, band = 0.6,
            },
            Embers = {
                life = { 1.8, 4.2 }, speed = { 30, 80 }, spread = 24, size = { 0.75, 2 }, alpha = { 0.5, 1 },
                hot = true, glow = true, finish = 0.4, mass = 2.5, band = 0.35,
            },
            Stars = {
                life = { 6, 18 }, speed = { 0, 0 }, spread = 0, size = { 0.5, 1.5 }, alpha = { 0.3, 0.95 },
                color = "TitleText", flicker = true, mass = 3,
            },
            Rain = {
                life = { 0.55, 0.95 }, speed = { 380, 720 }, spread = 0, size = { 8, 16 }, alpha = { 0.12, 0.42 },
                icon = "minus", turn = 90, color = "TitleText", fall = true, fade = { 0.1, 0.75 }, mass = 2, band = 0.9,
            },
            Bubbles = {
                life = { 6, 11 }, speed = { 10, 32 }, spread = 20, size = { 3.6, 12 }, alpha = { 0.2, 0.55 },
                icon = "circle", finish = 1.25, mass = 2, band = 0.4,
            },
            Confetti = {
                life = { 5, 9 }, speed = { 28, 82 }, spread = 34, size = { 2, 3.5 }, alpha = { 0.45, 0.85 },
                layers = 6, hues = CONFETTI_HUES, fall = true, tumble = true, mass = 2.5, band = 0.8,
            },
            Bokeh = {
                life = { 10, 18 }, speed = { 2, 8 }, spread = 90, size = { 14, 48 }, alpha = { 0.035, 0.1 },
                fade = { 0.3, 0.6 }, glow = true, mass = 1.5, band = 0.15,
            },
        },
    }

    function EMIT.paint(recipe)
        local t = self_win._theme
        local base = t[recipe.color or "Accent"]
        local _, _, value = t.WindowBackground:ToHSV()
        for index, emitter in ipairs(EMIT.list) do
            local color = base
            if recipe.hues then
                color = hueShift(base, recipe.hues[(index - 1) % #recipe.hues + 1], 0.55, 0.9)
            end
            emitter.Color = recipe.hot
                and ColorSequence.new(color:Lerp(Color3.fromRGB(255, 236, 200), 0.6), color)
                or ColorSequence.new(color)
            emitter.Blend = (recipe.glow and value < 0.5) and 1 or 0 -- light adds up on a dark window only
        end
    end

    -- ring and streak come from the icon pack, which is still on its way during a
    -- first run. nil: ask again later. false: this recipe has to stay on frames
    function EMIT.skin(recipe): boolean?
        if not recipe.icon then
            return true
        end
        local image = ResolveIcon(recipe.icon)
        if string.sub(image, 1, #ICON_MARK) == ICON_MARK then
            return nil
        end
        return image ~= "" and pcall(function()
            for _, emitter in ipairs(EMIT.list) do
                emitter.TextureContent = Content.fromUri(image)
            end
        end)
    end

    function EMIT.build(recipe): boolean
        local point = NumberSequenceKeypoint.new
        local grow = recipe.icon and 1 or EMIT.scale
        local finish = recipe.finish or 1
        local fadeIn, fadeOut = 0.15, 0.65
        if recipe.fade then
            fadeIn, fadeOut = recipe.fade[1], recipe.fade[2]
        end

        local ok = pcall(function()
            for layer = 1, recipe.layers or 2 do
                local near = layer % 2 == 0
                local function part(range): (number, number)
                    local mid = (range[1] + range[2]) / 2
                    if near then
                        return mid, range[2]
                    end
                    return range[1], mid
                end
                local slow, quick = part(recipe.speed)
                local small, big = part(recipe.size)
                local faint, clear = part(recipe.alpha)
                local size, sizeEnv = (small + big) / 2 * grow, (big - small) / 2 * grow
                local veil, veilEnv = 1 - (faint + clear) / 2, (clear - faint) / 2

                local fade = { point(0, 1), point(fadeIn, veil, veilEnv), point(fadeOut, veil, veilEnv), point(1, 1) }
                if recipe.flicker then
                    -- every keypoint rolls its own value, so each star breathes its own way
                    fade = { point(0, 1) }
                    for step = 1, 5 do
                        table.insert(fade, point(step * 0.2 - 0.1, veil, veilEnv))
                    end
                    table.insert(fade, point(1, 1))
                end

                local emitter: any = Create("ParticleEmitter2D", {
                    Enabled = false,
                    EmissionMode = Enum.ParticleEmitter2DEmissionMode.BoundingBox,
                    EmissionSpread = Vector2.new(0, recipe.band or 0),
                    LockedToParent = true,
                    Lifetime = NumberRange.new(recipe.life[1], recipe.life[2]),
                    -- emitters point up, a negative speed is the way down
                    Speed = recipe.fall and NumberRange.new(-quick, -slow) or NumberRange.new(slow, quick),
                    SpreadAngle = recipe.spread,
                    Size = NumberSequence.new({ point(0, size, sizeEnv), point(1, size * finish, sizeEnv * finish) }),
                    Transparency = NumberSequence.new(fade),
                    ZIndex = layer,
                    Parent = effectLayer,
                })
                if recipe.turn then
                    emitter.Rotation = NumberRange.new(recipe.turn)
                end
                if recipe.tumble then
                    -- spinning and flipping over, the way paper falls
                    local flips = {}
                    for step = 0, 8 do
                        table.insert(flips, point(step / 8, step % 2 == 0 and 0.5 or -0.5))
                    end
                    emitter.Rotation = NumberRange.new(0, 360)
                    emitter.RotSpeed = NumberRange.new(-260, 260)
                    emitter.Squash = NumberSequence.new(flips)
                end
                table.insert(EMIT.list, emitter)
            end
            EMIT.paint(recipe)
        end)
        if not ok then
            effectLayer:ClearAllChildren()
            table.clear(EMIT.list)
        end
        return ok
    end

    local function rebuildEffects()
        local name = self_win._effectName
        local spec = EFFECTS[name]
        local recipe = EMIT.recipes[name]
        local target = 0
        if spec then
            target = math.clamp(
                math.floor(self_win._effectDensity * (spec.count or 1) + 0.5),
                spec.min or 1,
                spec.max or 160
            )
        end

        if name ~= effectBuilt then
            effectLayer:ClearAllChildren()
            table.clear(effectPool)
            table.clear(EMIT.list)
            effectBuilt = name
            EMIT.flow, EMIT.wait = false, nil
            -- no emitter on this client, or no texture for the recipe: it stays on frames
            if recipe and not recipe.off and EMIT.build(recipe) then
                local skinned = EMIT.skin(recipe)
                if skinned == nil then
                    EMIT.wait = recipe
                elseif not skinned then
                    effectLayer:ClearAllChildren()
                    table.clear(EMIT.list)
                end
            end
        end

        if recipe and #EMIT.list > 0 then
            -- rate times lifetime is how many are in the air at once
            local share = target * (recipe.mass or 1) * (1 + (recipe.band or 0)) / #EMIT.list
            local fill = math.floor(share + 0.5)
            for _, emitter in ipairs(EMIT.list) do
                emitter.Rate = share / ((recipe.life[1] + recipe.life[2]) / 2)
                -- a raised density shows now, not a lifetime later
                if EMIT.flow and fill > EMIT.fill then
                    emitter:Emit(fill - EMIT.fill)
                end
            end
            EMIT.fill = fill
            return
        end

        for index = #effectPool, target + 1, -1 do
            effectPool[index].frame:Destroy()
            effectPool[index] = nil
        end
        if not spec then
            return
        end

        local w, h = effectBounds()
        for _ = #effectPool + 1, target do
            local p = buildParticle(spec)
            paintParticle(p, spec)
            seedParticle(p, spec, w, h, true)
            table.insert(effectPool, p)
        end
    end

    self_win:_connect(RunService.Heartbeat, function(dt)
        if #EMIT.list > 0 then
            local waiting = EMIT.wait
            if waiting then
                local skinned = EMIT.skin(waiting)
                if skinned == nil then
                    return
                end
                EMIT.wait = nil
                if not skinned then
                    waiting.off = true
                    effectBuilt = nil
                    rebuildEffects()
                    return
                end
            end

            -- emitters run only while the window is open and standing still, and are
            -- emptied the moment it moves. they start with the air mostly full: a
            -- whole burst would also die together, one lifetime later
            local flow = self_win._shown == true and not self_win._visAnimating
                and not self_win._minimized and not self_win._minimizeAnimating
            if flow ~= EMIT.flow then
                EMIT.flow = flow
                for _, emitter in ipairs(EMIT.list) do
                    emitter.Enabled = flow
                    if flow then
                        emitter:Emit(math.floor(EMIT.fill * 0.6))
                    else
                        emitter:Clear()
                    end
                end
            end
            return
        end
        if #effectPool == 0 or not self_win._shown then
            return
        end
        if self_win._minimized and not self_win._minimizeAnimating then
            return
        end
        local spec = EFFECTS[self_win._effectName]
        if not spec then
            return
        end

        effectClock += dt
        if effectClock < 1 / 90 then
            return
        end
        local step = math.min(effectClock, 0.1)
        effectClock = 0

        local w, h = effectBounds()
        local now = os.clock()
        local levels = spec.fine and 400 or 100
        local isBand = spec.shape == "band"

        for _, p in ipairs(effectPool) do
            if p.rest then
                p.rest -= step
                if p.rest > 0 then
                    if p.shown ~= 0 then
                        p.shown = 0
                        fadeParticle(p, 0)
                    end
                    continue
                end
                p.rest = nil
            end

            p.age += step
            if spec.wander then
                p.heading += math.sin(now * p.freq * 0.8 + p.phase) * spec.wander * step
                p.vx, p.vy = math.cos(p.heading) * p.speed, math.sin(p.heading) * p.speed
            end
            if isBand then
                p.pad = p.span * w * 0.5
                p.y = h * 0.5
            end
            p.x += p.vx * step
            p.y += p.vy * step

            local margin = p.pad + 24
            local dead = p.life ~= nil and p.age > p.life
            if spec.wrap then
                if p.x < -margin then
                    p.x += w + margin * 2
                elseif p.x > w + margin then
                    p.x -= w + margin * 2
                end
            elseif (p.vx > 0 and p.x > w + margin) or (p.vx < 0 and p.x < -margin) then
                dead = true
            end
            if spec.wander then
                if p.y < -margin then
                    p.y += h + margin * 2
                elseif p.y > h + margin then
                    p.y -= h + margin * 2
                end
            elseif (p.vy > 0 and p.y > h + margin) or (p.vy < 0 and p.y < -margin) then
                dead = true
            end
            if dead then
                seedParticle(p, spec, w, h, false)
            end

            local x = p.x
            if p.sway ~= 0 then
                x += math.sin(now * p.freq + p.phase) * p.sway
            end

            local opacity = p.base
            if not spec.bleed then
                opacity *= math.clamp((math.min(x, w - x, p.y, h - p.y) - p.reach) / 26, 0, 1)
            end
            if p.life then
                local k = p.age / p.life
                opacity *= math.clamp(k / 0.15, 0, 1) * math.clamp((1 - k) / 0.35, 0, 1)
            end
            if p.pulse then
                local s = 0.5 + 0.5 * math.sin(now * p.pulse + p.phase * 3)
                if spec.blink then
                    s *= s
                end
                opacity *= 1 - spec.twinkle * (1 - s)
            end
            opacity = math.floor(opacity * levels + 0.5) / levels

            p.frame.Position = UDim2.fromOffset(x, p.y)
            if p.spin then
                p.rot += p.spin * step
                p.frame.Rotation = p.rot
            end
            if opacity ~= p.shown then
                p.shown = opacity
                fadeParticle(p, opacity)
            end
        end
    end)

    self_win:_onThemeChanged(effectLayer, function()
        local recipe = EMIT.recipes[self_win._effectName]
        if recipe and #EMIT.list > 0 then
            EMIT.paint(recipe)
            return
        end
        local spec = EFFECTS[self_win._effectName]
        if not spec then
            return
        end
        for _, p in ipairs(effectPool) do
            paintParticle(p, spec)
        end
    end)

    local prefToken = 0
    self_win._savePrefs = function()
        prefToken += 1
        local token = prefToken
        task.delay(0.6, function()
            if token ~= prefToken or self_win._unloaded then
                return
            end
            self_win:_writeMeta({
                effect = self_win._effectName,
                density = self_win._effectDensity,
                keepInside = self_win._keepInside == true,
            })
        end)
    end

    self_win.SetBackgroundEffect = function(_, name: string)
        if not EFFECTS[name] then
            name = "None"
        end
        self_win._effectName = name
        rebuildEffects()
        local dropdown = self_win._effectDropdown
        if dropdown and dropdown:Get() ~= name then
            dropdown:Set(name, true)
        end
        self_win._savePrefs()
    end

    self_win.SetEffectDensity = function(_, amount: number)
        amount = math.clamp(math.floor(amount + 0.5), 8, 80)
        self_win._effectDensity = amount
        rebuildEffects()
        local slider = self_win._effectSlider
        if slider and slider:Get() ~= amount then
            slider:Set(amount, true)
        end
        self_win._savePrefs()
    end

    local prefs = self_win:_readMeta()
    self_win._keepInside = prefs.keepInside == true
    self_win._effectDensity = type(prefs.density) == "number" and math.clamp(math.floor(prefs.density), 8, 80) or 28
    self_win._effectName = (type(prefs.effect) == "string" and EFFECTS[prefs.effect]) and prefs.effect or "None"
    rebuildEffects()

    local topbar = Create("Frame", {
        Name = "Topbar",
        Active = true,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, TOPBAR_H),
        Parent = main,
    })

    local topSheen = Create("Frame", {
        Name = "Sheen",
        BackgroundColor3 = theme.HoverColor,
        BackgroundTransparency = 0.955,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 0,
        Parent = topbar,
    })
    ApplyCorner(topSheen, 10)
    Shade(topSheen, 0, 0, 1)
    self_win:_track(topSheen, "BackgroundColor3", "HoverColor")

    local SEARCH_W = 150
    local SEARCH_W_FOCUS = 220
    local RIGHT_RESERVED = 144 + SEARCH_W_FOCUS + 12

    local logoImage = ResolveIcon(config.Icon)

    local logo = Create("ImageLabel", {
        Name = "Logo",
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 14, 0.5, 0),
        Size = UDim2.fromOffset(18, 18),
        Image = logoImage,
        ImageColor3 = theme.Accent,
        Visible = logoImage ~= "",
        Parent = topbar,
    })
    self_win:_trackAccent(logo, function(accent)
        logo.ImageColor3 = accent
    end)

    local titleX = logoImage ~= "" and 40 or 16
    local titleText, subtitleText = tostring(config.Title or "Nexo"), tostring(config.Subtitle or "")

    local titleLabel = Create("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(titleX, 0),
        Size = UDim2.new(1, -(titleX + RIGHT_RESERVED), 1, 0),
        FontFace = Fonts.Bold,
        RichText = true,
        TextColor3 = theme.TitleText,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, -- a clip would cut the text glow
        Parent = topbar,
    })
    local titleGlow: any = AddShadow(titleLabel, {
        Mode = "Text",
        BlurRadius = UDim.new(0, 12),
        Color = theme.Accent,
        Transparency = 0.65,
    })
    if titleGlow then
        self_win:_trackAccent(titleGlow, function(accent)
            titleGlow.Color = accent
        end)
    end
    self_win:_track(titleLabel, "TextColor3", "TitleText")

    local function renderTitle()
        local text = EscapeRich(titleText)
        if subtitleText ~= "" then
            text ..= '  <font size="12" weight="regular" transparency="0.45">' .. EscapeRich(subtitleText) .. "</font>"
        end
        titleLabel.Text = text
    end
    renderTitle()

    self_win.SetTitle = function(_, text: string)
        titleText = tostring(text)
        renderTitle()
    end
    self_win.SetSubtitle = function(_, text: string?)
        subtitleText = tostring(text or "")
        renderTitle()
    end
    self_win.SetIcon = function(_, newIcon: (string | number)?)
        local image = ResolveIcon(newIcon)
        local x = image ~= "" and 40 or 16
        ApplyIcon(logo, image)
        logo.Visible = image ~= ""
        titleLabel.Position = UDim2.fromOffset(x, 0)
        titleLabel.Size = UDim2.new(1, -(x + RIGHT_RESERVED), 1, 0)
    end

    local topDivider = Create("Frame", {
        Name = "Divider",
        AnchorPoint = Vector2.new(0, 1),
        BackgroundColor3 = theme.Stroke,
        BackgroundTransparency = 0.94,
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 1),
        Parent = topbar,
    })
    self_win:_track(topDivider, "BackgroundColor3", "Stroke")
    Create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.08, 0),
            NumberSequenceKeypoint.new(0.92, 0),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Parent = topDivider,
    })

    local topAccent = Create("Frame", {
        Name = "AccentLine",
        AnchorPoint = Vector2.new(0, 1),
        BackgroundColor3 = theme.Accent,
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 1),
        Parent = topbar,
    })
    local accentBand = Create("UIGradient", {
        Offset = Vector2.new(-0.45, 0),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0.1),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Parent = topAccent,
    })
    -- the engine runs this one, no script time per frame
    Tween(accentBand, TweenInfo.new(4.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
        Offset = Vector2.new(0.45, 0),
    })
    self_win:_trackAccent(topAccent, function(accent)
        topAccent.BackgroundColor3 = accent
    end)

    local closeBtn = MakeGlassButton(self_win, topbar, IconOr("x", "rbxassetid://84425520427816"), -24, Color3.fromRGB(235, 87, 87))

    local maxIcon = FirstIcon({ "maximize-2", "maximize", "expand" })
    local restoreIcon = FirstIcon({ "minimize-2", "shrink", "minimize" })
    local maximizeBtn, maximizeCtl = MakeGlassButton(self_win, topbar, maxIcon, -56)

    local maxGlyph: Frame? = nil
    if maxIcon == "" then
        local glyph = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(10, 10),
            Parent = maximizeBtn,
        })
        ApplyCorner(glyph, 2)
        local glyphStroke = Create("UIStroke", {
            Color = theme.IconColor,
            Thickness = 1.5,
            Transparency = 0.25,
            Parent = glyph,
        })
        self_win:_track(glyphStroke, "Color", "IconColor")
        maxGlyph = glyph
    end

    local minimizeBtn = MakeGlassButton(self_win, topbar,
        IconOr("minus", "rbxassetid://78357418744409"), -88)
    local settingsBtn, settingsCtl = MakeGlassButton(self_win, topbar,
        ResolveIcon(10734950309), -120)
    self_win._settingsCtl = settingsCtl

    local searchHolder = Create("Frame", {
        Name = "SearchHolder",
        Active = true,
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundColor3 = theme.HoverColor,
        BackgroundTransparency = 0.94,
        ClipsDescendants = true,
        Position = UDim2.new(1, -144, 0.5, 0),
        Size = UDim2.fromOffset(SEARCH_W, 26),
        ZIndex = 3,
        Parent = topbar,
    })
    ApplyCorner(searchHolder, 999)
    self_win:_track(searchHolder, "BackgroundColor3", "HoverColor")
    local searchStroke = Create("UIStroke", { Color = theme.Accent, Transparency = 1, Parent = searchHolder })
    local searchGlow = AddShadow(searchHolder, {
        BlurRadius = UDim.new(0, 10),
        Color = theme.Accent,
        Transparency = 1,
        ShowBehindParent = false,
        ZIndex = -2,
    })

    local searchIcon = Create("ImageLabel", {
        Name = "SearchIcon",
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0.5, 0),
        Size = UDim2.fromOffset(13, 13),
        Image = ResolveIcon(10734943674),
        ImageTransparency = 0.4,
        Parent = searchHolder,
    })
    self_win:_track(searchIcon, "ImageColor3", "IconColor")

    local searchInput = Create("TextBox", {
        Name = "SearchInput",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(30, 0),
        Size = UDim2.new(1, -60, 1, 0),
        FontFace = Fonts.Regular,
        PlaceholderText = "Search",
        PlaceholderColor3 = theme.SecondaryText,
        ClearTextOnFocus = false,
        TextColor3 = theme.PrimaryText,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = searchHolder,
    })
    self_win:_track(searchInput, "TextColor3", "PrimaryText")
    self_win:_track(searchInput, "PlaceholderColor3", "SecondaryText")

    local searchHint = Create("TextLabel", {
        Name = "Hint",
        AnchorPoint = Vector2.new(1, 0.5),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -11, 0.5, 0),
        Size = UDim2.fromOffset(0, 14),
        FontFace = Fonts.Mono,
        Text = "Ctrl F",
        TextColor3 = theme.SecondaryText,
        TextTransparency = 0.35,
        TextSize = 10,
        Visible = UserInputService.KeyboardEnabled,
        Parent = searchHolder,
    })
    self_win:_track(searchHint, "TextColor3", "SecondaryText")

    local searchClear = Create("ImageButton", {
        Name = "ClearBtn",
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(12, 12),
        Image = ResolveIcon(10723346158),
        ImageTransparency = 0.4,
        Visible = false,
        Parent = searchHolder,
    })
    self_win:_track(searchClear, "ImageColor3", "IconColor")

    local body = Create("Frame", {
        Name = "Body",
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Position = UDim2.fromOffset(0, TOPBAR_H),
        Size = UDim2.new(1, 0, 1, -TOPBAR_H),
        Parent = main,
    })

    local navScroller = Create("ScrollingFrame", {
        Name = "NavigationScroller",
        BackgroundColor3 = theme.HoverColor,
        BackgroundTransparency = 0.955,
        Position = NavLayouts.Top.navPos,
        Size = NavLayouts.Top.navSize,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.X,
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.X,
        ZIndex = 2,
        Parent = body,
    })

    self_win:_addScroll(navScroller, { Bar = false })
    ApplyCorner(navScroller, 10)
    Shade(navScroller, 0, 0, 0.45)
    ApplyShadow(navScroller, 18, 6, 0.72)
    self_win:_track(navScroller, "BackgroundColor3", "HoverColor")
    local navStroke = Create("UIStroke", { Color = theme.Stroke, Transparency = 0.93, Parent = navScroller })
    Shade(navStroke, 0, 0, 0.65)
    self_win:_track(navStroke, "Color", "Stroke")

    local navPill = Create("Frame", {
        Name = "ActivePill",
        BackgroundColor3 = theme.Accent,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 3),
        Size = UDim2.fromOffset(0, NAV_H - 6),
        ZIndex = 1,
        Parent = navScroller,
    })
    ApplyCorner(navPill, 8)
    Shade(navPill, 0, 0, 0.94)
    self_win._navPillGlow = ApplyShadow(navPill, 14, 0, 1, theme.Accent)

    local navPillStroke = Create("UIStroke", { Color = theme.Accent, Transparency = 1, Parent = navPill })
    Shade(navPillStroke, 0, 0, 0.9)

    local navBar = Create("Frame", {
        Name = "AccentBar",
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = theme.Accent,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(3, 14),
        ZIndex = 2,
        Parent = navPill,
    })
    ApplyCorner(navBar, 999)
    self_win._navBarGlow = ApplyShadow(navBar, 8, 0, 1, theme.Accent)

    self_win._navPill = navPill
    self_win._navPillStroke = navPillStroke
    self_win._navBar = navBar
    self_win:_onThemeChanged(navScroller, function()
        self_win:_updateNav()
    end)

    local navContainer = Create("Frame", {
        Name = "NavigationContainer",
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 0, 1, 0),
        ZIndex = 2,
        Parent = navScroller,
    })
    local navLayout = Create("UIListLayout", {
        Padding = UDim.new(0, 2),
        FillDirection = Enum.FillDirection.Horizontal,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = navContainer,
    })
    Pad(navContainer, 3, 3, 3, 3)

    local tabHolder = Create("Frame", {
        Name = "TabHolder",
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Position = NavLayouts.Top.pagePos,
        Size = NavLayouts.Top.pageSize,
        Parent = body,
    })

    local emptyLabel = Create("TextLabel", {
        Name = "EmptySearch",
        AnchorPoint = Vector2.new(0.5, 0),
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 0, 40),
        Size = UDim2.new(1, -40, 0, 20),
        FontFace = Fonts.Regular,
        TextColor3 = theme.SecondaryText,
        TextSize = 13,
        Fit = true,
        Visible = false,
        ZIndex = 5,
        Parent = tabHolder,
    })
    self_win:_track(emptyLabel, "TextColor3", "SecondaryText")

    local settingsPage = Create("Frame", {
        Name = "SettingsTab",
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        Parent = tabHolder,
    })
    self_win._settingsPage = settingsPage

    local dockPreview = Create("Frame", {
        Name = "DockPreview",
        BackgroundColor3 = theme.Accent,
        BackgroundTransparency = 1,
        Position = NavLayouts.Top.navPos,
        Size = NavLayouts.Top.navSize,
        Visible = false,
        ZIndex = 40,
        Parent = body,
    })
    ApplyCorner(dockPreview, 10)
    local dockStroke = Create("UIStroke", { Color = theme.Accent, Transparency = 1, Parent = dockPreview })
    self_win:_trackAccent(dockPreview, function(accent)
        dockPreview.BackgroundColor3 = accent
        dockStroke.Color = accent
    end)

    local resizer = Create("Frame", {
        Name = "ResizeHandles",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 60,
        Parent = main,
    })

    self_win.ScreenGui = screenGui
    self_win.Main = main
    self_win.TitleLabel = titleLabel
    self_win._scale = mainScale
    self_win._tabHolder = tabHolder
    self_win._navContainer = navContainer
    self_win._navScroller = navScroller
    self_win._navLayout = navLayout
    self_win._searchInput = searchInput
    self_win._emptyLabel = emptyLabel

    local pageCurtain = Create("Frame", {
        Name = "PageCurtain",
        BackgroundColor3 = theme.WindowBackground,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        ZIndex = 20,
        Parent = tabHolder,
    })
    ApplyCorner(pageCurtain, 8)
    self_win:_track(pageCurtain, "BackgroundColor3", "WindowBackground")
    self_win._pageCurtain = pageCurtain

    local navToggle = Create("TextButton", {
        Name = "NavToggle",
        BackgroundColor3 = theme.HoverColor,
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Visible = false,
        ZIndex = 3,
        Parent = body,
    })
    ApplyCorner(navToggle, 8)
    self_win:_track(navToggle, "BackgroundColor3", "HoverColor")

    local navToggleIcon = Create("ImageLabel", {
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 15, 0.5, 0),
        Size = UDim2.fromOffset(14, 14),
        ImageColor3 = theme.IconColor,
        ImageTransparency = 0.5,
        Parent = navToggle,
    })

    local navToggleText = Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(37, 0),
        Size = UDim2.new(1, -45, 1, 0),
        FontFace = Fonts.Medium,
        Text = "Collapse",
        TextColor3 = theme.NavText,
        TextSize = 12,
        TextTransparency = 0.5,
        TextXAlignment = Enum.TextXAlignment.Left,
        Fit = true,
        Parent = navToggle,
    })
    self_win:_track(navToggleText, "TextColor3", "NavText")

    self_win._navToggle = navToggle

    local toggleIcons = {
        Left = {
            FirstIcon({ "panel-left-close", "sidebar-close" }),
            FirstIcon({ "panel-left-open", "sidebar-open" }),
        },
        Right = {
            FirstIcon({ "panel-right-close" }),
            FirstIcon({ "panel-right-open" }),
        },
    }
    local toggleChevron = ResolveIcon(10709790948)
    local toggleHover, togglePress = false, false

    local function renderNavToggle(animate: boolean?)
        local info = animate == false and INSTANT or FAST
        local t = self_win._theme
        local collapsed = self_win._navCollapsed == true
        local lit = toggleHover or togglePress
        -- the icon leans the way the sidebar is about to move
        local leftward = (self_win._navSide == "Left") ~= collapsed
        local lean = lit and (leftward and -2 or 2) or 0

        Tween(navToggle, info, {
            BackgroundTransparency = togglePress and 0.9 or (toggleHover and 0.94 or 1),
        })
        Tween(navToggleIcon, info, {
            ImageColor3 = lit and t.Accent or t.IconColor,
            ImageTransparency = lit and 0 or 0.5,
            Position = UDim2.new(0, 15 + lean, 0.5, 0),
        })
        Tween(navToggleText, info, { TextTransparency = collapsed and 1 or (lit and 0 or 0.5) })
    end
    self_win:_onThemeChanged(navToggle, function()
        renderNavToggle(false)
    end)

    self_win._syncNavToggle = function(side: string, animate: boolean?)
        local collapsed = self_win._navCollapsed == true
        local set = toggleIcons[side] or toggleIcons.Left
        local image = collapsed and set[2] or set[1]
        if image ~= "" then
            ApplyIcon(navToggleIcon, image)
            navToggleIcon.Rotation = 0
        else
            navToggleIcon.Image = toggleChevron
            Tween(navToggleIcon, animate == false and INSTANT or MEDIUM, {
                Rotation = ((side == "Left") ~= collapsed) and 90 or -90,
            })
        end
        renderNavToggle(animate)
    end

    navToggle.MouseEnter:Connect(function()
        toggleHover = true
        renderNavToggle()
    end)
    navToggle.MouseLeave:Connect(function()
        toggleHover = false
        togglePress = false
        renderNavToggle()
    end)
    navToggle.MouseButton1Down:Connect(function()
        togglePress = true
        renderNavToggle()
    end)
    navToggle.MouseButton1Up:Connect(function()
        togglePress = false
        renderNavToggle()
    end)
    navToggle.MouseButton1Click:Connect(function()
        self_win:SetNavCollapsed(not self_win._navCollapsed)
    end)
    self_win:AttachTooltip(navToggle, function()
        return self_win._navCollapsed and "Expand sidebar" or "Collapse sidebar"
    end)

    local navHandle = Create("TextButton", {
        Name = "NavResize",
        AnchorPoint = Vector2.new(0.5, 0),
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 10, 1, -16),
        Visible = false,
        ZIndex = 6,
        Parent = body,
    })
    local navHandleLine = Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = theme.Stroke,
        BackgroundTransparency = 0.93,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0, 1, 1, 0),
        Parent = navHandle,
    })
    ApplyCorner(navHandleLine, 999)
    self_win._navHandle = navHandle

    local navDrag: InputObject? = nil
    local navHandleHover = false

    local function renderNavHandle()
        local lit = navHandleHover or navDrag ~= nil
        Tween(navHandleLine, FAST, {
            BackgroundColor3 = lit and self_win._theme.Accent or self_win._theme.Stroke,
            BackgroundTransparency = lit and 0.25 or 0.93,
            Size = UDim2.new(0, lit and 2 or 1, 1, 0),
        })
    end
    self_win:_onThemeChanged(navHandle, renderNavHandle)

    navHandle.MouseEnter:Connect(function()
        navHandleHover = true
        renderNavHandle()
    end)
    navHandle.MouseLeave:Connect(function()
        navHandleHover = false
        renderNavHandle()
    end)
    navHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            navDrag = input
            renderNavHandle()
        end
    end)

    self_win:_connect(UserInputService.InputChanged, function(input)
        local drag = navDrag
        if not drag then
            return
        end
        local isMouse = drag.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement
        if not isMouse and input ~= drag then
            return
        end

        local scale = math.max(mainScale.Scale, 0.01)
        local bx, bw = body.AbsolutePosition.X, body.AbsoluteSize.X
        local raw = self_win._navSide == "Left"
            and (input.Position.X - bx)
            or (bx + bw - input.Position.X)
        raw = raw / scale - (8 + NAV_GAP)

        if raw < NAV_SNAP then
            if not self_win._navCollapsed then
                self_win._navCollapsed = true
                self_win:SetNavPosition(self_win._navSide, MEDIUM, true)
            end
        else
            local wasCollapsed = self_win._navCollapsed == true
            self_win._navCollapsed = false
            self_win._navWidth = math.clamp(math.floor(raw + 0.5), SIDE_W_LO, SIDE_W_HI)
            self_win:SetNavPosition(self_win._navSide, wasCollapsed and MEDIUM or DRAG, true)
        end
    end)

    self_win:_connect(UserInputService.InputEnded, function(input)
        if not navDrag then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input == navDrag then
            navDrag = nil
            renderNavHandle()
            self_win:_saveLayout()
        end
    end)

    local searchPanel = Create("Frame", {
        Name = "SearchResults",
        Active = true,
        AnchorPoint = Vector2.new(1, 0),
        BackgroundColor3 = theme.GradientBottom,
        ClipsDescendants = true,
        Position = UDim2.new(1, -144, 0, TOPBAR_H - 4),
        Size = UDim2.fromOffset(300, 0),
        Visible = false,
        ZIndex = 80,
        Parent = main,
    })
    ApplyCorner(searchPanel, 10)
    Elevate(searchPanel, 20, 8, 0.5)
    self_win:_track(searchPanel, "BackgroundColor3", "GradientBottom")
    local searchPanelStroke = Create("UIStroke", { Color = theme.Stroke, Transparency = 0.88, Parent = searchPanel })
    self_win:_track(searchPanelStroke, "Color", "Stroke")

    local searchList = Create("ScrollingFrame", {
        Name = "List",
        Active = true,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
        ScrollBarImageTransparency = 0.8,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Parent = searchPanel,
    })
    Create("UIListLayout", {
        Padding = UDim.new(0, 2),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = searchList,
    })
    Pad(searchList, 6, 6, 6, 6)

    self_win._searchPanel = searchPanel
    self_win._searchList = searchList
    self_win._searchScroll = self_win:_addScroll(searchList, { Priority = 10 })
    self_win._searchScroll.onRelease = function()
        self_win:_syncSearchPanel()
    end

    searchPanel.MouseEnter:Connect(function()
        self_win._searchPanelHovered = true
    end)
    searchPanel.MouseLeave:Connect(function()
        self_win._searchPanelHovered = false
        self_win:_syncSearchPanel()
    end)
    searchInput.Focused:Connect(function()
        self_win._searchFocused = true
        self_win:_syncSearchPanel()
    end)
    searchInput.FocusLost:Connect(function(enterPressed)
        self_win._searchFocused = false
        local first = self_win._searchResults and self_win._searchResults[1]
        if enterPressed and first then
            self_win:_reveal(first)
            return
        end
        task.delay(0.15, function()
            if not self_win._unloaded then
                self_win:_syncSearchPanel()
            end
        end)
    end)

    local searchFocused = false
    local searchHovered = false

    local function refreshSearch()
        local t = self_win._theme
        local hasText = searchInput.Text ~= ""
        local wide = searchFocused or hasText
        local lit = searchFocused or searchHovered
        local width = wide and SEARCH_W_FOCUS or (searchHovered and SEARCH_W + 14 or SEARCH_W)

        searchClear.Visible = hasText
        searchHint.Visible = (not hasText) and (not searchFocused) and UserInputService.KeyboardEnabled
        Tween(searchHolder, MEDIUM, {
            Size = UDim2.fromOffset(width, 26),
            BackgroundTransparency = searchFocused and 0.9 or (searchHovered and 0.915 or 0.94),
        })
        Tween(searchIcon, FAST, {
            ImageColor3 = lit and t.Accent or t.IconColor,
            ImageTransparency = searchFocused and 0 or (searchHovered and 0.1 or 0.4),
        })
        Tween(searchHint, FAST, { TextTransparency = searchHovered and 0.05 or 0.35 })
        searchStroke.Color = t.Accent
        Tween(searchStroke, FAST, { Transparency = searchFocused and 0.55 or (searchHovered and 0.78 or 1) })
        if searchGlow then
            (searchGlow :: any).Color = t.Accent
            Tween(searchGlow, FAST, { Transparency = searchFocused and 0.6 or (searchHovered and 0.85 or 1) })
        end
    end

    self_win:_onThemeChanged(searchHolder, function()
        local t = self_win._theme
        searchStroke.Color = t.Accent
        if searchGlow then
            searchGlow.Color = t.Accent
        end
        if searchFocused or searchHovered then
            searchIcon.ImageColor3 = t.Accent
        end
    end)

    searchHolder.MouseEnter:Connect(function()
        searchHovered = true
        refreshSearch()
    end)
    searchHolder.MouseLeave:Connect(function()
        searchHovered = false
        refreshSearch()
    end)

    searchInput.Focused:Connect(function()
        searchFocused = true
        refreshSearch()
    end)
    searchInput.FocusLost:Connect(function()
        searchFocused = false
        refreshSearch()
    end)
    searchInput:GetPropertyChangedSignal("Text"):Connect(function()
        refreshSearch()
        self_win:_runSearch()
    end)
    searchClear.MouseButton1Click:Connect(function()
        searchInput.Text = ""
    end)

    self_win:_connect(UserInputService.InputBegan, function(input)
        if input.UserInputType ~= Enum.UserInputType.Keyboard or not self_win._shown then
            return
        end
        if not (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
            or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
            return
        end
        if UserInputService:GetFocusedTextBox() then
            return
        end

        if input.KeyCode == Enum.KeyCode.F then
            task.defer(function()
                self_win:FocusSearch()
            end)
        elseif input.KeyCode == Enum.KeyCode.Tab then
            local tabs = self_win._tabs
            if #tabs < 2 then
                return
            end
            local index = table.find(tabs, self_win._activeTab) or 1
            local back = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
                or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
            self_win:SelectTab(tabs[(index - 1 + (back and -1 or 1)) % #tabs + 1])
        end
    end)

    local useReopen = config.ShowOpenButton == true
        or (config.ShowOpenButton == nil and UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)

    local reopenBtn = Create("ImageButton", {
        Name = "Reopen",
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = theme.GradientBottom,
        BackgroundTransparency = 0.05,
        Position = UDim2.new(0, 12, 0.5, 0),
        Size = UDim2.fromOffset(42, 42),
        Image = "",
        Visible = false,
        ZIndex = 200,
        Parent = screenGui,
    })
    ApplyCorner(reopenBtn, 12)
    Elevate(reopenBtn, 14, 4, 0.55)
    self_win:_track(reopenBtn, "BackgroundColor3", "GradientBottom")
    local reopenStroke = Create("UIStroke", { Color = theme.Stroke, Transparency = 0.88, Parent = reopenBtn })
    self_win:_track(reopenStroke, "Color", "Stroke")

    local reopenIcon = Create("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(18, 18),
        Image = logoImage ~= "" and logoImage or ResolveIcon(10734950309),
        ImageColor3 = theme.Accent,
        Parent = reopenBtn,
    })
    self_win:_trackAccent(reopenIcon, function(accent)
        reopenIcon.ImageColor3 = accent
    end)

    local function refreshReopen()
        reopenBtn.Visible = useReopen
            and self_win._layoutReady == true
            and self_win._shown == false
            and not main.Visible
    end
    main:GetPropertyChangedSignal("Visible"):Connect(refreshReopen)
    reopenBtn.MouseButton1Click:Connect(function()
        self_win:Show()
    end)

    closeBtn.MouseButton1Click:Connect(function()
        self_win:Hide()
        if not self_win._closeHintShown then
            self_win._closeHintShown = true
            local content
            if useReopen then
                content = "Tap the floating button to bring it back."
            else
                local keybind = self_win._toggleKeybind
                local key = keybind and keybind:Get()
                content = "Press " .. (key and key.Name or "RightShift") .. " to bring it back."
            end
            self_win:Notify({
                Title = "Window hidden",
                Content = content,
                Icon = "eye-off",
                Duration = 4,
            })
        end
    end)

    local function syncResizer()
        resizer.Visible = not self_win._minimized and not self_win._maximized
    end

    local function maximizedGeometry(): (UDim2, UDim2)
        local view = screenGui.AbsoluteSize
        local inset = GuiService:GetGuiInset()
        local margin = 10
        local top = inset.Y + margin
        return UDim2.fromOffset(margin, top),
            UDim2.fromOffset(math.max(view.X - margin * 2, 320), math.max(view.Y - top - margin, 240))
    end

    self_win._syncMaximize = function()
        local on = self_win._maximized == true
        maximizeCtl.SetImage(on and restoreIcon or maxIcon)
        if maxGlyph then
            Tween(maxGlyph, MEDIUM, { Size = on and UDim2.fromOffset(7, 7) or UDim2.fromOffset(10, 10) })
        end
        syncResizer()
    end

    local function setMaximized(value: boolean)
        value = value == true
        if (self_win._maximized == true) == value
            or self_win._minimized
            or self_win._minimizeAnimating
            or self_win._maxAnimating then
            return
        end

        self_win._maxToken = (self_win._maxToken or 0) + 1
        local token = self_win._maxToken
        self_win._maxAnimating = true

        local position, size
        if value then
            self_win._preMax = { Size = main.Size, Position = main.Position }
            position, size = maximizedGeometry()
        else
            local before = self_win._preMax
            position = before and before.Position or UDim2.new(0.5, -(baseX / 2), 0.5, -(baseY / 2))
            size = before and before.Size or UDim2.fromOffset(baseX, baseY)
        end

        self_win._maximized = value
        self_win._syncMaximize()

        Tween(main, GLIDE, { Position = position, Size = size }).Completed:Once(function()
            if token ~= self_win._maxToken then
                return
            end
            self_win._maxAnimating = false
            if not value then
                self_win._preMax = nil
                self_win:_clampToScreen(true)
            end
            self_win:_saveLayout()
        end)
    end

    maximizeBtn.MouseButton1Click:Connect(function()
        setMaximized(not self_win._maximized)
    end)
    self_win.SetMaximized = function(_, value: boolean)
        setMaximized(value)
    end
    self_win.IsMaximized = function()
        return self_win._maximized == true
    end

    local function toggleMinimize()
        if self_win._minimizeAnimating or self_win._maxAnimating then
            return
        end
        self_win._minimizeAnimating = true
        self_win._minimized = not self_win._minimized
        syncResizer()

        local goal
        if self_win._minimized then
            if main.Size.Y.Offset > TOPBAR_H then
                self_win._restoreSize = main.Size
            end
            goal = UDim2.new(main.Size.X.Scale, main.Size.X.Offset, 0, TOPBAR_H)
        else
            goal = self_win._restoreSize or defaultSize
        end

        local tween = Tween(main, MEDIUM, { Size = goal })
        tween.Completed:Once(function()
            self_win._minimizeAnimating = false
        end)
    end

    minimizeBtn.MouseButton1Click:Connect(toggleMinimize)
    self_win._toggleMinimize = toggleMinimize

    MakeDraggable(self_win, topbar, main)

    local movingWindow = false
    local lastTopbarClick = 0

    topbar.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        movingWindow = true
        local now = os.clock()
        if now - lastTopbarClick < 0.3 then
            lastTopbarClick = 0
            toggleMinimize()
        else
            lastTopbarClick = now
        end
    end)

    self_win:_connect(UserInputService.InputEnded, function(input)
        if not movingWindow then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            movingWindow = false
            task.delay(0.12, function()
                if not self_win._unloaded and self_win._shown then
                    self_win:_clampToScreen(true)
                end
            end)
            task.delay(0.5, function()
                self_win:_saveLayout()
            end)
        end
    end)

    screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if not self_win._layoutReady then
            return
        end
        if self_win._maximized then
            if not self_win._minimized and not self_win._maxAnimating then
                local position, size = maximizedGeometry()
                main.Position = position
                main.Size = size
            end
            return
        end
        if self_win._shown and not self_win._visAnimating then
            self_win:_clampToScreen(false)
        end
    end)

    do
        local MIN_W, MIN_H = 480, 320
        local EDGE, TOP_CORNER, BOTTOM_CORNER = 6, 10, 18
        local INSET, RADIUS = 2, 10
        local SHOW = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local active = nil
        local handles = {}

        local function makeHandle(name: string, dx: number, dy: number, anchor: Vector2, position: UDim2, size: UDim2)
            local isCorner = dx ~= 0 and dy ~= 0

            local button = Create("TextButton", {
                Name = name,
                AnchorPoint = anchor,
                BackgroundTransparency = 1,
                Position = position,
                Size = size,
                ZIndex = isCorner and 2 or 1,
                Parent = resizer,
            })

            local handle = { button = button, hovered = false, pressed = false }

            if isCorner then
                local art = Create("Frame", {
                    Name = name .. "Art",
                    AnchorPoint = anchor,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(anchor.X, -dx * INSET, anchor.Y, -dy * INSET),
                    Size = UDim2.fromOffset(34, 34),
                    ZIndex = 3,
                    Parent = resizer,
                })
                Create("UICorner", { CornerRadius = UDim.new(0, RADIUS - INSET), Parent = art })
                local stroke = Create("UIStroke", {
                    Color = self_win._theme.Accent,
                    Thickness = INSET,
                    Transparency = 1,
                    Parent = art,
                })
                Create("UIGradient", {
                    Rotation = math.deg(math.atan2(dy, dx)),
                    Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 1),
                        NumberSequenceKeypoint.new(0.5, 1),
                        NumberSequenceKeypoint.new(0.78, 0.4),
                        NumberSequenceKeypoint.new(1, 0),
                    }),
                    Parent = stroke,
                })
                handle.target = stroke
                handle.alphaProp = "Transparency"
                handle.colorProp = "Color"
            else
                local vertical = dx ~= 0
                local line = Create("Frame", {
                    Name = name .. "Line",
                    AnchorPoint = anchor,
                    BackgroundColor3 = self_win._theme.Accent,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(anchor.X, -dx, anchor.Y, -dy),
                    Size = vertical and UDim2.new(0, 2, 0.5, 0) or UDim2.new(0.5, 0, 0, 2),
                    ZIndex = 3,
                    Parent = resizer,
                })
                ApplyCorner(line, 999)
                Create("UIGradient", {
                    Rotation = vertical and 90 or 0,
                    Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 1),
                        NumberSequenceKeypoint.new(0.5, 0),
                        NumberSequenceKeypoint.new(1, 1),
                    }),
                    Parent = line,
                })
                handle.target = line
                handle.alphaProp = "BackgroundTransparency"
                handle.colorProp = "BackgroundColor3"
            end

            local function render()
                local shown = handle.pressed or (handle.hovered and active == nil and not self_win._minimized)
                local goal = handle.pressed and 0 or (shown and 0.3 or 1)
                handle.target[handle.colorProp] = self_win._theme.Accent
                Tween(handle.target, SHOW, { [handle.alphaProp] = goal })
            end
            handle.render = render

            button.MouseEnter:Connect(function()
                handle.hovered = true
                render()
            end)
            button.MouseLeave:Connect(function()
                handle.hovered = false
                render()
            end)
            button.InputBegan:Connect(function(input)
                if self_win._minimized or self_win._maximized or self_win._maxAnimating then
                    return
                end
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    active = {
                        handle = handle,
                        input = input,
                        dx = dx,
                        dy = dy,
                        start = input.Position,
                        w = main.Size.X.Offset,
                        h = main.Size.Y.Offset,
                        pos = main.Position,
                    }
                    handle.pressed = true
                    for _, other in ipairs(handles) do
                        other.render()
                    end
                end
            end)

            table.insert(handles, handle)
            self_win:_trackAccent(button, function()
                render()
            end)
            return handle
        end

        local sideLength = -(TOP_CORNER + BOTTOM_CORNER)
        local sideShift = -(BOTTOM_CORNER - TOP_CORNER) / 2

        makeHandle("W", -1, 0, Vector2.new(0, 0.5), UDim2.new(0, 0, 0.5, sideShift), UDim2.new(0, EDGE, 1, sideLength))
        makeHandle("E", 1, 0, Vector2.new(1, 0.5), UDim2.new(1, 0, 0.5, sideShift), UDim2.new(0, EDGE, 1, sideLength))
        makeHandle("N", 0, -1, Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0), UDim2.new(1, -TOP_CORNER * 2, 0, 5))
        makeHandle("S", 0, 1, Vector2.new(0.5, 1), UDim2.fromScale(0.5, 1), UDim2.new(1, -BOTTOM_CORNER * 2, 0, EDGE))
        makeHandle("NW", -1, -1, Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromOffset(TOP_CORNER, TOP_CORNER))
        makeHandle("NE", 1, -1, Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.fromOffset(TOP_CORNER, TOP_CORNER))
        makeHandle("SW", -1, 1, Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.fromOffset(BOTTOM_CORNER, BOTTOM_CORNER))
        makeHandle("SE", 1, 1, Vector2.new(1, 1), UDim2.fromScale(1, 1), UDim2.fromOffset(BOTTOM_CORNER, BOTTOM_CORNER))

        self_win:_connect(UserInputService.InputChanged, function(input)
            local a = active
            if not a then
                return
            end
            local isMouse = a.input.UserInputType == Enum.UserInputType.MouseButton1
                and input.UserInputType == Enum.UserInputType.MouseMovement
            if not isMouse and input ~= a.input then
                return
            end

            local view = screenGui.AbsoluteSize
            local delta = input.Position - a.start
            local w = math.clamp(a.w + a.dx * delta.X, MIN_W, math.max(MIN_W, view.X))
            local h = math.clamp(a.h + a.dy * delta.Y, MIN_H, math.max(MIN_H, view.Y))

            local x = a.pos.X.Offset + (a.dx < 0 and (a.w - w) or 0)
            local y = a.pos.Y.Offset + (a.dy < 0 and (a.h - h) or 0)

            local goalSize = UDim2.fromOffset(w, h)
            Tween(main, RESIZE, {
                Size = goalSize,
                Position = UDim2.new(a.pos.X.Scale, x, a.pos.Y.Scale, y),
            })
            self_win._restoreSize = goalSize
        end)

        self_win:_connect(UserInputService.InputEnded, function(input)
            local a = active
            if not a then
                return
            end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input == a.input then
                active = nil
                a.handle.pressed = false
                for _, other in ipairs(handles) do
                    other.render()
                end
                task.delay(0.2, function()
                    if self_win._unloaded then
                        return
                    end
                    self_win:_clampToScreen(true)
                    self_win:_saveLayout()
                end)
            end
        end)
    end

    navScroller.InputBegan:Connect(function(input)
        self_win:_beginDockDrag(input)
    end)

    local DOCK_DRAG_THRESHOLD = 18 -- px the pointer must travel before a dock drag can start
    local DOCK_LEAVE_MARGIN = 10   -- px outside the tab bar
    local DOCK_STICKINESS = 28     -- another edge must be this much closer to win

    local function setDockPreview(visible: boolean)
        Tween(dockPreview, MEDIUM, { BackgroundTransparency = visible and 0.9 or 1 })
        Tween(dockStroke, MEDIUM, { Transparency = visible and 0.35 or 1 })
    end

    self_win:_connect(UserInputService.InputChanged, function(input)
        local dock = self_win._dock
        if not dock then
            return
        end

        local isMouse = dock.input.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement
        local isTouch = input == dock.input
        if not isMouse and not isTouch then
            return
        end

        local pos = PointerPosition(input)

        if not dock.active then
            if (pos - dock.start).Magnitude < DOCK_DRAG_THRESHOLD then
                return
            end

            local p, s, m = navScroller.AbsolutePosition, navScroller.AbsoluteSize, DOCK_LEAVE_MARGIN
            local outside = pos.X < p.X - m
                or pos.X > p.X + s.X + m
                or pos.Y < p.Y - m
                or pos.Y > p.Y + s.Y + m
            if not outside then
                return
            end

            dock.active = true
            dock.collapsed = self_win._navCollapsed == true
            local current = self_win:_navGeometry(self_win._navSide)
            dockPreview.Position = current.navPos
            dockPreview.Size = current.navSize
            dockPreview.Visible = true
            setDockPreview(true)
        end

        local bp, bs = body.AbsolutePosition, body.AbsoluteSize
        local distances = {
            Left = pos.X - bp.X,
            Right = bp.X + bs.X - pos.X,
            Top = pos.Y - bp.Y,
            Bottom = bp.Y + bs.Y - pos.Y,
        }

        local side = dock.side
        local best = distances[side] - DOCK_STICKINESS
        for name, distance in pairs(distances) do
            if distance < best then
                side, best = name, distance
            end
        end

        if side ~= dock.side then
            dock.side = side
            self_win._navCollapsed = dock.collapsed
            self_win:SetNavPosition(side, MEDIUM, true)
            local target = self_win:_navGeometry(side)
            Tween(dockPreview, MEDIUM, { Position = target.navPos, Size = target.navSize })
        end
    end)

    self_win:_connect(UserInputService.InputEnded, function(input)
        local dock = self_win._dock
        if not dock then
            return
        end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input ~= dock.input then
            return
        end

        self_win._dock = nil

        if dock.active then
            setDockPreview(false)
            task.delay(0.2, function()
                if not self_win._dock then
                    dockPreview.Visible = false
                end
            end)
            self_win:_saveLayout()
        end
    end)

    settingsBtn.MouseButton1Click:Connect(function()
        if self_win._settingsOpen then
            if self_win._activeTab then
                self_win:SelectTab(self_win._activeTab)
            end
        else
            self_win:OpenSettings()
        end
    end)

    local settingsTab = setmetatable({}, Tab)
    settingsTab._window = self_win
    settingsTab._categories = {}
    settingsTab._hovered = false
    settingsTab.Root = settingsPage
    settingsTab.Section1, settingsTab.Section2 = BuildSections(self_win, settingsPage)
    self_win._settingsTab = settingsTab

    local startSide = "Top"
    if saved and type(saved.nav) == "string" and NavLayouts[saved.nav] then
        startSide = saved.nav
    elseif config.NavPosition and NavLayouts[config.NavPosition] then
        startSide = config.NavPosition
    end
    if saved then
        if type(saved.navw) == "number" then
            self_win._navWidth = math.clamp(saved.navw, SIDE_W_LO, SIDE_W_HI)
        end
        if saved.navc == true and not NavLayouts[startSide].horizontal then
            self_win._navCollapsed = true
        end
    end
    self_win:SetNavPosition(startSide, false)

    if config.Intro == false then
        task.defer(function()
            self_win:_clampToScreen(false)
            self_win:Show()
        end)
    else
        self_win:_playIntro(config)
    end

    local themeCat = settingsTab:AddCategory({ Title = "Interface", Icon = "palette", Side = "Left" })

    self_win._accentPicker = themeCat:AddColorPicker({
        Title = "Accent Color",
        Description = "Changes highlight color",
        Default = self_win._theme.Accent,
        Callback = function(color)
            self_win:SetAccent(color)
        end,
    })

    self_win._presetDropdown = themeCat:AddDropdown({
        Title = "Theme Preset",
        Description = "Switch base theme",
        Values = { "Default", "Dark", "Light", "Midnight", "Amoled", "Ocean", "Rose", "Nord", "Mocha", "Tokyo", "Gruvbox", "Custom" },
        Default = bootPreset,
        Searchable = false,
        Callback = function(preset)
            if preset and preset ~= "Custom" then
                self_win:SetThemePreset(preset)
            end
        end,
    })

    self_win._navSideDropdown = themeCat:AddDropdown({
        Title = "Tab Bar Position",
        Description = "Or drag the tab bar to an edge",
        Values = { "Top", "Bottom", "Left", "Right" },
        Default = startSide,
        Searchable = false,
        Callback = function(side)
            if side then
                self_win:SetNavPosition(side)
            end
        end,
    })

    self_win._navCollapseToggle = themeCat:AddToggle({
        Title = "Compact Sidebar",
        Description = "Icons only (tab bar on left/right)",
        Default = self_win._navCollapsed == true,
        Callback = function(value)
            self_win:SetNavCollapsed(value)
        end,
    })

    self_win._opacitySlider = themeCat:AddSlider({
        Title = "Window Opacity",
        Description = "Background opacity",
        Min = 20,
        Max = 100,
        Default = 97,
        Suffix = "%",
        Callback = function(v)
            main.BackgroundTransparency = 1 - v / 100
        end,
    })

    self_win._opacitySlider:Set(bootOpacity, true)

    self_win._effectDropdown = themeCat:AddDropdown({
        Title = "Background Effect",
        Description = "Animated backdrop behind the content",
        Values = EFFECT_NAMES,
        Default = self_win._effectName,
        Searchable = false,
        Callback = function(name)
            if name then
                self_win:SetBackgroundEffect(name)
            end
        end,
    })

    self_win._effectSlider = themeCat:AddSlider({
        Title = "Effect Density",
        Description = "How many particles are drawn",
        Min = 8,
        Max = 80,
        Default = self_win._effectDensity,
        Callback = function(v)
            self_win:SetEffectDensity(v)
        end,
    })

    local behaviorCat = settingsTab:AddCategory({ Title = "Behavior", Icon = "settings", Side = "Right" })

    self_win._toggleKeybind = behaviorCat:AddKeybind({
        Title = "Toggle UI",
        Description = "Show/hide the window",
        Default = Enum.KeyCode.RightShift,
        Callback = function()
            self_win:ToggleVisibility()
        end,
    })

    behaviorCat:AddToggle({
        Title = "Keybind List",
        Description = "Show active keybinds on screen",
        Default = false,
        Callback = function(v)
            self_win:SetKeybindListVisible(v)
        end,
    })

    behaviorCat:AddToggle({
        Title = "Keep Inside Window",
        Description = "Stops the UI from being dragged off screen",
        Default = self_win._keepInside == true,
        Callback = function(v)
            self_win._keepInside = v
            if v then
                self_win:_clampToScreen(true)
            end
            self_win._savePrefs()
        end,
    })

    behaviorCat:AddButton({
        Title = "Reset Layout",
        Description = "Default size, position and tab bar",
        Icon = "rotate-ccw",
        Callback = function()
            if self_win._minimized or self_win._maxAnimating then
                return
            end
            if self_win._maximized then
                self_win._maximized = false
                self_win._preMax = nil
                self_win._syncMaximize()
            end
            Tween(main, MEDIUM, {
                Size = UDim2.fromOffset(baseX, baseY),
                Position = UDim2.new(0.5, -(baseX / 2), 0.5, -(baseY / 2)),
            })
            self_win._restoreSize = UDim2.fromOffset(baseX, baseY)
            self_win:SetNavPosition("Top")
            task.delay(0.4, function()
                self_win:_saveLayout()
            end)
        end,
    })

    behaviorCat:AddButton({
        Title = "Unload",
        Description = "Removes the UI completely",
        Icon = "trash-2",
        Confirm = true,
        Callback = function()
            self_win:UnloadGui()
        end,
    })

    local configCat = settingsTab:AddCategory({ Title = "Configs", Icon = "save", Side = "Right" })
    local configMeta = self_win:_readMeta()
    self_win._configTheme = configMeta.configTheme ~= false

    local configStatus = configCat:AddParagraph({ Title = "Status", Content = "" })
    local configNameInput
    local configDropdown
    local autoloadDropdown
    local lastConfigNames = nil

    local function resolveConfigName(): string
        local typed = sanitizeName(configNameInput:Get())
        if typed ~= "" then
            return typed
        end
        local picked = configDropdown:Get()
        if type(picked) == "string" and picked ~= "" then
            return picked
        end
        return self_win._activeConfig or ""
    end

    local function refreshConfigUi(force: boolean?)
        if self_win._unloaded then
            return
        end

        local names = self_win:GetConfigs()
        local signature = table.concat(names, "|")
        if force or signature ~= lastConfigNames then
            lastConfigNames = signature
            configDropdown:SetValues(names)
            autoloadDropdown:SetValues(names)
        end

        local active = self_win._activeConfig
        local autoloads = self_win:GetAutoloads()
        autoloadDropdown:Set(autoloads, true)

        local typed = sanitizeName(configNameInput:Get())
        if typed ~= "" and table.find(names, typed) then
            configDropdown:Set(typed, true)
        elseif typed == "" and active and table.find(names, active) then
            configDropdown:Set(active, true)
            configNameInput:Set(active, true)
        else
            configDropdown:Set(nil, true)
        end

        configStatus:SetContent(string.format(
            "Active: %s\nAutoload: %s\nAuto save: %s",
            active or "none",
            #autoloads > 0 and table.concat(autoloads, ", ") or "none",
            self_win._autoSave and "on" or "off"
        ))
    end

    configNameInput = configCat:AddInput({
        Title = "Config Name",
        Description = "Type a new name or pick a saved one",
        Placeholder = "my-config",
        Callback = function(text)
            local clean = sanitizeName(text)
            if clean ~= text then
                configNameInput:Set(clean, true)
            end
            refreshConfigUi()
        end,
    })

    configDropdown = configCat:AddDropdown({
        Title = "Saved Configs",
        Description = "Pick one to work on",
        Values = self_win:GetConfigs(),
        Searchable = false,
        Callback = function(name)
            if name then
                configNameInput:Set(name, true)
            end
        end,
    })

    configCat:AddButton({
        Title = "Save",
        Description = "Writes every flagged value",
        Icon = "save",
        Callback = function()
            local name = resolveConfigName()
            if name ~= "" and name ~= self_win._activeConfig and table.find(self_win:GetConfigs(), name) then
                self_win:Dialog({
                    Title = "Overwrite config?",
                    Content = '"' .. name .. '" already exists and will be replaced.',
                    Buttons = {
                        { Title = "Cancel" },
                        {
                            Title = "Overwrite",
                            Primary = true,
                            Callback = function()
                                self_win:SaveConfig(name)
                            end,
                        },
                    },
                })
                return
            end
            self_win:SaveConfig(name)
        end,
    })

    configCat:AddButton({
        Title = "Load",
        Description = "Applies the chosen config",
        Icon = "folder-open",
        Callback = function()
            self_win:LoadConfig(resolveConfigName())
        end,
    })

    configCat:AddButton({
        Title = "Delete",
        Description = "Removes the chosen config",
        Icon = "trash-2",
        Callback = function()
            local name = resolveConfigName()
            if name == "" then
                self_win:Notify({ Title = "Config", Content = "Enter a config name first.", Type = "Warning", Duration = 4 })
                return
            end
            self_win:Dialog({
                Title = "Delete config?",
                Content = '"' .. name .. '" will be removed permanently.',
                Buttons = {
                    { Title = "Cancel" },
                    {
                        Title = "Delete",
                        Primary = true,
                        Color = Color3.fromRGB(235, 87, 87),
                        Callback = function()
                            if self_win:DeleteConfig(name) then
                                if sanitizeName(configNameInput:Get()) == name then
                                    configNameInput:Set("", true)
                                end
                                refreshConfigUi(true)
                            end
                        end,
                    },
                },
            })
        end,
    })

    configCat:AddSeparator({ Text = "Automation" })

    autoloadDropdown = configCat:AddDropdown({
        Title = "Autoload",
        Description = "Loaded in order on startup",
        Values = self_win:GetConfigs(),
        Multi = true,
        Searchable = false,
        Tooltip = "Pick one or more. Later ones override earlier ones.",
        Callback = function(list)
            self_win:SetAutoload(list)
        end,
    })

    configCat:AddToggle({
        Title = "Auto Save",
        Description = "Keeps the active config up to date",
        Default = configMeta.autosave == true,
        Callback = function(enabled)
            self_win:SetAutoSave(enabled)
            self_win:_writeMeta({ autosave = enabled })
            refreshConfigUi()
        end,
    })
    if configMeta.autosave == true then
        self_win:SetAutoSave(true)
    end

    configCat:AddToggle({
        Title = "Include Interface",
        Description = "Theme, effect and opacity travel with configs",
        Default = self_win._configTheme,
        Callback = function(enabled)
            self_win._configTheme = enabled
            self_win:_writeMeta({ configTheme = enabled })
        end,
    })

    configCat:AddButton({
        Title = "Reset To Defaults",
        Description = "Restores every flagged value",
        Icon = "rotate-ccw",
        Confirm = true,
        Callback = function()
            self_win:ResetConfig()
        end,
    })

    configCat:AddButton({
        Title = "Refresh List",
        Description = "Re-scan saved configs",
        Icon = "refresh-cw",
        Callback = function()
            refreshConfigUi(true)
        end,
    })

    configCat:AddSeparator({ Text = "Share" })

    local jsonInput = configCat:AddInput({
        Title = "JSON Data",
        Description = "Paste config JSON here",
        Placeholder = "{...}",
    })

    configCat:AddButton({
        Title = "Import JSON",
        Description = "Applies the pasted config",
        Icon = "download",
        Callback = function()
            self_win:ImportConfig(jsonInput:Get())
        end,
    })

    configCat:AddButton({
        Title = "Export JSON",
        Description = "Copies the current config",
        Icon = "upload",
        Callback = function()
            local json = self_win:ExportConfig(self_win._activeConfig)
            if typeof(setclipboard) == "function" then
                setclipboard(json)
                self_win:Notify({ Title = "Config", Content = "Copied to clipboard.", Type = "Success", Duration = 3 })
            else
                jsonInput:Set(json, true)
                self_win:Notify({ Title = "Config", Content = "No clipboard access, JSON was put into the input box.", Type = "Warning", Duration = 4 })
            end
        end,
    })

    self_win._onConfigChanged = function()
        refreshConfigUi()
    end
    refreshConfigUi(true)

    local customThemeCat = settingsTab:AddCategory({ Title = "Custom Theme", Icon = "brush", Side = "Left" })
    self_win._themePickers = {}
    for _, item in ipairs({
        { "WindowBackground", "Window Background" },
        { "CategoryBackground", "Category Background" },
        { "GradientBottom", "Popup Background" },
        { "PrimaryText", "Primary Text" },
        { "SecondaryText", "Secondary Text" },
    }) do
        local key = item[1]
        self_win._themePickers[key] = customThemeCat:AddColorPicker({
            Title = item[2],
            Default = self_win._theme[key],
            Callback = function(color)
                self_win:SetThemeColor(key, color)
            end,
        })
    end
    self_win._holderSlider = customThemeCat:AddSlider({
        Title = "Holder Opacity",
        Description = "Component background visibility",
        Min = 0,
        Max = 100,
        Default = math.floor((1 - self_win._theme.HolderTransparency) * 100 + 0.5),
        Suffix = "%",
        Callback = function(v)
            self_win._theme.HolderTransparency = 1 - (v / 100)
            self_win:_queueTheme()
            if self_win._presetDropdown and self_win._presetDropdown:Get() ~= "Custom" then
                self_win._presetDropdown:Set("Custom", true)
            end
        end,
    })

    customThemeCat:AddSeparator({ Text = "Share" })

    local themeJsonInput = customThemeCat:AddInput({
        Title = "Theme JSON",
        Description = "Paste a theme here",
        Placeholder = "{...}",
    })
    customThemeCat:AddButton({
        Title = "Import Theme",
        Icon = "download",
        Callback = function()
            self_win:ImportTheme(themeJsonInput:Get())
        end,
    })
    customThemeCat:AddButton({
        Title = "Export Theme",
        Description = "Copies current theme to clipboard",
        Icon = "upload",
        Callback = function()
            local json = self_win:ExportTheme()
            if typeof(setclipboard) == "function" then
                setclipboard(json)
                self_win:Notify({ Title = "Theme", Content = "Copied to clipboard.", Duration = 3 })
            else
                themeJsonInput:Set(json, true)
                self_win:Notify({ Title = "Theme", Content = "No clipboard access, JSON put into the input box.", Duration = 4 })
            end
        end,
    })

    self_win.GetSettingsTab = function()
        return settingsTab
    end

    self_win._layoutReady = true

    return self_win
end

return Nexo
