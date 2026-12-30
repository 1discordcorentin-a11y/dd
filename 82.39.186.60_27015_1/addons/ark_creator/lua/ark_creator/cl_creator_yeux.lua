-- oink.industries
-- lua source: addons/ark_creator/lua/ark_creator/cl_creator_yeux.lua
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

-- ═══════════════════════════════════════════════════════════════
--  ARK_YEUX — le materiau
-- ═══════════════════════════════════════════════════════════════
--
-- Un materiau par oeil et par tete, bati sur le modele exact de celui du
-- visage (ARK_ApplyHeadSkinColor) : meme shader, meme bumpmap, meme lightwarp,
-- meme phong. Deux choses changent — sa texture de base est notre atlas, lu par
-- la fenetre d'une seule cellule, et son $color2 porte la couleur de l'iris.
--
-- Il n'y a pas de cible de rendu ici, et c'est voulu : tout est deja dans
-- l'image. L'alpha de l'atlas ne vaut 1 que sur l'iris, donc
-- $blendtintbybasealpha fait le tri tout seul.

if not CLIENT then return end

ARK_YEUX = ARK_YEUX or {}
local M = ARK_YEUX

-- Les chemins que portent les anciennes textures d'oeil : on les reprend tels
-- quels pour que le nouvel oeil s'eclaire exactement comme l'ancien.
local BUMP  = "models/ark_characters/ark_eyecolor/normal"
local LW    = "models/arkaia/shared/lightwarptexture"
local PHONG = "models/ark_characters/ark_eyecolor/phong_exp"

local matAtlas

-- « mips » : sans niveaux reduits, l'iris de 256 px etait lu en entier pour un
-- oeil de quelques pixels a l'ecran, et scintillait des qu'on s'eloignait. Les
-- cases sont bordees de blanc : le melange entre voisines reste du blanc.
--
-- MAIS PAS SUR L'ANCIEN ATLAS (report du 21/11/2026, « les yeux noirs sont
-- gris ») : sa pupille et son limbe sont noirs a alpha 0. Un mip moyenne la
-- couleur et l'alpha chacun de son cote, le masque de teinte s'y dilue, et un
-- iris noir vu a ~8 px ressortait gris (66 au lieu de 16). L'atlas v2 met ces
-- noirs a alpha 255 : noir x teinte = noir, identique de pres, juste de loin.
-- Tant qu'un client n'a pas l'atlas v2 (article 9), il garde l'ancien SANS mips.
local function Atlas()
    if not matAtlas then
        if file.Exists("materials/" .. M.ATLAS_V2, "GAME") then
            matAtlas = Material(M.ATLAS_V2, "noclamp smooth mips")
        else
            matAtlas = Material(M.ATLAS, "noclamp smooth")
        end
    end
    return matAtlas
end

-- La planche des yeux particuliers (article 1). Absente : false, et l'oeil
-- garde son dessin normal plutot qu'une case vide.
local matFormes

local function AtlasFormes()
    if matFormes == nil then
        matFormes = file.Exists("materials/" .. M.ATLAS_F, "GAME")
            and Material(M.ATLAS_F, "noclamp smooth mips") or false
    end
    return matFormes or nil
end

-- CreateMaterial est un cache global PAR NOM : rappeler un nom deja pris rend
-- l'ancien materiau et IGNORE la nouvelle table de parametres. Chaque materiau
-- doit donc avoir son nom, et le compteur ne redescend jamais.
local compteur = 0

