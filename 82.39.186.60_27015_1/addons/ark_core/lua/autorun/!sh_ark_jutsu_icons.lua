-- oink.industries
-- lua source: addons/ark_core/lua/autorun/!sh_ark_jutsu_icons.lua
-- Chemins communs aux arbres, au menu combat et au HUD.
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ark_core/cl_jutsu_icon_aliases.lua")
    return
end

local available = {}
local paths = include("ark_core/cl_jutsu_icon_aliases.lua")
local aliases, fallback = paths.aliases, paths.fallback

function ARK_JutsuIconPath(path)
    if not isstring(path) or path == "" then return "ark/jutsus/default.png" end
    path = path:gsub("^materials/", "")
    local stem = path:gsub("%.png$", ""):gsub("%.vmt$", "")
    local target = aliases[stem] or stem
    local hd = target:find("^ark_nature/") or target:find("^ark_sub_hd/")
        or target:find("^ark_clans_hd/") or target:find("^ark_kg_hd/")
        or target:find("^ark_arts_hd/") or target:find("^ark_classes_hd/")
        or target:find("^ark_medical_hd/")
    if hd then
        if available[target] == nil then
            available[target] = file.Exists("materials/" .. target .. ".vmt", "GAME")
        end
        if available[target] then return target end
    end
    -- Les anciens fichiers restent utilisables avant la republication du contenu.
    if path:find("%.jpg$") or path:find("%.jpeg$") then return path end
    return (fallback[stem] or stem) .. ".png"
end

concommand.Add("ark_icones_recharger", function()
    table.Empty(available)
end)

