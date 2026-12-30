-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/yoton_visage.lua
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

-- Yoton : Visage de Lave
-- La cible est enfermée dans une boule de lave tenue par le lanceur.
-- Rendu 100% client (PostPlayerDraw sur le lanceur, comme le carry) :
-- ni entité ni SetNoDraw → pas de souci de rendu. Distance réglable
-- aux flèches HAUT / BAS, caméra + overlay lave pour la victime.
-- Côté serveur, la prisonnière est tenue comme un joueur porté sur le dos : ni
-- parent ni volume, posée à chaque tick (voir PRISONS).
-- ───────────────────────────────────────────────────────────────

AddCSLuaFile()

local JID         = "yoton_visage"
local GUMBALL_MDL = "models/arkaia/slayn/1100/gumball_yoton.mdl"
local IDLE_SEQ    = "base_hand_idle_loop"
local SND_GRAB    = "slayn/arkaia/arkaia_yoton/044_zac_base_elasticslingshot_oc.wav"
local FX_GRAB     = "arkaia_yoton_hit_poing"

-- =====================================================================
-- ============================== SERVER ===============================
-- =====================================================================
if SERVER then include("ark_sv_blocs/autorun/yoton_visage.lua")(SND_GRAB, JID, FX_GRAB) return end  -- 19/12 : le serveur s'arrete ici (la suite est le rendu client). 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/yoton_visage.lua, plus envoyee aux joueurs

-- =====================================================================
-- ============================== CLIENT ===============================
-- =====================================================================
local matOverlay = Material("models/arkaia/slayn/1100/yoton_visage_overlay.png", "smooth")

-- Position monde de la boule : devant le lanceur, posée au sol, alignée
-- sur la main droite (trace anti-mur) — repris de la version d'origine.
local function GetGumballPos(caster)
    local aim = caster:GetAimVector(); aim.z = 0; aim:Normalize()
    local dist = caster:GetNWInt("Ark_YotonDistance", 300)
    local base = caster:GetPos() + aim * dist

    local trDown = util.TraceLine({
        start  = base + Vector(0, 0, 1000),
        endpos = base - Vector(0, 0, 100),
        mask   = MASK_NPCWORLDSTATIC,
    })
    local pos = trDown.HitPos + Vector(0, 0, 80)

    local hb = caster:LookupBone("ValveBiped.Bip01_R_Hand")
    if hb then
        local m = caster:GetBoneMatrix(hb)
        if m then
            local fwd = util.TraceLine({ start = m:GetTranslation(), endpos = pos, mask = MASK_NPCWORLDSTATIC })
            if fwd.Hit then pos = fwd.HitPos end
        end
    end
    return pos, aim
end

local function CleanupCaster(caster)
    if caster.YotonFakeTarget and ARK_RemoveFakePlayer then
        ARK_RemoveFakePlayer(caster.YotonFakeTarget)
        caster.YotonFakeTarget = nil
    end
    if IsValid(caster.YotonGumball) then
        caster.YotonGumball:Remove()
    end
    caster.YotonGumball = nil
    caster._yotonLerp   = nil
end

-- 19/12 : un lanceur qui quitte en pleine prise n'est plus dans player.GetAll() : sa boule et la copie de sa
-- cible (modeles client) restaient chez chaque joueur jusqu'a la fin de la session.
hook.Add("EntityRemoved", "Ark_Yoton_LanceurParti", function(ent)
    if ent.YotonFakeTarget or ent.YotonGumball then CleanupCaster(ent) end
end)

local function StartCleanupTimer()
    if timer.Exists("Ark_Yoton_CleanupFake") then return end
    timer.Create("Ark_Yoton_CleanupFake", 0.5, 0, function()
        local anyActive = false
        for _, p in ipairs(player.GetAll()) do
            if p.YotonFakeTarget or IsValid(p.YotonGumball) then
                if not IsValid(p:GetNWEntity("Ark_YotonTarget")) then
                    CleanupCaster(p)
                else
                    anyActive = true
                end
            end
        end
        if not anyActive then timer.Remove("Ark_Yoton_CleanupFake") end
    end)
end

