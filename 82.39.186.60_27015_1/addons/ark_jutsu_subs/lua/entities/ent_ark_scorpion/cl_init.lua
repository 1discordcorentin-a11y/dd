-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_scorpion/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

include("shared.lua")

local SCORPION_BONES = {
    head = "c_head",
    tail = "rig_c_tail9",
    back = "c_back3",
}

local RUN_THRESHOLD = 50

function ENT:Initialize()
    self.angLerp = nil
    self.FP = nil
    self.FPGrabbed = nil
    self.LastGrabbed = nil
end

function ENT:Draw()
    local owner = self:GetOwner()
    if not IsValid(owner) then
        self:DrawModel()
        return
    end

    local isMounted = owner:GetNWBool("Ark_IsScorpionMount", false)

    self:DrawModel()
    self:SetupBones()

    if isMounted then
        self:DrawRider(owner)
    else
        self:CleanupRider()
    end

    local grabbed = self:GetGrabbedTarget()
    if IsValid(grabbed) then
        self:DrawGrabbedTarget(grabbed)
    else
        self:CleanupGrabbed()
    end
end

function ENT:DrawRider(owner)

    if not ARK_IsFakePlayerValid(self.FP) or self.FP.modelName ~= owner:GetModel() then
        ARK_RemoveFakePlayer(self.FP)
        self.FP = ARK_CreateFakePlayer(owner)
    end

    if not ARK_IsFakePlayerValid(self.FP) then return end

    local boneId = self:LookupBone(SCORPION_BONES.head) or self:LookupBone(SCORPION_BONES.back)
    if not boneId then return end

    local boneMatrix = self:GetBoneMatrix(boneId)
    if not boneMatrix then return end

    local velocity = owner:GetVelocity()
    local speed = velocity:Length()
    local targetAngle = (speed > RUN_THRESHOLD) and velocity:Angle() or owner:EyeAngles()
    targetAngle.p = 0

    self.angLerp = LerpAngle(FrameTime() * 10, self.angLerp or targetAngle, targetAngle)

    local scale = self:GetScorpionScale()
    if scale <= 0 then scale = 2.5 end

    local bonePos = boneMatrix:GetTranslation()
    local seatPos = bonePos + Vector(0, 0, 15 * (scale / 2.5)) - self.angLerp:Forward() * (10 * (scale / 2.5))

    ARK_DrawFakePlayer(self.FP, seatPos, self.angLerp, "auto_sit")
end

function ENT:DrawGrabbedTarget(grabbed)
    grabbed:SetNoDraw(true)
    self.LastGrabbed = grabbed

    if not ARK_IsFakePlayerValid(self.FPGrabbed) or self.FPGrabbed.modelName ~= grabbed:GetModel() then
        ARK_RemoveFakePlayer(self.FPGrabbed)
        if grabbed:IsPlayer() then
            self.FPGrabbed = ARK_CreateFakePlayer(grabbed)
        end
    end

    if not ARK_IsFakePlayerValid(self.FPGrabbed) then return end

    local tailBone = self:LookupBone(SCORPION_BONES.tail)
    if not tailBone then return end

    local tailMatrix = self:GetBoneMatrix(tailBone)
    if not tailMatrix then return end

    local scale = self:GetScorpionScale()
    if scale <= 0 then scale = 2.5 end

    local tailPos = tailMatrix:GetTranslation()
    local pos = tailPos - Vector(0, 0, 20 * (scale / 2.5))
    local ang = self:GetAngles() + Angle(220, 180, 0)

    ARK_DrawFakePlayer(self.FPGrabbed, pos, ang, "kb_mha3_co028_forwardfall.021")
end

function ENT:CleanupRider()
    if self.FP then
        ARK_RemoveFakePlayer(self.FP)
        self.FP = nil
    end
end

function ENT:CleanupGrabbed()
    if self.FPGrabbed then
        ARK_RemoveFakePlayer(self.FPGrabbed)
        self.FPGrabbed = nil
    end

    if self.LastGrabbed and IsValid(self.LastGrabbed) then
        self.LastGrabbed:SetNoDraw(false)
        self.LastGrabbed = nil
    end
end

function ENT:OnRemove()
    self:CleanupRider()
    self:CleanupGrabbed()
end

-- ── Jauge des PV, pour le maitre seulement ──────────────────────
-- Sans elle on ne sait pas quand le scorpion va tomber et rendre les coups au
-- cavalier (meme lecon que le basilic du Karatachi). L'entite se signale a son
-- maitre depuis son Think : HUDPaint ne parcourt aucune entite, et le texte
-- n'est refait que quand la valeur change.
local monScorpion = NULL
local txtPV, txtPVVal, txtPVMax = "", -1, -1

function ENT:Think()
    if monScorpion ~= self and self:GetOwner() == LocalPlayer() then
        monScorpion = self
    end
end

hook.Add("HUDPaint", "Ark_Scorpion_PV", function()
    if not IsValid(monScorpion) then return end
    local UI = ARK_UI
    if not UI then return end

    local pv, max = monScorpion:GetInvocPV(), monScorpion:GetInvocPVMax()
    if max <= 0 then return end

    if pv ~= txtPVVal or max ~= txtPVMax then
        txtPVVal, txtPVMax = pv, max
        txtPV = "SCORPION  " .. pv .. " / " .. max
    end

    local w, h = UI.S(260), UI.S(12)
    local x, y = math.floor(ScrW() * 0.5 - w * 0.5), ScrH() - UI.S(206)
    UI.Draw(UI.S(4), x - 2, y - 2, w + 4, h + 4, UI.C(UI.SURFACE, 215))
    local fw = math.floor(w * math.Clamp(pv / max, 0, 1))
    if fw > 0 then UI.Draw(UI.S(4), x, y, fw, h, UI.DANGER) end
    draw.SimpleText(txtPV, "ArkUI_Tiny", x + w * 0.5, y - UI.S(3), UI.TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end)

