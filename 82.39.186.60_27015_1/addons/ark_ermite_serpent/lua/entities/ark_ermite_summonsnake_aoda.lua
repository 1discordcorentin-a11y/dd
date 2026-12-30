-- oink.industries
-- lua source: addons/ark_ermite_serpent/lua/entities/ark_ermite_summonsnake_aoda.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Aoda"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true
ENT.ArkDamageableSummon = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

local MODELE = "models/slayn/arkaia/arkaia_ermite_01/summonsnake/aoda.mdl"

if CLIENT then
    function ENT:Draw() self:DrawModel() end
    return
end

-- Deplacement (01/11/2026) : il hesitait. A portee de morsure il repartait vers le point devant le lanceur, la
-- cible ressortait de portee, il revenait (va-et-vient) ; marche et attente basculaient a chaque tic et chaque
-- bascule relancait l'animation au debut. Desormais : il reste face a sa cible, part au-dela de MARGE_DEPART et
-- s'arrete sous la marge (hysteresis), vitesse lissee (acceleration / freinage), course jouee au rythme de sa
-- vitesse, cible gardee tant qu'une autre n'est pas nettement plus proche, et il se tourne avant de mordre.
local MARGE_DEPART = 70
local ACCEL, FREIN = 2600, 3400
local TENUE_ETAT = 0.3
local GARDE_CIBLE = 120

local NOTIFIES = {
    idle = { { 0.707, "rattle" }, { 2.793, "rattle" } },
    course = { { 0.105, "crawl" }, { 0.499, "move" } },
    apparition = { { 0.105, "move" }, { 0.123, "growl" }, { 0.701, "land" }, { 0.701, "crawl" } },
    attaque = { { 0.232, "crawl" }, { 0.603, "move" }, { 0.605, "growl" }, { 0.666, "eau" } },
    coup = { { 0.040, "growl" }, { 0.353, "crawl" } },
    mort = { { 0.163, "crawl" }, { 0.196, "growl" }, { 0.941, "crawl" } },
}

function ENT:Initialize()
    self:SetModel(MODELE)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_BBOX)

    self:SetCollisionBounds(Vector(-52, -52, 0), Vector(52, 52, 105))
    self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
    local cfg = self.Cfg or {}
    self:SetMaxHealth(cfg.health or 1000)
    self:SetHealth(cfg.health or 1000)
    self.Impose = 0
    self:Jouer("apparition", 1.1667)
    self.ProchaineAttaque = CurTime() + 1.1667
    self.DernierePos = self:GetPos()
    self:NextThink(CurTime())
end

-- les techniques qui visent des « vivants » (Crocs dores...) appellent :Alive() sur leur cible
function ENT:Alive() return not self.Mort and self:Health() > 0 end

function ENT:Jouer(nom, duree)
    local seq = self:LookupSequence(nom)
    if not seq or seq < 0 then return end
    self:ResetSequence(seq)
    self:SetCycle(0)
    self:SetPlaybackRate(1)
    self.Etat = nom
    self.NotifT = -1
    if duree then self.Impose = CurTime() + duree end
end

function ENT:Notifies()
    local liste = NOTIFIES[self.Etat]
    if not liste or not self.Notifier then return end
    local d = self:SequenceDuration()
    if not d or d <= 0 then return end
    local t = self:GetCycle() * d
    local avant = self.NotifT or -1
    if t + 1e-4 < avant then
        for _, n in ipairs(liste) do if n[1] > avant then self.Notifier(n[2]) end end
        avant = -1
    end
    for _, n in ipairs(liste) do if n[1] > avant and n[1] <= t then self.Notifier(n[2]) end end
    self.NotifT = t
end

function ENT:Centre() return self:GetPos() + Vector(0, 0, 30) end

local function EnVie(e)
    if not IsValid(e) then return false end
    if e:IsPlayer() then return e:Alive() and not e:GetNWBool("Ark_KO", false) end
    return e:Health() > 0
end

function ENT:Cible()
    local ctx, cfg = self.Ctx, self.Cfg or {}
    if not ctx then return nil end
    -- CIBLE DESIGNEE (02/11/2026) : ce que l'invocateur regarde (summonsnake.lua). Aoda la
    -- poursuit tant qu'elle vit et reste a deux portees de lui ; sinon, le plus proche.
    local designee = self.Designer and self.Designer()
    if IsValid(designee) then self.CibleImposee = designee end
    local imp = self.CibleImposee
    local portee = cfg.portee_cible or 787
    if EnVie(imp) and (not self.Filtre or self.Filtre(imp)) and imp:GetPos():DistToSqr(self:GetPos()) <= 4 * portee * portee then
        return imp
    end
    self.CibleImposee = nil
    local best, bestD, garde
    local pos = self:GetPos()
    for _, e in ipairs(ctx:Cibles(self:Centre(), portee, self.Filtre)) do
        local d = e:GetPos():Distance(pos)
        if e == self.CibleC then garde = d end
        if not bestD or d < bestD then best, bestD = e, d end
    end
    -- la cible en cours est gardee tant qu'une autre n'est pas nettement plus proche
    if garde and bestD and garde - bestD < GARDE_CIBLE then return self.CibleC end
    return best
end

