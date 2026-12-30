-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_genjutsu_faune.lua
-- GENJUTSU (sub_genjutsu), ANIMAUX DE LA VISION : corbeaux (Uchiha), kois (Hozuki), insectes (Aburame).
-- Dessines par cl_genjutsu_rendu.lua dans le monde illusoire, jamais dans la map. Quelques modeles invisibles servent a
-- tous les individus : chacun est pose, oriente et dessine a son tour. Les trajectoires dependent du temps seul, ni de la
-- camera ni de l'ecran.
--
-- s.leger (petit PC) : un individu sur trois, et pas de plan lointain.
--
-- Nombres seuls dans les boucles (aucun Vector ni Angle neuf par individu) : elles tournent plusieurs centaines de fois
-- par image.

if not CLIENT then return end

local G = ARK_GENJUTSU
G.Faune = G.Faune or {}
local F = G.Faune

local IsValid, EyePos, EyeAngles, ScrW, ScrH = IsValid, EyePos, EyeAngles, ScrW, ScrH
local sin, cos, abs, sqrt, deg, atan2 = math.sin, math.cos, math.abs, math.sqrt, math.deg, math.atan2
local min, max = math.min, math.max
local TOUR = 2 * math.pi
local OR = 2.39996323

local ESPECES = {
    uchiha = {genre = "oiseaux", seq = "Fly01", groupes = 11, effectif = 10, modeles = {"models/crow.mdl"}},
    hozuki = {genre = "poissons", seq = "nage", groupes = 9, effectif = 11, modeles = {
        "models/slayn/arkaia/arkaia_peche/arkaia_peche_kohaku.mdl",
        "models/slayn/arkaia/arkaia_peche/arkaia_peche_tancho.mdl",
        "models/slayn/arkaia/arkaia_peche/arkaia_peche_ogon.mdl"}},
    aburame = {genre = "insectes", seq = "idle", groupes = 12, effectif = 16, modeles = {
        "models/slayn/arkaia/arkaia_kikaichu_mouche/arkaia_kikaichu_mouche.mdl"}},
}

-- Lumiere posee sur les modeles : ambiance, dessus, dessous.
local LUMIERES = {
    poissons = {{0.34, 0.62, 0.94}, {1.22, 1.46, 1.61}, {0.12, 0.31, 0.48}},
    insectes = {{0.56, 0.41, 0.29}, {1.11, 0.94, 0.52}, {0.15, 0.13, 0.16}},
    oiseaux = {{0.31, 0.22, 0.29}, {0.98, 0.46, 0.39}, {0.11, 0.08, 0.14}},
}

local function Doux(x)
    x = x < 0 and 0 or x > 1 and 1 or x
    return x * x * (3 - 2 * x)
end

function F.Existe(nom) return ESPECES[nom] ~= nil end

function F.Ranger(s)
    if not s or not s.betes then return end
    for _, b in pairs(s.betes) do
        if IsValid(b) then b:Remove() end
    end
    s.betes = nil
end

