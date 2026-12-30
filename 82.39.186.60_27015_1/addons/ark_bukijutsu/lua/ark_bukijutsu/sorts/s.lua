-- oink.industries
-- lua source: addons/ark_bukijutsu/lua/ark_bukijutsu/sorts/s.lua
-- BUKIJUTSU RANG S de TenTen : l'ARCHE de papier et la pluie de kunai (V10 validee par Toshi le 09/12/2026 ; version allegee, meme image).
--   0,12 s  le rouleau du jeu apparait dans sa main ; 0,32 s elle le lance : il deroule une arche de papier (4 400 x 2 200 u) ;
--   2,17 s  le sceau s'allume ; 2,42 -> 7,42 s  2 400 kunai sortent du papier et tombent dans la zone ; derniere salve a 8,1 s ;
--   8,77 s  le papier se renroule ; 9,67 s plus rien (kunai plantes jusqu'a ~11 s). Elle garde la main : jamais bloquee.
local B = ARK_BUKIJUTSU
local S = { duree = 12.3, retard = 0, recharge = 16 }
B.SORTS.s = S
S.Actif = function() return B.CVAR_S ~= nil and B.CVAR_S:GetBool() end
local sin, cos, floor, max, min, pi, abs, sqrt = math.sin, math.cos, math.floor, math.max, math.min, math.pi, math.abs, math.sqrt
local Clamp = math.Clamp
local Z = Vector(0, 0, 1)
local FPS = 30

-- ---------------------------------------------------------------------------------------------------- horloge (s apres T0)
local T_APPAR = 0.12                      -- le rouleau du jeu apparait (pof) dans la main qui monte et y reste 0,2 s
local T_LACHER = 0.32                     -- elle le lance (bras leve) : il part DROIT DEVANT et dessine l'arche
local D_VOL = 1.70                        -- vol du rouleau le long de l'arche (il se deroule derriere lui), du pied proche au pied loin
local T_POSE = T_LACHER + D_VOL           -- 2,02 : il retombe tout en face, au sol
local T_SOL = T_LACHER + 0.16             -- V8 : 0,48 : le rouleau lance touche le sol au pied proche, puis monte en deroulant
local T_SCEAU = T_POSE + 0.15             -- 2,17 : le sceau s'allume le long du papier, la ligne de chakra bleue aussi
local T_FLOT0 = T_SCEAU + 0.25            -- 2,42 : premiers kunai
local D_FLOT = 5.0                        -- flot continu de toute la longueur du rouleau
local T_FLOT1 = T_FLOT0 + D_FLOT          -- 7,42 : derniers kunai
local T_FERME = T_FLOT1 + 1.35            -- 8,52 : les derniers kunai sont tombes : le papier se renroule (pied proche -> pied loin)
local D_FERME = 0.90
local T_DISP = T_FERME + D_FERME          -- 9,42 : les deux embouts se rejoignent au pied loin : pof, plus rien
local VIE_PLANTE = 2.6                    -- STICK du kunai du jeu (2,6 s), + 0 a 0,6 s
-- ---------------------------------------------------------------------------------------------------- arche (dessin de Toshi)
local L_ARCHE, H_ARCHE = 4400, 2200       -- pied loin a 4 400 u du pied proche (raccourci par un mur, jamais sous 1 400) ; sommet 3 000 u
local L_MIN = 1400
local X_COTE = 230                        -- V7 essai 2 : plan de l'arche decale a DROITE de la lanceuse (vue du joueur degagee)
local X_PIED = 220                        -- le pied proche est AU SOL juste devant le lanceur (essai 7 : 110 -> 170, elle ne le traverse plus en marchant)
local W = 130                             -- largeur du papier (dans le plan de l'arche : bande epaisse de profil, comme le dessin)
local K_RL = W / 26.9                     -- echelle des embouts (rouleau du jeu : papier 23,3 u, dos 26,9 u, rouleau 29,3 u de long)
local X_ZONE0 = 280                       -- la pluie (et les degats) commence a 280 u devant elle
local H_B0, H_B1 = 52, 68                 -- V9 : hauteur des bouts du papier (poitrine) : rien ne touche le sol
local K_MAIN = 1.16                       -- V9 : echelle du petit rouleau lance (taille de sa main, independante de la largeur du papier)
local P_SALVE = 0.82                      -- V9 : les 18 derniers % des kunai forment la derniere salve
local T_CHOC = T_FLOT1 + 0.72             -- V9 : la derniere salve s'abat
local D_RAF = 0.50                        -- V9 : vol d'un kunai de rafale (vise une cible)
local LAT = 800                           -- demi-largeur de la zone sous l'arche
local N = 2400                            -- kunai (essai 2 : 2 600 -> 2 400, cout)
local NS = 220                            -- echantillons de l'arche
local R_TOUCHE = 100
local KUNAI = { mdl = "models/ark_bukijutsu/a_kunai.mdl", ech = 0.75, len = 35 }   -- essai 5 : 0,85 -> 0,65 (« ~2 x trop grands ») ; essai 7 : 0,75 (« bruine »)   -- kunai du jeu (d06_01kni01), taille normale (D : 0,85)
-- geste (V5 essai 9, PASS) : 2tenspl1_atk 18-56 (SEQ_A3.deroule, mode 3) pris a l'image 9,5, bras leve par le fondu d'entree
local GA_LANCER, GD_LANCER = 11 / FPS, 0.30
local DECAL_LANCER, XF_LANCER = 9.5 / FPS, 11.6 / FPS
S.T_LANCE, S.T_POSE, S.T_SCEAU, S.T_FLOT0, S.T_FLOT1, S.T_FERME, S.T_DISP = T_LACHER, T_POSE, T_SCEAU, T_FLOT0, T_FLOT1, T_FERME, T_DISP
S.L_ARCHE, S.H_ARCHE, S.W, S.N = L_ARCHE, H_ARCHE, W, N

-- ---------------------------------------------------------------------------------------------------- partage client / serveur
-- Pl = { Q0 (pied proche, sol), Q1 (pied loin, sol) : entiers ; Ha : hauteur ; graine } : memes nombres des deux cotes.
-- Bord EXTERIEUR de l'arche : Q0 -> Q1 en sin^0,7 (pieds presque verticaux, sommet arrondi) ; le papier va du bord exterieur vers
-- l'interieur (largeur W dans le plan vertical de l'arche) ; ecriture du jeu cote +r (cote du plan de profil), dos vert cote -r.
-- V10 : hauteur relative du demi-cercle a la fraction s du sol (sert au controle du plafond ; majore l'arc reel)
local function FormeArche(s) s = 2 * Clamp(s, 0, 1) - 1 return sqrt(max(0, 1 - s * s)) end
-- largeur du papier a la fraction de longueur a : il s'affine vers le pied proche (pres d'elle), pleine largeur ailleurs
local function Largeur(a) return W end                                        -- V8 : largeur CONSTANTE (plus de fuseau en bas)
-- V9 : heures d'ARRIVEE des rafales sur chaque cible (4 kunai serres puis un temps, jusqu'a 9 kunai presque sans temps)
local RAF = {}
do
    local t0, t1 = T_FLOT0 + 0.75, T_FLOT1 + 0.90
    local tt = t0
    while tt < t1 do
        local p = (tt - t0) / (t1 - t0)
        for _ = 1, floor(4 + 5 * p) do
            RAF[#RAF + 1] = tt
            tt = tt + 0.05 - 0.015 * p
        end
        tt = tt + 0.20 - 0.10 * p
    end
end
-- V9 : q est-il dans la zone de la pluie (meme superellipse que les points de chute) ?
local function DansZone(Pl, q)
    local dx, dy = q.x - Pl.Q0.x, q.y - Pl.Q0.y
    local x = (dx * Pl.f.x + dy * Pl.f.y - (X_ZONE0 + Pl.Lg) / 2) / ((Pl.Lg - X_ZONE0) / 2)
    local y = (dx * Pl.r.x + dy * Pl.r.y) / LAT
    return x * x * x * x + y * y * y * y <= 1
end
local function Zone(Pl)
    local d = Pl.Q1 - Pl.Q0
    d.z = 0
    Pl.Lg = d:Length()
    d:Normalize()
    Pl.f = d
    Pl.r = Vector(d.y, -d.x, 0)
    local E, cum = {}, {}
    cum[0] = 0
    local c2 = Pl.Lg / 2                                                     -- V10 : arc de cercle par les 2 bouts, de fleche Ha (au plus un demi-cercle)
    local fl = min(Pl.Ha, c2)
    local Ray = (c2 * c2 + fl * fl) / (2 * fl)
    local ouv = math.atan2(c2, Ray - fl)                                     -- demi-ouverture
    Pl.X, Pl.Ray = {}, Ray
    for i = 0, NS do
        local an = ouv * (2 * i / NS - 1)                                    -- pas egal le long de l'arc
        local x = c2 + Ray * sin(an)
        if i == 0 then x = 0 elseif i == NS then x = Pl.Lg end
        local h = (i == 0 or i == NS) and 0 or Ray * cos(an) - (Ray - fl)
        local P = Pl.Q0 + Pl.f * x + Z * ((Pl.Q1.z - Pl.Q0.z) * x / Pl.Lg + h)
        E[i], Pl.X[i] = P, x
        if i > 0 then cum[i] = cum[i - 1] + P:Distance(E[i - 1]) end
    end
    Pl.E, Pl.cum, Pl.long = E, cum, cum[NS]
    Pl.Nin = {}                                                              -- normale INTERIEURE (dans le plan de l'arche)
    for i = 0, NS do
        local T = E[min(NS, i + 1)] - E[max(0, i - 1)]
        T:Normalize()
        local n = Pl.r:Cross(T)
        if n:Dot(Z) > 0 and i > 0 and i < NS then n = -n end
        if (i == 0 and n:Dot(Pl.f) < 0) or (i == NS and n:Dot(Pl.f) > 0) then n = -n end
        n:Normalize()
        Pl.Nin[i] = n
    end
    Pl.Psommet = E[floor(NS / 2)]
end
S.Zone = Zone
-- point de l'arche a la fraction de LONGUEUR a (0..1) : bord exterieur, normale interieure, tangente (vers le pied loin)
local function Arche(Pl, a)
    local L = Clamp(a, 0, 1) * Pl.long
    local lo, hi = 0, NS
    while hi - lo > 1 do
        local m = floor((lo + hi) / 2)
        if Pl.cum[m] < L then lo = m else hi = m end
    end
    local seg = Pl.cum[hi] - Pl.cum[lo]
    local x = seg > 0 and (L - Pl.cum[lo]) / seg or 0
    local P = Pl.E[lo] + (Pl.E[hi] - Pl.E[lo]) * x
    local n = Pl.Nin[lo] + (Pl.Nin[hi] - Pl.Nin[lo]) * x
    n:Normalize()
    local T = Pl.E[hi] - Pl.E[lo]
    T:Normalize()
    return P, n, T
end
S.Arche = Arche
-- fraction de longueur ou se trouve x (le long de l'axe, depuis Q0)
local function AdeX(Pl, x)
    local lo, hi, X = 0, NS, Pl.X
    while hi - lo > 1 do
        local m = floor((lo + hi) / 2)
        if X[m] < x then lo = m else hi = m end
    end
    local fr = Clamp((x - X[lo]) / max(1e-6, X[hi] - X[lo]), 0, 1)
    return (Pl.cum[lo] + (Pl.cum[hi] - Pl.cum[lo]) * fr) / Pl.long
end

-- kunai : point de chute G reparti dans la zone sous l'arche (spirale de Vogel sur une superellipse), sortie du papier JUSTE AU-DESSUS
-- (meme position le long de l'arche, bas du papier, cote ecrit si G est a droite, cote dos sinon), heure de sortie (flot regulier,
-- ordre melange), duree de vol, inclinaison une fois plante
if SERVER then
    -- par etapes (j0 -> j1, puis KunaiFin), un peu a chaque tick ; 10/12 : en nombres, tables reprises d'un lancer a l'autre
    local RENDUS = {}
    local H_ = B.H or function(i, g) local x = sin(i * 12.9898 + (g or 0) * 78.233) * 43758.5453 return x - floor(x) end
    local function KunaiPas(Pl, j0, j1)
        local g, Lg = Pl.graine, Pl.Lg
        local K = Pl.Kp
        if not K then
            K = table.remove(RENDUS) or { A = {}, ordre = {} }
            Pl.Kp = K
            local A = K.A
            for i = 0, NS do                                                  -- arche et normales en nombres
                local P, n = Pl.E[i], Pl.Nin[i]
                local q = i * 6
                A[q + 1], A[q + 2], A[q + 3], A[q + 4], A[q + 5], A[q + 6] = P.x, P.y, P.z, n.x, n.y, n.z
            end
        end
        local A, cum = K.A, Pl.cum
        local xc, aL = (X_ZONE0 + Lg) / 2, (Lg - X_ZONE0) / 2
        local q0x, q0y, q0z, fx, fy, rx, ry = Pl.Q0.x, Pl.Q0.y, Pl.Q0.z, Pl.f.x, Pl.f.y, Pl.r.x, Pl.r.y
        local dz = Pl.Q1.z - H_B1 - q0z + H_B0
        for j = j0, j1 do
            local rr = sqrt((j - 0.5) / N)
            local th = j * 2.3999632 + g * 0.0137
            local ca, sa = cos(th), sin(th)
            local rs = (ca ^ 4 + sa ^ 4) ^ -0.25
            local gx = xc + ca * rr * rs * aL * (1 + (H_(j, g) - 0.5) * 0.03)
            local gy = sa * rr * rs * LAT * (1 + (H_(j + 7001, g) - 0.5) * 0.03)
            local Gx, Gy, Gz = q0x + fx * gx + rx * gy, q0y + fy * gx + ry * gy, q0z + dz * Clamp(gx / Lg, 0, 1) - H_B0   -- V9 : au SOL
            local j13 = j * 13
            local a = Clamp(AdeX(Pl, Clamp(gx + (H_(j13 + 2 * 1543, g) - 0.5) * 160, Lg * 0.05, Lg * 0.95)), 0.06, 0.94)
            local L, lo, hi = a * Pl.long, 0, NS                              -- point de l'arche a la fraction de longueur a
            while hi - lo > 1 do
                local m = floor((lo + hi) / 2)
                if cum[m] < L then lo = m else hi = m end
            end
            local seg = cum[hi] - cum[lo]
            local x = seg > 0 and (L - cum[lo]) / seg or 0
            local p, q = lo * 6, hi * 6
            local n1, n2, n3 = A[p + 4] + (A[q + 4] - A[p + 4]) * x, A[p + 5] + (A[q + 5] - A[p + 5]) * x, A[p + 6] + (A[q + 6] - A[p + 6]) * x
            local l = 6 / sqrt(n1 * n1 + n2 * n2 + n3 * n3)
            local u = W * 0.45 * Clamp(gy / LAT * 0.7 + (H_(j13 + 3 * 1543, g) - 0.5) * 0.9, -1, 1)     -- V7 : face du dessous, sur toute la largeur
            local Ex, Ey, Ez = A[p + 1] + (A[q + 1] - A[p + 1]) * x + n1 * l + rx * u, A[p + 2] + (A[q + 2] - A[p + 2]) * x + n2 * l + ry * u, A[p + 3] + (A[q + 3] - A[p + 3]) * x + n3 * l
            local c = K[j]
            if not c then c = { i = j, Gx = 0, Gy = 0, Gz = 0, Ex = 0, Ey = 0, Ez = 0, df = 0, te = 0, ti = 0 } K[j] = c end
            c.Gx, c.Gy, c.Gz, c.Ex, c.Ey, c.Ez = Gx, Gy, Gz, Ex, Ey, Ez
            c.df = 0.36 + sqrt((Gx - Ex) ^ 2 + (Gy - Ey) ^ 2 + (Gz - Ez) ^ 2) / 3400                    -- V10 : meme heure de chute qu en V9
        end
    end
    local function KunaiFin(Pl)
        local K, g = Pl.Kp, Pl.graine
        local ordre = K.ordre
        for j = 1, N do ordre[j] = j end
        for i = N, 2, -1 do
            local j2 = floor(H_(i * 3 + 977, g) * i) + 1
            ordre[i], ordre[j2] = ordre[j2], ordre[i]
        end
        for q = 1, N do
            local c = K[ordre[q]]
            local u = (q - 1 + 0.8 * H_(c.i * 17 + 3, g)) / N                 -- V9 : le debit monte (x 2,6), puis derniere salve
            if u < P_SALVE then u = 0.93 * (sqrt(0.3025 + 1.8 * u / P_SALVE) - 0.55) / 0.9
            else u = 0.945 + 0.055 * (u - P_SALVE) / (1 - P_SALVE) end
            c.te = T_FLOT0 + D_FLOT * u
            c.ti = c.te + c.df
        end
        Pl.K = K
    end
    local function Sol(p, h, bas)
        local tr = util.TraceLine({ start = p + Z * (h or 300), endpos = p - Z * (bas or 1500), mask = MASK_SOLID_BRUSHONLY })
        return tr.Hit and tr.HitPos or nil
    end
    -- arche : du pied proche (au sol, juste devant elle) DROIT DEVANT (cap du regard) jusqu'au pied loin (au sol, meme niveau) ; mur ->
    -- arche raccourcie (jamais sous L_MIN) ; plafond -> plus basse ; aucune cible choisie par le code (pas d'auto-lock)
    local function ArcheVisee(p)
        local pos = p:GetPos()
        local fh = Angle(0, p:EyeAngles().y, 0):Forward()
        fh.z = 0
        fh:Normalize()
        local rh = Vector(fh.y, -fh.x, 0)                                     -- droite de la visee (meme sens que Pl.r)
        local q0 = pos + fh * X_PIED + rh * X_COTE
        local Q0 = Sol(q0, 80, 300) or Vector(q0.x, q0.y, pos.z)
        local o = pos + rh * X_COTE + Z * 96
        local tr = util.TraceLine({ start = o, endpos = o + fh * (L_ARCHE + X_PIED), filter = p, mask = MASK_SOLID_BRUSHONLY })
        local Lg = L_ARCHE
        if tr.Hit and not tr.HitSky then Lg = max(L_MIN, (tr.HitPos - o):Length() - X_PIED - 90) end
        local q = Q0 + fh * Lg
        local Q1 = Sol(q, 300, 900) or Sol(q, 900, 1800) or Vector(q.x, q.y, Q0.z)
        local Ha = H_ARCHE
        for _, w in ipairs({ 0.15, 0.3, 0.5, 0.7, 0.85 }) do                 -- plafond (le ciel ne compte pas)
            local b = Q0 + fh * (Lg * w) + Z * 40
            local t2 = util.TraceLine({ start = b, endpos = b + Z * (H_ARCHE + 300), mask = MASK_SOLID_BRUSHONLY })
            if t2.Hit and not t2.HitSky then Ha = min(Ha, (t2.HitPos.z - b.z - 140) / max(0.3, FormeArche(w))) end
        end
        Ha = max(500, min(Ha, Lg / 2))                                        -- V10 : arche raccourcie par un mur : jamais plus pliee qu'un demi-cercle
        local function Ent(v) return Vector(math.Round(v.x), math.Round(v.y), math.Round(v.z)) end
        return Ent(Q0 + Z * H_B0), Ent(Q1 + Z * H_B1), math.Round(Ha)          -- V9 : bouts a hauteur de poitrine
    end

    -- sons du jeu (aucun son au meme fichier ET a la meme hauteur deux fois de suite)
    local SONS_LANCEUR = {
        { 0.04, "s_pl_se_swing_midium_01.wav", 98, 0.55 }, { T_APPAR - 0.02, "s_change.wav", 112, 0.35 }, { T_APPAR + 0.04, "s_makimono_open1.wav", 108, 0.45 },
        { T_LACHER - 0.02, "s_pl_se_swing_revs_00.wav", 96, 0.6 }, { T_LACHER + 0.01, "s_pl_se_wing.wav", 104, 0.5 },
    }
    local TIRS = { { "s_pl_se_throw_kunai_00.wav", 0.42 }, { "s_kunai_swing.wav", 0.5 }, { "s_pl_se_throw_kunai_01.wav", 0.42 }, { "s_pl_se_shuriken.wav", 0.32 } }
    local HAUT_T = { 100, 108, 94, 104, 112, 97, 106, 91, 110, 102 }
    local CHUTES = { { "s_kunai_hitwall.wav", 0.5 }, { "s_kunai_miss.wav", 0.42 }, { "s_pl_se_hit_kunai_00.wav", 0.38 }, { "s_kunai_hitwall.wav", 0.45 },
        { "s_pl_se_hit_kunai_02.wav", 0.36 }, { "s_kunai_hit2.wav", 0.34 } }
    local HAUT_C = { 98, 106, 92, 103, 110, 95, 101, 108, 89 }
    local SONS_TOUCHE = { "s_kunai_hit.wav", "s_pl_se_hit_kunai_02.wav", "s_kunai_hit2.wav", "s_pl_se_hit_kunai_00.wav", "s_pl_se_hit_kunai_01.wav" }
    local HAUT_TOUCHE = { 101, 106, 97, 103, 109, 95 }

    function S.Preparer(e, p)
        local T0 = e:GetT0() - CurTime()
        local SEQ_L = B.SEQ_A3 and B.SEQ_A3.deroule
        if SEQ_L then                                                        -- « parchemin leve » (haut du corps, dos redresse)
            timer.Simple(max(0, T0), function()
                if not (IsValid(p) and IsValid(e) and p:Alive()) then return end
                if B.ProxyCoupe() then B.GesteReel(p, SEQ_L, XF_LANCER, GD_LANCER) return end   -- 12/12 : vrai modele, pas de proxy
                net.Start("ArkBukijutsu_Anim")
                net.WriteEntity(p)
                net.WriteString(SEQ_L)
                net.WriteFloat(CurTime() - DECAL_LANCER)
                net.WriteFloat(XF_LANCER)
                net.WriteFloat(0.22)                                          -- essai 6 : le bras MONTE par ce fondu
                net.WriteFloat(0.30)                                          -- essai 8 : redescente plus vive (0,45 : bras raide en T)
                net.WriteFloat(GA_LANCER)
                net.WriteFloat(GD_LANCER)
                net.WriteUInt(3, 2)
                B.Diffuser(p)
            end)
        end
        for _, s in ipairs(SONS_LANCEUR) do
            timer.Simple(max(0, T0 + s[1]), function() if IsValid(e) and IsValid(p) then B.Son(p, s[2], 80, s[3], s[4]) end end)
        end
        e.DegCible, e.Reac, e.NTouche = {}, {}, {}
    end

    local fin_gene = 0
    local function Gene(p, mv)
        if CurTime() > fin_gene then hook.Remove("SetupMove", "ArkBukijutsu_GeneS") return end
        local g = p.ArkBukijutsuGeneS
        if g and g.fin > CurTime() then
            local m = mv:GetMaxClientSpeed() * g.k
            mv:SetMaxClientSpeed(m)
            mv:SetMaxSpeed(m)
        end
    end

    local function Vivant(x) return IsValid(x) and (x:IsPlayer() and x:Alive() or x:IsNPC() or B.Invocation(x)) end   -- 18/12 : + invocations
    local function Cote(ent, src)
        local v = src - ent:GetPos()
        v.z = 0
        local yaw = ent:IsPlayer() and ent:EyeAngles().y or ent:GetAngles().y
        local rel = math.AngleDifference(math.deg(math.atan2(v.y, v.x)), yaw)
        return abs(rel) <= 50 and "face" or abs(rel) >= 130 and "dos" or rel > 0 and "gauche" or "droite"
    end
    local function Degats(e, p, ent, dg)
        local deja = e.DegCible[ent] or 0
        dg = min(dg, max(0, B.Val(e, "damage_max", B.CVAR_S_DEGMAX) - deja))
        if dg > 0 then
            e.DegCible[ent] = deja + dg
            B.Blesser(e, p, ent, dg)                                        -- porte du combat (sh_ark_bukijutsu.lua)
        end
        return dg
    end

    local function Lancer(e, p)
        local Pl = e.Pl
        Pl.Q0, Pl.Q1, Pl.Ha = ArcheVisee(p)
        Zone(Pl)
        net.Start("ArkBukijutsu_S_Zone")
        net.WriteEntity(e)
        net.WriteVector(Pl.Q0)
        net.WriteVector(Pl.Q1)
        net.WriteFloat(Pl.Ha)
        B.Diffuser(e, (Pl.Q0 + Pl.Q1) * 0.5)                                -- 12/12 : a qui voit la zone (avant : tout le serveur)
        Pl.jk = 0
        -- sons poses dans le monde (heure absolue) ; jamais le meme fichier a la meme hauteur deux fois de suite
        local T0 = e:GetT0()
        local function A(ts, pos, nom, pitch, vol)
            timer.Simple(max(0, T0 + ts - CurTime()), function() if IsValid(e) then B.SonA(pos, nom, 100, pitch, vol) end end)
        end
        local function Pt(a) return (Arche(Pl, a)) end
        A(T_SOL, Pl.Q0, "s_change.wav", 104, 0.55)                           -- V8 : il touche le sol au pied proche
        A(T_SOL + 0.03, Pl.Q0, "s_makimono_open1.wav", 92, 0.75)
        for k, x in ipairs({ { 0.12, "s_pl_se_paper2.wav", 100 }, { 0.30, "s_pl_se_wing.wav", 108 }, { 0.50, "s_pl_se_paper2.wav", 92 },
            { 0.68, "s_reppu.wav", 104 }, { 0.86, "s_pl_se_paper2.wav", 86 } }) do
            A(T_SOL + (T_POSE - T_SOL) * x[1], Pt(x[1]), x[2], x[3], 0.55)
        end
        A(T_POSE, Pl.Q1, "s_makimono_open2.wav", 88, 0.65)                   -- V9 : il s'arrete en l'air (plus de choc au sol)
        A(T_CHOC - 0.10, Pl.Q0 + Pl.f * (Pl.Lg * 0.5), "s_pl_se_groundhit2.wav", 84, 0.85)   -- V9 : derniere salve
        A(T_CHOC, Pl.Q0 + Pl.f * (Pl.Lg * 0.3), "s_boss_strikeground.wav", 96, 0.6)
        A(T_CHOC + 0.08, Pl.Q0 + Pl.f * (Pl.Lg * 0.7), "s_pl_se_break_rock_01.wav", 92, 0.6)
        timer.Simple(max(0, T0 + T_CHOC - CurTime()), function()             -- secousse de camera LEGERE
            if IsValid(e) then util.ScreenShake(Pl.Q0 + Pl.f * (Pl.Lg * 0.5), 4, 14, 0.9, Pl.Lg * 0.5 + 1200) end
        end)
        A(T_SCEAU, Pt(0.5), "s_pl_se_senko.wav", 100, 0.75)
        A(T_SCEAU + 0.04, Pt(0.25), "s_pl_se_kamatari1.wav", 104, 0.45)
        A(T_SCEAU + 0.08, Pt(0.75), "s_change.wav", 110, 0.4)
        local nt, tt = 0, T_FLOT0 + 0.02                                     -- tirs : ~11 par seconde, le long de l'arche
        while tt < T_FLOT1 do
            nt = nt + 1
            local x = TIRS[(nt - 1) % #TIRS + 1]
            A(tt, Pt(0.1 + 0.8 * B.H(nt + 50, Pl.graine)), x[1], HAUT_T[(nt - 1) % #HAUT_T + 1], x[2])
            tt = tt + 0.075 + 0.04 * B.H(nt, Pl.graine)
        end
        A(T_FERME, Pl.Q0, "s_makimono_open2.wav", 96, 0.6)
        A(T_FERME + D_FERME * 0.5, Pt(0.5), "s_pl_se_paper2.wav", 104, 0.45)
        A(T_DISP, Pl.Q0, "s_change.wav", 98, 0.6)                              -- essai 7 : le rouleau revient pres d'elle
    end

    -- V10 optimisee : les kunai du lancer, par etapes (150 par tick, puis melange, puis ordre des chutes) ; tout est pret avant le 1er impact
    local function Etape(e, Pl, presse)
        if Pl.jk < N then
            local j1 = presse and N or min(N, Pl.jk + 150)
            KunaiPas(Pl, Pl.jk + 1, j1)
            Pl.jk = j1
            return
        end
        if not Pl.K then KunaiFin(Pl) return end
        local C, L = {}, {}                                                   -- tri par casiers de 0,05 s
        local n = 0
        for _, c in ipairs(Pl.K) do
            local k = floor(c.ti * 20)
            if not C[k] then C[k] = {} end
            C[k][#C[k] + 1] = c
            if k > n then n = k end
        end
        local function Avant(x, y) return x.ti < y.ti end
        for k = 0, n do
            if C[k] then
                table.sort(C[k], Avant)
                for _, c in ipairs(C[k]) do L[#L + 1] = c end
            end
        end
        Pl.impacts, Pl.ii = L, 1
        local T0, nc = e:GetT0(), 0                                           -- chutes : un kunai sur 9 fait son bruit
        for q = 5, #L, 9 do
            local c = L[q]
            nc = nc + 1
            local x, h = CHUTES[(nc - 1) % #CHUTES + 1], HAUT_C[(nc - 1) % #HAUT_C + 1]
            timer.Simple(max(0, T0 + c.ti - CurTime()), function() if IsValid(e) then B.SonA(Vector(c.Gx, c.Gy, c.Gz), x[1], 100, h, x[2]) end end)
        end
    end

    -- un kunai tombe en G : toute cible a moins de R_TOUCHE u est touchee (AOE, jamais le lanceur)
    local D_REAC = 0.24                                                      -- V9 : 0,30 -> 0,24 (on voit la cible se faire cribler)
    local function Reagir(e, ent, src)
        local now = CurTime()
        if now - (e.Reac[ent] or -1) < D_REAC or not B.CVAR_S_REAC:GetBool() then return end
        e.Reac[ent] = now
        local n = (e.NTouche[ent] or 0) + 1
        e.NTouche[ent] = n
        local q = ent:GetPos()
        local cote = Cote(ent, src)
        local sq = B.SEQ_VICTIME and B.SEQ_VICTIME[cote]
        local fuite = q - src
        fuite.z = 0
        if fuite:LengthSqr() < 1 then fuite = Vector(1, 0, 0) end
        fuite:Normalize()
        if n % 5 == 0 and cote ~= "dos" and B.SEQ_VICTIME and B.SEQ_VICTIME.recul then
            sq = B.SEQ_VICTIME.recul                                          -- 1cmnsta1 : vacille et recule
            B.Pousser(ent, fuite * 150, e:GetLanceur())                     -- 18/12 : ARK_ApplyKnockback, refusee = sautee
            e.Reac[ent] = now + 0.30                                          -- on laisse voir le recul
        else
            B.Pousser(ent, fuite * 45, e:GetLanceur())                                       -- secousse a chaque touche
        end
        if sq then B.Anim(ent, sq, B.ANIMS[sq] and B.ANIMS[sq].duree or 14 / FPS, 0.04, 0.12, 0, 0, 0) end
        e.NHT = (e.NHT or 0) + 1
        if e.NHT % 2 == 1 then B.Son(ent, SONS_TOUCHE[(e.NHT - 1) / 2 % #SONS_TOUCHE + 1], 75, HAUT_TOUCHE[(e.NHT - 1) / 2 % #HAUT_TOUCHE + 1], 0.6) end
    end
    -- V9 : rafales : les cibles de la zone sont secouees de tous les cotes (aucun degat ici : ils viennent des kunai de la pluie)
    local function Cibles(Pl, p, t)
        if not Pl.cib or t >= Pl.tcib then
            Pl.tcib = t + 0.25
            Pl.cib = {}
            for _, ent in ipairs(ents.FindInSphere(Pl.Q0 + Pl.f * (Pl.Lg * 0.5), Pl.Lg * 0.5 + LAT + 300)) do
                if B.PeutToucher(p, ent) then Pl.cib[#Pl.cib + 1] = ent end     -- 18/12 : porte des cibles (sh_ark_bukijutsu.lua)
            end
        end
        return Pl.cib
    end
    local function Mitrailler(e, p, t, Pl)
        if t < RAF[1] or t > T_CHOC + 0.42 or t < (Pl.tm or 0) then return end
        local fin = t > T_CHOC + 0.30                                         -- essai 3 : la derniere salve finit par un recul
        Pl.tm = t + 0.08
        for _, ent in ipairs(Cibles(Pl, p, t)) do
            if Vivant(ent) and not B.Invocation(ent) and DansZone(Pl, ent:GetPos()) then   -- 18/12 : rafales sans degats, pas d'invocation
                if fin and not (e.Fini and e.Fini[ent]) then
                    e.Fini = e.Fini or {}
                    e.Fini[ent] = true
                    e.NTouche[ent], e.Reac[ent] = 4, -1                       -- la prochaine reaction est le recul (1cmnsta1)
                    Reagir(e, ent, ent:GetPos() + Angle(0, ent:IsPlayer() and ent:EyeAngles().y or ent:GetAngles().y, 0):Forward() * 100)
                end
                local an = ((e.NTouche[ent] or 0) * 2.4 + ent:EntIndex()) % (2 * pi)
                Reagir(e, ent, ent:GetPos() + Vector(cos(an), sin(an), 0) * 100)
            end
        end
    end
    local PX, PY, PZ, CB = {}, {}, {}, {}                                      -- cibles vivantes du tick et leurs positions
    local function Impact(e, p, c, n)
        local x, y, z = c.Gx, c.Gy, c.Gz
        for i = 1, n do
            local dx, dy = PX[i] - x, PY[i] - y
            if dx * dx + dy * dy <= R_TOUCHE * R_TOUCHE and abs(PZ[i] - z) <= 170 then
                local ent = CB[i]
                if Vivant(ent) then
                    local inv = B.Invocation(ent)                             -- 18/12 (Audit) : invocation = degats seulement
                    Degats(e, p, ent, B.Val(e, "damage", B.CVAR_S_DEG))
                    local gn = ent.ArkBukijutsuGeneS                          -- gene (ralenti) : seulement les kunai qui font des degats, comme V8
                    if not inv and B.CVAR_S_REAC:GetBool() and not (gn and gn.fin > CurTime()) then ent.ArkBukijutsuGeneS = { fin = CurTime() + 0.3, k = 0.45 } fin_gene = CurTime() + 0.3 hook.Add("SetupMove", "ArkBukijutsu_GeneS", Gene) end
                    if not inv then Reagir(e, ent, Vector(c.Ex, c.Ey, c.Ez)) end
                end
            end
        end
    end

    function S.Penser(e, t)
        local p = e:GetLanceur()
        e.Pl = e.Pl or { graine = e:GetGraine() or 1 }
        local Pl = e.Pl
        if Pl.mort or Pl.fini then return end
        if not Pl.Q0 then
            if t >= T_LACHER then
                if IsValid(p) and p:Alive() then Lancer(e, p) else Pl.mort = true end
            end
            return
        end
        if not Pl.impacts then
            Etape(e, Pl)
            while t >= T_FLOT0 and not Pl.impacts do Etape(e, Pl, true) end     -- (serveur tres lent : on finit avant le premier kunai)
            if not Pl.impacts then return end
        end
        local L = Pl.impacts
        Mitrailler(e, p, t, Pl)                                               -- (avant la fin de la pluie : Pl.fini)
        if Pl.ii <= #L and L[Pl.ii].ti <= t then
            local n = 0
            for _, ent in ipairs(Cibles(Pl, p, t)) do
                if Vivant(ent) then
                    local q = ent:GetPos()
                    n = n + 1
                    CB[n], PX[n], PY[n], PZ[n] = ent, q.x, q.y, q.z
                end
            end
            while Pl.ii <= #L and L[Pl.ii].ti <= t do
                Impact(e, p, L[Pl.ii], n)
                Pl.ii = Pl.ii + 1
            end
        end
        if Pl.ii > #L then
            Pl.fini = true
            timer.Simple(1, function() if #RENDUS < 3 then RENDUS[#RENDUS + 1] = Pl.Kp end end)       -- (les derniers bruits de chute sont passes)
        end
    end
    return
end

-- (le client dans sa propre fonction : Lua limite a 200 variables locales par fonction)
local function Client()
-- ======================================================================================================== CLIENT
-- V10 OPTIMISEE (09/12/2026) : MEME IMAGE que la V10 (preuve : outils\s\optim\equivalence.lua), moins d'appels :
--   calculs en nombres (plus un seul Vector par kunai et par image), listes plates reutilisees d'une image a l'autre ;
--   papier prepare par morceaux pendant qu'il se deroule (IMesh), puis seulement redessine ; kunai plantes fondus par paquets dans un
--   IMesh commun ; rien n'est calcule ni dessine hors du champ de la camera ; 2 400 kunai prepares par petites etapes ;
--   modeles, matrices et tableaux prets des l'entree en jeu ; aucun hook de dessin quand le sort ne tourne pas.
-- compilateur LuaJIT eteint pour tout ce bloc : ces boucles pleines d'appels au moteur le font recompiler sans fin (mesure bks89 : 3 ms par
-- image, puis 6 a 14 ms toutes les 0,3 s) ; interprete, le cout est regulier
if jit and jit.off then jit.off(true, true) end
local MAT = {
    tr = Material("ark_bukijutsu/fx/bk_trainee"), pointe = Material("ark_bukijutsu/fx/bk_pointe"), pof = Material("ark_bukijutsu/fx/bk_pof"),
    fumee2 = Material("ark_bukijutsu/fx/bk_b_fumee2"),
    -- V9 : impacts (textures Storm deja utilisees par les rangs A et B) et trainee de chakra bleue lisible sur le ciel (translucide)
    fumee = Material("ark_bukijutsu/fx/bk_b_fumee"), etoile = Material("ark_bukijutsu/fx/bk_b_etoile"), roc = Material("ark_bukijutsu/fx/bk_b_roc"),
    gerbe = Material("ark_bukijutsu/fx/bk_s_gerbe"), fissures = Material("ark_bukijutsu/fx/bk_b_fissures"), terre = Material("ark_bukijutsu/fx/bk_b_cratere"),
    chakra = CreateMaterial("ark_bk_s9_chakra", "UnlitGeneric", { ["$basetexture"] = "ark_bukijutsu/fx/bk_trainee", ["$translucent"] = "1",
        ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1" }),
}
local INVIS = "ark_bukijutsu/fx/bk_invisible"
local PO, NO, UD, TC, CO, AV = mesh.Position, mesh.Normal, mesh.UserData, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
local M_Debut, M_Fin, SetMat, Pousse, Retire = mesh.Begin, mesh.End, render.SetMaterial, cam.PushModelMatrix, cam.PopModelMatrix
local QUADS, TRIS, BANDE = MATERIAL_QUADS, MATERIAL_TRIANGLES, MATERIAL_TRIANGLE_STRIP
local atan2, ceil = math.atan2, math.ceil
local H_ = B.H
S.STATS = S.STATS or { n = 0, somme = 0, max = 0, armes = 0, fils = 0, maillage = "?" }
local P3, N3 = PO, NO                                                         -- 3 nombres (repli : un Vector reutilise, voir EssaiNombres)
local SIGNE_Y = 1                                                             -- sens de la colonne « droite » des matrices, lu dans le jeu

-- ------------------------------------------------------------------------------------------------ camera de l'image (nombres)
local CX, CY, CZ = 0, 0, 0
local CAM = Vector(0, 0, 0)
local LireCamera, Vu
do
local FX, FY, FZ, RX, RY, RZ, UX, UY, UZ = 1, 0, 0, 0, -1, 0, 0, 0, 1
local cH, sH, cV, sV = 0, 1, 0, 1
local tri_champ = true
S.TRI_CHAMP = true                                                            -- false : tout dessiner (essais)
function LireCamera()
    CAM = EyePos()
    CX, CY, CZ = CAM.x, CAM.y, CAM.z
    local a = EyeAngles()
    local f, r, u = a:Forward(), a:Right(), a:Up()
    FX, FY, FZ, RX, RY, RZ, UX, UY, UZ = f.x, f.y, f.z, r.x, r.y, r.z, u.x, u.y, u.z
    local v = S.TRI_CHAMP and render.GetViewSetup and render.GetViewSetup()
    tri_champ = v and v.fov and v.width and v.height and v.width > 0 and v.height > 0 or false
    if tri_champ then                                                         -- champ compte LARGE (+ 4 %, et 16:9 si le fov est donne en 4:3)
        local as = v.width / v.height
        local tf = math.tan(math.rad(min(170, v.fov)) / 2)
        local tu = math.tan(math.rad(min(170, v.fov_unscaled or v.fov)) / 2)
        local tH = max(tf, tu, tu * as * 0.75) * 1.04
        local tV = tH / min(as, v.aspect and v.aspect > 0 and v.aspect or as)
        cH = 1 / sqrt(1 + tH * tH)
        sH = tH * cH
        cV = 1 / sqrt(1 + tV * tV)
        sV = tV * cV
    end
end
-- la boule (x y z, rayon r) touche-t-elle le champ de la camera ?
function Vu(x, y, z, r)
    if not tri_champ then return true end
    x, y, z = x - CX, y - CY, z - CZ
    local p = x * FX + y * FY + z * FZ
    if p < -r then return false end
    local q = x * RX + y * RY + z * RZ
    if q < 0 then q = -q end
    if q * cH - p * sH > r then return false end
    q = x * UX + y * UY + z * UZ
    if q < 0 then q = -q end
    return q * cV - p * sV <= r
end
end

-- ------------------------------------------------------------------------------------------------ listes plates de carres
-- 20 nombres par carre : 4 coins, u0 v0 u1 v1 (libres pour un trait), r g b a ; les memes tables servent a toutes les images
local function Emettre(L, n, mat)
    if n == 0 then return end
    SetMat(mat)
    local d = 0
    while d < n do
        local lot = min(n - d, 2000)
        M_Debut(QUADS, lot)
        for k = d, d + lot - 1 do
            local i = k * 20
            local u0, v0, u1, v1, r, g, b, a = L[i + 13], L[i + 14], L[i + 15], L[i + 16], L[i + 17], L[i + 18], L[i + 19], L[i + 20]
            P3(L[i + 1], L[i + 2], L[i + 3]) TC(0, u0, v0) CO(r, g, b, a) AV()
            P3(L[i + 4], L[i + 5], L[i + 6]) TC(0, u1, v0) CO(r, g, b, a) AV()
            P3(L[i + 7], L[i + 8], L[i + 9]) TC(0, u1, v1) CO(r, g, b, a) AV()
            P3(L[i + 10], L[i + 11], L[i + 12]) TC(0, u0, v1) CO(r, g, b, a) AV()
        end
        M_Fin()
        d = d + lot
    end
end
-- coins c - d + h, c + d + h, c + d - h, c - d - h
local function Carre(L, n, x, y, z, dx, dy, dz, hx, hy, hz, u0, v0, u1, v1, r, g, b, a)
    local i = n * 20
    L[i + 1], L[i + 2], L[i + 3] = x - dx + hx, y - dy + hy, z - dz + hz
    L[i + 4], L[i + 5], L[i + 6] = x + dx + hx, y + dy + hy, z + dz + hz
    L[i + 7], L[i + 8], L[i + 9] = x + dx - hx, y + dy - hy, z + dz - hz
    L[i + 10], L[i + 11], L[i + 12] = x - dx - hx, y - dy - hy, z - dz - hz
    L[i + 13], L[i + 14], L[i + 15], L[i + 16], L[i + 17], L[i + 18], L[i + 19], L[i + 20] = u0, v0, u1, v1, r, g, b, a
    return n + 1
end
-- trait face camera de a (tete) a b (queue), demi-largeur w
local function Trait(L, n, ax, ay, az, bx, by, bz, w, r, g, b, a)
    local dx, dy, dz = bx - ax, by - ay, bz - az
    local ex, ey, ez = CX - (ax + bx) * 0.5, CY - (ay + by) * 0.5, CZ - (az + bz) * 0.5
    local sx, sy, sz = dy * ez - dz * ey, dz * ex - dx * ez, dx * ey - dy * ex
    local l = sx * sx + sy * sy + sz * sz
    if l < 1e-6 then sx, sy, sz = 0, 0, w
    else l = w / sqrt(l) sx, sy, sz = sx * l, sy * l, sz * l end
    local i = n * 20
    L[i + 1], L[i + 2], L[i + 3] = ax + sx, ay + sy, az + sz
    L[i + 4], L[i + 5], L[i + 6] = bx + sx, by + sy, bz + sz
    L[i + 7], L[i + 8], L[i + 9] = bx - sx, by - sy, bz - sz
    L[i + 10], L[i + 11], L[i + 12] = ax - sx, ay - sy, az - sz
    L[i + 17], L[i + 18], L[i + 19], L[i + 20] = r, g, b, a
    return n + 1
end
-- liste de traits seulement (texture entiere dans le sens du trait) : deux fois moins de lectures
local function EmettreTraits(L, n, mat)
    if n == 0 then return end
    SetMat(mat)
    local d = 0
    while d < n do
        local lot = min(n - d, 2000)
        M_Debut(QUADS, lot)
        for i = d * 20, (d + lot - 1) * 20, 20 do
            local r, g, b, a = L[i + 17], L[i + 18], L[i + 19], L[i + 20]
            P3(L[i + 1], L[i + 2], L[i + 3]) TC(0, 0, 0) CO(r, g, b, a) AV()
            P3(L[i + 4], L[i + 5], L[i + 6]) TC(0, 1, 0) CO(r, g, b, a) AV()
            P3(L[i + 7], L[i + 8], L[i + 9]) TC(0, 1, 1) CO(r, g, b, a) AV()
            P3(L[i + 10], L[i + 11], L[i + 12]) TC(0, 0, 1) CO(r, g, b, a) AV()
        end
        M_Fin()
        d = d + lot
    end
end
-- trait le long d'un axe : de p + T a (tete) a p + T b (queue) ; s = demi-largeur deja tournee vers la camera
local function TraitAxe(L, n, px, py, pz, Tx, Ty, Tz, a, b, sx, sy, sz, r, g, bl, al)
    local ax, ay, az, bx, by, bz = px + Tx * a, py + Ty * a, pz + Tz * a, px + Tx * b, py + Ty * b, pz + Tz * b
    local i = n * 20
    L[i + 1], L[i + 2], L[i + 3], L[i + 4], L[i + 5], L[i + 6] = ax + sx, ay + sy, az + sz, bx + sx, by + sy, bz + sz
    L[i + 7], L[i + 8], L[i + 9], L[i + 10], L[i + 11], L[i + 12] = bx - sx, by - sy, bz - sz, ax - sx, ay - sy, az - sz
    L[i + 17], L[i + 18], L[i + 19], L[i + 20] = r, g, bl, al
    return n + 1
end
-- axes d'un panneau tourne vers la camera : droite, haut, avant (camera -> c)
local function Axes(x, y, z)
    local fx, fy, fz = x - CX, y - CY, z - CZ
    local l = sqrt(fx * fx + fy * fy + fz * fz)
    if l > 0 then fx, fy, fz = fx / l, fy / l, fz / l end
    local dx, dy = fy, -fx
    l = dx * dx + dy * dy
    if l < 1e-4 then dx, dy = 1, 0 else l = sqrt(l) dx, dy = dx / l, dy / l end
    return dx, dy, dy * fz, -dx * fz, dx * fy - dy * fx, fx, fy, fz           -- droite (z = 0), haut (3), avant (3)
end

-- ------------------------------------------------------------------------------------------------ pofs du jeu (pointes + bouffee)
local POI, BOU, nPoi, nBou = {}, {}, 0, 0
local Petales, Pof, PofG
do
local PET = {}                                                                -- petales d'une graine : cos, sin, longueur x 8 (gardes)
function Petales(g)
    local P = {}
    for k = 1, 8 do
        local a = (k - 1) / 8 * 2 * pi + (H_(k, g) - 0.5) * 0.55
        P[k * 3 - 2], P[k * 3 - 1], P[k * 3] = cos(a), sin(a), 0.85 + 0.5 * H_(k + 10, g)
    end
    return P
end
-- V8 essai 6 : nuage ET petales avances vers la camera (libre = sans poussee)
local function Avance(x, y, z, R, libre)
    if libre then return x, y, z, 1 end
    local fx, fy, fz = x - CX, y - CY, z - CZ
    local dc = sqrt(fx * fx + fy * fy + fz * fz)
    if dc < 1 then return x, y, z, 1 end
    local av = min(R * 1.1, dc * 0.5)
    local k = av / dc
    return x - fx * k, y - fy * k, z - fz * k, (dc - av) / dc
end
function Pof(cx, cy, cz, age, R0, P, libre)                             -- P : petales (Petales(graine))
    if age < 0 or age >= 0.40 or not Vu(cx, cy, cz, R0 * 3.2) then return end
    if age < 0.30 then
        local x, y, z, kv = Avance(cx, cy, cz, R0, libre)
        local R = R0 * kv
        local dx, dy, hx, hy, hz = Axes(x, y, z)
        local q = age / 0.30
        local s = q < 0.26 and (q / 0.26) or (1 - (q - 0.26) / 0.74)
        s = s ^ 0.6
        local al = 255 * min(1, (1 - q) * 2.5)
        for k = 3, 24, 3 do
            local ca, sa = P[k - 2], P[k - 1]
            local ex, ey, ez = dx * ca + hx * sa, dy * ca + hy * sa, hz * sa
            local Lg = R * P[k] * s
            local w = Lg * 0.5
            local tx, ty, tz = (hx * ca - dx * sa) * w, (hy * ca - dy * sa) * w, hz * ca * w
            local m = R * 0.18 + w                                            -- milieu entre le pied et la pointe
            nPoi = Carre(POI, nPoi, x + ex * m, y + ey * m, z + ez * m, tx, ty, tz, ex * w, ey * w, ez * w, 0, 0, 1, 1, 255, 255, 255, al)
        end
    end
    local dx, dy, hx, hy, hz, fx, fy, fz = Axes(cx, cy, cz)
    local im = min(11, floor(age / 0.40 * 12))
    local alp = 255 * min(1, (1 - age / 0.40) * 3.2)                           -- essai 8 : s'efface (plus de restes en « 3 »)
    local u0, v0 = (im % 4) * 0.25, floor(im / 4) * 0.25
    local Sz = R0 * (0.95 + 0.35 * age / 0.40)
    local x, y, z, kv = Avance(cx, cy, cz, Sz, libre)                          -- essai 5 / 6 : taille a l'ecran gardee
    Sz = Sz * kv
    local o = 0.07 * Sz
    local s2 = Sz * 1.04                                                       -- passe 1 : ombre cel (gris bleute du jeu)
    nBou = Carre(BOU, nBou, x + (dx - hx) * o + fx * 1.5, y + (dy - hy) * o + fy * 1.5, z - hz * o + fz * 1.5, dx * s2, dy * s2, 0, hx * s2, hy * s2, hz * s2,
        u0, v0, u0 + 0.25, v0 + 0.25, 168, 176, 190, alp)
    nBou = Carre(BOU, nBou, x, y, z, dx * Sz, dy * Sz, 0, hx * Sz, hy * Sz, hz * Sz, u0, v0, u0 + 0.25, v0 + 0.25, 255, 255, 255, alp)
end
function PofG(cx, cy, cz, age, R0, g, libre)                            -- pofs peu nombreux : graine donnee
    if age < 0 or age >= 0.40 then return end
    local P = PET[g]
    if not P then P = Petales(g) PET[g] = P end
    Pof(cx, cy, cz, age, R0, P, libre)
end
end

-- ------------------------------------------------------------------------------------------------ poussiere, eclats, cailloux
local POU, NUA, CAI, GER, TRA, SIL, ETO = {}, {}, {}, {}, {}, {}, {}
local nPou, nNua, nCai, nGer, nTra, nSil, nEto = 0, 0, 0, 0, 0, 0, 0
-- fumee cel du jeu (planche 8 x 8) : x 0..1, demi-taille, rotation, opacite, etirement en largeur
local function Poussiere(L, n, cx, cy, cz, x, Sz, rot, op, et)
    local dx, dy, hx, hy, hz = Axes(cx, cy, cz)
    local ca, sa = cos(rot) * Sz, sin(rot) * Sz
    local ax, ay, az = dx * ca + hx * sa, dy * ca + hy * sa, hz * sa
    local bx, by, bz = hx * ca - dx * sa, hy * ca - dy * sa, hz * ca
    if et then                                                                -- essai 3 : nuage etire en largeur, un sur deux retourne
        if cx % 2 >= 1 then et = -et end
        ax, ay, az = ax * et, ay * et, az * et
    end
    local k = min(62, floor(x * 63))
    local u0, v0 = floor(k / 8) * 0.125, (k % 8) * 0.125
    return Carre(L, n, cx, cy, cz, ax, ay, az, bx, by, bz, u0, v0, u0 + 0.125, v0 + 0.125, 200, 186, 162, op * (1 - x))
end
-- eclat bleu au sol (1efc_shock12, 6 images) ; 2 couleurs : haut clair, bas sature (liste a part : 15 nombres)
local function Etoile(cx, cy, cz, x, w)
    local dx, dy = cy - CY, CX - cx
    local l = sqrt(dx * dx + dy * dy)
    if l > 0 then l = w / l else l = w end
    local i = nEto * 9
    ETO[i + 1], ETO[i + 2], ETO[i + 3], ETO[i + 4], ETO[i + 5], ETO[i + 6], ETO[i + 7] = cx, cy, cz, dx * l, dy * l, w * 1.45, w * -0.55
    ETO[i + 8], ETO[i + 9] = min(5, floor(x * 6)), 255 * min(1, (1 - x) * 2.5)
    nEto = nEto + 1
end
local function EmettreEtoiles()
    if nEto == 0 then return end
    SetMat(MAT.etoile)
    M_Debut(QUADS, nEto)
    for k = 0, nEto - 1 do
        local i = k * 9
        local x, y, z, dx, dy, h1, h0, im, al = ETO[i + 1], ETO[i + 2], ETO[i + 3], ETO[i + 4], ETO[i + 5], ETO[i + 6], ETO[i + 7], ETO[i + 8], ETO[i + 9]
        local u0, v0 = im >= 4 and 0.5 or 0, (im % 4) * 0.25
        P3(x - dx, y - dy, z + h1) TC(0, u0, v0) CO(96, 178, 255, al) AV()
        P3(x + dx, y + dy, z + h1) TC(0, u0 + 0.5, v0) CO(96, 178, 255, al) AV()
        P3(x + dx, y + dy, z + h0) TC(0, u0 + 0.5, v0 + 0.25) CO(40, 120, 255, al) AV()
        P3(x - dx, y - dy, z + h0) TC(0, u0, v0 + 0.25) CO(40, 120, 255, al) AV()
    end
    M_Fin()
end
-- eclat bleu sur une cible touchee : gerbe du jeu (1efc_shock13, 4 images), elle jaillit du point touche, a l'oppose du kunai
local function Gerbe(cx, cy, cz, x, R0, g, Fx, Fy, Fz)
    if not Vu(cx, cy, cz, R0 * 2.8 + 12) then return end
    local dx, dy, hx, hy, hz, fx, fy, fz = Axes(cx, cy, cz)
    local an = atan2(-(Fx * hx + Fy * hy + Fz * hz), -(Fx * dx + Fy * dy)) + (H_(g, 23) - 0.5) * 0.9
    local ca, sa = cos(an), sin(an)
    local ax, ay, az = dx * ca + hx * sa, dy * ca + hy * sa, hz * sa            -- axe de la gerbe
    local lx, ly, lz = dx * sa - hx * ca, dy * sa - hy * ca, -hz * ca           -- largeur
    local v0 = min(3, floor(x * 4)) * 0.25
    cx, cy, cz = cx - fx * 9, cy - fy * 9, cz - fz * 9
    for passe = 1, 2 do
        local k = R0 * (0.7 + 0.5 * x) * (passe == 1 and 1 or 0.52)
        local r, v, b = 30, 124, 255
        if passe == 2 then r, v, b = 208, 238, 255 cx, cy, cz = cx - fx * 0.8, cy - fy * 0.8, cz - fz * 0.8 end
        local m, d, l = k * 0.74, k * 0.90, k * 0.9                             -- de -0,16 k a +1,64 k le long de l'axe
        nGer = Carre(GER, nGer, cx + ax * m, cy + ay * m, cz + az * m, lx * l, ly * l, lz * l, ax * d, ay * d, az * d, 0, v0, 1, v0 + 0.25, r, v, b, 255)
    end
end
-- os du corps visible ou se fichent les kunai des rafales : position et angle de l'os (nil si absent) ; lus une fois par image et par os
local OS_CIBLE, LumiereRouleau, LumiereArme, OsCible, MaillagesKunai
local ANG0 = Angle(0, 0, 0)
local image = 0                                                               -- numero du dessin (une vue = un numero)
local KM                                                                      -- maillage du kunai ; nil : pas encore lu ; false : repli ClientsideModel
do
OS_CIBLE = { "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine1", "ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_L_UpperArm",
    "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_Spine1", "ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_R_Thigh" }
local MEMO_OS = setmetatable({}, { __mode = "k" })
function OsCible(x, nom)                                                       -- rend m : position m.x m.y m.z, axes m.a (avant) m.b (gauche) m.c (haut)
    if not IsValid(x) then return end
    local M = MEMO_OS[x]
    if not M then M = { im = -1 } MEMO_OS[x] = M end
    if M.im ~= image then                                                     -- une fois par image et par cible
        local corps = B.CorpsVisible and B.CorpsVisible(x) or x
        if not IsValid(corps) then corps = x end
        local p = x:GetPos()
        M.im, M.corps, M.px, M.py, M.pz = image, corps, p.x, p.y, p.z
    end
    local m = M[nom]
    if not m then m = { im = -1 } M[nom] = m end
    if m.im == image then return m.ok and m or nil end
    m.im, m.ok = image, false
    local b = M.corps:LookupBone(nom)
    local mt = b and M.corps:GetBoneMatrix(b)
    if not mt then return end
    local a1, b1, c1, X, a2, b2, c2, Y, a3, b3, c3, Z_ = mt:Unpack()
    local dx, dy, dz = X - M.px, Y - M.py, Z_ - M.pz
    if dx * dx + dy * dy + dz * dz > 14400 then return end                      -- os pas a jour (corps hors champ)
    local l = 1 / max(1e-6, sqrt(a1 * a1 + a2 * a2 + a3 * a3))                  -- (axes unitaires : os agrandis ou non)
    m.a1, m.a2, m.a3 = a1 * l, a2 * l, a3 * l
    l = 1 / max(1e-6, sqrt(b1 * b1 + b2 * b2 + b3 * b3))
    m.b1, m.b2, m.b3 = b1 * l, b2 * l, b3 * l
    l = 1 / max(1e-6, sqrt(c1 * c1 + c2 * c2 + c3 * c3))
    m.c1, m.c2, m.c3 = c1 * l, c2 * l, c3 * l
    m.x, m.y, m.z, m.ok = X, Y, Z_, true
    return m
end

-- eclairage des rouleaux (rendu cel du jeu : lumiere douce fixe, comme le rang D) ; dans le ciel le papier regarde vers le bas : plus egal
function LumiereRouleau(oui, ciel)
    if oui then
        render.SuppressEngineLighting(true)
        if ciel then
            render.ResetModelLighting(0.80, 0.80, 0.82)
            render.SetModelLighting(BOX_TOP, 1.0, 1.0, 0.98)
            render.SetModelLighting(BOX_FRONT, 0.92, 0.92, 0.92)
            render.SetModelLighting(BOX_BACK, 0.88, 0.88, 0.9)
            render.SetModelLighting(BOX_BOTTOM, 0.84, 0.84, 0.86)
        else
            render.ResetModelLighting(0.62, 0.62, 0.64)
            render.SetModelLighting(BOX_TOP, 1.0, 1.0, 0.98)
            render.SetModelLighting(BOX_FRONT, 0.85, 0.85, 0.85)
            render.SetModelLighting(BOX_BACK, 0.78, 0.78, 0.8)
            render.SetModelLighting(BOX_BOTTOM, 0.45, 0.45, 0.5)
        end
    else
        render.SuppressEngineLighting(false)
    end
end
-- eclairage des kunai (armes v3 du rang A V5 : lumiere douce + directionnelle pour le reflet du metal)
local LUM = { { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(0.16, 0.42, 1.1), dir = Vector(0.35, -0.3, -0.89):GetNormalized() } }
local LUM_VIDE = {}
function LumiereArme(oui)
    if oui then
        render.SuppressEngineLighting(true)
        render.ResetModelLighting(0.10, 0.27, 0.95)                          -- V9 : kunai BLEUS (charges de chakra)
        render.SetModelLighting(BOX_TOP, 0.20, 0.50, 1.45)
        render.SetModelLighting(BOX_FRONT, 0.14, 0.38, 1.18)
        render.SetModelLighting(BOX_BACK, 0.12, 0.33, 1.06)
        render.SetModelLighting(BOX_BOTTOM, 0.07, 0.20, 0.74)
        render.SetLocalModelLights(LUM)
    else
        render.SetLocalModelLights(LUM_VIDE)
        render.SuppressEngineLighting(false)
    end
end

-- ------------------------------------------------------------------------------------------------ maillage du kunai
-- un IMesh par sous-maillage (materiau v3, contour cel epaissi ; copie du rang A V5) + ses sommets en nombres (pour les paquets plantes)
local function Nombres(T)                                                     -- sommets uniques + indices
    local R = { nt = #T / 3, nv = 0, I = {}, x = {}, y = {}, z = {}, nx = {}, ny = {}, nz = {}, tx = {}, ty = {}, tz = {}, tw = {}, u = {}, v = {}, ud = T[1].userdata ~= nil }
    local vu = {}
    for i = 1, #T do
        local s = T[i]
        local p, n, t = s.pos, s.normal or Vector(0, 0, 1), s.userdata
        local cle = string.format("%.9g %.9g %.9g %.9g %.9g %.9g %.9g %.9g %.9g %.9g %.9g %.9g", p.x, p.y, p.z, n.x, n.y, n.z, s.u or 0, s.v or 0, t and t[1] or 0, t and t[2] or 0, t and t[3] or 0, t and t[4] or 0)
        local k = vu[cle]
        if not k then
            k = R.nv + 1
            R.nv, vu[cle] = k, k
            R.x[k], R.y[k], R.z[k], R.nx[k], R.ny[k], R.nz[k], R.u[k], R.v[k] = p.x, p.y, p.z, n.x, n.y, n.z, s.u or 0, s.v or 0
            R.tx[k], R.ty[k], R.tz[k], R.tw[k] = t and t[1] or 0, t and t[2] or 0, t and t[3] or 0, t and t[4] or 0
        end
        R.I[i] = k
    end
    return R
end
function MaillagesKunai()
    if KM ~= nil then return KM end
    local ok, data = pcall(util.GetModelMeshes, KUNAI.mdl, 0, 0)
    if not ok or not data or #data == 0 then KM = false return false end
    local L = {}
    local matContour
    for _, g in ipairs(data) do
        if g.material and string.find(g.material, "contour", 1, true) then matContour = Material(g.material) end
    end
    for _, g in ipairs(data) do
        local nom = g.material or ""
        if g.triangles and #g.triangles > 0 and not string.find(nom, "contour", 1, true) then
            local m = Mesh()
            m:BuildFromTriangles(g.triangles)
            local mat = Material("ark_bukijutsu/v3/" .. string.GetFileFromFilename(nom))
            if mat:IsError() then mat = Material(nom) end
            L[#L + 1] = { mesh = m, mat = mat, N = Nombres(g.triangles) }
            if matContour and not matContour:IsError() then
                local T2 = {}
                local tr = g.triangles
                for i = 1, #tr - 2, 3 do
                    for d = 0, 2 do
                        local v = tr[d == 0 and i or d == 1 and i + 2 or i + 1]
                        local n = v.normal or Vector(0, 0, 1)
                        T2[#T2 + 1] = { pos = v.pos + n * 0.45, normal = -n, u = v.u, v = v.v }
                    end
                end
                local mc = Mesh()
                mc:BuildFromTriangles(T2)
                L[#L + 1] = { mesh = mc, mat = matContour, contour = true, N = Nombres(T2) }
            end
        end
    end
    KM = #L > 0 and L or false
    return KM
end
S.MaillagesKunai = MaillagesKunai
end

-- matrices reutilisees a tour de role (2 048 : jamais la meme deux fois dans une image)
local NMX = 2048
local MX, iMX = {}, 0
local IDENT = Matrix()
-- 12 nombres (3 lignes) de la matrice du kunai (repere MDL d06_01kni01 : pointe +X, plat dans le plan XY, centre (0,2 0 0)) : pointe vers F
local function NombresMatrice(px, py, pz, Fx, Fy, Fz, cr, sr, ech)
    local ux, uy, uz = -Fx * Fz, -Fy * Fz, 1 - Fz * Fz
    local l = ux * ux + uy * uy + uz * uz
    if l < 0.02 then
        ux, uy, uz = -Fx * Fy, 1 - Fy * Fy, -Fz * Fy
        l = ux * ux + uy * uy + uz * uz
    end
    l = 1 / sqrt(l)
    ux, uy, uz = ux * l, uy * l, uz * l
    local sx, sy, sz = uy * Fz - uz * Fy, uz * Fx - ux * Fz, ux * Fy - uy * Fx
    local zx, zy, zz = ux * cr + sx * sr, uy * cr + sy * sr, uz * cr + sz * sr
    local ey = ech * SIGNE_Y
    local k = 0.2 * ech
    return Fx * ech, (zy * Fz - zz * Fy) * ey, zx * ech, px - Fx * k,
        Fy * ech, (zz * Fx - zx * Fz) * ey, zy * ech, py - Fy * k,
        Fz * ech, (zx * Fy - zy * Fx) * ey, zz * ech, pz - Fz * k
end
-- armes a dessiner une par une dans cette image (12 nombres chacune) : pres (avec contour), loin (sans), contour seul
local AP, AL, AC, nAP, nAL, nAC = {}, {}, {}, 0, 0, 0
local MP_ = {}                                                                -- matrices de la liste AP (2e passe : contour)
local function Suite(L, n, mh, garder)
    for k = 0, n - 1 do
        local i = k * 12
        iMX = iMX % NMX + 1
        local m = MX[iMX]
        if not m then m = Matrix() MX[iMX] = m end
        m:SetUnpacked(L[i + 1], L[i + 2], L[i + 3], L[i + 4], L[i + 5], L[i + 6], L[i + 7], L[i + 8], L[i + 9], L[i + 10], L[i + 11], L[i + 12], 0, 0, 0, 1)
        if garder then garder[k + 1] = m end
        Pousse(m)
        mh:Draw()
        Retire()
    end
end

-- ======================================================================================================== DONNEES D'UN LANCER
-- D : tableaux de nombres, un par grandeur, indices 1..N = kunai de la pluie, N+1.. = kunai des rafales ; repris d'un lancer a l'autre
local CASIER = 0.3
local CLES, NouveauD, Vider, Prendre, Liberer, ArcheN, Sous, Trajet, Preparer, TUILE, MorceauPapier
local RESERVE = {}                                                 -- D libres
do
CLES = { "te", "df", "ti", "td", "Ex", "Ey", "Ez", "Nx", "Ny", "Nz", "Gx", "Gy", "Gz", "P1x", "P1y", "P1z", "Fx", "Fy", "Fz", "Sx", "Sy", "Sz", "cr", "sr",
    "tilt", "az_", "vie", "lourd", "etat", "pret", "grp", "h", "tc", "cpx", "cpy", "cpz", "corps", "dok", "pierre", "saut" }
local function NouveauS() return { x = {}, y = {}, z = {}, n1 = {}, n2 = {}, n3 = {}, v = {}, a = {} } end   -- echantillons du papier
function NouveauD()
    local D = { M = {}, dec = {}, ca = {}, ordre = {}, pet = {}, morc = {}, gr = {}, cas = {}, KR = {}, cibles = {}, des = {},
        ax = {}, ay = {}, az = {}, nx = {}, ny = {}, nz = {}, cum = {}, X = {}, SF = NouveauS(), lx = {}, ly = {}, lz = {}, la = {} }
    for _, k in ipairs(CLES) do D[k] = {} end
    return D
end
function Vider(D)                                                       -- remise a zero (sans jeter les tables)
    D.pas, D.j, D.q, D.ntr, D.im, D.ibal, D.nlib = 0, 0, 0, 0, 0, nil, nil
    D.kn, D.ir, D.prochain, D.ncib, D.slot = 0, 1, 0, 0, N
    D.ngr, D.nvol = 0, 0
    D.fige, D.libre = false, D.libre or {}
    for k in pairs(D.libre) do D.libre[k] = nil end
    for k in pairs(D.KR) do D.KR[k] = nil end
    for k in pairs(D.cibles) do D.cibles[k] = nil end
end
local function Detruire(D)                                                    -- maillages de ce lancer
    for k, m in pairs(D.morc) do if m.im then m.im:Destroy() end D.morc[k] = nil end
    for k = 1, #D.gr do
        local g = D.gr[k]
        for i = 1, 8 do if g[i] then g[i]:Destroy() g[i] = nil end end
        if g.sil then g.sil:Destroy() g.sil = nil end
        g.vivant = false
    end
    D.ngr = 0
end
function Prendre()
    local D = RESERVE[#RESERVE]
    if D then RESERVE[#RESERVE] = nil else D = NouveauD() end
    Vider(D)
    return D
end
function Liberer(e)
    local D = e.D
    if not D then return end
    e.D = nil
    Detruire(D)
    if #RESERVE < 3 then RESERVE[#RESERVE + 1] = D end
end

-- point de l'arche a la fraction de LONGUEUR a, en nombres : point, normale interieure unitaire
function ArcheN(D, a)
    local L = Clamp(a, 0, 1) * D.long
    local cum = D.cum
    local lo, hi = 0, NS
    while hi - lo > 1 do
        local m = floor((lo + hi) / 2)
        if cum[m] < L then lo = m else hi = m end
    end
    local seg = cum[hi] - cum[lo]
    local x = seg > 0 and (L - cum[lo]) / seg or 0
    local X_, Y_, Z_, NX, NY, NZ = D.ax, D.ay, D.az, D.nx, D.ny, D.nz
    local n1, n2, n3 = NX[lo] + (NX[hi] - NX[lo]) * x, NY[lo] + (NY[hi] - NY[lo]) * x, NZ[lo] + (NZ[hi] - NZ[lo]) * x
    local l = 1 / sqrt(n1 * n1 + n2 * n2 + n3 * n3)
    return X_[lo] + (X_[hi] - X_[lo]) * x, Y_[lo] + (Y_[hi] - Y_[lo]) * x, Z_[lo] + (Z_[hi] - Z_[lo]) * x, n1 * l, n2 * l, n3 * l
end
-- etape 0 : l'arche en nombres
local function LireArche(D, Pl)
    local E, Ni = Pl.E, Pl.Nin
    for i = 0, NS do
        local p, n = E[i], Ni[i]
        D.ax[i], D.ay[i], D.az[i] = p.x, p.y, p.z
        D.nx[i], D.ny[i], D.nz[i] = n.x, n.y, n.z
        D.cum[i], D.X[i] = Pl.cum[i], Pl.X[i]
    end
    D.long, D.Lg = Pl.long, Pl.Lg
    D.q0x, D.q0y, D.q0z = Pl.Q0.x, Pl.Q0.y, Pl.Q0.z
    D.q1x, D.q1y, D.q1z = Pl.Q1.x, Pl.Q1.y, Pl.Q1.z
    D.fx, D.fy, D.rx, D.ry = Pl.f.x, Pl.f.y, Pl.r.x, Pl.r.y
    D.g = Pl.graine
end
-- kunai j0 -> j1 : memes formules que Kunai(Pl) (serveur), en nombres
local function KunaiN(D, Pl, j0, j1)
    local g, Lg = D.g, D.Lg
    local xc, aL = (X_ZONE0 + Lg) / 2, (Lg - X_ZONE0) / 2
    local q0x, q0y, q0z, fx, fy, rx, ry = D.q0x, D.q0y, D.q0z, D.fx, D.fy, D.rx, D.ry
    local dz = D.q1z - H_B1 - q0z + H_B0
    for j = j0, j1 do
        local rr = sqrt((j - 0.5) / N)
        local th = j * 2.3999632 + g * 0.0137
        local ca, sa = cos(th), sin(th)
        local rs = (ca ^ 4 + sa ^ 4) ^ -0.25
        local gx = xc + ca * rr * rs * aL * (1 + (H_(j, g) - 0.5) * 0.03)
        local gy = sa * rr * rs * LAT * (1 + (H_(j + 7001, g) - 0.5) * 0.03)
        local Gx, Gy, Gz = q0x + fx * gx + rx * gy, q0y + fy * gx + ry * gy, q0z + dz * Clamp(gx / Lg, 0, 1) - H_B0
        local j13 = j * 13
        local a = Clamp(AdeX(Pl, Clamp(gx + (H_(j13 + 2 * 1543, g) - 0.5) * 160, Lg * 0.05, Lg * 0.95)), 0.06, 0.94)
        local px, py, pz, n1, n2, n3 = ArcheN(D, a)
        local u = W * 0.45 * Clamp(gy / LAT * 0.7 + (H_(j13 + 3 * 1543, g) - 0.5) * 0.9, -1, 1)
        local Ex, Ey, Ez = px + n1 * 6 + rx * u, py + n2 * 6 + ry * u, pz + n3 * 6
        D.Gx[j], D.Gy[j], D.Gz[j], D.Ex[j], D.Ey[j], D.Ez[j], D.Nx[j], D.Ny[j], D.Nz[j] = Gx, Gy, Gz, Ex, Ey, Ez, n1, n2, n3
        local ra = math.rad((H_(j13 + 4 * 1543, g) - 0.5) * 70)
        D.cr[j], D.sr[j] = cos(ra), sin(ra)
        D.vie[j], D.tilt[j], D.az_[j] = VIE_PLANTE + 0.6 * H_(j13 + 5 * 1543, g), math.rad(12 + 33 * H_(j13 + 7 * 1543, g)), H_(j13 + 8 * 1543, g) * 2 * pi
        local x, y, z = Gx - Ex, Gy - Ey, Gz - Ez
        D.df[j] = 0.36 + sqrt(x * x + y * y + z * z) / 3400
        D.h[j], D.etat[j], D.pret[j], D.grp[j], D.tc[j], D.corps[j], D.dok[j], D.pierre[j], D.lourd[j], D.saut[j] = j, 0, false, false, false, 0, false, false, false, 0
        if j % 8 == 0 then D.pet[j] = Petales(g + j) end
    end
end
-- heures de sortie : ordre melange, debit montant, derniere salve
local function Heures(D)
    local O, g = D.ordre, D.g
    for _, T in pairs(D.cas) do T.n = 0 end
    D.kc = floor(T_FLOT0 / CASIER)
    for j = 1, N do O[j] = j end
    for i = N, 2, -1 do
        local j2 = floor(H_(i * 3 + 977, g) * i) + 1
        O[i], O[j2] = O[j2], O[i]
    end
    for q = 1, N do
        local c = O[q]
        local u = (q - 1 + 0.8 * H_(c * 17 + 3, g)) / N
        if u < P_SALVE then u = 0.93 * (sqrt(0.3025 + 1.8 * u / P_SALVE) - 0.55) / 0.9
        else u = 0.945 + 0.055 * (u - P_SALVE) / (1 - P_SALVE) D.lourd[c] = true end
        D.te[c] = T_FLOT0 + D_FLOT * u
        D.ti[c] = D.te[c] + D.df[c]
        D.td[c] = D.ti[c] + D.vie[c]
        local k = floor(D.ti[c] / CASIER)                                     -- casiers de 0,3 s (heure de chute) : pour les paquets
        local T = D.cas[k]
        if not T then T = { n = 0 } D.cas[k] = T end
        T.n = T.n + 1
        T[T.n] = c
    end
end
local TR_A, TR_B, TR_R = Vector(0, 0, 0), Vector(0, 0, 0), {}
local TR = { start = TR_A, endpos = TR_B, mask = MASK_SOLID_BRUSHONLY, output = TR_R }
function Sous(D, s, x, y, z0, z1)                                       -- sol sous (x y) : point et normale
    TR_A:SetUnpacked(x, y, z0)
    TR_B:SetUnpacked(x, y, z1)
    local r = util.TraceLine(TR) or TR_R
    if not r.Hit then return false end
    local p, n = r.HitPos, r.HitNormal
    D.Gx[s], D.Gy[s], D.Gz[s] = p.x, p.y, p.z
    D.Sx[s], D.Sy[s], D.Sz[s] = n.x, n.y, n.z
    return true
end
-- sol exact, trajectoire et inclinaison finale du kunai s
function Trajet(D, s)
    D.pret[s] = true
    local z = D.Gz[s]
    if not Sous(D, s, D.Gx[s], D.Gy[s], z + 400, z - 600) then D.Sx[s], D.Sy[s], D.Sz[s] = 0, 0, 1 end
    local Ex, Ey, Ez, Gx, Gy, Gz = D.Ex[s], D.Ey[s], D.Ez[s], D.Gx[s], D.Gy[s], D.Gz[s]
    local x, y = Gx - Ex, Gy - Ey
    z = Gz - Ez
    local Lg = sqrt(x * x + y * y + z * z)
    x, y, z = D.Nx[s] * 0.45 + x / Lg, D.Ny[s] * 0.45 + y / Lg, D.Nz[s] * 0.45 + z / Lg
    local l = 0.22 * Lg / sqrt(x * x + y * y + z * z)
    local Px, Py, Pz = Ex + x * l, Ey + y * l, Ez + z * l
    D.P1x[s], D.P1y[s], D.P1z[s] = Px, Py, Pz
    x, y, z = Gx - Px, Gy - Py, Gz - Pz
    l = sqrt(x * x + y * y + z * z)
    x, y, z = x / l, y / l, z / l
    local ux, uy = y, -x
    l = ux * ux + uy * uy
    if l < 1e-4 then ux, uy = 1, 0 else l = sqrt(l) ux, uy = ux / l, uy / l end
    local ct, st = cos(D.tilt[s]), sin(D.tilt[s])
    local ca, sa = cos(D.az_[s]) * st, sin(D.az_[s]) * st
    x, y, z = x * ct + ux * ca + uy * z * sa, y * ct + uy * ca - ux * z * sa, z * ct + (ux * y - uy * x) * sa
    if z > -0.3 then z = -0.3 end
    l = sqrt(x * x + y * y + z * z)
    D.Fx[s], D.Fy[s], D.Fz[s] = x / l, y / l, z / l
end
-- preparation par petites etapes (une par image, du message de zone jusqu'a la fin du flot) ; « presse » : tout ce qui manque, tout de suite
function Preparer(D, Pl, t, dt, presse)
    local pas = D.pas
    if pas == 0 then
        LireArche(D, Pl)
        D.pas = 1
    elseif pas == 1 then
        local j1 = presse and N or min(N, D.j + max(16, ceil(N * dt / 1.0)))     -- 2 400 kunai en 1 s
        KunaiN(D, Pl, D.j + 1, j1)
        D.j = j1
        if j1 == N then D.pas = 2 end
    elseif pas == 2 then
        Heures(D)
        D.pas, D.q = 3, 0
    elseif pas == 3 then                                                      -- sols : un peu d'avance a chaque image (dans l'ordre des sorties)
        local n = max(6, ceil(N * dt / 2))
        local O, te = D.ordre, D.te
        while D.q < N and (n > 0 or te[O[D.q + 1]] <= t + 0.1) do
            D.q, n = D.q + 1, n - 1
            local s = O[D.q]
            if not D.pret[s] then Trajet(D, s) end
        end
        if D.q >= N then D.pas = 4 end
    end
    if pas > 0 and D.im < 33 then MorceauPapier(D) end                          -- 33 morceaux de papier (un par image)
end
end

-- MODELES DU JEU : rouleau_b.mdl (rouleau tenu, anim « spl » = 2tenspl1_atk) et rouleau.mdl (grands rouleaux, anim « ouvrir » = 2tenitmg03),
-- tous deux = 2teneff1_scr1 de TenTen adulte (rangs D et B valides), textures du jeu 1 024 px sans compression ; repris d'un lancer a l'autre
local MODELES = {}
local NouveauModele, Papier, MainDroite, RouleauTenu, Embout
do
function NouveauModele(mdl, seq)
    local r = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
    if not IsValid(r) then return end
    r:SetNoDraw(true)
    r.seq = r:LookupSequence(seq)
    if r.seq and r.seq >= 0 then r:ResetSequence(r.seq) end
    r:SetPlaybackRate(0)
    r.papier = {}
    for k, nom in ipairs(r:GetMaterials() or {}) do
        if string.find(nom, "papier", 1, true) or string.find(nom, "_dos", 1, true) then r.papier[#r.papier + 1] = k - 1 end
    end
    r.b0 = r:LookupBone("t0")
    r.ech = 1
    return r
end
local function Modele(e, cle, mdl, seq)
    e.MS = e.MS or {}
    local r = e.MS[cle]
    if IsValid(r) then return r end
    local L = MODELES[cle]
    r = nil
    while L and #L > 0 and not r do
        r = L[#L]
        L[#L] = nil
        if not IsValid(r) then r = nil end
    end
    r = r or NouveauModele(mdl, seq)
    e.MS[cle] = r
    return r
end
function Papier(r, visible)
    if r.cache == (not visible) then return end
    r.cache = not visible
    for _, k in ipairs(r.papier) do
        r:SetSubMaterial(k, visible and "" or INVIS)
    end
end
local V_ECH = Vector(1, 1, 1)
local function EchellesOs(r, ECH, fi)
    for nom, k in pairs(ECH) do
        r.ech_os = r.ech_os or {}
        local b = r.ech_os[nom]
        if b == nil then b = r:LookupBone(nom) or false r.ech_os[nom] = b end
        if b then local v = k[Clamp(fi, 1, #k)] V_ECH:SetUnpacked(v, v, v) r:ManipulateBoneScale(b, V_ECH) end
    end
end
local V0 = Vector(0, 0, 0)
-- pose le modele pour que l'os racine « t0 » soit en P avec les angles A (annule le deplacement de la main dans l'anim du jeu)
local function Placer(r, cyc, K, P, A)
    if r.ech ~= K then r:SetModelScale(K, 0) r.ech = K end
    if r.seq and r.seq >= 0 and r:GetSequence() ~= r.seq then r:ResetSequence(r.seq) end
    r:SetCycle(cyc)
    r:SetPos(V0)
    r:SetAngles(ANG0)
    r:InvalidateBoneCache()
    r:SetupBones()
    local m = r.b0 and r:GetBoneMatrix(r.b0)
    if m then
        local lp, la = WorldToLocal(V0, ANG0, m:GetTranslation(), m:GetAngles())
        local ep, ea = LocalToWorld(lp, la, P, A)
        r:SetPos(ep)
        r:SetAngles(ea)
    else
        r:SetPos(P)
        r:SetAngles(A)
    end
    r:InvalidateBoneCache()
    r:SetupBones()
end
local function AnglesDe(X, Y, Zl)
    local m = Matrix()
    m:SetForward(X)
    m:SetRight(-Y)
    m:SetUp(Zl)
    return m:GetAngles()
end
local function Corps(lan)
    local c = B.CorpsVisible and B.CorpsVisible(lan) or lan
    return IsValid(c) and c or lan
end
function MainDroite(lan)
    local corps = Corps(lan)
    local b = corps:LookupBone("ValveBiped.Bip01_R_Hand")
    local m = b and corps:GetBoneMatrix(b)
    return m and m:GetTranslation() or (lan:GetPos() + Z * 60)
end
local function Interp(T, f)
    local n = #T
    local fi = floor(f)
    local a = T[Clamp(fi + 1, 1, n)]
    local b = T[Clamp(fi + 2, 1, n)]
    return a + (b - a) * (f - fi)
end
-- le rouleau tenu (rang B : 2tenspl1_atk images 18 -> 52, cale sur la main droite par DONNEES_B.MAIN) ; image de l'anim a l'heure t
local function ImageTenue(t)
    local ct = DECAL_LANCER + t
    if ct > GA_LANCER then ct = (ct < GA_LANCER + GD_LANCER) and GA_LANCER or (ct - GD_LANCER) end
    return ct * FPS
end
function RouleauTenu(e, t, lan)
    local DON = B.DONNEES_B
    local r = Modele(e, "tenu", B.MODELE_ROULEAU_B, "spl")
    if not (IsValid(r) and DON) then return end
    local fl = Clamp(ImageTenue(t), 0, DON.img1 - DON.img0)
    local H = MainDroite(lan)
    local ay = Angle(0, lan:EyeAngles().y, 0)
    local Mn = Interp(DON.MAIN, fl)
    if r.ech ~= 1 then r:SetModelScale(1, 0) r.ech = 1 end
    if r:GetSequence() ~= r.seq then r:ResetSequence(r.seq) end
    r:SetPos(H - ay:Forward() * Mn.x + ay:Right() * Mn.y - Z * Mn.z)
    r:SetAngles(ay)
    r:SetCycle((DON.img0 + fl) / (DON.images_rouleau - 1))
    EchellesOs(r, DON.ECH, floor(fl + 0.5) + 1)
    Papier(r, false)
    r:InvalidateBoneCache()
    r:SetupBones()
    LumiereRouleau(true)
    r:DrawModel()
    LumiereRouleau(false)
    local m = r.b0 and r:GetBoneMatrix(r.b0)
    if m then
        e.Lacher = e.Lacher or {}
        e.Lacher.pos = m:GetTranslation()
    end
end
-- embout : modele du jeu (rouleau.mdl, pose de reference, papier cache), axe = largeur du papier (normale interieure), papier vers Y
function Embout(e, cle, P, axe, ypap, roule, K)
    local r = Modele(e, cle, B.MODELE_ROULEAU, "reference")
    if not IsValid(r) then return end
    Papier(r, false)
    local X = axe
    local Y = ypap - X * ypap:Dot(X)
    Y:Normalize()
    local A = AnglesDe(X, Y, X:Cross(Y))
    A:RotateAroundAxis(X, roule)
    Placer(r, 0, K, P, A)
    LumiereRouleau(true, true)
    r:DrawModel()
    LumiereRouleau(false)
end
end

-- ======================================================================================================== ARCHE (client)
local DessinArche, M_AME
do
local SDYN = { x = {}, y = {}, z = {}, n1 = {}, n2 = {}, n3 = {}, v = {}, a = {} }   -- papier qui se deroule : echantillons refaits a chaque image
-- Le RUBAN de l'arche = le PAPIER du rouleau du jeu : texture Storm 2tenscr (ecriture) telle quelle, bords et dos = palette du jeu
-- 2tenscr2_0 (cases creme / or / vert, comme le dos du modele 2teneff1_scr1) ; embouts = modele du jeu rouleau.mdl. Aucune texture creee.
local M_PAP = CreateMaterial("ark_bk_s6_papier", "UnlitGeneric", { ["$basetexture"] = "ark_bukijutsu/ark_bk_rouleau_2tenscr", ["$vertexcolor"] = "1", ["$nocull"] = "1" })
local M_PAL = CreateMaterial("ark_bk_s6_palette", "UnlitGeneric", { ["$basetexture"] = "ark_bukijutsu/ark_bk_rouleau_2tenscr2_0", ["$vertexcolor"] = "1", ["$nocull"] = "1" })
local M_SCE = CreateMaterial("ark_bk_s6_sceau5", "UnlitGeneric", { ["$basetexture"] = "ark_bukijutsu/fx/bk_sceau_scr", ["$additive"] = "1", ["$vertexcolor"] = "1",
    ["$nocull"] = "1" })                                                                      -- essai 5 : sans la bande qui court (barreaux sur un ruban long)
local M_FIL = Material("ark_bukijutsu/fx/bk_a3_fil")                                        -- fil de chakra du jeu (2efb_skt04 + d06_10wir02)
M_AME = CreateMaterial("ark_bk_s6_ame", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
    ["$translucent"] = "1", ["$nocull"] = "1" })                                             -- ame bleue de la ligne (lisible sur le ciel clair)
local VERT_V, OR_U, OR_V = 0.665, 0.56, 0.78                                                  -- cases de la palette du jeu (vert, or)
local U0_K, U1_K = 0.012, 0.488                                                              -- V9 : moitie gauche de l'ecriture (coupee entre 2 groupes)
TUILE = W * 0.88 / (U1_K - U0_K) * 22.78 / 23.26                                                             -- une repetition de l'ecriture (proportions du jeu)
-- bandes en travers du papier (fraction de W depuis le bord exterieur) : encre « n », or « o », papier ecrit « p », vert « v »
local BANDES = { { 0, 0.006, "n" }, { 0.006, 0.06, "o" }, { 0.06, 0.94, "p" }, { 0.94, 0.994, "o" }, { 0.994, 1, "n" } }   -- dessous : kanji
local BANDES_DOS = { { 0, 0.006, "n" }, { 0.006, 0.050, "o" }, { 0.050, 0.060, "n" }, { 0.060, 0.28, "v" }, { 0.28, 0.5, "v" }, { 0.5, 0.72, "v" }, { 0.72, 0.940, "v" }, { 0.940, 0.950, "n" },
    { 0.950, 0.994, "o" }, { 0.994, 1, "n" } }                                          -- V8 essai 6 : dos du jeu (vert, filet d'encre, or, contour)
local LUM_DOS = Vector(0.35, 0.25, 0.9)
LUM_DOS:Normalize()
local LDX, LDY, LDZ = LUM_DOS.x, LUM_DOS.y, LUM_DOS.z
-- essai 7 : dos degrade le long de la courbe et en travers
local function Dos(E, i, w)
    local k = max(0, -(E.n1[i] * LDX + E.n2[i] * LDY + E.n3[i] * LDZ))
    return min(240, 218 * (0.86 + 0.22 * k) * (1.04 - 0.22 * abs(w - 0.5)))
end
-- echantillons du papier de a0 = 0 a a1 (n troncons) : point, normale, v de la texture, fraction
local function Echantillons(D, E, a1, n)
    for i = 0, n do
        local a = a1 * i / n
        E.x[i], E.y[i], E.z[i], E.n1[i], E.n2[i], E.n3[i] = ArcheN(D, a)
        E.v[i], E.a[i] = a * D.long / TUILE, a
    end
end
local function UVCouleur(b, E, i, dos, w)                                     -- u, v (nil : v du papier), couleur au bord w de la bande b
    local t = b[3]
    if t == "p" then return U0_K + (w - 0.06) / 0.88 * (U1_K - U0_K), E.v[i], 218, 218, 218 end
    local v = t == "v" and VERT_V or OR_V
    if t == "n" then return OR_U, v, 34, 31, 29 end
    if not dos then return OR_U, v, 218, 218, 218 end
    local c = Dos(E, i, w)
    return OR_U, v, c, c, c
end
-- bande en direct (deroulement, et morceaux vus par la tranche) : memes triangles que les carres de la V10, sommets partages
local function BandeDirecte(D, E, b, dos, i0, i1)
    local rx, ry = D.rx, D.ry
    local w0, w1 = b[1], b[2]
    local o0, o1 = W * (w0 - 0.5), W * (w1 - 0.5)
    local sx, sy, sz = E.x, E.y, E.z
    M_Debut(BANDE, (i1 - i0) * 2)
    for i = i0, i1 do
        local x, y, z = sx[i], sy[i], sz[i]
        local u, v, r, g, bl = UVCouleur(b, E, i, dos, w1)
        P3(x + rx * o1, y + ry * o1, z) TC(0, u, v) CO(r, g, bl, 255) AV()
        u, v, r, g, bl = UVCouleur(b, E, i, dos, w0)
        P3(x + rx * o0, y + ry * o0, z) TC(0, u, v) CO(r, g, bl, 255) AV()
    end
    M_Fin()
end
local function Direct(D, E, i0, i1, dessous)                                     -- troncons i0 .. i1 - 1, une seule face
    if dessous then
        SetMat(M_PAL)
        for k = 1, 5 do if k ~= 3 then BandeDirecte(D, E, BANDES[k], false, i0, i1) end end
        SetMat(M_PAP)
        BandeDirecte(D, E, BANDES[3], false, i0, i1)
    else
        SetMat(M_PAL)
        for k = 1, 10 do BandeDirecte(D, E, BANDES_DOS[k], true, i0, i1) end
    end
end
local N_FIXE, N_MORC = floor(NS * 0.8), 16                                    -- papier entier : 176 troncons, 11 morceaux de 16
-- un morceau de papier (n 0 .. 32) dans un IMesh : 11 x (ecriture, bords, dos)
MorceauPapier = function(D)
    local E = D.SF
    if D.im == 0 then
        Echantillons(D, E, 1, N_FIXE)
        local a0, a1 = 0.012, 0.985                                            -- ligne bleue, arche entiere
        local n = max(2, floor((a1 - a0) * NS * 0.8))
        for i = 0, n do
            local a = a0 + (a1 - a0) * i / n
            local x, y, z, n1, n2, n3 = ArcheN(D, a)
            D.lx[i], D.ly[i], D.lz[i], D.la[i] = x + n1 * 26, y + n2 * 26, z + n3 * 26, a
        end
        D.ln = n
    end
    local k = D.im
    local q, t = floor(k / 3), k % 3
    local i0 = q * N_MORC
    local L, dos = BANDES, false
    if t == 2 then L, dos = BANDES_DOS, true end
    local im = Mesh(t == 0 and M_PAP or M_PAL)
    M_Debut(im, TRIS, N_MORC * 2 * (t == 0 and 1 or t == 1 and 4 or 10))
    for nb = 1, #L do
        local b = L[nb]
        if dos or (b[3] == "p") == (t == 0) then
            local o0, o1 = W * (b[1] - 0.5), W * (b[2] - 0.5)
            local x0, y0, x1, y1 = D.rx * o0, D.ry * o0, D.rx * o1, D.ry * o1
            for i = i0, i0 + N_MORC - 1 do
                local j = i + 1
                local ax, ay, az, bx, by, bz = E.x[i], E.y[i], E.z[i], E.x[j], E.y[j], E.z[j]
                local ua, va, ra, ga, ba = UVCouleur(b, E, i, dos, b[1])
                local ub, vb, rb, gb, bb = UVCouleur(b, E, j, dos, b[1])
                local uc, vc, rc, gc, bc = UVCouleur(b, E, j, dos, b[2])
                local ud, vd, rd, gd, bd = UVCouleur(b, E, i, dos, b[2])
                P3(ax + x0, ay + y0, az) TC(0, ua, va) CO(ra, ga, ba, 255) AV()
                P3(bx + x0, by + y0, bz) TC(0, ub, vb) CO(rb, gb, bb, 255) AV()
                P3(bx + x1, by + y1, bz) TC(0, uc, vc) CO(rc, gc, bc, 255) AV()
                P3(ax + x0, ay + y0, az) TC(0, ua, va) CO(ra, ga, ba, 255) AV()
                P3(bx + x1, by + y1, bz) TC(0, uc, vc) CO(rc, gc, bc, 255) AV()
                P3(ax + x1, ay + y1, az) TC(0, ud, vd) CO(rd, gd, bd, 255) AV()
            end
        end
    end
    M_Fin()
    D.morc[k + 1] = { im = im }
    D.im = k + 1
end
local function VersCam(x, y, z, k)                                            -- vers la camera (sceau colle a la face vue)
    local dx, dy, dz = CX - x, CY - y, CZ - z
    local L = sqrt(dx * dx + dy * dy + dz * dz)
    if L < 1 then return x, y, z end
    local m = (k + L * 0.0012) / L
    return x + dx * m, y + dy * m, z + dz * m
end
local function Ruban(D, a1, t, kF, entier)
    if a1 < 1e-4 then return end
    local n, E = N_FIXE, D.SF                                                  -- arche entiere : echantillons et IMesh deja prets
    if not entier then
        n, E = max(2, floor(a1 * NS * 0.8)), SDYN
        Echantillons(D, E, a1, n)
    end
    local sx, sy, sz, n1, n2, n3, des = E.x, E.y, E.z, E.n1, E.n2, E.n3, D.des
    for i = 0, n - 1 do                                                       -- V8 : face vue par troncon (dessous = kanji, dessus = dos)
        local j = i + 1
        des[i] = (CX - (sx[i] + sx[j]) * 0.5) * (n1[i] + n1[j]) + (CY - (sy[i] + sy[j]) * 0.5) * (n2[i] + n2[j]) + (CZ - (sz[i] + sz[j]) * 0.5) * (n3[i] + n3[j]) > 0
    end
    if entier then
        local M = D.morc
        for t_ = 0, 2 do                                                      -- un materiau a la fois : ecriture, bords, dos
            local pose = false
            for q = 0, 10 do
                local i0 = q * N_MORC
                local un = des[i0]
                if un == (t_ < 2) then
                    for i = i0 + 1, i0 + N_MORC - 1 do if des[i] ~= un then un = nil break end end
                    if un ~= nil then
                        if not pose then SetMat(t_ == 0 and M_PAP or M_PAL) pose = true end
                        M[q * 3 + t_ + 1].im:Draw()
                    end
                end
            end
        end
    end
    local i = 0
    while i < n do                                                            -- suites de troncons de meme face (en direct)
        local j = i
        local fin = entier and (floor(i / N_MORC) + 1) * N_MORC or n
        while j < fin and des[j] == des[i] do j = j + 1 end
        if not entier or j - i < N_MORC then Direct(D, E, i, j, des[i]) end
        i = j
    end
    if t >= T_SCEAU and kF > 0 then                                            -- sceau : l'ecriture (dessous) s'allume en bleu chakra
        local o0, o1 = W * (0.06 - 0.5), W * (0.94 - 0.5)
        local x0, y0, x1, y1 = D.rx * o0, D.ry * o0, D.rx * o1, D.ry * o1
        local sv, sa = E.v, E.a
        local pose = false
        i = 0
        while i < n do
            local j = i
            while j < n and des[j] == des[i] do j = j + 1 end
            if des[i] then
                if not pose then SetMat(M_SCE) pose = true end
                M_Debut(BANDE, (j - i) * 2)
                for k = i, j do
                    local a = sa[k]
                    local c = 255 * (Clamp((t - T_SCEAU - abs(a - 0.5) * 0.7) / 0.18, 0, 1) * (0.8 + 0.2 * sin(t * 7 + a * 11)) * kF)
                    local r, g, b, v, x, y, z = c * 0.10, c * 0.36, c * 0.80, sv[k], sx[k], sy[k], sz[k]
                    P3(VersCam(x + x1, y + y1, z, 1)) TC(0, U1_K, v) CO(r, g, b, 255) AV()
                    P3(VersCam(x + x0, y + y0, z, 1)) TC(0, U0_K, v) CO(r, g, b, 255) AV()
                end
                M_Fin()
            end
            i = j
        end
    end
    if a1 * D.long > 16 then                                                   -- V9 : lisere d'or et d'encre au bout libre (en l'air)
        local x, y, z = D.ax[0], D.ay[0], D.az[0]
        local tx, ty, tz = D.ax[1] - x, D.ay[1] - y, D.az[1] - z
        local l = 1 / sqrt(tx * tx + ty * ty + tz * tz)
        tx, ty, tz = tx * l, ty * l, tz * l
        local gx, gy = D.rx * W * 0.5, D.ry * W * 0.5
        SetMat(M_PAL)
        M_Debut(QUADS, 2)
        for k = 1, 2 do
            local h0, h1, co = 0, 7.8, 205
            if k == 2 then h0, h1, co = -0.6, 0.9, 34 end
            local px, py, pz = VersCam(x + tx * h0, y + ty * h0, z + tz * h0, 0.5 + 0.5 * k)
            local qx, qy, qz = VersCam(x + tx * h1, y + ty * h1, z + tz * h1, 0.5 + 0.5 * k)
            P3(px - gx, py - gy, pz) TC(0, OR_U, OR_V) CO(co, co, co, 255) AV()
            P3(qx - gx, qy - gy, qz) TC(0, OR_U, OR_V) CO(co, co, co, 255) AV()
            P3(qx + gx, qy + gy, qz) TC(0, OR_U, OR_V) CO(co, co, co, 255) AV()
            P3(px + gx, py + gy, pz) TC(0, OR_U, OR_V) CO(co, co, co, 255) AV()
        end
        M_Fin()
    end
end
-- ligne de chakra BLEUE le long de l'INTERIEUR de l'arche (dessin de Toshi) : fil de chakra du jeu, face camera
local LB1, LB2, LIX, LIY, LIZ, LIA = {}, {}, {}, {}, {}, {}
local function LigneBleue(D, a1, t, kF, entier)
    local a0 = 0.012                                                          -- V8 essai 6 : pas sous les rouleaux des pieds
    a1 = min(a1, 0.985)
    if a1 - a0 < 0.01 then return end
    local X_, Y_, Z_, A_, n = D.lx, D.ly, D.lz, D.la, D.ln
    if not entier then
        X_, Y_, Z_, A_ = LIX, LIY, LIZ, LIA
        n = max(2, floor((a1 - a0) * NS * 0.8))
        for i = 0, n do
            local a = a0 + (a1 - a0) * i / n
            local x, y, z, n1, n2, n3 = ArcheN(D, a)
            X_[i], Y_[i], Z_[i], A_[i] = x + n1 * 26, y + n2 * 26, z + n3 * 26, a      -- V7 : juste sous le papier (cote interieur)
        end
    end
    local rx, ry = D.rx, D.ry
    local n1_, n2_ = 0, 0
    for i = 1, n do
        local a = A_[i]
        local k = Clamp((t - T_SCEAU - 0.1 - abs(a - 0.5) * 0.7) / 0.2, 0, 1) * kF * (0.85 + 0.15 * sin(t * 9 + a * 20))
        if k > 0.01 then
            local x, y, z = X_[i], Y_[i], Z_[i]
            local px, py, pz = X_[i - 1], Y_[i - 1], Z_[i - 1]
            local dx, dy, dz = x - CX, y - CY, z - CZ
            local dq = sqrt(dx * dx + dy * dy + dz * dz)
            local fe = 0.3 + 0.7 * min(1, abs(dx * rx + dy * ry) / max(dq, 1) * 4)     -- essai 7 : vue de chant (dans l'axe),
            k = k * fe                                                        -- la jambe lointaine ne fait plus un rayon
            local kd = max(1, dq / 1500) * (0.5 + 0.5 * fe)                   -- de loin la ligne garde son epaisseur a l'ecran
            if Vu((x + px) * 0.5, (y + py) * 0.5, (z + pz) * 0.5, 40 + 8 * kd) then
                n1_ = Trait(LB1, n1_, px, py, pz, x, y, z, 3.6 * kd, 40, 120, 255, 210 * k)
                n2_ = Trait(LB2, n2_, px, py, pz, x, y, z, 8 * kd, 120 * k, 200 * k, 255 * k, 255)
            end
        end
    end
    EmettreTraits(LB1, n1_, M_AME)
    EmettreTraits(LB2, n2_, M_FIL)
end
local R_CYL = 5.42 * K_RL
-- position de la tete (le rouleau lance) le long de l'arche : part du pied proche, accelere un peu
local function Tete(t)
    if t >= T_FERME then                                                            -- essai 5 : il revient en renroulant le papier
        local x = Clamp((t - T_FERME) / D_FERME, 0, 1)
        return 1 - x * x * (3 - 2 * x)
    end
    local x = Clamp((t - T_SOL) / (T_POSE - T_SOL), 0, 1)                          -- V8 : part du pied proche, au sol
    return 0.45 * x + 0.55 * x * x * (3 - 2 * x)                                    -- V10 : part vite, ralentit avant de s'arreter
end
S.Tete = Tete
-- dessin de toute l'arche a l'heure t
function DessinArche(e, D, Pl, t, g)
    if t < T_LACHER or t >= T_DISP + 0.4 then return end
    local ah = Tete(t)
    if t < T_DISP - 0.005 then                                                       -- apres, seul le nuage final reste (V8 essai 7 : 0,03 s plus tot)
        local kF = 1 - Clamp((t - T_FERME) / 0.3, 0, 1)                              -- sceau et ligne bleue s'eteignent au renroulement
        local P, _, T = Arche(Pl, ah)                                               -- embout de tete : le rouleau lance (il deroule le papier derriere
        local K = K_RL                                                              -- lui), pose au pied loin, puis revient en renroulant
        local c = P + T * (R_CYL * 0.6)
        if t < T_SOL then                                                           -- V8 : de sa main au pied proche, sans papier
            local w = Clamp((t - T_LACHER) / (T_SOL - T_LACHER), 0, 1)
            local w2 = w * w * (3 - 2 * w)
            local c1 = Pl.Q0 + Z * (R_CYL * 0.6)
            local c0 = e.Lacher and e.Lacher.pos or c1
            c = c0 + (c1 - c0) * w2 + Z * (60 * 4 * w * (1 - w))                    -- petite courbe de lancer
            K = K_MAIN                                                              -- essai 2 : taille de sa main en vol (pas de grossissement)
            T = Z
        end
        local entier = ah == 1 and D.im >= 33
        if t >= T_SOL + 0.04 and ah > 0 then Ruban(D, ah, t, kF, entier) end
        if t >= T_SCEAU and kF > 0 then LigneBleue(D, ah, t, kF, entier) end
        if not (t >= T_SOL and t < T_SOL + 0.04) then                               -- essai 4 : le petit devient le grand sous les pofs
            Embout(e, "tete", c, Pl.r, -T, math.deg(ah * Pl.long / R_CYL), K)       -- V7 : axe horizontal
        end
    end
    local x, y, z, rx, ry = D.q0x, D.q0y, D.q0z, D.rx, D.ry
    if t < T_SOL + 0.5 then                                                          -- 3 pofs le long du grand rouleau (essai 4)
        for k = -1, 1 do PofG(x + rx * 50 * k, y + ry * 50 * k, z + 20, t - (T_SOL - 0.05 + 0.015 * abs(k)), 43, g + 5 + k) end
    elseif t > T_DISP - 0.2 then                                                     -- fin : couvre le grand rouleau (essai 4 : 3 pofs)
        for k = -1, 1 do PofG(x + rx * 48 * k, y + ry * 48 * k, z + 24, t - (T_DISP - 0.13 + 0.01 * abs(k)), 48, g + 9 + k) end
    elseif t > T_POSE - 0.1 and t < T_SCEAU + 0.8 then
        for k = -1, 1 do PofG(D.q1x + rx * 46 * k, D.q1y + ry * 46 * k, D.q1z - 11, t - (T_POSE - 0.03), 36, g + 6 + k * 3) end   -- V9 : il s'arrete en l'air
        for k = 1, 9 do                                                              -- pofs d'invocation le long du papier
            local px, py, pz, n1, n2, n3 = ArcheN(D, 0.08 + 0.84 * (k - 1) / 8)
            PofG(px + n1 * 72, py + n2 * 72, pz + n3 * 72, t - (T_SCEAU + 0.05 + abs(k - 5) * 0.035), 48, g + 20 + k, true)   -- V9 : 9, plus petits que le papier
        end
    end
end
end

-- ======================================================================================================== KUNAI (client)
local Paquets, ResoudrePaquets, Armes, Pluie, Rafales, Marques
local nMQ = 0
local charge, charge_im = 0, 0                                                              -- travail de l'image precedente (us, estime) : un paquet ne se construit que s'il reste de la place
local LV2, LP2, LC2, LMQ, LPOF, LPOU, LSAUT, LSUR = 2800 ^ 2, 4000 ^ 2, 1100 ^ 2, 2300, 1, math.huge, math.huge, 1
local Regler
do
local ECH, LK = KUNAI.ech, KUNAI.len * KUNAI.ech
-- detail ; niveau 0 = image de la V10 (un seul lanceur, jamais touche) ; 1 = deux lanceurs en meme temps ou tres loin, 2 = trois et plus.
-- bks94 : les silhouettes plus proches (1 000 a 1 700 u) se voyaient (batonnets) et ne coutent PAS moins que le vrai kunai : memes distances
-- en vol. Les plantes passent en silhouettes a 2 800 / 2 200 u (paquets, presque gratuits). On retire : contour cel et marques au sol plus tot, petits pofs du papier et petites poussieres lointaines un sur deux ou trois,
-- et une partie des kunai qui tombent LOIN de la camera (le ciel en porte deux a trois fois plus) ; un kunai saute se plante quand meme
local NIVEAUX = {
    [0] = { plante = 4000 ^ 2, contour = 1100 ^ 2, marque = 2300, pofs = 1, pous = math.huge, saut = math.huge, sur = 1 },
    { plante = 2800 ^ 2, contour = 900 ^ 2, marque = 1400, pofs = 2, pous = 2000, saut = 2400 ^ 2, sur = 3 },
    { plante = 2200 ^ 2, contour = 700 ^ 2, marque = 900, pofs = 3, pous = 1500, saut = 2000 ^ 2, sur = 2 },
}
function Regler(n)
    local nv = NIVEAUX[n]
    LP2, LC2, LMQ, LPOF, LPOU, LSAUT, LSUR = nv.plante, nv.contour, nv.marque, nv.pofs, nv.pous, nv.saut, nv.sur
end
local CHARGE_MAX = 1500

-- un kunai en vol et sa trainee de chakra bleue
local function EnVol(px, py, pz, Tx, Ty, Tz, cr, sr, ek, Lo, depuis, gros)
    local dx, dy, dz = px - CX, py - CY, pz - CZ
    local d2 = dx * dx + dy * dy + dz * dz
    local d = sqrt(d2)
    local kd = max(1, d / 1500)
    local tl = min(105 * kd * gros, depuis)
    if not Vu(px, py, pz, tl + Lo * kd + 4 * kd * gros) then return end
    local sx, sy, sz = Ty * dz - Tz * dy, Tz * dx - Tx * dz, Tx * dy - Ty * dx     -- cote tourne vers la camera : le meme pour la silhouette et la trainee
    local l = sx * sx + sy * sy + sz * sz
    if l < 1e-9 then sx, sy, sz = 0, 0, 1 else l = 1 / sqrt(l) sx, sy, sz = sx * l, sy * l, sz * l end
    if d2 > LV2 then                                                          -- loin (> 2 800 u) : silhouette bleue
        local kd2 = max(1, d / 2800)
        local m = Lo * 0.5 * kd2 ^ 0.85
        l = 2.4 * kd2 * gros
        nSil = TraitAxe(SIL, nSil, px, py, pz, Tx, Ty, Tz, m, -m, sx * l, sy * l, sz * l, 30, 62, 168, 235)
    elseif d2 > LC2 then
        local i = nAL * 12
        nAL = nAL + 1
        AL[i + 1], AL[i + 2], AL[i + 3], AL[i + 4], AL[i + 5], AL[i + 6], AL[i + 7], AL[i + 8], AL[i + 9], AL[i + 10], AL[i + 11], AL[i + 12] =
            NombresMatrice(px, py, pz, Tx, Ty, Tz, cr, sr, ek)
    else
        local i = nAP * 12
        nAP = nAP + 1
        AP[i + 1], AP[i + 2], AP[i + 3], AP[i + 4], AP[i + 5], AP[i + 6], AP[i + 7], AP[i + 8], AP[i + 9], AP[i + 10], AP[i + 11], AP[i + 12] =
            NombresMatrice(px, py, pz, Tx, Ty, Tz, cr, sr, ek)
    end
    if tl > 4 then
        local pr = Clamp(d / 420, 0.22, 1)                                    -- essai 3 : fine et discrete tout pres de la camera
        l = 3.4 * kd * gros * pr
        nTra = TraitAxe(TRA, nTra, px, py, pz, Tx, Ty, Tz, Lo * 0.1, -(Lo * 0.4 + tl * pr), sx * l, sy * l, sz * l, 30, 112, 255, 240 * (0.35 + 0.65 * pr))
    end
end
-- silhouette plantee, au loin (memes nombres que la V10) ; rend n
local function SilPlantee(D, s, L, n, d2, kv, Lo)
    local kd2 = max(1, sqrt(d2) / 4000) ^ 0.7
    local Lp = Lo * kv
    local x, y, z, fx, fy, fz = D.Gx[s], D.Gy[s], D.Gz[s], D.Fx[s], D.Fy[s], D.Fz[s]
    local a, b = -0.3 * Lo - Lp * 0.5 * kd2, -0.3 * Lo + Lp * 0.25 * kd2
    return Trait(L, n, x + fx * a, y + fy * a, z + fz * a, x + fx * b, y + fy * b, z + fz * b, 1.8 * kd2 * kv, 40, 76, 182, 225)
end
local function Copier(L, n, M, s)
    local i, o = n * 12, (s - 1) * 12
    for k = 1, 12 do L[i + k] = M[o + k] end
    return n + 1
end
-- un kunai plante, dessine seul
local function Plante(D, s, kv, d2)
    local gros = D.lourd[s] and 1.22 or 1
    local Lo, ek = LK * gros, ECH * gros
    local x, y, z = D.Gx[s], D.Gy[s], D.Gz[s]
    if d2 > LP2 then
        if Vu(x, y, z, Lo * 1.4 * max(1, sqrt(d2) / 4000)) then nSil = SilPlantee(D, s, SIL, nSil, d2, kv, Lo) end
        return
    end
    if not Vu(x, y, z, Lo * 1.3) then return end
    if kv >= 1 then
        if d2 > LC2 then nAL = Copier(AL, nAL, D.M, s) else nAP = Copier(AP, nAP, D.M, s) end
        return
    end
    local r = 0.2 * Lo * kv + (1 - kv) * Lo * 0.5                                 -- il s'efface en rentrant
    local fx, fy, fz = D.Fx[s], D.Fy[s], D.Fz[s]
    local L, i = AP, nAP * 12
    if d2 > LC2 then L, i = AL, nAL * 12 nAL = nAL + 1 else nAP = nAP + 1 end
    L[i + 1], L[i + 2], L[i + 3], L[i + 4], L[i + 5], L[i + 6], L[i + 7], L[i + 8], L[i + 9], L[i + 10], L[i + 11], L[i + 12] =
        NombresMatrice(x - fx * r, y - fy * r, z - fz * r, fx, fy, fz, D.cr[s], D.sr[s], ek * kv)
end
-- il vient de se planter : sa matrice, une fois pour toutes
local function Poser(D, s)
    local gros = D.lourd[s] and 1.22 or 1
    local r = 0.2 * LK * gros
    local fx, fy, fz = D.Fx[s], D.Fy[s], D.Fz[s]
    local M, o = D.M, (s - 1) * 12
    M[o + 1], M[o + 2], M[o + 3], M[o + 4], M[o + 5], M[o + 6], M[o + 7], M[o + 8], M[o + 9], M[o + 10], M[o + 11], M[o + 12] =
        NombresMatrice(D.Gx[s] - fx * r, D.Gy[s] - fy * r, D.Gz[s] - fz * r, fx, fy, fz, D.cr[s], D.sr[s], ECH * gros)
end
local AuSol
do
-- 4 coins au sol (12 nombres a partir de T[o + 1])
local function CoinsSol(T, o, x, y, z, n1, n2, n3, R0, rot)
    local ca, sa = cos(rot), sin(rot)
    local ax, ay, az = -n3 * sa, n3 * ca, n1 * sa - n2 * ca                     -- N x (cos, sin, 0)
    local l = ax * ax + ay * ay + az * az
    if l < 0.01 then ax, ay, az = 1, 0, 0 else l = 1 / sqrt(l) ax, ay, az = ax * l, ay * l, az * l end
    local bx, by, bz = (n2 * az - n3 * ay) * R0, (n3 * ax - n1 * az) * R0, (n1 * ay - n2 * ax) * R0
    ax, ay, az = ax * R0, ay * R0, az * R0
    T[o + 1], T[o + 2], T[o + 3] = x - ax + bx, y - ay + by, z - az + bz
    T[o + 4], T[o + 5], T[o + 6] = x + ax + bx, y + ay + by, z + az + bz
    T[o + 7], T[o + 8], T[o + 9] = x + ax - bx, y + ay - by, z + az - bz
    T[o + 10], T[o + 11], T[o + 12] = x - ax - bx, y - ay - by, z - az - bz
end
local MQ = {}                                                         -- marques de l'image : indice des coins, opacite, hauteur
-- V9 : un kunai vient de se planter (age s) : eclat bleu, poussiere, cailloux, terre retournee et fissures ; d = distance a la camera
function AuSol(D, s, age, kv, d)
    local h, lourd = D.h[s], D.lourd[s]
    local h3 = h % 3
    local marque = h3 == 1 or lourd and h3 == 0
    if not marque and age > (lourd and 1.9 or 0.6) then return end            -- essai 4 : plus aucun effet
    local x, y, z = D.Gx[s], D.Gy[s], D.Gz[s]
    local gros = lourd and 1.6 or 1
    if age < 0.17 then
        local w = 21 * gros * Clamp(d / 1000, 1, max(4.6, d / 1300))
        if Vu(x, y, z + 3, w * 1.8) then Etoile(x, y, z + 3, age / 0.17, w) end
    end
    local dp = lourd and 0.75 or 0.55
    if age < dp and h % 2 == 0 and (d < LPOU or h % 4 == 0) then
        local q = age / dp
        local R1 = (13 + 24 * q) * gros * Clamp(d / 1300, 1, max(3.2, d / 1900))
        local zc = z + R1 * 0.8 + 2
        if Vu(x, y, zc, R1 * 1.5) then nPou = Poussiere(POU, nPou, x, y, zc, q, R1, (h % 9 - 4) * 0.1, 190) end
    end
    if lourd and h3 == 0 and age < 1.9 then                                   -- derniere salve : gros nuages de poussiere
        local al = 150 * Clamp((d - 330) / 420, 0, 1)                         -- rien tout pres de la camera
        if al > 4 then
            local q = age / 1.9
            local R1 = (58 + 92 * (1 - (1 - q) * (1 - q))) * (0.75 + 0.6 * H_(h, 29))   -- essai 3 : nappe (3 x plus de nuages, larges, de tailles variees)
            local zc = z + R1 * 0.74 + 4
            if Vu(x, y, zc, R1 * 2.1) then nNua = Poussiere(NUA, nNua, x, y, zc, q * 0.8 + 0.12 * H_(h, 31), R1, (h % 7 - 3) * 0.05, al, 1.75) end
        end
    end
    if d > LMQ then return end
    if age < 0.6 and h3 == 0 then
        local T, o = D.ca, (s - 1) * 10
        if not D.pierre[s] then                                               -- 2 cailloux : angle, montee, vitesses, taille (une fois)
            D.pierre[s] = true
            for k = 1, 2 do
                local an, vz = H_(h * 3 + k, 5) * 2 * pi, (150 + 120 * H_(h * 5 + k, 7)) * (gros * 0.5 + 0.5)
                local vh = 35 + 80 * H_(h * 7 + k, 11)
                local i = o + (k - 1) * 5
                T[i + 1], T[i + 2], T[i + 3], T[i + 4], T[i + 5] = an, vz, cos(an) * vh, sin(an) * vh, (1.0 + 1.5 * H_(h + k, 13)) * (gros * 0.4 + 0.6)
            end
        end
        if Vu(x, y, z + 30, 130) then
            for i = o, o + 5, 5 do
                local vz = T[i + 2]
                if age < vz / 450 then
                    local px, py, pz = x + T[i + 3] * age, y + T[i + 4] * age, z + 2 + vz * age - 450 * age * age
                    local dx, dy, hx, hy, hz = Axes(px, py, pz)
                    local rot, w = T[i + 1] + age * 14, T[i + 5]
                    local ca, sa = cos(rot) * w, sin(rot) * w
                    nCai = Carre(CAI, nCai, px, py, pz, dx * ca + hx * sa, dy * ca + hy * sa, hz * sa, hx * ca - dx * sa, hy * ca - dy * sa, hz * ca,
                        0, 0, 1, 1, 124, 103, 78, 255 * min(1, (vz / 450 - age) * 12))
                end
            end
        end
    end
    if marque and Vu(x, y, z, 75) then
        local o = (s - 1) * 24
        if not D.dok[s] then                                                  -- coins calcules une fois : terre retournee, fissures
            D.dok[s] = true
            CoinsSol(D.dec, o, x, y, z, D.Sx[s], D.Sy[s], D.Sz[s], 15 * gros, h)
            CoinsSol(D.dec, o + 12, x, y, z, D.Sx[s], D.Sy[s], D.Sz[s], 31 * gros, h * 1.7)
        end
        local i = nMQ * 3
        nMQ = nMQ + 1
        MQ[i + 1], MQ[i + 2], MQ[i + 3] = o, 255 * kv * min(1, age / 0.05), 0.5 + d * 0.0011
    end
end
function Marques(D, mat, dec, r, g, b)                                  -- relevees vers la camera avec la distance
    if nMQ == 0 then return end
    local T = D.dec
    SetMat(mat)
    M_Debut(QUADS, nMQ)
    for k = 0, nMQ - 1 do
        local i = k * 3
        local o, al, h = MQ[i + 1] + dec, MQ[i + 2], MQ[i + 3]
        P3(T[o + 1], T[o + 2], T[o + 3] + h) TC(0, 0, 0) CO(r, g, b, al) AV()
        P3(T[o + 4], T[o + 5], T[o + 6] + h) TC(0, 1, 0) CO(r, g, b, al) AV()
        P3(T[o + 7], T[o + 8], T[o + 9] + h) TC(0, 1, 1) CO(r, g, b, al) AV()
        P3(T[o + 10], T[o + 11], T[o + 12] + h) TC(0, 0, 1) CO(r, g, b, al) AV()
    end
    M_Fin()
end
end

-- ------------------------------------------------------------------------------------------------ PAQUETS de kunai plantes
-- un paquet = 3 a 12 kunai qui se plantent et repartent presque ensemble, a la meme tranche de distance : leurs sommets sont poses UNE fois
-- dans un IMesh (positions du monde), dessine ensuite d'un seul appel jusqu'au premier qui s'en va. Au loin : les silhouettes (40 au plus).
local CORPS, nCorps, imCorps = {}, 0, -1
local function LireCorps(lan)                                                 -- positions des joueurs vivants (une fois par image, si besoin)
    imCorps, nCorps = image, 0
    for _, pl in ipairs(player.GetAll()) do
        if pl ~= lan and pl:Alive() then
            local q = pl:GetPos()
            CORPS[nCorps * 2 + 1], CORPS[nCorps * 2 + 2] = q.x, q.y
            nCorps = nCorps + 1
        end
    end
end
do
local GMAX, GSIL, PAS_TD, AVANCE = 12, 40, 0.2, 4.5
local VX, VY, VZ_, VN1, VN2, VN3, VT1, VT2, VT3 = {}, {}, {}, {}, {}, {}, {}, {}, {}
local function Cuire(D, g, sm)                                                -- sm : sous-maillage (nombres)
    local R = sm.N
    local im = Mesh(sm.mat)
    local I, nv, ud, M = R.I, R.nv, R.ud, D.M
    M_Debut(im, TRIS, g.n * R.nt)
    for q = 1, g.n do
        local o = (g.s[q] - 1) * 12
        local a, b, c, tx, d, e, f, ty, g_, h, i, tz = M[o + 1], M[o + 2], M[o + 3], M[o + 4], M[o + 5], M[o + 6], M[o + 7], M[o + 8], M[o + 9], M[o + 10], M[o + 11], M[o + 12]
        for k = 1, nv do
            local x, y, z = R.x[k], R.y[k], R.z[k]
            VX[k], VY[k], VZ_[k] = a * x + b * y + c * z + tx, d * x + e * y + f * z + ty, g_ * x + h * y + i * z + tz
            x, y, z = R.nx[k], R.ny[k], R.nz[k]                               -- normale et tangente avec l'echelle, comme la matrice du moteur
            VN1[k], VN2[k], VN3[k] = a * x + b * y + c * z, d * x + e * y + f * z, g_ * x + h * y + i * z
            if ud then
                x, y, z = R.tx[k], R.ty[k], R.tz[k]
                VT1[k], VT2[k], VT3[k] = a * x + b * y + c * z, d * x + e * y + f * z, g_ * x + h * y + i * z
            end
        end
        local U, V_, W_ = R.u, R.v, R.tw
        if ud then
            for j = 1, #I do
                local k = I[j]
                P3(VX[k], VY[k], VZ_[k]) N3(VN1[k], VN2[k], VN3[k]) TC(0, U[k], V_[k]) UD(VT1[k], VT2[k], VT3[k], W_[k]) AV()
            end
        else
            for j = 1, #I do
                local k = I[j]
                P3(VX[k], VY[k], VZ_[k]) N3(VN1[k], VN2[k], VN3[k]) TC(0, U[k], V_[k]) AV()
            end
        end
    end
    M_Fin()
    return im
end
local LS = {}
local function CuireSil(D, g)                                                 -- silhouettes tournees vers la camera d'ou elles ont ete faites
    if g.sil then g.sil:Destroy() end
    local n = 0
    for q = 1, g.n do
        local s = g.s[q]
        local x, y, z = D.Gx[s] - CX, D.Gy[s] - CY, D.Gz[s] - CZ
        n = SilPlantee(D, s, LS, n, x * x + y * y + z * z, 1, LK * (D.lourd[s] and 1.22 or 1))
    end
    g.sil, g.cx, g.cy, g.cz = Mesh(M_AME), CX, CY, CZ
    M_Debut(g.sil, TRIS, n * 2)
    for k = 0, n - 1 do
        local i = k * 20
        local r, v, b, a = LS[i + 17], LS[i + 18], LS[i + 19], LS[i + 20]
        P3(LS[i + 1], LS[i + 2], LS[i + 3]) TC(0, 0, 0) CO(r, v, b, a) AV()
        P3(LS[i + 4], LS[i + 5], LS[i + 6]) TC(0, 1, 0) CO(r, v, b, a) AV()
        P3(LS[i + 7], LS[i + 8], LS[i + 9]) TC(0, 1, 1) CO(r, v, b, a) AV()
        P3(LS[i + 1], LS[i + 2], LS[i + 3]) TC(0, 0, 0) CO(r, v, b, a) AV()
        P3(LS[i + 7], LS[i + 8], LS[i + 9]) TC(0, 1, 1) CO(r, v, b, a) AV()
        P3(LS[i + 10], LS[i + 11], LS[i + 12]) TC(0, 0, 1) CO(r, v, b, a) AV()
    end
    M_Fin()
end
-- D.gr[1 .. ngr] : paquets ; phase 1 = a construire, 2 = construit. Heures et points de chute sont connus d'avance : les paquets se
-- construisent AVANT la chute, dans les images calmes ; ils ne servent qu'une fois tous leurs kunai plantes (t1) et jusqu'au premier qui part (td)
local function Former(D, T)                                                   -- les kunai d'un casier de 0,3 s -> paquets
    local G, g0 = D.gr, D.ngr
    for q = 1, T.n do
        local s = T[q]
        local x, y, z = D.Gx[s], D.Gy[s], D.Gz[s]
        local seul = false
        for k = 1, nCorps do if abs(CORPS[k * 2 - 1] - x) < 110 and abs(CORPS[k * 2] - y) < 110 then seul = true break end end   -- pres d'un joueur : il peut le toucher
        if not seul then
            local dx, dy, dz = x - CX, y - CY, z - CZ
            local d2 = dx * dx + dy * dy + dz * dz
            local cl = d2 < LC2 * 0.4 and 1 or d2 < LC2 and 2 or d2 < LP2 * 0.81 and 3 or d2 < LP2 and 4 or 5
            local ti, td = D.ti[s], D.td[s]
            local cle = cl * 1000 + floor(td / PAS_TD)
            local g
            for k = g0 + 1, D.ngr do if G[k].cle == cle and G[k].n < (cl == 5 and GSIL or GMAX) then g = G[k] break end end
            if not g then
                local k = D.ngr + 1
                g = G[k]
                if not g then g = { s = {} } G[k] = g end
                D.ngr = k
                g.n, g.cle, g.cl, g.phase, g.td, g.t1, g.ess, g.np, g.ns, g.d0, g.d1, g.rx, g.ry, g.rz, g.lc = 0, cle, cl, 1, 1e9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
            end
            g.n = g.n + 1
            g.s[g.n] = s
            if td < g.td then g.td = td end
            if ti > g.t1 then g.t1 = ti end
        end
    end
    for k = D.ngr, g0 + 1, -1 do                                              -- moins de 3 : dessines un par un
        G[k].t1 = G[k].t1 + 1e-4
        if G[k].n < 3 then G[k], G[D.ngr] = G[D.ngr], G[k] D.ngr = D.ngr - 1 end
    end
end
local function Elaguer(D, g)
    local n, S_, corps = 0, g.s, D.corps
    for q = 1, g.n do local s = S_[q] if corps[s] ~= 2 then n = n + 1 S_[n] = s end end
    g.n = n
    if n == 0 then g.ess = 1e9 end                                             -- plus rien a cuire : le paquet attend sa fin
    return n > 0
end
local function Dissoudre(D, k)
    local G = D.gr
    local g = G[k]
    if g.phase == 2 then
        for q = 1, g.n do
            local s = g.s[q]
            D.grp[s] = false
            if D.etat[s] == 4 then D.etat[s] = 1 end                              -- il n'etait plus suivi un par un : il va s'effacer
        end
    end
    for i = 1, 8 do if g[i] then g[i]:Destroy() g[i] = nil end end
    if g.sil then g.sil:Destroy() g.sil = nil end
    G[k], G[D.ngr] = G[D.ngr], g                                              -- la table du paquet resservira
    D.ngr = D.ngr - 1
end
local credit, im_credit = 0, -1
-- avant le dessin : paquets finis, formes, a construire (aucun dans une image chargee)
function Paquets(D, t, dt, lan)
    local G = D.gr
    if im_credit ~= FrameNumber() then im_credit = FrameNumber() credit = min(1, credit + 90 * dt) end   -- tous lanceurs confondus :                                        -- jamais deux constructions dans la meme image (~0,6 ms chacune)
    local place = charge < CHARGE_MAX * ((LSUR == 1 and 1) or (LSUR == 3 and 2 or 3))   -- 2 ou 3 lanceurs : plus aucune image calme
    local nsil = 4
    for k = D.ngr, 1, -1 do
        local g = G[k]
        if t >= g.td or g.casse then g.casse = false Dissoudre(D, k) end
    end
    local T = D.cas[D.kc]
    if D.pas >= 3 and D.kc * CASIER < min(10, t + AVANCE) then                    -- un casier par image, jusqu'a 4,5 s d'avance
        local pret = true
        if T then for q = 1, T.n do if not D.pret[T[q]] then pret = false break end end end
        if pret then
            D.kc = D.kc + 1
            if T and T.n > 0 then LireCorps(lan) Former(D, T) end
        end
    end
    for k = 1, D.ngr do
        local g = G[k]
        if g.phase == 1 and t >= g.ess then
            if g.cl == 5 then
                if nsil > 0 and t >= g.t1 and Elaguer(D, g) then
                    nsil = nsil - 1
                    CuireSil(D, g)
                    g.phase = 2
                    for q = 1, g.n do D.grp[g.s[q]] = g end
                end
            elseif KM and credit >= 1 and place and Elaguer(D, g) then
                local nv = 0
                for q = 1, g.n do local s = g.s[q] if Vu(D.Gx[s], D.Gy[s], D.Gz[s], 40) then nv = nv + 1 end end
                if nv * (g.td - max(t, g.t1)) / max(dt, 0.002) * 1.4 > 80 * g.n then   -- rentable : assez vus, assez longtemps
                    for q = 1, g.n do Poser(D, g.s[q]) end
                    for i = 1, #KM do
                        if not KM[i].contour then g[i] = Cuire(D, g, KM[i]) credit = credit - 1 end
                    end
                    g.phase = 2
                    for q = 1, g.n do D.grp[g.s[q]] = g end
                else g.ess = t + 0.2 end
            end
        elseif g.phase == 2 and g.cl <= 2 and credit >= 1 and place and (g.tous or g.cl == 1 and t < g.t1) and g.td - t > 0.8 then   -- contour : tout le paquet est pres
            for i = 1, #KM do
                if KM[i].contour and not g[i] then g[i] = Cuire(D, g, KM[i]) credit = credit - 1 break end
            end
        elseif g.phase == 2 and g.sil and nsil > 0 then                        -- camera partie : silhouettes refaites (ecart a l'ecran < 0,05 px)
            local x, y, z = CX - g.cx, CY - g.cy, CZ - g.cz
            if x * x + y * y + z * z > 1024 then nsil = nsil - 1 CuireSil(D, g) end
        end
    end
end
-- apres la boucle des kunai : chaque paquet se dessine entier, ou ses kunai un par un s'il est a cheval sur une distance de detail
-- combien de kunai du paquet sont pres (contour) et au loin (silhouette) : recompte seulement si la camera a pu changer la reponse
local function Compter(D, g)
    local x, y, z = CX - g.rx, CY - g.ry, CZ - g.rz
    local b = sqrt(x * x + y * y + z * z) + 0.01                                -- deplacement de la camera depuis le dernier compte
    local c, p = sqrt(LC2), sqrt(LP2)
    if g.lc == LC2 + LP2 and (g.d0 - b > c or g.d1 + b <= c) and (g.d0 - b > p or g.d1 + b <= p) then return end
    local np, ns, d0, d1 = 0, 0, math.huge, 0
    for q = 1, g.n do
        local s = g.s[q]
        local dx, dy, dz = D.Gx[s] - CX, D.Gy[s] - CY, D.Gz[s] - CZ
        local d2 = dx * dx + dy * dy + dz * dz
        if d2 > LP2 then ns = ns + 1 elseif d2 <= LC2 then np = np + 1 end
        if d2 < d0 then d0 = d2 end
        if d2 > d1 then d1 = d2 end
    end
    g.np, g.ns, g.d0, g.d1, g.rx, g.ry, g.rz, g.lc = np, ns, sqrt(d0), sqrt(d1), CX, CY, CZ, LC2 + LP2
end
function ResoudrePaquets(D, t)
    local G = D.gr
    for k = 1, D.ngr do
        local g = G[k]
        g.base, g.cont, g.dsil, g.tous = false, false, false, false
        if g.phase == 2 and t >= g.t1 and not g.casse then
            Compter(D, g)
            local n = g.n
            if g.ns == n and g.sil then
                local x, y, z = CX - g.cx, CY - g.cy, CZ - g.cz
                if x * x + y * y + z * z <= 4096 then g.dsil = true end
            elseif g.ns == 0 and g.cl < 5 then g.base = true end
            g.tous = g.np == n
            if not g.dsil then
                g.cont = g.base and g.tous
                if g.cont then for i = 1, #KM do if KM[i].contour and not g[i] then g.cont = false end end end
                if not g.base or g.np > 0 and not g.cont then
                    for q = 1, n do
                        local s = g.s[q]
                        local x, y, z = D.Gx[s], D.Gy[s], D.Gz[s]
                        local dx, dy, dz = x - CX, y - CY, z - CZ
                        local d2 = dx * dx + dy * dy + dz * dz
                        if not g.base then Plante(D, s, 1, d2)
                        elseif d2 <= LC2 and Vu(x, y, z, 45) then nAC = Copier(AC, nAC, D.M, s) end
                    end
                end
            end
        end
    end
end
local REPLI
function Armes(D)                                                       -- tous les kunai (maillages opaques)
    local grp = false
    for k = 1, D.ngr do if D.gr[k].base then grp = true break end end
    if nAP + nAL + nAC == 0 and not grp then return end
    if not KM then                                                            -- repli ClientsideModel (maillage illisible)
        if not IsValid(REPLI) then
            REPLI = ClientsideModel(KUNAI.mdl, RENDERGROUP_OPAQUE)
            if not IsValid(REPLI) then return end
            REPLI:SetNoDraw(true)
            for i, nom in ipairs(REPLI:GetMaterials()) do
                local v = "ark_bukijutsu/v3/" .. string.GetFileFromFilename(nom)
                if not string.find(nom, "contour", 1, true) and not Material(v):IsError() then REPLI:SetSubMaterial(i - 1, v) end
            end
        end
        LumiereArme(true)
        local m = MX[1] or Matrix()
        for p = 1, 2 do
            local L, n = p == 1 and AP or AL, p == 1 and nAP or nAL
            for k = 0, n - 1 do
                local i = k * 12
                m:SetUnpacked(L[i + 1], L[i + 2], L[i + 3], L[i + 4], L[i + 5], L[i + 6], L[i + 7], L[i + 8], L[i + 9], L[i + 10], L[i + 11], L[i + 12], 0, 0, 0, 1)
                REPLI:SetModelScale(m:GetScale().x, 0)
                REPLI:SetPos(m:GetTranslation())
                REPLI:SetAngles(m:GetAngles())
                REPLI:SetupBones()
                REPLI:DrawModel()
            end
        end
        LumiereArme(false)
        S.STATS.maillage = "ClientsideModel"
        return
    end
    LumiereArme(true)
    for i = 1, #KM do
        local sm = KM[i]
        local mh = sm.mesh
        SetMat(sm.mat)
        if sm.contour then                                                    -- de loin le contour cel ne se voit pas : pres seulement
            for k = 1, nAP do
                Pousse(MP_[k])
                mh:Draw()
                Retire()
            end
            Suite(AC, nAC, mh)
        else
            Suite(AP, nAP, mh, MP_)
            Suite(AL, nAL, mh)
        end
        if grp then
            Pousse(IDENT)
            for k = 1, D.ngr do
                local g = D.gr[k]
                if sm.contour and g.cont or not sm.contour and g.base then g[i]:Draw() end
            end
            Retire()
        end
    end
    LumiereArme(false)
    S.STATS.maillage = "IMesh"
end
end

-- ------------------------------------------------------------------------------------------------ la pluie
do
function Pluie(D, t, lan)
    local te, df, etat, grp, tc, corps = D.te, D.df, D.etat, D.grp, D.tc, D.corps
    local Ex_, Ey_, Ez_, Gx_, Gy_, Gz_, Px_, Py_, Pz_, Fx_, Fy_, Fz_ = D.Ex, D.Ey, D.Ez, D.Gx, D.Gy, D.Gz, D.P1x, D.P1y, D.P1z, D.Fx, D.Fy, D.Fz
    local nv = 0
    for i = 1, N do
        local et = etat[i]
        if et < 3 and t >= te[i] then
            local age0 = t - te[i]
            if et == 0 then
                if not D.pret[i] then Trajet(D, i) end
                local x = age0 / df[i]
                if LSUR > 1 and D.saut[i] == 0 then                           -- plusieurs lanceurs : il tombe loin : un sur LSUR n'est pas dessine en vol
                    local dx, dy, dz = Gx_[i] - CX, Gy_[i] - CY, Gz_[i] - CZ
                    D.saut[i] = (i % LSUR == 0 and x < 0.2 and dx * dx + dy * dy + dz * dz > LSAUT) and 2 or 1
                end
                if x < 1 and D.saut[i] == 2 and x <= 0.75 then
                    -- rien : pas encore pres du sol, personne dessous a verifier
                elseif x < 1 then
                    nv = nv + 1
                    local s = x * (0.75 + 0.25 * x)
                    local w = 1 - s
                    local Ex, Ey, Ez, Gx, Gy, Gz, Px, Py, Pz, Fx, Fy, Fz = Ex_[i], Ey_[i], Ez_[i], Gx_[i], Gy_[i], Gz_[i], Px_[i], Py_[i], Pz_[i], Fx_[i], Fy_[i], Fz_[i]
                    local a, b, c = w * w, 2 * w * s, s * s
                    local px, py, pz = Ex * a + Px * b + Gx * c, Ey * a + Py * b + Gy * c, Ez * a + Pz * b + Gz * c
                    if corps[i] == 0 and x > 0.75 then
                        corps[i] = 1
                        if imCorps ~= image then LireCorps(lan) end
                        for k = 1, nCorps do
                            if abs(CORPS[k * 2 - 1] - Gx) < 26 and abs(CORPS[k * 2] - Gy) < 26 then corps[i] = 2 break end
                        end
                    end
                    if corps[i] == 2 and pz < Gz + 52 then                    -- touche une cible : disparait dans un petit eclat
                        if not tc[i] then tc[i] = t D.cpx[i], D.cpy[i], D.cpz[i] = px, py, pz end
                    elseif D.saut[i] ~= 2 then
                        local Tx, Ty, Tz = (Px - Ex) * w + (Gx - Px) * s, (Py - Ey) * w + (Gy - Py) * s, (Pz - Ez) * w + (Gz - Pz) * s
                        local l = 1 / sqrt(Tx * Tx + Ty * Ty + Tz * Tz)
                        Tx, Ty, Tz = Tx * l + Fx * 0.7, Ty * l + Fy * 0.7, Tz * l + Fz * 0.7      -- essai 8 : angles varies des le vol (pas tous verticaux)
                        l = 1 / sqrt(Tx * Tx + Ty * Ty + Tz * Tz)
                        Tx, Ty, Tz = Tx * l, Ty * l, Tz * l
                        if x > 0.6 then
                            a = (x - 0.6) / 0.4
                            a = a * a * (3 - 2 * a)
                            b = 1 - a
                            Tx, Ty, Tz = Tx * b + Fx * a, Ty * b + Fy * a, Tz * b + Fz * a
                            l = 1 / sqrt(Tx * Tx + Ty * Ty + Tz * Tz)
                            Tx, Ty, Tz = Tx * l, Ty * l, Tz * l
                        end
                        local kn = Clamp(age0 / 0.06, 0.35, 1)                -- il sort du papier
                        local gros = D.lourd[i] and 1.22 or 1                 -- V9 : derniere salve plus lourde
                        Ex, Ey, Ez = px - Ex, py - Ey, pz - Ez
                        EnVol(px, py, pz, Tx, Ty, Tz, D.cr[i], D.sr[i], ECH * kn * gros, LK * gros, sqrt(Ex * Ex + Ey * Ey + Ez * Ez), gros)
                    end
                else
                    if corps[i] == 2 then
                        if not tc[i] then tc[i] = D.ti[i] D.cpx[i], D.cpy[i], D.cpz[i] = Gx_[i], Gy_[i], Gz_[i] + 40 end
                        et = 2
                        if grp[i] then grp[i].casse = true end                -- (un joueur est venu dessous : le paquet est abandonne)
                    else
                        et = 1
                        Poser(D, i)
                    end
                    etat[i] = et
                end
            end
            if et == 1 then
                local age, kv = t - D.ti[i], 1
                if age > D.vie[i] then kv = 1 - (age - D.vie[i]) / 0.12 end
                if kv > 0.02 then
                    local x, y, z = Gx_[i], Gy_[i], Gz_[i]
                    local dx, dy, dz = x - CX, y - CY, z - CZ
                    local d2 = dx * dx + dy * dy + dz * dz
                    local g = grp[i]
                    if g and t >= g.t1 and not g.casse then                   -- dans un paquet : sans marque ni effet en cours, plus rien a faire pour lui
                        if age0 > 0.4 and age > (D.lourd[i] and 1.9 or 0.6) and not (i % 3 == 1 or D.lourd[i] and i % 3 == 0) then etat[i] = 4 end
                    else Plante(D, i, kv, d2) end
                    AuSol(D, i, age, kv, sqrt(d2))
                elseif age0 > 0.4 then etat[i] = 3 end
            end
            if age0 < 0.4 and i % 8 == 0 and (LPOF == 1 or i % (8 * LPOF) == 0) then Pof(Ex_[i] + D.Nx[i] * 20, Ey_[i] + D.Ny[i] * 20, Ez_[i] + D.Nz[i] * 20, age0, 18, D.pet[i]) end
            if tc[i] then
                local a = t - tc[i]
                if a < 0.16 then
                    local x, y, z = D.cpx[i], D.cpy[i], D.cpz[i]
                    local dx, dy, dz = x - CX, y - CY, z - CZ
                    Gerbe(x, y, z, a / 0.16, 17 * max(1, sqrt(dx * dx + dy * dy + dz * dz) / 900), D.g + i * 7, Fx_[i], Fy_[i], Fz_[i])
                elseif et == 2 and age0 > 0.4 then etat[i] = 3 end
            end
        end
    end
    D.nvol = nv
end
end

-- ------------------------------------------------------------------------------------------------ rafales sur chaque cible
-- V9 : visuel seulement (les degats viennent des kunai de la pluie, comme en V8) ; 12 cibles au plus
do
local function AjouterCible(D, Pl, x, lan)
    if IsValid(x) and x ~= lan and not (x.IsDormant and x:IsDormant()) and DansZone(Pl, x:GetPos()) then D.ncib = D.ncib + 1 D.cibles[D.ncib] = x end
end
local function NouvelleRafale(D, Pl, x, ti, ir, j)
    local k = D.libre[#D.libre]
    if k then D.libre[#D.libre] = nil
    else D.slot = D.slot + 1 k = { s = D.slot } end
    local s = k.s
    local h = ir * 31 + j * 977
    local q = x:GetPos()
    local gx = (q.x - D.q0x) * D.fx + (q.y - D.q0y) * D.fy
    local a = Clamp(AdeX(Pl, Clamp(gx + (H_(h, 3) - 0.5) * 900, D.Lg * 0.05, D.Lg * 0.95)), 0.06, 0.94)
    local px, py, pz, n1, n2, n3 = ArcheN(D, a)
    local an, l = H_(h, 17) * 2 * pi, W * 0.9 * (H_(h, 5) - 0.5)
    D.Ex[s], D.Ey[s], D.Ez[s] = px + n1 * 6 + D.rx * l, py + n2 * 6 + D.ry * l, pz + n3 * 6
    local ra = math.rad((H_(h, 9) - 0.5) * 70)
    D.cr[s], D.sr[s], D.h[s], D.lourd[s], D.dok[s], D.pierre[s], D.grp[s] = cos(ra), sin(ra), h, false, false, false, false
    k.ti, k.x, k.h, k.hz = ti + (H_(h, 7) - 0.5) * 0.03, x, h, 16 + 44 * H_(h, 11)
    k.c, k.sn, k.pen, k.os = cos(an), sin(an), 0.25 + 0.6 * H_(h, 13), OS_CIBLE[(ir * 5 + j) % #OS_CIBLE + 1]    -- essai 3 : os vise, kunai penche
    k.lp, k.perdu, k.sol, k.bx, k.fv, k.pose = false, false, false, nil, false, false
    if ir % 3 == 0 then                                                       -- un sur trois se plante autour de ses pieds
        local r = 20 + 52 * H_(h, 19)
        k.sol = Sous(D, s, q.x + k.c * r, q.y + k.sn * r, q.z + 60, q.z - 200)
    end
    D.kn = D.kn + 1
    D.KR[D.kn] = k
end
function Rafales(D, Pl, t, lan)
    if t >= RAF[1] - D_RAF - 0.3 and t < RAF[#RAF] then
        if t >= D.prochain then
            D.prochain, D.ncib = t + 0.2, 0
            for _, x in ipairs(player.GetAll()) do if x:Alive() then AjouterCible(D, Pl, x, lan) end end
            for _, x in ipairs(ents.FindByClass("npc_*")) do if x.IsNPC and x:IsNPC() then AjouterCible(D, Pl, x, lan) end end
        end
        while D.ir <= #RAF and RAF[D.ir] - D_RAF <= t do
            local ti, ir = RAF[D.ir], D.ir
            D.ir = ir + 1
            if t < ti then
                for j = 1, min(12, D.ncib) do if IsValid(D.cibles[j]) then NouvelleRafale(D, Pl, D.cibles[j], ti, ir, j) end end
            end
        end
    end
    local KR, n = D.KR, 0
    for i = 1, D.kn do
        local k = KR[i]
        local s = k.s
        local garde = true
        local x = (t - (k.ti - D_RAF)) / D_RAF
        local bx, by, bz
        if k.sol then bx, by, bz = D.Gx[s], D.Gy[s], D.Gz[s]
        else
            local m = OsCible(k.x, k.os)
            if k.lp then                                                      -- fiche : il suit l'os
                if m then
                    local x1, x2, x3 = k.l1, k.l2, k.l3
                    k.bx, k.by, k.bz = m.x + m.a1 * x1 + m.b1 * x2 + m.c1 * x3, m.y + m.a2 * x1 + m.b2 * x2 + m.c2 * x3, m.z + m.a3 * x1 + m.b3 * x2 + m.c3 * x3
                    x1, x2, x3 = k.d1, k.d2, k.d3
                    D.Fx[s], D.Fy[s], D.Fz[s] = m.a1 * x1 + m.b1 * x2 + m.c1 * x3, m.a2 * x1 + m.b2 * x2 + m.c2 * x3, m.a3 * x1 + m.b3 * x2 + m.c3 * x3
                else k.perdu = true end
            elseif IsValid(k.x) then
                if m then k.bx, k.by, k.bz = m.x + k.c * 3, m.y + k.sn * 3, m.z
                else local p = k.x:GetPos() k.bx, k.by, k.bz = p.x, p.y, p.z + k.hz end
            end
            bx, by, bz = k.bx, k.by, k.bz
        end
        local age = t - k.ti
        if not bx then garde = false
        elseif x < 1 then
            if x > 0 then
                local Ex, Ey, Ez = D.Ex[s], D.Ey[s], D.Ez[s]
                local dx, dy, dz = bx - Ex, by - Ey, bz - Ez
                local Lo = sqrt(dx * dx + dy * dy + dz * dz)
                dx, dy, dz = dx / Lo, dy / Lo, dz / Lo
                local m = k.pen * Clamp((x - 0.3) / 0.7, 0, 1)                 -- il se penche en vol (angles varies a l'arrivee)
                local fx, fy, fz = dx + k.c * m, dy + k.sn * m, dz
                local l = 1 / sqrt(fx * fx + fy * fy + fz * fz)
                fx, fy, fz = fx * l, fy * l, fz * l
                D.Fx[s], D.Fy[s], D.Fz[s] = fx, fy, fz
                k.fv = true
                local s1 = Lo * x * (0.8 + 0.2 * x)
                EnVol(Ex + dx * s1, Ey + dy * s1, Ez + dz * s1, fx, fy, fz, D.cr[s], D.sr[s], ECH, LK, s1, 1.15)
            end
        elseif k.sol then
            local kv = age > 2.5 and 1 - (age - 2.5) / 0.12 or 1
            if kv > 0.02 and k.fv then
                if not k.pose then k.pose = true Poser(D, s) end
                local dx, dy, dz = bx - CX, by - CY, bz - CZ
                local d2 = dx * dx + dy * dy + dz * dz
                Plante(D, s, kv, d2)
                AuSol(D, s, age, kv, sqrt(d2))
            else garde = false end
        else
            if not k.lp and not k.perdu and k.fv then                          -- il vient de toucher : on l'accroche a l'os
                local m = OsCible(k.x, k.os)
                if m then                                                     -- point touche et direction, dans le repere de l'os
                    local x1, x2, x3, f1, f2, f3 = bx - m.x, by - m.y, bz - m.z, D.Fx[s], D.Fy[s], D.Fz[s]
                    k.lp = true
                    k.l1, k.l2, k.l3 = x1 * m.a1 + x2 * m.a2 + x3 * m.a3, x1 * m.b1 + x2 * m.b2 + x3 * m.b3, x1 * m.c1 + x2 * m.c2 + x3 * m.c3
                    k.d1, k.d2, k.d3 = f1 * m.a1 + f2 * m.a2 + f3 * m.a3, f1 * m.b1 + f2 * m.b2 + f3 * m.b3, f1 * m.c1 + f2 * m.c2 + f3 * m.c3
                else k.perdu = true end
            end
            local dx, dy, dz = bx - CX, by - CY, bz - CZ
            local d2 = dx * dx + dy * dy + dz * dz
            local fx, fy, fz = 0, 0, -1
            if k.fv then fx, fy, fz = D.Fx[s], D.Fy[s], D.Fz[s] end
            if age < 0.15 then Gerbe(bx, by, bz, age / 0.15, 19 * max(1, sqrt(d2) / 900), k.h, fx, fy, fz) end
            if age < 0.15 or age < 0.55 and not k.perdu then                   -- fiche un instant dans la cible (criblee)
                if not k.perdu and k.fv and d2 < 7840000 and Vu(bx, by, bz, 45) then
                    local r, o = LK * 0.30, nAP * 12
                    nAP = nAP + 1
                    AP[o + 1], AP[o + 2], AP[o + 3], AP[o + 4], AP[o + 5], AP[o + 6], AP[o + 7], AP[o + 8], AP[o + 9], AP[o + 10], AP[o + 11], AP[o + 12] =
                        NombresMatrice(bx - fx * r, by - fy * r, bz - fz * r, fx, fy, fz, D.cr[s], D.sr[s], ECH)
                end
            else garde = false end
        end
        if garde then n = n + 1 KR[n] = k else D.libre[#D.libre + 1] = k k.x = nil end
    end
    for i = n + 1, D.kn do KR[i] = nil end
    D.kn = n
end
end
end

-- ======================================================================================================== DESSIN D'UN LANCER
local function DessinerTout(e, t, niv)
    local t_deb = SysTime()
    image = image + 1
    local lan = e:GetLanceur()
    local g = e:GetGraine() or 1
    e.Pl = e.Pl or { graine = g }
    local Pl = e.Pl
    nPoi, nBou, nPou, nNua, nCai, nGer, nTra, nSil, nEto, nAP, nAL, nAC, nMQ = 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    if IsValid(lan) and t < 1.4 then B._FonduLocal = B._FonduLocal or {} B._FonduLocal[lan] = CurTime() + 0.3 end   -- doigts : cl_proxy
    -- 1. le lanceur : pof du jeu a la main, rouleau du jeu leve, lance
    if IsValid(lan) and t >= T_APPAR - 0.08 and t < T_APPAR + 0.19 then              -- pof du jeu a la main levee (apparition du rouleau)
        local hm = MainDroite(lan) + Z * 6                                          -- essai 6 : commence 0,1 s AVANT le rouleau, plus petit
        local vc = CAM - hm                                                          -- (relecteur : « 3 » enorme qui cachait la tete), devant
        vc:Normalize()                                                               -- le rouleau cote camera
        hm = hm + vc * 10
        PofG(hm.x, hm.y, hm.z, (t - (T_APPAR - 0.08)) * 1.5, 12, g + 3)
    end
    if IsValid(lan) and t >= T_APPAR and (t < T_LACHER or (not Pl.Q0 and t < T_POSE)) then RouleauTenu(e, t, lan) end
    if not Pl.Q0 then                                                                 -- (le pof de la main AVANT le message de zone)
        Emettre(POI, nPoi, MAT.pointe)
        Emettre(BOU, nBou, MAT.pof)
        return
    end
    local D = e.D
    if not D then D = Prendre() e.D = D end
    if D.pas == 0 then Preparer(D, Pl, t, 0) end
    Regler(niv or 0)
    -- 2. l'arche : papier du rouleau du jeu deroule, embouts du jeu, sceau, ligne de chakra bleue, pofs
    DessinArche(e, D, Pl, t, g)
    if e.Lacher and t >= T_LACHER and t < T_LACHER + 0.3 then local q = e.Lacher.pos PofG(q.x, q.y, q.z, (t - T_LACHER) * 1.5, 15, g + 4) end
    -- 3. kunai : sortent du papier, volent, se plantent ; 4. rafales
    if t >= min(T_FLOT0, RAF[1] - D_RAF - 0.3) then
        while D.pas < 3 do Preparer(D, Pl, t, 1, true) end                            -- (jamais en temps normal : pret 0,8 s avant)
        Paquets(D, t, FrameTime(), lan)
        Pluie(D, t, lan)
        Rafales(D, Pl, t, lan)
        ResoudrePaquets(D, t)
        Marques(D, MAT.terre, 0, 92, 72, 50)                                          -- au sol d'abord : terre retournee, fissures
        Marques(D, MAT.fissures, 12, 60, 44, 32)
        Armes(D)
        EmettreTraits(TRA, nTra, MAT.chakra)
        local pose = false
        for k = 1, D.ngr do
            local p = D.gr[k]
            if p.dsil then
                if not pose then SetMat(M_AME) pose = true end
                p.sil:Draw()
            end
        end
        EmettreTraits(SIL, nSil, M_AME)
        Emettre(CAI, nCai, MAT.roc)
        Emettre(POU, nPou, MAT.fumee2)
        Emettre(NUA, nNua, MAT.fumee)
        EmettreEtoiles()
        Emettre(GER, nGer, MAT.gerbe)
    end
    Emettre(POI, nPoi, MAT.pointe)
    Emettre(BOU, nBou, MAT.pof)
    charge_im = charge_im + (nPoi + nBou + nPou + nNua + nCai + nGer + nTra + nSil + nEto + nMQ * 2) * 0.55 + (nAP * 2 + nAL + nAC) * 0.4 + (D.nvol or 0)   -- us, cale sur bks91
    local dt = (SysTime() - t_deb) * 1000
    local St = S.STATS
    St.n, St.somme, St.max = St.n + 1, St.somme + dt, max(St.max, dt)
    St.armes, St.fils = max(St.armes, nAP + nAL), max(St.fils, nSil)
end
S.DessinerTout = function(e, t, _, niv) LireCamera() DessinerTout(e, t, niv) end
-- V9 : la secousse legere de la derniere salve pour une camera scriptee (banc) ; les joueurs ont util.ScreenShake
function S.Secousse(o)
    local dp, da = Vector(0, 0, 0), Angle(0, 0, 0)
    local Dn = S.DERNIER
    local a = Dn and Dn.Pl and Dn.Pl.Q0 and CurTime() - Dn.T0 - T_CHOC or -1
    if a >= 0 and a < 0.9 then
        local k = (1 - a / 0.9) ^ 2 * Clamp(1.3 - o:Distance(Dn.Pl.Q0 + Dn.Pl.f * (Dn.Pl.Lg * 0.5)) / (Dn.Pl.Lg * 0.5 + 1200), 0, 1) * 4
        dp = Vector(sin(a * 83), cos(a * 71), sin(a * 97 + 1)) * (k * 0.5)
        da = Angle(sin(a * 67) * k * 0.12, cos(a * 59) * k * 0.10, sin(a * 79) * k * 0.12)
    end
    return dp, da
end
-- point que regarde un joueur (harnais du banc) : le rouleau lance pendant son vol, puis l'arche et la pluie
function S.PointVue(Dn, t)
    if not Dn or not Dn.Pl then return end
    local Pl = Dn.Pl
    if t < T_POSE + 0.2 then return (Arche(Pl, S.Tete(t))) end
    return Pl.Q0 + Pl.f * (Pl.Lg * 0.42) + Z * (Pl.Ha * 0.28)                   -- V7 essai 3 : la bande qui part loin ET la pluie
end

-- ======================================================================================================== SUIVI DES LANCERS
-- LISTE : entites du sort presentes ; les hooks de dessin et de preparation n'existent que s'il y en a une
do
local LISTE, SUIVI = {}, {}
local function Niveau(e, t)                                                   -- 0 : image de la V10 ; plusieurs lanceurs ou tres loin : allege
    local n = 0
    for _, x in ipairs(LISTE) do
        if x.Pl and x.Pl.Q0 then
            local tx = CurTime() - x:GetT0()
            if tx >= T_FLOT0 - 0.3 and tx < T_DISP + 1.5 then n = n + 1 end
        end
    end
    local D, niv = e.D, n >= 3 and 2 or n == 2 and 1 or 0
    if D and D.Lg then
        local x, y, z = (D.q0x + D.q1x) * 0.5 - CX, (D.q0y + D.q1y) * 0.5 - CY, (D.q0z + D.q1z) * 0.5 - CZ
        local d = sqrt(x * x + y * y + z * z)
        if d > 10500 then niv = 2 elseif d > 7500 then niv = max(niv, 1) end
    end
    return niv
end
S.Niveau = Niveau
local Arreter
local function Purger()
    for i = #LISTE, 1, -1 do
        local e = LISTE[i]
        if not IsValid(e) or (e.GetSort and e:GetSort() ~= "s" and e:GetSort() ~= "") then
            Liberer(e)
            SUIVI[e] = nil
            table.remove(LISTE, i)
        end
    end
    if #LISTE == 0 then Arreter() end
end
local function Dessin(depth, sky, sky3d)
    if depth or sky or sky3d then return end
    local lu = false
    charge, charge_im = charge_im, 0                                          -- tous les lancers de l'image precedente
    for i = 1, #LISTE do
        local e = LISTE[i]
        if IsValid(e) and e.GetSort and e:GetSort() == "s" then
            local t = CurTime() - e:GetT0()
            if t > -0.2 and t < S.duree then
                if not lu then LireCamera() lu = true end
                DessinerTout(e, t, S.Niveau(e, t))
            end
        end
    end
end
local function Pense()
    local t_deb, dt = SysTime(), FrameTime()
    for i = 1, #LISTE do
        local e = LISTE[i]
        if IsValid(e) and e.Pl and e.Pl.Q0 and e.D then
            if e.D.pas < 4 or e.D.im < 33 then Preparer(e.D, e.Pl, CurTime() - e:GetT0(), dt) end
        end
    end
    S.STATS.prep = (S.STATS.prep or 0) + (SysTime() - t_deb) * 1000
    Purger()
end
Arreter = function()
    hook.Remove("PostDrawTranslucentRenderables", "ArkBukijutsu_S_Dessin")
    hook.Remove("Think", "ArkBukijutsu_S_Pense")
end
local function Suivre(e)
    if SUIVI[e] then return end
    SUIVI[e] = true
    LISTE[#LISTE + 1] = e
    if #LISTE == 1 then
        hook.Add("PostDrawTranslucentRenderables", "ArkBukijutsu_S_Dessin", Dessin)
        hook.Add("Think", "ArkBukijutsu_S_Pense", Pense)
    end
end
S.Suivre = Suivre                                                          -- appele par l'entite a sa creation (avant : hook OnEntityCreated permanent)
Arreter()
for _, e in ipairs(ents.FindByClass("ark_bukijutsu_sort")) do Suivre(e) end        -- (fichier recharge en cours de jeu)

net.Receive("ArkBukijutsu_S_Zone", function()
    local e = net.ReadEntity()
    local Q0, Q1, Ha = net.ReadVector(), net.ReadVector(), net.ReadFloat()
    -- 15/12/2026 : client en retard (chargement) : l'entite existe mais sans sa classe scriptee,
    -- donc sans ses accesseurs (GetGraine, GetT0) -> « attempt to call method 'GetGraine' ».
    if not IsValid(e) or not e.GetGraine then return end
    e.Pl = e.Pl or { graine = e:GetGraine() or 1 }
    local Pl = e.Pl
    local function Ent(v) return Vector(math.Round(v.x), math.Round(v.y), math.Round(v.z)) end
    Pl.Q0, Pl.Q1, Pl.Ha = Ent(Q0), Ent(Q1), math.Round(Ha)
    Zone(Pl)
    S.Secours()                                                              -- (lance avant la fin de la preparation : maillages et modeles d'abord)
    Liberer(e)
    e.D = Prendre()                                                           -- les 2 400 kunai : petites etapes, image par image (Pense)
    Suivre(e)
    S.DERNIER = { P = Pl.Psommet, T0 = e:GetT0(), e = e, Pl = Pl, f = Pl.f, r = Pl.r }   -- cameras du banc
end)

function S.Retirer(e)
    Liberer(e)
    for cle, r in pairs(e.MS or {}) do                                        -- modeles gardes pour le prochain lancer (2 au plus par sorte)
        local L = MODELES[cle] or {}
        MODELES[cle] = L
        if IsValid(r) then if #L < 2 then L[#L + 1] = r else r:Remove() end end
    end
    e.MS = nil
end
end

-- ======================================================================================================== PREPARATION A L'ENTREE EN JEU
-- une etape par image, puis le hook disparait : au premier lancer, il n'y a plus rien a construire
do
local function EssaiNombres()                                                 -- mesh.Position(x, y, z) accepte-t-il 3 nombres ? sens de la matrice ?
    local m = Matrix()
    m:SetRight(Vector(0, -1, 0))
    local _, _, _, _, _, e22 = m:Unpack()
    SIGNE_Y = e22 and e22 < 0 and -1 or 1
    local im = Mesh()
    local ok1, ok2 = true, true
    local v = Vector(0, 0, 0)
    M_Debut(im, TRIS, 1)
    for _ = 1, 3 do
        ok1 = pcall(PO, 0, 0, 0) and ok1
        if not ok1 then PO(v) end
        ok2 = pcall(NO, 0, 0, 1) and ok2
        if not ok2 then NO(v) end
        TC(0, 0, 0)
        AV()
    end
    M_Fin()
    im:Destroy()
    if not ok1 then local q = Vector(0, 0, 0) P3 = function(x, y, z) q:SetUnpacked(x, y, z) PO(q) end end
    if not ok2 then local q = Vector(0, 0, 0) N3 = function(x, y, z) q:SetUnpacked(x, y, z) NO(q) end end
end
local ETAPES, etape = { EssaiNombres, MaillagesKunai }, 0
for _, m in ipairs({ { "tete", "MODELE_ROULEAU", "reference" }, { "tenu", "MODELE_ROULEAU_B", "spl" } }) do
    ETAPES[#ETAPES + 1] = function()
        if not B[m[2]] then return end
        util.PrecacheModel(B[m[2]])
        local r = NouveauModele(B[m[2]], m[3])
        if not r then return end
        Papier(r, false)
        r:SetupBones()
        MODELES[m[1]] = MODELES[m[1]] or {}
        table.insert(MODELES[m[1]], r)
    end
end
for k = 1, 8 do ETAPES[#ETAPES + 1] = function() for i = (k - 1) * NMX / 8 + 1, k * NMX / 8 do MX[i] = Matrix() end end end
for k = 1, 8 do                                                               -- tableaux d'un lancer : taille deja faite
    ETAPES[#ETAPES + 1] = function()
        local D = RESERVE[1]
        if not D then D = NouveauD() Vider(D) RESERVE[1] = D end
        for j = (k - 1) * N / 8 + 1, k * N / 8 do
            for _, c in ipairs(CLES) do D[c][j] = 0 end
            for i = j * 12 - 11, j * 12 do D.M[i] = 0 end
            D.ordre[j] = 0
        end
    end
end
for k = 1, 4 do                                                               -- listes de l'image : taille deja faite
    ETAPES[#ETAPES + 1] = function()
        for i = (k - 1) * 6000 + 1, k * 6000 do TRA[i] = 0 SIL[i] = 0 if i <= 12000 then AP[i] = 0 AL[i] = 0 POI[i] = 0 POU[i] = 0 end end
    end
end
for _, s in ipairs({ "s_pl_se_throw_kunai_00.wav", "s_kunai_swing.wav", "s_pl_se_throw_kunai_01.wav", "s_pl_se_shuriken.wav", "s_kunai_hitwall.wav", "s_kunai_miss.wav",
    "s_pl_se_hit_kunai_00.wav", "s_pl_se_hit_kunai_01.wav", "s_pl_se_hit_kunai_02.wav", "s_kunai_hit.wav", "s_kunai_hit2.wav", "s_change.wav", "s_makimono_open1.wav",
    "s_makimono_open2.wav", "s_pl_se_paper2.wav", "s_pl_se_wing.wav", "s_reppu.wav", "s_pl_se_groundhit2.wav", "s_boss_strikeground.wav", "s_pl_se_break_rock_01.wav",
    "s_pl_se_senko.wav", "s_pl_se_kamatari1.wav" }) do
    ETAPES[#ETAPES + 1] = function() if B.SONS then util.PrecacheSound(B.SONS .. s) end end
end
local function Etape()
    etape = etape + 1
    if ETAPES[etape] then ETAPES[etape]() end
    if etape >= #ETAPES then hook.Remove("Think", "ArkBukijutsu_S_Precharge") end
end
S.Secours = function() while etape < 4 do Etape() end end
local function Precharger() if etape < #ETAPES then hook.Add("Think", "ArkBukijutsu_S_Precharge", Etape) end end
hook.Add("InitPostEntity", "ArkBukijutsu_S_Precharge", function() timer.Simple(1, Precharger) end)
if jit and jit.on then for _, f in ipairs({ Vu, Trait, TraitAxe, Carre, Axes, NombresMatrice }) do jit.on(f) end end   -- petits calculs sans appel au moteur : compiles
if IsValid(LocalPlayer()) then Precharger() end                                -- (fichier recharge en cours de jeu)
end
end
Client()

