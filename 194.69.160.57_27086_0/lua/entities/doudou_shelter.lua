-- oink.industries
-- lua source: lua/entities/doudou_shelter.lua
-- Cat Shelter (nickeno): a volunteer admins put up (Entities > Doudou, admin only). E = the adoption menu: pick her
-- fur + name and adopt her (darkrp: doudou_pet_price_cat, sandbox: free; lua/doudou_pet/sv_shop.lua + cl_shop.lua).
-- A real HL2 citizen in a calm idle who looks at whoever is close, blinks and waves when someone walks up, a cardboard
-- box beside them with a cat curled up in it (a new one some time after she's adopted). Saved spots come back after a
-- restart / map change: doudou_shelter_save / _remove / _clear (also the Q menu). Nothing hurts them, players can't
-- move them (admins can, with the physgun: they stand back up on the floor).
AddCSLuaFile()

DoudouPet = DoudouPet or {}
DoudouPet.Shelters = DoudouPet.Shelters or {}

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Cat Shelter"
ENT.Author = "nickeno"
ENT.Category = "Doudou"
ENT.Spawnable = true
ENT.AdminOnly = false
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

-- who works there (HL2's own citizens: one is picked when it's put up and kept in its saved spot)
ENT.Volunteers = {
    "models/Humans/Group01/Female_01.mdl", "models/Humans/Group01/Female_02.mdl", "models/Humans/Group01/Female_03.mdl",
    "models/Humans/Group01/Female_04.mdl", "models/Humans/Group01/Female_06.mdl", "models/Humans/Group01/Female_07.mdl",
    "models/Humans/Group01/Male_01.mdl", "models/Humans/Group01/Male_02.mdl", "models/Humans/Group01/Male_03.mdl",
    "models/Humans/Group01/Male_04.mdl", "models/Humans/Group01/Male_05.mdl", "models/Humans/Group01/Male_06.mdl",
    "models/Humans/Group01/Male_07.mdl", "models/Humans/Group01/Male_08.mdl", "models/Humans/Group01/Male_09.mdl",
}
-- the box beside them (their own space: x ahead, y left), turned toward whoever stands in front; the cat in it sits like
-- a real cat in a box (doudou_pet init.lua SnapToBox). The box model: 32 x 24 x 13, flaps out 11 more on its sides
ENT.BoxPos, ENT.BoxYaw = Vector(18, -38, 0), 30
local CAT_IN_BOX = Vector(-1, 0, 1.2)
local NEW_CAT_AFTER = 45 -- (seconds after an adoption until the next cat is curled up in the box)
local LOOK_RANGE = 260
local HEAD_YAW_MAX, HEAD_UP_MAX, HEAD_DOWN_MAX = 55, 18, 22

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "AdoptT") -- the last adoption (the cat in the box is gone for a bit)
    self:NetworkVar("Int", 0, "BoxCoat")  -- the fur of the cat curled up in the box
end

-- the box's place + angles in the world
function ENT:BoxFrame()
    return LocalToWorld(self.BoxPos, Angle(0, self.BoxYaw, 0), self:GetPos(), Angle(0, self:GetAngles().y, 0))
end

-- what's solid: them + the box beside them (middle, half sizes, yaw; their own space). Both sides build the same
-- physics (the client needs it too: its traces + walking into them are worked out there)
local function Shapes(ent)
    return {
        { c = Vector(0, 0, 36), h = Vector(13, 13, 36), yaw = 0 },
        { c = ent.BoxPos + Vector(0, 0, 8), h = Vector(16, 21, 8), yaw = ent.BoxYaw },
    }
