-- oink.industries
-- lua source: addons/floridarp_toolgun_menuc/lua/frp_toolcontext/gates.lua
local T=FRPToolContext
local C=T.Config.Gates
local G={Frame="frptc_security_gate",Leaf="frptc_security_leaf"}
T.Gates=G
local ID="FRPTC.Gate"
local function playerOK(p) return IsValid(p) and p:IsPlayer() and p:Alive() end
local function active(p,classes)
    if not playerOK(p) then return false end
    local w=p:GetActiveWeapon(); return IsValid(w) and classes[w:GetClass()]==true
end
function G.Part(ent)
    return IsValid(ent) and (ent:GetClass()==G.Frame or ent:GetClass()==G.Leaf)
end
function G.Root(ent)
    if not G.Part(ent) then return end
    if ent:GetClass()==G.Frame then return ent end
    local root=ent:GetGateFrame()
    if IsValid(root) and root:GetClass()==G.Frame then return root end
end
function G.Door(ent)
    return IsValid(ent) and C.DoorClasses[ent:GetClass()] and not ent:IsVehicle()
        and isfunction(ent.CreatedByMap) and ent:CreatedByMap()
        and isfunction(ent.isDoor) and ent:isDoor()
end
function G.Access(ply,door)
    if not IsValid(ply) or not ply:IsPlayer() or not G.Door(door) then return false end
    if T.Staff(ply) then return true end
    if not isfunction(door.getDoorOwner) or not IsValid(door:getDoorOwner()) then return false end
    if isfunction(door.getKeysNonOwnable) and door:getKeysNonOwnable() then return false end
    return isfunction(door.isKeysOwnedBy) and door:isKeysOwnedBy(ply) and true or false
end
function G.Type(garage) return garage and C.Garage or C.Normal end
function G.Range(p,tr,limit)
    return playerOK(p) and tr and tr.HitPos and tr.HitPos:DistToSqr(p:GetShootPos())<=limit*limit
end
function G.Floor(tr)
    if not tr or not tr.HitNormal or tr.HitNormal.z<0.65 or not tr.HitPos then return false end
    if tr.HitWorld then return true end
    local ent=tr.Entity
    return IsValid(ent) and not G.Door(ent) and not G.Part(ent) and isfunction(ent.CreatedByMap)
        and ent:CreatedByMap() and ent:GetMoveType()==MOVETYPE_NONE
end
local function bounds(door,garage)
    if not G.Door(door) then return end
    local lo,hi=door:OBBMins(),door:OBBMaxs()
    local x,y,z=hi.x-lo.x,hi.y-lo.y,hi.z-lo.z
    local w,d=math.max(x,y),math.min(x,y)
    local k=G.Type(garage)
    if w<k.MinWidth or w>k.MaxWidth or z<k.MinHeight or z>k.MaxHeight or d<=0 or d>k.MaxDepth then return end
    return lo,hi,w,z,d,x<=y
end
function G.Geometry(ply,door,side,garage)
    local lo,hi,w,h,d,xThin=bounds(door,garage)
    if not lo or not isfunction(door.GetInternalVariable) then return end
    local prop=door:GetClass()=="prop_door_rotating"
    if tonumber(door:GetInternalVariable(prop and "m_eDoorState" or "m_toggle_state"))~=(prop and 0 or 1) then return end
    local center=door:LocalToWorld((lo+hi)*0.5)
    local axis=xThin and Vector(1,0,0) or Vector(0,1,0)
    local normal=door:LocalToWorld(axis)-door:LocalToWorld(Vector(0,0,0))
    normal.z=0
    if normal:LengthSqr()<0.5 then return end
    normal:Normalize()
    local dir=normal:Dot((side or ply:GetShootPos())-center)
    if math.abs(dir)<2 then dir=normal:Dot(ply:GetShootPos()-center) end
    if dir<0 then normal=-normal end
    return center+normal*(d/2+C.Offset),Angle(0,normal:Angle().y,0),w,h
end
function G.CanMove(p,ent)
    local root=G.Root(ent)
    if not playerOK(p) or not IsValid(root) or (root:GetGateOwner()~=p and not T.Staff(p)) or root:GetGateMoving() then return false end
    if SERVER and not G.Access(p,root:GetGateDoor()) then return false end
    if ent~=root and root:GetGateOpen() then return false end
    return true
