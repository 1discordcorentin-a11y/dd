-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/ark_suiko/cl_bourgeon.lua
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

-- SUIKO, rang B : Bourgeon de renaissance (client).
--
-- Trois vrais modeles (Clan_Suiko/modele/bourgeon.py), joues a la main sur les heures de l'entite
-- (ent_ark_suiko_bourgeon). Rien n'est mis a l'echelle : tout est dans les sequences.
--   bourgeon  sous l'allie. « avale » : les pointes percent en couronne, puis les petales montent (8 m) et se ferment
--             sur lui (0,9 s) ; « plonge » : il s'enfonce, serre par ses racines (0,5 s). Coupe avant la fermeture :
--             « avale » rejoue a l'envers, peau sechee (0,8 s).
--   vague     la crete de terre de 3 m qui court du bourgeon a l'arrivee, posee sur le sol : « monte », « roule »,
--             « retombe ». Des mottes devant, des petales qui retombent derriere.
--   lotus     a l'arrivee, 10,7 m : « ouvre » (0,6 s), « tenue » (boucle), « fane » (1,2 s).
-- Le sol : etoile sous le bourgeon, eclat sous le lotus (cl_sol.lua, forme « petite ») ; une onde de fleurs de 12 m
-- autour du lotus, qui reste 20 s (cl_fleurs.lua). L'allie emporte voit par la vague (ARK_CINE : la camera part de la
-- vue de jeu et y revient en fondu).
--
-- COUT : deux niveaux de detail par modele (le leger pour /fps ULTRA et ark_suiko_fx 0) ; particules seulement de pres ;
-- au-dela de LOD.LOIN rien. Un modele cree par image au plus ; chacun retire des qu'il a fini.

ARK_SUIKO = ARK_SUIKO or {}
local S = ARK_SUIKO
local B = S.BOURGEON_FX or {}
S.BOURGEON_FX = B

-- duree des boucles et des sequences de la vague (celles des modeles, bourgeon.py)
B.AVALE, B.MONTE, B.RETOMBE = 0.9, 0.3, 0.4
B.BOUCLE_ROULE, B.BOUCLE_TENUE = 0.6, 2.0

local function Cyc(x)
    if x < 0 then return 0 end
    if x > 0.999 then return 0.999 end
    return x
end

--- Ce que jouent les trois modeles a l'heure `now` ; ecrit dans e (nil : pas dessine) :
---   e.bSeq, e.bCyc, e.bSkin  le bourgeon ;  e.vSeq, e.vCyc, e.vU  la vague (vU : avancement de 0 a 1) ;
---   e.lSeq, e.lCyc  le lotus. Lua pur sur les heures de l'entite : se joue aussi hors jeu.
function B.Pose(ent, e, now)
    local d, c, a = ent:GetDebut(), ent:GetCoupe(), ent:GetArrive()
    local f = ent:Fermeture()
    e.bSeq, e.vSeq, e.lSeq = nil, nil, nil
    if now < d then return e end
    if c > 0 then
        -- coupe avant la fermeture : il se rouvre a l'envers et seche
        local k = (now - c) / ent.FANE_BOURGEON
        if k < 1 then
            local cc = Cyc((c - d) / B.AVALE)
            e.bSeq, e.bCyc, e.bSkin = "avale", Cyc(cc * (1 - math.max(0, k))), 1
        end
        return e
    end
    if now < f then
        e.bSeq, e.bCyc, e.bSkin = "avale", Cyc((now - d) / B.AVALE), 0
    elseif a <= 0 then
        e.bSeq, e.bCyc, e.bSkin = "avale", 0.999, 0 -- ferme : la suite n'est pas encore arrivee
    elseif now < ent:Depart() then
        e.bSeq, e.bCyc, e.bSkin = "plonge", Cyc((now - f) / ent.PLONGE), 0
    end
    if a <= 0 then return e end
    local dp = ent:Depart()
    if now >= dp and now < a + B.RETOMBE then
        e.vU = ent:AvanceVague(now)
        if now >= a then
            e.vSeq, e.vCyc = "retombe", Cyc((now - a) / B.RETOMBE)
        elseif now < dp + B.MONTE then
            e.vSeq, e.vCyc = "monte", Cyc((now - dp) / B.MONTE)
        else
            e.vSeq, e.vCyc = "roule", ((now - dp - B.MONTE) / B.BOUCLE_ROULE) % 1
        end
    end
    local ouvert, tenu = a + ent.ECLOT, a + ent.ECLOT + ent.TIENT
    if now >= a and now < tenu + ent.FANE then
        if now < ouvert then
            e.lSeq, e.lCyc = "ouvre", Cyc((now - a) / ent.ECLOT)
        elseif now < tenu then
            e.lSeq, e.lCyc = "tenue", ((now - ouvert) / B.BOUCLE_TENUE) % 1
        else
            e.lSeq, e.lCyc = "fane", Cyc((now - tenu) / ent.FANE)
        end
    end
    return e
