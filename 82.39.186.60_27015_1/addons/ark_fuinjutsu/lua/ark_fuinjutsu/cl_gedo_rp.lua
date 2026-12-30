-- oink.industries
-- lua source: addons/ark_fuinjutsu/lua/ark_fuinjutsu/cl_gedo_rp.lua
-- ark_fuinjutsu/cl_gedo_rp.lua (19/12/2026) : la statue du SURGISSEMENT (sort RP), côté client : la statue, ses os, son déroulé, ses sons.
-- Effets autour (fissure, sol, nuages, aura, air, onde, écran) : cl_gedo_rp_fx.lua. Constantes : sh_gedo_rp.lua.
-- La statue est un ClientsideModel (aucune entité du serveur) du modèle déjà en jeu (gedo_mazo.mdl, art. 5), séquence « genoux » :
--   · elle MONTE du sol : tous les os descendus de la profondeur (comme ENT:Decaler, le modèle reste posé : piège du « modèle tout
--     noir »), plan de coupe au ras du sol ;
--   · ses MAINS AGRIPPENT LE BORD pendant qu'elle se hisse : IK à deux os (épaule, coude, poignet), coude poussé vers l'extérieur et le
--     haut, doigts vers le bas ; les autres os du bras suivent (même calcul que outils\statue.py du labo, vérifié sur le concept) ;
--   · ses neuf yeux s'ouvrent (formule de ENT:Paupieres) et REGARDENT celui qui la voit ; ouverts, ils LUISENT (iris non éclairé +
--     halo, cl_gedo_rp_fx.lua) ; fermés, rien ; sa bouche reste FERMÉE jusqu'au cri (mâchoire -5° en X local), puis s'ouvre d'un coup ;
--   · ses doigts se crispent sur le bord (22° en Z local sur les phalanges, comme le concept v2) ;
--   · CONTRE-JOUR : éclairage du modèle remplacé (face vers le lanceur sombre, dos et haut clairs) : silhouette sombre, bords clairs ;
--   · échelles d'os de Storm (G.ECHELLES), comme l'entité de la statue.
-- FPS : rien au-delà de 200 m ; os calculés seulement quand elle est dessinée ; pas de dessin dans la passe du ciel 3D ; pas d'ombre.
local F = ARK_FUINJUTSU
local G = F.GEDO
local R = F.GEDO_RP
local T = R.T
local Clamp, sin, cos, exp, max, min, floor, sqrt = math.Clamp, math.sin, math.cos, math.exp, math.max, math.min, math.floor, math.sqrt
local HAUT = Vector(0, 0, 1)
R.ACT = R.ACT or {}
local ACT = R.ACT
R.Fx = R.Fx or {}

local function L(a, b, t) return Clamp((t - a) / (b - a), 0, 1) end
local function Lisse(k) k = Clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function Sortie(k) k = Clamp(k, 0, 1) return 1 - (1 - k) ^ 3 end
local function Entree(k) k = Clamp(k, 0, 1) return k * k * k end
R.L, R.Lisse, R.Sortie, R.Entree = L, Lisse, Sortie, Entree

-- ── le déroulé (t : s après les paumes au sol ; tf : début de la retombée, en s après t0) ─────────────────────────────
--- profondeur sous le sol, en unités du modèle (échelle 1)
function R.Profondeur(t, tf)
    local p
    if t < T.annonce then p = R.ENFOUIE
    elseif t < T.annonce + 0.8 then p = R.ENFOUIE - 160 * Sortie(L(T.annonce, T.annonce + 0.8, t))   -- les branches du dos percent
    elseif t < T.agrippe then p = 400 - 70 * Sortie(L(T.annonce + 0.8, T.agrippe, t))               -- secousse : les mains jaillissent
    elseif t < T.hisse then
        local u = L(T.agrippe, T.hisse, t)
        p = 330 - 260 * (u - sin(2 * math.pi * 3 * u) / (2 * math.pi * 3))                           -- trois tractions, lourdes
    elseif t < T.debout then p = 70 * (1 - Sortie(L(T.hisse, T.debout, t)))
    else
        p = 0
        if t > T.cri_fin then                                                                          -- elle respire
            local ph = ((t - T.cri_fin) % R.SOUFFLE) / R.SOUFFLE
            p = 4 * (0.5 - 0.5 * cos(ph * 2 * math.pi))
        end
    end
    if tf and t > tf then p = max(p, R.ENFOUIE * Entree(L(tf, tf + T.retombee, t))) end
    return p
end

--- hauteur visée par une main au-dessus du sol (unités du modèle) ; d = retard de cette main
local function MainZ(t, d)
    local a = T.annonce + 0.8 + d
    if t < a then return -150 end
    if t < a + 0.35 then return -150 + 300 * Sortie(L(a, a + 0.35, t)) end             -- elle crève le sol
    if t < a + 0.6 then return 150 - 120 * Entree(L(a + 0.35, a + 0.6, t)) end        -- et s'abat sur le bord
    return 30
