-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/gameplay/sh_precache.lua
-- Precache of the craftable / lootable ArcCW weapons (user report 2026-12-15: the game froze when a weapon
-- was crafted, or on its first shot). Models, sounds and particles are loaded once when the player joins,
-- not the first time they are needed. The list is every weapon of the attachment filter
-- (arccw/sh_arccw_attachments.lua) and the attachments it allows.
local models, sounds, particles = {}, {}, {}

local function AddModel(m) if isstring(m) and m ~= "" then models[m] = true end end
local function AddSound(s)
    if isstring(s) and s ~= "" then sounds[s] = true
    elseif istable(s) then for _, v in pairs(s) do AddSound(v) end end
end
local function AddParticle(p) if isstring(p) and p ~= "" then particles[p] = true end end

local function Collect()
    models, sounds, particles = {}, {}, {}
    local atts = {}
    for class, loadout in pairs(JailBreak.ArcCWLoadouts or {}) do
        local w = weapons.Get(class) -- merged with its base: inherited fields are there too
        if w then
            AddModel(w.ViewModel) AddModel(w.WorldModel) AddModel(w.MirrorVMWM and w.WMOverride)
            AddModel(w.ShellModel)
            AddSound(w.ShootSound) AddSound(w.ShootSoundSilenced) AddSound(w.DistantShootSound)
            AddSound(w.DistantShootSoundSilenced) AddSound(w.FirstShootSound) AddSound(w.ShootDrySound)
            AddSound(w.ShellSounds)
            AddParticle(w.MuzzleEffect) AddParticle(w.GMMuzzleEffect)
            for _, anim in pairs(istable(w.Animations) and w.Animations or {}) do
                for _, snd in ipairs(istable(anim.SoundTable) and anim.SoundTable or {}) do AddSound(snd.s) end
            end
        end
        for _, list in pairs(loadout) do
            if istable(list) then for _, att in ipairs(list) do atts[att] = true end end
        end
    end
    local tbl = ArcCW and ArcCW.AttachmentTable or {}
    for att in pairs(atts) do
        local a = tbl[att]
        if a then AddModel(a.Model) AddModel(a.DroppedModel) AddSound(a.ShootSound) AddSound(a.ShootSoundSilenced) end
    end
end

local function PrecacheAll()
    Collect()
    for m in pairs(models) do util.PrecacheModel(m) end
    for s in pairs(sounds) do util.PrecacheSound(s) end
    for p in pairs(particles) do PrecacheParticleSystem(p) end
    return table.Count(models), table.Count(sounds), table.Count(particles)
end

if SERVER then
    JailBreak.AddHook("InitPostEntity", function()
        timer.Simple(2, function()
            local m, s, p = PrecacheAll()
            MsgN("[JailBreak] precached ", m, " models, ", s, " sounds, ", p, " particles")
        end)
    end, "Precache")
    return
end

-- Client: precaching a model loads the mesh, but its textures are only loaded the first time it is drawn.
-- So every model is also drawn once into a small hidden render target, a few per frame.
local queue, rt, csent = nil, nil, nil

JailBreak.AddHook("InitPostEntity", function()
    timer.Simple(3, function()
        PrecacheAll()
        queue = table.GetKeys(models)
    end)
end, "Precache")

JailBreak.AddHook("HUDPaint", function()
    if not queue then return end
    if #queue == 0 then
        queue = nil
        if IsValid(csent) then csent:Remove() end
        return
    end
    rt = rt or GetRenderTarget("jb_precache_rt", 64, 64)
    if not IsValid(csent) then
        csent = ClientsideModel("models/error.mdl", RENDERGROUP_OPAQUE)
        if not IsValid(csent) then queue = nil return end
        csent:SetNoDraw(true)
    end
    render.PushRenderTarget(rt)
    cam.Start3D(Vector(-80, 0, 0), Angle(0, 0, 0), 60, 0, 0, 64, 64)
    for _ = 1, 3 do
        local m = table.remove(queue)
        if not m then break end
        csent:SetModel(m)
        csent:SetPos(vector_origin)
        csent:SetupBones()
        csent:DrawModel()
    end
    cam.End3D()
    render.PopRenderTarget()
end, "Precache")

concommand.Add("jb_precache_info", function()
    local m, s, p = PrecacheAll()
    print("[JailBreak] precache: " .. m .. " models, " .. s .. " sounds, " .. p .. " particles")
end)

