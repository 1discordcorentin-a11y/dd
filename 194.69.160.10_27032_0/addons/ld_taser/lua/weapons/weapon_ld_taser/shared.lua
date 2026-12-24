-- oink.industries
-- lua source: addons/ld_taser/lua/weapons/weapon_ld_taser/shared.lua
if SERVER then AddCSLuaFile() end

SWEP.Base = "weapon_base"
SWEP.PrintName = "Taser"
SWEP.Author = "Sgt.Val / LockDown"
SWEP.Category = "LockDown"
SWEP.Instructions = "Clic gauche pour neutraliser un joueur. Rechargez après chaque tir."
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.UseHands = true
SWEP.ViewModel = "models/defcon/taser/c_taser.mdl"
SWEP.WorldModel = "models/defcon/taser/w_taser.mdl"
SWEP.Slot = 1
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local distance = 450
local knockdownTime = 3
local recoveryTime = 4
local reloadTime = 2.65
local shotSound = "stungun/realtasesound.wav"
local traceMins = Vector(-8, -8, -8)
local traceMaxs = Vector(8, 8, 8)

-- Valide une cible (Entity) ; retourne boolean.
local function canTarget(target)
    return IsValid(target) and target:IsPlayer() and target:Alive()
        and target:GetMoveType() == MOVETYPE_WALK and not target:InVehicle()
        and not LD_Taser.IsStunned(target) and not LD_Taser.IsImmune(target)
end

-- Trace dans la direction de visée du tireur (Player) ; retourne une TraceResult.
local function traceShot(owner)
    local start = owner:GetShootPos()
    local data = {
        start = start,
        endpos = start + owner:GetAimVector() * distance,
        filter = owner,
        mask = MASK_SHOT,
        mins = traceMins,
        maxs = traceMaxs
    }
    local trace = util.TraceLine(data)
    if IsValid(trace.Entity) and trace.Entity:IsPlayer() then return trace end

    -- Autorise une visée légèrement décalée tout en conservant les obstacles du trace.
    local nearby = util.TraceHull(data)
    if IsValid(nearby.Entity) and nearby.Entity:IsPlayer() then return nearby end
    return trace
end

-- Déclare la fin du rechargement pour la prédiction.
function SWEP:SetupDataTables()
    self:NetworkVar("Float", 0, "ReloadFinish")
end

-- Configure la posture de l'arme.
function SWEP:Initialize()
    self:SetHoldType("pistol")
end

-- Joue l'animation de sortie ; retourne true pour autoriser l'équipement.
function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_DRAW)
    return true
end

-- Supprime les câbles de ce tir sur le serveur.
local function removeWires(weapon)
    for _, wire in ipairs(weapon.LD_TaserWires or {}) do
        SafeRemoveEntity(wire)
    end
    weapon.LD_TaserWires = nil
end

-- Annule le rechargement et retire les câbles ; retourne true pour autoriser le rangement.
function SWEP:Holster()
    self:SetReloadFinish(0)
    if SERVER then removeWires(self) end
    return true
end

-- Annule le rechargement et retire les câbles lorsque l'arme est lâchée.
function SWEP:OnDrop()
    self:SetReloadFinish(0)
    if SERVER then removeWires(self) end
end

-- Retire les câbles lorsque l'arme est supprimée.
function SWEP:OnRemove()
    if SERVER then removeWires(self) end
end

-- Lance le rechargement d'un Taser vide.
function SWEP:Reload()
    local owner = self:GetOwner()
    if not IsValid(owner) or self:Clip1() ~= 0 or self:GetReloadFinish() ~= 0
        or LD_Taser.IsStunned(owner) then return end

    local finish = CurTime() + reloadTime
    self:SetReloadFinish(finish)
    self:SetNextPrimaryFire(finish)
    self:SendWeaponAnim(ACT_VM_RELOAD)
    owner:SetAnimation(PLAYER_RELOAD)
    if SERVER then self:EmitSound("weapons/smg1/smg1_reload.wav", 65) end
end

-- Remet une charge à la fin du rechargement si l'arme est encore en main.
function SWEP:Think()
    local finish = self:GetReloadFinish()
    if finish == 0 or finish > CurTime() then return end

    self:SetReloadFinish(0)
    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:Alive() or owner:GetActiveWeapon() ~= self then return end

    self:SetClip1(1)
    self:SendWeaponAnim(ACT_VM_IDLE)
end

local wireMaterials = { "cable/blue_elec", "cable/redlaser" }

-- Relie le tireur (Player) au point touché (Vector) ou au corps temporaire (Entity ou nil).
function SWEP:DrawShotWires(owner, hitPos, ragdoll)
    removeWires(self)

    local endpoint, endOffset, duration = game.GetWorld(), hitPos, 0.3
    if IsValid(ragdoll) then
        local root = ragdoll:GetPhysicsObjectNum(0)
        if IsValid(root) then
            endpoint = ragdoll
            endOffset = root:WorldToLocal(hitPos)
            duration = knockdownTime
        end
    end

    self.LD_TaserWires = {}
    local start = owner:GetShootPos() + owner:GetAimVector() * 18 - owner:GetUp() * 6
    for index, material in ipairs(wireMaterials) do
        local origin = start + owner:GetRight() * (3 + index * 2)
        local wire = constraint.CreateKeyframeRope(origin, 0.65, material, nil,
            owner, owner:WorldToLocal(origin), 0, endpoint, endOffset, 0,
            { Length = origin:Distance(hitPos) })
        if IsValid(wire) then
            table.insert(self.LD_TaserWires, wire)
            SafeRemoveEntityDelayed(wire, duration)
        end
    end
end

-- Consomme la charge et applique la neutralisation sur le serveur.
function SWEP:PrimaryAttack()
    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:Alive() or LD_Taser.IsStunned(owner) then return end
    if self:GetReloadFinish() ~= 0 or not self:CanPrimaryAttack() then return end

    self:SetNextPrimaryFire(CurTime() + 0.5)
    self:TakePrimaryAmmo(1)
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    owner:SetAnimation(PLAYER_ATTACK1)
    self:EmitSound(shotSound, 80, 100, 1, CHAN_AUTO)
    if CLIENT then return end

    owner:LagCompensation(true)
    local trace = traceShot(owner)
    owner:LagCompensation(false)

    local ragdoll
    if canTarget(trace.Entity) then
        ragdoll = LD_Taser.Stun(trace.Entity, knockdownTime, recoveryTime)
    end
    self:DrawShotWires(owner, trace.HitPos, ragdoll)
end

-- Le Taser n'a pas de tir secondaire.
function SWEP:SecondaryAttack() end

if CLIENT then
    local reticle = Material("pex/crosshair.png")
    local targetColor = Color(0, 168, 0)
    local idleColor = Color(255, 255, 255, 90)

    -- Affiche le réticule d'origine et indique si une cible peut être neutralisée.
    function SWEP:DrawHUD()
        local owner = self:GetOwner()
        if not IsValid(owner) or LD_Taser.IsStunned(owner) then return end

        local ready = self:Clip1() > 0 and canTarget(traceShot(owner).Entity)
        local size = 64
        surface.SetMaterial(reticle)
        surface.SetDrawColor(ready and targetColor or idleColor)
        surface.DrawTexturedRect((ScrW() - size) / 2, (ScrH() - size) / 2, size, size)
    end
end

