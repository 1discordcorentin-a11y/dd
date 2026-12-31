-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/scene.lua
-- Scènes modulaires : catalogue, plans et contrôles communs au serveur et au guide.
-- Les données viennent de scene_data.lua, généré par _dev/sources/scripts/scene_export.py.
local S=LP_Sono
S.SceneSteps={"Sol et plateau","Accès","Structure haute","Son","Lumière et vidéo","Régie et voix","Alimentation"}
S.SceneSkins={"Noir","Aluminium","Blanc"}
S.SceneVariants={{"structure","Structure seule"},{"legere","Équipement allégé"},{"complete","Équipement complet"}}
S.SceneModes={admin="Admin",rent="Location",stock="Stock personnel",firm="Stock entreprise",buy="Achat"}
S.SceneReach=900        -- distance maximale entre le technicien et la pièce posée
S.ScenePlanById={}

function S.ScenePlanAllowed(p,plan)
    return IsValid(p) and plan~=nil and (S.Staff(p,"spawn") or S.Stage.playerScenePlans[plan.id]==true)
end

function S.SceneProductAllowed(p,item)
    if not item or not IsValid(p) then return false end
    if S.Staff(p,"spawn") or item.kind~="rig" or S.Stage.playerRigExtras[item.id] then return true end
    for _,plan in ipairs(S.StagePlans) do
        if S.Stage.playerScenePlans[plan.id] then
            for _,row in ipairs(plan.rows) do if row.id==item.id then return true end end
        end
    end
    return false
end

local watts={}
local function register(id,item,data)
    local brand=S.Brands[data.line]
    S.Products[id]={id=id,line=data.line,kind=item.kind,ref=brand.name.." "..data.ref,style=data.style,
        rating=item.rating,reach=item.reach or 2400,gain=item.gain or 1,radius=1500,scene=item.kind=="desk" and "Fixe" or nil,
        model="models/lp_sonorisation/"..data.line.."/"..id..".mdl",rent=data.rent,wall=item.wall,module=data}
    local lo,hi=data.lo,data.hi
    S.GuideSizes[id]={math.max(-lo[2],hi[2]),math.max(-lo[1],hi[1]),hi[3]}
end
for id,m in pairs(S.SceneModules) do
    register(id,{kind="rig",rating=math.Round and math.Round(m.size[2]).." × "..math.Round(m.size[1]).." × "..math.Round(m.size[3]).." u" or "Module"},m)
end
for id,g in pairs(S.SceneGear) do
    watts[id]=g.watts
    register(id,g,g)
end
-- Tarif et consommation propres aux grands ensembles, sinon règle générale du parc.
local price,power=S.Price,S.Watts
function S.Price(item) return item.rent or price(item) end
function S.Watts(e) return watts[S.Product(e).id] or power(e) end

for _,plan in ipairs(S.StagePlans) do
    S.ScenePlanById[plan.id]=plan
    plan.byKey={}
    for i,row in ipairs(plan.rows) do
        row.index=i
        plan.byKey[row.key]=row
        if row.gear then     -- une seule boîte suffit pour un appareil
            local u={math.huge,math.huge,math.huge,-math.huge,-math.huge,-math.huge}
            for _,b in ipairs(row.b) do
                for k=1,3 do u[k]=math.min(u[k],b[k]) u[k+3]=math.max(u[k+3],b[k+3]) end
            end
            row.b={u}
        end
    end
end

local function consumption(id)
    local item=S.Products[id]
    if item.kind=="rig" or item.kind=="supply" or id=="mic" then return 0 end
    return S.Watts({LPProduct=id,LPKind=item.kind})
end
function S.SceneWants(row,variant)
    if variant=="complete" then return true end
    if variant=="structure" then return not row.gear end
    return row.lite==true
