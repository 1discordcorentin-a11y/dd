-- oink.industries
-- lua source: addons/ark_staff/lua/ark_menu/cl_pole_alertes.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- POLE MODERATION : LE POP-UP « BESOIN D'AIDE » (22/12/2026)
--
-- Pastille compacte en haut à droite, sous le nom du lieu, comme les autres
-- notifications du HUD (charte : textes de 15 à 17 px en 1080p, une seule
-- couleur d'accent : l'or pour « agir », le cyan glacé à plat pour
-- « informer »). Un son court, une ligne dans le chat pour en garder la trace.
-- Rien n'est envoyé au serveur.

if not CLIENT then return end

local DUREE = 30          -- secondes à l'écran
local ENTREE = 0.25       -- glissement d'entrée
local SORTIE = 0.6        -- fondu de sortie
local MAX = 3             -- pastilles empilées au plus

local GLACE = Color(143, 208, 255)        -- cyan glacé de la DA, à plat
local OR_ = Color(232, 168, 72)           -- repli si ARK_UI absent
local FOND = Color(19, 24, 33)
local TEXTE = Color(232, 238, 246)
local SOURD = Color(146, 160, 181)
local OMBRE = Color(0, 0, 0)
local sc = Color(0, 0, 0)

local alertes = {}        -- { titre, sous, accent, debut, cle }

local function S(v)
    if ARK_UI and ARK_UI.S then return ARK_UI.S(v) end
    return math.max(1, math.floor(v * (ScrH() / 1080)))
end

local function Teinte(col, a)
    sc.r, sc.g, sc.b, sc.a = col.r, col.g, col.b, a
    return sc
end

-- Coupé une fois à l'arrivée (jamais dans le dessin) : rien ne sort de la pastille.
local function Couper(texte, police, largeur)
    if ARK_UI and ARK_UI.Clip then return ARK_UI.Clip(texte, police, largeur) end
    return texte
end

local function Ajouter(titre, sous, accent, cle)
    -- Une nouvelle alerte pour le même membre remplace l'ancienne.
    for i = #alertes, 1, -1 do
        if alertes[i].cle == cle then table.remove(alertes, i) end
    end
    if ARK_UI and ARK_UI.F then
        local place = S(380) - S(52) - S(18)
        titre = Couper(titre, ARK_UI.F("Small"), place)
        sous = Couper(sous, ARK_UI.F("Tiny"), place)
    end
    table.insert(alertes, 1, { titre = titre, sous = sous, accent = accent, debut = RealTime(), cle = cle })
    while #alertes > MAX do table.remove(alertes) end
end

net.Receive("ARK_PoleAlerte", function()
    local genre = net.ReadString()
    local membre = net.ReadString()
    local par = net.ReadString()
    if membre == "" then membre = "Un membre" end
    local gold = (ARK_UI and ARK_UI.GOLD) or OR_
    local cle = "aide:" .. membre

    if genre == "besoin_aide" then
        Ajouter("Besoin d'aide", membre .. " attend dans le vocal Discord", gold, cle)
        surface.PlaySound("buttons/button17.wav")
        chat.AddText(gold, "[Pôle modération] ", TEXTE, membre .. " attend dans le vocal « besoin d'aide » : occupez-vous-en.")
    elseif genre == "besoin_aide_pris" then
        local qui = par ~= "" and par or "Un modérateur"
        Ajouter("Besoin d'aide pris", qui .. " s'occupe de " .. membre, GLACE, cle)
        chat.AddText(GLACE, "[Pôle modération] ", TEXTE, qui .. " a rejoint « besoin d'aide » pour " .. membre .. ".")
    elseif genre == "besoin_aide_parti" then
        -- Reparti sans être pris : on retire la pastille, sans bruit.
        for i = #alertes, 1, -1 do
            if alertes[i].cle == cle then table.remove(alertes, i) end
        end
    end
end)

hook.Add("HUDPaint", "ARK_PoleAlertes_Dessin", function()
    if #alertes == 0 then return end
    -- Pas par-dessus l'écran personnage (même règle que les notifications).
    if ARK_PERSO and ARK_PERSO.Ouvert and ARK_PERSO.Ouvert() then return end

    local maintenant = RealTime()
    local w, h = S(380), S(58)
    local marge = S(32)
    local y = S(96)
    local fT = (ARK_UI and ARK_UI.F and ARK_UI.F("Small")) or "DermaDefaultBold"
    local fS = (ARK_UI and ARK_UI.F and ARK_UI.F("Tiny")) or "DermaDefault"

    for i = #alertes, 1, -1 do
        if maintenant - alertes[i].debut > DUREE then table.remove(alertes, i) end
    end

    for i = 1, #alertes do
        local a = alertes[i]
        local age = maintenant - a.debut
        local entree = math.Clamp(age / ENTREE, 0, 1)
        local alpha = math.Clamp((DUREE - age) / SORTIE, 0, 1) * entree
        local x = ScrW() - marge - w + math.floor((1 - entree) * S(40))
        local r = math.floor(h * 0.5)

        -- fond fumé en pastille, filet d'accent à gauche
        if ARK_UI and ARK_UI.Draw then
            ARK_UI.Draw(r, x, y, w, h, Teinte(FOND, 215 * alpha))
            ARK_UI.Draw(r, x + S(10), y + math.floor((h - S(30)) * 0.5), S(30), S(30), Teinte(a.accent, 235 * alpha))
        else
            draw.RoundedBox(r, x, y, w, h, Teinte(FOND, 215 * alpha))
            draw.RoundedBox(S(15), x + S(10), y + math.floor((h - S(30)) * 0.5), S(30), S(30), Teinte(a.accent, 235 * alpha))
        end

        local tx = x + S(52)
        draw.SimpleText(a.titre, fT, tx + 1, y + S(10) + 1, Teinte(OMBRE, 160 * alpha))
        draw.SimpleText(a.titre, fT, tx, y + S(10), Teinte(TEXTE, 255 * alpha))
        draw.SimpleText(a.sous, fS, tx, y + S(31), Teinte(SOURD, 255 * alpha))

        y = y + h + S(8)
    end
end)

