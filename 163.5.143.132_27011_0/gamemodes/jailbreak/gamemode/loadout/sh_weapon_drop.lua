-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/loadout/sh_weapon_drop.lua
-- Drop the weapon in hand with a key, CS:GO style (user request 2026-12-15). Default key G (cl_weapon_drop.lua).
-- Weapons on the floor are only picked up with E, never by walking over them.
-- Guards may kill a prisoner who picks a weapon up in front of them: that is a server rule, not code.

-- Never dropped: the hands (JBKeep), the guards' repair tool, the pickaxe every prisoner gets at spawn, and the staff's physgun and tool gun (a player must never pick them up).
-- The taser and the handcuffs do fall (user 2026-12-26): anybody can pick the taser up and use it; the
-- handcuffs only work for a guard (user 2026-12-27, weapon_jb_handcuffs, GetBroken).
-- Used by the G key, death (gameplay/sv_death_rules.lua) and the handcuffs (police/sv_police.lua).
JailBreak.NoDropClasses = {
    weapon_jb_hands = true, weapon_jb_repair = true, weapon_jb_pickaxe = true,
    weapon_physgun = true, gmod_tool = true,
}
JailBreak.PickupReach = 100 -- E reach, from the eyes

function JailBreak:CanDropWeapon(wep)
    return IsValid(wep) and not wep.JBKeep and not self.NoDropClasses[wep:GetClass()]
end

local function IsGroundWeapon(ent)
    return IsValid(ent) and ent:IsWeapon() and not IsValid(ent:GetOwner()) and ent:GetNW2Bool("jb_dropped")
end

-- What the player is looking at within E reach, among the entities accepted by test. Small items are hard to aim at, so
-- anything close to the aimed point counts too, unless a wall is in between.
local function Aimed(ply, test)
    local start = ply:EyePos()
    local tr = util.TraceLine({ start = start, endpos = start + ply:GetAimVector() * JailBreak.PickupReach, filter = ply })
    if test(tr.Entity) then return tr.Entity end
    local best, bestDist = nil, 28 * 28
    for _, ent in ipairs(ents.FindInSphere(tr.HitPos, 28)) do
        if test(ent) then
            local center = ent:WorldSpaceCenter()
            local d = center:DistToSqr(tr.HitPos)
            if d < bestDist then
                local wall = util.TraceLine({ start = start, endpos = center, mask = MASK_SOLID_BRUSHONLY })
                if not wall.Hit or wall.HitPos:DistToSqr(center) < 10 * 10 then best, bestDist = ent, d end -- 10: lying in a corner, half in the floor
            end
        end
    end
    return best
end

-- Weapon attachment (jb_attachment): E only as well (user 2026-12-26)
local function IsAttachment(ent) return IsValid(ent) and ent:GetClass() == "jb_attachment" end
local function IsPickup(ent) return IsGroundWeapon(ent) or IsAttachment(ent) end

-- Weapon on the floor or on a wall, or attachment, the player is looking at (shared: server pickup and client hint).
-- One search for both: with a gun lying next to an attachment, E takes the one that is aimed at.
function JailBreak:AimedGroundWeapon(ply)
    local ent = Aimed(ply, IsPickup)
    return IsGroundWeapon(ent) and ent or nil
end
function JailBreak:AimedAttachment(ply)
    local ent = Aimed(ply, IsPickup)
    return IsAttachment(ent) and ent or nil
end

-- Escape tool on the floor that a guard confiscates instead of taking it (user 2026-12-27). Not the ones a guard dropped:
-- no money for throwing his own tool and picking it up. Shared: server pickup and client hint.
function JailBreak:CanSeizeTool(ply, wep)
    return ply:Team() == TEAM_GUARD and self:IsTool(wep:GetClass()) and not wep:GetNW2Bool("jb_guard_tool")
end

-- Placing a weapon by its mesh ---------------------------------------------------------------------------------
-- Box sizes around the anchor of the pack weapons (JailBreak.HolsterAnchors; handguns: anchor = trigger; heavy: middle of
-- the length). Rough on purpose. Also their physics on the floor (sv_weapon_drop.lua).
JailBreak.FloorBoxes = {
    pistol = { Vector(-3, -1.3, -4.5), Vector(6, 1.3, 2), mass = 3 },
    heavy  = { Vector(-17, -1.6, -4), Vector(17, 1.6, 3), mass = 6 },
}

-- Box of the mesh in model units. Not the model bounds: they are wrong on several weapons (taser: 12 units thick).
-- Second value: true for a pack weapon, whose axes are known.
local boxes = {}
function JailBreak:WeaponBox(class)
    local anchor = self.HolsterAnchors and self.HolsterAnchors[class]
    local box = anchor and self.FloorBoxes[self:WeaponKind(class) or ""]
    if box then return anchor + box[1], anchor + box[2], true end
    if not boxes[class] then
        local swep = weapons.Get(class)
        local meshes = swep and (swep.WorldModel or "") ~= "" and util.GetModelMeshes(swep.WorldModel)
        local mins, maxs
        for _, m in ipairs(meshes or {}) do
            for _, v in ipairs(m.triangles or {}) do
                local p = v.pos
                if not mins then mins, maxs = Vector(p), Vector(p) end
                mins:SetUnpacked(math.min(mins.x, p.x), math.min(mins.y, p.y), math.min(mins.z, p.z))
                maxs:SetUnpacked(math.max(maxs.x, p.x), math.max(maxs.y, p.y), math.max(maxs.z, p.z))
            end
        end
        boxes[class] = { mins or Vector(-8, -1, -4), maxs or Vector(8, 1, 4) }
    end
    return boxes[class][1], boxes[class][2], false
end

-- Lays the flat side of a weapon on a surface: normal = out of the surface, along = direction of its length,
-- up = direction of its top. Returns the entity position and angles so that its middle is over pos.
local function Lay(class, pos, normal, along, up)
    local mins, maxs, pack = JailBreak:WeaponBox(class)
    local size, center = maxs - mins, (mins + maxs) / 2
    local thin, long, top = 2, 1, 3 -- pack weapons: x = barrel, y = left, z = top
    if not pack then
        thin = 1
        for i = 2, 3 do if size[i] < size[thin] then thin = i end end
        if thin == 3 then -- a flat thing (handcuffs): the longest side along
            long = size[1] >= size[2] and 1 or 2
            top = 3 - long
        else -- the top stays the top
            long, top = 3 - thin, 3
        end
    end
    local axis = {}
    axis[long], axis[top] = along, up
    if thin == 1 then axis[1] = axis[2]:Cross(axis[3])
    elseif thin == 2 then axis[2] = axis[3]:Cross(axis[1])
    else axis[3] = axis[1]:Cross(axis[2]) end
    local middle = axis[1] * center.x + axis[2] * center.y + axis[3] * center.z
    return pos + normal * (size[thin] / 2 + 0.3) - middle, axis[1]:AngleEx(axis[3])
end

-- On a wall: yaw = where the wall faces, roll = turn against the wall (0 = straight, 180 = upside down)
function JailBreak:WeaponOnWall(class, pos, yaw, roll)
    local ang = Angle(0, yaw, 0)
    local normal, side, up = ang:Forward(), ang:Right(), ang:Up()
    local c, s = math.cos(math.rad(roll or 0)), math.sin(math.rad(roll or 0))
    return Lay(class, pos, normal, side * c + up * s, up * c - side * s)
end

-- Flat on the floor
function JailBreak:WeaponOnFloor(class, pos, yaw)
    local ang = Angle(0, yaw, 0)
    return Lay(class, pos, ang:Up(), ang:Forward(), ang:Right())
end

