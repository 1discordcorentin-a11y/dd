-- oink.industries
-- lua source: addons/ark_hud/lua/ark_basehud/cl_hud_mission.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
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
--  LA MISSION EN COURS, en bas à droite (refaite le 12/12/2026).
--
--  Slayn : « l'UI de cette pop-up là est super moche […] Ça n'a rien à voir ».
--  L'ancien cadre parchemin à bordure noire est retiré : la mission flotte sur
--  le jeu comme la carte de l'accueil des nouveaux (charte : pas de bloc sur le
--  HUD). Voile sombre fondu, surtitre en cyan glacé, titre, objectif, barre
--  biseautée or, et où la valider.
--
--  Place : marge de 32 px, le bas du bloc à 32 px du bord. Il reste sous la
--  rangée des effets actifs (150 px du bas, cl_buff_hud.lua) et sous les
--  notifications de coffre (158 px) : deux lignes d'objectif au plus.
--
--  Dessinée par le HUDPaint du HUD (cl_hud_figma.lua, ArkHUD.DessinerMission) :
--  aucun crochet de plus. Les textes sont mis en page quand la mission change,
--  jamais à chaque image.
-- ============================================================================

if SERVER then return end

ArkHUD = ArkHUD or {}

local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end

local COL_OR     = Color(232, 168, 72)
local COL_GLACE  = Color(143, 208, 255)
local COL_TEXTE  = Color(232, 238, 246)
local COL_MUET   = Color(146, 160, 181)

-- Les tailles sont des px web à 1080p. Une taille de police GMod est la
-- hauteur de la CELLULE Windows : Poppins s'y affiche 1,762 fois plus petit.
local CELLULE = { ["Poppins"] = 1.762, ["Chakra Petch"] = 1.814 }
local POLICES = {
    ArkHUD_Mis_Sur   = { "Poppins", 12, 700 },
    ArkHUD_Mis_Titre = { "Poppins", 16, 600 },
    ArkHUD_Mis_Texte = { "Poppins", 13, 500 },
    ArkHUD_Mis_Pied  = { "Poppins", 12, 500 },
}
local function Polices()
    for nom, d in pairs(POLICES) do
        surface.CreateFont(nom, { font = d[1], size = S(d[2] * (CELLULE[d[1]] or 1)), weight = d[3],
            antialias = true, extended = true })
    end
end
Polices()

-- ── Mise en page : refaite quand la mission ou l'écran change ───────────────

local MARGE = 32
local LARGEUR = 330                     -- px à 1080p : largeur utile du texte
local LARGEUR_TITRE = 400               -- le titre peut déborder un peu à gauche
local LIGNES_MAX = 2                    -- au-delà, le bloc monterait sur les effets actifs

local cache = { lignes = {}, n = 0, h = -1 }

