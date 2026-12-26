-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/modules/arc9tweaks/sh_overheat.lua
--[[ Applicateur : surchauffe des armes ARC9.

     Ne decide rien tout seul — il est pilote par sh_config.lua, qui expose les
     valeurs dans le menu. Ce fichier ne contient que la mecanique et les defauts.

     `Overheat` est une stat lue par GetProcessedValue, donc l'ecrire sur la table
     stockee suffit : pas besoin de toucher aux addons Workshop, qui seraient de
     toute facon ecrases a la prochaine mise a jour.

     La propagation aux armes deja en main est dans sh_apply.lua : elle est
     commune a tous les applicateurs du module. ]]

if not LimuleLib then return end

LimuleLib.ARC9Tweaks = LimuleLib.ARC9Tweaks or {}
local M = LimuleLib.ARC9Tweaks

M.Touched = M.Touched or {}

local DEFAULT_DELAY = 1
local DEFAULT_LOCKOUT = true

--[[ Repli d'animation.

     sh_jamming.lua ne pose SetJammed(true) QUE si l'arme possede une animation
     "fix" — et aucune arme Day of Infamy n'en a, puisqu'elles n'ont jamais ete
     prevues pour surchauffer. Sans ce repli, la surchauffe bloque bien le tir
     mais sans le moindre retour visuel, juste un clic a vide.

     On fait donc pointer "fix" sur le rechargement, qui existe partout. Les
     variantes sont mappees aussi parce que TranslateAnimation ajoute ses propres
     suffixes (_bipod, _empty) : sans elles, une surchauffe bipied deploye
     jouerait l'animation debout. ]]
local FIX_FALLBACK = {
    ["fix"]             = "reload",
    ["fix_bipod"]       = "reload_bipod",
    ["fix_empty"]       = "reload_empty",
    ["fix_bipod_empty"] = "reload_bipod_empty",
}

-- Les valeurs par defaut vivent dans sh_config.lua, avec le schema : ce fichier
-- n'est plus que la mecanique. (Et loadCode charge les fichiers du module par
-- ordre alphabetique, donc sh_config passe avant celui-ci — il ne pourrait de
-- toute facon pas lire une table declaree ici.)

-- Classes sur lesquelles on a pose la surchauffe au dernier passage, pour pouvoir
-- la retirer proprement si l'admin supprime une entree du menu.
local applied = {}

--[[ Applique la liste d'entrees { class, capacity, dissipation } aux tables
     d'armes. Tourne sur les DEUX realms : le serveur accumule la chaleur, le
     client en a besoin pour afficher la jauge (il lit HeatCapacity de son cote). ]]
function M.ApplyOverheat(entries)
    if not _G.ARC9 then return 0 end

    local wanted = {}

    for _, e in ipairs(entries or {}) do
        local class = e.class
        local swep = class and class ~= "" and weapons.GetStored(class)

        if swep then
            wanted[class] = true
            M.MarkTouched(class)

            swep.Overheat = true
            swep.HeatCapacity = math.max(1, e.capacity or 100)
            swep.HeatPerShot = 1
            swep.HeatDissipation = math.max(1, e.dissipation or 10)
            swep.HeatDelayTime = DEFAULT_DELAY
            swep.HeatLockout = DEFAULT_LOCKOUT

            local anims = swep.Animations
            if anims then
                for fixName, srcName in pairs(FIX_FALLBACK) do
                    if not anims[fixName] and anims[srcName] then
                        anims[fixName] = anims[srcName]
                    end
                end
            end
        end
    end

    -- Retrait des classes qu'on avait touchees et qui ne sont plus listees.
    for class in pairs(applied) do
        if not wanted[class] then
            local swep = weapons.GetStored(class)
            if swep then swep.Overheat = false end
        end
    end

    applied = wanted
    return table.Count(wanted)
end

