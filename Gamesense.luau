--!nocheck
-- # Gamesense UI
--
-- The gamesense menu for Roblox executors: same sizes, colours, widgets and input rules as the original.
-- One file, no dependencies.
--
-- ## Setup
--
-- 1. Put `Gamesense.luau` in your executor's `workspace` folder.
-- 2. Optional, for the real font: copy `verdana.ttf` and `verdanab.ttf` from `C:\Windows\Fonts` into
--    `workspace/Gamesense/`. Without them the menu uses Arimo.
-- 3. Optional, for tab icons: an icon font in `workspace/icons/<set>/` (`<set>-1.ttf` + `<set>-1.codepoints.json`).
--    Without it a tab shows the first letter of its name.
--
-- local GS = loadstring(readfile("Gamesense.luau"))()
-- local menu = GS.new({ ToggleKey = Enum.KeyCode.Insert })
--
-- Running the script again replaces the old menu. `menu:Unload()` removes it.
--
-- ## Menu
--
-- `GS.new(options)`:
--
-- | option | default | |
-- |---|---|---|
-- | `ToggleKey` | `Enum.KeyCode.Insert` | key that opens / closes the menu |
-- | `Parent` | gethui, else CoreGui | where the ScreenGui goes (use PlayerGui in games that scan CoreGui) |
-- | `GuiName` | `"Gamesense"` | name of the ScreenGui |
-- | `ConfigFolder` | `"Gamesense"` | workspace folder for saved configs |
--
-- | method | |
-- |---|---|
-- | `menu:Tab({ Name, Icon })` | a sidebar tab; `Icon = "set:name"` from an icon font |
-- | `menu:SelectTab(tab)` | show a tab |
-- | `menu:Toggle()` / `menu:SetOpen(open)` | open or close (150 ms fade) |
-- | `menu:SetToggleKey(key)` | change the open / close key |
-- | `menu:SetColor(color3)` | menu accent colour |
-- | `menu:SetDPI(scale)` | `"100%"` .. `"200%"` (list in `GS.DPI`) |
-- | `menu:LockLayout(locked)` | stop groupboxes from being dragged / resized |
-- | `menu:ResetLayout()` | groupboxes back to their start positions |
-- | `menu:Save(name)` / `menu:Load(name)` / `menu:Delete(name)` | configs in the config folder |
-- | `menu:Configs()` | names of the saved configs |
-- | `menu:GetConfig()` / `menu:ApplyConfig(table)` | the config as a table |
-- | `menu:Connect(signal, fn)` | connect your own signal: returns the connection, removed by Unload, errors go to `menu.LastError` |
-- | `menu:Unload()` | remove the menu and its input handlers |
--
-- `menu.Flags[flag]` holds the current value of every element with a `Flag`. `menu.OnChanged = function(flag) end`
-- runs after any flagged value changes. `menu.LastError` keeps the first error raised inside the menu or inside
-- your callbacks; nothing is ever printed to the console.
--
-- ## Groupboxes
--
-- local tab = menu:Tab({ Name = "Misc", Icon = "tabler:settings" })
-- local left = tab:Groupbox({ Name = "Miscellaneous", X = 0, W = 12, Y = 0, H = 24 })
-- local topRight = tab:Groupbox({ Name = "Movement", X = 12, W = 12, Y = 0, H = 12 })
-- local bottomRight = tab:Groupbox({ Name = "Settings", X = 12, W = 12, Y = 12, H = 12 })
--
-- The tab area is a grid of 24 x 24 blocks: `X` / `Y` are the top-left block, `W` / `H` the size in blocks.
-- `Movable = false` pins a groupbox. A groupbox scrolls when its content is taller than the box.
--
-- ## Elements
--
-- Every element takes `Name`, `Flag` (saves it in configs), `Callback`, `Visible = false`, `Enabled = false`
-- and `Save = false` (keeps a flagged value out of configs).
--
-- local enabled = left:Checkbox({ Name = "Enabled", Default = true, Flag = "enabled", Callback = function(on) end })
-- left:Checkbox({ Name = "Risky feature", Color = GS.Risky })
-- left:Label({ Name = "Some text" })
-- left:Slider({ Name = "Field of view", Min = 60, Max = 120, Default = 90, Unit = "°", Flag = "fov" })
-- left:Slider({ Name = "Hit chance", Min = 0, Max = 100, Default = 0, Unit = "%", Tips = { [0] = "Off" } })
-- left:Slider({ Name = "Smoothing", Min = 0, Max = 100, Default = 25, Step = 0.1 })
-- left:Combo({ Name = "Mode", Items = { "Off", "Low", "High" }, Default = "Low" })
-- left:Multiselect({ Name = "Parts", Items = { "Head", "Chest", "Legs" }, Default = { "Head" } })
-- left:Button({ Name = "Reset", Callback = function() end })
-- left:Listbox({ Items = { "One", "Two", "Three" }, Height = 126, Search = true })
-- left:Textbox({ Default = "name" })
--
-- - Slider values are whole numbers between `Min` and `Max`. `Step` scales only the shown number (`Step = 0.1`
--   shows 25 as "2.5"), `Unit` is appended, `Tips` replaces the text for chosen values.
-- - A Combo's value is the item text; a Multiselect's value is a list of item texts.
-- - A Textbox and a Listbox search take up to 63 characters.
-- - Config names are plain file names: no `/ \ : * ? " < > |` and no `..`; Save / Load / Delete return
--   `false, error` otherwise.
--
-- ### Hotkeys and colour pickers
--
-- They sit on the right side of a row (a checkbox, label or any element):
--
-- enabled:Hotkey({ Default = Enum.KeyCode.F, Mode = "On hotkey", Flag = "enabled_key", Callback = function(active) end })
-- left:Checkbox({ Name = "Glow" }):ColorPicker({ Default = Color3.fromRGB(255, 0, 0), Alpha = 1, Flag = "glow_color" })
-- left:Label({ Name = "Menu color" }):ColorPicker({ Default = menu.accent, MenuColor = true })
--
-- - Hotkey modes: `"Always on"`, `"On hotkey"` (while held), `"Toggle"`, `"Off hotkey"` (on unless held).
--   Click the `[KEY]` text and press a key or mouse button to bind it (Escape clears); right-click for the mode.
--   `hotkey:IsActive()` tells whether it is on now; `KeyChanged = function(key) end` runs when the key changes.
-- - Colour picker: click the swatch for the picker, right-click for Copy / Paste. `Callback(color, alpha)`.
--   `MenuColor = true` makes it drive the menu accent.
--
-- ### Changing elements later
--
-- local fov = left:Slider({ Name = "FOV", Min = 60, Max = 120 })
-- local mode = left:Combo({ Name = "Mode", Items = { "Off", "On" } })
-- local status = left:Label({ Name = "Status" })
-- local aimKey = enabled:Hotkey({ Default = Enum.KeyCode.E })
--
-- fov:Set(100)
-- local currentFov = fov:Get()
-- fov:SetVisible(false)
-- fov:SetEnabled(false)
-- fov:OnChanged(function(value) end)
-- enabled:Shows({ fov })              -- fov is shown only while the checkbox is on
-- mode:SetItems({ "Off", "Low", "High" }) -- Combo / Multiselect / Listbox
-- aimKey:SetKey(Enum.KeyCode.G)
-- aimKey:SetMode("Toggle")
-- status:Set("Ready")
--
-- Callbacks run in their own thread, so an error in one never breaks the menu; check `menu.LastError` if a
-- callback seems to do nothing.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local GS = {}
GS.Risky = { Color = Color3.fromRGB(240, 240, 130), Alpha = 0xbb }

local DPI_STEPS = { 1, 1.25, 1.5, 1.75, 2 }
local DPI_NAMES = { "100%", "125%", "150%", "175%", "200%" }
local MODES = { "Always on", "On hotkey", "Toggle", "Off hotkey" }
local MENU_W, MENU_H = 669, 564
local FADE_SECONDS = 0.15
local VERDANA_LINE = 2489 / 2048
local TILE_PNG = "\137\80\78\71\13\10\26\10\0\0\0\13\73\72\68\82\0\0\0\4\0\0\0\4\8\2\0\0\0\38\147\9\41\0\0\0\24\73\68\65\84\120\218\99\16\1\3\30\30\30\32\201\0\161\80\56\16\128\34\3\0\83\116\3\49\10\148\108\152\0\0\0\0\73\69\78\68\174\66\96\130"

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)

local function gray(v)
    return Color3.fromRGB(v, v, v)
end

local function alphaToTransparency(alpha)
    return 1 - alpha / 255
end

local function colorBytes(c)
    return math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)
end

local function addColor(c, amount)
    local r, g, b = colorBytes(c)
    return Color3.fromRGB(math.min(r + amount, 255), math.min(g + amount, 255), math.min(b + amount, 255))
end

local function subColor(c, amount)
    local r, g, b = colorBytes(c)
    return Color3.fromRGB(math.max(r - amount, 0), math.max(g - amount, 0), math.max(b - amount, 0))
end

local function trunc(x)
    return x >= 0 and math.floor(x) or math.ceil(x)
end

local function clamp01(x)
    return x < 0 and 0 or (x > 1 and 1 or x)
end

local function roundEven(x)
    local floor = math.floor(x)
    local frac = x - floor
    if frac > 0.5 or (frac == 0.5 and floor % 2 == 1) then
        return floor + 1
    end
    return floor
end

local function create(class, props, parent)
    local instance = Instance.new(class)
    if instance:IsA("GuiObject") then
        instance.BorderSizePixel = 0
    end
    for key, value in pairs(props) do
        instance[key] = value
    end
    instance.Parent = parent
    return instance
end

local function rect(parent, color, zIndex)
    return create("Frame", { BackgroundColor3 = color, ZIndex = zIndex or 1 }, parent)
end

local function place(instance, x, y, w, h)
    instance.Position = UDim2.fromOffset(x, y)
    if w then
        instance.Size = UDim2.fromOffset(math.max(w, 0), math.max(h, 0))
    end
end

local function gradient(frame, rotation)
    frame.BackgroundColor3 = WHITE
    return create("UIGradient", { Rotation = rotation }, frame)
end

local function setGradient(grad, first, second, firstAlpha, secondAlpha)
    grad.Color = ColorSequence.new(first, second)
    if firstAlpha then
        grad.Transparency = NumberSequence.new(alphaToTransparency(firstAlpha), alphaToTransparency(secondAlpha))
    end
end

local function ring(parent, color, alpha, zIndex)
    local sides = {}
    for i = 1, 4 do
        sides[i] = rect(parent, color, zIndex)
        sides[i].BackgroundTransparency = alphaToTransparency(alpha)
    end
    return {
        sides = sides,
        Place = function(_, x, y, w, h)
            place(sides[1], x, y, w, 1)
            place(sides[2], x, y + h - 1, w, 1)
            place(sides[3], x, y + 1, 1, h - 2)
            place(sides[4], x + w - 1, y + 1, 1, h - 2)
        end,
        SetVisible = function(_, visible)
            for _, side in ipairs(sides) do
                side.Visible = visible
            end
        end,
    }
end

local function loadFonts()
    local ok, regular, bold = pcall(function()
        assert(isfile("Gamesense/verdana.ttf") and isfile("Gamesense/verdanab.ttf"))
        local family = {
            name = "Verdana",
            faces = {
                { name = "Regular", weight = 400, style = "normal", assetId = getcustomasset("Gamesense/verdana.ttf") },
                { name = "Bold", weight = 700, style = "normal", assetId = getcustomasset("Gamesense/verdanab.ttf") },
            },
        }
        writefile("Gamesense/Verdana.json", HttpService:JSONEncode(family))
        local id = getcustomasset("Gamesense/Verdana.json")
        return Font.new(id, Enum.FontWeight.Regular), Font.new(id, Enum.FontWeight.Bold)
    end)
    if ok then
        return regular, bold
    end
    local arimo = "rbxasset://fonts/families/Arimo.json"
    return Font.new(arimo, Enum.FontWeight.Regular), Font.new(arimo, Enum.FontWeight.Bold)
end

local function loadTile()
    local ok, asset = pcall(function()
        if not isfolder("Gamesense") then
            makefolder("Gamesense")
        end
        if not isfile("Gamesense/tile.png") then
            writefile("Gamesense/tile.png", TILE_PNG)
        end
        return getcustomasset("Gamesense/tile.png")
    end)
    return ok and asset or nil
end

