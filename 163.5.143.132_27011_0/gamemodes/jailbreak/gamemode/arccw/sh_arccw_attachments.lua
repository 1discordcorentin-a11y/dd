-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/arccw/sh_arccw_attachments.lua
-- Simplified ArcCW customization (Pavlov-like).
-- Each weapon keeps a few slots with a short attachment list; every other slot
-- is hidden and every other attachment is rejected. The addon files are untouched:
-- we only patch the registered weapon tables once everything is loaded.

local RED_DOT = "uc_optic_micro_t1"
local HOLO    = "uc_optic_eotech553"
local ACOG    = "uc_optic_acog"
local LP_DOT  = "uc_optic_leupold_dppro" -- low profile red dot for pistols
local SUPP    = "uc_muzzle_supp_tac"
local GRIPS   = { "uc_grip_kacvfg", "uc_grip_handstop" }
local PISTOL_STOCK = "uc_stock_pistol"

-- class -> { [slot PrintName] = { attachments } }
-- rename = optional new PrintName shown in the menu.
-- This table is the only source of truth: what is listed here is sold / looted as compatible AND accepted by the
-- weapon (see OpenCompatibility below). Check it in game with jb_arccw_check (weapon in hand).
JailBreak.ArcCWLoadouts = {
    arccw_ur_ak = {
        Optic       = { HOLO, RED_DOT, ACOG },
        Muzzle      = { "uc_muzzle_supp_pbs1" },
        Underbarrel = GRIPS,
        Stock       = { "ur_ak_stock_ak74m", "ur_ak_stock_aks" }, -- the pack disabled ur_ak_stock_skeletal
    },
    arccw_ur_g3 = {
        Optic       = { HOLO, RED_DOT, ACOG },
        Muzzle      = { SUPP },
        Underbarrel = GRIPS,
        Stock       = { "ur_g3_stock_collapsible", "ur_g3_stock_psg" },
    },
    arccw_ur_mp5 = {
        Optic       = { HOLO, RED_DOT, ACOG },
        Muzzle      = { SUPP },
        Underbarrel = GRIPS,
        Stock       = { "ur_mp5_stock_a3", "ur_mp5_stock_pdw" },
    },
    arccw_ur_aw = {
        Optic       = { "jb_optic_sniper", ACOG, addSlot = "jb_sniper" },
        Muzzle      = { SUPP },
        Underbarrel = GRIPS,
        Stock       = { "ur_aw_stock_fixed", "ur_aw_stock_at" },
    },
    arccw_ur_spas12 = {
        Optic       = { HOLO, RED_DOT },
        Muzzle      = { "uc_muzzle_supp_salvo" },
        Underbarrel = GRIPS,
        Stock       = { "ur_spas12_stock_full", "ur_spas12_stock_none" }, -- the folded one blocks every optic
    },
    arccw_ur_db = { -- no optic slot on this weapon
        Stock       = { "ur_dbs_stock_sawedoff" },
    },
    arccw_ur_deagle = {
        Optic       = { LP_DOT, ACOG },
        -- The pack ships this slot hidden and integral: unlock = shown and usable.
        Muzzle      = { SUPP, unlock = true },
        Stock       = { PISTOL_STOCK },
    },
    arccw_ur_m1911 = {
        Optic       = { LP_DOT },
        Muzzle      = { SUPP },
        Stock       = { PISTOL_STOCK },
    },
    arccw_ur_329 = {
        Optic       = { LP_DOT },
        -- The revolver's first "Grip" slot also takes stocks; the second one is hidden.
        Grip        = { PISTOL_STOCK, rename = "Stock" },
    },
}

local function warn(msg)
    MsgC(Color(255, 90, 95), "[JailBreak ArcCW] ", color_white, msg, "\n")
end

