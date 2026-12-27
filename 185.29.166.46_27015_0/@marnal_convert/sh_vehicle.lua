-- oink.industries
-- lua source: @marnal_convert/sh_vehicle.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local vehicleRuntime = MarnalConvert
function ENT:OnSetupDataTables()
self:AddDT("Entity", "GunnerSeat")
if self.MarnalConfig.rotors then
self:AddDT("Bool", "MarnalMainRotorDestroyed")
self:AddDT("Bool", "MarnalTailRotorDestroyed")
end

if self.MarnalConfig.turret then self:AddDT("Angle", "MarnalTurretAim") end
if self.MarnalConfig.loadouts then
self:AddDT("Int", "Loadout", {
KeyName = "loadout",
Edit = {
type = "Int",
order = 4,
min = 1,
max = #self.MarnalConfig.loadouts,
category = "Armement",
}
})

if SERVER then self:SetLoadout(1) end
end
end

function ENT:InitWeapons()
local data = self.MarnalConfig
local loadout = data.loadouts and data.loadouts[self.GetLoadout and self:GetLoadout() or 1]
for _, config in ipairs(loadout and loadout.weapons or data.weapons or {}) do
local weapon = {}
weapon.Ammo = config.ammo
weapon.Delay = config.delay
weapon.HeatRateUp = config.heat or 0
weapon.HeatRateDown = 0.5
weapon.Icon = Material(MarnalPackChemins.Material(config.kind == "gun" and "lvs/weapons/mg.png" or "lvs/weapons/missile.png"))
weapon.Attack = function(controller) vehicleRuntime.Fire(self, controller, config) end
if data.rotors and config.kind == "gun" then MarnalHeliGun.Configure(weapon, self, config) end
self:AddWeapon(weapon, config.seat or 1)
end
end