end
-- prise des mains (unités du modèle) : vers le lanceur, de côté, au-dessus du sol ; doigts crispés (degrés) ; mâchoire fermée (degrés)
R.PRISE = { fw = 92, gc = 88 }
R.CRISPE = 45
R.MACHOIRE = -5
--- poids de l'IK (1 = main sur le bord, 0 = pose « genoux », bras levés)
function R.PoidsMains(t, tf)
    if t < T.annonce + 0.8 then return 0 end
    local w = 1 - Lisse(L(T.lache, T.lache + 1.4, t))
    return w
end

--- part de la fermeture de la mâchoire (1 = fermée, -5°) selon la séquence : rien au cri, fondue à l'ouverture et à la fermeture
function R.Fermeture(seq, cyc)
    if seq == "genoux" then return 1 end
    if seq == "genoux_ouvre" then return 1 - Clamp(cyc, 0, 1) end
    if seq == "genoux_ferme" then return Clamp(cyc, 0, 1) end
    return 0
end

--- séquence et cycle de la bouche
function R.Bouche(t)
    if t < T.cri then return "genoux", 0 end
    if t < T.cri + 0.5 then return "genoux_ouvre", (t - T.cri) / 0.5 end
    if t < T.cri_fin then return "genoux_cri", 0 end
    if t < T.cri_fin + 0.6 then return "genoux_ferme", (t - T.cri_fin) / 0.6 end
    return "genoux", 0
end

local OUV = 0.32
--- ouverture des yeux (0..1, léger rebond) et secondes depuis qu'ils sont ouverts
function R.Yeux(t, tf)
    if tf and t >= tf then
        local x = (t - tf) / OUV
        if x >= 1 then return 0, 0 end
        return 1 - x ^ 3, t - T.bam
    end
    local u = t - (T.bam - OUV)
    if u <= 0 then return 0, 0 end
    if u < OUV then local x = u / OUV return 1 - (1 - x) ^ 3, 0 end
    return 1 + 0.05 * exp(-(u - OUV) * 8) * sin((u - OUV) * 25), u - OUV
end

-- ── les os ───────────────────────────────────────────────────────────────────────────────────────────────────────────
local function Os(s, nom)
    local id = s.os[nom]
    if id == nil then id = s.mdl:LookupBone(nom) or false s.os[nom] = id end
    return id
end

local function Image(seq, cyc)
    local n = G.SEQS[seq] and G.SEQS[seq].images or 1
    return Clamp(floor(cyc * (n - 1) + 0.5), 0, n - 1) + 1
end

local VK = Vector(1, 1, 1)
local function Echelles(ent, s)
    local E = G.ECHELLES and G.ECHELLES[s.seq]
    if not E then return end
    local f = Image(s.seq, s.cyc)
    for b, ks in pairs(E) do
        local id = Os(s, b)
        local k = id and ks[f] or 1
        if id and k ~= 1 then
            local m = ent:GetBoneMatrix(id)
            if m then
                VK.x, VK.y, VK.z = k, k, k
                m:Scale(VK)
                ent:SetBoneMatrix(id, m)
            end
        end
    end
end

local function RotV(v, k, an)
    local c, s_ = cos(an), sin(an)
    return v * c + k:Cross(v) * s_ + k * (k:Dot(v) * (1 - c))
end
local function Cols(m)
    return Vector(m:GetField(1, 1), m:GetField(2, 1), m:GetField(3, 1)), Vector(m:GetField(1, 2), m:GetField(2, 2), m:GetField(3, 2)),
        Vector(m:GetField(1, 3), m:GetField(2, 3), m:GetField(3, 3))
end
local function Poser(m, cols, t)
    for col, v in ipairs(cols) do m:SetField(1, col, v.x) m:SetField(2, col, v.y) m:SetField(3, col, v.z) end
    m:SetTranslation(t)
end

