-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_lvs_fort_base.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
if SERVER then AddCSLuaFile() end
ENT.Type = "anim"
ENT.Base = "lvs_base"
ENT.PrintName = "Base des armes de fortification"
ENT.Spawnable = false
ENT.SpawnNormalOffset = 2
ENT.AutomaticFrameAdvance = true
ENT.IsMarnalEmplacement = true

local tmpYawAng = Angle(0, 0, 0)
local tmpPitchAng = Angle(0, 0, 0)
local tmpGuardAng = Angle(0, 0, 0)
local tmpRigAng = Angle(0, 0, 0)
local tmpVec = Vector(0, 0, 0)

local CL_MAX_DT = 0.1
local CL_IDLE_RECONCILE_DELAY = 0.50
local CL_SRV_SETTLED_DELAY = 0.25
local CL_DESYNC_MIN_YAW = 35
local CL_DESYNC_MIN_ELEV = 20
local CL_DESYNC_TIME = 0.55
local CL_RECONCILE_RATE = 8
local CL_REMOTE_SMOOTH_RATE = 14
local CL_SETTLED_EPS = 0.5
local DEFAULT_ELEV_SPEED = 20

local function clampFortYaw(w, yaw)
    if w.yawMin then return math.Clamp(yaw, w.yawMin, w.yawMax) end

    return math.NormalizeAngle(yaw)
end

local function clampFortElev(w, elev)
    return math.Clamp(elev, w.pitchMin, w.pitchMax)
end

local function yawDelta(w, target, current)
    if w.yawMin then return target - current end

    return math.AngleDifference(target, current)
end

local function stepFortAngles(w, curYaw, curElev, tgtYaw, tgtElev, dt)
    local approachYaw = w.yawMin and math.Approach or math.ApproachAngle
    local elevRate = (w.elevationSpeed and w.elevationSpeed > 0) and w.elevationSpeed or DEFAULT_ELEV_SPEED
    local yaw = approachYaw(curYaw, tgtYaw, w.traverseSpeed * dt)
    local elev = math.Approach(curElev, tgtElev, elevRate * dt)

    return yaw, elev
end

local function ensureFortIndices(ent, w)
    local model = ent:GetModel()

    if ent._fortBoneModel == model then return end

    ent._fortBoneModel = model
    ent._fortYawBone = w.yawBone and ent:LookupBone(w.yawBone) or nil
    ent._fortPitchBone = w.pitchBone and ent:LookupBone(w.pitchBone) or nil
    ent._fortMuzzleAtt = ent:LookupAttachment(w.muzzleAttachment or "muzzle")
    ent._fortLastBoneYaw = nil
    ent._fortLastBoneElev = nil
    ent._fortBoneDirty = true
end

local function applyFortBones(ent, w, yaw, elevation, forceSetup, srvChanged)
    ensureFortIndices(ent, w)

    local anglesChanged = yaw ~= ent._fortLastBoneYaw or elevation ~= ent._fortLastBoneElev

    if anglesChanged or srvChanged or ent._fortBoneDirty == nil then
        if ent._fortYawBone then
            tmpYawAng.p = 0
            tmpYawAng.y = yaw
            tmpYawAng.r = 0
            ent:ManipulateBoneAngles(ent._fortYawBone, tmpYawAng)
        end

        if ent._fortPitchBone then
            tmpPitchAng.p = -elevation
            tmpPitchAng.y = 0
            tmpPitchAng.r = 0
            ent:ManipulateBoneAngles(ent._fortPitchBone, tmpPitchAng)
        end

        ent._fortLastBoneYaw = yaw
        ent._fortLastBoneElev = elevation
        ent._fortBoneDirty = true
    end

    if CLIENT and forceSetup and ent._fortBoneDirty then
        ent:InvalidateBoneCache()
        ent:SetupBones()
        ent._fortBoneDirty = false
    end
end

function ENT:OnSetupDataTables()
    self:AddDT("Float", "FortYaw")
    self:AddDT("Float", "FortElevation")
end

function ENT:FortBarrelDirection(muzzle)
    return self.FortMuzzleUp and muzzle.Ang:Up() or muzzle.Ang:Forward()
end

