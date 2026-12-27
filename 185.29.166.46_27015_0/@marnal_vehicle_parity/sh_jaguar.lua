-- oink.industries
-- lua source: @marnal_vehicle_parity/sh_jaguar.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")

if SERVER then AddCSLuaFile() util.AddNetworkString('MarnalParityShot') end
local kind=ENT.MarnalParityKind
local profiles={
jaguar={main='muzzle',view='view',comm='view_com',mg='muzzle_mg',missiles={'missile_1','missile_2'}},
puma={main='muzzle',view='view',comm='gun_camera',mg='muzzle',missiles={'missile_1','missile_2'},aux='boxer_rws',pivot=Vector(-3.87,-20.33,105.69),mount=Vector(-31,36,119.92),scale=.8,yaw='mg_aim_yaw',pitch='mg_aim_pitch'},
bmpt={main='m1',view='sight',comm='view_rws',mg='muzzle_rws',missiles={'at1','at2','at3','at4'},aux='gaz_rws',pivot=Vector(7.63,0,94.35),mount=Vector(-42,0,108),yaw='yaw',pitch='pitch'},
}
local cfg=profiles[kind]
function ENT:MarnalTurretFrame()


if CLIENT and self.MarnalPoseFrame~=FrameNumber() then
self.MarnalPoseFrame=FrameNumber() self:InvalidateBoneCache() self:SetupBones()
end
local id=self:LookupAttachment(kind=='puma' and 'turret' or kind=='bmpt' and 'turret_att' or 'turret')
local a=id and self:GetAttachment(id)
if a and kind=='bmpt' then
a.Ang=Angle(a.Ang.p,a.Ang.y,a.Ang.r) a.Ang:RotateAroundAxis(a.Ang:Forward(),-90)
end
return a
end
function ENT:MarnalMainTurretYaw()
local a=self:MarnalTurretFrame()
return a and self:WorldToLocalAngles(a.Ang).y or self:GetTurretYaw()
end
ENT.MarnalParityRevision=1
local fields={MaxHealth=1500,MaxHealthEngine=350,MaxHealthFuelTank=250,DSArmorIgnoreForce=1500,
MaxVelocity=1080,MaxVelocityReverse=285,EngineCurve=.35,EngineTorque=250,EngineIdleRPM=1500,EngineMaxRPM=3000,
TransGears=6,TransGearsReverse=3,TransMinGearHoldTime=1,TransShiftSpeed=.3,TransShiftTorqueFactor=0,
ThrottleRate=2.7,BrakeRate=3.5,SteerSpeed=2.7,SteerReturnSpeed=7.8,FastSteerActiveVelocity=515,FastSteerAngleClamp=10,
ProjectileVelocityArmorPiercing=30000,ProjectileVelocityHighExplosive=24000,ProjectileVelocityCoaxial=17600}
for k,v in pairs(fields) do ENT[k]=v end


