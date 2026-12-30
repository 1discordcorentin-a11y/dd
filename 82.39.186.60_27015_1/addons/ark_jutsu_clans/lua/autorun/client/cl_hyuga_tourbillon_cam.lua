-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_hyuga_tourbillon_cam.lua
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
-- VUE EXTERIEURE DU TOURBILLON DU HAKKE.
--
-- Deux cameras se disputaient la technique : celle-ci, qui reculait de 90
-- unites SANS dessiner le joueur (on tournait donc sur soi-meme en ne voyant
-- rien tourner), et un bloc dans la camera commune qui placait un point de vue
-- fixe derriere le dos. Comme les deux repondent au meme evenement, celle qui
-- l'emportait dependait de l'ordre de chargement.
--
-- Il n'en reste qu'une, et c'est une vraie vue exterieure : le corps est
-- dessine, la camera suit le REGARD (pas l'orientation du modele, qui tourne
-- quatre fois par seconde), et elle se rapproche quand un mur est derriere.
--
-- Valeurs de rendu : elles vivent ici, pas dans la config de la technique.
-- Un panel d'equilibrage n'a rien a faire d'une distance de camera.

local RECUL     = 135   -- distance derriere le joueur
local HAUTEUR   = 55    -- hauteur au-dessus des pieds
local EPAULE    = 14    -- decalage lateral, pour degager le corps du centre
local MARGE_MUR = 12    -- on s'arrete a cette distance d'un mur
local ENTREE    = 6     -- vitesse d'installation et de retour de la vue

local fondu = 0
-- Vecteurs de travail reutilises : une camera tourne a chaque image, et
-- OPTIMISATION.md interdit d'allouer par image sur ce chemin.
local axe = Vector()
local vise = Vector()
local regard = Vector()
local HULL_MIN, HULL_MAX = Vector(-8, -8, -8), Vector(8, 8, 8)
local sonde = { mins = HULL_MIN, maxs = HULL_MAX, mask = MASK_SOLID_BRUSHONLY }

hook.Add("CalcView", "Hyuga_Tourbillon_VueExterieure", function(ply, origin, angles, fov)
    if not IsValid(ply) or ply ~= LocalPlayer() then return end

    local actif = ply:Alive() and ply:GetNWBool("Hyuga_TourbillonActive", false)

    -- Le fondu evite le claquement a l'entree comme a la sortie : la vue part
    -- de la tete et s'installe derriere, puis revient toute seule.
    fondu = math.Approach(fondu, actif and 1 or 0, FrameTime() * ENTREE)
    if fondu <= 0 then return end

    local pieds = ply:GetPos()
    local tete = ply:GetPos()
    tete.z = tete.z + HAUTEUR

    -- La camera suit le regard du joueur, jamais l'angle du modele : celui-ci
    -- est repose sur le serveur a chaque image de la toupie.
    local avant, droite = angles:Forward(), angles:Right()

    axe:Set(tete)
    axe.x = axe.x + (avant.x * -RECUL + droite.x * EPAULE) * fondu
    axe.y = axe.y + (avant.y * -RECUL + droite.y * EPAULE) * fondu
    axe.z = axe.z + (avant.z * -RECUL + droite.z * EPAULE) * fondu

    -- Un mur derriere le dos ramene la camera devant lui plutot que dedans.
    sonde.start, sonde.endpos, sonde.filter = tete, axe, ply
    local tr = util.TraceHull(sonde)
    if tr.Hit then
        local n = tr.HitNormal
        axe:Set(tr.HitPos)
        axe.x = axe.x + n.x * MARGE_MUR
        axe.y = axe.y + n.y * MARGE_MUR
        axe.z = axe.z + n.z * MARGE_MUR
    end

    vise:Set(pieds)
    vise.z = vise.z + HAUTEUR - 5

    regard:Set(vise)
    regard:Sub(axe)
    local ang = regard:Angle()

    return {
        origin = axe,
        angles = LerpAngle(fondu, angles, ang),
        fov = (ARK_CamFov and ARK_CamFov(fov) or fov),
        drawviewer = true,
    }
end)