-- les neuf yeux du bandeau : la formule de ENT:Paupieres (entities/ark_fuinjutsu_gedo.lua), la cible du regard = celui qui regarde
local function Paupieres(ent, s)
    local PP = G.PAUPIERES
    if not PP or s.oc <= 0.001 then return end
    local it = Os(s, G.OS_TETE or "head")
    local mt = it and ent:GetBoneMatrix(it)
    if not mt then return end
    local Ph = mt:GetTranslation()
    local kt = 1
    local E = G.ECHELLES and G.ECHELLES[s.seq]
    if E and E[G.OS_TETE or "head"] then kt = E[G.OS_TETE or "head"][Image(s.seq, s.cyc)] or 1 end
    local ms = s.ech * kt
    local o, apres = s.oc, s.apres
    local oc = Clamp(o, 0, 1)
    local cible = (o > 0.5) and s.regard or nil
    for _, p in ipairs(PP) do
        local wu, wn
        for j, nom in ipairs({ p.haut, p.bas }) do
            local id = Os(s, nom)
            local m = id and ent:GetBoneMatrix(id)
            if m then
                local c1, c2, c3 = Cols(m)
                wu = c1 * p.up.x + c2 * p.up.y + c3 * p.up.z
                wu:Normalize()
                wn = c1 * p.n.x + c2 * p.n.y + c3 * p.n.z
                wn:Normalize()
                local k = 1 - 0.55 * oc
                local cols = {}
                for col, cv in ipairs({ c1, c2, c3 }) do cols[col] = (cv - wu * (cv:Dot(wu) * (1 - k))) * kt end
                local sg = (j == 1) and 1 or -1
                Poser(m, cols, Ph + (m:GetTranslation() - Ph) * kt + (wu * (sg * p.h * 0.40) - wn * (p.dh * 1.30)) * (ms * oc))
                ent:SetBoneMatrix(id, m)
            end
        end
        local id = p.globe and Os(s, p.globe)
        local m = id and ent:GetBoneMatrix(id)
        if m then
            local c1, c2, c3 = Cols(m)
            wn = wn or (c1 * p.n.x + c2 * p.n.y + c3 * p.n.z)
            wn:Normalize()
            local cols = { c1 * kt, c2 * kt, c3 * kt }
            local t = Ph + (m:GetTranslation() - Ph) * kt - wn * ((p.bombe + 0.5) * ms * (1 - oc))
            if cible and apres > 0 then
                local d = cible - t
                d:Normalize()
                local ax = wn:Cross(d)
                local sn = ax:Length()
                if sn > 1e-4 then
                    ax:Mul(1 / sn)
                    local an = min(math.asin(min(sn, 1)), math.rad(14)) * Clamp(apres / 0.5, 0, 1)
                    an = an + math.rad(1.5) * sin(CurTime() * 2.3 + p.k)
                    for col = 1, 3 do cols[col] = RotV(cols[col], ax, an) end
                end
            end
            Poser(m, cols, t)
            ent:SetBoneMatrix(id, m)
        end
    end
end

-- elle monte du sol : tous les os descendus (l'entité, donc son éclairage, reste au sol)
local function Decaler(ent, p)
    if p < 0.5 then return end
    for i = 0, ent:GetBoneCount() - 1 do
        local m = ent:GetBoneMatrix(i)
        if m then
            local t = m:GetTranslation()
            t.z = t.z - p
            m:SetTranslation(t)
            ent:SetBoneMatrix(i, m)
        end
    end
end

-- rotation minimale qui porte la direction u sur v (Rodrigues), en Matrix (translation nulle)
local function Entre(u, v)
    u = u:GetNormalized()
    v = v:GetNormalized()
    local c = u:Dot(v)
    local ax = u:Cross(v)
    local s_ = ax:Length()
    local M = Matrix()
    if s_ < 1e-6 then return M end
    ax:Mul(1 / s_)
    local x, y, z, t = ax.x, ax.y, ax.z, 1 - c
    M:SetField(1, 1, c + t * x * x) M:SetField(1, 2, t * x * y - s_ * z) M:SetField(1, 3, t * x * z + s_ * y)
    M:SetField(2, 1, t * x * y + s_ * z) M:SetField(2, 2, c + t * y * y) M:SetField(2, 3, t * y * z - s_ * x)
    M:SetField(3, 1, t * x * z - s_ * y) M:SetField(3, 2, t * y * z + s_ * x) M:SetField(3, 3, c + t * z * z)
    return M
end

local function Enfants(ent, s)
    if s.enfants then return s.enfants end
    local e = {}
    for i = 0, ent:GetBoneCount() - 1 do
        local p = ent:GetBoneParent(i)
        if p and p >= 0 then e[p] = e[p] or {} table.insert(e[p], i) end
    end
    s.enfants = e
    return e
end

-- les os hors de la chaîne suivent le déplacement de leur plus proche ancêtre de la chaîne (doigts, os de torsion, anneau)
local function Propager(ent, s, chaine, D, b, d)
    for _, c in ipairs(Enfants(ent, s)[b] or {}) do
        if chaine[c] then
            Propager(ent, s, chaine, D, c, D[c])
        else
            local m = ent:GetBoneMatrix(c)
            if m then ent:SetBoneMatrix(c, d * m) end
            Propager(ent, s, chaine, D, c, d)
        end
    end
end

--- une main : poignet en T, coude vers pole, doigts vers doigts ; w mêle avec la pose de l'animation
local function Agripper(ent, s, b, T_, pole, doigts, w)
    local Mu, Mf, Mh = ent:GetBoneMatrix(b.u), ent:GetBoneMatrix(b.f), ent:GetBoneMatrix(b.h)
    if not (Mu and Mf and Mh) then return end
    local S, E, H = Mu:GetTranslation(), Mf:GetTranslation(), Mh:GetTranslation()
    local Md = b.d and ent:GetBoneMatrix(b.d)
    local Fd = Md and (Md:GetTranslation() - H) or (H - E)
    T_ = LerpVector(w, H, T_)
    local a, bb = E:Distance(S), H:Distance(E)
    local v = T_ - S
    local dl = v:Length()
    if dl < 1 or a < 1 or bb < 1 then return end
    local dr = v / dl
    local d = min(dl, (a + bb) * 0.995)
    local cA = Clamp((a * a + d * d - bb * bb) / (2 * a * d), -1, 1)
    local ea = E - S
    ea = ea - dr * ea:Dot(dr)
    if ea:LengthSqr() < 1e-6 then ea = pole end
    local pn = LerpVector(w, ea:GetNormalized(), pole)
    pn = pn - dr * pn:Dot(dr)
    if pn:LengthSqr() < 1e-6 then return end
    pn:Normalize()
    local E2 = S + (dr * cA + pn * sqrt(1 - cA * cA)) * a
    local H2 = S + dr * d
    local R1 = Entre(E - S, E2 - S)
    local R2 = Entre(R1 * (H - E), H2 - E2) * R1
    local fd = R2 * Fd
    local R3 = Entre(fd, LerpVector(w, fd:GetNormalized(), doigts)) * R2
    local Nu, Nf, Nh = R1 * Mu, R2 * Mf, R3 * Mh
    Nu:SetTranslation(S)
    Nf:SetTranslation(E2)
    Nh:SetTranslation(H2)
    local D = { [b.u] = Nu * Mu:GetInverse(), [b.f] = Nf * Mf:GetInverse(), [b.h] = Nh * Mh:GetInverse() }
    ent:SetBoneMatrix(b.u, Nu)
    ent:SetBoneMatrix(b.f, Nf)
    ent:SetBoneMatrix(b.h, Nh)
    if D[b.u] and D[b.f] and D[b.h] then Propager(ent, s, { [b.u] = true, [b.f] = true, [b.h] = true }, D, b.u, D[b.u]) end
end

-- rotation d'un os dans son propre repère (comme ManipulateBoneAngles, mais après l'IK), ses enfants suivent ; axe 1 = X, 3 = Z
local RL
local function TournerLocal(ent, s, id, axe, deg)
    local m = id and ent:GetBoneMatrix(id)
    if not m or deg == 0 then return end
    RL = RL or Matrix()
    local a = math.rad(deg)
    local c, s_ = cos(a), sin(a)
    RL:Identity()
    if axe == 1 then
        RL:SetField(2, 2, c) RL:SetField(2, 3, -s_) RL:SetField(3, 2, s_) RL:SetField(3, 3, c)
    else
        RL:SetField(1, 1, c) RL:SetField(1, 2, -s_) RL:SetField(2, 1, s_) RL:SetField(2, 2, c)
    end
    local n = m * RL
    local D = n * m:GetInverse()
    ent:SetBoneMatrix(id, n)
    if D then Propager(ent, s, { [id] = true }, { [id] = D }, id, D) end
