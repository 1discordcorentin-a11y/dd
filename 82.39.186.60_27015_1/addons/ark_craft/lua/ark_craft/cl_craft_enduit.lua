-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/cl_craft_enduit.lua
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
--  ARK_CRAFT — LES CHARGES DE LA LAME ENDUITE
--
--  Cinq segments inclines au-dessus de la barre d'objets. Un s'eteint a chaque
--  coup qui a reellement porte.
--
--  LE CLIENT NE COMPTE RIEN. Il affiche un nombre que le serveur lui envoie, et
--  c'est tout : il ne sait pas ce qu'est un impact, ne devine jamais qu'un coup
--  a touche, et n'a aucune raison de se tromper. Une prediction cliente ferait
--  clignoter un segment sur une frappe absorbee.
--
--  LA SILHOUETTE VIENT DE LA REFERENCE DE SLAYN : des parallelogrammes dont les
--  bords obliques descendent vers la droite — le haut decale a gauche. Les
--  rapports sont releves sur son image :
--
--      cote horizontal   4,45 x hauteur
--      decalage oblique  0,72 x hauteur
--
--  Seule la hauteur a ete choisie : neuf unites, pour qu'une rangee de cinq
--  tienne dans 238 — la largeur de la pastille de recolte, notre etalon.
-- ============================================================================

if not CLIENT then return end

ARK_CRAFT = ARK_CRAFT or {}

--- Ce que le serveur nous a dit. Rien d'autre ne l'ecrit.
local charges = 0

--- Le fondu de sortie : l'instant ou la derniere charge est tombee.
local eteintA = 0
local FONDU   = 0.35

local MAX     = 5
local HAUTEUR = 9
--- LA LARGEUR EST CELLE DE LA BOITE, PAS DU COTE.
---
--- La reference donne un COTE HORIZONTAL de 4,45 x la hauteur, et un decalage
--- oblique de 0,72. La boite qui contient les deux vaut donc 5,17 x la
--- hauteur : 46 pour une hauteur de 9. Confondre les deux rétrécissait la
--- rangee de trente unites et aplatissait la silhouette.
local LARGEUR = 46      -- (4,45 + 0,72) x hauteur
local PENTE   = 6.5     -- 0,72 x hauteur
local ECART   = 2
local BAS     = 0.115   -- part de la hauteur d'ecran, au-dessus des slots

--- Les couleurs de la charte. Declarees une fois : rien n'est alloue par image.
---
---  UNE TEINTE PAR ENDUIT, ET C'EST NECESSAIRE : deux poisons dont la rangee se
---  ressemble, c'est un joueur qui croit porter l'autre et decouvre son erreur
---  au cinquieme coup. Le violet reste celui de la fiole ; le nocturne prend un
---  bleu de nuit.
local COL_PLEIN = Color(150, 120, 235)   -- UI.VIOLET, la fiole empoisonnee
local COL_NUIT  = Color(90, 180, 235)    -- le poison nocturne
local COL_VIDE  = Color(13, 17, 24)      -- UI.INPUT
local COL_BORD  = Color(44, 55, 74)      -- UI.BORDER

--- Quel enduit la rangee represente. 1 = fiole, 2 = nocturne.
local typeEnduit = 1

--- Les couleurs de travail, reutilisees d'une image a l'autre.
local kPlein = Color(150, 120, 235, 255)
local kVide  = Color(13, 17, 24, 255)
local kBord  = Color(44, 55, 74, 255)

local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end

-- Le meme interrupteur que le serveur, cote client. `FCVAR_REPLICATED` n'a pas
-- lieu d'etre : on veut pouvoir tracer le client seul.
CreateClientConVar("ark_craft_enduit_debug_cl", "0", false, false,
    "1 = journalise ce que le client recoit pour la lame enduite")

