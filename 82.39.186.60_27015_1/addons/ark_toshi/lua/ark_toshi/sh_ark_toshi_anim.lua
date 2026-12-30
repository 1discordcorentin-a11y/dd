-- oink.industries
-- lua source: addons/ark_toshi/lua/ark_toshi/sh_ark_toshi_anim.lua
-- ───────────────────────────────────────────────────────────────
-- Ark_Toshi Kenjutsu : lecture des anims sur les joueurs / PNJ
--
-- Deux chemins :
--  * natif : la séquence existe sur le modèle (extension wOS montée, ex. les
--    réactions arkaia_m_beaten_* d'anim_extension_cancer). CalcMainActivity +
--    UpdateAnimation en cycle forcé, côté serveur ET client ;
--  * proxy : la séquence n'est que dans un modèle d'anims à part
--    (models/ark_toshi/ark_toshi_combos.mdl tant qu'aucun slot wOS ne l'inclut).
--    Côté client, un modèle d'anims invisible joue la séquence ; une copie du
--    modèle du joueur en recopie les os (fondus d'entrée, entre deux coups et
--    de retour à la garde) ; le vrai modèle est masqué le temps du coup, sa tête, ses accessoires et son arme passent
--    sur la copie (greffes) ; ses os ne sont jamais réécrits.
-- ───────────────────────────────────────────────────────────────

Ark_Toshi = Ark_Toshi or {}
local C = Ark_Toshi.Config
-- LOCAUX (09/12/2026) : ce fichier frôle la limite de LuaJIT (200 locaux actifs dans le bloc principal) : il en reste 2
-- après LR. Tout nouveau local de premier niveau va dans un bloc do ... end, ou dans une table déjà là (LR, Ark_Toshi).
-- 09/12/2026 (FPS) : LR = lectures des crochets qui tournent pour chaque joueur à chaque image (Anim, Miroir, Épaules,
-- Lames, Proxy, ProxyInvisible, Postures). Champ lu dans la table du joueur par Entity.GetTable, comme le fait le __index
-- de player.lua après les metas (aucune n'a de champ Ark_Toshi_*), méthodes prises dans les metas : même valeur, sans
-- l'appel du __index. Coupe-circuit ark_toshi_lecture_joueur 0 (le même que K.ModeBrut et K.Garde), relu chaque seconde.
local LR = {on = true, E = FindMetaTable("Entity"), P = FindMetaTable("Player"), W = FindMetaTable("Weapon")}
do
    local cv = GetConVar("ark_toshi_lecture_joueur") or CreateConVar("ark_toshi_lecture_joueur", "1", FCVAR_REPLICATED,
        "1 = lectures d'état du combat sans le __index de player.lua pour les joueurs (0 = chemin d'avant)")
    LR.on = cv:GetBool()
    timer.Create("Ark_Toshi_LectureJoueurAnim", 1, 0, function() LR.on = cv:GetBool() end)
    -- 17/12/2026 (FPS) : interrupteur commun des tâches de fond de Toshi (liste commune, rappel d'os posé par Épaules,
    -- posture relue par Épaules, style Bukijutsu) : 0 = chemin d'avant, relu chaque seconde, sans redémarrage.
    local cf = CreateConVar("ark_toshi_taches_fond", "1", FCVAR_REPLICATED,
        "1 = taches de fond de Toshi allegees (meme image) ; 0 = chemin d'avant")
    Ark_Toshi.Fond = cf:GetBool()
    timer.Create("Ark_Toshi_TachesFond", 1, 0, function() Ark_Toshi.Fond = cf:GetBool() end)
end

if SERVER then util.AddNetworkString("ark_toshi_anim") end

-- Durée native d'une séquence : modèle de l'entité, sinon table des anims
-- converties, sinon modèle d'anims proxy. Une séquence wOS (30 i/s) prise à
-- une anim à 25 i/s garde sa durée réelle (DureeOrigine).
-- Id de séquence par modèle : LookupSequence parcourt la liste des séquences, jamais à chaque image. Absente = -1.
-- TRANSITION (à retirer après le 30/11, voir C.TRANSITION) : nouveau nom absent du modèle -> ancien nom.
local function AncienneSeq(seq)
    local ancien, long = nil, 0
    for a, n in pairs(C.TRANSITION.sequences) do
        if #n > long and seq:sub(1, #n) == n then ancien, long = a .. seq:sub(#n + 1), #n end
    end
    return ancien
end
local idsSeq = {}
local function SeqId(ent, seq)
    local m = ent:GetModel() or ""
    local t = idsSeq[m]
    if not t then t = {} idsSeq[m] = t end
    local id = t[seq]
    if id == nil then
        id = ent:LookupSequence(seq) or -1
        if id < 0 then
            local ancien = AncienneSeq(seq)
            if ancien then id = ent:LookupSequence(ancien) or -1 end
        end
        t[seq] = id
    end
    return id
end
Ark_Toshi.SeqId = SeqId

local function DureeSeq(ent, seq)
    local id = SeqId(ent, seq)
    local duree0 = Ark_Toshi.DureeOrigine and Ark_Toshi.DureeOrigine[seq]
    if duree0 then return duree0, (id and id >= 0) and id or nil end
    if id and id >= 0 then return ent:SequenceDuration(id), id end
    local d = Ark_Toshi.DureeSeq and Ark_Toshi.DureeSeq[seq]
    return d or 1, nil
end
Ark_Toshi.DureeSeq_ = DureeSeq

local function Cycle(st, maintenant)
    -- 18/11 : geste prédit recalé sur l'heure du serveur (cl_ark_toshi_combat.lua, ConfirmerCoup) : son départ glisse vers
    -- elle d'au plus k s par seconde, le geste est lu entre (1 - k) et (1 + k) fois sa vitesse, jamais à rebours
    local r = st.recale
    if r and maintenant > r.t then
        local pas, e = r.k * (maintenant - r.t), r.cible - st.t0
        r.t = maintenant
        if math.abs(e) <= pas then st.t0, st.recale = r.cible, nil else st.t0 = st.t0 + (e > 0 and pas or -pas) end
    end
    -- arrêt sur image (impact du coup final) : le temps de l'anim se fige
    local g = st.gel
    if g then maintenant = maintenant - math.Clamp(maintenant - g.t0, 0, g.d) end
    -- locomotion (14/11) : phase avancée selon la vitesse du joueur (Think des postures), pas selon le temps
    -- 18/11 : clip joué à l'envers (salto du double saut en marche arrière : st.inverse)
    if st.phase then
        if st.inverse then return 1 - st.phase % 1, false end
        return st.phase % 1, false
    end
    local ecoule = (maintenant - st.t0) * st.rate + (st.off or 0)
    local c = ecoule / math.max(st.duree, 0.01)
    -- 18/11 : boucle bornée (posture de parade de la garde parfaite) : elle finit d'elle-même au bout de « jusqua » s
    -- d'anim, chez chacun, sans message d'arrêt
    if st.boucle then return c % 1, st.jusqua ~= nil and ecoule >= st.jusqua end
    -- tranche d'anim (14/11, coups du Kenjutsu classique) : l'anim s'arrête à « jusqua » (s d'anim)
    if st.jusqua then return math.Clamp(c, 0, st.jusqua / math.max(st.duree, 0.01)), ecoule >= st.jusqua end
    return math.Clamp(c, 0, 1), c >= 1
end
Ark_Toshi.CycleAnim = Cycle

function Ark_Toshi.Geler(ent, t0, d)
    local st = IsValid(ent) and ent.Ark_Toshi_Anim
    if st then st.gel = {t0 = t0, d = d} end
end

-- Destinataires (serveur) : le PVS de l'entité au départ de l'anim. Ceux qui ont reçu un départ sont gardés : le
-- départ suivant ou l'arrêt les atteint aussi, même sortis du PVS entre-temps (un départ sans arrêt laisserait une
-- boucle jouer chez eux pour toujours). Pas de diffusion à tout le serveur.
local function EnvoyerArret(ent, liste)
    if #liste == 0 then return end
    net.Start("ark_toshi_anim")
    net.WriteEntity(ent)
    net.WriteString("")
    net.Send(liste)
end

local function NouveauxDestinataires(ent)
    local rf = RecipientFilter()
    rf:AddPVS(ent:WorldSpaceCenter())
    local nouveaux = rf:GetPlayers()
    local avant = ent.Ark_Toshi_AnimVus
    if avant and #avant > 0 then
        local dans = {}
        for _, p in ipairs(nouveaux) do dans[p] = true end
        local hors = {}
        for _, p in ipairs(avant) do
            if IsValid(p) and not dans[p] then hors[#hors + 1] = p end
        end
        EnvoyerArret(ent, hors)
    end
    ent.Ark_Toshi_AnimVus = nouveaux
    return nouveaux
end

-- Démarre une anim (serveur -> clients du PVS). rate multiplie la vitesse,
-- off = décalage de départ en secondes, boucle = en boucle jusqu'au suivant,
-- fin / fout = fondus d'entrée / de sortie (s).
function Ark_Toshi.JouerAnim(ent, seq, rate, off, boucle, fin, fout, jusqua)
    if not IsValid(ent) or not seq then return end
    if Ark_Toshi.Actif and not Ark_Toshi.Actif() then return end         -- interrupteur de secours
    -- pas d'anim sur un mort
    if (ent:IsPlayer() and not ent:Alive()) or (ent:IsNPC() and ent:Health() <= 0) then return end
    local duree = DureeSeq(ent, seq)
    local st = {seq = seq, rate = rate or 1, off = off or 0, boucle = boucle or false, t0 = CurTime(), duree = duree, jusqua = (jusqua and jusqua > 0) and jusqua or nil,
                fin = fin or C.FONDU_ENTREE, fout = fout or C.FONDU_SORTIE}
    ent.Ark_Toshi_Anim = st
    if CLIENT then Ark_Toshi.ListeSale = true end      -- liste commune des Think (Ark_Toshi.ListeCombat) à refaire
    if SERVER then
        -- 16/11 (retours 3) : un de nos gestes sur ce joueur (coup, parade, brise-garde, dash, réaction) arrête le geste
        -- de dash du serveur encore en cours : c'est lui qui doit se voir (sv_ark_toshi_combat.lua)
        if Ark_Toshi.ReprendreLaMain and ent:IsPlayer() then Ark_Toshi.ReprendreLaMain(ent, seq) end
        -- destinataires calculés AVANT net.Start : NouveauxDestinataires envoie l'arrêt aux joueurs sortis du PVS (son
        -- propre net.Start). Appelé dans net.Send(...), il écrasait le message en cours : « A net message (ark_toshi_anim)
        -- is already started! Discarding », et le départ de l'anim n'était envoyé à personne.
        local dest = NouveauxDestinataires(ent)
        net.Start("ark_toshi_anim")
        net.WriteEntity(ent)
        net.WriteString(seq)
        net.WriteFloat(st.rate)
        net.WriteFloat(st.off)
        net.WriteBool(st.boucle)
        net.WriteDouble(st.t0)          -- 18/11 : double (un flottant n'a plus que 0,03 s de précision après quelques jours)
        net.WriteFloat(st.fin)
        net.WriteFloat(st.fout)
        net.WriteFloat(st.jusqua or -1)
        net.Send(dest)
    end
    return st
end

-- 22/11 : fenêtre de la garde parfaite annoncée aux clients du PVS (même message et mêmes destinataires qu'un geste),
-- SANS geste : la fenêtre joue les gestes de la famille de garde du mode (K.PoseGarde). Le client en tire l'échéance
-- (Ark_Toshi_ParfaiteJusqua : immobilisation prédite, repère dans le cercle de garde, bouclier). Aucune variable réseau.
-- duree 0 : parade fermée au contact (sv_ark_toshi_combat.lua, FermerAuContact), la garde tombe à t0 (K.ParadeFermee).
function Ark_Toshi.AnnoncerParade(ent, duree, t0)
    if not SERVER or not IsValid(ent) then return end
    local K = Ark_Toshi.Combat
    local dest = NouveauxDestinataires(ent)
    net.Start("ark_toshi_anim")
    net.WriteEntity(ent)
    net.WriteString(K and K.ANNONCE_PARADE or "#parade")
    net.WriteFloat(1)
    net.WriteFloat(0)
    net.WriteBool(true)
    net.WriteDouble(tonumber(t0) or CurTime())
    net.WriteFloat(0)
    net.WriteFloat(0)
    net.WriteFloat(tonumber(duree) or 0)
    net.Send(dest)
end
-- temps d'anim restant (s), à la vitesse de lecture
local function Reste(st, c)
    if st.jusqua then return math.max(0, st.jusqua - c * st.duree) / math.max(st.rate, 0.01) end
    return (1 - c) * st.duree / math.max(st.rate, 0.01)
end

function Ark_Toshi.StopAnim(ent)
    if not IsValid(ent) or not ent.Ark_Toshi_Anim then return end
    ent.Ark_Toshi_Anim = nil
    if SERVER then
        -- ceux qui ont vu le départ, plus ceux qui sont là maintenant
        local rf = RecipientFilter()
        rf:AddPVS(ent:WorldSpaceCenter())
        for _, p in ipairs(ent.Ark_Toshi_AnimVus or {}) do
            if IsValid(p) then rf:AddPlayer(p) end
        end
        ent.Ark_Toshi_AnimVus = nil
        EnvoyerArret(ent, rf:GetPlayers())
    end
end

-- Chemin natif --------------------------------------------------------------

local function EtatNatif(ply)
    local st = ply.Ark_Toshi_Anim
    if not st then return end
    if st.force_proxy then return end        -- 14/11 : posture jouée par le proxy même si la séquence est sur le modèle
    local id = SeqId(ply, st.seq)
    if id < 0 then return end
    local c, fini = Cycle(st, CurTime())
    -- sortie sur les fout dernières secondes : la séquence est lâchée
    -- plus tôt pour que le fondu Source (C.FONDU_NATIF) vers la garde ait le
    -- même milieu
    if not fini and not st.boucle and Reste(st, c) <= ((st.fout or C.FONDU_SORTIE) + C.FONDU_NATIF) / 2 then fini = true end
    if fini then
        ply.Ark_Toshi_Anim = nil
        return
    end
    return id, c
end

-- Garde : arme de test en main, immobile au sol -> pose de combat du style.
-- Pendant un coup en proxy, le vrai modèle (masqué) la garde aussi : les
-- fondus d'entrée et de sortie partent d'elle et y reviennent.
-- 09/12/2026 (FPS : CalcMainActivity, premier crochet Lua du profil en foule). Bloc fermé : le fichier est à la limite
-- des 200 locaux du bloc principal. `rapide` = la cascade allégée d'ark_anims (ark_anim_cascade_rapide 1), qui ne nous
-- appelle que pour un joueur : ses champs se lisent et s'écrivent dans sa table, ses méthodes se prennent dans les
-- metas, sans le __index ni le __newindex de player.lua. Même résultat, mêmes écritures.
do
local ENT_M, PLY_M, WEP_M = FindMetaTable("Entity"), FindMetaTable("Player"), FindMetaTable("Weapon")
local gardes = {}          -- modèle -> style -> {id, t} (id false = aucune, réessayé plus tard)
local function Garde(ply, rapide)
    local w
    if rapide then w = (PLY_M.GetActiveWeapon or ENT_M.GetActiveWeapon)(ply) else w = ply:GetActiveWeapon() end
    if not IsValid(w) then return end
    local classe
    if rapide then classe = (WEP_M.GetClass or ENT_M.GetClass)(w) else classe = w:GetClass() end
    if classe ~= "weapon_ark_toshi" then return end
    -- 24/11 : Juken parfait : son repos (arkaia_hyuga_idle) est un geste du serveur ; dessous, la posture des poings
    if Ark_Toshi.JukenExpert and Ark_Toshi.JukenExpert(ply) then return end
    -- 21/11 : marche du combat de base (Ark_Toshi.MarcheDeBase) : le vrai modèle marche dès que notre posture le lâche
    -- (VITESSE_POSTURE, 15 u/s), pas de pose d'arrêt figée entre 15 et 30 u/s
    local KC = Ark_Toshi.Combat
    local seuil = (Ark_Toshi.MarcheDeBase and Ark_Toshi.MarcheDeBase() and KC and KC.CFG) and KC.CFG.VITESSE_POSTURE ^ 2 or 900
    if not ply:OnGround() or ply:Crouching() or Ark_Toshi.Vitesse(ply):Length2DSqr() > seuil then return end
    local style = ply:GetNWString("Ark_Toshi_Style", C.STYLE_DEFAUT)
    local m = ply:GetModel() or ""
    local parModele = gardes[m]
    if not parModele then parModele = {} gardes[m] = parModele end
    local g = parModele[style]
    if not g or (not g.id and CurTime() > g.t + 5) then
        g = {id = false, t = CurTime()}
        for _, seq in ipairs(C.GARDES[style] or C.GARDES._defaut) do
            local id = ply:LookupSequence(seq)
            if id and id >= 0 then g.id = id break end
        end
        parModele[style] = g
    end
    return g.id or nil
end

-- Vitesse du joueur pour choisir une pose (14/11) : celle que le moteur passe à CalcMainActivity, la même que celle
-- de la marche de GMod. En partie solo, ply:GetVelocity() côté client ne suit pas le joueur local : en mode combat
-- la pose d'arrêt (garde au sabre) restait affichée en marchant, sans anim de marche. Repli : GetVelocity.
function Ark_Toshi.Vitesse(ply)
    local v = ply.Ark_Toshi_Vel
    if v and CurTime() - (ply.Ark_Toshi_VelT or 0) < 0.5 then return v end
    local vp = ply.Ark_Toshi_VelPos
    if vp and CurTime() - (ply.Ark_Toshi_VelPosT or 0) < 0.5 then return vp end
    return ply:GetVelocity()
end

local manquants = {}       -- modèle -> séquences de garde absentes déjà signalées
-- Activité voulue par notre combat (act, id de séquence), ou rien. Appelée par notre hook CalcMainActivity ET par la
-- cascade d'ark_anims (sh_movement_anims.lua), au rang du kenjutsu classique : le résultat ne dépend pas de l'ordre
-- des hooks.
function Ark_Toshi.ActiviteVoulue(ply, vel, rapide)
    if Ark_Toshi.Actif and not Ark_Toshi.Actif() then return end         -- interrupteur de secours
    rapide = rapide == true
    local t = rapide and ENT_M.GetTable(ply) or ply
    if vel then
        local v = t.Ark_Toshi_Vel
        if v then v:Set(vel) else t.Ark_Toshi_Vel = Vector(vel) end
        t.Ark_Toshi_VelT = CurTime()
    end
    local K = Ark_Toshi.Combat
    if t.Ark_Toshi_Anim then
        local id = EtatNatif(ply)
        if id then
            if K and K.GardeInterrompue then K.GardeInterrompue(ply) end
            return ACT_MP_STAND_IDLE, id
        end
    end
    -- garde tenue (F), au sol : gestes de garde (entrée, tenue, marche ; K.PoseGarde)
    local pg = K and K.PoseGarde and K.PoseGarde(ply)
    if pg then
        local id = SeqId(ply, pg)
        if id < 0 then
            local m = ply:GetModel() or ""
            local vus = manquants[m]
            if not vus then vus = {} manquants[m] = vus end
            if not vus[pg] then
                vus[pg] = true
                print("[Ark_Toshi] garde : séquence " .. pg .. " MANQUANTE sur " .. m .. " (slot wOS mod12 non monté)")
            end
            id = nil
        end
        if id then
            K.GardePosee(ply, id)
            return ACT_MP_STAND_IDLE, id
        end
    end
    local g = Garde(ply, rapide)
    if g then return ACT_MP_STAND_IDLE, g end
    -- 22/11 : une lame : la posture de base du vrai modèle vient aussi de nous (K.BaseVraiModele), jamais du serveur
    local act, nom
    if K and K.BaseVraiModele then act, nom = K.BaseVraiModele(ply, vel) end
    if nom then
        local id = SeqId(ply, nom)
        if id >= 0 then return act, id end
    end
end
end
hook.Add("CalcMainActivity", "Ark_Toshi_Anim", Ark_Toshi.ActiviteVoulue)
-- La cascade du serveur nous consulte déjà, à son rang : notre propre hook se retire pour ne pas passer devant elle
-- (lit d'hôpital, attaque en cours...).
hook.Add("Initialize", "Ark_Toshi_Anim", function()
    local t = hook.GetTable().CalcMainActivity
    if t and t.ARK_MovementAnimations then hook.Remove("CalcMainActivity", "Ark_Toshi_Anim") end
end)

hook.Add("UpdateAnimation", "Ark_Toshi_Anim", function(ply, vel)
    if Ark_Toshi.Actif and not Ark_Toshi.Actif() then return end
    local id, c
    local anim
    if LR.on then
        local t = LR.E.GetTable(ply)
        anim = t and t.Ark_Toshi_Anim
    else
        anim = ply.Ark_Toshi_Anim
    end
    if anim then id, c = EtatNatif(ply) end
    if not id then
        -- geste de garde : cycle posé à la main
        local K = Ark_Toshi.Combat
        c = K and K.AvancerGarde and K.AvancerGarde(ply, vel)
        if not c then return end
    end
    ply:SetPlaybackRate(0)
    ply:SetCycle(c)
    return true
end)

hook.Add("PlayerSpawn", "Ark_Toshi_Anim", function(ply) Ark_Toshi.StopAnim(ply) end)
hook.Add("PlayerDeath", "Ark_Toshi_Anim", function(ply) Ark_Toshi.StopAnim(ply) end)

if SERVER then return end

-- Chemin proxy (client) ------------------------------------------------------

local sondes = {}          -- modèle d'anims -> ClientsideModel de test (LookupSequence)
local function ModelePour(seq)
    for _, mdl in ipairs(C.MODELES_ANIM) do
        local s = sondes[mdl]
        if s == nil then
            -- pas d'util.IsValidModel : il refuse un modèle d'anims sans vrai maillage
            s = ClientsideModel(mdl, RENDERGROUP_OTHER)
            if IsValid(s) then s:SetNoDraw(true) else s = false end
            sondes[mdl] = s
        end
        if s and IsValid(s) then
            local id = SeqId(s, seq)
            if id and id >= 0 then return mdl, id, s:SequenceDuration(id) end
        end
    end
end

local actifs = {}          -- ent -> proxy
local animes = {}          -- entités qui ont une anim en cours (évite de parcourir ents.GetAll)

-- Fondus ------------------------------------------------------------------------
-- Pose = matrice monde par os. Mélange os par os en quaternions (slerp) et
-- positions : entrée depuis la pose réelle du joueur, passage d'un coup au
-- suivant depuis la dernière pose affichée, sortie vers la garde du joueur.

local function Quat(m)
    local f, r, u = m:GetForward(), m:GetRight(), m:GetUp()
    local m00, m01, m02 = f.x, -r.x, u.x
    local m10, m11, m12 = f.y, -r.y, u.y
    local m20, m21, m22 = f.z, -r.z, u.z
    local tr = m00 + m11 + m22
    if tr > 0 then
        local s = math.sqrt(tr + 1) * 2
        return {0.25 * s, (m21 - m12) / s, (m02 - m20) / s, (m10 - m01) / s}
    elseif m00 > m11 and m00 > m22 then
        local s = math.sqrt(1 + m00 - m11 - m22) * 2
        return {(m21 - m12) / s, 0.25 * s, (m01 + m10) / s, (m02 + m20) / s}
    elseif m11 > m22 then
        local s = math.sqrt(1 + m11 - m00 - m22) * 2
        return {(m02 - m20) / s, (m01 + m10) / s, 0.25 * s, (m12 + m21) / s}
    end
    local s = math.sqrt(1 + m22 - m00 - m11) * 2
    return {(m10 - m01) / s, (m02 + m20) / s, (m12 + m21) / s, 0.25 * s}
end

local function Instantane(matrices)
    local t = {}
    for i, m in pairs(matrices) do
        if m then t[i] = {m:GetTranslation(), Quat(m)} end
    end
    return t
end

local function Melange(a, m, w)
    local qa, qb = a[2], Quat(m)
    local d = qa[1] * qb[1] + qa[2] * qb[2] + qa[3] * qb[3] + qa[4] * qb[4]
    local sg = 1
    if d < 0 then d, sg = -d, -1 end
    local k0, k1
    if d > 0.9995 then
        k0, k1 = 1 - w, w
    else
        local th = math.acos(d)
        local sn = math.sin(th)
        k0, k1 = math.sin((1 - w) * th) / sn, math.sin(w * th) / sn
    end
    k1 = k1 * sg
    local qw, x, y, z = k0 * qa[1] + k1 * qb[1], k0 * qa[2] + k1 * qb[2], k0 * qa[3] + k1 * qb[3], k0 * qa[4] + k1 * qb[4]
    local n = math.sqrt(qw * qw + x * x + y * y + z * z)
    qw, x, y, z = qw / n, x / n, y / n, z / n
    local r = Matrix()
    r:SetForward(Vector(1 - 2 * (y * y + z * z), 2 * (x * y + qw * z), 2 * (x * z - qw * y)))
    r:SetRight(-Vector(2 * (x * y - qw * z), 1 - 2 * (x * x + z * z), 2 * (y * z + qw * x)))
    r:SetUp(Vector(2 * (x * z + qw * y), 2 * (y * z - qw * x), 1 - 2 * (x * x + y * y)))
    r:SetTranslation(LerpVector(w, a[1], m:GetTranslation()))
    return r
end

local function Adoucir(w) return w * w * (3 - 2 * w) end
-- poids d'un fondu {t0, d [, lineaire]} : courbe douce, ou vitesse constante (passages posture <-> garde,
-- C.PASSAGE_GARDE)
local function PoidsFondu(f, t)
    local x = math.Clamp((t - f.t0) / f.d, 0, 1)
    return f.lineaire and x or Adoucir(x)
end

-- QUAND LES OS S'ECRIVENT. Avant (16/11, « la lame disparait aux coups 4 et 5 ») : fenetre du rendu 3D et drapeaux fixes
-- des os (BONE_USED_BY_ANYTHING) ; insuffisant, et la copie de la pose du proxy sur le vrai joueur est retiree.
-- 16/11/2026 (suite, « des milliers de Bone is unwriteable par minute ») : dans un rappel d'os, seuls les os du calcul EN
-- COURS sont inscriptibles, et ce calcul est souvent PARTIEL (os de fusion pour un accessoire dessiné avant le joueur,
-- attaches, boîtes de collision, LOD du dessin). Lua ne connaît pas ce masque, et le refus du moteur n'est pas une erreur
-- Lua (pcall ne le voit pas). Règle d'aujourd'hui :
--  * VRAI joueur : on n'écrit QUE dans un calcul complet lancé par nous (OsLua, ECRITURE_LUA = l'entité). Au début du rendu
--    3D, les joueurs dont nous retouchons les os (miroir, épaules, dos, cou) y passent une fois par image
--    (Ark_Toshi_Rendu3D) : tous les dessins de l'image trouvent ce squelette complet déjà prêt et ne le recalculent pas.
--    Un calcul lancé par quelqu'un d'autre (nom, HUD, attache, fusion) n'écrit rien ;
--  * corps du proxy : dans notre calcul complet, tout os utilisé ; dans son propre dessin, seulement les os du maillage
--    (BONE_USED_BY_VERTEX_LOD0, ce que le dessin prépare) ; jamais un os procédural (jigglebones) ;
--  * chaque écriture passe par pcall ; un os refusé n'est plus redemandé dans le MÊME calcul (passe), aucun texte
--    d'erreur fabriqué par image.
local ECRITURE_LUA = nil   -- entité dont NOUS calculons le squelette complet en ce moment
local osEcrivables = {}    -- modèle -> {i -> bool} (calcul complet)
local function Ecrivable(ent, i)
    local mdl = ent:GetModel() or ""
    local t = osEcrivables[mdl]
    if not t then t = {} osEcrivables[mdl] = t end
    local ok = t[i]
    if ok == nil then
        ok = ent:BoneHasFlag(i, BONE_USED_BY_ANYTHING) and not ent:BoneHasFlag(i, BONE_ALWAYS_PROCEDURAL)
        t[i] = ok
    end
    return ok
end
Ark_Toshi.OsEcrivable = Ecrivable
local osDessin = {}        -- modèle -> {i -> bool} (calcul du dessin : os du maillage seulement)
local function EcrivableDessin(ent, i)
    local mdl = ent:GetModel() or ""
    local t = osDessin[mdl]
    if not t then t = {} osDessin[mdl] = t end
    local ok = t[i]
    if ok == nil then
        ok = ent:BoneHasFlag(i, BONE_USED_BY_VERTEX_LOD0) and not ent:BoneHasFlag(i, BONE_ALWAYS_PROCEDURAL)
        t[i] = ok
    end
    return ok
end
-- vrai joueur : écriture seulement dans notre propre calcul complet de SES os
local function FenetreEcriture(ent)
    return ECRITURE_LUA ~= nil and ECRITURE_LUA == ent and (Ark_Toshi.Actif == nil or Ark_Toshi.Actif())
end
-- passe = un calcul d'os (un appel de rappel) ; refus[ent][i] = passe où l'os i a été refusé
local passe = 0
local refus = setmetatable({}, {__mode = "k"})
local compteurs = setmetatable({}, {__mode = "k"})       -- ent -> {e = écrits, s = sautés, r = refusés} (diagnostic)
local function NouvellePasse() passe = passe + 1 end
local function Compteur(ent)
    local c = compteurs[ent]
    if not c then c = {e = 0, s = 0, r = 0} compteurs[ent] = c end
    return c
end
-- true = écrit ; false = sauté (os hors du calcul en cours) ; nil = refusé (erreur, os retenu pour la passe)
-- 22/11 (fps) : Ecrire est appelée pour chaque os de chaque corps, à chaque calcul. Le modèle (ent:GetModel(), un appel C
-- qui rend une chaîne), les tables d'os inscriptibles de ce modèle et le compteur sont lus une fois par entité et par
-- passe (NouvellePasse, au début de chacun de nos rappels d'os : le modèle ne change pas pendant un calcul), plus une
-- fois par os. Mêmes réponses qu'avant ; les tables se remplissent toujours os par os (BoneHasFlag au premier besoin).
local Ecrire
do
local cEnt, cPasse, cC, cComplet, cDessin = nil, -1, nil, nil, nil
function Ecrire(ent, i, m)
    if ent ~= cEnt or passe ~= cPasse then
        local mdl = ent:GetModel() or ""
        local tc, td = osEcrivables[mdl], osDessin[mdl]
        if not tc then tc = {} osEcrivables[mdl] = tc end
        if not td then td = {} osDessin[mdl] = td end
        cEnt, cPasse, cC, cComplet, cDessin = ent, passe, Compteur(ent), tc, td
    end
    local c = cC
    local complet = ECRITURE_LUA ~= nil and ECRITURE_LUA == ent
    local ok
    if complet then
        ok = cComplet[i]
        if ok == nil then
            ok = ent:BoneHasFlag(i, BONE_USED_BY_ANYTHING) and not ent:BoneHasFlag(i, BONE_ALWAYS_PROCEDURAL)
            cComplet[i] = ok
        end
    else
        ok = cDessin[i]
        if ok == nil then
            ok = ent:BoneHasFlag(i, BONE_USED_BY_VERTEX_LOD0) and not ent:BoneHasFlag(i, BONE_ALWAYS_PROCEDURAL)
            cDessin[i] = ok
        end
    end
    if not ok then c.s = c.s + 1 return false end
    local r = refus[ent]
    if r and r[i] == passe then c.s = c.s + 1 return nil end
    if pcall(ent.SetBoneMatrix, ent, i, m) then c.e = c.e + 1 return true end
    if not r then r = {} refus[ent] = r end
    r[i] = passe
    c.r = c.r + 1
    return nil
end
end
Ark_Toshi.EcrireOs = Ecrire
-- calcul d'os complet lancé par nous : le miroir et les retouches du vrai modèle s'y écrivent
local function OsLua(ent)
    local avant = ECRITURE_LUA
    ECRITURE_LUA = ent
    local ok, err = pcall(ent.SetupBones, ent)
    ECRITURE_LUA = avant
    if not ok then ErrorNoHalt("[Ark_Toshi] " .. tostring(err) .. "\n") end
end
Ark_Toshi.OsLua = OsLua

-- LA TAILLE DU PERSONNAGE (16/11, « en posture le perso grandit ») : même règle que la trame. Les personnages ont leur
-- taille (/setsize, création : ent:GetModelScale()) ; le modèle d'anims joue à la taille 1. Tout le calcul des os du
-- proxy (fondus en quaternions, InverseTR des os suiveurs) suppose des matrices SANS échelle : il se fait à la taille 1.
-- La taille s'ajoute à l'écriture, autour de l'origine du corps comme le fait le moteur, et se retire des poses lues sur
-- le vrai joueur (départ des fondus, cible de sortie).
local function Echeller(m, k, ox, oy, oz)
    local a, b, c, tx, d, e, f, ty, g, h, i, tz = m:Unpack()
    m:SetUnpacked(a * k, b * k, c * k, ox + (tx - ox) * k,
                  d * k, e * k, f * k, oy + (ty - oy) * k,
                  g * k, h * k, i * k, oz + (tz - oz) * k,
                  0, 0, 0, 1)
end
Ark_Toshi.Echeller = Echeller
-- matrice à écrire sur le corps : celle du calcul (taille 1), ou une copie à la taille du personnage (matrice de travail
-- du proxy, aucune allocation)
local function AEcrire(p, m)
    local s = p.echelle or 1
    if s == 1 then return m end
    local w = p.mEch
    w:Set(m)
    Echeller(w, s, p.ox, p.oy, p.oz)
    return w
end
-- taille du corps = celle du personnage, relue à chaque geste (SetModelScale seulement si elle change)
local BORNE_MIN, BORNE_MAX = Vector(-120, -120, -40), Vector(120, 120, 170)
local function TailleCorps(p, ent)
    local taille = ent:GetModelScale() or 1
    if p.echelle == taille then return end
    p.echelle = taille
    p.corps:SetModelScale(taille, 0)
    p.corps:SetRenderBounds(BORNE_MIN * math.max(taille, 1), BORNE_MAX * math.max(taille, 1))
end
-- position du corps et du modèle d'anims (et origine de la mise à l'échelle)
local function PoserCorps(p, pos)
    p.anim:SetPos(pos)
    p.corps:SetPos(pos)
    p.ox, p.oy, p.oz = pos.x, pos.y, pos.z
end

-- pose du vrai modèle, taille du personnage retirée autour de son origine
local function PoseDe(ent)
    OsLua(ent)
    local t = {}
    local s = ent:GetModelScale() or 1
    local o = s ~= 1 and s > 0 and ent:GetPos()
    for i = 0, ent:GetBoneCount() - 1 do
        local m = ent:GetBoneMatrix(i)
        if m and o then Echeller(m, 1 / s, o.x, o.y, o.z) end
        t[i] = m
    end
    return t
end
-- 15/11 : corps proxy des joueurs dessiné sur place (voir PrePlayerDraw) : point fixe du corps et du modèle d'anims
local ORIGINE_FIXE = Vector(0, 0, 0)
Ark_Toshi.ORIGINE_FIXE = ORIGINE_FIXE
local cvFixe = CLIENT and CreateClientConVar("ark_toshi_corps_fixe", "0", true, false, "Corps proxy des joueurs dessiné sur place (essai, coupé : la traîne venait du fondu permanent)") or nil
local function CorpsFixe(ent)
    return CLIENT and IsValid(ent) and ent:IsPlayer() and cvFixe ~= nil and cvFixe:GetBool()
end
-- pose du vrai modèle (monde) ramenée dans le repère du corps proxy (point fixe) quand il est dessiné sur place
local function PoseProxy(ent, p)
    local t = PoseDe(ent)
    -- 23/11 : où était le joueur quand cette pose a été lue (le corps la reporte à sa place de l'image : rappel d'os)
    if p then p.cibleOrigine = p.fixe and ORIGINE_FIXE or ent:GetPos() end
    if not (p and p.fixe) then return t end
    local d = ORIGINE_FIXE - ent:GetPos()
    for i, m in pairs(t) do
        if m then
            local c = Matrix(m)
            c:SetTranslation(m:GetTranslation() + d)
            t[i] = c
        end
    end
    return t
end

-- Sabres (kenjutsu) ---------------------------------------------------------------
-- La lame se place d'après le poing lui-même : axe auriculaire -> index (la
-- lame sort côté pouce), tranchant vers les jointures. Même calcul pour les
-- deux mains, en combo comme en garde.