end
-- Répartition des appareils entre groupes de 8 kW, avec 5 % de réserve.
-- Résultat stable : l'ordre du plan est repris à chaque reprise du montage.
local cache={}
function S.SceneRows(plan,variant,power)
    local id=plan.id..variant..(power and "1" or "0")
    if cache[id] then return cache[id] end
    local set={rows={},byKey={},watts=0,price=0,structure=0,gear=0,desks=0,circuit={}}
    local function add(row)
        set.rows[#set.rows+1]=row
        set.byKey[row.key]=row
        set.price=set.price+S.Price(S.Products[row.id])
        if row.gear then set.gear=set.gear+1 else set.structure=set.structure+1 end
        if S.Products[row.id].kind=="desk" then set.desks=set.desks+1 end
    end
    local loads={}
    local limit=S.Stage.capacity*.95
    local consumers={}
    for _,row in ipairs(plan.rows) do
        if S.SceneWants(row,variant) then
            add(row)
            local w=consumption(row.id)
            set.watts=set.watts+w
            if w>0 then consumers[#consumers+1]={row.key,w,row.index} end
        end
    end
    if power and set.gear>0 then
        table.sort(consumers,function(a,b) if a[2]~=b[2] then return a[2]>b[2] end return a[3]<b[3] end)
        local side={}      -- grandes scènes : un poste de chaque côté pour limiter la longueur des câbles
        local q=plan.power
        for _,c in ipairs(consumers) do
            local want=plan.bothSides and plan.rows[c[3]].p[2]>0 and -1 or 1
            local i=1
            while loads[i] and (side[i]~=want or loads[i]+c[2]>limit) do i=i+1 end
            loads[i],side[i]=(loads[i] or 0)+c[2],want
            set.circuit[c[1]]="groupe_"..i
        end
        local n={[1]=0,[-1]=0}
        for i=1,#loads do
            local w=side[i]
            local x,y=q[1]+n[w]*q[3],(q[2]+n[w]*q[4])*w
            n[w]=n[w]+1
            add({key="groupe_"..i,id="supply",step=7,gear=true,p={x,y,0},a={0,0,0},b={{x-10,y-15,0,x+10,y+15,20}}})
        end
    end
    set.loads=loads
    cache[id]=set
    return set
end

-- Repère du plan : +X vers le public. « site » contient pos (Vector) et yaw.
function S.ScenePos(site,x,y,z)
    local r=math.rad(site.yaw)
    local c,s=math.cos(r),math.sin(r)
    return Vector(site.pos.x+c*x-s*y,site.pos.y+s*x+c*y,site.pos.z+z)
end
function S.SceneLocal(site,v)
    local r=math.rad(site.yaw)
    local c,s=math.cos(r),math.sin(r)
    local x,y=v.x-site.pos.x,v.y-site.pos.y
    return c*x+s*y,c*y-s*x,v.z-site.pos.z
end
function S.SceneSpot(site,row,choice)
    if choice and row.at then
        local parent=site.plan.byKey[choice[1]]
        local module=parent and S.SceneModules[parent.id]
        for _,a in ipairs(module and module.a or {}) do
            if a[1]==choice[2] then
                local turn=math.rad(parent.a[2])
                local c,s=math.cos(turn),math.sin(turn)
                local x,y=parent.p[1]+c*a[2][1]-s*a[2][2],parent.p[2]+s*a[2][1]+c*a[2][2]
                local z=parent.p[3]+a[2][3]-(a[4]=="pa" and S.Products[row.id].module.leve or 0)
                return S.ScenePos(site,x,y,z),Angle(row.a[1],row.a[2]+site.yaw,row.a[3])
            end
        end
    end
    local pos=S.ScenePos(site,row.p[1],row.p[2],row.p[3])
    return pos,Angle(row.a[1],row.a[2]+site.yaw,row.a[3])
end
-- Accroches libres du même type sur les pièces déjà montées.
function S.SceneChoices(site,set,row,placed,chosen)
    local list={}
    if not row.at then return list end
    local parent=site.plan.byKey[row.at[1]]
    local kind
    for _,a in ipairs(S.SceneModules[parent.id].a) do if a[1]==row.at[2] then kind=a[4] end end
    local used={}
    for key in pairs(placed) do
        local other=set.byKey[key]
        local at=chosen and chosen[key] or other and other.at
        if at and key~=row.key then used[at[1].."/"..at[2]]=true end
    end
    for _,other in ipairs(set.rows) do
        local module=not other.gear and placed[other.key] and S.SceneModules[other.id]
        for _,a in ipairs(module and module.a or {}) do
            if a[4]==kind and a[3][3]==row.a[3] and not used[other.key.."/"..a[1]] then list[#list+1]={other.key,a[1]} end
        end
    end
    return list
end

local up=Vector(0,0,1)
local function ignored(e)
    return e.LPSceneGhost or (e.GetNWInt and e:GetNWInt("lp_scene_site",0)>0)
end
-- Un passant ne compte pas comme sol : il est signalé par le balayage de l'emprise.
local function terrain(filter) return function(e) return not e:IsPlayer() and filter(e) end end
-- Sol sous chaque pied : renvoie la cote la plus haute et l'écart maximal.
function S.SceneGround(site,rows,filter,budget)
    local low,high
    local lo,hi=math.huge,-math.huge
    filter=terrain(filter)
    for _,row in ipairs(rows) do
        for _,f in ipairs(row.f or {}) do
            local p=S.ScenePos(site,f[1],f[2],0)
            local tr=util.TraceLine({start=p+up*48,endpos=p-up*96,filter=filter,mask=MASK_SOLID})
            if budget then budget() end
            if not tr.Hit then return nil,"Sol absent sous un pied.",nil,p,row end
            if tr.StartSolid then return nil,"Un pied tombe dans un obstacle.",nil,p,row end
            if tr.HitSky or tr.HitNormal.z<.8 then return nil,"Sol trop incliné sous un pied.",nil,p,row end
            if tr.HitPos.z<lo then low=p end
            if tr.HitPos.z>hi then high=p end
            lo,hi=math.min(lo,tr.HitPos.z),math.max(hi,tr.HitPos.z)
        end
    end
    if hi<lo then return site.pos.z,nil,0 end
    return hi,nil,hi-lo,math.abs(hi-site.pos.z)>math.abs(lo-site.pos.z) and high or low
end
S.SceneSlope={green=3,red=10}
local function name(e)
    if not IsValid(e) then return "le décor" end
    if e:IsPlayer() then return "un joueur" end
    if e.LPDevice then return S.Product(e).ref end
    return "un objet"
end
-- Balayage vertical d'une boîte par colonnes. budget : fonction appelée après chaque sonde (coroutine du guide).
function S.SceneSweep(site,b,filter,budget,lift)
    local w,d=b[4]-b[1],b[5]-b[2]
    local r=math.min(w/2,d/2,20)
    local a=math.rad(site.yaw)
    local e=math.max(.4,(r-.4)/(math.abs(math.cos(a))+math.abs(math.sin(a))))
    local nx,ny=math.max(1,math.ceil((w-2*r)/(2*e))+1),math.max(1,math.ceil((d-2*r)/(2*e))+1)
    local z0,z1=b[3],b[6]
    if lift and z0<lift then z0=math.min(lift,z1-1) end
    local mins,maxs=Vector(-e,-e,0),Vector(e,e,.2)
    for i=1,nx do
        for j=1,ny do
            local x=nx==1 and (b[1]+b[4])/2 or b[1]+r+(w-2*r)*(i-1)/(nx-1)
            local y=ny==1 and (b[2]+b[5])/2 or b[2]+r+(d-2*r)*(j-1)/(ny-1)
            local from=S.ScenePos(site,x,y,z0+.4)
            local tr=util.TraceHull({start=from,endpos=from+up*math.max(.1,z1-z0-.8),mins=mins,maxs=maxs,filter=filter,mask=MASK_SOLID})
            if tr.Hit or tr.StartSolid then
                local what=tr.HitWorld and "le décor" or name(tr.Entity)
                local high=tr.HitPos and tr.HitPos.z-site.pos.z or z0
                if tr.HitWorld and not tr.StartSolid and high>90 then return "Plafond trop bas : "..math.floor(high).." u libres.",tr.HitPos or from end
                return "Emplacement occupé par "..what..".",tr.HitPos or from
            end
            if budget then budget() end
        end
    end
end
-- Contrôle d'une pièce. Renvoie une erreur, sinon nil et un éventuel avertissement.
function S.ScenePiece(site,row,filter,budget,choice)
    local shift
    if choice and row.at then
        local a,b=S.SceneSpot(site,row),S.SceneSpot(site,row,choice)
        local x0,y0,z0=S.SceneLocal(site,a)
        local x1,y1,z1=S.SceneLocal(site,b)
        shift={x1-x0,y1-y0,z1-z0}
    end
    local warn
    if row.f or (row.gear and row.p[3]<1) then
        local floor=terrain(filter)
        local feet=row.f and row or {f={{row.p[1],row.p[2]}}}
        for _,f in ipairs(feet.f) do
            local p=S.ScenePos(site,f[1],f[2],0)
            local tr=util.TraceLine({start=p+up*48,endpos=p-up*96,filter=floor,mask=MASK_SOLID})
            local gap=tr.Hit and not tr.StartSolid and math.abs(tr.HitPos.z-site.pos.z)
            if not gap then return "Aucun appui sous un pied.",nil,p end
            if gap>S.SceneSlope.red then return "Terrain irrégulier : "..math.floor(gap+.5).." u d'écart sous un pied.",nil,p end
            if gap>S.SceneSlope.green then warn="Terrain à caler : "..math.floor(gap+.5).." u d'écart." end
            if budget then budget() end
        end
    end
    for _,b in ipairs(row.b) do
        if shift then b={b[1]+shift[1],b[2]+shift[2],b[3]+shift[3],b[4]+shift[1],b[5]+shift[2],b[6]+shift[3]} end
        local err,point=S.SceneSweep(site,b,filter,budget,S.SceneSlope.red+2)
        if err then return err,nil,point end
    end
    return nil,warn
end
function S.SceneFilter() return function(e) return not ignored(e) and not e:IsWeapon() end end
-- Pièces manquantes avant une étape. La présence réelle est lue dans placed[key].
function S.SceneMissing(site,row,placed)
    for _,key in ipairs(row.need or {}) do
        if not placed[key] then return S.Products[site.plan.byKey[key].id].ref end
    end
end
function S.SceneNext(site,set,placed,skip)
    for step=1,7 do
        for _,row in ipairs(set.rows) do
            if row.step==step and not placed[row.key] and not (skip and skip[row.key]) and not S.SceneMissing(site,row,placed) then return row end
        end
    end
end

-- Trajet du câble : point sous le pont, descente de la tour, puis sol jusqu'à la régie ou au groupe.
local function plan_side(plan,trunk) return plan.bothSides or ((plan.base or plan.id)~="s" and trunk[1][2]<0) end
function S.SceneRoute(site,row,choice,toSupply,legacy)
    local trunk=row.trunk and site.plan.trunks[row.trunk]
    local electro=not legacy and not toSupply and site.plan.id=="electro"
    local item=S.Products[row.id]
    local stageDevice=electro and (item.kind=="fog" or item.kind=="ledwall" or item.kind=="sub" or S.StageFX[item.kind])
    if not trunk and not stageDevice then return end
    local pos=S.SceneSpot(site,row,choice)
    local x,y=S.SceneLocal(site,pos)
    local points={}
    local function add(a,b,c,floor) points[#points+1]={pos=S.ScenePos(site,a,b,c),floor=floor,taut=not floor} end
    if not trunk then
        local side=y>0 and 1 or -1
        local surface=site.plan.deck+.62
        local lane=side*(x<0 and 280 or math.max(190,math.abs(y)))
        if item.kind=="sub" then
            -- Les caissons sont en contrebas, la remontée se fait au bord du plateau.
            add(x-23,y,1,true)
            add(x-23,lane,1,true)
            add(150,lane,surface,true)
        else
            local edge=x-25
            add(edge,y,surface,true)
            add(edge,lane,surface,true)
        end
        add(68,lane,surface,true)
        add(68,side*38,surface,true)
        return points
    end
    local flip=(trunk.mirror or electro or (toSupply and plan_side(site.plan,trunk))) and y>0 and -1 or 1
    local first=trunk[1]
    if row.a[3]~=0 then
        local x0=(site.plan.base or site.plan.id)=="xs" and x or first[1]
        add(x0,y,first[3],false)
    elseif item.module and item.module.leve then add(first[1],y,first[3],false) end
    local grounded=false
    for _,p in ipairs(trunk) do
        grounded=grounded or p[3]<=3
        add(p[1],p[2]*flip,p[3],legacy and p[3]<=3 or (not legacy and grounded))
        if toSupply and grounded then break end      -- la suite rejoint le groupe au sol
    end
    if electro and grounded then
        local last=trunk[#trunk]
        local side=last[2]*flip>0 and 1 or -1
        add(68,last[2]*flip,site.plan.deck+.62,true)
        add(68,side*38,site.plan.deck+.62,true)
    end
    return points
end

-- ------------------------------------------------- Pose libre des modules
-- Prises d'assemblage {x,y,z,lacet} des éléments à section de 12 u.
S.SceneJoints={
    truss={{0,40,0,90},{0,-40,0,-90}},pont_160={{0,80,0,90},{0,-80,0,-90}},
    pont_angle={{0,20,0,90},{20,0,0,0}},pont_te={{0,20,0,90},{0,-20,0,-90},{20,0,0,0}}
}
local decks={podium=true,deck_160=true}
local function turn(x,y,yaw)
    local r=math.rad(yaw)
    return math.cos(r)*x-math.sin(r)*y,math.sin(r)*x+math.cos(r)*y
end
local function snap(p,item,tr)
    local t=tr.Entity
    if not IsValid(t) or not t.LPDevice or p:KeyDown(IN_WALK) or (SERVER and not S.Access(p,t)) then return end
    local id=item.id
    local hit=t:WorldToLocal(tr.HitPos)
    local base=t:GetAngles().y
    local from,to=S.SceneJoints[t.LPProduct],S.SceneJoints[id]
    if from and to and math.abs(t:GetAngles().r)<1 then
        local best,joint=math.huge
        for _,j in ipairs(from) do
            local d=(hit.x-j[1])^2+(hit.y-j[2])^2
            if d<best then best,joint=d,j end
        end
        local mine=to[1]
        local yaw=joint[4]+180-mine[4]
        local x,y=turn(mine[1],mine[2],yaw)
        return t:LocalToWorld(Vector(joint[1]-x,joint[2]-y,0)),base+yaw
    end
    if to and t.LPProduct=="tower" then return t:LocalToWorld(Vector(0,0,80)),base end
    if id=="garde_corps" and decks[t.LPProduct] then
        local lo,hi=t:OBBMins(),t:OBBMaxs()
        local sx,sy=math.abs(hit.x)/hi.x,math.abs(hit.y)/hi.y
        if sx>=sy then return t:LocalToWorld(Vector(hit.x>0 and hi.x-3 or lo.x+3,math.Clamp(hit.y,math.min(0,lo.y+41),math.max(0,hi.y-41)),20)),base end
    end
    if id=="rampe_20" and decks[t.LPProduct] then
        local side=hit.x>=0 and 1 or -1
        return t:LocalToWorld(Vector(side*58.3,math.Clamp(hit.y,-55,55),0)),base+(side>0 and 180 or 0)
    end
    if id=="deck_160" and decks[t.LPProduct] then return t:LocalToWorld(Vector(hit.x>=0 and 40 or -40,0,0)),base end
end
-- Accroche visée sur une structure (lyre, projecteur, écran, ligne source).
local accepts={pont={head=true,wash=true,laser=true,strobe=true,bar=true},ecran={ledwall=true},pa={speaker=true},mic={mic=true}}
function S.SceneHook(p,item,tr)
    local t=tr.Entity
    local module=IsValid(t) and t.LPDevice and S.SceneModules[t.LPProduct]
    if not module or not module.a or (SERVER and not S.Access(p,t)) then return end
    local eye,aim=p:EyePos(),p:GetAimVector()
    local best,found=.06
    for _,a in ipairs(module.a) do
        local ok=accepts[a[4]] and accepts[a[4]][item.kind] and (a[4]~="pa" or item.module and item.module.leve) and (a[4]~="ecran" or item.wall)
        if ok and t:GetNWString("lp_hook_"..a[1],"")=="" then
            local at=t:LocalToWorld(Vector(a[2][1],a[2][2],a[2][3]))
            local dir=at-eye
            local dist=dir:Length()
            local off=1-dir:GetNormalized():Dot(aim)
            if dist<S.SceneReach and off<best then best,found=off,{a,at} end
        end
    end
    if not found then return end
    local a,at=found[1],found[2]
    if a[4]=="pa" then at=at-up*item.module.leve end
    local ang=t:GetAngles()
    return {pos=at,ang=Angle(a[3][1],ang.y+a[3][2],a[3][3]),name=a[1],parent=t}
end
local placement,guide=S.Placement,S.GuideSpot
local function free(p,tr,item)
    local module=item.module
    if tr.HitNormal.z<.95 and not S.SceneJoints[item.id] then return "Visez une surface plane." end
    local pos,yaw=snap(p,item,tr)
    if not pos then
        if tr.HitNormal.z<.95 then return "Visez une surface plane ou l'extrémité d'une poutre." end
        pos,yaw=tr.HitPos,tr.lpTurn or math.floor((p:EyeAngles().y+180)/15+.5)*15
    end
    local lift=0
    if module.lo[3]<-.5 then lift=-module.lo[3] end
    pos=pos+up*lift
    if (SERVER and not util.IsInWorld(pos)) then return "Emplacement hors de la carte." end
    local site={pos=pos,yaw=yaw}
    local filter=function(e) return e~=tr.Entity and not ignored(e) end
    for _,b in ipairs(module.b or {{module.lo[1],module.lo[2],module.lo[3],module.hi[1],module.hi[2],module.hi[3]}}) do
        local err=S.SceneSweep(site,b,filter,nil,3)
        if err then return err end
    end
    return nil,pos,yaw
end
function S.Placement(p,id,tr)
    local item=S.Products[id]
    if not item or not item.module then return placement(p,id,tr) end
    local err,pos,yaw=free(p,tr,item)
    if not err then return pos,yaw end
end
function S.GuideSpot(p,tr,item)
    if item.module then
        if not tr.Hit or tr.HitSky or p:EyePos():DistToSqr(tr.HitPos)>200^2 then return "Visez une surface à moins de 200 unités." end
        return free(p,tr,item)
    end
    return guide(p,tr,item)
end
-- Seules les pièces autonomes au sol apparaissent dans l'ajout libre. Les autres ont besoin de leur scène.
S.SceneSuspended={xl_pont_avant=true,xl_pont_arriere=true,xl_toile=true,l_bache=true,xxl_pont=true,xxl_voute=true}

