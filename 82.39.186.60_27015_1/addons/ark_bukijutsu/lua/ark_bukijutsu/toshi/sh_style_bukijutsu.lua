-- oink.industries
-- lua source: addons/ark_bukijutsu/lua/ark_bukijutsu/toshi/sh_style_bukijutsu.lua
-- ark_bukijutsu/toshi/sh_style_bukijutsu.lua (02/12/2026) : STYLE « Bukijutsu » du nouveau combat (ark_toshi), V3 du M1.
-- Toshi sur la V2 : « mais ca n'a rien a voir avec le systeme qu'on a ». Le M1 Bukijutsu n'est plus un SWEP a part : c'est un
-- style d'ark_toshi, ecrit EXACTEMENT dans son format de donnees (sh_ark_toshi_donnees.lua) : Ark_Toshi.Coups["Bukijutsu_..."]
-- (timeline exec : anim / elan / son / hitbox / fin ; ctx a l'impact : degats / son / secousse / anim de la victime / elan de la
-- victime / regarde ; finisher : fx, etourdi), Ark_Toshi.Styles, durees des sequences, posture (garde), locomotion en garde,
-- reglages des mains nues (dash, brise-garde), vitesse et degats du style. Tout est AJOUTE aux tables d'ark_toshi, rien n'est
-- modifie. Garde F, parade, brise-garde, endurance, dash, elan, rotation du corps, reactions et effets = ceux du systeme.
-- Anims : celles du systeme pour les armes (chakrakatana, rengoku, style_s08 : les memes que le Katana) ; le finisher, sans
-- equivalent dans le systeme (estoc au baton), est l'anim Storm de TenTen 2tencmr02, declaree comme les anims Storm du
-- Taijutsu expert (modele d'anims joue par le proxy). Garde de repos : 2tennut0 (garde de TenTen), comme nut0 pour le Taijutsu.
-- Theme TenTen (cl_style_bukijutsu.lua) : a chaque coup une arme sort du rouleau porte aux hanches (pof), dans la main, avec une
-- trainee doree, puis y retourne.
-- Choix du style : en mode combat (B), comme le Taijutsu expert : voir M1_BRANCHEMENT_ARKAIA.md (Ark_Toshi.StyleDeArt).
if not istable(Ark_Toshi) or not istable(Ark_Toshi.Coups) or not istable(Ark_Toshi.Config) then return end
ARK_BUKIJUTSU = ARK_BUKIJUTSU or {}
local B = ARK_BUKIJUTSU
B.TOSHI = B.TOSHI or {}
local T = B.TOSHI
local C = Ark_Toshi.Coups
local CFG = Ark_Toshi.Config
T.STYLE = "Bukijutsu"
T.MODELE_ANIMS = "models/ark_bukijutsu/m1/anims_bukijutsu_m1.mdl"
T.SEQ_GARDE = "arkaia_storm_bukijutsu_m1_nut0"
T.SEQ_FINAL = "arkaia_storm_bukijutsu_m1_cmr02"
-- V6b : garde de combat (celle du Taijutsu expert, Lee 2rocnut0) compilee DANS le modele d'anims des coups : le proxy d'ark_toshi
-- garde le meme modele de la garde au coup et du coup a la garde (avec la garde du Taijutsu, dans un autre modele, il se
-- recreait a chaque passage : le vrai modele, bras ballants, restait affiche ~0,15 s au debut et a la fin du combo, bkm6b)
T.SEQ_GARDE_COMBAT = "arkaia_storm_bukijutsu_m1_garde"

-- reactions et sons du systeme (memes listes que les styles existants)
local BATTU = {"arkaia_m_beaten_left_head", "arkaia_m_beaten_right", "arkaia_m_beaten_left", "arkaia_m_beaten_upfront_head"}
local LAME_LANCER = {"lame_lancer_12", "lame_lancer_13", "lame_lancer_14", "lame_lancer_15"}
local LAME_TOUCHE = {"lame_touche_07", "lame_touche_08", "lame_touche_09", "lame_touche_10"}
local VENT = {"Dans_le_vent_1", "Dans_le_vent_2", "Dans_le_vent_3", "Dans_le_vent_4"}
local TOUCHE = {"Touche_1", "Touche_2", "Touche_3"}
-- son du pof de l'arme qui sort du rouleau (son Storm du kit) : nom ajoute aux sons exacts du systeme
if istable(CFG.SONS_EXACTS) then
    CFG.SONS_EXACTS.bukijutsu_pof_1 = "ark_bukijutsu/s_change.wav"
    CFG.SONS_EXACTS.bukijutsu_pof_2 = "ark_bukijutsu/s_makimono_open2.wav"
end
local POF = {"bukijutsu_pof_1"}

-- V4 (02/12, Toshi sur la V3 : « pourquoi il est chelou le combo, il tape une seule personne ? ») :
--  * le verbe « hitbox » s'arrete a la PREMIERE victime (sv_ark_toshi.lua : if not hb.multi then hb.fini = true) ; la regle du
--    Bukijutsu est l'AOE (les armes touchent tout ce qu'elles croisent) : chaque coup ouvre une ZONE avec multi = true (verbe
--    « zone » du systeme), a la portee de l'arme, devant TenTen (boite du systeme : centre a « avance » cm devant le corps, demi-
--    tailles « zone » en cm, x C.ECHELLE). Duree 0,1 s (< C.RECHARGE_MULTI 0,12 s : une seule touche par cible et par zone) ;
--  * « chelou » : les anims du Katana donnaient un geste de sabre. Les coups sont les VRAIS combos Storm de TenTen adulte
--    (2tencmb00 kunai, 2tencmb01 naginata, 2tencmr00 / 01 / 02 gourdin), en corps entier, declares comme les anims Storm du
--    Taijutsu expert (modele d'anims du proxy) ; zones a leurs images de contact (7 et 18, 15, 13, 10, 26), lues x 1,15.
--  * V4b (banc bkm4b) : avec l'elan des Katana (TenTen 1 600 / 900, victime 800), TenTen traversait la ligne et les victimes
--    sortaient des zones des la 1re touche (25 coups : G1 3 touches, G2 0, G3-G5 1 ou 2). Pour un combo de groupe : petite
--    avance de TenTen (500 puis 350, finisher 450), petit recul des victimes (RECUL 100, finisher inchange 1 000) et arcs plus
--    larges pour la naginata (180), le gourdin (170) et le finisher (200). Memes instants.
--  * V6 (Toshi : « sois minutieux ») : gourdin cloute tenu par le manche (« bok ») au lieu du kon (perche) ; recul visible des
--    victimes (RECUL 160, finisher 1 400) ; contact du coup 4 a l'image 8 (Storm : la pointe passe devant, a 9 degres ; a l'image 10
--    elle est a 107 degres sur le cote) ; « lacet » par coup = rotation du corps pour que l'arme frappe droit devant au contact
--    (pointe de Storm au contact : kunai 36 et 20 degres, naginata 25, gourdin 0 et 9, finisher 2) ; garde de repos = la vraie
--    garde de combat du systeme (celle du Taijutsu expert) : la garde Storm de TenTen (2tennut0) laisse les bras ballants.
local RATE = 1.15
local RECUL = 160          -- V6b : 300 (bkm6g, 12 touches sur 18) et 200 (bkm6h, 16 sur 18) sortent les cibles laterales des zones : on garde 160 (18 sur 18)
local function Zone(t, id, zone, avance)
    return {t, "zone", id = id, duree = 0.1, zone = zone, avance = avance, multi = true, qui = "a"}