local lames = {}
local function Lame(cle, echelle)
    local l = lames[cle]
    if not IsValid(l) then
        l = ClientsideModel(C.MODELE_LAME, RENDERGROUP_OPAQUE)
        if not IsValid(l) then return end
        l:SetNoDraw(true)
        lames[cle] = l
    end
    if l.Ark_Toshi_Echelle ~= echelle then
        l:SetModelScale(echelle, 0)
        l.Ark_Toshi_Echelle = echelle
    end
    return l
end

local function Prise(ent, cote)
    local nom = "ValveBiped.Bip01_" .. cote .. "_"
    local ih, i1, i2, i4 = ent:LookupBone(nom .. "Hand"), ent:LookupBone(nom .. "Finger1"), ent:LookupBone(nom .. "Finger2"), ent:LookupBone(nom .. "Finger4")
    if not (ih and i1 and i2 and i4) then return end
    local mh, m1, m2, m4 = ent:GetBoneMatrix(ih), ent:GetBoneMatrix(i1), ent:GetBoneMatrix(i2), ent:GetBoneMatrix(i4)
    if not (mh and m1 and m2 and m4) then return end
    local ph, p1, p2, p4 = mh:GetTranslation(), m1:GetTranslation(), m2:GetTranslation(), m4:GetTranslation()
    local axe = p1 - p4
    if axe:LengthSqr() < 0.01 then return end
    axe:Normalize()
    local jointures = (p1 + p2 + p4) / 3
    local avant = jointures - ph
    avant = avant - axe * avant:Dot(axe)
    if avant:LengthSqr() < 0.01 then return end
    avant:Normalize()
    return jointures - avant * 0.9, axe, avant
end

local function StyleDe(ent)
    return ent.GetNWString and ent:GetNWString("Ark_Toshi_Style", C.STYLE_DEFAUT) or C.STYLE_DEFAUT
end

-- Lames de la garde (K.CFG.GARDE.lame). Poids 0 -> 1 pendant l'entrée en garde, 1 -> 0 pendant la sortie (fondu
-- de GMod vers la posture) : les lames habituelles s'effacent pendant que celles de la garde apparaissent, sans saut.
local lamesGarde = {}      -- "<index>G" (main gauche, placée) | "<index>D" (main droite, collée au corps)
local poidsGarde = {}      -- ent -> {v, t}
local MAT_GARDE = Matrix()
local function LameGarde(cle, modele)
    local l = lamesGarde[cle]
    if not IsValid(l) then
        l = ClientsideModel(modele, RENDERGROUP_OPAQUE)
        if not IsValid(l) then return end
        l:SetNoDraw(true)
        lamesGarde[cle] = l
    end
    return l
end
-- Inverse de la matrice de l'os de la main droite du modèle de lame, modèle posé au point zéro (calculée une fois)
local inversesOsDroit = {}
local function InverseOsDroit(l)
    local mdl = l:GetModel()
    local inv = inversesOsDroit[mdl]
    if inv then return inv end
    local i = l:LookupBone("ValveBiped.Bip01_R_Hand")
    if not i then return end
    l:SetPos(vector_origin)
    l:SetAngles(angle_zero)
    l:InvalidateBoneCache()
    l:SetupBones()
    local m = l:GetBoneMatrix(i)
    if not m then return end
    inv = m:GetInverseTR()
    inversesOsDroit[mdl] = inv
    return inv
end

-- Lame de garde : suit l'os de la main (position/angle locaux de la prise) ; l'os main droite du modèle de lame est
-- posé sur cette prise
local function PoserLameGarde(porteur, cle, modele, taille, prise)
    local i = porteur:LookupBone(prise.os)
    local m = i and porteur:GetBoneMatrix(i)
    local l = m and LameGarde(cle, modele)
    local inv = l and InverseOsDroit(l)
    if not inv then return end
    MAT_GARDE:SetAngles(prise.ang)
    MAT_GARDE:SetTranslation(prise.pos)
    m:Mul(MAT_GARDE)
    m:Mul(inv)
    l:SetPos(m:GetTranslation())
    l:SetAngles(m:GetAngles())
    if l:GetModelScale() ~= taille then l:SetModelScale(taille, 0) end
    l:SetupBones()
    l:DrawModel()
end

local function PoidsGarde(ent)
    local K = Ark_Toshi.Combat
    local G = K and K.CFG and K.CFG.GARDE
    if not G or not G.lame then return 0 end
    local cible = K.LameEnGarde(ent) and 1 or 0
    local t = CurTime()
    local p = poidsGarde[ent]
    if not p then p = {v = cible, t = t} poidsGarde[ent] = p end
    local dt = math.max(0, t - p.t)
    p.t = t
    -- 22/11 : entrée en garde de la famille du mode (K.FamilleGarde), sinon le fondu du moteur
    local F = cible > p.v and K.FamilleGarde and K.FamilleGarde(ent)
    p.v = math.Approach(p.v, cible, dt / ((F and F.entree and F.entree.duree) or C.FONDU_NATIF))
    return p.v, G.lame
end

-- Poids de l'ancienne prise pour le katana fin (1 pendant une action de combat jouée par-dessus : coups,
-- dash, sortir / ranger, réactions ; 0 au repos, en posture et en garde), en fondu (C.COUPS_ANCIENNE_PRISE)
local poidsCoup = {}
local function PoidsCoup(ent)
    local P = C.COUPS_ANCIENNE_PRISE
    if not P then return 0 end
    local K = Ark_Toshi.Combat
    local st = ent.Ark_Toshi_Anim
    -- 22/11 : coup bloqué de la famille de garde du mode (K.FamilleGarde)
    local F = st and K and K.FamilleGarde and K.FamilleGarde(ent)
    local coup = F and F.coup
    local cible = (st and not st.posture and not (coup and st.seq == coup.seq)) and 1 or 0
    local t = CurTime()
    local p = poidsCoup[ent]
    if not p then p = {v = cible, t = t} poidsCoup[ent] = p end
    local dt = math.max(0, t - p.t)
    p.t = t
    p.v = math.Approach(p.v, cible, dt / math.max(cible > p.v and P.entree or P.sortie, 0.01))
    return p.v
end

-- Garde en miroir (garde de la main droite sans changer de main) ------------------------------------------------
-- Les gestes de garde (entrée, tenue, marche, coup bloqué) sont joués tels quels sur le vrai modèle, puis
-- ses os sont recopiés EN MIROIR gauche <-> droite à l'affichage (rappel BuildBonePositions du joueur) : chaque os
-- prend la pose de son os opposé (L <-> R), réfléchie par le plan avant-haut du perso. Correction par os
-- C_i = P_j S_m P_i^-1, calculée sur la pose de liaison du maillage (lue dans le .mdl, voir CorrectionsLiaison) ;
-- repli : C_i = A_j^-1 S A_i sur la séquence « ragdoll » (v4). Pas de nouvelle anim ni de nouveau fichier. C.GARDE_MIROIR = false :
-- garde d'origine (lame en main gauche).
local S_LOC = Matrix({{1, 0, 0, 0}, {0, -1, 0, 0}, {0, 0, 1, 0}, {0, 0, 0, 1}})
local infosMiroir = {}     -- modèle|réf -> {cp = {i -> j}, C = {i -> Matrix}} | false (impossible)
local sondesMiroir = {}    -- modèle -> ClientsideModel en pose de référence
local function NomOppose(n)
    local o = n:gsub("_L_", "\1"):gsub("_R_", "_L_"):gsub("\1", "_R_")
    if o ~= n then return o end
    o = n:gsub("Left", "\1"):gsub("Right", "Left"):gsub("\1", "Right")
    if o ~= n then return o end
    o = n:gsub("_L$", "\1"):gsub("_R$", "_L"):gsub("\1", "_R")
    if o ~= n then return o end
    o = n:gsub("_LH$", "\1"):gsub("_RH$", "_LH"):gsub("\1", "_RH")          -- Anim_Attachment_RH <-> _LH
    if o ~= n then return o end
    return n:gsub("%.L$", "\1"):gsub("%.R$", ".L"):gsub("\1", ".R")
