-- oink.industries
-- lua source: addons/ld_misc/lua/weapons/blowtorch.lua
if SERVER then AddCSLuaFile() end

local weldEndKey = "LD_Misc.Blowtorch.WeldEnd"
local statusKey = "LD_Misc.Blowtorch.Status"
local statusEndKey = "LD_Misc.Blowtorch.StatusEnd"
local statusErrorKey = "LD_Misc.Blowtorch.StatusError"
local weldDuration = 3
-- Phases définies dans weapon_new_tool_base, également lues par ses effets client.
local toolPhase = {start = 2, work = 3, stop = 4, idle = 7}

---@class LDBlowtorch : Weapon
---@field GetToolPhase fun(self: LDBlowtorch): integer
---@field EndToolStroke fun(self: LDBlowtorch, state: integer, now: number)
---@field CanOperate fun(self: LDBlowtorch, owner: Entity): boolean
---@field SetToolCycleStart fun(self: LDBlowtorch, time: number)
---@field SetToolState fun(self: LDBlowtorch, state: integer, now: number)
---@field GetToolProfile fun(self: LDBlowtorch): table
---@field GetRenderedToolTip fun(self: LDBlowtorch, point: Vector, pose: table, tip: Vector?): Vector
---@field GetToolContact fun(self: LDBlowtorch, owner: Player, profile: table): boolean, TraceResult?
---@field SetToolContact fun(self: LDBlowtorch, trace: TraceResult?)
---@field GetAnimLockTime fun(self: LDBlowtorch): number
---@field GetHolsterTime fun(self: LDBlowtorch): number
---@field StopWeld fun(self: LDBlowtorch)
---@field ShowWeldStatus fun(self: LDBlowtorch, message: string, failed: boolean)
---@field UpdateWeld fun(self: LDBlowtorch, initialTrace: TraceResult?)

SWEP.Base = "weapon_new_tool_welder"
SWEP.PrintName = "Chalumeau"
SWEP.Category = "LD"
SWEP.Instructions = "Gardez un battant en joue pendant 3 secondes. Clic gauche pour verrouiller les battants, clic droit pour les déverrouiller et les ouvrir."
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.Weight = 3
SWEP.Slot = 4
SWEP.SlotPos = 4
SWEP.DrawCrosshair = true

SWEP.Primary = SWEP.Primary or {}
SWEP.Primary.Automatic = false
SWEP.Secondary = SWEP.Secondary or {}
SWEP.Secondary.Automatic = false

-- Verrouille les battants ciblés côté serveur. Aucun paramètre ni retour.
function SWEP:PrimaryAttack()
    if SERVER then self:StartWeld("Lock") end
end

-- Déverrouille et ouvre les battants ciblés côté serveur. Aucun paramètre ni retour.
function SWEP:SecondaryAttack()
    if SERVER then self:StartWeld("Unlock") end
end

