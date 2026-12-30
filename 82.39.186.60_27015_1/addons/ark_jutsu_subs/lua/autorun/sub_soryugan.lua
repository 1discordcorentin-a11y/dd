-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_soryugan.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

if SERVER then include("ark_sv_blocs/autorun/sub_soryugan.lua")() end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sub_soryugan.lua, plus envoyee aux joueurs

if CLIENT then

net.Receive("ArkMugen_TP_FX", function()
    local pos = net.ReadVector()

    ParticleEffect("arkaia_0_mugen_pupils", pos, Angle(0,0,0), nil)
end)

local lastMugenTPSent = 0
local mugenTPPressed = false
hook.Add("Think", "ArkSubSoryugan_TeleportCL", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    if not lp:GetNWBool("MugenPupilsActive", false) then
        mugenTPPressed = false
        return
    end
    local speKey = Ark_GetKeyCodeForAction and Ark_GetKeyCodeForAction("pupille_special")
    if not speKey then
        mugenTPPressed = false
        return
    end
    -- Pas de TP quand on tape dans le chat / la console / un champ texte.
    if lp:IsTyping() or gui.IsConsoleVisible() or IsValid(vgui.GetKeyboardFocus()) then
        mugenTPPressed = false
        return
    end
    if input.IsButtonDown(speKey) then
        if mugenTPPressed then return end
        mugenTPPressed = true
        -- appui pris par une technique en cours (sh_ark_touche_e.lua) : relacher la touche avant un saut
        if ARK_ToucheEPrise and ARK_ToucheEPrise(lp) then return end
        if CurTime() - lastMugenTPSent < 0.1 then return end
        lastMugenTPSent = CurTime()
        net.Start("ARK_Mugen_TeleportRequest")
        net.SendToServer()
    else
        mugenTPPressed = false
    end
end)

local MugenDetected = {}

net.Receive("ARK_MUGEN_DETECT_SYNC", function()
    MugenDetected = {}
    local count = net.ReadUInt(16)
    for i = 1, count do
        local ent = net.ReadEntity()
        if IsValid(ent) and (ent:IsPlayer() or (ent.GetClass and ent:GetClass() == "player")) then
            MugenDetected[#MugenDetected + 1] = ent
        end
    end
end)

local colMugenBlue = Color(80, 220, 255)
local colMugenRed  = Color(255, 40, 220)

local function MugenSameFaction(lp, target)
    if not IsValid(lp) or not IsValid(target) then return false end
    if lp == target then return false end
    local mine = tostring(lp:GetNWString("CharacterFaction", ""))
    local his  = tostring(target:GetNWString("CharacterFaction", ""))
    if mine == "" or his == "" then return false end
    return mine == his
end

hook.Add("PreDrawTranslucentRenderables", "ArkSubSoryugan_WallhackHalos", function(bDepth, bSky)
    -- Les passes profondeur/skybox ne demandent pas de contours.
    if bDepth or bSky then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:GetNWBool("MugenPupilsActive", false) then
        if #MugenDetected > 0 then MugenDetected = {} end
        return
    end
    if #MugenDetected == 0 then return end

    local vr = ply:GetNWFloat("Mugen_VisionRange", 0)
    if vr <= 0 then return end
    local maxSqr = vr * vr
    local myPos  = ply:GetPos()

    local blue, red = {}, {}
    for _, target in ipairs(MugenDetected) do
        if not IsValid(target) or not target:IsPlayer() or not target:Alive() then continue end
        if target == ply then continue end
        if myPos:DistToSqr(target:GetPos()) > maxSqr then continue end
        if target:GetNWBool("ARK_InStaffMode", false) then continue end
        if target:GetNWBool("Ark_KamuiActive", false) then continue end
        if target:GetNWBool("Ark_PalourdeInvisible", false) then continue end
        if target:GetNWBool("Ark_ConvoiTombe", false) then continue end   -- tombe au convoi : plus la
        if MugenSameFaction(ply, target) then
            blue[#blue + 1] = target
        else
            red[#red + 1] = target
        end
    end

    if not CustomOutline then return end
    CustomOutline.AddOutline(blue, colMugenBlue, "Soryugan.Allies")
    CustomOutline.AddOutline(red, colMugenRed, "Soryugan.Enemies")
end)

hook.Add("RenderScreenspaceEffects", "ArkSubSoryugan_RenderBlur", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local endTime = ply:GetNWFloat("MugenBlurEnd", 0)
    if endTime > CurTime() then

        DrawMotionBlur(0.1, 0.5, 0.05)
    end
end)

end

