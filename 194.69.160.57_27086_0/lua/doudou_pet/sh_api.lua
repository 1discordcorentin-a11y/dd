-- oink.industries
-- lua source: lua/doudou_pet/sh_api.lua
-- Doudou Pet: the public API for other addons (2026-10-06, Workshop request "support for other developers to make
-- their own skins"). Other addons add coats (fur) and hats for her with
--     DoudouPet.AddCoat(id, { name = ..., face = ..., face_closed = ..., headback = ..., atlas = ..., icon = ... })
--     DoudouPet.AddHat(id, { name = ..., model = ..., pos = Vector(), ang = Angle(), scale = 1 })
-- from a shared Lua file: lua/doudou_pet/coats/<anything>.lua in their addon (the pet loads those itself, after its
-- own settings, on both sides), or their own lua/autorun file (any load order: this file is loaded first, by
-- lua/autorun/!doudou_pet_api.lua, and until the pet's settings exist the calls are only kept here; sh_config.lua's
-- DP.RebuildLooks adds them). How-to + a template addon + uv guides: _dev/doudou_pet/coat_kit.
-- Her own coats stay exactly as they were: an added coat only swaps her materials on the client while it's picked
-- (cl_looks.lua DP.SetCoatSkin), her model and its skins are never touched.
DoudouPet = DoudouPet or {}
local DP = DoudouPet

DP.API_VERSION = 1
-- other addons' coats + hats, in the order they were added (they survive a lua refresh of the pet's files)
DP.CustomCoats = DP.CustomCoats or { order = {}, defs = {} }
DP.CustomHats = DP.CustomHats or { order = {}, defs = {} }

local function Warn(msg)
    ErrorNoHalt("[Doudou Pet] " .. msg .. "\n")
end

-- ids: lower case letters, digits, _ and - (they go through a console command), max 32
local function CleanId(id, what)
    if not isstring(id) then Warn(what .. ": the id must be a string") return nil end
    id = string.lower(string.Trim(id))
    if id == "" or #id > 32 or not string.match(id, "^[%w_%-]+$") then
        Warn(what .. ": bad id \"" .. id .. "\" (letters, digits, _ and - only, max 32)")
        return nil
    end
    return id
end

-- a material path the way Material() / SetSubMaterial want it: no "materials/", no ".vmt", forward slashes
local function MatPath(p)
    if not isstring(p) or p == "" then return nil end
    p = string.gsub(string.Trim(p), "\\", "/")
    p = string.gsub(p, "^materials/", "")
    p = string.gsub(p, "%.vmt$", "")
    return p
end
-- a png / any file under materials/ (for the menu face): no "materials/" in front
local function PngPath(p)
    if not isstring(p) or p == "" then return nil end
    p = string.gsub(string.Trim(p), "\\", "/")
    return (string.gsub(p, "^materials/", ""))
end

local function Text(s, fallback, max)
    if not isstring(s) or string.Trim(s) == "" then return fallback end
    s = string.Trim((string.gsub(s, "[%c]", ""))) -- (extra parentheses: gsub's count would be Trim's char)
    if #s > (max or 40) then s = string.sub(s, 1, max or 40) end
    return s
end

local function Changed()
    if DP.RebuildLooks then DP.RebuildLooks() end
end

