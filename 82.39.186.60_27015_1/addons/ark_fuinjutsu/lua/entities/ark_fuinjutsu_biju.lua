-- oink.industries
-- lua source: addons/ark_fuinjutsu/lua/entities/ark_fuinjutsu_biju.lua
-- ark_fuinjutsu_biju (29/11/2026) : bijū d'ESSAI pour le Fuinjutsu (n'importe quel modèle de bijū, à l'échelle voulue). Pas de collision,
-- animé (attente, puis se débat une fois cloué par les chaînes). Le rendu passe par ARK_FUINJUTSU.DessinerBiju (chaînes, gueule, effacement).
-- Le sens du modèle est mesuré au 1er dessin (yeux / membres gauche-droite, contrôle par les queues), au quart de tour près.
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bijū (essai Fuinjutsu)"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "ModeleBiju")
    self:NetworkVar("Float", 0, "Echelle")
end

-- 1re séquence existante parmi les noms courants
local function Seq(ent, noms)
    for _, n in ipairs(noms) do
        local s = ent:LookupSequence(n)
        if s and s >= 0 then return s end
    end
    return 0
end
ENT.SEQ_ATTENTE = { "idle", "nut0", "wait", "ref", "reference" }
ENT.SEQ_LUTTE = { "degat", "degat1", "dmg0", "dmg", "damage", "hurt", "flinch", "idle" }

if SERVER then
    function ENT:Initialize()
        local m = self:GetModeleBiju()
        self:SetModel(m ~= "" and m or "models/slayn/arkaia/arkaia_saiken/saiken/arkaia_saiken_saiken.mdl")
        self:SetModelScale(self:GetEchelle() > 0 and self:GetEchelle() or 4, 0)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
        self:DrawShadow(true)
        self:ResetSequence(Seq(self, self.SEQ_ATTENTE))
        self:SetPlaybackRate(1)
        self.lutte = false
    end
    function ENT:Think()
        local t0 = self:GetNWFloat("ArkFJ_T0", 0)
        local T_ = ARK_FUINJUTSU.T
        local finL = T_.impact or T_.soumis or 1e9
        local Gd = ARK_FUINJUTSU.GEDO                                   -- 02/12 V4 : face à la statue, il se débat pendant tout le clash
        if Gd and Gd.TM and IsValid(self:GetNWEntity("ArkFJ_Gedo")) then finL = Gd.TM.aspire end
        local veut = t0 > 0 and CurTime() - t0 >= (T_.resiste or T_.tension) and CurTime() - t0 < finL
        if veut and not self.lutte then
            self.lutte = true
            self.seqs = { Seq(self, self.SEQ_LUTTE) }
            local s2 = Seq(self, { "degat1", "dmg1", "degat" })
            if s2 ~= self.seqs[1] then self.seqs[2] = s2 end
            self.k = 1
            self:ResetSequence(self.seqs[1])
            self:SetPlaybackRate(1.15)
        elseif self.lutte and self:GetCycle() >= 0.97 then         -- se débat sans fin : enchaîne les anims de dégât
            self.k = self.k % #self.seqs + 1
            self:ResetSequence(self.seqs[self.k])
            self:SetCycle(0)
        elseif not veut and self.lutte then
            self.lutte = false
            self:ResetSequence(Seq(self, self.SEQ_ATTENTE))
            self:SetPlaybackRate(1)
        end
        self:NextThink(CurTime())
        return true
    end
    return
end

function ENT:Initialize()
    local mn, mx = self:GetModelBounds()
    local s = math.max(self:GetModelScale(), self:GetEchelle(), 1) * 1.6
    if mn then self:SetRenderBounds(mn * s - Vector(200, 200, 50), mx * s + Vector(200, 200, 300)) end
end

-- sens du modèle : la gueule (ou la tête) doit regarder vers l'avant de l'entité
function ENT:Sens()
    if self.yawfix ~= nil then return self.yawfix end
    self:SetupBones()
    local F = ARK_FUINJUTSU
    local d = F and F.AvantModele and F.AvantModele(self)
    if not d then return 0 end
    local ay = math.NormalizeAngle(math.deg(math.atan2(d.y, d.x)) - self:GetNetworkAngles().y)
    self.yawfix = -math.Round(ay / 90) * 90
    self:InvalidateBoneCache()
    print(string.format("[fuinjutsu] %s : avant du modele a %.0f deg de l'avant -> correction %d", self:GetModel(), ay, self.yawfix))
    return self.yawfix
end

-- 01/12 (scellement Akatsuki, banc gedo_c1b) : avec la statue, le bijū apparaissait AUSSI dans la passe du ciel 3D (petite copie
-- blanche dans le ciel) : pas de dessin pendant cette passe, SEULEMENT quand c'est la statue (le scellement dans un hôte ne change pas)
local CIEL = false
hook.Add("PreDrawSkyBox", "ArkFuinjutsuBiju_Ciel", function() CIEL = true end)
hook.Add("PostDrawSkyBox", "ArkFuinjutsuBiju_Ciel", function() CIEL = false end)
local function CielGedo(ent) return CIEL and IsValid(ent:GetNWEntity("ArkFJ_Gedo")) end

function ENT:Draw(flags)
    if CielGedo(self) then return end
    local fix = self:Sens()
    self:SetRenderAngles(self:GetNetworkAngles() + Angle(0, fix, 0))
    local F = ARK_FUINJUTSU
    -- 02/12 Gedō « recracher » : caché dans la statue, puis expulsé et reformé (cl_gedo.lua) ; sans la statue : rien ne change
    if F and F.GEDO and F.GEDO.DessinerRecrache and F.GEDO.DessinerRecrache(self, flags, false) then return end
    if F and F.DessinerBiju then F.DessinerBiju(self, flags, false) else self:DrawModel(flags) end
end
function ENT:DrawTranslucent(flags)
    if CielGedo(self) then return end
    local F = ARK_FUINJUTSU
    if F and F.GEDO and F.GEDO.DessinerRecrache and F.GEDO.DessinerRecrache(self, flags, true) then return end
    if F and F.DessinerBiju then
        self:SetRenderAngles(self:GetNetworkAngles() + Angle(0, self.yawfix or 0, 0))
        F.DessinerBiju(self, flags, true)
    end
end

