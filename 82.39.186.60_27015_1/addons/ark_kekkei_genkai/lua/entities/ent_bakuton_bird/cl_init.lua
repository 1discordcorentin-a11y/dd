-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_bakuton_bird/cl_init.lua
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

local MOUNT_Z = -45

local RIDER_UP_FROM_ANCHOR = 58
local RIDER_ALONG_FORWARD = -10
local SEAT_PITCH_CLAMP = 40   -- tangage max pris en compte pour PLACER le siege

-- Scratchs mutes en place : rien ne s'alloue dans le chemin de rendu.
local sSeatAng  = Angle()
local sSeatPos  = Vector()
local sBodyAng  = Angle()
local sMountOff = Vector(0, 0, MOUNT_Z)
-- Scratch SEPARE pour l'origine de rendu : SetRenderOrigin garde la valeur
-- d'une frame a l'autre et sert a plusieurs passes. La partager avec le siege
-- du cavalier ferait suivre l'oiseau la position du cavalier.
local sRenderOrg = Vector()

function ENT:Initialize()
    self.FP = nil
    self.SmoothAng = nil
    self.BakutonRORide = false
end

function ENT:Draw()
    local ply = self:GetNWEntity("BirdDriver")
    if not IsValid(ply) then ply = self:GetOwner() end

    local isMounted = IsValid(ply) and ply:GetNWBool("Ark_Bakuton_OnBird", false) and ply:GetNWEntity("MountEnt") == self
    local predMount = isMounted and ply == LocalPlayer()

    if not isMounted then
        self:SetRenderAngles(nil)
        self.SmoothAng = nil
        if self.BakutonRORide then
            self:SetRenderOrigin(nil)
            self.BakutonRORide = false
        end
        self:DrawModel()
        self:CleanupRider()
        return
    end

    -- UN SEUL angle lisse, partage par l'oiseau ET le cavalier.
    -- Pour un joueur distant, EyeAngles arrive quantifie et au rythme des
    -- snapshots. Avant, seul l'angle du CORPS du cavalier etait lisse : sa
    -- POSITION, elle, etait recalculee depuis l'angle brut a chaque frame et
    -- sautait donc a chaque snapshot — le cavalier vibrait sur sa selle.
    local eye = ply:EyeAngles()
    local sm = self.SmoothAng
    if not sm then
        sm = Angle(-eye.p, eye.y + 180, 0)
        self.SmoothAng = sm
    else
        -- Le pilote local voit sa propre visee sans latence : on lisse a peine
        -- chez lui, franchement chez les autres.
        local t = math.min(FrameTime() * (predMount and 40 or 12), 1)
        sm.p = sm.p + math.AngleDifference(-eye.p,      sm.p) * t
        sm.y = sm.y + math.AngleDifference(eye.y + 180, sm.y) * t
        sm.r = sm.r + math.AngleDifference(0,           sm.r) * t
    end
    self:SetRenderAngles(sm)

    if predMount then
        local p = ply:GetPos()
        sRenderOrg.x, sRenderOrg.y, sRenderOrg.z = p.x, p.y, p.z + MOUNT_Z
        self:SetRenderOrigin(sRenderOrg)
        self.BakutonRORide = true
    elseif self.BakutonRORide then
        self:SetRenderOrigin(nil)
        self.BakutonRORide = false
    end

    self:DrawModel()
    self:DrawRider(ply, predMount, sm)
end

function ENT:DrawRider(owner, predMount, ang)

    -- Peremption du faux corps : le modele ET la tete. Un vol d'apparence peut
    -- garder le meme corps et ne changer que le visage ; et une monture prise
    -- avant que le cache d'apparence soit rempli restait sans tete pour tout
    -- le vol, faute de raison de se reconstruire.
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

    local anchor = predMount and (owner:GetPos() + sMountOff) or self:GetPos()

    -- Le siege se place sur un tangage BRIDE. A pique franc, un offset pris sur
    -- le Up() de l'oiseau bascule a l'horizontale et decolle le cavalier de la
    -- selle de pres de 60 unites.
    sSeatAng.p = math.Clamp(ang.p, -SEAT_PITCH_CLAMP, SEAT_PITCH_CLAMP)
    sSeatAng.y = ang.y
    sSeatAng.r = 0

    local f, u = sSeatAng:Forward(), sSeatAng:Up()
    sSeatPos.x = anchor.x + f.x * RIDER_ALONG_FORWARD + u.x * RIDER_UP_FROM_ANCHOR
    sSeatPos.y = anchor.y + f.y * RIDER_ALONG_FORWARD + u.y * RIDER_UP_FROM_ANCHOR
    sSeatPos.z = anchor.z + f.z * RIDER_ALONG_FORWARD + u.z * RIDER_UP_FROM_ANCHOR

    -- L'angle est deja lisse en amont : pas de second lerp, il n'ajouterait
    -- que du retard entre la monture et son cavalier.
    sBodyAng.p = math.Clamp(-ang.p * 0.8, -45, 45)
    sBodyAng.y = math.NormalizeAngle(ang.y + 180)
    sBodyAng.r = ang.r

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
    if self.BakutonRORide then
        self:SetRenderOrigin(nil)
        self.BakutonRORide = false
    end
    self:CleanupRider()
end

local nextBirdAction = 0
hook.Add("PlayerButtonDown", "Bakuton_Bird_MountUse", function(ply, button)
    if ply ~= LocalPlayer() then return end
    if button ~= KEY_E then return end
    if CurTime() < nextBirdAction then return end

    if ply:GetNWBool("Ark_Bakuton_OnBird", false) then
        nextBirdAction = CurTime() + 1

        net.Start("Bakuton_BirdLaunch")
        net.SendToServer()
        return
    end

    local startPos = ply:GetShootPos()
    local dir = ply:GetAimVector()

    local tr = util.TraceHull({
        start = startPos,
        endpos = startPos + dir * 300,
        mins = Vector(-60, -60, -60),
        maxs = Vector(60, 60, 60),
        filter = ply
    })

    if not tr.Hit or not IsValid(tr.Entity) then return end
    if tr.Entity:GetClass() ~= "ent_bakuton_bird" then return end

    nextBirdAction = CurTime() + 2
    net.Start("Bakuton_BirdMount")
        net.WriteEntity(tr.Entity)
    net.SendToServer()
end)

