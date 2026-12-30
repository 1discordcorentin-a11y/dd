-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_doton/cl_hiden.lua
-- ark_doton/cl_hiden.lua (28/11/2026) : HIDEN DOTON « Main de la Terre » : RENDU (client). Prototype local, rien n'est pousse ni publie.
-- DA Doton validee : la main est faite des VRAIS rochers 3D du kit (arkaia_doton_roche_1..5, materiau roche_rt des retouches du 27/11 :
-- normales de reference, phong discret, remplissage doux), eclaires comme les rochers du D (RT.DessinerRoche) ; poussiere, debris, terre fendue,
-- onde = fonctions des retouches validees (cl_retouches.lua, RT.*), aucune image plate, aucun contour, aucune lueur.
-- Pieces articulees (37 rochers) posees a chaque image sur la pose de sh_hiden_main.lua (doigts a 3 phalanges + jointures, pouce,
-- paume, eminences, poignet, avant-bras qui plonge dans le sol). A l'effritement, chaque rocher devient un debris (gravite, culbute,
-- rebond, reste au sol puis s'enfonce) ; l'avant-bras s'enfonce dans le sol.
-- Effet : E.FX_LUA["arkaia_doton_hiden_main"] (pos = point vise au sol, ang.y = lacet de la main), lance par techniques/hiden.lua.
if SERVER then return end

ARK_DOTON = ARK_DOTON or {}
local E = ARK_DOTON
local H = E.HIDEN
E.FX_LUA = E.FX_LUA or {}
if not H then return end

local cos, sin, rad, max, min, sqrt = math.cos, math.sin, math.rad, math.max, math.min, math.sqrt
local Z = Vector(0, 0, 1)
local MAINS = {}
H.MAINS = MAINS
H.TEINTE = { 138, 114, 90 }          -- brun de la poussiere des rangs S V4 / B (entre les deux)

local function Mdl(k) return "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_" .. k .. ".mdl" end

