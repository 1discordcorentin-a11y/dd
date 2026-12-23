-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/ld_scp173_teleport_preview.lua
if SERVER then
    AddCSLuaFile()
    return
end

-- Valide l'apercu client avec des traces partagees (Player, Vector -> boolean).
-- La destination reelle reste validee serveur, notamment avec util.IsInWorld.
local function canPreviewTeleport(ply, pos)
    if not IsValid(ply) or not isvector(pos) then return false end
    local world = _G.guthscp.world
    if not world.is_ground(pos) then return false end
    local placement = world.safe_entity_trace(ply, pos)
    if placement.Hit or placement.StartSolid or placement.AllSolid then return false end
    local path = util.TraceLine({
        start = ply:EyePos(),
        endpos = pos + Vector(0, 0, 36),
        filter = ply,
        mask = MASK_PLAYERSOLID,
    })
    return not path.Hit
end

-- Remplace seulement la validation visuelle de GuthSCP 173 (aucun parametre/retour).
local function install()
    local guth = _G.guthscp
    local module = guth and guth.modules and guth.modules.guthscp173
    if not module or not guth.world then return end
    module.can_teleport_to = canPreviewTeleport
end

install()
timer.Simple(0, install)
hook.Add("InitPostEntity", "LD.SCP173.TeleportPreview", install)
hook.Add("OnReloaded", "LD.SCP173.TeleportPreview", install)
hook.Add("guthscp.config:applied", "LD.SCP173.TeleportPreview", function(id)
    if id == "guthscp173" then install() end
end)

