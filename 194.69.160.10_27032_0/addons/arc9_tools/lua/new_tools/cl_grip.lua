-- oink.industries
-- lua source: addons/arc9_tools/lua/new_tools/cl_grip.lua
local prefix = "ValveBiped.Bip01_"
local sides = {"R_", "L_"}
local gripNames = {"right", "left"}
local defaultHands = "models/weapons/c_arms_citizen.mdl"
local hiddenScale = Vector(0.001, 0.001, 0.001)
local unitScale = Vector(1, 1, 1)
local wristContour = Vector(1, 0.94, 0.75)
local clearanceHull = Vector(1.3, 1.3, 1.3)
local heldVisible = 0.085
local worldRigs = setmetatable({}, {__mode = "k"})
local armCache = setmetatable({}, {__mode = "k"})
local depthPass = bit.bor(STUDIO_SHADOWDEPTHTEXTURE, STUDIO_SSAODEPTHTEXTURE)
local reportedModels = {}

local function toolModelAvailable(path)
    local stem = string.sub(path, 1, -5)
    return file.Exists(path, "GAME") and file.Exists(stem .. ".vvd", "GAME")
        and file.Exists(stem .. ".dx90.vtx", "GAME") and util.IsValidModel(path)
end

local function matrixAt(pos, direction, up)
    local matrix = Matrix()
    matrix:SetAngles(direction:AngleEx(up))
    matrix:SetTranslation(pos)
    return matrix
end

-- Apply the shortest rotation between the old and new limb directions.
local function turnLimb(matrix, oldStart, oldEnd, start, finish)
    local old = (oldEnd - oldStart):GetNormalized()
    local direction = (finish - start):GetNormalized()
    local up = matrix:GetUp()
    if math.abs(up:Dot(old)) > 0.98 then up = -matrix:GetRight() end
    local original = matrixAt(oldStart, old, up)
    local axis, cosine = old:Cross(direction), old:Dot(direction)
    if cosine > -0.998 then
        up = up + axis:Cross(up) + axis:Cross(axis:Cross(up)) / (1 + cosine)
    end
    return matrixAt(start, direction, up) * original:GetInverse() * matrix
end

local function modelRig(model)
    local cached = armCache[model]
    local name, count = model:GetModel(), model:GetBoneCount()
    if cached and cached.model == name and cached.count == count then return cached end
    local rig = {model = name, count = count, arms = {}}
    local writable = {}
    for id = 0, count - 1 do
        writable[id] = model:GetBoneName(id) ~= "__INVALIDBONE__" and model:BoneHasFlag(id, BONE_USED_BY_VERTEX_LOD0)
    end
    for index, side in ipairs(sides) do
        local stem = prefix .. side
        local upper, lower, hand = model:LookupBone(stem .. "UpperArm"), model:LookupBone(stem .. "Forearm"), model:LookupBone(stem .. "Hand")
        if writable[upper] and writable[lower] and writable[hand] then
            local clavicle = model:LookupBone(stem .. "Clavicle")
            local arm = {upper = upper, lower = lower, hand = hand, clavicle = writable[clavicle] and clavicle,
                sign = index == 1 and 1 or -1,
                fingers = {}, children = {}}
            local anchors = {[upper] = true, [lower] = true, [hand] = true}
            for id = 0, count - 1 do
                if not anchors[id] then
                    local parent, depth = model:GetBoneParent(id), 1
                    local anchor = parent
                    while anchor and anchor >= 0 and not anchors[anchor] do
                        anchor = model:GetBoneParent(anchor)
                        depth = depth + 1
                    end
                    if anchor and anchors[anchor] and writable[id] then
                        arm.children[#arm.children + 1] = {id = id, parent = parent, anchor = anchor, depth = depth,
                            wrist = model:GetBoneName(id) == stem .. "Wrist"}
                    end
                end
            end
            table.sort(arm.children, function(a, b) return a.depth < b.depth end)
            for digit = 0, 4 do
                local name = stem .. "Finger" .. digit
                arm.fingers[digit] = {model:LookupBone(name), model:LookupBone(name .. "1"), model:LookupBone(name .. "2")}
            end
            rig.arms[index] = arm
        end
    end
    armCache[model] = rig
    return rig
end

local function palmFrame(model, arm, hand)
    local index = arm.fingers[1][1]
    local middle = arm.fingers[2][1]
    local outer = arm.fingers[4][1] or arm.fingers[3][1]
    local a = index and model:GetBoneMatrix(index)
    local b = middle and model:GetBoneMatrix(middle)
    local c = outer and model:GetBoneMatrix(outer)
    local wrist = hand:GetTranslation()
    if a and b and c then
        local knuckles = (a:GetTranslation() + b:GetTranslation() * 2 + c:GetTranslation()) * 0.25
        local forward = knuckles - wrist
        local up = forward:Cross(a:GetTranslation() - c:GetTranslation()) * arm.sign
        if forward:LengthSqr() > 1 and up:LengthSqr() > 1 then
            return matrixAt(wrist, forward:GetNormalized(), up:GetNormalized()), forward:Length()
        end
    end
    return hand, 3.8
end

local fingerFlex = {
    power = {17, 65, 41},
    support = {12, 43, 26},
    precision = {17, 56, 39},
    pencil = {11, 44, 32},
    spray = {13, 59, 41},
    shaft = {20, 72, 46}
}
local fingerLimit = {48, 89, 66}

local function usesFingertips(grip)
    return grip.style == "precision" or grip.style == "pencil"
end

local function clearFinger(point, direction, length, data, contact, padding)
    local from = point - contact
    local width, depth = data.grip.width + padding, data.grip.depth + padding
    local x, y = from:Dot(data.back) / width, from:Dot(data.cross) / depth
    local dx = direction:Dot(data.back) * length / width
    local dy = direction:Dot(data.cross) * length / depth
    local fraction = math.Clamp(-(x * dx + y * dy) / math.max(dx * dx + dy * dy, 0.0001), 0, 1)
    x, y = x + dx * fraction, y + dy * fraction
    return x * x + y * y
end

local function bendFinger(point, straight, inward, length, previous, increment, limit, data, contact, pad)
    local desired = previous + increment
    local function test(bend)
        local radians = math.rad(bend)
        local direction = straight * math.cos(radians) + inward * math.sin(radians)
        return clearFinger(point, direction, length, data, contact, pad), direction
    end

    local clearance, direction = test(desired)
    if clearance >= 1 then return desired, direction end
    local base, baseDirection = test(previous)
    if base >= 1 then
        local outside, inside = previous, desired
        for _ = 1, 6 do
            local middle = (outside + inside) * 0.5
            local distance, candidate = test(middle)
            if distance >= 1 then
                outside, baseDirection = middle, candidate
            else
                inside = middle
            end
        end
        return outside, baseDirection
    end

    -- Short fingers and thick gloves can begin inside the padded ellipse.
    -- Prefer the nearest curl that leads outwards without bending the joint back.
    local best = desired
    if base > clearance then best, clearance, direction = previous, base, baseDirection end
    for _, bend in ipairs({previous + limit * 0.5, previous + limit}) do
        local distance, candidate = test(bend)
        if distance > clearance then best, clearance, direction = bend, distance, candidate end
    end
    return best, direction
end

