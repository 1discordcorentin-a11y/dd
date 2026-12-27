-- oink.industries
-- lua source: addons/floridarp_soins_police/lua/entities/ent_floridarp_soins_police/cl_init.lua
include("shared.lua")
surface.CreateFont("FRSP_Title",{font="Roboto",size=27,weight=900})
surface.CreateFont("FRSP_Info",{font="Roboto",size=18,weight=600})
surface.CreateFont("FRSP_Stencil",{font="Roboto",size=25,weight=900})
local bg=Color(15,35,39,247)
local green=Color(101,221,157)
local white=Color(240,249,245)
local red=Color(255,131,116)
local muted=Color(178,213,201)
function ENT:Draw()
    self:DrawModel()
    local p=LocalPlayer()
    if not IsValid(p) or p:EyePos():DistToSqr(self:GetPos())>500^2 then return end
    local A=FloridaRPSoinsPolice
    if not A then return end
    local max,min=self:OBBMaxs(),self:OBBMins()
    local center=(min+max)*0.5
    local width,height=max.y-min.y,max.z-min.z
    if width>5 and height>5 then
        local face=self:LocalToWorld(Vector(max.x+0.12,center.y,center.z))
        local ang=self:LocalToWorldAngles(Angle(0,90,90))
        cam.Start3D2D(face,ang,math.min(width/310,height/104,0.12))
            draw.RoundedBox(4,-140,-38,280,76,Color(22,51,43,245))
            draw.RoundedBox(4,-132,-30,62,60,green)
            surface.SetDrawColor(white);surface.DrawRect(-108,-22,14,44);surface.DrawRect(-123,-7,44,14)
            draw.SimpleText("SOINS • GILETS","FRSP_Stencil",34,-8,white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
            draw.SimpleText("POLICE FLORIDA RP","FRSP_Info",34,18,muted,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
    local allowed=A.CanUse(p)
    local remaining=self:GetNWFloat("FRSP_End",0)-CurTime()
    local status=remaining>0 and ("Ravitaillement — "..math.ceil(remaining).." s") or (allowed and "E — Gilet lourd et soins" or "Accès réservé à la police")
    local pos=self:GetPos()+Vector(0,0,max.z+15)
    cam.Start3D2D(pos,Angle(0,p:EyeAngles().y-90,90),0.12)
        draw.RoundedBox(7,-200,-53,400,105,bg)
        draw.RoundedBox(0,-200,-53,400,4,green)
        draw.SimpleText("SECOURS ET PROTECTION","FRSP_Title",0,-39,white,TEXT_ALIGN_CENTER)
        draw.SimpleText("Armure "..A.Config.HeavyArmor.." • Santé maximale","FRSP_Info",0,-2,muted,TEXT_ALIGN_CENTER)
        draw.SimpleText(status,"FRSP_Info",0,25,allowed and green or red,TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

