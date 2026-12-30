-- oink.industries
-- lua source: addons/ark_boss/lua/ark_boss/sh_boss_config.lua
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

-- Boss d'ours — toutes les valeurs au même endroit.
--
-- Le boss n'est PAS un NPC Source et n'utilise PAS de navmesh (la map n'en a
-- pas). Il se déplace lui-même, comme les invocations du projet
-- (ark_invocation_enma, ent_inkuton_tigre) : SetPos + accroche au sol.
--
-- ── Le modèle, lu depuis le .mdl (v48, 46 os, 37 séquences, 11 skins) ───────
-- Toutes les animations tournent à 30 fps. Le modèle ne contient AUCUN event :
-- le moment du contact ne peut pas être lu depuis l'animation, il est donc
-- déclaré ici (`hit`), en fraction de la durée réelle de la séquence.
--
--   idle 2.67s · idle_combat 2.00s · sleep 2.00s · sit 2.03s · stunned_loop 2.67s
--   walk_* 3.20s · run_* 1.50s · strafe_* 3.20s · circling_* 3.20s
--   (seuls walk_forward et run_forward servent : il tourne au lieu de striber)
--   attack1 2.27 · attack2 2.27 · attack3 2.53 · attack4 2.53
--   attack5 2.80 · attack6 2.93 · attack7 2.93 · attack8 5.20
--   buff 3.00 · eat 9.60 · jump 2.13 · death 3.20
--   get_hit_from_front 2.13 · _from_back 2.00 · _left 2.00 · _right 2.00
--
-- Skins : 0 = normal, 1..8 = skin2..skin9, 9 = corrupt1, 10 = corrupt2.

ARK_BOSS = ARK_BOSS or {}
ARK_BOSS.CONFIG = ARK_BOSS.CONFIG or {}

local C = ARK_BOSS.CONFIG

-- DÉSACTIVÉ le 28/10/2026 (Slayn : « il est bugué ») : l'ours n'est plus posé, le
-- veilleur retire celui qui resterait, les commandes staff ne le reposent pas.
-- Remettre à true pour le rallumer.
C.Actif = false

C.Model = "models/toshi_arkaia/bearboss/toshi_arkaia_bearboss.mdl"

-- Point d'ancrage : il y dort, il y revient, il y renaît.
C.Anchor = {
    pos = Vector(-11300.07, -13994.96, -1817.91),
    yaw = 62.32,
}

-- Taille du boss. TOUT en depend : boite de collision, portee des coups, portee
-- d'engagement, et la reference d'allure (un modele 4x fait des foulees 4x plus
-- longues, donc il doit avancer 4x plus vite pour ne pas patiner).
C.Scale = 4.0

C.MaxHealth = 8000

