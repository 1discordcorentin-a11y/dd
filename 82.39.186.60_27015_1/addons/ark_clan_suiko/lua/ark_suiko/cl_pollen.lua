-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/ark_suiko/cl_pollen.lua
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

-- SUIKO, rang C : Pollen du Sommeil (client), v2 du 10/12/2026 (Clan_Suiko\PLAN_POLLEN_V2.md).
--
--   les FLEURS (ent_ark_suiko_pollen_fleur) : le vrai modele (Clan_Suiko/modele/pollen.py), joue a la main sur les heures
--     de l'entite. Le sol se fend sous chacune (cl_sol, forme « petite », or ; les cinq a 0,06 s d'ecart) et se referme
--     une fois la tige sortie (« monte », 0,8 s), la corolle s'ouvre vers le centre (« ouvre », 0,4 s), respire
--     (« tenue »), se referme (« ferme ») et rentre (« rentre ») ; abattue, elle fane, peau sechee (« fane », 1,2 s).
--     Du pollen dore coule de la corolle vers le centre (detail plein seulement) ;
--   le NUAGE (ent_ark_suiko_pollen) : nappes lavande, grains d'or et petales tant que la zone est allumee, des petales
--     couches sur son bord ; le tapis de fleurs (cl_fleurs) fleurit a l'ouverture et reste P.TAPIS_RESTE s ;
--   le SOUFFLE (POLLEN_SOUFFLE) : un filet de pollen de la main du lanceur vers le nuage ;
--   la VICTIME (POLLEN_JAUGE, a elle seule) : ses paupieres se ferment avec la jauge ; endormie, l'ecran se ferme, puis
--     se rouvre sur un monde sans couleurs. Rien pendant un QTE ;
--   les DORMEURS (POLLEN_SOMMEIL, aux voisins) : une spirale de pollen et de lueurs violettes autour de la tete (cl_fx).
-- COUT : deux niveaux de detail du modele (le leger pour /fps ULTRA et ark_suiko_fx 0) ; un modele cree par image au
-- plus, retire des qu'il a fini, aucun au-dela de LOD.MOYEN (de loin, seuls arbres et haies) ; particules seulement de
-- pres, aucune avec ark_suiko_fx 0 ; pas de sol sous les fleurs pour /fps ULTRA.

ARK_SUIKO = ARK_SUIKO or {}
local S = ARK_SUIKO
local P = S.POLLEN or {}
S.POLLEN = P

P.TENUE = 2.0 -- duree de la boucle « tenue » du modele (pollen.py)

local function Cyc(x)
    if x < 0 then return 0 end
    if x > 0.999 then return 0.999 end
    return x
end

--- Ce que joue la fleur `ent` a l'heure `now` ; ecrit dans e : e.seq (false : rien a dessiner), e.cyc, e.skin.
--- Lua pur sur les heures de l'entite : se joue aussi hors jeu. (false et non nil : la cle reste dans la table, le
--- dessin qui la remplit n'alloue rien)
function P.Pose(ent, e, now)
    e.seq = false
    local a, f, c = ent:GetActif(), ent:GetFin(), ent:GetChute()
    local sort = a - ent.MONTE
    if now < sort then return e end
    if c > 0 and now >= c then
        local k = (now - c) / ent.FANE
        if k < 1 then e.seq, e.cyc, e.skin = "fane", Cyc(k), 1 end
        return e
    end
    e.skin = 0
    if f <= a then
        -- refermee avant de s'ouvrir : le bouton rentre (et rien, si elle n'etait pas encore sortie)
        if f <= sort then return e end
        if now < f then
            e.seq, e.cyc = "monte", Cyc((now - sort) / ent.MONTE)
        elseif now < f + ent.RENTRE then
            e.seq, e.cyc = "rentre", Cyc((now - f) / ent.RENTRE)
        end
        return e
    end
    if now < a then
        e.seq, e.cyc = "monte", Cyc((now - sort) / ent.MONTE)
    elseif now < f then
        if now < a + ent.OUVRE then
            e.seq, e.cyc = "ouvre", Cyc((now - a) / ent.OUVRE)
        else
            e.seq, e.cyc = "tenue", ((now - a - ent.OUVRE) / P.TENUE) % 1
        end
    elseif now < f + ent.FERME then
        e.seq, e.cyc = "ferme", Cyc((now - f) / ent.FERME)
    elseif now < f + ent.FERME + ent.RENTRE then
        e.seq, e.cyc = "rentre", Cyc((now - f - ent.FERME) / ent.RENTRE)
    end
    return e
