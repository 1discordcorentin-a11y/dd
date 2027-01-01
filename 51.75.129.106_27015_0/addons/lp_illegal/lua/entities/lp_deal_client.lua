-- oink.industries
-- lua source: addons/lp_illegal/lua/entities/lp_deal_client.lua
--[[-------------------------------------------------------------------------
    lp_illegal : client PNJ du deal de rue (nextbot) — 1.6.0
    Créé et piloté par sv_deal.lua : apparaît ≈ 10 m devant son dealer et marche droit vers lui (1.6.5),
    attend, fait l'échange, puis repart et disparaît hors de vue. Jamais créé par un joueur (Spawnable = false).
    Le serveur décide de tout ; le client ne fait qu'afficher (bulle dans cl_deal.lua).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Base = "base_nextbot"
ENT.Type = "nextbot"
ENT.PrintName = "Client"
ENT.Spawnable = false
ENT.AdminOnly = true

local ETAT = { ALLER = 1, ATTENDRE = 2, ECHANGE = 3, PARTIR = 4 }

function ENT:SetupDataTables() end

if SERVER then
    function ENT:Initialize()
        self:SetModel(self.LPModele or "models/player/Group01/male_01.mdl")
        self:SetHealth(100000)
        self:SetCollisionGroup(COLLISION_GROUP_NPC)
        self.loco:SetDesiredSpeed(85)
        self.loco:SetAcceleration(300)
        self.loco:SetDeceleration(600)
        self.loco:SetStepHeight(20)
        self.loco:SetJumpHeight(0)
        self.LPEtat = self.LPEtat or ETAT.ALLER
        self:SetNW2Int("LPDealEtat", self.LPEtat)
        self.LPNe = CurTime()
    end

    function ENT:Etat(e)
        self.LPEtat = e
        self:SetNW2Int("LPDealEtat", e)
    end

    -- se tourne vers une position (tourne le corps, pas seulement la tête)
    function ENT:Regarder(pos)
        local a = (pos - self:GetPos()):Angle()
        self:SetAngles(Angle(0, a.y, 0))
    end

    -- 1.6.5 : marche en ligne droite vers « but » (fonction qui renvoie la position voulue) : le client apparaît
    -- à ≈ 10 m sur un chemin vérifié libre, donc pas de calcul de chemin (moins coûteux) ; false si bloqué / trop long
    function ENT:Marcher(but, tolerance, duree)
        local fin = CurTime() + (duree or 15)
        local tol2 = (tolerance or 60) ^ 2
        self:StartActivity(ACT_HL2MP_WALK)
        while CurTime() < fin do
            local cible = but()
            if not cible then return false end
            if self:GetPos():DistToSqr(cible) <= tol2 then return true end
            self.loco:Approach(cible, 1)
            self.loco:FaceTowards(cible)
            if self.loco:IsStuck() then
                self.loco:ClearStuck()
                self.LPBloque = (self.LPBloque or 0) + 1
                if self.LPBloque > 3 then return false end
            end
            coroutine.yield()
        end
        return false
    end

    function ENT:RunBehaviour()
        while IsValid(self) do
            local e = self.LPEtat
            if e == ETAT.ALLER then
                local vendeur = self.LPVendeur
                local ok = self:Marcher(function()
                    if not IsValid(vendeur) then return nil end
                    return vendeur:GetPos()
                end, 70, 20)
                if not IsValid(self) then return end
                if self.LPEtat == ETAT.ALLER then
                    if ok then
                        self:Etat(ETAT.ATTENDRE)
                        self.LPAttenteFin = CurTime() + (self.LPAttente or 30)
                        if self.LPArrive then self.LPArrive(self) end
                    else
                        if self.LPEchec then self.LPEchec(self) end
                    end
                end
            elseif e == ETAT.ATTENDRE or e == ETAT.ECHANGE then
                self:StartActivity(ACT_HL2MP_IDLE)
                while IsValid(self) and (self.LPEtat == ETAT.ATTENDRE or self.LPEtat == ETAT.ECHANGE) do
                    if IsValid(self.LPVendeur) then self:Regarder(self.LPVendeur:GetPos()) end
                    coroutine.wait(0.2)
                end
            elseif e == ETAT.PARTIR then
                local sortie = self.LPSortie or (self:GetPos() + VectorRand() * 1500)
                self:Marcher(function() return sortie end, 80, 10)
                if IsValid(self) then self:Remove() end
                return
            end
            coroutine.yield()
        end
    end

    function ENT:BodyUpdate()
        local act = self:GetActivity()
        if act == ACT_HL2MP_WALK or act == ACT_WALK then self:BodyMoveXY() return end
        self:FrameAdvance()
    end

    -- intouchable : pas de dégâts, pas d'outils, pas de physgun
    function ENT:OnInjured(dmg) dmg:SetDamage(0) end
    function ENT:CanTool() return false end
    function ENT:PhysgunPickup() return false end

    function ENT:Use(activator)
        if LPIllegal and LPIllegal.Deal and LPIllegal.Deal.Utiliser then LPIllegal.Deal.Utiliser(activator, self) end
    end

    function ENT:OnRemove()
        if LPIllegal and LPIllegal.Deal and LPIllegal.Deal.ClientRetire then LPIllegal.Deal.ClientRetire(self) end
    end
else
    function ENT:Draw() self:DrawModel() end
end

hook.Add("PhysgunPickup", "LPIllegal.DealClient", function(_, e)
    if IsValid(e) and e:GetClass() == "lp_deal_client" then return false end
end)

