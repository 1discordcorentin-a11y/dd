-- oink.industries
-- lua source: lua/weapons/weapon_doudou_laser.lua
-- Cat Laser (nickeno): the ultimate cat toy.
-- hold left click = red laser dot (every doudou nearby goes crazy for it)
-- right click = throw a yarn ball (your doudou fetches it)
-- R = pspsps (your doudou comes running)
AddCSLuaFile()

DoudouPet = DoudouPet or {}
DoudouPet.Lasers = DoudouPet.Lasers or {}

SWEP.PrintName = "Cat Laser"
SWEP.Author = "nickeno"
SWEP.Category = "Doudou"
SWEP.Purpose = "cat toys: laser pointer + yarn balls"
SWEP.Instructions = "hold left click = laser dot\nright click = throw yarn\nR = pspsps (calls doudou)"
SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.Slot = 5
SWEP.SlotPos = 7
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.ViewModel = "models/weapons/c_grenade.mdl"
SWEP.WorldModel = "models/doudou_pet/laser.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 54

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local POINTER = "models/doudou_pet/laser.mdl"
local RANGE = 4000

-- Think / SecondaryAttack run inside the owner's own command (predicted): a server sound made there skips the
-- owner (the engine expects their client to play it, and we only play these here). Lift that for the sound
local function Emit(ent, snd, level, pitch, vol)
    local pp = GetPredictionPlayer and GetPredictionPlayer() or NULL
    if IsValid(pp) then SuppressHostEvents(NULL) end
    ent:EmitSound(snd, level, pitch, vol)
    if IsValid(pp) then SuppressHostEvents(pp) end
end

function SWEP:SetupDataTables()
    self:NetworkVar("Bool", 0, "On")
    self:NetworkVar("Float", 0, "NextIdle")
end

function SWEP:Initialize()
    self:SetHoldType("pistol")
end

function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_DRAW)
    local vm = self:GetOwner():GetViewModel()
    self:SetNextIdle(CurTime() + (IsValid(vm) and vm:SequenceDuration() or 0.5))
    if CLIENT then self.deployedAt = CurTime() end
    return true
end

function SWEP:Holster()
    self:LaserOff()
    return true
end

function SWEP:OnRemove()
    DoudouPet.Lasers[self] = nil
    if CLIENT and IsValid(self.vmPointer) then self.vmPointer:Remove() end
end

function SWEP:OnDrop()
    self:LaserOff()
end

function SWEP:LaserOff()
    DoudouPet.Lasers[self] = nil
    if SERVER and self:GetOn() then self:SetOn(false) end
end

function SWEP:PrimaryAttack() end -- the laser is handled in Think (hold to keep it on)

-- right click: throw a yarn ball
function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.9)
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    self:SendWeaponAnim(ACT_VM_THROW)
    owner:SetAnimation(PLAYER_ATTACK1)
    self:SetNextIdle(CurTime() + 0.55)
    self.redraw = true
    if SERVER then
        Emit(self, "npc/zombie/claw_miss1.wav", 55, 150, 0.4)
        if DoudouPet.ThrowYarn then DoudouPet.ThrowYarn(owner) end
    end
end

function SWEP:Reload() end -- never called (clip -1), R is read in Think

function SWEP:UpdateDot()
    local owner = self:GetOwner()
    local start = owner:GetShootPos()
    local tr = util.TraceLine({ start = start, endpos = start + owner:GetAimVector() * RANGE, filter = owner, mask = MASK_SHOT })
    if tr.Hit and not tr.HitSky then
        self.dotPos, self.dotNormal, self.dotEnt = tr.HitPos, tr.HitNormal, tr.Entity
    else
        self.dotPos, self.dotNormal, self.dotEnt = nil, nil, nil
    end
end

