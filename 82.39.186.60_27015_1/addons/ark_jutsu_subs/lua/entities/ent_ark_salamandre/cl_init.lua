-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_salamandre/cl_init.lua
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

local RUN_THRESHOLD = 50

function ENT:Initialize()
    self.angLerp = nil
    self.FP = nil
end

function ENT:Draw()
    local owner = self:GetOwner()
    if not IsValid(owner) then
        self:DrawModel()
        return
    end

    local isMounted = owner:GetNWBool("Ark_IsSalamandreMount", false)

    self:DrawModel()
    self:SetupBones()

    if isMounted then
        self:DrawRider(owner)
    else
        self:CleanupRider()
    end
end

function ENT:DrawRider(owner)

    if not ARK_IsFakePlayerValid(self.FP) or self.FP.modelName ~= owner:GetModel() then
        ARK_RemoveFakePlayer(self.FP)
        self.FP = ARK_CreateFakePlayer(owner)
    end

    if not ARK_IsFakePlayerValid(self.FP) then return end

    local velocity = owner:GetVelocity()
    local speed = velocity:Length()
    local targetAngle = (speed > RUN_THRESHOLD) and velocity:Angle() or owner:EyeAngles()
    targetAngle.p = 0

    self.angLerp = LerpAngle(FrameTime() * 10, self.angLerp or targetAngle, targetAngle)

    local scale = self:GetSalamandreScale()
    if scale <= 0 then scale = 1 end
    local seatPos = self:GetPos() + Vector(0, 0, 40 * scale + 15) - self.angLerp:Forward() * (10 * scale)

    ARK_DrawFakePlayer(self.FP, seatPos, self.angLerp, "auto_sit")
end

function ENT:CleanupRider()
    if self.FP then
        ARK_RemoveFakePlayer(self.FP)
        self.FP = nil
    end
end

function ENT:OnRemove()
    self:CleanupRider()
end

-- ── Jauge des PV, pour le maitre seulement ──────────────────────
-- Sans elle on ne sait pas quand la salamandre va tomber et rendre les coups au
-- cavalier (meme lecon que le basilic du Karatachi). L'entite se signale a son
-- maitre depuis son Think : HUDPaint ne parcourt aucune entite, et le texte
-- n'est refait que quand la valeur change.
local maSalamandre = NULL
local txtPV, txtPVVal, txtPVMax = "", -1, -1

function ENT:Think()
    if maSalamandre ~= self and self:GetOwner() == LocalPlayer() then
        maSalamandre = self
    end
end

hook.Add("HUDPaint", "Ark_Salamandre_PV", function()
    if not IsValid(maSalamandre) then return end
    local UI = ARK_UI
    if not UI then return end

    local pv, max = maSalamandre:GetInvocPV(), maSalamandre:GetInvocPVMax()
    if max <= 0 then return end

    if pv ~= txtPVVal or max ~= txtPVMax then
        txtPVVal, txtPVMax = pv, max
        txtPV = "SALAMANDRE  " .. pv .. " / " .. max
    end

    local w, h = UI.S(260), UI.S(12)
    local x, y = math.floor(ScrW() * 0.5 - w * 0.5), ScrH() - UI.S(178)
    UI.Draw(UI.S(4), x - 2, y - 2, w + 4, h + 4, UI.C(UI.SURFACE, 215))
    local fw = math.floor(w * math.Clamp(pv / max, 0, 1))
    if fw > 0 then UI.Draw(UI.S(4), x, y, fw, h, UI.DANGER) end
    draw.SimpleText(txtPV, "ArkUI_Tiny", x + w * 0.5, y - UI.S(3), UI.TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end)

