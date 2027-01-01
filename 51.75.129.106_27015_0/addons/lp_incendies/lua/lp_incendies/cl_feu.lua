-- oink.industries
-- lua source: addons/lp_incendies/lua/lp_incendies/cl_feu.lua
--[[-------------------------------------------------------------------------
    lp_incendies : effets des feux (client)
    L'addon, pour CHAQUE feu, toutes les 0,25 s : créait un nouvel émetteur de particules (deux
    avec la fumée), faisait une trace de 500 u et un test de visibilité ; le son était relancé
    à la main ; un HUDPaint parcourait tous les feux avec un test de ligne de vue par feu.
    Ici :
      - un émetteur par feu, gardé tant que le feu existe (au lieu d'un nouveau toutes les 0,25 s) ;
      - niveau de détail selon la distance : rien au-delà de Client.DistanceMax, flammes moins
        fréquentes au loin, fumée seulement de près ; feu caché derrière un mur : rien (test
        refait au plus une fois par seconde) ;
      - son en boucle seulement dans Client.DistanceSon ;
      - HUDPaint de l'addon retiré (les pompiers sont appelés au 18, ils ne voient pas les feux).
---------------------------------------------------------------------------]]
local cfg = LPInc.Config.Client
local DMAX2, DPROCHE2, DSON2 = cfg.DistanceMax ^ 2, cfg.DistanceProche ^ 2, cfg.DistanceSon ^ 2

hook.Remove("HUDPaint", "CH_FireSystem.DrawActiveFires")
hook.Add("Initialize", "LPInc.HUD", function() timer.Simple(0, function() hook.Remove("HUDPaint", "CH_FireSystem.DrawActiveFires") end) end)

-- 1.1.1 : un émetteur par feu, placé sur le feu (un émetteur unique placé à l'origine de la carte
-- risquait de ne pas être dessiné)
local function E(self)
    local e = self.LPEmetteur
    if not e or not e:IsValid() then
        e = ParticleEmitter(self:GetPos())
        self.LPEmetteur = e
    end
    return e
end

-- position de l'œil du joueur. 1.1.1 : EyePos() n'est fiable que pendant le rendu ; dans Think il
-- pouvait valoir l'origine de la carte → tous les feux jugés « trop loin » et jamais affichés.
local function oeilJoueur()
    local lp = LocalPlayer()
    if IsValid(lp) then
        local v = lp:GetViewEntity()
        if IsValid(v) and v ~= lp then return v:GetPos() end
        return lp:EyePos()
    end
    return EyePos()
end

local function flamme(self, pos)
    local p = E(self):Add("effects/flame", pos)
    if not p then return end
    p:SetVelocity(Vector(math.random(-30, 30), math.random(-30, 30), math.random(0, 70)))
    p:SetDieTime(math.Rand(2, 3))
    p:SetStartAlpha(230)
    p:SetEndAlpha(0)
    p:SetStartSize(math.random(70, 80))
    p:SetEndSize(10)
    p:SetRoll(math.random(0, 10))
    p:SetRollDelta(math.Rand(-0.2, 0.2))
end

local function fumee(self, pos)
    local p = E(self):Add("particle/smokestack", pos + Vector(0, 0, 60))
    if not p then return end
    p:SetVelocity(Vector(math.random(-20, 20), math.random(-20, 20), math.random(40, 90)))
    p:SetDieTime(math.Rand(3, 4.5))
    p:SetStartAlpha(110)
    p:SetEndAlpha(0)
    p:SetStartSize(math.random(30, 50))
    p:SetEndSize(math.random(110, 160))
    p:SetGravity(Vector(0, 0, 25))
    p:SetColor(30, 30, 30)
    p:SetRoll(math.random(0, 360))
    p:SetRollDelta(math.Rand(-0.3, 0.3))
end

local function arreterSon(self)
    if self.LPSon then self.LPSon:Stop() self.LPSon = nil end
end

local function remplacer()
    local stored = scripted_ents.GetStored("fire")
    if not stored or not stored.t then return false end
    local ENT = stored.t
    if ENT.LPIncRemplace then return true end
    ENT.LPIncRemplace = true

    function ENT:Initialize()
        self.LPVisible, self.LPVisibleT, self.LPPas = true, 0, 0
    end

    function ENT:Draw() end

    function ENT:Think()
        local now = CurTime()
        local pos = self:GetPos()
        local oeil = oeilJoueur()
        local d2 = oeil:DistToSqr(pos)

        if d2 > DMAX2 then
            arreterSon(self)
            self:SetNextClientThink(now + 1)
            return true
        end

        -- son
        if d2 < DSON2 then
            if not self.LPSon then
                self.LPSon = CreateSound(self, cfg.Son)
                self.LPSon:SetSoundLevel(80)
            end
            if not self.LPSon:IsPlaying() then self.LPSon:PlayEx(0.9, math.random(95, 105)) end
        else
            arreterSon(self)
        end

        -- visibilité (de loin seulement, au plus une fois par seconde)
        local proche = d2 < DPROCHE2
        if not proche and now > (self.LPVisibleT or 0) then
            self.LPVisibleT = now + 1
            local tr = util.TraceLine({ start = oeil, endpos = pos + Vector(0, 0, 40), mask = MASK_OPAQUE, filter = LocalPlayer() })
            self.LPVisible = not tr.Hit
        end

        if proche or self.LPVisible ~= false then
            flamme(self, pos - Vector(0, 0, 5))
            if cfg.Fumee and proche then
                self.LPPas = (self.LPPas or 0) + 1
                if self.LPPas % 3 == 0 then fumee(self, pos) end
            end
        end

        self:SetNextClientThink(now + (proche and cfg.PasProche or cfg.PasLoin))
        return true
    end

    function ENT:OnRemove()
        arreterSon(self)
        if self.LPEmetteur and self.LPEmetteur:IsValid() then self.LPEmetteur:Finish() end
        self.LPEmetteur = nil
    end
    return true
end

-- les entités sont enregistrées après lua/autorun : remplacement au démarrage du mode de jeu
if not remplacer() then
    hook.Add("Initialize", "LPInc.EffetsFeu", function() timer.Simple(0, remplacer) end)
    hook.Add("InitPostEntity", "LPInc.EffetsFeu", function() remplacer() end)
end

-- diagnostic (tout joueur) : feux connus de ton jeu et état du remplacement des effets
concommand.Add("lp_feu_client", function()
    local stored = scripted_ents.GetStored("fire")
    local l = ents.FindByClass("fire")
    local lp = LocalPlayer()
    print(string.format("[lp_incendies] entité fire : %s · effets remplacés : %s · feux reçus par ton jeu : %d",
        stored and "oui" or "NON", tostring(stored and stored.t and stored.t.LPIncRemplace == true), #l))
    for i, f in ipairs(l) do
        if i > 10 then break end
        print(string.format("  feu %d à %d u", f:EntIndex(), math.Round(f:GetPos():Distance(lp:GetPos()))))
    end
end)

