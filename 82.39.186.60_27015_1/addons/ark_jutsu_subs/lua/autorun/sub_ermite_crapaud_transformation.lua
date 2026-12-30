-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_ermite_crapaud_transformation.lua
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

-- TRANSFORMATION CRAPAUD GEANT. Nouveau visuel (27/10/2026) : Gamabunta du kit Ermite Crapaud, le lanceur
-- sur sa tete, pilote par le moteur des invocations pilotables (ark_ermite_commun) : ZQSD, enchainement au
-- sabre, balle d'eau, bond, E pour renvoyer, post-process des grandes invocations.
--
-- Les caracteristiques de l'ancienne forme sont gardees, lues dans la config (panel ARK_EQ compris) :
--  - drapeau Ark_IsGiantToad pendant toute la forme : immunites des formes insaisissables (ARK_CC : stun,
--    racine, sommeil, projection, prise), mode combat coupe, icone de buff, nettoyage du core ;
--  - aucun controle subi ne met fin a la forme ;
--  - la forme a ses propres PV (health_bonus) et sa resistance (damage_resistance) : elle encaisse a la
--    place du lanceur et prend fin a zero ; le lanceur et son escouade ne l'usent pas ; l'attaquant voit
--    son chiffre ; jauge « CRAPAUD » au HUD ;
--  - chakra, recharge et duree de la config ; coups au sabre = damage_punch, balle d'eau et onde du
--    dernier coup = damage_fire ; l'arrivee et les receptions de bond ne blessent pas (l'ancienne forme
--    n'avait que ses deux attaques).

local JUTSU_ID = "sub_ermite_crapaud_transformation"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

if SERVER then

-- Refus qui meritent un mot au joueur (une ligne). Les autres sont muets : recharge (HUD), chakra
-- (le core previent), cast deja en cours.
local MOTIFS = {
    ["pas de place"] = "Pas assez de place pour se transformer",
    ["pas au sol"]   = "Il faut avoir les pieds au sol",
}

-- une technique de l'un ou l'autre moteur d'ermite deja en cours : la touche ne relance rien
local function CastEnCours(ply)
    for _, nom in ipairs({ "ARK_ERMITE", "ARK_KUCHI" }) do
        local M = _G[nom]
        local c = M and M.PREFIXE and ply[M.PREFIXE]
        if c and not c.fini then return true end
    end
    return false
end

-- Les valeurs de l'ancienne forme, traduites pour le moteur (E.Config : chakra_cost -> chakra,
-- cooldown -> recharge, le reste garde son nom).
local function Surcharge(stats)
    local res = tonumber(stats.damage_resistance) or 0
    if res > 1 then res = res / 100 end
    local poing = tonumber(stats.damage_punch) or 800
    local feu = tonumber(stats.damage_fire) or 600
    local duree = tonumber(stats.duration) or 60
    return {
        chakra_cost = tonumber(stats.chakra_cost) or 250,
        cooldown = tonumber(stats.cooldown) or 250,
        duration = duree, duree = duree,
        -- le chien de garde du moteur (60 s par defaut) ne doit pas couper la forme avant sa fin
        duree_max = duree + 10,
        pv = math.max(1, math.floor(tonumber(stats.health_bonus) or 5000)),
        resistance = math.Clamp(res, 0, 0.9),
        drapeau = "Ark_IsGiantToad", forme = true, jauge = "Ark_ToadGiant",
        -- l'ancienne forme ne plafonnait pas ses degats par cible
        plafond = 1e9,
        degats = { arrivee = 0, reception = 0, m1_1 = poing, m1_2 = poing, m1_3 = poing, m1_4 = poing,
                   m1_4_zone = feu, teppodama = feu },
    }
end

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end
    local M = ARK_ERMITE
    if not M or not M.Lancer or not (M.Techniques and M.Techniques.gamabunta) then return end
    if ply:GetNWBool("Ark_IsGiantToad") or CastEnCours(ply) then return end

    local lvl = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
    local stats = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)
    if not stats then return end

    local t = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JUTSU_ID]
    local ok, motif = M.Lancer(ply, "gamabunta", 1, false,
        { jid = JUTSU_ID, surcharge = Surcharge(stats), nom = t and t.name or "Crapaud Géant" })
    if not ok and MOTIFS[motif] and ARK_SendNotification then
        ARK_SendNotification(ply, "Crapaud Géant", MOTIFS[motif], "warning", 3)
    end
end

return
end

-- Jauge des PV de la forme, pour le seul transforme : sans elle, on ne sait
-- pas combien le crapaud peut encore encaisser avant de se rompre. Le texte n'est
-- recompose que quand la valeur change (aucune concatenation par image), et
-- les couleurs viennent d'ARK_UI, resolu a l'appel : ark_ui se charge apres
-- cet addon.
local formeHudPV, formeHudMax, formeHudTxt = -1, -1, ""

hook.Add("HUDPaint", "Ark_ToadGiant_FormePV_HUD", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:GetNWBool("Ark_IsGiantToad") then return end

    local UI = ARK_UI
    if not UI then return end

    local max = lp:GetNWInt("Ark_ToadGiant_PVMax", 0)
    if max <= 0 then return end
    local pv = math.Clamp(lp:GetNWInt("Ark_ToadGiant_PV", 0), 0, max)

    if pv ~= formeHudPV or max ~= formeHudMax then
        formeHudPV, formeHudMax = pv, max
        formeHudTxt = "CRAPAUD  " .. pv .. " / " .. max
    end

    local S = UI.S
    local w, h = S(420), S(18)
    local x, y = math.floor((ScrW() - w) * 0.5), ScrH() - S(196)

    UI.Draw(S(10), x - S(2), y - S(2), w + S(4), h + S(4), UI.C(UI.BG, 220))
    UI.Draw(S(8), x, y, w, h, UI.SURFACE_2)
    local fw = math.floor(w * pv / max)
    if fw > 0 then UI.Draw(S(8), x, y, fw, h, UI.SUCCESS) end
    draw.SimpleText(formeHudTxt, "ArkUI_Tiny", x + w * 0.5, y + h * 0.5, UI.TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

