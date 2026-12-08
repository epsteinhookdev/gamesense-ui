-- Gamesense UI example: every tab gamesense has, a few dummy controls on each.
-- Run in Volt: loadstring(readfile("Gamesense.luau"))() must resolve, then
--   loadstring(readfile("gamesense-ui/example.luau"))()
-- Nothing here touches the game. Callbacks only append to _G.gs_example_log.

local GS = loadstring(readfile("Gamesense.luau"), "Gamesense")()
local menu = GS.new({ ToggleKey = Enum.KeyCode.Insert, ConfigFolder = "Gamesense/configs" })

_G.gs_example_log = {}
local function log(name)
    return function(...)
        table.insert(_G.gs_example_log, { name, ... })
    end
end

-- Rage
local rage = menu:Tab({ Name = "Rage" })
local aim = rage:Groupbox({ Name = "Aimbot", X = 0, W = 12, Y = 0, H = 24 })
local rageOn = aim:Checkbox({ Name = "Enabled", Flag = "rage_on", Callback = log("rage_on") })
rageOn:Hotkey({ Default = Enum.UserInputType.MouseButton2, Mode = "On hotkey", Flag = "rage_key", Callback = log("rage_key") })
aim:Combo({ Name = "Target selection", Items = { "Cycle", "Near crosshair", "Highest damage", "Lowest ping" }, Default = "Near crosshair", Flag = "rage_target" })
aim:Multiselect({ Name = "Target hitbox", Items = { "Head", "Chest", "Stomach", "Arms", "Legs" }, Default = { "Head", "Chest" }, Flag = "rage_hitbox" })
aim:Checkbox({ Name = "Automatic fire", Flag = "rage_autofire" })
aim:Checkbox({ Name = "Silent aim", Flag = "rage_silent" })
aim:Slider({ Name = "Maximum FOV", Min = 1, Max = 180, Default = 30, Unit = "°", Flag = "rage_fov" })
aim:Slider({ Name = "Minimum hit chance", Min = 0, Max = 100, Default = 0, Unit = "%", Tips = { [0] = "Off" }, Flag = "rage_hc" })
aim:Slider({ Name = "Minimum damage", Min = 0, Max = 126, Default = 20, Tips = { [0] = "Auto", [101] = "HP+1" }, Flag = "rage_dmg" })
local other = rage:Groupbox({ Name = "Other", X = 12, W = 12, Y = 0, H = 24 })
other:Checkbox({ Name = "Remove spread", Color = GS.Risky, Flag = "rage_nospread" })
other:Checkbox({ Name = "Quick stop", Flag = "rage_qs" }):Hotkey({ Mode = "Toggle", Flag = "rage_qs_key" })
other:Slider({ Name = "Delay shot", Min = 0, Max = 200, Default = 25, Step = 0.01, Unit = "s", Flag = "rage_delay" })
other:Button({ Name = "Reset aimbot", Callback = log("rage_reset") })

-- Anti-aim
local aa = menu:Tab({ Name = "Anti-aim" })
local angles = aa:Groupbox({ Name = "Anti-aimbot angles", X = 0, W = 12, Y = 0, H = 24 })
local aaOn = angles:Checkbox({ Name = "Enabled", Flag = "aa_on" })
local pitch = angles:Combo({ Name = "Pitch", Items = { "Off", "Default", "Up", "Down", "Minimal", "Random" }, Default = "Down", Flag = "aa_pitch" })
local yaw = angles:Combo({ Name = "Yaw", Items = { "Off", "180", "Spin", "Static", "180 Z", "Crosshair" }, Default = "180", Flag = "aa_yaw" })
local yawOffset = angles:Slider({ Min = -180, Max = 180, Default = 0, Unit = "°", Flag = "aa_yaw_offset" })
local jitter = angles:Slider({ Name = "Yaw jitter", Min = 0, Max = 180, Default = 0, Unit = "°", Tips = { [0] = "Off" }, Flag = "aa_jitter" })
aaOn:Shows({ pitch, yaw, yawOffset, jitter })
local fake = aa:Groupbox({ Name = "Fake lag", X = 12, W = 12, Y = 0, H = 12 })
fake:Checkbox({ Name = "Enabled", Flag = "fl_on" }):Hotkey({ Mode = "Always on", Flag = "fl_key" })
fake:Slider({ Name = "Limit", Min = 1, Max = 14, Default = 6, Flag = "fl_limit" })
local aaOther = aa:Groupbox({ Name = "Other", X = 12, W = 12, Y = 12, H = 12 })
aaOther:Checkbox({ Name = "Slow motion", Flag = "aa_slow" }):Hotkey({ Default = Enum.KeyCode.LeftShift, Flag = "aa_slow_key" })
aaOther:Checkbox({ Name = "Leg movement", Flag = "aa_legs" })

