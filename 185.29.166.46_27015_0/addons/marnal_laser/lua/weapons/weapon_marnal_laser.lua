-- oink.industries
-- lua source: addons/marnal_laser/lua/weapons/weapon_marnal_laser.lua
AddCSLuaFile()

-- RMV / Ruslike, Workshop 3832293919. Adaptation Military RP.
SWEP.PrintName = "Désignateur laser"
SWEP.Author = "RMV"
SWEP.Category = "Military RP"
SWEP.Instructions = "Clic droit : viser • Molette : zoom • Clic gauche : marquer ou maintenir sur un LVS • R : effacer"
SWEP.Spawnable = true
SWEP.Slot = 5
SWEP.SlotPos = 4
SWEP.ViewModel = "models/weapons/c_arms_animations.mdl"
SWEP.WorldModel = "models/himars/binocular.mdl"
SWEP.UseHands = false -- les mains du personnage sont posées par le code ci-dessous
SWEP.ViewModelFOV = 60
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

local H = { M=52.5 }
function H.GridText(pos)
    if (ParadoxMRP and ParadoxMRP.MapKey or game.GetMap)()~="rp_highland_marnalrp" then return string.format("X %.0f  Y %.0f",pos.x,pos.y) end
    local x,y=math.floor((pos.x+15620)/3140),math.floor((15900-pos.y)/3140)
    if x<0 or x>9 or y<0 or y>9 then return "HORS GRILLE" end
    return string.char(65+x)..tostring(y+1)
end
local MAGS = { 7, 14 }
local MAX_RANGE = 60000
local WORLD_LIMIT = 16380
local RAISE_TIME = 0.75
local DEPLOY_TIME = 0.65
local HOLSTER_TIME = 0.6

local function L(t) return t end
-- Nord de la carte F4 = +Y.
local function azimuth(dir)
    return (math.deg(math.atan2(dir.x, dir.y)) + 360) % 360
end

-- Keep the beam inside the world box: traces that end far outside the map come back empty
local function beamEnd(start, dir)
    local len = MAX_RANGE
    for _, axis in ipairs({ "x", "y", "z" }) do
        local d = dir[axis]
        if d > 0 then
            len = math.min(len, (WORLD_LIMIT - start[axis]) / d)
        elseif d < 0 then
            len = math.min(len, (-WORLD_LIMIT - start[axis]) / d)
        end
    end
    return start + dir * math.max(len, 0)
end

function SWEP:SetupDataTables()
    self:NetworkVar("Bool", 0, "Looking")
    self:NetworkVar("Float", 0, "DeployAt")
    self:NetworkVar("Float", 1, "HolsterAt")
    self:NetworkVar("Float", 2, "MarkAt")
    self:NetworkVar("Float", 3, "LookAt")
    self:NetworkVar("Entity", 0, "HolsterTo")
end

function SWEP:Initialize()
    self:SetHoldType("camera")
end

function SWEP:Look(on)
    self:SetLooking(on)
    self:SetLookAt(CurTime())
    self:EmitSound(on and "weapons/sniper/sniper_zoomin.wav" or "weapons/sniper/sniper_zoomout.wav", 60)
end

function SWEP:Deploy()
    self:SetLooking(false)
    self:SetHolsterAt(0)
    self:SetHolsterTo(NULL)
    self:SetDeployAt(CurTime())
    self:SetNextPrimaryFire(CurTime() + DEPLOY_TIME)
    self:SetNextSecondaryFire(CurTime() + DEPLOY_TIME)
    return true
end

-- Engine-driven attacks: they only fire while the rangefinder really is the active weapon, so the weapon selector
-- (number keys, then LMB) works as with any other weapon
function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.35)
    if self:GetHolsterAt() > 0 then return end
    if not self:GetLooking() then
        self:Look(true)
        return
    end
    -- Pas de marquage à l'aveugle pendant que l'appareil monte aux yeux.
    if CurTime() < self:GetLookAt() + RAISE_TIME then return end
    self:SetMarkAt(CurTime())
    if CLIENT then return end
    local ply = self:GetOwner()
    local start = ply:EyePos()
    local tr = self:LaserTrace(ply)
    local ok, reason = MarnalLaser.Mark(ply,self,tr)
    MarnalLaser.Reading(ply,self,ok,start,tr.HitPos,false,reason)
    self:EmitSound(ok and "buttons/blip1.wav" or "buttons/button10.wav", 55)
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.3)
    if self:GetHolsterAt() > 0 then return end
    self:Look(not self:GetLooking())
end

