-- oink.industries
-- lua source: addons/lp_meteo/lua/lp_meteo/cl_pluie.lua
--[[-------------------------------------------------------------------------
    lp_meteo : pluie, neige (1.5.0), sons, tonnerre (client)
    Coût maîtrisé :
    - Gouttes seulement autour du joueur (Config.PluieRayon), nombre par seconde selon la qualité
      choisie (lp_meteo_qualite 0-3) et l'intensité ; durée de vie calculée (pas de collision).
    - Pas de trace par goutte : une grille de cases (≈ 95 u) fixée au monde mémorise pour chaque case
      « ciel au-dessus ? » et la hauteur du sol ; 3 cases revérifiées par image au plus.
    - À l'abri (trace vers le haut 3 fois par seconde) : son atténué, pas de gouttes sous le toit.
    - Rien du tout quand il ne pleut pas (sons coupés en fondu).
---------------------------------------------------------------------------]]
local cfg = LPMeteo.Config
local E = LPMeteo.Etat
local random, floor, min, max = math.random, math.floor, math.min, math.max
local cvQualite = GetConVar("lp_meteo_qualite") or CreateClientConVar("lp_meteo_qualite", "2", true, false)
-- 1.3.1 (17/11) : volume des sons de la météo choisi par chaque joueur (menu C ou « lp_meteo_volume 0-100 »)
local cvVolume = GetConVar("lp_meteo_volume") or CreateClientConVar("lp_meteo_volume", "100", true, false, "", 0, 100)
local function volumeJoueur() return math.Clamp(cvVolume:GetFloat(), 0, 100) / 100 end

---------------------------------------------------------------- sons disponibles
local function premierSon(liste)
    for _, s in ipairs(liste or {}) do if file.Exists("sound/" .. s, "GAME") then return s end end
