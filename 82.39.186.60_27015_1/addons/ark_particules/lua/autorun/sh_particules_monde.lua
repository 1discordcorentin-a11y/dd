-- oink.industries
-- lua source: addons/ark_particules/lua/autorun/sh_particules_monde.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────
--
-- POSER UN SYSTEME DE PARTICULES DANS LE MONDE, POUR UN TEMPS DONNE.
--
--     -- serveur : diffuse aux joueurs qui voient le point (PVS)
--     ARK_PARTICULES.Poser("arkaia_2_explosion", pos, angle_zero, 2)
--     ARK_PARTICULES.Poser(nom, pos, ang, 1.5, { traine = 3 })
--
--     -- client : effet local, meme fin garantie
--     local serie, fx = ARK_PARTICULES.PoserLocal(nom, pos, ang, 4)
--     ARK_PARTICULES.EteindreLocal(serie)       -- arret anticipe, facultatif
--
-- POURQUOI. `ParticleEffect(nom, pos, ang)` ne rend aucune poignee. Si le
-- systeme, ou un seul de ses ENFANTS (resolus par nom, dans le dernier .pcf
-- charge), porte un emetteur continu sans duree (emit_continuously,
-- emission_duration 0), il emet A VIE chez chaque client qui l'a recu :
-- trainee du Kirin, sang de la Lance de Raiton, nuage du pantin, et 29 autres
-- poses relevees le 24 septembre. Ici chaque pose porte sa fin :
--   * a `duree`, les emetteurs SANS FIN sont coupes sur tout l'arbre
--     (StopEmission avec infiniteOnly) ; les emetteurs finis, bouffees et
--     salves retardees comprises, vont au bout de ce que le .pcf prevoit, et
--     les particules deja nees finissent leur vie. Meme systeme, meme visuel.
--   * a `duree + traine`, ce qui reste encore est detruit : filet pour les
--     particules sans operateur de mort et pour un systeme endormi hors champ.
--     `duree + traine` doit donc couvrir la fin des emetteurs finis de l'arbre
--     plus la vie de leurs particules (5 s de traine par defaut).
--
-- LA VOIE CHOISIE : UN MESSAGE AU PVS, PAS UNE ENTITE.
-- `ParticleEffect` cote serveur est deja un evenement moteur envoye au PVS du
-- point, en non fiable. On garde exactement cette livraison, on y ajoute la
-- duree, et c'est le CLIENT qui cree le systeme (CreateParticleSystemNoEntity
-- pose les points de controle 0 et 1 sur la position et oriente le 0, comme
-- l'evenement moteur) puis l'eteint seul a l'echeance.
-- Un info_particle_system (le modele des Ailes Mugen) coute un edict, l'envoi
-- complet de l'entite a chaque client du PVS, deux mises a jour (arret puis
-- suppression), un test de transmission par client et par tick tant qu'il
-- vit ; et il entre dans le plafond global de sv_particle_cap.lua (100, 70 en
-- guerre), qui retire les plus petits EntIndex et non les plus anciens : une
-- rafale d'explosions y ferait tomber les auras longues des autres techniques.
-- Ici : aucun edict, une quinzaine d'octets par pose, rien a suivre au serveur.
-- Ce qu'on accepte en echange : un joueur qui arrive (ou entre dans le PVS)
-- APRES la pose ne voit pas l'effet. Pour une gerbe de quelques secondes,
-- personne ne le remarque. Un effet de ZONE long, qui doit se voir de qui
-- arrive en cours de route, garde une entite porteuse retiree par timer
-- (jutsu_mugen_wings/init.lua).
--
-- AUCUN MESSAGE D'ARRET. La fin voyage avec la pose : il n'existe pas de
-- second message qui pourrait se perdre, atteindre un client qui n'a pas recu
-- le premier, ou ne jamais partir. C'est aussi ce qui rend l'envoi non fiable
-- sans danger : une pose perdue ne s'affiche pas, elle ne peut pas rester.
--
-- LES NOMS. On n'envoie pas le nom mais son empreinte (CRC sur 31 bits),
-- calculee des deux cotes a partir du catalogue (sh_catalogue.lua). Un nom
-- hors catalogue est refuse : il n'est pas precache, sa premiere lecture
-- serait ignoree de toute facon. L'empreinte ne depend pas de la place du nom
-- dans la liste : ajouter un nom au catalogue ne decale pas les autres.
--
-- LE PLAFOND. Cote client, au plus PLAFOND_NORMAL systemes suivis
-- (PLAFOND_GUERRE au-dela de SEUIL_GUERRE joueurs), les chiffres de
-- sv_particle_cap.lua. Au-dela, on detruit celui dont l'echeance est la plus
-- proche (le plus souvent une traine qui finit), pas le plus ancien : une
-- zone longue survit a une rafale d'explosions.
--
-- LE BUDGET. Le plafond compte des systemes, pas leur poids : une seule
-- `arkaia_2_explosion` (toutes les explosions d'argile, la Chute Celeste...),
-- ce sont 56 systemes et ~3 100 particules vivantes, une dizaine de boules de
-- feu qui trainent chacune fumee, feu, etincelles et corde. Cinq araignees qui
-- sautent ensemble = 15 000 particules : le jeu rame puis tombe. Chaque pose
-- porte donc un POIDS (particules vivantes estimees depuis le .pcf, debit x
-- vie, enfants compris) et la somme reste sous BUDGET_NORMAL (BUDGET_GUERRE en
-- guerre). Tant que le budget tient, rien ne change. S'il deborde, on coupe
-- les TRAINEES (emetteurs sans fin) des poses les plus LOINTAINES d'abord :
-- boules de feu, flash et salves vont au bout, seule la fumee qui suit
-- s'arrete plus tot. Une pose a moins de PRES unites reste toujours complete ;
-- au-dela de LOIN, un systeme de P.TRAINEES (ses emetteurs sans fin ne sont
-- que des trainees) part d'emblee avec des trainees courtes. Un systeme dont
-- l'emetteur sans fin EST l'effet (le pilier d'argile) n'est jamais raccourci
-- pour la distance, seulement quand le budget deborde.
--
-- ORDRE DE CHARGEMENT. Les fichiers d'autorun de tous les addons sont tries
-- ensemble par NOM de fichier : autorun/ d'abord, puis autorun/server/ ou
-- autorun/client/. Ce fichier ne depend d'aucun autre au chargement (il lit
-- le catalogue lui-meme). Un appelant, lui, passe par la globale AU MOMENT DE
-- L'APPEL, jamais par une copie locale prise a la racine de son fichier.

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ark_particules/sh_catalogue.lua")
end

ARK_PARTICULES = ARK_PARTICULES or {}
local P = ARK_PARTICULES

P.NET            = "ArkParticules_Monde"
P.BITS_EMPREINTE = 31
P.BITS_DUREE     = 10     -- dixiemes de seconde : jusqu'a 102,3 s
P.BITS_TRAINE    = 8      -- dixiemes de seconde : jusqu'a 25,5 s
P.DUREE_MIN      = 0.1
P.DUREE_DEFAUT   = 2
P.DUREE_MAX      = 60
P.TRAINE_DEFAUT  = 5      -- couvre les durees de vie relevees (4 s au plus)
P.TRAINE_MAX     = 25
P.PLAFOND_NORMAL = 100    -- memes chiffres que sv_particle_cap.lua
P.PLAFOND_GUERRE = 70
P.SEUIL_GUERRE   = 10

-- Budget en particules vivantes (voir LE BUDGET plus haut).
P.BUDGET_NORMAL  = 15000
P.BUDGET_GUERRE  = 10000
P.PRES           = 1500   -- en deca : toujours au complet
P.LOIN           = 6000   -- au-dela : trainees courtes d'emblee (systemes de P.TRAINEES)
P.DUREE_COURTE   = 0.6    -- duree des trainees d'une pose raccourcie
P.POIDS_DEFAUT   = 50
P.POIDS_COUPE    = 0.3    -- part qui reste d'une pose dont les trainees sont coupees
-- Particules vivantes estimees (pcf_poids.py sur l'item 9) ; les autres : POIDS_DEFAUT.
P.POIDS = {
    arkaia_2_explosion         = 3100,
    arkaia_explo_pillier_2     = 600,
    arkaia_ayatsuri_explo_01_2 = 200,
}
-- Systemes dont les emetteurs sans fin ne sont que des trainees derriere l'effet.
P.TRAINEES = {
    arkaia_2_explosion = true,
}

-- ── L'index des noms ───────────────────────────────────────────────────────
-- Garde dans la globale : un rechargement du fichier ne le perd pas.

P._index = P._index or { parNom = {}, parEmpreinte = {}, prochainEssai = 0 }
local INDEX = P._index

local MODULO = 2 ^ P.BITS_EMPREINTE

local function Empreinte(nom)
    return (tonumber(util.CRC(nom)) or 0) % MODULO
end

-- Rend le nombre de noms qui n'etaient pas encore connus.
local function Indexer()
    local ok, construire = pcall(include, "ark_particules/sh_catalogue.lua")
    if not ok or not isfunction(construire) then return 0 end
    local liste = construire()
    if not istable(liste) then return 0 end

    local ancien = INDEX.parNom
    local parNom, parEmpreinte = {}, {}
    local nouveaux = 0
    for i = 1, #liste do
        local nom = liste[i]
        if isstring(nom) and not parNom[nom] then
            local h = Empreinte(nom)
            local deja = parEmpreinte[h]
            if deja then
                print("[Ark Particules] empreinte partagee par " .. deja .. " et " .. nom
                    .. " : " .. nom .. " ne peut pas etre pose par ARK_PARTICULES")
            else
                parNom[nom] = h
                parEmpreinte[h] = nom
                if not ancien[nom] then nouveaux = nouveaux + 1 end
            end
        end
    end
    INDEX.parNom, INDEX.parEmpreinte = parNom, parEmpreinte
    return nouveaux
end

Indexer()

-- Un nom inconnu peut venir d'un catalogue modifie depuis le chargement.
-- On relit, trente secondes au plus souvent, et on precache ce qui est neuf.
local function Reindexer()
    local maintenant = CurTime()
    if maintenant < INDEX.prochainEssai then return false end
    INDEX.prochainEssai = maintenant + 30
    if Indexer() > 0 and PrecacheAllParticles then PrecacheAllParticles() end
    return true
end

-- L'empreinte d'un nom du catalogue, ou nil.
function P.Connu(nom)
    if not isstring(nom) then return nil end
    return INDEX.parNom[nom]
end

local function Borner(x, defaut, mini, maxi)
    x = tonumber(x)
    if not x or x ~= x then x = defaut end
    if x < mini then x = mini elseif x > maxi then x = maxi end
    return x
end

-- Un avertissement par cause, pas un par appel.
local SIGNALES = {}
local function Signaler(cle, texte)
    if SIGNALES[cle] then return end
    SIGNALES[cle] = true
    ErrorNoHaltWithStack("[Ark Particules] " .. texte .. "\n")
end

-- Valide les arguments communs aux deux realms. Rend l'empreinte, l'angle,
-- la duree et la traine bornees, ou nil si la pose est impossible.
local function Valider(nom, pos, ang, duree, opts)
    local h = P.Connu(nom)
    if not h and isstring(nom) and Reindexer() then h = P.Connu(nom) end
    if not h then
        Signaler("nom:" .. (isstring(nom) and nom or type(nom)),
            "systeme hors catalogue (sh_catalogue.lua), pose refusee : " .. tostring(nom))
        return nil
    end
    if not isvector(pos) then
        Signaler("pos:" .. nom, "position invalide, pose refusee : " .. nom)
        return nil
    end
    if ang == nil then
        ang = angle_zero
    elseif not isangle(ang) then
        Signaler("ang:" .. nom, "angle invalide, pose refusee : " .. nom)
        return nil
    end
    if tonumber(duree) == nil then
        Signaler("duree:" .. nom, "pose sans duree, " .. P.DUREE_DEFAUT .. " s par defaut : " .. nom)
    end
    duree = Borner(duree, P.DUREE_DEFAUT, P.DUREE_MIN, P.DUREE_MAX)
    local traine = Borner(istable(opts) and opts.traine or nil, P.TRAINE_DEFAUT, 0, P.TRAINE_MAX)
    return h, ang, duree, traine
end

-- ── Serveur ────────────────────────────────────────────────────────────────

if SERVER then
    util.AddNetworkString(P.NET)

    P._stats = P._stats or { poses = 0, refus = 0 }
    local STATS = P._stats
    STATS.reportees = STATS.reportees or 0

    local BITS_EMPREINTE, BITS_DUREE, BITS_TRAINE = P.BITS_EMPREINTE, P.BITS_DUREE, P.BITS_TRAINE
    local destinataires = {}   -- table de travail, jamais recreee

    -- Un message deja ouvert par l'APPELANT (un OnRemove declenche entre son
    -- net.Start et son envoi, par exemple) : l'evenement moteur de
    -- ParticleEffect ne le touchait pas, notre net.Start le casserait. La pose
    -- est alors reportee d'un tick, une seule fois. Le garde ne s'arme que si
    -- net.BytesWritten() rend bien nil hors message, ce qu'on verifie ici, au
    -- chargement, quand aucun message n'est ouvert.
    local GARDE_OUVERT = isfunction(net.BytesWritten) and net.BytesWritten() == nil

    local function Envoyer(nom, pos, ang, duree, opts, reporte)
        local h, a, d, t = Valider(nom, pos, ang, duree, opts)
        if not h then
            STATS.refus = STATS.refus + 1
            return false
        end

        if GARDE_OUVERT and net.BytesWritten() ~= nil then
            if reporte then
                Signaler("ouvert:" .. nom, "un message reseau reste ouvert, pose abandonnee : " .. nom)
                STATS.refus = STATS.refus + 1
                return false
            end
            -- Copies : l'appelant peut reutiliser son vecteur d'ici le tick.
            local p2, a2 = Vector(pos), Angle(a)
            timer.Simple(0, function() Envoyer(nom, p2, a2, d, opts, true) end)
            STATS.reportees = STATS.reportees + 1
            return true
        end

        local cible = istable(opts) and opts.destinataires or nil
        if cible ~= nil then
            local genre = type(cible)
            if genre == "table" then
                local n = 0
                for i = 1, #cible do
                    local ply = cible[i]
                    if IsValid(ply) and ply:IsPlayer() then
                        n = n + 1
                        destinataires[n] = ply
                    end
                end
                for i = n + 1, #destinataires do destinataires[i] = nil end
                if n == 0 then return true end
                cible = destinataires
            elseif genre == "Player" then
                if not IsValid(cible) then return true end
            elseif genre ~= "CRecipientFilter" then
                Signaler("dest:" .. nom, "destinataires invalides, pose refusee : " .. nom)
                STATS.refus = STATS.refus + 1
                return false
            end
        end

        local d10 = math.floor(d * 10 + 0.5)
        local t10 = math.floor(t * 10 + 0.5)
        local angNul = a:IsZero()

        net.Start(P.NET, true)
            net.WriteUInt(h, BITS_EMPREINTE)
            net.WriteVector(pos)
            net.WriteBool(not angNul)
            if not angNul then net.WriteAngle(a) end
            net.WriteUInt(d10, BITS_DUREE)
            net.WriteUInt(t10, BITS_TRAINE)
        if cible ~= nil then net.Send(cible) else net.SendPVS(pos) end

        STATS.poses = STATS.poses + 1
        return true
    end

    -- ARK_PARTICULES.Poser(nom, pos, ang, duree, opts) -> true | false
    --   nom   : systeme du catalogue (sh_catalogue.lua)
    --   pos   : Vector, ang : Angle ou nil (angle nul)
    --   duree : secondes avant la coupure des emetteurs sans fin (0,1 a 60 ;
    --           2 si absente). Les emetteurs finis vont au bout.
    --   opts  : {
    --     traine        = secondes laissees apres `duree` avant la destruction
    --                     de ce qui reste (0 a 25, defaut 5)
    --     destinataires = un joueur, une liste de joueurs ou un RecipientFilter
    --                     a la place du PVS du point
    --   }
    -- Tout est verifie AVANT net.Start : un message ouvert puis interrompu
    -- bloquerait tous les envois suivants du serveur.
    function P.Poser(nom, pos, ang, duree, opts)
        return Envoyer(nom, pos, ang, duree, opts, false)
    end

    concommand.Add("ark_particules_poses", function(ply)
        if IsValid(ply) and not ply:IsSuperAdmin() then return end
        local noms = 0
        for _ in pairs(INDEX.parNom) do noms = noms + 1 end
        local msg = string.format("[Ark Particules] poses monde : %d envoyees, %d refusees, %d reportees d'un tick, %d noms poseables",
            STATS.poses, STATS.refus, STATS.reportees, noms)
        print(msg)
        if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, msg) end
    end)
