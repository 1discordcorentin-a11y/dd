-- oink.industries
-- lua source: addons/perfect-hands-3.0.5/lua/mvp/packages/perfecthands/animations/sh_animations.lua
local P = mvp.package.Get()

P.animations = P.animations or {}
P.animations.list = {}
P.animations.listSeq = {}
P.animations.categories = {}

function P.animations.GetAll()
    return P.animations.list
end

function P.animations.Get(id)
    return P.animations.list[id]
end

-- category (optionnel) : l'animation est rangee dans ce sous-menu de la roue
function P.animations.Add(id, data, category)
    P.animations.list[id] = data
    P.animations.listSeq[#P.animations.listSeq + 1] = id
    P.animations.categories[id] = category
end

function P.animations.GetCategory(id)
    return P.animations.categories[id]
end

-- LBDH : os a decaler en hauteur pour les gestes au sol (["Animation.ZOffset"]).
-- L'os 0 n'est pas toujours le bassin : sur les modeles CoD WWII (models/combat/...), l'os 0 est
-- une racine de tete (male_06_head) ; le decaler descendait la tete au lieu du corps.
function P.animations.OsBassin(ply)
    return ply:LookupBone("ValveBiped.Bip01_Pelvis") or 0
end

-- Camp d'un joueur : "US", "ALL" ou nil (staff, civils...), lu sur le champ side du job DarkRP.
function P.animations.GetSide(ply)
    if (not IsValid(ply)) then
        return nil
    end

    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    local side = job and job.side

    return isstring(side) and string.upper(side) or nil
end

-- Un geste marque ["Animation.Side"] n'est propose qu'aux joueurs de ce camp.
function P.animations.IsAllowedForSide(ply, id)
    local data = P.animations.Get(id)
    local side = data and data["Animation.Side"]

    if (not side) then
        return true
    end

    return P.animations.GetSide(ply) == side
end

mvp.loader.LoadFile("packages/" .. P:GetCWD() .. "/sh_animations_list.lua")
mvp.loader.LoadFile("packages/" .. P:GetCWD() .. "/sh_animations_ww2.lua")
