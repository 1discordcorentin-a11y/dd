-- oink.industries
-- lua source: addons/ark_anims/lua/autorun/sh_styles_anim.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- ── STYLES D'ANIMATION AU CHOIX (partagé) ────────────────────────────────────
--
--  Chaque joueur choisit, pour son PERSONNAGE, la posture d'attente, la marche
--  (touche marcher), la course (déplacement normal), le sprint et l'accroupi qu'il veut voir sur lui (page « Styles »
--  du menu des animations, cl_styles_menu.lua). Le choix voyage dans UNE
--  variable réseau texte (« a3c12k2 » : une lettre par emploi, l'identifiant du
--  style), sauvegardée par personnage (sv_styles_anim.lua). Tous les clients la
--  lisent : chacun voit le style des autres.
--
--  OÙ LE STYLE PASSE. Uniquement dans le déplacement « au repos » : hors mode
--  combat, hors kenjutsu, au sol, sur ses pieds (pas de véhicule, de noclip,
--  d'échelle, d'eau profonde). Tout ce qui décide avant lui garde la main sans
--  rien changer : attaques, techniques, gestes et emotes (couches de geste par-
--  dessus), états (KO, lit, armure), montures et vols, course chakra, saut, et
--  les postures de combat de classe. Concrètement :
--
--   - l'attente : la cascade de sh_movement_anims.lua demande
--     ARK_STYLES_Attente(ply) à l'endroit exact où elle posait sa pose d'attente ;
--   - marche, course, sprint, accroupi : enveloppe de GAMEMODE:CalcMainActivity,
--     qui ne voit QUE les cas que la cascade a laissés au moteur (elle n'est pas
--     appelée quand un crochet a répondu). On garde l'activité du moteur et on
--     remplace seulement la séquence : le fondu de la couche de base
--     (cl_fondu.lua) enchaîne les changements tout seul ;
--   - la cadence : une séquence de style a sa vitesse au sol mesurée au banc
--     (`vsol`, u/s à cadence 1). Cadence = vitesse réelle / vsol : les pieds ne
--     glissent pas, à 200 comme à 400 u/s. Posée par l'enveloppe de
--     GAMEMODE:UpdateAnimation et par les trois crochets de cadence de
--     sh_movement_anims.lua qui passent avant le jeu (sprint, marche arrière).
--
--  TAILLE. La cadence suit aussi la taille du perso (13/12/2026), styles comme jeu de base (CadenceTaille, client).
--
--  COÛT. Joueur sans style (le cas courant) : une lecture de champ Lua par image,
--  plus, côté client et en déplacement seulement, la lecture de sa taille. Aucune lecture réseau par image : le texte réseau est décodé
--  quand il change (serveur : à la pose ; client : relevé toutes les 0,5 s,
--  une boucle sur les joueurs, aucun Think par joueur). Rien d'alloué par image
--  sauf pour un style à 4 directions (un angle de vue lu par image).
--
--  Coupe-circuit de session : `ark_styles_anim 0` (répliquée, non archivée) =
--  plus aucun style appliqué, tout le monde retrouve les animations du jeu.

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ark_anims/sh_styles_catalogue.lua")
end

ARK_STYLES = ARK_STYLES or {}
local S = ARK_STYLES

local CAT = include("ark_anims/sh_styles_catalogue.lua")
S.EMPLOIS = CAT.EMPLOIS
S.STYLES = CAT.STYLES
S.DEFAUT = CAT.DEFAUT
S.VSOL = CAT.VSOL or {}
S.NW = "Ark_StylesAnim"
S.MAX_TEXTE = 64

local cvActif = CreateConVar("ark_styles_anim", "1", FCVAR_REPLICATED,
    "1 = styles d'animation des joueurs appliques (0 = coupe-circuit de session : animations du jeu pour tous)", 0, 1)
