-- oink.industries
-- lua source: addons/kvn_physique/lua/autorun/kaven_physics_guard.lua





if SERVER then AddCSLuaFile() end
if CLIENT then
    local function lock(name,value)
        if GetConVar(name) then RunConsoleCommand(name,value) end
        cvars.AddChangeCallback(name,function(_,_,new)
            if new~=value then timer.Simple(0,function() RunConsoleCommand(name,value) end) end
        end,"Kaven.PhysicsPolicy")
    end
    timer.Simple(0,function() lock("precision_freeze","1") lock("advdupe2_paste_unfreeze","0") end)
    return
end

KavenPhysicsGuard=KavenPhysicsGuard or {tracked={},list={},cursor=1}
local G=KavenPhysicsGuard






local function machine(ent,class)
    if ent.PhysgunDisabled then return true end
    local g=gProtect and gProtect.data and gProtect.data.ghosting
    return istable(g) and istable(g.entities) and g.entities[class]==true
end
local function eligible(ent)
    if not IsValid(ent) or ent:IsPlayer() or ent:IsNPC() or ent:IsVehicle() or ent:IsWeapon() then return false end
    local class=ent:GetClass()
    if machine(ent,class) then return false end
    if class:find("vehicle",1,true) or class:find("wheel",1,true) or IsValid(ent:GetParent()) then return false end
    if ent:CreatedByMap() or ent:GetMoveType()~=MOVETYPE_VPHYSICS then return false end
    return IsValid(ent:GetPhysicsObject())
end
G.Eligible=eligible