local function Bete(s, f, i)
    local b = s.betes[i]
    if IsValid(b) then return b end
    b = ClientsideModel(f.modeles[1 + (i - 1) % #f.modeles], RENDERGROUP_OPAQUE)
    if not IsValid(b) then return end
    s.betes[i] = b
    b:SetNoDraw(true)
    b:DrawShadow(false)
    b:SetMoveType(MOVETYPE_NONE)
    local seq = b:LookupSequence(f.seq)
    if not seq or seq < 0 then      -- modele absent chez ce joueur : la vision se passe de ses animaux
        s.sansBetes = true
        return
    end
    b:ResetSequence(seq)
    b:SetPlaybackRate(0)
    return b
end

local POS, ANG = Vector(), Angle()
--- Pose un modele en (x, y, z), tourne vers (vx, vy, vz), et le dessine.
local function Dessiner(b, x, y, z, vx, vy, vz, roulis, taille, cycle, opacite)
    POS:SetUnpacked(x, y, z)
    ANG:SetUnpacked(deg(atan2(-vz, sqrt(vx * vx + vy * vy))), deg(atan2(vy, vx)), roulis)
    b:SetPos(POS)
    b:SetAngles(ANG)
    b:SetRenderOrigin(POS)
    b:SetRenderAngles(ANG)
    b:SetModelScale(taille, 0)
    b:SetCycle(cycle % 1)
    b:InvalidateBoneCache()
    b:SetupBones()
    render.SetBlend(opacite)
    b:DrawModel()
end

-- ── Les bandes : trois plans, qui tournent autour du joueur ─────────────────────────────────────────────────────────

local COUCHES = {1030, 1510, 2180}

local function Construire(s, f)
    local bandes = {}
    local vol, nage = f.genre == "oiseaux", f.genre == "poissons"
    for plan = 1, 3 do
        for g = 1, f.groupes do
            local germe = plan * 37.13 + g * 1.711
            local sens = plan == 2 and -1 or 1
            if not vol and not nage and g % 3 == 0 then sens = -sens end
            local bande = {
                r = COUCHES[plan] + 51 * cos(germe),
                a = TOUR * (g + 0.57 * plan + 0.12 * sin(germe)) / f.groupes,
                v = (vol and 0.274 or nage and 0.157 or 0.189) * sens * (1.34 - 0.197 * plan + 0.11 * sin(germe * 77)),
                p = plan, phase = germe,
            }
            bandes[#bandes + 1] = bande
            for n = 1, f.effectif do
                local seed = n * 2.39996 + germe * 1.772
                local m = 0.5 + 0.5 * cos(43.71 * seed)
                local largeur = (n - 0.5) / f.effectif - 0.5
                local dz = sin(seed * 1.61) * (0.018 + 0.055 * m) + 0.023 * sin(seed * 5.25)
                if vol then dz = dz + 0.097 * abs(largeur) end
                local variante = nage and 1 + (g + plan + (m < 0.76 and 0 or n)) % 3 or 1
                bande[n] = {
                    dx = largeur * (vol and 0.59 or nage and 0.49 or 0.35) + 0.035 * sin(seed),
                    dz = dz, dr = 76 * sin(4.4 * seed), phi = seed, sens = sens,
                    cad = (vol and 1.15 or nage and 0.58 or 1.49) * (0.86 + 0.31 * m),
                    taille = (vol and 0.87 or nage and 1.24 or 0.104) * (0.91 + 0.086 * plan) * (0.82 + 0.34 * m),
                    place = (plan - 1) * 12 + (n % 4) * 3 + variante,
                }
            end
        end
    end
    s.bandes = bandes
end

local function Bandes(s, f, t, force)
    if not s.bandes then Construire(s, f) end
    local vue, cible = EyePos(), s.cible:GetPos()
    cible.z = cible.z + 56
    local centre = (cible + vue) * 0.5
    -- Parallaxe naturelle de pres, qui se reduit : le centre des bandes reste a moins de 180 u, meme en sprint.
    local decal = centre - s.origine
    decal.z = decal.z - 56
    local o = centre - decal * (1 / sqrt(1 + decal:Dot(decal) / 32400))
    local supplement = max(0, vue:Distance(cible) * 0.5 - 100)

    local vol, nage = f.genre == "oiseaux", f.genre == "poissons"
    local plancher = 0.018
    local depart = s.levee and Doux((t - s.levee) / 3.12) or 0
    if nage then plancher = 0.018 - 0.65 * depart end

    local ang = EyeAngles()
    local av, dr, ha = ang:Forward(), ang:Right(), ang:Up()
    local ax, ay, az = av.x, av.y, av.z
    local rx, ry, rz = dr.x, dr.y, dr.z
    local ux, uy, uz = ha.x, ha.y, ha.z
    local vx, vy, vz = vue.x, vue.y, vue.z
    local cx, cy, cz = cible.x, cible.y, cible.z
    local fx, fy = s.avant.x, s.avant.y
    local gx, gy = s.droite.x, s.droite.y
    local demi = s.ouverture or 0.48
    local marge = 130 * demi / ScrH()
    local bordY = demi + marge
    local bordX = demi * ScrW() / ScrH() + marge
    local pas = s.leger and 3 or 1

    -- Du plan lointain au plus proche.
    for ix = #s.bandes, 1, -1 do
        local bande = s.bandes[ix]
        local plan, dev, vitesse0 = bande.p, bande.phase, bande.v
        local a = bande.a + t * vitesse0
        local ca, sa = cos(a), sin(a)
        if (fx * ca + gx * sa) * ax + (fy * ca + gy * sa) * ay > -0.57 and not (s.leger and plan == 3) then
            local haut = (vol and 0.104 or nage and 0.118 or 0.105) + 0.064 * (plan - 1)
                + 0.069 * sin(dev * 2 + t * 0.8) + 0.052 * cos(dev * 5.32)
            local opacite = force * (plan == 3 and 0.61 or plan == 2 and 0.82 or 0.96)
            for i = 1, #bande, pas do
                local b = bande[i]
                local u = b.phi
                local a1, el, vitesse = a + b.dx, haut + b.dz, vitesse0
                local montee = 0.058 * cos(dev * 2 + t * 0.8)
                local roulis = 8 * sin(t * 1.12 + u)
                local vr = 0.042 * cos(u + 1.23 * t)
                if vol then
                    a1 = a1 + 0.031 * sin(t * 1.33 + u)
                    el = el + 0.026 * sin(2.07 * t + u)
                    montee = montee + 0.054 * cos(2.07 * t + u)
                elseif nage then
                    local houle = 4 * b.dx + t * 0.83 + dev
                    a1 = a1 + 0.024 * sin(t * 1.19 + u)
                    el = el + 0.018 * cos(t * 1.62 + u) + 0.062 * sin(houle)
                    montee = montee - 0.029 * sin(1.62 * t + u) + 0.051 * cos(houle)
                    -- Depart : chaque banc plonge dans le sillage d'une vague.
                    a1 = a1 + depart * vitesse0 * 2.88
                    el = el + depart * (0.039 + 0.052 * sin(u)) - 0.43 * depart * depart
                    montee = montee - 0.23 * depart
                    roulis = roulis + 14 * depart * sin(dev)
                else
                    local v = t * (2.44 + 0.5 * sin(dev)) + u
                    a1 = a1 + 0.108 * sin(v) + 0.082 * cos(1.74 * t + dev) + 0.024 * sin(7 * t + u)
                    el = el + 0.084 * cos(v) + 0.048 * sin(dev + t * 2.6) + 0.026 * sin(4.3 * t + u)
                    vitesse = vitesse + 0.27 * cos(v) - 0.144 * sin(1.74 * t + dev)
                    montee = montee - 0.23 * sin(v) + 0.127 * cos(dev + t * 2.6)
                    roulis = 18 * sin(v)
                    -- Depart : l'essaim s'eleve et se disperse.
                    el = el + depart * (0.43 + 0.28 * cos(dev)) + 0.28 * depart * depart
                    a1 = a1 + depart * (0.46 * b.sens + 0.087 * sin(u))
                    montee = montee + 0.35 * depart
                end
                local rayon = bande.r + supplement + b.dr + 29 * sin(u + t * 1.23)
                local co, si = cos(a1), sin(a1)
                local x = o.x + (fx * co + gx * si) * rayon
                local y = o.y + (fy * co + gy * si) * rayon
                local z = o.z + rayon * max(plancher, el)
                local ex, ey, ez = x - vx, y - vy, z - vz
                local prof = ex * ax + ey * ay + ez * az
                if prof > 0 and abs(ex * rx + ey * ry + ez * rz) <= prof * bordX
                    and abs(ex * ux + ey * uy + ez * uz) <= prof * bordY then
                    local dc = sqrt(ex * ex + ey * ey + ez * ez)
                    -- Aucune bete de pres, meme si la camera sort du corps.
                    if dc >= 570 and (x - cx) ^ 2 + (y - cy) ^ 2 + (z - cz) ^ 2 >= 324900 then
                        local bete = Bete(s, f, b.place)
                        if not bete then return end
                        local long, large = vr * co - vitesse * si, vr * si + vitesse * co
                        Dessiner(bete, x, y, z, fx * long + gx * large, fy * long + gy * large, montee, roulis,
                            b.taille * min(1, dc / 885), u + t * b.cad, opacite)
                    end
                end
            end
        end
    end
end

-- ── Uchiha : un second vol part du disque quand les paupieres se joignent ───────────────────────────────────────────

local function Envol(s, f, t, force)
    local age = t - s.levee
    local dose = Doux((s.levee - 3) / 2.1) * force
    if dose <= 0.003 then return end
    local vue, cible = EyePos(), s.cible:GetPos()
    cible.z = cible.z + 56
    -- Repere fixe sur la ligne de regard du depart, meme si la camera pivote ensuite.
    s.perchoir = s.perchoir or vue
    local ox, oy, oz = s.perchoir.x, s.perchoir.y, s.perchoir.z
    local av = EyeAngles():Forward()
    local fx, fy, gx, gy = s.avant.x, s.avant.y, s.droite.x, s.droite.y
    for i = 1, 82, s.leger and 3 or 1 do
        local germe = i * OR
        local sens = i % 2 == 0 and 1 or -1
        local cle = 0.5 + 0.5 * sin(germe * 5.31)
        local a = age - (0.32 + 0.63 * cle + 0.09 * sin(i * 4.716))
        if a > 0 and a < 2.1 then
            local opacite = dose * Doux(a / 0.173) * Doux((2.10 - a) / 0.45)
            local m = 0.5 + 0.5 * cos(germe * 0.831)
            local rayon = 1620 + 390 * sin(germe * 1.117) - 235 * Doux(a / 1.76)
            local vitesse = 0.137 + 0.497 * (0.5 + 0.5 * sin(germe * 3.07))
            local monte = 0.025 + 0.344 * (0.5 + 0.5 * cos(germe * 2.647))
            local ailes = germe + a * (3.74 + 1.54 * m)
            local abscisse = -0.051 + sens * (0.012 + 0.099 * m)
                + sens * (vitesse * a + 0.061 * a * a + 0.027 * sin(ailes))
            local hauteur = 0.222 + 0.042 * sin(germe * 6.37) + monte * a
                + 0.065 * sin(ailes * 0.71) * min(1, a * 2.6) - 0.081 * a + 0.102 * a * a
            local x = ox + (fx + gx * abscisse) * rayon
            local y = oy + (fy + gy * abscisse) * rayon
            local z = oz + hauteur * rayon
            local ex, ey, ez = x - vue.x, y - vue.y, z - vue.z
            if opacite > 0.003 and ex * av.x + ey * av.y + ez * av.z > 0
                and ex * ex + ey * ey + ez * ez >= 672400
                and (x - cible.x) ^ 2 + (y - cible.y) ^ 2 + (z - cible.z) ^ 2 >= 672400 then
                local bete = Bete(s, f, 42 + i % 5)
                if not bete then return end
                local cote = sens * (vitesse + 0.122 * a + 0.089 * cos(ailes))
                Dessiner(bete, x, y, z, gx * cote - fx * 0.091, gy * cote - fy * 0.091,
                    monte - 0.081 + 0.204 * a + 0.131 * cos(ailes * 0.71), 24 * sens * sin(ailes * 0.82),
                    (1.34 + 2.18 * m) * (0.17 + 0.83 * Doux(a / 0.41)), germe + a * (1.17 + 0.84 * cle), opacite)
            end
        end
    end
end

-- ── Aburame : la nuee passe devant les yeux a l'arrivee, quelques retardataires ensuite ─────────────────────────────

local function Nuee(s, f, t, force)
    if t < 0.12 then return end
    local retrait = s.levee and Doux((t - s.levee) / 2.3) or 0
    local boost = force * (1 - retrait)
    if boost <= 0.005 then return end
    local vue, ang = EyePos(), EyeAngles()
    local av, dr, ha = ang:Forward(), ang:Right(), ang:Up()
    local demi, aspect = s.ouverture or 0.48, ScrW() / ScrH()
    -- Elle passe DEVANT les personnages.
    render.SetStencilEnable(false)
    for i = 1, t < 5.04 and 176 or 42, s.leger and 3 or 1 do
        local u = i * OR
        local r = 0.5 + 0.5 * sin(2.81 * u)
        local m = 0.5 + 0.5 * cos(4.01 * u)
        local couche = i % 4
        local entree = 0.12 + 0.83 * r + 0.053 * couche
        local fuite = 2.61 + 0.84 * m + 0.17 * sin(2.173 * u)
        local approche = Doux((t - entree) / (0.54 + 0.46 * m))
        local retour = Doux((t - fuite) / (0.91 + 0.42 * r))
        local continu = i <= 42
        local poids = boost * Doux((t - entree) / 0.33) * (1 - (continu and 0.31 or 1) * Doux((retour - 0.53) / 0.44))
        if poids > 0.005 then
            -- Huit groupes se croisent : leur centre tourne en huit, chaque insecte serpente autour a son rythme.
            local phase = 0.785398 * (i % 8)
            local freq = 1.98 + 0.71 * cos(phase * 3)
            local boucle = t * freq + phase + 0.36 * sin(u)
            local vitesse = t * (5.6 + 3.46 * r) + u
            local trans = t * (1.9 + 2.01 * m) + 3.19 * u
            local zeta = vitesse * 0.51 + phase
            local x = 0.744 * sin(boucle) + 0.344 * cos(trans) + 0.13 * sin(vitesse)
            local y = 0.637 * cos(boucle * 1.41 + phase) + 0.394 * sin(trans) + 0.167 * cos(vitesse * 1.17)
            local prof = 32 + couche * 6 + 8 * r + 13 * sin(zeta) + (342 + 113 * m) * (1 - approche) ^ 2
                + retour * (continu and 99 + 104 * m + 45 * cos(trans) or 505)
            x = x * (0.38 + 0.62 * approche) + 0.16 * (1 - approche) * cos(u) + 0.85 * retrait * sin(u)
            y = y * (0.45 + 0.55 * approche) + (continu and 0 or retour * (0.95 + 0.63 * sin(6.51 * u))) + 1.6 * retrait
            if abs(x) < 1.17 and abs(y) < 1.17 then
                local bete = Bete(s, f, 72 + i % 8)
                if not bete then return end
                if not s.envergure then
                    local mn, mx = bete:GetModelBounds()
                    s.envergure = mn and mx and math.Clamp(max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z), 8, 260) or 52
                end
                local kx, ky = x * demi * aspect, y * demi
                local dx = (0.744 * freq * cos(boucle) - 0.344 * (1.9 + 2.01 * m) * sin(trans)
                    + 0.13 * (5.6 + 3.46 * r) * cos(vitesse)) * aspect
                local dy = -0.898 * freq * sin(boucle * 1.41 + phase) + 0.394 * (1.9 + 2.01 * m) * cos(trans)
                    - 0.195 * (5.6 + 3.46 * r) * sin(vitesse * 1.17) + retrait * 1.6
                local dz = 0.45 * cos(zeta) - 4 * (1 - approche) + 1.2 * retour
                local taille = (0.91 + 0.76 * m) * (1.23 - 0.13 * couche) * (1.14 + 0.24 * r)
                    * (1 + (continu and retour * 1.49 or 0))
                Dessiner(bete,
                    vue.x + (av.x + dr.x * kx + ha.x * ky) * prof,
                    vue.y + (av.y + dr.y * kx + ha.y * ky) * prof,
                    vue.z + (av.z + dr.z * kx + ha.z * ky) * prof,
                    dr.x * dx + ha.x * dy + av.x * dz,
                    dr.y * dx + ha.y * dy + av.y * dz,
                    dr.z * dx + ha.z * dy + av.z * dz,
                    22 * sin(t * 19 + u) + 41 * sin(vitesse), taille / s.envergure, t * (2.5 + 3.1 * m) + u, poids)
            end
        end
    end
end

-- ── Entree ──────────────────────────────────────────────────────────────────────────────────────────────────────────

local function Eclairer(l)
    render.SuppressEngineLighting(true)
    render.ResetModelLighting(l[1][1], l[1][2], l[1][3])
    render.SetModelLighting(BOX_TOP, l[2][1], l[2][2], l[2][3])
    render.SetModelLighting(BOX_BOTTOM, l[3][1], l[3][2], l[3][3])
end

local function Tout(s, f, t, force)
    Eclairer(LUMIERES[f.genre])
    Bandes(s, f, t, force)
    if s.sansBetes then return end
    if s.nom == "uchiha" and s.levee and s.levee > 3 then Envol(s, f, t, force) end
    if s.nom == "aburame" then Nuee(s, f, t, force) end
end

function F.Dessiner(s, t)
    local f = ESPECES[s.nom]
    if not f or s.sansBetes then return end
    local reste = s.duree - t
    local force
    if s.nom == "uchiha" then
        force = Doux((min(t, s.levee or t) - 1.6) / 2.8) * Doux((reste - 0.79) / 1.28)
    else
        force = (0.18 + 0.82 * Doux(t / 1.26)) * Doux((reste - 0.42) / 1.01)
    end
    if force < 0.001 then return end
    s.betes = s.betes or {}
    local r, g, b = render.GetColorModulation()
    local blend = render.GetBlend()
    local ok, err = pcall(Tout, s, f, t, force)
    render.SetBlend(blend)
    render.SetColorModulation(r, g, b)
    render.SuppressEngineLighting(false)
    if s.sansBetes or not ok then
        s.sansBetes = true
        F.Ranger(s)
    end
    if not ok then ErrorNoHalt("[Genjutsu] animaux : " .. tostring(err) .. "\n") end
end

