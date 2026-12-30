-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/e_hiraishin.lua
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

local KUNAI_CLASS = "subjutsu_hiraishin_kunai"
local AIM_DOT_MIN = 0.98

surface.CreateFont("ArkHiraishinE", {
    font      = "Roboto",
    size      = 120,
    weight    = 800,
    antialias = true,
})

local function IsOwnedKunai(ent)
    return IsValid(ent)
        and ent:GetClass() == KUNAI_CLASS
        and ent:GetNWEntity("Ark_HiraishinOwner") == LocalPlayer()
end

local function IndicatorPos(ent)
    return ent:WorldSpaceCenter() + Vector(0, 0, 22)
end

-- ============================================================================
--  RECUPERER SON KUNAI (28/09/2026).
--
--  Avant : E sur un kunai vise = se TELEPORTER dessus (le gros « E » flottant
--  au-dessus de chaque kunai voulait dire ca), et il fallait etre ACCROUPI pour
--  le retirer. Personne ne le savait : « quand on pose un kunai on peut plus le
--  retirer ».
--  Maintenant : a portee de main (pickup_range, panel), E le recupere, avec
--  l'invite « E  Recuperer » des objets au sol (ARK_LABEL3D). Plus loin, E reste
--  la teleportation, et le gros « E » ne s'affiche plus que la. Accroupi + E
--  recupere toujours, a la meme portee. Bind dedie « Recuperer son kunai
--  Hiraishin » (menu des touches, E par defaut).
-- ============================================================================
local function PorteeRamassage()
    local t = SUB_JUTSU_TREE and SUB_JUTSU_TREE.sub_hiraishin
    local l = t and t.levels and t.levels[1]
    return tonumber(l and l.pickup_range) or 150
end

local function APortee(lp, ent)
    local r = PorteeRamassage()
    return ent:WorldSpaceCenter():DistToSqr(lp:EyePos()) <= r * r
end

local function SurUnJoueur(ent)
    local parent = ent:GetParent()
    return IsValid(parent) and parent:IsPlayer()
end

-- Kunai a portee de main vise, dans un cone plus large que celui de la
-- teleportation (un kunai a ses pieds se vise mal a 11 degres pres).
local DOT_RAMASSAGE = 0.9
local function KunaiProcheVise(lp)
    local eye, aim = lp:EyePos(), lp:GetAimVector()
    local r = PorteeRamassage()
    local r2 = r * r
    local best, bestDot
    for _, ent in ipairs(ents.FindByClass(KUNAI_CLASS)) do
        if IsOwnedKunai(ent) then
            local to = ent:WorldSpaceCenter() - eye
            local d2 = to:LengthSqr()
            if d2 <= r2 and d2 > 1 then
                local dot = aim:Dot(to:GetNormalized())
                if dot >= DOT_RAMASSAGE and (not bestDot or dot > bestDot) then best, bestDot = ent, dot end
            end
        end
    end
    return best
end

-- Touche affichee dans l'invite : celle du bind dedie, relue chaque seconde.
local _toucheRecup, _toucheLue = "E", 0
local function ToucheRecuperer()
    if CurTime() >= _toucheLue then
        _toucheLue = CurTime() + 1
        local code = Ark_GetKeyCodeForAction and Ark_GetKeyCodeForAction("hiraishin_recuperer") or 0
        local nom = (code and code > 0) and input.GetKeyName(code) or nil
        _toucheRecup = nom and string.upper(nom) or "E"
    end
    return _toucheRecup
end

-- Liste des kunais POSSEDES cachee a 4Hz : le hook faisait FindByClass +
-- EyeAngles/rotations + concat par frame, meme avec zero kunai pose (le cas
-- de ~tous les joueurs, ~tout le temps).
local _myKunais, _kunaiScan = {}, 0

