-- oink.industries
-- lua source: addons/lp_artifice/lua/lp_artifice/cl_effets.lua
--[[-------------------------------------------------------------------------
    lp_artifice : effets (client) — comètes, éclats, éblouissement
    Chaque client refait le vol avec les mêmes règles que le serveur (gravité, freinage) ; l'éclat arrive du
    serveur (position exacte). Particules et lumières du jeu de base ; lumières limitées aux comètes proches.
---------------------------------------------------------------------------]]
local A = LPArtifice
local cfg = A.Config

local GLOW = "sprites/light_glow02_add"
local SPARK = "effects/spark"
local FUMEE = "particle/particle_smokegrenade"

local cometes = {}
local eblouissement = 0

local function couleur(i) return cfg.Couleurs[i] or cfg.Couleurs[1] end

net.Receive("LPArtifice.Comete", function()
    local id = net.ReadUInt(16)
    local pos, vel = net.ReadVector(), net.ReadVector()
    local col = net.ReadUInt(4)
    cometes[id] = { id = id, pos = pos, vel = vel, col = couleur(col), debut = CurTime(), emetteur = ParticleEmitter(pos) }
    sound.Play(cfg.Sons.Sifflet, pos, 80, math.random(165, 190), 0.35)
end)

local function particule(em, mat, pos, vel, vie, taille, fin, col, gravite, freinage)
    local p = em:Add(mat, pos)
    if not p then return end
    p:SetVelocity(vel)
    p:SetDieTime(vie)
    p:SetStartAlpha(255)
    p:SetEndAlpha(0)
    p:SetStartSize(taille)
    p:SetEndSize(fin)
    p:SetColor(col[1], col[2], col[3])
    p:SetGravity(Vector(0, 0, -(gravite or 0)))
    p:SetAirResistance(freinage or 0)
    p:SetRoll(math.Rand(0, 360))
    return p
end

local function eclat(pos, col)
    local em = ParticleEmitter(pos)
    if not em then return end
    local nb, vitesse, vie, taille = 45, 260, 1, 7
    for i = 1, nb do
        local dir = VectorRand():GetNormalized()
        particule(em, GLOW, pos, dir * vitesse * math.Rand(0.75, 1.05), vie * math.Rand(0.7, 1.2), taille, 0, col, 220, 90)
        if i % 3 == 0 then
            particule(em, SPARK, pos, dir * vitesse * math.Rand(0.5, 1.1), vie * 0.6, 3, 0, { 255, 240, 200 }, 300, 60)
        end
    end
    -- petit nuage de fumée qui reste
    for _ = 1, 3 do
        local p = particule(em, FUMEE, pos, VectorRand() * 30, 3, 25, 60, { 90, 90, 95 }, -4, 20)
        if p then p:SetStartAlpha(90) end
    end
    em:Finish()

    local l = DynamicLight(math.random(10000, 60000))
    if l then
        l.pos = pos
        l.r, l.g, l.b = col[1], col[2], col[3]
        l.brightness = 4
        l.size = 380
        l.decay = 1200
        l.dietime = CurTime() + 0.6
    end

    local sons = cfg.Sons
    sound.Play(sons.Eclats[math.random(#sons.Eclats)], pos, 95, math.random(125, 145), 0.8)

    -- éblouissement si l'éclat est tout près et visible
    local moi = LocalPlayer()
    if IsValid(moi) then
        local oeil = moi:EyePos()
        local d = oeil:Distance(pos)
        local r = cfg.Chandelle.RayonSonne
        if d < r then
            local tr = util.TraceLine({ start = oeil, endpos = pos, mask = MASK_SOLID_BRUSHONLY })
            if not tr.Hit then eblouissement = math.max(eblouissement, 1 - d / r) end
        end
    end
end

net.Receive("LPArtifice.Eclat", function()
    local id = net.ReadUInt(16)
    local pos = net.ReadVector()
    local col = couleur(net.ReadUInt(4))
    local c = cometes[id]
    if c then
        if c.emetteur then c.emetteur:Finish() end
        cometes[id] = nil
    end
    eclat(pos, col)
end)

-- vol des comètes (même calcul que le serveur) et traînée
hook.Add("Think", "LPArtifice.Cometes", function()
    if not next(cometes) then return end
    local dt, t = FrameTime(), CurTime()
    local oeil = EyePos()
    for id, c in pairs(cometes) do
        local r = cfg.Chandelle
        c.vel.z = c.vel.z - r.Gravite * dt
        c.vel = c.vel * math.max(0, 1 - r.Freinage * dt)
        c.pos = c.pos + c.vel * dt
        local em = c.emetteur
        if em then
            em:SetPos(c.pos)
            particule(em, GLOW, c.pos, VectorRand() * 8, 0.25, 5, 0, c.col, 0, 0)
            if math.random() < 0.5 then
                particule(em, SPARK, c.pos, -c.vel * 0.05 + VectorRand() * 25, 0.4, 2, 0, { 255, 220, 160 }, 250, 10)
            end
        end
        if c.pos:DistToSqr(oeil) < 2500 ^ 2 then
            local l = DynamicLight(40000 + id % 20000)
            if l then
                l.pos = c.pos
                l.r, l.g, l.b = c.col[1], c.col[2], c.col[3]
                l.brightness = 2
                l.size = 140
                l.decay = 2000
                l.dietime = t + 0.1
            end
        end
        -- sécurité : si l'éclat n'est jamais arrivé (hors de portée réseau), on termine nous-mêmes
        if t - c.debut > r.Duree + 1.5 then
            if em then em:Finish() end
            cometes[id] = nil
        end
    end
end)

hook.Add("HUDPaint", "LPArtifice.Eblouissement", function()
    if eblouissement <= 0.01 then return end
    surface.SetDrawColor(255, 250, 235, 230 * eblouissement)
    surface.DrawRect(0, 0, ScrW(), ScrH())
    eblouissement = math.max(0, eblouissement - FrameTime() * 1.6)
end)

---------------------------------------------------------------- étincelles de la mèche
function A.Meche(ent, pos)
    if not ent.LPArtEmetteur then ent.LPArtEmetteur = ParticleEmitter(pos) end
    local em = ent.LPArtEmetteur
    if not em then return end
    if (ent.LPArtMecheT or 0) > CurTime() then return end
    ent.LPArtMecheT = CurTime() + 0.03
    em:SetPos(pos)
    particule(em, SPARK, pos, VectorRand() * 45 + Vector(0, 0, 30), 0.35, 1.5, 0, { 255, 200, 120 }, 300, 20)
    particule(em, GLOW, pos, VectorRand() * 5, 0.12, 4, 0, { 255, 160, 80 }, 0, 0)
end
function A.FinMeche(ent)
    if ent.LPArtEmetteur then ent.LPArtEmetteur:Finish() ent.LPArtEmetteur = nil end
end

