-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mi17_slider.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
if SERVER then AddCSLuaFile() end
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Porte latérale du Mi-17MD"
ENT.Spawnable = false
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.ArmedDoorCenter = Vector(59.2, 40, 57.625)

function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "TravelOpen")
    self:NetworkVar("Bool", 1, "LeftPanel")
    self:NetworkVar("Bool", 2, "TransportPanel")
    self:NetworkVar("Float", 0, "TravelStart")
    self:NetworkVar("Float", 1, "StartFraction")
end

function ENT:SlidePosition(now)
    local elapsed = math.max(0, now - self:GetTravelStart())
    local t = math.Approach(self:GetStartFraction(), self:GetTravelOpen() and 1 or 0, elapsed / .85)
    local inset = math.Clamp(t / .18, 0, 1)
    local slide = math.Clamp((t - .18) / .82, 0, 1)
    local side = self:GetLeftPanel() and 1 or -1
    local transport = self:GetTransportPanel()
    local center = transport and 81 or self.ArmedDoorCenter.x
    local travel = transport and 45 or 43.1
    local recess = transport and 8.2 or 0.65
    local height = transport and 58.475 or self.ArmedDoorCenter.z
    return Vector(center - travel * slide, side * (40 - recess * inset), height), t
end

if CLIENT then
    local function drawPart(self, part, flags)
        local vehicle = self:GetOwner()
        if not IsValid(vehicle) then
            if part == self then self:DrawModel(flags) end
            return
        end
        local center, fraction = self:SlidePosition(CurTime())
        if fraction >= 1 and self:GetTravelOpen() then return end
        part:SetRenderOrigin(vehicle:LocalToWorld(center))
        part:SetRenderAngles(vehicle:GetAngles())
        part:InvalidateBoneCache()
        part:SetupBones()
        if self:GetTransportPanel() then
            part:DrawModel(flags)
        else
            -- The rear edge of the opening is the entrance to the door pocket.
            -- Use the same plane for the metal and glass on either flank.
            local normal = vehicle:GetForward()
            local boundary = normal:Dot(vehicle:GetPos()) + 38.2
            local previousClipping = render.EnableClipping(true)
            render.PushCustomClipPlane(normal, boundary)
            part:DrawModel(flags)
            render.PopCustomClipPlane()
            render.EnableClipping(previousClipping)
        end
        part:SetRenderOrigin()
        part:SetRenderAngles()
    end
    function ENT:Draw(flags)
        drawPart(self, self, flags or STUDIO_RENDER)
    end

    function ENT:DrawTranslucent()
        local model = self:GetModel()
        if not model then return end
        local path = string.gsub(model, "%.mdl$", "_glass.mdl")
        if self.GlassPath ~= path or not IsValid(self.GlassModel) then
            if IsValid(self.GlassModel) then self.GlassModel:Remove() end
            self.GlassModel = ClientsideModel(MarnalPackChemins.Model(path), RENDERGROUP_TRANSLUCENT)
            self.GlassPath = path
            if not IsValid(self.GlassModel) then return end
            self.GlassModel:SetNoDraw(true)
        end
        drawPart(self, self.GlassModel, STUDIO_RENDER)
    end

    function ENT:OnRemove()
        if IsValid(self.GlassModel) then self.GlassModel:Remove() end
    end
    return
end

function ENT:Initialize()
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:MakePhysicsObjectAShadow(false, false)
    self:SetUseType(SIMPLE_USE)
    self:SetLeftPanel(self.Side == 1)
end

function ENT:Use(ply)
    local vehicle = self:GetOwner()
    if not IsValid(vehicle) or not vehicle:IsUseAllowed(ply) then return end
    if not IsValid(self.Handler) then return end
    if self:GetTransportPanel() and self.Handler:IsOpen() then
        vehicle:UseMi17TransportDoor(self.Handler, ply)
    else
        self.Handler:Use(ply)
    end
end

function ENT:Think()
    local vehicle = self:GetOwner()
    local phys = self:GetPhysicsObject()
    if not IsValid(vehicle) or not IsValid(self.Handler) or not IsValid(phys) then self:Remove() return end
    if self:GetSkin() ~= vehicle:GetSkin() then self:SetSkin(vehicle:GetSkin()) end
    local now = CurTime()
    local center, t = self:SlidePosition(now)
    local open = self.Handler:IsOpen()
    if open ~= self:GetTravelOpen() then
        self:SetStartFraction(t)
        self:SetTravelStart(now)
        self:SetTravelOpen(open)
    end
    local stowed = t >= 1 and open
    if self.DoorStowed ~= stowed then
        self.DoorStowed = stowed
        self:SetNotSolid(stowed)
    end
    phys:UpdateShadow(vehicle:LocalToWorld(center), vehicle:GetAngles(), engine.TickInterval())
    self:NextThink(now)
    return true
end

function ENT:OnTakeDamage(damage)
    local vehicle = self:GetOwner()
    if IsValid(vehicle) then vehicle:TakeDamageInfo(damage) end
end

