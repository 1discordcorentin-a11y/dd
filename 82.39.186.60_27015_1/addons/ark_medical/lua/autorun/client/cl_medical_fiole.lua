-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_fiole.lua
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

-- ============================================================================
--  Les fioles de la pharmacie tenues en main (inhibiteur, neutralisant).
--
--  Le serveur annonce qui tient quelle fiole et pour combien de temps
--  (sv_medical_inhibiteur, I.Fiole) ; ici on la pose sur l'os de la main
--  droite a chaque dessin du joueur, et on l'efface a l'echeance.
--
--  LE HOOK N'EXISTE QUE PENDANT LE GESTE. Il est pose quand la premiere fiole
--  apparait et retire quand la derniere s'en va : le reste du temps, le dessin
--  des joueurs ne paie rien (OPTIMISATION.md §1). Il reste hors du catalogue
--  de cl_ark_dessin_joueur pour la meme raison : il n'est jamais permanent.
--
--  Le calage vient de ARK_MEDICAL.Pharmacie.Fioles (calcule sur le squelette),
--  plus six corrections du panel (med_fiole_*), relues a chaque dessin : un
--  reglage fait au panel se voit tout de suite, sans redemarrer.
-- ============================================================================

if not CLIENT then return end

local Actifs = {}   -- [ply] = { idx, fin, prop, os, osModele, k }
local MONTE = false
local OS_MAIN = "ValveBiped.Bip01_R_Hand"
local Dessiner

local POS, ANG = Vector(), Angle()

local function Fioles()
    return ARK_MEDICAL and ARK_MEDICAL.Pharmacie and ARK_MEDICAL.Pharmacie.Fioles
end

local function Reglage(cle)
    return ARK_E and tonumber((ARK_E(cle))) or 0
end

local function Lacher(ply)
    local a = Actifs[ply]
    if a and IsValid(a.prop) then a.prop:Remove() end
    Actifs[ply] = nil
end

local function Accrocher()
    if next(Actifs) then
        if not MONTE then
            hook.Add("PostPlayerDraw", "ARK_MED_Fiole", Dessiner)
            MONTE = true
        end
    elseif MONTE then
        hook.Remove("PostPlayerDraw", "ARK_MED_Fiole")
        MONTE = false
    end
end

Dessiner = function(ply)
    local a = Actifs[ply]
    if not a then return end
    if CurTime() >= a.fin or not ply:Alive() then
        Lacher(ply)
        Accrocher()
        return
    end
    local f = Fioles() and Fioles()[a.idx]
    if not f then return end

    if not IsValid(a.prop) then
        a.prop = ClientsideModel(f.modele, RENDERGROUP_BOTH)
        if not IsValid(a.prop) then
            Lacher(ply)
            Accrocher()
            return
        end
        a.prop:SetNoDraw(true)
    end

    -- l'os se cherche une fois par modele de joueur, pas a chaque dessin
    local modele = ply:GetModel()
    if a.osModele ~= modele then
        a.os, a.osModele = ply:LookupBone(OS_MAIN), modele
    end
    if not a.os then return end
    local m = ply:GetBoneMatrix(a.os)
    if not m then return end

    local k = ply:GetModelScale() or 1
    POS:SetUnpacked((f.pos.x + Reglage("med_fiole_dx")) * k,
        (f.pos.y + Reglage("med_fiole_dy")) * k,
        (f.pos.z + Reglage("med_fiole_dz")) * k)
    ANG:SetUnpacked(f.ang.p + Reglage("med_fiole_dp"),
        f.ang.y + Reglage("med_fiole_dlacet"),
        f.ang.r + Reglage("med_fiole_droulis"))
    local wp, wa = LocalToWorld(POS, ANG, m:GetTranslation(), m:GetAngles())

    if a.k ~= k then
        a.prop:SetModelScale(k, 0)
        a.k = k
    end
    a.prop:SetPos(wp)
    a.prop:SetAngles(wa)
    a.prop:SetupBones()
    a.prop:DrawModel()
end

net.Receive("ARK_MED_Fiole", function()
    local ply   = net.ReadEntity()
    local idx   = net.ReadUInt(4)
    local duree = net.ReadFloat()
    if not IsValid(ply) then return end

    if idx == 0 or duree <= 0 then
        Lacher(ply)
    else
        local a = Actifs[ply]
        if a and a.idx ~= idx then
            Lacher(ply)
            a = nil
        end
        a = a or { idx = idx }
        a.fin = CurTime() + duree
        Actifs[ply] = a
        -- filet : un joueur qu'on ne dessine plus (hors champ) ne repasse pas
        -- par Dessiner ; sa fiole tombe quand meme a l'heure
        timer.Simple(duree + 0.25, function()
            local b = Actifs[ply]
            if b and CurTime() >= b.fin then
                Lacher(ply)
                Accrocher()
            end
        end)
    end
    Accrocher()
end)

