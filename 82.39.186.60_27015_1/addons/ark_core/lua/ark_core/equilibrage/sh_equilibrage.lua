-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/equilibrage/sh_equilibrage.lua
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

ARK_EQ = ARK_EQ or {}
ARK_EQ.Values = ARK_EQ.Values or {}

ARK_EQ.Categories = {

    -- Niveaux ajoutes pour que toute technique en ait cinq (17/10/2026) : copies du
    -- dernier niveau ecrit, a regler par les equilibreurs. Un niveau quitte cet onglet
    -- des que l'un de ses reglages est pose au panel (voir ARK_EQ.CompleterNiveaux).
    { id = "a_configurer", name = "A CONFIGURER (nouveaux niveaux)", icon = "icon16/error.png", color = Color(255, 90, 60) },

    { id = "melee",        name = "Melee (Poings)",        icon = "icon16/user.png",          color = Color(255, 120, 80) },
    { id = "aerial",       name = "Combo Aerien",          icon = "icon16/arrow_up.png",      color = Color(100, 220, 255) },
    { id = "combat",       name = "Combat (Systeme)",      icon = "icon16/shield.png",        color = Color(200, 160, 120) },
    -- 07/12/2026 : signes (mudras) avant les techniques, duree par rang ; les reglages par technique sont dans sa fiche
    { id = "mudras",       name = "Mudras (signes)",       icon = "icon16/time.png",          color = Color(240, 200, 120) },

    { id = "taijutsu_tech", name = "Taijutsu (Tech)",      icon = "icon16/sport_football.png", color = Color(255, 180, 50) },

    { id = "kenjutsu",     name = "Kenjutsu",              icon = "icon16/sport_raquet.png",  color = Color(150, 200, 255) },
    { id = "ken_tech",     name = "Kenjutsu (Tech)",       icon = "icon16/lightning.png",     color = Color(130, 180, 255) },
    -- KENJUTSU_EXPERT_TREE s'enregistre sous "ken_expert" : sans onglet, ses
    -- techniques (Enchainement Aerien, Excalibur...) etaient exportees mais
    -- introuvables au panel, qui ne propose que les categories de cette liste.
    { id = "ken_expert",   name = "Kenjutsu (Expert)",     icon = "icon16/lightning_add.png", color = Color(110, 160, 255) },
    -- 12/12/2026 : troisieme art de combat (ark_bukijutsu, BUKIJUTSU_TREE)
    { id = "bukijutsu_tech", name = "Bukijutsu (Tech)",    icon = "icon16/bomb.png",          color = Color(210, 170, 110) },

    { id = "katon",        name = "Katon",                  icon = "icon16/fire.png",          color = Color(255, 60, 20) },
    { id = "futon",        name = "Futon",                  icon = "icon16/weather_clouds.png", color = Color(180, 255, 180) },
    { id = "raiton",       name = "Raiton",                 icon = "icon16/lightning_go.png",  color = Color(255, 255, 80) },
    { id = "suiton",       name = "Suiton",                 icon = "icon16/weather_rain.png",  color = Color(80, 140, 255) },
    { id = "doton",        name = "Doton",                  icon = "icon16/brick.png",         color = Color(160, 120, 80) },

    { id = "sub_jutsu",    name = "Sub-Jutsu",             icon = "icon16/wand.png",          color = Color(100, 200, 180) },
    { id = "aura_sanbi_rp",    name = "Sanbi Chakra RP",      icon = "icon16/heart.png",         color = Color(200, 90, 110) },
    { id = "aura_sanbi_pvp",   name = "Sanbi Chakra PVP",     icon = "icon16/sword.png",         color = Color(220, 60, 90) },
    { id = "aura_shukaku_rp",  name = "Shukaku Chakra RP",    icon = "icon16/heart.png",         color = Color(220, 180, 80) },
    { id = "aura_shukaku_pvp", name = "Shukaku Chakra PVP",   icon = "icon16/sword.png",         color = Color(230, 150, 50) },
    { id = "dojutsu_vision", name = "Vision Dojutsu",      icon = "icon16/eye.png",           color = Color(100, 180, 255) },

    { id = "cc",           name = "Crowd Control",         icon = "icon16/lock.png",          color = Color(200, 100, 255) },
    { id = "stunres",      name = "STUNS — Limite & Immunite", icon = "icon16/hourglass_go.png", color = Color(255, 80, 80) },
    { id = "style",        name = "Styles de Combat",      icon = "icon16/star.png",          color = Color(100, 255, 150) },
    { id = "tunnel",       name = "Anti-Tunneling",        icon = "icon16/bug.png",           color = Color(255, 180, 100) },
    { id = "channel",      name = "Canalisation",          icon = "icon16/hourglass.png",     color = Color(180, 130, 255) },
    { id = "grade",        name = "Grades",                icon = "icon16/medal_gold_1.png",  color = Color(255, 215, 0) },

    { id = "equipment",    name = "Equipements",           icon = "icon16/bag_blue.png",      color = Color(150, 255, 200) },

    { id = "forge",        name = "Forge / Craft",         icon = "icon16/wrench.png",        color = Color(230, 190, 56) },
    { id = "ressource",    name = "Nodes / Ressources",    icon = "icon16/box.png",           color = Color(150, 200, 120) },
    { id = "boost",        name = "Boost / Anti-cumul",    icon = "icon16/arrow_up.png",      color = Color(255, 120, 200) },
    { id = "missions",     name = "Missions / Bureau",     icon = "icon16/script.png",        color = Color(120, 200, 255) },
    { id = "xp_activite",  name = "XP d'activite (farm, metiers)", icon = "icon16/chart_bar.png", color = Color(150, 220, 120) },
    { id = "pharmacie",    name = "Pharmacie (Hopital)",   icon = "icon16/pill.png",          color = Color(120, 230, 180) },
    { id = "coffres",      name = "Coffres / Banque",      icon = "icon16/box.png",           color = Color(224, 184, 105) },
    { id = "nlr",          name = "Anti-NLR",              icon = "icon16/shield.png",        color = Color(160, 160, 160) },
}

ARK_EQ._dynamicBuilt = false