end
local SON_PLUIE, SON_VENT
local TONNERRES = {}
-- 1.5.0 : chargés au premier besoin (pas d'InitPostEntity : un addon du serveur le bloque parfois)
local sonsCharges = false
local function chargerSons()
    if sonsCharges then return end
    sonsCharges = true
    SON_PLUIE = premierSon(cfg.Sons.pluie)
    SON_VENT = premierSon(cfg.Sons.vent)
    for _, s in ipairs(cfg.Sons.tonnerre) do if file.Exists("sound/" .. s, "GAME") then TONNERRES[#TONNERRES + 1] = s end end
end

---------------------------------------------------------------- abri
local dehors, abriT = true, 0
local function majAbri(ply)
    if RealTime() < abriT then return end
    abriT = RealTime() + 0.33
    local o = ply:EyePos()
    local tr = util.TraceLine({ start = o, endpos = o + Vector(0, 0, 6000), mask = MASK_SOLID_BRUSHONLY })
    dehors = tr.HitSky or not tr.Hit
end
function LPMeteo.Dehors() return dehors end

---------------------------------------------------------------- grille « ciel au-dessus »
local CASE = 95
local cases, nCases = {}, 0
local function filtre(e) return not e:IsPlayer() end

local function verifier(ix, iy, z)
    local cx, cy = (ix + 0.5) * CASE, (iy + 0.5) * CASE
    local depart = Vector(cx, cy, z)
    local haut = util.TraceLine({ start = depart, endpos = depart + Vector(0, 0, 8000), mask = MASK_SOLID, filter = filtre })
    local c = cases[ix * 100000 + iy]
    if not c then c = {} cases[ix * 100000 + iy] = c nCases = nCases + 1 end
    c.ciel = (haut.HitSky or not haut.Hit) and not haut.StartSolid
    c.plafond = haut.Hit and haut.HitPos.z or (z + 8000)
    local bas = util.TraceLine({ start = depart, endpos = depart - Vector(0, 0, 3000), mask = MASK_SOLID, filter = filtre })
    c.sol = bas.Hit and bas.HitPos.z or (z - 3000)
    c.t = RealTime() + 3 + random() * 2
    c.z = z
end

---------------------------------------------------------------- gouttes
local matGoutte = CreateMaterial("LPMeteoGoutte", "UnlitGeneric", {
    ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$additive"] = 1,
})
local emetteur
local reste = 0
local VITESSE = 950
local vel = Vector(0, 0, 0)

-- grille commune pluie / neige : revérifier quelques cases autour du joueur (les plus anciennes / inconnues d'abord)
local function majCases(o, R)
    local bx, by = floor(o.x / CASE), floor(o.y / CASE)
    local n = floor(R / CASE)
    for _ = 1, 3 do
        local ix, iy = bx + random(-n, n), by + random(-n, n)
        local c = cases[ix * 100000 + iy]
        if not c or RealTime() > c.t or math.abs(c.z - o.z) > 300 then verifier(ix, iy, o.z + 40) end
    end
    if nCases > 3000 then cases, nCases = {}, 0 end      -- borne mémoire (longs trajets)
end
local function caseEn(x, y) return cases[floor(x / CASE) * 100000 + floor(y / CASE)] end

local function enNeige() local p = LPMeteo.Parametres() return (p.neige or 0) >= 0.5 and p.pluie > 0.05 end
LPMeteo.EnNeige = enNeige

local function pleuvoir(ply, p, dt, quant)
    local q = cvQualite:GetInt()
    local taux = (cfg.Qualite[math.Clamp(q, 0, 3)] or 0) * quant
    if taux <= 0 then return end
    if not IsValid(emetteur) then emetteur = ParticleEmitter(ply:EyePos(), false) end
    local o = ply:EyePos()
    emetteur:SetPos(o)
    local R = cfg.PluieRayon
    majCases(o, R)
    reste = reste + taux * dt
    local nb = floor(reste)
    reste = reste - nb
    if nb > 60 then nb = 60 end                            -- plafond par image (chute de FPS ponctuelle)
    local orage = p.pluie > 0.8
    vel.x, vel.y, vel.z = orage and 60 or 25, orage and 30 or 10, -VITESSE
    for _ = 1, nb do
        local x, y = o.x + (random() * 2 - 1) * R, o.y + (random() * 2 - 1) * R
        local c = caseEn(x, y)
        if c and c.ciel then
            local z = min(o.z + cfg.PluieHauteur, c.plafond - 8)
            local chute = z - c.sol
            if chute > 24 then
                local g = emetteur:Add(matGoutte, Vector(x, y, z))
                if g then
                    g:SetVelocity(vel)
                    g:SetDieTime(chute / VITESSE)
                    local a = 28 + random(0, 30)
                    g:SetStartAlpha(a) g:SetEndAlpha(a)
                    g:SetStartSize(0.55) g:SetEndSize(0.55)
                    g:SetStartLength(orage and 46 or 34) g:SetEndLength(orage and 46 or 34)
                    g:SetColor(190, 205, 225)
                    g:SetCollide(false)
                    g:SetAirResistance(0)
                    g:SetGravity(vector_origin)
                end
                -- éclaboussure au sol (qualité haute seulement)
                if q >= 3 and random() < 0.12 then
                    local s = emetteur:Add(matGoutte, Vector(x, y, c.sol + 1))
                    if s then
                        s:SetDieTime(0.12)
                        s:SetStartAlpha(40) s:SetEndAlpha(0)
                        s:SetStartSize(1.2) s:SetEndSize(2.4)
                        s:SetColor(200, 210, 230)
                        s:SetGravity(vector_origin)
                    end
                end
            end
        end
    end
end

---------------------------------------------------------------- 1.5.0 : neige
-- Flocons de 4 sortes (petits ronds, moyens irréguliers, cristaux, gros flocons mouillés) qui dérivent avec le vent
-- (rafales communes à tous les joueurs : calculées depuis CurTime), se balancent, s'éteignent en douceur ; gros flocons
-- flous tout près de la caméra, voiles de neige au loin, neige soufflée au ras du sol pendant la tempête.
-- On choisit d'abord OÙ le flocon se pose (autour du joueur, à ciel ouvert) puis on le fait partir d'en haut, en amont
-- du vent : la neige ne tombe jamais sous un toit et le joueur voit toujours la neige qui arrive vers lui.
local NC = cfg.Neige or {}
local sin, cos = math.sin, math.cos
local FL = { pret = false }
local function materiauxNeige()
    if FL.pret then return end
    FL.pret = true
    FL.pack = true
    for i = 1, 4 do
        local m = Material("lp_meteo/flocon" .. i)
        if m:IsError() then FL.pack = false break end
        FL[i] = m
    end
    if not FL.pack then                                        -- sans le pack : particule ronde du jeu
        local m = Material("particle/particledefault")
        if m:IsError() then m = Material("sprites/light_glow02_add") end
        for i = 1, 4 do FL[i] = m end
    end
    local v = Material("lp_meteo/voile")
    FL.voile = not v:IsError() and v or Material("particle/smokesprites_0001")
end

-- vent : direction de cfg.Ciel.VentAngle (qui tourne doucement), rafales par sinusoïdes (identiques pour tous)
local ventX, ventY, rafale = 0, 0, 1
local function majVent(p)
    local t = CurTime()
    rafale = 1 + 0.45 * sin(t * 0.37) + 0.3 * sin(t * 1.13 + 1.3) + 0.18 * sin(t * 2.71 + 2.1)
    if rafale < 0.15 then rafale = 0.15 end
    local force = (NC.Vent or 34) * (0.35 + (p.vent or 0)) * rafale
    local a = math.rad(((cfg.Ciel and cfg.Ciel.VentAngle) or 25) + 18 * sin(t * 0.05))
    ventX, ventY = cos(a) * force, sin(a) * force
end
function LPMeteo.Vent() return ventX, ventY, rafale end

-- sortes de flocons : part, taille, vitesse de chute (fraction entre Vitesse[1] et [2]), prise au vent, opacité
local SORTES = {
    { part = 0.56, taille = { 0.55, 1.1 }, chute = { 0.0, 0.35 }, vent = 1.15, alpha = { 150, 215 } },   -- petits ronds
    { part = 0.28, taille = { 1.1, 2.0 },  chute = { 0.25, 0.65 }, vent = 1.0, alpha = { 170, 235 } },   -- moyens
    { part = 0.10, taille = { 1.4, 2.2 },  chute = { 0.15, 0.5 }, vent = 1.05, alpha = { 190, 245 } },   -- cristaux
    { part = 0.06, taille = { 2.4, 3.6 },  chute = { 0.6, 1.0 },  vent = 0.8, alpha = { 175, 230 } },   -- gros flocons mouillés
}
local function sorte()
    local r = random()
    for i, s in ipairs(SORTES) do r = r - s.part if r <= 0 then return i, s end end
    return 1, SORTES[1]
end
local function entre(t) return t[1] + (t[2] - t[1]) * random() end
-- teinte de la neige : blanche le jour, gris bleuté la nuit (éclairée par la ville), calculée une fois par image
-- (1.5.1 : plus de SetLighting, il prenait la lumière « de l'air » et rendait les flocons gris foncé)
local CN = { 240, 244, 252 }
local function teinteNeige()
    local v = LPMeteo.Calculer()
    local j = v.jour or 1
    CN[1], CN[2], CN[3] = 92 + 150 * j, 98 + 148 * j, 116 + 138 * j
    if v.flash and v.flash > 0 then CN[1], CN[2], CN[3] = math.min(255, CN[1] + 120 * v.flash), math.min(255, CN[2] + 120 * v.flash), 255 end
end

local emNeige, emLoin
local resteN, resteP, resteR, resteD = 0, 0, 0, 0
local VEC = Vector(0, 0, 0)

-- flocon qui suit le vent actuel, se balance et s'éteint au sol (closure légère, revue 10 fois par seconde)
local function animer(pa, k, vz, amp, ph, fq, amax)
    pa:SetThinkFunction(function(x)
        local t = CurTime()
        local s = sin(t * fq + ph) * amp
        VEC.x = ventX * k + s * 0.8 VEC.y = ventY * k + cos(t * fq * 0.7 + ph) * amp * 0.8 VEC.z = -vz + s * 0.25
        x:SetVelocity(VEC)
        local reste = x:GetDieTime() - x:GetLifeTime()
        if reste < 0.6 then x:SetStartAlpha(amax * math.max(0, reste / 0.6)) x:SetEndAlpha(amax * math.max(0, reste / 0.6)) end
        x:SetNextThink(t + 0.1)
    end)
    pa:SetNextThink(CurTime() + random() * 0.1)
end

local function neiger(ply, p, dt, quant)
    local q = math.Clamp(cvQualite:GetInt(), 0, 3)
    local taux = (NC.Taux and NC.Taux[q] or 0) * quant
    if taux <= 0 then return end
    materiauxNeige()
    local tp = math.Clamp(((p.vent or 0) - 1) / 1.4, 0, 1)
    taux = taux * (1 + 0.7 * tp)                                 -- tempête : bien plus dense
    majVent(p)
    if not IsValid(emNeige) then emNeige = ParticleEmitter(ply:EyePos(), false) end
    if not IsValid(emLoin) then emLoin = ParticleEmitter(ply:EyePos(), false) end
    local o = ply:EyePos()
    emNeige:SetPos(o) emLoin:SetPos(o)
    local R = NC.Rayon or 640
    majCases(o, R)
    local vmin, vmax = NC.Vitesse and NC.Vitesse[1] or 62, NC.Vitesse and NC.Vitesse[2] or 108
    local tempete = math.Clamp(((p.vent or 0) - 1) / 1.4, 0, 1)
    local balance = q >= 2 and (NC.Balancement or 14) or 0
    teinteNeige()

    -- flocons
    resteN = resteN + taux * dt
    local nb = floor(resteN)
    resteN = resteN - nb
    if nb > (NC.MaxImage or 70) then nb = NC.MaxImage or 70 end
    for _ = 1, nb do
        local x, y = o.x + (random() * 2 - 1) * R, o.y + (random() * 2 - 1) * R      -- où il se posera
        local c = caseEn(x, y)
        if c and c.ciel then
            local i, s = sorte()
            local vz = (vmin + (vmax - vmin) * entre(s.chute)) * (1 + 0.35 * tempete)
            local z = min(o.z + (NC.Hauteur or 340) * (0.35 + 0.65 * random()), c.plafond - 8)
            local chute = z - c.sol
            if chute > 24 then
                local T = min(chute / vz, 14)
                local k = s.vent * (0.85 + 0.3 * random())
                local f = emNeige:Add(FL[i], Vector(x - ventX * k * T, y - ventY * k * T, z))
                if f then
                    VEC.x, VEC.y, VEC.z = ventX * k, ventY * k, -vz
                    f:SetVelocity(VEC)
                    f:SetDieTime(T)
                    local a = entre(s.alpha)
                    f:SetStartAlpha(a) f:SetEndAlpha(a)
                    local t = entre(s.taille) * (NC.Echelle or 1.35) * (1 - 0.15 * tempete)
                    f:SetStartSize(t) f:SetEndSize(t)
                    f:SetColor(CN[1], CN[2], CN[3])
                    f:SetRoll(random() * 360) f:SetRollDelta((random() - 0.5) * (i == 3 and 3 or 1.5))
                    f:SetCollide(false) f:SetAirResistance(0) f:SetGravity(vector_origin)
                    
                    if balance > 0 and i ~= 1 then animer(f, k, vz, balance * (i == 4 and 0.6 or 1), random() * 6.28, 1.1 + random() * 1.6, a) end
                end
            end
        end
    end
    if not dehors then return end

    -- gros flocons flous tout près de la caméra (profondeur)
    resteP = resteP + (NC.Proches and NC.Proches[q] or 0) * quant * dt
    local np = floor(resteP) resteP = resteP - np
    if np > 0 then
        local fw, rt = ply:EyeAngles():Forward(), ply:EyeAngles():Right()
        for _ = 1, np do
            local d = 40 + random() * 150
            local pos = o + fw * d + rt * (random() * 2 - 1) * d * 0.9 + Vector(0, 0, (random() - 0.3) * d * 0.7)
            local c = caseEn(pos.x, pos.y)
            if c and c.ciel and pos.z < c.plafond then
                local f = emNeige:Add(FL[2], pos)
                if f then
                    VEC.x, VEC.y, VEC.z = ventX * 1.1, ventY * 1.1, -vmin * 0.9
                    f:SetVelocity(VEC)
                    f:SetDieTime(1.4 + random() * 1.4)
                    f:SetStartAlpha(0) f:SetEndAlpha(0)
                    local t = 2.6 + random() * 2.4
                    f:SetStartSize(t) f:SetEndSize(t)
                    f:SetColor(CN[1], CN[2], CN[3])
                    f:SetRoll(random() * 360)
                    f:SetGravity(vector_origin) f:SetAirResistance(0)
                    
                    local amax = 55 + random() * 45
                    f:SetThinkFunction(function(x)          -- apparaît et disparaît en fondu (jamais de « pop » devant les yeux)
                        local u = x:GetLifeTime() / x:GetDieTime()
                        x:SetStartAlpha(amax * math.min(1, u * 4, (1 - u) * 3)) x:SetEndAlpha(x:GetStartAlpha())
                        x:SetNextThink(CurTime() + 0.05)
                    end)
                    f:SetNextThink(CurTime())
                end
            end
        end
    end

    -- voiles de neige au loin (densité, surtout en tempête)
    resteR = resteR + (NC.Rideau and NC.Rideau[q] or 0) * quant * (1 + 1.5 * tempete) * dt
    local nr = floor(resteR) resteR = resteR - nr
    for _ = 1, nr do
        local ang = random() * 6.2832
        local d = 600 + random() * 1100
        local f = emLoin:Add(FL.voile, Vector(o.x + cos(ang) * d, o.y + sin(ang) * d, o.z - 40 + random() * 260))
        if f then
            VEC.x, VEC.y, VEC.z = ventX * 1.3, ventY * 1.3, -30
            f:SetVelocity(VEC)
            f:SetDieTime(7 + random() * 3)
            f:SetStartAlpha(0) f:SetEndAlpha(0)
            local t = 150 + random() * 140
            f:SetStartSize(t) f:SetEndSize(t * 1.3)
            f:SetRoll(random() * 360) f:SetRollDelta((random() - 0.5) * 0.15)
            local b = LPMeteo.CouleurBrume()
            f:SetColor(math.min(255, b[1] + 30), math.min(255, b[2] + 30), math.min(255, b[3] + 34))
            f:SetGravity(vector_origin) f:SetAirResistance(0) f:SetCollide(false)
            local amax = (10 + random() * 12) * (1 + 1.2 * tempete)
            f:SetThinkFunction(function(x)
                local u = x:GetLifeTime() / x:GetDieTime()
                x:SetStartAlpha(amax * math.min(1, u * 3, (1 - u) * 3)) x:SetEndAlpha(x:GetStartAlpha())
                x:SetNextThink(CurTime() + 0.15)
            end)
            f:SetNextThink(CurTime())
        end
    end

    -- tempête : neige soufflée au ras du sol (poudrerie)
    if tempete <= 0 then return end
    resteD = resteD + (NC.Poudrerie and NC.Poudrerie[q] or 0) * tempete * dt
    local nd = floor(resteD) resteD = resteD - nd
    for _ = 1, nd do
        local x, y = o.x + (random() * 2 - 1) * R * 0.7, o.y + (random() * 2 - 1) * R * 0.7
        local c = caseEn(x, y)
        if c and c.ciel and math.abs(c.sol - (o.z - 64)) < 120 then
            local f = emNeige:Add(FL[1], Vector(x - ventX * 1.6, y - ventY * 1.6, c.sol + 2 + random() * 26))
            if f then
                VEC.x, VEC.y, VEC.z = ventX * 2.4, ventY * 2.4, 6 + random() * 10
                f:SetVelocity(VEC)
                f:SetDieTime(1.1 + random() * 1.1)
                f:SetStartAlpha(110 + random() * 60) f:SetEndAlpha(0)
                local t = 0.8 + random() * 1.6
                f:SetStartSize(t) f:SetEndSize(t * 2.5)
                f:SetColor(CN[1], CN[2], CN[3])
                f:SetGravity(Vector(0, 0, -20)) f:SetAirResistance(20) f:SetCollide(false)
                
            end
        end
    end
end


---------------------------------------------------------------- 1.5.0 : buée de la respiration (froid : neige qui tombe ou sol enneigé)
-- Une petite bouffée devant la bouche des joueurs proches (≤ 500 u, dehors), toutes les 2,5-4 s ; plus souvent en courant.
local SOUFFLE = Material("particle/particle_smokegrenade")
local souffles = {}
local function froid(p)
    if (p.neige or 0) >= 0.5 and p.pluie > 0.05 then return true end
    return LPNeige and LPNeige.SolActif and LPNeige.SolActif() or false
end
local function respirer(ply, p)
    if (NC.Souffle == false) or SOUFFLE:IsError() or not froid(p) then return end
    teinteNeige()
    if not IsValid(emLoin) then emLoin = ParticleEmitter(ply:EyePos(), false) end
    local o = ply:EyePos()
    majCases(o, 400)
    local t = CurTime()
    for _, q in ipairs(player.GetAll()) do
        if q:Alive() and not q:InVehicle() and q:GetPos():DistToSqr(o) < 250000 and (q ~= ply or ply:ShouldDrawLocalPlayer()) then
            local prochain = souffles[q] or 0
            if t >= prochain then
                local course = q:GetVelocity():Length2DSqr() > 40000
                souffles[q] = t + (course and 1.1 or 2.5) + random() * 1.5
                local c = caseEn(q:GetPos().x, q:GetPos().y)
                if c and c.ciel then
                    local ang = q:EyeAngles()
                    local fw = ang:Forward()
                    local bouche = q:EyePos() + fw * 5 - Vector(0, 0, 3)
                    for i = 1, 3 do
                        local f = emLoin:Add(SOUFFLE, bouche)
                        if f then
                            f:SetVelocity(fw * (18 + random() * 14) + Vector(ventX * 0.3, ventY * 0.3, 3 + random() * 4))
                            f:SetDieTime(1.1 + random() * 0.7)
                            f:SetStartAlpha(22 + random() * 14) f:SetEndAlpha(0)
                            f:SetStartSize(1.5) f:SetEndSize(7 + random() * 5)
                            f:SetRoll(random() * 360) f:SetRollDelta((random() - 0.5) * 0.8)
                            f:SetColor(CN[1] - 8, CN[2] - 6, CN[3] - 4)
                            f:SetAirResistance(60) f:SetGravity(Vector(0, 0, 4)) f:SetCollide(false)
                        end
                    end
                end
            end
        end
    end
end
hook.Add("EntityRemoved", "LPMeteo.Souffle", function(e) souffles[e] = nil end)

---------------------------------------------------------------- 1.5.0 : givre au bord de l'écran pendant la tempête (dehors)
local givre = 0
local BANDES = 28
local function bord(x, y, w, h, horizontal, inverse, a)
    -- dégradé fait de fines bandes : opaque au bord de l'écran, nul vers le centre (courbe douce)
    for i = 0, BANDES - 1 do
        local u = i / BANDES
        local al = a * (1 - u) * (1 - u)
        if al >= 1 then
            surface.SetDrawColor(232, 240, 250, al)
            local k = inverse and (BANDES - 1 - i) or i
            if horizontal then surface.DrawRect(x, y + math.floor(h * k / BANDES), w, math.ceil(h / BANDES) + 1)
            else surface.DrawRect(x + math.floor(w * k / BANDES), y, math.ceil(w / BANDES) + 1, h) end
        end
    end
end
hook.Add("HUDPaintBackground", "LPMeteo.Givre", function()
    if not E.recu or (NC.Givre or 0) <= 0 then return end
    local p = LPMeteo.Parametres()
    local cible = dehors and (NC.Givre * math.Clamp(((p.vent or 0) - 1) / 1.4, 0, 1) * (p.neige or 0) * math.min(1, p.pluie * 1.5)) or 0
    givre = givre + (cible - givre) * math.min(1, FrameTime() * 0.6)
    if givre < 0.01 then return end
    local w, h = ScrW(), ScrH()
    local a = 255 * givre * (0.85 + 0.15 * rafale)
    draw.NoTexture()
    bord(0, 0, w, h * 0.16, true, false, a)                -- haut
    bord(0, h * 0.86, w, h * 0.14, true, true, a)          -- bas
    bord(0, 0, w * 0.12, h, false, false, a)               -- gauche
    bord(w * 0.88, 0, w * 0.12, h, false, true, a)         -- droite
end)

---------------------------------------------------------------- nappes de brume (brouillard épais)
-- Quelques grandes volutes très transparentes autour du joueur (jamais collées à la caméra : pas de
-- surcharge de pixels), qui dérivent lentement. Leur nombre dépend de la qualité choisie.
local FUMEES = {}
for i = 1, 9 do
    local m = Material("particle/smokesprites_000" .. i)
    if not m:IsError() then FUMEES[#FUMEES + 1] = m end
end
local emBrume
local brumeT = 0
local function nappes(ply, v, couleur)
    if v.epais < 0.25 or #FUMEES == 0 then return end
    local q = math.Clamp(cvQualite:GetInt(), 0, 3)
    local nb = cfg.Nappes[q] or 0
    if nb <= 0 or RealTime() < brumeT then return end
    local duree = 9
    brumeT = RealTime() + duree / nb               -- débit constant : ~nb nappes vivantes
    if not IsValid(emBrume) then emBrume = ParticleEmitter(ply:GetPos(), false) end
    local o = ply:GetPos()
    emBrume:SetPos(o)
    local ang = random() * math.pi * 2
    local d = 180 + random() * 520
    local g = emBrume:Add(FUMEES[random(1, #FUMEES)], Vector(o.x + math.cos(ang) * d, o.y + math.sin(ang) * d, o.z + 20 + random() * 60))
    if not g then return end
    g:SetDieTime(duree)
    g:SetStartAlpha(0) g:SetEndAlpha(0)
    g:SetStartSize(160 + random() * 120) g:SetEndSize(260 + random() * 160)
    g:SetRoll(random() * 360) g:SetRollDelta((random() - 0.5) * 0.2)
    g:SetVelocity(Vector((random() - 0.5) * 30, (random() - 0.5) * 30, 0))
    g:SetColor(couleur[1], couleur[2], couleur[3])
    g:SetAirResistance(0) g:SetGravity(vector_origin) g:SetCollide(false)
    -- apparition et disparition en fondu (pas de « pop »)
    local amax = (18 + random() * 22) * v.epais
    g:SetThinkFunction(function(pa)
        local f = pa:GetLifeTime() / pa:GetDieTime()
        pa:SetStartAlpha(amax * math.min(1, f * 4, (1 - f) * 3))
        pa:SetNextThink(CurTime() + 0.1)
    end)
    g:SetNextThink(CurTime())
end

---------------------------------------------------------------- sons
local sPluie, sVent
local volPluie, volVent = 0, 0
local sonT = 0
local function boucle(snd, chemin, v)
    if v > 0.01 then
        if not snd and chemin then
            snd = CreateSound(LocalPlayer(), chemin)
            snd:SetSoundLevel(0)
            snd:PlayEx(0, 100)
        end
        if snd then snd:ChangeVolume(v, 1.2) end
    elseif snd then
        snd:ChangeVolume(0, 1.2)
        if v <= 0 and snd:GetVolume() <= 0.01 then snd:Stop() snd = nil end
    end
    return snd
end

local function majSons(p)
    if RealTime() < sonT then return end
    chargerSons()
    sonT = RealTime() + 0.3
    local abri = dehors and 1 or 0.35
    local vj = volumeJoueur()
    local ng = p.neige or 0                         -- la neige ne fait pas de bruit ; le vent, oui (rafales en tempête)
    sPluie = boucle(sPluie, SON_PLUIE, min(1, p.pluie * (1 - ng) * 0.85) * abri * vj)
    local vent = p.nuages * 0.18 + p.pluie * (0.25 + 0.15 * ng) + 0.2 * (p.vent or 0) * (0.75 + 0.25 * rafale)
    sVent = boucle(sVent, SON_VENT, min(0.9, vent) * (dehors and 1 or 0.4) * vj)
end

hook.Add("LPMeteo_Eclair", "LPMeteo.Tonnerre", function(d)
    chargerSons()
    if #TONNERRES == 0 or volumeJoueur() <= 0 then return end
    local s = TONNERRES[random(1, #TONNERRES)]
    timer.Simple(0.3 + d * 3, function()
        local ply = LocalPlayer()
        if IsValid(ply) then ply:EmitSound(s, 0, random(90, 105), (1 - d * 0.6) * (dehors and 1 or 0.6) * volumeJoueur(), CHAN_STATIC) end
    end)
end)

---------------------------------------------------------------- boucle client
hook.Add("Think", "LPMeteo.Pluie", function()
    if not E.recu then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local p = LPMeteo.Parametres()
    if p.pluie < 0.01 and p.nuages < 0.01 and not sPluie and not sVent then                 -- beau temps : presque rien à faire
        if LPNeige and LPNeige.SolActif and LPNeige.SolActif() then majAbri(ply) if dehors then respirer(ply, p) end end
        return
    end
    majAbri(ply)
    majSons(p)
    if p.pluie >= 0.01 then
        local ng = p.neige or 0
        if ng < 0.99 then pleuvoir(ply, p, FrameTime(), p.pluie * (1 - ng)) end      -- pluie (et neige fondue en transition)
        if ng > 0.01 then neiger(ply, p, FrameTime(), p.pluie * ng) end
    end
    if dehors then respirer(ply, p) end
    local v = LPMeteo.Calculer()
    if v.epais >= 0.25 then nappes(ply, v, LPMeteo.CouleurBrume()) end
end)

hook.Add("ShutDown", "LPMeteo.Pluie", function()
    if sPluie then sPluie:Stop() end
    if sVent then sVent:Stop() end
    if IsValid(emetteur) then emetteur:Finish() end
    if IsValid(emBrume) then emBrume:Finish() end
    if IsValid(emNeige) then emNeige:Finish() end
    if IsValid(emLoin) then emLoin:Finish() end
end)

