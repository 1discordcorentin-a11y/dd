-- oink.industries
-- lua source: addons/ark_zone_paisible/lua/autorun/client/cl_zone_paisible.lua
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
--  LES ZONES PAISIBLES — LE MESSAGE, EN BAS A DROITE
--
--  Il apparait a l'entree d'une zone, reste quelques secondes, puis s'efface.
--  Il revient si le joueur ressort et rentre a nouveau, ou si le serveur lui
--  rappelle la regle parce qu'il vient de frapper.
--
--  ─────────────────────────────────────────────────────────────────────────
--  CE QUI NE TOURNE PAS PAR FRAME
--
--  La position n'est pas testee dans `Think`. Entrer dans une zone n'est pas
--  une affaire de milliseconde, et `Think` tourne soixante fois par seconde :
--  un minuteur au quart de seconde suffit, on ne traverse pas une place de
--  village en 250 ms.
--
--  Et `HUDPaint` n'existe QUE quand il y a quelque chose a montrer : pose a
--  l'entree, retire des que le message a fini de s'effacer. Un hook absent ne
--  coute rien, et ne peut rien dessiner par accident.
-- ============================================================================

if not CLIENT then return end

local Z = ARK_ZONE_PAISIBLE

local DUREE = 6      -- secondes d'affichage
local FONDU = 0.45   -- entree et sortie

-- ── LES POLICES ─────────────────────────────────────────────────────────────
--
--  `surface.CreateFont` ecrit dans un espace de noms PARTAGE par tout le
--  serveur : le dernier charge gagne, en silence. Le prefixe `ArkZP_` a ete
--  verifie libre avant d'etre pris.
local function Polices()
    local h = ScrH()
    surface.CreateFont("ArkZP_Titre", {
        font = "JANSINA", size = math.max(15, math.Round(h * 0.020)),
        weight = 600, antialias = true, extended = true,
    })
    surface.CreateFont("ArkZP_Texte", {
        font = "JANSINA", size = math.max(13, math.Round(h * 0.017)),
        weight = 400, antialias = true, extended = true,
    })
end
Polices()
hook.Add("OnScreenSizeChanged", "ARK_ZP_Polices", Polices)

-- ── LES COULEURS, POSEES UNE FOIS ───────────────────────────────────────────
--
--  Zero allocation par frame (OPTIMISATION.md §2) : l'alpha est modifie en
--  place, jamais un `Color()` dans le chemin de rendu.
local C_FOND  = Color(12, 14, 12, 0)
local C_BORD  = Color(126, 196, 148, 0)
local C_TITRE = Color(158, 222, 180, 0)
local C_TEXTE = Color(226, 224, 216, 0)

-- ── L'ETAT ──────────────────────────────────────────────────────────────────
local montre = nil        -- { texte, ne, fin }
local zoneActuelle = nil
local pose = false

--- DECLARE ICI, AVANT SON USAGE. En Lua, un `local` declare apres l'endroit ou
--- on l'appelle est lu comme une GLOBALE nil : rien au chargement, rien a la
--- lecture, et ca explose la premiere fois que la ligne s'execute. C'est le
--- piege du §22 de CLAUDE.md, deja paye une fois sur ce serveur.
local Dessiner

local function Poser()
    if pose then return end
    pose = true
    hook.Add("HUDPaint", "ARK_ZP_Affichage", Dessiner)
end

local function Retirer()
    if not pose then return end
    pose = false
    hook.Remove("HUDPaint", "ARK_ZP_Affichage")
end

local function Montrer(texte)
    if not isstring(texte) or texte == "" then return end
    montre = { texte = texte, ne = CurTime(), fin = CurTime() + DUREE }
    Poser()
end

-- ── LA LISTE VIENT DU SERVEUR ───────────────────────────────────────────────

net.Receive("ARK_ZP_Zones", function()
    local n = net.ReadUInt(8)
    local liste = {}
    for i = 1, n do
        liste[i] = {
            name    = net.ReadString(),
            message = net.ReadString(),
            -- Trois flottants par coin : voir le commentaire cote serveur.
            min     = Vector(net.ReadFloat(), net.ReadFloat(), net.ReadFloat()),
            max     = Vector(net.ReadFloat(), net.ReadFloat(), net.ReadFloat()),
        }
    end
    Z.Liste = liste

    -- LA ZONE COURANTE EST OUBLIEE. Sans ca, un joueur deja sur la place au
    -- moment ou un admin la redessine resterait marque « dedans » pour l'ancienne
    -- boite, et ne verrait jamais le message de la nouvelle.
    zoneActuelle = nil
end)

