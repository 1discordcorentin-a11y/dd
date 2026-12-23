-- oink.industries
-- lua source: addons/ld_anomalies/lua/ld_anomalies/cl_research.lua
local A = LDAnomalies
local enabled = A.Enabled
local ambient = GetConVar("ld_anomalies_ambient")
local states = setmetatable({}, {__mode = "k"})
local imprints = {}
local rope = Material("cable/rope")
local cable = Material("cable/cable2")
local xray = Material("cable/xbeam")
local glow = Material("sprites/light_glow02_add")
local solid = CreateMaterial("LDAnomalies.ResearchSolid", "VertexLitGeneric", {
    ["$basetexture"] = "models/debug/debugwhite", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
    ["$translucent"] = "1", ["$nocull"] = "1", ["$envmap"] = "env_cubemap", ["$envmaptint"] = "[0.12 0.12 0.12]"
})
local chalk = Color(215, 205, 180, 200)
local amber = Color(210, 145, 80, 210)
local cyan = Color(115, 180, 200, 160)
local glass = Color(160, 205, 220, 135)
local dark = Color(35, 45, 50, 230)
local bubble = Color(150, 200, 215, 22)
local frame, budget = -1, 0

-- Fournit le petit cache d'une manifestation, sans ressources moteur permanentes. ent: Entity ; retourne table.
local function stateFor(ent)
    if not states[ent] then states[ent] = {charge = 0, trail = {}, nextSample = 0} end
    return states[ent]
end

-- Etend les bounds avant que le moteur ne puisse couper une manifestation. ent: Entity ; aucun retour.
function A.PreDrawResearch(ent)
    if ent.ResearchBounds then return end
    ent.ResearchBounds = true
    local mins, maxs = ent:GetModelBounds()
    ent:SetRenderBounds(mins - Vector(280, 280, 120), maxs + Vector(280, 280, 240))
end

-- Trace une courbe fermee dans un plan. origin,u,v: Vector, radius,width: number,
-- tint: Color, material: IMaterial|nil ; aucun retour.
local function ring(origin, u, v, radius, width, tint, material)
    render.SetMaterial(material or rope)
    local previous = origin + u * radius
    for index = 1, 40 do
        local phase = index / 40 * math.pi * 2
        local point = origin + (u * math.cos(phase) + v * math.sin(phase)) * radius
        render.DrawBeam(previous, point, width, 0, 1, tint)
        previous = point
    end
end

-- Dessine une feuille ou un fragment avec normales reelles. a,b,c: Vector, tint: Color ; aucun retour.
local function face(a, b, c, tint)
    local normal = (b - a):Cross(c - a):GetNormalized()
    mesh.Position(a) mesh.Normal(normal) mesh.Color(tint.r, tint.g, tint.b, tint.a) mesh.TexCoord(0, 0, 0) mesh.AdvanceVertex()
    mesh.Position(b) mesh.Normal(normal) mesh.Color(tint.r, tint.g, tint.b, tint.a) mesh.TexCoord(0, 1, 0) mesh.AdvanceVertex()
    mesh.Position(c) mesh.Normal(normal) mesh.Color(tint.r, tint.g, tint.b, tint.a) mesh.TexCoord(0, 0.5, 1) mesh.AdvanceVertex()
end

-- Tasse : echantillonnage visible entre l'original et son specimen. ent: Entity ; aucun retour.
local function drawCup(ent)
    local remaining = ent:GetAnomalyPulse() - CurTime()
    if remaining <= 0 then return end
    local origin = ent:WorldSpaceCenter() + Vector(0, 0, 15)
    local target = ent:GetAnomalyTarget()
    render.SetMaterial(rope)
    render.DrawBeam(target, origin, 0.8, 0, 1, chalk)
    for index = 1, 5 do
        local pos = LerpVector((CurTime() * 0.8 + index / 5) % 1, target, origin)
        render.SetMaterial(glow)
        render.DrawSprite(pos, 4, 4, amber)
    end
    ring(origin, ent:GetForward(), ent:GetRight(), 9 + math.sin(CurTime() * 5), 0.5, chalk)
end

