-- oink.industries
-- lua source: lua/doudou_pet/sh_config.lua
-- Doudou Pet: settings + shared helpers (loaded by lua/autorun/doudou_pet_autorun.lua)
DoudouPet = DoudouPet or {}
local DP = DoudouPet

-- registries (filled by the entities themselves)
DP.Pets = DP.Pets or {}      -- [pet] = true
DP.Toys = DP.Toys or {}      -- [yarn] = true
DP.Bowls = DP.Bowls or {}    -- [bowl] = true
DP.Boxes = DP.Boxes or {}    -- [box] = true
DP.Lasers = DP.Lasers or {}  -- [laser weapon] = true while the dot is on

-- ============================================================
-- server settings (host/admins: Q menu > Utilities > nickeno's Mods > Doudou Pet)
-- ============================================================
local SV = bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY)
DP.cv = DP.cv or {
    guard     = CreateConVar("doudou_pet_guard", "1", SV, "doudou can guard her owner (hiss + swat whoever hurts them)", 0, 1),
    guard_dmg = CreateConVar("doudou_pet_guard_dmg", "75", SV, "damage per swat in guard mode", 0, 500),
    guard_ply = CreateConVar("doudou_pet_guard_players", "1", SV, "guard mode swats players too (not just npcs)", 0, 1),
    knock     = CreateConVar("doudou_pet_knock_props", "1", SV, "doudou knocks small props over now and then", 0, 1),
    hunger    = CreateConVar("doudou_pet_hunger", "1", SV, "doudou gets hungry over time (food bowl)", 0, 1),
    heal      = CreateConVar("doudou_pet_heal", "10", SV, "hp healed per pet", 0, 100),
    petswat   = CreateConVar("doudou_pet_overpet_swat", "1", SV, "petting her way too much = she swats (1 dmg)", 0, 1),
    zoomies   = CreateConVar("doudou_pet_zoomies", "1", SV, "random zoomies", 0, 1),
    toys      = CreateConVar("doudou_pet_max_toys", "4", SV, "max yarn balls per player", 1, 20),
    godmode   = CreateConVar("doudou_pet_godmode", "0", SV, "doudou can't get knocked out", 0, 1),
}
-- (added 2026-10-02, after the table above already existed on a lua refresh)
DP.cv.carry = DP.cv.carry or CreateConVar("doudou_pet_carry", "1", SV, "players can pick her up and carry her", 0, 1)
DP.cv.carry_any = DP.cv.carry_any or CreateConVar("doudou_pet_carry_anyone", "1", SV, "anyone can pick up anyone's cat (0 = only her owner + admins)", 0, 1)
-- her own hp coming back
DP.cv.hp_food = DP.cv.hp_food or CreateConVar("doudou_pet_hp_food", "8", SV, "her hp back per bite from the food bowl", 0, 100)
DP.cv.hp_rest = DP.cv.hp_rest or CreateConVar("doudou_pet_hp_rest", "3", SV, "her hp back per 10 s of resting / napping (only when she isn't hungry)", 0, 100)
DP.cv.hp_pet = DP.cv.hp_pet or CreateConVar("doudou_pet_hp_pet", "2", SV, "her hp back per pet (once every 3 s)", 0, 100)
DP.HURT_HP = 35 -- below this she limps a bit, walks slower, looks sad now and then
-- which convars the admin command may change (name -> true)
DP.AdminCvars = {}
for _, c in pairs(DP.cv) do DP.AdminCvars[c:GetName()] = true end