local meshCache=setmetatable({},{__mode="k"})
local worldCache=setmetatable({},{__mode="k"})
local function addAxis(list,seen,v)
    if v:LengthSqr()<.000001 then return end
    v=v:GetNormalized()
    if v.x<-.00001 or (math.abs(v.x)<.00001 and v.y<-.00001) or (math.abs(v.x)<.00001 and math.abs(v.y)<.00001 and v.z<0) then v=-v end
    local key=string.format("%.4f/%.4f/%.4f",v.x,v.y,v.z)
    if not seen[key] then seen[key]=true list[#list+1]=v end
end
local function geometry(phys)
    if meshCache[phys]~=nil then return meshCache[phys] or nil end
    local meshes=phys:GetMeshConvexes()
    if not meshes or #meshes>64 then meshCache[phys]=false return end
    local out={}
    for _,triangles in ipairs(meshes) do
        if #triangles>1536 then meshCache[phys]=false return end
        local s={vertices={},normals={},edges={}}
        local points,normals,edges={},{},{}
        for i=1,#triangles,3 do
            local a,b,c=triangles[i].pos,triangles[i+1].pos,triangles[i+2].pos
            for _,v in ipairs({a,b,c}) do
                local key=string.format("%.5f/%.5f/%.5f",v.x,v.y,v.z)
                if not points[key] then points[key]=true s.vertices[#s.vertices+1]=v end
            end
            addAxis(s.normals,normals,(b-a):Cross(c-a))
            addAxis(s.edges,edges,b-a) addAxis(s.edges,edges,c-b) addAxis(s.edges,edges,a-c)
        end
        if #s.vertices>256 or #s.edges>256 or #s.normals>256 then meshCache[phys]=false return end
        out[#out+1]=s
    end
    meshCache[phys]=out
    return out
end
local function shapes(ent)
    if ent:IsPlayer() then
        local a,b=ent:WorldSpaceAABB()
        local axes={Vector(1,0,0),Vector(0,1,0),Vector(0,0,1)}
        local vertices={}
        for _,x in ipairs({a.x,b.x}) do for _,y in ipairs({a.y,b.y}) do for _,z in ipairs({a.z,b.z}) do vertices[#vertices+1]=Vector(x,y,z) end end end
        return {{vertices=vertices,normals=axes,edges=axes,mins=a,maxs=b}}
    end
    if ent:GetPhysicsObjectCount()~=1 then return end
    local phys=ent:GetPhysicsObject()
    if not IsValid(phys) then return end
    local localShapes=geometry(phys)
    if not localShapes then return end
    local pos,ang=phys:GetPos(),phys:GetAngles()
    local cached=worldCache[phys]
    if cached and cached.pos==pos and cached.ang==ang then return cached.shapes end
    local result={}
    local matrix=phys:GetPositionMatrix()
    for _,s in ipairs(localShapes) do
        local w={vertices={},normals={},edges={},mins=Vector(math.huge,math.huge,math.huge),maxs=Vector(-math.huge,-math.huge,-math.huge)}
        for _,v in ipairs(s.vertices) do
            local p=matrix*v w.vertices[#w.vertices+1]=p
            w.mins.x=math.min(w.mins.x,p.x) w.mins.y=math.min(w.mins.y,p.y) w.mins.z=math.min(w.mins.z,p.z)
            w.maxs.x=math.max(w.maxs.x,p.x) w.maxs.y=math.max(w.maxs.y,p.y) w.maxs.z=math.max(w.maxs.z,p.z)
        end
        for _,key in ipairs({"normals","edges"}) do
            for _,v in ipairs(s[key]) do local axis=Vector(v.x,v.y,v.z) axis:Rotate(ang) w[key][#w[key]+1]=axis end
        end
        result[#result+1]=w
    end
    worldCache[phys]={pos=pos,ang=ang,shapes=result}
    return result
end
local function convexOverlap(a,b,budget)
    if not util.IsBoxIntersectingBox(a.mins,a.maxs,b.mins,b.maxs) then return false end
    local axes,seen={},{}
    for _,n in ipairs(a.normals) do addAxis(axes,seen,n) end
    for _,n in ipairs(b.normals) do addAxis(axes,seen,n) end
    for _,ea in ipairs(a.edges) do for _,eb in ipairs(b.edges) do
        budget.pairs=budget.pairs+1 if budget.pairs>4096 then return nil end
        addAxis(axes,seen,ea:Cross(eb))
    end end
    for _,axis in ipairs(axes) do
        budget.dots=budget.dots+#a.vertices+#b.vertices
        if budget.dots>50000 then return nil end
        local amin,amax,bmin,bmax=math.huge,-math.huge,math.huge,-math.huge
        for _,v in ipairs(a.vertices) do local p=v:Dot(axis) amin=math.min(amin,p) amax=math.max(amax,p) end
        for _,v in ipairs(b.vertices) do local p=v:Dot(axis) bmin=math.min(bmin,p) bmax=math.max(bmax,p) end

        if math.min(amax,bmax)-math.max(amin,bmin)<=.2 then return false end
    end
    return #axes>0
end
function G.MeshOverlap(ent,other,budget)
    local a,b=shapes(ent),shapes(other)
    if not a or not b then return nil end
    for _,sa in ipairs(a) do for _,sb in ipairs(b) do
        local hit=convexOverlap(sa,sb,budget)
        if hit==nil then return nil end
        if hit then return true end
    end end
    return false
end



function G.PairCanCollide(a,b)
    for _,kind in ipairs({"NoCollide","Axis"}) do
        for _,c in ipairs(constraint.FindConstraints(a,kind)) do
            if ((c.Ent1==a and c.Ent2==b) or (c.Ent1==b and c.Ent2==a))
                and (kind=="NoCollide" or c.nocollide==true or c.nocollide==1) then return false end
        end
    end
    return true
end







local function mobile(other)
    if other:IsPlayer() then return true end
    local p=other:GetPhysicsObject()
    return IsValid(p) and p:IsMotionEnabled()
end
G.Mobile=mobile

function G.Overlaps(ent,mobilesOnly)
    local mins,maxs=ent:WorldSpaceAABB()
    local a,b=ent:OBBMins(),ent:OBBMaxs()
    local inset=Vector(math.min(.6,(b.x-a.x)*.05),math.min(.6,(b.y-a.y)*.05),math.min(.6,(b.z-a.z)*.05))
    local budget={dots=0,pairs=0}
    for _,other in ipairs(ents.FindInBox(mins,maxs)) do
        if other~=ent and IsValid(other) and not other:IsWorld() and not IsValid(other:GetParent())
            and (other:IsPlayer() or (other:GetSolid()~=SOLID_NONE and IsValid(other:GetPhysicsObject())))
            and (not mobilesOnly or mobile(other)) then
            if util.IsOBBIntersectingOBB(ent:GetPos(),ent:GetAngles(),a+inset,b-inset,
                other:GetPos(),other:GetAngles(),other:OBBMins(),other:OBBMaxs(),0) then
                if G.PairCanCollide(ent,other) and G.MeshOverlap(ent,other,budget)==true then return true end
            end
        end
    end
    return false
end

function G.Ghost(ent)
    if not eligible(ent) or not gProtect or not gProtect.GhostHandler then return end
    ent.KavenCollisionGhost=true

    gProtect.GhostHandler(ent,true,false,true,true)
    for i=0,ent:GetPhysicsObjectCount()-1 do
        local p=ent:GetPhysicsObjectNum(i)
        if IsValid(p) then p:EnableMotion(false) end
    end
end

function G.Check(ent,placement)
    if not eligible(ent) then return end
    local phys=ent:GetPhysicsObject()
    if ent.sppghosted and not placement then return end
    if placement then
        if G.Overlaps(ent,not phys:IsMotionEnabled()) then G.Ghost(ent) end
    elseif phys:IsMotionEnabled() and not phys:IsAsleep() and phys:IsPenetrating() then
        ent.KavenPenetratingSince=ent.KavenPenetratingSince or CurTime()
        if CurTime()-ent.KavenPenetratingSince>=.1 then G.Ghost(ent) end
    else ent.KavenPenetratingSince=nil end
end

function G.Track(ent)
    if not eligible(ent) or (G.tracked[ent] and ent.KavenPhysicsGuardVersion==4) then return end
    for id,cb in pairs(ent:GetCallbacks("PhysicsCollide") or {}) do
        if (debug.getinfo(cb,"S").source or ""):find("kaven_physics_guard.lua",1,true) then ent:RemoveCallback("PhysicsCollide",id) end
    end
    if not G.tracked[ent] then G.list[#G.list+1]=ent end
    G.tracked[ent]=true
    ent.KavenPhysicsGuardVersion=4
    ent:AddCallback("PhysicsCollide",function(e,data)
        if not eligible(e) or e.sppghosted or not IsValid(data.HitEntity) or data.HitEntity:IsWorld() then return end
        if not G.PairCanCollide(e,data.HitEntity) then return end

        if (data.Speed or 0)<80 and not e:GetPhysicsObject():IsPenetrating() then return end
        local now=CurTime()
        if now>(e.KavenCollisionWindow or 0) then e.KavenCollisionWindow=now+.3 e.KavenCollisionCount=0 end
        e.KavenCollisionCount=(e.KavenCollisionCount or 0)+1
        if e.KavenCollisionCount<6 or e.KavenCollisionPending then return end
        e.KavenCollisionPending=true
        timer.Simple(0,function()
            if not IsValid(e) then return end
            e.KavenCollisionPending=nil
            if eligible(e) and e:GetPhysicsObject():IsMotionEnabled() then G.Ghost(e) end
        end)
    end)
end

local function placed(ent)
    if not IsValid(ent) then return end
    G.Track(ent)

    timer.Simple(0,function() G.Check(ent,true) end)
end
hook.Add("PlayerSpawnedProp","Kaven.PhysicsGuard",function(_,_,e) placed(e) end)
hook.Add("PlayerSpawnedSENT","Kaven.PhysicsGuard",function(_,e) placed(e) end)
hook.Add("playerBoughtCustomEntity","Kaven.PhysicsGuard",function(_,_,e) placed(e) end)
hook.Add("PhysgunDropped","Kaven.PhysicsGuard",function(_,e) placed(e) end)
hook.Add("OnPhysgunFreeze","Kaven.PhysicsGuard",function(_,_,e) placed(e) end)
hook.Add("OnPhysgunPickup","Kaven.PhysicsGuard",function(_,e) G.Track(e) end)
hook.Add("OnEntityCreated","Kaven.PhysicsGuard",function(e)
    timer.Simple(.2,function()
        if eligible(e) and gProtect and IsValid(gProtect.GetOwner(e)) then G.Track(e) G.Check(e,false) end
    end)
end)


timer.Create("Kaven.PhysicsGuard",.1,0,function()
    for _=1,math.min(128,#G.list) do
        if G.cursor>#G.list then G.cursor=1 end
        local ent=G.list[G.cursor]
        if not IsValid(ent) then
            G.tracked[ent]=nil
            G.list[G.cursor]=G.list[#G.list]
            G.list[#G.list]=nil
        else G.Check(ent,false) G.cursor=G.cursor+1 end
    end
end)

local function install()
    if not gProtect or not gProtect.GhostHandler then return end
    if G.wrapper and gProtect.GhostHandler==G.wrapper then
        local base=G.BaseGhost
        if not base then
            for i=1,20 do local n,v=debug.getupvalue(G.wrapper,i) if n=="original" then base=v break end end
        end
        if base then gProtect.GhostHandler=base end
    end
    local original=gProtect.GhostHandler
    G.BaseGhost=original
    G.wrapper=function(ent,todo,nofreeze,closedloop,ignore)
        if eligible(ent) and not todo and (G.tracked[ent] or ent.KavenCollisionGhost) then
            local phys=ent:GetPhysicsObject()
            if G.Overlaps(ent,IsValid(phys) and not phys:IsMotionEnabled()) then
                ent.KavenCollisionGhost=true
                return original(ent,true,false,true,true)
            elseif ent.KavenCollisionGhost and ent.SPPData then


                local d=ent.SPPData
                ent:SetRenderMode(d.rendermode or RENDERMODE_NORMAL)
                ent:SetCollisionGroup(d.collision or COLLISION_GROUP_NONE)
                if d.color then ent:SetColor(d.color) end
                ent:SetMaterial(d.material or "")
                ent.SPPData=nil ent.sppghosted=false ent.KavenCollisionGhost=nil
                return false
            end
        end
        return original(ent,todo,nofreeze,closedloop,ignore)
    end
    gProtect.GhostHandler=G.wrapper
end
install()
hook.Add("InitPostEntity","Kaven.PhysicsGuard",function()
    install()
    for _,e in ipairs(ents.GetAll()) do
        if eligible(e) and gProtect and IsValid(gProtect.GetOwner(e)) then G.Track(e) end
    end
end)
timer.Simple(1,install)




hook.Add("CanPlayerUnfreeze","Kaven.PhysicsGuard",function(ply,ent)
    if not eligible(ent) then return end
    if G.Overlaps(ent,false) then
        local now=CurTime()
        if IsValid(ply) and now>(ply.KavenUnfreezeWarn or 0) then
            ply.KavenUnfreezeWarn=now+3
            if DarkRP and DarkRP.notify then DarkRP.notify(ply,1,5,"Ce prop est imbriqué dans un autre : il reste gelé. Déplace-le d'abord.") end
        end
        return false
    end
end)







for _,e in ipairs(ents.GetAll()) do
    if IsValid(e) and e.KavenCollisionGhost and e.sppghosted then
        if machine(e,e:GetClass()) then
            local d=e.SPPData
            if d then
                e:SetRenderMode(d.rendermode or RENDERMODE_NORMAL)
                e:SetCollisionGroup(d.collision or COLLISION_GROUP_NONE)
                if d.color then e:SetColor(d.color) end
                e:SetMaterial(d.material or "")
            end
            e.SPPData=nil e.sppghosted=false e.KavenCollisionGhost=nil
            if not e.PhysgunDisabled or e:GetClass()=="zrush_drillpipe_holder" then
                for i=0,e:GetPhysicsObjectCount()-1 do
                    local p=e:GetPhysicsObjectNum(i)
                    if IsValid(p) then p:EnableMotion(true) p:Wake() end
                end
            end
        elseif eligible(e) and gProtect and gProtect.GhostHandler then
            local p=e:GetPhysicsObject()
            if IsValid(p) and not p:IsMotionEnabled() then gProtect.GhostHandler(e,false) end
        end
    end
end

