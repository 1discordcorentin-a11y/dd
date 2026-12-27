-- oink.industries
-- lua source: addons/marnal_centaure_lvs/lua/entities/marnal_centaure_fumee/cl_init.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
include("shared.lua")
local smoke="marnal/vehicules/centaure/toit/fumee"
local up=Vector(0,0,1)
local function puff(emitter,pos,large)
    local p=emitter:Add(smoke,pos)
    if not p then return end
    local shade=math.random(183,214)
    p:SetColor(shade,shade+1,math.min(255,shade+3))
    p:SetDieTime(large and math.Rand(3.1,4.6) or .80)
    p:SetStartAlpha(large and 130 or 145)
    p:SetEndAlpha(0)
    p:SetStartSize(large and math.Rand(20,33) or 2.6)
    p:SetEndSize(large and math.Rand(62,95) or 12)
    p:SetVelocity(large and Vector(math.Rand(-20,26),math.Rand(-24,24),math.Rand(12,30)) or VectorRand()*4)
    p:SetGravity(up*(large and 5 or 2))
    p:SetRoll(math.Rand(-math.pi,math.pi))
    p:SetRollDelta(math.Rand(-.38,.38))
    p:SetLighting(true)
    return true
end
local brume=Material(MarnalPackChemins.Material(smoke))
-- DrawSprite copie position et couleur : un seul couple reutilise pour les 28 volutes.
local positionVolute,teinteVolute=Vector(),Color(255,255,255)
function ENT:Initialize()
    self:SetRenderBounds(Vector(-185,-185,-40),Vector(185,185,225))
end
function ENT:Think()
    if self:IsDormant() or self:GetHorloge()<=0 or self:GetPos():DistToSqr(EyePos())>5500^2 then return end
    local now=CurTime()
    if now<(self.ProchaineBouffee or 0) then return end
    local large=self:GetDeployee()
    local pos=self:GetPos()
    if not large then return end
    self.Emetteur=self.Emetteur or ParticleEmitter(pos)
    if not self.Emetteur then return end
    self.Emetteur:SetPos(pos)
    for i=1,3 do
        local centre=pos+Vector(math.Rand(-48,48),math.Rand(-48,48),math.Rand(12,32))
        puff(self.Emetteur,centre,true)
    end
    self.ProchaineBouffee=now+.14
end
function ENT:DrawTranslucent()
    if not self:GetDeployee() and self:GetHorloge()>0 then
        local t=math.Clamp((CurTime()-self:GetHorloge())/self.DureeVol,0,1)
        local pos=self:PositionVol(t)
        self:SetRenderOrigin(pos)
        self:SetRenderAngles((self:PositionVol(math.min(t+.003,1))-self:PositionVol(math.max(t-.003,0))):Angle())
    end
    self:DrawModel()
    self:SetRenderOrigin(nil)
    self:SetRenderAngles(nil)
    if not self:GetDeployee() or self:GetDebutNuage()<=0 then return end
    local age=math.max(0,CurTime()-self:GetDebutNuage())
    local croissance=1-math.exp(-age*1.35)
    local fade=math.Clamp((11-age)/2.4,0,1)
    local anchor=self:GetPos()
    render.SetMaterial(MarnalPackChemins.Material(brume))
    for i=1,28 do
        local phase=(age*.26+i*.618034)%1
        local angle=i*2.39996+age*.07
        local r=croissance*(18+50*((i*7)%23)/22)
        positionVolute:SetUnpacked(math.cos(angle)*r+phase*18,math.sin(angle)*r,9+phase*95*croissance)
        positionVolute:Add(anchor)
        local width=(34+croissance*83)*(1+phase*.6)
        local strength=math.sin(phase*math.pi)*fade*croissance
        local tone=194+math.floor(28*phase)
        teinteVolute.r,teinteVolute.g,teinteVolute.b,teinteVolute.a=tone,tone+1,tone+3,math.floor(180*strength)
        render.DrawSprite(positionVolute,width,width*.92,teinteVolute)
    end
end
function ENT:OnRemove()
    if self.Emetteur then self.Emetteur:Finish() end
end


