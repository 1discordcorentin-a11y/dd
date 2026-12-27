-- oink.industries
-- lua source: addons/marnal_laser/lua/autorun/mrp_laser.lua
-- Military RP. Les clients ne proposent ni cible, ni coordonnées, ni destinataires.
if SERVER then AddCSLuaFile() end
MarnalLaser = {}
local L = MarnalLaser
local channel = "MRP_Laser_v1"
-- Motif affiché au porteur quand la désignation est refusée.
L.Reasons = {"AUCUN RETOUR LASER", "VÉHICULE VIDE OU ALLIÉ"}
local function faction(p)
    if not IsValid(p) or not p:IsPlayer() or not p.GetChar then return end
    local ch = p:GetChar()
    local id = ch and ch:GetFaction()
    if isstring(id) and id ~= "" then return id end
end

if SERVER then
    util.AddNetworkString(channel)
    util.AddNetworkString("MRP_Laser_Reading")
    -- Les mesures privées ne doivent pas apparaître dans les variables réseau du SWEP.
    function L.Reading(p,w,ok,origin,pos,clear,reason)
        net.Start("MRP_Laser_Reading")
        net.WriteEntity(w)
        net.WriteBool(clear or false)
        net.WriteBool(ok)
        if ok then net.WriteVector(origin) net.WriteVector(pos) else net.WriteUInt(reason or 0,2) end
        net.Send(p)
    end
    local marks, previous = {}, {}
    local function chassis(e)
        if not IsValid(e) or e:IsWorld() or e:IsPlayer() then return end
        for i=1,5 do
            if not IsValid(e) then return end
            if e.LVS and e.GetDriver and e.GetPassengerSeats then return e end
            local base = e.LVSBaseEnt
            if not IsValid(base) and e.lvsGetVehicle then base=e:lvsGetVehicle() end
            if not IsValid(base) and e.GetBase and (e.LVS or e.GetWheel or e:GetClass():sub(1,4)=="lvs_") then
                base = e:GetBase()
            end
            if IsValid(base) and base ~= e then e=base else e=e:GetParent() end
        end
    end

    local function hostile(v, id)
        if not IsValid(v) or (v.IsDestroyed and v:IsDestroyed()) then return false end
        local own = ParadoxMRP.GetFaction(id)
        if not own or not (own.coalition=="east" or own.coalition=="west") then return false end
        local enemy = own.coalition=="east" and "west" or "east"
        local occupied = false
        local function check(p)
            if not IsValid(p) then return true end
            local other = faction(p)
            local f = other and ParadoxMRP.GetFaction(other)
            occupied = true
            return f and f.coalition==enemy
        end
        if not check(v:GetDriver()) then return false end
        for _,pod in pairs(v:GetPassengerSeats() or {}) do
            if IsValid(pod) and not check(pod:GetDriver()) then return false end
        end
        return occupied
    end

    local function ready(p)
        return IsValid(p) and p:Alive() and not p:InVehicle() and p:GetMoveType() ~= MOVETYPE_NOCLIP
    end
    function L.Clear(p) marks[p]=nil end
    function L.Mark(p,w,tr)
        local id = faction(p)
        if not id or not ready(p) or p:GetActiveWeapon()~=w or not w:GetLooking() then return false end
        if not tr.Hit or tr.HitSky or tr.StartSolid then return false,1 end
        local v=chassis(tr.Entity)
        if v and not hostile(v,id) then return false,2 end
        local count, oldest = 0,nil
        for k,m in pairs(marks) do
            if m.id==id and k~=p then
                count=count+1
                if not oldest or m.at<marks[oldest].at then oldest=k end
            end
        end
        if count>=8 then marks[oldest]=nil end
        marks[p]={id=id,weapon=w,vehicle=v,pos=tr.HitPos,at=CurTime(),
            mode=v and 2 or 1, expires=CurTime()+(v and 10 or 30)}
        return true
    end
    hook.Add("PlayerDisconnected",channel,L.Clear)
    hook.Add("PlayerDeath",channel,L.Clear)
    hook.Add("PostCleanupMap",channel,function() marks={} end)
    timer.Create(channel,0.25,0,function()
        if not next(marks) and not next(previous) then return end
        local groups, now={},CurTime()
        for p,m in pairs(marks) do
            local v,w=m.vehicle,m.weapon
            if now>=m.expires or not IsValid(p) or not p:Alive() or faction(p)~=m.id
                or (m.mode==2 and not hostile(v,m.id)) then
                marks[p]=nil
            else
                if m.mode==2 then
                    local tr
                    if ready(p) and IsValid(w) and p:GetActiveWeapon()==w and w:GetLooking() and p:KeyDown(IN_ATTACK) then
                        tr=w:LaserTrace(p)
                    end
                    if tr and tr.Hit and not tr.HitSky and not tr.StartSolid and chassis(tr.Entity)==v then
                        m.pos=tr.HitPos
                        m.expires=now+10
                        L.Reading(p,w,true,p:EyePos(),m.pos)
                    else
                        m.mode=3
                        m.vehicle=nil
                    end
                end
                groups[m.id]=groups[m.id] or {}
                table.insert(groups[m.id],m)
            end
        end
        for id in pairs(previous) do groups[id]=groups[id] or {} end
        previous={}
        local players=player.GetAll()
        for id,list in pairs(groups) do
            if #list>0 then previous[id]=true end
            local recipients={}
            for _,p in ipairs(players) do
                if faction(p)==id then table.insert(recipients,p) end
            end
            if #recipients>0 then
                net.Start(channel)
                net.WriteString(id)
                net.WriteUInt(#list,4)
                for _,m in ipairs(list) do
                    net.WriteVector(m.pos)
                    net.WriteUInt(m.mode,2)
                    net.WriteFloat(m.expires)
                end
                net.Send(recipients)
            end
        end
    end)
    return
end
net.Receive("MRP_Laser_Reading",function()
    local w=net.ReadEntity()
    if not IsValid(w) then return end
    local clear,ok=net.ReadBool(),net.ReadBool()
    w.MeasureTime=clear and 0 or CurTime()
    w.MeasureOK=ok
    if ok then w.MeasureFrom,w.MeasurePos=net.ReadVector(),net.ReadVector() else w.MeasureReason=net.ReadUInt(2) end
end)
local marks,teamId,received={},nil,0
net.Receive(channel,function()
    teamId=net.ReadString()
    marks={}
    received=CurTime()
    for i=1,net.ReadUInt(4) do
        marks[i]={pos=net.ReadVector(),mode=net.ReadUInt(2),expires=net.ReadFloat()}
    end
end)
function L.Linked(vehicle)
    return IsValid(vehicle) and vehicle:GetNW2Bool("MarnalConsolePower")
        and vehicle:GetNW2Bool("MarnalConsoleRadar") and not vehicle:GetNW2Bool("MarnalScorpionJammed")
end
local colors={Color(255,209,74),Color(255,91,76),Color(223,192,170)}
local dark=Color(12,18,23,235)
surface.CreateFont("MRPLaserMap",{font="Tahoma",size=16,weight=800})
surface.CreateFont("MRPLaserPDA",{font="Tahoma",size=30,weight=800})
function L.Draw(project,width,top,bottom,pda)
    local now=CurTime()
    if now-received>1.5 or not next(marks) or faction(LocalPlayer())~=teamId then return end
    local k=pda and 2 or 1
    local font=pda and "MRPLaserPDA" or "MRPLaserMap"
    for _,m in ipairs(marks) do
        local x,y=project(m.pos)
        local ttl=math.ceil(m.expires-now)
        if ttl>0 and x and y and x>=10*k and x<=width-10*k and y>=top+10*k and y<=bottom-10*k then
            local c=colors[m.mode]
            local r=k*(m.mode==2 and 9+math.sin(now*6) or 8)
            for i=3,1,-1 do
                surface.SetDrawColor(i==2 and c or dark)
                local d=r+(i-2)*k
                surface.DrawLine(x-d,y,x,y-d)
                surface.DrawLine(x,y-d,x+d,y)
                surface.DrawLine(x+d,y,x,y+d)
                surface.DrawLine(x,y+d,x-d,y)
            end
            if m.mode~=3 then
                surface.SetDrawColor(c)
                surface.DrawRect(x-2*k,y-2*k,4*k,4*k)
            end
            local label=m.mode==2 and "LVS • DIRECT" or (m.mode==3 and "VU IL Y A "..math.max(0,10-ttl).." s" or "LASER "..ttl.." s")
            local ty=y+(y<top+36*k and 22 or -22)*k
            draw.SimpleTextOutlined(label,font,math.Clamp(x,66*k,width-66*k),ty,c,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,k,dark)
        end
    end
end

