-- oink.industries
-- lua source: addons/marnal_miradors/lua/miradors/visuel.lua
-- Deux segments rigides par bras. Le coude suit son plan de flexion animé.
local function rotateChain(m,root,from,to)
 local mat=m:GetBoneMatrix(root)
 local anchor=mat:GetTranslation()
 local a,b=(from-anchor):GetNormalized(),(to-anchor):GetNormalized()
 local axis=a:Cross(b)
 local sn=axis:Length()
 if sn<.0001 then return end
 axis:Normalize()
 local cs=math.Clamp(a:Dot(b),-1,1)
 local function turn(v) return v*cs+axis:Cross(v)*sn+axis*(axis:Dot(v)*(1-cs)) end
 local function apply(id)
  local x=m:GetBoneMatrix(id)
  if not x then return end
  x:SetTranslation(anchor+turn(x:GetTranslation()-anchor))
  x:SetForward(turn(x:GetForward()))
  x:SetRight(turn(x:GetRight()))
  x:SetUp(turn(x:GetUp()))
  m:SetBoneMatrix(id,x)
  for _,child in ipairs(m:GetChildBones(id)) do apply(child) end
 end
 apply(root)
end
local function grip(m,side,goal,aim)
 local function find(name) return m:LookupBone("ValveBiped.Bip01_"..side.."_"..name) end
 local arm,elbow,hand=find("UpperArm"),find("Forearm"),find("Hand")
 if not (arm and elbow and hand) then return end
 local function pos(i) return m:GetBoneMatrix(i):GetTranslation() end
 local a,b,c=pos(arm),pos(elbow),pos(hand)
 local u,v=a:Distance(b),b:Distance(c)
 local dir=(goal-a):GetNormalized()
 local length=math.Clamp(goal:Distance(a),math.abs(u-v)+.01,u+v-.01)
 local along=(length*length+u*u-v*v)/(2*length)
 local perp=b-a-dir*(b-a):Dot(dir)
 perp:Normalize()
 local joint=a+dir*along+perp*math.sqrt(math.max(0,u*u-along*along))
 rotateChain(m,arm,b,joint)
 rotateChain(m,elbow,pos(hand),goal)
 local finger=find("Finger2")
 if finger and m:GetBoneMatrix(finger) then
  local h=pos(hand)
  rotateChain(m,hand,pos(finger),h+aim:Forward()*4+aim:Right()*(side=="L" and 1 or -1))
 end
end
-- Mains sur les poignées de la M2, dans le repère de l'arme. Calculées sur les maillages : paume et doigts au contact, pouces vers la détente.
local HOLD={
 L={{"Hand",Vector(-29.23,3.76,6.89),Angle(0,0,0)},
  {"Finger0",Vector(-28.39,3.46,8.2),Angle(-38.59,-40.38,-72.22)},
  {"Finger01",Vector(-27.33,2.55,9.32),Angle(-12.34,-32.03,-75.92)},
  {"Finger02",Vector(-26.33,1.93,9.57),Angle(18.11,-24.17,-75.49)},
  {"Finger1",Vector(-24.96,3.57,8.2),Angle(-1.14,-41.57,1.27)},
  {"Finger11",Vector(-23.98,2.83,8.23),Angle(0.11,-77.35,1.7)},
  {"Finger12",Vector(-23.74,1.76,8.22),Angle(1.79,-146.34,0.41)},
  {"Finger2",Vector(-24.95,3.67,7.3),Angle(-0.98,-44.85,1.29)},
  {"Finger21",Vector(-24.04,2.86,7.32),Angle(0.25,-80.82,1.62)},
  {"Finger22",Vector(-23.84,1.66,7.31),Angle(1.74,-148.22,0.31)},
  {"Finger3",Vector(-24.89,3.5,6.42),Angle(-0.8,-45.97,1.49)},
  {"Finger31",Vector(-24.12,2.79,6.48),Angle(0.28,-75.15,1.69)},
  {"Finger32",Vector(-23.82,1.64,6.47),Angle(2.08,-154.84,-0.19)},
  {"Finger4",Vector(-24.97,3.31,5.7),Angle(-1.57,-35.29,1.09)},
  {"Finger41",Vector(-24.32,2.81,5.73),Angle(-0.34,-62.55,1.69)},
  {"Finger42",Vector(-23.98,2.17,5.73),Angle(1.81,-138.56,0.6)}},
 R={{"Hand",Vector(-29.23,-3.41,6.91),Angle(0,0,-180)},
  {"Finger0",Vector(-28.39,-3.1,8.22),Angle(-39.59,34.87,-104.3)},
  {"Finger01",Vector(-27.26,-2.31,9.36),Angle(-12.55,27.93,-101.15)},
  {"Finger02",Vector(-26.22,-1.76,9.62),Angle(18.41,21.5,-101.52)},
  {"Finger1",Vector(-24.97,-3.2,8.22),Angle(-1.45,41.59,178.95)},
  {"Finger11",Vector(-23.98,-2.46,8.26),Angle(-0.12,77.37,178.3)},
  {"Finger12",Vector(-23.74,-1.39,8.26),Angle(1.68,137.35,179.14)},
  {"Finger2",Vector(-24.96,-3.3,7.32),Angle(-0.63,44.86,178.14)},
  {"Finger21",Vector(-24.03,-2.5,7.33),Angle(1.02,80.82,178.12)},
  {"Finger22",Vector(-23.84,-1.3,7.31),Angle(2.36,139.23,179.97)},
  {"Finger3",Vector(-24.9,-3.14,6.43),Angle(-0.74,44.09,178.12)},
  {"Finger31",Vector(-24.09,-2.48,6.5),Angle(0.61,73.26,177.99)},
  {"Finger32",Vector(-23.74,-1.33,6.49),Angle(2.61,143.95,-179.89)},
  {"Finger4",Vector(-24.98,-2.96,5.68),Angle(-1.15,39.39,178.57)},
  {"Finger41",Vector(-24.26,-2.53,5.74),Angle(0.21,63.02,178.23)},
  {"Finger42",Vector(-23.93,-1.88,5.74),Angle(2.05,131.06,179.65)}},
}
-- Place un os et entraîne tout ce qui en dépend.
local function place(m,id,new)
 local old=m:GetBoneMatrix(id)
 if not old then return end
 local move=new*old:GetInverseTR()
 local function apply(k)
  local x=m:GetBoneMatrix(k)
  if not x then return end
  m:SetBoneMatrix(k,move*x)
  for _,child in ipairs(m:GetChildBones(k)) do apply(child) end
 end
 apply(id)
