-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_ohirume.lua
-- ═══════════════════════════════════════════════════════════════
--  SPHERES GRAVITATIONNELLES DE LA PUPILLE — sub_ohirume
-- ═══════════════════════════════════════════════════════════════
--
-- L'EVEIL N'EST PAS UN POUVOIR : les spheres naissent quand le Mangekyo
-- s'ouvre (clic droit sur la pupille, comme toutes les pupilles) et
-- s'eteignent avec lui. Le slot porte six positions ; E fait defiler (barre de
-- combat), declencher le slot joue la position courante :
--   1 lancer   2 attraction   3 ecrasement   4 repulsion   5 deviation
--   6 vol (marche / arret)
--
-- LES SPHERES SONT DES MUNITIONS QUI REVIENNENT. Quatre au plus dans le dos ;
-- chaque pouvoir (sauf le vol) en prend une, qui disparait. Une sphere revient
-- seule apres `sphere_recharge` secondes, une par une. Le compte et l'echeance
-- sont tenus PAR PERSONNAGE, en temps serveur : eteindre/rallumer, mourir ou se
-- reconnecter ne rendent jamais une sphere plus tot.
--
-- AUCUNE ENTITE PAR SPHERE : les spheres sont de l'affichage (cl_ohirume.lua).
-- Le serveur publie l'etat par ARK_NV et UN message PVS par pouvoir lance ; il
-- applique degats et controles aux instants du document de l'auteur.
--
-- Reserve au porteur du Mangekyo concerne (ARK_ResolveMSHandlerKey) ; sa
-- fermeture eteint tout (sans toucher aux spheres ni a leur echeance).

ARK_OHIRUME = ARK_OHIRUME or {}
local O = ARK_OHIRUME
local JID = "sub_ohirume"
O.JID = JID
O.MS = "sub_mangekyo_sharingan_sarada"
O.NET = "ARK_Ohirume"
O.NET_CYCLE = "ARK_Ohirume_Cycle"
O.NV = {
    OUVERT = "ArkOhirumeOuvert", OUVERT_T = "ArkOhirumeOuvertT", SPHERES = "ArkOhirumeSpheres",
    VOL = "ArkOhirumeVol", VOL_T = "ArkOhirumeVolT", VOL_FIN = "ArkOhirumeVolFin", GEN = "ArkOhirumeGen",
    RECHARGE = "ArkOhirumeRecharge", POS = "ArkOhirumePos", GARDE = "ArkOhirumeGarde",
}
O.POSITIONS = { "lancer", "attraction", "ecrasement", "repulsion", "deviation", "vol" }
O.LIBELLES = {
    lancer = "Lancer", attraction = "Attraction", ecrasement = "Écrasement",
    repulsion = "Répulsion", deviation = "Déviation", vol = "Vol",
}
-- Genre des messages de pouvoir (3 bits).
O.GENRE = { lancer = 1, attraction = 2, ecrasement = 3, repulsion = 4, deviation = 5, contact = 6, garde_vide = 7 }

local NV = O.NV

--- Les reglages de rendu et de temps (table `interne`, hors panel).
function O.Interne()
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    return entry and entry.interne
end

--- Les valeurs de jeu (panel compris) et `interne` recollee par-dessous. Les
--- deux royaumes lisent les memes valeurs : le vol est predit par le client.
--- Gardee une seconde : le HUD, l'affichage et SetupMove la lisent a chaque
--- image, une copie par image serait de l'allocation pure. Un reglage du
--- panel arrive donc en moins d'une seconde. Lecture seule pour l'appelant.
local cacheCfg, cacheT = nil, -1
function O.OublierConfig() cacheCfg = nil end
function O.Config()
    local now = CurTime()
    if cacheCfg and now >= cacheT and now - cacheT < 1 then return cacheCfg end
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    local base = entry and entry.levels and entry.levels[1]
    if not base then return end
    if SERVER and ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig then
        base = ARK_SUBJUTSU_SV.GetJutsuConfig(JID, 1) or base
        local copie = ARK_SUBJUTSU_SV.Config and ARK_SUBJUTSU_SV.Config[JID]
        if copie and copie.interne then entry = copie end
    elseif ARK_EQ and ARK_EQ.ApplyToConfig then
        base = ARK_EQ.ApplyToConfig(base, JID, 1) or base
    end
    local cfg = {}
    for k, v in pairs(base) do cfg[k] = v end
    for k, v in pairs(entry.interne or {}) do if cfg[k] == nil then cfg[k] = v end end
    cacheCfg, cacheT = cfg, now
    return cfg
end

--- Duree de vol d'une sphere : distance / vitesse, bornee. Meme formule des
--- deux cotes (le serveur l'envoie aussi dans le message).
function O.TempsVol(distance, I)
    return math.Clamp(distance / (I.vol_sphere_vitesse or 1300), I.vol_sphere_min or 0.35, I.vol_sphere_max or 0.95)
end

-- ── LE VOL, PAR LA PREDICTION ────────────────────────────────────────────
-- Un seul ecrivain de mouvement (FLUIDITE.md §4) : ce SetupMove, partage, est
-- execute par le serveur ET par le client du porteur, qui predit donc son vol
-- sans aller-retour. Altitude : le sol sous lui + `vol_hauteur`, atteinte en
-- `vol_decollage`, et rendue en `vol_atterrissage` a la fin (ArkOhirumeVolFin).
local HAUT = Vector(0, 0, 1)
local sonde = Vector()
local fin3 = Vector()

-- LE VOL NE DEPEND PLUS DU MOTEUR. Constate en jeu (console, 11/10) : vol actif,
-- gravite nulle, MOVETYPE_FLY... et une vitesse remise a 0 a chaque tick, le
-- joueur pose au sol. Le moteur, en MOVETYPE_FLY, annule tout deplacement des
-- qu'il juge la boite du joueur coincee (et d'autres systemes peuvent ecrire
-- la vitesse apres nous). Le vol calcule donc lui-meme ou aller (SetupMove),
-- puis IMPOSE la position en fin de mouvement (FinishMove), apres une trace de
-- la boite du joueur : aucun mur traverse, et rien ne peut l'annuler.
local VolEtat = setmetatable({}, { __mode = "k" })
O.VolEtat = VolEtat

--- Le sol sous le porteur (boite du joueur, 4 u au-dessus de ses pieds).
--- La sonde porte au-dela de la hauteur max : sinon, plus haut qu'elle, le
--- sol disparaissait et rien ne bornait plus la montee. Sans sol (vide),
--- le porteur est tenu pour trop haut : il ne monte plus et redescend.
function O.SolVol(ply, o, cfg)
    local mins, maxs = ply:GetHull()
    local portee = math.max(cfg.vol_sonde, (cfg.vol_hauteur_max or 0) + 100)
    sonde.x, sonde.y, sonde.z = o.x, o.y, o.z - portee
    local tr = util.TraceHull({ start = o + HAUT * 4, endpos = sonde, mins = mins, maxs = maxs,
        filter = ply, mask = MASK_PLAYERSOLID })
    return tr.Hit and tr.HitPos.z or (o.z - portee)
