-- oink.industries
-- lua source: lua/entities/doudou_pet/cl_init.lua
include("shared.lua")

DoudouPet = DoudouPet or {}
local DP = DoudouPet

ENT.RenderGroup = RENDERGROUP_BOTH

local HEART = Material("doudou_pet/heart")
-- little pictures in her bubbles (the HUD's own icons)
local BUBBLE_ICONS = {
    heart = Material("doudou_pet/hud_heart.png", "smooth mips"),
    bowl = Material("doudou_pet/hud_bowl.png", "smooth mips"),
}
local DUST = Material("particle/particle_smokegrenade")
local HEART_LIFE = 1.6

surface.CreateFont("DoudouPetHint", { font = "Trebuchet24", size = 22, weight = 700, antialias = true })
surface.CreateFont("DoudouPetHintSmall", { font = "Trebuchet24", size = 16, weight = 600, antialias = true })
surface.CreateFont("DoudouPet3D", { font = "Trebuchet24", size = 48, weight = 800, antialias = true })
surface.CreateFont("DoudouPet3DSmall", { font = "Trebuchet24", size = 30, weight = 700, antialias = true })
surface.CreateFont("DoudouPetBubble", { font = "Trebuchet24", size = 56, weight = 900, antialias = true })
surface.CreateFont("DoudouPetZ", { font = "Trebuchet24", size = 64, weight = 900, antialias = true })

-- sequences where her head is animated (don't turn it to look at things).
-- belly isn't here: on her back she watches her owner upside down (the look works in the head's own frame)
local HEAD_BUSY = { sleep = true, eat = true, groom = true, scratch = true, pet = true,
    stretch = true, rollover = true, wave = true, swat = true, pounce = true, loaf = false,
    -- the scratching post: reared up her head aims in the anim itself (at the rope / the pom-pom)
    scratch_in = true, scratchpost = true, scratch_out = true, batup = true, batupl = true, pleased = true }
local LOOK_YAW, LOOK_PITCH_UP, LOOK_PITCH_DOWN = 75, -40, 35

function ENT:Initialize()
    self.hearts = {}
    self.zs = {}
    self.lookYaw, self.lookPitch, self.lookW = 0, 0, 0
    self.nextBlink = CurTime() + math.Rand(2, 5)
    self.blinkUntil = 0
    self.puff = 1
    self.skinNow = 0
end

function ENT:OnRemove()
	if self.DPHeld and IsValid(self.DPHeld.mdl) then self.DPHeld.mdl:Remove() end
	if self.DPPostSt and IsValid(self.DPPostSt.mdl) then self.DPPostSt.mdl:Remove() end
	if self.DPFibreEm then self.DPFibreEm:Finish() self.DPFibreEm = nil end

	local st = self.DPCarSt
	if st then
		for _, m in ipairs({ st.jm, st.sm, st.mdl }) do
			if IsValid(m) then m:Remove() end
		end
	end
	
	if self.emitter then self.emitter:Finish() self.emitter = nil end
	if IsValid(self.rideModel) then self.rideModel:Remove() end
end

local function ActOf(self) return self.GetAct and self:GetAct() or 0 end

-- ============================================================
-- Head look: her owner, or the laser dot / toy / enemy she's watching
-- ============================================================
function ENT:LookTarget()
    local look = self:GetLookEnt()
    if IsValid(look) then
        if look:IsWeapon() then
            local owner = look:GetOwner()
            if IsValid(owner) and owner:IsPlayer() then
                local tr = util.TraceLine({ start = owner:GetShootPos(), endpos = owner:GetShootPos() + owner:GetAimVector() * 4000, filter = owner, mask = MASK_SHOT })
                if tr.Hit then return tr.HitPos end
            end
            return nil
        end
        -- (a thing with its own spot to watch: the scratching post's swinging pom-pom)
        if look.DoudouLookPos then
            local p = look:DoudouLookPos(self)
            if p then return p end
        end
        return look:WorldSpaceCenter()
    end
    local owner = self:GetOwnerPlayer()
    if IsValid(owner) then return owner:EyePos() end
end

-- The turn (yaw/pitch, put on the head bone in its own frame: checked in-game, the change is local to the bone)
-- is measured in her body's frame ROLLED the way the animation rolls her head. Upright that roll is ~0, so it's
-- the same math as always. On her back the head is upside down: the old plain body frame made every turn go
-- the wrong way there. The anim's own head nods/tilts stay on top, like before.
function ENT:LookAtStuff()
    local bone = self:LookupBone("head")
    if not bone then return end
    local seq = self:GetSequenceName(self:GetSequence()) or ""
    local want = HEAD_BUSY[seq] and 0 or 1
    local act = ActOf(self)
    if act == DP.ACT.SLEEP or act == DP.ACT.EAT then want = 0 end

    local ft = FrameTime()
    self.lookW = Lerp(math.min(1, ft * 4), self.lookW or 0, want)
    if want == 0 and self.lookW < 0.002 then
        -- look fully faded out: the animation has the head, skip the extra bone setup
        self.lookW, self.lookYaw, self.lookPitch, self.lookRoll = 0, 0, 0, nil
        if not self.lookOff then
            self.lookOff = true
            self:ManipulateBoneAngles(bone, angle_zero)
        end
        return
    end
    self.lookOff = false

    -- the head as the animation has it this frame (our turn from last frame taken out)
    self:ManipulateBoneAngles(bone, angle_zero)
    self:InvalidateBoneCache()
    self:SetupBones()
    local m = self:GetBoneMatrix(bone)
    if not m then return end
    local headPos = m:GetTranslation()
    -- its roll around her body's forward axis (0 = upright, ~180 = upside down)
    local up = self:WorldToLocal(headPos + m:GetUp()) - self:WorldToLocal(headPos)
    local roll = self.lookRoll or 0
    if up.y * up.y + up.z * up.z > 0.05 then roll = math.deg(math.atan2(-up.y, up.z)) end

    -- she just flipped over (onto her back or back up): keep her face pointing where it was, turn on from there
    if self.lookRoll and math.abs(math.AngleDifference(roll, self.lookRoll)) > 30 then
        local d = math.rad(roll - self.lookRoll)
        local c, s = math.cos(d), math.sin(d)
        local v = Angle(self.lookPitch or 0, self.lookYaw or 0, 0):Forward()
        local vy, vz = v.y * c + v.z * s, -v.y * s + v.z * c
        self.lookYaw = math.Clamp(math.deg(math.atan2(vy, v.x)), -LOOK_YAW, LOOK_YAW)
        self.lookPitch = math.Clamp(-math.deg(math.atan2(vz, math.sqrt(v.x * v.x + vy * vy))), LOOK_PITCH_UP, LOOK_PITCH_DOWN)
    end
    self.lookRoll = roll

    local yaw, pitch = 0, 0
    local target = want > 0 and self:LookTarget()
    if target and target:DistToSqr(headPos) < 1500 * 1500 then
        local d = self:WorldToLocal(target) - self:WorldToLocal(headPos) -- in her body's frame
        local c, s = math.cos(math.rad(roll)), math.sin(math.rad(roll))
        local lx, ly, lz = d.x, d.y * c + d.z * s, -d.y * s + d.z * c   -- ...rolled like her head
        yaw = math.Clamp(math.deg(math.atan2(ly, lx)), -LOOK_YAW, LOOK_YAW)
        pitch = math.Clamp(-math.deg(math.atan2(lz, math.sqrt(lx * lx + ly * ly))), LOOK_PITCH_UP, LOOK_PITCH_DOWN)
    end
    local k = math.min(1, ft * 6)
    self.lookYaw = Lerp(k, self.lookYaw or 0, yaw)
    self.lookPitch = Lerp(k, self.lookPitch or 0, pitch)
    self:ManipulateBoneAngles(bone, Angle(self.lookPitch * self.lookW, self.lookYaw * self.lookW, 0))
    self:InvalidateBoneCache() -- DrawModel sets the bones up again, with the turn
end

-- ============================================================
-- Eyes (skin 1 = closed): sleeping, blinking, happy squint when petted
-- ============================================================
function ENT:UpdateEyes()
    local now = CurTime()
    local seq = self:GetSequenceName(self:GetSequence()) or ""
    if now > self.nextBlink then
        self.blinkUntil = now + 0.13
        self.nextBlink = now + math.Rand(2.2, 6)
        if math.random() < 0.2 then self.nextBlink = now + 0.3 end -- double blink
    end
    local act = ActOf(self)
    local closed = act == DP.ACT.SLEEP or seq == "sleep" or seq == "pet" or seq == "knead" or seq == "pleased"
        or now < self.blinkUntil or (act == DP.ACT.EAT and math.sin(now * 2.1) > 0.3)
    -- (skin = her coat * 2 + eyes closed: sh_config DP.CoatSkin; another addon's coat: its materials on her own
    -- skin family, cl_looks DP.SetCoatSkin)
    DP.SetCoatSkin(self, DP.CoatOf(self), closed)
end

-- someone has her in their arms: the real cat hides (like hat mode), cl_carry.lua draws her in their arms
function ENT:IsHeld()
    if not (self.GetCarrier and IsValid(self:GetCarrier())) then return false end
    -- (picked up: she's still the real cat on the floor until she leaves it, the copy takes over right there)
    return CurTime() >= self:GetLiftT()
end

-- ============================================================
-- Puffed up tail when she's angry
-- ============================================================
function ENT:UpdatePuff()
    local act = ActOf(self)
    local want = (act == DP.ACT.HISS or act == DP.ACT.GUARD) and 1.8 or 1
    local p = Lerp(math.min(1, FrameTime() * 5), self.puff or 1, want)
    if math.abs(p - (self.puffSet or 1)) > 0.01 then
        self.puffSet = p
        local v = Vector(p, p, p)
        for _, bn in ipairs({ "tail1", "tail2", "tail3" }) do
            local b = self:LookupBone(bn)
            if b then self:ManipulateBoneScale(b, v) end
        end
    end
    self.puff = p
end

-- hurt (low hp): she favours her front right paw when she walks (lifted a bit, curled) and keeps her ears a bit back
local LIMP_BONES = { "leg_fr", "foot_fr", "ear_l", "ear_r" }
function ENT:UpdateHurt()
    local hurt = self.GetHP and self:GetHP() > 0 and self:GetHP() < (DP.HURT_HP or 35)
    local ft = FrameTime()
    self.hurtW = Lerp(math.min(1, ft * 3), self.hurtW or 0, hurt and 1 or 0)
    local seq = self:GetSequenceName(self:GetSequence()) or ""
    local moving = (seq == "walk" or seq == "run") and 1 or 0
    self.limpW = Lerp(math.min(1, ft * 6), self.limpW or 0, moving)
    local w = self.hurtW
    if w < 0.002 then
        if not self.hurtOff then
            self.hurtOff = true
            for _, n in ipairs(LIMP_BONES) do
                local b = self:LookupBone(n)
                if b then self:ManipulateBoneAngles(b, angle_zero) end
            end
        end
        return
    end
    self.hurtOff = false
    local lw = w * self.limpW
    local b
    -- (lying on a scratching post: cl_scratcher's LieLegs owns her leg angles, this would undo its fix)
    if not self.DPLieOn then
        b = self:LookupBone("leg_fr")
        if b then self:ManipulateBoneAngles(b, Angle(-14 * lw, 0, 0)) end
        b = self:LookupBone("foot_fr")
        if b then self:ManipulateBoneAngles(b, Angle(38 * lw, 0, 0)) end
    end
    b = self:LookupBone("ear_l")
    if b then self:ManipulateBoneAngles(b, Angle(0, 0, -14 * w)) end
    b = self:LookupBone("ear_r")
    if b then self:ManipulateBoneAngles(b, Angle(0, 0, 14 * w)) end
    self:InvalidateBoneCache()
end

-- dust puffs from her paws during zoomies / laser chases (client only, no network)
function ENT:UpdateDust()
    local act = ActOf(self)
    local pos, dt = self:GetPos(), FrameTime()
    local vel = (self.lastDustPos and dt > 0) and (pos - self.lastDustPos) / dt or Vector()
    self.lastDustPos = pos
    if act ~= DP.ACT.ZOOM and act ~= DP.ACT.CHASE then return end
    if vel:Length2D() < 230 or math.abs(vel.z) > 60 then return end
    local now = CurTime()
    if now < (self.nextDust or 0) then return end
    self.nextDust = now + 0.07
    if EyePos():DistToSqr(self:GetPos()) > 1500 * 1500 then return end
    self.emitter = self.emitter or ParticleEmitter(self:GetPos(), false)
    if not self.emitter then return end
    local p = self.emitter:Add(DUST, self:GetPos() + VectorRand() * 4 + Vector(0, 0, 2))
    if p then
        p:SetVelocity(-vel * 0.12 + VectorRand() * 12 + Vector(0, 0, 14))
        p:SetDieTime(0.6)
        p:SetStartAlpha(70)
        p:SetEndAlpha(0)
        p:SetStartSize(3)
        p:SetEndSize(9)
        p:SetColor(200, 190, 175)
        p:SetAirResistance(60)
    end
end

-- ============================================================
-- Floating hearts when petted
-- ============================================================
net.Receive("doudou_pet_hearts", function()
    local cat = net.ReadEntity()
    if not IsValid(cat) then return end
    cat.hearts = cat.hearts or {}
    -- a few hearts, spread side by side (as the viewer sees them) and one after another, so each reads as a heart.
    -- pets come in fast (scritches): a burst right after another one only adds a single heart, and at most 7 fly
    local now = CurTime()
    local n = (now - (cat.lastHeartBurst or 0) < 0.8) and 1 or 3
    cat.lastHeartBurst = now
    if #cat.hearts + n > 7 then return end
    cat.heartSide = cat.heartSide or 0
    -- 3 columns (left, middle, right for the viewer). A column only takes a new heart once its last one has risen
    -- more than a heart's height (0.5 s at 16 u/s = 8 u, hearts are 4-6 u), so two hearts never sit on each other
    cat.heartColFree = cat.heartColFree or { 0, 0, 0 }
    for i = 1, n do
        cat.heartSide = (cat.heartSide % 3) + 1
        local col = cat.heartSide
        local t0 = math.max(now + (i - 1) * 0.22, cat.heartColFree[col])
        if t0 - now > 1.2 then break end    -- (that column is busy for a while: skip, don't queue up a pile)
        cat.heartColFree[col] = t0 + 0.5
        table.insert(cat.hearts, {
            t0 = t0,
            side = (col - 2) * 8,   -- along the viewer's right: wider than a heart + its sway, so they never touch
            wob = math.Rand(0, 6.28),
            size = math.Rand(4, 6),
        })
    end
end)

function ENT:HeadTop()
    local att = self:LookupAttachment("hearts")
    if att and att > 0 then
        local a = self:GetAttachment(att)
        if a then return a.Pos end
    end
    return self:GetPos() + Vector(0, 0, 24)
end

function ENT:DrawHearts(base, scale)
    local hearts = self.hearts
    if not hearts or #hearts == 0 then return end
    scale = scale or 1
    render.SetMaterial(HEART)
    local right = EyeAngles():Right()
    for i = #hearts, 1, -1 do
        local h = hearts[i]
        local age = CurTime() - h.t0
        if age > HEART_LIFE then
            table.remove(hearts, i)
        elseif age >= 0 then
            local f = age / HEART_LIFE
            -- side by side for the viewer, a small sway, rising
            local sway = math.sin(age * 4 + h.wob) * 0.8
            local pos = base + (right * ((h.side or 0) + sway) + Vector(0, 0, 4 + age * 16)) * scale
            local alpha = 255 * (1 - f * f)
            render.DrawSprite(pos, h.size * scale, h.size * scale, Color(255, 100, 140, alpha))
        end
    end
end

-- ============================================================
-- 3D text helpers (name tag, speech bubbles, zzz)
-- ============================================================
local function Billboard(pos)
    local ang = EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)
    return Angle(0, ang.y, 90)
end

function ENT:DrawZzz(base)
    local sleeping = ActOf(self) == DP.ACT.SLEEP
    local now = CurTime()
    if sleeping and now > (self.nextZ or 0) then
        self.nextZ = now + 1.1
        table.insert(self.zs, { t0 = now, x = math.Rand(-1, 1) })
    end
    if #self.zs == 0 then return end
    local ang = Billboard(base)
    for i = #self.zs, 1, -1 do
        local z = self.zs[i]
        local age = now - z.t0
        if age > 2.6 then
            table.remove(self.zs, i)
        else
            local f = age / 2.6
            local pos = base + Vector(0, 0, 3 + age * 5) + EyeAngles():Right() * (z.x + math.sin(age * 2.5) * 2 + age * 2)
            local a = 255 * math.min(1, age * 3) * (1 - f)
            cam.Start3D2D(pos, ang, 0.035 + f * 0.05)
                draw.SimpleTextOutlined("z", "DoudouPetZ", 0, 0, Color(210, 225, 255, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, Color(40, 50, 90, a * 0.8))
            cam.End3D2D()
        end
    end
end

function ENT:DrawBubble(base, size)
    if DP.cl and not DP.cl.emotes:GetBool() then return end
    local e = self:GetEmote()
    if not e or e == 0 then return end
    local age = CurTime() - self:GetEmoteAt()
    if age < 0 or age > 2.4 then return end
    local text = DP.EmoteText[e]
    if not text then return end
    local icon = DP.EmoteIcon and BUBBLE_ICONS[DP.EmoteIcon[e] or ""]
    size = size or 1
    local pop = math.min(1, age * 7)
    local a = 255 * math.min(1, (2.4 - age) * 3)
    local pos = base + Vector(0, 0, (9 + math.sin(age * 5) * 0.4) * size)
    local scale = 0.05 * (0.6 + 0.4 * pop) * size
    cam.Start3D2D(pos, Billboard(pos), scale)
        surface.SetFont("DoudouPetBubble")
        local tw, th = surface.GetTextSize(text ~= "" and text or "!")
        if text == "" then tw = 0 end
        local iw = icon and 46 or 0
        local gap = (icon and text ~= "") and 4 or 0
        local w = math.max(tw + iw + gap + 36, 70)
        local h = th + 12
        local col = Color(255, 255, 255, a)
        if e == DP.EMOTE.ANGRY then col = Color(255, 225, 225, a) elseif e == DP.EMOTE.LOVE then col = Color(255, 232, 240, a) end
        draw.RoundedBox(22, -w / 2, -h / 2, w, h, Color(40, 30, 35, a * 0.55))
        draw.RoundedBox(20, -w / 2 + 3, -h / 2 + 3, w - 6, h - 6, col)
        -- little tail of the bubble
        surface.SetDrawColor(col.r, col.g, col.b, a)
        draw.NoTexture()
        surface.DrawPoly({ { x = -10, y = h / 2 - 4 }, { x = 10, y = h / 2 - 4 }, { x = -2, y = h / 2 + 14 } })
        local tc = Color(90, 60, 70, a)
        if e == DP.EMOTE.ANGRY then tc = Color(210, 40, 40, a)
        elseif e == DP.EMOTE.LOVE then tc = Color(235, 70, 120, a)
        elseif e == DP.EMOTE.ALERT or e == DP.EMOTE.ZOOM or e == DP.EMOTE.DOWN then tc = Color(230, 120, 20, a) end
        -- picture first, then the sign, centred together
        local x = -(iw + gap + tw) / 2
        if icon then
            surface.SetDrawColor(255, 255, 255, a)
            surface.SetMaterial(icon)
            surface.DrawTexturedRect(x, -iw / 2, iw, iw)
            x = x + iw + gap
        end
        if text ~= "" then
            draw.SimpleText(text, "DoudouPetBubble", x, 0, tc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    cam.End3D2D()
end

function ENT:DrawNameTag(base)
    if DP.cl and not DP.cl.tags:GetBool() then return end
    local dist = EyePos():Distance(base)
    if dist > 450 then return end
    local a = 255 * math.Clamp((450 - dist) / 120, 0, 1)
    local owner = self:GetOwnerPlayer()
    local name = DP.PetName(self)
    local pos = base + Vector(0, 0, 4)
    cam.Start3D2D(pos, Billboard(pos), 0.045)
        draw.SimpleTextOutlined(name, "DoudouPet3D", 0, 0, Color(255, 205, 225, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 3, Color(60, 25, 40, a * 0.85))
        if IsValid(owner) and owner ~= LocalPlayer() then
            draw.SimpleTextOutlined(string.lower(owner:Nick()) .. "'s cat", "DoudouPet3DSmall", 0, 2, Color(235, 235, 235, a * 0.9), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2, Color(0, 0, 0, a * 0.7))
        end
    cam.End3D2D()
end

-- ============================================================
-- Drawing
-- ============================================================
function ENT:Draw(flags)
    -- hat mode: the real cat hides, a copy sits on her owner's head (PostPlayerDraw below).
    -- carried: same, the copy is in the carrier's arms (cl_carry.lua)
    -- in the car: a copy sits in her seat (cl_car.lua)
    -- jumping up onto / down off a scratching post: a copy draws the jump (cl_scratcher.lua)
    local hidden = (self.GetRiding and self:GetRiding()) or self:IsHeld() or (DP.CarCopyShown and DP.CarCopyShown(self))
        or (DP.PerchCopyShown and DP.PerchCopyShown(self))
    if hidden ~= self.wasHidden then
        self.wasHidden = hidden
        self:DrawShadow(not hidden)
        DP.RiderRescan = true -- (hat mode starting: the head copy shows this frame, not at the next 0.5 s scan)
    end
    if hidden then return end
    self.DPLastDrawPos, self.DPLastDrawAng = self:GetPos(), self:GetAngles() -- (where the hop into a car starts)
    -- (her bones change ONCE a frame: she's drawn several times a frame (water reflection, shadow, the main view, the
    -- C menu hover outline's redraw). Moving the head look on every one of those made the hover outline's redraw of
    -- her head land a hair off her drawn head = white z-fight blotches over her face + hat)
    local fn = FrameNumber()
    if self.DPPoseFrame ~= fn then
        self.DPPoseFrame = fn
        self:LookAtStuff()
        self:UpdatePuff()
        self:UpdateHurt()
        self:UpdateDust()
    end
    self:UpdateEyes()
    self:DrawModel(flags)
    -- her hat, on the head bone as drawn this frame
    local hat = DP.HatOf(self)
    if hat > 1 and DP.DrawHat and DP.ColourPass(flags) then DP.DrawHat(self, hat) end
end

function ENT:DrawTranslucent(flags)
    if (self.GetRiding and self:GetRiding()) or self:IsHeld() or (DP.CarCopyShown and DP.CarCopyShown(self))
        or (DP.PerchCopyShown and DP.PerchCopyShown(self)) then return end
    local base = self:HeadTop()
    self:DrawHearts(base)
    self:DrawZzz(base)
    local showTag = ActOf(self) ~= DP.ACT.SLEEP
    local e = self:GetEmote()
    local bubbleUp = e and e ~= 0 and (CurTime() - self:GetEmoteAt()) < 2.4
    if showTag and not bubbleUp then self:DrawNameTag(base) end
    self:DrawBubble(base)
end

-- ============================================================
-- Hat mode: she sits on her owner's head. The real (hidden) cat tags along, we draw a copy on the head.
-- How high (2026-10-07): she rests ON the head. Her own underside (her loaf at hat mode size: per 1 u column the lowest
-- point) against the top of the head under her (per column the highest point): where it pokes up most = her height,
-- then sunk RIDE_SINK into the hair / fur. Compiled models: their own mesh (the head bone + every bone under it: hair,
-- caps, helmets; reference pose = Z up, facing -Y; the bodygroups they wear), once per model. The Doudou playermodel
-- (smug_cat) hides that head and draws its own cat head + hat in Lua: from that geometry, its ears left out (it folds
-- them flat while she's on it, see SmugLift)
-- ============================================================
local riders, nextRiderScan = {}, 0
local RIDE_SCALE = 0.78
local RIDE_BACK = 3.0   -- (her middle this far behind the head bone, along where her owner looks)
local RIDE_SINK = 0.3   -- (into the hair / fur a hair: her breathing moves her belly +-0.35 round this)
local CELL = 1
local mfloor = math.floor
local function Key(x, y) return (mfloor(x / CELL) + 2048) * 4096 + mfloor(y / CELL) + 2048 end
local function AddMax(f, x, y, z)
    local k = Key(x, y)
    local o = f[k]
    if not o or z > o then f[k] = z end
end

local function BodyValue(ent)
    local body, base = 0, 1
    for _, bg in ipairs(ent:GetBodyGroups() or {}) do
        local n = bg.num or 1
        if n > 1 then body = body + ent:GetBodygroup(bg.id) * base base = base * n end
    end
    return body
end

-- her underside: per column (her frame: x ahead, y left, her origin 0) the lowest point of her loaf at RIDE_SCALE, the
-- middle of her breathing (its two ends averaged). Once per model of her
local bellyFields = {}
local function BellyField(mdlName)
    local f = bellyFields[mdlName]
    if f ~= nil then return f or nil end
    bellyFields[mdlName] = false
    local ok, meshes, binds = pcall(util.GetModelMeshes, mdlName, 0, 0)
    if not ok or type(meshes) ~= "table" or type(binds) ~= "table" then return nil end
    local cm = ClientsideModel(mdlName, RENDERGROUP_OPAQUE)
    if not IsValid(cm) then return nil end
    cm:SetNoDraw(true)
    cm:SetPos(vector_origin)
    cm:SetAngles(angle_zero)
    local seq = cm:LookupSequence("loaf")
    if seq and seq >= 0 then cm:ResetSequence(seq) end
    local sums, cnt = {}, {}
    for _, cyc in ipairs({ 0.25, 0.75 }) do
        cm:SetCycle(cyc)
        cm:InvalidateBoneCache()
        cm:SetupBones()
        local mats, low = {}, {}
        for _, m in ipairs(meshes) do
            for _, v in ipairs(m.verticies or {}) do
                local wp, ws = Vector(0, 0, 0), 0
                for _, w in ipairs(v.weights or {}) do
                    local bm = mats[w.bone]
                    if bm == nil then bm = cm:GetBoneMatrix(w.bone) or false mats[w.bone] = bm end
                    local bb = binds[w.bone]
                    if bm and bb and bb.matrix then wp = wp + (bm * bb.matrix * v.pos) * w.weight ws = ws + w.weight end
                end
                if ws > 0 then
                    local x, y, z = wp.x * RIDE_SCALE / ws, wp.y * RIDE_SCALE / ws, wp.z * RIDE_SCALE / ws
                    local k = Key(x, y)
                    if not low[k] or z < low[k] then low[k] = z end
                end
            end
        end
        for k, z in pairs(low) do sums[k] = (sums[k] or 0) + z cnt[k] = (cnt[k] or 0) + 1 end
    end
    cm:Remove()
    f = {}
    for k, z in pairs(sums) do if cnt[k] == 2 then f[k] = z / 2 end end
    if next(f) == nil then return nil end
    bellyFields[mdlName] = f
    return f
end
DP.RideBellyField = BellyField

-- how high her origin goes over the head field's zero (both in her frame): the most the head pokes up into her
local function Contact(headF, mdlName)
    local belly = BellyField(mdlName)
    if not (belly and headF) then return nil end
    local best
    for k, bz in pairs(belly) do
        local hz = headF[k]
        if hz and (not best or hz - bz > best) then best = hz - bz end
    end
    return best
end

-- compiled models: the top of the head under her, over the head bone (cached per model + bodygroups + size)
local meshLifts = {}
local function MeshLift(ply, hb, mdlName)
    local mdl = string.lower(ply:GetModel() or "")
    local body = BodyValue(ply)
    local sc = math.Round(ply:GetModelScale() or 1, 2)
    local key = mdl .. "#" .. body .. "#" .. sc .. "#" .. mdlName
    local v = meshLifts[key]
    if v ~= nil then return v or nil end
    meshLifts[key] = false
    local ok, meshes, binds = pcall(util.GetModelMeshes, mdl, 0, body)
    if not ok or type(meshes) ~= "table" or type(binds) ~= "table" or not (binds[hb] and binds[hb].matrix) then return nil end
    local under = {}
    local function Under(i)
        if under[i] ~= nil then return under[i] end
        local j, n = i, 0
        while j and j >= 0 and n < 256 do
            if j == hb then under[i] = true return true end
            j = binds[j] and binds[j].parent
            n = n + 1
        end
        under[i] = false
        return false
    end
    local pts, sum = {}, Vector(0, 0, 0)
    for _, m in ipairs(meshes) do
        for _, vt in ipairs(m.verticies or {}) do
            local w = 0
            for _, bw in ipairs(vt.weights or {}) do
                if Under(bw.bone) then w = w + bw.weight end
            end
            if w >= 0.5 then
                pts[#pts + 1] = vt.pos
                sum = sum + vt.pos
            end
        end
    end
    if #pts < 8 then return nil end
    -- (the head bone in model space: the bind matrix's inverse, or the matrix itself, whichever sits in the head)
    local mid = sum / #pts
    local a = binds[hb].matrix:GetTranslation()
    local inv = binds[hb].matrix:GetInverseTR()
    local b = inv and inv:GetTranslation() or a
    local bone = (a:DistToSqr(mid) < b:DistToSqr(mid)) and a or b
    local f = {}
    for _, p in ipairs(pts) do
        local d = (p - bone) * sc
        AddMax(f, -d.y + RIDE_BACK, d.x, d.z) -- (ahead = -Y, left = +X)
    end
    local c = Contact(f, mdlName)
    if not c or c < -5 or c > 40 then return nil end
    meshLifts[key] = c - RIDE_SINK
    return meshLifts[key]
end

-- the Doudou playermodel: its Lua head (+ hat) as a field in her frame, zero = its drawn head's middle
local SMUG_FWD = 0.9 -- (its head's middle is this far ahead of the head bone: smug_cat cl_render.lua HEAD_FWD)
local smugLifts = {}
local function SmugField(lists, back)
    local f = {}
    for _, list in ipairs(lists) do
        local o = list.piv
        local ox, oy, oz = o and o[1] or 0, o and o[2] or 0, o and o[3] or 0
        for _, vt in ipairs(list) do
            if istable(vt) and vt[3] then AddMax(f, vt[1] + ox + back + SMUG_FWD, vt[2] + oy, vt[3] + oz) end
        end
    end
    return f
end
DP.RideSmugField = SmugField
-- (its ears are left out: while she's on its head it folds them flat to its sides (smug_cat reads her owner's NW2 bool
-- "DoudouPetOnHead", set in init.lua Think). Upright they stand near the front of its head, under her chest: never
-- lift her onto their tips, she floated in the air)
local function SmugLift(ply, mdlName)
    local SC = SMUGCAT
    if not (SC and SC.State and SC.Geom and SC.Geom.BuildHead) then return nil end
    if string.lower(ply:GetModel() or "") ~= string.lower(SC.MODEL or "models/player/smugcat.mdl") then return nil end
    local st = SC.State(ply)
    if not (st and st.headPos) then return nil end
    -- (its hat, when this client draws it: always on yourself, others only with smugcat_show_accessories)
    local look = SC.LookOf and SC.LookOf(ply)
    local hat = look and look.hat or "none"
    local shown = ply == LocalPlayer() or not (SC.ClientVars and SC.ClientVars.others) or SC.ClientVars.others:GetBool()
    if not (shown and SC.AccGeom and SC.AccGeom[hat]) then hat = "none" end
    local key = hat .. "#" .. mdlName
    local v = smugLifts[key]
    if v == nil then
        smugLifts[key] = false
        local okH, H = pcall(SC.Geom.BuildHead)
        if okH and istable(H) and istable(H.head) then
            local lists = { H.head }
            if hat ~= "none" then
                local okA, geo = pcall(SC.AccGeom[hat])
                if okA and istable(geo) then
                    for _, part in pairs(geo) do if istable(part) and istable(part[1]) then lists[#lists + 1] = part end end
                end
            end
            local c = Contact(SmugField(lists, RIDE_BACK), mdlName)
            if c and c > -5 and c < 40 then smugLifts[key] = c - RIDE_SINK end
        end
        v = smugLifts[key]
    end
    if not v then return nil end
    return st.headPos.z + v
end

-- her origin's height over her owner's head bone in hat mode (world units) + how far behind the head bone she lies
local function RideUp(ply, hz, mdlName)
    mdlName = mdlName or "models/doudou_pet/doudou.mdl"
    local sz = SmugLift(ply, mdlName)
    if sz then return sz - hz, RIDE_BACK end
    local b = ply:LookupBone("ValveBiped.Bip01_Head1")
    local l = b and MeshLift(ply, b, mdlName)
    if l then return l, RIDE_BACK end
    return 6.8, RIDE_BACK -- (the old numbers)
end
function DP.HatModeLift(ply)
    local b = ply:LookupBone("ValveBiped.Bip01_Head1")
    local m = b and ply:GetBoneMatrix(b)
    if not m then return nil end
    return RideUp(ply, m:GetTranslation().z)
end
DP.RideBack, DP.RideScale, DP.RideSink = RIDE_BACK, RIDE_SCALE, RIDE_SINK

hook.Add("PostPlayerDraw", "DoudouPetRide", function(ply)
    local now = CurTime()
    if now > nextRiderScan or DP.RiderRescan then
        DP.RiderRescan = nil
        nextRiderScan = now + 0.5
        riders = {}
        for _, e in ipairs(ents.FindByClass("doudou_pet")) do
            if e.GetRiding and e:GetRiding() then
                local o = e:GetOwnerPlayer()
                if IsValid(o) then riders[o] = e end
            end
        end
    end
    local pet = riders[ply]
    if not IsValid(pet) or not pet:GetRiding() then return end
    local b = ply:LookupBone("ValveBiped.Bip01_Head1")
    local m = b and ply:GetBoneMatrix(b)
    if not m then return end
    -- she keeps herself level (cats balance), facing where her owner looks. only the position follows the head
    local ea = ply:EyeAngles()
    local ang = Angle(math.Clamp(ea.p * 0.15, -8, 8), ea.y, 0)
    local fwd = ang:Forward()
    local mdl = pet.rideModel
    if not IsValid(mdl) then
        mdl = ClientsideModel(pet:GetModel(), RENDERGROUP_OPAQUE)
        if not IsValid(mdl) then return end
        mdl:SetNoDraw(true)
        mdl:SetModelScale(RIDE_SCALE, 0)
        mdl:ResetSequence(mdl:LookupSequence("loaf"))
        pet.rideModel = mdl
    end
    local seq = mdl:LookupSequence("loaf")
    if mdl:GetSequence() ~= seq then mdl:ResetSequence(seq) end
    mdl:SetCycle((now / 2) % 1)
    -- comfy: eyes mostly closed, opens them now and then (in her coat)
    DP.SetCoatSkin(mdl, DP.CoatOf(pet), math.sin(now * 0.45 + pet:EntIndex()) > -0.55)
    local hp = m:GetTranslation()
    local up, back = RideUp(ply, hp.z, pet:GetModel())
    mdl:SetPos(hp + Vector(0, 0, up) - Vector(fwd.x, fwd.y, 0) * back)
    mdl:SetAngles(ang)
    mdl:SetupBones()
    mdl:DrawModel()
    local hat = DP.HatOf(pet)
    if hat > 1 and DP.DrawHat then DP.DrawHat(mdl, hat) end
end)

-- ============================================================
-- "e to pet doudou" hint when looking at her
-- ============================================================
local holdCat, holdT = nil, 0
hook.Add("HUDPaint", "DoudouPetHint", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    local tr = ply:GetEyeTrace()
    local cat = tr.Entity
    if not IsValid(cat) or cat:GetClass() ~= "doudou_pet" then return end
    if tr.HitPos:DistToSqr(ply:EyePos()) > 110 * 110 then return end

    local owner = cat:GetOwnerPlayer()
    local name = DP.PetName(cat)
    local text = "e to pet " .. name
    if IsValid(owner) and owner ~= ply then
        text = "e to pet " .. string.lower(owner:Nick()) .. "'s " .. name
    end
    draw.SimpleTextOutlined(text, "DoudouPetHint", ScrW() / 2, ScrH() / 2 + 40,
        Color(255, 235, 240, 235), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 200))
    -- (arms full = the carry "weapon" in hand; DP.CarriedBy reads DP.Pets, which only the server fills)
    local wep = ply:GetActiveWeapon()
    local full = IsValid(wep) and wep:GetClass() == DP.CARRY_CLASS
    local canPick = DP.CanCarry(ply, cat) and DP.cl.hold_e:GetBool() and not full
    local sub
    if canPick then sub = "hold e = pick her up" end
    if owner == ply then sub = (sub and sub .. "   " or "") .. "!doudou = commands" end
    if sub then
        draw.SimpleTextOutlined(sub, "DoudouPetHintSmall", ScrW() / 2, ScrH() / 2 + 62,
            Color(255, 235, 240, 170), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 160))
    end
    -- holding E on her: a little ring fills up, then she's in your arms
    if canPick and ply:KeyDown(IN_USE) then
        if holdCat ~= cat then holdCat, holdT = cat, CurTime() end
        local k = math.Clamp((CurTime() - holdT) / (DP.HOLD_E_TIME or 0.5), 0, 1)
        local cx, cy, r = ScrW() / 2, ScrH() / 2, 13
        draw.NoTexture()
        surface.SetDrawColor(0, 0, 0, 120)
        for i = 0, 31 do
            local a0, a1 = i / 32 * math.pi * 2, (i + 1) / 32 * math.pi * 2
            local filled = i / 32 < k
            if filled then surface.SetDrawColor(255, 140, 180, 230) else surface.SetDrawColor(0, 0, 0, 110) end
            surface.DrawPoly({
                { x = cx + math.sin(a0) * r, y = cy - math.cos(a0) * r },
                { x = cx + math.sin(a1) * r, y = cy - math.cos(a1) * r },
                { x = cx + math.sin(a1) * (r - 4), y = cy - math.cos(a1) * (r - 4) },
                { x = cx + math.sin(a0) * (r - 4), y = cy - math.cos(a0) * (r - 4) },
            })
        end
    else
        holdCat = nil
    end
end)