hook.Add("PostDrawTranslucentRenderables", "SubHiraishin_EIndicator", function(_, sky)
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    if sky then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    if CurTime() >= _kunaiScan then
        _kunaiScan = CurTime() + 0.25
        _myKunais = {}
        for _, ent in ipairs(ents.FindByClass(KUNAI_CLASS)) do
            if IsOwnedKunai(ent) then _myKunais[#_myKunais + 1] = ent end
        end
    end
    if #_myKunais == 0 then return end

    local ang = lp:EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    local eyePos = lp:EyePos()

    local cdLeft = lp:GetNWFloat("Ark_HiraishinNextTP", 0) - CurTime()
    local label = (cdLeft > 0) and tostring(math.ceil(cdLeft)) or "E"

    for _, ent in ipairs(_myKunais) do
        -- A portee de main, l'invite « Recuperer » (ARK_LABEL3D) prend le relais.
        if IsOwnedKunai(ent) and (SurUnJoueur(ent) or not APortee(lp, ent)) then
            local pos = IndicatorPos(ent)
            local scale = math.Clamp(eyePos:Distance(pos) * 0.00075, 0.2, 3)

            cam.IgnoreZ(true)
            cam.Start3D2D(pos, ang, scale)
                draw.SimpleText(label, "ArkHiraishinE",  3,  3, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(label, "ArkHiraishinE", -3, -3, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(label, "ArkHiraishinE",  0,  0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cam.End3D2D()
            cam.IgnoreZ(false)
        end
    end
end)

local function FindAimedKunai(lp)
    local eye = lp:EyePos()
    local aim = lp:GetAimVector()
    local best, bestDot

    for _, ent in ipairs(ents.FindByClass(KUNAI_CLASS)) do
        if IsOwnedKunai(ent) then
            local to = ent:WorldSpaceCenter() - eye
            local dist = to:Length()
            if dist > 1 then
                local dot = aim:Dot(to / dist)
                if dot >= AIM_DOT_MIN and (not bestDot or dot > bestDot) then
                    bestDot = dot
                    best = ent
                end
            end
        end
    end

    return best
end

--- Recupere le kunai vise s'il est a portee de main. Rend vrai si une demande
--- est partie. Appele par E (ci-dessous) et par le bind dedie.
function ARK_Hiraishin_Recuperer()
    local lp = LocalPlayer()
    if not IsValid(lp) then return false end
    local ent = KunaiProcheVise(lp)
    if not IsValid(ent) then return false end

    lp.HiraishinNextLocal = lp.HiraishinNextLocal or 0
    if CurTime() < lp.HiraishinNextLocal then return true end
    lp.HiraishinNextLocal = CurTime() + 0.5

    net.Start("SUB_HIRAISHIN_E")
        net.WriteBool(true)
        net.WriteEntity(ent)
    net.SendToServer()
    return true
end

hook.Add("PlayerBindPress", "SubHiraishin_E", function(ply, bind, pressed)
    if not pressed then return end
    if ply ~= LocalPlayer() then return end
    if string.lower(bind) ~= "+use" then return end

    -- A portee de main : on le RECUPERE. Se teleporter sur un kunai qu'on
    -- touche presque n'a aucun sens.
    if IsValid(KunaiProcheVise(ply)) then
        ARK_Hiraishin_Recuperer()
        return true
    end

    local ent = FindAimedKunai(ply)
    if not IsValid(ent) then return end

    ply.HiraishinNextLocal = ply.HiraishinNextLocal or 0
    if CurTime() < ply.HiraishinNextLocal then return true end
    ply.HiraishinNextLocal = CurTime() + 0.5

    local delete = ply:KeyDown(IN_DUCK)

    net.Start("SUB_HIRAISHIN_E")
        net.WriteBool(delete)
        if delete then net.WriteEntity(ent) end
    net.SendToServer()

    return true
end)

-- Invite « E  Recuperer » au-dessus de SON kunai pose, a portee de main : le
-- meme systeme que les objets au sol (une seule invite a l'ecran, sur la cible
-- qui recevra vraiment l'action).
local function InscrireInvite()
    if not ARK_LABEL3D then return end
    ARK_LABEL3D.RegisterEntityClass(KUNAI_CLASS, 150, PorteeRamassage(), function(ent, tOut)
        if not IsOwnedKunai(ent) or SurUnJoueur(ent) then return false end
        tOut.titre  = "Kunai Hiraishin"
        tOut.sous   = "Votre balise"
        tOut.touche = ToucheRecuperer()
        tOut.verbe  = "Récupérer"
        return true
    end)
end
-- Au demarrage la bibliotheque n'existe pas encore : on attend InitPostEntity.
-- En rechargement a chaud, on inscrit tout de suite (la couche est remplacee).
hook.Add("InitPostEntity", "SubHiraishin_InviteRecuperer", InscrireInvite)
if ARK_LABEL3D then InscrireInvite() end

