-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_mangekyo_sharingan_itachi.lua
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

if not CLIENT then return end

local JUTSU_ID = "sub_mangekyo_sharingan_itachi"
local CROW_MODEL = "models/crow.mdl"
local CROW_SEQ = "fly01"

-- 19/12 (lecture N16) : modeles tenus dans une table locale (joueur -> modele) ; retires aussi quand le joueur disparait
-- (avant : seulement au dessin suivant hors forme, donc jamais pour un joueur parti en corbeau). La table evite aussi le
-- __index de player.lua a chaque dessin de chaque joueur ; NW lu par la metatable (comme cl_ark_dessin_joueur.lua).
local PLAYER = FindMetaTable("Player")
local CORBEAUX = {}
local function GetCrowModel(ply)
    if not IsValid(ply) then return nil end
    if not IsValid(CORBEAUX[ply]) then
        local cs = ClientsideModel(CROW_MODEL)
        if IsValid(cs) then
            cs:SetNoDraw(true)
        end
        CORBEAUX[ply] = cs
    end
    return CORBEAUX[ply]
end
local function RetirerCorbeau(ply)
    local cs = CORBEAUX[ply]
    CORBEAUX[ply] = nil
    if IsValid(cs) then cs:Remove() end
end
hook.Add("EntityRemoved", "Ark_ItachiCrow_Nettoyer", function(ent)
    if CORBEAUX[ent] ~= nil then RetirerCorbeau(ent) end
end)

hook.Add("PrePlayerDraw", "Ark_ItachiCrow_Draw", function(ply)
    if not PLAYER.GetNWBool(ply, "Ark_ItachiCrowForm", false) then
        if CORBEAUX[ply] ~= nil then RetirerCorbeau(ply) end
        return
    end

    local cs = GetCrowModel(ply)
    if not IsValid(cs) then return end

    local sid = cs:LookupSequence(CROW_SEQ)
    if sid < 0 then sid = 0 end
    if cs:GetSequence() ~= sid then
        cs:ResetSequence(sid)
        cs:SetCycle(0)
    end

    local speed = ply:GetVelocity():Length2D()
    local rate = math.Clamp(speed / 120, 0.6, 1.4)
    if speed < 5 then rate = 0.85 end

    local e = ply:EyeAngles()
    local ang = Angle(math.Clamp(e.p, -88, 88), e.y, 0)

    cs:SetPos(ply:GetPos() + Vector(0, 0, 4))
    cs:SetAngles(ang)
    cs:SetPlaybackRate(rate)
    if ARK_AvancerAnim then ARK_AvancerAnim(cs) else cs:FrameAdvance(FrameTime()) end
    cs:DrawModel()

    return true
end)

timer.Simple(1, function()
    hook.Add("PlayerBindPress", "Ark_ItachiMSJ_CrowE", function(ply, bind, pressed)
        if not pressed then return end
        if ply ~= LocalPlayer() then return end

        bind = string.lower(bind or "")
        if bind ~= "+use" then return end

        if not ply:GetNWBool("Ark_ItachiMSJ_Active", false) then return end

        if not ARK_COMBAT or not ARK_COMBAT.JutsuMode or ARK_COMBAT.SelectedSlot == 0 then return end

        local selected = (ARK_COMBAT.EquippedJutsus or {})[ARK_COMBAT.SelectedSlot]
        -- Pupille unique : le slot équipé est "sub_sharingan" (le MS est un
        -- attribut). On accepte les deux (ancien JID gardé par sûreté).
        if selected ~= JUTSU_ID and selected ~= "sub_sharingan" then return end

        ply.Ark_ItachiCrow_RequestNext = ply.Ark_ItachiCrow_RequestNext or 0
        if CurTime() < ply.Ark_ItachiCrow_RequestNext then return end
        ply.Ark_ItachiCrow_RequestNext = CurTime() + 0.35

        net.Start("Ark_ItachiMSJ_RequestCrow")
        net.SendToServer()

        return true
    end)
end)

