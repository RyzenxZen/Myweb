-- RYZEN GLASS HUB V2 | Responsive Glass UI for Delta | Made by Ryzen
if not game:IsLoaded() then game.Loaded:Wait() end
print("RYZEN GLASS HUB V2 LOADING...")

----------------------------------------------------------------
-- CONFIG (yaha edit karo)
----------------------------------------------------------------
local CFG = {
    Name            = "RYZEN HUB",
    Credit          = "Made by Ryzen",
    Discord         = "https://discord.gg/YOURLINK",
    AnnounceOnLoad  = true,   -- execute karte hi 1 baar server chat me message jayega
    LoadMessage     = "🔥 RYZEN HUB LOADED // Made by Ryzen",

    -- ==========================================================
    -- >>>>>>>>>>  YAHA CHANGE KARO: MESSAGE COOLDOWN  <<<<<<<<<<
    SendCooldown    = 4,      -- abhi 4 SEC. Baad me 3 ya 2 karna ho to sirf ye number badlo
    -- ==========================================================
}

----------------------------------------------------------------
-- SERVICES
----------------------------------------------------------------
local Players   = game:GetService("Players")
local TS        = game:GetService("TweenService")
local UIS       = game:GetService("UserInputService")
local RS        = game:GetService("RunService")
local Lighting  = game:GetService("Lighting")
local Stats     = game:GetService("Stats")
local LP        = Players.LocalPlayer

local TXT  = Color3.fromRGB(245, 247, 255)
local SUB  = Color3.fromRGB(160, 170, 198)
local GOOD = Color3.fromRGB(70, 255, 150)
local BAD  = Color3.fromRGB(255, 85, 105)
local T    = {a = Color3.fromRGB(150, 110, 255), b = Color3.fromRGB(0, 210, 255)}

local THEMES = {
    {"Violet",  Color3.fromRGB(150, 110, 255), Color3.fromRGB(0, 210, 255)},
    {"Ocean",   Color3.fromRGB(0, 170, 255),   Color3.fromRGB(0, 255, 200)},
    {"Rose",    Color3.fromRGB(255, 90, 150),  Color3.fromRGB(255, 170, 90)},
    {"Emerald", Color3.fromRGB(40, 220, 130),  Color3.fromRGB(190, 255, 90)},
    {"Crimson", Color3.fromRGB(255, 60, 80),   Color3.fromRGB(255, 140, 60)},
}

----------------------------------------------------------------
-- HELPERS
----------------------------------------------------------------
local conns = {}
local function track(c) table.insert(conns, c) return c end

local function N(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do pcall(function() o[k] = v end) end
    if parent then o.Parent = parent end
    return o
end

local function tween(o, t, props, style, dir)
    local tw = TS:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local themeFns = {}
local function onTheme(fn) table.insert(themeFns, fn) pcall(fn) end
local function setTheme(a, b)
    T.a, T.b = a, b
    for _, f in ipairs(themeFns) do pcall(f) end
end

local function glass(frame, radius, baseT, strokeT)
    frame.BackgroundTransparency = baseT
    N("UICorner", {CornerRadius = UDim.new(0, radius)}, frame)
    N("UIStroke", {Thickness = 1.2, Color = Color3.new(1, 1, 1), Transparency = strokeT,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, frame)
    N("UIGradient", {
        Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(185, 190, 225)),
        Rotation = 60,
        Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.2)}),
    }, frame)
end

local function makeDraggable(handle, target)
    local state = {moved = false}
    local dragging, startPos, startUI
    track(handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            state.moved = false
            startPos = i.Position
            startUI = target.Position
            local c
            c = i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    c:Disconnect()
                end
            end)
        end
    end))
    track(UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startPos
            if d.Magnitude > 6 then state.moved = true end
            target.Position = UDim2.new(startUI.X.Scale, startUI.X.Offset + d.X, startUI.Y.Scale, startUI.Y.Offset + d.Y)
        end
    end))
    return state
end

----------------------------------------------------------------
-- ROOT GUI
----------------------------------------------------------------
local GUI_NAME = "RyzenGlassHubV2"
local function getRoot()
    local ok, res = pcall(function() return gethui and gethui() end)
    if ok and res then return res end
    ok, res = pcall(function() return game:GetService("CoreGui") end)
    if ok and res then return res end
    return LP:WaitForChild("PlayerGui")
end
local ROOT = getRoot()
for _, p in ipairs({ROOT, LP:FindFirstChild("PlayerGui")}) do
    if p and p:FindFirstChild(GUI_NAME) then p[GUI_NAME]:Destroy() end
end

local SG = N("ScreenGui", {Name = GUI_NAME, ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999}, ROOT)

----------------------------------------------------------------
-- TOASTS
----------------------------------------------------------------
local ToastHolder = N("Frame", {Size = UDim2.fromOffset(250, 320), AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -14, 1, -14), BackgroundTransparency = 1, ZIndex = 50}, SG)
N("UIListLayout", {Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom,
    HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder}, ToastHolder)
