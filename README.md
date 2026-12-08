# gamesense-ui

Single-file gamesense-style menu library for Roblox executors. No dependencies.

Load it:

```lua
local Lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/epsteinhookdev/gamesense-ui/main/skeet-ui.luau"), "skeet_ui")()
local W = Lib.new({ Name = "my script" })
local tab = W:AddMenu({ Name = "Main", Icon = "misc" })
local sec = tab:AddSection({ Name = "Features", Position = "left" })
sec:AddToggle({ Name = "Feature", Default = false })
```

API is in the header of `skeet-ui.luau`.
