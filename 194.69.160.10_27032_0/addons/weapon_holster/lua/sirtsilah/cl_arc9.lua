-- oink.industries
-- lua source: addons/weapon_holster/lua/sirtsilah/cl_arc9.lua
local H = LDHolster
local origin, zeroAngle = Vector(), Angle()

-- Libere les pieces associees au modele holster.
-- @param entry table
function H.RemoveARC9Models(entry)
    for _, part in ipairs(entry.parts or {}) do
        if IsValid(part.model) then part.model:Remove() end
    end
    entry.parts, entry.hasMerge = nil, nil
end

-- Construit les pieces immobiles dans le repere du modele de l'arme.
-- @param entry table
function H.BuildARC9Models(entry)
    H.RemoveARC9Models(entry)
    local json = util.Decompress(entry.appearance)
    local appearance = json and util.JSONToTable(json)
    if not appearance then return end

    local base = entry.model
    base:SetPos(origin)
    base:SetAngles(zeroAngle)
    if isnumber(appearance.skin) then base:SetSkin(appearance.skin) end
    if isstring(appearance.groups) then base:SetBodyGroups(appearance.groups) end
    for _, change in ipairs(appearance.groupChanges or {}) do base:SetBodygroup(change[1], change[2]) end
    if isstring(appearance.material) then base:SetMaterial(appearance.material) end
    for _, override in ipairs(appearance.materials or {}) do base:SetSubMaterial(override[1], override[2]) end
    base.CustomCamoTexture = appearance.camo
    base.CustomCamoScale = appearance.camoScale
    base.CustomBlendFactor = appearance.camoBlend

    local hidden = {}
    for _, bone in ipairs(appearance.hidden or {}) do
        local index = isnumber(bone) and bone or base:LookupBone(bone)
        if index then
            base:ManipulateBoneScale(index, origin)
            hidden[index] = true
        end
    end
    local sequence = appearance.sequence
    if isstring(sequence) then sequence = base:LookupSequence(sequence) end
    if isnumber(sequence) and sequence >= 0 then base:ResetSequence(sequence) end
    base:SetupBones()

    local parts, byIndex = {}, {}
    entry.parts = parts
    for index, info in ipairs(appearance.parts or {}) do
        local parent = info.parent and byIndex[info.parent]
        if info.parent and not parent then continue end
        local anchor = parent and parent.model or base
        local bone = info.bone and anchor:LookupBone(info.bone)
        if (info.bone and not bone and not info.merge) or (anchor == base and hidden[bone]) then continue end

        local model = H.CreateModel(info.model)
        if not IsValid(model) then continue end
        if isnumber(info.skin) then model:SetSkin(info.skin) end
        if isstring(info.groups) then model:SetBodyGroups(info.groups) end
        if isstring(info.material) then
            for slot = 0, math.min(4, #model:GetMaterials() - 1) do model:SetSubMaterial(slot, info.material) end
        end
        if isnumber(info.scope) then model:SetSubMaterial(info.scope, "vgui/black") end
        model.CustomCamoTexture = appearance.camo
        model.CustomCamoScale = appearance.camoScale
        model.CustomBlendFactor = appearance.camoBlend

        if info.merge then
            model:SetParent(anchor)
            model:AddEffects(EF_BONEMERGE)
            if parent then parent.needsEntityTransform = true end
            entry.hasMerge = true
        end
        if parent then anchor:SetupBones() end
        local matrix = bone and anchor:GetBoneMatrix(bone)
        local anchorPos = matrix and matrix:GetTranslation() or origin
        local anchorAng = matrix and matrix:GetAngles() or zeroAngle
        local offset = Vector(info.pos[1], info.pos[2], info.pos[3])
        local rotation = Angle(info.ang[1], info.ang[2], info.ang[3])
        local pos, ang = LocalToWorld(offset, rotation, anchorPos, anchorAng)
        if parent and not parent.merge then
            pos, ang = LocalToWorld(pos * parent.scale, ang, parent.pos, parent.ang)
        end
        local scale = Vector(info.scale[1], info.scale[2], info.scale[3])
        local part = {model = model, pos = pos, ang = ang, scale = scale, merge = info.merge}
        parts[#parts + 1] = part
        byIndex[index] = part
    end
end

-- Dessine les accessoires avec la position, l'angle et l'echelle du holster.
-- @param entry table @param basePos Vector @param baseAng Angle @param scale number
function H.DrawARC9Models(entry, basePos, baseAng, scale)
    for _, part in ipairs(entry.parts) do
        local model = part.model
        if not IsValid(model) then continue end
        if part.poseScale ~= scale or not part.scaledPos then
            local size = part.scale
            if size.x == size.y and size.x == size.z then
                model:SetModelScale(size.x * scale, 0)
            else
                local matrix = Matrix()
                matrix:Scale(size * scale)
                model:EnableMatrix("RenderMultiply", matrix)
            end
            part.poseScale = scale
            part.scaledPos = part.pos * scale
        end
        local pos, ang = LocalToWorld(part.scaledPos, part.ang, basePos, baseAng)
        if part.merge or part.needsEntityTransform then
            model:SetPos(pos)
            model:SetAngles(ang)
        end
        model:SetRenderOrigin(pos)
        model:SetRenderAngles(ang)
        model:DrawModel()
    end
end

