-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/ark_karatachi_monture/cl_init.lua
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

local MOUNT_Z    = -30
local RIDER_UP   = 42
local RIDER_FWD  = -6
local SEAT_CLAMP = 25

-- Scratchs mutes en place : rien ne s'alloue dans le chemin de rendu.
local sSeatAng   = Angle()
local sSeatPos   = Vector()
local sBodyAng   = Angle()
local sRenderOrg = Vector()
local sMountOff  = Vector(0, 0, MOUNT_Z)

function ENT:Initialize()
    self.FP = nil
    self.SmoothAng = nil
    self.KaraRORide = false
end

function ENT:Draw()
    local ply = self:GetRider()
    if not IsValid(ply) then ply = self:GetOwner() end

    local mounted = IsValid(ply) and ply:GetNWBool("Ark_KaraOnBasilic", false)
    local pred    = mounted and ply == LocalPlayer()

    if not mounted then
        self:SetRenderAngles(nil)
        self.SmoothAng = nil
        if self.KaraRORide then
            self:SetRenderOrigin(nil)
            self.KaraRORide = false
        end
        self:DrawModel()
        self:CleanupRider()
        return
    end

    -- Un seul angle lisse, partage par le basilic ET le cavalier : calculer la
    -- position du siege sur un EyeAngles brut de joueur distant le fait vibrer.
    local eye = ply:EyeAngles()
    local sm  = self.SmoothAng
    if not sm then
        sm = Angle(0, eye.y, 0)
        self.SmoothAng = sm
    else
        local t = math.min(FrameTime() * (pred and 40 or 12), 1)
        sm.y = sm.y + math.AngleDifference(eye.y, sm.y) * t
        sm.p = 0
        sm.r = 0
    end
    self:SetRenderAngles(sm)

    if pred then
        local p = ply:GetPos()
        sRenderOrg.x, sRenderOrg.y, sRenderOrg.z = p.x, p.y, p.z + MOUNT_Z
        self:SetRenderOrigin(sRenderOrg)
        self.KaraRORide = true
    elseif self.KaraRORide then
        self:SetRenderOrigin(nil)
        self.KaraRORide = false
    end

    self:DrawModel()
    self:DrawRider(ply, pred, sm)
end

function ENT:DrawRider(owner, pred, ang)
    if not ARK_CreateFakePlayer or not ARK_IsFakePlayerValid then return end

    -- Peremption : le corps ET la tete. Sans le test de tete, une monte prise
    -- avant que le cache d'apparence soit rempli reste sans visage tout du long.
    local cached   = _G.ArkPlayerModels and _G.ArkPlayerModels[owner:EntIndex()]
    local wantHead = cached and cached.head or nil

    if not ARK_IsFakePlayerValid(self.FP)
        or self.FP.modelName ~= owner:GetModel()
        or self.FP.headName ~= wantHead then

        ARK_RemoveFakePlayer(self.FP)
        self.FP = ARK_CreateFakePlayer(owner)
        if not self.FP then return end
        self.FP.headName = wantHead
    end

    local anchor = pred and (owner:GetPos() + sMountOff) or self:GetPos()

    sSeatAng.p = math.Clamp(ang.p, -SEAT_CLAMP, SEAT_CLAMP)
    sSeatAng.y = ang.y
    sSeatAng.r = 0

    local f, u = sSeatAng:Forward(), sSeatAng:Up()
    sSeatPos.x = anchor.x + f.x * RIDER_FWD + u.x * RIDER_UP
    sSeatPos.y = anchor.y + f.y * RIDER_FWD + u.y * RIDER_UP
    sSeatPos.z = anchor.z + f.z * RIDER_FWD + u.z * RIDER_UP

    sBodyAng.p = 0
    sBodyAng.y = math.NormalizeAngle(ang.y)
    sBodyAng.r = 0

    ARK_DrawFakePlayer(self.FP, sSeatPos, sBodyAng, "auto_sit")
end

function ENT:CleanupRider()
    if self.FP then
        ARK_RemoveFakePlayer(self.FP)
        self.FP = nil
    end
    self.SmoothAng = nil
end

function ENT:OnRemove()
    if self.KaraRORide then
        self:SetRenderOrigin(nil)
        self.KaraRORide = false
    end
    self:CleanupRider()
end

-- Jauge de PV du basilic : sans elle on ne sait pas quand le bouclier lache.
hook.Add("HUDPaint", "ARK_Karatachi_Monture_HUD", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:GetNWBool("Ark_KaraOnBasilic", false) then return end

    local ent = lp:GetNWEntity("Ark_KaraBasilic")
    if not IsValid(ent) or not ent.GetBasilicHP then return end

    local hp, max = ent:GetBasilicHP(), ent:GetBasilicMaxHP()
    if max <= 0 then return end

    local w, h = 260, 14
    local x, y = ScrW() * 0.5 - w * 0.5, ScrH() - 150

    surface.SetDrawColor(12, 16, 20, 210)
    surface.DrawRect(x - 2, y - 2, w + 4, h + 4)
    surface.SetDrawColor(120, 190, 220, 235)
    surface.DrawRect(x, y, w * math.Clamp(hp / max, 0, 1), h)
    draw.SimpleText("BASILIC  " .. hp .. " / " .. max, "ArkUI_Tiny",
        x + w * 0.5, y - 4, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end)