local cvDebug
local function Tracer(etape, format_, ...)
    cvDebug = cvDebug or GetConVar("ark_craft_enduit_debug_cl")
    if not cvDebug or not cvDebug:GetBool() then return end
    print(string.format("[enduit:%d] " .. format_, etape, ...))
end

net.Receive("ARK_Craft_EnduitCharges", function()
    local n = net.ReadUInt(4)
    local t = net.ReadUInt(2)
    -- ON GARDE LA TEINTE DE L'ENDUIT QUI S'ETEINT. A zero charge le serveur
    -- n'envoie plus de type : sans cela le fondu final repasserait au violet
    -- sous les yeux du joueur.
    if t and t > 0 then typeEnduit = t end
    Tracer(4, "client : %d charges recues (type %s)", n, tostring(t))
    -- LA DERNIERE CHARGE OUVRE LE FONDU. Passer de un a zero laisse la rangee
    -- s'effacer ; la retirer d'un coup ferait disparaitre le dernier segment
    -- avant que le joueur ait vu qu'il l'avait depense.
    if n == 0 and charges > 0 then eteintA = CurTime() end
    charges = n
end)

--- Un parallelogramme incline, plein ou eteint.
---
--- ON DESSINE UN POLYGONE, PAS UN RECTANGLE TOURNE. `surface.DrawPoly` accepte
--- quatre sommets : c'est exactement ce qu'il faut, et la bordure suit la forme
--- au lieu de rester droite.
-- Un seul polygone de travail, remis a jour sur place : `surface.DrawPoly` le lit
-- tout de suite et ne le garde pas. Avant, cinq tables neuves par segment et par image.
local kPoly = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Segment(x, y, w, h, pente, plein, alpha)
    local poly = kPoly
    poly[1].x, poly[1].y = x + pente, y
    poly[2].x, poly[2].y = x + w, y
    poly[3].x, poly[3].y = x + w - pente, y + h
    poly[4].x, poly[4].y = x, y + h

    if plein then
        -- LA TEINTE SE CHOISIT ICI, PAS A L'ALLOCATION. `kPlein` est la couleur
        -- de travail reutilisee d'une image a l'autre : on la RECOPIE depuis la
        -- constante du bon enduit, sans jamais creer d'objet dans le rendu.
        local src = (typeEnduit == 2) and COL_NUIT or COL_PLEIN
        kPlein.r, kPlein.g, kPlein.b = src.r, src.g, src.b
        kPlein.a = alpha
        surface.SetDrawColor(kPlein)
        draw.NoTexture()
        surface.DrawPoly(poly)
    else
        kVide.a = alpha
        surface.SetDrawColor(kVide)
        draw.NoTexture()
        surface.DrawPoly(poly)

        -- LE LISERE DESSINE LA RANGEE ENTIERE, meme vide. C'est ce qui permet
        -- de compter ce qu'il reste sans fond ni cadre.
        kBord.a = alpha
        surface.SetDrawColor(kBord)
        for i = 1, 4 do
            local a, b = poly[i], poly[i % 4 + 1]
            surface.DrawLine(a.x, a.y, b.x, b.y)
        end
    end
end

hook.Add("HUDPaint", "ARK_Craft_EnduitCharges", function()
    -- SANS ENDUIT, RIEN. Pas de rangee vide, pas de place reservee : le HUD
    -- n'existe que pendant qu'il a quelque chose a dire.
    local alpha = 255
    if charges <= 0 then
        local age = CurTime() - eteintA
        if eteintA <= 0 or age >= FONDU then return end
        alpha = math.floor(255 * (1 - age / FONDU))
    end

    local w     = S(LARGEUR)
    local h     = S(HAUTEUR)
    local pente = S(PENTE)
    local ecart = S(ECART)

    local total = MAX * w + (MAX - 1) * ecart
    local x     = (ScrW() - total) * 0.5
    local y     = ScrH() * (1 - BAS)

    for i = 1, MAX do
        Segment(x, y, w, h, pente, i <= charges, alpha)
        x = x + w + ecart
    end
end)

