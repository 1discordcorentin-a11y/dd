-- oink.industries
-- lua source: addons/ld_collier049/lua/weapons/weapon_collier049.lua
-- Kit de confinement SCP-049 (Sécurité)
--   Clic gauche (maintenir) : poser le collier / le retirer
--   Clic droit             : accrocher / détacher la longe
--   R                      : injection de sédatif (télécommande du collier)

AddCSLuaFile()

SWEP.PrintName = (CLIENT and COL049 and COL049.Bi) and COL049.Bi("Kit de confinement SCP-049", "SCP-049 containment kit") or "Kit de confinement SCP-049"
SWEP.Author = "Thriller"
SWEP.Category = "Collier SCP-049"
SWEP.Instructions = (CLIENT and COL049 and COL049.Bi) and COL049.Bi("Clic gauche (maintenir) : poser / retirer le collier\nClic droit : longe\nR : sédatif", "Left click (hold): put on / remove the collar\nRight click: leash\nR: sedative") or "Clic gauche (maintenir) : poser / retirer le collier\nClic droit : longe\nR : sédatif"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

-- Télécommande de confinement sur mesure : la pose de la main est intégrée au modèle de vue,
-- les mains affichées sont celles du personnage (UseHands)
local VIEW_MODEL = "models/collier049/c_detonateur.mdl"
local WORLD_MODEL = "models/collier049/w_detonateur.mdl"
local HOLDTYPE = "pistol"
SWEP.ViewModel = VIEW_MODEL
SWEP.WorldModel = WORLD_MODEL
SWEP.UseHands = true
SWEP.ViewModelFOV = 60
SWEP.ViewModelFlip = false
util.PrecacheModel(VIEW_MODEL)
util.PrecacheModel(WORLD_MODEL)

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
    self:SetHoldType(HOLDTYPE)
end

-- Joue une animation du modèle de vue puis revient au repos
function SWEP:PlayAnim(act)
    self:SendWeaponAnim(act)
    local vm = IsValid(self:GetOwner()) and self:GetOwner():GetViewModel()
    if IsValid(vm) then vm:SetPlaybackRate(1) end
    self.IdleAt = CurTime() + (IsValid(vm) and vm:SequenceDuration() or 0.4)
end

function SWEP:Deploy()
    self:PlayAnim(ACT_VM_DRAW)
    return true
end

function SWEP:SetupDataTables()
    self:NetworkVar("Float", 0, "ActStart")
    self:NetworkVar("Float", 1, "ActEnd")
    self:NetworkVar("Entity", 0, "ActTarget")
    self:NetworkVar("Int", 0, "ActKind") -- 1 = poser, 2 = retirer
end

-- Cible visée (joueur sous le viseur, à portée)
function SWEP:AimTarget(range)
    local owner = self:GetOwner()
    local start = owner:GetShootPos()
    local aim = owner:GetAimVector()
    local tr = util.TraceLine({
        start = start,
        endpos = start + aim * range,
        filter = owner,
        mask = MASK_SHOT,
    })
    if IsValid(tr.Entity) and tr.Entity:IsPlayer() and tr.Entity:Alive() then return tr.Entity end
    -- tolérance : un sujet tout proche devant soi
    local best, bestDot
    for _, p in ipairs(player.GetAll()) do
        if p ~= owner and p:Alive() and p:GetPos():Distance(owner:GetPos()) < range then
            local center = p:WorldSpaceCenter()
            local dot = (center - start):GetNormalized():Dot(aim)
            if dot > 0.9 and (not bestDot or dot > bestDot) then
                local sight = util.TraceLine({ start = start, endpos = center, filter = owner, mask = MASK_SHOT })
                if not sight.Hit or sight.Entity == p then best, bestDot = p, dot end
            end
        end
    end
    return best
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.2)
    if CLIENT then return end
    local owner = self:GetOwner()
    if self:GetActKind() ~= 0 then return end -- action déjà en cours
    if self.WaitRelease then return end       -- relâcher le clic entre deux actions
    if not IsValid(owner) or not owner:IsPlayer() or not owner:Alive() then return end
    if not COL049.IsSecurity(owner) then
        self:SetNextPrimaryFire(CurTime() + 1.5)
        owner:ChatPrint(COL049.Tr(COL049.L("NotAllowed"), COL049.LangOf(owner)))
        return
    end
    local t = self:AimTarget(COL049.Config.UseRange)
    if not IsValid(t) then return end
    local kind
    if COL049.IsCollared(t) then
        kind = 2
    elseif COL049.IsSubject(t) then
        kind = 1
    else
        owner:EmitSound("buttons/button10.wav", 60)
        return
    end
    local dur = kind == 1 and COL049.Config.AttachTime or COL049.Config.RemoveTime
    self:SetActKind(kind)
    self:SetActTarget(t)
    self:SetActStart(CurTime())
    self:SetActEnd(CurTime() + dur)
    self:PlayAnim(ACT_VM_PRIMARYATTACK) -- le pouce enfonce la touche
    owner:EmitSound("collier049/leash.wav", 55, 120)
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.5)
    if CLIENT then return end
    local owner = self:GetOwner()
    if not COL049.IsSecurity(owner) or not owner:Alive() then return end
    -- Déjà une longe en main ? On la détache
    for _, p in ipairs(player.GetAll()) do
        if COL049.GetEscort(p) == owner then COL049.SetLeash(p, nil) return end
    end
    local t = self:AimTarget(COL049.Config.LeashRange)
    if IsValid(t) and COL049.IsCollared(t) then COL049.SetLeash(t, owner) end
