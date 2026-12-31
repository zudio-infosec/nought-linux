-- ───────────────────────────────────────────────────────────────────────
--  NOTHING - Hyprland config (Lua API, Hyprland ≥ 0.56)
--  Lives at hypr/hyprland.lua (clone) and ~/.config/hypr/hyprland.lua
--  (install). Split files are hypr/hyprland/*.lua, loaded with require.
--  API reference: /usr/share/hypr/stubs/hl.meta.lua
-- ───────────────────────────────────────────────────────────────────────

local src = debug.getinfo(1, "S").source:sub(2)
if not src:match("^/") then
    src = (os.getenv("PWD") or ".") .. "/" .. src
end
HYPR_DIR = src:match("^(.*)/[^/]+$")
assert(HYPR_DIR, "could not locate hypr/")

local function fileExists(path)
    local fh = io.open(path)
    if not fh then return false end
    fh:close()
    return true
end

-- Clone: parent of hypr/ has quickshell/. Installed: parent is ~/.config,
-- but hypr/ also lives directly under ~/.config, so the shell can be at
-- ~/.config/quickshell/nothing. Check both, then NOTHING_ROOT, then the
-- directory this file sits in. Guessing wrong leaves Hyprland running
-- with no shell at all (blank screen, bare cursor), so every candidate
-- is tried before asserting.
local parent = HYPR_DIR:match("^(.*)/[^/]+$")
local candidates = {
    parent,                                  -- clone: <root>/hypr/hyprland.lua
    (os.getenv("NOTHING_ROOT") or ""),        -- set by the session launcher
    (os.getenv("HOME") or "") .. "/.config",  -- installed: ~/.config/quickshell/nothing
    parent .. "/..",                         -- last resort: normalize
}
ROOT = nil
for _, root in ipairs(candidates) do
    if root ~= "" and fileExists(root .. "/quickshell/nothing/shell.qml") then
        ROOT = root
        break
    end
end
if not ROOT then
    -- Last chance: the installed shell is a known path even if the rest
    -- of the tree moved. This is the one that matters for a plain
    -- "Hyprland" login that never sets NOTHING_ROOT. Prefer ~/.config
    -- (the live, edited copy) over the older full clone in ~/.hypr_nothing.
    local home = os.getenv("HOME") or ""
    if fileExists(home .. "/.config/quickshell/nothing/shell.qml") then
        ROOT = home .. "/.config"
    elseif fileExists(home .. "/.hypr_nothing/quickshell/nothing/shell.qml") then
        ROOT = home .. "/.hypr_nothing"
    end
end
assert(ROOT, "could not locate the rice root; set NOTHING_ROOT")
shellDir = ROOT .. "/quickshell/nothing"

pcall(require, "hyprland.permissions")

require("hyprland.variables")
-- Registers lua:essential. Before general, which is where a layout is
-- chosen: the name has to exist by the time something asks for it.
require("hyprland.layouts.essential")
require("hyprland.env")
require("hyprland.monitors")
require("hyprland.execs")
require("hyprland.general")
require("hyprland.animations")
require("hyprland.keybinds")
require("hyprland.rules")

local function loadLua(path)
    if not fileExists(path) then return false end
    dofile(path)
    return true
end

-- Settings > Input > Shortcuts writes this one; nothing here if nothing
-- has ever been rebound. Before custom.lua/local.lua, which are the
-- user's own and should get the last word if they ever touch the same
-- key.
loadLua(HYPR_DIR .. "/keybind-overrides.lua")

local hyprConf = (os.getenv("HOME") or "") .. "/.config/hypr"
if not loadLua(hyprConf .. "/custom.lua") then
    loadLua(HYPR_DIR .. "/custom.lua")
end
if not loadLua(hyprConf .. "/local.lua") then
    loadLua(HYPR_DIR .. "/local.lua")
end
