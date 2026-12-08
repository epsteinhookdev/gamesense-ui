--!nocheck
-- skeet-ui: gamesense-style menu library for this repo's Roblox scripts.
--
-- API is the Aether / old fatalsense `Lib` surface (tools/aether-ui/README.md),
-- so an existing buildMenu() switches by swapping the embedded block:
--   Lib.new{Name} -> Window:AddMenu{Name, Icon} -> Tab:AddSection{Position, Name}
--   -> Section:AddToggle/AddSlider/AddDropdown/AddTextbox/AddKeybind/
--      AddColorPicker/AddButton/AddLabel
--   Control: :Set(v[, silent]) :Get() .kind .opts .instance
--   Lib:CreateNotifier():Notify{} Lib:Loader{} Lib:Unload()
-- Additions: AddToggle{Color = {...}, Keybind = {...}} inline attachments,
-- AddDropdown{Multi = true}, keybind modes, Window:AddConfigTab{}, watermark,
-- hotkey list, console-style notifications. See tools/skeet-ui/README.md.
--
-- Everything is parented to gethui(): this is an Instance-based UI, the same
-- exposure class as Aether (root CLAUDE.md cardinal rule 4).

local Players      = game:GetService("Players")
local UIS          = game:GetService("UserInputService")
local RunService   = game:GetService("RunService")
local HttpService  = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local GuiService   = game:GetService("GuiService")
local Stats        = game:GetService("Stats")

local Genv = (getgenv and getgenv()) or _G

-- Ghost guard: a re-execute tears down the previous load's GUIs and
-- connections before this one builds, so menus never stack.
pcall(function()
    if type(Genv.skeet_ui_teardown) == "function" then Genv.skeet_ui_teardown() end
end)

local Lib = {
    onControl = nil,
    toggleKey = Enum.KeyCode.Insert,
    -- "on" by the user's decision (2026-12-08): their client reports Reduced
    -- Motion, and they want the animations regardless. "auto" follows Roblox.
    motion = "on",
}

----------------------------------------------------------------
-- palette (gamesense values; accent is fixed by design decision)
----------------------------------------------------------------
local rgb = Color3.fromRGB
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local C = {
    outline   = rgb(12, 12, 12),
    edge      = rgb(60, 60, 60),
    bevel     = rgb(40, 40, 40),
    bg        = rgb(20, 20, 20),
    tabs      = rgb(12, 12, 12),
    tabLine   = rgb(40, 40, 40),
    group     = rgb(23, 23, 23),
    groupEdge = rgb(40, 40, 40),
    tabEdge   = rgb(0, 0, 0),
    barShadow = rgb(6, 6, 6),
    accentBot = rgb(104, 148, 4),
    text      = rgb(205, 205, 205),
    textDim   = rgb(140, 140, 140),
    risky     = rgb(222, 206, 120),
    offTop    = rgb(77, 77, 77),   offBot    = rgb(51, 51, 51),
    boxTop    = rgb(34, 34, 34),   boxBot    = rgb(30, 30, 30),   -- buttons, textboxes
    ddTop     = rgb(31, 31, 31),   ddBot     = rgb(36, 36, 36),   -- dropdowns shade the other way
    barTop    = rgb(52, 52, 52),   barBot    = rgb(68, 68, 68),
    list      = rgb(35, 35, 35),   listHover = rgb(28, 28, 28),
    accent    = rgb(154, 197, 39),
}
local ACCENT_HEX = "9ac527"
-- Palette and geometry were measured against an original gamesense capture
-- (SDERZTH/gamesense-menu-dx11 ref/misc.png), 2026-12-08.

-- gamesense's page background: a 4x4 tile of 20/12 greys (sampled from the
-- reference, verified to repeat across the empty page). 94-byte PNG.
local TEXTURE_PNG = "iVBORw0KGgoAAAANSUhEUgAAAAQAAAAECAIAAAAmkwkpAAAAJUlEQVR42mMUERFhYGD48eMHBwcH048fPxhggAlCcXBwIDgQeQAMQwksb9uJoAAAAABJRU5ErkJggg=="

local RAINBOW = ColorSequence.new({
    ColorSequenceKeypoint.new(0, rgb(55, 177, 218)),
    ColorSequenceKeypoint.new(0.5, rgb(204, 70, 205)),
    ColorSequenceKeypoint.new(1, rgb(204, 227, 53)),
})

-- Tab icons: pack B (Iucious) where it has the glyph, pack A (ye9r) for the
-- two B lacks (anti-aim, config). Chosen in-game by the user, 2026-12-08.
local ICONS = {
    rage    = "rbxassetid://8547236654",
    antiaim = "rbxassetid://15453313321",
    legit   = "rbxassetid://8547249956",
    visuals = "rbxassetid://8547254518",
    misc    = "rbxassetid://8547256547",
    skins   = "rbxassetid://8547258459",
    players = "rbxassetid://8547269749",
    config  = "rbxassetid://15453364412",
}
-- Pack A glyphs are drawn light grey, pack B pure white; A gets a brighter
-- tint so both read the same when active.
local ICON_FROM_A = { antiaim = true, config = true }
-- Names existing Aether-era menus pass as Icon, mapped to the closest glyph.
local ICON_ALIAS = {
    aa = "antiaim", ["anti-aim"] = "antiaim", shield = "antiaim",
    crosshair = "legit", target = "legit", aim = "legit",
    eye = "visuals", esp = "visuals",
    settings = "misc", movement = "misc", move = "misc",
    swords = "skins", knife = "skins",
    skull = "players", player = "players",
    save = "config", configs = "config",
}

----------------------------------------------------------------
-- lifecycle
----------------------------------------------------------------
local State = {
    alive = true,
    conns = {},
    guis = {},
    drag = nil,        -- function(mousePos) while a mouse-drag is in progress
    popup = nil,       -- { frame, owner, onClose }
    capturing = nil,   -- bind record waiting for a key
    binds = {},
    selectSteps = {},  -- [GuiObject] = function(dir) for keyboard slider steps
}

local function on(signal, fn)
    local c = signal:Connect(fn)
    table.insert(State.conns, c)
    return c
end

local function fire(cb, ...)
    if type(cb) ~= "function" then return end
    local ok, err = pcall(cb, ...)
    if not ok then warn("[skeet-ui] callback error: " .. tostring(err)) end
end

local function make(class, props, parent)
    local o = Instance.new(class)
    if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
    for k, v in pairs(props) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function seq(a, b) return ColorSequence.new(a, b) end
local function stroke(parent, color)
    return make("UIStroke", {
        Color = color or C.outline, Thickness = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter,
    }, parent)
end
local function gradient(parent, top, bot)
    return make("UIGradient", { Rotation = 90, Color = seq(top, bot) }, parent)
end

----------------------------------------------------------------
-- motion: snappy for controls, smooth for notifications (user's choice,
-- 2026-12-08). Lib.motion = "off" (or "auto" with Roblox Reduced Motion on)
-- skips every tween and applies the end state directly.
----------------------------------------------------------------
local FAST = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local SMOOTH = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
-- Lib.motion: "auto" follows Roblox's Reduced Motion setting, "on" / "off" force it.
local function reducedMotion()
    if Lib.motion == "on" then return false end
    if Lib.motion == "off" then return true end
    local ok, v = pcall(function() return GuiService.ReducedMotionEnabled end)
    return ok and v == true
end
local function tween(obj, props, info)
    if reducedMotion() then
        for k, v in pairs(props) do obj[k] = v end
        return nil
    end
    local t = TweenService:Create(obj, info or FAST, props)
    t:Play()
    return t
end
-- Runs fn once the tween ends (or right away when motion is off).
local function after(t, fn)
    if t then t.Completed:Once(fn) else fn() end
end
-- Hover/press tint layered over a gradient face. ColorSequences can't be
-- tweened, so the ease comes from fading this overlay instead.
local function tintLayer(parent)
    return make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1 }, parent)
end
local HOVER_T, PRESS_T = 0.93, 0.88

-- AbsolutePosition is measured from below the Roblox top bar on every
-- ScreenGui, IgnoreGuiInset or not (probed live, 2026-12-08), while
-- GetMouseLocation() is raw screen space. All hit tests use this space.
local function mousePos()
    return UIS:GetMouseLocation() - GuiService:GetGuiInset()
end

local function inside(gui, p)
    if not gui or not gui.Parent then return false end
    local a, s = gui.AbsolutePosition, gui.AbsoluteSize
    return p.X >= a.X and p.Y >= a.Y and p.X < a.X + s.X and p.Y < a.Y + s.Y
end

----------------------------------------------------------------
-- fonts: Verdana from the workspace cache, else from the font gist, else Arial
----------------------------------------------------------------
local FONT_URL = "https://gist.githubusercontent.com/epsteinhookdev/a7d638e6c0ed8aa09bc26d7fbdf50851/raw/"
local FONT_DIR = "skeet-ui/fonts/"
local Fonts = { objs = setmetatable({}, { __mode = "k" }) }
Fonts.regular = Font.fromEnum(Enum.Font.Arial)
Fonts.bold = Font.new(Fonts.regular.Family, Enum.FontWeight.Bold)

