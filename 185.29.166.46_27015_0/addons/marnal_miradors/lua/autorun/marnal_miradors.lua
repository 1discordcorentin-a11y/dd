-- oink.industries
-- lua source: addons/marnal_miradors/lua/autorun/marnal_miradors.lua
if SERVER then AddCSLuaFile() AddCSLuaFile("miradors/visuel.lua") AddCSLuaFile("miradors/affut.lua") end
if (ParadoxMRP and ParadoxMRP.MapKey or game.GetMap)()~="rp_highland_marnalrp" then return end
local D={posts={},zones={},
 -- M2 : balles qui passent à côté au début de la rafale, cadence de la tourelle du Griffon, dégâts, dispersion
 near=3,cadence=.13,damage=42,spread=Vector(.004,.004,.004),
 -- M2 : pièces au plus par cible, temps de pointage, durée pendant laquelle une cible perdue de vue reste connue
 guns=3,react=.25,memory=10,
 -- MILAN : verrouillage avant le départ, rechargement, vitesse de croisière
 lock=1,reload=5,missileSpeed=5000,
 -- Marge en mètres, égale tout autour du contour des bases : M2 et Milan.
 margin=20,
 -- M2 tournées vers la cour des bases : false les retire toutes, sans autre changement
 courtyard=false,
 -- Sniper de base : on=false le retire. grace : riposte d'un défenseur tolérée, radius : cercle de capture épargné
 sniper={on=true,grace=10,radius=340,velocity=30000,
  outposts={Vector(-11520,10432,144),Vector(-3216,-1040,392),Vector(5856,4672,584),Vector(11248,-12080,16)},
  sounds={"tom/weapons/pgm_hecate2/c14_body_01.wav","tom/weapons/pgm_hecate2/c14_body_02.wav","tom/weapons/pgm_hecate2/c14_body_03.wav","tom/weapons/pgm_hecate2/c14_body_04.wav"}}}
MarnalMiradors=D
local sw,ne="russie","france"
-- Pixels de la carte F4 (15,33 u par pixel) : contour des bases, avant la marge.
D.zones[sw]={{75,1500},{206,1490},{342,1480},{494,1427},{615,1488},{736,1578},{804,1673},{777,1840},{796,1970},{632,1998},{317,2000},{262,2019},{132,2019},{92,1982},{65,1900}}
D.zones[ne]={{1300,48},{1939,25},{1980,77},{1985,401},{1930,504},{1750,535},{1612,606},{1532,536},{1440,506},{1320,513},{1250,440},{1240,274}}
-- Petite zone du sniper de base : 10 m autour du mur, 20 m devant les sorties.
D.sniperZones={
 [sw]={{{80,1619},{319,1619},{319,1585},{387,1585},{387,1619},{633,1619},{633,1802},{667,1802},{667,1910},{633,1910},{633,1985},{400,1985},{300,2000},{285,2016},{130,2016},{95,1970},{85,1750}}},
 [ne]={{{1434,50},{1434,132},{1400,132},{1400,201},{1434,201},{1434,434},{1752,434},{1752,468},{1821,468},{1821,434},{1970,434},{1976,90},{1935,40},{1740,40}}}}
