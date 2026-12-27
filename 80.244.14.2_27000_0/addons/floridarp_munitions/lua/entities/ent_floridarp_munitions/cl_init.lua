-- oink.industries
-- lua source: addons/floridarp_munitions/lua/entities/ent_floridarp_munitions/cl_init.lua
include("shared.lua")
surface.CreateFont("FRM_Title",{font="Roboto",size=28,weight=900})
surface.CreateFont("FRM_Info",{font="Roboto",size=18,weight=600})
surface.CreateFont("FRM_Stencil",{font="Roboto",size=32,weight=1000})
surface.CreateFont("FRM_StencilSmall",{font="Roboto",size=18,weight=800})
local navy=Color(13,27,42,245)
local white=Color(239,245,249)
local blue=Color(95,184,255)
local green=Color(102,219,169)
local red=Color(255,131,116)
local stencil=Color(211,220,210,240)
function ENT:Draw()
    -- Le modèle Source est une véritable caisse militaire déjà texturée :
    -- relief du bois/métal, ferrures et charnières intégrées au modèle.
    self:DrawModel()
    local p=LocalPlayer()
    if not IsValid(p) or p:EyePos():DistToSqr(self:GetPos())>500^2 then return end
    local max,min=self:OBBMaxs(),self:OBBMins()
    local center=(min+max)*0.5
    local width=max.y-min.y
    local height=max.z-min.z
    if width>5 and height>5 then
        -- Plaque de service en relief sur la face du coffre.
        local face=self:LocalToWorld(Vector(max.x+0.12,center.y,center.z))
        local ang=self:LocalToWorldAngles(Angle(0,90,90))
        local scale=math.min(width/310,height/98,0.12)
        cam.Start3D2D(face,ang,scale)
            draw.RoundedBox(4,-140,-38,280,76,Color(25,35,39,242))
            draw.RoundedBox(0,-140,-38,280,4,Color(120,156,179))
            draw.SimpleText("POLICE","FRM_Stencil",0,-9,stencil,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
            draw.SimpleText("ARMURERIE • FLORIDA RP","FRM_StencilSmall",0,23,stencil,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
    local accessible=FloridaRPMunitions and FloridaRPMunitions.CanUse(p)
    local police=FloridaRPMunitions and FloridaRPMunitions.IsPolice(p)
    local remaining=self:GetNWFloat("FRM_RaidEnd",0)-CurTime()
    local status=remaining>0 and ("Braquage en cours — "..math.ceil(remaining).." s") or
        (accessible and "E — Ouvrir l'armurerie" or (police and "Accès interdit" or "E — Interagir"))
    local pos=self:GetPos()+Vector(0,0,max.z+15)
    local ang=Angle(0,p:EyeAngles().y-90,90)
    cam.Start3D2D(pos,ang,0.12)
        draw.RoundedBox(6,-206,-55,412,109,navy)
        draw.RoundedBox(0,-206,-55,412,4,blue)
        draw.SimpleText("ARMURERIE DE POLICE","FRM_Title",0,-42,white,TEXT_ALIGN_CENTER)
        draw.SimpleText("Armement et munitions M9K","FRM_Info",0,-2,blue,TEXT_ALIGN_CENTER)
        draw.SimpleText(status,"FRM_Info",0,25,remaining>0 and red or (accessible and green or white),TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

