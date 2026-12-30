-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_clone_medecin/cl_init.lua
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

local CLONE_TINT = Color(160, 255, 175, 220)

local PART_AURA  = "arkaia_floor_heal_add_4_copy_2"
local PART_HEAL  = "arkaia_kakuzu_heal_parent_2"
local PART_SMOKE = "arkaia_smoke_ayatsuri_3"
local PART_SEAL  = "arkaia_inv_floor_2"

-- ─── HUD – barres style Movement CD ─────────────────────────────────────────
local scaleX, scaleY = 1, 1
local function InitScale()
    scaleX = ScrW() / 1920
    scaleY = ScrH() / 1080
end
InitScale()
hook.Add("OnScreenSizeChanged", "Ark_CloneMed_Scale", InitScale)

local function RSX(v) return v * scaleX end
local function RSY(v) return v * scaleY end

local matBehind = Material("slayn/arkaia/arkaia_autres/ark_timer_behind.png", "noclamp smooth")
local matTop    = Material("slayn/arkaia/arkaia_autres/ark_timer_top.png",    "noclamp smooth")

local IMG_W   = 151
local IMG_H   = 11
local SPACING = 18
local BASE_X  = 1750
local BASE_Y  = 510

surface.CreateFont("Ark_CloneMed_BarFont", {
    font      = "Acme",
    size      = 14,
    weight    = 500,
    antialias = true,
})

local COL_LABEL_SHADOW = Color(0, 0, 0, 180)
local COL_LABEL        = Color(130, 255, 160, 230)

-- Active Set : rescan a 0.2s au lieu de FindByClass chaque frame
local cloneCache = {}
local nextScan = 0

hook.Add("HUDPaint", "Ark_CloneMedecin_HUD", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end

    if CurTime() >= nextScan then
        nextScan = CurTime() + 0.2
        table.Empty(cloneCache)
        for _, ent in ipairs(ents.FindByClass("ark_clone_medecin")) do
            if IsValid(ent) and ent:GetCasterPlayer() == ply then
                cloneCache[#cloneCache + 1] = ent
            end
        end
    end
    if #cloneCache == 0 then return end

    local barW    = RSX(IMG_W)
    local barH    = RSY(IMG_H)
    local spacing = RSY(SPACING)

    for i, clone in ipairs(cloneCache) do
        if not IsValid(clone) then continue end

        local pool    = clone:GetHealPool()
        local maxPool = clone:GetMaxHealPool()
        if maxPool <= 0 then maxPool = 1 end
        local ratio = math.Clamp(pool / maxPool, 0, 1)

        local x = RSX(BASE_X)
        local y = RSY(BASE_Y) + (i - 1) * (barH + spacing)

        surface.SetDrawColor(255, 255, 255, 200)
        surface.SetMaterial(matBehind)
        surface.DrawTexturedRect(x, y, barW, barH)

        local fillW = barW * ratio
        if fillW > 0 then
            surface.SetDrawColor(80, 215, 100, 230)
            surface.SetMaterial(matTop)
            surface.DrawTexturedRectUV(x, y, fillW, barH, 0, 0, ratio, 1)
        end

        -- label reconstruit uniquement quand le pool arrondi OU l'index change
        local pv = math.ceil(pool)
        if clone._arkLblPV ~= pv or clone._arkLblIdx ~= i then
            clone._arkLblPV  = pv
            clone._arkLblIdx = i
            clone._arkLbl    = "Clone " .. i .. "  " .. pv .. " PV"
        end

        draw.SimpleText(clone._arkLbl, "Ark_CloneMed_BarFont",
            x - RSX(5) + 1, y + barH * 0.5 + 1,
            COL_LABEL_SHADOW, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.SimpleText(clone._arkLbl, "Ark_CloneMed_BarFont",
            x - RSX(5), y + barH * 0.5,
            COL_LABEL, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
end)

-- ─── Réseau : effet sur la cible soignée ─────────────────────────────────────
net.Receive("Ark_CloneMedHealBeam", function()
    local target = net.ReadEntity()
    if not IsValid(target) then return end

    local effectData = EffectData()
    effectData:SetOrigin(target:GetPos() + Vector(0, 0, 50))
    effectData:SetScale(0.5)
    util.Effect("HealTarget", effectData)
end)

-- ─── Entité ──────────────────────────────────────────────────────────────────
function ENT:Initialize()
    self.LerpPos    = self:GetPos()
    self.LerpAng    = self:GetAngles()
    self.WasHealing = false
    self.WasMoving  = false
end

function ENT:Think()
    local dt = FrameTime()
    self.LerpPos = LerpVector(dt * 8, self.LerpPos, self:GetPos())
    self.LerpAng = LerpAngle(dt * 8, self.LerpAng, self:GetAngles())

    local healing = self:GetIsHealing()
    local moving  = self:GetIsMoving()

    -- Gestion des particules : actives uniquement pendant le soin
    if healing and not self.WasHealing then
        ParticleEffectAttach(PART_AURA, PATTACH_ABSORIGIN_FOLLOW, self, 0)
        ParticleEffectAttach(PART_HEAL, PATTACH_ABSORIGIN_FOLLOW, self, 0)
    elseif not healing and self.WasHealing then
        self:StopParticles()
    end

    self.WasHealing = healing
    self.WasMoving  = moving
end

function ENT:DrawTranslucent()
    local caster = self:GetCasterPlayer()
    if not IsValid(caster) then return end

    -- refait aussi quand le medecin change de tenue : le clone gardait l'ancienne, sans masque (16/12/2026)
    if not ARK_IsFakePlayerValid(self.FP) or self.FP.modelName ~= caster:GetModel() then
        if self.FP then ARK_RemoveFakePlayer(self.FP) end
        self.FP = ARK_CreateFakePlayer(caster)
        if not self.FP then return end
        if IsValid(self.FP.body) then
            self.FP.body:SetColor(CLONE_TINT)
        end
    end

    local seqName
    if self:GetIsHealing() then
        seqName = "arkaia_m_ni_heal_ninjutsu_d26nj3"
    elseif self:GetIsMoving() then
        seqName = "walk_all_02"
    else
        seqName = "idle_all_02"
    end

    ARK_DrawFakePlayer(self.FP, self.LerpPos, self.LerpAng, seqName)
end

function ENT:OnRemove()
    self:StopParticles()
    ARK_RemoveFakePlayer(self.FP)
    self.FP = nil
end

