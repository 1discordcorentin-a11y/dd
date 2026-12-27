-- oink.industries
-- lua source: addons/floridarp_laboratoire/lua/entities/ent_floridarp_labo_station/cl_init.lua
include("shared.lua")
local steel=Color(156,167,168)
local light=Color(207,215,216)
local dark=Color(38,48,53)
local black=Color(22,29,33)
local gray=Color(88,103,109)
local blue=Color(59,95,116)
local green=Color(79,142,87)
local silver=Color(186,197,196)
local gold=Color(194,157,76)
local teal=Color(77,211,167)
local amber=Color(241,175,69)
local red=Color(217,101,83)
local white=Color(236,245,243)
local sets={}

local function S(t,a,b,c,d,e,f,col)
    t[#t+1]={a,b,c,d,e,f,col}
end
-- Bureau : meuble, écran, clavier et dossiers.
sets[1]={}
do
    local t=sets[1]
    S(t,-38,-41,32,38,41,38,light)
    S(t,-36,-40,0,-29,-32,32,dark);S(t,-36,32,29,-29,40,32,dark)
    S(t,30,-40,0,37,-32,32,dark);S(t,30,32,0,37,40,32,dark)
    S(t,-34,-32,0,-4,-7,31,gray);S(t,-34,24,0,-4,40,31,gray)
    S(t,-19,-17,38,-13,17,42,black);S(t,-17,-3,42,-14,3,46,dark)
    S(t,-19,-18,46,-12,18,65,dark);S(t,-11.9,-16,48,-11.7,16,63,blue)
    S(t,4,-21,38,15,12,39.6,black)
    S(t,18,22,38,29,34,41,gold)
    for i=0,3 do S(t,-34,-30+i*6,7,-4,-27+i*6,8,steel) end
end
-- Finitions du mobilier de bureau et matériel informatique.
do
    local t=sets[1]
    local wood=Color(134,111,85)
    S(t,-38,-41,36,38,41,38.06,wood)
    S(t,-19,-19,45,-11.85,19,66,black)
    S(t,-11.8,-16,48,-11.5,16,63,blue)
    S(t,-11.4,15,46.2,-11.25,17,47.2,teal)
    -- Touches et boîtier du clavier.
    S(t,4,-21,38,17,12,39.2,dark)
    for r=0,3 do for c=0,11 do
        S(t,4.7+r*2.7,-20+c*2.55,39.2,6.6+r*2.7,-18+c*2.55,39.9,light)
    end end
    S(t,15.7,-12,39.15,16.9,2,40.0,gray)
    S(t,13,20,38,18,26,40.4,black)
    S(t,15,22.7,40.4,16.6,23.3,40.8,gray)
    S(t,9,23,0,27,38,31,black)
    S(t,27,24,4,27.5,37,29,dark)
    S(t,27.5,26,24,28,35,25,steel)
    S(t,27.6,27,27,28,29,28,teal)
    for i=0,4 do S(t,27.6,26,5+i*2,28,34,5.6+i*2,gray) end
    for i=0,2 do S(t,-3.9,-27,9+i*8,-2.9,-13,10+i*8,light) end
end
-- Atelier cannabis RP : armature, fond, deux étagères et pots décoratifs 3D.
sets[2]={}
do
    local t=sets[2]
    S(t,-39,-44,0,39,44,5,dark)
    S(t,-38,-43,5,38,43,12,gray)
    S(t,-38,-43,45,38,43,48,steel)
    S(t,-40,-44,86,40,44,92,dark)
    for _,x in ipairs({-40,36}) do for _,y in ipairs({-44,40}) do
        S(t,x,y,10,x+4,y+4,87,gray)
    end end
    S(t,-40,-43,12,-36,43,86,black)
    S(t,-36,-43,12,35,-40,86,gray)
    S(t,-36,40,12,35,43,86,gray)
    S(t,-33,-40,13,-29,40,14,light)
    S(t,-33,-40,49,-29,40,50,light)
    S(t,34,-39,12,39,39,23,dark)
    S(t,38.8,-19,14,39.2,19,21,blue)
end
-- Atelier RP méthamphétamine : armoires fermées, console abstraite et bacs RP.
sets[3]={}
do
    local t=sets[3]
    S(t,-39,-43,0,39,43,5,black)
    S(t,-38,-42,5,38,42,34,gray)
    S(t,-38,-42,34,38,42,40,silver)
    S(t,-35,-42,40,-5,42,73,dark)
    S(t,-4,-39,40,36,39,73,steel)
    S(t,35,-31,47,37,12,67,black);S(t,37,-28,49,38,9,65,blue)
    S(t,35,16,46,38,37,68,gray)
    for _,y in ipairs({-28,-12,4,20}) do
        S(t,32,y,7,39,y+12,30,light)
        S(t,39,y+2,24,40,y+10,25,black)
    end
    S(t,36,-38,37,40,38,40,black)
    S(t,20,20,73,35,37,75,black)
    S(t,33,23,75,36,27,76,teal)
    S(t,33,30,75,36,34,76,amber)
end
-- Dépôt : rayonnages et caisses RP scellées.
sets[4]={}
do
    local t=sets[4]
    S(t,-38,-42,0,38,42,4,black)
    for _,x in ipairs({-39,35}) do for _,y in ipairs({-43,39}) do
        S(t,x,y,4,x+4,y+4,83,gray)
    end end
    for _,z in ipairs({6,30,54,80}) do S(t,-39,-43,z,39,43,z+3,steel) end
    for _,y in ipairs({-28,0,28}) do
        S(t,-20,y-12,9,25,y+12,29,Color(106,122,116))
        S(t,-24,y-12,33,25,y+12,53,Color(140,113,80))
        S(t,-18,y-12,57,24,y+12,79,Color(103,125,133))
        S(t,25,y-9,15,25.3,y+9,20,light)
        S(t,25,y-9,39,25.3,y+9,44,light)
        S(t,24,y-9,63,24.3,y+9,68,light)
    end
end
-- Panneaux industriels, poignées, bords de caisses et signalétique.
do
    local t=sets[2]
    for _,z in ipairs({43,84}) do
        S(t,-28,-36,z,28,-33,z+1.6,white)
        S(t,-28,33,z,28,36,z+1.6,white)
    end
    S(t,39,-20,14,39.7,20,22,black)
    S(t,39.7,-17,16,40,9,20,blue)
    S(t,39.7,12,16,40,16,19,teal)
    for _,z in ipairs({12,48,84}) do S(t,35,-39,z,37,39,z+1.2,light) end
end
do
    local t=sets[3]
    S(t,-35,-42,40,-32,42,73,steel)
    for i=0,6 do S(t,36,-38,42+i*2.1,38,-33,42.6+i*2.1,black) end
    S(t,38,-28,49,38.3,9,65,blue)
    for _,y in ipairs({18,23,28,33}) do
        S(t,38,y,49,39.1,y+2.7,52,black)
        S(t,38.9,y+0.4,50,39.3,y+1.4,51,teal)
    end
    for _,y in ipairs({-28,-12,4,20}) do
        S(t,39,y+1,7,39.3,y+11,8,steel)
        S(t,39,y+1,29,39.3,y+11,30,steel)
    end
    S(t,-39,-43,35,39,-40,40,light)
    S(t,-39,40,35,39,43,40,light)
end
do
    local t=sets[4]
    for _,z in ipairs({9,33,57}) do
        for _,y in ipairs({-28,0,28}) do
            for _,dy in ipairs({-11,9}) do
                S(t,25,y+dy,z,25.55,y+dy+2,z+20,black)
                S(t,-20,y+dy,z+20,25.55,y+dy+2,z+20.6,black)
            end
            S(t,25,y-12,z+18,25.6,y+12,z+19.5,gray)
            S(t,25.7,y-5,z+8,26,y+5,z+10,black)
        end
    end
end
-- Coffre blindé de jeu : porte, cadre, verrou visuel (aucun mécanisme réel).
sets[6]={}
do
    local t=sets[6]
    S(t,-37,-37,0,37,37,4,black)
    S(t,-36,-36,4,36,36,63,dark)
    S(t,-37,-37,63,37,37,66,gray)
    S(t,35,-34,8,38,34,60,black)
    S(t,38,-31,11,39,31,57,steel)
    S(t,39,-27,15,39.6,27,53,gray)
    S(t,39.6,-25,17,40,25,51,dark)
    S(t,40,-13,20,40.8,13,49,black)
    S(t,40.8,-12,21,41.1,12,48,gray)
    S(t,40,15,32,41,26,49,black)
    S(t,41,16,44,41.4,25,47,blue)
    for r=0,2 do for c=0,2 do
        S(t,41,16+c*2.9,34+r*3,41.7,18+c*2.9,36+r*3,light)
    end end
    for _,z in ipairs({17,43}) do
        S(t,37,-33,z,40,-29,z+7,steel)
        S(t,39.8,-34,z+1,41,-29,z+6,dark)
    end
    for _,y in ipairs({-24,24}) do for _,z in ipairs({18,50}) do
        S(t,40,y-1,z-1,40.7,y+1,z+1,silver)
    end end
end

-- Géométrie 3D décorative originale : aucun modèle Workshop nécessaire.
-- Le maillage est construit une seule fois et partagé par les ateliers.
local plantMat = CreateMaterial("frl_foliage_detail_v2", "UnlitGeneric", {
    ["$basetexture"] = "color/white",
    ["$vertexcolor"] = "1",
    ["$nocull"] = "1"
})
local plantMesh
local function shade(c, k)
    return Color(math.Clamp(math.floor(c.r*k),0,255),
        math.Clamp(math.floor(c.g*k),0,255),
        math.Clamp(math.floor(c.b*k),0,255))
end
local function tri(t,a,b,c,ca,cb,cc)
    t[#t+1]={pos=a, color=ca, u=0,v=0}
    t[#t+1]={pos=b, color=cb or ca, u=1,v=0}
    t[#t+1]={pos=c, color=cc or ca, u=0,v=1}
end
local function quad(t,a,b,c,d,co)
    tri(t,a,b,c,co)
    tri(t,a,c,d,co)
end
local function tube(t,a,b,r1,r2,sides,co)
    local axis=(b-a):GetNormalized()
    local ref=math.abs(axis.z)>0.9 and Vector(1,0,0) or Vector(0,0,1)
    local u=axis:Cross(ref):GetNormalized()
    local v=axis:Cross(u):GetNormalized()
    for i=0,sides-1 do
        local ang1=i*math.pi*2/sides
        local ang2=(i+1)*math.pi*2/sides
        local q1=u*math.cos(ang1)+v*math.sin(ang1)
        local q2=u*math.cos(ang2)+v*math.sin(ang2)
        local col=shade(co,0.82+0.18*math.cos(ang1))
        quad(t,a+q1*r1,a+q2*r1,b+q2*r2,b+q1*r2,col)
    end
end
local function disc(t,p,r,sides,co)
    for i=0,sides-1 do
        local a=i*math.pi*2/sides
        local b=(i+1)*math.pi*2/sides
        tri(t,p,p+Vector(math.cos(a)*r,math.sin(a)*r,0),
            p+Vector(math.cos(b)*r,math.sin(b)*r,0),
            shade(co,0.88+0.10*math.sin(i*2.7)))
    end
end
local function leaflet(t,base,yaw,len,width,lift,co)
    local d=Vector(math.cos(yaw),math.sin(yaw),0)
    local side=Vector(-d.y,d.x,0)
    local prevL,prevM,prevR,prevCol
    -- Bords dentelés, nervure centrale et surface courbée.
    for j=0,12 do
        local f=j/12
        local envelope=math.sin(math.pi*f)^0.85*(1.12-0.35*f)
        local w=width*envelope*(j%2==0 and 1 or 0.68)
        local center=base+d*(len*f)+Vector(0,0,lift*f-0.9*f*f)
        local l=center+side*w
        local m=center+Vector(0,0,w*0.25)
        local r=center-side*w
        local color=shade(co,0.93+0.12*math.sin(f*math.pi))
        if prevL then
            local edge=shade(color,0.77)
            local ridge=shade(color,1.08)
            tri(t,prevL,l,m,edge,edge,ridge)
            tri(t,prevL,m,prevM,edge,ridge,shade(prevCol,1.08))
            tri(t,prevM,m,r,shade(prevCol,1.08),ridge,color)
            tri(t,prevM,r,prevR,shade(prevCol,1.08),color,prevCol)
        end
        prevL,prevM,prevR,prevCol=l,m,r,color
    end
end
local function fan(t,p,yaw,size,lift,co)
    local angles={-85,-57,-29,0,29,57,85}
    local lengths={0.43,0.66,0.87,1,0.87,0.66,0.43}
    for i=1,#angles do
        local l=size*lengths[i]
        leaflet(t,p,yaw+math.rad(angles[i]),l,l*0.145,lift*lengths[i],co)
    end
end

-- Matières de surface intégrées au jeu, avec repli sans texture manquante.
local finish={}
local finishMesh={}
local function finishMaterial(id,candidates)
    local base="color/white"
    for _,name in ipairs(candidates) do
        local mat=Material(name)
        if not mat:IsError() then
            local tex=mat:GetTexture("$basetexture")
            if tex and tex:GetName()~="" then base=tex:GetName() break end
        end
    end
    return CreateMaterial("frl_surface_v2_"..id,"UnlitGeneric",{
        ["$basetexture"]=base, ["$vertexcolor"]="1", ["$nocull"]="1"
    })
end
finish.steel=finishMaterial("steel",{"models/props_wasteland/metal_tram001a","metal/metalwall048a","metal/metalwall005b"})
finish.dark=finishMaterial("dark",{"models/props_c17/metalladder003","metal/metalwall005b"})
finish.wood=finishMaterial("wood",{"models/props_c17/furniturewood001a","wood/woodwall001a"})
finish.cardboard=finishMaterial("cardboard",{"models/props_junk/cardboard_box001a","wood/woodwall001a"})
finish.flat=CreateMaterial("frl_surface_flat_v2","UnlitGeneric",{
    ["$basetexture"]="color/white",["$vertexcolor"]="1",["$nocull"]="1"
})

local function textureFor(kind,c)
    if c==blue or c==teal or c==amber or c==red or c==white or c==gold then return "flat" end
    if kind==1 and c.r==134 and c.g==111 then return "wood" end
    if kind==4 and c.r==140 and c.g==113 then return "cardboard" end
    if c==black or c==dark then return "dark" end
    return "steel"
end
local function texturedFace(t,a,b,c,d,col,scale)
    local u=(b-a):Length()/scale
    local v=(d-a):Length()/scale
    local function vertex(p,x,y)
        return {pos=p,color=col,u=x,v=y}
    end
    local A,B,C,D=vertex(a,0,0),vertex(b,u,0),vertex(c,u,v),vertex(d,0,v)
    t[#t+1]=A;t[#t+1]=B;t[#t+1]=C
    t[#t+1]=A;t[#t+1]=C;t[#t+1]=D
end
local function texturedBox(t,s)
    local x,y,z,X,Y,Z,c=s[1],s[2],s[3],s[4],s[5],s[6],s[7]
    -- Corrige les formes historiques ayant des coordonnées inversées.
    x,X=math.min(x,X),math.max(x,X)
    y,Y=math.min(y,Y),math.max(y,Y)
    z,Z=math.min(z,Z),math.max(z,Z)
    local a,b,d,e=Vector(x,y,z),Vector(X,y,z),Vector(x,Y,z),Vector(x,y,Z)
    local c1,f,g,h=Vector(X,Y,z),Vector(X,y,Z),Vector(X,Y,Z),Vector(x,Y,Z)
    local scale=36
    texturedFace(t,e,f,g,h,shade(c,1.1),scale)
    texturedFace(t,a,d,c1,b,shade(c,0.6),scale)
    texturedFace(t,a,b,f,e,shade(c,0.80),scale)
    texturedFace(t,d,c1,g,h,shade(c,0.91),scale)
    texturedFace(t,a,d,h,e,shade(c,0.77),scale)
    texturedFace(t,b,c1,g,f,shade(c,1.0),scale)
end
local function safeWheel(t)
    local p=Vector(42.4,0,34)
    local co=Color(190,195,191)
    tube(t,Vector(41,0,34),p,3.8,3.8,16,gray)
    for i=0,23 do
        local a=i*math.pi/12
        local b=(i+1)*math.pi/12
        local q1=p+Vector(1.0,math.cos(a)*10,math.sin(a)*10)
        local q2=p+Vector(1.0,math.cos(b)*10,math.sin(b)*10)
        tube(t,q1,q2,0.85,0.85,6,co)
    end
    for i=0,2 do
        local a=i*math.pi*2/3
        tube(t,p+Vector(1,0,0),p+Vector(1,math.cos(a)*9,math.sin(a)*9),0.75,0.75,6,co)
    end
    tube(t,p,p+Vector(2,0,0),2.5,2.0,12,steel)
end
local function makeFurniture(kind)
    local groups={}
    for _,box in ipairs(sets[kind]) do
        local id=textureFor(kind,box[7])
        groups[id]=groups[id] or {}
        texturedBox(groups[id],box)
    end
    if kind==6 then
        groups.flat=groups.flat or {}
        safeWheel(groups.flat)
    end
    local meshes={}
    for id,verts in pairs(groups) do
        local m=Mesh(finish[id])
        m:BuildFromTriangles(verts)
        meshes[#meshes+1]={m,finish[id]}
    end
    finishMesh[kind]=meshes
end
local function drawFurniture(ent,kind)
    if not finishMesh[kind] then makeFurniture(kind) end
    cam.PushModelMatrix(ent:GetWorldTransformMatrix())
    for _,data in ipairs(finishMesh[kind]) do
        render.SetMaterial(data[2])
        data[1]:Draw()
    end
    cam.PopModelMatrix()
end

local function buildPlants()
    local verts={}
    local pot=Color(49,45,39)
    local rim=Color(77,70,58)
    local soil=Color(64,48,32)
    local stalk=Color(111,131,64)
    local leafColors={
        Color(56,100,36),Color(72,119,42),Color(46,88,31),
        Color(83,131,44),Color(61,108,37),Color(69,118,45)
    }
    for row,z in ipairs({13,49}) do
        for n,y in ipairs({-27,0,27}) do
            local index=(row-1)*3+n
            local origin=Vector(5,y,z)
            -- Pot conique détaillé, rebord et surface texturée par les facettes.
            tube(verts,origin,origin+Vector(0,0,7.8),5.8,7.3,14,pot)
            tube(verts,origin+Vector(0,0,7.2),origin+Vector(0,0,8.4),7.6,7.6,14,rim)
            disc(verts,origin+Vector(0,0,8.1),7.0,14,soil)
            local root=origin+Vector(0,0,8.2)
            local lean=Vector(math.sin(index*2)*1.3,math.cos(index*3)*1.5,0)
            local height=20+((index%3)-1)*1.0
            local crown=root+lean+Vector(0,0,height)
            tube(verts,root,crown,0.48,0.18,7,stalk)
            -- Silhouette irrégulière, branches et groupes de feuilles à sept folioles.
            for k=0,7 do
                local f=0.25+k*0.083
                local angle=k*2.399+index*0.83
                local dir=Vector(math.cos(angle),math.sin(angle),0)
                local joint=root+(crown-root)*f
                local out=joint+dir*(5.2-k*0.30)+Vector(0,0,1.7)
                tube(verts,joint,out,0.26,0.09,5,shade(stalk,0.9))
                local c=leafColors[(index+k-1)%#leafColors+1]
                fan(verts,out,angle,8.0-k*0.32,1.3-math.sin(k)*0.7,c)
            end
            fan(verts,crown,1.4*index,5.7,1.7,leafColors[index])
        end
    end
    plantMesh=Mesh(plantMat)
    plantMesh:BuildFromTriangles(verts)
end

local function drawPlants(ent)
    if not plantMesh then buildPlants() end
    render.SetMaterial(plantMat)
    cam.PushModelMatrix(ent:GetWorldTransformMatrix())
    plantMesh:Draw()
    cam.PopModelMatrix()
end

surface.CreateFont("FRL_WorldTitle",{font="Roboto",size=27,weight=800})
surface.CreateFont("FRL_WorldStatus",{font="Roboto",size=17,weight=600})
local function drawMonitor(ent)
    local origin=ent:LocalToWorld(Vector(-11.29,-16,63))
    local angles=ent:LocalToWorldAngles(Angle(0,90,90))
    cam.Start3D2D(origin,angles,0.10)
        draw.RoundedBox(0,0,0,320,150,Color(17,29,36))
        draw.RoundedBox(0,0,0,320,31,Color(37,71,81))
        draw.SimpleText("FLORIDA RP","FRL_WorldTitle",12,0,white)
        draw.SimpleText("Bureau de gestion","FRL_WorldStatus",12,42,white)
        draw.RoundedBox(3,12,72,296,30,Color(32,49,53))
        draw.SimpleText("E  •  Ouvrir le menu","FRL_WorldStatus",21,78,teal)
        draw.SimpleText("Organisation RP","FRL_WorldStatus",12,119,light)
    cam.End3D2D()
end
function ENT:Initialize() self:SetRenderBounds(Vector(-51,-51,-2),Vector(51,51,114)) end

function ENT:Draw()
    local kind=self:GetKind()
    local a=FloridaRPLabo
    if not a or not a.Kinds or not a.Kinds[kind] then return end
    local pos,ang=self:GetPos(),self:GetAngles()
    local p=LocalPlayer()
    if kind==5 then
        self:DrawModel()
    else
        local shapes=sets[kind]
        if not shapes then return end
        drawFurniture(self,kind)
        if kind==1 and IsValid(p) and p:EyePos():DistToSqr(pos)<700^2 then
            drawMonitor(self)
        end
        -- Les plantes restent visibles à distance : un seul maillage par atelier.
        if kind==2 then drawPlants(self) end
    end
    if not IsValid(p) or p:EyePos():DistToSqr(pos)>550^2 then return end
    local h=a.Kinds[kind].height
    local labelY=kind==1 and 78 or h+10
    local yaw=Angle(0,p:EyeAngles().y-90,90)
    local prog=self:GetBusy() and math.Clamp((CurTime()-self:GetStartedAt())/math.max(1,self:GetEndsAt()-self:GetStartedAt()),0,1) or 0
    local status=self:GetBusy() and (math.ceil(math.max(0,self:GetEndsAt()-CurTime())).." s • "..self:GetOperatorName()) or "E — Interagir"
    cam.Start3D2D(pos+Vector(0,0,labelY),yaw,0.12)
        draw.RoundedBox(7,-200,-39,400,84,Color(15,25,32,240))
        draw.SimpleText(a.Kinds[kind].name,"FRL_WorldTitle",0,-29,white,TEXT_ALIGN_CENTER)
        draw.SimpleText(status,"FRL_WorldStatus",0,6,self:GetBusy() and amber or teal,TEXT_ALIGN_CENTER)
        draw.RoundedBox(3,-184,31,368,5,gray)
        if prog>0 then draw.RoundedBox(3,-184,31,368*prog,5,kind==6 and red or teal) end
    cam.End3D2D()
end

