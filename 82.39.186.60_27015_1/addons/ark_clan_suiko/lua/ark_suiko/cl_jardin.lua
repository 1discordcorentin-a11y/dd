-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/ark_suiko/cl_jardin.lua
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

-- SUIKO, rang S : Le Jardin du Renouveau (client).
--
-- Une glycine de 31 m, en vrais modeles (Clan_Suiko/modele/glycine.py) dont la croissance est DANS l'animation : rien
-- n'est mis a l'echelle, rien n'apparait d'un coup. Dessine par l'entite (ent_ark_suiko_jardin) :
--   tronc, branches  sequence « pousse » : cinq troncs crevent le sol, se tressent, les branches en sortent. Jouee a
--                    l'envers pour la retombee ;
--   couronne         sequence « deroule » (les grappes tombent de leurs branches), puis « tenue » (elles se balancent).
--                    Huit groupes, vague1 a vague8 = la vie de l'arbre : une vague perdue se detache et tombe au sol ;
--   pluie0, pluie1   deux tranches de petales (texture animee : ils tournent sur eux-memes) qui descendent en boucle ;
--   onde             l'anneau de petales que l'eclosion chasse au ras du sol ;
--   tempete          la spirale de petales qui prend la place de la couronne, puis eclate.
-- Le sol casse vient de cl_sol.lua (forme « jardin »), les fleurs de cl_fleurs.lua ; elles restent apres l'arbre.
-- Les modeles immobiles (pluie, onde, tempete) existent en un seul exemplaire pour tous les jardins.
--
-- COUT : les modeles ont leurs propres niveaux de detail (le moteur choisit selon la taille a l'ecran). En plus : moins de
-- 40 m du bord tout ; moins de 90 m une seule tranche de pluie ; au-dela ni pluie ni particules. Hors champ, l'entite n'est
-- pas dessinee. /fps ULTRA ou ark_suiko_fx 0 : modeles alleges, une tranche de pluie, peu de particules.

ARK_SUIKO = ARK_SUIKO or {}
local S = ARK_SUIKO
local J = S.JARDIN_FX or {}
S.JARDIN_FX = J

local FX, SOL, LOD, FLEURS = S.FX, S.SOL, S.LOD, S.FLEURS
local min, max, floor, sin, cos, sqrt = math.min, math.max, math.floor, math.sin, math.cos, math.sqrt
local Rand, Clamp = math.Rand, math.Clamp
local Doux = SOL.Doux

local DOSSIER = "models/slayn/arkaia/arkaia_suiko_jardin/arkaia_suiko_"
local PROPRES = { "tronc", "branches", "couronne" }            -- un exemplaire par jardin (leur pose lui est propre)
local COMMUNS = { "pluie0", "pluie1", "onde", "tempete", "chute" } -- un exemplaire pour tous
local FICHIER = { chute = "couronne" }
local BORNE_A, BORNE_B = Vector(-1750, -1750, -120), Vector(1750, 1750, 1420)
local MAT_BOIS = Material("slayn/arkaia/arkaia_suiko_jardin/glycine_bois")
local MAT_GLOW = Material("sprites/light_glow02_add")
local MAT_FIL = Material("trails/laser")
local MAT_FUMEE, MAT_MOTTE = Material("particle/particle_smokegrenade"), Material("effects/fleck_cement1")

J.RAYON_SOL, J.RAYON_FLEURS, J.TROU = 1000, 1520, 210
J.OUVRE = 2.5 / 3.5       -- part de la pousse ou les grappes commencent a se derouler
J.FRONT = 1450            -- vitesse de l'onde de fleurs (u/s)
J.FLEURS_RESTENT = 20     -- le sol reste fleuri (s) apres la retombee
J.CHUTE = 2.4             -- une vague de grappes met ce temps a tomber
J.TRANCHE = 760           -- hauteur d'une tranche de pluie
local BOUCLE_TENUE = 6    -- duree de la sequence « tenue »

if ARK_FX and ARK_FX.Presets then
    -- l'arbre eclate en petales : plus court et plus clair que l'eclosion
    ARK_FX.Presets["suiko_tempete"] = { fadeIn = 0.04, hold = 0.10, fadeOut = 0.8, courbe = ARK_FX.COUP,
        couleur = { brightness = 0.06, contrast = 1.06, colour = 1.2, addr = 0.02, addb = 0.035 }, halo = 0.5,
        secousse = { amplitude = 1.2, frequence = 10 }, recul = 2 }
end

-- ── Modeles : un au plus cree par image ────────────────────────────────────────────────────────────────────────────
local function Vagues(m, etat) for g = 0, 7 do m:SetBodygroup(g, etat) end end -- 0 : toutes la, 1 : aucune
local jeton = -1
local function Creer(nom)
    if jeton == FrameNumber() then return nil end
    jeton = FrameNumber()
    local m = ClientsideModel(DOSSIER .. (FICHIER[nom] or nom) .. ".mdl", RENDERGROUP_OPAQUE)
    if not IsValid(m) then return nil end
    m:SetNoDraw(true)
    m:DrawShadow(false)
    m:SetPlaybackRate(0)
    if nom == "chute" then Vagues(m, 1) end
    return m
end

-- le numero d'un groupe par son nom (l'ordre du fichier n'est pas promis)
local groupes
local function Groupe(m, vague)
    if not groupes then
        groupes = {}
        for k = 1, 8 do
            local g = m:FindBodygroupByName("vague" .. k)
            groupes[k] = g >= 0 and g or k - 1
        end
    end
    return groupes[vague]
end

local communs = {}
local function Commun(nom)
    local m = communs[nom]
    if IsValid(m) then return m end
    m = Creer(nom)
    communs[nom] = m
    return m
end

-- ── Les temps d'un jardin ──────────────────────────────────────────────────────────────────────────────────────────
--- tout ce que le dessin doit savoir a l'heure `now`, range dans e (aucune table neuve) :
---   pousse     0 a 1 : ou en est l'animation du tronc et des branches
---   grappes    nil : pas de couronne ; 0 a 1 : deroulement ; 2 : tenue
---   tempete    nil, ou 0 a 1 ;   fini : l'arbre est rentre
function J.Temps(e, now)
    local montee, eclo, fin = e.montee, e.eclo, e.fin
    local pousse, ouvre = eclo - montee, e.ouvre
    e.tempete, e.grappes = nil, nil
    if now < fin then
        e.pousse = Clamp((now - montee) / pousse, 0, 1)
        if now >= eclo then e.grappes = 2 elseif now >= ouvre then e.grappes = (now - ouvre) / (eclo - ouvre) end
        return
    end
    -- ou en etait l'arbre quand il s'est arrete
    local arret = Clamp((fin - montee) / pousse, 0, 1)
    local debutRetombee = fin
    if e.avecTempete and arret >= 1 then
        debutRetombee = fin + e.dTempete
        if now < debutRetombee then
            e.pousse, e.grappes, e.tempete = 1, 2, (now - fin) / e.dTempete
            return
        end
    elseif fin > ouvre and now < fin + 0.5 then
        -- coupe pendant l'eclosion ou sans tempete : les grappes tombent toutes
        e.grappes = fin >= eclo and 2 or (fin - ouvre) / (eclo - ouvre)
    end
    local k = Clamp((now - debutRetombee) / e.dRetombee, 0, 1)
    e.pousse = arret * (1 - Doux(k) * 0.35 - 0.65 * k * k)
end

--- vagues de grappes encore accrochees
function J.VaguesVues(e, now, vagues)
    if e.tempete then
        -- la couronne se defait d'elle-meme pendant la premiere moitie de la tempete
        return min(vagues, 8 - floor(e.tempete * 2 * 9))
    elseif now >= e.fin then
        return min(vagues, 8 - floor((now - e.fin) / 0.5 * 9))
    end
    return vagues
end

-- ── Etat par jardin (dans la table de l'entite) ─────────────────────────────────────────────────────────────────────
local function Lire(ent, e)
    e.montee, e.eclo, e.fin, e.avecTempete = ent:GetMontee(), ent:GetEclosion(), ent:GetFin(), ent:GetTempete()
    e.ouvre = e.montee + (e.eclo - e.montee) * J.OUVRE
end

local function Etat(ent)
    local e = ent.ArkJ
    if e then return e end
    if ent:GetDebut() == 0 then return nil end -- les heures ne sont pas encore arrivees
    local r = math.rad(ent:GetLacet())
    e = { o = ent:GetPos(), ang = Angle(0, ent:GetLacet(), 0), c = cos(r), s = sin(r), debut = ent:GetDebut(), m = {}, chutes = {},
        dTempete = ent.TEMPS_TEMPETE, dRetombee = ent.TEMPS_RETOMBEE, vues = ent:GetVagues(), niv = 0, fait = {}, eclair = 0, lum = Vector() }
    e.lum:Set(e.o)
    e.lum.z = e.lum.z + 260
    Lire(ent, e)
    ent.ArkJ = e
    ent:SetRenderBounds(BORNE_A, BORNE_B)
    local now = CurTime()
    local finArbre = e.fin + (e.avecTempete and e.dTempete or 0)
    if now < finArbre then
        e.sol = SOL.Ouvrir{ pos = e.o, rayon = J.RAYON_SOL, forme = "jardin", debut = e.debut, secousse = 2.2, teinte = { 176, 110, 255 },
            temps = { annonce = e.montee - e.debut, montee = 1.1, tenue = max(0, finArbre - e.montee - 1.1), retombee = e.dRetombee,
                retrait = e.ouvre - e.debut } }
        e.fleurs = FLEURS.Semer{ pos = e.o, rayon = J.RAYON_FLEURS, trou = J.TROU, vitesse = J.FRONT,
            fin = finArbre + e.dRetombee + J.FLEURS_RESTENT }
    end
    return e
end

-- ── Particules ─────────────────────────────────────────────────────────────────────────────────────────────────────
local T = FX.T
local P, V, G = Vector(), Vector(), Vector()

local function Emetteur(e)
    if not e.em then e.em = ParticleEmitter(e.o, false) end
    return e.em
end

--- une attache de la couronne, dans le monde (dans P) ; vague nil : n'importe laquelle encore accrochee
local function Attache(e, vague)
    local A = S.JARDIN_ANCRES
    local an
    for _ = 1, 12 do
        an = A[math.random(1, #A)]
        if vague and an[4] == vague or not vague and an[4] > 8 - e.vues then break end
    end
    P:SetUnpacked(e.o.x + an[1] * e.c - an[2] * e.s, e.o.y + an[1] * e.s + an[2] * e.c, e.o.z + an[3] - Rand(0, 110))
    return P
end

local function Terre(em, x, y, z, force, n)
    for _ = 1, n do
        local a, k = Rand(0, 6.2832), Rand(0.4, 1)
        P:SetUnpacked(x + cos(a) * 30, y + sin(a) * 30, z + 6)
        local p = em:Add(MAT_MOTTE, P)
        if p then
            V:SetUnpacked(cos(a) * force * 0.42 * k, sin(a) * force * 0.42 * k, force * Rand(0.6, 1.15))
            G:SetUnpacked(0, 0, -760)
            p:SetVelocity(V) p:SetGravity(G)
            p:SetDieTime(Rand(1.2, 2.1))
            p:SetStartAlpha(255) p:SetEndAlpha(0)
            p:SetStartSize(Rand(5, 19)) p:SetEndSize(3)
            p:SetRoll(Rand(0, 6.28)) p:SetRollDelta(Rand(-7, 7))
            p:SetColor(92, 72, 58)
            p:SetLighting(true)
        end
    end
end

local function Poussiere(em, x, y, z, vx, vy, vz, t0, t1, vie, alpha)
    P:SetUnpacked(x, y, z)
    local p = em:Add(MAT_FUMEE, P)
    if not p then return end
    V:SetUnpacked(vx, vy, vz)
    p:SetVelocity(V)
    p:SetAirResistance(55)
    p:SetDieTime(vie)
    p:SetStartAlpha(alpha) p:SetEndAlpha(0)
    p:SetStartSize(t0) p:SetEndSize(t1)
    p:SetRoll(Rand(0, 6.28)) p:SetRollDelta(Rand(-0.5, 0.5))
    p:SetColor(168, 146, 128)
    p:SetLighting(true)
end

--- les cinq troncs crevent le sol
local function Percee(e, n)
    local em = Emetteur(e)
    if not em then return end
    local o = e.o
    for b = 0, 4 do
        local a = b * 1.2566 + math.rad(e.ang.y)
        local x, y = o.x + cos(a) * 85, o.y + sin(a) * 85
        Terre(em, x, y, o.z, 720, n)
        for k = 1, 3 do Poussiere(em, x, y, o.z + 20, cos(a) * 160 * k, sin(a) * 160 * k, Rand(60, 260), 45, 190, Rand(1.6, 2.6), 120) end
    end
end

--- l'eclosion : petales chasses de toute la couronne
local function Eclosion(e, n)
    local em = Emetteur(e)
    if not em then return end
    for i = 1, n do
        local q = Attache(e)
        local dx, dy = q.x - e.o.x, q.y - e.o.y
        local d = max(1, sqrt(dx * dx + dy * dy))
        FX.Petale(em, q, (i % 3 == 0) and T.BLANC or T.CLAIR, dx / d * Rand(120, 420), dy / d * Rand(120, 420), Rand(-60, 160), -110,
            Rand(2, 3.4), Rand(5, 9), 240)
    end
end

--- une vague se detache : petales le long de sa chute
local function Detachee(e, vague, n)
    local em = Emetteur(e)
    if not em then return end
    for i = 1, n do
        FX.Petale(em, Attache(e, vague), (i % 4 == 0) and T.BLANC or (i % 4 == 1 and T.GLYCINE or T.CLAIR), Rand(-70, 70), Rand(-70, 70),
            Rand(-260, -40), -160, Rand(1.8, 3), Rand(5, 9), 235)
    end
end

--- la tempete eclate
local function Eclat(e, n)
    local em = Emetteur(e)
    if not em then return end
    local o = e.o
    for i = 1, n do
        local a, z, v = Rand(0, 6.2832), Rand(40, 900), Rand(700, 1500)
        P:SetUnpacked(o.x + cos(a) * 260, o.y + sin(a) * 260, o.z + z)
        FX.Petale(em, P, (i % 3 == 0) and T.BLANC or T.CLAIR, cos(a) * v, sin(a) * v, Rand(-60, 160), -220, Rand(1.4, 2.4), Rand(6, 11), 245)
    end
end

-- La lumiere de la pluie et des chutes est lue au-dessus du sol, a 4 Hz : leur origine passe sous le sol (tranche basse de
-- la pluie, vague qui tombe) et le moteur y lisait du noir (petales noirs, grappes grises au banc du 10/12).
local CUBE = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }
local LUMP = Vector()
local function Eclairer(e, now)
    if e.cubeT and now < e.cubeT then return end
    e.cubeT = now + 0.25
    local c = e.cube or {}
    LUMP:SetUnpacked(e.o.x, e.o.y, e.o.z + 300)
    for i = 1, 6 do
        local l = render.ComputeLighting(LUMP, CUBE[i])
        c[i * 3 - 2], c[i * 3 - 1], c[i * 3] = max(l.x, 0.05), max(l.y, 0.04), max(l.z, 0.06)
    end
    e.cube = c
end

-- ── Le passage a 10 Hz ─────────────────────────────────────────────────────────────────────────────────────────────
--- vrai une seule fois, si l'heure vient de passer (un retardataire ne rejoue pas les temps forts)
local function Passe(e, nom, now, heure)
    if e.fait[nom] or now < heure then return false end
    e.fait[nom] = true
    return now < heure + 0.6
end

function J.Penser(ent)
    local e = Etat(ent)
    if not e then return end
    local now = CurTime()
    Lire(ent, e)
    J.Temps(e, now)
    local petit = LOD.Petit()
    e.petit = petit
    e.niv = LOD.Niveau(EyePos(), e.o, 1350)
    if e.niv >= 2 and e.grappes then Eclairer(e, now) end
    local finArbre = e.fin + (e.avecTempete and e.fin >= e.eclo and e.dTempete or 0)
    if now < finArbre + e.dRetombee then
        for i = 1, #PROPRES do
            if not IsValid(e.m[PROPRES[i]]) then
                e.m[PROPRES[i]] = Creer(PROPRES[i])
                break
            end
        end
    end
    -- le sol et les fleurs suivent une fin avancee (arbre abattu, lanceur coupe)
    if e.finSol ~= finArbre then
        e.finSol = finArbre
        if e.sol then SOL.Regler(e.sol, finArbre) end
        if e.fleurs then
            -- (coupe avant l'onde : rien n'a fleuri, rien ne reste)
            FLEURS.Finir(e.fleurs, e.fin > e.ouvre and finArbre + e.dRetombee + J.FLEURS_RESTENT or now)
        end
    end
    if e.fleurs and not e.fait.fleurs and now >= e.ouvre and e.fin > e.ouvre then
        e.fait.fleurs = true
        FLEURS.Fleurir(e.fleurs, e.ouvre + 0.15)
    end

    local proche = e.niv >= 2
    local plein = e.niv == 3 and not petit
    if Passe(e, "percee", now, e.montee) and e.fin > e.montee then
        if proche then Percee(e, plein and 16 or 6) end
        SOL.Secouer(e.o, 9, 0.9, 4200)
    end
    if Passe(e, "tresse", now, e.montee + 0.6) and e.fin > now then SOL.Secouer(e.o, 2.4, e.ouvre - now, 3200) end
    if Passe(e, "eclosion", now, e.ouvre + 0.35) and e.fin > now then
        if proche then Eclosion(e, plein and 150 or 40) end
        SOL.Ecran("suiko_eclosion", e.o, 6000, 1)
    end
    if Passe(e, "eclat", now, e.fin + e.dTempete * 0.5) and e.avecTempete and e.fin >= e.eclo then
        if proche then Eclat(e, plein and 170 or 50) end
        SOL.Ecran("suiko_tempete", e.o, 5000, 1)
    end
    if Passe(e, "rentre", now, finArbre + 0.3) and proche and e.fin > e.montee then
        SOL.Secouer(e.o, 3, 1.5, 3000)
        Percee(e, 5)
    end
    -- les vagues perdues se detachent (deux chutes dessinees au plus ; les petales, toujours)
    local vues = e.grappes and max(0, J.VaguesVues(e, now, ent:GetVagues())) or (now < e.fin and 8 or 0)
    while e.vues > vues do
        local vague = 9 - e.vues
        e.vues = e.vues - 1
        if e.grappes and proche then
            e.eclair = now
            if #e.chutes < 4 then e.chutes[#e.chutes + 1] = { vague = vague, t0 = now } end
            Detachee(e, vague, plein and 26 or 8)
        end
    end
    for i = #e.chutes, 1, -1 do
        if now > e.chutes[i].t0 + J.CHUTE then table.remove(e.chutes, i) end
    end
    if e.em and now > finArbre + e.dRetombee - 0.2 then
        e.em:Finish()
        e.em = nil
    end
    -- la lumiere au creux du tronc (une par jardin, seulement pres du joueur)
    if plein and now >= e.montee and e.pousse > 0.05 then
        local dl = DynamicLight(ent:EntIndex())
        if dl then
            dl.pos = e.lum
            dl.r, dl.g, dl.b = 176, 120, 255
            dl.brightness = (now < e.eclo and 3.2 or 1.7 + 0.3 * sin(now * 1.7)) * e.pousse
            dl.decay = 900
            dl.size = 1250
            dl.dietime = now + 0.25
        end
    end
end

-- ── Dessin (passe opaque : tout est en alpha-test) ─────────────────────────────────────────────────────────────────
local BAS, HAUT = Vector(0, 0, -1), Vector(0, 0, 1)
local POS, ANG, ECH, MX = Vector(), Angle(), Vector(), Matrix()

--- pose un modele et refait ses os (un exemplaire commun sert plusieurs fois par image)
local function Poser(m, pos, ang)
    m:SetPos(pos)
    m:SetAngles(ang)
    m:InvalidateBoneCache()
    m:SetupBones()
end

local function Anime(m, seq, cycle, e)
    if m.ArkSeq ~= seq then
        m.ArkSeq = seq
        m:ResetSequence(m:LookupSequence(seq))
        m:SetPlaybackRate(0)
    end
    m:SetCycle(cycle)
    Poser(m, e.o, e.ang)
    m:SetLOD(e.petit and 1 or -1)
    m:DrawModel()
end

local function Grappes(e, m, now)
    if m.ArkVues ~= e.vues then
        m.ArkVues = e.vues
        for k = 1, 8 do
            local vue = k > 8 - e.vues
            m:SetBodygroup(Groupe(m, k), vue and 0 or 1)
        end
    end
    if e.vues <= 0 then return end
    if e.grappes < 1 then Anime(m, "deroule", min(0.999, e.grappes), e)
    else Anime(m, "tenue", ((now - e.eclo) / BOUCLE_TENUE) % 1, e) end
end

--- la lumiere lue par Eclairer (avant sa premiere lecture : une lumiere de jour moyenne)
local CUBE_JOUR = { 0.5, 0.48, 0.52, 0.5, 0.48, 0.52, 0.5, 0.48, 0.52, 0.5, 0.48, 0.52, 0.75, 0.74, 0.8, 0.22, 0.2, 0.24 }
local function Allumer(e)
    local c = e.cube or CUBE_JOUR
    render.SuppressEngineLighting(true)
    for i = 1, 6 do render.SetModelLighting(i - 1, c[i * 3 - 2], c[i * 3 - 1], c[i * 3]) end
end

--- les vagues detachees : la meme couronne, un seul groupe, qui tombe en se couchant un peu
local function Chutes(e, now)
    if not e.chutes[1] then return end
    local m = Commun("chute")
    if not m then return end
    Allumer(e)
    for i = 1, #e.chutes do
        local ch = e.chutes[i]
        local t = now - ch.t0
        local g = Groupe(m, ch.vague)
        m:SetBodygroup(g, 0)
        POS:SetUnpacked(e.o.x, e.o.y, e.o.z - 205 * t * t)
        ANG:SetUnpacked(sin(ch.vague * 2.1) * t * 1.6, e.ang.y + t * 2, cos(ch.vague * 1.3) * t * 1.6)
        if m.ArkSeq ~= "tenue" then
            m.ArkSeq = "tenue"
            m:ResetSequence(m:LookupSequence("tenue"))
            m:SetPlaybackRate(0)
        end
        m:SetCycle((now * 0.5) % 1)
        Poser(m, POS, ANG)
        m:SetLOD(1)
        m:DrawModel()
        m:SetBodygroup(g, 1)
    end
    render.SuppressEngineLighting(false)
end

--- les deux tranches de petales, entre le sol et la couronne
local function Pluie(e, now)
    local debut = e.ouvre + 0.3
    if now < debut or not e.grappes or e.niv < 2 then return end
    local o = e.o
    -- le rideau descend de la couronne a l'eclosion, et se vide par le haut pendant la tempete
    local bas = J.TRANCHE * (1 - Doux((now - debut) / 1.1))
    local haut = J.TRANCHE
    if now >= e.fin then haut = J.TRANCHE * (1 - Doux((now - e.fin) / (e.tempete and e.dTempete * 0.5 or 0.5))) end
    if haut - bas < 10 then return end
    local av = render.EnableClipping(true)
    render.PushCustomClipPlane(HAUT, o.z + bas - 4)
    render.PushCustomClipPlane(BAS, -(o.z + haut))
    Allumer(e)
    for i = 1, (e.niv == 3 and not e.petit) and 2 or 1 do
        local m = Commun(i == 1 and "pluie0" or "pluie1")
        if m then
            local x = (now * (i == 1 and 96 or 70)) % J.TRANCHE
            ANG:SetUnpacked(0, (i == 1 and 5 or -4) * (now - debut), 0)
            for k = 0, 1 do
                POS:SetUnpacked(o.x + 22 * sin(now * 0.6 + i), o.y + 22 * cos(now * 0.5 + i), o.z - x + k * J.TRANCHE)
                Poser(m, POS, ANG)
                m:DrawModel()
            end
        end
    end
    render.SuppressEngineLighting(false)
    render.PopCustomClipPlane()
    render.PopCustomClipPlane()
    render.EnableClipping(av)
end

--- un modele commun mis en forme par sa matrice (largeur, hauteur)
local function Forme(nom, e, lacet, large, haut, z)
    local m = Commun(nom)
    if not m then return end
    POS:SetUnpacked(e.o.x, e.o.y, e.o.z + z)
    ANG:SetUnpacked(0, lacet, 0)
    MX:Identity()
    ECH:SetUnpacked(large, large, haut)
    MX:Scale(ECH)
    m:EnableMatrix("RenderMultiply", MX)
    Poser(m, POS, ANG)
    m:DrawModel()
end

local function Onde(e, now)
    local k = (now - e.ouvre - 0.15) * J.FRONT / J.RAYON_FLEURS
    if k <= 0 or k >= 1.25 or e.fin <= e.ouvre or e.niv < 2 then return end
    -- l'anneau court avec le front des fleurs, puis se couche
    Forme("onde", e, now * 40, max(0.12, k * J.RAYON_FLEURS / 1000), 1.5 * (1 - Doux((k - 0.7) / 0.55)) + 0.02, 0)
end

local function Tempete(e, now)
    local k = e.tempete
    if not k then return end
    local o = e.o
    if k < 0.5 then
        -- les petales quittent la couronne et descendent en tournant, de plus en plus vite
        local u = k * 2
        local av = render.EnableClipping(true)
        render.PushCustomClipPlane(HAUT, o.z + 1250 * (1 - Doux(u / 0.7)) - 20)
        Forme("tempete", e, -(90 * u + 260 * u * u), 1.12 - 0.34 * Doux(u), 1, 0)
        render.PopCustomClipPlane()
        render.EnableClipping(av)
    else
        -- elle eclate : la spirale s'ouvre et se couche au sol
        local u = (k - 0.5) * 2
        local v = 1 - (1 - u) * (1 - u)
        Forme("tempete", e, -(350 + 420 * v), 0.78 + 0.95 * v, max(0.02, 1 - 1.05 * Doux(u)), 10)
    end
end

function J.Dessiner(ent, drapeaux)
    local e = ent.ArkJ
    if not e or (e.niv or 0) < 1 then return end
    if drapeaux and bit.band(drapeaux, STUDIO_SHADOWDEPTHTEXTURE) ~= 0 then return end
    local now = CurTime()
    if now < e.montee then return end
    J.Temps(e, now)
    if e.pousse > 0.002 then
        -- les veines : vives pendant la pousse et a chaque vague perdue, une braise qui respire ensuite
        local v = now < e.eclo and 1.5 or 0.62 + 0.14 * sin(now * 1.7)
        if e.tempete then v = 0.6 + 1.6 * min(1, e.tempete * 2) end
        MAT_BOIS:SetFloat("$detailblendfactor", v + 0.9 * max(0, 1 - (now - e.eclair) / 0.5))
        local m = e.m.tronc
        if IsValid(m) then Anime(m, "pousse", min(0.999, e.pousse), e) end
        m = e.m.branches
        if IsValid(m) and e.pousse > 0.34 then Anime(m, "pousse", min(0.999, e.pousse), e) end
    end
    if e.grappes and IsValid(e.m.couronne) then Grappes(e, e.m.couronne, now) end
    Chutes(e, now)
    Pluie(e, now)
    Onde(e, now)
    Tempete(e, now)
end

-- ── Halo (passe translucide) ───────────────────────────────────────────────────────────────────────────────────────
local COL = Color(190, 140, 255, 255)
local function Halo(x, y, z, taille, force, r, g, b)
    if force <= 0.01 then return end
    POS:SetUnpacked(x, y, z)
    COL.r, COL.g, COL.b = r * force, g * force, b * force
    render.DrawSprite(POS, taille, taille, COL)
end

function J.Lueur(ent)
    local e = ent.ArkJ
    if not e or (e.niv or 0) < 1 then return end
    local now = CurTime()
    if now < e.montee or (e.pousse or 0) <= 0.01 then return end
    local o = e.o
    render.SetMaterial(MAT_GLOW)
    -- au creux de la tresse, pendant la pousse
    local k = now < e.eclo and min(1, (now - e.montee) * 3) * (1 - 0.6 * Doux((now - e.ouvre) / 1)) or 0.3
    Halo(o.x, o.y, o.z + 120 + 380 * e.pousse, 1500, 0.42 * k * min(1, e.pousse * 3), 170, 105, 255)
    -- l'eclosion, puis l'eclat de la tempete : un grand souffle de lumiere, court
    local u = (now - e.ouvre - 0.2) / 1.1
    if u > 0 and u < 1 and e.fin > now then Halo(o.x, o.y, o.z + 760, 2600 + 2600 * u, 0.6 * sin(u * 3.1416), 205, 160, 255) end
    if e.tempete then
        u = (e.tempete - 0.42) / 0.5
        if u > 0 and u < 1 then Halo(o.x, o.y, o.z + 480, 1800 + 3600 * u, 0.75 * sin(sqrt(u) * 3.1416), 225, 190, 255) end
    end
end

-- ── Fin ────────────────────────────────────────────────────────────────────────────────────────────────────────────
function J.Finir(ent)
    local e = ent.ArkJ
    if not e then return end
    ent.ArkJ = nil
    for _, nom in ipairs(PROPRES) do if IsValid(e.m[nom]) then e.m[nom]:Remove() end end
    if e.em then e.em:Finish() end
    -- (retiree avant l'heure, par un nettoyage : le sol se referme ; les fleurs finissent leur temps)
    if e.sol then SOL.Fermer(e.sol) end
    if e.fleurs and not e.fleurs.t0 then FLEURS.Finir(e.fleurs, CurTime()) end
end

-- ── La tempete rend ce qu'elle a pris (op JARDIN) ──────────────────────────────────────────────────────────────────
-- les soignes : deux fils de lumiere verte montent en helice autour d'eux ; les empoisonnes : l'aura de venin du clan
J.HELICE = 2.2
local helices = {}
J.helices = helices

local function Visible(c)
    return IsValid(c) and not c:IsDormant() and FX.Proche(c:GetPos())
        and not (c:IsPlayer() and ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(c))
end

function J.Tick(jardin, soignes, venins, duree)
    local now = CurTime()
    for i = 1, #soignes do
        local c = soignes[i]
        if Visible(c) then
            if #helices < 16 then helices[#helices + 1] = { c = c, t0 = now } end
            FX.Aura(c, S.GENRE.SOIN, J.HELICE + 0.6)
        end
    end
    for i = 1, #venins do
        local c = venins[i]
        if Visible(c) then
            FX.EclosionVenin(c:WorldSpaceCenter())
            FX.Aura(c, S.GENRE.VENIN, duree)
        end
    end
end

local VERT = Color(130, 255, 170, 255)
local SEG = 22
hook.Add("PostDrawTranslucentRenderables", "ArkSuiko_Jardin_Soin", function(profondeur, ciel)
    if not helices[1] or profondeur or ciel then return end
    local now = CurTime()
    render.SetMaterial(MAT_FIL)
    for i = #helices, 1, -1 do
        local h = helices[i]
        local k = (now - h.t0) / J.HELICE
        if k >= 1 or not Visible(h.c) then
            table.remove(helices, i)
        else
            local x, y, z = h.c:GetPos():Unpack()
            -- le fil court de bas en haut : sa queue le suit
            local tete, queue = min(1, k * 1.9), max(0, k * 1.9 - 0.9)
            for brin = 0, 1 do
                render.StartBeam(SEG + 1)
                for j = 0, SEG do
                    local u = queue + (tete - queue) * j / SEG
                    local a = brin * 3.1416 + u * 9 + now * 1.2
                    local r = 25 - 7 * u
                    POS:SetUnpacked(x + cos(a) * r, y + sin(a) * r, z + 2 + u * 80)
                    local f = sin(j / SEG * 3.1416) * (1 - k * k)
                    VERT.r, VERT.g, VERT.b = 130 * f, 255 * f, 170 * f
                    render.AddBeam(POS, 5, u * 2, VERT)
                end
                render.EndBeam()
            end
        end
    end
end)

-- ── Prechauffe (cl_fx, une etape par image) : chaque modele cree puis dessine une fois sous un plan de coupe (donc
-- invisible) ; les communs restent, les autres sont retires. Puis la forme du sol et le plan des fleurs. ────────────────
if FX.Prechauffer then
    local i, essai, nes = 1, nil, 0
    local PRECH = {}
    local noms = { "tronc", "branches", "couronne", "pluie0", "pluie1", "onde", "tempete", "chute" }
    FX.Prechauffer(function()
        local nom = noms[i]
        if not nom then return true end
        if not IsValid(essai) then
            nes = nes + 1
            essai = i <= #PROPRES and Creer(nom) or i > #PROPRES and Commun(nom) or nil
            -- (modele absent, ou deux creations dans la meme image : trois essais, puis on passe)
            if not IsValid(essai) and nes >= 3 then i, nes = i + 1, 0 end
            return false
        end
        local av = render.EnableClipping(true)
        render.PushCustomClipPlane(HAUT, 1e7)
        essai:SetPos(EyePos())
        -- (la pluie et les chutes se dessinent sous leur lumiere posee : la preparer dans le meme etat)
        local pose = nom == "pluie0" or nom == "pluie1" or nom == "chute"
        if pose then Allumer(PRECH) end
        if nom == "chute" then Vagues(essai, 0) end
        essai:DrawModel()
        if nom == "chute" then Vagues(essai, 1) end
        if pose then render.SuppressEngineLighting(false) end
        render.PopCustomClipPlane()
        render.EnableClipping(av)
        if i <= #PROPRES then essai:Remove() end
        essai, i, nes = nil, i + 1, 0
        return false
    end)
    FX.Prechauffer(function() return SOL.Preparer("jardin") end)
    FX.Prechauffer(function() FLEURS.Grille(J.RAYON_FLEURS) return true end)
    FX.Prechauffer(function() FLEURS.Plan(J.RAYON_FLEURS, J.TROU) return true end)
end

