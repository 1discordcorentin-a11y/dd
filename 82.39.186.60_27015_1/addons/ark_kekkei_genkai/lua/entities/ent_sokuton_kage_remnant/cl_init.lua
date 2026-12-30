-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_sokuton_kage_remnant/cl_init.lua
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

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:Initialize()
    self.FP = nil
    self.FPModel = nil
    self._kageSpawnT = CurTime()
end

function ENT:GetKageCaster()
    local c = self:GetNWEntity("Ark_KageCaster")
    if IsValid(c) then return c end
    return self:GetOwner()
end

function ENT:DrawKageFakePlayer(caster)
    if not ARK_CreateFakePlayer or not ARK_IsFakePlayerValid or not ARK_RemoveFakePlayer then
        return false
    end

    local mdl = caster:GetModel()
    if not ARK_IsFakePlayerValid(self.FP) or self.FPModel ~= mdl then
        ARK_RemoveFakePlayer(self.FP)
        self.FP = ARK_CreateFakePlayer(caster)
        self.FPModel = mdl
    end

    if not ARK_IsFakePlayerValid(self.FP) then return false end

    if ARK_ApplyFakePlayerVisuals then
        ARK_ApplyFakePlayerVisuals(self.FP)
    end

    local pos = self:GetPos()
    local ang = self:GetAngles()
    local body = self.FP.body
    local maxSeq = math.max(0, body:GetSequenceCount() - 1)

    local seq = -1
    local seqName = self:GetNWString("ArkKage_SeqName", "")
    if seqName ~= "" then
        seq = body:LookupSequence(seqName)
    end
    if seq < 0 or seq > maxSeq then
        seq = math.Clamp(self:GetNWInt("ArkKage_Seq", 0), 0, maxSeq)
    end
    if seq < 0 or seq > maxSeq then
        for _, try in ipairs({ "walk_all", "run_all", "run_all_01", "idle_all_01", "idle_all" }) do
            local s = body:LookupSequence(try)
            if s and s >= 0 and s <= maxSeq then
                seq = s
                break
            end
        end
    end
    if seq < 0 or seq > maxSeq then seq = 0 end

    if self.FP.body:GetNumBodyGroups() == self:GetNumBodyGroups() then
        for i = 0, self:GetNumBodyGroups() - 1 do
            self.FP.body:SetBodygroup(i, self:GetBodygroup(i))
        end
    end
    self.FP.body:SetSkin(self:GetSkin())

    self.FP.body:SetPos(pos)
    self.FP.body:SetAngles(ang)
    self.FP.body:ResetSequence(seq)
    self.FP.body:SetCycle(math.Clamp(self:GetNWFloat("ArkKage_Cycle", 0), 0, 0.999))
    self.FP.body:SetPlaybackRate(0)
    self.FP.body:InvalidateBoneCache()
    self.FP.body:FrameAdvance(0)
    self.FP.body:SetupBones()
    self.FP.body:DrawModel()

    if IsValid(self.FP.head) then
        self.FP.head:SetupBones()
        if self.FP.head.ARK_Flexes then
            for i = 0, self.FP.head:GetFlexNum() - 1 do
                local fname = self.FP.head:GetFlexName(i)
                local weight = self.FP.head.ARK_Flexes[fname] or 0
                self.FP.head:SetFlexWeight(i, weight)
            end
        end
        self.FP.head:DrawModel()
        if ARK_DessinerCheveux then ARK_DessinerCheveux(self.FP.head) end
        if ARK_DessinerVisageCouvert then ARK_DessinerVisageCouvert(self.FP) end
    end

    return true
end

function ENT:Draw()
    local caster = self:GetKageCaster()
    if self:GetNWBool("ArkKage_FullBody", false) and IsValid(caster) and caster:IsPlayer() then
        render.SuppressEngineLighting(false)
        local seqNameEarly = self:GetNWString("ArkKage_SeqName", "")
        if seqNameEarly == "" and (CurTime() - (self._kageSpawnT or CurTime())) < 0.12 then
            return
        end
        if self:DrawKageFakePlayer(caster) then return end
    end

    render.SuppressEngineLighting(true)
    render.SetBlend(0.78)
    local c = Color(230, 240, 255, 255)
    render.SetColorModulation(c.r / 255, c.g / 255, c.b / 255)
    self:DrawModel()
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
    render.SuppressEngineLighting(false)
end

function ENT:DrawTranslucent()
    self:Draw()
end

function ENT:OnRemove()
    self:StopParticles()
    if ARK_RemoveFakePlayer then
        ARK_RemoveFakePlayer(self.FP)
    end
    self.FP = nil
    self.FPModel = nil
end

