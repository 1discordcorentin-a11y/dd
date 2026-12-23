-- oink.industries
-- lua source: addons/realistic_fastfood/lua/entities/rfs_plank/cl_init.lua
/*
    Addon id: f837e53b-2de7-43c1-b931-9d2ce02bcf47
    Version: v2.0.2 (stable)
*/

include("shared.lua")

--[[ All action of buttons ]]
local buttons = {
    ["place"] = {
        ["func"] = function(ent, args)
            net.Start("RFS:Cooking")
                net.WriteUInt(2, 5)
                net.WriteEntity(ent)
                net.WriteString(args[1])
            net.SendToServer()
        end,
    },
    ["remove"] = {
        ["func"] = function(ent, args)
            net.Start("RFS:Cooking")
                net.WriteUInt(4, 5)
                net.WriteEntity(ent)
            net.SendToServer()
        end,
    },
}

--[[ Init all variable of the terminal ]]
function ENT:Initialize()
    self.RFSInfo = self.RFSInfo or {
        ["use3D2D"] = true,
    }
end

function ENT:Draw()
    self:DrawModel()

    if not IsValid(RFS.LocalPlayer) then return end

    local distance = RFS.LocalPlayer:GetPos():DistToSqr(self:GetPos())
    if distance > 250000 then
        return 
    end

    if halo.RenderedEntity() == self then return end

    local pos = self:GetPos() + self:GetUp() * 1.8 + self:GetRight() * -8.5 + self:GetForward()*7
	local ang = self:GetAngles()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fc8734d7d6358c223e895cd3b6b9e3a5035b158bef12a0f5b23fec85d0b77ce8
	
	ang:RotateAroundAxis(ang:Forward(), 0)
	ang:RotateAroundAxis(ang:Right(), 0)
	ang:RotateAroundAxis(ang:Up(), 180)

    self.LerpAlpha = self.LerpAlpha or 120
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761
    
    RFS.Start3D2D(pos, ang, 0.05)
        local canPlace = (self:GetBodygroup(2) == 4)
        if canPlace then 
            local entSkin = self:GetSkin()
            
            local checkMouse = RFS.CheckMouse(self, 0, pos, ang, 270, -280, 40, 40, 0.05, buttons["remove"]["func"])
            
            self.lerpRotated = self.lerpRotated or 0
            self.lerpRotated = Lerp(FrameTime()*5, self.lerpRotated, (checkMouse and -10 or 0))

            surface.SetMaterial(RFS.Materials["trash"])
            surface.SetDrawColor(RFS.Colors["white"])
            surface.DrawTexturedRectRotated(300, -260, 40, 40, self.lerpRotated)
            
            local checkMouse = RFS.CheckMouse(self, 0, pos, ang, 45, -100, 200, 40, 0.05, buttons["place"]["func"], {(entSkin == 1 and "cuttedOnion" or "cuttedTomato"), (entSkin == 1 and "models/realistic_food_system/burger_onion.mdl" or "models/realistic_food_system/burger_tomato.mdl")})
            self.LerpAlpha = Lerp(FrameTime()*5, self.LerpAlpha, (checkMouse and 80 or 120))

            draw.RoundedBox(8, 45, -100, 200, 40, ColorAlpha(RFS.Colors["black18100"], self.LerpAlpha))
            draw.DrawText(RFS.GetSentence("move"), "RFS:Font:3D2D:02", 145, -90, RFS.Colors["white"], TEXT_ALIGN_CENTER) 
        end
    RFS.End3D2D()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c9a805924a46ae1154afa8b19c76d81231fb7cef48d56d7343db2b5d651cf863
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c9a805924a46ae1154afa8b19c76d81231fb7cef48d56d7343db2b5d651cf863
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

