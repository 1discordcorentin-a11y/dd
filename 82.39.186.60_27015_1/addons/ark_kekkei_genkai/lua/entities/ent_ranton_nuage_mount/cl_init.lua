-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_ranton_nuage_mount/cl_init.lua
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

ENT.SmoothAng = ENT.SmoothAng or Angle(0, 0, 0)

local RIDER_UP = 54
local RIDER_ALONG_FWD = 0

function ENT:Initialize()
    self.FP = nil
    self.riderAngLerp = nil
    self.RantonNuageRO = false
    self:SetRenderMode(RENDERMODE_TRANSCOLOR)
    self:SetColor(Color(255, 255, 255, 0))
end

function ENT:GetFollowZ()
    return self:GetNWFloat("RMountFollowZ", -20)
end

function ENT:Draw()
    local ply = self:GetNWEntity("RantonNuageDriver")
    if not IsValid(ply) then ply = self:GetOwner() end

    local isMounted = IsValid(ply) and ply:GetNWBool("Ark_RantonNuage_Mounted", false) and ply:GetNWEntity("MountEnt") == self
    local predMount = isMounted and ply == LocalPlayer()

    local surfAng = Angle(0, 0, 0)
    if isMounted then
        local eye = ply:EyeAngles()
        surfAng = Angle(0, eye.y, 0)
        self:SetRenderAngles(surfAng)
    else
        self:SetRenderAngles(nil)
        self.SmoothAng = nil
    end

    local fz = self:GetFollowZ()
    if predMount then
        local want = ply:GetPos() + Vector(0, 0, fz)
        self:SetRenderOrigin(want)
        self.RantonNuageRO = true
    elseif self.RantonNuageRO then
        self:SetRenderOrigin(nil)
        self.RantonNuageRO = false
    end

    self:DrawModel()

    if isMounted then
        self:DrawRider(ply, predMount, surfAng, fz)
    else
        self:CleanupRider()
    end
end

function ENT:DrawRider(owner, predMount, surfAng, followZ)
    if not owner:GetNoDraw() then
        self:CleanupRider()
        return
    end
    if not ARK_CreateFakePlayer or not ARK_DrawFakePlayer or not ARK_IsFakePlayerValid or not ARK_RemoveFakePlayer then return end

    if not ARK_IsFakePlayerValid(self.FP) or self.FP.modelName ~= owner:GetModel() then
        ARK_RemoveFakePlayer(self.FP)
        self.FP = ARK_CreateFakePlayer(owner)
    end

    if not ARK_IsFakePlayerValid(self.FP) then return end

    local anchor = predMount and (owner:GetPos() + Vector(0, 0, followZ)) or self:GetPos()
    local seatPos = anchor + surfAng:Forward() * RIDER_ALONG_FWD + surfAng:Up() * RIDER_UP

    local targetAngle = Angle(
        math.Clamp(-owner:EyeAngles().p * 0.35, -28, 28),
        math.NormalizeAngle(surfAng.y),
        0
    )

    -- Alpha borne a 1 : FrameTime() * 20 vaut deja 1,0 a 20 images/s, et le
    -- DEPASSE en dessous. Le lissage franchit alors sa cible puis revient :
    -- ca oscille au lieu de glisser, precisement quand le jeu rame.
    self.riderAngLerp = LerpAngle(math.min(FrameTime() * 20, 1), self.riderAngLerp or targetAngle, targetAngle)

    ARK_DrawFakePlayer(self.FP, seatPos, self.riderAngLerp, "auto_sit")
end

function ENT:CleanupRider()
    if self.FP and ARK_RemoveFakePlayer then
        ARK_RemoveFakePlayer(self.FP)
        self.FP = nil
    end
    self.riderAngLerp = nil
end

function ENT:OnRemove()
    if self.RantonNuageRO then
        self:SetRenderOrigin(nil)
        self.RantonNuageRO = false
    end
    self:CleanupRider()
end