end

local function CalculerVol(ply, mv, cfg, o, out)
    local now = CurTime()
    -- Horizontal : les touches, a la vitesse du vol (rapide au sprint).
    local vit = mv:KeyDown(IN_SPEED) and cfg.vol_vitesse_rapide or cfg.vol_vitesse
    local ang = mv:GetMoveAngles()
    local av, dr = ang:Forward(), ang:Right()
    av.z, dr.z = 0, 0
    av:Normalize(); dr:Normalize()
    local f, s = mv:GetForwardSpeed(), mv:GetSideSpeed()
    local wx, wy = av.x * f + dr.x * s, av.y * f + dr.y * s
    local l = math.sqrt(wx * wx + wy * wy)
    if l > 0 then wx, wy = wx / l * vit, wy / l * vit end

    -- Vertical. Decollage et atterrissage : rappel vers la hauteur de vol
    -- (ArkOhirumeVolT / VolFin). En vol : Espace monte, Ctrl descend, entre
    -- `vol_hauteur` et `vol_hauteur_max` au-dessus du sol ; sans touche, il
    -- tient sa hauteur. VolFin < 0 : descente finale avant de se poser.
    local sol = O.SolVol(ply, o, cfg)
    local debut, fin = ply:GetNWFloat(NV.VOL_T, 0), ply:GetNWFloat(NV.VOL_FIN, 0)
    local k = math.Clamp((now - debut) / cfg.vol_decollage, 0, 1)
    if fin > 0 then k = math.min(k, 1 - math.Clamp((now - fin) / cfg.vol_atterrissage, 0, 1)) end
    local hMin, hMax = cfg.vol_hauteur, math.max(cfg.vol_hauteur, cfg.vol_hauteur_max or cfg.vol_hauteur)
    local vv = cfg.vol_vitesse_verticale or 0
    local vz
    if fin < 0 then
        vz = math.Clamp((sol + hMin - o.z) * cfg.vol_rappel, -cfg.vol_vz_max, cfg.vol_vz_max)
    elseif fin > 0 or k < 1 then
        local ks = k * k * (3 - 2 * k)
        local cible = sol + hMin * ks + math.sin(now * cfg.vol_osc_vitesse) * cfg.vol_osc_amp * ks
        vz = math.Clamp((cible - o.z) * cfg.vol_rappel, -cfg.vol_vz_max, cfg.vol_vz_max)
        -- Au decollage, une montee franche jusqu'a la hauteur de vol.
        if fin == 0 and sol + hMin - o.z > 8 then vz = math.max(vz, cfg.vol_montee_min or 0) end
    else
        local h = o.z - sol
        if mv:KeyDown(IN_JUMP) and h < hMax then vz = vv
        elseif mv:KeyDown(IN_DUCK) and h > hMin then vz = -vv
        else
            -- Tient sa hauteur, ramenee dans [hMin, hMax] si le sol change.
            local cible = math.Clamp(o.z, sol + hMin, sol + hMax)
            vz = math.Clamp((cible - o.z) * cfg.vol_rappel, -cfg.vol_vz_max, cfg.vol_vz_max)
        end
    end
    out.x, out.y, out.z = wx, wy, vz
end

hook.Add("SetupMove", "ARK_Ohirume_Vol", function(ply, mv)
    if not ply:GetNWBool(NV.VOL, false) then return end
    local cfg = O.Config()
    if not cfg then return end
    local E = VolEtat[ply]
    if not E then E = { dep = Vector(), vit = Vector() }; VolEtat[ply] = E end
    E.dep:Set(mv:GetOrigin())
    CalculerVol(ply, mv, cfg, E.dep, E.vit)
    E.attente = true
    mv:SetForwardSpeed(0); mv:SetSideSpeed(0); mv:SetUpSpeed(0)
    mv:SetVelocity(E.vit)
end)

hook.Add("FinishMove", "ARK_Ohirume_Vol", function(ply, mv)
    local E = VolEtat[ply]
    if not E or not E.attente then return end
    E.attente = false
    if not ply:GetNWBool(NV.VOL, false) then return end
    local dt = FrameTime()
    fin3:Set(E.vit); fin3:Mul(dt); fin3:Add(E.dep)
    local mins, maxs = ply:GetHull()
    local tr = util.TraceHull({ start = E.dep, endpos = fin3, mins = mins, maxs = maxs,
        filter = ply, mask = MASK_PLAYERSOLID })
    if tr.StartSolid then
        -- Deja coince (prop, decor) : on le laisse seulement monter, pour l'en sortir.
        fin3:Set(E.dep); fin3.z = fin3.z + math.max(0, E.vit.z) * dt
        mv:SetOrigin(fin3)
    else
        mv:SetOrigin(tr.HitPos)
    end
    mv:SetVelocity(E.vit)
end)

-- COUPE-CIRCUIT : 0 supprime les lumieres dynamiques des spheres chez tous
-- les clients. Secours de session : REPLIQUE, jamais archive (OPTIMISATION §8 bis).
if not ConVarExists("ark_ohirume_lumieres") then
    CreateConVar("ark_ohirume_lumieres", "1", FCVAR_REPLICATED, "Lumieres dynamiques des spheres (0 = coupees)", 0, 1)
end

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("subjutsu/cl_ohirume.lua")
    AddCSLuaFile("subjutsu/cl_ohirume_hud.lua")
else
    include("subjutsu/cl_ohirume.lua")
    include("subjutsu/cl_ohirume_hud.lua")
    return
end

util.AddNetworkString(O.NET)
util.AddNetworkString(O.NET_CYCLE)

do
    local I = O.Interne()
    if I then
        if I.pcf then game.AddParticles(I.pcf) end
        for _, m in ipairs(I.modeles or {}) do util.PrecacheModel(m) end
        for _, s in pairs(I.sons or {}) do
            -- s[4] : nombre de variantes numerotees (formation_1..4, lancer_1..2).
            if s[4] then
                for n = 1, s[4] do util.PrecacheSound(string.format(s[1], n)) end
            else
                util.PrecacheSound(s[1])
            end
        end
    end
end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

-- ── L'ETAT ───────────────────────────────────────────────────────────────
-- Par PERSONNAGE (cle « c<id> », jamais un SteamID64) : le compte de spheres
-- et l'echeance de la prochaine. Survit a la mort et a la reconnexion.
local Etats = {}
O.Etats = Etats
-- Par JOUEUR : ce qui meurt avec lui (position, ouverture, vol, garde,
-- pouvoirs en cours et leurs victimes).
local Joueurs = setmetatable({}, { __mode = "k" })
O.Joueurs = Joueurs