local function digitJoint(start, finish, first, last, pole)
    local delta = finish - start
    local distance = delta:Length()
    local axis = delta / math.max(distance, 0.001)
    local along = (first * first + distance * distance - last * last) / math.max(2 * distance, 0.001)
    local height = math.sqrt(math.max(first * first - along * along, 0))
    local outward = (pole - axis * pole:Dot(axis)):GetNormalized()
    if outward:LengthSqr() < 0.01 then outward = axis:Angle():Up() end
    return start + axis * along + outward * height
end

local function reachContact(start, target, lengths, data, contact, digit, button)
    local first, middle, last = unpack(lengths)
    local thumb = digit == 0
    local pencilIndex = data.grip.style == "pencil" and digit == 1
    local precision = usesFingertips(data.grip)
    local flex = button and 19 or thumb and 25 or pencilIndex and 15 or precision and 43 or 36
    local span = math.sqrt(middle * middle + last * last + 2 * middle * last * math.cos(math.rad(flex)))
    local delta = target - start
    if delta:LengthSqr() < 0.01 then delta = data.forward end
    local total = first + span
    local minimum = total * 0.77
    if precision then
        -- The index can curl around a narrow handle. The thumb has a shorter bend.
        local bend = math.rad(thumb and 88 or 114)
        minimum = math.sqrt(first * first + span * span + 2 * first * span * math.cos(bend))
    end
    local distance = math.Clamp(delta:Length(), minimum, total * 0.997)
    local direction = delta:GetNormalized()
    local across = data.back:Cross(data.forward) * data.arm.sign
    local neutral = data.forward - data.back * 0.64
    if thumb then
        neutral = neutral + across * 0.58
    elseif button then
        neutral = neutral + data.axle * 0.92
    elseif data.grip.style == "pencil" then
        neutral = data.axle + data.forward * 0.35 - data.back * 0.75
    end
    neutral:Normalize()
    local alignment = direction:Dot(neutral)
    local cone = precision and 0.28 or 0.57
    if alignment < cone then
        local sideways = (direction - neutral * alignment):GetNormalized()
        direction = sideways:LengthSqr() > 0.01 and neutral * cone + sideways * math.sqrt(1 - cone ^ 2) or neutral
    end
    target = start + direction * distance

    local radial = (start + target) * 0.5 - contact
    local pole = button and (data.back + data.axle * 0.42) or (radial - data.axle * radial:Dot(data.axle))
    if pencilIndex then pole = data.back end
    if pole:LengthSqr() < 0.01 then pole = data.back end
    local base = digitJoint(start, target, first, span, pole)
    local joint = digitJoint(base, target, middle, last, pole)
    return {base, joint, target}
end

local function wrapDigits(model, arm, delta, data, contact, pressure, displacement)
    local posed = {}
    local flex = fingerFlex[data.grip.style]
    local spray = data.grip.style == "spray"
    for digit = 0, 4 do
        local ids = arm.fingers[digit]
        local a = ids[1] and model:GetBoneMatrix(ids[1])
        local b = ids[2] and model:GetBoneMatrix(ids[2])
        local c = ids[3] and model:GetBoneMatrix(ids[3])
        if a and b and c then
            a, b, c = delta * a, delta * b, delta * c
            local point = a:GetTranslation()
            local second = c:GetTranslation() - b:GetTranslation()
            local ends = {b:GetTranslation(), c:GetTranslation(), c:GetTranslation() + second * 0.80}
            local lengths = {point:Distance(ends[1]), second:Length(), second:Length() * 0.80}
            local target, button
            if digit == 0 then
                target = data.thumb + displacement
            elseif digit == 1 and data.control then
                button = spray
                local radial = data.control - data.contact
                radial = radial - data.axle * radial:Dot(data.axle)
                local pressNormal = button and data.axle or radial:GetNormalized()
                local gap = button and (0.30 - pressure * 0.18) or (0.20 - pressure * 0.09)
                target = data.control + displacement + pressNormal * gap
            elseif digit == 2 and data.rest then
                target = data.rest + displacement
            end
            local pins = target and reachContact(point, target, lengths, data, contact, digit, button)
            local outward = data.forward:Cross(data.back)
            local splay = math.Clamp((point - data.knuckles - displacement):Dot(outward) * 0.065, -0.15, 0.15)
            local straight = (data.forward + outward * splay):GetNormalized()
            local inward = -data.back
            local previous = 0
            for segment, joint in ipairs({a, b, c}) do
                local from = joint:GetTranslation()
                local length = lengths[segment]
                if length < 0.1 then break end
                local finish = pins and pins[segment]
                if not finish then
                    local maxBend = fingerLimit[segment]
                    local load = spray and 0 or pressure * 5
                    local curl = flex[segment] + (digit - 2) * 2 + load
                    if segment == 3 and data.grip.style ~= "support" then
                        local toward = contact - point
                        local closing = math.deg(math.atan2(toward:Dot(inward), toward:Dot(straight))) % 360
                        if closing < 192 then curl = Lerp(0.83, curl, closing - previous) end
                    end
                    curl = math.Clamp(curl, 0, maxBend)
                    local pad = (spray and 0.47 or 0.43) - segment * 0.055
                    local bend, direction = bendFinger(point, straight, inward, length, previous,
                        curl, maxBend, data, contact, pad)
                    finish = point + direction * length
                    previous = bend
                end
                posed[ids[segment]] = turnLimb(joint, from, ends[segment], point, finish)
                point = finish
            end
        end
    end
    return posed
end


local function transformPoint(matrix, point)
    return matrix:GetTranslation() + matrix:GetForward() * point.x - matrix:GetRight() * point.y + matrix:GetUp() * point.z
end

local function wrapViewDigits(model, data, handDelta, pressure)
    local posed = {}
    local view = data.viewGrip
    local thumbSide = data.back:Cross(data.forward) * data.arm.sign
    for digit = 0, 4 do
        local ids = data.arm.fingers[digit]
        local first = ids[1] and model:GetBoneMatrix(ids[1])
        local second = ids[2] and model:GetBoneMatrix(ids[2])
        local last = ids[3] and model:GetBoneMatrix(ids[3])
        if first and second and last then
            local origin, start, joint = first:GetTranslation(), second:GetTranslation(), last:GetTranslation()
            local middle = joint - start
            if origin:DistToSqr(start) > 0.01 and middle:LengthSqr() > 0.01 then
                local axis = Vector(middle:Dot(second:GetForward()), -middle:Dot(second:GetRight()), middle:Dot(second:GetUp()))
                local tip = transformPoint(last, axis * 0.8)
                local lengths = {origin:Distance(start), middle:Length(), joint:Distance(tip)}
                local ends = {start, joint, tip}
                local point = transformPoint(handDelta, origin)
                local straight, inward = data.forward, -data.back
                if digit == 0 then
                    straight = (data.forward * 0.78 + thumbSide * 0.62 - data.back * 0.12):GetNormalized()
                    inward = -thumbSide * 0.73 - data.back * 0.68
                end
                inward = (inward - straight * inward:Dot(straight)):GetNormalized()

                local angles = view.fingers[digit + 1]
                local pressed = view.pressed and view.pressed[digit]
                local spread, roll = angles[1], angles[2]
                if pressed then
                    spread = Lerp(pressure, spread, pressed[1])
                    roll = Lerp(pressure, roll, pressed[2])
                end
                spread, roll = math.rad(spread), math.rad(roll)
                straight = straight * math.cos(spread) + straight:Cross(inward) * math.sin(spread)
                inward = inward * math.cos(roll) + straight:Cross(inward) * math.sin(roll)

                local bend, shift = 0, handDelta
                for i, bone in ipairs({first, second, last}) do
                    local flex = angles[i + 2]
                    if pressed then flex = Lerp(pressure, flex, pressed[i + 2]) end
                    bend = bend + math.rad(flex)
                    local direction = straight * math.cos(bend) + inward * math.sin(bend)
                    local finish = point + direction * lengths[i]
                    -- Inherit the parent's roll and bend using the model's own segment lengths.
                    local moved = shift * bone
                    local matrix = turnLimb(moved, moved:GetTranslation(), transformPoint(shift, ends[i]), point, finish)
                    posed[ids[i]] = matrix
                    shift = matrix * bone:GetInverse()
                    point = finish
                end
            end
        end
    end
    return posed