end

function SWEP:Reload()
    if CLIENT then return end
    local owner = self:GetOwner()
    if (self.NextReload or 0) > CurTime() then return end
    self.NextReload = CurTime() + 0.6
    if not COL049.IsSecurity(owner) or not owner:Alive() then return end
    -- Priorité : le sujet tenu en longe, sinon le sujet visé à portée de télécommande
    local target
    for _, p in ipairs(player.GetAll()) do
        if COL049.GetEscort(p) == owner then target = p end
    end
    if not target then
        local t = self:AimTarget(COL049.Config.SedateRange)
        if IsValid(t) and COL049.IsCollared(t) then target = t end
    end
    if target then
        if COL049.Sedate(target, owner) then
            self:PlayAnim(ACT_VM_PRIMARYATTACK)
            owner:SetAnimation(PLAYER_ATTACK1)
        end
    end
end

function SWEP:Think()
    if self:GetHoldType() ~= HOLDTYPE then self:SetHoldType(HOLDTYPE) end
    local owner = self:GetOwner()
    -- Auto-correction du modèle de vue (utile après une mise à jour à chaud)
    if SERVER and IsValid(owner) and owner:IsPlayer() then
        local vm = owner:GetViewModel()
        if IsValid(vm) and vm:GetModel() ~= VIEW_MODEL then
            vm:SetWeaponModel(VIEW_MODEL, self)
            self:PlayAnim(ACT_VM_DRAW)
        end
    end
    if self.IdleAt and CurTime() >= self.IdleAt then
        self.IdleAt = nil
        self:SendWeaponAnim(ACT_VM_IDLE)
    end
    if CLIENT then return end
    if self.WaitRelease and IsValid(owner) and not owner:KeyDown(IN_ATTACK) then self.WaitRelease = nil end
    local kind = self:GetActKind()
    if kind == 0 then return end
    local t = self:GetActTarget()
    local ok = COL049.IsSecurity(owner) and owner:Alive() and owner:GetActiveWeapon() == self
        and owner:KeyDown(IN_ATTACK) and IsValid(t) and self:AimTarget(COL049.Config.UseRange) == t
    if not ok then
        self:SetActKind(0)
        return
    end
    if CurTime() >= self:GetActEnd() then
        self:SetActKind(0)
        self.WaitRelease = true
        if kind == 1 then COL049.Attach(t, owner) else COL049.Remove(t, owner) end
    end
end

function SWEP:Holster()
    self:SetActKind(0)
    return true
end

------------------------------------------------------------
-- Client : écran de la télécommande, HUD, modèle en main en 3e personne
------------------------------------------------------------
if CLIENT then
    -- L'écran du modèle affiche en direct le rendu de COL049.DrawScreen (render target)
    function SWEP:PreDrawViewModel(vm)
        local idx = vm.COL_ScreenIdx
        if vm.COL_ScreenModel ~= vm:GetModel() then
            idx = nil
            for i, m in ipairs(vm:GetMaterials()) do
                if string.find(m, "ecran", 1, true) then idx = i - 1 end
            end
            vm.COL_ScreenIdx, vm.COL_ScreenModel = idx, vm:GetModel()
        end
        if idx and COL049.ScreenMaterialName then vm:SetSubMaterial(idx, "!" .. COL049.ScreenMaterialName) end
    end

    -- Télécommande un peu plus près de l'œil : l'écran se lit sans effort
    local VM_OFFSET = Vector(-3.5, 0, 1.2) -- avant / droite / haut
    function SWEP:GetViewModelPosition(pos, ang)
        return pos + ang:Forward() * VM_OFFSET.x + ang:Right() * VM_OFFSET.y + ang:Up() * VM_OFFSET.z, ang
    end

    function SWEP:PostDrawViewModel(vm)
        vm:SetSubMaterial() -- le modèle de vue est partagé avec les autres armes
    end

    function SWEP:DrawHUD()
        if COL049.DrawScreen then COL049.DrawScreen(self) end
        if COL049.DrawKitHUD then COL049.DrawKitHUD(self) end
    end

    -- 3e personne : la télécommande dans la main droite
    local WM = { x = 2.2, y = 1.0, z = -1.5, p = 0, ya = 180, r = 180 }
    function SWEP:DrawWorldModel()
        local owner = self:GetOwner()
        if not IsValid(owner) then self:DrawModel() return end
        local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
        local m = bone and owner:GetBoneMatrix(bone)
        if not m then self:DrawModel() return end
        local pos, ang = m:GetTranslation(), m:GetAngles()
        pos = pos + ang:Forward() * WM.x + ang:Right() * WM.y + ang:Up() * WM.z
        ang:RotateAroundAxis(ang:Right(), WM.p)
        ang:RotateAroundAxis(ang:Up(), WM.ya)
        ang:RotateAroundAxis(ang:Forward(), WM.r)
        -- modèle séparé : l'arme tenue est "collée" au joueur par le moteur, on dessine une copie libre
        if not IsValid(COL049.WorldProp) then
            COL049.WorldProp = ClientsideModel(WORLD_MODEL, RENDERGROUP_OPAQUE)
            if IsValid(COL049.WorldProp) then COL049.WorldProp:SetNoDraw(true) end
        end
        local prop = COL049.WorldProp
        if not IsValid(prop) then return end
        prop:SetPos(pos)
        prop:SetAngles(ang)
        prop:SetupBones()
        prop:DrawModel()
    end
end