local function Sol(p, haut)
    local tr = util.TraceLine({ start = p + Vector(0, 0, haut or 200), endpos = p - Vector(0, 0, 800), mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit and not tr.StartSolid then return tr.HitPos end
    return Vector(p)
end

local MAT = Matrix()
-- pose d'un rocher : centre (monde), axe long F, haut U (unitaires), dimensions L x W x Hh (u)
local function Poser(pc, centre, F, U, L, W, Hh)
    local c = pc.c
    local tx, ty, tz = pc.tx, pc.ty, pc.tz
    local sx, sy, sz = L / tx, W / ty, Hh / tz
    pc.m:SetUnpacked(sx, 0, 0, -sx * pc.cx, 0, sy, 0, -sy * pc.cy, 0, 0, sz, -sz * pc.cz, 0, 0, 0, 1)
    c:EnableMatrix("RenderMultiply", pc.m)
    MAT:SetForward(F)
    MAT:SetUp(U)
    MAT:SetRight(F:Cross(U))
    c:SetAngles(MAT:GetAngles())
    c:SetPos(centre)
end

local function NouveauRocher(k, yaw, bornes)
    local c = ClientsideModel(Mdl(k), RENDERGROUP_OPAQUE)
    if not IsValid(c) then return nil end
    c:DrawShadow(false)
    c:SetRenderBounds(Vector(-bornes, -bornes, -bornes), Vector(bornes, bornes, bornes))
    c.ArkDotonYaw = yaw
    if E.RT and E.RT.Habiller then E.RT.Habiller(c) c.RenderOverride = E.RT.DessinerRoche end
    -- meme texture et memes normales que roche_rt (retouches validees), reflet (phong) tres doux : banc 2, tache floue sur les grandes faces
    for i, nm in ipairs(c:GetMaterials() or {}) do
        if not string.find(nm, "contour", 1, true) then c:SetSubMaterial(i - 1, "slayn/arkaia/arkaia_doton/rt/roche_main") end
    end
    local mi, ma = c:GetModelBounds()
    local pc = { c = c, m = Matrix(), tx = max(ma.x - mi.x, 1), ty = max(ma.y - mi.y, 1), tz = max(ma.z - mi.z, 1),
                 cx = (mi.x + ma.x) * 0.5, cy = (mi.y + ma.y) * 0.5, cz = (mi.z + ma.z) * 0.5 }
    c:SetNoDraw(true)
    return pc
end

local function Retirer(m)
    for _, pc in ipairs(m.pieces) do if IsValid(pc.c) then pc.c:Remove() end end
    for _, pc in ipairs(m.tas or {}) do if IsValid(pc.c) then pc.c:Remove() end end
    m.pieces, m.tas = {}, {}
end

-- repere de la main -> monde
local function Monde(m, x, y, zz)
    return m.X * x + m.Y * y + Z * zz
end

-- rotation locale (tremblement) autour de x puis y du repere de la main (degres)
local function Tourner(ax, ay, x, y, zz)
    if ax ~= 0 then
        local c, s = cos(rad(ax)), sin(rad(ax))
        y, zz = y * c - zz * s, y * s + zz * c
    end
    if ay ~= 0 then
        local c, s = cos(rad(ay)), sin(rad(ay))
        x, zz = x * c + zz * s, -x * s + zz * c
    end
    return x, y, zz
end

-- ── effets du sol, poussiere, debris (fonctions des retouches validees), tous programmes a la creation ─────────────────────────────
local function Effets(m)
    local RT = E.RT
    if not RT then return end
    local T = H.T
    local s = m.s
    local TE = H.TEINTE
    -- debris differes : crees a l'heure (RT.Debris pose ses rochers des la creation, visibles pendant un « retard »)
    local function D(o)
        local r = o.retard
        if r and r > 0 then o.retard = nil timer.Simple(r, function() RT.Debris(o) end) else RT.Debris(o) end
    end
    local function P(x, y, zz) return s + Monde(m, x, y, zz) end
    -- banc 3 : bouffees basses coupees net par le sol vu d'en haut -> centre a 0,55 x la taille au-dessus du sol (bas = 0.55)
    -- 0 -> sortie : le sol tremble, se fend, les cailloux sautillent
    RT.Fissures({ pos = s, taille = 620, vie = 8.5 })
    RT.Secouer(5, T.sort + 0.1, 17)
    for i = 1, 16 do
        local an, r = math.Rand(0, 6.283), math.Rand(40, 330)
        D({ pos = s + Vector(cos(an) * r, sin(an) * r, 4), n = 2, v = 30, haut = 170, emin = 0.08, emax = 0.2, vie = 0.9, r0 = 6,
                    retard = math.Rand(0, T.sort - 0.1), g = 1300 })
    end
    for i = 1, 5 do
        local an = math.Rand(0, 6.283)
        RT.Poussiere({ pos = s + Vector(cos(an), sin(an), 0) * math.Rand(80, 260), n = 2, rayon = 30, taille = 90, bas = 0.55, vie = 1.1, monte = 12,
                       etale = 25, teinte = TE, retard = math.Rand(0, T.sort - 0.15) })
    end
    -- sortie : la main creve le sol (banc 1 : dalles soulevees et nuages hauts cachaient la main -> poussiere RASANTE et breve seulement,
    -- gerbe de terre moderee) ; la terre fendue reste
    local ts = T.sort
    RT.Fissures({ pos = s, taille = 1150, vie = 9, retard = ts })
    RT.Secouer(20, 0.5, 22, ts)
    RT.Secouer(8, 1.2, 14, ts + 0.1)
    D({ pos = s + Vector(0, 0, 30), n = 6, v = 300, vmin = 0.5, haut = 520, emin = 0.45, emax = 0.9, vie = 3.2, r0 = 200, g = 1500, retard = ts })
    D({ pos = s + Vector(0, 0, 30), n = 18, v = 380, vmin = 0.4, haut = 640, emin = 0.12, emax = 0.3, vie = 2.8, r0 = 180, g = 1500, retard = ts + 0.03 })
    RT.Poussiere({ pos = s, n = 14, rayon = 230, anneau = true, taille = 150, bas = 0.55, vie = 1.1, monte = 4, etale = 520, frein = 1.8, teinte = TE, retard = ts + 0.02 })
    -- fermeture : claquement, air chasse au sol sous le poing, eclats
    local tf = T.ferme + 0.30
    local hF = H.H_FERME
    local cen = P(55, 0, hF + 70)
    RT.Secouer(24, 0.4, 25, tf)
    RT.Secouer(9, 1.0, 15, tf + 0.08)
    RT.Poussiere({ pos = P(50, 0, 0), n = 8, rayon = 170, anneau = true, taille = 120, bas = 0.55, vie = 0.9, monte = 4, etale = 340, frein = 1.8, teinte = TE, retard = tf })
    D({ pos = cen + Vector(0, 0, 60), n = 12, v = 200, vmin = 0.4, haut = 220, emin = 0.08, emax = 0.2, vie = 2.0, r0 = 90, g = 1300, retard = tf })
    -- serrage : a chaque tic, eclats qui se detachent du poing et tombent
    local n = 0
    for t = T.serre, T.ecrase - 0.1, H.TIC do
        n = n + 1
        local P0 = H.Pose(t + 0.05)
        for j = 1, 2 do
            local q = P0[#H.PAUME + 2 + #H.DOIGTS + ((n * 3 + j * 5) % (#H.DOIGTS * 5)) + 1]
            if q then
                local w = s + Monde(m, q[1], q[2], q[3] + hF)
                D({ pos = w, n = 3, v = 60, vmin = 0.3, haut = 70, emin = 0.05, emax = 0.14, vie = 1.5, r0 = 16, g = 1300, retard = t })
            end
        end
        RT.Secouer(6, 0.22, 24, t)
    end
    -- effritement : le poing se brise, les rochers tombent, l'avant-bras s'enfonce ; poussiere, eclats, sol fendu qui reste
    local te = T.ecrase
    RT.Secouer(30, 0.55, 21, te)
    RT.Secouer(11, 1.8, 12, te + 0.1)
    D({ pos = cen, n = 18, v = 240, vmin = 0.4, haut = 300, emin = 0.15, emax = 0.4, vie = 3.0, r0 = 110, g = 1300, retard = te })
    D({ pos = cen, n = 22, v = 300, vmin = 0.3, haut = 380, emin = 0.05, emax = 0.12, vie = 2.4, r0 = 120, g = 1300, retard = te + 0.02 })
    RT.Poussiere({ pos = s, n = 16, rayon = 200, anneau = true, taille = 250, bas = 0.55, vie = 2.4, monte = 22, etale = 480, frein = 1.3, teinte = TE, retard = te + 0.25 })
    RT.Poussiere({ pos = cen, hauteur = hF + 20, n = 6, rayon = 100, anneau = true, taille = 200, bas = 0, vie = 1.6, monte = 25, etale = 160, frein = 1.6, teinte = TE, retard = te + 0.05 })
    RT.Colonne({ pos = P(-190, 0, 0), n = 3, base = 115, pas = 70, taille = 190, vie = 1.9, vz = 110, monte = 35, teinte = TE, retard = te + 0.3 })
    RT.Fissures({ pos = s, taille = 900, vie = 6.5, retard = te + 0.3 })
end
-- tas de roches au pied de l'avant-bras (cache la coupe au sol), pousse avec la sortie, reste, s'enfonce a la fin
local function Tas(m)
    local T = H.T
    m.tas = {}
    -- point ou l'avant-bras entre dans le sol, main levee (H_OUVERT)
    local B = H.BRAS
    local fx, fz = -cos(rad(-B.pitch)), -sin(rad(-B.pitch))
    local s_ = ((H.H_OUVERT + H.H_FERME) * 0.5 + B.o[3]) / -fz
    local ex = B.o[1] + fx * s_
    m.entree = m.s + Monde(m, ex, 0, 0)
    for i = 1, 9 do
        local pc = NouveauRocher(((i % 2) == 0) and 4 or 3, m.yaw, 400)
        if pc then
            local an = i / 9 * 6.283 + math.Rand(-0.15, 0.15)
            local r = math.Rand(62, 100)
            local q = Sol(m.entree + Vector(cos(an) * r * 1.15, sin(an) * r, 0), 260)
            local e = math.Rand(32, 62)
            pc.base = q
            pc.F = Vector(cos(an + 1.3), sin(an + 1.3), math.Rand(-0.3, 0.3)):GetNormalized()
            pc.U = (Z - pc.F * pc.F:Dot(Z)):GetNormalized()
            pc.dims = { e * math.Rand(1.2, 1.7), e * math.Rand(0.9, 1.2), e * math.Rand(0.6, 0.9) }
            pc.t0 = T.sort + 0.05 + math.Rand(0, 0.2)
            m.tas[#m.tas + 1] = pc
        end
    end
end

local function NouvelleMain(pos, yaw)
    local s = Sol(pos)
    local a = Angle(0, yaw, 0)
    local m = { t0 = CurTime(), s = s, yaw = yaw, X = a:Forward(), Y = -a:Right(), pieces = {}, P = {}, id = math.random(1, 1e6) }
    local P0 = H.Pose(0)
    for i = 1, H.N_PIECES do
        local g = P0[i] and P0[i][13] or "paume"
        local k = (g == "doigt" or g == "pouce") and ((i % 2) + 1) or (g == "jointure" and 4) or (g == "bras" and 2) or ((i % 3) + 3)
        local pc = NouveauRocher(k, yaw, 900)
        if pc then
            pc.roll = rad((i * 137) % 360)
            m.pieces[i] = pc
        end
    end
    Tas(m)
    Effets(m)
    MAINS[#MAINS + 1] = m
    H.Derniere = m
    return m
end

-- effritement : chaque rocher devient un debris (vitesse vers l'exterieur du poing, culbute, rebond, reste, s'enfonce)
local function Briser(m, t)
    local cen = m.s + Monde(m, 40, 0, H.H_FERME + 60)
    for i, pc in ipairs(m.pieces) do
        local q = m.P[i]
        if q and IsValid(pc.c) and pc.pos then
            local genre = q[13]
            local p = pc.c:GetPos()
            local d = p - cen
            d.z = 0
            if d:LengthSqr() < 1 then d = VectorRand() d.z = 0 end
            d:Normalize()
            pc.vol = {
                p = Vector(pc.pos), F = Vector(pc.F), U = Vector(pc.U),
                v = (genre == "bras") and Vector(0, 0, -240) or (d * math.Rand(genre == "paume" and 30 or 70, genre == "paume" and 110 or 240) + Vector(0, 0, math.Rand(genre == "paume" and 0 or 60, genre == "paume" and 80 or 230))),
                ax = VectorRand():GetNormalized(), w = (genre == "bras") and 0 or math.Rand(50, 170) * (math.random() < 0.5 and -1 or 1),
                r = min(q[11], q[12]) * 0.42, sol = Sol(p, 400).z, rebond = 0, pose = false, bras = genre == "bras",
                fond = max(q[10], q[11], q[12]) * 1.1, t0 = t,
            }
        end
    end
end

local function TournerAutour(v, ax, a)       -- rotation de v autour de ax (unitaire), angle a (radians) : Rodrigues
    local c, s = cos(a), sin(a)
    return v * c + ax:Cross(v) * s + ax * (ax:Dot(v) * (1 - c))
end

local function MettreAJour(m, t, dt)
    local T = H.T
    if t < T.sort - 0.08 then
        for _, pc in ipairs(m.pieces) do if IsValid(pc.c) then pc.c:SetNoDraw(true) end end
    elseif t < T.ecrase then
        local P = H.Pose(t, m.P)
        local h = H.Hauteur(t)
        local ax, ay = H.Tremble(t)
        local base = m.s + Z * h
        for i, pc in ipairs(m.pieces) do
            local q = P[i]
            if q and IsValid(pc.c) then
                local cx, cy, cz = Tourner(ax, ay, q[1] - 40, q[2], q[3])
                local fx, fy, fz = Tourner(ax, ay, q[4], q[5], q[6])
                local ux, uy, uz = Tourner(ax, ay, q[7], q[8], q[9])
                local F = Monde(m, fx, fy, fz)
                local U = Monde(m, ux, uy, uz)
                U = U * cos(pc.roll) + F:Cross(U) * sin(pc.roll)
                pc.pos = base + Monde(m, cx + 40, cy, cz)
                pc.F, pc.U = F, U
                Poser(pc, pc.pos, F, U, q[10], q[11], q[12])
                pc.c:SetNoDraw(false)
            end
        end
        -- ombre douce de la main au sol
        if E.RT and E.RT.OmbreMur then
            local k = H.Lisse(T.sort, T.leve, t) * 0.9
            E.RT.OmbreMur("hiden_main_" .. m.id, m.s + Monde(m, 30, 0, 0), m.X, 430, 330, k)
        end
    else
        if not m.brise then m.brise = true Briser(m, t) end
        local g = 1100
        for i, pc in ipairs(m.pieces) do
            local v = pc.vol
            if v and IsValid(pc.c) then
                local a = t - v.t0
                if v.bras then
                    v.p = v.p + v.v * dt
                elseif not v.pose then
                    v.v.z = v.v.z - g * dt
                    v.p = v.p + v.v * dt
                    if v.p.z - v.r <= v.sol then
                        v.p.z = v.sol + v.r
                        if v.v.z < -120 and v.rebond < 1 then
                            v.v = Vector(v.v.x * 0.45, v.v.y * 0.45, -v.v.z * 0.22)
                            v.w = v.w * 0.4
                            v.rebond = v.rebond + 1
                        else
                            v.pose = true
                        end
                    end
                    if v.w ~= 0 then
                        local ang = rad(v.w * dt)
                        v.F = TournerAutour(v.F, v.ax, ang)
                        v.U = TournerAutour(v.U, v.ax, ang)
                    end
                end
                local enf = (a > 1.9) and v.fond * H.Lisse(1.9, 3.3, a) or 0
                local q = m.P[i]
                Poser(pc, v.p - Z * enf, v.F, v.U, q[10], q[11], q[12])
                pc.c:SetNoDraw(a > 3.3)
            end
        end
    end
    -- tas au pied de l'avant-bras
    for _, pc in ipairs(m.tas) do
        if IsValid(pc.c) then
            local a = t - pc.t0
            if a < 0 or t > T.ecrase + 3.2 then pc.c:SetNoDraw(true)
            else
                local k = 1 - (1 - min(a / 0.22, 1)) ^ 3
                local d = pc.dims
                local enf = (1 - k) * d[3] * 1.2 + H.Lisse(T.ecrase + 1.6, T.ecrase + 3.2, t) * d[3] * 1.3
                Poser(pc, pc.base + Z * (d[3] * 0.25 - enf), pc.F, pc.U, d[1], d[2], d[3])
                pc.c:SetNoDraw(false)
            end
        end
    end
end

hook.Add("Think", "ArkDotonHidenMain", function()
    if #MAINS == 0 then return end
    local now = CurTime()
    local dt = min(FrameTime(), 0.05)
    for i = #MAINS, 1, -1 do
        local m = MAINS[i]
        local t = now - m.t0
        if t > H.T.ecrase + 3.6 then
            Retirer(m)
            table.remove(MAINS, i)
        else
            local ok, err = pcall(MettreAJour, m, t, dt)
            if not ok then
                ErrorNoHalt("[ArkDoton Hiden] " .. tostring(err) .. "\n")
                Retirer(m)
                table.remove(MAINS, i)
            end
        end
    end
end)

hook.Add("PostCleanupMap", "ArkDotonHidenMain", function()
    for i = #MAINS, 1, -1 do Retirer(MAINS[i]) MAINS[i] = nil end
end)

-- outils partages avec le dome (cl_hiden_dome.lua)
H.Outils = { NouveauRocher = NouveauRocher, Poser = Poser, Sol = Sol, TournerAutour = TournerAutour }
function H.Main(pos, yaw) return NouvelleMain(pos, yaw or 0) end
E.FX_LUA["arkaia_doton_hiden_main"] = function(pos, ang) NouvelleMain(pos, ang and ang.y or 0) end

