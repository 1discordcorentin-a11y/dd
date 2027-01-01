-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/cl_routes.lua
local S=LP_Sono
if S.ReleaseCables then S.ReleaseCables() end
local enabled=CreateClientConVar("lp_sono_cables","1",true,false,"Afficher les câbles",0,1)
local highlight=CreateClientConVar("lp_sono_cables_color","0",true,false,"Repérage des câbles par couleur",0,1)
-- Matériau propre aux gaines, visible des deux côtés. Le test de profondeur
-- reste actif, y compris en repérage, pour respecter les obstacles.
local mat=CreateMaterial("lp_sono_jacket_v274","UnlitGeneric",{
    ["$basetexture"]="color/white",["$vertexcolor"]="1",["$nocull"]="1",
    ["$ignorez"]="0",["$model"]="1"
})
local amber,blue,purple=Color(250,156,43),Color(52,164,239),Color(180,105,248)
local rubber=Color(57,61,68)
local mint,red=Color(76,247,189),Color(255,87,68)
local foot=Vector(0,0,.62)
local function color(e,k)
    if k==2 then return amber end
    return (e.LPKind=="desk" or S.IsLight(e)) and purple or blue
end
local socket=S.Socket
local function push(t,v)
    if #t==0 or t[#t]:DistToSqr(v)>.012 then t[#t+1]=v end