-- ============================================================
-- client settings
-- ============================================================
if CLIENT then
    DP.cl = DP.cl or {
        name   = CreateClientConVar("doudou_pet_name", "doudou", true, true, "her name (max 20 letters)"),
        hud    = CreateClientConVar("doudou_pet_hud", "1", true, false, "show the little doudou panel (mood + food)", 0, 1),
        tags   = CreateClientConVar("doudou_pet_nametags", "1", true, false, "show names above the cats", 0, 1),
        emotes = CreateClientConVar("doudou_pet_emotes", "1", true, false, "show the little speech bubbles", 0, 1),
    }
    -- her look + keys (userinfo: the server reads them, so everyone sees your cat the way you picked)
    DP.cl.coat = DP.cl.coat or CreateClientConVar("doudou_pet_coat", "doudou", true, true, "her fur: doudou tabby grey black white tuxedo calico siamese cream kesaw maxwell")
    DP.cl.wear = DP.cl.wear or CreateClientConVar("doudou_pet_wear", "none", true, true, "her hat: none bow crown witch tophat")
    DP.cl.togglekey = DP.cl.togglekey or CreateClientConVar("doudou_pet_togglekey", tostring(KEY_J or 20), true, false, "key that switches her between follow and stay (0 = none)")
    DP.cl.hold_e = DP.cl.hold_e or CreateClientConVar("doudou_pet_hold_e", "1", true, true, "hold E on her = pick her up", 0, 1)
    DP.cl.lapkey = DP.cl.lapkey or CreateClientConVar("doudou_pet_lapkey", tostring(KEY_N or 24), true, false, "hold this key = pet her when she's on your lap in a seat (0 = none; plain chairs also take left click)")
end

-- ============================================================
-- coats (fur) and hats. the coat order = the model's skin families (skin = (coat - 1) * 2 + eyes closed),
-- see _dev/doudou_pet/coats.py + gen.py COAT_ORDER
-- ============================================================
DP.Coats = {
    { id = "doudou", name = "doudou (her own)" },
    { id = "tabby", name = "brown tabby" },
    { id = "grey", name = "grey tabby" },
    { id = "black", name = "black" },
    { id = "white", name = "white" },
    { id = "tuxedo", name = "tuxedo" },
    { id = "calico", name = "calico" },
    { id = "siamese", name = "siamese" },
    { id = "cream", name = "cream" },
    { id = "kesaw", name = "kesaw", petName = "kesaw" }, -- (black, white spot on her throat. default name = kesaw)
    { id = "maxwell", name = "maxwell", petName = "maxwell" }, -- (the meme cat: his own face, black, white chin + bib)
}
DP.Hats = {
    { id = "none", name = "no hat" },
    { id = "bow", name = "pink bow" },
    { id = "crown", name = "tiny crown" },
    { id = "witch", name = "witch hat" },
    { id = "tophat", name = "top hat" },
}
-- (the built-in ones above never move: their order = the model's skin families. Other addons' coats + hats
-- (DoudouPet.AddCoat / AddHat, sh_api.lua) come after them, see DP.RebuildLooks below)
DP.BUILTIN_COATS, DP.BUILTIN_HATS = #DP.Coats, #DP.Hats
DP.CoatIndex, DP.HatIndex = {}, {}
for i, c in ipairs(DP.Coats) do DP.CoatIndex[c.id] = i end
for i, h in ipairs(DP.Hats) do DP.HatIndex[h.id] = i end
-- a few other words people might type
local COAT_ALIAS = { default = "doudou", normal = "doudou", ginger = "doudou", orange = "doudou", brown = "tabby",
    gray = "grey", blue = "grey", tux = "tuxedo", tortie = "calico", siam = "siamese", point = "siamese",
    dingus = "maxwell" }
local HAT_ALIAS = { off = "none", no = "none", nothing = "none", remove = "none", ribbon = "bow", crown2 = "crown",
    wizard = "witch", top = "tophat", ["top hat"] = "tophat" }
DP.CoatAliasExtra = DP.CoatAliasExtra or {} -- (other addons' coats' words: RebuildLooks)

-- name (or number) -> index, nil if unknown
function DP.FindCoat(s)
    s = string.lower(string.Trim(tostring(s or "")))
    local n = tonumber(s)
    if n and DP.Coats[n] then return n end
    return DP.CoatIndex[s] or DP.CoatIndex[COAT_ALIAS[s] or ""] or DP.CoatIndex[DP.CoatAliasExtra[s] or ""]
end
function DP.FindHat(s)
    s = string.lower(string.Trim(tostring(s or "")))
    local n = tonumber(s)
    if n and DP.Hats[n] then return n end
    return DP.HatIndex[s] or DP.HatIndex[HAT_ALIAS[s] or ""]