local function text(class, props, parent, bold)
    props.FontFace = bold and Fonts.bold or Fonts.regular
    -- 11px Verdana matches the reference's label widths (12px ran 13% wide).
    props.TextSize = props.TextSize or 11
    props.TextColor3 = props.TextColor3 or C.text
    if props.BackgroundTransparency == nil then props.BackgroundTransparency = 1 end
    local o = make(class, props, parent)
    Fonts.objs[o] = bold and true or false
    return o
end

local function fontPath(name) return FONT_DIR .. name .. ".ttf" end
local function fontsCached()
    return isfile and isfile(fontPath("verdana")) and isfile(fontPath("verdanab"))
end
local function fetchFont(name)
    local path = fontPath(name)
    if isfile(path) then return path end
    local decode = base64decode or (crypt and crypt.base64decode)
    local raw = decode(game:HttpGet(FONT_URL .. name .. ".b64"))
    assert(#raw > 50000, "font download truncated")
    writefile(path, raw)
    return path
end
local function loadVerdana()
    local reg = getcustomasset(fetchFont("verdana"))
    local bold = getcustomasset(fetchFont("verdanab"))
    local json = FONT_DIR .. "verdana.json"
    writefile(json, HttpService:JSONEncode({ name = "Verdana", faces = {
        { name = "Regular", weight = 400, style = "normal", assetId = reg },
        { name = "Bold", weight = 700, style = "normal", assetId = bold },
    } }))
    local family = getcustomasset(json)
    Fonts.regular = Font.new(family, Enum.FontWeight.Regular)
    Fonts.bold = Font.new(family, Enum.FontWeight.Bold)
    if not State.alive then return end
    for o, isBold in pairs(Fonts.objs) do
        if o.Parent then o.FontFace = isBold and Fonts.bold or Fonts.regular end
    end
end

----------------------------------------------------------------
-- screen layers
----------------------------------------------------------------
local Screens = {}
local function screen(order, ignoreInset)
    local g = make("ScreenGui", {
        Name = HttpService:GenerateGUID(false), ResetOnSpawn = false,
        IgnoreGuiInset = ignoreInset, DisplayOrder = order,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    g.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    table.insert(State.guis, g)
    return g
end
local function ensureScreens()
    if Screens.main then return end
    Screens.hud = screen(999, false)
    Screens.main = screen(1000, true)
    Screens.overlay = screen(1001, true)
end

-- Rainbow line: a bright row, the same row at half brightness, then a near-black row.
local BAR_H = 3
local function rainbowBar(parent)
    local bar = make("Frame", { Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = WHITE, ZIndex = 5 }, parent)
    make("UIGradient", { Color = RAINBOW }, bar)
    make("Frame", {
        Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 1),
        BackgroundColor3 = BLACK, BackgroundTransparency = 0.5, ZIndex = 6,
    }, bar)
    make("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 2), BackgroundColor3 = C.barShadow, ZIndex = 5 }, parent)
    return bar
end

local textureAsset -- nil = not tried yet, false = unavailable
local function textureId()
    if textureAsset == nil then
        textureAsset = false
        pcall(function()
            local decode = base64decode or (crypt and crypt.base64decode)
            writefile("skeet-ui/bg.png", decode(TEXTURE_PNG))
            textureAsset = getcustomasset("skeet-ui/bg.png")
        end)
    end
    return textureAsset or ""
end
-- Page-textured surface; with no texture it is just the flat page colour.
local function texture(parent, props)
    local t = make("ImageLabel", {
        BackgroundColor3 = C.bg, Size = UDim2.fromScale(1, 1), Image = textureId(),
        ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(4, 4),
        ResampleMode = Enum.ResamplerMode.Pixelated,
    }, parent)
    for k, v in pairs(props or {}) do t[k] = v end
    return t
end

-- The gamesense frame: dark outline, light edge, bevel, light edge, content.
local function layered(parent, layers)
    local f = parent
    for _, l in ipairs(layers) do
        f = make("Frame", {
            BackgroundColor3 = l[1], Position = UDim2.fromOffset(l[2], l[2]),
            Size = UDim2.new(1, -2 * l[2], 1, -2 * l[2]),
        }, f)
    end
    return f
end
-- Same ring order as the window (dark, light, bevel, light, dark), 1px bevel.
local HUD_LAYERS = { { C.edge, 1 }, { C.bevel, 1 }, { C.edge, 1 }, { C.outline, 1 }, { C.bg, 1 } }
local HUD_BORDER = 5

----------------------------------------------------------------
-- popups (dropdown lists, colour pickers, keybind mode menus)
----------------------------------------------------------------
local function closePopup()
    local p = State.popup
    if not p then return end
    State.popup = nil
    pcall(function() p.frame:Destroy() end)
    if p.onClose then fire(p.onClose) end
end
local function openPopup(frame, owner, onClose)
    closePopup()
    State.popup = { frame = frame, owner = owner, onClose = onClose }
end
-- x, y are in AbsolutePosition space. The overlay ignores the top-bar inset,
-- so its Position is that plus the inset.
local function placePopup(frame, x, y)
    local inset = GuiService:GetGuiInset()
    local vp = workspace.CurrentCamera.ViewportSize - inset
    local s = frame.AbsoluteSize
    x = math.clamp(x, 0, math.max(0, vp.X - s.X - 2))
    y = math.clamp(y, 0, math.max(0, vp.Y - s.Y - 2))
    frame.Position = UDim2.fromOffset(math.floor(x + inset.X), math.floor(y + inset.Y))
end
-- Popups grow down from their anchor so it reads which control opened them.
-- Call after placePopup, which needs the full size to clamp on-screen.
local function expandPopup(frame)
    local full = frame.Size
    frame.ClipsDescendants = true
    frame.Size = UDim2.new(full.X.Scale, full.X.Offset, 0, 0)
    tween(frame, { Size = full })
end

----------------------------------------------------------------
-- keys
----------------------------------------------------------------
local MOUSE_TO_NAME = {
    [Enum.UserInputType.MouseButton1] = "MouseLeft",
    [Enum.UserInputType.MouseButton2] = "MouseRight",
    [Enum.UserInputType.MouseButton3] = "MouseMiddle",
}
local NAME_TO_MOUSE = {
    MouseLeft = Enum.UserInputType.MouseButton1,
    MouseRight = Enum.UserInputType.MouseButton2,
    MouseMiddle = Enum.UserInputType.MouseButton3,
    MouseButton1 = Enum.UserInputType.MouseButton1,
    MouseButton2 = Enum.UserInputType.MouseButton2,
    MouseButton3 = Enum.UserInputType.MouseButton3,
}
local SHORT = {
    LeftShift = "LSHIFT", RightShift = "RSHIFT", LeftControl = "LCTRL", RightControl = "RCTRL",
    LeftAlt = "LALT", RightAlt = "RALT", CapsLock = "CAPS", Return = "ENTER", Backspace = "BACK",
    Insert = "INS", Delete = "DEL", PageUp = "PGUP", PageDown = "PGDN", Space = "SPACE",
    MouseLeft = "M1", MouseRight = "M2", MouseMiddle = "M3", Backquote = "`",
    Zero = "0", One = "1", Two = "2", Three = "3", Four = "4",
    Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9",
}

local function keyName(k)
    if k == nil then return "None" end
    if typeof(k) == "EnumItem" then return MOUSE_TO_NAME[k] or k.Name end
    return tostring(k)
end
-- Accepts an EnumItem, a key-name string ("F", "MouseRight", "Enum.KeyCode.F"),
-- or "None"/"NONE"/"Escape" for no key. Returns an EnumItem or nil.
local function toKey(v)
    if typeof(v) == "EnumItem" then
        if v == Enum.KeyCode.Escape or v == Enum.KeyCode.Unknown then return nil end
        return v
    end
    if v == nil then return nil end
    local s = tostring(v):gsub("^Enum%.KeyCode%.", ""):gsub("^Enum%.UserInputType%.", "")
    if s == "" or s == "None" or s == "NONE" or s == "Escape" or s == "ESC" then return nil end
    if NAME_TO_MOUSE[s] then return NAME_TO_MOUSE[s] end
    local ok, kc = pcall(function() return Enum.KeyCode[s] end)
    if ok and kc then return kc end
    return nil
end
local function keyLabel(k)
    if k == nil then return "-" end
    local n = keyName(k)
    return SHORT[n] or n:upper()
end
local function inputMatches(key, input)
    if key == nil then return false end
    return input.KeyCode == key or input.UserInputType == key
end

local MODES = { "Always on", "On hotkey", "Toggle", "Off hotkey" }
local MODE_LIST_TEXT = {
    ["Always on"] = "[always]", ["On hotkey"] = "[holding]",
    ["Toggle"] = "[toggled]", ["Off hotkey"] = "[released]",
}
local MODE_ALIAS = { Hold = "On hotkey", Always = "Always on" }

----------------------------------------------------------------
-- notifications (gamesense console log, top-left)
----------------------------------------------------------------
local Notes = {}
local function escapeRich(s)
    return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end
local function notify(title, content, duration)
    ensureScreens()
    if not Notes.list then
        Notes.list = make("Frame", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 6),
            Size = UDim2.new(0.5, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        }, Screens.hud)
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 1) }, Notes.list)
        Notes.n = 0
    end
    Notes.n += 1
    local body = escapeRich(content or "")
    -- The holder takes the list slot; the label inside slides, so a new line
    -- arriving doesn't shove the layout around while it moves.
    local holder = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), LayoutOrder = Notes.n }, Notes.list)
    local line = text("TextLabel", {
        RichText = true,
        Text = string.format('<font color="#%s">[%s]</font> %s', ACCENT_HEX, escapeRich(title or "skeet-ui"), body),
        Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(-12, 0),
        TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1,
        TextStrokeTransparency = 1, TextStrokeColor3 = BLACK,
    }, holder)
    tween(line, { Position = UDim2.new(), TextTransparency = 0, TextStrokeTransparency = 0.35 }, SMOOTH)
    local lines = {}
    for _, c in ipairs(Notes.list:GetChildren()) do if c:IsA("Frame") then table.insert(lines, c) end end
    if #lines > 8 then
        table.sort(lines, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
        for i = 1, #lines - 8 do lines[i]:Destroy() end
    end
    task.delay(duration or 4, function()
        if not holder.Parent then return end
        after(tween(line, { TextTransparency = 1, TextStrokeTransparency = 1 }, SMOOTH), function()
            holder:Destroy()
        end)
    end)
end

local Notifier = {}
function Notifier:Notify(o)
    o = o or {}
    notify(o.Title or Lib._name, o.Content, o.Duration)
end
function Lib:CreateNotifier() return Notifier end
function Lib:Notify(o) Notifier:Notify(o) end
function Lib:Loader(o)
    o = o or {}
    notify(o.Name or Lib._name, "loaded", o.Duration or 3)
end

----------------------------------------------------------------
-- hotkey list + watermark (HUD, visible while the menu is closed)
----------------------------------------------------------------
local Hud = { watermarkOn = true, hotkeysOn = true }

-- `group` makes the panel a CanvasGroup so it can fade as one piece.
local function hudPanel(width, group)
    local outer = make(group and "CanvasGroup" or "Frame", { BackgroundColor3 = C.outline, Size = UDim2.fromOffset(width, 40) }, Screens.hud)
    local content = layered(outer, HUD_LAYERS)
    rainbowBar(content)
    return outer, content
end

local ROW_H = 15
Hud.rows = {}   -- [bind record] = { frame, name, mode }

-- Rows fade and slide in when a bind activates and out when it stops, and the
-- panel eases to its new height: the list changes mid-fight, and motion shows
-- which entry changed instead of the whole box redrawing.
local function refreshHotkeys()
    if not Hud.list then return end
    local active = {}
    for _, b in ipairs(State.binds) do
        local parentOk = (b.parent == nil) or (b.parent.value == true)
        if b.listName and b.ctrl.active and b.key ~= nil and parentOk then table.insert(active, b) end
    end
    local keep = {}
    for i, b in ipairs(active) do
        keep[b] = true
        local y = (i - 1) * ROW_H
        local r = Hud.rows[b]
        if not r then
            local f = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, ROW_H), Position = UDim2.fromOffset(-8, y) }, Hud.listRows)
            r = {
                frame = f,
                name = text("TextLabel", { Size = UDim2.new(1, -60, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextTransparency = 1 }, f),
                mode = text("TextLabel", { Size = UDim2.new(0, 60, 1, 0), Position = UDim2.new(1, -60, 0, 0), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = C.textDim, TextTransparency = 1 }, f),
            }
            Hud.rows[b] = r
            tween(r.name, { TextTransparency = 0 })
            tween(r.mode, { TextTransparency = 0 })
        end
        r.name.Text = b.listName
        r.mode.Text = MODE_LIST_TEXT[b.mode] or ""
        tween(r.frame, { Position = UDim2.fromOffset(0, y) })
    end
    for b, r in pairs(Hud.rows) do
        if not keep[b] then
            Hud.rows[b] = nil
            tween(r.frame, { Position = r.frame.Position + UDim2.fromOffset(8, 0) })
            tween(r.name, { TextTransparency = 1 })
            after(tween(r.mode, { TextTransparency = 1 }), function() r.frame:Destroy() end)
        end
    end
    local h = BAR_H + 18 + #active * ROW_H + (#active > 0 and 4 or 0)
    tween(Hud.list, { Size = UDim2.fromOffset(Hud.list.Size.X.Offset, h + 2 * HUD_BORDER) })

    local menuOpen = Lib._window and Lib._window.visible
    local show = Hud.hotkeysOn and (#active > 0 or menuOpen == true)
    if show and not Hud.shown then
        Hud.shown = true
        Hud.list.Visible = true
        tween(Hud.list, { GroupTransparency = 0 })
    elseif not show and Hud.shown then
        Hud.shown = false
        local token = {}
        Hud.hideToken = token
        after(tween(Hud.list, { GroupTransparency = 1 }), function()
            if Hud.hideToken == token and not Hud.shown then Hud.list.Visible = false end
        end)
    end
end

local function buildHud()
    -- hotkey list
    local outer, content = hudPanel(180, true)
    outer.Position = UDim2.new(0, 10, 0.4, 0)
    outer.GroupTransparency = 1
    outer.Visible = false
    Hud.list = outer
    Hud.listTitle = text("TextLabel", { Text = "Hotkeys", Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, BAR_H) }, content)
    Hud.listRows = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(6, BAR_H + 18), Size = UDim2.new(1, -12, 1, -(BAR_H + 20)) }, content)

    -- watermark
    local wOuter, wContent = hudPanel(200)
    Hud.mark = wOuter
    Hud.markText = text("TextLabel", {
        RichText = true, Text = "", AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.new(0, 0, 0, 18), Position = UDim2.fromOffset(6, BAR_H),
        TextXAlignment = Enum.TextXAlignment.Left,
    }, wContent)
    local function fit()
        local w = Hud.markText.TextBounds.X + 12 + 2 * HUD_BORDER
        wOuter.Size = UDim2.fromOffset(w, BAR_H + 19 + 2 * HUD_BORDER)
        wOuter.Position = UDim2.new(1, -w - 10, 0, 6)
    end
    on(Hud.markText:GetPropertyChangedSignal("TextBounds"), fit)

    local name = escapeRich(Lib._name or "skeet-ui")
    local head, tail = name:match("^([^%.]+)(%..*)$")
    head, tail = head or name, tail or ""
    local player = escapeRich(Players.LocalPlayer and Players.LocalPlayer.Name or "")
    local frames, acc = 0, 0
    on(RunService.Heartbeat, function(dt)
        frames += 1
        acc += dt
        if acc < 0.5 then return end
        local fps = math.floor(frames / acc + 0.5)
        frames, acc = 0, 0
        local ping = 0
        pcall(function() ping = Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
        Hud.markText.Text = string.format('%s<font color="#%s">%s</font> | %s | %d fps | %d ms | %s',
            head, ACCENT_HEX, tail, player, fps, math.floor(ping + 0.5), os.date("%H:%M:%S"))
        wOuter.Visible = Hud.watermarkOn
    end)
    refreshHotkeys()
end

----------------------------------------------------------------
-- controls registry (bridge debugging + config save/load)
----------------------------------------------------------------
local Registry = {}       -- "<Section>/<Name>" -> ctrl, Aether-compatible key
local Saveable = {}       -- ordered list of { id = "<Tab>/<Section>/<Name>", ctrl }

local function register(ctrl, sectionName, tabName, nosave)
    local key = tostring(sectionName) .. "/" .. tostring(ctrl.opts.Name)
    if Registry[key] then
        local n = 2
        while Registry[key .. "#" .. n] do n += 1 end
        key = key .. "#" .. n
    end
    Registry[key] = ctrl
    ctrl.id = tostring(tabName) .. "/" .. key
    if not nosave and ctrl.kind ~= "button" and ctrl.kind ~= "label" then
        table.insert(Saveable, ctrl)
    end
    if Lib.onControl then pcall(Lib.onControl, ctrl, ctrl.opts) end
    return ctrl
end

----------------------------------------------------------------
-- control builders
----------------------------------------------------------------
local IND, RPAD = 20, 22   -- gamesense indent (checkbox label column) and right margin

-- Sliders, dropdowns, textboxes and buttons are 158px inside their outline in
-- gamesense regardless of groupbox width; narrower boxes still shrink them.
local CTRL_W = 158
local function capWidth(obj, w)
    make("UISizeConstraint", { MaxSize = Vector2.new(w or CTRL_W, math.huge) }, obj)
end

local function newCtrl(kind, opts, row)
    local ctrl = { kind = kind, opts = opts, instance = row }
    function ctrl:Get() return self.value end
    return ctrl
end

-- Small downward triangle, drawn as three pixel rows like gamesense's.
local function arrow(parent)
    local a = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(5, 3), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -7, 0.5, 0) }, parent)
    for i, w in ipairs({ 5, 3, 1 }) do
        make("Frame", { BackgroundColor3 = C.textDim, Size = UDim2.fromOffset(w, 1), Position = UDim2.fromOffset((5 - w) / 2, i - 1) }, a)
    end
    return a