local function Couper(txt, police, maxW)
    surface.SetFont(police)
    if surface.GetTextSize(txt) <= maxW then return txt end
    local s = txt
    while #s > 1 do
        s = string.sub(s, 1, (utf8.offset(s, -1) or #s) - 1)
        if surface.GetTextSize(s .. "…") <= maxW then return s .. "…" end
    end
    return "…"
end

--- Découpe `txt` en lignes de `maxW` au plus, dans `out`. Rend le nombre de lignes.
local function Plier(txt, police, maxW, out, n)
    surface.SetFont(police)
    for para in string.gmatch(txt .. "\n", "([^\n]*)\n") do
        local ligne = ""
        for mot in string.gmatch(para, "[^ ]+") do
            local essai = ligne == "" and mot or (ligne .. " " .. mot)
            if ligne ~= "" and surface.GetTextSize(essai) > maxW then
                n = n + 1
                out[n] = ligne
                ligne = mot
            else
                ligne = essai
            end
        end
        if ligne ~= "" then
            n = n + 1
            out[n] = ligne
        end
    end
    return n
end

local function MettreEnPage(m)
    local fini = (tonumber(m.progress) or 0) >= 1
    cache.nom, cache.obj, cache.pied, cache.fini, cache.h = m.name, m.objective, m.footer, fini, ScrH()
    local maxW = S(LARGEUR)
    cache.sur = fini and "MISSION TERMINÉE" or "MISSION EN COURS"
    cache.titre = Couper(tostring(m.name or "Mission"), "ArkHUD_Mis_Titre", S(LARGEUR_TITRE))

    local tmp = cache.tmp or {}
    cache.tmp = tmp
    local n = Plier(tostring(m.objective or ""), "ArkHUD_Mis_Texte", maxW, tmp, 0)
    local lignes = cache.lignes
    for i = 1, math.min(n, LIGNES_MAX) do lignes[i] = tmp[i] end
    for i = #lignes, math.min(n, LIGNES_MAX) + 1, -1 do lignes[i] = nil end
    if n > LIGNES_MAX then
        lignes[LIGNES_MAX] = Couper(lignes[LIGNES_MAX] .. " …", "ArkHUD_Mis_Texte", maxW)
    end
    for i = #tmp, 1, -1 do tmp[i] = nil end
    cache.n = math.min(n, LIGNES_MAX)
    cache.piedTxt = Couper(tostring(m.footer or ""), "ArkHUD_Mis_Pied", maxW)
end

-- ── Briques de dessin (aucune allocation) ───────────────────────────────────

local ombre = Color(0, 0, 0, 200)
local function Texte(txt, police, x, y, col, ax)
    draw.SimpleText(txt, police, x, y + 1, ombre, ax, TEXT_ALIGN_TOP)
    draw.SimpleText(txt, police, x + 1, y + 2, ombre, ax, TEXT_ALIGN_TOP)
    draw.SimpleText(txt, police, x, y, col, ax, TEXT_ALIGN_TOP)
end

local poly = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Biseau(x, y, w, h, b)
    poly[1].x, poly[1].y = x + b, y
    poly[2].x, poly[2].y = x + w, y
    poly[3].x, poly[3].y = x + w - b, y + h
    poly[4].x, poly[4].y = x, y + h
    surface.DrawPoly(poly)
end

local halo = nil
local lisse = 0                          -- la barre glisse vers la progression

--- Appelée par le HUDPaint du HUD, après le reste (cl_hud_figma.lua).
function ArkHUD.DessinerMission()
    local m = ArkHUD.Mission
    if not m then
        lisse = 0
        return
    end
    local fini = (tonumber(m.progress) or 0) >= 1
    if m.name ~= cache.nom or m.objective ~= cache.obj or m.footer ~= cache.pied
        or fini ~= cache.fini or ScrH() ~= cache.h then
        MettreEnPage(m)
    end

    local n = cache.n
    -- de haut en bas, en px à 1080p : surtitre 0, titre 19, objectif 45 (+18 par
    -- ligne), barre 7 sous le texte, pied 6 sous la barre ; 18 de pied
    local yBarre = 45 + 18 * n + 7
    local yPied = yBarre + 5 + 6
    local hBloc = yPied + 18
    local xd = ScrW() - S(MARGE)
    local y0 = ScrH() - S(MARGE) - S(hBloc)

    if halo == nil then
        local mat = Material("ark_peche/ui/halo.png", "smooth")
        halo = (mat and not mat:IsError()) and mat or false
    end
    if halo then
        -- le voile de la carte d'accueil, centre sur le texte : lisible sur la
        -- neige ou un ciel clair, sans bloc
        surface.SetMaterial(halo)
        surface.SetDrawColor(5, 8, 12, 230)
        surface.DrawTexturedRect(xd - S(540), y0 - S(40), S(760), S(hBloc + 110))
        surface.DrawTexturedRect(xd - S(470), y0 - S(16), S(620), S(hBloc + 60))
        surface.DrawTexturedRect(xd - S(420), y0 - S(6), S(500), S(hBloc + 30))
    end

    Texte(cache.sur, "ArkHUD_Mis_Sur", xd, y0, COL_GLACE, TEXT_ALIGN_RIGHT)
    Texte(cache.titre, "ArkHUD_Mis_Titre", xd, y0 + S(19), COL_TEXTE, TEXT_ALIGN_RIGHT)
    local lignes = cache.lignes
    for i = 1, n do
        Texte(lignes[i], "ArkHUD_Mis_Texte", xd, y0 + S(45 + 18 * (i - 1)), COL_TEXTE, TEXT_ALIGN_RIGHT)
    end

    -- la barre : piste claire, remplissage or ; elle glisse, sans à-coup
    local cible = math.Clamp(tonumber(m.progress) or 0, 0, 1)
    lisse = Lerp(1 - math.exp(-8 * FrameTime()), lisse, cible)
    local bw, bh, bx, by = S(LARGEUR), S(5), xd - S(LARGEUR), y0 + S(yBarre)
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 40)
    Biseau(bx, by, bw, bh, S(3))
    if lisse > 0.002 then
        surface.SetDrawColor(COL_OR.r, COL_OR.g, COL_OR.b, 255)
        Biseau(bx, by, math.max(S(6), math.floor(bw * lisse)), bh, S(3))
    end

    if cache.piedTxt ~= "" then
        Texte(cache.piedTxt, "ArkHUD_Mis_Pied", xd, y0 + S(yPied), fini and COL_OR or COL_MUET, TEXT_ALIGN_RIGHT)
    end
end

hook.Add("OnScreenSizeChanged", "ArkHUD_Mission_Polices", function()
    Polices()
    cache.h = -1
end)