function SWEP:Think()
    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:IsPlayer() then return end

    if SERVER then
        local on = owner:KeyDown(IN_ATTACK)
        if on ~= self:GetOn() then
            self:SetOn(on)
            Emit(self, "buttons/lightswitch2.wav", 45, on and 135 or 115, 0.4)
        end
        if on then
            self:UpdateDot()
            DoudouPet.Lasers[self] = true
        else
            DoudouPet.Lasers[self] = nil
        end
        -- R = pspsps
        if owner:KeyPressed(IN_RELOAD) and CurTime() > (self.nextPsps or 0) then
            self.nextPsps = CurTime() + 1.5
            Emit(owner, "doudou_pet/pspsps.wav", 70, math.random(96, 106), 0.85)
            if DoudouPet.Pspsps then DoudouPet.Pspsps(owner) end
        end
    end

    -- viewmodel: after a throw bring the hand back up, then idle
    local ni = self:GetNextIdle()
    if ni > 0 and CurTime() > ni then
        if self.redraw then
            self.redraw = false
            self:SendWeaponAnim(ACT_VM_DRAW)
            local vm = owner:GetViewModel()
            self:SetNextIdle(CurTime() + (IsValid(vm) and vm:SequenceDuration() or 0.5))
        else
            self:SendWeaponAnim(ACT_VM_IDLE)
            self:SetNextIdle(0)
        end
    end
end

if SERVER then return end

-- ============================================================
-- client: pointer in the hand, the dot, the beam
-- ============================================================
local BEAM = Material("cable/redlaser")
local GLOW = Material("sprites/light_glow02_add")
local DOT = Material("doudou_pet/laserdot")   -- crisp core + glow (the hl2 glow sprites are mostly soft falloff = tiny dot)
local ICON = Material("entities/weapon_doudou_laser.png")

