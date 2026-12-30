-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_futon_yu/cl_yuno.lua
-- ark_futon_yu/cl_yuno.lua (24/11/2026) : briques de la DA « Yuno » (D:\ss_futon\ANALYSE_YUNO_FUTON.md). Corps du vent PLEIN blanc-creme,
-- VERT seulement sur le bord (Fresnel par sommet) + halo vert en coques, peint au pinceau (textures yu_*). Tout est maille (mesh.Begin).
AddCSLuaFile()
if SERVER then return end
local S = ARK_FUTON_YU
local Y = {}
S.Y = Y
local G = S.G
local cos, sin, min, max, abs, floor, sqrt = math.cos, math.sin, math.min, math.max, math.abs, math.floor, math.sqrt
local L, M, Cl = S.Lisse, S.Mat, S.Cl
local VT = Vector()
local Z = Vector(0, 0, 1)

-- 05/12 (optimisation, passe 4, levier F) : listes de points recyclees. Un site d'appel garde sa liste (Y.Liste() au chargement) et
-- la remplit a chaque image : Y.Ouvre(L) la vide, Y.Pt(L, x, y, z, w, a [, ax, ay, az]) ajoute un point (table recyclee ; champs absents
-- remis a nil). Memes nombres, dans le meme ordre, que les constructeurs { ... } d'avant ; Y.Brin / Y.Ruban, Y.Filet et Y.Encre ne
-- gardent pas la liste (ils recopient les nombres dans leur colonne). Aucune table neuve par point et par image.
function Y.Liste() return { n = 0, r = {} } end
function Y.Ouvre(L)
    for i = L.n, 1, -1 do L[i] = nil end
    L.n = 0
    return L
end
function Y.Pt(L, x, y, z, w, a, ax, ay, az)
    local n = L.n + 1
    L.n = n
    local r = L.r
    local p = r[n]
    if not p then p = {} r[n] = p end
    p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8] = x, y, z, w, a, ax, ay, az
    L[n] = p
    return p
end

local CREME, CLAIR, VIF, PROF, RUB = { 255, 255, 251 }, { 240, 253, 244 }, { 172, 238, 206 }, { 120, 205, 165 }, { 232, 247, 238 }
Y.CREME, Y.CLAIR, Y.VIF, Y.PROF, Y.RUB = CREME, CLAIR, VIF, PROF, RUB
local function Mel(a, b, k) return a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k end

-- rampes : f = Fresnel (0 face a la camera, 1 silhouette), c = position en largeur (0 fuite, 1 tranchant)
local RAMPES = {}
function RAMPES.lame(f, c)                       -- creme plein, bord de fuite qui verdit, silhouette vert vif puis vert profond
    local g = max(L(0.58, 0.84, f), 0.3 * (1 - L(0.0, 0.16, c)))
    if g < 0.5 then return Mel(CREME, CLAIR, g * 2) end
    local r, v, b = Mel(CLAIR, VIF, (g - 0.5) * 2)
    local k = L(0.86, 1, f) * 0.85
    return r + (PROF[1] - r) * k, v + (PROF[2] - v) * k, b + (PROF[3] - b) * k
end
function RAMPES.ruban(f, c)
    local e = abs(c - 0.5) * 2
    return Mel(CREME, VIF, max(L(0.6, 0.9, f) * 0.8, L(0.72, 1, e)))
end
function RAMPES.pic(f, c)                        -- eclats d'impact : coeur citron, corps vert vif, silhouette profonde
    local r, v, b = Mel(CLAIR, VIF, L(0.12, 0.5, f))
    local k = L(0.72, 1, f) * 0.8
    return r + (PROF[1] - r) * k, v + (PROF[2] - v) * k, b + (PROF[3] - b) * k
end
function RAMPES.doux(f, c)                       -- k4 : blanc partout, teinte menthe pale seulement vers la fuite et la silhouette
    return Mel(CREME, VIF, max(0.75 * (1 - L(0.0, 0.40, c)), 0.55 * L(0.6, 1, f)))
end
function RAMPES.brin(f, c)
    return Mel(CREME, VIF, max(0.65 * L(0.5, 1, abs(c - 0.5) * 2), 0.5 * L(0.6, 1, f)))
end
function RAMPES.blanc(f, c) return Mel(CREME, VIF, 0.32 * L(0.55, 1, f)) end
local VERT = { 92, 238, 158 }
function RAMPES.yuno(f, c)                       -- blanc-creme plein, vert menthe seulement sur le bord (reference Yuno)
    return Mel(CREME, VERT, max(0.95 * L(0.60, 1, abs(c - 0.5) * 2), 0.60 * L(0.55, 1, f)))
end
function RAMPES.losange(f, c) return Mel(CREME, VERT, max(0.25, L(0.15, 0.75, f))) end
function RAMPES.encre(f, c) return 14, 18, 20 end
function RAMPES.filet(f, c) return 255, 255, 254 end
function RAMPES.voile(f, c) return RUB[1], RUB[2], RUB[3] end
function RAMPES.aig(f, c) return Mel(CREME, VIF, L(0.45, 0.95, f)) end

