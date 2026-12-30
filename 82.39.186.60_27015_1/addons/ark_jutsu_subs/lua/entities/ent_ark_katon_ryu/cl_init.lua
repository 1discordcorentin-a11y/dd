-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_katon_ryu/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Tous droits réservés.
-- ───────────────────────────────────────────────────────────────

-- Dragon de feu (client). Le corps suit le chemin de la tete (subjutsu/cl_katon_ryu.lua) ; il est fait de FEU :
-- peau de flammes additive qui defile, flammes qui s'arrachent du corps et montent, boules de feu, fumee sombre
-- au-dessus (le contraste), braises, aura, yeux brulants, lumiere qui eclaire le sol (ombres). Eruption du sol a
-- la sortie, explosion a l'impact, puis le corps s'engouffre dans le point d'impact.
include("shared.lua")

local R = ARK_KATON_RYU
local TEX = "slayn/arkaia/arkaia_katon_ryu/"

local function Additif(nom, tex)
    return CreateMaterial("ArkRyu_" .. nom, "UnlitGeneric", { ["$basetexture"] = tex, ["$additive"] = 1,
        ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1 })
end
local function Fondu(nom, tex)
    return CreateMaterial("ArkRyu_" .. nom, "UnlitGeneric", { ["$basetexture"] = tex, ["$translucent"] = 1,
        ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1 })
end
local FLAMMES = { Additif("Flamme1", TEX .. "fx_flamme1"), Additif("Flamme2", TEX .. "fx_flamme2"),
    Additif("Flamme3", TEX .. "fx_flamme3"), Additif("Flamme4", TEX .. "fx_flamme4") }
local BOULES = { Additif("Boule1", TEX .. "fx_boule1"), Additif("Boule2", TEX .. "fx_boule2"), Additif("Boule3", TEX .. "fx_boule3") }
local FUMEES = { Fondu("Fumee1", TEX .. "fx_fumee1"), Fondu("Fumee2", TEX .. "fx_fumee2") }
local LUEUR = Additif("Lueur", TEX .. "fx_lueur")
local SOL = Additif("Sol", TEX .. "fx_sol")
local ONDE = Additif("Onde", TEX .. "fx_onde")
local ETINCELLE = Material("effects/spark")
local FEU = Material(TEX .. "arkaia_katon_ryu_feu")          -- 2e couche de la peau : flammes additives
local DEBRIS = { Material("effects/fleck_cement1"), Material("effects/fleck_cement2") }

local HAUT = Vector(0, 0, 1)
local rand, sin, cos, Clamp = math.Rand, math.sin, math.cos, math.Clamp

--- Rayon du corps (u) a l'abscisse `s` du modele : demi-epaisseur, effilee vers le bout de la queue.
local function Rayon(s, F)
    local th = (s <= F.fin_tete) and F.tete or ((s >= F.debut_corps) and F.epaisseur
        or Lerp((s - F.fin_tete) / (F.debut_corps - F.fin_tete), F.tete, F.epaisseur))
    local bout = (s > 950) and (1 - 0.78 * Clamp((s - 950) / 497, 0, 1)) or 1
    return 40 * th * bout
end

--- Point du corps : abscisse du modele -> position (sur la surface ou dedans), normale sortante, rayon.
local function PointCorps(V, s, dedans)
    local F = V.forme
    local L = R.Abscisse(s, F) - V.consomme
    if L < 0 then return nil end
    local C, T, N, B = V.ch:Repere(L)
    local r = Rayon(s, F)
    local a = rand(0, 6.2832)
    local o = B * cos(a) + N * sin(a)
    return C + o * (r * rand(dedans or 0.55, 1.0)), o, r, T
end

--- Sous le sol, pres du trou : rien a emettre (le corps est encore enterre).
local function Enterre(V, p)
    if p.z > V.sol.z - 12 then return false end
    local dx, dy = p.x - V.sol.x, p.y - V.sol.y
    return dx * dx + dy * dy < 160000