if CLIENT then
    local mouseNames = {MOUSE1 = "Clic gauche", MOUSE2 = "Clic droit"}
    local flameBeam = Material("sprites/physbeam")
    local flameGlow = Material("sprites/light_glow02_add")
    local flameBase = Color(255, 65, 34, 164)
    local flameFocus = Color(255, 28, 12, 189)
    local flameTail = Color(250, 54, 22, 128)
    local flameFade = Color(244, 46, 16, 62)
    local flameTip = Color(240, 40, 14, 0)
    local coreBase = Color(255, 127, 62, 180)
    local coreFocus = Color(255, 186, 104, 239)
    local coreTail = Color(255, 96, 46, 7)
    local halo = Color(255, 54, 23, 108)

    -- Dessine la flamme rouge et transmet le contact aux effets du welder.
    -- Reçoit la position (Vector), la pose (table) et la buse de secours (Vector facultatif).
    function SWEP:DrawToolTip(point, pose, tip)
        ---@cast self LDBlowtorch
        if pose.state ~= toolPhase.work and not (pose.state == toolPhase.start and pose.weight > 0.5) then
            self.ToolWorkingEnd = nil
            return
        end

        local direction = self:GetToolProfile().aimAxis * 1
        direction:Rotate(pose.ang)
        local nozzle = self:GetRenderedToolTip(point, pose, tip)
        if pose.contact then
            local aimed = (pose.contact - nozzle):GetNormalized()
            if aimed:Dot(direction) > 0.87 then
                direction = LerpVector(0.62, direction, aimed):GetNormalized()
            end
        end

        local now = CurTime()
        local endPose = {point = nozzle, direction = direction, up = pose.ang:Up(), time = now, normal = pose.normal}
        if not render.GetRenderTarget() then self.ToolWorkingEnd = endPose end

        local length = 10.6 * (Lerp(pose.weight, 0.57, 1) + math.sin(now * 37) * 0.028)
        local trace = util.TraceLine({start = nozzle, endpos = nozzle + direction * length,
            filter = {self:GetOwner(), self}, mask = MASK_SOLID})
        if trace.StartSolid then return end
        if trace.Hit then
            length = length * trace.Fraction
            local hit = trace.Entity
            if not trace.HitSky and not (IsValid(hit) and (hit:IsPlayer() or hit:IsNPC() or hit:IsNextBot())) then
                endPose.jetHit = trace
            end
        end
        endPose.span = length
        if length < 0.05 then return end

        local scale = Lerp(pose.weight, 0.53, 1) * (1 + math.sin(now * 53) * 0.095)
        local focus = nozzle + direction * (length * 0.24)
        render.SetMaterial(flameBeam)
        render.StartBeam(5)
        render.AddBeam(nozzle, 0.34, 0, flameBase)
        render.AddBeam(focus, 1.32 * scale, 0.24, flameFocus)
        render.AddBeam(nozzle + direction * (length * 0.65), 0.79 * scale, 0.65, flameTail)
        render.AddBeam(nozzle + direction * (length * 0.88), 0.39 * scale, 0.88, flameFade)
        render.AddBeam(nozzle + direction * length, 0.045, 1, flameTip)
        render.EndBeam()
        render.StartBeam(3)
        render.AddBeam(nozzle, 0.30, 0, coreBase)
        render.AddBeam(nozzle + direction * (length * 0.16), 0.49 * scale, 0.34, coreFocus)
        render.AddBeam(nozzle + direction * (length * 0.47), 0.035, 1, coreTail)
        render.EndBeam()
        render.SetMaterial(flameGlow)
        render.DrawSprite(focus, 2.55 * scale, 2.55 * scale, halo)
    end

    -- Renvoie le nom affiché de la touche associée à une commande (string -> string).
    local function BoundKey(command)
        local binding = input.LookupBinding(command)
        if not binding then return "Touche non assignée" end
        local key = string.upper(binding)
        return mouseNames[key] or key
    end

    -- Affiche les commandes, la progression et le résultat. Aucun paramètre ni retour.
    function SWEP:DrawHUD()
        if not LDUI or not LDUI.PaintBevel then return end

        local S, C = LDUI.S, LDUI.C
        local w, h = S(390), S(119)
        local x, y = (ScrW() - w) * 0.5, ScrH() - h - S(24)
        local now = CurTime()
        local remaining = self:GetNWFloat(weldEndKey) - now
        local status, accent = "Visez une porte ou son lecteur SCP.", C.muted
        local progress = 0
        if remaining > 0 then
            progress = math.Clamp(1 - remaining / weldDuration, 0, 1)
            status = string.format("Soudage en cours · %d %%", math.floor(progress * 100))
            accent = C.gold
        elseif self:GetNWFloat(statusEndKey) > now then
            status = self:GetNWString(statusKey)
            accent = self:GetNWBool(statusErrorKey) and C.err or C.ok
        end

        LDUI.PaintBevel(x, y, w, h, S(8), C.surface, C.border)
        local left = x + S(16)
        local contentWidth = w - S(32)
        local statusFont = "LD.HUD.Subhead"
        draw.SimpleText(LDUI.Truncate(status, statusFont, contentWidth), statusFont, left, y + S(12), accent)
        surface.SetDrawColor(C.inset)
        surface.DrawRect(left, y + S(41), contentWidth, S(4))
        if progress > 0 then
            surface.SetDrawColor(accent)
            surface.DrawRect(left, y + S(41), contentWidth * progress, S(4))
        end
        draw.SimpleText(BoundKey("+attack") .. " · Verrouiller", "LD.HUD.Body", left, y + S(56), C.text)
        draw.SimpleText(BoundKey("+attack2") .. " · Déverrouiller et ouvrir", "LD.HUD.Body", left, y + S(77), C.text)
        draw.SimpleText("Gardez la cible en joue pendant 3 secondes.", "LD.HUD.Caption", left, y + S(100), C.muted)
    end
