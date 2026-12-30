-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_raiton_pluie.lua
-- Raiton (Arkaia) : orage et pluie de pics du rang B (Eclair de foudre). Invisible. Aucun dessin en Lua : le client cree les systemes du PCF
-- et pose leurs points de controle (ecart signale : le PCF ne place pas seul plusieurs cordes a des endroits differents).
-- v1 : clip Kakashi, colonnes autour de la cible, arcs au sol a chaque pied.
-- v2-v3 (user) : nuage d'orage, flash devant l'oeil (sprite du PCF), 5 s de pics, finale, rayon 520 u.
-- v5 (user) : types d'eclairs differents, obliques ; v6 (user) : moins d'eclairs (32), ombre au sol.
-- v8 (user) : centre, un a la fois, 5 formes calmes (voir constantes).
-- v7 (user, 08/11) : « plusieurs formes d'electricite » : 8 formes de pics, jamais la meme deux fois de suite (droit, zigzag, ruban, fourchu,
-- double, arborescent, arc sol-sol, dedoublement au sol) ; en plus : toiles d'eclairs sous le nuage, longs eclairs nuage-a-nuage, decharges crepitantes.
-- Tirage identique sur le serveur et les clients : graine envoyee par le serveur, generateur propre (pas math.random).

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Pluie de foudre"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

