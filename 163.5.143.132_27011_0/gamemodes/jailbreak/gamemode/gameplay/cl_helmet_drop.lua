-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/gameplay/cl_helmet_drop.lua
-- The helmet really falls off when a bullet knocks it off (user 2026-12-23). Client side only: the server sends
-- one small message (gameplay/sv_helmet.lua, net JailBreak:HelmetDrop, to players in sight), each client throws
-- its own copy. No server entity, no collision with players, nothing to pick up.
-- No helmet prop exists in our content: the falling helmet is a copy of the victim's own model where every
-- material is invisible except the helmet ones (GameplayConfig.bodygroups.models[model].helmetMaterials),
-- and every bone sits on one moving matrix, so the helmet keeps its place around the head bone.
local INVISIBLE = CreateMaterial("jb_helmet_drop_invisible", "VertexLitGeneric", {
    ["$basetexture"] = "color/white", ["$alpha"] = "0", ["$translucent"] = "1", ["$no_draw"] = "1",
})
local HEAD = "ValveBiped.Bip01_Head1"
local drops = {}

local function Cfg() return JailBreak.GameplayConfig.helmet.drop end

local function Remove(i)
    local d = drops[i]
    if IsValid(d.ent) then d.ent:Remove() end
    table.remove(drops, i)
end

-- Bodygroups of the copy: the helmet on, every other bodygroup on an empty submodel when it has one
local function SetupBodygroups(ent, mcfg)
    local helmet = {}
    for name, values in pairs(mcfg.helmet or {}) do helmet[name] = istable(values) and values[1] or values end
    for _, bg in ipairs(ent:GetBodyGroups() or {}) do
        if helmet[bg.name] then
            ent:SetBodygroup(bg.id, helmet[bg.name])
        else
            for sub, smd in pairs(bg.submodels or {}) do
                if smd == "" then ent:SetBodygroup(bg.id, sub) break end
            end
        end
    end
end

local function HideAllButHelmet(ent, mcfg)
    local keep = {}
    for _, m in ipairs(mcfg.helmetMaterials) do keep[string.lower(m)] = true end
    for i, path in ipairs(ent:GetMaterials() or {}) do
        if not keep[string.lower(string.GetFileFromFilename(path))] then ent:SetSubMaterial(i - 1, "!jb_helmet_drop_invisible") end
    end
end

net.Receive("JailBreak:HelmetDrop", function()
    local victim = Entity(net.ReadUInt(8))
    local dir = net.ReadNormal()
    if not IsValid(victim) then return end
    victim = JailBreak:BodyOf(victim) or victim -- tased: it falls from the head of his ragdoll
    local model = string.lower(victim:GetModel() or "")
    local mcfg = JailBreak.GameplayConfig.bodygroups.models[model]
    if not mcfg or not mcfg.helmetMaterials then return end

    -- Start = the head bone as it is now
    local bone = victim:LookupBone(HEAD)
    if not bone then return end
    victim:SetupBones()
    local m = victim:GetBoneMatrix(bone)
    if not m then return end

    local ent = ClientsideModel(model, RENDERGROUP_TRANSLUCENT)
    if not IsValid(ent) then return end
    ent:SetNoDraw(false)
    ent:DrawShadow(false)
    ent:SetRenderMode(RENDERMODE_TRANSCOLOR)
    SetupBodygroups(ent, mcfg)
    HideAllButHelmet(ent, mcfg)

    local cfg = Cfg()
    local d = {
        ent = ent, pos = m:GetTranslation(), ang = m:GetAngles(), born = CurTime(), rest = false,
        vel = dir * cfg.speed + Vector(0, 0, cfg.up) + VectorRand() * 30,
        spin = Angle(math.Rand(-500, 500), math.Rand(-500, 500), math.Rand(-500, 500)),
    }
    ent:SetPos(d.pos)
    ent:SetRenderBounds(Vector(-16, -16, -16), Vector(16, 16, 16))
    -- every bone on the helmet's own matrix (the helmet mesh follows the head bone)
    ent:AddCallback("BuildBonePositions", function(e, count)
        local mat = Matrix()
        mat:SetTranslation(d.pos)
        mat:SetAngles(d.ang)
        for i = 0, count - 1 do
            if e:GetBoneName(i) ~= "__INVALIDBONE__" then e:SetBoneMatrix(i, mat) end
        end
    end)

    drops[#drops + 1] = d
    while #drops > cfg.max do Remove(1) end
end)

local TRACE = { mask = MASK_SOLID_BRUSHONLY }

JailBreak.AddHook("Think", function(self)
    if #drops == 0 then return end
    local cfg, now, dt = Cfg(), CurTime(), FrameTime()
    for i = #drops, 1, -1 do
        local d = drops[i]
        local age = now - d.born
        if age >= cfg.life or not IsValid(d.ent) then
            Remove(i)
        else
            if not d.rest and dt > 0 then
                d.vel.z = d.vel.z - cfg.gravity * dt
                local nextPos = d.pos + d.vel * dt
                TRACE.start, TRACE.endpos = d.pos, nextPos
                local tr = util.TraceLine(TRACE)
                if tr.Hit then
                    -- bounce: mirror the speed on the surface, keep a part of it
                    local n = tr.HitNormal
                    d.vel = (d.vel - 2 * d.vel:Dot(n) * n) * cfg.bounce
                    d.spin = d.spin * 0.5
                    d.pos = tr.HitPos + n * 3
                    if n.z > 0.7 and d.vel:Length() < 40 then d.rest = true end
                else
                    d.pos = nextPos
                end
                d.ang = d.ang + d.spin * dt
            end
            d.ent:SetPos(d.pos)
            local left = cfg.life - age
            if left < cfg.fade then
                d.ent:SetColor(Color(255, 255, 255, math.max(0, 255 * left / cfg.fade)))
            end
        end
    end
end, "HelmetDrop_Think")

-- Map change / gamemode reload: no copy left behind
JailBreak.AddHook("ShutDown", function() for i = #drops, 1, -1 do Remove(i) end end, "HelmetDrop_Clean")

