-- oink.industries
-- lua source: addons/ark_fuinjutsu/lua/ark_fuinjutsu/cl_fuinjutsu_2.lua
-- Fuinjutsu (client), 2e partie : suite de cl_fuinjutsu.lua, chargée juste après lui (sh_ark_fuinjutsu.lua).
-- 08/12 : fichier coupé en deux, parce qu'un fichier Lua client ne doit pas dépasser 64 Ko compressés (sinon il n'arrive pas aux
-- joueurs). Le code est inchangé ; les locales de la 1re partie utilisées ici sont reprises de ARK_FUINJUTSU._cl2 (jamais
-- réaffectées après le chargement : mêmes objets, mêmes valeurs).
local FJ_CL2_ = ARK_FUINJUTSU._cl2
local Ancre, Chemin, Clamp, Col, Correspond, DessinerSceauSol, F, FaireMesh, Hash, HitboxMonde, L, Lisse = FJ_CL2_.Ancre, FJ_CL2_.Chemin, FJ_CL2_.Clamp, FJ_CL2_.Col, FJ_CL2_.Correspond, FJ_CL2_.DessinerSceauSol, FJ_CL2_.F, FJ_CL2_.FaireMesh, FJ_CL2_.Hash, FJ_CL2_.HitboxMonde, FJ_CL2_.L, FJ_CL2_.Lisse
local MAT, MAT_M, MOTIFS, Maillons, OsMotif, P_ECLAT, P_ETINCELLE, P_FUMEE, Preparer, Rot, Sol, Sort = FJ_CL2_.MAT, FJ_CL2_.MAT_M, FJ_CL2_.MOTIFS, FJ_CL2_.Maillons, FJ_CL2_.OsMotif, FJ_CL2_.P_ECLAT, FJ_CL2_.P_ETINCELLE, FJ_CL2_.P_FUMEE, FJ_CL2_.Preparer, FJ_CL2_.Rot, FJ_CL2_.Sol, FJ_CL2_.Sort
local T, Tri, Z, abs, cos, exp, floor, max, min, pi, sin, sqrt = FJ_CL2_.T, FJ_CL2_.Tri, FJ_CL2_.Z, FJ_CL2_.abs, FJ_CL2_.cos, FJ_CL2_.exp, FJ_CL2_.floor, FJ_CL2_.max, FJ_CL2_.min, FJ_CL2_.pi, FJ_CL2_.sin, FJ_CL2_.sqrt

-- ------------------------------------------------------------------ ÂME V2 (29/11, réf. 6 de Toshi : courants de chakra aspirés par
-- la statue Gedō) : un gros RUBAN de chakra sort de la gueule, serpente et boucle, sa TÊTE (forme vague du bijū) cherche l'hôte et entre
-- dans son ventre ; le ruban est aspiré derrière elle. Tube 3D continu (pas de sprites) : peau bleu ciel translucide à lignes de flux qui
-- défilent, bord plus foncé (fresnel), coque de halo ; 2 courants fins enroulés autour ; petits yeux en amande, antennes génériques.
MAT.ame_courant = Material("ark_fuinjutsu/ame_courant")
MAT.ame_halo = Material("ark_fuinjutsu/ame_halo")
MAT.ame_oeil = Material("ark_fuinjutsu/ame_oeil")
local function CatRom(p0, p1, p2, p3, u)
    local u2, u3 = u * u, u * u * u
    return (p1 * 2 + (p2 - p0) * u + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * u2 + (p1 * 3 - p0 - p2 * 3 + p3) * u3) * 0.5
