-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/police/cl_taser_fall.lua
-- Fall of a tased player, client side: only the ragdoll is drawn, and the victim sees the fall
-- through its eyes (user 2026-12-24).
-- See sh_taser_fall.lua.
JailBreak.AddHook("PrePlayerDraw", function(self, ply)
    if self:BodyOf(ply) then return true end
end, "TaserFall_Hide")

-- The weapon in hand is drawn on its own: hidden too, until he gets up or loses it (handcuffs)
local hidden = {} -- [weapon] = player
JailBreak.AddHook("Think", function(self)
    for wep, ply in pairs(hidden) do
        if not IsValid(wep) then
            hidden[wep] = nil
        elseif not IsValid(ply) or wep:GetOwner() ~= ply or not self:BodyOf(ply) then
            wep:SetNoDraw(false)
            hidden[wep] = nil
        end
    end
    for _, ply in ipairs(player.GetAll()) do
        local wep = self:BodyOf(ply) and ply:GetActiveWeapon()
        if wep and IsValid(wep) then
            wep:SetNoDraw(true)
            hidden[wep] = ply
        end
    end
end, "TaserFall_Weapon")

-- Head of the body on the floor (name plate, squad marker), nil when he stands
function JailBreak:FallenHead(ply)
    local body = self:BodyOf(ply)
    if not body or body:IsDormant() then return nil end
    local bone = body:LookupBone("ValveBiped.Bip01_Head1")
    return bone and body:GetBonePosition(bone) or body:WorldSpaceCenter()
end

-- View of the victim: in the eyes of his ragdoll -----------------------------------------------------
local HEAD = "ValveBiped.Bip01_Head1"
local FOLLOW_POS, FOLLOW_ANG = 25, 11 -- how fast the view follows the head: lower = softer jolts
local WALL = Vector(3, 3, 3)          -- the camera stays this far from the floor and the walls
local BACK_TIME = 0.35                -- seconds to go back to the normal view when he gets up
local BACK_MAX = 150                  -- units: further than this (respawn, teleport) the view changes at once

-- His own head and what hangs on it (helmet, goggles) shrink to a point, or he would see the inside of them.
-- Only on this client: the others see the whole body.
local function HideHead(body, bone)
    body:ManipulateBoneScale(bone, Vector(0, 0, 0))
    for _, child in ipairs(body:GetChildBones(bone) or {}) do HideHead(body, child) end
end

-- Eyes of the ragdoll: position, forward, up. A model without the "eyes" point uses the head bone, whose axes
-- are compared once with the standing player, who looks where the camera looked.
local function Eyes(view, ply, body)
    local id = body:LookupAttachment("eyes")
    local at = id and id > 0 and body:GetAttachment(id)
    if at then return at.Pos, at.Ang:Forward(), at.Ang:Up() end
    local bone = body:LookupBone(HEAD)
    local pos, ang = body:GetBonePosition(bone or 0)
    if not pos then return nil end
    if not view.offset then
        local _, stand = ply:GetBonePosition(bone or 0)
        local _, offset = WorldToLocal(vector_origin, view.startAng, vector_origin, stand or ang)
        view.offset = offset
    end
    local _, look = LocalToWorld(vector_origin, view.offset, pos, ang)
    return pos + look:Forward() * 4 + look:Up() * 4, look:Forward(), look:Up()
end

-- Directions are blended, not angles: a head lying face up would make pitch / yaw / roll jump
local function Blend(f, a, b)
    if a:Dot(b) < -0.98 then a = a + a:Angle():Right() * 0.3 end -- exactly behind: go round by the side
    local v = LerpVector(f, a, b)
    v:Normalize()
    return v
end

local view -- { body, pos, fwd, up, at, startAng, offset, back }
JailBreak.AddHook("CalcView", function(self, ply, origin, angles, fov)
    local body = self:BodyOf(ply)
    if not ply:Alive() or ply:GetViewEntity() ~= ply then view = nil return end
    local now = RealTime()

    if not body then
        if not view then return end
        view.back = view.back or now
        local f = (now - view.back) / BACK_TIME
        if f >= 1 or view.pos:Distance(origin) > BACK_MAX then view = nil return end
        f = f * f * (3 - 2 * f)
        return {
            origin = LerpVector(f, view.pos, origin),
            angles = Blend(f, view.fwd, angles:Forward()):AngleEx(Blend(f, view.up, angles:Up())),
            fov = fov, znear = 1,
        }
    end

    if not view or view.body ~= body then
        view = { body = body, pos = origin, fwd = angles:Forward(), up = angles:Up(), at = now, startAng = angles }
        local bone = body:LookupBone(HEAD)
        if bone then HideHead(body, bone) end
    end
    local dt = math.min(0.1, now - view.at)
    view.at = now
    local pos, fwd, up = Eyes(view, ply, body)
    if pos then
        view.pos = LerpVector(1 - math.exp(-FOLLOW_POS * dt), view.pos, pos)
        local f = 1 - math.exp(-FOLLOW_ANG * dt)
        view.fwd, view.up = Blend(f, view.fwd, fwd), Blend(f, view.up, up)
    end

    -- From the middle of the body to the eyes: stop before the floor, a wall or a door
    local filter = player.GetAll()
    filter[#filter + 1] = body
    local from = body:WorldSpaceCenter() + Vector(0, 0, 4)
    local tr = util.TraceHull({ start = from, endpos = view.pos, mins = -WALL, maxs = WALL, filter = filter, mask = MASK_SOLID })
    if not tr.StartSolid then view.pos = tr.HitPos end

    return {
        origin = view.pos,
        angles = view.fwd:AngleEx(view.up),
        fov = fov,
        znear = 1,         -- his own chest and the floor are very close
        drawviewer = true, -- no weapon in front of the camera; his standing body is hidden above
    }
end, "TaserFall_View")