if kind=='bmpt' then ENT.EngineTorque=300 end
if kind=='puma' then ENT.EngineCurve=.27 end
local function attachment(e,name)
if not IsValid(e) then return end
local id=e:LookupAttachment(name)
if id and id>0 then return e:GetAttachment(id) end
end
local function weaponBase(w) return w:GetVehicle() end
function ENT:MarnalCommanderAttachment(name)
local aux=self:GetNWEntity('MarnalParityRWS')
return attachment(IsValid(aux) and aux or self,name)
end
function ENT:MarnalMissileAttachment(index)
local launcher=self:GetNWEntity('MarnalParityLauncher')
return attachment(IsValid(launcher) and launcher or self,cfg.missiles[index])
end
local function shot(base,index)
if not SERVER then return end
net.Start('MarnalParityShot') net.WriteEntity(base) net.WriteUInt(index or 1,3) net.Broadcast()
end
local function muzzle(a,e)
local fx=EffectData() fx:SetOrigin(a.Pos) fx:SetNormal(a.Ang:Forward()) fx:SetAngles(a.Ang) fx:SetEntity(e) util.Effect('lvs_muzzle',fx)
end
local function stopMG(w)
local b=weaponBase(w)
if IsValid(b) and IsValid(b.SNDTurretMG) then b.SNDTurretMG:Stop() end
end
local function commanderAim(w)
local b=weaponBase(w) if not IsValid(b) then return end
local driver=w:GetDriver() if not IsValid(driver) and not b:GetAI() then return end
local a=b:WorldToLocalAngles(w:GetAimVector():Angle())-Angle(0,b:MarnalMainTurretYaw(),0)
a:Normalize()
local aux=b:GetNWEntity('MarnalParityRWS')
if IsValid(aux) then
aux:SetPoseParameter(cfg.yaw,kind=='puma' and -a.y or a.y) aux:SetPoseParameter(cfg.pitch,math.Clamp(-a.p,-10,45))
if CLIENT then aux:InvalidateBoneCache() end
else
b:SetPoseParameter('com_yaw',a.y) b:SetPoseParameter('com_pitch',math.Clamp(-a.p,-10,45))
end
end
local function viewFor(isCommander)
return function(w,ply,pos,angles,fov,pod)
local b=weaponBase(w) if not IsValid(b) then return {origin=pos,angles=angles,fov=fov,drawviewer=false} end
if pod:GetThirdPersonMode() then return b:LVSCalcView(ply,pos,angles,fov,pod) end
local a=isCommander and b:MarnalCommanderAttachment(cfg.comm) or attachment(b,cfg.view)
if not a then return b:LVSCalcView(ply,pos,angles,fov,pod) end
local zoom=ply:lvsKeyDown('ZOOM')
if zoom then
w.MarnalZoom=math.Clamp((w.MarnalZoom or 40)+( (ply:KeyDown(IN_BACK) and 1 or 0)-(ply:KeyDown(IN_FORWARD) and 1 or 0))*FrameTime()*150,10,90)
end
local viewOrigin=a.Pos
local viewAngles=a.Ang
if kind=='bmpt' and not isCommander then


local gun=attachment(b,'m1') or a
local optic=attachment(b,'muzzle_coax') or a
viewAngles=Angle(gun.Ang.p,gun.Ang.y,gun.Ang.r)
viewAngles:RotateAroundAxis(viewAngles:Forward(),-90)
viewOrigin=optic.Pos+viewAngles:Forward()*36+viewAngles:Up()*18
end
return {origin=viewOrigin,angles=viewAngles,fov=zoom and (w.MarnalZoom or 40) or fov,drawviewer=false}
end
end
local function paintMissileLock(base, trace)
local width, height = ScrW(), ScrH()
surface.SetDrawColor(255, 255, 255, 255)
surface.SetMaterial(MarnalPackChemins.Material(Material('marnal/vehicules/new/dbbc1101/m_sight_rws')))
surface.DrawTexturedRectRotated(width / 2, height / 2, width, height * 1.75, 0)
local range = trace.HitSky and '-' or string.format('%.2f m', trace.StartPos:Distance(trace.HitPos) * .024)
draw.SimpleText('DISTANCE: ' .. range, 'sw_digital', width * .34, height / 1.68, Color(255, 0, 0))
local left, right = width / 2.57, width / 1.62
local top, bottom = height / 2.45, height / 1.6875
surface.DrawOutlinedRect(left, top, right - left, bottom - top)
local target = base:GetNWEntity('MarnalParityTarget')
if not IsValid(target) then return end
local point = target:WorldSpaceCenter():ToScreen()
if not point.visible or point.x < 0 or point.x > width or point.y < 0 or point.y > height then return end
surface.DrawLine(0, point.y, width, point.y)
surface.DrawLine(point.x, 0, point.x, height)
local dx, dy = width / 153.6, height / 200 + height / 250
for sx = -1, 1, 2 do
for sy = -1, 1, 2 do
local x, y = point.x + sx * dx, point.y + sy * dy
surface.DrawLine(x, y, x - sx * width / 307.2, y)
surface.DrawLine(x, y, x, y - sy * height / 125)
end
end
end


