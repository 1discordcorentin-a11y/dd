-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_poison.lua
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

--
-- ============================================================================
--  LE COMPTE A REBOURS DE LA TOXINE
-- ============================================================================
--
--  UNE SEULE PILULE, POUR LA VICTIME SEULE. L'attaquant n'a rien a voir : il a
--  frappe, il sait. Celui qui doit courir a l'hopital, lui, doit savoir combien
--  de temps il lui reste.
--
--  LE CLIENT COMPTE TOUT SEUL. Le serveur ne dit qu'une chose, trois fois dans
--  la vie d'un poison : la date de fin, en `CurTime()`. Entre les deux, aucun
--  paquet — le HUD soustrait de sa propre horloge, qui est la meme.
--
--  L'ECHEANCE EST DEJA EN `CurTime()` A L'ARRIVEE. Le serveur a converti : une
--  date Unix ne tient pas dans les trente-deux bits d'un `NWFloat` et perdrait
--  ses dernieres secondes. Ici on compare, on ne convertit pas.

if not CLIENT then return end

local NW_FIN = "ArkMed_PoisonEnd"

-- LES VALEURS VIENNENT DU HUD DE BUFFS, a l'unite pres : meme fond, meme rail
-- de 3 px, meme rayon, meme contour a 60 d'alpha. La pilule doit avoir l'air
-- d'appartenir a la rangee au-dessus de laquelle elle se pose, pas d'avoir ete
-- dessinee par quelqu'un d'autre.
local VIOLET   = Color(150, 120, 235)   -- UI.VIOLET, la couleur des poisons
local BG       = Color(18, 18, 22, 225)
local BLANC    = Color(236, 238, 244)
local ETIQ     = Color(196, 200, 212)

surface.CreateFont("ArkMedPoison_Label", {
    font = "Poppins", size = math.max(10, ScrH() / 1080 * 14),
    weight = 700, antialias = true, extended = true,
})
surface.CreateFont("ArkMedPoison_Time", {
    font = "Chakra Petch", size = math.max(12, ScrH() / 1080 * 19),
    weight = 600, antialias = true, extended = true,
})

--- `05:00`, jamais `5:0`.
local function Horloge(reste)
    local t = math.ceil(reste)
    return string.format("%02d:%02d", math.floor(t / 60), t % 60)
end

hook.Add("HUDPaint", "ARK_Medical_PoisonPilule", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end
    if lp:GetNWBool("ARK_InStaffMode", false) then return end

    local fin = lp:GetNWFloat(NW_FIN, 0)
    if fin <= 0 then return end

    local reste = fin - CurTime()
    if reste <= 0 then return end

    local s = ScrH() / 1080
    local h = math.floor(26 * s)
    local pad = math.floor(11 * s)
    local ecart = math.floor(10 * s)

    surface.SetFont("ArkMedPoison_Label")
    local wLib = surface.GetTextSize("EMPOISONNÉ")
    surface.SetFont("ArkMedPoison_Time")
    local wTps = surface.GetTextSize("00:00")   -- largeur figee : pas de sautillement

    local w = pad * 2 + wLib + ecart + wTps

    -- ON SE POSE AU-DESSUS DE LA RANGEE DE TUILES, alignes a droite comme elle :
    -- 46 px de tuile + 150 px de marge basse + un interligne.
    local x = ScrW() - math.floor(24 * s) - w
    local y = ScrH() - math.floor(150 * s) - math.floor(46 * s) - h - math.floor(8 * s)

    draw.RoundedBox(math.floor(6 * s), x, y, w, h, BG)

    -- LE RAIL EST VERTICAL ICI, PAS HORIZONTAL. Sur une tuile carree la barre
    -- du haut se lit ; sur une pilule longue et basse elle deviendrait un trait
    -- perdu. Le rail vient donc se coller au bord gauche, la ou l'oeil entre.
    surface.SetDrawColor(VIOLET.r, VIOLET.g, VIOLET.b, 255)
    surface.DrawRect(x, y, math.max(2, math.floor(3 * s)), h)

    surface.SetDrawColor(VIOLET.r, VIOLET.g, VIOLET.b, 60)
    surface.DrawOutlinedRect(x, y, w, h, 1)

    draw.SimpleText("EMPOISONNÉ", "ArkMedPoison_Label", x + pad, y + h * 0.5,
        ETIQ, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    -- LES DIX DERNIERES SECONDES PASSENT AU VIOLET, ET C'EST TOUT : pas de
    -- clignotement. Un chiffre qui clignote se lit moins bien, justement au
    -- moment ou on le regarde le plus.
    draw.SimpleText(Horloge(reste), "ArkMedPoison_Time", x + w - pad, y + h * 0.5,
        reste <= 10 and VIOLET or BLANC, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end)