end
local function Corners(s)
    local out = {}
    for _, sx in ipairs({ -1, 1 }) do
        for _, sy in ipairs({ -1, 1 }) do
            for _, sz in ipairs({ -1, 1 }) do
                local p = Vector(s.h.x * sx, s.h.y * sy, s.h.z * sz)
                p:Rotate(Angle(0, s.yaw, 0))
                out[#out + 1] = s.c + p
            end
        end
    end
    return out
end
function ENT:BuildPhysics()
    local convex, mn, mx = {}, Vector(1e9, 1e9, 1e9), Vector(-1e9, -1e9, -1e9)
    for _, s in ipairs(Shapes(self)) do
        local pts = Corners(s)
        convex[#convex + 1] = pts
        for _, p in ipairs(pts) do
            mn.x, mn.y, mn.z = math.min(mn.x, p.x), math.min(mn.y, p.y), math.min(mn.z, p.z)
            mx.x, mx.y, mx.z = math.max(mx.x, p.x), math.max(mx.y, p.y), math.max(mx.z, p.z)
        end
    end
    self:PhysicsInitMultiConvex(convex)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:EnableCustomCollisions(true)
    self:SetCollisionBounds(mn, mx)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:SetMass(1000)
        phys:EnableMotion(false)
        phys:SetPos(self:GetPos())
        phys:SetAngles(self:GetAngles())
    end
end

-- clients: traces + walking into them are worked out here (the client's copy of the physics doesn't take part in
-- traces). The server uses the real physics (no TestCollision there). A box trace (a player walking) = the shapes
-- grown by the box's size; one that starts inside a shape doesn't hit it (nobody gets stuck)
if CLIENT then
    function ENT:TestCollision(startpos, delta, isbox, extents)
        local best
        local base = Angle(0, self:GetAngles().y, 0)
        for _, s in ipairs(Shapes(self)) do
            local pos, ang = LocalToWorld(s.c, Angle(0, s.yaw, 0), self:GetPos(), base)
            local h = s.h
            if isbox and extents then
                local a = math.rad(ang.y)
                local ca, sa = math.abs(math.cos(a)), math.abs(math.sin(a))
                h = Vector(h.x + ca * extents.x + sa * extents.y, h.y + sa * extents.x + ca * extents.y, h.z + extents.z)
            end
            local lp = WorldToLocal(startpos, angle_zero, pos, ang)
            if not (math.abs(lp.x) < h.x and math.abs(lp.y) < h.y and math.abs(lp.z) < h.z) then
                local hit, normal, frac = util.IntersectRayWithOBB(startpos, delta, pos, ang, -h, h)
                if hit and (not best or frac < best.Fraction) then best = { HitPos = hit, Normal = normal, Fraction = frac } end
            end
        end
        return best
    end
end

-- the closest living player in front of them (within LOOK_RANGE of their eyes): the one they look at (server: the
-- head, clients: the eyes)
function ENT:Watched()
    local eye = self:GetPos() + Vector(0, 0, 64)
    local best, who = LOOK_RANGE * LOOK_RANGE, nil
    for _, p in ipairs(player.GetAll()) do
        if p:Alive() then
            local e = p:EyePos()
            local d = e:DistToSqr(eye)
            if d < best and self:WorldToLocal(e).x > -8 then best, who = d, p end
        end
    end
    return who
end

if SERVER then
    function ENT:SpawnFunction(ply, tr, class)
        if not tr.Hit then return end
		if ply:GetCount(class) >= 1 then ULib.tsayError(ply, "You have reached the allowed limit of doudou_shelter.") return end
        local e = ents.Create(class)
        e:SetPos(tr.HitPos)
        -- (faces whoever puts it up)
        local yaw = (ply:GetPos() - tr.HitPos):Angle().y
        if ply:GetPos():DistToSqr(tr.HitPos) < 4 then yaw = ply:EyeAngles().y + 180 end
        e:SetAngles(Angle(0, yaw, 0))
        e:Spawn()
        e:Activate()
		ply:AddCount(class, e)
        -- (sandbox's spawn then "fixes" the spot with traces along the floor to its box's ends, which slid it sideways
        -- on bumpy ground: back on the spot, a tick later)
        local spot = tr.HitPos
        timer.Simple(0, function()
            if not IsValid(e) then return end
            e:SetPos(spot)
            e:Settle()
        end)
        return e
    end

    -- the volunteer (a saved spot's one, any case: GetModel gives lower case paths), else a random one
    local VOLUNTEER = {}
    for _, m in ipairs(ENT.Volunteers) do VOLUNTEER[string.lower(m)] = m end

    function ENT:Initialize()
        local mdl = isstring(self.dpModel) and VOLUNTEER[string.lower(self.dpModel)] or nil
        self:SetModel(mdl or self.Volunteers[math.random(#self.Volunteers)])
        -- solid: them + the box beside them, so nobody walks through either. never moved by anything but an admin
        self:BuildPhysics()
        self:SetUseType(SIMPLE_USE)
        self:SetBoxCoat(math.random(DoudouPet.BUILTIN_COATS or 11))
        self:Idle(true)
        DoudouPet.Shelters[self] = true
    end

    function ENT:OnRemove()
        DoudouPet.Shelters[self] = nil
    end

    -- the calm idle (a random point in it: two volunteers never move in step)
    function ENT:Idle(fresh)
        local seq = self:LookupSequence("idle_subtle")
        if seq and seq >= 0 then
            self:ResetSequence(seq)
            self:SetPlaybackRate(1)
            if fresh then self:SetCycle(math.Rand(0, 1)) end
        end
        self.wavingUntil = nil
    end

    function ENT:Wave()
        local seq = self:LookupSequence("Wave_close")
        if not seq or seq < 0 then return end
        self:ResetSequence(seq)
        self:SetCycle(0)
        self:SetPlaybackRate(1)
        self.wavingUntil = CurTime() + self:SequenceDuration(seq)
    end

    function ENT:Think()
        local now = CurTime()
        local who = self:Watched()
        -- a little wave for whoever walks up (once a minute each), then back to the calm idle
        if self.wavingUntil then
            if now >= self.wavingUntil then self:Idle(false) end
        elseif IsValid(who) and who:GetPos():DistToSqr(self:GetPos()) < 170 * 170 then
            self.waved = self.waved or {}
            if now > (self.waved[who] or 0) then
                self.waved[who] = now + 60
                self:Wave()
            end
        end
        -- the head turns to them (smooth, within what a neck does)
        local wy, wp = 0, 0
        if IsValid(who) then
            local lp = self:WorldToLocal(who:EyePos()) - Vector(0, 0, 64)
            wy = math.Clamp(math.deg(math.atan2(lp.y, lp.x)), -HEAD_YAW_MAX, HEAD_YAW_MAX)
            wp = math.Clamp(-math.deg(math.atan2(lp.z, math.max(lp:Length2D(), 1))), -HEAD_UP_MAX, HEAD_DOWN_MAX)
        end
        local dt = math.max(FrameTime(), engine.TickInterval())
        self.headY = math.Approach(self.headY or 0, wy, dt * 110)
        self.headP = math.Approach(self.headP or 0, wp, dt * 70)
        self:SetPoseParameter("head_yaw", self.headY)
        self:SetPoseParameter("head_pitch", self.headP)
        self:SetPoseParameter("spine_yaw", self.headY * 0.25)
        self:NextThink(now)
        return true
    end

    function ENT:Use(activator)
        if IsValid(activator) and activator:IsPlayer() and DoudouPet.ShelterOpen then DoudouPet.ShelterOpen(activator, self) end
    end

    -- where an adopted cat hops out: in front of the box (or beside it), on the floor, facing her new owner
    function ENT:AdoptSpot(ply)
        local bpos, bang = self:BoxFrame()
        -- (far enough that her tail clears the box + its flaps: 16 + 11 out to its sides, her body ~30 long)
        for _, off in ipairs({ Vector(44, 0, 0), Vector(4, -40, 0), Vector(-44, 0, 0) }) do
            local p = LocalToWorld(off, angle_zero, bpos, bang)
            local tr = util.TraceHull({ start = p + Vector(0, 0, 24), endpos = p - Vector(0, 0, 60), mins = Vector(-9, -9, 0),
                maxs = Vector(9, 9, 20), mask = MASK_NPCSOLID, filter = self })
            if tr.Hit and not tr.StartSolid then
                local yaw = IsValid(ply) and (ply:GetPos() - tr.HitPos):Angle().y or bang.y
                return tr.HitPos + Vector(0, 0, 1), yaw
            end
        end
        local p = IsValid(ply) and ply:GetPos() or self:GetPos()
        return p + Vector(0, 0, 2), 0
    end

    -- she's adopted: the box stays empty for a bit, then another cat is curled up in it
    function ENT:Adopted()
        self:SetAdoptT(CurTime())
        local n = DoudouPet.BUILTIN_COATS or 11
        timer.Create("DoudouShelterNext" .. self:EntIndex(), NEW_CAT_AFTER - 1, 1, function()
            if not IsValid(self) then return end
            local old = self:GetBoxCoat()
            local c = math.random(n - 1)
            if c >= old then c = c + 1 end
            self:SetBoxCoat(c)
        end)
    end

    -- after an admin carried them with the physgun: upright, on the floor, still again
    function ENT:Settle()
        self:SetAngles(Angle(0, self:GetAngles().y, 0))
        local tr = util.TraceLine({ start = self:GetPos() + Vector(0, 0, 40), endpos = self:GetPos() - Vector(0, 0, 500), filter = self, mask = MASK_SOLID })
        if tr.Hit then self:SetPos(tr.HitPos) end
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:EnableMotion(false)
            phys:Sleep()
        end
    end

    -- dupes / saves: never the people they waved at
    function ENT:OnEntityCopyTableFinish(data)
        data.waved = nil
        data.wavingUntil = nil
    end
    function ENT:PostEntityPaste(ply)
		if ply:GetCount("doudou_shelter") >= 1 then ULib.tsayError(ply, "You have reached the allowed limit of doudou_shelter.") self:Remove() return end
        self.waved = nil
        self:Idle(true)
        self:Settle()
		ply:AddCount("doudou_shelter", self)
    end
    return
end

-- ============================================================
-- client: the face (eyes on whoever they look at, blinks) + the box with the cat in it
-- ============================================================
language.Add("doudou_shelter", "Cat Shelter")

function ENT:Initialize()
    self:BuildPhysics()
    self:SetRenderBounds(Vector(-40, -75, -8), Vector(60, 40, 82))
end

-- the client's copy of the physics stays where they are (an admin may carry them; a full update can drop it)
function ENT:Think()
    local phys = self:GetPhysicsObject()
    if not IsValid(phys) then
        self:BuildPhysics()
    elseif phys:GetPos():DistToSqr(self:GetPos()) > 0.01 or math.abs(math.AngleDifference(phys:GetAngles().y, self:GetAngles().y)) > 0.1 then
        phys:SetPos(self:GetPos())
        phys:SetAngles(self:GetAngles())
    end
    self:SetNextClientThink(CurTime() + 0.25)
    return true
end

local function ClientModel(self, key, mdl)
    local m = self[key]
    if not IsValid(m) then
        m = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
        if not IsValid(m) then return nil end
        m:SetNoDraw(true)
        self[key] = m
    end
    return m
end

function ENT:OnRemove()
    if IsValid(self.dpBox) then self.dpBox:Remove() end
    if IsValid(self.dpCat) then self.dpCat:Remove() end
end

-- once per frame (water reflections etc draw them again: same pose, so the redraws line up)
function ENT:Face()
    local fn = FrameNumber()
    if self.faceFrame == fn then return end
    self.faceFrame = fn
    local now = CurTime()
    -- blinks every few seconds (a quick close + open), now and then a double one
    local id = self.blinkId
    if id == nil then id = self:GetFlexIDByName("blink") or false self.blinkId = id end
    if id then
        if now > (self.nextBlink or 0) then
            self.blinkAt = now
            self.nextBlink = now + (math.random() < 0.15 and 0.35 or math.Rand(2.2, 5.5))
        end
        local t = now - (self.blinkAt or -9)
        local w = t < 0.07 and t / 0.07 or (t < 0.16 and 1 - (t - 0.07) / 0.09 or 0)
        self:SetFlexWeight(id, math.Clamp(w, 0, 1))
    end
    -- eyes on the closest player in front (the head is turned by the server)
    local att = self.eyeAtt
    if att == nil then att = self:LookupAttachment("eyes") or 0 self.eyeAtt = att end
    if att and att > 0 then
        local a = self:GetAttachment(att)
        local who = self:Watched()
        if a and IsValid(who) then
            self:SetEyeTarget(WorldToLocal(who:EyePos(), angle_zero, a.Pos, a.Ang))
        elseif a then
            self:SetEyeTarget(WorldToLocal(a.Pos + self:GetForward() * 100, angle_zero, a.Pos, a.Ang))
        end
    end
end

function ENT:Draw(flags)
    self:Face()
    self:DrawModel(flags)

    -- the box beside them, the cat curled up in it (gone for a bit after she's adopted)
    local box = ClientModel(self, "dpBox", "models/doudou_pet/box.mdl")
    if not box then return end
    local bpos, bang = self:BoxFrame()
    box:SetPos(bpos)
    box:SetAngles(bang)
    box:SetupBones()
    box:DrawModel()

    local at = self:GetAdoptT()
    if at > 0 and CurTime() - at < NEW_CAT_AFTER then return end
    local cat = ClientModel(self, "dpCat", "models/doudou_pet/doudou.mdl")
    if not cat then return end
    local seq = self.catSeq
    if not seq then
        seq = cat:LookupSequence("sit")
        if not seq or seq < 0 then seq = 0 end
        self.catSeq = seq
        cat:ResetSequence(seq)
        self.catDur = math.max(cat:SequenceDuration(seq), 0.5)
    end
    -- (sitting up in the box: her head + chest over its edge. her own breathing loop, blinks now and then, a long
    -- slow one sometimes)
    local now = CurTime()
    cat:SetCycle((now / self.catDur + self:EntIndex() * 0.37) % 1)
    if now > (self.catNextBlink or 0) then
        self.catBlinkAt = now
        self.catBlinkLen = math.random() < 0.25 and 0.9 or 0.14
        self.catNextBlink = now + math.Rand(2.5, 6)
    end
    local closed = now - (self.catBlinkAt or -9) < (self.catBlinkLen or 0.14)
    if DoudouPet.SetCoatSkin then DoudouPet.SetCoatSkin(cat, self:GetBoxCoat(), closed) end
    local cpos = LocalToWorld(CAT_IN_BOX, angle_zero, bpos, bang)
    cat:SetPos(cpos)
    cat:SetAngles(bang)
    cat:SetupBones()
    cat:DrawModel()
end

-- the hint when looking at them up close
surface.CreateFont("DoudouShelterHint", { font = "Trebuchet24", size = 20, weight = 700, antialias = true })
hook.Add("HUDPaint", "DoudouShelterHint", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    if IsValid(DoudouPet.ShelterMenu) then return end
    local tr = ply:GetEyeTrace()
    local e = tr.Entity
    if not IsValid(e) or e:GetClass() ~= "doudou_shelter" or tr.HitPos:DistToSqr(ply:EyePos()) > 130 * 130 then return end
    draw.SimpleTextOutlined("e to adopt a cat", "DoudouShelterHint", ScrW() / 2, ScrH() / 2 + 40, Color(255, 225, 190, 235),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 200))
end)

