-- oink.industries
-- lua source: addons/ark_pilosite/lua/autorun/sh_ark_pilosite.lua
-- LA PILOSITE DU VISAGE : moustache, menton, barbe, favoris, barbe de trois jours.
--
-- Le choix d'un personnage tient dans UNE cle de la table des formes du visage
-- (flex / ark_flex_data), comme les visages d'ark_face_presets. Tout ce qui
-- recopie un visage (clones, vol d'apparence, portraits, escouade) l'emporte
-- donc deja : ni colonne, ni champ reseau en plus. Pas de cle = pas de
-- pilosite : les personnages d'avant ne changent pas.
--
--   arkaia_pil1_<choix des 5 zones>_<longueurs des 4 zones et densite>_<teinte>
--   arkaia_pil1_11100_99900_s          s = la couleur des sourcils
--   arkaia_pil1_00002_00007_5a3d2b     sinon rrggbb
--
-- L'ORDRE DES ZONES ET DES CHOIX EST CE QUI EST ENREGISTRE : on ajoute a la
-- fin d'une liste, on ne reordonne et on ne retire jamais.

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ark_pilosite/cl_pilosite.lua")
    AddCSLuaFile("ark_pilosite/cl_pilosite_masques.lua")
end

ARK_PILOSITE = ARK_PILOSITE or {}
local P = ARK_PILOSITE

P.PREFIXE = "arkaia_pil"
P.MODELE  = "models/slayn/arkaia/arkaia_pilosite/arkaia_pilosite.mdl"
P.CRANS   = 9      -- longueur et densite : 0 a 9

-- DEUX MODELES (12/12/2026). `n1` choix d'une zone sont dans le premier modele,
-- les suivants dans le second (bodygroup = choix - n1). Le premier porte deja
-- 373 cles de forme, studiomdl en refuse plus de 512 : les coupes neuves vont
-- dans P.MODELE2, et le premier n'a pas bouge d'un octet.
P.MODELE2 = "models/slayn/arkaia/arkaia_pilosite/arkaia_pilosite2.mdl"
P.ZONES = {
    { cle = "moustache", nom = "Moustache",     n1 = 3, choix = { "Fournie", "Fine", "Longue", "Crayon", "Guidon", "Fer à cheval" } },
    { cle = "menton",    nom = "Menton",        n1 = 3, choix = { "Mouche", "Bouc", "Longue barbe" } },
    { cle = "barbe",     nom = "Barbe",         n1 = 1, choix = { "Pleine", "Collier" } },
    { cle = "favoris",   nom = "Favoris",       n1 = 2, choix = { "Longs", "Courts", "Côtelettes" } },
    { cle = "ombre",     nom = "Trois jours",   n1 = 1, choix = { "Complète" } },
}
local ZONES  = P.ZONES
local NB     = #ZONES
local PREFIXE, LG = P.PREFIXE, #P.PREFIXE
local MOTIF  = "^arkaia_pil1_(%d%d%d%d%d)_(%d%d%d%d%d)_(%w+)$"

-- Coupe-circuit, pose par le serveur et replique : `ark_pilosite 0` retire la
-- pilosite de l'ecran de tout le monde, sans toucher aux personnages.
if not ConVarExists("ark_pilosite") then
    CreateConVar("ark_pilosite", "1", FCVAR_REPLICATED, "Dessiner la pilosite du visage des personnages", 0, 1)
end

function P.EstCle(nom)
    return isstring(nom) and string.sub(nom, 1, LG) == PREFIXE
end

local function Cran(v, maxi, defaut)
    v = tonumber(v)
    if not v or v ~= v then return defaut end
    return math.Clamp(math.floor(v + 0.5), 0, maxi)
end

-- choix    : { moustache = 1, menton = 0, ... }       0 = rien
-- longueur : { moustache = 9, ... }                    0 a 9 (densite pour « ombre »)
-- teinte   : { r, g, b } en 0..255, ou nil = la couleur des sourcils
-- Reborne tout. Rend nil quand aucune zone n'est choisie.
function P.Encoder(d)
    if not istable(d) then return nil end
    local choix    = istable(d.choix) and d.choix or {}
    local longueur = istable(d.longueur) and d.longueur or {}
    local a, b, porte = "", "", false
    for i = 1, NB do
        local z = ZONES[i]
        local c = Cran(choix[z.cle], #z.choix, 0)
        if c > 0 then porte = true end
        a = a .. c
        -- une zone vide n'a pas de longueur : un meme visage = une seule cle
        b = b .. (c > 0 and Cran(longueur[z.cle], P.CRANS, P.CRANS) or 0)
    end
    if not porte then return nil end
    local teinte = "s"
    if istable(d.teinte) then
        teinte = string.format("%02x%02x%02x", Cran(d.teinte[1], 255, 0), Cran(d.teinte[2], 255, 0), Cran(d.teinte[3], 255, 0))
    end
    return "arkaia_pil1_" .. a .. "_" .. b .. "_" .. teinte
end

local function Lire(cle)
    local a, b, t = string.match(cle, MOTIF)
    if not a then return nil end
    local d, porte = { cle = cle, choix = {}, longueur = {} }, false
    for i = 1, NB do
        local z = ZONES[i]
        local c = tonumber(string.sub(a, i, i))
        if c > #z.choix then return nil end
        if c > 0 then porte = true end
        d.choix[z.cle] = c
        d.longueur[z.cle] = tonumber(string.sub(b, i, i))
    end
    if not porte then return nil end
    if t ~= "s" then
        local r, g, bl = string.match(t, "^(%x%x)(%x%x)(%x%x)$")
        if not r or #t ~= 6 then return nil end
        d.teinte = { tonumber(r, 16), tonumber(g, 16), tonumber(bl, 16) }
    end
    -- une seule ecriture par visage : celle que rend l'encodeur
    if P.Encoder(d) ~= cle then return nil end
    return d
end

-- Relue a chaque controle d'une tete : la table rendue est partagee, on ne la
-- modifie pas. Le cache est vide quand il grossit (un client ne choisit pas
-- les cles des autres, mais il en voit passer beaucoup en une soiree).
local lues, nbLues = {}, 0
function P.Decoder(cle)
    if not P.EstCle(cle) then return nil end
    local d = lues[cle]
    if d == nil then
        if nbLues >= 512 then lues, nbLues = {}, 0 end
        d = Lire(cle) or false
        lues[cle] = d
        nbLues = nbLues + 1
    end
    return d or nil
end

-- La pilosite d'une table de formes, ou nil.
function P.Trouver(flexes)
    if not istable(flexes) then return nil end
    for nom, poids in pairs(flexes) do
        if poids == 1 and P.EstCle(nom) then return P.Decoder(nom) end
    end
end

-- Ce que le serveur accepte d'un client : au plus une cle, bien formee.
function P.Valide(flexes)
    local n = 0
    for nom, poids in pairs(flexes) do
        if P.EstCle(nom) then
            n = n + 1
            if n > 1 or poids ~= 1 or not P.Decoder(nom) then return false end
        end
    end
    return true
end

-- Pose le choix dans la table des formes, a la place du precedent. d = nil : rien.
function P.Ecrire(flexes, d)
    local vieilles
    for nom in pairs(flexes) do
        if P.EstCle(nom) then
            vieilles = vieilles or {}
            vieilles[#vieilles + 1] = nom
        end
    end
    if vieilles then
        for _, nom in ipairs(vieilles) do flexes[nom] = nil end
    end
    local cle = P.Encoder(d)
    if cle then flexes[cle] = 1 end
end

if CLIENT then include("ark_pilosite/cl_pilosite.lua") end

