-- oink.industries
-- lua source: addons/ark_core/lua/autorun/sh_ark_resserrement.lua
-- ═══════════════════════════════════════════════════════════════
-- ARKAIA — RESSERREMENT DE LA BANDE NEUTRE → KONOHA (lot pc3, palier 2)
--
-- Le lot pc3 de rp_arkaia_v2 monte le ciel du pays neutre à 2 700 et, pour lui faire
-- de la place, monte des pièces closes de la bande (+3 000 ou +1 000 en z). Tout ce qui
-- garde une coordonnée de ces pièces doit suivre, mais SEULEMENT sur la nouvelle map :
-- le code part sur main avant la map, et le serveur peut redémarrer entre les deux.
--
-- Le lot pose une entité repère, info_target « ark_resserrement_v1 ». Le serveur la voit
-- passer au chargement de la map (EntityKeyValue), puis l'annonce aux clients par un
-- GlobalBool. Sans elle : rien ne change, nulle part.
--
-- Chaque système inscrit son ajustement dans ARK_RESSERRE.rappels[<nom>] = function() end ;
-- les rappels tournent UNE fois, quand le repère est connu (serveur : InitPostEntity ;
-- client : dès que le GlobalBool arrive). Un fichier qui se charge avant celui-ci crée la
-- table de la même façon (ARK_RESSERRE = ARK_RESSERRE or { rappels = {} }).
--
-- MOUVEMENTS : les boîtes des pièces AVANT le lot (inventaire de la bande, + 64 u, bas
-- borné à 1 671 : en dessous c'est le ciel du neutre de pc2, 1 650..1 670) et leur dz.
-- À n'utiliser que pour une coordonnée relevée AVANT la bascule : certaines pièces
-- montent de moins que leur hauteur, leur nouvelle place recouvre l'ancienne boîte.
-- ═══════════════════════════════════════════════════════════════

if SERVER then AddCSLuaFile() end

ARK_RESSERRE = ARK_RESSERRE or { rappels = {} }
local R = ARK_RESSERRE
R.rappels = R.rappels or {}
R.REPERE = "ark_resserrement_v1"
R.CARTE = "rp_arkaia_v2"

-- bornes de hauteur du pays neutre (ciel 1 650 avant, 2 700 après ; Hozuki exclu à part)
R.NEUTRE_AVANT, R.NEUTRE_APRES = 1680, 2730

R.MOUVEMENTS = {
    { nom = "salle de la skybox 3D",    min = Vector(-15864, -15864, 1671), max = Vector(-9712, -8136, 5964), dz = 3000 },
    { nom = "labo bas de l'orphelinat", min = Vector(-400, -10146, 1671),   max = Vector(1024, -9154, 2296),  dz = 3000 },
    { nom = "case de TP du labo bas",   min = Vector(-232, -9777, 1742),    max = Vector(-80, -9640, 1906),   dz = 3000 },
    { nom = "prison de Konoha",         min = Vector(-8182, 10268, 1681),   max = Vector(-4996, 14971, 3125), dz = 3000 },
    { nom = "QG2 de Konoha",            min = Vector(-1408, -5600, 2072),   max = Vector(464, -2880, 6216),   dz = 1000 },
    { nom = "case de TP 961",           min = Vector(-370, -5260, 3288),    max = Vector(-142, -5108, 3544),  dz = 1000 },
    { nom = "QG2 de Kiri",              min = Vector(-6832, -1392, 2092),   max = Vector(-3952, 1184, 4860),  dz = 1000 },
    { nom = "case de TP 963",           min = Vector(-6700, 668, 2684),     max = Vector(-6548, 868, 2940),   dz = 1000 },
    { nom = "zone staff",               min = Vector(-837, -1024, 2304),    max = Vector(3259, 3072, 3456),   dz = 1000 },
    { nom = "garde de la map",          min = Vector(-3717, -2118, 3880),   max = Vector(379, 4504, 5000),    dz = 1000 },
    { nom = "Yamanaka",                 min = Vector(9615, 6469, 2452),     max = Vector(11663, 8317, 3322),  dz = 1000 },
    { nom = "annexe Yamanaka",          min = Vector(10871, 7117, 2746),    max = Vector(11015, 7261, 2953),  dz = 1000 },
}

--- dz de l'ANCIENNE pièce qui contient (x, y, z), 0 sinon. Coordonnées d'avant la bascule seulement.
function R.Dz(x, y, z)
    for _, m in ipairs(R.MOUVEMENTS) do
        local a, b = m.min, m.max
        if x >= a.x and x <= b.x and y >= a.y and y <= b.y and z >= a.z and z <= b.z then
            return m.dz, m.nom
        end
    end
    return 0
end

function R.Actif()
    if SERVER then return R._repere == true end
    return R._repere == true or GetGlobalBool(R.REPERE, false)
end

local function Activer()
    if R._fait then return end
    R._fait = true
    for nom, fn in pairs(R.rappels) do
        local ok, err = pcall(fn)
        if not ok then ErrorNoHalt("[ark_resserrement] rappel " .. tostring(nom) .. " : " .. tostring(err) .. "\n") end
    end
    print("[ark_resserrement] repère présent : " .. table.Count(R.rappels) .. " ajustements appliqués")
end

if SERVER then
    hook.Add("EntityKeyValue", "ark_resserrement_repere", function(ent, k, v)
        if v == R.REPERE and k == "targetname" and game.GetMap() == R.CARTE then R._repere = true end
    end)
    hook.Add("InitPostEntity", "ark_resserrement_repere", function()
        if not R._repere and game.GetMap() == R.CARTE and #ents.FindByName(R.REPERE) > 0 then R._repere = true end
        SetGlobalBool(R.REPERE, R._repere == true)
        if R._repere then Activer() end
    end)
else
    local function Verifier()
        if R._fait then timer.Remove("ark_resserrement_repere") return end
        if game.GetMap() == R.CARTE and GetGlobalBool(R.REPERE, false) then
            R._repere = true
            Activer()
            timer.Remove("ark_resserrement_repere")
        end
    end
    hook.Add("InitPostEntity", "ark_resserrement_repere", Verifier)
    -- le GlobalBool peut arriver après InitPostEntity : on regarde encore 2 minutes
    timer.Create("ark_resserrement_repere", 2, 60, Verifier)
end