end
-- Repère d'un os : x le long de l'os, z au plus près de l'axe demandé.
local function frame(pos,x,z)
 z=(z-x*z:Dot(x)):GetNormalized()
 local f=Matrix()
 f:SetForward(x) f:SetRight(x:Cross(z)) f:SetUp(z) f:SetTranslation(pos)
 return f
end
-- Bras du tireur de M2 : la main est fixée à la poignée, le coude part vers l'extérieur et le bas.
local function hold(m,side,gun,yaw,shift)
 local function find(name) return m:LookupBone("ValveBiped.Bip01_"..side.."_"..name) end
 local arm,elbow,hand=find("UpperArm"),find("Forearm"),find("Hand")
 if not (arm and elbow and hand) then return end
 local function pos(i) return m:GetBoneMatrix(i):GetTranslation() end
 local out=side=="L" and 1 or -1
 local a,b,c=pos(arm),pos(elbow),pos(hand)
 local u,v=a:Distance(b),b:Distance(c)
 gun=Matrix(gun)
 if shift then gun:Translate(Vector(shift.x,shift.y*out,shift.z)) end
 local grip=Matrix(gun)
 grip:Translate(HOLD[side][1][2]) grip:Rotate(HOLD[side][1][3])
 local goal=grip:GetTranslation()
 local dir=goal-a
 local length=math.Clamp(dir:Length(),math.abs(u-v)+.01,u+v-.05)
 dir:Normalize()
 local along=(length*length+u*u-v*v)/(2*length)
 local pole=yaw:Forward()*-.35-yaw:Right()*out-yaw:Up()
 pole=(pole-dir*pole:Dot(dir)):GetNormalized()
 local joint=a+dir*along+pole*math.sqrt(math.max(0,u*u-along*along))
 local x1,x2=(joint-a):GetNormalized(),(goal-joint):GetNormalized()
 local hinge=x2:Cross(x1):GetNormalized()
 place(m,arm,frame(a,x1,hinge))
 -- L'avant-bras prend la moitié de la rotation du poignet, pour que la manche ne se torde pas.
 local back=grip:GetRight()*-out
 back=(back-x2*back:Dot(x2)):GetNormalized()
 local twist=math.atan2(hinge:Cross(back):Dot(x2),hinge:Dot(back))*.5
 place(m,elbow,frame(joint,x2,hinge*math.cos(twist)+x2:Cross(hinge)*math.sin(twist)))
 for _,h in ipairs(HOLD[side]) do
  local id=find(h[1])
  if id then
   local at=Matrix(gun)
   at:Translate(h[2]) at:Rotate(h[3])
   place(m,id,at)
  end
 end
