-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/autorun/lovelyhud_init.lua
--[[
    lovelyHud
    Loads all files and sends the client files (plus the icons) to players.
]]

LovelyHud = LovelyHud or {}
LovelyHud.Version = "1.1.0"

-- Workshop ID of "lovelyHud Content" (only the icons, tools/build_workshop.py makes it). Players
-- download it when they join, however the server installed lovelyHud. nil: the server sends the
-- icons itself (needs FastDL or sv_allowdownload).
local CONTENT_PACK = "3815967489"

local clientFiles = {
    "lovelyhud/cl_lang.lua",
    "lovelyhud/lang/de.lua",
    "lovelyhud/cl_themes.lua",
    "lovelyhud/cl_draw.lua",
    "lovelyhud/cl_styles.lua",
    "lovelyhud/cl_modules.lua",
    "lovelyhud/cl_settings.lua",
    "lovelyhud/cl_hud.lua",
    "lovelyhud/cl_notify.lua",
    "lovelyhud/cl_weaponicons.lua",
    "lovelyhud/cl_weaponselect.lua",
    "lovelyhud/cl_scoreboard.lua",
    "lovelyhud/cl_hudui.lua",
    "lovelyhud/cl_adminmenu.lua",
    "lovelyhud/cl_f4menu.lua",
    "lovelyhud/cl_doors.lua",
    "lovelyhud/cl_chat.lua",
    "lovelyhud/cl_voice.lua",
    "lovelyhud/cl_banners.lua",
    "lovelyhud/cl_killfeed.lua",
    "lovelyhud/cl_locations.lua",
    "lovelyhud/cl_editor.lua",
    "lovelyhud/cl_ui.lua",
    "lovelyhud/cl_editor_chat.lua",
    "lovelyhud/cl_editor_locations.lua",
    "lovelyhud/cl_editor_server.lua",
    "lovelyhud/cl_editor_menu.lua",
}

-- "darkrp", "sandbox", or nil in every other gamemode (lovelyHud stays off there).
-- Checked once the gamemode has loaded, because autorun files run before it.
function LovelyHud.Gamemode()
    if LovelyHud.GamemodeKey == nil and GAMEMODE then
        local name = engine.ActiveGamemode()
        LovelyHud.GamemodeKey = (DarkRP ~= nil or name == "darkrp") and "darkrp" or name == "sandbox" and "sandbox" or false
    end
    return LovelyHud.GamemodeKey or nil
end

-- The master switch ("Enabled" in sh_config.lua, or the editor's Server tab)
function LovelyHud.IsOn()
    return LovelyHud.Config == nil or LovelyHud.Config.Enabled ~= false
end

-- Whether lovelyHud runs: in DarkRP or Sandbox, and while the master switch is on. Every part asks
-- this, so with the switch off GMod's, DarkRP's and other addons' own versions come back.
function LovelyHud.IsSupported()
    return LovelyHud.Gamemode() ~= nil and LovelyHud.IsOn()
end

-- Admins and superadmins (which usergroups count: sh_config.lua, or the editor's Server tab)
function LovelyHud.IsAdmin(ply)
    return IsValid(ply) and (ply:IsSuperAdmin() or LovelyHud.Config.AdminGroups[ply:GetUserGroup()] == true)
end

-- true: every player makes their own HUD. false: everyone sees the HUD the admins saved.
function LovelyHud.PlayersCanEdit()
    return LovelyHud.Config.Editing[LovelyHud.Gamemode()] == "everyone"
end

-- May this player open the editor? With the master switch off only superadmins, who get just
-- the Server tab there, to turn lovelyHud back on.
function LovelyHud.CanEdit(ply)
    if LovelyHud.Gamemode() == nil then return false end
    if not LovelyHud.IsOn() then return IsValid(ply) and ply:IsSuperAdmin() end
    return LovelyHud.PlayersCanEdit() or LovelyHud.IsAdmin(ply)
end

-- Chat settings (superadmins set them): icons per rank and job, only GMod's own icon16 pictures
function LovelyHud.SanitizeChatConfig(data)
    data = istable(data) and data or {}
    local out = { ranks = {}, jobs = {}, timestamps = data.timestamps == true, tags = data.tags == true }
    for _, kind in ipairs({ "ranks", "jobs" }) do
        for name, icon in pairs(istable(data[kind]) and data[kind] or {}) do
            if isstring(name) and #name <= 64 and isstring(icon) and string.match(icon, "^icon16/[%w_%-]+%.png$") then
                out[kind][name] = icon
            end
        end
    end
    return out
end

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("lovelyhud/sh_config.lua")
    AddCSLuaFile("lovelyhud/sh_serverconfig.lua")
    for _, path in ipairs(clientFiles) do AddCSLuaFile(path) end

    if CONTENT_PACK then
        resource.AddWorkshop(CONTENT_PACK)
    else
        for _, name in ipairs(file.Find("materials/lovelyhud/*.png", "GAME")) do
            resource.AddFile("materials/lovelyhud/" .. name)
        end
        for _, name in ipairs(file.Find("materials/lovelyhud/weapons/*.png", "GAME")) do
            resource.AddFile("materials/lovelyhud/weapons/" .. name)
        end
    end

    include("lovelyhud/sh_config.lua")
    include("lovelyhud/sh_serverconfig.lua")
    include("lovelyhud/sv_lovelyhud.lua")
    include("lovelyhud/sv_locations.lua")
    return
end

include("lovelyhud/sh_config.lua")
include("lovelyhud/sh_serverconfig.lua")
for _, path in ipairs(clientFiles) do include(path) end