-- Patches one weapon table (the registered one, or a live weapon's own copy).
local function patchTable(class, tbl, loadout, verbose)
    if not tbl or not istable(tbl.Attachments) then
        if verbose then warn("weapon not found: " .. class) end
        return false
    end

    local allowed, seen = {}, {}
    for i, slot in pairs(tbl.Attachments) do
        if not istable(slot) or i == "BaseClass" then continue end
        -- Defaults stay valid even in hidden slots, or ArcCW would strip them.
        if slot.Installed then allowed[slot.Installed] = true end

        local name = slot.JBOrigName or slot.PrintName
        local list = name and loadout[name]
        if list and not seen[name] then
            seen[name] = true
            slot.JBOrigName = name
            slot.Hidden = false
            if list.rename then slot.PrintName = list.rename end
            if list.unlock then slot.Integral = nil end
            if list.addSlot then
                if not istable(slot.Slot) then slot.Slot = { slot.Slot } end
                if not table.HasValue(slot.Slot, list.addSlot) then table.insert(slot.Slot, list.addSlot) end
            end
            for _, att in ipairs(list) do
                if ArcCW.AttachmentTable[att] then
                    allowed[att] = true
                elseif verbose then
                    warn(class .. ": unknown attachment " .. att)
                end
            end
        else
            slot.Hidden = true
        end
    end

    if verbose then
        for name in pairs(loadout) do
            if name ~= "rename" and not seen[name] then warn(class .. ": no slot named " .. name) end
        end
    end

    -- Own table: the base class shares one RejectAttachments with every gun.
    local reject = {}
    for att in pairs(ArcCW.AttachmentTable) do
        if not allowed[att] then reject[att] = true end
    end
    tbl.RejectAttachments = reject
    return true
end

-- 8x sniper scope: the packs have nothing above 4x on a standard rail, so this is
-- the ACOG body with a stronger zoom and the PSG1 reticle (Urban Renewal pack).
local function RegisterSniperScope()
    if ArcCW.AttachmentTable["jb_optic_sniper"] then return end
    local base = ArcCW.AttachmentTable[ACOG]
    if not base or not UC_HalfScope then
        warn("cannot build jb_optic_sniper (ACOG or UC_HalfScope missing)")
        return
    end

    local att = table.Copy(base)
    att.PrintName = "Lunette de précision (8x)"
    att.AbbrevName = "Lunette (8x)"
    att.Description = "Lunette longue portée réservée au fusil de précision."
    att.Slot = { "jb_sniper" }
    att.DoNotRegister = true -- no spawnable attachment entity
    att.Mult_SightedSpeedMult = 0.6
    local sight = att.AdditionalSights and att.AdditionalSights[1]
    if sight and sight.HolosightData then
        sight.HolosightData.HolosightMagnification = UC_HalfScope(8)
        sight.HolosightData.HolosightReticle = Material("hud/scopes/psg1_reticle.png", "smooth")
    end
    -- Same code on server and client, so both give it the same network id.
    ArcCW.LoadAttachmentType(att, "jb_optic_sniper")
    ArcCW.AttachmentBits = nil       -- id count changed
    ArcCW.AttachmentCachedLists = {}
end

-- The packs also restrict some attachments by calibre (att.Hook_Compatible): the tactical suppressor only accepts
-- rifle ammo, so the MP5, the 1911 and the Deagle refused it although the filter lists it (user report 2026-12-21).
-- For the weapons that list the attachment our filter decides; the pack rule stays for every other weapon.
local function ListedFor(class, att)
    for _, list in pairs(JailBreak.ArcCWLoadouts[class] or {}) do
        if table.HasValue(list, att) then return true end
    end
    return false
end

local function OpenCompatibility()
    local names = JailBreak.Dealer and JailBreak.Dealer.ById or {}
    for _, loadout in pairs(JailBreak.ArcCWLoadouts) do
        for _, list in pairs(loadout) do
            for _, att in ipairs(list) do
                local tbl = ArcCW.AttachmentTable[att]
                if not tbl then continue end

                if tbl.Hook_Compatible and not tbl.JBPackCompatible then tbl.JBPackCompatible = tbl.Hook_Compatible end
                local pack = tbl.JBPackCompatible
                if pack then
                    tbl.Hook_Compatible = function(wep, data)
                        local class = wep.GetClass and wep:GetClass() or wep.ClassName
                        -- nil, not true: true would also accept it in the weapon's other slots
                        if ListedFor(class, att) then return nil end
                        return pack(wep, data)
                    end
                end

                -- "Exclusive to medium caliber firearms" is not true any more
                if istable(tbl.Desc_Neutrals) then
                    local keep = {}
                    for _, line in ipairs(tbl.Desc_Neutrals) do
                        if not string.StartWith(line, "uc.exclusive") then keep[#keep + 1] = line end
                    end
                    tbl.Desc_Neutrals = keep
                end

                -- Same name in the customize menu, on the floor and at the dealer
                local name = names[att] and names[att].name
                if name then tbl.PrintName, tbl.AbbrevName = name, name end
            end
        end
    end
end

function JailBreak:ApplyArcCWLoadouts()
    if not ArcCW or not ArcCW.AttachmentTable then
        warn("ArcCW is not loaded")
        return
    end
    RegisterSniperScope()
    OpenCompatibility()

    local count = 0
    for class, loadout in pairs(self.ArcCWLoadouts) do
        if patchTable(class, weapons.GetStored(class), loadout, true) then count = count + 1 end
    end
    -- Weapons that already exist keep their own copy of the tables.
    for _, wep in ipairs(ents.GetAll()) do
        local loadout = wep:IsWeapon() and self.ArcCWLoadouts[wep:GetClass()]
        if loadout then patchTable(wep:GetClass(), wep:GetTable(), loadout) end
    end
    MsgC(Color(124, 214, 82), "[JailBreak ArcCW] ", color_white, "filter applied to " .. count .. " weapons\n")
end

-- Every new weapon is patched too, whatever the load order was.
JailBreak.AddHook("OnEntityCreated", function(self, ent)
    timer.Simple(0, function()
        if not IsValid(ent) or not ent:IsWeapon() or not ArcCW then return end
        local loadout = self.ArcCWLoadouts[ent:GetClass()]
        if loadout then patchTable(ent:GetClass(), ent:GetTable(), loadout) end
    end)
end, "ArcCWLoadouts_Ent")

JailBreak.AddHook("InitPostEntity", function(self) self:ApplyArcCWLoadouts() end, "ArcCWLoadouts")
-- Lua refresh: weapons are already registered.
if ArcCW and weapons.GetStored("arccw_ur_ak") then JailBreak:ApplyArcCWLoadouts() end

if CLIENT then
    -- Prints what the customize menu should show for the held weapon.
    concommand.Add("jb_arccw_check", function(ply)
        local wep = IsValid(ply) and ply:GetActiveWeapon()
        if not IsValid(wep) or not wep.Attachments then print("Hold an ArcCW weapon.") return end
        print("== " .. wep:GetClass() .. " (in filter: " .. tostring(JailBreak.ArcCWLoadouts[wep:GetClass()] ~= nil) .. ")")
        for i, slot in pairs(wep.Attachments) do
            if istable(slot) and slot.PrintName and i ~= "BaseClass" then
                local n = #ArcCW:GetAttsForSlot(slot.Slot, wep)
                print(string.format("  #%s %-18s hidden=%s  options=%d", tostring(i), slot.PrintName, tostring(slot.Hidden), n))
            end
        end
        -- Every attachment of the filter must be accepted by its slot
        for name, list in pairs(JailBreak.ArcCWLoadouts[wep:GetClass()] or {}) do
            for _, att in ipairs(list) do
                local ok = false
                for i, slot in pairs(wep.Attachments) do
                    if istable(slot) and i ~= "BaseClass" and (slot.JBOrigName or slot.PrintName) == name and not slot.Hidden then
                        ok = ok or ArcCW:SlotAcceptsAtt(slot.Slot, wep, att)
                    end
                end
                print(string.format("  %s %s: %s", ok and "OK     " or "REFUSED", name, att))
            end
        end
    end)
end

