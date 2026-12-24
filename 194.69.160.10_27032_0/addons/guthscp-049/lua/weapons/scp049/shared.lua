-- oink.industries
-- lua source: addons/guthscp-049/lua/weapons/scp049/shared.lua
local guthscp = _G.guthscp
AddCSLuaFile()

if not guthscp then
    error("guthscp049 - fatal error! https://github.com/Guthen/guthscpbase must be installed on the server!")
    return
end

if not scp049 then scp049 = {} end
local revscp049 = guthscp.modules.revscp049
local config049 = guthscp.configs.revscp049

local touchRange = 125
local downedDuration = 60

-----------------------------

if SERVER then
    util.AddNetworkString('scp049-change-zombie')
end


SWEP.Base = "weapon_base"

SWEP.Author = 'RevanAngel'
SWEP.PrintName = 'SCP-049'
SWEP.Instructions = config049.translation_1
SWEP.Category = 'GuthSCP'

SWEP.Slot = 1
SWEP.SlotPos = 1
SWEP.Weight = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.AutoSwitchTo = true
SWEP.AutoSwitchFrom = false

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.ViewModelFlip = false

SWEP.ViewModel = 'models/weapons/c_arms.mdl'
SWEP.WorldModel = ''

SWEP.UseHands = true
SWEP.AnimPrefix = "rpg"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1

SWEP.ShouldDropOnDie = false

-- Retourne les zombies et les operations reserves (aucun parametre, number).
local operations = {}
local function zombieCount()
    local count = 0
    for _, ply in ipairs(player.GetAll()) do
        if ply:Alive() and ply:GetNWBool("IsZombie", false) then count = count + 1 end
    end
    for _ in pairs(operations) do count = count + 1 end
    return count
end

-- Verifie une cible humaine vivante (Player -> boolean).
local function canTransform(target)
    if not IsValid(target) or not target:IsPlayer() or not target:Alive() then return false end
    if target:GetNWBool("IsZombie", false) or target.LD049Operation then return false end
    if config049.ignore_scps and guthscp.is_scp(target) then return false end
    return not (config049.ignore_teams or {})[guthscp.get_team_keyname(target:Team())]
end

-- Libère la place réservée et efface la progression de l'opération (table -> nil).
local function clearOperation(op)
    operations[op.weapon] = nil
    timer.Remove(op.timer)
    if IsValid(op.weapon) then
        op.weapon:SetNWFloat("LD049Start", 0)
        op.weapon:SetNWFloat("LD049End", 0)
    end
    local target = op.target
    if IsValid(target) and target.LD049Operation == op then
        target.LD049Operation = nil
        target:SetNWEntity("LD049Weapon", NULL)
    end
end

-- Retire le ragdoll et restaure l'état du joueur (table -> nil).
local function clearDowned(downed)
    timer.Remove(downed.timer)
    local target = downed.target
    if IsValid(target) and target.LD049Downed == downed then
        if target.LD049Operation then clearOperation(target.LD049Operation) end
        target.LD049Downed = nil
        target:SetNoDraw(downed.noDraw)
        target:SetCollisionGroup(downed.collision)
        target:Freeze(downed.frozen)
        target:SetViewEntity(IsValid(downed.view) and downed.view or target)
    end
    if IsValid(downed.ragdoll) then
        downed.ragdoll:RemoveCallOnRemove("LD049.ClearDowned")
        downed.ragdoll:Remove()
    end
end

-- Immobilise la cible et lance son délai de survie (Player -> nil).
local function knockDown(target)
    local ragdoll = ents.Create("prop_ragdoll")
    if not IsValid(ragdoll) then return end
    ragdoll:SetModel(target:GetModel())
    ragdoll:SetPos(target:GetPos())
    ragdoll:SetAngles(target:GetAngles())
    ragdoll:SetSkin(target:GetSkin())
    ragdoll:SetColor(target:GetColor())
    ragdoll:Spawn()
    if not IsValid(ragdoll) then return end
    ragdoll.DoNotDuplicate = true
    ragdoll.PhysgunDisabled = true
    for _, bodygroup in ipairs(target:GetBodyGroups()) do
        ragdoll:SetBodygroup(bodygroup.id, target:GetBodygroup(bodygroup.id))
    end
    local root = ragdoll:GetPhysicsObjectNum(0)
    if IsValid(root) then root:SetVelocity(target:GetVelocity() - target:GetForward() * 45) end

    local downed = {
        target = target,
        ragdoll = ragdoll,
        expires = CurTime() + downedDuration,
        timer = "LD049.Downed." .. target:EntIndex(),
        noDraw = target:GetNoDraw(),
        collision = target:GetCollisionGroup(),
        frozen = target:IsFrozen(),
        view = target:GetViewEntity(),
    }
    target.LD049Downed = downed
    ragdoll.LD049Downed = downed
    ragdoll:CallOnRemove("LD049.ClearDowned", function()
        downed.ragdoll = nil
        clearDowned(downed)
    end)
    target:SetNoDraw(true)
    target:Freeze(true)
    target:SetCollisionGroup(COLLISION_GROUP_WORLD)
    target:SetViewEntity(ragdoll)

    timer.Create(downed.timer, downedDuration, 1, function()
        if not IsValid(target) or target.LD049Downed ~= downed then return end
        clearDowned(downed)
        if target:Alive() then target:Kill() end
    end)