-- add (or replace) a coat. def fields (all optional except at least one texture):
--   name        shown in the menus (default: the id)
--   face        her face, eyes open          (material path, like "models/mycoat/face")
--   face_closed her face, eyes shut          (blinks, naps, happy squints)
--   headback    the back of her head + the face's outer rim
--   atlas       her body, legs, tail, the backs of her ears, her neck
--   icon        a round 128x128 png of her face for the menus + HUD, path under materials/ ("mycoat/icon.png")
--   petName     her default name "doudou" shows as this with the coat (like the kesaw coat). a custom name wins
--   base        a built-in coat id for every texture you leave out + for players who don't have your textures
--               (default "doudou")
--   aliases     other words for it in "!doudou skin <word>" ({ "word", ... })
-- returns true when it was added
function DP.AddCoat(id, def)
    id = CleanId(id, "AddCoat")
    if not id then return false end
    if not istable(def) then Warn("AddCoat(\"" .. id .. "\"): the second argument must be a table") return false end
    if DP.BUILTIN_COATS and DP.CoatIndex and DP.CoatIndex[id] and DP.CoatIndex[id] <= DP.BUILTIN_COATS then
        Warn("AddCoat(\"" .. id .. "\"): that's one of her own coats, pick another id")
        return false
    end
    local d = {
        id = id,
        name = Text(def.name, id, 40),
        face = MatPath(def.face),
        face_closed = MatPath(def.face_closed),
        headback = MatPath(def.headback),
        atlas = MatPath(def.atlas),
        icon = PngPath(def.icon),
        petName = Text(def.petName, nil, 20),
        base = isstring(def.base) and string.lower(string.Trim(def.base)) or "doudou",
        aliases = {},
    }
    if not (d.face or d.face_closed or d.headback or d.atlas) then
        Warn("AddCoat(\"" .. id .. "\"): no textures given (face / face_closed / headback / atlas)")
        return false
    end
    -- (eyes shut without its own texture: the open face would never blink. use the open face for both then)
    if d.face and not d.face_closed then d.face_closed = d.face end
    if istable(def.aliases) then
        for _, a in ipairs(def.aliases) do
            a = isstring(a) and string.lower(string.Trim(a)) or ""
            if a ~= "" and string.match(a, "^[%w_%-]+$") then d.aliases[#d.aliases + 1] = a end
        end
    end
    local C = DP.CustomCoats
    if not C.defs[id] then C.order[#C.order + 1] = id end
    C.defs[id] = d
    Changed()
    return true
end

-- add (or replace) a hat. It sits on her head by itself: its base (the lowest round part of the model) is sized to fit
-- between her ears, put on her middle line, tilted to follow her head and lowered until it touches; her head never
-- pokes up through it (a flat brim rests on her head, its edge over her sides) (cl_looks.lua DP.SeatHat). def fields:
--   name      shown in the menus (default: the id)
--   model     the hat model ("models/myhats/hat.mdl"). required
--   scale     size, 1 = its base fits between her ears (1.3 = a bit bigger)
--   pos       a nudge after it's seated: Vector(x = toward her nose, y = to her left, z = up). it stays on her head
--             when moved along x / y. Vector(0, 0, -0.2) = a little deeper, Vector(0.5, 0, 0) = more on her forehead
--   ang       extra tilt after it's seated: Angle(pitch = top leans toward her nose, yaw = turn, roll = top leans
--             to her right). it stays seated
--   turn      turns the model first (degrees), for models whose front isn't +x (Gmod's player hats: 90)
--   orient    Angle(...) instead of turn, for models lying on their side or upside down (applied first)
--   color     tint for models with Gmod's PlayerColor proxy (Color or a 0-1 Vector)
--   skin, bodygroups (a string like "0102", see Entity:SetBodyGroups)
--   seat      false = no seating: pos / ang / scale are then exactly where it goes in her head bone's space (the
--             middle of her head is 0 0 0, its top z ~4.3, her ears at y +-2.3..4.9; the built-in crown sits at
--             pos Vector(0.8, 0, 3.6), ang Angle(14, 0, 0), scale 1.25)
-- hanging bits under the base (a tassel, a strap) are left out of the seating and may poke into her head.
-- returns true when it was added
function DP.AddHat(id, def)
    id = CleanId(id, "AddHat")
    if not id then return false end
    if not istable(def) then Warn("AddHat(\"" .. id .. "\"): the second argument must be a table") return false end
    if DP.BUILTIN_HATS and DP.HatIndex and DP.HatIndex[id] and DP.HatIndex[id] <= DP.BUILTIN_HATS then
        Warn("AddHat(\"" .. id .. "\"): that's one of her own hats, pick another id")
        return false
    end
    local mdl = def.model or def.mdl
    if not isstring(mdl) or not string.match(string.lower(mdl), "%.mdl$") then
        Warn("AddHat(\"" .. id .. "\"): model must be a .mdl path")
        return false
    end
    mdl = string.gsub(string.Trim(mdl), "\\", "/")
    local manual = def.seat == false
    local pos = isvector(def.pos) and def.pos or (manual and Vector(tonumber(def.x) or 0, tonumber(def.y) or 0, tonumber(def.z) or 4) or Vector(0, 0, 0))
    local ang = isangle(def.ang) and def.ang or Angle(tonumber(def.p) or 0, tonumber(def.yw) or 0, tonumber(def.r) or 0)
    local orient = isangle(def.orient) and def.orient or nil
    local turn = tonumber(def.turn or def.myaw)
    local scale = tonumber(def.scale or def.s) or 1
    local col = def.color or def.col
    if IsColor and IsColor(col) or (istable(col) and col.r) then
        col = Vector(col.r / 255, col.g / 255, col.b / 255)
    elseif not isvector(col) then
        col = nil
    end
    local d = {
        id = id,
        name = Text(def.name, id, 40),
        -- (the same fields as the built-in hats' DP.HatPlace in cl_looks.lua: used as they are with seat = false)
        place = {
            mdl = mdl, x = pos.x, y = pos.y, z = pos.z, p = ang.p, yw = ang.y, r = ang.r,
            s = scale, myaw = not orient and turn or nil, orient = orient, col = col,
            skin = tonumber(def.skin), bodygroups = isstring(def.bodygroups) and def.bodygroups or nil,
        },
        -- (seated on her head: worked out on each client, cl_looks.lua DP.SeatHat)
        auto = not manual and { nudge = Vector(pos), ang = Angle(ang.p, ang.y, ang.r), scale = scale,
            orient = orient or Angle(0, turn or 0, 0) } or nil,
    }
    local H = DP.CustomHats
    if not H.defs[id] then H.order[#H.order + 1] = id end
    H.defs[id] = d
    Changed()
    return true
end