end
-- Pose de liaison du modèle (celle du maillage), lue dans le .mdl : matrice poseToBone de chaque os (mstudiobone_t,
-- 216 octets, poseToBone à +96, 3 x 4 flottants). nil si le fichier ne correspond pas aux os du modèle chargé.
local function PosesLiaison(ent, mdl, nb)
    local f = file.Open(mdl, "rb", "GAME")
    if not f then return nil, "fichier illisible" end
    local ok, P, raison = pcall(function()
        f:Seek(4)
        local version = f:ReadLong()
        if not version or version < 44 or version > 49 then return nil, "version " .. tostring(version) end
        f:Seek(156)
        local n, idx = f:ReadLong(), f:ReadLong()
        if n ~= nb or not idx or idx <= 0 then return nil, "os " .. tostring(n) .. " / " .. tostring(nb) end
        local P = {}
        for i = 0, n - 1 do
            local o = idx + i * 216
            f:Seek(o)
            local sz = f:ReadLong()
            f:Seek(o + sz)
            local c = {}
            for _ = 1, 128 do
                local b = f:ReadByte()
                if not b or b == 0 then break end
                c[#c + 1] = string.char(b)
            end
            local nom = table.concat(c)
            if ent:LookupBone(nom) ~= i then return nil, "os " .. i .. " : " .. nom end
            f:Seek(o + 96)
            local v = {}
            for k = 1, 12 do v[k] = f:ReadFloat() end
            P[i] = Matrix({{v[1], v[2], v[3], v[4]}, {v[5], v[6], v[7], v[8]}, {v[9], v[10], v[11], v[12]}, {0, 0, 0, 1}})
        end
        return P
    end)
    f:Close()
    if not ok then return nil, tostring(P) end
    return P, raison
end
-- 13/11 (l'user : « retravaille les épaules … quand tu te mets en garde ») : correction par os calculée sur la POSE DE
-- LIAISON du maillage (C.MIROIR_POSE_LIAISON) : C_i = P_j S_m P_i^-1 (P = poseToBone, S_m = plan de symétrie du maillage
-- dans le .mdl). C'est le miroir exact de la peau, os par os : les épaules et les clavicules ne dépendent plus de la
-- séquence « ragdoll », dont les rotations (vrille du bras, clavicule) ne sont pas symétriques sur les tenues d'Arkaïa.
local function CorrectionsLiaison(ent, mdl, nb, cp)
    local P, raison = PosesLiaison(ent, mdl, nb)
    if not P then return nil, raison end
    local Bl = {}
    for i = 0, nb - 1 do
        Bl[i] = P[i]:GetInverse()
        if not Bl[i] then return nil, "os " .. i .. " non inversible" end
    end
    -- plan de symétrie du maillage : normale = moyenne des écarts entre os opposés, passant par leurs milieux
    local n, c, k, ref = Vector(0, 0, 0), Vector(0, 0, 0), 0, nil
    for i = 0, nb - 1 do
        local j = cp[i]
        if j ~= i and i < j then
            local d = Bl[i]:GetTranslation() - Bl[j]:GetTranslation()
            ref = ref or d
            if d:Dot(ref) < 0 then d = -d end
            n = n + d
            c = c + (Bl[i]:GetTranslation() + Bl[j]:GetTranslation()) * 0.5
            k = k + 1
        end
    end
    if k == 0 or n:Length() < 1e-3 then return nil, "pas de plan de symétrie" end
    n:Normalize()
    c = c / k
    local t = n * (2 * c:Dot(n))
    local Sm = Matrix({{1 - 2 * n.x * n.x, -2 * n.x * n.y, -2 * n.x * n.z, t.x},
                       {-2 * n.y * n.x, 1 - 2 * n.y * n.y, -2 * n.y * n.z, t.y},
                       {-2 * n.z * n.x, -2 * n.z * n.y, 1 - 2 * n.z * n.z, t.z},
                       {0, 0, 0, 1}})
    local Cm, ecart = {}, 0
    for i = 0, nb - 1 do
        Cm[i] = P[cp[i]] * Sm * Bl[i]
        if cp[i] ~= i then ecart = math.max(ecart, (Bl[i]:GetTranslation() - Sm * Bl[cp[i]]:GetTranslation()):Length()) end
    end
    return Cm, ecart
end
local function InfosMiroir(ent)
    local mdl = ent:GetModel()
    if not mdl then return end
    local liaison = C.MIROIR_POSE_LIAISON ~= false
    local cle = mdl .. (liaison and "|liaison" or "|ragdoll")
    local inf = infosMiroir[cle]
    if inf ~= nil then return inf end
    local s = sondesMiroir[mdl]
    if not IsValid(s) then
        s = ClientsideModel(mdl, RENDERGROUP_OTHER)
        if not IsValid(s) then infosMiroir[cle] = false return false end
        s:SetNoDraw(true)
        sondesMiroir[mdl] = s
    end
    local seq = s:LookupSequence("ragdoll")
    if not seq or seq < 0 then seq = 0 end
    s:SetPos(vector_origin)
    s:SetAngles(angle_zero)
    if s:GetSequence() ~= seq then s:ResetSequence(seq) end
    s:SetCycle(0)
    s:SetPlaybackRate(0)
    s:InvalidateBoneCache()
    s:SetupBones()
    local nb = s:GetBoneCount() or 0
    if nb <= 0 then return end                          -- os pas encore chargés : réessayé plus tard
    -- un os sans peau ni usage (drapeaux 0 : doigts 3 et 4 des citoyens HL2 male_0x) n'a pas de matrice : il est
    -- sauté (avant : réessai sans fin, et aucun miroir sur ces modèles)
    local A, cp, Cm = {}, {}, {}
    for i = 0, nb - 1 do A[i] = s:GetBoneMatrix(i) end
    for i = 0, nb - 1 do
        local j = s:LookupBone((NomOppose(s:GetBoneName(i) or ""))) or i
        cp[i] = j
    end
    local Cl, ecartL = nil, -1
    if liaison then Cl, ecartL = CorrectionsLiaison(s, mdl, nb, cp) end
    local repli = (liaison and not Cl) and (", pose de liaison illisible : " .. tostring(ecartL)) or ""
    if not Cl then ecartL = -1 end
    if Cl then
        Cm = Cl
    else
        for i = 0, nb - 1 do if A[i] and A[cp[i]] then Cm[i] = A[cp[i]]:GetInverseTR() * S_LOC * A[i] end end
    end
    -- contrôle : la pose de référence doit être symétrique (mains à la même distance du plan)
    local iL, iR = s:LookupBone("ValveBiped.Bip01_L_Hand"), s:LookupBone("ValveBiped.Bip01_R_Hand")
    local ecart = (iL and iR and A[iL] and A[iR]) and (A[iR]:GetTranslation() - S_LOC * A[iL]:GetTranslation()):Length() or -1
    print(string.format("[Ark_Toshi] garde en miroir : %s, %d os, référence %s (écart de symétrie du maillage %.2f u), écart de symétrie des mains (ragdoll) %.2f u%s",
        mdl, nb, Cl and "pose de liaison" or "séquence ragdoll", ecartL, ecart, repli))
    inf = {cp = cp, C = Cm}
    infosMiroir[cle] = inf
    s:Remove()
    sondesMiroir[mdl] = nil
    return inf
end
Ark_Toshi.InfosMiroir = InfosMiroir

local function MatPrise(prise)
    local m = Matrix()
    m:SetAngles(prise.ang)
    m:SetTranslation(prise.pos)
    return m
end
local function VecRot(m, v) return m:GetForward() * v.x - m:GetRight() * v.y + m:GetUp() * v.z end
-- Matrice (os main droite du katana, en monde) qui pose la pointe selon f1, la largeur de la lame selon f2 et le centre
-- de la poignée en p (rotation propre par construction : deux trièdres directs)
local function MatLame(f1, f2, p)
    local A = C.CKATANA_AXES
    local e1 = A.pointe
    local e2 = (A.largeur - e1 * A.largeur:Dot(e1)):GetNormalized()
    local e3 = e1:Cross(e2)
    f1 = f1:GetNormalized()
    f2 = (f2 - f1 * f2:Dot(f1)):GetNormalized()
    local f3 = f1:Cross(f2)
    local cx = f1 * e1.x + f2 * e2.x + f3 * e3.x
    local cy = f1 * e1.y + f2 * e2.y + f3 * e3.y
    local cz = f1 * e1.z + f2 * e2.z + f3 * e3.z
    local h = A.poignee
    local m = Matrix()
    m:SetForward(cx)
    m:SetRight(-cy)
    m:SetUp(cz)
    m:SetTranslation(p - (cx * h.x + cy * h.y + cz * h.z))
    return m
end
-- Prise de garde en miroir, par main (modèle|main -> Matrix, relative à l'os de la main AFFICHÉE) : main droite = miroir
-- de la lame gauche de garde ; main gauche (deux lames) = miroir de la lame droite. Calculée une fois sur le vrai
-- modèle en miroir complet : lame non mirrorée (main opposée) -> pointe, largeur et poignée
-- réfléchies par le plan du miroir -> matrice propre, exprimée dans le repère de la main affichée.
local prisesMiroir = {}

local function MiroirOs(ent, nb)
    local w = ent.Ark_Toshi_Miroir
    if not w or w <= 0 then return end
    if not FenetreEcriture(ent) then return end
    local ref = C.MIROIR_POSE_LIAISON ~= false and "|liaison" or "|ragdoll"
    local inf = infosMiroir[(ent:GetModel() or "") .. ref]     -- calculé dans Think (pas de modèle créé pendant un calcul d'os)
    if not inf then return end
    local E = Matrix()
    E:SetAngles(Angle(0, ent:GetRenderAngles().y, 0))
    E:SetTranslation(ent:GetPos())
    local W = E * S_LOC * E:GetInverseTR()
    local orig, ecrit = {}, {}
    for i = 0, nb - 1 do orig[i] = ent:GetBoneMatrix(i) end
    for i = 0, nb - 1 do
        local bj, Ci = orig[inf.cp[i] or i], inf.C[i]
        if bj and Ci and Ecrivable(ent, i) then
            local m = W * bj * Ci
            if w < 1 and orig[i] then m = Melange({orig[i]:GetTranslation(), Quat(orig[i])}, m, w) end
            if Ecrire(ent, i, m) then ecrit[i] = m end
        end
    end
    if w < 1 then return end
    local K = Ark_Toshi.Combat
    local L = K and K.CFG and K.CFG.GARDE and K.CFG.GARDE.lame
    if not L then return end
    local A, N, P0 = C.CKATANA_AXES, E:GetRight(), E:GetTranslation()
    -- diagnostic (Ark_Toshi.DiagMiroir) : lame gauche non mirrorée, son miroir, main droite écrite
    if Ark_Toshi.DiagMiroir then
        local iL, iR = ent:LookupBone("ValveBiped.Bip01_L_Hand"), ent:LookupBone("ValveBiped.Bip01_R_Hand")
        if iL and iR and orig[iL] and ecrit[iR] then
            local Bb = Matrix(orig[iL])
            Bb:Mul(MatPrise(L.gauche))
            local function Ref(v) return v - N * (2 * v:Dot(N)) end
            ent.Ark_Toshi_DiagMiroir = {lameG = VecRot(Bb, A.pointe), miroir = Ref(VecRot(Bb, A.pointe)), N = N,
                mainEcrite = ecrit[iR]:GetForward(), mainEcritePos = ecrit[iR]:GetTranslation(), t = CurTime()}
        end
    end
    for _, main in ipairs({"R", "L"}) do
        local cle = (ent:GetModel() or "") .. ref .. "|" .. main
        if not prisesMiroir[cle] then
            local i = ent:LookupBone("ValveBiped.Bip01_" .. main .. "_Hand")
            local o = ent:LookupBone("ValveBiped.Bip01_" .. (main == "R" and "L" or "R") .. "_Hand")
            if i and o and ecrit[i] and orig[o] then
                local Bb = Matrix(orig[o])
                Bb:Mul(MatPrise(main == "R" and L.gauche or L.droite))
                local function Ref(v) return v - N * (2 * v:Dot(N)) end
                local ph = Bb * A.poignee
                local Mb = MatLame(Ref(VecRot(Bb, A.pointe)), Ref(VecRot(Bb, A.largeur)), P0 + Ref(ph - P0))
                prisesMiroir[cle] = ecrit[i]:GetInverseTR() * Mb
            end
        end
    end
end

-- Rappel d'os du VRAI modèle (miroir, puis hanche, bassin, dos, cou, épaules) : UN seul rappel, donc une seule passe
-- par calcul (un os refusé par le miroir n'est pas redemandé par les épaules). Défini plus bas, avec les retouches.
local RappelVrai
-- joueurs dont nous retouchons les os du vrai modèle : leur squelette complet est calculé par nous au début du rendu 3D
local retouches = {}

-- 17/12/2026 (FPS) : LISTE COMMUNE. Miroir, Épaules et Postures parcouraient chacun tous les joueurs du serveur à chaque
-- image pour n'en garder que quelques-uns. Une seule liste par image : tout joueur qu'un des trois peut retenir (en mode
-- combat, anim ou double en cours, retouche qui retombe), dans l'ordre de player.Iterator ; chaque crochet garde ses
-- propres tests. Refaite dès que l'image change, qu'un crochet la redemande (image qui n'avance pas : jeu réduit) ou
-- qu'une anim démarre entre deux crochets (ListeSale) : jamais un joueur en retard d'une image.
-- Rend {p = joueurs, t = leur table, m = leur mode (K.ModeBrut), c = en combat (K.EnCombat)} et leur nombre.
-- Interrupteur à 0 : tous les joueurs.
do
    local L, nb, image, lus = {p = {}, t = {}, m = {}, c = {}}, 0, -1, {}
    function Ark_Toshi.ListeCombat(qui)
        local n = FrameNumber()
        if n == image and not lus[qui] and not Ark_Toshi.ListeSale then
            lus[qui] = true
            return L, nb
        end
        image, Ark_Toshi.ListeSale = n, nil
        for k in pairs(lus) do lus[k] = nil end
        lus[qui] = true
        local K, tous = Ark_Toshi.Combat, not Ark_Toshi.Fond
        local ModeBrut = K and K.ModeBrut
        if not ModeBrut then tous = true end
        local actif = not Ark_Toshi.Actif or Ark_Toshi.Actif()      -- K.EnCombat = Actif() et mode autre que « main »
        local lp, lt, lm, lc, k = L.p, L.t, L.m, L.c, 0
        for _, ply in player.Iterator() do
            local t       -- entité invalide : lectures par __index, comme avant
            if LR.on then t = (LR.P.GetTable or LR.E.GetTable)(ply) or ply else t = ply:GetTable() or ply end
            local mode = ModeBrut and ModeBrut(ply)
            local garder = tous or mode ~= "main" or t.Ark_Toshi_Anim or t.Ark_Toshi_Proxy
            if not garder then
                local eL, eR = t.Ark_Toshi_EpL, t.Ark_Toshi_EpR
                garder = (t.Ark_Toshi_DosW or 0) > 0 or (t.Ark_Toshi_TeteW or 0) > 0 or (t.Ark_Toshi_GardeTeteW or 0) > 0
                    or (t.Ark_Toshi_Miroir or 0) > 0 or (eL and eL.force > 0) or (eR and eR.force > 0)
                -- hors de la liste : le relevé de vitesse par la position repart de zéro (Postures), comme avant
                if not garder and t.Ark_Toshi_PosPrec ~= nil then t.Ark_Toshi_PosPrec = nil end
            end
            if garder then
                k = k + 1
                lp[k], lt[k], lm[k] = ply, t, mode
                lc[k] = ModeBrut ~= nil and actif and mode ~= "main"
            end
        end
        for i = k + 1, nb do lp[i], lt[i], lm[i], lc[i] = nil, nil, nil, nil end
        nb = k
        return L, nb
    end
end

-- rappel d'os du vrai modèle (RappelVrai), posé une fois par joueur, dès qu'il entre en combat ou joue une anim
function Ark_Toshi.PoserRappelVrai(ply, t)
    if t.Ark_Toshi_MiroirRappel then return end
    ply:AddCallback("BuildBonePositions", RappelVrai)
    t.Ark_Toshi_MiroirRappel = true
end
-- 17/12/2026 (FPS) : depuis le 22/11 plus aucune famille de garde n'est en miroir (F.miroir, K.CFG.FAMILLES_GARDE) : la
-- cible vaut toujours 0, le poids reste à 0, et ce Think ne servait plus qu'à poser le rappel d'os et à lire d'avance
-- les corrections du miroir (pas à gauche : CoucheHaut). Épaules fait ces deux choses (Ark_Toshi.PasseEpaules) ; ce
-- Think sort. Il reprend tout seul si une famille redevient en miroir, si un poids a déjà monté, ou interrupteur à 0.
function Ark_Toshi.MiroirAuRepos(K)
    if not Ark_Toshi.Fond or not C.EPAULES or Ark_Toshi.MiroirVu then return false end
    for _, F in pairs(K.CFG and K.CFG.FAMILLES_GARDE or {}) do
        if F.miroir then return false end
    end
    return true
end

-- Poids du miroir (0 -> 1) : gestes de garde en cours (K.LameEnGarde). Fondu de C.FONDU_NATIF (comme le moteur entre
-- deux séquences). Figé tant qu'une posture au sabre (proxy) prend la suite de la garde et n'a pas encore pris sa pose
-- de départ sur le vrai modèle : sinon cette pose de départ serait déjà à moitié non mirrorée (saut).
hook.Add("Think", "Ark_Toshi_Miroir", function()
    local K = Ark_Toshi.Combat
    if not (K and K.LameEnGarde) then return end
    if Ark_Toshi.MiroirAuRepos(K) then return end       -- 17/12 (FPS) : aucune famille en miroir : rien à faire
    local dt = FrameTime()
    local L, nb = Ark_Toshi.ListeCombat("Miroir")
    for i = 1, nb do
        -- 16/11 : seulement les joueurs du combat (mode, anim en cours, miroir qui retombe) : avant, chaque joueur
        -- recevait le rappel d'os et un modèle de sonde (lecture du .mdl) dès qu'il entrait dans le champ
        local ply, t = L.p[i], L.t[i]
        if not (L.c[i] or t.Ark_Toshi_Anim or (t.Ark_Toshi_Miroir or 0) > 0) then continue end
        -- 21/11 (FPS du convoi) : dormant = jamais dessiné ; son poids reprend où il était à son retour
        if CLIENT and ply:IsDormant() then continue end
        Ark_Toshi.PoserRappelVrai(ply, t)
        if C.GARDE_MIROIR then InfosMiroir(ply) end
        local v = ply.Ark_Toshi_Miroir or 0
        local cible = (C.GARDE_MIROIR and K.LameEnGarde(ply)) and 1 or 0
        local st, p = ply.Ark_Toshi_Anim, ply.Ark_Toshi_Proxy
        if cible < v and st and st.posture and (not p or not p.map or (p.fondu and p.fondu.reel)) then
            cible = v
        elseif p and p.map and not p.prechauffe then
            v = cible                   -- vrai modèle caché par un proxy : son fondu fait la transition (pas de double fondu)
        end
        ply.Ark_Toshi_Miroir = math.Approach(v, cible, dt / C.FONDU_NATIF)
        if ply.Ark_Toshi_Miroir > 0 then
            retouches[ply] = true
            Ark_Toshi.MiroirVu = true       -- un poids a monté : ce crochet reste en marche jusqu'à la fin de la partie
        end
    end
end)

-- Épaules détendues (13/11, l'user : « les épaules quand tu ne fais rien sont pas bonnes aussi, elles sont trop hautes »,
-- et en garde l'épaule du bras qui tient le sabre) -------------------------------------------------------------------
-- Petite retouche PAR-DESSUS l'animation, au repos (posture au sabre) et en garde (C.EPAULES) : pour chaque côté, la
-- hauteur de la clavicule est mesurée (angle de la clavicule -> haut du bras avec l'axe du buste Spine4 -> Neck1) et
-- comparée à celle de la pose de liaison du modèle (épaules au naturel). Ce qui dépasse (moins une marge) est retiré en
-- tournant la clavicule vers le bas autour de sa base ; le bras et la main la suivent en translation (même orientation :
-- la lame reste dans la main, à son angle). 0 pendant les coups, dash et réactions ; fondu de C.EPAULES.fondu s.
local epaulesInfos = {}    -- modèle -> {s, n, cotes = {{nom, c, u, desc, e0}}} | false
local function InfosEpaules(ent, mdl)
    mdl = mdl or ent:GetModel()
    if not mdl then return end
    local inf = epaulesInfos[mdl]
    if inf ~= nil then return inf end
    local nb = ent:GetBoneCount() or 0
    if nb <= 0 then return end
    local s, n = ent:LookupBone("ValveBiped.Bip01_Spine4"), ent:LookupBone("ValveBiped.Bip01_Neck1")
    if not (s and n) then epaulesInfos[mdl] = false return false end
    local P = PosesLiaison(ent, mdl, nb)
    local function PosL(i) local ok, m = pcall(function() return P[i]:GetInverse() end) return ok and m and m:GetTranslation() end
    inf = {s = s, n = n, cotes = {}}
    for _, cote in ipairs({"L", "R"}) do
        local c, u = ent:LookupBone("ValveBiped.Bip01_" .. cote .. "_Clavicle"), ent:LookupBone("ValveBiped.Bip01_" .. cote .. "_UpperArm")
        if c and u then
            local desc = {}
            for i = 0, nb - 1 do
                local a = ent:GetBoneParent(i)
                while a and a >= 0 do
                    if a == c then desc[#desc + 1] = i break end
                    a = ent:GetBoneParent(a)
                end
            end
            local e0 = C.EPAULES and C.EPAULES.e0_defaut or -15
            local pc, pu, ps, pn = P and PosL(c), P and PosL(u), P and PosL(s), P and PosL(n)
            if pc and pu and ps and pn then
                e0 = math.deg(math.asin(math.Clamp((pu - pc):GetNormalized():Dot((pn - ps):GetNormalized()), -1, 1)))
            end
            inf.cotes[#inf.cotes + 1] = {nom = cote, c = c, u = u, desc = desc, e0 = e0}
        end
    end
    print(string.format("[Ark_Toshi] épaules détendues : %s, clavicules de liaison %s", mdl,
        table.concat((function() local t = {} for _, k in ipairs(inf.cotes) do t[#t + 1] = string.format("%s %.1f°", k.nom, k.e0) end return t end)(), ", ")))
    epaulesInfos[mdl] = inf
    return inf
end

-- rotation d'angle a (degrés) autour de l'axe unitaire x
-- 22/11 (fps) : SetUnpacked au lieu de Matrix({{...}} x4) : 1 objet cree au lieu de 6 (cinq tables), meme matrice au bit
-- (banc, 2000 cas). Toujours une matrice NEUVE : un appelant en multiplie deux (RotAxe(droite, ...) * R).
local function RotAxe(x, a)
    local r = math.rad(a)
    local c, s = math.cos(r), math.sin(r)
    local t = 1 - c
    local X, Y, Z = x.x, x.y, x.z
    local m = Matrix()
    m:SetUnpacked(c + t * X * X, t * X * Y - s * Z, t * X * Z + s * Y, 0,
                  t * X * Y + s * Z, c + t * Y * Y, t * Y * Z - s * X, 0,
                  t * X * Z - s * Y, t * Y * Z + s * X, c + t * Z * Z, 0,
                  0, 0, 0, 1)
    return m
end

-- corps : entité dont on écrit les os (vrai modèle ou corps du proxy) ; ply : joueur (état) ; f : poids (fondus du proxy)
local function EpaulesOs(corps, nb, ply, f)
    local E = C.EPAULES
    if not E or f <= 0 then return end
    local eL, eR = ply.Ark_Toshi_EpL, ply.Ark_Toshi_EpR
    if not ((eL and eL.force > 0.001) or (eR and eR.force > 0.001)) then return end
    local inf = epaulesInfos[corps:GetModel() or ""]
    if not inf then return end
    local ms, mn = corps:GetBoneMatrix(inf.s), corps:GetBoneMatrix(inf.n)
    if not (ms and mn) then return end
    local haut = mn:GetTranslation() - ms:GetTranslation()
    if haut:LengthSqr() < 1e-4 then return end
    haut:Normalize()
    local diag = Ark_Toshi.DiagEpaules and {}
    for _, k in ipairs(inf.cotes) do
        local etat = ply["Ark_Toshi_Ep" .. k.nom]
        local mc, mu = corps:GetBoneMatrix(k.c), corps:GetBoneMatrix(k.u)
        if etat and etat.force > 0.001 and mc and mu then
            local pc = mc:GetTranslation()
            local d = mu:GetTranslation() - pc
            local L = d:Length()
            if L > 0.01 then
                local dn = d / L
                local e = math.deg(math.asin(math.Clamp(dn:Dot(haut), -1, 1)))
                local baisse = math.min(math.max(e - k.e0 - etat.marge, 0), E.max or 25) * etat.force * f
                local axe = haut:Cross(dn)
                if diag then diag[k.nom] = {e = e - k.e0, b = baisse} end
                if baisse > 0.01 and axe:LengthSqr() > 1e-6 then
                    axe:Normalize()
                    local R = RotAxe(axe, baisse)
                    local m = Matrix(mc)
                    m:SetTranslation(vector_origin)
                    m = R * m
                    m:SetTranslation(pc)
                    if Ecrire(corps, k.c, m) then
                        local dep = R * d - d
                        for _, i in ipairs(k.desc) do
                            local mi = corps:GetBoneMatrix(i)
                            if mi then
                                mi:SetTranslation(mi:GetTranslation() + dep)
                                Ecrire(corps, i, mi)
                            end
                        end
                    end
                end
            end
        end
    end
    if diag then ply.Ark_Toshi_DiagEpaules = {corps = corps == ply and "vrai" or "proxy", L = diag.L, R = diag.R, f = f} end
end
Ark_Toshi.EpaulesOs = EpaulesOs

-- Dos en locomotion (14/11, l'user : « quand je marche j'ai un gros cul, je cambre ») : pendant la marche, la course et le
-- sprint du Kenjutsu classique (posture de locomotion), le haut du corps (Bip01_Spine et tout ce qui est au-dessus, bras et
-- lame compris) est redressé autour de la base de la colonne : la part de l'inclinaison avant (bassin -> Spine4, de profil)
-- au-delà de C.LOCOMOTION_DOS.max (°) est retirée à « force » (0 à 1). Jambes et bassin inchangés. false = aucune retouche.
local dosInfos = {}         -- modèle -> {p, s, s4, desc} | false
local function InfosDos(ent)
    local mdl = ent:GetModel()
    if not mdl then return end
    local inf = dosInfos[mdl]
    if inf ~= nil then return inf end
    local nb = ent:GetBoneCount() or 0
    if nb <= 0 then return end
    local p, s, s4 = ent:LookupBone("ValveBiped.Bip01_Pelvis"), ent:LookupBone("ValveBiped.Bip01_Spine"), ent:LookupBone("ValveBiped.Bip01_Spine4")
    if not (p and s and s4) then dosInfos[mdl] = false return false end
    local desc = {}
    for i = 0, nb - 1 do
        local a = i
        while a and a >= 0 do
            if a == s then desc[#desc + 1] = i break end
            a = ent:GetBoneParent(a)
        end
    end
    inf = {p = p, s = s, s4 = s4, desc = desc}
    dosInfos[mdl] = inf
    return inf
end
local function DosOs(corps, nb, ply, f)
    local D = C.LOCOMOTION_DOS
    local w = (ply.Ark_Toshi_DosW or 0) * (f or 1)
    if not D or w <= 0.001 then return end
    local inf = InfosDos(corps)
    if not inf then return end
    local mp, ms, ms4 = corps:GetBoneMatrix(inf.p), corps:GetBoneMatrix(inf.s), corps:GetBoneMatrix(inf.s4)
    if not (mp and ms and ms4) then return end
    local av = Angle(0, ply:IsPlayer() and ply:EyeAngles().y or ply:GetAngles().y, 0)
    local d = ms4:GetTranslation() - mp:GetTranslation()
    local exces = math.deg(math.atan2(d:Dot(av:Forward()), d.z)) - (D.max or 10)
    if exces <= 0 then return end
    -- rotation positive autour de l'axe « droite » : le haut du corps part en arrière
    local R = RotAxe(av:Right(), exces * (D.force or 0.7) * w)
    local pivot = ms:GetTranslation()
    for _, i in ipairs(inf.desc) do
        local mi = corps:GetBoneMatrix(i)
        if mi then
            local pos = mi:GetTranslation()
            local m = Matrix(mi)
            m:SetTranslation(vector_origin)
            m = R * m
            m:SetTranslation(pivot + R * (pos - pivot))
            Ecrire(corps, i, m)
        end
    end
end
Ark_Toshi.DosOs = DosOs

-- Bassin en locomotion (14/11, l'user : « je cambre trop », « peur de bomber le torse ») : mesuré de profil au banc, la
-- marche / course / sprint du classique a le bassin basculé vers l'AVANT de 30 à 45° de plus que la marche de GMod (axe
-- bassin -> Spine : +14 / +27 / +25° contre -20 / -16 / -13°) : fesses en arrière. Correction à la BASE : l'orientation du
-- bassin seule est basculée vers l'arrière jusqu'à C.LOCOMOTION_BASSIN.cible (°), à « force » (0 à 1) ; colonne, haut du
-- dos, tête et cuisses ne bougent pas (pas de torse bombé). false = anim telle quelle.
local bassinInfos = {}      -- modèle -> {p, s} | false
local function Penche(a, b, av)
    local d = b - a
    return math.deg(math.atan2(d:Dot(av), d.z))
end
Ark_Toshi.Penche = Penche
local function BassinOs(corps, nb, ply, f)
    local B = C.LOCOMOTION_BASSIN
    local w = (ply.Ark_Toshi_DosW or 0) * (f or 1)
    if not B or w <= 0.001 then return end
    local mdl = corps:GetModel() or ""
    local inf = bassinInfos[mdl]
    if inf == nil then
        local p, s = corps:LookupBone("ValveBiped.Bip01_Pelvis"), corps:LookupBone("ValveBiped.Bip01_Spine")
        inf = (p and s) and {p = p, s = s} or false
        bassinInfos[mdl] = inf
    end
    if not inf then return end
    local mp, ms = corps:GetBoneMatrix(inf.p), corps:GetBoneMatrix(inf.s)
    if not (mp and ms) then return end
    local an = Angle(0, ply:IsPlayer() and ply:EyeAngles().y or ply:GetAngles().y, 0)
    local pp = mp:GetTranslation()
    local P = Penche(pp, ms:GetTranslation(), an:Forward())
    local d = math.max(0, P - (B.cible or -15)) * (B.force or 1) * w
    ply.Ark_Toshi_DiagBassin = {P = P, d = d}
    if d <= 0.01 then return end
    -- rotation positive autour de « droite » : vers l'arrière ; orientation du bassin seule (ses enfants restent en place)
    local R = RotAxe(an:Right(), d)
    local m = Matrix(mp)
    m:SetTranslation(vector_origin)
    m = R * m
    m:SetTranslation(pp)
    Ecrire(corps, inf.p, m)
end
Ark_Toshi.BassinOs = BassinOs

-- Redressement à la hanche (14/11, avis de l'user sur la planche : bascule du bassin seul = « trop avancé », ceinture
-- poussée en avant) : bassin ET tout le haut du corps (Spine et au-dessus, bras, tête, lame) tournent d'un bloc vers
-- l'arrière autour du centre des hanches (milieu des deux cuisses) : la forme de la colonne ne change pas (ni torse bombé
-- ni dos rond), les fesses rentrent sans que la ceinture avance, les jambes ne bougent pas. Angle = (inclinaison du bassin
-- - cible) x force. C.LOCOMOTION_HANCHE = false : rien.
local hancheInfos = {}      -- modèle -> {p, s, cg, cd, bloc} | false
local function InfosHanche(ent)
    local mdl = ent:GetModel()
    if not mdl then return end
    local inf = hancheInfos[mdl]
    if inf ~= nil then return inf end
    local nb = ent:GetBoneCount() or 0
    if nb <= 0 then return end
    local Lb = function(n) return ent:LookupBone("ValveBiped.Bip01_" .. n) end
    local p, s, cg, cd = Lb("Pelvis"), Lb("Spine"), Lb("L_Thigh"), Lb("R_Thigh")
    if not (p and s and cg and cd) then hancheInfos[mdl] = false return false end
    local bloc = {p}
    for i = 0, nb - 1 do
        local a = i
        while a and a >= 0 do
            if a == s then bloc[#bloc + 1] = i break end
            a = ent:GetBoneParent(a)
        end
    end
    inf = {p = p, s = s, cg = cg, cd = cd, bloc = bloc}
    hancheInfos[mdl] = inf
    return inf
end
local function HancheOs(corps, nb, ply, f)
    local Hc = C.LOCOMOTION_HANCHE
    local w = (ply.Ark_Toshi_DosW or 0) * (f or 1)
    if not Hc or w <= 0.001 then return end
    local inf = InfosHanche(corps)
    if not inf then return end
    local mp, ms, mg, md = corps:GetBoneMatrix(inf.p), corps:GetBoneMatrix(inf.s), corps:GetBoneMatrix(inf.cg), corps:GetBoneMatrix(inf.cd)
    if not (mp and ms and mg and md) then return end
    local an = Angle(0, ply:IsPlayer() and ply:EyeAngles().y or ply:GetAngles().y, 0)
    local P = Ark_Toshi.Penche(mp:GetTranslation(), ms:GetTranslation(), an:Forward())
    local d = math.max(0, P - (Hc.cible or -15)) * (Hc.force or 0.4) * w
    ply.Ark_Toshi_DiagBassin = {P = P, d = d}
    if d <= 0.01 then return end
    local pivot = (mg:GetTranslation() + md:GetTranslation()) / 2
    local R = RotAxe(an:Right(), d)            -- positif : vers l'arrière
    for _, i in ipairs(inf.bloc) do
        local mi = corps:GetBoneMatrix(i)
        if mi then
            local pos = mi:GetTranslation()
            local m = Matrix(mi)
            m:SetTranslation(vector_origin)
            m = R * m
            m:SetTranslation(pivot + R * (pos - pivot))
            Ecrire(corps, i, m)
        end
    end
end
Ark_Toshi.HancheOs = HancheOs

-- Cou (14/11, l'user : « en double saut, la tête se tord vers l'arrière ») : mesuré au banc, pendant le double saut le cou
-- plie de ~50° (anim arkaia_m_jump_vertical sur le modèle du joueur), quelle que soit la visée (vers le bas comme vers le
-- haut) ; au repos ~23°. Pendant une anim du combat jouée sur le vrai modèle et en l'air en mode combat, la pliure
-- cou -> tête au-delà de C.TETE_MAX (°) est ramenée à ce maximum. false = rien.
-- Retours 6 (2), 16/11 (Toshi : « quand je mets la garde et que je tourne autour, la tête est décalée ») :
--  * la pliure était retirée en tournant la TÊTE seule autour de la base du cou : le cou (Neck1) gardait sa direction,
--    donc le haut du cou du maillage restait où était la tête, et la tête s'en écartait de 2 x longueur du cou x
--    sin(excès / 2) (1,4 u pour 20° d'excès, cou de 4 u). Le cou et la tête tournent maintenant d'un bloc autour de sa base :
--    la tête reste au bout du cou, la pliure s'arrête à la borne ;
--  * en garde sur le vrai modèle (une lame, poings, Kenjutsu Expert), la tête suivait la visée par le moteur (pose
--    head_yaw = visée - lacet des pieds, qui traînent jusqu'à 45° derrière quand la caméra tourne autour du perso), puis
--    le miroir de la garde à une lame la retournait : la tête regardait du côté OPPOSÉ à la visée. Le lacet de la tête
--    est donc repris ici, dans le repère du corps AFFICHÉ (lacet de rendu du vrai modèle, celui du miroir ; angles du
--    corps pour un corps proxy) : visée - corps bornée à ±C.TETE_MAX, partagée cou 40 % / tête 60 % (chacun autour de sa
--    base : rien ne se détache) ; la pliure est bornée elle aussi pendant la garde. Poids Ark_Toshi_GardeTeteW (Think des
--    épaules, fondu C.EPAULES.fondu). Banc : section AR.
local teteInfos = {}        -- modèle -> {s4, n, h, desc, descN} | false
local function InfosTete(ent)
    local mdl = ent:GetModel()
    if not mdl then return end
    local inf = teteInfos[mdl]
    if inf ~= nil then return inf end
    local nb = ent:GetBoneCount() or 0
    if nb <= 0 then return end
    local s4, n, h = ent:LookupBone("ValveBiped.Bip01_Spine4"), ent:LookupBone("ValveBiped.Bip01_Neck1"), ent:LookupBone("ValveBiped.Bip01_Head1")
    if not (s4 and n and h) then teteInfos[mdl] = false return false end
    local desc, descN = {}, {}
    for i = 0, nb - 1 do
        local a = i
        while a and a >= 0 do
            if a == h then desc[#desc + 1] = i end
            if a == n then descN[#descN + 1] = i break end
            a = ent:GetBoneParent(a)
        end
    end
    inf = {s4 = s4, n = n, h = h, desc = desc, descN = descN}
    teteInfos[mdl] = inf
    return inf
end
-- os de la liste tournés de R autour de la base de l'os « pivot » (lue avant d'écrire)
-- 22/11 (fps) : matrices de travail reutilisees et translation en nombres : 1 objet par os (la lecture de l'os) au
-- lieu de 7 ; ecart au banc <= 1e-4 u (arrondis float32 de l'ancienne version). Ecrire copie la matrice (SetBoneMatrix).
local TournerTete
do
local M, W, V = Matrix(), Matrix(), Vector()
function TournerTete(corps, liste, R, pivot)
    local mp = corps:GetBoneMatrix(pivot)
    if not mp then return end
    local px, py, pz = mp:GetField(1, 4), mp:GetField(2, 4), mp:GetField(3, 4)
    local r11, r12, r13 = R:GetField(1, 1), R:GetField(1, 2), R:GetField(1, 3)
    local r21, r22, r23 = R:GetField(2, 1), R:GetField(2, 2), R:GetField(2, 3)
    local r31, r32, r33 = R:GetField(3, 1), R:GetField(3, 2), R:GetField(3, 3)
    for _, i in ipairs(liste) do
        local mi = corps:GetBoneMatrix(i)
        if mi then
            local dx, dy, dz = mi:GetField(1, 4) - px, mi:GetField(2, 4) - py, mi:GetField(3, 4) - pz
            M:Set(mi)
            M:SetTranslation(vector_origin)
            W:Set(R)
            W:Mul(M)
            V:SetUnpacked(px + r11 * dx + r12 * dy + r13 * dz, py + r21 * dx + r22 * dy + r23 * dz,
                pz + r31 * dx + r32 * dy + r33 * dz)
            W:SetTranslation(V)
            Ecrire(corps, i, W)
        end
    end
end
end
-- lacet du visage (avant = -Y local de Head1, comme RegardOs) dans le repère du corps affiché ; nil si le visage regarde
-- le sol ou le ciel
local function LacetVisage(mh, yCorps)
    local face = mh:GetRight()
    face.z = 0
    if face:LengthSqr() <= 0.04 then return end
    return math.AngleDifference(face:Angle().y, yCorps)
end
local function TeteOs(corps, nb, ply, f)
    local maxi = C.TETE_MAX
    f = f or 1
    local wg = (ply.Ark_Toshi_GardeTeteW or 0) * f
    local w = math.max(ply.Ark_Toshi_TeteW or 0, ply.Ark_Toshi_GardeTeteW or 0) * f
    if not maxi or w <= 0.001 then return end
    local inf = InfosTete(corps)
    if not inf then return end
    -- 1. pliure du cou bornée : cou et tête d'un bloc autour de la base du cou
    local m4, mn, mh = corps:GetBoneMatrix(inf.s4), corps:GetBoneMatrix(inf.n), corps:GetBoneMatrix(inf.h)
    if not (m4 and mn and mh) then return end
    -- 22/11 (fps) : axes du cou et de la tête en nombres (plus de GetTranslation ni d'opération de Vector)
    local nx, ny, nz = mn:GetField(1, 4), mn:GetField(2, 4), mn:GetField(3, 4)
    local cx, cy, cz = nx - m4:GetField(1, 4), ny - m4:GetField(2, 4), nz - m4:GetField(3, 4)
    local tx, ty, tz = mh:GetField(1, 4) - nx, mh:GetField(2, 4) - ny, mh:GetField(3, 4) - nz
    local lc, lt = cx * cx + cy * cy + cz * cz, tx * tx + ty * ty + tz * tz
    if lc < 1e-4 or lt < 1e-4 then return end
    lc, lt = math.sqrt(lc), math.sqrt(lt)
    cx, cy, cz = cx / lc, cy / lc, cz / lc
    tx, ty, tz = tx / lt, ty / lt, tz / lt
    local exces = math.deg(math.acos(math.Clamp(cx * tx + cy * ty + cz * tz, -1, 1))) - maxi
    if exces > 0 then
        local ax, ay, az = ty * cz - tz * cy, tz * cx - tx * cz, tx * cy - ty * cx   -- ramener le cou (et la tête au bout) vers l'axe du buste
        local la = ax * ax + ay * ay + az * az
        if la > 1e-6 then
            la = math.sqrt(la)
            TournerTete(corps, inf.descN, RotAxe(Vector(ax / la, ay / la, az / la), exces * w), inf.n)
        end
    end
    -- 2. en garde : lacet de la tête repris dans le repère du corps affiché, visée bornée à ±C.TETE_MAX ; rotation autour de
    -- l'axe du buste (Spine4 -> Neck1) : la pliure ne change plus. Buste penché, visage tourné vers le sol : un tour autour
    -- de cet axe ne tourne pas le visage d'autant à l'horizontale ; jusqu'à 4 passes, chacune corrigée du gain mesuré
    if wg <= 0.001 or not ply.EyeAngles then return end
    local dc = Vector(cx, cy, cz)                 -- axe du buste (Spine4 -> Neck1), normé
    local yCorps = (corps == ply and corps.GetRenderAngles) and corps:GetRenderAngles().y or corps:GetAngles().y
    local actuel = LacetVisage(corps:GetBoneMatrix(inf.h) or mh, yCorps)
    if not actuel then return end
    local voulu = actuel + math.AngleDifference(math.Clamp(math.AngleDifference(ply:EyeAngles().y, yCorps), -maxi, maxi), actuel) * wg
    local gain = 1
    for _ = 1, 4 do
        local reste = math.AngleDifference(voulu, actuel)
        if math.abs(reste) <= 0.05 then return end
        local c = reste / gain
        TournerTete(corps, inf.descN, RotAxe(dc, c * 0.4), inf.n)
        TournerTete(corps, inf.desc, RotAxe(dc, c * 0.6), inf.h)
        local m2 = corps:GetBoneMatrix(inf.h)
        local apres = m2 and LacetVisage(m2, yCorps)
        if not apres then return end
        gain = math.Clamp(math.AngleDifference(apres, actuel) / c, 0.3, 3)
        actuel = apres
    end
end
Ark_Toshi.TeteOs = TeteOs

-- 15/11 (l'user : « quand je cours en sprint taijutsu, la tête ne regarde pas là où je vise » ; puis « tu as abusé sur l'orientation
-- de la tête, humainement possible ») : en garde taijutsu expert et pendant la locomotion du Taijutsu, le haut du corps se tourne vers
-- la visée comme un humain : écart visée - bassin borné à ±REGARD_MAX (au-delà, le bassin est entraîné : garde à l'arrêt) ;
-- l'écart visée - visage de l'anim est partagé PROPORTIONNELLEMENT : tête + cou au plus ±REGARD_TETE par rapport au
-- buste (cou 40 %, tête 60 %), le reste au buste, au plus ±REGARD_BUSTE (Spine1 30 %, Spine2 30 %, Spine4 40 %) ; tangage = moitié de la
-- visée, au plus ±REGARD_TANGAGE (cou 40 %, tête 60 %). Avant du visage = -Y local de Head1 ; avant du buste = perpendiculaire
-- à la ligne des épaules. Poids lissé (Ark_Toshi_RegardW, fondu 0,15 s).
local REGARD_MAX, REGARD_TETE, REGARD_BUSTE, REGARD_TANGAGE = 80, 45, 50, 30
local regardInfos = {}       -- modèle -> {os = {nom -> index}, desc = {index -> {descendants}}} | false
local NOMS_REGARD = {"ValveBiped.Bip01_Spine1", "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_Neck1",
                     "ValveBiped.Bip01_Head1", "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_R_UpperArm"}
local function InfosRegard(ent)
    local mdl = ent:GetModel()
    if not mdl then return end
    local inf = regardInfos[mdl]
    if inf ~= nil then return inf end
    local nb = ent:GetBoneCount() or 0
    if nb <= 0 then return end
    inf = {os = {}, desc = {}}
    for _, n in ipairs(NOMS_REGARD) do
        local i = ent:LookupBone(n)
        if not i then regardInfos[mdl] = false return false end
        inf.os[n] = i
        inf.desc[i] = {}
    end
    for i = 0, nb - 1 do
        local a = i
        while a and a >= 0 do
            if inf.desc[a] then table.insert(inf.desc[a], i) end
            a = ent:GetBoneParent(a)
        end
    end
    regardInfos[mdl] = inf
    return inf
end
-- rotation R autour du point « pivot » de l'os i et de ses descendants (matrices de travail M)
local function TournerOs(M, liste, R, pivot)
    for _, i in ipairs(liste) do
        local mi = M[i]
        if mi then
            local pos = mi:GetTranslation()
            local m = Matrix(mi)
            m:SetTranslation(vector_origin)
            m = R * m
            m:SetTranslation(pivot + R * (pos - pivot))
            M[i] = m
        end
    end
end
local HAUT = Vector(0, 0, 1)
-- borne douce : x inchangé jusqu'à 70 % de la borne, puis approche asymptotique (aucune cassure)
local function Doux(x, lo, hi)
    if x > 0 then
        if hi <= 0.5 then return math.min(x, math.max(hi, 0)) end
        local k = 0.7 * hi
        if x <= k then return x end
        return k + (hi - k) * math.tanh((x - k) / (hi - k))
    else
        if lo >= -0.5 then return math.max(x, math.min(lo, 0)) end
        local k = 0.7 * lo
        if x >= k then return x end
        return k + (lo - k) * math.tanh((x - k) / (lo - k))
    end
end
local RegardOs
do
-- os tournés par RegardOs et leur part : tables faites une fois (22/11, fps), dans ce bloc (limite de 200 locales du fichier)
local REGARD_BUSTE_OS = {{"ValveBiped.Bip01_Spine1", 0.3}, {"ValveBiped.Bip01_Spine2", 0.3}, {"ValveBiped.Bip01_Spine4", 0.4}}
local REGARD_COU_OS = {{"ValveBiped.Bip01_Neck1", 0.4}, {"ValveBiped.Bip01_Head1", 0.6}}
function RegardOs(corps, nb, ply, f)
    local w = (ply.Ark_Toshi_RegardW or 0) * (f or 1)
    if w <= 0.001 or not ply:IsPlayer() then return end
    local inf = InfosRegard(corps)
    if not inf then return end
    local O = inf.os
    local M = {}
    for _, i in ipairs(inf.desc[O["ValveBiped.Bip01_Spine1"]]) do M[i] = corps:GetBoneMatrix(i) end
    local mh, mg, md = M[O["ValveBiped.Bip01_Head1"]], M[O["ValveBiped.Bip01_L_UpperArm"]], M[O["ValveBiped.Bip01_R_UpperArm"]]
    if not (mh and mg and md and M[O["ValveBiped.Bip01_Neck1"]]) then return end
    local ph = mh:GetTranslation()
    local face = LocalToWorld(Vector(0, -10, 0), angle_zero, ph, mh:GetAngles()) - ph
    face.z = 0
    local epaules = mg:GetTranslation() - md:GetTranslation()
    epaules.z = 0
    if face:LengthSqr() < 1e-4 or epaules:LengthSqr() < 1e-4 then return end
    local yFace, yBuste, yCorps = face:Angle().y, epaules:Angle().y - 90, corps:GetAngles().y
    local ea = ply:EyeAngles()
    local yCible = yCorps + math.Clamp(math.AngleDifference(ea.y, yCorps), -REGARD_MAX, REGARD_MAX)
    -- écart visée - visage de l'anim (pose du jeu = neutre), partagé : tête + cou = écart x 45/80 (au plus ±45), buste = le
    -- reste (au plus ±REGARD_BUSTE) : la visée tout à fait de côté n'est jamais rattrapée par la tête seule
    -- torsion tête / buste de l'anim (garde taijutsu expert : buste de profil, tête de face, ~58°) : la torsion finale ne dépasse
    -- jamais max(±REGARD_TETE, celle de l'anim) ; la tête approche ses limites en douceur, le buste prend le reste
    local ecart = math.AngleDifference(yCible, yFace)
    local tAnim = math.AngleDifference(yFace, yBuste)
    local L = math.max(REGARD_TETE, math.abs(tAnim))
    local tete = Doux(ecart * REGARD_TETE / REGARD_MAX, -L - tAnim, L - tAnim)
    local buste = Doux(ecart - tete, -REGARD_BUSTE, REGARD_BUSTE) * w
    local rotTete = tete * w
    local tg = math.Clamp(ea.p * 0.5, -REGARD_TANGAGE, REGARD_TANGAGE) * w
    -- 22/11 (fps) : texte de diagnostic fabriqué seulement quand le banc le demande (Ark_Toshi.DiagManipOn), plus à chaque
    -- calcul d'os de chaque corps
    if Ark_Toshi.DiagManipOn then
        Ark_Toshi.DiagRegard = string.format("face %.0f buste %.0f cible %.0f tete %.0f torse %.0f", math.AngleDifference(yFace, yCorps),
            math.AngleDifference(yBuste, yCorps), math.AngleDifference(yCible, yCorps), tete, buste)
    end
    -- buste : Spine1 30 %, Spine2 30 %, Spine4 40 %
    for _, p in ipairs(REGARD_BUSTE_OS) do
        local i = O[p[1]]
        if M[i] and math.abs(buste * p[2]) > 0.01 then TournerOs(M, inf.desc[i], RotAxe(HAUT, buste * p[2]), M[i]:GetTranslation()) end
    end
    -- cou 40 %, tête 60 % (lacet puis tangage autour de l'axe droit de la visée)
    local droite = Angle(0, yCible, 0):Right()
    for _, p in ipairs(REGARD_COU_OS) do
        local i = O[p[1]]
        if M[i] then
            local R = RotAxe(HAUT, rotTete * p[2])
            if math.abs(tg) > 0.05 then R = RotAxe(droite, -tg * p[2]) * R end
            TournerOs(M, inf.desc[i], R, M[i]:GetTranslation())
        end
    end
    -- diagnostic (banc) : torsion finale tête / buste (visage - perpendiculaire aux épaules)
    if Ark_Toshi.DiagManipOn then
        local h2, g2, d2 = M[O["ValveBiped.Bip01_Head1"]], M[O["ValveBiped.Bip01_L_UpperArm"]], M[O["ValveBiped.Bip01_R_UpperArm"]]
        local f2 = LocalToWorld(Vector(0, -10, 0), angle_zero, h2:GetTranslation(), h2:GetAngles()) - h2:GetTranslation()
        local e2 = g2:GetTranslation() - d2:GetTranslation()
        Ark_Toshi.DiagRegard = Ark_Toshi.DiagRegard .. string.format(" | torsion_finale %.0f (anim %.0f)", math.AngleDifference(f2:Angle().y, e2:Angle().y - 90), math.AngleDifference(yFace, yBuste))
    end
    for i, m in pairs(M) do Ecrire(corps, i, m) end
end
end
Ark_Toshi.RegardOs = RegardOs

-- 17/12/2026 (FPS) : LA POSTURE N'EST PLUS CHERCHÉE DEUX FOIS. Épaules demandait K.PostureVoulue (une vingtaine de tests)
-- pour chaque joueur du combat, juste après que Postures l'a demandée pour le même joueur à la même image. Il ne lui faut
-- qu'un oui ou un non (« une posture est voulue ») : Postures le laisse dans la table du joueur (Ark_Toshi_VoulN, l'image ;
-- Ark_Toshi_VoulOui, la réponse) et Épaules le relit, sans rien changer à ce qui se voit :
--  * Postures demande l'allure AFFICHÉE (marche fluide : marge et tenue), Épaules l'allure BRUTE. Les deux réponses ne
--    peuvent différer que par la course rapide et par « à l'arrêt ou en marche » : si l'une des deux diffère à cette
--    image (Ark_Toshi.MemeReponse), la demande complète est refaite, comme avant ;
--  * pendant un geste (coup, dash, parade), Postures ne demande rien : la demande complète est refaite. Elle seule lance
--    K.OublierAir (l'air oublié après un geste) et date Ark_Toshi_TechniqueVue.
-- Réponse d'une autre image, ou interrupteur à 0 : demande complète.
function Ark_Toshi.MemeReponse(ply)
    local K = Ark_Toshi.Combat
    if not K.MarcheFluide() then return true end
    local rapide = K.CourseRapideAffichee(ply)
    if rapide == nil then return true end                       -- arrêtée avant la course rapide : même raison des deux côtés
    if (rapide == true) ~= (K.CourseRapide(ply) == true) then return false end
    if rapide then return true end
    local _, allure = Ark_Toshi.AllureAffichee(ply)
    if allure == nil then return true end                       -- arrêtée avant l'allure : même raison des deux côtés
    return (allure ~= "arret") == (Ark_Toshi.Vitesse(ply):Length2DSqr() > K.CFG.VITESSE_POSTURE ^ 2)
end

-- Cibles par côté : repos (posture au sabre voulue) ou garde (bras de la lame / l'autre) ; rien sinon
local function CiblesEpaules(ply, t)
    local E, K = C.EPAULES, Ark_Toshi.Combat
    if not E or not K then return end
    if K.LameEnGarde and K.LameEnGarde(ply) then
        local lame = C.GARDE_MIROIR and "R" or "L"
        return lame == "L" and E.garde.lame or E.garde.autre, lame == "R" and E.garde.lame or E.garde.autre
    end
    -- 14/11 : aussi pendant les coups du Kenjutsu classique (C.EPAULES.coups)
    local st = ply.Ark_Toshi_Anim
    if st and E.coups and E.coups[st.seq] then return E.repos, E.repos end
    if Ark_Toshi.Fond and t.Ark_Toshi_VoulN == FrameNumber() and (not st or st.posture) and Ark_Toshi.MemeReponse(ply) then
        if t.Ark_Toshi_VoulOui then return E.repos, E.repos end
        return
    end
    if Ark_Toshi.PostureVoulue and Ark_Toshi.PostureVoulue(ply) then return E.repos, E.repos end
end

RappelVrai = function(ent, nb)
    if not FenetreEcriture(ent) then return end
    NouvellePasse()
    pcall(MiroirOs, ent, nb)
    pcall(HancheOs, ent, nb, ent, 1)
    pcall(BassinOs, ent, nb, ent, 1)
    pcall(DosOs, ent, nb, ent, 1)
    pcall(TeteOs, ent, nb, ent, 1)
    pcall(EpaulesOs, ent, nb, ent, 1)
end

local function AvancerEpaule(e, cible, vf)
    local fc = cible and (cible.force or 1) or 0
    local mc = cible and (cible.marge or 0) or e.marge
    e.force = math.Approach(e.force, fc, vf)
    e.marge = math.Approach(e.marge, mc, vf * 30)
end

-- 08/12 (FPS de la guerre, 74 joueurs ; profil client de 10 s chez 3 joueurs : Epaules + Postures + Proxy = 1,0 à 2,0 ms
-- par image) : CADENCE DES JOUEURS ÉLOIGNÉS. Ces Think passaient à chaque image sur tous les joueurs du combat, même à
-- 3 000 u ou dans le dos de la caméra. Désormais, par joueur et par image (CLIENT seulement ; le serveur ne change pas) :
--  * le sien, ceux à moins de 600 u de la caméra, et tous quand la vue de l'image n'est pas connue : à chaque image,
--    avec FrameTime() comme avant (résultat identique) ;
--  * dans le champ (cône de 75°, celui du tri des doubles plus bas) : ce qui se voit image par image (pose du double, pas
--    de la locomotion) reste à chaque image ; les états (fondus des épaules, choix de la posture) passent une image sur 2
--    jusqu'à 2 000 u, une sur 3 au-delà ;
--  * hors du champ, ou au-delà de 3 500 u (doubles déjà calculés par le moteur seul, Ark_Toshi_Rendu3D) : tout, une image
--    sur 4.
-- Jamais plus de 0,2 s entre deux passages (fraîcheur de 0,25 à 0,5 s des relevés : allure, vitesse, lacet). Les joueurs
-- sont étalés sur les images (index de l'entité). Le temps sauté est rattrapé au passage suivant : somme exacte des
-- FrameTime depuis le dernier passage (mêmes fondus, même pas) ; reprise après plus de 0,35 s d'absence : FrameTime().
-- Rangés dans Ark_Toshi (Ark_Toshi.Cadence, Ark_Toshi.OeilTri) : le fichier est à la limite des 200 locaux du bloc principal.
do
    local oeilTri = {image = -10}   -- vue principale de la dernière image (pos, dir) : RenderScene « Ark_Toshi_TriOeil »
    Ark_Toshi.OeilTri = oeilTri
    local PRES2, MOYEN2, LOIN2, CONE = 600 * 600, 2000 * 2000, 3500 * 3500, 0.25
    local horloge, horlogeN = 0, -1     -- somme des FrameTime, comptée une fois par image
    -- périodes (en images) de ce joueur à cette image, lues une fois par image : kc = états, kv = ce qui se voit
    local function Periodes(ent, t, n, ft)
        if t.Ark_Toshi_CadN == n then return t.Ark_Toshi_CadC, t.Ark_Toshi_CadV end
        local kc, kv = 1, 1
        local o = oeilTri
        if o.pos and n - o.image <= 1 and ent ~= LocalPlayer() then
            local d = ent:GetPos()              -- vecteur neuf : soustrait sur place
            d:Sub(o.pos)
            local l2 = d:LengthSqr()
            if l2 > PRES2 then
                if l2 > LOIN2 or d:Dot(o.dir) < CONE * math.sqrt(l2) then kc, kv = 4, 4
                elseif l2 > MOYEN2 then kc = 3
                else kc = 2 end
                local kmax = math.max(1, math.floor(0.2 / math.max(ft, 0.001)))
                if kc > kmax then kc = kmax end
                if kv > kmax then kv = kmax end
            end
        end
        t.Ark_Toshi_CadN, t.Ark_Toshi_CadC, t.Ark_Toshi_CadV = n, kc, kv
        return kc, kv
    end
    -- temps à avancer pour ce joueur dans ce Think (cle : son dernier passage), ou nil : pas à cette image
    function Ark_Toshi.Cadence(ent, t, cle, visuel)
        local ft = FrameTime()
        if not CLIENT then return ft end
        local n = FrameNumber()
        if n ~= horlogeN then horlogeN, horloge = n, horloge + ft end
        local kc, kv = Periodes(ent, t, n, ft)
        local k = visuel and kv or kc
        if k > 1 and (n + ent:EntIndex()) % k ~= 0 then return nil end
        local der = t[cle]
        t[cle] = horloge
        local dt = der and horloge - der or ft
        if dt < ft * 1.5 or dt > 0.35 then dt = ft end     -- image suivante (ou longue absence) : FrameTime exact
        return dt
    end
end

-- 17/12/2026 (FPS) : la passe d'Épaules tourne à la fin du Think des postures, sur les réponses de la même image
-- (Ark_Toshi.MemeReponse) : l'ordre des crochets d'un même évènement n'est pas garanti. Le crochet Ark_Toshi_Epaules la
-- fait lui-même si Postures ne l'a pas faite à cette image ni à la précédente (absent, en erreur, interrupteur à 0).
function Ark_Toshi.PasseEpaules()
    local E = C.EPAULES
    if not E then return end
    local Cadence = Ark_Toshi.Cadence
    local dt = FrameTime()
    local fondu = math.max(E.fondu or 0.2, 0.01)
    local vf = dt / fondu
    -- 06/12 (FPS, profil de 14 joueurs : 0,3 à 0,5 ms par image, même sans personne en combat ; aussi à chaque tick du
    -- serveur) : le tri lit les champs du joueur dans sa table (1 appel au lieu de 7 passages par __index) et parcourt la
    -- liste sans la recopier (player.Iterator). Mêmes tests, même ordre, mêmes joueurs retenus.
    -- 17/12 (FPS) : parmi ceux de la liste commune de l'image (Ark_Toshi.ListeCombat).
    local L, nb = Ark_Toshi.ListeCombat("Epaules")
    local KM = Ark_Toshi.Combat
    local auRepos = KM ~= nil and KM.LameEnGarde ~= nil and Ark_Toshi.MiroirAuRepos(KM)
    for i = 1, nb do
        -- 16/11 : seulement les joueurs du combat, et ceux dont une retouche retombe encore
        local ply, t = L.p[i], L.t[i]
        local eL0, eR0 = t.Ark_Toshi_EpL, t.Ark_Toshi_EpR
        local combat = L.c[i]
        if not (combat or t.Ark_Toshi_Anim or (t.Ark_Toshi_DosW or 0) > 0
                or (t.Ark_Toshi_TeteW or 0) > 0 or (t.Ark_Toshi_GardeTeteW or 0) > 0 or (eL0 and eL0.force > 0)
                or (eR0 and eR0.force > 0)) then continue end
        -- 21/11 (FPS du convoi) : dormant = jamais dessiné ; ses retouches reprennent où elles étaient à son retour
        if CLIENT and ply:IsDormant() then continue end
        -- 17/12 (FPS) : le rappel d'os que posait Miroir, aux mêmes joueurs, avant la cadence
        if auRepos and not t.Ark_Toshi_MiroirRappel and (combat or t.Ark_Toshi_Anim) then Ark_Toshi.PoserRappelVrai(ply, t) end
        -- 08/12 (FPS) : joueur éloigné : une image sur 2 à 4, temps sauté rattrapé (Cadence) ; proche : à chaque image
        local dtp = Cadence(ply, t, "Ark_Toshi_CadEp", false)
        if not dtp then continue end
        local vf = dtp == dt and vf or dtp / fondu
        local mdl = ply:GetModel()
        InfosEpaules(ply, mdl)
        -- corrections du miroir lues d'avance (Miroir le faisait) : une fois par modèle, redemandées tant qu'elles manquent
        if auRepos and C.GARDE_MIROIR and t.Ark_Toshi_MiroirMdl ~= mdl and InfosMiroir(ply) ~= nil then t.Ark_Toshi_MiroirMdl = mdl end
        -- dos en locomotion (C.LOCOMOTION_DOS) : poids 1 pendant une posture de marche / course, fondu de C.EPAULES.fondu
        local stl = ply.Ark_Toshi_Anim
        ply.Ark_Toshi_DosW = math.Approach(ply.Ark_Toshi_DosW or 0, (stl and stl.posture and stl.ref) and 1 or 0, vf)
        -- cou (C.TETE_MAX) : anim du combat sur le vrai modèle, ou en l'air en mode combat
        local KC = Ark_Toshi.Combat
        local air = combat and not ply:OnGround()
        ply.Ark_Toshi_TeteW = math.Approach(ply.Ark_Toshi_TeteW or 0, ((stl and not stl.force_proxy) or air) and 1 or 0, vf)
        -- retours 6 (2) : tête en garde reprise dans le repère du corps affiché (TeteOs)
        ply.Ark_Toshi_GardeTeteW = math.Approach(ply.Ark_Toshi_GardeTeteW or 0, (KC and KC.Garde and KC.Garde(ply)) and 1 or 0, vf)
        local cL, cR = CiblesEpaules(ply, t)
        local eL = ply.Ark_Toshi_EpL
        if not eL then eL = {force = 0, marge = 0} ply.Ark_Toshi_EpL = eL end
        local eR = ply.Ark_Toshi_EpR
        if not eR then eR = {force = 0, marge = 0} ply.Ark_Toshi_EpR = eR end
        AvancerEpaule(eL, cL, vf)
        AvancerEpaule(eR, cR, vf)
        if ply.Ark_Toshi_DosW > 0 or ply.Ark_Toshi_TeteW > 0 or ply.Ark_Toshi_GardeTeteW > 0 or eL.force > 0 or eR.force > 0 then
            retouches[ply] = true
        end
    end
end
hook.Add("Think", "Ark_Toshi_Epaules", function()
    local n = FrameNumber()
    if Ark_Toshi.Fond and (Ark_Toshi.EpaulesAvecPostures or -10) >= n - 1 then return end
    Ark_Toshi.EpaulesSeules = n
    Ark_Toshi.PasseEpaules()
end)

-- Matrices de lame (os main droite du katana fin, en monde) --------------------------------------------------------
local function OsMain(porteur, main)
    local i = porteur:LookupBone("ValveBiped.Bip01_" .. main .. "_Hand")
    return i and porteur:GetBoneMatrix(i), i
end
local function PriseMiroir(porteur, L, main)
    return prisesMiroir[(porteur:GetModel() or "") .. (C.MIROIR_POSE_LIAISON ~= false and "|liaison" or "|ragdoll") .. "|" .. main]
end

-- Hors garde : prise du katana fin (repos) mélangée avec l'orientation de l'ancienne prise (w = 1 : poing ; coups)
local MAT_ANC = Matrix()
local function MatHorsGarde(porteur, L, main, w)
    local A = C.CKATANA_AXES
    local prise = main == "L" and L.gauche or L.droite
    local mh = OsMain(porteur, main)
    if not mh then return end
    mh:Mul(MatPrise(prise))                             -- os de la lame, prise du katana fin
    if w <= 0 then return mh end
    -- katana fin orienté comme l'ancienne prise (poing) : son os main droite est posé pour que la pointe suive l'axe
    -- auriculaire -> index, la largeur de la lame comme l'ancien modèle, et la poignée tombe au centre du poing. Côté du
    -- tranchant : celui de la prise du katana fin sur cette main.
    local centre, axe, avant = Prise(porteur, main)
    if not centre then return mh end
    local e1 = A.pointe
    local e2 = (A.largeur - e1 * A.largeur:Dot(e1)):GetNormalized()
    local e3 = e1:Cross(e2)
    local we = mh:GetForward() * e2.x - mh:GetRight() * e2.y + mh:GetUp() * e2.z   -- largeur, prise du katana fin
    -- ancienne prise : arkaia_swordprop_katana posé avec avant:AngleEx(axe) ; sa lame est large selon son Y, soit
    -- axe x avant (épaisseur selon avant)
    local lw = axe:Cross(avant)
    lw:Normalize()
    local f2 = we:Dot(lw) >= 0 and lw or -lw
    local f1, f3 = axe, axe:Cross(f2)
    -- R = [f1 f2 f3] [e1 e2 e3]^T ; colonne j = f1 e1_j + f2 e2_j + f3 e3_j
    local cx = f1 * e1.x + f2 * e2.x + f3 * e3.x
    local cy = f1 * e1.y + f2 * e2.y + f3 * e3.y
    local cz = f1 * e1.z + f2 * e2.z + f3 * e3.z
    local h = A.poignee
    MAT_ANC:SetForward(cx)
    MAT_ANC:SetRight(-cy)
    MAT_ANC:SetUp(cz)
    MAT_ANC:SetTranslation(centre - (cx * h.x + cy * h.y + cz * h.z))
    return w >= 1 and Matrix(MAT_ANC) or Melange({mh:GetTranslation(), Quat(mh)}, MAT_ANC, w)
end

-- En garde en miroir : la lame reste dans SA main
local function MatGarde(porteur, L, main)
    local mh = OsMain(porteur, main)
    local G = mh and PriseMiroir(porteur, L, main)
    if not G then return end
    mh:Mul(G)
    return mh
end

local function DessinerKatana(cle, L, m)
    local l = LameGarde(cle, L.modele)
    local inv = l and InverseOsDroit(l)
    if not inv then return end
    local mm = l.Ark_Toshi_Mat
    if not mm then mm = Matrix() l.Ark_Toshi_Mat = mm end
    mm:Set(m)
    mm:Mul(inv)
    l:SetPos(mm:GetTranslation())
    l:SetAngles(mm:GetAngles())
    if l:GetModelScale() ~= L.taille then l:SetModelScale(L.taille, 0) end
    l:SetupBones()
    l:DrawModel()
end

-- Clé d'une lame dessinée (index de l'entité + suffixe), mémorisée : pas de chaîne construite à chaque image
local clesLame = {}
local function CleLame(ent, suffixe)
    local idx = ent:EntIndex()
    local t = clesLame[idx]
    if not t then t = {} clesLame[idx] = t end
    local c = t[suffixe]
    if not c then c = idx .. suffixe t[suffixe] = c end
    return c
end

local function DessinerLames(porteur, ent)
    -- Nos lames ne remplacent jamais l'arme du joueur : seulement avec l'arme du combat (qui n'a pas de modèle). Avec
    -- une lame du serveur en main, c'est elle qui se dessine (sur le corps du proxy : DessinerArme).
    local w = ent.GetActiveWeapon and ent:GetActiveWeapon()
    if not IsValid(w) or w:GetClass() ~= "weapon_ark_toshi" then return end
    if ent.GetNWString and not Ark_Toshi.Combat.LameEnMain(ent) then return end     -- lame au dos : mode kenjutsu seulement
    local style = StyleDe(ent)
    local armes = C.ARMES[style]
    if not armes then return end
    local g, L = PoidsGarde(ent)
    local K = Ark_Toshi.Combat
    local LE = K and K.CFG and K.CFG.GARDE and K.CFG.GARDE.lame
    local katana = style == "Katana"
    -- katana fin hors garde : forme katana (C.KATANA_FIN) : prise du katana fin au repos, ancienne
    -- orientation pendant les actions (C.COUPS_ANCIENNE_PRISE) ; autres formes (C.KATANA_FIN_FORMES) : ancienne
    -- orientation tout le temps
    local katanaFin = LE and ((katana and C.KATANA_FIN) or (not katana and C.KATANA_FIN_FORMES))
    -- garde en miroir et même katana : chaque lame reste dans sa main ; passage garde <-> hors garde en mélangeant les
    -- deux placements (poids g), sans fondu de transparence ni second katana
    if C.GARDE_MIROIR and katanaFin then
        local w = katana and PoidsCoup(ent) or 1
        for _, a in ipairs(armes) do
            local m = g < 1 and MatHorsGarde(porteur, LE, a.main, w) or nil
            if g > 0 then
                local mg = MatGarde(porteur, LE, a.main)
                if mg then m = (m and g < 1) and Melange({m:GetTranslation(), Quat(m)}, mg, g) or mg end
            end
            if m then DessinerKatana(CleLame(ent, a.main == "R" and "KR" or "KL"), LE, m) end
            if Ark_Toshi.DiagMiroir and a.main == "R" and m then
                local mh = OsMain(porteur, "R")
                ent.Ark_Toshi_DiagDessin = {pointe = VecRot(m, C.CKATANA_AXES.pointe), main = mh and mh:GetForward(),
                    mainPos = mh and mh:GetTranslation(), porteur = porteur == ent and "vrai" or "proxy", t = CurTime()}
            end
        end
        return
    end
    if g < 1 then
        if g > 0 then render.SetBlend(1 - g) end
        if katanaFin then
            local w = katana and PoidsCoup(ent) or 1
            for _, a in ipairs(armes) do
                local m = MatHorsGarde(porteur, LE, a.main, w)
                if m then DessinerKatana(CleLame(ent, a.main == "R" and "KR" or "KL"), LE, m) end
            end
        else
            for _, a in ipairs(armes) do
                local centre, axe, avant = Prise(porteur, a.main)
                local l = centre and Lame(CleLame(ent, a.main), a.echelle)
                if l then
                    l:SetPos(centre + axe * (12 * a.echelle))    -- centre du manche = Z -12 du modèle
                    l:SetAngles(avant:AngleEx(axe))
                    l:SetupBones()
                    l:DrawModel()
                end
            end
        end
        if g > 0 then render.SetBlend(1) end
    end
    if g <= 0 then return end
    if g < 1 then render.SetBlend(g) end
    if C.GARDE_MIROIR then
        -- ancien modèle hors garde (C.KATANA_FIN_FORMES = false) : fondu vers le katana de garde, dans la même main
        for _, a in ipairs(armes) do
            local mg = MatGarde(porteur, L, a.main)
            if mg then DessinerKatana(CleLame(ent, a.main == "R" and "D" or "G"), L, mg) end
        end
    else
        -- garde d'origine : main gauche (toutes les formes) ; main droite en plus pour deux lames
        PoserLameGarde(porteur, CleLame(ent, "G"), L.modele, L.taille, L.gauche)
        if #armes > 1 then PoserLameGarde(porteur, CleLame(ent, "D"), L.modele, L.taille, L.droite) end
    end
    if g < 1 then render.SetBlend(1) end
end

hook.Add("EntityRemoved", "Ark_Toshi_Lames", function(ent)
    if not ent:IsPlayer() then return end
    for _, m in ipairs({"R", "L"}) do
        local l = lames[ent:EntIndex() .. m]
        if IsValid(l) then l:Remove() end
        lames[ent:EntIndex() .. m] = nil
    end
    for _, m in ipairs({"G", "D", "KR", "KL"}) do
        local l = lamesGarde[ent:EntIndex() .. m]
        if IsValid(l) then l:Remove() end
        lamesGarde[ent:EntIndex() .. m] = nil
    end
    poidsGarde[ent] = nil
    poidsCoup[ent] = nil
end)

-- Hors combo : le sabre reste en main tant qu'on tient l'arme du combat d'un style à lame
hook.Add("PostPlayerDraw", "Ark_Toshi_Lames", function(ply)
    if LR.on then
        local t = LR.E.GetTable(ply)
        local p = t and t.Ark_Toshi_Proxy
        if p and p.map then return end
        local w = (LR.P.GetActiveWeapon or LR.E.GetActiveWeapon)(ply)
        if not IsValid(w) or (LR.W.GetClass or LR.E.GetClass)(w) ~= "weapon_ark_toshi" then return end
        DessinerLames(ply, ply)
        return
    end
    local p = ply.Ark_Toshi_Proxy
    if p and p.map then return end
    local w = ply:GetActiveWeapon()
    if not IsValid(w) or w:GetClass() ~= "weapon_ark_toshi" then return end
    DessinerLames(ply, ply)
end)

-- Greffes -------------------------------------------------------------------------
-- 16/11 : même règle que la trame, l'Ermite et Minato : les os du VRAI joueur (masqué) ne sont plus jamais réécrits.
-- Ce qu'il porte passe sur le corps du proxy le temps de l'anim, et lui est rendu à la fin :
--  * tête (ARKHead), tête d'Éveil, accessoires fusionnés aux os (cheveux, tenues) : reparentés au corps, marqués
--    ArkGreffeProxy = corps. Sans ce marqueur, le système des personnages (ARK_FixHeadFloating, toutes les 2 s) recolle
--    la tête au joueur, qui n'est pas dessiné : elle clignotait. Repris toutes les 0,2 s (tête recréée, recollée) ;
--  * l'arme tenue : voir « Arme greffée » plus bas.

local function PrendreGreffe(p, c)
    if not IsValid(c) or c:IsWeapon() then return end
    if c:GetParent() ~= p.corps then
        c:SetParent(p.corps)
        if p.fixe then
            if c.Ark_Toshi_NoDrawAvant == nil then c.Ark_Toshi_NoDrawAvant = c:GetNoDraw() end
            c:SetNoDraw(true)
        end
    end
    p.greffes[c] = true
    c.ArkGreffeProxy = p.corps
    -- retours 3 : prise pendant que le joueur est invisible (CacherGreffes) : cachée tout de suite
    if p.cache and not p.fixe and c.Ark_Toshi_NoDrawCache == nil then
        c.Ark_Toshi_NoDrawCache = c:GetNoDraw()
        c:SetNoDraw(true)
    end
end

-- 16/11 (retours 3) : tête et accessoires greffés au corps sont des entités à part, dessinées par le moteur : ils restaient
-- visibles sur un joueur invisible. Cachés le temps de son invisibilité, rendus ensuite (et rendus au joueur à la fin
-- du proxy). Corps dessiné sur place (p.fixe) : ses greffes sont déjà dessinées à la main (DessinerFixe, qui s'abstient).
local function CacherGreffes(ent, p)
    if p.fixe then return end
    local cache = Ark_Toshi.Cache(ent) or nil
    if p.cache == cache then return end
    p.cache = cache
    for c in pairs(p.greffes or {}) do
        if IsValid(c) then
            if cache and c.Ark_Toshi_NoDrawCache == nil then
                c.Ark_Toshi_NoDrawCache = c:GetNoDraw()
                c:SetNoDraw(true)
            elseif not cache and c.Ark_Toshi_NoDrawCache ~= nil then
                c:SetNoDraw(c.Ark_Toshi_NoDrawCache)
                c.Ark_Toshi_NoDrawCache = nil
            end
        end
    end
end
Ark_Toshi.CacherGreffes = CacherGreffes

local function PrendreGreffes(ent, p)
    p.greffes = p.greffes or {}
    PrendreGreffe(p, ent.ARKHead)
    PrendreGreffe(p, ent.ArkEveilTete)
    for _, c in ipairs(ent:GetChildren()) do
        -- les greffes de la trame (ArkMatatabiGreffe) se placent elles-mêmes sur le corps affiché
        if c:IsEffectActive(EF_BONEMERGE) and not c.ArkMatatabiGreffe then PrendreGreffe(p, c) end
    end
end

local function RendreGreffes(ent, p)
    for c in pairs(p.greffes or {}) do
        if IsValid(c) then
            if c:GetParent() == p.corps then c:SetParent(IsValid(ent) and ent or nil) end
            if c.ArkGreffeProxy == p.corps then c.ArkGreffeProxy = nil end
            if c.Ark_Toshi_NoDrawCache ~= nil then c:SetNoDraw(c.Ark_Toshi_NoDrawCache) c.Ark_Toshi_NoDrawCache = nil end
            if c.Ark_Toshi_NoDrawAvant ~= nil then c:SetNoDraw(c.Ark_Toshi_NoDrawAvant) c.Ark_Toshi_NoDrawAvant = nil end
        end
    end
    p.greffes = nil
end

-- Arme greffée ------------------------------------------------------------------------
-- Le vrai joueur masqué ne bouge plus : son arme (dessinée par le moteur sur SES os) resterait dans une main invisible,
-- figée. Pendant le proxy, elle est masquée (RenderOverride vide : elle garde sa poignée de rendu, voir plus bas) et
-- redessinée avec le corps du proxy :
--  * arme scriptée (toutes les ark_swep_*, Samehada comprise) : SON PROPRE SWEP:DrawWorldModel, appelé au dessin du corps,
--    pendant que les os de son porteur se lisent sur le corps (GetBoneMatrix, GetBonePosition, SetupBones redirigés le
--    temps de l'appel). Placements à la main (ArkSwordOffsets:GetEffectiveHand, AlwaysUseHandOffsetCSM, éditeurs, skins
--    du katana, lames qui se placent elles-mêmes : double lame, griffes, faux...) : exactement ceux du jeu, sur la main du
--    corps. Le dessin moteur de l'arme elle-même (self:DrawModel(), chemin par défaut fusionné aux os) est remplacé par
--    une COPIE de son modèle fusionnée au corps (EF_BONEMERGE) ; après un SetRenderOrigin (armes posées à la main), une
--    COPIE CLIENT de l'arme se dessine à la place posée (21/11 : le vrai modèle n'y apparaissait pas, voir
--    Ark_Toshi.DessinerArmePosee) ;
--  * arme du moteur (sans DrawWorldModel Lua) : la copie fusionnée seule.
-- Rien en main pendant la bascule du sabre au dos (ArkClassicSwordSwapAt / ArkClassicSwordDrawing), ni lame rangée du
-- mode kenjutsu (Ark_Toshi_Lame ~= « main »). Lames dessinées par nous (weapon_ark_toshi, DessinerLames) : inchangées.
local META = FindMetaTable("Entity")
-- Masque de la vraie arme pendant le proxy. 16/11 (retours 2, 3e constat) : un autre code peut avoir gardé ce masque
-- comme « rendu d'avant » et le reposer APRÈS la fin du proxy (Excalibur du Kenjutsu Expert : V.Arme le sauve puis le
-- rend) : l'arme restait alors invisible hors du proxy. Hors d'un proxy qui la tient, le masque s'efface et l'arme se
-- dessine comme d'habitude.
-- 16/11 (retours 3, « Kubikiribocho en double ») : tant que le corps du proxy est affiché, AUCUNE arme du vrai joueur ne
-- se dessine sur lui (elle est sur le corps), même entre deux reprises de l'arme (Greffer, 0,2 s) ou juste après un
-- changement d'arme : la lame restait sinon dessinée sur le vrai modèle masqué, dans SA pose (grande épée posée sur
-- l'épaule), en plus de celle du corps.
local function NeRienDessiner(w, flags)
    local o = w.GetOwner and w:GetOwner()
    local p = IsValid(o) and actifs[o]
    if p and (p.arme == w or p.map) then return end
    w.RenderOverride = nil
    w.Ark_Toshi_VraiImage = FrameNumber and FrameNumber() or 0      -- diagnostic : arme dessinée sur le vrai modèle
    if w.DrawWorldModel then w:DrawWorldModel(flags) else w:DrawModel(flags) end
end
local RD = {}          -- dessin redirigé en cours : porteur, corps, arme, copie, origine (SetRenderOrigin vu)
local vraiGBM, vraiGBP, vraiSB, vraiSRO, vraiDM
local function GBM(e, i) if e == RD.porteur then e = RD.corps end return vraiGBM(e, i) end
local function GBP(e, i) if e == RD.porteur then e = RD.corps end return vraiGBP(e, i) end
local function SB(e, ...) if e == RD.porteur then return end return vraiSB(e, ...) end
local function SRO(e, v, ...) if e == RD.arme then RD.origine = v ~= nil end return vraiSRO(e, v, ...) end
local function DM(e, ...)
    if e == RD.arme then
        if not RD.origine then
            local c = RD.copie
            if not IsValid(c) then return end
            -- effets accrochés au modèle réellement dessiné (Voie du Fer) : la copie
            if e.ArkMarquerDessin then e:ArkMarquerDessin(c) end
            return vraiDM(c, ...)
        end
        -- 21/11 : arme posée à la main (SetRenderOrigin) : sa copie posée (Ark_Toshi.DessinerArmePosee, plus bas)
        local f = Ark_Toshi.DessinerArmePosee
        if f then return f(e, vraiDM, ...) end
    end
    return vraiDM(e, ...)
end
local function DessinRedirige(porteur, corps, arme, copie, fn, a1, a2)
    -- 25/12 : jamais un dessin redirigé dans un autre : le second prendrait nos fonctions pour celles du moteur, qui
    -- s'appelleraient alors elles-mêmes sans fin
    if RD.porteur then return true end
    vraiGBM, vraiGBP, vraiSB, vraiSRO, vraiDM = META.GetBoneMatrix, META.GetBonePosition, META.SetupBones, META.SetRenderOrigin, META.DrawModel
    RD.porteur, RD.corps, RD.arme, RD.copie, RD.origine = porteur, corps, arme, copie, false
    META.GetBoneMatrix, META.GetBonePosition, META.SetupBones, META.SetRenderOrigin, META.DrawModel = GBM, GBP, SB, SRO, DM
    -- fn : un autre dessin à rediriger (lame gauche du Kenjutsu Expert), sinon celui de l'arme
    local ok, err
    if fn then ok, err = pcall(fn, a1, a2) else ok, err = pcall(arme.DrawWorldModel, arme) end
    META.GetBoneMatrix, META.GetBonePosition, META.SetupBones, META.SetRenderOrigin, META.DrawModel = vraiGBM, vraiGBP, vraiSB, vraiSRO, vraiDM
    RD.porteur, RD.corps, RD.arme, RD.copie = nil, nil, nil, nil
    return ok, err
end
Ark_Toshi.DessinRedirige = DessinRedirige

-- apparence de la copie : modèle, peau, groupes, matériaux, sous-matériaux, couleur, taille (SWEP.WorldModelScale, même
-- matrice RenderMultiply que la base kenjutsu)
local function ApparenceArme(w, c)
    local mdl = w:GetModel()
    if c:GetModel() ~= mdl then c:SetModel(mdl) end
    if c:GetSkin() ~= w:GetSkin() then c:SetSkin(w:GetSkin()) end
    for i = 0, (w:GetNumBodyGroups() or 1) - 1 do
        local b = w:GetBodygroup(i)
        if c:GetBodygroup(i) ~= b then c:SetBodygroup(i, b) end
    end
    if c:GetMaterial() ~= w:GetMaterial() then c:SetMaterial(w:GetMaterial()) end
    for i = 0, 31 do
        local m = w:GetSubMaterial(i) or ""
        if (c:GetSubMaterial(i) or "") ~= m then c:SetSubMaterial(i, m ~= "" and m or nil) end
    end
    c:SetColor(w:GetColor())
    local ms = w:GetModelScale() or 1
    if math.abs((c:GetModelScale() or 1) - ms) > 1e-4 then c:SetModelScale(ms, 0) end
    local hs = w.WorldModelScale or 1
    if c.Ark_Toshi_EchelleArme ~= hs then
        if hs == 1 then
            c:DisableMatrix("RenderMultiply")
        else
            local m = Matrix()
            m:Scale(Vector(hs, hs, hs))
            c:EnableMatrix("RenderMultiply", m)
        end
        c.Ark_Toshi_EchelleArme = hs
    end
end

-- 21/11 (Slayn : « une des deux pièces du Kabutowari d'Aito Chinoike disparaît à l'arrêt ») : ARMES POSÉES À LA MAIN.
-- Kabutowari, Kiba, épée et colonne de Kaguya, faux de Yoko, lame de chakra, objets (bulle, éventail, flûte, menottes)
-- se placent eux-mêmes : SetRenderOrigin, puis self:DrawModel(). Sur le corps du proxy, ce DrawModel de l'arme
-- elle-même ne montrait RIEN : mesuré en jeu, 33 327 appels en 30 s, aucun ne passe par son RenderOverride, et la
-- pièce n'apparaît pas (l'arme est fusionnée aux os du vrai joueur, caché et plus animé). La pièce gauche, un modèle
-- client posé de la même façon, s'affichait. La pièce posée est donc dessinée par une COPIE CLIENT de l'arme (même
-- apparence que la copie fusionnée), posée à l'origine et aux angles de rendu que l'arme vient de recevoir. Une copie
-- par arme, créée au premier dessin, retirée avec l'arme.
function Ark_Toshi.DessinerArmePosee(w, dessiner, ...)
    local c = w.Ark_Toshi_CopiePosee
    if not IsValid(c) then
        local mdl = w:GetModel()
        if not mdl or mdl == "" then return end
        c = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
        if not IsValid(c) then return end
        c:SetNoDraw(true)
        w.Ark_Toshi_CopiePosee = c
        w:CallOnRemove("Ark_Toshi_CopiePosee", function(x)
            if IsValid(x.Ark_Toshi_CopiePosee) then x.Ark_Toshi_CopiePosee:Remove() end
        end)
    end
    ApparenceArme(w, c)
    c:SetPos(w:GetRenderOrigin() or w:GetPos())
    c:SetAngles(w:GetRenderAngles() or w:GetAngles())
    if w.ArkMarquerDessin then w:ArkMarquerDessin(c) end
    return dessiner(c, ...)
end

-- [retours 6 (1) : debut] Lame fantôme du vrai modèle ------------------------------------------------------------------
-- 16/11 (retours 6, Toshi : « une seconde lame en diagonale derrière la tête, poignée en haut, posée sur l'épaule » ;
-- zero : le Kubikiribōchō plus « une lame à l'horizontale au niveau de la tête »). Le vrai modèle est masqué mais garde
-- SA pose : la posture au sabre du proxy, au repos, est forcée (force_proxy) alors que le vrai modèle n'est plus animé.
-- Tout ce qui reste accroché à lui se dessine dans cette pose, à côté de la lame du corps. Indice de Toshi : la seconde
-- lame disparaît pendant un coup (attaque du serveur, PostureVoulue : « geste du serveur ») et revient au repos : sans
-- proxy, le vrai modèle est dessiné et sa lame est la seule ; la fantôme n'existe que pendant le proxy, dans la pose
-- du vrai modèle. Second indice (capture de zero au Byakugan) : la seconde lame est alignée sur les points de chakra, et
-- ces points se lisent sur les os du VRAI joueur (cl_hyuga_byakugan.lua, Corps(target) rend le joueur lui-même quand il
-- n'est pas caché, puis target:GetBonePosition) : la fantôme suit la main du vrai modèle, pas celle du corps affiché.
-- Le RenderOverride de l'arme (NeRienDessiner) ne couvre que le dessin qui passe par lui :
--  * l'arme elle-même, appelée SANS lui : SWEP:DrawWorldModel et SWEP:DrawWorldModelTranslucent appelés directement
--    (Byakugan, cl_hyuga_byakugan.lua:602 ; Hakke, cl_hyuga_hakke.lua:139 ; tout chemin du moteur qui ne consulte pas
--    le RenderOverride). Ces deux méthodes sont gardées sur l'instance le temps du proxy : un appel qui ne vient pas
--    du dessin redirigé sur le corps (RD.arme) est refusé et compté (diagnostic) ;
--  * les modèles accrochés à l'arme (enfants de l'arme, fusionnés ou non) et ceux accrochés au vrai modèle SANS fusion
--    d'os (attache, FollowBone) qui portent un modèle d'arme : entités à part, dessinées par le moteur, que ni le
--    masque de l'arme ni les greffes (fusionnés seulement) ne touchaient. Masqués (SetNoDraw) tant que le corps est
--    affiché, rendus EXACTEMENT à la fin (Ark_Toshi_NoDrawAvant, comme les greffes), repris toutes les 0,2 s (Greffer).
local MOTS_ARME = {"sword", "epee", "katana", "lame", "blade", "sabre", "saber", "wakizashi", "tanto", "kubikiri",
    "samehada", "hiramekarei", "kabutowari", "nuibari", "shibuki", "kiba", "kotetsu", "couperet", "scythe", "griffe"}
local motsArme = {}                -- modèle -> porte un mot d'arme (une fois par modèle)
local function ModeleArme(m, w)
    if not m or m == "" then return false end
    if IsValid(w) then
        if m == w:GetModel() or m == w.WorldModel then return true end
        if w.GetSkinModel and m == w:GetSkinModel() then return true end
    end
    local v = motsArme[m]
    if v == nil then
        v = false
        local b = string.lower(m)
        for _, mot in ipairs(MOTS_ARME) do
            if string.find(b, mot, 1, true) then v = true break end
        end
        motsArme[m] = v
    end
    return v
end
Ark_Toshi.ModeleArme = ModeleArme

-- l'arme est-elle tenue par un proxy affiché, hors de son dessin redirigé sur le corps ?
local function ArmeMasquee(w)
    if RD.arme == w then return false end
    local o = w.GetOwner and w:GetOwner()
    local p = IsValid(o) and actifs[o]
    return p and (p.arme == w or p.map) and true or false
end
-- appel refusé : dessin de l'arme sur le vrai modèle par un chemin qui ne passe pas par le RenderOverride
local function Contourne(w)
    w.Ark_Toshi_ContourneImage = FrameNumber and FrameNumber() or 0
    w.Ark_Toshi_Contournes = (w.Ark_Toshi_Contournes or 0) + 1
end
-- gardes de toutes les versions du fichier (rechargement) : jamais prises pour le dessin d'origine
Ark_Toshi.GardesDessin = Ark_Toshi.GardesDessin or setmetatable({}, {__mode = "k"})
local GARDES = Ark_Toshi.GardesDessin
local function GardeDWM(w, ...)
    if ArmeMasquee(w) then Contourne(w) return end
    local f = w.Ark_Toshi_DWM
    if f and not GARDES[f] then return f(w, ...) end
end
local function GardeDWMT(w, ...)
    if ArmeMasquee(w) then Contourne(w) return end
    local f = w.Ark_Toshi_DWMT
    if f and not GARDES[f] then return f(w, ...) end
end
GARDES[GardeDWM], GARDES[GardeDWMT] = true, true
local GARDES_DESSIN = {{"DrawWorldModel", GardeDWM, "Ark_Toshi_DWM"}, {"DrawWorldModelTranslucent", GardeDWMT, "Ark_Toshi_DWMT"}}
Ark_Toshi.GardeDessinArme = GardeDWM

-- pose des gardes sur l'instance (une fois par arme prise) ; la valeur propre à l'instance est gardée pour être rendue
local function GarderDessinArme(w, p)
    local t = w.GetTable and w:GetTable()
    if not t then return end
    for _, g in ipairs(GARDES_DESSIN) do
        local cle, garde, champ = g[1], g[2], g[3]
        local brut = rawget(t, cle)
        if brut ~= garde then
            -- le dessin d'origine est déjà dans le champ : garde d'une version précédente du fichier, ou (25/12, « stack
            -- overflow » sur le proxy) enveloppe posée par un autre code PAR-DESSUS notre garde (sonde de mesure des FPS).
            -- Prise pour le dessin d'origine, elle rappelait la garde, qui la rappelait, sans fin, à chaque image.
            local garde0 = rawget(t, champ)
            local f = garde0 or w[cle]
            if type(f) == "function" and not GARDES[f] then
                p.dessinAvant = p.dessinAvant or {}
                p.dessinAvant[cle] = p.dessinAvant[cle] or {not garde0 and not GARDES[brut] and brut or nil}
                rawset(t, champ, f)
                rawset(t, cle, garde)
            end
        end
    end
end
local function RendreDessinArme(w, p)
    local avant = p.dessinAvant
    p.dessinAvant = nil
    if not (avant and IsValid(w)) then return end
    local t = w.GetTable and w:GetTable()
    if not t then return end
    for _, g in ipairs(GARDES_DESSIN) do
        local cle, garde, champ = g[1], g[2], g[3]
        local a = avant[cle]
        -- 25/12 : enveloppée par un autre code, la garde reste appelée à travers lui : elle garde son dessin d'origine
        -- (sinon l'arme ne se dessinait plus du tout chez ce joueur)
        local brut = rawget(t, cle)
        if a and brut == garde then rawset(t, cle, a[1]) brut = a[1] end
        if brut == nil or a and brut == a[1] then rawset(t, champ, nil) end
    end
end

local function ModeleDe(c)
    local m = c.GetModel and c:GetModel()
    return (m and string.sub(m, -4) == ".mdl") and m or nil
end
local function RendreRepr(p, c)
    p.repr[c] = nil
    if IsValid(c) and c.Ark_Toshi_NoDrawAvant ~= nil then
        c:SetNoDraw(c.Ark_Toshi_NoDrawAvant)
        c.Ark_Toshi_NoDrawAvant = nil
    end
end
local function MasquerRepr(p, c)
    if c == p.corps or c == p.copieArme or (p.greffes and p.greffes[c]) then return end
    p.repr[c] = true
    if c.Ark_Toshi_NoDrawAvant == nil then c.Ark_Toshi_NoDrawAvant = c:GetNoDraw() end
    if not c:GetNoDraw() then c:SetNoDraw(true) end
end
-- un enfant et ses propres enfants (un modèle d'arme peut porter son fourreau, sa garde...)
local function Retenir(vus, c)
    vus[c] = true
    for _, d in ipairs(c:GetChildren()) do
        if IsValid(d) and not d:IsWeapon() and ModeleDe(d) then vus[d] = true end
    end
end
-- toutes les 0,2 s pendant le proxy affiché (Greffer) : rien par image
local function MasquerRepresentations(ent, p)
    local w = p.arme
    p.repr = p.repr or {}
    local vus = p.reprVus or {}
    p.reprVus = vus
    for c in pairs(vus) do vus[c] = nil end
    if IsValid(w) then
        for _, c in ipairs(w:GetChildren()) do
            if IsValid(c) and not c:IsWeapon() and ModeleDe(c) then Retenir(vus, c) end
        end
    end
    for _, c in ipairs(ent:GetChildren()) do
        if IsValid(c) and not c:IsWeapon() and not c:IsEffectActive(EF_BONEMERGE) and not c.ArkMatatabiGreffe
            and c ~= ent.ARKHead and c ~= ent.ArkEveilTete and ModeleArme(ModeleDe(c), w) then
            Retenir(vus, c)
        end
    end
    for c in pairs(vus) do MasquerRepr(p, c) end
    for c in pairs(p.repr) do
        if not vus[c] then RendreRepr(p, c) end           -- plus accroché : rendu tout de suite
    end
end
local function RendreRepresentations(p)
    if p.repr then
        for c in pairs(p.repr) do RendreRepr(p, c) end
    end
    p.repr, p.reprVus = nil, nil
end
Ark_Toshi.RendreRepresentations = RendreRepresentations
-- [retours 6 (1) : fin] ------------------------------------------------------------------------------------------------

local function RendreArme(p)
    local w = p.arme
    if IsValid(w) and w.RenderOverride == NeRienDessiner then w.RenderOverride = p.roArme end
    RendreDessinArme(w, p)                    -- retours 6 (1) : DrawWorldModel(Translucent) rendus tels qu'avant
    p.arme, p.roArme = nil, nil
    if IsValid(p.copieArme) then p.copieArme:Remove() end
    p.copieArme = nil
end

local function ArmeTenue(ent)
    local w = ent.GetActiveWeapon and ent:GetActiveWeapon()
    if not IsValid(w) or w:GetClass() == "weapon_ark_toshi" then return nil end
    return w
end

-- prise (ou reprise : 0,2 s) de l'arme active ; une autre arme en main = l'ancienne rendue d'abord
local function PrendreArme(ent, p)
    local w = ArmeTenue(ent)
    if p.arme ~= w then RendreArme(p) end
    if not w then return end
    if w.RenderOverride ~= NeRienDessiner then
        p.roArme = w.RenderOverride
        w.RenderOverride = NeRienDessiner
    end
    p.arme = w
    GarderDessinArme(w, p)                    -- retours 6 (1) : aucun dessin de l'arme sur le vrai modèle, même sans RenderOverride
    local mdl = w:GetModel()
    if not mdl or mdl == "" or not IsValid(p.corps) then return end
    local c = p.copieArme
    if not IsValid(c) then
        c = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
        if not IsValid(c) then return end
        c:SetNoDraw(true)
        p.copieArme = c
    end
    if c:GetParent() ~= p.corps then c:SetParent(p.corps) end
    -- FASTCULL à chaque pose (OPTIMISATION.md §2 : un bonemerge ré-armé perd sinon l'effet)
    c:AddEffects(EF_BONEMERGE)
    c:AddEffects(EF_BONEMERGE_FASTCULL)
    ApparenceArme(w, c)
end

-- greffes et arme reprises toutes les 0,2 s pendant le proxy (t = CurTime())
local function Greffer(ent, p, t)
    if p.tGreffes and t < p.tGreffes and ArmeTenue(ent) == p.arme then return end
    p.tGreffes = t + 0.2
    PrendreGreffes(ent, p)
    PrendreArme(ent, p)
    MasquerRepresentations(ent, p)            -- retours 6 (1) : modèles d'arme accrochés au vrai modèle ou à l'arme
end

-- au dessin du corps (rendu 3D, RenderOverride du corps ou DessinerFixe)
local function DessinerArme(ent, p)
    local w = p.arme
    if not IsValid(w) or ent:GetActiveWeapon() ~= w then p.modeArme = "aucune" return end
    local at = ent:GetNWFloat("ArkClassicSwordSwapAt", 0)
    if at > 0 then
        local tire = ent:GetNWBool("ArkClassicSwordDrawing", true)
        if (tire and CurTime() < at) or (not tire and CurTime() >= at) then p.modeArme = "au dos (bascule)" return end
    end
    local K = Ark_Toshi.Combat
    if K and K.Mode and K.Mode(ent) == "kenjutsu" and ent:GetNWString("Ark_Toshi_Lame", "main") ~= "main" then
        p.modeArme = "lame rangée" return
    end
    -- 25/12 : une arme dont le dessin a échoué sur ce proxy n'est plus réessayée à chaque image : sa copie fusionnée
    if type(w.DrawWorldModel) == "function" and p.armeRatee ~= w and IsValid(p.corps) and p.corps:GetModel() == ent:GetModel() then
        p.modeArme = "dessin de l'arme sur le corps"
        local ok, err = DessinRedirige(ent, p.corps, w, p.copieArme)
        if not ok then p.armeRatee = w end
        if not ok and not p.erreurArme then
            p.erreurArme = true
            ErrorNoHalt("[Ark_Toshi] arme " .. tostring(w:GetClass()) .. " sur le proxy : " .. tostring(err) .. "\n")
        end
    elseif IsValid(p.copieArme) then
        p.modeArme = "copie fusionnée"
        p.copieArme:DrawModel()
    else
        p.modeArme = "aucune"
    end
    p.imageArme = FrameNumber and FrameNumber() or 0
    -- 16/11 (§7) : Kenjutsu Expert dans notre combat : sa lame GAUCHE (cl_expert_style.lua, dessinée au PostPlayerDraw du
    -- vrai joueur, masqué ici) se dessine par son propre code sur la main gauche du corps. Son dessin sur le vrai joueur
    -- s'abstient pendant ce temps (Ark_Toshi_LameGaucheParProxy).
    -- 16/11 (retours 2, 3e constat) : le répartiteur du dessin des joueurs (cl_ark_dessin_joueur.lua) RETIRE ce hook de
    -- la table des hooks : hook.GetTable() ne le trouvait pas, la lame gauche n'était plus dessinée nulle part. Le dessin
    -- est pris là où il est exposé (X.DessinerLameGauche), sinon chez le répartiteur, sinon dans la table des hooks ; et
    -- le vrai joueur ne cède son dessin que si le corps l'a vraiment.
    local X = ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.Expert
    if X and X.ActifCetteImage and X.ActifCetteImage(ent) and IsValid(p.corps) and p.corps:GetModel() == ent:GetModel() then
        local f = X.DessinerLameGauche
        if not f then
            local R = ARK_DESSIN and ARK_DESSIN.repris
            local pd = hook.GetTable().PostPlayerDraw
            f = (R and R.ArkaiaKenExpertLameGauche) or (pd and pd.ArkaiaKenExpertLameGauche)
        end
        if f then
            ent.Ark_Toshi_LameGaucheParProxy = true
            ent.Ark_Toshi_DessinLameGauche = true
            DessinRedirige(ent, p.corps, nil, nil, f, ent, STUDIO_RENDER)
            ent.Ark_Toshi_DessinLameGauche = nil
        end
    end
end

-- Proxy ---------------------------------------------------------------------------

local function Liberer(ent)
    local p = actifs[ent]
    if not p then return end
    actifs[ent] = nil
    if IsValid(ent) then ent.Ark_Toshi_LameGaucheParProxy = nil end       -- la lame gauche du Kenjutsu Expert revient au joueur
    RendreGreffes(ent, p)
    RendreRepresentations(p)    -- retours 6 (1) : modèles d'arme du vrai modèle rendus tels qu'avant le proxy
    RendreArme(p)               -- avant le corps : la copie de l'arme lui est fusionnée
    -- le corps retiré ne doit plus être dessiné : sans modèle d'anims (os non calculés), il montrerait une image en
    -- pose de référence (bras en croix) par-dessus le vrai modèle
    if IsValid(p.corps) then
        p.corps:SetNoDraw(true)
        p.corps.RenderOverride = function() end
        p.corps:Remove()
    end
    if IsValid(p.anim) then p.anim:Remove() end
    if IsValid(p.haut) then p.haut:Remove() end           -- 22/11 : couche du haut du corps (Ark_Toshi.CoucheHaut)
    if IsValid(ent) then
        ent.Ark_Toshi_Proxy = nil
        if not ent:IsPlayer() then ent.RenderOverride = p.ancienRendu end
        -- le vrai modèle, masqué pendant tout le proxy, réapparaît : ses os sont recalculés tout de suite, sinon il
        -- s'affiche une image dans sa pose de référence (bras en croix).
        -- S'il vient d'être dessiné invisible (préchauffe), ses os sont déjà bons ; les recalculer ici, hors rendu,
        -- les remettrait en croix pour la première image visible
        if not p.prechauffe then
            ent:InvalidateBoneCache()
            OsLua(ent)
        end
    end
end

local function CopierApparence(src, dst)
    dst:SetSkin(src:GetSkin())
    for i = 0, src:GetNumBodyGroups() - 1 do dst:SetBodygroup(i, src:GetBodygroup(i)) end
    dst:SetMaterial(src:GetMaterial())
    for i = 0, 31 do
        local m = src:GetSubMaterial(i)
        if m and m ~= "" then dst:SetSubMaterial(i, m) end
    end
    dst:SetColor(src:GetColor())
    if src.GetPlayerColor then dst.GetPlayerColor = function() return IsValid(src) and src:GetPlayerColor() or Vector(1, 1, 1) end end
    -- 22/11 : morphologie de la tenue (flex « femme », cl_ark_morphologie_tenues.lua) : posée sur le joueur à chaque
    -- dessin (PrePlayerDraw), jamais sur le corps : une tenue de personnage féminin y reprenait la forme masculine
    if ARK_ApplyOutfitShape and src.IsPlayer and src:IsPlayer() then pcall(ARK_ApplyOutfitShape, dst, src) end
end

-- Correspondance des os par nom. Faite dans Think, pas dans le rendu : le
-- corps reste masqué tant qu'elle manque, et un corps masqué n'est jamais
-- rendu (le callback d'os ne tournerait jamais). Juste après ClientsideModel
-- les noms ne sont pas encore chargés : on réessaie à chaque image.
local function Carte(p)
    if p.map then return p.map end
    if not IsValid(p.anim) or not IsValid(p.corps) then return end
    -- un modèle client masqué n'a ses infos d'os qu'après un premier calcul
    p.anim:SetupBones()
    p.corps:SetupBones()
    local nb = p.corps:GetBoneCount() or 0
    local map, n = {}, 0
    for i = 0, nb - 1 do
        local nom = p.corps:GetBoneName(i)
        map[i] = nom and p.anim:LookupBone(nom) or -1
        if map[i] >= 0 then n = n + 1 end
    end
    if n > 0 then p.map = map end
    return p.map
end

-- 15/11 : os dynamiques des PM (manches, pans de veste : jigglebones). Le moteur les calcule depuis la pose PROPRE du corps
-- affiché, AVANT l'écriture des os (BuildBonePositions), et refuse qu'on les écrive : ils restaient sur la pose du corps
-- (bras en croix, ou bras de la pose de repos -> maillage étiré). Le corps est amené à la pose du proxy par les
-- manipulations d'os du moteur (appliquées avant le calcul des os dynamiques) ; l'écriture exacte passe ensuite par-dessus.
-- Pose de base = pose propre du corps sans manipulation, mémorisée une fois par corps. Convar client ark_toshi_manip :
-- 0 = coupé (LIVRÉ coupé le 15/11 : correction des manches en cours), 1 = repère du parent, 2 = repère de l'os, 3 = + os
-- procéduraux, 4 = + ManipulateBoneJiggle(0).
-- 16/11 : ACTIVÉ par défaut (mode 1), réglage renommé ark_toshi_manches (l'ancien ark_toshi_manip valait 0 dans les configs)
local cvManip = CLIENT and CreateClientConVar("ark_toshi_manches", "1", true, false, "Os dynamiques des PM (manches, pans de veste) : 1 = suivent les bras (défaut), 0 = coupé") or nil
local MAT0 = Matrix()
local function MatEnt(e)
    local m = Matrix()
    m:SetTranslation(e:GetPos())
    m:SetAngles(e:GetAngles())
    return m
end
local function Rot(m)
    local r = Matrix(m)
    r:SetTranslation(vector_origin)
    return r
end
-- 18/11 (Toshi : « en bougeant, le perso est décalé et ça saccade ») : POSE DE DÉPART D'UN FONDU ATTACHÉE AU CORPS. Elle
-- était gardée telle quelle, dans le monde : à 250 u/s, le corps affiché restait sur place au début du fondu puis
-- bondissait pour rattraper le joueur (13 u de retard au pire, à chaque coup), et il gardait l'orientation du début du
-- geste quand la caméra tournait. Gardée ici dans le repère du corps à sa capture (MatEnt), elle est reposée à chaque
-- image dans son repère du moment (RappelCorps). C.FONDU_ATTACHE = 0 : dans le monde, comme avant.
local function SourceFondu(matrices, corps)
    if (tonumber(C.FONDU_ATTACHE) or 0) < 1 or not IsValid(corps) then return Instantane(matrices), nil end
    local inv = MatEnt(corps):GetInverseTR()
    local t = {}
    for i, m in pairs(matrices) do if m then t[i] = inv * m end end
    return t, true
end

local function BaseCorps(p, corps, nb)
    if p.baseLocal then return p.baseLocal end
    for i = 0, nb - 1 do
        corps:ManipulateBoneAngles(i, angle_zero)
        corps:ManipulateBonePosition(i, vector_origin)
    end
    p.captureBase = true
    corps:InvalidateBoneCache()
    corps:SetupBones()
    p.captureBase = nil
    local ent = MatEnt(corps)
    local W, base = {}, {}
    -- pose propre du corps à la taille du personnage : ramenée à la taille 1 (manipulations en repère local, sans échelle)
    local s = p.echelle or 1
    for i = 0, nb - 1 do
        W[i] = corps:GetBoneMatrix(i)
        if W[i] and s ~= 1 then Echeller(W[i], 1 / s, p.ox, p.oy, p.oz) end
    end
    for i = 0, nb - 1 do
        local par = corps:GetBoneParent(i)
        local Wp = (par >= 0) and W[par] or ent
        if W[i] and Wp then base[i] = Wp:GetInverseTR() * W[i] end
    end
    corps:InvalidateBoneCache()
    p.baseLocal = base
    return base
end
local function ManipCorps(p, corps)
    local mode = cvManip and cvManip:GetInt() or 0
    if mode == 0 or not p.map or not IsValid(p.anim) then return end
    local nb = corps:GetBoneCount() or 0
    if nb <= 0 then return end
    -- 16/11 : seulement les PM à os dynamiques (jigglebones) : rien à faire (ni à payer) sur les autres
    if p.dynamiques == nil then
        p.dynamiques = false
        for i = 0, nb - 1 do if corps:BoneHasFlag(i, BONE_ALWAYS_PROCEDURAL) then p.dynamiques = true break end end
    end
    if not p.dynamiques then return end
    local base = BaseCorps(p, corps, nb)
    -- mode 4 : os procéduraux (jigglebones) rendus rigides sur le corps proxy (une fois par corps)
    if mode == 4 and not p.jiggleCoupe then
        p.jiggleCoupe = true
        for i = 0, nb - 1 do
            if corps:BoneHasFlag(i, BONE_ALWAYS_PROCEDURAL) and corps.ManipulateBoneJiggle then corps:ManipulateBoneJiggle(i, 0) end
        end
    end
    p.anim:SetupBones()
    -- 22/11 : déplacements en garde : le haut du corps vient de la garde de repos (Ark_Toshi.CoucheHaut)
    local CH = Ark_Toshi and Ark_Toshi.CoucheHaut
    local haut = CH and CH.Preparer(p, p.anim)
    local ent = MatEnt(corps)
    local W = {}
    -- 26/11 : poses sources (garde par-dessus, miroir à gauche) : Ark_Toshi.CoucheHaut.Sources
    local S = CH and CH.Sources and CH.Sources(p, p.anim, corps, nb, haut)
    for i = 0, nb - 1 do
        local par = corps:GetBoneParent(i)
        local Wp = (par >= 0) and W[par] or ent
        local ia = p.map[i]
        local Wd = (ia and ia >= 0) and (S and S[i] or p.anim:GetBoneMatrix(ia)) or nil
        if not Wd and Wp and base[i] then Wd = Wp * base[i] end
        W[i] = Wd
        -- mode 3 : os procéduraux (jigglebones) aussi manipulés, gardés à leur place de base sous leur parent
        local proc = mode == 3 and corps:BoneHasFlag(i, BONE_ALWAYS_PROCEDURAL)
        if Wd and Wp and base[i] and ((ia and ia >= 0) or proc) then
            local Ld = Wp:GetInverseTR() * Wd
            local Lb = base[i]
            local Rm = Rot(Lb):GetInverseTR() * Rot(Ld)
            local dp = Ld:GetTranslation() - Lb:GetTranslation()
            if mode == 2 then dp = Rot(Lb):GetInverseTR() * dp end
            corps:ManipulateBoneAngles(i, Rm:GetAngles())
            corps:ManipulateBonePosition(i, dp)
        end
    end
end

if CLIENT then CreateClientConVar("ark_toshi_corps_idle", "0", true, false, "Corps proxy : pose propre = repos idle_all_01 (1) ou référence (0)") end
-- 16/11 : plus aucune copie de la pose du proxy sur le vrai joueur (l'ancienne copie d'os, « Bone is unwriteable »
-- par milliers) : l'arme tenue est greffée au corps (PrendreArme / DessinerArme), comme la tête et les accessoires.
-- Diagnostic (ark_toshi_diag_os 1) : une ligne par seconde et par joueur concerné : proxy, greffes (tête marquée ou non),
-- arme (comment elle est dessinée), écritures d'os depuis la ligne précédente (écrites, sautées hors calcul, refusées).
local cvDiagOs = CLIENT and CreateClientConVar("ark_toshi_diag_os", "0", false, false, "Diagnostic des os (1 : une ligne par seconde et par joueur en console)") or nil
local diagT = 0
local function DiagOs()
    if not (cvDiagOs and cvDiagOs:GetBool()) then return end
    local t = RealTime()
    if t < diagT then return end
    diagT = t + 1
    for _, ply in ipairs(player.GetAll()) do
        local p, c = actifs[ply], compteurs[ply]
        local cc = p and IsValid(p.corps) and compteurs[p.corps]
        if p or (c and (c.e + c.s + c.r) > 0) then
            local n, tete = 0, "absente"
            if p and p.greffes then for _ in pairs(p.greffes) do n = n + 1 end end
            local h = ply.ARKHead
            if IsValid(h) then
                tete = (p and h:GetParent() == p.corps) and (h.ArkGreffeProxy == p.corps and "greffée, marquée" or "greffée SANS marqueur")
                    or "sur le joueur"
            end
            local st = ply.Ark_Toshi_Anim
            MsgN(string.format("[Ark_Toshi diag os] %s | anim %s | proxy %s | greffes %d (tête %s) | arme %s (%s) | taille %.2f | vrai joueur : écrits %d, sautés %d, refusés %d | corps : écrits %d, sautés %d, refusés %d",
                ply:Nick(), st and st.seq or "-", p and (p.map and "affiché" or "en préparation") or "non", n, tete,
                p and IsValid(p.arme) and p.arme:GetClass() or "-", p and p.modeArme or "-", ply:GetModelScale() or 1,
                c and c.e or 0, c and c.s or 0, c and c.r or 0, cc and cc.e or 0, cc and cc.s or 0, cc and cc.r or 0))
            if c then c.e, c.s, c.r = 0, 0, 0 end
            if cc then cc.e, cc.s, cc.r = 0, 0, 0 end
        end
    end
end

-- Diagnostic des lames (ark_toshi_diag_lames 1, 16/11, retours 2) : une ligne par seconde et par joueur qui tient une
-- lame : la situation (garde, coup, repos, course, technique du serveur, hors du proxy), qui DOIT dessiner chaque lame
-- (le corps du proxy quand il est affiché, sinon le vrai joueur) et qui l'a VRAIMENT dessinée à l'une des deux dernières
-- images (droite : marque de dessin de l'arme, SWEP:ArkMarquerDessin ; gauche : cl_expert_style.lua).
local cvDiagLames = CLIENT and CreateClientConVar("ark_toshi_diag_lames", "0", false, false, "Diagnostic des lames tenues (1 : une ligne par seconde et par joueur)") or nil
local diagLamesT = 0
local function SituationLames(ply, p)
    local K = Ark_Toshi.Combat
    if not (p and p.map and not p.prechauffe) then return "hors proxy" end
    if K and K.Garde and K.Garde(ply) then return "garde" end
    local st = ply.Ark_Toshi_Anim
    if Ark_Toshi.GesteServeur and Ark_Toshi.GesteServeur(ply) then return "technique ou R (serveur)" end
    if st and not st.posture then return "coup ou geste" end
    if st and st.loco then return "marche ou course" end
    return "repos"
end
-- [retours 6 (1) : diagnostic, debut] Le diagnostic ne connaissait que trois chemins (l'arme sur le corps du proxy,
-- NeRienDessiner sur le vrai modèle, le dos de cl_kenjutsu_back.lua) : la lame fantôme n'y apparaissait pas. Il liste
-- maintenant, pour chaque joueur visible, TOUTES les entités clientes près de lui (ou accrochées à lui, à son arme, au
-- corps de son proxy) qui portent un modèle d'arme : classe, modèle, parent (et comment : fusion d'os ou attache),
-- fichier:ligne qui l'a créée, et si elle a été dessinée à cette image. Les appels du dessin de l'arme refusés sur le
-- vrai modèle (hors RenderOverride) sont comptés. Convar à 0 : une lecture de convar par image, rien d'autre ;
-- allumée : une passe par seconde (ents.FindByClass, GetChildren), jamais par image.
--  * créateur : ClientsideModel et ents.CreateClientProp enveloppés tant que la convar est à 1 (fichier:ligne de
--    l'appelant posé sur l'entité) ; une entité créée avant reste « créée avant ark_toshi_diag_lames 1 » ;
--  * dessinée : un RenderOverride de diagnostic (il note l'image puis dessine comme le moteur) posé sur les entités
--    dessinées par le moteur qui n'en ont pas ; tous retirés quand la convar repasse à 0.
local diagRO = setmetatable({}, {__mode = "k"})
local diagAllume = false
local vraiCSM, vraiCCP
local function Createur(e)
    if not IsValid(e) then return end
    local i = debug and debug.getinfo and debug.getinfo(3, "Sl")
    if i then e.Ark_Toshi_Createur = tostring(i.short_src) .. ":" .. tostring(i.currentline) end
end
local function CSMDiag(...)
    local e = vraiCSM(...)
    Createur(e)
    return e
end
local function CCPDiag(...)
    local e = vraiCCP(...)
    Createur(e)
    return e
end
local function RenduDiag(e, flags)
    e.Ark_Toshi_DiagImage = FrameNumber()
    e:DrawModel(flags)
end
local function AllumerDiag()
    diagAllume = true
    if ClientsideModel ~= CSMDiag then vraiCSM = ClientsideModel ClientsideModel = CSMDiag end
    if ents.CreateClientProp and ents.CreateClientProp ~= CCPDiag then vraiCCP = ents.CreateClientProp ents.CreateClientProp = CCPDiag end
end
local function EteindreDiag()
    diagAllume = false
    if ClientsideModel == CSMDiag and vraiCSM then ClientsideModel = vraiCSM end
    if ents.CreateClientProp == CCPDiag and vraiCCP then ents.CreateClientProp = vraiCCP end
    for e in pairs(diagRO) do
        if IsValid(e) and e.RenderOverride == RenduDiag then e.RenderOverride = nil end
        diagRO[e] = nil
    end
end
local CLASSES_DIAG = {"class C_BaseFlex", "class CLuaEffect", "class C_PhysPropClientside", "prop_dynamic", "prop_physics"}
local function Candidats(joueurs)
    local liste, vu = {}, {}
    local function Ajouter(e)
        if IsValid(e) and not vu[e] then vu[e] = true liste[#liste + 1] = e end
    end
    local function AvecEnfants(e)
        for _, c in ipairs(e:GetChildren()) do
            Ajouter(c)
            for _, d in ipairs(c:GetChildren()) do Ajouter(d) end
        end
    end
    for _, cl in ipairs(CLASSES_DIAG) do
        for _, e in ipairs(ents.FindByClass(cl)) do Ajouter(e) end
    end
    for _, ply in ipairs(joueurs) do
        AvecEnfants(ply)
        local w = ply:GetActiveWeapon()
        if IsValid(w) then AvecEnfants(w) end
        local p = actifs[ply]
        if p and IsValid(p.corps) then AvecEnfants(p.corps) end
    end
    return liste
end
-- premier ancêtre connu : vrai modèle, arme, corps du proxy
local function Lien(e, ply, w, p)
    local q, k = e:GetParent(), 0
    while IsValid(q) and k < 4 do
        if q == ply then
            local fusion = e:IsEffectActive(EF_BONEMERGE)
            local att = e.GetParentAttachment and e:GetParentAttachment() or 0
            return fusion and "vrai modèle (fusion d'os)" or ("vrai modèle (attache " .. tostring(att) .. ")"), "vrai"
        end
        if w and q == w then return "arme", "arme" end
        if p and q == p.corps then return "corps du proxy", "corps" end
        q, k = q:GetParent(), k + 1
    end
end
-- modèles d'arme d'un joueur : liste des descriptions, nombre de ceux dessinés à cette image hors des chemins connus
local function Representations(ply, w, p, n, liste)
    local centre = ply:WorldSpaceCenter()
    local morceaux, autres = {}, 0
    for _, e in ipairs(liste) do
        local m = IsValid(e) and not e:IsWeapon() and ModeleDe(e)      -- les armes ont leur ligne (droite, gauche)
        if m then
            local lien, genre = Lien(e, ply, w, p)
            if (genre == "arme" or ModeleArme(m, w)) and (genre or e:GetPos():DistToSqr(centre) < 10000) then
                local role
                if p and e == p.copieArme then role = "copie de l'arme, corps du proxy"
                elseif w and (e == w._swordCSM or e == w._skinCSM or e == w._arkDrawnEnt) then role = "posée par le DrawWorldModel de l'arme"
                elseif genre == "corps" then role = "greffée au corps"
                end
                local dessin
                if e:GetNoDraw() then
                    dessin = e.Ark_Toshi_NoDrawAvant ~= nil and "masquée pendant le proxy" or "NoDraw (dessin à la main par son code)"
                elseif e.RenderOverride == RenduDiag then
                    if n - (e.Ark_Toshi_DiagImage or -100) <= 2 then
                        dessin = "DESSINÉE à cette image"
                        if not role then autres = autres + 1 end
                    else
                        dessin = "pas dessinée"
                    end
                elseif e.RenderOverride == nil then
                    e.RenderOverride = RenduDiag
                    diagRO[e] = true
                    dessin = "dessin vu à la ligne suivante"
                else
                    dessin = "RenderOverride d'un autre code"
                end
                local par = IsValid(e:GetParent()) and (e:GetParent():GetClass() .. " " .. tostring(e:GetParent():EntIndex())) or "aucun, posée à la main"
                morceaux[#morceaux + 1] = string.format("%s %s, parent %s, créée par %s, %s%s", e:GetClass(), m, lien or par,
                    e.Ark_Toshi_Createur or (e:EntIndex() > 0 and "le serveur" or "? (créée avant ark_toshi_diag_lames 1)"),
                    dessin, role and (" [" .. role .. "]") or "")
            end
        end
    end
    return morceaux, autres
end
-- [retours 6 (1) : diagnostic, fin]

local function DiagLames()
    if not (cvDiagLames and cvDiagLames:GetBool()) then
        if diagAllume then EteindreDiag() end
        return
    end
    if not diagAllume then AllumerDiag() end
    local t = RealTime()
    if t < diagLamesT then return end
    diagLamesT = t + 1
    local K, n = Ark_Toshi.Combat, FrameNumber()
    local X = ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.Expert
    local visibles = {}
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) and not ply:IsDormant() then visibles[#visibles + 1] = ply end
    end
    local liste = Candidats(visibles)
    for _, ply in ipairs(player.GetAll()) do
        local w = ply:GetActiveWeapon()
        local p = actifs[ply]
        local morceaux, autres = {}, 0
        if not ply:IsDormant() then morceaux, autres = Representations(ply, IsValid(w) and w or nil, p, n, liste) end
        local refus = IsValid(w) and (w.Ark_Toshi_Contournes or 0) or 0
        if IsValid(w) then w.Ark_Toshi_Contournes = nil end
        if #morceaux > 0 or refus > 0 then
            MsgN(string.format("[Ark_Toshi diag lames +] %s | proxy %s | dessins de l'arme sur le vrai modèle hors RenderOverride, refusés : %d | modèles d'arme près de lui : %d%s",
                ply:Nick(), (p and p.map) and "affiché" or "non", refus, #morceaux, #morceaux > 0 and (" | " .. table.concat(morceaux, " ; ")) or ""))
        end
        if IsValid(w) and K and K.TypeEpee and K.TypeEpee(w) then
            local p = actifs[ply]
            local surCorps = p and p.map and not p.prechauffe
            local doit = surCorps and "corps du proxy" or "vrai joueur"
            local deux = X and X.ActifCetteImage and X.ActifCetteImage(ply)
            local dVue = n - (w._arkDrawnFrame or -100) <= 2
            local droite = not dVue and "personne" or ((p and n - (p.imageArme or -100) <= 2) and "corps du proxy" or "vrai joueur")
            local gauche = "sans objet (une lame)"
            if deux then
                gauche = n - (ply.Ark_KenExpertGaucheImage or -100) > 2 and "personne"
                    or (ply.Ark_KenExpertGaucheSurProxy and "corps du proxy" or "vrai joueur")
            end
            -- retours 3 : la lame au dos (cl_kenjutsu_back.lua) et le vrai modèle de l'arme comptent aussi ; plus d'une
            -- instance de la lame droite à la même image = le défaut « en double »
            local dos = n - (ply.Ark_LameAuDosVue or -100) <= 2
            local surVrai = n - (w.Ark_Toshi_VraiImage or -100) <= 2 and surCorps
            -- retours 6 (1) : + les modèles d'arme dessinés à cette image hors des chemins connus (accrochés au vrai modèle,
            -- à l'arme, ou posés près de lui)
            local instances = (dVue and 1 or 0) + (dos and 1 or 0) + (surVrai and 1 or 0) + autres
            MsgN(string.format("[Ark_Toshi diag lames] %s | %s | mode %s | %s | droite : doit %s, dessinée par %s (%s, masque %s) | gauche : doit %s, dessinée par %s | dos : %s | instances de la lame droite : %d%s",
                ply:Nick(), w:GetClass(), K.Mode(ply), SituationLames(ply, p), doit, droite, p and p.modeArme or "-",
                w.RenderOverride == NeRienDessiner and "posé" or (w.RenderOverride and "AUTRE" or "aucun"),
                deux and doit or "-", gauche, dos and "dessinée" or "rien", instances,
                instances > 1 and " (EN DOUBLE : vrai modèle " .. (surVrai and "oui" or "non") .. ", dos " .. (dos and "oui" or "non")
                    .. ", autres modèles " .. autres .. ")" or ""))
        end
    end
end

-- 22/11 (Toshi : « l'animation de marche et de Shift n'est pas la bonne, ça doit être la garde quand tu ne bouges pas ») :
-- COUCHE DU HAUT DU CORPS des déplacements en garde (C.DEPLACEMENTS_GARDE). Une posture de locomotion qui porte « haut »
-- (K.Locomotion) : le modèle d'anims du proxy joue les JAMBES (pas en 8 directions, corps face à la visée) ; un second
-- modèle d'anims (p.haut, même modèle donc mêmes os) joue la garde de repos du style. Au calcul des os du corps, l'os
-- d'ancrage (Spine) et tout ce qui en part (dos, bras, tête, attaches des mains) viennent de la garde, posés tels qu'à
-- l'arrêt (même orientation par rapport à la visée), translatés pour que le dos reste sur le bassin des jambes ; bassin
-- et jambes viennent du pas. Phase de la garde continue d'une direction à l'autre et avec la garde de repos à l'arrêt
-- (st.hautT0, Posture). Fonctions rangées dans une table : ce fichier est à la limite des 200 locales de premier niveau.
Ark_Toshi.CoucheHaut = Ark_Toshi.CoucheHaut or {}
Ark_Toshi.CoucheHaut.ANCRE = "ValveBiped.Bip01_Spine"
Ark_Toshi.CoucheHaut.ensembles = Ark_Toshi.CoucheHaut.ensembles or {}     -- modèle d'anims -> {ancre = os, [os] = true}
-- os du modèle d'anims pris à la garde : l'ancre et ses descendants (une fois par modèle, liste des os chargée)
function Ark_Toshi.CoucheHaut.Ensemble(anim, mdl)
    local E = Ark_Toshi.CoucheHaut.ensembles
    if E[mdl] then return E[mdl] end
    local ancre = anim:LookupBone(Ark_Toshi.CoucheHaut.ANCRE)
    if not ancre or ancre < 0 then return end
    local e = {ancre = ancre}
    -- 24/11 (torsion bornée) : cuisses, pour le lacet du bassin
    local cg, cd = anim:LookupBone("ValveBiped.Bip01_L_Thigh"), anim:LookupBone("ValveBiped.Bip01_R_Thigh")
    e.cuisseG = (cg and cg >= 0) and cg or nil
    e.cuisseD = (cd and cd >= 0) and cd or nil
    for i = 0, (anim:GetBoneCount() or 0) - 1 do
        local j, k = i, 0
        while j and j >= 0 and k < 128 do
            if j == ancre then e[i] = true break end
            j, k = anim:GetBoneParent(j), k + 1
        end
    end
    E[mdl] = e
    return e
end
-- 24/11 (Toshi : « quand mon perso en taijutsu expert marche sur la gauche, le perso se casse ») : TORSION BORNÉE.
-- Relevé des .mdl (banc_taiexpert_gauche.lua) : les pas en 8 directions tournent le bassin vers le pas (gauche +84°,
-- droite -89°, symétriques), mais les gardes de repos sont tournées vers la DROITE (nut0 : bassin -38°, épaules -57° ;
-- Kenjutsu Expert : bassin -58°). Posé tel quel sur le bassin des jambes, le buste de la garde se tordait de +122° à
-- gauche (+82° en arrière-droite), contre -51° à droite : le perso « cassé » à la taille. Torsion = lacet du bassin des
-- jambes - lacet du bassin de la garde (0 = la garde telle qu'à l'arrêt).
-- 25/11 (Toshi, Shift vers la gauche : « le haut du corps doit toujours regarder en face, comme quand tu cours vers la
-- droite ; là, t'es tout orienté à gauche ») : LE HAUT DU CORPS NE TOURNE PLUS JAMAIS (la correction du 24/11 tournait la
-- garde vers le pas). Ce sont les JAMBES qui s'adaptent : en diagonale arrière (aucun pas n'a le bassin de la garde :
-- ±82°), le modèle des jambes tourne de l'excès au-delà de ±torsion_max, au plus ±jambes_max (panel, C.DEPLACEMENTS_GARDE ;
-- les pieds dévient d'autant du pas), lissé en LISSAGE s, sans allocation. torsion_max = 0 : aucune rotation des jambes.
-- 26/11 (Toshi, option A : « à gauche, le miroir exact de la droite ») : à gauche, la posture de la direction de droite
-- (jambes ET garde) affichée EN MIROIR gauche <-> droite (CoucheHaut.Sources, ci-dessous) ; le pas de droite joué à
-- l'envers du 25/11 (« comme s'il reculait ») est retiré.
-- lissage (s) de la rotation des jambes : plus long qu'une demi-foulée, le balancement du bassin ne la fait pas osciller
Ark_Toshi.CoucheHaut.LISSAGE = 0.25
function Ark_Toshi.CoucheHaut.TorsionMax()
    local D = C.DEPLACEMENTS_GARDE
    local v = D and tonumber(D.torsion_max)
    return (v and v > 0 and v < 180) and v or nil
end
function Ark_Toshi.CoucheHaut.JambesMax()
    local D = C.DEPLACEMENTS_GARDE
    local v = D and tonumber(D.jambes_max)
    return (v and v >= 0) and math.min(v, 90) or 30
end
-- lacet (°) du bassin d'un modèle d'anims posé : perpendiculaire à la ligne des cuisses (gauche -> droite), 0 = l'avant
function Ark_Toshi.CoucheHaut.LacetBassin(ent, e)
    local g = e.cuisseG and ent:GetBoneMatrix(e.cuisseG)
    local d = e.cuisseD and ent:GetBoneMatrix(e.cuisseD)
    if not (g and d) then return end
    local a, b = g:GetTranslation(), d:GetTranslation()
    return math.deg(math.atan2(b.x - a.x, a.y - b.y))
end
-- 23/11 (marche fluide, C.MARCHE_FLUIDE) : LE MOTEUR FAIT SON PROPRE FONDU À CHAQUE CHANGEMENT DE SÉQUENCE d'une entité
-- animée (C_BaseAnimating::MaintainSequenceTransitions) : l'ancienne séquence reste mélangée, figée à son dernier cycle, et
-- s'efface en 0,2 s (fadein / fadeout des .mdl : ark_toshi_classique, mod12). Sur le modèle d'anims du proxy, il
-- s'ajoutait à notre fondu (depuis la pose affichée) : deux fondus pour un changement de pas, et à chaque changement
-- rapide une séquence de plus dans la file. EF_NOINTERP vide cette file : notre fondu reste le seul. Posé (ou retiré si le
-- panel coupe la marche fluide) seulement quand il change.
function Ark_Toshi.CoucheHaut.SansFonduMoteur(e)
    local K = Ark_Toshi.Combat
    local sans = (K and K.MarcheFluide and K.MarcheFluide()) or false
    if (e.Ark_Toshi_SansFondu or false) == sans or not e.AddEffects then return end
    e.Ark_Toshi_SansFondu = sans
    if sans then e:AddEffects(EF_NOINTERP) else e:RemoveEffects(EF_NOINTERP) end
end
-- départ de la garde (CurTime - cycle x durée) quand le VRAI modèle la joue déjà (Kenjutsu Expert à l'arrêt), sinon nil
function Ark_Toshi.CoucheHaut.PhaseVrai(ent, seq)
    if not (IsValid(ent) and seq and ent.GetSequence) then return end
    local id = SeqId(ent, seq)
    if id < 0 or ent:GetSequence() ~= id then return end
    return CurTime() - (ent:GetCycle() or 0) * math.max(DureeSeq(ent, seq), 0.01)
end
-- Think du proxy, après la pose du modèle d'anims : couche du haut du corps de la posture en cours (ou éteinte). Le second
-- modèle reste créé jusqu'au retrait du proxy (Liberer) : arrêt et reprise de la marche ne recréent rien.
function Ark_Toshi.CoucheHaut.Poser(p, st, pos, ang, t, dt)       -- dt : temps à avancer (08/12, cadence du Think)
    -- 26/11 : posture affichée en miroir (déplacement vers la gauche) : corrections du miroir du modèle du corps, calculées
    -- ici (Think : la sonde n'est jamais créée pendant un calcul d'os), une fois par proxy (même modèle du corps), puis
    -- Sources au calcul des os
    local inf
    if st.miroir and IsValid(p.corps) then
        inf = p.miroirInf
        if not inf then inf = InfosMiroir(p.corps) or nil p.miroirInf = inf end
    end
    p.miroir = inf
    local seq = st.haut
    if not seq or not p.map or not IsValid(p.anim) then p.hautActif = nil return end
    local mdl, id, duree = ModelePour(seq)
    if not mdl or mdl ~= p.mdl then p.hautActif = nil return end
    -- 24/11 : couche qui (re)commence : torsion à remesurer, aucune correction reprise d'avant
    if not p.hautActif then p.hautTorsion, p.hautCorr = nil, 0 end
    local h = p.haut
    if not IsValid(h) then
        h = ClientsideModel(mdl, RENDERGROUP_OTHER)
        if not IsValid(h) then p.hautActif = nil return end
        h:SetNoDraw(true)
        p.haut = h
    end
    Ark_Toshi.CoucheHaut.SansFonduMoteur(h)
    p.hautEns = p.hautEns or Ark_Toshi.CoucheHaut.Ensemble(p.anim, mdl)
    h:SetPos(pos)
    -- 25/11 : la garde reste face à la visée (lacet du corps), toujours
    h:SetAngles(ang)
    -- torsion bornée par les JAMBES : le modèle des jambes tourne de l'excès mesuré (Preparer), borné, lissé
    local CH = Ark_Toshi.CoucheHaut
    local tmax, T, cible = CH.TorsionMax(), p.hautTorsion, 0
    if tmax and T then
        local jm = CH.JambesMax()
        cible = math.Clamp(T - math.Clamp(T, -tmax, tmax), -jm, jm)
    end
    local c = p.hautCorr or 0
    c = c + (cible - c) * (1 - math.exp(-(dt or FrameTime()) / math.max(CH.LISSAGE, 0.001)))
    if math.abs(c) < 0.01 then c = 0 end
    p.hautCorr, p.hautCorrPose = c, c
    if c ~= 0 then
        local a = p.hautAng
        if not a then a = Angle() p.hautAng = a end
        a:SetUnpacked(ang.p, ang.y - c, ang.r)
        p.anim:SetAngles(a)
    end
    if h:GetSequence() ~= id then h:ResetSequence(id) end
    h:SetPlaybackRate(0)
    h:SetCycle(((t - (st.hautT0 or t)) / math.max(duree or 1, 0.01)) % 1)
    h:InvalidateBoneCache()
    p.hautActif = p.hautEns ~= nil or nil
end
-- au calcul des os (après anim:SetupBones) : couche active ? écart dos de la garde -> dos des jambes (p.hautDecal)
function Ark_Toshi.CoucheHaut.Preparer(p, anim)
    local h, e = p.haut, p.hautEns
    if not (p.hautActif and e and IsValid(h)) then return false end
    h:SetupBones()
    local a, b = anim:GetBoneMatrix(e.ancre), h:GetBoneMatrix(e.ancre)
    if not (a and b) then return false end
    local d = a:GetTranslation()
    d:Sub(b:GetTranslation())
    p.hautDecal = d
    -- 24/11 : torsion de la composition, jambes ramenées à leur lacet sans la rotation posée (25/11 : jambes, pas la garde)
    local CH = Ark_Toshi.CoucheHaut
    local yj, yg = CH.LacetBassin(anim, e), CH.LacetBassin(h, e)
    p.hautTorsion = (yj and yg) and math.AngleDifference(yj + (p.hautCorrPose or 0), yg) or nil
    return true
end
-- 26/11 : POSES SOURCES des os du corps (index du corps -> matrice monde), à la place de la lecture os par os : modèle
-- d'anims, ou garde par-dessus (Os). Posture en miroir (p.miroir = {cp = os opposés, C = corrections}, InfosMiroir : le
-- miroir exact de la peau, comme la garde en miroir du vrai modèle, MiroirOs) : chaque os prend la pose de son opposé,
-- réfléchie par le plan avant-haut du corps (position du modèle d'anims, lacet du corps p.angPose) : S_i = W x S_j x C_i.
-- Les os sans opposé recopié gardent leur pose. Le fondu (depuis la pose affichée), la sortie vers le vrai modèle, les
-- retouches et l'équipement porté travaillent ensuite sur ces poses : le changement de côté passe par le fondu habituel.
-- Tables réutilisées par proxy (p.srcS, p.srcM) : rien d'alloué par calcul hors des matrices elles-mêmes.
function Ark_Toshi.CoucheHaut.Sources(p, anim, corps, nb, haut)
    local S = p.srcS
    if not S then S = {} p.srcS = S end
    local map = p.map
    for i = 0, nb - 1 do
        local ia = map[i]
        S[i] = (ia and ia >= 0) and (haut and Ark_Toshi.CoucheHaut.Os(p, anim, ia) or anim:GetBoneMatrix(ia)) or nil
    end
    local inf = p.miroir
    if not inf then return S end
    local E = p.miroirE
    if not E then E = Matrix() p.miroirE = E end
    local a = p.miroirA
    if not a then a = Angle() p.miroirA = a end
    a:SetUnpacked(0, p.angPose and p.angPose.y or anim:GetAngles().y, 0)
    E:SetAngles(a)
    E:SetTranslation(anim:GetPos())
    local W = E * S_LOC * E:GetInverseTR()
    local M = p.srcM
    if not M then M = {} p.srcM = M end
    for i = 0, nb - 1 do
        local j, Ci = inf.cp[i] or i, inf.C[i]
        local bj = S[j]
        if S[i] and bj and Ci then M[i] = W * bj * Ci else M[i] = S[i] end
    end
    return M
end
-- matrice monde de l'os ia du modèle d'anims : garde (haut du corps) ou jambes
function Ark_Toshi.CoucheHaut.Os(p, anim, ia)
    if p.hautEns[ia] then
        local m = p.haut:GetBoneMatrix(ia)
        if m then
            local tr = m:GetTranslation()
            tr:Add(p.hautDecal)
            m:SetTranslation(tr)
            return m
        end
    end
    return anim:GetBoneMatrix(ia)
end

-- report staff 22/12 (Kanban absent) : « en mode combat, lorsqu'on ne bouge pas, on dirait que le joueur n'est plus
-- transformé » (Métamorphose Requin). Le corps du proxy copie le joueur UNE fois, à sa création : modèle, peau,
-- sous-matériau du corps (CopierApparence), taille. Une garde tenue à l'arrêt garde le même geste (seq, t0) et le corps
-- n'était jamais refait : transformé sur place, le joueur restait dessiné avec son corps d'avant la forme tant qu'il ne
-- bougeait pas (et en requin après la fin de forme ; idem pour toute technique qui change le modèle). Relu 5 fois par
-- seconde contre ce qui a été copié (pas contre le corps, que d'autres systèmes peuvent retoucher) : un changement
-- refait le corps ; la taille suit (le requin grandit en 0,5 s).
local function ApparenceProxyPerimee(p, ent)
    local t = CurTime()
    if (p.apparenceT or 0) > t then return false end
    p.apparenceT = t + 0.2
    if not IsValid(p.corps) then return false end
    -- 22/12 (Toshi : peau Hoshigaki perdue en garde) : le vrai modèle masqué ne repasse plus par le PostPlayerDraw qui pose
    -- la teinte de peau ; elle est reposée ici (dirty-guard : rien en régime établi) et la sous-matière comparée ci-dessous
    -- refait le corps si elle a changé
    if ARK_ReappliquerPeau then ARK_ReappliquerPeau(ent) end
    if (ent:GetModel() or "") ~= p.copieModele or ent:GetSkin() ~= p.copiePeau
        or (ent:GetSubMaterial(0) or "") ~= p.copieSousMat then
        return true
    end
    TailleCorps(p, ent)
    return false
end

local function Proxy(ent, st)
    local p = actifs[ent]
    if p and ApparenceProxyPerimee(p, ent) then
        Liberer(ent)
        p = nil
    end
    if p and p.seq == st.seq and p.t0 == st.t0 then return p end
    local mdl, id, duree = ModelePour(st.seq)
    if not mdl then
        Liberer(ent)
        return
    end
    st.duree = duree
    -- coup suivant du combo (ou reprise pendant le retour à la garde) : même
    -- proxy, fondu depuis la dernière pose affichée
    if p and p.mdl == mdl and IsValid(p.anim) and IsValid(p.corps) and p.corps:GetModel() == ent:GetModel() then
        p.seq, p.t0, p.id = st.seq, st.t0, id
        TailleCorps(p, ent)                 -- /setsize a pu la changer depuis le geste précédent
        if p.derniers then
            local src, attache = SourceFondu(p.derniers, p.corps)
            p.fondu = {t0 = CurTime(), d = st.fin or C.FONDU_ENTREE, src = src, attache = attache, lineaire = st.lineaire}
        end
        p.sortie = nil
        p.prechauffe = nil
        return p
    end
    Liberer(ent)
    p = {seq = st.seq, t0 = st.t0, id = id, mdl = mdl, mEch = Matrix(), ox = 0, oy = 0, oz = 0}
    p.anim = ClientsideModel(mdl, RENDERGROUP_OTHER)
    p.anim:SetNoDraw(true)
    p.corps = ClientsideModel(ent:GetModel(), RENDERGROUP_OPAQUE)
    p.corps:SetNoDraw(true)                -- visible une fois les os prêts
    TailleCorps(p, ent)                     -- taille du personnage (et bornes de rendu)
    p.fixe = CorpsFixe(ent) or nil
    if p.fixe then
        PoserCorps(p, ORIGINE_FIXE)
        p.corps:DrawShadow(false)
    end
    if ARK_ReappliquerPeau then ARK_ReappliquerPeau(ent) end     -- 22/12 : teinte de peau posée avant la copie
    CopierApparence(ent, p.corps)
    p.copieModele, p.copiePeau, p.copieSousMat = ent:GetModel() or "", ent:GetSkin(), ent:GetSubMaterial(0) or ""   -- 22/12 : ApparenceProxyPerimee
    -- 15/11 : os dynamiques du PM (manches, pans de veste : jigglebones, non écrivables) calculés par le moteur depuis la
    -- pose propre du corps affiché : pose de repos du joueur plutôt que la référence bras en croix (manches à l'horizontale)
    if GetConVar("ark_toshi_corps_idle") == nil or GetConVar("ark_toshi_corps_idle"):GetBool() then
        local sq = p.corps:LookupSequence("idle_all_01")
        if not sq or sq < 0 then sq = p.corps:LookupSequence("idle_unarmed") end
        if sq and sq >= 0 then p.corps:ResetSequence(sq) p.corps:SetCycle(0) p.corps:SetPlaybackRate(0) end
    end
    local function Dessiner(corps)
        -- position du corps et du modèle d'anims reprise AU RENDU : posée dans Think, elle aurait une image de retard sur le
        -- joueur interpolé (corps proxy décalé / dédoublé à grande vitesse)
        -- 18/11 : avec Ark_Toshi.OsCorps (rendu 3D), le corps n'est jamais dessiné sur un calcul du moteur : voir plus bas
        local calcul = Ark_Toshi.OsCorps
        if IsValid(ent) and IsValid(p.anim) and not (calcul and p.map) then
            local pos = ent:GetPos()
            if pos:DistToSqr(corps:GetPos()) > 0.25 then
                PoserCorps(p, pos)
                p.anim:InvalidateBoneCache()
                corps:InvalidateBoneCache()
            end
        end
        if not IsValid(p.anim) or not p.map then return end      -- os pas prêts : rien plutôt que la pose de référence
        if IsValid(ent) and Ark_Toshi.Cache(ent) then return end  -- retours 3 : joueur invisible, mort... : rien du tout
        if calcul and IsValid(ent) then calcul(p, ent:GetPos()) else pcall(ManipCorps, p, corps) end
        corps:DrawModel()
        if IsValid(ent) then
            DessinerLames(corps, ent)
            DessinerArme(ent, p)
            -- 22/11 : l'équipement porté (masque, chapeau, dos, accessoires...) : sur le corps (cl_ark_toshi_equipement.lua)
            if Ark_Toshi.DessinerEquipement then Ark_Toshi.DessinerEquipement(ent, p) end
        end
    end
    -- 18/12 : temps du dessin, pour la surveillance passive des FPS (sh_ark_fps_surveillance.lua) : aucun crochet ne le voit
    p.corps.RenderOverride = function(corps)
        local t = SysTime()
        Dessiner(corps)
        local S = ARK_FPSSURV
        if S and S.dbl then S.dbl, S.dblN = S.dbl + SysTime() - t, S.dblN + 1 end
    end
    -- 15/11 : os du modèle joueur que le moteur refuse d'écrire au dessin (procéduraux, ou sans sommet du maillage) :
    -- règle d'Ecrire (EcrivableDessin hors de notre calcul complet)
    -- Pas d'EF_BONEMERGE : les os du modèle joueur absents du modèle d'anims
    -- (torsion, veste, cheveux…) resteraient au point zéro et étireraient le
    -- maillage. On recopie les os communs et les autres suivent leur parent
    -- avec leur transformation locale de base. Par-dessus : les fondus
    -- (entrée depuis la pose affichée ; sortie vers la garde pendant que
    -- l'anim finit de jouer dessous).
    local anim = p.anim
    p.corps:AddCallback("BuildBonePositions", function(corps, nb)
        if not IsValid(anim) or not p.map or p.captureBase then return end
        -- corps non dessiné (vue à la première personne, entité masquée) : ses os
        -- sont calculés hors rendu et le moteur refuse l'écriture (« Bone is
        -- unwriteable », signalé sans lever d'erreur : le pcall ne le voit pas)
        if corps:GetNoDraw() and not p.dessinManuel then return end
        local sortie, fondu = p.sortie, p.fondu
        local ws = sortie and PoidsFondu(sortie, CurTime())
        local wf = fondu and PoidsFondu(fondu, CurTime())
        anim:SetupBones()
        -- 22/11 : déplacements en garde : haut du corps pris à la garde de repos (Ark_Toshi.CoucheHaut)
        local CH = Ark_Toshi and Ark_Toshi.CoucheHaut
        local haut = CH and CH.Preparer(p, anim)
        NouvellePasse()
        local ancien, nouveau = {}, {}
        -- 18/11 : fondu attaché au corps (SourceFondu) : repère du corps à cette image
        local repere = fondu and wf < 1 and fondu.attache and MatEnt(corps) or nil
        -- 23/11 (Toshi : « à la fin, ça reprend la bonne animation ») : la pose du vrai modèle vers laquelle le corps rend la
        -- main est lue au Think, AVANT l'interpolation (une image de retard), et figée pendant la préchauffe (deux de plus) :
        -- en marchant, le corps restait derrière le joueur (7 u à 200 u/s, 15 u à 450) puis sautait sur le vrai modèle,
        -- objets portés compris. Elle est reportée à la place du corps à cette image.
        local dCible = sortie and p.cibleOrigine and corps:GetPos() - p.cibleOrigine or nil
        if dCible and dCible:LengthSqr() < 1e-6 then dCible = nil end
        -- pose du moteur (à la taille du personnage) ramenée à la taille 1 : tout le calcul se fait sans échelle
        local s = p.echelle or 1
        for i = 0, nb - 1 do
            local a = corps:GetBoneMatrix(i)
            if a and s ~= 1 then Echeller(a, 1 / s, p.ox, p.oy, p.oz) end
            ancien[i] = a
        end
        local S = ARK_FPSSURV                               -- 18/12 : calculs d'os par image (surveillance passive des FPS)
        if S and S.dblCalc then S.dblCalc = S.dblCalc + 1 end
        -- diagnostic (banc) : écart entre la pose du moteur (manipulations comprises) et celle du proxy
        if Ark_Toshi.DiagManipOn then
            local e = 0
            for i = 0, nb - 1 do
                local ia = p.map[i]
                local ma = ia and ia >= 0 and anim:GetBoneMatrix(ia)
                if ma and ancien[i] then e = math.max(e, ma:GetTranslation():Distance(ancien[i]:GetTranslation())) end
            end
            Ark_Toshi.DiagManip = e
            -- étirement des os procéduraux : écart à leur distance de base au parent
            local j = 0
            if p.baseLocal then
                for i = 0, nb - 1 do
                    local par = corps:GetBoneParent(i)
                    if par >= 0 and corps:BoneHasFlag(i, BONE_ALWAYS_PROCEDURAL) and ancien[i] and ancien[par] and p.baseLocal[i] then
                        j = math.max(j, math.abs(ancien[i]:GetTranslation():Distance(ancien[par]:GetTranslation()) - p.baseLocal[i]:GetTranslation():Length()))
                    end
                end
            end
            Ark_Toshi.DiagJiggle = j
            Ark_Toshi.DiagSuivi = nil
        end
        -- 26/11 : poses sources (garde par-dessus, miroir à gauche) : Ark_Toshi.CoucheHaut.Sources
        local sources = CH and CH.Sources and CH.Sources(p, anim, corps, nb, haut)
        for i = 0, nb - 1 do
            local m
            local ia = p.map[i]
            if ia and ia >= 0 then
                m = sources and sources[i] or anim:GetBoneMatrix(ia)
            else
                local par = corps:GetBoneParent(i)
                if par >= 0 and nouveau[par] and ancien[par] and ancien[i] then
                    m = nouveau[par] * ancien[par]:GetInverseTR() * ancien[i]
                end
            end
            if m and fondu and wf < 1 and fondu.src[i] then
                local src = fondu.src[i]
                if repere then
                    local w = repere * src
                    src = {w:GetTranslation(), Quat(w)}
                end
                m = Melange(src, m, wf)
            end
            -- os recopiés : vers la garde ; les autres suivent déjà leur parent
            if sortie and ia and ia >= 0 then
                local cible = p.cibleSortie and p.cibleSortie[i]
                if cible and dCible then cible = Matrix(cible) cible:SetTranslation(cible:GetTranslation() + dCible) end
                if m and cible then m = Melange({m:GetTranslation(), Quat(m)}, cible, ws) else m = cible or m end
            end
            -- 15/11 : os que le moteur n'écrit jamais (os procéduraux, os inutilisés par le maillage : tenues d'Arkaïa)
            -- : pas d'écriture (sinon une erreur par image, « l'addon génère des erreurs »). Os hors du calcul en cours : pas écrit, mais sert aux os enfants ; os refusé : sa pose du moteur
            if m then
                if Ecrire(corps, i, AEcrire(p, m)) == nil then nouveau[i] = ancien[i] else nouveau[i] = m end
            else
                nouveau[i] = ancien[i]
            end
        end
        -- épaules détendues (C.EPAULES) : p.derniers reste sans retouche (source des fondus) ; la pose du vrai modèle
        -- (cible de sortie, départ d'un fondu « reel ») l'a déjà : poids réduit d'autant
        local fe = 1
        if sortie then fe = fe * (1 - ws) end
        if fondu and fondu.reel and wf < 1 then fe = fe * wf end
        pcall(HancheOs, corps, nb, ent, fe)
        pcall(BassinOs, corps, nb, ent, fe)
        DosOs(corps, nb, ent, fe)
        EpaulesOs(corps, nb, ent, fe)
        pcall(RegardOs, corps, nb, ent, fe)
        if Ark_Toshi.DiagManipOn then
            local e, qui = 0, "-"
            for i = 0, nb - 1 do
                local par = corps:GetBoneParent(i)
                local ia = p.map[i]
                if par >= 0 and nouveau[i] and nouveau[par] and ancien[i] and ancien[par] then
                    local d = math.abs(nouveau[i]:GetTranslation():Distance(nouveau[par]:GetTranslation()) - ancien[i]:GetTranslation():Distance(ancien[par]:GetTranslation()))
                    if d > e then e, qui = d, corps:GetBoneName(i) end
                end
            end
            Ark_Toshi.DiagSuivi = string.format("%.2f %s", e, qui)
        end
        if fondu and wf >= 1 then p.fondu = nil end
        p.derniers = nouveau
    end)
    if not ent:IsPlayer() then
        p.ancienRendu = ent.RenderOverride
        ent.RenderOverride = function() end
    end
    -- l'arme en main (vraie lame du serveur, toutes formes) : greffée au corps (PrendreArme), plus de copie d'os
    ent.Ark_Toshi_Proxy = p
    actifs[ent] = p
    return p
end

-- Démarre un geste chez ce client : message d'anims du serveur, ou coup prédit du joueur local (18/11)
function Ark_Toshi.DemarrerAnimLocale(ent, seq, rate, off, boucle, t0, fin, fout, jusqua)
    local st = {seq = seq, rate = rate, off = off, boucle = boucle, t0 = t0, duree = DureeSeq(ent, seq), fin = fin, fout = fout,
                jusqua = (jusqua and jusqua > 0) and jusqua or nil}
    ent.Ark_Toshi_Anim = st
    animes[ent] = true
    Ark_Toshi.ListeSale = true          -- liste commune des Think (Ark_Toshi.ListeCombat) à refaire
    return st
end

net.Receive("ark_toshi_anim", function()
    local ent = net.ReadEntity()
    local seq = net.ReadString()
    if not IsValid(ent) then return end
    if seq == "" then
        ent.Ark_Toshi_Anim = nil
        ent.Ark_Toshi_ParfaiteJusqua = nil          -- 18/11 : garde parfaite coupée (garde baissée, brisée, mort)
        Liberer(ent)
        return
    end
    local rate, off, boucle, t0 = net.ReadFloat(), net.ReadFloat(), net.ReadBool(), net.ReadDouble()
    local fin, fout = net.ReadFloat(), net.ReadFloat()
    local jusqua = net.ReadFloat()
    -- 22/11 : annonce de la fenêtre de la garde parfaite (Ark_Toshi.AnnoncerParade), sans geste : elle apprend la fenêtre
    -- au client (échéance t0 + jusqua) et démarre le bouclier de parade devant le pareur (cl_ark_toshi_fx.lua). Les gestes
    -- de la fenêtre sont ceux de la famille de garde du mode (K.PoseGarde) : aucun geste démarré ici.
    local K = Ark_Toshi.Combat
    if K and seq == K.ANNONCE_PARADE then
        if jusqua > 0 then
            ent.Ark_Toshi_ParfaiteJusqua = t0 + jusqua
            ent.Ark_Toshi_GardeTombee = nil
            if Ark_Toshi.BouclierParade then Ark_Toshi.BouclierParade(ent) end
        elseif K.ParadeFermee then
            K.ParadeFermee(ent, t0)                 -- 22/11 : parade fermée par le coup paré, garde tombée à t0
        end
        return
    end
    -- 18/11 : coup du joueur local déjà prédit (cl_ark_toshi_combat.lua) : confirmé sans repartir du début
    if Ark_Toshi.ConfirmerCoup and ent == LocalPlayer() and Ark_Toshi.ConfirmerCoup(ent, seq, t0) then return end
    Ark_Toshi.DemarrerAnimLocale(ent, seq, rate, off, boucle, t0, fin, fout, jusqua)
end)

-- 18/11 : gel à l'impact remis au panel (C.GEL, sv_ark_toshi.lua GelImpact) : les gestes de l'attaquant et de la
-- victime se figent ici aussi. Aucun message tant que les clés sont à 0.
net.Receive("ark_toshi_arret", function()
    local att, vic, t0 = net.ReadEntity(), net.ReadEntity(), net.ReadDouble()
    local ga, gv = net.ReadFloat(), net.ReadFloat()
    if ga > 0 then Ark_Toshi.Geler(att, t0, ga) end
    if gv > 0 then Ark_Toshi.Geler(vic, t0, gv) end
end)

-- Le vrai modèle masqué pendant un coup en proxy (dès que le corps est prêt)
-- Fin d'un fondu de sortie : le vrai modèle, masqué pendant tout le proxy, n'a pas été dessiné, donc pas animé ; sa
-- première image affichée sortirait dans sa pose de référence (bras en croix). Il est
-- d'abord dessiné INVISIBLE deux images (ni couleur ni profondeur) pendant que le corps du proxy tient la pose finale,
-- puis le proxy est retiré.
-- 15/11 : corps dessiné sur place (p.fixe) : dessiné ici, avec le joueur (visibilité, ombre, éclairage du joueur),
-- déplacé seulement par la matrice de modèle
local function DessinerFixe(ply, p)
    if not (p.visible and IsValid(p.corps) and IsValid(p.anim)) then return end
    if Ark_Toshi.Cache(ply) then return end                       -- retours 3 : joueur invisible : rien du tout
    local d = ply:GetPos() - ORIGINE_FIXE
    p.decal = d
    local m = Matrix()
    m:SetTranslation(d)
    cam.PushModelMatrix(m, true)
    pcall(render.SetLightingOrigin, ply:GetPos() + Vector(0, 0, 40))
    p.dessinManuel = true
    pcall(ManipCorps, p, p.corps)
    pcall(p.corps.DrawModel, p.corps)
    pcall(DessinerLames, p.corps, ply)
    pcall(DessinerArme, ply, p)
    if Ark_Toshi.DessinerEquipement then Ark_Toshi.DessinerEquipement(ply, p) end      -- 22/11 : équipement porté
    if p.greffes then
        for c in pairs(p.greffes) do
            if IsValid(c) and c:GetParent() == p.corps then pcall(c.DrawModel, c) end
        end
    end
    p.dessinManuel = nil
    cam.PopModelMatrix()
end
-- 17/12 : pendant la préchauffe, l'écriture à l'écran est fermée du PrePlayerDraw au PostPlayerDraw. Si un autre crochet masque
-- le joueur entre les deux (return true), le moteur n'appelle pas PostPlayerDraw : l'écran resterait figé ou noir. `ferme` garde
-- le joueur pour qui elle est fermée ; elle est rouverte au plus tard au joueur suivant ou à la fin du dessin opaque.
do      -- bloc : ce fichier est à une variable locale près de la limite de Lua (200)
local ferme
local function Rouvrir()
    if IsValid(ferme) then ferme.Ark_Toshi_Invisible = nil end
    ferme = nil
    render.OverrideColorWriteEnable(false, false)
    render.OverrideDepthEnable(false, false)
end
hook.Add("PostDrawOpaqueRenderables", "Ark_Toshi_ProxyRouvrir", function() if ferme then Rouvrir() end end)
hook.Add("PostDrawTranslucentRenderables", "Ark_Toshi_ProxyRouvrir", function() if ferme then Rouvrir() end end)
hook.Add("PrePlayerDraw", "Ark_Toshi_Proxy", function(ply)
    if ferme then Rouvrir() end
    -- joueur dessiné à cette image (Ark_Toshi_Rendu3D : seuls les joueurs à l'écran ont leur squelette calculé par nous)
    local p
    if LR.on then
        local t = LR.E.GetTable(ply)
        if retouches[ply] then
            if t then t.Ark_Toshi_ImageDessin = FrameNumber() else ply.Ark_Toshi_ImageDessin = FrameNumber() end
        end
        p = t and t.Ark_Toshi_Proxy
    else
        if retouches[ply] then ply.Ark_Toshi_ImageDessin = FrameNumber() end
        p = ply.Ark_Toshi_Proxy
    end
    -- 13/12/2026 (Slayn : « yurei mugen ne voie pas Gin gensai ») : proxy ORPHELIN = champ resté sur le joueur alors
    -- qu'actifs ne le suit plus (Liberer ne l'efface que sur une entité valide ; son corps est déjà détruit). Il masquait
    -- le vrai modèle pour toujours sans rien dessiner à sa place : joueur invisible pour ce client seul (16 cas sur le
    -- serveur ce soir-là). Effacé ici, le vrai modèle se dessine ; l'arme revient seule (NeRienDessiner lit actifs).
    if p and actifs[ply] ~= p then
        if LR.on then
            local t = LR.E.GetTable(ply)
            if t then t.Ark_Toshi_Proxy = nil end
        else
            ply.Ark_Toshi_Proxy = nil
        end
        return
    end
    if p and p.fixe and p.map then DessinerFixe(ply, p) end
    if p and p.map then
        -- vrai modèle masqué ; son arme est dessinée avec le corps (DessinerArme). Retours 3 : l'arme en main est reprise
        -- à l'image même si elle a changé ou si un autre code a reposé son rendu (plus d'arme du vrai joueur par-dessus)
        local w = ArmeTenue(ply)
        if w and (p.arme ~= w or w.RenderOverride ~= NeRienDessiner) then PrendreArme(ply, p) end
        if p.prechauffe then
            render.OverrideColorWriteEnable(true, false)
            render.OverrideDepthEnable(true, false)
            ply.Ark_Toshi_Invisible = true       -- lu aussi par cl_kenjutsu_back.lua
            ferme = ply
            return
        end
        return true
    end
end)
hook.Add("PostPlayerDraw", "Ark_Toshi_ProxyInvisible", function(ply) if ferme == ply then Rouvrir() end end)
end

-- Début du rendu 3D (une fois par image, avant tout dessin du monde : armes, têtes, joueurs) :
--  * corps des proxys : posés à la position du joueur, squelette calculé par nous (pose fraîche, masque complet) ;
--  * vrais modèles DESSINÉS dont nous retouchons les os (miroir, épaules, dos, cou ; voir FenetreEcriture) : squelette
--    complet recalculé par nous (OsLua). Les calculs suivants de l'image (dessin, fusion des accessoires, attaches) le
--    trouvent prêt et ne rappellent pas nos rappels : plus aucune écriture dans un calcul partiel. Un joueur qui entre
--    dans le champ a une image sans retouche (son premier dessin), comme le moteur qui ne calcule pas les joueurs hors champ.
-- Le vrai modèle masqué par un proxy n'est plus touché (plus de copie de pose).
local function RetoucheActive(ply)
    local eL, eR = ply.Ark_Toshi_EpL, ply.Ark_Toshi_EpR
    return (ply.Ark_Toshi_Miroir or 0) > 0 or (ply.Ark_Toshi_DosW or 0) > 0 or (ply.Ark_Toshi_TeteW or 0) > 0
        or (ply.Ark_Toshi_GardeTeteW or 0) > 0 or (eL and eL.force > 0) or (eR and eR.force > 0)
end
-- Retours 5 (2), 16/11 (Toshi : « quand je mets la garde et je bouge la tête, elle se décolle ») : la tête (ARKHead), la
-- tête d'Éveil, les accessoires et l'arme fusionnés aux os (EF_BONEMERGE) recopient les os de leur parent quand LEUR
-- squelette se calcule, puis le gardent toute l'image. Quand le perso tourne (en garde, le corps suit la caméra), son
-- ombre est redessinée AVANT ce rendu 3D, tête comprise : la tête recopiait un squelette du moteur, sans nos retouches
-- (une lame : pose non mirrorée ; corps du proxy : os hors du calcul du moteur), puis le corps était recalculé ici, pas
-- elle. Tête et cou ne venaient plus du même squelette. Après chacun de nos calculs complets, le squelette des enfants
-- fusionnés est donc périmé : il se recopie à leur dessin, sur ce calcul. Banc : section AJ. Liste des enfants relue
-- toutes les 0,25 s (GetChildren crée une table) ; greffes du proxy (p.greffes) toujours à jour ; rien de créé par image.
local fusionnes = setmetatable({}, {__mode = "k"})      -- parent -> {t = prochaine relecture, n = nombre, [1..n] = enfants}
local function RefusionnerEnfants(parent, greffes)
    local f, t = fusionnes[parent], RealTime()
    if not f then f = {t = 0, n = 0} fusionnes[parent] = f end
    if t >= f.t then
        f.t = t + 0.25
        local n = 0
        for _, c in ipairs(parent:GetChildren()) do
            if IsValid(c) and c:IsEffectActive(EF_BONEMERGE) then n = n + 1 f[n] = c end
        end
        for k = n + 1, f.n do f[k] = nil end
        f.n = n
    end
    for k = 1, f.n do
        local c = f[k]
        if IsValid(c) and c:GetParent() == parent then c:InvalidateBoneCache() end
    end
    if greffes then
        for c in pairs(greffes) do
            if IsValid(c) and c:GetParent() == parent then c:InvalidateBoneCache() end
        end
    end
end
-- 18/11 (Toshi, captures en course : « la tête des persos se décolle quand ils courent ») : NOTRE CALCUL COMPLET DU CORPS
-- DU PROXY, AVANT TOUT DESSIN DE L'IMAGE. La tête (ARKHead) n'a aucun sommet sur le corps : son Head1 n'est écrit que dans
-- ce calcul (OsLua), jamais dans un calcul du moteur (os du maillage seulement, voir Ecrire). Or le rendu 3D sautait la vue
-- principale dès qu'elle dessine le ciel 2D (2e argument de PreDrawOpaqueRenderables vrai : en ville, OPTIMISATION.md
-- 4 bis) : le corps n'y était calculé que par le moteur, et la tête recopiait un Head1 jamais écrit, celui de la pose de
-- référence. Cou de l'anim, tête de la référence : 7 à 10 u d'écart en course, rien en intérieur (banc
-- banc_toshi_tete_course.lua). Maintenant le calcul complet est fait au premier besoin de l'image (rendu 3D, ou le dessin
-- du corps s'il vient avant : ombres) et refait si le joueur a bougé depuis ; les manches (ManipCorps) se posent juste
-- avant, une fois par image, pour que rien n'invalide ce squelette entre lui et les dessins ; puis les greffes (tête,
-- accessoires) le recopient (RefusionnerEnfants).
function Ark_Toshi.OsCorps(p, pos)
    local n = FrameNumber()
    local bouge = pos and pos:DistToSqr(p.corps:GetPos()) > 0.25
    if p.imageOs == n and not bouge then return end
    if bouge then
        PoserCorps(p, pos)
        p.anim:InvalidateBoneCache()
    end
    if p.imageOs ~= n then pcall(ManipCorps, p, p.corps) end
    p.imageOs = n
    p.corps:InvalidateBoneCache()
    OsLua(p.corps)
    RefusionnerEnfants(p.corps, p.greffes)
end
if CLIENT then
    local imageOs = -1
    -- 21/11 (convoi, Slayn : « les fps c'est pas bon ») : LE CALCUL DES CORPS QUE PERSONNE NE VOIT. Mesuré sur 74 clients :
    -- chacun calculait à chaque image le squelette complet (OsCorps, 0,36 ms l'un) de 5,7 doubles en moyenne, dont 0,6
    -- seulement à l'écran : 1,5 hors de la zone envoyée au client, 2,5 à plus de 3 000 u, 1,0 hors du champ (2,9 ms par
    -- image). Sauté désormais pour un double dont le joueur est dormant, à plus de 3 500 u de la caméra, ou hors du champ
    -- (au-delà de 75°) à plus de 400 u. Toujours calculés : le sien, les proches (ombres portées dans le champ), et tous
    -- quand la vue principale de l'image n'est pas connue. En jeu : 74 % des calculs évités, 2,9 -> 0,65 ms par image.
    local oeilPos, oeilDir, oeilImage = nil, nil, -10
    hook.Add("RenderScene", "Ark_Toshi_TriOeil", function(o, a)
        oeilPos, oeilDir, oeilImage = o, a:Forward(), FrameNumber()
        local oeilTri = Ark_Toshi.OeilTri      -- 08/12 : aussi pour la cadence des Think (Ark_Toshi.Cadence)
        oeilTri.pos, oeilTri.dir, oeilTri.image = oeilPos, oeilDir, oeilImage
    end)
    local TRI_LOIN2, TRI_PRES2, TRI_CONE = 3500 * 3500, 400 * 400, 0.25
    local function CorpsInvisible(ent, n)
        if ent == LocalPlayer() or not oeilPos or n - oeilImage > 1 then return false end
        if ent:IsDormant() then return true end
        local d = ent:GetPos() - oeilPos
        local l2 = d:LengthSqr()
        if l2 > TRI_LOIN2 then return true end
        return l2 > TRI_PRES2 and d:GetNormalized():Dot(oeilDir) < TRI_CONE
    end
    -- 18/11 : seul le ciel 3D est sauté. Le 2e argument (ciel 2D) vaut VRAI dans la vue principale en ville : le tester
    -- coupait le rendu 3D presque partout dehors (tête du proxy décollée, miroir et tête de la garde absents).
    hook.Add("PreDrawOpaqueRenderables", "Ark_Toshi_Rendu3D", function(_, _, ciel3d)
        if ciel3d then return end
        if next(actifs) == nil and next(retouches) == nil then return end
        local n = FrameNumber()
        if imageOs == n then return end
        imageOs = n
        if Ark_Toshi.Actif and not Ark_Toshi.Actif() then return end
        local t0, S = SysTime(), ARK_FPSSURV            -- 18/12 : surveillance passive des FPS
        for ent, p in pairs(actifs) do
            if IsValid(ent) and ent:IsPlayer() and p.map and not p.prechauffe and IsValid(p.corps) and IsValid(p.anim)
                and not p.fixe and not p.corps:GetNoDraw() and not CorpsInvisible(ent, n) then
                Ark_Toshi.OsCorps(p, ent:GetPos())
            end
        end
        if S and S.dblOs then S.dblOs = S.dblOs + SysTime() - t0 end
        local moi = LocalPlayer()
        for ply in pairs(retouches) do
            if not IsValid(ply) or not RetoucheActive(ply) then
                retouches[ply] = nil
            else
                local p = actifs[ply]
                local cache = p and p.map and not p.prechauffe                  -- masqué par un proxy : jamais dessiné
                -- à l'écran aux deux dernières images (hors champ : le moteur ne le calcule pas non plus)
                -- 08/12 (FPS de la guerre) : et même tri que les doubles (CorpsInvisible) : sauté à plus de 3 500 u, ou
                -- hors du champ à plus de 400 u (dessiné seulement pour son ombre, ou à l'image d'avant). Toujours
                -- calculés : le sien, les proches, et tous quand la vue de l'image n'est pas connue.
                if not cache and n - (ply.Ark_Toshi_ImageDessin or -10) <= 2 and ply:Alive() and not ply:IsDormant()
                    and not ply:GetNoDraw() and not (ply == moi and not ply:ShouldDrawLocalPlayer())
                    and not CorpsInvisible(ply, n) then
                    ply:InvalidateBoneCache()
                    OsLua(ply)
                    RefusionnerEnfants(ply)
                end
            end
        end
    end)
end

-- Postures au sabre (sh_ark_toshi_combat.lua) : anims en boucle jouées par ce client seulement, d'après l'état du
-- joueur (mode kenjutsu, lame en main, immobile au sol, sans garde). Proxy si l'anim n'est pas sur le modèle.
local LACET_VITESSE = 540       -- °/s : rotation du corps quand la direction de marche change (séquences tournées)
local function Posture(ent, def, fin)
    -- 23/11 : marche fluide (C.MARCHE_FLUIDE) : le fondu de la garde de repos est celui du panel, comme la marche
    local AT = Ark_Toshi
    if not fin and def.repos and AT and AT.FonduMarche then fin = AT.FonduMarche(def) end
    local d = DureeSeq(ent, def.seq)
    local st = {seq = def.seq, rate = 1, off = 0, boucle = true, t0 = CurTime(), duree = d, fin = fin or def.fondu or C.FONDU_ENTREE,
                fout = C.FONDU_SORTIE, posture = true}
    -- 14/11 : une posture « proxy » passe TOUJOURS par le proxy, même si sa séquence est aussi sur le modèle du joueur (les
    -- slots wOS changent d'une machine à l'autre, ex. un anim_extension_mod6.mdl posé en vrac) : même rendu partout
    st.force_proxy = def.proxy or nil
    -- 15/11 : séquence du jeu tournée par le code (marche / course de côté et en arrière, Taijutsu) : lacet en degrés
    st.lacet = def.lacet or 0
    st.suivre = def.suivre or nil
    -- 15/11 : tête vers la visée (RegardOs) : garde taijutsu expert à l'arrêt (def.regard) et toute la locomotion du Taijutsu
    st.regard = (def.regard or def.suivre) and true or nil
    -- locomotion (14/11) : la phase du pas continue d'une direction à l'autre
    if def.ref then
        local avant = ent.Ark_Toshi_Anim
        st.ref, st.phase = def.ref, (avant and avant.phase) or 0
    end
    -- 26/11 : posture affichée en miroir (à gauche, le miroir de la droite : Ark_Toshi.CoucheHaut.Sources)
    st.miroir = def.miroir
    -- clip joué une fois sur « unique » secondes (départ et réception du saut), tenu à la fin
    if def.unique then st.unique, st.phase = def.unique, def.phase0 or 0 end
    -- 18/11 : salto du double saut en marche arrière, joué à l'envers (Cycle)
    st.inverse = def.inverse
    -- 22/11 : déplacements en garde (Ark_Toshi.CoucheHaut) : haut du corps à part, cadence des jambes bornée par le panel.
    -- La garde garde sa phase d'une direction à l'autre, en partant de la garde de repos et en y revenant.
    -- 23/11 (marche fluide) : la garde garde sa phase sur TOUTES les transitions, pas seulement d'une posture à la suivante :
    -- après un geste, après la garde du vrai modèle (Kenjutsu Expert à l'arrêt : sa phase est reprise), la couche ne
    -- repart plus de zéro. Départ de la garde retenu par joueur (Ark_Toshi_GardeSeq, Ark_Toshi_GardeT0).
    local prec = ent.Ark_Toshi_Anim
    local KF = AT and AT.Combat
    local CH = AT and AT.CoucheHaut
    local fluide = KF and KF.MarcheFluide and KF.MarcheFluide()
    local gs, gt = ent.Ark_Toshi_GardeSeq, ent.Ark_Toshi_GardeT0
    if def.haut then
        st.haut, st.cadmax = def.haut, def.cadmax
        st.hautT0 = prec and (prec.hautT0 or (prec.posture and prec.seq == def.haut and prec.t0)) or nil
        if not st.hautT0 and fluide then
            st.hautT0 = (CH and CH.PhaseVrai and CH.PhaseVrai(ent, def.haut)) or (gs == def.haut and gt) or nil
        end
        st.hautT0 = st.hautT0 or st.t0
        if fluide then ent.Ark_Toshi_GardeSeq, ent.Ark_Toshi_GardeT0 = def.haut, st.hautT0 end
    elseif prec and prec.hautT0 and prec.haut == def.seq and st.boucle then
        st.t0 = prec.hautT0
    elseif fluide and def.repos and gs == def.seq and gt then
        st.t0 = gt
    end
    if fluide and def.repos then ent.Ark_Toshi_GardeSeq, ent.Ark_Toshi_GardeT0 = def.seq, st.t0 end
    ent.Ark_Toshi_Anim = st
    animes[ent] = true
    return st
end

local function LacherPosture(ent)
    local p = actifs[ent]
    ent.Ark_Toshi_Anim = nil
    animes[ent] = nil
    if p and p.map and not p.sortie then
        -- entrée en garde (C.PASSAGE_GARDE) : fondu à vitesse constante, plus long que le fondu du moteur qui s'y ajoute
        local P, K = C.PASSAGE_GARDE, Ark_Toshi.Combat
        local garde = P and K and K.Garde and K.Garde(ent) or false
        p.sortie = {t0 = CurTime(), d = garde and P.entree or C.FONDU_SORTIE, lineaire = garde or nil}
        p.cibleSortie = PoseProxy(ent, p)
    elseif p and not p.sortie then
        Liberer(ent)
    end
end

-- Diagnostic (ark_toshi_diag_mode 1, côté client ; le serveur a le sien) : une ligne par changement de mode, et par
-- changement de posture (présente, geste joué par-dessus, absente avec sa raison : K.SansPosture). Les foulées de la
-- locomotion (même état « posture ») ne font pas de ligne.
local cvDiagMode = CLIENT and CreateClientConVar("ark_toshi_diag_mode", "0", false, false, "Diagnostic des modes et de la posture du combat (1 : une ligne par changement, avec la raison)") or nil
local function DiagPosture(ent, K)
    local mode = K.Mode(ent)
    local st = ent.Ark_Toshi_Anim
    local etat, quoi
    if st and st.posture then etat, quoi = "présente", st.seq
    elseif st then etat, quoi = "geste par-dessus", st.seq
    else etat, quoi = "absente", K.SansPosture or "-" end
    local d = ent.Ark_Toshi_DiagMode
    if not d then d = {} ent.Ark_Toshi_DiagMode = d end
    -- 18/11 : le mode lu ici = interrupteur toshi_actif VU PAR CE CLIENT et mode reçu du serveur (Ark_Toshi_Mode) :
    -- les deux sont affichés, pour distinguer « interrupteur resté à 0 chez le client » de « mode jamais reçu »
    local brut = K.ModeBrut(ent)
    local eq = ARK_E and ARK_E("toshi_actif")
    local recu = (ARK_EQ and ARK_EQ.ValuesSynced) and "reçus" or "pas encore reçus"
    if d.mode ~= mode or d.brut ~= brut then
        -- 18/11 : aux poings, ce que ce client sait du taijutsu expert (art du personnage, variable réseau de la voie)
        local tai = ""
        if mode == "poings" or brut == "poings" then
            local nw = ARK_TAI_EXPERT and ARK_TAI_EXPERT.NWVAR or "Ark_TaiExpert"
            local art = ent.Ark_GetArt and ent:Ark_GetArt() or ""
            tai = string.format(" | perso #%s | art : %s | voie taijutsu expert : %s (%s)", tostring(ent:GetNWInt("CharacterId", 0)),
                art ~= "" and art or "inconnu", ent:GetNWBool(nw, false) and "oui" or "non", nw)
        end
        MsgN(string.format("[Ark_Toshi diag mode] %s | mode %s -> %s | reçu du serveur : %s | toshi_actif chez moi : %s (réglages %s)%s",
            ent:Nick(), d.mode or "?", mode, brut, tostring(eq), recu, tai))
        d.mode, d.brut = mode, brut
    end
    if d.etat ~= etat or (etat ~= "présente" and d.quoi ~= quoi) then
        -- 22/11 (garde du Kenjutsu classique) : OÙ elle se joue, pour un diagnostic qu'un joueur peut coller : vrai modèle
        -- (avec son nom), corps du proxy (modèle d'anims trouvé), ou AUCUN des deux (séquence introuvable : pose du moteur)
        local ou = " | modèle " .. tostring(ent:GetModel())
        local SI = Ark_Toshi and Ark_Toshi.SeqId
        if st and SI then
            if not st.force_proxy and SI(ent, st.seq) >= 0 then ou = ou .. " | joué par le vrai modèle"
            else
                local mdl = ModelePour(st.seq)
                ou = ou .. (mdl and (" | joué par le corps du proxy (" .. mdl .. ")")
                    or (" | AUCUN PROXY : " .. st.seq .. " absente des modèles d'anims (C.MODELES_ANIM) et du vrai modèle"))
            end
        end
        MsgN(string.format("[Ark_Toshi diag mode] %s | posture %s (%s) | mode %s | reçu du serveur : %s%s", ent:Nick(), etat, quoi, mode, brut, ou))
        d.etat, d.quoi = etat, quoi
    end
end

-- Diagnostic du dash (16/11, retours 3 ; même convar ark_toshi_diag_mode) : une ligne au début de chaque geste de dash
-- (mode, sol ou air, geste, durée prévue), puis sa fin : joué jusqu'au bout, ou coupé (à quel instant, par quoi). Une
-- posture du proxy posée sur un geste du serveur encore en cours (le défaut de la version d'avant) : « masqué ». Rien
-- n'est construit tant que la convar est à 0. Le serveur a ses lignes (sv_ark_toshi_combat.lua, ReprendreLaMain).
local gestesDashToshi     -- séquences de nos gestes de dash (tables DASH du combat)
local function GesteDash(ent, K)
    if not gestesDashToshi then
        gestesDashToshi = {}
        local function Ajouter(t) for _, d in pairs(t or {}) do if d.seq then gestesDashToshi[d.seq] = true end end end
        Ajouter(K.CFG.DASH.sol) Ajouter(K.CFG.DASH.air)
        for _, SM in pairs(K.CFG.STYLES_MAINS or {}) do
            if SM.dash then Ajouter(SM.dash.sol) Ajouter(SM.dash.air) end
        end
    end
    local st = ent.Ark_Toshi_Anim
    if st and not st.posture and gestesDashToshi[st.seq] then return st.seq, "notre geste", st end
    if Ark_Toshi.DashServeur and Ark_Toshi.DashServeur(ent) then return ARK_ANIM.GesteEnCours(ent), "geste du serveur" end
end
-- 18/11 : diagnostics rangés dans une table, pas en locales : ce fichier touchait la limite de 200 locales de Lua
local Diag = {}
function Diag.Dash(ent, K)
    local seq, source, st = GesteDash(ent, K)
    local d, t = ent.Ark_Toshi_DiagDash, CurTime()
    local stp = ent.Ark_Toshi_Anim
    if seq and (not d or d.seq ~= seq or d.st ~= st) then
        local duree = -1
        if st then
            duree = (st.duree or 0) / math.max(st.rate or 1, 0.01)
        else
            local id = ent:LookupSequence(seq)
            if id and id >= 0 then duree = ent:SequenceDuration(id) end
        end
        ent.Ark_Toshi_DiagDash = {seq = seq, t0 = t, duree = duree, st = st}
        MsgN(string.format("[Ark_Toshi diag dash] %s | mode %s | %s | %s %s | durée prévue %.2f s", ent:Nick(), K.Mode(ent),
            ent:OnGround() and "sol" or "air", source, seq, duree))
        return
    end
    if not d then return end
    if seq then
        -- geste du serveur en cours, posture du proxy affichée par-dessus : le geste est caché
        if not st and stp and stp.posture and not d.masque then
            d.masque = true
            MsgN(string.format("[Ark_Toshi diag dash] %s | %s masqué par la posture %s à +%.2f s", ent:Nick(), d.seq,
                stp.seq, t - d.t0))
        end
        return
    end
    local par
    if stp and not stp.posture then par = "notre geste " .. stp.seq
    elseif stp then par = "la posture " .. stp.seq
    else
        local g = ARK_ANIM and ARK_ANIM.GesteEnCours and ARK_ANIM.GesteEnCours(ent)
        par = g and ("le geste du serveur " .. g) or "la cascade du serveur"
    end
    local joue = t - d.t0
    MsgN(string.format("[Ark_Toshi diag dash] %s | fin de %s : joué %.2f s sur %.2f s (%s) | ensuite : %s", ent:Nick(), d.seq,
        joue, d.duree, (d.duree < 0 or joue >= d.duree - 0.35) and "jusqu'au bout" or "coupé", par))
    ent.Ark_Toshi_DiagDash = nil
end

-- Diagnostic du saut (18/11, Toshi : « elle tourne une fois, après elle est figée jusqu'à toucher le sol » ; même convar
-- ark_toshi_diag_mode) : en l'air, une ligne à chaque changement de ce qui est AFFICHÉ (notre proxy s'il couvre le joueur,
-- sinon le vrai modèle) : « en l'air | salto <séquence> <cycle> | puis <séquence affichée> », le salto étant celui du
-- double saut en cours (« - » sans double saut), son cycle le dernier vu à l'écran. Une image qui ne bouge plus depuis
-- 0,25 s en l'air ajoute une ligne « FIGÉE ». Rien n'est construit tant que la convar est à 0 (appel sous la convar).
function Diag.Air(ent)
    if not ent:Alive() or ent:OnGround() then ent.Ark_Toshi_DiagAir = nil return end
    local t = CurTime()
    local dj, n = nil, nil
    if ARK_ANIM_DoubleSaut then dj, n = ARK_ANIM_DoubleSaut(ent, t) end
    local p, st = actifs[ent], ent.Ark_Toshi_Anim
    local seq, c
    if p and p.map and st then seq, c = st.seq, (Cycle(st, t))
    else seq, c = ent:GetSequenceName(ent:GetSequence()) or "?", ent:GetCycle() or 0 end
    seq = string.lower(seq)
    local d = ent.Ark_Toshi_DiagAir
    local salto = dj and (ent.Ark_PredictDoubleJumpAnim or ent:GetNWString("Ark_DoubleJumpAnim", "")) or nil
    local estSalto = salto ~= nil and (seq == string.lower(salto) or seq == "arkaia_m_doublejump")
    if d and d.n == n and estSalto then d.saltoC = c end
    if d and d.seq == seq and d.n == n and d.dj == dj then
        if math.abs(c - d.c) > 1e-4 then
            d.c, d.tc = c, t
        elseif not d.fige and t - d.tc > 0.25 then
            d.fige = true
            MsgN(string.format("[Ark_Toshi diag mode] %s | en l'air | puis %s FIGÉE (cycle %.4f depuis %.2f s) | mode %s",
                ent:Nick(), seq, c, t - d.tc, Ark_Toshi.Combat.Mode(ent)))
        end
        return
    end
    local saltoC = estSalto and c or (d and d.n == n and d.saltoC) or nil
    ent.Ark_Toshi_DiagAir = {seq = seq, n = n, dj = dj, c = c, tc = t, saltoC = saltoC}
    MsgN(string.format("[Ark_Toshi diag mode] %s | en l'air | salto %s %s | puis %s (%s) | mode %s", ent:Nick(),
        salto or "-", saltoC and string.format("%.2f", saltoC) or "-", seq, (p and p.map and st) and "proxy" or "vrai modèle",
        Ark_Toshi.Combat.Mode(ent)))
end

hook.Add("Think", "Ark_Toshi_Postures", function()
    local voulue = Ark_Toshi.PostureVoulue
    if not voulue then return end
    local K, P = Ark_Toshi.Combat, C.PASSAGE_GARDE
    local diag = cvDiagMode and K and cvDiagMode:GetBool()
    local Cadence = Ark_Toshi.Cadence
    -- 17/12 (FPS) : les joueurs de la liste commune de l'image (Ark_Toshi.ListeCombat). Un diagnostic regarde tout le monde.
    local L, nb = nil, 0
    if diag then
        L = {p = player.GetAll(), t = {}, m = {}}
        nb = #L.p
        for i = 1, nb do L.t[i], L.m[i] = L.p[i]:GetTable() or L.p[i], K.ModeBrut and K.ModeBrut(L.p[i]) end
    else L, nb = Ark_Toshi.ListeCombat("Postures") end
    local image = FrameNumber()
    for i = 1, nb do      -- 06/12 (FPS) : champs lus dans la table du joueur
        -- 21/11 (FPS du convoi : ce hook passait sur les 70 joueurs à chaque image) : hors combat, sans anim ni double,
        -- PostureVoulue rend toujours « mode sans posture » : rien à poser, rien à lâcher, pas de pas à avancer. Sauté.
        -- Le relevé de vitesse par la position repart de zéro (il ne sert que quand le moteur ne la donne plus).
        local ent, t = L.p[i], L.t[i]
        if not diag and not t.Ark_Toshi_Anim and not t.Ark_Toshi_Proxy and K and K.ModeBrut and L.m[i] == "main" then
            if t.Ark_Toshi_PosPrec ~= nil then t.Ark_Toshi_PosPrec = nil end      -- déjà vide : pas d'écriture
            continue
        end
        -- joueur dormant (hors de la zone envoyée au client) : jamais dessiné, sa posture reprend à son retour
        if CLIENT and not diag and ent:IsDormant() then
            ent.Ark_Toshi_PosPrec = nil
            continue
        end
        -- 08/12 (FPS) : joueur éloigné (Cadence) : le pas de la locomotion et le relevé de vitesse (ce qui se voit) restent
        -- à chaque image dans le champ ; le choix de la posture passe une image sur 2 à 4. Proche, ou diagnostic : à chaque
        -- image, comme avant.
        local dtv = diag and FrameTime() or Cadence(ent, t, "Ark_Toshi_CadPas", true)
        local dtc = diag and FrameTime() or Cadence(ent, t, "Ark_Toshi_CadPost", false)
        if not (dtv or dtc) then continue end
        if dtc and K and K.Garde and K.Garde(ent) then ent.Ark_Toshi_GardeVue = CurTime() end
        if dtv then
            local px = ent.Ark_Toshi_Proxy
            if px and Ark_Toshi.CacherGreffes then Ark_Toshi.CacherGreffes(ent, px) end     -- retours 3 : invisibilité
            -- vitesse estimée par la position (repli de Ark_Toshi.Vitesse quand le moteur ne la donne plus : vrai modèle caché)
            local pos, tp = ent:GetPos(), CurTime()
            local pp = ent.Ark_Toshi_PosPrec
            if pp and tp > pp.t then
                local vp = ent.Ark_Toshi_VelPos
                if not vp then vp = Vector() ent.Ark_Toshi_VelPos = vp end
                vp:Set(pos)
                vp:Sub(pp.pos)
                vp:Mul(1 / (tp - pp.t))
                ent.Ark_Toshi_VelPosT = tp
            end
            if pp then
                pp.pos:Set(pos)
                pp.t = tp
            else
                ent.Ark_Toshi_PosPrec = {pos = pos, t = tp}
            end
            -- locomotion (14/11) : le pas avance de dt x vitesse / vitesse de référence / durée du pas ; cadence plafonnée
            -- (16/11 : Ark_Toshi.CadenceMax, toshi_cadence_max au panel, 1,4 ; avant x3, les jambes moulinaient)
            local stp = ent.Ark_Toshi_Anim
            if stp and stp.unique and stp.phase then
                stp.phase = math.min(stp.phase + dtv / math.max(stp.unique, 0.01), 0.9999)
            elseif stp and stp.phase and stp.ref then
                local v = Ark_Toshi.Vitesse(ent):Length2D()
                -- 22/11 : déplacements en garde : cadence maximale du panel (stp.cadmax)
                stp.phase = (stp.phase + dtv * math.Clamp(v / stp.ref, 0, stp.cadmax or Ark_Toshi.CadenceMax and Ark_Toshi.CadenceMax() or 3) / math.max(stp.duree, 0.01)) % 1
            end
        end
        local st = ent.Ark_Toshi_Anim
        if dtc and (not st or st.posture) then
            -- 23/11 : stable = allure de la marche fluide (K.AllureStable), tenue une fois par image ici
            local def = voulue(ent, nil, true)
            t.Ark_Toshi_VoulN, t.Ark_Toshi_VoulOui = image, def and true or false     -- relue par Épaules à cette image
            if def and def.proxy then
                -- 26/11 : le même pas en miroir (à gauche) ou à l'endroit (à droite) : deux postures, un fondu entre elles
                if not st or st.seq ~= def.seq or (st.miroir and 1 or 0) ~= (def.miroir and 1 or 0) or (st.inverse and 1 or 0) ~= (def.inverse and 1 or 0) or (st.lacet or 0) ~= (def.lacet or 0) or st.haut ~= def.haut then
                    -- sortie de garde (C.PASSAGE_GARDE) : fondu à vitesse constante vers la posture
                    if P and not st and ent.Ark_Toshi_GardeVue and CurTime() - ent.Ark_Toshi_GardeVue < 0.25 then
                        Posture(ent, def, P.sortie).lineaire = true
                    else
                        Posture(ent, def)
                    end
                end
            elseif st then
                LacherPosture(ent)
            end
        end
        if cvDiagMode and K and cvDiagMode:GetBool() then
            DiagPosture(ent, K)
            Diag.Dash(ent, K)
            Diag.Air(ent)
        end
    end
    -- 17/12 (FPS) : Épaules, sur les réponses de cette image (Ark_Toshi.PasseEpaules)
    if Ark_Toshi.Fond then
        Ark_Toshi.EpaulesAvecPostures = image
        if Ark_Toshi.EpaulesSeules ~= image then Ark_Toshi.PasseEpaules() end
    end
end)

-- 18/12 : nombre de seconds corps tenus par ce client (surveillance passive des FPS)
function Ark_Toshi.NbDoubles()
    local k = 0
    for _ in pairs(actifs) do k = k + 1 end
    return k
end

local function Visible(ent, p)
    local v = p.map and not ent:GetNoDraw() and not (ent == LocalPlayer() and not ent:ShouldDrawLocalPlayer())
    if p.fixe then
        p.visible = v or nil
        p.corps:SetNoDraw(true)
        return
    end
    p.corps:SetNoDraw(not v)
end

hook.Add("Think", "Ark_Toshi_Proxy", function()
    DiagLames()                 -- aussi interrupteur coupé : l'affichage d'origine du Kenjutsu Expert se vérifie
    -- interrupteur de secours : plus d'anim en cours, plus aucun proxy
    if Ark_Toshi.Actif and not Ark_Toshi.Actif() then
        if next(actifs) or next(animes) then
            for ent in pairs(animes) do if IsValid(ent) then ent.Ark_Toshi_Anim = nil end animes[ent] = nil end
            for ent in pairs(actifs) do Liberer(ent) end
        end
        return
    end
    local maintenant = CurTime()
    DiagOs()
    -- retour à la garde : on suit la pose réelle du joueur jusqu'à la fin du fondu
    for ent, p in pairs(actifs) do
        -- anim NATIVE lancée pendant une anim en proxy : l'ancienne sort sur le fondu d'ENTRÉE de la nouvelle (sinon le corps
        -- proxy resterait affiché FIGÉ jusqu'à la fin de l'anim native, ou garderait le fondu de sortie, trop long, de
        -- l'ancienne). Sortie raccourcie sans saut de pondération.
        local stn = IsValid(ent) and ent.Ark_Toshi_Anim
        if stn and stn.t0 ~= p.t0 and not stn.force_proxy and ent.LookupSequence and SeqId(ent, stn.seq) >= 0 and p.map then
            local d = math.max(stn.fin or C.FONDU_ENTREE, 0.05)
            if not p.sortie then
                p.sortie = {t0 = maintenant, d = d}
                p.cibleSortie = PoseProxy(ent, p)
            elseif p.sortie.t0 + p.sortie.d > maintenant + d then
                local x0 = math.Clamp((maintenant - p.sortie.t0) / p.sortie.d, 0, 0.99)
                local d2 = d / (1 - x0)
                p.sortie = {t0 = maintenant - x0 * d2, d = d2, lineaire = p.sortie.lineaire}
            end
        end
        if not IsValid(ent) or (ent.Ark_Toshi_Anim == nil and not p.sortie) then
            Liberer(ent)
        elseif p.sortie then
            local finFondu = maintenant - p.sortie.t0 >= p.sortie.d
            if finFondu and ent:IsPlayer() and ent:Alive() and not p.prechauffe then p.prechauffe = FrameNumber() end
            if (ent:IsPlayer() and not ent:Alive())
                or (finFondu and (not ent:IsPlayer() or FrameNumber() >= p.prechauffe + 2)) then
                -- fin du fondu = fin de l'anim : elle ne doit pas relancer un proxy
                local st = ent.Ark_Toshi_Anim
                if st and st.t0 == p.t0 then
                    ent.Ark_Toshi_Anim = nil
                    animes[ent] = nil
                end
                Liberer(ent)
            else
                -- pendant la préchauffe, la pose cible reste la dernière lue (le vrai modèle est en train d'être dessiné)
                if not p.prechauffe then p.cibleSortie = PoseProxy(ent, p) end
                PoserCorps(p, p.fixe and ORIGINE_FIXE or ent:GetPos())
                p.anim:InvalidateBoneCache()
                p.corps:InvalidateBoneCache()
                Visible(ent, p)
                if p.map then Greffer(ent, p, maintenant) end
            end
        end
    end
    for ent in pairs(animes) do
        local st = IsValid(ent) and ent.Ark_Toshi_Anim
        if not st then animes[ent] = nil end
        if st and (ent:IsPlayer() or ent:IsNPC()) then
            -- 08/12 (FPS) : joueur hors du champ ou au-delà de 3 500 u (Cadence) : une image sur 4, temps sauté rattrapé ;
            -- dans le champ et proche : à chaque image, comme avant
            local dt = FrameTime()
            if ent:IsPlayer() then
                dt = Ark_Toshi.Cadence(ent, ent:GetTable(), "Ark_Toshi_CadPx", true)
                if not dt then continue end
            end
            local id = SeqId(ent, st.seq)
            if st.force_proxy or id < 0 then
                local p = Proxy(ent, st)
                if p then
                    local c, fini = Cycle(st, maintenant)
                    -- sortie : fondu vers la garde pendant les fout
                    -- dernières secondes, l'anim continue de jouer dessous
                    if not st.boucle and not p.sortie and p.map and p.derniers then
                        local reste = fini and 0 or Reste(st, c)
                        if reste <= (st.fout or C.FONDU_SORTIE) then
                            -- posture au sabre voulue : elle prend la suite du coup (fondu depuis la dernière pose),
                            -- sans repasser par la pose du vrai modèle
                            local def = Ark_Toshi.PostureVoulue and Ark_Toshi.PostureVoulue(ent, true, true)
                            if def and def.proxy then
                                st = Posture(ent, def, math.max(reste, 0.05))
                                c, fini = 0, false
                                p = Proxy(ent, st) or p
                            else
                                p.sortie = {t0 = maintenant, d = math.max(reste, 0.05)}
                                p.cibleSortie = PoseProxy(ent, p)
                            end
                        end
                    end
                    if (ent:IsPlayer() and not ent:Alive()) or (ent:IsNPC() and ent:Health() <= 0) then
                        ent.Ark_Toshi_Anim = nil
                        Liberer(ent)
                    elseif fini then
                        ent.Ark_Toshi_Anim = nil
                        animes[ent] = nil
                        if not p.sortie then Liberer(ent) end
                    else
                        -- 18/11 : pendant un geste, le lacet du corps (rotation bornée, le même que les hitbox du serveur :
                        -- Ark_Toshi.LacetCorps) ; posture : la visée, comme avant
                        local lacet = (not st.posture and Ark_Toshi.LacetCorps) and Ark_Toshi.LacetCorps(ent, maintenant)
                            or (ent:IsPlayer() and ent:EyeAngles().y or ent:GetAngles().y)
                        -- 15/11 : lacet de la séquence (st.lacet) lissé à LACET_VITESSE °/s pendant la locomotion, posé net sinon
                        local lv = st.lacet or 0
                        -- 15/11 : locomotion qui suit la direction réelle du déplacement (lacet = vitesse - regard)
                        if st.suivre then
                            local v = Ark_Toshi.Vitesse(ent)
                            -- 15/11 : gardé à part (st.lacetSuivi) : le ranger dans st.lacet relançait la posture à chaque image
                            -- (fondu permanent depuis une pose en retard -> rubans étirés derrière le perso)
                            if v and v:Length2DSqr() > 900 then st.lacetSuivi = math.AngleDifference(v:Angle().y, lacet) end
                            lv = st.lacetSuivi or lv
                        end
                        local lc = ent.Ark_Toshi_LacetCourant or lv
                        if st.posture then
                            local pas = LACET_VITESSE * dt
                            lc = lc + math.Clamp(math.AngleDifference(lv, lc), -pas, pas)
                        else
                            lc = lv
                        end
                        ent.Ark_Toshi_LacetCourant = lc
                        ent.Ark_Toshi_RegardW = math.Approach(ent.Ark_Toshi_RegardW or 0, st.regard and 1 or 0, dt / 0.15)
                        local regardY = lacet
                        lacet = lacet + lc
                        -- 15/11 (l'user : « faut que la tête suive dans la garde ») : garde à l'arrêt : le buste reste en place,
                        -- la tête suit la visée jusqu'à ±REGARD_MAX ; au-delà, le buste est entraîné
                        if st.regard and not st.suivre then
                            local cy = ent.Ark_Toshi_CorpsLacet or lacet
                            local dv = math.AngleDifference(regardY, cy)
                            if dv > REGARD_MAX then cy = cy + dv - REGARD_MAX elseif dv < -REGARD_MAX then cy = cy + dv + REGARD_MAX end
                            lacet = cy
                        end
                        -- 22/11 : déplacement en garde : corps face à la visée, rejoint à vitesse bornée en partant de la
                        -- garde de repos (son buste peut traîner jusqu'à REGARD_MAX derrière la visée) : pas de corps qui saute
                        if st.haut and not st.regard and ent.Ark_Toshi_CorpsLacet and maintenant - (ent.Ark_Toshi_CorpsLacetT or 0) < 0.25 then
                            local pas = 2 * LACET_VITESSE * dt
                            lacet = ent.Ark_Toshi_CorpsLacet + math.Clamp(math.AngleDifference(lacet, ent.Ark_Toshi_CorpsLacet), -pas, pas)
                        end
                        ent.Ark_Toshi_CorpsLacet, ent.Ark_Toshi_CorpsLacetT = lacet, maintenant
                        local ang = p.angPose
                        if not ang then ang = Angle() p.angPose = ang end
                        ang:SetUnpacked(0, lacet, 0)
                        local pos = p.fixe and ORIGINE_FIXE or ent:GetPos()
                        PoserCorps(p, pos)
                        p.anim:SetAngles(ang)
                        p.corps:SetAngles(ang)
                        Ark_Toshi.CoucheHaut.SansFonduMoteur(p.anim)            -- 23/11 : un seul fondu (le nôtre)
                        if p.anim:GetSequence() ~= p.id then p.anim:ResetSequence(p.id) end
                        p.anim:SetPlaybackRate(0)
                        p.anim:SetCycle(c)
                        p.anim:InvalidateBoneCache()
                        -- 22/11 : couche du haut du corps (déplacements en garde), allumée ou éteinte selon la posture
                        Ark_Toshi.CoucheHaut.Poser(p, st, pos, ang, maintenant, dt)
                        p.corps:InvalidateBoneCache()
                        if not p.map and Carte(p) then
                            -- premier affichage : fondu depuis la pose réelle du joueur
                            local src, attache = SourceFondu(PoseProxy(ent, p), p.corps)
                            p.fondu = {t0 = maintenant, d = st.fin or C.FONDU_ENTREE, src = src, attache = attache, lineaire = st.lineaire, reel = true}
                        end
                        -- en vue subjective, pas de corps devant la caméra
                        Visible(ent, p)
                        if p.map then Greffer(ent, p, maintenant) end
                    end
                end
            end
        end
    end
end)