local function hud(w,x,y,ply)
local b=weaponBase(w) if not IsValid(b) then return end
local main=w.GetPodIndex and w:GetPodIndex()==2
local a=main and attachment(b,cfg.main) or b:MarnalCommanderAttachment(cfg.comm)
if not a then return end
local tr=util.TraceLine({start=a.Pos,endpos=a.Pos+a.Ang:Forward()*50000,filter=b:GetCrosshairFilterEnts()})
local p=tr.HitPos:ToScreen() b:PaintCrosshairCenter(p,color_white) b:LVSPaintHitMarker(p)
if w:GetActiveWeapon() and w:GetActiveWeapon().MarnalRole=='missile' then
local seat=w:GetDriverSeat()
local scoped=IsValid(seat) and not seat:GetThirdPersonMode() and ply:lvsKeyDown('ZOOM')
if scoped then paintMissileLock(b,tr) end
local text=b:GetNWBool('MarnalParityLocked') and 'VERROUILLE' or (IsValid(b:GetNWEntity('MarnalParityTarget')) and 'VERROUILLAGE...' or 'RECHERCHE CIBLE')
draw.SimpleText(text,'DermaDefaultBold',ScrW()/2,scoped and ScrH()*.62 or ScrH()/2+40,color_white,TEXT_ALIGN_CENTER)
end
end
local function cannonThink(w,active)
if not active then return end
local b=weaponBase(w) local p=w:GetDriver() if not IsValid(b) or not IsValid(p) then return end
local pressed=p:lvsKeyDown('CAR_SWAP_AMMO')
if pressed and not w.MarnalSwap then
b:SetUseHighExplosive(not b:GetUseHighExplosive()) w:SetHeat(1) w:SetOverheated(true)
b:TurretUpdateBallistics(b:GetUseHighExplosive() and 24000 or 30000,cfg.main)
end
w.MarnalSwap=pressed
end
local function cannonAttack(w)
local b=weaponBase(w) if not IsValid(b) or (b.GetTurretDestroyed and b:GetTurretDestroyed()) then return end
local index=1
if kind=='bmpt' then b.MarnalCannonIndex=(b.MarnalCannonIndex or 0)%2+1 index=b.MarnalCannonIndex end
local a=attachment(b,kind=='bmpt' and ('m'..index) or cfg.main) if not a then return end
local he=b:GetUseHighExplosive()
w:LVSFireBullet({Src=a.Pos,Dir=a.Ang:Forward(),Spread=Vector(.01,.01,.01),EnableBallistics=true,
TracerName=he and 'lvs_tracer_yellow' or 'lvs_tracer_white',Force=he and 9000 or 14000,Damage=he and 225 or 200,
HullSize=he and 3 or 1,SplashDamage=he and 125 or nil,SplashDamageRadius=he and 300 or nil,Velocity=he and 24000 or 30000,Attacker=w:GetDriver()})
w:TakeAmmo(1) shot(b,index) muzzle(a,b)
if kind=='jaguar' then b:ResetSequence('fire') b:SetCycle(0) end
if kind=='bmpt' then b:PlayAnimation('s'..index) b:SetCycle(0) end
if IsValid(b.SNDTurret) then b.SNDTurret:PlayOnce(100,1) end
local ph=b:GetPhysicsObject() if IsValid(ph) then ph:ApplyForceOffset(-a.Ang:Forward()*15000,a.Pos) end
util.ScreenShake(a.Pos,1,10,1,350,true)
end
local function mgAttack(w)
local b=weaponBase(w) if not IsValid(b) then return end
local a=b:MarnalCommanderAttachment(cfg.mg) if not a then return end
w:LVSFireBullet({Src=a.Pos,Dir=a.Ang:Forward(),Spread=Vector(.005,.005,.005),EnableBallistics=true,TracerName='lvs_tracer_yellow',Force=1300,HullSize=0,Damage=35,Velocity=17600,Attacker=w:GetDriver()})
w:TakeAmmo(1) muzzle(a,b) shot(b,3)
if IsValid(b.SNDTurretMG) then b.SNDTurretMG:Play() end
end
local function animateLauncher(b)
local key=kind=='bmpt' and 'MarnalParityHatches' or 'MarnalParityLauncher'
local e=b:GetNWEntity(key)
if not IsValid(e) then if kind=='bmpt' then return else e=b end end
local now=CurTime()
local dt=math.Clamp(now-(b.MarnalLauncherTick or now),0,.1)
b.MarnalLauncherTick=now


