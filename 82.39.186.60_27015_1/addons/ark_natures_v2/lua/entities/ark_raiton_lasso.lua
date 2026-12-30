-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_raiton_lasso.lua
-- Raiton (Arkaia) : lasso du rang D (retours de l'user, 07/11). Invisible. Aucun dessin en Lua : points de controle du PCF seulement (ecart signale) : le PCF ne suit pas seul une cible qui bouge.
-- Le client recalcule la pointe depuis les memes donnees que le serveur : une entite est interpolee ~0,1 s derriere (piege connu, rang D Doton).

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Lasso du Raiton"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

local PCF = "arkaia_raiton_filet_fx"

local function Pointe(self)
    local d = math.min((CurTime() - self:GetNWFloat("ArkT0")) * self:GetNWFloat("ArkV"), self:GetNWFloat("ArkL"))
    return self:GetNWVector("ArkBase") + self:GetNWVector("ArkDir") * math.max(d, 0)
end

if CLIENT then
    function ENT:Draw() end

    -- QA v8 : la main bouge pendant la traction : depart de la corde sur l'os de la main gauche, du corps affiche par le proxy
    -- QA v9 : la corde sortait du flanc : le geste change de main visible : la main la plus avancee vers la cible
    local function Main(ply, vers)
        if not IsValid(ply) then return nil end
        local corps = ARK_RAITON and ARK_RAITON.CorpsVisible and ARK_RAITON.CorpsVisible(ply)
        corps = IsValid(corps) and corps or ply
        local c0 = ply:WorldSpaceCenter()
        local dir = (vers - c0):GetNormalized()
        -- QA v10 : la main choisie restait basse, cachee, l'autre tendue et vide : la plus eloignee du buste, a points egaux
        local b_ = corps:LookupBone("ValveBiped.Bip01_Spine2")
        local m_ = b_ and corps:GetBoneMatrix(b_)
        local buste = m_ and m_:GetTranslation() or c0
        local mieux, score
        for _, os_ in ipairs({ "ValveBiped.Bip01_L_Hand" }) do      -- QA v11 : la main qui tire reste la main du tir
            local b = corps:LookupBone(os_)
            local m = b and corps:GetBoneMatrix(b)
            if m then
                local p = m:GetTranslation()
                local s = p:Distance(buste) + (p - buste):Dot(dir) * 0.5
                if p:DistToSqr(c0) < 8100 and (not score or s > score) then mieux, score = p, s end      -- jamais de corde partie de l'origine
            end
        end
        return mieux
    end

    function ENT:Think()
        if self:GetNWFloat("ArkV", 0) <= 0 then return end
        local base = self:GetNWVector("ArkBase")
        if not self.Corde then
            self.Corde = CreateParticleSystemNoEntity(PCF .. "_corde", base, angle_zero)
            if IsValid(self.Corde) then self.Corde:SetControlPoint(1, Vector(1, 0, 0)) end
        end
        if self.DetruireCordes then
            self.DetruireCordes = nil      -- QA v8 : une image sans rien a l'extinction : detruites un tick apres la creation de la fissure
            if IsValid(self.Corde) then self.Corde:StopEmissionAndDestroyImmediately() end
            if IsValid(self.Courte) then self.Courte:StopEmissionAndDestroyImmediately() end
            if IsValid(self.Lasso) then self.Lasso:StopEmissionAndDestroyImmediately() end
        end
        local cible = self:GetNWEntity("ArkCible")
        local bout = IsValid(cible) and cible:WorldSpaceCenter() or Pointe(self)
        if self:GetNWFloat("ArkFin", 0) > 0 then
            bout = self:GetNWVector("ArkFinPos", bout)
            if not self.FinFaite then
                self.FinFaite = true      -- v14 (l'user, 08/11) : plus de fissure noire dans le Raiton : la corde s'eteint par le relais ci-dessous
                self.DetruireCordes = true
                -- verificateur v12 : tout disparaissait en 1 image : relais qui s'amincit sur 4 images
                self.FinC = CreateParticleSystemNoEntity(PCF .. "_corde_fin", self.DepartVu or base, angle_zero)
                if IsValid(self.FinC) then
                    self.FinC:SetControlPoint(0, self.DepartVu or base)
                    self.FinC:SetControlPoint(1, Vector(1, 0, 0))
                    self.FinC:SetControlPoint(2, self.DernierBout or bout)
                end
                self.FinL = CreateParticleSystemNoEntity(PCF .. "_lasso_fin", bout, angle_zero)
                if IsValid(self.FinL) then self.FinL:SetControlPoint(0, bout) self.FinL:SetControlPoint(1, Vector(1, 0, 0)) end
            end
        else
            local lanceur = self:GetNWEntity("ArkLanceur")
            local dep = Main(lanceur, bout)
            if dep then self.DepartVu = dep end      -- verificateur v12 : corde decrochee de la main : aucun lissage
            local vers = bout
            if IsValid(cible) then
                local d_ = (self.DepartVu or base) - bout
                if d_:LengthSqr() > 1 then vers = bout + d_:GetNormalized() * 14 end      -- QA v8 : griffonnage sur la robe : la corde s'arrete devant le corps
                -- QA v8 : peigne sur la corde courte : amplitude liee a la longueur, jeu de cordes echange sous 340 u, une seule fois
                if not self.Courte and d_:LengthSqr() < 115600 then
                    self.Courte = CreateParticleSystemNoEntity(PCF .. "_corde_courte", self.DepartVu or base, angle_zero)
                    if IsValid(self.Courte) then self.Courte:SetControlPoint(1, Vector(1, 0, 0)) end
                    self.JeterCorde = CurTime() + 0.05      -- QA v9 : une image sans corde : l'ancienne reste le temps que la nouvelle s'affiche
                end
            end
            if self.JeterCorde and CurTime() >= self.JeterCorde then
                self.JeterCorde = nil
                if IsValid(self.Corde) then self.Corde:StopEmissionAndDestroyImmediately() end
            end
            for _, c_ in ipairs({ self.Corde, self.Courte }) do
                if IsValid(c_) then
                    if self.DepartVu then c_:SetControlPoint(0, self.DepartVu) end
                    c_:SetControlPoint(2, vers)
                    self.DernierBout = vers
                end
            end
            if IsValid(cible) then
                if not self.Lasso then
                    self.Lasso = CreateParticleSystemNoEntity(PCF .. "_lasso", bout, angle_zero)
                    if IsValid(self.Lasso) then self.Lasso:SetControlPoint(1, Vector(1, 0, 0)) end
                end
                if IsValid(self.Lasso) then self.Lasso:SetControlPoint(0, bout) end
            end
        end
        self:SetNextClientThink(CurTime())
        return true
    end

    function ENT:OnRemove()
        if IsValid(self.FinC) then self.FinC:StopEmissionAndDestroyImmediately() end
        if IsValid(self.FinL) then self.FinL:StopEmissionAndDestroyImmediately() end
        if IsValid(self.Corde) then self.Corde:StopEmissionAndDestroyImmediately() end
        if IsValid(self.Courte) then self.Courte:StopEmissionAndDestroyImmediately() end
        if IsValid(self.Lasso) then self.Lasso:StopEmissionAndDestroyImmediately() end
    end
    return
end

function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end

function ENT:Initialize()
    self:SetModel("models/hunter/plates/plate.mdl")
    self:DrawShadow(false)
    self:SetSolid(SOLID_NONE)
    self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    self:SetMoveType(MOVETYPE_NONE)
end

function ENT:Lancer(base, dir, v, l)
    self:SetNWVector("ArkBase", base)
    self:SetNWVector("ArkDir", dir)
    self:SetNWFloat("ArkT0", CurTime())
    self:SetNWFloat("ArkL", l)
    self:SetNWFloat("ArkV", v)
end

function ENT:Attraper(e, lanceur)
    self:SetNWEntity("ArkLanceur", lanceur)
    self:SetNWVector("ArkAccroche", e:WorldSpaceCenter())
    self:SetNWEntity("ArkCible", e)
end

function ENT:Finir(pos)
    self:SetNWVector("ArkFinPos", pos)
    self:SetNWFloat("ArkFin", CurTime())
end

