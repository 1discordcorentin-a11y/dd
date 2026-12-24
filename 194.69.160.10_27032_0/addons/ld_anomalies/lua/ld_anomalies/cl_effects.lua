-- oink.industries
-- lua source: addons/ld_anomalies/lua/ld_anomalies/cl_effects.lua
local A = LDAnomalies
local effects = CreateClientConVar("ld_anomalies_effects", "1", true, false, "Enable personal anomaly effects.", 0, 1)
local beam = Material("cable/blue_elec")
local gold = Color(220, 190, 130, 210)
local enabled = A.Enabled

-- Libere les ressources privees ; release=false conserve une nouvelle flottabilite. release: boolean|nil ; aucun retour.
function A.StopEffect(release)
    local state = A.Exposure
    if release ~= false and state and state.id == 8 then net.Start("LDAnomalies.Release") net.SendToServer() end
    if A.StopResearchExposure then A.StopResearchExposure(state) end
    A.Exposure = nil
end
A.StopEffect()

-- Fournit seulement une exposition encore valide. Aucun parametre ; retourne table|nil.
function A.CurrentExposure()
    local state = A.Exposure
    if not state then return end
    local ply = LocalPlayer()
    if not effects:GetBool() or not enabled:GetBool() or not IsValid(ply) or not ply:Alive()
        or ply:InVehicle() or ply:Team() ~= state.team or CurTime() >= state.untilTime
        or state.id ~= 8 and (not IsValid(state.source) or ply:GetPos():DistToSqr(state.source:GetPos()) > 600 * 600) then
        A.StopEffect()
        return
    end
    return state
end

-- Projette six traces fixes sur les surfaces proches. ent: Entity ; retourne table.
local function findGlyphs(ent)
    local marks = {}
    local origin = ent:WorldSpaceCenter() + Vector(0, 0, 20)
    for index = 1, 6 do
        local direction = Angle(-12 + index % 3 * 12, ent:GetAngles().y + index * 60, 0):Forward()
        local trace = util.TraceLine({start = origin, endpos = origin + direction * 240, filter = {ent, LocalPlayer()}, mask = MASK_SOLID_BRUSHONLY})
        if trace.Hit and not trace.HitSky then
            marks[#marks + 1] = {pos = trace.HitPos + trace.HitNormal * 0.5, normal = trace.HitNormal, index = index}
        end
    end
    return marks
end

-- Recoit uniquement les manifestations personnelles autorisees. Aucun parametre ni retour.
net.Receive("LDAnomalies.Exposure", function()
    local source = net.ReadEntity()
    local id = net.ReadUInt(5)
    local duration = math.Clamp(net.ReadFloat(), 1, 90)
    if not effects:GetBool() then
        if id == 8 then net.Start("LDAnomalies.Release") net.SendToServer() end
        return
    end
    if not IsValid(source) or not IsValid(LocalPlayer()) or not A.ByID[id]
        or source:GetClass() ~= "ld_anomaly_" .. A.ByID[id].id then return end
    A.StopEffect(id ~= 8)
    local now = CurTime()
    local state = {source = source, id = id, untilTime = now + duration, started = now, team = LocalPlayer():Team()}
    A.Exposure = state
    if id == 12 then state.marks = findGlyphs(source)
    elseif A.StartResearchExposure then A.StartResearchExposure(state) end
end)

-- Arrete l'experience a la demande du sujet. Aucun parametre ni retour.
concommand.Add("ld_anomalies_stop", function()
    A.StopEffect()
    chat.AddText(gold, "[Anomalies] ", color_white, "Effet personnel interrompu.")
end)
-- Nettoie les apparitions au changement de carte. Aucun parametre ni retour.
hook.Add("PreCleanupMap", "LDAnomalies.Cleanup", function() A.StopEffect() end)
-- Nettoie les modeles prives a la fermeture. Aucun parametre ni retour.
hook.Add("ShutDown", "LDAnomalies.Shutdown", function() A.StopEffect() end)
-- Evalue la seule exposition personnelle active. Aucun parametre ni retour.
hook.Add("Think", "LDAnomalies.PersonalThink", function()
    local state = A.CurrentExposure()
    if state and A.ThinkResearchExposure then A.ThinkResearchExposure(state) end
end)

-- Retire les anciens filtres et echos lors d'un rafraichissement automatique.
hook.Remove("RenderScreenspaceEffects", "LDAnomalies.Perception")
hook.Remove("PlayerFootstep", "LDAnomalies.Echo")
A.DrawObject = nil
-- Etend les volumes des seules manifestations concernees. ent: Entity ; aucun retour.
function A.PreDrawObject(ent)
    if ent.AnomalyPassive and A.PreDrawPassive then A.PreDrawPassive(ent) end
    if ent.AnomalyResearch and A.PreDrawResearch then A.PreDrawResearch(ent) end
end

-- Dessine les glyphes uniquement dans le faisceau du sujet. state: table ; aucun retour.
local function drawGlyphs(state)
    local ply = LocalPlayer()
    if not ply:FlashlightIsOn() then return end
    render.SetMaterial(beam)
    for _, mark in ipairs(state.marks or {}) do
        local delta = mark.pos - ply:EyePos()
        if delta:LengthSqr() < 280 * 280 and ply:GetAimVector():Dot(delta:GetNormalized()) > 0.94 then
            local angle = mark.normal:Angle()
            local right, up = angle:Right() * 10, angle:Up() * 10
            -- Formes geometriques dans le plan du mur, avec profondeur normale.
            local previous
            local sides = mark.index + 2
            for vertex = 0, sides do
                local radians = vertex / sides * math.pi * 2
                local pos = mark.pos + right * math.cos(radians) + up * math.sin(radians)
                if previous then render.DrawBeam(previous, pos, 1, 0, 1, gold) end
                previous = pos
            end
            render.DrawBeam(mark.pos - right, mark.pos + right, 1, 0, 1, gold)
        end
    end
end

-- Dessine les glyphes et les apparitions privees dans le monde, avec profondeur normale.
-- depth,skybox: boolean ; aucun retour.
hook.Add("PostDrawTranslucentRenderables", "LDAnomalies.Apparitions", function(depth, skybox)
    if depth or skybox then return end
    local state = A.CurrentExposure()
    if not state then return end
    if state.id == 12 then drawGlyphs(state)
    elseif A.DrawResearchExposure then A.DrawResearchExposure(state) end
end)