local function Perso(ply)
    local id = tonumber(ply.ark_char_id) or ply:GetNWInt("CharacterId", 0)
    if id and id > 0 then return "c" .. id end
    return "e" .. ply:EntIndex()
end

local function J(ply)
    local P = Joueurs[ply]
    if not P then
        P = { pos = 1, timers = {}, victimes = {}, serie = 0, gen = 0 }
        Joueurs[ply] = P
    end
    return P
end

local function NomTimer(ply, role)
    local P = J(ply)
    P.serie = P.serie + 1
    local nom = "Ohirume_" .. role .. "_" .. ply:EntIndex() .. "_" .. P.serie
    P.timers[#P.timers + 1] = nom
    return nom
end

--- Un minuteur rattache au porteur : retire avec lui a l'annulation.
local function Plus(ply, role, delai, fn)
    local nom = NomTimer(ply, role)
    timer.Create(nom, math.max(0, delai), 1, function()
        if not IsValid(ply) then return end
        fn()
    end)
    return nom
end

local function EcrireNV(ply, cle, valeur, genre)
    if genre == "b" then
        if ply:GetNWBool(cle, false) ~= valeur then ply:SetNWBool(cle, valeur) end
    elseif genre == "i" then
        if ply:GetNWInt(cle, 0) ~= valeur then ply:SetNWInt(cle, valeur) end
    else
        if ply:GetNWFloat(cle, 0) ~= valeur then ply:SetNWFloat(cle, valeur) end
    end
end

--- L'etat du personnage joue, rattrape sur le temps serveur.
local function Etat(ply, creer)
    local cle = Perso(ply)
    local E = Etats[cle]
    if not E then
        if not creer then return nil end
        local cfg = O.Config()
        E = { spheres = math.max(0, math.floor(cfg and cfg.spheres_max or 4)), echeance = nil }
        Etats[cle] = E
    end
    return E
end

local function Planifier(ply, E)
    local nom = "Ohirume_Recharge_" .. ply:EntIndex()
    timer.Remove(nom)
    local cfg = O.Config()
    if not cfg or not E then return end
    local max = math.floor(cfg.spheres_max)
    local now = CurTime()
    -- Rattrapage : les echeances passees (deconnexion, minuteur coupe).
    while E.echeance and E.echeance <= now and E.spheres < max do
        E.spheres = E.spheres + 1
        E.echeance = (E.spheres < max) and (E.echeance + cfg.sphere_recharge) or nil
    end
    if E.spheres >= max then E.echeance = nil end
    if E.spheres < max and not E.echeance then E.echeance = now + cfg.sphere_recharge end
    EcrireNV(ply, NV.SPHERES, E.spheres, "i")
    EcrireNV(ply, NV.RECHARGE, E.echeance or 0, "f")
    if E.echeance then
        timer.Create(nom, math.max(0.01, E.echeance - now), 1, function()
            if IsValid(ply) and Etats[Perso(ply)] == E then Planifier(ply, E) end
        end)
    end
end
O.Planifier = Planifier

local function MSPorte(ply)
    return ARK_ResolveMSHandlerKey and ARK_ResolveMSHandlerKey(ply) == O.MS
end
local function MSOuvert(ply)
    return ply.Ark_SaradaMSJ_Active == true or ply:GetNWBool("Ark_SaradaMSJ_Active", false)
end

local function Dire(ply, texte)
    if ARK_SendNotification then ARK_SendNotification(ply, "Sphères", texte, "warning", 3) end
end

-- ── VOL ──────────────────────────────────────────────────────────────────
local function FinVol(ply, P)
    timer.Remove("Ohirume_VolChakra_" .. ply:EntIndex())
    timer.Remove("Ohirume_VolFin_" .. ply:EntIndex())
    timer.Remove("Ohirume_VolAnim_" .. ply:EntIndex())
    P.vol, P.animVol, P.animCle, P.bras, P.descend = nil, nil, nil, nil, nil
    EcrireNV(ply, NV.VOL, false, "b")
    EcrireNV(ply, NV.VOL_FIN, 0, "f")
    -- Le mode combat revient comme il etait avant le decollage (helper des
    -- transformations : il attend que le drapeau du vol soit retombe).
    if ARK_TransformUnlockCombat then ARK_TransformUnlockCombat(ply) end
    if ply:GetMoveType() == MOVETYPE_FLY then ply:SetMoveType(MOVETYPE_WALK) end
    if ply:GetGravity() == 0 then ply:SetGravity(P.graviteAvant or 1) end
    P.graviteAvant = nil
end

--- Coupe le vol seul, l'eveil continue (sakin_vol.lua). false : ne vole pas.
function O.CouperVol(ply)
    local P = Joueurs[ply]
    if not (P and P.vol) then return false end
    FinVol(ply, P)
    return true
end

--- Atterrir. Trop haut : d'abord la descente jusqu'a la hauteur de vol
--- (ArkOhirumeVolFin = -1, animation de descente), PUIS l'atterrissage.
local function Atterrir(ply, P, cfg)
    if not P.vol or P.atterrit then return end
    if ply:GetPos().z - O.SolVol(ply, ply:GetPos(), cfg) > cfg.vol_hauteur + 40 then
        if not P.descend then
            P.descend = true
            EcrireNV(ply, NV.VOL_FIN, -1, "f")
        end
        return
    end
    P.descend = nil
    P.atterrit = true
    EcrireNV(ply, NV.VOL_FIN, CurTime(), "f")
    if ARK_ANIM and ARK_ANIM.Play then ARK_ANIM:Play(ply, "ark_ohirume_vol_atterrissage") end
    timer.Create("Ohirume_VolFin_" .. ply:EntIndex(), cfg.vol_atterrissage, 1, function()
        if IsValid(ply) then P.atterrit = nil; FinVol(ply, P) end
    end)
end

-- L'animation du vol, choisie par les touches (direction, sprint, Espace /
-- Ctrl) : une animation par cas, rejouee seulement quand le cas change.
local DIRECTIONS = {
    [1] = { [-1] = "avant_gauche", [0] = "avant", [1] = "avant_droite" },
    [0] = { [-1] = "gauche", [0] = "", [1] = "droite" },
    [-1] = { [-1] = "arriere_gauche", [0] = "arriere", [1] = "arriere_droite" },
}
function O.CasVol(ply, P)
    if P.descend then return "descente" end
    if ply:KeyDown(IN_JUMP) then return "montee" end
    if ply:KeyDown(IN_DUCK) then return "descente" end
    local f = (ply:KeyDown(IN_FORWARD) and 1 or 0) - (ply:KeyDown(IN_BACK) and 1 or 0)
    local d = (ply:KeyDown(IN_MOVERIGHT) and 1 or 0) - (ply:KeyDown(IN_MOVELEFT) and 1 or 0)
    if f > 0 and ply:KeyDown(IN_SPEED) then return "rapide" end
    return DIRECTIONS[f][d]
end

