-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/lames_ailees/cl_lames_ailees.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ENKETSU, LE SANG D'ENCRE : RENDU. Tout joueur qui porte l'objet a son equipage : deux lames et deux creatures
-- d'encre ailees, modeles client. Rangees, les lames sont croisees dans le dos et les creatures volent librement
-- autour du porteur ; l'arme en main, elles vont prendre les lames dans le dos, les levent au-dessus des epaules et
-- les portent de chaque cote de lui. Les cinq coups et la chaine sont lus sur l'arme (variables reseau, predites
-- chez le porteur) : tout le monde voit la meme chose. Tous les effets sont des traits d'encre dessines ici (contour
-- noir, coeur blanc, effiles comme un coup de pinceau, redessines dix fois par seconde), sans particule a entretenir.
--
-- Repere des poses : (avant, droite, haut) du porteur, origine a ses pieds, avant = son regard a plat.
-- Repere des modeles (banc d'axes du labo) : la pointe de la lame et la face de la creature suivent l'axe Right de
-- l'entite, le plat de la lame et le dessus de la creature son axe Up.
local LA = ARK_LAMES_AILEES

local rigs = {}
LA.Rigs = rigs
-- condition du catalogue de dessin (cl_ark_dessin_joueur.lua)
function LA.Porte(ply) return rigs[ply] ~= nil end

local sin, cos, rad, min, max, floor, Clamp, exp, sqrt = math.sin, math.cos, math.rad, math.min, math.max, math.floor,
    math.Clamp, math.exp, math.sqrt
local PI = math.pi
local CurTime, FrameNumber, IsValid = CurTime, FrameNumber, IsValid

-- les modeles a l'echelle voulue par la creatrice ; LONG = de la garde a la pointe, POMMEAU = de la garde a la
-- gueule de la creature qui tient la lame
local ECH_LAME, ECH_AILEE = 1.2, 1.2
local LONG = 52 * ECH_LAME
local POMMEAU = 21 * ECH_LAME

-- degainage (la prise des creatures tombe a PRISE) et rangement, en secondes
local DEGAINE, PRISE, RENGAINE = 1.0, 0.35, 0.7
local LACHER = 0.85

local function V(f, r, u) return Vector(f, r, u) end
local function N(f, r, u) local v = Vector(f, r, u) v:Normalize() return v end

-- ── POSES ───────────────────────────────────────────────────────────────────

local function Pose() return { p = Vector(), t = Vector(0, 0, 1), n = Vector(1, 0, 0) } end
local function Copier(d, s) d.p:Set(s.p) d.t:Set(s.t) d.n:Set(s.n) end
local function Melanger(d, a, b, x)
    d.p.x = a.p.x + (b.p.x - a.p.x) * x d.p.y = a.p.y + (b.p.y - a.p.y) * x d.p.z = a.p.z + (b.p.z - a.p.z) * x
    d.t.x = a.t.x + (b.t.x - a.t.x) * x d.t.y = a.t.y + (b.t.y - a.t.y) * x d.t.z = a.t.z + (b.t.z - a.t.z) * x
    d.n.x = a.n.x + (b.n.x - a.n.x) * x d.n.y = a.n.y + (b.n.y - a.n.y) * x d.n.z = a.n.z + (b.n.z - a.n.z) * x
    d.t:Normalize() d.n:Normalize()
end

local function Doux(x) return x * x * (3 - 2 * x) end
local function Vif(x) local y = 1 - x return 1 - y * y * y end
local function Elan(x) return x * x end

-- un arc : la garde tourne autour de C dans le plan (u1, u2), la pointe dans le rayon. Le plat de la lame suit la
-- normale du plan, incline de `roulis` degres vers le sens du mouvement : une lame qui tranche a plat, vue de
-- cote, ne serait qu'un trait.
local function Arc(C, u1, u2, rho, a0, a1, roulis)
    u1:Normalize() u2:Normalize()
    local n = u1:Cross(u2) n:Normalize()
    local rl = rad(roulis or 0)
    return { C = C, u1 = u1, u2 = u2, rho = rho, a0 = rad(a0), a1 = rad(a1), n = n, cr = cos(rl), sr = sin(rl) * (a1 >= a0 and 1 or -1) }
end
local function SurArc(d, A, a)
    local c, s = cos(a), sin(a)
    d.t.x = A.u1.x * c + A.u2.x * s d.t.y = A.u1.y * c + A.u2.y * s d.t.z = A.u1.z * c + A.u2.z * s
    d.p.x = A.C.x + d.t.x * A.rho d.p.y = A.C.y + d.t.y * A.rho d.p.z = A.C.z + d.t.z * A.rho
    -- tangente du mouvement : -u1 sin + u2 cos
    local tx, ty, tz = -A.u1.x * s + A.u2.x * c, -A.u1.y * s + A.u2.y * c, -A.u1.z * s + A.u2.z * c
    d.n.x = A.n.x * A.cr + tx * A.sr d.n.y = A.n.y * A.cr + ty * A.sr d.n.z = A.n.z * A.cr + tz * A.sr
    d.n:Normalize()
end
local function PoseArc(A, a) local d = Pose() SurArc(d, A, a) return d end
local function P(p, t, n) return { p = p, t = t, n = n } end

-- LES CINQ COUPS, chacun porte par la lame que la creatrice lui a donnee (1 = gauche, blanche ; 2 = droite, noire) :
-- slash droit a la lame noire, ascendant et gauche a la blanche, plongeant a la noire, croix aux deux. En segments :
-- « vers » une pose (elan), « arc » (le tranchant), « tenir », puis « garde » (retour). Instants en secondes a la
-- cadence de base ; le milieu du tranchant tombe sur le contact du serveur (sh_lames_ailees.lua).
local A1 = Arc(V(12, 0, 52), V(1, 0, 0), V(0, 1, 0.18), 26, -105, 85, 55)    -- de la gauche vers la droite
local A2 = Arc(V(16, -10, 62), V(1, 0, 0), V(0, 0, 1), 20, -75, 125, 35)     -- du sol vers le ciel
local A3 = Arc(V(12, 0, 54), V(1, 0, 0), V(0, -1, 0.18), 26, -105, 85, 55)   -- de la droite vers la gauche
local A4 = Arc(V(46, 18, 52), V(0, 0, 1), V(1, 0, 0), 6, -25, 172)           -- la lame noire plonge au sol
local LEVEE = P(V(20, 22, 96), N(-0.35, -0.1, 1), V(1, 0, 0))
-- la croix : les lames ouvertes en grand se rabattent devant le porteur et se croisent en X a hauteur de poitrine
-- (la gauche part du bas a droite vers le haut a gauche, la droite en miroir)
local CROIX_HAUT = { P(V(14, -50, 84), N(0.05, -0.45, 0.89), V(1, 0, 0)), P(V(14, 50, 84), N(0.05, 0.45, 0.89), V(1, 0, 0)) }
local CROIX_BAS = { P(V(40, 24, 44), N(0.1, -0.7, 0.7), V(1, 0, 0)), P(V(40, -24, 44), N(0.1, 0.7, 0.7), V(1, 0, 0)) }

local SEG = {
    { [2] = { { t1 = 0.10, vers = PoseArc(A1, A1.a0), e = Elan }, { t1 = 0.24, arc = A1, e = Vif }, { t1 = 0.30 }, { t1 = 0.50, garde = true } } },
    { [1] = { { t1 = 0.10, vers = PoseArc(A2, A2.a0), e = Elan }, { t1 = 0.25, arc = A2, e = Vif }, { t1 = 0.31 }, { t1 = 0.52, garde = true } } },
    { [1] = { { t1 = 0.10, vers = PoseArc(A3, A3.a0), e = Elan }, { t1 = 0.24, arc = A3, e = Vif }, { t1 = 0.30 }, { t1 = 0.50, garde = true } } },
    { [2] = { { t1 = 0.18, vers = LEVEE, e = Doux }, { t1 = 0.28, arc = A4, e = Vif }, { t1 = 0.42 }, { t1 = 0.66, garde = true } } },
    { [1] = { { t1 = 0.20, vers = CROIX_HAUT[1], e = Doux }, { t1 = 0.34, vers = CROIX_BAS[1], e = Vif, tranche = true }, { t1 = 0.48 }, { t1 = 0.80, garde = true } },
      [2] = { { t1 = 0.20, vers = CROIX_HAUT[2], e = Doux }, { t1 = 0.34, vers = CROIX_BAS[2], e = Vif, tranche = true }, { t1 = 0.48 }, { t1 = 0.80, garde = true } } },
}
-- la pose de fin d'un segment (debut du suivant)
local function FinSegment(s, debut)
    if s.vers then return s.vers end
    if s.arc then return PoseArc(s.arc, s.arc.a1) end
    return debut
end

-- ── LA GARDE, LE DOS, LE PASSAGE AU-DESSUS DES EPAULES ──────────────────────

local OS_DOS = "ValveBiped.Bip01_Spine2"
local osParModele = {}
local function OsDos(ply)
    local m = ply:GetModel()
    local b = osParModele[m]
    if b == nil then b = ply:LookupBone(OS_DOS) or false osParModele[m] = b end
    return b or nil
end

-- en garde : de chaque cote, la pointe dressee, penchee vers l'avant et un peu vers l'exterieur, qui respire
local function PoseGarde(d, i, t)
    local s = i == 1 and -1 or 1
    d.p.x = 8 + sin(t * 1.3 + i * 2.1) * 1.2
    d.p.y = s * (40 + sin(t * 1.5 + i) * 1.4)
    d.p.z = 46 + sin(t * 2.2 + i * 1.6) * 2.5
    d.t.x, d.t.y, d.t.z = 0.45 + sin(t * 1.7 + i * 1.6) * 0.04, s * 0.15, 0.88 d.t:Normalize()
    d.n.x, d.n.y, d.n.z = 1, 0, 0
end
-- rangees : croisees en X dans le dos, poignees au creux des reins, pointes au-dessus des epaules
local function PoseDos(d, i, dos)
    local s = i == 1 and -1 or 1
    d.p.x = dos.x - 9 d.p.y = dos.y - s * 3 d.p.z = dos.z - 16
    d.t.x, d.t.y, d.t.z = -0.15, s * 0.53, 0.85 d.t:Normalize()
    d.n.x, d.n.y, d.n.z = 1, 0, 0
end
-- en parade (clic droit) : les deux lames croisees en X devant le torse, poignees basses, pointes vers l'autre epaule
local function PoseParade(d, i)
    local s = i == 1 and -1 or 1
    d.p.x, d.p.y, d.p.z = 24, s * 12, 34
    d.t.x, d.t.y, d.t.z = 0.18, -s * 0.6, 0.78 d.t:Normalize()
    d.n.x, d.n.y, d.n.z = 1, 0, 0
end
-- au degainage et au rangement, les creatures levent les lames presque droites au-dessus des epaules
local function PoseHaut(d, i)
    local s = i == 1 and -1 or 1
    d.p.x, d.p.y, d.p.z = -6, s * 24, 92
    d.t.x, d.t.y, d.t.z = 0.06, s * 0.08, 1 d.t:Normalize()
    d.n.x, d.n.y, d.n.z = 1, 0, 0
end

-- ── L'EQUIPAGE ──────────────────────────────────────────────────────────────

local HIST = 26
local NB_TRAITS = 10
local function NouveauRig(arme)
    local r = { lames = {}, ailees = {}, os = {}, loc = { Pose(), Pose() }, out = { Pose(), Pose() },
        garde = { Pose(), Pose() }, dos = { Pose(), Pose() }, haut = { Pose(), Pose() }, de = { Pose(), Pose() },
        tmp = Pose(), dch = Pose(), coupVu = -1, starts = { {}, {} }, tranche = { false, false },
        hist = { {}, {} }, hi = { 0, 0 }, monde = { { g = Vector(), t = Vector(), n = Vector() }, { g = Vector(), t = Vector(), n = Vector() } },
        cr = {}, traits = {}, prochainTrait = { 0, 0 }, surge = -10, fxFait = -1,
        etat = arme and 2 or 0, t0 = 0, depuis = arme and 2 or 0, vu = 0, calcule = 0, dernier = 0 }
    for i = 1, 2 do
        for k = 1, HIST do r.hist[i][k] = { g = Vector(), t = Vector(), at = -10, v = 0, coupe = false } end
        r.cr[i] = { pos = Vector(), vel = Vector(), face = Vector(1, 0, 0), droite = Vector(1, 0, 0), haut = Vector(0, 0, 1),
            prec = Vector(), flap = i * 2.1, phase = i * 2.1 + math.Rand(0, 3), h = arme and 1 or 0, pret = false, goutte = 0 }
    end
    for k = 1, NB_TRAITS do r.traits[k] = { lame = 1, t0 = -10, vie = 0.1, x1 = 0, y1 = 0, z1 = 0, x2 = 0, y2 = 0, z2 = 0, graine = 0 } end
    return r
end

local function Liberer(ply)
    local r = rigs[ply]
    if not r then return end
    for i = 1, 2 do
        if IsValid(r.lames[i]) then r.lames[i]:Remove() end
        if IsValid(r.ailees[i]) then r.ailees[i]:Remove() end
    end
    rigs[ply] = nil
end

local function Arme(ply)
    local w = ply:GetActiveWeapon()
    if IsValid(w) and w:GetClass() == LA.CLASSE then return w end
end

-- 5 fois par seconde : qui porte l'equipage, et assez pres pour qu'on le voie
timer.Create("ArkLamesAilees_Equipages", 0.2, 0, function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local ici = lp:GetPos()
    for _, ply in ipairs(player.GetAll()) do
        -- un porteur invisible (toutes les invisibilites) ne laisse pas flotter ses lames
        local arme = Arme(ply) ~= nil
        local veut = ply:Alive() and not ply:IsDormant() and ply:GetPos():DistToSqr(ici) < 3000 * 3000
            and (arme or ply:GetNWString("ArkMainItem", "") == LA.OBJET)
            and not (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(ply))
        if veut and not rigs[ply] then rigs[ply] = NouveauRig(arme)
        elseif not veut and rigs[ply] then Liberer(ply) end
    end
    for ply in pairs(rigs) do if not IsValid(ply) then Liberer(ply) end end
end)

-- au plus un modele client cree par image (les charger tous d'un coup fait un a-coup)
local creesA = 0
local function Modele(mdl, echelle)
    if creesA == FrameNumber() then return nil end
    creesA = FrameNumber()
    local e = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
    if not IsValid(e) then return nil end
    e:SetNoDraw(true)
    if echelle then e:SetModelScale(echelle) end
    return e
end

-- ── CALCUL DES POSES ────────────────────────────────────────────────────────

local O, F, R = Vector(), Vector(), Vector()
local HAUT_MONDE = Vector(0, 0, 1)
local function Repere(ply)
    O:Set(ply:GetPos())
    local y = rad(ply:EyeAngles().y)
    F.x, F.y, F.z = cos(y), sin(y), 0
    R.x, R.y, R.z = sin(y), -cos(y), 0
end
local function VersMonde(out, l) out.x = O.x + F.x * l.x + R.x * l.y out.y = O.y + F.y * l.x + R.y * l.y out.z = O.z + l.z end
local function DirMonde(out, l) out.x = F.x * l.x + R.x * l.y out.y = F.y * l.x + R.y * l.y out.z = l.z end
local function VersLocal(out, w)
    local dx, dy = w.x - O.x, w.y - O.y
    out.x, out.y, out.z = dx * F.x + dy * F.y, dx * R.x + dy * R.y, w.z - O.z
end
local function DirLocal(out, w) out.x, out.y, out.z = w.x * F.x + w.y * F.y, w.x * R.x + w.y * R.y, w.z end

-- ── LES LAMES RANGEES, ATTACHEES AU HAUT DU DOS (10/11/2026, retour du joueur) ─────────────────────────────
--
-- Rangees, les lames etaient posees dans le repere du regard a plat, a partir de la seule position de Spine2 : elles
-- ne suivaient ni le penche ni le roulis du buste, et a la course elles partaient dans tous les sens, comme
-- accrochees aux jambes. Elles sont maintenant posees dans le repere du HAUT DU DOS : origine sur Spine4, haut le
-- long de la colonne (Spine1 -> Spine4), droite d'une clavicule a l'autre, avant perpendiculaire. Il bouge avec le
-- buste. Un modele sans ces os garde l'ancienne pose.
local OS_HAUT = { "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_Spine2" }
local OS_BAS = { "ValveBiped.Bip01_Spine1", "ValveBiped.Bip01_Spine", "ValveBiped.Bip01_Pelvis" }
local osCorps = {}
local function Premier(ply, noms)
    for _, nom in ipairs(noms) do
        local b = ply:LookupBone(nom)
        if b then return b end
    end
end
local function OsCorps(ply)
    local mdl = ply:GetModel()
    local o = osCorps[mdl]
    if o == nil then
        o = { haut = Premier(ply, OS_HAUT), bas = Premier(ply, OS_BAS),
            g = ply:LookupBone("ValveBiped.Bip01_L_Clavicle"), d = ply:LookupBone("ValveBiped.Bip01_R_Clavicle") }
        if not (o.haut and o.bas and o.g and o.d) then o = false end
        osCorps[mdl] = o
    end
    return o or nil
end

-- le repere du haut du dos du porteur, dans CORPS_P (origine) et CORPS_F / CORPS_R / CORPS_U (avant, droite, haut)
local CORPS_P, CORPS_F, CORPS_R, CORPS_U = Vector(), Vector(), Vector(), Vector()
local function CorpsDos(ply)
    local o = OsCorps(ply)
    if not o then return false end
    local mh, mb, mg, md = ply:GetBoneMatrix(o.haut), ply:GetBoneMatrix(o.bas), ply:GetBoneMatrix(o.g), ply:GetBoneMatrix(o.d)
    if not (mh and mb and mg and md) then return false end
    local haut = mh:GetTranslation()
    local u = haut - mb:GetTranslation()
    local r = md:GetTranslation() - mg:GetTranslation()
    if u:LengthSqr() < 1 or r:LengthSqr() < 1 then return false end
    u:Normalize()
    r = r - u * r:Dot(u)
    if r:LengthSqr() < 0.01 then return false end
    r:Normalize()
    CORPS_P:Set(haut) CORPS_U:Set(u) CORPS_R:Set(r)
    CORPS_F:Set(u:Cross(r))
    return true
end

-- rangees : croisees en X dans le dos, poignees au creux des reins, pointes au-dessus des epaules (meme dessin
-- qu'avant, en avant / droite / haut du repere du dos, depuis Spine4)
local DOS_GARDE = { V(-9, 3, -22), V(-9, -3, -22) }
local DOS_POINTE = { N(-0.15, -0.53, 0.85), N(-0.15, 0.53, 0.85) }
local function PoseDosCorps(d, i)
    local g, t = DOS_GARDE[i], DOS_POINTE[i]
    VersLocal(d.p, CORPS_P + CORPS_F * g.x + CORPS_R * g.y + CORPS_U * g.z)
    DirLocal(d.t, CORPS_F * t.x + CORPS_R * t.y + CORPS_U * t.z)
    DirLocal(d.n, CORPS_F)
end

-- ── LA PLACE DANS LE DOS, REGLABLE (10/11/2026, retours du joueur : « elle vole derriere mon dos », puis « deplacer
-- chaque lame une par une ») ────────────────────────────────────────────────────────────────────────────────────
--
-- Comme pour les autres lames : clic droit sur l'objet dans l'inventaire, « Modifier la position ». Une poignee par
-- lame, comme les deux pieces de Kabutowari : mode « Lame blanche » (cle "back", la lame gauche) et « Lame noire »
-- (cle "back2", la droite). Chaque poignee est posee dans le repere du haut du dos (composition "fru" de
-- cl_ark_gizmo3d.lua : x en avant, y a droite, z en haut), au milieu de sa lame par defaut ; sa lame la suit en
-- position et en rotation. Sans reglage rien ne bouge. La taille n'est pas proposee (les lames gardent la leur).
local DOS_CLE = { "back", "back2" }
local DOS_NOM = { "Lame blanche", "Lame noire" }
local DOS_POS0 = { Vector(-13.6, -13.3, 4.2), Vector(-13.6, 13.3, 4.2) }
local DOS_ANG0 = Angle(0, 0, 0)
local function DefautDos(i)
    local p0 = DOS_POS0[i]
    return { x = p0.x, y = p0.y, z = p0.z, p = DOS_ANG0.p, w = DOS_ANG0.y, r = DOS_ANG0.r, s = 1 }
end

local function AngleFru(base, p, w, r)
    local a = Angle(base.p, base.y, base.r)
    a:RotateAroundAxis(a:Up(), w)
    a:RotateAroundAxis(a:Right(), p)
    a:RotateAroundAxis(a:Forward(), r)
    return a
end
local function PointFru(pos, ang, x, y, z) return pos + ang:Forward() * x + ang:Right() * y + ang:Up() * z end

-- le reglage qui fait autorite (perso > global, sh_sword_offsets.lua), ou celui en cours d'edition chez soi
local function ReglageDos(ply, cle)
    if ply == LocalPlayer() and ArkSwordEditing and ArkSwordEditing.itemID == LA.OBJET then return ArkSwordEditing[cle] end
    if ArkSwordOffsets and ArkSwordOffsets.GetEffectiveSource then return ArkSwordOffsets:GetEffectiveSource(ply, LA.OBJET, cle) end
end

local gw, tw, nw = Vector(), Vector(), Vector()
local function DeplacerLame(d, v, p0, ba)
    local x, y, z = tonumber(v.x) or 0, tonumber(v.y) or 0, tonumber(v.z) or 0
    local p, w, rl = tonumber(v.p) or 0, tonumber(v.w) or 0, tonumber(v.r) or 0
    if x == p0.x and y == p0.y and z == p0.z and p == DOS_ANG0.p and w == DOS_ANG0.y and rl == DOS_ANG0.r then return end
    local P0, A0 = PointFru(CORPS_P, ba, p0.x, p0.y, p0.z), AngleFru(ba, DOS_ANG0.p, DOS_ANG0.y, DOS_ANG0.r)
    local P1, A1 = PointFru(CORPS_P, ba, x, y, z), AngleFru(ba, p, w, rl)
    VersMonde(gw, d.p) DirMonde(tw, d.t) DirMonde(nw, d.n)
    -- la lame dans le repere de sa poignee par defaut, reposee dans celui de sa poignee reglee
    local lp = WorldToLocal(gw, angle_zero, P0, A0)
    local lt = WorldToLocal(P0 + tw, angle_zero, P0, A0)
    local ln = WorldToLocal(P0 + nw, angle_zero, P0, A0)
    VersLocal(d.p, LocalToWorld(lp, angle_zero, P1, A1))
    DirLocal(d.t, LocalToWorld(lt, angle_zero, P1, A1) - P1)
    DirLocal(d.n, LocalToWorld(ln, angle_zero, P1, A1) - P1)
    d.t:Normalize() d.n:Normalize()
end
local function DeplacerDos(ply, r)
    local ba
    for i = 1, 2 do
        local v = ReglageDos(ply, DOS_CLE[i])
        if istable(v) then
            ba = ba or CORPS_F:AngleEx(CORPS_U)
            DeplacerLame(r.dos[i], v, DOS_POS0[i], ba)
        end
    end
end

-- les poignees, dans le meme repere que les lames (haut du dos)
local function AncreDos()
    local lp = LocalPlayer()
    if not IsValid(lp) or not CorpsDos(lp) then return end
    return Vector(CORPS_P), CORPS_F:AngleEx(CORPS_U)
end

-- L'editeur des epees, pour Enketsu : une poignee par lame (en main, ce sont les creatures qui tiennent les lames : le
-- mode Main n'a pas de sens), sans taille ni fantome (ce sont les vraies lames qui bougent), et toujours sauvegarde
-- en reglage perso du personnage.
local function EditeurEnketsu()
    local orig, G = LA.EditeurEpees, ARK_GIZMO3D
    if not orig or not G or not G.Open then return end
    local ouvrir = G.Open
    G.Open = function(o)
        G.Open = ouvrir
        if istable(o) and istable(o.modes) and ArkSwordEditing then
            local modes, values = {}, {}
            for i = 1, 2 do
                local cle = DOS_CLE[i]
                -- chaque poignee part du reglage sauve, sinon du milieu de sa lame
                local sauve = ArkSwordOffsets and ArkSwordOffsets.GetEffectiveSource
                    and ArkSwordOffsets:GetEffectiveSource(LocalPlayer(), LA.OBJET, cle)
                local v = istable(sauve) and table.Copy(sauve) or DefautDos(i)
                v.s = 1
                ArkSwordEditing[cle] = v
                values[cle] = v
                modes[i] = { key = cle, label = DOS_NOM[i], composition = "fru", freezeAnchor = true,
                    defaults = DefautDos(i), getAnchor = AncreDos }
            end
            o.modes, o.values = modes, values
            o.extras = nil
            o.drawGhost = nil
            o.onSave = function()
                if not ArkSwordEditing or not ArkSwordEditing.back then return end
                net.Start("ARK_Sword_SaveOffsets")
                    net.WriteString(LA.OBJET)
                    net.WriteString(util.TableToJSON({ back = ArkSwordEditing.back, back2 = ArkSwordEditing.back2 }))
                net.SendToServer()
                chat.AddText(Color(120, 220, 120), "[Position Épée] Place des lames rangées sauvegardée (visible par tous).")
            end
        end
        return ouvrir(o)
    end
    local ok, err = pcall(orig, LA.OBJET)
    G.Open = ouvrir
    if not ok then ErrorNoHalt(tostring(err) .. "\n") return end
    local lp = LocalPlayer()
    if IsValid(lp) and Arme(lp) then
        chat.AddText(Color(232, 230, 222), "[Enketsu] Range tes lames pour les voir bouger dans ton dos.")
    end
end

-- branche Enketsu sur l'editeur des epees (global de cl_sword_offset_editor.lua, charge avant ou apres ce fichier)
local function BrancherEditeur()
    local actuel = ArkSword_OpenOffsetEditor
    if not actuel then return end
    -- au rechargement de ce fichier, le global est notre ancien branchement : l'original reste celui garde
    if actuel ~= LA.EditeurBranche then LA.EditeurEpees = actuel end
    LA.EditeurBranche = function(id)
        if id == LA.OBJET then return EditeurEnketsu() end
        return LA.EditeurEpees(id)
    end
    ArkSword_OpenOffsetEditor = LA.EditeurBranche
end
BrancherEditeur()
hook.Add("InitPostEntity", "ArkLamesAilees_Editeur", BrancherEditeur)

-- un nouveau coup : la pose de depart de chaque segment, a partir de la ou est la lame
local function PreparerCoup(r, k)
    for i = 1, 2 do
        local segs = SEG[k] and SEG[k][i]
        local st = r.starts[i]
        for j = 1, #st do st[j] = nil end
        if segs then
            local p = Pose() Copier(p, r.loc[i])
            st[1] = p
            for j = 1, #segs - 1 do st[j + 1] = FinSegment(segs[j], st[j]) end
        end
    end
end

-- la pose locale de la lame i pendant le coup k, a tau secondes (cadence de base)
local function PoseCoup(r, i, k, tau, d)
    local segs = SEG[k] and SEG[k][i]
    if not segs or tau >= segs[#segs].t1 then return false end
    local t0 = 0
    for j, s in ipairs(segs) do
        if tau < s.t1 then
            local x = Clamp((tau - t0) / (s.t1 - t0), 0, 1)
            local a = r.starts[i][j]
            if s.arc then SurArc(d, s.arc, s.arc.a0 + (s.arc.a1 - s.arc.a0) * s.e(x))
            elseif s.vers then Melanger(d, a, s.vers, s.e(x))
            elseif s.garde then Melanger(d, a, r.garde[i], Doux(x))
            else Copier(d, a) end
            return true, (s.arc or s.tranche) and true or false
        end
        t0 = s.t1
    end
    return false
end

-- LA CHAINE part de la pointe de la lame noire : la lame se leve a droite, pointee sur la tete de la chaine, se tend
-- pendant le tirage, puis revient en garde. La tete : en vol, accrochee a la cible, ou qui se retracte (ratee).
local CHAINE_RETOUR = 0.3
local LANCER = V(22, 30, 62)
local tete = Vector()
local function TeteChaine(w, now)
    local debut = w:GetChaineDebut()
    local acc, rate, fin = w:GetChaineAccroche(), w:GetChaineRate(), w:GetChaineFin()
    local cible = w:GetChaineCible()
    if acc > 0 and IsValid(cible) then
        tete:Set(cible:WorldSpaceCenter())
        return "tire"
    end
    if rate > 0 then
        tete:Set(w:GetChaineBout())
        return "ratee"
    end
    if fin >= debut then return nil end
    local ab = LA.Capacite() or {}
    local l = min((tonumber(ab.vitesse) or 2600) * (now - debut), tonumber(ab.portee) or 900)
    local dep, dir = w:GetChaineDepart(), w:GetChaineDir()
    tete.x, tete.y, tete.z = dep.x + dir.x * l, dep.y + dir.y * l, dep.z + dir.z * l
    return "vol"
end

local function PoseChaine(r, w, now, d)
    local debut = w:GetChaineDebut()
    if debut <= 0 then return false end
    if r.chaineVue ~= debut then r.chaineVue = debut Copier(r.dch, r.loc[2]) end
    local fin, rate = w:GetChaineFin(), w:GetChaineRate()
    local retour
    if rate > 0 then retour = Clamp((now - rate - CHAINE_RETOUR) / 0.3, 0, 1)
    elseif fin >= debut then retour = Clamp((now - fin) / 0.3, 0, 1) end
    if retour and retour >= 1 then return false end
    local etat = TeteChaine(w, now)
    local loc = r.tmp
    if etat then
        VersLocal(loc.t, tete)
        loc.t.x, loc.t.y, loc.t.z = loc.t.x - LANCER.x, loc.t.y - LANCER.y, loc.t.z - LANCER.z
        loc.t:Normalize()
        r.visee = r.visee or Vector()
        r.visee:Set(loc.t)
    elseif r.visee then
        loc.t:Set(r.visee)
    else
        loc.t.x, loc.t.y, loc.t.z = 1, 0, 0
    end
    loc.p:Set(LANCER)
    -- tendue : la lame tire en arriere et vibre
    if etat == "tire" and fin < debut then
        local k = 8 + sin(now * 30) * 1.5
        loc.p.x, loc.p.y, loc.p.z = loc.p.x - loc.t.x * k, loc.p.y - loc.t.y * k, loc.p.z - loc.t.z * k
    end
    loc.n.x, loc.n.y, loc.n.z = 0, 0, 1
    -- la lame part vite vers sa visee, et revient en garde a la fin
    local entree = Clamp((now - debut) / 0.1, 0, 1)
    if retour and retour > 0 then Melanger(d, loc, r.garde[2], Doux(retour))
    elseif entree < 1 then Melanger(d, r.dch, loc, Doux(entree))
    else Copier(d, loc) end
    return true
end

-- le corps de la lame au repos selon l'etat : rangee, degainee (prise, montee, descente), en garde, rangee
local function PoseRepos(r, i, now, d)
    local e = r.etat
    if e == 0 then Copier(d, r.dos[i]) return end
    if e == 2 then Copier(d, r.garde[i]) return end
    if e == 1 then
        local f = (now - r.t0) / DEGAINE
        local depart = r.depuis == 0 and r.dos[i] or r.de[i]
        if f < PRISE then Copier(d, depart)
        elseif f < 0.62 then Melanger(d, depart, r.haut[i], Doux((f - PRISE) / (0.62 - PRISE)))
        else Melanger(d, r.haut[i], r.garde[i], Doux(Clamp((f - 0.62) / 0.38, 0, 1))) end
        return
    end
    local f = (now - r.t0) / RENGAINE
    local depart = r.depuis == 2 and r.garde[i] or r.de[i]
    if f < 0.45 then Melanger(d, depart, r.haut[i], Doux(f / 0.45))
    else Melanger(d, r.haut[i], r.dos[i], Doux(Clamp((f - 0.45) / 0.55, 0, 1))) end
end

-- une transition : on part de la ou sont les lames
local function Changer(r, etat, now)
    r.depuis = r.etat
    r.etat, r.t0 = etat, now
    for i = 1, 2 do Copier(r.de[i], r.loc[i]) end
end

-- ── LES CREATURES ───────────────────────────────────────────────────────────

-- ressort amorti critique, en sous-pas pour rester stable quand il est raide
local function Ressort(pos, vel, cible, k, dt)
    local pas = Clamp(math.ceil(dt * 240), 1, 10)
    local h = dt / pas
    local am = 2 * sqrt(k)
    for _ = 1, pas do
        vel.x = vel.x + ((cible.x - pos.x) * k - vel.x * am) * h
        vel.y = vel.y + ((cible.y - pos.y) * k - vel.y * am) * h
        vel.z = vel.z + ((cible.z - pos.z) * k - vel.z * am) * h
        pos.x, pos.y, pos.z = pos.x + vel.x * h, pos.y + vel.y * h, pos.z + vel.z * h
    end
end

-- en vol libre, chacune tourne autour du porteur dans son sens, a sa vitesse, en montant et descendant
local orbite = Vector()
local function Orbite(c, i, now)
    local ph = c.phase
    local t = now * (i == 1 and 0.9 or 1.15) + ph
    local ray = 46 + sin(t * 1.7 + ph) * 8 + sin(t * 4.3) * 1.5
    local h = 60 + sin(t * 1.3 + ph * 2) * 14 + sin(t * 3.1) * 3
    local a = t * (i == 1 and 1 or -1)
    orbite.x, orbite.y, orbite.z = O.x + cos(a) * ray, O.y + sin(a) * ray, O.z + h
    return orbite
end

local pommeau, voulu = Vector(), Vector()
local function Creature(r, i, c, now, dt, tenir, voler)
    local mw = r.monde[i]
    pommeau.x = mw.g.x - mw.t.x * POMMEAU - mw.n.x * 2
    pommeau.y = mw.g.y - mw.t.y * POMMEAU - mw.n.y * 2
    pommeau.z = mw.g.z - mw.t.z * POMMEAU - mw.n.z * 2
    local cible = voler and pommeau or Orbite(c, i, now)
    if not c.pret or c.pos:DistToSqr(cible) > 800 * 800 then
        c.pos:Set(tenir and pommeau or cible) c.vel:Zero() c.prec:Set(c.pos) c.pret = true
    end
    c.h = Clamp(c.h + (tenir and dt / 0.1 or -dt / 0.2), 0, 1)
    if c.h >= 1 then
        -- tenue : collee au pommeau, elle garde la vitesse de la lame pour repartir avec son elan
        if dt > 0 then
            c.vel.x, c.vel.y, c.vel.z = (pommeau.x - c.pos.x) / dt, (pommeau.y - c.pos.y) / dt, (pommeau.z - c.pos.z) / dt
            local v = c.vel:Length()
            if v > 600 then c.vel:Mul(600 / v) end
        end
        c.pos:Set(pommeau)
    else
        Ressort(c.pos, c.vel, cible, voler and 220 or 60, dt)
        if c.h > 0 then
            c.pos.x = c.pos.x + (pommeau.x - c.pos.x) * c.h
            c.pos.y = c.pos.y + (pommeau.y - c.pos.y) * c.h
            c.pos.z = c.pos.z + (pommeau.z - c.pos.z) * c.h
        end
    end
    local spd = c.vel:Length()
    c.flap = c.flap + dt * ((c.h > 0.5) and (22 + min(spd, 600) * 0.03) or 14)

    -- le regard : dans le sens du vol, sinon dans celui du porteur ; il monte et descend avec les ailes
    if spd > 20 then
        voulu.x, voulu.y, voulu.z = c.vel.x, c.vel.y, Clamp(c.vel.z * 0.4, -spd * 0.5, spd * 0.5)
    else
        voulu:Set(F)
    end
    voulu:Normalize()
    local k = 1 - exp(-8 * dt)
    c.face.x, c.face.y, c.face.z = c.face.x + (voulu.x - c.face.x) * k, c.face.y + (voulu.y - c.face.y) * k, c.face.z + (voulu.z - c.face.z) * k
    c.face:Normalize()
    local g = sin(c.flap - 0.6) * rad(25)
    local cg, sg = cos(g), sin(g)
    -- libre : face penchee de g vers le haut ; tenue : face = plat de la lame, dessus = la lame
    local fx, fy, fz = c.face.x * cg, c.face.y * cg, c.face.z * cg + sg
    local ux, uy, uz = -c.face.x * sg, -c.face.y * sg, cg - c.face.z * sg
    local h = c.h
    c.droite.x, c.droite.y, c.droite.z = fx + (mw.n.x - fx) * h, fy + (mw.n.y - fy) * h, fz + (mw.n.z - fz) * h
    c.droite:Normalize()
    c.haut.x, c.haut.y, c.haut.z = ux + (mw.t.x - ux) * h, uy + (mw.t.y - uy) * h, uz + (mw.t.z - uz) * h
    local d = c.haut:Dot(c.droite)
    c.haut.x, c.haut.y, c.haut.z = c.haut.x - c.droite.x * d, c.haut.y - c.droite.y * d, c.haut.z - c.droite.z * d
    if c.haut:LengthSqr() < 0.01 then c.haut:Set(HAUT_MONDE) end
    c.haut:Normalize()
end

local function Calculer(ply, r, now)
    if r.calcule == FrameNumber() then return end
    r.calcule = FrameNumber()
    local dt = now - r.dernier
    if dt > 0.5 or dt < 0 then
        dt = 0
        for i = 1, 2 do r.cr[i].pret = false end
    end
    dt = min(dt, 0.1)
    r.dernier = now
    Repere(ply)
    local w = Arme(ply)

    -- l'etat de l'equipage : rangee (0), degainage (1), garde (2), rangement (3)
    if w and (r.etat == 0 or r.etat == 3) then Changer(r, 1, now)
    elseif not w and (r.etat == 1 or r.etat == 2) then Changer(r, 3, now) end
    if r.etat == 1 and now - r.t0 >= DEGAINE then r.etat = 2 end
    if r.etat == 3 and now - r.t0 >= RENGAINE then r.etat = 0 end

    local b = OsDos(ply)
    local m = b and ply:GetBoneMatrix(b)
    local dos = r.tmp.p
    if m then VersLocal(dos, m:GetTranslation()) else dos.x, dos.y, dos.z = 0, 0, 52 end
    local corps = CorpsDos(ply)
    for i = 1, 2 do
        PoseGarde(r.garde[i], i, now)
        if corps then PoseDosCorps(r.dos[i], i) else PoseDos(r.dos[i], i, dos) end
        PoseHaut(r.haut[i], i)
    end
    if corps then DeplacerDos(ply, r) end

    local k, debut = 0, 0
    if w then k, debut = w:GetCoup(), w:GetCoupDebut() end
    if w and k > 0 and debut ~= r.coupVu then
        r.coupVu = debut
        PreparerCoup(r, k)
        r.coupK = k
    end
    local tau = (now - debut) / LA.Cadence()
    for i = 1, 2 do
        local d = r.out[i]
        local enCoup, tranche = false, false
        if w and k > 0 and r.coupK == k and tau >= 0 then enCoup, tranche = PoseCoup(r, i, k, tau, d) end
        if i == 2 and w and PoseChaine(r, w, now, d) then enCoup, tranche = true, false end
        if not enCoup then
            PoseRepos(r, i, now, d)
            -- parade : les lames viennent se croiser devant le torse en un dixieme de seconde
            if r.etat == 2 and ply:GetNWBool("ArkEnketsuParade", false) then
                r.pp = r.pp or { Pose(), Pose() }
                r.paradeT = r.paradeT or now
                PoseParade(r.pp[i], i)
                Melanger(d, d, r.pp[i], Doux(Clamp((now - r.paradeT) / 0.1, 0, 1)))
            elseif i == 2 then
                r.paradeT = nil
            end
        end
        r.tranche[i] = tranche
        Copier(r.loc[i], d)
        local mw = r.monde[i]
        VersMonde(mw.g, d.p) DirMonde(mw.t, d.t) DirMonde(mw.n, d.n)
        -- le plat, perpendiculaire a la pointe
        local dd = mw.n:Dot(mw.t)
        mw.n.x, mw.n.y, mw.n.z = mw.n.x - mw.t.x * dd, mw.n.y - mw.t.y * dd, mw.n.z - mw.t.z * dd
        if mw.n:LengthSqr() < 0.01 then mw.n:Set(HAUT_MONDE) end
        mw.n:Normalize()
    end

    -- les creatures : elles tiennent les lames en garde, vont les prendre au degainage, les lachent au rangement
    local f1 = (now - r.t0) / DEGAINE
    local f3 = (now - r.t0) / RENGAINE
    for i = 1, 2 do
        local tenir = r.etat == 2 or (r.etat == 1 and f1 >= PRISE) or (r.etat == 3 and f3 < LACHER)
        local voler = tenir or (r.etat == 1 and f1 < PRISE)
        Creature(r, i, r.cr[i], now, dt, tenir, voler)
    end
    -- la prise : une giclee d'encre a chaque pommeau
    if r.etat == 1 and f1 >= PRISE and r.prise ~= r.t0 then
        r.prise = r.t0
        r.surge = now
        LA.TacheEncre("gouttes", r.cr[1].pos, 0.5, 12, 200)
        LA.TacheEncre("gouttes", r.cr[2].pos, 0.5, 12, 200)
        LA.TacheEncre("tache", r.cr[1].pos, 0.22, 7, 5.5)
        LA.TacheEncre("tache", r.cr[2].pos, 0.22, 7, 5.5)
    end
end

-- ── LES MODELES ─────────────────────────────────────────────────────────────

-- les ailes battent en vague, de l'epaule au bout (retard de phase par os). Banc des os (labo) : le roulis du MEME
-- signe des deux cotes leve les deux ailes ensemble (les reperes des deux ailes sont deja en miroir) ; un roulis
-- positif de la machoire ouvre la gueule.
local AILES = {
    { "wing_base_L", "wing_base_R", 35, 0 },
    { "wing_uparm_L", "wing_uparm_R", 15, 0.5 },
    { "wing_elbow1L", "wing_elbow1R", 12, 1.0 },
    { "wing_lowarm1L", "wing_lowarm1R", 10, 1.5 },
}
local function OsCreature(e)
    local o = { ailes = {} }
    for j, a in ipairs(AILES) do o.ailes[j] = { e:LookupBone(a[1]), e:LookupBone(a[2]) } end
    o.machoire = e:LookupBone("head_atk_low")
    return o
end

local aileA, machA = Angle(), Angle()
local function Battre(e, o, flap, ouverte)
    for j, a in ipairs(AILES) do
        local ids = o.ailes and o.ailes[j]
        if ids then
            aileA.p, aileA.y, aileA.r = 0, 0, sin(flap - a[4]) * a[3]
            if ids[1] then e:ManipulateBoneAngles(ids[1], aileA) end
            if ids[2] then e:ManipulateBoneAngles(ids[2], aileA) end
        end
    end
    machA.p, machA.y, machA.r = 0, 0, 6 + ouverte * 26
    if o.machoire then e:ManipulateBoneAngles(o.machoire, machA) end
end

local fwd = Vector()
local function Orienter(e, pos, droite, haut)
    fwd.x = haut.y * droite.z - haut.z * droite.y
    fwd.y = haut.z * droite.x - haut.x * droite.z
    fwd.z = haut.x * droite.y - haut.y * droite.x
    e:SetPos(pos)
    e:SetAngles(fwd:AngleEx(haut))
    -- les os suivent la pose et les ailes de cette image (modele dessine a la main)
    e:InvalidateBoneCache()
end

local vu = setmetatable({}, { __mode = "k" })
hook.Add("PostPlayerDraw", "ArkLamesAilees_Dessin", function(ply, flags)
    local r = rigs[ply]
    if not r or ARK_PasseRefraction then return end
    -- une arme, pas une decoration : seule la distance des equipages (3000 u, plus haut) la coupe
    if ARK_PorteCulled and ARK_PorteCulled(ply) then return end
    if ARK_UneFoisParVue and ARK_UneFoisParVue(vu, ply, flags) then return end
    local now = CurTime()
    Calculer(ply, r, now)
    r.vu = FrameNumber()
    for i = 1, 2 do
        local lame, ailee = r.lames[i], r.ailees[i]
        if not IsValid(lame) then r.lames[i] = Modele(LA.LAMES[i], ECH_LAME) lame = r.lames[i] end
        if not IsValid(ailee) then
            r.ailees[i] = Modele(LA.AILEES[i], ECH_AILEE) ailee = r.ailees[i]
            if IsValid(ailee) then r.os[i] = OsCreature(ailee) end
        end
        local mw = r.monde[i]
        if IsValid(lame) then
            Orienter(lame, mw.g, mw.t, mw.n)
            lame:DrawModel()
        end
        -- l'enfant sorti par l'Inkuton : Meiyun / Meiyin (sub_inkuton_enfants) : l'arme ne le dessine plus
        local EF = ARK_INKUTON_ENFANTS
        if IsValid(ailee) and not (EF and EF.Absente and EF.Absente(ply, i)) then
            local c = r.cr[i]
            Orienter(ailee, c.pos, c.droite, c.haut)
            Battre(ailee, r.os[i] or {}, c.flap, r.tranche[i] and 1 or 0)
            -- des creatures d'encre : jamais noircies par l'ombre du decor
            render.SuppressEngineLighting(true)
            render.ResetModelLighting(1, 1, 1)
            ailee:DrawModel()
            render.SuppressEngineLighting(false)
        end
    end
end)

-- ── L'ENCRE ─────────────────────────────────────────────────────────────────

local MAT_ENCRE = CreateMaterial("ArkEnketsu_Encre", "UnlitGeneric", {
    ["$basetexture"] = "color/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
    ["$translucent"] = "1", ["$nocull"] = "1",
})
local NOIR, PAPIER = Color(12, 12, 16), Color(246, 244, 238)
local cN, cP = Color(12, 12, 16), Color(246, 244, 238)

-- bruit fixe (meme trait sur quelques images) et « bouillonnement » des traits, redessines dix fois par seconde
local function Hasard(n)
    local x = sin(n * 12.9898 + 78.233) * 43758.5453
    return x - floor(x)
end
local function Bouillon(id) return floor(CurTime() * 10) * 17.31 + id * 3.7 end

local pts = {}
for k = 1, 96 do pts[k] = Vector() end
local oeil = Vector()
local tmpV, axeA, axeB = Vector(), Vector(), Vector()

-- deux axes perpendiculaires a une direction (pas d'Angle, pas d'allocation)
local function Axes(d)
    axeA.x, axeA.y, axeA.z = d.y, -d.x, 0
    if axeA:LengthSqr() < 1e-4 then axeA.x, axeA.y, axeA.z = 0, d.z, -d.y end
    axeA:Normalize()
    axeB.x = d.y * axeA.z - d.z * axeA.y
    axeB.y = d.z * axeA.x - d.x * axeA.z
    axeB.z = d.x * axeA.y - d.y * axeA.x
    axeB:Normalize()
end

-- UN TRAIT D'ENCRE sur les n premiers points : contour noir, coeur blanc un peu vers l'oeil, effile aux bouts (sauf
-- `plat`, pour les boucles et les anneaux)
local function Trait(n, larg, alpha, plat)
    if n < 2 then return end
    alpha = Clamp(alpha, 0, 255)
    cN.a, cP.a = alpha, alpha
    render.SetMaterial(MAT_ENCRE)
    render.StartBeam(n)
    for i = 1, n do
        local t = (i - 1) / (n - 1)
        render.AddBeam(pts[i], plat and larg or larg * (0.3 + 0.7 * sin(t * PI)), t, cN)
    end
    render.EndBeam()
    render.StartBeam(n)
    for i = 1, n do
        local t = (i - 1) / (n - 1)
        local p = pts[i]
        tmpV.x, tmpV.y, tmpV.z = oeil.x - p.x, oeil.y - p.y, oeil.z - p.z
        tmpV:Normalize()
        tmpV.x, tmpV.y, tmpV.z = p.x + tmpV.x * 0.6, p.y + tmpV.y * 0.6, p.z + tmpV.z * 0.6
        render.AddBeam(tmpV, (plat and larg or larg * (0.3 + 0.7 * sin(t * PI))) * 0.5, t, cP)
    end
    render.EndBeam()
end

-- les points d'un trait ondule de a vers b (courbes douces, pas de zigzag), dans pts a partir de `de`
local dAB = Vector()
local function Ondule(a, b, segs, ampl, graine, de)
    de = de or 0
    dAB.x, dAB.y, dAB.z = b.x - a.x, b.y - a.y, b.z - a.z
    local l = dAB:Length()
    if l < 0.01 then return 0 end
    dAB:Mul(1 / l)
    Axes(dAB)
    local n = min(max(segs * 2, 6), 40)
    local ph1, ph2 = Hasard(graine) * 6.28, Hasard(graine + 7.7) * 6.28
    local fq = 1 + Hasard(graine + 3.3) * 1.5
    for i = 0, n do
        local t = i / n
        local env = sin(t * PI) * ampl
        local u, v = sin(t * PI * 2 * fq + ph1) * env, cos(t * PI * 2 * fq + ph2) * env
        local p = pts[de + i + 1]
        p.x = a.x + dAB.x * l * t + axeA.x * u + axeB.x * v
        p.y = a.y + dAB.y * l * t + axeA.y * u + axeB.y * v
        p.z = a.z + dAB.z * l * t + axeA.z * u + axeB.z * v
    end
    return n + 1
end

local function TraitOndule(a, b, segs, ampl, larg, graine, alpha)
    local n = Ondule(a, b, segs, ampl, graine)
    if n > 1 then Trait(n, larg, alpha or 255) end
end

-- une goutte pleine (noire) ; une tache : contour noir epais, coeur blanc
local function Goutte(pos, r, alpha)
    if r < 0.15 then return end
    cN.a = alpha or 255
    render.SetMaterial(MAT_ENCRE)
    render.DrawSphere(pos, r, 8, 6, cN)
end
local function Tache(pos, r, alpha)
    if r < 0.15 then return end
    cN.a, cP.a = alpha or 255, alpha or 255
    render.SetMaterial(MAT_ENCRE)
    render.DrawSphere(pos, r, 10, 8, cN)
    tmpV.x, tmpV.y, tmpV.z = oeil.x - pos.x, oeil.y - pos.y, oeil.z - pos.z
    tmpV:Normalize()
    tmpV.x, tmpV.y, tmpV.z = pos.x + tmpV.x * r * 0.45, pos.y + tmpV.y * r * 0.45, pos.z + tmpV.z * r * 0.45
    render.DrawSphere(tmpV, r * 0.75, 10, 8, cP)
end

-- un cercle d'encre (centre, normale, rayon), un peu tremble
local function Cercle(c, nrm, ray, segs, larg, alpha, tremble, graine)
    Axes(nrm)
    segs = min(segs, 60)
    for i = 0, segs do
        local th = i / segs * PI * 2
        local rr = ray + (tremble and (Hasard((graine or 0) + (i % segs)) - 0.5) * tremble or 0)
        local p = pts[i + 1]
        p.x = c.x + axeA.x * cos(th) * rr + axeB.x * sin(th) * rr
        p.y = c.y + axeA.y * cos(th) * rr + axeB.y * sin(th) * rr
        p.z = c.z + axeA.z * cos(th) * rr + axeB.z * sin(th) * rr
    end
    Trait(segs + 1, larg, alpha, true)
end

-- ── LES TACHES D'ENCRE (effets passagers) ───────────────────────────────────

local NB_TACHES = 48
local taches = {}
for k = 1, NB_TACHES do taches[k] = { genre = "", pos = Vector(), nrm = Vector(0, 0, 1), t0 = -10, vie = 0, n = 0, r = 0, graine = 0 } end

-- genre : "gerbe" (traits qui giclent), "tache" (tache + eclaboussures), "gouttes" (gouttes qui retombent, r = vitesse),
-- "monte" (gouttes qui remontent), "anneau" (anneau au sol), "croix" (X d'encre face a nrm)
function LA.TacheEncre(genre, pos, vie, n, r, nrm)
    local now = CurTime()
    local e, plusVieux = nil, nil
    for k = 1, NB_TACHES do
        local t = taches[k]
        if now - t.t0 > t.vie then e = t break end
        if not plusVieux or t.t0 < plusVieux.t0 then plusVieux = t end
    end
    e = e or plusVieux
    e.genre, e.t0, e.vie, e.n, e.r = genre, now, vie, n or 4, r or 20
    e.pos:Set(pos)
    if nrm then e.nrm:Set(nrm) else e.nrm:Set(HAUT_MONDE) end
    e.graine = math.Rand(0, 1000)
end

local p1, p2, p3 = Vector(), Vector(), Vector()
local function Direction(out, graine, i, dz, nrm, ouvert)
    out.x, out.y, out.z = Hasard(graine + i) - 0.5, Hasard(graine + i * 2) - 0.5, Hasard(graine + i * 3) - dz
    if nrm then out.x, out.y, out.z = nrm.x + out.x * ouvert, nrm.y + out.y * ouvert, nrm.z + out.z * ouvert end
    out:Normalize()
end

local function DessinerTache(e, now)
    local k = (now - e.t0) / e.vie
    local fade = 1 - k
    local g = e.graine
    if e.genre == "gerbe" then
        for i = 1, e.n do
            Direction(p1, g, i, 0.3)
            local L = e.r * (0.5 + k)
            p2.x, p2.y, p2.z = e.pos.x + p1.x * 3, e.pos.y + p1.y * 3, e.pos.z + p1.z * 3
            p3.x, p3.y, p3.z = e.pos.x + p1.x * L, e.pos.y + p1.y * L, e.pos.z + p1.z * L
            TraitOndule(p2, p3, 3, 3, 3.4 * fade + 0.8, g + i)
            p3.x, p3.y, p3.z = e.pos.x + p1.x * (L + 2), e.pos.y + p1.y * (L + 2), e.pos.z + p1.z * (L + 2)
            Goutte(p3, 1.6 * fade)
        end
        Tache(e.pos, e.r * 0.3 * fade)
    elseif e.genre == "tache" then
        local r = e.r
        Tache(e.pos, r * (1 - k * 0.5))
        for i = 1, e.n do
            Direction(p1, g, i, 0.5)
            local d1, d2, d3 = 0.9, 1.8 + 1.8 * k, 2.4 + 2.6 * k
            pts[1].x, pts[1].y, pts[1].z = e.pos.x + p1.x * r * d1, e.pos.y + p1.y * r * d1, e.pos.z + p1.z * r * d1
            pts[2].x, pts[2].y, pts[2].z = e.pos.x + p1.x * r * d2, e.pos.y + p1.y * r * d2, e.pos.z + p1.z * r * d2
            pts[3].x, pts[3].y, pts[3].z = e.pos.x + p1.x * r * d3, e.pos.y + p1.y * r * d3, e.pos.z + p1.z * r * d3
            Trait(3, 1.8 * fade + 0.5, 255)
        end
    elseif e.genre == "gouttes" then
        local t = now - e.t0
        for i = 1, e.n do
            Direction(p1, g, i, 0.5, e.nrm, 1.8)
            local sp = e.r * 0.5 * (0.4 + Hasard(g + i * 5) * 0.6)
            p2.x, p2.y, p2.z = e.pos.x + p1.x * sp * t, e.pos.y + p1.y * sp * t, e.pos.z + p1.z * sp * t - 250 * t * t
            local r = (1 + Hasard(g + i * 7) * 1.6) * fade
            if i % 2 == 0 then Goutte(p2, r) else Tache(p2, r) end
        end
    elseif e.genre == "monte" then
        local t = now - e.t0
        for i = 1, e.n do
            p2.x = e.pos.x + (Hasard(g + i) - 0.5) * 28
            p2.y = e.pos.y + (Hasard(g + i * 2) - 0.5) * 28
            p2.z = e.pos.z + t * 50 * (0.6 + Hasard(g + i * 3))
            Tache(p2, 2.2 * fade)
        end
    elseif e.genre == "anneau" then
        local ray = e.r * Vif(k)
        p2.x, p2.y, p2.z = e.pos.x, e.pos.y, e.pos.z + 2
        Cercle(p2, e.nrm, ray, 28, 8 * fade + 1, 255, 6, Bouillon(g))
        for i = 1, 6 do
            local th = i / 6 * PI * 2 + g
            local cx, sy = cos(th), sin(th)
            p1.x, p1.y, p1.z = p2.x + cx * ray * 0.55, p2.y + sy * ray * 0.55, p2.z
            p3.x, p3.y, p3.z = p2.x + cx * ray * 1.08, p2.y + sy * ray * 1.08, p2.z
            TraitOndule(p1, p3, 3, 4, 4 * fade + 0.8, g + i)
            p3.x, p3.y, p3.z = p2.x + cx * ray * 1.12, p2.y + sy * ray * 1.12, p2.z
            Goutte(p3, 2 * fade)
        end
    elseif e.genre == "croix" then
        Axes(e.nrm)
        local L = 70 * (0.6 + 0.4 * Vif(min(k * 3, 1)))
        for s = -1, 1, 2 do
            -- les deux diagonales du plan face au porteur
            local dx, dy, dz = (axeA.x * s + axeB.x) * 0.7071, (axeA.y * s + axeB.y) * 0.7071, (axeA.z * s + axeB.z) * 0.7071
            p1.x, p1.y, p1.z = e.pos.x - dx * L, e.pos.y - dy * L, e.pos.z - dz * L
            p3.x, p3.y, p3.z = e.pos.x + dx * L, e.pos.y + dy * L, e.pos.z + dz * L
            TraitOndule(p1, p3, 4, 4, 16 * fade + 1, g + s)
        end
        Tache(e.pos, 12 * fade)
    end
end

-- les contacts envoyes par le serveur : une gerbe d'encre sur chaque corps touche, et des gouttes qui remontent vers
-- le porteur quand le coup lui a rendu des PV
local dirC = Vector()
net.Receive("ArkLamesAilees_Contact", function()
    local ply = net.ReadEntity()
    local k = net.ReadUInt(3)
    local vol = net.ReadBool()
    local n = net.ReadUInt(4)
    local fort = k == 5
    for _ = 1, n do
        local pos = net.ReadVector()
        if IsValid(ply) then
            dirC:Set(ply:WorldSpaceCenter()) dirC:Sub(pos) dirC:Normalize()
        else
            dirC:Set(HAUT_MONDE)
        end
        LA.TacheEncre("gouttes", pos, 0.5, fort and 26 or 14, fort and 380 or 260, dirC)
        LA.TacheEncre("tache", pos, 0.2, 7, fort and 6.7 or 3.6)
        LA.TacheEncre("gerbe", pos, 0.16, fort and 7 or 4, fort and 34 or 22)
    end
    if vol and IsValid(ply) then LA.TacheEncre("monte", ply:WorldSpaceCenter(), 0.8, 8) end
end)

-- ── TRAINEES, TRAITS DES LAMES, CHAINE ──────────────────────────────────────

local DUREE_TRAINEE = 0.12
local BANDES = { { 0, 0.3, NOIR }, { 0.3, 0.8, PAPIER }, { 0.8, 1, NOIR } }

-- echantillon de la lame pour sa traînee (le haut de la lame : un coup de pinceau net, pas une vitre laiteuse)
local function Echantillonner(r, i, now)
    local h = r.hist[i]
    local mw = r.monde[i]
    local k = r.hi[i] % HIST + 1
    local prec = h[r.hi[i] > 0 and r.hi[i] or HIST]
    r.hi[i] = k
    local e = h[k]
    e.g.x, e.g.y, e.g.z = mw.g.x + mw.t.x * LONG * 0.72, mw.g.y + mw.t.y * LONG * 0.72, mw.g.z + mw.t.z * LONG * 0.72
    e.t.x, e.t.y, e.t.z = mw.g.x + mw.t.x * LONG, mw.g.y + mw.t.y * LONG, mw.g.z + mw.t.z * LONG
    local dt = now - prec.at
    e.v = (dt > 0 and dt < 0.2) and e.t:Distance(prec.t) / dt or 0
    e.at = now
    e.coupe = r.tranche[i]
end

-- LA TRAINEE : un ruban d'encre (bords noirs, centre blanc) qui s'efface, et un trait qui suit la pointe
local liste = {}
local sommet = Vector()
local function Sommet(e, f, c, alpha)
    sommet.x, sommet.y, sommet.z = e.g.x + (e.t.x - e.g.x) * f, e.g.y + (e.t.y - e.g.y) * f, e.g.z + (e.t.z - e.g.z) * f
    mesh.Position(sommet) mesh.Color(c.r, c.g, c.b, alpha) mesh.TexCoord(0, 0, 0) mesh.AdvanceVertex()
end
local function DessinerTrainee(r, i, now)
    local h = r.hist[i]
    local n, k = 0, r.hi[i]
    for j = 0, HIST - 1 do
        local e = h[(k - j - 1) % HIST + 1]
        if now - e.at > DUREE_TRAINEE then break end
        n = n + 1 liste[n] = e
    end
    if n < 2 then return end
    -- une lame immobile ne laisse rien
    local fort = false
    for j = 1, n do if liste[j].v > 250 then fort = true break end end
    if not fort then return end
    render.SetMaterial(MAT_ENCRE)
    mesh.Begin(MATERIAL_QUADS, (n - 1) * 3)
    for j = 1, n - 1 do
        local a, b = liste[j], liste[j + 1]
        local va = Clamp((a.v - 250) / 350, 0, 1) * (1 - (now - a.at) / DUREE_TRAINEE) ^ 0.7 * ((a.coupe or b.coupe) and 1 or 0.45)
        local vb = Clamp((b.v - 250) / 350, 0, 1) * (1 - (now - b.at) / DUREE_TRAINEE) ^ 0.7 * ((a.coupe or b.coupe) and 1 or 0.45)
        local aa, ab = Clamp(255 * va, 0, 255), Clamp(255 * vb, 0, 255)
        for _, bd in ipairs(BANDES) do
            local c, f0, f1 = bd[3], bd[1], bd[2]
            Sommet(a, f0, c, aa) Sommet(a, f1, c, aa) Sommet(b, f1, c, ab) Sommet(b, f0, c, ab)
        end
    end
    mesh.End()
    -- le trait d'encre de la pointe
    local m = min(n, 40)
    for j = 1, m do pts[j]:Set(liste[j].t) end
    Trait(m, 4, 255)
end

-- LES PETITS TRAITS qui courent sur les lames : rares au repos, nombreux pendant un coup et a la prise
local function NouveauTrait(r, i, now)
    local slot
    for k = 1, NB_TRAITS do
        local t = r.traits[k]
        if now - t.t0 > t.vie then slot = t break end
    end
    if not slot then return end
    local x1 = math.Rand(-2, LONG * 0.95)
    local y1, z1 = math.Rand(-3, 3), math.Rand(-1.5, 1.5)
    slot.lame, slot.t0, slot.vie = i, now, 0.1
    slot.x1, slot.y1, slot.z1 = x1, y1, z1
    slot.x2, slot.y2, slot.z2 = x1 + math.Rand(-4, 4), y1 + math.Rand(-4, 4), z1 + math.Rand(-4, 4)
    slot.graine = math.Rand(0, 1000)
end

local cote = Vector()
local function DessinerTraits(r, now)
    for k = 1, NB_TRAITS do
        local t = r.traits[k]
        local reste = 1 - (now - t.t0) / t.vie
        if reste > 0 then
            local mw = r.monde[t.lame]
            -- cote = pointe x plat
            cote.x = mw.t.y * mw.n.z - mw.t.z * mw.n.y
            cote.y = mw.t.z * mw.n.x - mw.t.x * mw.n.z
            cote.z = mw.t.x * mw.n.y - mw.t.y * mw.n.x
            p1.x = mw.g.x + mw.t.x * t.x1 + cote.x * t.y1 + mw.n.x * t.z1
            p1.y = mw.g.y + mw.t.y * t.x1 + cote.y * t.y1 + mw.n.y * t.z1
            p1.z = mw.g.z + mw.t.z * t.x1 + cote.z * t.y1 + mw.n.z * t.z1
            p2.x = mw.g.x + mw.t.x * t.x2 + cote.x * t.y2 + mw.n.x * t.z2
            p2.y = mw.g.y + mw.t.y * t.x2 + cote.y * t.y2 + mw.n.y * t.z2
            p2.z = mw.g.z + mw.t.z * t.x2 + cote.z * t.y2 + mw.n.z * t.z2
            TraitOndule(p1, p2, 3, 1.2, 1.8, Bouillon(t.graine), 255)
        end
    end
end

-- LA CHAINE D'ENCRE : des maillons (boucles noires a coeur blanc, alternes sur deux plans), deux volutes qui
-- s'enroulent autour, et des gouttes qui la parcourent ; elle pend quand elle vole et se tend quand elle tire
local ca, cb, cmil, axe = Vector(), Vector(), Vector(), Vector()
local function PointChaine(out, a, d, t, mou, now, ax)
    local env = sin(t * PI)
    local vague = sin(t * PI * 3 - now * 14) * mou * 0.35 * env
    out.x = a.x + d.x * t + ax.x * vague
    out.y = a.y + d.y * t + ax.y * vague
    out.z = a.z + d.z * t - env * mou + ax.z * vague
end

local dCh, axCh = Vector(), Vector()
local function DessinerChaine(a, b, mou, now, sens, alpha)
    dCh.x, dCh.y, dCh.z = b.x - a.x, b.y - a.y, b.z - a.z
    local len = dCh:Length()
    if len < 4 then return end
    axe:Set(dCh) axe:Mul(1 / len)
    Axes(axe)
    axCh:Set(axeA)
    local n = Clamp(floor(len / 16), 4, 40)
    for i = 0, n - 1 do
        PointChaine(ca, a, dCh, i / n, mou, now, axCh)
        PointChaine(cb, a, dCh, (i + 1) / n, mou, now, axCh)
        cmil.x, cmil.y, cmil.z = (ca.x + cb.x) * 0.5, (ca.y + cb.y) * 0.5, (ca.z + cb.z) * 0.5
        axe.x, axe.y, axe.z = cb.x - ca.x, cb.y - ca.y, cb.z - ca.z
        local demi = axe:Length() * 0.62
        axe:Normalize()
        Axes(axe)
        local cx, cy, cz = (i % 2 == 0) and axeA.x or axeB.x, (i % 2 == 0) and axeA.y or axeB.y, (i % 2 == 0) and axeA.z or axeB.z
        for kk = 0, 8 do
            local th = kk / 8 * PI * 2
            local p = pts[kk + 1]
            p.x = cmil.x + axe.x * cos(th) * demi + cx * sin(th) * 2.6
            p.y = cmil.y + axe.y * cos(th) * demi + cy * sin(th) * 2.6
            p.z = cmil.z + axe.z * cos(th) * demi + cz * sin(th) * 2.6
        end
        Trait(9, 2.6, 255 * alpha, true)
    end
    -- les deux volutes
    axe:Set(dCh) axe:Mul(1 / len)
    Axes(axe)
    local segs = Clamp(floor(len / 14), 6, 40)
    for hh = 0, 1 do
        for i = 0, segs do
            local t = i / segs
            local phi = t * len * 0.12 + now * 6 + hh * PI
            local p = pts[i + 1]
            PointChaine(p, a, dCh, t, mou, now, axCh)
            p.x = p.x + (axeA.x * cos(phi) + axeB.x * sin(phi)) * 4
            p.y = p.y + (axeA.y * cos(phi) + axeB.y * sin(phi)) * 4
            p.z = p.z + (axeA.z * cos(phi) + axeB.z * sin(phi)) * 4
        end
        Trait(segs + 1, 3.4, 255 * alpha)
    end
    -- les gouttes qui la parcourent (vers la cible au lancer, vers le porteur au tirage)
    for kk = 0, 2 do
        local s = (now * 1.8 + kk / 3) % 1
        if sens < 0 then s = 1 - s end
        PointChaine(ca, a, dCh, s, mou, now, axCh)
        Tache(ca, 3.4 * alpha)
    end
end

-- les anneaux d'encre enroules autour de la cible tiree
local HAUTEURS_LIEN = { -0.35, 0.05, 0.4 }
local function DessinerLien(e, now)
    local mins, maxs = e:OBBMins(), e:OBBMaxs()
    local c = e:WorldSpaceCenter()
    local ray = max(maxs.x - mins.x, maxs.y - mins.y) * 0.55 + 4
    local hh = (maxs.z - mins.z) * 0.5
    for i, hz in ipairs(HAUTEURS_LIEN) do
        local p, y = rad(sin(now * 2 + i) * 18), rad(now * 160 * (i % 2 == 0 and 1 or -1))
        -- le haut d'un angle (p, y, 0)
        p3.x, p3.y, p3.z = cos(y) * sin(p), sin(y) * sin(p), cos(p)
        p2.x, p2.y, p2.z = c.x, c.y, c.z + hz * hh
        Cercle(p2, p3, ray, 18, 3.5, 255, 3, Bouillon(i * 9))
    end
end

-- l'etourdissement : une couronne d'encre qui tourne au-dessus de la tete
local cour = {}
for k = 1, 7 do cour[k] = Vector() end
local function DessinerEtourdi(e, now)
    local top = e:GetPos()
    local hz = e:OBBMaxs().z + 8
    for i = 0, 6 do
        local th = now * 4 + i / 6 * PI * 2
        local q = cour[i + 1]
        q.x, q.y, q.z = top.x + cos(th) * 10, top.y + sin(th) * 10, top.z + hz + sin(now * 8 + i) * 1.5
    end
    for i = 1, 6 do TraitOndule(cour[i], cour[i + 1], 3, 2, 2.5, Bouillon(i + e:EntIndex() * 7), 230) end
    Tache(cour[1], 2)
end

local bout, sol, mil = Vector(), Vector(), Vector()
local SONDE_HAUT, SONDE_BAS = Vector(0, 0, 60), Vector(0, 0, 120)
local XC = V(52, 0, 58)
local sonde = { start = Vector(), endpos = Vector(), mask = MASK_SOLID_BRUSHONLY }

local function DessinerEffets(ply, r, now)
    local w = Arme(ply)
    -- une seule mesure par image : cette fonction tourne a chaque passe de rendu (reflets, eau)
    local mesure = r.mesure ~= FrameNumber()
    r.mesure = FrameNumber()
    local surge = Clamp(1 - (now - r.surge) / 0.6, 0, 1)
    for i = 1, 2 do
        if mesure then
            Echantillonner(r, i, now)
            -- les petits traits : rares au repos, nombreux en coup et a la prise
            local cadence = (r.etat == 0) and 2 or 4.2
            if r.tranche[i] then cadence = 27 end
            cadence = cadence + surge * 40
            if now >= r.prochainTrait[i] then
                NouveauTrait(r, i, now)
                r.prochainTrait[i] = now + 1 / cadence * (0.5 + math.Rand(0, 1))
            end
            -- une creature en vol libre laisse tomber une goutte d'encre de temps en temps
            local c = r.cr[i]
            if c.h < 0.5 and now >= c.goutte then
                c.goutte = now + 0.3 + math.Rand(0, 0.35)
                LA.TacheEncre("gouttes", c.pos, 0.5, 1, 40)
            end
        end
        -- rangees dans le dos, les lames suivent le corps : pas de traînee (retour du joueur, 10/11/2026)
        if r.etat ~= 0 then DessinerTrainee(r, i, now) end
    end
    DessinerTraits(r, now)

    -- l'aura des bonus d'une capture : des gouttes qui tournent autour du porteur, et un trait vif tant que le vol de
    -- vie dure
    if w and (w:GetBonusFin() > now or w:GetVolFin() > now) then
        local c = ply:WorldSpaceCenter()
        for i = 0, 2 do
            local th = now * 3 + i * 2.094
            p2.x, p2.y, p2.z = c.x + cos(th) * 22, c.y + sin(th) * 22, c.z + sin(now * 2 + i * 2) * 14
            Tache(p2, 2.4)
        end
        if w:GetVolFin() > now then
            local g = Bouillon(ply:EntIndex() * 5)
            local th = Hasard(g) * PI * 2
            p2.x, p2.y, p2.z = c.x + cos(th) * 16, c.y + sin(th) * 16, c.z + (Hasard(g + 1) - 0.5) * 50
            TraitOndule(c, p2, 4, 4, 2.5, g, 255)
        end
    end

    if not w then return end
    local k, debut = w:GetCoup(), w:GetCoupDebut()
    local tau = (now - debut) / LA.Cadence()
    local coup = LA.COUPS[k]
    -- LE PLONGEANT : un anneau d'encre s'ouvre au sol a l'impact ; LA CROIX : un X d'encre devant le porteur
    if coup and r.fxFait ~= debut and tau >= coup.contact - 0.02 and tau < coup.contact + 0.3 then
        if k == 4 then
            r.fxFait = debut
            sol.x, sol.y, sol.z = O.x + F.x * 70, O.y + F.y * 70, O.z
            sonde.start:Set(sol) sonde.start:Add(SONDE_HAUT)
            sonde.endpos:Set(sol) sonde.endpos:Sub(SONDE_BAS)
            local tr = util.TraceLine(sonde)
            sol:Set(tr.HitPos)
            LA.TacheEncre("anneau", sol, 0.45, 6, 110, tr.HitNormal)
            LA.TacheEncre("gouttes", sol, 0.5, 24, 320)
            LA.TacheEncre("tache", sol, 0.25, 7, 10)
        elseif k == 5 then
            r.fxFait = debut
            VersMonde(mil, XC)
            LA.TacheEncre("croix", mil, 0.38, 0, 0, F)
            LA.TacheEncre("gouttes", mil, 0.5, 30, 420, F)
        end
    end

    -- LA CHAINE : de la pointe de la lame noire jusqu'a sa tete
    local cdebut = w:GetChaineDebut()
    if cdebut <= 0 then return end
    local fin, rate, acc = w:GetChaineFin(), w:GetChaineRate(), w:GetChaineAccroche()
    local mw = r.monde[2]
    bout.x, bout.y, bout.z = mw.g.x + mw.t.x * LONG, mw.g.y + mw.t.y * LONG, mw.g.z + mw.t.z * LONG
    local etat = TeteChaine(w, now)
    if etat == "vol" then
        local f = Clamp((now - cdebut) / 0.35, 0, 1)
        DessinerChaine(bout, tete, 14 * (1 - f) + 3, now, 1, 1)
        Tache(tete, 6.8)
    elseif etat == "tire" and fin < cdebut then
        DessinerChaine(bout, tete, 1.5, now, -1, 1)
        DessinerLien(w:GetChaineCible(), now)
    elseif etat == "ratee" and now < rate + CHAINE_RETOUR then
        -- elle se retracte vers la lame
        local f = Clamp((now - rate) / CHAINE_RETOUR, 0, 1)
        p2.x, p2.y, p2.z = tete.x + (bout.x - tete.x) * f, tete.y + (bout.y - tete.y) * f, tete.z + (bout.z - tete.z) * f
        DessinerChaine(bout, p2, 10 * (1 - f), now, -1, 1 - f * 0.5)
    elseif acc > 0 and fin >= cdebut and now < fin + 0.2 then
        -- capture reussie : la chaine se dissout dans une tache
        Tache(bout, 10 * (1 - (now - fin) / 0.2))
    end
    -- la cible ramenee reste etourdie un moment : sa couronne d'encre
    local cible = w:GetChaineCible()
    if acc > 0 and fin >= cdebut and IsValid(cible) then
        local ab = LA.Capacite() or {}
        if now < fin + (tonumber(ab.duree_etourdi) or 1.5) then DessinerEtourdi(cible, now) end
    end
end

-- 18/12 : le 2e argument (ciel 2D) est vrai dans la vue principale des que le ciel est dans le cadre (Kiri, ULTRA), et rien
-- n'etait dessine. On sort sur le ciel 3D (3e argument), sur la passe de la salle du ciel de Kiri (ARK_KIRI_RENDU), et sur le
-- 2e argument seulement vers une cible de rendu (reflet d'eau...) : meme forme que f7099d671 (16/12) et la Chastiefol (#67).
hook.Add("PostDrawTranslucentRenderables", "ArkLamesAilees_Effets", function(bDepth, bSky, b3DSky)
    if bDepth or b3DSky or ARK_KIRI_RENDU or (bSky and render.GetRenderTarget()) then return end
    local now, img = CurTime(), FrameNumber()
    oeil:Set(EyePos())
    for ply, r in pairs(rigs) do
        if IsValid(ply) and r.vu >= img - 1 then
            Repere(ply)
            DessinerEffets(ply, r, now)
        end
    end
    for k = 1, NB_TACHES do
        local e = taches[k]
        if now - e.t0 <= e.vie then DessinerTache(e, now) end
    end
end)

-- ── LE COMBO A L'ECRAN ──────────────────────────────────────────────────────

local COL_FOND, COL_VIDE, COL_PLEIN = Color(10, 10, 14, 190), Color(70, 70, 76, 220), Color(246, 244, 238)
local COL_TEXTE = Color(246, 244, 238, 235)
hook.Add("HUDPaint", "ArkLamesAilees_Combo", function()
    local lp = LocalPlayer()
    local w = IsValid(lp) and Arme(lp)
    if not w then return end
    local now = CurTime()
    local k = w:GetCoup()
    local coup = LA.COUPS[k]
    local actif = coup and now <= w:GetCoupDebut() + coup.duree * LA.Cadence() + LA.RESET
    local s = math.max(1, math.floor(ScrH() / 1080 * 14))
    local ecart = math.floor(s * 0.45)
    local larg = 5 * s + 4 * ecart
    local x0, y0 = math.floor(ScrW() / 2 - larg / 2), math.floor(ScrH() * 0.80)
    for j = 1, 5 do
        local x = x0 + (j - 1) * (s + ecart)
        surface.SetDrawColor(COL_FOND) surface.DrawRect(x - 1, y0 - 1, s + 2, s + 2)
        surface.SetDrawColor((actif and j <= k) and COL_PLEIN or COL_VIDE)
        surface.DrawRect(x, y0, s, s)
    end
    draw.SimpleText(actif and coup.nom or "Combo", "ArkUI_Small", ScrW() / 2, y0 + s + 4, COL_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end)