end

if not CLIENT then return end

local FX, SOL, LOD, FLEURS = S.FX, S.SOL, S.LOD, S.FLEURS
local Rand, max, min, sqrt = math.Rand, math.max, math.min, math.sqrt
local DOSSIER = "models/slayn/arkaia/arkaia_suiko_bourgeon/arkaia_suiko_"
local NOMS = { "bourgeon", "vague", "lotus" }
local PREMIERE = { bourgeon = "avale", vague = "monte", lotus = "ouvre" }
-- le sol casse sous le bourgeon (ses racines vont a 3,4 m) et sous le lotus (10,7 m de large)
B.SOL_DEPART, B.SOL_ARRIVEE = 170, 250
-- l'onde de fleurs autour du lotus : 12 m de rayon, rien sous le pied de l'allie, vitesse du front, duree apres le lotus
B.FLEURS_RAYON, B.FLEURS_TROU, B.FLEURS_FRONT, B.FLEURS_RESTENT = 480, 110, 900, 20
-- la camera de l'allie : recul et hauteur derriere ce qu'elle suit, vise devant
B.CAM_RECUL, B.CAM_HAUT, B.CAM_DEVANT, B.CAM_VISE = 300, 200, 220, 50
local TERRE, FLEUR, SECHE, ROSE = { 96, 74, 56 }, { 206, 160, 246 }, { 128, 102, 72 }, { 255, 200, 236 }
local VIOLET = { 176, 110, 255 }
local BORNE_A, BORNE_B = Vector(-260, -260, -140), Vector(260, 260, 420)

local jeton = -1
local function Creer(nom)
    if jeton == FrameNumber() then return nil end
    jeton = FrameNumber()
    local m = ClientsideModel(DOSSIER .. nom .. ".mdl", RENDERGROUP_OPAQUE)
    if not IsValid(m) then return nil end
    m:SetNoDraw(true)
    m:DrawShadow(false)
    -- tout ce que le dessin reglera, regle une fois ici : le premier dessin n'ajoute rien a la table du modele
    m:ResetSequence(m:LookupSequence(PREMIERE[nom]))
    m:SetPlaybackRate(0)
    m:SetCycle(0)
    m:SetSkin(0)
    m:SetLOD(-1)
    m.ArkSeq, m.ArkSkin = PREMIERE[nom], 0
    return m
end

local function Etat(ent)
    local e = ent.ArkB
    if e then return e end
    if ent:GetDebut() == 0 then return nil end -- les heures ne sont pas encore arrivees
    e = { o = ent:GetPos(), debut = ent:GetDebut(), m = {}, fait = {}, niv = 0, petit = false, yaw = 0 }
    ent.ArkB = e
    ent:SetRenderBounds(BORNE_A, BORNE_B)
    -- l'etoile sous l'allie : elle tient tant que le bourgeon est la (reglee quand on sait s'il plonge ou s'il fane)
    if CurTime() < e.debut + ent.ANNONCE + ent.FERME + ent.PLONGE then
        e.sol = SOL.Ouvrir{ pos = e.o, rayon = B.SOL_DEPART, forme = "petite", debut = e.debut, secousse = 0.8, teinte = VIOLET,
            temps = { annonce = ent.ANNONCE, montee = ent.FERME, tenue = 6, retombee = 0.8 } }
    end
    return e
end
B.Etat = Etat

--- vrai une seule fois, si l'heure vient de passer (un retardataire ne rejoue pas les temps forts)
local function Passe(e, nom, now, heure)
    if e.fait[nom] or now < heure then return false end
    e.fait[nom] = true
    return now < heure + 0.6