-- Poupee : quatre fils courbes suivent les vrais coins du jouet en mouvement. ent: Entity ; aucun retour.
local function drawDoll(ent)
    local toy = ent:GetAnomalySubject()
    if not IsValid(toy) or ent:GetAnomalyCharge() <= 0 then return end
    local mins, maxs = toy:OBBMins(), toy:OBBMaxs()
    render.SetMaterial(rope)
    for index = 1, 4 do
        local x = index <= 2 and mins.x or maxs.x
        local y = index % 2 == 0 and mins.y or maxs.y
        local tip = toy:LocalToWorld(Vector(x, y, maxs.z))
        local hand = ent:WorldSpaceCenter() + ent:GetRight() * (index % 2 == 0 and -3 or 3) + Vector(0, 0, 4)
        local control = LerpVector(0.5, hand, tip) + Vector(0, 0, 36)
        local previous = hand
        for segment = 1, 16 do
            local t = segment / 16
            local pos = hand * ((1 - t) * (1 - t)) + control * (2 * t * (1 - t)) + tip * (t * t)
            render.DrawBeam(previous, pos, 0.45, 0, 1, chalk)
            previous = pos
        end
    end
end

-- Horloge : chronophotographie du vrai echantillon, mode enregistrement/retour. ent: Entity, state: table ; aucun retour.
local function drawClock(ent, state)
    local prop = ent:GetAnomalySubject()
    if not IsValid(prop) then state.trail = {} return end
    if CurTime() >= state.nextSample then
        state.nextSample = CurTime() + 0.15
        state.trail[#state.trail + 1] = {position = prop:GetPos(), angles = prop:GetAngles()}
        while #state.trail > 14 do table.remove(state.trail, 1) end
    end
    local tint = ent:GetAnomalyMode() == 2 and amber or cyan
    local previous = ent:WorldSpaceCenter()
    render.SetMaterial(rope)
    for index, sample in ipairs(state.trail) do
        if index % 2 == 0 then
            render.DrawWireframeBox(sample.position, sample.angles, prop:OBBMins(), prop:OBBMaxs(), tint, false)
        end
        render.DrawBeam(previous, sample.position, 0.4, 0, 1, tint)
        previous = sample.position
    end
    ring(ent:WorldSpaceCenter(), ent:GetRight(), ent:GetUp(), 22, 0.8, tint)
end

-- Globe : leve geometrique reel de la piece, mis a jour a 2 Hz. ent: Entity, state: table ; aucun retour.
local function drawGlobe(ent, state)
    if state.charge < 0.02 then return end
    local center = ent:WorldSpaceCenter()
    if CurTime() >= (state.nextSurvey or 0) then
        state.nextSurvey = CurTime() + 0.5
        state.survey = {}
        for index = 1, 20 do
            local direction = Angle(0, index / 20 * 360, 0):Forward()
            local trace = util.TraceLine({start = center, endpos = center + direction * 240, filter = ent, mask = MASK_SOLID_BRUSHONLY})
            state.survey[index] = {offset = (trace.HitPos - center) * 0.18, wall = trace.Hit}
        end
        state.people = {}
        for _, ply in ipairs(player.GetHumans()) do
            if ply:Alive() and ply:GetPos():DistToSqr(center) < 220 * 220 then
                local trace = util.TraceLine({start = center, endpos = ply:WorldSpaceCenter(), filter = ent})
                if not trace.Hit or trace.Entity == ply then state.people[#state.people + 1] = ply end
            end
        end
    end
    local origin = center + Vector(0, 0, 14 + state.charge * 10)
    local map = state.survey or {}
    render.SetMaterial(solid)
    mesh.Begin(MATERIAL_TRIANGLES, #map)
    for index, point in ipairs(map) do
        local nextPoint = map[index % #map + 1]
        face(origin, origin + point.offset, origin + nextPoint.offset, dark)
    end
    mesh.End()
    render.SetMaterial(cable)
    for index, point in ipairs(map) do
        local nextPoint = map[index % #map + 1]
        local a, b = origin + point.offset, origin + nextPoint.offset
        render.DrawBeam(a, b, 0.6, 0, 1, chalk)
        if point.wall then
            render.DrawBeam(a, a + Vector(0, 0, 18), 0.5, 0, 1, cyan)
            render.DrawBeam(a + Vector(0, 0, 18), b + Vector(0, 0, 18), 0.5, 0, 1, cyan)
        end
    end
    render.SetMaterial(solid)
    for _, ply in ipairs(state.people or {}) do
        if IsValid(ply) then
            local delta = ply:GetPos() - center
            delta.z = 0
            local pos = origin + delta * 0.18
            render.DrawSphere(pos + Vector(0, 0, 9), 2, 8, 6, amber)
            render.DrawBox(pos + Vector(0, 0, 4), Angle(0, ply:EyeAngles().y, 0), Vector(-1.5, -1, -4), Vector(1.5, 1, 3), chalk)
        end
    end
end

-- Pierre : fractures minerales et front de decharge, pas un simple halo. ent: Entity, state: table ; aucun retour.
local function drawStone(ent, state)
    local q = state.charge
    local center = ent:WorldSpaceCenter()
    local radius = math.min(80, (ent:OBBMaxs() - ent:OBBMins()):Length() * 0.35)
    if q > 0.02 then
        render.SetMaterial(solid)
        mesh.Begin(MATERIAL_TRIANGLES, 12)
        for index = 1, 12 do
            local phase = index / 12 * math.pi * 2
            local radial = Vector(math.cos(phase), math.sin(phase), 0.3)
            local tangent = Vector(-math.sin(phase), math.cos(phase), 0)
            local root = center + radial * radius
            face(root - tangent * 3, root + tangent * 3, root + radial * (8 + q * 25), amber)
        end
        mesh.End()
    end
    local remaining = ent:GetAnomalyPulse() - CurTime()
    if remaining > 0 then ring(center, Vector(1, 0, 0), Vector(0, 1, 0), (1.5 - remaining) * 120, 2, amber, xray) end
end

-- Flacon : membrane du sujet, rendue independamment de la distance au flacon. ply: Player ; aucun retour.
local function drawFlask(ply)
    local center = ply:WorldSpaceCenter()
    render.SetMaterial(solid)
    render.DrawSphere(center, 34, 20, 14, bubble)
    render.DrawWireframeSphere(center, 34, 16, 8, glass, false)
    render.SetMaterial(glow)
    for index = 1, 14 do
        local phase = index * 2.39996
        local pos = center + Vector(math.cos(phase) * 28, math.sin(phase) * 28, ((CurTime() * 24 + index * 7) % 60) - 30)
        render.DrawSprite(pos, 2, 4, cyan)
    end
end

-- Boitier : deux volumes materialises aux emplacements permutes. ent: Entity ; aucun retour.
local function drawExchange(ent)
    local remaining = ent:GetAnomalyPulse() - CurTime()
    if remaining <= 0 then
        local origin = ent:GetPos() + Vector(0, 0, 2)
        ring(origin - ent:GetRight() * 50, Vector(1, 0, 0), Vector(0, 1, 0), 14, 0.6, cyan, cable)
        ring(origin + ent:GetRight() * 50, Vector(1, 0, 0), Vector(0, 1, 0), 14, 0.6, amber, cable)
        return
    end
    local a, b = ent:GetAnomalyAnchor(), ent:GetAnomalyTarget()
    ring(a + Vector(0, 0, 10), Vector(1, 0, 0), Vector(0, 1, 0), 12 + remaining * 5, 0.8, cyan, cable)
    ring(b + Vector(0, 0, 10), Vector(1, 0, 0), Vector(0, 1, 0), 12 + remaining * 5, 0.8, amber, cable)
    render.SetMaterial(cable)
    render.DrawBeam(a, b, remaining * 0.7, 0, 1, chalk)
end

local drawers = {cup = drawCup, doll = drawDoll, clock = drawClock, globe = drawGlobe, stone = drawStone,
    memory = drawExchange}

-- Dessine au plus huit experiences proches par image. ent: Entity ; aucun retour.
function A.DrawResearch(ent)
    if not enabled:GetBool() or not ambient:GetBool() or ent:IsDormant() or EyePos():DistToSqr(ent:GetPos()) > 650 * 650 then return end
    local currentFrame = FrameNumber()
    if currentFrame ~= frame then frame, budget = currentFrame, 0 end
    if budget >= 8 then return end
    local drawer = drawers[ent.AnomalyKind]
    if not drawer then return end
    budget = budget + 1
    local state = stateFor(ent)
    state.charge = Lerp(math.min(FrameTime() * 8, 1), state.charge, ent:GetAnomalyCharge())
    drawer(ent, state)
end

-- Selectionne une vraie animation d'attente au lieu de la sequence de reference. model: Entity ; retourne boolean.
function A.SetResearchIdle(model)
    local sequence = model:SelectWeightedSequence(ACT_IDLE)
    if sequence < 0 then
        for _, name in ipairs({"idle_all_01", "idle_subtle", "idle_unarmed", "Idle01", "idle"}) do
            local candidate = model:LookupSequence(name)
            if candidate >= 0 then sequence = candidate break end
        end
    end
    if sequence < 0 then return false end
    model:ResetSequence(sequence)
    model:SetCycle(0)
    model:SetPlaybackRate(1)
    return true
end

-- Cree le patient sans visage seulement pour le sujet du crane. state: table ; aucun retour.
function A.StartResearchExposure(state)
    if state.id == 2 then state.echoes = {} return end
    if state.id ~= 7 then return end
    local ply = LocalPlayer()
    local start = state.source:WorldSpaceCenter() + Vector(0, 0, 35)
    local side = ply:EyeAngles():Right()
    local destination = start + side * 90
    local space = util.TraceHull({start = start, endpos = destination, mins = Vector(-16, -16, 0), maxs = Vector(16, 16, 72),
        filter = {ply, state.source}, mask = MASK_SOLID})
    local floor = util.TraceLine({start = space.HitPos, endpos = space.HitPos - Vector(0, 0, 100),
        filter = {ply, state.source}, mask = MASK_SOLID_BRUSHONLY})
    if not floor.Hit or space.StartSolid then return end
    state.position = floor.HitPos
    state.model = ClientsideModel("models/Humans/Group01/male_07.mdl", RENDERGROUP_TRANSLUCENT)
    if not IsValid(state.model) then return end
    state.model:SetNoDraw(true)
    state.model:SetMaterial("models/debug/debugwhite")
    state.model:SetPos(state.position)
    if not A.SetResearchIdle(state.model) then state.model:Remove() state.model = nil return end
    state.opacity = 0
end

-- Libere le modele prive du crane. state: table|nil ; aucun retour.
function A.StopResearchExposure(state)
    if state and IsValid(state.model) then state.model:Remove() end
end

-- Module la silhouette peripherique sans filtre d'ecran. state: table ; aucun retour.
function A.ThinkResearchExposure(state)
    if state.id == 2 then
        for index = #(state.echoes or {}), 1, -1 do
            local echo = state.echoes[index]
            if CurTime() >= echo.at then
                sound.Play(echo.path, echo.position, 65, 75, echo.volume)
                table.remove(state.echoes, index)
            end
        end
        return
    end
    if state.id ~= 7 or not IsValid(state.model) then return end
    local ply = LocalPlayer()
    local delta = state.position + Vector(0, 0, 45) - ply:EyePos()
    local dot = ply:GetAimVector():Dot(delta:GetNormalized())
    if dot >= 0.75 then
        state.opacity = 0
    else
        local target = dot > 0.05 and 0.65 or 0
        state.opacity = Lerp(math.min(FrameTime() * 7, 1), state.opacity, target)
    end
    state.model:SetAngles(Angle(0, (ply:GetPos() - state.position):Angle().y, 0))
    state.model:FrameAdvance(FrameTime())
end

-- Dessine un patient opaque a la lumiere, mais qui disparait sous le regard direct. state: table ; aucun retour.
function A.DrawResearchExposure(state)
    if state.id ~= 7 or not IsValid(state.model) or (state.opacity or 0) < 0.01 then return end
    render.SetBlend(state.opacity)
    render.SetColorModulation(0.035, 0.04, 0.045)
    state.model:SetupBones()
    state.model:DrawModel()
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
end

-- Retire une empreinte et son modele, sans laisser de ressource client. index: number ; aucun retour.
local function removeImprint(index)
    local imprint = table.remove(imprints, index)
    if imprint and IsValid(imprint.model) then imprint.model:Remove() end
end

-- Recoit uniquement les photographies de passages valides cote serveur. Aucun parametre ni retour.
net.Receive("LDAnomalies.Imprint", function()
    local source, ply = net.ReadEntity(), net.ReadEntity()
    local position, angles = net.ReadVector(), net.ReadAngle()
    local sequence, cycle = net.ReadUInt(16), net.ReadFloat()
    if not enabled:GetBool() or not ambient:GetBool() or not IsValid(source) or not IsValid(ply)
        or source:GetClass() ~= "ld_anomaly_11" then return end
    local perSource = 0
    for index = #imprints, 1, -1 do
        if imprints[index].source == source then
            perSource = perSource + 1
            if perSource >= 3 then removeImprint(index) end
        end
    end
    while #imprints >= 12 do removeImprint(1) end
    local model = ClientsideModel(ply:GetModel(), RENDERGROUP_TRANSLUCENT)
    if not IsValid(model) then return end
    model:SetNoDraw(true)
    model:SetPos(position)
    model:SetAngles(angles)
    model:SetSkin(ply:GetSkin())
    for _, body in ipairs(ply:GetBodyGroups()) do model:SetBodygroup(body.id, ply:GetBodygroup(body.id)) end
    model:SetMaterial("models/debug/debugwhite")
    model:SetSequence(sequence)
    model:SetCycle(cycle)
    imprints[#imprints + 1] = {source = source, model = model, expiry = CurTime() + 8}
end)

-- Dessine les empreintes avec leurs propres poses et une disparition progressive. depth,skybox: boolean ; aucun retour.
hook.Add("PostDrawTranslucentRenderables", "LDAnomalies.Imprints", function(depth, skybox)
    if depth or skybox or #imprints == 0 or not enabled:GetBool() or not ambient:GetBool() then return end
    for _, imprint in ipairs(imprints) do
        if IsValid(imprint.model) and IsValid(imprint.source) then
            render.SetBlend(math.Clamp(imprint.expiry - CurTime(), 0, 1) * 0.42)
            render.SetColorModulation(0.65, 0.75, 0.8)
            imprint.model:SetupBones()
            imprint.model:DrawModel()
        end
    end
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
end)

-- Laisse les pas normaux et memorise leur position pour un echo prive. ply: Player, pos: Vector,
-- foot: number, path: string, volume: number ; aucun retour.
hook.Remove("PlayerFootstep", "LDAnomalies.Ventriloquist")
hook.Add("PlayerFootstep", "LDAnomalies.FollowingSteps", function(ply, pos, foot, path, volume)
    if ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
    local state = A.CurrentExposure and A.CurrentExposure()
    if not state or state.id ~= 2 or not state.echoes or #state.echoes >= 16 then return end
    state.echoes[#state.echoes + 1] = {
        at = CurTime() + 1.5, position = Vector(pos.x, pos.y, pos.z), path = path,
        volume = math.Clamp((volume or 0.5) * 2, 0, 1)
    }
end)

-- Purge les modeles meme hors champ, a l'expiration ou desactivation. Aucun parametre ni retour.
hook.Add("Think", "LDAnomalies.ResearchExpiry", function()
    for index = #imprints, 1, -1 do
        local item = imprints[index]
        if not enabled:GetBool() or not ambient:GetBool() or not IsValid(item.source) or CurTime() >= item.expiry then removeImprint(index) end
    end
end)
-- Vide toutes les empreintes au nettoyage de carte. Aucun parametre ni retour.
hook.Add("PreCleanupMap", "LDAnomalies.ResearchCleanup", function()
    for index = #imprints, 1, -1 do removeImprint(index) end
    states = setmetatable({}, {__mode = "k"})
end)

-- Suit les sujets du flacon dans leur PVS, meme quand le flacon est hors champ ou tres loin.
-- depth,skybox: boolean ; aucun retour.
hook.Add("PostDrawTranslucentRenderables", "LDAnomalies.BuoyantSubjects", function(depth, skybox)
    if depth or skybox or not enabled:GetBool() or not ambient:GetBool() then return end
    local now = CurTime()
    local eye
    for _, ply in player.Iterator() do
        if IsValid(ply) and ply:GetNW2Float("LDAnomalyFloatUntil", 0) > now
            and not ply:IsBot() and ply:Alive() and not ply:IsDormant() then
            eye = eye or EyePos()
            if eye:DistToSqr(ply:GetPos()) < 650 * 650 then drawFlask(ply) end
        end
    end
end)