local target=b:GetNWBool('MarnalParityLauncherOpen') and 1 or 0
e:SetPoseParameter('fold',math.Approach(e:GetPoseParameter('fold'),target,dt))
end
local function seeker(w,active)
local b=weaponBase(w) if not IsValid(b) then return end
animateLauncher(b)
if not active then b:SetNWBool('MarnalParityLocked',false) b:SetNWEntity('MarnalParityTarget',NULL) b.MarnalLockStart=nil return end
commanderAim(w)
if (b.MarnalNextSeek or 0)>CurTime() then return end
b.MarnalNextSeek=CurTime()+.1
local a=b:MarnalCommanderAttachment(cfg.comm) if not a then return end
local target=NULL local best=math.huge
for _,v in ipairs(ents.FindInSphere(a.Pos,25000)) do
if v~=b and v.LVS and v.GetVehicleType and (v:GetVehicleType()=='car' or v:GetVehicleType()=='tank') and v:GetEngineActive() then
local delta=v:WorldSpaceCenter()-a.Pos local d=delta:Length()

if d<best and a.Ang:Forward():Dot(delta:GetNormalized())>math.cos(math.rad(4.5)) then
local tr=util.TraceLine({start=a.Pos,endpos=v:WorldSpaceCenter(),filter=b:GetCrosshairFilterEnts()})
local hit=tr.Entity
if not tr.Hit or hit==v or (IsValid(hit) and (hit:GetParent()==v or (hit.GetBase and hit:GetBase()==v))) then target=v best=d end
end
end
end
if b:GetNWEntity('MarnalParityTarget')~=target then b.MarnalLockStart=CurTime() b:SetNWEntity('MarnalParityTarget',target) end
b:SetNWBool('MarnalParityLocked',IsValid(target) and CurTime()-(b.MarnalLockStart or CurTime())>=3)
end
local function missileAttack(w)
local b=weaponBase(w) if not IsValid(b) or not b:GetNWBool('MarnalParityLocked') then return end
local target=b:GetNWEntity('MarnalParityTarget') if not IsValid(target) then return end
if CurTime()<(b.MarnalMissileReady or 0) then return end
local index=(b.MarnalMissileIndex or 0)%#cfg.missiles+1
local a=b:MarnalMissileAttachment(index) if not a then return end
local projectile=MarnalWS.Launch(b,w,{kind='missile',pos=a.Pos,ang=a.Ang,damage=300,radius=70,speed=1005,target=target})
if not IsValid(projectile) then return end
b.MarnalMissileIndex=index b.MarnalMissileCount=(b.MarnalMissileCount or 0)+1
local delay=b.MarnalMissileCount%2==0 and 10 or 5
b.MarnalMissileReady=CurTime()+delay w:SetNextAttack(b.MarnalMissileReady)
b.MarnalLockStart=CurTime() b:SetNWBool('MarnalParityLocked',false)
w:TakeAmmo(1) muzzle(a,b)
if IsValid(b.SNDTurretMis) then b.SNDTurretMis:PlayOnce(100,1) else b:EmitSound('lvs/vehicles/m3a3/tow.wav',95) end
end
local function smokeAttack(w)
local b=weaponBase(w) if not IsValid(b) or w:GetAmmo()<2 then return end
for i=1,2 do
local a=attachment(b,kind=='bmpt' and ('s'..i) or ('smoke_'..i))
if a then
local e=ents.Create('lvs_item_smoke') e:SetPos(a.Pos) e:SetAngles(a.Ang) e:Spawn() e:Activate() e:SetCollisionGroup(20)
local ph=e:GetPhysicsObject() if IsValid(ph) then ph:SetVelocity(a.Ang:Forward()*750+(i==1 and a.Ang:Up() or a.Ang:Right())*375+b:GetVelocity()) end
if IsValid(e.TrailEntity) then e.TrailEntity:Remove() end
timer.Simple(.75,function() if IsValid(e) then e:Enable() e:SetNoDraw(true) e:SetMoveType(MOVETYPE_NONE) end end)
w:TakeAmmo(1)
end
end
b:EmitSound('weapons/smokegrenade/sg_explode.wav',85)
end
local originalInit=ENT.InitWeapons
function ENT:InitWeapons()
originalInit(self)
local native=self.WEAPONS
local flir=kind~='bmpt' and native[2] and native[2][1]
local off=kind=='jaguar' and native[2][4] or kind=='puma' and native[2][6]
self.WEAPONS={[1]={}}
if kind=='puma' and native[1][1] then self:AddWeapon(native[1][1],1) end
if flir then self:AddWeapon(flir,2) end
local cannon={MarnalRole='cannon',_CurHeat=0,Icon=Material('lvs/weapons/tank_cannon.png'),Ammo=320,Clip=80,Delay=.3,ReloadSpeed=7,Attack=cannonAttack,OnThink=cannonThink,HudPaint=hud,CalcView=viewFor(false),
OnSelect=function(w) local b=weaponBase(w) b:TurretUpdateBallistics(b:GetUseHighExplosive() and 24000 or 30000,cfg.main) end}
self:AddWeapon(cannon,2)
self:AddWeapon({MarnalRole='smoke',Icon=Material('lvs/weapons/smoke_launcher.png'),Ammo=8,Delay=.5,HeatRateUp=0,HeatRateDown=1,Attack=smokeAttack,HudPaint=hud,CalcView=viewFor(false)},2)
if off then self:AddWeapon(off,2) end
self:AddWeapon({MarnalRole='mg',Icon=Material('lvs/weapons/mg.png'),Ammo=1000,Delay=.05,HeatRateUp=.15,HeatRateDown=.15,
Attack=mgAttack,OnThink=function(w,active) if active then commanderAim(w) end end,FinishAttack=stopMG,OnDeselect=stopMG,OnRemove=stopMG,HudPaint=hud,CalcView=viewFor(true)},3)
self:AddWeapon({MarnalRole='missile',Icon=Material('lvs/weapons/missile.png'),Ammo=6,Delay=5,HeatRateUp=0,HeatRateDown=1,
Attack=missileAttack,OnThink=seeker,HudPaint=hud,CalcView=viewFor(true),OnSelect=function(w) local b=weaponBase(w) b:SetNWBool('MarnalParityLauncherOpen',true) if b.SetLauncher then b:SetLauncher(true) end end,
OnDeselect=function(w) seeker(w,false) local b=weaponBase(w) b:SetNWBool('MarnalParityLauncherOpen',false) if b.SetLauncher then b:SetLauncher(false) end end},3)
end
if SERVER then
function ENT:AddArmor(pos,ang,mins,maxs,health,force,target)
return baseclass.Get('lvs_base').AddArmor(self,pos,ang,mins,maxs,target and 2500 or 500,1500,target)
end
local function part(b,model,key,anchor,pivot,scale)
local e=ents.Create('marnal_mrp_vehicle_parity_part') e:SetModel(MarnalPackChemins.Model('models/marnal/vehicules/mrp/parity/'..model..'.mdl')) e:SetPos(b:LocalToWorld(anchor-pivot)) e:SetAngles(b:GetAngles()) e:Spawn() e:Activate()
e:ResetSequence('idle') e:SetCycle(0) e:SetPlaybackRate(1)
e:SetNWEntity('AssemblyBase',b) e:SetNWVector('AssemblyAnchor',anchor) e:SetNWVector('AssemblyPivot',pivot)
e:SetModelScale(scale or 1,0)
e:SetNWVector('AssemblyOrigin',kind=='puma' and Vector(-55.464,18.279,80.307) or Vector(3.9516,.008,58.3222))
e:SetSolid(SOLID_NONE) e:SetMoveType(MOVETYPE_NONE) e:SetSkin(b:GetSkin()) e:SetOwner(b) b:DeleteOnRemove(e) b:SetNWEntity(key,e)
e.MarnalAnchor=anchor-pivot
b:TransferCPPI(e)
return e
end
function ENT:MarnalParitySpawn()
if kind=='jaguar' then return end
local aux=part(self,cfg.aux,'MarnalParityRWS',cfg.mount,cfg.pivot,cfg.scale)
if kind=='puma' then part(self,'jaguar_launcher','MarnalParityLauncher',Vector(-20,-22.5,109),Vector(21.345,-47.511,104.553),.76) end
if kind=='bmpt' then
local hatches=part(self,'bmpt_hatches','MarnalParityHatches',vector_origin,vector_origin)