function SWEP:LaserTrace(ply)
    local start=ply:EyePos()
    return util.TraceLine({start=start, endpos=beamEnd(start,ply:GetAimVector()), filter=ply, mask=MASK_SHOT})
end

function SWEP:Reload()
    if CLIENT or (self.NextSend or 0)>CurTime() then return end
    self.NextSend=CurTime()+0.6
    MarnalLaser.Clear(self:GetOwner())
    MarnalLaser.Reading(self:GetOwner(),self,false,nil,nil,true)
end

function SWEP:ReleaseModels()
    if IsValid(self.Grip) then self.Grip:Remove() end
    if IsValid(self.HeldModel) then self.HeldModel:Remove() end
end

-- Le changement d'arme attend la fin du rangement, sauf mort, véhicule ou retrait de l'arme.
function SWEP:Holster(target)
    local ply=self:GetOwner()
    local at=self:GetHolsterAt()
    if not IsValid(target) or target==self or not IsValid(ply) or not ply:Alive() or ply:InVehicle()
        or (at>0 and CurTime()>=at) then
        self.Raised=0
        self:ReleaseModels()
        self:SetLooking(false)
        self:SetHolsterAt(0)
        return true
    end
    self:SetHolsterTo(target)
    if at<=0 then
        self:SetHolsterAt(CurTime()+HOLSTER_TIME*math.Clamp((CurTime()-self:GetDeployAt())/DEPLOY_TIME,.05,1))
        self:SetLooking(false)
    end
    return false
end

function SWEP:Think()
    local at=self:GetHolsterAt()
    if at<=0 or CurTime()<at then return end
    local target=self:GetHolsterTo()
    if not IsValid(target) then
        self:Deploy()
    elseif CLIENT then
        if IsFirstTimePredicted() then input.SelectWeapon(target) end
    elseif CurTime()>at+.3 then
        -- Le client n'a pas confirmé (perte de paquets) : terminer ici.
        self:GetOwner():SelectWeapon(target:GetClass())
    end
end

function SWEP:OnRemove()
    self:ReleaseModels()
end

if SERVER then return end

surface.CreateFont("MRPLRF", { font = "Consolas", size = 26, weight = 800 })
surface.CreateFont("MRPLRFBig", { font = "Consolas", size = 34, weight = 800 })
surface.CreateFont("MRPLRFSmall", { font = "Consolas", size = 19, weight = 700 })

local C_LED = Color(255, 70, 50)
local C_RET = Color(20, 20, 20, 230)

-- 0 = lowered in the right hand, 1 = at the eyes; the look-through view only appears once fully raised
function SWEP:Raise()
    local want = self:GetLooking() and IsValid(self:GetOwner()) and not self:GetOwner():InVehicle() and 1 or 0
    if self.RaiseAt ~= FrameNumber() then
        self.RaiseAt = FrameNumber()
        -- Rangement depuis la visée : descendre plus vite que le geste, sinon l'écran reste noir jusqu'au bout.
        self.Raised = math.Approach(self.Raised or 0, want, FrameTime() / (self:GetHolsterAt() > 0 and RAISE_TIME * .3 or RAISE_TIME))
    end
    return self.Raised
end

function SWEP:Viewing()
    return self:Raise() >= 1
end

function SWEP:TranslateFOV(fov)
    return Lerp(self:Raise()^4,fov,fov / MAGS[self.Level or 1])
end

function SWEP:AdjustMouseSensitivity()
    if self:Viewing() then return 1 / MAGS[self.Level or 1] end
end

