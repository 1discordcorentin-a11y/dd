-- oink.industries
-- lua source: addons/ark_fuinjutsu/lua/ark_fuinjutsu/cl_anim_lanceur.lua
-- ark_fuinjutsu/cl_anim_lanceur.lua (29/11/2026 soir) : ANIMATION DU LANCEUR pendant tout le scellement (client).
-- Toshi : « pour la tech de Fuinjutsu faut faire une animation ». Avant : l'anim de lancer « uchihaflame » figée sur une image.
-- Déroulé : mudras (ARK_MUDRAS_NV2) -> il pose un genou à terre et PLAQUE ses deux paumes au sol, net et puissant, pile quand le sceau
-- au sol apparaît (uchihaflame, image 0,92 s = paumes au sol, cf. D:\ss_mudras\_travail\anims_lancer\lancers_table.json)
-- -> il TIENT la pose (gel de l'anim, F.LANCER_ANIM) pendant que les chaînes tirent : ce fichier ajoute par-dessus une COUCHE
-- d'effort (tremblement, épaules qui forcent au rythme des chaînes, souffle) -> quand l'âme entre dans le ventre de l'hôte, il
-- POUSSE (buste et tête plongent, bras qui appuient) -> à la fin, le gel s'arrête et l'anim le relève.
-- Couche posée dans BuildBonePositions du « corps » du proxy des mudras (ARK_MUDRAS_NV2.CorpsVisible), APRÈS la recopie des os de
-- l'anim : rotation de chaque os et de ses descendants autour de son pivot, axes du monde (lacet du lanceur). Rien côté serveur,
-- aucun fichier de D:\ss_mudras modifié. Rien sans scellement en cours.
local F = ARK_FUINJUTSU
local T = F.T
local sin, cos, exp, max, min, abs, Clamp = math.sin, math.cos, math.exp, math.max, math.min, math.abs, math.Clamp
local function L(a, b, t) return Clamp((t - a) / (b - a), 0, 1) end
local function Lisse(k) return k * k * (3 - 2 * k) end

-- lanceur -> t0 du scellement (s), lu sur les scellements actifs
local function TempsLanceur(ply)
    for _, a in pairs(F.ACT or {}) do
        if a.ply == ply and a.t0 then return CurTime() - a.t0, a end
    end
end
F.TempsLanceur = TempsLanceur
function F.TempsOndeLanceur(a)
    local H = (a.G and a.G.H) or 600
    local ply = a.ply
    if not (IsValid(ply) and IsValid(a.biju)) then return F.TL.cri + 0.6 end
    local dx = ply:GetPos() - a.biju:GetPos()
    dx.z = 0
    return F.TL.cri + 0.04 + math.max(0, dx:Length() - H * 0.30) / F.VitesseOnde(H)
end

-- POUSSÉE : au moment où l'âme entre dans le ventre
local function Poussee(t)
    local te = T.entree
    if t < te - 0.30 or t > te + 1.3 then return 0 end
    return Lisse(L(te - 0.30, te - 0.05, t)) * (1 - Lisse(L(te + 0.45, te + 1.25, t)))
end
-- PLAQUAGE : petit écrasement à l'impact des paumes (t = 0), rebond amorti
local function Plaquage(t)
    if t < 0 or t > 0.8 then return 0 end
    return exp(-t * 7) * cos(t * 16)
end
-- EFFORT (0..1) : les chaînes tirent (jaillissement, résistance, arraché), puis il tient le bijū au sol (plus faible quand il est soumis)
local function Effort(t, a)
    if t < 0.2 or t > T.fin - 0.5 then return 0 end
    local e = 0.35 * Lisse(L(0.2, 0.8, t))
    if t > T.resiste and t < T.impact + 0.6 then e = max(e, 0.75 + 0.25 * Lisse(L(T.tension - 0.1, T.tension + 0.1, t))) end
    local ag = F.Agitation and F.Agitation(t, a) or 0
    e = max(e, 0.40 + 0.50 * ag)
    if t > T.soumis then e = max(0.35, e) end
    if t > T.entree + 1.3 then e = e * (1 - Lisse(L(T.entree + 1.3, T.chaines_fin, t))) + 0.18 end
    return e * (1 - Lisse(L(T.fin - 1.1, T.fin - 0.5, t)))
end
F.EffortLanceur = Effort

-- rotation (axe unitaire monde, degrés) autour d'un pivot, en matrice 4x4
local function MatRot(ax, deg, piv)
    local a = math.rad(deg)
    local c, s, C = cos(a), sin(a), 1 - cos(a)
    local x, y, z = ax.x, ax.y, ax.z
    local r = {
        { c + x * x * C, x * y * C - z * s, x * z * C + y * s, 0 },
        { y * x * C + z * s, c + y * y * C, y * z * C - x * s, 0 },
        { z * x * C - y * s, z * y * C + x * s, c + z * z * C, 0 },
        { 0, 0, 0, 1 },
    }
    local R = Matrix(r)
    local m = Matrix()
    m:SetTranslation(piv)
    m:Mul(R)
    local b = Matrix()
    b:SetTranslation(-piv)
    m:Mul(b)
    return m
end

local OS = { "ValveBiped.Bip01_Spine", "ValveBiped.Bip01_Spine1", "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Neck1", "ValveBiped.Bip01_Head1",
             "ValveBiped.Bip01_L_Clavicle", "ValveBiped.Bip01_R_Clavicle", "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_R_UpperArm",
             "ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_R_Calf" }
F.GENOU = 1          -- 30/11 : genou droit à terre pendant la tenue (0 = accroupi comme l'anim d'origine)

local function Carte(corps)
    if corps.ArkFJ_Os then return corps.ArkFJ_Os end
    local idx, enf = {}, {}
    local nb = corps:GetBoneCount() or 0
    for i = 0, nb - 1 do enf[i] = {} end
    for i = 0, nb - 1 do
        local p = corps:GetBoneParent(i)
        if p and p >= 0 and enf[p] then table.insert(enf[p], i) end
    end
    for _, n in ipairs(OS) do idx[n] = corps:LookupBone(n) end
    -- descendants (os compris)
    local desc = {}
    for _, n in ipairs(OS) do
        local i = idx[n]
        if i then
            local l, pile = {}, { i }
            while #pile > 0 do
                local k = table.remove(pile)
                l[#l + 1] = k
                for _, c in ipairs(enf[k] or {}) do pile[#pile + 1] = c end
            end
            desc[n] = l
        end
    end
    corps.ArkFJ_Os = { idx = idx, desc = desc }
    return corps.ArkFJ_Os
end

local function Tourner(corps, carte, nom, ax, deg)
    if abs(deg) < 0.01 then return end
    local i = carte.idx[nom]
    if not i then return end
    local Mi = corps:GetBoneMatrix(i)
    if not Mi then return end
    local R = MatRot(ax, deg, Mi:GetTranslation())
    for _, k in ipairs(carte.desc[nom]) do
        local Mk = corps:GetBoneMatrix(k)
        if Mk then
            local n = Matrix(R:ToTable())
            n:Mul(Mk)
            local pe = corps.ArkMudrasProxy and corps.ArkMudrasProxy.ecrit
            if (not pe or pe[k]) and corps:BoneHasFlag(k, BONE_USED_BY_VERTEX_LOD0) then pcall(corps.SetBoneMatrix, corps, k, n) end
        end
    end
end

-- la couche d'effort (appelée APRÈS la recopie des os de l'anim des mudras)
local function Couche(corps)
    local p = corps.ArkMudrasProxy
    if not p or not p.affiche or not p.map then return end
    local ply = p.ent
    if not IsValid(ply) then return end
    local t, a = TempsLanceur(ply)
    if not t or t < -0.05 or t > T.fin then return end
    local tlib = a and a.lib and (t - a.lib.t)
    if tlib and tlib > F.TempsOndeLanceur(a) - 0.02 then return end    -- 30/11 : projeté par l'onde du cri (anim de chute du serveur)
    local carte = Carte(corps)
    local ya = Angle(0, (p.ent:IsPlayer() and ply:EyeAngles().y or ply:GetAngles().y), 0)
    local fw, rt = ya:Forward(), ya:Right()
    local up = Vector(0, 0, 1)
    local e, pu, pl = Effort(t, a), Poussee(t), Plaquage(t)
    if tlib then pu = 0 end
    -- CLASH : à chaque salve il tire (tension) et pousse dans le sol ; quand le bijū résiste, il est secoué vers l'avant
    local tens, res = 0, 0
    if F.Clash then local _, _, a1, a2 = F.Clash(t, a) tens, res = a1 or 0, a2 or 0 end
    e = max(e, tens)
    pu = max(pu, 0.55 * tens)
    local sec = res * sin(CurTime() * 30) * 0.8
    local now = CurTime()
    -- 30/11 : tenue (0..1) = paumes au sol ; tête RELEVÉE (on voyait une prosternation, front au sol, mains cachées)
    local ten = Lisse(L(0.05, 0.35, t)) * (1 - Lisse(L(T.fin - 0.55, T.fin - 0.25, t)))
    -- tremblement (hautes fréquences, deux sinus incommensurables) et souffle lourd ; 30/11 : 2x plus fort (on ne le voyait pas)
    local tr = e * (2.0 * sin(now * 41.3) + 1.2 * sin(now * 63.7 + 1.1))
    local tr2 = e * (2.0 * sin(now * 37.1 + 2.0) + 1.2 * sin(now * 71.9))
    local so = (0.35 + 0.65 * e) * sin(now * 2 * math.pi / (2.3 - 0.9 * e))
    -- épaules qui forcent : poussées par à-coups (les chaînes tirent)
    local force = e * (0.55 + 0.45 * max(0, sin(now * 5.2)) ^ 2) * 1.7
    -- buste : penché en avant par l'effort et la poussée (rotation autour de l'axe droite du lanceur : + = vers l'avant)
    Tourner(corps, carte, "ValveBiped.Bip01_Spine", rt, -(3.0 * pl + 2.0 * e + 6.0 * pu + 5.0 * res) + 0.6 * tr + 3.0 * sec)
    Tourner(corps, carte, "ValveBiped.Bip01_Spine1", rt, -(1.5 * so + 2.0 * pu))
    Tourner(corps, carte, "ValveBiped.Bip01_Spine2", fw, 0.7 * tr2 + 1.2 * e * sin(now * 3.1))
    -- tête : baissée, serrée, tremble ; elle plonge à la poussée
    Tourner(corps, carte, "ValveBiped.Bip01_Neck1", rt, 24.0 * ten - (2.0 * e + 7.0 * pu) + 0.8 * tr2)   -- + = tête relevée
    Tourner(corps, carte, "ValveBiped.Bip01_Head1", rt, 14.0 * ten)
    Tourner(corps, carte, "ValveBiped.Bip01_Head1", fw, 1.2 * tr)
    -- clavicules : épaules qui montent et tirent vers l'avant (force), écrasées vers le bas à la poussée
    -- (axe avant : + lève l'épaule gauche, - lève la droite)
    Tourner(corps, carte, "ValveBiped.Bip01_L_Clavicle", fw, 6.0 * force - 7.0 * pu + 0.5 * tr)
    Tourner(corps, carte, "ValveBiped.Bip01_R_Clavicle", fw, -6.0 * force + 7.0 * pu - 0.5 * tr2)
    -- bras : verrouillés, ils tremblent ; à la poussée ils appuient (le buste descend sur eux)
    Tourner(corps, carte, "ValveBiped.Bip01_L_UpperArm", rt, 1.2 * tr2 + 4.0 * pu)
    Tourner(corps, carte, "ValveBiped.Bip01_R_UpperArm", rt, 1.2 * tr + 4.0 * pu)
    -- 30/11 (V3) : genou droit à terre : cuisse rabattue vers le sol, tibia couché vers l'arrière (axe droite : - = vers le bas / l'arrière)
    local gk = (F.GENOU or 0) * ten
    if gk > 0.001 then
        Tourner(corps, carte, "ValveBiped.Bip01_R_Thigh", rt, -32 * gk)
        Tourner(corps, carte, "ValveBiped.Bip01_R_Calf", rt, -48 * gk)
    end
    -- position des paumes, lue ICI (dans la passe d'os) : la lire plus tard par GetBonePosition relançait la passe d'os du proxy
    -- des mudras hors de son ordre (erreurs « Bone is unwriteable », banc b22)
    local mains = corps.ArkFJ_Mains or {}
    for j, nom in ipairs({ "ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_R_Hand" }) do
        local i = corps:LookupBone(nom)
        local m = i and corps:GetBoneMatrix(i)
        mains[j] = m and m:GetTranslation() or nil
    end
    corps.ArkFJ_Mains = mains
    corps.ArkFJ_MainsT = CurTime()
end

-- 30/11 : lueur dorée sous les paumes et lignes dorées qui partent de ses mains vers le sceau (le lanceur « tient » le sceau)
local MAT_L, MAT_F = Material("ark_fuinjutsu/lueur"), Material("ark_fuinjutsu/faisceau")
hook.Add("PostDrawTranslucentRenderables", "ArkFuinjutsu_PaumesLanceur", function(depth, sky)
    if depth or sky or ARK_KIRI_RENDU or not F.ACT then return end   -- ARK_KIRI_RENDU : passe du ciel de Kiri (ark_cycle_map.lua)
    local M = ARK_MUDRAS_NV2
    for _, a in pairs(F.ACT) do
        local ply = a.ply
        if IsValid(ply) and a.t0 then
            local t = CurTime() - a.t0
            local k = Lisse(L(-0.02, 0.10, t)) * (1 - Lisse(L(T.fin - 1.6, T.fin - 0.4, t)))
            if a.lib then local th = F.TempsOndeLanceur(a) k = k * (1 - Lisse(L(a.lib.t + th - 0.1, a.lib.t + th + 0.15, t))) end      -- 30/11 : l'onde du cri le projette
            if k > 0.01 then
                local corps = M and M.CorpsVisible and M.CorpsVisible(ply)
                local mains = IsValid(corps) and (CurTime() - (corps.ArkFJ_MainsT or 0) < 0.5) and corps.ArkFJ_Mains or {}
                local tens = 0
                if F.Clash then local _, _, a1 = F.Clash(t, a) tens = a1 or 0 end
                local fl = exp(-max(0, t) * 4)                          -- éclair au plaquage
                local cs = a.sol and a.sol.C
                for jm = 1, 2 do
                    local p = mains[jm]
                    if p then
                        local tr = util.TraceLine({ start = p + Vector(0, 0, 20), endpos = p - Vector(0, 0, 60), mask = MASK_SOLID_BRUSHONLY })
                        local s = tr.Hit and tr.HitPos + Vector(0, 0, 1) or p
                        local pu = (0.65 + 0.35 * sin(t * 7)) * (0.7 + 0.6 * tens) + 1.5 * fl
                        render.SetMaterial(MAT_L)
                        render.DrawSprite(s, 40 * pu * k, 40 * pu * k, Color(255, 200, 90, 200 * k))
                        render.DrawSprite(s, 14 * pu * k, 14 * pu * k, Color(255, 245, 210, 255 * k))
                        render.DrawQuadEasy(s, Vector(0, 0, 1), 70 * pu * k, 70 * pu * k, Color(255, 190, 80, 150 * k), 0)
                        -- 3 lignes dorées qui filent de la paume vers le centre du sceau
                        if cs then
                            local d = cs - s
                            d.z = 0
                            local L0 = math.min(d:Length(), 260)
                            d:Normalize()
                            local cote = Vector(d.y, -d.x, 0)
                            render.SetMaterial(MAT_F)
                            for j = -1, 1 do
                                local dj = (d + cote * (0.35 * j)):GetNormalized()
                                render.StartBeam(8)
                                for q = 0, 7 do
                                    local u = q / 7
                                    local g = k * max(0, sin(u * 9 - t * 12 + j)) ^ 2 * (1 - u) * (0.6 + 0.6 * tens)
                                    render.AddBeam(s + dj * (L0 * u) + Vector(0, 0, 1.5), 5, u, Color(255 * g, 205 * g, 100 * g, 255))
                                end
                                render.EndBeam()
                            end
                        end
                    end
                end
            end
        end
    end
end)

-- V4 : l'HÔTE résiste pendant que le ruban entre (cambré, tête renversée, tremblement), par-dessus l'anim « Restrict »
local OS_VENTRE = { s0 = "ValveBiped.Bip01_Spine", s1 = "ValveBiped.Bip01_Spine1", pe = "ValveBiped.Bip01_Pelvis",
                    lt = "ValveBiped.Bip01_L_Thigh", rt = "ValveBiped.Bip01_R_Thigh" }
local function ReleverVentre(corps)
    local V = corps.ArkFJ_Ventre or {}
    for k, nom in pairs(OS_VENTRE) do
        local i = corps:LookupBone(nom)
        local m = i and corps:GetBoneMatrix(i)
        V[k] = m and m:GetTranslation() or nil
    end
    corps.ArkFJ_Ventre, corps.ArkFJ_VentreT = V, CurTime()
end
local function CoucheHote(corps)
    local p = corps.ArkMudrasProxy
    if not p or not p.affiche or not p.map then return end
    local h = p.ent
    if not IsValid(h) then return end
    local t, ah
    for _, a in pairs(F.ACT or {}) do if a.hote == h and a.t0 then t = CurTime() - a.t0 ah = a end end
    if not t or (ah and ah.lib) then return end
    local k = Lisse(L(T.aspire - 0.15, T.aspire + 0.25, t)) * (1 - Lisse(L(T.entree - 0.10, T.entree + 0.05, t)))
    if k < 0.001 then return end
    local carte = Carte(corps)
    local ya = Angle(0, h:IsPlayer() and h:EyeAngles().y or h:GetAngles().y, 0)
    local fw, rt = ya:Forward(), ya:Right()
    local now = CurTime()
    local _, ar = 0, 0
    if F.Clash then _, ar = F.Clash(t, ah) end
    local e = k * (0.6 + 0.4 * ar)                                    -- plus fort à mesure que le ruban entre
    local tr = e * (2.2 * sin(now * 43.1) + 1.4 * sin(now * 61.7 + 1))
    local tr2 = e * (2.2 * sin(now * 39.3 + 2) + 1.4 * sin(now * 67.9))
    Tourner(corps, carte, "ValveBiped.Bip01_Spine", rt, 10 * e + 0.6 * tr)        -- + = cambré vers l'arrière
    Tourner(corps, carte, "ValveBiped.Bip01_Spine2", rt, 8 * e + 0.5 * tr2)
    Tourner(corps, carte, "ValveBiped.Bip01_Neck1", rt, 18 * e + tr2)              -- tête renversée
    Tourner(corps, carte, "ValveBiped.Bip01_Head1", fw, 1.5 * tr)
    Tourner(corps, carte, "ValveBiped.Bip01_L_UpperArm", rt, 1.5 * tr2)
    Tourner(corps, carte, "ValveBiped.Bip01_R_UpperArm", rt, 1.5 * tr)
end
local CoucheHote0 = CoucheHote
CoucheHote = function(corps) CoucheHote0(corps) ReleverVentre(corps) end      -- V5 : os du ventre relevés APRÈS la couche

-- greffe la couche sur le corps du proxy des mudras (une fois par corps)
hook.Add("Think", "ArkFuinjutsu_AnimLanceur", function()
    local M = ARK_MUDRAS_NV2
    if not (M and M.CorpsVisible) or not F.ACT then return end
    for _, a in pairs(F.ACT) do
        local h = a.hote
        if IsValid(h) then
            local ch = M.CorpsVisible(h)
            if IsValid(ch) and not ch.ArkFJ_CoucheHote then
                ch.ArkFJ_CoucheHote = true
                ch:AddCallback("BuildBonePositions", function(c)
                    local ok, err = pcall(CoucheHote, c)
                    if not ok and not F.ErrHote then F.ErrHote = true print("[fuinjutsu] anim hote : " .. tostring(err)) end
                end)
            end
        end
        local ply = a.ply
        if IsValid(ply) then
            local corps = M.CorpsVisible(ply)
            if IsValid(corps) and not corps.ArkFJ_Couche then
                corps.ArkFJ_Couche = true
                corps:AddCallback("BuildBonePositions", function(c)
                    local ok, err = pcall(Couche, c)
                    if not ok and not F.ErrAnim then F.ErrAnim = true print("[fuinjutsu] anim lanceur : " .. tostring(err)) end
                end)
                if not F.AnimVue then F.AnimVue = true print("[fuinjutsu] anim lanceur : couche d'effort greffée") end
            end
        end
    end
end)

