-- oink.industries
-- lua source: addons/marnal_physblood/lua/ghm_physblood/cl_blades.lua
--[[ ============================================================================
  GHM PhysBlood  -  (c) 2026 Yosuf Nikchighamsari.  All rights reserved.

  This file is part of the published Garry's Mod addon "GHM PhysBlood".
  You are free to install and play with it in Garry's Mod.

  You may NOT decompile, deobfuscate, copy, re-pack, re-upload, resell, or
  redistribute this addon or any part of it, in any form, without the written
  permission of the author. Only the author holds the right to decompile or
  modify this source.

  If you want to use part of this in your own work, ask first.
============================================================================ ]]
local G=GHMPB
G.Blades=G.Blades or{ }local B=G.Blades
local U=G.U
B.list=B.list or{ }B.stats=B.stats or{loads=0,cast=0,drips=0}local SHARP_WORDS= { "knife" , "sword" , "katana" , "machete" , "axe" , "blade" , "dagger" , "bayonet" , "sabre" , "saber" , "cleaver" ,
"scythe" , "spear" , "claw" , "razor" , "glaive" , "halberd" , "kukri" , "karambit" , "tanto" , "wakizashi" , "longsword" , "rapier" }local BLUNT_WORDS= { "crowbar" , "bat" , "pipe" , "hammer" , "stunstick" , "shovel" , "club" , "mace" , "wrench" , "baton" , "fists" ,
"stick" , "pan" , "plank" , "sledge" , "tonfa" , "nightstick" , "golf" , "brick" }local HAND_BONES= { "ValveBiped.Bip01_R_Hand" , "ValveBiped.Bip01_R_Finger1" , "ValveBiped.Bip01_R_Forearm" , "R_Hand" , "hand_R" ,
"Bip01 R Hand" , "ValveBiped.Bip01_L_Hand" }local function Amount( )local cv=G.cv.blades
return cv and cv:GetFloat( )or 1
end
local function HasWord(s,words)s=string.lower(s or"" )for _,w in ipairs(words)do if string.find(s,w,1,true)then return true end end
return false
end
function B.Kind(attacker,dmgtype)local sharp=bit.band(dmgtype or 0,DMG_SLASH) ~=0
local wep=IsValid(attacker)and attacker.GetActiveWeapon and attacker:GetActiveWeapon( )if IsValid(wep)then
local cls=wep:GetClass( ) .. " " .. (wep.PrintName or"" )if HasWord(cls,SHARP_WORDS)then sharp=true elseif HasWord(cls,BLUNT_WORDS)then sharp=false end
end
return sharp
end
local MELEE_HOLD= {melee=true,melee2=true,knife=true,fist=true}function B.IsMelee(ent)local wep=IsValid(ent)and ent.GetActiveWeapon and ent:GetActiveWeapon( )if not IsValid(wep)then return false end
local ht=wep.GetHoldType and wep:GetHoldType( )or""if MELEE_HOLD[ht]then return true end
local cls=wep:GetClass( )return HasWord(cls,SHARP_WORDS)or HasWord(cls,BLUNT_WORDS)end
local boneCache=setmetatable( { } , {__mode= "k" } )local function HandBone(ent)local mdl=ent:GetModel( )or""local c=boneCache[ent]if c and c.mdl==mdl then return c.bone end
local bone
for _,name in ipairs(HAND_BONES)do
local b=ent:LookupBone(name)if b then bone=b break end
end
boneCache[ent] = {mdl=mdl,bone=bone or false}return bone or false
end
local function FirstPerson(ent)return ent==LocalPlayer( )and not ent:ShouldDrawLocalPlayer( )end
function B.TipPos(ent,st)if not IsValid(ent)then return nil end
local src=ent
if FirstPerson(ent)then
local vm=ent:GetViewModel( )if IsValid(vm)then src=vm end
end
local bone=HandBone(src)local pos
if bone then
local m=src:GetBoneMatrix(bone)if m then pos=m:GetTranslation( )end
end
if not pos then
if src~=ent then
local eye,ang=ent:EyePos( ) ,ent:EyeAngles( )pos=eye+ang:Forward( ) *18+ang:Right( ) *6-ang:Up( ) *8
else
pos=ent:WorldSpaceCenter( ) +ent:GetForward( ) *14
end
end
return pos,src~=ent
end
local function State(ent)local st=B.list[ent]if not st then
st= {load=0,sharp=true,t=CurTime( ) ,castAcc=0,dripT=0,vel=Vector(0,0,0) ,speed=0}B.list[ent] =st
end
return st
end
function B.Load(attacker,S,btype,dmgtype,siteML,oxy)if Amount( ) <=0 or not IsValid(attacker)then return end
local st=State(attacker)local sharp=B.Kind(attacker,dmgtype)st.sharp=sharp
local base=sharp and U.RandRange(250,700)or U.RandRange(350,1000)local add=base*math.Clamp(S or 1,0.3,2.5) * (1+math.min(siteML or 0,3) *0.6) *Amount( )st.load=math.min(st.load+add,sharp and 2500 or 4000)st.btype,st.oxy=btype or st.btype or 0,oxy or 0.8
st.t=CurTime( )st.loadT=CurTime( )B.stats.loads=B.stats.loads+1
end
function B.Sweep(attacker)local st=IsValid(attacker)and B.list[attacker]if st and st.speed>120 and CurTime( ) - (st.velT or 0) <0.25 then return st.vel/st.speed end
return nil
end
local function Spawn(st,owner,pos,vel,dmm)G.Particles.Spawn( {pos=pos,vel=vel,r=dmm*0.5,owner=owner,oxy=st.oxy or 0.8,btype=st.btype or 0,spin=U.RandRange( -30,30) ,stretch=1,ownerGrace=0.35} )end
local CAST_V0=170
local DRIP_V=70
local LEVER=1.45
local CLOT_TAU=75
local function Step(ent,st,now,dt)local Fo=G.Forensic
local pos,fp=B.TipPos(ent,nil)if not pos then return false end
if st.last and dt>0 then
local v= (pos-st.last) /dt
if v:LengthSqr( ) <4000*4000 then
local k=math.min(dt/0.04,1)st.vel=st.vel+ (v-st.vel) *k
st.speed=st.vel:Length( )st.velT=now
end
end
st.last=pos
if st.load<=1 then return true end
local fluid=math.exp( - (now- (st.loadT or now) ) / (CLOT_TAU*G.ClotScale( ) ) )if fluid<0.05 then st.load=0 return true end
local owner=ent
local sp=st.speed
if sp>CAST_V0 then
local x= (sp-CAST_V0) /450
local rate=st.load* (st.sharp and 3.2 or 2.2) *x*x*fluid
st.castAcc=st.castAcc+rate*dt
local dir=st.vel/sp
local dmmK=st.sharp and 0.6 or 1.0
local guard=0
while guard<6 do
local dmm=Fo and Fo.Diameter( "castoff" ,dmmK)or U.RandRange(1.2,2.6) *dmmK
local v=Fo and Fo.Volume(dmm)or 0.5236*dmm*dmm*dmm
if st.castAcc<v or st.load<v then break end
guard=guard+1
st.castAcc=st.castAcc-v
st.load=st.load-v
local along=U.RandRange(0,st.sharp and 9 or 7)local jit=VectorRand( ) * (st.sharp and 0.03 or 0.07)local vel= (dir+jit) :GetNormalized( ) *sp*LEVER*U.RandRange(0.85,1.1) + (ent:GetVelocity( ) * (fp and 0 or 0.5) )Spawn(st,owner,pos+dir*along*0.25,vel,dmm)B.stats.cast=B.stats.cast+1
end
st.dripT=now+0.25
elseif sp<DRIP_V and now>=st.dripT and st.load>12 then
local dmm=Fo and Fo.Diameter( "drip" ,st.sharp and 0.75 or 0.95)or 3.6
local v=math.min(Fo and Fo.Volume(dmm)or 25,st.load)st.load=st.load-v
local vel=st.vel*0.9+Vector(0,0, -6)Spawn(st,owner,pos-Vector(0,0,1.5) ,vel, (v/0.5236) ^ (1/3) )B.stats.drips=B.stats.drips+1
local wet=math.Clamp(st.load/ (st.sharp and 600 or 900) ,0.05,1) *fluid
st.dripT=now+U.RandRange(0.6,1.4) /math.max(wet,0.12)end
return true
end
local nextScan=0
hook.Add( "Think" , "ghmpb_blades" ,function( )if not G.cv or not G.cv.enable:GetBool( )or Amount( ) <=0 then return end
local now=CurTime( )local dt=FrameTime( )if dt<=0 then return end
if now>=nextScan then
nextScan=now+0.5
local lp=LocalPlayer( )if IsValid(lp)and lp:Alive( )and B.IsMelee(lp)then State(lp)end
end
for ent,st in pairs(B.list)do
local keep=IsValid(ent)and(not ent.Alive or ent:Alive( )or ent:IsNPC( ) )if keep then
local ok,alive=pcall(Step,ent,st,now,dt)keep=ok and alive
if keep and st.load<=1 and now-st.t>5 and not B.IsMelee(ent)then keep=false end
end
if not keep then B.list[ent] =nil end
end
end)function B.Clear( )B.list= { }end
function B.Describe( )local n,load=0,0
for _,st in pairs(B.list)do n=n+1 load=load+st.load end
return string.format( "blades: %d tracked, %.0f mm3 on weapons, loads %d, cast-off drops %d, drips %d" ,n,load,B.stats.loads,B.stats.cast,B.stats.drips)end