end

-- Renvoie la cible visible à portée de 049 en ignorant le joueur masqué (Player -> Entity).
local function traceTarget(owner)
    local start = owner:GetShootPos()
    local trace = util.TraceLine({
        start = start,
        endpos = start + owner:GetAimVector() * touchRange,
        mask = MASK_SHOT,
        filter = function(ent)
            return ent ~= owner and (not ent:IsPlayer() or not ent.LD049Downed)
        end,
    })
    return trace.Entity
end

if SERVER then
    net.Receive("scp049-change-zombie", function(len, ply)
        if not IsValid(ply) or not ply:Alive() then return end
        if (ply.LD049NextChoice or 0) > CurTime() then return end
        ply.LD049NextChoice = CurTime() + 0.25
        if len < 7 or len > 14 then return end
        local weapon = ply:GetActiveWeapon()
        if not IsValid(weapon) or weapon:GetClass() ~= "scp049" then return end
        local choice = net.ReadInt(7)
        if not revscp049.GetZombieTypes049()[choice] then return end
        ply.LD049ZombieType = choice
    end)

    -- Annule les operations du joueur concerne (Player -> nil).
    local function cancelPlayer(ply)
        if ply.LD049Downed then clearDowned(ply.LD049Downed) end
        local pending = {}
        for _, op in pairs(operations) do
            if op.owner == ply then pending[#pending + 1] = op end
        end
        for _, op in ipairs(pending) do clearOperation(op) end
        ply:SetNWBool("IsZombie", false)
    end
    hook.Add("PlayerDeath", "LD049.CancelDeath", cancelPlayer)
    hook.Add("PlayerSilentDeath", "LD049.CancelSilentDeath", cancelPlayer)
    hook.Add("PlayerSpawn", "LD049.CancelSpawn", cancelPlayer)
    hook.Add("OnPlayerChangedTeam", "LD049.CancelTeam", cancelPlayer)
    hook.Add("PlayerDisconnected", "LD049.CancelDisconnect", cancelPlayer)

    -- Neutralise les commandes de la victime pendant le ragdoll (Player, CUserCmd -> nil).
    hook.Add("StartCommand", "LD049.BlockDownedInput", function(ply, cmd)
        if not ply.LD049Downed then return end
        cmd:ClearMovement()
        cmd:ClearButtons()
        cmd:SetImpulse(0)
    end)
end

-- Initialise l'arme (aucun parametre/retour).
function SWEP:Initialize()
    self:SetHoldType("normal")
end

-- Soin serveur a courte portee, uniquement sur un zombie vivant (aucun parametre/retour).
function SWEP:Think()
    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:Alive() then return end
    if CLIENT then return end
    if owner.LD049Downed or not owner:KeyDown(IN_ATTACK2) or operations[self] then return end
    if CurTime() < (self.LD049NextHeal or 0) then return end
    self.LD049NextHeal = CurTime() + math.max(0.1, tonumber(config049.heal_time) or 2)
    local tr = util.TraceLine({start = owner:GetShootPos(), endpos = owner:GetShootPos() + owner:GetAimVector() * touchRange, filter = owner, mask = MASK_SHOT})
    local target = tr.Entity
    if not IsValid(target) or not target:IsPlayer() or not target:Alive() or not target:GetNWBool("IsZombie", false) then return end
    if target:Health() >= target:GetMaxHealth() then return end
    target:SetHealth(math.min(target:Health() + 1, target:GetMaxHealth()))
    owner:EmitSound("buttons/blip1.wav", 65, 100)
end

-- Met la cible au sol ou commence la transformation du ragdoll visé (aucun paramètre ni retour).
function SWEP:PrimaryAttack()
    if CLIENT then return end
    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:Alive() or owner.LD049Downed or operations[self] then return end
    self:SetNextPrimaryFire(CurTime() + 0.5)
    local hit = traceTarget(owner)
    if not IsValid(hit) then return end
    local downed = hit.LD049Downed
    local target = downed and downed.target or hit
    if not canTransform(target) then return end
    ---@cast target Player
    if not downed or hit ~= downed.ragdoll then
        if not target.LD049Downed then knockDown(target) end
        return
    end
    if target.LD049Downed ~= downed or CurTime() >= downed.expires then return end

    local limit = tonumber(config049.zb_limits) or 0
    if limit > 0 and zombieCount() >= limit then
        guthscp.player_message(owner, config049.translation_4)
        return
    end
    local prepare = config049.progressbar ~= false and 10 / math.max(0.2, tonumber(config049.progressbar_speed) or 2) or 0
    local op = {weapon = self, owner = owner, target = target, ownerTeam = owner:Team(), targetTeam = target:Team(),
        choice = owner.LD049ZombieType or 1, start = CurTime(),
        timer = "LD049.Operation." .. self:EntIndex()}
    operations[self] = op
    target.LD049Operation = op
    target:SetNWEntity("LD049Weapon", self)
    self:SetNWFloat("LD049Start", op.start)
    self:SetNWFloat("LD049End", op.start + prepare + 2.8)
    timer.Create(op.timer, 0.1, 0, function()
        if not IsValid(self) or not IsValid(owner) or not owner:Alive() or owner:Team() ~= op.ownerTeam
            or owner:GetActiveWeapon() ~= self or not IsValid(target) or not target:Alive()
            or owner.LD049Downed or target:Team() ~= op.targetTeam or target.LD049Operation ~= op
            or target.LD049Downed ~= downed or not IsValid(downed.ragdoll) or CurTime() >= downed.expires then
            clearOperation(op)
            return
        end
        local elapsed = CurTime() - op.start
        if elapsed < prepare then
            if traceTarget(owner) ~= downed.ragdoll then
                clearOperation(op)
            end
            return
        end
        if elapsed < prepare + 2.8 then return end
        local data = revscp049.GetZombieTypes049()[op.choice]
        if not data then clearOperation(op) return end
        -- Le joueur reste a sa position initiale : aucun retour dans un ragdoll bloque.
        clearDowned(downed)
        target:SetModel(data.model)
        target:SetMaxHealth(data.health)
        target:SetHealth(data.health)
        target:SetWalkSpeed(data.speed)
        target:SetRunSpeed(data.speed)
        target:SetNWBool("IsZombie", true)
        target:StripWeapons()
        target:Give("revscp049_zombie")
        target:EmitSound("npc/zombie/zombie_pain5.wav")
        target:DoAnimationEvent(ACT_HL2MP_ZOMBIE_SLUMP_RISE)
    end)
end

-- Annule une operation si l'arme est retiree ou rangee (aucun parametre/retour).
function SWEP:OnRemove()
    if SERVER and operations[self] then clearOperation(operations[self]) end
end
function SWEP:Holster()
    if SERVER and operations[self] then clearOperation(operations[self]) end
    return true
end

if CLIENT then
    -- Dessine la progression avec le kit LockDown, y compris pour la victime (Weapon -> nil).
    local function drawProgress(weapon)
        local LDUI = _G.LDUI
        if not LDUI or not IsValid(weapon) then return end
        local started, finishes = weapon:GetNWFloat("LD049Start", 0), weapon:GetNWFloat("LD049End", 0)
        if finishes <= started or finishes <= CurTime() then return end
        local progress = math.Clamp((CurTime() - started) / (finishes - started), 0, 1)
        local w, h = LDUI.S(360), LDUI.S(66)
        local x, y = (ScrW() - w) / 2, ScrH() * 0.8
        LDUI.PaintBevel(x, y, w, h, LDUI.S(6), LDUI.C.scpBg, LDUI.C.border)
        draw.SimpleText("Opération en cours · " .. math.floor(progress * 100) .. " %", "LD.Body", x + LDUI.S(14), y + LDUI.S(12), LDUI.C.text)
        surface.SetDrawColor(LDUI.C.inset)
        surface.DrawRect(x + LDUI.S(14), y + LDUI.S(42), w - LDUI.S(28), LDUI.S(8))
        surface.SetDrawColor(LDUI.C.red)
        surface.DrawRect(x + LDUI.S(14), y + LDUI.S(42), (w - LDUI.S(28)) * progress, LDUI.S(8))
    end
    function SWEP:DrawHUD() drawProgress(self) end
    hook.Add("HUDPaint", "LD049.VictimProgress", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        drawProgress(ply:GetNWEntity("LD049Weapon"))
    end)
end

-- Ouvre le choix client sans message serveur vide (aucun parametre/retour).
function SWEP:Reload()
    if not CLIENT or not IsFirstTimePredicted() then return end
    if (self.LD049MenuTime or 0) > CurTime() then return end
    self.LD049MenuTime = CurTime() + 0.5
    if not IsValid(SCPZombieMenu) then revscp049.ZombieMenu() end
end
-- Le clic droit conserve les voix de 049 pendant le soin (aucun parametre/retour).
function SWEP:SecondaryAttack()
    if CLIENT then return end
    self:SetNextSecondaryFire(CurTime() + 5)
    local owner = self:GetOwner()
    local sounds = config049.random_sound or {}
    if IsValid(owner) and #sounds > 0 then owner:EmitSound(sounds[math.random(#sounds)], 75, 100) end
end
function SWEP:ShouldDropOnDie() return false end
function SWEP:Deploy() return true end

if CLIENT then guthscp.spawnmenu.add_weapon(SWEP, "SCPs") end

