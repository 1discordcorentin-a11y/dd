-- oink.industries
-- lua source: addons/ark_toshi/lua/ark_toshi/sh_ark_toshi_config.lua
-- ───────────────────────────────────────────────────────────────
-- Ark_Toshi Kenjutsu : réglages
--
-- Les chorégraphies (sh_ark_toshi_donnees.lua) sont en centimètres pour les
-- distances, cm/s pour les élans. ECHELLE les ramène aux unités Source
-- (rapport des longueurs de jambe entre le squelette d'origine et
-- ValveBiped, le même que pour les anims).
-- ───────────────────────────────────────────────────────────────

Ark_Toshi = Ark_Toshi or {}
local C = Ark_Toshi.Config or {}      -- même table : un rechargement à chaud reste vu des autres fichiers
Ark_Toshi.Config = C

C.ECHELLE = 0.453
-- hauteur du centre du personnage au-dessus des pieds (cm, avant échelle) : repère des effets (sv_ark_toshi.lua,
-- cl_ark_toshi_fx.lua)
C.CENTRE_CM = 88

-- Enchaînement
C.FENETRE_COMBO = 1.5       -- s sans frapper -> retour au coup 1
-- true : ces 1,5 s comptent depuis la FIN de l'anim du coup précédent (on peut laisser finir un coup puis
-- recliquer sans repartir au coup 1) ; false = depuis le clic (ancien comportement)
C.FENETRE_APRES_COUP = true
-- 14/11 (demande de l'user : « une sécurité pour pas spammer en boucle le M1 ») : après le dernier coup du combo (finisher),
-- pas de nouveau coup avant la fin de son anim + ce délai (s) ; le combo repart ensuite au coup 1. 0 = pas de recharge.
-- (L'original n'avait pas de recharge de fin de combo : seulement 0,32 s entre deux coups, AA_MIN_DELAY.)
C.RECHARGE_APRES_FINISHER = 1.0
-- 16/11 (retours 3, demande de Toshi) : PAUSE APRÈS UN COMBO COMPLET, une valeur par style au panel (s, 0 à 3). Une lame :
-- C.RECHARGE_APRES_FINISHER ci-dessus (même clé de panel qu'avant). Taijutsu expert et Kenjutsu Expert : la même valeur
-- qu'aujourd'hui (1 s après la fin de l'anim du dernier coup). Poings (combo de classe du serveur, sv_melee.lua) : 1 s
-- comme les autres styles depuis les retours 5 (6, « tout le reste est le nouveau combat ») ; avant, 0 (le M1 suivant
-- repartait au coup 1 dès la fin du dernier coup, comme l'ancien système).
C.PAUSE_COMBO = {taijutsu = 1.0, expert = 1.0, poings = 1.0}
-- 14/11 (demande de l'user : « que les dash aillent un peu plus loin ») : vitesse de TOUS les dashs (avant, côté, arrière, en
-- l'air) multipliée par ce nombre ; recharge, anims et durée de poussée inchangées. 1 = distance d'origine.
C.DASH_DISTANCE_MULT = 1.3
-- Taijutsu expert : le dash du serveur (même touche, même recharge) part avec nos gestes. 16/11 (décision de Toshi) :
-- tout le monde a désormais la longueur qu'avait ce dash (sv_dash.lua, dash_distance au panel) : multiplicateur 1.
-- « ancien » = le multiplicateur d'avant, rendu seulement si le dash ancien est remis au panel (dash_ancien = 1).
C.DASH_TAIJUTSU = {portee = 1, ancien = 1.47}
C.DELAI_MIN = 0.32          -- s entre deux coups
-- Fatigue : chaque coup coûte de l'endurance (Stamina 140 du grade genin, 8 par
-- coup) ; elle remonte de 40 toutes les 0,75 s après 3 s sans frapper. ~17 coups
-- d'affilée, puis il faut souffler.
C.ENDURANCE = {max = 140, cout = 8, delai = 3, regen = 40, pas = 0.75}
C.AMORTI_ELAN = 0.5         -- élan du tout début de coup amorti (sinon on glisse trop loin)
-- vitesse gardée à la fin d'un élan au sol : traîne voulue (~55 cm depuis
-- 800 cm/s) = 0,55 x traîne de la friction Source
C.FREIN_FIN_ELAN = 0.55
-- 18/11 (Toshi : « ça saccade quand je bouge ») : l'élan d'un coup ne remplace plus que la vitesse DANS SA DIRECTION. Avant,
-- il remplaçait toute la vitesse à chaque tick : en marchant de côté, le pas de côté s'arrêtait net pendant l'élan, et
-- la fin d'élan (FREIN_FIN_ELAN) freinait aussi la marche (200 u/s -> 110 u/s) ; le perso faisait stop-repart à chaque
-- coup. 1 = la marche de côté continue et la fin d'élan ne freine que ce qui dépasse la marche ; 0 = comme avant.
C.ELAN_GARDE_MARCHE = 1
-- 18/11 (Toshi : « le perso ne suit pas la caméra quand je frappe ») : ROTATION DU CORPS PENDANT UN GESTE (coup, dash,
-- réaction). Le corps affiché ET les hitbox du serveur suivent le lacet de la visée à au plus ROTATION_COUP degrés par
-- seconde (Ark_Toshi.LacetCorps, sh_ark_toshi_mouvement.lua) ; 0 = sans limite, ils prennent la visée à chaque image
-- (avant). Pendant l'élan d'un coup, sa direction reste celle du départ : le corps n'en s'écarte que de
-- ROTATION_COUP_ELAN degrés au plus (180 = libre).
C.ROTATION_COUP = 720
C.ROTATION_COUP_ELAN = 45
-- 21/11 (Toshi : « quand tu frappes, tu as un petit dash vers l'avant, partout ») : ÉLAN DES POINGS du nouveau combat
-- (mode poings, combo de classe du serveur, sv_melee.lua ; clé toshi_poings_nouveau au panel). Celui du taijutsu expert
-- (Taijutsu_1_Ground_* : 1 500 cm/s sur 0,2 s ; en l'air Taijutsu_1_Air_* : 700), amorti au départ comme lui
-- (AMORTI_ELAN), freiné en fin comme lui (FREIN_FIN_ELAN), marche de côté gardée (ELAN_GARDE_MARCHE), corps borné
-- autour de sa direction (ROTATION_COUP_ELAN). force = 0 : pas d'élan au sol (air : en l'air).
C.ELAN_POINGS = {force = 1500, air = 700, duree = 0.2}
-- OBJETS DE COMBAT (Toshi : « le même PvP partout » ; flûte, éventail, bulle, gunbai, Fuma Shuriken : K.CFG.OBJETS,
-- mode « objet », Ark_Toshi.ObjetsNouveau). nouveau = 1 : F = la parade parfaite commune, et les coups au corps-à-corps
-- de l'objet (M1 du gunbai et du Fuma, clic droit de la bulle) prennent l'élan, la prédiction et la rotation des autres
-- styles ; leurs pouvoirs restent les leurs. 0 = les objets d'avant (mode « main »), relu à chaque appel. Élan : celui
-- des poings (force au sol, air en l'air, durée), amorti au départ et freiné en fin comme lui.
C.OBJETS = {nouveau = 1, force = 1500, air = 700, duree = 0.2}
-- retours 22/11 (Toshi : « quand on fait des combos aériens, ça projette trop la victime, du coup les coups suivants ne
-- touchent pas ») : RECUL DE LA VICTIME AUX COUPS AÉRIENS INTERMÉDIAIRES (tous sauf le dernier du combo en l'air :
-- Taijutsu_1_Air_1 à 3, Katana_1_Air_1 et 2). Leur chorégraphie la repoussait à 800 cm/s quand l'attaquant n'avance qu'à
-- 350 (élan de 700 amorti, AMORTI_ELAN) ; en l'air, rien ne freine : l'écart grandissait de ~90 u par 0,45 s et le coup
-- suivant ne touchait plus. Recul ramené à la vitesse de l'attaquant : l'écart reste celui du contact. Le dernier coup
-- garde sa projection (Taijutsu_1_Air_4 : 1 000 sur 1 s ; Katana_1_Air_3 : 1 400). cm/s ; actif = 0 : reculs d'avant.
C.RECUL_AIR = {actif = 1, taijutsu = 350, lame = 350}
-- 18/11 : FONDUS DU CORPS DU PROXY (entrée d'un geste, coup suivant, posture après un coup) attachés au corps. La pose de
-- départ d'un fondu était figée DANS LE MONDE, là où était le perso quand le fondu a commencé : en marchant, le corps
-- restait en arrière puis rattrapait (jusqu'à 13 u à 250 u/s, arrêt puis bond à chaque coup), et en tournant la caméra
-- il gardait l'orientation du début du geste le temps du fondu. 1 = la pose de départ suit le corps ; 0 = comme avant.
C.FONDU_ATTACHE = 1

C.DERNIERE_CIBLE = 2.5      -- s pendant lesquelles la dernière victime compte comme « cible »

-- 18/11 (Toshi : « retire la sorte de gel quand tu frappes ») : les gels du coup, en secondes, 0 = aucun (défaut). Un
-- coup qui touche dure autant et laisse l'attaquant bouger autant qu'un coup dans le vide. Chaque clé remet un gel :
--  * impact_attaquant : à la touche, l'attaquant s'arrête (élan coupé, vitesse annulée, immobile) et son geste se fige
--    (arrêt sur image). Avant : l'élan était coupé à chaque touche (sv_ark_toshi.lua, Toucher) et le 3e coup en l'air
--    arrêtait net l'attaquant (Katana_1_Air_3 : fin_elan + stop) ;
--  * impact_victime : à la touche, le geste de réaction de la victime se fige (arrêt sur image ; son recul, ses
--    étourdissements et la garde cassée restent des règles du jeu, non concernés) ;
--  * coup_poings : aux poings du nouveau combat (combo de classe du serveur, sv_melee.lua), immobile pendant le coup.
--    Avant : 0,8 x la cadence (0,48 s au coup de base), touché ou non.
C.GEL = {impact_attaquant = 0, impact_victime = 0, coup_poings = 0}

-- 18/11 (Toshi : « un léger décalage ») : PRÉDICTION DU COUP du joueur local (une lame, taijutsu expert ;
-- cl_ark_toshi_combat.lua). Son geste part à l'image du clic au lieu d'attendre l'aller-retour du serveur ; le message
-- d'anims du serveur le confirme (aucun message de plus).
--  * actif : 1 = prédit, 0 = attend le serveur comme avant ;
--  * recalage : écart (s) entre l'heure prédite et celle du serveur au-delà duquel le geste est recalé sur le serveur ;
--  * attente : marge (s) ajoutée à l'aller-retour (ping) avant de tenir le coup pour refusé (garde, étourdi, endurance,
--    jutsu en cours vus du seul serveur) : le geste prédit est alors coupé.
C.PREDICTION = {actif = 1, recalage = 0.15, attente = 0.15, elan = 1, rattrapage = 0.25}
-- 18/11 (Toshi : « quand je frappe en bougeant, le perso est décalé, ça saccade ») :
--  * elan : 1 = l'élan du coup (mini-dash du départ) part aussi au clic chez le joueur local, au même tick que chez le
--    serveur. Avant, il n'arrivait qu'avec le message du serveur, un aller-retour plus tard : le client avait prédit une
--    marche, le serveur un élan, et la position était corrigée d'un coup (12 à 30 u à chaque coup). 0 = comme avant ;
--  * rattrapage : un geste prédit recalé sur l'heure du serveur ne saute plus : il ralentit ou accélère d'au plus cette
--    part (0,25 = lu entre 75 % et 125 % de sa vitesse) jusqu'à la rejoindre ; il ne recule jamais. 0 = saut net (avant).

-- 18/11 (Toshi : « soit ça ne va pas assez vite, soit c'est trop lent ») : VITESSE DES COUPS, un multiplicateur par
-- style (1 = inchangé). Il s'applique au geste ET à ses fenêtres, pour que tout reste synchronisé : vitesse de lecture
-- x m, contact, hitbox, fin du coup, délai entre deux coups et fenêtre d'enchaînement / m.
--  * lame : une lame (chorégraphies Katana) ; taijutsu_expert : taijutsu expert (Taijutsu) ;
--  * expert : M1 à deux lames du Kenjutsu Expert (montage d'ARK_COMBO, sh_expert_style.lua, remonté au changement) ;
--  * poings : combos de classe du serveur aux poings du nouveau combat (sv_melee.lua, vitesse de lecture de la classe).
C.VITESSE_COUPS = {lame = 1, expert = 1, taijutsu_expert = 1, poings = 1}

C.DEGATS = 1.0              -- multiplicateur des dégâts des chorégraphies
C.STYLE_DEFAUT, C.STADE_DEFAUT = "Katana", 1

-- Styles joués sur le serveur : Katana (une lame, toutes les épées du kenjutsu classique) et Taijutsu (mains nues,
-- réservé aux personnages qui ont l'art Taijutsu ET la voie de l'expert, ARK_TAI_EXPERT). Toute lame joue le Katana.
C.STYLES_ACTIFS = {Katana = true, Taijutsu = true}

-- Hitbox : boîtes AAHitBox / HitBox / AOIHitBox, tailles des chorégraphies =
-- demi-tailles (voir sv_ark_toshi.lua). L'os nommé (sBone) n'est pas utilisé
-- par AAHitBox : la boîte suit le perso.
-- Hitbox à touches répétées (toupies kenjutsu, AOIHitBox) : délai entre deux
-- touches d'une même cible (120 ms)
C.RECHARGE_MULTI = 0.12

-- Kenjutsu : sabre(s) en main (modèle du serveur) et tenue de l'arme de test
C.MODELE_LAME = "models/toshi/arkaia/arkaia_swordprop_katana/arkaia_swordprop_katana.mdl"
C.ARMES = {
    Katana = {prise = "melee2", {main = "R", echelle = 0.85}},
}
-- Forme katana : le katana fin (arkaia_c_katana, celui de la garde, K.CFG.GARDE.lame, taille 1) partout, en garde ET
-- hors garde. Hors garde : main droite ; en garde : selon C.GARDE_MIROIR. Le modèle ne change donc pas en entrant en
-- garde. false = ancien katana (arkaia_swordprop_katana ci-dessus, ×0,85, placé d'après le poing). Les autres formes
-- (Sword, BigSword, DoubleSword) dépendent de C.KATANA_FIN_FORMES.
C.KATANA_FIN = true
-- Pendant les COUPS (et toute action de combat jouée par-dessus : dash, sortir/ranger la lame, réactions), le katana
-- fin prend l'ORIENTATION de l'ancienne prise (d'après le poing : axe auriculaire -> index ; largeur de la lame
-- perpendiculaire à l'axe et aux jointures, comme le modèle d'arkaia_swordprop_katana ; poignée au centre du poing,
-- 3 u sous la garde) : la lame ne traverse plus le visage pendant le combo. Prise du katana fin gardée pour le repos
-- et la garde ; passage de l'une à l'autre en fondu (entrée / sortie, s). false = prise du katana fin partout.
C.COUPS_ANCIENNE_PRISE = {entree = 0.1, sortie = 0.2}
-- Les 3 autres formes (Sword, BigSword, DoubleSword) montrent aussi le katana fin hors garde, taille 1, orienté comme
-- l'ancienne prise (repos et coups) : même katana en et hors garde, pas de changement de modèle en entrant en garde.
-- false = ancien modèle (arkaia_swordprop_katana, tailles de C.ARMES) hors garde.
C.KATANA_FIN_FORMES = true
-- Garde de la main droite sans changer de main : gestes de garde joués EN MIROIR gauche <-> droite (os recopiés en
-- miroir à l'affichage, sh_ark_toshi_anim.lua ; marche : directions gauche et droite échangées, sh_ark_toshi_combat.lua).
-- Le bras DROIT tend le sabre, à l'angle de la lame gauche d'origine mise en miroir ; chaque lame reste dans sa main
-- (deux lames : chacune la sienne). false = garde d'origine (lame passée en main gauche).
C.GARDE_MIROIR = true
-- 13/11 (l'user : « retravaille les épaules s'il te plaît du personnage quand tu te mets en garde ») : la garde en miroir
-- recopie chaque os sur son opposé avec une correction calculée sur la pose de liaison du maillage (lue dans le .mdl) :
-- miroir exact de la peau, épaules et clavicules comprises, sur tout modèle de joueur. false = ancienne référence (v4 :
-- séquence « ragdoll », dont les rotations d'épaule ne sont pas symétriques sur les tenues : épaule tordue en garde).
C.MIROIR_POSE_LIAISON = true
-- 13/11 (l'user : « les épaules quand tu ne fais rien sont pas bonnes aussi, elles sont trop hautes » ; en garde, l'épaule
-- du bras qui tient le sabre aussi) : épaules détendues, petite retouche des clavicules par-dessus l'animation, au repos
-- (posture au sabre) et en garde. Ce qui dépasse la hauteur de clavicule de la pose de liaison du modèle (+ marge, en
-- degrés) est retiré à « force » (0 à 1), au plus « max » degrés ; le bras suit sans tourner (lame et main inchangées).
-- Rien pendant les coups. fondu : s. e0_defaut : hauteur de liaison si le .mdl est illisible. false = aucune retouche.
-- Dos en marche / course / sprint de combat (14/11, l'user : « gros cul, je cambre ») : l'inclinaison avant du haut du
-- corps au-delà de « max » (°) est retirée à « force » (0 à 1) ; false = anim telle quelle (sh_*_anim.lua, DosOs)
C.LOCOMOTION_DOS = false
-- 14/11 (l'user : « je cambre trop », « peur de bomber le torse ») : en marche / course / sprint de combat, le bassin seul est
-- basculé vers l'arrière jusqu'à « cible » (°, inclinaison bassin -> colonne de profil ; marche de GMod : -13 à -20) à
-- « force » (0 à 1) ; colonne, haut du dos et cuisses inchangés. false = anim telle quelle. (Le redressement du haut du
-- corps, C.LOCOMOTION_DOS = {max = 10, force = 0.7}, est coupé : il risquait de bomber le torse.)
C.LOCOMOTION_BASSIN = false
-- (essai du 14/11 refusé par l'user : bassin seul basculé = ceinture poussée en avant ; réglage d'essai : {cible = -15, force = 1})
-- Redressement à la hanche (bassin + haut du corps d'un bloc autour du centre des hanches, jambes inchangées) : variantes en
-- cours d'avis, coupé par défaut (anims d'origine). Réglage d'essai : {cible = -15, force = 0.4}
C.LOCOMOTION_HANCHE = false
-- Cou (14/11, « la tête se tord en double saut ») : pendant une anim du combat sur le vrai modèle et en l'air en mode combat,
-- pliure cou -> tête limitée à ce nombre de degrés (au repos : ~23°) ; false = anim telle quelle
C.TETE_MAX = 30
C.EPAULES = {
    repos = {force = 1, marge = 0},
    garde = {lame = {force = 1, marge = 2}, autre = {force = 1, marge = 0}},
    max = 25, fondu = 0.2, e0_defaut = -15,
    -- 14/11 : retouche aussi pendant ces coups (Kenjutsu classique, coups 1 à 4 du Katana)
    coups = {arkaia_m_attack_chakrakatana_a_rightslash = true, arkaia_m_attack_chakrakatana_a_reversediagonalslash = true,
             arkaia_rengoku_a_p0012_v00_c00_atkcmbw02 = true, arkaia_rengoku_a_p0012_v00_c00_atkcmbw04 = true},
}
-- Axes de la lame d'arkaia_c_katana dans le repère de son os main droite :
-- pointe, largeur (plan de la courbure), centre de la poignée là où l'ancien katana était tenu (3 u sous la garde)
C.CKATANA_AXES = {pointe = Vector(0.141359, 0.049312, -0.988729), largeur = Vector(0.955865, -0.266655, 0.123361),
                  poignee = Vector(2.932788, -1.364217, 1.798945)}

-- Passage posture au sabre <-> garde. La posture (de profil) et la garde (de face) diffèrent d'environ 90° : avec le
-- fondu habituel (0,2 s en courbe douce), plus le fondu du moteur de 0,2 s à l'entrée, le corps tournait en ~4 images.
-- Ici, pour ces deux passages seulement : fondu à vitesse constante, sur ces durées (s). Les animations elles-mêmes ne
-- changent pas. false = fondu habituel.
C.PASSAGE_GARDE = {entree = 0.25, sortie = 0.2}

-- Fondus (s) par défaut (entrée 0,2, sortie 0,2) ; une chorégraphie peut donner
-- les siens (fondu_entree, fondu_sortie). Entrée : depuis la pose affichée (garde ou coup précédent) ;
-- sortie : vers la garde pendant les dernières fondu_sortie s de l'anim.
C.FONDU_ENTREE = 0.2
C.FONDU_SORTIE = 0.2
-- anim native (séquence sur le modèle joueur) : le moteur Source fond d'une
-- séquence à l'autre en ~0,2 s (fadein / fadeout par défaut des .mdl), durée
-- non réglable par appel ; on lâche la séquence pour que ce fondu ait le même
-- milieu que la sortie voulue
C.FONDU_NATIF = 0.2

-- Modèles d'anims pour le mode proxy (séquence absente du modèle joueur)
C.MODELES_ANIM = {
    "models/ark_toshi/ark_toshi_combos.mdl",
    "models/player/wiltos/anim_extension_cancer.mdl",
}

-- Effets : nom d'origine -> effet GMod (ark_vfx_impact), si C.VFX_PCF = false
C.EFFETS = {
    ARK_ImpactHit_V2 = {effet = "ark_impact_coup", echelle = 1.2},
    ARK_GroundImpact = {effet = "ark_impact_sol", echelle = 1},
    ARK_Landing_Smoke_higher_OP = {effet = "ark_impact_sol", echelle = 0.6},
    ARK_Disparition_Final = {effet = "ark_disparition", echelle = 1},
}
-- tout ce qui contient « slash » -> arc de lame
C.EFFET_SLASH = "ark_slash_kenjutsu"

-- Sons : les sons de combat du contenu du serveur (addon Workshop « son », déjà
-- chez tous les joueurs). Ordre de recherche pour un nom de son :
--   1. sound/ark_toshi/<nom exact>.wav (sons livrés avec l'addon) ;
--   2. C.SONS_EXACTS[nom] ;  3. C.SONS[famille] (nom sans son numéro).
local AB, TAI, KEN = "toshi/arkaia/arkaia_ab_battle/", "toshi/arkaia/arkaia_taijutsu/", "toshi/arkaia/arkaia_kenjutsu_autoattacks/"
C.SONS_EXACTS = {
    Dans_le_vent_1 = TAI .. "swing1.wav", Dans_le_vent_2 = TAI .. "swing2.wav",
    Dans_le_vent_3 = TAI .. "swing3.wav", Dans_le_vent_4 = TAI .. "swing4.wav",
    Touche_1 = AB .. "hitse_blow_1.wav", Touche_2 = AB .. "hitse_blow_2.wav", Touche_3 = AB .. "hitse_blow_3.wav",
    Touche_4 = AB .. "hitse_impact_a.wav", Touche_5 = AB .. "hitse_impact_b.wav", Touche_6 = AB .. "hitse_blow_finish.wav",
    taijutsu_impact_7 = AB .. "hitse_impact_c.wav", taijutsu_impact_9 = AB .. "landingse_heavy.wav",
    taijutsu_4 = AB .. "attackse_martial_1.wav", taijutsu_6 = AB .. "attackse_martial_2.wav", taijutsu_8 = AB .. "attackse_martial_3.wav",
    Dash_vent = AB .. "dashse_air.wav",
    -- Dash_Cue (Dash_1 à Dash_5 au hasard) : même son de remplacement tant que le vrai n'est pas dans sound/ark_toshi/
    Dash_1 = AB .. "dashse_air.wav", Dash_2 = AB .. "dashse_air.wav", Dash_3 = AB .. "dashse_air.wav",
    Dash_4 = AB .. "dashse_air.wav", Dash_5 = AB .. "dashse_air.wav",
}
C.SONS = {
    Dans_le_vent = {TAI .. "swing1.wav", TAI .. "swing2.wav", TAI .. "swing3.wav", TAI .. "swing4.wav"},
    Touche = {AB .. "hitse_blow_1.wav", AB .. "hitse_blow_2.wav", AB .. "hitse_blow_3.wav"},
    taijutsu_impact = {AB .. "hitse_impact_c.wav", AB .. "downse_blow.wav"},
    taijutsu = {AB .. "attackse_martial_1.wav", AB .. "attackse_martial_2.wav", AB .. "attackse_martial_3.wav"},
    -- lames (sons lame_touche_* = à l'impact, lame_lancer_* = au lancer) quand le fichier manque
    _defaut_lame = {KEN .. "sword_autoattack_01.wav", KEN .. "sword_autoattack_02.wav", KEN .. "sword_autoattack_03.wav", KEN .. "sword_autoattack_04.wav"},
    _touche_lame = {KEN .. "sword_autoattack_01_hit.wav", KEN .. "sword_autoattack_02_hit.wav", KEN .. "sword_autoattack_03_hit.wav", KEN .. "sword_autoattack_04_hit.wav"},
}
-- la hauteur (pitch) des chorégraphies est réglée pour les sons de l'addon :
-- un son de remplacement reste près de la sienne
C.PITCH_REMPLACEMENT = {90, 112}
-- gain par dossier : les sons de sabre sont mixés bien plus fort que ceux du
-- taijutsu (moyennes mesurées -7 à -15 dB contre -20 à -27 dB)
C.GAIN_SONS = {["toshi/arkaia/arkaia_kenjutsu_autoattacks"] = 0.45}

-- 21/11 (Toshi : « sur le taijutsu expert, quand tu marches normalement, tu devrais marcher comme avec le système de
-- combat de base : ta garde en main, et tu peux marcher sur les côtés ; Shift, courir avec sa garde ; double Shift, la
-- course de chakra ») : MARCHE EN GARDE, taijutsu expert (mode combat) et poings. Au sol, hors coup et hors garde F, le
-- corps est celui du combat de base : le vrai modèle, la posture de combat du serveur (ark_postures_combat.lua, portée
-- par l'arme tenue) : marche en garde face à la visée avec les pas de côté et en arrière, Shift = sa course en garde
-- (le sprint de la posture), double Shift = la course de chakra du serveur (IsNarutoRunning). Plus de course rapide
-- (l'animation de la course de chakra jouée sans elle au-delà de toshi_course_rapide) pour ces deux modes. La course en
-- garde va à la vitesse de course du joueur (Shift), comme au combat de base : pas de vitesse à part.
-- actif = 0 (panel) : l'ancienne marche du taijutsu expert (proxy, corps tourné vers le pas) et la course rapide des deux
-- modes ; sous Shift, la course en garde quand même (la course de Gai, retirée le 21/11, ne revient pas).
C.MARCHE_GARDE = {actif = 1}

-- 22/11 (Toshi, capture du taijutsu expert à l'arrêt : « l'animation de marche et de Shift n'est pas la bonne, ça doit
-- être la même animation que sur le screen, la garde quand tu ne bouges pas ») : DÉPLACEMENTS EN GARDE. En marche (toutes
-- directions) et au Shift, le haut du corps garde la garde de repos du style ; seules les jambes marchent ou courent, le
-- corps reste face à la visée. Double Shift : la course de chakra du serveur, inchangée. Joué par le proxy
-- (K.LocomotionGarde, sh_ark_toshi_combat.lua ; couche du haut du corps : Ark_Toshi.CoucheHaut, sh_ark_toshi_anim.lua).
--  * taijutsu : taijutsu expert (garde de repos arkaia_taiexpert_nut0) ; 0 = la marche du combat de base du 21/11
--    (C.MARCHE_GARDE : vrai modèle, posture de combat du serveur) ;
--  * ken_expert : Kenjutsu Expert (garde de repos à deux lames Arkaia_KenExpert_idle_idle_combat, slot wOS mod12) ; 0 = ses
--    pas du 21/11 sur le vrai modèle (ark_kenjutsu, sh_locomotion.lua : course dès 135 u/s) ;
--  * vcourse : u/s à partir desquels les jambes courent (sous Shift ; la marche normale du jeu va à 200) ;
--  * cadence_marche / cadence_course : cadence maximale des jambes (x la vitesse naturelle du pas), au-delà elles ne
--    s'accélèrent plus (kage et sannin courent à 500 - 550 u/s : pas de jambes qui moulinent).
-- Réglages au panel (sh_ark_toshi_equilibrage.lua, bloc « déplacements en garde »).
--  * miroir_gauche (26/11, Toshi, option A : « à gauche, le miroir exact de la droite ») : les gardes sont tournées vers la
--    droite ; à gauche, le pas de gauche tournait le bassin à +84° sous elles (torsion +122°), et le pas de droite joué à
--    l'envers (25/11) se lisait comme une marche arrière. 1 = à gauche (gauche, avant-gauche, arrière-gauche), les jambes ET
--    la garde de la direction de droite, affichées en miroir gauche <-> droite (épaule droite devant, vrai pas chassé vers
--    la gauche) ; fondu de la marche fluide au changement de côté ; à l'arrêt, la garde de repos normale. 0 = sans miroir ;
--  * torsion_max / jambes_max (°) : au-delà de torsion_max entre le bassin des jambes et celui de la garde (avant-gauche et
--    arrière-droite : +82°, aucun pas n'a mieux), les JAMBES tournent de l'excès, au plus jambes_max (les pieds dévient
--    d'autant du pas). torsion_max = 0 : jamais.
C.DEPLACEMENTS_GARDE = {taijutsu = 1, ken_expert = 1, vcourse = 260, cadence_marche = 2, cadence_course = 1.4, miroir_gauche = 1,
                        torsion_max = 70, jambes_max = 30}

-- 23/11 (Toshi, en marchant : « plusieurs animations se jouent quand je change de direction, ou même quand je
-- m'arrête ; à la fin, ça reprend la bonne animation ») : MARCHE FLUIDE. La direction (8 secteurs) et l'allure (arrêt,
-- marche, course, sprint, course rapide) se lisaient à chaque image dans la vitesse, sans marge : près d'une frontière, en
-- tournant ou en freinant, la posture changeait d'une image à l'autre et chaque changement relançait un fondu, par-dessus
-- le précédent et par-dessus celui du moteur (0,2 s). L'allure jouée ne change plus que :
--  * angle (°) / vitesse (u/s) : au-delà d'une marge autour de la frontière quittée (hystérésis) ;
--  * tenue (s) : quand la nouvelle allure est voulue depuis ce temps (un secteur traversé en tournant ne se joue pas) ;
--    au départ de l'arrêt, sans attendre ;
--  * fondu (s) : une fois le fondu précédent fini, et ce fondu-là est celui de toute la locomotion (0 = celui du style) ;
--    les modèles d'anims du proxy ne font plus leur propre fondu de séquence (moteur) ;
--  * freinage (u/s²) : en freinant plus fort que cela, l'allure ne redescend pas : l'arrêt va droit à la garde de repos ;
--  * tenue_arret (s, 24/11, Toshi : « quand je m'arrête, ça me met la garde de base, et celle de l'expert juste après ») :
--    tenue de l'ARRÊT seul, plus courte que `tenue` : jambes figées en plein pas sous la garde pendant 0,1 s, puis la
--    garde de repos. En freinant, l'arrêt se prend dès vitesse + marge. Un demi-tour passe sous 40 u/s en moins de 0,03 s.
-- actif = 0 : l'allure lue à chaque image et le fondu du moteur, comme avant. Réglages au panel (bloc « marche fluide »).
C.MARCHE_FLUIDE = {actif = 1, angle = 15, vitesse = 25, tenue = 0.1, fondu = 0.15, freinage = 500, tenue_arret = 0.04}

-- TRANSITION des noms, ancien -> nouveau (16/11, à retirer après le 30/11) : tant que le pack renommé n'est pas
-- publié, on cherche le nouveau nom et on retombe sur l'ancien. Séquences (par préfixe) : Ark_Toshi.SeqId
-- (sh_ark_toshi_anim.lua) ; particules : Ark_Toshi.AjouterPCF, Ark_Toshi.PrecacherParticule, Ark_Toshi.Particule.
C.TRANSITION = {
    sequences = {["arkaia_storm_lee_taijutsu_"] = "arkaia_taiexpert_", ["arkaia_storm_tai_jeu_"] = "arkaia_taiexpert_jeu_",
                 ["ark_toshi_rock_lee_boruto_anim_"] = "arkaia_taiexpert_v1_", ["ark_toshi_rock_lee_shipp_anim_"] = "arkaia_taiexpert_v2_",
                 ["ark_toshi_rock_lee_young_anim_"] = "arkaia_taiexpert_v3_",
                 -- coups en l'air du Katana
                 ["ark_toshi_sasuke_young_anim_"] = "arkaia_style_s08_v3_"},
    fichiers = {["particles/solve_custom_hitpack_4.pcf"] = "particles/arkaia_hitpack_4.pcf"},
    systemes = {["[15]_gpymousss_hitpack_4"] = "arkaia_15_hitpack_4", ["[16]_gpymousss_hitpack_4"] = "arkaia_16_hitpack_4",
                ["[17]_gpymousss_hitpack_4"] = "arkaia_17_hitpack_4"},
}
local ancienFichier, ancienSysteme, nouveauPresent = {}, {}, {}
for a, n in pairs(C.TRANSITION.fichiers) do ancienFichier[n] = a end
for a, n in pairs(C.TRANSITION.systemes) do ancienSysteme[n] = a end
-- PCF renommé : nouveau et ancien fichier, chacun s'il existe ; les nouveaux systèmes trouvés dans le nouveau fichier
-- sont retenus (nom d'un élément du DMX : terminé par \0 en binaire, entre guillemets en texte)
function Ark_Toshi.AjouterPCF(f)
    local ancien = ancienFichier[f]
    if not ancien then game.AddParticles(f) return end
    if file.Exists(f, "GAME") then
        game.AddParticles(f)
        local c = file.Read(f, "GAME") or ""
        for n in pairs(ancienSysteme) do
            if c:find(n .. "\0", 1, true) or c:find('"' .. n .. '"', 1, true) then nouveauPresent[n] = true end
        end
    end
    if file.Exists(ancien, "GAME") then game.AddParticles(ancien) end
end
function Ark_Toshi.PrecacherParticule(s)
    PrecacheParticleSystem(s)
    if ancienSysteme[s] then PrecacheParticleSystem(ancienSysteme[s]) end
end
-- nom à jouer : le nouveau s'il est précaché (présent dans le nouveau PCF), sinon l'ancien
function Ark_Toshi.Particule(s)
    local a = ancienSysteme[s]
    if a and not nouveauPresent[s] then return a end
    return s
end

-- Particules d'impact du contenu du serveur : {système, durée avant arrêt}.
-- choix = un au hasard, tous = superposés, sol = posé à plat.
-- Avec C.VFX_PCF, elles ne servent plus que de repli (PCF de l'addon absent).
C.PCF = {"particles/arkaia_hitpack_4.pcf", "particles/arkaia_hit_ken.pcf", "particles/arkaia_hit_ken_2.pcf", "particles/arkaia_impact_fxx.pcf"}
C.PARTICULES = {
    coup = {choix = {{"arkaia_16_hitpack_4", 0.65}, {"arkaia_15_hitpack_4", 0.65}}},
    lourd = {tous = {{"arkaia_17_hitpack_4", 0.65}}},
    coup_lame = {choix = {{"arkaia_hit_01", 0.4}, {"arkaia_hit_01_v2", 0.4}}},
    lourd_lame = {tous = {{"arkaia_hit_01_v3_2", 0.65}, {"arkaia_hit_blood_add_new", 1.3}}},
    sol = {sol = true, tous = {{"arkaia_impact_sol", 1.2}}},
}
for _, f in ipairs(C.PCF) do Ark_Toshi.AjouterPCF(f) end
for _, g in pairs(C.PARTICULES) do
    for _, p in ipairs(g.choix or g.tous) do Ark_Toshi.PrecacherParticule(p[1]) end
end

-- VFX : systèmes PCF livrés avec l'addon (particles/ark_toshi_fx_*.pcf)
-- (false = effets ark_vfx_impact et particules du serveur ci-dessus)
C.VFX_PCF = true

-- nom d'effet -> {fichier PCF, système}. repli = particules du serveur jouées
-- tant que le PCF manque chez le client ; duree = arrêt d'émission (s)
local IMP = "particles/ark_toshi_fx_impact.pcf"
C.FX_PCF = {
    ARK_Hit = {pcf = "particles/ark_toshi_fx_hit.pcf", systeme = "ark_toshi_fx_hit", repli = "coup"},
    ARK_ImpactHit_V2 = {pcf = IMP, systeme = "ark_toshi_fx_impacthit_v2", repli = "lourd"},
    ARK_Shield_Parade = {pcf = "particles/ark_toshi_fx_shield_parade.pcf", systeme = "ark_toshi_fx_shield_parade"},
}
-- impact du coup final
C.FX_PCF_FINAL = {pcf = IMP, systeme = "ark_toshi_fx_impacthit_v2_lourd", repli = "lourd", duree = 3}
-- impact par défaut des dégâts (Damage sans bNoParticle) : ARK_Hit (impact de
-- coup générique). Joué sur chaque dégât, en plus de l'ImpactHit_V2 explicite
-- de la touche.
C.FX_PCF_DEFAUT = "ARK_Hit"
C.FX_PCF_DUREE = 2              -- s sans durée donnée
C.FX_PCF_DUREE_IMPACT = 3       -- s pour l'impact par défaut (celle des impacts d'auto-attaque)
-- u : impact devant la victime, côté attaquant. 0 = centre exact de la victime.
C.FX_PCF_AVANCE_IMPACT = 0
C.FX_PCF_MAX = 24               -- effets PCF simultanés chez un client

-- Chargement : fichiers présents ajoutés, systèmes qu'ils contiennent
-- précachés. Un PCF ou un système encore absent n'est signalé qu'une fois
-- (ses effets passent au repli).
C.FX_PCF_DISPO = {}
if C.VFX_PCF then
    local tous = {C.FX_PCF_FINAL}
    for _, fx in pairs(C.FX_PCF) do
        tous[#tous + 1] = fx
        for _, v in ipairs(fx.variantes or {}) do tous[#tous + 1] = {pcf = fx.pcf, systeme = fx.systeme .. "_" .. v} end
    end
    table.sort(tous, function(a, b) return a.systeme < b.systeme end)
    local contenus, fichiersAbsents, systemesAbsents = {}, {}, {}
    for _, fx in ipairs(tous) do
        local f = fx.pcf
        if contenus[f] == nil then
            contenus[f] = file.Exists(f, "GAME") and (file.Read(f, "GAME") or true) or false
            if contenus[f] then game.AddParticles(f) else fichiersAbsents[#fichiersAbsents + 1] = f end
        end
        local c = contenus[f]
        -- nom d'un élément du DMX : en clair, terminé par \0 (binaire) ou entre guillemets (texte)
        if c == true or (c and (c:find(fx.systeme .. "\0", 1, true) or c:find('"' .. fx.systeme .. '"', 1, true))) then
            if not C.FX_PCF_DISPO[fx.systeme] then
                PrecacheParticleSystem(fx.systeme)
                C.FX_PCF_DISPO[fx.systeme] = true
            end
        elseif c then
            systemesAbsents[#systemesAbsents + 1] = fx.systeme
        end
    end
    if (#fichiersAbsents > 0 or #systemesAbsents > 0) and not Ark_Toshi.PCFSignales then
        Ark_Toshi.PCFSignales = true
        local l = {}
        if #fichiersAbsents > 0 then l[#l + 1] = "PCF " .. table.concat(fichiersAbsents, ", ") end
        if #systemesAbsents > 0 then l[#l + 1] = "systèmes " .. table.concat(systemesAbsents, ", ") end
        MsgN("[Ark_Toshi] VFX absents (repli sur les particules du serveur) : " .. table.concat(l, " ; "))
    end
end

-- Garde (arme de test sortie, immobile au sol) : première séquence présente
-- sur le modèle (extensions wOS)
C.GARDES = {
    _defaut = {"arkaia_m_hand_idle_loop", "arkaia_m_idle_loop"},
    Katana = {"toshi_arkaia_idle_chudan", "arkaia_m_idle_loop"},
}

-- 16/11 (retours 5, « des techniques que je ne vois pas, genre Déferlement du Hakke ») : animations que d'AUTRES systèmes
-- posent sur le VRAI modèle. Une lame et taijutsu expert : le corps du proxy (notre posture) le cache. Tant qu'une de
-- ces animations joue, la posture s'efface (K.PostureVoulue -> Ark_Toshi.AnimEtrangere, sh_ark_toshi_combat.lua), comme
-- pour les gestes d'ARK_ANIM:Play (Ark_Toshi.TechniqueServeur), puis revient. Côté client seulement, rien sur le réseau.
C.ANIM_ETRANGERE = {
    -- 1. GÉNÉRIQUE, sans liste de techniques : les calques de geste du vrai modèle (emplacements GESTURE_SLOT_* 0 à 6 :
    --    attaque, grenade, saut, nage, sursaut, VCD, perso). Un calque qui joue (poids > poids_min, cycle < cycle_fin)
    --    efface la posture, quel que soit le système qui l'a posé : ARK_ANIM (cl_anim, d'après son VRAI cycle et non plus
    --    la seule durée annoncée), moteurs Minato, Ermite, Kuchiyose et Matatabi (AddVCDSequenceToGestureSlot direct),
    --    émotes, zone du crapaud, combos du classique... Lu sur le moteur : aucune sequence nommée, aucun LookupSequence.
    calques = {0, 1, 2, 3, 4, 5, 6},
    -- sous le plancher de cl_anim (0,05, tenu jusqu'à 0,98 du cycle) : le geste compte jusqu'à son relâchement
    poids_min = 0.02,
    cycle_fin = 0.98,
    -- Garde-fous contre « la posture ne revient plus » : un calque dont le cycle ne bouge plus depuis « gel » s (vrai
    -- modèle qui n'est plus animé), ou qui tient la même séquence sans interruption depuis « duree_max » s (boucle
    -- oubliée par son système), n'est plus compté.
    gel = 1.0,
    duree_max = 8,
    -- s : la posture attend encore « tenue » après la fin (deux gestes enchaînés, relance d'une boucle)
    tenue = 0.2,
    -- Gestes du moteur qui ne sont pas des techniques : activité de la séquence du calque, nom exact, ou préfixe terminé
    -- par « * ». Chat (main à l'oreille), remise à zéro, tir et rechargement d'une arme.
    ignorer = {"ACT_GMOD_IN_CHAT", "ACT_RESET", "ACT_HL2MP_GESTURE_RANGE_ATTACK*", "ACT_HL2MP_GESTURE_RELOAD*",
               "ACT_MP_ATTACK*", "ACT_MP_RELOAD*"},
    -- 2. LISTE, inévitable pour la SÉQUENCE PRINCIPALE : la cascade d'ark_anims et les CalcMainActivity d'autres addons
    --    la remplacent d'après une variable réseau. Le moteur n'anime plus le vrai modèle tant que notre proxy le cache
    --    (voir Ark_Toshi.Vitesse : CalcMainActivity n'est plus appelé) ; sa séquence principale ne peut donc pas être
    --    lue pendant la posture, seule la variable le peut. Une ligne par état : {genre, variable, raison du diagnostic}.
    --    genre : « bool » (GetNWBool vrai), « chaine » (GetNWString non vide), « echeance » (GetNWFloat > CurTime()),
    --    « echeance2 » (GetNW2Float > CurTime()), « entite » (GetNWEntity valide), « arret » (GetNWBool vrai ET joueur
    --    à l'arrêt : l'état ne remplace que la pose d'attente), « champ » (champ Lua du joueur vrai, posé par un message).
    --    POUR EN AJOUTER UN : une technique qui pose sa propre séquence principale (CalcMainActivity, UpdateAnimation +
    --    SetSequence) d'après une variable réseau -> une ligne ici. Une technique jouée en geste (calque) n'a besoin de
    --    rien : le point 1 la voit seul.
    etats = {
        -- Hyûga : la prise du Hakke (la salle redessine le VRAI modèle sur le noir : un proxy y serait invisible) et le
        -- Tourbillon divin ; leurs gestes se rejouent en boucle, la variable couvre les relances
        {"bool", "Hyuga_Hakke64Active", "64 poings du Hakke"},
        {"bool", "Hyuga_Hakke128Active", "128 poings du Hakke"},
        {"bool", "Hyuga_TourbillonActive", "Tourbillon du Hakke"},
        -- cascade d'ark_anims (sh_movement_anims.lua), branches avant la nôtre
        {"bool", "Ark_KO", "KO"},
        {"chaine", "Ark_ShtingSeq", "pose imposée (lit, réglage d'accessoire)"},
        {"entite", "ArkMed_BedEnt", "lit d'hôpital"},
        {"bool", "KibutsujiArmureActive", "armure de Kibutsuji"},
        {"bool", "Ark_IsFlyingSakin", "vol du nuage Sakin"},
        {"bool", "MugenFlightActive", "ailes de Mugen"},
        {"bool", "Ark_Bakuton_ControllingSpider", "araignée du Bakuton"},
        {"bool", "Ark_IsHacheActive", "hache de Jûgo"},
        {"echeance", "Hyoton_GlisseFin", "course de glace du Hyôton"},
        -- CalcMainActivity / UpdateAnimation d'autres addons
        {"bool", "Ark_RantonNuage_Mounted", "nuage du Ranton"},
        {"bool", "Ark_OnAigle", "aigle invoqué"},
        {"echeance2", "ArkFS_AGenoux", "à genoux (forces spéciales)"},
        {"bool", "ARK_IsSwimming", "nage d'une zone d'eau (Suiton, Hoshigaki)"},
        {"bool", "Ark_KutonLaserAnim", "laser du Kuton"},
        {"arret", "Ark_IsSuiken", "Suiken (attente)"},
        {"arret", "SitAnyG_", "assis par terre"},
        {"champ", "ChakraCharging", "charge du saut de chakra"},
        {"bool", "Ark_YagaiActive", "forme du dragon (Yagai)"},
    },
}

-- Endurance courante (partagée : le serveur la dépense, le HUD de l'arme la
-- lit, et la jauge des joueurs proches). Réserve et instant de la dernière dépense en variables ARK_NV (PVS,
-- écrites à la dépense seulement) ; la régénération se
-- calcule à la demande : +regen toutes les « pas » s, une fois « delai » s écoulées.
function Ark_Toshi.Endurance(ply, t)
    local E = C.ENDURANCE
    local e = ply:GetNWFloat("Ark_Toshi_Endu", E.max)
    local attente = (t or CurTime()) - ply:GetNWFloat("Ark_Toshi_EnduT", -1000) - E.delai
    if attente >= E.pas then e = e + E.regen * math.floor(attente / E.pas) end
    return math.min(E.max, e)
end

