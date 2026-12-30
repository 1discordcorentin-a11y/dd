-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_raiton_ligne.lua
-- Raiton (Arkaia) : ligne fixe de l'Outil scientifique. Invisible. Le jeu pose d'un coup un trait de 6 700 cm (7brneff1_cmr00_thd_blt00) ; ici les cordes du PCF relient la base (CP0) au bout (CP2).
-- Ecart Lua signale : le point de controle du bout est pose ici. Aucun dessin en Lua.

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Ligne de l'Outil scientifique"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

if CLIENT then
    function ENT:Draw() end

    function ENT:Think()
        -- 22/12 (report : rang C sans particules) : la gerbe n'etait tentee qu'une fois. Une base ou un bout pas encore recus
        -- (0, 0, 0) la posaient a l'origine de la map, un echec de creation la perdait sans rien dire. On attend les deux
        -- points, on reessaie 1 s, puis on le dit une fois en console.
        if not self.cree and self:GetNWFloat("ArkDebut", 0) > 0 and CurTime() >= self:GetNWFloat("ArkDebut") then
            local base, bout = self:GetNWVector("ArkBase"), self:GetNWVector("ArkBout")
            if not base:IsZero() and not bout:IsZero() then
                local p = CreateParticleSystemNoEntity("arkaia_raiton_outil_fx_gerbe", base, angle_zero)
                self.essais = (self.essais or 0) + 1
                if p and p:IsValid() then
                    self.cree = true
                    p:SetControlPoint(0, base)
                    p:SetControlPoint(1, Vector(1, 0, 0))
                    p:SetControlPoint(2, bout)
                    p:SetControlPoint(3, base + (bout - base):GetNormalized() * 900)     -- arcs le long des 900 premieres unites
                    p:SetControlPoint(4, base + (bout - base):GetNormalized() * 420)     -- masse de la gerbe, de la main vers la cible
                    p:SetControlPoint(5, base + (bout - base):GetNormalized() * 60)      -- etoile de la gerbe, devant le lanceur
                    self.p = p
                else
                    if self.essais >= 10 then
                        self.cree = true
                        print("[ArkRaiton] outil : systeme absent arkaia_raiton_outil_fx_gerbe (particles/arkaia_raiton_outil_fx.pcf)")
                    end
                    self:SetNextClientThink(CurTime() + 0.1)
                    return true
                end
            end
        end
        self:SetNextClientThink(CurTime())
        return true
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

function ENT:Lancer(base, bout, debut)
    self:SetNWVector("ArkBase", base)
    self:SetNWVector("ArkBout", bout)
    self:SetNWFloat("ArkDebut", debut)
end