end

-- the model skin for a coat, eyes open / closed. (another addon's coat sits on her own skin family, doudou, with its
-- textures put over it on the client: cl_looks.lua DP.SetCoatSkin)
function DP.CoatSkin(coat, closed)
    coat = math.floor(tonumber(coat) or 1)
    local c = DP.Coats[coat]
    if c and c.custom then coat = 1 else coat = math.Clamp(coat, 1, DP.BUILTIN_COATS) end
    return (coat - 1) * 2 + (closed and 1 or 0)
end
-- her coat / hat as an index into DP.Coats / DP.Hats on THIS side. The server sends the id (CoatId / WearId, the same
-- on every pc), the old number (Coat / Wear) is only ever a built-in one: for old saves + dupes without an id.
-- An id this pc doesn't know (another addon's coat it doesn't have) = her own coat / no hat
function DP.CoatOf(pet)
    if not IsValid(pet) then return 1 end
    local id = pet.GetCoatId and pet:GetCoatId()
    if id and id ~= "" then return DP.CoatIndex[id] or 1 end
    local c = pet.GetCoat and pet:GetCoat() or 1
    if not DP.Coats[c] or DP.Coats[c].custom then c = 1 end
    return c
end
function DP.HatOf(pet)
    if not IsValid(pet) then return 1 end
    local id = pet.GetWearId and pet:GetWearId()
    if id and id ~= "" then return DP.HatIndex[id] or 1 end
    local h = pet.GetWear and pet:GetWear() or 1
    if not DP.Hats[h] or DP.Hats[h].custom then h = 1 end
    return h