end
-- Both faces of the doorway, never the lateral sides.
function G.Face(p,root)
    if not playerOK(p) or not IsValid(root) then return false end
    local q=root:WorldToLocal(p:GetShootPos())
    return math.abs(q.x)>=5 and math.abs(q.y)<=root:GetGateWidth()/2+4
end
-- Explicit collision shape also used by client prediction; only these gate entities.
function G.CollisionBox(ent)
    local w,h
    if ent:GetClass()==G.Frame then
        w,h=ent:GetGateWidth(),ent:GetGateHeight()
        if w<=0 or h<=0 then return end
        return Vector(-2,-w/2,-h/2),Vector(2,-w/2+3,h/2)
    elseif ent:GetClass()==G.Leaf then
        w,h=ent:GetLeafWidth(),ent:GetLeafHeight()
        if w<=0 or h<=0 then return end
        return Vector(-2,0,-h/2),Vector(2,w,h/2)
    end
end
function G.PrepareCollision(ent)
    local lo,hi=G.CollisionBox(ent)
    if not lo then return end
    local key=table.concat({lo.x,lo.y,lo.z,hi.x,hi.y,hi.z},":")
    if ent.FRPCollisionKey==key then return end
    ent.FRPCollisionKey=key
    ent:SetCollisionBounds(lo,hi)
    ent:SetCustomCollisionCheck(true)
    if IsValid(ent.FRPCollide) then ent.FRPCollide:Destroy() end
    if isfunction(CreatePhysCollideBox) then
        ent.FRPCollide=CreatePhysCollideBox(lo,hi)
        if IsValid(ent.FRPCollide) then ent:EnableCustomCollisions(true) end
    end
end
function G.TestCollision(ent,start,delta,isbox,extents)
    G.PrepareCollision(ent)
    if not IsValid(ent.FRPCollide) then return true end -- default engine collision fallback
    local mins,maxs=Vector(0,0,0),Vector(0,0,0)
    if isbox then mins=Vector(-extents.x,-extents.y,0); maxs=Vector(extents.x,extents.y,extents.z*2) end
    local hit,normal,fraction=ent.FRPCollide:TraceBox(ent:GetPos(),ent:GetAngles(),start,start+delta,mins,maxs)
    if not hit then return end
    return {HitPos=hit,Normal=normal,Fraction=fraction}
end
function G.ReleaseCollision(ent)
    if IsValid(ent.FRPCollide) then ent.FRPCollide:Destroy() end
    ent.FRPCollide=nil
end
hook.Add("ShouldCollide",ID..".DoorCollision",function(a,b)
    local root=G.Root(a)
    if IsValid(root) then
        if root:GetGateDoor()==b or G.Root(b)==root then return false end
        if IsValid(b) and b:IsPlayer() then return true end
    end
    root=G.Root(b)
    if IsValid(root) then
        if root:GetGateDoor()==a then return false end
        if IsValid(a) and a:IsPlayer() then return true end
    end
end,rawget(_G,"HOOK_HIGH"))
local function canPick(p,ent,tr)
    local root=G.Root(ent); tr=tr or (IsValid(p) and p:GetEyeTrace())
    return IsValid(root) and not root:GetGateOpen() and not root:GetGateMoving() and active(p,C.Lockpick)
        and G.Range(p,tr,C.UseDistance) and tr.Entity==ent and G.Face(p,root)
end
hook.Add("canLockpick",ID..".Pick",function(p,ent,tr)
    if G.Part(ent) then return canPick(p,ent,tr) and true or false end
end)
hook.Add("lockpickTime",ID..".Duration",function(p,ent) if G.Part(ent) then return C.PickTime end end)
-- Only the new grid classes are touched by these physics hooks.
hook.Add("PhysgunPickup",ID..".OwnPhysgun",function(p,ent)
    if G.Part(ent) and not G.CanMove(p,ent) then return false end
end)
hook.Add("GravGunPickupAllowed",ID..".NoGravity",function(p,ent) if G.Part(ent) then return false end end)
hook.Add("GravGunPunt",ID..".NoPunt",function(p,ent) if G.Part(ent) then return false end end)
hook.Add("CanPlayerUnfreeze",ID..".Freeze",function(p,ent)
    if not G.Part(ent) then return end
    local root=G.Root(ent)
    if G.CanMove(p,ent) or (SERVER and IsValid(root) and root.HeldBy==p) then return end
    return false
end)
if CLIENT then
    hook.Add("onLockpickCompleted",ID..".SuppressClient",function(p,success,ent) if G.Part(ent) then return true end end)
    return