end

-- ── La camera de l'allie emporte ───────────────────────────────────────────────────────────────────────────────────
--- Derriere ce que voit l'allie (le bourgeon, puis la crete, puis le lotus), sur la ligne du voyage, vise devant :
--- l'angle ne change pas, rien n'est alloue par image. Fondus d'entree et de sortie (ARK_CINE) ; la sortie commence
--- quand il est pose dans le lotus.
local function Camera(ent, e, now, a)
    if not (ARK_CINE and ARK_CINE.Play) or ent:GetAllie() ~= LocalPlayer() then return end
    local sortie = a + ent.SORTIE
    if now >= sortie then return end
    local o, b, dx, dy = e.o, e.arr, e.dx, e.dy
    local dp = ent:Depart()
    local VO = Vector()
    local AN = Angle(math.deg(math.atan2(B.CAM_HAUT - B.CAM_VISE, B.CAM_RECUL + B.CAM_DEVANT)), e.yaw, 0)
    e.cineFin = sortie + 0.9
    ARK_CINE.Play{ duration = e.cineFin - now, blendIn = 0.45, blendOut = 0.8, shot = function(_, _, base)
        local u = math.Clamp((CurTime() - dp) / max(0.01, a - dp), 0, 1)
        VO:SetUnpacked(o.x + (b.x - o.x) * u - dx * B.CAM_RECUL, o.y + (b.y - o.y) * u - dy * B.CAM_RECUL,
            o.z + (b.z - o.z) * u + B.CAM_HAUT)
        return VO, AN, base.fov
    end }
end

-- le sol sous le chemin de la vague, releve une fois a la fermeture
B.NB_PIED = 8
local TR, TRES = { start = Vector(), endpos = Vector(), mask = MASK_SOLID_BRUSHONLY }, {}
TR.output = TRES
local function Relever(e)
    local o, b = e.o, e.arr
    e.pied = {}
    for i = 0, B.NB_PIED do
        local u = i / B.NB_PIED
        local x, y, z = o.x + (b.x - o.x) * u, o.y + (b.y - o.y) * u, o.z + (b.z - o.z) * u
        TR.start:SetUnpacked(x, y, z + 120)
        TR.endpos:SetUnpacked(x, y, z - 240)
        util.TraceLine(TR)
        e.pied[i] = TRES.Hit and not TRES.StartSolid and TRES.HitPos.z or z
    end
end

--- L'arrivee est connue (fermeture) : la direction du voyage, le sol du chemin, les bornes de dessin jusqu'au lotus,
--- les fleurs de l'arrivee, la camera de l'allie. Une seule fois par bourgeon (e.arr).
local function Arrivee(ent, e, now, a)
    local b = ent:GetArrivee()
    e.arr = Vector(b)
    e.vp = Vector(b)
    Relever(e)
    local dx, dy = b.x - e.o.x, b.y - e.o.y
    local l = sqrt(dx * dx + dy * dy)
    if l < 1 then dx, dy, l = 1, 0, 1 end
    e.dx, e.dy = dx / l, dy / l
    e.yaw = math.deg(math.atan2(e.dy, e.dx))
    local rx, ry, rz = b.x - e.o.x, b.y - e.o.y, b.z - e.o.z
    ent:SetRenderBounds(Vector(min(0, rx) - 260, min(0, ry) - 260, min(0, rz) - 140), Vector(max(0, rx) + 260, max(0, ry) + 260, max(0, rz) + 420))
    if e.sol then SOL.Regler(e.sol, ent:Depart()) end
    if FLEURS and now < ent:FinVie() + B.FLEURS_RESTENT then
        e.fleurs = FLEURS.Semer{ pos = e.arr, rayon = B.FLEURS_RAYON, trou = B.FLEURS_TROU, vitesse = B.FLEURS_FRONT,
            fin = ent:FinVie() + B.FLEURS_RESTENT }
    end
    Camera(ent, e, now, a)
end

-- ── Particules (dix fois par seconde) ──────────────────────────────────────────────────────────────────────────────
local P = Vector()
local function Emetteur(e, cle, pos)
    if not e[cle] then e[cle] = ParticleEmitter(pos, false) end
    return e[cle]
end