-- Rayons, en unités Hammer.
C.WakeRadius  = 700    -- un joueur plus près que ça le réveille
C.LeashRadius = 2200   -- au-delà (mesuré depuis l'ANCRE) il abandonne et rentre

-- Vitesses de base, AVANT mise a l'echelle (elles sont multipliees par C.Scale).
C.WalkSpeed = 95
C.RunSpeed  = 185
C.TurnRate  = 6        -- lerp d'orientation, plus haut = plus vif
-- Boîtes, avant échelle. DEUX tailles, et c'est voulu :
--
-- HullRadius/Height = la boîte SOLIDE (celle qui bloque les joueurs). Le corps
-- de l'ours, pas ses bornes d'animation : à x4, 62 donnait un bloc de 496 de
-- large qui ne passait entre AUCUN arbre de la map — il restait coincé partout.
-- Boite de collision du NPC, avant echelle.
C.HullRadius = 34
C.HullHeight = 100

-- NavRadius = la boîte de NAVIGATION, celle qui teste le monde devant lui.
-- Plus étroite que le corps : il peut frôler un tronc des épaules sans que ça
-- compte comme un mur.
C.NavRadius = 28

-- Distance a laquelle il s'arrete devant un joueur. Le moteur gere la
-- collision, mais un NPC qui vient coller sa boite contre toi reste desagreable.
C.ContactPad = 20

-- Le boss est un VRAI NPC (base_ai) : la collision avec les joueurs est gérée
-- par le moteur, qui sait pousser quelqu'un hors d'un NPC. C'est ce qui fait
-- qu'on ne reste jamais coincé dans un npc_antlionguardian, et il n'y a donc
-- plus aucun clamp maison ici.
--
-- HullRadius/HullHeight ne servent plus qu'à la boîte de collision et aux
-- traces : les coups touchent en plus les HITBOX du modèle.

C.ReturnSpeed = 165

-- Vitesse à laquelle chaque allure paraît naturelle à vitesse de lecture 1.
-- La lecture est ensuite mise à l'échelle de la vitesse réelle : les pattes
-- suivent le sol au lieu de patiner. À ajuster à l'œil si ça glisse encore —
-- baisser la valeur accélère les pattes.
C.WalkAnimSpeed = 150
C.RunAnimSpeed  = 420
C.AnimRateClamp = { 0.5, 2.5 }

-- ── Desengagement ───────────────────────────────────────────────────────────
-- Il ne poursuit pas indefiniment : sans personne dans ce rayon pendant ce
-- delai, il rentre. Sans ca, un joueur qui reste a 2000 u le gardait eveille
-- pour toujours.
C.GiveUpRadius = 1600   -- x echelle
C.GiveUpDelay  = 4.0    -- secondes sans cible valable avant de rentrer
C.ReturnTimeout = 25    -- au-dela, il se replace d'autorite sur son ancre

-- ── Rythme ──────────────────────────────────────────────────────────────────
-- Il ne colle pas sa cible en permanence : il tourne autour, s'arrête, repart.
-- C'est ce qui sépare « un prop qui te suit » d'un boss.
C.CircleChance   = 0.35
C.CircleDuration = { 1.2, 2.4 }
C.CircleRange    = 260    -- distance à laquelle tourner devient une option (x echelle)
C.CircleRollEvery = 1.4   -- il ne se demande s'il va tourner qu'à ce rythme
C.CircleSwapChance = 0.3  -- proba de CHANGER de sens quand il retourne
C.AttackRange    = 230    -- il tente une attaque en dessous de cette distance (x echelle)
C.RepositionGap  = { 0.5, 1.1 }   -- respiration entre deux attaques

-- ── Attaques ────────────────────────────────────────────────────────────────
-- `seq`    séquence du modèle
-- `dur`    durée réelle de la séquence (lue dans le .mdl, ne pas inventer)
-- `rate`   vitesse de lecture — la durée effective est dur / rate
-- `hit`    fraction de la séquence où le coup porte (0-1). L'écart entre le
--          début et `hit` est la fenêtre de lecture du joueur : en dessous de
--          ~0.4 s effective c'est injouable en ligne, tout est calé au-dessus.
-- `arc`    demi-angle du cône touché, en degrés (180 = tout autour)
C.Attacks = {
    {
        key = "swipe_l", seq = "attack1", label = "Coup de patte gauche",
        dur = 2.27, rate = 1.35, hit = { 0.40 },
        damage = 45, reach = 200, arc = 70,
        cooldown = 1.8, weight = 30, knockback = 260, knockup = 120,
    },
    {
        key = "swipe_r", seq = "attack2", label = "Coup de patte droit",
        dur = 2.27, rate = 1.35, hit = { 0.40 },
        damage = 45, reach = 200, arc = 70,
        cooldown = 1.8, weight = 30, knockback = 260, knockup = 120,
    },
    {
        key = "bite", seq = "attack3", label = "Morsure",
        dur = 2.53, rate = 1.30, hit = { 0.45 },
        damage = 70, reach = 160, arc = 45,
        cooldown = 3.2, weight = 22, knockback = 180, knockup = 90,
    },
    {
        -- Deux impacts : le second tombe après un temps mort. C'est le coup qui
        -- punit l'esquive de panique — la signature des boss d'Elden Ring.
        key = "double", seq = "attack4", label = "Double frappe",
        dur = 2.53, rate = 1.25, hit = { 0.33, 0.68 },
        damage = 40, reach = 215, arc = 80,
        cooldown = 4.5, weight = 16, knockback = 220, knockup = 100,
    },
    {
        key = "slam", seq = "attack5", label = "Écrasement",
        dur = 2.80, rate = 1.10, hit = { 0.55 },
        damage = 90, reach = 280, arc = 180,
        cooldown = 9.0, weight = 12, knockback = 420, knockup = 260,
        minTargets = 2,   -- gardé pour quand plusieurs joueurs sont collés
        shake = { amplitude = 8, radius = 900, duration = 0.8 },
    },
    {
        -- La seule réponse au kite : il comble la distance pendant le windup.
        key = "charge", seq = "attack6", label = "Charge",
        dur = 2.93, rate = 1.30, hit = { 0.50 },
        damage = 80, reach = 190, arc = 60,
        cooldown = 10.0, weight = 14, knockback = 520, knockup = 180,
        -- Vitesse gardée proche de sa course : à 1250 (x échelle) il franchissait
        -- 3000 unités en une demi-seconde, ce qui se lisait comme une
        -- téléportation sur le joueur au lieu d'une charge.
        dash = { speed = 430, from = 0.15, to = 0.62, minDist = 500, maxDist = 1500 },
    },
    {
        key = "roar", seq = "attack7", label = "Rugissement",
        dur = 2.93, rate = 1.15, hit = { 0.45 },
        damage = 30, reach = 450, arc = 180,
        cooldown = 14.0, weight = 10, knockback = 380, knockup = 200,
        minTargets = 2,
        shake = { amplitude = 6, radius = 1400, duration = 1.2 },
    },
    {
        -- 5.2 s d'animation : un vrai enchaînement, donc trois impacts. Long et
        -- lisible = grosse fenêtre de punition si on le lit bien.
        key = "fury", seq = "attack8", label = "Furie",
        dur = 5.20, rate = 1.20, hit = { 0.25, 0.48, 0.75 },
        damage = 55, reach = 230, arc = 90,
        cooldown = 13.0, weight = 8, knockback = 300, knockup = 140,
        enragedOnly = true,
    },
}

-- ── Enragement ──────────────────────────────────────────────────────────────
-- Pas une phase 2 scriptée : sous ce seuil il frappe plus vite, se déplace plus
-- vite, et le modèle passe sur sa texture corrompue. Le combat change de visage
-- pour trois lignes.
C.Enrage = {
    threshold    = 0.45,
    skin         = 9,      -- bearboss_corrupt1
    skinFinal    = 10,     -- bearboss_corrupt2, sous la moitié du seuil
    speedMult    = 1.22,
    damageMult   = 1.20,
    cooldownMult = 0.75,
}

-- ── Rupture d'aplomb ────────────────────────────────────────────────────────
-- Il est INSENSIBLE aux stuns et aux ralentissements — jouer une animation de
-- titubation à chaque coup reçu serait un mensonge visuel. En revanche, encaisser
-- une grosse salve en peu de temps le déséquilibre : c'est gagné par les dégâts,
-- pas subi par un CC. Les quatre `get_hit_*` servent exactement à ça, et donnent
-- au groupe une vraie fenêtre de punition.
C.Poise = {
    enabled   = true,
    threshold = 0.06,   -- fraction des PV max encaissée...
    window    = 2.5,    -- ...dans cette fenêtre glissante
    cooldown  = 9.0,    -- puis immunité, sinon c'est un stunlock déguisé
    recover   = 1.15,   -- durée pendant laquelle il est ouvert
    rate      = 1.8,    -- les get_hit_* durent ~2 s, on les accélère
}

-- ── Réveil / mort ───────────────────────────────────────────────────────────
C.Wake = { seq = "buff", dur = 3.00, rate = 1.4 }   -- ~2.1 s effectives
C.Death = { seq = "death", dur = 3.20, rate = 1.0 }
C.RespawnDelay = 30   -- repos avant de pouvoir être réveillé à nouveau

-- ── Rendu ───────────────────────────────────────────────────────────────────
-- L'ours est posé par ents.Create APRÈS la compilation de la map : il
-- échantillonne la lightmap à son origine, et en forêt ça donne une silhouette
-- noire. On coupe donc l'éclairage moteur et on l'éclaire à la main. Valeurs en
-- 0-1, légèrement plus claires sur le dessus pour garder du volume.
C.Render = {
    Ambient = {
        top  = { 0.95, 0.93, 0.90 },
        side = { 0.72, 0.70, 0.68 },
        bot  = { 0.42, 0.41, 0.40 },
    },
    CastShadow = false,   -- il n'assombrit plus le sol sous lui
}

-- Son d'impact par attaque. `swing` part au demarrage de l'animation (il
-- annonce le coup), `hit` uniquement si quelqu'un est reellement touche.
C.AttackSounds = {
    swipe_l = { swing = "slayn/arkaia/arkaia_inuzuka/claw.wav",           hit = "slayn/arkaia/arkaia_ab_battle/hitse_blow_2.wav" },
    swipe_r = { swing = "slayn/arkaia/arkaia_inuzuka/claw.wav",           hit = "slayn/arkaia/arkaia_ab_battle/hitse_blow_3.wav" },
    bite    = { swing = "slayn/arkaia/arkaia_kiri_hachibi/hachibigrowl1.wav", hit = "slayn/arkaia/arkaia_ab_battle/hitse_impact_b.wav" },
    double  = { swing = "slayn/arkaia/arkaia_inuzuka/claw.wav",           hit = "slayn/arkaia/arkaia_ab_battle/hitse_blow_1.wav" },
    slam    = { swing = "slayn/arkaia/arkaia_jutsu_doton/golem_roar.wav", hit = "slayn/arkaia/arkaia_doton/earth1.wav" },
    charge  = { swing = "slayn/arkaia/arkaia_inuzuka/ark_roar.wav",       hit = "slayn/arkaia/arkaia_ab_battle/hitse_impact_c.wav" },
    roar    = { swing = "slayn/arkaia/arkaia_naruto_base_jutsu_shukaku/shukaku_roar.mp3", hit = "slayn/arkaia/arkaia_ab_battle/hitse_impact_a.wav" },
    fury    = { swing = "slayn/arkaia/arkaia_kiri_hachibi/hachibigrowl2.wav", hit = "slayn/arkaia/arkaia_ab_battle/hitse_itigeki_finish.wav" },
}

-- Effet d'ecran sur le joueur TOUCHE. Le flash est proportionnel aux degats
-- recus : un coup de patte pique, un ecrasement aveugle.
C.HitScreen = {
    enabled  = true,
    duration = 0.55,
    color    = Color(150, 20, 16),
    maxAlpha = 170,     -- opacite au pic, pour l'attaque la plus lourde
    blurMax  = 2.4,     -- flou de mouvement au pic
    punchMax = 7,       -- secousse de vue (degres)
}

C.Sounds = {
    wake   = "slayn/arkaia/arkaia_jutsu_doton/golem_roar.wav",
    attack = "slayn/arkaia/arkaia_inuzuka/ark_roar.wav",
    hurt   = "slayn/arkaia/arkaia_kiri_hachibi/hachibigrowl1.wav",
    poise  = "slayn/arkaia/arkaia_kiri_hachibi/hachibigrowl2.wav",
    enrage = "slayn/arkaia/arkaia_naruto_base_jutsu_shukaku/shukaku_roar.mp3",
    death  = "slayn/arkaia/arkaia_kiri_hachibi/hachibigrowl2.wav",
}

-- Séquences hors combat. Une clé absente ou introuvable = repli sur `idle`.
C.Seq = {
    sleep   = "sleep",
    idle    = "idle",
    combat  = "idle_combat",
    walk    = "walk_forward",
    run     = "run_forward",
    hit = {
        front = "get_hit_from_front",
        back  = "get_hit_from_back",
        left  = "get_hit_left",
        right = "get_hit_right",
    },
}

-- ── Déplacement ─────────────────────────────────────────────────────────────
-- Il n'avance QUE dans la direction de son regard, comme un vrai animal : pour
-- aller à gauche, il tourne d'abord. Aucune animation latérale n'est utilisée —
-- un ours qui glisse de côté en regardant droit devant, c'est ce qui cassait
-- toute l'illusion.
C.RunThreshold = 130   -- vitesse (avant échelle) au-delà de laquelle il court

-- Il doit être à peu près aligné avant de pousser. En dessous, il pivote sur
-- place. 0.35 ≈ 70° de tolérance.
C.MinAlign = 0.35

-- Braquage quand un obstacle le bloque : il tourne pour le contourner au lieu
-- de glisser le long. Degrés par seconde, et durée de l'esquive.
C.SteerYaw      = 90
C.SteerDuration = 0.9

-- ── Sol ─────────────────────────────────────────────────────────────────────
-- Il refuse d'avancer là où il n'y a pas de sol praticable : sans ça il
-- continuait droit devant au-dessus du vide. Valeurs avant échelle.
C.StepUp      = 34    -- marche qu'il peut monter
C.StepDown    = 80    -- dénivelé qu'il accepte de descendre
C.GroundProbe = 400   -- profondeur de sondage sous ses pattes

-- ── Anti-blocage ────────────────────────────────────────────────────────────
-- S'il n'a pas progressé de `Progress` unités en `Patience` secondes alors
-- qu'il essaie d'avancer, il braque dans l'autre sens. Deux échecs de suite et
-- il fait demi-tour franc.
C.StuckPatience = 1.6
C.StuckProgress = 40

ARK_BOSS.AttackByKey = {}
for _, a in ipairs(C.Attacks) do ARK_BOSS.AttackByKey[a.key] = a end

-- Durée effective d'une attaque, animation comprise.
function ARK_BOSS.AttackDuration(a)
    return (a.dur or 2) / (a.rate or 1)
end

