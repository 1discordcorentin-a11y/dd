-- oink.industries
-- lua source: addons/feu_vert_complet/lua/feu_vert/sh_base_vehicule.lua
return function(ENT, BaseClass)
    local MODEL_TO_GLIDE = Angle(0, -90, 0)
    local GARDE_CAISSE = 13

    local convexCache = {}

    local function RotatedConvexes(ent)
        local mdl = ent:GetModel()
        if convexCache[mdl] ~= nil then return convexCache[mdl] or nil end

        ent:PhysicsInit(SOLID_VPHYSICS)
        local phys = ent:GetPhysicsObject()
        if not IsValid(phys) then
            convexCache[mdl] = false
            return nil
        end

        local out, mins, maxs = {}, Vector(1e9, 1e9, 1e9), Vector(-1e9, -1e9, -1e9)
        for _, convex in ipairs(phys:GetMeshConvexes() or {}) do
            local pts = {}
            for _, v in ipairs(convex) do
                local p = v.pos
                local q = Vector(p.y, -p.x, p.z)
                pts[#pts + 1] = q
                mins.x, mins.y, mins.z = math.min(mins.x, q.x), math.min(mins.y, q.y), math.min(mins.z, q.z)
                maxs.x, maxs.y, maxs.z = math.max(maxs.x, q.x), math.max(maxs.y, q.y), math.max(maxs.z, q.z)
            end
            if #pts >= 4 then out[#out + 1] = pts end
        end

        if #out == 0 then
            convexCache[mdl] = false
            return nil
        end

        convexCache[mdl] = { convexes = out, mins = mins, maxs = maxs }
        return convexCache[mdl]
    end

    local function ReleverPlancher(ent, data)
        local roues = ent.LPWheels
        if not roues or #roues < 3 then return data end
        local zs = 0
        for _, w in ipairs(roues) do zs = zs + w.pos[3] end
        local plancher = zs / #roues - (ent.LPWheelRadius or 15) + GARDE_CAISSE
        if plancher <= data.mins.z + 0.5 then return data end
        local out, mins, maxs = {}, Vector(1e9, 1e9, 1e9), Vector(-1e9, -1e9, -1e9)
        for _, convex in ipairs(data.convexes) do
            local pts, haut = {}, -1e9
            for _, p in ipairs(convex) do
                local q = Vector(p.x, p.y, math.max(p.z, plancher))
                pts[#pts + 1] = q
                haut = math.max(haut, q.z)
            end
            if haut - plancher >= 1 then
                out[#out + 1] = pts
                for _, q in ipairs(pts) do
                    mins.x, mins.y, mins.z = math.min(mins.x, q.x), math.min(mins.y, q.y), math.min(mins.z, q.z)
                    maxs.x, maxs.y, maxs.z = math.max(maxs.x, q.x), math.max(maxs.y, q.y), math.max(maxs.z, q.z)
                end
            end
        end
        if #out == 0 then return data end
        return { convexes = out, mins = mins, maxs = maxs }
    end

    function ENT:LPInitRotatedPhysics()
        local brut = RotatedConvexes(self)
        local data = brut and ReleverPlancher(self, brut)
        self:PhysicsDestroy()

        if data then
            self:PhysicsInitMultiConvex(data.convexes)
            self:SetCollisionBounds(data.mins, data.maxs)
        else
            local mn, mx = self:OBBMins(), self:OBBMaxs()
            local a, b = Vector(mn.y, -mx.x, mn.z), Vector(mx.y, -mn.x, mx.z)
            self:PhysicsInitBox(a, b)
            self:SetCollisionBounds(a, b)
        end

        self:SetSolid(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:EnableCustomCollisions(true)

        return IsValid(self:GetPhysicsObject())
    end

    local IntersectRayWithOBB = util.IntersectRayWithOBB

    function ENT:TestCollision(startpos, delta, isbox, extents)
        local mins, maxs = self:OBBMins(), self:OBBMaxs()
        if isbox and extents then
            mins, maxs = mins - extents, maxs + extents
        end
        local pos, normal, fraction = IntersectRayWithOBB(startpos, delta, self:GetPos(), self:GetAngles(), mins, maxs)
        if pos then
            return { HitPos = pos, Normal = normal, Fraction = fraction }
        end
    end

    if SERVER then
        function ENT:InitializePhysics()
            self:LPInitRotatedPhysics()
        end

        function ENT:GetSpawnColor()
            return Color(255, 255, 255)
        end

        function ENT:OnPostInitialize()
            BaseClass.OnPostInitialize(self)

            local phys = self:GetPhysicsObject()
            if self.LPInertieFacteur and IsValid(phys) then
                local i, f = phys:GetInertia(), self.LPInertieFacteur
                phys:SetInertia(Vector(i.x * f.x, i.y * f.y, i.z * f.z))
            end

            local d = self.LPDirection
            if d then
                if d.angle then self:SetMaxSteerAngle(d.angle) end
                if d.coneAngle then self:SetSteerConeMaxAngle(d.coneAngle) end
                if d.coneVitesse then self:SetSteerConeMaxSpeed(d.coneVitesse) end
                if d.reactivite then self:SetSteerConeChangeRate(d.reactivite) end
            end

            self.VehicleTable = {}
            if self.SetPhotonNet_HasPhoton then self:SetPhotonNet_HasPhoton(false) end
            self.PhotonQuarantined = true

            self:LPAppliquerApparence()
            timer.Simple(0.5, function() if IsValid(self) then self:LPAppliquerApparence() end end)
            timer.Simple(2, function() if IsValid(self) then self:LPAppliquerApparence() end end)
        end

        function ENT:LPAppliquerApparence()
            if self.LPSkin then self:SetSkin(self.LPSkin) end
            for idx, mat in pairs(self.LPSubMaterials or {}) do
                if isnumber(idx) and isstring(mat) then self:SetSubMaterial(idx, mat) end
            end
            for id, val in pairs(self.LPBodygroups or {}) do
                if isnumber(id) and isnumber(val) then self:SetBodygroup(id, val) end
            end
        end

        function ENT:CreateFeatures()
            for key, val in pairs(self.LPEngine or {}) do
                if key ~= "BaseClass" then
                    local setter = self["Set" .. key]
                    if isfunction(setter) then
                        setter(self, val)
                    else
                        ErrorNoHalt("[Feu Vert] Réglage inconnu « " .. key .. " » sur " .. self:GetClass() .. "\n")
                    end
                end
            end

            for _, s in ipairs(self.LPSeats or {}) do
                local seat = self:CreateSeat(s.pos, s.ang or Angle(0, 270, 0), s.exit or Vector(0, 80, 0), true)
                if IsValid(seat) then
                    seat.VehicleTable = {}
                    timer.Simple(0.5, function()
                        if IsValid(seat) and seat.SetPhotonNet_HasPhoton then
                            seat:SetPhotonNet_HasPhoton(false)
                        end
                    end)
                end
            end

            local demiCourse = Vector(0, 0, self:GetSuspensionLength() * 0.5)
            for _, w in ipairs(self.LPWheels or {}) do
                local wheel = self:CreateWheel(w.pos + demiCourse, {
                    steerMultiplier = w.steer or 0,
                    isFrontWheel = (w.steer or 0) ~= 0,
                })
                if IsValid(wheel) then Glide.HideEntity(wheel, true) end
            end

            self:ChangeWheelRadius(self.LPWheelRadius or 15)
        end

        function ENT:ChangeSirenState(state)
            if self.LPSansSirene then
                state = math.floor(state)
                if state > 1 then state = 0 elseif state < 0 then state = 1 end
            end
            BaseClass.ChangeSirenState(self, state)
        end

        function ENT:OnDriverEnter()
            BaseClass.OnDriverEnter(self)
            if not self.CanSwitchSiren then return end
            local driver = self:GetDriver()
            if IsValid(driver) and Glide.SendButtonActionNotification then
                Glide.SendButtonActionNotification(driver, "Gyrophares : allumer / éteindre",
                    "materials/glide/icons/car.png", "land_controls", "siren")
            end
        end

        function ENT:Explode(attacker, inflictor)
            local mdl, ang = self:GetModel(), self:LocalToWorldAngles(MODEL_TO_GLIDE)
            local crees = {}
            hook.Add("OnEntityCreated", "FeuVert_Epave", function(e) crees[#crees + 1] = e end)
            local ok, err = pcall(BaseClass.Explode, self, attacker, inflictor)
            hook.Remove("OnEntityCreated", "FeuVert_Epave")

            for _, e in ipairs(crees) do
                if IsValid(e) and e:GetClass() == "glide_gib" and e:GetModel() == mdl then e:SetAngles(ang) end
            end
            if not ok then ErrorNoHalt("[Feu Vert] Explode : " .. tostring(err) .. "\n") end
        end
    end

    if CLIENT then
        function ENT:Initialize()
            BaseClass.Initialize(self)
            self:EnableCustomCollisions(true)
            self.VehicleTable = {}
            self.PhotonQuarantined = true

            local mn, mx = self:OBBMins(), self:OBBMaxs()
            local r = math.max(mx.x, -mn.x, mx.y, -mn.y) + 40
            self:SetRenderBounds(Vector(-r, -r, mn.z - 20), Vector(r, r, mx.z + 60))
        end

        function ENT:OnRemove(fullUpdate)
            BaseClass.OnRemove(self, fullUpdate)
            self:LPRemoveVisual()
        end

        function ENT:LPRemoveVisual()
            if IsValid(self.lpVisual) then self.lpVisual:Remove() end
            for _, p in ipairs(self.lpProps or {}) do
                if IsValid(p.ent) then p.ent:Remove() end
            end
            self.lpVisual, self.lpProps, self.lpWheelMap, self.lpRestRel = nil, nil, nil, nil
        end

        function ENT:LPCreateVisual()
            if IsValid(self.lpVisual) then return self.lpVisual end

            local csm = ClientsideModel(self:GetModel(), RENDERGROUP_OPAQUE)
            if not IsValid(csm) then return end
            csm:SetNoDraw(true)
            csm.lpOwner = self
            csm:AddCallback("BuildBonePositions", function(m)
                local veh = m.lpOwner
                if IsValid(veh) then veh:LPBuildWheelBones(m) end
            end)
            self.lpVisual = csm
            self.lpNextSync = 0

            local seq = csm:LookupSequence("idle")
            if seq and seq >= 0 then
                csm:ResetSequence(seq)
                csm:SetCycle(0)
                csm:SetPlaybackRate(0)
            end

            self.lpProps = {}
            for _, p in ipairs(self.LPProps or {}) do
                local e = ClientsideModel(p.model, RENDERGROUP_OPAQUE)
                if IsValid(e) then
                    e:SetNoDraw(true)
                    if p.scale and p.scale ~= 1 then e:SetModelScale(p.scale, 0) end
                    if p.skin then e:SetSkin(p.skin) end
                    for _, bg in ipairs(p.bodygroups or {}) do e:SetBodygroup(bg[1], bg[2]) end
                    local subMats
                    for idx, mat in pairs(p.submaterials or {}) do
                        subMats = subMats or {}
                        subMats[tonumber(idx)] = Material(mat)
                    end
                    self.lpProps[#self.lpProps + 1] = { ent = e, pos = p.pos, ang = p.ang, subMats = subMats }
                end
            end

            return csm
        end

        function ENT:LPBuildWheelMap(csm)
            local map, roues = {}, {}
            for _, c in ipairs(self:GetChildren()) do
                if c:GetClass() == "glide_wheel" then roues[#roues + 1] = c end
            end

            for _, w in ipairs(self.LPWheels or {}) do
                local bone = csm:LookupBone(w.bone)
                local best, bestDist
                for _, r in ipairs(roues) do
                    local lp = r:GetLocalPos()
                    local d = (lp.x - w.pos.x) ^ 2 + (lp.y - w.pos.y) ^ 2
                    if not bestDist or d < bestDist then best, bestDist = r, d end
                end
                if bone and IsValid(best) then
                    local e = { bone = bone, wheel = best, restZ = w.pos.z }
                    if self.LPWheelMode == "pose" and w.att then
                        local id = csm:LookupPoseParameter("vehicle_" .. w.att .. "_spin")
                        if id and id >= 0 then e.spinPose = "vehicle_" .. w.att .. "_spin" end
                    end
                    map[#map + 1] = e
                end
            end

            if #map == #(self.LPWheels or {}) and #map > 0 then
                self.lpWheelMap = map
            end
        end

        function ENT:LPBuildWheelBones(csm)
            local map = self.lpWheelMap
            if not map then return end

            local rest = self.lpRestRel
            if not rest then
                rest = {}
                self.lpRestRel = rest
            end
            local volantDroit = math.abs(self.lpPoseSteer or 0) < 0.001
            local vehAng = self:GetAngles()

            for _, e in ipairs(map) do
                local w = e.wheel
                local m = csm:GetBoneMatrix(e.bone)
                if m and IsValid(w) then
                    if e.spinPose then
                        local dz = w:GetLocalPos().z - e.restZ
                        m:SetTranslation(m:GetTranslation() + self:GetUp() * dz)
                        csm:SetBoneMatrix(e.bone, m)
                    else
                        local rel = rest[e.bone]
                        if not rel and volantDroit then
                            local _, r = WorldToLocal(vector_origin, m:GetAngles(), vector_origin, vehAng)
                            rest[e.bone] = r
                            rel = r
                        end
                        if rel then
                            local _, a = LocalToWorld(vector_origin, rel, vector_origin, w:GetAngles())
                            m:SetAngles(a)
                            m:SetTranslation(w:GetPos())
                            csm:SetBoneMatrix(e.bone, m)
                        end
                    end
                end
            end
        end

        function ENT:LPSyncAppearance(csm)
            local t = RealTime()
            if t < (self.lpNextSync or 0) then return end
            self.lpNextSync = t + 0.2

            if csm:GetSkin() ~= self:GetSkin() then csm:SetSkin(self:GetSkin()) end
            for i = 0, self:GetNumBodyGroups() - 1 do
                local v = self:GetBodygroup(i)
                if csm:GetBodygroup(i) ~= v then csm:SetBodygroup(i, v) end
            end
            if csm:GetMaterial() ~= self:GetMaterial() then csm:SetMaterial(self:GetMaterial()) end
            for i = 0, #(self:GetMaterials() or {}) - 1 do
                local sm = self:GetSubMaterial(i)
                if csm:GetSubMaterial(i) ~= sm then csm:SetSubMaterial(i, sm) end
            end

            for _, c in ipairs(self:GetChildren()) do
                if c:GetClass() == "prop_vehicle_prisoner_pod" then
                    c.VehicleTable = c.VehicleTable or {}
                    if istable(c.EMVProps) then
                        for _, p in pairs(c.EMVProps) do
                            if IsValid(p) then p:Remove() end
                        end
                        c.EMVProps = nil
                    end
                    c.Photon_ScanEMVProps = function() end
                    c.Photon_SetupEMVProps = function() end
                end
            end

            local map = self.lpWheelMap
            if map then
                for _, e in ipairs(map) do
                    if not IsValid(e.wheel) then
                        self.lpWheelMap = nil
                        break
                    end
                end
            end
            if not self.lpWheelMap then self:LPBuildWheelMap(csm) end
        end

        function ENT:Draw()
            local csm = self:LPCreateVisual()
            if not IsValid(csm) then
                self:DrawModel()
                return
            end

            self:LPSyncAppearance(csm)

            csm:SetPos(self:GetPos())
            csm:SetAngles(self:LocalToWorldAngles(MODEL_TO_GLIDE))

            if not self.lpSansOmbre then
                self.lpSansOmbre = true
                self:DrawShadow(false)
            end

            self.lpPoseSteer = self:GetSteering()
            csm:SetPoseParameter("vehicle_steer", self.lpPoseSteer)

            local map = self.lpWheelMap
            if map and map[1] then
                local vitesse = self:GetVelocity():Dot(self:GetForward())
                local delta = math.deg(vitesse / math.max(self.LPWheelRadius or 15, 1)) * FrameTime()
                for _, e in ipairs(map) do
                    if e.spinPose then
                        e.spin = ((e.spin or 0) + delta) % 360
                        csm:SetPoseParameter(e.spinPose, math.NormalizeAngle(e.spin))
                    end
                end
            end
            csm:InvalidateBoneCache()

            for _, p in ipairs(self.lpProps or {}) do
                local e = p.ent
                if IsValid(e) then
                    e:SetPos(csm:LocalToWorld(p.pos))
                    e:SetAngles(csm:LocalToWorldAngles(p.ang))
                    if p.subMats then
                        for idx, mat in pairs(p.subMats) do render.MaterialOverrideByIndex(idx, mat) end
                        e:DrawModel()
                        render.MaterialOverrideByIndex()
                    else
                        e:DrawModel()
                    end
                end
            end

            local col = self:GetColor()
            render.SetBlend(1)
            render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
            csm:DrawModel()
            if self.LPDessinApres then self:LPDessinApres(csm) end
            render.SetColorModulation(1, 1, 1)
        end
    end
end

