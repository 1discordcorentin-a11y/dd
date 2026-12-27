-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/warehouse/sh_warehouse.lua
-- Warehouse crates: the safe money farm of the escaped players (user choice 2026-12-19).
-- An escaped player takes a crate on a shelf (E), carries it to a dock and delivers it (E) for money.
-- Shelves ("Étagère") and docks ("Quai") are placed with the map edit mode (!jbedit, gamemode/mapedit).
-- Guards never leave the prison (user rule), so nothing here protects the players: the place is safe by design.
JailBreak.Warehouse = {
    value = 300,              -- $ for a crate (user 2026-12-26: 40 was too slow to farm)
    sealedValue = 1000,       -- $ for a sealed crate (same idea as the gold ingot of the mine)
    sealedChance = 1 / 30,    -- chance that a crate appearing on a shelf is sealed
    model = "models/props_junk/wood_crate001a.mdl",
    sealedColor = Color(245, 197, 66), -- theme "warning"
    dockModel = "models/props_junk/wood_pallet001a.mdl",
    useRange = 100,           -- units: how close to the crate to take it
    dockRadius = 120,         -- units: how close to a dock to deliver
    speedMul = 0.75,          -- walking speed while carrying
    dropReturn = 15,          -- seconds a dropped crate stays on the floor (any escaped can take it back with E),
                              -- then it despawns and goes back to its shelf (user 2026-12-19)
}

function JailBreak:CarriesCrate(ply)
    return IsValid(ply) and ply:GetNW2Bool("jb_crate", false)
end

-- ply = who carries it: the docker class is paid more (classes/sh_classes.lua)
function JailBreak:CrateValue(sealed, ply)
    return math.Round((sealed and self.Warehouse.sealedValue or self.Warehouse.value) * (self.ClassCrateMul and self:ClassCrateMul(ply) or 1))
end

-- Slower while carrying (shared: predicted on the client)
JailBreak.AddHook("SetupMove", function(self, ply, mv)
    if not self:CarriesCrate(ply) then return end
    local mul = self.Warehouse.speedMul
    mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * mul)
    mv:SetMaxSpeed(mv:GetMaxSpeed() * mul)
end, "Warehouse_Slow")

-- Hands busy: no weapon switch, no attack
JailBreak.AddHook("PlayerSwitchWeapon", function(self, ply)
    if self:CarriesCrate(ply) then return true end
end, "Warehouse_NoSwitch")

JailBreak.AddHook("StartCommand", function(self, ply, cmd)
    if not self:CarriesCrate(ply) then return end
    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
    cmd:RemoveKey(IN_RELOAD)
end, "Warehouse_NoAttack")