function ENT:OnTakeDamage(dmg)
    if self.Mort then return end
    local att = dmg:GetAttacker()
    if IsValid(self.Ctx and self.Ctx.ply) and att == self.Ctx.ply then return end
    self:SetHealth(self:Health() - dmg:GetDamage())
    if self:Health() <= 0 then
        self.Mort = true
        self:Jouer("mort", 2.0)
        if self.SurMort then self.SurMort(self) end
        return
    end
    if CurTime() >= self.Impose then self:Jouer("coup", 1.4) end
end

function ENT:PointSuivi(ply)
    local cfg = self.Cfg or {}
    local a = Angle(0, ply:EyeAngles().y, 0)
    local p = ply:GetPos() + a:Forward() * (cfg.avant or 168)
    local tr = util.TraceLine({ start = p + Vector(0, 0, 60), endpos = p - Vector(0, 0, 300), mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos or ply:GetPos()
end

function ENT:Think()
    local cfg, ctx = self.Cfg or {}, self.Ctx
    local ply = ctx and ctx.ply
    if self.Mort or not IsValid(ply) then self:Notifies() self:NextThink(CurTime()) return true end
    local dt = math.Clamp(CurTime() - (self.DernierT or CurTime()), 0, 0.2)
    self.DernierT = CurTime()

    local attaque = self.FinAttaque and CurTime() < self.FinAttaque

    local pos = self:GetPos()
    if not self.CibleT or CurTime() >= self.CibleT then
        self.CibleT = CurTime() + 0.2
        self.CibleC = self:Cible()
    end
    local cible = IsValid(self.CibleC) and self.CibleC or nil
    if cible and cible:IsPlayer() and not cible:Alive() then cible = nil end
    local approche = math.max((cfg.rot_rayon or 236) - 40, 60)
    local distCible = cible and Vector(cible:GetPos().x - pos.x, cible:GetPos().y - pos.y, 0):Length() or nil
    local marge = cfg.marge or 24
    local vmax = cfg.vitesse or 700
    local voulue, dir, reste = 0, nil, nil
    local libre = not attaque and CurTime() >= self.Impose
    if libre then
        -- une cible : il la chasse jusqu'a portee de morsure puis reste face a elle ; sinon il suit le lanceur
        local but = cible and cible:GetPos() or self:PointSuivi(ply)
        local d = but - pos
        d.z = 0
        reste = d:Length()
        if cible then reste = math.max(0, reste - approche + 10) end
        if self.EnMarche then
            if reste <= marge then self.EnMarche = false end
        elseif reste > MARGE_DEPART then
            self.EnMarche = true
        end
        if self.EnMarche and reste > 0 then
            dir = d:GetNormalized()
            -- freine a l'approche du but ; ralentit tant qu'il n'est pas tourne vers lui
            voulue = math.min(vmax, math.sqrt(2 * FREIN * reste))
            local ecart = math.abs(math.AngleDifference(self:GetAngles().y, dir:Angle().y))
            voulue = voulue * math.Clamp(1 - (ecart - 35) / 110, 0.3, 1)
            self.Dir = dir
        end
    end
    local v = self.Vit or 0
    if not libre then v = 0
    elseif voulue > v then v = math.min(voulue, v + ACCEL * dt)
    else v = math.max(voulue, v - FREIN * dt) end
    self.Vit = v

    if v > 1 and self.Dir then
        local pas = v * dt
        if reste then pas = math.min(pas, reste) end
        local np = pos + self.Dir * pas
        local tr = util.TraceLine({ start = np + Vector(0, 0, 60), endpos = np - Vector(0, 0, 300), mask = MASK_SOLID_BRUSHONLY })
        np = tr.Hit and tr.HitPos or np
        self:SetPos(np)
        local a = self:GetAngles()
        a.y = math.ApproachAngle(a.y, self.Dir:Angle().y, 360 * dt)
        self:SetAngles(Angle(0, a.y, 0))
    elseif libre then
        local a = self:GetAngles()
        local vise = cible and (cible:GetPos() - pos):Angle().y or ply:EyeAngles().y
        a.y = math.ApproachAngle(a.y, vise, 300 * dt)
        self:SetAngles(Angle(0, a.y, 0))
    end

    if CurTime() >= self.Impose then
        -- marche / attente : bascule tenue au moins TENUE_ETAT, course au rythme de la vitesse
        local voulu = v > 90 and "course" or "idle"
        if voulu ~= self.Etat and CurTime() >= (self.EtatJusqua or 0) then
            self:Jouer(voulu)
            self.EtatJusqua = CurTime() + TENUE_ETAT
        end
        if self.Etat == "course" then self:SetPlaybackRate(math.Clamp(v / vmax, 0.55, 1.15)) end
    end

    if not attaque and CurTime() >= self.ProchaineAttaque and CurTime() >= self.Impose then
        if cible and distCible and distCible <= approche + 30 then
            -- il se tourne vers sa cible avant de mordre (plus de pivot d'un coup)
            local voulu = (cible:GetPos() - self:GetPos()):Angle().y
            if math.abs(math.AngleDifference(self:GetAngles().y, voulu)) <= 20 then
                self:SetAngles(Angle(0, voulu, 0))
                local d = 2.3333
                self:Jouer("attaque", d)
                self.FinAttaque = CurTime() + d
                self.ProchaineAttaque = CurTime() + d + ((self.Cfg or {}).attente or 0.4)
                self.Vit, self.EnMarche = 0, false
                if self.SurAttaque then self.SurAttaque(self, cible) end
            end
        end
    end

    self:Notifies()
    self:NextThink(CurTime())
    return true
end

