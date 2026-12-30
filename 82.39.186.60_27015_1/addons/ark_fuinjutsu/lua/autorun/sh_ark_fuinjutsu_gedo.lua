-- oink.industries
-- lua source: addons/ark_fuinjutsu/lua/autorun/sh_ark_fuinjutsu_gedo.lua
-- ark_fuinjutsu : SCELLEMENT AKATSUKI par la statue GEDŌ MAZŌ (01/12/2026, local, rien pour les joueurs tant que l'interrupteur vaut 0).
-- Toshi : « Faut qu'on fasse la statue Gedo » -> variante du Fuinjutsu : la statue est invoquée et aspire l'âme du bijū (au lieu d'un
-- hôte) ; puis « ou ça recrache un bijū » -> 2e usage : la bouche s'ouvre et un torrent de chakra reforme le bijū devant elle ;
-- puis « je veux plus des chaînes de chakra comme dans l'anime » -> ce sont des CHAÎNES (pas des dragons) qui sortent de la bouche.
-- Fichier À PART : le scellement dans un hôte (sh_ark_fuinjutsu.lua, ark_fuinjutsu_scellement) n'est pas touché.
--
-- ÉTAPE 1 (ce fichier) : la statue (ultime de Tobi, 3tobspl1 : maillage 3gdm00t0, squelette 3gdmbod1,
-- anim 3tobspl1_atk coupée en « sortie » = elle jaillit du sol en se tordant, et « cri » = debout, bouche grande ouverte),
-- models/ark_fuinjutsu/gedo_mazo.mdl (outils\gedo_storm\modele_storm_gedo.py), placée et mise à l'échelle d'après le bijū.
-- ÉTAPE 2 (pas encore) : la cinématique des deux modes, voir G.T et D:\ss_fuinjutsu\PLAN_FUINJUTSU.md (« Gedō Mazō »).
--
-- API serveur : ARK_FUINJUTSU.GEDO.Lancer(lanceur, biju, mode) -> ok, motif ; mode = "aspirer" (défaut) ou "recracher".
--   aspirer   : biju = le bijū à sceller (n'importe quelle entité dont le modèle est un bijū) ;
--   recracher : biju = l'entité qui recevra le bijū reformé (modèle du bijū), placée devant la statue.
-- Adaptation à tous les bijū : taille de la statue = G.TAILLE x hauteur du bijū (boîte du modèle x échelle), aucun nom propre.
AddCSLuaFile()
ARK_FUINJUTSU = ARK_FUINJUTSU or {}
local F = ARK_FUINJUTSU
F.GEDO = F.GEDO or {}
local G = F.GEDO

G.CV = CreateConVar("ark_fuinjutsu_gedo", "1", { FCVAR_REPLICATED, FCVAR_NOTIFY },          -- Arkaia : 1 (en-tete de sh_ark_fuinjutsu.lua)
    "Fuinjutsu : scellement Akatsuki par la statue Gedō Mazō (0 = coupé, 1 = actif)")
function G.Actif() return G.CV:GetBool() end
G.MODES = { aspirer = true, recracher = true }
G.MODE_DEFAUT = "aspirer"
G.MODELE = "models/ark_fuinjutsu/gedo_mazo.mdl"
-- V2 (01/12, Toshi : « je trouve que c'est trop grand ») : la statue est À GENOUX, le haut de sa TÊTE à 1,15 fois la hauteur du bijū
-- (un peu au-dessus de sa tête quand il est debout) ; debout, elle ferait 1,72 fois sa hauteur (V1 : 2,6). Vaut pour tous les bijū.
G.TAILLE_GENOUX = 1.15          -- haut de la tête de la statue à genoux / hauteur du bijū
G.ECHELLE_MIN, G.ECHELLE_MAX = 0.4, 14
G.RECUL_B = 1.30                -- distance bijū -> statue, en hauteurs de bijū (la statue derrière lui, face au lanceur)
G.APPARITION = 3.40             -- s entre les paumes au sol et le début du scellement : sceau tracé, brume, la statue apparaît (v3b : 3,4)
G.SCEAU_T = { trace = 0.45, cercle = 1.45, monte = 1.50, monte_d = 1.50 }   -- (s après les paumes au sol) ; V3 : la brume (monte) une fois le cercle tracé
-- V3 (01/12, Toshi : « elle apparaît avec une grande brume, comme une invocation ... ce n'est pas son chakra qu'elle aspire, mais le
-- bijū entier : elle le mange ... il ouvre les yeux, bam ... après, il disparaît comme une invocation ») : la statue APPARAÎT dans une
-- grande brume d'invocation (à SCEAU_T.monte), bouche fermée ; après le clash gagné, les chaînes traînent le bijū ENTIER jusqu'à la
-- bouche, il y est aspiré en s'écrasant et en s'étirant (la tête d'abord, les queues en dernier), la bouche se referme, temps mort,
-- les 9 yeux du bandeau s'ouvrent d'un coup (BAM), puis gros pof de fumée : elle a disparu, le sceau s'efface.
-- Minutage (s depuis le début du scellement, comme F.T ; le clash et la libération ne changent pas) :
-- V4 (02/12, Toshi : « je veux pas que tu le soulèves : il est par terre et tu l'aspires petit à petit ... pas aussi rapide ... il peut
-- rester debout ... UNE SEULE chaîne qui le chope par la gorge ... qu'on voie ce jeu de puissance ... il peut se libérer ») : le bijū
-- reste DEBOUT au sol tout du long ; une seule chaîne violette, de la bouche à sa GORGE ; pendant le clash il s'arc-boute et glisse
-- (cl_gedo.lua G.Glisse / G.PoseDebout, d'après F.Clash : la barre se lit dans le mouvement) ; gagné : il est aspiré LENTEMENT
-- (6,5 s, ~3 fois la V3), debout, la gorge d'abord jusqu'aux queues ; perdu : la chaîne casse, la statue recule, il rugit, libre.
G.TM = {
    mange = 18.60,      -- (après F.T.soumis) l'aspiration commence : il reste debout au sol
    aspire = 18.60,
    avale = 25.10,      -- tout est entré (6,5 s), la bouche se referme sur lui
    bam = 26.00,        -- court temps mort, puis les yeux du bandeau (ceux du MODÈLE) s'ouvrent tous d'un coup : BAM
    pof = 28.00,        -- gros pof de fumée d'invocation : la statue a disparu d'un coup, le sceau s'efface
    fin = 29.70,        -- fin du scellement (cinématique rendue, bijū retiré)
}
-- 02/12 MODE « RECRACHER » V1 (Toshi, 01/12 : « ou ça recrache un bijū ») : la statue REND un bijū scellé. Mêmes pièces que la V5
-- validée (sceau violet tracé depuis les mains, grande brume, statue à genoux, paupières du modèle), à l'envers : elle apparaît les YEUX
-- DÉJÀ OUVERTS (elle « contient » le bijū) et regarde le lanceur ; la bouche s'ouvre, le chakra violet monte (aura, poussière soufflée,
-- secousse) ; le bijū est EXPULSÉ par morceaux, flux compressé et étiré (les queues d'abord, la tête en dernier : l'inverse de
-- l'aspiration V5), il se reforme à sa vraie taille un peu au-dessus du sol, DEBOUT, tombe lourdement (onde au sol) et rugit ; les yeux
-- de la statue se FERMENT (paupières V5 à l'envers), la bouche se referme, pof, elle disparaît, le sceau s'efface. Le bijū rendu est
-- une entité ark_fuinjutsu_biju (celle qu'on scelle) et reste en jeu. Lanceur jamais figé (sans entrave).
-- Minutage (s depuis les paumes au sol = NW « ArkGedoSceau ») :
G.TR = {
    apparait = 1.60,    -- (G.SCEAU_T.monte + 0,10) elle apparaît dans la brume, yeux ouverts, bouche fermée, regard sur le lanceur
    ouvre = 4.40,       -- la bouche s'ouvre ; le chakra violet monte (aura, poussière soufflée, secousse qui monte)
    expulse = 6.30,     -- le flux jaillit : chaque morceau sort à son tour (queues d'abord, tête en dernier) ...
    etale = 2.20,       -- ... étalé sur 2,2 s ...
    vol = 0.75,         -- ... et vole 0,75 s jusqu'à sa place (étiré, compressé, puis à sa vraie taille)
    chute = 9.25,       -- tout est sorti : reformé un peu au-dessus du sol, il tombe
    impact = 9.55,      -- atterrissage lourd : onde au sol, poussière, secousse
    rugit = 10.05,      -- il rugit (gueule ouverte, cabré, anneaux)
    rugit_fin = 12.10,
    ferme_yeux = 12.55, -- les yeux de la statue se ferment (0,32 s)
    ferme = 12.95,      -- la bouche se referme
    pof = 14.10,        -- pof d'invocation : la statue disparaît, le sceau s'efface
    fin = 15.90,        -- fin de la cinématique
}
G.LEVE_RECR = 0.16      -- hauteur (x hauteur du bijū) où il se reforme avant de tomber
G.DIST_RECR = 1.47      -- bijū créé par le mode : à 1,47 hauteur de bijū devant le lanceur (Saiken x4 : 1 300 u)

-- fin du scellement quand l'« hôte » est la statue (sv_fuinjutsu.lua, cl_fuinjutsu.lua, cl_cine.lua) ; nil = scellement dans un hôte
function G.FinScellement(hote)
    if IsValid(hote) and hote:GetClass() == "ark_fuinjutsu_gedo" then return G.TM.fin end
end
-- minutage du scellement pour la statue : F.T, avec les chaînes qui rentrent dans la bouche pendant l'aspiration et la fin avancée
function G.Minutage()
    -- V4 : la chaîne de la gorge rentre dans la bouche pendant que la gorge y file (1,5 s), le reste suit
    -- V5 : plus de treuil de l'hôte : le collier suit la gorge et c'est LA CHAÎNE qui l'entraîne dans la bouche (cl_gedo.lua G.CheminCollier)
    return setmetatable({ retrait = false, retrait_fin = G.TM.avale, chaines_fin = G.TM.avale, fin = G.TM.fin },
        { __index = F.T })
end

AddCSLuaFile("ark_fuinjutsu/gedo_donnees.lua")
include("ark_fuinjutsu/gedo_donnees.lua")      -- G.HAUTEUR_MDL, G.SEQS, G.ECHELLES (généré)
AddCSLuaFile("ark_fuinjutsu/gedo_paupieres.lua")
include("ark_fuinjutsu/gedo_paupieres.lua")    -- V4 : G.PAUPIERES, les paupières des 9 yeux du bandeau (os du MDL, généré)
util.PrecacheModel(G.MODELE)
AddCSLuaFile("ark_fuinjutsu/cl_gedo.lua")       -- étape 2 : chaînes de la bouche, âme vers la bouche, œil, caméra (mode « aspirer »)
-- 19/12/2026 : le Surgissement, sort RP de la statue (sub_fuinjutsu_gedo_surgissement) ; ici, après G.SEQS / G.ECHELLES / G.PAUPIERES
AddCSLuaFile("ark_fuinjutsu/sh_gedo_rp.lua")
include("ark_fuinjutsu/sh_gedo_rp.lua")
AddCSLuaFile("ark_fuinjutsu/cl_gedo_rp.lua")
AddCSLuaFile("ark_fuinjutsu/cl_gedo_rp_fx.lua")
if SERVER then
    include("ark_fuinjutsu/sv_gedo_rp.lua")
else
    include("ark_fuinjutsu/cl_gedo_rp.lua")
    include("ark_fuinjutsu/cl_gedo_rp_fx.lua")
end

-- minutage d'origine (V1, proposé) ; le minutage joué est F.T (scellement) + G.APPARITION avant lui (sceau, statue qui monte)
G.T = {
    aspirer = {
        sceau = 0.00,       -- paumes au sol : sceau d'invocation (fumée, sol qui se fend) sous la statue
        sortie = 0.40,      -- la statue jaillit du sol (seq « sortie », 2,8 s)
        cri = 3.20,         -- debout, bouche grande ouverte (seq « cri ») ; tenue
        chaines = 3.60,     -- les CHAÎNES DE CHAKRA VIOLET sortent de la bouche, filent vers le bijū (G.CHAINE)
        prise = 4.80,       -- elles s'enroulent / se plantent, se tendent : le bijū est tiré, plaqué, traîné vers la statue
        ame = 6.80,         -- l'âme (rubans ref6) est arrachée de sa gueule et remonte le long des chaînes vers la bouche
        avale = 10.50,      -- la tête de l'âme entre dans la bouche, les chaînes rentrent
        oeil = 11.00,       -- un œil du bandeau s'ouvre (lueur), bouche qui se referme
        corps = 11.40,      -- le corps vidé : statue de pierre rongée (V6 du scellement)
        fin = 16.00,        -- la statue redescend dans le sol
    },
    recracher = {
        sceau = 0.00,
        sortie = 0.40,
        cri = 3.20,         -- la bouche s'ouvre en grand
        torrent = 3.80,     -- un torrent de chakra du bijū (rubans ref6, sa couleur) jaillit de la bouche vers le sol devant
        forme = 6.00,       -- le chakra s'enroule et reforme le bijū (silhouette de chakra puis corps) devant la statue
        debout = 8.20,      -- le bijū est là, debout et libre, il rugit
        fin = 11.00,        -- la statue redescend dans le sol
    },
}

-- chaînes de la statue (01/12, Toshi : « je veux des chaînes violettes comme pendant la grande guerre ») : chakra VIOLET lumineux,
-- ni l'or de Kushina ni le métal gris ; mêmes maillons 3D que le scellement, autre matière (valeurs de départ, à régler au rendu)
G.CHAINE = { coeur = Color(240, 214, 255), corps = Color(168, 92, 255), bord = Color(110, 40, 220), halo = Color(150, 80, 255) }

-- hauteur d'une entité : boîte du modèle x échelle
function G.Hauteur(ent)
    if not IsValid(ent) then return 300 end
    local mn, mx = ent:GetModelBounds()
    if not mn then return 300 end
    return math.max((mx.z - mn.z) * (ent:GetModelScale() or 1), 50)
end
-- échelle de la statue pour un bijū
function G.EchellePour(biju)
    return math.Clamp(G.TAILLE_GENOUX * G.Hauteur(biju) / (G.HAUTEUR_GENOUX or 367), G.ECHELLE_MIN, G.ECHELLE_MAX)
end
-- place de la statue ; renvoie pos, ang, échelle.
-- 14/12 (Toshi : « faut que la statue spawn à l'endroit où elle est invoquée, ça sera toujours face au bijū ») : elle sort du sol
-- LÀ OÙ SE TIENT LE LANCEUR, juste derrière lui (il est au bord du sceau, côté bijū : le sceau part de ses mains), tournée vers le
-- bijū. Avant : derrière le bijū (RECUL_B), côté opposé au lanceur, souvent dans un mur ou des arbres. Sans lanceur : l'ancienne place.
-- 15/12 (event) : lanceur loin du bijū = statue loin = bijū étiré sur des milliers d'unités pendant l'aspiration et chaîne sans
-- fin. Elle reste du côté du lanceur, face au bijū, mais à DIST_MAX_B hauteurs de bijū au plus (V5 validée : 1,30) : lanceur
-- proche, elle sort derrière lui ; lanceur loin, elle sort entre lui et le bijū.
G.RECUL_L = 1.0                 -- centre du sceau derrière le lanceur, en rayons du sceau (1 = le lanceur au bord du sceau)
G.DIST_MAX_B = 1.6              -- distance bijū -> statue au plus, en hauteurs de bijū
function G.Placement(biju, lanceur)
    local ech = G.EchellePour(biju)
    local d, p, z0
    if IsValid(lanceur) then
        d = biju:GetPos() - lanceur:GetPos()
        d.z = 0
        if d:Length() < 1 then d = Angle(0, lanceur:EyeAngles().y, 0):Forward() end
        d:Normalize()
        local R = (G.HAUTEUR_GENOUX_TOT or 460) * ech * 0.78    -- rayon du sceau au sol (cl_gedo.lua GrilleSceau)
        local pb = biju:GetPos()
        pb.z = lanceur:GetPos().z
        local hb = G.Hauteur(biju)                              -- jamais plus près que la V5 validée (RECUL_B), ni plus loin que DIST_MAX_B
        local dist = math.Clamp(pb:Distance(lanceur:GetPos()) + R * G.RECUL_L, hb * G.RECUL_B, hb * G.DIST_MAX_B)
        p = pb - d * dist
        z0 = lanceur:GetPos().z
    else
        d = -biju:GetForward()
        d.z = 0
        if d:Length() < 1 then d = Vector(-1, 0, 0) end
        d:Normalize()
        p = biju:GetPos() - d * (G.Hauteur(biju) * G.RECUL_B)
        z0 = biju:GetPos().z
    end
    -- sol sous la statue, cherché près de la hauteur du lanceur (au bord d'une carte, un sol bien plus bas = hors terrain : on
    -- garde sa hauteur)
    local tr = util.TraceLine({ start = Vector(p.x, p.y, z0 + 600), endpos = Vector(p.x, p.y, z0 - 400), mask = MASK_SOLID_BRUSHONLY })
    p.z = (tr.Hit and not tr.StartSolid) and tr.HitPos.z or z0
    return p, Angle(0, d:Angle().y, 0), ech                       -- d : de la statue vers le bijū
end

if CLIENT then
    include("ark_fuinjutsu/cl_gedo.lua")
    return
end

-- invoque la statue (entité ark_fuinjutsu_gedo) ; seq = "sortie" (jaillit du sol puis enchaîne « cri ») ou une pose figée
function G.Invoquer(pos, ang, ech, mode)
    local s = ents.Create("ark_fuinjutsu_gedo")
    if not IsValid(s) then return end
    s:SetPos(pos)
    s:SetAngles(ang)
    s:SetEchelle(ech)
    s:SetMode(mode or G.MODE_DEFAUT)
    s:Spawn()
    return s
end

G.EN = G.EN or {}       -- [statue] = { lanceur, biju, mode, t0 }
local function Dbg(s) hook.Run("ArkErm_Debug", "fuinjutsu " .. s) end

-- ── Arkaia (06/12) : LA CINÉMATIQUE POUR TOUT LE MONDE ───────────────────────────────────────────────────────────────────────────
-- Slayn : « lorsqu'il est lancé, il y a tout le monde qui doit avoir un fade de son écran, puis ... une cinématique pendant qu'il
-- aspire ... on soit basé sur lui, qu'on le voit en train d'aspirer ». La caméra commune existait (cl_cine.lua, G.Camera), mais :
--   1. la statue, le bijū et le lanceur ne sont transmis qu'aux joueurs qui les ont dans leur PVS : un joueur loin ne les recevait
--      jamais (sa cinématique ne partait pas, ou filmait un lieu vide), et l'annonce (entités) arrivait avant eux ;
--   2. sound.Play ne va qu'aux joueurs proches : la caméra était sur la statue, l'oreille loin n'entendait rien ;
--   3. rayon Arkaia de 4000 u.
-- G.VUES : le temps de la cinématique, le lieu (statue, bijū, lanceur) entre dans le PVS de chaque spectateur, et les sons du kit
-- leur sont envoyés (joués chez eux, à leur place : cl_cine.lua). Spectateurs : G.Voit (ark_fuinjutsu_gedo_cine_rayon, 0 = tout le
-- serveur ; jamais un joueur en duel, monde séparé : il garde son combat, et n'entend pas la statue, comme les autres sons hors duel).
util.AddNetworkString("ArkFuinjutsuGedoCine")
util.AddNetworkString("ArkFuinjutsuGedoSon")
G.VUES = G.VUES or {}       -- [statue] = { b = bijū, l = lanceur, jusqua }
G.VUE_MAX = 90              -- s : garde-fou (la statue disparaît bien avant : aspirer ~37 s, recracher ~25 s après le lancement)
local HAUT = Vector(0, 0, 72)
local function Base(s) return s:GetNWVector("ArkGedoBase", s:GetPos()) end
function G.Voit(p, s)
    if not (IsValid(p) and IsValid(s)) then return false end
    local M = ARK_MONDES
    if M and M.Joueur and M.Joueur(p) ~= nil then return false end
    local r = F.CV_CINE_RAYON_GEDO and F.CV_CINE_RAYON_GEDO:GetFloat() or 0
    return r <= 0 or p:GetPos():DistToSqr(Base(s)) <= r * r
end
function G.OuvrirVue(s, biju, lanceur)
    if IsValid(s) then G.VUES[s] = { b = biju, l = lanceur, jusqua = CurTime() + G.VUE_MAX } end
end
-- la statue de la cinématique en cours dont `ent` est la statue ou le bijū, sinon nil
function G.VueDe(ent)
    if not (IsValid(ent) and next(G.VUES)) then return end
    local now = CurTime()
    for s, v in pairs(G.VUES) do
        if IsValid(s) and now < v.jusqua and (ent == s or ent == v.b) then return s end
    end
end
local function Spectateurs(s)
    local t = {}
    for _, p in ipairs(player.GetAll()) do if G.Voit(p, s) then t[#t + 1] = p end end
    return t
end
-- son du kit pendant la cinématique : à ceux qui la regardent ; false hors cinématique (l'appelant joue sound.Play, comme avant)
function G.SonPourTous(ent, ch, pos, niv, pit, vol)
    local s = G.VueDe(ent)
    if not s then return false end
    local dest = Spectateurs(s)
    if #dest > 0 then
        net.Start("ArkFuinjutsuGedoSon")
        net.WriteString(ch)
        net.WriteVector(pos)
        net.WriteUInt(math.Clamp(math.floor(niv or 90), 0, 255), 8)
        net.WriteUInt(math.Clamp(math.floor(pit or 100), 0, 255), 8)
        net.WriteFloat(vol or 1)
        net.Send(dest)
    end
    return true
end
hook.Add("SetupPlayerVisibility", "ArkFuinjutsuGedo_Vue", function(ply)
    if not next(G.VUES) then return end
    local now = CurTime()
    for s, v in pairs(G.VUES) do
        if not IsValid(s) or now > v.jusqua then
            G.VUES[s] = nil
        elseif G.Voit(ply, s) then
            AddOriginToPVS(Base(s) + HAUT)
            if IsValid(v.b) then AddOriginToPVS(v.b:GetPos() + HAUT) end
            if IsValid(v.l) then AddOriginToPVS(v.l:GetPos() + HAUT) end
        end
    end
end)
-- annonce de la cinématique « aspirer » : par NUMÉROS d'entité, avec la place et l'avant du lanceur. Un joueur loin ne connaît pas
-- encore le bijū ni la statue (ils lui arrivent au paquet suivant, par G.VUES) : son client les attend (cl_cine.lua)
local function AnnoncerCine(lanceur, biju, s)
    net.Start("ArkFuinjutsuGedoCine")
    net.WriteUInt(lanceur:EntIndex(), 16)
    net.WriteUInt(biju:EntIndex(), 16)
    net.WriteUInt(s:EntIndex(), 16)
    net.WriteVector(lanceur:GetPos())
    net.WriteFloat(lanceur:EyeAngles().y)
    net.Broadcast()
end

-- même passage que les sons du scellement (journal des bancs : « fuinjutsu son <chemin> h<hauteur> v<volume> » -> montage)
local function Son(ent, f, pos, niv, pit, vol)
    local ch = F.CheminSon and F.CheminSon(f) or f
    if not G.SonPourTous(ent, ch, pos, niv, pit, vol) then
        -- 06/12 nuit : à tous ceux à portée, sans le filtre de zone de la map (sv_fuinjutsu.lua, F.SonTous)
        if F.SonTous then F.SonTous(ch, pos, niv or 90, pit or 100, vol or 1) else sound.Play(ch, pos, niv or 90, pit or 100, vol or 1) end
    end
    hook.Run("ArkErm_Son", IsValid(ent) and ent or game.GetWorld(), ch, "jouer", 0)
    Dbg(string.format("son %s h%d v%.2f", ch, pit or 100, vol or 1))
end

-- APPARITION (V2) : la statue est créée tout de suite SOUS le sol (cachée, à genoux, bouche fermée) ; quand les paumes du lanceur
-- touchent le sol, le SCEAU D'INVOCATION se trace de ses mains jusqu'au cercle sous la statue (cl_gedo.lua : NW « ArkGedoSceau »),
-- puis la statue MONTE du cercle dans la fumée d'invocation, déjà à genoux. Fin : elle redescend dans le sceau, qui s'efface.
local function Profondeur(s) return (G.HAUTEUR_GENOUX_TOT or 460) * s:GetModelScale() + 60 end
local function Hs(s) return (G.HAUTEUR_GENOUX_TOT or 460) * s:GetModelScale() end      -- V3 : hauteur à genoux (u)
local function Preparer(lanceur, biju, s, pos)
    s:SetNWVector("ArkGedoBase", pos)
    s:SetNWEntity("ArkGedoLanceur", lanceur)
    s:SetPos(pos)                                       -- V2d : reste posée ; cachée sous le sol par ses os (ENT:Decaler)
    s:Cacher(Profondeur(s))
    s:Jouer("genoux", 1)
    biju:SetNWEntity("ArkFJ_Gedo", s)
end
local function Apparaitre(s, pos)                       -- appelé aux paumes au sol
    if not IsValid(s) then return end
    local ST = G.SCEAU_T
    s:SetNWFloat("ArkGedoSceau", CurTime())
    Son(s, "kekkai.wav", pos + Vector(0, 0, 40), 94, 82, 0.9)
    timer.Simple(ST.trace, function() if IsValid(s) then Son(s, "sceau_ferme.wav", pos + Vector(0, 0, 40), 92, 70, 0.8) end end)
    -- V3 : GRANDE BRUME d'invocation sur le sceau (cl_gedo.lua, NW « ArkGedoPof ») ; la statue y apparaît d'un coup, à genoux,
    -- bouche fermée (plus de montée depuis le sol)
    timer.Simple(ST.monte, function()
        if not IsValid(s) then return end
        s:SetNWFloat("ArkGedoPof", CurTime())
        Son(s, "impact_sol.wav", pos + Vector(0, 0, 100), 100, 58, 1.0)        -- pof !
        Son(s, "absorption.wav", pos + Vector(0, 0, 200), 96, 52, 0.85)
        Son(s, "sceau_ferme.wav", pos + Vector(0, 0, 200), 94, 64, 0.7)
    end)
    timer.Simple(ST.monte + 0.10, function() if IsValid(s) then s:Apparaitre() end end)   -- dans la brume déjà épaisse
end
-- V3 : DISPARITION comme une invocation : gros pof de fumée, la statue a disparu d'un coup, le sceau s'efface
local function Disparaitre(s)
    if not IsValid(s) or s.arkPof then return end
    s.arkPof = true
    local pos = s:GetNWVector("ArkGedoBase", s:GetPos())
    s:SetNWFloat("ArkGedoPofFin", CurTime())
    s:SetNWFloat("ArkGedoEfface", CurTime() + 0.25)
    Son(s, "impact_sol.wav", pos + Vector(0, 0, 100), 100, 70, 1.0)
    Son(s, "absorption.wav", pos + Vector(0, 0, 200), 96, 66, 0.8)
    timer.Simple(0.12, function() if IsValid(s) then s:SetNoDraw(true) end end)
    timer.Simple(2.2, function() if IsValid(s) then G.EN[s] = nil s:Remove() end end)
end
G.Disparaitre = Disparaitre
-- lanceur : Mud Wall tenu plus longtemps (le scellement commence G.APPARITION s après les paumes au sol)
local function AnimLanceur()
    local A = F.LANCER_ANIM
    if not (A and A.segs and A.segs[1]) then return A end
    local s1 = table.Copy(A.segs[1])
    if s1.gel then s1.gel = { s1.gel[1], s1.gel[2] + G.APPARITION - (F.T.fin - G.TM.fin) } end    -- V3 : fin avancée
    return { avance = A.avance, segs = { s1 } }
end

-- MODE « ASPIRER » : sceau + statue à genoux, puis le scellement existant (F.Demarrer) avec la STATUE comme cible : chaînes de chakra
-- violet de sa bouche (cl_gedo.lua), clash, âme tout droit dans sa bouche, bouche qui se referme, œil du bandeau, chaînes qui rentrent,
-- corps vidé en pierre puis poussière (V6), la statue redescend dans le sceau.
local function LancerAspirer(lanceur, biju, s, pos)
    local F_ = F
    if F_.EN and F_.EN[biju] then return false, "deja en cours" end
    Preparer(lanceur, biju, s, pos)
    lanceur.ArkFJ_Fige = CurTime() + 8 + G.APPARITION
    -- cinématique commune dès les mudras (la caméra lit la statue sur le bijū) ; Arkaia (06/12) : par numéros (AnnoncerCine)
    AnnoncerCine(lanceur, biju, s)
    if F_.SpectateursCine then F_.SpectateursCine(biju, lanceur, CurTime() + 8 + G.APPARITION) end
    if F_.EnregistrerAnim then F_.EnregistrerAnim() end
    local t0L = CurTime()
    local function Demarrer()
        if not (IsValid(biju) and IsValid(s)) then return end
        local ok, m = F_.Demarrer(lanceur, biju, s)
        if not ok then Dbg("gedo : demarrage refuse (" .. tostring(m) .. ")") return end
        local T = F_.T
        local e = F_.EN[biju]
        Dbg(string.format("gedo : scellement aspirer (statue %d, %.1f s apres le lancement)", s:EntIndex(), CurTime() - t0L))
        local function A(t, fn) timer.Simple(math.max(0, t), function() if IsValid(s) and (F_.EN[biju] == e) then fn() end end) end
        A(T.chaines - 0.35, function()                                      -- la bouche s'ouvre pour les chaînes
            s:Jouer("genoux_ouvre")
            Son(s, "rugissement.wav", s:GetPos() + Vector(0, 0, 300), 100, 56, 0.85)
        end)
        -- V3 : elle MANGE le bijū entier (seulement si le lanceur a gagné le clash ; perdu = libération V2, puis elle disparaît)
        local TM = G.TM
        local function Gagne() return e.cl and e.cl.issue == "gagne" end
        local function AG(t, fn) A(t, function() if Gagne() then fn() end end) end
        local hS = Hs(s)
        local function Tete() return s:GetPos() + Vector(0, 0, hS * 0.80) end
        -- V4 : aspiré LENTEMENT, debout : souffle d'aspiration qui revient par vagues, il rugit, la chaîne rentre
        AG(TM.aspire, function()
            Son(s, "absorption.wav", Tete(), 100, 44, 1.0)
            Son(s, "chaines_tendues.wav", biju:GetPos() + Vector(0, 0, 150), 98, 66, 0.9)
            Son(s, "rugissement.wav", biju:GetPos() + Vector(0, 0, 150), 100, 62, 0.9)
        end)
        for j, dt in ipairs({ 1.6, 3.1, 4.6 }) do
            AG(TM.aspire + dt, function()
                Son(s, "absorption.wav", Tete(), 98, 40 + 6 * j, 0.85)
                if j < 3 then Son(s, "rugissement.wav", biju:GetPos() + Vector(0, 0, 150), 96, 56 - 4 * j, 0.6) end
            end)
        end
        AG(TM.avale, function()                                             -- tout est entré : la bouche se referme sur lui
            s:Jouer("genoux_ferme")
            Son(s, "impact_sol.wav", Tete(), 98, 48, 0.9)                   -- glouton : un coup sourd
            Son(s, "sceau_ferme.wav", Tete(), 92, 54, 0.8)
        end)
        -- V5 : ses paupières glissent et s'ouvrent en 0,32 s : grandes ouvertes AU BAM (heure annoncée 0,35 s avant)
        AG(TM.bam - 0.35, function() s:SetNWFloat("ArkGedoBam", CurTime() + 0.35) end)
        AG(TM.bam, function()                                               -- les YEUX sont grands ouverts : BAM
            Son(s, "impact_sol.wav", Tete(), 120, 40, 1.0)
            Son(s, "kekkai.wav", Tete(), 110, 58, 1.0)
            Son(s, "sceau_ferme.wav", Tete(), 104, 46, 1.0)
            util.ScreenShake(Tete(), 16, 30, 0.9, hS * 6)
        end)
        AG(TM.pof, function() Disparaitre(s) end)
        -- clash PERDU : la libération V2 joue (sv_fuinjutsu.lua) ; la statue disparaît ensuite dans son pof d'invocation
        timer.Create("ArkGedoLib" .. s:EntIndex(), 0.2, 0, function()
            if not IsValid(s) or s.arkPof then timer.Remove("ArkGedoLib" .. s:EntIndex()) return end
            local L = F_.LIB and F_.LIB[biju]
            if L and L.e == e and not s.arkLib then
                s.arkLib = true
                -- V4 : la chaîne casse, la statue RECULE (cl_gedo.lua, NW « ArkGedoRecul »), bouche qui se referme, puis son pof
                timer.Simple(F.TL.casse or 0.08, function()
                    if not IsValid(s) then return end
                    s:SetNWFloat("ArkGedoRecul", CurTime())
                    Son(s, "impact_sol.wav", Tete(), 104, 56, 1.0)
                    Son(s, "chaine_lourde.wav", Tete(), 100, 50, 0.9)
                    util.ScreenShake(Tete(), 10, 25, 0.8, hS * 6)
                end)
                timer.Simple(0.9, function() if IsValid(s) then s:Jouer("genoux_ferme") end end)
                timer.Simple(math.max(0.5, F.TL.fin - 0.6), function() Disparaitre(s) end)
            end
        end)
        timer.Simple(TM.fin + 3, function() if IsValid(s) then Disparaitre(s) end end)        -- garde-fou
    end
    local function Go()                                                     -- paumes au sol
        if not (IsValid(biju) and IsValid(s)) then return false, "statue ou bijū disparu" end
        Apparaitre(s, pos)
        timer.Simple(G.APPARITION, Demarrer)
        hook.Run("ArkFuinjutsuGedo_Paumes", lanceur, biju, s, "aspirer")      -- Arkaia : le bijū jaillit de son porteur
        return true, "sceau d'invocation"
    end
    if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.Faire then
        return ARK_MUDRAS_NV2.Faire(lanceur, "fuinjutsu", "S", Go, { signes = F_.SIGNES, lancer = AnimLanceur() })
    end
    return Go()
end

-- MODE « RECRACHER » (02/12) : biju = une entité ark_fuinjutsu_biju (déjà là : elle est cachée puis rendue), ou le CHEMIN DU MODÈLE
-- d'un bijū (on crée alors l'entité ark_fuinjutsu_biju devant le lanceur, opts.echelle, opts.distance). Elle reste en jeu après.
local function CreerBiju(lanceur, mdl, opts)
    opts = opts or {}
    local b = ents.Create("ark_fuinjutsu_biju")
    if not IsValid(b) then return end
    local y = Angle(0, lanceur:EyeAngles().y, 0)
    b:SetModeleBiju(mdl)
    b:SetEchelle(tonumber(opts.echelle) or 4)
    b:SetPos(lanceur:GetPos())
    b:SetAngles(Angle(0, y.y + 180, 0))                 -- face au lanceur : il rugit vers lui
    b:Spawn()
    local d = tonumber(opts.distance) or math.max(500, G.Hauteur(b) * G.DIST_RECR)
    local p = lanceur:GetPos() + y:Forward() * d
    local tr = util.TraceLine({ start = p + Vector(0, 0, 600), endpos = p - Vector(0, 0, 1500), mask = MASK_SOLID_BRUSHONLY })
    b:SetPos((tr.Hit and not tr.StartSolid) and tr.HitPos or p)
    b.ArkGedoCree = true
    return b
end
local function AnimRecr()                               -- Mud Wall : paumes au sol pendant le tracé du sceau, puis il se relève
    local A = F.LANCER_ANIM
    if not (A and A.segs and A.segs[1]) then return A end
    local s1 = table.Copy(A.segs[1])
    if s1.gel then s1.gel = { s1.gel[1], G.SCEAU_T.monte + 0.6 } end
    return { avance = A.avance, segs = { s1 } }
end
local function LancerRecracher(lanceur, biju, s, pos)
    local TR = G.TR
    Preparer(lanceur, biju, s, pos)                     -- statue cachée sous le sceau, à genoux, bouche fermée ; NW ArkFJ_Gedo sur le bijū
    s:SetNWEntity("ArkGedoBiju", biju)
    s:SetNWFloat("ArkGedoCine", CurTime())
    biju:SetNWEntity("ArkGedoRecr", s)                  -- client : caché, puis expulsé et reformé (cl_gedo.lua G.DessinerRecrache)
    biju:DrawShadow(false)
    -- cinématique commune dès les mudras (même message que le scellement) ; lanceur JAMAIS figé (sans entrave)
    net.Start("ArkFuinjutsuCine")
    net.WriteEntity(lanceur)
    net.WriteEntity(biju)
    net.WriteEntity(s)
    net.Broadcast()
    if F.SpectateursCine then F.SpectateursCine(biju, lanceur, CurTime() + 8 + TR.fin) end
    if F.EnregistrerAnim then F.EnregistrerAnim() end
    local parti = false
    local function Nettoyer(motif)                      -- interruption avant les paumes au sol : rien ne reste
        if parti then return end
        parti = true
        Dbg("gedo recracher : interrompu (" .. tostring(motif) .. ")")
        if IsValid(s) then G.EN[s] = nil s:Remove() end
        if IsValid(biju) then
            if biju.ArkGedoCree then biju:Remove()
            else biju:SetNWEntity("ArkGedoRecr", NULL) biju:SetNWEntity("ArkFJ_Gedo", NULL) biju:DrawShadow(true) end
        end
    end
    s.arkRecrNettoyer = Nettoyer
    timer.Simple(20, function() if not parti then Nettoyer("mudras jamais finis") end end)
    local function Go()                                 -- paumes au sol
        if not (IsValid(biju) and IsValid(s)) then return false, "statue ou bijū disparu" end
        parti = true
        s:SetNWFloat("ArkGedoYeuxOuv", CurTime())       -- les yeux sont DÉJÀ ouverts quand elle apparaît (elle contient le bijū)
        Apparaitre(s, pos)
        hook.Run("ArkFuinjutsuGedo_Paumes", lanceur, biju, s, "recracher")    -- Arkaia : le joueur qui l'incarne entre dans la statue
        local t0 = CurTime()
        local hS = Hs(s)
        local function Tete() return s:GetPos() + Vector(0, 0, hS * 0.80) end
        local H = G.Hauteur(biju)
        local function A(t, fn) timer.Simple(math.max(0, t), function() if IsValid(s) and IsValid(biju) and not s.arkPof then fn() end end) end
        Dbg(string.format("gedo : recracher (statue %d, bijū %d %s)", s:EntIndex(), biju:EntIndex(), biju:GetModel()))
        A(TR.ouvre, function()                          -- la bouche s'ouvre, le chakra violet monte
            s:Jouer("genoux_ouvre")
            Son(s, "rugissement.wav", Tete(), 100, 52, 0.9)
            Son(s, "kekkai.wav", Tete(), 96, 60, 0.8)
            util.ScreenShake(Tete(), 3, 20, 1.9, hS * 6)
        end)
        A(TR.ouvre + 1.0, function() Son(s, "absorption.wav", Tete(), 96, 38, 0.7) util.ScreenShake(Tete(), 6, 24, 1.2, hS * 6) end)
        A(TR.expulse, function()                        -- le flux jaillit de la bouche
            Son(s, "absorption.wav", Tete(), 104, 72, 1.0)
            Son(s, "impact_sol.wav", Tete(), 100, 56, 0.8)
            Son(s, "rugissement.wav", Tete(), 100, 46, 0.8)
            util.ScreenShake(Tete(), 10, 28, 2.8, hS * 6)
        end)
        A(TR.expulse + 1.2, function() Son(s, "absorption.wav", Tete(), 100, 84, 0.85) end)
        A(TR.expulse + 2.1, function() Son(s, "absorption.wav", Tete(), 98, 96, 0.7) end)
        A(TR.impact, function()                         -- atterrissage lourd
            biju:DrawShadow(true)
            Son(s, "impact_sol.wav", biju:GetPos() + Vector(0, 0, 60), 120, 42, 1.0)
            Son(s, "impact_sol.wav", biju:GetPos() + Vector(0, 0, 60), 110, 60, 0.8)
            util.ScreenShake(biju:GetPos(), 16, 30, 1.0, H * 7)
        end)
        for _, so in ipairs(F.SonsCri and F.SonsCri(biju:GetModel()) or {}) do       -- il rugit (sons du cri de la libération)
            A(TR.rugit + so[1], function() Son(biju, so[2], biju:GetPos() + Vector(0, 0, H * 0.7), so[3], so[4], so[5]) end)
        end
        A(TR.rugit, function() util.ScreenShake(biju:GetPos(), 14, 30, 1.6, H * 8) end)
        A(TR.ferme_yeux, function()                     -- les yeux de la statue se ferment (paupières V5 à l'envers)
            s:SetNWFloat("ArkGedoYeuxFerme", CurTime())
            Son(s, "sceau_ferme.wav", Tete(), 96, 52, 0.8)
        end)
        A(TR.ferme, function()                          -- la bouche se referme
            s:Jouer("genoux_ferme")
            Son(s, "impact_sol.wav", Tete(), 96, 50, 0.7)
        end)
        A(TR.pof, function() Disparaitre(s) end)
        timer.Simple(TR.fin, function()                 -- fin : le bijū est libre, il reste en jeu
            G.EN[s] = nil
            if IsValid(biju) then
                biju:SetNWEntity("ArkGedoRecr", NULL)
                biju:SetNWEntity("ArkFJ_Gedo", NULL)
                biju:DrawShadow(true)
                Dbg("gedo recracher : fini, bijū " .. biju:EntIndex() .. " libre")
                hook.Run("ArkFuinjutsuGedo_Recrache", lanceur, biju)
            end
        end)
        timer.Simple(TR.fin + 3, function() if IsValid(s) then Disparaitre(s) end end)        -- garde-fou
        return true, "sceau d'invocation (recracher)"
    end
    if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.Faire then
        return ARK_MUDRAS_NV2.Faire(lanceur, "fuinjutsu", "S", Go, { signes = F.SIGNES, lancer = AnimRecr() })
    end
    return Go()
end
hook.Add("ArkMudras_Annule", "ArkFuinjutsuGedo_Recr", function(p, st)
    if not (st and st.nature == "fuinjutsu") then return end
    for s, e in pairs(G.EN) do
        if e.lanceur == p and e.mode == "recracher" and IsValid(s) and s.arkRecrNettoyer then s.arkRecrNettoyer("mudras annules") end
        -- Arkaia (06/12) : « aspirer » coupé avant les paumes au sol : la statue cachée est retirée et le bijū rendu (son
        -- NW ArkFJ_Gedo le marquait « occupé » pour toujours : plus personne ne pouvait le viser)
        if e.lanceur == p and e.mode == "aspirer" and IsValid(s) and s:GetNWFloat("ArkGedoSceau", 0) <= 0 then
            G.EN[s] = nil
            if IsValid(e.biju) then e.biju:SetNWEntity("ArkFJ_Gedo", NULL) end
            s:Remove()
            hook.Run("ArkFuinjutsuGedo_Annule", p, e.biju, "aspirer", "mudras annules")
        end
    end
end)

function G.Lancer(lanceur, biju, mode, opts)
    if not G.Actif() then return false, "interrupteur ark_fuinjutsu_gedo a 0" end
    mode = mode or G.MODE_DEFAUT
    if not G.MODES[mode] then return false, "mode inconnu (aspirer / recracher)" end
    if not (IsValid(lanceur) and lanceur:IsPlayer() and lanceur:Alive()) then return false, "lanceur" end
    if mode == "recracher" and isstring(biju) then
        biju = CreerBiju(lanceur, biju, opts)
        if not IsValid(biju) then return false, "bijū (création)" end
        -- Arkaia (06/12) : la place du bijū rendu est contrôlée avant tout (incarnation : la forme du joueur doit y tenir)
        if opts and opts.verifier then
            local ok, m = opts.verifier(biju)
            if not ok then biju:Remove() return false, m end
        end
    end
    if not IsValid(biju) or biju == lanceur then return false, "bijū" end
    local pos, ang, ech = G.Placement(biju, lanceur)
    local s = G.Invoquer(pos, ang, ech, mode)
    if not IsValid(s) then return false, "statue" end
    G.EN[s] = { lanceur = lanceur, biju = biju, mode = mode, t0 = CurTime() }
    G.OuvrirVue(s, biju, lanceur)                       -- Arkaia (06/12) : tout le monde la reçoit et l'entend (G.VUES)
    hook.Run("ArkFuinjutsuGedo_Debut", lanceur, biju, s, mode)
    if mode == "aspirer" then
        local ok, m = LancerAspirer(lanceur, biju, s, pos)
        if not ok then s:Remove() G.EN[s] = nil end
        return ok, m
    end
    -- 02/12 « recracher » V1 : la statue rend le bijū (LancerRecracher)
    local ok, m = LancerRecracher(lanceur, biju, s, pos)
    if not ok then
        if s.arkRecrNettoyer then s.arkRecrNettoyer(m) else s:Remove() G.EN[s] = nil end
    end
    return ok, m
end

-- essai (admin, interrupteur actif) : ark_fuinjutsu_gedo_essai [aspirer|recracher] -> sur le bijū d'essai le plus proche ;
-- ark_fuinjutsu_gedo_essai recracher <modèle> [échelle] -> le bijū est créé et rendu par la statue
concommand.Add("ark_fuinjutsu_gedo_essai", function(ply, _, args)
    if not F.COMMANDES_BANC then return end                             -- Arkaia : essai du banc seulement
    if IsValid(ply) and not (ply:IsSuperAdmin() or game.SinglePlayer()) then return end
    if not IsValid(ply) then return end
    local biju, d = nil, math.huge
    for _, b in ipairs(ents.FindByClass("ark_fuinjutsu_biju")) do
        local x = b:GetPos():Distance(ply:GetPos())
        if x < d then biju, d = b, x end
    end
    if args[1] == "recracher" and args[2] then biju = args[2] end      -- recracher <modèle> : le bijū est créé devant le lanceur
    local ok, m = G.Lancer(ply, biju, args[1], { echelle = tonumber(args[3]) })
    ply:ChatPrint("Gedō Mazō : " .. tostring(ok) .. " " .. tostring(m))
end)