function ENT:InitWeapons()
    local config = self.FortWeapon
    if not config then return end
    local function register(ammo)
        local belt = ammo.belt or config.belt
        self:AddWeapon({
            Icon = Material("lvs/weapons/belt.png"),
            PrintName = ammo.name or config.name,
            Ammo = belt * (ammo.belts or config.belts),
            Delay = 60 / config.rpm,
            Clip = belt,
            ReloadSpeed = config.reloadTime or 5,
            UseableByAI = false,
            Attack = function(ent) if SERVER then ent:FortFire(config, ammo) end end,
            OnReload = function(ent)
                if SERVER then ent:FortSequence("reload") end
            end
        })
    end
    if config.ammo then
        for _, ammo in ipairs(config.ammo) do register(ammo) end
    else
        register(config)
    end
end

if SERVER then
    function ENT:FortSequence(name)
        local id = self:LookupSequence(name)
        if id >= 0 then self:ResetSequence(id) self:SetCycle(0) end
    end

    function ENT:OnSpawn(phys)
        phys:SetMass(self.FortMass)
        local pos = self.FortSeat
        if not pos then
            local attachment = self:GetAttachment(self:LookupAttachment("seat_gunner"))
            pos = attachment and self:WorldToLocal(attachment.Pos) or Vector(-27,0,0)
        end
        local pod = self:AddDriverSeat(pos, Angle(0,-90,0))
        if IsValid(pod) then pod.ExitPos = pos + Vector(0,40,8) end
        if self.FortShield then
            local guard = ents.Create("prop_dynamic")
            if IsValid(guard) then
                guard:SetModel(MarnalPackChemins.Model(self.FortShield))
                guard:SetKeyValue("solid","6")
                guard:SetPos(self:LocalToWorld(self.FortWeapon.pitchPivot))
                guard:SetAngles(self:GetAngles())
                guard:Spawn()
                guard:SetParent(self)
                guard.DoNotDuplicate = true
                self:DeleteOnRemove(guard)
                self.FortGuard = guard
            end
        end
    end

    function ENT:OnSpawnFinish(phys) phys:EnableMotion(false) end

    -- A command's absolute view can change frames when a player enters a pod.
    -- Start at the existing traverse and only apply subsequent changes in look direction.
    function ENT:AlignView(ply)
        self.FortInputDriver = nil
        self.FortInputAngles = nil
        self.FortTargetYaw = self:GetFortYaw()
        self.FortTargetElevation = self:GetFortElevation()
    end

    function ENT:StartCommand(ply, cmd)
        if self:GetDriver() ~= ply then return end

        local current = cmd:GetViewAngles()
        -- usercmd angles are raw client floats: a NaN/inf delta would stick in the target yaw forever
        if (current.p - current.p) ~= 0 or (current.y - current.y) ~= 0 then return end
        local previous = self.FortInputAngles
        self.FortInputAngles = current

        if self.FortInputDriver ~= ply or not previous then
            self.FortInputDriver = ply
            self.FortTargetYaw = self:GetFortYaw()
            self.FortTargetElevation = self:GetFortElevation()

            return
        end

        local w = self.FortWeapon
        local dy = math.AngleDifference(current.y, previous.y)
        local dp = math.AngleDifference(current.p, previous.p)
        self.FortTargetYaw = clampFortYaw(w, self.FortTargetYaw + dy)
        self.FortTargetElevation = clampFortElev(w, self.FortTargetElevation - dp)
    end

    function ENT:OnTick()
        local ply = self:GetDriver()
        if not IsValid(ply) or self.FortInputDriver ~= ply then return end

        local w = self.FortWeapon
        local curYaw, curElev = self:GetFortYaw(), self:GetFortElevation()
        local yaw, elevation = stepFortAngles(w, curYaw, curElev, self.FortTargetYaw,
            self.FortTargetElevation, engine.TickInterval())

        if yaw == curYaw and elevation == curElev then return end

        self:SetFortYaw(yaw)
        self:SetFortElevation(elevation)
        applyFortBones(self, w, yaw, elevation, false)

        if IsValid(self.FortGuard) then
            tmpVec:Set(w.pitchPivot)
            tmpVec:Sub(w.yawPivot)
            tmpYawAng.p = 0
            tmpYawAng.y = yaw
            tmpYawAng.r = 0
            tmpVec:Rotate(tmpYawAng)
            tmpVec:Add(w.yawPivot)
            tmpGuardAng.p = -elevation
            tmpGuardAng.y = yaw
            tmpGuardAng.r = 0
            self.FortGuard:SetLocalPos(tmpVec)
            self.FortGuard:SetLocalAngles(tmpGuardAng)
        end
    end

    function ENT:FortFire(w, ammo)
        if not IsValid(self:GetDriver()) then return end
        local attachment = w.muzzleAttachment or "muzzle"
        if w.barrels then
            self.FortBarrel = (self.FortBarrel or 0) % #w.barrels + 1
            attachment = w.barrels[self.FortBarrel].attachment
        end
        local muzzle = self:GetAttachment(self:LookupAttachment(attachment))
        if not muzzle then return end
        local proj = ammo.projectile or self.FortProjectile
        local blast = (proj and proj.explosive) or w.explosive
        local dir = self:FortBarrelDirection(muzzle)
        local bullet = {
            Src = muzzle.Pos, Dir = dir, Attacker = self:GetDriver(),
            Velocity = proj and (proj.speed or proj.maxSpeed) or 30000,
            Damage = (proj and proj.direct) or ammo.damage or w.damage,
            Force = w.force or 10, HullSize = 0,
            Spread = Vector(.008,.008,0), TracerName = (proj or blast) and "lvs_tracer_yellow" or "lvs_tracer_autocannon",
            EnableBallistics = proj ~= nil
        }
        if blast then
            bullet.SplashDamage = blast.damage
            bullet.SplashDamageRadius = blast.radius
            bullet.SplashDamageType = DMG_BLAST
        end
        self:LVSFireBullet(bullet)
        self:EmitSound(self.FortSound,90,100,1,CHAN_WEAPON)
        local effect = EffectData()
        effect:SetOrigin(muzzle.Pos)
        effect:SetNormal(dir)
        effect:SetEntity(self)
        util.Effect("lvs_muzzle",effect)
        self:FortSequence("fire")
        self:TakeAmmo(1)
    end
    return