local function AnimerVol(ply, P, cfg)
    if not (ARK_ANIM and ARK_ANIM.Play) or P.atterrit then return end
    if CurTime() < (P.animVol or 0) then return end
    local cas = O.CasVol(ply, P)
    -- Bras croises en entrant dans le vol rapide, bras ouverts en en sortant.
    if cas == "rapide" and not P.bras then
        P.bras, P.animCle = true, "bras"
        P.animVol = CurTime() + (ARK_ANIM:Play(ply, "ark_ohirume_vol_bras_croises") or 0)
        return
    elseif cas ~= "rapide" and P.bras then
        P.bras, P.animCle = nil, "bras"
        P.animVol = CurTime() + (ARK_ANIM:Play(ply, "ark_ohirume_vol_bras_ouverts") or 0)
        return
    end
    if cas == P.animCle then return end
    P.animCle = cas
    ARK_ANIM:Play(ply, cas == "" and "ark_ohirume_vol" or ("ark_ohirume_vol_" .. cas), true)
end
O.AnimerVol = AnimerVol

local function Decoller(ply, P, cfg)
    P.vol, P.atterrit, P.descend, P.bras, P.animCle = true, nil, nil, nil, nil
    EcrireNV(ply, NV.VOL_FIN, 0, "f")
    EcrireNV(ply, NV.VOL_T, CurTime(), "f")
    EcrireNV(ply, NV.VOL, true, "b")
    -- EN VOL, PAS DE MODE COMBAT (demande des MJ, 03/11/2026 : « on peut mettre
    -- des jutsus en l'air, c'est trop ») : comme les golems, il se ferme au
    -- decollage (etat memorise) et revient a l'atterrissage (FinVol). Le drapeau
    -- du vol est dans ARK_TRANSFORMATION_FLAGS : il ne se rouvre pas en l'air.
    if ARK_TransformLockCombat then ARK_TransformLockCombat(ply) end
    -- Comme les autres vols du serveur (corbeaux d'Itachi, Perceuse, Faucon) :
    -- MOVETYPE_FLY ET gravite nulle ; la position, elle, est imposee (FinishMove).
    P.graviteAvant = ply:GetGravity() ~= 0 and ply:GetGravity() or 1
    ply:SetMoveType(MOVETYPE_FLY)
    ply:SetGravity(0)
    ply:SetGroundEntity(NULL)
    ply:SetVelocity(HAUT * (cfg.vol_impulsion or 0))
    -- Decollage (anim de l'auteur), puis l'animation du cas courant.
    P.animVol = nil
    if ARK_ANIM and ARK_ANIM.Play then
        local d = ARK_ANIM:Play(ply, "ark_ohirume_vol_decollage") or 0
        P.animVol = CurTime() + math.min(d, cfg.vol_decollage_anim_max or 1.2)
    end
    local tidAnim = "Ohirume_VolAnim_" .. ply:EntIndex()
    timer.Create(tidAnim, cfg.vol_anim_cadence or 0.1, 0, function()
        -- joueur parti : le crochet de depart (differe) ne le retrouve plus, la minuterie se retire seule
        if not IsValid(ply) then timer.Remove(tidAnim) return end
        if not P.vol then return end
        AnimerVol(ply, P, cfg)
        -- Descente finale arrivee a hauteur de vol : on se pose.
        local h = ply:GetPos().z - O.SolVol(ply, ply:GetPos(), cfg)
        if P.descend and h <= cfg.vol_hauteur + 15 then
            P.descend = nil
            Atterrir(ply, P, cfg)
        -- SANS MODE COMBAT, LA BARRE NE REPOND PLUS : on se pose en gardant Ctrl
        -- au plus bas du vol (la descente s'y arrete d'elle-meme).
        elseif not P.atterrit and ply:KeyDown(IN_DUCK) and h <= cfg.vol_hauteur + 15 then
            Atterrir(ply, P, cfg)
        end
    end)
    -- Chakra a la seconde.
    local ecoule = 0
    local tidChakra = "Ohirume_VolChakra_" .. ply:EntIndex()
    timer.Create(tidChakra, cfg.vol_cadence, 0, function()
        if not IsValid(ply) then timer.Remove(tidChakra) return end
        if not P.vol or P.atterrit then return end
        ecoule = ecoule + cfg.vol_cadence
        if ecoule >= 1 then
            ecoule = ecoule - 1
            local cout = tonumber(cfg.vol_chakra_sec) or 0
            if cout > 0 and not ARK_TryConsumeChakra(ply, cout) then Atterrir(ply, P, cfg) end
        end
    end)
end

-- ── OUVERTURE ────────────────────────────────────────────────────────────
local function Eteindre(ply)
    local P = Joueurs[ply]
    if P and P.vol then Atterrir(ply, P, O.Config() or {}) end
    if P then P.ouvert = nil end
    EcrireNV(ply, NV.OUVERT, false, "b")
end
O.Eteindre = Eteindre

local function Eveiller(ply, cfg)
    if not MSOuvert(ply) then Dire(ply, "Ouvre d'abord ton Mangekyō.") return end
    local E = Etat(ply, true)
    if not ARK_TryConsumeChakra(ply, cfg.eveil_chakra) then return end
    local P = J(ply)
    P.ouvert = true
    Planifier(ply, E)
    EcrireNV(ply, NV.OUVERT_T, CurTime(), "f")
    EcrireNV(ply, NV.OUVERT, true, "b")
    if ARK_ANIM and ARK_ANIM.Play then
        ARK_ANIM:Play(ply, "ark_ohirume_activation")
        Plus(ply, "Formation", cfg.formation_anim, function()
            if P.ouvert then ARK_ANIM:Play(ply, "ark_ohirume_formation") end
        end)
        Plus(ply, "Controle", cfg.controle_anim, function()
            if P.ouvert and not P.vol then ARK_ANIM:Play(ply, "ark_ohirume_controle") end
        end)
    end
end

-- ── CIBLAGE ──────────────────────────────────────────────────────────────
local function Vivant(e)
    return IsValid(e) and (e:IsPlayer() or e:IsNPC()) and (not e.Alive or e:Alive())
end

--- Le point vise et la cible. Sans corps sous le reticule, VISEE ASSISTEE : le
--- corps le plus proche du centre dans un cone de `visee_angle` degres, a
--- portee et a vue (un mur le cache). Viser au pixel pres un joueur qui bouge,
--- avec une sphere qui part une demi-seconde plus tard, etait injouable.
local function Viser(ply, cfg)
    local depart = ply:EyePos()
    local vise = ply:GetAimVector()
    local tr = util.TraceLine({ start = depart, endpos = depart + vise * cfg.portee,
        filter = ply, mask = MASK_SHOT })
    if Vivant(tr.Entity) and tr.Entity ~= ply then return tr.HitPos, tr.Entity end
    local meilleur, cosMeilleur = nil, math.cos(math.rad(tonumber(cfg.visee_angle) or 0))
    for _, e in ipairs(ents.FindInSphere(depart, cfg.portee)) do
        if e ~= ply and Vivant(e) then
            local v = e:WorldSpaceCenter() - depart
            local d = v:Length()
            local c = d > 1 and v:Dot(vise) / d or -1
            if c > cosMeilleur and not util.TraceLine({ start = depart, endpos = e:WorldSpaceCenter(),
                mask = MASK_SOLID_BRUSHONLY }).Hit then
                meilleur, cosMeilleur = e, c
            end
        end
    end
    if meilleur then return meilleur:WorldSpaceCenter(), meilleur end
    return tr.HitPos, nil
end
O.Viser = Viser

local function SolSous(pos, cfg)
    local tr = util.TraceLine({ start = pos + HAUT * 8, endpos = pos - HAUT * cfg.trace_sol, mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos or (pos - HAUT * cfg.trace_sol), tr.Hit and tr.HitNormal or HAUT
end

--- La place de repos d'une sphere (repere du porteur), pour la duree de vol.
local function PlaceRepos(ply, slot, cfg)
    local p = (cfg.places or {})[slot] or { -60, 0, 100 }
    local ang = Angle(0, ply:EyeAngles().y, 0)
    return ply:GetPos() + ang:Forward() * p[1] - ang:Right() * p[2] + HAUT * p[3]
end

-- ── DEGATS ET CONTROLES ──────────────────────────────────────────────────
local function Frapper(ply, cible, degats)
    if not IsValid(cible) or (cible.Alive and not cible:Alive()) then return end
    if not CombatDamage or not CombatDamage.Apply then return end
    CombatDamage:Apply(cible, degats, "jutsu", ply, nil, nil, { jutsu_id = JID })
end

local function Controle(ply, cible, genre, duree)
    -- Joueur ou mannequin d'entrainement : le core tient ses controles.
    if not (ARK_EstCibleCombat(cible) and ARK_CC and ARK_CC.Add) then return false end
    -- 19/12 : ni coequipier, ni esprit du meme lien, ni joueur interdit (ARK_CC.Add n'ecarte pas l'escouade)
    if ARK_AlliesProteges and ARK_AlliesProteges(ply, cible) then return false end
    local ok = ARK_CC.Add(cible, genre, JID, duree, ply) == true
    if ok then J(ply).victimes[cible] = true end
    return ok
end

local function Animer(cible, cle, boucle, vitesse, depart)
    if IsValid(cible) and cible:IsPlayer() and ARK_ANIM and ARK_ANIM.Play then
        return ARK_ANIM:Play(cible, cle, boucle, vitesse, depart)
    end
end

--- Les joueurs et PNJ vivants dans le rayon, hors porteur ; `mur` : un mur
--- entre le centre et le corps protege.
local function DansRayon(ply, centre, rayon, mur)
    local out = {}
    for _, e in ipairs(ents.FindInSphere(centre, rayon)) do
        if e ~= ply and (e:IsPlayer() or e:IsNPC()) and (not e.Alive or e:Alive()) then
            local protege = false
            if mur then
                protege = util.TraceLine({ start = centre, endpos = e:WorldSpaceCenter(),
                    mask = MASK_SOLID_BRUSHONLY }).Hit
            end
            if not protege then out[#out + 1] = e end
        end
    end
    return out
end
O.DansRayon = DansRayon

-- ── MESSAGE ──────────────────────────────────────────────────────────────
local function Annoncer(ply, genre, slot, t0, T, arrivee, cible, extra)
    net.Start(O.NET)
        net.WriteUInt(genre, 3)
        net.WriteEntity(ply)
        net.WriteUInt(slot, 3)
        net.WriteFloat(t0)
        net.WriteFloat(T)
        net.WriteVector(arrivee)
        net.WriteEntity(cible or NULL)
        net.WriteVector(extra or vector_origin)
    net.SendPVS(ply:GetPos())
end

-- ── LES POUVOIRS ─────────────────────────────────────────────────────────
--- Prend la sphere (la plus en arriere : le numero = le compte avant).
--- Rend le numero, ou nil (aucune sphere, ou chakra manquant : rien n'est pris).
local function Prendre(ply, cfg)
    local E = Etat(ply, true)
    Planifier(ply, E)
    if E.spheres <= 0 then return nil end
    local cout = tonumber(cfg.pouvoir_chakra) or 0
    if cout > 0 and not ARK_TryConsumeChakra(ply, cout) then return nil end
    local slot = E.spheres
    E.spheres = E.spheres - 1
    Planifier(ply, E)
    return slot
end

local function Lancer(ply, cfg)
    local point, cible = Viser(ply, cfg)
    local slot = Prendre(ply, cfg)
    if not slot then return end
    local t0 = CurTime() + cfg.poussee_lancer
    local T = O.TempsVol(PlaceRepos(ply, slot, cfg):Distance(point), cfg)
    Annoncer(ply, O.GENRE.lancer, slot, t0, T, point, cible)
    if ARK_ANIM and ARK_ANIM.Play then ARK_ANIM:Play(ply, "ark_ohirume_lancer") end
    -- Detonation : anticipation + vol + survol + implosion + suspension.
    local boum = cfg.poussee_lancer + cfg.anticipation + T + cfg.survol + cfg.implosion + cfg.suspension
    Plus(ply, "Detonation", boum, function()
        for _, e in ipairs(DansRayon(ply, point, cfg.lancer_rayon, true)) do
            Frapper(ply, e, cfg.lancer_degats)
            if e:IsPlayer() and not (ARK_IsCCImmune and ARK_IsCCImmune(e))
                and not (ARK_AlliesProteges and ARK_AlliesProteges(ply, e)) then
                local d = Animer(e, "ark_ohirume_victime_soufflee")
                if d then Plus(ply, "Releve", d, function() Animer(e, "ark_ohirume_victime_relevee") end) end
            end
        end
    end)
    return boum
end

local function Attraction(ply, cfg)
    local _, cible = Viser(ply, cfg)
    if not cible then return end
    local slot = Prendre(ply, cfg)
    if not slot then return end
    local ang = Angle(0, ply:EyeAngles().y, 0)
    local point = ply:GetPos() + ang:Forward() * cfg.attraction_devant + HAUT * cfg.attraction_hauteur
    local t0 = CurTime() + cfg.poussee_attraction
    local T = O.TempsVol(PlaceRepos(ply, slot, cfg):Distance(point), cfg)
    Annoncer(ply, O.GENRE.attraction, slot, t0, T, point, cible)
    if ARK_ANIM and ARK_ANIM.Play then ARK_ANIM:Play(ply, "ark_ohirume_attraction") end
    local debut = cfg.poussee_attraction + cfg.anticipation + T
    local duree = cfg.attraction_duree
    Plus(ply, "Tirage", debut, function()
        if not IsValid(cible) or (cible.Alive and not cible:Alive()) then return end
        -- L'attraction deplace la victime (SetPos, gabarit de joueur) : un
        -- mannequin d'entrainement n'est pas tire, il garde sa place.
        local tenu = cible:IsPlayer() and Controle(ply, cible, "pull", duree)
        if not tenu then return end
        local d = Animer(cible, "ark_ohirume_victime_attiree_debut")
        Plus(ply, "AttireeBoucle", d or 0.3, function() Animer(cible, "ark_ohirume_victime_attiree_boucle", true) end)
        -- Deplacement par tick vers la sphere, garde-fous mur et sol (TraceHull).
        local depart = cible:GetPos()
        local vitesse = depart:Distance(point) / math.max(0.1, duree)
        local nom = NomTimer(ply, "TirageTick")
        local fin = CurTime() + duree
        timer.Create(nom, 0, 0, function()
            if not IsValid(ply) or not IsValid(cible) or not cible:Alive() or CurTime() >= fin then
                timer.Remove(nom)
                return
            end
            local cur = cible:GetPos()
            local vers = point - cur
            vers.z = vers.z - cfg.attraction_hauteur
            local reste = vers:Length()
            if reste <= cfg.attraction_arret then return end
            local pas = math.min(reste - cfg.attraction_arret, vitesse * FrameTime())
            local mins, maxs = cible:GetHull()
            local tr = util.TraceHull({ start = cur, endpos = cur + vers:GetNormalized() * pas,
                mins = mins, maxs = maxs, filter = { cible, ply }, mask = MASK_PLAYERSOLID })
            if not tr.StartSolid then cible:SetPos(tr.HitPos) end
            cible:SetLocalVelocity(vector_origin)
        end)
        Plus(ply, "TirageFin", duree, function()
            if not IsValid(cible) then return end
            local df = Animer(cible, "ark_ohirume_victime_attiree_fin")
            Plus(ply, "Releve", df or 0.5, function() Animer(cible, "ark_ohirume_victime_relevee") end)
        end)
    end)
    return debut
end

local function Ecrasement(ply, cfg)
    local _, cible = Viser(ply, cfg)
    if not cible then return end
    local slot = Prendre(ply, cfg)
    if not slot then return end
    -- Aux pieds de la cible si elle est au sol : la trace « monde seul »
    -- traversait ponts, caisses et props, et visait le sol EN DESSOUS. La
    -- cible se retrouvait hors de la zone : ni degats, ni animation.
    local sol = cible:IsOnGround() and cible:GetPos() or SolSous(cible:GetPos(), cfg)
    local point = sol + HAUT * cfg.ecrasement_hauteur
    -- Le centre des controles, leve du sol : une trace « mur » partie du sol
    -- meme commencerait dans la brosse.
    local centre = sol + HAUT * 16
    local t0 = CurTime() + cfg.poussee_ecrasement
    local T = O.TempsVol(PlaceRepos(ply, slot, cfg):Distance(point), cfg)
    Annoncer(ply, O.GENRE.ecrasement, slot, t0, T, point, cible, sol)
    if ARK_ANIM and ARK_ANIM.Play then ARK_ANIM:Play(ply, "ark_ohirume_ecrasement") end
    -- Impact a l'arrivee + charge + plongee ; poussees toutes les 0,4 s ; chute.
    local arrivee = cfg.poussee_ecrasement + cfg.anticipation + T
    local impact = arrivee + cfg.ecrasement_charge + cfg.ecrasement_plongee
    -- LA CIBLE EST CLOUEE DES LE LANCER, jusqu'a la fin de la pression : la
    -- sphere tombe la ou elle est. Sinon elle avait le temps de faire un pas,
    -- et la sphere s'ecrasait a cote d'elle.
    local tenus, deja = {}, {}
    if Controle(ply, cible, "root", impact + cfg.ecrasement_duree) then
        tenus[#tenus + 1] = cible
        deja[cible] = true
    end
    -- Pendant la pression, la victime reste PLAQUEE : la derniere pose de la
    -- chute, figee. La boucle d'origine (ecrasee_boucle) se lisait en jeu
    -- comme des pompes ; `ecrasee_tenue = "boucle"` la remet.
    local function Ecraser(e)
        local d = Animer(e, "ark_ohirume_victime_ecrasee_debut")
        Plus(ply, "EcraseeBoucle", d or 0.3, function()
            if cfg.ecrasee_tenue == "boucle" then
                Animer(e, "ark_ohirume_victime_ecrasee_boucle", true)
            else
                Animer(e, "ark_ohirume_victime_ecrasee_debut", true, 0.001, cfg.ecrasee_fige_cycle or 0.97)
            end
        end)
    end
    Plus(ply, "EcrasementImpact", impact, function()
        local dessous = DansRayon(ply, centre, cfg.ecrasement_rayon, true)
        local anime = {}
        for _, e in ipairs(dessous) do
            if deja[e] then
                Ecraser(e); anime[e] = true
            elseif Controle(ply, e, "root", cfg.ecrasement_duree) then
                tenus[#tenus + 1] = e
                Ecraser(e); anime[e] = true
            end
        end
        -- La cible clouee est sous la sphere par construction : son animation
        -- ne depend pas du calcul de zone.
        for e in pairs(deja) do
            if not anime[e] and IsValid(e) and e:Alive() then Ecraser(e) end
        end
    end)
    local n = math.floor(cfg.ecrasement_duree / cfg.ecrasement_pulse + 1e-6)
    for k = 1, n do
        Plus(ply, "EcrasementPoussee", impact + k * cfg.ecrasement_pulse, function()
            for _, e in ipairs(DansRayon(ply, centre, cfg.ecrasement_rayon, true)) do Frapper(ply, e, cfg.ecrasement_degats_pulse) end
        end)
    end
    local chute = impact + cfg.ecrasement_duree + cfg.ecrasement_chute
    Plus(ply, "EcrasementChute", chute, function()
        for _, e in ipairs(DansRayon(ply, centre, cfg.ecrasement_rayon, true)) do Frapper(ply, e, cfg.ecrasement_degats_final) end
        for _, e in ipairs(tenus) do Animer(e, "ark_ohirume_victime_ecrasee_fin") end
    end)
    return impact, chute
end

local function Repulsion(ply, cfg)
    local point, cible = Viser(ply, cfg)
    if cible then
        local dir = cible:WorldSpaceCenter() - ply:EyePos()
        dir:Normalize()
        point = cible:WorldSpaceCenter() - dir * cfg.repulsion_devant
    end
    local slot = Prendre(ply, cfg)
    if not slot then return end
    local t0 = CurTime() + cfg.poussee_lancer
    local T = O.TempsVol(PlaceRepos(ply, slot, cfg):Distance(point), cfg)
    Annoncer(ply, O.GENRE.repulsion, slot, t0, T, point, cible)
    if ARK_ANIM and ARK_ANIM.Play then ARK_ANIM:Play(ply, "ark_ohirume_lancer") end
    local eclat = cfg.poussee_lancer + cfg.anticipation + T + cfg.repulsion_contraction
    Plus(ply, "Repulsion", eclat, function()
        for _, e in ipairs(DansRayon(ply, point, cfg.repulsion_rayon, true)) do
            if ARK_AlliesProteges and ARK_AlliesProteges(ply, e) then continue end   -- 19/12 : son camp n'est pas repousse
            local dir = e:WorldSpaceCenter() - point
            dir.z = 0
            if dir:LengthSqr() < 1 then dir = ply:GetForward() end
            dir:Normalize()
            local pousse = ARK_ApplyKnockbackDir and ARK_ApplyKnockbackDir(e, dir, cfg.repulsion_force, cfg.repulsion_haut, ply)
            if pousse and e:IsPlayer() then
                local d = Animer(e, "ark_ohirume_victime_repoussee")
                if d then Plus(ply, "Releve", d, function() Animer(e, "ark_ohirume_victime_relevee") end) end
            end
        end
    end)
    return eclat
end

--- Un projectile lance par un AUTRE joueur : une entite libre (ni corps, ni
--- arme tenue, ni piece accrochee) qui porte des degats (`Damage`) ou une
--- direction de vol (`Direction`), ou une classe `jutsu_`. Les invocations,
--- montures et murs n'ont ni l'un ni l'autre : ils ne sont jamais touches.
local function EstProjectileHostile(e, ply)
    if not IsValid(e) or e == ply or e:IsPlayer() or e:IsNPC() or e:IsWeapon() then return false end
    if IsValid(e:GetParent()) then return false end
    local prop = e:GetOwner()
    if not (IsValid(prop) and prop:IsPlayer() and prop ~= ply) then return false end
    if e.Damage ~= nil or isvector(e.Direction) then return true end
    return (e:GetClass() or ""):StartWith("jutsu_")
end
O.EstProjectileHostile = EstProjectileHostile

--- Renvoie le projectile vers `cible` et le donne au porteur, SI sa classe
--- expose un moyen sur ; sinon il est dissous. Rend "renvoi" ou "dissous".
local function Devier(ply, e, cible)
    local pos = e:GetPos()
    local dir = cible - pos
    dir:Normalize()
    local phys = e.GetPhysicsObject and e:GetPhysicsObject()
    if isvector(e.Direction) then
        e.Direction = dir
        e:SetOwner(ply)
        if istable(e.HitTargets) then e.HitTargets = {} end
        return "renvoi", dir
    elseif IsValid(phys) and phys:IsMotionEnabled() then
        phys:SetVelocity(dir * math.max(400, phys:GetVelocity():Length()))
        e:SetOwner(ply)
        return "renvoi", dir
    elseif (e:GetMoveType() == MOVETYPE_FLY or e:GetMoveType() == MOVETYPE_FLYGRAVITY or e:GetMoveType() == MOVETYPE_NOCLIP)
        and e:GetAbsVelocity():LengthSqr() > 1 then
        e:SetAbsVelocity(dir * e:GetAbsVelocity():Length())
        e:SetOwner(ply)
        return "renvoi", dir
    end
    e:Remove()
    return "dissous", dir
end
O.Devier = Devier

--- Les entites dans la boite de garde : devant le porteur (son regard, a
--- plat), `deviation_largeur` de large, `deviation_profondeur` de long,
--- `deviation_boite_hauteur` de haut depuis ses pieds.
function O.DansBoiteGarde(ply, cfg)
    local ang = Angle(0, ply:EyeAngles().y, 0)
    local av, dr = ang:Forward(), ang:Right()
    local pieds = ply:GetPos()
    local arr, prof = cfg.deviation_boite_arriere, cfg.deviation_profondeur
    local larg, haut = cfg.deviation_largeur / 2, cfg.deviation_boite_hauteur
    local centre = pieds + av * ((prof - arr) / 2) + HAUT * (haut / 2)
    local rayon = math.sqrt(((prof + arr) / 2) ^ 2 + larg ^ 2 + (haut / 2) ^ 2)
    local out = {}
    for _, e in ipairs(ents.FindInSphere(centre, rayon)) do
        local rel = e:GetPos() - pieds
        local x, y = rel:Dot(av), rel:Dot(dr)
        if x >= -arr and x <= prof and math.abs(y) <= larg and rel.z >= -arr and rel.z <= haut then
            out[#out + 1] = e
        end
    end
    return out
end

local function FinGarde(ply, P)
    P.garde = nil
    timer.Remove("Ohirume_Garde_" .. ply:EntIndex())
    EcrireNV(ply, NV.GARDE, 0, "f")
end

local function Deviation(ply, cfg)
    local P = J(ply)
    if P.garde then return end
    local slot = Prendre(ply, cfg)
    if not slot then return end
    local fin = CurTime() + cfg.deviation_fenetre
    P.garde = { fin = fin, slot = slot }
    EcrireNV(ply, NV.GARDE, fin, "f")
    local ang = Angle(0, ply:EyeAngles().y, 0)
    local garde = ply:GetPos() + ang:Forward() * cfg.attraction_devant + HAUT * cfg.deviation_hauteur
    Annoncer(ply, O.GENRE.deviation, slot, CurTime(), cfg.deviation_fenetre, garde, nil)
    if ARK_ANIM and ARK_ANIM.Play then ARK_ANIM:Play(ply, "ark_ohirume_deviation") end
    -- UNE BOITE DEVANT LE PORTEUR, toute la fenetre : TOUT ce qui y entre est
    -- devie, pas seulement le premier. Elle suit le porteur et son regard.
    local devies = {}
    local tidGarde = "Ohirume_Garde_" .. ply:EntIndex()
    timer.Create(tidGarde, cfg.deviation_cadence, 0, function()
        if not IsValid(ply) then timer.Remove(tidGarde) return end
        if not P.garde then return end
        if CurTime() >= P.garde.fin then
            -- Fin de la garde : la sphere se dissout, qu'elle ait servi ou non.
            Annoncer(ply, O.GENRE.garde_vide, slot, CurTime(), 0, ply:GetPos(), nil)
            FinGarde(ply, P)
            return
        end
        for _, e in ipairs(O.DansBoiteGarde(ply, cfg)) do
            if not devies[e] and EstProjectileHostile(e, ply) then
                devies[e] = true
                local contact = e:GetPos()
                local resultat, dir = Devier(ply, e, ply:GetEyeTrace().HitPos)
                Annoncer(ply, O.GENRE.contact, slot, CurTime(), resultat == "renvoi" and 1 or 0, contact, nil, dir)
            end
        end
    end)
    return fin
end

local function Vol(ply, cfg)
    local P = J(ply)
    if P.vol then Atterrir(ply, P, cfg) else Decoller(ply, P, cfg) end
end

-- ── CYCLE ET DECLENCHEMENT ───────────────────────────────────────────────
net.Receive(O.NET_CYCLE, function(_, ply)
    if not IsValid(ply) or not MSPorte(ply) then return end
    local P = J(ply)
    if P.prochainCycle and CurTime() < P.prochainCycle then return end
    P.prochainCycle = CurTime() + 0.3
    -- Le client peut mentir : c'est le serveur qui tient la position.
    P.pos = (P.pos % #O.POSITIONS) + 1
    EcrireNV(ply, NV.POS, P.pos, "i")
end)

local POUVOIRS = { lancer = Lancer, attraction = Attraction, ecrasement = Ecrasement,
    repulsion = Repulsion, deviation = Deviation }
O.POUVOIRS = POUVOIRS

ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    if not MSPorte(ply) then return end
    local niveau = ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JID)
    if not niveau or niveau <= 0 then return end
    local cfg = O.Config()
    if not cfg then return end
    local P = J(ply)
    if P.prochain and CurTime() < P.prochain then return end
    P.prochain = CurTime() + 0.3
    local pos = O.POSITIONS[P.pos] or O.POSITIONS[1]

    -- Pupille fermee : c'est elle qui fait naitre les spheres. Pupille ouverte
    -- mais spheres eteintes (chakra manquant a l'ouverture, technique apprise
    -- pupille ouverte) : le slot les eveille, sans lancer de pouvoir.
    if not P.ouvert then
        if MSOuvert(ply) then Eveiller(ply, cfg) else Dire(ply, "Ouvre d'abord ton Mangekyō.") end
        return
    end
    if pos == "vol" then Vol(ply, cfg) return end
    local f = POUVOIRS[pos]
    if f then f(ply, cfg) end
end

-- ── ANNULATION ───────────────────────────────────────────────────────────
--- Mort, deconnexion, changement de personnage : les pouvoirs en vol sont
--- annules (aucun degat apres), le vol coupe, les controles poses retires.
--- Le compte et l'echeance du personnage, eux, ne bougent pas.
local function Annuler(ply)
    local P = Joueurs[ply]
    if not P then return end
    for _, nom in ipairs(P.timers) do timer.Remove(nom) end
    P.timers = {}
    for v in pairs(P.victimes) do
        if IsValid(v) and ARK_CC and ARK_CC.Remove then
            ARK_CC.Remove(v, "pull", JID)
            ARK_CC.Remove(v, "root", JID)
        end
    end
    P.victimes = {}
    if IsValid(ply) then
        FinGarde(ply, P)
        if P.vol then FinVol(ply, P) end
        P.ouvert = nil
        P.gen = P.gen + 1
        EcrireNV(ply, NV.OUVERT, false, "b")
        EcrireNV(ply, NV.GEN, P.gen, "i")
        timer.Remove("Ohirume_Recharge_" .. ply:EntIndex())
    end
end
O.Annuler = Annuler

hook.Add("PlayerDeath", "ARK_Ohirume_Mort", function(ply)
    Annuler(ply)
    -- L'echeance continue : le minuteur repart sur le temps serveur.
    local E = Etat(ply, false)
    if E then Planifier(ply, E) end
end)
hook.Add("PlayerDisconnected", "ARK_Ohirume_Deco", function(ply) Annuler(ply); Joueurs[ply] = nil end)
hook.Add("ARK_OnCharacterSelected", "ARK_Ohirume_Perso", function(ply)
    Annuler(ply)
    -- Le nouveau personnage a son propre compte (ou rien encore) : on le publie.
    local E = Etat(ply, false)
    if E then Planifier(ply, E) else
        EcrireNV(ply, NV.SPHERES, 0, "i")
        EcrireNV(ply, NV.RECHARGE, 0, "f")
    end
end)
-- Ouvrir le Mangekyo (clic droit sur la pupille) fait naitre les spheres.
hook.Add("ARK_SaradaMS_Debut", "ARK_Ohirume_DebutMS", function(ply)
    if not IsValid(ply) or not ply:Alive() or not MSPorte(ply) then return end
    -- LA TECHNIQUE SUIT LA PUPILLE. Elle n'a pas de parchemin : un porteur
    -- pose par /setms (ou greffe) la recoit a la premiere ouverture, et la
    -- trouve ensuite dans F3 pour la mettre en slot. Un ancien porteur la
    -- garde dans sa liste, mais MSPorte la refuse partout.
    local niveau = ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JID)
    -- Personnage d'equilibrage : la technique ne compte que rangee dans sa barre (ark_equilibreur,
    -- 13/12/2026) ; rien n'est jamais ecrit sur sa fiche, sinon elle compterait hors barre.
    local equilibrage = ARK_EquilibrageLibre and ARK_EquilibrageLibre(ply) == true
    if (not niveau or niveau <= 0) and not equilibrage
        and ARK_GiveSubJutsu and ARK_GiveSubJutsu(ply, JID, 1, "pupille ouverte") then
        niveau = 1
    end
    if not niveau or niveau <= 0 then return end
    local P = J(ply)
    if P.ouvert then return end
    local cfg = O.Config()
    if cfg then Eveiller(ply, cfg) end
end)
-- Fermer le Mangekyo eteint tout, sans toucher aux spheres ni a l'echeance.
-- LE VOL TIENT. D'autres systemes remettent un joueur en MOVETYPE_WALK (fin
-- d'une technique, nettoyage) : le vol des corbeaux d'Itachi le reforce a
-- chaque image pour la meme raison. Seuls les porteurs en vol sont regardes.
hook.Add("Think", "ARK_Ohirume_VolTenir", function()
    for ply, P in pairs(Joueurs) do
        if P.vol and IsValid(ply) and ply:Alive() then
            if ply:GetMoveType() == MOVETYPE_WALK then ply:SetMoveType(MOVETYPE_FLY) end
            if ply:GetGravity() ~= 0 then ply:SetGravity(0) end
        end
    end
end)

-- Diagnostic du vol, pour le staff : l'etat vu par le serveur.
concommand.Add("ark_ohirume_vol_diag", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    local lignes = {}
    for p, P in pairs(Joueurs) do
        if IsValid(p) then
            lignes[#lignes + 1] = string.format("%s : vol=%s nv=%s move=%d gravite=%.2f sol=%s vitesse=%s",
                p:Nick(), tostring(P.vol), tostring(p:GetNWBool(NV.VOL, false)), p:GetMoveType(),
                p:GetGravity(), tostring(p:OnGround()), tostring(p:GetVelocity()))
        end
    end
    if #lignes == 0 then lignes[1] = "aucun porteur" end
    for _, l in ipairs(lignes) do
        if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, l) else print(l) end
    end
end)

hook.Add("ARK_SaradaMS_Fin", "ARK_Ohirume_FinMS", function(ply)
    if IsValid(ply) and Joueurs[ply] and Joueurs[ply].ouvert then Eteindre(ply) end
end)