end
resource.AddFile("materials/frptc_security/steel.vmt")
resource.AddFile("materials/frptc_security/steel.vtf")
resource.AddFile("materials/frptc_security/steel_normal.vtf")

local function bestDoor(p,point,garage)
    local best,score
    local k=G.Type(garage)
    for class in pairs(C.DoorClasses) do
        for _,door in ipairs(ents.FindByClass(class)) do
            local lo,hi,_,h,_,xThin=bounds(door,garage)
            if lo then
                local q=door:WorldToLocal(point)
                local dx=math.max(lo.x-q.x,0,q.x-hi.x)
                local dy=math.max(lo.y-q.y,0,q.y-hi.y)
                local normal=xThin and dx or dy
                local lateral=xThin and dy or dx
                local height=math.abs(q.z-lo.z)
                local s=normal*normal+lateral*lateral+height*height
                if normal<=k.FloorRange and lateral<=k.Lateral and height<=k.Height and (not score or s<score) then
                    local target=door:LocalToWorld(Vector(math.Clamp(q.x,lo.x+0.1,hi.x-0.1),
                        math.Clamp(q.y,lo.y+0.1,hi.y-0.1),lo.z+math.min(20,h/4)))
                    local tr=util.TraceLine({start=point+Vector(0,0,20),endpos=target,filter=p,mask=MASK_SOLID})
                    local gate=G.Root(tr.Entity)
                    if not tr.StartSolid and (not tr.Hit or tr.Entity==door or IsValid(gate) and gate:GetGateDoor()==door) then best,score=door,s end
                end
            end
        end
    end
    return best
end
function G.Count(p,garage)
    local n=0
    for _,ent in ipairs(ents.FindByClass(G.Frame)) do
        if ent:GetGateOwner()==p and ent:GetGateGarage()==(garage==true) then n=n+1 end
    end
    return n
end
function G.ForDoor(door)
    for _,ent in ipairs(ents.FindByClass(G.Frame)) do if ent:GetGateDoor()==door then return ent end end
end
function G.CanPlace(p,tr,garage)
    local k=G.Type(garage)
    if not G.Range(p,tr,k.Range) or p:InVehicle() then return false,"Approchez-vous du sol au pied de la porte." end
    local door,side
    if G.Door(tr.Entity) then door,side=tr.Entity,p:GetShootPos()
    elseif G.Floor(tr) then door,side=bestDoor(p,tr.HitPos,garage),tr.HitPos
    else return false,"Visez la porte fermee ou le sol du cote interieur." end
    if not IsValid(door) then return false,"Aucune porte compatible pres du sol vise." end
    if not G.Access(p,door) then return false,"Vous devez posseder ou coposseder cette porte." end
    if IsValid(G.ForDoor(door)) then return false,"Une grille existe deja pour cette porte." end
    if G.Count(p,garage)>=k.Limit then return false,"Limite de "..k.Limit.." grilles de ce type." end
    local pos,ang,w,h=G.Geometry(p,door,side,garage)
    if not pos then return false,"Fermez la porte. Verifiez ses dimensions et le type de grille." end
    return true,nil,door,pos,ang,w,h
end
function G.Place(p,tr,garage)
    local ok,reason,door,pos,ang,w,h=G.CanPlace(p,tr,garage)
    if not ok then T.Notify(p,reason); return false end
    local ent=ents.Create(G.Frame)
    if not IsValid(ent) then return false end
    ent:SetPos(pos); ent:SetAngles(ang); ent:SetGateOwner(p); ent:SetGateDoor(door)
    ent:SetGateWidth(w); ent:SetGateHeight(h); ent:SetGateGarage(garage==true); ent:SetCreator(p)
    ent:Spawn()
    if IsValid(ent) then ent:Activate() end
    if not IsValid(ent) or not ent:Complete() then if IsValid(ent) then ent:Remove() end; return false end
    if ent:Obstructed() then ent:Remove(); T.Notify(p,"Passage encombre."); return false end
    for _,part in ipairs({ent,unpack(ent:Leaves())}) do if isfunction(part.CPPISetOwner) then part:CPPISetOwner(p) end end
    if undo and undo.Create then undo.Create(garage and "Grille de garage" or "Grille de securite"); undo.AddEntity(ent); undo.SetPlayer(p); undo.Finish() end
    T.Notify(p,"Grille posee : "..G.Count(p,garage).."/"..G.Type(garage).Limit.." (E pour ouvrir)")
    return true