local OMB = { 176, 232, 168 }
local VIS = {}
-- 05/12 (optimisation) : la liste des quads visibles ne depend que de G (D et A), pas de la couche : elle est calculee une fois par
-- S.Construire (generation G.gen) et resservie aux 2 a 6 couches d'un meme corps, dans le meme ordre.
local NVIS, VISGEN = 0, nil
-- 05/12 (optimisation) : un sommet est partage par 4 quads. Ses attributs (position, uv, couleur) sont calcules une fois par appel
-- (memes formules, memes valeurs) puis relus pour les quads suivants. Tableaux recycles (aucune allocation par image).
local PX, PY, PZ, TU, TV, CR, CG, CB, CA, STP = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}
local PASSE = 0
-- 05/12 (optimisation, passe 3) : emission sans Vector (mesh.Position(x, y, z) : 2 passages Lua -> C de moins par sommet) et, avec
-- STRIP, en bandes de triangles le long d'une rangee de quads visibles consecutifs : (i + 1, k), (i, k), puis (i + 1, k + 1), (i, k + 1)...
-- Memes triangles, meme sens (diagonale (i, k) - (i + 1, k + 1), comme MATERIAL_QUADS) ; seul l'ordre des 2 triangles d'un meme quad
-- change. Deux sommets doubles relient deux rangees (triangles vides : aucun pixel). STRIP = false : quads comme avant.
local STRIP = true
local MAXV = 20000                                   -- sommets au plus par mesh.Begin (= les 5 000 quads d'avant)
-- 09/12 (FPS des techniques, levitation : Slayn « je peux perdre 30 FPS sur une technique… zone de levitation ») : ENR = liste
-- d'enregistrement. Quand elle est posee (Y.EnrDebut), Emettre ne dessine pas : chaque mesh.Begin d'avant (memes blocs, memes
-- sommets, meme ordre) remplit un IMesh neuf, range { materiau, IMesh } dans la liste. Y.Corps garde alors tout le tube (pas de
-- rejet hors champ, qui depend de l'orientation de la vue) mais garde le reste (faces, LOD, alpha : position de l'oeil). ENR = nil :
-- chemin d'avant, memes appels.
local ENR = nil
function Y.EnrDebut(liste) ENR = liste end
function Y.EnrFin() ENR = nil end
local mBegin, mEnd, mPos, mTex, mCol, mAdv = mesh.Begin, mesh.End, mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
-- parametres de l'appel en cours d'Emettre (jamais reentrant), lus par Prep
local E_sp, E_o, E_a, E_W, E_passe, E_mode, E_pad, E_eu, E_ou, E_rampe, E_col, E_v0, E_ombre, E_fond, E_glisse
local E_GX, E_GY, E_GZ, E_GF, E_GA, E_GS, E_GCK
local function Prep(id)                              -- attributs d'un sommet a sa 1re rencontre dans l'appel (memes formules qu'avant)
    if STP[id] == E_passe then return end
    STP[id] = E_passe
    local f, al = E_GF[id], E_GA[id] * E_a
    local pad = E_pad
    -- 05/12 (optimisation, passe 5) : position recopiee seulement pour une couche decalee (halo) ; sans decalage, EmitG lit le sommet
    -- du tube directement (memes nombres qu'avant dans PX, PY, PZ)
    if pad > 0 then
        local pp = pad * min(1, E_sp.ra[floor((id - 1) / E_W) + 1] / 10)
        PX[id], PY[id], PZ[id] = E_GX[id] + G.NX[id] * pp, E_GY[id] + G.NY[id] * pp, E_GZ[id] + G.NZ[id] * pp
    end
    local c = E_GCK[id]                                  -- = (cos(G.K[id] * 6.2831853) + 1) * 0.5, pose par S.Construire
    local mode = E_mode
    if mode == 1 then
        local v0 = E_v0
        TU[id], TV[id] = E_GS[id] / E_eu + E_ou, v0 + (0.99 - v0) * c
        local r, v, b = E_rampe(f, c)
        local ombre = E_ombre
        if ombre > 0 then                                -- 2e ton (dessous) : 2 tons nets, comme la reference
            local k = ombre * (1 - L(-0.30, -0.06, G.NZ[id]))
            r, v, b = r + (OMB[1] - r) * k, v + (OMB[2] - v) * k, b + (OMB[3] - b) * k
        end
        local fond = E_fond
        if fond > 0 then al = al * (1 - fond * L(0.45, 1, f)) end
        CR[id], CG[id], CB[id], CA[id] = r, v, b, 255 * Cl(al)
    elseif mode == 5 then                                -- reflets blancs additifs
        TU[id], TV[id] = E_GS[id] / E_eu + E_ou, 0.01 + 0.98 * c
        local kr = al * (1 - L(0.5, 0.95, f))
        local glisse = E_glisse
        if glisse then                                   -- eclat qui glisse le long du brin
            local qq = (E_GS[id] / glisse - E_ou * 1.1 + (E_o.gp or 0)) % 1 - 0.5
            kr = kr * (0.30 + 2.6 * math.exp(-qq * qq * 42))
        end
        kr = Cl(kr)
        CR[id], CG[id], CB[id], CA[id] = 255 * kr, 255 * kr, 252 * kr, 255
    elseif mode == 6 then                                -- reflet sombre, tres leger, dans la matiere
        TU[id], TV[id] = E_GS[id] / E_eu + E_ou, 0.01 + 0.98 * c
        CR[id], CG[id], CB[id], CA[id] = 74, 104, 102, 255 * Cl(al * (1 - L(0.55, 0.98, f)))
    elseif mode == 4 then
        local col = E_col
        TU[id], TV[id] = E_GS[id] / E_eu + E_ou, 0.01 + 0.98 * c
        CR[id], CG[id], CB[id], CA[id] = col[1], col[2], col[3], 255 * Cl(al * (1 - L(0.6, 0.9, f)))
    elseif mode == 2 then
        local col = E_col
        TU[id], TV[id] = 0.5, 0.5
        CR[id], CG[id], CB[id], CA[id] = col[1], col[2], col[3], 255 * Cl(al * (1 - f) ^ 1.5)
    else
        local col = E_col
        TU[id], TV[id] = 0.5, 0.5
        local k = Cl(al * (1 - f) ^ 1.5)
        CR[id], CG[id], CB[id], CA[id] = col[1] * k, col[2] * k, col[3] * k, 255
    end
end
local function Emit(id)                              -- 4 passages Lua -> C par sommet (avant : 6, avec VT:SetUnpacked)
    mPos(PX[id], PY[id], PZ[id])
    mTex(0, TU[id], TV[id])
    mCol(CR[id], CG[id], CB[id], CA[id])
    mAdv()
end
local function EmitG(id)                             -- passe 5 : couche sans decalage (pad <= 0) : sommet du tube lu directement
    mPos(E_GX[id], E_GY[id], E_GZ[id])
    mTex(0, TU[id], TV[id])
    mCol(CR[id], CG[id], CB[id], CA[id])
    mAdv()
end
-- 05/12 (optimisation, passe 5) : decoupe des quads visibles en blocs de bandes (debut, fin, sommets) calculee une fois par liste VIS
-- (generation de G) et resservie aux 2 a 6 couches d'un meme corps (avant : recalculee a chaque couche). Memes blocs, memes comptes.
local BQ0, BQ1, BNV, BLK_N = {}, {}, {}, nil
-- m : materiau ; o : a, eu, ou, rampe, pad, mode (1 corps, 2 halo alpha, 3 halo additif, 4 veines), col
local function Emettre(sp, m, o)
    local n, ns = G.n, G.ns
    local a = o.a or 1
    if n < 2 or a <= 0.004 then return end
    local W = ns + 1
    local gen = G.gen
    if gen == nil or VISGEN ~= gen then
        local nq, GD, GA = 0, G.D, G.A
        -- 05/12 (optimisation, passe 2) : avec les codes de pyramide de S.Construire (marge = decalage du halo), un quad dont les 4
        -- sommets sont hors d'un meme plan n'a aucun pixel a l'ecran, dans aucune couche : il est saute (ordre des autres garde).
        local OC, band = G.oc and G.OC, S.band
        for i = 1, n - 1 do
            local b0 = (i - 1) * W
            for k = 1, ns do
                local i1 = b0 + k
                local d = GD[i1] + GD[i1 + 1] + GD[i1 + W + 1] + GD[i1 + W]
                if d >= 0 and (GA[i1] + GA[i1 + W]) > 0.004 and (not OC or band(band(OC[i1], OC[i1 + 1]), band(OC[i1 + W + 1], OC[i1 + W])) == 0) then
                    nq = nq + 1 VIS[nq] = i1
                end
            end
        end
        NVIS, VISGEN = nq, gen
        BLK_N = nil                                  -- passe 5 : blocs de bandes a refaire pour cette liste
    end
    local nq = NVIS
    if nq == 0 then return end
    if not ENR then render.SetMaterial(m) end
    E_sp, E_o, E_a, E_W = sp, o, a, W
    E_mode, E_pad, E_eu, E_ou, E_rampe, E_col = o.mode, o.pad or 0, o.eu or 260, o.ou or 0, o.rampe, o.col
    E_v0, E_ombre, E_fond, E_glisse = o.v0 or 0.01, o.ombre or 0, o.fond or 0, o.glisse
    E_GX, E_GY, E_GZ, E_GF, E_GA, E_GS, E_GCK = G.X, G.Y, G.Z, G.F, G.A, G.S, G.CK
    PASSE = PASSE + 1
    E_passe = PASSE
    local Emit = E_pad > 0 and Emit or EmitG         -- passe 5 : meme condition que le decalage de Prep
    local q0 = 1
    if not STRIP then
        while q0 <= nq do
            local q1 = min(nq, q0 + 4999)          -- 05/12 (optimisation, passe 2) : 5 000 quads au plus par mesh.Begin (avant : 7 001)
            local im = ENR and Mesh(m)             -- 09/12 : enregistrement (voir ENR)
            if im then mBegin(im, MATERIAL_QUADS, q1 - q0 + 1) else mBegin(MATERIAL_QUADS, q1 - q0 + 1) end
            for q = q0, q1 do
                local i1 = VIS[q]                  -- (i, k), (i, k + 1), (i + 1, k + 1), (i + 1, k) : meme ordre qu'avant
                local i2, i3, i4 = i1 + 1, i1 + W + 1, i1 + W
                Prep(i1) Emit(i1) Prep(i2) Emit(i2) Prep(i3) Emit(i3) Prep(i4) Emit(i4)
            end
            mEnd()
            if im then ENR[#ENR + 1] = m ENR[#ENR + 1] = im end
            q0 = q1 + 1
        end
        return
    end
    if not BLK_N then
        local nb = 0
        while q0 <= nq do
            local nv, q1 = 4, q0                   -- 1er quad du bloc : 4 sommets ; suite de rangee : 2 ; nouvelle rangee : 2 doubles + 4
            while q1 < nq do
                local add = (VIS[q1 + 1] == VIS[q1] + 1) and 2 or 6
                if nv + add > MAXV then break end
                nv, q1 = nv + add, q1 + 1
            end
            nb = nb + 1
            BQ0[nb], BQ1[nb], BNV[nb] = q0, q1, nv
            q0 = q1 + 1
        end
        BLK_N = nb
    end
    for bb = 1, BLK_N do
        local q1, nv
        q0, q1, nv = BQ0[bb], BQ1[bb], BNV[bb]
        local im = ENR and Mesh(m)                 -- 09/12 : enregistrement (voir ENR)
        if im then mBegin(im, MATERIAL_TRIANGLE_STRIP, nv - 2) else mBegin(MATERIAL_TRIANGLE_STRIP, nv - 2) end
        for q = q0, q1 do
            local i1 = VIS[q]
            if q == q0 or VIS[q - 1] ~= i1 - 1 then           -- debut de rangee : (i + 1, k), (i, k)
                local d = i1 + W
                Prep(i1) Prep(d)
                if q > q0 then Emit(VIS[q - 1] + 1) Emit(d) end -- 2 sommets doubles : triangles vides, parite gardee
                Emit(d) Emit(i1)
            end
            local b, c = i1 + 1, i1 + W + 1
            Prep(b) Prep(c)
            Emit(c) Emit(b)
        end
        mEnd()
        if im then ENR[#ENR + 1] = m ENR[#ENR + 1] = im end
        q0 = q1 + 1
    end
end

local COL_H1, COL_HA, COL_VE = { 214, 250, 232 }, { 120, 220, 172 }, { 58, 222, 134 }
-- corps DOUX (k4). o : a, tex, rampe, halo (0..1), kh, eu, ou, reflet (0..1+), fond (fondu des bords)
-- TEINTE (25/11, Hiden) : bleu = vert et bleu echanges dans toute la palette, le temps d'un dessin (Y.Teinte(true) ... Y.Teinte(false))
Y.TEINTE = false
local TPAL = { CLAIR, VIF, PROF, RUB, VERT, COL_H1, COL_HA, COL_VE }
function Y.Teinte(bleu)
    bleu = bleu and true or false
    if Y.TEINTE == bleu then return end
    Y.TEINTE = bleu
    for _, c in ipairs(TPAL) do c[2], c[3] = c[3], c[2] end
end
function Y.Col(c)                                  -- couleur explicite : le vert devient bleu sous teinte
    if Y.TEINTE and c and c[2] > c[3] + 2 then return { c[1], c[3], c[2] } end
    return c
end
local VUE = S.VUE
-- 05/12 (optimisation, passe 4, levier F) : une table d'options recyclee par couche (avant : 3 a 6 tables neuves par corps, 200 a 400 Ko
-- par image sur Point de rupture et Vide total). Emettre lit ses options pendant l'appel et ne les garde pas ; chaque table recoit a
-- chaque appel exactement les champs du constructeur d'avant (memes expressions, memes valeurs, aucun champ en trop).
local O_VOILE, O_HALO, O_CORPS = { mode = 2 }, { mode = 3 }, { mode = 1 }
local O_SOMBRE, O_LUSTRE, O_REFLET = { mode = 6 }, { mode = 5 }, { mode = 5 }
-- 08/12 soir (FPS en guerre, relais de Slayn : Futon = pire cout, Point de rupture +8 ms par image) : LOD LE LONG DU TUBE. Le cout
-- est l'envoi des sommets (4 appels C chacun, refait par couche) ; de loin, un brin de 1 a 3 px garde 30 a 40 anneaux. Un tube de
-- moins de 12 px a l'ecran (meme seuil que S.NsLod) ne garde que les anneaux necessaires : un anneau est saute quand l'interpolation
-- lineaire entre les anneaux gardes (abscisse = longueur des centres) le reproduit a tol pres : ecart du centre + ecart de w * ra +
-- ecart de h * rb <= tol (donc chaque sommet de la section a tol pres), alpha a 0,04 pres, abscisse s a 2 tol pres. tol = TOLPX px
-- (0,5) lus a la distance minoree du tube (S.Boule). Premier et dernier anneaux gardes ; 12 anneaux sautes au plus d'affilee.
-- Les sommets gardes sont ceux d'avant (memes nombres) : le tube reste dans la sphere et les plans de S.Boule / S.Construire.
-- Au-dessus de 12 px : rien ne change (rendu d'origine). ARK_FUTON_LODLONG = autre tolerance en px (tests), false = coupe.
local SPD, GARDE, LC = S.Spine(), {}, {}
local function Ecart(sp, a, b, i, t)
    local u = 1 - t
    local PX_, PY_, PZ_ = sp.px, sp.py, sp.pz
    local dx = PX_[i] - (u * PX_[a] + t * PX_[b])
    local dy = PY_[i] - (u * PY_[a] + t * PY_[b])
    local dz = PZ_[i] - (u * PZ_[a] + t * PZ_[b])
    local WX, WY, WZ, RA = sp.wx, sp.wy, sp.wz, sp.ra
    local ri, ra_, rb_ = RA[i], u * RA[a], t * RA[b]
    local ex = WX[i] * ri - (WX[a] * ra_ + WX[b] * rb_)
    local ey = WY[i] * ri - (WY[a] * ra_ + WY[b] * rb_)
    local ez = WZ[i] * ri - (WZ[a] * ra_ + WZ[b] * rb_)
    local HX, HY, HZ, RB = sp.hx, sp.hy, sp.hz, sp.rb
    ri, ra_, rb_ = RB[i], u * RB[a], t * RB[b]
    local fx = HX[i] * ri - (HX[a] * ra_ + HX[b] * rb_)
    local fy = HY[i] * ri - (HY[a] * ra_ + HY[b] * rb_)
    local fz = HZ[i] * ri - (HZ[a] * ra_ + HZ[b] * rb_)
    return sqrt(dx * dx + dy * dy + dz * dz) + sqrt(ex * ex + ey * ey + ez * ez) + sqrt(fx * fx + fy * fy + fz * fz)
end
local function Saute(sp, a, b, tol)                -- vrai si tous les anneaux entre a et b sont reproduits a tol pres
    local la, l = LC[a], LC[b] - LC[a]
    local AL, SS = sp.al, sp.s
    for i = a + 1, b - 1 do
        local t = l > 1e-6 and (LC[i] - la) / l or (i - a) / (b - a)
        if Ecart(sp, a, b, i, t) > tol then return false end
        if abs(AL[i] - ((1 - t) * AL[a] + t * AL[b])) > 0.04 then return false end
        if abs(SS[i] - ((1 - t) * SS[a] + t * SS[b])) > 2 * tol then return false end
    end
    return true
end
local function Decimer(sp, tol)
    local n = sp.n
    if n < 4 then return sp end
    local PX_, PY_, PZ_ = sp.px, sp.py, sp.pz
    local l = 0
    LC[1] = 0
    for i = 2, n do
        local dx, dy, dz = PX_[i] - PX_[i - 1], PY_[i] - PY_[i - 1], PZ_[i] - PZ_[i - 1]
        l = l + sqrt(dx * dx + dy * dy + dz * dz)
        LC[i] = l
    end
    local ng = 1
    GARDE[1] = 1
    local a, b = 1, 2
    while b < n do
        local c = b + 1
        if c - a <= 13 and Saute(sp, a, c, tol) then
            b = c
        else
            ng = ng + 1 GARDE[ng] = b
            a, b = b, b + 1
        end
    end
    ng = ng + 1 GARDE[ng] = n
    if ng >= n then return sp end
    SPD.n = 0
    local WX, WY, WZ, HX, HY, HZ = sp.wx, sp.wy, sp.wz, sp.hx, sp.hy, sp.hz
    local RA, RB, SS, AL = sp.ra, sp.rb, sp.s, sp.al
    for j = 1, ng do
        local i = GARDE[j]
        S.SpineAjouter(SPD, PX_[i], PY_[i], PZ_[i], WX[i], WY[i], WZ[i], HX[i], HY[i], HZ[i], RA[i], RB[i], SS[i], AL[i])
    end
    S.NLONG = (S.NLONG or 0) + (n - ng)            -- anneaux sautes (compteur, lu par les tests)
    return SPD
end
Y.Decimer = Decimer
local function TolLong(px, dmin)                   -- tolerance (unites) du LOD le long du tube, ou nil
    local TL = ARK_FUTON_LODLONG
    if TL == nil then TL = 0.5 end
    local PXL = ARK_FUTON_LODLONG_PX or 12
    if not TL or not S.LOD or not px or px >= PXL then return nil end
    return TL * dmin / VUE.kp
end
function Y.Corps(sp, ns, cam, o)
    local a = o.a or 1
    if a <= 0.004 or sp.n < 2 then return end
    local h, kh = o.halo or 1, o.kh or 1
    -- 05/12 (optimisation, passe 2) : tube entier hors champ -> rien (ni construction ni couches) ; sinon section reduite si elle fait
    -- moins de 12 px a l'ecran (S.NsLod), et codes de pyramide pour sauter les quads hors champ (marge = plus grand decalage du halo).
    local marge, px
    if VUE.ok then
        local bx, by, bz, br, rs, pm, dmin = S.Boule(sp, h > 0 and 13 * kh or 0)
        if not ENR and S.HorsVue(bx, by, bz, br) then return end    -- 09/12 : enregistrement (ENR) : tube garde meme hors champ
        px = S.PixelsD(dmin, rs)
        ns = S.NsLod(ns, px)
        if not ENR and not S.DansVue(bx, by, bz, br) then marge = pm end        -- tube entierement dans le champ : pas de codes (rien a sauter)
        local tol = TolLong(px, dmin)                               -- 08/12 soir : LOD le long du tube (sous 12 px), voir Decimer
        if tol then sp = Decimer(sp, tol) end
    end
    -- 07/12 (FPS, LOD du halo) : un tube de moins de 8 px a l'ecran perd son voile et son halo, et sous 12 px son reflet (couches
    -- invisibles a cette taille). Au banc, a 3 lanceurs, pire seconde : Vide total 73 -> 61 ms, Javelot 49 -> 36,5 ms. A 1 lanceur,
    -- dans le bruit. ARK_FUTON_LODHALO = autre seuil en px (tests), false = rendu complet a toute distance.
    -- 08/12 (FPS des techniques, Slayn : « vas-y pour le LOD Futon, push direct » ; changement fait par la conversation FPS des
    -- techniques, pas par Natures V2) : LOD PROGRESSIF au lieu de la coupure nette. px = rayon du tube a l'ecran, halo compris.
    --   voile et halo : coupes sous LH = 16 px, fondus de 16 a 32 px (alpha x Lisse), entiers au-dela ;
    --   reflet : coupe sous 1,5 LH = 24 px, fondu de 24 a 36 px, entier au-dela.
    -- De pres (>= 32 px ; reflet >= 36 px) : rendu d'origine, au bit pres. Banc du 08/12 (s, vue banc, 1 lanceur) : voile, halo et
    -- reflet = la moitie des prims et ~1 ms de Lua par dessin. Harnais (s, vue banc, quads au pic) : 121,5 k (8 px) -> 98 k.
    local LH = ARK_FUTON_LODHALO
    if LH == nil then LH = 16 end
    local fin = LH and px and px < LH
    local kv = (LH and px and not fin) and L(LH, 2 * LH, px) or 1           -- fondu du voile et du halo
    local kr = (LH and px) and L(1.5 * LH, 2.25 * LH, px) or 1              -- fondu du reflet (sous 1,5 LH : coupe plus bas)
    S.Construire(sp, ns, cam, marge)
    local q
    if h > 0 and not fin then
        q = O_VOILE
        q.a, q.pad, q.col = a * 0.17 * h * kv, 8 * kh, COL_H1
        Emettre(sp, M("fv_voile"), q)
        q = O_HALO
        q.a, q.pad, q.col = a * (o.vert and 0.30 or 0.15) * h * kv, 13 * kh, o.vert and COL_VE or COL_HA
        Emettre(sp, M("fv_halo"), q)
    end
    q = O_CORPS
    q.a, q.eu, q.ou, q.rampe, q.fond = a, o.eu or 300, o.ou or 0, RAMPES[o.rampe or "doux"], o.fond or 0.7
    Emettre(sp, M(o.tex or "yu_vent"), q)
    if o.sombre and o.sombre > 0 then
        q = O_SOMBRE
        q.a, q.eu, q.ou = a * o.sombre, (o.eu or 300) * 0.8, (o.ou or 0) * 1.25 + 0.65
        Emettre(sp, M("yu_lustre_n"), q)
        q = O_LUSTRE
        q.a, q.eu, q.ou, q.glisse, q.gp = a * 0.9, (o.eu or 300) * 0.8, (o.ou or 0) * 1.25 + 0.65, o.glisse, (o.gp or 0) + 0.4
        Emettre(sp, M("yu_lustre"), q)
    end
    if (o.reflet or 0) > 0 and not (LH and px and px < LH * 1.5) then
        q = O_REFLET
        q.a, q.eu, q.ou, q.glisse, q.gp = a * 0.75 * o.reflet * kr, (o.eu or 300) * 0.9, (o.ou or 0) * 1.7 + 0.3, o.glisse, o.gp
        Emettre(sp, M("yu_reflet"), q)
    end
end

-- LAME (croissant 3D) : arc convexe vers F dans le plan (F, R tourne du roulis)
local SPC = S.Spine()
function Y.Lame(Ox, Oy, Oz, F, R, U, ro, Rc, th, wl, hl, cam, o)
    local cr, sr = cos(ro), sin(ro)
    local Rx, Ry, Rz = R.x * cr + U.x * sr, R.y * cr + U.y * sr, R.z * cr + U.z * sr
    local Ux, Uy, Uz = U.x * cr - R.x * sr, U.y * cr - R.y * sr, U.z * cr - R.z * sr
    SPC.n = 0
    local NC = 40
    for j = 0, NC do
        local s = j / NC
        local an = -th + 2 * th * s
        local pf = max(sin(math.pi * s), 0)
        local A, B = wl * 0.5 * pf ^ 0.9 + 0.35, hl * 0.5 * pf ^ 0.6 + 0.25
        local rc = Rc - A * 0.85
        local ca, sa = cos(an), sin(an)
        local wx, wy, wz = F.x * ca + Rx * sa, F.y * ca + Ry * sa, F.z * ca + Rz * sa
        S.SpineAjouter(SPC, Ox + F.x * (rc * ca - Rc) + Rx * rc * sa, Oy + F.y * (rc * ca - Rc) + Ry * rc * sa, Oz + F.z * (rc * ca - Rc) + Rz * rc * sa,
            wx, wy, wz, Ux, Uy, Uz, A, B, Rc * an, 1)
    end
    Y.Corps(SPC, o.ns or 18, cam, o)
end

-- RUBAN PEINT : pts = { x, y, z, demi-largeur, alpha, [ax, ay, az : axe de largeur] } ; o : a, voile, halo, kh, ep (epaisseur / largeur), ou
local SPR, SPE = S.Spine(), S.Spine()
local ENC = {}
local O_RUBAN = {}
function Y.Ruban(pts, cam, o)
    local n = #pts
    if n < 3 or (o.a or 1) <= 0.004 then return end
    SPR.n = 0
    local s, ep = 0, o.ep or 0.22
    for k = #ENC, 1, -1 do ENC[k] = nil end
    for i = 1, n do
        local p, q0, q1 = pts[i], pts[max(i - 1, 1)], pts[min(i + 1, n)]
        local tx, ty, tz = q1[1] - q0[1], q1[2] - q0[2], q1[3] - q0[3]
        local wx, wy, wz, hx, hy, hz
        if p[6] then
            local tl = sqrt(tx * tx + ty * ty + tz * tz) + 1e-6
            tx, ty, tz = tx / tl, ty / tl, tz / tl
            local d = p[6] * tx + p[7] * ty + p[8] * tz
            wx, wy, wz = p[6] - tx * d, p[7] - ty * d, p[8] - tz * d
            local wl = sqrt(wx * wx + wy * wy + wz * wz) + 1e-6
            wx, wy, wz = wx / wl, wy / wl, wz / wl
            hx, hy, hz = wy * tz - wz * ty, wz * tx - wx * tz, wx * ty - wy * tx
        else
            wx, wy, wz, hx, hy, hz = S.Repere(tx, ty, tz)
        end
        if i > 1 then s = s + sqrt((p[1] - q0[1]) ^ 2 + (p[2] - q0[2]) ^ 2 + (p[3] - q0[3]) ^ 2) end
        S.SpineAjouter(SPR, p[1], p[2], p[3], wx, wy, wz, hx, hy, hz, p[4] + 0.15, p[4] * ep + 0.15, s, p[5] or 1)
        if false then                                    -- trait d'encre (retire : « trop de noir ») : suit un bord du brin, glisse vers l'autre, effile aux deux bouts
            local u = (i - 1) / (n - 1)
            local e0, e1 = o.e0 or 0.06, o.e1 or 0.94
            local v = (u - e0) / (e1 - e0)
            if v > 0 and v < 1 then
                local cl = math.sin(math.pi * v)
                local dec = p[4] * (o.es or 1) * (0.95 - 0.75 * v)
                local r = (0.28 + min(0.13 * p[4], 1.7)) * cl ^ 0.8 * (o.ek or 1)
                ENC[#ENC + 1] = { p[1] + wx * dec, p[2] + wy * dec, p[3] + wz * dec, wx, wy, wz, hx, hy, hz, r, min(1, (p[5] or 1) * 1.6) * cl ^ 0.4, s }
            end
        end
    end
    local q = O_RUBAN                                -- passe 4 (levier F) : table recyclee, memes 13 champs qu'avant
    q.a, q.tex, q.vert, q.rampe, q.halo, q.kh, q.eu, q.ou = o.a or 1, o.tex or "yu_brin", o.vert, o.rampe or (o.vert and "yuno") or "brin", o.halo or 0.5, o.kh or 0.6, 240, o.ou
    q.reflet, q.fond, q.sombre, q.glisse, q.gp = (o.reflet or 0.5) * (o.encre and 1.5 or 1), o.fond or 0.6, o.encre and 0.5 * o.encre, o.encre and 150, o.es and o.es * 0.21 or 0
    Y.Corps(SPR, o.ns or 10, cam, q)
    if false then
        SPE.n = 0
        for _, q in ipairs(ENC) do S.SpineAjouter(SPE, q[1], q[2], q[3], q[4], q[5], q[6], q[7], q[8], q[9], q[10], q[10], q[12], q[11]) end
        S.Construire(SPE, 5, cam)
        Emettre(SPE, M("fv_voile"), { mode = 1, a = (o.a or 1) * o.encre, rampe = RAMPES.encre })
    end
end
Y.Brin = Y.Ruban

-- TRAIT D'ENCRE libre (noir, effile) : pts = { x, y, z, rayon, alpha }
local SPN = S.Spine()
local O_ENCRE = { mode = 1, rampe = RAMPES.encre }
function Y.Encre(pts, cam, a)
    local n = #pts
    if n < 3 or a <= 0.01 then return end
    SPN.n = 0
    for i = 1, n do
        local p, q0, q1 = pts[i], pts[max(i - 1, 1)], pts[min(i + 1, n)]
        local wx, wy, wz, hx, hy, hz = S.Repere(q1[1] - q0[1], q1[2] - q0[2], q1[3] - q0[3])
        S.SpineAjouter(SPN, p[1], p[2], p[3], wx, wy, wz, hx, hy, hz, p[4], p[4], 0, p[5] or 1)
    end
    local marge                                    -- 05/12 (optimisation, passe 2) : trait hors champ -> rien ; sinon quads hors champ sautes
    if VUE.ok then
        local bx, by, bz, br = S.Boule(SPN, 0)
        if S.HorsVue(bx, by, bz, br) then return end
        if not S.DansVue(bx, by, bz, br) then marge = 0 end
    end
    S.Construire(SPN, 5, cam, marge)
    O_ENCRE.a = a                                    -- passe 4 (levier F) : table recyclee (memes champs)
    Emettre(SPN, M("fv_voile"), O_ENCRE)
end

-- FILET DE LUMIERE BLANCHE (reflet) : tube tres fin additif + lueur serree
local SPF = S.Spine()
local O_FIL1, O_FIL2 = { mode = 1, rampe = RAMPES.filet }, { mode = 3, pad = 16, col = { 215, 250, 232 } }
function Y.Filet(pts, cam, a)
    local n = #pts
    if n < 3 or a <= 0.01 then return end
    SPF.n = 0
    for i = 1, n do
        local p, q0, q1 = pts[i], pts[max(i - 1, 1)], pts[min(i + 1, n)]
        local wx, wy, wz, hx, hy, hz = S.Repere(q1[1] - q0[1], q1[2] - q0[2], q1[3] - q0[3])
        S.SpineAjouter(SPF, p[1], p[2], p[3], wx, wy, wz, hx, hy, hz, p[4], p[4], 0, p[5] or 1)
    end
    local marge, sp = nil, SPF                     -- 05/12 (optimisation, passe 2) : filet hors champ -> rien ; sinon quads hors champ sautes (halo pad 16)
    if VUE.ok then
        local bx, by, bz, br, rs, pm, dmin = S.Boule(SPF, 16)
        if S.HorsVue(bx, by, bz, br) then return end
        if not S.DansVue(bx, by, bz, br) then marge = pm end
        local tol = TolLong(S.PixelsD(dmin, rs), dmin)              -- 08/12 soir : LOD le long du filet (sous 12 px), voir Decimer
        if tol then sp = Decimer(SPF, tol) end
    end
    S.Construire(sp, 5, cam, marge)
    O_FIL1.a = a * 0.85                              -- passe 4 (levier F) : tables recyclees (memes champs, meme couleur)
    Emettre(sp, M("fv_voile"), O_FIL1)
    O_FIL2.a = a * 0.5
    Emettre(sp, M("fv_halo"), O_FIL2)
end

-- pointe 3D le long de d : kind « aig » (aiguille creme) ou « pic » (eclat vert). x0..x0+Lg
local SPA = S.Spine()
local O_POINTE = {}
function Y.Pointe(x, y, z, d, Lg, w, a, cam, kind, ven)
    if a <= 0.01 or Lg < 2 then return end
    local dx, dy, dz = d.x, d.y, d.z                 -- passe 3 : lus une fois (avant : 3 + 21 lectures de Vector)
    local wx, wy, wz, hx, hy, hz = S.Repere(dx, dy, dz)
    SPA.n = 0
    local v = ven or 0.25
    for i = 0, 6 do
        local u = i / 6
        local r = w * (u < v and (u / v) ^ 0.7 or (1 - (u - v) / (1 - v)) ^ 0.9) + 0.15
        S.SpineAjouter(SPA, x + dx * Lg * u, y + dy * Lg * u, z + dz * Lg * u, wx, wy, wz, hx, hy, hz, r, r * (kind == "pic" and 0.55 or 1), 0, 1)
    end
    local q = O_POINTE                               -- passe 4 (levier F) : table recyclee (memes 5 champs)
    q.a, q.tex, q.rampe, q.halo, q.kh = a, "fv_voile", kind, kind == "pic" and 0.7 or 0.85, kind == "pic" and 0.7 or 0.5
    Y.Corps(SPA, kind == "pic" and 8 or 6, cam, q)
end

-- LOSANGE lumineux (eclat Yuno) : fuseau plat pointu aux 2 bouts, coeur creme, bord vert, halo vert
local SPL = S.Spine()
local O_LOSANGE = { tex = "fv_voile", rampe = "losange", halo = 1, kh = 0.7, vert = 1, fond = 0 }
function Y.Losange(x, y, z, d, Lg, w, a, cam)
    if a <= 0.01 then return end
    local dx, dy, dz = d.x, d.y, d.z                 -- passe 3 : lus une fois (avant : 3 + 21 lectures de Vector)
    local wx, wy, wz, hx, hy, hz = S.Repere(dx, dy, dz)
    SPL.n = 0
    for i = 0, 6 do
        local u = i / 6
        local r = w * (1 - abs(2 * u - 1)) + 0.08
        S.SpineAjouter(SPL, x + dx * Lg * (u - 0.5), y + dy * Lg * (u - 0.5), z + dz * Lg * (u - 0.5), wx, wy, wz, hx, hy, hz, r, r * 0.35, 0, 1)
    end
    O_LOSANGE.a = a                                  -- passe 4 (levier F) : table recyclee (memes 7 champs, 6 constants)
    Y.Corps(SPL, 8, cam, O_LOSANGE)
end

-- petite volute enroulee (boucle) dans le plan (e1, e2)
function Y.Volute(cx, cy, cz, e1, e2, r, a0, w, a, cam)
    local pts = {}
    for i = 0, 18 do
        local u = i / 18
        local an = a0 + u * 5.4
        local rr = r * (0.35 + 0.65 * u)
        local ca, sa = cos(an) * rr, sin(an) * rr
        pts[#pts + 1] = { cx + e1.x * ca + e2.x * sa, cy + e1.y * ca + e2.y * sa, cz + e1.z * ca + e2.z * sa, w * max(sin(math.pi * u), 0) ^ 0.7, 1 }
    end
    Y.Ruban(pts, cam, { a = a, ep = 0.7, kh = 0.4, halo = 0.8, veines = 0 })
end

-- eclat lumineux (additif, face camera, tres bref)
function Y.Lueur(p, r, col, a, cam, iz)           -- iz : devant tout (grands flashs, sinon le sol coupe le halo)
    col = Y.Col(col)
    if a <= 0.01 then return end
    local v = cam - p
    v:Normalize()
    local d = v:Cross(Z)
    if d:LengthSqr() < 1e-4 then d = Vector(1, 0, 0) end
    d:Normalize()
    local u = d:Cross(v)
    local q = p + v * 14
    if VUE.ok and S.HorsVue(q.x, q.y, q.z, abs(r) * 1.415 + 1) then           -- 05/12 (optimisation, passe 2) : carre entier hors champ
        if iz and _G.cam and _G.cam.IgnoreZ then _G.cam.IgnoreZ(false) end     -- meme etat de sortie qu'avant (IgnoreZ coupe)
        return
    end
    render.SetMaterial(M("yu_lueur"))
    local gc = iz and _G.cam and _G.cam.IgnoreZ
    if gc then gc(true) end
    mBegin(MATERIAL_QUADS, 1)
    local qx, qy, qz, dx, dy, dz, ux, uy, uz = q.x, q.y, q.z, d.x, d.y, d.z, u.x, u.y, u.z    -- passe 3 : lus une fois (avant : 36 lectures)
    for c = 1, 4 do
        local sx, sy = (c == 1 or c == 4) and -1 or 1, (c < 3) and 1 or -1
        mPos(qx + (dx * sx + ux * sy) * r, qy + (dy * sx + uy * sy) * r, qz + (dz * sx + uz * sy) * r)
        mTex(0, sx * 0.5 + 0.5, 0.5 - sy * 0.5)
        mCol(col[1] * a, col[2] * a, col[3] * a, 255)
        mAdv()
    end
    mEnd()
    if gc then gc(false) end
end

-- particule (copie modifiee d'un effet du serveur) suivie par une entite : creee a t0, placee chaque image, emission coupee a t1
function Y.PCF(e, cle, nom, actif, pos, ang)
    e.PSY = e.PSY or {}
    local p = e.PSY[cle]
    if actif then
        if p == nil then
            p = CreateParticleSystem(e, nom, PATTACH_CUSTOMORIGIN, 0, pos) or false
            e.PSY[cle] = p
        end
        if p and p:IsValid() then
            p:SetControlPoint(0, pos)
            if ang then p:SetControlPointOrientation(0, ang:Forward(), ang:Right(), ang:Up()) end
        end
    elseif p then
        if p:IsValid() then p:StopEmission(false, false) end
        e.PSY[cle] = false
    end
end

