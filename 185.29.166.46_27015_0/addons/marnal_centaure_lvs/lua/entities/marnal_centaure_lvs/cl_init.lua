-- oink.industries
-- lua source: addons/marnal_centaure_lvs/lua/entities/marnal_centaure_lvs/cl_init.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
include("shared.lua")
include("cl_toit.lua")
local OEIL_CONDUCTEUR,OEIL_FUMEE=Vector(21,24.5,96),Vector(6,0,16.3)
function ENT:CalcViewOverride(ply,pos,angles,fov,pod)
    if not IsValid(pod) or pod:GetThirdPersonMode() then return pos,angles,fov end
    if pod==self:GetNW2Entity("CentaurePosteOptique") then
        local turret=self:GetNW2Entity("CentaureTourelle")
        if IsValid(turret) then
            local camera=turret:GetAttachment(turret:LookupAttachment("camera"))
            if camera then return camera.Pos,camera.Ang:Forward():AngleEx(turret:GetUp()),math.min(fov,76) end
        end
    elseif pod==self:GetNW2Entity("CentaurePosteFumee") then
        local rack=self:GetNW2Entity("CentaureBlocFumee")
        if IsValid(rack) then
            local aim=rack.CentaureOrientation or rack:GetAngles()
            return LocalToWorld(OEIL_FUMEE,angle_zero,rack:GetPos(),aim),aim,math.min(fov,82)
        end
    elseif pod==self:GetDriverSeat() then
        pos=self:LocalToWorld(OEIL_CONDUCTEUR)-pod:GetUp()*7+pod:GetRight()*11
    else
        local seat=self:WorldToLocal(pod:GetPos())
        pos=self:LocalToWorld(Vector(seat.x,seat.y*.88,96.5))
    end
    return pos,angles,fov
end


function ENT:CalcViewPassenger(ply,pos,angles,fov,pod)
    local view=LVS:CalcView(self,ply,pos,angles,fov,pod)
    if not pod:GetThirdPersonMode() and pod==self:GetNW2Entity("CentaurePosteOptique") then
        view.znear=12
    end
    return view
end

-- Keep both the lens and its carrier on the same render-frame transform.
local azimut=Angle()
local function suivre(car,part)
    if not IsValid(part) then return end
    local goal=part:GetNW2Float("CentaureCap",part:GetLocalAngles().y)
    local prev=part.CentaureAzimut or goal
    local delta=math.AngleDifference(goal,prev)
    local weight=1-math.exp(-24*math.min(FrameTime(),.1))
    part.CentaureAzimut=math.abs(delta)<.035 and goal or math.NormalizeAngle(prev+delta*weight)
    azimut:SetUnpacked(0,part.CentaureAzimut,0)
    part:SetLocalAngles(azimut)
    part.CentaureOrientation=car:LocalToWorldAngles(azimut)
end
-- Centaures dont l'eclair de bouche est encore visible (< .085 s).
local eclairs={}
function ENT:OnFrame()
    self:ClignotementToit()
    self:AnimerTrain()
    local ply=LocalPlayer()
    local pod=ply:GetVehicle()
    if IsValid(pod) and ply:lvsGetVehicle()==self and not pod:GetThirdPersonMode()
        and pod~=self:GetNW2Entity("CentaurePosteOptique") and pod~=self:GetNW2Entity("CentaurePosteFumee") then
        local light=DynamicLight(self:EntIndex())
        if light then
            local seat=self:WorldToLocal(pod:GetPos())
            light.pos=self:LocalToWorld(Vector(seat.x+6,seat.y*.45,106))
            light.r=194;light.g=209;light.b=219
            light.brightness=1.35;light.Size=94;light.Decay=0;light.DieTime=CurTime()+.2
        end
    end
    local turret=self:GetNW2Entity("CentaureTourelle")
    if not IsValid(turret) then return end
    suivre(self,turret)
    suivre(self,self:GetNW2Entity("CentaureBlocFumee"))
    local actual=turret:GetPoseParameter("elevation")*50-10
    local target=turret:GetNW2Float("CentaureElevation",self.CentaureElevationRepos)
    local previous=self.CentaureTangage or actual
    self.CentaureTangage=Lerp(1-math.exp(-24*math.min(FrameTime(),.1)),previous,target)
    target=self.CentaureTangage
    local elevationChanged=math.abs(actual-target)>.04
    if elevationChanged then
        turret:SetPoseParameter("elevation",target)
    end
    local impulse=turret:GetNW2Float("CentaureImpulsionCanon",-1)
    local elapsed=CurTime()-impulse
    local recoil=0
    if impulse>=0 and elapsed>=0 and elapsed<self.CentaureCycleVisuel then
        local phase=elapsed/self.CentaureCycleVisuel
        if phase<.25 then
            recoil=math.sin(phase*math.pi*2)
        else
            local t=(phase-.25)/.75
            recoil=1-t*t*(3-2*t)
        end
    end
    local recoilChanged=math.abs(turret:GetPoseParameter("recul")-recoil)>.001
    if recoilChanged then turret:SetPoseParameter("recul",recoil) end
    if impulse>=0 and impulse~=self.DernierEclair and elapsed>=0 and elapsed<.15 then
        self.DernierEclair=impulse
        eclairs[self]=true
    end
    if elevationChanged or recoilChanged then
        turret:InvalidateBoneCache()
    end