end
local function Courbe(Q, tau)
    local n = #Q - 1
    local x = Clamp(tau, 0, 1) * n
    local i = math.min(math.floor(x), n - 1)
    local u = x - i
    return CatRom(Q[math.max(1, i)], Q[i + 1], Q[i + 2], Q[math.min(#Q, i + 3)], u)
end
-- chemin du ruban (figé à sa sortie) : de la gueule, il monte, boucle, repasse, ondule, puis vient se poster devant le ventre de l'hôte
local function CheminRuban(a)
    if a.Qr then return a.Qr end
    local G = a.G
    local g0, ve, vn = a.gueule, a.ventre, a.ventre_n
    if not (g0 and ve and vn) then return end
    local dh = ve - g0
    dh.z = 0
    local D = dh:Length()
    if D < 1 then return end
    dh = dh / D
    local cote = dh:Cross(Z)
    local Hh = min(G.H, D * 0.9)
    local dg = a.dirGueule or Z
    local dgh = Vector(dg.x, dg.y, math.max(dg.z, -0.05))
    if dgh:Length() < 0.1 then dgh = dh * 1 end
    dgh:Normalize()
    local Ht_ = G.H * 0.28                                     -- hauteur de tête (ordre de grandeur)
    local R0 = Clamp(G.H * 0.075, 22, 75)
    a.R0 = R0
    a.Qr = {
        g0,
        g0 + dgh * (Ht_ * 1.3) + Z * (Ht_ * 0.05),                  -- sort droit DEVANT, hors de la grille / de la gueule
        g0 + dgh * (Ht_ * 2.3) + Z * (Hh * 0.30) + cote * (Hh * 0.10),
        -- b9 : UNE grande courbe en S lisible : montée, grande arche ample d'un côté puis de l'autre, descente vers l'hôte (sans se recroiser)
        g0 + dh * (D * 0.22) + Z * (Hh * 0.85) + cote * (Hh * 0.40),
        g0 + dh * (D * 0.42) + Z * (Hh * 1.00) + cote * (Hh * 0.10),
        g0 + dh * (D * 0.60) + Z * (Hh * 0.78) - cote * (Hh * 0.30),
        ve - dh * (D * 0.22) + Z * (Hh * 0.34) - cote * (Hh * 0.14),
        ve + vn * (R0 * 2.8) + Z * (R0 * 1.3),
        ve,
    }
    return a.Qr
end
-- avancée de la tête (tau) et de la queue le long du chemin
local function TauRuban(a, t)
    local Q = a.Qr
    local nq = #Q - 1
    local tPose = (nq - 1) / nq                                -- tête postée devant le ventre
    local th
    if t < T.ame_vol + 0.45 then
        th = tPose * (0.45 * Sort(L(T.ame, T.ame + 0.4, t)) + 0.55 * Sort(L(T.ame + 0.3, T.ame_vol + 0.45, t)))     -- geyser
    elseif t < T.entree - 0.45 then
        th = tPose
    else
        th = tPose + (1 - tPose) * Lisse(L(T.entree - 0.45, T.entree, t))
    end
    local tq = th * Lisse(L(T.entree - 0.1, T.entree + 1.0, t)) ^ 1.3
    return tq, th
end
local VP = Vector()
-- un tube le long de points P[k] (rayons Rk[k]) avec repères transportés ; peau texturée qui défile, bord foncé, halo
local function Tube(P, Rk, n, M, uDef, col, alpha, halo, NN, BB, Tt)
    local vue = EyePos()
    local cum = { 0 }
    for k = 2, n do cum[k] = cum[k - 1] + (P[k] - P[k - 1]):Length() end
    -- repères (transport parallèle)
    for k = 1, n do
        local tg = P[math.min(n, k + 1)] - P[math.max(1, k - 1)]
        if tg:Length() < 1e-3 then tg = Vector(1, 0, 0) end
        tg:Normalize()
        Tt[k] = tg
        if k == 1 then
            local nr = tg:Cross(Z)
            if nr:Length() < 0.05 then nr = tg:Cross(Vector(1, 0, 0)) end
            nr:Normalize()
            NN[k] = nr
        else
            local nr = NN[k - 1] - tg * NN[k - 1]:Dot(tg)
            if nr:Length() < 1e-3 then nr = tg:Cross(Z) end
            nr:Normalize()
            NN[k] = nr
        end
        BB[k] = tg:Cross(NN[k])
    end
    local function Peau(mat, ech, mode)
        render.SetMaterial(mat)
        mesh.Begin(MATERIAL_QUADS, (n - 1) * M)
        for k = 1, n - 1 do
            for j = 0, M - 1 do
                for _, q in ipairs({ { k, j }, { k + 1, j }, { k + 1, j + 1 }, { k, j + 1 } }) do
                    local kk, jj = q[1], q[2]
                    local th = jj / M * 2 * pi
                    local nrm = NN[kk] * cos(th) + BB[kk] * sin(th)
                    local p = P[kk] + nrm * (Rk[kk] * ech)
                    local v = vue - p
                    v:Normalize()
                    local fr = 1 - abs(nrm:Dot(v))
                    if mode == 1 then
                        local c = Clamp(0.84 - 0.34 * fr ^ 1.8 + 0.16 * max(0, nrm.z), 0.4, 1)   -- a7 : bord plus foncé, reflet clair au-dessus
                        mesh.Position(p)
                        mesh.TexCoord(0, cum[kk] / uDef - CurTime() * 0.55, jj / M)
                        mesh.Color(col.r * c, col.g * c, col.b * c, 255 * alpha * (0.86 + 0.14 * fr ^ 1.3))      -- a6 : plus plein (réf. 6), moins de verre
                    else
                        mesh.Position(p)
                        mesh.TexCoord(0, 0.5, 0.5)
                        local g = halo * fr ^ 2.2
                        mesh.Color(110 * g, 175 * g, 255 * g, 255)
                    end
                    mesh.AdvanceVertex()
                end
            end
        end
        mesh.End()
    end
    Peau(MAT.ame_courant, 1, 1)
    if halo > 0 then Peau(MAT.ame_halo, 1.22, 2) end
end
local P1, R1, N1, B1, T1 = {}, {}, {}, {}, {}
local P2, R2, N2, B2, T2 = {}, {}, {}, {}, {}
-- ÂME V2 : énergie du flot (1 au jaillissement, 0,35 quand la tête cherche l'hôte) et défilement intégré des lignes de flux
local function Energie(t)
    return 0.60 + 0.40 * (1 - Lisse(L(T.ame + 0.25, T.ame_vol + 0.2, t)))          -- V3 : « pas assez d'énergie » : plancher 0,60 (avant 0,35)
end
local function PhaseFlux(t)
    local d = T.ame_vol - T.ame
    local x = Clamp((t - T.ame) / d, 0, 1)
    return 0.55 * t + 2.4 * d * (x - x * x / 2)
end
MAT.blanc_plat = CreateMaterial("arkfj_blanc_plat", "UnlitGeneric", { ["$basetexture"] = "ark_fuinjutsu/blanc", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$model"] = "1" })
MAT.ame_courant_mdl = CreateMaterial("arkfj_ame_courant_mdl", "UnlitGeneric", { ["$basetexture"] = "ark_fuinjutsu/ame_courant", ["$model"] = "1", ["$translucent"] = "1" })
MAT.blanc_maillage = CreateMaterial("arkfj_blanc_maillage", "UnlitGeneric", { ["$basetexture"] = "ark_fuinjutsu/blanc", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1" })   -- b5 : la lueur des tubes (un matériau $model ne dessine pas les maillages)
-- tube rapide (mode lueur = blanc plat dans la cible de lueur)
local TUBE_P, TUBE_C, TUBE_A = {}, {}, {}                  -- points d'anneau de TubeV2 (reutilises d'un appel a l'autre)
local TUBE_DK, TUBE_DJ = { 0, 1, 1, 0 }, { 0, 0, 1, 1 }     -- coins d'un quad : (k, j) (k+1, j) (k+1, j+1) (k, j+1)
local function TubeV2(P, Rk, n, M, uDef, alpha, ph, lueur, NN, BB, Tt)
    local vue = EyePos()
    local cum = { 0 }
    do
        local q, VM = F._opt.q1, F._opt.VM
        for k = 2, n do VM.Set(q, P[k]) VM.Sub(q, P[k - 1]) cum[k] = cum[k - 1] + VM.Length(q) end      -- (P[k] - P[k - 1]):Length()
    end
    for k = 1, n do
        local tg = P[math.min(n, k + 1)] - P[math.max(1, k - 1)]
        if tg:Length() < 1e-3 then tg = Vector(1, 0, 0) end
        tg:Normalize()
        Tt[k] = tg
        local nr
        if k == 1 then nr = tg:Cross(Z) if nr:Length() < 0.05 then nr = tg:Cross(Vector(1, 0, 0)) end
        else nr = NN[k - 1] - tg * NN[k - 1]:Dot(tg) if nr:Length() < 1e-3 then nr = tg:Cross(Z) end end
        nr:Normalize()
        NN[k] = nr
        BB[k] = tg:Cross(nr)
    end
    render.SetMaterial(lueur and MAT.blanc_maillage or MAT.ame_courant)
    -- 06/12 (optimisation) : chaque point d'anneau (kk, jj) est calcule UNE fois (avant : 4 fois, un par quad qui le partage,
    -- et 5 tables neuves par quad). Memes operations Vector dans le meme ordre : memes sommets au bit pres.
    -- 08/12 (optimisation) : normale, point et regard calculés EN PLACE (le point d'anneau est un vecteur gardé : mesh.Position le
    -- copie plus bas, dans cet appel) : mêmes opérations dans le même ordre, plus aucun Vector créé par point d'anneau
    local O = F._opt
    local VM = O.VM
    local vSet, vMul, vAdd, vSub, vNorm, vDot = VM.Set, VM.Mul, VM.Add, VM.Sub, VM.Normalize, VM.Dot
    local nrm, q, v = O.q1, O.q2, O.q3
    local M1 = M + 1
    for kk = 1, n do
        local base = (kk - 1) * M1 + 1
        local Nk, Bk, Pk, Rkk = NN[kk], BB[kk], P[kk], Rk[kk]
        for jj = 0, M do
            local th = jj / M * 2 * pi
            vSet(nrm, Nk) vMul(nrm, cos(th)) vSet(q, Bk) vMul(q, sin(th)) vAdd(nrm, q)     -- NN[kk] * cos(th) + BB[kk] * sin(th)
            local p = TUBE_P[base + jj]
            if not p then p = Vector() TUBE_P[base + jj] = p end
            vSet(p, nrm) vMul(p, Rkk) vAdd(p, Pk)                                          -- P[kk] + nrm * Rk[kk]
            if not lueur then
                vSet(v, vue) vSub(v, p) vNorm(v)                                           -- (vue - p), normalisé
                local fr = 1 - abs(vDot(nrm, v))
                local c = Clamp(0.96 - 0.28 * fr ^ 1.8 + 0.18 * max(0, nrm.z), 0.55, 1)      -- V3 : plus lumineux
                TUBE_C[base + jj] = 255 * c
                TUBE_A[base + jj] = 255 * alpha * (0.86 + 0.14 * fr ^ 1.3)
            end
        end
    end
    mesh.Begin(MATERIAL_QUADS, (n - 1) * M)
    for k = 1, n - 1 do
        for j = 0, M - 1 do
            for q = 1, 4 do
                local kk, jj = k + TUBE_DK[q], j + TUBE_DJ[q]
                local id = (kk - 1) * M1 + 1 + jj
                mesh.Position(TUBE_P[id])
                if lueur then
                    mesh.TexCoord(0, 0.5, 0.5)
                    mesh.Color(255, 255, 255, 255)
                else
                    local c = TUBE_C[id]
                    mesh.TexCoord(0, cum[kk] / uDef - ph, jj / M)
                    mesh.Color(c, c, c, TUBE_A[id])
                end
                mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
end
-- TÊTE : le vrai modèle du bijū, réduit, coupé au cou
local function AmeTete(a)
    if IsValid(a.tete) then return a.tete end
    local m = ClientsideModel(a.biju:GetModel(), RENDERGROUP_TRANSLUCENT)
    if not IsValid(m) then return end
    m:SetNoDraw(true)
    local sq = m:LookupSequence("idle")
    m:ResetSequence((sq and sq >= 0) and sq or 0)
    -- b5 : ne garder que la tête : les branches qui ne sont ni ancêtres ni descendantes de la tête (queues, pattes, bras, os d'effet)
    -- sont réduites à 0 ; le reste du corps (sous le cou) est coupé par le plan de coupe
    local ih = OsMotif(a.G.N, MOTIFS.tete)
    if ih then
        local anc = {}
        local k = ih
        while k and k >= 0 do anc[k] = true k = m:GetBoneParent(k) end
        local function SousTete(i)
            local j = i
            while j and j >= 0 do
                if j == ih then return true end
                j = m:GetBoneParent(j)
            end
        end
        for i = 0, (m:GetBoneCount() or 0) - 1 do
            -- b7 : LISTE BLANCHE : seuls la tête et ses descendants (sauf « tail ») gardent leur échelle ; tout le reste à 0, ancêtres
            -- compris (l'échelle d'un os ne se transmet pas à ses enfants : la tête reste en place, le corps disparaît)
            -- b8 : AUCUNE échelle à 0 (les sommets partagés se déchirent en éclats) : la tête est isolée par 2 plans de coupe
            m:ManipulateBoneScale(i, Vector(1, 1, 1))
        end
        -- b10 : les queues (leurs bouts dépassaient près de la tête) sont envoyées loin en bas-arrière : le plan du cou les coupe
        for _, q in ipairs(a.G.queues or {}) do
            -- b12 : retiré (b11 : les queues partaient vers le haut, à côté de la tête) ; on garde la coupe à 2 plans de b9
        end
        -- V3 (29/11 soir) : plus d'éclats qui flottent autour de la tête (bouts de queues / nageoires qui passaient les 2 plans de coupe).
        -- Os GARDÉS = la tête, ses descendants, mâchoires et yeux (et leurs descendants), sauf « tail » ; TOUS les autres os sont
        -- ramenés (échelle quasi nulle) sur un « puits » DERRIÈRE le plan du cou : leurs sommets y disparaissent, coupés.
        local garde = {}
        local N = a.G.N
        local function Branche(i)
            local j = i
            while j and j >= 0 do
                if garde[j] then return true end
                j = m:GetBoneParent(j)
            end
        end
        garde[ih] = true
        for i = 0, (m:GetBoneCount() or 0) - 1 do
            local nom = N[i] or ""
            if Correspond(nom, MOTIFS.machoire_bas) or Correspond(nom, MOTIFS.machoire_haut) or string.find(nom, "eye", 1, true) then garde[i] = true end
        end
        local function Garde(nb)
            local G2, ng = {}, 0
            for i = 0, nb - 1 do
                local nom = N[i] or ""
                G2[i] = Branche(i) and not string.find(nom, "tail", 1, true) or false
                if G2[i] then ng = ng + 1 end
            end
            return ng > 0 and G2 or false
        end
        local MP = Matrix()
        m:AddCallback("BuildBonePositions", function(e, nb)
            local puits = e.ArkFJ_Puits
            if not puits or nb <= 0 then return end
            if e.ArkFJ_Garde == nil then
                e.ArkFJ_Garde = Garde(nb)
                if not F.GardeVue then F.GardeVue = true print("[fuinjutsu] tete de l'ame : " .. (e.ArkFJ_Garde and table.Count(e.ArkFJ_Garde) or 0) .. " os, garde actif") end
            end
            if not e.ArkFJ_Garde then return end
            MP:Identity()
            MP:SetTranslation(puits)
            MP:Scale(Vector(0.001, 0.001, 0.001))
            -- seuls les os qui portent des sommets (les autres sont « unwriteable » : erreur Lua, même sous pcall)
            e.ArkFJ_Ecrit = e.ArkFJ_Ecrit or {}
            for i = 0, nb - 1 do
                if not e.ArkFJ_Garde[i] and e.ArkFJ_Ecrit[i] ~= false then
                    if e.ArkFJ_Ecrit[i] == nil then e.ArkFJ_Ecrit[i] = e:BoneHasFlag(i, BONE_USED_BY_VERTEX_LOD0) and true or false end
                    if e.ArkFJ_Ecrit[i] and not pcall(e.SetBoneMatrix, e, i, MP) then e.ArkFJ_Ecrit[i] = false end
                end
            end
        end)
    end
    a.tete = m
    return m
end
local PA, RA, NA, BA, TA = {}, {}, {}, {}, {}
-- tête en chakra : la copie (tête seule), son cou posé en « cible », regard « fw », échelle « ech » (relative au bijū)
function F.TeteChakra(a, cible, fw, ech, t, lueur)
    local G = a.G
    local tm = AmeTete(a)
    if not (IsValid(tm) and G.cou_loc and G.tete_loc) then return end
    tm:SetModelScale(G.gs * ech, 0)
    local fh = Vector(fw.x, fw.y, 0)
    if fh:Length() < 0.05 then fh = Vector(G.avant.x, G.avant.y, 0) end
    fh:Normalize()
    local pit = -math.deg(math.asin(Clamp(fw.z, -0.7, 0.7))) * 0.6
    local Aa = Angle(pit, fh:Angle().y - (G.lacet_local or 0), 6 * sin(t * 2.1))
    tm:SetAngles(Aa)
    tm:SetCycle((t * 0.4) % 1)
    local sc = G.gs * ech
    local function Mo(v) return LocalToWorld(v * sc, angle_zero, vector_origin, Aa) end
    local cl = G.cou_loc - (G.tete_loc - G.cou_loc) * 0.15
    local O = cible - Mo(cl)
    tm:SetPos(O)
    a.teteCentre = O + Mo(G.tete_loc)
    local axe = Mo(G.tete_loc - G.cou_loc)
    axe:Normalize()
    local rT = G.rTete * sc
    tm.ArkFJ_Puits = cible - axe * (rT * 1.2 + 4)                                    -- V3 : os hors tête ramenés ici (coupés)
    tm:InvalidateBoneCache()
    local oldEC = render.EnableClipping(true)
    render.PushCustomClipPlane(axe, axe:Dot(cible))                                   -- au cou : garde la tête
    render.PushCustomClipPlane(fh, fh:Dot(a.teteCentre - fh * (rT * 1.15)))            -- derrière la tête : enlève les queues
    render.SuppressEngineLighting(true)
    if lueur then
        render.MaterialOverride(MAT.blanc_plat)
        tm:DrawModel()
        render.MaterialOverride(nil)
    else
        -- la vraie tête teintée bleu (trait noir : yeux, grille), puis la peau du ruban (bleu ciel, lignes de flux) par-dessus à 60 %
        render.SetColorModulation(0.40, 0.66, 1.0)
        render.SetBlend(1)
        tm:DrawModel()
        render.MaterialOverride(MAT.ame_courant_mdl)
        render.SetColorModulation(1, 1, 1)
        render.SetBlend(0.40)                                             -- b10 : voile 40 % : le trait noir (yeux, grille) se lit mieux
        tm:DrawModel()
        render.SetBlend(1)
        render.MaterialOverride(nil)
        render.SetColorModulation(1, 1, 1)
    end
    render.SuppressEngineLighting(false)
    render.PopCustomClipPlane()
    render.PopCustomClipPlane()
    render.EnableClipping(oldEC)
end
local PB, RB, NB, BBb, TB = {}, {}, {}, {}, {}
-- ÂME V4 (29/11 soir, Toshi) : TOUT DROIT de la bouche (A) au ventre de l'hôte (B) : ruban droit et tendu (seule une vibration fine
-- quand il est tiré à bloc ou quand le bijū résiste), ni boucle, ni montée-descente, ni détour. Pendant le clash le bout avance
-- par salves (F.Clash) puis recule ; à la fin il touche le ventre, il y est ASPIRÉ petit à petit : l'arrière du ruban quitte la
-- gueule, la TÊTE (vrai modèle réduit, tournée vers la gueule qu'elle quitte) le suit sur la droite et entre en dernier.
function F.DessinerCourant4(a, t, lueur)
    local A, B = a.gueule, a.ventre
    if not (A and B and a.G) then return end
    a.A4 = a.A4 or A                                     -- la bouche bouge peu (couché) : point A lissé
    a.A4 = a.A4 + (A - a.A4) * 0.25
    A = a.A4
    local D = B - A
    local Ld = D:Length()
    if Ld < 1 then return end
    local dir = D / Ld
    local av, ar, tens, res = F.Clash(t, a)
    if av - ar < 0.003 then return end
    local G = a.G
    local R0 = Clamp(G.H * 0.06, 18, 60)
    a.R0 = R0
    local n = 72
    local en = Energie(t)
    local ph = PhaseFlux(t) + (t >= T.aspire and (t - T.aspire) * 2.5 or 0)
    local cote = dir:Cross(Z)
    if cote:Length() < 0.05 then cote = Vector(1, 0, 0) end
    cote:Normalize()
    local up = cote:Cross(dir)
    local vibA = R0 * (0.10 * tens + 0.30 * res)
    for k = 1, n do
        local u = (k - 1) / (n - 1)
        local f = ar + (av - ar) * u
        local p = A + D * f
        local env = sin(pi * u)
        if vibA > 0.01 then p = p + (cote * sin(u * 19 - t * 43) + up * sin(u * 13 - t * 37) * 0.6) * (vibA * env) end
        P1[k] = p
    end
    local cum = { 0 }
    for k = 2, n do cum[k] = cum[k - 1] + (P1[k] - P1[k - 1]):Length() end
    local Lr = cum[n]
    for k = 1, n do
        local r = 1.0 + 0.10 * sin(cum[k] / R0 * 0.55 + 1.3 - t * 2) + 0.20 * en * max(0, sin(cum[k] / R0 * 0.7 - t * 11)) ^ 2
        local dA = (P1[k] - A):Length()
        r = r * Clamp(0.55 + dA / (R0 * 3), 0.55, 1)                 -- sort de la gueule un peu plus fin
        local dB = (P1[k] - B):Length()
        if dB < R0 * 5 then r = r * Clamp(dB / (R0 * 5), 0.06, 1) ^ 0.8 end   -- aspiré : il s'affine en entrant dans le ventre
        local x = (Lr - cum[k]) / R0                                   -- bout avant arrondi tant qu'il n'a pas touché le ventre
        if av < 0.999 and x < 3.5 then r = r * (0.12 + 0.88 * Clamp(x / 3.5, 0, 1) ^ 0.7) end      -- 30/11 : bout effilé (plus de calotte)
        if ar > 0.001 and cum[k] < R0 * 1.2 then r = r * (0.55 + 0.45 * Clamp(cum[k] / (R0 * 1.2), 0, 1)) end   -- cou de la tête
        R1[k] = R0 * r
    end
    TubeV2(P1, R1, n, 24, R0 * 7, 1, ph, lueur, N1, B1, T1)
    if not lueur then
        F.EnergieRuban(a, t, n, max(en, 0.55 + 0.45 * max(tens, res)))
        MAT.ame_halo_doux = MAT.ame_halo_doux or Material("ark_fuinjutsu/ame_halo_doux")
        render.SetMaterial(MAT.ame_halo_doux)
        render.StartBeam(n)
        for k = 1, n do render.AddBeam(P1[k], R1[k] * (3.0 + 0.6 * en), k / n, Color(70, 150, 255, 255 * (0.26 + 0.16 * en))) end
        render.EndBeam()
    end
    -- 30/11 : gerbe d'étincelles au BOUT du ruban pendant qu'il est tiré (salves)
    if not lueur and av < 0.999 and tens > 0.05 then
        render.SetMaterial(MAT.lueur)
        local bout = P1[n]
        for i = 1, 16 do
            local ag = (t * 3 + Hash(i * 3.3)) % 1
            local dv = (dir * (0.6 + Hash(i * 1.9)) + cote * (Hash(i * 2.7) - 0.5) * 1.6 + up * (Hash(i * 5.1) - 0.3) * 1.4)
            local p = bout + dv * (R0 * 2.4 * ag)
            local sz = R0 * (0.35 + 0.3 * Hash(i)) * (1 - ag)
            render.DrawSprite(p, sz * 2, sz * 2, Color(70, 150, 255, 220 * tens * (1 - ag)))
            render.DrawSprite(p, sz, sz, Color(200, 235, 255, 255 * tens * (1 - ag)))
        end
        render.DrawSprite(bout, R0 * 3.2, R0 * 3.2, Color(60, 140, 255, 160 * tens))
    end
    -- gerbes à la bouche au début de chaque salve (le chakra est arraché)
    local dg0 = a.dirGueule or dir
    for _, s in ipairs(F.SALVES or {}) do
        if t >= s.deb and t < s.deb + 0.5 then
            local s1 = dg0:Cross(Z)
            if s1:Length() < 0.05 then s1 = Vector(1, 0, 0) end
            s1:Normalize()
            local s2 = dg0:Cross(s1)
            for i = 1, 10 do
                local age = t - s.deb - (i - 1) * 0.03
                if age >= 0 and age < 0.4 then
                    local an = Hash(i * 2.3 + s.deb) * 2 * pi
                    local ou = 0.35 + 0.5 * Hash(i * 4.1 + s.deb)
                    local dj = (dir + dg0) * 0.5 * (1 - ou * 0.5) + (s1 * cos(an) + s2 * sin(an)) * ou
                    dj:Normalize()
                    local lg = R0 * (1.3 + 1.4 * Hash(i * 6.7)) * Sort(age / 0.4)
                    for j = 1, 8 do
                        local v = (j - 1) / 7
                        PB[j] = A + dj * (lg * v)
                        RB[j] = R0 * (0.55 - 0.35 * v) * (1 - (age / 0.4) ^ 2) + 0.5
                    end
                    TubeV2(PB, RB, 8, 10, R0 * 3, 1, ph, lueur, NB, BBb, TB)
                end
            end
        end
    end
    -- la TÊTE : quand l'arrière quitte la gueule, tournée vers la gueule (traînée à reculons vers le ventre), elle rétrécit en entrant
    a.ameCentre = P1[math.floor(n * 0.5)]
    if ar > 0.0005 then
        local Hp = P1[1]
        local dB = (Hp - B):Length()
        local ech = 0.55 * Clamp(dB / (R0 * 6), 0.12, 1)
        F.TeteChakra(a, Hp, -dir, ech, t, lueur)
        a.ameCentre = Hp
    else
        a.teteCentre = nil
    end
    a.ameVue = FrameNumber()
end
-- V3 (29/11 soir, Toshi : « pas assez d'énergie ») : le ruban est un TORRENT : cœur lumineux qui pulse dedans, filets de lumière qui
-- filent de la bouche vers la tête le long de la peau, étincelles qui l'accompagnent. Additif, bleu ciel (jamais de blanc cramé).
local CUMR, VQ2 = {}, {}
function F.EnergieRuban(a, t, n, en)
    local R0 = a.R0
    CUMR[1] = 0
    for k = 2, n do CUMR[k] = CUMR[k - 1] + (P1[k] - P1[k - 1]):Length() end
    local kk = 0.45 + 0.55 * en
    render.SetMaterial(MAT.faisceau)
    -- cœur : 2 filets larges et doux à l'intérieur, pulsations qui courent vers la tête
    for j = 1, 2 do
        render.StartBeam(n)
        for k = 1, n do
            local an = j * pi + CUMR[k] / R0 * 0.35 - t * 2.0
            local p = P1[k] + (N1[k] * cos(an) + B1[k] * sin(an)) * (R1[k] * 0.30)
            local pu = 0.55 + 0.45 * max(0, sin(CUMR[k] / R0 * 0.55 - t * 9 + j * 2.1)) ^ 2
            local bout = min(1, (k - 1) / 6) * min(1, (n - k) / 8)
            local g = kk * pu * bout
            render.AddBeam(p, R1[k] * 0.85, CUMR[k] / (R0 * 6) - t * 1.4, Color(70 * g, 150 * g, 255 * g, 255))
        end
        render.EndBeam()
    end
    -- filets de surface : 6 lignes qui vrillent doucement, en tirets qui filent vite vers la tête
    for j = 1, 6 do
        render.StartBeam(n)
        for k = 1, n do
            local an = j / 6 * 2 * pi + CUMR[k] / R0 * 0.22 + 0.4 * sin(t * 1.7 + j)
            local p = P1[k] + (N1[k] * cos(an) + B1[k] * sin(an)) * (R1[k] * 1.02)
            local d = max(0, sin(CUMR[k] / R0 * 0.75 - t * (15 + 3 * j % 4) + j * 1.9)) ^ 2
            local bout = min(1, (k - 1) / 4) * min(1, (n - k) / 6)
            local g = kk * d * bout
            render.AddBeam(p, R0 * 0.34, 0.5, Color(120 * g, 205 * g, 255 * g, 255))     -- V3b : filets 2x plus larges, tirets plus longs
        end
        render.EndBeam()
    end
    -- V3b : VAGUES d'énergie : anneaux lumineux larges qui remontent le flot de la bouche vers la tête (2 à 3 visibles à la fois)
    for k = 1, n do
        local v = max(0, sin(CUMR[k] / R0 * 0.32 - t * 7.5)) ^ 8
        VQ2[k] = v
    end
    render.StartBeam(n)
    for k = 1, n do
        local bout = min(1, (k - 1) / 5) * min(1, (n - k) / 8)
        local g = kk * VQ2[k] * bout * 0.85
        render.AddBeam(P1[k], R1[k] * 2.3, 0.5, Color(80 * g, 170 * g, 255 * g, 255))
    end
    render.EndBeam()
    -- étincelles qui filent avec le flot (autour, un peu dehors)
    render.SetMaterial(MAT.lueur)
    for i = 1, 46 do
        local u = (Hash(i * 1.37) + t * (0.30 + 0.35 * Hash(i * 2.9))) % 1
        local k = floor(u * (n - 1)) + 1
        local an = Hash(i * 4.4) * 2 * pi + t * (Hash(i * 6.1) - 0.5) * 3
        local r = R1[k] * (1.05 + 0.9 * Hash(i * 8.3))
        local p = P1[k] + (N1[k] * cos(an) + B1[k] * sin(an)) * r
        local f = sin(pi * u) * kk
        local sz = R0 * (0.10 + 0.22 * Hash(i * 9.7)) * (0.7 + 0.3 * sin(t * 20 + i))
        render.DrawSprite(p, sz * 2.2, sz * 2.2, Color(60, 140, 255, 200 * f))
        render.DrawSprite(p, sz, sz, Color(190, 230, 255, 255 * f))
    end
end
function F.DessinerCourant(a, t, lueur)
    local G = a.G
    local Q = CheminRuban(a)
    if not Q then return end
    local tq, th = TauRuban(a, t)
    if th - tq < 1e-3 then return end
    local R0 = a.R0
    local n = 96
    local en = Energie(t)
    local ph = PhaseFlux(t)
    local cote = (a.ventre - a.gueule):Cross(Z)
    cote.z = 0
    cote:Normalize()
    local recherche = Lisse(L(T.ame_vol + 0.2, T.ame_vol + 0.6, t)) * (1 - Lisse(L(T.entree - 0.5, T.entree - 0.2, t)))
    for k = 1, n do
        local u = (k - 1) / (n - 1)
        local tau = tq + (th - tq) * u
        local p = Courbe(Q, tau)
        local env = sin(pi * u) * (0.6 + 0.6 * en) + (u > 0.85 and recherche * 1.6 * (u - 0.85) / 0.15 or 0)
        p = p + (cote * sin(t * (3.1 + 3 * en) - u * 7.5) + Z * cos(t * (2.3 + 2 * en) - u * 6.1) * 0.7) * (R0 * 0.55 * env)
        P1[k] = p
    end
    local L_ = 0
    local cum = { 0 }
    for k = 2, n do cum[k] = cum[k - 1] + (P1[k] - P1[k - 1]):Length() L_ = cum[k] end
    local ve = a.ventre
    for k = 1, n do
        local x = (L_ - cum[k]) / R0                          -- distance au bout (où se pose la tête), en rayons
        -- corps épais à renflements + PULSATIONS qui courent de la bouche vers la tête (fortes au jaillissement)
        local r = 1.0 + 0.20 * sin(cum[k] / R0 * 0.55 + 1.3) + 0.10 * sin(cum[k] / R0 * 1.35 - t * 1.6)
        r = r + 0.22 * en * max(0, sin(cum[k] / R0 * 0.7 - t * 11)) ^ 2
        r = r * (0.55 + 0.45 * Clamp(cum[k] / (R0 * 4), 0, 1))
        if x < 2.2 then r = r * (0.30 + 0.70 * Clamp(x / 2.2, 0, 1)) end      -- b2 : le bout se resserre dans la tête (plus de bout ouvert)
        local dv = (P1[k] - ve):Length()
        if dv < R0 * 1.3 then r = r * Clamp(dv / (R0 * 1.3), 0.02, 1) end
        R1[k] = R0 * r
    end
    TubeV2(P1, R1, n, 24, R0 * 7, 1, ph, lueur, N1, B1, T1)
    if not lueur then F.EnergieRuban(a, t, n, en) end            -- V3 : courants lumineux qui filent dedans + étincelles
    if not lueur then                                      -- b6 : HALO bleu = faisceau doux face caméra le long du flot (lisse)
        MAT.ame_halo_doux = MAT.ame_halo_doux or Material("ark_fuinjutsu/ame_halo_doux")
        render.SetMaterial(MAT.ame_halo_doux)                       -- b9 : dégradé gaussien, sans bord net, arrêté avant la tête
        local nh = n - 6
        render.StartBeam(nh)
        for k = 1, nh do render.AddBeam(P1[k], R1[k] * (3.0 + 0.6 * en), k / nh, Color(70, 150, 255, 255 * (0.26 + 0.16 * en) * min(1, (nh - k) / 6))) end
        render.EndBeam()
    end
    -- 2 BRAS secondaires PLEINS : ils se séparent du flot et le rejoignent (même matière)
    for ib, br in ipairs({}) do                                 -- b9 : plus de bras (UN flot principal clair)
        local k0, k1 = math.floor(br[1] * (n - 1)) + 1, math.floor(br[2] * (n - 1)) + 1
        local m = 0
        for k = k0, k1 do
            local v = (k - k0) / (k1 - k0)
            local an = br[3] + 0.35 * sin(t * 1.3 + ib)                 -- b2 : bras qui s'écarte d'un côté (plus de spirale)
            m = m + 1
            PA[m] = P1[k] + (N1[k] * cos(an) + B1[k] * sin(an)) * (R1[k] * 1.55 * sin(pi * v) ^ 0.8)
            RA[m] = R1[k] * (0.42 + 0.25 * sin(pi * v)) * (0.6 + 0.4 * sin(pi * v))
        end
        if m > 3 then TubeV2(PA, RA, m, 16, R0 * 5, 1, ph * 1.1, lueur, NA, BA, TA) end
    end
    -- VRILLES : petits jets pleins qui se détachent des bords et se dissipent (plus nombreux au jaillissement)
    local per = 0.07
    local s0 = math.floor((t - 0.55) / per)
    for sl = s0, s0 + 8 do
        local t0 = sl * per
        local age = t - t0
        if age >= 0 and age < 0.55 and Hash(sl * 1.7) < 0.06 + 0.24 * en then
            local u = 0.08 + 0.85 * Hash(sl * 3.1)
            local k = math.floor(u * (n - 1)) + 1
            local an = Hash(sl * 5.3) * 2 * pi
            local dirv = N1[k] * cos(an) + B1[k] * sin(an)
            local tgv = T1[k]
            local base = P1[k] + dirv * (R1[k] * 0.85)
            local lg = R0 * (1.2 + 1.8 * Hash(sl * 7.7)) * (0.4 + age / 0.55)
            local m = 8
            for i = 1, m do
                local v = (i - 1) / (m - 1)
                local cr = (Hash(sl * 9.1) - 0.5) * 2.2
                PB[i] = base + dirv * (lg * v) + tgv * (lg * 0.6 * v * v * cr) + Z * (lg * 0.25 * v * v)
                RB[i] = R0 * 0.30 * (1 - v) ^ 0.8 * (1 - age / 0.55) + 0.3
            end
            TubeV2(PB, RB, m, 10, R0 * 3, 0.95, ph, lueur, NB, BBb, TB)
        end
    end
    -- GERBES : jets pleins qui jaillissent de la bouche au départ du torrent (cône autour de la direction de la bouche)
    local g0, dg0 = a.gueule, a.dirGueule or Z
    if g0 and t < T.ame + 1.0 then
        local s1 = dg0:Cross(Z)
        if s1:Length() < 0.05 then s1 = Vector(1, 0, 0) end
        s1:Normalize()
        local s2 = dg0:Cross(s1)
        for i = 1, 14 do
            local t0 = T.ame + (i - 1) * 0.035
            local age = t - t0
            if age >= 0 and age < 0.5 then
                local an = Hash(i * 2.3) * 2 * pi
                local ou = 0.35 + 0.55 * Hash(i * 4.1)
                local dj = dg0 * (1 - ou * 0.5) + (s1 * cos(an) + s2 * sin(an)) * ou + Z * 0.25
                dj:Normalize()
                local lg = R0 * (1.4 + 1.6 * Hash(i * 6.7)) * Sort(age / 0.5)
                local m = 8
                for j = 1, m do
                    local v = (j - 1) / (m - 1)
                    PB[j] = g0 + dj * (lg * v) + Z * (-lg * 0.25 * v * v)
                    RB[j] = R0 * (0.62 - 0.40 * v) * (1 - (age / 0.5) ^ 2) + 0.5
                end
                TubeV2(PB, RB, m, 10, R0 * 3, 1, ph, lueur, NB, BBb, TB)
            end
        end
    end
    -- TÊTE : le vrai modèle, réduit (~50 %), seulement la tête (liste blanche), posée au bout du ruban, regard dans le sens du flot
    local kt = n
    local Hp, fw = P1[kt], T1[kt]
    a.ameCentre = Hp
    local dvh = (Hp - ve):Length()
    if dvh > R0 * 1.4 then
        local dbo = a.gueule and (Hp - a.gueule):Length() or R0 * 9
        local ech = 0.80 * Clamp(dvh / (R0 * 3), 0.2, 1) * Clamp(dbo / (R0 * 4), 0.15, 1)   -- V3 : tête plus grosse que le ruban (réf. 6) ; elle grandit en quittant la bouche
        F.TeteChakra(a, Hp + fw * (R0 * 0.25), fw, ech, t, lueur)
    end
    a.ameVue = FrameNumber()
end

-- ------------------------------------------------------------------ âme de chakra (V1, copie fantôme du bijū : remplacée par l'amas ci-dessus)
local function AmeModele(a)
    if IsValid(a.ame) then return a.ame end
    local m = ClientsideModel(a.biju:GetModel(), RENDERGROUP_TRANSLUCENT)
    if not IsValid(m) then return end
    m:SetNoDraw(true)
    -- texture du bijū en lumière (additive)
    for i, chemin in ipairs(m:GetMaterials() or {}) do
        local src = Material(chemin)
        local tex = src and not src:IsError() and src:GetTexture("$basetexture")
        local nom = "arkfj_ame_" .. util.CRC(chemin)
        CreateMaterial(nom, "UnlitGeneric", { ["$basetexture"] = tex and tex:GetName() or "ark_fuinjutsu/blanc", ["$additive"] = "1",
                                              ["$model"] = "1", ["$nofog"] = "1" })
        m:SetSubMaterial(i - 1, "!" .. nom)
    end
    local s = -1
    for _, n in ipairs({ "course", "run", "run1", "walk", "idle" }) do
        s = m:LookupSequence(n)
        if s and s >= 0 then break end
    end
    m:ResetSequence(math.max(s or 0, 0))
    a.ame = m
    return m
end

-- pose de l'âme à l'instant t : position de la TÊTE, direction, échelle relative (1 = bijū), roulis
local ECH_AME = 0.30                -- taille de l'âme (petite forme dans le nuage), relative au bijū
local function PoseAme(a, t)
    local G = a.G
    if t < T.ame_sort or t > T.entree + 0.02 then return end
    local g0 = a.gueule or (a.biju:GetPos() + Z * G.H * 0.7)
    local dOut = a.dirGueule or G.avant
    local D1 = G.H * 0.62
    if t < T.ame_vol then
        local u = Sort(L(T.ame_sort, T.ame_vol, t))
        a.pAme = g0 + dOut * (D1 * u)
        return a.pAme, dOut, ECH_AME * (0.15 + 0.85 * u), 8 * sin(t * 6)
    end
    local v = L(T.ame_vol, T.entree, t)
    local P0 = a.pAme or (g0 + dOut * D1)
    local ve, vn = a.ventre, a.ventre_n
    if not ve then return end
    local rt = vn:Cross(Z)
    rt:Normalize()
    local up = rt:Cross(vn)
    local R0 = G.H * 0.16 + 40
    local V1 = 0.70
    if v < V1 then              -- vol en arc, l'âme garde sa taille
        local w = v / V1
        local vv = w < 0.5 and 2 * w * w or 1 - (-2 * w + 2) ^ 2 / 2
        local P3 = ve + vn * (R0 * 0.5 + 3) + rt * R0
        local P1 = P0 + dOut * (G.H * 0.30) + Z * (G.H * 0.25)
        local P2 = P3 + vn * (G.H * 0.40 + 120) + Z * (G.H * 0.10 + 40)
        local w1 = 1 - vv
        local pos = P0 * (w1 ^ 3) + P1 * (3 * w1 * w1 * vv) + P2 * (3 * w1 * vv * vv) + P3 * (vv ^ 3)
        local tg = (P1 - P0) * (3 * w1 * w1) + (P2 - P1) * (6 * w1 * vv) + (P3 - P2) * (3 * vv * vv)
        tg:Normalize()
        return pos, tg, ECH_AME * (1 - 0.12 * vv), 200 * vv
    end
    -- tourbillon : 1,75 tour autour du ventre en se resserrant, puis entre
    local w = (v - V1) / (1 - V1)
    local th = 2 * pi * 1.75 * w
    local r = R0 * (1 - w) ^ 1.25
    local pos = ve + vn * (r * 0.5 + 3) + (rt * cos(th) + up * sin(th)) * r
    local tg = (rt * -sin(th) + up * cos(th)) - vn * 0.35
    tg:Normalize()
    return pos, tg, ECH_AME * 0.88 * (1 - w) ^ 1.7 + 0.003, 200 + 720 * w
end

local function DessinerAme(a, t)
    local pos, dir, ech, roll = PoseAme(a, t)
    if not pos then return end
    local m = AmeModele(a)
    if not IsValid(m) then return end
    local G = a.G
    local gs = G.gs * ech
    local A = dir:Angle()
    A.r = roll
    MAT_M:Identity()
    MAT_M:SetAngles(A)
    MAT_M:Rotate(Angle(0, -G.lacet_local, 0))
    local ang = MAT_M:GetAngles()
    local off = LocalToWorld(G.tete_local * gs, angle_zero, vector_origin, ang)
    m:SetModelScale(gs, 0)
    m:SetPos(pos - off)
    m:SetAngles(ang)
    m:SetCycle((t * 0.9) % 1)
    m:SetupBones()
    local gm = F.PointGueule(m)
    if gm then
        m:SetPos(m:GetPos() + (pos - gm))
        m:InvalidateBoneCache()
        m:SetupBones()
    end
    a.ameCentre = m:WorldSpaceCenter()
    local c = a.couleur
    local fond = Lisse(L(T.ame_sort - 0.05, T.ame_sort + 0.40, t))
    -- 1) silhouette très effacée (on la devine dans la brume) : flux qui coule + 2 halos
    render.SuppressEngineLighting(true)
    render.MaterialOverride(MAT.flux_add)
    local k = 0.10 * fond
    render.SetColorModulation(min(1, (c.r / 255 * 0.6 + 0.4) * k), min(1, (c.g / 255 * 0.6 + 0.4) * k), min(1, (c.b / 255 * 0.6 + 0.4) * k))
    m:DrawModel()
    local cl = m:OBBCenter()
    render.MaterialOverride(MAT.halo_corps)
    for _, hs in ipairs({ { 1.08, 0.045 } }) do
        local mh = Matrix()
        mh:Translate(cl)
        mh:Scale(Vector(hs[1], hs[1], hs[1]))
        mh:Translate(-cl)
        m:EnableMatrix("RenderMultiply", mh)
        render.SetColorModulation(c.r / 255 * hs[2] * fond, c.g / 255 * hs[2] * fond, c.b / 255 * hs[2] * fond)
        m:DrawModel()
    end
    m:DisableMatrix("RenderMultiply")
    render.MaterialOverride(nil)
    render.SetColorModulation(1, 1, 1)
    render.SuppressEngineLighting(false)
    -- 2) nuage de chakra : volutes tournantes posées sur les hitbox de la forme (n'importe quel bijū)
    local vue = EyePos()
    local Hg = G.H * ech
    local list = G.hb_ame or {}
    for j, i in ipairs(list) do
        local h = G.hb[i]
        local cw, ax, r = HitboxMonde(m, h)
        if cw then
            local n = (vue - cw)
            n:Normalize()
            for q = 1, 3 do
                local ph = Hash(j * 7 + q) * 6.28
                local dr = Vector(sin(t * 1.3 + ph), cos(t * 1.1 + ph * 1.3), sin(t * 0.9 + ph * 0.7)) * (r * 0.9 + Hg * 0.03)
                local taille = r * (4.5 + 2.0 * Hash(j + q * 13)) + Hg * 0.10
                render.SetMaterial(MAT.brume[1 + (j + q) % 4])
                render.DrawQuadEasy(cw + dr, n, taille, taille, Col(c, (0.13 + 0.05 * q) * fond), (t * (20 + 16 * q) + ph * 57) % 360)
            end
        end
    end
    -- volutes qui débordent la silhouette + la tête et la gueule mieux marquées (on devine la forme)
    local vue2 = EyePos()
    for i = 1, 22 do
        local ph = Hash(i * 3.1) * 6.28
        local p = a.ameCentre + Vector(sin(t * 0.8 + ph) * 0.55, cos(t * 0.7 + ph * 1.7) * 0.55, sin(t * 0.6 + ph * 0.5) * 0.35) * Hg
        local n2 = vue2 - p
        n2:Normalize()
        local tl = Hg * (0.35 + 0.25 * Hash(i + 5))
        render.SetMaterial(MAT.brume[1 + i % 4])
        render.DrawQuadEasy(p, n2, tl, tl, Col(c, 0.13 * fond), (t * 30 + i * 47) % 360)
    end
    local gm2 = F.PointGueule(m)
    if gm2 then
        local n3 = vue2 - gm2
        n3:Normalize()
        render.SetMaterial(MAT.brume[2])
        render.DrawQuadEasy(gm2, n3, Hg * 0.45, Hg * 0.45, Col(c, 0.35 * fond), (t * 60) % 360)
        render.SetMaterial(MAT.lueur)
        render.DrawSprite(gm2, Hg * 0.30, Hg * 0.30, Col(Color(min(255, c.r + 100), min(255, c.g + 50), 255), 0.45 * fond))
    end
    -- coeur lumineux
    render.SetMaterial(MAT.lueur)
    render.DrawSprite(a.ameCentre, Hg * 1.1, Hg * 1.1, Col(c, 0.30 * fond))
    render.DrawSprite(a.ameCentre, Hg * 0.35, Hg * 0.35, Col(Color(min(255, c.r + 120), min(255, c.g + 60), 255), 0.35 * fond))
    -- trace (positions de la tête)
    local tr = a.trace
    tr[#tr + 1] = { pos, t, ech }
    while #tr > 0 and t - tr[1][2] > 0.55 do table.remove(tr, 1) end
end

-- ------------------------------------------------------------------ sceau sur le ventre (tous les joueurs qui en portent un)
local function Patch(c, fw, rt, up, S, R, col)
    local N = 8
    mesh.Begin(MATERIAL_QUADS, N * N)
    for iy = 0, N - 1 do
        for ix = 0, N - 1 do
            local function V(x, y)
                local X, Y = (x / N - 0.5) * S, (0.5 - y / N) * S
                local ph = X / R
                return c + rt * (R * sin(ph)) + fw * (R * cos(ph) - R) + up * Y, x / N, y / N
            end
            for _, q in ipairs({ { ix, iy }, { ix + 1, iy }, { ix + 1, iy + 1 }, { ix, iy + 1 } }) do
                local p, u, v = V(q[1], q[2])
                mesh.Position(p)
                mesh.TexCoord(0, u, v)
                mesh.Color(col.r, col.g, col.b, col.a)
                mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
end
local function PointPatch(c, fw, rt, up, S, R, u, v)
    local X, Y = (u - 0.5) * S, (0.5 - v) * S
    local ph = X / R
    return c + rt * (R * sin(ph)) + fw * (R * cos(ph) - R + 0.3) + up * Y
end
local TAILLE_SCEAU, COURBE = 16, 9

local function DessinerSceau(p, t, couleur)
    local c, fw, rt, up, prox = F.Ventre(p)
    if not c then return end
    local pr = Lisse(L(T.sceau, T.sceau_fin, t))
    local lu = (t < T.sceau_fin and 1 or (1 - Lisse(L(T.sceau_fin, T.encre + 0.5, t))))
    local enc = Lisse(L(T.sceau_fin - 0.4, T.encre, t)) * (1 - Lisse(L(T.encre + T.encre_tient, T.encre + T.encre_tient + T.encre_efface, t)))
    if t < T.sceau or t > T.encre + T.encre_tient + T.encre_efface then return end
    -- vu de face seulement
    if (EyePos() - c):Dot(fw) < 0 then return end
    local partiel = pr < 0.999
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    -- 1) pixels visibles de l'hôte (la tenue cache le ventre : le sceau se pose sur elle, jamais à côté du corps)
    render.SetStencilWriteMask(2)
    render.SetStencilTestMask(2)
    render.SetStencilReferenceValue(2)
    render.OverrideColorWriteEnable(true, false)
    render.OverrideDepthEnable(true, false)
    if IsValid(prox) then prox:DrawModel() else p:DrawModel() end   -- V5b : hôte animé : masque = SON corps animé (proxy)
    -- 2) traits déjà dessinés (ordre de tracé, $alphatest)
    if partiel then
        render.SetStencilWriteMask(1)
        render.SetStencilTestMask(1)
        render.SetStencilReferenceValue(1)
        MAT.sceau_ordre:SetFloat("$alphatestreference", Clamp(1 - 0.97 * pr - 0.004, 0.003, 0.999))
        cam.IgnoreZ(true)
        render.SetMaterial(MAT.sceau_ordre)
        Patch(c, fw, rt, up, TAILLE_SCEAU, COURBE, color_white)
        cam.IgnoreZ(false)
    end
    render.OverrideDepthEnable(false, false)
    render.OverrideColorWriteEnable(false, false)
    local ref = partiel and 3 or 2
    render.SetStencilWriteMask(0)
    render.SetStencilTestMask(ref)
    render.SetStencilReferenceValue(ref)
    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilPassOperation(STENCIL_KEEP)
    cam.IgnoreZ(true)                               -- V5b : dans le masque du corps visible (ce qui le cache est déjà hors masque)
    -- traits : couleur vive du chakra pendant le tracé, puis encre noire
    local ki = Lisse(L(T.sceau_fin, T.encre, t))
    local vis = 1 - Lisse(L(T.encre + T.encre_tient, T.encre + T.encre_tient + T.encre_efface, t))
    local vif = Color(couleur.r * 0.55, couleur.g * 0.75, min(255, couleur.b * 1.0 + 30))
    render.SetMaterial(MAT.sceau_encre)
    Patch(c, fw, rt, up, TAILLE_SCEAU, COURBE, Color(vif.r + (14 - vif.r) * ki, vif.g + (8 - vif.g) * ki, vif.b + (6 - vif.b) * ki, 245 * vis))
    if lu > 0.002 then
        -- relecture : liseré sombre sous le tracé lumineux (lisible sur une tenue claire)
        render.SetMaterial(MAT.sceau_encre)
        Patch(c - fw * 0.05, fw, rt, up, TAILLE_SCEAU * 1.045, COURBE, Color(10, 18, 40, 150 * lu))
        render.SetMaterial(MAT.sceau_flou)
        Patch(c, fw, rt, up, TAILLE_SCEAU, COURBE, Col(couleur, 0.95 * lu))
        render.SetMaterial(MAT.sceau_lueur)
        Patch(c, fw, rt, up, TAILLE_SCEAU, COURBE, Col(Color(min(255, couleur.r + 90), min(255, couleur.g + 60), 255), 0.55 * lu))
    end
    cam.IgnoreZ(false)
    render.SetStencilEnable(false)
    -- halo du ventre et pointe du pinceau
    if lu > 0.002 then
        render.SetMaterial(MAT.sceau_flou)
        Patch(c + fw * 0.6, fw, rt, up, TAILLE_SCEAU * 1.08, COURBE, Col(couleur, 0.35 * lu))
        render.SetMaterial(MAT.lueur)
        render.DrawSprite(c + fw * 1.5, 26, 26, Col(couleur, 0.22 * lu))
        if partiel and F.PINCEAU then
            local i = Clamp(floor(pr * 96) + 1, 1, #F.PINCEAU)
            local q = F.PINCEAU[i]
            local pp = PointPatch(c, fw, rt, up, TAILLE_SCEAU, COURBE, q[2], q[3]) + fw * 0.4
            render.DrawSprite(pp, 5, 5, Color(255, 255, 255, 255))
            render.DrawSprite(pp, 12, 12, Col(couleur, 0.9))
        end
    end
end

-- ------------------------------------------------------------------ effets ponctuels
local function Jaillir(a, pos, w)
    local em = a.em
    if not em then return end
    for i = 1, 7 do
        local p = em:Add(P_FUMEE, pos + VectorRand() * w * 0.6 + Z * w * 0.5)
        if p then
            local v = VectorRand() v.z = abs(v.z) * 0.6 + 0.3
            p:SetVelocity(v * w * 9)
            p:SetDieTime(1.1 + Hash(i) * 0.6)
            p:SetStartAlpha(110) p:SetEndAlpha(0)
            p:SetStartSize(w * 1.6) p:SetEndSize(w * 5.5)
            p:SetColor(150, 132, 108)
            p:SetAirResistance(110)
            p:SetGravity(Z * -20)
            p:SetRoll(Hash(i + 2) * 6) p:SetRollDelta((Hash(i + 4) - 0.5) * 1.5)
        end
    end
    a.eclairs = a.eclairs or {}
    a.eclairs[#a.eclairs + 1] = { pos, CurTime(), w }
    for i = 1, 8 do
        local p = em:Add(P_ECLAT, pos + Z * w * 0.4)
        if p then
            local v = VectorRand() v.z = abs(v.z) + 0.8
            p:SetVelocity(v * w * 18)
            p:SetDieTime(0.7)
            p:SetStartAlpha(255) p:SetEndAlpha(0)
            local s = w * (0.22 + Hash(i) * 0.38)
            p:SetStartSize(s) p:SetEndSize(s)
            p:SetGravity(Z * -1400)
            p:SetCollide(true) p:SetBounce(0.25)
            p:SetColor(120, 104, 86)
            p:SetRoll(Hash(i) * 6) p:SetRollDelta((Hash(i + 1) - 0.5) * 12)
        end
    end
    for i = 1, 6 do
        local p = em:Add(P_ETINCELLE, pos + Z * w * 0.5)
        if p then
            local v = VectorRand() v.z = abs(v.z) + 0.5
            p:SetVelocity(v * w * 14)
            p:SetDieTime(0.45)
            p:SetStartAlpha(255) p:SetEndAlpha(0)
            p:SetStartSize(w * 0.5) p:SetEndSize(0)
            p:SetColor(255, 200, 110)
            p:SetAirResistance(60)
        end
    end
end
local function Etincelle(a, pos, col, w, n, vit)
    local em = a.em
    if not em then return end
    for i = 1, n do
        local p = em:Add(P_ETINCELLE, pos)
        if p then
            p:SetVelocity(VectorRand() * w * (vit or 6) + Z * w * 3)
            p:SetDieTime(0.5 + math.Rand(0, 0.5))
            p:SetStartAlpha(255) p:SetEndAlpha(0)
            p:SetStartSize(w * math.Rand(0.4, 0.9)) p:SetEndSize(0)
            p:SetColor(col.r, col.g, col.b)
            p:SetAirResistance(80)
            p:SetGravity(Z * 40)
        end
    end
end
local function AnneauSol(a, t, t1, rmax, col, ep)
    local k = L(t1, t1 + 0.75, t)
    if k <= 0 or k >= 1 then return end
    local r = rmax * Sort(k)
    local al = (1 - k) ^ 1.5
    render.SetMaterial(MAT.anneau)
    local c = a.Cc or a.biju:GetPos()
    render.DrawQuadEasy(Vector(c.x, c.y, a.G.sol + 4), Z, r * 2, r * 2, Col(col, al * (ep or 1)), 0)
end

-- ------------------------------------------------------------------ 30/11 CLASH JOUABLE / LIBÉRATION : chaînes qui CASSENT
-- Une salve gagnée par le bijū casse UNE chaîne ; la libération les casse TOUTES, une par une (F.TL). La chaîne qui cède : le maillon
-- de la rupture ÉCLATE en morceaux 3D (étincelles dorées, éclair), les deux moitiés FOUETTENT en arrière (la tension se relâche),
-- retombent au sol (chaîne simulée : maillons reliés, pesanteur, frottement) puis se DISSOLVENT en or depuis la rupture. La partie
-- enroulée reste sur le corps (elle suit la spire) et se dissout aussi. Ancres plantées : fixes. Rien de propre à un bijū.
local GRAV = 1500
-- point à l'abscisse s d'un chemin (P, cum, n)
local function Echant(P, cum, n, s)
    if s <= 0 then return P[1] end
    if s >= cum[n] then return P[n] end
    local lo, hi = 1, n
    while hi - lo > 1 do
        local m = floor((lo + hi) * 0.5)
        if cum[m] <= s then lo = m else hi = m end
    end
    local seg = cum[hi] - cum[lo]
    local f = seg > 0 and (s - cum[lo]) / seg or 0
    return P[lo] + (P[hi] - P[lo]) * f
end

-- morceaux 3D (prisme d'un contour 2D, couleurs par face : dessus / côtés / dessous) : maillon cassé et éclats du sceau au sol
local function Prisme(contour, ep, cH, cC, cB)
    local L_ = {}
    local n = #contour
    local cx, cy = 0, 0
    for _, q in ipairs(contour) do cx, cy = cx + q[1] / n, cy + q[2] / n end
    local h, b = {}, {}
    for i, q in ipairs(contour) do h[i] = Vector(q[1], q[2], ep * 0.5) b[i] = Vector(q[1], q[2], -ep * 0.5) end
    local ch_, cb_ = Vector(cx, cy, ep * 0.5), Vector(cx, cy, -ep * 0.5)
    for i = 1, n do
        local j = i % n + 1
        Tri(L_, ch_, h[i], h[j], Vector(0, 0, 1), cH)
        Tri(L_, cb_, b[j], b[i], Vector(0, 0, -1), cB)
        local nrm = Vector(contour[j][2] - contour[i][2], -(contour[j][1] - contour[i][1]), 0)
        if nrm:Dot(Vector((contour[i][1] + contour[j][1]) * 0.5 - cx, (contour[i][2] + contour[j][2]) * 0.5 - cy, 0)) < 0 then nrm = -nrm end
        Tri(L_, h[i], b[i], b[j], nrm, cC)
        Tri(L_, h[i], b[j], h[j], nrm, cC)
    end
    return L_
end
local IM_CASSE
local function MeshesCasse()
    if IM_CASSE then return IM_CASSE end
    local C = F.CHAINE
    IM_CASSE = { maillon = {}, sceau = {} }
    -- morceaux de maillon (unité = largeur du maillon) : bouts de l'octogone, cassures en biais
    local M = {
        { { -0.42, -0.10 }, { 0.30, -0.13 }, { 0.46, 0.04 }, { 0.36, 0.17 }, { 0.18, 0.03 }, { -0.36, 0.12 } },
        { { -0.30, -0.16 }, { 0.12, -0.20 }, { 0.34, 0.02 }, { 0.10, 0.16 }, { -0.26, 0.10 } },
        { { -0.22, -0.12 }, { 0.25, -0.08 }, { 0.20, 0.14 }, { -0.05, 0.20 }, { -0.28, 0.05 } },
    }
    for i, c in ipairs(M) do IM_CASSE.maillon[i] = FaireMesh(Prisme(c, 0.24, C.haut, C.bord, C.bas)) end
    -- éclats du sceau au sol : plaques d'or minces et anguleuses
    local S = {
        { { -0.5, -0.3 }, { 0.45, -0.42 }, { 0.2, 0.46 } },
        { { -0.45, -0.25 }, { 0.38, -0.36 }, { 0.5, 0.22 }, { -0.12, 0.42 } },
        { { -0.3, -0.45 }, { 0.42, -0.1 }, { 0.05, 0.5 }, { -0.5, 0.12 } },
    }
    for i, c in ipairs(S) do IM_CASSE.sceau[i] = FaireMesh(Prisme(c, 0.07, Color(255, 216, 120), Color(255, 172, 70), Color(132, 80, 26))) end
    return IM_CASSE
end
F._opt.MeshesCasse = MeshesCasse          -- 08/12 : construits dès l'annonce des mudras (avant : à la 1re chaîne cassée, 6 IMesh d'un coup)

-- éclat d'un maillon qui cède : morceaux, étincelles, éclair doré
local function Eclater(a, pos, w, dir)
    local IMc = MeshesCasse()
    a.morceaux = a.morceaux or {}
    for i = 1, 11 do
        local v = VectorRand()
        v.z = abs(v.z) * 0.8 + 0.35
        v:Normalize()
        if dir then v = (v + dir * (i % 2 == 0 and 0.8 or -0.8)):GetNormalized() end
        a.morceaux[#a.morceaux + 1] = { p = Vector(pos), v = v * w * math.Rand(14, 30), ang = AngleRand(), vr = AngleRand() * 2.2,
            sc = w * math.Rand(0.9, 1.4), t0 = CurTime(), vie = math.Rand(1.0, 1.6), im = IMc.maillon[1 + i % #IMc.maillon], or_ = true }
    end
    Etincelle(a, pos, Color(255, 214, 120), w * 1.1, 24, 18)
    Etincelle(a, pos, Color(255, 246, 210), w * 0.7, 12, 26)
    a.eclairs = a.eclairs or {}
    a.eclairs[#a.eclairs + 1] = { pos, CurTime(), w * 0.8 }
    a.flashs = a.flashs or {}
    a.flashs[#a.flashs + 1] = { Vector(pos), CurTime(), w }
    if F.Declencher then F.Declencher("fj_casse", pos, a, (a.G and a.G.H * 3) or 2500) end      -- petit flash doré, éblouissement
end

-- rompt la chaîne ch : 1re rupture sur l'arc qui monte du sol (55 %) ; deux = aussi l'arc qui redescend vers l'autre ancre (45 %)
function F.CasserChaine(a, ch, t, deux)
    local G = a.G
    local w = ch.w or G.w
    if not ch.cas then
        local n = Chemin(a, ch, t)
        local P, cum = a.P, a.cum
        local Lv = min(ch.LvC or ch.Lv or cum[n], cum[n])
        local pas = 0.8 * w
        local N = floor(Lv / pas)
        if N < 6 then ch.cas = { vide = true } return end
        local sp0 = cum[min(ch.iSp0 or 2, n)] or 0
        local sp1 = cum[min(ch.iSp1 or n, n)] or Lv
        local Lk = {}
        for k = 1, N do
            local s = pas * (k - 0.5)
            local x = Echant(P, cum, n, s)
            Lk[k] = { x = x.x, y = x.y, z = x.z, px = x.x, py = x.y, pz = x.z, s = s, m = (s >= sp0 and s <= sp1) and "corps" or "libre" }
        end
        Lk[1].m = "ancre"
        if ch.E and sp1 < Lv - pas * 3 then Lk[N].m = "ancre" end
        ch.cas = { t0 = t, L = Lk, N = N, pas = pas, w = w, ruptures = {}, sp0 = sp0, sp1 = sp1, Lv = Lv, ph = ch.ph or 0 }
    end
    local c = ch.cas
    if c.vide then return end
    local L_ = c.L
    local function Rompre(s)
        local kb = Clamp(floor(s / c.pas + 0.5), 2, c.N - 1)
        if L_[kb].m == "eclat" then return end
        L_[kb].m = "eclat"
        c.ruptures[#c.ruptures + 1] = kb
        local q = L_[kb]
        local pb = Vector(q.x, q.y, q.z)
        local qa, qb = L_[kb - 1], L_[kb + 1]
        local tgb = Vector(qb.x - qa.x, qb.y - qa.y, qb.z - qa.z)
        if tgb:LengthSqr() > 1e-4 then tgb:Normalize() else tgb = Z end
        -- élan : chaque moitié fouette en arrière vers son ancre (la tension se relâche), vers le haut et de côté
        local V0 = c.w * 40
        local sd = tgb:Cross(Z)
        if sd:LengthSqr() < 1e-4 then sd = Vector(1, 0, 0) end
        sd:Normalize()
        local cote = (Hash(kb + c.ph * 7) > 0.5) and 1 or -1
        for k = 1, c.N do
            local d = k - kb
            local x = L_[k]
            if d ~= 0 and x.m == "libre" then
                local env = exp(-abs(d) / 16)
                if env > 0.02 then
                    local k1, k2 = Clamp(k - 1, 1, c.N), Clamp(k + 1, 1, c.N)
                    local tg = Vector(L_[k2].x - L_[k1].x, L_[k2].y - L_[k1].y, L_[k2].z - L_[k1].z)
                    if tg:LengthSqr() > 1e-4 then tg:Normalize() else tg = tgb end
                    local sg = d > 0 and 1 or -1
                    local v = tg * (sg * V0 * env) + Z * (V0 * 0.30 * env) + sd * (V0 * 0.35 * env * sg * cote)
                    x.px, x.py, x.pz = x.x - v.x / 60, x.y - v.y / 60, x.z - v.z / 60
                end
            end
        end
        Eclater(a, pb, c.w, tgb)
        a.derniereCasse = { ch = ch, pos = pb, t = t }
    end
    if not c.r1 then c.r1 = true Rompre(c.sp0 * 0.55) end
    if deux and ch.E and not c.r2 and c.Lv - c.sp1 > c.pas * 8 then c.r2 = true Rompre(c.sp1 + (c.Lv - c.sp1) * 0.45) end
    c.dissT = t + 0.95
    -- distance (en maillons) de chaque maillon à la rupture la plus proche, pour le front de dissolution
    local dmax = 1
    for k = 1, c.N do
        local d = math.huge
        for _, kb in ipairs(c.ruptures) do d = min(d, abs(k - kb)) end
        L_[k].d = d
        dmax = max(dmax, d)
    end
    c.dmax = dmax
end

-- échelle (1 -> 0) et lueur (0..1) d'un maillon de chaîne cassée : il s'embrase puis fond en or, depuis la rupture vers les bouts
local function FonteCasse(c, x, k, t)
    if not c.dissT then return 1, 0 end
    local tk = c.dissT + (x.d / c.dmax) * 1.25 + Hash(k * 3.1 + c.ph) * 0.16
    if c.forceT then tk = min(tk, c.forceT + 0.12 + (x.d / c.dmax) * 0.40 + Hash(k * 5.3 + c.ph) * 0.12) end   -- c3 : l'onde
    local u = Clamp((t - tk) / 0.22, 0, 1)
    return 1 - Lisse(u), Clamp(1 - abs(t - tk + 0.2) / 0.45, 0, 1)
end

-- un pas de simulation (une fois par image) : maillons sur le corps = spire courante, libres = pesanteur + liens de longueur fixe
function F.SimCasse(a, ch, t, dt)
    local c = ch.cas
    if not c or c.vide or c.tSim == t then return end
    c.tSim = t
    local L_, N = c.L, c.N
    local corps = false
    for k = 1, N do if L_[k].m == "corps" and not L_[k].parti then corps = true break end end
    if corps then
        local n = Chemin(a, ch, t)
        local P, cum = a.P, a.cum
        for k = 1, N do
            local x = L_[k]
            if x.m == "corps" then
                local p = Echant(P, cum, n, x.s)
                x.x, x.y, x.z, x.px, x.py, x.pz = p.x, p.y, p.z, p.x, p.y, p.z
            end
        end
    end
    local zs = a.G.sol + c.w * 0.30
    local g = -GRAV * dt * dt
    for k = 1, N do
        local x = L_[k]
        if x.m == "libre" and not x.parti then
            local vx, vy, vz = (x.x - x.px) * 0.993, (x.y - x.py) * 0.993, (x.z - x.pz) * 0.993
            x.px, x.py, x.pz = x.x, x.y, x.z
            x.x, x.y, x.z = x.x + vx, x.y + vy, x.z + vz + g
            if x.z < zs then                                            -- au sol : frottement, pas de rebond
                x.z = zs
                x.px, x.py, x.pz = x.x - vx * 0.5, x.y - vy * 0.5, zs
            end
        end
    end
    local pas = c.pas
    for _ = 1, 7 do
        for k = 1, N - 1 do
            local q1, q2 = L_[k], L_[k + 1]
            if q1.m ~= "eclat" and q2.m ~= "eclat" and not q1.parti and not q2.parti then
                local f1, f2 = q1.m == "libre", q2.m == "libre"
                if f1 or f2 then
                    local dx, dy, dz = q2.x - q1.x, q2.y - q1.y, q2.z - q1.z
                    local l = sqrt(dx * dx + dy * dy + dz * dz)
                    if l > 1e-3 then
                        local e = (l - pas) / l
                        if f1 and f2 then
                            e = e * 0.5
                            q1.x, q1.y, q1.z = q1.x + dx * e, q1.y + dy * e, q1.z + dz * e
                            q2.x, q2.y, q2.z = q2.x - dx * e, q2.y - dy * e, q2.z - dz * e
                        elseif f1 then
                            q1.x, q1.y, q1.z = q1.x + dx * e, q1.y + dy * e, q1.z + dz * e
                        else
                            q2.x, q2.y, q2.z = q2.x - dx * e, q2.y - dy * e, q2.z - dz * e
                        end
                    end
                end
            end
        end
    end
end

-- maillons d'une chaîne cassée -> liste (position, angle, échelle) ; étincelle quand un maillon finit de fondre
function F.MaillonsCasse(a, ch, t, out)
    local c = ch.cas
    if not c or c.vide then return 0 end
    local L_, N = c.L, c.N
    local m = 0
    local nn
    for k = 1, N do
        local x = L_[k]
        if x.m ~= "eclat" and not x.parti then
            local sc, gl = FonteCasse(c, x, k, t)
            x.gl = gl
            if sc <= 0.02 then
                x.parti = true
                if k % 3 == 0 then a.etincelles[#a.etincelles + 1] = Vector(x.x, x.y, x.z) end
            elseif sc * c.w > 0.3 then
                local k1, k2 = k - 1, k + 1
                if k1 < 1 or L_[k1].m == "eclat" or L_[k1].parti then k1 = k end
                if k2 > N or L_[k2].m == "eclat" or L_[k2].parti then k2 = k end
                local tg
                if k1 == k2 then tg = x.tg or Vector(1, 0, 0) else tg = Vector(L_[k2].x - L_[k1].x, L_[k2].y - L_[k1].y, L_[k2].z - L_[k1].z) end
                if tg:LengthSqr() < 1e-6 then tg = Vector(1, 0, 0) end
                tg:Normalize()
                x.tg = tg
                if not nn then
                    nn = tg:Cross(Z)
                    if nn:LengthSqr() < 0.01 then nn = tg:Cross(Vector(1, 0, 0)) end
                end
                nn = nn - tg * nn:Dot(tg)
                if nn:LengthSqr() < 1e-6 then nn = tg:Cross(Z) end
                nn:Normalize()
                local up = (k % 2 == 0) and nn or tg:Cross(nn)
                m = m + 1
                local E = out[m] or {}
                out[m] = E
                E[1], E[2], E[3] = Vector(x.x, x.y, x.z), tg:AngleEx(up), c.w * sc
            end
        end
    end
    return m
end

-- halo doré le long des morceaux de chaîne cassée (plus fort quand ils fondent)
local PTS_H, GL_H = {}, {}
function F.HaloCasse(a, ch, t)
    local c = ch.cas
    if not c or c.vide then return end
    local L_, N = c.L, c.N
    local H = F.CHAINE.halo
    local n = 0
    local function Vider()
        if n >= 2 then
            render.StartBeam(n)
            for i = 1, n do
                local g = GL_H[i]
                render.AddBeam(PTS_H[i], c.w * (2.2 + 2.2 * g), i / n, Col(H, min(1, 0.32 + 1.1 * g)))
            end
            render.EndBeam()
        end
        n = 0
    end
    for k = 1, N do
        local x = L_[k]
        if x.m == "eclat" or x.parti then Vider()
        else
            n = n + 1
            PTS_H[n] = Vector(x.x, x.y, x.z)
            GL_H[n] = x.gl or 0
        end
    end
    Vider()
end

-- ordre des casses : salve perdue = la chaîne la plus proche de la gueule ; libération = du côté du lanceur vers l'autre côté
local function ProchaineCasse(a)
    local g = a.gueule or (a.biju:GetPos() + Z * a.G.H * 0.6)
    local best, bd
    for _, ch in ipairs(a.ch or {}) do
        if not ch.cas then
            local C = Ancre(a.G, ch.an)
            local d = C:Distance(g)
            if not bd or d < bd then best, bd = ch, d end
        end
    end
    return best
end
function F.OrdreLib(a)
    local o = {}
    for _, ch in ipairs(a.ch or {}) do if not ch.cas then o[#o + 1] = ch end end
    local ref = IsValid(a.ply) and a.ply:GetPos() or (a.sol and (a.sol.C - a.sol.ev * a.sol.R)) or a.biju:GetPos()
    table.sort(o, function(x, y) return (x.S or ref):Distance(ref) < (y.S or ref):Distance(ref) end)
    return o
end
-- casses à faire à t (salves perdues, puis libération)
-- c3 : à l'ONDE, tout ce qui reste des chaînes (spires sur le corps comprises) est arraché, projeté vers l'extérieur, et fond vite
local function ArracherSpires(a, t)
    local cc = a.biju:GetPos() + Z * a.G.H * 0.4
    for _, ch in ipairs(a.ch or {}) do
        local c = ch.cas
        if c and not c.vide then
            c.forceT = t
            for _, x in ipairs(c.L) do
                if x.m == "corps" or x.m == "ancre" then
                    x.m = "libre"
                    local d = Vector(x.x - cc.x, x.y - cc.y, 0)
                    if d:LengthSqr() < 1 then d = Vector(1, 0, 0) end
                    d:Normalize()
                    local v = d * (c.w * 55) + Z * (c.w * 30) + VectorRand() * (c.w * 12)      -- V2 : ça pète dans toutes les directions
                    x.px, x.py, x.pz = x.x - v.x / 60, x.y - v.y / 60, x.z - v.z / 60
                end
            end
        end
    end
end
function F.PlanCasses(a, t)
    local cl = a.cl
    if cl and cl.res then
        a.casseSalve = a.casseSalve or {}
        for i, r in ipairs(cl.res) do
            local s = F.SALVES[i]
            if r == "B" and s and not a.casseSalve[i] and t >= s.fin + 0.04 then
                a.casseSalve[i] = true
                if not (a.lib and abs(a.lib.t - s.fin) < 0.4) and not a.gedo then   -- la salve décisive : la libération les casse toutes (V4 statue : SA chaîne ne casse qu'à la libération)
                    local ch = ProchaineCasse(a)
                    if ch then F.CasserChaine(a, ch, t, false) end
                end
            end
        end
    end
    if a.lib then
        a.lib.ordre = a.lib.ordre or F.OrdreLib(a)
        a.lib.nb = #a.lib.ordre
        local tl = t - a.lib.t
        for k, ch in ipairs(a.lib.ordre) do
            if not ch.cas and tl >= F.TL.casse + (k - 1) * F.TL.ecart then F.CasserChaine(a, ch, t, true) end
        end
        if tl >= F.TL.eclate and not a.lib.arrache then
            for _, ch in ipairs(a.ch or {}) do if not ch.cas then F.CasserChaine(a, ch, t, true) end end
            a.lib.arrache = true
            ArracherSpires(a, t)
        end
    end
end

-- morceaux (maillons éclatés, éclats du sceau au sol) : pesanteur, rotation, rebond mou, fonte
function F.Morceaux(a)
    if not a.morceaux or #a.morceaux == 0 then return end
    local now = CurTime()
    local dt = Clamp(FrameTime(), 0.001, 0.05)
    local zs = a.G.sol
    render.SetMaterial(MAT.maillon)
    local M = Matrix()
    local i = 1
    while i <= #a.morceaux do
        local q = a.morceaux[i]
        local age = now - q.t0
        if age > q.vie then
            table.remove(a.morceaux, i)
        else
            if q.tSim ~= now then
                q.tSim = now
                q.v.z = q.v.z - GRAV * dt
                q.p = q.p + q.v * dt
                q.ang = q.ang + q.vr * dt
                if q.p.z < zs + q.sc * 0.1 then
                    q.p.z = zs + q.sc * 0.1
                    q.v = Vector(q.v.x * 0.55, q.v.y * 0.55, abs(q.v.z) * 0.18)
                    q.vr = q.vr * 0.5
                end
            end
            local k = 1 - Lisse(Clamp((age - q.vie * 0.62) / (q.vie * 0.38), 0, 1))
            M:Identity()
            M:Translate(q.p)
            M:Rotate(q.ang)
            M:Scale(Vector(q.sc * k, q.sc * k, q.sc * k))
            cam.PushModelMatrix(M)
            q.im:Draw()
            cam.PopModelMatrix()
            i = i + 1
        end
    end
end
-- lueurs des morceaux (or) et éclairs des ruptures
function F.LueursMorceaux(a)
    local now = CurTime()
    render.SetMaterial(MAT.lueur)
    for _, q in ipairs(a.morceaux or {}) do
        local age = now - q.t0
        local k = (1 - Clamp(age / q.vie, 0, 1)) ^ 1.5
        local s = q.sc * (q.or_ and 1.6 or 1.1) * k
        if s > 0.5 then render.DrawSprite(q.p, s, s, Color(255, 200, 100, 200 * k)) end
    end
    local i = 1
    while a.flashs and i <= #a.flashs do
        local f = a.flashs[i]
        local age = now - f[2]
        if age > 0.35 then table.remove(a.flashs, i)
        else
            local k = 1 - age / 0.35
            render.DrawSprite(f[1], f[3] * 26 * k, f[3] * 26 * k, Color(255, 214, 120, 255 * k))
            render.DrawSprite(f[1], f[3] * 9 * k, f[3] * 9 * k, Color(255, 250, 225, 255 * k))
            i = i + 1
        end
    end
end

-- ------------------------------------------------------------------ LIBÉRATION : sceau au sol fissuré puis éclaté, onde de choc
local function ZGrille(sc, x, y)
    local g = sc.grille
    local NG = #g
    local ix = Clamp(floor((x / (2 * sc.R) + 0.5) * NG + 0.5), 0, NG)
    local iy = Clamp(floor((y / (2 * sc.R) + 0.5) * NG + 0.5), 0, NG)
    return g[iy][ix][1].z + 1.2
end
local function FissuresSol(a)
    local sc = a.sol
    local R = sc.R
    local Fs = {}
    local function Monde(q) local p = sc.C + sc.eu * q[1] + sc.ev * q[2] return Vector(p.x, p.y, ZGrille(sc, q[1], q[2])) end
    for i = 1, 11 do
        local an = (i / 11) * 2 * pi + (Hash(i * 1.7) - 0.5) * 0.45
        local r0 = R * (0.06 + 0.16 * Hash(i * 2.3))
        local r1 = R * (0.78 + 0.2 * Hash(i * 3.9))
        local pts = {}
        for k = 0, 9 do
            local u = k / 9
            local a2 = an + (Hash(i * 7.1 + k * 1.3) - 0.5) * 0.30
            local r = r0 + (r1 - r0) * u
            pts[#pts + 1] = { cos(a2) * r, sin(a2) * r }
        end
        Fs[#Fs + 1] = { pts = pts, d = Hash(i * 5.5) * 0.30, l = 0.65 + 0.45 * Hash(i * 9.2), lg = 1 }
        if Hash(i * 4.4) > 0.35 then                                     -- branche
            local kb = 3 + floor(Hash(i * 6.6) * 4)
            local p0 = pts[kb]
            local ab = an + ((Hash(i * 8.8) > 0.5) and 1 or -1) * (0.55 + 0.4 * Hash(i))
            local lb = R * (0.14 + 0.18 * Hash(i * 2.2))
            local bp = { p0 }
            for k = 1, 4 do
                local aa = ab + (Hash(i * 3 + k) - 0.5) * 0.5
                bp[#bp + 1] = { p0[1] + cos(aa) * lb * k / 4, p0[2] + sin(aa) * lb * k / 4 }
            end
            Fs[#Fs + 1] = { pts = bp, d = 0.25 + Hash(i * 5.5) * 0.3 + (kb / 9) * 0.4, l = 0.45, lg = 0.7 }
        end
    end
    for _, f in ipairs(Fs) do
        f.W = {}
        for k, q in ipairs(f.pts) do f.W[k] = Monde(q) end
    end
    return Fs
end
-- fissures lumineuses (F.TL.fissure -> F.TL.eclate) : elles partent du centre et gagnent la couronne
function F.FissuresSceau(a, t)
    if not a.lib or not a.sol then return end
    local tl = t - a.lib.t
    local TL = F.TL
    if tl < TL.fissure or tl > TL.eclate + 0.05 then return end
    a.fissSol = a.fissSol or FissuresSol(a)
    local w = a.G.w
    local pu = 0.75 + 0.25 * sin(tl * 37)
    render.SetMaterial(MAT.faisceau)
    for pass = 1, 2 do
        for _, f in ipairs(a.fissSol) do
            local sp = Clamp((TL.eclate - TL.fissure) / 1.4, 0.06, 1)          -- V2 : fenêtre courte, tout s'allume d'un coup
            local g = Lisse(L(TL.fissure + f.d * sp, TL.fissure + (f.d + f.l) * sp, tl))
            if g > 0.01 then
                local W = f.W
                local nseg = #W - 1
                local lim = g * nseg
                local nb = floor(lim) + 1
                local fr = lim - floor(lim)
                local cnt = min(nb + 1, #W)
                render.StartBeam(cnt)
                for k = 1, cnt do
                    local p = W[k]
                    if k == cnt and k > nb then p = W[k - 1] + (W[k] - W[k - 1]) * fr end
                    if pass == 1 then render.AddBeam(p, w * 4.6 * f.lg, k / cnt, Color(255 * 0.6 * pu, 160 * 0.6 * pu, 50 * 0.6 * pu, 255))
                    else render.AddBeam(p, w * 1.35 * f.lg, k / cnt, Color(255 * pu, 236 * pu, 190 * pu, 255)) end
                end
                render.EndBeam()
            end
        end
    end
end
-- le sceau ÉCLATE (F.TL.eclate) : plaques d'or qui sautent et retombent, éclair, anneaux, poussière
function F.EclatSceau(a, t)
    local sc = a.sol
    if not sc or a.sceauEclate then return end
    a.sceauEclate = true
    local IMc = MeshesCasse()
    a.morceaux = a.morceaux or {}
    local R = sc.R
    for i = 1, 96 do
        local r = R * sqrt(math.Rand(0.02, 0.96))
        local an = math.Rand(0, 2 * pi)
        local x, y = cos(an) * r, sin(an) * r
        local p = sc.C + sc.eu * x + sc.ev * y
        p.z = ZGrille(sc, x, y) + 2
        local out = sc.eu * cos(an) + sc.ev * sin(an)
        local v = out * (math.Rand(260, 900) * (0.4 + r / R)) + Z * math.Rand(500, 1300)
        a.morceaux[#a.morceaux + 1] = { p = p, v = v, ang = Angle(math.Rand(-20, 20), math.Rand(0, 360), math.Rand(-20, 20)),
            vr = Angle(math.Rand(-500, 500), math.Rand(-300, 300), math.Rand(-500, 500)), sc = R * math.Rand(0.035, 0.075),
            t0 = CurTime(), vie = math.Rand(1.1, 1.9), im = IMc.sceau[1 + i % #IMc.sceau] }
    end
    local G, w = a.G, a.G.w
    if a.em then
        local cc = a.Cc or a.biju:GetPos()
        local o = Vector(cc.x, cc.y, G.sol)
        for i = 1, 44 do
            local ang = i / 44 * 2 * pi
            local d = Vector(cos(ang), sin(ang), 0)
            local pp = a.em:Add(P_FUMEE, o + d * (a.rc or G.H * 0.45) * (0.6 + 0.35 * Hash(i + 2)) + Z * w)
            if pp then                                                   -- c4 : plus pâle, plus lente (elle passait devant la caméra : bijū « sombre »)
                pp:SetVelocity(d * (G.H * 1.5) + Z * 50)
                pp:SetDieTime(1.7)
                pp:SetStartAlpha(80) pp:SetEndAlpha(0)
                pp:SetStartSize(w * 3.0) pp:SetEndSize(w * 9)
                pp:SetColor(196, 184, 156)
                pp:SetAirResistance(130)
                pp:SetRoll(Hash(i) * 6) pp:SetRollDelta(Hash(i + 9) - 0.5)
            end
        end
        Etincelle(a, Vector(cc.x, cc.y, G.sol + w * 2), Color(255, 214, 120), w * 2.2, 30, 30)
    end
end

-- ------------------------------------------------------------------ 30/11 LIBÉRATION : le CRI (Toshi : « faut vraiment que le bijou
-- crie ... une onde de choc » puis « nan le crie c au tours de lui ... il leve la tete en regardant la caméra et il crie »).
-- Il LÈVE LA TÊTE vers le ciel (os du cou et de la tête, PoseLib), gueule grande ouverte, et l'ONDE part TOUT AUTOUR DE LUI (360°) :
-- anneaux horizontaux concentriques centrés sur lui (à hauteur du corps et au sol) + 2 dômes qui gonflent. Vrai 3D : intérieur qui
-- RÉFRACTE l'image (shader Refract), bord net blanc-bleu additif ; au sol la poussière et les débris sont soufflés tout autour.
-- C'est cette onde qui projette le lanceur et fait reculer l'hôte (serveur, même vitesse F.VitesseOnde).
MAT.cri_refr = CreateMaterial("arkfj_cri_refr3", "Refract", { ["$normalmap"] = "effects/strider_bulge_normal", ["$refractamount"] = "0.10",
    ["$refracttint"] = "[1 1 1.04]", ["$nocull"] = "1", ["$bluramount"] = "0", ["$forcerefract"] = "1" })
MAT.cri_air = CreateMaterial("arkfj_cri_air3", "Refract", { ["$normalmap"] = "sprites/heatwave", ["$refractamount"] = "0.06",
    ["$nocull"] = "1", ["$bluramount"] = "1", ["$forcerefract"] = "1",
    Proxies = { AnimatedTexture = { animatedtexturevar = "$normalmap", animatedtextureframenumvar = "$bumpframe", animatedtextureframerate = "30" } } })
MAT.cri_bord = CreateMaterial("arkfj_cri_bord3", "UnlitGeneric", { ["$basetexture"] = "ark_fuinjutsu/blanc", ["$additive"] = "1",
    ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1", ["$nofog"] = "1" })
local NSEG = 64
local COUL_CRI = Color(200, 230, 255)
-- les ondes : { départ (s après F.TL.cri), forme (« anneau » / « dome »), hauteur (part de H), vitesse (part de V) }
F.ONDES_CRI = {
    { 0.00, "dome", 0, 0.85 },
    { 0.04, "anneau", 0.02, 1.00 },
    { 0.10, "anneau", 0.40, 0.95 },
    { 0.20, "anneau", 0.04, 1.00 },
    { 0.30, "dome", 0, 0.80 },
    { 0.34, "anneau", 0.25, 0.92 },
    { 0.48, "anneau", 0.03, 1.00 },
}
-- anneau horizontal (centre c, rayon extérieur r, largeur bw) : réfraction sur la bande, bord extérieur net
-- 08/12 (optimisation du cri) : cosinus / sinus des angles calculés une fois, sommets construits en place dans un vecteur de travail
-- (mesh.Position copie le point), plus de table par sommet : mêmes valeurs au bit près, mêmes appels de rendu
F._opt.TrigCri = function(N)
    local O = F._opt
    O.trig = O.trig or {}
    local x = O.trig[N]
    if not x then
        x = { c = {}, s = {} }
        for i = 0, N do local an = 2 * pi * i / N x.c[i], x.s[i] = cos(an), sin(an) end
        O.trig[N] = x
    end
    return x.c, x.s
end
local function Anneau(c, r, bw, kA)
    render.UpdateRefractTexture()
    MAT.cri_refr:SetFloat("$refractamount", 0.12 * kA)
    render.SetMaterial(MAT.cri_refr)
    local ri = max(1, r - bw)
    local CS, SN = F._opt.TrigCri(NSEG)
    local VM = F._opt.VM
    local vSU, vAdd = VM.SetUnpacked, VM.Add
    local q = F._opt.q1
    local mPos, mTex, mCol, mAdv = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
    mesh.Begin(MATERIAL_QUADS, NSEG)
    for i = 0, NSEG - 1 do
        local c1, s1, c2, s2 = CS[i], SN[i], CS[i + 1], SN[i + 1]
        -- c + Vector(cos(a) * rr, sin(a) * rr, 0) ; texture 0,5 + f * cos(a)
        vSU(q, c1 * ri, s1 * ri, 0) vAdd(q, c) mPos(q) mTex(0, 0.5 + 0.28 * c1, 0.5 + 0.28 * s1) mCol(255, 255, 255, 255) mAdv()
        vSU(q, c1 * r, s1 * r, 0) vAdd(q, c) mPos(q) mTex(0, 0.5 + 0.5 * c1, 0.5 + 0.5 * s1) mCol(255, 255, 255, 255) mAdv()
        vSU(q, c2 * r, s2 * r, 0) vAdd(q, c) mPos(q) mTex(0, 0.5 + 0.5 * c2, 0.5 + 0.5 * s2) mCol(255, 255, 255, 255) mAdv()
        vSU(q, c2 * ri, s2 * ri, 0) vAdd(q, c) mPos(q) mTex(0, 0.5 + 0.28 * c2, 0.5 + 0.28 * s2) mCol(255, 255, 255, 255) mAdv()
    end
    mesh.End()
    render.SetMaterial(MAT.cri_bord)
    for _, b in ipairs({ { r - bw * 0.35, r, 0.0, 1.0 }, { r, r + bw * 0.12, 1.0, 0.0 }, { ri, r - bw * 0.35, 0.0, 0.25 } }) do
        local r1, r2 = b[1], b[2]
        local g1, g2 = b[3] * kA, b[4] * kA
        local ar, ag, ab = COUL_CRI.r * g1, COUL_CRI.g * g1, COUL_CRI.b * g1
        local br, bg, bb = COUL_CRI.r * g2, COUL_CRI.g * g2, COUL_CRI.b * g2
        mesh.Begin(MATERIAL_QUADS, NSEG)
        for i = 0, NSEG - 1 do
            local c1, s1, c2, s2 = CS[i], SN[i], CS[i + 1], SN[i + 1]
            vSU(q, c1 * r1, s1 * r1, 0) vAdd(q, c) mPos(q) mTex(0, 0.5, 0.5) mCol(ar, ag, ab, 255) mAdv()
            vSU(q, c1 * r2, s1 * r2, 0) vAdd(q, c) mPos(q) mTex(0, 0.5, 0.5) mCol(br, bg, bb, 255) mAdv()
            vSU(q, c2 * r2, s2 * r2, 0) vAdd(q, c) mPos(q) mTex(0, 0.5, 0.5) mCol(br, bg, bb, 255) mAdv()
            vSU(q, c2 * r1, s2 * r1, 0) vAdd(q, c) mPos(q) mTex(0, 0.5, 0.5) mCol(ar, ag, ab, 255) mAdv()
        end
        mesh.End()
    end
end
-- dôme (demi-sphère posée au sol, centre c, rayon rho) : tout l'intérieur réfracte, le bord s'allume vers le sol (silhouette)
local NTH = 8
local function Dome(c, rho, kA)
    -- 08/12 : c + Vector(cos(ph) * sin(th), sin(ph) * sin(th), cos(th)) * rho, en place (mêmes produits, même ordre)
    local O = F._opt
    local CP, SP = O.TrigCri(40)
    local D = O.dome
    if not D then
        D = { st = {}, ct = {}, sb = {}, cb = {} }
        for j = 0, NTH do local th = (pi / 2) * j / NTH D.st[j], D.ct[j] = sin(th), cos(th) end
        for j = 0, 3 do local th = math.rad(62 + j * 9) D.sb[j], D.cb[j] = sin(th), cos(th) end
        O.dome = D
    end
    local VM = O.VM
    local vSU, vMul, vAdd = VM.SetUnpacked, VM.Mul, VM.Add
    local q = O.q1
    local mPos, mTex, mCol, mAdv = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
    render.UpdateRefractTexture()
    MAT.cri_refr:SetFloat("$refractamount", 0.09 * kA)
    render.SetMaterial(MAT.cri_refr)
    mesh.Begin(MATERIAL_QUADS, NTH * 40)
    local ST, CT = D.st, D.ct
    for j = 0, NTH - 1 do
        local st1, ct1, st2, ct2 = ST[j], CT[j], ST[j + 1], CT[j + 1]
        local f1, f2 = 0.5 * j / NTH, 0.5 * (j + 1) / NTH
        for i = 0, 39 do
            local cp1, sp1, cp2, sp2 = CP[i], SP[i], CP[i + 1], SP[i + 1]
            vSU(q, cp1 * st1, sp1 * st1, ct1) vMul(q, rho) vAdd(q, c) mPos(q) mTex(0, 0.5 + f1 * cp1, 0.5 + f1 * sp1) mCol(255, 255, 255, 255) mAdv()
            vSU(q, cp1 * st2, sp1 * st2, ct2) vMul(q, rho) vAdd(q, c) mPos(q) mTex(0, 0.5 + f2 * cp1, 0.5 + f2 * sp1) mCol(255, 255, 255, 255) mAdv()
            vSU(q, cp2 * st2, sp2 * st2, ct2) vMul(q, rho) vAdd(q, c) mPos(q) mTex(0, 0.5 + f2 * cp2, 0.5 + f2 * sp2) mCol(255, 255, 255, 255) mAdv()
            vSU(q, cp2 * st1, sp2 * st1, ct1) vMul(q, rho) vAdd(q, c) mPos(q) mTex(0, 0.5 + f1 * cp2, 0.5 + f1 * sp2) mCol(255, 255, 255, 255) mAdv()
        end
    end
    mesh.End()
    render.SetMaterial(MAT.cri_bord)
    mesh.Begin(MATERIAL_QUADS, 3 * 40)
    local SB, CB = D.sb, D.cb
    for j = 0, 2 do
        local st1, ct1, st2, ct2 = SB[j], CB[j], SB[j + 1], CB[j + 1]
        local g1, g2 = (j / 3) ^ 1.5 * kA * 0.85, ((j + 1) / 3) ^ 1.5 * kA * 0.85
        local ar, ag, ab = COUL_CRI.r * g1, COUL_CRI.g * g1, COUL_CRI.b * g1
        local br, bg, bb = COUL_CRI.r * g2, COUL_CRI.g * g2, COUL_CRI.b * g2
        for i = 0, 39 do
            local cp1, sp1, cp2, sp2 = CP[i], SP[i], CP[i + 1], SP[i + 1]
            vSU(q, cp1 * st1, sp1 * st1, ct1) vMul(q, rho) vAdd(q, c) mPos(q) mTex(0, 0.5, 0.5) mCol(ar, ag, ab, 255) mAdv()
            vSU(q, cp1 * st2, sp1 * st2, ct2) vMul(q, rho) vAdd(q, c) mPos(q) mTex(0, 0.5, 0.5) mCol(br, bg, bb, 255) mAdv()
            vSU(q, cp2 * st2, sp2 * st2, ct2) vMul(q, rho) vAdd(q, c) mPos(q) mTex(0, 0.5, 0.5) mCol(br, bg, bb, 255) mAdv()
            vSU(q, cp2 * st1, sp2 * st1, ct1) vMul(q, rho) vAdd(q, c) mPos(q) mTex(0, 0.5, 0.5) mCol(ar, ag, ab, 255) mAdv()
        end
    end
    mesh.End()
end
-- V2 : anneaux qui sortent de la GUEULE (perpendiculaires à la direction de la gueule, ils s'éloignent et s'élargissent) : ce que voit
-- le très gros plan sur la gueule ; réfraction + bord blanc-bleu
F.ONDES_BOUCHE = { 0.00, 0.10, 0.20, 0.30, 0.42, 0.56 }
local function AnneauOriente(c, n, r, bw, kA)
    local u = n:Cross(Z)
    if u:LengthSqr() < 1e-3 then u = Vector(1, 0, 0) end
    u:Normalize()
    local v = n:Cross(u)
    v:Normalize()
    -- 08/12 : c + (u * cos(an) + v * sin(an)) * rr ; la direction de chaque angle est calculée une fois par anneau (mêmes opérations)
    local O = F._opt
    local CS, SN = O.TrigCri(48)
    local VM = O.VM
    local vSet, vMul, vAdd = VM.Set, VM.Mul, VM.Add
    local Dir = O.dirAO
    if not Dir then Dir = {} for i = 0, 48 do Dir[i] = Vector() end O.dirAO = Dir end
    local q = O.q1
    for i = 0, 48 do
        local d = Dir[i]
        vSet(d, u) vMul(d, CS[i]) vSet(q, v) vMul(q, SN[i]) vAdd(d, q)
    end
    local mPos, mTex, mCol, mAdv = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
    local ri = max(1, r - bw)
    render.UpdateRefractTexture()
    MAT.cri_refr:SetFloat("$refractamount", 0.14 * kA)
    render.SetMaterial(MAT.cri_refr)
    mesh.Begin(MATERIAL_QUADS, 48)
    for i = 0, 47 do
        local d1, d2 = Dir[i], Dir[i + 1]
        local c1, s1, c2, s2 = CS[i], SN[i], CS[i + 1], SN[i + 1]
        vSet(q, d1) vMul(q, ri) vAdd(q, c) mPos(q) mTex(0, 0.5 + 0.25 * c1, 0.5 + 0.25 * s1) mCol(255, 255, 255, 255) mAdv()
        vSet(q, d1) vMul(q, r) vAdd(q, c) mPos(q) mTex(0, 0.5 + 0.5 * c1, 0.5 + 0.5 * s1) mCol(255, 255, 255, 255) mAdv()
        vSet(q, d2) vMul(q, r) vAdd(q, c) mPos(q) mTex(0, 0.5 + 0.5 * c2, 0.5 + 0.5 * s2) mCol(255, 255, 255, 255) mAdv()
        vSet(q, d2) vMul(q, ri) vAdd(q, c) mPos(q) mTex(0, 0.5 + 0.25 * c2, 0.5 + 0.25 * s2) mCol(255, 255, 255, 255) mAdv()
    end
    mesh.End()
    render.SetMaterial(MAT.cri_bord)
    for _, b in ipairs({ { r - bw * 0.35, r, 0.0, 1.0 }, { r, r + bw * 0.15, 1.0, 0.0 } }) do
        local r1, r2 = b[1], b[2]
        local g1, g2 = b[3] * kA, b[4] * kA
        local ar, ag, ab = COUL_CRI.r * g1, COUL_CRI.g * g1, COUL_CRI.b * g1
        local br, bg, bb = COUL_CRI.r * g2, COUL_CRI.g * g2, COUL_CRI.b * g2
        mesh.Begin(MATERIAL_QUADS, 48)
        for i = 0, 47 do
            local d1, d2 = Dir[i], Dir[i + 1]
            vSet(q, d1) vMul(q, r1) vAdd(q, c) mPos(q) mTex(0, 0.5, 0.5) mCol(ar, ag, ab, 255) mAdv()
            vSet(q, d1) vMul(q, r2) vAdd(q, c) mPos(q) mTex(0, 0.5, 0.5) mCol(br, bg, bb, 255) mAdv()
            vSet(q, d2) vMul(q, r2) vAdd(q, c) mPos(q) mTex(0, 0.5, 0.5) mCol(br, bg, bb, 255) mAdv()
            vSet(q, d2) vMul(q, r1) vAdd(q, c) mPos(q) mTex(0, 0.5, 0.5) mCol(ar, ag, ab, 255) mAdv()
        end
        mesh.End()
    end
end
-- au sol, tout autour : poussière et débris soufflés quand le front passe
local function SolCri(a, o, r)
    if not a.em then return end
    local G, w = a.G, a.G.w
    local pas = G.H * 0.30
    o.solR = o.solR or G.H * 0.25
    local n0 = 0
    while o.solR < r and n0 < 2 do
        n0 = n0 + 1
        local rr = o.solR
        o.solR = o.solR + pas
        local n = Clamp(floor(2 * pi * rr / (G.H * 0.55)), 8, 28)
        for i = 1, n do
            local an = (i + Hash(rr + i) * 0.6) / n * 2 * pi
            local d = Vector(cos(an), sin(an), 0)
            local base = o.c + d * rr
            local tr = util.TraceLine({ start = base + Z * G.H, endpos = base - Z * G.H * 2, mask = MASK_SOLID_BRUSHONLY })
            if tr.Hit then
                local pp = a.em:Add(P_FUMEE, tr.HitPos + Z * w * 0.6)
                if pp then
                    pp:SetVelocity(d * (G.H * (1.5 + 0.5 * Hash(rr * 0.3 + i))) + Z * (G.H * 0.22))
                    pp:SetDieTime(1.2 + Hash(rr * 0.7 + i) * 0.5)
                    pp:SetStartAlpha(95) pp:SetEndAlpha(0)
                    pp:SetStartSize(w * 2.4) pp:SetEndSize(w * 7.5)
                    pp:SetColor(194, 182, 152)
                    pp:SetAirResistance(150)
                    pp:SetRoll(Hash(rr + i * 3) * 6) pp:SetRollDelta(Hash(rr + i) - 0.5)
                end
                if i % 2 == 0 then
                    local pe = a.em:Add(P_ECLAT, tr.HitPos + Z * w * 0.3)
                    if pe then
                        pe:SetVelocity(d * (G.H * 1.3) + Z * (G.H * (0.45 + 0.4 * Hash(rr * 1.3 + i))))
                        pe:SetDieTime(1.0)
                        pe:SetStartAlpha(255) pe:SetEndAlpha(0)
                        local s = w * (0.25 + Hash(rr + i * 7) * 0.35)
                        pe:SetStartSize(s) pe:SetEndSize(s)
                        pe:SetGravity(Z * -1500)
                        pe:SetCollide(true) pe:SetBounce(0.2)
                        pe:SetColor(104, 112, 70)
                        pe:SetRoll(Hash(i) * 6) pe:SetRollDelta((Hash(i + 1) - 0.5) * 12)
                    end
                end
            end
        end
    end
end
-- le cri, chaque image (passe translucide)
function F.DessinerCri(a, t)
    if not a.lib then return end
    local TL = F.TL
    local tl = t - a.lib.t
    if tl < TL.cri - 0.3 or tl > TL.cri + 0.6 + TL.vie_onde + 0.6 then return end
    local G = a.G
    local V = F.VitesseOnde(G.H)
    a.lib.ondes = a.lib.ondes or {}
    for i, def in ipairs(F.ONDES_CRI) do
        local te = TL.cri + def[1]
        if tl >= te and not a.lib.ondes[i] then
            local c = a.biju:GetPos()
            a.lib.ondes[i] = { c = Vector(c.x, c.y, G.sol + 2 + G.H * def[3]), t = a.lib.t + te, forme = def[2], v = V * def[4] }
        end
        local o = a.lib.ondes[i]
        if o then
            local age = t - o.t
            if age >= 0 and age < TL.vie_onde then
                local r = G.H * 0.30 + o.v * age
                local kA = (1 - Lisse(Clamp((age - TL.vie_onde * 0.45) / (TL.vie_onde * 0.55), 0, 1))) * Lisse(Clamp(age / 0.05, 0, 1))
                if o.forme == "dome" then                          -- c6 : la caméra dans le dôme : il s'efface (voile blanc qui cachait tout)
                    local de = EyePos():Distance(o.c)
                    if de < r * 1.05 then kA = kA * Clamp((de - r * 0.55) / (r * 0.5), 0.12, 1) end
                    Dome(o.c, r, kA)
                else
                    Anneau(o.c, r, max(G.w * 3, r * 0.13), kA)
                    if o.c.z < G.sol + G.H * 0.1 then SolCri(a, o, r) end
                end
            end
        end
    end
    -- V2 : anneaux de la GUEULE
    a.lib.ob = a.lib.ob or {}
    for i, d0 in ipairs(F.ONDES_BOUCHE) do
        local te = TL.cri + d0
        if tl >= te and not a.lib.ob[i] then
            local p, d = F.Bouche(a.biju, G)
            if p and d then a.lib.ob[i] = { p = Vector(p), d = Vector(d), t = a.lib.t + te } else a.lib.ob[i] = { vide = true } end
        end
        local o = a.lib.ob[i]
        if o and not o.vide then
            local age = t - o.t
            if age >= 0 and age < 0.6 then
                local r = G.H * (0.05 + 0.95 * age)
                local kA = (1 - Lisse(Clamp((age - 0.25) / 0.35, 0, 1))) * Lisse(Clamp(age / 0.04, 0, 1))
                AnneauOriente(o.p + o.d * (G.H * 0.8 * age), o.d, r, max(G.w * 1.5, r * 0.2), kA)
            end
        end
    end
    -- l'air tremble au-dessus de la gueule levée pendant le cri, lueur blanc-bleu au fond de la gueule
    local kc = Lisse(L(TL.cri - 0.05, TL.cri + 0.12, tl)) * (1 - Lisse(L(TL.cri + 1.6, TL.cri + 2.3, tl)))
    if kc > 0.01 then
        local p, d = F.Bouche(a.biju, G)
        p, d = p or a.gueule, d or Z
        if p then
            local n = EyePos() - p
            n:Normalize()
            render.UpdateRefractTexture()
            MAT.cri_air:SetFloat("$refractamount", 0.07 * kc)
            render.SetMaterial(MAT.cri_air)
            local s = G.H * (0.55 + 0.1 * sin(tl * 23))
            render.DrawQuadEasy(p + d * (G.H * 0.22), n, s, s, color_white, (tl * 90) % 360)
            render.DrawQuadEasy(p + d * (G.H * 0.50), n, s * 1.3, s * 1.3, color_white, (-(tl * 70)) % 360)
            render.SetMaterial(MAT.lueur)
            render.DrawSprite(p, G.H * 0.28 * kc, G.H * 0.28 * kc, Color(170, 215, 255, 200 * kc))
        end
    end
end


-- ------------------------------------------------------------------ 30/11 POST-PROCESS (Toshi : « oublie pas les post process »)
-- Module commun ARK_POSTFX (D:\ss_postfx\addon\ark_postfx_local) réutilisé : profils fj_* ci-dessous, déclenchés CÔTÉ CLIENT au bon
-- instant du scellement (effet local, atténué avec la distance par le module, durée bornée). Plus une ABERRATION CHROMATIQUE locale
-- (absente du module) : brèves impulsions radiales, atténuées avec la distance. Rien n'est actif hors de ces instants.
local function PFX()
    local P = ARK_POSTFX
    if not (P and P.DefinirProfil and P.Declencher) then return end
    if F.PFX_OK then return P end
    F.PFX_OK = true
    -- le CRI : flash bleuté, grosse secousse, coup de zoom, flou radial, désaturation légère, vignette qui se resserre,
    -- ondulations d'écran qui partent du bijū (onde du module), poussière à l'écran
    P.DefinirProfil("fj_cri", { rayon = 3400, anti_doublon = 3, duree_max = 4.5, couleur_defaut = { 160, 205, 255 },
        pilote = { secousse = 0.6, zoom = 0.6 },
        pistes = {
            -- V2 : pulsations à chaque anneau (zoom, flou radial), lignes de vitesse, flash au 2e souffle, ondes de distorsion de la gueule
            { "zoom", t = 0.04, monte = 0.03, tenue = 0.03, descente = 0.18, force = 0.05 },
            { "zoom", t = 0.20, monte = 0.03, tenue = 0.03, descente = 0.18, force = 0.045 },
            { "zoom", t = 0.34, monte = 0.03, tenue = 0.03, descente = 0.18, force = 0.04 },
            { "radial", t = 0.10, monte = 0.02, tenue = 0.05, descente = 0.2, force = 0.06 },
            { "radial", t = 0.30, monte = 0.02, tenue = 0.05, descente = 0.2, force = 0.06 },
            { "lignes", t = 0, monte = 0.03, tenue = 0.5, descente = 0.3, force = 1.3 },
            { "flash", t = 0.30, monte = 0.02, tenue = 0.03, descente = 0.25, alpha = 0.18, couleur = { 190, 225, 255 } },
            { "onde", t = 0.0, duree = 0.7, rayon = 700, force = 0.09, hauteur = 0, vertical = true },
            { "onde", t = 0.16, duree = 0.7, rayon = 800, force = 0.08, hauteur = 0, vertical = true },
            { "onde", t = 0.32, duree = 0.7, rayon = 900, force = 0.07, hauteur = 0, vertical = true },
            { "flash", t = 0, monte = 0.02, tenue = 0.05, descente = 0.4, alpha = 0.26, couleur = { 170, 212, 255 } },
            { "secousse", t = 0, monte = 0, tenue = 0.8, descente = 1.4, amp = 0.04, freq = 14, roulis = 1.6, coup = 0.035 },
            { "zoom", t = 0, monte = 0.06, tenue = 0.14, descente = 0.9, force = 0.07 },
            { "radial", t = 0, monte = 0.04, tenue = 0.5, descente = 0.8, force = 0.05 },
            { "etal", t = 0.05, monte = 0.35, tenue = 1.3, descente = 0.8, sat = -0.22, contraste = 0.12, lum = 0.02, mul = { 0.9, 0.96, 1 }, mul_force = 0.3 },
            { "bloom", t = 0, monte = 0.05, tenue = 0.4, descente = 0.8, force = 0.5 },
            { "vignette", t = 0, monte = 0.30, tenue = 1.2, descente = 0.8, force = 0.7 },
            { "poussiere", t = 0.12, duree = 1.8, n = 30, eclats = 0.3 },
            { "onde", t = 0.04, duree = 1.1, rayon = 1600, force = 0.06, hauteur = 0 },
            { "onde", t = 0.20, duree = 1.0, rayon = 1200, force = 0.045, hauteur = 280 },
            { "onde", t = 0.34, duree = 0.9, rayon = 900, force = 0.035, hauteur = 140, vertical = true },
        } })
    -- le sceau ÉCLATE : flash doré, éblouissement, secousse moyenne, coup de netteté
    P.DefinirProfil("fj_eclat_sceau", { rayon = 3400, anti_doublon = 2, duree_max = 2.5, couleur_defaut = { 255, 200, 100 },
        pistes = {                                                     -- V2 : tout pète d'un coup
            { "flash", t = 0, monte = 0.015, tenue = 0.04, descente = 0.3, alpha = 0.26, couleur = { 255, 222, 150 } },
            { "secousse", t = 0, monte = 0, tenue = 0.25, descente = 1.0, amp = 0.035, freq = 13, roulis = 1.4, coup = 0.04 },
            { "zoom", t = 0, monte = 0.04, tenue = 0.06, descente = 0.5, force = 0.06 },
            { "radial", t = 0, monte = 0.02, tenue = 0.1, descente = 0.4, force = 0.05 },
            { "lignes", t = 0, monte = 0.02, tenue = 0.2, descente = 0.25, force = 1.1 },
            { "bloom", t = 0, monte = 0.03, tenue = 0.15, descente = 0.45, force = 0.45 },          -- d2 : le voile cachait l'action
            { "nettete", t = 0, monte = 0.02, tenue = 0.08, descente = 0.3, force = 0.8 },
            { "poussiere", t = 0.02, duree = 1.2, n = 24, eclats = 0.5 },
        } })
    -- une chaîne CASSE : petit flash doré, éblouissement bref sur les éclats
    P.DefinirProfil("fj_casse", { rayon = 2800, anti_doublon = 0.06, duree_max = 0.8, leger = true, max_actifs = 4,
        pistes = {
            { "flash", t = 0, monte = 0.01, tenue = 0.02, descente = 0.18, alpha = 0.09, couleur = { 255, 214, 120 } },
            { "bloom", t = 0, monte = 0.02, tenue = 0.06, descente = 0.3, force = 0.45 },
        } })
    -- une SALVE : vignette et léger flou radial qui montent pendant le martelage (2,2 s)
    P.DefinirProfil("fj_salve", { rayon = 2800, anti_doublon = 0.5, duree_max = 3, leger = true,
        pistes = {
            { "vignette", t = 0, monte = 2.0, tenue = 0.1, descente = 0.5, force = 0.32 },
            { "radial", t = 0, monte = 2.0, tenue = 0.05, descente = 0.4, force = 0.018 },
        } })
    -- fin de salve (gagnée ou perdue) : petit coup de zoom et de secousse (+ aberration locale)
    P.DefinirProfil("fj_salve_fin", { rayon = 2800, anti_doublon = 0.5, duree_max = 1, leger = true,
        pistes = {
            { "zoom", t = 0, monte = 0.04, tenue = 0.05, descente = 0.4, force = 0.03 },
            { "secousse", t = 0, monte = 0, tenue = 0.08, descente = 0.5, amp = 0.007, freq = 10, roulis = 0.3, coup = 0.008 },
        } })
    return P
end
function F.Declencher(nom, pos, a, rayon)
    local P = PFX()
    if not P then return end
    pcall(P.Declencher, nom, pos, rayon or (a.G and a.G.H * 4) or 3000, IsValid(a.biju) and a.biju or nil)
end

-- aberration chromatique locale : impulsions { t0, force, durée } ; rouge agrandi, bleu un peu moins (frange radiale)
F.ABER = F.ABER or {}
function F.Aberration(a, force, duree)
    local d = 1
    if IsValid(a.biju) and a.G then d = Clamp(1 - (EyePos():Distance(a.biju:GetPos()) - a.G.H * 2) / (a.G.H * 7), 0, 1) end
    if d <= 0 then return end
    F.ABER[#F.ABER + 1] = { CurTime(), force * d, duree or 0.35 }
end
local MAT_FB = CreateMaterial("arkfj_aberr_fb", "UnlitGeneric", { ["$basetexture"] = "_rt_FullFrameFB", ["$ignorez"] = "1",
    ["$vertexcolor"] = "1", ["$vertexalpha"] = "1" })
hook.Add("RenderScreenspaceEffects", "ArkFuinjutsu_Aberration", function()
    if #F.ABER == 0 then return end
    local now, k = CurTime(), 0
    local i = 1
    while i <= #F.ABER do
        local p = F.ABER[i]
        local u = (now - p[1]) / p[3]
        if u >= 1 or u < -0.5 then table.remove(F.ABER, i)
        else
            if u >= 0 then k = k + p[2] * (u < 0.15 and u / 0.15 or (1 - (u - 0.15) / 0.85) ^ 1.5) end
            i = i + 1
        end
    end
    if k < 0.003 then return end
    k = min(k, 1.4)
    local W, Hh = ScrW(), ScrH()
    local s = 0.010 * k
    render.UpdateScreenEffectTexture()
    cam.Start2D()
    for _, c in ipairs({ { 1, 2.0 }, { 3, 0.7 } }) do                 -- canal 1 = rouge (agrandi), 3 = bleu (un peu moins)
        local sc = s * c[2]
        render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD)
        surface.SetDrawColor(c[1] == 1 and 0 or 255, 255, c[1] == 3 and 0 or 255, 255)
        surface.DrawRect(0, 0, W, Hh)
        render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD)
        surface.SetMaterial(MAT_FB)
        surface.SetDrawColor(c[1] == 1 and 255 or 0, 0, c[1] == 3 and 255 or 0, 255)
        surface.DrawTexturedRect(-W * sc * 0.5, -Hh * sc * 0.5, W * (1 + sc), Hh * (1 + sc))
    end
    render.OverrideBlend(false)
    cam.End2D()
end)

-- déclencheurs (une fois chacun, d'après le temps du scellement) : salves, fins de salve, sceau éclaté, cri et ses anneaux
function F.PostFX(a, t)
    if not (a.G and IsValid(a.biju)) then return end
    a.pfx = a.pfx or {}
    local X = a.pfx
    local pos = a.biju:GetPos() + Z * a.G.H * 0.4
    local cl = a.cl
    for i, s in ipairs(F.SALVES) do
        if t >= s.deb and t < s.deb + 0.5 and not X["s" .. i] and not (a.lib and a.lib.t < s.deb) then
            X["s" .. i] = true
            if cl and cl.ouvert then F.Declencher("fj_salve", pos, a) end
        end
        if cl and cl.res and cl.res[i] and t >= s.fin and t < s.fin + 0.6 and not X["f" .. i] then
            X["f" .. i] = true
            F.Declencher("fj_salve_fin", pos, a)
            F.Aberration(a, cl.res[i] == "B" and 0.9 or 0.6, 0.35)
        end
    end
    if a.lib then
        local tl = t - a.lib.t
        local TL = F.TL
        if tl >= TL.eclate and tl < TL.eclate + 0.5 and not X.eclat then
            X.eclat = true
            F.Declencher("fj_eclat_sceau", pos, a)
            F.Aberration(a, 1.3, 0.5)
        end
        if tl >= TL.cri and tl < TL.cri + 0.5 and not X.cri then
            X.cri = true
            F.Declencher("fj_cri", a.gueule or pos, a, a.G.H * 5)          -- V2 : ondes de distorsion depuis la gueule
        end
        for j, def in ipairs(F.ONDES_CRI or {}) do                         -- l'aberration pulse avec chaque anneau du cri
            if tl >= TL.cri + def[1] and tl < TL.cri + def[1] + 0.4 and not X["o" .. j] then
                X["o" .. j] = true
                F.Aberration(a, def[2] == "dome" and 1.1 or 0.75, 0.42)
            end
        end
    end
end

-- ------------------------------------------------------------------ rendu par image
local LISTE = {}
local MDL_CHAINE, MDL_POINTE, NB_MDL = "models/ark_fuinjutsu/chaine_kongo.mdl", "models/ark_fuinjutsu/chaine_pointe.mdl", 100
-- 08/12 (optimisation) : modèles des chaînes chargés avec le fichier (avant : au 1er ClientsideModel, quand les chaînes jaillissent)
util.PrecacheModel(MDL_CHAINE)
util.PrecacheModel(MDL_POINTE)
local function OsChaine(ent, nb)
    local L, off, n = ent.arkfj_liste, ent.arkfj_off or 0, ent.arkfj_n or 0
    if not L then return end
    ent.arkfj_os = ent.arkfj_os or {}
    ent.arkfj_m = ent.arkfj_m or Matrix()
    local M = ent.arkfj_m
    local dernier = (n > 0 and L[math.min(n, off + NB_MDL)]) or nil
    -- 08/12 (optimisation) : vecteurs d'échelle réutilisés (Scale lit le vecteur aussitôt) : plus 100 Vector par tranche et par image
    local O = F._opt
    local ech = O.ech
    if not ech then ech = Vector() O.ech = ech end
    local mini = O.mini
    if not mini then mini = Vector(0.001, 0.001, 0.001) O.mini = mini end
    for i = 0, NB_MDL - 1 do
        local id = ent.arkfj_os[i]
        if id == nil then id = ent:LookupBone(string.format("m%03d", i)) or false ent.arkfj_os[i] = id end
        if id then
            M:Identity()
            local q = (off + i + 1 <= n) and L[off + i + 1]
            if q then
                M:Translate(q[1])
                M:Rotate(q[2])
                local k = q[3] / 16
                ech:SetUnpacked(k, k, k)
                M:Scale(ech)
            else
                M:Translate(dernier and dernier[1] or ent:GetPos())
                M:Scale(mini)
            end
            ent:SetBoneMatrix(id, M)
        end
    end
end
local function ModeleChaine()
    local cs = ClientsideModel(MDL_CHAINE, RENDERGROUP_OPAQUE)
    if not IsValid(cs) then return end
    cs:SetNoDraw(true)
    cs:SetRenderBounds(Vector(-8000, -8000, -8000), Vector(8000, 8000, 8000))
    cs:AddCallback("BuildBonePositions", OsChaine)
    return cs
end
-- ARK_KIRI_RENDU : la passe qui rend la salle du ciel de Kiri (ark_cycle_map.lua, « ark_kiri_ciel ») ; rien a y dessiner
-- (06/12 nuit : sinon tout le scellement est calcule et dessine deux fois par image a Kiri)
hook.Add("PostDrawOpaqueRenderables", "ArkFuinjutsu_Chaines", function(depth, sky, ciel3d)
    if ciel3d or (sky and render.GetRenderTarget()) or depth or ARK_KIRI_RENDU then return end
    local O = F._opt
    if O.aPrecreer then                       -- 08/12 : annonce des mudras reçue : cible / matériau de l'âme, morceaux de chaîne cassée
        O.aPrecreer = nil
        O.PrecreerAme()
        O.MeshesCasse()
    end
    if not next(F.ACT) then return end
    for biju, a in pairs(F.ACT) do
        -- 06/12 : une préparation qui échoue n'est plus refaite à chaque image (console inondée, analyse lourde) : 2 s entre deux
        -- essais, l'erreur écrite une fois
        if IsValid(biju) and not a.G and (a.prepEchec or 0) <= CurTime() then
            local ok, err = pcall(Preparer, a)
            if not ok then
                if a.em then a.em:Finish() a.em = nil end
                a.G, a.prepEchec = nil, CurTime() + 2
                if not a.prepNote then a.prepNote = true ErrorNoHalt("[fuinjutsu] preparation du bijū : " .. tostring(err) .. "\n") end
            end
        end
        if IsValid(biju) and a.G then
            local t = CurTime() - a.t0
            a.etincelles = a.etincelles or {}
            if t >= 0 and t < (a.Tg or T).chaines_fin + 1.4 then
                local lum = biju:GetPos() + Z * a.G.H * 0.5
                F.PlanCasses(a, t)                                     -- 30/11 : salves perdues / libération : chaînes qui cassent
                local dt = Clamp(FrameTime(), 0.001, 0.05)
                for _, ch in ipairs(a.ch) do
                    if t >= ch.td then
                        local m
                        if ch.cas then
                            F.SimCasse(a, ch, t, dt)
                            m = F.MaillonsCasse(a, ch, t, LISTE)
                        else
                            m = Maillons(a, ch, t, LISTE)
                        end
                        -- vrais maillons 3D (MDL Storm, 1 os par maillon) : une tranche de 100 maillons par dessin
                        ch.mdl = ch.mdl or {}
                        local nt = math.max(1, math.ceil(m / NB_MDL))
                        for k = 1, nt do
                            local cs = ch.mdl[k]
                            if not IsValid(cs) then cs = ModeleChaine() ch.mdl[k] = cs end
                            if a.gedo and IsValid(cs) and not cs.arkGedo and F.GEDO and F.GEDO.MAT_CHAINE then   -- 01/12 : violet
                                cs.arkGedo = true
                                cs:SetMaterial(F.GEDO.MAT_CHAINE)
                            end
                            if IsValid(cs) then
                                cs.arkfj_liste, cs.arkfj_off, cs.arkfj_n = LISTE, (k - 1) * NB_MDL, m
                                cs:SetPos(lum)
                                cs:InvalidateBoneCache()
                                cs:SetupBones()
                                cs:DrawModel()
                            end
                        end
                        if ch.tete and not ch.cas and ch.type ~= "gedo" then          -- 01/12 : pas de pointe pour la statue
                            local pt = ch.pointe
                            if not IsValid(pt) then
                                pt = ClientsideModel(MDL_POINTE, RENDERGROUP_OPAQUE)
                                if IsValid(pt) then pt:SetNoDraw(true) end
                                ch.pointe = pt
                            end
                            if IsValid(pt) then
                                pt:SetPos(ch.tete)
                                pt:SetAngles(ch.dir:AngleEx(ch.up))
                                pt:SetModelScale((ch.w or a.G.w) * 1.15 / 16, 0)
                                pt:SetupBones()
                                pt:DrawModel()
                            end
                        end
                        if not ch.jailli and ch.type == "sol" then
                            ch.jailli = true
                            Jaillir(a, ch.S, (ch.w or a.G.w) * 1.4)
                        end
                        if ch.E and ch.tete == nil and (ch.Lv or 0) >= (ch.Lt or 1) * 0.999 and not ch.plante then
                            ch.plante = true
                            Jaillir(a, ch.E, (ch.w or a.G.w) * 1.2)
                        end
                    end
                end
            end
            F.Morceaux(a)                                              -- maillons éclatés, éclats du sceau au sol
        end
    end
end)

local function Faisceau(P, cum, n, Lv, larg, col, pasPts)
    if Lv <= 1 or n < 2 then return end
    -- 08/12 (optimisation) : points du faisceau calculés en place dans des vecteurs gardés d'une image à l'autre (AddBeam copie le
    -- point aussitôt) : mêmes opérations, même ordre ; plus aucun Vector créé par point
    local O = F._opt
    local pts = O.fpts
    if not pts then pts = {} O.fpts = pts end
    local VM = O.VM
    local vSet, vMul, vAdd, vSub = VM.Set, VM.Mul, VM.Add, VM.Sub
    local np = 0
    local k = 1
    local s = 0
    local stepS = pasPts
    while s <= Lv do
        while k < n - 1 and cum[k + 1] < s do k = k + 1 end
        local seg = cum[k + 1] - cum[k]
        local f = seg > 0 and (s - cum[k]) / seg or 0
        np = np + 1
        local p = pts[np]
        if not p then p = Vector() pts[np] = p end
        vSet(p, P[k + 1]) vSub(p, P[k]) vMul(p, f) vAdd(p, P[k])          -- P[k] + (P[k + 1] - P[k]) * f
        s = s + stepS
    end
    if np < 2 then return end
    render.StartBeam(np)
    for i = 1, np do render.AddBeam(pts[i], larg, i / np, col) end
    render.EndBeam()
end

-- 16/12 (FPS) : les joueurs qui portent un sceau, cherches 10 fois par seconde ; avant, les deux crochets qui s'en servent
-- parcouraient tous les joueurs a chaque image, meme sans scellement. Le serveur pose ArkFJ_Sceau au debut du scellement, 20 s avant
-- le premier trait : rien ne commence plus tard. Meme ordre que player.GetAll ; l'etat est relu a chaque image par qui dessine.
-- Un joueur de plus ou de moins chez ce client refait la liste tout de suite. RealTime : CurTime peut reculer un peu chez le client.
local SCELLES, prochainSceau, nbSceau = {}, 0, 0
function F.Scelles()
    local rt, nb = RealTime(), player.GetCount()
    if rt < prochainSceau and nb == nbSceau then return SCELLES end
    prochainSceau, nbSceau = rt + 0.1, nb
    local now = CurTime()
    local n, duree = 0, T.encre + T.encre_tient + T.encre_efface + 0.1 - T.entree
    for _, p in player.Iterator() do                        -- 19/12/2026 : meme ordre que GetAll, sans copie
        local te = p:GetNWFloat("ArkFJ_Sceau", 0)
        if te > 0 and now - te < duree then n = n + 1 SCELLES[n] = p end
    end
    for i = #SCELLES, n + 1, -1 do SCELLES[i] = nil end
    return SCELLES
end

hook.Add("PostDrawTranslucentRenderables", "ArkFuinjutsu_Lueurs", function(depth, sky)
    if sky or depth or ARK_KIRI_RENDU then return end
    local now = CurTime()
    for biju, a in pairs(F.ACT) do
        if IsValid(biju) and a.G then
            local t = now - a.t0
            DessinerSceauSol(a, t)
            local G, w, c = a.G, a.G.w, a.couleur
            -- 30/11 LIBÉRATION : fissures lumineuses, puis le sceau éclate (onde de choc)
            local tlib = a.lib and (t - a.lib.t)
            if tlib then
                if not a.gedo then F.FissuresSceau(a, t) end                -- (V4 statue : pas de sceau d'hôte au sol à faire éclater)
                if tlib >= F.TL.eclate and not a.gedo then F.EclatSceau(a, t) end
                local te = a.lib.t + F.TL.eclate
                if t >= te and t < te + 1.2 then
                    local R = max(G.H * 2.6, (a.rc or 0) * 3.0)
                    AnneauSol(a, t, te, R, Color(255, 200, 100), 1.0)
                    AnneauSol(a, t, te + 0.05, R * 0.8, c, 0.9)
                    AnneauSol(a, t, te + 0.12, R * 0.55, Color(255, 170, 70), 0.7)
                    local kf = 1 - L(te, te + 0.3, t)
                    if kf > 0 then
                        render.SetMaterial(MAT.lueur)
                        local cc = a.Cc or biju:GetPos()
                        render.DrawSprite(Vector(cc.x, cc.y, G.sol + G.H * 0.06), G.H * 1.7 * kf, G.H * 1.7 * kf, Color(255, 200, 110, 170 * kf))
                    end
                end
                F.LueursMorceaux(a)
                F.DessinerCri(a, t)                                    -- 30/11 : le CRI (ondes de choc de la gueule)
            elseif a.morceaux or a.flashs then
                F.LueursMorceaux(a)
            end
            local H = (a.gedo and F.GEDO and F.GEDO.CHAINE and F.GEDO.CHAINE.halo) or F.CHAINE.halo     -- 01/12 : violet (statue)
            -- halos des chaînes (le chemin est recalculé : il dépend des os à cet instant)
            if t >= 0 and t < (a.Tg or T).chaines_fin + 1.3 then
                local flash = exp(-max(0, t - T.tension) * 4) * (t >= T.tension and 1 or 0)
                local dis = T.retrait and 1 or (1 - L(T.chaines_fin, T.chaines_fin + 1.2, t))
                if tlib then dis = dis * (1 - Lisse(L(F.TL.eclate - 0.05, F.TL.eclate + 0.3, tlib))) end
                local tensC = 0                                       -- V5c : il tire : chaînes et ancres s'embrasent
                if F.Clash and t > T.plaque then local _, _, x = F.Clash(t, a) tensC = x or 0 end
                render.SetMaterial(MAT.faisceau)
                for _, ch in ipairs(a.ch) do
                    if ch.cas then
                        F.HaloCasse(a, ch, t)                           -- 30/11 : morceaux de chaîne cassée
                    elseif t >= ch.td and ch.Lv and not (t > T.tension and ch.an and ch.an.quoi == "queue") then
                        if ch.fix and (a.Tg or T).retrait and t >= (a.Tg or T).retrait then
                            if (ch.LvR or 0) > (ch.w or w) then
                                Faisceau(ch.fix.P, ch.fix.cum, ch.fix.n, ch.LvR, (ch.w or w) * 2.3, Col(H, 0.40), (ch.w or w) * 1.2)
                            end
                        else
                            local n = Chemin(a, ch, t)
                            Faisceau(a.P, a.cum, n, ch.Lv, (ch.w or w) * (2.3 + 1.8 * flash + 0.8 * tensC), Col(H, (0.40 + 0.45 * flash + 0.25 * tensC) * dis), (ch.w or w) * 1.2)
                        end
                    end
                end
                render.SetMaterial(MAT.lueur)
                for _, ch in ipairs(a.ch) do
                    local dis0 = dis
                    if ch.cas and ch.cas.t0 then dis = dis * (1 - L(ch.cas.t0 + 0.2, ch.cas.t0 + 1.6, t)) end   -- ancres d'une chaîne cassée : s'éteignent
                    if ch.tete then
                        render.DrawSprite(ch.tete, w * 7, w * 7, Col(H, 0.9))
                        render.DrawSprite(ch.tete, w * 2.5, w * 2.5, Color(255, 250, 230))
                    end
                    local fin_r = (a.Tg or T).retrait_fin or (a.Tg or T).chaines_fin
                    local function Rides(pt)                          -- V5c : rides lumineuses sous l'ancre (réf. 5)
                        if t < ch.td + 0.45 or t > fin_r then return end
                        local fr = 1 - L(fin_r - 0.6, fin_r, t)
                        render.SetMaterial(MAT.anneau)
                        for j = 0, 2 do
                            local ph = ((t + j * 0.47 + ch.ph) % 1.4) / 1.4
                            local s = w * (2.5 + 11 * ph)
                            render.DrawQuadEasy(pt + Z * 2.5, Z, s, s, Col(H, (0.55 + 0.4 * tensC) * (1 - ph) ^ 1.6 * fr * dis), 0)
                        end
                        render.SetMaterial(MAT.lueur)
                    end
                    if ch.type == "sol" and t >= ch.td and ch.S then
                        render.DrawQuadEasy(ch.S + Z * 2, Z, w * 6 * (1 + 0.8 * tensC), w * 6 * (1 + 0.8 * tensC), Col(H, (0.55 + 0.45 * tensC) * dis), 0)
                        Rides(ch.S)
                        local kj = L(ch.td, ch.td + 0.45, t)
                        if kj < 1 then
                            render.SetMaterial(MAT.anneau)
                            render.DrawQuadEasy(ch.S + Z * 3, Z, w * (3 + 14 * Sort(kj)), w * (3 + 14 * Sort(kj)), Col(H, (1 - kj) ^ 1.5), 0)
                            render.SetMaterial(MAT.lueur)
                            render.DrawSprite(ch.S + Z * w, w * 12 * (1 - kj), w * 12 * (1 - kj), Col(Color(255, 236, 180), (1 - kj) ^ 2))
                        end
                    end
                    if ch.plante and ch.E then
                        render.DrawQuadEasy(ch.E + Z * 2, Z, w * 6 * (1 + 0.8 * tensC), w * 6 * (1 + 0.8 * tensC), Col(H, (0.55 + 0.45 * tensC) * dis), 0)
                        Rides(ch.E)
                        ch.tPlante = ch.tPlante or t
                        local kp = L(ch.tPlante, ch.tPlante + 0.4, t)
                        if kp < 1 then
                            render.SetMaterial(MAT.anneau)
                            render.DrawQuadEasy(ch.E + Z * 3, Z, w * (2 + 10 * Sort(kp)), w * (2 + 10 * Sort(kp)), Col(H, 0.8 * (1 - kp) ^ 1.5), 0)
                            render.SetMaterial(MAT.lueur)
                        end
                    end
                    dis = dis0
                end
                if flash > 0.01 then
                    for _, ch in ipairs(a.ch) do
                        local C = Ancre(G, ch.an)
                        render.DrawSprite(C, w * 14 * flash, w * 14 * flash, Col(H, flash))
                    end
                end
            end
            -- éclairs dorés au jaillissement / au plantage (0,22 s)
            if a.eclairs then
                render.SetMaterial(MAT.faisceau)
                for _, e in ipairs(a.eclairs) do
                    local age = now - e[2]
                    if age < 0.22 then
                        local k = 1 - age / 0.22
                        for j = 1, 3 do
                            local p0 = e[1] + Z * 2
                            render.StartBeam(6)
                            for q = 0, 5 do
                                local hq = q / 5
                                local jit = Vector(Hash(j * 31 + q * 7 + floor(now * 30)) - 0.5, Hash(j * 17 + q * 5 + floor(now * 30)) - 0.5, 0) * e[3] * 3 * hq
                                render.AddBeam(p0 + Z * (e[3] * 9 * hq) + jit, e[3] * 1.2 * k, hq, Col(Color(255, 230, 150), k))
                            end
                            render.EndBeam()
                        end
                    end
                end
            end
            -- cratère et fissures là où les pointes sont plantées / sorties
            render.SetMaterial(MAT.fissure)
            for _, ch in ipairs(a.ch) do
                local cw = ch.w or w
                local kd = 1 - L(T.chaines_fin, T.chaines_fin + 1.2, t)
                if tlib then kd = kd * (1 - L(F.TL.eclate, F.TL.eclate + 0.4, tlib)) end
                if ch.type == "sol" and t >= ch.td and ch.S then render.DrawQuadEasy(ch.S + Z * 1.5, Z, cw * 9, cw * 9, Color(255, 255, 255, 230 * kd), ch.ph * 57) end
                if ch.plante and ch.E then render.DrawQuadEasy(ch.E + Z * 1.5, Z, cw * 8, cw * 8, Color(255, 255, 255, 230 * kd), ch.ph * 91) end
            end
            -- étincelles dorées le long des chaînes pendant qu'il se débat
            local agE = F.Agitation(t, a)
            if t > T.tension and t < (a.Tg or T).chaines_fin and a.em and (a.nEt or 0) < now and (t < (T.impact or T.tension) or agE > 0.08) then
                a.nEt = now + ((t < (T.impact or T.tension)) and 0.05 or 0.05 / agE)
                local ch = a.ch[1 + floor(math.Rand(0, #a.ch - 0.001))]
                if ch and ch.pMid and not ch.cas then Etincelle(a, ch.pMid + VectorRand() * (ch.w or w), Color(255, 214, 120), (ch.w or w) * 0.8, 3, 9) end
            end
            -- onde de choc au sol quand le bijū est plaqué
            local TI = T.impact or T.tension
            if t >= TI and t < TI + 1 and not a.gedo then                      -- (V4 statue : debout, pas d'écrasement au sol)
                local R = max(G.H * 2.3, (a.rc or 0) * 2.6)
                AnneauSol(a, t, TI, R, Color(255, 196, 96), 1.0)
                AnneauSol(a, t, TI + 0.06, R * 0.75, H, 0.8)
                AnneauSol(a, t, TI + 0.14, R * 0.5, Color(255, 170, 70), 0.6)
                if not a.poussiere2 and t > TI + 0.3 and a.em then
                    a.poussiere2 = true
                    local cc = a.Cc or biju:GetPos()
                    local o = Vector(cc.x, cc.y, G.sol)
                    for i = 1, 30 do
                        local ang = i / 30 * 2 * pi
                        local d = Vector(cos(ang), sin(ang), 0)
                        local pp = a.em:Add(P_FUMEE, o + d * (a.rc or G.Rf or G.H * 0.4) * 0.8 + Z * w)
                        if pp then
                            pp:SetVelocity(d * (G.H * 1.4) + Z * 60)
                            pp:SetDieTime(1.8)
                            pp:SetStartAlpha(140) pp:SetEndAlpha(0)
                            pp:SetStartSize(w * 4) pp:SetEndSize(w * 12)
                            pp:SetColor(165, 148, 120)
                            pp:SetAirResistance(120)
                            pp:SetRoll(Hash(i) * 6) pp:SetRollDelta(Hash(i + 4) - 0.5)
                        end
                    end
                end
                if not a.etTension and a.em then
                    a.etTension = true
                    for _, ch in ipairs(a.ch) do if ch.pMid then Etincelle(a, ch.pMid, Color(255, 220, 130), (ch.w or w) * 1.1, 10, 14) end end
                end
                if not a.poussiere then
                    a.poussiere = true
                    local cc = a.Cc or biju:GetPos()
                    local o = Vector(cc.x, cc.y, G.sol)
                    for i = 1, 40 do
                        local ang = i / 40 * 2 * pi
                        local d = Vector(cos(ang), sin(ang), 0)
                        local p = a.em and a.em:Add(P_FUMEE, o + d * (a.rc or G.H * 0.45) * (0.55 + 0.3 * Hash(i + 2)) + Z * w)
                        if p then
                            p:SetVelocity(d * (G.H * 2.2) + Z * 40)
                            p:SetDieTime(1.6)
                            p:SetStartAlpha(120) p:SetEndAlpha(0)
                            p:SetStartSize(w * 3) p:SetEndSize(w * 9)
                            p:SetColor(158, 140, 116)
                            p:SetAirResistance(140)
                            p:SetRoll(Hash(i) * 6) p:SetRollDelta(Hash(i + 9) - 0.5)
                        end
                    end
                end
            end
            -- gueule : point et direction (pour l'âme et les caméras)
            local g = F.PointGueule(biju)
            if g then
                a.gueule = g
                local av = Rot(Vector(G.avant.x, G.avant.y, 0), Z, a.lacetCourant or 0)
                local d = av + Z * 0.35
                d:Normalize()
                a.dirGueule = d
                a.avantCourant = av
            end
            local gb, db = F.Bouche(biju, G)                  -- ÂME V2 : la VRAIE bouche (avant de la mâchoire)
            if gb then a.gueule, a.dirGueule = gb, db end
            if a.gedo and F.GEDO and F.GEDO.Bouche then                  -- 01/12 : l'âme va TOUT DROIT dans la bouche de la statue
                local ve, vn = F.GEDO.Bouche(a)
                if ve then a.ventre, a.ventre_n = ve, vn end
            elseif IsValid(a.hote) then
                local ve, vn = F.Ventre(a.hote)
                a.ventre, a.ventre_n = ve, vn
            end
            -- ÂME (étape 2) : filet qui sort de la gueule, amas qui se forme, flotte, puis part vers l'hôte (un seul champ, un shader)
            if ARK_FJ_TEST_TETE and t < T.gueule - 0.2 and a.gueule and IsValid(a.hote) then   -- banc : la tête seule, face puis profil
                local dh_ = a.hote:GetPos() - a.gueule
                dh_.z = 0
                dh_:Normalize()
                local cote_ = dh_:Cross(Z)
                local Pt = (a.gueule + a.hote:GetPos()) * 0.5 + Z * (G.H * 0.85)
                a.testTete = Pt
                local face = t < (T.gueule - 1.25)
                local fwt = face and cote_ or dh_
                F.TeteChakra(a, Pt - fwt * (G.H * 0.05) - Z * (G.H * 0.10), fwt, 0.50, t, false)
            end
            if t >= T.ame and t <= T.entree + 0.05 and not (tlib and tlib > F.TL.ravale + 0.05) and not a.gedo then
                F.DessinerCourant4(a, t)                     -- V4 : ruban DROIT bouche -> ventre (clash en salves, aspiré)
                F.LueurAme(a, t)                             -- b3 : lueur dans la même passe (elle se voit dans l'image)
            end
            -- ÂME V2 : flash bleu à la bouche quand le torrent jaillit
            local kfl = 0
            for i, s in ipairs(F.SALVES or {}) do
                kfl = max(kfl, (i == 1 and 1 or 0.6) * Lisse(L(s.deb - 0.04, s.deb + 0.03, t)) * (1 - Lisse(L(s.deb + 0.08, s.deb + 0.40, t))))
            end
            if tlib then                                               -- 30/11 : l'âme ravalée d'un coup : éclair bleu dans la gueule
                kfl = max(kfl, Lisse(L(F.TL.ravale - 0.08, F.TL.ravale, tlib)) * (1 - Lisse(L(F.TL.ravale + 0.05, F.TL.ravale + 0.35, tlib))))
            end
            if kfl > 0.01 and a.gueule and not a.gedo then                       -- (V4 statue : pas d'âme, pas d'éclair bleu)
                render.SetMaterial(MAT.lueur)
                render.DrawSprite(a.gueule, G.H * 1.8 * kfl, G.H * 1.8 * kfl, Color(70, 150, 255, 255 * kfl))
                render.DrawSprite(a.gueule, G.H * 0.5 * kfl, G.H * 0.5 * kfl, Color(150, 210, 255, 200 * kfl))
                cam.Start2D()                                -- flash bleu court et franc sur tout l'écran
                surface.SetDrawColor(50, 120, 255, 150 * kfl)
                surface.DrawRect(0, 0, ScrW(), ScrH())
                cam.End2D()
            end
            -- tourbillon qui entre dans le ventre, éclair
            if a.ventre and not a.lib and not a.gedo then
                local ve, vn = a.ventre, a.ventre_n
                local rt = vn:Cross(Z)
                rt:Normalize()
                local up = rt:Cross(vn)
                local kv = L(T.entree - 0.65, T.entree - 0.1, t) * (1 - L(T.entree + 0.05, T.entree + 0.35, t))
                if kv > 0 then
                    render.SetMaterial(MAT.lueur)
                    for i = 1, 30 do
                        local ph = i / 30
                        local fr = (ph + t * 1.9) % 1
                        local r = 46 * (1 - fr) ^ 1.3
                        local an = 2 * pi * (ph * 3 + t * 2.6)
                        local p = ve + vn * (r * 0.5 + 1) + (rt * cos(an) + up * sin(an)) * r
                        render.DrawSprite(p, 2 + 5 * (1 - fr), 2 + 5 * (1 - fr), Col(c, kv))
                    end
                end
                local kfe = L(T.entree - 0.03, T.entree, t) * (1 - L(T.entree + 0.04, T.entree + 0.16, t))
                if kfe > 0.01 and EyePos():Distance(ve) < 900 then     -- relecture : flash net (3-4 images) avant le 1er trait
                    cam.Start2D()
                    surface.SetDrawColor(190, 225, 255, 200 * kfe)
                    surface.DrawRect(0, 0, ScrW(), ScrH())
                    cam.End2D()
                end
                local kf = L(T.entree - 0.05, T.entree, t) * (1 - L(T.entree, T.entree + 0.5, t))
                if kf > 0 then
                    render.SetMaterial(MAT.lueur)
                    render.DrawSprite(ve + vn * 4, 46 * kf, 46 * kf, Col(c, 0.7 * kf))
                    render.DrawSprite(ve + vn * 4, 14 * kf, 14 * kf, Col(Color(255, 255, 255), 0.8 * kf))
                end
                local ks = L(T.entree - 0.04, T.entree + 0.55, t)
                if ks > 0 and ks < 1 then
                    render.SetMaterial(MAT.sceau_flou)
                    local tl = 18 + 22 * Sort(ks)               -- 30/11 : plus petit (anneaux fantômes autour de l'hôte au gros plan)
                    render.DrawQuadEasy(ve + vn * 4, vn, tl, tl, Col(c, (1 - ks) ^ 1.3), -90 * ks)
                    render.SetMaterial(MAT.sceau_lueur)
                    render.DrawQuadEasy(ve + vn * 4.5, vn, tl * 0.8, tl * 0.8, Col(Color(255, 255, 255), 0.8 * (1 - ks) ^ 2), -90 * ks)
                end
                if t >= T.entree and t < T.entree + 0.8 and IsValid(a.hote) then
                    local k = L(T.entree, T.entree + 0.75, t)
                    render.SetMaterial(MAT.anneau)
                    render.DrawQuadEasy(Sol(a.hote:GetPos()) + Z * 3, Z, 260 * Sort(k), 260 * Sort(k), Col(c, 0.6 * (1 - k) ^ 1.5), 0)
                end
            end
            -- étincelles des maillons dissous, chakra qui s'échappe du corps qui s'efface
            if a.etincelles and #a.etincelles > 0 then
                for _, p in ipairs(a.etincelles) do Etincelle(a, p, H, w, 1, 4) end
                a.etincelles = {}
            end
            if T.petrif and t >= T.petrif and t < T.biju_fin + 0.1 and not a.lib and not a.gedo then
                if a.ext or t >= T.petrif then F.StatueAxe(biju, a, G) end
                F.StatueParticules(biju, a, G, t)
                local kf = Lisse(L(T.fissure, T.effondre + 0.2, t)) * (1 - Lisse(L(T.effondre + 0.3, T.effondre + 1.6, t)))
                if kf > 0.01 then                                     -- V4c : la lueur dorée des fissures se voit
                    render.SetMaterial(MAT.lueur)
                    for i, h in ipairs(G.hb) do
                        if Hash(i * 3.7) < 0.55 then
                            local cpos, _, r = HitboxMonde(biju, h)
                            if cpos then
                                local fl = kf * (0.6 + 0.4 * sin(t * 7 + i))
                                render.DrawSprite(cpos, (r or G.H * 0.1) * 2.2, (r or G.H * 0.1) * 2.2, Color(255, 170, 60, 110 * fl))
                            end
                        end
                    end
                end
            end
            if not T.petrif and t > T.efface_biju and t < T.biju_fin and a.em and (a.nDis or 0) < now then
                a.nDis = now + 0.02
                local h = G.hb[1 + floor(math.Rand(0, #G.hb - 0.001))]
                local cpos = h and HitboxMonde(biju, h) or (biju:GetPos() + Z * G.H * 0.5)
                if cpos then
                    local p = a.em:Add(P_ETINCELLE, cpos + VectorRand() * G.H * 0.12)
                    if p then
                        p:SetVelocity(VectorRand() * 30 + Z * math.Rand(60, 160))
                        p:SetDieTime(math.Rand(0.8, 1.4))
                        p:SetStartAlpha(220) p:SetEndAlpha(0)
                        p:SetStartSize(w * math.Rand(0.8, 1.8)) p:SetEndSize(0)
                        p:SetColor(c.r, c.g, c.b)
                        p:SetAirResistance(30)
                    end
                end
            end
        end
    end
    -- sceaux
    for _, p in ipairs(F.Scelles()) do
        local te = IsValid(p) and p:GetNWFloat("ArkFJ_Sceau", 0) or 0
        if te > 0 then
            local t = now - te + T.entree
            if t >= T.sceau and t < T.encre + T.encre_tient + T.encre_efface + 0.1 then
                DessinerSceau(p, t, F.CouleurModele(p:GetNWString("ArkFJ_Biju", "")))
            end
        end
    end
end)

-- lumières dynamiques
hook.Add("Think", "ArkFuinjutsu", function()
    local now = CurTime()
    for biju, a in pairs(F.ACT) do
        local t = now - a.t0
        if not IsValid(biju) or t > (a.Tg or T).fin + 0.6 or (a.lib and t > a.lib.t + F.TL.fin + (a.gedo and 2.4 or 0)) then   -- (V4 statue : on voit son pof)
            F.Nettoyer(biju)
        elseif a.G then
            F.MajClash(a, t, Clamp(FrameTime(), 0.001, 0.1))                -- 30/11 : duel lissé (rapport, âme, tension, résistance)
            F.PostFX(a, t)                                                  -- 30/11 : post-process (salves, sceau éclaté, cri)
            local G = a.G
            local TI = T.impact or T.tension
            local flash = t >= TI and exp(-(t - TI) * 3) or 0
            local tlib = a.lib and (t - a.lib.t)
            if tlib then flash = max(flash, tlib >= F.TL.eclate and 1.0 * exp(-(tlib - F.TL.eclate) * 5) or 0.5) end
            local dl = DynamicLight(biju:EntIndex() + 4000)
            if dl and t > 0 and t < (a.Tg or T).chaines_fin then
                dl.pos = biju:GetPos() + Z * G.H * 0.5
                dl.r, dl.g, dl.b = 255, 190, 90
                dl.brightness = (tlib and (1 - L(F.TL.eclate, F.TL.eclate + 1.2, tlib)) or 1) + 2.2 * flash
                dl.decay = 1000
                dl.size = G.H * 2.6
                dl.dietime = now + 0.1
            end
            local pa = a.ameCentre or a.gueule
            -- ÂME V2 : lumière bleue à la bouche pendant le torrent (forte au jaillissement)
            if a.gueule and t >= T.ame and t < T.entree + 0.8 and not (tlib and tlib > F.TL.ravale + 0.3) and not a.gedo then
                local d3 = DynamicLight(biju:EntIndex() + 4200)
                if d3 then
                    d3.pos = a.gueule + (a.dirGueule or Z) * 40
                    d3.r, d3.g, d3.b = 90, 170, 255
                    d3.brightness = 1.5 + 5 * (1 - Lisse(L(T.ame, T.ame + 0.6, t)))
                    d3.decay = 2000
                    d3.size = G.H * 1.1
                    d3.dietime = now + 0.1
                end
            end
            if pa and t >= T.ame and t < T.entree - 0.35 and not (tlib and tlib > F.TL.ravale) and not a.gedo then
                local d2 = DynamicLight(biju:EntIndex() + 4100)
                if d2 then
                    local c = a.couleur
                    d2.pos = pa
                    d2.r, d2.g, d2.b = 90, 170, 255
                    d2.brightness = 2.5
                    d2.decay = 1500
                    d2.size = G.H * 0.9
                    d2.dietime = now + 0.1
                end
            end
        end
    end
end)

-- âme V2 (b3) : LUEUR dans la même passe que le ruban : redessiné en blanc dans une cible réduite, flouté, ajouté en 2D (deux fois)
local RT_AME4, M_AME_L4
-- 08/12 (optimisation) : cible et matériau de la lueur créés dès l'annonce des mudras (ArkFuinjutsuCine, phase légère) au lieu de la
-- 1re image de l'âme (t = 9,8 s, phase la plus chargée) ; à défaut (pas d'annonce reçue), à la 1re image comme avant ; mêmes réglages
F._opt.PrecreerAme = function()
    RT_AME4 = RT_AME4 or GetRenderTarget("arkfj_ame_lueur4", math.floor(ScrW() / 4), math.floor(ScrH() / 4))
    M_AME_L4 = M_AME_L4 or CreateMaterial("arkfj_ame_lueur_add5", "UnlitGeneric", { ["$basetexture"] = RT_AME4:GetName(), ["$additive"] = "1",
                                                                                  ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
                                                                                  ["$color"] = "[0.35 0.65 1.0]" })
end
function F.LueurAme(a, t)
    if not M_AME_L4 then F._opt.PrecreerAme() end
    local vs = render.GetViewSetup()
    render.PushRenderTarget(RT_AME4)
    render.Clear(0, 0, 0, 255, true, true)
    cam.Start3D(vs.origin, vs.angles, vs.fov)
    local ok, err = pcall(F.DessinerCourant4, a, t, true)
    cam.End3D()
    render.PopRenderTarget()
    if not ok and not F.ErrLueur then F.ErrLueur = true print("[fuinjutsu] lueur ame " .. tostring(err)) end
    render.BlurRenderTarget(RT_AME4, 5, 5, 2)
    M_AME_L4:SetTexture("$basetexture", RT_AME4)
    local k = Clamp(0.55 + 0.65 * Energie(t), 0, 1)
    cam.Start2D()
    surface.SetMaterial(M_AME_L4)
    surface.SetDrawColor(110 * k, 190 * k, 255 * k, 255)
    for _ = 1, 10 do surface.DrawTexturedRect(0, 0, ScrW(), ScrH()) end         -- b5 : halo bleu plus fort ; V3 : 6 passes ; V3b : 8 ; 30/11 : 10
    cam.End2D()
    if not F.LueurVue then F.LueurVue = true print("[fuinjutsu] lueur ame : passe active") end
end
-- (ancienne lueur dans RenderScreenspaceEffects : coupée, elle ne se voyait pas dans le banc)
-- 19/12/2026 : son crochet ne faisait plus que « do return end » a chaque image ; retire (b3 : remplacee par F.LueurAme
-- dans la passe du ruban). Le corps est dans l'historique git du fichier.
hook.Remove("RenderScreenspaceEffects", "ArkFuinjutsu_LueurAme")

-- secousse de caméra (harnais de film, caméra libre)
function F.Secousse()
    local now = CurTime()
    local v = Vector()
    for _, a in pairs(F.ACT) do
        if a.G then
            local t = now - a.t0
            local amp = 0
            local TI = T.impact or T.tension
            if T.resiste and t > T.resiste and t < T.tension then amp = amp + a.G.H * 0.0022 end
            if t > T.tension then amp = amp + a.G.H * 0.006 * exp(-(t - T.tension) * 6.0) end
            if t > TI then amp = amp + a.G.H * 0.032 * exp(-(t - TI) * 3.5) end
            if t > T.entree and not a.lib and not a.gedo then amp = amp + 2.2 * exp(-(t - T.entree) * 6) end
            if a.lib then                                               -- 30/11 LIBÉRATION : il force, puis l'onde de choc
                local tl = t - a.lib.t
                if tl < F.TL.eclate then amp = amp + a.G.H * 0.0035 end
                if tl > F.TL.eclate then amp = amp + a.G.H * 0.025 * exp(-(tl - F.TL.eclate) * 3.0) end
                if tl > F.TL.cri then amp = amp + a.G.H * 0.035 * exp(-(tl - F.TL.cri) * 1.6) end      -- le CRI
            end
            if amp > 0.01 then v = v + Vector(sin(now * 71), sin(now * 53 + 1), sin(now * 67 + 2)) * amp end
        end
    end
    return v
end

-- ambiance (29/11 V2) : la lumière baisse un peu, couleurs un peu éteintes, bloom léger sur les lueurs, près d'un scellement
hook.Add("RenderScreenspaceEffects", "ArkFuinjutsu_Ambiance", function()
    -- 19/12/2026 : sans scellement ni sceau, rien a assombrir : on sort avant EyePos (un Vector par image chez chaque client)
    local scelles = F.Scelles()
    if next(F.ACT) == nil and #scelles == 0 then return end
    local kmax = 0
    local vue = EyePos()
    local now = CurTime()
    for biju, a in pairs(F.ACT) do
        if IsValid(biju) and a.G and vue:Distance(biju:GetPos()) < a.G.H * 8 then
            local t = now - a.t0
            local k = Lisse(L(-0.3, 0.8, t)) * (1 - Lisse(L((a.Tg or T).fin - 1.2, (a.Tg or T).fin, t)))
            if a.lib then k = k * (1 - Lisse(L(a.lib.t + F.TL.fin - 1.2, a.lib.t + F.TL.fin, t))) end
            kmax = max(kmax, k)
        end
    end
    for _, p in ipairs(scelles) do
        local te = IsValid(p) and p:GetNWFloat("ArkFJ_Sceau", 0) or 0
        if te > 0 and vue:Distance(p:GetPos()) < 600 then
            local t = now - te + T.entree
            kmax = max(kmax, 0.6 * (1 - Lisse(L(T.encre + 1, T.encre + 3, t))) * (t > T.entree - 1 and 1 or 0))
        end
    end
    if kmax <= 0.01 then return end
    DrawColorModify({
        ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0.01 * kmax,
        ["$pp_colour_brightness"] = -0.06 * kmax, ["$pp_colour_contrast"] = 1 + 0.12 * kmax, ["$pp_colour_colour"] = 1 - 0.28 * kmax,
        ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
    })
    -- (pas de bloom : il blanchissait le bijū)
end)

-- ------------------------------------------------------------------ 30/11 CLASH JOUABLE : barre de clash (HUD)
-- Au centre bas : « CLASH », salve n/3, barre or (sceau, le lanceur) contre bleu chakra (le bijū) dont la jonction pousse selon le
-- rapport d'appuis, 3 pastilles (gagnant de chaque salve), consigne « Martèle CLIC GAUCHE ». Pour le lanceur et le bijū joueur ;
-- le banc l'appelle lui-même (caméra de film, HUD coupé). Sobre : aplats, ombre portée, une seule lueur à la jonction.
local OR_H, BLEU_H = Color(255, 196, 84), Color(78, 156, 255)
local function Polices()
    if F.PolicesH == ScrH() then return end
    F.PolicesH = ScrH()
    local k = ScrH() / 1080
    surface.CreateFont("ArkFJ_Clash", { font = "Roboto", size = math.max(22, math.Round(72 * k)), weight = 900, antialias = true, extended = true })
    surface.CreateFont("ArkFJ_ClashM", { font = "Roboto", size = math.max(14, math.Round(34 * k)), weight = 800, antialias = true, extended = true })
    surface.CreateFont("ArkFJ_ClashS", { font = "Roboto", size = math.max(13, math.Round(27 * k)), weight = 800, antialias = true, extended = true })
end
local function Texte(txt, police, x, y, col, ax, al)
    draw.SimpleText(txt, police, x + 2, y + 2, Color(0, 0, 0, 170 * al), ax, TEXT_ALIGN_CENTER)
    draw.SimpleText(txt, police, x, y, Color(col.r, col.g, col.b, 255 * al), ax, TEXT_ALIGN_CENTER)
end
-- instant (temps du scellement) où le duel est joué, ou nil
local function Decision(a)
    if a.lib then return a.lib.t, "perdu" end
    local cl = a.cl
    if not (cl and cl.res) then return end
    local nL, nB = 0, 0
    for i, r in ipairs(cl.res) do
        if r == "L" then nL = nL + 1 else nB = nB + 1 end
        if nL >= 2 or (cl.issue == "gagne") then return F.SALVES[i].fin, "gagne" end
        if nB >= 2 then return F.SALVES[i].fin, "perdu" end
    end
end
function F.DessinerHUDClash(a)
    local cl = a and a.cl
    if not cl then return end
    local S = F.SALVES
    local t = CurTime() - a.t0
    local tD, issue = Decision(a)
    local al = Lisse(L(S[1].deb - 0.35, S[1].deb, t)) * (tD and (1 - Lisse(L(tD + 1.2, tD + 1.7, t))) or 1)
    if a.lib then al = al * (1 - Lisse(L(a.lib.t + F.TL.cri - 0.35, a.lib.t + F.TL.cri - 0.12, t))) end      -- V2 : le cri plein cadre
    if al <= 0.003 then return end
    Polices()
    local W, H = ScrW(), ScrH()
    local k = H / 1080
    local bw, bh = math.Round(870 * k), math.Round(34 * k)
    local cx, by = W * 0.5, math.Round(H * 0.79)
    local x0 = math.Round(cx - bw * 0.5)
    -- salve en cours (d'après le temps) et fenêtre ouverte
    local sv, ouvert = 0, false
    for i, s in ipairs(S) do if t >= s.deb - 0.05 then sv = i ouvert = t < s.fin and not cl.res[i] end end
    -- titre
    local titre, coulT = "CLASH", Color(255, 238, 200)
    if tD and t >= tD then
        if issue == "perdu" then titre, coulT = "LE BIJŪ SE LIBÈRE", BLEU_H else titre, coulT = "ÂME ARRACHÉE", OR_H end
    end
    local pz = 1
    if tD and t >= tD then pz = 1 + 0.12 * (1 - Lisse(L(tD, tD + 0.25, t))) end
    local m = Matrix()
    m:Translate(Vector(cx, by - 100 * k, 0))
    m:Scale(Vector(pz, pz, 1))
    m:Translate(Vector(-cx, -(by - 100 * k), 0))
    cam.PushModelMatrix(m, true)
    Texte(titre, "ArkFJ_Clash", cx, by - 100 * k, coulT, TEXT_ALIGN_CENTER, al)
    cam.PopModelMatrix()
    -- étiquettes au-dessus de la barre
    Texte("SCEAU", "ArkFJ_ClashS", x0, by - 32 * k, OR_H, TEXT_ALIGN_LEFT, al)
    Texte("BIJŪ", "ArkFJ_ClashS", x0 + bw, by - 32 * k, BLEU_H, TEXT_ALIGN_RIGHT, al)
    if sv > 0 then Texte("SALVE " .. sv .. "/" .. #S, "ArkFJ_ClashS", cx, by - 32 * k, Color(235, 235, 240), TEXT_ALIGN_CENTER, al) end
    -- barre : fond, or à gauche, bleu à droite, jonction lumineuse
    local p = Clamp(cl.p or 0.5, 0.04, 0.96)
    if tD and t >= tD then p = Lerp(Lisse(L(tD, tD + 0.4, t)), p, issue == "perdu" and 0 or 1) end
    local j = math.Round(x0 + bw * p)
    draw.RoundedBox(math.Round(bh * 0.5), x0 - 3, by - 3, bw + 6, bh + 6, Color(8, 8, 12, 190 * al))
    surface.SetDrawColor(OR_H.r, OR_H.g, OR_H.b, 255 * al)
    surface.DrawRect(x0, by, j - x0, bh)
    surface.SetDrawColor(BLEU_H.r, BLEU_H.g, BLEU_H.b, 255 * al)
    surface.DrawRect(j, by, x0 + bw - j, bh)
    surface.SetDrawColor(255, 255, 255, 46 * al)                         -- reflet sur la moitié haute
    surface.DrawRect(x0, by, bw, math.Round(bh * 0.42))
    surface.SetDrawColor(255, 255, 255, 90 * al)                         -- repère du milieu
    surface.DrawRect(math.Round(cx) - 1, by + bh - math.Round(6 * k), 2, math.Round(6 * k))
    local pu = ouvert and (0.75 + 0.25 * sin(CurTime() * 18)) or 0.6
    local jw = math.max(6, math.Round(9 * k))                           -- c3 : jonction épaisse
    for g = 3, 1, -1 do
        surface.SetDrawColor(255, 244, 214, 255 * al * pu / (g * 1.5))
        surface.DrawRect(j - jw * 0.5 - g * 5 * k, by - 9 * k - g * 2, jw + g * 10 * k, bh + 18 * k + g * 4)
    end
    surface.SetDrawColor(30, 22, 10, 220 * al)
    surface.DrawRect(j - jw * 0.5 - 2, by - math.Round(11 * k), jw + 4, bh + math.Round(22 * k))
    surface.SetDrawColor(255, 252, 240, 255 * al)
    surface.DrawRect(j - jw * 0.5, by - math.Round(10 * k), jw, bh + math.Round(20 * k))
    -- pastilles des salves
    local r = math.Round(12 * k)
    local ecart = math.Round(44 * k)
    for i = 1, #S do
        local x = math.Round(cx + (i - (#S + 1) * 0.5) * ecart)
        local y = math.Round(by + bh + 32 * k)
        local res = cl.res and cl.res[i]
        draw.RoundedBox(r + 2, x - r - 2, y - r - 2, 2 * r + 4, 2 * r + 4, Color(8, 8, 12, 200 * al))
        if res then
            local c = res == "L" and OR_H or BLEU_H
            local fl = 1 + 0.6 * (1 - Lisse(L(S[i].fin, S[i].fin + 0.35, t)))
            draw.RoundedBox(r, x - r, y - r, 2 * r, 2 * r, Color(min(255, c.r * fl), min(255, c.g * fl), min(255, c.b * fl), 255 * al))
        elseif i == sv and ouvert then
            local q = 0.5 + 0.5 * sin(CurTime() * 10)
            draw.RoundedBox(r, x - r, y - r, 2 * r, 2 * r, Color(255, 255, 255, (90 + 120 * q) * al))
            draw.RoundedBox(r - 3, x - r + 3, y - r + 3, 2 * r - 6, 2 * r - 6, Color(8, 8, 12, 230 * al))
        else
            draw.RoundedBox(r, x - r, y - r, 2 * r, 2 * r, Color(70, 70, 80, 200 * al))
            draw.RoundedBox(r - 3, x - r + 3, y - r + 3, 2 * r - 6, 2 * r - 6, Color(8, 8, 12, 230 * al))
        end
    end
    -- consigne / état
    local yC = by + bh + 74 * k
    local lp = LocalPlayer()
    local acteur = IsValid(lp) and (lp == a.ply or lp == a.biju or (IsValid(a.biju) and a.biju:GetNWEntity("ArkFJ_Porteur") == lp))
    if ouvert and acteur then
        Texte("Martèle CLIC GAUCHE", "ArkFJ_ClashM", cx, yC, Color(255, 255, 255), TEXT_ALIGN_CENTER, al * (0.7 + 0.3 * sin(CurTime() * 9)))
    elseif not (tD and t >= tD) and sv > 0 and cl.res[sv] then
        local g = cl.res[sv] == "L"
        Texte(g and "Salve au SCEAU" or "Salve au BIJŪ", "ArkFJ_ClashM", cx, yC, g and OR_H or BLEU_H, TEXT_ALIGN_CENTER, al)
    end
end
-- 30/11 CINÉMATIQUE COMMUNE : bandes noires fines + barre CLASH pour tous ceux qui regardent la cinématique (dessinées par-dessus
-- tout, HUD du jeu masqué) ; hors cinématique (coupée), le lanceur et le bijū joueur gardent la barre dans le HUD
function F.DessinerOverlayCine()
    local v = F.CineVue
    if not v or CurTime() - v.t > 0.2 then return end
    local c = v.c
    local W, H = ScrW(), ScrH()
    local t = c.a and (CurTime() - c.a.t0) or (CurTime() - c.pre.t - 2.4)
    local fin = c.a and (c.a.lib and (c.a.lib.t + F.TL.fin + 0.6 + (c.a.gedo and 2.2 or 0)) or ((c.a.Tg or F.T).fin + 0.4)) or 99
    local k = math.Clamp((t + 2.4) / 0.4, 0, 1) * math.Clamp((fin - t) / 0.5, 0, 1)
    local hb = math.Round(H * 0.045 * k)
    if hb > 0 then
        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawRect(0, 0, W, hb)
        surface.DrawRect(0, H - hb, W, hb)
    end
    if c.a and c.a.cl then F.DessinerHUDClash(c.a) end
end
hook.Add("DrawOverlay", "ArkFuinjutsu_Cine", function()
    if F.OVERLAY_EXTERNE then return end                             -- banc : dessiné dans l'image filmée
    F.DessinerOverlayCine()
end)
hook.Add("HUDPaint", "ArkFuinjutsu_Clash", function()
    if F.CineVue then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not next(F.ACT) then return end
    for biju, a in pairs(F.ACT) do
        if a.cl and (a.ply == lp or biju == lp or (IsValid(biju) and biju:GetNWEntity("ArkFJ_Porteur") == lp)) then F.DessinerHUDClash(a) end
    end
end)
-- la vue de tous les joueurs concernés
hook.Add("CalcView", "ArkFuinjutsu_Cine", function()
    if not next(F.ACT) and not next(F.PRE or {}) then F.CineVue = nil return end
    local v = F.VueCine and F.VueCine()
    if v then return v end
end)
-- HUD du jeu masqué pendant la cinématique (seul le chat reste)
local GARDE = { CHudChat = true }
hook.Add("HUDShouldDraw", "ArkFuinjutsu_Cine", function(nom)
    if F.CineVue and CurTime() - F.CineVue.t < 0.2 and not GARDE[nom] then return false end
end)
-- cinématique annoncée aux mudras ; interruption (lanceur mort, mudras annulés) : tout est rendu proprement
net.Receive("ArkFuinjutsuCine", function()
    local ply, biju, hote = net.ReadEntity(), net.ReadEntity(), net.ReadEntity()
    if not IsValid(biju) then return end
    F.PRE[biju] = { ply = ply, hote = hote, t = CurTime(), cine = F.NouvelEtatCine and F.NouvelEtatCine(ply, biju, CurTime()) }
    F._opt.aPrecreer = true               -- 08/12 (optimisation) : ressources créées à la prochaine passe de rendu (phase légère des mudras)
end)
net.Receive("ArkFuinjutsuStop", function()
    local biju = net.ReadEntity()
    if IsValid(biju) then
        F.PRE[biju] = nil
        if F.ACT[biju] then F.Nettoyer(biju) end
    else
        F.PRE = {}
    end
    F.CineVue = nil
end)


-- ------------------------------------------------------------------ V2 : TREMBLEMENT DE CAMÉRA (angle + position)
-- Toshi : « il y a pas de shake là ». util.ScreenShake ne secoue que la vue du joueur ; une caméra scriptée (cinématique, banc) doit
-- l'ajouter elle-même : F.SecousseCam() -> Angle, Vector. Fort et rapide à l'explosion et au cri (plus un coup à chaque anneau),
-- amorti, atténué avec la distance.
function F.SecousseCam()
    local now = CurTime()
    local A, P = Angle(0, 0, 0), Vector(0, 0, 0)
    for biju, a in pairs(F.ACT) do
        if a.G and a.lib and IsValid(biju) then
            local tl = now - a.t0 - a.lib.t
            local TL = F.TL
            local k = 0
            if tl > TL.eclate - 0.02 then k = k + 3.0 * exp(-max(0, tl - TL.eclate) * 3.2) end
            if tl > TL.cri - 0.02 then k = k + 2.6 * exp(-max(0, tl - TL.cri) * 1.1) end
            for _, def in ipairs(F.ONDES_CRI or {}) do
                local u = tl - TL.cri - def[1]
                if u > 0 and u < 0.6 then k = k + 1.3 * exp(-u * 9) end
            end
            if k > 0.01 then
                local d = EyePos():Distance(biju:GetPos())
                k = k * Clamp(1.4 - d / (a.G.H * 8), 0.35, 1)
                A = A + Angle(sin(now * 67) * 0.9 + sin(now * 41.3) * 0.5, sin(now * 59 + 1) * 0.9 + sin(now * 37.7) * 0.4, sin(now * 53 + 2) * 1.2) * k
                P = P + Vector(sin(now * 71), sin(now * 63 + 1), sin(now * 57 + 2)) * (a.G.H * 0.006 * k)
            end
        end
    end
    return A, P
end

-- 08/12 : surveillance FPS des techniques (ark_core/sh_ark_fps_surveillance.lua), lue 4 fois par seconde, jamais par image :
-- un scellement (chaines, lueurs, cri) est en cours chez ce client.
ARK_FPSSURV_SONDES = ARK_FPSSURV_SONDES or {}
ARK_FPSSURV_SONDES.fuinjutsu = function(Marquer) if next(F.ACT) then Marquer("fuinjutsu:scellement") end end
