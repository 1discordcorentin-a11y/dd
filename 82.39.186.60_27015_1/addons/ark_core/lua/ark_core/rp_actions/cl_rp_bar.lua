-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/rp_actions/cl_rp_bar.lua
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
-- LA BARRE D'ACTION DE JEU DE RÔLE
--
-- Elle accompagne un geste qui dure : manger, se changer, se soigner. Elle
-- s'adresse à celui qui agit, pas à la salle — discrète, en bas, sans couleur
-- d'alerte. Mais elle doit se LIRE d'un coup d'oeil : combien de temps reste,
-- et est-ce que ça avance encore.
--
-- Ce qui la rend vivante, et pourquoi :
--   · une HORLOGE LOCALE au lieu de CurTime : les fondus ne dépendent pas du
--     tick serveur, ils restent lisses même quand le serveur souffre ;
--   · un remplissage qui RATTRAPE sa cible au lieu de la suivre — la barre ne
--     saute jamais, même si une variable réseau arrive en retard ;
--   · un liseré clair en tête du remplissage : la seule chose qui bouge
--     vraiment, c'est lui qui dit « ça avance » ;
--   · un balayage très faible sur le remplissage, pour que la barre ne
--     paraisse pas morte pendant neuf secondes ;
--   · une sortie qui se souvient : terminée, elle monte et s'efface ; coupée,
--     elle vire au rouge une demi-seconde. On sait ce qui vient de se passer
--     sans lire un message.
--
-- Coût quand rien ne se passe : deux lectures de variable réseau et un `return`.
-- Aucune allocation par frame : couleurs scratch mutées en place, polices
-- construites au chargement, textes mémoïsés (OPTIMISATION.md §2).

if not CLIENT then return end

local BAR_W, BAR_H = 330, 8
local MARGE_BAS    = 108

-- Palette : le parchemin du serveur, pas une jauge de jeu vidéo.
local C_OMBRE = Color(0,   0,   0,   0)
local C_CADRE = Color(28,  24,  20,  0)
local C_FOND  = Color(52,  46,  38,  0)
local C_FILL  = Color(226, 214, 186, 0)
local C_TETE  = Color(255, 250, 236, 0)
local C_TEXTE = Color(232, 224, 206, 0)
local C_TEMPS = Color(176, 164, 142, 0)

-- Teinte d'interruption, vers laquelle le remplissage glisse.
local ROUGE_R, ROUGE_G, ROUGE_B = 196, 74, 58

local function BuildFonts()
    local s = math.max(0.6, ScrH() / 1080)
    surface.CreateFont("ArkRPBar_Label", {
        font = "Rajdhani SemiBold", extended = true,
        size = math.floor(19 * s), weight = 600, antialias = true,
    })
    surface.CreateFont("ArkRPBar_Time", {
        font = "Chakra Petch", extended = true,
        size = math.floor(16 * s), weight = 500, antialias = true,
    })
end
BuildFonts()
hook.Add("OnScreenSizeChanged", "ArkRPBar_Fonts", BuildFonts)

-- État local : il ne vit que pendant l'action et se remet à zéro tout seul.
local horloge    = 0
local alpha      = 0   -- 0..1, fondu d'entrée et de sortie
local remplit    = 0   -- remplissage AFFICHÉ, qui rattrape la cible
local sortie     = 0   -- 0..1, l'animation de fin
local rouge      = 0   -- 0..1, teinte d'interruption
local actifAvant = false
local labelCache = ""
local tempsCache = ""
local dixiemeVu  = -1
local finVue     = 0
local dureeTotale = 1

local function easeOutCubic(t)
    t = 1 - t
    return 1 - t * t * t
end

