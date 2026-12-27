-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/loadout/cl_weapon_holsters.lua
-- Draws holstered weapons on players: heavy weapon on the back, handguns on the thighs.
-- Lua drawing on purpose (world models follow the bones every frame, no HTML possible).

-- Models for classes that have no SWEP table on the client (HL2 weapons).
local HL2_MODELS = {
    weapon_pistol = "models/weapons/w_pistol.mdl",
    weapon_357 = "models/weapons/w_357.mdl",
    weapon_smg1 = "models/weapons/w_smg1.mdl",
    weapon_ar2 = "models/weapons/w_irifle.mdl",
    weapon_shotgun = "models/weapons/w_shotgun.mdl",
    weapon_crossbow = "models/weapons/w_crossbow.mdl",
}

-- Tuning: server convars from loadout/sh_weapon_holsters.lua (replicated, saved by the server).
-- That file loads after this one on the client, so they are looked up when drawing.
local function CV(name)
    local cv = GetConVar(name)
    return cv and cv:GetFloat() or 0
end
local cvDebug     = CreateClientConVar("jb_holster_debug", "0", false, false, "Holster: draw the back axes (green up, blue chest, red right; needs developer 1)")

local function ModelFor(class)
    if HL2_MODELS[class] then return HL2_MODELS[class] end
    local swep = weapons.GetStored(class)
    return swep and swep.WorldModel ~= "" and swep.WorldModel or nil
end

local function Holder(ply, slot, model, class)
    ply.JBHolsterEnts = ply.JBHolsterEnts or {}
    local h = ply.JBHolsterEnts[slot]
    if h and h.model == model and h.class == class and IsValid(h.ent) then return h.ent end
    if h and IsValid(h.ent) then h.ent:Remove() end

    local ent = ClientsideModel(model, RENDERGROUP_OPAQUE)
    if not IsValid(ent) then return end
    ent:SetNoDraw(true)
    -- Same default parts as in hand (the AK otherwise shows another stock and handguard)
    local swep = weapons.GetStored(class)
    if swep and swep.DefaultBodygroups then ent:SetBodyGroups(swep.DefaultBodygroups) end
    local mins, maxs = ent:GetModelRenderBounds()
    ent.JBCenter = (mins + maxs) * 0.5
    ply.JBHolsterEnts[slot] = { model = model, class = class, ent = ent }
    return ent
end

local function ClearAll(ply)
    for _, h in pairs(ply.JBHolsterEnts or {}) do
        if IsValid(h.ent) then h.ent:Remove() end
    end
    ply.JBHolsterEnts = nil
end

-- Puts the model so that its anchor (JailBreak.HolsterAnchors, else its centre) lands on `center`,
-- with the given gun axes (x = barrel, z = top of the weapon).
local function Place(ent, class, center, x, z)
    z = (z - x * z:Dot(x)):GetNormalized()
    local y = z:Cross(x)
    if JailBreak.HolsterTurned and JailBreak.HolsterTurned[class] then x, y = y, -x end
    local c = JailBreak.HolsterAnchors and JailBreak.HolsterAnchors[class] or ent.JBCenter
    ent:SetPos(center - x * c.x - y * c.y - z * c.z)
    ent:SetAngles(x:AngleEx(z))
    ent:SetupBones()
    ent:DrawModel()
end

-- Orientation of the upper back, built from bone POSITIONS instead of bone axes.
-- The old version picked "the bone axis closest to the chest direction": when crouching the torso
-- leans forward and twists to aim, the sideways axis then won that test and the weapon turned
-- 90 degrees onto the shoulder. Positions don't depend on how the rig's bones are rotated.
local function BonePos(ply, name)
    local id = ply:LookupBone(name)
    local m = id and ply:GetBoneMatrix(id)
    return m and m:GetTranslation() or nil
end

-- Armour worn on the torso, read from the playermodel bodygroups (networked by the engine) with the same
-- config as gameplay/sv_bodygroups.lua, so it matches what is drawn. Returns "heavy", "kevlar" or nil.
local function BodygroupOn(ply, list)
    if not list then return false end
    for name, values in pairs(list) do
        local id = ply:FindBodygroupByName(name)
        if id >= 0 and istable(values) and ply:GetBodygroup(id) == values[1] then return true end
    end
    return false
end

local function TorsoArmor(ply)
    local c = JailBreak.GameplayConfig and JailBreak.GameplayConfig.bodygroups
    local m = c and c.models and c.models[string.lower(ply:GetModel() or "")]
    if m then
        if BodygroupOn(ply, m.heavy) then return "heavy" end
        if BodygroupOn(ply, m.kevlar) then return "kevlar" end
        return nil
    end
    -- Model without a bodygroup config: fall back on the Kevlar value
    local armor = ply:Armor()
    if c and c.heavyKevlarAt and armor >= c.heavyKevlarAt then return "heavy" end
    return armor > 0 and "kevlar" or nil
end

