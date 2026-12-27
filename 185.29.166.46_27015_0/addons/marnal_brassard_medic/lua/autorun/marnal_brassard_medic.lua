-- oink.industries
-- lua source: addons/marnal_brassard_medic/lua/autorun/marnal_brassard_medic.lua
-- Brassard de service. Le métier répliqué décide seul du port, sans donnée de vestiaire.
if SERVER then
    AddCSLuaFile()
    for _, id in ipairs({"fr_h", "fr_f", "ru_h", "ru_f"}) do
        resource.AddFile("models/marnal/brassard_medic/" .. id .. ".mdl")
    end
    resource.AddFile("materials/marnal/brassard_medic/tissu.vmt")
    resource.AddFile("materials/marnal/brassard_medic/tissu.vtf")
    return
end

local tag = "Marnal.MedicArmband"
local jobs = {medecinrcm = "fr", medecin348rfm = "ru"}
local factions = {france = "fr", russie = "ru"}
local bone = "ValveBiped.Bip01_R_UpperArm"
if MarnalMedicArmband then MarnalMedicArmband.release() end
local cache, drawing = {}, {}
local function clear(ent)
    local child = cache[ent]
    cache[ent] = nil
    if IsValid(child) then child:Remove() end
end

-- Forces spéciales : le porteur du kit médical met le brassard.
local function fieldKit(job, owner)
    local medical = ParadoxMRP and ParadoxMRP.Medical
    if medical and medical.HasFieldKit and medical.HasFieldKit(owner, job) then return factions[job.faction] end
end

local function draw(ent, owner)
    if drawing[ent] then return end
    local teams = Paradox and Paradox.JobsByTeam
    local job = teams and IsValid(owner) and owner:IsPlayer() and teams[owner:Team()]
    local country = job and (jobs[job.command] or fieldKit(job, owner))
    if not country or not IsValid(ent) or not ent:LookupBone(bone) then clear(ent) return end
    local model = string.lower(ent:GetModel() or "")
    local path = "models/marnal/brassard_medic/" .. country .. (model:find("female", 1, true) and "_f.mdl" or "_h.mdl")
    local child = cache[ent]
    if not IsValid(child) or child:GetModel() ~= path or child:GetParent() ~= ent then
        clear(ent)
        if not file.Exists(path, "GAME") then return end
        child = ClientsideModel(path, RENDERGROUP_OPAQUE)
        if not IsValid(child) then return end
        child:SetNoDraw(true)
        child:DrawShadow(false)
        child:SetParent(ent)
        child:AddEffects(EF_BONEMERGE)
        child:AddEffects(EF_PARENT_ANIMATES)
        cache[ent] = child
        ent:CallOnRemove(tag, clear)
    end
    drawing[ent] = true
    child:InvalidateBoneCache()
    child:SetupBones()
    child:DrawModel()
    drawing[ent] = nil
end

hook.Add("PostPlayerDraw", tag, function(ply)
    if ply:IsDormant() or ply:GetNoDraw() or (ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer()) then return end
    draw(ply, ply)
end)
hook.Add("PostDrawOpaqueRenderables", tag, function(depth, sky, sky3d)
    if depth or sky or sky3d then return end
    for _, ply in player.Iterator() do
        local body = ply:GetNW2Entity("MarnalMedical.Corpse")
        if IsValid(body) and not body:IsDormant() and not body:GetNoDraw()
            and body:GetNW2Entity("MarnalMedical.Patient") == ply then draw(body, ply) end
    end
end)
hook.Add("NotifyShouldTransmit", tag, function(ent, visible)
    if not visible then clear(ent) end
end)
hook.Add("Think", tag, function()
    if next(drawing) then drawing = {} end
end)
local function release()
    for ent in pairs(cache) do clear(ent) end
end
MarnalMedicArmband = {release = release, draw = draw}
hook.Add("ShutDown", tag, release)
hook.Add("OnReloaded", tag, release)

-- Les panneaux du vestiaire et du F4 passent par le même aperçu.
local function bind()
    local u = ParadoxMRP and ParadoxMRP.Uniforms
    local a = u and u.Accessories
    if not a or not a.BindPreview or a.MedicPreview == a.BindPreview then return end
    local original = a.BindPreview
    a.BindPreview = function(panel, data, owner, gear)
        original(panel, data, owner, gear)
        local after = panel.PostDrawModel
        panel.PostDrawModel = function(self, ent)
            if after then after(self, ent) end
            MarnalMedicArmband.draw(ent or self:GetEntity(), owner)
        end
    end
    a.MedicPreview = a.BindPreview
end
hook.Add("InitPostEntity", tag, bind)
hook.Add("OnReloaded", tag .. ".Preview", bind)

-- Protection des palettes du défibrillateur (module des soins) : dessiner un enfant du joueur relance
-- PostPlayerDraw, et le hook "MRP.CarePads" se rappelait sans fin. Une seule passe à la fois par joueur.
-- Placée ici car ce fichier se recharge sans redémarrer. Sans effet une fois le module lui-même corrigé.
MarnalPadsBusy = MarnalPadsBusy or {}
local padsTag, padsBusy, padsSafe = "MRP.CarePads", MarnalPadsBusy, nil
local function guardPads()
    local list = hook.GetTable().PostPlayerDraw
    local original = list and list[padsTag]
    if not original then return false end
    if original == padsSafe or original == MarnalPadsSafe then return true end
    padsSafe = function(ply)
        if padsBusy[ply] then return end
        padsBusy[ply] = true
        original(ply)
        padsBusy[ply] = nil
    end
    MarnalPadsSafe = padsSafe
    hook.Add("PostPlayerDraw", padsTag, padsSafe)
    return true
end
-- Une erreur pendant le dessin ne doit pas laisser un joueur bloqué.
hook.Add("Think", padsTag .. ".Guard", function()
    if next(padsBusy) then table.Empty(padsBusy) end
end)
-- Joueur déjà connecté : tout de suite. Nouveau joueur : dès que le module des soins est chargé.
if not guardPads() then
    timer.Create(padsTag .. ".Guard", 1, 300, function()
        if guardPads() then timer.Remove(padsTag .. ".Guard") end
    end)
end
-- Sans valeur de retour : elle arrêterait les hooks suivants du même événement.
hook.Add("InitPostEntity", padsTag .. ".Guard", function() guardPads() end)
hook.Add("OnReloaded", padsTag .. ".Guard", function() guardPads() end)

