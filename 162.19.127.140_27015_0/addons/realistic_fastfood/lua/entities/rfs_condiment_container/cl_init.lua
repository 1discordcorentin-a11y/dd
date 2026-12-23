-- oink.industries
-- lua source: addons/realistic_fastfood/lua/entities/rfs_condiment_container/cl_init.lua
/*
    Addon id: f837e53b-2de7-43c1-b931-9d2ce02bcf47
    Version: v2.0.2 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fc8734d7d6358c223e895cd3b6b9e3a5035b158bef12a0f5b23fec85d0b77ce8

--[[ All action of buttons ]]
local buttons = {
    ["condiments"] = {
        ["func"] = function(ent, args)
            local key = args[1]
            local cookingTable = RFS.CookingElement[key]
            if not cookingTable then return end
    
            local clientSideTable = cookingTable["clientSideModel"]
            if not clientSideTable then return end
    
            if isfunction(clientSideTable["canInteract"]) then
                if not clientSideTable["canInteract"](ent) then
                    return
                end
            end
    
            net.Start("RFS:Cooking")
                net.WriteUInt(2, 5)
                net.WriteEntity(ent)
                net.WriteString(key)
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

local condiments = {
    "cuttedTomato",
    "salad",
    "cuttedOnion",
    "cheese",
    "steak",
}

function ENT:Draw()
    self:DrawModel()

    if not IsValid(RFS.LocalPlayer) then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fc8734d7d6358c223e895cd3b6b9e3a5035b158bef12a0f5b23fec85d0b77ce8

    local distance = RFS.LocalPlayer:GetPos():DistToSqr(self:GetPos())
    if distance > 250000 then
        return 
    end

    if halo.RenderedEntity() == self then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c9a805924a46ae1154afa8b19c76d81231fb7cef48d56d7343db2b5d651cf863

    local pos = self:GetPos() + self:GetUp() * 10.5 + self:GetForward()*24.5 + self:GetRight()*7
	local ang = self:GetAngles()
	
	ang:RotateAroundAxis(ang:Forward(), -8.5)
	ang:RotateAroundAxis(ang:Right(), 0)
	ang:RotateAroundAxis(ang:Up(), 180)
    
    RFS.Start3D2D(pos, ang, 0.05)
        for k, v in ipairs(condiments) do
            local bodygroup = self:GetBodygroup(k)
            local bodygroupCount = (self:GetBodygroupCount(k) - 1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 50113cccd82a167cb7f186b131cc0bc7d5758f5bb65e5fb7882ac917b581fd1d

            k = (k - 1)
            local posButtonX, posButtonY = 170*k + 30*k, 320
            
            local checkMouse = RFS.CheckMouse(self, 0, pos, ang, posButtonX, 0, 172, 300, 0.05, buttons["condiments"]["func"], {v})
            if checkMouse && not IsValid(RFSClientside) then
                draw.RoundedBox(0, posButtonX, 0, 172, 300, (bodygroup > 0 and RFS.Colors["green3"] or RFS.Colors["red5"]))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768
                
                draw.RoundedBox(4, posButtonX, 320, 180, 70, RFS.Colors["grey3"])

                draw.DrawText(RFS.GetSentence("stock"), "RFS:Font:3D2D:09", posButtonX + 180/2, 330, RFS.Colors["white"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.DrawText(bodygroup.."/"..bodygroupCount, "RFS:Font:3D2D:10", posButtonX + 180/2, 355, RFS.Colors["white100"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

        end
   RFS.End3D2D()
end

