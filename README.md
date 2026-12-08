# gamesense-ui

Single-file gamesense menu library for Roblox executors. No dependencies.

Load it:

```lua
local GS = loadstring(game:HttpGet("https://raw.githubusercontent.com/epsteinhookdev/gamesense-ui/main/Gamesense.luau"))()
local menu = GS.new({ ToggleKey = Enum.KeyCode.Insert })
```

Full API and setup notes are in the header of `Gamesense.luau`. `example.luau` builds every tab with dummy controls.
