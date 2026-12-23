-- oink.industries
-- lua source: addons/weapon_holster/lua/sirtsilah/cl_render.lua
local H = LDHolster
local Net = H.Net
H.Poses = H.Poses or {}
H.Inventories = H.Inventories or {}
local HolsterSway = setmetatable({}, {__mode = "k"})
local InventoryClasses = setmetatable({}, {__mode = "k"})
local HolsterSlots = setmetatable({}, {__mode = "k"})
local poseRevision = 0

-- Avance le balancement une fois par image pour toutes les armes rangees du joueur.
-- @param ply Player
-- @return number, number Decalages de balancement lateral et vertical, entre -1 et 1.
local function GetHolsterSway(ply)
    local frame = FrameNumber()
    local sway = HolsterSway[ply]
    if not sway then
        sway = {frame = -1, phase = 0, strength = 0}
        HolsterSway[ply] = sway
    elseif frame - sway.frame > 1 then
        sway.frame, sway.phase, sway.strength = -1, 0, 0
    end

    if sway.frame ~= frame then
        local dt = FrameTime()
        local speed = ply:OnGround() and ply:GetVelocity():Length2D() or 0
        local target = math.Clamp((speed - 10) / 240, 0, 1)
        sway.frame = frame
        sway.strength = math.Approach(sway.strength, target, dt * 5)
        sway.phase = (sway.phase + dt * (5 + 6 * sway.strength)) % (2 * math.pi)
        sway.side = math.sin(sway.phase) * sway.strength
        sway.lift = math.sin(sway.phase * 2) * sway.strength
    end

    return sway.side, sway.lift
end

-- Cree un modele uniquement pour le rendu manuel.
-- @param path string|nil @return Entity|nil
function H.CreateModel(path)
    if not path or not file.Exists(path, "GAME") then return end
    local model = ClientsideModel(path, RENDERGROUP_BOTH)
    if not IsValid(model) then return end
    model:SetNoDraw(true)
    return model
end

-- Calcule la pose de rendu et le decalage par rapport a l'os sans balancement.
-- @param owner Entity @param pose table @param side number @param lift number @param boneCache table|nil
-- @return Vector|nil, Angle|nil, Vector|nil
local function GetAttachmentTransform(owner, pose, side, lift, boneCache)
    local bone = boneCache and boneCache[pose.bone]
    if bone == nil then
        bone = owner:LookupBone(H.Bones[pose.bone])
        if boneCache and bone then boneCache[pose.bone] = bone end
    end
    if not bone then return end
    local mat = owner:GetBoneMatrix(bone)
    if not mat then return end

    local angle = mat:GetAngles()
    local right, up = angle:Right(), angle:Up()
    local offset = angle:Forward() * pose.x + right * pose.y + up * pose.z
    local pos = mat:GetTranslation() + offset + right * (side * 0.35) + up * (lift * 0.2)
    angle:RotateAroundAxis(up, pose.yaw)
    angle:RotateAroundAxis(angle:Right(), pose.pitch + lift * 1.25)
    angle:RotateAroundAxis(angle:Forward(), pose.roll + side * 3)
    return pos, angle, offset
end

-- Dessine le modele a la position calculee pour le joueur ou l'apercu.
-- @param model Entity @param pos Vector @param angle Angle @param scale number @param merge boolean|nil
local function DrawModelAt(model, pos, angle, scale, merge)
    if model._ldHolsterScale ~= scale then
        model:SetModelScale(scale, 0)
        model._ldHolsterScale = scale
    end
    if merge then
        model:SetPos(pos)
        model:SetAngles(angle)
    end
    model:SetRenderOrigin(pos)
    model:SetRenderAngles(angle)
    model:DrawModel()
end

-- Dessine un modele attache au personnage avec la pose et le sway fournis.
-- @param owner Entity @param model Entity @param pose table @param side number @param lift number
-- @param merge boolean|nil @return Vector|nil, Angle|nil
function H.DrawAttached(owner, model, pose, side, lift, merge)
    local pos, angle = GetAttachmentTransform(owner, pose, side, lift)
    if not pos then return end
    DrawModelAt(model, pos, angle, pose.scale, merge)
    return pos, angle
end

net.Receive(Net.inventory, function()
    local userID, count = net.ReadUInt(32), net.ReadUInt(8)
    local old, new = H.Inventories[userID] or {}, {}
    for _ = 1, count do
        local class, path = net.ReadString(), net.ReadString()
        local entry = old[class]
        if entry and entry.path == path then
            new[class] = entry
            old[class] = nil
        else
            new[class] = {path = path}
        end
    end

    for _, entry in pairs(old) do
        H.RemoveARC9Models(entry)
        if IsValid(entry.model) then entry.model:Remove() end
    end
    H.Inventories[userID] = count > 0 and new or nil
end)

