-- oink.industries
-- lua source: addons/ark_missions/lua/ark_missions/sh_mission_secteurs.lua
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
--  SECTEURS ET PASSAGES DE LA CARTE : par ou passer pour atteindre un lieu
--
--  La carte est faite de niveaux empiles, relies par des passages (zones de la
--  carte qui teleportent) : Konoha en haut, le pays neutre au milieu, Kiri en
--  bas, et des interieurs (grottes, souterrains) a part. Une balise de mission
--  posee sur un autre niveau pointait droit dessus, a travers le sol : le
--  joueur voyait une fleche vers un endroit « hors de la carte ».
--
--  Ici : dans quel secteur est un point, et quel passage prendre pour aller
--  d'un secteur a un autre (plus court chemin). La balise montre d'abord le
--  passage (« Frontière : pays neutre »), puis, une fois de l'autre cote, le
--  vrai lieu. Un repere pose DANS une grotte est donc atteint par son entree,
--  sans rien poser de plus.
--
--  Les passages ont ete releves dans la table des entites de la carte
--  (trigger_multiple -> logic_case arkaia_tpcase_N -> point_teleport
--  arkaia_tp_pt_N). Elle contient aussi des dizaines de faux declencheurs
--  minuscules semes pour brouiller la carte : ils ne sont pas repris.
-- ============================================================================

ARK_MISSIONS = ARK_MISSIONS or {}
local SEC = ARK_MISSIONS.Secteurs or {}
ARK_MISSIONS.Secteurs = SEC