local function Fabriquer(transfo, planche)
    compteur = compteur + 1
    local nom = "ArkOeil_" .. compteur
    local mat = CreateMaterial(nom, "VertexLitGeneric", {
        ["$basetexture"]            = "models/debug/debugwhite",
        ["$bumpmap"]                = BUMP,
        ["$lightwarptexture"]       = LW,
        ["$phong"]                  = "1",
        ["$phongboost"]             = "24",
        ["$phongalbedotint"]        = "1",
        ["$phongexponenttexture"]   = PHONG,
        ["$phongfresnelranges"]     = "[0 0 1]",
        ["$rimlight"]               = "1",
        ["$rimlightexponent"]       = "3",
        ["$rimlightboost"]          = "4",
        ["$halflambert"]            = "1",
        -- LA TEINTE NE S'APPLIQUE QUE LA OU L'ALPHA VAUT 1, c'est-a-dire sur le
        -- seul iris. Sans ces deux lignes, $color2 repeindrait aussi le blanc
        -- de l'oeil et la pupille.
        ["$blendtintbybasealpha"]   = "1",
        ["$blendtintcoloroverbase"] = "0",
        -- La fenetre sur une cellule de l'atlas. Elle se pose ICI et nulle part
        -- ailleurs : posee apres coup sur un materiau deja bati, elle ne serait
        -- pas relue.
        ["$basetexturetransform"]   = transfo,
    })
    local tex = (planche or Atlas()):GetTexture("$basetexture")
    if tex then mat:SetTexture("$basetexture", tex) end
    return mat, nom
end

-- Pose l'iris sur une tete. `reglage` est la table rendue par ARK_YEUX.Decoder,
-- ou nil pour laisser la tete a ses anciens materiaux d'oeil.
--
-- Rend true quand il a pris la main, false sinon — l'appelant sait alors qu'il
-- doit poser les chemins de la fiche comme avant.
function M.Poser(head, reglage)
    if not IsValid(head) then return false end
    if not reglage then
        head._ArkOeilCell, head._ArkOeilCellD = nil, nil
        return false
    end

    -- ON NE RECONSTRUIT QUE SUR LA TAILLE. La couleur n'est qu'un $color2 pose
    -- sur le materiau existant ; se fier a la signature entiere fabriquerait
    -- deux materiaux neufs a chaque cran de la barre de teinte, et
    -- CreateMaterial ne rend jamais un nom.
    -- Un oeil particulier se repere par un numero negatif : il ne se confond
    -- jamais avec une case de l'atlas des tailles.
    local cell = M.Cellule(reglage.i, reglage.p)
    local planche = AtlasFormes()
    local fg = planche and reglage.fg or 0
    local fd = planche and reglage.fd or 0
    local cg = (fg > 0) and -fg or cell
    local cd = (fd > 0) and -fd or cell
    if head._ArkOeilCell ~= cg or head._ArkOeilCellD ~= cd or not head._ArkOeilG then
        head._ArkOeilCell, head._ArkOeilCellD = cg, cd
        local transfo = M.Transformation(reglage.i, reglage.p)
        local mg, ng = Fabriquer((fg > 0) and M.TransformationForme(fg) or transfo, (fg > 0) and planche or nil)
        local md, nd = Fabriquer((fd > 0) and M.TransformationForme(fd) or transfo, (fd > 0) and planche or nil)
        head._ArkOeilG, head._ArkOeilNomG = mg, ng
        head._ArkOeilD, head._ArkOeilNomD = md, nd
    end

    local g, d = reglage.g, reglage.d
    head._ArkOeilG:SetVector("$color2", Vector(g[1] / 255, g[2] / 255, g[3] / 255))
    head._ArkOeilD:SetVector("$color2", Vector(d[1] / 255, d[2] / 255, d[3] / 255))
    head:SetSubMaterial(0, "!" .. head._ArkOeilNomG)
    head:SetSubMaterial(1, "!" .. head._ArkOeilNomD)
    return true
end

-- Rend la tete a ses anciens materiaux : a appeler quand un personnage n'a plus
-- de reglage d'iris, sinon les sous-materiaux resteraient sur les notres.
function M.Retirer(head)
    if not IsValid(head) then return end
    head._ArkOeilCell, head._ArkOeilCellD = nil, nil
    head._ArkOeilG, head._ArkOeilD = nil, nil
    head._ArkOeilNomG, head._ArkOeilNomD = nil, nil
end