end

-- bouche fermée jusqu'au cri (la pose « genoux » montre les dents entrouvertes)
local function Machoire(ent, s)
    local k = R.Fermeture(s.seq, s.cyc)
    if k > 0.01 then TournerLocal(ent, s, Os(s, "jaw"), 1, R.MACHOIRE * k) end
end

-- doigts crispés sur le bord : phalanges 1 et 2 des quatre doigts, pouce à moitié (axe Z local des doigts du Biped)
-- crochus par-dessus la lèvre du trou (concept v3) : 1re phalange à peine (6°), 2e et 3e à fond (45°), pouce à moitié
local PHALANGES = { { "finger1", 0.13 }, { "finger11", 1 }, { "finger12", 1 }, { "finger2", 0.13 }, { "finger21", 1 }, { "finger22", 1 },
    { "finger3", 0.13 }, { "finger31", 1 }, { "finger32", 1 }, { "finger4", 0.13 }, { "finger41", 1 }, { "finger42", 1 }, { "finger01", 0.5 } }
local function Crisper(ent, s, cote, deg)
    if deg < 0.5 then return end
    for _, f in ipairs(PHALANGES) do TournerLocal(ent, s, Os(s, cote .. " " .. f[1]), 3, deg * f[2]) end
end

local function Bras(s, cote)
    s.bras = s.bras or {}
    if s.bras[cote] ~= nil then return s.bras[cote] end
    local p = cote .. " "
    local u, f, h = Os(s, p .. "upperarm"), Os(s, p .. "forearm"), Os(s, p .. "hand")
    s.bras[cote] = (u and f and h) and { u = u, f = f, h = h, d = Os(s, p .. "finger22") or nil } or false
    return s.bras[cote]
end

