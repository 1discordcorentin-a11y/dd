-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/chastiefol/cl_chastiefol.lua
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

-- CHASTIEFOL : RENDU. Tout joueur qui porte l'objet a sa lance, un modele client. Rangee, elle flotte en travers du
-- dos ; l'arme en main, elle plane au-dessus de l'epaule droite et suit le regard. Les cinq coups, la Lance spirituelle
-- et la Proliferation sont lus sur l'arme (variables reseau) : tout le monde voit la meme chose.
-- Effets dans le monde : lueur de jade sur la lame, trainee de lumiere, feuilles et eclats (emetteur limite par
-- lance), lumiere dynamique pendant les coups, onde au sol, croix de lumiere, lames de jade de la Proliferation.
--
-- Repere des poses : (avant, droite, haut) du porteur, origine a ses pieds, avant = son regard a plat.
-- Repere du modele : pointe = +X, plat de la lame = +Z, origine au milieu de la poignee.
local CH = ARK_CHASTIEFOL

local rigs = {}
CH.Rigs = rigs
-- condition du catalogue de dessin (cl_ark_dessin_joueur.lua)
function CH.Porte(ply) return rigs[ply] ~= nil end
-- la lance d'un porteur (garde et direction de la pointe), pour le banc de presentation
function CH.Lance(ply) local r = rigs[ply] if r then return r.g, r.t end end

local sin, cos, rad, min, max, floor, Clamp, abs = math.sin, math.cos, math.rad, math.min, math.max, math.floor,
    math.Clamp, math.abs
local CurTime, FrameNumber, IsValid = CurTime, FrameNumber, IsValid