end

local function handTarget(model, arm, grip, pos, ang, isolatedShoulder, gripShift, viewGrip)
    local upper = model:GetBoneMatrix(arm.upper)
    local lower = model:GetBoneMatrix(arm.lower)
    local hand = model:GetBoneMatrix(arm.hand)
    if not upper or not lower or not hand then return end

    local shoulder, elbow, wrist = upper:GetTranslation(), lower:GetTranslation(), hand:GetTranslation()
    local a, b = shoulder:Distance(elbow), elbow:Distance(wrist)
    if a < 1 or b < 1 then return end

    local palm, length = palmFrame(model, arm, hand)
    local center = grip.center + gripShift + (viewGrip and viewGrip.offset or vector_origin)
    local contact = LocalToWorld(center, angle_zero, pos, ang)
    local axle = (viewGrip and viewGrip.axis or grip.axis) * 1
    local back = (viewGrip and viewGrip.back or grip.back) * 1
    axle:Rotate(ang)
    back:Rotate(ang)
    back = (back - axle * back:Dot(axle)):GetNormalized()
    local cross = axle:Cross(back)
    local forward = (cross + axle * (viewGrip and viewGrip.slant or grip.slant)):GetNormalized()
    local pad = grip.style == "spray" and 1.02 or grip.style == "shaft" and 0.38 or 0.49
    local knuckles = contact + back * (grip.width + pad)
    local palmOffset = palm:GetInverse() * hand
    return {arm = arm, grip = grip, upper = upper, lower = lower, hand = hand, lengths = {a, b},
        shoulder = isolatedShoulder or shoulder, oldShoulder = shoulder, elbow = elbow, wrist = wrist,
        target = knuckles - forward * (length * 0.91), palmLength = length * 0.91,
        viewGrip = viewGrip, contact = contact, knuckles = knuckles, axle = axle, cross = cross, back = back, forward = forward,
        thumb = LocalToWorld(grip.thumb + gripShift, angle_zero, pos, ang),
        control = grip.control and LocalToWorld(grip.control + gripShift, angle_zero, pos, ang),
        rest = grip.rest and LocalToWorld(grip.rest + gripShift, angle_zero, pos, ang),
        palmBack = palm:GetUp(), palmOffset = palmOffset}
end

local function solveElbow(shoulder, target, a, b, rest, handForward, outward)
    local reach = target - shoulder
    local axis = reach:LengthSqr() > 0.001 and reach:GetNormalized() or outward
    local distance = math.Clamp(reach:Length(), math.abs(a - b) + 0.03, (a + b) * 0.99)
    local along = (a * a + distance * distance - b * b) / (2 * distance)
    local radius = math.sqrt(math.max(a * a - along * along, 0))
    local pole = (rest - axis * rest:Dot(axis)):GetNormalized()
    if pole:LengthSqr() < 0.01 then pole = axis:Angle():Up() end

    -- Keep the bend on the outside of the body. Wrist alignment can steer
    -- the elbow around its circle, but must never flip it over the shoulder.
    local handAxis = handForward:Dot(axis)
    local preferred = axis * handAxis - handForward
    local lateral = preferred:Length()
    if lateral > 0.01 and radius > 0.01 then
        preferred = preferred / lateral
        local alignment = ((distance - along) * handAxis + radius * lateral * pole:Dot(preferred)) / b
        local steer = math.Clamp((0.83 - alignment) / 0.58, 0, 1)
        local candidate = axis * along + (pole + preferred * (steer * 1.08)):GetNormalized() * radius
        local limit = math.max(0.8, reach.z * 0.24)
        local belowShoulder = math.Clamp((limit + 1.5 - candidate.z) / 1.5, 0, 1)
        local besideBody = math.Clamp((candidate:Dot(outward) + 5) / 3, 0, 1)
        pole = (pole + preferred * (steer * Lerp(belowShoulder * besideBody, 0.54, 1.08))):GetNormalized()
    end
    return shoulder + axis * along + pole * radius, shoulder + axis * distance
end

local function turnForearm(data, elbow, wrist, blend)
    local lower = turnLimb(data.lower, data.elbow, data.wrist, elbow, wrist)
    local axis = (wrist - elbow):GetNormalized()
    local shift = lower * data.lower:GetInverse()
    local back = data.palmBack
    local raw = shift:GetForward() * back.x - shift:GetRight() * back.y + shift:GetUp() * back.z
    local old = (raw - axis * raw:Dot(axis)):GetNormalized()
    local desired = (data.back - axis * data.back:Dot(axis)):GetNormalized()
    if old:LengthSqr() < 0.1 or desired:LengthSqr() < 0.1 then return lower end
    local turn = math.atan2(axis:Dot(old:Cross(desired)), old:Dot(desired))
    local twist = math.Clamp(turn, -2.07, 2.07) * (0.77 * blend)
    local up = old * math.cos(twist) + axis:Cross(old) * math.sin(twist)
    return matrixAt(elbow, axis, up) * matrixAt(elbow, axis, old):GetInverse() * lower
end

