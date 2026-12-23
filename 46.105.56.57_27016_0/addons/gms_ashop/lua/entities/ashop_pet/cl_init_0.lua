-- oink.industries
-- lua source: addons/gms_ashop/lua/entities/ashop_pet/cl_init.lua
include("shared.lua")

ENT.AutomaticFrameAdvance = true

local clr = ashop.GetColor('blurpleBg', 150)

function ENT:RegenerateClientsideModel()
    if IsValid(self.cm) then
        return
    end

    local item = self.ashop_item
    self.cm = ClientsideModel(item.metadata[1])
    self.cm:SetPos(self.owner:GetPos())
    self.cm:SetNoDraw(true)

    if item.metadata[2] then
        self.cm:SetSkin(item.metadata[2])
    end

    if item.metadata[9] then
        self.cm:SetModelScale(math.Clamp(item.metadata[9], 0.1, 2))
    end

    local offsetY = item.metadata[3] or 0
    local offsetYVec = Vector(0, 0, offsetY)
    self.cm.offsetY = offsetYVec
    self.cm:Spawn()
end

function ENT:OnRemove()
    if IsValid(self.cm) then
        self.cm:Remove()
    end
end

local ang09090 = Angle(0, 90, 90)
local lp

function ENT:RenderOverride()
    if !IsValid(self.owner) then return end // SUNSET 22/12/2026 : maitre deconnecte = une erreur par image
    if self.owner:GetRenderMode() == RENDERMODE_NONE or
        self.owner:GetObserverMode() != 0 or
        (self.owner:GetRenderMode() > 0 and self.owner:GetColor().a == 0) then
            return
    end

    // Sunset : en vehicule, le pet disparait (sinon il se teleporte sur la voiture en boucle).
    // Le modele client est supprime : a la sortie il est recree aux pieds du joueur.
    if self.owner:InVehicle() then
        if IsValid(self.cm) then
            self.cm:Remove()
            self.cm = nil
        end
        return
    end

    self:DestroyShadow()
    lp = lp or (IsValid(LocalPlayer()) and LocalPlayer() or nil)
    self:RegenerateClientsideModel()
    local camAng = self.cm:GetAngles() + ang09090
    local r = math.AngleDifference(self.owner:EyeAngles().y, camAng.y)
    local plyItem = self.ashop_plyitem

    //
    local old = self.cm:GetCycle()

    // wtf ?
    if old == nil then return end

    self.cm:SetCycle((CurTime() * (self.cm.seqSpeed or 1) / self.cm:SequenceDuration()) % 1)

    if old > self.cm:GetCycle() then
        self.cm.canAnimReset = true
    end

    self:SetNextPos()

    //
    if IsValid(self.cm) then
        self.cm:DrawModel()
    end

    if !plyItem or !plyItem.metadata[8] then return end
    if lp:GetPos():DistToSqr(self:GetPos()) > 300 * 300 then return end

    local a = r
    if a > 30 and a < (90 + 60) then
        self.cm.viewAng = self.cm.viewAng or Vector(0, 0, -self.cm:GetModelBounds().z + 10)
        self.cm.viewAng.z = -self.cm:GetModelBounds().z + 10

        cam.Start3D2D(self.cm:GetPos() + self.cm.viewAng, camAng, 0.1)
            surface.SetDrawColor(clr)

            if self.txW then
                surface.DrawRect(-self.txW/2, -self.txH/2, self.txW, self.txH)
            end
            local w, h = draw.SimpleText(plyItem.metadata[8], 'ashop_3D2D_18', 0, 0, color_white, 1, 1)
            self.txW = w + 20
            self.txH = h + 10
        cam.End3D2D()
    end
end

local heightVec = Vector(0, 0, 125)
local function isInfront(ply, pos)
    local diff = pos - (ply:GetShootPos() + ply:GetAimVector() * 40)
    return ply:GetAimVector():Dot(diff) / diff:Length() > 0
end

local limit = 3
local function clampAngle(source, yTarget)
    if ashop.Config.PetSnapAngle then
        source.y = yTarget
        return source
    end


    local y = math.Round(math.AngleDifference( yTarget, source.y ))

    if y != 0 then
        source.y = source.y + math.Clamp(yTarget, -limit, limit)
    end

    return source
end

local vector005 = Vector(0, 0, 5)

// SUNSET PERF 22/12/2026 : une seule table d'entree et une seule de resultat pour toutes les traces du pet (4 a 6 par image).
// Le resultat est ecrase par la trace suivante : le lire tout de suite.
local trOut = {}
local trIn = {output = trOut}
local function trace(start, endpos, mins, maxs)
    trIn.start, trIn.endpos, trIn.mins, trIn.maxs = start, endpos, mins, maxs
    util.TraceHull(trIn)
    return trOut
end
local hauteurs = {Vector(0, 0, 20), Vector(0, 0, 0), Vector(0, 0, -20)}

local distMove = ashop.Config.PetDistanceBeforeMoving or 256
distMove = distMove * distMove

