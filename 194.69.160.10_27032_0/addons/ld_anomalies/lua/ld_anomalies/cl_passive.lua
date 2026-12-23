-- oink.industries
-- lua source: addons/ld_anomalies/lua/ld_anomalies/cl_passive.lua
local A = LDAnomalies
local states = setmetatable({}, {__mode = "k"})
local enabled = A.Enabled
local visible = CreateClientConVar("ld_anomalies_ambient", "1", true, false, "Show passive anomaly manifestations.", 0, 1)
local whiteTexture = "models/debug/debugwhite"
local metal = CreateMaterial("LDAnomalies.PassiveMetal", "VertexLitGeneric", {
    ["$basetexture"] = whiteTexture, ["$envmap"] = "env_cubemap", ["$envmaptint"] = "[0.35 0.3 0.25]",
    ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$nocull"] = "1"
})
local liquid = CreateMaterial("LDAnomalies.PassiveWater", "VertexLitGeneric", {
    ["$basetexture"] = whiteTexture, ["$envmap"] = "env_cubemap", ["$envmaptint"] = "[0.6 0.7 0.8]",
    ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1"
})
local paper = CreateMaterial("LDAnomalies.PassivePaper", "UnlitGeneric", {
    ["$basetexture"] = whiteTexture, ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
    ["$translucent"] = "1", ["$nocull"] = "1"
})
local pearl = Color(155, 200, 220, 165)
local foam = Color(210, 225, 230, 90)
local copper = Color(155, 100, 55)
local silver = Color(155, 165, 175)
local ivory = Color(218, 202, 170)
local frameNumber, drawn = -1, 0

-- Verifie l'activation locale/serveur sans imposer un effet d'ecran. Aucun parametre ; retourne boolean.
local function allowed()
    return visible:GetBool() and enabled:GetBool()
end

-- Conserve un petit etat visuel lie a l'entite, sans modele ou timer additionnel. ent: Entity ; retourne table.
local function stateFor(ent)
    if not states[ent] then states[ent] = {charge = 0} end
    return states[ent]
end

-- Etend le volume rendu pour les manifestations hors du modele. ent: Entity ; aucun retour.
function A.PreDrawPassive(ent)
    if ent.PassiveBounds then return end
    ent.PassiveBounds = true
    local mins, maxs = ent:GetModelBounds()
    ent:SetRenderBounds(mins - Vector(150, 150, 150), maxs + Vector(150, 150, 150))
end

-- Emet un triangle eclaire dans un mesh ouvert. a,b,c: Vector, color: Color, alpha: number ; aucun retour.
local function triangle(a, b, c, color, alpha)
    local normal = (b - a):Cross(c - a):GetNormalized()
    mesh.Position(a) mesh.Normal(normal) mesh.Color(color.r, color.g, color.b, alpha) mesh.TexCoord(0, 0, 0) mesh.AdvanceVertex()
    mesh.Position(b) mesh.Normal(normal) mesh.Color(color.r, color.g, color.b, alpha) mesh.TexCoord(0, 1, 0) mesh.AdvanceVertex()
    mesh.Position(c) mesh.Normal(normal) mesh.Color(color.r, color.g, color.b, alpha) mesh.TexCoord(0, 0.5, 1) mesh.AdvanceVertex()
end

-- Trace un anneau dans un plan quelconque. center,u,v: Vector, radius: number, color: Color ; aucun retour.
local function ring(center, u, v, radius, color)
    local previous = center + u * radius
    for index = 1, 24 do
        local phase = index / 24 * math.pi * 2
        local point = center + (u * math.cos(phase) + v * math.sin(phase)) * radius
        render.DrawBeam(previous, point, 0.35, 0, 1, color)
        previous = point
    end
end

-- Pluie coherente avec l'axe de l'objet : gouttes, filets et rides au rebord. ent: Entity, state: table ; aucun retour.
local function drawRain(ent, state)
    local q = state.charge
    if q < 0.01 then return end
    local _, bounds = ent:GetModelBounds()
    local mouth = ent:LocalToWorld(Vector(0, 0, bounds.z))
    local up, right, forward = ent:GetUp(), ent:GetRight(), ent:GetForward()
    local radius = math.max(4, math.min(bounds.x, bounds.y) * 0.7)
    local time = CurTime()
    render.SetMaterial(liquid)
    for index = 1, 24 do
        local angle = index * 2.39996
        local progress = (time * 0.45 + index * 0.61803) % 1
        local offset = (right * math.cos(angle) + forward * math.sin(angle)) * radius * math.sqrt(index / 24)
        local pos = mouth + offset + up * (progress * 72 * q)
        local alpha = math.sin(progress * math.pi) * q
        if alpha > 0.05 then
            render.DrawSphere(pos, (0.45 + index % 3 * 0.2) * alpha, 6, 4, pearl)
            render.DrawBeam(pos, pos - up * (3 + progress * 5), 0.25 * alpha, 0, 1, foam)
        end
    end
    for index = 1, 3 do
        local cycle = (time * 0.5 + index / 3) % 1
        ring(mouth + up * 0.25, right, forward, radius * cycle * q, foam)
    end