local ToastScale = N("UIScale", {Scale = 1}, ToastHolder)

local function notify(title, text, color)
    local t = N("CanvasGroup", {Size = UDim2.fromOffset(240, 50), BackgroundTransparency = 1, GroupTransparency = 1}, ToastHolder)
    N("UICorner", {CornerRadius = UDim.new(0, 10)}, t)
    local bg = N("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(20, 18, 38)}, t)
    glass(bg, 10, 0.12, 0.7)
    N("Frame", {Size = UDim2.new(0, 3, 1, -16), Position = UDim2.new(0, 8, 0, 8), BorderSizePixel = 0,
        BackgroundColor3 = color or T.a}, t)
    N("TextLabel", {Size = UDim2.new(1, -30, 0, 18), Position = UDim2.new(0, 20, 0, 7), BackgroundTransparency = 1,
        Text = title, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = TXT, TextXAlignment = Enum.TextXAlignment.Left}, t)
    N("TextLabel", {Size = UDim2.new(1, -30, 0, 16), Position = UDim2.new(0, 20, 0, 25), BackgroundTransparency = 1,
        Text = text, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = SUB, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd}, t)
    tween(t, 0.25, {GroupTransparency = 0})
    task.delay(2.6, function()
        if t and t.Parent then
            tween(t, 0.3, {GroupTransparency = 1})
            task.wait(0.32)
            t:Destroy()
        end
    end)
end
----------------------------------------------------------------
-- WINDOW (CanvasGroup = smooth fade of everything)
----------------------------------------------------------------
local WIN_W, WIN_H = 580, 350
local ORB = 56

local W = N("CanvasGroup", {Name = "Window", Size = UDim2.fromOffset(WIN_W, WIN_H), AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, GroupTransparency = 1}, SG)
N("UICorner", {CornerRadius = UDim.new(0, 16)}, W)
local AutoScale = N("UIScale", {Scale = 1}, W)

local Bg = N("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(18, 16, 34)}, W)
glass(Bg, 16, 0.2, 0.66)

local Glow = N("Frame", {Size = UDim2.new(1, 0, 0, 2), BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 5}, W)
local GlowGrad = N("UIGradient", {Color = ColorSequence.new(T.a, T.b)}, Glow)

-- Header
local Header = N("Frame", {Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 0.93, BorderSizePixel = 0}, W)
N("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 0.82, BorderSizePixel = 0}, Header)

local Title = N("TextLabel", {Size = UDim2.new(0, 280, 0, 22), Position = UDim2.new(0, 18, 0, 6), BackgroundTransparency = 1,
    Text = "✦ " .. CFG.Name, Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Color3.new(1, 1, 1),
    TextXAlignment = Enum.TextXAlignment.Left}, Header)
local TitleGrad = N("UIGradient", {Color = ColorSequence.new(T.a, T.b)}, Title)
N("TextLabel", {Size = UDim2.new(0, 280, 0, 14), Position = UDim2.new(0, 18, 0, 28), BackgroundTransparency = 1,
    Text = "glass edition  •  " .. CFG.Credit, Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = SUB,
    TextXAlignment = Enum.TextXAlignment.Left}, Header)

local function headBtn(txt, x, getColor)
    local b = N("TextButton", {Size = UDim2.fromOffset(32, 28), Position = UDim2.new(1, x, 0, 10), BackgroundTransparency = 0.78,
        Text = txt, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = TXT, AutoButtonColor = false}, Header)
    N("UICorner", {CornerRadius = UDim.new(0, 9)}, b)
    onTheme(function() b.BackgroundColor3 = getColor() end)
    track(b.MouseEnter:Connect(function() tween(b, 0.15, {BackgroundTransparency = 0.45}) end))
    track(b.MouseLeave:Connect(function() tween(b, 0.15, {BackgroundTransparency = 0.78}) end))
    return b
end
local MinBtn   = headBtn("–", -80, function() return T.a end)
local CloseBtn = headBtn("✕", -42, function() return BAD end)
makeDraggable(Header, W)

-- Footer
local Footer = N("Frame", {Size = UDim2.new(1, 0, 0, 26), Position = UDim2.new(0, 0, 1, -26),
    BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.95, BorderSizePixel = 0}, W)
local StatusText = N("TextLabel", {Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.new(0, 16, 0, 0), BackgroundTransparency = 1,
    Text = "● READY", Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = T.b, TextXAlignment = Enum.TextXAlignment.Left}, Footer)
N("TextLabel", {Size = UDim2.new(0.4, -16, 1, 0), Position = UDim2.new(0.6, 0, 0, 0), BackgroundTransparency = 1,
    Text = CFG.Credit, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = SUB, TextXAlignment = Enum.TextXAlignment.Right}, Footer)
local statusColor = nil
local function setStatus(t, c)
    StatusText.Text = "● " .. t
    statusColor = c
    StatusText.TextColor3 = c or T.b
end

-- Body / Sidebar / Pages
local Body = N("Frame", {Size = UDim2.new(1, 0, 1, -74), Position = UDim2.new(0, 0, 0, 48), BackgroundTransparency = 1}, W)

local Sidebar = N("Frame", {Size = UDim2.new(0, 142, 1, -20), Position = UDim2.new(0, 10, 0, 10), BackgroundColor3 = Color3.new(1, 1, 1)}, Body)
glass(Sidebar, 12, 0.92, 0.86)

local TabList = N("Frame", {Size = UDim2.new(1, 0, 1, -62), BackgroundTransparency = 1}, Sidebar)
N("UIListLayout", {Padding = UDim.new(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Center}, TabList)
N("UIPadding", {PaddingTop = UDim.new(0, 8)}, TabList)

-- profile card
local Profile = N("Frame", {Size = UDim2.new(1, -12, 0, 48), Position = UDim2.new(0, 6, 1, -54), BackgroundColor3 = Color3.new(1, 1, 1)}, Sidebar)
glass(Profile, 10, 0.88, 0.85)
local Avatar = N("ImageLabel", {Size = UDim2.fromOffset(32, 32), Position = UDim2.new(0, 8, 0.5, -16),
    BackgroundColor3 = Color3.fromRGB(40, 38, 64), Image = ""}, Profile)
N("UICorner", {CornerRadius = UDim.new(1, 0)}, Avatar)
N("TextLabel", {Size = UDim2.new(1, -52, 0, 16), Position = UDim2.new(0, 46, 0, 8), BackgroundTransparency = 1,
    Text = LP.DisplayName, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = TXT,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, Profile)
N("TextLabel", {Size = UDim2.new(1, -52, 0, 14), Position = UDim2.new(0, 46, 0, 24), BackgroundTransparency = 1,
    Text = "@" .. LP.Name, Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = SUB,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, Profile)
task.spawn(function()
    pcall(function()
        Avatar.Image = Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
    end)
end)

local PageHolder = N("Frame", {Size = UDim2.new(1, -172, 1, -20), Position = UDim2.new(0, 162, 0, 10), BackgroundTransparency = 1}, Body)

local pages, tabs, activeTab = {}, {}, nil

local function refreshTabs()
    for n, t in pairs(tabs) do
        local on = (n == activeTab)
        t.btn.BackgroundColor3 = T.a
        t.bar.BackgroundColor3 = T.b
        tween(t.btn, 0.2, {BackgroundTransparency = on and 0.72 or 1, TextColor3 = on and TXT or SUB})
        tween(t.bar, 0.2, {BackgroundTransparency = on and 0 or 1})
    end
end

local function selectTab(name)
    if activeTab == name then return end
    activeTab = name
    for n, g in pairs(pages) do
        if n ~= name then g.Visible = false end
    end
    local g = pages[name]
    g.Position = UDim2.new(0, 0, 0, 12)
    g.GroupTransparency = 1
    g.Visible = true
    tween(g, 0.3, {Position = UDim2.new(0, 0, 0, 0), GroupTransparency = 0}, Enum.EasingStyle.Quint)
    refreshTabs()
end

local function newPage(name, icon)
    local group = N("CanvasGroup", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false}, PageHolder)
    local sc = N("ScrollingFrame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, group)
    N("UIListLayout", {Padding = UDim.new(0, 8)}, sc)
    N("UIPadding", {PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6)}, sc)
    onTheme(function() sc.ScrollBarImageColor3 = T.a end)
    pages[name] = group

    local b = N("TextButton", {Size = UDim2.new(1, -14, 0, 34), BackgroundTransparency = 1, Text = icon .. "   " .. name,
        Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = SUB, AutoButtonColor = false}, TabList)
    N("UICorner", {CornerRadius = UDim.new(0, 9)}, b)
    local bar = N("Frame", {Size = UDim2.new(0, 3, 0, 18), Position = UDim2.new(0, 0, 0.5, -9), BackgroundTransparency = 1,
        BorderSizePixel = 0}, b)
    N("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)
    track(b.MouseButton1Click:Connect(function() selectTab(name) end))
    tabs[name] = {btn = b, bar = bar}
    return sc
end
----------------------------------------------------------------
-- COMPONENTS
----------------------------------------------------------------
local function section(parent, text)
    N("TextLabel", {Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = string.upper(text),
        Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = SUB, TextXAlignment = Enum.TextXAlignment.Left}, parent)
end

local function card(parent, h)
    local f = N("Frame", {Size = UDim2.new(1, 0, 0, h or 38), BackgroundColor3 = Color3.new(1, 1, 1)}, parent)
    glass(f, 10, 0.9, 0.82)
    return f
end

local function toggle(parent, text, default, cb)
    local f = card(parent, 40)
    N("TextLabel", {Size = UDim2.new(1, -72, 1, 0), Position = UDim2.new(0, 14, 0, 0), BackgroundTransparency = 1, Text = text,
        Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = TXT, TextXAlignment = Enum.TextXAlignment.Left}, f)
    local pill = N("TextButton", {Size = UDim2.fromOffset(42, 22), Position = UDim2.new(1, -56, 0.5, -11),
        BackgroundColor3 = Color3.fromRGB(90, 90, 122), Text = "", AutoButtonColor = false}, f)
    N("UICorner", {CornerRadius = UDim.new(1, 0)}, pill)
    local knob = N("Frame", {Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, 2, 0.5, -9), BackgroundColor3 = Color3.new(1, 1, 1)}, pill)
    N("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)
    local state = false
    local function paint()
        tween(pill, 0.2, {BackgroundColor3 = state and T.a or Color3.fromRGB(90, 90, 122)})
        tween(knob, 0.2, {Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)}, Enum.EasingStyle.Back)
    end
    local function set(v)
        state = v
        paint()
        task.spawn(cb, v)
    end
    track(pill.MouseButton1Click:Connect(function() set(not state) end))
    onTheme(function() if state then pill.BackgroundColor3 = T.a end end)
    if default then state = true paint() task.spawn(cb, true) end
    return set
end

local function button(parent, text, color, cb)
    local b = N("TextButton", {Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 0.5, Text = text,
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false}, parent)
    N("UICorner", {CornerRadius = UDim.new(0, 10)}, b)
    N("UIStroke", {Thickness = 1, Color = Color3.new(1, 1, 1), Transparency = 0.78}, b)
    onTheme(function() b.BackgroundColor3 = color or T.a end)
    track(b.MouseEnter:Connect(function() tween(b, 0.15, {BackgroundTransparency = 0.25}) end))
    track(b.MouseLeave:Connect(function() tween(b, 0.15, {BackgroundTransparency = 0.5}) end))
    track(b.MouseButton1Down:Connect(function() tween(b, 0.08, {Size = UDim2.new(1, -6, 0, 36)}) end))
    track(b.MouseButton1Up:Connect(function() tween(b, 0.12, {Size = UDim2.new(1, 0, 0, 38)}) end))
    track(b.MouseButton1Click:Connect(function() task.spawn(cb, b) end))
    return b
end

local function slider(parent, text, min, max, default, step, cb)
    local f = card(parent, 56)
    N("TextLabel", {Size = UDim2.new(1, -90, 0, 20), Position = UDim2.new(0, 14, 0, 6), BackgroundTransparency = 1, Text = text,
        Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = TXT, TextXAlignment = Enum.TextXAlignment.Left}, f)
    local vl = N("TextLabel", {Size = UDim2.fromOffset(70, 20), Position = UDim2.new(1, -84, 0, 6), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.b, TextXAlignment = Enum.TextXAlignment.Right}, f)
    local hit = N("TextButton", {Size = UDim2.new(1, -28, 0, 28), Position = UDim2.new(0, 14, 0, 26), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false}, f)
    local trk = N("Frame", {Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 0.5, -3), BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.5}, hit)
    N("UICorner", {CornerRadius = UDim.new(1, 0)}, trk)
    local fill = N("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1)}, trk)
    N("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
    local fg = N("UIGradient", {Color = ColorSequence.new(T.a, T.b)}, fill)
    local knob = N("Frame", {Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = Color3.new(1, 1, 1)}, trk)
    N("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)
    N("UIStroke", {Thickness = 2, Color = T.a, Transparency = 0.2}, knob)
    onTheme(function()
        fg.Color = ColorSequence.new(T.a, T.b)
        vl.TextColor3 = T.b
        local st = knob:FindFirstChildOfClass("UIStroke")
        if st then st.Color = T.a end
    end)

    local val = default
    local function render(v)
        local a = (v - min) / (max - min)
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, 0, 0.5, 0)
        vl.Text = tostring(v)
    end
    local function setVal(v, silent)
        v = math.clamp(v, min, max)
        v = math.floor(v / step + 0.5) * step
        v = tonumber(string.format("%.3f", v))
        val = v
        render(v)
        if not silent then task.spawn(cb, v) end
    end
    local dragging = false
    local function fromX(x)
        local a = math.clamp((x - trk.AbsolutePosition.X) / math.max(trk.AbsoluteSize.X, 1), 0, 1)
        setVal(min + (max - min) * a)
    end
    track(hit.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            pcall(function() parent.ScrollingEnabled = false end)
            fromX(i.Position.X)
            local c
            c = i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    pcall(function() parent.ScrollingEnabled = true end)
                    c:Disconnect()
                end
            end)
        end
    end))
    track(UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            fromX(i.Position.X)
        end
    end))
    setVal(default, true)
    return {set = setVal, get = function() return val end}
end
----------------------------------------------------------------
-- PAGE: HOME
----------------------------------------------------------------
local PHome = newPage("Home", "⌂")

-- live stats card
local stats = card(PHome, 66)
local function statTile(i, label)
    local x = (i - 1) / 3
    N("TextLabel", {Size = UDim2.new(1 / 3, 0, 0, 14), Position = UDim2.new(x, 0, 0, 10), BackgroundTransparency = 1, Text = label,
        Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = SUB}, stats)
    local v = N("TextLabel", {Size = UDim2.new(1 / 3, 0, 0, 28), Position = UDim2.new(x, 0, 0, 26), BackgroundTransparency = 1, Text = "--",
        Font = Enum.Font.GothamBold, TextSize = 19, TextColor3 = T.b}, stats)
    onTheme(function() v.TextColor3 = T.b end)
    return v
end
local fpsL, pingL, plrL = statTile(1, "FPS"), statTile(2, "PING (ms)"), statTile(3, "PLAYERS")

do
    local frames, acc = 0, 0
    track(RS.RenderStepped:Connect(function(dt)
        frames = frames + 1
        acc = acc + dt
        if acc >= 0.5 then
            fpsL.Text = tostring(math.floor(frames / acc + 0.5))
            frames, acc = 0, 0
            local ok, p = pcall(function() return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
            pingL.Text = ok and tostring(p) or "--"
            plrL.Text = #Players:GetPlayers() .. "/" .. Players.MaxPlayers
        end
    end))
end

section(PHome, "Utilities")
local afkConn
toggle(PHome, "Anti-AFK", true, function(on)
    if afkConn then afkConn:Disconnect() afkConn = nil end
    if on then
        afkConn = LP.Idled:Connect(function()
            pcall(function()
                local VU = game:GetService("VirtualUser")
                VU:CaptureController()
                VU:ClickButton2(Vector2.new())
            end)
        end)
    end
    setStatus(on and "ANTI-AFK ON" or "ANTI-AFK OFF", on and GOOD or BAD)
end)

section(PHome, "Community & Server")
button(PHome, "💬  DISCORD", Color3.fromRGB(88, 101, 242), function(b)
    local ok = pcall(function() setclipboard(CFG.Discord) end)
    if ok then
        b.Text = "✔  LINK COPIED"
        notify("Discord", "Invite link copied to clipboard", GOOD)
    else
        b.Text = CFG.Discord
        notify("Discord", "Clipboard not supported here", BAD)
    end
    task.wait(2)
    b.Text = "💬  DISCORD"
end)
button(PHome, "↻  REJOIN SERVER", Color3.fromRGB(60, 140, 255), function()
    notify("Rejoin", "Teleporting back...", T.b)
    pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId, LP) end)
end)
button(PHome, "⧉  COPY SERVER ID", Color3.fromRGB(110, 110, 150), function()
    local ok = pcall(function() setclipboard(game.JobId) end)
    notify("Server ID", ok and "Copied to clipboard" or "Clipboard not supported", ok and GOOD or BAD)
end)
----------------------------------------------------------------
-- PAGE: WISHES (Home ke neeche) - 1 tap = 1 message, cooldown ke saath
----------------------------------------------------------------
local PWish = newPage("Wishes", "💌")

-- ==========================================================
-- >>>>>>>>>>  EDIT YAHA: EMOJI BUTTONS (jitne chahiye)  <<<<<<<<<<
local EMOJIS = {"😍", "😻", "😇", "💝", "🥰"}
-- ==========================================================

-- ==========================================================
-- >>>>>>>>>>  EDIT YAHA: 4 DEFAULT MESSAGES  <<<<<<<<<<
local DEFAULT_MESSAGES = {
    "HAPPY BIRTHDAY MERE BHAI ARYAN😇",
    "TU MERA SACHA BHAI H 😻",
    "LOVE U MERE BHAI",
    "SATH JANAM K MERE DOST 😍",
}
-- ==========================================================

local function sendChat(msg)
    pcall(function()
        local TCS = game:GetService("TextChatService")
        local ch = TCS:FindFirstChild("TextChannels")
        local g = ch and ch:FindFirstChild("RBXGeneral")
        if g then
            g:SendAsync(msg)
        else
            local RSt = game:GetService("ReplicatedStorage")
            local ev = RSt:FindFirstChild("DefaultChatSystemChatEvents")
            local say = ev and ev:FindFirstChild("SayMessageRequest")
            if say then say:FireServer(msg, "All") end
        end
    end)
end

local function styleBox(tb)
    N("UICorner", {CornerRadius = UDim.new(0, 8)}, tb)
    N("UIStroke", {Thickness = 1, Color = Color3.new(1, 1, 1), Transparency = 0.8}, tb)
    N("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, tb)
end

-- 4 message boxes (2x2 grid)
section(PWish, "Messages (edit kar sakte ho)")
local gridCard = card(PWish, 100)
N("UIPadding", {PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8)}, gridCard)
N("UIGridLayout", {CellSize = UDim2.new(0.5, -4, 0, 38), CellPadding = UDim2.new(0, 8, 0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder}, gridCard)

local boxes = {}
local activeBox
for i = 1, 4 do
    local tb = N("TextBox", {BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55,
        PlaceholderText = "Message " .. i, Text = DEFAULT_MESSAGES[i] or "", Font = Enum.Font.GothamMedium, TextSize = 11,
        TextColor3 = TXT, PlaceholderColor3 = SUB, ClearTextOnFocus = false, TextWrapped = true, LayoutOrder = i}, gridCard)
    styleBox(tb)
    track(tb.Focused:Connect(function() activeBox = tb end))
    boxes[i] = tb
end
activeBox = boxes[1]

-- emoji buttons (tap = active box me emoji add)
section(PWish, "Emoji (tap = selected box me add)")
local emojiCard = card(PWish, 48)
N("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
    HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center}, emojiCard)
for _, e in ipairs(EMOJIS) do
    local eb = N("TextButton", {Size = UDim2.fromOffset(52, 34), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.88,
        Text = e, Font = Enum.Font.GothamBold, TextSize = 20, TextColor3 = TXT, AutoButtonColor = false}, emojiCard)
    N("UICorner", {CornerRadius = UDim.new(0, 9)}, eb)
    N("UIStroke", {Thickness = 1, Color = Color3.new(1, 1, 1), Transparency = 0.8}, eb)
    track(eb.MouseEnter:Connect(function() tween(eb, 0.15, {BackgroundTransparency = 0.7}) end))
    track(eb.MouseLeave:Connect(function() tween(eb, 0.15, {BackgroundTransparency = 0.88}) end))
    track(eb.MouseButton1Click:Connect(function()
        activeBox.Text = activeBox.Text .. e
    end))
end

-- time box
section(PWish, "Time limit")
local timeCard = card(PWish, 40)
N("TextLabel", {Size = UDim2.new(1, -110, 1, 0), Position = UDim2.new(0, 14, 0, 0), BackgroundTransparency = 1,
    Text = "Cooldown (sec)", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = TXT,
    TextXAlignment = Enum.TextXAlignment.Left}, timeCard)
local TimeBox = N("TextBox", {Size = UDim2.fromOffset(72, 26), Position = UDim2.new(1, -86, 0.5, -13),
    BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55, Text = tostring(CFG.SendCooldown),
    Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.b, ClearTextOnFocus = false}, timeCard)
N("UICorner", {CornerRadius = UDim.new(0, 8)}, TimeBox)
onTheme(function() TimeBox.TextColor3 = T.b end)
local function getCooldown()
    local n = tonumber(TimeBox.Text)
    if not n then return CFG.SendCooldown end
    return math.max(2, n)   -- minimum 2 sec
end

-- system status panel
local statCard = card(PWish, 56)
N("TextLabel", {Size = UDim2.new(1, -24, 0, 18), Position = UDim2.new(0, 14, 0, 8), BackgroundTransparency = 1,
    Text = "SYSTEM STATUS", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = SUB,
    TextXAlignment = Enum.TextXAlignment.Left}, statCard)
local wStatus = N("TextLabel", {Size = UDim2.new(1, -24, 0, 22), Position = UDim2.new(0, 14, 0, 26), BackgroundTransparency = 1,
    Text = "● READY", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = T.b,
    TextXAlignment = Enum.TextXAlignment.Left}, statCard)
local function wSet(text, color)
    wStatus.Text = "● " .. text
    wStatus.TextColor3 = color or T.b
end

-- send logic: har tap par agla non-empty message, cooldown ke baad hi
local lastSend, nextIdx, sentCount = 0, 1, 0
local function nextMessage()
    for _ = 1, #boxes do
        local b = boxes[nextIdx]
        nextIdx = nextIdx % #boxes + 1
        if not b.Text:match("^%s*$") then return b.Text end
    end
    return nil
end

section(PWish, "Controls")
button(PWish, "➤  SEND NEXT MESSAGE", nil, function()
    local left = getCooldown() - (os.clock() - lastSend)
    if left > 0 then
        wSet(string.format("WAIT %.1f SEC", left), BAD)
        notify("Wait", string.format("%.1f sec baad dobara dabao", left), BAD)
        return
    end
    local msg = nextMessage()
    if not msg then
        wSet("KOI MESSAGE NAHI", BAD)
        notify("Empty", "Boxes khaali hain", BAD)
        return
    end
    lastSend = os.clock()
    sendChat(string.sub(msg, 1, 200))
    sentCount = sentCount + 1
    wSet("SENT #" .. sentCount .. "  •  NEXT: " .. nextIdx, GOOD)
    notify("Sent", "Message chala gaya", GOOD)
end)
button(PWish, "✕  CLEAR BOXES", Color3.fromRGB(120, 120, 150), function()
    for _, b in ipairs(boxes) do b.Text = "" end
    nextIdx = 1
    wSet("CLEARED", T.b)
end)
button(PWish, "↺  RESET MESSAGES", Color3.fromRGB(60, 140, 255), function()
    for i, b in ipairs(boxes) do b.Text = DEFAULT_MESSAGES[i] or "" end
    nextIdx = 1
    wSet("MESSAGES RESET", T.b)
end)

----------------------------------------------------------------
-- PAGE: PLAYER
----------------------------------------------------------------
local PPlayer = newPage("Player", "☺")
section(PPlayer, "Movement")

local wantSpeed, wantJump
local function humanoid() return LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") end

track(RS.Heartbeat:Connect(function()
    local h = humanoid()
    if h then
        if wantSpeed then h.WalkSpeed = wantSpeed end
        if wantJump then h.UseJumpPower = true h.JumpPower = wantJump end
    end
end))

local spdS = slider(PPlayer, "WalkSpeed", 16, 250, 16, 1, function(v) wantSpeed = (v ~= 16) and v or nil
    if not wantSpeed then local h = humanoid() if h then h.WalkSpeed = 16 end end end)
local jmpS = slider(PPlayer, "JumpPower", 50, 350, 50, 1, function(v) wantJump = (v ~= 50) and v or nil
    if not wantJump then local h = humanoid() if h then h.JumpPower = 50 end end end)

section(PPlayer, "Abilities")
local infJump = false
track(UIS.JumpRequest:Connect(function()
    if infJump then
        local h = humanoid()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))
toggle(PPlayer, "Infinite Jump", false, function(on) infJump = on setStatus(on and "INFINITE JUMP ON" or "INFINITE JUMP OFF", on and GOOD or BAD) end)

local noclip = false
track(RS.Stepped:Connect(function()
    if noclip and LP.Character then
        for _, p in ipairs(LP.Character:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
        end
    end
end))
toggle(PPlayer, "Noclip", false, function(on) noclip = on setStatus(on and "NOCLIP ON" or "NOCLIP OFF", on and GOOD or BAD) end)

button(PPlayer, "↺  RESET MOVEMENT", Color3.fromRGB(120, 120, 150), function()
    spdS.set(16, true) jmpS.set(50, true)
    wantSpeed, wantJump = nil, nil
    local h = humanoid()
    if h then h.WalkSpeed = 16 h.JumpPower = 50 end
    notify("Movement", "Reset to default", T.b)
end)
----------------------------------------------------------------
-- PAGE: VISUAL
----------------------------------------------------------------
local PVisual = newPage("Visual", "◐")
section(PVisual, "Camera")
local fovS = slider(PVisual, "Field of View", 40, 120, 70, 1, function(v)
    pcall(function() workspace.CurrentCamera.FieldOfView = v end)
end)

section(PVisual, "Lighting")
local origLight = {
    Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd,
    GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
}
local function restoreLight()
    for k, v in pairs(origLight) do pcall(function() Lighting[k] = v end) end
end
toggle(PVisual, "Fullbright", false, function(on)
    if on then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 1e6
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(190, 190, 190)
        Lighting.OutdoorAmbient = Color3.fromRGB(190, 190, 190)
    else
        restoreLight()
    end
    setStatus(on and "FULLBRIGHT ON" or "FULLBRIGHT OFF", on and GOOD or BAD)
end)

----------------------------------------------------------------
-- PAGE: SETTINGS
----------------------------------------------------------------
local PSet = newPage("Settings", "⚙")
section(PSet, "Theme")

local swatch = card(PSet, 52)
N("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
    HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center}, swatch)
for _, th in ipairs(THEMES) do
    local s = N("TextButton", {Size = UDim2.fromOffset(52, 30), BackgroundColor3 = Color3.new(1, 1, 1), Text = "", AutoButtonColor = false}, swatch)
    N("UICorner", {CornerRadius = UDim.new(0, 9)}, s)
    N("UIGradient", {Color = ColorSequence.new(th[2], th[3]), Rotation = 30}, s)
    N("UIStroke", {Thickness = 1, Color = Color3.new(1, 1, 1), Transparency = 0.6}, s)
    track(s.MouseEnter:Connect(function() tween(s, 0.15, {Size = UDim2.fromOffset(56, 34)}) end))
    track(s.MouseLeave:Connect(function() tween(s, 0.15, {Size = UDim2.fromOffset(52, 30)}) end))
    track(s.MouseButton1Click:Connect(function()
        setTheme(th[2], th[3])
        notify("Theme", th[1] .. " applied", th[2])
    end))
end

section(PSet, "Interface")
local userMult = 1
local baseScale = 1
local minimized, busy = false, false

local function calcBase()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local fit = math.min(vp.X / (WIN_W + 30), vp.Y / (WIN_H + 50))
    return math.clamp(math.min(fit, 1.1) * userMult, 0.4, fit)
end
local function updateScale()
    baseScale = calcBase()
    if not minimized and not busy then AutoScale.Scale = baseScale end
    ToastScale.Scale = math.clamp(baseScale, 0.7, 1.1)
end

slider(PSet, "UI Size", 0.7, 1.3, 1, 0.05, function(v)
    userMult = v
    updateScale()
end)
slider(PSet, "Glass Amount", 0.05, 0.6, 0.2, 0.01, function(v) Bg.BackgroundTransparency = v end)

section(PSet, "Danger Zone")
local function cleanup()
    if afkConn then afkConn:Disconnect() end
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    wantSpeed, wantJump, noclip, infJump = nil, nil, false, false
    local h = humanoid()
    if h then h.WalkSpeed = 16 h.JumpPower = 50 end
    restoreLight()
    SG:Destroy()
end
button(PSet, "✕  DESTROY GUI", BAD, function() cleanup() end)

local about = card(PSet, 46)
N("TextLabel", {Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 12, 0, 0), BackgroundTransparency = 1,
    Text = CFG.Name .. " V2  •  " .. CFG.Credit, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = SUB}, about)

----------------------------------------------------------------
-- THEME HOOKS
----------------------------------------------------------------
onTheme(function()
    GlowGrad.Color = ColorSequence.new(T.a, T.b)
    TitleGrad.Color = ColorSequence.new(T.a, T.b)
    if not statusColor then StatusText.TextColor3 = T.b end
    refreshTabs()
end)
----------------------------------------------------------------
-- ORB (minimized state)
----------------------------------------------------------------
local Orb = N("CanvasGroup", {Size = UDim2.fromOffset(ORB, ORB), Position = UDim2.new(0, 24, 0.5, -ORB / 2),
    BackgroundTransparency = 1, GroupTransparency = 1, ZIndex = 20}, SG)
N("UICorner", {CornerRadius = UDim.new(1, 0)}, Orb)
local OrbBg = N("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(18, 16, 34)}, Orb)
glass(OrbBg, ORB / 2, 0.15, 0.55)
local OrbStroke = OrbBg:FindFirstChildOfClass("UIStroke")
local OrbBtn = N("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "✦", Font = Enum.Font.GothamBold,
    TextSize = 24, TextColor3 = TXT, AutoButtonColor = false, Visible = false}, Orb)
local OrbScale = N("UIScale", {Scale = 1}, Orb)
local orbDrag = makeDraggable(OrbBtn, Orb)
onTheme(function() if OrbStroke then OrbStroke.Color = T.a end end)

local homePos = UDim2.fromScale(0.5, 0.5)
local COLLAPSE = 0.12

local function orbCenter()
    local p, s = Orb.AbsolutePosition, Orb.AbsoluteSize
    return UDim2.fromOffset(p.X + s.X / 2, p.Y + s.Y / 2)
end

local function minimize()
    if busy or minimized then return end
    busy, minimized = true, true
    homePos = W.Position
    local info = TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
    TS:Create(AutoScale, info, {Scale = baseScale * COLLAPSE}):Play()
    TS:Create(W, info, {Position = orbCenter(), GroupTransparency = 1}):Play()
    task.delay(0.36, function()
        OrbBtn.Visible = true
        OrbScale.Scale = 0.5
        tween(Orb, 0.25, {GroupTransparency = 0})
        tween(OrbScale, 0.35, {Scale = 1}, Enum.EasingStyle.Back)
    end)
    task.delay(0.44, function()
        W.Visible = false
        busy = false
    end)
end

local function restore()
    if busy or not minimized then return end
    busy, minimized = true, false
    OrbBtn.Visible = false
    tween(Orb, 0.2, {GroupTransparency = 1})
    AutoScale.Scale = baseScale * COLLAPSE
    W.Position = orbCenter()
    W.GroupTransparency = 1
    W.Visible = true
    local info = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    TS:Create(AutoScale, info, {Scale = baseScale}):Play()
    TS:Create(W, info, {Position = homePos, GroupTransparency = 0}):Play()
    task.delay(0.52, function()
        busy = false
        updateScale()
    end)
end

track(MinBtn.MouseButton1Click:Connect(minimize))
track(OrbBtn.MouseButton1Click:Connect(function()
    if orbDrag.moved then return end
    restore()
end))
track(CloseBtn.MouseButton1Click:Connect(cleanup))

----------------------------------------------------------------
-- AUTO ADJUST (screen size / rotation)
----------------------------------------------------------------
local function hookCamera()
    local cam = workspace.CurrentCamera
    if cam then track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)) end
end
hookCamera()
track(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function() hookCamera() updateScale() end))
updateScale()

----------------------------------------------------------------
-- START
----------------------------------------------------------------
selectTab("Home")
AutoScale.Scale = baseScale * 0.9
tween(AutoScale, 0.55, {Scale = baseScale}, Enum.EasingStyle.Quint)
tween(W, 0.45, {GroupTransparency = 0})

task.delay(0.6, function() notify(CFG.Name, "Loaded successfully", GOOD) end)

-- execute hone par 1 baar server chat me message
if CFG.AnnounceOnLoad then
    task.spawn(function()
        task.wait(1)
        pcall(function()
            local TCS = game:GetService("TextChatService")
            local ch = TCS:FindFirstChild("TextChannels")
            local g = ch and ch:FindFirstChild("RBXGeneral")
            if g then
                g:SendAsync(CFG.LoadMessage)
            else
                local RSt = game:GetService("ReplicatedStorage")
                local ev = RSt:FindFirstChild("DefaultChatSystemChatEvents")
                local say = ev and ev:FindFirstChild("SayMessageRequest")
                if say then say:FireServer(CFG.LoadMessage, "All") end
            end
        end)
    end)
end

print("RYZEN GLASS HUB V2 LOADED - " .. CFG.Credit)