end

local function resetClientDriver(ent, ply)
    local curYaw, curElev = ent:GetFortYaw(), ent:GetFortElevation()
    local now = RealTime()
    ent.FortClDriver = ply
    ent.FortClYaw = curYaw
    ent.FortClElev = curElev
    ent.FortClTargetYaw = curYaw
    ent.FortClTargetElev = curElev
    ent.FortClPrevSrvYaw = curYaw
    ent.FortClPrevSrvElev = curElev
    ent.FortClSrvMoveTime = now
    ent.FortClLastInput = now
end

function ENT:StartCommand(ply, cmd)
    if ply ~= LocalPlayer() or self:GetDriver() ~= ply then return end

    local w = self.FortWeapon
    if not w then return end

    local current = cmd:GetViewAngles()

    if self.FortClDriver ~= ply or self.FortClInputYaw == nil then
        resetClientDriver(self, ply)
        self.FortClInputYaw = current.y
        self.FortClInputPitch = current.p

        return
    end

    local dy = math.AngleDifference(current.y, self.FortClInputYaw)
    local dp = math.AngleDifference(current.p, self.FortClInputPitch)
    self.FortClInputYaw = current.y
    self.FortClInputPitch = current.p

    if dy ~= 0 or dp ~= 0 then
        self.FortClTargetYaw = clampFortYaw(w, self.FortClTargetYaw + dy)
        self.FortClTargetElev = clampFortElev(w, self.FortClTargetElev - dp)
        self.FortClLastInput = RealTime()
    end
end