--- la terre se fend sous l'allie, quelques eclats violets
local function Fente(e, n)
    local em = Emetteur(e, "em", e.o)
    for i = 1, n do
        local a = Rand(0, 6.2832)
        P:SetUnpacked(e.o.x + math.cos(a) * Rand(40, 150), e.o.y + math.sin(a) * Rand(40, 150), e.o.z + Rand(2, 16))
        if i % 3 == 0 then FX.Eclat(em, P, VIOLET, Rand(10, 18), Rand(0.5, 0.9)) else FX.Volute(em, P, TERRE, Rand(40, 70), Rand(1, 1.6), 100) end
    end
end

--- les petales se ferment : un eclat clair au sommet
local function Ferme(e, n)
    local em = Emetteur(e, "em", e.o)
    for _ = 1, n do
        P:SetUnpacked(e.o.x + Rand(-30, 30), e.o.y + Rand(-30, 30), e.o.z + Rand(280, 320))
        FX.Eclat(em, P, FX.T.CLAIR, Rand(14, 26), Rand(0.4, 0.8))
    end
end

--- il plonge : la terre rejaillit tout autour
local function Plonge(e, n)
    local em = Emetteur(e, "em", e.o)
    for _ = 1, n do
        local a = Rand(0, 6.2832)
        P:SetUnpacked(e.o.x + math.cos(a) * Rand(90, 160), e.o.y + math.sin(a) * Rand(90, 160), e.o.z + Rand(4, 40))
        FX.Volute(em, P, TERRE, Rand(60, 100), Rand(1.2, 2), 120)
    end
end

--- la crete : des mottes devant, des petales qui retombent derriere elle
local function Sillage(e, pos, n)
    local em = Emetteur(e, "emV", pos)
    for i = 1, n do
        P:SetUnpacked(pos.x + e.dx * Rand(30, 70) + Rand(-60, 60) * e.dy, pos.y + e.dy * Rand(30, 70) - Rand(-60, 60) * e.dx, pos.z + Rand(10, 60))
        FX.Volute(em, P, TERRE, Rand(50, 80), Rand(0.8, 1.4), 110)
        P:SetUnpacked(pos.x - e.dx * Rand(60, 160) + Rand(-80, 80) * e.dy, pos.y - e.dy * Rand(60, 160) - Rand(-80, 80) * e.dx, pos.z + Rand(40, 110))
        FX.Petale(em, P, i % 3 == 0 and FX.T.CLAIR or FLEUR, Rand(-20, 20), Rand(-20, 20), Rand(0, 30), -120, Rand(1.4, 2.4), Rand(5, 8))
    end
end

--- le sol eclate a l'arrivee, le lotus s'ouvre : gerbe de petales et lumiere rosee
local function Eclot(e, n)
    local em = Emetteur(e, "emA", e.arr)
    for i = 1, n do
        local a = i * 2.39996
        local r = Rand(40, 200)
        P:SetUnpacked(e.arr.x + math.cos(a) * r, e.arr.y + math.sin(a) * r, e.arr.z + Rand(20, 90))
        FX.Petale(em, P, i % 2 == 0 and ROSE or FX.T.CLAIR, math.cos(a) * Rand(60, 140), math.sin(a) * Rand(60, 140), Rand(80, 180), -160, Rand(1.6, 2.6), Rand(6, 10))
        if i % 3 == 0 then FX.Eclat(em, P, ROSE, Rand(20, 34), Rand(0.5, 1)) end
        if i % 4 == 0 then FX.Volute(em, P, TERRE, Rand(60, 100), Rand(1.2, 2), 100) end
    end
end

--- le lotus fane : ses petales tombent
local function Fane(e, n)
    local em = Emetteur(e, "emA", e.arr)
    for i = 1, n do
        local a = Rand(0, 6.2832)
        local r = Rand(80, 210)
        P:SetUnpacked(e.arr.x + math.cos(a) * r, e.arr.y + math.sin(a) * r, e.arr.z + Rand(30, 120))
        FX.Petale(em, P, i % 3 == 0 and SECHE or FLEUR, Rand(-25, 25), Rand(-25, 25), Rand(-10, 20), -140, Rand(1.4, 2.4), Rand(6, 9))
    end
end