end
local function Impact(sonsTouche, vol, pitch)
    return {
        {0, "degats", n = 18, qui = "v"},
        {0, "son", choix = sonsTouche, vol = vol, pitch = pitch, qui = "v"},
        {0, "secousse", n = 1, qui = "a"},
        {0, "anim", choix = BATTU, qui = "v"},
        {0, "elan", dir = {-1, 0, 0}, force = RECUL, duree = 0.2, amorti = true, qui = "v"},
        {0, "regarde", qui = "v"},
    }
end
-- coup Storm : don = cle des donnees de prise (donnees_m1.lua), contacts = images du jeu ; zone et avance en cm (systeme)
local function CoupStorm(don, jusquaImg, elan, sons, contacts, zone, avance, arme, sonsTouche, vol, pitch)
    local exec = {
        {0, "anim", choix = {"arkaia_storm_bukijutsu_m1_" .. don}, rate = RATE, jusqua = jusquaImg / 30, fondu_sortie = 0.12, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = elan, duree = 0.15, amorti = true, qui = "a"},
        {0, "son", choix = sons, vol = sons == LAME_LANCER and 0.7 or nil, pitch = sons == LAME_LANCER and 1.5 or nil, qui = "a"},
        {0.04, "son", choix = POF, vol = 0.35, pitch = 1.2, qui = "a"},          -- V5 : quand l'arme arrive dans la main
    }
    local ctx = {}
    for i, img in ipairs(contacts) do
        local id = "zone" .. i
        exec[#exec + 1] = Zone(img / 30 / RATE, id, zone, avance)
        ctx[id] = Impact(sonsTouche, vol, pitch)
    end
    exec[#exec + 1] = {0.25, "fin", qui = "a"}
    return {fin = 0.25, arme = arme, don = don, exec = exec, ctx = ctx}
end

-- V6c : avances 500 / 350 -> 380 / 260 (bkm6m : au coup 4, et un peu au coup 1, tete de TenTen dans celle de la victime pliee en avant)
-- Au sol (5 coups) : kunai court (2 entailles), naginata large en arc, gourdin large, finisher : estoc qui touche tout devant elle
C["Bukijutsu_1_Ground_1"] = CoupStorm("cmb00", 34, 380, LAME_LANCER, {7, 18}, {90, 110, 160}, 90, "kunai", LAME_TOUCHE, 0.8, 120)
C["Bukijutsu_1_Ground_2"] = CoupStorm("cmb01", 46, 260, LAME_LANCER, {15}, {130, 180, 160}, 110, "naginata", LAME_TOUCHE, 0.8, 120)
C["Bukijutsu_1_Ground_3"] = CoupStorm("cmr00", 36, 260, VENT, {13}, {140, 190, 160}, 120, "bok", TOUCHE)
C["Bukijutsu_1_Ground_4"] = CoupStorm("cmr01", 30, 260, VENT, {8}, {140, 190, 160}, 120, "bok", TOUCHE)
-- V6 : lacet du corps par coup (degres, + = vers la gauche ; lu par le theme client)
C["Bukijutsu_1_Ground_1"].lacet = -28
C["Bukijutsu_1_Ground_2"].lacet = -25
C["Bukijutsu_1_Ground_3"].lacet = 0
C["Bukijutsu_1_Ground_4"].lacet = -9
-- V5 : le gourdin reste en main du coup 3 au coup 4 : pas de pof (le son du pof accompagne seulement une arme qui sort du rouleau)
for i = #C["Bukijutsu_1_Ground_4"].exec, 1, -1 do
    if C["Bukijutsu_1_Ground_4"].exec[i].choix == POF then table.remove(C["Bukijutsu_1_Ground_4"].exec, i) end
end
-- finisher : estoc au gourdin (V6c : plus agrandi ; 2tencmr02, contact image 26, coupe image 44) ; impact du systeme (fx, etourdi, envol)
C["Bukijutsu_1_Ground_5"] = {
    fin = 0.6,
    arme = "bok", don = "cmr02", final = true, lacet = 0, rangement = 34 / 30,      -- V6 : l'arme rentre apres l'estoc (image 34)
    exec = {
        -- V6b : la fente apres l'estoc est tenue jusqu'au bout de la sequence (images 40-48 = image 39, outilsiger_fin_cmr02.py) ;
        -- sortie a 1,09 s (jusqua 1,6 s, fondu 0,3 s) : apres le « geste du vrai modele » qui interdit la garde jusqu'a ~0,9 s
        -- (bkm6h) ; avant, le corps fondait vers la pose de repos du vrai modele (bras ballants)
        {0, "anim", choix = {T.SEQ_FINAL}, rate = RATE, jusqua = 1.6, fondu_sortie = 0.3, qui = "a"},
        -- V6c : avance 450 -> 120 : a 450, la fente l'emmenait DANS la victime du milieu (corps et tetes imbriques, gourdin qui
        -- ressortait dans son dos, relecture bkm6l)
        {0, "elan", dir = {1, 0, 0}, force = 120, duree = 0.15, amorti = true, qui = "a"},
        {0, "son", choix = VENT, qui = "a"},
        {0, "son", choix = {"bukijutsu_pof_2"}, vol = 0.4, pitch = 1.1, qui = "a"},
        Zone(26 / 30 / RATE, "zone1", {190, 200, 160}, 160),
        {0.6, "fin", qui = "a"},
    },
    ctx = {
        ["zone1"] = {
            {0, "degats", n = 20, sans_fx = true, qui = "v"},
            {0, "fx", nom = "ARK_ImpactHit_V2", duree = 3, impact = true, qui = "v"},
            {0, "son", choix = {"lame_touche_11"}, vol = 0.8, pitch = 1.1, qui = "v"},
            {0, "secousse", n = 5, qui = "a"},
            {0, "elan", dir = {-1, 0, 0}, force = 1400, duree = 1, qui = "v"},
            {0, "anim", choix = {"arkaia_m_beaten_spinblowoff_bound_end"}, rate = 1.5, qui = "v"},
            {0, "etourdi", d = 1.25, qui = "v"},
            {0, "regarde", qui = "v"},
        },
    },
}
-- En l'air (2 coups) : anims de l'air du systeme (style_s08, pas d'anim d'air de TenTen exportee), en zone aussi
local function CoupAir(anim, arme, fin)
    return {
        fin = fin, arme = arme,
        exec = {
            {0, "anim", choix = {anim}, rate = 1.1, qui = "a"},
            {0, "elan", dir = {1, 0, 0}, force = 700, duree = 0.15, amorti = true, qui = "a"},
            {0, "son", choix = VENT, qui = "a"},
            {0, "son", choix = POF, vol = 0.35, pitch = 1.2, qui = "a"},
            Zone(0.1, "zone1", {120, 120, 160}, 90),
            {fin, "fin", qui = "a"},
        },
        ctx = {["zone1"] = Impact(TOUCHE)},
    }
end
C["Bukijutsu_1_Air_1"] = CoupAir("arkaia_style_s08_v3_3", "kunai", 0.25)
C["Bukijutsu_1_Air_2"] = CoupAir("arkaia_style_s08_v3_8", "naginata", 0.3)

Ark_Toshi.Styles[T.STYLE] = {[1] = {Ground = 5, Air = 2}}

-- durees des sequences (serveur : Ark_Toshi.DureeSeq ; client : copie pour la prediction, Ark_Toshi.DureeSeqCoups)
local DUREES = {[T.SEQ_FINAL] = 1.6, [T.SEQ_GARDE] = 1.3333, [T.SEQ_GARDE_COMBAT] = 2.3333, arkaia_storm_bukijutsu_m1_cmb00 = 1.1333, arkaia_storm_bukijutsu_m1_cmb01 = 1.6667,
                arkaia_storm_bukijutsu_m1_cmr00 = 1.2667, arkaia_storm_bukijutsu_m1_cmr01 = 1.0333}
for _, tab in ipairs({Ark_Toshi.DureeSeq, Ark_Toshi.DureeSeqCoups}) do
    if istable(tab) then for seq, d in pairs(DUREES) do tab[seq] = tab[seq] or d end end
end
-- modele d'anims du M1 Bukijutsu : joue par le proxy d'ark_toshi (comme les anims Storm du Taijutsu expert)
if istable(CFG.MODELES_ANIM) then
    local deja = false
    for _, m in ipairs(CFG.MODELES_ANIM) do if m == T.MODELE_ANIMS then deja = true end end
    if not deja then CFG.MODELES_ANIM[#CFG.MODELES_ANIM + 1] = T.MODELE_ANIMS end
end
-- style actif, vitesse des coups (Ark_Toshi.VitesseCoups : le nom du style sert de cle) et degats (panneau ARK_EQ)
if istable(CFG.STYLES_ACTIFS) then CFG.STYLES_ACTIFS[T.STYLE] = true end
CFG.VITESSE_COUPS = CFG.VITESSE_COUPS or {}
CFG.VITESSE_COUPS[T.STYLE] = CFG.VITESSE_COUPS[T.STYLE] or 1
CFG.DEGATS_STYLE = CFG.DEGATS_STYLE or {}
CFG.DEGATS_STYLE[T.STYLE] = CFG.DEGATS_STYLE[T.STYLE] or 1

-- reglages du combat (K.CFG, sh_ark_toshi_combat.lua) : garde de repos, deplacements en garde, mains nues (dash, brise-garde)
local K = Ark_Toshi.Combat
if istable(K) and istable(K.CFG) then
    local KC = K.CFG
    -- V6 : vraie garde de combat (celle du Taijutsu expert) ; la garde Storm de TenTen (2tennut0) laissait les bras ballants
    -- V6b : meme garde, mais la sequence copiee dans NOTRE modele d'anims (T.SEQ_GARDE_COMBAT) : plus de bras ballants entre la
    -- garde et le coup (changement de modele du proxy)
    if istable(KC.POSTURES) and not KC.POSTURES[T.STYLE] then
        local P = istable(KC.POSTURES.Taijutsu) and table.Copy(KC.POSTURES.Taijutsu)
            or {proxy = true, fondu = 0.15, regard = true, repos = true}
        P.seq, P.proxy = T.SEQ_GARDE_COMBAT, true
        KC.POSTURES[T.STYLE] = P
    end
    -- en marche : marche / course en garde du systeme (comme le Taijutsu), avec la meme garde en haut du corps
    if istable(KC.LOCOMOTION) and istable(KC.LOCOMOTION.Taijutsu) and not KC.LOCOMOTION[T.STYLE] then
        KC.LOCOMOTION[T.STYLE] = table.Copy(KC.LOCOMOTION.Taijutsu)
    end
    -- mains nues (mode combat) : dash et brise-garde du Taijutsu expert (le Bukijutsu n'a pas les siens)
    if istable(KC.STYLES_MAINS) and KC.STYLES_MAINS.Taijutsu and not KC.STYLES_MAINS[T.STYLE] then
        KC.STYLES_MAINS[T.STYLE] = KC.STYLES_MAINS.Taijutsu
    end
end
T.Pret = true