local function Mains(ent, s)
    local fw, gc = s.fw, s.gauche
    for _, cote in ipairs({ "l", "r" }) do
        local b = Bras(s, cote)
        if b then
            -- côté : « l » est à gauche de la statue dans le SMD ; vérifié sur les os une fois (un modèle retourné ne casse rien)
            if b.sg == nil then
                local m = ent:GetBoneMatrix(b.u)
                b.sg = (m and (m:GetTranslation() - s.site):Dot(gc) < 0) and -1 or 1
            end
            local sg = b.sg
            local e = s.ech
            local z = MainZ(s.t, cote == "l" and 0 or 0.3)
            local T_ = s.site + fw * (R.PRISE.fw * e) + gc * (R.PRISE.gc * sg * e) + HAUT * (z * e)
            local pole = (fw * -0.15 + gc * sg + HAUT * 0.9):GetNormalized()
            local doigts = (fw * 0.96 + gc * (0.12 * sg) + HAUT * -0.22):GetNormalized()   -- vers le groupe, par-dessus la lèvre
            Agripper(ent, s, b, T_, pole, doigts, s.w)
            Crisper(ent, s, cote, R.CRISPE * s.w)
        end
    end
end

local function OsRP(ent)
    local s = ent.ArkGedoRP
    if not s or s.t == nil then return end
    Echelles(ent, s)
    Machoire(ent, s)
    Paupieres(ent, s)
    Decaler(ent, s.enf * s.ech)
    if s.w > 0.001 then Mains(ent, s) end
end

-- ── dessin ───────────────────────────────────────────────────────────────────────────────────────────────────────────
local CIEL = false
hook.Add("PreDrawSkyBox", "ArkGedoRP_Ciel", function() CIEL = true end)
hook.Add("PostDrawSkyBox", "ArkGedoRP_Ciel", function() CIEL = false end)

-- contre-jour : la lumière du lieu (sa force seulement) répartie sur les six faces du cube d'éclairage du modèle ; ce qui regarde
-- le lanceur reste sombre, le dos et le haut prennent la lumière, les flancs à moitié : silhouette sombre aux bords clairs
-- faces du cube dans l'ordre du moteur : 0 +X, 1 -X, 2 +Y, 3 -Y, 4 haut, 5 bas
local FACES = { { 0, Vector(1, 0, 0) }, { 1, Vector(-1, 0, 0) }, { 2, Vector(0, 1, 0) }, { 3, Vector(0, -1, 0) } }
local function ContreJour(s)
    local c = render.GetLightColor(s.site + HAUT * (R.HAUT * 0.6 * s.ech))
    local l = Clamp((c.x + c.y + c.z) / 3, 0.12, 1.2)
    for _, f in ipairs(FACES) do
        local k = f[2]:Dot(s.fw)                     -- 1 : face tournée vers le lanceur
        local v = (k > 0) and Lerp(k, 0.55, 0.30) or Lerp(-k, 0.55, 0.85)   -- flancs bornés : la pierre reste brun sombre de côté
        render.SetModelLighting(f[1], v * l * 0.95, v * l * 0.94, v * l)
    end
    render.SetModelLighting(4, 0.85 * l, 0.83 * l, 0.80 * l)
    render.SetModelLighting(5, 0.07 * l, 0.06 * l, 0.08 * l)
    -- le LISERÉ : une lumière directionnelle de derrière, en haut, du côté du soleil de la carte (gauche par défaut) ; elle ne
    -- touche que ce qui se tourne vers elle : bord net sur l'épaule, le bras, la pointe du dos ; la face reste sombre
    if s.coteSoleil == nil then
        local sun = util.GetSunInfo and util.GetSunInfo()
        s.coteSoleil = (sun and sun.direction and sun.direction:Dot(s.gauche) < 0) and -1 or 1
    end
    s.lisere = s.lisere or { { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(0, 0, 0),
        dir = (s.fw * 0.70 - s.gauche * (0.55 * s.coteSoleil) - HAUT * 0.45):GetNormalized() } }
    local li = s.lisere[1].color
    li.x, li.y, li.z = 1.5 * l, 1.3 * l, 1.0 * l
    render.SetLocalModelLights(s.lisere)
end

-- corps : le matériau du jeu a un « lightwarp » toon + half-lambert, qui rend au moins la MOITIÉ de toute lumière directe à
-- toutes les faces (vu au banc du 19/12 : la lumière du liseré éclairait toute la face). Pour ce seul dessin, une copie sans
-- lightwarp ni half-lambert : la face reste au cube sombre, la lumière de derrière ne prend que les bords tournés vers elle.
-- $color2 : la texture du jeu est beige rosé (moyenne 156, 136, 129) ; vue de côté au soleil, la statue tirait sur la chair
-- (supervision du 19/12). Teintée brun pierre, comme au concept.
local MAT_CORPS, MAT_OEIL
local function MatCorps()
    MAT_CORPS = MAT_CORPS or CreateMaterial("ark_gedorp_corps1", "VertexLitGeneric", { ["$basetexture"] = "ark_fuinjutsu/ark_fj_gedo_3gdmbody",
        ["$bumpmap"] = "ark_fuinjutsu/ark_fj_gedo_n", ["$alphatest"] = "1", ["$model"] = "1", ["$color2"] = "[0.54 0.47 0.41]" })
    return MAT_CORPS
