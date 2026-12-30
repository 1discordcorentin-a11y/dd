-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_refraction_legere.lua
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

if SERVER then return end

-- ============================================================================
--  LE REFLET DE L'EAU NE REDESSINE PLUS CE QU'IL COUPE (27/09/2026).
--
--  Pour peindre l'eau, le moteur rend la scene une seconde fois dans la texture
--  de refraction (_rt_WaterRefraction), puis ne garde que ce qui est SOUS la
--  surface. En foule au bord de l'eau, chaque joueur y etait redessine en
--  entier : corps, tete et ses expressions (calculees sur le processeur),
--  chevelure, accessoires, chapeau, masque, arme de dos, marques. C'etait la
--  moitie des passages de dessin d'une image (profil du 27/09 : 187 sur 374,
--  46 joueurs sur la plage, 16 FPS).
--
--  Ce qui est au-dessus de la surface ne se voit pas dans cette vue : on ne le
--  dessine plus. Le rendu est identique.
--    * Joueur qui ne touche pas l'eau (WaterLevel 0) : rien de lui n'est sous
--      la surface, il est saute dans cette vue (PrePlayerDraw renvoie true, donc
--      ni corps ni PostPlayerDraw).
--    * Pieds dans l'eau (WaterLevel 1) : le corps reste (ses jambes se voient
--      a travers l'eau), mais ARK_PasseRefraction dit aux cosmetiques de ne pas
--      se dessiner a ce passage : ils sont tous au-dessus de la surface.
--    * Tete et chevelure (modeles a part, dessines par le moteur independamment
--      du corps) : sautees tant que le joueur n'a pas la tete sous l'eau
--      (WaterLevel 3), via ARK_HorsRefraction, appele par leur RenderOverride.
--
--  On ne touche a rien quand : la camera est sous l'eau ; le passage est une
--  ombre ou un contour ; le personnage est transforme, porte, invisible (tete
--  cachee ou absente — ces etats dessinent leur propre modele et avancent leurs
--  animations a chaque passage).
--
--  Coupe-circuit, pose par le serveur pour tout le monde (sh_ark_dessin_reglages.lua) :
--  ark_refraction_legere 0.
--
--  LE REFLET DE L'EAU NE REDESSINE PLUS LES JOUEURS LOINTAINS (09/12/2026).
--
--  Une eau qui reflete les entites ($reflectentities 1 : le lac du terrain
--  d'entrainement de Kiri ; et toute eau en mode cher, comme le lagon Hoshigaki,
--  chez un joueur reglé sur « reflet total », r_waterforcereflectentities 1)
--  redessine la scene vue d'en dessous dans
--  _rt_WaterReflection, avec chaque joueur du champ en entier : corps, tete et
--  expressions, chevelure, accessoires. Au-dela de LOIN_REFLET unites de l'oeil,
--  un joueur n'y fait plus que quelques pixels, attenues et brouilles par la
--  surface : il est saute dans cette vue. Sa tete et sa chevelure (greffees
--  en EF_BONEMERGE_FASTCULL) ne s'y dessinent alors plus non plus (vu au banc
--  du 09/12) ; ARK_HorsRefraction le leur dit aussi, par surete. Il reste dessine :
--    * s'il tient une arme qui a un modele : le moteur la dessine a part, elle
--      flotterait seule dans le reflet (SANS_MODELE : les armes sans modele) ;
--    * dans les memes cas qu'en refraction (ombre, contour, tete cachee ou
--      absente).
--  Le reflet est rendu depuis l'oeil REFLECHI sous la surface : EyePos() y est
--  sous l'eau. Pas de test « camera sous l'eau » dans cette vue (le moteur ne
--  la rend que camera hors de l'eau) : il y repondrait oui, et sa reponse,
--  gardee pour toute l'image, couperait aussi la refraction rendue ensuite.
--  La distance se prend a cet oeil reflechi : c'est elle qui fait la taille a
--  l'image.
--
--  Coupe-circuit : ark_reflet_leger 0.
-- ============================================================================

local cvActif = GetConVar("ark_refraction_legere")
    or CreateConVar("ark_refraction_legere", "1", FCVAR_REPLICATED, "", 0, 1)
local cvReflet = GetConVar("ark_reflet_leger")
    or CreateConVar("ark_reflet_leger", "1", FCVAR_REPLICATED, "", 0, 1)
local actif = cvActif:GetBool()
local reflet = cvReflet:GetBool()
-- Valeurs repliquees : relues chaque seconde (le rappel de changement n'est pas
-- garanti cote client pour une convar du serveur).
timer.Create("ARK_RefractionLegere_Reglage", 1, 0, function()
    actif = cvActif:GetBool()
    reflet = cvReflet:GetBool()
end)

--- Vrai pendant le passage de dessin en cours si c'est la refraction de l'eau
--- et que ce joueur n'y montre que ses jambes : ses cosmetiques peuvent sauter
--- ce passage. Pose par le PrePlayerDraw ci-dessous a CHAQUE passage (le
--- PostPlayerDraw du meme joueur suit toujours son PrePlayerDraw).
ARK_PasseRefraction = false

local band = bit.band
local GetRenderTarget = render.GetRenderTarget
-- Vues de l'eau, par nom de cible de rendu : 1 = refraction, 2 = reflet, 0 = autre.
local VUES_EAU = { _rt_waterrefraction = 1, _rt_waterreflection = 2 }
local vuesCibles = setmetatable({}, {__mode = "k"})
-- Drapeaux STUDIO_SHADOWDEPTHTEXTURE | STUDIO_SHADOWTEXTURE | STUDIO_SSAODEPTHTEXTURE
local PASSES_OMBRE = 0x68000000
-- Au-dela de cette distance a l'oeil (unites), un joueur n'est plus dessine dans le reflet.
local LOIN_REFLET = 1500
local LOIN_REFLET2 = LOIN_REFLET * LOIN_REFLET
-- Armes sans modele en monde (rien ne flotte quand le joueur est saute).
local SANS_MODELE = {
    ark_swep_poings = true, weapon_ark_toshi = true, weapon_ark_aa = true,
    ark_convoi_traceur = true, swep_jutsu_base = true,
}

local function VueEau()
    local cible = GetRenderTarget()
    if not cible then return 0 end
    local vue = vuesCibles[cible]
    if not vue then
        vue = VUES_EAU[string.lower(cible:GetName() or "")] or 0
        vuesCibles[cible] = vue
    end
    return vue
end

local cameraImage, cameraSousEau = -1, false
local function CameraSousEau()
    local image = FrameNumber()
    if cameraImage ~= image then
        cameraImage = image
        cameraSousEau = band(util.PointContents(EyePos()), CONTENTS_WATER) ~= 0
    end
    return cameraSousEau
end

--- Dans le reflet : vrai si le joueur `ply` (tete visible) est loin de l'oeil
--- et ne tient pas d'arme dessinee a part.
local function LoinDuReflet(ply)
    if ply:GetPos():DistToSqr(EyePos()) <= LOIN_REFLET2 then return false end
    local arme = ply:GetActiveWeapon()
    return not IsValid(arme) or SANS_MODELE[arme:GetClass()] == true
end

--- Vrai si ce passage est une vue de l'eau que `porteur` peut sauter : sa tete,
--- sa chevelure (et ce qui lui est greffe) aussi. Refraction : sa tete est
--- au-dessus de la surface. Reflet : il est loin (LoinDuReflet).
function ARK_HorsRefraction(porteur)
    if ARK_OutlinePass then return false end
    local vue = VueEau()
    if vue == 0 or not IsValid(porteur) then return false end
    if vue == 1 then
        if not actif or CameraSousEau() then return false end
        return porteur:WaterLevel() < 3
    end
    -- Reflet : pas de CameraSousEau (voir l'en-tete).
    if not reflet or not porteur:IsPlayer() then return false end
    -- Meme regle que le corps : tete cachee ou absente, le joueur reste dessine.
    local tete = porteur.ARKHead
    if not IsValid(tete) or tete:GetNoDraw() then return false end
    return LoinDuReflet(porteur)
end

--- Vrai si la vue en cours est la refraction de l'eau, camera hors de l'eau :
--- seul ce qui est SOUS la surface s'y voit. Pour les dessins de monde
--- (PostDrawTranslucentRenderables...) qui tournent une fois par vue.
function ARK_VueRefraction()
    if not actif or ARK_OutlinePass then return false end
    return VueEau() == 1 and not CameraSousEau()
end

hook.Add("PrePlayerDraw", "ARK_RefractionLegere", function(ply, flags)
    ARK_PasseRefraction = false
    if ARK_OutlinePass then return end
    local vue = VueEau()
    if vue == 0 then return end
    if vue == 1 then
        if not actif or CameraSousEau() then return end
    elseif not reflet then
        return   -- reflet : pas de CameraSousEau (voir l'en-tete)
    end
    if band(tonumber(flags) or 0, PASSES_OMBRE) ~= 0 then return end
    local tete = ply.ARKHead
    if not IsValid(tete) or tete:GetNoDraw() then return end
    if vue == 2 then
        if LoinDuReflet(ply) then return true end
        return
    end
    local niveau = ply:WaterLevel()
    if niveau == 0 then return true end
    if niveau == 1 then ARK_PasseRefraction = true end
end)