local function BackFrame(ply, fwd, up)
    local spine = BonePos(ply, "ValveBiped.Bip01_Spine4") or BonePos(ply, "ValveBiped.Bip01_Spine2")
    if not spine then return end
    local lower = BonePos(ply, "ValveBiped.Bip01_Spine1") or BonePos(ply, "ValveBiped.Bip01_Spine")
    local neck = BonePos(ply, "ValveBiped.Bip01_Neck1") or BonePos(ply, "ValveBiped.Bip01_Head1")
    local lc = BonePos(ply, "ValveBiped.Bip01_L_Clavicle") or BonePos(ply, "ValveBiped.Bip01_L_UpperArm")
    local rc = BonePos(ply, "ValveBiped.Bip01_R_Clavicle") or BonePos(ply, "ValveBiped.Bip01_R_UpperArm")

    -- Up the spine: lower spine -> neck, falls back to the world up
    local bUp = (lower and neck) and (neck - lower) or up
    if bUp:LengthSqr() < 1 then bUp = up end
    bUp = bUp:GetNormalized()

    -- Shoulder line gives the right side; falls back to the body yaw
    local bRight = (lc and rc) and (rc - lc) or fwd:Cross(up)
    bRight = bRight - bUp * bRight:Dot(bUp)
    if bRight:LengthSqr() < 0.01 then bRight = fwd:Cross(up) - bUp * fwd:Cross(up):Dot(bUp) end
    bRight = bRight:GetNormalized()

    local bFwd = bUp:Cross(bRight) -- chest direction (x = up cross right in Source axes)
    return { pos = spine, up = bUp, fwd = bFwd, right = bRight }
end

-- Orientation of the pelvis: up = pelvis -> lower spine, right = left hip -> right hip.
local function HipFrame(ply, fwd, up)
    local pelvis = BonePos(ply, "ValveBiped.Bip01_Pelvis")
    local spine = BonePos(ply, "ValveBiped.Bip01_Spine")
    local lt = BonePos(ply, "ValveBiped.Bip01_L_Thigh")
    local rt = BonePos(ply, "ValveBiped.Bip01_R_Thigh")

    local hUp = (pelvis and spine) and (spine - pelvis) or up
    if hUp:LengthSqr() < 0.25 then hUp = up end
    hUp = hUp:GetNormalized()

    local flat = fwd:Cross(up)
    local hRight = (lt and rt) and (rt - lt) or flat
    hRight = hRight - hUp * hRight:Dot(hUp)
    if hRight:LengthSqr() < 0.01 then hRight = flat - hUp * flat:Dot(hUp) end
    hRight = hRight:GetNormalized()

    return { up = hUp, fwd = hUp:Cross(hRight), right = hRight }
end

local function DrawSlot(ply, slot, class, fwd, right, up)
    local model = ModelFor(class)
    if not model then return end
    local ent = Holder(ply, slot, model, class)
    if not ent then return end

    if slot == "back" then
        local frame = BackFrame(ply, fwd, up)
        if not frame then return end
        local bUp, bFwd, bRight = frame.up, frame.fwd, frame.right

        local pos = frame.pos + bUp * CV("jb_holster_back_up") + bRight * CV("jb_holster_back_side")
        local barrel = (bUp + bRight * CV("jb_holster_back_tilt")):GetNormalized()
        if CV("jb_holster_back_down") ~= 0 then barrel = -barrel end -- same diagonal, muzzle down towards the left hip
        -- Side of the weapon flat against the back, top towards the right arm.
        -- Pushed further back over a vest / heavy armour so it does not sink into it (user 2026-12-20)
        local armor = TorsoArmor(ply)
        local depth = CV("jb_holster_back_depth") + (armor and CV("jb_holster_back_" .. armor .. "_depth") or 0)
        Place(ent, class, pos - bFwd * depth, barrel, barrel:Cross(-bFwd))

        if cvDebug:GetBool() then
            local o = frame.pos
            debugoverlay.Line(o, o + bUp * 12, 0.05, Color(80, 255, 80), true)
            debugoverlay.Line(o, o + bFwd * 12, 0.05, Color(80, 150, 255), true)
            debugoverlay.Line(o, o + bRight * 12, 0.05, Color(255, 80, 80), true)
        end
    else
        -- Handguns hang from the HIP, not the thigh: the thigh bone swings forward when crouching
        -- and dragged the gun to the knee (user 2026-12-20). Position = hip joint (thigh bone origin),
        -- orientation = pelvis, built from bone positions like the back.
        local side = slot == "left" and -1 or 1
        -- Taser of a player with a handgun on each hip: in front of the right one
        local front = slot == "front" and 6 or 0
        local hip = BonePos(ply, side < 0 and "ValveBiped.Bip01_L_Thigh" or "ValveBiped.Bip01_R_Thigh")
        if not hip then return end
        local frame = HipFrame(ply, fwd, up)
        local center = hip - frame.up * CV("jb_holster_hip_down") + frame.right * (CV("jb_holster_hip_out") * side)
            + frame.fwd * (CV("jb_holster_hip_fwd") + front)
        Place(ent, class, center, -frame.up, frame.fwd) -- barrel down, slide facing forward
    end
end

JailBreak.AddHook("PostPlayerDraw", function(self, ply)
    if not ply:Alive() or JailBreak.DrawingChams then return end -- chams: the body only (moderation/cl_duty_esp.lua)
    local s = ply:GetNW2String("jb_holster", "")
    if s == "" or s == "||" then
        if ply.JBHolsterEnts then ClearAll(ply) end
        return
    end

    local parts = string.Explode("|", s)
    local ang = Angle(0, ply:GetRenderAngles().y, 0)
    local fwd, right, up = ang:Forward(), ang:Right(), ang:Up()
    for i, slot in ipairs({ "back", "left", "right", "front" }) do
        local class = parts[i]
        if class and class ~= "" then
            DrawSlot(ply, slot, class, fwd, right, up)
        elseif ply.JBHolsterEnts and ply.JBHolsterEnts[slot] then
            if IsValid(ply.JBHolsterEnts[slot].ent) then ply.JBHolsterEnts[slot].ent:Remove() end
            ply.JBHolsterEnts[slot] = nil
        end
    end
end, "WeaponHolsters")

JailBreak.AddHook("EntityRemoved", function(self, ent)
    if ent:IsPlayer() then ClearAll(ent) end
end, "WeaponHolsters_Cleanup")

