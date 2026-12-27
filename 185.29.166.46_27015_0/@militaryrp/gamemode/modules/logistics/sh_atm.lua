-- oink.industries
-- lua source: @militaryrp/gamemode/modules/logistics/sh_atm.lua
local Logistics = ParadoxMRP.Logistics


Logistics.TerminalClass = "marnal_atm"
Logistics.BankTerminalClass = "mrp_ch_atm"
Logistics.TerminalClasses = {}
local bankClasses = {}
for _, faction in ipairs({"", "france", "russie"}) do
local suffix = faction == "" and "" or "_" .. faction
local bankClass = Logistics.BankTerminalClass .. suffix
Logistics.TerminalClasses[Logistics.TerminalClass .. suffix] = faction
Logistics.TerminalClasses[bankClass] = faction
bankClasses[bankClass] = true
end

function Logistics.IsBankTerminal(ent)
return IsValid(ent) and bankClasses[ent:GetClass()] == true
end

local chModel = "models/craphead_scripts/ch_atm/atm.mdl"
local fallbackModel = "models/props_combine/combine_interface001.mdl"

local function freezeModel(ent, path)
if not util.IsValidModel(path) then return false end
ent:SetModel(path)
ent:PhysicsInit(SOLID_VPHYSICS)
ent:SetMoveType(MOVETYPE_VPHYSICS)
ent:SetSolid(SOLID_VPHYSICS)
local physics = ent:GetPhysicsObject()
if not IsValid(physics) then return false end
physics:EnableMotion(false)
return true
end

local function unavailable(ent)
ent.mrpATMUnavailable = true
ErrorNoHalt("[Logistique] Aucun modèle physique disponible pour le terminal.\n")

timer.Simple(0, function() if IsValid(ent) then ent:Remove() end end)
end






local chServer = {}
if SERVER then
function chServer:Initialize()
if not freezeModel(self, chModel) then
if not freezeModel(self, fallbackModel) then return unavailable(self) end

self.mrpCHFallback = true
end
self:SetCollisionGroup(COLLISION_GROUP_NONE)
self:SetUseType(SIMPLE_USE)
self.IsInUse, self.InUseBy = false, nil
self.ActivatedByCard = false
self.RGBLightsEnabled = false
if self.SetIsBeingHacked then
self:SetIsBeingHacked(false)
self:SetIsHackCooldown(false)
self:SetIsEmergencyLockdown(false)
end
self.RPOriginalMass = 1000
end

function chServer:AcceptInput(name, activator)
if name ~= "Use" then return end
if IsValid(activator) and activator:IsPlayer() and Logistics.TerminalFaction(self) ~= nil then
if self.mrpCHFallback then
Logistics.OpenTerminal(activator, self)
else
Logistics.OpenCHBank(activator, self)
end
end
return true
end


function chServer:ParadoxActivate(ply)
self.IsInUse, self.InUseBy = true, ply
self:SetBodygroup(1, 1)
CH_ATM.ChangeATMColor(self, CH_ATM.Config.ActiveColor, 0)
net.Start("CH_ATM_Net_ATMInUseBy")
net.WriteEntity(self)
net.WriteBool(true)
net.WriteEntity(ply)
net.Broadcast()
end


function chServer:ParadoxRelease()
if not CH_ATM.Config.EnableInactiveColor then
self:SetBodygroup(1, 0)
else
CH_ATM.ChangeATMColor(self, CH_ATM.Config.InactiveColor, 0)
end
self.IsInUse, self.InUseBy = false, nil
net.Start("CH_ATM_Net_InitializeScreen")
net.WriteEntity(self)
net.Broadcast()
net.Start("CH_ATM_Net_ATMInUseBy")
net.WriteEntity(self)
net.WriteBool(false)
net.WriteEntity(NULL)
net.Broadcast()
end


function chServer:ResetATM()
local user = self.InUseBy
if IsValid(user) and user:IsPlayer() then Logistics.CloseBankSession(user) end
if self.IsInUse or self.InUseBy ~= nil then self:ParadoxRelease() end
end


function chServer:CheckForFee() end
end



local spawnmenuCategory = "Military RP · Banque"
local spawnmenuNames = {
france = "Distributeur bancaire (France)",
russie = "Distributeur bancaire (Russie)",
}

local function spawnmenuFields(atm, class)
local name = bankClasses[class] and spawnmenuNames[Logistics.TerminalClasses[class]]
if not name then return end
atm.PrintName, atm.Category = name, spawnmenuCategory
atm.Spawnable, atm.AdminSpawnable, atm.AdminOnly = true, true, true
end

function Logistics.IsSpawnmenuBankClass(class)
return bankClasses[class] == true and spawnmenuNames[Logistics.TerminalClasses[class]] ~= nil
end

local function registerCHBank(class)
local atm = {
Type = "anim", Base = "ch_atm", PrintName = "Distributeur bancaire", Category = "Military RP",
Spawnable = false, AdminSpawnable = false, AdminOnly = true, DoNotDuplicate = true,
mrpCHBank = true,
}
spawnmenuFields(atm, class)
if SERVER then
for name, method in pairs(chServer) do atm[name] = method end
end
scripted_ents.Register(atm, class)
end

for class in pairs(Logistics.TerminalClasses) do
if bankClasses[class] and CH_ATM then
registerCHBank(class)
continue
end
local atm = {
Type = "anim", Base = "base_anim",
PrintName = bankClasses[class] and "Distributeur bancaire" or "ATM militaire",
Spawnable = false, AdminOnly = true, DoNotDuplicate = true,
}
spawnmenuFields(atm, class)
if SERVER then
function atm:Initialize()
if not freezeModel(self, chModel) and not freezeModel(self, fallbackModel) then
return unavailable(self)
end
self:SetUseType(SIMPLE_USE)
end

function atm:Use(ply)
if not IsValid(ply) or not ply:IsPlayer() or Logistics.TerminalFaction(self) == nil then return end
Logistics.OpenTerminal(ply, self)
end
else
function atm:Draw() self:DrawModel() end
end
scripted_ents.Register(atm, class)
end

