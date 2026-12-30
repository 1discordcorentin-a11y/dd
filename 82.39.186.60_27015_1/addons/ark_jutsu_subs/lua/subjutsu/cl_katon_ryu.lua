-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_katon_ryu.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Tous droits réservés.
-- ───────────────────────────────────────────────────────────────

-- KATON : DRAGON DE FEU (sub_katon_ryu) — rendu client, partie « corps ».
-- Le modele du dragon est long et mince (1 450 u pour 80 u de large) : ici il est POSE OS PAR OS le long de la
-- trajectoire de sa tete (le corps suit le chemin exact, comme un serpent qui sort du sol) et EPAISSI (largeur et
-- hauteur x2,5, tete x2,3). La pose de chaque os vient de l'animation du modele (pattes, machoire, criniere), puis
-- elle est transportee dans le repere du chemin (BuildBonePositions sur un modele client).
-- Utilise par entities/ent_ark_katon_ryu (le dragon) et ent_ark_katon_tourbillon (Sol).
if SERVER then return end

ARK_KATON_RYU = ARK_KATON_RYU or {}
local R = ARK_KATON_RYU

-- ── la pose de reference des os de la colonne (le museau regarde vers +X, le dos vers +Z) ──────────────────
-- <os_reference>
-- genere par katon_ryu_lab/modele/os_reference.py : x, y, z puis les 3 colonnes de la rotation (repere du jeu)
local NEZ_X = 657.09
local OS_REF = {
    ["root"] = { 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["pelvis"] = { 0.0000, 0.0000, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["spine_01"] = { 16.0000, 0.0000, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["spine_02"] = { 64.0000, 0.0000, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["spine_03"] = { 112.0000, 0.0000, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["spine_04"] = { 160.0000, 0.0000, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["spine_05"] = { 208.0000, 0.0000, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["spine_06"] = { 256.0000, 0.0000, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["neck_01"] = { 304.0000, 0.0000, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["neck_02"] = { 352.0000, 0.0000, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["neck_03"] = { 400.0001, 0.0001, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["neck_04"] = { 448.0002, 0.0001, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["neck_05"] = { 496.0002, 0.0001, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["neck_06"] = { 544.0002, 0.0001, 80.8000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["head"] = { 592.0003, 0.0001, 83.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["tail_01"] = { -16.0000, -0.0000, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["tail_02"] = { -64.0000, -0.0000, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["tail_03"] = { -116.0000, -0.0000, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["tail_04"] = { -172.0000, -0.0000, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["tail_05"] = { -236.0000, -0.0000, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["tail_06"] = { -308.0000, -0.0000, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["tail_07"] = { -380.0000, -0.0001, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["tail_08"] = { -452.0001, -0.0001, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["tail_09"] = { -524.0001, -0.0001, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["tail_10"] = { -596.0001, -0.0001, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["tail_11"] = { -668.0001, -0.0001, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["tail_12"] = { -740.0001, -0.0001, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["tail_13"] = { -796.0003, -0.0001, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["tail_14"] = { -852.0005, -0.0001, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
    ["tail_15"] = { -908.0006, -0.0001, 79.2000, 1.0000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
}
-- </os_reference>
local AXE_Z = 80               -- hauteur de l'axe du corps dans la pose de reference
R.LONG_MODELE = 1447           -- du museau au bout de la queue (u du modele)

--- Forme du dragon : echelles de la tete, du corps (longueur, epaisseur) et zone de transition (u du modele).
R.FORME = {
    tete = 2.3,
    longueur = 1.4,
    epaisseur = 2.5,
    fin_tete = 150,
    debut_corps = 330,
    ondule = 34,               -- amplitude de l'ondulation laterale (u)
    lambda = 760,              -- longueur d'onde (u de chemin)
    omega = 5.5,               -- rad/s
}

local function Lisse(u) u = math.Clamp(u, 0, 1) return u * u * (3 - 2 * u) end

--- Echelles (longueur, epaisseur) a l'abscisse `s` du modele (0 = museau).
local function Echelles(s, F)
    if s <= F.fin_tete then return F.tete, F.tete end
    if s >= F.debut_corps then return F.longueur, F.epaisseur end
    local u = Lisse((s - F.fin_tete) / (F.debut_corps - F.fin_tete))
    return F.tete + (F.longueur - F.tete) * u, F.tete + (F.epaisseur - F.tete) * u
end

--- Longueur de chemin depuis le museau pour l'abscisse `s` du modele (integrale de l'echelle de longueur).
local function Abscisse(s, F)
    if s <= F.fin_tete then return s * F.tete end
    local a, w = F.fin_tete * F.tete, F.debut_corps - F.fin_tete
    if s <= F.debut_corps then
        local u = (s - F.fin_tete) / w
        return a + w * (u * F.tete + (F.longueur - F.tete) * (u ^ 3 - 0.5 * u ^ 4))
    end
    return a + w * (F.tete + (F.longueur - F.tete) * 0.5) + (s - F.debut_corps) * F.longueur
end
R.Abscisse = Abscisse

--- Longueur totale du dragon pose (u).
function R.LongueurCorps(F) return Abscisse(R.LONG_MODELE, F or R.FORME) end

-- ── le chemin : les positions passees de la tete, du bout de la queue (1) a la tete (n) ──────────────────
local HAUT = Vector(0, 0, 1)
local Chemin = {}
Chemin.__index = Chemin
R.Chemin = Chemin

--- Repere « dos » d'un point de passage : la verticale rendue perpendiculaire a la direction ; si la tete monte
--- ou descend a la verticale, le dos de la pose precedente.
local function Dos(T, precedent)
    local n = HAUT - T * T:Dot(HAUT)
    if n:LengthSqr() < 0.0025 then
        n = precedent - T * T:Dot(precedent)
        if n:LengthSqr() < 1e-6 then n = Vector(1, 0, 0) - T * T.x end
    end
    n:Normalize()
    return n
end

--- Chemin pre-rempli : une colonne verticale SOUS `sol` (le dragon est enterre avant de jaillir), le dos tourne
--- a l'oppose de `avant` (vecteur horizontal vers la cible).
function Chemin.Nouveau(sol, avant, profondeur)
    local c = setmetatable({ P = {}, N = {}, D = {}, n = 0, pas = 14 }, Chemin)
    local dos = Vector(-avant.x, -avant.y, 0)
    dos:Normalize()
    for z = -profondeur, -90, c.pas do
        c.n = c.n + 1
        c.P[c.n] = sol + Vector(0, 0, z)
        c.N[c.n] = Vector(dos)
    end
    c.tete = Vector(c.P[c.n])
    c.Ttete = Vector(HAUT)
    c.max = profondeur + 600
    return c
end

--- La tete est en `p` : ajoute les points de passage manquants (tous les `pas` u), retire la queue inutile.
function Chemin:Avancer(p)
    local last = self.P[self.n]
    local d = p:Distance(last)
    if d >= self.pas then
        local k = math.floor(d / self.pas)
        local T = (p - last) / d
        for i = 1, k do
            local q = last + T * (self.pas * i)
            local nrm = Dos(T, self.N[self.n])
            self.n = self.n + 1
            self.P[self.n] = q
            self.N[self.n] = nrm
        end
    end
    if d > 0.5 then self.Ttete = (p - self.P[self.n]):GetNormalized() end
    self.tete = Vector(p)
    -- longueurs depuis la tete
    local D, P = self.D, self.P
    D[self.n] = p:Distance(P[self.n])
    for i = self.n - 1, 1, -1 do D[i] = D[i + 1] + P[i + 1]:Distance(P[i]) end
    -- la queue au-dela de la longueur utile part par paquets (decalage des tableaux rare)
    if self.n > 64 and D[33] > self.max then
        for _ = 1, 32 do table.remove(P, 1) table.remove(self.N, 1) table.remove(D, 1) end
        self.n = self.n - 32
    end
end

local tA, tB = Vector(), Vector()
--- Point du chemin a la longueur `L` depuis la tete : position, tangente (vers la tete), dos, cote.
function Chemin:Repere(L)
    local P, D, n = self.P, self.D, self.n
    local pos, T, nrm
    if L <= D[n] then
        local f = (D[n] > 0.01) and (L / D[n]) or 0
        pos = LerpVector(f, self.tete, P[n])
        T = Vector(self.Ttete)
        nrm = Vector(self.N[n])
    elseif L >= D[1] then
        T = (P[2] - P[1]):GetNormalized()
        pos = P[1] - T * (L - D[1])
        nrm = Vector(self.N[1])
    else
        -- D decroit de 1 a n : recherche du segment [i, i+1] avec D[i+1] <= L <= D[i]
        local lo, hi = 1, n
        while hi - lo > 1 do
            local m = math.floor((lo + hi) / 2)
            if D[m] >= L then lo = m else hi = m end
        end
        local i = lo
        local f = (D[i] - L) / math.max(D[i] - D[i + 1], 0.01)
        pos = LerpVector(f, P[i], P[i + 1])
        -- tangente lissee sur quelques points
        local a, b = P[math.max(i - 2, 1)], P[math.min(i + 3, n)]
        tA:Set(b) tA:Sub(a)
        T = tA:GetNormalized()
        tB:Set(self.N[i]) tB:Mul(1 - f) tB:Add(self.N[i + 1] * f)
        nrm = Vector(tB)
    end
    nrm = nrm - T * T:Dot(nrm)
    nrm:Normalize()
    local cote = nrm:Cross(T)
    return pos, T, nrm, cote
end

-- ── la pose des os ───────────────────────────────────────────────────────────────────────────────────────────
-- Os de la COLONNE (OS_REF) : poses sur le chemin depuis leur pose de reference, epaissis (largeur, hauteur) et
-- etires (longueur). Tous les autres (pattes, machoire, criniere, nageoires) : leur transformation ANIMEE relative
-- a leur parent est gardee, accrochee au parent deja pose (donc epaissie avec lui).

--- Table des os du modele client (une fois) : parent et reference de colonne.
local function InfosOs(csm)
    local nb = csm:GetBoneCount()
    local I = { nb = nb, parent = {}, colonne = {}, nom = {} }
    for i = 0, nb - 1 do
        local nom = csm:GetBoneName(i)
        I.nom[i] = nom
        I.parent[i] = csm:GetBoneParent(i)
        local r = OS_REF[nom]
        if r then
            I.colonne[i] = { s = NEZ_X - r[1], y = r[2], z = r[3],
                c1 = Vector(r[4], r[5], r[6]), c2 = Vector(r[7], r[8], r[9]), c3 = Vector(r[10], r[11], r[12]) }
        end
    end
    return I
end

--- Etat attendu sur le modele client (`csm.ArkRyu`) : chemin, forme, consomme (u de corps deja engloutis a
--- l'impact), temps, os (rempli : position monde de chaque os, pour les effets).
local function Deformer(csm, nb)
    local d = csm.ArkRyu
    if not d or not d.chemin or d.chemin.n < 3 then return end
    local I = d.infos
    if not I then I = InfosOs(csm) d.infos = I end
    local F, ch = d.forme or R.FORME, d.chemin
    local consomme = d.consomme or 0
    local t = d.temps or CurTime()
    local deuxpi = math.pi * 2
    local tous, anim, neuf = d.os, d.anim or {}, d.neuf or {}
    d.anim, d.neuf = anim, neuf
    for i = 0, nb - 1 do
        local M = csm:GetBoneMatrix(i)
        if M then
            local m
            local col = I.colonne[i]
            if col then
                local k, th = Echelles(col.s, F)
                local L = Abscisse(col.s, F) - consomme
                if L < 0 then L, k, th = 0, 0.02, 0.02 end
                local C, T, N, B = ch:Repere(L)
                local A = F.ondule * math.Clamp((L - 220) / 420, 0, 1)
                if A > 0 then C = C + B * (math.sin(L / F.lambda * deuxpi - t * F.omega) * A) end
                local pos = C + B * (col.y * th) + N * ((col.z - AXE_Z) * th)
                local a, b, c = col.c1, col.c2, col.c3
                m = Matrix()
                m:SetForward(T * (a.x * k) + B * (a.y * th) + N * (a.z * th))
                m:SetRight(-(T * (b.x * k) + B * (b.y * th) + N * (b.z * th)))
                m:SetUp(T * (c.x * k) + B * (c.y * th) + N * (c.z * th))
                m:SetTranslation(pos)
            else
                local p = I.parent[i]
                if p and p >= 0 and neuf[p] and anim[p] then
                    m = neuf[p] * (anim[p]:GetInverseTR() * M)
                end
            end
            anim[i] = M
            if m then
                neuf[i] = m
                csm:SetBoneMatrix(i, m)
                if tous then tous[i] = m:GetTranslation() end
            else
                neuf[i] = M
            end
        end
    end
end
R.Deformer = Deformer
R.InfosOs = InfosOs

--- Modele client du dragon (jamais dessine par le moteur : NoDraw, on le dessine nous-memes).
function R.CreerModele(chemin, forme)
    local csm = ClientsideModel(R.MODELE or "models/slayn/arkaia/arkaia_katon_ryu/arkaia_katon_ryu.mdl", RENDERGROUP_BOTH)
    if not IsValid(csm) then return end
    csm:SetNoDraw(true)
    csm:DrawShadow(false)
    csm:SetAngles(angle_zero)
    csm:SetPos(chemin.tete)
    csm.ArkRyu = { chemin = chemin, forme = forme or R.FORME, consomme = 0, os = {} }
    csm:AddCallback("BuildBonePositions", Deformer)
    R.Sequence(csm, "dash_loop", 1)
    return csm
end

--- Sequence jouee par le modele client (cycle avance a la main dans PreparerModele).
function R.Sequence(csm, nom, vitesse)
    local d = csm.ArkRyu
    local seq = csm:LookupSequence(nom)
    if not seq or seq < 0 or d.seqNom == nom then return end
    csm:ResetSequence(seq)
    d.seqNom, d.seqDebut, d.seqDuree = nom, nil, math.max(csm:SequenceDuration(seq), 0.1)
    d.seqVitesse = vitesse or 1
end

--- Avant le dessin : origine, cycle, boite de rendu (tout le corps), cache des os invalide.
function R.PreparerModele(csm, temps)
    local d = csm.ArkRyu
    local ch = d.chemin
    d.temps = temps
    d.seqDebut = d.seqDebut or temps
    csm:SetCycle(((temps - d.seqDebut) * d.seqVitesse / d.seqDuree) % 1)
    csm:SetPos(ch.tete)
    local mi, ma = Vector(-600, -600, -600), Vector(600, 600, 600)
    local L = R.LongueurCorps(d.forme)
    for i = ch.n, 1, -6 do
        if ch.D[i] > L + 200 then break end
        local q = ch.P[i] - ch.tete
        mi.x, mi.y, mi.z = math.min(mi.x, q.x - 400), math.min(mi.y, q.y - 400), math.min(mi.z, q.z - 400)
        ma.x, ma.y, ma.z = math.max(ma.x, q.x + 400), math.max(ma.y, q.y + 400), math.max(ma.z, q.z + 400)
    end
    csm:SetRenderBounds(mi, ma)
    csm:InvalidateBoneCache()
end

-- ── la nappe posee sur le sol (relief), pour l'eruption et le tourbillon ────────────────────────────────────
local NS = 10
local Sol = {}
R.Sol = Sol

--- Grille sous `centre` (demi-cote `demi`) : hauteurs relevees une seule fois.
function Sol.Grille(centre, demi)
    local g = { cx = centre.x, cy = centre.y, cz = centre.z, demi = demi, z = {} }
    local dep, fin = Vector(), Vector()
    for i = 0, NS do
        for j = 0, NS do
            local x, y = (i / NS * 2 - 1) * demi, (j / NS * 2 - 1) * demi
            dep.x, dep.y, dep.z = centre.x + x, centre.y + y, centre.z + 140
            fin.x, fin.y, fin.z = dep.x, dep.y, centre.z - 180
            local tr = util.TraceLine({ start = dep, endpos = fin, mask = MASK_SOLID_BRUSHONLY })
            g.z[i * (NS + 1) + j] = (tr.Hit and not tr.StartSolid) and tr.HitPos.z or centre.z
        end
    end
    return g
end

local vP = Vector()
--- Dessine le materiau courant sur la grille : rotation `rot` (radians), `taille` (1 = la texture couvre la
--- grille), couleur r, g, b, a (0..255), `leve` (u au-dessus du sol).
function Sol.Dessiner(g, rot, taille, r, gg, b, a, leve)
    local c, s = math.cos(rot), math.sin(rot)
    local demi = g.demi
    local inv = 1 / (2 * demi * math.max(taille, 0.01))
    r, gg, b, a = math.Clamp(r, 0, 255), math.Clamp(gg, 0, 255), math.Clamp(b, 0, 255), math.Clamp(a, 0, 255)
    leve = leve or 3
    mesh.Begin(MATERIAL_QUADS, NS * NS)
    for i = 0, NS - 1 do
        for j = 0, NS - 1 do
            for k = 1, 4 do
                local ii = i + ((k == 2 or k == 3) and 1 or 0)
                local jj = j + (k >= 3 and 1 or 0)
                local x, y = (ii / NS * 2 - 1) * demi, (jj / NS * 2 - 1) * demi
                vP.x, vP.y, vP.z = g.cx + x, g.cy + y, g.z[ii * (NS + 1) + jj] + leve
                mesh.Position(vP)
                mesh.TexCoord(0, 0.5 + (c * x - s * y) * inv, 0.5 + (s * x + c * y) * inv)
                mesh.Color(r, gg, b, a)
                mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
end