-- echelle du modele (118 u a l'echelle 1) et longueurs utiles, de la poignee
local ECH = 0.82
local L_POINTE = 70.1 * ECH
local L_POMMEAU = 48.4 * ECH
local L_LAME0 = 30 * ECH
local DEGAINE, RENGAINE = 0.6, 0.45

-- ── MATERIAUX DES EFFETS (textures livrees avec la lance, materiaux crees ici : aucun chemin sans son .vmt) ──
local T = "slayn/arkaia/arkaia_chastiefol/"
local function Additif(nom, tex)
    return CreateMaterial("ArkChastiefol_" .. nom, "UnlitGeneric", {
        ["$basetexture"] = T .. tex, ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
        ["$nocull"] = "1", ["$translucent"] = "1" })
end
local MAT_LUEUR = Additif("Lueur", "fx_lueur")
local MAT_ECLAT = Additif("Eclat", "fx_eclat")
local MAT_ANNEAU = Additif("Anneau", "fx_anneau")
local MAT_RUBAN = Additif("Ruban", "fx_ruban")
local MAT_FEUILLE = CreateMaterial("ArkChastiefol_Feuille", "UnlitGeneric", {
    ["$basetexture"] = T .. "fx_feuille", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1",
    ["$nocull"] = "1" })
-- la copie spectrale des lames de jade : la texture de la lame, additive, tirant vers le jade
local MAT_SPECTRE = CreateMaterial("ArkChastiefol_Spectre", "UnlitGeneric", {
    ["$basetexture"] = T .. "chastiefol_lame", ["$additive"] = "1", ["$color2"] = "[0.75 0.95 1.3]",
    ["$nocull"] = "1" })

-- 23/11 (lance de cristal blanc, demande d'un joueur relayee par Slayn) : les lueurs passent du jade au bleu glace
-- (les noms JADE / JADE_PALE restent : ils designent la couleur des lueurs de la lance)
local JADE = Color(130, 200, 255)
local JADE_PALE = Color(226, 242, 255)
local FEUILLES = { Color(205, 230, 255), Color(236, 246, 255), Color(176, 212, 250), Color(250, 252, 255) }
-- couleur de travail (aucune allocation par image) : chaque appel de dessin la consomme aussitot
local CS = Color(255, 255, 255, 255)
local function Col(c, f, a)
    CS.r, CS.g, CS.b, CS.a = c.r * f, c.g * f, c.b * f, a or 255 * f
    return CS
end
local GRAVITE = Vector(0, 0, -60)
local LEVE = Vector(0, 0, 10)

-- ── POSES ───────────────────────────────────────────────────────────────────

local function Pose() return { p = Vector(), t = Vector(1, 0, 0), n = Vector(0, 0, 1) } end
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
local function Lin(x) return x end

-- un arc : la poignee tourne autour de C dans le plan (u1, u2), la pointe dans le rayon ; le plat suit la normale du
-- plan, incline de `roulis` degres vers le sens du mouvement
local function Arc(C, u1, u2, rho, a0, a1, roulis)
    u1:Normalize() u2:Normalize()
    local n = u1:Cross(u2) n:Normalize()
    local rl = rad(roulis or 0)
    return { C = C, u1 = u1, u2 = u2, rho = rho, a0 = rad(a0), a1 = rad(a1), n = n, cr = cos(rl),
        sr = sin(rl) * (a1 >= a0 and 1 or -1) }
end
local function SurArc(d, A, a)
    local c, s = cos(a), sin(a)
    d.t.x = A.u1.x * c + A.u2.x * s d.t.y = A.u1.y * c + A.u2.y * s d.t.z = A.u1.z * c + A.u2.z * s
    d.p.x = A.C.x + d.t.x * A.rho d.p.y = A.C.y + d.t.y * A.rho d.p.z = A.C.z + d.t.z * A.rho
    local tx, ty, tz = -A.u1.x * s + A.u2.x * c, -A.u1.y * s + A.u2.y * c, -A.u1.z * s + A.u2.z * c
    d.n.x = A.n.x * A.cr + tx * A.sr d.n.y = A.n.y * A.cr + ty * A.sr d.n.z = A.n.z * A.cr + tz * A.sr
    d.n:Normalize()
end
local function PoseArc(A, a) local d = Pose() SurArc(d, A, a) return d end

local function V(f, r, u) return Vector(f, r, u) end

-- les arcs des coups (repere du porteur)
local A_FAUCHE = Arc(V(6, 0, 52), V(1, 0, 0), V(0, 1, 0), 30, 80, -100, 25)        -- de la droite vers la gauche
local A_ENVOL = Arc(V(10, 8, 48), V(1, 0, 0), V(0, 0, 1), 26, -62, 82, 20)        -- du sol vers le ciel
local A_MOULINET = Arc(V(0, 0, 46), V(1, 0, 0), V(0, 1, 0), 32, 60, -340, 0)       -- un tour complet et plus

-- poses qui suivent le regard (A = direction visee dans le repere du porteur)
local Avise = Vector(1, 0, 0)
local function PoseVisee(d, f, r, u, recul, avance)
    d.p.x = f + Avise.x * (avance or 0) - Avise.x * (recul or 0)
    d.p.y = r
    d.p.z = u + Avise.z * (avance or 0) - Avise.z * (recul or 0)
    d.t:Set(Avise)
    d.n.x, d.n.y, d.n.z = 0, 1, 0
end

-- LES COUPS en segments : « vers » une pose (elan), « arc » (le tranchant), « tenir », puis « garde » (retour). Les
-- poses dependantes du regard sont recalculees a chaque image (fonction `vise`).
local SEG = {
    { { t1 = 0.09, vise = function(d) PoseVisee(d, -10, 24, 66, 6) end, e = Doux },
      { t1 = 0.18, vise = function(d) PoseVisee(d, -2, 10, 62, 0, 84) end, e = Vif, tranche = true },
      { t1 = 0.27 }, { t1 = 0.48, garde = true } },
    { { t1 = 0.11, vers = PoseArc(A_FAUCHE, A_FAUCHE.a0), e = Elan }, { t1 = 0.28, arc = A_FAUCHE, e = Vif, tranche = true },
      { t1 = 0.34 }, { t1 = 0.56, garde = true } },
    { { t1 = 0.11, vers = PoseArc(A_ENVOL, A_ENVOL.a0), e = Elan }, { t1 = 0.28, arc = A_ENVOL, e = Vif, tranche = true },
      { t1 = 0.36 }, { t1 = 0.56, garde = true } },
    { { t1 = 0.14, vers = PoseArc(A_MOULINET, A_MOULINET.a0), e = Doux }, { t1 = 0.46, arc = A_MOULINET, e = Lin, tranche = true },
      { t1 = 0.72, garde = true } },
    { { t1 = 0.22, vise = function(d) PoseVisee(d, -16, 18, 92, 10) end, e = Doux },
      { t1 = 0.30, vise = function(d) PoseVisee(d, -22, 16, 95, 20) end, e = Doux } },
}

-- ── LA PLACE DE LA LANCE, REGLABLE (24/11/2026, retour de Polio : « on ne peut pas la placer comme on veut avec le
-- gizmo dans l'inventaire ») ─────────────────────────────────────────────────────────────────────────────────
-- Clic droit sur l'objet dans l'inventaire, « Modifier la position » : deux poignees, « Rangee (dos) » (cle "back")
-- et « Degainee (epaule) » (cle "hand"), posees dans le repere du porteur (composition "fru" de cl_ark_gizmo3d.lua :
-- x en avant, y a droite, z en haut, origine aux pieds, avant = son regard a plat), au milieu de la lance par defaut.
-- La lance suit sa poignee en position et en rotation ; ses coups, son lancer et son vol partent de la place reglee
-- et y reviennent. Sauvegarde par le chemin commun des epees : perso (par personnage, visible par tous), ou reference
-- de tout le serveur quand c'est le staff qui regle (cl_sword_offset_editor.lua).
-- MARQUE DE FORMAT : l'editeur commun enregistrait pour elle des valeurs dans le repere des os (Spine2, main droite),
-- sans aucun sens ici. La lance ne lit donc qu'un reglage qui porte sa marque dans "back2" (x 1, y 2, z 3) : l'editeur
-- commun n'ecrit jamais cette cle pour elle (elle n'a pas de seconde piece).
local REG_POS0 = { back = Vector(-14.6, 2.3, 61.9), hand = Vector(9.2, 30.5, 81.2) }
local REG_MARQUE = { x = 1, y = 2, z = 3, p = 0, w = 0, r = 0 }
CH.REG_POS0, CH.REG_MARQUE = REG_POS0, REG_MARQUE

local function Marque(t)
    local m = istable(t) and t.back2
    return istable(m) and tonumber(m.x) == 1 and tonumber(m.y) == 2 and tonumber(m.z) == 3
end

-- les reglages qui font autorite pour ce porteur : ceux en cours d'edition chez soi, sinon le perso, sinon le global
local function Reglages(ply)
    if ArkSwordEditing and ArkSwordEditing.itemID == CH.OBJET and ply == LocalPlayer() then return ArkSwordEditing end
    local O = ArkSwordOffsets
    if not O then return nil end
    local perso = O.GetPlayerData and O:GetPlayerData(ply, CH.OBJET)
    if Marque(perso) then return perso end
    local g = O.GlobalOffsets and O.GlobalOffsets[CH.CLASSE]
    if Marque(g) then return g end
    return nil
end

-- la rotation et la place d'une poignee, calculees une fois par valeur (refaites seulement quand un chiffre change :
-- edition en direct ou nouvelle sauvegarde). nil = poignee a sa place d'origine, rien a faire.
local TRANSFO = setmetatable({}, { __mode = "k" })
local function Transfo(v, cle)
    if not istable(v) then return nil end
    local x, y, z = tonumber(v.x) or 0, tonumber(v.y) or 0, tonumber(v.z) or 0
    local p, w, rl = tonumber(v.p) or 0, tonumber(v.w) or 0, tonumber(v.r) or 0
    local e = TRANSFO[v]
    if e and e.x == x and e.y == y and e.z == z and e.p == p and e.w == w and e.rl == rl then
        return e.actif and e or nil
    end
    e = e or {}
    TRANSFO[v] = e
    e.x, e.y, e.z, e.p, e.w, e.rl = x, y, z, p, w, rl
    local p0 = REG_POS0[cle]
    e.actif = not (x == p0.x and y == p0.y and z == p0.z and p == 0 and w == 0 and rl == 0)
    if not e.actif then return nil end
    -- les axes de la poignee tournee, dans le repere du porteur (avant, droite, haut) : composition "fru" sur un
    -- lacet nul, ou la droite du moteur est -y
    local a = Angle(0, 0, 0)
    a:RotateAroundAxis(a:Up(), w)
    a:RotateAroundAxis(a:Right(), p)
    a:RotateAroundAxis(a:Forward(), rl)
    local f, r, u = a:Forward(), a:Right(), a:Up()
    e.ff, e.fr, e.fu = f.x, -f.y, f.z
    e.rf, e.rr, e.ru = r.x, -r.y, r.z
    e.uf, e.ur, e.uu = u.x, -u.y, u.z
    e.ox, e.oy, e.oz = p0.x, p0.y, p0.z
    return e
end

local function Tourner(e, v)
    local a, b, c = v.x, v.y, v.z
    v.x = e.ff * a + e.rf * b + e.uf * c
    v.y = e.fr * a + e.rr * b + e.ur * c
    v.z = e.fu * a + e.ru * b + e.uu * c
end
-- la pose d (repere du porteur) suit sa poignee : rotation autour de la place d'origine, puis deplacement
local function Placer(d, e)
    if not e then return end
    d.p.x, d.p.y, d.p.z = d.p.x - e.ox, d.p.y - e.oy, d.p.z - e.oz
    Tourner(e, d.p)
    d.p.x, d.p.y, d.p.z = d.p.x + e.x, d.p.y + e.y, d.p.z + e.z
    Tourner(e, d.t)
    Tourner(e, d.n)
end

-- reglages du porteur en cours de calcul (poses le temps de Calculer, comme le repere O, F, R)
local REG_DOS, REG_MAIN = nil, nil

-- au repos, degainee : au-dessus de l'epaule droite, la pointe vers le haut et vers ce que regarde le porteur
local function PoseRepos(d, now)
    d.p.x = 2 + sin(now * 1.6) * 1.5
    d.p.y = 30 + cos(now * 1.3) * 1.2
    d.p.z = 76 + sin(now * 2.1) * 2.4
    d.t.x, d.t.y, d.t.z = Avise.x * 0.7 + 0.15, 0.06, Avise.z * 0.7 + 0.62
    d.t:Normalize()
    local rl = sin(now * 0.9) * 0.18
    d.n.x, d.n.y, d.n.z = 0, cos(rl), sin(rl)
    Placer(d, REG_MAIN)
end
-- rangee : en travers du dos, la pointe au-dessus de l'epaule gauche
local function PoseRangee(d, now)
    d.p.x = -13 d.p.y = 6 + sin(now * 1.1) * 0.8 d.p.z = 54 + sin(now * 1.7) * 1.6
    d.t.x, d.t.y, d.t.z = -0.18, -0.42, 0.89
    d.t:Normalize()
    d.n.x, d.n.y, d.n.z = 1, 0, 0
    Placer(d, REG_DOS)
end
-- parade (25/11/2026 : une invulnerabilite) : la lance tournoie AUTOUR du porteur, a hauteur de poitrine, couchee le
-- long du cercle (milieu de la lance sur le cercle, rayon PARADE_R), le plat tourne vers l'exterieur
local V_PARADE = Vector(0, 0, 50)
local PARADE_R, PARADE_VIT = 46, 11
local MI_LANCE = 8.9 * ECH / 0.82   -- du milieu de la poignee au milieu de la lance
local function PoseParade(d, now)
    local a = now * PARADE_VIT
    local c, s = cos(a), sin(a)
    d.t.x, d.t.y, d.t.z = -s, c, 0.12
    d.t:Normalize()
    d.p.x = V_PARADE.x + c * PARADE_R - d.t.x * MI_LANCE
    d.p.y = V_PARADE.y + s * PARADE_R - d.t.y * MI_LANCE
    d.p.z = V_PARADE.z + sin(a * 0.5) * 4 - d.t.z * MI_LANCE
    d.n.x, d.n.y, d.n.z = c, s, 0
end
-- Proliferation : la lance monte au-dessus de la tete, pointe au ciel, et tourne sur elle-meme
local function PoseElevee(d, now, x)
    d.p.x, d.p.y, d.p.z = -4, 6 * (1 - x), 92 + 30 * x
    d.t.x, d.t.y, d.t.z = 0.05, 0, 1
    d.t:Normalize()
    local w = now * (6 + 20 * x)
    d.n.x, d.n.y, d.n.z = cos(w), sin(w), 0
end

-- ── REPERE ──────────────────────────────────────────────────────────────────

local O, F, R = Vector(), Vector(), Vector()
local HAUT_MONDE = Vector(0, 0, 1)
-- le repere du porteur, lu une fois par image et garde dans son equipage (GetPos / EyeAngles allouent)
local function Repere(ply, r)
    if r and r.repImg == FrameNumber() then
        O:Set(r.repO) F:Set(r.repF) R:Set(r.repR) Avise:Set(r.repA)
        return
    end
    O:Set(ply:GetPos())
    local ea = ply:EyeAngles()
    local y = rad(ea.y)
    F.x, F.y, F.z = cos(y), sin(y), 0
    R.x, R.y, R.z = sin(y), -cos(y), 0
    local p = rad(Clamp(ea.p, -70, 70))
    Avise.x, Avise.y, Avise.z = cos(p), 0, -sin(p)
    if r then
        r.repImg, r.repYaw = FrameNumber(), ea.y
        r.repO:Set(O) r.repF:Set(F) r.repR:Set(R) r.repA:Set(Avise)
    end
end
-- angles d'un modele dont l'avant suit f et le haut suit n (n perpendiculaire a f), sans allocation
local function AnglesDe(ang, f, n)
    local yaw = math.deg(math.atan2(f.y, f.x))
    local pitch = -math.deg(math.asin(Clamp(f.z, -1, 1)))
    local sp, cp = sin(rad(pitch)), cos(rad(pitch))
    local sy, cy = sin(rad(yaw)), cos(rad(yaw))
    -- haut a roulis nul : (sp cy, sp sy, cp) ; axe du roulis : (sy, -cy, 0)
    local a = n.x * sp * cy + n.y * sp * sy + n.z * cp
    local b = n.x * sy - n.y * cy
    ang.p, ang.y, ang.r = pitch, yaw, math.deg(math.atan2(b, a))
    return ang
end
local function VersMonde(out, l) out.x = O.x + F.x * l.x + R.x * l.y out.y = O.y + F.y * l.x + R.y * l.y out.z = O.z + l.z end
local function DirMonde(out, l) out.x = F.x * l.x + R.x * l.y out.y = F.y * l.x + R.y * l.y out.z = l.z end
local function VersLocal(out, w)
    local dx, dy = w.x - O.x, w.y - O.y
    out.x, out.y, out.z = dx * F.x + dy * F.y, dx * R.x + dy * R.y, w.z - O.z
end
local function DirLocal(out, w) out.x, out.y, out.z = w.x * F.x + w.y * F.y, w.x * R.x + w.y * R.y, w.z end

-- monture : la lance a plat sous les pieds, la pointe devant ; elle se cabre quand on monte, penche dans les virages
local function PoseMonture(d, now, ply)
    local v = ply:GetVelocity()
    local av, cote = v.x * F.x + v.y * F.y, v.x * R.x + v.y * R.y
    d.p.x = -9 + Clamp(av / 900, -1, 1) * 3
    d.p.y = 0
    d.p.z = -3 + sin(now * 2.2) * 1.6
    d.t.x, d.t.y, d.t.z = 1, 0, Clamp(v.z / 1400, -0.35, 0.35) + Clamp(av / 6000, -0.08, 0.08)
    d.t:Normalize()
    local bank = Clamp(cote / 1400, -0.45, 0.45) + sin(now * 1.3) * 0.04
    d.n.x, d.n.y, d.n.z = 0, -bank, 1
    d.n:Normalize()
end

-- repos (26/11/2026, sh_chastiefol.lua) : la lance a plat SOUS le corps allonge, le long du corps. Placee d'apres les
-- os du porteur (c'est l'emote qui decide ou sont le bassin, la poitrine et le cou) : elle reste sous lui quel que soit
-- le modele. Coordonnees du monde (r.g, r.t, r.n). Repli sans os : sous l'origine.
-- 27/11 (retour de Slayn sur le lot 7 : « comme sur l'image ») : comme sur l'image de Polio, la pointe vers les PIEDS
-- (la lame depasse derriere eux) et le pommeau devant la tete, la ou la main gauche tient la hampe. Axe du corps pris
-- du bassin au cou (la tete, tournee sur le cote, le faussait).
local OS_REPOS = { "ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Neck1" }
-- REPOS_AVANT : le pommeau, devant le cou ; REPOS_DESSOUS : le dessus de la hampe, sous le bassin et la poitrine
local REPOS_DESSOUS, REPOS_AVANT = 9, 22
local function PoseCouchee(r, ply, now)
    local mdl = ply:GetModel()
    if r.osMdl ~= mdl then
        r.osMdl = mdl
        r.osB, r.osS, r.osH = ply:LookupBone(OS_REPOS[1]), ply:LookupBone(OS_REPOS[2]), ply:LookupBone(OS_REPOS[3])
    end
    local pb = r.osB and ply:GetBonePosition(r.osB)
    local ps = r.osS and ply:GetBonePosition(r.osS)
    local pc = r.osH and ply:GetBonePosition(r.osH)
    local lacet = rad(ply:GetNWFloat("ArkChastiefol_ReposLacet", 0))
    local ax, ay = cos(lacet), sin(lacet)
    local px, py, cz
    if pb and pc then
        local dx, dy = pc.x - pb.x, pc.y - pb.y
        local l = math.sqrt(dx * dx + dy * dy)
        if l > 6 then ax, ay = dx / l, dy / l end
        px, py = pc.x + ax * REPOS_AVANT, pc.y + ay * REPOS_AVANT
        cz = min(pb.z, ps and ps.z or pb.z) - REPOS_DESSOUS
    else
        local o = ply:GetPos()
        px, py, cz = o.x + ax * 40, o.y + ay * 40, o.z + 4
    end
    -- la pointe vers les pieds ; la poignee a L_POMMEAU du pommeau
    r.t.x, r.t.y, r.t.z = -ax, -ay, 0
    r.n.x, r.n.y, r.n.z = 0, 0, 1
    r.g.x, r.g.y, r.g.z = px - ax * L_POMMEAU, py - ay * L_POMMEAU, cz + sin(now * 1.1) * 0.5
end

-- LE DORMEUR (27/11/2026, meme retour) : l'emote de sommeil couche le corps a plat ventre, les bras tendus devant lui.
-- Des angles ajoutes os par os en font le dormeur de l'image : couche un peu sur le flanc gauche, le buste tourne vers
-- sa droite, la joue gauche sur l'avant-bras gauche (la main posee sur la hampe devant la tete), le bras droit qui
-- pend dans le vide, le genou droit leve et le pied redescendu sur la hampe, la jambe gauche tendue dessous. Angles
-- trouves au banc (chastiefol_lab, outils/pose_dormeur.lua, cibles_v6 : descente coordonnee vers des directions
-- voulues, comme le sceau des forces speciales) ; poses en LOCAL chez chaque client (ManipulateBoneAngles cote client :
-- rien sur le reseau), en fondu, et rendus tels qu'ils etaient au reveil.
CH.POSE_DORMEUR = {
    { "ValveBiped.Bip01_Pelvis", Angle(-25.5, -7.7, 8.9) },
    { "ValveBiped.Bip01_Neck1", Angle(11.6, 26.9, -9.0) },
    { "ValveBiped.Bip01_Head1", Angle(-24.0, -9.1, -22.4) },
    { "ValveBiped.Bip01_R_UpperArm", Angle(-64.9, 0.5, 15.9) },
    { "ValveBiped.Bip01_R_Forearm", Angle(-3.6, 57.6, 24.0) },
    { "ValveBiped.Bip01_R_Hand", Angle(1.2, -13.0, 39.1) },
    { "ValveBiped.Bip01_L_UpperArm", Angle(32.3, -14.0, -14.3) },
    { "ValveBiped.Bip01_L_Forearm", Angle(-4.7, 2.9, 0.0) },
    { "ValveBiped.Bip01_L_Hand", Angle(23.9, -38.9, 67.7) },
    { "ValveBiped.Bip01_R_Thigh", Angle(31.3, 12.8, 26.3) },
    { "ValveBiped.Bip01_R_Calf", Angle(-72.0, 105.8, 0.0) },
    { "ValveBiped.Bip01_L_Thigh", Angle(5.0, -0.3, -57.5) },
    { "ValveBiped.Bip01_L_Calf", Angle(-1.5, -25.4, -69.0) },
}
local DORMEUR_ENTREE, DORMEUR_SORTIE = 0.8, 0.25
local FONDU_LIT = 0.6
local dormeurs = setmetatable({}, { __mode = "k" })
CH.Dormeurs = dormeurs
local angOs = Angle()
-- les os du modele et leurs angles d'avant le repos (rendus au reveil)
local function OsDormeur(ply, s)
    local mdl = ply:GetModel()
    if s.mdl == mdl then return end
    if s.mdl then
        for i, b in pairs(s.ids) do if b then ply:ManipulateBoneAngles(b, s.avant[i]) end end
    end
    s.mdl, s.ids, s.avant = mdl, {}, {}
    -- les angles sont faits pour l'emote couchee sur le ventre : sur un modele sans elle (repli « dos a terre »), rien
    s.ok = (ply:LookupSequence(CH.POSTURES_REPOS[1]) or -1) >= 0
    for i, e in ipairs(CH.POSE_DORMEUR) do
        local b = ply:LookupBone(e[1])
        s.ids[i] = b or false
        s.avant[i] = b and ply:GetManipulateBoneAngles(b) or Angle()
    end
end
hook.Add("Think", "ArkChastiefol_Dormeur", function()
    for ply in pairs(rigs) do
        if not dormeurs[ply] and IsValid(ply) and CH.Repos(ply) then dormeurs[ply] = { k = 0 } end
    end
    if next(dormeurs) == nil then return end
    local dt = FrameTime()
    for ply, s in pairs(dormeurs) do
        if not IsValid(ply) then
            dormeurs[ply] = nil
        else
            OsDormeur(ply, s)
            local veut = CH.Repos(ply) and ply:Alive() and s.ok
            s.k = veut and min(s.k + dt / DORMEUR_ENTREE, 1) or max(s.k - dt / DORMEUR_SORTIE, 0)
            local x = Doux(s.k)
            for i, e in ipairs(CH.POSE_DORMEUR) do
                local b = s.ids[i]
                if b then
                    local a, v = e[2], s.avant[i]
                    angOs:SetUnpacked(v.p + a.p * x, v.y + a.y * x, v.r + a.r * x)
                    ply:ManipulateBoneAngles(b, angOs)
                end
            end
            if s.k <= 0 and not veut then dormeurs[ply] = nil end
        end
    end
end)

-- ── L'EQUIPAGE ──────────────────────────────────────────────────────────────

local HIST = 24
local NB_LAMES = 24
local MAX_PARTICULES = 70
-- les lames de jade de la Proliferation, plus grandes que le modele (24 u) pour se lire de loin
local ECH_LAME = 1.45
local function NouveauRig(arme)
    local r = { loc = Pose(), de = Pose(), tmp = Pose(), tmp2 = Pose(), g = Vector(), t = Vector(1, 0, 0), n = Vector(0, 0, 1),
        hist = {}, hi = 0, coupVu = -1, coupK = 0, tranche = false, vitesse = 0, prec = Vector(), precT = 0,
        etat = arme and 2 or 0, t0 = -10, vu = 0, calcule = 0, cachee = false, flash = -10, flashPos = Vector(),
        lumiere = -10, lancerVu = -1, croixVue = -1, prolifVu = -1, reformeVue = -1, emis = 0, auraT = 0,
        lames = {}, prolif = nil, ondes = {}, croix = {}, ang = Angle(), fins = {},
        repO = Vector(), repF = Vector(), repR = Vector(), repA = Vector(), repImg = -1, repYaw = 0,
        volP = Vector(), volD = Vector(1, 0, 0), volVu = -1 }
    for k = 1, MAX_PARTICULES do r.fins[k] = 0 end
    for k = 1, HIST do r.hist[k] = { b = Vector(), p = Vector(), at = -10, v = 0, coupe = false } end
    for i = 1, NB_LAMES do
        r.lames[i] = { pos = Vector(), prec = Vector(), dir = Vector(1, 0, 0), vole = false, fini = true, finT = -10,
            part = 0, parcouru = 0, h = {}, hi = 0, ang = Angle() }
        for k = 1, 8 do r.lames[i].h[k] = { p = Vector(), at = -10 } end
    end
    return r
end

local function Liberer(ply)
    local r = rigs[ply]
    if not r then return end
    if IsValid(r.mdl) then r.mdl:Remove() end
    if IsValid(r.mdlLame) then r.mdlLame:Remove() end
    if IsValid(r.mdlSpectre) then r.mdlSpectre:Remove() end
    if r.em then r.em:Finish() r.em = nil end
    if r.son then r.son:Stop() r.son = nil end
    if r.sonDrone then r.sonDrone:Stop() r.sonDrone = nil end
    if r.sonGarde then r.sonGarde:Stop() r.sonGarde = nil end
    rigs[ply] = nil
end

-- L'arme doit AUSSI porter les fonctions de son SWEP : chez certains joueurs, une Chastiefol arrive par moments avec
-- la bonne classe mais sans sa table (25/11/2026 : « attempt to call method 'VolEnCours' (a nil value) » en boucle,
-- lignes de la vue du pilote et de SetupMove, chez Poliokov). Sans elles, on la traite comme absente cette image-la.
local function Arme(ply)
    local w = ply:GetActiveWeapon()
    if IsValid(w) and w:GetClass() == CH.CLASSE and w.VolEnCours then return w end
end

-- 5 fois par seconde : qui porte la lance, et assez pres pour qu'on la voie
timer.Create("ArkChastiefol_Equipages", 0.2, 0, function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local ici = lp:GetPos()
    for _, ply in ipairs(player.GetAll()) do
        local arme = Arme(ply) ~= nil
        local veut = ply:Alive() and not ply:IsDormant() and ply:GetPos():DistToSqr(ici) < 3000 * 3000
            and (arme or ply:GetNWString("ArkMainItem", "") == CH.OBJET)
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

-- les sons du jeu choisis pour la lance (sh_chastiefol.lua, CH.SONS), par leur cle
local function Son(cle, pos, niveau, hauteur, vol)
    local s = CH.SONS[cle]
    if s then sound.Play(s, pos, niveau or 75, hauteur or 100, vol or 1) end
end

-- ── EFFETS PASSAGERS : feuilles et eclats (emetteur par lance, nombre plafonne) ─────────────────────────────

-- une place libre parmi MAX_PARTICULES (heure de fin de chaque particule vivante) ; aucune minuterie
local function Place(r, vie)
    local now = CurTime()
    local f = r.fins
    for k = 1, MAX_PARTICULES do
        if f[k] <= now then f[k] = now + vie return true end
    end
    return false
end

local function Emetteur(r, pos)
    if not r.em then r.em = ParticleEmitter(pos, false) end
    -- l'emetteur suit l'effet (ses bornes de rendu partent de sa position)
    r.em:SetPos(pos)
    return r.em
end

local function Feuille(r, pos, vel, vie, taille)
    if not Place(r, vie) then return end
    local em = Emetteur(r, pos)
    local p = em:Add(MAT_FEUILLE, pos)
    if not p then return end
    p:SetVelocity(vel)
    p:SetDieTime(vie)
    p:SetStartAlpha(240) p:SetEndAlpha(0)
    p:SetStartSize(taille) p:SetEndSize(taille * 0.7)
    p:SetRoll(math.Rand(0, 6.28)) p:SetRollDelta(math.Rand(-5, 5))
    local c = FEUILLES[math.random(#FEUILLES)]
    p:SetColor(c.r, c.g, c.b)
    p:SetGravity(GRAVITE)
    p:SetAirResistance(90)
    p:SetLighting(false)
    p:SetCollide(false)
end

local function Eclat(r, pos, vel, vie, taille, c)
    if not Place(r, vie) then return end
    local em = Emetteur(r, pos)
    local p = em:Add(MAT_ECLAT, pos)
    if not p then return end
    c = c or JADE_PALE
    p:SetVelocity(vel)
    p:SetDieTime(vie)
    p:SetStartAlpha(255) p:SetEndAlpha(0)
    p:SetStartSize(taille) p:SetEndSize(0)
    p:SetRoll(math.Rand(0, 6.28)) p:SetRollDelta(math.Rand(-2, 2))
    p:SetColor(c.r, c.g, c.b)
    p:SetAirResistance(140)
    p:SetLighting(false)
end

local vtmp = Vector()
local pa, pb = Vector(), Vector()
local function Gerbe(r, pos, nf, ne, force)
    force = force or 1
    for _ = 1, nf do
        vtmp.x, vtmp.y, vtmp.z = math.Rand(-1, 1), math.Rand(-1, 1), math.Rand(-0.2, 1)
        vtmp:Normalize() vtmp:Mul(math.Rand(120, 320) * force)
        Feuille(r, pos, vtmp, math.Rand(0.9, 1.7), math.Rand(3.5, 6.5))
    end
    for _ = 1, ne do
        vtmp.x, vtmp.y, vtmp.z = math.Rand(-1, 1), math.Rand(-1, 1), math.Rand(-0.6, 1)
        vtmp:Normalize() vtmp:Mul(math.Rand(200, 520) * force)
        Eclat(r, pos, vtmp, math.Rand(0.25, 0.55), math.Rand(6, 13))
    end
end

-- ondes au sol et croix de lumiere (quelques emplacements par lance)
local function Onde(r, pos, rayon, vie)
    for k = 1, 4 do
        local o = r.ondes[k]
        if not o or CurTime() - o.t0 > o.vie then
            r.ondes[k] = { pos = Vector(pos), rayon = rayon, vie = vie, t0 = CurTime() }
            return
        end
    end
end

-- ── CALCUL DES POSES ────────────────────────────────────────────────────────

local function Changer(r, etat, now, pos)
    r.etat, r.t0 = etat, now
end

local function PreparerCoup(r, k)
    Copier(r.de, r.loc)
    r.segDe = r.de
end

-- pose du coup k au temps tau (secondes a la cadence de base) ; rend vrai si le coup tient la lance, et s'il tranche
local function PoseCoup(r, k, tau, d, now, attente)
    local segs = SEG[k]
    local debut = r.de
    local t0 = 0
    for _, s in ipairs(segs) do
        if tau <= s.t1 then
            local x = Clamp((tau - t0) / max(s.t1 - t0, 1e-3), 0, 1)
            local e = s.e or Doux
            if s.vise then
                s.vise(r.tmp2)
                Melanger(d, debut, r.tmp2, e(x))
            elseif s.vers then
                Melanger(d, debut, s.vers, e(x))
            elseif s.arc then
                local a = s.arc.a0 + (s.arc.a1 - s.arc.a0) * e(x)
                SurArc(d, s.arc, a)
            elseif s.garde then
                PoseRepos(r.tmp2, now)
                Melanger(d, debut, r.tmp2, Doux(x))
            else
                Copier(d, debut)
            end
            return true, s.tranche == true
        end
        -- fin du segment : depart du suivant
        if s.vise then s.vise(r.tmp) debut = r.tmp
        elseif s.vers then debut = s.vers
        elseif s.arc then SurArc(r.tmp, s.arc, s.arc.a1) debut = r.tmp
        elseif s.garde then PoseRepos(r.tmp, now) debut = r.tmp end
        t0 = s.t1
    end
    if k == 5 and attente then
        -- le javelot attend le serveur : il reste arme au-dessus de l'epaule
        segs[#segs].vise(d)
        return true, false
    end
    return false, false
end

-- la Lance spirituelle en vol, plantee, puis revenue en main (repere du MONDE). Rend vrai si elle est hors de la main.
local vDir = Vector()
local function PoseJavelot(r, w, now, ply)
    local lt = w:GetLancerT()
    if lt <= 0 or lt < w:GetCoupDebut() - 0.05 then return false end
    local arr = w:GetLancerArrivee()
    local cad = CH.Cadence()
    -- temps plantee et retour du panel (lancer_plantee, lancer_retour), a la cadence ; jamais nuls (divisions)
    local plantee, retour = max(CH.Plantee() * cad, 1e-3), max(CH.Retour() * cad, 1e-3)
    local fin, dep = w:GetLancerFin(), w:GetLancerDepart()
    if now > arr + plantee + retour then return false end
    vDir:Set(fin) vDir:Sub(dep)
    local long = vDir:Length()
    if long < 1 then return false end
    vDir:Mul(1 / long)
    if now < arr then
        -- en vol : la pointe file de la main au point d'arrivee, la lance vrille
        local x = Clamp((now - lt) / max(arr - lt, 1e-3), 0, 1)
        local s = long * x
        r.g.x, r.g.y, r.g.z = dep.x + vDir.x * (s - L_POINTE * 0.9), dep.y + vDir.y * (s - L_POINTE * 0.9), dep.z + vDir.z * (s - L_POINTE * 0.9)
        r.t:Set(vDir)
        local w2 = now * 30
        r.n.x, r.n.y, r.n.z = R.x * cos(w2), R.y * cos(w2), sin(w2)
        r.tranche = true
        return true
    end
    -- plantee : la pointe dans la cible, la hampe vibre
    local pl = arr + plantee
    local vib = sin(now * 70) * 0.04 * Clamp((pl - now) / plantee, 0, 1)
    local gx, gy, gz = fin.x - vDir.x * L_POINTE * 0.75, fin.y - vDir.y * L_POINTE * 0.75, fin.z - vDir.z * L_POINTE * 0.75
    if now < pl then
        r.g.x, r.g.y, r.g.z = gx, gy, gz
        r.t:Set(vDir) r.t.z = r.t.z + vib r.t:Normalize()
        r.n:Set(HAUT_MONDE)
        r.tranche = false
        return true
    end
    -- le retour : elle revient en arc au-dessus de l'epaule
    local x = Doux(Clamp((now - pl) / retour, 0, 1))
    PoseRepos(r.tmp, now)
    VersMonde(vtmp, r.tmp.p)
    local h = sin(x * math.pi) * 60
    r.g.x, r.g.y, r.g.z = gx + (vtmp.x - gx) * x, gy + (vtmp.y - gy) * x, gz + (vtmp.z - gz) * x + h
    DirMonde(vtmp, r.tmp.t)
    r.t.x, r.t.y, r.t.z = vDir.x + (vtmp.x - vDir.x) * x, vDir.y + (vtmp.y - vDir.y) * x, vDir.z + (vtmp.z - vDir.z) * x
    r.t:Normalize()
    DirMonde(pb, r.tmp.n)
    r.n.x, r.n.y, r.n.z = HAUT_MONDE.x + (pb.x - HAUT_MONDE.x) * x, HAUT_MONDE.y + (pb.y - HAUT_MONDE.y) * x,
        HAUT_MONDE.z + (pb.z - HAUT_MONDE.z) * x
    r.tranche = x < 0.6
    return true
end

-- le Vol libre (repere du MONDE) : la lance suit la position du serveur, lissee, la pointe en avant, en vrillant
-- lentement ; revenue a l'epaule, elle se fond dans sa pose de repos en 0,15 s. Rend vrai tant qu'elle est pilotee.
local VOL_FONDU = 0.15
local function PoseVol(r, w, now)
    local vd, vf = w:GetVolDebut(), w:GetVolFin()
    if vd <= 0 then return false end
    local enVol = vf < vd
    if not enVol and now >= vf + VOL_FONDU then return false end
    if r.volVu ~= vd then
        r.volVu = vd
        r.volP:Set(r.g) r.volD:Set(r.t)
    end
    if enVol then
        local a = 1 - math.exp(-FrameTime() * 16)
        local p, d = w:GetVolPos(), w:GetVolDir()
        r.volP.x, r.volP.y, r.volP.z = r.volP.x + (p.x - r.volP.x) * a, r.volP.y + (p.y - r.volP.y) * a, r.volP.z + (p.z - r.volP.z) * a
        r.volD.x, r.volD.y, r.volD.z = r.volD.x + (d.x - r.volD.x) * a, r.volD.y + (d.y - r.volD.y) * a, r.volD.z + (d.z - r.volD.z) * a
        if r.volD:LengthSqr() < 0.01 then r.volD:Set(F) end
        r.volD:Normalize()
        r.g:Set(r.volP)
        r.t:Set(r.volD)
        -- le plat tourne autour de la hampe (cote horizontal, puis haut)
        local sx, sy = r.t.y, -r.t.x
        local l = math.sqrt(sx * sx + sy * sy)
        if l < 0.01 then sx, sy, l = R.x, R.y, 1 end
        sx, sy = sx / l, sy / l
        local ux, uy, uz = sy * r.t.z, -sx * r.t.z, sx * r.t.y - sy * r.t.x
        local w2 = now * 9
        local c, s = cos(w2), sin(w2)
        r.n.x, r.n.y, r.n.z = sx * c + ux * s, sy * c + uy * s, uz * s
        r.tranche = true
        return true
    end
    local x = Doux(Clamp((now - vf) / VOL_FONDU, 0, 1))
    PoseRepos(r.tmp, now)
    VersMonde(vtmp, r.tmp.p)
    r.g.x, r.g.y, r.g.z = r.volP.x + (vtmp.x - r.volP.x) * x, r.volP.y + (vtmp.y - r.volP.y) * x, r.volP.z + (vtmp.z - r.volP.z) * x
    DirMonde(vtmp, r.tmp.t)
    r.t.x, r.t.y, r.t.z = r.volD.x + (vtmp.x - r.volD.x) * x, r.volD.y + (vtmp.y - r.volD.y) * x, r.volD.z + (vtmp.z - r.volD.z) * x
    r.t:Normalize()
    DirMonde(r.n, r.tmp.n)
    r.tranche = x < 0.5
    return true
end

local function Calculer(ply, r, now)
    if r.calcule == FrameNumber() then return end
    r.calcule = FrameNumber()
    Repere(ply, r)
    local regl = Reglages(ply)
    REG_DOS = regl and Transfo(regl.back, "back") or nil
    REG_MAIN = regl and Transfo(regl.hand, "hand") or nil
    local w = Arme(ply)
    if w then CH.PostureVol(w) end

    -- rangee (0), degainage (1), en main (2), rangement (3)
    if w and (r.etat == 0 or r.etat == 3) then
        Changer(r, 1, now)
        Son("degainer", ply:GetPos() + Vector(0, 0, 70), 72, 108, 0.8)
    elseif not w and (r.etat == 1 or r.etat == 2) then
        Changer(r, 3, now)
        Son("rengainer", ply:GetPos() + Vector(0, 0, 70), 68, 105, 0.7)
    end
    if r.etat == 1 and now - r.t0 >= DEGAINE then r.etat = 2 end
    if r.etat == 3 and now - r.t0 >= RENGAINE then r.etat = 0 end

    local d = r.loc
    local tranche = false
    local monde = false
    local couche = false
    r.cachee = false

    if r.etat == 0 then
        PoseRangee(d, now)
    elseif r.etat == 1 or r.etat == 3 then
        -- degainage : de travers dans le dos a l'epaule, en tournoyant ; rangement : l'inverse
        local x = Clamp((now - r.t0) / (r.etat == 1 and DEGAINE or RENGAINE), 0, 1)
        if r.etat == 3 then x = 1 - x end
        PoseRangee(r.tmp, now)
        PoseRepos(r.tmp2, now)
        Melanger(d, r.tmp, r.tmp2, Doux(x))
        -- un tour complet sur elle-meme : le plat tourne autour de la pointe (n cos + (t x n) sin)
        local tour = Doux(x) * math.pi * 2
        local c, s = cos(tour), sin(tour)
        local cx, cy, cz = d.t.y * d.n.z - d.t.z * d.n.y, d.t.z * d.n.x - d.t.x * d.n.z, d.t.x * d.n.y - d.t.y * d.n.x
        d.n.x, d.n.y, d.n.z = d.n.x * c + cx * s, d.n.y * c + cy * s, d.n.z * c + cz * s
        d.n:Normalize()
        d.p.z = d.p.z + sin(x * math.pi) * 18
        tranche = x > 0.15 and x < 0.85
    else
        local k, debut = w:GetCoup(), w:GetCoupDebut()
        if k > 0 and debut ~= r.coupVu then
            r.coupVu = debut
            PreparerCoup(r, k)
            r.coupK = k
        end
        local tau = (now - debut) / CH.Cadence()
        local enCoup = false
        -- la Proliferation : la lance monte, se divise, puis se reforme
        local pd, pf = w:GetProlifDebut(), w:GetProlifFin()
        if CH.Monte(ply) then
            if CH.Repos(ply) then
                PoseCouchee(r, ply, now)
                monde = true
                couche = true
            else
                PoseMonture(d, now, ply)
                tranche = ply:GetVelocity():LengthSqr() > 250 * 250
            end
            enCoup = true
        elseif pd > 0 and (pf < pd or now < pf + 0.05) and now - pd < 8 then
            local x = Clamp((now - pd) / CH.DIVISION, 0, 1)
            PoseElevee(d, now, Doux(x))
            enCoup = true
            r.cachee = now >= pd + CH.DIVISION
        elseif PoseVol(r, w, now) then
            monde = true
            tranche = r.tranche
            enCoup = true
        elseif PoseJavelot(r, w, now, ply) then
            monde = true
            tranche = r.tranche
            enCoup = true
        elseif k > 0 and r.coupK == k and tau >= 0 then
            local attente = k == 5 and w:GetLancerT() < debut - 0.05 and tau < 0.9
            enCoup, tranche = PoseCoup(r, k, tau, d, now, attente)
        end
        if enCoup then
            r.paradeT = nil
        else
            PoseRepos(d, now)
            if ply:GetNWBool("ArkChastiefolParade", false) then
                r.paradeT = r.paradeT or now
                PoseParade(r.tmp, now)
                Melanger(d, d, r.tmp, Doux(Clamp((now - r.paradeT) / 0.12, 0, 1)))
                tranche = true
            else
                r.paradeT = nil
            end
        end
    end
    r.tranche = tranche
    if not monde then
        VersMonde(r.g, d.p) DirMonde(r.t, d.t) DirMonde(r.n, d.n)
    end
    -- le plat, perpendiculaire a la pointe
    local dd = r.n:Dot(r.t)
    r.n.x, r.n.y, r.n.z = r.n.x - r.t.x * dd, r.n.y - r.t.y * dd, r.n.z - r.t.z * dd
    if r.n:LengthSqr() < 0.01 then r.n:Set(HAUT_MONDE) end
    r.n:Normalize()

    -- 27/11 : en s'allongeant (et en se relevant), la lance glisse et tourne d'un demi-tour sous lui au lieu de sauter
    -- d'une pose a l'autre (couchee, la pointe va vers les pieds ; en monture, devant). Le depart est garde RELATIF au
    -- porteur (O) : allonge en plein vol, il redescend et la lance descend avec lui au lieu de rester en l'air.
    if couche ~= r.couche then
        if r.finT and now - r.finT < 0.25 then
            r.trG, r.trA = r.trG or Vector(), r.trA or Angle()
            r.trG.x, r.trG.y, r.trG.z = r.finG.x - r.finO.x, r.finG.y - r.finO.y, r.finG.z - r.finO.z
            AnglesDe(r.trA, r.finTv, r.finN)
            r.trT0 = now
        end
        r.couche = couche
    end
    if r.trT0 then
        local x = (now - r.trT0) / FONDU_LIT
        if x >= 1 then
            r.trT0 = nil
        else
            local k = Doux(x)
            r.angTr = r.angTr or Angle()
            local a = LerpAngle(k, r.trA, AnglesDe(r.angTr, r.t, r.n))
            local gx, gy, gz = O.x + r.trG.x, O.y + r.trG.y, O.z + r.trG.z
            r.g.x, r.g.y, r.g.z = gx + (r.g.x - gx) * k, gy + (r.g.y - gy) * k, gz + (r.g.z - gz) * k + sin(x * math.pi) * 6
            r.t:Set(a:Forward())
            r.n:Set(a:Up())
        end
    end
    r.finG, r.finTv, r.finN, r.finO = r.finG or Vector(), r.finTv or Vector(), r.finN or Vector(), r.finO or Vector()
    r.finG:Set(r.g) r.finTv:Set(r.t) r.finN:Set(r.n) r.finO:Set(O)
    r.finT = now

    -- vitesse de la pointe (trainee, son de vol)
    local px, py, pz = r.g.x + r.t.x * L_POINTE, r.g.y + r.t.y * L_POINTE, r.g.z + r.t.z * L_POINTE
    local dt = now - r.precT
    if dt > 0 and dt < 0.2 then
        local dx, dy, dz = px - r.prec.x, py - r.prec.y, pz - r.prec.z
        r.vitesse = Lerp(0.35, r.vitesse, math.sqrt(dx * dx + dy * dy + dz * dz) / dt)
    end
    r.prec.x, r.prec.y, r.prec.z, r.precT = px, py, pz, now
end

-- ── LES MODELES ─────────────────────────────────────────────────────────────

local function DessinerLance(r)
    local m = r.mdl
    if not IsValid(m) then r.mdl = Modele(CH.MODELE, ECH) m = r.mdl end
    if not IsValid(m) then return end
    m:SetPos(r.g)
    m:SetAngles(AnglesDe(r.ang, r.t, r.n))
    m:InvalidateBoneCache()
    m:DrawModel()
end

-- les « z z Z » du dormeur (27/11, comme sur l'image) : trois lettres qui montent de la tete en se balancant et
-- s'effacent, tournees vers la camera ; dessinees avec la lance (meme passe, une fois par vue), a moins de 1200 u
surface.CreateFont("ArkChastiefol_Z", { font = "Arial", size = 64, weight = 900, antialias = true })
local Z_LETTRES = { "z", "z", "Z" }
local Z_BORD = Color(20, 40, 70, 200)
local zPos, zAng = Vector(), Angle()
local function DessinerZ(ply, r, now)
    local s = dormeurs[ply]
    if not s or s.k < 0.7 then return end
    if r.osTeteMdl ~= r.osMdl then
        r.osTeteMdl = r.osMdl
        r.osTete = ply:LookupBone("ValveBiped.Bip01_Head1")
    end
    local c = r.osTete and ply:GetBonePosition(r.osTete)
    if not c then return end
    if EyePos():DistToSqr(c) > 1200 * 1200 then return end
    zAng.p, zAng.y, zAng.r = 0, EyeAngles().y - 90, 90
    local fond = Clamp((s.k - 0.7) / 0.3, 0, 1)
    for i = 1, 3 do
        local x = (now * 0.32 + (i - 1) / 3) % 1
        zPos.x = c.x + sin(now * 1.4 + i * 2.1) * 2.2 - r.t.x * x * 5
        zPos.y = c.y + cos(now * 1.1 + i * 1.7) * 2.2 - r.t.y * x * 5
        zPos.z = c.z + 9 + x * 18
        local a = 255 * fond * min(x / 0.18, 1) * (1 - x)
        Z_BORD.a = a * 0.8
        cam.Start3D2D(zPos, zAng, 0.06 + x * 0.07)
        draw.SimpleTextOutlined(Z_LETTRES[i], "ArkChastiefol_Z", 0, 0, Col(JADE_PALE, 1, a), TEXT_ALIGN_CENTER,
            TEXT_ALIGN_CENTER, 3, Z_BORD)
        cam.End3D2D()
    end
end

local vu = setmetatable({}, { __mode = "k" })
hook.Add("PostPlayerDraw", "ArkChastiefol_Dessin", function(ply, flags)
    local r = rigs[ply]
    if not r or ARK_PasseRefraction then return end
    -- 25/11/2026 (retour de Polio : « on ne voit pas les attaques ») : la lance EST l'arme et ses coups, pas un
    -- cosmetique. Elle passait par ARK_CosmeticCulled : en mode ULTRA (ark_hide_cosmetics) elle disparaissait chez
    -- les autres, et la « guerre fluide » la coupait des 800-1100 u, avec ses coups, sa trainee et les lames de la
    -- Proliferation. Comme les ailes de l'Eveil Ciel (cl_marque_maudite.lua), elle ne connait que la distance des
    -- equipages (3000 u, plus haut).
    if ARK_UneFoisParVue and ARK_UneFoisParVue(vu, ply, flags) then return end
    local now = CurTime()
    Calculer(ply, r, now)
    r.vu = FrameNumber()
    if r.cachee then return end
    DessinerLance(r)
    -- catalyseur de lame (02/12/2026) : la lance dessinée est la lame que suit le catalyseur équipé (le rendu des
    -- catalyseurs lit la marque de l'arme active, SWEP:ArkMarquerDessin, comme pour un katana)
    local w = ply:GetActiveWeapon()
    if IsValid(r.mdl) and IsValid(w) and w:GetClass() == CH.CLASSE and w.ArkMarquerDessin then w:ArkMarquerDessin(r.mdl) end
    if r.couche then DessinerZ(ply, r, now) end
end)

-- repos (26/11/2026) : le corps allonge garde le cap qu'il avait en s'allongeant, la camera tourne librement. Inscrit
-- au catalogue du dessin des joueurs (cl_ark_dessin_joueur.lua, comme la transe Aburame) : appele seulement pour un
-- porteur allonge. Le cap est rendu apres le dessin de la lance (ordre du catalogue : ..._Dessin avant ..._ReposCapFin).
local capSauve = setmetatable({}, { __mode = "k" })
local capRepos = Angle()
hook.Add("PrePlayerDraw", "ArkChastiefol_ReposCap", function(ply)
    if not ply:GetNWBool("ArkChastiefol_Repos", false) then return end
    local s = capSauve[ply]
    if not s then s = Angle() capSauve[ply] = s end
    s:Set(ply:GetRenderAngles())
    capRepos.y = ply:GetNWFloat("ArkChastiefol_ReposLacet", 0)
    ply:SetRenderAngles(capRepos)
    ply.ArkChastiefol_CapPose = true
end)
hook.Add("PostPlayerDraw", "ArkChastiefol_ReposCapFin", function(ply)
    if not ply.ArkChastiefol_CapPose then return end
    ply.ArkChastiefol_CapPose = nil
    local s = capSauve[ply]
    if s then ply:SetRenderAngles(s) end
end)

-- ── EFFETS ──────────────────────────────────────────────────────────────────

local oeil = Vector()

-- la lueur de jade qui habite la lame (plus vive pendant un coup)
local function Aura(r, now, fort)
    render.SetMaterial(MAT_LUEUR)
    local pulse = 0.75 + 0.25 * sin(now * 3.1)
    local a = (0.35 + 0.65 * fort) * pulse
    for i = 0, 2 do
        local f = L_LAME0 + (L_POINTE - L_LAME0) * (0.15 + i * 0.32)
        pa.x, pa.y, pa.z = r.g.x + r.t.x * f, r.g.y + r.t.y * f, r.g.z + r.t.z * f
        render.DrawSprite(pa, 26 - i * 5, 26 - i * 5, Col(JADE, a))
    end
    -- le joyau de la garde
    pa.x, pa.y, pa.z = r.g.x + r.t.x * 26 * ECH, r.g.y + r.t.y * 26 * ECH, r.g.z + r.t.z * 26 * ECH
    render.DrawSprite(pa, 18, 18, Col(JADE_PALE, a * 0.6, 200))
end

-- la trainee : un ruban de lumiere entre le milieu de la lame et la pointe, qui s'efface en 0,16 s
local DUREE_TRAINEE = 0.16
local liste = {}
local function Echantillonner(r, now)
    local k = r.hi % HIST + 1
    r.hi = k
    local e = r.hist[k]
    local f0 = L_LAME0 * 0.9
    e.b.x, e.b.y, e.b.z = r.g.x + r.t.x * f0, r.g.y + r.t.y * f0, r.g.z + r.t.z * f0
    e.p.x, e.p.y, e.p.z = r.g.x + r.t.x * L_POINTE, r.g.y + r.t.y * L_POINTE, r.g.z + r.t.z * L_POINTE
    e.at = now
    e.v = r.vitesse
    e.coupe = r.tranche
end
local function DessinerTrainee(r, now)
    local n, k = 0, r.hi
    for j = 0, HIST - 1 do
        local e = r.hist[(k - j - 1) % HIST + 1]
        if now - e.at > DUREE_TRAINEE then break end
        n = n + 1 liste[n] = e
    end
    if n < 2 then return end
    local fort = false
    for j = 1, n do if liste[j].v > 260 and liste[j].coupe then fort = true break end end
    if not fort then return end
    render.SetMaterial(MAT_RUBAN)
    mesh.Begin(MATERIAL_QUADS, n - 1)
    for j = 1, n - 1 do
        local a, b = liste[j], liste[j + 1]
        local fa = Clamp((a.v - 260) / 500, 0, 1) * (1 - (now - a.at) / DUREE_TRAINEE) * (a.coupe and 1 or 0.3)
        local fb = Clamp((b.v - 260) / 500, 0, 1) * (1 - (now - b.at) / DUREE_TRAINEE) * (b.coupe and 1 or 0.3)
        local ua, ub = (j - 1) / (n - 1), j / (n - 1)
        mesh.Position(a.b) mesh.TexCoord(0, 0.5 - ua * 0.5, 0) mesh.Color(JADE.r * fa, JADE.g * fa, JADE.b * fa, 255 * fa) mesh.AdvanceVertex()
        mesh.Position(a.p) mesh.TexCoord(0, 0.5 - ua * 0.5, 1) mesh.Color(JADE_PALE.r * fa, JADE_PALE.g * fa, JADE_PALE.b * fa, 255 * fa) mesh.AdvanceVertex()
        mesh.Position(b.p) mesh.TexCoord(0, 0.5 - ub * 0.5, 1) mesh.Color(JADE_PALE.r * fb, JADE_PALE.g * fb, JADE_PALE.b * fb, 255 * fb) mesh.AdvanceVertex()
        mesh.Position(b.b) mesh.TexCoord(0, 0.5 - ub * 0.5, 0) mesh.Color(JADE.r * fb, JADE.g * fb, JADE.b * fb, 255 * fb) mesh.AdvanceVertex()
    end
    mesh.End()
end

-- les ondes au sol (moulinet, croix, eclat des lames)
local function DessinerOndes(r, now)
    render.SetMaterial(MAT_ANNEAU)
    for k = 1, 4 do
        local o = r.ondes[k]
        if o then
            local x = (now - o.t0) / o.vie
            if x >= 0 and x <= 1 then
                local f = (1 - x) ^ 1.5
                local s = o.rayon * 2 * (0.25 + 0.75 * Vif(x))
                render.DrawQuadEasy(o.pos, HAUT_MONDE, s, s, Col(JADE, f), x * 40)
            end
        end
    end
end

-- la croix de lumiere au bout de la Lance spirituelle : deux faisceaux qui se croisent, un eclair, des feuilles
local function DessinerCroix(r, now)
    for k = 1, 2 do
        local c = r.croix[k]
        if c then
            local x = (now - c.t0) / 0.75
            if x >= 0 and x <= 1 then
                local f = (1 - x) ^ 1.3
                local l = 120 + 260 * Vif(min(x * 2.2, 1))
                local lg = 46 * f + 6
                render.SetMaterial(MAT_RUBAN)
                pa:Set(c.pos) pa.z = pa.z - l * 0.45
                pb:Set(c.pos) pb.z = pb.z + l * 0.75
                render.DrawBeam(pa, pb, lg, 0, 1, Col(JADE_PALE, f))
                -- la barre de la croix fait toujours face a qui regarde (horizontale, perpendiculaire au regard)
                local cx, cy = c.pos.y - oeil.y, oeil.x - c.pos.x
                local cl = math.sqrt(cx * cx + cy * cy)
                if cl > 1 then cx, cy = cx / cl, cy / cl else cx, cy = c.cote.x, c.cote.y end
                pa.x, pa.y, pa.z = c.pos.x - cx * l * 0.55, c.pos.y - cy * l * 0.55, c.pos.z + l * 0.12
                pb.x, pb.y, pb.z = c.pos.x + cx * l * 0.55, c.pos.y + cy * l * 0.55, c.pos.z + l * 0.12
                render.DrawBeam(pa, pb, lg, 0, 1, Col(JADE_PALE, f))
                render.SetMaterial(MAT_LUEUR)
                local s = 380 * (1 - x) ^ 2 + 40
                pa:Set(c.pos) pa.z = pa.z + l * 0.12
                render.DrawSprite(pa, s, s, Col(JADE, f, 255))
                render.SetMaterial(MAT_ECLAT)
                CS.r, CS.g, CS.b, CS.a = 255 * f, 255 * f, 255 * f, 255
                render.DrawSprite(pa, s * 0.8, s * 0.8, CS)
            end
        end
    end
end

-- ── LES LAMES DE JADE (Proliferation) : simulees ici comme au serveur, pour le seul rendu ─────────────────────

local LAME_MIN, LAME_MAX = Vector(-4, -4, -4), Vector(4, 4, 4)
local trL = { mins = LAME_MIN, maxs = LAME_MAX, mask = MASK_SHOT }
local resL = {}
trL.output = resL
local butV = Vector()

local function DemarrerProlif(r, w, ply, now)
    local n, delai, intervalle, ab = CH.Prolif()
    n = w:GetProlifNombre() > 0 and w:GetProlifNombre() or n
    local pd = w:GetProlifDebut()
    r.prolif = { t0 = pd, n = n, delai = delai, vitesse = max(CH.Num(ab, "vitesse_lames", 2300), 200),
        portee = CH.Num(ab, "portee_lames", 1400), guidage = CH.Num(ab, "guidage_lames", 420), salve = false }
    for i = 1, NB_LAMES do
        local b = r.lames[i]
        b.fini = i > n
        b.vole = false
        b.finT = -10
        b.part = pd + delai + (i - 1) * intervalle
        b.parcouru = 0
        b.hi = 0
        for k = 1, 8 do b.h[k].at = -10 end
    end
    -- la division : un eclair de jade et une gerbe de feuilles a la place de la lance
    r.flash = pd + CH.DIVISION
end

local function But(w)
    local c = w:GetProlifCible()
    if IsValid(c) and (not c:IsPlayer() or c:Alive()) then butV:Set(c:WorldSpaceCenter()) else butV:Set(w:GetProlifPoint()) end
    return butV
end

local fan = Vector()
local function TicLames(r, w, ply, now, dt)
    local P = r.prolif
    if not P then return end
    local but = But(w)
    local x0 = P.t0 + CH.DIVISION
    local tout = true
    for i = 1, P.n do
        local b = r.lames[i]
        if not b.fini then
            tout = false
            if not b.vole then
                -- elle gagne sa place dans l'eventail, en sortant de la lance (au-dessus du porteur)
                CH.Eventail(fan, ply, i, P.n, now, r.repYaw, O)
                local x = Clamp((now - x0) / max(P.delai - CH.DIVISION, 0.05), 0, 1)
                local e = Vif(x)
                pa.x, pa.y, pa.z = r.g.x + r.t.x * 30, r.g.y + r.t.y * 30, r.g.z + r.t.z * 30
                b.pos.x, b.pos.y, b.pos.z = pa.x + (fan.x - pa.x) * e, pa.y + (fan.y - pa.y) * e, pa.z + (fan.z - pa.z) * e
                b.dir:Set(but) b.dir:Sub(b.pos) b.dir:Normalize()
                if now >= b.part then
                    b.vole = true
                    CH.Eventail(b.pos, ply, i, P.n, now, r.repYaw, O)
                    b.dir:Set(but) b.dir:Sub(b.pos) b.dir:Normalize()
                    if not P.salve then P.salve = true end
                    Eclat(r, b.pos, vector_origin, 0.25, 18, JADE_PALE)
                end
            else
                b.prec:Set(b.pos)
                CH.Voler(b, dt, but, P.vitesse, P.guidage)
                b.parcouru = b.parcouru + P.vitesse * dt
                trL.start, trL.endpos, trL.filter = b.prec, b.pos, ply
                util.TraceHull(trL)
                if resL.Hit or b.parcouru >= P.portee then
                    b.fini = true
                    b.finT = now
                    local pos = resL.Hit and resL.HitPos or b.pos
                    b.pos:Set(pos)
                    Gerbe(r, pos, 3, 4, 0.7)
                    Onde(r, pos, 34, 0.35)
                end
            end
            -- trace de la lame (pour sa trainee)
            local k = b.hi % 8 + 1
            b.hi = k
            b.h[k].p:Set(b.pos)
            b.h[k].at = now
        elseif now - b.finT < 0.12 then
            tout = false
        end
    end
    if tout and now > P.t0 + CH.DIVISION + 0.2 then r.prolif = nil end
end

local function DessinerLames(r, now)
    local P = r.prolif
    if not P then return end
    -- deux modeles, chacun a son echelle fixee UNE fois a la creation : changer l'echelle d'un modele a chaque
    -- image fait fuir un verrou du cache des modeles (« insane lock count », le jeu s'arrete)
    local m, sp = r.mdlLame, r.mdlSpectre
    if not IsValid(m) then r.mdlLame = Modele(CH.MODELE_LAME, ECH_LAME) m = r.mdlLame end
    if not IsValid(sp) then r.mdlSpectre = Modele(CH.MODELE_LAME, ECH_LAME * 1.12) sp = r.mdlSpectre end
    for i = 1, P.n do
        local b = r.lames[i]
        local vis = not b.fini and now >= P.t0 + CH.DIVISION
        if vis then
            -- le modele, puis sa copie spectrale additive (un peu plus grande)
            local ang = AnglesDe(b.ang, b.dir, HAUT_MONDE)
            if IsValid(m) then
                m:SetPos(b.pos) m:SetAngles(ang) m:InvalidateBoneCache()
                m:DrawModel()
            end
            if IsValid(sp) then
                sp:SetPos(b.pos) sp:SetAngles(ang) sp:InvalidateBoneCache()
                render.MaterialOverride(MAT_SPECTRE)
                render.SetBlend(0.8)
                sp:DrawModel()
                render.SetBlend(1)
                render.MaterialOverride(nil)
            end
            render.SetMaterial(MAT_LUEUR)
            render.DrawSprite(b.pos, 30, 30, Col(JADE, 0.7, 180))
            -- sa trainee
            if b.vole then
                render.SetMaterial(MAT_RUBAN)
                local n = 0
                for j = 0, 7 do
                    local e = b.h[(b.hi - j - 1) % 8 + 1]
                    if now - e.at > 0.1 then break end
                    n = n + 1 liste[n] = e
                end
                if n >= 2 then
                    render.StartBeam(n)
                    for j = 1, n do
                        local f = 1 - (j - 1) / (n - 1)
                        render.AddBeam(liste[j].p, 9 * f + 1, (j - 1) / (n - 1), Col(JADE, f))
                    end
                    render.EndBeam()
                end
            end
        end
    end
end

-- ── LES CONTACTS DU SERVEUR : feuilles, eclats, ondes, croix ─────────────────────────────────────────────────

net.Receive("ArkChastiefol_Contact", function()
    local ply = net.ReadEntity()
    local genre = net.ReadUInt(3)
    local k = net.ReadUInt(3)
    local n = net.ReadUInt(4)
    local pts = {}
    for i = 1, n do pts[i] = net.ReadVector() end
    local r = IsValid(ply) and rigs[ply]
    if not r then return end
    local C = CH.CONTACT
    local now = CurTime()
    if genre == C.CROIX then
        -- la croix : au premier point (l'arrivee de la lance)
        local fin = pts[1]
        if fin then
            local slot = (r.croixSlot or 0) % 2 + 1
            r.croixSlot = slot
            local cote = Vector(r.t.y, -r.t.x, 0)
            if cote:LengthSqr() < 0.01 then cote:Set(R) end
            cote:Normalize()
            r.croix[slot] = { pos = Vector(fin), t0 = now, cote = cote }
            local sol = util.TraceLine({ start = fin + Vector(0, 0, 10), endpos = fin - Vector(0, 0, 200), mask = MASK_SOLID_BRUSHONLY })
            Onde(r, sol.HitPos + Vector(0, 0, 2), 170, 0.6)
            Gerbe(r, fin, 14, 10, 1.4)
            r.lumiere = now
            r.lumierePos = Vector(fin)
        end
        for i = 2, #pts do Gerbe(r, pts[i], 3, 3) end
    else
        for i = 1, #pts do
            Gerbe(r, pts[i], genre == C.TRANSPERCE and 6 or 4, genre == C.PARFAITE and 10 or 5, genre == C.PARFAITE and 1.3 or 1)
        end
        -- parade parfaite, projectile arrete : un eclat de lumiere de jade au point de contact
        if genre == C.PARFAITE and pts[1] then r.lumiere = now r.lumierePos = Vector(pts[1]) end
    end
end)

-- le vent de la MONTURE (25/11/2026) : la boucle ne joue plus que quand le porteur file sur sa lance, plus forte avec la
-- vitesse. Avant, elle tournait tant que la lance etait degainee (« bruit de tondeuse » au bout de 5 min, Polio).
local function SonVol(ply, r, actif)
    local vit = actif and ply:GetVelocity():Length() or 0
    actif = actif and vit > 160
    if actif and not r.son then
        r.son = CreateSound(ply, CH.SONS.vent_monture)
        if r.son then r.son:SetSoundLevel(66) r.son:PlayEx(0.0, 100) end
    elseif not actif and r.son then
        r.son:FadeOut(0.5)
        r.son = nil
    end
    if r.son then
        r.son:ChangeVolume(Clamp((vit - 160) / 900, 0.12, 0.75), 0.15)
        r.son:ChangePitch(Clamp(90 + vit / 40, 90, 125), 0.15)
    end
end

-- la parade (invulnerabilite) : le chant de la lance qui tournoie, tant que la garde tient (2,6 s au plus)
local function SonGarde(ply, r, actif)
    if actif and not r.sonGarde then
        r.sonGarde = CreateSound(ply, CH.SONS.garde)
        if r.sonGarde then r.sonGarde:SetSoundLevel(72) r.sonGarde:PlayEx(0.8, 100) end
    elseif not actif and r.sonGarde then
        r.sonGarde:FadeOut(0.2)
        r.sonGarde = nil
    end
end

-- le Vol libre : un bourdon de vent et de cristal attache a la LANCE (pas au porteur), qui monte avec la vitesse
local function SonDrone(r, actif)
    if actif and not r.sonDrone and IsValid(r.mdl) then
        r.sonDrone = CreateSound(r.mdl, CH.SONS.vol_libre)
        if r.sonDrone then r.sonDrone:SetSoundLevel(80) r.sonDrone:PlayEx(0.0, 100) end
    elseif not actif and r.sonDrone then
        r.sonDrone:FadeOut(0.25)
        r.sonDrone = nil
    end
    if r.sonDrone then
        r.sonDrone:ChangeVolume(Clamp(0.45 + r.vitesse / 2400, 0.45, 1), 0.1)
        r.sonDrone:ChangePitch(Clamp(88 + r.vitesse / 30, 88, 145), 0.1)
    end
end

local function DessinerEffets(ply, r, now)
    local w = Arme(ply)
    local dt = Clamp(now - (r.auraT or now), 0, 0.05)
    r.auraT = now
    local fort = r.tranche and 1 or (r.etat == 1 and 0.6 or 0)

    -- la Proliferation : demarrage, division, reforme
    if w then
        local pd = w:GetProlifDebut()
        if pd > 0 and pd ~= r.prolifVu and now - pd < 1 then
            r.prolifVu = pd
            DemarrerProlif(r, w, ply, now)
        end
        local pf = w:GetProlifFin()
        if pf > pd and now >= pf and r.reformeVue ~= pf and now - pf < 1 then
            r.reformeVue = pf
            r.flash = now
            Son("reforme", r.g, 72, 100, 0.9)
        end
        TicLames(r, w, ply, now, dt)
        -- le Moulinet balaie le sol : une onde de jade a ses pieds, touche ou pas
        local deb = w:GetCoupDebut()
        if w:GetCoup() == 4 and r.ondeCoup ~= deb and now - deb >= CH.COUPS[4].contact * CH.Cadence() and now - deb < 1 then
            r.ondeCoup = deb
            pa:Set(ply:GetPos()) pa.z = pa.z + 3
            Onde(r, pa, 150, 0.45)
            Gerbe(r, r.g + r.t * 40, 4, 6, 0.8)
        end
    end
    if r.flash and now - r.flash < 0.35 and now >= r.flash then
        r.flashPos.x, r.flashPos.y, r.flashPos.z = r.g.x + r.t.x * 30, r.g.y + r.t.y * 30, r.g.z + r.t.z * 30
        if not r.flashFait or r.flashFait ~= r.flash then
            r.flashFait = r.flash
            Gerbe(r, r.flashPos, 10, 10, 1.1)
            r.lumiere = now
            r.lumierePos = Vector(r.flashPos)
        end
        local x = (now - r.flash) / 0.35
        render.SetMaterial(MAT_LUEUR)
        local s = 140 * (1 - x) + 20
        render.DrawSprite(r.flashPos, s, s, Col(JADE, 1 - x, 255))
    end

    if not r.cachee then
        Aura(r, now, fort)
        -- la parade (invulnerabilite) : la lance tournoie autour du porteur ; deux anneaux couches a hauteur de
        -- poitrine et de genoux, et une lueur qui l'enveloppe, lisibles sous tous les angles
        if r.etat == 2 and r.paradeT then
            local x = Clamp((now - r.paradeT) / 0.15, 0, 1)
            local tPar = PARADE_R * 2 + 40
            VersMonde(pa, V_PARADE)
            render.SetMaterial(MAT_ANNEAU)
            render.DrawQuadEasy(pa, HAUT_MONDE, tPar * x, tPar * x, Col(JADE, 0.6 * x), now * 300)
            render.DrawQuadEasy(pa, HAUT_MONDE, (tPar - 24) * x, (tPar - 24) * x, Col(JADE_PALE, 0.3 * x), -now * 200)
            pb:Set(pa) pb.z = pb.z - 30
            render.DrawQuadEasy(pb, HAUT_MONDE, (tPar - 30) * x, (tPar - 30) * x, Col(JADE, 0.3 * x), -now * 240)
            render.SetMaterial(MAT_LUEUR)
            pb.z = pb.z + 15
            render.DrawSprite(pb, 150 * x, 190 * x, Col(JADE, 0.22 * x))
        end
        -- la trainee, echantillonnee a 60 Hz au plus
        if now - (r.hist[r.hi] and r.hist[r.hi].at or 0) >= 1 / 60 then Echantillonner(r, now) end
        DessinerTrainee(r, now)
        -- feuilles et eclats arraches a la lame quand elle file ; rares au repos
        local taux = (r.vitesse > 300 and r.tranche) and 34 or (r.etat == 2 and 1.2 or 0.4)
        r.acc = (r.acc or 0) + taux * dt
        while r.acc >= 1 do
            r.acc = r.acc - 1
            local f = math.Rand(L_LAME0, L_POINTE)
            pa.x, pa.y, pa.z = r.g.x + r.t.x * f, r.g.y + r.t.y * f, r.g.z + r.t.z * f
            vtmp.x, vtmp.y, vtmp.z = math.Rand(-1, 1), math.Rand(-1, 1), math.Rand(-1, 1)
            if math.random() < 0.55 then
                vtmp:Mul(30) vtmp:Add(LEVE)
                Feuille(r, pa, vtmp, math.Rand(0.8, 1.5), math.Rand(2.5, 4.5))
            else
                vtmp:Mul(20)
                Eclat(r, pa, vtmp, math.Rand(0.3, 0.6), math.Rand(3, 6))
            end
        end
    end
    DessinerLames(r, now)
    DessinerOndes(r, now)
    DessinerCroix(r, now)

    -- la lumiere : pendant un coup, a la croix, a la division et a la reforme
    local lum = (r.tranche and r.vitesse > 300) or now - (r.lumiere or -10) < 0.5 or (r.prolif ~= nil)
    if lum then
        local dl = DynamicLight(8192 + ply:EntIndex())
        if dl then
            local eclat = now - (r.lumiere or -10) < 0.5
            if eclat and r.lumierePos then pb:Set(r.lumierePos)
            else pb.x, pb.y, pb.z = r.g.x + r.t.x * 40, r.g.y + r.t.y * 40, r.g.z + r.t.z * 40 end
            dl.pos = pb
            dl.r, dl.g, dl.b = JADE.r, JADE.g, JADE.b
            dl.brightness = eclat and 4 or 1.6
            dl.decay = 900
            dl.size = eclat and 420 or 200
            dl.dietime = now + 0.12
        end
    end
    SonVol(ply, r, CH.Monte(ply) and O:DistToSqr(oeil) < 1200 * 1200)
    SonDrone(r, w and w:VolEnCours())
    SonGarde(ply, r, r.etat == 2 and r.paradeT ~= nil)
end

-- LES EFFETS QUI PORTENT LOIN : la Lance spirituelle en vol et sa croix, les lames de la Proliferation, les ondes.
-- Ils doivent se voir meme quand le porteur est hors champ (on regarde la cible, pas le lanceur) : la pose est alors
-- calculee ici, et la lance en vol dessinee ici, puisque le dessin du porteur (PostPlayerDraw) n'a pas eu lieu.
local function EffetsLoin(ply, r, now)
    local w = Arme(ply)
    if w and (w:LancerEnCours() or w:ProlifEnCours() or now - w:GetProlifFin() < 0.5) then return true end
    if w and (w:VolEnCours() or now - w:GetVolFin() < VOL_FONDU) then return true end
    if r.prolif then return true end
    for k = 1, 2 do local c = r.croix[k] if c and now - c.t0 < 0.8 then return true end end
    for k = 1, 4 do local o = r.ondes[k] if o and now - o.t0 < o.vie then return true end end
    return false
end

-- le 2e argument vaut vrai dans la vue principale des que le ciel 2D est dessine (OPTIMISATION.md §4 bis) : seul le
-- 3e (ciel 3D) est a sauter
hook.Add("PostDrawOpaqueRenderables", "ArkChastiefol_Loin", function(bDepth, _, b3DSky)
    if bDepth or b3DSky or not next(rigs) then return end
    local now, img = CurTime(), FrameNumber()
    for ply, r in pairs(rigs) do
        if IsValid(ply) and r.vu ~= img and EffetsLoin(ply, r, now) then
            Calculer(ply, r, now)
            r.vuLoin = img
            local w = Arme(ply)
            if not r.cachee and w and (w:LancerEnCours() or w:VolEnCours() or now - w:GetVolFin() < VOL_FONDU) then DessinerLance(r) end
        end
    end
end)

-- Test du ciel sur le 3e argument (ciel 3D) : a Kiri le 2e est vrai dans la vue principale des que le ciel est dans
-- le cadre, et rien n'etait dessine (report #67 ; meme defaut que Rita, 5a8ff0a2c). ARK_KIRI_RENDU = passe de la
-- salle du ciel de Kiri : rien a y dessiner.
hook.Add("PostDrawTranslucentRenderables", "ArkChastiefol_Effets", function(bDepth, _, b3DSky)
    if bDepth or b3DSky or ARK_KIRI_RENDU then return end
    if not next(rigs) then return end
    local now, img = CurTime(), FrameNumber()
    oeil:Set(EyePos())
    for ply, r in pairs(rigs) do
        if IsValid(ply) and (r.vu >= img - 1 or r.vuLoin == img) then
            Repere(ply, r)
            DessinerEffets(ply, r, now)
        else
            if r.son then r.son:Stop() r.son = nil end
            if r.sonDrone then r.sonDrone:Stop() r.sonDrone = nil end
            if r.sonGarde then r.sonGarde:Stop() r.sonGarde = nil end
        end
    end
end)

-- ── LA VUE DU PILOTE (Vol libre) ────────────────────────────────────────────────────────────────────────────
-- Le pilote regarde par-dessus sa lance : 95 u derriere elle, un peu au-dessus, dans le sens de la visee (la souris
-- la dirige). La camera de jeu (ark_core) se retire le temps du vol (ARK_CAM_CEDE) ; la vue rattrape la lance sans
-- traverser un mur.
local function Pilote(ply)
    if ply ~= LocalPlayer() then return false end
    local w = Arme(ply)
    return w ~= nil and w:VolEnCours() and rigs[ply] ~= nil
end
ARK_CAM_CEDE = ARK_CAM_CEDE or {}
ARK_CAM_CEDE.Chastiefol = Pilote

local camVol, camVolOk = Vector(), false
local trCam = { mask = MASK_SOLID_BRUSHONLY }
local resCam = {}
trCam.output = resCam
local VUE = { origin = Vector(), angles = Angle(), fov = 82, drawviewer = true, znear = 2 }
hook.Add("CalcView", "ArkChastiefol_Pilote", function(ply, pos, ang, fov)
    if not Pilote(ply) then camVolOk = false return end
    local r = rigs[ply]
    -- la pose de la lance est calculee ici : le corps du pilote sort souvent de l'ecran (ou du cull) pendant le vol,
    -- et la vue lirait sinon la pose d'une image ou il n'a pas ete dessine (camera figee)
    Calculer(ply, r, CurTime())
    local f = ang:Forward()
    pa.x, pa.y, pa.z = r.g.x + r.t.x * 28, r.g.y + r.t.y * 28, r.g.z + r.t.z * 28
    pb.x, pb.y, pb.z = pa.x - f.x * 95, pa.y - f.y * 95, pa.z - f.z * 95 + 22
    trCam.start, trCam.endpos = pa, pb
    util.TraceLine(trCam)
    if resCam.Hit then pb:Set(resCam.HitPos) pb:Add(resCam.HitNormal * 3) end
    if not camVolOk then camVol:Set(pos) camVolOk = true end
    local a = math.min(1, FrameTime() * 12)
    camVol.x, camVol.y, camVol.z = camVol.x + (pb.x - camVol.x) * a, camVol.y + (pb.y - camVol.y) * a, camVol.z + (pb.z - camVol.z) * a
    VUE.origin:Set(camVol)
    VUE.angles:Set(ang)
    VUE.fov = (ARK_CamFov and ARK_CamFov(fov) or fov)
    return VUE
end)
hook.Add("ShouldDrawLocalPlayer", "ArkChastiefol_Pilote", function(ply)
    if Pilote(ply) then return true end
end)

-- la prediction du client fige le pilote comme le serveur (sv_chastiefol.lua) : sans ca il marchait chez lui puis
-- revenait en arriere a chaque correction. Touches seulement, la vitesse reste (reculs, tirages).
local SANS_SAUT = bit.bnot(IN_JUMP)
hook.Add("SetupMove", "ArkChastiefol_Vol", function(ply, mv)
    if ply ~= LocalPlayer() then return end
    local w = Arme(ply)
    if not (w and w:VolEnCours()) then return end
    mv:SetForwardSpeed(0) mv:SetSideSpeed(0) mv:SetUpSpeed(0)
    mv:SetButtons(bit.band(mv:GetButtons(), SANS_SAUT))
end)

-- ── LE COMBO A L'ECRAN ──────────────────────────────────────────────────────

local COL_FOND, COL_VIDE, COL_PLEIN = Color(10, 12, 16, 190), Color(64, 72, 84, 220), Color(170, 220, 255)
local COL_TEXTE = Color(236, 250, 244, 235)
local COL_BRISEE = Color(232, 96, 84, 235)
hook.Add("HUDPaint", "ArkChastiefol_Combo", function()
    local lp = LocalPlayer()
    local w = IsValid(lp) and Arme(lp)
    if not w then return end
    local now = CurTime()
    local k = w:GetCoup()
    local coup = CH.COUPS[k]
    local actif = coup and now <= w:GetCoupDebut() + coup.duree * CH.Cadence() + CH.Reprise()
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
    -- le Vol libre : le temps qui reste (en vol) ou la recharge (une fine barre sous le combo)
    local cfg = CH.Cfg() or {}
    local yb = y0 + s + 4 + math.floor(s * 1.4)
    local lb, hb = larg * 2, math.max(2, math.floor(s * 0.22))
    local frac, nom
    if w:VolEnCours() then
        frac = 1 - Clamp((now - w:GetVolDebut()) / CH.Num(cfg, "vol_duree", 9), 0, 1)
        nom = "Vol libre"
    elseif w:GetVolFin() > 0 and not w:VolPret(now) then
        frac = Clamp((now - w:GetVolFin()) / CH.Num(cfg, "vol_recharge", 10), 0, 1)
    end
    if frac then
        local xb = math.floor(ScrW() / 2 - lb / 2)
        surface.SetDrawColor(COL_FOND) surface.DrawRect(xb - 1, yb - 1, lb + 2, hb + 2)
        surface.SetDrawColor(nom and COL_PLEIN or COL_VIDE) surface.DrawRect(xb, yb, math.floor(lb * frac), hb)
        if nom then draw.SimpleText(nom, "ArkUI_Small", ScrW() / 2, yb + hb + 3, COL_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP) end
    end
    -- la jauge de la parade (sv_chastiefol.lua) : pendant l'invulnerabilite, et tant qu'elle remonte ; trop basse pour
    -- relever la garde (sous garde_reprise) : rouge, « Recharge »
    local j = lp:GetNWFloat("ArkChastiefol_Jauge", 1)
    local garde = lp:GetNWBool("ArkChastiefolParade", false)
    if garde or j < 0.999 then
        local basse = not garde and j * CH.Num(cfg, "garde_max", 100) < CH.Num(cfg, "garde_reprise", 35)
        local yg = yb + hb + ((frac and nom) and math.floor(s * 1.5) or 0) + math.floor(s * 0.5)
        local xg = math.floor(ScrW() / 2 - lb / 2)
        surface.SetDrawColor(COL_FOND) surface.DrawRect(xg - 1, yg - 1, lb + 2, hb + 2)
        surface.SetDrawColor(basse and COL_BRISEE or (garde and COL_PLEIN or COL_VIDE))
        surface.DrawRect(xg, yg, math.floor(lb * Clamp(j, 0, 1)), hb)
        if garde or basse then
            draw.SimpleText(garde and "Invulnérable" or "Recharge", "ArkUI_Small", ScrW() / 2, yg + hb + 3,
                basse and COL_BRISEE or COL_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end
end)

-- ── L'EDITEUR DE POSITION (inventaire, clic droit « Modifier la position ») ─────────────────────────────────
-- Ouvert a la place de l'editeur commun des epees pour cet objet (registre ArkSwordEditeursPropres de
-- cl_sword_offset_editor.lua). Deux poignees dans le repere du porteur (voir « LA PLACE DE LA LANCE » plus haut) ; la
-- vraie lance bouge en direct, et un fantome montre la place qu'on ne voit pas (le dos quand elle est degainee,
-- l'epaule quand elle est rangee).
local function AncreReglage()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    return lp:GetPos(), Angle(0, lp:EyeAngles().y, 0)
end

local function DefautReglage(cle)
    local p0 = REG_POS0[cle]
    return { x = p0.x, y = p0.y, z = p0.z, p = 0, w = 0, r = 0 }
end

local fantome = nil
local poseFantome = Pose()
local angFantome = Angle()
local gFantome, tFantome, nFantome = Vector(), Vector(), Vector()

local function DessinerFantome(modeKey)
    local lp = LocalPlayer()
    if not IsValid(lp) or not ArkSwordEditing or ArkSwordEditing.itemID ~= CH.OBJET then return end
    -- la vraie lance montre deja cette place (degainee : l'epaule ; rangee : le dos)
    if rigs[lp] and ((modeKey == "hand") == (Arme(lp) ~= nil)) then return end
    Repere(lp, nil)
    REG_MAIN = Transfo(ArkSwordEditing.hand, "hand")
    REG_DOS = Transfo(ArkSwordEditing.back, "back")
    local now = CurTime()
    if modeKey == "hand" then PoseRepos(poseFantome, now) else PoseRangee(poseFantome, now) end
    VersMonde(gFantome, poseFantome.p) DirMonde(tFantome, poseFantome.t) DirMonde(nFantome, poseFantome.n)
    local dd = nFantome:Dot(tFantome)
    nFantome.x, nFantome.y, nFantome.z = nFantome.x - tFantome.x * dd, nFantome.y - tFantome.y * dd, nFantome.z - tFantome.z * dd
    if nFantome:LengthSqr() < 0.01 then nFantome:Set(HAUT_MONDE) end
    nFantome:Normalize()
    if not IsValid(fantome) then
        fantome = ClientsideModel(CH.MODELE, RENDERGROUP_OPAQUE)
        if not IsValid(fantome) then return end
        fantome:SetNoDraw(true)
        fantome:SetModelScale(ECH)
    end
    fantome:SetPos(gFantome)
    fantome:SetAngles(AnglesDe(angFantome, tFantome, nFantome))
    fantome:InvalidateBoneCache()
    render.SetBlend(0.55)
    fantome:DrawModel()
    render.SetBlend(1)
end

-- meme chemin que l'editeur commun : le staff pose la place de reference de tout le serveur, un joueur la sienne (par
-- personnage, visible par tous) ; "back2" porte la marque de format de la lance
local function SauverReglage()
    if not ArkSwordEditing or ArkSwordEditing.itemID ~= CH.OBJET then return end
    local payload = util.TableToJSON({ back = ArkSwordEditing.back, hand = ArkSwordEditing.hand, back2 = REG_MARQUE })
    local estStaff = ARK_STAFF and ARK_STAFF.IsStaffOrWhitelisted and ARK_STAFF.IsStaffOrWhitelisted(LocalPlayer())
    if estStaff then
        net.Start("ARK_SwordGlobal_Save")
            net.WriteString(CH.CLASSE)
            net.WriteString(payload)
        net.SendToServer()
        chat.AddText(Color(120, 220, 120), "[Position Épée] Place de la Chastiefol sauvegardée pour tout le monde.")
    else
        net.Start("ARK_Sword_SaveOffsets")
            net.WriteString(CH.OBJET)
            net.WriteString(payload)
        net.SendToServer()
        chat.AddText(Color(120, 220, 120), "[Position Épée] Place de la Chastiefol sauvegardée (perso, visible par tous).")
    end
end

function CH.Editeur()
    local G = ARK_GIZMO3D
    local lp = LocalPlayer()
    if not G or not G.Open or not IsValid(lp) then return end
    -- fermer AVANT de poser l'etat : l'onClose de la session precedente remet ArkSwordEditing a nil
    if G.IsOpen and G.IsOpen() then G.Close() end
    if ArkInventory and ArkInventory.CloseMenu and IsValid(ArkInventory.frame) then ArkInventory.CloseMenu() end

    -- chaque poignee part du reglage en vigueur (au format de la lance), sinon de sa place d'origine
    local actuel = Reglages(lp) or {}
    local function Depart(cle)
        local v = actuel[cle]
        if not istable(v) then return DefautReglage(cle) end
        return { x = tonumber(v.x) or 0, y = tonumber(v.y) or 0, z = tonumber(v.z) or 0,
            p = tonumber(v.p) or 0, w = tonumber(v.w) or 0, r = tonumber(v.r) or 0 }
    end
    ArkSwordEditing = { itemID = CH.OBJET, back = Depart("back"), hand = Depart("hand"), back2 = table.Copy(REG_MARQUE) }

    G.Open({
        title = "Position : Chastiefol",
        sub = "La lance suit sa poignée",
        modes = {
            { key = "back", label = "Rangée (dos)", composition = "fru", freezeAnchor = true,
                defaults = DefautReglage("back"), getAnchor = AncreReglage },
            { key = "hand", label = "Dégainée (épaule)", composition = "fru", freezeAnchor = true,
                defaults = DefautReglage("hand"), getAnchor = AncreReglage },
        },
        values = { back = ArkSwordEditing.back, hand = ArkSwordEditing.hand },
        drawGhost = DessinerFantome,
        onSave = SauverReglage,
        onClose = function()
            if IsValid(fantome) then fantome:Remove() end
            fantome = nil
            ArkSwordEditing = nil
        end,
    })
end

ArkSwordEditeursPropres = ArkSwordEditeursPropres or {}
ArkSwordEditeursPropres[CH.OBJET] = CH.Editeur