end

if CLIENT then return end

resource.AddFile("models/new_tools/detailed/gas_torch.mdl")
resource.AddFile("models/new_tools/engineering/gas_torch.mdl")
for _, material in ipairs({
    "new_tools/detailed/torch_cartridge",
    "new_tools/detailed/tool_parts",
    "new_tools/engineering/gas_torch",
}) do
    resource.AddFile("materials/" .. material .. ".vmt")
    resource.AddFile("materials/" .. material .. ".vtf")
end
for _, soundFile in ipairs(file.Find("sound/new_tools/foley/welder/*.wav", "GAME")) do
    resource.AddFile("sound/new_tools/foley/welder/" .. soundFile)
end

local reach = 75
local legacyReach = 35
local partnerRadius = 80
local retryDelay = 0.35
local activeDoors = {}
local hullExtent = Vector(8, 8, 8)
local doorClasses = {
    func_door = true,
    func_door_rotating = true,
    prop_door_rotating = true,
}

-- Indique si l'entité accepte les commandes de porte (Entity -> boolean).
local function IsWeldDoor(ent)
    return IsValid(ent) and doorClasses[ent:GetClass()] == true
end

-- Renvoie le lecteur ou l'accès configuré dans SCP Keycards (Entity -> Entity ou nil).
local function GetSCPAccess(ent)
    if SCPKC and SCPKC.GetGateAccessEntity then return SCPKC.GetGateAccessEntity(ent) end
end

-- Remonte de l'habillage visible au battant mobile (Entity -> Entity ou nil).
local function ResolveWeldTarget(ent)
    for _ = 1, 5 do
        if not IsValid(ent) then return end
        if IsWeldDoor(ent) or IsValid(GetSCPAccess(ent)) then return ent end
        ent = ent:GetParent()
    end
end

-- Trace le viseur, puis cherche les battants proches comme le SWEP d'origine.
-- Reçoit le joueur et, pendant le soudage, les battants déjà retenus (Player, table? -> TraceResult).
local function TraceDoor(owner, weldDoors)
    local start = owner:GetShootPos()
    local aim = owner:GetAimVector()
    local data = {
        start = start,
        endpos = start + aim * reach,
        filter = owner,
        mask = MASK_SHOT_HULL,
    }
    local trace = util.TraceLine(data)
    local target = ResolveWeldTarget(trace.Entity)
    if target then
        trace.Entity = target
        return trace
    end

    data.mins = -hullExtent
    data.maxs = hullExtent
    local hullTrace = util.TraceHull(data)
    target = ResolveWeldTarget(hullTrace.Entity)
    if target then
        hullTrace.Entity = target
        return hullTrace
    end

    -- En 2021, la recherche partait de l'impact à 35 unités, même si le rayon ne touchait rien.
    local nearbyTrace = util.TraceLine({
        start = start,
        endpos = start + aim * legacyReach,
        filter = owner,
    })
    local hitPos = nearbyTrace.HitPos
    local candidates = weldDoors or ents.FindInSphere(hitPos, partnerRadius)
    local nearest
    local nearestDistance = partnerRadius ^ 2
    for _, door in ipairs(candidates) do
        if IsWeldDoor(door) then
            local distance = door:NearestPoint(hitPos):DistToSqr(hitPos)
            if distance <= nearestDistance then
                nearest = door
                nearestDistance = distance
            end
        end
    end
    if nearest then
        nearbyTrace.Entity = nearest
        return nearbyTrace
    end

    return trace
end