-- Legit
local legit = menu:Tab({ Name = "Legit" })
local legitAim = legit:Groupbox({ Name = "Aimbot", X = 0, W = 12, Y = 0, H = 24 })
legitAim:Checkbox({ Name = "Enabled", Flag = "legit_on" }):Hotkey({ Default = Enum.UserInputType.MouseButton1, Flag = "legit_key" })
legitAim:Slider({ Name = "Speed", Min = 1, Max = 100, Default = 25, Unit = "%", Flag = "legit_speed" })
legitAim:Slider({ Name = "Field of view", Min = 0, Max = 200, Default = 40, Step = 0.1, Unit = "°", Flag = "legit_fov" })
legitAim:Multiselect({ Name = "Hitboxes", Items = { "Head", "Chest", "Stomach" }, Default = { "Head" }, Flag = "legit_hitbox" })
local trigger = legit:Groupbox({ Name = "Triggerbot", X = 12, W = 12, Y = 0, H = 24 })
trigger:Checkbox({ Name = "Enabled", Flag = "trig_on" }):Hotkey({ Default = Enum.KeyCode.LeftAlt, Flag = "trig_key" })
trigger:Slider({ Name = "Reaction time", Min = 0, Max = 500, Default = 80, Unit = "ms", Flag = "trig_delay" })

-- Visuals
local visuals = menu:Tab({ Name = "Visuals" })
local esp = visuals:Groupbox({ Name = "Player ESP", X = 0, W = 12, Y = 0, H = 24 })
esp:Checkbox({ Name = "Teammates", Flag = "esp_team" })
esp:Checkbox({ Name = "Bounding box", Flag = "esp_box" }):ColorPicker({ Default = Color3.new(1, 1, 1), Flag = "esp_box_col" })
esp:Checkbox({ Name = "Health bar", Flag = "esp_hp" })
esp:Checkbox({ Name = "Name", Flag = "esp_name" }):ColorPicker({ Default = Color3.new(1, 1, 1), Flag = "esp_name_col" })
esp:Checkbox({ Name = "Glow", Flag = "esp_glow" }):ColorPicker({ Default = Color3.fromRGB(180, 60, 120), Alpha = 0.6, Flag = "esp_glow_col" })
esp:Combo({ Name = "Chams", Items = { "Off", "Flat", "Textured", "Glow" }, Flag = "esp_chams" })
local effects = visuals:Groupbox({ Name = "Effects", X = 12, W = 12, Y = 0, H = 24 })
effects:Checkbox({ Name = "Remove flashbang", Flag = "fx_noflash" })
effects:Checkbox({ Name = "Remove smoke", Flag = "fx_nosmoke" })
effects:Slider({ Name = "Override FOV", Min = 60, Max = 135, Default = 90, Unit = "°", Flag = "fx_fov" })
effects:Label({ Name = "World color" }):ColorPicker({ Default = Color3.fromRGB(90, 90, 110), Flag = "fx_world_col" })
effects:Checkbox({ Name = "Third person", Flag = "fx_tp" }):Hotkey({ Default = Enum.KeyCode.V, Mode = "Toggle", Flag = "fx_tp_key" })

-- Misc
local misc = menu:Tab({ Name = "Misc" })
local miscLeft = misc:Groupbox({ Name = "Miscellaneous", X = 0, W = 12, Y = 0, H = 24 })
miscLeft:Checkbox({ Name = "Hit sound", Flag = "misc_hitsound" })
miscLeft:Combo({ Name = "Hit sound type", Items = { "Skeet", "Neverlose", "Bubble", "Bell" }, Flag = "misc_hitsound_type" })
miscLeft:Checkbox({ Name = "Log damage dealt", Flag = "misc_hitlog" })
miscLeft:Textbox({ Default = "clantag", Flag = "misc_clantag" })
local movement = misc:Groupbox({ Name = "Movement", X = 12, W = 12, Y = 0, H = 12 })
movement:Checkbox({ Name = "Bunny hop", Flag = "mv_bhop" })
movement:Checkbox({ Name = "Air strafe", Flag = "mv_strafe" })
movement:Checkbox({ Name = "Speed", Color = GS.Risky, Flag = "mv_speed" }):Hotkey({ Default = Enum.KeyCode.C, Flag = "mv_speed_key" })
local settings = misc:Groupbox({ Name = "Settings", X = 12, W = 12, Y = 12, H = 12 })
settings:Label({ Name = "Menu key" }):Hotkey({ Default = Enum.KeyCode.Insert, Mode = "Toggle", Save = false,
    KeyChanged = function(key)
        if key and key.EnumType == Enum.KeyCode then
            menu:SetToggleKey(key)
        end
    end })