hook.Add("PlayerBindPress", "mrp_lrf", function(ply, bind, pressed)
    if not pressed then return end
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= "weapon_marnal_laser" or not wep:Viewing() then return end
    local zoomIn, zoomOut = bind:find("invprev", 1, true), bind:find("invnext", 1, true)
    if zoomIn or zoomOut then
        wep.Level = math.Clamp((wep.Level or 1) + (zoomIn and 1 or -1), 1, #MAGS)
        surface.PlaySound("weapons/sniper/sniper_zoomin.wav")
        return true
    end
end)

-- Tenue : les deux mains gardent l'appareil, du sac à la poitrine puis aux yeux.
-- Bras placés par cinématique inverse à deux os ; poignets et optique partagent le même repère.
local function smooth(x)
    x=math.Clamp(x,0,1)
    return x*x*(3-2*x)
end

local function curve(t,a,b,c)
    return a*((1-t)*(1-t))+b*(2*t*(1-t))+c*(t*t)
end
-- Main gauche : 0 = sur l'appareil, 1 = le long du corps. Elle lâche avant que la droite n'arrive à la hanche.
local function letgo(stowed)
    return smooth(stowed/.6)
end
-- La droite n'emporte l'appareil qu'une fois la gauche ouverte.
local function carry(stowed)
    return math.Clamp((stowed-.1)/.9,0,1)^1.25
end

-- 0 = en main, 1 = rangé
function SWEP:Stowed()
    local at,now=self:GetHolsterAt(),CurTime()
    if at>0 then return smooth(1-(at-now)/HOLSTER_TIME) end
    return 1-smooth((now-self:GetDeployAt())/DEPLOY_TIME)
end

-- Appui sur le bouton de télémétrie, index droit
local function press(w)
    local age=CurTime()-w:GetMarkAt()
    return age>=0 and age<.26 and math.sin(age/.26*math.pi) or 0
end

local function pose(w,p,first)
    local f=FrameNumber()
    if w.MotionFrame~=f then
        local dt=math.min(FrameTime(),.06)
        local speed=p:OnGround() and p:GetVelocity():Length2D() or 0
        w.Stride=Lerp(1-math.exp(-8*dt),w.Stride or 0,math.min(speed/165,1.3))
        w.Run=Lerp(1-math.exp(-7*dt),w.Run or 0,math.Clamp((speed-175)/60,0,1))
        w.Phase=(w.Phase or 0)+dt*(5+4.5*w.Stride)
        local eye=p:EyeAngles()
        local old=w.OldEye or eye
        dt=math.max(dt,.001)
        w.Sway=Lerp(1-math.exp(-8*dt),w.Sway or 0,math.Clamp(math.AngleDifference(eye.y,old.y)/dt/110,-1,1))
        w.Dip=Lerp(1-math.exp(-8*dt),w.Dip or 0,math.Clamp(math.AngleDifference(eye.p,old.p)/dt/110,-1,1))
        w.OldEye=eye
        w.MotionFrame=f
    end
    local raise=smooth(w:Raise())
    local stowed=w:Stowed()
    local free=1-raise
    local swing=math.sin(w.Phase)*w.Stride*free
    local bob=(.12*math.sin(CurTime()*1.7)+.32*math.abs(math.cos(w.Phase))*w.Stride)*free
    local run=w.Run*free
    local arc=math.sin(raise*math.pi)
    local look=first and EyeAngles() or p:EyeAngles()
    local pos,ang
    if first then
        local eye=EyePos()
        local function at(fwd,right,up) return eye+look:Forward()*fwd+look:Right()*right+look:Up()*up end
        local low=at(18+swing*.12,1.7-w.Sway*.7+swing*.38,-3.9-bob+w.Dip*.5-run*2)
        pos=LerpVector(raise,low,at(11.5,0,-1))-look:Up()*arc*.5
        pos=curve(carry(stowed),pos,at(17,8,-7),at(13,11,-17))
        -- Inclinaison dans le repère de la vue, pour rester juste en regardant vers le haut ou le bas.
        local tilt=Angle(Lerp(raise,17+run*14,0)+w.Dip*2,Lerp(raise,5+w.Sway*3,0),Lerp(raise,-3+swing*1.6+run*8,0))
        tilt=LerpAngle(carry(stowed),tilt,Angle(58,-6,16))
        local _,a=LocalToWorld(vector_origin,tilt,vector_origin,look)
        ang=a
    else
        local si,hi=p:LookupBone("ValveBiped.Bip01_Spine2"),p:LookupBone("ValveBiped.Bip01_Head1")
        local spine=si and p:GetBoneMatrix(si)
        local head=hi and p:GetBoneMatrix(hi)
        if not spine or not head then return end
        local base=Angle(0,look.y,0)
        local chest=spine:GetTranslation()
        local low=chest+base:Forward()*(12.5+swing*.4)+base:Right()*(1.2+swing*.7)+base:Up()*(-5.5-bob*1.5-run*2)
        local high=head:GetTranslation()+look:Forward()*8.2+look:Up()*2.3
        pos=LerpVector(raise,low,high)+base:Forward()*arc*2.5
        -- Vers la hanche droite, en passant devant puis à l'extérieur du torse.
        local function at(fwd,right,up) return chest+base:Forward()*fwd+base:Right()*right+base:Up()*up end
        pos=curve(carry(stowed),pos,at(13,11,-10),at(-1.5,9.5,-14.5))
        ang=LerpAngle(raise,Angle(32+run*12,look.y+4,swing*3),look)
        ang=LerpAngle(carry(stowed),ang,Angle(100,look.y,0))
    end
    return pos,ang,press(w),stowed
end

-- Pose de repos du squelette commun aux personnages (rotation de chaque os dans le repère de son parent).
local REST={
    {clavicle=Angle(73.7,169.0,-95.2),upper=Angle(-0.7,-33.6,93.6),fore=Angle(0.0,-3.5,-0.0),hand=Angle(6.1,2.5,-89.7),
        fingers={[0]={Angle(38.6,-45.5,70.0),Angle(-0.0,13.1,0.0),Angle(-0.0,20.8,-0.0)},[1]={Angle(2.2,-30.5,-20.3),Angle(-0.4,-20.8,-0.0),Angle(-0.2,-14.0,-0.0)},[2]={Angle(-1.5,-33.7,-4.9),Angle(-0.5,-21.0,-0.0),Angle(-0.3,-12.4,0.0)},[3]={Angle(-4.5,-46.4,8.6),Angle(0.0,-14.2,0.0),Angle(0.0,-24.7,0.0)},[4]={Angle(-9.1,-50.4,26.7),Angle(0.0,-25.2,0.0),Angle(0.0,-14.0,0.0)}}},
    {clavicle=Angle(-73.7,169.0,91.1),upper=Angle(3.0,-33.5,-90.2),fore=Angle(-0.0,-3.5,-0.0),hand=Angle(-6.1,2.5,90.1),
        fingers={[0]={Angle(-38.9,-45.2,-70.1),Angle(-0.0,13.1,0.0),Angle(-0.0,20.8,0.0)},[1]={Angle(-2.4,-30.5,20.3),Angle(0.2,-20.8,-0.0),Angle(0.1,-14.0,-0.0)},[2]={Angle(1.3,-33.7,4.9),Angle(0.3,-21.0,0.0),Angle(0.2,-12.4,0.0)},[3]={Angle(4.2,-46.5,-8.7),Angle(-0.0,-14.2,0.0),Angle(0.0,-24.7,0.0)},[4]={Angle(8.7,-50.4,-26.8),Angle(0.0,-25.2,0.0),Angle(0.0,-14.0,0.0)}}},
}

-- Os de chaque bras, une fois par modèle : ceux qui suivent un segment sans être animés ici
-- (avant-bras, poignet, tissu) doivent bouger avec lui, sinon la peau s'étire en ruban.
local rigs={}
local function rig(ent)
    local name=ent:GetModel()
    if rigs[name]~=nil then return rigs[name] end
    local r={}
    for _,side in ipairs({"R","L"}) do
        local prefix="ValveBiped.Bip01_"..side.."_"
        local s={upper=ent:LookupBone(prefix.."UpperArm"),fore=ent:LookupBone(prefix.."Forearm"),hand=ent:LookupBone(prefix.."Hand"),
            clavicle=ent:LookupBone(prefix.."Clavicle"),shoulder=ent:LookupBone(prefix.."Shoulder"),spine=ent:LookupBone("ValveBiped.Bip01_Spine4"),
            follow={},fingers={}}
        if not s.upper or not s.fore or not s.hand then rigs[name]=false return false end
        for i=0,ent:GetBoneCount()-1 do
            local bone=ent:GetBoneName(i)
            local finger,joint=bone:match("^"..prefix:gsub("%.","%%.").."Finger(%d)(%d?)$")
            if finger then
                s.fingers[#s.fingers+1]={id=i,parent=ent:GetBoneParent(i),finger=tonumber(finger),joint=tonumber(joint) or 0}
            elseif i~=s.upper and i~=s.fore and i~=s.hand and i~=s.clavicle then
                local parent=ent:GetBoneParent(i)
                while parent and parent>=0 and parent~=s.upper and parent~=s.fore and parent~=s.hand and parent~=s.clavicle do parent=ent:GetBoneParent(parent) end
                if parent and parent>=0 then
                    s.follow[#s.follow+1]={id=i,parent=parent,helper=ent:GetBoneParent(i)==parent and bone:match("^"..prefix:gsub("%.","%%.").."(%a+)$"),
                        twist=parent==s.fore and (bone:find("Wrist",1,true) and 1 or bone:find("Ulna",1,true) and .5) or 0}
                end
            end
        end
        table.sort(s.fingers,function(a,b) return a.id<b.id end)
        r[#r+1]=s
    end
    rigs[name]=r
    return r
end

local function turn(m,dir)
    local a=m:GetAngles()
    local forward=a:Forward()
    dir=dir:GetNormalized()
    local axis=forward:Cross(dir)
    if axis:LengthSqr()>.00001 then
        axis:Normalize()
        a:RotateAroundAxis(axis,math.deg(math.acos(math.Clamp(forward:Dot(dir),-1,1))))
        m:SetAngles(a)
    end
end
local function roll(fore,hand)
    local up=(fore:GetInverseTR()*hand):GetUp()
    return math.deg(math.atan2(up.z,up.y))
end

local HELPERS={Shoulder=true,Trapezius=true,Bicep=true,Elbow=true,Ulna=true,Wrist=true}
-- Doigts refermés sur le dessus des tubes, pouces dessous : flexion par phalange.
local curl={[1]={34,38,24},[2]={38,40,26},[3]={42,42,28},[4]={44,44,30}}
local function joint(parent,offset,angle)
    local m=Matrix()
    m:SetTranslation(offset) m:SetAngles(angle)
    return parent*m
end
local function arms(ent,pos,ang,pressed,body,reference,raise,stowed)
    local r=rig(ent)
    if not r then return end
    local forward,right,up=ang:Forward(),ang:Right(),ang:Up()
    for index,s in ipairs(r) do
        local sign=index==1 and 1 or -1
        local free=index==2 and letgo(stowed) or 0
        local low=index==2 and free or stowed
        local upper,fore,hand=ent:GetBoneMatrix(s.upper),ent:GetBoneMatrix(s.fore),ent:GetBoneMatrix(s.hand)
        if not upper or not fore or not hand then return end
        local inverse={[s.upper]=upper:GetInverseTR(),[s.fore]=fore:GetInverseTR(),[s.hand]=hand:GetInverseTR()}
        local before=roll(fore,hand)
        local rest=REST[index]
        local clavicle=not reference and s.clavicle and s.spine and ent:GetBoneMatrix(s.clavicle)
        local spine=clavicle and ent:GetBoneMatrix(s.spine)
        if spine then
            -- La pose « camera » du jeu hausse les épaules et vrille le haut du bras : repartir du repos,
            -- la clavicule n'accompagne que légèrement le bras.
            inverse[s.clavicle]=clavicle:GetInverseTR()
            local offset=(inverse[s.clavicle]*upper):GetTranslation()
            clavicle=joint(spine,(spine:GetInverseTR()*clavicle):GetTranslation(),rest.clavicle)
            turn(clavicle,clavicle:GetForward()+body:Forward()*(.10+.10*raise)*(1-low)+body:Up()*.12*raise)
            local bone=inverse[s.upper]*fore
            local tip=(inverse[s.fore]*hand):GetTranslation()
            upper=joint(clavicle,offset,rest.upper)
            fore=joint(upper,bone:GetTranslation(),rest.fore)
            hand=joint(fore,tip,rest.hand)
            before=roll(fore,hand)
        end
        local shoulder=upper:GetTranslation()
        local len1=shoulder:Distance(fore:GetTranslation())
        local len2=fore:GetTranslation():Distance(hand:GetTranslation())
        -- Paume sur le côté du tube (axe -Y de la main), doigts vers le haut et l'avant.
        local wrist=pos+right*sign*4.35-forward*2.9-up*2.7
        local fingers=(up*.80+forward*.58-right*sign*.10):GetNormalized()
        local back=(right*sign+up*.12):GetNormalized()
        back=(back-fingers*back:Dot(fingers)):GetNormalized()
        if free>0 then
            -- La main gauche s'ouvre, s'écarte du torse et retombe le long du corps.
            local side,front,top=body:Right()*sign,body:Forward(),body:Up()
            wrist=curve(free,wrist,shoulder+side*(reference and 7.5 or 6)+front*(reference and 15 or 12)-top*(reference and 9 or 13),shoulder+side*3+front*2.5-top*(len1+len2)*.91)
            fingers=LerpVector(free,fingers,front*.22-top-side*.06):GetNormalized()
            back=LerpVector(free,back,side+front*.35)
            back=(back-fingers*back:Dot(fingers)):GetNormalized()
        end
        local orient=fingers:AngleEx(fingers:Cross(back))
        local axis=(wrist-shoulder):GetNormalized()
        local d=math.Clamp(shoulder:Distance(wrist),math.abs(len1-len2)+.01,len1+len2-.05)
        local pole=reference and body:Right()*sign*1.5-body:Up()*.7-body:Forward()*.2 or body:Right()*sign*.42-body:Up()-body:Forward()*.4
        if low>0 and not reference then pole=LerpVector(low,pole:GetNormalized(),body:Right()*sign*.28-body:Forward()) end
        pole=(pole-axis*pole:Dot(axis)):GetNormalized()
        local x=(len1*len1-len2*len2+d*d)/(2*d)
        local elbow=shoulder+axis*x+pole*math.sqrt(math.max(0,len1*len1-x*x))
        turn(upper,elbow-shoulder)
        local spin=0
        if spine then
            -- Pli du coude : une partie seulement de la rotation passe par le haut du bras.
            local bend=upper:GetInverseTR()*(elbow+(wrist-elbow):GetNormalized())
            spin=math.deg(math.atan2(-bend.z,-bend.y))
            -- Avec un os d'épaule, la peau du haut ne suit pas cette rotation : elle peut être complète.
            spin=s.shoulder and math.Clamp(spin,-85,85) or math.Clamp(spin*.4,-32,32)
            local a=upper:GetAngles()
            a:RotateAroundAxis(upper:GetForward(),-spin)
            upper:SetAngles(a)
            fore=joint(upper,Vector(len1,0,0),rest.fore)
        end
        turn(fore,wrist-elbow)
        fore:SetTranslation(elbow)
        hand:SetTranslation(shoulder+axis*d)
        hand:SetAngles(orient)
        local twist=math.AngleDifference(roll(fore,hand),before)
        local moved={[s.upper]=upper,[s.fore]=fore,[s.hand]=hand}
        if spine then moved[s.clavicle]=clavicle end
        for _,bone in ipairs(s.follow) do
            local m=ent:GetBoneMatrix(bone.id)
            if m and moved[bone.parent] then
                local offset=inverse[bone.parent]*m
                if spine and HELPERS[bone.helper] then
                    -- Os calculés par le moteur pour la pose d'origine : à refaire pour la nouvelle.
                    local angle=Angle(0,0,0)
                    if bone.helper=="Shoulder" then angle.r=spin elseif bone.helper=="Bicep" then angle.r=spin*.5
                    end
                    m=joint(moved[bone.parent],offset:GetTranslation(),angle)
                else m=moved[bone.parent]*offset end
                if bone.twist~=0 then
                    local a=m:GetAngles()
                    a:RotateAroundAxis(fore:GetForward(),twist*bone.twist)
                    m:SetAngles(a)
                end
                ent:SetBoneMatrix(bone.id,m)
            end
        end
        for _,bone in ipairs(s.fingers) do
            local m,parent=ent:GetBoneMatrix(bone.id),moved[bone.parent]
            if m and parent then
                inverse[bone.id]=m:GetInverseTR()
                m=inverse[bone.parent]*m
                local open=spine and rest.fingers[bone.finger] and rest.fingers[bone.finger][bone.joint+1]
                m=open and joint(parent,m:GetTranslation(),open) or parent*m
                local bend=(curl[bone.finger] or {})[bone.joint+1] or 0
                if not reference and not spine then bend=bend*.55 end
                bend=bend*(1-.62*free)
                if index==1 and bone.finger==1 then bend=bend-(bone.joint==0 and 12 or 0)+pressed*16 end
                if bone.finger==0 then
                    -- Pouce couché sous le tube, vers l'intérieur
                    local thumb=bone.joint==0 and forward*.45-right*sign*.80-up*.18 or forward*.62-right*sign*.76+up*.10*bone.joint
                    turn(m,free>0 and LerpVector(free,thumb:GetNormalized(),m:GetForward()) or thumb)
                else m:Rotate(Angle(0,-bend,0)) end
                ent:SetBoneMatrix(bone.id,m)
                moved[bone.id]=m
            end
        end
        if spine then ent:SetBoneMatrix(s.clavicle,clavicle) end
        ent:SetBoneMatrix(s.upper,upper) ent:SetBoneMatrix(s.fore,fore) ent:SetBoneMatrix(s.hand,hand)
    end
end

-- Fin du geste : la main droite tient déjà l'arme suivante, la gauche la rejoint au lieu d'y sauter.
local BLEND=.22
local function chain(r)
    if r.chain then return r.chain end
    local t={}
    for _,s in ipairs({r[2]}) do
        for _,id in ipairs({s.clavicle or s.upper,s.upper,s.fore,s.hand}) do t[id]=true end
        for _,list in ipairs({s.follow,s.fingers}) do for _,bone in ipairs(list) do t[bone.id]=true end end
    end
    r.chain=table.GetKeys(t)
    table.sort(r.chain)
    return r.chain
end
local function locals(p,r)
    local out={}
    for _,id in ipairs(chain(r)) do
        local m,parent=p:GetBoneMatrix(id),p:GetBoneMatrix(p:GetBoneParent(id))
        if m and parent then out[id]=parent:GetInverseTR()*m end
    end
    return out
end
local function fade(p,last)
    local t=smooth((CurTime()-last.at)/BLEND)
    if t>=1 or t<0 or last.model~=p:GetModel() or not p:Alive() or p:InVehicle() then p.MRPLaserPose=nil return end
    local r=rig(p)
    if not r then return end
    p:SetupBones()
    local now=locals(p,r)
    for _,id in ipairs(chain(r)) do
        local a,b,parent=last.pose[id],now[id],p:GetBoneMatrix(p:GetBoneParent(id))
        if a and b and parent then
            local m=Matrix()
            m:SetTranslation(LerpVector(t,a:GetTranslation(),b:GetTranslation()))
            local forward=LerpVector(t,a:GetForward(),b:GetForward())
            if forward:LengthSqr()<.01 then forward=b:GetForward() end
            m:SetAngles(forward:GetNormalized():AngleEx(LerpVector(t,a:GetUp(),b:GetUp())))
            p:SetBoneMatrix(id,parent*m)
        end
    end
end
hook.Add("PrePlayerDraw","MRPLaserGrip",function(p)
    local w=p:GetActiveWeapon()
    if not IsValid(w) or w:GetClass()~="weapon_marnal_laser" or not w.Stowed or p:InVehicle() then
        if p.MRPLaserPose then fade(p,p.MRPLaserPose) end
        return
    end
    p:SetupBones()
    local pos,ang,pressed,stowed=pose(w,p,false)
    if not pos then return end
    arms(p,pos,ang,pressed,Angle(0,p:EyeAngles().y,0),false,smooth(w:Raise()),stowed)
    local r=w:GetHolsterAt()>0 and rig(p)
    p.MRPLaserPose=r and {at=CurTime(),model=p:GetModel(),pose=locals(p,r)} or nil
end)
function SWEP:DrawWorldModel(flags)
    local p=self:GetOwner()
    if not IsValid(p) then self:DrawModel(flags) return end
    local pos,ang,_,stowed=pose(self,p,false)
    if not pos then self:DrawModel(flags) return end
    if stowed>.97 then return end -- dans la sacoche, contre la hanche
    self:SetRenderOrigin(pos) self:SetRenderAngles(ang)
    self:SetupBones() self:DrawModel(flags)
    self:SetRenderOrigin() self:SetRenderAngles()
end

local function held(model)
    local e=ClientsideModel(model,RENDERGROUP_OPAQUE)
    if IsValid(e) then e:SetNoDraw(true) end
    return e
end
-- Mains de la tenue portée : même modèle, même peau et mêmes réglages que pour les autres armes.
local function gloves(w,p)
    local source=p:GetHands()
    local model=IsValid(source) and source:GetModel() or "models/weapons/c_arms_citizen.mdl"
    local g=w.Grip
    if not IsValid(g) or w.GripModel~=model then
        if IsValid(g) then g:Remove() end
        g=held(model)
        w.Grip,w.GripModel,w.NextLook=g,model,0
    end
    if IsValid(g) and IsValid(source) and (w.NextLook or 0)<=RealTime() then
        w.NextLook=RealTime()+.5
        g:SetSkin(source:GetSkin())
        for i=0,source:GetNumBodyGroups()-1 do g:SetBodygroup(i,source:GetBodygroup(i)) end
        g:SetMaterial(source:GetMaterial())
        for i=0,#source:GetMaterials()-1 do g:SetSubMaterial(i,source:GetSubMaterial(i)) end
    end
    return g
end
function SWEP:PostDrawViewModel(vm,wep,p)
    if self:Raise()>=1 or not self.Stowed then return end
    if not IsValid(self.HeldModel) then
        self.HeldModel=held(self.WorldModel)
        if not IsValid(self.HeldModel) then return end
    end
    local pos,ang,pressed,stowed=pose(self,p,true)
    local view=EyeAngles()
    local g=gloves(self,p)
    if IsValid(g) then
        g:SetAngles(view)
        g:SetPos(EyePos()-view:Up()*64.5-view:Forward()*3)
        g:InvalidateBoneCache() g:SetupBones()
        arms(g,pos,ang,pressed,view,true,0,stowed)
        g:DrawModel()
    end
    self.HeldModel:SetPos(pos) self.HeldModel:SetAngles(ang)
    self.HeldModel:SetupBones() self.HeldModel:DrawModel()
end

-- Black everywhere outside the two overlapping eyepiece circles, drawn as horizontal strips
local function eyepieces(w, h)
    local r = h * 0.46
    local off = r * 0.6
    local cy = h / 2
    local left, right = w / 2 - off, w / 2 + off
    surface.SetDrawColor(0, 0, 0, 255)
    for y = 0, h - 1, 2 do
        local dy = y + 1 - cy
        if math.abs(dy) >= r then
            surface.DrawRect(0, y, w, 2)
        else
            local half = math.sqrt(r * r - dy * dy)
            surface.DrawRect(0, y, math.ceil(left - half), 2)
            surface.DrawRect(math.floor(right + half), y, w, 2)
            if left + half < right - half then
                surface.DrawRect(math.floor(left + half), y, math.ceil(right - half - left - half), 2)
            end
        end
    end
end

local function reticle(w, h)
    local cx, cy = w / 2, h / 2
    local s = h / 1080
    surface.SetDrawColor(C_RET)
    -- Mil scale: a tick every 5 mils across, longer every 10, with the aiming box in the middle
    for i = -10, 10 do
        if i ~= 0 then
            local x = cx + i * 22 * s
            local len = (i % 2 == 0 and 14 or 7) * s
            surface.DrawLine(x, cy - len, x, cy + len)
        end
    end
    surface.DrawLine(cx - 230 * s, cy, cx - 16 * s, cy)
    surface.DrawLine(cx + 16 * s, cy, cx + 230 * s, cy)
    for i = 1, 5 do
        local y = cy + i * 22 * s
        surface.DrawLine(cx - (i % 2 == 0 and 14 or 7) * s, y, cx + (i % 2 == 0 and 14 or 7) * s, y)
    end
    surface.DrawLine(cx, cy + 16 * s, cx, cy + 130 * s)
    surface.DrawOutlinedRect(cx - 9 * s, cy - 9 * s, 19 * s, 19 * s, 2)
end

function SWEP:DrawLookThrough(w, h)
    eyepieces(w, h)
    reticle(w, h)
    local cx, cy = w / 2, h / 2
    local at = self.MeasureTime or 0
    local y = cy + h * 0.27
    if at > 0 and CurTime() < at + 0.25 then
        draw.SimpleText(L("LASER"), "MRPLRFBig", cx, cy - h * 0.2, C_LED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    if at > 0 and not self.MeasureOK then
        draw.SimpleText(L("NON TRANSMIS"), "MRPLRFBig", cx, y, C_LED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local reason = MarnalLaser.Reasons and MarnalLaser.Reasons[self.MeasureReason or 0]
        if reason then draw.SimpleText(reason, "MRPLRF", cx, y + 38, C_LED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
    elseif at > 0 then
        local pos, from = self.MeasurePos, self.MeasureFrom
        draw.SimpleText(H.GridText(pos), "MRPLRFBig", cx, y, C_LED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local line = string.format(L("DIST %5.0f m"), from:Distance(pos) / H.M) .. "   " .. string.format(L("AZ %05.1f"), azimuth(pos - from))
            .. "   " .. string.format(L("H %+.0f m"), (pos.z - from.z) / H.M)
        draw.SimpleText(line, "MRPLRF", cx, y + 38, C_LED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    draw.SimpleText(string.format("%dx   " .. L("AZ %05.1f"), MAGS[self.Level or 1], azimuth(LocalPlayer():GetAimVector())), "MRPLRF", cx, cy - h * 0.3, C_LED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleTextOutlined(L("Molette : zoom   •   Clic gauche : marquer / maintenir sur un LVS   •   R : effacer"), "MRPLRFSmall", cx, h - 30, Color(220, 220, 210), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0))
end

function SWEP:DrawHUD()
    if LocalPlayer():InVehicle() or LocalPlayer():ShouldDrawLocalPlayer() then return end
    local w, h = ScrW(), ScrH()
    local raise = self:Raise()
    if raise >= 1 then
        self:DrawLookThrough(w, h)
        -- L'image de l'optique s'ouvre depuis le noir.
        self.ViewAt = self.ViewAt or CurTime()
        local dark = 1 - (CurTime() - self.ViewAt) / .16
        if dark > 0 then
            surface.SetDrawColor(0, 0, 0, dark * 255)
            surface.DrawRect(0, 0, w, h)
        end
        return
    end
    self.ViewAt = nil
    -- The last bit of the raise closes to black, as the eyecups come up to the face
    if raise > 0.45 then
        surface.SetDrawColor(0, 0, 0, math.min((raise - 0.45) / 0.4, 1) * 255)
        surface.DrawRect(0, 0, w, h)
        return
    end
    -- Rappel des touches sous la boussole, à l'écart des mains, quelques secondes.
    local alpha = math.Clamp(8 - (CurTime() - math.max(self:GetDeployAt(), self:GetLookAt())), 0, 1) * (raise > 0 and 0 or 255)
    if alpha > 0 then
        draw.SimpleTextOutlined(L("Clic droit : viser   •   R : effacer la marque"), "MRPLRFSmall", w / 2, h * .085, Color(220, 220, 210, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, alpha))
    end
end