end

-- Dessine un puits en perspective sur la face superieure, sans camera ni stencil global. ent: Entity, state: table ; aucun retour.
local function drawWell(ent, state)
    local q = state.charge
    if q < 0.01 then return end
    local mins, maxs = ent:GetModelBounds()
    local center = Vector((mins.x + maxs.x) / 2, (mins.y + maxs.y) / 2, maxs.z + 0.15)
    local eye = ent:WorldToLocal(EyePos()) - center
    if eye.z <= 0 then return end
    local half = math.min(maxs.x - mins.x, maxs.y - mins.y) * 4.1 * q
    local vx = math.Clamp(-eye.x * 1.5, -half * 0.5, half * 0.5)
    local vy = math.Clamp(eye.y * 1.5, -half * 0.5, half * 0.5)
    cam.Start3D2D(ent:LocalToWorld(center), ent:GetAngles(), 0.1)
    draw.NoTexture()
    surface.SetDrawColor(9, 12, 16, 255 * q)
    surface.DrawRect(-half, -half, half * 2, half * 2)
    local previous = {-half, -half, half, half}
    for depth = 0, 11 do
        local scale = math.pow(0.72, depth)
        local cx, cy = vx * (1 - scale), vy * (1 - scale)
        local size = half * scale
        local left, top, right, bottom = cx - size, cy - size, cx + size, cy + size
        local brightness = math.max(12, 105 - depth * 8)
        if depth > 0 then
            -- Parois pleines, avec quatre valeurs d'ombre : le volume ne se limite pas a un grillage.
            surface.SetDrawColor(brightness * 0.32, brightness * 0.29, brightness * 0.25, 255 * q)
            surface.DrawPoly({{x = previous[1], y = previous[2]}, {x = previous[3], y = previous[2]}, {x = right, y = top}, {x = left, y = top}})
            surface.SetDrawColor(brightness * 0.48, brightness * 0.4, brightness * 0.32, 255 * q)
            surface.DrawPoly({{x = previous[3], y = previous[2]}, {x = previous[3], y = previous[4]}, {x = right, y = bottom}, {x = right, y = top}})
            surface.SetDrawColor(brightness * 0.58, brightness * 0.48, brightness * 0.35, 255 * q)
            surface.DrawPoly({{x = previous[3], y = previous[4]}, {x = previous[1], y = previous[4]}, {x = left, y = bottom}, {x = right, y = bottom}})
            surface.SetDrawColor(brightness * 0.25, brightness * 0.24, brightness * 0.23, 255 * q)
            surface.DrawPoly({{x = previous[1], y = previous[4]}, {x = previous[1], y = previous[2]}, {x = left, y = top}, {x = left, y = bottom}})
        end
        surface.SetDrawColor(brightness, brightness * 0.85, brightness * 0.7, 230 * q)
        surface.DrawOutlinedRect(left, top, size * 2, size * 2, depth == 0 and 5 or 2)
        if depth > 0 then
            surface.DrawLine(previous[1], previous[2], left, top)
            surface.DrawLine(previous[3], previous[2], right, top)
            surface.DrawLine(previous[3], previous[4], right, bottom)
            surface.DrawLine(previous[1], previous[4], left, bottom)
        end
        previous = {left, top, right, bottom}
    end
    -- Une lumiere minuscule au fond donne une echelle a cette profondeur impossible.
    surface.SetDrawColor(175, 120, 65, 210 * q)
    surface.DrawRect(vx - 1.5, vy - 1.5, 3, 3)
    cam.End3D2D()
end

