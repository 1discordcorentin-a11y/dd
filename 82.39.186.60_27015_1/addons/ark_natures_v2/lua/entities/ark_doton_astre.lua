-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_doton_astre.lua
-- Doton (Arkaia) : point porteur du noyau de roche du Tombeau du firmament. Invisible : les effets PCF lui sont attaches. Ecart Lua signale : trajet de chute a +-0,1 s.

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Noyau du Tombeau du firmament"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

-- maillages aplatis (m_fx_ecrase_N) : (hauteur relative, instant depuis le debut de l'ecrasement) ; ecrasement a la verticale, ajout, PROVISOIRE
local ETAPES = { 0.0, 0.03, 0.06, 0.09, 0.12, 0.15, 0.18, 0.21 }
local HAUT = { 0.95, 0.88, 0.8, 0.72, 0.64, 0.57, 0.5, 0.45 }      -- v28 : hauteurs des maillages aplatis (port_s_zk.py) : le bas reste au sol
local FIN_ECRASE, DUREE_ENFONCE = 0.24, 0.3
local function Maillage(i) return "models/slayn/arkaia/arkaia_doton/firmament_fx/m_fx_ecrase_" .. (i - 1) .. ".mdl" end
for i = 1, #ETAPES do util.PrecacheModel(Maillage(i)) end

if CLIENT then
    -- v28 : position du client interpolee ~0,1 s en retard sur le maillage aplati : boule plate qui flotte ; hauteur de l'etape recalculee ici
    function ENT:Draw()
        local t0 = self:GetNWFloat("EcraseT0", 0)
        if t0 > 0 and CurTime() - t0 < FIN_ECRASE + 0.12 then
            local i = tonumber(string.match(self:GetModel() or "", "m_fx_ecrase_(%d+)%.mdl$"))
            if i and HAUT[i + 1] then
                self:SetRenderOrigin(self:GetNWVector("Sol") + Vector(0, 0, self:GetNWFloat("RBas", 157) * HAUT[i + 1]))
                self:SetupBones()      -- v29 : cache des os a l'ancienne position sinon
                self:DrawModel()
                self:SetRenderOrigin(nil)
                self:SetupBones()
                return
            end
        end
        self:DrawModel()
    end
    return
end

function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end

function ENT:Initialize()
    self:SetModel("models/hunter/plates/plate.mdl")
    self:SetNoDraw(true)      -- point porteur invisible jusqu'a l'ecrasement
    self:DrawShadow(false)
    self:SetSolid(SOLID_NONE)
    self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    self:SetMoveType(MOVETYPE_NONE)
    self:NextThink(CurTime())
end

-- le noyau en particule cede la place au maillage aplati, meme echelle : rayon 6 de la particule
function ENT:Ecraser(t0)
    self.EcraseT0 = t0
    self.EcraseI = 0
    self:SetNWFloat("EcraseT0", t0)      -- v28 : le client place lui-meme l'etape, bas au sol
    self:SetNWVector("Sol", self.Sol or self:GetPos())
    self:SetNWFloat("RBas", self.RBas or 157)
end

function ENT:Think()
    local now = CurTime()
    if self.EcraseT0 and self.SansMaillage then      -- 27/11 S V3 : ecrasement dessine en Lua, l'entite reste invisible
        self:SetNoDraw(true)
        self:NextThink(now)
        return true
    end
    if self.EcraseT0 then
        local i = 1
        for j = 1, #ETAPES do
            if now - self.EcraseT0 >= ETAPES[j] then i = j end
        end
        if i ~= self.EcraseI then
            self.EcraseI = i
            self:SetModel(Maillage(i))
            self:SetModelScale(6 * (self.Echelle or 1), 0)      -- 27/11 S V2 : boule geante (x2)
            self:SetAngles(angle_zero)
            self:ResetSequence(0)
            self:SetPlaybackRate(0)
            self:SetCycle(0)
            self:SetSolid(SOLID_NONE)
            self:SetNoDraw(false)
        end
    end
    if self.EcraseT0 and self.Sol then      -- v28 : aplati au contact, bas au sol, puis s'enfonce sous la poussiere
        local dt = now - self.EcraseT0
        local z = (self.RBas or 157) * HAUT[math.max(self.EcraseI or 1, 1)]
        if dt < FIN_ECRASE or not self.Puis then
            self:SetPos(self.Sol + Vector(0, 0, z))
        else
            self:SetPos(LerpVector(math.min((dt - FIN_ECRASE) / DUREE_ENFONCE, 1), self.Sol + Vector(0, 0, z), self.Puis))
        end
    elseif self.TM and now >= self.TM and self.T0 and now < self.T0 then      -- v30 : remontee, freinee en haut
        local k = math.Clamp((now - self.TM) / self.DureeM, 0, 1)
        self:SetPos(LerpVector(1 - (1 - k) * (1 - k), self.Haut, self.Depart))
    elseif self.T0 and now >= self.T0 then
        local k = math.Clamp((now - self.T0) / self.Duree, 0, 1)
        if k < 1 or not self.Puis then
            self:SetPos(LerpVector(k ^ (self.Puiss or 3), self.Depart, self.Arrivee))      -- 27/11 S V4 : Puiss 4, chute plus violente      -- v30 : meteorite : acceleration franche (cube), ~4 700 u/s au contact
        else
            self:SetPos(LerpVector(math.min((now - self.T0 - self.Duree) / self.DureePuis, 1), self.Arrivee, self.Puis))     -- fin sous le sol
        end
    end
    self:NextThink(now)
    return true
end