end

-- ── La jauge de la victime (Lua pur) ───────────────────────────────────────────────────────────────────────────────
-- Le serveur l'envoie a chaque passage (S.TICK_POLLEN = 0,5 s) tant que la victime est dans le nuage : entre deux, elle
-- monte au meme pas ; quand les passages cessent, elle se vide deux fois plus vite (sv_pollen, S.POLLEN_VIDAGE).
P.TICK, P.VIDAGE = 0.5, 2
P.REVEIL = 0.6            -- les paupieres se rouvrent en 0,6 s
P.PAUPIERE_MAX = 0.42     -- jauge pleine : chaque paupiere couvre 42 % de l'ecran
local jauge = { g = 0, T = 3, t = -100, t0 = -100, fin = -100 }
P.jauge = jauge

--- un message POLLEN_JAUGE : jauge (0 a 1), temps de remplissage (s), sommeil (s, 0 = eveille)
function P.Jauge(g, T, dort)
    local now = CurTime()
    jauge.g, jauge.T, jauge.t = g, math.max(0.5, T), now
    if dort > 0 then
        jauge.t0, jauge.fin = now, now + dort
        if ARK_FX and ARK_FX.JouerLocal then ARK_FX.JouerLocal("suiko_sommeil", 1) end
    elseif now < jauge.fin then
        jauge.fin = now -- reveille (le poing d'un equipier)
    end
end

--- la jauge vue a `now`
function P.JaugeVue(now)
    if jauge.g <= 0 then return 0 end
    local dt = now - jauge.t
    local g = jauge.g + math.min(dt, P.TICK) / jauge.T - math.max(0, dt - P.TICK * 1.2) * P.VIDAGE / jauge.T
    if g < 0 then return 0 elseif g > 1 then return 1 end
    return g
end

--- la fermeture des yeux a `now` : 0 ouverts, 1 fermes
function P.Fermeture(now)
    if now < jauge.fin then return 1 end
    local g = P.JaugeVue(now)
    local f = P.PAUPIERE_MAX * g ^ 1.6
    local apres = now - jauge.fin
    if apres < P.REVEIL then f = math.max(f, 1 - apres / P.REVEIL) end
    return f
end

if not CLIENT then return end

local FX, SOL, LOD, FLEURS = S.FX, S.SOL, S.LOD, S.FLEURS
local Rand, max, cos, sin = math.Rand, math.max, math.cos, math.sin
local DOSSIER, NOM = "models/slayn/arkaia/arkaia_suiko_pollen/arkaia_suiko_", "fleur"
-- le sol fendu au pied de chaque fleur, l'ecart entre les cinq, et combien de temps il tient apres la sortie de la tige :
-- rien, il retombe aussitot (la fleur tient sur ses racines ; cinq sols par nuage ne restent pas ouverts toute la duree,
-- et un sol qui tient cuit ses dalles en maillages au debut de sa tenue : une cuisson perdue s'il tient si peu)
P.SOL_RAYON, P.SOL_ECART, P.SOL_TIENT = 120, 0.06, 0
-- le tapis de fleurs sous le nuage : vitesse de son front, ce qu'il reste apres la fin, sa part du rayon (dans le cercle
-- des fleurs : deux anneaux de maillages au lieu de quatre) ; aucun tapis pour /fps ULTRA
P.TAPIS_FRONT, P.TAPIS_RESTE, P.TAPIS_PART = 700, 8, 0.6
local OR, TERRE, SECHE, ROSE = { 255, 206, 110 }, { 96, 74, 56 }, { 128, 102, 72 }, { 255, 200, 236 }
local BORNE_A, BORNE_B = Vector(-160, -160, -230), Vector(180, 160, 240)

if ARK_FX and ARK_FX.Presets then
    -- le reveil : le monde revient sans couleurs, puis elles reviennent
    ARK_FX.Presets["suiko_sommeil"] = { fadeIn = 0.3, hold = 1.2, fadeOut = 1.0, courbe = ARK_FX.DOUX,
        couleur = { brightness = -0.05, contrast = 0.92, colour = 0.35, addb = 0.04 } }
end

local jeton = -1
local function Creer(ech)
    if jeton == FrameNumber() then return nil end
    jeton = FrameNumber()
    local m = ClientsideModel(DOSSIER .. NOM .. ".mdl", RENDERGROUP_OPAQUE)
    if not IsValid(m) then return nil end
    m:SetNoDraw(true)
    m:DrawShadow(false)
    -- tout ce que le dessin reglera, regle une fois ici : le premier dessin n'ajoute rien a la table du modele
    m:ResetSequence(m:LookupSequence("monte"))
    m:SetPlaybackRate(0)
    m:SetCycle(0)
    m:SetSkin(0)
    m:SetLOD(-1)
    if ech ~= 1 then m:SetModelScale(ech, 0) end
    m.ArkSeq, m.ArkSkin = "monte", 0
    return m
end

local function Etat(ent)
    local e = ent.ArkP
    if e then return e end
    if ent:GetActif() <= 0 then return nil end -- les heures ne sont pas encore arrivees
    local ang = ent:GetAngles()
    local y = math.rad(ang.y)
    local ech = ent:GetEchelle()
    if ech <= 0 then ech = 1 end
    e = { o = ent:GetPos(), yaw = ang.y, dx = cos(y), dy = sin(y), ech = ech, idx = ent:GetIndice(), fait = {}, niv = 0,
        petit = false, coeur = Vector(), seq = false, cyc = 0, skin = 0 }
    -- la corolle : penchee vers le centre, au bout de la tige
    e.coeur:SetUnpacked(e.o.x + e.dx * 40 * ech, e.o.y + e.dy * 40 * ech, e.o.z + 100 * ech)
    ent.ArkP = e
    ent:SetRenderBounds(BORNE_A, BORNE_B)
    return e
end
P.Etat = Etat

--- vrai une seule fois, si l'heure vient de passer (un retardataire ne rejoue pas les temps forts)
local function Passe(e, nom, now, heure)
    if e.fait[nom] or now < heure then return false end
    e.fait[nom] = true
    return now < heure + 0.6
end

-- ── Particules (dix fois par seconde) ──────────────────────────────────────────────────────────────────────────────
local PT, VEL = Vector(), Vector()
local function Em(e)
    if not e.em then e.em = ParticleEmitter(e.o, false) end
    return e.em
end

--- le sol se fend au pied : terre et eclats d'or
local function Fente(e, n)
    local em = Em(e)
    if not em then return end
    for i = 1, n do
        local a, r = Rand(0, 6.2832), Rand(20, P.SOL_RAYON * e.ech)
        PT:SetUnpacked(e.o.x + cos(a) * r, e.o.y + sin(a) * r, e.o.z + Rand(2, 14))
        if i % 3 == 0 then FX.Eclat(em, PT, OR, Rand(8, 14), Rand(0.5, 0.9)) else FX.Volute(em, PT, TERRE, Rand(34, 56), Rand(0.9, 1.4), 100) end
    end
end

--- la corolle s'ouvre : une bouffee d'or et des petales
local function Eclot(e, n)
    local em = Em(e)
    if not em then return end
    local c = e.coeur
    for i = 1, n do
        PT:SetUnpacked(c.x + Rand(-20, 20), c.y + Rand(-20, 20), c.z + Rand(-10, 20))
        if i % 3 == 0 then
            FX.Petale(em, PT, (i % 2 == 0) and ROSE or FX.T.CLAIR, Rand(-60, 60), Rand(-60, 60), Rand(30, 90), -90, Rand(1.2, 2), Rand(4, 7))
        else
            FX.Eclat(em, PT, FX.T.OR, Rand(10, 18), Rand(0.5, 1))
        end
    end
end

--- le pollen coule de la corolle vers le centre du nuage
local function Pollen(e, n)
    local em = Em(e)
    if not em then return end
    local c = e.coeur
    for _ = 1, n do
        PT:SetUnpacked(c.x + Rand(-14, 14), c.y + Rand(-14, 14), c.z + Rand(-6, 10))
        local p = em:Add(FX.MAT_GLOW, PT)
        if p then
            local v = Rand(40, 80)
            VEL:SetUnpacked(e.dx * v + Rand(-15, 15), e.dy * v + Rand(-15, 15), Rand(-18, 4))
            p:SetVelocity(VEL)
            p:SetAirResistance(20)
            p:SetDieTime(Rand(1.8, 2.8))
            p:SetStartAlpha(230)
            p:SetEndAlpha(0)
            p:SetStartSize(Rand(2.2, 3.6))
            p:SetEndSize(0.8)
            p:SetColor(OR[1], OR[2], OR[3])
        end
    end
end

--- elle se referme : quelques lueurs au coeur
local function Ferme(e, n)
    local em = Em(e)
    if not em then return end
    local c = e.coeur
    for _ = 1, n do
        PT:SetUnpacked(c.x + Rand(-16, 16), c.y + Rand(-16, 16), c.z + Rand(-8, 12))
        FX.Eclat(em, PT, FX.T.CLAIR, Rand(10, 16), Rand(0.4, 0.7))
    end
end

--- abattue : petales seches qui tombent, poussiere
local function Fane(e, n)
    local em = Em(e)
    if not em then return end
    local c = e.coeur
    for i = 1, n do
        PT:SetUnpacked(c.x + Rand(-50, 50), c.y + Rand(-50, 50), c.z + Rand(-40, 30))
        if i % 2 == 0 then
            FX.Volute(em, PT, SECHE, Rand(40, 70), Rand(1, 1.6), 80)
        else
            FX.Petale(em, PT, SECHE, Rand(-30, 30), Rand(-30, 30), Rand(-10, 20), -160, Rand(1, 1.8), Rand(5, 8))
        end
    end
end

--- garde (cree, un par image) ou retire le modele
local function Garder(e, voulu)
    if voulu then
        if not IsValid(e.m) then e.m = Creer(e.ech) end
    elseif e.m then
        if IsValid(e.m) then e.m:Remove() end
        e.m = nil
    end
end

function P.Penser(ent)
    local e = Etat(ent)
    if not e then return end
    local now = CurTime()
    local a, f, c = ent:GetActif(), ent:GetFin(), ent:GetChute()
    local vie = ent:FinVie()
    e.petit = LOD.Petit()
    e.niv = LOD.Niveau(EyePos(), e.o, 200)
    -- le sol, ouvert a son heure (un chantier a venir jouerait son ecran d'annonce trop tot) ; un retardataire le
    -- reprend ou il en est
    local t0 = ent:GetDebut() + (e.idx - 1) * P.SOL_ECART
    if not e.fait.sol and now >= t0 then
        e.fait.sol = true
        if now < vie and not e.petit then
            e.sol = SOL.Ouvrir{ pos = e.o, rayon = P.SOL_RAYON * e.ech, forme = "petite", debut = t0, secousse = 0.35, teinte = OR,
                temps = { annonce = max(0.1, a - ent.MONTE - t0), montee = ent.MONTE, tenue = P.SOL_TIENT, retombee = ent.FERME + ent.RENTRE } }
        end
    end
    -- (il retombe des que la tige est sortie : rien a regler ensuite ; une fleur retiree le referme, P.FinirFleur)
    P.Pose(ent, e, now)
    -- le modele est cree des l'annonce (0,6 s : un par passage, les cinq sont prets quand les tiges sortent), cache
    -- jusqu'a sa montee ; au-dela de LOD.MOYEN : aucun modele
    Garder(e, e.niv >= 2 and now < vie)
    -- ark_suiko_fx 0 : aucune particule de fleur (le modele et le nuage suffisent)
    local proche = e.niv >= 2 and (not S.CV_FX or S.CV_FX:GetBool())
    local plein = proche and e.niv == 3 and not e.petit
    if Passe(e, "fente", now, t0) and proche then Fente(e, plein and 8 or 3) end
    if c > 0 then
        if Passe(e, "fane", now, c) and proche then Fane(e, plein and 12 or 4) end
    elseif f > a then
        if Passe(e, "eclot", now, a) and proche then Eclot(e, plein and 14 or 5) end
        if plein and now >= a + ent.OUVRE and now < f then
            Pollen(e, math.random() < 0.6 and 1 or 0)
        end
        if Passe(e, "ferme", now, f) and proche then Ferme(e, plein and 5 or 2) end
    end
    -- (l'emetteur se rend quand la fleur est rentree)
    if e.em and now > vie - 0.05 then e.em:Finish() e.em = nil end
end

local ANG = Angle()
function P.Dessiner(ent)
    local e = ent.ArkP
    if not e or e.niv < 2 or not IsValid(e.m) then return end
    P.Pose(ent, e, CurTime())
    if not e.seq then return end
    local m = e.m
    if m.ArkSeq ~= e.seq then
        m.ArkSeq = e.seq
        m:ResetSequence(m:LookupSequence(e.seq))
        m:SetPlaybackRate(0)
    end
    if m.ArkSkin ~= e.skin then
        m.ArkSkin = e.skin
        m:SetSkin(e.skin)
    end
    m:SetCycle(e.cyc)
    ANG.p, ANG.y, ANG.r = 0, e.yaw, 0
    m:SetPos(e.o)
    m:SetAngles(ANG)
    m:InvalidateBoneCache()
    m:SetupBones()
    m:SetLOD(e.petit and 1 or -1)
    m:DrawModel()
end

function P.FinirFleur(ent)
    local e = ent.ArkP
    if not e then return end
    if IsValid(e.m) then e.m:Remove() end
    if e.em then e.em:Finish() e.em = nil end
    -- (retiree avant l'heure : son sol se referme)
    if e.sol then SOL.Fermer(e.sol) end
    ent.ArkP = nil
end

-- ── Le nuage ───────────────────────────────────────────────────────────────────────────────────────────────────────
local MONTEE, DISSIPATION = 0.4, 0.5
local NB_ANNEAU = 28
local LOIN2 = 3000 * 3000

local function Plein() return not S.CV_FX or S.CV_FX:GetBool() end

-- decalages fixes des petales de l'anneau (rayon, angle, taille, teinte) : tires une fois, au chargement
local ANNEAU = {}
for i = 1, NB_ANNEAU do
    ANNEAU[i] = { r = 0.93 + (i * 37 % 11) / 11 * 0.08, a = (i - 1) / NB_ANNEAU * 2 * math.pi + ((i * 53 % 7) / 7 - 0.5) * 0.12,
        t = 7 + (i * 29 % 5), clair = (i % 3 == 0), rot = i * 47 % 360 }
end

--- l'enveloppe du nuage (0 a 1) : il monte avec l'ouverture des corolles, se dissipe apres la fermeture
local function Enveloppe(ent, now)
    local a, f = ent:GetActif(), ent:GetFin()
    if a <= 0 then return 0 end
    return math.Clamp((now - a) / MONTEE, 0, 1) * math.Clamp(1 - (now - f) / DISSIPATION, 0, 1)
end
P.Enveloppe = Enveloppe

local POS, GRAV = Vector(), Vector()

-- la nappe apparait puis s'efface : alpha en cloche sur sa vie (deux fonctions partagees, aucune fermeture par nappe).
-- Le moteur interpole l'alpha de Start a End sur la vie : les deux recoivent la meme valeur, sinon l'alpha affiche
-- est Start x (1 - vie) et la nappe ne depasse pas 25/255 (nuage invisible au banc du 09/12).
local function Cloche(q, pic)
    local a = pic * math.sin(math.pi * math.Clamp(q:GetLifeTime() / q:GetDieTime(), 0, 1))
    q:SetStartAlpha(a)
    q:SetEndAlpha(a)
    q:SetNextThink(CurTime() + 0.1)
end
local function VIE_PLEINE(q) Cloche(q, 40) end
local function VIE_SOBRE(q) Cloche(q, 28) end

local function Nappe(em, o, r, vie)
    local a, d = Rand(0, 6.28), math.sqrt(math.random()) * r * 0.8
    POS:SetUnpacked(o.x + cos(a) * d, o.y + sin(a) * d, o.z + Rand(15, 110))
    local p = em:Add(FX.MAT_FUMEE, POS)
    if not p then return end
    VEL:SetUnpacked(-sin(a) * 14 + Rand(-6, 6), cos(a) * 14 + Rand(-6, 6), Rand(2, 9))
    p:SetVelocity(VEL)
    p:SetAirResistance(10)
    p:SetDieTime(2.4)
    p:SetStartAlpha(0)
    p:SetEndAlpha(0)
    local taille = math.Clamp(r * Rand(0.35, 0.55), 60, 170)
    p:SetStartSize(taille * 0.6)
    p:SetEndSize(taille)
    p:SetRoll(Rand(0, 6.28))
    p:SetRollDelta(Rand(-0.25, 0.25))
    p:SetColor(math.random(196, 214), math.random(166, 182), 240)
    p:SetThinkFunction(vie)
    p:SetNextThink(CurTime())
end

local function Grain(em, o, r)
    local a, d = Rand(0, 6.28), math.sqrt(math.random()) * r * 0.9
    POS:SetUnpacked(o.x + cos(a) * d, o.y + sin(a) * d, o.z + Rand(10, 150))
    local p = em:Add(FX.MAT_GLOW, POS)
    if not p then return end
    VEL:SetUnpacked(Rand(-12, 12), Rand(-12, 12), Rand(-4, 8))
    GRAV:SetUnpacked(0, 0, Rand(-6, 4))
    p:SetVelocity(VEL)
    p:SetGravity(GRAV)
    p:SetDieTime(Rand(2.2, 3))
    p:SetStartAlpha(220)
    p:SetEndAlpha(0)
    p:SetStartSize(Rand(2.4, 4))
    p:SetEndSize(0.8)
    p:SetColor(OR[1], OR[2], OR[3])
end

--- le tapis de fleurs : seme des la fente (il se prepare en silence), fleurit a l'ouverture, suit la fin du nuage
local function Tapis(ent, o, r, now)
    local vie = ent:FinVie()
    if not ent.ArkTapis then
        if not FLEURS or now >= vie or LOD.Petit() then return end
        ent.ArkTapis = FLEURS.Semer{ pos = o, rayon = r * P.TAPIS_PART, trou = 0, vitesse = P.TAPIS_FRONT, fin = vie + P.TAPIS_RESTE }
        ent.ArkTapisFin = vie
    end
    local a = ent:GetActif()
    if not ent.ArkTapisOuvert and now >= a then
        ent.ArkTapisOuvert = true
        FLEURS.Fleurir(ent.ArkTapis, a)
    end
    if vie ~= ent.ArkTapisFin then
        ent.ArkTapisFin = vie
        FLEURS.Finir(ent.ArkTapis, vie + P.TAPIS_RESTE)
    end
end

function P.Nuage(ent)
    local now = CurTime()
    if ent:GetActif() <= 0 then return end
    local o = ent.ArkSuikoO
    if not o then o = ent:GetPos() ent.ArkSuikoO = o end
    local r = ent:GetRayon()
    -- (l'anneau, dessine a chaque image, lit ce drapeau : EyePos() cree un vecteur a chaque appel)
    local loin = r <= 0 or EyePos():DistToSqr(o) > LOIN2
    ent.ArkSuikoLoin = loin
    if loin then return end
    if not ent.ArkSuikoBornes then
        ent:SetRenderBounds(Vector(-r, -r, -16), Vector(r, r, 220))
        ent.ArkSuikoBornes = true
    end
    Tapis(ent, o, r, now)
    -- (plus rien d'emis apres la fermeture : les dernieres nappes se dissipent d'elles-memes)
    if now < ent:GetActif() or now >= ent:GetFin() then return end
    local em = ent.ArkSuikoEm
    if not em then
        em = ParticleEmitter(o, false)
        if not em then return end
        ent.ArkSuikoEm = em
        -- l'ouverture : le nuage se forme d'un coup
        if Plein() then for _ = 1, 5 do Nappe(em, o, r, VIE_PLEINE) end end
    end
    if not Plein() then
        Nappe(em, o, r, VIE_SOBRE)
        return
    end
    Nappe(em, o, r, VIE_PLEINE)
    Nappe(em, o, r, VIE_PLEINE)
    for _ = 1, 3 do Grain(em, o, r) end
    if math.random() < 0.5 then
        local a, d = Rand(0, 6.28), math.random() * r * 0.8
        POS:SetUnpacked(o.x + cos(a) * d, o.y + sin(a) * d, o.z + Rand(60, 140))
        FX.Petale(em, POS, FX.T.CLAIR, Rand(-10, 10), Rand(-10, 10), -8, -14, Rand(2.4, 3.2), Rand(2.8, 3.6), 200)
    end
end

function P.Finir(ent)
    if ent.ArkSuikoEm then ent.ArkSuikoEm:Finish() ent.ArkSuikoEm = nil end
    -- (retire avant l'ouverture : rien n'a fleuri, rien ne reste)
    if ent.ArkTapis and not ent.ArkTapisOuvert and FLEURS then FLEURS.Finir(ent.ArkTapis, CurTime()) end
end

-- ── L'anneau : des petales couches sur le bord exact de la zone, qui tournent lentement ───────────────────────────
local HAUT = Vector(0, 0, 1)
local COL_A, COL_B, COL_OR = Color(176, 132, 230, 0), Color(236, 222, 255, 0), Color(255, 226, 160, 0)

function P.Anneau(ent)
    local now = CurTime()
    local k = Enveloppe(ent, now)
    -- (trop loin, ou la pensee du nuage n'est pas encore passee)
    if k <= 0 or ent.ArkSuikoLoin ~= false then return end
    local o = ent.ArkSuikoO
    local r = ent:GetRayon()
    local a0 = now * 0.15
    COL_A.a, COL_B.a, COL_OR.a = 230 * k, 230 * k, 150 * k
    render.SetMaterial(FX.MAT_PETALE)
    for i = 1, NB_ANNEAU do
        local q = ANNEAU[i]
        local a = a0 + q.a
        POS:SetUnpacked(o.x + cos(a) * r * q.r, o.y + sin(a) * r * q.r, o.z + 2)
        render.DrawQuadEasy(POS, HAUT, q.t, q.t, q.clair and COL_B or COL_A, q.rot + now * 12)
    end
    if not Plein() then return end
    render.SetMaterial(FX.MAT_GLOW)
    for i = 1, NB_ANNEAU, 4 do
        local a = a0 + ANNEAU[i].a + 0.11
        POS:SetUnpacked(o.x + cos(a) * r, o.y + sin(a) * r, o.z + 4)
        render.DrawSprite(POS, 14, 14, COL_OR)
    end
end

-- ── Le souffle ─────────────────────────────────────────────────────────────────────────────────────────────────────
function P.Souffle(lanceur, pos)
    local depart = FX.Main(lanceur) or pos
    if not FX.Proche(depart) and not FX.Proche(pos) then return end
    local em = ParticleEmitter(depart, false)
    if not em then return end
    local vers = pos + HAUT * 50 - depart
    local dist = vers:Length()
    vers:Normalize()
    local vitesse = math.Clamp(dist / 0.55, 300, 2200)
    local n = Plein() and 22 or 6
    for i = 1, n do
        local v = vitesse * Rand(0.75, 1.05)
        if i % 3 == 0 then
            FX.Petale(em, depart, FX.T.GLYCINE, vers.x * v, vers.y * v, vers.z * v, -30, dist / v * 1.1, Rand(2.4, 3.2), 210)
        else
            local p = em:Add(FX.MAT_GLOW, depart)
            if p then
                VEL:SetUnpacked(vers.x * v + Rand(-40, 40), vers.y * v + Rand(-40, 40), vers.z * v + Rand(-20, 30))
                p:SetVelocity(VEL)
                p:SetAirResistance(30)
                p:SetDieTime(dist / v * 1.2)
                p:SetStartAlpha(230)
                p:SetEndAlpha(40)
                p:SetStartSize(Rand(3, 5))
                p:SetEndSize(1.4)
                p:SetColor(OR[1], OR[2], OR[3])
            end
        end
    end
    em:Finish()
end

-- ── Les paupieres de la victime ────────────────────────────────────────────────────────────────────────────────────
-- Deux paupieres sombres qui descendent et montent avec la jauge, un bord doux de BANDES bandes ; endormie, elles se
-- rejoignent ; reveillee, elles se rouvrent en P.REVEIL s. Aucun materiau, aucune allocation.
local BANDES = 10
hook.Add("HUDPaint", "ArkSuiko_PollenPaupieres", function()
    local now = CurTime()
    -- (rien recu depuis longtemps et plus de reveil en cours : rien a faire)
    if now - jauge.t > 8 and now >= jauge.fin + P.REVEIL then return end
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    -- endormi, mais le coeur l'a reveille (un coup) : les yeux se rouvrent
    if now < jauge.fin and now > jauge.t0 + 0.3 and ARK_CC and ARK_CC.Has then
        local lp = LocalPlayer()
        if IsValid(lp) and not ARK_CC.Has(lp, "sleep") then jauge.fin = now end
    end
    local f = P.Fermeture(now)
    if f <= 0.005 then return end
    local w, h = ScrW(), ScrH()
    local bord = math.floor(h * 0.5 * f + 0.5)
    surface.SetDrawColor(12, 6, 20, 252)
    surface.DrawRect(0, 0, w, bord)
    surface.DrawRect(0, h - bord, w, bord)
    -- le bord doux, teinte de violet
    local e = math.max(1, math.floor(h * 0.07 * math.min(1, f * 3) / BANDES + 0.5))
    for i = 0, BANDES - 1 do
        surface.SetDrawColor(36, 16, 58, 230 * (1 - i / BANDES) ^ 1.5)
        surface.DrawRect(0, bord + i * e, w, e)
        surface.DrawRect(0, h - bord - (i + 1) * e, w, e)
    end
    -- un voile lavande qui monte avec le sommeil
    surface.SetDrawColor(90, 50, 140, 50 * f)
    surface.DrawRect(0, 0, w, h)
end)

-- ── Prechauffe (cl_fx, une etape par image) : le modele cree puis dessine une fois sous un plan de coupe (donc
-- invisible), puis retire ; les plans du tapis aux cinq rayons du niveau. La forme « petite » du sol est prechauffee
-- par le bourgeon (cl_bourgeon) : la prechauffe est commune au clan. ─────────────────────────────────────────────────
if FX and FX.Prechauffer then
    local essai, nes = nil, 0
    FX.Prechauffer(function()
        if not IsValid(essai) then
            nes = nes + 1
            essai = Creer(1)
            -- (modele absent, ou deux creations dans la meme image : trois essais, puis on passe)
            return not IsValid(essai) and nes >= 3
        end
        local av = render.EnableClipping(true)
        render.PushCustomClipPlane(HAUT, 1e7)
        essai:SetPos(EyePos())
        essai:DrawModel()
        render.PopCustomClipPlane()
        render.EnableClipping(av)
        essai:Remove()
        essai = nil
        return true
    end)
    if FLEURS then
        local niv = 1
        FX.Prechauffer(function()
            local t = S.Entree and S.Entree("sub_suiko_pollen")
            local cfg = t and t.levels and t.levels[niv]
            if cfg and cfg.rayon then FLEURS.Plan(math.Clamp(cfg.rayon, 80, 800) * P.TAPIS_PART, 0) end
            niv = niv + 1
            return niv > 5 or not cfg
        end)
    end
end