local iconSets = {}
local function iconGlyph(value)
    local set, name = tostring(value):match("^(%w+):(.+)$")
    if not set then
        return nil
    end
    local ok, font = pcall(function()
        local parts = iconSets[set]
        if not parts then
            parts = {}
            while isfile("icons/" .. set .. "/" .. set .. "-" .. (#parts + 1) .. ".ttf") do
                local base = "icons/" .. set .. "/" .. set .. "-" .. (#parts + 1)
                table.insert(parts, { base = base, icons = HttpService:JSONDecode(readfile(base .. ".codepoints.json")).icons })
            end
            iconSets[set] = parts
        end
        for i, part in ipairs(parts) do
            if part.icons[name] then
                if not part.font then
                    writefile(part.base .. ".json", HttpService:JSONEncode({ name = set .. i, faces = {
                        { name = "Regular", weight = 400, style = "normal", assetId = getcustomasset(part.base .. ".ttf") } } }))
                    part.font = Font.new(getcustomasset(part.base .. ".json"))
                end
                return part.font
            end
        end
        return nil
    end)
    return ok and font or nil, name
end

local KEY_NAMES = {
    LeftShift = "SHF", RightShift = "SHF", LeftControl = "CTR", RightControl = "CTR", LeftAlt = "ALT", RightAlt = "ALT",
    Space = "SPC", PageUp = "PGU", PageDown = "PGD", End = "END", Home = "HOM", Left = "LEF", Up = "UP", Right = "RIG",
    Down = "DOW", Insert = "INS", Delete = "DEL", Backspace = "BCK", Tab = "TAB", Return = "ENT", Pause = "PAU",
    CapsLock = "CAP", Escape = "ESC", LeftSuper = "WIN", RightSuper = "WIN", NumLock = "NUM", ScrollLock = "SCR",
    Semicolon = ";:", Equals = "+", Comma = ",", Minus = "-", Period = ".", Slash = "/?", Backquote = "`~",
    LeftBracket = "[{", BackSlash = "\\|", RightBracket = "]}", Quote = "'\"", KeypadMultiply = "KP*",
    KeypadPlus = "KP+", KeypadMinus = "KP-", KeypadPeriod = "KP.", KeypadDivide = "KP/",
    MouseButton1 = "M1", MouseButton2 = "M2", MouseButton3 = "M3",
}
local DIGITS = { Zero = 0, One = 1, Two = 2, Three = 3, Four = 4, Five = 5, Six = 6, Seven = 7, Eight = 8, Nine = 9 }

local function keyName(key)
    if not key then
        return "-"
    end
    local name = key.Name
    if KEY_NAMES[name] then
        return KEY_NAMES[name]
    end
    if #name == 1 or name:match("^F%d+$") then
        return name
    end
    if DIGITS[name] then
        return tostring(DIGITS[name])
    end
    local keypadDigit = name:match("^Keypad(%a+)$")
    if keypadDigit and DIGITS[keypadDigit] then
        return "KP" .. DIGITS[keypadDigit]
    end
    return name:sub(1, 3):upper()
end

local function encodeKey(key)
    if not key then
        return false
    end
    return (key.EnumType == Enum.KeyCode and "KeyCode." or "UserInputType.") .. key.Name
end

local function decodeKey(text)
    if type(text) ~= "string" then
        return nil
    end
    local kind, name = text:match("^(%a+)%.(%w+)$")
    local ok, key = pcall(function()
        return Enum[kind][name]
    end)
    return ok and key or nil
end

local Text = {}
Text.__index = Text

local EFFECT_OFFSETS = { shadow = { { 1, 1 } }, outline = { { 1, 1 }, { -1, -1 }, { -1, 1 }, { 1, -1 } } }

local function newText(menu, parent, zIndex, style, effect, clip)
    local self = setmetatable({ menu = menu, style = style or "regular", x = 0, y = 0, alignX = "left", copies = {} }, Text)
    self.holder = create("Frame", { BackgroundTransparency = 1, ZIndex = zIndex, ClipsDescendants = clip == true }, parent)
    local function label(z)
        return create("TextLabel", {
            BackgroundTransparency = 1,
            ZIndex = z,
            Size = UDim2.new(),
            AutomaticSize = Enum.AutomaticSize.XY,
            Text = "",
            TextColor3 = WHITE,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
        }, self.holder)
    end
    for _, offset in ipairs(EFFECT_OFFSETS[effect] or {}) do
        local copy = label(zIndex)
        copy.TextColor3 = BLACK
        table.insert(self.copies, { label = copy, dx = offset[1], dy = offset[2] })
    end
    self.label = label(zIndex)
    self.label:GetPropertyChangedSignal("TextBounds"):Connect(function()
        self:_apply()
    end)
    table.insert(menu._texts, self)
    self:_font()
    return self
end

function Text:_font()
    local menu = self.menu
    local font = self.style == "bold" and menu.fontBold or menu.font
    local size = self.style == "small" and menu.smallTextSize or menu.textSize
    for _, copy in ipairs(self.copies) do
        copy.label.FontFace = font
        copy.label.TextSize = size
    end
    self.label.FontFace = font
    self.label.TextSize = size
end

function Text:Set(text)
    if self.label.Text == text then
        return
    end
    self.label.Text = text
    for _, copy in ipairs(self.copies) do
        copy.label.Text = text
    end
    self:_apply()
end

function Text:Color(color, alpha, copyColor, copyAlpha)
    self.label.TextColor3 = color
    self.label.TextTransparency = alphaToTransparency(alpha)
    for _, copy in ipairs(self.copies) do
        copy.label.TextColor3 = copyColor or BLACK
        copy.label.TextTransparency = alphaToTransparency(copyAlpha or alpha)
    end
end

function Text:Place(x, y, alignX, alignY, boxHeight, maxWidth)
    self.x, self.y, self.alignX, self.alignY, self.boxHeight, self.maxWidth = x, y, alignX, alignY, boxHeight, maxWidth
    self:_apply()
end

function Text:_apply()
    local bounds = self.label.TextBounds
    local width = self.maxWidth and math.min(bounds.X, self.maxWidth) or bounds.X
    local x, y = self.x, self.y
    if self.alignX == "center" then
        x -= math.floor(width / 2)
    elseif self.alignX == "right" then
        x -= width
    end
    if self.alignY == "center" then
        y -= math.floor(bounds.Y / 2)
    elseif self.alignY == "box" then
        y += math.floor((self.boxHeight - bounds.Y) / 2)
    end
    place(self.holder, x, y, self.maxWidth or 0, bounds.Y + 2)
    for _, copy in ipairs(self.copies) do
        place(copy.label, copy.dx, copy.dy)
    end
    place(self.label, 0, 0)
    if self.onBounds then
        self.onBounds(bounds)
    end
end

function Text:Width()
    return self.label.TextBounds.X
end

function Text:SetVisible(visible)
    self.holder.Visible = visible
end

function Text:Destroy()
    local texts = self.menu._texts
    local index = table.find(texts, self)
    if index then
        table.remove(texts, index)
    end
    self.holder:Destroy()
end

local function listPopup(menu, x, y, w, rowHeight, rowCount, textX)
    local popup = { rows = {}, rowHeight = rowHeight, textX = textX }
    popup.frame = rect(menu.overlay, gray(0x0c), 1)
    popup.frame.Active = true
    place(popup.frame, x, y, w, rowHeight * rowCount)
    place(rect(popup.frame, gray(0x23), 1), 1, 1, w - 2, rowHeight * rowCount - 2)
    for r = 1, rowCount do
        local hover = rect(popup.frame, gray(0x19), 2)
        place(hover, 1, rowHeight * (r - 1) + 1, w - 2, rowHeight - 2)
        hover.Visible = false
        popup.rows[r] = { hover = hover, regular = newText(menu, popup.frame, 3), bold = newText(menu, popup.frame, 3, "bold") }
    end
    function popup.SetRow(_, r, text, selected)
        local row = popup.rows[r]
        local shown, hidden = row.regular, row.bold
        if selected then
            shown, hidden = row.bold, row.regular
        end
        hidden:SetVisible(false)
        shown:SetVisible(true)
        shown:Set(text)
        if selected then
            shown:Color(menu.accent, 255)
        else
            shown:Color(WHITE, 0xc8)
        end
        shown:Place(textX, rowHeight * (r - 1), "left", "box", rowHeight)
    end
    function popup.SetHover(_, hovered)
        for r, row in ipairs(popup.rows) do
            row.hover.Visible = r == hovered
        end
    end
    function popup.Destroy()
        for _, row in ipairs(popup.rows) do
            row.regular:Destroy()
            row.bold:Destroy()
        end
        popup.frame:Destroy()
    end
    return popup
end

local Element = {}
Element.__index = Element

local function newElement(group, class, kind, opts, width, height, leftPadding)
    local menu = group.menu
    local self = setmetatable({
        menu = menu,
        group = group,
        kind = kind,
        opts = opts,
        baseWidth = width,
        baseHeight = height,
        baseLeftPadding = leftPadding,
        x = 0,
        y = 0,
        w = width,
        h = height,
        visible = opts.Visible ~= false,
        enabled = opts.Enabled ~= false,
        hovered = false,
        attachments = {},
        changed = {},
        flag = opts.Flag,
    }, class)
    if type(opts.Color) == "table" then
        self.textColor, self.textAlpha = opts.Color.Color, opts.Color.Alpha
    elseif typeof(opts.Color) == "Color3" then
        self.textColor, self.textAlpha = opts.Color, 0xc8
    end
    self.frame = create("Frame", { BackgroundTransparency = 1, ZIndex = 1, Visible = self.visible }, group.content)
    table.insert(menu._elements, self)
    return self
end

function Element:S(v)
    return self.menu:S(v)
end

function Element:_size(groupWidth)
    self.w, self.h = self:S(self.baseWidth), self:S(self.baseHeight)
    if self.baseLeftPadding == 0 then
        self.leftPadding = 0
    else
        self.leftPadding = self.same and self.baseLeftPadding or self:S(self.baseLeftPadding)
    end
    if self.widthRule then
        self.w = math.clamp(groupWidth - self:S(100), self:S(40), self:S(200))
    end
end

function Element:_labelColor()
    local color, alpha = self.textColor or WHITE, self.textAlpha or 0xc8
    if not self.enabled then
        alpha = 0x46
    end
    return color, alpha
end

function Element:_hover(hovered)
    if self.hovered ~= hovered then
        self.hovered = hovered
        self:_paint()
    end
end

function Element:_inside(p, w, h)
    return p.x >= 0 and p.x <= (w or self.w) and p.y >= 0 and p.y <= (h or self.h)
end

function Element:_windowPosition()
    local group = self.group
    return group.x + self.x, group.y + self.y - group.scroll
end

function Element:_fire(...)
    local menu = self.menu
    if self.flag then
        menu.Flags[self.flag] = (...)
        menu:_touched(self.flag)
    end
    if self.opts.Callback then
        menu:_spawn(self.opts.Callback, ...)
    end
    for _, fn in ipairs(self.changed) do
        menu:_spawn(fn, ...)
    end
end

function Element:OnChanged(fn)
    table.insert(self.changed, fn)
    return self
end

function Element:SetVisible(visible)
    visible = visible ~= false
    if self.visible == visible then
        return self
    end
    self.visible = visible
    self.frame.Visible = visible
    if not visible then
        self:_reset()
        self:_dropFocus()
    end
    for _, attachment in ipairs(self.attachments) do
        attachment:SetVisible(visible)
    end
    for _, dependent in ipairs(self.dependents or {}) do
        dependent:SetVisible(visible and self.value)
    end
    self.group:layout()
    return self
end

function Element:SetEnabled(enabled)
    self.enabled = enabled ~= false
    if not self.enabled then
        self:_reset()
        self:_dropFocus()
    end
    self:_paint()
    for _, attachment in ipairs(self.attachments) do
        attachment:SetEnabled(enabled)
    end
    return self
end

function Element:_popupOpen()
    return false
end

function Element:_dropFocus()
    if self.menu.focused == self then
        self.menu:_setFocus(nil)
    end
end

function Element:_localPoint(p)
    local group = self.group
    return { x = p.x - group.x - self.x, y = p.y - group.y + group.scroll - self.y }
end

function Element:_claimPopup()
    local menu = self.menu
    if menu._popup and menu._popup ~= self then
        menu._popup:_reset()
    end
    menu._popup = self
end

function Element:_releasePopup()
    if self.menu._popup == self and not self:_popupOpen() then
        self.menu._popup = nil
    end
end

function Element:_reset() end

function Element:_layout() end

function Element:_paint() end

function Element:onMouse()
    return false
end

local function attach(row, class, kind, opts)
    local group = row.group
    local element = newElement(group, class, kind, opts, 17, 11, 20)
    element.same = true
    element.row = row
    local index = table.find(group.items, row) + #row.attachments + 1
    table.insert(group.items, index, element)
    table.insert(row.attachments, element)
    element.visible = row.visible
    element.frame.Visible = row.visible
    return element
end

local Checkbox = setmetatable({}, Element)
Checkbox.__index = Checkbox
local CHECKBOX_OFF_ROWS = { 77, 72, 67, 63, 57, 52 }

function Checkbox:_build()
    self.boxOuter = rect(self.frame, gray(0x0c), 1)
    self.boxInner = rect(self.boxOuter, WHITE, 1)
    self.boxGradient = gradient(self.boxInner, 90)
    self.offRows = {}
    for i = 1, 6 do
        self.offRows[i] = rect(self.boxOuter, gray(CHECKBOX_OFF_ROWS[i]), 2)
    end
    self.label = newText(self.menu, self.frame, 1)
    self.label:Set(self.opts.Name or "")
end

function Checkbox:_layout()
    local n = self:S(8)
    place(self.boxOuter, 0, 3, n, n)
    place(self.boxInner, 1, 1, n - 2, n - 2)
    for i, row in ipairs(self.offRows) do
        place(row, 1, i, 6, 1)
    end
    self.label:Place(self:S(20), 0)
    self:_paint()
end

function Checkbox:_paint()
    local inner = self:S(8) - 2
    local lift = self.hovered and 10 or 0
    local useRows = not self.value and inner == 6
    for i, row in ipairs(self.offRows) do
        row.Visible = useRows
        row.BackgroundColor3 = gray(CHECKBOX_OFF_ROWS[i] + lift)
    end
    self.boxInner.Visible = not useRows
    if self.value then
        local top, bottom = self.menu.accent, subColor(self.menu.accent, 0x28)
        if self.hovered then
            top, bottom = addColor(top, 10), addColor(bottom, 10)
        end
        setGradient(self.boxGradient, top, bottom)
    else
        setGradient(self.boxGradient, gray(77 + lift), gray(52 + lift))
    end
    self.label:Color(self:_labelColor())
end

function Checkbox:onMouse(kind, p)
    local inside = self:_inside(p)
    if kind == "move" then
        self:_hover(inside)
    elseif kind == "ldown" then
        if inside then
            self.latched = true
            return true
        end
    elseif kind == "lup" and self.latched then
        self.latched = false
        if inside then
            self:Set(not self.value)
        end
        return true
    end
    return false
end

function Checkbox:_reset()
    self.latched = false
end

function Checkbox:Get()
    return self.value
end

function Checkbox:Set(value)
    value = value == true
    if self.value == value then
        return self
    end
    self.value = value
    self:_applyDependents()
    self:_paint()
    self:_fire(value)
    return self
end

function Checkbox:Shows(elements)
    for _, element in ipairs(elements) do
        table.insert(self.dependents, element)
    end
    self:_applyDependents()
    return self
end

function Checkbox:_applyDependents()
    for _, element in ipairs(self.dependents) do
        element:SetVisible(self.value and self.visible)
    end
end

local Label = setmetatable({}, Element)
Label.__index = Label

function Label:_build()
    self.label = newText(self.menu, self.frame, 1)
    self.label:Set(self.opts.Name or "")
end

function Label:_layout()
    self.label:Place(0, 0)
    self:_paint()
end

function Label:_paint()
    self.label:Color(self:_labelColor())
end

function Label:Set(text)
    self.label:Set(text)
    return self
end

local Slider = setmetatable({}, Element)
Slider.__index = Slider

function Slider:_build()
    local opts = self.opts
    self.min, self.max = opts.Min or 0, opts.Max or 100
    self.value = math.clamp(opts.Default or self.min, self.min, self.max)
    self.unit = opts.Unit or ""
    self.step = opts.Step or 1
    self.tips = opts.Tips or {}
    self.hasLabel = (opts.Name or "") ~= ""
    self.widthRule = true
    if self.hasLabel then
        self.label = newText(self.menu, self.frame, 1)
        self.label:Set(opts.Name)
    end
    self.barOuter = rect(self.frame, gray(0x0c), 1)
    self.barInner = rect(self.barOuter, WHITE, 1)
    self.barGradient = gradient(self.barInner, 90)
    self.fill = rect(self.frame, WHITE, 2)
    self.fillGradient = gradient(self.fill, 90)
    self.markers = {}
    for i = 1, 3 do
        self.markers[i] = rect(self.frame, gray(0x64), 2)
    end
    self.valueText = newText(self.menu, self.frame, 3, "bold", "outline")
end

function Slider:_layout()
    self.barHeight = self:S(6)
    self.barY = self.hasLabel and self:S(14) + 2 or 2
    if self.label then
        self.label:Place(0, 0)
    end
    place(self.barOuter, 0, self.barY, self.w, self.barHeight + 1)
    place(self.barInner, 1, 1, self.w - 2, self.barHeight - 1)
    place(self.markers[1], -5, self.barY + 3, 3, 1)
    place(self.markers[2], self.w + 2, self.barY + 3, 3, 1)
    place(self.markers[3], self.w + 3, self.barY + 2, 1, 3)
    self:_paint()
end

function Slider:_fillWidth()
    return trunc((1 / ((self.max - self.min) / self.w)) * (self.value - self.min))
end

function Slider:_text()
    local v = self.value
    if self.tips[v] then
        return self.tips[v]
    end
    local text
    if self.step ~= 1 and self.step <= 1 then
        text = string.format(self.step == 0.001 and "%.3f" or "%.2f", v * self.step)
        while #text > 1 and text:sub(-2, -2) ~= "." and text:sub(-1) == "0" do
            text = text:sub(1, -2)
        end
    else
        text = tostring(self.step ~= 1 and trunc(v * self.step) or v)
    end
    return text .. self.unit
end

function Slider:_paint()
    if not self.barY then
        return
    end
    if self.label then
        self.label:Color(self:_labelColor())
    end
    if self.enabled then
        if self.hovered then
            setGradient(self.barGradient, gray(0x3c), gray(0x50))
        else
            setGradient(self.barGradient, gray(0x32), gray(0x46))
        end
    else
        setGradient(self.barGradient, gray(0x14), gray(0x28))
    end
    local accent = self.menu.accent
    setGradient(self.fillGradient, accent, subColor(accent, 0x3c))
    self.fill.BackgroundTransparency = self.enabled and 0 or alphaToTransparency(255 / 3)
    local fillWidth = self:_fillWidth()
    place(self.fill, 1, self.barY + 1, fillWidth, self.barHeight - 1)
    local showMarkers = self.hovered and self.w < math.abs(self.max - self.min)
    self.markers[1].Visible = showMarkers and self.value ~= self.min
    self.markers[2].Visible = showMarkers and self.value ~= self.max
    self.markers[3].Visible = showMarkers and self.value ~= self.max
    self.valueText:Set(self:_text())
    self.valueText:Color(WHITE, self.enabled and 0xbb or 0x50, gray(0x0c))
    self.valueText:Place(fillWidth, self.barY + self.barHeight, "center", "center")
end

function Slider:_fromMouse(px)
    local v = trunc(((self.max - self.min) / self.w) * px + self.min)
    return math.clamp(v, self.min, self.max)
end

function Slider:onMouse(kind, p, delta)
    local hit = p.x >= -8 and p.x <= self.w + 8 and p.y >= self.barY - 2 and p.y <= self.barY + 9
    if kind == "move" then
        self:_hover(hit)
        if not self.dragging then
            return false
        end
        self:Set(self:_fromMouse(p.x))
        return true
    elseif kind == "lup" then
        self.dragging = false
        return false
    elseif kind == "wheel" then
        local control = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
        if hit and control then
            self:Set(self.value + (delta < 1 and -1 or 1))
            return true
        end
        return false
    elseif kind == "ldown" and hit then
        self.menu:_setFocus(self)
        if p.x < 0 then
            self:Set(self.value - 1)
        elseif p.x > self.w then
            self:Set(self.value + 1)
        else
            self.dragging = true
            self.menu._draggingSlider = self
            self:Set(self:_fromMouse(p.x))
        end
        return true
    end
    return false
end

function Slider:onKey(key)
    local shift = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
    local step = shift and 5 or 1
    if key == Enum.KeyCode.Left then
        self:Set(self.value - step)
        return true
    elseif key == Enum.KeyCode.Right then
        self:Set(self.value + step)
        return true
    end
    return false
end

function Slider:_reset()
    self.dragging = false
end

function Slider:Get()
    return self.value
end

function Slider:Set(value)
    value = math.clamp(math.floor(tonumber(value) or self.min), self.min, self.max)
    if self.value == value then
        return self
    end
    self.value = value
    self:_paint()
    self:_fire(value)
    return self
end

local Button = setmetatable({}, Element)
Button.__index = Button

function Button:_build()
    self.widthRule = true
    self.outer = rect(self.frame, gray(0x0c), 1)
    self.ringFrame = rect(self.outer, gray(0x32), 1)
    self.fill = rect(self.ringFrame, WHITE, 1)
    self.fillGradient = gradient(self.fill, 90)
    self.label = newText(self.menu, self.frame, 2, "regular", "shadow", true)
    self.label:Set(self.opts.Name or "")
end

function Button:_layout()
    local drawnHeight = self.h - 3
    place(self.outer, 0, 0, self.w, drawnHeight)
    place(self.ringFrame, 1, 1, self.w - 2, drawnHeight - 2)
    place(self.fill, 1, 1, self.w - 4, drawnHeight - 4)
    self.label:Place(math.floor(self.w / 2), math.floor(drawnHeight / 2), "center", "center", nil, self.w - 10)
    self:_paint()
end

function Button:_paint()
    if self.pressed then
        setGradient(self.fillGradient, gray(0x1e), gray(0x14))
    elseif self.hovered then
        setGradient(self.fillGradient, gray(0x27), gray(0x23))
    else
        setGradient(self.fillGradient, gray(0x22), gray(0x1e))
    end
    if self.enabled then
        self.label:Color(WHITE, 0xc8, gray(1), 0x80)
    else
        self.label:Color(gray(0x3c), 255, gray(1), 0x80)
    end
end

function Button:onMouse(kind, p)
    local inside = self:_inside(p)
    if kind == "move" then
        if not inside and self.pressed then
            self.pressed = false
            self:_paint()
        end
        self:_hover(inside)
        return false
    elseif kind == "ldown" then
        if not inside then
            return false
        end
        self.pressed = true
        self:_paint()
        return true
    elseif kind == "lup" and self.pressed then
        self.pressed = false
        self:_paint()
        if inside then
            self:_fire()
        end
        return true
    end
    return false
end

function Button:_reset()
    self.pressed = false
    self:_paint()
end

local Combo = setmetatable({}, Element)
Combo.__index = Combo

function Combo:_build()
    local opts = self.opts
    self.items = table.clone(opts.Items or {})
    self.hasLabel = (opts.Name or "") ~= ""
    self.widthRule = true
    self.scroll = 0
    self.hoverItem = -1
    if self.multi then
        self.value = {}
        for _, item in ipairs(opts.Default or {}) do
            self.value[item] = true
        end
    else
        self.value = opts.Default or self.items[1]
    end
    if self.hasLabel then
        self.label = newText(self.menu, self.frame, 1)
        self.label:Set(opts.Name)
    end
    self.boxOuter = rect(self.frame, gray(0x0c), 1)
    self.boxInner = rect(self.boxOuter, WHITE, 1)
    self.boxGradient = gradient(self.boxInner, 90)
    self.valueText = newText(self.menu, self.frame, 2, "regular", nil, true)
    self.arrow = {}
    for i = 1, 4 do
        self.arrow[i] = rect(self.frame, i == 1 and BLACK or WHITE, 2)
    end
end

function Combo:_size(groupWidth)
    Element._size(self, groupWidth)
    self.itemHeight = self:S(20)
    self.labelHeight = self.hasLabel and self:S(15) or 0
end

function Combo:_boxY()
    return self.hasLabel and self.labelHeight - 1 or 0
end

function Combo:_layout()
    local boxY, itemHeight, w = self:_boxY(), self.itemHeight, self.w
    if self.label then
        self.label:Place(0, 0)
    end
    place(self.boxOuter, 0, boxY, w, itemHeight)
    place(self.boxInner, 1, 1, w - 2, itemHeight - 2)
    self.valueText:Place(self:S(7), boxY, "left", "box", itemHeight, w - self:S(20) - self:S(7))
    local arrowX, arrowY = w - self:S(12), boxY + math.floor((itemHeight - 3) / 2)
    place(self.arrow[1], arrowX, arrowY - 1, 5, 1)
    place(self.arrow[2], arrowX, arrowY, 5, 1)
    place(self.arrow[3], arrowX + 1, arrowY + 1, 3, 1)
    place(self.arrow[4], arrowX + 2, arrowY + 2, 1, 1)
    self:_paint()
end

function Combo:_isSelected(item)
    if self.multi then
        return self.value[item] == true
    end
    return self.value == item
end

function Combo:_shownText()
    if not self.multi then
        return self.value or ""
    end
    local picked = {}
    for _, item in ipairs(self.items) do
        if self.value[item] then
            table.insert(picked, item)
        end
    end
    return #picked > 0 and table.concat(picked, ", ") or "-"
end

function Combo:_paint()
    if self.label then
        self.label:Color(self:_labelColor())
    end
    if self.hovered or self.open then
        setGradient(self.boxGradient, gray(0x29), gray(0x2e))
        self.boxInner.BackgroundTransparency = 0
    elseif self.enabled then
        setGradient(self.boxGradient, gray(0x1f), gray(0x24))
        self.boxInner.BackgroundTransparency = 0
    else
        setGradient(self.boxGradient, gray(0x1f), gray(0x24))
        self.boxInner.BackgroundTransparency = alphaToTransparency(0x50)
    end
    local valueAlpha = self.enabled and 0x88 or 0x32
    self.valueText:Set(self:_shownText())
    self.valueText:Color(WHITE, valueAlpha)
    for i = 2, 4 do
        self.arrow[i].BackgroundTransparency = alphaToTransparency(valueAlpha)
    end
    self:_paintPopup()
end

function Combo:_shownRows()
    return math.min(#self.items, 8)
end

function Combo:_openPopup()
    self:_claimPopup()
    self.open = true
    local x, y = self:_windowPosition()
    local rows = self:_shownRows()
    self.popup = listPopup(self.menu, x, y + self:_boxY() + self.itemHeight + 1, self.w, self.itemHeight, rows, self:S(7))
    if #self.items > 8 then
        self.track = rect(self.popup.frame, gray(0x28), 4)
        self.thumb = rect(self.popup.frame, gray(0x41), 5)
    end
    self:_paint()
end

function Combo:_closePopup()
    self.open = false
    if self.popup then
        self.popup:Destroy()
        self.popup, self.track, self.thumb = nil, nil, nil
    end
    self:_releasePopup()
    self:_paint()
end

function Combo:_paintPopup()
    local popup = self.popup
    if not popup then
        return
    end
    local itemHeight = self.itemHeight
    local first = math.floor(self.scroll / itemHeight)
    for r = 1, self:_shownRows() do
        local item = self.items[first + r]
        if item then
            popup:SetRow(r, item, self:_isSelected(item))
        end
    end
    popup:SetHover(self.hoverItem + 1)
    if self.track then
        local listHeight = itemHeight * self:_shownRows()
        local contentHeight = #self.items * itemHeight
        local trackHeight = listHeight - 2
        local thumbLength = math.floor(listHeight * listHeight / contentHeight)
        local travel = trackHeight - 2 - thumbLength
        local maxScroll = contentHeight - listHeight
        local offset = maxScroll > 0 and math.floor(travel * self.scroll / maxScroll) or 0
        place(self.track, self.w - 8, 1, 7, trackHeight)
        place(self.thumb, self.w - 7, 2 + offset, 5, thumbLength)
    end
end

function Combo:_popupOpen()
    return self.open == true
end

function Combo:_track(kind, p)
    local itemHeight = self.itemHeight
    local rowY = p.y - self.h
    if rowY < 0 then
        self.hoverItem = -1
    else
        local index = math.floor((self.scroll - self.scroll % itemHeight + rowY) / itemHeight)
        if index < #self.items then
            self.hoverItem = math.floor(rowY / itemHeight)
            local item = self.items[index + 1]
            if self.multi then
                if kind == "lup" then
                    self.value[item] = not self.value[item] or nil
                    self:_fire(self:Get())
                end
            elseif self.pressed and self.value ~= item then
                self.value = item
                self:_fire(item)
            end
        end
    end
    if kind == "lup" then
        self.pressed = false
        if not self.multi or rowY < 0 then
            self:_closePopup()
            return
        end
    end
    self:_paint()
end

function Combo:_ownsPoint(p)
    local extra = self.open and 1 + self:_shownRows() * self.itemHeight or 0
    return p.x >= 0 and p.x <= self.w and p.y >= self.labelHeight and p.y <= self.h + extra
end

function Combo:onMouse(kind, p, delta)
    local inside = self:_ownsPoint(p)
    if kind == "move" then
        if not inside then
            self.hoverItem = -1
            self.pressed = false
            self:_hover(false)
            self:_paintPopup()
            return false
        end
        self:_hover(true)
        if self.open then
            self:_track(kind, p)
        end
        return self.open == true
    elseif kind == "ldown" then
        if not inside then
            if self.open then
                self:_closePopup()
            end
            return false
        end
        self.pressed = true
        return true
    elseif kind == "lup" then
        if not self.pressed then
            return false
        end
        if not inside then
            self.pressed = false
            return false
        end
        if not self.open then
            self.pressed = false
            self:_openPopup()
            return true
        end
        self:_track(kind, p)
        return true
    elseif kind == "rdown" or kind == "rup" then
        return inside
    elseif kind == "wheel" and self.open and #self.items > 8 and inside then
        local maxScroll = (#self.items - 8) * self.itemHeight
        self.scroll = math.clamp(self.scroll + (delta > 0 and -self.itemHeight * 4 or self.itemHeight * 4), 0, maxScroll)
        self:_paintPopup()
        return true
    end
    return false
end

function Combo:_reset()
    self.pressed = false
    self.hoverItem = -1
    if self.open then
        self:_closePopup()
    end
end

function Combo:Get()
    if not self.multi then
        return self.value
    end
    local picked = {}
    for _, item in ipairs(self.items) do
        if self.value[item] then
            table.insert(picked, item)
        end
    end
    return picked
end

function Combo:Set(value)
    if self.multi then
        self.value = {}
        for _, item in ipairs(type(value) == "table" and value or {}) do
            if table.find(self.items, item) then
                self.value[item] = true
            end
        end
        self:_paint()
        self:_fire(self:Get())
    elseif table.find(self.items, value) and self.value ~= value then
        self.value = value
        self:_paint()
        self:_fire(value)
    end
    return self
end

function Combo:SetItems(items)
    self:_reset()
    items = table.clone(items)
    self.items = items
    self.scroll = 0
    local changed = false
    if self.multi then
        for item in pairs(self.value) do
            if not table.find(items, item) then
                self.value[item] = nil
                changed = true
            end
        end
    elseif not table.find(items, self.value) then
        local previousValue = self.value
        self.value = items[1]
        changed = self.value ~= previousValue
    end
    self:_paint()
    if changed then
        self:_fire(self:Get())
    end
    return self
end

local Hotkey = setmetatable({}, Element)
Hotkey.__index = Hotkey

function Hotkey:_build()
    local opts = self.opts
    self.key = opts.Default
    self.mode = table.find(MODES, opts.Mode) and opts.Mode or "On hotkey"
    self.held = false
    self.toggled = false
    self.active = false
    self.label = newText(self.menu, self.frame, 1, "small", "shadow")
    table.insert(self.menu._hotkeys, self)
    self:_update(true)
end

function Hotkey:_layout()
    self.label:Place(self.w - 1, 0, "right")
    self:_paint()
end

function Hotkey:_paint()
    local alpha = self.hovered and 0x82 or 0x64
    local color = WHITE
    if self.waiting then
        color, alpha = Color3.fromRGB(255, 0, 0), 255
    end
    self.label:Set("[" .. keyName(self.key) .. "]")
    self.label:Color(color, alpha)
end

function Hotkey:_popupOpen()
    return self.popup ~= nil
end

function Hotkey:_popupOrigin()
    return self.w - self:S(100), 12
end

function Hotkey:_insidePopup(p)
    if not self.popup then
        return false
    end
    local px, py = self:_popupOrigin()
    return p.x >= px and p.x <= px + self:S(100) and p.y >= py and p.y <= py + self:S(20) * 4
end

function Hotkey:_insideLabel(p)
    return p.x >= -self.w and p.x <= 25 and p.y >= 0 and p.y <= self.h
end

function Hotkey:_ownsPoint(p)
    return self:_insidePopup(p) or self:_insideLabel(p)
end

function Hotkey:_openPopup()
    self:_claimPopup()
    local x, y = self:_windowPosition()
    local px, py = self:_popupOrigin()
    self.popup = listPopup(self.menu, x + px, y + py, self:S(100), self:S(20), 4, self:S(10))
    self.popupHover = -1
    self:_paintPopup()
end

function Hotkey:_closePopup()
    if self.popup then
        self.popup:Destroy()
        self.popup = nil
    end
    self:_releasePopup()
end

function Hotkey:_paintPopup()
    if not self.popup then
        return
    end
    for i, mode in ipairs(MODES) do
        self.popup:SetRow(i, mode, mode == self.mode)
    end
    self.popup:SetHover(self.popupHover + 1)
end

function Hotkey:onMouse(kind, p)
    if self.popup then
        local _, py = self:_popupOrigin()
        local insidePopup = self:_insidePopup(p)
        local row = math.floor((p.y - py) / self:S(20))
        if kind == "move" then
            self.popupHover = insidePopup and row or -1
            self:_paintPopup()
            if insidePopup then
                return true
            end
        elseif kind == "ldown" and insidePopup then
            self.popupLatched = true
            return true
        elseif kind == "lup" and self.popupLatched then
            self.popupLatched = false
            if insidePopup then
                if row >= 0 and row < 4 then
                    self:SetMode(MODES[row + 1])
                end
                self:_closePopup()
                return true
            end
        end
        return false
    end
    local inside = self:_insideLabel(p)
    local onRect = self:_inside(p)
    if kind == "move" then
        self:_hover(inside)
    elseif kind == "ldown" then
        if inside then
            self.latched = true
            return true
        end
    elseif kind == "lup" then
        if self.latched then
            self.latched = false
            if inside then
                self.waiting = true
                self.menu:_setFocus(self)
                self:_paint()
                return true
            end
        end
    elseif kind == "rdown" then
        if onRect then
            self.latched = true
            return true
        end
    elseif kind == "rup" then
        if self.latched then
            self.latched = false
            if onRect then
                self:_openPopup()
                return true
            end
        end
    end
    return false
end

function Hotkey:_bindNext(key)
    self.waiting = false
    self:SetKey(key ~= Enum.KeyCode.Escape and key or nil)
    return true
end

function Hotkey:onFocusMouse(kind)
    if not self.waiting then
        return false
    end
    if kind == "ldown" then
        return self:_bindNext(Enum.UserInputType.MouseButton1)
    elseif kind == "rdown" then
        return self:_bindNext(Enum.UserInputType.MouseButton2)
    elseif kind == "mdown" then
        return self:_bindNext(Enum.UserInputType.MouseButton3)
    end
    return false
end

function Hotkey:onKey(key)
    if not self.waiting then
        return false
    end
    return self:_bindNext(key)
end

function Hotkey:_reset()
    self.hovered = false
    self.popupLatched = false
    self:_closePopup()
    self:_paint()
end

function Hotkey:_focusLost()
    if self.waiting then
        self.waiting = false
        self:_paint()
    end
end

function Hotkey:_input(input, down)
    local key = self.key
    if not key then
        return
    end
    local matches = (key.EnumType == Enum.KeyCode and input.KeyCode == key) or (key.EnumType == Enum.UserInputType and input.UserInputType == key)
    if not matches or self.held == down then
        return
    end
    self.held = down
    if down and self.mode == "Toggle" then
        self.toggled = not self.toggled
    end
    self:_update()
end

function Hotkey:_update(silent)
    local mode = self.mode
    local active = mode == "Always on"
        or (mode == "On hotkey" and self.held)
        or (mode == "Toggle" and self.toggled)
        or (mode == "Off hotkey" and not self.held)
    if active ~= self.active then
        self.active = active
        if not silent then
            self:_fire(active)
        end
    end
end

function Hotkey:Get()
    return self.active
end

function Hotkey:IsActive()
    return self.active
end

function Hotkey:GetKey()
    return self.key
end

function Hotkey:GetMode()
    return self.mode
end

function Hotkey:SetKey(key)
    self.key = key
    self.held = false
    self:_paint()
    self:_update()
    if self.flag then
        self.menu:_touched(self.flag)
    end
    if self.opts.KeyChanged then
        self.menu:_spawn(self.opts.KeyChanged, key)
    end
    return self
end

function Hotkey:SetMode(mode)
    if not table.find(MODES, mode) then
        return self
    end
    self.mode = mode
    self:_paintPopup()
    self:_update()
    if self.flag then
        self.menu:_touched(self.flag)
    end
    return self
end

local ColorPicker = setmetatable({}, Element)
ColorPicker.__index = ColorPicker
local HUE_STOPS = { 0xdc1e1e, 0xdc1edc, 0x1e1edc, 0x1edcdc, 0x1edc1e, 0xdcbe1e, 0xdc1e1e }

local function hexToColor(hex)
    return Color3.fromRGB(bit32.rshift(hex, 16), bit32.band(bit32.rshift(hex, 8), 255), bit32.band(hex, 255))
end

function ColorPicker:_build()
    local opts = self.opts
    self.color = opts.Default or WHITE
    self.alpha = math.floor((opts.Alpha or 1) * 255 + 0.5)
    self:_fromColor()
    self.swatch = rect(self.frame, gray(0x0c), 1)
    self.swatchFill = rect(self.swatch, WHITE, 1)
    self.swatchGradient = gradient(self.swatchFill, 90)
    if opts.MenuColor then
        self.menu:SetColor(self.color)
    end
end

function ColorPicker:_fromColor()
    local h, s, v = self.color:ToHSV()
    self.saturation, self.brightness = s, v
    if s > 0 and v > 0 then
        self.hue = h * 360
    end
    self.hue = self.hue or 0
end

function ColorPicker:_geometry()
    local h = self.h
    local squareSize, hueWidth, alphaHeight = self:S(150), self:S(15), self:S(10)
    local g = {
        squareX = 5, squareY = h + 5, squareSize = squareSize,
        hueX = squareSize + 10, hueY = h + 5, hueWidth = hueWidth, hueHeight = self:S(150),
        alphaX = 5, alphaY = h + squareSize + 10, alphaWidth = self:S(150), alphaHeight = alphaHeight,
        panelY = h,
    }
    g.panelWidth = g.hueX + hueWidth + 5
    g.panelHeight = g.alphaY + alphaHeight + 5 - g.panelY
    return g
end

function ColorPicker:_layout()
    place(self.swatch, 1, 1, self.w, self.h - 2)
    place(self.swatchFill, 1, 1, self.w - 2, self.h - 4)
    self:_paint()
end

function ColorPicker:_paint()
    setGradient(self.swatchGradient, addColor(self.color, 0x14), subColor(self.color, 0x14))
    self:_paintPanel()
end

function ColorPicker:_popupOpen()
    return self.panel ~= nil or self.menuPopup ~= nil
end

function ColorPicker:_ownsPoint(p)
    return self:_inside(p) or self:_insidePanel(p) or self:_insideMenu(p)
end

function ColorPicker:_openPanel()
    self:_claimPopup()
    local menu = self.menu
    local g = self:_geometry()
    local x, y = self:_windowPosition()
    local panel = { g = g }
    panel.frame = rect(menu.overlay, gray(0x0c), 1)
    panel.frame.Active = true
    place(panel.frame, x, y + g.panelY, g.panelWidth, g.panelHeight)
    local ringFrame = rect(panel.frame, gray(0x28), 1)
    place(ringFrame, 1, 1, g.panelWidth - 2, g.panelHeight - 2)
    place(rect(ringFrame, gray(0x17), 1), 1, 1, g.panelWidth - 4, g.panelHeight - 4)
    local top = -g.panelY
    local squareBorder = rect(panel.frame, gray(0x0c), 2)
    place(squareBorder, g.squareX - 1, top + g.squareY - 1, g.squareSize + 2, g.squareSize + 2)
    panel.square = rect(squareBorder, WHITE, 2)
    place(panel.square, 1, 1, g.squareSize, g.squareSize)
    panel.squareGradient = gradient(panel.square, 0)
    local shade = rect(squareBorder, BLACK, 3)
    place(shade, 1, 1, g.squareSize, g.squareSize)
    shade.BackgroundTransparency = 0
    setGradient(gradient(shade, 90), BLACK, BLACK, 0, 255)
    panel.cursor = rect(panel.frame, WHITE, 4)
    panel.cursor.BackgroundTransparency = alphaToTransparency(0x78)
    panel.cursorRing = ring(panel.frame, gray(0x0c), 255, 4)
    local hueBorder = rect(panel.frame, gray(0x0c), 2)
    place(hueBorder, g.hueX - 1, top + g.hueY - 1, g.hueWidth + 2, g.hueHeight + 2)
    for i = 0, 5 do
        local segmentTop = math.floor(g.hueHeight * i / 6)
        local segment = rect(hueBorder, WHITE, 2)
        place(segment, 1, 1 + segmentTop, g.hueWidth, math.floor(g.hueHeight * (i + 1) / 6) - segmentTop)
        setGradient(gradient(segment, 90), hexToColor(HUE_STOPS[i + 1]), hexToColor(HUE_STOPS[i + 2]))
    end
    panel.hueMarker = rect(panel.frame, WHITE, 4)
    panel.hueMarker.BackgroundTransparency = alphaToTransparency(0x78)
    panel.hueRing = ring(panel.frame, BLACK, 0x96, 4)
    local alphaBorder = rect(panel.frame, gray(0x0c), 2)
    place(alphaBorder, g.alphaX - 1, top + g.alphaY - 1, g.alphaWidth + 2, g.alphaHeight + 2)
    place(rect(alphaBorder, gray(0x28), 2), 1, 1, g.alphaWidth, g.alphaHeight)
    panel.alphaFill = rect(alphaBorder, WHITE, 3)
    place(panel.alphaFill, 1, 1, g.alphaWidth, g.alphaHeight)
    panel.alphaMarker = rect(panel.frame, WHITE, 4)
    panel.alphaMarker.BackgroundTransparency = alphaToTransparency(0x78)
    panel.alphaRing = ring(panel.frame, BLACK, 0x96, 4)
    self.panel = panel
    self:_paintPanel()
end

function ColorPicker:_paintPanel()
    local panel = self.panel
    if not panel then
        return
    end
    local g = panel.g
    local top = -g.panelY
    setGradient(panel.squareGradient, WHITE, Color3.fromHSV(self.hue / 360, 1, 1))
    local cursorX = g.squareX + trunc(self.saturation * g.squareSize)
    local cursorY = top + g.squareY + trunc((1 - self.brightness) * g.squareSize)
    place(panel.cursor, cursorX - 1, cursorY - 1, 2, 2)
    panel.cursorRing:Place(cursorX - 2, cursorY - 2, 4, 4)
    local hueY = top + g.hueY + trunc((360 - self.hue) / 360 * g.hueHeight)
    place(panel.hueMarker, g.hueX - 1, hueY - 1, g.hueWidth + 2, 2)
    panel.hueRing:Place(g.hueX - 2, hueY - 2, g.hueWidth + 4, 4)
    panel.alphaFill.BackgroundColor3 = self.color
    panel.alphaFill.BackgroundTransparency = alphaToTransparency(self.alpha)
    local alphaX = g.alphaX + trunc(self.alpha / 255 * g.alphaWidth)
    place(panel.alphaMarker, alphaX - 1, top + g.alphaY - 1, 2, g.alphaHeight + 2)
    panel.alphaRing:Place(alphaX - 2, top + g.alphaY - 2, 4, g.alphaHeight + 4)
end

function ColorPicker:_closePanel()
    if self.panel then
        self.panel.frame:Destroy()
        self.panel = nil
    end
    self:_releasePopup()
end

function ColorPicker:_menuOrigin()
    return self.w - self:S(100), 12
end

function ColorPicker:_insideMenu(p)
    if not self.menuPopup then
        return false
    end
    local mx, my = self:_menuOrigin()
    return p.x >= mx and p.x <= mx + self:S(100) and p.y >= my and p.y <= my + self:S(40)
end

function ColorPicker:_openMenu()
    self:_claimPopup()
    local x, y = self:_windowPosition()
    local mx, my = self:_menuOrigin()
    self.menuPopup = listPopup(self.menu, x + mx, y + my, self:S(100), self:S(20), 2, self:S(10))
    self.menuPopup:SetRow(1, "Copy", false)
    self.menuPopup:SetRow(2, "Paste", false)
    self.menuPopup:SetHover(0)
end

function ColorPicker:_closeMenu()
    if self.menuPopup then
        self.menuPopup:Destroy()
        self.menuPopup = nil
    end
    self:_releasePopup()
end

function ColorPicker:_region(p)
    if self:_inside(p) then
        return "swatch"
    end
    local g = self:_geometry()
    if p.x >= g.squareX and p.x <= g.squareX + g.squareSize and p.y >= g.squareY and p.y <= g.squareY + g.squareSize then
        return "square"
    elseif p.x >= g.hueX and p.x <= g.hueX + g.hueWidth and p.y >= g.hueY and p.y <= g.hueY + g.hueHeight then
        return "hue"
    elseif p.x >= g.alphaX and p.x <= g.alphaX + g.alphaWidth and p.y >= g.alphaY and p.y <= g.alphaY + g.alphaHeight then
        return "alpha"
    end
    return nil
end

function ColorPicker:_insidePanel(p)
    if not self.panel then
        return false
    end
    local g = self.panel.g
    return p.x >= 0 and p.x <= g.panelWidth and p.y >= g.panelY and p.y <= g.panelY + g.panelHeight
end

function ColorPicker:_drag(p, region)
    local g = self:_geometry()
    if region == "square" then
        self.saturation = clamp01((p.x - g.squareX) / g.squareSize)
        self.brightness = 1 - clamp01((p.y - g.squareY) / g.squareSize)
    elseif region == "hue" then
        self.hue = 360 - clamp01((p.y - g.hueY) / g.hueHeight) * 360
    elseif region == "alpha" then
        local alpha = trunc((p.x - g.alphaX) / g.alphaWidth * 255 + 0.5)
        self.alpha = alpha < 0 and 0 or (alpha >= 0xfb and 0xff or alpha)
    end
    self.color = Color3.fromHSV((self.hue % 360) / 360, self.saturation, self.brightness)
    self:_changed()
end

function ColorPicker:_changed()
    if self.opts.MenuColor then
        self.menu:SetColor(self.color)
    end
    self:_paint()
    self:_fire(self.color, self.alpha / 255)
end

function ColorPicker:onMouse(kind, p)
    if self.menuPopup then
        local _, my = self:_menuOrigin()
        local insideMenu = self:_insideMenu(p)
        local row = math.floor((p.y - my) / self:S(20))
        if kind == "move" then
            self.menuPopup:SetHover(insideMenu and row + 1 or 0)
            if insideMenu then
                return true
            end
        elseif kind == "ldown" and insideMenu then
            self.menuLatched = true
            return true
        elseif kind == "lup" and self.menuLatched then
            self.menuLatched = false
            if not insideMenu then
                return false
            end
            self:_closeMenu()
            if row == 0 then
                self:_copy()
            elseif row == 1 then
                self:_paste()
            end
            return true
        end
        return false
    end
    local inside = self:_inside(p) or self:_insidePanel(p)
    if kind == "move" then
        if (inside or self.latched) and self.panel then
            if self.latched and self.dragRegion and self.dragRegion ~= "swatch" then
                self:_drag(p, self.dragRegion)
            end
            return true
        end
    elseif kind == "ldown" then
        if not inside then
            self:_closePanel()
            return false
        end
        self.latched = true
        self.dragRegion = self:_region(p)
        if self.panel and self.dragRegion and self.dragRegion ~= "swatch" then
            self:_drag(p, self.dragRegion)
        end
        return true
    elseif kind == "lup" then
        if not self.latched then
            return false
        end
        self.latched = false
        if not inside then
            return false
        end
        if self.dragRegion == "swatch" then
            if self.panel then
                self:_closePanel()
                self.dragRegion = nil
            else
                self:_fromColor()
                self:_openPanel()
            end
        end
        return true
    elseif kind == "rdown" then
        if self:_inside(p) then
            self.latched = true
            return true
        end
    elseif kind == "rup" then
        if not self.latched then
            return false
        end
        self.latched = false
        if self:_inside(p) then
            self:_closePanel()
            self:_openMenu()
            return true
        end
    end
    return false
end

function ColorPicker:_copy()
    local r, g, b = colorBytes(self.color)
    local text = string.format("%02X%02X%02X%02X", r, g, b, self.alpha)
    self.menu._clipboard = text
    pcall(setclipboard, text)
end

function ColorPicker:_paste()
    local text = self.menu._clipboard
    if typeof(getclipboard) == "function" then
        local ok, clip = pcall(getclipboard)
        if ok and type(clip) == "string" then
            text = clip
        end
    end
    local r, g, b, a = tostring(text or ""):match("^(%x%x)(%x%x)(%x%x)(%x%x)")
    if not r then
        return
    end
    self.color = Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
    self.alpha = tonumber(a, 16)
    self:_fromColor()
    self:_changed()
end

function ColorPicker:_reset()
    self.latched = false
    self.menuLatched = false
    self:_closePanel()
    self:_closeMenu()
end

function ColorPicker:Get()
    return self.color, self.alpha / 255
end

function ColorPicker:Set(color, alpha)
    self.color = color
    if alpha then
        self.alpha = math.clamp(math.floor(alpha * 255 + 0.5), 0, 255)
    end
    self:_fromColor()
    self:_changed()
    return self
end

local function inputFrame(parent, zIndex)
    local outer = rect(parent, gray(0x32), zIndex)
    local middle = rect(outer, gray(0x10), zIndex)
    local fill = rect(middle, gray(0x19), zIndex)
    return {
        outer = outer,
        Place = function(_, x, y, w, h)
            place(outer, x, y, w, h)
            place(middle, 1, 1, w - 2, h - 2)
            place(fill, 1, 1, w - 4, h - 4)
        end,
    }
end

local Listbox = setmetatable({}, Element)
Listbox.__index = Listbox

function Listbox:_build()
    local opts = self.opts
    self.items = table.clone(opts.Items or {})
    self.search = opts.Search == true
    self.query = ""
    self.scroll = 0
    self.widthRule = true
    self.value = opts.Default
    self.picked = opts.Default ~= nil
    self.outer = rect(self.frame, gray(0x0c), 1)
    self.fill = rect(self.outer, gray(0x23), 1)
    if self.search then
        self.searchFrame = inputFrame(self.frame, 2)
        self.searchText = newText(self.menu, self.frame, 3, "regular", nil, true)
    end
    self.rows = {}
end

function Listbox:_size(groupWidth)
    Element._size(self, groupWidth)
    self.rowHeight = self:S(18)
end

function Listbox:_rowsTop()
    return self.search and self.rowHeight + 1 or 0
end

function Listbox:_rowCount()
    return math.floor((self.h - self:_rowsTop()) / self.rowHeight)
end

function Listbox:_filtered()
    if self.query == "" then
        return self.items
    end
    local query = self.query:lower()
    local list = {}
    for _, item in ipairs(self.items) do
        if item:lower():find(query, 1, true) then
            table.insert(list, item)
        end
    end
    return list
end

function Listbox:_layout()
    place(self.outer, 0, 0, self.w, self.h)
    place(self.fill, 1, 1, self.w - 2, self.h - 2)
    if self.search then
        self.searchFrame:Place(1, 1, self.w - 2, self.rowHeight)
        self.searchText:Place(6, 1, "left", "box", self.rowHeight, self.w - 11)
    end
    local count = self:_rowCount()
    for r = #self.rows + 1, count do
        local row = { bg = rect(self.frame, gray(0x1a), 2), text = newText(self.menu, self.frame, 3, "regular", nil, true) }
        self.rows[r] = row
    end
    for r, row in ipairs(self.rows) do
        local rowY = self:_rowsTop() + self.rowHeight * (r - 1)
        place(row.bg, 1, rowY + 1, self.w - 2, self.rowHeight - 2)
        row.text:Place(10, rowY, "left", "box", self.rowHeight, self.w - 20)
        row.used = r <= count
    end
    self:_paint()
end

function Listbox:_paint()
    if not self.rowHeight then
        return
    end
    local fade = self.enabled and 255 or 0x50
    self.fill.BackgroundTransparency = alphaToTransparency(fade)
    if self.search then
        local focused = self.menu.focused == self
        self.searchText:Set(self.query .. "_")
        self.searchText:Color(focused and self.menu.accent or WHITE, self.enabled and (focused and 255 or 0xc8) or 0x50)
        self.searchFrame.outer.BackgroundTransparency = alphaToTransparency(fade)
    end
    local list = self:_filtered()
    local first = math.floor(self.scroll / self.rowHeight)
    for r, row in ipairs(self.rows) do
        local item = row.used and list[first + r]
        local current = item ~= nil and self.picked and item == self.value
        row.bg.Visible = current
        row.text:SetVisible(item ~= nil)
        if item then
            row.text:Set(item)
            row.text:Color(current and self.menu.accent or WHITE, self.enabled and (current and 255 or 0xc8) or 0x50)
        end
    end
end

function Listbox:onMouse(kind, p, delta)
    local inside = self:_inside(p)
    if kind == "ldown" and inside then
        local rowY = p.y - self:_rowsTop()
        if rowY < 0 then
            self.scroll = 0
            self:_paint()
            self.menu:_beginText(self, self.query, function(text)
                self.query = text
                self.scroll = 0
                self:_paint()
            end)
            return true
        end
        local list = self:_filtered()
        local index = math.floor((rowY + self.scroll) / self.rowHeight) + 1
        if index > #list then
            return false
        end
        self.picked = true
        self.value = list[index]
        self:_paint()
        self:_fire(self.value)
        return true
    elseif kind == "wheel" and inside then
        local maxScroll = (#self:_filtered() - self:_rowCount()) * self.rowHeight
        self.scroll = math.max(math.min(self.scroll + (delta > 0 and -self.rowHeight * 4 or self.rowHeight * 4), maxScroll), 0)
        self:_paint()
        return true
    end
    return false
end

function Listbox:_focusLost()
    self:_paint()
end

function Listbox:Get()
    return self.value
end

function Listbox:Set(value)
    if value ~= nil and type(value) ~= "string" then
        return self
    end
    self.value = value
    self.picked = value ~= nil
    self:_paint()
    self:_fire(value)
    return self
end

function Listbox:SetItems(items)
    items = table.clone(items)
    self.items = items
    self.scroll = 0
    local dropped = self.value ~= nil and not table.find(items, self.value)
    if dropped then
        self.value = nil
        self.picked = false
    end
    self:_paint()
    if dropped then
        self:_fire(nil)
    end
    return self
end

local Textbox = setmetatable({}, Element)
Textbox.__index = Textbox

local function cleanText(text)
    text = tostring(text or ""):gsub("`", "")
    if not utf8.len(text) then
        text = text:gsub("[\128-\255]", "")
    end
    local cut = utf8.offset(text, 64)
    return cut and text:sub(1, cut - 1) or text
end

function Textbox:_build()
    self.widthRule = true
    self.value = cleanText(self.opts.Default)
    self.outer = rect(self.frame, gray(0x0c), 1)
    self.fill = rect(self.outer, gray(0x23), 1)
    self.field = inputFrame(self.frame, 2)
    self.text = newText(self.menu, self.frame, 3, "regular", nil, true)
end

function Textbox:_layout()
    place(self.outer, 0, 0, self.w, self.h)
    place(self.fill, 1, 1, self.w - 2, self.h - 2)
    self.field:Place(1, 1, self.w - 2, self.h - 2)
    self.text:Place(6, 0, "left", "box", self.h, self.w - 16)
    self:_paint()
end

function Textbox:_paint()
    self.fill.BackgroundTransparency = self.enabled and 0 or alphaToTransparency(0x50)
    self.field.outer.Visible = self.enabled
    self.text:SetVisible(self.enabled)
    local focused = self.menu.focused == self
    self.text:Set(self.value .. "_")
    self.text:Color(focused and self.menu.accent or WHITE, focused and 255 or 0xc8)
end

function Textbox:onMouse(kind, p)
    if kind == "ldown" and self:_inside(p) then
        self.menu:_beginText(self, self.value, function(text)
            self:Set(text)
        end)
        return true
    end
    return false
end

function Textbox:_focusLost()
    self:_paint()
end

function Textbox:Get()
    return self.value
end

function Textbox:Set(text)
    text = cleanText(text)
    if self.value == text then
        return self
    end
    self.value = text
    self:_paint()
    self:_fire(text)
    return self
end

local Group = {}
Group.__index = Group

local function build(group, class, kind, opts, width, height, leftPadding)
    opts = opts or {}
    local element = newElement(group, class, kind, opts, width, height, leftPadding)
    if class == Checkbox then
        element.value = opts.Default == true
        element.dependents = {}
    end
    element:_build()
    table.insert(group.items, element)
    group.menu:_register(element)
    group:layout()
    return element
end

function Group:Checkbox(opts)
    return build(self, Checkbox, "checkbox", opts, 150, 13, 0)
end

function Group:Label(opts)
    return build(self, Label, "label", opts, 150, 12, 20)
end

function Group:Slider(opts)
    opts = opts or {}
    return build(self, Slider, "slider", opts, 160, (opts.Name or "") ~= "" and 25 or 10, 20)
end

function Group:Button(opts)
    return build(self, Button, "button", opts, 160, 28, 20)
end

function Group:Combo(opts)
    opts = opts or {}
    return build(self, Combo, "combo", opts, 160, (opts.Name or "") ~= "" and 35 or 20, 20)
end

function Group:Multiselect(opts)
    opts = opts or {}
    local element = newElement(self, Combo, "multiselect", opts, 160, (opts.Name or "") ~= "" and 35 or 20, 20)
    element.multi = true
    element:_build()
    table.insert(self.items, element)
    self.menu:_register(element)
    self:layout()
    return element
end

function Group:Listbox(opts)
    opts = opts or {}
    return build(self, Listbox, "listbox", opts, 158, opts.Height or 126, 20)
end

function Group:Textbox(opts)
    return build(self, Textbox, "textbox", opts, 158, 20, 20)
end

function Element:Hotkey(opts)
    opts = opts or {}
    local element = attach(self, Hotkey, "hotkey", opts)
    element:_build()
    self.menu:_register(element)
    self.group:layout()
    return element
end

function Element:ColorPicker(opts)
    opts = opts or {}
    local element = attach(self, ColorPicker, "colorpicker", opts)
    element:_build()
    self.menu:_register(element)
    self.group:layout()
    return element
end

function Group:_build()
    local menu = self.menu
    local holder = rect(self.tab.container, gray(0x0c), 1)
    self.holder = holder
    self.edge = rect(holder, gray(0x28), 1)
    self.fill = rect(holder, gray(0x17), 2)
    self.cut = menu:_tile(holder, 3)
    self.title = newText(menu, holder, 4, "bold", "shadow")
    self.title:Set(self.name)
    self.title.onBounds = function()
        self:_layoutFrame()
    end
    self.clip = create("Frame", { BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 3 }, holder)
    self.content = create("Frame", { BackgroundTransparency = 1, ZIndex = 3 }, self.clip)
    self.topFade = rect(holder, WHITE, 5)
    setGradient(gradient(self.topFade, 90), gray(0x17), gray(0x17), 255, 0)
    self.bottomFade = rect(holder, WHITE, 5)
    setGradient(gradient(self.bottomFade, 90), gray(0x17), gray(0x17), 0, 255)
    self.upArrow, self.downArrow = {}, {}
    for i = 1, 4 do
        self.upArrow[i] = rect(holder, i == 4 and BLACK or WHITE, 6)
        self.downArrow[i] = rect(holder, i == 1 and BLACK or WHITE, 6)
        if i ~= 4 then
            self.upArrow[i].BackgroundTransparency = alphaToTransparency(0xc8)
        end
        if i ~= 1 then
            self.downArrow[i].BackgroundTransparency = alphaToTransparency(0xc8)
        end
    end
    self.track = rect(holder, gray(0x28), 6)
    self.thumb = rect(holder, gray(0x41), 7)
    self.grip = {}
    for k = 0, 4 do
        self.grip[k * 2 + 1] = rect(holder, gray(0x28), 6)
        self.grip[k * 2 + 2] = rect(holder, gray(0x28), 6)
        self.grip[k * 2 + 2].BackgroundTransparency = alphaToTransparency(0xb3)
    end
end

function Group:layout()
    if not self.w then
        return
    end
    local padX = self.menu:S(20)
    local cursor, row = padX, padX
    for _, element in ipairs(self.items) do
        if element.visible then
            element:_size(self.w)
            if not element.same then
                element.y = cursor
                element.x = element.leftPadding + padX
                if element.h > 0 then
                    row = cursor
                    cursor += 5 + element.h
                end
            else
                element.x = element.leftPadding - element.w + self.w - padX * 2
                element.y = row + 1
                row += 5 + element.h
            end
            place(element.frame, element.x, element.y)
            element:_layout()
        end
    end
    self.scrollable = #self.items >= 2 and cursor > self.h - 5
    self.contentHeight = self.scrollable and padX + cursor or 0
    if not self.scrollable then
        self.scroll = 0
    end
    self:_scrollBy(0)
end

function Group:_maxScroll()
    return self.contentHeight > self.h and self.contentHeight - self.h or 0
end

function Group:_scrollBy(delta)
    self.scroll = math.clamp(self.scroll + delta, 0, self:_maxScroll())
    self:_layoutFrame()
end

function Group:_thumbLength()
    local track = self.h - 2
    if self.contentHeight == 0 then
        return track
    end
    return math.floor(track * self.h / self.contentHeight + 0.5) + 1
end

function Group:_thumbTop()
    local maxScroll = self:_maxScroll()
    if maxScroll == 0 then
        return 0
    end
    return math.floor((self.h - 2 - self:_thumbLength()) * self.scroll / maxScroll)
end

function Group:_layoutFrame()
    if not self.w then
        return
    end
    local menu = self.menu
    local w, h = self.w, self.h
    local W, H = w + 1, h + 1
    place(self.holder, self.x, self.y, W, H)
    local edgeColor = self.status == "resize" and menu.accent or gray(0x28)
    self.edge.BackgroundColor3 = edgeColor
    place(self.edge, 1, 1, W - 2, H - 2)
    place(self.fill, 2, 2, W - 4, H - 4)
    local titleWidth = self.title:Width()
    menu:_placeTile(self.cut, 11, 0, titleWidth + 6, 2, self.x + 11, self.y)
    self.title.onBounds = nil
    self.title:Place(14, -6)
    self.title.onBounds = function()
        self:_layoutFrame()
    end
    if self.status == "drag" then
        self.title:Color(menu.accent, 253, BLACK, 120)
    else
        self.title:Color(gray(0xcd), 253, BLACK, 120)
    end
    local clipTop = self.scrollable and 7 or 2
    place(self.clip, 2, clipTop, W - 4, H - 2 - clipTop)
    place(self.content, -2, -clipTop - self.scroll)
    local showUp = self.scrollable and self.scroll > 0
    local showDown = self.scrollable and self.scroll < self:_maxScroll()
    self.topFade.Visible = showUp
    self.bottomFade.Visible = showDown
    place(self.topFade, 2, 7, w - 9, 20)
    place(self.bottomFade, 2, h - 21, w - 9, 20)
    local arrowX = w - menu:S(17)
    local upY, downY = 1 + menu:S(9), h - 1 - menu:S(9)
    place(self.upArrow[1], arrowX + 2, upY, 1, 1)
    place(self.upArrow[2], arrowX + 1, upY + 1, 3, 1)
    place(self.upArrow[3], arrowX, upY + 2, 5, 1)
    place(self.upArrow[4], arrowX, upY + 3, 5, 1)
    place(self.downArrow[1], arrowX, downY, 5, 1)
    place(self.downArrow[2], arrowX, downY + 1, 5, 1)
    place(self.downArrow[3], arrowX + 1, downY + 2, 3, 1)
    place(self.downArrow[4], arrowX + 2, downY + 3, 1, 1)
    for i = 1, 4 do
        self.upArrow[i].Visible = showUp
        self.downArrow[i].Visible = showDown
    end
    self.track.Visible = self.scrollable
    self.thumb.Visible = self.scrollable
    place(self.track, w - 7, 2, 6, h - 2)
    place(self.thumb, w - 6, 2 + self:_thumbTop(), 5, self:_thumbLength())
    local showGrip = not self.scrollable and self.movable and not menu.layoutLocked
    for k = 0, 4 do
        local edgePixel, smoothPixel = self.grip[k * 2 + 1], self.grip[k * 2 + 2]
        edgePixel.BackgroundColor3 = edgeColor
        smoothPixel.BackgroundColor3 = edgeColor
        place(edgePixel, W - 2 - k, H - 2 - 5 + k, k + 1, 1)
        place(smoothPixel, W - 2 - k - 1, H - 2 - 5 + k, 1, 1)
        edgePixel.Visible = showGrip
        smoothPixel.Visible = showGrip
    end
end

function Group:_reset()
    for _, element in ipairs(self.items) do
        element:_reset()
    end
end

function Group:_scrollbarMouse(kind, lx, ly)
    local thumbLength, thumbTop, view = self:_thumbLength(), 2 + self:_thumbTop(), self.h - 2
    if kind == "move" and self.scrollDragging then
        local d = ly - self.scrollGrab
        local maxScroll = self:_maxScroll()
        if d < 1 then
            self.scroll = 0
        elseif view < thumbLength + 1 + d then
            self.scroll = maxScroll
        elseif thumbLength < view then
            self.scroll = math.floor(maxScroll * (d - 1) / (view - thumbLength))
        end
        self:_layoutFrame()
        return true
    end
    if kind == "ldown" then
        if lx < self.w - 7 or lx > self.w - 1 or ly < 1 or ly > view then
            return false
        end
        if ly >= thumbTop and ly <= thumbTop + thumbLength then
            self.scrollDragging = true
            self.scrollGrab = ly - thumbTop
        else
            self:_scrollBy(ly < thumbTop and 1 - view or view - 1)
        end
        return true
    end
    return false
end

function Group:onMouse(kind, p, delta)
    local menu = self.menu
    local lx, ly0 = p.x - self.x, p.y - self.y
    local ly = ly0
    local outside = false
    if self.scrollable then
        outside = lx < 5 or lx > self.w - 10 or ly0 < 20 or ly0 > self.h - 10
        ly += self.scroll
    end
    if kind == "lup" then
        if self.status then
            self.status = nil
            self:_layoutFrame()
        end
        if self.scrollDragging then
            self.scrollDragging = false
            return true
        end
    end
    if self.scrollable and self:_scrollbarMouse(kind, lx, ly0) then
        self:_reset()
        return true
    end
    for _, element in ipairs(self.items) do
        local alreadySeen = element == menu._skipElement
        if not alreadySeen and element.enabled and element.visible and (not outside or element:_popupOpen()) then
            if element:onMouse(kind, { x = lx - element.x, y = ly - element.y }, delta) then
                return true
            end
        end
    end
    local hovered = lx >= 0 and lx <= self.w and ly0 >= 0 and ly0 <= self.h
    local canMove = self.movable and not menu.layoutLocked
    if kind == "ldown" and hovered then
        self.anchor = p
        if canMove then
            local grip = menu:S(15)
            if self.w - grip < lx and self.h - grip < ly0 then
                self.status = "resize"
                self:_layoutFrame()
                return true
            end
            if ly0 < grip then
                self.status = "drag"
                self:_layoutFrame()
                return true
            end
        end
    elseif kind == "move" and canMove and self.status then
        self:_moveOnGrid(p)
        return true
    end
    if not self.scrollable then
        return false
    end
    if kind == "wheel" and hovered then
        self:_scrollBy(delta > 0 and -menu:S(20) or menu:S(20))
        self:_reset()
        return true
    end
    return false
end

function Group:_moveOnGrid(p)
    local menu = self.menu
    local thresholdX, thresholdY = math.floor((menu.sw - 0x69) / 24), math.floor((menu.sh - 0x23) / 24)
    local dx, dy = p.x - self.anchor.x, p.y - self.anchor.y
    local bx, by, bw, bh = self.bx, self.by, self.bw, self.bh
    if self.status == "drag" then
        if math.abs(dx) >= thresholdX then
            bx = math.clamp(bx + (dx < 1 and -1 or 1), 0, 24 - bw)
        end
        if math.abs(dy) >= thresholdY then
            by = math.clamp(by + (dy < 1 and -1 or 1), 0, 24 - bh)
        end
    else
        if math.abs(dx) >= thresholdX then
            bw = math.clamp(bw + (dx < 1 and -1 or 1), 1, 24 - bx)
        end
        if math.abs(dy) >= thresholdY then
            bh = math.clamp(bh + (dy < 1 and -1 or 1), 1, 24 - by)
        end
    end
    if bx == self.bx and by == self.by and bw == self.bw and bh == self.bh then
        return
    end
    local hit
    if self.status == "drag" then
        for _, other in ipairs(self.tab.groups) do
            if other ~= self and bx < other.bx + other.bw and other.bx < bx + bw and by < other.by + other.bh and other.by < by + bh then
                hit = other
                break
            end
        end
    end
    if hit then
        self.bx, hit.bx = hit.bx, self.bx
        self.bw, hit.bw = hit.bw, self.bw
        self.by, hit.by = hit.by, self.by
        self.bh, hit.bh = hit.bh, self.bh
    else
        self.bx, self.by, self.bw, self.bh = bx, by, bw, bh
    end
    self.anchor = p
    self.tab:place()
end

local Tab = {}
Tab.__index = Tab

function Tab:Groupbox(opts)
    opts = opts or {}
    local group = setmetatable({
        menu = self.menu,
        tab = self,
        name = opts.Name or "",
        defaults = { opts.X or 0, opts.W or 12, opts.Y or 0, opts.H or 24 },
        autoHeight = opts.AutoHeight,
        movable = opts.Movable ~= false,
        items = {},
        scroll = 0,
        contentHeight = 0,
    }, Group)
    group.bx, group.bw, group.by, group.bh = table.unpack(group.defaults)
    group:_build()
    table.insert(self.groups, group)
    self:place()
    return group
end

function Tab:place()
    local menu = self.menu
    local blocks = 24
    local pad = menu:S(10)
    local x0, x1 = self.w + pad + 7, menu.sw - (7 + pad)
    local y0, y1 = 10 + pad, menu.sh - (6 + pad)
    local columns = {}
    for _, group in ipairs(self.groups) do
        local top = (columns[math.min(group.bx, 23)] or 0) + y0
        local p = pad
        local w = trunc(group.bw / blocks * (x1 - x0))
        local nx = trunc(group.bx * ((x1 - x0) / blocks) + x0)
        local h, ny
        if group.autoHeight then
            h = menu:S(group.autoHeight) + p * 2
            for i = group.bx, math.min(group.bw, 24) - 1 do
                columns[i] = h
            end
            ny = trunc(((y1 - top) / blocks) * group.by + top)
        else
            h = trunc(group.bh / blocks * (y1 - top))
            ny = trunc(group.by * ((y1 - top) / blocks) + top)
        end
        group.x, group.y, group.w, group.h = nx + p, ny + p, w - 2 * p, h - 2 * p
        if group.bx + group.bw > 23 and group.x + group.w ~= x1 - p then
            group.w = (x1 - p) - group.x
        end
        if not group.autoHeight and group.by + group.bh > 23 and group.y + group.h ~= y1 - p then
            group.h = (y1 - p) - group.y
        end
        group:layout()
    end
end

function Tab:_reset()
    for _, group in ipairs(self.groups) do
        group:_reset()
    end
end

function Tab:_paintIcon()
    local active = self.menu.current == self
    local alpha = active and 255 or (self.hovered and 0xc8 or 0x64)
    self.icon.TextTransparency = alphaToTransparency(alpha)
end

function Tab:onMouse(kind, p, delta)
    local menu = self.menu
    if kind == "ldown" or kind == "move" then
        local inside = p.x >= self.x and p.x <= self.x + self.w and p.y >= self.y and p.y <= self.y + self.h
        if inside then
            if kind == "ldown" then
                menu:_switchTab(self)
                return true
            end
            if not self.hovered then
                self.hovered = true
                self:_paintIcon()
            end
            return false
        end
        if self.hovered then
            self.hovered = false
            self:_paintIcon()
        end
    end
    if menu.current == self then
        for _, group in ipairs(self.groups) do
            if group:onMouse(kind, p, delta) then
                return true
            end
        end
    end
    return false
end

local Menu = {}
Menu.__index = Menu

function GS.new(opts)
    opts = opts or {}
    local env = (typeof(getgenv) == "function" and getgenv()) or _G
    if env.__GamesenseMenu then
        pcall(function()
            env.__GamesenseMenu:Unload()
        end)
    end
    local self = setmetatable({
        opts = opts,
        dpi = 1,
        dpiIndex = 1,
        accent = Color3.fromRGB(158, 202, 42),
        tabs = {},
        Flags = {},
        _saved = {},
        _pending = {},
        _valueless = {},
        _texts = {},
        _elements = {},
        _hotkeys = {},
        _connections = {},
        toggleKey = opts.ToggleKey or Enum.KeyCode.Insert,
        folder = opts.ConfigFolder or "Gamesense",
        layoutLocked = false,
        open = true,
        sw = MENU_W,
        sh = MENU_H,
        minW = MENU_W,
        minH = MENU_H,
    }, Menu)
    self.font, self.fontBold = loadFonts()
    self.tileAsset = loadTile()
    self:_fontSizes()
    self:_buildWindow()
    env.__GamesenseMenu = self
    return self
end

function Menu:S(v)
    return roundEven(v * self.dpi)
end

function Menu:_fontSizes()
    local function textSize(em)
        return math.floor(math.floor(em * self.dpi + 0.5) * VERDANA_LINE + 0.5)
    end
    self.textSize = textSize(9)
    self.smallTextSize = textSize(7)
end

function Menu:_buildWindow()
    local parent = self.opts.Parent
    if not parent then
        local ok, hui = pcall(function()
            return gethui()
        end)
        parent = ok and hui or nil
    end
    if not parent then
        local ok, coreGui = pcall(function()
            return game:GetService("CoreGui")
        end)
        parent = ok and coreGui or Players.LocalPlayer:WaitForChild("PlayerGui")
    end
    local gui = create("ScreenGui", {
        Name = self.opts.GuiName or "Gamesense",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 1000,
    }, nil)
    self.gui = gui
    local screen = workspace.CurrentCamera.ViewportSize
    self.px = math.floor((screen.X - MENU_W) / 2)
    self.py = math.floor((screen.Y - MENU_H) / 2)
    self.root = create("CanvasGroup", { BackgroundColor3 = gray(0x0c), ZIndex = 1 }, gui)
    self.overlay = create("Frame", { BackgroundTransparency = 1, ZIndex = 2 }, gui)
    self.blocker = create("TextButton", {
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Modal = true,
        ZIndex = 0,
    }, self.root)
    self.layers = {
        rect(self.root, gray(0x3c), 1),
        rect(self.root, gray(0x28), 2),
        rect(self.root, gray(0x3c), 3),
        rect(self.root, gray(0x0c), 4),
    }
    self.background = self:_tile(self.root, 5)
    self.barLeft = rect(self.root, WHITE, 6)
    setGradient(gradient(self.barLeft, 0), Color3.fromRGB(55, 177, 218), Color3.fromRGB(204, 70, 205))
    self.barRight = rect(self.root, WHITE, 6)
    setGradient(gradient(self.barRight, 0), Color3.fromRGB(204, 70, 205), Color3.fromRGB(204, 227, 53))
    self.barShade = rect(self.root, BLACK, 7)
    self.barShade.BackgroundTransparency = alphaToTransparency(0x77)
    self.sidebar = {}
    local sidebarColors = { 0x0c, 0x00, 0x28, 0x00, 0x28, 0x28, 0x00, 0x0c, 0x00, 0x28 }
    for i, grayLevel in ipairs(sidebarColors) do
        self.sidebar[i] = rect(self.root, gray(grayLevel), 8)
    end
    self:_connectInput()
    self:_relayout()
    gui.Parent = parent
end

function Menu:_tile(parent, zIndex)
    local clip = create("Frame", { BackgroundColor3 = gray(0x14), ClipsDescendants = true, ZIndex = zIndex }, parent)
    if self.tileAsset then
        clip.BackgroundTransparency = 1
        create("ImageLabel", {
            Name = "Tile",
            BackgroundTransparency = 1,
            Image = self.tileAsset,
            ScaleType = Enum.ScaleType.Tile,
            TileSize = UDim2.fromOffset(4, 4),
            ResampleMode = Enum.ResamplerMode.Pixelated,
            ZIndex = zIndex,
        }, clip)
    end
    return clip
end

function Menu:_placeTile(clip, x, y, w, h, windowX, windowY)
    place(clip, x, y, w, h)
    local tile = clip:FindFirstChild("Tile")
    if tile then
        place(tile, -(windowX % 4), -(windowY % 4), w + 4, h + 4)
    end
end

function Menu:_layoutWindow()
    local w, h = self.sw, self.sh
    place(self.root, self.px, self.py, w, h)
    place(self.overlay, self.px, self.py, 0, 0)
    place(self.blocker, 0, 0, w, h)
    place(self.layers[1], 1, 1, w - 2, h - 2)
    place(self.layers[2], 2, 2, w - 4, h - 4)
    place(self.layers[3], 5, 5, w - 10, h - 10)
    place(self.layers[4], 6, 6, w - 12, h - 12)
    self:_placeTile(self.background, 6, 10, w - 12, h - 16, 6, 10)
    local barWidth = w - 14
    local half = math.floor(barWidth / 2)
    place(self.barLeft, 7, 7, half, 2)
    place(self.barRight, 7 + half, 7, barWidth - half, 2)
    place(self.barShade, 7, 8, barWidth, 2)
    self:_layoutSidebar()
end

function Menu:_layoutSidebar()
    local current = self.current
    if not current then
        return
    end
    local sx, top, bottom = 6, 10, self.sh - 6
    local ay, tw, th = current.y, current.w, current.h
    local s = self.sidebar
    place(s[1], sx, top, tw - 2, ay - 2 - top)
    place(s[2], sx + tw - 2, top, 1, ay - 1 - top)
    place(s[3], sx + tw - 1, top, 1, ay - top)
    place(s[4], sx, ay - 2, tw - 1, 1)
    place(s[5], sx, ay - 1, tw, 1)
    place(s[6], sx, ay + th, tw, 1)
    place(s[7], sx, ay + th + 1, tw - 1, 1)
    place(s[8], sx, ay + th + 2, tw - 2, bottom - ay - th - 2)
    place(s[9], sx + tw - 2, ay + th + 1, 1, bottom - ay - th - 1)
    place(s[10], sx + tw - 1, ay + th, 1, bottom - ay - th)
end

function Menu:_relayout()
    local tabY = 20
    for _, tab in ipairs(self.tabs) do
        tab.x, tab.y, tab.w, tab.h = 6, tabY, self:S(75), self:S(64)
        tabY += tab.h
        place(tab.icon, tab.x + math.floor((tab.w - 48) / 2), tab.y + math.floor((tab.h - 48) / 2), 48, 48)
    end
    self:_layoutWindow()
    for _, tab in ipairs(self.tabs) do
        tab:place()
    end
end

function Menu:Tab(opts)
    opts = opts or {}
    local tab = setmetatable({ menu = self, name = opts.Name or "", groups = {}, hovered = false }, Tab)
    tab.container = create("Frame", { BackgroundTransparency = 1, ZIndex = 10, Size = UDim2.fromScale(1, 1) }, self.root)
    local font, glyph = iconGlyph(opts.Icon)
    tab.icon = create("TextLabel", {
        BackgroundTransparency = 1,
        ZIndex = 9,
        TextColor3 = WHITE,
        TextSize = font and 44 or 28,
        FontFace = font or self.fontBold,
        Text = font and glyph or (tab.name:sub(1, 1):upper()),
    }, self.root)
    table.insert(self.tabs, tab)
    if not self.current then
        self.current = tab
    end
    tab.container.Visible = self.current == tab
    self:_relayout()
    for _, other in ipairs(self.tabs) do
        other:_paintIcon()
    end
    return tab
end

function Menu:_switchTab(tab)
    if tab == self.current then
        return
    end
    self:_setFocus(nil)
    self.current:_reset()
    self.current.container.Visible = false
    self.current = tab
    tab.container.Visible = true
    self:_layoutSidebar()
    for _, other in ipairs(self.tabs) do
        other:_paintIcon()
    end
end

function Menu:SelectTab(tab)
    self:_switchTab(tab)
end

function Menu:_setFocus(element)
    local previous = self.focused
    self.focused = element
    if previous and previous ~= element then
        if self._textOwner == previous then
            self._textOwner = nil
            previous._textBox:ReleaseFocus()
        end
        if previous._focusLost then
            previous:_focusLost()
        end
    end
end

function Menu:_textInput(owner)
    if owner._textBox then
        return owner._textBox
    end
    local textBox = create("TextBox", {
        BackgroundTransparency = 1,
        TextTransparency = 1,
        Text = "",
        ClearTextOnFocus = false,
        Position = UDim2.fromOffset(-100, -100),
        Size = UDim2.fromOffset(1, 1),
    }, self.gui)
    owner._textBox = textBox
    self:_connect(textBox:GetPropertyChangedSignal("Text"), function()
        if self._textOwner ~= owner then
            return
        end
        local text = cleanText(textBox.Text)
        if text ~= textBox.Text then
            textBox.Text = text
            return
        end
        owner._onText(text)
    end)
    self:_connect(textBox.FocusLost, function()
        if self._textOwner ~= owner or self._capturedSession ~= self._textSession or textBox:IsFocused() then
            return
        end
        self._textOwner = nil
        if self.focused == owner then
            self:_setFocus(nil)
        end
        owner:_paint()
    end)
    return textBox
end

function Menu:_beginText(owner, current, onText)
    self:_setFocus(owner)
    local textBox = self:_textInput(owner)
    owner._onText = onText
    self._textOwner = nil
    textBox.Text = current
    self._textOwner = owner
    self._textSession = (self._textSession or 0) + 1
    local session = self._textSession
    owner:_paint()
    task.defer(function()
        if self._textOwner == owner and self._textSession == session then
            self._capturedSession = session
            textBox:CaptureFocus()
        end
    end)
end

function Menu:_mouse()
    local m = UserInputService:GetMouseLocation()
    return { x = m.X - self.px, y = m.Y - self.py }
end

function Menu:_forward(kind, p, delta)
    local consumed = false
    for i = #self.tabs, 1, -1 do
        if self.tabs[i]:onMouse(kind, p, delta) then
            consumed = true
        end
    end
    return consumed
end

function Menu:_resetAll()
    for _, tab in ipairs(self.tabs) do
        tab:_reset()
    end
end

function Menu:_handleMouse(kind, delta)
    if not self.open or self.fade then
        return
    end
    local p = self:_mouse()
    local focused = self.focused
    if focused and focused.onFocusMouse and focused:onFocusMouse(kind) then
        return
    end
    local slider = self._draggingSlider
    if kind == "move" and slider and slider.dragging then
        slider:onMouse(kind, slider:_localPoint(p))
        return
    end
    self._skipElement = nil
    local popupOwner = self._popup
    if popupOwner then
        local localPoint = popupOwner:_localPoint(p)
        if popupOwner:_ownsPoint(localPoint) then
            if popupOwner:onMouse(kind, localPoint, delta) then
                return
            end
            self._skipElement = popupOwner
        elseif kind == "ldown" or kind == "rdown" then
            popupOwner:_reset()
        end
    end
    local inside = p.x >= 0 and p.x <= self.sw and p.y >= 0 and p.y <= self.sh
    if kind == "move" then
        self:_forward(kind, p)
        local m = UserInputService:GetMouseLocation()
        if self.status == "drag" then
            local screen = self.gui.AbsoluteSize
            local nx = self.px - self.anchor.X + m.X
            local ny = self.py - self.anchor.Y + m.Y
            nx = math.max(-math.floor(self.sw / 3), math.min(nx, screen.X - math.floor(self.sw / 3)))
            ny = math.max(-math.floor(self.sh / 3), math.min(ny, screen.Y - math.floor(self.sh / 3)))
            if nx ~= self.px or ny ~= self.py then
                self.anchor = m
                self.px, self.py = nx, ny
                place(self.root, nx, ny)
                place(self.overlay, nx, ny)
            end
        elseif self.status == "resize" and m ~= self.anchor then
            local nw, nh = self.sw + m.X - self.anchor.X, self.sh + m.Y - self.anchor.Y
            local oldW, oldH = self.sw, self.sh
            local anchorX, anchorY = self.anchor.X, self.anchor.Y
            if self.minW <= nw then
                self.sw = nw
                anchorX = m.X
            end
            if self.minH <= nh then
                self.sh = nh
                anchorY = m.Y
            end
            self.anchor = Vector2.new(anchorX, anchorY)
            if oldW ~= self.sw or oldH ~= self.sh then
                self:_relayout()
            end
        end
    elseif kind == "ldown" then
        if self:_forward(kind, p) then
            return
        end
        if not inside then
            self:_setFocus(nil)
            return
        end
        self:_resetAll()
        self:_setFocus(nil)
        local grip = self:S(15)
        self.status = (self.sw - grip < p.x and self.sh - grip < p.y) and "resize" or "drag"
        self.anchor = UserInputService:GetMouseLocation()
    elseif kind == "lup" then
        self.status = nil
        self:_forward(kind, p)
        self.status = nil
        if self._draggingSlider then
            self._draggingSlider.dragging = false
            self._draggingSlider = nil
        end
    else
        self:_forward(kind, p, delta)
    end
end

function Menu:_spawn(fn, ...)
    task.spawn(function(...)
        local ok, err = pcall(fn, ...)
        if not ok and not self.LastError then
            self.LastError = err
        end
    end, ...)
end

function Menu:Connect(signal, fn)
    if self._unloaded then
        return nil
    end
    return self:_connect(signal, fn)
end

function Menu:_connect(signal, fn)
    local connection = signal:Connect(function(...)
        local ok, err = pcall(fn, ...)
        if not ok and not self.LastError then
            self.LastError = err
        end
    end)
    table.insert(self._connections, connection)
    return connection
end

function Menu:_connectInput()
    self:_connect(UserInputService.InputBegan, function(input, processed)
        local inputType = input.UserInputType
        if inputType == Enum.UserInputType.MouseButton1 then
            self:_handleMouse("ldown")
        elseif inputType == Enum.UserInputType.MouseButton2 then
            self:_handleMouse("rdown")
        elseif inputType == Enum.UserInputType.MouseButton3 then
            self:_handleMouse("mdown")
        elseif inputType == Enum.UserInputType.Keyboard then
            local key = input.KeyCode
            if self.open and self.focused and self.focused.onKey and self.focused:onKey(key) then
                return
            end
            if self._textOwner then
                return
            end
            if key == self.toggleKey and not processed then
                self:Toggle()
                return
            end
        end
        if inputType == Enum.UserInputType.Keyboard and processed then
            return
        end
        for _, hotkey in ipairs(self._hotkeys) do
            hotkey:_input(input, true)
        end
    end)
    self:_connect(UserInputService.InputEnded, function(input)
        local inputType = input.UserInputType
        if inputType == Enum.UserInputType.MouseButton1 then
            self:_handleMouse("lup")
        elseif inputType == Enum.UserInputType.MouseButton2 then
            self:_handleMouse("rup")
        end
        for _, hotkey in ipairs(self._hotkeys) do
            hotkey:_input(input, false)
        end
    end)
    self:_connect(UserInputService.InputChanged, function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            self:_handleMouse("move")
        elseif input.UserInputType == Enum.UserInputType.MouseWheel then
            self:_handleMouse("wheel", input.Position.Z)
        end
    end)
    self:_connect(RunService.RenderStepped, function()
        if not self.fade then
            return
        end
        local t = (os.clock() - self.fadeStart) / FADE_SECONDS
        if t >= 1 then
            if self.fade == "out" then
                self.open = false
                self.root.Visible = false
                self.overlay.Visible = false
            end
            self.fade = nil
            self.root.GroupTransparency = 0
            return
        end
        self.root.GroupTransparency = self.fade == "in" and 1 - t or t
    end)
end

function Menu:Toggle()
    self:SetOpen(not (self.open and self.fade ~= "out"))
end

function Menu:SetOpen(open)
    self.fadeStart = os.clock()
    if open then
        self.open = true
        self.fade = "in"
        self.root.GroupTransparency = 1
        self.root.Visible = true
        self.overlay.Visible = true
        self.blocker.Modal = true
    else
        self.fade = "out"
        self.blocker.Modal = false
        self:_resetAll()
        self:_setFocus(nil)
    end
end

function Menu:SetToggleKey(key)
    self.toggleKey = key
end

function Menu:SetColor(color)
    self.accent = color
    for _, element in ipairs(self._elements) do
        element:_paint()
    end
end

function Menu:SetDPI(step)
    local index = type(step) == "number" and step or table.find(DPI_NAMES, step)
    if not index or not DPI_STEPS[index] then
        return
    end
    self:_resetAll()
    self.dpiIndex = index
    self.dpi = DPI_STEPS[index]
    self:_fontSizes()
    for _, text in ipairs(self._texts) do
        text:_font()
    end
    self.sw, self.sh = self:S(MENU_W), self:S(MENU_H)
    self.minW, self.minH = self.sw, self.sh
    self:_relayout()
end

GS.DPI = DPI_NAMES

function Menu:LockLayout(locked)
    self.layoutLocked = locked == true
    for _, tab in ipairs(self.tabs) do
        for _, group in ipairs(tab.groups) do
            group:_layoutFrame()
        end
    end
end

function Menu:ResetLayout()
    for _, tab in ipairs(self.tabs) do
        for _, group in ipairs(tab.groups) do
            group.bx, group.bw, group.by, group.bh = table.unpack(group.defaults)
            group.scroll = 0
            group.status = nil
        end
        tab:place()
    end
end

function Menu:_register(element)
    if not element.flag or element.opts.Save == false then
        return
    end
    if not element.Get then
        self._valueless[element.flag] = true
        self._pending[element.flag] = nil
        return
    end
    self._saved[element.flag] = element
    local parked = self._pending[element.flag]
    if parked ~= nil then
        self._pending[element.flag] = nil
        self:_applyValue(element, parked)
    end
    self.Flags[element.flag] = (element:Get())
end

function Menu:_touched(flag)
    if not self._loading and self.OnChanged then
        self:_spawn(self.OnChanged, flag)
    end
end

function Menu:_encode(element)
    local kind = element.kind
    if kind == "hotkey" then
        return { Key = encodeKey(element.key), Mode = element.mode }
    elseif kind == "colorpicker" then
        return { Color = element.color:ToHex(), Alpha = element.alpha }
    end
    return element:Get()
end

function Menu:_applyValue(element, value)
    local kind = element.kind
    if kind == "hotkey" then
        if type(value) == "table" then
            element:SetKey(decodeKey(value.Key))
            element:SetMode(value.Mode)
        end
    elseif kind == "colorpicker" then
        if type(value) == "table" and type(value.Color) == "string" then
            pcall(function()
                element:Set(Color3.fromHex(value.Color), (tonumber(value.Alpha) or 255) / 255)
            end)
        end
    elseif element.Set then
        element:Set(value)
    end
end

function Menu:GetConfig()
    local out = {}
    for flag, element in pairs(self._saved) do
        out[flag] = self:_encode(element)
    end
    for flag, value in pairs(self._pending) do
        if out[flag] == nil then
            out[flag] = value
        end
    end
    return out
end

function Menu:ApplyConfig(config)
    self._loading = true
    local ok, err = pcall(function()
        for flag, value in pairs(config) do
            local element = self._saved[flag]
            if element then
                self:_applyValue(element, value)
            elseif not self._valueless[flag] then
                self._pending[flag] = value
            end
        end
    end)
    self._loading = false
    return ok, err
end

function Menu:_configPath(name)
    if type(name) ~= "string" or name == "" or name:find('[/\\:%*%?"<>|]') or name:find("%.%.") then
        error("config name must be a plain file name", 0)
    end
    return self.folder .. "/" .. name .. ".json"
end

function Menu:Save(name)
    return pcall(function()
        if not isfolder(self.folder) then
            makefolder(self.folder)
        end
        writefile(self:_configPath(name), HttpService:JSONEncode(self:GetConfig()))
    end)
end

function Menu:Load(name)
    local ok, config = pcall(function()
        return HttpService:JSONDecode(readfile(self:_configPath(name)))
    end)
    if not ok then
        return false, config
    end
    return self:ApplyConfig(config)
end

function Menu:Delete(name)
    return pcall(function()
        delfile(self:_configPath(name))
    end)
end

function Menu:Configs()
    local names = {}
    pcall(function()
        for _, path in ipairs(listfiles(self.folder)) do
            local name = path:match("([^/\\]+)%.json$")
            if name and pcall(self._configPath, self, name) then
                table.insert(names, name)
            end
        end
    end)
    table.sort(names)
    return names
end

function Menu:Unload()
    self._textOwner = nil
    self._unloaded = true
    for _, connection in ipairs(self._connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    self._connections = {}
    pcall(function()
        self.gui:Destroy()
    end)
    local env = (typeof(getgenv) == "function" and getgenv()) or _G
    if env.__GamesenseMenu == self then
        env.__GamesenseMenu = nil
    end
end

return GS
