-- oink.industries
-- lua source: addons/lbdh_biere_cigarettes/lua/autorun/lbdh_biere_cigarettes.lua
--[[---------------------------------------------------------------------------
    LBDH · Bière et cigarettes
    ---------------------------------------------------------------------------
    Bières (Münchener Hofbräu, Pschorr-Bräu, Pabst, Schlitz) et paquets de
    cigarettes (Juno, Lucky Strike blanc et vert), repris des addons
    « Heineken Beer SWEP » (c4sual) et « TPS Smoke System » (Dark Cocaine).
    Retirés : joints, blunts, pipe, bong, cendrier, catégorie F4 des drogues,
    effets de drogue, resource.AddWorkshop du pack d'origine. Aucun dégât :
    l'ivresse et la fumée ne sont qu'un léger effet à l'écran.

    Contenu (modèles, textures, sons) dans le pack Military Stuff 1. Une
    variante = une classe d'arme ; le modèle est commun et l'étiquette, la
    capsule, le paquet et le briquet sont posés par SetSubMaterial.
-----------------------------------------------------------------------------]]

LBDH_BC = LBDH_BC or {}
local BC = LBDH_BC

BC.CigarettesParPaquet = 20

BC.Bieres = {
    hofbrau = { nom = "Münchener Hofbräu", etiquette = "lbdh/biere/etiquette_hofbrau", capsule = "lbdh/biere/capsule_hofbrau" },
    pschorr = { nom = "Pschorr-Bräu",      etiquette = "lbdh/biere/etiquette_pschorr", capsule = "lbdh/biere/capsule_pschorr" },
    pabst   = { nom = "Pabst Blue Ribbon", etiquette = "lbdh/biere/etiquette_pabst",   capsule = "lbdh/biere/capsule_pabst" },
    schlitz = { nom = "Schlitz",           etiquette = "lbdh/biere/etiquette_schlitz", capsule = "lbdh/biere/capsule_schlitz" },
}

BC.Paquets = {
    juno        = { nom = "Juno",                paquet = "lbdh/cigarettes/paquet_juno",        briquet = "lbdh/cigarettes/briquet_nickel" },
    lucky_blanc = { nom = "Lucky Strike",        paquet = "lbdh/cigarettes/paquet_lucky_blanc", briquet = "lbdh/cigarettes/briquet_craquele" },
    lucky_vert  = { nom = "Lucky Strike (vert)", paquet = "lbdh/cigarettes/paquet_lucky_vert",  briquet = "lbdh/cigarettes/briquet_craquele" },
}

-- Variante selon le camp (18/12, gains de la Valise du permissionnaire) : champ `side`
-- du métier DarkRP (« ALL » = Axe), sinon modèle allemand ; tout le reste boit et
-- fume américain.
BC.BieresParCamp = { ALL = { "hofbrau", "pschorr" }, autre = { "pabst", "schlitz" } }
BC.PaquetParCamp = { ALL = "juno", autre = "lucky_blanc" }

function BC.EstAxe(ply)
    if not IsValid(ply) then return false end
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    if job and (job.side == "ALL" or job.side == "US") then return job.side == "ALL" end
    local mdl = string.lower(ply:GetModel() or "")
    return string.find(mdl, "/wss/", 1, true) ~= nil or string.find(mdl, "^models/ad/") ~= nil
end

-- Classe d'arme d'une bière (au hasard dans le camp) et du paquet du joueur.
function BC.ClasseBiere(ply)
    local liste = BC.BieresParCamp[BC.EstAxe(ply) and "ALL" or "autre"]
    return "lbdh_biere_" .. liste[math.random(#liste)]
end

function BC.ClasseCigarettes(ply)
    return "lbdh_cigarettes_" .. BC.PaquetParCamp[BC.EstAxe(ply) and "ALL" or "autre"]
end

-- Le joueur a-t-il déjà une bière en main (n'importe laquelle) ?
function BC.ABiere(ply)
    if not IsValid(ply) then return false end
    for id in pairs(BC.Bieres) do
        if ply:HasWeapon("lbdh_biere_" .. id) then return true end
    end
    return false
end

-- Index d'un sous-matériau d'après la fin de son chemin (« sticker », « cap »,
-- « cigbox »…), mis en cache par modèle. nil tant que le modèle n'est pas chargé.
local index = {}
function BC.IndexMateriau(ent, nom)
    local mdl = ent:GetModel()
    if not mdl then return end
    local parNom = index[mdl]
    if not parNom then
        parNom = {}
        for i, m in ipairs(ent:GetMaterials() or {}) do
            parNom[string.lower(string.match(m, "([^/\\]+)$") or m)] = i - 1
        end
        if next(parNom) == nil then return end
        index[mdl] = parNom
    end
    return parNom[nom]
end

game.AddParticles("particles/lbdh_briquet.pcf")
PrecacheParticleSystem("lighter_flame")

if SERVER then
    AddCSLuaFile("lbdh_biere_cigarettes/cl_effets.lua")
    AddCSLuaFile("lbdh_biere_cigarettes/cl_geste_bras.lua")
    AddCSLuaFile("lbdh_biere_cigarettes/cl_anims.lua")
    AddCSLuaFile("lbdh_biere_cigarettes/cl_accessoires.lua")
else
    include("lbdh_biere_cigarettes/cl_effets.lua")
    include("lbdh_biere_cigarettes/cl_geste_bras.lua")
    include("lbdh_biere_cigarettes/cl_anims.lua")
    include("lbdh_biere_cigarettes/cl_accessoires.lua")
end