local function reconcileLocalClient(ent, w, now, dt, srvYaw, srvElev)
    local errYaw = yawDelta(w, srvYaw, ent.FortClYaw)
    local errElev = srvElev - ent.FortClElev
    local elevRate = (w.elevationSpeed and w.elevationSpeed > 0) and w.elevationSpeed or DEFAULT_ELEV_SPEED
    local yawDesync = math.max(CL_DESYNC_MIN_YAW, w.traverseSpeed * CL_DESYNC_TIME)
    local elevDesync = math.max(CL_DESYNC_MIN_ELEV, elevRate * CL_DESYNC_TIME)
    local desynced = math.abs(errYaw) > yawDesync or math.abs(errElev) > elevDesync
    local settled = math.abs(yawDelta(w, ent.FortClTargetYaw, ent.FortClYaw)) < CL_SETTLED_EPS
        and math.abs(ent.FortClTargetElev - ent.FortClElev) < CL_SETTLED_EPS
    local idle = now - (ent.FortClLastInput or 0) > CL_IDLE_RECONCILE_DELAY
    local srvSettled = now - (ent.FortClSrvMoveTime or 0) > CL_SRV_SETTLED_DELAY

    if not desynced and not (idle and settled and srvSettled) then return end

    local blend = math.min(1, dt * CL_RECONCILE_RATE)
    local stepYaw = errYaw * blend
    local stepElev = errElev * blend
    ent.FortClYaw = clampFortYaw(w, ent.FortClYaw + stepYaw)
    ent.FortClElev = clampFortElev(w, ent.FortClElev + stepElev)

    -- Converge target when both sides settled; otherwise shift target to keep relative mouse lead.
    if srvSettled and idle then
        local tgtErrYaw = yawDelta(w, srvYaw, ent.FortClTargetYaw)
        local tgtErrElev = srvElev - ent.FortClTargetElev
        ent.FortClTargetYaw = clampFortYaw(w, ent.FortClTargetYaw + tgtErrYaw * blend)
        ent.FortClTargetElev = clampFortElev(w, ent.FortClTargetElev + tgtErrElev * blend)
    else
        ent.FortClTargetYaw = clampFortYaw(w, ent.FortClTargetYaw + stepYaw)
        ent.FortClTargetElev = clampFortElev(w, ent.FortClTargetElev + stepElev)
    end
end

function ENT:UpdateFortVisuals(forceSetup)
    local w = self.FortWeapon
    if not w then return end

    local now = RealTime()
    local dt = math.Clamp(now - (self.FortClVisTime or now), 0, CL_MAX_DT)
    self.FortClVisTime = now

    local srvYaw, srvElev = self:GetFortYaw(), self:GetFortElevation()
    local srvChanged = false

    if self.FortClYaw == nil or self.FortClElev == nil then
        self.FortClYaw = srvYaw
        self.FortClElev = srvElev
        self.FortClPrevSrvYaw = srvYaw
        self.FortClPrevSrvElev = srvElev
        self.FortClSrvMoveTime = now
        srvChanged = true
    elseif srvYaw ~= self.FortClPrevSrvYaw or srvElev ~= self.FortClPrevSrvElev then
        self.FortClPrevSrvYaw = srvYaw
        self.FortClPrevSrvElev = srvElev
        self.FortClSrvMoveTime = now
        srvChanged = true
    end

    local localPly = LocalPlayer()
    local isLocal = IsValid(localPly) and self:GetDriver() == localPly

    if isLocal then
        if self.FortClDriver ~= localPly then
            resetClientDriver(self, localPly)
        end

        self.FortClYaw, self.FortClElev = stepFortAngles(w, self.FortClYaw, self.FortClElev,
            self.FortClTargetYaw, self.FortClTargetElev, dt)
        reconcileLocalClient(self, w, now, dt, srvYaw, srvElev)
    else
        self.FortClDriver = nil
        self.FortClInputYaw = nil
        self.FortClInputPitch = nil

        local smooth = math.min(1, dt * CL_REMOTE_SMOOTH_RATE)
        self.FortClYaw = clampFortYaw(w, self.FortClYaw + yawDelta(w, srvYaw, self.FortClYaw) * smooth)
        self.FortClElev = clampFortElev(w, self.FortClElev + (srvElev - self.FortClElev) * smooth)
    end

    applyFortBones(self, w, self.FortClYaw, self.FortClElev, forceSetup, srvChanged)
end

function ENT:OnFrame()
    self:UpdateFortVisuals(false)
end

function ENT:PreDraw()
    self:UpdateFortVisuals(true)

    return true
end