local actif = cvActif:GetBool()
-- serveur seulement : cote client ce rappel ne se declenche pas quand le serveur change la convar repliquee
-- (banc 05/12/2026) ; le client la relit dans son releve de 0,5 s (plus bas)
cvars.AddChangeCallback("ark_styles_anim", function(_, _, v) actif = tonumber(v) == 1 end, "ARK_Styles")

-- ── index ─────────────────────────────────────────────────────────────────
S.ParCode, S.ParCle, S.Index = {}, {}, {}
for i, e in ipairs(S.EMPLOIS) do
    e.rang = i
    S.ParCode[e.code] = e
    S.ParCle[e.cle] = e
    S.Index[e.cle] = {}
end
for cle, liste in pairs(S.STYLES) do
    local idx = S.Index[cle]
    if idx then
        for _, st in ipairs(liste) do
            idx[st.id] = st
        end
    end
end

--- Style d'un emploi par son identifiant (nil si inconnu)
function S.Style(cle, id)
    local idx = S.Index[cle]
    return idx and idx[tonumber(id) or -1] or nil
end

--- Sens tenus par un style de déplacement (lettres f d c e b, voir le catalogue)
function S.Sens(st)
    return st.sens or (st.avant_seul and "f") or "fcb"
end
--- vers l'avant seulement (avant et diagonale avant) : ni côté ni arrière
function S.AvantSeul(st) return not string.find(S.Sens(st), "[ceb]") end

--- Vitesse au sol d'une séquence pour un sens (u/s à cadence 1, taille 1), nil si inconnue
function S.Vsol(nom, classe)
    local v = S.VSOL[nom]
    if istable(v) then return v[classe or "f"] or v.f end
    return v
end

--- sens permis d'un style, calculés une fois : st._sens[classe] = true
local function SensPermis(st)
    local ss = st._sens
    if not ss then
        ss = {}
        for c in string.gmatch(S.Sens(st), "%a") do ss[c] = true end
        st._sens = ss
    end
    return ss
end

--- Texte réseau -> { [cle] = id } (seuls les emplois et identifiants connus ; un style retiré du catalogue est oublié)
function S.Decoder(txt)
    local t = {}
    if not isstring(txt) or txt == "" or #txt > S.MAX_TEXTE then return t end
    for code, id in string.gmatch(txt, "(%a)(%d+)") do
        local e = S.ParCode[code]
        id = tonumber(id)
        if e and id and S.Index[e.cle][id] and t[e.cle] == nil then t[e.cle] = id end
    end
    return t
end