end

function ENT:Demarrer()
    local sol = self:GetSol()
    if sol:IsZero() or not R.Chemin then return end
    local avant = Angle(0, self:GetYaw(), 0):Forward()
    local V = { sol = sol, avant = avant, forme = R.FORME, consomme = 0, ne = self:GetNe() }
    V.L = R.LongueurCorps(V.forme)
    V.ch = R.Chemin.Nouveau(sol, avant, V.L + 200)
    V.ch:Avancer(self:GetPos())
    V.csm = R.CreerModele(V.ch, V.forme)
    if not IsValid(V.csm) then return end
    V.em = ParticleEmitter(sol, false)
    V.solGrille = R.Sol.Grille(sol, 380)
    V.acc = {}
    -- os utiles (une fois)
    local I = R.InfosOs(V.csm)
    V.yeux, V.criniere = {}, {}
    for i = 0, I.nb - 1 do
        local n = I.nom[i]
        if n == "eyelid_l" or n == "eyelid_r" then V.yeux[#V.yeux + 1] = i
        elseif n == "jaw" then V.jaw = i
        elseif n == "head" then V.tete = i
        elseif (n:find("Fur", 1, true) and (n:find("_02", 1, true) or n:find("_03", 1, true)))
            or n:find("toe", 1, true) and n:find("_03", 1, true) then V.criniere[#V.criniere + 1] = i end
    end
    self.V = V
    self:Eruption(V)
    return V
end

--- Nombre de particules a emettre cette image pour un debit (par seconde) : accumulateur par nom.
local function Debit(V, nom, parSec, dt)
    local a = (V.acc[nom] or 0) + parSec * dt
    local n = math.floor(a)
    V.acc[nom] = a - n
    return n
end

local function Flamme(em, p, vel, taille, vie, coul)
    if not IsValid(em) then return end
    local pt = em:Add(FLAMMES[math.random(4)], p)
    if not pt then return end
    pt:SetVelocity(vel)
    pt:SetDieTime(vie)
    pt:SetStartAlpha(coul and coul.a or 190)
    pt:SetEndAlpha(0)
    pt:SetStartSize(taille)
    pt:SetEndSize(taille * 0.35)
    pt:SetRoll(rand(-0.25, 0.25))
    pt:SetRollDelta(rand(-0.6, 0.6))
    pt:SetColor(coul and coul.r or 255, coul and coul.g or 165, coul and coul.b or 90)
    pt:SetGravity(Vector(0, 0, 280))
    pt:SetAirResistance(45)
    return pt
end

local function Boule(em, p, vel, t0, t1, vie, r, g, b, a)
    if not IsValid(em) then return end
    local pt = em:Add(BOULES[math.random(3)], p)
    if not pt then return end
    pt:SetVelocity(vel)
    pt:SetDieTime(vie)
    pt:SetStartAlpha(a or 170)
    pt:SetEndAlpha(0)
    pt:SetStartSize(t0)
    pt:SetEndSize(t1)
    pt:SetRoll(rand(0, 6.28))
    pt:SetRollDelta(rand(-1.2, 1.2))
    pt:SetColor(r or 255, g or 150, b or 60)
    pt:SetGravity(Vector(0, 0, 160))
    pt:SetAirResistance(70)
    return pt
end

local function Fumee(em, p, vel, t0, t1, vie, a, gris)
    if not IsValid(em) then return end
    local pt = em:Add(FUMEES[math.random(2)], p)
    if not pt then return end
    pt:SetVelocity(vel)
    pt:SetDieTime(vie)
    pt:SetStartAlpha(a or 120)
    pt:SetEndAlpha(0)
    pt:SetStartSize(t0)
    pt:SetEndSize(t1)
    pt:SetRoll(rand(0, 6.28))
    pt:SetRollDelta(rand(-0.4, 0.4))
    gris = gris or 38
    pt:SetColor(gris, gris * 0.85, gris * 0.75)
    pt:SetGravity(Vector(0, 0, 45))
    pt:SetAirResistance(25)
    return pt
end

local function Braise(em, p, vel, vie)
    if not IsValid(em) then return end
    local pt = em:Add(ETINCELLE, p)
    if not pt then return end
    pt:SetVelocity(vel)
    pt:SetDieTime(vie)
    pt:SetStartAlpha(255)
    pt:SetEndAlpha(0)
    pt:SetStartSize(rand(2.5, 4.5))
    pt:SetEndSize(0.5)
    pt:SetStartLength(rand(18, 40))
    pt:SetEndLength(4)
    pt:SetColor(255, rand(150, 210), 80)
    pt:SetGravity(Vector(0, 0, 90))
    pt:SetAirResistance(70)
    return pt
end

--- Le sol se fend et crache le dragon : boules de feu, pierres, poussiere en anneau.
function ENT:Eruption(V)
    local em, sol = V.em, V.sol
    if not IsValid(em) then return end
    for _ = 1, 22 do
        local a = rand(0, 6.28)
        local d = Vector(cos(a), sin(a), 0)
        Boule(em, sol + d * rand(0, 120) + Vector(0, 0, rand(0, 40)), d * rand(80, 260) + HAUT * rand(300, 750),
            rand(80, 120), rand(200, 280), rand(0.6, 1.1), 255, rand(150, 185), 70, 110)
    end
    for _ = 1, 36 do
        local a = rand(0, 6.28)
        local d = Vector(cos(a), sin(a), 0)
        local pt = em:Add(DEBRIS[math.random(2)], sol + d * rand(20, 140) + Vector(0, 0, 10))
        if pt then
            pt:SetVelocity(d * rand(150, 420) + HAUT * rand(420, 900))
            pt:SetDieTime(rand(1.8, 2.8))
            pt:SetStartAlpha(255) pt:SetEndAlpha(0)
            local t = rand(5, 13)
            pt:SetStartSize(t) pt:SetEndSize(t)
            pt:SetRoll(rand(0, 6.28)) pt:SetRollDelta(rand(-6, 6))
            pt:SetColor(80, 66, 58)
            pt:SetGravity(Vector(0, 0, -900))
            pt:SetCollide(true) pt:SetBounce(0.25)
        end
    end
    for _ = 1, 18 do
        local a = rand(0, 6.28)
        local d = Vector(cos(a), sin(a), 0)
        Fumee(em, sol + d * 90 + Vector(0, 0, 20), d * rand(240, 420) + HAUT * rand(20, 80), 110, rand(320, 460),
            rand(1.8, 3.0), 170, 70)
    end
end

--- L'explosion de l'impact (une fois).
function ENT:Explosion(V, p)
    local em = V.em
    for _ = 1, 80 do
        local d = VectorRand()
        d.z = math.abs(d.z) * 0.8 + 0.2
        d:Normalize()
        Boule(em, p + d * rand(0, 60), d * rand(300, 1000), rand(100, 150), rand(240, 360), rand(0.6, 1.2),
            255, rand(110, 150), rand(30, 60), 160)
    end
    for _ = 1, 40 do
        Flamme(em, p + VectorRand() * 90, VectorRand() * 260 + HAUT * rand(300, 700), rand(150, 230), rand(0.5, 0.9))
    end
    for _ = 1, 22 do
        local d = VectorRand()
        d.z = math.abs(d.z)
        Fumee(em, p + d * 120, d * rand(150, 420) + HAUT * rand(120, 300), rand(180, 260), rand(520, 760),
            rand(2.4, 3.8), 150, 34)
    end
    for _ = 1, 160 do
        local d = VectorRand()
        d.z = math.abs(d.z) * 0.7 + 0.3
        Braise(em, p, d * rand(400, 1300), rand(0.9, 2.0))
    end
    local tr = util.TraceLine({ start = p + Vector(0, 0, 60), endpos = p - Vector(0, 0, 400), mask = MASK_SOLID_BRUSHONLY })
    V.impactSol = tr.Hit and tr.HitPos or p
    V.impactGrille = R.Sol.Grille(V.impactSol, 950)
    V.impactT = CurTime()
    V.impactP = p
end

function ENT:Emettre(V, now, dt)
    local em = V.em
    local F = V.forme
    local loin = EyePos():DistToSqr(self:GetPos()) > 4500 * 4500
    local q = loin and 0.45 or 1
    local fin = self:GetFin()
    -- flammes du corps : partout le long du corps (plus denses au cou et au dos)
    for _ = 1, Debit(V, "flamme", 300 * q, dt) do
        local s = rand(0, 1) ^ 1.25 * R.LONG_MODELE
        local p, o, r, T = PointCorps(V, s, 0.75)
        if p and not Enterre(V, p) then
            Flamme(em, p, o * rand(40, 100) + HAUT * rand(110, 220), r * rand(0.6, 1.0), rand(0.3, 0.55))
        end
    end
    -- boules de feu : le volume du corps
    for _ = 1, Debit(V, "boule", 80 * q, dt) do
        local s = rand(0, 1) ^ 1.15 * R.LONG_MODELE
        local p, o, r = PointCorps(V, s, 0.6)
        if p and not Enterre(V, p) then
            Boule(em, p, o * rand(30, 70) + HAUT * rand(60, 140), r * rand(0.7, 0.9), r * rand(1.3, 1.7),
                rand(0.4, 0.7), 255, rand(150, 180), rand(60, 85), 100)
        end
    end
    -- fumee sombre au-dessus du corps
    for _ = 1, Debit(V, "fumee", 34 * q, dt) do
        local s = rand(0.15, 1) * R.LONG_MODELE
        local p, o, r = PointCorps(V, s, 0.8)
        if p and not Enterre(V, p) then
            Fumee(em, p + HAUT * r * 0.6, HAUT * rand(60, 150) + o * 30, r * 1.2, r * rand(3.2, 4.2), rand(1.8, 2.8), 115)
        end
    end
    -- braises
    for _ = 1, Debit(V, "braise", 110 * q, dt) do
        local s = rand(0, 1) * R.LONG_MODELE
        local p, o = PointCorps(V, s, 0.9)
        if p and not Enterre(V, p) then Braise(em, p, o * rand(150, 420) + HAUT * rand(100, 300), rand(0.8, 1.7)) end
    end
    -- criniere et griffes : petites flammes vives aux pointes
    local osv = V.csm.ArkRyu.os
    for _ = 1, Debit(V, "criniere", 120 * q, dt) do
        local i = V.criniere[math.random(#V.criniere)]
        local p = i and osv[i]
        if p and not Enterre(V, p) then Flamme(em, p, HAUT * rand(150, 260) + VectorRand() * 40, rand(55, 95), rand(0.25, 0.45)) end
    end
    -- souffle : la gueule crache du feu pendant qu'il se dresse et qu'il charge
    if fin == 0 and V.jaw and osv[V.jaw] and osv[V.tete] and now - V.ne > 0.6 then
        local dir = (osv[V.jaw] - osv[V.tete]):GetNormalized()
        local _, Ttete = V.ch:Repere(0)
        dir = (dir + Ttete * 2):GetNormalized()
        for _ = 1, Debit(V, "souffle", 110 * q, dt) do
            Flamme(em, osv[V.jaw] + dir * 40, dir * rand(500, 900) + VectorRand() * 90, rand(70, 130), rand(0.22, 0.38),
                { r = 255, g = 230, b = 190, a = 255 })
        end
    end
    -- l'impact : le corps s'y engouffre en geyser de feu
    if fin > 0 and V.impactP and V.consomme < V.L then
        for _ = 1, Debit(V, "geyser", 260 * q, dt) do
            Flamme(em, V.impactP + VectorRand() * 80, VectorRand() * 200 + HAUT * rand(350, 800), rand(140, 220), rand(0.4, 0.8))
        end
        for _ = 1, Debit(V, "geyserb", 60 * q, dt) do
            local d = VectorRand() d.z = math.abs(d.z)
            Boule(em, V.impactP, d * rand(200, 600) + HAUT * 200, 120, 330, rand(0.6, 1.0), 255, 150, 60, 170)
        end
    end
end

local function Lumiere(id, p, r, g, b, eclat, taille, now)
    local dl = DynamicLight(id)
    if not dl then return end
    dl.pos = p
    dl.r, dl.g, dl.b = r, g, b
    dl.brightness = eclat
    dl.size = taille
    dl.decay = taille * 4
    dl.dietime = now + 0.12
    dl.nomodel = false
end

function ENT:Lumieres(V, now)
    local id = self:EntIndex() * 8
    local fin = self:GetFin()
    local tete = V.ch.tete
    local fl = 0.85 + 0.15 * sin(now * 31) * sin(now * 17)
    if V.consomme < V.L then
        Lumiere(id, tete, 255, 140, 50, 5.5 * fl, 1300, now)
        local milieu = PointCorps(V, R.LONG_MODELE * 0.45, 0)
        if milieu then Lumiere(id + 1, milieu, 255, 120, 40, 4 * fl, 1100, now) end
    end
    local age = now - V.ne
    if age < 3.5 then Lumiere(id + 2, V.sol + Vector(0, 0, 40), 255, 110, 30, 6 * Clamp(1 - (age - 1.5) / 2, 0, 1), 900, now) end
    if V.impactT then
        local k = now - V.impactT
        Lumiere(id + 3, V.impactP + Vector(0, 0, 90), 255, 140, 50, 4 * Clamp(1 - k / 1.2, 0, 1) + 2 * Clamp(1 - (k - 1) / 3, 0, 1), 1700, now)
    end
    -- la lumiere qui eclaire le sol sous le dragon, avec les ombres des arbres
    if not IsValid(V.pt) then
        V.pt = ProjectedTexture()
        if IsValid(V.pt) then
            V.pt:SetTexture("effects/flashlight/soft")
            V.pt:SetEnableShadows(true)
            V.pt:SetFOV(165)
            V.pt:SetNearZ(30)
            V.pt:SetColor(Color(255, 150, 70))
        end
    end
    if IsValid(V.pt) then
        local src = (fin > 0 and V.impactP or tete) + Vector(0, 0, 420)
        V.pt:SetPos(src)
        V.pt:SetAngles(Angle(90, 0, 0))
        V.pt:SetFarZ(2600)
        local imp = V.impactT and Clamp(1 - (now - V.impactT) / 1.4, 0, 1) or 0
        local vie = Clamp((V.L - V.consomme) / 600, 0, 1)
        V.pt:SetBrightness((4.5 * fl) * vie + 6 * imp)
        V.pt:Update()
    end
end

function ENT:Think()
    local V = self.V or (CurTime() >= (self.ArkRyuEssai or 0) and self:Demarrer())
    if not V then return end
    -- 26/11/2026 : chez un client a court de ressources, le modele peut disparaitre (ArkRyu nil) et ParticleEmitter
    -- rendre NULL (« Tried to use a NULL CLuaEmitter ») : on repart proprement au lieu d'une erreur a chaque image.
    if not IsValid(V.csm) or not V.csm.ArkRyu then
        if IsValid(V.em) then V.em:Finish() end
        if IsValid(V.csm) then V.csm:Remove() end
        self.V = nil
        self.ArkRyuEssai = CurTime() + 1
        return
    end
    if not IsValid(V.em) and CurTime() >= (V.emEssai or 0) then
        V.emEssai = CurTime() + 1
        V.em = ParticleEmitter(V.sol, false)
    end
    local now = CurTime()
    local fin = self:GetFin()
    if fin == 0 then
        V.ch:Avancer(self:GetPos())
    elseif not V.impactT then
        V.ch:Avancer(self:GetPos())
        self:Explosion(V, self:GetPos())
    end
    V.consomme = fin > 0 and (now - fin) * (R.ENGLOUTIT or 1700) or 0
    V.csm.ArkRyu.consomme = V.consomme
    self:Emettre(V, now, FrameTime())
    self:Lumieres(V, now)
    -- boite de rendu : tout le chemin du corps
    local ch = V.ch
    local mi, ma = Vector(ch.tete), Vector(ch.tete)
    for i = ch.n, 1, -8 do
        if ch.D[i] > V.L + 300 then break end
        local p = ch.P[i]
        mi.x, mi.y, mi.z = math.min(mi.x, p.x), math.min(mi.y, p.y), math.min(mi.z, p.z)
        ma.x, ma.y, ma.z = math.max(ma.x, p.x), math.max(ma.y, p.y), math.max(ma.z, p.z)
    end
    self:SetRenderBoundsWS(mi - Vector(500, 500, 500), ma + Vector(500, 500, 500))
end

function ENT:DrawTranslucent()
    local V = self.V
    if not V or not IsValid(V.csm) or not V.csm.ArkRyu then return end
    local now = CurTime()
    -- le trou de la sortie : sol fendu et embrase
    local age = now - V.ne
    if age < 6 then
        local a = 255 * Clamp(age / 0.25, 0, 1) * Clamp(1 - (age - 3.5) / 2.5, 0, 1)
        render.SetMaterial(SOL)
        R.Sol.Dessiner(V.solGrille, age * 0.08, 1, 255, 200, 160, a, 3)
    end
    -- le corps
    if V.consomme < V.L then
        R.PreparerModele(V.csm, now)
        V.csm:DrawModel()                       -- couche 1 : base orangee translucide (la silhouette)
        render.MaterialOverride(FEU)
        V.csm:DrawModel()                       -- couche 2 : flammes additives qui defilent
        render.MaterialOverride()
        render.SetMaterial(LUEUR)
        local fl = 0.9 + 0.1 * sin(now * 23)
        -- les yeux
        local osv = V.csm.ArkRyu.os
        for _, i in ipairs(V.yeux) do
            local p = osv[i]
            if p then
                render.DrawSprite(p, 64, 64, Color(255, 245, 210, 255))
                render.DrawSprite(p, 150 * fl, 150 * fl, Color(255, 185, 80, 80))
            end
        end
        if V.tete and osv[V.tete] then render.DrawSprite(osv[V.tete], 260 * fl, 260 * fl, Color(255, 150, 50, 28)) end
    end
    -- l'impact : onde de choc et sol embrase
    if V.impactT then
        local k = now - V.impactT
        if k < 0.9 then
            render.SetMaterial(ONDE)
            R.Sol.Dessiner(V.impactGrille, 0, 0.15 + 0.85 * (k / 0.9) ^ 0.6, 255, 220, 180, 255 * (1 - k / 0.9), 6)
        end
        if k < 7 then
            render.SetMaterial(SOL)
            R.Sol.Dessiner(V.impactGrille, k * 0.05, 0.55, 255, 190, 150, 255 * Clamp(k / 0.2, 0, 1) * Clamp(1 - (k - 4) / 3, 0, 1), 4)
        end
    end
end

function ENT:OnRemove()
    local V = self.V
    if not V then return end
    if IsValid(V.csm) then V.csm:Remove() end
    if IsValid(V.pt) then V.pt:Remove() end
    if IsValid(V.em) then V.em:Finish() end
end

