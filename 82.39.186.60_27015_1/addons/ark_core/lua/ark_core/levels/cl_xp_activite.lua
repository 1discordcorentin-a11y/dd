-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/levels/cl_xp_activite.lua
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
--  LE PETIT « +N XP » DE L'XP D'ACTIVITÉ
--
--  Demande de Slayn (03/11/2026) : comme dans les jeux, un petit « +4 XP »
--  bleu, un peu transparent, qui monte et s'efface là où on vient de récolter.
--  Propre et discret, vu par le joueur concerné seulement (le serveur ne
--  l'envoie qu'à lui : sv_xp_activite.lua).
--
--  Volontairement distinct des chiffres de combat (cl_damage.lua, grande
--  police contourée) : ici une police de la charte (Chakra Petch), une ombre
--  douce au lieu d'un contour, et jamais d'opacité pleine.
--
--  Sans position (fabrication, niveau de métier) : au-dessus de la tête du
--  joueur. Aucune allocation dans le dessin, hors ToScreen (inévitable).
-- ============================================================================
if SERVER then return end

local DUREE = 1.35     -- secondes de vie d'un « +N XP »
local MAX   = 8        -- au-dela, le plus ancien laisse sa place
local MONTEE = 46      -- pixels parcourus (a 1080p)
local ALPHA = 215      -- jamais opaque : un peu de transparence meme au plus fort

local BLEU   = { 95, 180, 255 }    -- le chiffre
local BLEU_2 = { 165, 215, 255 }   -- « XP », plus clair et plus petit
local LIGNE  = 30                  -- ecart entre deux « +N XP » empiles (a 1080p)
local FUSION = 0.3                 -- secondes : deux gains au meme endroit n'en font qu'un

local echelle = 1
local function Polices()
    echelle = math.max(0.6, ScrH() / 1080)
    surface.CreateFont("ArkXP_Gain", {
        font = "Chakra Petch", size = math.floor(34 * echelle), weight = 700, antialias = true, extended = true,
    })
    surface.CreateFont("ArkXP_Suffixe", {
        font = "Chakra Petch", size = math.floor(21 * echelle), weight = 700, antialias = true, extended = true,
    })
end
Polices()

local actifs = {}   -- { n, txt, t0, pos (Vector|nil), dx, rang, w1, w2 }

local function Mesurer(a)
    surface.SetFont("ArkXP_Gain")
    a.w1 = surface.GetTextSize(a.txt)
    surface.SetFont("ArkXP_Suffixe")
    a.w2 = surface.GetTextSize(" XP")
end

hook.Add("OnScreenSizeChanged", "ArkXP_Polices", function()
    Polices()
    for _, a in ipairs(actifs) do Mesurer(a) end
end)

-- Deux gains « au meme endroit » : tous deux au-dessus de la tete, ou deux
-- objets ramasses a moins de 40 u l'un de l'autre.
local function MemeEndroit(a, pos)
    if not a.pos or not pos then return a.pos == nil and pos == nil end
    return a.pos:DistToSqr(pos) < 40 * 40
end

net.Receive("ARK_XPActivite_Gain", function()
    local n = net.ReadUInt(16)
    local pos = net.ReadBool() and net.ReadVector() or nil
    if n <= 0 then return end
    -- Un peu au-dessus de l'objet ramasse, pour ne pas sortir du sol.
    if pos then pos.z = pos.z + 12 end
    local now = RealTime()

    -- FUSION : une fabrication et le niveau de metier qu'elle donne arrivent
    -- ensemble ; superposes, « +10 » et « +100 » devenaient illisibles. Un seul
    -- « +110 XP », relance.
    for i = #actifs, 1, -1 do
        local a = actifs[i]
        if now - a.t0 < FUSION and MemeEndroit(a, pos) then
            a.n = a.n + n
            a.txt = "+" .. a.n
            a.t0 = now
            Mesurer(a)
            return
        end
    end

    -- EMPILEMENT : un gain qui suit de pres un autre au meme endroit part une
    -- ligne plus haut, au lieu de lui passer dessus.
    local rang = 0
    for _, a in ipairs(actifs) do
        if now - a.t0 < 0.7 and MemeEndroit(a, pos) then rang = math.max(rang, (a.rang or 0) + 1) end
    end

    if #actifs >= MAX then table.remove(actifs, 1) end
    local a = { n = n, txt = "+" .. n, t0 = now, pos = pos, dx = math.Rand(-10, 10), rang = rang }
    Mesurer(a)
    actifs[#actifs + 1] = a
end)

-- Couleurs et vecteur de travail : mutes, jamais recrees par image.
local cChiffre = Color(BLEU[1], BLEU[2], BLEU[3], 0)
local cSuffixe = Color(BLEU_2[1], BLEU_2[2], BLEU_2[3], 0)
local cOmbre   = Color(6, 14, 28, 0)
local tete     = Vector()

hook.Add("HUDPaint", "ArkXP_Gains", function()
    local nb = #actifs
    if nb == 0 then return end
    local now = RealTime()
    local lp = LocalPlayer()

    for i = nb, 1, -1 do
        local a = actifs[i]
        local k = (now - a.t0) / DUREE
        if k >= 1 then
            table.remove(actifs, i)
        else
            local p = a.pos
            if not p and IsValid(lp) then
                if ARK_HautDeTete then
                    p = ARK_HautDeTete(lp, tete)
                else
                    local e = lp:EyePos()
                    tete.x, tete.y, tete.z = e.x, e.y, e.z + 10
                    p = tete
                end
            end
            local scr = p and p:ToScreen()
            if scr and scr.visible then
                -- Montee en douceur : vite au depart, elle se pose.
                local e = 1 - (1 - k) * (1 - k)
                local y = scr.y - (14 + e * MONTEE + (a.rang or 0) * LIGNE) * echelle
                local x = scr.x + a.dx * echelle - (a.w1 + a.w2) * 0.5

                -- Apparition rapide, plein, puis fondu sur les 40 % finaux.
                local f = (k < 0.09) and (k / 0.09) or ((k > 0.6) and (1 - (k - 0.6) / 0.4) or 1)
                local alpha = ALPHA * f

                cOmbre.a = alpha * 0.7
                cChiffre.a = alpha
                cSuffixe.a = alpha * 0.85

                draw.SimpleText(a.txt, "ArkXP_Gain", x + 1, y + 2, cOmbre, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
                draw.SimpleText(a.txt, "ArkXP_Gain", x, y, cChiffre, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
                draw.SimpleText(" XP", "ArkXP_Suffixe", x + a.w1 + 1, y - 2 * echelle + 2, cOmbre, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
                draw.SimpleText(" XP", "ArkXP_Suffixe", x + a.w1, y - 2 * echelle, cSuffixe, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            end
        end
    end
end)

