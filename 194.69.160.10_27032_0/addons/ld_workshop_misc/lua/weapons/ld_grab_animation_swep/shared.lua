-- oink.industries
-- lua source: addons/ld_workshop_misc/lua/weapons/ld_grab_animation_swep/shared.lua
if SERVER then AddCSLuaFile() end

SWEP.Base = "animation_swep_base"
SWEP.PrintName = "Saisir"
SWEP.Category = "Animations"
SWEP.Purpose = "Tendre le bras droit pour attraper quelque chose"
SWEP.Instructions = "Clic pour tendre ou baisser le bras. La pose reste active en mouvement."
SWEP.Spawnable = true
SWEP.KeepAnimationOnMove = true
SWEP.GrabPose = true

local poseClasses = {
    ld_grab_animation_swep = true,
    ld_stop_animation_swep = true
}

if SERVER then
    -- Toggle the pose for this weapon's player owner; returns nothing.
    function SWEP:PrimaryAttack()
        local owner = self:GetOwner()
        if not IsValid(owner) or not owner:IsPlayer() then return end
        self:SetNextPrimaryFire(CurTime() + 0.3)
        self:SetNextSecondaryFire(CurTime() + 0.3)

        if owner:GetNWBool("animationStatus") then
            AnimationSWEP:Toggle(owner, false)
        elseif owner:Alive() and not owner:InVehicle() then
            AnimationSWEP:Toggle(owner, true, self:GetClass(), 0)
        end
    end

    -- Secondary fire has the same toggle behavior; returns nothing.
    function SWEP:SecondaryAttack()
        self:PrimaryAttack()
    end

    -- Stop the pose on death or entering a vehicle (Player owner); returns nothing.
    local function stopPose(owner)
        if poseClasses[owner:GetNWString("animationClass")] then
            AnimationSWEP:Toggle(owner, false)
        end
    end
    hook.Add("PlayerDeath", "LD.GrabAnimation.Death", stopPose)
    hook.Add("PlayerEnteredVehicle", "LD.GrabAnimation.Vehicle", stopPose)
    return
end

-- Return arm/finger offsets; grabbing (boolean) selects spread, curled fingers.
local function getGesture(grabbing)
    local pose = {
        ["ValveBiped.Bip01_R_UpperArm"] = Angle(25, -87, 0),
        ["ValveBiped.Bip01_R_Forearm"] = Angle(0, -8, 0),
        ["ValveBiped.Bip01_R_Hand"] = Angle(0, 0, 0),
        ["ValveBiped.Bip01_R_Finger0"] = Angle(10, 5, -20),
        ["ValveBiped.Bip01_R_Finger01"] = Angle(0, -5, 0),
        ["ValveBiped.Bip01_R_Finger02"] = Angle(0, 0, 0)
    }
    for finger = 1, 4 do
        local bone = "ValveBiped.Bip01_R_Finger" .. finger
        pose[bone] = Angle((finger - 2.5) * 3, 0, 0)
        pose[bone .. "1"] = Angle(0, 0, 0)
        pose[bone .. "2"] = Angle(0, 0, 0)
    end
    if grabbing then
        pose["ValveBiped.Bip01_R_Finger0"] = Angle(0, 0, 0)
        pose["ValveBiped.Bip01_R_Finger01"] = Angle(0, 0, 0)
        pose["ValveBiped.Bip01_R_Finger02"] = Angle(0, 0, 0)
        local spread = {18, 6, -8, -20}
        for finger = 1, 4 do
            local bone = "ValveBiped.Bip01_R_Finger" .. finger
            pose[bone] = Angle(spread[finger], 0, 0)
            pose[bone .. "1"] = Angle(0, -8, 0)
            pose[bone .. "2"] = Angle(0, -5, 0)
        end
    end
    return pose
end

-- Supply the base animation system with the pose table; returns table<string, Angle>.
function SWEP:GetGesture()
    return getGesture(self.GrabPose)
end