end
local function MatOeil()
    MAT_OEIL = MAT_OEIL or CreateMaterial("ark_gedorp_oeil1", "UnlitGeneric", { ["$basetexture"] = "ark_fuinjutsu/ark_fj_gedo_oeil",
        ["$color2"] = "[0.92 0.82 1.08]", ["$model"] = "1" })
    return MAT_OEIL
end
local function IndexCorps(s)
    if s.icorps then return s.icorps end
    s.icorps = {}
    for i, nom in ipairs(s.mdl:GetMaterials() or {}) do
        if string.find(nom, "ark_fj_gedo", 1, true) and not string.find(nom, "oeil", 1, true) and not string.find(nom, "contour", 1, true) then
            s.icorps[#s.icorps + 1] = i - 1
        end
    end
    return s.icorps
end

-- yeux ouverts : l'iris non éclairé (la texture du jeu, teintée lilas pâle), quelle que soit la lumière ; le halo est dans _fx
local function IndexOeil(s)
    if s.ioeil ~= nil then return s.ioeil end
    s.ioeil = false
    for i, nom in ipairs(s.mdl:GetMaterials() or {}) do
        if string.find(nom, "gedo_oeil", 1, true) then s.ioeil = i - 1 break end
    end
    return s.ioeil
end

local function Dessiner(self, flags)
    if CIEL then return end
    local s = self.ArkGedoRP
    if not s then return end
    render.SetLightingOrigin(s.site + HAUT * max(R.HAUT * s.ech * 0.5, 60))
    local avant = render.EnableClipping(true)
    render.PushCustomClipPlane(HAUT, s.site.z - 6)       -- rien sous le sol (sol mince, grotte dessous)
    render.SuppressEngineLighting(true)
    ContreJour(s)
    local mc = MatCorps()
    for _, i in ipairs(IndexCorps(s)) do render.MaterialOverrideByIndex(i, mc) end
    local io = s.oc > 0.25 and IndexOeil(s)
    if io then
        render.MaterialOverrideByIndex(io, MatOeil())
    end
    self:DrawModel(flags)
    render.MaterialOverrideByIndex()
    render.SetLocalModelLights()
    render.SuppressEngineLighting(false)
    render.PopCustomClipPlane()
    render.EnableClipping(avant)
end

local function Creer(s)
    local m = ClientsideModel(G.MODELE, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return end
    m:SetPos(s.site)
    m:SetAngles(Angle(0, s.lacet, 0))
    m:SetModelScale(s.ech, 0)
    m:DrawShadow(false)
    local l = R.LARGE * 1.7 * s.ech
    m:SetRenderBounds(Vector(-l, -l, -20), Vector(l, l, R.HAUT * 1.15 * s.ech))
    m.ArkGedoRP = s
    m.RenderOverride = Dessiner
    m:AddCallback("BuildBonePositions", OsRP)
    m:SetNoDraw(true)
    s.mdl = m
    s.os = {}
    s.seqIds = {}
end

-- ── sons (CSoundPatch, arrêtés à heure fixe : jamais une boucle qui s'oublie) ───────────────────────────────────────
local NIVEAUX = { annonce = 95, percee = 120, agrippe = 115, hisse = 110, yeux = 115, cri = 130, souffle = 95, pression = 100, retour = 115 }
local VOLUMES = { annonce = 0.9, percee = 1, agrippe = 0.95, hisse = 0.85, yeux = 0.9, cri = 1, souffle = 0.55, pression = 0.6, retour = 0.9 }
for _, chemin in pairs(R.SONS) do util.PrecacheSound(chemin) end

local function Jouer(s, nom, duree)
    if not IsValid(s.mdl) then return end
    local p = s.sons[nom]
    if p then p:Stop() end
    p = CreateSound(s.mdl, R.SONS[nom])
    if not p then return end
    p:SetSoundLevel(NIVEAUX[nom] or 100)
    p:PlayEx(VOLUMES[nom] or 1, 100)
    s.sons[nom] = p
    s.arret[nom] = CurTime() + (duree or R.DUREES[nom] or 8)
    return p
end

local function Couper(s)
    for _, p in pairs(s.sons) do p:Stop() end
    s.sons, s.arret = {}, {}
end

-- ── événements : chacun joue une fois ; un retardataire saute ceux de plus d'une seconde ─────────────────────────────
local EVTS = {
    { 0.0, "annonce" }, { T.annonce, "percee" }, { T.annonce + 0.8, "jaillit" }, { T.agrippe, "agrippe" }, { T.agrippe + 0.2, "hisse" },
    { T.bam, "yeux" }, { T.cri, "cri" }, { T.cri_fin - 1.0, "pression" },
}
local function Evenement(s, nom)
    if nom == "pression" then
        local p = Jouer(s, "pression", 1e6)
        if p then p:ChangeVolume(0, 0) p:ChangeVolume(VOLUMES.pression, 2.5) end
    elseif nom == "jaillit" then
        -- (pas de son à part : « percee » couvre les branches, « agrippe » les mains)
    elseif nom ~= "retombee" and R.SONS[nom] then
        Jouer(s, nom)
    end
    if R.Fx.Evenement then R.Fx.Evenement(s, nom) end
end

local function Retombee(s)
    if s.retombe then return end
    s.retombe = true
    local p = s.sons.pression
    if p then p:FadeOut(3) s.arret.pression = CurTime() + 3.2 end
    Jouer(s, "retour")
    if R.Fx.Evenement then R.Fx.Evenement(s, "retombee") end
end

local function Retirer(id)
    local s = ACT[id]
    if not s then return end
    Couper(s)
    if R.Fx.Fermer then R.Fx.Fermer(s) end
    if IsValid(s.mdl) then s.mdl:Remove() end
    ACT[id] = nil
end

-- ── chaque image ─────────────────────────────────────────────────────────────────────────────────────────────────────
local function MettreAJour(s, t, tf, now, oeil, lp)
    s.t, s.tf = t, tf
    s.dist = oeil:Distance(s.site)
    -- événements
    for i, e in ipairs(EVTS) do
        if not s.faits[i] and t >= e[1] and t < tf then
            s.faits[i] = true
            if t < e[1] + 1.0 or e[2] == "pression" then Evenement(s, e[2]) end
        end
    end
    if t >= tf then Retombee(s) end
    if t > T.cri_fin and t < tf - 1 then                                       -- elle respire
        local k = floor((t - T.cri_fin) / R.SOUFFLE)
        if k ~= s.souffle then
            s.souffle = k
            Jouer(s, "souffle")
            if R.Fx.Evenement then R.Fx.Evenement(s, "souffle") end
        end
    end
    for nom, h in pairs(s.arret) do
        if now > h then
            if s.sons[nom] then s.sons[nom]:Stop() end
            s.sons[nom], s.arret[nom] = nil, nil
        end
    end
    -- la statue
    local m = s.mdl
    local visible = t >= T.annonce and s.dist < R.VUE and t < tf + T.retombee
    m:SetNoDraw(not visible)
    if visible then
        s.enf = R.Profondeur(t, tf)
        s.w = R.PoidsMains(t, tf)
        s.seq, s.cyc = R.Bouche(t)
        s.oc, s.apres = R.Yeux(t, tf)
        s.regard = IsValid(lp) and lp:EyePos() or oeil
        local sid = s.seqIds[s.seq]
        if sid == nil then sid = m:LookupSequence(s.seq) or -1 s.seqIds[s.seq] = sid end
        if sid >= 0 and m:GetSequence() ~= sid then m:ResetSequence(sid) end
        m:SetCycle(Clamp(s.cyc, 0, 1))
        m:SetPlaybackRate(0)
        m:InvalidateBoneCache()
    end
    if R.Fx.Image then R.Fx.Image(s, t, tf) end
end

hook.Add("Think", "ArkGedoRP", function()
    if next(ACT) == nil then return end
    local now = CurTime()
    local oeil = EyePos()
    local lp = LocalPlayer()
    for id, s in pairs(ACT) do
        local t = now - s.t0
        local tf = s.fin - s.t0
        if t > tf + T.retombee + 1.5 or not IsValid(s.mdl) then
            Retirer(id)
        else
            MettreAJour(s, t, tf, now, oeil, lp)
        end
    end
end)

-- ── réception ────────────────────────────────────────────────────────────────────────────────────────────────────────
net.Receive("ArkGedoRP", function()
    local op = net.ReadUInt(2)
    local id = net.ReadUInt(16)
    if op == 1 then
        local lanceur = net.ReadEntity()
        local site = net.ReadVector()
        local lacet = net.ReadFloat()
        local ech = net.ReadFloat()
        local t0 = net.ReadFloat()
        local fin = net.ReadFloat()
        local depart = net.ReadVector()
        if ACT[id] then ACT[id].fin = min(ACT[id].fin, fin) return end
        local a = Angle(0, lacet, 0)
        local s = { id = id, lanceur = lanceur, site = site, lacet = lacet, ech = Clamp(ech, 0.5, 4), t0 = t0, fin = fin, depart = depart,
                    fw = a:Forward(), gauche = -a:Right(), sons = {}, arret = {}, faits = {}, enf = R.ENFOUIE, w = 0, oc = 0, apres = 0,
                    seq = "genoux", cyc = 0 }
        Creer(s)
        if not IsValid(s.mdl) then return end
        ACT[id] = s
        if R.Fx.Ouvrir then R.Fx.Ouvrir(s) end
    elseif op == 2 then
        local fin = net.ReadFloat()
        local s = ACT[id]
        if s then
            s.fin = min(s.fin, fin)
            if R.Fx.Retombee then R.Fx.Retombee(s) end
        end
    end
end)

hook.Add("PostCleanupMap", "ArkGedoRP", function() for id in pairs(ACT) do Retirer(id) end end)

-- ── préchauffage ─────────────────────────────────────────────────────────────────────────────────────────────────────
-- La première fois qu'un client voit le sort, rien ne doit se lire sur le disque (bancs du 19/12 : 510 ms de gel au premier
-- lancement à froid, 24 ms au premier dessin, 15 ms au premier son de la retombée ; modèle et sons étaient pourtant
-- précachés). Une seule fois par session, 25 s après l'arrivée du joueur, UN élément toutes les 0,4 s : chaque son joué
-- muet puis arrêté, puis le modèle (matériaux du corps et des yeux), les fumées, les halos et les distorsions dessinés une fois
-- dans une texture de 64 px hors écran.
local CHAUD = { etapes = {}, dessin = nil }
local RT_CHAUD
local function DessinerHorsEcran(fn)
    RT_CHAUD = RT_CHAUD or GetRenderTarget("ark_gedorp_chaud", 64, 64)
    render.PushRenderTarget(RT_CHAUD)
    cam.Start3D(Vector(-900, 0, 260), Angle(10, 0, 0), 60, 0, 0, 64, 64)
    local ok, err = pcall(fn)
    cam.End3D()
    render.PopRenderTarget()
    if not ok then ErrorNoHalt("[gedo rp] préchauffage : " .. tostring(err) .. "\n") end
end
-- le hook n'existe que pendant le préchauffage (quelques secondes), puis il est retiré ; la cible de rendu est nommée et
-- créée une seule fois par le moteur (64 px)
local function Rendu()
    local fn = CHAUD.dessin
    if not fn then return end
    CHAUD.dessin = nil
    DessinerHorsEcran(fn)
    if #CHAUD.etapes == 0 then hook.Remove("PostRender", "ArkGedoRP_Chaud") end
end
local function Prechauffer()
    if CHAUD.fait then return end
    CHAUD.fait = true
    hook.Add("PostRender", "ArkGedoRP_Chaud", Rendu)
    local lp = LocalPlayer()
    for _, chemin in SortedPairs(R.SONS) do
        CHAUD.etapes[#CHAUD.etapes + 1] = function()
            if not IsValid(lp) then return end
            -- volume 0,001 (-60 dB, inaudible) et non 0 : un CSoundPatch à volume 0 n'est pas démarré par le moteur, donc
            -- jamais chargé (banc g4 du 19/12 : préchauffage à 0 sans effet sur les gels)
            local p = CreateSound(lp, chemin)
            if not p then return end
            p:SetSoundLevel(0)
            p:PlayEx(0.001, 100)
            timer.Simple(0.3, function() p:Stop() end)
        end
    end
    CHAUD.etapes[#CHAUD.etapes + 1] = function()
        -- le VRAI dessin de la statue (Dessiner : cube d'éclairage, lumière du liseré, plan de coupe, matériaux remplacés, yeux
        -- ouverts), sur un état factice : mêmes combinaisons de shaders qu'au sort (banc g5 : 20 ms encore au premier dessin
        -- quand le préchauffage dessinait sans lumière locale ni plan de coupe)
        CHAUD.dessin = function()
            local m = ClientsideModel(G.MODELE, RENDERGROUP_OPAQUE)
            if not IsValid(m) then return end
            m:SetNoDraw(true)
            m:SetPos(Vector(0, 0, 0))
            m.ArkGedoRP = { mdl = m, site = Vector(0, 0, 0), fw = Vector(-1, 0, 0), gauche = Vector(0, -1, 0), ech = 1, oc = 1 }
            m:SetupBones()
            local ok, err = pcall(Dessiner, m, STUDIO_RENDER)
            m:Remove()
            for _, chemin in ipairs(R.Fx.ROCS or {}) do            -- les blocs de roche de la percée
                local r = ClientsideModel(chemin, RENDERGROUP_TRANSLUCENT)
                if IsValid(r) then
                    r:SetNoDraw(true)
                    r:SetPos(Vector(0, 0, 200))
                    r:SetRenderMode(RENDERMODE_TRANSCOLOR)
                    r:DrawModel()
                    r:Remove()
                end
            end
            if not ok then error(err, 0) end
        end
    end
    CHAUD.etapes[#CHAUD.etapes + 1] = function()
        if R.Fx.Prechauffer then CHAUD.dessin = R.Fx.Prechauffer else hook.Remove("PostRender", "ArkGedoRP_Chaud") end
    end
    timer.Create("ArkGedoRP_Chaud", 0.4, #CHAUD.etapes, function()
        local f = table.remove(CHAUD.etapes, 1)
        if f then f() end
        if #CHAUD.etapes == 0 then CHAUD.fin = CurTime() end
    end)
end
R.Prechauffer, R.CHAUD = Prechauffer, CHAUD            -- lecture et appel par les outils de mesure (banc)
hook.Add("InitPostEntity", "ArkGedoRP_Chaud", function() timer.Simple(25, Prechauffer) end)
if IsValid(LocalPlayer()) then timer.Simple(25, Prechauffer) end      -- rechargement à chaud du fichier