local PCF = "arkaia_raiton_eclair_fx"
local N_COL = 20            -- v8 (user : « ca en envoie trop d'un coup ») : un a la fois (deux au plus), toutes les 0,25 s
local DUREE = 5.0           -- « dure 5 secondes », de la 1re frappe a la finale
local RYTHME = 1.0          -- v8 : rythme regulier
local N_FINALE = 9          -- finale plus forte
local NUAGE = 1300          -- v10 (user : « le nuage [...] colle au joueur ») : orage bien plus haut
local HAUT = 1350           -- v10 : eclairs longs, de la nappe au sol
local RAYON = 520           -- rayon d'action (degats)
local RAYON_PICS = 310      -- v8 (user : « que ca reste assez centre ») : 60 % du rayon
local OBLIQUE = 150         -- v8 : obliques plus sages (restent dans la zone)
local N_FORMES = 5          -- v8 : droit, zigzag, ruban, fourchu court, double (plus d'arbre, d'arc ni de dedoublement)
local N_CIEL = 10           -- longs eclairs nuage-a-nuage (dans la nappe)
local N_TOILE = 0           -- v8 : toiles retirees (« trop de partout »)
local N_DECH = 12           -- v8 : quelques decharges, pres du centre
local AVANCE_NUAGE = 0.5    -- le nuage se forme avant les frappes
ENT.DUREE = DUREE

local function Tirage(graine)
    local s = graine % 2147483647
    if s <= 0 then s = s + 2147483646 end
    local function r()
        s = (s * 16807) % 2147483647
        return (s - 1) / 2147483646
    end
    local t, prec = {}, -1
    -- v11 (user : « ca se voit trop le loop ») : intervalles aleatoires 0,15-0,6 s avec courtes pauses, remis a l'echelle sur DUREE
    local ecarts, somme = {}, 0
    for i = 1, N_COL do
        local g = 0.15 + r() * 0.45
        if r() < 0.15 then g = g + 0.25 + r() * 0.2 end
        ecarts[i] = g
        somme = somme + g
    end
    local tc, px, py = 0, 1e9, 1e9
    for i = 1, N_COL do
        local a, d = r() * math.pi * 2, math.sqrt(r()) * RAYON_PICS * (0.85 + 0.3 * r())      -- v8 : centre, contour irregulier
        for _ = 1, 6 do      -- v11 : jamais deux fois au meme endroit de suite
            if (math.cos(a) * d - px) ^ 2 + (math.sin(a) * d - py) ^ 2 >= 160 * 160 then break end
            a, d = r() * math.pi * 2, math.sqrt(r()) * RAYON_PICS * (0.85 + 0.3 * r())
        end
        px, py = math.cos(a) * d, math.sin(a) * d
        local b = r() * math.pi * 2
        local f = math.floor(r() * (N_FORMES - 1))
        if f >= prec then f = f + 1 end      -- jamais la meme forme deux fois de suite
        prec = f
        local br = {}
        for k = 1, 4 do br[k] = { a = r() * math.pi * 2, d = 80 + r() * 120 } end      -- v8 : branches courtes
        t[i] = { dt = tc / somme * DUREE, x = px, y = py, hz = (r() - 0.5) * 220,
                 forme = f, ox = math.cos(b) * OBLIQUE * r(), oy = math.sin(b) * OBLIQUE * r(), br = br, h = 280 + r() * 260 }
        tc = tc + ecarts[i]
    end
    for j = 1, N_FINALE do
        local a = (j - 1) / (N_FINALE - 1) * math.pi * 2 + r() * 0.3
        local d = (j == 1) and 0 or RAYON_PICS * (0.45 + r() * 0.35)
        t[#t + 1] = { dt = DUREE + 0.03 * r(), x = math.cos(a) * d, y = math.sin(a) * d, fort = true, forme = 0, ox = 0, oy = 0, br = {}, h = 0 }
    end
    local ciel = {}
    for k = 1, N_CIEL do
        local a, d = r() * math.pi * 2, math.sqrt(r()) * 600
        local b, l = r() * math.pi * 2, 700 + r() * 700
        ciel[k] = { dt = -0.2 + (k - 1) / N_CIEL * 5.6 + r() * 0.1, x = math.cos(a) * d, y = math.sin(a) * d, z = -230 + r() * 110,
                    dx = math.cos(b) * l, dy = math.sin(b) * l, dz = -60 + r() * 120 }
    end
    local toile = {}
    for k = 1, N_TOILE do
        local a, d = r() * math.pi * 2, math.sqrt(r()) * 500
        local fils = {}
        for m = 1, 6 do fils[m] = { a = (m - 1) / 6 * math.pi * 2 + r() * 0.6, l = 300 + r() * 320, dz = -30 - r() * 90 } end
        toile[k] = { dt = 0.1 + (k - 1) / N_TOILE * 5.3 + r() * 0.15, x = math.cos(a) * d, y = math.sin(a) * d, fils = fils }
    end
    local dech = {}
    for k = 1, N_DECH do
        local a, d = r() * math.pi * 2, math.sqrt(r()) * (RAYON_PICS + 60)
        local b = r() * math.pi * 2
        dech[k] = { dt = r() * 5.4, x = math.cos(a) * d, y = math.sin(a) * d, h = 50 + r() * 110, ox = math.cos(b) * 70 * r(), oy = math.sin(b) * 70 * r() }
    end
    table.sort(dech, function(p, q) return p.dt < q.dt end)
    return t, ciel, toile, dech
end
ENT.Tirage = Tirage

if CLIENT then
    -- 18/12 (regle de Slayn du 06/12, l'ecran ne change que dans la zone) : flash devant l'oeil seulement a 2 200 u au plus de l'eclair
    local PORTEE_FLASH = 2200
    function ENT:Draw() end

    local function Sol(p)
        local tr = util.TraceLine({ start = p + Vector(0, 0, 120), endpos = p - Vector(0, 0, 240), mask = MASK_SOLID_BRUSHONLY })
        return tr.Hit and tr.HitPos or p
    end

    local function Creer(nom, pos, cp2)
        local p = CreateParticleSystemNoEntity(PCF .. "_" .. nom, pos, angle_zero)
        if not (p and p:IsValid()) then return nil end
        p:SetControlPoint(0, pos)
        p:SetControlPoint(1, Vector(1, 0, 0))
        if cp2 then p:SetControlPoint(2, cp2) end
        return p
    end

    function ENT:Ajouter(p) if p then self.ps[#self.ps + 1] = p end end

    function ENT:Branche(depuis, pied, impact)
        self:Ajouter(Creer("colonne_fine", depuis, pied))
        if impact then self:Ajouter(Creer("impact", pied + Vector(0, 0, 30))) end
    end

    -- v7 : 8 formes de pics
    function ENT:Pic(c, sol)
        local haut = sol + Vector(c.ox, c.oy, HAUT + (c.hz or 0))      -- v11 : hauteur de depart variable
        if c.fort then self:Ajouter(Creer("colonne_forte", haut, sol)) return end
        local f = c.forme
        if f == 0 then                                   -- droit
            self:Ajouter(Creer("colonne", haut, sol))
        elseif f == 1 then                               -- zigzag marque
            self:Ajouter(Creer("colonne_zz", haut, sol))
        elseif f == 2 then                               -- ruban ondulant
            self:Ajouter(Creer("colonne_ruban", haut, sol))
        elseif f == 3 then                               -- fourchu : une branche vers un 2e impact
            self:Ajouter(Creer("colonne_zz", haut, sol))
            local b = c.br[1]
            self:Branche(LerpVector(0.45, sol, haut), Sol(sol + Vector(math.cos(b.a) * b.d, math.sin(b.a) * b.d, 0)), true)
        elseif f == 4 then                               -- double : deux traits presque paralleles
            self:Ajouter(Creer("colonne", haut, sol))
            local d = Vector(math.cos(c.br[1].a) * 46, math.sin(c.br[1].a) * 46, 0)
            self:Ajouter(Creer("colonne_fine", haut + d * 1.6, sol + d))
        elseif f == 5 then                               -- arborescent : 4 branches a plusieurs hauteurs
            self:Ajouter(Creer("colonne_zz", haut, sol))
            for k, b in ipairs(c.br) do
                self:Branche(LerpVector(0.25 + 0.15 * k, sol, haut), Sol(sol + Vector(math.cos(b.a) * b.d, math.sin(b.a) * b.d, 0)), k <= 2)
            end
        elseif f == 6 then                               -- arc sol-sol : monte puis redescend
            local b = c.br[1]
            local pied2 = Sol(sol + Vector(math.cos(b.a) * (b.d + 180), math.sin(b.a) * (b.d + 180), 0))
            local sommet = LerpVector(0.5, sol, pied2) + Vector(0, 0, c.h)
            self:Ajouter(Creer("colonne_onde", sommet, sol))
            self:Ajouter(Creer("colonne_onde", sommet, pied2))
            self:Ajouter(Creer("impact", pied2 + Vector(0, 0, 30)))
        else                                             -- dedoublement : se divise juste avant le sol
            local p = sol + Vector(0, 0, 220)
            self:Ajouter(Creer("colonne", haut, p))
            for k = 1, 3 do
                local b = c.br[k]
                self:Branche(p, Sol(sol + Vector(math.cos(b.a) * b.d * 0.5, math.sin(b.a) * b.d * 0.5, 0)), false)
            end
        end
    end

    function ENT:Think()
        local debut = self:GetNWFloat("ArkDebut", 0)
        if debut <= 0 then return end
        if not self.liste then
            self.liste, self.ciel, self.toile, self.dech = Tirage(self:GetNWInt("ArkGraine", 1))
            self.faits, self.faits_ciel, self.faits_toile, self.faits_dech = 0, 0, 0, 0
            self.ps = {}
        end
        local centre = self:GetNWVector("ArkCentre")
        local u = CurTime() - debut
        if not self.orage and u >= -AVANCE_NUAGE then
            self.orage = true
            self:Ajouter(Creer("orage", centre + Vector(0, 0, NUAGE)))
            self:Ajouter(Creer("ombre", Sol(centre)))
        end
        while self.faits_ciel < #self.ciel and u >= self.ciel[self.faits_ciel + 1].dt do      -- longs eclairs nuage-a-nuage
            self.faits_ciel = self.faits_ciel + 1
            local k = self.ciel[self.faits_ciel]
            local a = centre + Vector(k.x, k.y, NUAGE + k.z)
            self:Ajouter(Creer("nuage_eclair", a, a + Vector(k.dx, k.dy, k.dz)))
        end
        while self.faits_toile < #self.toile and u >= self.toile[self.faits_toile + 1].dt do  -- toile d'eclairs sous le nuage
            self.faits_toile = self.faits_toile + 1
            local k = self.toile[self.faits_toile]
            local o = centre + Vector(k.x, k.y, NUAGE - 200)
            for _, fl in ipairs(k.fils) do
                self:Ajouter(Creer("nuage_eclair", o, o + Vector(math.cos(fl.a) * fl.l, math.sin(fl.a) * fl.l, fl.dz)))
            end
        end
        while self.faits_dech < #self.dech and u >= self.dech[self.faits_dech + 1].dt do      -- decharges crepitantes au sol
            self.faits_dech = self.faits_dech + 1
            local k = self.dech[self.faits_dech]
            local p = Sol(centre + Vector(k.x, k.y, 0))
            self:Ajouter(Creer("decharge", p + Vector(k.ox, k.oy, k.h), p))
        end
        while self.faits < #self.liste and u >= self.liste[self.faits + 1].dt do
            self.faits = self.faits + 1
            local c = self.liste[self.faits]
            local sol = Sol(centre + Vector(c.x, c.y, 0))
            self:Pic(c, sol)
            self:Ajouter(Creer(c.fort and "impact_fort" or "impact", sol + Vector(0, 0, 30)))      -- boule qui implose puis explose
            self:Ajouter(Creer("sol", sol))
            if (c.fort or self.faits % 2 == 0) and EyePos():DistToSqr(sol) <= PORTEE_FLASH * PORTEE_FLASH then
                self:Ajouter(Creer("flash", EyePos() + EyeAngles():Forward() * 20))      -- flash bleute : sprite du PCF devant l'oeil
            end
        end
        self:SetNextClientThink(CurTime())
        return true
    end

    function ENT:OnRemove()
        for _, p in pairs(self.ps or {}) do if p and p:IsValid() then p:StopEmission() end end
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

-- debut = instant des premiers pics ; le nuage apparait AVANCE_NUAGE plus tot
function ENT:Lancer(centre, debut, graine)
    self:SetNWVector("ArkCentre", centre)
    self:SetNWInt("ArkGraine", graine)
    self:SetNWFloat("ArkDebut", debut)
end