-- Retient au plus deux battants du même accès près du point visé (TraceResult -> table).
local function FindWeldDoors(trace)
    local target = trace.Entity
    local targetIsDoor = IsWeldDoor(target)
    local access = GetSCPAccess(target)
    local hasAccess = IsValid(access)
    if not targetIsDoor and not hasAccess then return {} end

    local twin = hasAccess and SCPKC.GetTwinEntity and SCPKC.GetTwinEntity(access)
    local neighbors = {}
    for _, candidate in ipairs(ents.FindInSphere(trace.HitPos, partnerRadius)) do
        if IsWeldDoor(candidate) and candidate ~= target then
            local candidateAccess = GetSCPAccess(candidate)
            local sameAccess = hasAccess and (candidateAccess == access or (IsValid(twin) and candidateAccess == twin))
            local sameUnprotectedType = not hasAccess and not IsValid(candidateAccess)
                and candidate:GetClass() == target:GetClass()
            if sameAccess or sameUnprotectedType then
                neighbors[#neighbors + 1] = {
                    door = candidate,
                    distance = candidate:NearestPoint(trace.HitPos):DistToSqr(trace.HitPos),
                }
            end
        end
    end

    table.sort(neighbors, function(a, b) return a.distance < b.distance end)
    local doors = {}
    if targetIsDoor then doors[1] = target end
    for i = 1, math.min(2 - #doors, #neighbors) do
        doors[#doors + 1] = neighbors[i].door
    end
    return doors
end

-- Retourne le premier motif de refus pour les battants (table -> string?).
local function CheckAccess(doors)
    for _, door in ipairs(doors) do
        if not IsWeldDoor(door) then return "Un des battants est indisponible." end
        if SCPKC and SCPKC.CanUseBlowtorch then
            local allowed, level = SCPKC.CanUseBlowtorch(door)
            if not allowed then
                return string.format("Niveau SCP %d : soudage interdit.", level)
            end
        elseif IsValid(GetSCPAccess(door)) then
            return "Contrôle d'accès SCP indisponible."
        end
    end
end

-- Affiche le résultat au porteur (string, boolean). Aucun retour.
function SWEP:ShowWeldStatus(message, failed)
    self:SetNWString(statusKey, message)
    self:SetNWBool(statusErrorKey, failed)
    self:SetNWFloat(statusEndKey, CurTime() + 4)
    if failed then self:EmitSound("buttons/button10.wav", 60) end
end

-- Libère les battants et supprime le minuteur du cycle (table). Aucun retour.
local function ReleaseWeld(weld)
    for _, door in ipairs(weld.doors) do
        if activeDoors[door] == weld then activeDoors[door] = nil end
    end
    timer.Remove(weld.timerName)
end

-- Met fin au soudage en cours. Aucun paramètre ni retour.
function SWEP:StopWeld()
    ---@cast self LDBlowtorch
    local weld = self.Weld
    if not weld then return end

    self.Weld = nil
    ReleaseWeld(weld)
    if not IsValid(self) then return end

    self:SetNWFloat(weldEndKey, 0)
    local phase = self:GetToolPhase()
    if phase == toolPhase.start or phase == toolPhase.work then
        self:EndToolStroke(toolPhase.stop, CurTime())
    end
end

-- Revalide la cible et traite le cycle (TraceResult initial facultatif). Aucun retour.
function SWEP:UpdateWeld(initialTrace)
    ---@cast self LDBlowtorch
    local weld = self.Weld
    if not weld then return end
    local owner = weld.owner
    if self:GetOwner() ~= owner or not self:CanOperate(owner) then
        self:StopWeld()
        return
    end

    local now = CurTime()
    local trace = initialTrace or TraceDoor(owner, weld.doors)
    local canContinue = IsValid(trace.Entity) and (trace.Entity == weld.target or activeDoors[trace.Entity] == weld)
    if not canContinue or now >= weld.finishAt then
        self:StopWeld()
        self:SetNextPrimaryFire(now + retryDelay)
        self:SetNextSecondaryFire(now + retryDelay)
        if not canContinue then
            self:ShowWeldStatus("Soudage interrompu. Cible perdue.", true)
            return
        end
        local refusal = CheckAccess(weld.doors)
        if refusal then
            self:ShowWeldStatus(refusal, true)
            return
        end

        for _, door in ipairs(weld.doors) do
            if IsValid(door) then
                door:Fire(weld.input, "", 0, owner, self)
                if weld.input == "Unlock" then door:Fire("Open", "", 0.05, owner, self) end
            end
        end
        local status = weld.input == "Unlock" and "Dessoudage terminé." or "Soudage terminé."
        self:ShowWeldStatus(status, false)
        return
    end

    if self:GetToolPhase() == toolPhase.start then
        if now < self.ToolNextCheck then return end
        self:SetToolCycleStart(now)
        self:SetToolState(toolPhase.work, now)
    end
    local _, contact = self:GetToolContact(owner, self:GetToolProfile())
    self:SetToolContact(contact)
end

-- Lance un cycle sur un ou deux battants (string "Lock" ou "Unlock"). Aucun retour.
function SWEP:StartWeld(input)
    ---@cast self LDBlowtorch
    local owner = self:GetOwner()
    if not self:CanOperate(owner) then return end
    if self.Weld then
        if timer.Exists(self.Weld.timerName) then return end
        self:StopWeld()
    end

    local now = CurTime()
    if self:GetToolPhase() ~= toolPhase.idle or self:GetHolsterTime() ~= 0 or self:GetAnimLockTime() > now then return end
    self:SetNextPrimaryFire(now + retryDelay)
    self:SetNextSecondaryFire(now + retryDelay)

    local trace = TraceDoor(owner)
    local doors = FindWeldDoors(trace)
    if #doors == 0 then
        local message = "Aucune cible à portée (75 unités)."
        if IsValid(GetSCPAccess(trace.Entity)) then
            message = "Aucun battant proche lié à ce lecteur."
        elseif trace.Hit then
            message = "Aucune porte reconnue au point visé."
        end
        self:ShowWeldStatus(message, true)
        return
    end
    local refusal = CheckAccess(doors)
    if refusal then
        self:ShowWeldStatus(refusal, true)
        return
    end
    for _, door in ipairs(doors) do
        if activeDoors[door] then
            self:ShowWeldStatus("Un des battants est déjà en cours de soudage.", true)
            return
        end
    end

    weapons.GetStored("weapon_new_tool_base").PrimaryAttack(self)
    if self:GetToolPhase() ~= toolPhase.start then return end

    local weld = {
        owner = owner,
        doors = doors,
        target = trace.Entity,
        input = input,
        timerName = "LD_Misc.Blowtorch." .. self:EntIndex(),
        finishAt = now + weldDuration,
    }
    self.Weld = weld
    for _, door in ipairs(doors) do
        activeDoors[door] = weld
    end
    self:SetNextPrimaryFire(weld.finishAt)
    self:SetNextSecondaryFire(weld.finishAt)
    timer.Create(weld.timerName, 0.06, 0, function()
        if not IsValid(self) then
            ReleaseWeld(weld)
            return
        end
        self:UpdateWeld()
    end)
    self:SetNWFloat(weldEndKey, weld.finishAt)
    self:SetNWFloat(statusEndKey, 0)
    self:UpdateWeld(trace)
end

-- Laisse le minuteur piloter la flamme pendant le cycle déclenché par un clic.
-- Aucun paramètre ni retour.
function SWEP:Think()
    if self.Weld then
        weapons.GetStored("arc9_base").Think(self)
        return
    end
    weapons.GetStored("weapon_new_tool_base").Think(self)
end

-- Interrompt le soudage au rangement (Weapon suivant). Retourne la décision d'ARC9.
function SWEP:Holster(nextWeapon)
    ---@cast self LDBlowtorch
    local result = weapons.GetStored("weapon_new_tool_base").Holster(self, nextWeapon)
    if result or self:GetHolsterTime() > CurTime() then self:StopWeld() end
    return result
end

-- Interrompt le soudage lorsque l'arme est lâchée. Aucun paramètre ni retour.
function SWEP:OnDrop()
    self:StopWeld()
    weapons.GetStored("weapon_new_tool_base").OnDrop(self)
end

-- Interrompt le soudage au changement de porteur. Aucun paramètre ni retour.
function SWEP:OwnerChanged()
    self:StopWeld()
    weapons.GetStored("weapon_new_tool_base").OwnerChanged(self)
end

-- Interrompt le soudage à la suppression de l'arme. Aucun paramètre ni retour.
function SWEP:OnRemove()
    self:StopWeld()
    weapons.GetStored("weapon_new_tool_base").OnRemove(self)
end