net.Receive(Net.appearance, function()
    local id = net.ReadUInt(32)
    local class, path = net.ReadString(), net.ReadString()
    local size = net.ReadUInt(14)
    local inventory = H.Inventories[id]
    local entry = inventory and inventory[class]
    if not entry or entry.path ~= path or size > H.MaxArc9Bytes then return end
    local data = size > 0 and net.ReadData(size) or nil
    if entry.appearance == data then return end
    entry.appearance = data
    H.RemoveARC9Models(entry)
    if IsValid(entry.model) then entry.model:Remove() end
    entry.model = nil
end)

net.Receive(Net.poses, function()
    for _ = 1, net.ReadUInt(7) do
        local class = net.ReadString()
        H.Poses[class] = H.ReadPose()
        poseRevision = poseRevision + 1
        hook.Run("LDHolster.PoseChanged", class)
    end
end)

net.Receive(Net.sync, function()
    H.Ready = true
    timer.Remove("LDHolster.RequestSync")
end)

-- Demande l'etat initial une fois que le client peut recevoir les messages.
local nextRequest = 0
local function RequestSync()
    if H.Ready or RealTime() < nextRequest or not IsValid(LocalPlayer()) or util.NetworkStringToID(Net.sync) == 0 then return end
    nextRequest = RealTime() + 5
    net.Start(Net.sync)
    net.SendToServer()
end

H.Ready = false
hook.Add("InitPostEntity", "LDHolster.RequestSync", RequestSync)
timer.Create("LDHolster.RequestSync", 6, 0, RequestSync)
timer.Simple(0, RequestSync)

hook.Remove("PostPlayerDraw", "Holster_RealTime_V15")
hook.Add("PostPlayerDraw", "LDHolster.Render", function(ply)
    if not IsValid(ply) or not ply:Alive() or ply:GetNoDraw() then return end
    if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end

    local inventory = H.Inventories[ply:UserID()]
    if not inventory then return end
    local cached = InventoryClasses[inventory]
    if not cached or cached.revision ~= poseRevision then
        local classes = {}
        for class in pairs(inventory) do
            local pose = H.Poses[class] or H.DefaultPose
            if pose.visible then classes[#classes + 1] = class end
        end
        table.sort(classes)
        cached = {revision = poseRevision, classes = classes}
        InventoryClasses[inventory] = cached
    end
    local classes = cached.classes
    if #classes == 0 then return end

    local active = ply:GetActiveWeapon()
    local activeClass = IsValid(active) and active:GetClass()
    local modelPath = ply:GetModel()
    local slots = HolsterSlots[ply]
    if not slots or slots.modelPath ~= modelPath then
        slots = {modelPath = modelPath, byPose = setmetatable({}, {__mode = "k"}), bones = {}}
        HolsterSlots[ply] = slots
    end

    local drawnBack, drawnTorso = false, false
    local side, lift, forward
    for _, class in ipairs(classes) do
        local entry = inventory[class]
        if class == activeClass or entry.model == false then continue end
        local pose = H.Poses[class] or H.DefaultPose
        if not pose.visible then continue end

        local slot = slots.byPose[pose]
        if (slot == "back" and drawnBack) or (slot == "torso" and drawnTorso) then continue end

        if not side then side, lift = GetHolsterSway(ply) end
        local pos, angle, offset = GetAttachmentTransform(ply, pose, side, lift, slots.bones)
        if not pos then continue end

        -- La premiere pose exploitable fixe le cote, meme si l'os tourne ensuite.
        if not slot then
            forward = forward or Angle(0, ply:GetRenderAngles().y, 0):Forward()
            slot = offset:Dot(forward) >= 0 and "torso" or "back"
            slots.byPose[pose] = slot
            if (slot == "back" and drawnBack) or (slot == "torso" and drawnTorso) then continue end
        end

        if not IsValid(entry.model) then
            entry.model = H.CreateModel(entry.path) or false
            if entry.model and entry.appearance then H.BuildARC9Models(entry) end
        end
        if not entry.model then continue end

        DrawModelAt(entry.model, pos, angle, pose.scale, entry.hasMerge)
        if entry.parts then H.DrawARC9Models(entry, pos, angle, pose.scale) end
        if slot == "back" then drawnBack = true else drawnTorso = true end
        if drawnBack and drawnTorso then break end
    end
end)