local function applyArm(model, data, displacement, pose, blend)
    if blend <= 0 and data.shoulder == data.oldShoulder then return end
    local arm = data.arm
    local facing = pose.facing
    local outward = facing:Right() * arm.sign
    local target = data.target + displacement
    if blend < 1 then target = LerpVector(blend, data.wrist, target) end
    local shoulder = data.shoulder
    local pole = outward * (pose.floor and 0.80 or 0.58) - facing:Up() * 1.25
        + facing:Forward() * (pose.floor and 0.20 or -0.20)
    local handForward = data.forward
    if blend < 1 then
        pole = LerpVector(blend, (data.elbow - data.oldShoulder):GetNormalized(), pole:GetNormalized())
        handForward = LerpVector(blend, (data.wrist - data.elbow):GetNormalized(), handForward):GetNormalized()
    end
    local a, b = unpack(data.lengths)
    local elbow, wrist = solveElbow(shoulder, target, a, b, pole, handForward, outward)
    local forearm = (wrist - elbow):GetNormalized()
    local tangent = forearm - data.back * forearm:Dot(data.back)
    local mismatch = math.Clamp((0.82 - forearm:Dot(data.forward)) / 0.45, 0, 1) * blend
    if not pose.firstPerson and mismatch > 0.001 and tangent:LengthSqr() > 0.09 then
        local cross = data.forward:Cross(data.back)
        local limit = usesFingertips(data.grip) and 0.58 or 0.43
        local turn = math.Clamp(math.atan2(tangent:Dot(cross), tangent:Dot(data.forward)), -limit, limit)
        turn = turn * mismatch
        local forward = data.forward * math.cos(turn) + cross * math.sin(turn)
        -- Rotate around the hand's contact with the grip to ease wrist deviation.
        local pivot = data.knuckles + displacement
        local candidate = pivot - forward * data.palmLength
        if blend < 1 then candidate = LerpVector(blend, data.wrist, candidate) end
        if candidate:DistToSqr(shoulder) <= ((a + b) * 0.985) ^ 2 then
            data.forward = forward
            elbow, wrist = solveElbow(shoulder, candidate, a, b, pole, forward, outward)
        end
    end
    local upper = turnLimb(data.upper, data.oldShoulder, data.elbow, shoulder, elbow)
    local lower = turnForearm(data, elbow, wrist, blend)
    local hand = matrixAt(wrist, data.forward, data.back) * data.palmOffset
    if blend < 1 then hand:SetAngles(LerpAngle(blend, data.hand:GetAngles(), hand:GetAngles())) end
    local delta = hand * data.hand:GetInverse()
    local deltas = {[arm.upper] = upper * data.upper:GetInverse(), [arm.lower] = lower * data.lower:GetInverse(), [arm.hand] = delta}
    local fingers = data.viewGrip and wrapViewDigits(model, data, delta, pose.pressure)
        or wrapDigits(model, arm, delta, data, data.contact + displacement, pose.pressure, displacement)
    local wristScale = pose.firstPerson and LerpVector(blend, unitScale, wristContour)

    for _, child in ipairs(arm.children) do
        local bone = model:GetBoneMatrix(child.id)
        local shift = deltas[child.parent] or deltas[child.anchor]
        if bone and shift then
            local posed = fingers[child.id]
            if posed and blend < 1 then
                local rest = shift * bone
                posed:SetTranslation(LerpVector(blend, rest:GetTranslation(), posed:GetTranslation()))
                posed:SetAngles(LerpAngle(blend, rest:GetAngles(), posed:GetAngles()))
            end
            posed = posed or shift * bone
            if child.wrist then
                local coupled = delta * bone
                posed:SetAngles(LerpAngle(blend * 0.66, posed:GetAngles(), coupled:GetAngles()))
            end
            deltas[child.id] = posed * bone:GetInverse()
            if child.wrist and wristScale then
                -- Keep the wrist's length. Skin weights carry the narrower
                -- cross-section into the adjacent hand and sleeve.
                posed:Scale(wristScale)
            end
            model:SetBoneMatrix(child.id, posed)
        end
    end
    model:SetBoneMatrix(arm.upper, upper)
    model:SetBoneMatrix(arm.lower, lower)
    model:SetBoneMatrix(arm.hand, hand)
    if arm.clavicle and data.shoulder ~= data.oldShoulder then
        local clavicle = model:GetBoneMatrix(arm.clavicle)
        if clavicle then
            clavicle:SetTranslation(clavicle:GetTranslation() + shoulder - data.oldShoulder)
            model:SetBoneMatrix(arm.clavicle, clavicle)
        end
    end
end

local function hideUnusedArm(model, arm, pose)
    local hidden = Matrix()
    hidden:SetScale(hiddenScale)
    hidden:SetTranslation(pose.eye - pose.facing:Forward() * 18 - pose.facing:Up() * 26)
    if arm.clavicle and model:GetBoneMatrix(arm.clavicle) then model:SetBoneMatrix(arm.clavicle, hidden) end
    for _, id in ipairs({arm.upper, arm.lower, arm.hand}) do
        if model:GetBoneMatrix(id) then model:SetBoneMatrix(id, hidden) end
    end
    for _, child in ipairs(arm.children) do
        if model:GetBoneMatrix(child.id) then model:SetBoneMatrix(child.id, hidden) end
    end
end

local mopClearance = {
    {"Spine", 7.6}, {"Spine1", 9.0}, {"Spine2", 9.0}, {"Spine4", 8.7}, {"Neck1", 6.3}, {"Head1", 7.3}
}

local function clearMopShaft(model, profile, pose)
    local topLength = profile.shaftTop - profile.tip.z
    local shaft = pose.ang:Up()
    local forward, right = pose.facing:Forward(), pose.facing:Right()
    local tip = pose.tip
    local slideSideways = pose.wallNormal and pose.wallNormal:Dot(forward) < -0.30
    local rise = math.max(shaft.z, 0.1)
    local x, y = shaft:Dot(forward) / rise, shaft:Dot(right) / rise
    local oldX, oldY = x, y

    -- Follow the animated chest and head. Pitch and crouch can move them well
    -- past the player's collision hull without moving the mop head.
    for _, sample in ipairs(mopClearance) do
        local id = model:LookupBone(prefix .. sample[1])
        local matrix = id and model:GetBoneMatrix(id)
        if matrix then
            local delta = matrix:GetTranslation() - tip
            local height = math.Clamp(delta.z, 1, topLength / math.sqrt(1 + x * x + y * y))
            local radius = sample[2] ^ 2 - (delta.z - height) ^ 2
            local bx, by = delta:Dot(forward), delta:Dot(right)
            local dx, dy = x * height - bx, y * height - by
            if radius > 0 and dx * dx + dy * dy < radius then
                if slideSideways then
                    y = math.max(y, (by + math.sqrt(radius - dx * dx)) / height)
                else
                    x = math.max(x, (bx + math.sqrt(radius - dy * dy)) / height)
                end
            end
        end
    end

    if x == oldX and y == oldY then return end
    shaft = (forward * x + right * y + vector_up):GetNormalized()
    if slideSideways then
        local intoWall = shaft:Dot(pose.wallNormal)
        if intoWall < 0 then shaft = (shaft - pose.wallNormal * intoWall):GetNormalized() end
    end
    pose.ang = (forward - shaft * forward:Dot(shaft)):GetNormalized():AngleEx(shaft)
    pose.pos = LocalToWorld(-profile.tip, angle_zero, tip, pose.ang)
end

local function mopReach(data, shaft)
    local reach = data.target - data.shoulder
    local length = (data.lengths[1] + data.lengths[2]) * 0.975
    local along = -reach:Dot(shaft)
    local distanceFromShaft = math.max(0, reach:LengthSqr() - along * along)
    local radius = math.sqrt(math.max(length * length - distanceFromShaft, 0))
    return along, radius, distanceFromShaft, length, reach
end