end
local D=MarnalMiradors
D.buildAT=false
local mg=include("miradors/affut.lua")
D.buildAT=true
local at=include("miradors/affut.lua")
local function model(path)
 local m=ClientsideModel("models/marnal/"..path..".mdl",RENDERGROUP_OPAQUE)
 if not IsValid(m) then return end
 m:SetNoDraw(true) m:DrawShadow(false)
 return m
end
-- DShK complète du pack, dans son propre repère : hauteur du pivot et recul de l'axe de pointage, écart entre ses poignées et celles de la M2.
local DS={yaw=39.94,back=-4.53,pitch=5.63,bore=5.67,foot=1.6,hands=Vector(2.13,.42,-1.89)}
local function dshk(s,b)
 local k=(s.origin.z-s.pos.z-DS.pitch-DS.bore)/(DS.foot+DS.yaw)
 local y,p,w=b:LookupBone("emp_yaw"),b:LookupBone("emp_pitch"),b:LookupBone("dshk_tripod_swivel")
 b:SetPos(s.pos+Vector(0,0,DS.foot*k)) b:SetAngles(Angle(0,s.yaw,0))
 -- Pieds seuls allongés dans leur axe vertical, comme sur les tours. La pièce suit le pointage par ses propres os.
 b:ManipulateBoneScale(0,Vector(1,1,k))
 b:ManipulateBonePosition(y,Vector(0,0,DS.yaw*(k-1)))
 b:ManipulateBoneAngles(y,Angle(0,math.AngleDifference(s.aim.y,s.yaw),0))
 b:ManipulateBoneAngles(p,Angle(s.aim.p,0,0))
 b:ManipulateBoneAngles(w,Angle(-s.aim.p,0,0))
 b:InvalidateBoneCache() b:SetupBones() b:DrawModel()
 local gun=Matrix()
 gun:SetTranslation(s.origin-Vector(0,0,DS.bore)+Angle(0,s.aim.y,0):Forward()*DS.back) gun:SetAngles(s.aim)
 return gun
end
local function spawn(s)
 local fr=s.side=="france"
 s.man=model(s.corps or fr and "tenue_trfr/infanterie/fr_ce_white_01" or "tenue_ru/ru_body_white_01")
 s.base=model("vehicules/rvb_emplacements/dshk_tripod")
 if not IsValid(s.man) or not IsValid(s.base) then return end
 local m=s.man
 for id,v in pairs(s.groupes or fr and {[3]=14,[4]=1,[7]=1,[8]=1,[9]=3,[10]=1,[11]=1} or {[6]=1,[10]=1,[11]=1,[12]=1,[13]=1,[14]=12}) do m:SetBodygroup(id,v) end
 m:ResetSequence(m:LookupSequence("idle_all_01"))
 m:SetPlaybackRate(0)
 for _,side in ipairs({"L","R"}) do
  for i=1,4 do for j=0,2 do
   local id=m:LookupBone("ValveBiped.Bip01_"..side.."_Finger"..i..(j==0 and "" or j))
   if id then m:ManipulateBoneAngles(id,Angle(0,j==0 and -18 or -44,0)) end
  end end
 end
 -- Transformation globale du seul trépied, dans son axe vertical local.
 s.base.pivotHeight=s.pivot
 if not s.dshk then
  local legs=Matrix()
  legs:Scale(Vector(1,1,s.pivot/41.50))
  s.base:EnableMatrix("RenderMultiply",legs)
  s.base:SetColor(Color(199,201,187))
 end
 if not s.at then
  s.shield=model("vehicules/rvb_emplacements/dshk_shield")
  if IsValid(s.shield) then s.shield:SetSubMaterial(0,"!mrp_affut_plaque") end
 end
 function s.base:AffutPoint(v) return LocalToWorld(v,angle_zero,s.pos+Vector(0,0,s.pivot),s.aim) end
end
local function clear(s)
 for _,key in ipairs({"base","man","shield"}) do
  local m=s[key]
  if IsValid(m) then
   if IsValid(m.Browning) then m.Browning:Remove() end
   if IsValid(m.Marder) then m.Marder:Remove() end
   m:Remove()
  end
  s[key]=nil s.target=nil s.shot=nil s.rot=nil
 end
