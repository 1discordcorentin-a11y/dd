-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/modules/arc9tweaks/sh_apply.lua
--[[ Repropagation aux armes deja en main.

     Partage par tous les applicateurs du module : GMod COPIE la table de l'arme
     au spawn, donc changer une valeur sur la table stockee ne touche pas les
     armes deja sorties. Sans ce passage, la config se sauvegarde correctement et
     le jeu ne bouge pas tant que le joueur n'a pas rechange d'arme — penible a
     diagnostiquer, on croit que la sauvegarde a rate.

     On garde la liste des classes touchees SANS jamais la vider : une classe
     qu'on retire du menu doit encore etre repropagee une derniere fois, sinon
     l'arme en main garde l'ancien reglage. ]]

if not LimuleLib then return end

LimuleLib.ARC9Tweaks = LimuleLib.ARC9Tweaks or {}
local M = LimuleLib.ARC9Tweaks

M.Touched = M.Touched or {}

function M.MarkTouched(class)
    if class and class ~= "" then M.Touched[class] = true end
end

-- Serveur uniquement, et seulement quand la partie tourne : au chargement
-- initial personne n'a encore d'arme.
function M.ReapplyToPlayers()
    if not SERVER then return end

    for _, ply in ipairs(player.GetAll()) do
        for _, wep in ipairs(ply:GetWeapons()) do
            local class = wep:GetClass()

            if M.Touched[class] then
                local clip = wep:Clip1()
                ply:StripWeapon(class)

                local given = ply:Give(class)
                if IsValid(given) then
                    -- Le cache de stats d'ARC9 garde l'ancienne valeur sinon.
                    if given.DoInvalidateCache then given:DoInvalidateCache() end
                    if clip and clip >= 0 then given:SetClip1(clip) end
                end
            end
        end
    end
end

