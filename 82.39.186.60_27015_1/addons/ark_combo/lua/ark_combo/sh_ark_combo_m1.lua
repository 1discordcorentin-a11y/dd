-- oink.industries
-- lua source: addons/ark_combo/lua/ark_combo/sh_ark_combo_m1.lua
-- Banc M1 local : 4 attaques + petit finisher, avec réactions à l'impact.
-- Durées natives lues dans anim_extension_cancer.mdl (30 fps).
local C = ARK_COMBO
local combo = {clips = {}, events = {}, practice = true, range = 85, hull = 12}
local cursor = 0
local function Attack(suffix, raw, rate, cin, cout, cancel, hit, reaction, final)
    local dur = raw * (cout - cin) / rate
    local clip = {seq = "arkaia_m_sd_attack_2edgesword_cmb_" .. suffix,
        layer = 1, start = cursor, dur = dur, rate = rate,
        cycleIn = cin, cycleOut = cout, cancelAt = cancel,
        blendIn = final and 0.10 or 0.085, blendCurve = "smooth",
        knockback = final and 22 or 4, kbDuration = final and 0.22 or 0.12,
        kbSpeed = final and 145 or 55,
        lunge = final and 12 or 8, lungeDuration = final and 0.18 or 0.14,
        contactPause = final and 0.065 or 0.035,
        blendOut = final and 0.22 or 0.16,
        phaseCurve = final and {{0,0},{0.26,0.14},{0.43,0.43},{0.60,0.74},{1,1}} or nil,
        swingAt = dur * 0.18,
        swingSound = "slayn/arkaia/arkaia_kenjutsu_autoattacks/sword_autoattack_0" .. (final and 4 or math.min(#combo.clips + 1, 4)) .. ".wav",
        impactSound = "slayn/arkaia/arkaia_kenjutsu_autoattacks/sword_autoattack_0" .. (final and 4 or math.min(#combo.clips + 1, 4)) .. "_hit.wav",
        finisher = final or false, hitAt = dur * hit, reaction = reaction}
    combo.clips[#combo.clips + 1] = clip
    combo.events[#combo.events + 1] = {kind = "hit", clip = #combo.clips,
        t = cursor + clip.hitAt, atFrac = hit, reaction = reaction}
    combo.duration = cursor + dur
    cursor = cursor + dur * cancel
end

-- Timings de départ pour le test visuel, pas des impacts de production validés.
-- Les coups intermédiaires gagnent en cadence ; on conserve davantage du
-- suivi de lame avant de fondre, plutôt que de couper toujours au même cycle.
Attack("01", 40/30, 1.50, 0.10, 0.92, 0.72, 0.40, "m1_recu_gauche")
Attack("02", 21/30, 1.20, 0.06, 0.98, 0.78, 0.40, "m1_recu_droite")
Attack("03", 40/30, 1.65, 0.12, 0.93, 0.73, 0.40, "m1_recu_gauche")
Attack("04", 40/30, 1.80, 0.10, 0.95, 0.72, 0.40, "m1_recu_droite")
Attack("06", 40/30, 1.50, 0.08, 0.98, 1.00, 0.43, "m1_recu_finisher", true)
ARK_COMBOS.m1_complet_test = combo

local function Reaction(name, sequence, raw, rate, cout)
    local dur = raw * cout / rate
    ARK_COMBOS[name] = {duration = dur, reaction = true, clips = {
        {seq = sequence, layer = 1, start = 0, dur = dur,
         cycleIn = 0, cycleOut = cout, cancelAt = 1,
         blendIn = 0.065, blendCurve = "smooth"}}, events = {}}
end
Reaction("m1_recu_gauche", "arkaia_m_beaten_left", 28/30, 1.6, 0.82)
Reaction("m1_recu_droite", "arkaia_m_beaten_right", 27/30, 1.6, 0.82)
Reaction("m1_recu_finisher", "arkaia_m_beaten_upfront_head", 33/30, 1.4, 0.98)

-- Arme dédiée : IN_ATTACK est lu par ArkCombo_Input. Pas de projectile ni de
-- dégâts de l'arme active qui se superposent aux animations du banc.
local W = {Base = "weapon_base", PrintName = "Arkaia — Test M1",
    Spawnable = false, ViewModel = "models/weapons/c_arms.mdl", WorldModel = "", DrawAmmo = false,
    DrawCrosshair = true, UseHands = false,
    Primary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"},
    Secondary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}}
function W:Initialize() self:SetHoldType("melee2") end
function W:PrimaryAttack() self:SetNextPrimaryFire(CurTime() + 0.1) end
function W:SecondaryAttack() end
function W:PreDrawViewModel() return true end
function W:DrawWorldModel() end
function W:DrawWorldModelTranslucent() end
function W:Holster()
    if SERVER and IsValid(self:GetOwner()) then
        C.Cancel(self:GetOwner())
        self:GetOwner().ArkComboName = nil
    end
    return true
end
weapons.Register(W, "weapon_ark_combo_test")

local E = {Type = "anim", Base = "base_anim", PrintName = "Mannequin M1",
    Spawnable = false, RenderGroup = RENDERGROUP_OPAQUE, ArkComboDummy = true}
function E:Alive() return true end
if SERVER then
    function E:Initialize()
        if not self:GetModel() or self:GetModel() == "" then self:SetModel("models/player/alyx.mdl") end
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(Vector(-16,-16,0), Vector(16,16,72))
        self:SetHealth(100000)
        self:SetPlaybackRate(0)
    end
    function E:OnTakeDamage() return 0 end -- cible d'animation, pas un ennemi
    function E:OnRemove() C.Stop(self) end
else
    function E:Draw()
        local st = self.ArkCombo
        if st and CurTime() >= st.expires then C.Stop(self) end
        local clip, started, current = C.Pose(self)
        local seq = self:LookupSequence(clip and clip.seq or "idle_all_01")
        if seq and seq >= 0 then
            if self:GetSequence() ~= seq then self:ResetSequence(seq) end
            self:SetPlaybackRate(0)
            self:SetCycle(clip and C.Cycle(clip, CurTime() - started) or 0)
            if clip then C.UpdateBlend(self, clip, started, current) end
            self:InvalidateBoneCache()
        end
        self:DrawModel()
    end
    function E:OnRemove() C.DetachBlend(self) end
end
scripted_ents.Register(E, "ent_ark_combo_dummy")