end

local trains={
    {"CentaureRoueAv1","CentaureRoueAv2","essieu_av",25.15},
    {"CentaureRoueAr1","CentaureRoueAr2","essieu_ar",25.10},
}
local hauteurEssieu,penteEssieu=Vector(),Angle()
local function elargir(car,wheel)
    if wheel.CentaureTaille then return end
    local m=Matrix()
    m:Scale(car.CentaureEchelleRoue)
    wheel:EnableMatrix("RenderMultiply",m)
    wheel.CentaureTaille=true
end
function ENT:AnimerTrain()
    self:SetPoseParameter("volant",math.Clamp(self:GetSteer()/30,-1,1))
    for _,train in ipairs(trains) do
        local left,right=self:GetNW2Entity(train[1]),self:GetNW2Entity(train[2])
        if IsValid(left) and IsValid(right) then
            elargir(self,left)
            elargir(self,right)
            local a,b=self:WorldToLocal(left:GetPos()),self:WorldToLocal(right:GetPos())
            local bone=self:LookupBone(train[3])
            if bone then
                hauteurEssieu:SetUnpacked(0,0,(a.z+b.z)*.5-train[4])
                penteEssieu:SetUnpacked(-math.deg(math.atan2(a.z-b.z,a.y-b.y)),0,0)
                self:ManipulateBonePosition(bone,hauteurEssieu,false)
                self:ManipulateBoneAngles(bone,penteEssieu,false)
            end
        end
    end
end
function ENT:DessinerPoste(slot,nom,ply)
    local pod=ply:GetVehicle()
    if not IsValid(pod) then return end
    local x,y=ScrW()/2,ScrH()/2
    if not pod:GetThirdPersonMode() then
        if slot==2 then
            self:PaintCrosshairOuter({x=x,y=y},color_white)
            surface.SetDrawColor(225,234,216,215)
            surface.DrawLine(x-10,y,x-3,y)
            surface.DrawLine(x+3,y,x+10,y)
            surface.DrawLine(x,y+3,x,y+12)
        else
            surface.SetDrawColor(202,224,234,205)
            surface.DrawLine(x-21,y,x-7,y);surface.DrawLine(x+7,y,x+21,y)
            surface.DrawLine(x,y+6,x,y+14)
        end
    end
    draw.SimpleTextOutlined(nom,"LVS_FONT",x,ScrH()*.88,color_white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,1,color_black)
end
local flash=Material("effects/muzzleflash2")
local core=Material("sprites/light_glow02_add")
local teinteFlash,teinteCoeur=Color(255,201,109),Color(255,220,161)
hook.Add("PostDrawTranslucentRenderables","Centaure.EclairVisuel",function(depth,sky)
    if depth or sky or next(eclairs)==nil then return end
    for car in pairs(eclairs) do
        local time=IsValid(car) and car.DernierEclair
        local age=time and CurTime()-time
        -- Un eclair expire ne redevient visible que si OnFrame le re-arme.
        if not age or age>=.085 then
            eclairs[car]=nil
        elseif age>=0 and not car:IsDormant() then
            local turret=car:GetNW2Entity("CentaureTourelle")
            local tip=IsValid(turret) and turret:GetAttachment(turret:LookupAttachment("repere_mobile"))
            if tip then
                local amount=1-age/.085
                local dir=tip.Ang:Forward()
                local start=tip.Pos
                local finish=start+dir*(5+8*amount)
                teinteFlash.a=245*amount
                teinteCoeur.a=240*amount
                render.SetMaterial(MarnalPackChemins.Material(flash))
                render.DrawBeam(start,finish,3.8*amount,0,1,teinteFlash)
                render.SetMaterial(MarnalPackChemins.Material(core))
                render.DrawSprite(start+dir*2.7,6*amount,6*amount,teinteCoeur)
            end
        end
    end
end)

function ENT:LVSHudPaint(X,Y,ply)
    self.BaseClass.LVSHudPaint(self,X,Y,ply)
    local seat=ply:GetVehicle()
    if self.DernierePlaceHUD~=seat then
        self.DernierePlaceHUD=seat
        self.AfficherPlacesJusqua=CurTime()+6
    end
    if CurTime()<(self.AfficherPlacesJusqua or 0) then
        draw.SimpleTextOutlined("1  Conduite     2  Mitrailleuse     3  Fumigènes","LVS_FONT",X*.5,Y*.09,color_white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,1,color_black)
    end
end