-- Forme huit plaques independantes qui se referment en octaedre. ent: Entity, state: table ; aucun retour.
local function drawQuorum(ent, state)
    local q = state.charge
    if q < 0.01 then return end
    local center = ent:WorldSpaceCenter() + Vector(0, 0, 20 + q * 22)
    local yaw = ent:GetAnomalyDirection():Angle().y
    local rotation = Angle(0, yaw + CurTime() * 8, 0)
    local ringPoints = {}
    for index = 1, 4 do
        local vector = Vector(math.cos(index * math.pi / 2) * 22, math.sin(index * math.pi / 2) * 22, 0)
        vector:Rotate(rotation)
        ringPoints[index] = vector
    end
    render.SetMaterial(metal)
    mesh.Begin(MATERIAL_TRIANGLES, 8)
    for index = 1, 4 do
        local a, b = ringPoints[index], ringPoints[index % 4 + 1]
        local separation = (a + b):GetNormalized() * (1 - q) * 32
        local base = center + separation
        triangle(base + a, base + b, base + Vector(0, 0, 30 * q), index % 2 == 0 and copper or silver, 255 * q)
        triangle(base + b, base + a, base - Vector(0, 0, 30 * q), index % 2 == 0 and silver or copper, 255 * q)
    end
    mesh.End()
end

-- Fige une rose de fragments sur l'axe du dernier tir. ent: Entity, state: table ; aucun retour.
local function drawBallistic(ent, state)
    local q = state.charge
    if q < 0.01 then return end
    local triangles = A.GetBallisticTriangles(ent, CurTime())
    render.SetMaterial(metal)
    mesh.Begin(MATERIAL_TRIANGLES, #triangles)
    for index, face in ipairs(triangles) do
        triangle(face[1], face[2], face[3], index % 2 == 1 and copper or silver, 230 * q)
    end
    mesh.End()
end

-- Anime un essaim d'insectes en papier avec de vraies ailes articulees. ent: Entity, state: table ; aucun retour.
local function drawFlock(ent, state)
    local q = state.charge
    local now = CurTime()
    local root = ent:WorldSpaceCenter() + ent:GetUp() * 5
    if now >= (state.nextEscape or 0) then
        state.nextEscape = now + 0.25
        local start = root + Vector(0, 0, 25)
        local trace = util.TraceHull({start = start, endpos = start + ent:GetAnomalyDirection() * 65 + Vector(0, 0, 28),
            mins = Vector(-22, -22, -20), maxs = Vector(22, 22, 20), filter = ent, mask = MASK_SOLID_BRUSHONLY})
        state.escape = trace.StartSolid and root or trace.HitPos
    end
    local target = LerpVector(q, root, state.escape or root)
    state.flockCenter = LerpVector(math.min(FrameTime() * 6, 1), state.flockCenter or root, target)
    render.SetMaterial(paper)
    mesh.Begin(MATERIAL_TRIANGLES, 36)
    for index = 1, 18 do
        local phase = index * 2.39996 + now * q * 0.9
        local radius = 5 + q * (9 + index % 4 * 3)
        local position = state.flockCenter + Vector(math.cos(phase) * radius, math.sin(phase) * radius, math.sin(phase * 1.7) * 14 * q)
        local direction = Angle(math.sin(phase) * 20, math.deg(phase) + 90, 0)
        local forward, right, up = direction:Forward(), direction:Right(), direction:Up()
        local flap = math.sin(now * (13 + index % 3) + index) * q
        local tip = position + forward * 3
        local tail = position - forward * 2
        local wing = up * (1.5 + flap * 3)
        triangle(tip, tail, position + right * 4 + wing, index % 3 == 0 and copper or ivory, 255)
        triangle(tail, tip, position - right * 4 + wing, index % 3 == 0 and copper or ivory, 255)
    end
    mesh.End()
end

local drawers = {rain = drawRain, well = drawWell, quorum = drawQuorum, ballistic = drawBallistic, flock = drawFlock}

-- Rendu borne a huit objets proches par image, avec interpolation des etats serveur. ent: Entity ; aucun retour.
function A.DrawPassive(ent)
    if not allowed() or ent:IsDormant() or EyePos():DistToSqr(ent:GetPos()) > 650 * 650 then return end
    local frame = FrameNumber()
    if frame ~= frameNumber then frameNumber, drawn = frame, 0 end
    if drawn >= 8 then return end
    local drawObject = drawers[ent.AnomalyKind]
    if not drawObject then return end
    drawn = drawn + 1
    local state = stateFor(ent)
    state.charge = Lerp(math.min(FrameTime() * 8, 1), state.charge, ent:GetAnomalyCharge())
    drawObject(ent, state)
end

-- Efface les etats de perception temporaires a un nettoyage de carte. Aucun parametre ni retour.
hook.Add("PreCleanupMap", "LDAnomalies.PassiveCleanup", function() states = setmetatable({}, {__mode = "k"}) end)
-- Efface les caches visuels lors de la desactivation locale. _: string, old: string, value: string ; aucun retour.
cvars.AddChangeCallback("ld_anomalies_ambient", function(_, old, value)
    if value == "0" then states = setmetatable({}, {__mode = "k"}) end
end, "LDAnomalies.PassiveDisable")