function D.within(polys,p)
 local x,y=(p.x+15620)*2048/31400,(15900-p.y)*2048/31400
 for _,poly in ipairs(polys) do
  local inside,b=false,poly[#poly]
  for _,a in ipairs(poly) do
   if (a[2]>y)~=(b[2]>y) and x<(b[1]-a[1])*(y-a[2])/(b[2]-a[2])+a[1] then inside=not inside end
   b=a
  end
  if inside then return true end
 end
 return false
end
-- Zone des M2 et du Milan : le contour, ou moins de D.margin mètres d'un de ses côtés.
function D.inside(side,p)
 local poly=D.zones[side]
 if D.within({poly},p) then return true end
 local x,y,m=(p.x+15620)*2048/31400,(15900-p.y)*2048/31400,D.margin*52.5*2048/31400
 local b=poly[#poly]
 for _,a in ipairs(poly) do
  local dx,dy=a[1]-b[1],a[2]-b[2]
  local t=math.Clamp(((x-b[1])*dx+(y-b[2])*dy)/(dx*dx+dy*dy),0,1)
  if (x-b[1]-t*dx)^2+(y-b[2]-t*dy)^2<=m*m then return true end
  b=a
 end
 return false
end
-- Enceinte, en unités : face intérieure des murs construits, 2 m en retrait côté montagne. grace : secondes de répit après une apparition ou un changement de personnage.
D.enclosure={grace=10,zones={
 russie={{-9487,-14534},{-11020,-14764},{-11250,-15009},{-13627,-15009},{-14163,-14304},{-14317,-10931},{-14372,-9472},{-6448,-9472},{-6448,-14534}},
 france={{11058,15287},{14047,15287},{14676,14520},{14594,9792},{6920,9792},{6920,15154}},
}}
local function put(s,dx,dy,floor,height)
 s.pos=Vector(s.x+dx,s.y+dy,floor)
 s.pivot=height-(s.at and 10.438 or 7.08)
 s.origin=s.pos+Vector(0,0,height)
end
-- dx,dy : place sur la tour actuelle. qx,qy : place sur la tour française carrée de la nouvelle Highland.
local function tower(side,x,y)
 return function(dx,dy,yaw,arc,at,qx,qy)
  local id=#D.posts+1
  local s={id=id,side=side,x=x,y=y,dx=dx,dy=dy,qx=qx,qy=qy,yaw=yaw,arc=arc,at=at or false}
  D.posts[id]=s
  -- Recul du servant : assez pour que ses mains et ses manches ne touchent pas son visage.
  -- Sur les tours rondes, hors angles, le mur derrière lui ne laisse que 38.
  s.back=side==ne and dx*dy==0 and 38 or 42
  put(s,dx,dy,side==sw and 360 or 368,side==sw and 60 or 58)
 end
end
-- Tours françaises : rondes (carte du 18/12) ou carrées. Le garde-corps carré est plus haut, l'arme aussi.
D.square=false
function D.layout(square)
 D.square=square
 for _,s in ipairs(D.posts) do
  if s.qx then
   if square then put(s,s.qx,s.qy,368.25,64) s.back=42
    -- Trépied tourné pour que ses pieds ne touchent ni les tôles ni le tireur. L'arme et le tir n'en dépendent pas.
    s.spin=s.qx*s.qy==0 and 90 or 185
   else put(s,s.dx,s.dy,368,58) s.back=s.dx*s.dy==0 and 38 or 42 s.spin=nil end
   s.target=nil s.rot=nil s.aim=nil
   for _,k in ipairs({"emitter","noise"}) do if IsValid(s[k]) then s[k]:Remove() end s[k]=nil end
  end
 end
end
-- Poste français : le haut de la tour est reculé de 56 unités à partir de la V3 de Highland.
local PF=(tonumber(string.match(game.GetMap(),"_v(%d+)$") or "") or 0)>=3 and 12744 or 12800
tower(sw,-13472,-9728)(0,190,80,68)
tower(sw,-10816,-9728)(0,190,90,68)
tower(sw,-10816,-9728)(113,184,90,88,true)
tower(sw,-9664,-9728)(0,190,90,68)
tower(sw,-6704,-9728)(0,190,81,93)
tower(sw,-6704,-9728)(184,69,21,106,true)
tower(sw,-6704,-12000)(190,0,8,65)
tower(sw,-6704,-13184)(190,0,0,65)
tower(ne,7174,13824)(-163,0,180,69,false,-196,0)
tower(ne,7174,PF)(-163,0,180,69,false,-196,0)
tower(ne,7174,PF)(-126,-126,201,96,true,-184,-184)
tower(ne,7128,10016)(-128,-128,218,85,false,-194,-194)
tower(ne,7128,10016)(2,-158,284,111,true,184,-184)
tower(ne,11264,10044)(0,-164,258,76,false,0,-196)
tower(ne,12288,10044)(0,-164,280,76,false,0,-196)
-- Pièces tournées vers la cour : les quinze premières ne voient que l'extérieur de l'enceinte.
if D.courtyard then
 tower(sw,-6704,-13184)(-190,0,180,65)
 tower(sw,-6704,-12000)(-190,0,180,65)
 tower(sw,-9664,-9728)(0,-190,270,65)
 tower(sw,-13472,-9728)(0,-190,270,65)
 tower(ne,7174,PF)(163,0,0,60,false,196,0)
 tower(ne,12288,10044)(-132,132,135,65,false,-194,194)
 tower(ne,7128,10016)(0,163,90,60,false,0,196)
end
-- Gardes des deux postes de contrôle, au sol derrière leurs sacs de sable, à partir de la V4 de Highland (25/12).
-- Mêmes règles que les tours. M2 côté français, DShK côté russe. sol : posé au sol, jamais utilisé par le sniper de base.
local function guard(side,x,y,tx,ty,back,dshk,corps,groupes)
 local s={id=#D.posts+1,side=side,x=x,y=y,dx=0,dy=0,at=false,sol=true,arc=75,back=back,spin=90,dshk=dshk,corps=corps,groupes=groupes}
 s.yaw=(Vector(tx,ty,0)-Vector(x,y,0)):Angle().y
 D.posts[s.id]=s
 put(s,0,0,72,58)
end
if (tonumber(string.match(game.GetMap(),"_v(%d+)$") or "") or 0)>=4 or string.find(game.GetMap(),"_ecl%d+$") then
 guard(ne,7285,13462,6898,13294,42,false,"gendarmerie/gp/gp_white_01",{[3]=3,[5]=1,[8]=1,[9]=1,[10]=3})
 guard(sw,-10092,-9843,-10268,-9462,44.4,true,"tenue_ru/ru_body_white_01",{[6]=1,[14]=9})
end
if CLIENT then include("miradors/visuel.lua") else include("miradors/serveur.lua") include("miradors/sniper.lua") include("miradors/enceinte.lua") end

