-- oink.industries
-- lua source: lua/entities/doudou_scratcher.lua
-- Scratching Post (nickeno): carpet, sisal rope, a platform on top + a pom-pom on a string. Doudou scratches it, bats
-- the pom-pom and naps on top (lua/doudou_pet/sv_scratcher.lua + cl_scratcher.lua).
-- The model is built by _dev/doudou_pet/scratcher.py. The pom-pom swings on the client (its 2 bones are posed here):
-- her paws + head and players walking into it push it.
AddCSLuaFile()

DoudouPet = DoudouPet or {}
DoudouPet.Scratchers = DoudouPet.Scratchers or {}

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Scratching Post"
ENT.Author = "nickeno"
ENT.Category = "Doudou"
ENT.Spawnable = true
ENT.AdminOnly = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

local MODEL = "models/doudou_pet/scratcher.mdl"

-- [scratcher.py sizes begin] (written by _dev/doudou_pet/scratcher.py, model space: origin = the base's bottom)
local BASE_H, PLAT_BOT, PLAT_TOP = 2.60, 43.80, 46.00
local BASE_HALF, PLAT_HALF = 15.00, 13.50
local POLE_OUT = 3.464
local PLAT_YAW, PLAT_RC, BASE_RC = 45.0, 2.60, 2.70   -- (the platform is turned on the base)
local TOY_OUT = 17.615        -- the pom-pom hangs this far out along the model's +x
local TOY_L = 24.800          -- the cord's top -> the pom-pom's middle
local POM_R = 1.40
-- [scratcher.py sizes end]

-- (for sv_scratcher.lua / cl_scratcher.lua)
DoudouPet.PostDims = { BASE_H = BASE_H, PLAT_BOT = PLAT_BOT, PLAT_TOP = PLAT_TOP, BASE_HALF = BASE_HALF, PLAT_HALF = PLAT_HALF,
    POLE_OUT = POLE_OUT, PLAT_YAW = PLAT_YAW, TOY_OUT = TOY_OUT, TOY_L = TOY_L, POM_R = POM_R }

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Percher") -- the cat sitting on top (one at a time)
end

if CLIENT then
    local GRAV = Vector(0, 0, -600)
    local DAMP = 0.55       -- (air drag on a fluffy ball: a swing dies down in a few seconds)
    local PAD = Vector(0.9, 0, -2.6)
    local HIT_SOUNDS = { "physics/body/body_medium_impact_soft1.wav", "physics/body/body_medium_impact_soft3.wav",
        "physics/body/body_medium_impact_soft4.wav", "physics/body/body_medium_impact_soft7.wav" }

    -- poses the cord + pom-pom bones from the simulated pom-pom spot: the cord turns about its top, the ball follows
    local function ToyBones(ent)
        local B = ent.toyB
        local cb, pb = ent.toyCordBone, ent.toyPomBone
        if not B or not cb or not pb or cb < 0 or pb < 0 then return end
        local mc, mp = ent:GetBoneMatrix(cb), ent:GetBoneMatrix(pb)
        if not mc or not mp then return end
        local A = mc:GetTranslation()
        local P0 = mp:GetTranslation()
        local r0 = P0 - A
        local len = r0:Length()
        if len < 1 then return end
        r0:Div(len)
        local r1 = B - A
        local l1 = r1:Length()
        if l1 < 1 then return end
        r1:Div(l1)
        local axis = r0:Cross(r1)
        local s = axis:Length()
        local spin = ent.toySpin or 0
        if s > 1e-6 then
            axis:Div(s)
            local deg = math.deg(math.atan2(s, r0:Dot(r1)))
            local a1 = mc:GetAngles()
            a1:RotateAroundAxis(axis, deg)
            mc:SetAngles(a1)
            ent:SetBoneMatrix(cb, mc)
            local a2 = mp:GetAngles()
            a2:RotateAroundAxis(axis, deg)
            a2:RotateAroundAxis(r1, spin)
            mp:SetAngles(a2)
            mp:SetTranslation(A + r1 * math.min(len, l1))
            ent:SetBoneMatrix(pb, mp)
        elseif spin ~= 0 then
            local a2 = mp:GetAngles()
            a2:RotateAroundAxis(r1, spin)
            mp:SetAngles(a2)
            ent:SetBoneMatrix(pb, mp)
        end
    end

    local function HasCB(ent, fn)
        local cbs = ent.GetCallbacks and ent:GetCallbacks("BuildBonePositions")
        if not cbs then return ent.toyCB ~= nil end
        for _, cb in pairs(cbs) do
            if cb == fn or (istable(cb) and cb.Function == fn) then return true end
        end
        return false
    end

    function ENT:Initialize()
        -- (room for the pom-pom swinging out past the platform's corner)
        local r = TOY_OUT + TOY_L + 2
        self:SetRenderBounds(Vector(-r, -r, -1), Vector(r, r, PLAT_TOP + 2))
        self.toyLast = {}
    end

    -- where the pom-pom is (her head follows it while she bats it: cl_init.lua LookTarget)
    function ENT:DoudouLookPos(cat)
        if self.toyB and IsValid(cat) and cat:GetPos():DistToSqr(self.toyB) < 60 * 60 then return self.toyB end
    end

    -- push the pom-pom out of a ball (c, r) moving at vel: it bounces off + takes its speed. true = it was touched
    local function PushOut(B, V, c, r, vel, bounce)
        local d = B - c
        local dist = d:Length()
        local rr = r + POM_R
        if dist >= rr or dist < 1e-4 then return false end
        d:Div(dist)
        B:Set(c + d * rr)
        local rel = V - vel
        local vn = rel:Dot(d)
        if vn < 0 then V:Sub(d * (vn * (1 + bounce))) end
        return true
    end

    -- the cats + players around: her paws (the swat), her head (she bumps it rearing up), a player walking into it
    function ENT:ToyTouch(B, V, dt)
        local now = CurTime()
        local last = self.toyLast
        for _, cat in ipairs(ents.FindInSphere(B, 40)) do
            if cat:GetClass() == "doudou_pet" and not cat:GetNoDraw() then
                for _, bn in ipairs({ "foot_fl", "foot_fr", "head" }) do
                    local id = cat:LookupBone(bn)
                    local m = id and cat:GetBoneMatrix(id)
                    if m then
                        local head = bn == "head"
                        -- (her head: a ball round the middle of her big round head; a paw: the paw ball, a bit forward of the pad)
                        local p = head and (m:GetTranslation() + m:GetForward() * 0.6) or LocalToWorld(PAD + Vector(0.6, 0, 1.0), angle_zero, m:GetTranslation(), m:GetAngles())
                        local key = cat:EntIndex() * 8 + (head and 2 or (bn == "foot_fl" and 0 or 1))
                        local lp = last[key]
                        local vel = (lp and dt > 0 and now - lp.t < 0.1) and (p - lp.p) / math.max(now - lp.t, 1 / 200) or Vector(0, 0, 0)
                        last[key] = { p = p, t = now }
                        if vel:LengthSqr() > 600 * 600 then vel:Normalize() vel:Mul(600) end
                        -- (her head ball r 5: at r 6 it touched the pom-pom when her head turned to it before a swat
                        -- (her real head stays 1.8+ from it, gen.py batup) + pushed it away from the paw, 2026-10-07)
                        if PushOut(B, V, p, head and 5.0 or 2.2, vel, head and 0.2 or 0.6) and not head then
                            local sp = vel:Length()
                            -- (for tests: paw touches + the fastest one)
                            self.toyPawTouches = (self.toyPawTouches or 0) + 1
                            self.toyPawTop = math.max(self.toyPawTop or 0, sp)
                            self.toySpinV = (self.toySpinV or 0) + math.Clamp(sp, 0, 400) * (math.random() < 0.5 and -1 or 1)
                            if sp > 15 and now > (self.nextHitSound or 0) then
                                self.nextHitSound = now + 0.25
                                sound.Play(HIT_SOUNDS[math.random(#HIT_SOUNDS)], B, 55, math.random(150, 175), math.Clamp(sp / 500, 0.08, 0.3))
                            end
                        end
                    end
                end
            elseif cat:IsPlayer() and cat:Alive() then
                -- (a player's body: a box round them, their speed pushes it along)
                local L = B - cat:GetPos()
                if math.abs(L.x) < 16 + POM_R and math.abs(L.y) < 16 + POM_R and L.z > -POM_R and L.z < 72 then
                    local c = cat:GetPos() + Vector(0, 0, math.Clamp(L.z, 0, 70))
                    PushOut(B, V, c, 16, cat:GetVelocity(), 0.3)
                end
            end
        end
    end

    -- one sim step per frame: a ball on a string (gravity, drag, the string's length), kept off the post itself
    function ENT:ToyStep()
        local fn = FrameNumber()
        if self.toyFrame == fn then return end
        self.toyFrame = fn
        local att = self.toyAtt
        if not att then
            att = self:LookupAttachment("toy")
            self.toyAtt = att
            self.toyCordBone = self:LookupBone("cord")
            self.toyPomBone = self:LookupBone("pompom")
        end
        local a = att and att > 0 and self:GetAttachment(att)
        if not a then return end
        local A = a.Pos
        if not self.toyB or self.toyB:DistToSqr(A) > (TOY_L * 3) ^ 2 then
            self.toyB = A - Vector(0, 0, TOY_L)
            self.toyV = Vector(0, 0, 0)
            self.toySpin, self.toySpinV = 0, 0
        end
        local dt = math.Clamp(FrameTime(), 0, 1 / 30)
        if dt <= 0 then return end
        local B, V = self.toyB, self.toyV
        V:Add(GRAV * dt)
        V:Mul(math.max(0, 1 - DAMP * dt))
        B:Add(V * dt)
        if EyePos():DistToSqr(B) < 1200 * 1200 then self:ToyTouch(B, V, dt) end
        -- the string: never longer than it is (slack is fine)
        local d = B - A
        local len = d:Length()
        if len > TOY_L then
            d:Div(len)
            B:Set(A + d * TOY_L)
            local vr = V:Dot(d)
            if vr > 0 then V:Sub(d * vr) end
        end
        -- the post: the pole, the base and the (turned) platform push it away (in the post's own space)
        local L = self:WorldToLocal(B)
        local moved = false
        if L.z > BASE_H and L.z < PLAT_BOT then
            local r = math.sqrt(L.x * L.x + L.y * L.y)
            if r < POLE_OUT + POM_R and r > 0.01 then
                local k = (POLE_OUT + POM_R) / r
                L.x, L.y = L.x * k, L.y * k
                moved = true
            end
        end
        local pr = math.rad(-PLAT_YAW)
        local px, py = L.x * math.cos(pr) - L.y * math.sin(pr), L.x * math.sin(pr) + L.y * math.cos(pr)
        if math.abs(px) < PLAT_HALF and math.abs(py) < PLAT_HALF and L.z > PLAT_BOT - POM_R - 0.3 then
            L.z = PLAT_BOT - POM_R - 0.3
            moved = true
        end
        if math.abs(L.x) < BASE_HALF and math.abs(L.y) < BASE_HALF and L.z < BASE_H + POM_R then
            L.z = BASE_H + POM_R
            moved = true
        elseif L.z < POM_R then
            L.z = POM_R -- (the floor)
            moved = true
        end
        if moved then
            local nb = self:LocalToWorld(L)
            local push = nb - B
            B:Set(nb)
            local pl = push:Length()
            if pl > 1e-4 then
                push:Div(pl)
                local vn = V:Dot(push)
                if vn < 0 then V:Sub(push * (vn * 1.4)) end -- (a soft bounce)
            end
        end
        -- a little spin that winds down (a swat sets it going)
        self.toySpinV = (self.toySpinV or 0) * math.max(0, 1 - 1.5 * dt)
        self.toySpin = ((self.toySpin or 0) + self.toySpinV * dt) % 360
    end

    function ENT:Draw(flags)
        if not HasCB(self, ToyBones) then self.toyCB = self:AddCallback("BuildBonePositions", ToyBones) end
        self:ToyStep()
        self:InvalidateBoneCache()
        self:DrawModel(flags)
    end
else
    function ENT:SpawnFunction(ply, tr, class)
        if not tr.Hit then return end
		if ply:GetCount(class) >= 3 then ULib.tsayError(ply, "You have reached the allowed limit of doudou_scratcher.") return end
        local e = ents.Create(class)
        e:SetPos(tr.HitPos + tr.HitNormal * 2)
        e:SetAngles(Angle(0, ply:EyeAngles().y + 180, 0))
        e:Spawn()
        e:Activate()
		ply:AddCount(class, e)
        return e
    end

    function ENT:Initialize()
        self:SetModel(MODEL)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:SetMass(25)
            phys:Wake()
        end
        self:SetPercher(NULL)
        DoudouPet.Scratchers[self] = true
    end

    -- removed (undo, cleanup, remover tool): a cat on top drops to the floor, the spots are free again
    function ENT:OnRemove()
        DoudouPet.Scratchers[self] = nil
        local cat = self:GetPercher()
        if IsValid(cat) and cat.perchPost == self and DoudouPet.Post then DoudouPet.Post.Drop(cat) end
    end

    -- dupes / saves copy the Lua table: never the cats using it (they'd point at the original)
    function ENT:OnEntityCopyTableFinish(data)
        data.dpSides = nil
        data.dpBatter = nil
    end

    function ENT:PostEntityPaste(ply)
		if ply:GetCount("doudou_scratcher") >= 3 then ULib.tsayError(ply, "You have reached the allowed limit of doudou_scratcher.") self:Remove() return end
        self.dpSides = nil
        self.dpBatter = nil
        self:SetPercher(NULL)
		ply:AddCount("doudou_scratcher", self)
    end
end

-- C menu (hold C, right click the post): tell your cat to scratch it / bat the pom-pom / hop up (or down)
properties.Add("doudou_scratcher", {
    MenuLabel = "Doudou",
    Order = 41,
    MenuIcon = "icon16/heart.png",

    Filter = function(self, ent, ply)
        if not IsValid(ent) or ent:GetClass() ~= "doudou_scratcher" or not IsValid(ply) then return false end
        for _, cat in ipairs(ents.FindByClass("doudou_pet")) do
            if cat.GetOwnerPlayer and cat:GetOwnerPlayer() == ply then return true end
        end
        return false
    end,

    MenuOpen = function(self, option, ent, tr)
        local sub = option:AddSubMenu()
        local me = LocalPlayer()
        local mine
        for _, cat in ipairs(ents.FindByClass("doudou_pet")) do
            if cat.GetOwnerPlayer and cat:GetOwnerPlayer() == me then mine = cat break end
        end
        local function add(label, icon, cmd)
            local o = sub:AddOption(label, function() self:SendCmd(ent, cmd) end)
            o:SetImage(icon)
        end
        add("scratch it", "icon16/cut.png", "scratch")
        add("play with the pom-pom", "icon16/sport_soccer.png", "pompom")
        if IsValid(mine) and mine:GetNW2Entity("DPPerch") == ent then
            add("hop down", "icon16/arrow_down.png", "down")
        else
            add("hop up on top", "icon16/arrow_up.png", "perch")
        end
    end,

    Action = function(self, ent) end, -- the submenu does the work

    SendCmd = function(self, ent, cmd)
        self:MsgStart()
        net.WriteEntity(ent)
        net.WriteString(cmd)
        self:MsgEnd()
    end,

    Receive = function(self, length, ply)
        local ent = net.ReadEntity()
        local cmd = net.ReadString()
        if not properties.CanBeTargeted(ent, ply) or not self:Filter(ent, ply) then return end
        if cmd ~= "scratch" and cmd ~= "pompom" and cmd ~= "perch" and cmd ~= "down" then return end
        DoudouPet.RunCommand(ply, cmd, tostring(ent:EntIndex()))
    end,
})