-- where the pointer sits. first person: at the (hidden) grenade bone of c_grenade, offsets along the
-- viewmodel's own forward/right/up, pointing where the viewmodel points. third person: in the right hand,
-- pointing where the player aims (that's where the dot is anyway)
DoudouPet.LaserTune = DoudouPet.LaserTune or {
    vmOff = Vector(6.5, -0.6, 1.2), vmAng = Angle(-6, 8, 0),
    wmOff = Vector(3.5, 0.5, 0.5),
}

local function LaserActive(wep)
    local owner = wep:GetOwner()
    if not IsValid(owner) then return false end
    if owner == LocalPlayer() then return owner:KeyDown(IN_ATTACK) and owner:GetActiveWeapon() == wep end
    return wep:GetOn()
end

function SWEP:PreDrawViewModel(vm, wep, ply)
    local b = vm:LookupBone("ValveBiped.Grenade_body")
    if b then
        vm:ManipulateBoneScale(b, Vector(0.01, 0.01, 0.01))
        vm.doudouHidden = b
    end
end

function SWEP:PostDrawViewModel(vm, wep, ply)
    local tune = DoudouPet.LaserTune
    local b = vm:LookupBone("ValveBiped.Grenade_body") or vm:LookupBone("ValveBiped.Bip01_R_Hand")
    if not b then return end
    local m = vm:GetBoneMatrix(b)
    if not m then return end
    if not IsValid(self.vmPointer) then
        self.vmPointer = ClientsideModel(POINTER, RENDERGROUP_OPAQUE)
        if not IsValid(self.vmPointer) then return end
        self.vmPointer:SetNoDraw(true)
    end
    local va = vm:GetAngles()
    local pos = m:GetTranslation() + va:Forward() * tune.vmOff.x + va:Right() * tune.vmOff.y + va:Up() * tune.vmOff.z
    local ang = Angle(va.p + tune.vmAng.p, va.y + tune.vmAng.y, va.r + tune.vmAng.r)
    self.vmPointer:SetPos(pos)
    self.vmPointer:SetAngles(ang)
    self.vmPointer:SetupBones()
    self.vmPointer:DrawModel()
    self.vmTipDebug = pos + ang:Forward() * 3.5
    if LaserActive(self) then
        local tip = pos + ang:Forward() * 3.5
        render.SetMaterial(DOT)
        render.DrawSprite(tip, 1.6, 1.6, Color(255, 255, 255, 255))
        render.SetMaterial(GLOW)
        render.DrawSprite(tip, 5, 5, Color(255, 40, 40, 255))
    end
end

-- put the hidden grenade bone back to normal for every other weapon using c_grenade
hook.Add("PreDrawViewModel", "DoudouLaserVMReset", function(vm, ply, wep)
    if vm.doudouHidden and (not IsValid(wep) or wep:GetClass() ~= "weapon_doudou_laser") then
        vm:ManipulateBoneScale(vm.doudouHidden, Vector(1, 1, 1))
        vm.doudouHidden = nil
    end
end)

function SWEP:HandPos()
    local owner = self:GetOwner()
    if not IsValid(owner) then return nil end
    local b = owner:LookupBone("ValveBiped.Bip01_R_Hand")
    local m = b and owner:GetBoneMatrix(b)
    if not m then return nil end
    local tune = DoudouPet.LaserTune
    local ang = owner:EyeAngles()
    local pos = m:GetTranslation() + ang:Forward() * tune.wmOff.x + ang:Right() * tune.wmOff.y + ang:Up() * tune.wmOff.z
    return pos, ang
end

function SWEP:DrawWorldModel(flags)
    local pos, ang = self:HandPos()
    if pos then
        self:SetRenderOrigin(pos)
        self:SetRenderAngles(ang)
        self:SetupBones()
    else
        self:SetRenderOrigin(nil)
        self:SetRenderAngles(nil)
    end
    self:DrawModel(flags)
end

-- the dot (and a faint beam for other players' lasers)
hook.Add("PostDrawTranslucentRenderables", "DoudouLaserDots", function(depth, sky)
    if depth or sky then return end
    local me = LocalPlayer()
    for _, ply in ipairs(player.GetAll()) do
        local wep = ply:GetActiveWeapon()
        if IsValid(wep) and wep:GetClass() == "weapon_doudou_laser" and ply:Alive() and LaserActive(wep) then
            local start = ply:GetShootPos()
            local tr = util.TraceLine({ start = start, endpos = start + ply:GetAimVector() * RANGE, filter = ply, mask = MASK_SHOT })
            if tr.Hit and not tr.HitSky then
                local firstPerson = ply == me and not ply:ShouldDrawLocalPlayer()
                if not firstPerson and wep.HandPos then
                    local hp, ha = wep:HandPos()
                    if hp then
                        render.SetMaterial(BEAM)
                        render.DrawBeam(hp + ha:Forward() * 3.5, tr.HitPos, 0.5, 0, 1, Color(255, 50, 50, 70))
                    end
                end
                -- the dot lies flat on the surface (like a real laser dot), plus a soft glow facing the camera
                local p = tr.HitPos + tr.HitNormal * 0.3
                local fl = 1 + math.sin(CurTime() * 37 + ply:EntIndex()) * 0.1
                local d = math.Clamp(EyePos():Distance(p) / 250, 1, 8)
                render.SetMaterial(DOT)
                render.DrawQuadEasy(p, tr.HitNormal, 5 * fl * d, 5 * fl * d, Color(255, 255, 255, 255), 0)
                render.SetMaterial(GLOW)
                render.DrawSprite(p + tr.HitNormal * 1.2, 16 * fl * d, 16 * fl * d, Color(255, 30, 30, 200))
            end
        end
    end
end)

function SWEP:DrawHUD()
    self.deployedAt = self.deployedAt or CurTime() -- (Deploy isn't always run clientside, e.g. when given by the server)
    local since = CurTime() - self.deployedAt
    local a = 255 * math.Clamp(7 - since, 0, 1)
    if a <= 0 then return end
    draw.SimpleTextOutlined("hold left click = laser     right click = yarn     R = pspsps", "DermaDefaultBold",
        ScrW() / 2, ScrH() - 150, Color(255, 225, 235, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, a * 0.8))
end

function SWEP:DrawWeaponSelection(x, y, wide, tall, alpha)
    surface.SetDrawColor(255, 255, 255, alpha)
    surface.SetMaterial(ICON)
    local s = math.min(wide, tall) * 0.9
    surface.DrawTexturedRect(x + (wide - s) / 2, y + (tall - s) / 2, s, s)
    self:PrintWeaponInfo(x + wide + 20, y + tall * 0.95, alpha)
end

