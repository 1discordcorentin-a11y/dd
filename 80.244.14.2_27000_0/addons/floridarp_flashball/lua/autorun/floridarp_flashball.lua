-- oink.industries
-- lua source: addons/floridarp_flashball/lua/autorun/floridarp_flashball.lua
if SERVER then AddCSLuaFile() end

FloridaRPFlashBall = FloridaRPFlashBall or {}
local FB = FloridaRPFlashBall
FB.Range = 1200
FB.FireDelay = 2
FB.SourceWeapon = "m9k_1887winchester"

-- Realistic Police est seul responsable du corps, des mouvements, de la caméra,
-- du temps d'immobilisation et du relevement. Aucun ragdoll ni Freeze maison.
if CLIENT then return end

FB.RepeatDelay = 8 -- protection contre les tirs Flash-Ball répétés sur la même victime
local lastHit = setmetatable({}, {__mode = "k"})
local missingNotice = setmetatable({}, {__mode = "k"})

function FB.Stun(ply, attacker)
    if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return false end
    if ply == attacker or ply:InVehicle() or ply:GetMoveType() == MOVETYPE_NOCLIP then return false end
    if (lastHit[ply] or 0) > CurTime() then return false end

    local rpt = Realistic_Police
    if not rpt or type(rpt.Tazz) ~= "function" then
        if IsValid(attacker) and attacker:IsPlayer() and (missingNotice[attacker] or 0) <= CurTime() then
            attacker:ChatPrint("[Florida RP] Flash-Ball : le système Tazer Realistic Police est introuvable.")
            missingNotice[attacker] = CurTime() + 8
        end
        return false
    end

    -- Respecte les immunités du Tazer configurées dans Realistic Police.
    local immune = rpt.CantBeStun
    if type(immune) == "table" and immune[team.GetName(ply:Team())] then return false end

    -- Même appel que weapon_rpt_stungun fourni par le serveur.
    -- Aucun autre système de ragdoll ne doit tourner en parallèle.
    lastHit[ply] = CurTime() + FB.RepeatDelay
    local ok, err = pcall(rpt.Tazz, ply)
    if not ok then
        ErrorNoHalt("[FloridaRP Flash-Ball] Realistic_Police.Tazz : " .. tostring(err) .. "\n")
        return false
    end

    -- Même remise en position des os et même événement que le Tazer.
    if type(rpt.ResetBonePosition) == "function" then
        if rpt.ManipulateBoneCuffed ~= nil then
            rpt.ResetBonePosition(rpt.ManipulateBoneCuffed, ply)
        end
        if rpt.ManipulateBoneSurrender ~= nil then
            rpt.ResetBonePosition(rpt.ManipulateBoneSurrender, ply)
        end
    end
    hook.Run("RealisticPolice:Tazz", ply, attacker)
    return true
end

