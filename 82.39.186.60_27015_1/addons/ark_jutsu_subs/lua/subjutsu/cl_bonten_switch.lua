-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_bonten_switch.lua
-- L'aureole n'appartient qu'au lanceur : personne d'autre ne recoit le
-- message, donc personne d'autre ne peut la dessiner. L'adversaire marque ne
-- doit rien savoir — ni anneau, ni compte a rebours, ni ligne de chat.
local active, cache = {}, {}
local material = Material("sprites/physbeam")
local function forget(p) cache[p] = nil end

local function oublier()
    for p in pairs(active) do active[p] = nil end
    for p in pairs(cache) do forget(p) end
end

net.Receive("ArkBontenMarque", function()
    local cible = net.ReadEntity()
    local fin = net.ReadFloat()
    oublier()
    if fin <= CurTime() then return end
    local moi = LocalPlayer()
    if IsValid(moi) then active[moi] = fin end
    if IsValid(cible) then active[cible] = fin end
end)

local function geometry(p, cfg)
    local model = p:GetModel()
    local data = cache[p]
    if data and data.model == model and data.segments == cfg.halo_segments then return data end
    data = {model=model, segments=cfg.halo_segments,
        bone=p:LookupBone("ValveBiped.Bip01_Head1") or false, points={}, offsets={}}
    for i=0,cfg.halo_segments do
        local theta = i / cfg.halo_segments * math.pi * 2
        data.offsets[i+1] = Vector(math.cos(theta)*cfg.halo_radius, math.sin(theta)*cfg.halo_radius, 0)
        data.points[i+1] = Vector()
    end
    cache[p] = data
    return data
end

local function beam(data, width, color)
    render.StartBeam(#data.points)
    for i, point in ipairs(data.points) do render.AddBeam(point, width, (i-1)/data.segments, color) end
    render.EndBeam()
end

hook.Add("PostDrawTranslucentRenderables", "ArkBonten_Halos", function(depth, sky)
    if depth or sky or not next(active) then return end
    local cfg = ARK_BONTEN and ARK_BONTEN.Config and ARK_BONTEN.Config(1)
    if not cfg then return end
    local now, eye = CurTime(), EyePos()
    render.SetMaterial(material)
    for p, fin in pairs(active) do
        if not IsValid(p) or fin <= now then
            active[p] = nil
            forget(p)
        elseif p:Alive() and not p:IsDormant()
            and eye:DistToSqr(p:GetPos()) <= cfg.halo_cull_distance*cfg.halo_cull_distance then
            local data = geometry(p, cfg)
            local head = data.bone and p:GetBonePosition(data.bone) or p:EyePos()
            if not head then head = p:EyePos() end
            local height = cfg.halo_height + math.sin(now*cfg.halo_bob_speed)*cfg.halo_bob_height
            for i, point in ipairs(data.points) do
                point:Set(head)
                point:Add(data.offsets[i])
                point.z = point.z + height
            end
            beam(data, cfg.halo_width, cfg.halo_color)
            beam(data, cfg.halo_core_width, cfg.halo_core_color)
        end
    end
end)
hook.Add("EntityRemoved", "ArkBonten_HaloRemoved", function(p) active[p]=nil; forget(p) end)
hook.Add("PreCleanupMap", "ArkBonten_HaloCleanup", oublier)