end

-- Keybind core. Used inline on a toggle row and by the standalone AddKeybind.
local function bindCore(row, o, rightOffset, listName, parentToggle)
    local ctrl = newCtrl("keybind", o, row)
    local rec = {
        ctrl = ctrl, key = toKey(o.Default), mode = MODE_ALIAS[o.Mode] or o.Mode or "On hotkey",
        -- NoList binds (e.g. the menu key) never appear in the hotkey list.
        listName = if o.NoList then nil else listName,
        parent = parentToggle, held = false, toggled = false,
    }
    if not table.find(MODES, rec.mode) then rec.mode = "On hotkey" end
    local btn = text("TextButton", {
        -- gamesense draws hotkeys in a tiny font; 9px is the smallest that stays legible here.
        Text = "[" .. keyLabel(rec.key) .. "]", TextColor3 = C.textDim, AutoButtonColor = false, TextSize = 9,
        AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 0, 16),
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -rightOffset, 0, 0), ZIndex = 3,
    }, row)

    local function computeActive()
        local m = rec.mode
        if m == "Always on" then return true end
        if rec.key == nil then return false end
        if m == "On hotkey" then return rec.held end
        if m == "Off hotkey" then return not rec.held end
        return rec.toggled
    end
    local function update()
        local a = computeActive()
        if a ~= ctrl.active then
            ctrl.active = a
            fire(o.OnActive, a)
        end
        refreshHotkeys()
    end
    rec.update = update
    ctrl.active = false
    ctrl.value = keyName(rec.key)

    local function paint()
        btn.Text = (State.capturing == rec) and "[...]" or ("[" .. keyLabel(rec.key) .. "]")
    end
    rec.paint = paint

    function rec.setKey(k, silent)
        rec.key = k
        rec.held, rec.toggled = false, false
        ctrl.value = keyName(k)
        paint()
        update()
        if not silent then fire(o.Callback, ctrl.value) end
    end

    function ctrl:Set(v, silent)
        if type(v) == "table" then
            local m = v.mode or v.Mode
            if m then rec.mode = MODE_ALIAS[m] or m end
            v = v.key or v.Key
        end
        rec.setKey(toKey(v), silent)
    end
    function ctrl:GetMode() return rec.mode end
    function ctrl:SetMode(m)
        m = MODE_ALIAS[m] or m
        if not table.find(MODES, m) then return end
        rec.mode = m
        rec.toggled = false
        update()
    end
    function ctrl:IsActive() return ctrl.active == true end

    on(btn.Activated, function()
        if State.capturing == rec then return end
        local prev = State.capturing
        State.capturing = rec
        if prev then prev.paint() end
        closePopup()
        paint()
    end)
    on(btn.MouseButton2Click, function()
        local owner = btn
        if State.popup and State.popup.owner == owner then closePopup(); return end
        local f = make("Frame", { BackgroundColor3 = C.list, Size = UDim2.fromOffset(92, #MODES * 18 + 2) }, Screens.overlay)
        stroke(f)
        for i, m in ipairs(MODES) do
            local item = text("TextButton", {
                Text = m, AutoButtonColor = false, BackgroundTransparency = 0, BackgroundColor3 = C.list,
                Size = UDim2.new(1, -2, 0, 18), Position = UDim2.fromOffset(1, 1 + (i - 1) * 18),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = (m == rec.mode) and C.accent or C.text,
            }, f, m == rec.mode)
            make("UIPadding", { PaddingLeft = UDim.new(0, 7) }, item)
            item.MouseEnter:Connect(function() tween(item, { BackgroundColor3 = C.listHover }) end)
            item.MouseLeave:Connect(function() tween(item, { BackgroundColor3 = C.list }) end)
            -- Popup-local signals connect directly: they die with the popup,
            -- so they must not pile up in State.conns.
            item.Activated:Connect(function()
                ctrl:SetMode(m)
                closePopup()
            end)
        end
        openPopup(f, owner)
        local p = mousePos()
        placePopup(f, p.X, p.Y + 2)
        expandPopup(f)
    end)

    table.insert(State.binds, rec)
    rec.update()
    return ctrl, btn
end

local HUE_SEQ = (function()
    local k = {}
    for i = 0, 6 do table.insert(k, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i / 6) % 1, 1, 1))) end
    return ColorSequence.new(k)
end)()

