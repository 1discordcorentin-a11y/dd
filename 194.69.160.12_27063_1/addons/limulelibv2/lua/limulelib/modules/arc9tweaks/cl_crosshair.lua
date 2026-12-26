-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/modules/arc9tweaks/cl_crosshair.lua
--[[ Applicateur : masquage du reticule de hanche ARC9.

     CLIENT uniquement, et ce n'est pas un choix : SWEP:ShouldDrawCrosshair et
     SWEP:DoDrawCrosshair s'executent chez le joueur. Rien de tout cela ne peut
     etre force depuis le serveur — c'est architectural, pas une limite d'ARC9.
     Ce qu'on obtient ici, c'est un reglage PILOTE par le serveur (la config est
     repliquee) et applique par du code client que le serveur distribue.

     On pose la stat `Crosshair` a false plutot que de toucher arc9_cross_enable :
     cette convar appartient au joueur, il la remet a 1 en une commande. La stat
     demande d'injecter du Lua pour etre defaite. Ca n'arrete pas quelqu'un de
     determine, ca arrete tout le monde d'autre.

     Deux conditions pour que ca tienne :
       - le serveur doit garder arc9_crosshair_force a 0, sinon il rallume tout
         (c'est un `or` dans ShouldDrawCrosshair) ;
       - la visee est traitee separement (self:GetSight().CrosshairInSights), donc
         lunettes et points rouges ne sont PAS affectes. Seul le tir a la hanche
         perd son reticule. ]]

if not CLIENT or not LimuleLib then return end

LimuleLib.ARC9Tweaks = LimuleLib.ARC9Tweaks or {}
local M = LimuleLib.ARC9Tweaks

-- Valeur d'origine par classe, pour pouvoir revenir en arriere si l'admin
-- decoche l'option sans redemarrer.
local original = {}

local function isARC9(swep)
    return swep.ARC9 == true or swep.Base == "arc9_base"
        or (swep.ClassName and weapons.IsBasedOn(swep.ClassName, "arc9_base"))
end

function M.ApplyCrosshair(hide)
    if not _G.ARC9 then return 0 end

    local n = 0

    for _, swep in ipairs(weapons.GetList()) do
        if isARC9(swep) then
            local class = swep.ClassName

            if hide then
                if original[class] == nil then original[class] = swep.Crosshair end
                swep.Crosshair = false
            elseif original[class] ~= nil then
                swep.Crosshair = original[class]
                original[class] = nil
            end

            n = n + 1
        end
    end

    return n
end