local function slideMopGrip(data, shaft, low, high)
    local along, radius, distanceFromShaft, length, reach = mopReach(data, shaft)
    local closest = math.Clamp(math.Clamp(0, along - radius, along + radius), low, high)
    local minimum = length * 0.30
    if distanceFromShaft < minimum * minimum then
        local inner = math.sqrt(minimum * minimum - distanceFromShaft)
        if closest > along - inner and closest < along + inner then
            local down = math.Clamp(along - inner, low, high)
            local up = math.Clamp(along + inner, low, high)
            local downFits = down <= along - inner
            local upFits = up >= along + inner
            -- Slide away from a fully folded elbow without stepping off the handle.
            if upFits and (not downFits or math.abs(up) < math.abs(down)) then
                closest = up
            else
                closest = down
            end
        end
    end
    local displacement = shaft * closest
    reach = reach + displacement

    -- Let the shoulder follow the reach a little at the far end of the stroke.
    -- This keeps the fingertips on the shaft without stretching the forearm.
    local over = math.Clamp(reach:Length() - length, 0, 2.0)
    data.shoulder = data.shoulder + reach:GetNormalized() * over
    return displacement, closest
end

local function handTargets(model, arms, profile, pose, isolated)
    local targets = {}
    for i, side in ipairs(gripNames) do
        local grip, arm = profile[side], arms[i]
        if grip and arm then
            local shoulder
            if isolated then
                local facing = pose.facing
                local down = facing:Up()
                if pose.view then
                    down = LerpVector(math.Clamp(math.abs(pose.view.p) / 90, 0, 1) * 0.55, down, pose.view:Up())
                end
                local setback = pose.floor and 3.0 or 6.5
                shoulder = pose.eye - facing:Forward() * setback - down * 12 + facing:Right() * (8.8 * arm.sign)
            end
            local viewGrip = pose.firstPerson and profile.viewGrip and profile.viewGrip[side]
            local target = handTarget(model, arm, grip, pose.pos, pose.ang, shoulder, pose.gripShift or vector_origin, viewGrip)
            if target then
                local support = math.Clamp((pose.visible - 0.19) / 0.54, 0, 1)
                target.blend = (pose.firstPerson or i == 1) and math.min(pose.visible / heldVisible, 1)
                    or support * support * (3 - 2 * support)
                target.primary = i == 1
                targets[#targets + 1] = target
            end
        elseif isolated and arm then
            hideUnusedArm(model, arm, pose)
        end
    end
    return targets
end

local function limitToolReach(targets, pose)
    local displacement = Vector()
    if pose.contact and pose.weight > 0 then
        -- Lead a reaching hand with the shoulder before pulling the tool back.
        for _, data in ipairs(targets) do
            local reach = data.target - data.shoulder
            local slack = reach:Length() - (data.lengths[1] + data.lengths[2]) * 0.965
            data.shoulder = data.shoulder + reach:GetNormalized() * (math.Clamp(slack, 0, 2.3) * pose.weight)
        end
    end
    -- Treat the held model as one rigid object when either arm reaches its limit.
    for _ = 1, 4 do
        local corrected = false
        for _, data in ipairs(targets) do
            local reach = data.target + displacement - data.shoulder
            local limit = (data.lengths[1] + data.lengths[2]) * 0.965
            local distance = reach:Length()
            if distance > limit and data.blend > 0 then
                displacement = displacement - reach * ((distance - limit) / distance * data.blend)
                corrected = true
            end
        end
        if not corrected then break end
    end
    return displacement
end

local function viewWristAlignment(data, pose, displacement)
    local facing = pose.facing
    local outward = facing:Right()
    local rest = outward * 0.58 - facing:Up() * 1.25 - facing:Forward() * 0.20
    local a, b = unpack(data.lengths)
    local elbow, wrist = solveElbow(data.shoulder, data.target + displacement, a, b, rest, data.forward, outward)
    local forearm = (wrist - elbow):GetNormalized()
    return math.Clamp(forearm:Dot(data.forward), -1, 1), forearm
end

local function easeViewWrist(model, arms, profile, pose, isolated, targets, displacement)
    local data = targets[1]
    local limit = data and data.primary and data.viewGrip and (data.viewGrip.wristLimit or 38)
    if not limit or pose.wristAdjusted then return targets, displacement end
    pose.wristAdjusted = true

    local alignment, forearm = viewWristAlignment(data, pose, displacement)
    if alignment >= math.cos(math.rad(limit)) then return targets, displacement end

    local localPivot = LerpVector(pose.weight, profile.right.center, profile.tip)
    local pivot = LocalToWorld(localPivot, angle_zero, pose.pos + displacement, pose.ang)
    local remaining = data.viewGrip.wristCorrectionLimit or 25
    local passes = data.viewGrip.wristCorrectionLimit and 3 or 1
    -- Rotate the tool and grip together around the working end. Recompute
    -- reach between steps because each rotation also moves the wrist.
    for _ = 1, passes do
        local bend = math.deg(math.acos(alignment))
        local turn = math.min((bend - limit) * 1.35, 25, remaining)
        if turn <= 0 then break end
        local axis = data.forward:Cross(forearm):GetNormalized()
        if axis:LengthSqr() < 0.01 then break end

        local pos, angle = pose.pos, pose.ang
        local corrected = Angle(angle.p, angle.y, angle.r)
        corrected:RotateAroundAxis(axis, turn)
        local offset = LocalToWorld(localPivot, angle_zero, vector_origin, corrected)
        pose.pos, pose.ang = pivot - offset, corrected

        local alternate = handTargets(model, arms, profile, pose, isolated)
        local shift = limitToolReach(alternate, pose)
        local primary = alternate[1]
        local nextAlignment, nextForearm
        if primary and primary.primary then
            nextAlignment, nextForearm = viewWristAlignment(primary, pose, shift)
        end
        if not nextAlignment or nextAlignment <= alignment then
            pose.pos, pose.ang = pos, angle
            break
        end

        targets, displacement, data = alternate, shift, primary
        alignment, forearm = nextAlignment, nextForearm
        remaining = remaining - turn
    end

    return targets, displacement
end

local function placeArms(model, tool, pose, isolated)
    if pose.visible < (pose.firstPerson and heldVisible or 0.015) then return pose.pos end
    local arms = modelRig(model).arms
    local profile = tool:GetToolProfile()
    if pose.floor then
        if not isolated then clearMopShaft(model, profile, pose) end
        if pose.firstPerson and pose.view then
            local view = pose.view:Forward()
            local drop = -pose.ang:Up():Dot(view)
            if drop > 0.40 then
                -- Slide both hands down the shaft when a low camera crowds the upper grip.
                local grip = LocalToWorld(profile.right.center + pose.gripShift, angle_zero, pose.pos, pose.ang)
                local depth = (grip - pose.eye):Dot(view)
                local lowerBy = math.Clamp((17 - depth) / drop, 0, 7) * math.Clamp((drop - 0.40) / 0.25, 0, 1)
                pose.gripShift = pose.gripShift - Vector(0, 0, lowerBy)
            end
        end
    end
    local targets = handTargets(model, arms, profile, pose, isolated)

    if pose.floor then
        local shaft = pose.ang:Up()
        local upperLimit = math.min(7.0, profile.shaftTop - profile.right.center.z - pose.gripShift.z - 3.2)
        local spacing = profile.right.center.z - profile.left.center.z
        local lowerLimit, gap = -3.5, 5.3
        local upperMinimum = lowerLimit
        local support = targets[2]
        if support then
            -- Move both grips up when the lower arm needs more reach.
            local along, radius = mopReach(support, shaft)
            local upperAlong, upperRadius = mopReach(targets[1], shaft)
            local reachableTop = math.Clamp(upperAlong + upperRadius, lowerLimit, upperLimit)
            upperMinimum = Lerp(support.blend, lowerLimit, math.Clamp(along - radius + gap - spacing, lowerLimit, reachableTop))
        end
        local upperSlide = 0
        for _, data in ipairs(targets) do
            local low = data.primary and upperMinimum or lowerLimit
            local high = data.primary and upperLimit or upperSlide + spacing - gap
            local shift, slide = slideMopGrip(data, shaft, low, high)
            if data.primary then upperSlide = slide end
            applyArm(model, data, shift, pose, data.blend)
        end
        return pose.pos
    end

    local displacement = limitToolReach(targets, pose)
    if pose.firstPerson then
        targets, displacement = easeViewWrist(model, arms, profile, pose, isolated, targets, displacement)
    end
    for _, data in ipairs(targets) do applyArm(model, data, displacement, pose, data.blend) end
    return pose.pos + displacement
end

local function workingTip(profile, origin, angle, tip, normal)
    if profile.wheelCenter and normal then
        local axle = angle:Up()
        local radial = axle * normal:Dot(axle) - normal
        if radial:LengthSqr() > 0.08 then
            radial:Normalize()
            -- The rear half of the wheel is covered by the guard.
            if radial:Dot(angle:Forward()) > 0.12 then
                return LocalToWorld(profile.wheelCenter, angle_zero, origin, angle) + radial * profile.wheelRadius
            end
        end
    end
    return LocalToWorld(tip or profile.tip, angle_zero, origin, angle)
end

local function workPoint(tool, owner, profile, now)
    local frame = FrameNumber()
    local sample = tool.ToolAimSample
    if sample and sample.frame == frame then return sample.point, sample.weight, sample.contact, sample.normal end

    local normal = tool:GetToolContactNormal()
    local contact = normal:LengthSqr() > 0.5
    local point = contact and tool:GetToolContactPoint() + normal * 0.38
        or owner:GetShootPos() + owner:GetAimVector() * profile.range
    if contact and owner == LocalPlayer() then
        local valid, trace = tool:GetToolContact(owner, profile)
        contact = valid and trace ~= nil
        if contact then
            normal = trace.HitNormal
            point = trace.HitPos + normal * 0.38
        end
    end
    local weight = contact and 1 or 0
    local elapsed = sample and now - sample.time or 1
    local lostAt
    if sample and elapsed >= 0 and elapsed < 0.12 and sample.point:DistToSqr(point) < 1600 then
        local alpha = 1 - math.exp(-elapsed * (contact and 18 or 25))
        point = LerpVector(alpha, sample.point, point)
        weight = Lerp(alpha, sample.weight, weight)
    end
    if profile.releaseRecoil and sample and not contact and elapsed < 0.12 then
        lostAt = sample.contact and sample.weight > 0.78 and now or sample.lostAt
    end
    normal = contact and normal or nil
    tool.ToolAimSample = {frame = frame, time = now, point = point, weight = weight, contact = contact,
        normal = normal, lostAt = lostAt}
    return point, weight, contact, normal
end

local function pointTool(owner, profile, target, contact, normal, pivot, facing, roll, first)
    local reach = target - pivot
    local reference = first and facing or Angle(math.Clamp(owner:EyeAngles().p, -56, 62), facing.y, 0)
    local distance = reach:Dot(reference:Forward())
    if usesFingertips(profile.right) then
        local depth = math.max(distance, profile.contact == "axial" and 11 or 7)
        local side = math.Clamp(reach:Dot(reference:Right()), -depth * 0.73, depth * 0.73)
        local height = math.Clamp(reach:Dot(reference:Up()), -depth * 0.66, depth * 0.66)
        local direction = reference:Forward() * depth + reference:Right() * side + reference:Up() * height
        reference = direction:GetNormalized():AngleEx(reference:Up())
    elseif first and profile.viewWorkAngle then
        reference = select(2, LocalToWorld(vector_origin, profile.viewWorkAngle, vector_origin, reference))
    end
    local _, direction = LocalToWorld(vector_origin, Angle(0, 0, roll), vector_origin, reference)
    local relativeTip = profile.tip - profile.right.center
    local axis = (profile.aimAxis or relativeTip):Angle()
    local _, inverse = WorldToLocal(vector_origin, angle_zero, vector_origin, axis)
    local _, angle = LocalToWorld(vector_origin, inverse, vector_origin, direction)
    if contact < 0.005 or profile.spray then return angle, vector_origin end

    local origin = LocalToWorld(-profile.right.center, angle_zero, pivot, angle)
    local tip = workingTip(profile, origin, angle, nil, normal)
    local correction = target - direction:Forward() * (profile.reachGap or 0) - tip
    local front, right, up = facing:Forward(), facing:Right(), facing:Up()
    local fore = math.Clamp(correction:Dot(front), first and -22 or -17, first and 14 or 16)
    -- Leave space between the handle and the camera on very near surfaces.
    if first then fore = math.max(fore, 9.5 - (pivot - EyePos()):Dot(front)) end
    local side = math.Clamp(correction:Dot(right), -9.8, 9.8)
    local lift = math.Clamp(correction:Dot(up), -7.2, profile.right.style == "pencil" and 8.6 or 13)
    return angle, (front * fore + right * side + up * lift) * contact
end

local function keepClear(tool, owner, profile, point, angle, eye, facing)
    local direction = facing:Forward()
    local tip = LocalToWorld(profile.tip, angle_zero, point, angle)
    local handle = LocalToWorld(profile.right.center, angle_zero, point, angle)
    local trace = util.TraceHull({start = eye, endpos = tip, mins = -clearanceHull, maxs = clearanceHull,
        filter = {owner, tool}, mask = MASK_SOLID})
    if not trace.Hit or trace.StartSolid then return point end

    local normal = trace.HitNormal
    local depth = (tip - trace.HitPos):Dot(normal)
    local available = math.max(0, (handle - eye):Dot(direction) - 4.8)
    local retract = math.min(13, available / math.max(0.25, -normal:Dot(direction)))
    return point + normal * math.min(retract, math.max(0, -depth))
end

local function releaseWorldRig(owner, rig)
    if IsValid(owner) and rig.callback then
        owner:RemoveCallback("BuildBonePositions", rig.callback)
        owner:InvalidateBoneCache()
    end
    worldRigs[owner] = nil
end

local function firstPersonTool(owner)
    if not IsValid(owner) then return end
    local tool = owner:GetActiveWeapon()
    if not IsValid(tool) or not tool.IsNewTool then return end
    if owner:ShouldDrawLocalPlayer() or GetViewEntity() ~= owner then return end
    if tool:CanOperate(owner) and tool:GetToolProfile() then return tool end
end

local function motion(tool, owner, first, phase, smooth, viewOrigin, viewAngles)
    local now, profile = CurTime(), tool:GetToolProfile()
    local aim = owner:EyeAngles()
    local eye = first and (viewOrigin or EyePos()) or owner:GetShootPos()
    local view = first and (viewAngles or EyeAngles()) or aim
    local state, progress, weight, visible, rotor, speed = tool:GetToolMotion(now)
    local cycle, _, press = tool:GetToolStroke(now, profile)
    local back = 1 - visible
    local wave = math.sin(cycle * math.pi * 2)
    local slip = 0
    if state == phase.slip then
        slip = 0.53 * smooth(progress / 0.30) * (1 - smooth((progress - 0.30) / 0.70))
    end
    if profile.contact == "floor" then
        local pose = tool:GetMopPose(owner, profile, weight, cycle, back, slip)
        pose.eye, pose.view, pose.visible, pose.state = eye, view, visible, state
        pose.firstPerson = first
        pose.floor, pose.weight, pose.pressure = true, weight, press * weight
        pose.contact = pose.contact and pose.contact.HitPos
        return pose
    end

    local facing = Angle(0, view.y, 0)
    local frame = Angle(math.Clamp(view.p, -58, 68) * (first and 0.88 or 0.64), view.y, first and view.r or 0)
    local target, contact, touching, normal = workPoint(tool, owner, profile, now)
    local lostAt = tool.ToolAimSample.lostAt
    if state == phase.work and lostAt then
        local recoil = (now - lostAt - 0.07) / 0.27
        slip = 0.48 * smooth(recoil / 0.30) * (1 - smooth((recoil - 0.30) / 0.70))
    end
    local load = contact * weight
    local vibration = math.sin(rotor * (profile.spin or 6) * math.pi * 2) * (profile.tremor or 0)
        * speed * (0.25 + 0.75 * load)
    local impulse = profile.kickFrequency and math.max(0, math.cos(rotor * profile.kickFrequency * math.pi * 2)) ^ 6
        * load or 0
    local carry = (1 - weight) * visible
    local handling = math.sin(back * math.pi) * (profile.carryWeight or 0.6)
    local stride = math.Clamp(owner:GetVelocity():Length2D() / 280, 0, 1) * carry
    local step = now * 9.5
    local side = (profile.left and 5.1 or 6.4) + (profile.sway or 0) * wave * weight + (profile.missSide or 0.7) * slip
        + math.sin(step) * stride * 0.52 + handling * (profile.left and 0.45 or 1.3)
    local front = (first and (profile.viewFront or 24.3) or 18.8)
        + weight * profile.reach + press * (profile.thrust or 0) * load - 5.2 * back - 3.4 * slip - 0.48 * impulse
    local height = (first and (profile.viewHeight or -7.0) or -11.0) + vibration + 1.2 * slip
        + math.cos(step * 2) * stride * 0.45 + math.sin(now * 1.8) * carry * 0.13 + handling * 0.66
    local pivot = eye + frame:Forward() * front + frame:Right() * side + frame:Up() * height
        + (facing:Right() * 3.8 - facing:Up() * 21.5) * back
    local positionOffset = vector_origin
    local idle = first and profile.viewIdleAngle
    local tilt = Angle((idle and idle.p or profile.idlePitch or -3.8) + 23 * back - handling * 4,
        (idle and idle.y or profile.idleYaw or 17) + 16 * back,
        (idle and idle.r or profile.idleRoll or -4) - 11 * back)
    local _, angle = LocalToWorld(vector_origin, tilt, vector_origin, frame)
    if profile.holdAngle then
        _, angle = LocalToWorld(vector_origin, profile.holdAngle, vector_origin, angle)
    end
    if weight > 0 then
        local steadyRoll = first and profile.viewSteadyRoll or profile.steadyRoll or 0
        local turn = profile.spin and load * 0.28 or press - 0.30
        local roll = steadyRoll + (profile.roll or 0) * turn + vibration * 4 + impulse * 1.6
        local workAngle, correction = pointTool(owner, profile, target, contact, normal, pivot, frame, roll, first)
        angle = LerpAngle(weight * (1 - back), angle, workAngle)
        positionOffset = correction * (weight * (1 - slip))
    end
    angle.p = angle.p + profile.missPitch * slip
    angle.y = angle.y - 4 * slip
    angle.r = angle.r + profile.missRoll * slip
    local pos = LocalToWorld(-profile.right.center, angle_zero, pivot + positionOffset, angle)
    pos = keepClear(tool, owner, profile, pos, angle, eye, frame)
    local spin = profile.spin and (rotor * profile.spin * 360) % 360
    local pressure = weight
    if tool.ToolProfile == "soldering_iron" then
        pressure = weight * (0.20 + 0.80 * contact)
    elseif profile.beats then
        pressure = press * weight
    end
    return {pos = pos, ang = angle, eye = eye, view = view, facing = facing, visible = visible, weight = weight, firstPerson = first,
        pressure = pressure, spin = spin, state = state, contact = touching and target or nil, normal = normal}
end

return function(SWEP, phase, smooth)
    function SWEP:GetRenderedToolTip(pos, pose, tip)
        return workingTip(self:GetToolProfile(), pos, pose.ang, tip, pose.normal)
    end

    function SWEP:ReleaseToolModels()
        self:StopToolFeedback()
        if IsValid(self.ToolRenderModel) then self.ToolRenderModel:Remove() end
        if IsValid(self.ToolHandsModel) then self.ToolHandsModel:Remove() end
        self.ToolRenderModel, self.ToolHandsModel = nil, nil
        self.PrimaryToolModel, self.ToolViewFrame, self.ToolBodyPose = nil, nil, nil
        self.ToolRotorAngle, self.ToolRotorBone = nil, nil
        self.ToolModelFallback, self.NextToolModelCheck = nil, nil
        self.ToolAimSample, self.ToolWorkingEnd = nil, nil
        for owner, rig in pairs(worldRigs) do
            if rig.tool == self then releaseWorldRig(owner, rig) end
        end
    end

    function SWEP:GetToolRenderModel()
        local model = self.ToolRenderModel
        local path = self.WorldModel
        if IsValid(model) and self.PrimaryToolModel == path then return model end
        local now = RealTime()
        if now < (self.NextToolModelCheck or 0) then return model end
        self.NextToolModelCheck = now + 1

        local function loadModel(candidate)
            if not candidate or not toolModelAvailable(candidate) then return end
            if IsValid(model) and model:GetModel() == candidate then return model end
            local replacement = ClientsideModel(candidate, RENDERGROUP_OPAQUE)
            if not IsValid(replacement) then return end
            if replacement:GetModel() == "models/error.mdl" then
                replacement:Remove()
                return
            end
            return replacement
        end
        local replacement = loadModel(path)
        local alternative
        if not IsValid(replacement) then
            local old = self.ToolFallbackModel
            if old then
                replacement = loadModel(old)
                if IsValid(replacement) then alternative = {model = old} end
            end
            if not alternative then
                alternative = self:GetToolProfile().fallback
                replacement = alternative and loadModel(alternative.model)
            end
            if not reportedModels[path] then
                reportedModels[path] = true
                print("[NEW TOOLS] Missing tool model: " .. path)
            end
        end
        if not IsValid(replacement) or replacement == model then return model end
        if IsValid(model) then model:Remove() end
        model = replacement
        model:SetNoDraw(true)
        model:SetRenderMode(RENDERMODE_NORMAL)
        model:SetColor(color_white)
        if self:GetToolProfile().contact == "floor" then
            model:SetRenderBounds(Vector(-8, -8, -2), Vector(8, 8, 57))
        end
        model:SetupBones()
        self.ToolRenderModel, self.ToolModelFallback = model, alternative
        self.PrimaryToolModel = not alternative and path or nil
        self.ToolRotorBone = model:LookupBone("tool_rotor")
        self.ToolRotorAngle = nil
        return model
    end

    function SWEP:DrawHeldTool(pos, pose, flags)
        if pose.visible < heldVisible then return end
        local model = self:GetToolRenderModel()
        if not IsValid(model) then return end
        local origin, angles = pos, pose.ang
        local alternative = self.ToolModelFallback
        if alternative and alternative.offset then
            origin, angles = LocalToWorld(alternative.offset, alternative.angle, pos, pose.ang)
        end
        model:SetPos(origin)
        model:SetAngles(angles)
        if pose.spin and pose.spin ~= self.ToolRotorAngle and self.ToolRotorBone then
            local axis = self:GetToolProfile().spinAngle or Angle(0, 0, 1)
            model:ManipulateBoneAngles(self.ToolRotorBone, axis * pose.spin)
            self.ToolRotorAngle = pose.spin
        end
        flags = flags or STUDIO_RENDER
        model:InvalidateBoneCache()
        model:DrawModel(flags)
        if bit.band(flags, depthPass) == 0 then
            self:DrawToolTip(pos, pose, alternative and alternative.tip)
        end
    end

    function SWEP:GetViewModelPosition(pos, ang)
        return pos, ang
    end

    -- ARC9 still uses the carrier to time switches. The scene owns the visible
    -- tool, including frames where the engine is replacing the viewmodel.
    function SWEP:PreDrawViewModel() return true end
    function SWEP:ViewModelDrawn() end
    function SWEP:PostDrawViewModel() end

    function SWEP:DrawIsolatedHands(owner, pose)
        local hands = owner:GetHands()
        local handModel = IsValid(hands) and hands:GetModel() or defaultHands
        local model = self.ToolHandsModel
        if not IsValid(model) or self.ToolHandsSource ~= handModel then
            if IsValid(model) then model:Remove() end
            self.ToolHandsSource = handModel
            model = ClientsideModel(handModel, RENDERGROUP_OPAQUE)
            if IsValid(model) then
                model:SetLOD(0)
                model:SetupBones()
                local arms = modelRig(model).arms
                if not arms[1] or (self:GetToolProfile().left and not arms[2]) then
                    model:Remove()
                    model = ClientsideModel(defaultHands, RENDERGROUP_OPAQUE)
                end
            end
            if IsValid(model) then
                self.ToolHandsModel = model
                model:SetNoDraw(true)
                model:SetLOD(0)
                model:SetRenderMode(RENDERMODE_NORMAL)
                model:SetRenderBounds(Vector(-65, -65, -65), Vector(65, 65, 65))
                model:AddCallback("BuildBonePositions", function(ent)
                    if IsValid(self) and ent.ToolPose then ent.ToolPosition = placeArms(ent, self, ent.ToolPose, true) end
                end)
            end
        end
        if IsValid(model) then
            if IsValid(hands) and model:GetModel() == handModel then
                model:SetSkin(hands:GetSkin())
                for id = 0, hands:GetNumBodyGroups() - 1 do
                    local group = hands:GetBodygroup(id)
                    if model:GetBodygroup(id) ~= group then model:SetBodygroup(id, group) end
                end
            end
            model:SetPos(pose.eye)
            model:SetAngles(pose.facing)
            model.ToolPose, model.ToolPosition = pose, nil
            model:InvalidateBoneCache()
            model:DrawModel(STUDIO_RENDER)
            return model.ToolPosition
        end
    end

    function SWEP:DrawWorldModel(flags)
        local owner = self:GetOwner()
        if IsValid(owner) then return end
        if self:GetModel() == self.WorldModel and util.IsValidModel(self.WorldModel) then
            self:DrawModel(flags or STUDIO_RENDER)
        elseif self:GetToolProfile() then
            self:DrawHeldTool(self:GetPos(), {ang = self:GetAngles(), visible = 1, state = phase.idle}, flags)
        end
    end

    function SWEP:DrawWorldModelTranslucent() end

    hook.Add("PreDrawEffects", "NewTools.View", function()
        local owner = LocalPlayer()
        local tool = firstPersonTool(owner)
        local frame = FrameNumber()
        if not tool or tool.ToolViewFrame == frame or render.GetRenderTarget() then return end
        local pose = motion(tool, owner, true, phase, smooth)
        tool.ToolViewFrame = frame
        if pose.visible < heldVisible or not IsValid(tool:GetToolRenderModel()) then return end

        local oldBlend = render.GetBlend()
        local r, g, b = render.GetColorModulation()
        render.SetBlend(1)
        render.SetColorModulation(1, 1, 1)
        local pos = tool:DrawIsolatedHands(owner, pose)
        tool:DrawHeldTool(pos or pose.pos, pose, STUDIO_RENDER)
        render.SetColorModulation(r, g, b)
        render.SetBlend(oldBlend)
    end)

    function SWEP:DrawWeaponSelection(x, y, w, h, alpha)
        draw.SimpleText(language.GetPhrase(self.PrintName), "DermaDefaultBold", x + w / 2, y + h / 2,
            Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    hook.Add("PrePlayerDraw", "NewTools.HandGrips", function(owner)
        local tool = owner:GetActiveWeapon()
        local rig = worldRigs[owner]
        if not IsValid(tool) or not tool.IsNewTool or not tool:CanOperate(owner)
            or (owner == LocalPlayer() and not owner:ShouldDrawLocalPlayer()) then
            if rig then releaseWorldRig(owner, rig) end
            return
        end
        if not rig then
            rig = {}
            rig.callback = owner:AddCallback("BuildBonePositions", function(model)
                if IsValid(rig.tool) and model:GetActiveWeapon() == rig.tool and rig.pose then
                    local pose = table.Copy(rig.pose)
                    pose.posedPosition = placeArms(model, rig.tool, pose, false)
                    rig.builtPose = pose
                end
            end)
            worldRigs[owner] = rig
        end
        local frame = FrameNumber()
        if rig.frame ~= frame or rig.tool ~= tool then
            rig.frame, rig.tool, rig.pose = frame, tool, motion(tool, owner, false, phase, smooth)
            rig.builtPose = nil
            owner:InvalidateBoneCache()
        end
        owner:SetupBones()
    end)

    hook.Add("PostPlayerDraw", "NewTools.World", function(owner, flags)
        local rig = worldRigs[owner]
        if not rig or rig.frame ~= FrameNumber() or not IsValid(rig.tool) then return end
        local pose = rig.builtPose or rig.pose
        local blend = render.GetBlend()
        local r, g, b = render.GetColorModulation()
        render.SetBlend(1)
        render.SetColorModulation(1, 1, 1)
        rig.tool:DrawHeldTool(pose.posedPosition or pose.pos, pose, flags)
        render.SetColorModulation(r, g, b)
        render.SetBlend(blend)
    end)

    hook.Add("Think", "NewTools.ReleaseHandGrips", function()
        local frame = FrameNumber()
        for owner, rig in pairs(worldRigs) do
            if not IsValid(owner) or not IsValid(rig.tool) or owner:GetActiveWeapon() ~= rig.tool
                or frame - rig.frame > 3 then releaseWorldRig(owner, rig) end
        end
    end)
end