-- ── La carte arkaia_v1_1 ────────────────────────────────────────────────────
--  Grands niveaux par la hauteur ; interieurs par leur point d'arrivee (le plus
--  proche l'emporte, ils sont tous dans la bande de hauteur intermediaire).
SEC.CARTES = SEC.CARTES or {}
SEC.CARTES["arkaia_v1_1"] = {
    niveaux = {
        { id = "konoha", nom = "Konoha",      ou = "à Konoha",        zmin = 9000 },
        { id = "kiri",   nom = "Kiri",        ou = "à Kiri",          zmax = -9000 },
        { id = "neutre", nom = "pays neutre", ou = "au pays neutre",  zmax = 1800 },
    },
    interieurs = {
        { id = "int_kiri_a",   nom = "souterrain", ou = "dans un souterrain", interieur = true, ancre = Vector(11584, 495, 5613) },
        { id = "int_kiri_b",   nom = "souterrain", ou = "dans un souterrain", interieur = true, ancre = Vector(-7922, 3723, 2695) },
        { id = "int_neutre_a", nom = "souterrain", ou = "dans un souterrain", interieur = true, ancre = Vector(2344, -4580, 8400) },   -- salle de la grotte du serpent (gs1)
        { id = "int_neutre_b", nom = "souterrain", ou = "dans un souterrain", interieur = true, ancre = Vector(-1497, 13445, 7398) },
        { id = "int_konoha_a", nom = "souterrain", ou = "dans un souterrain", interieur = true, ancre = Vector(-1026, 8204, 4760) },
        { id = "int_konoha_b", nom = "souterrain", ou = "dans un souterrain", interieur = true, ancre = Vector(9853, 7359, 2573) },
    },
    -- de -> vers : centre de la zone d'entree (la ou le joueur doit marcher)
    passages = {
        { de = "konoha", vers = "neutre", entree = Vector(-13196, -13570, 11612), frontiere = true },
        { de = "neutre", vers = "konoha", entree = Vector(-13635, 14172, -1617),  frontiere = true },
        { de = "kiri",   vers = "neutre", entree = Vector(-12781, -1797, -13510), frontiere = true },
        { de = "neutre", vers = "kiri",   entree = Vector(15130, -14324, 25),     frontiere = true },

        { de = "kiri",         vers = "int_kiri_a",   entree = Vector(4251, 1370, -14456) },
        { de = "int_kiri_a",   vers = "kiri",         entree = Vector(11696, 480, 5802) },
        { de = "kiri",         vers = "int_kiri_b",   entree = Vector(12983, 9302, -14544) },
        { de = "int_kiri_b",   vers = "kiri",         entree = Vector(-7772, 3548, 2846) },
        { de = "neutre",       vers = "int_neutre_a", entree = Vector(-205, -15665, -946) },   -- juste apres l'ouverture de la bouche (gs2)
        { de = "int_neutre_a", vers = "neutre",       entree = Vector(2700, -6412, 8427) },   -- bout du couloir de sortie (gs1)
        { de = "neutre",       vers = "int_neutre_b", entree = Vector(5592, 6960, -4480) },   -- bouche de la grotte (mg2)
        { de = "int_neutre_b", vers = "neutre",       entree = Vector(-1450, 13600, 7450) },   -- depart du passage vers le jour (mg2)
        { de = "konoha",       vers = "int_konoha_a", entree = Vector(5024, 3547, 10842) },
        { de = "int_konoha_a", vers = "konoha",       entree = Vector(-990, 7942, 4834) },
        { de = "konoha",       vers = "int_konoha_b", entree = Vector(768, 2738, 10815) },
        { de = "int_konoha_b", vers = "konoha",       entree = Vector(9720, 7467, 2615) },
    },
}
-- rp_arkaia_v2 (14/11/2026) : memes secteurs, mais Kiri a ete refait plus haut (spawn
-- -9505, terrain jusqu'a -8584) : sa limite passe au haut de son volume (-5100 : ciel de
-- Kiri releve a -5152 le 13/12 ; le sol le plus bas du pays neutre est a -5092).
if not SEC.CARTES["rp_arkaia_v2"] then
    local v2 = table.Copy(SEC.CARTES["arkaia_v1_1"])
    for _, n in ipairs(v2.niveaux) do
        if n.id == "kiri" then n.zmax = -5100 end
    end
    -- 18/11/2026 : le souterrain int_kiri_a (ancien repaire Hozuki) est retire de la
    -- carte : ni secteur, ni passage vers lui.
    local function SansAncienHozuki(liste)
        local garde = {}
        for _, x in ipairs(liste) do
            if x.id ~= "int_kiri_a" and x.de ~= "int_kiri_a" and x.vers ~= "int_kiri_a" then
                garde[#garde + 1] = x
            end
        end
        return garde
    end
    v2.interieurs = SansAncienHozuki(v2.interieurs)
    v2.passages = SansAncienHozuki(v2.passages)
    SEC.CARTES["rp_arkaia_v2"] = v2
end
-- resserrement (lot pc3, repère ark_resserrement_v1) : ciel du neutre à 2 700 (le neutre va jusqu'à 2 784,
-- sous le plus bas des intérieurs montés), souterrain int_konoha_b (Yamanaka) monté de 1 000
ARK_RESSERRE = ARK_RESSERRE or { rappels = {} }
ARK_RESSERRE.rappels.mission_secteurs = function()
    local v2 = SEC.CARTES["rp_arkaia_v2"]
    if not v2 then return end
    for _, n in ipairs(v2.niveaux) do if n.id == "neutre" then n.zmax = 2784 end end
    for _, i in ipairs(v2.interieurs) do if i.id == "int_konoha_b" then i.ancre = Vector(9853, 7359, 3573) end end
    for _, p in ipairs(v2.passages) do if p.de == "int_konoha_b" then p.entree = Vector(9720, 7467, 3615) end end
end
if ARK_RESSERRE._fait then ARK_RESSERRE.rappels.mission_secteurs() end
-- salle du démon à queue (lots de map sd1 puis sd2, 14/12) : intérieur à part, SANS passage. Depuis sd2, plus de
-- téléporteur : seul le staff y amène les joueurs (menu staff). Le secteur reste pour que la salle ne tombe pas dans
-- le souterrain le plus proche (int_konoha_b), qui ferait montrer à la balise une sortie inaccessible ; sans
-- passage, SEC.Prochain ne trouve aucun chemin et la balise ne guide pas hors de la salle.
do
    local v2 = SEC.CARTES["rp_arkaia_v2"]
    local deja = false
    for _, i in ipairs(v2.interieurs) do if i.id == "int_neutre_c" then deja = true end end
    if not deja then
        v2.interieurs[#v2.interieurs + 1] = { id = "int_neutre_c", nom = "salle du sceau", ou = "dans la salle du sceau",
            interieur = true, ancre = Vector(11328, 4160, 6920) }
    end
end

-- Grotte serpent refaite sous Kiri (repère ark_grotte_mue_1 de la map, 28/12). Le client ne voit pas le repère : le serveur
-- le dit par une variable globale. Sans la boîte, la grotte tombe dans le niveau de Kiri et la balise guiderait vers Kiri.
local MUE_MIN, MUE_MAX = Vector(-1732, 2846, -15376), Vector(3780, 9428, -12352)
local mueLa = false
if SERVER then
    hook.Add("InitPostEntity", "ARK_Secteurs_GrotteMue", function()
        SetGlobalBool("ark_grotte_mue_1", #ents.FindByName("ark_grotte_mue_1") > 0)
    end)
end
local function Mue(c)
    if mueLa then return true end
    if not GetGlobalBool("ark_grotte_mue_1", false) then return false end
    for _, i in ipairs(c.interieurs) do if i.id == "int_neutre_a" then i.ancre = Vector(1024, 3452, -14152) end end
    for _, p in ipairs(c.passages) do if p.de == "int_neutre_a" then p.entree = Vector(1024, 3236, -14054) end end
    mueLa = true
    return true
end

local function Carte()
    local c = SEC.CARTES[game.GetMap()]
    if c then Mue(c) end
    return c
end

--- Le secteur d'une position : identifiant, nom lisible. nil si la carte n'a
--- pas de secteurs declares (tout est alors au meme niveau).
function SEC.De(pos)
    local c = Carte()
    if not c or not isvector(pos) then return nil end
    if mueLa and pos:WithinAABox(MUE_MIN, MUE_MAX) then return "int_neutre_a", "souterrain" end
    for _, n in ipairs(c.niveaux) do
        if (not n.zmin or pos.z >= n.zmin) and (not n.zmax or pos.z <= n.zmax) then
            return n.id, n.nom
        end
    end
    local best, bd
    for _, i in ipairs(c.interieurs) do
        local d = pos:DistToSqr(i.ancre)
        if not bd or d < bd then best, bd = i, d end
    end
    if best then return best.id, best.nom end
    return nil
end

local function Secteur(id)
    local c = Carte()
    if not c or not id then return nil end
    for _, n in ipairs(c.niveaux) do if n.id == id then return n end end
    for _, i in ipairs(c.interieurs) do if i.id == id then return i end end
    return nil
end

--- Nom lisible d'un secteur (« pays neutre », « souterrain »).
function SEC.Nom(id)
    local s = Secteur(id)
    return s and s.nom or nil
end

--- Ou se trouve un lieu, dit en clair (« au pays neutre », « dans un souterrain »).
function SEC.Ou(id)
    local s = Secteur(id)
    return s and (s.ou or s.nom) or nil
end

--- Ce qu'affiche la balise pour un passage : « Frontière : pays neutre »,
--- « Entrée du souterrain », « Sortie du souterrain ».
function SEC.Libelle(p)
    if not p then return nil end
    local de, vers = Secteur(p.de), Secteur(p.vers)
    if vers and vers.interieur then return "Entrée du " .. vers.nom end
    if de and de.interieur then return "Sortie du " .. de.nom end
    return "Frontière : " .. ((vers and vers.nom) or "l'autre côté")
end

--- Le premier passage a prendre pour aller de `depuis` a `vers` (plus court
--- chemin en nombre de passages), ou nil s'ils sont dans le meme secteur (ou
--- si aucun chemin n'existe). Rend aussi le secteur d'arrivee final.
function SEC.Prochain(depuis, vers)
    local c = Carte()
    if not c then return nil end
    local a, b = SEC.De(depuis), SEC.De(vers)
    if not a or not b or a == b then return nil end

    -- parcours en largeur : les secteurs sont une dizaine, les passages une vingtaine
    local file, tete = { a }, 1
    local venu = { [a] = false }
    while tete <= #file do
        local s = file[tete]
        tete = tete + 1
        if s == b then break end
        for _, p in ipairs(c.passages) do
            if p.de == s and venu[p.vers] == nil then
                venu[p.vers] = p
                file[#file + 1] = p.vers
            end
        end
    end
    if venu[b] == nil then return nil end

    -- on remonte jusqu'au premier passage pris depuis `a`
    local p = venu[b]
    while p and p.de ~= a do p = venu[p.de] end
    return p, b
end