end
local function draw(s)
 if not IsValid(s.man) or not IsValid(s.base) then clear(s) spawn(s) end
 if not IsValid(s.man) or not IsValid(s.base) then return end
 local a=s.target or Angle(0,s.yaw,0)
 local dt=CurTime()-(s.shot or -10)
 local kick=math.max(0,1-dt/(s.at and .45 or .14))
 if dt>1.3 then s.target=nil end
 s.rot=LerpAngle(math.Clamp(FrameTime()*18,0,1),s.rot or a,a)
 a=s.rot
 local yaw=Angle(0,a.y,0)
 s.aim=Angle(a.p-kick*(s.at and 1 or 2),a.y,0)
 local b=s.base
 local lourde=s.dshk and dshk(s,b)
 if not lourde then
  b:SetPos(s.pos+Vector(0,0,1.58*s.pivot/41.50)) b:SetAngles(Angle(0,s.yaw+(s.at and 48 or s.spin or 0),0)) b:SetupBones()
  if s.at then at(b,1) else mg(b,1) end
 end
 if IsValid(s.shield) then
  local p,r=b:AffutPoint(Vector(6,0,-.37))
  s.shield:SetPos(p) s.shield:SetAngles(r) s.shield:SetupBones() s.shield:DrawModel()
 end
 local m=s.man
 m:SetPos(s.pos-yaw:Forward()*(s.at and 14 or s.back)+yaw:Right()*(s.at and -10 or 0))
 m:SetAngles(yaw)
 m:SetCycle(CurTime()*.22%1)
 m:SetPoseParameter("aim_pitch",a.p)
 m:SetPoseParameter("aim_yaw",0)
 local spine=m:LookupBone("ValveBiped.Bip01_Spine2")
 if spine then m:ManipulateBoneAngles(spine,Angle(0,kick*(s.at and 6 or 3),0)) end
 m:InvalidateBoneCache() m:SetupBones()
 if EyePos():DistToSqr(s.pos)<1500^2 then
  if s.at then
   grip(m,"L",(b:AffutPoint(Vector(6,7,3))),s.aim)
   grip(m,"R",(b:AffutPoint(Vector(-3,2,8.5))),s.aim)
  else
   local gun=lourde or Matrix()
   if not lourde then gun:SetTranslation((b:AffutPoint(vector_origin))) gun:SetAngles(s.aim) end
   hold(m,"L",gun,yaw,lourde and DS.hands) hold(m,"R",gun,yaw,lourde and DS.hands)
  end
 end
 m:DrawModel()
end
-- Le serveur a reconnu la forme des tours : le client reprend son choix.
local function sync()
 local q=GetGlobalBool("MRP_Miradors_carrees",false)
 if q==D.square then return end
 for _,s in ipairs(D.posts) do if s.qx then clear(s) end end
 D.layout(q)
end
hook.Add("PostDrawOpaqueRenderables","MarnalMiradors",function(depth,sky,sky3)
 if depth or sky or sky3 then return end
 sync()
 
 for _,s in ipairs(D.posts) do
  if GetGlobalBool("MRP_Miradors_"..s.side,false) and EyePos():DistToSqr(s.pos)<(s.sol and 3500 or 6500)^2 then
   -- Au sol, rien n'est calculé quand le garde est derrière la caméra.
   if not s.sol or (s.origin-EyePos()):Dot(EyeAngles():Forward())>-90 then draw(s) end
  elseif s.base then clear(s) end
 end
end)
hook.Add("ShutDown","MarnalMiradors",function() for _,s in ipairs(D.posts) do clear(s) end end)
net.Receive("mrp_milan_lock",function()
 local v=net.ReadEntity()
 if not IsValid(v) or not LocalPlayer():InVehicle() then return end
 if LocalPlayer().lvsGetVehicle and LocalPlayer():lvsGetVehicle()==v then surface.PlaySound("buttons/blip1.wav") end
end)
-- Traçantes et impacts viennent du système de balles LVS, comme sur le Griffon. Ici : pointage, recul, flamme et départ.
net.Receive("mrp_mirador",function()
 local s=D.posts[net.ReadUInt(5)]
 local a=net.ReadAngle()
 sync()
 if not s or not GetGlobalBool("MRP_Miradors_"..s.side,false) then return end
 s.shot=CurTime()
 s.target=a
 if not s.at then s.rot=a end
 local fx=EffectData()
 fx:SetOrigin(s.origin+a:Forward()*(s.at and 25 or 39)) fx:SetNormal(a:Forward())
 util.Effect(s.at and "lvs_haubitze_muzzle" or "lvs_muzzle",fx)
end)
-- Sniper de base : détonation au mirador, entendue de loin.
net.Receive("mrp_base_sniper",function()
 local pos,n=net.ReadVector(),net.ReadUInt(3)
 local path=D.sniper.sounds[n]
 if not path then return end
 local dir=pos-EyePos()
 -- Au-delà de 60 m, la source est rapprochée dans la même direction pour rester audible.
 local d=dir:Length()
 sound.Play(path,d>3150 and EyePos()+dir*(3150/d) or pos,115,math.random(97,101),math.Clamp(1-d/30000,.35,1))
 local fx=EffectData()
 fx:SetOrigin(pos) fx:SetNormal(-dir:GetNormalized())
 util.Effect("lvs_muzzle",fx)
end)

