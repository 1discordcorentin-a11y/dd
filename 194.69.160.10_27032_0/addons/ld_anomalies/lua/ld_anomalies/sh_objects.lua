-- oink.industries
-- lua source: addons/ld_anomalies/lua/ld_anomalies/sh_objects.lua
local A = LDAnomalies

-- La replication exige une declaration dans les deux realms ; seule la valeur serveur est archivee.
A.Enabled = CreateConVar("ld_anomalies_enabled", "1", SERVER and bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED) or FCVAR_REPLICATED, "Enable anomalous objects.")

-- Pilotage predit du seul sujet volontaire du flacon, avec collisions moteur conservees.
-- ply: Player, move: CMoveData ; aucun retour.
hook.Add("SetupMove", "LDAnomalies.Buoyancy", function(ply, move)
    if ply:GetMoveType() ~= MOVETYPE_FLY or ply:GetNW2Float("LDAnomalyFloatUntil", 0) <= CurTime()
        or not A.Enabled:GetBool() or not ply:Alive() or ply:InVehicle() then return end
    local angles = move:GetMoveAngles()
    local forward, right = angles:Forward(), angles:Right()
    forward.z, right.z = 0, 0
    local wish = forward:GetNormalized() * move:GetForwardSpeed() + right:GetNormalized() * move:GetSideSpeed()
    wish = wish:GetNormalized() * math.min(wish:Length(), 100)
    wish.z = move:KeyDown(IN_JUMP) and 80 or move:KeyDown(IN_DUCK) and -80 or 0
    move:SetForwardSpeed(0) move:SetSideSpeed(0) move:SetUpSpeed(0)
    move:SetVelocity(LerpVector(math.min(engine.TickInterval() * 6, 1), move:GetVelocity(), wish))
end)

-- Applique le mouvement flottant predit, y compris Saut, avec balayage et glissement sur les obstacles.
-- ply: Player, move: CMoveData ; retourne true|nil.
hook.Add("Move", "LDAnomalies.BuoyancyCollision", function(ply, move)
    if ply:GetMoveType() ~= MOVETYPE_FLY or ply:GetNW2Float("LDAnomalyFloatUntil", 0) <= CurTime()
        or not A.Enabled:GetBool() or not ply:Alive() or ply:InVehicle() then return end
    local position, velocity = move:GetOrigin(), move:GetVelocity()
    local mins, maxs = ply:GetCollisionBounds()
    local remaining = engine.TickInterval()
    for bump = 1, 3 do
        local trace = util.TraceHull({start = position, endpos = position + velocity * remaining,
            mins = mins + Vector(0.1, 0.1, 0.1), maxs = maxs - Vector(0.1, 0.1, 0.1),
            filter = ply, mask = MASK_PLAYERSOLID, collisiongroup = COLLISION_GROUP_PLAYER})
        if trace.StartSolid then velocity = vector_origin break end
        position = trace.HitPos
        if not trace.Hit then break end
        remaining = remaining * (1 - trace.Fraction)
        local inward = velocity:Dot(trace.HitNormal)
        if inward < 0 then velocity = velocity - trace.HitNormal * inward end
        position = position + trace.HitNormal * 0.01
    end
    move:SetOrigin(position)
    move:SetVelocity(velocity)
    return true
end)