end

-- ── Client ─────────────────────────────────────────────────────────────────

if CLIENT then
    -- Suivi en tableaux paralleles, compacts (1..n) : aucune table par pose.
    -- Garde dans la globale : un rechargement du fichier ne perd pas la main
    -- sur les systemes deja poses (ils resteraient a vie).
    P._suivi = P._suivi or { n = 0, serie = 0, fx = {}, nom = {}, fin = {}, purge = {}, num = {} }
    local S = P._suivi
    S.poids, S.dist, S.total = S.poids or {}, S.dist or {}, S.total or 0
    local FX, NOM, FIN, PURGE, NUM = S.fx, S.nom, S.fin, S.purge, S.num
    local W, DIST = S.poids, S.dist

    local INF       = math.huge
    local MINUTERIE = "ArkParticules_Monde"
    local PERIODE   = 0.1
    local CreerSysteme = CreateParticleSystemNoEntity

    local function Plafond()
        return player.GetCount() > P.SEUIL_GUERRE and P.PLAFOND_GUERRE or P.PLAFOND_NORMAL
    end

    local function Budget()
        return player.GetCount() > P.SEUIL_GUERRE and P.BUDGET_GUERRE or P.BUDGET_NORMAL
    end

    -- Le dernier prend la place du retire : pas de trou, pas de decalage.
    local function Retirer(i)
        local n = S.n
        S.total = math.max(0, S.total - (W[i] or 0))
        FX[i], NOM[i], FIN[i], PURGE[i], NUM[i] = FX[n], NOM[n], FIN[n], PURGE[n], NUM[n]
        W[i], DIST[i] = W[n], DIST[n]
        FX[n], W[n], DIST[n] = nil, nil, nil
        S.n = n - 1
    end

    -- Les emetteurs sans fin de la pose i viennent de s'arreter : ce qui est ne
    -- finit sa vie, rien de neuf ne nait, son poids tombe.
    local function Alleger(i)
        local w = W[i] or 0
        local reste = w * P.POIDS_COUPE
        S.total = math.max(0, S.total - (w - reste))
        W[i] = reste
    end

    -- Coupe tout de suite les trainees de la pose i (infiniteOnly, comme a son echeance).
    local function Couper(i)
        if FIN[i] == INF then return end
        local fx = FX[i]
        if fx and fx:IsValid() then fx:StopEmission(true, false, false) end
        FIN[i] = INF
        Alleger(i)
    end

    local function Detruire(i)
        local fx = FX[i]
        if fx and fx:IsValid() then fx:StopEmissionAndDestroyImmediately() end
        Retirer(i)
    end

    -- Au plafond, on sacrifie l'echeance la plus proche.
    local function Evincer()
        local n = S.n
        if n < 1 then return end
        local k, echeance = 1, PURGE[1]
        for i = 2, n do
            if PURGE[i] < echeance then k, echeance = i, PURGE[i] end
        end
        Detruire(k)
    end

    -- Dix passages par seconde, et seulement tant qu'un systeme est suivi.
    local function Balayer()
        local maintenant = CurTime()
        local plafond = Plafond()
        while S.n > 0 and S.n > plafond do Evincer() end

        local i = 1
        while i <= S.n do
            local fx = FX[i]
            if not (fx and fx:IsValid()) then
                Retirer(i)                        -- fini de lui-meme
            elseif maintenant >= PURGE[i] then
                Detruire(i)                       -- filet : rien ne reste
            else
                if maintenant >= FIN[i] then
                    -- infiniteOnly : seuls les emetteurs sans fin s'arretent,
                    -- enfants compris ; une salve finie encore a venir part
                    -- comme le .pcf l'a prevu.
                    Couper(i)
                end
                i = i + 1
            end
        end

        if S.n == 0 then timer.Remove(MINUTERIE) end
    end

    local PRES2, LOIN2 = P.PRES * P.PRES, P.LOIN * P.LOIN

    local function Creer(nom, pos, ang, duree, traine)
        if not CreerSysteme then return false end

        -- Budget (voir LE BUDGET en tete de fichier).
        local w  = P.POIDS[nom] or P.POIDS_DEFAUT
        local d2 = EyePos():DistToSqr(pos)
        if P.TRAINEES[nom] and d2 > LOIN2 then duree = math.min(duree, P.DUREE_COURTE) end
        local budget = Budget()
        if S.total + w > budget then
            -- d'abord les trainees des poses plus lointaines que celle-ci
            while S.total + w > budget do
                local k, kd = nil, d2
                for i = 1, S.n do
                    if FIN[i] ~= INF and (DIST[i] or 0) > kd then k, kd = i, DIST[i] end
                end
                if not k then break end
                Couper(k)
            end
            -- puis celle-ci, si elle n'est pas tout pres : trainees courtes, ou
            -- seulement son flash et ses boules de feu si ca ne suffit pas
            if S.total + w > budget and d2 > PRES2 then
                duree = math.min(duree, P.DUREE_COURTE)
                if S.total + w * P.POIDS_COUPE > budget then duree = P.DUREE_MIN end
            end
        end

        local fx = CreerSysteme(nom, pos, ang)
        if not fx or not fx:IsValid() then return false end

        local plafond = Plafond()
        while S.n > 0 and S.n >= plafond do Evincer() end

        local i = S.n + 1
        local maintenant = CurTime()
        S.n = i
        S.serie = S.serie + 1
        FX[i], NOM[i], FIN[i], PURGE[i], NUM[i] =
            fx, nom, maintenant + duree, maintenant + duree + traine, S.serie
        W[i], DIST[i] = w, d2
        S.total = S.total + w

        if not timer.Exists(MINUTERIE) then timer.Create(MINUTERIE, PERIODE, 0, Balayer) end
        return S.serie, fx
    end

    local INCONNUES = {}

    net.Receive(P.NET, function()
        local h      = net.ReadUInt(P.BITS_EMPREINTE)
        local pos    = net.ReadVector()
        local ang    = net.ReadBool() and net.ReadAngle() or angle_zero
        local duree  = net.ReadUInt(P.BITS_DUREE) / 10
        local traine = net.ReadUInt(P.BITS_TRAINE) / 10

        local nom = INDEX.parEmpreinte[h]
        if not nom and Reindexer() then nom = INDEX.parEmpreinte[h] end
        if not nom then
            if not INCONNUES[h] then
                INCONNUES[h] = true
                print("[Ark Particules] empreinte inconnue du catalogue local : " .. h)
            end
            return
        end
        Creer(nom, pos, ang, duree, traine)
    end)

    -- ARK_PARTICULES.PoserLocal(nom, pos, ang, duree, opts) -> serie, fx | false
    -- Memes arguments que Poser (opts.traine seulement). `fx` sert a regler
    -- d'autres points de controle ; sa fin reste geree ici.
    function P.PoserLocal(nom, pos, ang, duree, opts)
        local h, a, d, t = Valider(nom, pos, ang, duree, opts)
        if not h then return false end
        return Creer(nom, pos, a, d, t)
    end

    -- Coupe TOUTE l'emission tout de suite, emetteurs finis compris (l'etat
    -- qui la portait est fini) ; la traine prevue court a partir de la, sans
    -- jamais repousser une destruction deja prevue.
    function P.EteindreLocal(serie)
        if not isnumber(serie) then return false end
        for i = 1, S.n do
            if NUM[i] == serie then
                local fx = FX[i]
                if fx and fx:IsValid() then fx:StopEmission(false, false, false) end
                if FIN[i] ~= INF then
                    PURGE[i] = CurTime() + (PURGE[i] - FIN[i])
                    FIN[i] = INF
                    Alleger(i)
                end
                return true
            end
        end
        return false
    end

    hook.Add("PostCleanupMap", "ArkParticules_Monde", function()
        for i = S.n, 1, -1 do Detruire(i) end
        timer.Remove(MINUTERIE)
    end)

    concommand.Add("ark_particules_poses_cl", function()
        print(string.format("[Ark Particules] %d systeme(s) suivi(s), plafond %d ; ~%d particules sur un budget de %d",
            S.n, Plafond(), S.total, Budget()))
        local maintenant = CurTime()
        for i = 1, S.n do
            print(string.format("  %-44s %s, fin dans %.1f s, poids %d, a %d u", NOM[i],
                FIN[i] == INF and "traine" or "emet", PURGE[i] - maintenant, W[i] or 0, math.sqrt(DIST[i] or 0)))
        end
    end)

    -- Rechargement a chaud : la minuterie reprend la nouvelle fonction.
    if S.n > 0 then timer.Create(MINUTERIE, PERIODE, 0, Balayer) end
end