-- Return a wrist pivot transform and hand bone ID for an upright, outward palm.
-- reference: client model; grabbing: boolean. Returns VMatrix|nil, number|nil.
local function getHandTransform(reference, grabbing)
    local names = {
        "ValveBiped.Bip01_R_Hand",
        "ValveBiped.Bip01_R_Finger2",
        "ValveBiped.Bip01_R_Finger21",
        "ValveBiped.Bip01_R_Finger1",
        "ValveBiped.Bip01_R_Finger4"
    }
    local bones, matrices = {}, {}
    for index, name in ipairs(names) do
        local bone = reference:LookupBone(name)
        if not bone then return end
        local matrix = reference:GetBoneMatrix(bone)
        if not matrix then return end
        bones[index], matrices[index] = bone, matrix
    end

    local fingers = matrices[3]:GetTranslation() - matrices[2]:GetTranslation()
    local across = matrices[4]:GetTranslation() - matrices[5]:GetTranslation()
    local palm = across:Cross(fingers)
    if fingers:LengthSqr() < 0.0001 or palm:LengthSqr() < 0.0001 then return end
    fingers:Normalize()
    palm:Normalize()

    local source, target = Matrix(), Matrix()
    local pivot = matrices[1]:GetTranslation()
    source:SetTranslation(pivot)
    source:SetAngles(fingers:AngleEx(palm))
    target:SetTranslation(pivot)
    local fingerDirection = reference:GetUp()
    local palmDirection = reference:GetForward()
    if grabbing then
        fingerDirection = reference:GetUp() + reference:GetForward() * 0.2
        palmDirection = reference:GetForward() - reference:GetUp() * 0.2
    end
    target:SetAngles(fingerDirection:AngleEx(palmDirection))
    return target * source:GetInverse(), bones[1]
end

-- Align the thumb's measured axis forward after orienting the hand.
-- reference: client model; handTransform: VMatrix. Returns VMatrix|nil, number|nil.
local function getThumbTransform(reference, handTransform)
    local thumb = reference:LookupBone("ValveBiped.Bip01_R_Finger0")
    local joint = reference:LookupBone("ValveBiped.Bip01_R_Finger01")
    if not thumb or not joint or not handTransform then return end
    local baseMatrix = reference:GetBoneMatrix(thumb)
    local jointMatrix = reference:GetBoneMatrix(joint)
    if not baseMatrix or not jointMatrix then return end
    baseMatrix = handTransform * baseMatrix
    jointMatrix = handTransform * jointMatrix
    local pivot = baseMatrix:GetTranslation()
    local direction = jointMatrix:GetTranslation() - pivot
    if direction:LengthSqr() < 0.0001 then return end
    local source, target = Matrix(), Matrix()
    source:SetTranslation(pivot)
    source:SetAngles(direction:Angle())
    target:SetTranslation(pivot)
    target:SetAngles((reference:GetForward() + reference:GetUp() * 0.4):Angle())
    return target * source:GetInverse(), thumb
end