--- coupe : le bourgeon seche, poussiere et petales fanes
local function Coupe(e, n)
    local em = Emetteur(e, "em", e.o)
    for i = 1, n do
        P:SetUnpacked(e.o.x + Rand(-90, 90), e.o.y + Rand(-90, 90), e.o.z + Rand(20, 200))
        if i % 2 == 0 then FX.Volute(em, P, SECHE, Rand(50, 90), Rand(1.2, 2), 80)
        else FX.Petale(em, P, SECHE, Rand(-30, 30), Rand(-30, 30), Rand(-10, 20), -160, Rand(1, 1.8), Rand(5, 8)) end
    end
end

--- le pied de la crete a l'avancement u : la ligne droite du bourgeon a l'arrivee, posee sur le sol releve a la
--- fermeture (B.NB_PIED + 1 points) ; ni trace ni allocation au rendu
local function PiedVague(e, u)
    local k = u * B.NB_PIED
    local i = math.floor(k)
    if i >= B.NB_PIED then i = B.NB_PIED - 1 end
    local f, o, b, z = k - i, e.o, e.arr, e.pied
    e.vp:SetUnpacked(o.x + (b.x - o.x) * u, o.y + (b.y - o.y) * u, z[i] + (z[i + 1] - z[i]) * f)
    return e.vp
end
B.PiedVague = PiedVague

--- garde (cree, un par image) ou retire le modele `nom`
local function Garder(e, nom, voulu)
    local m = e.m[nom]
    if voulu then
        if not IsValid(m) then e.m[nom] = Creer(nom) end
    elseif m then
        if IsValid(m) then m:Remove() end
        e.m[nom] = nil
    end
end