ARK_EQ.Definitions = {

    melee_base_left            = { 30,   "melee", "Degats de base coup gauche",                  1,   200,  1 },
    melee_base_right           = { 60,   "melee", "Degats de base coup droit",                   1,   300,  1 },
    melee_combo_mult_1         = { 1.0,  "melee", "Multiplicateur 1er coup du combo",            0.1, 3.0,  0.05 },
    melee_combo_mult_2         = { 1.2,  "melee", "Multiplicateur 2eme coup du combo",           0.1, 3.0,  0.05 },
    melee_combo_mult_3         = { 1.5,  "melee", "Multiplicateur 3eme coup (finisher)",         0.1, 5.0,  0.05 },
    melee_combo_reset          = { 2.0,  "melee", "Temps avant reset du combo (secondes)",       0.5, 5.0,  0.1 },
    melee_knockback_3          = { 400,  "melee", "Force de knockback au 3eme coup",             0,   1000, 50 },
    melee_range                = { 75,   "melee", "Portee de la melee (unites)",                 30,  200,  5 },
    -- Bonus de degats d'un coup critique quand l'attaquant n'a QUE de la chance
    -- de crit, sans bonus de degats propre (Talisman Jashin). Etait fige a 50 %
    -- dans le code de combat, invisible et non reglable.
    -- 19/12/2026 : multiplicateurs par type de technique (ARK_EQ.ChakraCostMult / CooldownMult, plus bas). 1 = rien ne change.
    mult_chakra_ninjutsu   = { 1.0,  "combat", "Cout en chakra des techniques : ninjutsu (natures) (x, 1 = normal)", 0.1, 3.0, 0.05 },
    mult_chakra_taijutsu   = { 1.0,  "combat", "Cout en chakra des techniques : taijutsu (x, 1 = normal)", 0.1, 3.0, 0.05 },
    mult_chakra_bukijutsu  = { 1.0,  "combat", "Cout en chakra des techniques : bukijutsu (x, 1 = normal)", 0.1, 3.0, 0.05 },
    mult_chakra_kenjutsu   = { 1.0,  "combat", "Cout en chakra des techniques : kenjutsu (et experts) (x, 1 = normal)", 0.1, 3.0, 0.05 },
    mult_chakra_sub_jutsu  = { 1.0,  "combat", "Cout en chakra des techniques : sub-jutsus (x, 1 = normal)", 0.1, 3.0, 0.05 },
    mult_chakra_clan       = { 1.0,  "combat", "Cout en chakra des techniques : techniques de clan (x, 1 = normal)", 0.1, 3.0, 0.05 },
    mult_recharge_ninjutsu = { 1.0,  "combat", "Recharge des techniques : ninjutsu (natures) (x, 1 = normal)", 0.1, 3.0, 0.05 },
    mult_recharge_taijutsu = { 1.0,  "combat", "Recharge des techniques : taijutsu (x, 1 = normal)", 0.1, 3.0, 0.05 },
    mult_recharge_bukijutsu = { 1.0,  "combat", "Recharge des techniques : bukijutsu (x, 1 = normal)", 0.1, 3.0, 0.05 },
    mult_recharge_kenjutsu = { 1.0,  "combat", "Recharge des techniques : kenjutsu (et experts) (x, 1 = normal)", 0.1, 3.0, 0.05 },
    mult_recharge_sub_jutsu = { 1.0,  "combat", "Recharge des techniques : sub-jutsus (x, 1 = normal)", 0.1, 3.0, 0.05 },
    mult_recharge_clan     = { 1.0,  "combat", "Recharge des techniques : techniques de clan (x, 1 = normal)", 0.1, 3.0, 0.05 },
    combat_crit_damage_default = { 50,   "combat", "Degats critiques par defaut (%, sans bonus d'objet)", 0, 300, 5 },
    -- 17/12/2026 (Slayn : « Yamanaka : oui ») : le lien ne protege plus deux adversaires. yamanaka_telepathie.lua
    telepathie_adversaires     = { 1,    "combat", "Telepathie Yamanaka : deux relies de villages differents, ou qui se sont frappes depuis moins de 30 s, peuvent se blesser (1 = oui, 0 = comme avant)", 0, 1, 1 },
    -- Dash du serveur (sv_dash.lua, 16/11/2026) : une seule longueur pour tous
    -- (celle du taijutsu expert d'avant). dash_ancien = 1 : RETOUR EN ARRIERE
    -- au dash d'avant (relu a chaque dash, sans redemarrage).
    dash_distance              = { 585,  "combat", "Dash : distance (unites)",                    200, 1500, 5 },
    dash_ancien                = { 0,    "combat", "Dash : ancien dash (1 = retour en arriere, 0 = nouveau)", 0, 1, 1 },
    -- 17/12/2026 (Slayn : « oui, sans possibilite de dash ni de double saut »). nara_kagemane.lua
    nara_ombre_deplacements    = { 1,    "combat", "Kagemane (Nara) : la victime tenue ne peut ni dasher, ni double-sauter, ni lancer un saut de chakra (1 = oui, 0 = comme avant)", 0, 1, 1 },
    -- Interrupteur de secours du combat d'ark_toshi (16/11/2026) : 0 = le kenjutsu
    -- classique et les poings du serveur reprennent partout, sans redemarrage.
    -- Lancer un sort lame sortie : 0 = l'epee reste en main (16/11/2026), 1 = retour a l'ancien rengainage
    ken_rengainer_au_sort      = { 0,    "combat", "Sort lance lame sortie : 1 = rengainer comme avant, 0 = garder l'epee", 0, 1, 1 },
    -- 06/12/2026 (Slayn : « faut pas non plus qu'on puisse spammer… je sais pas si tu vas trouver un entre-deux parfait ») :
    -- delai minimum entre deux lancements de technique (garde ark_jutsu_antispam du repartiteur, 0,15 s avant ; un appui fait
    -- trop tot part des qu'elle est passee) et signes exclusifs (sv_ark_golem_unique.lua, ARK_LancementEnCours).
    combat_antispam_lancers    = { 0.4,  "combat", "Anti-spam : delai minimum entre deux lancements de technique (s, 0,15 avant)", 0.1, 1, 0.05 },
    combat_signes_exclusifs    = { 1,    "combat", "Signes : aucune autre technique pendant les mudras (1 = oui, 0 = comme avant : seules les grandes formes attendent)", 0, 1, 1 },
    -- 06/12/2026 (Slayn : « Mudras sur toutes les techniques, y compris celles qui n'en ont pas : signes plus lents et visibles
    -- assez longtemps pour etre reconnus, pour ralentir le rythme des combats. C'est global, V1 comprises. ») :
    -- ark_natures_v2/lua/ark_mudras/sv_signes_partout.lua (techniques V1) et M.Cadence de sh_ark_mudras.lua (toutes).
    combat_signes_partout      = { 1,    "mudras", "Signes : mudras sur toutes les techniques V1, la technique part a la fin des signes (1 = oui, 0 = comme avant)", 0, 1, 1 },
    -- 06/12 ~18 h 42 (Slayn : « les moodras sont encore un petit peu trop rapides… on va rajouter peut-etre 1 a 2 secondes,
    -- plutot 2 secondes a ajouter ») : phase des signes = (n + 1) x combat_signes_pas + combat_signes_ajout, etalee sur les signes.
    -- 06/12 ~19 h 25 (Slayn : « Remets comme avant… Ou du moins la rendre un peu plus rapide parce que la c'est trop lent ») :
    -- retour a la cadence d'avant 18 h 42, ajout 0 et pas 0,4.
    combat_signes_pas          = { 0.4,  "mudras", "Signes : pas d'un signe, quand la duree du rang est a 0 (s ; phase = (signes + 1) x pas + ajout)", 0.1, 1, 0.05 },
    combat_signes_ajout        = { 0,    "mudras", "Signes : secondes ajoutees a la phase, quand la duree du rang est a 0 (0 = cadence seule)", 0, 5, 0.25 },
    -- 07/12 (Slayn : « c'est bien que les mudras soient un petit peu longs… comme on avait fait, c'etait trop long… de base, faire
    -- en sorte qu'une rang S, le mudra est plus lent que les rangs genin ») : duree de toute la phase de signes selon le rang de la
    -- technique, repartie sur les signes. Entre la cadence jugee trop rapide (pas 0,4 : D 1,2 / C 1,6 / B 2,0 / A 2,4 / S 2,8 s) et
    -- celle jugee trop lente (0,2 + 2 s : D 2,6 / C 2,8 / B 3,0 / A 3,2 / S 3,4 s). 0 = ancienne regle (pas x signes + ajout).
    -- Rang = rang EN VIGUEUR de la technique (<cle>_rank, regle au panel). Par technique (fiche de la technique, rubrique Mudras) :
    -- <cle>_mudra_actif ((auto) / oui / non), <cle>_mudra_vitesse (multiplie par-dessus le rang), <cle>_mudra_style.
    mudras_rang_e              = { 1.4,  "mudras", "Mudras : duree de la phase, techniques de rang E (s ; 0 = pas x signes)", 0, 6, 0.1 },
    mudras_rang_d              = { 1.6,  "mudras", "Mudras : duree de la phase, techniques de rang D (s ; 0 = pas x signes)", 0, 6, 0.1 },
    mudras_rang_c              = { 2.0,  "mudras", "Mudras : duree de la phase, techniques de rang C (s ; 0 = pas x signes)", 0, 6, 0.1 },
    mudras_rang_b              = { 2.3,  "mudras", "Mudras : duree de la phase, techniques de rang B (s ; 0 = pas x signes)", 0, 6, 0.1 },
    mudras_rang_a              = { 2.6,  "mudras", "Mudras : duree de la phase, techniques de rang A (s ; 0 = pas x signes)", 0, 6, 0.1 },
    mudras_rang_s              = { 3.0,  "mudras", "Mudras : duree de la phase, techniques de rang S (s ; 0 = pas x signes)", 0, 6, 0.1 },
    mudras_rang_ss             = { 3.3,  "mudras", "Mudras : duree de la phase, techniques SS, S+ et Hiden (s ; 0 = pas x signes)", 0, 6, 0.1 },
    monde_mugen_isole         = { 0,    "combat", "Reclusion du Vide : duellistes coupes du reste du serveur (1 = oui, 0 = comme avant)", 0, 1, 1 },
    monde_mugen_acquisition    = { 1,    "combat", "Reclusion du Vide : les techniques du dehors ne trouvent pas les duellistes (1 = oui, 0 = effets seuls bloques)", 0, 1, 1 },
    -- 17/12/2026 (Slayn : « sa duree est reduite a 3 min »). kunai_dieu_foudre.lua
    minato_marque_duree        = { 180,  "combat", "Kunai du Dieu de la Foudre : duree de la marque sur un joueur et d'un kunai plante au sol (s ; elle tombe aussi en garde a vue et au changement de personnage ; 0 = sans limite, comme avant)", 0, 3600, 10 },
    toshi_actif                = { 1,    "combat", "Nouveau combat (ark_toshi) : 1 = actif, 0 = coupe partout", 0, 1, 1 },
    -- 22/11/2026 (Toshi) : double saut, course de chakra et dash en l air sans passer en mode combat (B). ARK_DeplacementsLibres.
    deplacements_hors_combat   = { 1,    "combat", "Hors mode combat : double saut, course de chakra et dash en l air (1 = oui, 0 = mode combat requis)", 0, 1, 1 },
    -- Poings du nouveau combat (21/11/2026, Toshi : « le nouveau systeme de PvP doit etre partout ») : en mode poings
    -- (genin de base, mains nues), le M1 part de la commande comme les autres styles : petit elan vers l'avant, plus de
    -- gel, coup predit chez le joueur local, corps qui suit la camera, course rapide. 0 = les poings d'avant (relu a
    -- chaque coup, sans redemarrage).
    toshi_poings_nouveau       = { 1,    "combat", "Poings : nouveau systeme (elan, prediction, rotation ; 0 = poings d'avant)", 0, 1, 1 },
    -- En combat (et jusqu a 60 s apres le dernier coup), le joueur ne retire ni n'echange ce
    -- qu'il porte (ark_inventory, ArkInventory.RefusRetraitEnCombat). Relu a chaque geste.
    equipement_verrou_combat   = { 1,    "combat", "Equipement verrouille en combat : 1 = actif, 0 = desactive", 0, 1, 1 },
    -- Duree du verrou apres le dernier coup donne ou recu (18/11/2026, Toshi : 1 minute).
    -- Independante des 25 s du mode combat, qui pilotent aussi la course et les regens.
    equipement_verrou_duree    = { 60,   "combat", "Equipement verrouille : secondes apres le dernier coup", 0, 300, 5 },
    melee_hull                 = { 10,   "melee", "Taille du hull de detection (hitbox)",        5,   30,   1 },
    melee_max_attack_delay     = { 0.45, "melee", "Delai max entre 2 attaques (secondes)",       0.2, 1.0,  0.05 },
    m3_dégâts                  = { 60,   "melee", "Dégâts M3 (uppercut)",                        1,   200,  1 },
    m3_durée_stun              = { 1.0,  "melee", "Durée du stun M3 (secondes)",                 0.5, 5.0,  0.1 },
    m3_force_projection        = { 300,  "melee", "Force de projection M3",                      100, 1000, 50 },
    m3_cooldown                = { 1.5,  "melee", "Cooldown M3 (secondes)",                      0.5, 5.0,  0.1 },

    -- Impact / feedback des coups (hitstun, recul, screenshake)
    melee_hitstun_light        = { 0.22, "melee", "Hitstun coup leger (sec)",                    0.05, 1.0,  0.01 },
    melee_hitstun_heavy        = { 0.40, "melee", "Hitstun coup lourd / finisher (sec)",         0.05, 1.5,  0.05 },
    melee_hitstun_decay_window = { 1.2,  "melee", "Fenetre de cumul avant degression (sec)",     0.3,  4.0,  0.1 },
    melee_hitstun_max_stacks   = { 6,    "melee", "Coups avant hitstun minimal",                 2,    20,   1 },
    melee_hitstun_min          = { 0.08, "melee", "Hitstun minimal apres degression (sec)",      0.02, 0.5,  0.01 },
    melee_recoil_horiz         = { 160,  "melee", "Recul horizontal par coup",                   0,    600,  10 },
    melee_recoil_up            = { 45,   "melee", "Recul vertical par coup",                     0,    250,  5 },
    melee_recoil_heavy_mult    = { 2.2,  "melee", "Multiplicateur recul coup lourd",             1.0,  5.0,  0.1 },
    melee_recoil_stack_scale   = { 0.22, "melee", "Recul: +ratio par coup enchaine",             0.0,  1.0,  0.02 },
    melee_recoil_stack_max     = { 2.2,  "melee", "Recul: multiplicateur max via combo",         1.0,  4.0,  0.1 },
    melee_shake_amp            = { 2.4,  "melee", "Amplitude screenshake victime",               0,    10,   0.1 },
    melee_shake_heavy_mult     = { 2.0,  "melee", "Multiplicateur screenshake coup lourd",       1.0,  5.0,  0.1 },
    melee_shake_stack_scale    = { 0.25, "melee", "Screenshake: +ratio par coup enchaine",       0.0,  1.0,  0.02 },
    melee_shake_stack_max      = { 2.5,  "melee", "Screenshake: multiplicateur max via combo",   1.0,  4.0,  0.1 },
    melee_shake_attacker_mult  = { 0.4,  "melee", "Screenshake attaquant (ratio victime)",       0,    1.0,  0.05 },
    melee_react_heavy_stacks   = { 3,    "melee", "Coups enchaines avant l'anim de hit lourde",  2,    10,   1 },

    -- 22/11/2026 : kenjutsu_parry_* (jamais lues) et parade_* (parade de melee, retiree) sont retirees : une seule
    -- garde, la parade parfaite d'ark_toshi (onglet Combat Kenjutsu / Taijutsu expert).

    -- 08/12/2026 : lue par sh_ark_cc.lua et sh_stun.lua (avant : 70 en dur). Branchee sur decision de Slayn
    -- (« il vaut mieux suivre le panel ») ; 70 sans reglage. N'affecte pas le budget anti-chaine (stunres_*).
    cc_tenacity_cap            = { 70,   "cc", "Tenacite maximale (% de reduction de duree des CC)",         0,   95,   5 },
    cc_stun_min_duration       = { 0.1,  "cc", "Duree minimale d'un stun (secondes)",              0.05, 1.0, 0.05 },
    -- 27/11/2026 : le dragon de bois tient sa proie jusqu'au bout. 1 = retour a l'epreuve « Ecarter les machoires »
    -- (ent_mokuton_dragon, relu a chaque prise, sans redemarrage).
    mokuton_dragon_qte         = { 0,    "cc", "Dragon de bois : 1 = la proie peut se debattre (QTE), 0 = prise tenue jusqu'au bout", 0, 1, 1 },

    -- ── STUNS : LIMITE DE CHAINE ET IMMUNITE ────────────────────────────────
    --
    -- Repond a l'enchainement d'etourdissements : passe le budget, la cible
    -- devient intouchable un moment. S'applique a TOUS les chemins de stun du
    -- serveur (ARK_CC, PLAYER:Ark_Stun, et les techniques qui posent IsStunned
    -- a la main). Ne touche ni aux ralentissements ni aux silences.
    stunres_actif              = { 1,    "stunres", "ACTIVER la limite de stun et l'immunite (0 = desactive)", 0, 1, 1 },
    stunres_budget             = { 4.0,  "stunres", "LIMITE — secondes de stun encaissables avant immunite",    0.5, 20, 0.5 },
    stunres_immunite           = { 5.0,  "stunres", "IMMUNITE — secondes intouchable une fois la limite atteinte", 0.5, 30, 0.5 },
    stunres_fenetre            = { 8.0,  "stunres", "REPOS — secondes sans stun avant que la limite se recharge", 1, 60, 0.5 },

    -- Mode ermite : detection senjutsu (lueurs a travers les murs). La portee
    -- se regle par niveau dans « mode_ermite_vision_range_lv<n> ».
    ermite_sens_actif          = { 1,    "dojutsu_vision", "Mode Ermite : detection senjutsu active (0 = coupee)", 0, 1, 1 },

    -- ── XP D'ACTIVITE (ark_core/levels/sv_xp_activite.lua) ─────────────────
    --
    -- La recolte et les metiers rapportent un peu d'XP de personnage, sous un
    -- plafond par compte et par jour. Reperes : la presence rapporte ~1 800 XP
    -- par heure ; le plafond par defaut en vaut ~40 minutes. Les missions du
    -- bureau ont leur propre XP (onglet Missions) et ne passent pas par ici.
    xpact_actif                = { 1,    "xp_activite", "ACTIVER l'XP de farm et de metier (0 = desactive)",          0, 1, 1 },
    xpact_plafond_jour         = { 1200, "xp_activite", "PLAFOND — XP de farm et de fabrication par compte et par jour", 0, 10000, 50 },
    xpact_recolte              = { 4,    "xp_activite", "XP par ressource ramassee sur un point de recolte",          0, 100, 1 },
    xpact_fabrication          = { 10,   "xp_activite", "XP par fabrication reussie (atelier, forge, alchimie)",      0, 500, 1 },
    xpact_niveau_metier        = { 100,  "xp_activite", "XP par niveau de metier gagne (hors plafond)",               0, 2000, 10 },

    aerial_enabled             = { 0,    "aerial", "Combo aerien actif (1=oui, 0=non)",             0,   1,    1 },
    aerial_launch_force        = { 400,  "aerial", "Force de lancement vertical (leger)",          150, 1200, 25 },
    aerial_slam_force          = { 1300, "aerial", "Force du slam vers le sol",                    400, 3000, 50 },
    aerial_max_hits            = { 4,    "aerial", "Nombre max de hits en l'air",                  1,   10,   1 },
    aerial_slam_damage_mult    = { 1.8,  "aerial", "Multiplicateur degats du slam final",          1.0, 5.0,  0.1 },
    aerial_hit_damage_mult     = { 0.8,  "aerial", "Multiplicateur degats par hit aerien",         0.1, 2.0,  0.05 },
    aerial_window              = { 1.5,  "aerial", "Duree max du combo aerien (secondes)",         0.5, 8.0,  0.25 },

    style_taijutsu_dmg_bonus   = { 0.15, "style", "Taijutsu: bonus degats physiques (%)",          0.0, 0.50, 0.01 },
    style_taijutsu_speed_bonus = { 0.10, "style", "Taijutsu: bonus vitesse (%)",                   0.0, 0.30, 0.01 },
    -- Foulees du nouveau combat et du kenjutsu classique (16/11/2026) : au-dela de la cadence max, le corps va plus
    -- vite que ses jambes (moins visible qu'un moulinet) ; au-dela de la vitesse de course rapide, l'animation de la
    -- course de chakra du serveur prend le relais (une lame, taijutsu expert).
    toshi_cadence_max          = { 1.4,  "style", "Foulees : cadence max (x la vitesse de l'animation)",  1.0, 3.0, 0.05 },
    toshi_course_rapide        = { 440,  "style", "Foulees : vitesse (u/s) de passage a la course rapide du serveur", 250, 2000, 10 },
    style_ninjutsu_chakra_red  = { 0.15, "style", "Ninjutsu: reduction cout chakra (%)",           0.0, 0.50, 0.01 },
    style_ninjutsu_jutsu_dmg   = { 0.10, "style", "Ninjutsu: bonus degats jutsu (%)",              0.0, 0.50, 0.01 },
    style_kenjutsu_atk_speed   = { 0.15, "style", "Kenjutsu: bonus vitesse attaque (%)",           0.0, 0.50, 0.01 },
    style_kenjutsu_crit_chance = { 0.10, "style", "Kenjutsu: chance de critique (%)",               0.0, 0.50, 0.01 },

    tunnel_grace_hits          = { 2,    "tunnel", "Hits avant activation anti-tunnel",             1,   10,   1 },
    tunnel_hull_increase       = { 1.5,  "tunnel", "Multiplicateur hull anti-tunnel",               1.0, 3.0,  0.1 },
    tunnel_grace_reset         = { 1.5,  "tunnel", "Reset apres X sec sans hit",                    0.5, 5.0,  0.5 },

    channel_move_speed_mult    = { 0.3,  "channel", "Vitesse pendant canalisation (%)",             0.0, 1.0,  0.05 },

    grade_mult_base            = { 1.0,  "grade", "Multiplicateur de base pour genin",              0.5, 2.0,  0.1 },
    -- 17/12/2026 : la voie de l'expert ferme les natures de chakra (sv_voies.lua), les pupilles d'un autre clan,
    -- les autres arts et certains parchemins. Relu a chaque demande. Personne ne perd ce qu'il a deja.
    voies_sans_pupille_greffee = { 1,    "grade", "Voies de l'expert : ni greffe ni don d'une pupille d'un autre clan (0 = comme avant, 1 = oui)", 0, 1, 1 },
    voies_art_impose           = { 1,    "grade", "Voies de l'expert : le Taijutsuka prend le Taijutsu, le Kenjutsuka le Kenjutsu (0 = comme avant, 1 = oui)", 0, 1, 1 },
    voies_parchemins           = { 1,    "grade", "Voies de l'expert : parchemins limites a ceux de la voie (0 = comme avant, 1 = oui)", 0, 1, 1 },
    kenjutsuka_sans_nature     = { 1,    "grade", "Kenjutsuka (voie de l'expert) : ne peut plus apprendre de nature (0 = comme avant, 1 = oui)", 0, 1, 1 },
    taijutsuka_sans_nature     = { 1,    "grade", "Taijutsuka (voie de l'expert) : ne peut plus apprendre de nature (0 = comme avant, 1 = oui sauf Hyuga, 2 = Hyuga compris)", 0, 2, 1 },
    grade_mult_per_rank        = { 0.15, "grade", "Bonus par rang de grade",                        0.0, 0.50, 0.01 },

    -- Potions portees sur soi (sac + equipement + main ; coffres et banque non
    -- comptes). Soin et chakra s'additionnent dans chaque palier. Lu par la
    -- porte unique ark_inventory/core/sh_inventory_potions.lua. L'onglet
    -- « alchimie » est pose par ark_craft (sv_craft_alchimie_balance.lua).
    potions_max_mineures       = { 10,   "alchimie", "Potions MINEURES portees au maximum (soin + chakra, 0 = pas de limite)",      0, 100, 1 },
    potions_max_superieures    = { 10,   "alchimie", "Potions SUPERIEURES portees au maximum (soin + chakra, 0 = pas de limite)",   0, 100, 1 },

    -- Terrain d'entrainement : `kill` remet a neuf (ark_training_zone/sv_core.lua). Les coups donnes sur un terrain ne comptent pas.
    terrain_kill_apres_combat  = { 30,   "combat", "Terrain d'entraînement — Attente de la remise a neuf (kill) apres un coup echange hors du terrain (sec)", 0, 300, 5 },
    terrain_kill_delai         = { 10,   "combat", "Terrain d'entraînement — Delai entre deux remises a neuf (kill, sec)", 0, 120, 1 },

    -- Anti-NLR (systeme) : bulle grise a la mort qui bloque le mode combat.
    nlr_duration               = { 600,  "nlr", "Anti-NLR — Duree zone (sec)",  0,   3600, 10 },
    nlr_radius                 = { 500,  "nlr", "Anti-NLR — Rayon zone (u)",     100, 15000, 25 },
}

--- Double saut et course de chakra permis pour ce joueur : en mode combat, porte celeste ouverte, ou partout si
--- deplacements_hors_combat vaut 1 (22/11/2026). Lu cote client et cote serveur (valeur synchronisee).
function ARK_DeplacementsLibres(ply)
    if not IsValid(ply) then return false end
    if ply:GetNWBool("InCombatMode", false) or ply.Gate_Active then return true end
    return (tonumber(ARK_E("deplacements_hors_combat")) or 1) ~= 0
end

function ARK_E(key)
    if ARK_EQ.Values[key] ~= nil then
        return ARK_EQ.Values[key]
    end
    local def = ARK_EQ.Definitions[key]
    if def then return def[1] end
    return nil
end

_G.E = ARK_E

function ARK_EQ.GetDefault(key)
    local def = ARK_EQ.Definitions[key]
    return def and def[1] or nil
end

function ARK_EQ.GetAllKeys()
    local keys = {}
    for k, _ in pairs(ARK_EQ.Definitions) do
        keys[#keys + 1] = k
    end
    table.sort(keys)
    return keys
end

function ARK_EQ.GetKeysByCategory(catId)
    local keys = {}
    for k, def in pairs(ARK_EQ.Definitions) do
        if def[2] == catId then
            keys[#keys + 1] = k
        end
    end
    table.sort(keys)
    return keys
end

function ARK_EQ.Reset(key)
    ARK_EQ.Values[key] = nil
end

function ARK_EQ.ResetAll()
    ARK_EQ.Values = {}
end

ARK_EQ._TechRefs = ARK_EQ._TechRefs or {}

local STAT_LABELS = {
    -- Vol d'apparence (refonte du 10/12/2026) : la prise du visage, a part de la transformation
    vol_stock = "Vol d'apparence : nombre de visages gardes (5 au plus)",
    vol_portee_main = "Vol d'apparence : distance pour toucher quelqu'un (u, deux joueurs colles = 32)",
    vol_recharge_prise = "Vol d'apparence : recharge apres avoir touche quelqu'un (sec)",
    -- Shakuton : Kajosatsu (shakuton_4, rang A, refait le 28/11/2026)
    kajo_elan = "Kajosatsu : elan avant la ruee, les spheres jaillissent (sec)",
    kajo_ruee_distance = "Kajosatsu : longueur de la ruee (u)",
    kajo_ruee_vitesse = "Kajosatsu : vitesse de la ruee (u/s)",
    kajo_ruee_rayon = "Kajosatsu : distance a laquelle la ruee saisit une cible (u)",
    kajo_etreinte_duree = "Kajosatsu : duree de l'etreinte, cible etourdie (sec)",
    kajo_etreinte_tic = "Kajosatsu : intervalle des degats pendant l'etreinte (sec)",
    kajo_degats_tic = "Kajosatsu : degats par tic pendant l'etreinte (+2 marques par tic)",
    kajo_explosion_degats = "Kajosatsu : degats de l'explosion sur la cible",
    kajo_explosion_rayon = "Kajosatsu : rayon de l'explosion (u)",
    kajo_zone_part = "Kajosatsu : part des degats pour ceux autour de l'explosion (1 = autant que la cible)",
    kajo_marques_cible = "Kajosatsu : marques de secheresse posees sur la cible a l'explosion",
    kajo_marques_zone = "Kajosatsu : marques de secheresse posees autour a l'explosion",
    kajo_rate_rayon = "Kajosatsu : rayon de la petite explosion d'une ruee ratee (u)",
    kajo_rate_part = "Kajosatsu : degats d'une ruee ratee (part des degats de l'explosion)",
    kajo_rate_recharge = "Kajosatsu : part de la recharge gardee apres une ruee ratee (0,5 = moitie rendue)",
    kajo_bonus_mode = "Kajosatsu : bonus de l'explosion si le Mode Shakuton est actif (0,25 = +25 %)",
    -- Hyuga : Tigre du Zenith (sub_hyuga_tigre_zenith, rang S, 29/11/2026)
    zenith_portee = "Tigre du Zenith : portee de la visee, a l'horizontale depuis le lanceur en l'air (u)",
    zenith_visee = "Tigre du Zenith : duree de la visee en l'air avant que le tigre parte seul (sec)",
    zenith_degats = "Tigre du Zenith : degats de l'impact (pleins dans le rayon plein)",
    zenith_rayon = "Tigre du Zenith : rayon de l'impact autour du point vise (u)",
    zenith_rayon_plein = "Tigre du Zenith : rayon ou les degats sont pleins (u) ; au-dela ils baissent jusqu'au bord",
    zenith_part_bord = "Tigre du Zenith : part des degats au bord de la zone (0,6 = 60 %)",
    zenith_stun = "Tigre du Zenith : etourdissement a l'impact (sec)",
    zenith_recul = "Tigre du Zenith : force du recul a l'impact",
    zenith_bonus_jumeaux = "Tigre du Zenith : bonus de l'impact si les Lions Jumeaux sont actifs (0,3 = +30 %)",
    zenith_tourbillon_duree = "Tigre du Zenith : duree du tourbillon blanc apres l'impact (sec)",
    zenith_tourbillon_rayon = "Tigre du Zenith : rayon du tourbillon blanc au point d'impact (u)",
    zenith_tourbillon_tic = "Tigre du Zenith : intervalle des degats du tourbillon (sec)",
    zenith_tourbillon_degats = "Tigre du Zenith : degats par tic du tourbillon",
    zenith_tourbillon_ralenti = "Tigre du Zenith : ralentissement dans le tourbillon (fraction, 0,2 = -20 %)",
    zenith_rate_recharge = "Tigre du Zenith : part de la recharge gardee si l'appel est interrompu (0,5 = moitie rendue)",
    -- Inuzuka : Contrainte Infinie (sub_inuzuka_contrainte_infinie, technique perso, 02/12/2026)
    ci_duree = "Contrainte Infinie : duree de la forme de loup-garou, apres la transformation (sec)",
    ci_vitesse = "Contrainte Infinie : bonus de vitesse de deplacement en forme (0,15 = +15 %)",
    ci_anti_cc = "Contrainte Infinie : 1 = insensible aux controles toute la forme (prend les degats, pas l'etourdissement) ; 0 = seulement pendant la transformation et la predation",
    ci_m1_degats = "Contrainte Infinie : degats de chaque coup de griffe (clic gauche)",
    ci_m1_cadence = "Contrainte Infinie : delai minimal entre deux coups de griffe (sec)",
    ci_m1_portee = "Contrainte Infinie : portee des griffes devant le loup (u)",
    ci_vol_m1 = "Contrainte Infinie : vol de vie des griffes au-dessus de 50 % de vie (0,25 = 25 % des degats infliges)",
    ci_vol_m1_mi = "Contrainte Infinie : vol de vie des griffes entre 25 et 50 % de vie (passif Instinct du predateur)",
    ci_vol_m1_bas = "Contrainte Infinie : vol de vie des griffes sous 25 % de vie (passif Instinct du predateur)",
    ci_bond_recharge = "Contrainte Infinie : recharge de la Predation infinie (le bond), dans la forme (sec)",
    ci_bond_portee = "Contrainte Infinie : portee du bond (u)",
    ci_impact_degats = "Contrainte Infinie : degats a l'impact du bond (cible plaquee)",
    ci_tics = "Contrainte Infinie : nombre de griffures et morsures pendant la prise",
    ci_tic_degats = "Contrainte Infinie : degats de chaque griffure ou morsure de la prise",
    ci_prise_duree = "Contrainte Infinie : duree de l'immobilisation de la cible plaquee au sol (sec)",
    ci_vol_bond = "Contrainte Infinie : vol de vie de la predation (1 = 100 % des degats infliges)",
    ci_bond_soin_rate = "Contrainte Infinie : soin du loup si le bond ne touche personne (PV, 0 = aucun)",
    -- Cornix, l'essaim guerisseur (sub_medic_cornix_essaim, technique perso, 18/12/2026)
    cx_soin = "Cornix : PV rendus a chaque porteur d'un corbeau, par seconde",
    cx_porteurs = "Cornix : allies qui portent un corbeau en meme temps (le lanceur a le sien en plus)",
    cx_rayon = "Cornix : rayon ou l'essaim cherche les blesses autour du lanceur (u)",
    cx_laisse = "Cornix : distance au lanceur au-dela de laquelle un porteur perd son corbeau (u)",
    cx_tic = "Cornix : intervalle entre deux soins (sec)",
    cx_seuil_envol = "Cornix : coup recu (part des PV max, 0,15 = 15 %) qui fait s'envoler le corbeau du porteur",
    cx_envol_duree = "Cornix : duree pendant laquelle le corbeau s'envole apres ce coup, sans soin (sec)",
    cx_purge = "Cornix : 1 = le corbeau defait les ralentissements de l'allie en se posant ; 0 = non",
    -- Zone Papillon, le jardin de soin (sub_zone_papillon, technique perso, 22/12/2026)
    zp_soin = "Zone Papillon : PV rendus a chaque allie du jardin, par seconde",
    zp_chakra = "Zone Papillon : chakra rendu a chaque allie du jardin, par seconde",
    zp_vitesse = "Zone Papillon : vitesse des allies dans le jardin (1,12 = +12 %, 1 = aucun bonus)",
    zp_poison = "Zone Papillon : degats du poison des papillons, par seconde",
    zp_poison_duree = "Zone Papillon : duree du poison apres la derniere piqure (sec)",
    zp_ralenti = "Zone Papillon : vitesse des ennemis dans les ronces (0,75 = -25 %, 1 = aucun ralentissement)",
    zp_butinage = "Zone Papillon : soin en plus par ennemi empoisonne (0,1 = +10 %, 0 = eteint)",
    zp_butinage_max = "Zone Papillon : nombre d'ennemis empoisonnes comptes pour ce bonus",
    -- Jugement de Sable (sub_jugement_sable, technique perso, 25/12/2026)
    js_impact = "Jugement de Sable : degats des colonnes, a l'impact",
    js_explosion = "Jugement de Sable : degats de l'explosion",
    js_plafond = "Jugement de Sable : degats au plus sur une meme cible pour tout le lancer (impact + explosion)",
    js_part_explosion = "Jugement de Sable : part de la zone couverte par l'explosion (0,75 = 75 % du rayon)",
    js_annonce = "Jugement de Sable : temps pour fuir entre la zone marquee au sol et l'impact (sec)",
    js_compression = "Jugement de Sable : temps pour fuir entre l'impact et l'explosion (sec)",
    js_projection = "Jugement de Sable : force de la projection de l'explosion (0 = aucune)",
    -- Transformation nuee papillon (sub_nuee_papillon, technique perso, 25/12/2026)
    np_vitesse = "Nuee papillon : vitesse de vol (u/s, 40 u = 1 m ; 560 = 14 m/s)",
    -- Heritage Ermite Singe (rework d'Enma, 29/11/2026)
    singe_bonus_physique = "Mode Ermite Singe : bonus de degats physiques (0,15 = +15 %)",
    singe_bonus_jutsu = "Mode Ermite Singe : bonus de degats jutsu (0,10 = +10 %)",
    singe_esquive = "Mode Ermite Singe : chance d'esquive (0,10 = 10 %)",
    singe_soins_recus = "Mode Ermite Singe : soins recus renforces (idee b, 0,15 = +15 %)",
    singe_regen = "Mode Ermite Singe : soins periodiques, PV/s (idee a ; 0 = coupee ; demande : 10/11/12/16/20)",
    singe_regen_duree = "Mode Ermite Singe : duree des soins periodiques dans chaque cycle (sec)",
    singe_regen_cycle = "Mode Ermite Singe : longueur d'un cycle de soins periodiques (sec)",
    enma_pv = "Enma : PV de l'invocation",
    enma_duree = "Enma : duree de l'invocation (sec ; arretee pendant la barriere)",
    enma_coup_1 = "Enma : degats du 1er coup du combo",
    enma_coup_2 = "Enma : degats du 2e coup du combo",
    enma_coup_3 = "Enma : degats du 3e coup du combo",
    enma_intervalle = "Enma : intervalle entre deux coups (sec)",
    enma_barriere_rayon = "Enma : rayon de la barriere Kongo Roheki (u)",
    singe_ench_degats = "Enchainement du Singe : degats totaux des sept coups",
    singe_ench_etourdissement = "Enchainement du Singe : etourdissement de l'ecrasement au sol (sec ; 0 = aucun)",
    singe_ench_portee = "Enchainement du Singe : longueur max de la ruee droit devant (u)",
    singe_ench_rate_recharge = "Enchainement du Singe : part de la recharge gardee si le 1er coup rate (0,15 = 15 %)",
    singe_ench_rate_chakra = "Enchainement du Singe : part du chakra rendue si le 1er coup rate (0,5 = moitie)",
    -- Katon : Dragon de Feu (sub_katon_ryu) : l'impact au sol (le tourbillon : attraction_force plus bas)
    impact_rayon = "Dragon : rayon de l'impact au sol, ou tout le monde est touche et etourdi (u, 0 = la cible seule)",
    impact_degats_zone = "Dragon : part des degats pour ceux autour de l'impact (1 = autant que la cible)",
    -- Pression de chakra (sub_aura_rp) : l'aura RP, un style par clan
    aura_duree = "Pression de chakra : duree de l'aura si personne ne la retire (sec)",
    -- Genjutsu (sub_genjutsu) : l'illusion RP, une vision par clan
    genjutsu_duree = "Genjutsu : duree maximale de l'illusion si personne ne la leve (sec)",
    genjutsu_rupture = "Genjutsu : distance entre le lanceur et sa cible au-dela de laquelle l'illusion se leve (u)",
    -- Genjutsu : Mirage du Dieu Solaire (sub_mirage_solaire, technique reservee de Mangetsu Hinode)
    mirage_duree = "Mirage solaire : duree de l'illusion, cible etourdie (sec)",
    chaleur_degats = "Mirage solaire : degats de la chaleur au reveil",
    vertige_duree = "Mirage solaire : duree de la desorientation apres le reveil (sec)",
    vertige_ralenti = "Mirage solaire : ralentissement pendant la desorientation (fraction, 0,2 = -20 %)",
    vertige_derive_marche = "Mirage solaire : la marche part de travers, angle maximal (degres)",
    vertige_derive_visee = "Mirage solaire : la visee derive pendant la desorientation (degres par seconde)",
    mirages = "Mirage solaire : nombre de mirages du lanceur autour de la cible (en plus du vrai)",
    cone = "Cone de visee pour designer la cible (demi-angle, degres)",
    -- Hijutsu Aburame : Calvaire des Kikaichu (genjutsu)
    illusion_duree = "Calvaire : duree de l'illusion, cible etourdie (sec)",
    illusion_degats = "Calvaire : degats au reveil",
    reveil_etourdi = "Calvaire : etourdissement apres l'illusion, tete qui tourne (sec, 0 = aucun)",
    illusion_ralenti = "Calvaire : ralentissement au reveil (fraction)",
    illusion_ralenti_duree = "Calvaire : duree du ralentissement au reveil (sec)",
    -- Fuinjutsu : Makai Jujutsu (sphere des bandelettes maudites, 18/12/2026)
    makai_duree = "Makai : duree de la sphere fermee (sec)",
    makai_necrose_min = "Makai : necrose au debut, degats par seconde aux ennemis enfermes",
    makai_necrose_max = "Makai : necrose a la fin, degats par seconde (monte du debut a la fin)",
    makai_antisoin = "Makai : soins recus en moins par les ennemis enfermes (0,5 = -50 %)",
    makai_rayon_min = "Makai : rayon de la sphere au relache immediat (unites, 40 = 1 m)",
    makai_rayon_max = "Makai : rayon de la sphere a pleine charge (unites, 40 = 1 m)",
    makai_charge_max = "Makai : temps pour la pleine charge, clic droit tenu (sec)",
    makai_chakra_seconde = "Makai : chakra paye pour la 1re seconde de charge (s'ajoute au cout de base)",
    makai_chakra_hausse = "Makai : hausse du prix de chaque seconde suivante (0,4 = +40 % par seconde)",
    gedo_rp_duree = "Gedō, le Surgissement : secondes où la statue reste dressée après son cri, avant de rentrer sous terre",
    makai_etourdi_eclat = "Makai : le lanceur etourdi plus longtemps que ceci, la sphere eclate (sec)",
    -- Miroir du Souverain (artefact) : garde, poussee, pierres, Couronne Imperiale (dome) et Sable Reflechi (vague)
    degainer_duree = "Degainer : temps pour qu'il se forme dans la main avant de pouvoir s'en servir (sec)",
    resistance_main = "Resistance : part des degats retiree tant que le bouclier est sorti (fraction, 0,15 = -15 %)",
    garde_suivi_portee = "Garde : rayon dans lequel le front suit l'adversaire le plus proche (u, 0 = jamais)",
    garde_suivi_vitesse = "Garde : vitesse a laquelle le front tourne vers l'adversaire (degres par seconde)",
    dome_pv_part = "Couronne : reserve en plus, en part des PV max du porteur (fraction)",
    garde_max = "Garde : jauge maximale",
    garde_cout_coup = "Garde : jauge perdue par coup de corps a corps pare",
    garde_cout_technique = "Garde : jauge perdue par technique paree (base)",
    garde_cout_par_degat = "Garde : jauge perdue en plus par point de degat d'une technique",
    garde_regen = "Garde : jauge rendue par seconde, garde baissee",
    garde_delai = "Garde : secondes sans coup avant que la jauge remonte",
    garde_brisee = "Garde : etourdissement quand elle se brise (sec)",
    garde_angle = "Garde : demi-angle du front protege (degres)",
    garde_ralenti = "Garde : vitesse de deplacement en garde (fraction)",
    garde_limite = "Garde : secondes tenues au plus, jauge pleine (0 = tant que le clic droit est tenu) (Chastiefol)",
    garde_fenetre_attaque = "Garde : un meme attaquant ne vide la jauge qu'une fois par tant de secondes (Chastiefol)",
    -- Pilon de poulet : la bouchee (clic droit) et ce qu'elle fait a la silhouette
    bouchee_delai = "Bouchee : secondes entre deux bouchees",
    bouchee_duree = "Bouchee : duree du geste (sec)",
    bouchee_morsure = "Bouchee : instant de la morsure dans le geste, son et gonflement (sec)",
    bouchee_anim_debut = "Bouchee : point d'entree dans l'emote « Manger une brochette » (0 a 1)",
    bouchee_anim_vitesse = "Bouchee : vitesse de lecture de l'emote",
    bouchee_penche_y = "Bouchee : inclinaison du pilon vers la bouche, autour de la paume (degres)",
    bouchee_penche_x = "Bouchee : inclinaison du pilon vers la bouche, autour des doigts (degres)",
    ventre_par_bouchee = "Bouchee : crans de ventre gagnes par bouchee (sur 10)",
    corpulence_toutes = "Bouchee : un cran de corpulence toutes les N bouchees",
    plafond_silhouette = "Bouchee : ventre et corpulence au plus (crans, 10 = le maximum du createur)",
    deglutition_toutes = "Bouchee : son de deglutition une bouchee sur N",
    repos_hauteur = "Repos (Chastiefol) : hauteur de la lance couchee au-dessus du sol (u)",
    parfaite_fenetre = "Parade parfaite : fenetre apres avoir leve la garde (sec)",
    parfaite_recharge = "Parade parfaite : delai avant la suivante (sec)",
    parfaite_etourdi = "Parade parfaite : etourdissement de l'attaquant (sec)",
    parfaite_recul = "Parade parfaite : recul de l'attaquant",
    poussee_degats = "Poussee du bouclier (clic gauche en garde) : degats",
    poussee_portee = "Poussee du bouclier : portee (u)",
    poussee_recul = "Poussee du bouclier : force du recul",
    poussee_cout = "Poussee du bouclier : jauge de garde depensee",
    poussee_recharge = "Poussee du bouclier : delai entre deux (sec)",
    pierres_charge = "Pierres : coups pares ou techniques lancees pour les remplir",
    charge_parade_delai = "Pierres : au plus une par coup pare toutes les tant de secondes",
    dome_pv = "Couronne : reserve fixe de degats que le dome encaisse avant de ceder",
    dome_duree = "Couronne : duree du dome s'il n'est pas brise (sec)",
    dome_rayon = "Couronne : rayon du dome (u) ; en sortir rompt la protection",
    dome_recharge = "Couronne : recharge du dome (sec)",
    montee_dome = "Couronne : temps de montee du dome (sec, visuel)",
    repousse = "Couronne : force qui chasse ceux qui etaient sous le dome",
    repousse_haut = "Couronne : soulevement de ceux qui sont chasses",
    vague_degats = "Sable Reflechi : degats de la vague",
    vague_portee = "Sable Reflechi : portee de la vague (u)",
    vague_angle = "Sable Reflechi : demi-angle du cone (degres)",
    vague_recul = "Sable Reflechi : force du recul",
    vague_recul_haut = "Sable Reflechi : soulevement du recul",
    vague_delai = "Sable Reflechi : delai entre le geste et l'impact (sec)",
    garde_brisee_immobile = "Garde brisee : temps cloue sur place (sec, au plus l'etourdissement)",
    garde_reprise = "Garde brisee : jauge a retrouver avant de pouvoir la relever",
    parfaite_recul_haut = "Parade parfaite : soulevement de l'attaquant",
    parfaite_distance = "Parade parfaite : distance max de l'attaquant repousse et etourdi (u)",
    poussee_recul_haut = "Poussee du bouclier : soulevement du recul",
    poussee_etourdi = "Poussee du bouclier : etourdissement des cibles (sec)",
    poussee_delai = "Poussee du bouclier : delai entre le clic et le coup (sec)",
    dome_marge = "Couronne : marge au-dela du rayon avant que le porteur soit dehors (u)",
    repousse_marge = "Couronne : marge au-dela du rayon pour chasser ceux qui sont dessous (u)",
    vague_contact = "Sable Reflechi : distance sous laquelle la vague touche tout autour, hors cone (u)",
    vague_recul_perte = "Sable Reflechi : part du recul perdue au bout de la portee (fraction)",
    attraction_force = "Tourbillon : vitesse d'attraction vers le centre (u/s)",
    anti_cc = "Immunite CC+slow au cast (sec, 0=off)",
    chakra_cost_pct = "Cout Chakra en % du chakra max (0 = valeur directe)",
    -- Piece d'Avarice : pile ou face (clic gauche) et piece lancee (clic droit)
    lancer_leve = "Pile ou face : la main monte avant la pichenette (sec)",
    lancer_duree = "Pile ou face : vol de la piece, du pouce a la paume (sec)",
    lancer_hauteur = "Pile ou face : hauteur du vol au-dessus de la main (u)",
    lancer_tours = "Pile ou face : tours en l'air (un pile y ajoute un demi-tour)",
    lancer_montre = "Pile ou face : le resultat reste visible dans la paume (sec)",
    lancer_delai = "Pile ou face : delai entre deux lancers (sec)",
    jete_lacher = "Piece lancee : instant ou elle quitte la main dans le geste (sec)",
    jete_vitesse = "Piece lancee : vitesse moyenne, le temps de vol en decoule (u/s)",
    jete_portee = "Piece lancee : portee de visee (u)",
    jete_delai = "Piece lancee : delai entre deux lancers (sec)",
    jete_max = "Piece lancee : pieces au sol par joueur au plus (la plus ancienne disparait)",
    jete_duree = "Piece lancee : duree au sol avant de disparaitre (sec)",
    attrape_rayon = "Piece lancee : la cible l'attrape a cette distance de son torse (u)",
    ramasser_portee = "Piece lancee : distance pour la ramasser avec E (u)",
    -- Shuriken Fuma : teleport declenche par l'impact
    auto_teleport        = "Teleport auto a l'impact (1=oui, 0=E manuel)",
    auto_teleport_damage = "Teleport auto : applique teleport_damage (1=oui, 0=non)",
    auto_teleport_retry  = "Teleport auto : delai entre 2 essais (sec, 0=un seul)",
    teleport_clearance_radius = "Rayon de recherche d'une place a l'arrivee (HU, 0=exact)",
    -- Etranglement filaire : demi-cote de la boite qui cherche la victime le
    -- long de la visee (plus large = visee moins exigeante). Sans libelle, le
    -- panel affichait la cle brute.
    grip_width = "Largeur de la prise (u, tolerance de visee)",
    -- Jugement Fulgurant : chance d'esquive et cadence de riposte
    dodge_chance     = "Chance d'esquive (%, 100=toujours)",
    counter_interval = "Riposte : delai mini entre 2 contres (sec, 0=chaque coup)",
    -- Stats d'equipement sans libelle (le panel affichait la cle brute)
    DAMAGE_AMP = "Degats offensifs (% phys + jutsu)",
    BLEED_AMP  = "Amplification des saignements (%, 100 = x2)",
    SWORD_DAMAGE = "Degats de lame (points, coups d'epee seulement)",
    MAX_WEIGHT = "Charge d'inventaire (kg)",
    -- Taille des effets visuels (tornades Futon : 1 = actuel, instances en anneau)
    fx_scale = "Taille du visuel (1 = normal)",
    -- Ailes de Buken : rayon des flammes a l'impact des boules (le panel
    -- affichait la cle brute, introuvable pour qui cherche « rayon »)
    flame_radius = "Rayon des flammes a l'impact (u)",
    -- Poing d'Os (Kaguya), Morsure de Soin (Uzumaki) : c'est CETTE duree qui
    -- borne la charge ; la cle duration de Poing d'Os n'est lue qu'a defaut
    -- de celle-ci
    duration_no_hit = "Duree max sans toucher (sec)",
    -- Lacher de Poids : degats de melee pur (M1/M2, pas les jutsus taijutsu)
    melee_damage_bonus = "Bonus degats MELEE M1/M2 (fraction, 0.10 = +10%)",
    -- Jikuton Chrono Boost : resistance pendant le mode
    resist_bonus = "Resistance phys+jutsu pendant le mode (fraction, 0.40 = 40%)",
    -- Pics de Cristal (Shoton) : la ligne vit `duration` secondes, ce compteur
    -- borne ce qu'une meme cible peut y prendre.
    max_hits = "Coups max sur une meme cible",
    -- Saignement generique (Instinct Sauvage, Brise tourbillonnante...)
    bleed_tick_damage = "Saignement : degats par tick",
    bleed_tick_rate   = "Saignement : intervalle entre ticks (sec)",
    bleed_duration    = "Saignement : duree totale (sec, 0=off)",
    -- Komyoton (soins a plat)
    ally_heal = "Soin allie (PV fixes)",
    ally_heal_tick = "Soin allie par tick (PV fixes)",
    -- Dilatation Temporelle (bulle Jikuton)
    time_factor = "Vitesse du temps dans la bulle (0.25 = 25%)",
    marks_per_second = "Marques/sec sur les joueurs englues",
    sound_pitch_factor = "Facteur de hauteur des sons dans la bulle",
    projectile_factor = "Vitesse des projectiles dans la bulle (0.10 = 10%)",
    mouse_factor = "Vitesse de la souris du joueur dilate",
    voice_volume_factor = "Volume de la voix du joueur dilate (0.12 = 12%)",
    screen_color = "Saturation de l'ecran du dilate (0 = gris total)",
    screen_blur = "Force des fantomes de mouvement (0-1)",
    menu_slow = "Lenteur d'ouverture des menus du dilate",
    dome_alpha = "Opacite du dome (0-255)",
    clock_scale = "Taille de l'horloge au sol (part du rayon)",
    prop_damping = "Amortissement des objets physiques",
    tick_interval = "Intervalle du tic-tac (sec)",
    tick_volume = "Volume du tic-tac (0-1)",
    cast_interval_min = "Delai mini entre jutsu du dilate (sec)",
    cast_interval_max = "Delai maxi entre jutsu du dilate (sec)",
    -- Bogoss Impact (saut vertical -> pause en l'air -> plongeon au sol)
    required_grade_index = "Grade mini du palier (4=Kakunin 5=Tokubetsu 6=Jonin, 0=aucun)",
    jump_velocity = "Force du saut (u/s)", jump_gravity = "Gravite pendant la montee",
    rise_max_duration = "Garde-fou duree de montee (sec)",
    hover_duration = "Pause en l'air / visee (sec)",
    fall_lead_duration = "Delai debut de chute -> impact (sec)",
    dive_duration = "Duree du plongeon final (sec)",
    descent_gravity = "Gravite pendant la descente lente",
    dive_speed_min = "Vitesse mini du plongeon (u/s)",
    edge_damage_percent = "Bord de la zone : part du recul et de l'etourdissement, et des degats si degats_degressifs = 1",
    degats_degressifs = "Degats qui baissent vers le bord (0 = degats fixes partout, 1 = baisse jusqu'a edge_damage_percent)",
    knockback_power = "Force de projection horizontale",
    knockback_up = "Force de projection verticale",
    -- Sakin : Cercueil d'Or
    hold_duration = "Duree de la prise (sec)", tick_damage = "Degats par tick pendant la prise",
    crush_damage = "Degats de l'ecrasement", side_radius = "Rayon pour prendre les voisins (u)",
    hourglass_duration = "Duree du sablier (sec)", hourglass_radius = "Rayon du cercle protege (u)",
    heal_share = "Soin a la fin : part des degats pris par le sablier", heal_cap = "Soin a la fin : au plus (part des PV max, 0 = sans limite)",
    wave_share = "Vague : part du soin envoyee en degats a l'ennemi (0-2)", wave_cap = "Vague : degats au plus par ennemi",
    debt_rest = "Attente avant un autre sablier (sec)",
    hand_range = "Portee de la main (u)", throw_distance = "Distance du lancer d'un allie (u)", palm_duration = "Temps dans la paume avant qu'elle redescende (sec)",
    flight_speed = "Vitesse de vol (u/s)",
    pin_duration = "Ennemi : duree de l'etreinte (sec)", pin_damage = "Ennemi : degats de l'etreinte",
    guard_time = "Duree de la garde (sec)", march_speed = "Vitesse des soldats (u/s)", soldier_hp = "PV de chaque soldat",
    hit_cap = "Bouclier : degats arretes au plus par coup (le reste passe)", order_range = "Portee des ordres (u)",
    spear_damage = "Lance : degats", spear_interval = "Lance : un coup par soldat toutes les (sec)", spear_cap = "Lance : degats au plus par cible (toute la duree)",
    push_damage = "Garde royale : degats au premier choc",
    obelisk_hp = "Obelisque : PV (chacun porte un quart de la garde)",
    target_cap = "Pyramide : degats au plus par cible (tout compris)",
    king_damage = "Bras du Roi : degats", king_radius = "Bras du Roi : rayon (u)", king_interval = "Bras du Roi : un coup toutes les (sec)",
    king_speed = "Bras du Roi : vitesse de l'ombre sur un marque (u/s)", king_push = "Bras du Roi : poussee",
    sweep_damage = "Revers : degats", sweep_push = "Revers : poussee", sweep_cooldown = "Revers : recharge (sec)",
    mark_duration = "Sceau : duree (sec)", mark_max = "Sceau : ennemis marques en meme temps",
    lance_damage = "Lances du desert : degats", lance_interval = "Lances du desert : sous un marque toutes les (sec)",
    sun_damage = "Soleil final : degats (4 obelisques debout)", sun_speed = "Soleil final : vitesse de poursuite (u/s)",
    stand_duration = "Duree de la construction (sec)", avalanche_damage = "Degats de l'avalanche",
    avalanche_range = "Portee de l'avalanche depuis le pied (u)",
    bury_duration = "Avalanche : temps enseveli (sec)", zone_radius = "Rayon du sable autour du centre (u)",
    ally_resist = "Allies sur le sable : part des degats en moins (0-1)", ally_chakra = "Allies sur le sable : chakra rendu par seconde",
    soldier_damage = "Soldat catapulte : degats", soldier_radius = "Soldat catapulte : rayon de l'impact (u)", soldier_knockback = "Soldat catapulte : recul",
    king_share = "Dette du Roi : part ajoutee a l'ecrasement (0-1)", king_cap = "Dette du Roi : ajout maximal (degats)",
    tomb_range = "Tombeau du Roi : portee de l'avalanche (x)", combo_rest = "Attente entre deux combos (sec)",
    arm_interval = "Un bras de sable toutes les (sec)", arm_damage = "Degats du bras", arm_push = "Bras : recul au sol (u/s)", arm_root = "Bras : temps au sol apres une chute (sec)",
    side_root_duration = "Voisins : duree de la racine (sec)", side_damage = "Voisins : degats de l'eclatement",
    shake_amplitude = "Intensite du screenshake", shake_radius = "Portee du screenshake (u)",
    damage = "Degats", chakra_cost = "Cout Chakra", cooldown = "Cooldown",
    -- Mokuton : Fleur-piege (champignon) + Ronces de Bois
    max_charges = "Charges max (pieges)", recharge_time = "Recharge d'une charge (sec)",
    max_fleurs = "Fleurs posees au plus (0 = sans plafond)",
    trap_duration = "Duree de vie du piege (sec)", arm_delay = "Delai d'armement (sec)",
    trigger_radius = "Rayon de declenchement (u)", aoe_duration = "Duree zone poison (sec)",
    drain_tick = "Drain chakra/tick", slow_percent = "Ralentissement (%)",
    bounce_distance = "Distance de rebond (u)", max_bounces = "Rebonds max",
    ronce_count = "Nombre de ronces", ronce_spacing = "Espacement des ronces (u)",
    ronce_delay = "Delai entre ronces (sec)", ronce_damage = "Degats par ronce",
    bump_radius = "Rayon de propulsion (u)", knockup = "Force de propulsion verticale",
    slow_radius = "Rayon de ralentissement (u)", ronce_duration = "Duree des ronces (sec)",
    rise_height = "Profondeur de depart (u)", rise_speed = "Vitesse de sortie (u/s)",
    rot_speed = "Vitesse de rotation (deg/s)", embed_depth = "Enfoncement final (u)",
    retract_time = "Temps de retractation (sec)", bump_tick = "Intervalle degats+bump (sec)",
    -- Mokuton : Mains de la Foret
    delai_apparition = "Duree des signes avant l'apparition des mains (sec)",
    delai_saisie = "Delai entre les mains sorties et la saisie (sec)",
    -- Vague de la Faux de Yoko et du Shinobu no Kata : le geste du lanceur
    animVitesse = "Vitesse du geste (x)",
    animMini = "Geste visible au moins, avant qu'une course le coupe (sec)",
    -- Mokuton : Golem de Bois (coup special a ronces + combos)
    special_damage = "Degats coup special", hp_regen_percent = "Regen PV/sec (% PV max)",
    -- Eclaireur, passif Sens Aiguises (18/12)
    crit_chance_add = "Chance de critique ajoutee (points)",
    res_pen = "Penetration des resistances (0,20 = 20 %)",
    m2_dmg_mult = "Multi degats M2", m1_delay = "Delai M1 (sec)", m2_delay = "Delai M2 (sec)",
    special_delay = "Delai coup special (sec)", hit_range = "Portee de frappe (u)",
    hit_forward = "Avancee de frappe (u)", ronce_delay_base = "Delai de base des ronces (sec)",
    ronce_delay_step = "Increment delai par ronce (sec)", ronce_radius = "Rayon d'impact des ronces (u)",
    place_cooldown = "CD entre chaque pose de balise (sec)",
    tp_cooldown = "CD entre chaque teleportation (sec)",
    -- Pose au viseur (Rempart de terre, Dragon de roche, Jikuton...)
    cast_range = "Portee au viseur (u)",
    cast_min_range = "Distance de pose mini, devant soi (u)",
    duration = "Durée (sec)", Duration = "Durée (sec)", radius = "Rayon", Radius = "Rayon",
    heal_percent = "Soin (% PV max)", chakra_drain = "Drain Chakra/sec",
    -- `heal` seul est toujours un soin A PLAT dans le projet (Chinoike, classes,
    -- sub-jutsus : ARK_AddHP(ply, cfg.heal)). Sans libelle, le panel affichait la
    -- cle brute et on ne savait pas si c'etait des PV ou un pourcentage.
    heal = "Soin (PV fixes)",
    distance = "Distance (u)", min_distance = "Distance Min (u)",
    move_speed = "Pas de deplacement (u)", silence_after = "Silence apres relache (sec)",
    walk_share = "Vitesse de marche laissee (0 = fige, 1 = marche normale)",
    range = "Portee", knockback = "Knockback", KnockbackForce = "Knockback",
    attackDelay = "Delai entre attaques (sec)",
    sacrifice_percent = "Sacrifice — % de vie max prélevé sur le lanceur",
    heal_multiplier   = "Sacrifice — multiplicateur de soin transmis à la cible (ex. 2 = ×2)",
    cast_time         = "Temps de cast (secondes)",
    ProjectileCount = "Nb Projectiles", ProjectileSpeed = "Vitesse Projectile",
    ProjectileDelay = "Delai Projectile", HitboxScale = "Taille Hitbox",
    MaxDistance = "Distance Max", stun = "Stun", stun_duration = "Stun",
    -- Boule electrique (Raiton) : les boules orbitent autour du lanceur puis
    -- disparaissent. OrbitDuration = le temps qu'on a pour les envoyer.
    OrbitDuration = "Temps pour envoyer les boules (sec)",
    OrbitRadius = "Rayon d'orbite (u)", OrbitHeight = "Hauteur d'orbite (u)",
    OrbitSpeed = "Vitesse de rotation de l'orbite (rad/sec)",
    ThrowLead = "Distance devant le lanceur au depart (u)",
    ThrowSpacing = "Ecart entre deux boules au depart (u)",
    FlightDuration = "Duree de vol max apres le lancer (sec)",
    Lifetime = "Duree de vie (sec)",
    -- Raikō Shōgeki (flèche Raiton) : variantes snake_case de la config sub-jutsu
    stun_radius = "Rayon de stun (u)", projectile_speed = "Vitesse Projectile (u/s)",
    max_distance = "Distance Max (u)",
    torii_duration = "Duree stun / Torii (sec)",
    damage_per_second = "Degats/sec", tick_rate = "Tick Rate",
    stamina_cost = "Cout Stamina", max_marks = "Marques Max",
    chakra_per_second = "Chakra/sec", chakra_recover = "Chakra Recupere",
    hitbox_scale = "Taille Hitbox", projectile_delay = "Delai Projectile",
    hitbox = "Hitbox (rayon, u)",
    hitbox_world = "Rayon de collision avec le decor (u)",
    slow_mult = "Slow (%)", slow_dur = "Duree Slow",
    up_force = "Force Verticale", up_velocity = "Velocite Verticale",
    aoe_radius = "Rayon AoE", dash_dist = "Distance Dash",
    speed_boost = "Bonus Vitesse", cd_reduction = "Reduction CD (%)",
    tornado_speed = "Vitesse de la Tornade (u/s)",
    damage_initial = "Degats Initial", damage_tick = "Degats/Tick",
    damage_final = "Degats Final", ticks = "Nb Ticks",
    max_targets = "Cibles Max", search_radius = "Rayon Detection",
    -- Bukijutsu (3e art de combat) : damage_max = plafond de degats par cible et par lancer
    ["buki_d.damage"] = "Degats par kunai", ["buki_d.damage_max"] = "Degats max par cible (lancer)",
    ["buki_c.damage"] = "Degats par arme", ["buki_c.damage_max"] = "Degats max par cible (lancer)",
    ["buki_b.damage"] = "Degats de l'ecrasement", ["buki_b.damage_wave"] = "Degats de l'onde",
    ["buki_b.damage_max"] = "Degats max par cible (lancer)",
    ["buki_a.damage"] = "Degats au contact de l'anneau", ["buki_a.damage_air"] = "Degats a la montee",
    ["buki_a.damage_final"] = "Degats en retombant (zone)", ["buki_a.damage_wave"] = "Degats de l'onde autour",
    ["buki_a.damage_max"] = "Degats max par cible (lancer)",
    ["buki_s.damage"] = "Degats par kunai", ["buki_s.damage_max"] = "Degats max par cible (lancer)",
    -- Controles mentaux (Yamanaka) : emprise, sequence de reprise, protection
    break_damage_threshold = "Degats cumules qui rompent l'emprise",
    qte_sequence_length    = "QTE : longueur de la sequence",
    qte_min_press_interval = "QTE : delai mini entre deux touches (sec)",
    qte_delay              = "QTE : delai avant la premiere sequence (sec)",
    aim_tolerance_meters   = "Tolerance de visee (m autour de la visee)",
    qte_reduction          = "QTE : temps gagne par sequence reussie (sec)",
    immunite_apres         = "Protection de la cible apres l'effet (sec)",
    -- Deconnexion des Esprits (dome Yamanaka)
    expansion_time    = "Temps d'ouverture du dome (sec)",
    dilution_per_mind = "Duree retiree par esprit coupe en plus (sec)",
    duration_min      = "Duree minimale de coupure (sec)",
    speed_mult = "Multi Vitesse", damage_mult = "Multi Degats",
    resistance = "Resistance", burnDamage = "Degats Brulure",
    burnDuration = "Duree Brulure", burnTick = "Tick Brulure",
    auraRadius = "Rayon Aura", primaryDamage = "Degats Primaire",
    damage_bonus = "Bonus Degats (%)", chakra_regen_bonus = "Bonus Regen Chakra",
    damage_resistance = "Resistance Degats (%)",
    devorationDuration = "Duree Devoration", devorationTickDamage = "Degats/Tick Devoration",
    devorationManaSteal = "Vol Chakra/Tick", devorationCooldown = "CD Devoration",
    strikeKnockback = "Knockback Frappe", strikeDamage = "Degats Frappe",
    strikeManaSteal = "Vol Chakra Frappe", stunDuration = "Duree Stun",
    crow_flight_speed_mult = "Itachi corbeau — mult. vitesse vol (× vitesse course du grade)",
    crow_duration = "Itachi corbeau — duree de vol (sec, 0=infini)", crow_cooldown = "Itachi corbeau — cooldown (sec)",
    attack_speed = "Vitesse attaque kenjutsu (fraction, ex. 0.15 = 15% plus rapide)",
    damage_boost = "Pupils Mugen — boost degats (decimal, ex. 0.1 = 10 %)",
    dashDistance = "Distance Dash", dashDamage = "Degats Dash",
    explosionRadius = "Rayon Explosion", explosionDamage = "Degats Explosion",
    knockbackForce = "Force Knockback", aerialHits = "Hits Aerien",
    aerialHitDamage = "Degats/Hit Aerien", aerialFinishDamage = "Degats Final Aerien",
    slamVelocity = "Velocite Slam", detectionRadius = "Rayon Detection",
    abilityDamage = "Degats Ability", pullForce = "Force Pull",
    ropeDuration = "Duree Corde", aoeDamage = "Degats AoE",
    aoeRadius = "Rayon AoE",     healPercent = "Soin (%)",
    initialDamage = "Degats Initial", knockbackUp = "Knockback Haut",
    knockbackPush = "Knockback Poussee",
    sp_chakra_cost   = "Susano Parfait — Cout Chakra",
    sp_duration      = "Susano Parfait — Durée (sec)",
    sp_cooldown      = "Susano Parfait — Cooldown (sec)",
    sp_dmg_air       = "Susano Parfait — Dégâts (mode Air)",
    sp_dmg_sol       = "Susano Parfait — Dégâts (mode Sol)",
    sp_hit_radius    = "Susano Parfait — Rayon de frappe (unités)",
    sp_resistance    = "Susano Parfait — Résistance (0-1)",
    sp_fly_speed     = "Susano Parfait — Vitesse de vol",
    sp_fleche_dmg    = "Susano Parfait — Flèche Dégâts",
    sp_fleche_radius = "Susano Parfait — Flèche Rayon AoE",
    sp_fleche_cd     = "Susano Parfait — Flèche Cooldown (sec)",
    sp_fleche_burn   = "Susano Parfait — Flèche Dégâts brûlure",

    damage_percent = "Explosion de sang : part du cumul inflige (decimal, ex. 0.12 = 12 %)",
    revert_heal_lost_hp_pct = "Anastasya (Jikuton) : % des HP perdus récupérés au retour (0-1, ex. 0.5 = 50 %)",
    model_scale = "Echelle du modele (x base radius/ref)",
    model_z_offset = "Decal vertical du mesh (Z, negatif = descendre)",
    debug_wireframe = "Wireframe zone active (0 off, 1 on)",
    bw_impact_dark_sec = "Impact N&B phase sombre (s)",
    bw_impact_light_sec = "Impact N&B flash clair (s)",

    absorption_ratio = "Parade Mugen — Ratio d'absorption (0-1, ex. 0.8 = 80 %)",
    release_radius   = "Parade Mugen — Rayon de l'onde répulsive (unités)",
    max_stored       = "Parade Mugen — Énergie absorbée max (PV)",
    release_dmg_mult = "Parade Mugen — Multiplicateur des dégâts renvoyés (ex. 1.5 = ×1.5)",

    range_bonus = "Voie du Fer — Portée supplémentaire de la lame (unités)",
    hull_bonus  = "Voie du Fer — Élargissement du hull de détection (unités)",

    aim_focus_share = "Part des projectiles verrouillés sur la cible VISÉE (0-1 ; 1 = tous, 0 = répartis sur les alentours)",
    target_range    = "Acquisition — portée de la visée (unités)",
    target_cone     = "Acquisition — demi-angle du cône de rattrapage (degrés)",

    w_bonus_speed_extra = "Poids : Bonus Vitesse",    w_bonus_hp_regen = "Poids : Regen PV",
    w_bonus_invis = "Poids : Invisibilite",            w_bonus_resist = "Poids : Resistances",
    w_bonus_damage = "Poids : Bonus Degats",           w_bonus_mudra_haste = "Poids : Incantation Rapide",
    w_bonus_chakra_regen = "Poids : Regen Chakra",    w_bonus_anti_cc = "Poids : Immunite CC",
    w_bonus_crit = "Poids : Critique",                 w_bonus_armor_pen = "Poids : Pen Armure",
    w_bonus_godmode = "Poids : Invincibilite",
    w_malus_slow = "Poids : Ralentissement",           w_malus_drunk = "Poids : Vision Trouble",
    w_malus_chakra_bleed = "Poids : Saignement Chakra", w_malus_damage = "Poids : Degats Reduits",
    w_malus_mudra_slow = "Poids : Incantation Lente",  w_malus_invert = "Poids : Touches Inversees",
    w_malus_zoom = "Poids : FoV Reduit",               w_malus_immobilize = "Poids : Immobilisation",

    -- Pillule de Chakra (Sub-Jutsu)
    bonus_jutsu_dmg_pct    = "Pillule — Bonus dégâts Jutsu (fraction, 0.30 = +30%)",
    bonus_physical_dmg_pct = "Pillule — Bonus dégâts Physique (fraction, 0.30 = +30%)",
    bonus_resist_pct       = "Pillule — Résistance Phys+Jutsu (fraction, 0.20 = -20% dmg)",
    bonus_regen_per_tick   = "Pillule — PV régénérés par tick",
    regen_tick_rate        = "Pillule — Intervalle entre ticks de régénération (s)",

    -- Lame du Dragon (Kenjutsu)
    airborne_dur     = "Lame du Dragon — Durée Airborne (sec)",
    lift_force       = "Lame du Dragon — Force de soulèvement vertical (unités)",
    -- Pas de projectile_speed dans ce bloc : la cle sert a une trentaine de
    -- techniques (Fuma, Mugen, Raiton...). Redeclaree ici, elle ecrasait le
    -- libelle generique plus haut et le panel annoncait "Vitesse du dragon"
    -- sur la vitesse de tous les projectiles. Le libelle generique reste
    -- vrai pour le dragon.

    -- Bubulle (Kenjutsu)
    bulletDamage      = "Jet de Bulle — Dégâts sur impact",
    bulletChakraDrain = "Jet de Bulle — Chakra volé sur impact",
    bulletSpeed       = "Jet de Bulle — Vitesse du projectile",
    bulletMaxDist     = "Jet de Bulle — Portée maximale avant disparition",
    bulletFireDelay   = "Jet de Bulle — Délai minimum entre deux tirs (s)",
    bulletHitRadius   = "Jet de Bulle — Rayon de détection des cibles",
    dmgThreshold      = "Bulle Protectrice — Dégâts reçus pour briser la bulle",
    hoverHeight       = "Bulle Protectrice — Hauteur de lévitation au-dessus du sol",
    particleZ         = "Bulle Protectrice — Position verticale de la particule (technique)",
    regenHP           = "Bulle Protectrice — PV régénérés par tick",
    regenChakra       = "Bulle Protectrice — Chakra régénéré par tick",
    regenInterval     = "Bulle Protectrice — Fréquence de régénération (secondes)",

    bonus_speed_extra_mult = "Izuno : mult. vitesse (bonus_speed_extra)",
    bonus_hp_regen_rate = "Izuno : taux regen PV (fraction max/tick)",
    bonus_hp_regen_interval = "Izuno : intervalle regen PV (s)",
    bonus_resist_mult = "Izuno : mult. degats entrants (resist)",
    bonus_damage_mult = "Izuno : mult. degats sortants (damage x)",
    bonus_mudra_haste_mult = "Izuno : mult. temps mudra (haste)",
    bonus_chakra_regen_rate = "Izuno : taux regen chakra (fraction max/tick)",
    bonus_chakra_regen_interval = "Izuno : intervalle regen chakra (s)",
    bonus_crit_add = "Izuno : ajout chance critique (%)",
    bonus_armor_pen_add = "Izuno : ajout penetration armure",
    bonus_godmode_duration = "Izuno : duree invincibilite (s)",
    malus_slow_amount = "Izuno : fraction ralentissement (0.2 = -20%)",
    malus_chakra_bleed_rate = "Izuno : taux saignement chakra (fraction max/tick)",
    malus_chakra_bleed_interval = "Izuno : intervalle saignement chakra (s)",
    malus_damage_mult = "Izuno : mult. degats sortants (malus)",
    malus_mudra_slow_mult = "Izuno : mult. temps mudra (slow)",
    malus_invert_duration = "Izuno : duree touches inversees (s)",
    malus_zoom_duration = "Izuno : duree FoV reduit (s)",
    malus_immobilize_duration = "Izuno : duree immobilisation (s)",

    ARMOR = "Armure (physique)",
    VITALITY = "Vitalite (HP bonus)",
    CHAKRA = "Chakra Max (bonus)",
    CHAKRA_POWER = "Resistance Jutsu",
    SPEED = "Vitesse (bonus)",
    CRIT_CHANCE = "Chance de Critique (%)",
    CRIT_DAMAGE_PERCENT = "Degats Critique (%)",
    TENACITY = "Tenacite (anti-CC)",
    COOLDOWN_REDUCTION = "Reduction Cooldown (%)",
    LIFESTEAL = "Vol de vie (%) — degats physiques + jutsu",
    ALLY_HEALING = "Soins aux allies (%) — bonus sortant, hors auto-soin",
    ARMOR_PENETRATION = "Penetration armure / resist physique (%) — vs degats physique, tai, ken",
    JUTSU_PENETRATION = "Penetration resist jutsu (%)",
    DODGE_CHANCE = "Esquive (%) — flux CombatDamage",
    DODGE_PRECISION = "Precision vs esquive (%) — reduit la chance d esquive adverse",
    EXECUTION_DAMAGE = "Execution (%) — bonus degats si cible <= 25% PV max",
    PASSIVE_HP_REGEN = "Regen PV passive (% max / 5s)",
    PASSIVE_CHAKRA_REGEN = "Regen chakra passive (% max / 5s)",
    CRIT_SUPPRESS = "Resist critique recue (%) — chance et bonus critique subis",
    COOLDOWN_RESET_CHANCE = "Chance reset cooldown jutsu (%) — tres faible",
    CAST_SPEED = "Vitesse incantation mudras (%)",
    SLOW_RESIST = "Resist ralentissement (%)",
    CHAKRA_EFFICIENCY = "Efficacite chakra (%) — reduit cout",

    -- Gemmes de nature : bonus de degats sortants et resistance entrante, par
    -- element. Negatif = vulnerabilite. La nature du coup est resolue par
    -- ARK_NATURE (auto sur JUTSU_SKILL_TREES + champ <jutsuID>_gem_nature).
    NATURE_DMG_KATON  = "Degats Katon (%)",
    NATURE_DMG_SUITON = "Degats Suiton (%)",
    NATURE_DMG_DOTON  = "Degats Doton (%)",
    NATURE_DMG_RAITON = "Degats Raiton (%)",
    NATURE_DMG_FUTON  = "Degats Futon (%)",
    NATURE_RES_KATON  = "Resist Katon (%) — negatif = vulnerabilite",
    NATURE_RES_SUITON = "Resist Suiton (%) — negatif = vulnerabilite",
    NATURE_RES_DOTON  = "Resist Doton (%) — negatif = vulnerabilite",
    NATURE_RES_RAITON = "Resist Raiton (%) — negatif = vulnerabilite",
    NATURE_RES_FUTON  = "Resist Futon (%) — negatif = vulnerabilite",

    -- Invocations (Enma, etc.) : PV de l'entité invoquée + attaques
    health        = "PV de l'invocation",
    attack_range  = "Portee de detection des cibles (u)",
    leash_radius  = "Rayon de rappel autour du lanceur (u)",
    first_damage  = "Degats 1ere attaque",
    second_damage = "Degats 2eme attaque",
    third_damage  = "Degats 3eme attaque",

    -- Transformations / golems : attaque auto "clic droit" (M2) + gabarit
    -- (auparavant affichees en nom brut sur le panel -> non identifiables)
    attack2_dmg_mult  = "Multi degats clic droit (M2)",
    attack2_interval  = "Intervalle attaque auto (sec)",
    attack2_radius    = "Rayon attaque auto (u)",
    attack2_knockback = "Knockback attaque auto",
    golem_size_mult   = "Taille du golem (mult)",
    -- Recharge de chakra (touche R) dans une forme qui ferme le mode combat
    -- (Susano Complet). Le nom evite "chakra" expres : GuessRange lui
    -- donnerait un pas de 5, inutilisable pour un multiplicateur ; "mult"
    -- donne 0-10 au pas de 0,01.
    recharge_mult     = "Recharge de chakra dans la forme (x vitesse normale, 0 = interdite)",
    defense           = "Defense (mult degats recus, ex 0.85 = -15%)",
    dash_speed        = "Vitesse du dash (u/s)",
    fly_speed         = "Vitesse de vol (u/s)",
    extend_speed      = "Vitesse d'extension de l'ombre (u/s)",
    max_length        = "Longueur max de l'ombre (u)",
    min_length        = "Longueur avant que l'ombre accroche (u)",
    hit_radius        = "Rayon d'accroche (u)",
    shadow_lifetime   = "Duree de vie de l'ombre non accrochee (s)",
    dive_speed        = "Vitesse du pique final (u/s)",
    grab_radius       = "Rayon de saisie (u)",
    grab_cooldown     = "Delai entre deux saisies (s)",
    release_push      = "Poussee au largage",
    explosion_radius  = "Rayon de l'explosion (u)",
    -- Pas de libelle global pour la cle nue "speed" : elle n'est PAS homogene
    -- (u/s pour les projectiles/invocations, mais MULTIPLICATEUR de vitesse pour
    -- sub_shukaku_invoc / sub_isobu_invoc ou speed = 1.3 a 1.8 alimente les
    -- SpeedLayers). STAT_LABELS s'applique a toutes les techniques a la fois :
    -- annoncer une unite ici mentirait a l'equilibreur sur une partie d'entre
    -- elles. Sans entree, le panel affiche la cle brute "speed" = neutre et vrai.

    -- Boucliers / drain (Meiton, etc.)
    shield_hp    = "PV du bouclier (absorption)",
    health_bonus = "PV propres (forme / invocation)",
    drain_amount = "Chakra draine",

    -- Ralentissement generique (Kaguya fougeres, Salamandre, etc.)
    slow_amount   = "Force du ralentissement (mult vitesse, plus bas = plus lent)",
    -- 08/12/2026 : stats lues depuis peu (avant, le jeu ne les appliquait pas), sens dit en clair
    ["hozuki_sphere_absorption_maree.slow_amount"] = "Sphere : vitesse des cibles prises dedans (mult, 1 = aucun ralentissement, 0,6 = -40 %)",
    ["sub_jiton_clone.clone_speed"] = "Clone de fer : vitesse de course du clone (u/s, doublee pendant la ruee)",
    ["raiton_anneau_protection.duration"] = "Anneau Raiton : duree de l'anneau au sol (sec)",
    ["kaguya_finger_bullets.spread"] = "Balles d'os : ecart entre deux os de l'eventail (degres ; 5 os, eventail = 4 x ecart)",
    ["katon_boule_feu.ProjectileDelay"] = "Boule de feu : delai entre deux boules (sec)",
    ["sub_chaine_jugement.pull_duration"] = "Chaine : duree de la traction jusqu'au lanceur (sec ; 0 = traction rapide d'origine, ~0,5 s)",
    ["inuzuka_beast_scent.range"] = "Odorat de la Bete : portee du pistage (u ; 0 = toute la carte)",
    ["sub_shukaku_invoc.proj_damage"] = "Shukaku : degats du projectile de sable",
    ["sub_shukaku_invoc.proj_radius"] = "Shukaku : rayon d'impact du projectile de sable",
    ["sub_shukaku_invoc.damage"] = "Shukaku : degats des attaques du Bijuu",
    ["sub_shukaku_invoc.health"] = "Shukaku : PV du Bijuu",
    ["sub_kirin_foudre.cast_time"] = "Kirin : duree des nuages avant la descente de la foudre (sec)",
    -- 08/12 : branchee sur decision de Slayn (« il vaut mieux suivre le panel ») ; 1500 sans reglage
    ["sub_jiton_assaut.flight_speed"] = "Assaut Aerien (Jiton) : vitesse de vol maximale (u/s)",
    -- 19/12 : etourdissements branches sur le controle commun (avant, l'appel visait une fonction absente et ne partait jamais)
    ["sub_jiton_armure.stun"] = "Armure de fer : etourdissement des pics de fin, une fois par cible (sec, avant tenacite ; 0 = aucun)",
    ["yamanaka_transposition.post_break_stun"] = "Transposition : etourdissement du lanceur a son retour dans son corps (sec, avant tenacite ; 0 = aucun)",
    ["yamanaka_transposition.post_break_stun_target"] = "Transposition : etourdissement de la cible liberee (sec, avant tenacite ; 0 = aucun)",
    ["raiton_mode_foudre.melee_stun"] = "Mode Foudre : etourdissement de la trainee electrique (sec, avant tenacite, 3 s d'immunite par cible)",
    slow_duration = "Duree du ralentissement (sec)",
    slow_chance   = "Slow — chance par attaque (0-1)",

    -- Poison a proc (Mode Ermite Scorpion, etc.)
    poison_chance          = "Poison — chance par attaque (0-1)",
    poison_damage_per_tick = "Poison — degats par tick",
    poison_duration        = "Poison — nombre de ticks (1s)",

    -- Kenjutsu Expert (arbre expert du kenjutsu)
    final_damage      = "Dégâts du dernier coup",
    hits              = "Nombre de coups",
    width             = "Largeur (unités)",
    height            = "Hauteur (unités)",
    hitstun           = "Étourdissement par coup (sec)",
    final_stun        = "Étourdissement du dernier coup (sec)",
    upkeep_per_second = "Chakra consommé par seconde",
    move_speed_bonus  = "Bonus Vitesse (fraction)",
    behind_distance   = "Distance derrière la cible (unités)",
    hit_damage        = "Dégâts par passage",
    total_damage      = "Dégâts totaux maximum",
    grab_range        = "Portée de saisie (unités)",
    rises             = "Nombre de passages",
    launch_lift       = "Hauteur du lancer (unités)",
    lift              = "Hauteur gagnée par passage (unités)",
    tempo             = "Cadence (1 = normale)",
    blade_length      = "Longueur de la lame (unités)",
    aoe_half_width    = "Demi-largeur de la zone (unités)",
    aoe_height        = "Hauteur de la zone (unités)",
    knockback_speed   = "Répulsion horizontale",
    impact_time       = "Instant de l'impact (sec)",

    -- Vision accrue des pupilles Hyuga (E). Les noms evitent « chakra » et
    -- « range » : GuessRange leur donnerait un pas de 5 ou de 50, inutilisable
    -- pour un multiplicateur ; « mult » donne 0-10 au pas de 0,01.
    vision_drain_mult  = "Vision accrue (E) : drain de chakra (x le chakra/sec de base)",
    vision_portee_mult = "Vision accrue (E) : portee de detection (x la portee de vision)",
    regard_range       = "Projection du regard (T) : distance max depuis les yeux (u, 0 = retiree)",
    regard_speed       = "Projection du regard (T) : vitesse du regard (u/s, x2 en courant)",
    regard_drain_mult  = "Projection du regard (T) : drain de chakra (x le chakra/sec de base)",
    -- Sceau de la Centaine (sub_byakugo, bascule medecin)
    soin_pv_activation            = "Activation : PV rendus (part des PV max, 0.4 = 40 %)",
    soin_chakra_activation        = "Activation : chakra rendu (part du chakra max)",
    regen_pv_par_seconde          = "Sceau actif : PV regagnes par seconde (part des PV max)",
    epuisement_duree              = "Epuisement apres extinction (sec, aucune recharge de chakra)",
    epuisement_chakra_par_seconde = "Epuisement : chakra perdu par seconde (part du chakra max)",
    -- Taiyogan (sub_taiyogan, pupille solaire), etape 4 : les soleils
    soleils_nombre   = "Soleils : nombre qui naissent a chaque appel",
    soleils_duree    = "Soleils : duree avant extinction s'ils ne sont pas lances (sec)",
    soleils_cooldown = "Soleils : recharge entre deux appels (sec)",
    soleil_degats    = "Soleil : degats a l'impact (zone)",
    soleil_rayon     = "Soleil : rayon de l'eclat (u)",
    soleil_vitesse   = "Soleil : vitesse en vol (u/s)",
    brulure_duree    = "Soleil : duree de la brulure (sec)",
    brulure_tick     = "Soleil : intervalle des ticks de brulure (sec)",
    brulure_degats   = "Soleil : degats par tick de brulure",
    -- Hokai no In (sceau a charger, sub-jutsu)
    chakra_par_seconde       = "Charge : chakra consomme par seconde",
    portee_contact           = "Apposition : portee du contact (u)",
    duree_sceau              = "Vie du sceau (sec, il s'efface sans exploser)",
    charge_max               = "Charge maximale (sec cumulees)",
    portee_charge            = "Charge : distance max lanceur -> cible (u)",
    portee_detonation        = "Detonation : distance max lanceur -> cible (u)",
    perte_sous_controle      = "Sous controle hors charge : charge perdue (sec par sec)",
    detonation_si_interrompu = "Frappe/controle pendant la charge = explosion (1=oui, 0=non)",
    degats_min_interruption  = "Coup minimum qui fait exploser le sceau en charge (degats)",
    palier1_degats = "Palier 1 (sans charge) : degats",
    palier2_temps  = "Palier 2 : charge requise (sec)",
    palier2_degats = "Palier 2 : degats",
    palier3_temps  = "Palier 3 : charge requise (sec)",
    palier3_degats = "Palier 3 : degats",
    palier4_temps  = "Palier 4 : charge requise (sec)",
    palier4_degats = "Palier 4 : degats",
    palier5_temps  = "Palier 5 : charge requise (sec)",
    palier5_degats = "Palier 5 : degats",
    projection      = "Projection horizontale au palier 5 (proportionnelle au palier)",
    projection_haut = "Projection verticale au palier 5 (proportionnelle au palier)",
    -- Chastiefol : la Lance spirituelle (5e coup) et la Proliferation (E)
    lancer_portee          = "Lance spirituelle : portee du lancer (u)",
    lancer_vitesse         = "Lance spirituelle : vitesse de vol (u/s)",
    lancer_largeur         = "Lance spirituelle : demi-largeur de la ligne transpercee (u)",
    lancer_mult_transperce = "Lance spirituelle : degats sur la ligne (x degats du 5e coup)",
    croix_rayon            = "Croix de lumiere : rayon (u)",
    croix_mult             = "Croix de lumiere : degats (x degats du 5e coup)",
    croix_recul            = "Croix de lumiere : recul",
    croix_etourdi          = "Croix de lumiere : etourdissement (sec)",
    lames                  = "Proliferation : nombre de lames",
    degats_lame            = "Proliferation : degats par lame",
    vitesse_lames          = "Proliferation : vitesse des lames (u/s)",
    portee_lames           = "Proliferation : portee des lames (u)",
    delai_salve            = "Proliferation : delai avant la salve (sec)",
    intervalle_lames       = "Proliferation : ecart entre deux lames (sec)",
    guidage_lames          = "Proliferation : guidage des lames (degres/sec)",
    etourdi_lame           = "Proliferation : etourdissement par lame (sec)",
    -- Rita : la puissance du soleil et Charge & Fire (E)
    midi_bonus             = "Soleil : bonus de degats a midi (0,35 = +35 %)",
    nuit_mult              = "Soleil : multiplicateur de degats la nuit",
    decalage               = "Charge & Fire : centre de la vague devant le porteur (u)",
    -- Rita : techniques (Soleil cruel, Armure solaire, Pression solaire)
    degats_zone            = "Degats de zone (autour du point d'impact)",
    rayon_explosion        = "Rayon de l'explosion (u)",
    rayon_soleil           = "Rayon du soleil (u)",
    charge                 = "Duree de la charge (sec)",
    attente                = "Attente du choix lancer / monter (sec)",
    virage                 = "Virage du soleil chasseur (degres/sec)",
    hauteur                = "Hauteur du soleil au-dessus du lanceur (u)",
    brulure_duree_zone     = "Brulure de zone : duree (sec)",
    brulure_degats_zone    = "Brulure de zone : degats par tic",
    aveugle_duree          = "Aveuglement : duree (sec)",
    aveugle_duree_zone     = "Aveuglement de zone : duree (sec)",
    resistance_physique    = "Resistance physique (0,45 = -45 % de degats)",
    resistance_jutsu       = "Resistance aux techniques (0,40 = -40 % de degats)",
    degats_retour          = "Degats rendus a qui frappe le porteur",
    intervalle_retour      = "Delai entre deux ripostes sur le meme attaquant (sec)",
    portee_retour          = "Portee de la riposte (u)",
    invuln_duree           = "Invulnerabilite (E) : duree (sec)",
    invuln_recharge        = "Invulnerabilite (E) : recharge (sec)",
    invuln_mult_brulure    = "Invulnerabilite (E) : multiplicateur de la brulure rendue",
    montee                 = "Montee de la pression avant qu'elle s'abatte (sec)",
    degats_par_sec         = "Degats de chaleur par seconde",
    resistance_mult        = "Multiplicateur des degats si la cible resiste (bouge)",
    drain_chakra_par_sec   = "Chakra aspire par seconde et par cible",
    ralenti_apres          = "Ralentissement apres la pression (multiplicateur de vitesse)",
    ralenti_duree          = "Ralentissement apres la pression : duree (sec)",
    vol_vitesse            = "Vol libre : vitesse de la lance (u/s)",
    vol_vitesse_elan       = "Vol libre : vitesse avec l'elan, clic gauche tenu (u/s)",
    vol_maniabilite        = "Vol libre : virage maximal (degres/sec)",
    vol_duree              = "Vol libre : duree maximale (sec)",
    vol_portee             = "Vol libre : distance maximale au porteur (u)",
    vol_rayon              = "Vol libre : rayon de frappe autour de la lance (u)",
    vol_degats             = "Vol libre : degats par passage",
    vol_intervalle         = "Vol libre : delai avant de retoucher la meme cible (sec)",
    vol_recharge           = "Vol libre : recharge apres le retour (sec)",
    monture_vitesse        = "Monture (Chastiefol) : vitesse de vol",
    monture_vitesse_elan   = "Monture (Chastiefol) : vitesse avec Maj (elan)",
    monture_duree          = "Monture (Chastiefol) : duree maximale du vol (sec)",
    monture_recharge       = "Monture (Chastiefol) : recharge apres la descente (sec)",
    roue_rayon             = "Parade : rayon de la roue qui arrete les projectiles (u)",
    moulinet_rayon_interception = "Moulinet : rayon qui arrete les projectiles (u)",
    -- Chastiefol (24/11/2026) : les nombres des coups, du lancer, du vol, de la monture et de la garde sortis du code
    coup1_mult             = "Coup 1, Estoc : degats (x damage)",
    coup2_mult             = "Coup 2, Fauche : degats (x damage)",
    coup3_mult             = "Coup 3, Envol : degats (x damage)",
    coup4_mult             = "Coup 4, Moulinet : degats (x damage)",
    coup5_mult             = "Coup 5, Lance spirituelle : degats (x damage ; base de la ligne et de la croix)",
    estoc_cone             = "Estoc : demi-angle du cone frappe (degres)",
    estoc_allonge          = "Estoc : portee (x range)",
    estoc_etourdi          = "Estoc : etourdissement (sec)",
    fauche_cone            = "Fauche : demi-angle du cone frappe (degres)",
    fauche_etourdi         = "Fauche : etourdissement (sec)",
    envol_cone             = "Envol : demi-angle du cone frappe (degres)",
    envol_leve             = "Envol : soulevement de la cible",
    envol_etourdi          = "Envol : etourdissement (sec)",
    moulinet_allonge       = "Moulinet : rayon du cercle frappe (x range)",
    moulinet_recul         = "Moulinet : recul",
    moulinet_leve          = "Moulinet : soulevement du recul",
    moulinet_etourdi       = "Moulinet : etourdissement (sec)",
    coups_hauteur          = "Coups : ecart de hauteur maximal avec la cible (u)",
    enchainement_delai     = "Coups : delai sans clic avant que l'enchainement reparte du 1er (sec)",
    lancer_visee           = "Lance spirituelle : aide a la visee (demi-angle, degres)",
    lancer_etourdi         = "Lance spirituelle : etourdissement sur la ligne (sec)",
    lancer_plantee         = "Lance spirituelle : temps plantee a l'arrivee (sec, cadence de base)",
    lancer_retour          = "Lance spirituelle : temps du retour en main (sec, cadence de base)",
    croix_leve             = "Croix de lumiere : soulevement du recul",
    visee_lames            = "Proliferation : aide a la visee (demi-angle, degres)",
    vol_etourdi            = "Vol libre : etourdissement par passage (sec)",
    vol_rappel_vitesse     = "Vol libre : vitesse du rappel a l'epaule (u/s)",
    vol_rappel_virage      = "Vol libre : virage maximal du rappel (degres/sec)",
    monture_montee         = "Monture (Chastiefol) : part de la vitesse en montee et en descente (Espace, Ctrl)",
    monture_acceleration   = "Monture (Chastiefol) : reactivite du pilotage (plus haut = plus vif)",
    garde_brisee_entrave   = "Garde : immobilisation quand elle se brise (sec, au plus l'etourdissement)",
    parfaite_portee        = "Parade parfaite : distance max de l'attaquant etourdi et repousse (u)",
    parfaite_leve          = "Parade parfaite : soulevement du recul de l'attaquant",
    interception_vitesse_min    = "Roue et moulinet : vitesse minimale d'un projectile arrete (u/s)",
    moulinet_interception_debut = "Moulinet : debut de la fenetre qui arrete les projectiles (sec, cadence de base)",
    moulinet_interception_fin   = "Moulinet : fin de la fenetre qui arrete les projectiles (sec, cadence de base)",
    -- Categorie Katsuyu : libelles propres a UNE technique (cle « technique.stat », voir Libelle). Les cles en
    -- francais (hauteur, rayon, soin...) servent ailleurs avec un autre sens.
    ["sub_ermite_limace_talon.degats"] = "Degats du talon",
    ["sub_ermite_limace_talon.etourdissement"] = "Etourdissement : victime projetee puis a terre (sec, 0 = aucun)",
    ["sub_ermite_limace_talon.soin"] = "Soin du lanceur si le talon touche (PV fixes, une fois par lancer, 0 = aucun)",
    ["sub_ermite_limace_talon.portee"] = "Bond : distance maximale vers la cible visee, et portee de la visee (u)",
    ["sub_ermite_limace_talon.cone"] = "Visee : demi-angle de recherche de la cible (degres)",
    ["sub_ermite_limace_talon.bond"] = "Hauteur du bond (u)",
    ["sub_ermite_limace_talon.avant"] = "Point d'impact devant le lanceur (u)",
    ["sub_ermite_limace_talon.rayon"] = "Rayon de l'impact au sol (u)",
    ["sub_ermite_limace_talon.hauteur"] = "Hauteur maximale d'une cible touchee au-dessus du sol (u)",
    ["sub_ermite_limace_bave.degats"] = "Degats par globe",
    ["sub_ermite_limace_bave.immobilisation"] = "Immobilisation au premier globe (sec)",
    ["sub_ermite_limace_bave.acide_degats"] = "Acide : degats par tic",
    ["sub_ermite_limace_bave.acide_periode"] = "Acide : intervalle entre les tics (sec)",
    ["sub_ermite_limace_bave.acide_duree"] = "Acide : duree apres le dernier globe (sec)",
    ["sub_ermite_limace_bave.acide_total"] = "Acide : degats au plus par victime et par lancement",
    ["sub_ermite_limace_bave.globes"] = "Nombre de globes",
    ["sub_ermite_limace_bave.ecart_globes"] = "Ecart entre deux globes (degres)",
    ["sub_ermite_limace_bave.vitesse_mult_globes"] = "Vitesse des globes (x vitesse d'origine)",
    ["sub_ermite_limace_bave.gravite"] = "Globes : chute (u/s2)",
    ["sub_ermite_limace_bave.globe_vie"] = "Globes lateraux : duree de vol (sec)",
    ["sub_ermite_limace_bave.rayon"] = "Globes : rayon de touche (u)",
    ["sub_ermite_limace_bave.portee_cible"] = "Visee : portee de recherche de la cible (u)",
    ["sub_ermite_limace_bave.cone_cible"] = "Visee : demi-angle de recherche de la cible (degres)",
    ["sub_ermite_limace_bave.portee_point"] = "Visee sans cible : distance du point vise (u)",
    ["sub_ermite_limace_bave.ralenti_lanceur"] = "Vitesse du lanceur pendant le geste (fraction)",
    ["sub_ermite_limace_bave.induction"] = "Globes lateraux : guidage au depart (part par image)",
    ["sub_ermite_limace_bave.cone_guidage"] = "Globes lateraux : demi-angle du guidage au depart (degres)",
    ["sub_ermite_limace_bave.induction_vol"] = "Globes lateraux : guidage en vol (part par image)",
    ["sub_ermite_limace_bave.cone_vol"] = "Globes lateraux : demi-angle du guidage en vol (degres)",
    ["sub_ermite_limace_bave.centre_induction"] = "Globe du centre : guidage au depart (part par image)",
    ["sub_ermite_limace_bave.centre_cone_guidage"] = "Globe du centre : demi-angle du guidage au depart (degres)",
    ["sub_ermite_limace_bave.centre_induction_vol"] = "Globe du centre : guidage en vol (part par image)",
    ["sub_ermite_limace_bave.centre_cone_vol"] = "Globe du centre : demi-angle du guidage en vol (degres)",
    ["sub_ermite_limace_bave.centre_vie"] = "Globe du centre : duree de vol (sec)",
    ["sub_ermite_limace_katsuyu.soin"] = "Soin de base (PV ; chaque tic en rend une part)",
    ["sub_ermite_limace_katsuyu.vie"] = "Duree de Katsuyu (sec)",
    ["sub_ermite_limace_katsuyu.tic"] = "Intervalle entre deux soins d'un allie (sec)",
    ["sub_ermite_limace_katsuyu.part_tic"] = "Part du soin de base rendue a chaque tic (fraction)",
    ["sub_ermite_limace_katsuyu.rayon"] = "Rayon de la zone de soin (u)",
    ["sub_ermite_limace_katsuyu.hauteur_zone"] = "Ecart de hauteur maximal dans la zone (u)",
    ["sub_ermite_limace_katsuyu.pv"] = "PV de Katsuyu",
    ["sub_ermite_limace_katsuyu.ralenti_lanceur"] = "Vitesse du lanceur pendant le geste (fraction)",
    ["sub_ermite_limace_katsuyu.arrivee_degats"] = "Arrivee : degats aux ennemis proches (0 = aucun)",
    ["sub_ermite_limace_katsuyu.arrivee_rayon"] = "Arrivee : rayon (u)",
    ["sub_ermite_limace_katsuyu.arrivee_silence"] = "Arrivee : silence des ennemis touches (sec)",
    ["sub_ermite_limace_katsuyu_geante.duration"] = "Duree affichee au HUD (sec, regler comme la duree reelle)",
    ["sub_ermite_limace_katsuyu_geante.duree"] = "Duree reelle de l'invocation (sec)",
    ["sub_ermite_limace_katsuyu_geante.plafond"] = "Degats au plus par cible et par invocation",
    ["sub_ermite_limace_katsuyu_geante.pv"] = "Reserve : PV encaisses a la place du pilote",
    ["sub_ermite_limace_katsuyu_geante.vitesse"] = "Vitesse de deplacement (u/s)",
    ["sub_ermite_limace_katsuyu_geante.tourne"] = "Rotation en marche (degres/sec)",
    ["sub_ermite_limace_katsuyu_geante.tourne_coup"] = "Rotation pendant un coup (degres/sec)",
    ["sub_ermite_limace_katsuyu_geante.cone_visee"] = "Aide a la visee des coups : demi-angle (degres)",
    ["sub_ermite_limace_katsuyu_geante.recharge_acide"] = "Clic droit, acide : recharge (sec)",
    ["sub_ermite_limace_katsuyu_geante.recharge_saut"] = "Bond : recharge (sec)",
    ["sub_ermite_limace_katsuyu_geante.rayon_segment"] = "Coup 1 : epaisseur du corps qui frappe (u)",
    ["sub_ermite_limace_katsuyu_geante.rayon_m1_2"] = "Coup 2, queue : epaisseur du corps qui frappe (u)",
    ["sub_ermite_limace_katsuyu_geante.zone_arrivee"] = "Arrivee : rayon (u)",
    ["sub_ermite_limace_katsuyu_geante.zone_m1_3"] = "Coup 3, ecrasement : rayon (u)",
    ["sub_ermite_limace_katsuyu_geante.zone_reception"] = "Reception du bond : rayon (u)",
    ["sub_ermite_limace_katsuyu_geante.zone_explosion"] = "Clic droit, acide : rayon (u)",
    ["sub_ermite_limace_katsuyu_geante.gouttes"] = "Clic droit, acide : nombre de gouttes projetees",
    ["sub_ermite_limace_katsuyu_geante.goutte_rayon"] = "Gouttes : rayon de touche (u)",
    ["sub_ermite_limace_katsuyu_geante.acide_duree"] = "Acide sur le corps : duree (sec)",
    ["sub_ermite_limace_katsuyu_geante.acide_periode"] = "Acide sur le corps : intervalle entre les tics (sec)",
    ["sub_ermite_limace_katsuyu_geante.degats.arrivee"] = "arrivee",
    -- Sharingan de base : le bonus est en POURCENT (sub_sharingan.lua : buffs.dmg_jutsu * 0.01). Borne : BORNES_SOUS.
    ["sub_sharingan.buffs.dmg_jutsu"] = "Sharingan de base : bonus de dégâts des jutsus (%)",
    ["sub_ermite_limace_katsuyu_geante.degats.m1_1"] = "coup 1",
    ["sub_ermite_limace_katsuyu_geante.degats.m1_2"] = "coup 2 (queue)",
    ["sub_ermite_limace_katsuyu_geante.degats.m1_3"] = "coup 3 (ecrasement)",
    ["sub_ermite_limace_katsuyu_geante.degats.acide"] = "clic droit, explosion d'acide",
    ["sub_ermite_limace_katsuyu_geante.degats.acide_corps"] = "acide sur le corps, par tic",
    ["sub_ermite_limace_katsuyu_geante.degats.goutte"] = "goutte d'acide",
    ["sub_ermite_limace_katsuyu_geante.degats.reception"] = "reception du bond",
    ["sub_ermite_limace_katsuyu_geante.degats.acide_zone"] = "ancienne boule d'acide (sans effet)",
    ["sub_invocation_limace.heal_interval"] = "Intervalle entre deux soins (sec)",
    ["sub_mode_ermite_limace.heal_on_cast"] = "Soin a l'activation (PV fixes)",
    ["sub_mode_ermite_limace.health_regen"] = "PV rendus par seconde",
    ["sub_mode_ermite_limace.chakra_cost_per_sec"] = "Chakra consomme par seconde",
    ["sub_katsuyu_symbiose.max_limaces"] = "Limaces posees en meme temps sur d'autres joueurs",
    ["sub_katsuyu_symbiose.portee"] = "Portee de la visee (u)",
    ["sub_katsuyu_symbiose.intervalle"] = "Intervalle entre deux soins et prelevements (sec)",
    ["sub_katsuyu_symbiose.chakra_par_limace"] = "Chakra par limace et par intervalle",
    ["sub_katsuyu_symbiose.soin_porteur"] = "Soin de chaque porteur par intervalle (PV)",
    ["sub_katsuyu_symbiose.duree_limace"] = "Duree de vie d'une limace (sec, 0 = illimitee)",
    -- Chidori Ketsumei (sub_chidori_ketsumei) : ce que le jeu applique vraiment, cle par cle
    ["sub_chidori_ketsumei.charge_time"] = "Sans effet en jeu : la charge dure le temps de son animation (~1,13 s)",
    ["sub_chidori_ketsumei.duration"] = "Duree max de la course, apres mudras et charge (sec)",
    ["sub_chidori_ketsumei.speed_bonus"] = "Vitesse ajoutee a la course du lanceur pendant le dash (u/s)",
    ["sub_chidori_ketsumei.hitbox"] = "Rayon de contact du dash autour du lanceur (u)",
    ["sub_chidori_ketsumei.damage"] = "Degats du coup sur la cible touchee (elle prend en plus l'explosion)",
    ["sub_chidori_ketsumei.explosion_damage"] = "Degats de l'explosion, a chaque cible du rayon, cible touchee comprise",
    ["sub_chidori_ketsumei.explosion_radius"] = "Rayon de l'explosion autour de la cible touchee (u)",
    ["sub_chidori_ketsumei.stun_duration"] = "Etourdissement de la cible touchee (sec, avant tenacite)",
    ["sub_chidori_ketsumei.post_hit_slow_mult"] = "Ralentissement de la cible touchee (multiplicateur : 0.78 = -22 % de vitesse)",
    ["sub_chidori_ketsumei.post_hit_slow_duration"] = "Duree du ralentissement, comptee des l'impact (sec) : l'etourdissement la couvre, seul ce qui depasse stun_duration se voit",
    ["sub_chidori_ketsumei.fatigue_slow_mult"] = "Fatigue du lanceur apres le dash (multiplicateur : 0.85 = -15 % de vitesse)",
    ["sub_chidori_ketsumei.fatigue_duration"] = "Duree de la fatigue du lanceur (sec)",
    ["sub_chidori_ketsumei.impact_frame_range"] = "Portee de l'image figee a l'impact (u, effet visuel)",
    -- Natures V2 : Endan (06/12/2026 : l'explosion projette la cible hors du feu au sol, d'ou deux reglages)
    ["nv2_katon_endan.damage"] = "Degats de l'explosion (la cible touchee, qui est projetee)",
    ["nv2_katon_endan.degats_sol"] = "Feu au sol : degats par tic (un tic toutes les 0,5 s pendant 3,3 s)",
    -- Natures V2 : ce que veut dire « Degats » pour chaque technique (06/12/2026, ARKA : « verifie que toutes les
    -- techniques sont bien adaptees pour le panel »). Releve dans les kits ; toutes suivent le panel en proportion.
    ["nv2_katon_fil_dragon.damage"] = "Degats du coup (une fois, la cible retenue par le fil)",
    ["nv2_katon_nuee_ardente.damage"] = "Degats du coup (une fois par cible dans la nuee)",
    ["nv2_katon_embrasement.damage"] = "Degats TOTAUX d'une cible restee dans le souffle 5 s (touches + brulure)",
    ["nv2_katon_destruction.damage"] = "Degats du passage du mur (une fois par cible)",
    ["nv2_katon_destruction.degats_sol"] = "Feu au sol : degats par tic (un tic toutes les 0,5 s pendant 4 s)",
    ["nv2_katon_destruction.degats_brulure"] = "Brulure : degats par tic (un tic par seconde pendant ~4 s, sans cumul)",
    ["nv2_katon_hiden_dragon.damage"] = "Degats TOTAUX d'une cible restee dans la zone (impact ~1/3, puis feu et brulure)",
    ["nv2_futon_balles_vide.damage"] = "Degats TOTAUX des 3 lames (1/3 par lame touchee)",
    ["nv2_futon_levitation.damage"] = "Degats TOTAUX d'une cible restee 3,2 s dans la zone (1/8 par coupure)",
    ["nv2_futon_javelot.damage"] = "Degats TOTAUX : prise 40 %, puis impact au mur ou eclat 60 %",
    ["nv2_futon_point_rupture.damage"] = "Degats de l'explosion",
    ["nv2_futon_vide_total.damage"] = "Degats de l'explosion",
    ["nv2_futon_hiden_rasenshuriken.damage"] = "Degats TOTAUX : prise 30 %, ~9 coupures de 3 %, explosion 40 %",
    ["nv2_raiton_filet.damage"] = "Degats du coup (une fois par cible)",
    ["nv2_raiton_outil.damage"] = "Degats du coup (une fois par cible)",
    ["nv2_raiton_eclair.damage"] = "Degats de la FINALE ; en plus 10 tics de 15 % pendant la charge (cible restee : 2,5 x)",
    ["nv2_raiton_tonnerre.damage"] = "Degats TOTAUX en 5 touches (1/5 chacune, la derniere projette)",
    ["nv2_raiton_kirin.damage"] = "Degats de l'impact ; en plus 2 tics de 15 % (0,4 et 0,75 s apres, cible projetee)",
    ["nv2_raiton_hiden_cage.damage"] = "Degats PAR COUP : sphere toutes les 0,2 s, mur toutes les 2 s ; 35 coups au plus sous la sphere en 7 s",
    ["nv2_doton_garde.damage"] = "Degats du coup (une fois par cible pour toute la rafale de rochers)",
    ["nv2_doton_pilon.damage"] = "Degats du coup (une fois par cible)",
    ["nv2_doton_motte.damage"] = "Degats du coup (une fois par cible)",
    ["nv2_doton_machoires.damage"] = "Degats du coup (une fois par cible : 3e claquement ou zone finale)",
    ["nv2_doton_firmament.damage"] = "Degats du coup (une fois par cible)",
    ["nv2_doton_hiden_prison.damage"] = "Degats dans le dome (une fois par cible) ; hors du dome : 40 %",
    ["nv2_suiton_bruine.damage"] = "Degats TOTAUX en 10 jets (1/10 par jet, arrondi au-dessus)",
    ["nv2_suiton_prison.damage"] = "Degats du coup (une victime), puis prison",
    ["nv2_suiton_requin.damage"] = "Degats PAR REQUIN dans son explosion ; 4 requins au plus par cible (4 x)",
    ["nv2_suiton_requin.radius"] = "Rayon de l'explosion de chaque requin",
    ["nv2_suiton_miroir.damage"] = "Degats de l'impact (une fois par cible)",
    ["nv2_suiton_megido.damage"] = "Degats PAR TRAIT ; 4 traits au plus par cible (4 x)",
    ["nv2_suiton_hiden_dragon.damage"] = "Degats TOTAUX au plus par cible (ecrasement + zone)",
    -- Hyoton
    ["hyoton_petit_dragon.damage"] = "Degats par victime (une fois par lancer, quel que soit le nombre de piques)",
    ["hyoton_petit_dragon.hit_radius"] = "Distance de touche d'une pique (u)",
    ["hyoton_petit_dragon.bump_lift"] = "Hauteur de la projection (part verticale : 0 = a plat, 0.6 = d'origine)",
    ["hyoton_petit_dragon.bump_cooldown"] = "Delai minimal entre deux projections d'une meme victime (sec)",
    ["hyoton_patinoire.slow_percent"] = "Ralentissement dans la patinoire (fraction : 0.7 = -70 % de vitesse)",
    ["hyoton_patinoire.damage"] = "Degats par tic dans la patinoire (un tic toutes les 0.3 s)",
    ["hyoton_patinoire.radius"] = "Rayon de chaque plaque de glace, tel qu'applique (u)",
    ["hyoton_patinoire.duration"] = "Duree de vie des plaques de glace, telle qu'appliquee (sec)",
    ["hyoton_patinoire.glisse_friction"] = "Glisse : frottement au sol dans la zone (1 = normal, 0.1 = d'origine, plus bas = plus glissant)",
    ["hyoton_patinoire.zone_count"] = "Nombre maximal de plaques de glace par lancer (20 au plus)",
    ["hyoton_patinoire.spread_radius"] = "Distance max entre le point vise et les plaques semees autour (u)",
    ["hyoton_patinoire.tick_interval"] = "Intervalle entre deux tics de degats (sec, 0.1 au moins)",
    ["hyoton_dragon.slow_percent"] = "Ralentissement des victimes du souffle (fraction : 0.45 = -45 % de vitesse)",
    ["hyoton_dragon.slow_duration"] = "Ralentissement : duree apres la fin de l'etourdissement (sec)",
    -- 18/12 : texte propre au Filet ; le libelle commun « rayon_visee » sert aussi au Katon
    ["nv2_raiton_filet.rayon_visee"] = "Rayon autour du viseur pour verrouiller une cible (u ; la corde suit alors la cible)",
    -- report-bug #17 (Kanban absent), 22/12 : Instinct sauvage (Hoshigaki), vitesse x (1 + valeur / 100) depuis le
    -- 07/11 ; le panel montrait la cle brute « vitesse_pourcent », sans dire que c'est un pourcentage.
    vitesse_pourcent = "Vitesse (%)",
}

-- report-bug #4 (Kanban absent), 22/12 : la vitesse des Huit Portes s'AJOUTE en u/s (sv_tai_gates.lua -> couche
-- « gate », ARK_RecalculateFinalSpeed : 5 ou plus = ajout). Le panel montrait la cle brute « speed_bonus ».
-- Gate_Activate lit toujours le niveau 1 de la Porte.
for i = 1, 8 do
    STAT_LABELS["tai_gate_" .. i .. ".buffs.speed_bonus"] = "Vitesse ajoutee (u/s, pas un pourcentage ; seul le niveau 1 est lu en jeu)"
end

--- Le libelle d'une stat : celui de la technique (« technique.stat ») d'abord, le commun sinon, la cle a defaut.
--- ARK_EQ.LibellesStats : libelles poses par un addon pour ses propres cles de niveau, avant
--- l'enregistrement de ses arbres (06/12/2026 : passifs des natures V2, ark_nv2/sh_passifs.lua).
local function Libelle(techId, stat, subStat)
    if subStat then
        return STAT_LABELS[techId .. "." .. stat .. "." .. subStat] or STAT_LABELS[subStat] or subStat
    end
    local ext = ARK_EQ.LibellesStats
    return STAT_LABELS[techId .. "." .. stat] or STAT_LABELS[stat] or (ext and ext[stat]) or stat
end

function ARK_EQ.RegisterStaticGroup(catId, groupName)
    for key, def in pairs(ARK_EQ.Definitions) do
        if def[2] == catId and not ARK_EQ._TechRefs[key] then
            local stat = string.gsub(key, "^" .. catId .. "_", "")

            local desc = def[3]
            if not string.find(desc, " — ") then
                desc = groupName .. " — " .. desc
                def[3] = desc
            end
            ARK_EQ._TechRefs[key] = {
                techId = catId .. "_group", lvl = 1, stat = stat,
                techName = groupName, isSystem = true,
            }
        end
    end
end

local function GuessRange(stat, value)
    local s = string.lower(stat)

    -- Bornes posees par un addon pour ses propres cles ({ min, max, pas } ; 06/12/2026 :
    -- passifs des natures V2, -1 = valeur de la nature, voir ark_nv2/sh_passifs.lua).
    local ext = ARK_EQ.BornesStats and ARK_EQ.BornesStats[s]
    if istable(ext) and isnumber(ext[1]) and isnumber(ext[2]) and isnumber(ext[3]) then
        return ext[1], ext[2], ext[3]
    end

    -- Hokai no In : cles propres a ce sceau. « chakra » donnait un pas de 5 sur
    -- une valeur de 10, une fraction (1,5) tombait au pas de 1, la bascule 0/1
    -- ouvrait 0 a 100. Noms exacts, aucune autre technique ne les porte.
    if s == "chakra_par_seconde" then return 0, 100, 1 end
    -- Vol d'apparence (10/12/2026) : memes bornes que le code (sub_vol_apparence.lua)
    if s == "vol_stock" then return 1, 5, 1 end
    if s == "vol_portee_main" then return 50, 90, 5 end
    if s == "vol_recharge_prise" then return 1, 120, 1 end
    -- Genjutsu (17/12/2026) : memes bornes que le code (sub_genjutsu.lua)
    if s == "genjutsu_duree" then return 10, 600, 10 end
    -- Pression de chakra (19/12/2026) : memes bornes que le code (sub_aura_rp.lua)
    if s == "aura_duree" then return 10, 120, 5 end
    if s == "genjutsu_rupture" then return 300, 4000, 50 end
    -- Calvaire des Kikaichu : l'etourdissement du reveil, des secondes au dixieme (02/12/2026)
    if s == "reveil_etourdi" then return 0, 10, 0.1 end
    -- Calvaire : l'illusion (cible etourdie) au dixieme, des 0,5 s comme le jeu ; le ralenti est une part (0 a 0,95)
    -- (05/12/2026 : le staff reglait 1,1 et 1,3 s sur un pas de 0,5 et une plage de 0 a 120)
    if s == "illusion_duree" then return 0.5, 10, 0.1 end
    if s == "illusion_ralenti" then return 0, 0.95, 0.01 end
    -- Zone Papillon (22/12/2026) : memes bornes que le code (ark_sv_blocs/autorun/sub_zone_papillon.lua)
    if s == "zp_soin" or s == "zp_poison" then return 0, 100, 1 end
    if s == "zp_chakra" then return 0, 50, 1 end
    if s == "zp_vitesse" then return 1, 2, 0.01 end
    if s == "zp_ralenti" then return 0.05, 1, 0.01 end
    if s == "zp_poison_duree" then return 1, 20, 0.5 end
    if s == "zp_butinage" then return 0, 1, 0.01 end
    if s == "zp_butinage_max" then return 0, 10, 1 end
    -- Jugement de Sable (25/12/2026) : memes bornes que le code (ark_sv_blocs/autorun/sub_jugement_sable.lua). Les deux temps
    -- sont courts : le lanceur est invulnerable jusqu'au bout du vol, 7 s au plus.
    if s == "js_impact" or s == "js_explosion" then return 0, 3000, 5 end
    if s == "js_plafond" then return 0, 5000, 5 end
    if s == "js_part_explosion" then return 0.2, 1, 0.05 end
    if s == "js_annonce" then return 1.5, 2.3, 0.1 end
    if s == "js_compression" then return 1, 2.2, 0.1 end
    if s == "js_projection" then return 0, 1200, 10 end
    -- Nuee papillon (25/12/2026) : memes bornes que le code (ark_sv_blocs/autorun/sub_nuee_papillon.lua)
    if s == "np_vitesse" then return 200, 1000, 10 end
    -- Makai Jujutsu (18/12/2026) : memes bornes que le code (ark_makai_sphere.lua)
    if s == "makai_duree" then return 1, 60, 0.5 end
    if s == "makai_necrose_min" or s == "makai_necrose_max" then return 0, 200, 1 end
    if s == "makai_antisoin" then return 0, 1, 0.05 end
    if s == "makai_rayon_min" or s == "makai_rayon_max" then return 80, 2000, 10 end
    if s == "makai_charge_max" then return 0.2, 10, 0.1 end
    if s == "makai_chakra_seconde" then return 0, 300, 5 end
    if s == "makai_chakra_hausse" then return 0, 3, 0.05 end
    if s == "makai_etourdi_eclat" then return 0.5, 10, 0.1 end
    -- Shakuton : Kajosatsu (shakuton_4, 28/11/2026) : des fractions (part, recharge, bonus) et des secondes courtes
    if s == "kajo_elan" or s == "kajo_etreinte_tic" then return 0.05, 2, 0.01 end
    if s == "kajo_etreinte_duree" then return 0.3, 6, 0.1 end
    if s == "kajo_ruee_distance" then return 200, 3000, 10 end
    if s == "kajo_ruee_vitesse" then return 600, 4000, 50 end
    if s == "kajo_ruee_rayon" then return 30, 250, 5 end
    if s == "kajo_degats_tic" then return 0, 500, 1 end
    if s == "kajo_explosion_degats" then return 0, 3000, 5 end
    if s == "kajo_explosion_rayon" or s == "kajo_rate_rayon" then return 50, 1200, 5 end
    if s == "kajo_zone_part" or s == "kajo_rate_part" or s == "kajo_rate_recharge" then return 0, 1, 0.05 end
    if s == "kajo_bonus_mode" then return 0, 2, 0.05 end
    if s == "kajo_marques_cible" or s == "kajo_marques_zone" then return 0, 20, 1 end
    -- Hyuga : Tigre du Zenith (sub_hyuga_tigre_zenith, 29/11/2026) : fractions, secondes courtes, rayons
    if s == "zenith_portee" then return 200, 4000, 50 end
    if s == "zenith_visee" then return 0.5, 10, 0.1 end
    if s == "zenith_degats" then return 0, 3000, 5 end
    if s == "zenith_rayon" or s == "zenith_rayon_plein" then return 0, 1200, 5 end
    if s == "zenith_part_bord" or s == "zenith_tourbillon_ralenti" or s == "zenith_rate_recharge" then return 0, 1, 0.05 end
    if s == "zenith_bonus_jumeaux" then return 0, 2, 0.05 end
    if s == "zenith_stun" then return 0, 4, 0.1 end
    if s == "zenith_recul" then return 0, 1500, 10 end
    if s == "zenith_tourbillon_duree" then return 0, 8, 0.1 end
    if s == "zenith_tourbillon_rayon" then return 50, 900, 5 end
    if s == "zenith_tourbillon_tic" then return 0.1, 2, 0.05 end
    if s == "zenith_tourbillon_degats" then return 0, 300, 1 end
    -- Inuzuka : Contrainte Infinie (02/12/2026) : fractions de vol de vie, bascule 0/1, secondes courtes
    if s == "ci_duree" then return 10, 300, 5 end
    if s == "ci_vitesse" then return 0, 1, 0.01 end
    if s == "ci_anti_cc" then return 0, 1, 1 end
    if s == "ci_m1_degats" or s == "ci_impact_degats" or s == "ci_tic_degats" then return 0, 1000, 5 end
    if s == "ci_m1_cadence" then return 0.2, 2, 0.05 end
    if s == "ci_m1_portee" then return 60, 300, 5 end
    if s == "ci_vol_m1" or s == "ci_vol_m1_mi" or s == "ci_vol_m1_bas" or s == "ci_vol_bond" then return 0, 1, 0.05 end
    if s == "ci_bond_recharge" then return 3, 120, 1 end
    if s == "ci_bond_portee" then return 150, 1500, 10 end
    if s == "ci_tics" then return 1, 20, 1 end
    if s == "ci_prise_duree" then return 0.5, 6, 0.1 end
    if s == "ci_bond_soin_rate" then return 0, 2000, 10 end
    -- Heritage Ermite Singe (29/11/2026) : des fractions (bonus, esquive, soins recus) avant la regle « soin » (0-5000)
    if s == "singe_bonus_physique" or s == "singe_bonus_jutsu" or s == "singe_esquive" then return 0, 1, 0.01 end
    if s == "singe_soins_recus" then return 0, 2, 0.01 end
    if s == "singe_regen" then return 0, 200, 1 end
    if s == "singe_regen_duree" then return 1, 120, 1 end
    if s == "singe_regen_cycle" then return 1, 600, 1 end
    if s == "enma_pv" then return 100, 20000, 50 end
    if s == "enma_duree" then return 1, 120, 1 end
    if s == "enma_coup_1" or s == "enma_coup_2" or s == "enma_coup_3" then return 0, 2000, 5 end
    if s == "enma_intervalle" then return 0.3, 5, 0.05 end
    if s == "enma_barriere_rayon" then return 60, 250, 5 end
    if s == "singe_ench_degats" then return 0, 5000, 10 end
    if s == "singe_ench_etourdissement" then return 0, 5, 0.1 end
    if s == "singe_ench_portee" then return 0, 600, 10 end
    if s == "singe_ench_rate_recharge" or s == "singe_ench_rate_chakra" then return 0, 1, 0.05 end
    -- Pilon de poulet (sh_pilon.lua) : la bouchee et les crans de silhouette
    if s == "bouchee_delai" then return 0.3, 10, 0.1 end
    if s == "bouchee_duree" or s == "bouchee_morsure" then return 0.1, 4, 0.05 end
    if s == "bouchee_anim_debut" then return 0, 0.95, 0.01 end
    if s == "bouchee_anim_vitesse" then return 0.3, 3, 0.05 end
    if s == "ventre_par_bouchee" then return 0, 5, 1 end
    if s == "corpulence_toutes" or s == "deglutition_toutes" then return 1, 20, 1 end
    if s == "plafond_silhouette" then return 0, 10, 1 end
    if s == "bouchee_penche_y" or s == "bouchee_penche_x" then return -120, 120, 5 end
    -- Rita (arme) : la puissance du soleil (fractions, 0-10 au repli) et le centre de Charge & Fire (pas de 9 sur 90).
    -- Noms propres a Rita ; ses techniques reglent leurs curseurs dans sh_rita.lua (RT.PANEL).
    if s == "midi_bonus" or s == "nuit_mult" then return 0, 2, 0.01 end
    if s == "decalage" then return 0, 400, 5 end
    if s == "aveugle_duree" then return 0, 30, 0.1 end
    -- Sceau de la Centaine : des parts du maximum (0..1), une duree en secondes
    if s == "soin_pv_activation" or s == "soin_chakra_activation" then return 0, 1, 0.01 end
    if s == "regen_pv_par_seconde" or s == "epuisement_chakra_par_seconde" then return 0, 0.5, 0.005 end
    if s == "epuisement_duree" then return 0, 120, 1 end
    -- Taiyogan : les soleils de l'etape 4
    if s == "soleils_nombre" then return 1, 6, 1 end
    if s == "soleils_duree" then return 1, 60, 1 end
    if s == "soleils_cooldown" then return 0, 300, 1 end
    if s == "soleil_degats" then return 0, 2000, 5 end
    if s == "soleil_rayon" then return 20, 600, 5 end
    if s == "soleil_vitesse" then return 200, 5000, 50 end
    if s == "brulure_duree" then return 0, 20, 0.5 end
    if s == "brulure_tick" then return 0.1, 5, 0.1 end
    if s == "brulure_degats" then return 0, 300, 1 end
    if s == "portee_contact" then return 30, 300, 5 end
    if s == "duree_sceau" then return 5, 120, 1 end
    if s == "charge_max" then return 1, 60, 0.5 end
    if s == "perte_sous_controle" then return 0, 10, 0.1 end
    if s == "detonation_si_interrompu" then return 0, 1, 1 end
    if s == "degats_min_interruption" then return 0, 500, 1 end
    if s == "portee_charge" then return 100, 5000, 50 end
    if s == "portee_detonation" then return 100, 10000, 50 end
    if s == "projection" then return 0, 3000, 10 end
    if s == "projection_haut" then return 0, 1500, 10 end
    -- Piece d'Avarice (sh_piece.lua)
    if s == "lancer_leve" or s == "jete_lacher" then return 0, 1.5, 0.02 end
    if s == "lancer_duree" or s == "lancer_montre" then return 0.2, 6, 0.05 end
    if s == "lancer_hauteur" then return 5, 150, 1 end
    if s == "lancer_tours" then return 1, 20, 1 end
    if s == "lancer_delai" or s == "jete_delai" then return 0.2, 15, 0.1 end
    if s == "jete_vitesse" then return 100, 2000, 10 end
    if s == "jete_portee" then return 100, 2000, 10 end
    if s == "jete_max" then return 1, 30, 1 end
    if s == "jete_duree" then return 5, 600, 5 end
    if s == "attrape_rayon" then return 8, 80, 1 end
    if s == "ramasser_portee" then return 40, 250, 5 end
    if string.match(s, "^palier%d_temps$") then return 0, 60, 0.5 end
    if string.match(s, "^palier%d_degats$") then return 0, 5000, 5 end

    -- Komyoton (nouveau kit, 28/10/2026) : cles en francais que les regles
    -- generiques (damage, radius, duration...) ne reconnaissent pas.
    if s == "slow_mult" then return 0.05, 1, 0.01 end
    -- Chidori et Chidori Ketsumei : couches de vitesse en multiplicateur. Au-dela de 1
    -- elles accelerent, a partir de 5 elles deviennent un bonus a plat (sv_speed.lua).
    if s == "post_hit_slow_mult" or s == "fatigue_slow_mult" then return 0.05, 1, 0.01 end
    if s == "charge_time" then return 0.1, 5, 0.05 end
    if s == "max_allies" then return 1, 16, 1 end
    if s == "battements" then return 0, 15, 1 end
    if s == "ecart" then return 0, 1, 0.05 end
    if s == "virage" then return 0, 3600, 10 end
    -- Grand Aoda (18/11/2026) : toucher et pilotage de l'invocation pilotable. Distances en
    -- unites du modele (x echelle en jeu), angles en degres, rotations en degres par seconde.
    if s == "rayon_segment" or s == "contact_corps" or s == "relief" then return 0, 800, 5 end
    if s == "cone_visee" then return 0, 120, 1 end
    if s == "tourne" or s == "tourne_coup" then return 30, 1440, 10 end
    if s == "camera_suivi" or s == "camera_suivi_z" then return 0, 1, 0.05 end
    if s == "camera_lissage" then return 0.01, 1, 0.01 end
    if s == "chute_max" then return 20, 1000, 10 end
    if s == "hauteur_onde" then return 100, 5000, 50 end
    if s == "marque_duree" or s == "bouclier_duree" then return 0.5, 60, 0.5 end
    -- duree d'une forme (Forme du Demon : 60 s ne suffisait pas, Toshi veut 5 min). Le chien de garde de la
    -- forme coupe de toute facon a 600 s (_forme_pilotable.lua, duree_max).
    if s == "duree" then return 0.5, 600, 0.5 end
    if s == "bouclier" then return 0, 2000, 5 end
    if s == "degats" or s == "degats_eclat" or s == "degats_par_tick" or s == "degats_pique" or s == "retombee_degats" then return 0, 2000, 1 end
    if s == "soin_par_tick" or s == "soin_pique" then return 0, 5000, 1 end
    if s == "rayon" or s == "rayon_pique" or s == "rayon_gardiennes" or s == "retombee_rayon" then return 0, 5000, 10 end
    if s == "portee" or s == "largeur" then return 50, 6000, 10 end
    if s == "vitesse" or s == "vitesse_plane" or s == "vitesse_pique" then return 0, 5000, 10 end
    if s == "bond_force" or s == "battement_force" or s == "recul" or s == "recul_pique" or s == "retombee_recul" then return 0, 3000, 10 end
    -- Miroir du Souverain (24/11/2026) : les regles generiques tombaient a cote des valeurs par defaut (0,75 au pas de
    -- 0,5 ; 1,4 au pas de 1 ; 95 au pas de 9 ; 125 au pas de 6 ; 35 au pas de 3 ; 90 au pas de 4 ; 65 au pas de 6 ;
    -- 950 au pas de 47 ; 25 au pas de 2), ouvraient une fraction jusqu'a 11 ou une distance jusqu'a 20 000. Noms exacts,
    -- aucune autre arme ni technique ne les porte. garde_angle reste a la regle generique (le
    -- Chastiefol le porte aussi) ; garde_brisee a sa regle plus bas.
    if s == "degainer_duree" then return 0, 3, 0.05 end
    if s == "poussee_recharge" then return 0, 10, 0.1 end
    if s == "garde_ralenti" or s == "vague_recul_perte" then return 0, 1, 0.01 end
    if s == "garde_reprise" then return 0, 500, 1 end
    if s == "poussee_portee" then return 0, 400, 5 end
    if s == "parfaite_distance" then return 0, 1500, 10 end
    if s == "dome_rayon" then return 0, 600, 5 end
    if s == "dome_recharge" then return 0, 300, 1 end
    if s == "vague_degats" then return 0, 2000, 1 end
    if s == "vague_angle" then return 0, 180, 1 end
    -- v4 (25/11/2026) : la vague chasse loin (600 / 300, recul au tic suivant : 12-15 m), le dome a une vraie reserve (1500 + 0,25 x PV max) et tient
    -- 12 s, la garde a un front qui suit l'adversaire, le bouclier sorti donne une resistance (fraction, bornee a 0,9)
    if s == "vague_recul" then return 0, 6000, 10 end
    if s == "vague_recul_haut" then return 0, 2000, 10 end
    if s == "dome_pv" then return 0, 20000, 50 end
    if s == "dome_pv_part" then return 0, 2, 0.01 end
    if s == "dome_duree" then return 0, 60, 0.5 end
    if s == "resistance_main" then return 0, 0.9, 0.01 end
    if s == "garde_suivi_portee" then return 0, 1500, 10 end
    if s == "garde_suivi_vitesse" then return 0, 1440, 10 end
    -- Chastiefol (24/11/2026) : le repli generique donnait un pas de 8 au demi-angle de la fauche (85 inatteignable),
    -- de 9 a la hauteur (95), de 2 a la jauge de reprise (25) et de 1 a l'allonge (1,3). Noms exacts, propres a la
    -- lance. Les lames : le rendu en prepare 24 (sh_chastiefol.lua borne a 3-24), le curseur ne promet pas plus.
    if s == "estoc_cone" or s == "fauche_cone" or s == "envol_cone" then return 0, 180, 1 end
    if s == "estoc_allonge" or s == "moulinet_allonge" then return 0, 5, 0.05 end
    if s == "coups_hauteur" then return 0, 500, 5 end
    if s == "lames" then return 3, 24, 1 end
    -- etourdissement a la casse de la garde, en secondes : 1,6 (Chastiefol) et 1,8 (Miroir du Souverain), meme sens
    -- pour les deux ; le repli generique donnait un pas de 1
    if s == "garde_brisee" then return 0, 20, 0.05 end
    -- demi-angle de la garde, en degres (Chastiefol et Miroir) : a 100 (Miroir v4), le repli generique ouvrait 0-5000
    if s == "garde_angle" then return 0, 180, 1 end
    -- Chastiefol (26/11/2026) : la garde tenue sans limite (0 par defaut : le repli generique n'aurait rien ouvert), la
    -- fenetre d'une attaque, la hauteur du repos
    if s == "garde_limite" then return 0, 120, 0.5 end
    if s == "garde_fenetre_attaque" then return 0, 5, 0.05 end
    if s == "repos_hauteur" then return 0, 200, 1 end

    -- Categorie Katsuyu (24/11/2026) : le repli generique donnait un pas de 1 a un etourdissement de 2,4666 s ou a un
    -- tic de 1 s, de 28 a une portee de 560, de 3 a un demi-angle de 35, et bornait a 5 un soin a 0 par defaut.
    -- Noms exacts. etourdissement, soin, cone, hauteur, avant, portee_cible et arrivee_silence servent aussi ailleurs, avec le
    -- meme sens (secondes, PV, demi-angle, unites) : leurs bornes couvrent les anciennes.
    if s == "etourdissement" then return 0, 20, 0.01 end
    if s == "soin" or s == "heal_on_cast" then return 0, 5000, 1 end
    if s == "arrivee_silence" then return 0, 100, 0.05 end
    if s == "cone" or s == "cone_cible" or s == "cone_guidage" or s == "cone_vol"
        or s == "centre_cone_guidage" or s == "centre_cone_vol" then return 0, 180, 1 end
    if s == "hauteur" then return 0, 5000, 1 end
    if s == "avant" then return 0, 500, 0.5 end
    if s == "bond" then return 0, 400, 1 end
    if s == "globes" then return 1, 9, 1 end
    if s == "ecart_globes" then return 0, 60, 1 end
    if s == "vitesse_mult_globes" then return 0.1, 5, 0.05 end
    if s == "gravite" then return 0, 3000, 1 end
    if s == "globe_vie" or s == "centre_vie" then return 0.1, 8, 0.1 end
    if s == "portee_point" then return 50, 5000, 10 end
    if s == "portee_cible" then return 0, 15000, 10 end
    if s == "ralenti_lanceur" then return 0.05, 1, 0.01 end
    if s == "induction" or s == "induction_vol" or s == "centre_induction" or s == "centre_induction_vol" then return 0, 1, 0.01 end
    if s == "tic" then return 0.2, 10, 0.1 end
    if s == "part_tic" then return 0, 1, 0.01 end
    if s == "hauteur_zone" then return 0, 5000, 10 end
    if s == "recharge_acide" or s == "recharge_saut" then return 0, 60, 0.1 end
    if s == "rayon_m1_2" then return 0, 800, 5 end
    if s == "zone_arrivee" or s == "zone_m1_3" or s == "zone_reception" or s == "zone_explosion" then return 0, 5000, 10 end
    if s == "gouttes" then return 0, 24, 1 end
    if s == "goutte_rayon" then return 0, 200, 1 end
    -- 3 par defaut : la regle « chakra » donnait un pas de 5
    if s == "chakra_par_limace" then return 0, 1000, 1 end

    -- Vitesse d'attaque en fraction (0.2 = coups 20 % plus rapides). Avec 0 par
    -- defaut, la regle generale ouvrait 0 a 5, soit jusqu'a six fois plus vite.
    if s == "attack_speed" then
        return 0, 2, 0.01
    end

    -- Ralentissement exprime en POURCENTAGE (et non en multiplicateur comme la
    -- cle `slow` du reste du jeu). Sans cette regle, une valeur par defaut de 0
    -- donnait un curseur borne a 5 : le brouillard de sang etait donc reglable
    -- entre 0 et 5 % de ralentissement, ce qui passait pour « la stat ne marche
    -- pas ».
    --
    -- Les Kekkei Genkai l'ecrivent en FRACTION (Dragon et Patinoire de glace,
    -- ronces, roues : 0.45 = -45 %). Au pas de 1, le curseur sautait de 0 a 1,
    -- soit de « aucun ralentissement » a « immobile ». Une fraction garde un
    -- curseur 0-1 au centieme ; 0 et les pourcentages gardent le 0-100.
    -- Rempart de glace : une part verticale et un delai en dixiemes de seconde.
    -- Sans regle, « cooldown » ouvrait 0-300 au pas de 1 (0.4 devenait 0 ou 1).
    if s == "bump_lift" or s == "bump_cooldown" then return 0, 3, 0.05 end
    -- Patinoire : un frottement (1 = normal) et un nombre de plaques plafonne a 20.
    if s == "glisse_friction" then return 0, 1, 0.01 end
    if s == "zone_count" then return 1, 20, 1 end

    if s == "slow_percent" and value > 0 and value < 1 then
        return 0, 1, 0.01
    end
    if s == "slow_percent" then
        return 0, 100, 1
    end
    -- Bonus de vitesse en POURCENT (Instinct Sauvage, 07/11/2026).
    if s == "vitesse_pourcent" then
        return 0, 100, 1
    end

    -- Cout en pourcentage du chakra max (0 = la valeur directe s'applique).
    if s == "chakra_cost_pct" then
        return 0, 100, 0.5
    end

    -- Immunite CC accordee au cast (secondes)
    if s == "anti_cc" then
        return 0, 30, 0.5
    end

    -- Bascules 0/1 du teleport Fuma. Sans regle dediee, le repli generique
    -- donnait un curseur 0-100 pour deux valeurs qui n'en acceptent que deux.
    if s == "auto_teleport" or s == "auto_teleport_damage" then
        return 0, 1, 1
    end
    -- Cadence de relance (sec) et rayon de degagement (HU) du meme teleport :
    -- le repli generique tombait sur un pas de 1 pour l'une et sur la regle
    -- "radius" pour l'autre. AVANT les blocs generiques.
    if s == "auto_teleport_retry" then
        return 0, 2, 0.05
    end
    if s == "teleport_clearance_radius" then
        return 0, 256, 4
    end

    -- Maintien du dome de barriere : peut durer des HEURES (12 h max), la regle
    -- generique "duration" plafonnerait a value*5. AVANT le bloc generique.
    if string.find(s, "dome_hold_duration", 1, true) then
        return 0, 43200, 30
    end

    -- Soins a plat (PV fixes, Komyoton et consorts) : la regle generique
    -- plafonne le curseur a dix fois la valeur par defaut — 45 PV donnait un
    -- maximum de 450, atteint des qu'on veut regler large. Plafond fixe haut,
    -- pas de 1. Le garde "count" ecarte ally_heal_tick_count, qui est un
    -- NOMBRE de ticks et n'a rien a faire sur cette echelle, et "cap" ecarte
    -- ally_heal_max_hp_cap, qui est une FRACTION 0-1 (plafond en % des PV max).
    if (string.find(s, "ally_heal", 1, true)
            and not string.find(s, "count", 1, true)
            and not string.find(s, "cap", 1, true))
        or s == "heal_per_tick" or s == "heal" then
        return 0, 5000, 1
    end

    -- PV propres d'une forme (transformations geantes). La regle generique
    -- "bonus" plus bas la prenait pour un multiplicateur : pas de 0,01 sur un
    -- curseur de 0 a 50 000, inreglable. Plafond garde a dix fois la valeur
    -- (50 000 au moins) pour ne rogner aucun override deja enregistre.
    if s == "health_bonus" then
        return 0, math.max(50000, (tonumber(value) or 0) * 10), 50
    end

    -- Taille des effets visuels (tornades) : multiplicateur fin autour de 1.
    -- La regle generique "scale" n'existe pas et "damage"/"radius" ne matchent
    -- pas — le repli final donnerait un pas de 1, inutilisable pour 1.5.
    if string.find(s, "fx_scale", 1, true) then
        return 0.5, 4, 0.1
    end

    -- Chance d'esquive en POURCENTAGE. La regle generique "dodge" plus bas la
    -- traiterait comme un multiplicateur : curseur jusqu'a dix fois la valeur
    -- (1000 % pour un defaut a 100) et pas de 0,01 — inutilisable. Toutes les
    -- cles dodge_chance du projet sont bien des pourcentages 0-100.
    if string.find(s, "dodge_chance", 1, true) then
        return 0, 100, 1
    end

    -- Multiplicateur de degats (ex : caster_damage_amp de la Transposition).
    -- Sans cette regle, "damage" l'attrape : pas de 1 sur une valeur de 1.75,
    -- le slider ne peut alors exprimer que des entiers.
    if string.find(s, "damage_amp", 1, true) then
        return 0, 10, 0.05
    end

    -- Tolerance de visee en METRES autour du rayon ou du point vise (genjutsu
    -- Uchiha, Kotoamatsukami, Chute de l'Esprit, Loups de Boue...). Valeurs de
    -- 2,2 a 5 : le repli generique donnait un pas de 1, incapable d'ecrire 2,4.
    if s == "aim_tolerance_meters" then
        return 0.25, 10, 0.1
    end

    -- Delai avant la sequence de reprise (QTE) : une seconde environ, a regler
    -- au dixieme. Le repli generique donnait un pas de 1.
    if s == "qte_delay" then
        return 0, 5, 0.1
    end

    -- Mains de la Foret et geste de la vague (Yoko, Shinobu) : fractions de seconde.
    if s == "delai_apparition" then return 0.25, 5, 0.05 end
    if s == "delai_saisie" then return 0.1, 3, 0.05 end
    if s == "animvitesse" then return 0.5, 5, 0.1 end
    if s == "animmini" then return 0, 3, 0.05 end

    -- Verrous d'animation courts (secondes, valeurs ~1.x) : le repli generique
    -- donnait un pas de 1, incapable de regler 1.2 ou 1.4.
    if string.find(s, "cast_lock", 1, true) or string.find(s, "anim_lock", 1, true) then
        return 0, 10, 0.1
    end

    -- Kenjutsu Expert : cles citees exactement. Les regles generiques tombaient
    -- a cote des valeurs par defaut — tempo 1.4 et impact_time 5.8 au pas de 1,
    -- hitstun 0.08 au pas de 0.1, grab_range 165 et behind_distance 90 au pas
    -- de 50 : toucher le curseur arrondissait la valeur. grab_range sert aussi
    -- aux clans (160-180), dans la plage.
    if s == "tempo" then
        return 0.5, 3, 0.05
    end
    if s == "impact_time" then
        return 0, 30, 0.05
    end
    if s == "hitstun" or s == "final_stun" then
        return 0, 3, 0.01
    end
    if s == "grab_range" or s == "behind_distance" then
        return 0, 600, 5
    end
    if s == "launch_lift" then
        return 0, 1000, 5
    end

    -- Stats spécifiques Bubulle
    if string.find(s, "hoverheight", 1, true) then
        return 0, 300, 5
    end
    if string.find(s, "firedelay", 1, true) then
        return 0.05, 5.0, 0.05
    end
    if string.find(s, "dmgthreshold", 1, true) then
        return 0, 5000, 25
    end
    if string.find(s, "regeninterval", 1, true) then
        return 0.1, 10, 0.1
    end
    if string.find(s, "bulletchakradrain", 1, true) then
        return 0, 200, 5
    end

    if string.find(s, "chakra_per_hit", 1, true)
        or string.find(s, "damage_per_hit", 1, true)
        or string.find(s, "bonus_damage_per_tenketsu", 1, true)
        or string.find(s, "tenketsu_dmg_bonus", 1, true) then
        return 0, math.max(20.0, (tonumber(value) or 0) * 10), 0.01
    end

    if s == "damage_percent" or string.find(s, "damage_percent", 1, true) then
        return 0, 2.0, 0.005
    end

    if s == "physical_damage_bonus" or string.find(s, "physical_damage_bonus", 1, true) then
        local v = tonumber(value) or 0
        return 0, math.max(2.0, v * 20), 0.1
    end

    if string.find(s, "damage_bonus", 1, true) then
        local v = tonumber(value) or 0
        return 0, math.max(2.0, v * 20), 0.01
    end

    if s == "move_speed_bonus" or string.find(s, "move_speed_bonus", 1, true) then
        local v = tonumber(value) or 0
        return 0, math.max(2.0, v * 20), 0.01
    end

    if s == "speed_bonus" or string.find(s, "speed_bonus", 1, true) then
        local v = tonumber(value) or 0
        return 0, math.max(2000, v * 5), 10
    end

    if string.find(s, "absorption_ratio", 1, true) then
        return 0, 1, 0.01
    end

    -- Part des projectiles verrouilles sur la cible visee : FRACTION 0-1, clampee
    -- a [0,1] par le code appelant. Aucune regle ne la matchait, le repli generique
    -- donnait un curseur 0-100 pas de 1 : le panel ne pouvait exprimer que "rien"
    -- (0) ou "tout" (1 et au-dela, tout ramene a 1 par le clamp), jamais la
    -- fraction pour laquelle la cle a ete creee. Meme forme qu'absorption_ratio.
    if string.find(s, "focus_share", 1, true) then
        return 0, 1, 0.05
    end

    -- Part de la resistance de la cible ignoree : FRACTION 0-1, bornee a [0,1] par
    -- CombatDamage:Apply. Aucune regle ne la matchait : le repli generique ouvrait
    -- 0 a 20 fois la valeur par defaut (0-7, 0-10, 0-13 pour les Lions Jumeaux) ;
    -- les curseurs pousses au bout donnaient 100 % de penetration a tous les
    -- niveaux, sans que le panel le montre (16/10/2026). Meme forme qu'absorption_ratio.
    if string.find(s, "resist_penetration", 1, true) then
        return 0, 1, 0.01
    end

    -- Part de la vitesse de marche laissee pendant une technique (0 = fige,
    -- 1 = marche normale). Sous le nom move_speed, la regle "speed" donnait un
    -- curseur 0-10000 au pas de 50 : le panel ne savait regler que "fige" ou
    -- "marche entiere", jamais la part voulue. Cle citee exactement.
    if s == "walk_share" then
        return 0, 1, 0.05
    end

    -- Demi-angle du cone d'acquisition, en DEGRES. Le repli generique donnait
    -- 0-320 pas de 3 : le defaut 32 n'etait meme pas atteignable, et un demi-angle
    -- au-dela de 90 accepte des cibles situees DERRIERE le lanceur.
    -- Cle citee exactement, pas de find sur "cone" : aim_cone est un COSINUS (0.88)
    -- que cette plage rendrait inreglable, et cone_angle / cone_degrees sont des
    -- cles deja en service dont les overrides enregistres seraient silencieusement
    -- clampes par ApplyOverrides si on retrecissait leur plage maintenant.
    if s == "target_cone" then
        return 0, 90, 1
    end
    if string.find(s, "max_stored", 1, true) then
        return 0, 10000, 100
    end
    if string.find(s, "release_dmg_mult", 1, true) then
        return 0, 5, 0.05
    end
    if string.find(s, "range_bonus", 1, true) then
        return 0, 100, 1
    end
    if string.find(s, "hull_bonus", 1, true) then
        return 0, 30, 1
    end

    -- Multiplicateurs et fractions de degats (damage_mult, damage_multiplier,
    -- per_target_damage_mult, buffs.damage_mult des Portes...). La regle "damage"
    -- juste en dessous les prenait pour des degats a plat : plage 0-2000, pas de 1.
    -- Le curseur ne savait ecrire que des entiers : x1.25 devenait 1 ou 2, et 0.30
    -- devenait 0 ou 1. C'est ainsi que le Berserker taijutsu s'est retrouve a x1
    -- (aucun bonus) au niveau 5. Meme forme que damage_amp plus haut.
    if string.find(s, "damage_mult", 1, true) then
        return 0, math.max(10, (tonumber(value) or 0) * 5), 0.01
    end

    -- Cout en chakra des techniques de taijutsu. Sans regle, le repli generique
    -- partait de la valeur par defaut : 0 donnait un curseur 0-5 (Berserker, Portes),
    -- et 41 un pas de 4 qui ne tombait jamais sur 41. Plage qui ne retrecit pour
    -- aucune cle existante (toutes <= 80), pas de 1.
    if string.find(s, "stamina_cost", 1, true) then
        return 0, math.max(1000, (tonumber(value) or 0) * 10), 1
    end

    if string.find(s, "damage") or string.find(s, "degats") then
        return 0, math.max(2000, value * 10), math.max(1, math.floor(value / 20))
    elseif string.find(s, "cooldown") or string.find(s, "cd") then
        return 0, math.max(300, value * 5), 1
    elseif string.find(s, "chakra") and string.find(s, "cost") then
        return 0, math.max(1000, value * 5), 5
    elseif string.find(s, "chakra") then
        return 0, math.max(1000, value * 5), 5
    elseif string.find(s, "radius") or string.find(s, "aoe") then
        return 0, math.max(2000, value * 5), 10
    elseif string.find(s, "speed") and not string.find(s, "mult") then
        return 0, math.max(10000, value * 5), 50
    elseif string.find(s, "stun") or string.find(s, "slow_dur") then
        return 0, math.max(30, value * 5), 0.1
    elseif string.find(s, "duration") or string.find(s, "dur") then
        return 0, math.max(120, value * 5), 0.5
    elseif string.find(s, "knockback") or string.find(s, "force") or string.find(s, "velocity") then
        return 0, math.max(5000, value * 5), 50
    elseif string.find(s, "mult") or string.find(s, "resistance") or string.find(s, "dodge") or string.find(s, "bonus") then
        return 0, math.max(10.0, value * 10), 0.01
    elseif string.find(s, "count") or string.find(s, "marks") or string.find(s, "ticks") or string.find(s, "hits") or string.find(s, "targets") then
        return 0, math.max(100, value * 10), 1
    elseif string.find(s, "tick_rate") or string.find(s, "interval") then
        return 0.01, math.max(10.0, value * 10), 0.01
    elseif string.find(s, "model_z_offset", 1, true) then
        return -2000, 2000, 1
    elseif string.find(s, "wireframe", 1, true) then
        return 0, 1, 1
    elseif string.find(s, "model_scale", 1, true) then
        return 0.05, math.max(5, (tonumber(value) or 1) * 4), 0.05
    elseif string.find(s, "scale") then
        return 0, math.max(500, value * 10), 0.5
    elseif string.find(s, "range") or string.find(s, "distance") or string.find(s, "dist") then
        return 0, math.max(20000, value * 5), 50
    end

    if value >= 100 then
        return 0, math.max(value * 10, 5000), math.max(1, math.floor(value / 20))
    elseif value >= 1 then
        return 0, math.max(value * 10, 100), math.max(1, math.floor(value / 10))
    else
        return 0, math.max(5, value * 20), 0.01
    end
end

-- Champs structurels au niveau du jutsu (pas par niveau) : rang, prérequis, etc.
-- Le 7e élément de Definitions[key] = liste d'options (enum) ; nil = numérique.
ARK_EQ.RANK_OPTIONS  = { "E", "D", "C", "B", "A", "S", "SS" }
ARK_EQ.GRADE_OPTIONS = { "genin", "genin_confirme", "chunin", "kakunin", "tokubetsu_jonin", "jonin", "commandant_jonin", "kage", "sannin" }
-- Affinité élémentaire du jutsu, lue par ARK_NATURE (gemmes de nature).
-- "(auto)" = déduit de l'appartenance à JUTSU_SKILL_TREES[<nature>], ce qui
-- couvre les 5 arbres de nature. Les jutsus de clan / KG / sub-jutsu n'ont
-- aucune nature en config : c'est ici qu'on les rattache, à chaud.
ARK_EQ.NATURE_OPTIONS = { "(auto)", "(aucune)", "Katon", "Suiton", "Doton", "Raiton", "Futon" }
-- Signes (mudras) d'une technique (07/12/2026, Slayn : « dans le panel equilibrage, on puisse adapter la vitesse a laquelle un mudra
-- est lance sur une technique et si elle possede un mudra ou non. Et aussi mettre les plusieurs styles de mudra »). Lus par
-- ark_natures_v2/lua/ark_mudras (ARK_E, aucun patch d'arbre). La liste des styles est REMPLIE par ark_mudras/sh_ark_mudras.lua
-- (M.DeclarerStyle), avant ou apres ark_core : globale partagee, et les options de chaque technique pointent sur cette meme table.
ARK_EQ.SIGNES_OPTIONS = { "(auto)", "oui", "non" }
ARK_SIGNES_STYLES_IDS = ARK_SIGNES_STYLES_IDS or { "(auto)" }
ARK_EQ.STYLES_SIGNES = ARK_SIGNES_STYLES_IDS

function ARK_EQ.RegisterJutsuFields(tree, techId, techData, cat)
    if type(techData) ~= "table" then return end
    local techName = techData.name or techId

    local function reg(field, value, mn, mx, step, options, label, noRef)
        local key = techId .. "_" .. field
        if not ARK_EQ.Definitions[key] then
            ARK_EQ.Definitions[key] = { value, cat, techName .. " — " .. label, mn, mx, step, options }
        else
            ARK_EQ.Definitions[key][2] = cat
            ARK_EQ.Definitions[key][3] = techName .. " — " .. label
            ARK_EQ.Definitions[key][7] = options
        end
        if not noRef then
            ARK_EQ._TechRefs[key] = { tree = tree, techId = techId, isJutsuField = true, field = field, techName = techName }
        end
    end

    if type(techData.rank) == "string" then
        reg("rank", techData.rank, 0, 0, 0, ARK_EQ.RANK_OPTIONS, "Rang")
    end
    if type(techData.prereq_grade) == "string" then
        reg("prereq_grade", techData.prereq_grade, 0, 0, 0, ARK_EQ.GRADE_OPTIONS, "Grade requis")
    end
    if type(techData.skill_point_cost) == "number" then
        reg("skill_point_cost", techData.skill_point_cost, 0, 20, 1, nil, "Cout points de competence")
    end
    if type(techData.max_level) == "number" then
        local nLevels = 0
        if type(techData.levels) == "table" then for _ in pairs(techData.levels) do nLevels = nLevels + 1 end end
        if nLevels < 1 then nLevels = math.max(1, techData.max_level) end
        reg("max_level", techData.max_level, 1, nLevels, 1, nil, "Niveau max")
    end
    if type(techData.prereq_jutsu) == "string" and techData.prereq_jutsu ~= "" then
        local opts = { "(aucun)" }
        for sid, sdata in pairs(tree) do
            if type(sdata) == "table" and sdata.levels and sid ~= techId then
                opts[#opts + 1] = sid
            end
        end
        reg("prereq_jutsu", techData.prereq_jutsu, 0, 0, 0, opts, "Jutsu prerequis")
    end
    -- Type de dégâts : champ "virtuel" (lu directement dans CombatDamage:Apply via
    -- ARK_EQ.Values), pas de ref/patch d'arbre. Défaut "(auto)" = comportement d'origine.
    reg("damage_type", "(auto)", 0, 0, 0, { "(auto)", "jutsu", "physical", "taijutsu", "kenjutsu" }, "Type de degats", true)
    -- Nature (gemmes) : champ "virtuel" lui aussi (lu par ARK_NATURE.Resolve via
    -- ARK_EQ.Values, aucun patch d'arbre). Defaut "(auto)".
    reg("gem_nature", "(auto)", 0, 0, 0, ARK_EQ.NATURE_OPTIONS, "Nature (gemmes)", true)
    -- Mudras (signes), champs virtuels eux aussi (lus par ark_mudras via ARK_E), un seul reglage pour tous les niveaux :
    -- actif (auto) = regle commune ; vitesse = multiplicateur par-dessus la duree du rang (mudras_rang_*), 2 = deux fois plus vite ;
    -- style (auto) = selon la nature, le clan ou le rang de la technique.
    reg("mudra_actif", "(auto)", 0, 0, 0, ARK_EQ.SIGNES_OPTIONS, "Mudra : actif ((auto) = regle commune, oui = toujours, non = jamais)", true)
    reg("mudra_vitesse", 1, 0.25, 4, 0.05, nil, "Mudra : vitesse (1 = duree du rang, 2 = deux fois plus vite, 0,5 = deux fois plus lent)", true)
    reg("mudra_style", "(auto)", 0, 0, 0, ARK_EQ.STYLES_SIGNES, "Mudra : style d'animation ((auto) = selon la nature ou le rang)", true)
end

-- ════════════════════════════════════════════════════════════════════════════
--  CINQ NIVEAUX POUR TOUTES LES TECHNIQUES (17/10/2026, demande de Slayn)
-- ════════════════════════════════════════════════════════════════════════════
--
--  206 techniques sur 441 avaient moins de cinq niveaux (subjutsu, clans, KG,
--  taijutsu, kenjutsu, medical). On les complete ICI, a l'enregistrement de leur
--  arbre, et non dans les fichiers de config : c'est le seul point par lequel passe
--  chaque arbre (au chargement des configs partagees, cote client comme serveur,
--  puis a la reprise du store serveur). Les copies serveur (ARK_*_SV.Config) sont
--  faites au tick suivant : elles heritent des niveaux ajoutes.
--
--  UN NIVEAU AJOUTE EST UNE COPIE DU DERNIER NIVEAU ECRIT, marquee `a_configurer`.
--  Il ne donne donc rien de plus tant que les equilibreurs ne l'ont pas regle : pas
--  de puissance inventee. Ses reglages s'affichent dans l'onglet « A CONFIGURER »
--  du panel jusqu'a ce que l'un d'eux soit pose.
--
--  ET IL SUIT SON NIVEAU SOURCE. Si le niveau 3 est regle au panel, un niveau 4 encore
--  vierge doit valoir le niveau 3 EN VIGUEUR, pas celui du fichier — sinon monter
--  d'un niveau ferait perdre le reglage. D'ou ARK_EQ.SuivreNiveauxAjoutes (arbre) et
--  le repli de ApplyEQToLevelConfig (copies serveur).
ARK_EQ.NIVEAUX_MIN = 5
ARK_EQ.NiveauxAjoutes = ARK_EQ.NiveauxAjoutes or {}

function ARK_EQ.CompleterNiveaux(tree)
    if type(tree) ~= "table" then return 0 end
    local n = 0
    for techId, t in pairs(tree) do
        -- `niveau_unique` : une technique sans progression (celles d'une arme unique, Rita) que le jeu lit
        -- toujours au niveau 1. Des niveaux 2 a 5 n'y seraient que des reglages morts au panel.
        if type(t) ~= "table" or t.retiree or t.niveau_unique or type(t.levels) ~= "table" then continue end
        local nb = #t.levels
        if nb >= 1 and nb < ARK_EQ.NIVEAUX_MIN and type(t.levels[nb]) == "table" then
            for lvl = nb + 1, ARK_EQ.NIVEAUX_MIN do
                local copie = table.Copy(t.levels[nb])
                copie.a_configurer = true
                copie.copie_du_niveau = tostring(nb)   -- texte : ne doit pas devenir un reglage
                t.levels[lvl] = copie
                ARK_EQ.NiveauxAjoutes[#ARK_EQ.NiveauxAjoutes + 1] = { tree = tree, techId = techId, lvl = lvl, src = nb }
            end
            n = n + 1
        end
        -- Le plafond suit, sans jamais baisser un max_level plus haut que cinq.
        -- Sauf plafond pose au panel (`<tech>_max_level`) : il prime. Le relever ici
        -- l'annulait cote serveur a chaque nouvel enregistrement de l'arbre
        -- (EnsureRegistered), alors que le client le gardait.
        local plafond = ARK_EQ.Values and tonumber(ARK_EQ.Values[techId .. "_max_level"])
        if plafond then
            t.max_level = math.max(1, math.min(math.floor(plafond), #t.levels))
        elseif #t.levels >= ARK_EQ.NIVEAUX_MIN and (type(t.max_level) ~= "number" or t.max_level < ARK_EQ.NIVEAUX_MIN) then
            t.max_level = ARK_EQ.NIVEAUX_MIN
        end
    end
    return n
end

--- Un niveau ajoute vierge recopie son niveau source en vigueur ; un reglage pose au
--- panel sur le niveau ajoute lui-meme l'emporte toujours.
function ARK_EQ.SuivreNiveauxAjoutes()
    local V = ARK_EQ.Values or {}
    for _, e in ipairs(ARK_EQ.NiveauxAjoutes) do
        local t = e.tree and e.tree[e.techId]
        local dst = t and t.levels and t.levels[e.lvl]
        local src = t and t.levels and t.levels[e.src]
        if type(dst) ~= "table" or type(src) ~= "table" then continue end
        for stat, v in pairs(src) do
            if type(v) == "number" then
                if V[e.techId .. "_" .. stat .. "_lv" .. e.lvl] == nil then dst[stat] = v end
            elseif type(v) == "table" and type(dst[stat]) == "table" then
                for sub, sv in pairs(v) do
                    if type(sv) == "number" and V[e.techId .. "_" .. stat .. "_" .. sub .. "_lv" .. e.lvl] == nil then
                        dst[stat][sub] = sv
                    end
                end
            end
        end
    end
end

--- Le niveau ajoute a-t-il deja un reglage pose au panel ? Alors il quitte « A CONFIGURER ».
local function NiveauDejaRegle(techId, lvl, lvlData)
    local V = ARK_EQ.Values or {}
    for stat, v in pairs(lvlData) do
        if type(v) == "number" and V[techId .. "_" .. stat .. "_lv" .. lvl] ~= nil then return true end
        if type(v) == "table" then
            for sub, sv in pairs(v) do
                if type(sv) == "number" and V[techId .. "_" .. stat .. "_" .. sub .. "_lv" .. lvl] ~= nil then return true end
            end
        end
    end
    return false
end

--- Tous les arbres connus, au cas ou l'un d'eux n'aurait pas ete enregistre a son chargement
--- (ordre de chargement cote client). Sans effet sur un arbre deja complete.
function ARK_EQ.CompleterTousLesArbres()
    local n = ARK_EQ.CompleterNiveaux(SUB_JUTSU_TREE)
    for _, a in pairs(JUTSU_SKILL_TREES or {}) do n = n + ARK_EQ.CompleterNiveaux(a) end
    for _, a in pairs(ARK_KEKKEI_GENKAI_TREES or {}) do n = n + ARK_EQ.CompleterNiveaux(a) end
    for _, c in pairs(CLASS_SKILL_TREES or {}) do if type(c) == "table" then n = n + ARK_EQ.CompleterNiveaux(c.jutsus) end end
    n = n + ARK_EQ.CompleterNiveaux(TAIJUTSU_TREE)
    n = n + ARK_EQ.CompleterNiveaux(BUKIJUTSU_TREE)
    n = n + ARK_EQ.CompleterNiveaux(KENJUTSU_TREE)
    n = n + ARK_EQ.CompleterNiveaux(KENJUTSU_EXPERT_TREE)
    for _, c in pairs(ARK_CLANS or {}) do if type(c) == "table" then n = n + ARK_EQ.CompleterNiveaux(c.jutsu_tree) end end
    return n
end
--  LES ARBRES QUI SE CHARGENT AVANT ARK_EQ (27/11/2026, Toshi : « ça me remet level 1 »).
--
--  Les autorun passent par ordre de NOM DE FICHIER : ark_kekkei_genkai_init.lua
--  passe avant sh_ark_core.lua, qui cree ARK_EQ. La config KG ne s'enregistre donc
--  pas a son chargement (`if ARK_EQ`), et les classes ne s'enregistrent jamais cote
--  client. Le serveur rattrape tout (EnsureRegistered), le client non : aucune
--  reference pour leurs champs de technique, et ApplyOverrides ne pouvait poser
--  ni le plafond, ni le grade, ni le cout du panel. Le Kuton (rang S et palier
--  kakunin, alors plafonnes a 1 au panel ; releves a 5 depuis le 08/12) affichait
--  5 niveaux, le bouton partait, le serveur refusait, et la technique retombait
--  au niveau 1.
--
--  Appele cote client a l'arrivee des reglages, juste avant ApplyOverrides. Un
--  arbre deja enregistre n'est pas repris (memes categories que EnsureRegistered).
ARK_EQ._ArbresEnregistres = ARK_EQ._ArbresEnregistres or setmetatable({}, { __mode = "k" })
function ARK_EQ.EnregistrerArbresManquants()
    local deja = ARK_EQ._ArbresEnregistres
    local n = 0
    local function reg(nom, arbre, cat)
        if type(arbre) ~= "table" or deja[arbre] then return end
        ARK_EQ.RegisterTree(nom, arbre, cat)
        n = n + 1
    end
    reg("Sub-Jutsu", SUB_JUTSU_TREE, "sub_jutsu")
    for nom, a in pairs(JUTSU_SKILL_TREES or {}) do reg(nom, a, string.lower(tostring(nom))) end
    for nom, a in pairs(ARK_KEKKEI_GENKAI_TREES or {}) do reg(nom, a, "kg_" .. string.lower(tostring(nom))) end
    for id, c in pairs(CLASS_SKILL_TREES or {}) do
        if type(c) == "table" then reg(c.name or id, c.jutsus, "class_" .. string.lower(tostring(id))) end
    end
    reg("Taijutsu", TAIJUTSU_TREE, "taijutsu_tech")
    reg("Bukijutsu", BUKIJUTSU_TREE, "bukijutsu_tech")
    reg("Kenjutsu Tech", KENJUTSU_TREE, "ken_tech")
    reg("Kenjutsu Expert", KENJUTSU_EXPERT_TREE, "ken_expert")
    for nom, c in pairs(ARK_CLANS or {}) do
        if type(c) == "table" and nom ~= "" then reg(nom, c.jutsu_tree, "clan_" .. string.lower(tostring(nom))) end
    end
    return n
end

hook.Add("Initialize", "ARK_EQ_CinqNiveaux", function()
    local n = ARK_EQ.CompleterTousLesArbres()
    if SERVER then
        print(string.format("[ARKAIA EQ] Cinq niveaux : %d niveau(x) ajoute(s) au total, %d technique(s) completee(s) a cette passe",
            #ARK_EQ.NiveauxAjoutes, n))
    end
end)
if SERVER then
    -- Un reglage change au panel : un niveau ajoute qui copie ce niveau doit suivre.
    hook.Add("ARK_EQ_ServerValueChanged", "ARK_EQ_SuivreNiveauxAjoutes", function()
        ARK_EQ.SuivreNiveauxAjoutes()
    end)
end

--  COPIES SERVEUR ALIGNEES SUR LES ARBRES (17/10/2026).
--  En jeu, chaque systeme lit une COPIE de son arbre (ARK_KG_SV.Config, ARK_TAIJUTSU_SV.Config…),
--  prise a un moment qui depend de l'ordre de chargement. Le 17/10, la copie des KG datait
--  d'avant la completion : 19 techniques KG (les rangs S, tout le Shoton) n'y avaient que
--  3 niveaux, et un joueur au niveau 4 ou 5 ne pouvait plus les lancer (config nil). Les
--  Portes et le Sharingan gardaient leur ancien plafond dans la copie.
--  On complete donc chaque copie depuis son arbre : niveaux manquants recopies, plafond
--  remonte, jamais baisse. Sans effet sur une copie deja a jour.
function ARK_EQ.AlignerCopiesServeur()
    if not SERVER then return 0 end
    local n = 0
    local function tech(t, c)
        if type(t) ~= "table" or type(c) ~= "table" or type(t.levels) ~= "table" or t.retiree then return end
        if type(c.levels) ~= "table" then c.levels = {} end
        for lvl, d in pairs(t.levels) do
            if type(d) == "table" and c.levels[lvl] == nil then
                c.levels[lvl] = table.Copy(d)
                n = n + 1
            end
        end
        if type(t.max_level) == "number" and (type(c.max_level) ~= "number" or c.max_level < t.max_level) then
            c.max_level = t.max_level
            n = n + 1
        end
    end
    local function plat(arbre, copie)
        if type(arbre) ~= "table" or type(copie) ~= "table" then return end
        for id, t in pairs(arbre) do tech(t, copie[id]) end
    end
    local function familles(arbre, copie, champ)
        if type(arbre) ~= "table" or type(copie) ~= "table" then return end
        for f, x in pairs(arbre) do
            local cx = copie[f]
            if type(x) == "table" and type(cx) == "table" then
                if champ then plat(x[champ], cx[champ]) else plat(x, cx) end
            end
        end
    end
    familles(ARK_KEKKEI_GENKAI_TREES, ARK_KG_SV and ARK_KG_SV.Config)
    familles(JUTSU_SKILL_TREES, ARK_JUTSU_SV and ARK_JUTSU_SV.Config)
    familles(ARK_CLANS, ARK_CLANS_SV and ARK_CLANS_SV.Config, "jutsu_tree")
    familles(CLASS_SKILL_TREES, ARK_CLASS_SV and ARK_CLASS_SV.Config, "jutsus")
    plat(TAIJUTSU_TREE, ARK_TAIJUTSU_SV and ARK_TAIJUTSU_SV.Config)
    plat(SUB_JUTSU_TREE, ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.Config)
    return n
end
if SERVER then
    -- Au PREMIER joueur connecte : le chargement est alors complet (le DRM charge les addons
    -- apres Initialize et InitPostEntity, qui ne servent donc pas) et personne n'a encore lance
    -- de technique. Une copie refaite plus tard (ARK_KG_SV.UpdateConfig) part d'un arbre
    -- deja complete.
    hook.Add("PlayerInitialSpawn", "ARK_EQ_AlignerCopies", function()
        hook.Remove("PlayerInitialSpawn", "ARK_EQ_AlignerCopies")
        local n = ARK_EQ.AlignerCopiesServeur()
        print(string.format("[ARKAIA EQ] Copies serveur alignees sur les arbres : %d correction(s)", n))
    end)
end

--- Une technique peut nommer les libelles et les bornes de ses propres champs de niveau, comme une epee :
--- eq_libelles = { [champ] = texte } et eq_bornes = { [champ] = { min, max, pas } } dans son entree, quand la regle
--- commune tombe a cote (13/12/2026 : passif de la Colonie Parasite des Aburame, des secondes au dixieme que
--- GuessRange reglait au pas de 1, et un chakra de 0,4 au pas de 5).
local function LibelleTech(techData, techId, stat)
    local l = istable(techData.eq_libelles) and techData.eq_libelles[stat]
    return isstring(l) and l or Libelle(techId, stat)
end
local function BornesTech(techData, stat, value)
    local b = istable(techData.eq_bornes) and techData.eq_bornes[stat]
    if istable(b) and isnumber(b[1]) and isnumber(b[2]) and isnumber(b[3]) then return b[1], b[2], b[3] end
    return GuessRange(stat, value)
end
-- Bornes d'une sous-valeur de niveau (levels[n].<stat>.<sous>), par chemin exact « techId.stat.sous » ({ min, max, pas }).
-- GuessRange ne voit que le nom de la sous-valeur : « dmg_jutsu » n'y a pas de regle, et une valeur 0 tombe dans le
-- repli « fraction » (0 a 5). Le Sharingan de base, dont le bonus de degats des jutsus est en pourcent, restait ainsi
-- bloque a 5 % au panel (demande des equilibreurs, 18/12/2026). Le nom seul ne suffit pas : d'autres techniques
-- portent un dmg_jutsu en fraction (0.15), qu'une regle par nom casserait.
local BORNES_SOUS = {
    ["sub_sharingan.buffs.dmg_jutsu"] = { 0, 50, 0.5 },
}
local function BornesSous(techId, stat, subStat, subVal)
    local b = BORNES_SOUS[techId .. "." .. stat .. "." .. subStat]
    if b then return b[1], b[2], b[3] end
    return GuessRange(subStat, subVal)
end

function ARK_EQ.RegisterTree(displayName, tree, category)
    if not tree then return end
    local newCount = 0
    local recat    = 0
    if ARK_EQ._ArbresEnregistres then ARK_EQ._ArbresEnregistres[tree] = true end
    ARK_EQ.CompleterNiveaux(tree)

    for techId, techData in pairs(tree) do
        if type(techData) ~= "table" then continue end
        if not techData.levels then continue end
        -- Technique retiree du jeu (entree gardee pour la progression des
        -- joueurs) : rien a regler, et elle ne doit pas se montrer au site a
        -- cote de celle qui l'a remplacee.
        if techData.retiree then continue end

        local techName = techData.name or techId
        local effectiveCat = techData.eq_category or category
        -- Index des techniques par cle : le paiement en pourcentage retrouve les
        -- niveaux de la technique qui vient de partir (sv_chakra.lua).
        ARK_EQ._Techniques = ARK_EQ._Techniques or {}
        ARK_EQ._Techniques[techId] = techData

        -- Fiche de la technique pour le site d'equilibrage (02/12/2026, Slayn : « quand je cree
        -- des nouveaux jutsu, il faut qu'ils apparaissent dans la categorie a configurer »).
        -- sv_ark_balance.lua l'exporte ; le site note la premiere apparition de chaque id et
        -- range une technique NOUVELLE dans « A CONFIGURER » tant qu'aucun reglage n'y est pose.
        -- `ecrits` = niveaux ecrits dans le fichier (sans ceux ajoutes par CompleterNiveaux).
        local ecrits = 0
        for _, l in pairs(techData.levels) do
            if type(l) == "table" and not l.a_configurer then ecrits = ecrits + 1 end
        end
        ARK_EQ.FichesTechniques = ARK_EQ.FichesTechniques or {}
        ARK_EQ.FichesTechniques[techId] = {
            nom = techName, cat = effectiveCat, arbre = displayName,
            niveaux = #techData.levels, ecrits = ecrits,
        }

        for lvl, lvlData in pairs(techData.levels) do
            if type(lvlData) ~= "table" then continue end
            -- Niveau ajoute pas encore regle : onglet « A CONFIGURER ».
            local effectiveCat = (lvlData.a_configurer and not NiveauDejaRegle(techId, lvl, lvlData))
                and "a_configurer" or (techData.eq_category or category)

            -- Cle universelle anti_cc : secondes d'immunite CC+slow accordees au cast
            -- (0 = off). Seedee sur CHAQUE niveau de CHAQUE technique -> auto-exposee
            -- au panel + tunable par les equilibreurs. Lue au cast (cfg.anti_cc).
            if lvlData.anti_cc == nil then lvlData.anti_cc = 0 end
            -- COUT EN POURCENTAGE OU EN VALEUR DIRECTE (07/11/2026, demande de Slayn :
            -- « laisser aux equilibreurs le choix »). Chaque niveau qui coute du chakra
            -- recoit sa cle `chakra_cost_pct` : 0 = le cout reste chakra_cost (valeur
            -- directe) ; au-dessus, il vaut ce pourcentage du chakra MAX du lanceur.
            -- Applique au moment de payer (ARK_TryConsumeChakra, sv_chakra.lua).
            if type(lvlData.chakra_cost) == "number" and lvlData.chakra_cost_pct == nil then
                lvlData.chakra_cost_pct = 0
            end

            for stat, value in pairs(lvlData) do
                if type(value) == "number" then
                    local key = techId .. "_" .. stat .. "_lv" .. lvl

                    if not ARK_EQ.Definitions[key] then
                        local label = LibelleTech(techData, techId, stat)
                        local desc = string.format("%s Niv.%d — %s", techName, lvl, label)
                        local mn, mx, step = BornesTech(techData, stat, value)
                        ARK_EQ.Definitions[key] = { value, effectiveCat, desc, mn, mx, step }
                        newCount = newCount + 1
                    else
                        -- rafraichit le label/desc (permet d'ajouter des STAT_LABELS
                        -- a chaud sans wipe complet des Definitions)
                        local label = LibelleTech(techData, techId, stat)
                        ARK_EQ.Definitions[key][3] = string.format("%s Niv.%d — %s", techName, lvl, label)
                        if ARK_EQ.Definitions[key][2] ~= effectiveCat then
                            ARK_EQ.Definitions[key][2] = effectiveCat
                            recat = recat + 1
                        end
                    end

                    ARK_EQ._TechRefs[key] = {
                        tree = tree, techId = techId,
                        lvl = lvl, stat = stat,
                        techName = techName,
                        rank = techData.rank,
                    }
                elseif type(value) == "table" then

                    for subStat, subVal in pairs(value) do
                        if type(subVal) ~= "number" then continue end
                        local key = techId .. "_" .. stat .. "_" .. subStat .. "_lv" .. lvl

                        if not ARK_EQ.Definitions[key] then
                            local label = Libelle(techId, stat, subStat)
                            local desc = string.format("%s Niv.%d — %s: %s", techName, lvl, stat, label)
                            local mn, mx, step = BornesSous(techId, stat, subStat, subVal)
                            ARK_EQ.Definitions[key] = { subVal, effectiveCat, desc, mn, mx, step }
                            newCount = newCount + 1
                        else
                            local label = Libelle(techId, stat, subStat)
                            ARK_EQ.Definitions[key][3] = string.format("%s Niv.%d — %s: %s", techName, lvl, stat, label)
                            if BORNES_SOUS[techId .. "." .. stat .. "." .. subStat] then
                                local d = ARK_EQ.Definitions[key]
                                d[4], d[5], d[6] = BornesSous(techId, stat, subStat, subVal)
                            end
                            if ARK_EQ.Definitions[key][2] ~= effectiveCat then
                                ARK_EQ.Definitions[key][2] = effectiveCat
                                recat = recat + 1
                            end
                        end

                        ARK_EQ._TechRefs[key] = {
                            tree = tree, techId = techId,
                            lvl = lvl, stat = stat, subStat = subStat,
                            techName = techName, isNested = true,
                            rank = techData.rank,
                        }
                    end
                end
            end
        end

        ARK_EQ.RegisterJutsuFields(tree, techId, techData, effectiveCat)
    end

    if SERVER and (newCount > 0 or recat > 0) then
        print(string.format("[ARKAIA EQ] %s : +%d nouvelles stats (%s), %d re-categorisations", displayName, newCount, category, recat))
    end
end

-- Refresh à chaud : re-walk les arbres pour appliquer eq_category overrides
-- et exporter le JSON pour le panel web. Utilisable via :
--   lua_run ARK_EQ.Refresh()
function ARK_EQ.Refresh()
    if SUB_JUTSU_TREE then ARK_EQ.RegisterTree("Sub-Jutsu", SUB_JUTSU_TREE, "sub_jutsu") end
    if ARK_CLANS then ARK_EQ.RegisterClans(ARK_CLANS) end
    if ARK_SWORD_CONFIG and ARK_SWORD_CONFIG.Swords then ARK_EQ.RegisterSwords(ARK_SWORD_CONFIG.Swords) end
    if SERVER and ARK_EQ.ApplyOverrides then ARK_EQ.ApplyOverrides() end
    if SERVER then
        hook.Run("ARK_EQ_Refreshed")
    end
    print("[ARKAIA EQ] Refresh terminé")
end

-- LE DEFAUT D'UNE EPEE EST CELUI DU CODE (28/11/2026). Les epees sont re-enregistrees apres coup (InitPostEntity,
-- chaque export du site via EnsureRegistered) : leur entree porte alors deja la valeur du panel, qui devenait le
-- `default` exporte (139 cles en prod). Le site prenait la valeur du code pour un reglage, et le reset (default exporte
-- remis, cle retiree) rendait... la valeur du panel, jusqu'au redemarrage. Une cle reglee garde donc le defaut de son
-- premier enregistrement, tant que l'entree est la meme table (un rechargement du fichier repart du code) ; ses bornes
-- s'elargissent au besoin jusqu'au reglage en place (ces bornes suivaient la valeur reglee : Jashin, tickHeal 100).
local function DefautEpee(key, value, swords)
    local d, r = ARK_EQ.Definitions[key], ARK_EQ._TechRefs[key]
    if d and r and r.tree == swords and ARK_EQ.Values[key] ~= nil and type(d[1]) == "number" then return d[1] end
    return value
end
local function Englober(key, mn, mx, step)
    local v = tonumber(ARK_EQ.Values[key])
    if v and isnumber(mn) and isnumber(mx) then mn, mx = math.min(mn, v), math.max(mx, v) end
    return mn, mx, step
end
-- une arme peut nommer ses libelles et ses bornes (eq_libelles / eq_bornes = { min, max, pas }, dans son entree ou
-- dans sa capacite) quand la regle commune tombe a cote de ce que sa logique lit
local function LibelleEpee(t, stat)
    local l = istable(t.eq_libelles) and t.eq_libelles[stat]
    return isstring(l) and l or STAT_LABELS[stat] or stat
end
local function BornesEpee(t, stat, value)
    local b = istable(t.eq_bornes) and t.eq_bornes[stat]
    if istable(b) and isnumber(b[1]) and isnumber(b[2]) and isnumber(b[3]) then return b[1], b[2], b[3] end
    return GuessRange(stat, value)
end

function ARK_EQ.RegisterSwords(swords)
    if not swords then return end
    local count = 0

    for swepClass, cfg in pairs(swords) do
        if type(cfg) ~= "table" then continue end
        local swordName = cfg.name or swepClass
        local catId = "sword_" .. swepClass

        for stat, value in pairs(cfg) do
            if type(value) ~= "number" then continue end
            local key = swepClass .. "_" .. stat
            local label = LibelleEpee(cfg, stat)
            local desc = string.format("%s — %s", swordName, label)
            value = DefautEpee(key, value, swords)
            local mn, mx, step = Englober(key, BornesEpee(cfg, stat, value))
            ARK_EQ.Definitions[key] = { value, catId, desc, mn, mx, step }
            ARK_EQ._TechRefs[key] = {
                tree = swords, techId = swepClass,
                lvl = 1, stat = stat, isSword = true,
                techName = swordName,
            }
            count = count + 1
        end

        if cfg.ability and type(cfg.ability) == "table" then
            -- Cle anti_cc universelle sur les capacites d'epee (secondes d'immunite).
            if cfg.ability.anti_cc == nil then cfg.ability.anti_cc = 0 end
            for stat, value in pairs(cfg.ability) do
                if type(value) ~= "number" then continue end
                local key = swepClass .. "_ability_" .. stat
                local label = LibelleEpee(cfg.ability, stat)
                local desc = string.format("%s — Ability: %s", swordName, label)
                value = DefautEpee(key, value, swords)
                local mn, mx, step = Englober(key, BornesEpee(cfg.ability, stat, value))
                ARK_EQ.Definitions[key] = { value, catId, desc, mn, mx, step }
                ARK_EQ._TechRefs[key] = {
                    tree = swords, techId = swepClass,
                    lvl = 1, stat = "ability_" .. stat, isSwordAbility = true,
                    techName = swordName,
                }
                count = count + 1
            end
        end
    end

    if SERVER then
        print(string.format("[ARKAIA EQ] Enregistre %d stats d'epees (%d epees)", count, table.Count(swords)))
    end
end

function ARK_EQ.RegisterEquipment(items)
    if not items then return end
    local count = 0

    local EQUIP_RANGES = {
        -- Bornes alignees sur les plafonds REELS des consommateurs : plus
        -- haut la valeur ne changeait rien, plus bas le curseur bridait.
        ARMOR               = { 0, 70,   1 },
        VITALITY            = { 0, 2000, 5 },
        CHAKRA              = { 0, 1000, 5 },
        CHAKRA_POWER        = { 0, 70,   1 },
        -- Plancher a 5 : sous ce seuil la couche de vitesse bascule en
        -- MULTIPLICATEUR (x1..x4) au lieu d'un bonus plat.
        SPEED               = { 5, 300,  1 },
        CRIT_CHANCE         = { 0, 100,  1 },
        CRIT_DAMAGE_PERCENT = { 0, 300,  1 },
        TENACITY            = { 0, 70,   1 },
        COOLDOWN_REDUCTION  = { 0, 50,   1 },
        LIFESTEAL           = { 0, 100,  1 },
        ALLY_HEALING        = { 0, 50,  1 },
        ARMOR_PENETRATION   = { 0, 50,  1 },
        JUTSU_PENETRATION   = { 0, 50,  1 },
        DODGE_CHANCE        = { 0, 95,   1 },
        DODGE_PRECISION     = { 0, 95,   1 },
        EXECUTION_DAMAGE    = { 0, 200,  1 },
        PASSIVE_HP_REGEN    = { 0, 5,  0.05 },
        PASSIVE_CHAKRA_REGEN = { 0, 5,  0.05 },
        CRIT_SUPPRESS       = { 0, 90,  1 },
        COOLDOWN_RESET_CHANCE = { 0, 100, 0.1 },
        CAST_SPEED          = { 0, 80,   1 },
        SLOW_RESIST         = { 0, 90,  1 },
        CHAKRA_EFFICIENCY   = { 0, 50,  1 },

        -- Bornes signees : une gemme donne un bonus sur sa nature ET un malus
        -- sur la nature opposee, le panel doit pouvoir descendre sous 0.
        NATURE_DMG_KATON    = { -100, 100, 1 },
        NATURE_DMG_SUITON   = { -100, 100, 1 },
        NATURE_DMG_DOTON    = { -100, 100, 1 },
        NATURE_DMG_RAITON   = { -100, 100, 1 },
        NATURE_DMG_FUTON    = { -100, 100, 1 },
        NATURE_RES_KATON    = { -100, 90,  1 },
        NATURE_RES_SUITON   = { -100, 90,  1 },
        NATURE_RES_DOTON    = { -100, 90,  1 },
        NATURE_RES_RAITON   = { -100, 90,  1 },
        NATURE_RES_FUTON    = { -100, 90,  1 },
        -- Stats d'equipement en POURCENTAGE (Talisman Jashin...). Sans entree
        -- ici, "DAMAGE_AMP" tombe sur la regle GuessRange "damage_amp" prevue
        -- pour les MULTIPLICATEURS de techniques (max 10) : le slider devenait
        -- incapable de revenir a la valeur par defaut de l'objet (15).
        DAMAGE_AMP          = { 0, 100, 1 },
        BLEED_AMP           = { 0, 500, 5 },
        -- Bonus PLAT de degats de lame (katanas de forge). Plafond aligne sur
        -- le clamp de ArkStats.Apply : monter le curseur plus haut ne ferait
        -- rien, et le panel doit dire la verite sur ce qu'il peut donner.
        SWORD_DAMAGE        = { 0, 500, 1 },
    }

    for itemID, cfg in pairs(items) do
        if type(cfg) ~= "table" then continue end
        if not cfg.equipable then continue end
        if not cfg.stats or not next(cfg.stats) then continue end

        local itemName = cfg.name or itemID

        for stat, value in pairs(cfg.stats) do
            if type(value) ~= "number" then continue end

            local key = "equip_" .. itemID .. "_" .. stat .. "_lv1"
            if not ARK_EQ.Definitions[key] then
                local label = STAT_LABELS[stat] or stat
                local desc = string.format("%s — %s", itemName, label)
                local mn, mx, step
                local range = EQUIP_RANGES[stat]
                if range then
                    mn, mx, step = range[1], math.max(range[2], value * 3), range[3]
                else
                    mn, mx, step = GuessRange(stat, value)
                end
                ARK_EQ.Definitions[key] = { value, "equipment", desc, mn, mx, step }
                count = count + 1
            end

            ARK_EQ._TechRefs[key] = {
                techId = itemID, lvl = 1, stat = stat,
                techName = itemName, isEquipment = true,
            }
        end
    end

    if SERVER and count > 0 then
        print(string.format("[ARKAIA EQ] Enregistre %d stats d'equipement (%d items)", count, table.Count(items)))
    end
end

-- ── Valeurs de craft de la forge (addon ark_forge) ──────────────────────────
-- Expose, par recette, le coût en ryo + la quantité de chaque ressource requise.
-- Marquées isForge : ApplyRefToOriginal les ignore — l'application réelle (patch
-- de ArkForgeConfig.Recipes + ARK_FORGE_SV.Recipes + sync clients) est gérée par
-- ark_forge/net/sv_forge_balance.lua sur le hook ARK_BalanceReloaded.
function ARK_EQ.RegisterForge()
    if not ArkForgeConfig or not ArkForgeConfig.Recipes then return end
    -- On lit la version pristine (capturée avant tout patch) pour que la valeur
    -- par défaut exportée soit bien la valeur d'origine, jamais une valeur déjà override.
    local src = ArkForgeConfig._PristineRecipes or ArkForgeConfig.Recipes

    local function resLabel(resId)
        local a = ArkForgeConfig.ResourceAliases and ArkForgeConfig.ResourceAliases[resId]
        return (a and a[1]) or resId
    end

    local count = 0
    for recipeKey, recipe in pairs(src) do
        if type(recipe) ~= "table" then continue end
        local itemName = recipe.name or recipeKey

        -- Coût en ryo
        if type(recipe.ryo_cost) == "number" then
            local rk = "forge_" .. recipeKey .. "_ryo"
            if not ARK_EQ.Definitions[rk] then
                local base = recipe.ryo_cost
                ARK_EQ.Definitions[rk] = { base, "forge", itemName .. " — Coût Ryo",
                    0, math.max(100000, base * 3), 100 }
                count = count + 1
            end
            ARK_EQ._TechRefs[rk] = { isForge = true, techId = recipeKey, techName = itemName, forgeField = "ryo" }
        end

        -- Quantité de chaque ressource requise
        if type(recipe.resources) == "table" then
            for resId, qty in pairs(recipe.resources) do
                if type(qty) == "number" then
                    local rk = "forge_" .. recipeKey .. "_res_" .. resId
                    if not ARK_EQ.Definitions[rk] then
                        ARK_EQ.Definitions[rk] = { qty, "forge",
                            itemName .. " — " .. resLabel(resId) .. " (qté)",
                            0, math.max(50, qty * 3), 1 }
                        count = count + 1
                    end
                    ARK_EQ._TechRefs[rk] = { isForge = true, techId = recipeKey, techName = itemName, forgeField = "res", resId = resId }
                end
            end
        end
    end

    if SERVER and count > 0 then
        print(string.format("[ARKAIA EQ] Enregistre %d valeurs de craft (forge, %d recettes)", count, table.Count(src)))
    end
end

-- ── Améliorations d'équipement de la forge (ark_forge upgrades) ──────────────
-- Par amélioration (palier N-1 -> N) : chance de réussite (%), coût en ryo et
-- quantité de chaque matériau. Marquées isForgeUpgrade (ApplyRefToOriginal les
-- ignore) ; appliquées par ark_forge/net/sv_forge_upgrade.lua sur ARK_BalanceReloaded.
function ARK_EQ.RegisterForgeUpgrades()
    if not ArkForgeConfig or not ArkForgeConfig.Upgrades then return end
    local src = ArkForgeConfig._PristineUpgrades or ArkForgeConfig.Upgrades

    local function resLabel(resId)
        local a = ArkForgeConfig.ResourceAliases and ArkForgeConfig.ResourceAliases[resId]
        return (a and a[1]) or resId
    end

    local count = 0
    for fromKey, up in pairs(src) do
        if type(up) ~= "table" then continue end
        local label = up.name or up.to or fromKey

        -- Chance de réussite du QTE d'amélioration
        if type(up.proba) == "number" then
            local rk = "forge_up_" .. fromKey .. "_proba"
            if not ARK_EQ.Definitions[rk] then
                ARK_EQ.Definitions[rk] = { up.proba, "forge", "Amélioration " .. label .. " — Chance (%)", 0, 100, 1 }
                count = count + 1
            end
            ARK_EQ._TechRefs[rk] = { isForgeUpgrade = true, techId = fromKey, techName = label, forgeField = "proba" }
        end

        -- Coût en ryo de l'amélioration
        if type(up.ryo_cost) == "number" then
            local rk = "forge_up_" .. fromKey .. "_ryo"
            if not ARK_EQ.Definitions[rk] then
                local base = up.ryo_cost
                ARK_EQ.Definitions[rk] = { base, "forge", "Amélioration " .. label .. " — Coût Ryo",
                    0, math.max(100000, base * 3), 100 }
                count = count + 1
            end
            ARK_EQ._TechRefs[rk] = { isForgeUpgrade = true, techId = fromKey, techName = label, forgeField = "ryo" }
        end

        -- Quantité de chaque matériau requis
        if type(up.resources) == "table" then
            for resId, qty in pairs(up.resources) do
                if type(qty) == "number" then
                    local rk = "forge_up_" .. fromKey .. "_res_" .. resId
                    if not ARK_EQ.Definitions[rk] then
                        ARK_EQ.Definitions[rk] = { qty, "forge",
                            "Amélioration " .. label .. " — " .. resLabel(resId) .. " (qté)",
                            0, math.max(50, qty * 3), 1 }
                        count = count + 1
                    end
                    ARK_EQ._TechRefs[rk] = { isForgeUpgrade = true, techId = fromKey, techName = label, forgeField = "res", resId = resId }
                end
            end
        end
    end

    if SERVER and count > 0 then
        print(string.format("[ARKAIA EQ] Enregistre %d valeurs d'amelioration (forge, %d objets)", count, table.Count(src)))
    end
end

-- ── Nodes de ressources (ark_items/ark_resource_nodes) ──────────────────────
-- Probabilité (poids) d'apparition de chaque ressource au spawn d'un node +
-- temps de respawn. Marquées isResourceNode (ApplyRefToOriginal les ignore) ;
-- appliquées par ark_items/lua/autorun/server/ark_nodes_balance.lua.
function ARK_EQ.RegisterResourceNodes()
    if not ArkResourceNodes or not ArkResourceNodes.LootTable then return end
    local loot = ArkResourceNodes._PristineLoot or ArkResourceNodes.LootTable
    local count = 0

    -- Temps de respawn (global)
    local rk = "node_respawn_time"
    if not ARK_EQ.Definitions[rk] then
        local base = ArkResourceNodes._PristineRespawn or ArkResourceNodes.RespawnTime or 300
        ARK_EQ.Definitions[rk] = { base, "ressource", "Nodes — Temps de respawn (sec)", 0, 3600, 5 }
        count = count + 1
    end
    ARK_EQ._TechRefs[rk] = { isResourceNode = true, nodeField = "respawn" }

    -- Chance (poids) de chaque ressource
    for _, entry in ipairs(loot) do
        local item = entry.item
        if item and type(entry.chance) == "number" then
            local label = (ArkItemConfig and ArkItemConfig[item] and ArkItemConfig[item].name) or item
            local k = "node_chance_" .. item
            if not ARK_EQ.Definitions[k] then
                ARK_EQ.Definitions[k] = { entry.chance, "ressource", "Nodes — " .. label .. " (chance/poids)", 0, 100, 1 }
                count = count + 1
            end
            ARK_EQ._TechRefs[k] = { isResourceNode = true, nodeField = "chance", item = item }
        end
    end

    if SERVER and count > 0 then
        print(string.format("[ARKAIA EQ] Enregistre %d valeurs de nodes ressources", count))
    end
end

-- ── Anti-cumul de boosts (dégâts / résistance) ──────────────────────────────
-- Liste des boosts pour la page « Anti-cumul » du panel (une clé boost_<nom>_group
-- par boost, marqueur isBoost = pas de patch d'arbre). Le numéro n'est PAS lu en jeu :
-- la règle, ce sont les paires de ark_boost_conflicts.json (ARK_BOOST, sv_damage.lua).
local BOOST_SEED = {
    -- dégâts
    "berserker_transformation", "crapaud_ermite", "eclaireur_detection_points_faibles",
    "fureur_sanguine", "gate", "gate_1", "gate_2", "gate_3", "gate_4", "gate_5", "gate_6",
    "gate_7", "gate_8", "hoshigaki_instinct", "hoshigaki_meta", "inuzuka_beast",
    "itachi_msj", "indra_msj", "ketsuryugan", "kibutsuji", "kyobana", "sasuke_msj",
    "shisui_msj", "shukaku_aura", "shukaku_partial", "suiton_armor", "taiton_bourrasque",
    "mugen_pupils", "style", "scalpel_chakra", "frenesie_berserker", "isobu_aura",
    "isobu_partial", "eveil_ciel", "marque_terre", "marque_ciel", "sharingan", "pill",
    "senju_force", "senju_ermite", "juken_parfait", "lien_ame", "aura_demoniaque",
    -- résistance
    "araignee_ermite", "aura_soin", "demon_poisson", "doton_armor", "equipment",
    "hoshigaki_traque", "hozuki_armure", "hyuga_hakke128", "hyuga_hakke64", "kaguya_armor",
    "limace_ermite", "raiton_mode", "raiton_ring", "ranton_mode_orage_shred",
    "scorpion_ermite", "serpent_ermite", "shukaku_invoc", "susano", "susano_parfait",
    "susano_shisui",
}

-- Libelles lisibles des boosts. L'identifiant brut d'une couche (ex. "gate",
-- "marque_ciel", "kaguya_armor") est indevinable pour un equilibreur qui
-- cherche une technique par son nom en jeu : sans cette table le panel affiche
-- « Boost : gate » et les Portes sont introuvables. Les noms proviennent
-- du code qui pose la couche (ARK_BOOST.JutsuBoost dans sv_damage.lua) et des
-- configs correspondantes. L'identifiant brut reste dans la description.
--
-- REGLE : un libelle ne nomme QUE la technique (nom affiche en config) ou la
-- cle de cast qui l'octroie. Jamais d'unite ni de comportement chiffre : la
-- valeur reglee ici est un simple numero de groupe d'exclusion, et un libelle
-- qui affirmerait autre chose induirait l'equilibreur en erreur. En cas de
-- doute, rester neutre : l'identifiant brut rappele dans la description fait foi.
local BOOST_LABELS = {
    -- ── degats ──
    aura_demoniaque                   = "Aura Demoniaque (sub_aura_demoniaque)",
    berserker_transformation          = "Transformation Berserker",
    crapaud_ermite                    = "Mode Ermite Crapaud",
    eclaireur_detection_points_faibles= "Eclaireur : Detection de Points Faibles",
    eveil_ciel                        = "Eveil de la Marque Maudite du Ciel",
    frenesie_berserker                = "Combattant : Frenesie du Berserker",
    fureur_sanguine                   = "Fureur Sanguine",
    -- categorie "Portes" du TAIJUTSU_TREE (13/12/2026) : une fiche par Porte (gate_1..8,
    -- cles tai_gate_1..8 dans ARK_BOOST.JutsuBoost) + la famille « gate », dont les regles
    -- valent pour les 8 (ARK_BOOST.Famille, sv_damage.lua). Noms = configs du taijutsu.
    gate                              = "Huit Portes du taijutsu, toutes les Portes (tai_gate_1 a tai_gate_8)",
    gate_1                            = "Porte de l'Ouverture (1re Porte)",
    gate_2                            = "Porte du Repos (2e Porte)",
    gate_3                            = "Porte de la Vie (3e Porte)",
    gate_4                            = "Porte de la Douleur (4e Porte)",
    gate_5                            = "Porte de la Limite (5e Porte)",
    gate_6                            = "Porte de la Vue (6e Porte)",
    gate_7                            = "Porte de l'Extase (7e Porte)",
    gate_8                            = "Porte de la Mort (8e Porte)",
    hoshigaki_instinct                = "Hoshigaki : Instinct Sauvage",
    hoshigaki_meta                    = "Hoshigaki : Metamorphose",
    -- Nom affiche en config = "MS <nom>" : on garde celui-la, c'est ce que
    -- l'equilibreur lit sur le reste du panel (la cle indra_ pointe sur MS Madara).
    indra_msj                         = "MS Madara (Mangekyo Sharingan)",
    inuzuka_beast                     = "Inuzuka : Mode Bestial",
    isobu_aura                        = "Aura du Chakra Sanbi (+ variante PvP)",
    isobu_partial                     = "Transformation Partielle Sanbi",
    itachi_msj                        = "MS Itachi (Mangekyo Sharingan)",
    juken_parfait                     = "Juken Parfait",
    ketsuryugan                       = "Ketsuryugan (Chinoike)",
    kibutsuji                         = "Pupille Kibutsuji",
    kyobana                           = "Malediction de Kyobana",
    lien_ame                          = "Lien d'Ame",
    marque_ciel                       = "Marque Maudite du Ciel",
    marque_terre                      = "Marque Maudite de la Terre (+ son eveil)",
    -- Meme libelle que la table dojutsuDisplayNames plus bas dans ce fichier
    -- (le boost est pilote par la config sub_soryugan, cf. sv_mugen_hooks.lua).
    mugen_pupils                      = "Pupilles Mugen (clan) — config sub_soryugan",
    pill                              = "Pillule de Chakra",
    sasuke_msj                        = "MS Sasuke (Mangekyo Sharingan)",
    scalpel_chakra                    = "Medecin : Scalpel de Chakra",
    senju_ermite                      = "Mode Ermite Senju",
    senju_force                       = "Senju : Renforcement de Corps",
    sharingan                         = "Sharingan",
    shisui_msj                        = "MS Shisui (Mangekyo Sharingan)",
    shukaku_aura                      = "Aura de Chakra Bestial (+ variante PvP)",
    shukaku_partial                   = "Transformation Partielle du Biju (Shukaku)",
    style                             = "Style de combat equipe (couche degats du style)",
    -- Le jutsu s'appelle "Armure d'Eau" en config, comme celui du clan Hozuki :
    -- on rappelle la cle de cast pour lever l'ambiguite.
    suiton_armor                      = "Suiton : Armure d'Eau (jutsu suiton_vague)",
    taiton_bourrasque                 = "Taiton : Mode Bourrasque",
    -- ── resistance ──
    araignee_ermite                   = "Mode Ermite Araignee",
    aura_soin                         = "Oasis du Desert (aura de soin)",
    demon_poisson                     = "Demon Poisson",
    doton_armor                       = "Doton : Armure de Pierre",
    -- Couche posee par ArkStats.Apply (sv_equipment_logic.lua) : elle porte a la
    -- fois vitesse, resistances et amplification de degats des items EQUIPES.
    equipment                         = "Equipement porte (stats des items equipes)",
    hoshigaki_traque                  = "Hoshigaki : Traque Aqueuse",
    hozuki_armure                     = "Hozuki : Armure d'Eau",
    hyuga_hakke128                    = "Hyuga : 128 Poings du Hakke",
    hyuga_hakke64                     = "Hyuga : 64 Poings du Hakke",
    kaguya_armor                      = "Kaguya : Armure Osseuse",
    limace_ermite                     = "Mode Ermite Limace",
    raiton_mode                       = "Raiton : Mode Foudre",
    raiton_ring                       = "Raiton : Anneau de Foudre (entite jutsu_raiton_ring)",
    -- Seule couche de la liste qui n'est PAS portee par le lanceur : ranton_mode_orage.lua
    -- pose une resistance negative sur la VICTIME touchee (debuff), pas sur l'utilisateur.
    ranton_mode_orage_shred           = "Ranton : Mode Orage — shred de resistance pose sur la victime",
    scorpion_ermite                   = "Mode Ermite Scorpion",
    serpent_ermite                    = "Mode Ermite Serpent",
    shukaku_invoc                     = "Invocation : Shukaku",
    susano                            = "Susano (armure / complet)",
    susano_parfait                    = "Susano Parfait",
    -- Attention : aucune technique ne pose reellement la couche "susano_shisui".
    -- Elle n'existe que comme cle de gate au cast dans ARK_BOOST.JutsuBoost
    -- (uchiha_susano_complet_shisui, neutralise, est retire le 19/12). Le bras de
    -- Shisui, lui, a ete retire : Shisui prend l'armure commune.
    susano_shisui                     = "Susano de Shisui (cle de gate au cast)",
}

-- Les clés boost_<nom>_group sont la LISTE des boosts que lit la page « Anti-cumul » du panel
-- (backend boost.php : boostList ; libellé repris de « Boost : <libellé> (<nom>) »). Leur valeur
-- n'est pas lue en jeu : la règle, ce sont les paires de ark_boost_conflicts.json (sv_damage.lua).
function ARK_EQ.RegisterBoosts()
    if not ARK_BOOST then return end
    if ARK_BOOST.Load and not ARK_BOOST._loadedForEQ then
        ARK_BOOST._loadedForEQ = true
        ARK_BOOST.Load()
    end

    local names = {}
    for _, n in ipairs(BOOST_SEED) do names[n] = true end
    if ARK_BOOST.Seen then for n in pairs(ARK_BOOST.Seen) do names[n] = true end end

    local count = 0
    for name in pairs(names) do
        local k = "boost_" .. name .. "_group"
        if not ARK_EQ.Definitions[k] then
            local label = BOOST_LABELS[name] or string.gsub(name, "_", " ")
            ARK_EQ.Definitions[k] = { 0, "boost",
                "Boost : " .. label .. " (" .. name .. ") — Groupe d'exclusion (0 = libre ; même n° = ne se cumulent pas)",
                0, 20, 1 }
            count = count + 1
        end
        ARK_EQ._TechRefs[k] = { isBoost = true, boostName = name }
    end

    if SERVER and count > 0 then
        print(string.format("[ARKAIA EQ] Enregistre %d boosts (anti-cumul)", count))
    end
end

-- ───────────────────────────────────────────────────────────────────────────
-- MISSIONS / BUREAU DES MISSIONS (addon ark_missions)
-- Récompenses (Ryō/XP), objectifs (quantités/compteurs), limites de temps et
-- paramètres globaux du tableau. Champs purement déclaratifs (isMission) :
-- l'application en jeu se fait dans ark_missions/sh_mission_balance.lua sur le
-- hook ARK_BalanceReloaded (et broadcast aux clients pour l'affichage du menu).
-- ───────────────────────────────────────────────────────────────────────────
function ARK_EQ.RegisterMissions()
    local KINDS = {
        { kind = "recuperation_forge", label = "Récup. ressources",       money = 1000, xp = 240,  qty = 3 },
        { kind = "pvp_faction_elite",  label = "Proie de la guerre (PvP)", money = 5000, xp = 1200 },
        { kind = "capture_territoire", label = "Capture de territoire",    money = 900,  xp = 220 },
        { kind = "forge_craft",        label = "Commande de la forge",     money = 1500, xp = 250,  target = 3,    tmin = 1,   tmax = 100,   tstep = 1  },
        { kind = "jutsu_train",        label = "Entraînement ninja",       money = 1000, xp = 300,  target = 15,   tmin = 1,   tmax = 300,   tstep = 1  },
        { kind = "warrior_dmg",        label = "Soif de combat",           money = 1800, xp = 350,  target = 1500, tmin = 100, tmax = 50000, tstep = 50 },
        -- missions de terrain (ark_missions/sv_mission_terrain.lua)
        { kind = "colis_urgent",       label = "Colis urgent",             money = 900,  xp = 220 },
        { kind = "cargaison_perdue",   label = "Cargaison perdue",         money = 2200, xp = 450 },
        { kind = "chat_perdu",         label = "Le chat perdu",            money = 1200, xp = 300 },
    }

    local count = 0
    local function def(k, v)
        if not ARK_EQ.Definitions[k] then ARK_EQ.Definitions[k] = v; count = count + 1 end
        ARK_EQ._TechRefs[k] = { isMission = true }
    end

    for _, m in ipairs(KINDS) do
        local p = "mission_" .. m.kind
        def(p .. "_money", { m.money, "missions", "Mission « " .. m.label .. " » : récompense en Ryō", 0, 100000, 50 })
        def(p .. "_xp",    { m.xp,    "missions", "Mission « " .. m.label .. " » : récompense en XP",  0, 50000,  10 })
        if m.qty then
            def(p .. "_qty", { m.qty, "missions", "Mission « " .. m.label .. " » : nombre d'objets à ramasser / déposer", 1, 50, 1 })
        end
        if m.target then
            def(p .. "_target", { m.target, "missions", "Mission « " .. m.label .. " » : objectif à atteindre (compteur)", m.tmin, m.tmax, m.tstep })
        end
        def(p .. "_time_limit", { 0, "missions", "Mission « " .. m.label .. " » : limite de temps en secondes (0 = défaut global)", 0, 7200, 30 })
    end

    -- Paramètres globaux du bureau
    def("mission_board_reset_interval",    { 1200, "missions", "Bureau : intervalle de rotation des missions (secondes)",            60, 7200, 30 })
    def("mission_default_time_limit_sec",  { 1200, "missions", "Bureau : limite de temps par défaut d'une mission (secondes)",       60, 7200, 30 })
    def("mission_kage_ryo_percent",        { 0.2,  "missions", "Bureau : part de la prime Ryō reversée au coffre Kage (0–1)",        0,  1,    0.05 })
    def("mission_board_complete_distance", { 420,  "missions", "Bureau : distance max pour valider au tableau (unités source)",      50, 2000, 10 })

    -- Missions de terrain : lus au moment ou ils servent (ARK_EQ.Values)
    def("mission_porte_vitesse",           { 0.75, "missions", "Terrain : vitesse du porteur d'un colis ou d'une caisse (1 = normale)",   0.3,  1,     0.05 })
    def("mission_porte_lacher_pct",        { 0.2,  "missions", "Terrain : coup qui fait lâcher l'objet (part des PV max en un coup)",      0.05, 1,     0.05 })
    def("mission_cargaison_recherche",     { 900,  "missions", "Cargaison perdue : rayon de la zone de recherche (unités source)",         200,  4000,  50 })
    def("mission_cargaison_eloignement",   { 2500, "missions", "Cargaison perdue : distance minimale aux villages (unités source)",        0,    20000, 100 })
    def("mission_colis_distance_min",      { 1500, "missions", "Colis urgent : distance minimale du destinataire (unités source)",         0,    20000, 100 })

    if SERVER and count > 0 then
        print(string.format("[ARKAIA EQ] Enregistre %d champs missions (bureau)", count))
    end
end

-- ── Pharmacie de l'hôpital (addon ark_medical) ─────────────────────────────
--
-- Le prix CATALOGUE de chaque médicament, plus les trois réglages qui gouvernent
-- la livraison. Marqués isPharma : rien n'est patché dans la config, les
-- consommateurs lisent la valeur par ARK_E au moment de s'en servir
-- (ARK_MEDICAL.Pharmacie.Prix / RatioAchat).
--
-- Le prix de VENTE au patient reste le prix catalogue × le multiplicateur du
-- village : le chef d'hôpital garde donc la main par-dessus ce curseur.
function ARK_EQ.RegisterPharmacie()
    local cat = ARK_MEDICAL and ARK_MEDICAL.Pharmacie and ARK_MEDICAL.Pharmacie.Catalogue
    if not cat then return end

    local count = 0
    local function def(k, v)
        if not ARK_EQ.Definitions[k] then ARK_EQ.Definitions[k] = v; count = count + 1 end
        ARK_EQ._TechRefs[k] = { isPharma = true }
    end

    for _, m in ipairs(cat) do
        if type(m) == "table" and m.id and tonumber(m.prix) then
            def("med_" .. m.id .. "_prix", {
                tonumber(m.prix), "pharmacie",
                "« " .. (m.nom or m.id) .. " » : prix catalogue (ryos)",
                0, 100000, 10,
            })
        end
    end

    local ph = (ARK_MEDICAL.Config and ARK_MEDICAL.Config.pharmacy) or {}
    def("pharma_ratio_achat", { tonumber(ph.ratio_achat) or 0.55, "pharmacie",
        "Prix d'achat de l'hopital, en part du prix catalogue (0–1)", 0, 2, 0.05 })
    def("pharma_par_carton", { tonumber(ph.par_carton) or 5, "pharmacie",
        "Nombre de boites dans un carton de livraison", 1, 50, 1 })
    def("pharma_max_cartons", { tonumber(ph.max_cartons) or 12, "pharmacie",
        "Cartons maximum en attente sur le quai d'un village", 1, 60, 1 })

    if SERVER and count > 0 then
        print(string.format("[ARKAIA EQ] Enregistre %d champs pharmacie (hopital)", count))
    end
end

-- Résout la valeur d'un champ niveau-jutsu avant application.
-- prereq_jutsu : le sentinel "(aucun)" (ou vide) signifie « pas de prérequis » → nil.
local function ResolveJutsuFieldValue(ref, val)
    if ref.field == "prereq_jutsu" and (val == "(aucun)" or val == "" or val == nil) then
        return nil
    end
    return val
end

function ARK_EQ.ApplyRefToOriginal(ref, override)
    if not ref or override == nil then return false end

    if ref.isSystem or ref.isEquipment or ref.isForge or ref.isForgeUpgrade or ref.isResourceNode or ref.isBoost or ref.isMission or ref.isFlagReward or ref.isPharma then return false end

    if ref.isSword then
        local cfg = ref.tree and ref.tree[ref.techId]
        if cfg then
            cfg[ref.stat] = override
            return true
        end
    elseif ref.isSwordAbility then
        local cfg = ref.tree and ref.tree[ref.techId]
        if cfg and cfg.ability then
            local realStat = string.gsub(ref.stat, "^ability_", "")
            cfg.ability[realStat] = override
            return true
        end
    elseif ref.isNested then
        local techData = ref.tree and ref.tree[ref.techId]
        if techData and techData.levels and techData.levels[ref.lvl] then
            local parent = techData.levels[ref.lvl][ref.stat]
            if type(parent) == "table" then
                parent[ref.subStat] = override
                return true
            end
        end
    elseif ref.isJutsuField then
        local techData = ref.tree and ref.tree[ref.techId]
        if techData then
            techData[ref.field] = ResolveJutsuFieldValue(ref, override)
            return true
        end
    else
        local techData = ref.tree and ref.tree[ref.techId]
        if techData and techData.levels and techData.levels[ref.lvl] then
            techData.levels[ref.lvl][ref.stat] = override
            return true
        end
    end
    return false
end

function ARK_EQ.ApplyOverrides()
    local applied = 0
    for key, ref in pairs(ARK_EQ._TechRefs) do
        local override = ARK_EQ.Values[key]
        if override == nil then continue end
        if ARK_EQ.ApplyRefToOriginal(ref, override) then
            applied = applied + 1
        end
    end

    if SERVER and applied > 0 then
        print(string.format("[ARKAIA EQ] %d overrides appliques aux configs originales", applied))
    end

    -- Les niveaux ajoutes encore vierges recopient leur niveau source, reglages compris.
    ARK_EQ.SuivreNiveauxAjoutes()

    if SERVER then
        ARK_EQ.PatchSVConfigs()
    end
end

local function PatchInFlatTree(config, ref, val)
    if not config then return 0 end
    local techData = config[ref.techId]
    if techData and techData.levels and techData.levels[ref.lvl] then
        techData.levels[ref.lvl][ref.stat] = val
        return 1
    end
    return 0
end

local function PatchInNestedTree(config, ref, val)
    if not config then return 0 end
    local n = 0
    for _, subTree in pairs(config) do
        if type(subTree) ~= "table" then continue end

        local techData = subTree[ref.techId]

        if not techData and subTree.jutsu_tree then
            techData = subTree.jutsu_tree[ref.techId]
        end

        if not techData and subTree.jutsus then
            techData = subTree.jutsus[ref.techId]
        end
        if techData and techData.levels and techData.levels[ref.lvl] then
            techData.levels[ref.lvl][ref.stat] = val
            n = n + 1
        end
    end
    return n
end

local function PatchNestedInFlatTree(config, ref, val)
    if not config then return 0 end
    local techData = config[ref.techId]
    if techData and techData.levels and techData.levels[ref.lvl] then
        local parent = techData.levels[ref.lvl][ref.stat]
        if type(parent) == "table" then
            parent[ref.subStat] = val
            return 1
        end
    end
    return 0
end

local function PatchNestedInNestedTree(config, ref, val)
    if not config then return 0 end
    local n = 0
    for _, subTree in pairs(config) do
        if type(subTree) ~= "table" then continue end
        local techData = subTree[ref.techId]
        if not techData and subTree.jutsu_tree then techData = subTree.jutsu_tree[ref.techId] end
        if not techData and subTree.jutsus then techData = subTree.jutsus[ref.techId] end
        if techData and techData.levels and techData.levels[ref.lvl] then
            local parent = techData.levels[ref.lvl][ref.stat]
            if type(parent) == "table" then
                parent[ref.subStat] = val
                n = n + 1
            end
        end
    end
    return n
end

-- Patch d'un champ niveau-jutsu (rank, prereq, max_level…) dans les copies SV.
local function PatchFieldInFlatTree(config, ref, val)
    if not config then return 0 end
    local techData = config[ref.techId]
    if techData then techData[ref.field] = val; return 1 end
    return 0
end

local function PatchFieldInNestedTree(config, ref, val)
    if not config then return 0 end
    local n = 0
    for _, subTree in pairs(config) do
        if type(subTree) ~= "table" then continue end
        local techData = subTree[ref.techId]
        if not techData and subTree.jutsu_tree then techData = subTree.jutsu_tree[ref.techId] end
        if not techData and subTree.jutsus then techData = subTree.jutsus[ref.techId] end
        if techData then techData[ref.field] = val; n = n + 1 end
    end
    return n
end

local function PatchJutsuFieldEverywhere(ref, val)
    val = ResolveJutsuFieldValue(ref, val)
    local n = 0
    n = n + PatchFieldInNestedTree(ARK_JUTSU_SV and ARK_JUTSU_SV.Config, ref, val)
    n = n + PatchFieldInFlatTree(ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.Config, ref, val)
    n = n + PatchFieldInFlatTree(ARK_TAIJUTSU_SV and ARK_TAIJUTSU_SV.Config, ref, val)
    n = n + PatchFieldInNestedTree(ARK_KG_SV and ARK_KG_SV.Config, ref, val)
    n = n + PatchFieldInNestedTree(ARK_CLANS_SV and ARK_CLANS_SV.Config, ref, val)
    n = n + PatchFieldInNestedTree(ARK_CLASS_SV and ARK_CLASS_SV.Config, ref, val)
    return n
end

function ARK_EQ.PatchSVKey(key, val)
    if not SERVER then return end
    local ref = ARK_EQ._TechRefs[key]
    if not ref then return end
    if ref.isJutsuField then PatchJutsuFieldEverywhere(ref, val); return end
    if not ref.lvl or not ref.stat or not ref.techId then return end
    if ref.isSword or ref.isSwordAbility or ref.isSystem or ref.isEquipment then return end

    if ref.isNested then
        PatchNestedInNestedTree(ARK_JUTSU_SV and ARK_JUTSU_SV.Config, ref, val)
        PatchNestedInFlatTree(ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.Config, ref, val)
        PatchNestedInFlatTree(ARK_TAIJUTSU_SV and ARK_TAIJUTSU_SV.Config, ref, val)
        PatchNestedInNestedTree(ARK_KG_SV and ARK_KG_SV.Config, ref, val)
        PatchNestedInNestedTree(ARK_CLANS_SV and ARK_CLANS_SV.Config, ref, val)
        PatchNestedInNestedTree(ARK_CLASS_SV and ARK_CLASS_SV.Config, ref, val)
        return
    end

    PatchInNestedTree(ARK_JUTSU_SV and ARK_JUTSU_SV.Config, ref, val)
    PatchInFlatTree(ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.Config, ref, val)
    PatchInFlatTree(ARK_TAIJUTSU_SV and ARK_TAIJUTSU_SV.Config, ref, val)
    PatchInNestedTree(ARK_KG_SV and ARK_KG_SV.Config, ref, val)
    PatchInNestedTree(ARK_CLANS_SV and ARK_CLANS_SV.Config, ref, val)
    PatchInNestedTree(ARK_CLASS_SV and ARK_CLASS_SV.Config, ref, val)
end

function ARK_EQ.PatchSVConfigs()
    if not SERVER then return end
    local patched = 0

    for key, ref in pairs(ARK_EQ._TechRefs) do
        if ref.isSword or ref.isSwordAbility or ref.isEquipment or ref.isFlagReward then continue end

        local val = ARK_EQ.Values[key]
        if val == nil then
            local def = ARK_EQ.Definitions[key]
            if def then val = def[1] end
        end
        if val == nil then continue end

        if ref.isJutsuField then
            patched = patched + PatchJutsuFieldEverywhere(ref, val)
            continue
        end

        if not ref.lvl or not ref.stat or not ref.techId then continue end

        if ref.isNested then
            patched = patched + PatchNestedInNestedTree(ARK_JUTSU_SV and ARK_JUTSU_SV.Config, ref, val)
            patched = patched + PatchNestedInFlatTree(ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.Config, ref, val)
            patched = patched + PatchNestedInFlatTree(ARK_TAIJUTSU_SV and ARK_TAIJUTSU_SV.Config, ref, val)
            patched = patched + PatchNestedInNestedTree(ARK_KG_SV and ARK_KG_SV.Config, ref, val)
            patched = patched + PatchNestedInNestedTree(ARK_CLANS_SV and ARK_CLANS_SV.Config, ref, val)
            patched = patched + PatchNestedInNestedTree(ARK_CLASS_SV and ARK_CLASS_SV.Config, ref, val)
            continue
        end

        patched = patched + PatchInNestedTree(ARK_JUTSU_SV and ARK_JUTSU_SV.Config, ref, val)
        patched = patched + PatchInFlatTree(ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.Config, ref, val)
        patched = patched + PatchInFlatTree(ARK_TAIJUTSU_SV and ARK_TAIJUTSU_SV.Config, ref, val)
        patched = patched + PatchInNestedTree(ARK_KG_SV and ARK_KG_SV.Config, ref, val)
        patched = patched + PatchInNestedTree(ARK_CLANS_SV and ARK_CLANS_SV.Config, ref, val)
        patched = patched + PatchInNestedTree(ARK_CLASS_SV and ARK_CLASS_SV.Config, ref, val)
    end

    if patched > 0 then
        print(string.format("[ARKAIA EQ] %d valeurs patchees dans les configs SV (bulk)", patched))
    end
end

-- Reglage d'une stat (jutsuKey_stat ou jutsuKey_stat_sous) au niveau voulu, sinon a son niveau source.
-- 19/12/2026 (optimisation) : la cle est faite en UNE chaine (jutsuKey .. "_" .. stat .. "_lv" .. level) au
-- lieu de deux, et ce n'est plus une fermeture neuve a chaque appel de ApplyToConfig. Memes cles, meme ordre
-- de lecture : meme resultat.
local function ReglageEQ(V, jutsuKey, stat, level, src)
    local v = V[jutsuKey .. "_" .. stat .. "_lv" .. level]
    if v == nil and src then v = V[jutsuKey .. "_" .. stat .. "_lv" .. src] end
    return v
end

local function ReglageEQSous(V, jutsuKey, stat, subStat, level, src)
    local v = V[jutsuKey .. "_" .. stat .. "_" .. subStat .. "_lv" .. level]
    if v == nil and src then v = V[jutsuKey .. "_" .. stat .. "_" .. subStat .. "_lv" .. src] end
    return v
end

local function ApplyEQToLevelConfig(cfg, jutsuKey, level)
    if not cfg or not ARK_EQ or not ARK_EQ.Values then return cfg end
    local V = ARK_EQ.Values

    -- Niveau ajoute (CompleterNiveaux) : sans reglage propre, il prend celui de son
    -- niveau source. Les copies serveur ne sont pas suivies en place, c'est ce repli
    -- qui leur donne la valeur en vigueur.
    local src = cfg.a_configurer and tonumber(cfg.copie_du_niveau)

    local hasAny = false
    for stat, val in pairs(cfg) do
        if type(val) == "number" then
            if ReglageEQ(V, jutsuKey, stat, level, src) ~= nil then hasAny = true; break end
        elseif type(val) == "table" then
            for subStat, subVal in pairs(val) do
                if type(subVal) == "number" then
                    if ReglageEQSous(V, jutsuKey, stat, subStat, level, src) ~= nil then hasAny = true; break end
                end
            end
        end
        if hasAny then break end
    end
    if not hasAny then return cfg end

    local patched = {}
    for k, v in pairs(cfg) do
        if type(v) == "number" then
            local r = ReglageEQ(V, jutsuKey, k, level, src)
            if r == nil then r = v end
            patched[k] = r
        elseif type(v) == "table" then
            local nested = {}
            for subK, subV in pairs(v) do
                if type(subV) == "number" then
                    local r = ReglageEQSous(V, jutsuKey, k, subK, level, src)
                    if r == nil then r = subV end
                    nested[subK] = r
                else
                    nested[subK] = subV
                end
            end
            patched[k] = nested
        else
            patched[k] = v
        end
    end
    return patched
end

ARK_EQ.ApplyToConfig = ApplyEQToLevelConfig

function ARK_EQ.RegisterClans(clansTable)
    if not clansTable then return end
    for clanName, clanData in pairs(clansTable) do
        if type(clanData) == "table" and clanData.jutsu_tree and clanName ~= "" then
            local catId = "clan_" .. string.lower(clanName)
            ARK_EQ.RegisterTree(clanName, clanData.jutsu_tree, catId)
        end
    end
end

function ARK_EQ.BuildDynamicCategories()
    if ARK_EQ._dynamicBuilt then return end
    ARK_EQ._dynamicBuilt = true

    local swordInsertPos = nil
    for i, cat in ipairs(ARK_EQ.Categories) do
        if cat.id == "ken_expert" then
            swordInsertPos = i + 1
            break
        end
    end
    if not swordInsertPos then swordInsertPos = #ARK_EQ.Categories + 1 end

    if ARK_SWORD_CONFIG and ARK_SWORD_CONFIG.Swords then
        local swordList = {}
        for swepClass, cfg in pairs(ARK_SWORD_CONFIG.Swords) do
            if type(cfg) == "table" then
                swordList[#swordList + 1] = { class = swepClass, name = cfg.name or swepClass }
            end
        end
        table.sort(swordList, function(a, b) return a.name < b.name end)

        local swordEntries = {}
        swordEntries[#swordEntries + 1] = { id = "_sep_swords", name = "— EPEES —", isSeparator = true, color = Color(180, 220, 255) }
        for _, s in ipairs(swordList) do
            swordEntries[#swordEntries + 1] = {
                id = "sword_" .. s.class,
                name = s.name,
                icon = "icon16/cutlery_knife.png",
                color = Color(180, 220, 255),
            }
        end

        for i = #swordEntries, 1, -1 do
            table.insert(ARK_EQ.Categories, swordInsertPos, swordEntries[i])
        end
    end

    local insertPos = nil
    for i, cat in ipairs(ARK_EQ.Categories) do
        if cat.id == "sub_jutsu" then
            insertPos = i + 1
            break
        end
    end
    if not insertPos then insertPos = #ARK_EQ.Categories + 1 end

    local toInsert = {}

    if ARK_CLANS then
        local clanNames = {}
        for clanName, clanData in pairs(ARK_CLANS) do
            if type(clanData) == "table" and clanData.jutsu_tree and clanName ~= "" then
                clanNames[#clanNames + 1] = clanName
            end
        end
        table.sort(clanNames)

        toInsert[#toInsert + 1] = { id = "_sep_clans", name = "— CLANS —", isSeparator = true, color = Color(220, 100, 200) }
        for _, clanName in ipairs(clanNames) do
            toInsert[#toInsert + 1] = {
                id = "clan_" .. string.lower(clanName),
                name = clanName,
                icon = "icon16/ruby.png",
                color = Color(220, 100, 200),
            }
        end
    end

    if ARK_KEKKEI_GENKAI_TREES then
        local kgNames = {}
        for kgName in pairs(ARK_KEKKEI_GENKAI_TREES) do
            kgNames[#kgNames + 1] = kgName
        end
        table.sort(kgNames)

        toInsert[#toInsert + 1] = { id = "_sep_kg", name = "— KEKKEI GENKAI —", isSeparator = true, color = Color(160, 80, 220) }
        for _, kgName in ipairs(kgNames) do
            toInsert[#toInsert + 1] = {
                id = "kg_" .. string.lower(kgName),
                name = kgName,
                icon = "icon16/ruby.png",
                color = Color(160, 80, 220),
            }
        end
    end

    if CLASS_SKILL_TREES then
        local classNames = {}
        for classId, classData in pairs(CLASS_SKILL_TREES) do
            if type(classData) == "table" and classData.jutsus then
                classNames[#classNames + 1] = { id = classId, name = classData.name or classId }
            end
        end
        table.sort(classNames, function(a, b) return a.name < b.name end)
        toInsert[#toInsert + 1] = { id = "_sep_classes", name = "— CLASSES —", isSeparator = true, color = Color(200, 200, 100) }
        for _, cls in ipairs(classNames) do
            toInsert[#toInsert + 1] = {
                id = "class_" .. string.lower(cls.id),
                name = cls.name,
                icon = "icon16/star.png",
                color = Color(200, 200, 100),
            }
        end
    end

    for i = #toInsert, 1, -1 do
        table.insert(ARK_EQ.Categories, insertPos, toInsert[i])
    end

    if SERVER then
        print(string.format("[ARKAIA EQ] %d categories dynamiques ajoutees (epees + clans + KG + classes)", #toInsert))
    end
end

function ARK_EQ.DetectJutsuType(jutsuKey)
    if not jutsuKey or jutsuKey == "" then return nil end

    if _G.JUTSU_SKILL_TREES then
        for nature, tree in pairs(_G.JUTSU_SKILL_TREES) do
            if tree[jutsuKey] then return "ninjutsu" end
        end
    end

    if _G.TAIJUTSU_TREE and _G.TAIJUTSU_TREE[jutsuKey] then return "taijutsu" end
    if _G.BUKIJUTSU_TREE and _G.BUKIJUTSU_TREE[jutsuKey] then return "bukijutsu_tech" end

    if _G.KENJUTSU_TREE and _G.KENJUTSU_TREE[jutsuKey] then return "kenjutsu_tech" end
    if _G.KENJUTSU_EXPERT_TREE and _G.KENJUTSU_EXPERT_TREE[jutsuKey] then return "kenjutsu_tech" end

    if _G.SUB_JUTSU_TREE and _G.SUB_JUTSU_TREE[jutsuKey] then return "sub_jutsu" end

    if _G.ARK_CLANS then
        for _, clanData in pairs(_G.ARK_CLANS) do
            if type(clanData) == "table" and clanData.jutsu_tree and clanData.jutsu_tree[jutsuKey] then
                return "clan"
            end
        end
    end
    return nil
end

-- 19/12/2026 : MULTIPLICATEURS PAR TYPE DE TECHNIQUE (cout en chakra, recharge). Le paiement du chakra et la recharge
-- (ARK_SetJutsuCooldown) les attendaient, mais ils n'etaient definis nulle part : ils ne faisaient rien. 1 par defaut,
-- donc rien ne change ; reglables au panel (« Combat (Systeme) », cles mult_chakra_* et mult_recharge_*). Un type que
-- DetectJutsuType ne reconnait pas (kekkei genkai, pupille...) reste a 1.
local SUFFIXE_TYPE = { ninjutsu = "ninjutsu", taijutsu = "taijutsu", bukijutsu_tech = "bukijutsu",
    kenjutsu_tech = "kenjutsu", sub_jutsu = "sub_jutsu", clan = "clan" }
local function MultParType(prefixe, jutsuType)
    local suffixe = jutsuType and SUFFIXE_TYPE[jutsuType]
    if not suffixe then return 1 end
    local v = tonumber(ARK_E(prefixe .. suffixe))
    if not v or v <= 0 then return 1 end
    return math.min(math.max(v, 0.1), 3)
end
function ARK_EQ.ChakraCostMult(jutsuType) return MultParType("mult_chakra_", jutsuType) end
function ARK_EQ.CooldownMult(jutsuType) return MultParType("mult_recharge_", jutsuType) end

if SERVER then
    local install = include("ark_core/equilibrage/sv_equilibrage_store.lua")
    if not isfunction(install) then error("[ARKAIA EQ] module serveur absent", 0) end
    install(GuessRange)
end

print("[ARKAIA EQ] Systeme Equilibrage charge (data layer only - UI via web panel)")

-- ─────────────────────────────────────────────────────────────────────────
-- Sync des overrides equilibrage -> client (fix P2 : les menus jutsu affichaient
-- la valeur config d'origine alors que le serveur applique l'override, d'ou des
-- stats "affichees != reelles" ex cooldown "35 marque / 90 reel"). On envoie la
-- table ARK_EQ.Values (sparse : seulement les overrides) au client ; les menus
-- lisent l'override par cle pour l'affichage. Aucun patch d'arbre client
-- (EnsureRegistered est server-only), donc zero risque sur le chargement client.
-- ─────────────────────────────────────────────────────────────────────────

-- Helper d'affichage : renvoie la valeur overridee (panel equilibrage) d'une
-- stat si elle existe, sinon le fallback (valeur config d'origine). Utilise par
-- les menus jutsu (clan/nature/KG/taijutsu) pour afficher le REEL, pas l'original.
function ARK_EQ.DisplayStat(techId, stat, lvl, fallback)
    local V = ARK_EQ.Values
    if V and techId and stat then
        local ov = V[tostring(techId) .. "_" .. tostring(stat) .. "_lv" .. tostring(lvl)]
        if ov ~= nil then return ov end
    end
    return fallback
end

if SERVER then
    include("ark_core/equilibrage/sv_equilibrage_sync.lua")
else
    -- Reassemblage/decompression delegues a ARK_BIGNET (chunks 8KB, 1/tick).
    ARK_BIGNET.Receive("ARK_EQ_SyncValues", function(parsed)
        local avant = ARK_EQ.Values or {}
        ARK_EQ.Values = (istable(parsed) and parsed) or {}

        -- UN RESET AU PANEL REVIENT AUSSI CHEZ LE JOUEUR (28/11/2026). ApplyOverrides ne pose que les cles presentes :
        -- une cle retiree gardait chez le client la derniere valeur du panel jusqu'a la reconnexion, alors que le
        -- serveur revenait au defaut (ApplyIncrementalDiff, sv_ark_balance.lua). Pour un mouvement predit (garde de la
        -- Chastiefol, ralenti du Miroir, monture) client et serveur divergeaient. On y repose le defaut, comme lui.
        for key in pairs(avant) do
            if ARK_EQ.Values[key] == nil then
                local def, ref = ARK_EQ.Definitions[key], ARK_EQ._TechRefs[key]
                if def and ref and def[1] ~= nil then ARK_EQ.ApplyRefToOriginal(ref, def[1]) end
            end
        end

        -- Une table vide ne dit pas si le serveur n'a aucun override ou si le
        -- blob n'est pas encore arrive (il part 3s apres le spawn). Les
        -- interfaces qui affichent une valeur d'equipement doivent pouvoir
        -- distinguer les deux, sinon elles annoncent une valeur de base comme
        -- si c'etait la valeur appliquee.
        ARK_EQ.ValuesSynced = true

        -- LE PANEL PRIME AUSSI CHEZ LE JOUEUR (09/10/2026). Les configs
        -- partagees appellent ApplyOverrides a leur chargement, quand Values
        -- est encore VIDE chez le client (il arrive ~3 s apres le spawn) : le
        -- client gardait les valeurs du code. Le serveur appliquait le grade du
        -- panel, mais l'arbre du joueur grisait le bouton avec celui du code
        -- (Geole de Paille : tokubetsu_jonin au panel, jonin dans le code) et
        -- la demande ne partait jamais. Les valeurs sont posees telles quelles
        -- (pas de cumul) : rappeler a chaque synchro est sans risque.
        -- Les arbres charges avant ARK_EQ (KG, classes) n'ont aucune reference
        -- chez le client tant qu'on ne les enregistre pas : ApplyOverrides les
        -- sautait (voir EnregistrerArbresManquants).
        if ARK_EQ.EnregistrerArbresManquants then ARK_EQ.EnregistrerArbresManquants() end
        if ARK_EQ.ApplyOverrides then ARK_EQ.ApplyOverrides() end

        -- Les interfaces qui LISENT une valeur au dessin se corrigent seules.
        -- Celles qui l'ont RECOPIEE quelque part (le prix d'un objet dans le
        -- catalogue d'inventaire, par exemple) doivent etre prevenues.
        hook.Run("ARK_EQ_ValuesSynced", ARK_EQ.Values)
    end)
end

