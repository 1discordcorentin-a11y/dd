-- oink.industries
-- lua source: addons/lp_inventaire/lua/lp_inventaire/sh_objets.lua
--[[-------------------------------------------------------------------------
    lp_inventaire : registre des objets (partagé)

    Un objet d'inventaire (case) :
      { o = "serflex", n = 3 }
      { o = "arme", c = "tfa_ins2_glock", n = 1, d = { serie = "LP-7F3K2A", clip = 12 } }

    Déclarer un objet (dans un autre addon, après le chargement de lp_inventaire) :
      LPInv.Objet("canette", {
          nom = "Canette", icone = "boite", pile = 10, illegal = false,
          modele = "models/props_junk/PopCan01a.mdl",
          swep = nil,                 -- SWEP correspondant : ranger ce SWEP = ranger l'objet, sortir = le redonner en main
          munition = nil,             -- quantité = munitions de ce SWEP (ex. serflex)
          max = nil,                  -- quantité maximale en main (munitions)
          description = "…",          -- affiché dans le sac
          utiliser = function(ply, objet) … return true (consommé 1) end,   -- serveur, optionnel
      })
    Les armes (o = "arme") n'ont pas besoin d'être déclarées : nom et modèle viennent du SWEP.
---------------------------------------------------------------------------]]
LPInv.Objets = LPInv.Objets or {}
LPInv.ParSwep = LPInv.ParSwep or {}     -- classe de SWEP → id d'objet

function LPInv.Objet(id, def)
    def.id = id
    def.pile = math.max(1, math.floor(def.pile or 1))
    LPInv.Objets[id] = def
    if def.swep then LPInv.ParSwep[def.swep] = id end
end

local cacheArmes = {}

---------------------------------------------------------------- entités rangées (v1.4) : { o = "entite", c = classe, n = 1, d = { t = copie, cmd = … } }
local cacheEntites, cacheNoms = {}, {}
function LPInv.NomEntite(c)
    if cacheNoms[c] then return cacheNoms[c] end
    local CE = LPInv.Config.Entites
    local nom = CE and CE.Noms and CE.Noms[c]      -- 1.7.3
    if not nom then for _, t in ipairs(DarkRPEntities or {}) do if t.ent == c then nom = t.name break end end end
    if not nom then local s = scripted_ents.Get(c) nom = s and s.PrintName end
    if not isstring(nom) or nom == "" then local l = list.Get("SpawnableEntities")[c] nom = l and l.PrintName end
    if c == "prop_physics" then nom = "Objet" end
    if not isstring(nom) or nom == "" then nom = c end
    if CLIENT and string.sub(nom, 1, 1) == "#" and language then nom = language.GetPhrase(string.sub(nom, 2)) end
    cacheNoms[c] = nom
    return nom
end

function LPInv.EntiteIllegale(c)
    for _, p in ipairs(LPInv.Config.Entites and LPInv.Config.Entites.IllegalesPrefixes or {}) do
        if string.sub(c, 1, #p) == p then return true end
    end
    return false
end

local function defEntite(c)
    if not isstring(c) then return nil end
    local d = cacheEntites[c]
    if d then return d end
    d = { id = "entite", nom = LPInv.NomEntite(c), icone = "boite", pile = 1, entite = true,
          illegal = LPInv.EntiteIllegale(c), description = "Objet rangé" }
    cacheEntites[c] = d
    return d
end

-- définition d'un objet (case) ; nil si inconnu
function LPInv.Def(objet)
    if not objet then return nil end
    if objet.o == "entite" then return defEntite(objet.c) end
    if objet.o ~= "arme" then
        -- objet d'un addon retiré ou pas encore chargé : gardé tel quel (aucune perte), mais inerte
        return LPInv.Objets[objet.o] or { id = objet.o, nom = "Objet indisponible", icone = "boite", pile = 999, inconnu = true }
    end
    local c = objet.c
    if not isstring(c) then return nil end
    local d = cacheArmes[c]
    if d then return d end
    local sw = weapons.Get(c)
    local nom = sw and sw.PrintName
    if not isstring(nom) or nom == "" then nom = c end
    if CLIENT and string.sub(nom, 1, 1) == "#" and language then nom = language.GetPhrase(string.sub(nom, 2)) end
    d = {
        id = "arme", nom = nom, icone = "cible", pile = 1, arme = true, swep = c,
        illegal = LPInv.Config.ArmesIllegales == true,
        modele = sw and isstring(sw.WorldModel) and sw.WorldModel ~= "" and sw.WorldModel or "models/weapons/w_pistol.mdl",
        description = "Arme à feu",
    }
    cacheArmes[c] = d
    return d
end

-- classe du SWEP correspondant à cet objet (nil : objet sans SWEP)
function LPInv.Swep(objet)
    if not objet then return nil end
    if objet.o == "arme" then return objet.c end
    local d = LPInv.Objets[objet.o]
    return d and d.swep or nil
end

---------------------------------------------------------------- objets de base
-- Serflex (lp_police) : en main = SWEP lp_serflex dont les « munitions » sont le nombre de serflex
LPInv.Objet("serflex", {
    nom = "Serflex", icone = "cable", pile = 9, illegal = false,
    modele = "models/libertyparis/police/lp_serflex.mdl",
    swep = "lp_serflex", munition = "lp_serflex", max = 9,
    description = "Attaches en plastique pour ligoter quelqu'un.",
})