function B.Penser(ent)
    local e = Etat(ent)
    if not e then return end
    local now = CurTime()
    local a, c = ent:GetArrive(), ent:GetCoupe()
    e.petit = LOD.Petit()
    local oeil = EyePos()
    if a > 0 and not e.arr then Arrivee(ent, e, now, a) end
    e.niv = LOD.Niveau(oeil, e.o, 300)
    if e.arr then e.niv = max(e.niv, LOD.Niveau(oeil, e.arr, 300)) end
    local fin = ent:FinVie()
    local f, dp = ent:Fermeture(), ent:Depart()
    -- (trop loin pour etre vu : aucun modele)
    local voit = e.niv > 0
    Garder(e, "bourgeon", voit and ((c > 0 and now < c + ent.FANE_BOURGEON) or (c <= 0 and (a <= 0 or now < dp))))
    Garder(e, "vague", voit and a > 0 and now < a + B.RETOMBE)
    Garder(e, "lotus", voit and a > 0 and now < fin)
    local proche = e.niv >= 2
    local plein = e.niv == 3 and not e.petit
    if Passe(e, "fente", now, e.debut) and proche then Fente(e, plein and 8 or 3) end
    if c > 0 then
        if not e.fait.coupe then
            e.fait.coupe = true
            if e.sol then SOL.Fermer(e.sol) end
            if now < c + 0.6 and proche then Coupe(e, plein and 10 or 4) end
        end
    else
        if Passe(e, "ferme", now, f) and proche then Ferme(e, plein and 6 or 2) end
        if a > 0 then
            if Passe(e, "plonge", now, f + 0.1) and proche then Plonge(e, plein and 10 or 4) end
            if now >= dp and now < a and proche then Sillage(e, PiedVague(e, ent:AvanceVague(now)), plein and 3 or 1) end
            -- le sol de l'arrivee, ouvert a son heure (un chantier a venir jouerait son ecran d'annonce trop tot)
            if not e.fait.solA and now >= a - 0.15 then
                e.fait.solA = true
                if now < a + ent.ECLOT then
                    e.solA = SOL.Ouvrir{ pos = e.arr, rayon = B.SOL_ARRIVEE, forme = "petite", debut = a - 0.15, secousse = 1.4,
                        teinte = VIOLET, eclosion = "suiko_eclosion", temps = { annonce = 0.15, montee = ent.ECLOT, tenue = ent.TIENT, retombee = ent.FANE } }
                end
            end
            if Passe(e, "eclot", now, a) and proche then Eclot(e, plein and 24 or 8) end
            if Passe(e, "fane", now, a + ent.ECLOT + ent.TIENT) and proche then Fane(e, plein and 14 or 5) end
            if e.fleurs and not e.fait.fleurs and now >= a then
                e.fait.fleurs = true
                FLEURS.Fleurir(e.fleurs, a + 0.1)
            end
        end
    end
    -- (les emetteurs du depart se rendent quand le bourgeon a fini ; ceux de l'arrivee avec le lotus)
    if e.em and now > (c > 0 and c + ent.FANE_BOURGEON or dp) + 0.1 then e.em:Finish() e.em = nil end
    if e.emV and a > 0 and now > a then e.emV:Finish() e.emV = nil end
    if e.emA and now > fin - 0.1 then e.emA:Finish() e.emA = nil end
end

local ANG = Angle()
local function Anime(m, seq, cycle, skin, pos, yaw, petit)
    if m.ArkSeq ~= seq then
        m.ArkSeq = seq
        m:ResetSequence(m:LookupSequence(seq))
        m:SetPlaybackRate(0)
    end
    if m.ArkSkin ~= skin then
        m.ArkSkin = skin
        m:SetSkin(skin)
    end
    m:SetCycle(cycle)
    ANG.p, ANG.y, ANG.r = 0, yaw, 0
    m:SetPos(pos)
    m:SetAngles(ANG)
    m:InvalidateBoneCache()
    m:SetupBones()
    m:SetLOD(petit and 1 or -1)
    m:DrawModel()
end

function B.Dessiner(ent)
    local e = ent.ArkB
    if not e or e.niv == 0 then return end
    B.Pose(ent, e, CurTime())
    local m = e.m
    if e.bSeq and IsValid(m.bourgeon) then Anime(m.bourgeon, e.bSeq, e.bCyc, e.bSkin, e.o, e.yaw, e.petit) end
    if not e.arr then return end
    if e.vSeq and IsValid(m.vague) then Anime(m.vague, e.vSeq, e.vCyc, 0, PiedVague(e, e.vU), e.yaw, e.petit) end
    if e.lSeq and IsValid(m.lotus) then Anime(m.lotus, e.lSeq, e.lCyc, 0, e.arr, e.yaw, e.petit) end
end

function B.Finir(ent)
    local e = ent.ArkB
    if not e then return end
    for _, nom in ipairs(NOMS) do
        if IsValid(e.m[nom]) then e.m[nom]:Remove() end
    end
    for _, cle in ipairs({ "em", "emV", "emA" }) do
        if e[cle] then e[cle]:Finish() e[cle] = nil end
    end
    if e.sol then SOL.Fermer(e.sol) end
    if e.solA then SOL.Fermer(e.solA) end
    -- (retire avant l'onde : rien n'a fleuri, rien ne reste)
    if e.fleurs and not e.fait.fleurs then FLEURS.Finir(e.fleurs, CurTime()) end
    -- l'allie voyait encore par la vague : la camera lui revient
    if e.cineFin and CurTime() < e.cineFin - 0.8 and ARK_CINE and ARK_CINE.Stop then ARK_CINE.Stop() end
    ent.ArkB = nil
end

-- ── Prechauffe (cl_fx, une etape par image) : chaque modele cree puis dessine une fois sous un plan de coupe (donc
-- invisible), puis retire ; puis la forme du sol et le plan des fleurs. Le premier lancer ne gele pas. ────────────────
if FX and FX.Prechauffer then
    local HAUT = Vector(0, 0, 1)
    local n, essai, nes = 1, nil, 0
    FX.Prechauffer(function()
        if n > #NOMS then return true end
        if not IsValid(essai) then
            nes = nes + 1
            essai = Creer(NOMS[n])
            -- (modele absent, ou deux creations dans la meme image : trois essais, puis on passe)
            if not IsValid(essai) and nes >= 3 then n, nes = n + 1, 0 end
            return false
        end
        local av = render.EnableClipping(true)
        render.PushCustomClipPlane(HAUT, 1e7)
        essai:SetPos(EyePos())
        essai:DrawModel()
        render.PopCustomClipPlane()
        render.EnableClipping(av)
        essai:Remove()
        essai, n, nes = nil, n + 1, 0
        return false
    end)
    FX.Prechauffer(function() return SOL.Preparer("petite") end)
    if FLEURS then FX.Prechauffer(function() FLEURS.Plan(B.FLEURS_RAYON, B.FLEURS_TROU) return true end) end
end