function ENT:LVSCalcView(ply, pos, angles, fov, pod)
    if not IsValid(pod) then return end

    local w = self.FortWeapon
    if not w then return LVS:CalcView(self, ply, pos, angles, fov, pod) end

    self:UpdateFortVisuals(true)

    local muzzle = self._fortMuzzleAtt and self:GetAttachment(self._fortMuzzleAtt)
    if muzzle then angles = self:FortBarrelDirection(muzzle):Angle() end

    tmpVec:Set(w.eye)
    tmpVec:Sub(w.yawPivot)
    local pivot = self._fortYawBone and self:GetBoneMatrix(self._fortYawBone)

    if pivot then
        pos = LocalToWorld(tmpVec, angle_zero, pivot:GetTranslation(), pivot:GetAngles())
    else
        tmpYawAng.p = 0
        tmpYawAng.y = self.FortClYaw or self:GetFortYaw()
        tmpYawAng.r = 0
        tmpVec:Rotate(tmpYawAng)
        tmpVec:Add(w.yawPivot)
        pos = self:LocalToWorld(tmpVec)
    end

    return LVS:CalcView(self, ply, pos, angles, fov, pod)
end

local function dropModels(ent)
    if IsValid(ent.FortBody) then ent.FortBody:Remove() end
    if IsValid(ent.FortRig) then ent.FortRig:Remove() end
end

local function visualModel(path)
    local model = ClientsideModel(MarnalPackChemins.Model(path), RENDERGROUP_OPAQUE)
    if IsValid(model) then model:SetNoDraw(true) model:DrawShadow(false) end
    return model
end

function ENT:PostDraw()
    local driver = self:GetDriver()
    if not IsValid(driver) then dropModels(self) return end
    if driver == LocalPlayer() and not driver:ShouldDrawLocalPlayer() then return end
    if not IsValid(self.FortBody) or self.FortBody:GetModel() ~= driver:GetModel() then
        dropModels(self)
        self.FortBody = visualModel(driver:GetModel())
        if not IsValid(self.FortBody) then return end
        if self.FortGunnerModel then
            self.FortRig = visualModel(self.FortGunnerModel)
            if not IsValid(self.FortRig) then dropModels(self) return end
            self.FortBody:SetParent(self.FortRig)
            self.FortBody:AddEffects(EF_BONEMERGE)
        end
        self:CallOnRemove("FortGunnerModels",dropModels)
    end
    local rig = IsValid(self.FortRig) and self.FortRig or self.FortBody
    local yaw = self.FortClYaw or self:GetFortYaw()
    local elev = self.FortClElev or self:GetFortElevation()
    local sequence = self:GetSequenceName(self:GetSequence())
    local loading = sequence == "reload" and self:GetCycle() < .99
    local follow = self.FortFollowYaw or not self.FortGunnerModel or loading
    tmpRigAng.p = 0
    tmpRigAng.y = follow and yaw or 0
    tmpRigAng.r = 0
    local pivot = self.FortWeapon.yawPivot
    tmpVec:Set(self.FortGunnerModel and vector_origin or self.FortSeat)
    tmpVec:Sub(pivot)
    tmpVec:Rotate(tmpRigAng)
    tmpVec:Add(pivot)
    rig:SetPos(self:LocalToWorld(tmpVec))
    rig:SetAngles(self:LocalToWorldAngles(tmpRigAng))
    local seq = rig:LookupSequence(self.FortGunnerModel and (loading and "reload" or "aim") or "cidle_all")
    if seq >= 0 then rig:SetSequence(seq) rig:SetCycle(loading and self:GetCycle() or 0) end
    rig:SetPoseParameter("aim_yaw",follow and 0 or yaw)
    rig:SetPoseParameter("aim_pitch", elev)
    rig:InvalidateBoneCache()
    rig:SetupBones()
    local body = self.FortBody
    body:SetSkin(driver:GetSkin())
    for id = 0, driver:GetNumBodyGroups() - 1 do body:SetBodygroup(id,driver:GetBodygroup(id)) end
    body:SetupBones()
    body:DrawModel()
end

hook.Add("PrePlayerDraw", "Marnal.LVS.FortificationGunner", function(ply)
    local pod = ply:GetVehicle()
    if not IsValid(pod) then return end

    local fort = pod:GetParent()

    if IsValid(fort) and fort.IsMarnalEmplacement and IsValid(fort.FortBody)
        and fort:GetDriver() == ply then
        return true
    end
end)