-- Colour core: the 18x8 swatch plus its popup picker.
local function colorCore(row, o, rightOffset)
    local ctrl = newCtrl("color", o, row)
    local initial = typeof(o.Default) == "Color3" and o.Default or WHITE
    local h, s, v = initial:ToHSV()
    ctrl.value = initial
    local sw = make("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundColor3 = initial,
        Size = UDim2.fromOffset(15, 7), AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -rightOffset - 1, 0, 8), ZIndex = 3,
    }, row)
    stroke(sw)
    -- The reference swatch darkens top to bottom; this keeps it reading as a control.
    make("UIGradient", { Rotation = 90, Color = seq(WHITE, rgb(205, 205, 205)) }, sw)

    local picker -- refs into the open popup, if any
    local function repaint()
        sw.BackgroundColor3 = ctrl.value
        if picker then
            picker.sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            picker.dot.Position = UDim2.new(s, 0, 1 - v, 0)
            picker.bar.Position = UDim2.new(0, -1, h, 0)
        end
    end
    local function commit(silent)
        ctrl.value = Color3.fromHSV(h, s, v)
        repaint()
        if not silent then fire(o.Callback, ctrl.value) end
    end
    function ctrl:Set(c, silent)
        if typeof(c) ~= "Color3" then return end
        h, s, v = c:ToHSV()
        commit(silent)
    end

    on(sw.Activated, function()
        if State.popup and State.popup.owner == sw then closePopup(); return end
        local f = make("Frame", { BackgroundColor3 = C.list, Size = UDim2.fromOffset(180, 158) }, Screens.overlay)
        stroke(f)
        local sv = make("TextButton", { Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(4, 4), Size = UDim2.fromOffset(150, 150), BackgroundColor3 = Color3.fromHSV(h, 1, 1) }, f)
        stroke(sv)
        local w = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE }, sv)
        make("UIGradient", { Transparency = NumberSequence.new(0, 1) }, w)
        local b = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK }, sv)
        make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, b)
        local dot = make("Frame", { Size = UDim2.fromOffset(4, 4), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE, ZIndex = 3 }, sv)
        stroke(dot)
        local hue = make("TextButton", { Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(160, 4), Size = UDim2.fromOffset(16, 150), BackgroundColor3 = WHITE }, f)
        stroke(hue)
        make("UIGradient", { Rotation = 90, Color = HUE_SEQ }, hue)
        local bar = make("Frame", { Size = UDim2.new(1, 2, 0, 2), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = WHITE, ZIndex = 3 }, hue)
        stroke(bar)
        picker = { sv = sv, dot = dot, bar = bar }
        repaint()
        -- Press starts a drag that follows the mouse until release (State.drag
        -- is cleared on MouseButton1 InputEnded). Hue stops short of 1 so it
        -- never wraps back to red at the bottom edge.
        local function dragWith(target, apply)
            target.MouseButton1Down:Connect(function()
                State.drag = function(p)
                    local a, z = target.AbsolutePosition, target.AbsoluteSize
                    apply(math.clamp((p.X - a.X) / z.X, 0, 1), math.clamp((p.Y - a.Y) / z.Y, 0, 1))
                    commit()
                end
                State.drag(mousePos())
            end)
        end
        dragWith(sv, function(fx, fy) s, v = fx, 1 - fy end)
        dragWith(hue, function(_, fy) h = math.min(fy, 0.999) end)
        openPopup(f, sw, function() picker = nil end)
        local a = sw.AbsolutePosition
        placePopup(f, a.X + sw.AbsoluteSize.X - 180, a.Y + 12)
        expandPopup(f)
    end)
    return ctrl, sw
end