-- Geometrie identique pour le rendu et le contact des fragments. ent: Entity, now: number ; retourne table de triangles.
function A.GetBallisticTriangles(ent, now)
    local normal = ent:GetAnomalyDirection()
    local angles = normal:Angle()
    local right, up = angles:Right(), angles:Up()
    local origin = ent:WorldSpaceCenter() + normal * 18
    local age = 10 - math.max(0, ent:GetAnomalyPulse() - now)
    local expansion = math.Clamp(age / 1.4, 0, 1)
    expansion = 1 - math.pow(1 - expansion, 3)
    local triangles = {}
    for index = 1, 12 do
        local phase = index / 12 * math.pi * 2
        local radial = right * math.cos(phase) + up * math.sin(phase)
        local tangent = right * -math.sin(phase) + up * math.cos(phase)
        local root = origin + radial * 5
        local bend = origin + radial * (12 + index % 3 * 5) * expansion + normal * 12 * expansion
        local tip = origin + radial * (23 + index % 4 * 3) * expansion + normal * (28 + index % 3 * 7) * expansion
        triangles[#triangles + 1] = {root, bend - tangent * 2, tip}
        triangles[#triangles + 1] = {root, tip, bend + tangent * 2}
    end
    return triangles
end

-- Catalogue public : apparence et identifiant seulement. Les regles sont serveur.
A.Objects = {
    {id = "01", name = "La tasse du petit monde", model = "models/props_junk/garbage_coffeemug001a.mdl", kind = "cup"},
    {id = "02", name = "Le poste des pas perdus", model = "models/props_lab/citizenradio.mdl", kind = "radio"},
    {id = "03", name = "La poupée marionnettiste", model = "models/props_c17/doll01.mdl", kind = "doll"},
    {id = "04", name = "L'horloge de rappel", model = "models/props_c17/clock01.mdl", kind = "clock"},
    {id = "05", name = "Le globe cadastral", model = "models/props_combine/breenglobe.mdl", kind = "globe"},
    {id = "06", name = "La pierre à ressac", model = "models/props_mining/rock_caves01a.mdl", kind = "stone"},
    {id = "07", name = "Le crâne du patient", model = "models/Gibs/HGIBS.mdl", kind = "skull"},
    {id = "08", name = "Le flacon du scaphandre", model = "models/labware/bottle2.mdl", kind = "flask"},
    {id = "09", name = "Le boîtier des places", model = "models/props_c17/consolebox03a.mdl", kind = "memory"},
    {id = "11", name = "Le portique photographique", model = "models/props_c17/playground_jungle_gym01a.mdl", kind = "antenna"},
    {id = "12", name = "La lampe", model = "models/props_c17/lampShade001a.mdl", kind = "lamp"},
    {id = "13", name = "Le pluviomètre", model = "models/props_junk/MetalBucket01a.mdl", kind = "rain", passive = true},
    {id = "14", name = "La caisse", model = "models/props_junk/wood_crate001a.mdl", kind = "well", passive = true},
    {id = "16", name = "L'émetteur", model = "models/props_lab/tpplug.mdl", kind = "quorum", passive = true},
    {id = "17", name = "Le buste", model = "models/props_combine/breenbust.mdl", kind = "ballistic", passive = true},
    {id = "18", name = "La boîte", model = "models/props_junk/garbage_metalcan001a.mdl", kind = "flock", passive = true}
}

local base = {
    Type = "anim", Base = "base_gmodentity", PrintName = "Objet anormal",
    Author = "LockDown", Category = "LockDown - Objets anormaux",
    Spawnable = false, AdminOnly = true, RenderGroup = RENDERGROUP_BOTH
}

-- Cree un objet via le menu Sandbox. ply: Player, tr: TraceResult ; retourne Entity|nil.
function base:SpawnFunction(ply, tr, class)
    if SERVER and A.Spawn then return A.Spawn(ply, class, tr) end
end

-- Initialise les variables reseau communes. Aucun parametre ni retour.
function base:SetupDataTables()
    self:NetworkVar("Float", 0, "AnomalyCharge")
    self:NetworkVar("Float", 1, "AnomalyPulse")
    self:NetworkVar("Vector", 0, "AnomalyDirection")
    self:NetworkVar("Vector", 1, "AnomalyAnchor")
    self:NetworkVar("Vector", 2, "AnomalyTarget")
    self:NetworkVar("Float", 2, "AnomalyStart")
    self:NetworkVar("Int", 0, "AnomalyMode")
    self:NetworkVar("Entity", 0, "AnomalySubject")
    self:NetworkVar("Entity", 1, "AnomalyPeer")
end

if CLIENT then
    -- Dessine le modele dans la passe opaque. Aucun parametre ni retour.
    function base:Draw()
        if A.PreDrawObject then A.PreDrawObject(self) end
        self:DrawModel()
    end

    -- Dessine les manifestations partagees dans la passe translucide. Aucun parametre ni retour.
    function base:DrawTranslucent()
        if A.DrawObject then A.DrawObject(self) end
        if self.AnomalyResearch and A.DrawResearch then A.DrawResearch(self) end
        if self.AnomalyPassive and A.DrawPassive then A.DrawPassive(self) end
    end
end

scripted_ents.Register(base, "ld_anomaly_base")

A.ByID = {}
for _, definition in ipairs(A.Objects) do
    A.ByID[tonumber(definition.id)] = definition
    local ent = {
        Type = "anim", Base = "ld_anomaly_base",
        PrintName = "LD-A" .. definition.id .. " — " .. definition.name,
        Category = base.Category, Author = base.Author,
        Spawnable = true, AdminOnly = true, RenderGroup = RENDERGROUP_BOTH,
        AnomalyID = definition.id, AnomalyKind = definition.kind,
        AnomalyPassive = definition.passive or false,
        AnomalyResearch = tonumber(definition.id) <= 11,
        AnomalyModel = definition.model, AnomalyScale = definition.scale or 1
    }
    scripted_ents.Register(ent, "ld_anomaly_" .. definition.id)
end

-- Copie de laboratoire : aucune fonction, ressource ou inventaire du modele d'origine.
scripted_ents.Register({
    Type = "anim", Base = "base_gmodentity", PrintName = "Échantillon miniature",
    Spawnable = false, AdminOnly = true, LDAnomalyReplica = true, DoNotDuplicate = true
}, "ld_anomaly_specimen")

