-- oink.industries
-- lua source: addons/sunseteasy_casino/lua/entities/sunseteasy_casino_verre.lua
-- Casino Sunset : ce qui est transparent (garde-corps, voiles des lustres), dessiné après le reste
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "sunseteasy_casino"
ENT.PrintName = "Casino (verre)"
ENT.Author = "Sunset EasyRP"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

if CLIENT then
    ENT.DrawTranslucent = function(self, flags)
        if not SunsetCasinoBati or not SunsetCasinoBati.Visible(self:Morceau()) then return end
        self:DrawModel(flags)
    end
    ENT.Draw = ENT.DrawTranslucent
end