----------------------------------------------------------------
-- Section
----------------------------------------------------------------
local function buildSection(column, sectionName, tabName, window, layoutOrder)
    local gb = make("Frame", {
        BackgroundColor3 = C.group, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = layoutOrder,
        BorderSizePixel = 1, BorderMode = Enum.BorderMode.Inset, BorderColor3 = C.groupEdge,
    }, column)
    stroke(gb)
    -- The title cuts the top border; the gap behind it shows the page texture.
    local titleHolder = make("Frame", {
        BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 12), Position = UDim2.fromOffset(9, -9), ZIndex = 3,
    }, gb)
    texture(titleHolder, { ZIndex = 3 })
    local title = text("TextLabel", {
        Text = sectionName or "", AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 12), ZIndex = 4,
    }, titleHolder, true)
    make("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3) }, title)
    local list = make("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, gb)
    -- Checkbox column 19px in from the groupbox edge, inline items 17px from the right.
    make("UIPadding", {
        PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 19), PaddingRight = UDim.new(0, 17),
    }, list)
    -- 16px rows + 2px gap = gamesense's 18px checkbox pitch.
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, list)

    local section, order = { _frame = gb }, 0
    local nosave = window._nosave
    local function newRow(h)
        order += 1
        return make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, h), LayoutOrder = order }, list)
    end
    local function done(ctrl) return register(ctrl, sectionName, tabName, nosave) end
    local function labelAbove(row, name, risky, y)
        return text("TextLabel", {
            Text = name, Size = UDim2.new(1, -IND, 0, 12), Position = UDim2.fromOffset(IND, y or 0),
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = risky and C.risky or C.text,
        }, row)
    end

    function section:AddToggle(o)
        local row = newRow(16)
        -- 6px fill + 1px outline = the reference's 8px box.
        local box = make("Frame", { Size = UDim2.fromOffset(6, 6), Position = UDim2.fromOffset(1, 6), BackgroundColor3 = WHITE }, row)
        stroke(box)
        gradient(box, C.offTop, C.offBot)
        -- Checked fill and hover tint are overlays faded in and out, so the
        -- state change eases instead of snapping (gradients can't tween).
        local tint = tintLayer(box)
        local fill = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1 }, box)
        gradient(fill, C.accent, C.accentBot)
        text("TextLabel", {
            Text = o.Name or "", Position = UDim2.fromOffset(IND, 0), Size = UDim2.new(1, -IND - 50, 1, 0),
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = o.Risky and C.risky or C.text,
        }, row)
        local hit = make("TextButton", { Text = "", BackgroundTransparency = 1, AutoButtonColor = false, Size = UDim2.fromScale(1, 1), ZIndex = 2 }, row)
        local ctrl = newCtrl("toggle", o, row)
        ctrl.value = o.Default == true
        local hover = false
        local function paint(instant)
            local props = { fill = ctrl.value and 0 or 1, tint = (hover and not ctrl.value) and 0.85 or 1 }
            if instant then
                fill.BackgroundTransparency, tint.BackgroundTransparency = props.fill, props.tint
            else
                tween(fill, { BackgroundTransparency = props.fill })
                tween(tint, { BackgroundTransparency = props.tint })
            end
        end
        paint(true)
        function ctrl:Set(v, silent)
            self.value = v and true or false
            paint()
            refreshHotkeys()
            if not silent then fire(o.Callback, self.value) end
        end
        on(hit.Activated, function() ctrl:Set(not ctrl.value) end)
        on(hit.MouseEnter, function() hover = true; paint() end)
        on(hit.MouseLeave, function() hover = false; paint() end)
        done(ctrl)

        -- Inline attachments: colour swatch at the far right, hotkey left of it.
        local right = 0
        if type(o.Color) == "table" then
            local co = o.Color
            co.Name = co.Name or ((o.Name or "") .. " color")
            local cc = colorCore(row, co, right)
            ctrl.color = done(cc)
            right += 24
        end
        if type(o.Keybind) == "table" then
            local ko = o.Keybind
            ko.Name = ko.Name or ((o.Name or "") .. " key")
            local kc = bindCore(row, ko, right, ko.KeybindName or o.Name or ko.Name, ctrl)
            ctrl.keybind = done(kc)
        end
        return ctrl
    end

    function section:AddSlider(o)
        local hasName = o.Name ~= nil and o.Name ~= ""
        -- Reference rhythm: label 1px into the row, bar at 19px, 30px pitch;
        -- the value text hangs into the gap below.
        local top = hasName and 19 or 4
        local row = newRow(28)
        if hasName then labelAbove(row, o.Name, o.Risky, 1) end
        local min, max = tonumber(o.Min) or 0, tonumber(o.Max) or 100
        local decimals = tonumber(o.Decimals) or 0
        local suffix = o.Type or o.Suffix or ""
        -- 5px bar inside a 1px outline, outline flush with the label column.
        local bar = make("Frame", { BackgroundColor3 = WHITE, Position = UDim2.fromOffset(IND + 1, top), Size = UDim2.new(1, -IND - 1 - RPAD, 0, 5) }, row)
        stroke(bar)
        capWidth(bar)
        gradient(bar, C.barTop, C.barBot)
        local fill = make("Frame", { BackgroundColor3 = WHITE, Size = UDim2.fromScale(0, 1) }, bar)
        gradient(fill, C.accent, C.accentBot)
        local valueText = text("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 12),
            AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0, 0, 0, 1),
            TextStrokeTransparency = 0, TextStrokeColor3 = BLACK, ZIndex = 4,
        }, bar, true)
        local hit = make("TextButton", { Text = "", BackgroundTransparency = 1, AutoButtonColor = false, Position = UDim2.new(0, IND - 2, 0, top - 5), Size = UDim2.new(1, -IND - RPAD + 4, 0, 15), ZIndex = 5 }, row)
        capWidth(hit, 164)

        local ctrl = newCtrl("slider", o, row)
        local step = 10 ^ (-decimals)
        local function quantize(x)
            x = math.clamp(tonumber(x) or min, min, max)
            x = math.floor(x / step + 0.5) * step
            return tonumber(string.format("%." .. decimals .. "f", x))
        end
        -- The fill eases to a clicked or Set() value; while the mouse is
        -- dragging it tracks the cursor 1:1, since easing there reads as lag.
        local dragging = false
        local function paint(instant)
            local frac = (max > min) and (ctrl.value - min) / (max - min) or 0
            local size, pos = UDim2.fromScale(frac, 1), UDim2.new(frac, 0, 0, 1)
            if instant then
                fill.Size, valueText.Position = size, pos
            else
                tween(fill, { Size = size })
                tween(valueText, { Position = pos })
            end
            valueText.Text = string.format("%." .. decimals .. "f", ctrl.value) .. suffix
        end
        ctrl.value = quantize(o.Default or min)
        paint(true)
        local fromMouse
        function ctrl:Set(x, silent)
            local q = quantize(x)
            self.value = q
            paint(dragging and State.drag == fromMouse)
            if not silent then fire(o.Callback, q) end
        end
        function ctrl:SetRange(lo, hi, silent)
            min, max = tonumber(lo) or min, tonumber(hi) or max
            self:Set(self.value, silent)
        end
        fromMouse = function(p)
            local a, z = bar.AbsolutePosition, bar.AbsoluteSize
            local x = quantize(min + (max - min) * math.clamp((p.X - a.X) / z.X, 0, 1))
            if x ~= ctrl.value then ctrl:Set(x) end
            dragging = true
        end
        on(hit.MouseButton1Down, function()
            dragging = false
            State.drag = fromMouse
            fromMouse(mousePos())
        end)
        -- Keyboard: with the slider selected via Roblox UI navigation, Left/Right step it.
        State.selectSteps[hit] = function(dir) ctrl:Set(ctrl.value + dir * step) end
        return done(ctrl)
    end

    function section:AddDropdown(o)
        local hasName = o.Name ~= nil and o.Name ~= ""
        -- Box outline 16px below the label row's top, as in the reference.
        local top = hasName and 17 or 0
        local row = newRow(top + 21)
        if hasName then labelAbove(row, o.Name, o.Risky) end
        local values = o.Values or {}
        local multi = o.Multi == true
        local box = make("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = WHITE, Position = UDim2.fromOffset(IND + 1, top), Size = UDim2.new(1, -IND - 1 - RPAD, 0, 18) }, row)
        stroke(box)
        capWidth(box)
        gradient(box, C.ddTop, C.ddBot)
        local tint = tintLayer(box)
        local label = text("TextLabel", {
            Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -24, 1, 0),
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        }, box)
        arrow(box)

        local ctrl = newCtrl("dropdown", o, row)
        local function selectedSet()
            local set = {}
            if multi then for _, x in ipairs(ctrl.value) do set[x] = true end else set[ctrl.value] = true end
            return set
        end
        local function paint()
            if multi then
                label.Text = (#ctrl.value > 0) and table.concat(ctrl.value, ", ") or "-"
            else
                label.Text = ctrl.value ~= nil and tostring(ctrl.value) or "-"
            end
        end
        if multi then
            ctrl.value = {}
            if type(o.Default) == "table" then for _, x in ipairs(o.Default) do table.insert(ctrl.value, x) end end
        else
            ctrl.value = o.Default
            if ctrl.value == nil then ctrl.value = values[1] end
        end
        paint()
        local function emit(silent)
            if silent then return end
            if multi then
                local copy = table.clone(ctrl.value)
                fire(o.Callback, copy)
            else
                fire(o.Callback, ctrl.value)
            end
        end
        function ctrl:Set(x, silent)
            if multi then
                local list = {}
                if type(x) == "table" then for _, y in ipairs(x) do table.insert(list, y) end end
                self.value = list
            else
                self.value = x
            end
            paint()
            emit(silent)
        end
        function ctrl:SetValues(list)
            values = list or {}
            if State.popup and State.popup.owner == box then closePopup() end
        end
        function ctrl:GetValues() return values end

        on(box.MouseEnter, function() tween(tint, { BackgroundTransparency = HOVER_T }) end)
        on(box.MouseLeave, function() tween(tint, { BackgroundTransparency = 1 }) end)
        on(box.Activated, function()
            if State.popup and State.popup.owner == box then closePopup(); return end
            local shown = math.min(#values, 8)
            local f = make("ScrollingFrame", {
                BackgroundColor3 = C.list, Size = UDim2.fromOffset(box.AbsoluteSize.X, math.max(shown, 1) * 20 + 2),
                CanvasSize = UDim2.fromOffset(0, #values * 20 + 2), ScrollBarThickness = (#values > 8) and 3 or 0,
                ScrollBarImageColor3 = C.edge, ScrollingDirection = Enum.ScrollingDirection.Y,
                ElasticBehavior = Enum.ElasticBehavior.Never,
            }, Screens.overlay)
            stroke(f)
            local set = selectedSet()
            local items = {}
            local function restyle()
                set = selectedSet()
                for val, it in pairs(items) do
                    local sel = set[val] == true
                    it.TextColor3 = sel and C.accent or C.text
                    it.FontFace = sel and Fonts.bold or Fonts.regular
                    Fonts.objs[it] = sel
                end
            end
            for i, val in ipairs(values) do
                local it = text("TextButton", {
                    Text = tostring(val), AutoButtonColor = false, BackgroundTransparency = 0, BackgroundColor3 = C.list,
                    Size = UDim2.new(1, -2, 0, 20), Position = UDim2.fromOffset(1, 1 + (i - 1) * 20),
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                }, f)
                make("UIPadding", { PaddingLeft = UDim.new(0, 8) }, it)
                items[val] = it
                it.MouseEnter:Connect(function() tween(it, { BackgroundColor3 = C.listHover }) end)
                it.MouseLeave:Connect(function() tween(it, { BackgroundColor3 = C.list }) end)
                -- Multi-select keeps the list open and toggles membership;
                -- single-select closes it and commits the pick.
                it.Activated:Connect(function()
                    if multi then
                        local idx = table.find(ctrl.value, val)
                        if idx then
                            table.remove(ctrl.value, idx)
                        else
                            table.insert(ctrl.value, val)
                        end
                        paint()
                        restyle()
                        emit(false)
                    else
                        closePopup()
                        ctrl:Set(val)
                    end
                end)
            end
            if #values == 0 then
                text("TextLabel", { Text = "-", TextColor3 = C.textDim, Size = UDim2.new(1, 0, 0, 20) }, f)
            end
            restyle()
            openPopup(f, box)
            local a = box.AbsolutePosition
            placePopup(f, a.X, a.Y + box.AbsoluteSize.Y + 1)   -- outlines meet under the box
            expandPopup(f)
        end)
        return done(ctrl)
    end

    function section:AddTextbox(o)
        local hasName = o.Name ~= nil and o.Name ~= ""
        local top = hasName and 17 or 0   -- same geometry as a dropdown
        local row = newRow(top + 21)
        if hasName then labelAbove(row, o.Name, o.Risky) end
        local frame = make("Frame", { BackgroundColor3 = WHITE, Position = UDim2.fromOffset(IND + 1, top), Size = UDim2.new(1, -IND - 1 - RPAD, 0, 18) }, row)
        stroke(frame)
        capWidth(frame)
        gradient(frame, C.boxBot, C.boxBot)
        local tb = text("TextBox", {
            Text = tostring(o.Default or ""), PlaceholderText = o.Placeholder or "",
            PlaceholderColor3 = C.textDim, ClearTextOnFocus = false,
            Position = UDim2.fromOffset(7, 0), Size = UDim2.new(1, -14, 1, 0),
            TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true,
        }, frame)
        local ctrl = newCtrl("textbox", o, row)
        ctrl.value = tb.Text
        function ctrl:Set(v, silent)
            self.value = tostring(v or "")
            tb.Text = self.value
            if not silent then fire(o.Callback, self.value) end
        end
        on(tb.FocusLost, function()
            if tb.Text ~= ctrl.value then ctrl:Set(tb.Text) end
        end)
        ctrl.box = tb
        return done(ctrl)
    end

    function section:AddKeybind(o)
        local row = newRow(16)
        text("TextLabel", {
            Text = o.Name or "", Position = UDim2.fromOffset(IND, 0), Size = UDim2.new(1, -IND - 50, 1, 0),
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = o.Risky and C.risky or C.text,
        }, row)
        local ctrl = bindCore(row, o, 0, o.KeybindName or o.Name or "", nil)
        return done(ctrl)
    end

    function section:AddColorPicker(o)
        local row = newRow(16)
        text("TextLabel", {
            Text = o.Name or "", Position = UDim2.fromOffset(IND, 0), Size = UDim2.new(1, -IND - 30, 1, 0),
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)
        local ctrl = colorCore(row, o, 0)
        return done(ctrl)
    end

    function section:AddButton(o)
        local row = newRow(31)
        -- The gradient lives on a separate frame: a UIGradient on the button
        -- itself would tint its text too, which made the label near-invisible.
        -- 23px face + outline = the reference's 25px button, 4px above and below.
        local face = make("Frame", {
            BackgroundColor3 = WHITE, Position = UDim2.fromOffset(IND + 1, 4), Size = UDim2.new(1, -IND - 1 - RPAD, 0, 23),
            BorderSizePixel = 1, BorderMode = Enum.BorderMode.Inset, BorderColor3 = rgb(50, 50, 50),
        }, row)
        stroke(face)
        capWidth(face)
        gradient(face, C.boxTop, C.boxBot)
        local tint = tintLayer(face)
        local b = text("TextButton", {
            Text = o.Name or "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), ZIndex = 2,
            TextColor3 = o.Risky and C.risky or C.text,
        }, face)
        -- Hover lightens, press darkens: distinct states, eased.
        local function setTint(color, t) tween(tint, { BackgroundColor3 = color, BackgroundTransparency = t }) end
        on(b.MouseEnter, function() setTint(WHITE, HOVER_T) end)
        on(b.MouseLeave, function() setTint(WHITE, 1) end)
        on(b.MouseButton1Down, function() setTint(BLACK, PRESS_T) end)
        on(b.MouseButton1Up, function() setTint(WHITE, HOVER_T) end)
        on(b.Activated, function() fire(o.Callback) end)
        local ctrl = newCtrl("button", o, row)
        function ctrl:Set() end
        function ctrl:Get() end
        return done(ctrl)
    end

    function section:AddLabel(o)
        order += 1
        local l = text("TextLabel", {
            Text = o.Name or o.Text or "", TextWrapped = true, LayoutOrder = order,
            Size = UDim2.new(1, -IND, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
        }, list)
        make("UIPadding", { PaddingLeft = UDim.new(0, IND) }, l)
        local ctrl = newCtrl("label", o, l)
        ctrl.value = l.Text
        function ctrl:Set(v)
            self.value = tostring(v)
            l.Text = self.value
        end
        return done(ctrl)
    end

    return section
end

----------------------------------------------------------------
-- config persistence
----------------------------------------------------------------
local function encodeValue(ctrl)
    local v = ctrl.value
    if ctrl.kind == "color" then return { c = v:ToHex() } end
    if ctrl.kind == "keybind" then return { key = v, mode = ctrl:GetMode() } end
    if ctrl.kind == "dropdown" and type(v) == "table" then return { list = v } end
    return v
end
local function decodeValue(ctrl, raw)
    if ctrl.kind == "color" then return type(raw) == "table" and raw.c and Color3.fromHex(raw.c) or nil end
    if ctrl.kind == "dropdown" and type(raw) == "table" then return raw.list end
    return raw
end

----------------------------------------------------------------
-- Window
----------------------------------------------------------------
-- Tab column is 72px plus a black and a grey edge line; tabs start 8px below the bar.
local TAB_W, TAB_H, TAB_TOP = 74, 64, 8
local MIN_W, MIN_H = 520, 420

function Lib.new(opts)
    opts = opts or {}
    Lib._name = opts.Name or "skeet-ui"
    ensureScreens()
    if fontsCached() then pcall(loadVerdana) end

    -- Reference width; height raised from the capture's 564 so nine tabs
    -- (rage..config plus one extra) fit without the config icon clipping.
    local size = opts.Size or Vector2.new(669, 620)
    local vp = workspace.CurrentCamera.ViewportSize
    local root = make("Frame", {
        BackgroundColor3 = C.outline, Size = UDim2.fromOffset(size.X, size.Y),
        Position = UDim2.fromOffset(math.floor((vp.X - size.X) / 2), math.floor((vp.Y - size.Y) / 2)),
    }, Screens.main)
    -- Border rings from the reference, outside in: 12, 60, 40x3, 60, 12.
    local content = layered(root, { { C.edge, 1 }, { C.bevel, 1 }, { C.edge, 3 }, { C.outline, 1 }, { C.bg, 1 } })
    texture(content, { ZIndex = 0 })
    rainbowBar(content)
    local tabCol = make("Frame", { BackgroundColor3 = C.tabs, Position = UDim2.fromOffset(0, BAR_H), Size = UDim2.new(0, TAB_W, 1, -BAR_H) }, content)
    make("Frame", { BackgroundColor3 = C.tabEdge, Position = UDim2.new(1, -2, 0, 0), Size = UDim2.new(0, 1, 1, 0), ZIndex = 2 }, tabCol)
    make("Frame", { BackgroundColor3 = C.tabLine, Position = UDim2.new(1, -1, 0, 0), Size = UDim2.new(0, 1, 1, 0), ZIndex = 2 }, tabCol)
    local tabList = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, TAB_TOP), Size = UDim2.new(1, 0, 1, -TAB_TOP), ZIndex = 3 }, tabCol)
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, tabList)
    local pages = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(TAB_W, BAR_H), Size = UDim2.new(1, -TAB_W, 1, -BAR_H), ClipsDescendants = true }, content)
    local grip = make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(12, 12), ZIndex = 10 }, root)
    -- Modal frees the cursor in first-person games while the menu is open.
    local modal = make("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 0), Modal = true }, root)

    local Window = { _frame = root, screen = Screens.main, visible = true, tabs = {}, _nosave = false }
    Lib._window = Window
    Lib.screen = Screens.main
    Genv.skeet_ui_controls = Registry
    Genv.aether_ui_controls = Registry
    local current

    -- Tab switch fade: a page-coloured cover over the pages area starts opaque
    -- and fades out, so the new page eases in without a CanvasGroup (which
    -- would re-rasterise and soften all the page text).
    local cover = texture(pages, { BackgroundTransparency = 1, ImageTransparency = 1, ZIndex = 20 })
    local function selectTab(tab)
        if current == tab then return end
        closePopup()
        local first = current == nil
        if current then
            current.page.Visible = false
            current.paint(false)
        end
        current = tab
        tab.page.Visible = true
        tab.paint(true)
        if not first and not reducedMotion() then
            cover.BackgroundTransparency, cover.ImageTransparency = 0, 0
            tween(cover, { BackgroundTransparency = 1, ImageTransparency = 1 })
        end
    end

    function Window:AddMenu(mopts)
        mopts = mopts or {}
        local tab = { name = mopts.Name or ("Tab " .. (#self.tabs + 1)), columns = {}, boxes = {}, n = 0 }
        local btn = make("TextButton", {
            Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
            Size = UDim2.new(0, TAB_W, 0, TAB_H), LayoutOrder = #self.tabs + 1, ZIndex = 3,
        }, tabList)
        -- Selected tab: page-textured plate covering the column edge, with a
        -- black + grey line pair above and below (as in the reference).
        local plate = texture(btn, { BackgroundTransparency = 1, ImageTransparency = 1, ZIndex = 3 })
        local lines = {}
        for _, spec in ipairs({ { C.tabEdge, 0 }, { C.tabLine, 1 }, { C.tabLine, -2 }, { C.tabEdge, -1 } }) do
            local y = spec[2] >= 0 and UDim2.fromOffset(0, spec[2]) or UDim2.new(0, 0, 1, spec[2])
            table.insert(lines, make("Frame", { BackgroundColor3 = spec[1], BackgroundTransparency = 1, Position = y, Size = UDim2.new(1, 0, 0, 1), ZIndex = 4 }, btn))
        end
        local key = mopts.Icon and (ICON_ALIAS[mopts.Icon] or mopts.Icon)
        local image = mopts.Image or ICONS[key] or ((type(mopts.Icon) == "string" and mopts.Icon:find("^rbxasset")) and mopts.Icon or nil)
        local fromA = ICON_FROM_A[key] == true
        local glyph
        if image then
            glyph = make("ImageLabel", {
                BackgroundTransparency = 1, Image = image, ScaleType = Enum.ScaleType.Fit,
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                -- The icon images carry transparent padding; 62px draws the glyph
                -- at the reference's ~37px.
                Size = UDim2.fromOffset(62, 62), ZIndex = 5,
            }, btn)
        else
            -- No icon given: the tab's first letter keeps it identifiable.
            glyph = text("TextLabel", {
                Text = tab.name:sub(1, 1):upper(), TextSize = 22,
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(44, 44), ZIndex = 5,
            }, btn, true)
        end
        local hover = false
        function tab.paint(active)
            local col
            if active then col = fromA and WHITE or rgb(210, 210, 210)
            elseif hover then col = fromA and rgb(170, 170, 170) or rgb(150, 150, 150)
            else col = fromA and rgb(105, 105, 105) or rgb(90, 90, 90) end
            -- Icon brightness and the selected-tab plate ease between states.
            tween(glyph, glyph:IsA("ImageLabel") and { ImageColor3 = col } or { TextColor3 = col })
            local t = active and 0 or 1
            tween(plate, { BackgroundTransparency = t, ImageTransparency = t })
            for _, l in ipairs(lines) do tween(l, { BackgroundTransparency = t }) end
        end
        on(btn.MouseEnter, function() hover = true; tab.paint(current == tab) end)
        on(btn.MouseLeave, function() hover = false; tab.paint(current == tab) end)
        on(btn.Activated, function() selectTab(tab) end)
        tab.button = btn

        tab.page = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false }, pages)
        local function column(side)
            local sf = make("ScrollingFrame", {
                BackgroundTransparency = 1,
                -- Groupbox edges sit ~21px in from the page on every side.
                Position = side == "Left" and UDim2.fromOffset(21, 14) or UDim2.new(0.5, 9, 0, 14),
                Size = UDim2.new(0.5, -30, 1, -28),
                CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ScrollBarThickness = 3, ScrollBarImageColor3 = rgb(65, 65, 65),
                VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
                ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.Never,
            }, tab.page)
            make("UIPadding", { PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 2), PaddingLeft = UDim.new(0, 1), PaddingRight = UDim.new(0, 1) }, sf)
            make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 18) }, sf)
            on(sf:GetPropertyChangedSignal("CanvasPosition"), closePopup)
            return sf
        end
        tab.columns.Left, tab.columns.Right = column("Left"), column("Right")

        local window = self
        local T = {}
        function T:AddSection(sopts)
            sopts = sopts or {}
            -- A third "center" position isn't part of the two-column layout; it folds left.
            local side = (tostring(sopts.Position or sopts.Side or "left"):lower() == "right") and "Right" or "Left"
            tab.n += 1
            local s = buildSection(tab.columns[side], sopts.Name, tab.name, window, tab.n)
            table.insert(tab.boxes, s._frame)
            return s
        end
        function T:Select() selectTab(tab) end
        T._tab = tab
        table.insert(self.tabs, tab)
        if not current then selectTab(tab) else tab.paint(false) end
        -- Grow the window if the tab column would run past the bottom border
        -- (14px of border rings + bar + top gap + tabs + 8px below the last).
        local needed = 14 + BAR_H + TAB_TOP + #self.tabs * TAB_H + 8
        if root.Size.Y.Offset < needed then
            root.Size = UDim2.fromOffset(root.Size.X.Offset, needed)
        end
        return T
    end

    local savedIcon
    function Window:SetVisible(v)
        v = v == true
        self.visible = v
        root.Visible = v
        modal.Visible = v
        if not v then
            closePopup()
            if State.capturing then local r = State.capturing; State.capturing = nil; r.paint() end
            if savedIcon ~= nil then UIS.MouseIconEnabled = savedIcon; savedIcon = nil end
        else
            savedIcon = UIS.MouseIconEnabled
        end
        refreshHotkeys()
    end
    function Window:Toggle() self:SetVisible(not self.visible) end
    State.restoreMouse = function()
        if savedIcon ~= nil then UIS.MouseIconEnabled = savedIcon; savedIcon = nil end
    end
    savedIcon = UIS.MouseIconEnabled
    -- Some games hide the cursor every frame; keep it shown while the menu is up.
    on(RunService.RenderStepped, function()
        if Window.visible and not UIS.MouseIconEnabled then UIS.MouseIconEnabled = true end
    end)

    ----------------------------------------------------------------
    -- config tab
    ----------------------------------------------------------------
    function Window:SaveConfig(path)
        local data = { version = 1, values = {} }
        for _, c in ipairs(Saveable) do data.values[c.id] = encodeValue(c) end
        writefile(path, HttpService:JSONEncode(data))
    end
    function Window:LoadConfig(path)
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
        if not ok or type(data) ~= "table" or type(data.values) ~= "table" then return false end
        for _, c in ipairs(Saveable) do
            local raw = data.values[c.id]
            if raw ~= nil then
                local v = decodeValue(c, raw)
                if v ~= nil then pcall(function() c:Set(v) end) end
            end
        end
        return true
    end

    function Window:AddConfigTab(o)
        o = o or {}
        local folder = o.Folder or ((Lib._name:gsub("%.lua$", "")) .. "/configs")
        if not isfolder(folder) then makefolder(folder) end
        local function names()
            local out = {}
            for _, p in ipairs(listfiles(folder)) do
                local n = p:gsub("\\", "/"):match("([^/]+)%.json$")
                if n then table.insert(out, n) end
            end
            table.sort(out)
            return out
        end
        local function pathOf(n) return folder .. "/" .. n .. ".json" end
        local autoPath = folder .. "/autoload.txt"

        self._nosave = true
        local tab = self:AddMenu({ Name = o.Name or "Config", Icon = "config" })
        local presets = tab:AddSection({ Name = "Presets", Position = "left" })
        local nameBox = presets:AddTextbox({ Name = "Config name", Placeholder = "name" })
        local list = presets:AddDropdown({ Name = "Configs", Values = names() })
        local function chosen()
            local typed = nameBox:Get()
            if typed ~= nil and typed ~= "" then return (typed:gsub("[^%w%-_ ]", "")) end
            return list:Get()
        end
        local function refresh()
            local n = names()
            list:SetValues(n)
            if not table.find(n, list:Get() or "") then list:Set(n[1], true) end
        end
        presets:AddButton({ Name = "Save", Callback = function()
            local n = chosen()
            if not n or n == "" then notify(Lib._name, "type a config name first"); return end
            self:SaveConfig(pathOf(n))
            refresh()
            list:Set(n, true)
            notify(Lib._name, "saved " .. n)
        end })
        presets:AddButton({ Name = "Load", Callback = function()
            local n = list:Get()
            if not n or not isfile(pathOf(n)) then notify(Lib._name, "no config selected"); return end
            if self:LoadConfig(pathOf(n)) then notify(Lib._name, "loaded " .. n) else notify(Lib._name, "could not read " .. n) end
        end })
        presets:AddButton({ Name = "Delete", Callback = function()
            local n = list:Get()
            if not n or not isfile(pathOf(n)) then notify(Lib._name, "no config selected"); return end
            delfile(pathOf(n))
            refresh()
            notify(Lib._name, "deleted " .. n)
        end })
        presets:AddButton({ Name = "Refresh", Callback = refresh })
        local auto = isfile(autoPath) and readfile(autoPath) or ""
        presets:AddToggle({ Name = "Autoload selected", Default = auto ~= "", Callback = function(v)
            if v then
                local n = list:Get()
                if n then writefile(autoPath, n) end
            elseif isfile(autoPath) then
                delfile(autoPath)
            end
        end })

        local menu = tab:AddSection({ Name = "Menu", Position = "right" })
        -- The menu key is plumbing, not a feature bind: NoList keeps it out of
        -- the hotkey list. A menu with no key could never be reopened, so
        -- clearing it (or binding a mouse button) falls back to Insert.
        local function setMenuKey(k)
            local kc = toKey(k)
            if kc and kc.EnumType == Enum.KeyCode then
                Lib.toggleKey = kc
            else
                Lib.toggleKey = Enum.KeyCode.Insert
            end
        end
        menu:AddKeybind({
            Name = "Menu key", Default = Lib.toggleKey, Mode = "Toggle",
            NoList = true, Callback = setMenuKey,
        })
        menu:AddToggle({ Name = "Watermark", Default = Hud.watermarkOn, Callback = function(v)
            Hud.watermarkOn = v
            if Hud.mark then Hud.mark.Visible = v end
        end })
        menu:AddToggle({ Name = "Hotkey list", Default = Hud.hotkeysOn, Callback = function(v)
            Hud.hotkeysOn = v
            refreshHotkeys()
        end })
        menu:AddButton({ Name = "Unload", Callback = function()
            if o.OnUnload then fire(o.OnUnload) else Lib:Unload() end
        end })
        self._nosave = false

        if auto ~= "" and isfile(pathOf(auto)) then
            list:Set(auto, true)
            task.defer(function()
                if State.alive and self:LoadConfig(pathOf(auto)) then notify(Lib._name, "autoloaded " .. auto) end
            end)
        end
        return tab
    end

    ----------------------------------------------------------------
    -- input: drag, resize, popups, key capture, binds, menu toggle
    ----------------------------------------------------------------
    local function overInteractive(p)
        if current then
            for _, b in ipairs(current.boxes) do if inside(b, p) then return true end end
        end
        for _, t in ipairs(Window.tabs) do if inside(t.button, p) then return true end end
        return false
    end

    on(UIS.InputBegan, function(input, gpe)
        local t = input.UserInputType
        local typing = UIS:GetFocusedTextBox() ~= nil

        -- key capture for a hotkey button
        local cap = State.capturing
        if cap then
            local k
            if t == Enum.UserInputType.Keyboard then
                if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
                    k = false
                else
                    k = input.KeyCode
                end
            elseif MOUSE_TO_NAME[t] then
                k = t
            end
            if k ~= nil then
                State.capturing = nil
                cap.setKey(k or nil)
                return
            end
        end

        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.MouseButton2 then
            local p = mousePos()
            local pop = State.popup
            if pop and not inside(pop.frame, p) and not inside(pop.owner, p) then closePopup() end
            if t == Enum.UserInputType.MouseButton1 and Window.visible and not State.popup then
                if inside(grip, p) then
                    local start, startSize = p, root.AbsoluteSize
                    local minH = math.max(MIN_H, TAB_TOP + #Window.tabs * TAB_H + 24)
                    State.drag = function(q)
                        local d = q - start
                        root.Size = UDim2.fromOffset(math.max(MIN_W, startSize.X + d.X), math.max(minH, startSize.Y + d.Y))
                    end
                elseif inside(root, p) and not overInteractive(p) then
                    -- root's Position is offset-only, in the main screen's own space.
                    local start, startPos = p, Vector2.new(root.Position.X.Offset, root.Position.Y.Offset)
                    State.drag = function(q)
                        local d = q - start
                        root.Position = UDim2.fromOffset(startPos.X + d.X, startPos.Y + d.Y)
                    end
                elseif Hud.list and Hud.list.Visible and inside(Hud.list, p) then
                    local start, startPos = p, Hud.list.AbsolutePosition
                    State.drag = function(q)
                        local d = q - start
                        Hud.list.Position = UDim2.fromOffset(startPos.X + d.X, startPos.Y + d.Y)
                    end
                end
            end
        end

        if t == Enum.UserInputType.Keyboard then
            if input.KeyCode == Enum.KeyCode.Escape and State.popup then closePopup() end
            local sel = GuiService.SelectedObject
            local stepFn = sel and State.selectSteps[sel]
            if stepFn and (input.KeyCode == Enum.KeyCode.Left or input.KeyCode == Enum.KeyCode.Right) then
                stepFn(input.KeyCode == Enum.KeyCode.Right and 1 or -1)
            end
            if not typing and input.KeyCode == Lib.toggleKey then Window:Toggle() end
        end

        -- hotkey state
        if t == Enum.UserInputType.Keyboard and typing then return end
        for _, b in ipairs(State.binds) do
            if inputMatches(b.key, input) then
                b.held = true
                if b.mode == "Toggle" then b.toggled = not b.toggled end
                b.update()
            end
        end
    end)

    on(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then State.drag = nil end
        for _, b in ipairs(State.binds) do
            if b.held and inputMatches(b.key, input) then
                b.held = false
                b.update()
            end
        end
    end)

    on(UIS.InputChanged, function(input)
        if State.drag and input.UserInputType == Enum.UserInputType.MouseMovement then
            State.drag(mousePos())
        end
    end)

    buildHud()
    if not fontsCached() then
        task.spawn(function()
            local ok, err = pcall(loadVerdana)
            if not ok then warn("[skeet-ui] Verdana unavailable, using Arial: " .. tostring(err)) end
        end)
    end
    return Window
end

----------------------------------------------------------------
-- teardown
----------------------------------------------------------------
local function teardown()
    if not State.alive then return end
    State.alive = false
    closePopup()
    for _, c in ipairs(State.conns) do pcall(function() c:Disconnect() end) end
    table.clear(State.conns)
    if State.restoreMouse then pcall(State.restoreMouse) end
    for _, g in ipairs(State.guis) do pcall(function() g:Destroy() end) end
    table.clear(State.guis)
end
Genv.skeet_ui_teardown = teardown

function Lib.Unload(self)
    teardown()
    Genv.skeet_ui_teardown = nil
    if Genv.aether_ui_controls == Registry then Genv.aether_ui_controls = nil end
    Genv.skeet_ui_controls = nil
end

return Lib