settings:Label({ Name = "Menu color" }):ColorPicker({ Default = menu.accent, MenuColor = true, Flag = "menu_color" })
settings:Combo({ Name = "DPI scale", Items = GS.DPI, Default = "100%", Save = false, Callback = function(v) menu:SetDPI(v) end })
settings:Checkbox({ Name = "Lock menu layout", Callback = function(on) menu:LockLayout(on) end })
settings:Button({ Name = "Reset menu layout", Callback = function() menu:ResetLayout() end })
settings:Button({ Name = "Unload", Callback = function() menu:Unload() end })

-- Skins
local skins = menu:Tab({ Name = "Skins" })
local knife = skins:Groupbox({ Name = "Knife options", X = 0, W = 12, Y = 0, H = 24 })
knife:Checkbox({ Name = "Override knife", Flag = "sk_knife_on" })
knife:Listbox({ Items = { "Bayonet", "Bowie", "Butterfly", "Falchion", "Flip", "Gut", "Huntsman", "Karambit", "M9 Bayonet", "Navaja", "Shadow Daggers", "Stiletto", "Talon", "Ursus" }, Height = 250, Search = true, Flag = "sk_knife" })
local glove = skins:Groupbox({ Name = "Glove options", X = 12, W = 12, Y = 0, H = 24 })
glove:Checkbox({ Name = "Override gloves", Flag = "sk_glove_on" })
glove:Combo({ Name = "Model", Items = { "Bloodhound", "Driver", "Hand wraps", "Moto", "Specialist", "Sport" }, Flag = "sk_glove" })
glove:Slider({ Name = "Wear", Min = 0, Max = 100, Default = 1, Step = 0.01, Flag = "sk_wear" })
glove:Textbox({ Default = "name tag", Flag = "sk_nametag" })

-- Players
local playersTab = menu:Tab({ Name = "Players" })
local list = playersTab:Groupbox({ Name = "Players", X = 0, W = 12, Y = 0, H = 24 })
local names = {}
for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
    table.insert(names, plr.Name)
end
local playerList = list:Listbox({ Items = names, Height = 300, Search = true, Save = false, Callback = log("player_pick") })
list:Button({ Name = "Refresh", Callback = function()
    local fresh = {}
    for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
        table.insert(fresh, plr.Name)
    end
    playerList:SetItems(fresh)
end })
local adjust = playersTab:Groupbox({ Name = "Adjustments", X = 12, W = 12, Y = 0, H = 24 })
adjust:Checkbox({ Name = "Whitelist", Save = false })
adjust:Checkbox({ Name = "Prioritize", Save = false })
adjust:Combo({ Name = "Force body yaw", Items = { "Off", "Left", "Right" }, Save = false })
adjust:Label({ Name = "Override color" }):ColorPicker({ Default = Color3.fromRGB(255, 80, 80), Save = false })

-- Config
local config = menu:Tab({ Name = "Config" })
local presets = config:Groupbox({ Name = "Presets", X = 0, W = 12, Y = 0, H = 24 })
local configList = presets:Listbox({ Items = menu:Configs(), Height = 200, Save = false })
local configName = presets:Textbox({ Default = "default", Save = false })
local status = presets:Label({ Name = "" })
local function refresh()
    configList:SetItems(menu:Configs())
end
configList:OnChanged(function(name)
    if name then
        configName:Set(name)
    end
end)
presets:Button({ Name = "Save", Callback = function()
    local ok, err = menu:Save(configName:Get())
    status:Set(ok and "Saved" or tostring(err))
    refresh()
end })
presets:Button({ Name = "Load", Callback = function()
    local ok, err = menu:Load(configName:Get())
    status:Set(ok and "Loaded" or tostring(err))
end })
presets:Button({ Name = "Delete", Callback = function()
    local ok, err = menu:Delete(configName:Get())
    status:Set(ok and "Deleted" or tostring(err))
    refresh()
end })
presets:Button({ Name = "Refresh", Callback = refresh })
local lua = config:Groupbox({ Name = "Lua", X = 12, W = 12, Y = 0, H = 24 })
lua:Checkbox({ Name = "Allow unsafe scripts", Color = GS.Risky, Flag = "lua_unsafe" })
lua:Listbox({ Items = { "example.lua", "hitlogs.lua", "indicators.lua" }, Height = 120, Save = false })
lua:Button({ Name = "Load script", Callback = log("lua_load") })

menu.OnChanged = function(flag)
    table.insert(_G.gs_example_log, { "flag", flag, menu.Flags[flag] })
end

_G.gs_example = { GS = GS, menu = menu }
return menu
