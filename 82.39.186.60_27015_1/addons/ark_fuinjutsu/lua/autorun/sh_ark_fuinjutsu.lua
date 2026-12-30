-- oink.industries
-- lua source: addons/ark_fuinjutsu/lua/autorun/sh_ark_fuinjutsu.lua
-- ark_fuinjutsu (29/11/2026) : FUINJUTSU « scellement d'un bijū » (Arkaïa, local, rien pour les joueurs tant que l'interrupteur vaut 0).
-- Demande de Toshi : l'âme de chakra du bijū sort de sa gueule et entre dans le VENTRE de l'hôte, où le sceau Hakke Fūin s'allume
-- (« comme Naruto ») ; « s'adapte à tous les bijū » ; base Saiken. 29/11 ~10 h 50 : « part pas sur des tori ... par sur des chaine
-- de chakra » -> le bijū est tenu au sol par les CHAÎNES DE SCELLEMENT ADAMANTINES (Kongō Fūsa de Kushina).
-- Formes recopiées du jeu (mode aventure, rkyubod2 : chaînes de Kushina sur Kurama) : maillon octogonal 15 x 20 cm,
-- 4 cm d'épaisseur, trou 7,5 x 12 cm, arête intérieure, pas 0,8 x largeur, un maillon sur deux tourné de 90° ; pointe de lance
-- « chainyari » ; matière crème cernée d'orange (rkyuchain01 / rkyuchain03 / rkyu_falloff00). Plan : D:\ss_fuinjutsu\PLAN_FUINJUTSU.md.
--
-- Déroulé (s après le lancement, une fois les mudras faits ; le lanceur n'est JAMAIS figé, seul le bijū est cloué) : voir F.T.
-- API serveur : ARK_FUINJUTSU.Lancer(lanceur, biju, hote) -> ok, motif. biju = n'importe quelle entité dont le modèle est un bijū
--   (entité d'essai ark_fuinjutsu_biju, PNJ, joueur en forme complète...) ; hote = joueur (ou entité) qui reçoit le sceau.
--   Hooks : ArkFuinjutsu_Debut(lanceur, biju, hote), ArkFuinjutsu_Scelle(lanceur, biju, hote) (fin : les kits retirent leur forme).
-- Adaptation à tous les bijū : rien de propre à Saiken ; points d'accroche, rayons des spires, gueule et taille de l'âme lus sur le
--   modèle (hitbox des os, noms d'os courants, sinon boîte englobante) ; couleur de chakra par bijū : F.COULEURS (défaut turquoise).
--
-- RACCORDEMENT ARKAIA (05/12/2026). Le rendu (chaines, ame, sceau, statue, cinematique, sons) n'est pas touche. Retouches,
-- toutes marquees « Arkaia » :
--   · ark_fuinjutsu/sv_arkaia.lua (serveur) : deux techniques de la barre (sub_fuinjutsu_scellement, sub_fuinjutsu_gedo), choix
--     du bijū et de l'hote, heritage du bijū donne a l'hote (ark_heritages), registre des bijū en base (ark_bijus) ;
--   · interrupteurs a 1 par defaut : l'acces passe par l'arbre (techniques reservees, donnees par le staff) ; les remettre a 0
--     coupe tout, comme avant ;
--   · cinematique : rayon 4000 u autour du bijū (0 = tout le serveur figeait toute la map pendant ~37 s) ;
--   · degats de l'onde de liberation par F.Degats (CombatDamage quand l'attaquant est un joueur) ;
--   · commandes d'essai coupees (F.COMMANDES_BANC, vrai seulement au banc).
AddCSLuaFile()
ARK_FUINJUTSU = ARK_FUINJUTSU or {}
local F = ARK_FUINJUTSU

F.CV = CreateConVar("ark_fuinjutsu_scellement", "1", { FCVAR_REPLICATED, FCVAR_NOTIFY },          -- Arkaia : 1 (voir l'en-tete)
    "Fuinjutsu : scellement d'un bijū (0 = coupé, 1 = actif)")
function F.Actif() return F.CV:GetBool() end
-- banc d'essai seulement : démarre le scellement directement à t secondes (0 = normal)
if SERVER then F.CV_DEBUT = CreateConVar("ark_fuinjutsu_banc_debut", "0", FCVAR_NONE, "Fuinjutsu (banc) : départ du scellement à t s") end

-- minutage (s depuis le lancement)
F.T = {
    sol = 0.00,         -- 29/11 : le sceau au sol se trace depuis le lanceur (0,9 s) ; les chaînes en sortent ensuite
    chaines = 0.55,     -- 1re chaîne qui jaillit du sol
    ecart = 0.08,       -- décalage entre deux chaînes
    vol = 1.50,         -- durée du trajet d'une pointe (jaillit, file, s'enroule, se plante)
    resiste = 2.85,     -- V6 : chaînes plantées, le bijū résiste (se cabre, tire, rugit, les chaînes tremblent)
    tension = 3.80,     -- les chaînes se tendent d'un coup et l'arrachent vers le sol
    impact = 4.40,      -- il s'écrase à plat ventre sur le sceau (impact, poussière, onde, secousse, le sceau flambe)
    plaque = 4.46,
    calme = 9.44,       -- V7 : après 1,8 s d'agitation forte il se calme un instant
    -- 29/11 soir (Toshi) : CLASH lanceur / bijū en salves (F.SALVES) au lieu de la longue attente ; puis l'âme va TOUT DROIT au ventre
    gueule = 9.60,      -- la gueule s'ouvre de force
    ame = 9.80,         -- 1re salve : le chakra est arraché de la gueule
    ame_sort = 9.95,
    ame_vol = 18.35,     -- (énergie du flot) : le ruban touche le ventre à la fin de la dernière salve
    soumis = 18.35,      -- dernière salve gagnée : il ne résiste plus
    aspire = 18.50,      -- le ruban est aspiré dans le ventre, la tête sort de la gueule et arrive en dernier
    entree = 20.25,     -- la tête entre dans le ventre (flash)
    sceau = 20.35,      -- le sceau se dessine trait par trait
    sceau_fin = 22.25,  -- V5 : tracé en 1,9 s, filmé en gros plan
    encre = 22.75,      -- la lueur retombe : encre noire
    encre_tient = 4.00,  -- encre pleine (s) puis effacement lent
    encre_efface = 10.00,
    -- V3 (30/11, Toshi : « on peut le transformer en statue et il part en poussiere ? ») : le corps vidé devient STATUE puis poussière
    petrif = 23.85,     -- V4 (« petit a petit ») : la pierre gagne le corps en 3 s, front net de la gueule vers les queues ; V5 : +1,2 s
    petrif_fin = 26.85,
    retrait = 27.05,    -- V4c (« les chaine doivent ce retirer ») : les chaînes se rétractent dans le sceau (treuil), pointe en dernier
    retrait_fin = 29.65,
    chaines_fin = 29.65, -- fin des chaînes (rétractées)
    fissure = 26.85,    -- pause : statue immobile, les fissures dorées s'allument lentement
    effondre = 29.15,   -- les morceaux tombent un par un, puis de plus en plus, des bouts des queues vers la tête
    effondre_fin = 35.15,
    efface_biju = 29.15, -- (ancien fondu en chakra : remplacé par la statue)
    biju_fin = 35.25,
    fin = 36.65,        -- V5b : encre visible avant la pierre ; chaînes rétractées PUIS effritement
}
-- CLASH JOUABLE (30/11, Toshi : « ce qui manquerait, c'est du coup le clash. Donc faire une possibilité qu'il puisse se libérer ») :
-- duel de MARTELAGE façon Naruto Storm en 3 salves. Pendant chaque salve (fenêtre deb -> fin, 2,2 s) le lanceur martèle CLIC GAUCHE
-- pour arracher l'âme ; le bijū résiste : joueur en forme = il martèle aussi CLIC GAUCHE, PNJ = cadence ark_fuinjutsu_clash_pnj.
-- Le serveur compte les appuis (une transition du bouton, 15 par seconde au plus). Plus d'appuis = salve gagnée. 2 salves sur 3 :
--   lanceur -> l'âme est arrachée jusqu'au ventre (suite inchangée : sceau, statue, poussière) ;
--   bijū    -> LIBÉRATION (F.TL) : il se redresse, les chaînes cassent une à une, le sceau au sol éclate, onde de choc.
-- Salve gagnée par le lanceur : l'âme est tirée plus loin (F.CLASH.niv). Par le bijū : l'âme est ravalée, UNE chaîne casse, il se cabre.
-- Si le lanceur mène 2-0, la 3e salve est un arrachage sans duel (« auto »).
F.SALVES = {
    { deb = 9.80, fin = 12.00 },
    { deb = 12.80, fin = 15.00 },
    { deb = 15.80, fin = 18.00 },
}
F.CLASH = {
    reso = 0.60,          -- résolution d'une salve (l'âme tirée plus loin / ravalée, la chaîne qui casse)
    niv = { 0.40, 0.72 }, -- avant du ruban (part du trajet bouche -> ventre) après 1 puis 2 salves gagnées par le lanceur
    cadence_max = 15,     -- appuis valides par seconde au plus (anti-triche), rafale de 3
    rafale = 3,
    envoi = 0.10,         -- état du duel envoyé aux clients toutes les 0,1 s pendant une salve
}
-- LIBÉRATION (s après la décision) : rugit et se redresse de force, l'âme ravalée d'un coup, chaînes qui cassent une à une (le
-- maillon éclate, les deux moitiés fouettent, retombent et se dissolvent en or), sceau au sol fissuré puis éclaté, onde de choc
-- (lanceur projeté, hôte qui recule), debout, rugit, libre.
-- V2 (Toshi : « faut qu'il se libère d'un coup, il fait tout péter ») : tout casse en 0,3 s, puis le cri enchaîne
F.TL = { ravale = 0.20, casse = 0.08, ecart = 0.012, fissure = 0.00, eclate = 0.14, debout = 0.55, fin = 4.60,
         tourne = 0.30, tourne_d = 0.30,  -- (PNJ) il se tourne vers le lanceur
         cri = 0.70,                       -- 30/11 (Toshi : « faut vraiment que le bijou crie ») : le CRI, ondes de choc de la gueule
         ondes = 5, ecart_onde = 0.15,     -- 5 vagues successives
         cone = 30,                        -- (ancien cône, remplacé par l'onde à 360° : F.ONDES_CRI)
         vie_onde = 1.5 }
-- vitesse des ondes du cri (u/s) : proportionnelle à la taille du bijū ; le serveur s'en sert pour projeter le lanceur à l'arrivée
function F.VitesseOnde(H) return math.max(900, (H or 600) * 1.4) end      -- 360° : l'anneau du sol atteint les gens
-- SONS DU CRI par bijū (conv SFX, 30/11 : _travail\sons_rugissement\BILAN.md) : 3 vraies variantes de 3,2 s, mono pour le jeu (stéréo
-- pour le montage), attaque à 0,01 s, l'onde de choc déjà dans le son (+12 / +30 ms) ; jouées à 100, SANS changement de hauteur, le son
-- le plus fort de la technique. { décalage depuis F.TL.cri, fichier, niveau, hauteur, volume } ; variante choisie d'après le modèle.
F.CRI_SONS = {
    { motifs = { "saiken", "rokubi" }, sons = { { 0.04, "bijuu_rugissement_saiken.wav", 115, 100, 1.0 } } },
    { motifs = { "matatabi", "nibi", "chat", "neko", "cat" }, sons = { { 0.04, "bijuu_rugissement_felin.wav", 115, 100, 1.0 } } },
    defaut = { { 0.04, "bijuu_rugissement_lourd.wav", 115, 100, 1.0 } },
}
function F.SonsCri(mdl)
    mdl = string.lower(tostring(mdl or ""))
    for _, v in ipairs(F.CRI_SONS) do
        for _, m in ipairs(v.motifs) do if string.find(mdl, m, 1, true) then return v.sons end end
    end
    return F.CRI_SONS.defaut
end
F.CV_PNJ = CreateConVar("ark_fuinjutsu_clash_pnj", "7", FCVAR_ARCHIVE, "Fuinjutsu : cadence de résistance d'un bijū PNJ au clash (appuis/s)")
-- CINÉMATIQUE COMMUNE (30/11, Toshi : « ce sera une cinématique que tout le monde aura sur son écran ») : la même caméra pour tous
F.CV_CINE = CreateConVar("ark_fuinjutsu_cine", "1", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Fuinjutsu : cinématique sur l'écran des joueurs (0 = coupée)")
F.CV_CINE_RAYON = CreateConVar("ark_fuinjutsu_cine_rayon", "4000", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED),   -- Arkaia : 4000 (kit : 0)
    "Fuinjutsu : rayon (u) des joueurs qui voient la cinématique autour du bijū (0 = tout le serveur)")
-- Arkaia (06/12, Slayn : « lorsqu'il est lancé, il y a tout le monde qui doit avoir un fade de son écran, puis ... une cinématique
-- pendant qu'il aspire ») : la statue Gedō a SON rayon, tout le serveur par défaut (sauf les joueurs en duel, monde séparé)
F.CV_CINE_RAYON_GEDO = CreateConVar("ark_fuinjutsu_gedo_cine_rayon", "0", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED),
    "Fuinjutsu : rayon (u) des joueurs qui voient la cinématique de la statue Gedō (0 = tout le serveur, sauf les duels)")
F.CV_CINE_BLOQUE = CreateConVar("ark_fuinjutsu_cine_bloque", "1", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED),
    "Fuinjutsu : les spectateurs de la cinématique ne bougent pas et n'attaquent pas (0 = libres)")
F.CV_DEGATS = CreateConVar("ark_fuinjutsu_liberation_degats", "10", FCVAR_ARCHIVE,
    "Fuinjutsu : dégâts de l'onde de choc de la libération sur le lanceur et l'hôte (PROVISOIRE, faible)")
if SERVER then          -- banc d'essai seulement (0 par défaut : sans effet en jeu)
    F.CV_BANC_ISSUE = CreateConVar("ark_fuinjutsu_banc_issue", "0", FCVAR_NONE,
        "Fuinjutsu (banc) : gagnant forcé des salves : gagne (= LBL), perdu (= LBB) ou motif de L / B ; 0 = duel normal")
    F.CV_BANC_APPUIS = CreateConVar("ark_fuinjutsu_banc_appuis", "0", FCVAR_NONE,
        "Fuinjutsu (banc) : appuis/s simulés du lanceur (un nombre ou un par salve : 11,5,5) ; 0 = auto avec banc_issue, sinon rien")
end
-- état du clash à t (pur : sert de repli et de cible) : avant (0..1, bout du ruban), tension (lanceur qui tire), resiste (bijū qui
-- résiste), salve en cours, vitesse de rapprochement (1/s). cl = { res = { "L" / "B" par salve }, p = rapport lanceur 0..1 }
local function Lis(k) k = math.Clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function Sor(k) k = math.Clamp(k, 0, 1) return 1 - (1 - k) ^ 3 end
function F.ClashCible(t, cl)
    local S, C = F.SALVES, F.CLASH
    cl = cl or {}
    local R, p = cl.res or {}, cl.p or 0.62
    if t < S[1].deb then return 0, 0, 0, 0, 5 end
    local kL, f = 0, 0
    for i, s in ipairs(S) do
        if t < s.deb then return f, 0.20, 0.12, i - 1, 3 end            -- entre deux salves : il tient
        local r = R[i]
        local auto = kL >= 2
        if t < s.fin or not r then                                       -- fenêtre de martelage (ou résultat pas encore reçu)
            local k = math.Clamp((t - s.deb) / (s.fin - s.deb), 0, 1)
            if auto then                                                 -- 2-0 : arrachage sans duel jusqu'au bord du ventre
                return f + (0.93 - f) * Sor(k), 0.85, 0.15, i, 3
            end
            local cible = (kL >= 1 and 0.86 or C.niv[1] + 0.06)
            local pull = math.Clamp((p - 0.32) / 0.42, 0, 1)
            local rec = math.Clamp((0.44 - p) / 0.30, 0, 1)
            local av = f + (cible - f) * pull - math.min(f, 0.22) * rec
            av = f + (av - f) * Lis((t - s.deb) / 0.35)
            if i == 1 then av = math.max(av, 0.05 * Lis((t - s.deb) / 0.25)) else av = math.max(av, 0.04) end
            return av, 0.45 + 0.55 * p, 0.12 + 0.88 * (1 - p) ^ 1.2, i, 4
        end
        local u = t - s.fin
        if r == "L" then
            kL = kL + 1
            local niv = (kL >= 2 and i == #S) and 1 or C.niv[math.min(kL, #C.niv)]
            if u < C.reso then
                return niv, 1 - Lis((u - 0.2) / 0.4) * 0.8, 0.35 * (1 - Lis(u / C.reso)), i, (niv >= 1 and 7 or 4.5)
            end
            f = niv
        else
            if u < C.reso then return 0.05, 0.25, 1, i, 9 end
            f = 0.05
        end
    end
    return (kL >= 2 and 1 or f), 0.15, 0.10, #S, 5
end
-- avant, arrière (la tête : 0 = encore dans la gueule), tension, résistance, salve, rapport (0..1), cabré (0..1 : salve perdue)
-- a = état client du scellement (a.cl lissé chaque image par cl_fuinjutsu.lua, a.lib = libération) ; sans a : valeurs cibles
function F.Clash(t, a)
    local T = F.T
    local cl = a and a.cl
    local av, tens, res, sv
    if cl and cl.av then av, tens, res, sv = cl.av, cl.tens or 0, cl.resi or 0, cl.sv or 0
    else av, tens, res, sv = F.ClashCible(t, cl) end
    local p = cl and cl.p or 0.5
    local cab = 0
    for i, s in ipairs(F.SALVES) do                                      -- il se cabre quand il gagne une salve
        if cl and cl.res and cl.res[i] == "B" then
            local u = t - s.fin
            if u > -0.05 and u < 1.4 then cab = math.max(cab, Lis((u + 0.05) / 0.18) * (1 - Lis((u - 0.45) / 0.9))) end
        end
    end
    local lib = a and a.lib
    if lib then                                                          -- LIBÉRATION : le ruban claque et il est ravalé d'un coup
        local tl = t - lib.t
        local TL = F.TL
        av = (lib.av0 or av) * (1 - math.Clamp(tl / TL.ravale, 0, 1) ^ 1.7)
        tens = tl < TL.eclate and 1 or 0
        res = tl < TL.eclate and (0.7 + 0.5 * (1 - Lis(tl / 0.6))) or 0
        return av, 0, tens, res, sv, p, 0
    end
    local ar = Lis((t - T.aspire) / (T.entree - T.aspire)) ^ 1.15
    if t >= T.aspire then av = 1 end
    return av, ar, tens, res, sv, p, cab
end
-- issue (crochets, serveur) : au début de chaque salve hook.Run("ArkFuinjutsu_Salve", lanceur, biju, hote, i, n) ; à la FIN de chaque
-- salve hook.Run("ArkFuinjutsu_IssueClash", lanceur, biju, hote, etat) avec etat.clash = { salve, gagnant ("lanceur" / "biju"),
-- score = { lanceur, biju }, appuis = { lanceur, biju }, issue (nil tant que rien n'est joué) } : une réponse « perdu » ou « gagne »
-- d'un autre addon FORCE l'issue (perdu -> libération tout de suite ; gagne -> l'âme sera arrachée). Libération :
-- hook.Run("ArkFuinjutsu_Libere", lanceur, biju, hote).
F.SALVE_DECISIVE = #F.SALVES
-- appuis CLIC GAUCHE pendant une salve (lanceur et bijū joueur) : le bouton ne va pas à l'arme ; le serveur compte les transitions
-- (sv_fuinjutsu.lua : F.Appui)
--
-- 06/12/2026 nuit, Slayn : « corriger le QTE, qui ne fonctionne pas ». CÔTÉ CLIENT, StartCommand modifie la commande AVANT son envoi
-- (même diagnostic que l'invocation pilotable de l'Ermite le 29/10, ArkInv_Clics). Le `RemoveKey(IN_ATTACK)` client effaçait donc
-- chaque clic pour le serveur : F.Appui ne comptait jamais rien, le bijū PNJ gagnait toutes les salves et se libérait. Le banc ne
-- le voyait pas (appuis simulés côté serveur, ark_fuinjutsu_banc_appuis). Parade de l'Ermite : le client DÉPLACE le clic dans
-- IN_BULLRUSH (touche inutilisée, l'arme ne la voit pas) ; le serveur lit l'un ou l'autre, puis efface les deux.
local CLIC, RELAIS = IN_ATTACK, IN_BULLRUSH
local CLIC_TOUS = bit.bor(CLIC, RELAIS)
local function LireClic(cmd) return bit.band(cmd:GetButtons(), CLIC_TOUS) ~= 0 end
local function Relayer(cmd, bas)
    local b = bit.band(cmd:GetButtons(), bit.bnot(CLIC_TOUS))
    if CLIENT and bas then b = bit.bor(b, RELAIS) end                 -- client : le clic voyage dans le relais
    cmd:SetButtons(b)                                                   -- serveur : plus rien, l'arme ne frappe pas
end
F.LireClicClash, F.RelayerClicClash = LireClic, Relayer
-- 14/12 (Toshi : « pendant l'anim tu dois désactiver les M1 de tout le monde ») : ClearButtons ne suffisait pas, le coup de poing
-- de classe, le dash et le double saut passent par leurs propres messages (cl_melee / sv_melee / dash / saut) et ne lisent que
-- Ark_CorpsInerte. Il est tenu 0,3 s au-delà de chaque commande : relâché seul dès que la cinématique s'arrête.
local function Inerte(ply)
    local f = CurTime() + 0.3
    if (ply.Ark_CorpsInerte or 0) < f then ply.Ark_CorpsInerte = f end
end
-- serveur : bijū joueur, ou lanceur / hôte d'un scellement, d'une libération ou d'une statue EN COURS (même lecture que
-- sv_ark_golem_unique.lua FuinjutsuEnCours : un ArkFJ_Fige resté après un échec ne bloque rien)
local function Participe(ply)
    local EN = F.EN
    if not EN then return false end
    if EN[ply] then return true end
    -- 19/12/2026 : rien en cours (scellements, liberations, statues) = aucune boucle ci-dessous ne peut repondre vrai ;
    -- on sort avant de relire ArkFJ_Fige, comme avant pour ce joueur
    local G0 = F.GEDO and F.GEDO.EN
    if next(EN) == nil and (not F.LIB or next(F.LIB) == nil) and (not G0 or next(G0) == nil) then return false end
    if (ply.ArkFJ_Fige or 0) <= CurTime() then return false end
    for _, e in pairs(EN) do if istable(e) and (e.ply == ply or e.hote == ply) then return true end end
    if F.LIB then
        for _, L in pairs(F.LIB) do if istable(L) and istable(L.e) and (L.e.ply == ply or L.e.hote == ply) then return true end end
    end
    local G = F.GEDO and F.GEDO.EN
    if G then for _, g in pairs(G) do if istable(g) and g.lanceur == ply then return true end end end
    return false
end
-- dans la cinématique : spectateur, joueur retenu par la statue, et côté serveur le lanceur, l'hôte et le bijū joueur
local function DansCine(ply)
    if ply:GetNWBool("ArkFJ_Retenu", false) then return true end
    if ply:GetNWFloat("ArkFJ_Cine", 0) > CurTime() and F.CV_CINE_BLOQUE:GetBool() then return true end
    return SERVER and Participe(ply) or false
end
F.DansCine = DansCine
if SERVER then          -- ni technique pendant la cinématique (barre de combat : hook CanPlayerUseJutsu)
    hook.Add("CanPlayerUseJutsu", "ArkFuinjutsu_Cine", function(ply)
        if IsValid(ply) and DansCine(ply) then return false end
    end)
end
-- 19/12/2026 (b), serveur : NWJ = les joueurs dont ArkFJ_Clash, ArkFJ_Retenu ou ArkFJ_Cine peut etre actif. Pose AVANT
-- chaque ecriture d'une valeur active (sv_fuinjutsu.lua : salve, spectateurs ; sv_arkaia.lua : Retenir), retire dans le
-- crochet ci-dessous quand les trois sont eteints (une heure passee ne revient pas sans nouvelle ecriture). Hors de NWJ,
-- les trois lectures valaient faux : il ne reste que Participe. Amorce : tous les joueurs (retires a leur 1re commande).
local NWJ
if SERVER then
    NWJ = F._nwj or setmetatable({}, { __mode = "k" })
    F._nwj = NWJ
    for _, p in player.Iterator() do NWJ[p] = true end
end
-- 19/12/2026 : ce crochet relisait Retenu et Cine jusqu'a trois fois par commande, et Participe deux fois (DansCine en
-- tete, les deux tests du milieu, puis DansCine hors salve). Lus une fois chacun : entre ces lectures, seul
-- Ark_CorpsInerte est ecrit. retenu, cine et participe valent les trois termes de DansCine, dans son ordre.
hook.Add("StartCommand", "ArkFuinjutsu_Clash", function(ply, cmd)
    if SERVER and not NWJ[ply] then
        if Participe(ply) then
            Inerte(ply)
            cmd:SetButtons(bit.band(cmd:GetButtons(), bit.bnot(bit.bor(CLIC_TOUS, IN_ATTACK2))))
        end
        return
    end
    local now = CurTime()
    local finClash = ply:GetNWFloat("ArkFJ_Clash", 0)
    local clash = finClash > now
    local retenu = ply:GetNWBool("ArkFJ_Retenu", false)
    local finCine = not retenu and ply:GetNWFloat("ArkFJ_Cine", 0) or 0
    local cine = not retenu and finCine > now and F.CV_CINE_BLOQUE:GetBool()
    if SERVER and not clash and not retenu and finCine <= now then NWJ[ply] = nil end
    local participe = not retenu and not cine and SERVER and Participe(ply)
    if retenu or cine or participe then Inerte(ply) end
    -- pendant une salve le clic appartient au clash : pas de coup de poing de classe ni de dash (cl_melee / sv_melee / dash)
    if clash and (ply.Ark_CorpsInerte or 0) < finClash then ply.Ark_CorpsInerte = finClash end
    -- Arkaia (06/12) : joueur RETENU par la statue Gedō (porteur dont elle arrache le bijū, joueur qu'elle va recracher en
    -- bijū) : ni déplacement, ni arme, ni saut ; seuls ses appuis du clash comptent (le porteur résiste)
    if retenu then
        local bas = clash and LireClic(cmd)
        if clash and SERVER and F.Appui then F.Appui(ply, bas) end
        cmd:ClearMovement()
        cmd:ClearButtons()
        if CLIENT and bas then cmd:SetButtons(RELAIS) end             -- 06/12 nuit : son appui doit arriver au serveur
        return
    end
    -- spectateurs de la cinématique : ni déplacement ni attaque (le lanceur et le bijū joueur ne sont pas concernés)
    if cine then
        cmd:ClearMovement()
        cmd:ClearButtons()
        return
    end
    if not clash then
        -- hors salve, le lanceur, l'hôte et le bijū joueur ne frappent pas non plus avec leur arme ou leur forme
        if participe then cmd:SetButtons(bit.band(cmd:GetButtons(), bit.bnot(bit.bor(CLIC_TOUS, IN_ATTACK2)))) end
        return
    end
    local bas = LireClic(cmd)
    if SERVER and F.Appui then F.Appui(ply, bas) end
    Relayer(cmd, bas)
end)
-- mudras (ARK_MUDRAS_NV2.Faire) : 6 signes de scellement puis paumes au sol (les chaînes jaillissent quand les mains touchent le sol)
F.SIGNES = { "serpent", "cochon", "chevre", "lievre", "chien", "rat" }
-- 29/11 technique RP : le lanceur reste paumes au sol (pose tenue) pendant tout le scellement, il ne bouge pas
-- 29/11 soir (Toshi : « faut faire une animation ») : anim « Mud Wall » (modèle d'anims à nous, models/ark_fuinjutsu/
-- lanceur_fj.mdl, outils\construire_lanceur_fj.py) : il lève les deux bras, puis PLAQUE LES DEUX PAUMES au sol en 0,08 s (1,20 s de
-- l'anim = lancement : le sceau au sol apparaît), accroupi tête basse ; pose tenue à 1,60 s pendant tout le scellement (+ couche
-- d'effort et poussée : cl_anim_lanceur.lua), puis la fin de l'anim le relève (2,20 -> 2,96 s). Départ à 0,30 s (saute la garde).
-- b13 (uchihaflame) refusée au visionnage : une seule paume au sol, l'autre bras levé en l'air.
-- Entrée ajoutée à la volée dans les tables d'ARK_MUDRAS_NV2 (aucun fichier de D:\ss_mudras modifié).
F.ANIM_LANCEUR = { cle = "fj_mudwall", seq = "ark_fj_mudwall", mdl = "models/ark_fuinjutsu/lanceur_fj.mdl", duree = 2.96, sortie = 1.20,
                   zk = "Defend_CustomMan_Ninjutsu_MudWall" }
F.LANCER_ANIM = { avance = 0.0, segs = { { a = "fj_mudwall", de = 0.70, gel = { 1.60, F.T.fin - 1.30 } } } }   -- 30/11 : bras levés plus courts
-- V4 : anims de l'HÔTE (« Restrict » = bras écartés, retenu ; « Stagger Belly » = coup au ventre, plié, se redresse)
F.ANIM_HOTE = { retenu = { seq = "ark_fj_h_restrict", duree = 2.36 }, plie = { seq = "ark_fj_h_stagger", duree = 2.40 } }
-- 30/11 LIBÉRATION : le lanceur est PROJETÉ en arrière (« OneHitDown_Long » : frappé, cambré, retombe sur le dos) puis se relève
-- (« GetUp ») ; mêmes modèle et squelette (outils\construire_lanceur_fj.py)
F.ANIM_LIB = { ejecte = { seq = "ark_fj_l_ejecte", duree = 1.92 }, releve = { seq = "ark_fj_l_releve", duree = 0.72 } }
function F.EnregistrerAnim()
    local M = ARK_MUDRAS_NV2
    if not (M and M.LANCERS and M.ANIMS) then return false end
    local A = F.ANIM_LANCEUR
    if not M.LANCERS[A.cle] then M.LANCERS[A.cle] = { seq = A.seq, duree = A.duree, sortie = A.sortie, zk = A.zk } end
    if not M.ANIMS[A.seq] then M.ANIMS[A.seq] = { mdl = A.mdl, duree = A.duree } end
    for _, h in pairs(F.ANIM_HOTE) do
        if not M.ANIMS[h.seq] then M.ANIMS[h.seq] = { mdl = A.mdl, duree = h.duree } end
    end
    for _, h in pairs(F.ANIM_LIB or {}) do
        if not M.ANIMS[h.seq] then M.ANIMS[h.seq] = { mdl = A.mdl, duree = h.duree } end
    end
    return true
end
util.PrecacheModel(F.ANIM_LANCEUR.mdl)
-- 30/11 : JAMAIS F.EnregistrerAnim directement comme hook : il renvoie true/false, et un hook qui renvoie une valeur ARRÊTE la chaîne
-- (les autres InitPostEntity ne tournaient plus : le client du banc n'entrait jamais « en jeu », bancs b14 à b19 perdus)
hook.Add("Initialize", "ArkFuinjutsu_Anim", function() F.EnregistrerAnim() end)
hook.Add("InitPostEntity", "ArkFuinjutsu_Anim", function() F.EnregistrerAnim() end)
timer.Simple(0, function() F.EnregistrerAnim() end)

-- couleur de chakra de l'âme par bijū (motif cherché dans le chemin du modèle) ; défaut bleu-turquoise
F.COULEURS = {
    { "shukaku", Color(236, 196, 104) }, { "ichibi", Color(236, 196, 104) },
    { "matatabi", Color(80, 150, 255) }, { "nibi", Color(80, 150, 255) },
    { "isobu", Color(110, 225, 205) }, { "sanbi", Color(110, 225, 205) },
    { "songoku", Color(255, 120, 60) }, { "yonbi", Color(255, 120, 60) },
    { "kokuo", Color(225, 236, 255) }, { "gobi", Color(225, 236, 255) },
    { "saiken", Color(96, 214, 255) }, { "rokubi", Color(96, 214, 255) },
    { "chomei", Color(150, 255, 130) }, { "nanabi", Color(150, 255, 130) },
    { "gyuki", Color(186, 130, 255) }, { "hachibi", Color(186, 130, 255) },
    { "kurama", Color(255, 128, 48) }, { "kyubi", Color(255, 128, 48) }, { "kyuubi", Color(255, 128, 48) },
}
F.COULEUR_DEFAUT = Color(90, 222, 232)
function F.CouleurModele(mdl)
    mdl = string.lower(tostring(mdl or ""))
    for _, c in ipairs(F.COULEURS) do
        if string.find(mdl, c[1], 1, true) then return c[2] end
    end
    return F.COULEUR_DEFAUT
end
-- chaînes : crème doré, bord orange (Storm), halo doré
F.CHAINE = { haut = Color(255, 242, 190), bas = Color(248, 205, 118), bord = Color(238, 152, 64), trait = Color(118, 44, 10),
             halo = Color(255, 244, 160) }     -- V5c : halo jaune-or PÂLE (réf. 2)

-- sons (sound/ark_fuinjutsu/) : instant, fichier, lieu, niveau, hauteur, volume
F.DOS_SONS = "ark_fuinjutsu/"
F.SONS = {
    -- le sceau au sol s'allume sous les paumes du lanceur et se trace jusqu'au bijū
    { 0.00, "kekkai.wav", "lanceur", 92, 92, 0.9 }, { 0.05, "sceau_ferme.wav", "lanceur", 90, 110, 0.8 },
    -- jaillissement : un claquement par chaîne (hauteurs variées), départ lourd
    { 0.55, "chaine_lourde.wav", "sol", 96, 104, 1.0 },
    { 0.57, "chaine_tir.wav", "sol", 90, 100, 0.75 }, { 0.65, "chaine_tir.wav", "sol", 88, 112, 0.6 },
    { 0.73, "chaine_tir.wav", "sol", 88, 94, 0.6 }, { 0.81, "chaine_tir.wav", "sol", 88, 120, 0.55 },
    { 0.89, "chaine_tir.wav", "sol", 88, 106, 0.55 }, { 1.00, "chaine_lourde.wav", "corps", 92, 96, 0.7 },
    { 1.15, "chaines_tendues.wav", "corps", 95, 104, 0.8 },
    -- plantage de l'autre côté
    { 2.00, "chaine_tir.wav", "sol", 90, 82, 0.7 }, { 2.17, "chaine_tir.wav", "sol", 90, 78, 0.6 },
    -- V6 : il résiste (rugit, tire), les chaînes tremblent
    { 2.92, "rugissement.wav", "corps", 100, 92, 1.0 },
    { 3.05, "chaine_lourde.wav", "corps", 92, 88, 0.6 }, { 3.40, "chaine_lourde.wav", "corps", 92, 80, 0.6 },
    -- tension : d'un coup, les chaînes l'arrachent vers le sol
    { 3.80, "chaine_lourde.wav", "corps", 98, 78, 1.0 },
    { 3.82, "chaine_lourde.wav", "sol", 96, 70, 0.9 },
    { 3.84, "chaines_tendues.wav", "corps", 98, 90, 0.9 },
    -- impact : il s'écrase à plat ventre sur le sceau
    { 4.40, "impact_sol.wav", "corps", 100, 92, 1.0 },
    { 4.40, "impact_sol.wav", "corps", 100, 66, 1.0 },
    { 4.42, "sceau_ferme.wav", "sol", 96, 80, 0.8 },
    { 4.55, "chaine_tir.wav", "corps", 90, 70, 0.5 },
    { 4.72, "rugissement.wav", "corps", 96, 72, 0.5 },
    -- V7 : il se débat au sol (chaînes qui claquent)
    { 4.75, "chaine_tir.wav", "corps", 90, 84, 0.55 }, { 4.85, "chaine_lourde.wav", "corps", 90, 90, 0.5 },
    { 5.25, "chaine_tir.wav", "corps", 88, 92, 0.45 }, { 5.60, "chaine_lourde.wav", "corps", 88, 84, 0.4 },
    -- V5c : couché et ligoté (gros plans des chaînes) : il tire, les chaînes grincent, souffle grave
    { 6.45, "chaines_tendues.wav", "corps", 88, 94, 0.45 }, { 7.30, "rugissement.wav", "corps", 92, 66, 0.35 },
    { 7.75, "chaine_lourde.wav", "corps", 88, 76, 0.40 }, { 8.80, "chaine_tir.wav", "sol", 86, 88, 0.35 },
    -- (30/11 CLASH JOUABLE : les sons des salves sont joues en direct par sv_fuinjutsu.lua, selon le gagnant de chaque salve)
    -- le ruban touche le ventre, il est aspiré, la tête entre en dernier ; sceau
    { 18.35, "kekkai.wav", "hote", 90, 80, 0.7 }, { 18.50, "absorption.wav", "hote", 96, 90, 0.8 },
    { 20.22, "kekkai.wav", "hote", 90, 100, 0.85 },
    { 20.35, "sceau_ferme.wav", "hote", 88, 100, 0.9 },
    -- V4c (Toshi : « les bruit de pierre j aime pas ») : plus de roche ; enregistrements réels (base de GMod + Storm), earshot 0,88-1,00
    -- pétrification : souffle de chakra + craquements secs, légers et aigus qui montent (bois sec haut perché : glace qui gagne)
    { 23.85, "absorption.wav", "gueule", 90, 125, 0.40 },
    { 23.90, "ambient/materials/wood_creak4.wav", "gueule", 84, 140, 0.30 },
    { 24.55, "ambient/materials/wood_creak2.wav", "corps", 86, 134, 0.38 },
    { 25.25, "ambient/materials/wood_creak3.wav", "corps", 88, 128, 0.46 },
    { 25.85, "ambient/materials/creak5.wav", "corps", 88, 138, 0.50 },
    { 26.40, "ambient/materials/wood_creak6.wav", "corps", 90, 124, 0.55 },
    -- pause : les fissures dorées s'allument (petit éclat du sceau)
    { 26.85, "kekkai.wav", "corps", 86, 140, 0.35 },
    { 26.90, "ambient/materials/wood_creak5.wav", "corps", 86, 146, 0.40 },
    -- les chaînes se rétractent dans le sceau (une seule prise de chaîne tendue qui glisse, puis les pointes rentrent)
    { 27.05, "chaines_tendues.wav", "sol", 94, 82, 0.70 },
    { 28.25, "chaine_tir.wav", "sol", 88, 72, 0.45 },
    { 29.45, "chaine_lourde.wav", "sol", 92, 124, 0.60 },
    -- effondrement : grains de sable et petits craquements légers et nets, TOUS DIFFÉRENTS, de plus en plus serrés
    { 29.20, "physics/plaster/ceiling_tile_step4.wav", "corps", 86, 127, 0.42 },
    { 29.93, "player/footsteps/sand1.wav", "corps", 86, 124, 0.44 },
    { 30.31, "physics/plaster/ceiling_tile_step3.wav", "corps", 86, 121, 0.47 },
    { 30.61, "physics/plaster/ceiling_tile_impact_bullet3.wav", "corps", 86, 118, 0.49 },
    { 30.88, "player/footsteps/sand2.wav", "corps", 86, 115, 0.51 },
    { 31.12, "physics/plaster/drywall_impact_soft2.wav", "corps", 86, 112, 0.53 },
    { 31.34, "physics/surfaces/sand_impact_bullet4.wav", "corps", 86, 109, 0.56 },
    { 31.55, "physics/plaster/ceiling_tile_step2.wav", "corps", 86, 106, 0.58 },
    { 31.74, "player/footsteps/sand3.wav", "corps", 86, 129, 0.60 },
    { 31.93, "physics/plaster/ceiling_tile_impact_bullet1.wav", "corps", 86, 126, 0.62 },
    { 32.11, "physics/surfaces/sand_impact_bullet3.wav", "corps", 86, 123, 0.64 },
    { 32.28, "physics/plaster/drywall_impact_soft3.wav", "corps", 86, 120, 0.67 },
    { 32.45, "player/footsteps/sand4.wav", "corps", 86, 117, 0.69 },
    { 32.61, "physics/plaster/ceiling_tile_step1.wav", "corps", 86, 114, 0.71 },
    { 32.76, "physics/surfaces/sand_impact_bullet1.wav", "corps", 86, 111, 0.73 },
    { 32.91, "physics/plaster/ceiling_tile_impact_bullet2.wav", "corps", 86, 108, 0.76 },
    { 33.06, "physics/surfaces/sand_impact_bullet2.wav", "corps", 86, 105, 0.78 },
    { 33.20, "physics/plaster/drywall_impact_soft1.wav", "corps", 86, 128, 0.80 },
    -- fin : souffle doux quand la poussière part au vent
    { 35.35, "absorption.wav", "corps", 88, 72, 0.35 },
}

-- 06/12/2026 (Slayn) : « gedo doit avoir un mode crachat pour cracher un bidju (...) et il y'a un mode scellement celui qu'il y'
-- a actuellement ». Tiroir commun d'Arkaïa (ark_core/jutsu_mode, E sur le slot, réglage gardé sur la fiche) : « damage » (défaut)
-- = SCELLEMENT, « heal » = CRACHAT. Posé directement dans la table, quel que soit l'ordre de chargement (comme sh_komyoton_modes).
F.GEDO_MODE_CRACHAT = "heal"
ARK_JUTSU_MODE = ARK_JUTSU_MODE or {}
ARK_JUTSU_MODE.Techniques = ARK_JUTSU_MODE.Techniques or {}
ARK_JUTSU_MODE.Techniques["sub_fuinjutsu_gedo"] = {
    nom = "Gedō Mazō",
    aide = "Mode scellement / crachat",
    modes = {
        damage = { badge = "S", texte = "Mode SCELLEMENT : la statue aspire le bijū d'un porteur visé ou le bijū libre devant toi." },
        heal   = { badge = "C", texte = "Mode CRACHAT : la statue recrache un bijū qu'elle retient (dans le joueur visé s'il a une forme complète)." },
    },
}

AddCSLuaFile("ark_fuinjutsu/sh_sceau_pinceau.lua")
include("ark_fuinjutsu/sh_sceau_pinceau.lua")
AddCSLuaFile("ark_fuinjutsu/cl_fuinjutsu.lua")
AddCSLuaFile("ark_fuinjutsu/cl_fuinjutsu_2.lua")      -- 08/12 : suite de cl_fuinjutsu.lua (un fichier client doit rester sous 64 Ko compressés)
AddCSLuaFile("ark_fuinjutsu/cl_anim_lanceur.lua")
AddCSLuaFile("ark_fuinjutsu/cl_cine.lua")
AddCSLuaFile("ark_fuinjutsu/cl_gedo_choix.lua")
if SERVER then
    include("ark_fuinjutsu/sv_fuinjutsu.lua")
    include("ark_fuinjutsu/sv_arkaia.lua")            -- Arkaia : branchement sur le serveur (barre, heritage, registre)
else
    include("ark_fuinjutsu/cl_fuinjutsu.lua")
    include("ark_fuinjutsu/cl_fuinjutsu_2.lua")       -- 08/12 : suite du fichier précédent, toujours juste après lui
    include("ark_fuinjutsu/cl_anim_lanceur.lua")      -- 29/11 soir : animation du lanceur (couche d'effort, poussée)
    include("ark_fuinjutsu/cl_cine.lua")              -- 30/11 : cinématique commune (la même caméra pour tous)
    include("ark_fuinjutsu/cl_gedo_choix.lua")        -- 06/12 nuit : statue en mode crachat, choix du bijū
end