end
function G.Remove(p,tr)
    if not G.Range(p,tr,math.max(C.Normal.Range,C.Garage.Range)) then return false end
    local root=G.Root(tr.Entity)
    if not IsValid(root) or not G.Access(p,root:GetGateDoor()) then return false end
    if not T.Staff(p) and root:GetGateOwner()~=p and root:GetGateDoor():getDoorOwner()~=p then return false end
    root:Remove(); T.Notify(p,"Grille retiree."); return true
end
hook.Add("OnPhysgunPickup",ID..".MoveBegin",function(p,ent)
    if G.CanMove(p,ent) then G.Root(ent):MoveBegin(p,ent) end
end)
hook.Add("PhysgunDrop",ID..".MoveEnd",function(p,ent)
    local root=G.Root(ent)
    if IsValid(root) and root.HeldBy==p and root.HeldPart==ent then root:MoveEnd() end
end)
hook.Add("AllowPlayerPickup",ID..".NoUse",function(p,ent) if G.Part(ent) then return false end end)
hook.Add("canPocket",ID..".NoPocket",function(p,ent) if G.Part(ent) then return false,"Grille de securite." end end)
local picks=setmetatable({},{__mode="k"})
hook.Add("lockpickStarted",ID..".Start",function(p,ent,tr)
    if canPick(p,ent,tr) then picks[p]={target=ent,time=CurTime()} end
end)
hook.Add("onLockpickCompleted",ID..".Complete",function(p,success,ent)
    if not G.Part(ent) then return end
    local old=picks[p]; picks[p]=nil
    if success and old and old.target==ent and CurTime()-old.time>=C.PickTime-0.25 and canPick(p,ent,p:GetEyeTrace()) then
        local root=G.Root(ent); root.PickAccessPlayer=p; root.PickAccessUntil=CurTime()+C.PickUnlock
        T.Notify(p,"Grille crochetee : appuyez sur E pour ouvrir.")
    end
    return true
end)
hook.Add("canDoorRam",ID..".PreventNative",function(...)
    for _,arg in ipairs({...}) do
        if G.Part(arg) or istable(arg) and G.Part(arg.Entity) then return false end
    end
end)
local cooldown=setmetatable({},{__mode="k"})
function G.Ram(p,tr)
    if not active(p,C.Ram) or not G.Range(p,tr,C.UseDistance) then return false end
    local root=G.Root(tr.Entity)
    if not IsValid(root) or root:GetGateMoving() then return false end
    local job=isfunction(p.getJobTable) and p:getJobTable()
    if not job or not C.Police[tostring(job.command or ""):lower()] then return false end
    local door=root:GetGateDoor()
    local owner=IsValid(door) and door:getDoorOwner()
    if C.RequireWarrant and (not IsValid(owner) or owner.warranted~=true) then T.Notify(p,"Mandat DarkRP requis."); return false end
    local now=CurTime(); if (cooldown[p] or 0)>now then return false end
    cooldown[p]=now+C.RamCooldown
    root:SetRamDamage(root:GetRamDamage()+1)
    root:EmitSound("physics/metal/metal_box_impact_hard1.wav",70,90)
    if root:GetRamDamage()>=C.RamHits then
        T.Notify(root:GetGateOwner(),"La police a demantele votre grille."); root:Remove(); T.Notify(p,"Grille demantelee.")
    else T.Notify(p,"Belier : "..root:GetRamDamage().."/"..C.RamHits) end
    return true
end
hook.Add("KeyPress",ID..".Ram",function(p,k) if k==IN_ATTACK and active(p,C.Ram) then G.Ram(p,p:GetEyeTrace()) end end)
hook.Add("PlayerDisconnected",ID..".Cleanup",function(p)
    for _,gate in ipairs(ents.FindByClass(G.Frame)) do if gate:GetGateOwner()==p then gate:Remove() end end
end)