net.Receive("ARK_ZP_Rappel", function()
    Montrer(net.ReadString())
end)

-- ── L'ENTREE ET LA SORTIE ───────────────────────────────────────────────────

timer.Create("ARK_ZP_Position", 0.25, 0, function()
    -- L'EARLY-OUT LE MOINS CHER : sans zone sur cette carte, rien n'est calcule.
    if #Z.Liste == 0 then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local zone = Z.Trouver(ply:GetPos())

    -- ON NE PARLE QU'AUX TRANSITIONS. Rester dans une zone n'affiche rien de
    -- plus : le message a ete lu, le repeter serait du harcelement.
    if zone ~= zoneActuelle then
        zoneActuelle = zone
        if zone then Montrer(Z.Message(zone)) end
    end
end)

-- ── LE RENDU ────────────────────────────────────────────────────────────────

Dessiner = function()
    if not montre then return end

    local t = CurTime()
    if t > montre.fin then
        montre = nil
        Retirer()
        return
    end

    -- Un fondu a l'entree et a la sortie, sans allouer : un simple facteur.
    local a = math.min(1, (t - montre.ne) / FONDU, (montre.fin - t) / FONDU)
    if a <= 0 then return end

    local w, h = ScrW(), ScrH()
    local titre = "ZONE PAISIBLE"

    surface.SetFont("ArkZP_Texte")
    local tw = surface.GetTextSize(montre.texte)
    surface.SetFont("ArkZP_Titre")
    local titrew = surface.GetTextSize(titre)

    local marge = h * 0.015
    local bw = math.max(tw, titrew) + marge * 2
    local bh = h * 0.070
    local bx = w - bw - h * 0.026
    -- AU-DESSUS DU BAS DE L'ECRAN, pas colle au bord : le HUD de vie et de
    -- chakra occupe deja les tout derniers pourcents.
    local by = h - bh - h * 0.060

    C_FOND.a = 210 * a
    surface.SetDrawColor(C_FOND)
    draw.NoTexture()
    surface.DrawRect(bx, by, bw, bh)

    -- Un lisere a gauche, comme les cartouches du reste du serveur.
    C_BORD.a = 225 * a
    surface.SetDrawColor(C_BORD)
    surface.DrawRect(bx, by, math.max(2, h * 0.0022), bh)

    C_TITRE.a = 255 * a
    C_TEXTE.a = 240 * a

    draw.SimpleText(titre, "ArkZP_Titre", bx + marge, by + marge * 0.6,
        C_TITRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(montre.texte, "ArkZP_Texte", bx + marge, by + bh - marge * 0.6,
        C_TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
end

-- ============================================================================
--  VOIR LES BOITES
--
--  Une zone est invisible : rien ne dit, en jeu, ou elle commence. Sans cette
--  commande on ne peut pas verifier qu'un coin a bien ete releve au sol, et on
--  decouvre l'erreur des mois plus tard en constatant que le message ne sort
--  jamais.
--
--  Le hook de rendu n'est pose que quand l'affichage est demande.
-- ============================================================================

local voit = false
local C_BOITE = Color(120, 220, 160, 40)

local function DessinerBoites()
    for _, z in ipairs(Z.Liste) do
        local mini, maxi = Z.Bornes(z)
        if mini then
            render.SetColorMaterial()
            render.DrawBox(vector_origin, angle_zero, mini, maxi, C_BOITE)
        end
    end
end

concommand.Add("ark_zp_voir", function()
    voit = not voit
    if voit then
        hook.Add("PostDrawTranslucentRenderables", "ARK_ZP_Boites", DessinerBoites)
        chat.AddText(Color(150, 220, 175),
            ("[Zones paisibles] %d boite(s) affichee(s)."):format(#Z.Liste))
    else
        hook.Remove("PostDrawTranslucentRenderables", "ARK_ZP_Boites")
        chat.AddText(Color(150, 220, 175), "[Zones paisibles] boites cachees.")
    end
end)