end
local function rounded(raw,edges)
    local path,dist={},0
    local last
    local function add(p)
        if last then
            local len=p:Distance(last)
            if len<.035 then return end
            dist=dist+len
        end
        path[#path+1]={p,dist/16}
        last=p
    end
    add(raw[1])
    for i=2,#raw-1 do
        local c=raw[i]
        local a,b=raw[i-1]-c,raw[i+1]-c
        local radius=math.min(edges[c] and .6 or 7,a:Length()*.32,b:Length()*.32)
        a:Normalize() b:Normalize()
        if a:Dot(b)<-.998 or radius<.18 then add(c)
        else
            a=c+a*radius b=c+b*radius
            add(a)
            for j=1,4 do
                local t=j/4
                add(a*((1-t)^2)+c*(2*t*(1-t))+b*(t*t))
            end
        end
    end
    add(raw[#raw])
    return path
end
local function solid(ent)
    return (not ent.LPDevice or S.IsCableFloor(ent)) and not ent:IsPlayer() and not ent:IsNPC() and not ent:IsVehicle()
end
-- Une reprise de la coroutine effectue au plus une sonde verticale.
local function ground(p,lift,drop)
    coroutine.yield()
    local tr=util.TraceLine({start=p+Vector(0,0,lift),endpos=p-Vector(0,0,drop),filter=solid,mask=MASK_SOLID})
    if tr.Hit and not tr.StartSolid and tr.HitNormal.z>.55 then return tr.HitPos+foot end
    return p,tr.StartSolid
end
local function build(l)
    local start,a=socket(l.e,l.k)
    local stop,b=socket(l.d,l.k,l.e)
    local points=S.DecodeRoute(l.raw) or {}
    local raw={start,a}
    local edges={}
    local function drop(v,port)
        local endPos=v+(v-port):GetNormalized()*2.2
        local contact,blocked=ground(endPos,.45,300)
        if blocked then contact=ground(endPos,16,300) end
        edges[contact]=true
        return contact
    end
    local function step(p,q)
        local height=(p.z+q.z)*.5
        local high,low=p,q
        local rising=q.z>p.z
        if rising then high,low=q,p end
        for i=1,5 do
            local mid=ground((high+low)*.5,math.abs(high.z-low.z)*.5+3,64)
            if mid.z>height then high=mid else low=mid end
        end
        if high.z-low.z>5 then
            local direction=Vector(low.x-high.x,low.y-high.y,0):GetNormalized()
            local outside=low+direction*.75
            local top=Vector(outside.x,outside.y,high.z)
            edges[top]=true
            edges[outside]=true
            if rising then push(raw,outside) push(raw,top)
            else push(raw,top) push(raw,outside) end
        elseif rising then push(raw,low) push(raw,high)
        else push(raw,high) push(raw,low) end
    end
    local function span(p,q,floor,taut)
        local len=p:Distance(q)
        if floor then
            local n=math.Clamp(math.ceil(len/28),1,48)
            local prev=p
            for i=1,n do
                local t=i/n
                local sample=LerpVector(t,p,q)
                local v=i==n and q or ground(sample,16+math.max(p.z,q.z)-sample.z,60)
                if math.abs(v.z-prev.z)>5 then
                    step(prev,v)
                else
                    -- Conserver les changements de pente sans multiplier les sommets sur le plat.
                    local back=raw[#raw-1]
                    if i>1 and back and not edges[prev] and (prev-back):GetNormalized():Dot((v-prev):GetNormalized())>.99995 then raw[#raw]=nil end
                end
                push(raw,v)
                prev=v
            end
        elseif taut then push(raw,q)
        else
            local sag=math.min(18,len*.06,math.max(0,math.min(p.z,q.z)-math.min(l.e:GetPos().z,l.d:GetPos().z))*.45)
            for i=1,8 do
                local t=i/8
                push(raw,LerpVector(t,p,q)-Vector(0,0,4*sag*t*(1-t)))
            end
        end
    end
    if #points==0 then
        local u,v=drop(a,start),drop(b,stop)
        push(raw,u)
        local x,y=l.d:WorldToLocal(u),l.d:WorldToLocal(v)
        -- Passage en bordure de régie, avec une voie décalée pour le secteur.
        local side=l.d:OBBMaxs().y+7+(l.k==2 and 3 or 0)
        if (math.abs(x.y)>side+8 and math.abs(x.x-y.x)>10) or math.abs(x.x-y.x)>46 then
            local lane=x.y>0 and side or -side
            if math.abs(x.y-lane)<4 then lane=x.y end
            local back=x.x
            if math.abs(x.x)<24 and math.abs(x.y)>side+20 then
                back=(x.x>0 and 1 or -1)*(25+(l.k==2 and 2 or 0))
            end
            -- Sonder les angles depuis le niveau le plus haut des deux appuis.
            -- Au pied d'une scène, la hauteur du sol est sous le praticable.
            local function corner(dx,dy,reference)
                local p=l.d:LocalToWorld(Vector(dx,dy,reference))
                return ground(p,12+math.max(0,math.max(u.z,v.z)-p.z),96)
            end
            local join=back==x.x and u or corner(back,x.y,x.z)
            local bend=corner(back,lane,x.z)
            local exit=corner(y.x,lane,y.z)
            if join~=u then span(u,join,true) end
            span(join,bend,true) span(bend,exit,true) span(exit,v,true)
        else span(u,v,true) end
        push(raw,b)
    else
        local prev=a
        if points[1].floor then prev=drop(a,start) push(raw,prev) end
        for i,node in ipairs(points) do
            span(prev,node.pos,node.floor and (i==1 or points[i-1].floor),node.taut or (i>1 and points[i-1].taut))
            prev=node.pos
        end
        if points[#points].floor then span(prev,drop(b,stop),true) push(raw,b)
        else span(prev,b,false,points[#points].taut) end
    end
    push(raw,stop)
    l.path=rounded(raw,edges)
    l.plugs={start,a,b,stop}
    l.anchors=points
    l.mid=(start+stop)*.5
    local radius=0
    for _,v in ipairs(l.path) do radius=math.max(radius,v[1]:DistToSqr(l.mid)) end
    l.extent=math.sqrt(radius)
    l.range=(l.extent+1150)^2
end

-- Gaine de proximité précalculée. Les anneaux suivent la tangente sans tourner aux coudes.
local function release(l)
    if l.mesh then l.mesh:Destroy() l.mesh=nil end
end
local jacket=Color(59,63,70)
local plug=Color(43,45,50)
local function sleeve(l,marked)
    local path=l.path
    if not Mesh or #path<2 or #path>1000 then return end
    local radius=l.k==2 and .42 or .34
    local sheath=marked and l.col or jacket
    local rings={}
    local axis
    local function ring(pos,tangent,r,col)
        if axis then axis=axis-tangent*tangent:Dot(axis) end
        if not axis or axis:LengthSqr()<.001 then
            axis=tangent:Cross(math.abs(tangent.z)>.96 and Vector(1,0,0) or vector_up)
        end
        axis:Normalize()
        local side=tangent:Cross(axis)
        local vertices={}
        for i=1,8 do
            local angle=i*math.pi*.25
            local n=axis*math.cos(angle)+side*math.sin(angle)
            local light=math.max(0,n.z*.8+n.x*.36-n.y*.42)
            local shade=.68+.60*light
            local glint=light^8*50
            vertices[i]={pos+n*r,math.min(255,col.r*shade+glint),math.min(255,col.g*shade+glint),math.min(255,col.b*shade+glint)}
        end
        rings[#rings+1]=vertices
    end
    for i,node in ipairs(path) do
        local pos=node[1]
        local prev=path[i-1] and path[i-1][1]
        local following=path[i+1] and path[i+1][1]
        local dir=((following or pos)-pos):GetNormalized()+ (pos-(prev or pos)):GetNormalized()
        if dir:LengthSqr()<.001 then dir=pos-prev end
        dir:Normalize()
        if i==1 or i==#path then
            local sign=i==1 and 1 or -1
            local order={ {0,1.94,plug},{.3,1.94,plug},{.37,1.96,l.col},{.82,1.96,l.col},
                {.88,1.94,plug},{1.4,1.94,plug},{1.64,1.48,jacket},{1.98,1.4,jacket},{2.18,1,sheath} }
            local length=pos:Distance(following or prev)
            for j=1,#order do
                local row=order[sign==1 and j or #order+1-j]
                ring(pos+dir*(row[1]*sign*math.min(1,length/2.26)),dir,radius*row[2],row[3])
            end
        else ring(pos,dir,radius,sheath) end
    end
    local function vertex(v)
        mesh.Position(v[1])
        mesh.Color(v[2],v[3],v[4],255)
        mesh.AdvanceVertex()
    end
    local m=Mesh(mat)
    mesh.Begin(m,MATERIAL_TRIANGLES,(#rings-1)*16)
    for i=2,#rings do
        local a,b=rings[i-1],rings[i]
        for j=1,8 do
            local k=j%8+1
            vertex(a[j]) vertex(a[k]) vertex(b[j])
            vertex(a[k]) vertex(b[k]) vertex(b[j])
        end
    end
    mesh.End()
    release(l)
    l.mesh=m
    l.marked=marked
end
local links,queue,first,last={}, {},1,0
local floors={}
local function nearFloor(l,floor)
    local radius=floor.radius
    if l.mid and l.mid:DistToSqr(floor.pos)>(l.extent+radius)^2 then return false end
    local function nearSegment(a,b)
        local d=b-a
        local length=d:LengthSqr()
        local t=length>0 and math.Clamp((floor.pos-a):Dot(d)/length,0,1) or 0
        return (a+d*t):DistToSqr(floor.pos)<=radius^2
    end
    local path=l.path
    if not path or #path<2 then return nearSegment(l.pos,l.target) end
    for i=2,#path do if nearSegment(path[i-1][1],path[i][1]) then return true end end
    return false
end
local function enqueue(l)
    if l.queued then return end
    l.queued=true last=last+1 queue[last]=l
end
local function update(e,k,d,old)
    local data=e:GetNWString(S.RouteKeys[k],"")
    local draft=S.RouteDraft
    if draft and draft.e==e and draft.k==k then data=draft.data end
    local pos,ang,target,rot=e:GetPos(),e:GetAngles(),d:GetPos(),d:GetAngles()
    local l=old or {}
    local model,destModel=e:GetModel(),d:GetModel()
    if l.d~=d or l.raw~=data or pos:DistToSqr(l.pos)>.25 or target:DistToSqr(l.target)>.25 or l.ang~=ang or l.rot~=rot
        or l.model~=model or l.destModel~=destModel or (not l.job and l.floorDirty) then
        release(l)
        l.stable=RealTime()+.45
        if l.d~=d then l.path=nil end
        l.e,l.k,l.d,l.raw=e,k,d,data
        l.pos,l.ang,l.target,l.rot=pos,ang,target,rot
        l.model,l.destModel,l.floorDirty=model,destModel,nil
        l.col=color(e,k)
        l.job=coroutine.create(build)
        enqueue(l)
    end
    return l
end
local function scan()
    if not enabled:GetBool() and not S.RouteDraft then
        for _,l in pairs(links) do release(l) end
        links,queue,first,last={},{},1,0
        return
    end
    local nextFloors,changed={},{}
    for e in pairs(S.Known) do
        if IsValid(e) and S.IsCableFloor(e) then
            local pos,ang,model=e:GetPos(),e:GetAngles(),e:GetModel()
            local f=floors[e]
            if not f or f.ang~=ang or f.model~=model or f.pos:DistToSqr(pos)>.25 then
                if f then changed[#changed+1]=f end
                local size=S.GuideSizes[e.LPProduct]
                local radius=e.BoundingRadius and e:BoundingRadius() or (size and math.sqrt(size[1]^2+size[2]^2+size[3]^2) or 100)
                f={pos=pos,ang=ang,model=model,radius=radius+80}
                changed[#changed+1]=f
            end
            nextFloors[e]=f
        end
    end
    for e,f in pairs(floors) do if not nextFloors[e] then changed[#changed+1]=f end end
    floors=nextFloors
    if #changed>0 then
        for _,l in pairs(links) do
            for _,f in ipairs(changed) do
                if nearFloor(l,f) then l.floorDirty=true break end
            end
        end
    end
    local nextLinks={}
    for e in pairs(S.Known) do
        if IsValid(e) and e.LPDevice and e.LPKind~="supply" then
            for k=1,2 do
                local d=S.RouteTarget(e,k)
                if IsValid(d) then
                    local id=e:EntIndex()*2+k
                    local old=links[id]
                    if old and old.e~=e then release(old) old.job=nil old=nil end
                    nextLinks[id]=update(e,k,d,old)
                end
            end
        end
    end
    for id,l in pairs(links) do if not nextLinks[id] then release(l) l.job=nil end end
    links=nextLinks
end
timer.Create("LP_SonoCables",.35,0,scan)
hook.Add("Think","LP_SonoCableBuild",function()
    local now=RealTime()
    local eye=EyePos()
    local marked=highlight:GetBool()
    for _,l in pairs(links) do
        -- Une seule reconstruction par image, même au changement de couleur.
        local refresh=l.mesh and l.marked~=marked
        if l.path and not l.job and (refresh or (not l.mesh and l.stable and now>l.stable)) and eye:DistToSqr(l.mid)<l.range then
            l.stable=nil
            sleeve(l,marked)
            break
        end
    end
    for i=1,14 do
        if first>last then first,last=1,0 return end
        local l=queue[first]
        queue[first]=nil first=first+1 l.queued=false
        if l.job and IsValid(l.e) and IsValid(l.d) then
            local ok,err=coroutine.resume(l.job,l)
            if not ok then ErrorNoHalt("[LP Sono] "..tostring(err).."\n") end
            if coroutine.status(l.job)=="dead" then l.job=nil else enqueue(l) end
        end
    end
end)

local function drawLine(l,selected,eye,marked,pixel)
    local path=l.path
    local w=l.k==2 and .84 or .68
    local shade=selected and mint or marked and l.col or rubber
    if selected then w=math.max(w,.9) end
    render.SetMaterial(mat)
    render.StartBeam(#path)
    for _,v in ipairs(path) do
        -- Maintenir environ 1,4 pixel sans épaissir les sections proches.
        local width=math.Clamp(eye:Distance(v[1])*pixel,w,2.4)
        render.AddBeam(v[1],width,v[2],shade)
    end
    render.EndBeam()
    local p=l.plugs
    if eye:DistToSqr(p[1])<480^2 or eye:DistToSqr(p[4])<480^2 or selected then
        render.SetColorMaterial()
        local function connector(a,b)
            local axis=(b-a):GetNormalized()
            render.DrawBeam(a,a+axis*1.6,w*1.85,0,1,plug)
            render.DrawBeam(a+axis*.4,a+axis*.8,w*1.98,0,1,l.col)
        end
        connector(p[1],p[2])
        connector(p[4],p[3])
    end
    if selected and #l.anchors>0 then
        render.SetColorMaterial()
        for _,a in ipairs(l.anchors) do
            render.DrawSphere(a.pos,1.25,6,4,mint)
        end
    end
end
function S.ReleaseCables()
    for _,l in pairs(links) do release(l) end
end
hook.Add("ShutDown","LP_SonoCableRelease",S.ReleaseCables)
local function candidate(r)
    local tr=LocalPlayer():GetEyeTrace()
    local point=S.RouteAnchor(tr)
    if not point then return end
    local pos=point.pos
    local prev=r.points[#r.points] and r.points[#r.points].pos or r.e:GetPos()
    local dist=r.length-prev:Distance(r.d:GetPos())+prev:Distance(pos)+pos:Distance(r.d:GetPos())
    return pos,dist<=r.limit and #r.points<S.RouteMax and EyePos():DistToSqr(pos)<=260^2 and prev:DistToSqr(pos)>=16
end
local lastPass,lastCount=-1,0
local function drawCables(depth,sky,sky3D)
    if depth or sky or sky3D then return end
    lastPass,lastCount=FrameNumber(),0
    if not next(links) and not S.RouteDraft then return end
    local marked=highlight:GetBool()
    local eye,r=EyePos(),S.RouteDraft
    local visible=enabled:GetBool()
    local bound=false
    local pixel=2.8/math.max(ScrW(),640)
    for _,l in pairs(links) do
        local selected=r and r.e==l.e and r.k==l.k
        if l.path and IsValid(l.e) and IsValid(l.d) and (selected or (visible and eye:DistToSqr(l.mid)<l.range)) then
            -- Garder le tube près du regard, même si le milieu du câble
            -- est loin sur un trajet très long.
            local dist=math.max(0,eye:Distance(l.mid)-l.extent)
            if l.mesh and not selected and dist*pixel<.85 then
                if not bound then render.SetMaterial(mat) bound=true end
                l.mesh:Draw()
            else
                drawLine(l,selected,eye,marked,pixel)
                bound=false
            end
            lastCount=lastCount+1
        end
    end
    if r and IsValid(r.e) and IsValid(r.d) then
        local p,ok=candidate(r)
        if p then
            local col=ok and mint or red
            local prev=r.points[#r.points]
            render.SetColorMaterial()
            render.DrawBeam(prev and prev.pos or socket(r.e,r.k),p,.45,0,1,col)
            render.DrawBeam(p,socket(r.d,r.k,r.e),.35,0,1,col)
            render.DrawSphere(p,1.35,8,6,col)
        end
    end
end
hook.Add("PostDrawOpaqueRenderables","LP_SonoCables",drawCables)
-- Certains modes de rendu sautent la passe opaque.
hook.Add("PostDrawTranslucentRenderables","LP_SonoCableFallback",function(depth,sky,sky3D)
    if lastPass~=FrameNumber() then drawCables(depth,sky,sky3D) end
end)
function S.CableStatus()
    local audio,dmx,power,ready=0,0,0,0
    for _,l in pairs(links) do
        if l.k==2 then power=power+1
        elseif l.col==purple then dmx=dmx+1
        else audio=audio+1 end
        if l.path then ready=ready+1 end
    end
    local mode=not enabled:GetBool() and "masqués" or highlight:GetBool() and "couleurs" or "normal"
    return string.format("Câbles (%s) | audio %d | DMX %d | secteur %d | tracés %d | envoyés au rendu %d",
        mode,audio,dmx,power,ready,FrameNumber()-lastPass<=1 and lastCount or 0)
end
concommand.Add("lp_sono_cables_check",function()
    print("[LP] "..S.CableStatus())
end)
hook.Add("HUDPaint","LP_SonoRouteHUD",function()
    local r=S.RouteDraft
    if not r then return end
    if not IsValid(r.e) or not IsValid(r.d) then S.RouteDraft=nil return end
    local x,y=ScrW()/2,ScrH()*.77
    draw.RoundedBox(7,x-275,y,550,72,Color(12,16,24,235))
    local name=r.k==2 and "SECTEUR" or (S.IsAudio(r.e) or r.e.LPKind=="mic") and "AUDIO" or "DMX"
    draw.SimpleText(name.."    /    "..#r.points.." sur 12 attaches    •    "..math.ceil(r.length).." / "..r.limit.." u","DermaDefaultBold",x,y+12,color(r.e,r.k),TEXT_ALIGN_CENTER)
    draw.SimpleText("E   Poser      Alt + E   Retirer      Maj + E   Valider      Ctrl + E   Annuler","DermaDefaultBold",x,y+40,color_white,TEXT_ALIGN_CENTER)
end)
net.Receive("lp_sono_routes",function()
    local e,k,data=net.ReadEntity(),net.ReadUInt(2),net.ReadString()
    if not IsValid(e) then S.RouteDraft=nil scan() return end
    if k==0 then
        local menu=S.UI.menu()
        for i=1,2 do
            local n=i
            if IsValid(S.RouteTarget(e,n)) then
                local name=n==2 and "Alimentation" or (S.IsAudio(e) or e.LPKind=="mic") and "Audio" or "DMX / horloge"
                local function command(mode)
                    if IsValid(e) then RunConsoleCommand("lp_sono_route",tostring(e:EntIndex()),tostring(n),mode) end
                end
                menu:AddOption(name.."   •   Tracer / modifier",function() command("edit") end)
                if data:sub(n,n)=="1" then
                    menu:AddOption(name.."   •   Reprendre le dernier trajet",function() command("copy") end)
                end
                if e:GetNWString(S.RouteKeys[n],"")~="" then
                    menu:AddOption(name.."   •   Retour au trajet automatique",function() command("reset") end)
                end
            end
        end
        menu:Open(ScrW()/2,ScrH()/2)
        return
    end
    local d=S.RouteTarget(e,k)
    if not IsValid(d) then return end
    local points=S.DecodeRoute(data) or {}
    S.RouteDraft={e=e,d=d,k=k,data=data,points=points,length=S.RouteLength(e,d,points),limit=S.RouteLimit(e,d,k)}
    scan()
end)