hook.Add("HUDPaint", "ARK_RPAction_Bar", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local actif = ply:GetNWBool("Ark_Channeling", false)
              and ply:GetNWString("Ark_ChannelStyle", "") == "rp"

    -- SORTIE IMMÉDIATE quand il ne se passe rien et que le fondu est fini.
    -- C'est cette ligne qui rend le hook gratuit en dehors des actions.
    if not actif and alpha <= 0 and sortie <= 0 then
        if actifAvant then actifAvant = false end
        return
    end

    local maintenant = RealTime()
    local dt = math.Clamp(maintenant - horloge, 0, 0.1)
    horloge = maintenant

    -- ── Bascules d'état ─────────────────────────────────────────────────
    if actif and not actifAvant then
        -- Nouvelle action : on repart de zéro sans traîner la précédente.
        remplit, sortie, rouge, alpha = 0, 0, 0, 0
        labelCache, tempsCache, dixiemeVu, finVue = "", "", -1, 0
    elseif actifAvant and not actif then
        -- L'action vient de finir. Menée au bout, ou coupée ? Le remplissage
        -- le dit : arrivé près de 1, c'est qu'elle est allée jusqu'au bout.
        sortie = 1
        if remplit < 0.92 then rouge = 1 end
    end
    actifAvant = actif

    alpha  = math.Approach(alpha,  actif and 1 or 0, dt * (actif and 5 or 3))
    sortie = math.Approach(sortie, 0, dt * 1.6)
    rouge  = math.Approach(rouge,  0, dt * 2.0)
    if alpha <= 0 and sortie <= 0 then return end

    -- ── Progression ─────────────────────────────────────────────────────
    local cible = 1
    if actif then
        local fin = ply:GetNWFloat("Ark_ChannelEnd", 0)
        -- La durée totale se mesure UNE fois, au premier passage : la déduire
        -- chaque frame de ce qu'il reste donnerait toujours 0.
        if fin ~= finVue then
            finVue = fin
            dureeTotale = math.max(0.1, fin - CurTime())
        end
        cible = math.Clamp(1 - ((fin - CurTime()) / dureeTotale), 0, 1)
    end

    -- Rattrapage plutôt que suivi : une variable réseau en retard se traduit
    -- par un léger décalage, jamais par un à-coup.
    remplit = remplit + (cible - remplit) * math.min(1, dt * 9)

    -- ── Géométrie ───────────────────────────────────────────────────────
    local s = math.max(0.6, ScrH() / 1080)
    local w = math.floor(BAR_W * s)
    local h = math.floor(BAR_H * s)
    local x = math.floor(ScrW() * 0.5 - w * 0.5)
    -- La sortie fait MONTER la barre en s'effaçant : le geste se termine, il
    -- s'éloigne. Un fondu seul aurait l'air d'un défaut d'affichage.
    local y = math.floor(ScrH() - MARGE_BAS * s
                         - (1 - alpha) * 6 * s
                         - easeOutCubic(1 - sortie) * 12 * s)
    local a = math.max(alpha, sortie) * 255

    -- ── Dessin ──────────────────────────────────────────────────────────
    C_OMBRE.a = a * 0.30
    draw.RoundedBox(6, x - 3, y - 2, w + 6, h + 6, C_OMBRE)

    C_CADRE.a = a * 0.85
    draw.RoundedBox(4, x - 1, y - 1, w + 2, h + 2, C_CADRE)

    C_FOND.a = a * 0.95
    draw.RoundedBox(3, x, y, w, h, C_FOND)

    local fw = math.floor(w * math.Clamp(remplit, 0, 1))
    if fw > 1 then
        C_FILL.r = 226 + (ROUGE_R - 226) * rouge
        C_FILL.g = 214 + (ROUGE_G - 214) * rouge
        C_FILL.b = 186 + (ROUGE_B - 186) * rouge
        C_FILL.a = a
        draw.RoundedBox(3, x, y, fw, h, C_FILL)

        -- Balayage : une bande claire traverse lentement le remplissage. Très
        -- faible — on ne doit la remarquer qu'en la cherchant. Son rôle est
        -- d'empêcher la barre de paraître figée sur une action longue.
        if actif and rouge <= 0.01 then
            local bx = x + ((horloge * 0.35) % 1) * w
            local bw = math.min(28 * s, x + fw - bx)
            if bw > 0 then
                C_TETE.a = a * 0.10
                surface.SetDrawColor(C_TETE.r, C_TETE.g, C_TETE.b, C_TETE.a)
                surface.DrawRect(bx, y, bw, h)
            end
        end

        -- Le liseré de tête : la seule chose qui bouge vraiment.
        if actif then
            C_TETE.a = a * 0.9
            local lw = math.max(1, 2 * s)
            draw.RoundedBox(0, x + fw - lw, y, lw, h, C_TETE)
        end
    end

    -- ── Libellé et temps restant ────────────────────────────────────────
    local label = ply:GetNWString("Ark_ChannelLabel", "")
    if label ~= labelCache then labelCache = label end

    if labelCache ~= "" then
        C_TEXTE.a = a * 0.95
        draw.SimpleText(labelCache, "ArkRPBar_Label", x, y - 6 * s,
            C_TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end

    if actif then
        local reste = math.max(0, finVue - CurTime())
        -- Mémoïsé au dixième : la chaîne se reconstruit dix fois par seconde
        -- au lieu d'une fois par image.
        local dixieme = math.floor(reste * 10)
        if dixieme ~= dixiemeVu then
            dixiemeVu = dixieme
            tempsCache = string.format("%.1f s", dixieme / 10)
        end
        C_TEMPS.a = a * 0.80
        draw.SimpleText(tempsCache, "ArkRPBar_Time", x + w, y - 6 * s,
            C_TEMPS, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    end
end)