-- Cache la vraie cible piégée : corps (PrePlayerDraw) + tête bonemergée
-- séparée (ARKHead, qui se dessine toute seule). Restore quand relâchée.
local trappedHeads = {}
local function StartHeadRestoreTimer()
    if timer.Exists("Ark_Yoton_HeadRestore") then return end
    timer.Create("Ark_Yoton_HeadRestore", 0.25, 0, function()
        local any = false
        for p in pairs(trappedHeads) do
            if not IsValid(p) then trappedHeads[p] = nil continue end
            if not p:GetNWBool("Ark_YotonTrapped", false) then
                if IsValid(p.ARKHead) and not p:GetNWBool("Ark_HideHead", false) then p.ARKHead:SetNoDraw(false) end
                trappedHeads[p] = nil
            else
                any = true
            end
        end
        if not any then timer.Remove("Ark_Yoton_HeadRestore") end
    end)
end

hook.Add("PrePlayerDraw", "Ark_Yoton_HideTarget", function(p)
    if not p:GetNWBool("Ark_YotonTrapped", false) then return end
    if IsValid(p.ARKHead) then p.ARKHead:SetNoDraw(true) end
    if not trappedHeads[p] then
        trappedHeads[p] = true
        StartHeadRestoreTimer()
    end
    return true
end)

-- Dessine la boule + la cible à l'intérieur, ancrées au lanceur
hook.Add("PostPlayerDraw", "Ark_Yoton_Render", function(caster)
    local target = caster:GetNWEntity("Ark_YotonTarget")
    if not IsValid(target) then
        if caster.YotonFakeTarget or IsValid(caster.YotonGumball) then CleanupCaster(caster) end
        return
    end
    if not ARK_CreateFakePlayer then return end

    -- Copie clientside de la cible (corps + tête)
    local fp = caster.YotonFakeTarget
    if not ARK_IsFakePlayerValid(fp) or fp.modelName ~= target:GetModel() then
        if fp then ARK_RemoveFakePlayer(fp) end
        fp = ARK_CreateFakePlayer(target)
        caster.YotonFakeTarget = fp
        StartCleanupTimer()
    end
    if not fp then return end

    if not IsValid(caster.YotonGumball) then
        caster.YotonGumball = ClientsideModel(GUMBALL_MDL)
        if IsValid(caster.YotonGumball) then
            caster.YotonGumball:SetNoDraw(true)
            caster.YotonGumball:SetModelScale(1.5, 0)
        end
    end

    local pos, aim    = GetGumballPos(caster)
    caster._yotonLerp = LerpVector(FrameTime() * 8, caster._yotonLerp or pos, pos)
    pos = caster._yotonLerp
    local ang = aim:Angle()

    -- Cible à l'intérieur
    ARK_DrawFakePlayer(fp, pos - Vector(0, 0, 40), ang, IDLE_SEQ)

    -- Boule par-dessus
    if IsValid(caster.YotonGumball) then
        caster.YotonGumball:SetPos(pos)
        caster.YotonGumball:SetAngles(ang)
        caster.YotonGumball:DrawModel()
    end
end)

-- Caméra de la victime : vue depuis la boule, dans l'axe du lanceur
hook.Add("CalcView", "Ark_Yoton_CalcView", function(ply, origin, angles, fov)
    if not ply:GetNWBool("Ark_YotonTrapped", false) then return end
    local caster = ply:GetNWEntity("Ark_YotonCaster")
    if not IsValid(caster) then return end

    local pos, aim = GetGumballPos(caster)
    return {
        origin     = pos + Vector(0, 0, 30),
        angles     = aim:Angle(),
        fov        = (ARK_CamFov and ARK_CamFov(fov) or fov),
        drawviewer = false,
    }
end)

-- Souris bloquée pour la victime
hook.Add("InputMouseApply", "Ark_Yoton_LockMouse", function(cmd, x, y, ang)
    if LocalPlayer():GetNWBool("Ark_YotonTrapped", false) then return true end
end)

-- Overlay lave plein écran pour la victime
hook.Add("HUDPaint", "Ark_Yoton_Overlay", function()
    -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    if not LocalPlayer():GetNWBool("Ark_YotonTrapped", false) then return end
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(matOverlay)
    surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
end)