function ENT:SetNextPos()
    if !IsValid(self.owner) then return end
    if !self.ashop_item then return end

    local item = self.ashop_item
    local owner = self.owner
    local self = self.cm
    local selfPos = self:GetPos()
    selfPos.z = selfPos.z - (self.offsetY.z or 0)
    local ownerPos = owner:GetPos()

    local ownerVelocity = owner:GetVelocity()
    ownerVelocity.z = 0
    local static = ownerVelocity:LengthSqr() < 9999
    local selfAng = self:GetAngles()

    local ownerAng = owner:GetAngles()
    local mins, maxs = self:GetHitBoxBounds(0, 0)

    if !mins or !maxs then return end

    self.accel = self.accel or 100

    // Fix positions, so traceHull are more precise
    maxs.z = maxs.z - mins.z
    mins.z = 0

    if selfPos:DistToSqr(ownerPos) < distMove and static then
        local cA = clampAngle(selfAng, (ownerPos - selfPos):Angle().y)

        self:SetAngles(cA)
        if self.canAnimReset or self.animTypePet != 1 then
            local item = item
            local seq = item.metadata[5]
            local t = seq[math.random(#seq)]

            self.seqSpeed = t[2]

            self:SetSequence(t[1])
            self.animTypePet = 1
            self.canAnimReset = false
        end

        self.accel = 0
        return
    else
        local onGround = owner:IsOnGround()
        local targetAnim = onGround and 2 or 3
        if self.animTypePet != targetAnim then
            self.canAnimReset = true
        end

        if !onGround and table.IsEmpty(item.metadata[7]) then
            onGround = true
        end

        if self.canAnimReset then
            local item = item
            local seq = item.metadata[onGround and 4 or 7]
            local t = seq[math.random(#seq)]

            self.seqSpeed = t[2]
            self:SetSequence(t[1])
            self.animTypePet = 2
            self.canAnimReset = false
        end

        self.accel = math.min(self.accel + RealFrameTime()*0.5, 1)
    end

    ownerAng.x = 0
    local ownerForward, ownerRight = ownerAng:Forward(), ownerAng:Right()
    local idealPos

    // Right side first, left side only if we can't reach it (same result as before, one trace less)
    for side = 1, -1, -2 do
        local p = ownerPos + ownerForward * 120 + ownerRight * (30 * side)

        // Check if we can reach it, atleast
        local haut = p + heightVec
        local heightCheck = trace(haut, p - heightVec, mins, maxs)

        if !heightCheck.Hit or heightCheck.HitPos == haut then continue end

        idealPos = heightCheck.HitPos
        break
    end

    if !idealPos then return end

    // Can we reach our pos ? If no, we are stuck
    //local tr = util.TraceLine({
    //    start = selfPos + Vector(0, 0, 40),
    //    endpos = idealPos + Vector(0, 0, 40)
    //})

    // Can we continue walking ?
    local cl = (selfPos - idealPos)
    cl.z = 0
    local clNorm5 = cl:GetNormalized()*5

    // Can we walk without going in air
    local canMove = false

    for i = 1, 3 do
        local depart = selfPos + hauteurs[i]
        local tr = trace(depart, depart + clNorm5, mins, maxs)

        if !tr.Hit then
            canMove = true
            break
        end
    end

    if canMove then
        // Simple case, we setpos our pet
        self.oldPlayerPos = self.oldPlayerPos or owner:GetPos()
        local diffPly = owner:GetPos() - self.oldPlayerPos
        self.oldPlayerPos = owner:GetPos()

        local diff = idealPos - selfPos

        local diffRatio = math.min((diffPly:Length() / diff:Length())*(1 + math.ease.OutCirc(self.accel)*0.25), 1.25)
        //local diffRatio = diff * diff:Length() / diffPly:Length()
        local targetPos = selfPos + (diff * diffRatio)

        local heightCheck = trace(targetPos + heightVec, targetPos - heightVec, mins, maxs)
        
        // WE ARE STUCK
        if heightCheck.Hit then
            // We need to accelerate the diff vector, based on player speed, and distance between them
            self:SetPos(heightCheck.HitPos + self.offsetY)

            local ang = clampAngle(selfAng, owner:GetAbsVelocity():Angle().y)
            ang:Normalize()
            self:SetAngles(ang)

            return
        end
    end

    // Step-pet is stuck
    // Idealpos should be available, from the HitPos == start check above
    // In this case, find a pos where we can TP outside of the owner FOV
    if !isInfront(owner, self:GetPos()) then
        for xSide = -1, 1, 2 do
            for ySide = -1, 1, 2 do
                local p = ownerPos + ownerForward * 100 * ySide + ownerRight * 30 * xSide

                local heightCheck = trace(p + heightVec, p - heightVec, mins, maxs)

                if !heightCheck.Hit or heightCheck.HitPos == (p + heightVec) then continue end

                local wallCheck = trace(p + vector005, ownerPos + vector005, mins, maxs)

                if isInfront(owner, p) or wallCheck.Hit then continue end

                self:SetPos(p + self.offsetY)
                return
            end
        end
    end
end