-- Freeze arm matrices relative to the chest on a Player; returns nothing.
local function buildArm(owner)
    local state = owner.ldGrabArm
    if not state or not state.buildingForDraw then return end
    state.buildingForDraw = nil

    local chest = owner:LookupBone("ValveBiped.Bip01_Spine2")
    local arm = owner:LookupBone("ValveBiped.Bip01_R_UpperArm")
    if not chest or not arm then return end
    local anchor = owner:GetBoneMatrix(chest)
    if not anchor then return end

    if not state.pose then
        -- Sample the model's idle arm rather than its current walking cycle.
        local reference = state.reference
        if not IsValid(reference) then return end
        reference:SetPos(owner:GetPos())
        reference:SetAngles(owner:GetAngles())
        reference:SetupBones()
        local referenceChest = reference:GetBoneMatrix(chest)
        if not referenceChest then return end
        local inverse = referenceChest:GetInverse()
        local handTransform, hand = getHandTransform(reference, state.class == "ld_grab_animation_swep")
        -- Measure orientation from the unchanged open hand before curling fingers.
        if state.class == "ld_grab_animation_swep" then
            for boneName, angle in pairs(getGesture(true)) do
                local bone = reference:LookupBone(boneName)
                if bone then reference:ManipulateBoneAngles(bone, angle) end
            end
            reference:SetupBones()
        end
        local thumbTransform, thumb
        if state.class == "ld_grab_animation_swep" then
            thumbTransform, thumb = getThumbTransform(reference, handTransform)
        end
        state.pose = {}
        for bone = 0, owner:GetBoneCount() - 1 do
            local parent = bone
            while parent and parent >= 0 and parent ~= arm do
                parent = owner:GetBoneParent(parent)
            end
            if parent == arm and owner:GetBoneName(bone) ~= "__INVALIDBONE__"
                and owner:BoneHasFlag(bone, BONE_USED_BY_ANYTHING) then
                local matrix = reference:GetBoneMatrix(bone)
                if matrix then
                    local ancestor = bone
                    while ancestor and ancestor >= 0 and ancestor ~= hand do
                        ancestor = owner:GetBoneParent(ancestor)
                    end
                    if handTransform and ancestor == hand then
                        matrix = handTransform * matrix
                    end
                    if thumbTransform then
                        ancestor = bone
                        while ancestor and ancestor >= 0 and ancestor ~= thumb do
                            ancestor = owner:GetBoneParent(ancestor)
                        end
                        if ancestor == thumb then matrix = thumbTransform * matrix end
                    end
                    state.pose[bone] = inverse * matrix
                end
            end
        end
        reference:Remove()
        state.reference = nil
    end

    for bone, relative in pairs(state.pose) do
        owner:SetBoneMatrix(bone, anchor * relative)
    end
end

-- Apply the pose to a Player during an explicit render bone setup; returns nothing.
hook.Add("PrePlayerDraw", "LD.GrabAnimation.StaticArm", function(owner)
    local state = owner.ldGrabArm
    if not state or state.version ~= 12 or state.model ~= owner:GetModel()
        or not owner:Alive() or not owner:GetNWBool("animationStatus")
        or owner:GetNWString("animationClass") ~= state.class then return end

    -- A trace can build only hitbox bones. Rebuild before drawing to include the hand and fingers.
    owner:InvalidateBoneCache()
    state.buildingForDraw = true
    owner:SetupBones()
    state.buildingForDraw = nil
end)

-- Attach/remove the arm callback for visible players; returns nothing.
hook.Add("Think", "LD.GrabAnimation.StaticArm", function()
    for _, owner in player.Iterator() do
        local class = owner:GetNWString("animationClass")
        local active = poseClasses[class] and owner:Alive() and owner:GetNWBool("animationStatus")
        local state = owner.ldGrabArm
        if state and (not active or state.class ~= class or state.model ~= owner:GetModel() or state.version ~= 12) then
            owner:RemoveCallback("BuildBonePositions", state.callback)
            if IsValid(state.reference) then state.reference:Remove() end
            owner.ldGrabArm = nil
            state = nil
        end
        if active and not state then
            local reference = ClientsideModel(owner:GetModel(), RENDERGROUP_OTHER)
            if IsValid(reference) then
                reference:SetNoDraw(true)
                local sequence = reference:SelectWeightedSequence(ACT_HL2MP_IDLE)
                reference:ResetSequence(sequence >= 0 and sequence or 0)
                reference:SetCycle(0)
                reference:SetPlaybackRate(0)
                for boneName, angle in pairs(getGesture()) do
                    local bone = reference:LookupBone(boneName)
                    if bone then reference:ManipulateBoneAngles(bone, angle) end
                end
                owner.ldGrabArm = {
                    version = 12,
                    class = class,
                    model = owner:GetModel(),
                    reference = reference,
                    callback = owner:AddCallback("BuildBonePositions", buildArm)
                }
            end
        end
    end
end)

-- Release an unused client reference when its player entity is removed.
hook.Add("EntityRemoved", "LD.GrabAnimation.Cleanup", function(entity)
    local state = entity.ldGrabArm
    if state and IsValid(state.reference) then state.reference:Remove() end
end)