--- { [cle] = id } -> texte réseau, dans l'ordre des emplois (même choix = même texte)
function S.Encoder(t)
    local morceaux = {}
    for _, e in ipairs(S.EMPLOIS) do
        local id = t[e.cle]
        if id and S.Index[e.cle][id] then morceaux[#morceaux + 1] = e.code .. id end
    end
    return table.concat(morceaux)
end

function S.Valider(txt) return S.Encoder(S.Decoder(txt)) end

--- Pose le cache d'un joueur à partir du texte : ply._arkStyles = { [cle] = style } ou nil (aucun style)
function S.Poser(ply, txt)
    if not IsValid(ply) then return end
    txt = isstring(txt) and txt or ""
    ply._arkStylesTxt = txt
    local t = S.Decoder(txt)
    local c
    for cle, id in pairs(t) do
        c = c or {}
        c[cle] = S.Index[cle][id]
    end
    ply._arkStyles = c
    ply._arkStyleSeq = nil
    ply._arkStyleDir = nil
end

-- client : relevé des textes réseau (une boucle sur les joueurs toutes les 0,5 s, aucune lecture par image)
-- et du coupe-circuit `ark_styles_anim` (le rappel de changement est muet côté client)
if CLIENT then
    timer.Create("ARK_Styles_Releve", 0.5, 0, function()
        actif = cvActif:GetBool()
        local tous = player.GetAll()
        for i = 1, #tous do
            local p = tous[i]
            local txt = p:GetNWString(S.NW, "")
            if txt ~= (p._arkStylesTxt or "") then S.Poser(p, txt) end
        end
    end)
end

-- ── séquences ─────────────────────────────────────────────────────────────
local function SeqID(ply, nom)
    if not nom then return -1 end
    if ARK_ANIM_SeqID then return ARK_ANIM_SeqID(ply, nom) end
    return ply:LookupSequence(nom) or -1
end
S.SeqID = SeqID

--- Le style existe-t-il sur ce modèle ? (toutes ses séquences)
function S.PresentSur(ent, st)
    if not IsValid(ent) or not st then return false end
    local function a(nom) return not nom or (ent:LookupSequence(nom) or -1) >= 0 end
    if not a(st.seq) or not a(st.attente) then return false end
    if st.dirs then
        for _, nom in pairs(st.dirs) do if not a(nom) then return false end end
    end
    return true
end

-- direction locale du déplacement en 8 secteurs de 45° (hystérésis de 8°), rangés en classes : f avant,
-- d diagonale avant, c côté (gauche ou droite), e diagonale arrière, b arrière.
-- 13/12/2026 : avant, 4 secteurs de 90° ; une diagonale (avancer + pas de côté, le cas le plus courant au clavier)
-- tombait dans « avant » : les styles jouaient leur clip d'avant en biais, pied d'appui qui glisse de 70 à 100 u/s
-- (mesuré au banc). Les angles tenus au clavier (0, 45, 90, 135, 180) sont au milieu des secteurs.
local HYST = 8
local BORNES = { f = { 0, 22.5 }, d = { 22.5, 67.5 }, c = { 67.5, 112.5 }, e = { 112.5, 157.5 }, b = { 157.5, 180 } }
local function Secteur(ply, vel)
    local ey = ply:EyeAngles().y
    local d = math.NormalizeAngle(math.deg(math.atan2(vel.y, vel.x)) - ey)   -- 0 avant, +90 gauche, -90 droite
    local ad = math.abs(d)
    local cur = ply._arkStyleDir
    if cur then
        local b = BORNES[cur]
        if ad >= b[1] - HYST and ad <= b[2] + HYST then return cur, d end
    end
    cur = (ad <= 22.5 and "f") or (ad <= 67.5 and "d") or (ad <= 112.5 and "c") or (ad <= 157.5 and "e") or "b"
    ply._arkStyleDir = cur
    return cur, d
end

--- Séquence d'un style de déplacement pour ce mouvement et sa classe de sens (nil = laisser le jeu)
local function SeqDeplacement(ply, vel, st)
    local classe, d = Secteur(ply, vel)
    if st.seq then
        if not SensPermis(st)[classe] then return nil end
        return st.seq, classe
    end
    if st.dirs then
        -- une séquence par sens : jamais en diagonale (le clip d'avant ou de côté y glisse)
        if classe == "c" then return st.dirs[d > 0 and "l" or "r"], classe end
        if classe == "f" or classe == "b" then return st.dirs[classe], classe end
    end
end

-- horloge de l'image (client) ou du tick (serveur) : la cadence ne vaut que pour une séquence de style choisie dans
-- la MÊME mise à jour d'animation (une cascade qui a répondu avant nous laisse sinon un identifiant périmé)
local Horloge = CLIENT and FrameNumber or engine.TickCount

--- retient la séquence de style choisie cette image (pour la cadence)
local function Retenir(ply, st, seq, nom, classe)
    ply._arkStyleCour = st
    ply._arkStyleSeq = seq
    ply._arkStyleV = S.Vsol(nom, classe)
    ply._arkStyleH = Horloge()
end

-- ── l'attente (appelée par la cascade de sh_movement_anims.lua) ───────────
--- Nom de la séquence d'attente choisie par ce joueur, ou nil (une lecture de champ si aucun style)
function ARK_STYLES_Attente(ply)
    local st = ply._arkStyles
    if not st or not actif then return nil end
    st = st.attente
    if not st then return nil end
    local seq = SeqID(ply, st.seq)
    if seq < 0 then return nil end
    Retenir(ply, st, seq, st.seq)
    return st.seq
end

-- ── déplacements : enveloppe de GAMEMODE:CalcMainActivity ─────────────────
-- le moteur dit WALK sous 150 u/s (touche marcher, 100 u/s), RUN au-dessus (déplacement normal, 200 à 300 u/s) ;
-- le sprint = la touche de sprint, ou une vitesse nettement au-dessus de la vitesse de déplacement normale
local ACT_EMPLOI = {
    [ACT_MP_STAND_IDLE] = "attente",
    [ACT_MP_WALK] = "marche",
    [ACT_MP_RUN] = "course",
    [ACT_MP_CROUCH_IDLE] = "accroupi",
    [ACT_MP_CROUCHWALK] = "accroupi",
}

--- (act, seqid) du style pour ce que le jeu a décidé, ou nil
function S.Locomotion(ply, vel, act)
    local styles = ply._arkStyles
    if not styles or not actif then return nil end
    local emploi = ACT_EMPLOI[act]
    if not emploi then return nil end
    if ply:GetMoveType() ~= MOVETYPE_WALK or ply:InVehicle() or not ply:OnGround() or ply:WaterLevel() >= 2 then return nil end
    if ply:GetNWBool("InCombatMode", false) or ply:GetNWBool("InKenjutsu", false) then return nil end

    local st, nom, classe
    if emploi == "attente" then
        st = styles.attente
        nom = st and st.seq
    elseif emploi == "accroupi" then
        st = styles.accroupi
        if st then
            if act == ACT_MP_CROUCHWALK then nom, classe = SeqDeplacement(ply, vel, st) else nom = st.attente end
        end
    elseif emploi == "course" then
        -- sprint : son propre style, sinon celui de la course
        if ply:GetNWBool("IsSprinting", false) or vel:Length2D() > ply:GetWalkSpeed() * 1.2 then
            st = styles.sprint or styles.course
        else
            st = styles.course
        end
        if st then nom, classe = SeqDeplacement(ply, vel, st) end
    else
        st = styles.marche
        if st then nom, classe = SeqDeplacement(ply, vel, st) end
    end
    if not nom then return nil end
    local seq = SeqID(ply, nom)
    if seq < 0 then return nil end
    Retenir(ply, st, seq, nom, classe)
    return act, seq
end

local function EnvelopperCMA()
    local GM = GAMEMODE or GM
    if not GM or not GM.CalcMainActivity or GM._arkStylesCMA then return end
    local origine = GM.CalcMainActivity
    GM._arkStylesCMA = true
    GM.CalcMainActivity = function(self, ply, vel)
        local act, seq = origine(self, ply, vel)
        if ply._arkStyles then
            local a2, s2 = S.Locomotion(ply, vel, act)
            if s2 then return a2, s2 end
        end
        return act, seq
    end
end

-- ── cadence ───────────────────────────────────────────────────────────────
S.CADENCE_MIN, S.CADENCE_MAX = 0.4, 2.4

--- Pose la cadence d'une séquence de style en mouvement. true si la séquence affichée est un style (cadence posée).
function ARK_STYLES_Cadence(ply, vel)
    local seq = ply._arkStyleSeq
    if not seq or not actif or ply._arkStyleH ~= Horloge() or ply:GetSequence() ~= seq then return false end
    local st = ply._arkStyleCour
    if not st then return false end
    -- séquence sans drapeau de boucle mais qui se raccorde : relancée à sa fin (sinon figée sur sa dernière image)
    -- 12/12/2026 : cote client, seule la partie du clip qui boucle vraiment est jouee (cl_styles_boucle.lua : sans
    -- l'entree ni la sortie de la course ou de la pose, mesurees une fois par sequence)
    if CLIENT and S.TenirBoucle then S.TenirBoucle(ply, seq, st.boucle)
    elseif st.boucle and ply:GetCycle() >= 0.99 then ply:SetCycle(0) end
    local v = vel:Length2D()
    local voulu = 1
    local vsol = ply._arkStyleV
    if v > 10 then
        -- 13/12/2026 : la foulée suit la taille du perso (0,7 à 1,15) ; sans elle, à 0,8 le pied posé glissait de
        -- 20 % de la vitesse (mesuré au banc, styles comme jeu de base)
        local ech = ply:GetModelScale() or 1
        if ech < 0.05 then ech = 1 end
        if vsol then
            voulu = math.Clamp(v / (vsol * ech), S.CADENCE_MIN, S.CADENCE_MAX)
        else
            -- vitesse au sol inconnue : cadence 1 à la vitesse de déplacement normale
            voulu = math.Clamp(v / (math.max(ply:GetWalkSpeed(), 1) * ech), S.CADENCE_MIN, S.CADENCE_MAX)
        end
    end
    -- lissage (la vitesse instantanée tremble) ; saut direct quand la séquence change
    local cur = ply._arkStCad
    if cur == nil or ply._arkStCadSeq ~= seq then
        cur = voulu
        ply._arkStCadSeq = seq
    else
        cur = cur + (voulu - cur) * math.min(FrameTime() * 12, 1)
    end
    ply._arkStCad = cur
    ply:SetPlaybackRate(cur)
    return true
end

--- Taille du perso pour la cadence de déplacement, ou nil quand le coupe-circuit est posé (rendu d'avant)
--- (sh_movement_anims.lua : sprint, sprint arrière, marche arrière, course chakra)
function ARK_STYLES_Echelle(ply)
    if not actif then return nil end
    local ech = ply:GetModelScale()
    if not ech or ech < 0.05 then return 1 end
    return ech
end

-- CADENCE DU JEU DE BASE SELON LA TAILLE (client, joueurs sans style ou hors de leurs sens) : le jeu de base cale la
-- cadence sur la vitesse au sol de la séquence À TAILLE 1 (walk_all, run_all_01, cwalk_all...). Un perso à 0,8 fait
-- des pas 20 % plus courts : ses pieds posés glissaient de 20 % de sa vitesse (mesuré au banc le 13/12 : 29 u/s en
-- marche, 68 en course). Seulement quand la séquence a une vitesse au sol (sinon cl_fondu.lua s'en charge), au sol,
-- sans attaque wOS en cours. Rien à faire à taille 1 ; coupe-circuit `ark_styles_anim 0` = rendu d'avant.
local function CadenceTaille(ply, velocity, maxseq)
    if not actif or not maxseq or maxseq <= 0 then return end
    local ech = ply:GetModelScale()
    if not ech or ech < 0.05 or (ech > 0.98 and ech < 1.02) then return end
    if ply.tATTACK_DATA or not ply:OnGround() or ply:GetMoveType() ~= MOVETYPE_WALK or ply:WaterLevel() >= 2 then return end
    local len = velocity:Length()
    if len <= 0.2 then return end
    ply:SetPlaybackRate(math.min(len / (maxseq * ech), S.CADENCE_MAX))
end

local function EnvelopperUA()
    local GM = GAMEMODE or GM
    if not GM or not GM.UpdateAnimation or GM._arkStylesUA then return end
    local origine = GM.UpdateAnimation
    GM._arkStylesUA = true
    GM.UpdateAnimation = function(self, ply, velocity, maxseqgroundspeed)
        local r = origine(self, ply, velocity, maxseqgroundspeed)
        if ply._arkStyleSeq and ARK_STYLES_Cadence(ply, velocity) then return r end
        if CLIENT then CadenceTaille(ply, velocity, maxseqgroundspeed) end
        return r
    end
end

-- après wOS (Initialize) et le fondu de cadence (InitPostEntity) : nos enveloppes passent en dernier
local function Envelopper()
    timer.Simple(1, function() EnvelopperCMA() EnvelopperUA() end)
end
hook.Add("InitPostEntity", "ARK_Styles_Enveloppes", Envelopper)
if GAMEMODE then Envelopper() end

