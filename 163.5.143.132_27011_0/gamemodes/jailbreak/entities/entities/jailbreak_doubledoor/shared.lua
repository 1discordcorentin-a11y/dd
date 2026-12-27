-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/jailbreak_doubledoor/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "jailbreak_doubledoor"
ENT.Spawnable = true
ENT.OpenAngle = 110
ENT.TriggerBox = { -- around the closed door's middle
    mins = Vector(-100,-100,-60),
    maxs = Vector(100,100,60)
}

if SERVER then util.AddNetworkString("jailbreak_door::Open") end

function ENT:SetupDataTables()

	self:NetworkVar( "Entity", 0, "Door" )
    self:NetworkVar("Angle", 0, "DefAngle")
end



function ENT:Open()
    self.t = CurTime()
    self.open = true
    self.OpenedAt = CurTime()
    if !SERVER then return end
    self:SetCollisionGroup(COLLISION_GROUP_PASSABLE_DOOR) -- Désactiver les collisions
    self:GetDoor():SetCollisionGroup(COLLISION_GROUP_PASSABLE_DOOR) -- Désactiver les collisions
end

function ENT:Close()
    self.t = CurTime()
    self.open = false
    if !SERVER then return end
    self:SetCollisionGroup(COLLISION_GROUP_NONE) -- collisions back (DOOR_BLOCKER only blocks NPCs, players went through)
    self:GetDoor():SetCollisionGroup(COLLISION_GROUP_NONE)
end

function ENT:Toggle()
    self.t = CurTime();
	self.open = not self.open
end

function ENT:Initialize()
    self.Players = {} -- per door: a table on ENT would be shared by every door
    if SERVER then
        self:SetModel("models/jailbreak_door.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)

        //local pos = self:GetPos()
        //self:SetPos(pos)

        local phys = self:GetPhysicsObject()
        
        if phys:IsValid() then
            phys:Wake()
            phys:EnableMotion(false)
        end

        local prop = ents.Create("prop_physics")
        prop:SetModel("models/jailbreak_door.mdl")
        prop:SetAngles(self:GetAngles() - Angle(0,180,0))
        prop:Spawn()
        local phys = prop:GetPhysicsObject()
        phys:EnableMotion(false)
        prop:SetPos(self:GetPos() + self:GetAngles():Right() * 47*2)

        
        self.prop = prop
        prop.JBDoor = self
        self:SetDoor( self.prop )
        self:SetDefAngle( self:GetAngles() )
    end

    //self.defaultangle = self:GetAngles().y
end

-- Door movement. Progress goes from 0 (closed) to 1 (open) and moves toward the wanted state from
-- where the door is: going back and forth at the zone edge no longer makes it jump to an end.
local MOVE_TIME = 0.8

local function SetAngleCore(self)
    local now = CurTime()
    local dt = now - (self.LastMove or now)
    self.LastMove = now
    self.Progress = self.Progress or 0
    local target = self.open and 1 or 0
    if self.Progress == target then return end

    self.Progress = math.Approach(self.Progress, target, dt / MOVE_TIME)
    local e = math.ease.InOutCubic(self.Progress)
    local def = self:GetDefAngle().y
    self:SetAngles(Angle(0, def + e * self.OpenAngle, 0))
        if IsValid(self:GetDoor()) then
            self:GetDoor():SetAngles(Angle(0, def - 180 - e * self.OpenAngle, 0))
        end
end

local TriggerZoneCore = function() end

if CLIENT then
    function ENT:Draw()
        self:DrawModel()
        //render.DrawLine(self:GetPos() + self:OBBCenter(), self:GetPos(), Color( 255, 255, 255 ), false)
        //render.DrawWireframeBox(self:GetPos(), Angle(0,0,0), Vector(-5,-5,-5), Vector(5,5,5), Color( 255, 255, 255 ), false)
        //render.DrawWireframeBox(self:GetPos() + self:OBBCenter(), Angle(), self.TriggerBox.mins, self.TriggerBox.maxs, Color( 255, 255, 255 ), true)
    end

    local function ActionReceiver()
        local state = net.ReadBool()
        local ent = net.ReadEntity()
        if not ent.Open then return end
        if not ent.Close then return end
        
        if state then
            ent:Open()
            return
        end
        
        ent:Close()
    end
    net.Receive("jailbreak_door::Open", ActionReceiver)
else
    function ENT:OnRemove()
        if !IsValid(self.prop) then return end 
        self.prop:Remove()
    end

    local function Open(self ,state)
        net.Start("jailbreak_door::Open")
        net.WriteBool(state)
        net.WriteEntity(self)
        net.Broadcast()
    end

    /*function ENT:Use()
        if self.t then return end
        self:Toggle()
        Open(self,self.open)
    end*/

    function ENT:ForceOpen()
        self:Open()
        Open(self,self.open)
    end

    function ENT:OnZoneEnter(ply)
        if self.open then return end
        if not JailBreak:CanOpenDoor( ply, self.type ) then return end
        self:ForceOpen()
    end

    -- Leaving the zone does not close at once: see the delay in TriggerZoneCore
    function ENT:OnZoneQuit(ply) end

    -- Players near the door. The zone is a box around the closed door's middle (not the hinge),
    -- so the door opens when you are at it, not from across the room.
    function TriggerZoneCore(self)
        if not self.ZoneCenter then self.ZoneCenter = self:LocalToWorld(self:OBBCenter()) end
        for pl in pairs(self.Players) do
            if not IsValid(pl) then self.Players[pl] = nil end
        end
        local mins, maxs = self.ZoneCenter + self.TriggerBox.mins, self.ZoneCenter + self.TriggerBox.maxs
        local plys = player.GetAll()
        for i = 1, #plys do
            local pl = plys[i]
            local result = pl:Alive() and (pl:GetPos() + pl:OBBCenter()):WithinAABox(mins, maxs)
            if result then
                if not self.Players[pl] then
                    self.Players[pl] = true
                    self:OnZoneEnter(pl)
                end
            elseif self.Players[pl] then
                self.Players[pl] = nil
                self:OnZoneQuit(pl)
            end
        end
        -- Nobody at the door: close it after a short delay (avoids flapping at the zone edge),
        -- and not before 3 s after it was opened (keycard opening with nobody staying)
        if next(self.Players) ~= nil then
            self.EmptySince = nil
        elseif self.open then
            self.EmptySince = self.EmptySince or CurTime()
            if CurTime() - self.EmptySince > 1 and CurTime() > (self.OpenedAt or 0) + 3 then
                self.EmptySince = nil
                self:Close()
                Open(self, self.open)
            end
        end
    end
end

function ENT:Think()
    SetAngleCore(self)
    if CLIENT then return end
    TriggerZoneCore(self)
    self:NextThink(CurTime())
    return true
end

