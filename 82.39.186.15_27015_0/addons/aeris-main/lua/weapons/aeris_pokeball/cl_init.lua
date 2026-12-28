-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_pokeball/cl_init.lua
include("shared.lua")

local vecOffset = Vector(3, 3, 0)
local angOffset = Angle(-10, -110, -90)

local tHandBones = {
    "ValveBiped.Bip01_R_Hand",
    "Bip01_R_Hand",
}

local function GetBodyPartEntities(owner)
    local tParts = {}

    local tBodyParts = Aeris.CharacterCreator and Aeris.CharacterCreator.BodyParts
    if not tBodyParts then return tParts end

    local tState = tBodyParts:GetState(owner)
    if not tState or not tState.parts then return tParts end

    for _, sType in ipairs({ "outs", "inn", "inn_vest", "btm" }) do
        local vPart = tState.parts[sType]
        if IsValid(vPart) then
            tParts[#tParts + 1] = vPart
        end
    end

    return tParts
end

local function GetHandTransform(owner)
    owner:InvalidateBoneCache()
    owner:SetupBones()

    local iAttachment = owner:LookupAttachment("anim_attachment_RH")
    if iAttachment and iAttachment > 0 then
        local tData = owner:GetAttachment(iAttachment)
        if tData then
            return tData.Pos, tData.Ang
        end
    end

    local tEntities = { owner }
    for _, vPart in ipairs(GetBodyPartEntities(owner)) do
        tEntities[#tEntities + 1] = vPart
    end

    local vecOrigin = owner:GetPos()

    for _, vEntity in ipairs(tEntities) do
        vEntity:InvalidateBoneCache()
        vEntity:SetupBones()

        for _, sBone in ipairs(tHandBones) do
            local iBone = vEntity:LookupBone(sBone)
            if not iBone then continue end

            local mMatrix = vEntity:GetBoneMatrix(iBone)
            if not mMatrix then continue end

            local vecPos = mMatrix:GetTranslation()
            if vecPos:DistToSqr(vecOrigin) < 256 then continue end

            return vecPos, mMatrix:GetAngles()
        end
    end
end

local function ApplyHandOffset(vecPos, angRot)
    vecPos = vecPos
        + angRot:Forward() * vecOffset.x
        + angRot:Right() * vecOffset.y
        + angRot:Up() * vecOffset.z

    angRot:RotateAroundAxis(angRot:Up(), angOffset.y)
    angRot:RotateAroundAxis(angRot:Right(), angOffset.p)
    angRot:RotateAroundAxis(angRot:Forward(), angOffset.r)

    return vecPos, angRot
end

function SWEP:GetPokeballModel()
    local sModel = self:GetPokeballModelPath()

    if IsValid(self.ePokeballModel) and self.ePokeballModel:GetModel() ~= sModel then
        self.ePokeballModel:Remove()
        self.ePokeballModel = nil
    end

    if IsValid(self.ePokeballModel) then return self.ePokeballModel end

    self.ePokeballModel = ClientsideModel(sModel, RENDERGROUP_OPAQUE)
    if IsValid(self.ePokeballModel) then
        self.ePokeballModel:SetNoDraw(true)
    end

    return self.ePokeballModel
end

function SWEP:OnRemove()
    if IsValid(self.ePokeballModel) then
        self.ePokeballModel:Remove()
    end
end

function SWEP:DrawWorldModel()
    local owner = self:GetOwner()

    if not IsValid(owner) or owner:GetNoDraw() then return end
    if self:GetChargingThrow() or IsValid(self:GetThrownBall()) then return end

    local vecPos, angRot = GetHandTransform(owner)
    if not vecPos then return end

    vecPos, angRot = ApplyHandOffset(vecPos, angRot)

    local eModel = self:GetPokeballModel()
    if not IsValid(eModel) then return end

    eModel:SetPos(vecPos)
    eModel:SetAngles(angRot)
    eModel:DrawModel()
end

function SWEP:DrawWorldModelTranslucent()
    self:DrawWorldModel()
end

local function GetThrowStartPreview(pOwner)
    local vecPos, angRot = GetHandTransform(pOwner)
    if not vecPos then
        return pOwner:GetShootPos() + pOwner:GetAimVector() * 12 + pOwner:GetRight() * 6 - Vector(0, 0, 4)
    end

    return ApplyHandOffset(vecPos, angRot)
end

local function FindAimedPokemon(pLocal, vecEnd, eHit)
    if IsValid(eHit) and eHit:IsPlayer() then
        return eHit:GetCharacterType() == "pokemon" and eHit or nil
    end

    local flRadius = Aeris.PokemonCatch.Config.CaptureHitRadius

    for _, pPlayer in player.Iterator() do
        if pPlayer == pLocal or pPlayer:IsDormant() or not pPlayer:Alive() then continue end
        if pPlayer:GetCharacterType() ~= "pokemon" then continue end
        if pPlayer:NearestPoint(vecEnd):DistToSqr(vecEnd) <= flRadius * flRadius then return pPlayer end
    end
end

local function GetArcHeightPreview(vecStart, vecEnd)
    local tCfg = Aeris.PokemonCatch and Aeris.PokemonCatch.Config or {}
    local flDist = vecStart:Distance(vecEnd)

    return math.Clamp(
        flDist * (tCfg.ArcHeightScale or 0.34),
        tCfg.ArcHeightMin or 55,
        tCfg.ArcHeightMax or 190
    )
end

local function CalcArcPosition(vecStart, vecEnd, flHeight, flT)
    local vecPos = LerpVector(flT, vecStart, vecEnd)
    vecPos.z = vecPos.z + (4 * flT * (1 - flT) * flHeight)

    return vecPos
end

hook.Add("PostDrawTranslucentRenderables", "Aeris:Pokeball:Trajectory", function()
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) or not pLocal:Alive() then return end

    local eWeapon = pLocal:GetActiveWeapon()
    if not IsValid(eWeapon) or eWeapon:GetClass() ~= "aeris_pokeball" then return end
    eWeapon.pAimedPokemon = nil
    if eWeapon:GetChargingThrow() or IsValid(eWeapon:GetThrownBall()) then return end

    local vecStart = GetThrowStartPreview(pLocal)
    local vecEnd, eHit = eWeapon:GetThrowTarget(vecStart)
    eWeapon.pAimedPokemon = FindAimedPokemon(pLocal, vecEnd, eHit)
    local flHeight = GetArcHeightPreview(vecStart, vecEnd)

    local iSegments = 36
    local flPulse = 120 + math.sin(CurTime() * 3) * 25
    local bCanCatch = eWeapon.pAimedPokemon and eWeapon:GetBlockReason() == ""
    local cBeam = bCanCatch and Color(90, 230, 130, flPulse) or Color(255, 70, 70, flPulse)
    local cEnd = Color(255, 255, 255, flPulse)

    render.SetColorMaterial()

    for i = 0, iSegments - 1 do
        local flT1 = i / iSegments
        local flT2 = (i + 1) / iSegments
        local vecPos1 = CalcArcPosition(vecStart, vecEnd, flHeight, flT1)
        local vecPos2 = CalcArcPosition(vecStart, vecEnd, flHeight, flT2)
        local cColor = Color(
            Lerp(flT2, cBeam.r, cEnd.r),
            Lerp(flT2, cBeam.g, cEnd.g),
            Lerp(flT2, cBeam.b, cEnd.b),
            flPulse
        )

        render.DrawBeam(vecPos1, vecPos2, 4, 0, 1, cColor)
    end

    render.DrawWireframeSphere(vecEnd, 8, 12, 12, Color(255, 255, 255, flPulse), true)
end)