end
if SERVER then
    -- put a coat / hat (indexes on the server, nil = leave it) on her: the id for everyone + the built-in number
    -- (another addon's coat / hat: her own coat / no hat as the number, for anything that only reads the number)
    function DP.ApplyLook(pet, coat, hat)
        if not IsValid(pet) then return end
        if coat and pet.SetCoat then
            local c = DP.Coats[coat] or DP.Coats[1]
            local n = (c.custom or not DP.Coats[coat]) and 1 or coat
            if pet:GetCoat() ~= n then pet:SetCoat(n) end
            if pet.SetCoatId and pet:GetCoatId() ~= c.id then pet:SetCoatId(c.id) end
        end
        if hat and pet.SetWear then
            local h = DP.Hats[hat] or DP.Hats[1]
            local n = (h.custom or not DP.Hats[hat]) and 1 or hat
            if pet:GetWear() ~= n then pet:SetWear(n) end
            if pet.SetWearId and pet:GetWearId() ~= h.id then pet:SetWearId(h.id) end
        end
    end
end

-- other addons' coats + hats (sh_api.lua keeps them) go in after the built-in ones. Runs when this file loads and
-- whenever one is added later
function DP.RebuildLooks()
    for i = #DP.Coats, DP.BUILTIN_COATS + 1, -1 do DP.Coats[i] = nil end
    for i = #DP.Hats, DP.BUILTIN_HATS + 1, -1 do DP.Hats[i] = nil end
    DP.CoatIndex, DP.HatIndex, DP.CoatAliasExtra = {}, {}, {}
    for i, c in ipairs(DP.Coats) do DP.CoatIndex[c.id] = i end
    for i, h in ipairs(DP.Hats) do DP.HatIndex[h.id] = i end
    local CC, CH = DP.CustomCoats, DP.CustomHats
    DP.LookWarned = DP.LookWarned or {}
    for _, id in ipairs(CC and CC.order or {}) do
        local d = CC.defs[id]
        if d and DP.CoatIndex[id] then
            if not DP.LookWarned["coat " .. id] then
                DP.LookWarned["coat " .. id] = true
                ErrorNoHalt("[Doudou Pet] AddCoat(\"" .. id .. "\"): that's a built-in coat, skipped\n")
            end
        elseif d then
            local base = DP.CoatIndex[d.base or ""] or 1
            if DP.Coats[base].custom then base = 1 end
            DP.Coats[#DP.Coats + 1] = { id = id, name = d.name, custom = true, def = d, base = base,
                petName = d.petName and DP.CleanName and DP.CleanName(d.petName) or nil }
            DP.CoatIndex[id] = #DP.Coats
            for _, a in ipairs(d.aliases or {}) do
                if not DP.CoatIndex[a] and not COAT_ALIAS[a] then DP.CoatAliasExtra[a] = id end
            end
        end
    end
    for _, id in ipairs(CH and CH.order or {}) do
        local d = CH.defs[id]
        if d and DP.HatIndex[id] then
            if not DP.LookWarned["hat " .. id] then
                DP.LookWarned["hat " .. id] = true
                ErrorNoHalt("[Doudou Pet] AddHat(\"" .. id .. "\"): that's a built-in hat, skipped\n")
            end
        elseif d then
            DP.Hats[#DP.Hats + 1] = { id = id, name = d.name, custom = true, def = d }
            DP.HatIndex[id] = #DP.Hats
        end
    end
    if CLIENT then
        DP.CustomLookCache = {} -- (cl_looks.lua: works its textures out again)
        if DP.HatsReady and DP.BuildHats then DP.BuildHats() end
    end
end

DP.HOLD_E_TIME = 0.5 -- hold E on her this long = pick her up (a tap still pets her)
DP.CARRY_CLASS = "weapon_doudou_carry"
-- picking her up / putting her down are a move, not a snap (seconds). The real cat stays on the floor until she
-- leaves it and is back on the floor before the copy in your arms goes away (cl_carry.lua draws the move)
DP.LIFT_DELAY = 0.25 -- she stands up while your hands reach for her
DP.LIFT_LEN = 0.7    -- (the shortest lift: CarryBusy)
-- up into your arms = a real cat jump (2026-10-03, cl_carry.lua draws it): from farther than LIFT_TROT_FROM (flat
-- distance to you) she trots closer first (to LIFT_JUMP_FROM), then she turns to you, crouches, does the butt
-- wiggle and holds still (LIFT_PREP), pushes off + jumps on a gravity arc into your open hands (LIFT_FLIGHT), and
-- settles into your arms (LIFT_POST). The server sets the whole length (LiftLen), clients split it the same way
DP.LIFT_PREP = 0.56
DP.LIFT_FLIGHT = 0.5
DP.LIFT_POST = 0.3
DP.LIFT_TROT_FROM = 72
DP.LIFT_JUMP_FROM = 48
DP.LIFT_TROT_SPEED = 140
-- how long she trots before the jump (flat distance cat -> you; 0 = she jumps from where she is)
function DP.LiftTrotTime(d)
    if d <= DP.LIFT_TROT_FROM then return 0 end
    return math.Clamp((d - DP.LIFT_JUMP_FROM) / DP.LIFT_TROT_SPEED, 0.2, 0.95) + 0.15
end
-- where she jumps from after trotting closer: LIFT_JUMP_FROM from you (c), on the line from you to her (gO), on
-- the floor there. returns the spot + whether there is floor
function DP.LiftJumpFrom(gO, c)
    local d = gO - c
    d.z = 0
    if d:LengthSqr() < 1 then return gO, true end
    d:Normalize()
    local pt = c + d * DP.LIFT_JUMP_FROM
    pt.z = gO.z
    local tr = util.TraceLine({ start = pt + Vector(0, 0, 20), endpos = pt - Vector(0, 0, 30), mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit then pt.z = tr.HitPos.z end
    return pt, tr.Hit
end
-- how far along the trot she is (u = share of its time): speeding up, steady, slowing down
function DP.LiftTrotShare(u)
    u = math.Clamp(u, 0, 1)
    local rf = 0.25
    local vmax = 1 / (1 - rf)
    if u < rf then return 0.5 * vmax * u * u / rf end
    if u > 1 - rf then local w = 1 - u return 1 - 0.5 * vmax * w * w / rf end
    return 0.5 * vmax * rf + vmax * (u - rf)
end
-- a real jump (2026-10-04: onto a lap / into a car + back down, cl_car.lua draws it, sv_car.lua checks there's room
-- for it): her body's middle goes from S0 to E. Her hind legs push for Tp seconds (speeding up from rest), then she
-- flies under gravity g, highest at the height H (world z). returns the speed after the push + the free flight's
-- length, or nil (H too low for the ends)
DP.JUMP_G = 640
function DP.JumpArc(S0, E, g, Tp, H)
    local rise = H - S0.z
    if rise <= 0.01 then return nil end
    local vz = g * (-0.5 * Tp + math.sqrt(0.25 * Tp * Tp + 2 * rise / g))
    local zl = S0.z + 0.5 * vz * Tp
    local disc = vz * vz - 2 * g * (E.z - zl)
    if disc < 0 then return nil end
    local Tb = (vz + math.sqrt(disc)) / g
    local k = 1 / (0.5 * Tp + Tb)
    return Vector((E.x - S0.x) * k, (E.y - S0.y) * k, vz), Tb
end
-- where her body's middle is t seconds after the push started
function DP.JumpArcAt(S0, v0, g, Tp, t)
    if t < Tp then return S0 + v0 * (0.5 * t * t / math.max(Tp, 0.001)) end
    local tau = t - Tp
    return S0 + v0 * (0.5 * Tp + tau) - Vector(0, 0, 0.5 * g * tau * tau)
end
-- getting into a car / onto a lap + out again: the whole timeline + the arcs, worked out the same way on the server
-- (init.lua waits for it, sv_car.lua checks the way is free) and on every client (cl_car.lua draws it)
DP.CAR_PREP, DP.CAR_LAND, DP.CAR_LIE = 0.55, 0.16, 0.5   -- (getting ready on the floor, the landing, lying down)
DP.CAR_PUSH_UP, DP.CAR_PUSH_DOWN = 0.09, 0.07             -- (the hind legs' push: jumping up / hopping down)
DP.CAR_APEX_UP, DP.CAR_APEX_DOWN = 5, 3                   -- (the arc tops out this much over its higher end)
DP.CAR_WALK_SPEED = 45                                    -- (walking inside the car from where she landed to her spot)
DP.CAR_OUT_STAND, DP.CAR_OUT_LAND = 0.3, 0.22             -- (in a car: getting up first; landing outside)
DP.CAR_ROOT_Z = 10.8                                      -- (her body's middle over her feet, standing: cl_carry.lua)
local CROUCH_X, CROUCH_Z = -1.0, -3.7                     -- (crouched for the push: it goes back + down this much)
local function YawTo(a, b) return math.deg(math.atan2(b.y - a.y, b.x - a.x)) end
local function Flat(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2) end
-- her body's middle over her feet (facing yaw), crouched by c (0..1)
function DP.CarRootAt(feet, yaw, c)
    local r = math.rad(yaw)
    return feet + Vector(math.cos(r) * CROUCH_X * c, math.sin(r) * CROUCH_X * c, DP.CAR_ROOT_Z + CROUCH_Z * c)
end
function DP.CarTurnTime(deg) deg = math.abs(deg) return deg < 12 and 0 or 0.25 + 0.5 * deg / 180 end
function DP.CarWalkTime(d) return d < 1 and 0 or 0.15 + d / DP.CAR_WALK_SPEED end
-- the jump in: from = her feet on the floor (facing yaw0), land = where her feet land, seat + seatYaw = where she lies
-- down in the end (land ~= seat: she walks there inside the car), lap = onto her owner's lap, top = how much higher
-- than a normal jump. landYaw = her facing as she lands (she twists to it in the air) + turn = how far she turns
-- round (signed degrees) once down: from the server (sv_car.lua checked the room for it), nil = worked out here
-- (a lap: across it, then a quarter turn). nil = no arc
function DP.CarInPlan(from, yaw0, land, seat, seatYaw, lap, top, landYaw, turn)
    local p = { from = from, yaw0 = yaw0, land = land, seat = seat, seatYaw = seatYaw, lap = lap }
    p.faceYaw = YawTo(from, land)
    p.walk = Flat(land, seat)
    if p.walk < 1 then p.walk = 0 end
    p.walkYaw = p.walk > 0 and YawTo(land, seat) or nil
    if landYaw then
        p.landYaw = landYaw
    elseif lap then
        -- (across the lap, a quarter turn short of facing ahead, on the side nearer her jump: she turns round on it)
        local a1, a2 = seatYaw + 90, seatYaw - 90
        p.landYaw = math.abs(math.AngleDifference(a1, p.faceYaw)) <= math.abs(math.AngleDifference(a2, p.faceYaw)) and a1 or a2
    elseif p.walkYaw then
        p.landYaw = p.faceYaw + math.Clamp(math.AngleDifference(p.walkYaw, p.faceYaw), -60, 60)
    else
        p.landYaw = p.faceYaw
    end
    p.S0 = DP.CarRootAt(from, p.faceYaw, 1)
    p.E = land + Vector(0, 0, DP.CAR_ROOT_Z)
    local v0, Tb = DP.JumpArc(p.S0, p.E, DP.JUMP_G, DP.CAR_PUSH_UP, math.max(p.S0.z, p.E.z) + DP.CAR_APEX_UP + (top or 0))
    if not v0 then v0, Tb = DP.JumpArc(p.S0, p.E, DP.JUMP_G, DP.CAR_PUSH_UP, math.max(p.S0.z, p.E.z) + 12) end
    if not v0 then return nil end
    p.v0, p.F = v0, DP.CAR_PUSH_UP + Tb
    -- (springing up her body leans along the way she flies, nose up, then levels out)
    p.launchPitch = -math.Clamp(math.deg(math.atan2(v0.z, v0:Length2D())) * 0.8, 25, 60)
    p.tWalk = DP.CarWalkTime(p.walk)
    p.turnFrom = p.walkYaw or p.landYaw
    p.turn = turn or math.AngleDifference(seatYaw, p.turnFrom)
    p.tTurn = DP.CarTurnTime(p.turn)
    p.total = DP.CAR_PREP + p.F + DP.CAR_LAND + p.tWalk + p.tTurn + DP.CAR_LIE
    return p
end
-- the jump out: from = her feet where she lies (fromYaw), via = where she walks to first inside the car (or nil),
-- to + toYaw = where her feet land outside, lap = off a lap (she springs off at once, getting up on the way),
-- turn = how far she turns getting up (signed degrees, from the server: it checked the room; nil = the short way)
function DP.CarOutPlan(from, fromYaw, via, to, toYaw, lap, top, turn)
    local p = { from = from, fromYaw = fromYaw, via = via, to = to, toYaw = toYaw, lap = lap }
    local hop = via or from
    p.hop = hop
    p.walk = via and Flat(from, via) or 0
    p.walkYaw = p.walk > 0 and YawTo(from, via) or nil
    p.hopYaw = YawTo(hop, to)
    p.standTurn = turn or math.AngleDifference(p.walkYaw or p.hopYaw, fromYaw)
    p.stand = lap and 0 or DP.CAR_OUT_STAND + math.max(0, DP.CarTurnTime(p.standTurn) - 0.4)
    p.tWalk = DP.CarWalkTime(p.walk)
    -- (after walking: turned to the jump + crouched for the push)
    p.tTurn = p.walkYaw and math.max(0.22, DP.CarTurnTime(math.AngleDifference(p.hopYaw, p.walkYaw))) or 0
    p.c0 = lap and 0 or 0.6
    p.S0 = DP.CarRootAt(hop, p.hopYaw, p.c0)
    p.E = to + Vector(0, 0, DP.CAR_ROOT_Z)
    local v0, Tb = DP.JumpArc(p.S0, p.E, DP.JUMP_G, DP.CAR_PUSH_DOWN, math.max(p.S0.z, p.E.z) + DP.CAR_APEX_DOWN + (top or 0))
    if not v0 then v0, Tb = DP.JumpArc(p.S0, p.E, DP.JUMP_G, DP.CAR_PUSH_DOWN, math.max(p.S0.z, p.E.z) + 10) end
    p.v0, p.F = v0, v0 and (DP.CAR_PUSH_DOWN + Tb) or 0.3
    p.total = p.stand + p.tWalk + p.tTurn + p.F + DP.CAR_OUT_LAND
    return p
end
DP.PUT_LEN = 0.7     -- down to the spot in front of you
DP.JUMP_LEN = 0.45   -- wiggling out: the same, quicker, a little hop at the end
-- a lift / put-down move is running (no scritching or putting down in the middle of it)
function DP.CarryBusy(pet)
    if not IsValid(pet) or not pet.GetLiftT then return false end
    return CurTime() < pet:GetLiftT() + math.max(DP.LIFT_LEN, pet:GetLiftLen()) or pet:GetPutT() > 0
end

-- may this player pick this cat up? (server: the real answer; client: for menus + hints)
function DP.CanCarry(ply, pet)
    if not IsValid(ply) or not IsValid(pet) or not ply:IsPlayer() then return false end
    if not DP.cv.carry:GetBool() then return false end
    if pet:GetOwnerPlayer() == ply or ply:IsAdmin() then return true end
    return pet:GetCanPickUp()
end

-- is this player carrying a cat right now? returns the cat
function DP.CarriedBy(ply)
    if not IsValid(ply) then return nil end
    for pet in pairs(DP.Pets) do
        if IsValid(pet) and pet.GetCarrier and pet:GetCarrier() == ply then return pet end
    end
    return nil
end

-- ============================================================
-- enums
-- ============================================================
DP.MODE_FOLLOW, DP.MODE_STAY, DP.MODE_SLEEP = 0, 1, 2
DP.ModeText = { [0] = "following", [1] = "staying", [2] = "sleeping" }

-- what she's doing right now (networked, clients use it for effects)
DP.ACT = {
    IDLE = 0, SLEEP = 1, CHASE = 2, HISS = 3, EAT = 4, BELLY = 5, CARRY = 6,
    ZOOM = 7, PLAY = 8, BOX = 9, GROOM = 10, MOURN = 11, GUARD = 12,
    HELD = 13, SQUIRM = 14, -- someone is carrying her (calm / wants down)
}

DP.EMOTE = { NONE = 0, ALERT = 1, HUH = 2, LOVE = 3, ANGRY = 4, SAD = 5, NOM = 6, ZOOM = 7, PURR = 8, HUNGRY = 9, SMUG = 10,
    OK = 11, DOWN = 12 }
-- her bubbles: feelings, not words (she's a cat). some show a little picture (heart, food bowl) instead of text
DP.EmoteText = {
    [1] = "!", [2] = "?", [3] = "", [4] = "!!", [5] = "...", [6] = "",
    [7] = "!!!", [8] = "", [9] = "?", [10] = ":3", [11] = ":3", [12] = "!?",
}
DP.EmoteIcon = { [3] = "heart", [6] = "bowl", [8] = "heart", [9] = "bowl" }

-- ============================================================
-- helpers
-- ============================================================

-- names: printable, max 20 chars, falls back to "doudou"
function DP.CleanName(s)
    s = tostring(s or "")
    s = string.gsub(s, "[%c\"\\;]", "")   -- (no quotes/semicolons: the name goes through a console command)
    s = string.Trim(s)
    if utf8 and utf8.len(s) and utf8.len(s) > 20 then
        s = string.sub(s, 1, utf8.offset(s, 21) - 1)
    elseif #s > 20 then
        s = string.sub(s, 1, 20)
    end
    if s == "" then s = "doudou" end
    return s
end

-- her shown name: the owner's name setting, but a coat with its own name (kesaw, maxwell) replaces the default "doudou".
-- a custom name always wins. (computed, never saved into the setting)
function DP.NameWithCoat(name, coat)
    name = DP.CleanName(name)
    local c = DP.Coats[tonumber(coat) or 1]
    if c and c.petName and string.lower(name) == "doudou" then return c.petName end
    return name
end

function DP.PetName(pet)
    if IsValid(pet) and pet.GetPetName then
        local n = pet:GetPetName()
        if n and n ~= "" then return n end
    end
    return "doudou"
end

-- other addons' coats + hats (the API is normally loaded first of all, by lua/autorun/!doudou_pet_api.lua)
if not DP.AddCoat then include("doudou_pet/sh_api.lua") end
DP.RebuildLooks()