hatches:SetNWString('AssemblyAttachment','at1')
hatches:SetNWVector('AssemblyOrigin',vector_origin)
hatches:FollowMount()
end
local seats=self:GetPassengerSeats()
if kind=='bmpt' then
local gunner=self:AddPassengerSeat(Vector(0,-18,60),Angle(0,-90,0)) gunner.HidePlayer=true gunner.ExitPos=Vector(0,-110,30)
self:SetNWEntity('MarnalParityGunner',gunner)
local commander=self:AddPassengerSeat(Vector(-35,18,60),Angle(0,-90,0)) commander.HidePlayer=true commander.ExitPos=Vector(-35,110,30)
self:SetNWEntity('MarnalParityCommander',commander)
end
for _,pod in pairs(self:GetPassengerSeats()) do
if pod:GetNWInt('pPodIndex')==3 then self:SetNWEntity('MarnalParityCommander',pod) end
if pod:GetNWInt('pPodIndex')==2 or pod:GetNWInt('pPodIndex')==3 then local w=pod:lvsGetWeapon() if IsValid(w) then w:UnlockAimVector() end end
end
end
function ENT:MarnalParityTick()
if kind=='jaguar' then return end
local yaw=self:GetTurretYaw()
for _,key in ipairs({'MarnalParityRWS','MarnalParityLauncher','MarnalParityHatches'}) do
local e=self:GetNWEntity(key)
if IsValid(e) then

e:FollowMount()
e:SetSkin(math.min(self:GetSkin(),math.max(0,e:SkinCount()-1)))
end
end
end
elseif kind=='puma' then
local active={}
net.Receive('MarnalParityShot',function()
local b=net.ReadEntity() local index=net.ReadUInt(3)
if not IsValid(b) then return end
if b.MarnalParityKind=='puma' and index<3 then active[b]=CurTime() end
end)
if kind=='puma' then
hook.Add('Think','MarnalParityPumaRecoil',function()
for b,t in pairs(active) do
if not IsValid(b) then active[b]=nil else
local elapsed=CurTime()-t local scale=elapsed<.025 and elapsed/.025 or math.max(0,1-(elapsed-.025)/.19)^2
local bone=b:LookupBone('marnal_barrel')
if bone then b:ManipulateBonePosition(bone,Vector(0,-3.2*scale,0)) end
if elapsed>=.215 then active[b]=nil end
end
end
end)
end
end

