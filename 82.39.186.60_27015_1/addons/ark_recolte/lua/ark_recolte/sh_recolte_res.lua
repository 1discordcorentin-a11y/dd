-- oink.industries
-- lua source: addons/ark_recolte/lua/ark_recolte/sh_recolte_res.lua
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

-- ============================================================================
--  ARK_RECOLTE — CE QUI POUSSE, ET OÙ
--
--  Ce fichier ne dit PAS ce qu'est une ressource — son nom, son icône, à quoi
--  elle sert : tout ça vit dans `ARK_CRAFT.RES`, une seule fois. Ici on ne dit
--  que ce qui concerne la récolte : de quel décor ça sort, combien on en tire,
--  combien de fois, et en combien de temps ça repousse.
--
--  DEUX REGISTRES POUR LA MÊME CHOSE, C'ÉTAIT LE BUG D'ORIGINE. La livraison
--  décrivait ses ressources trois fois — dans la récolte, dans le stock de
--  l'atelier, dans les recettes — sous trois noms différents. Aucune des cent
--  deux recettes de l'atelier n'était réalisable. Un seul registre, et la
--  question ne se pose plus.
-- ============================================================================

ARK_RECOLTE = ARK_RECOLTE or {}

--- La portée, en unités.
---
--- `Portee` sert au serveur pour valider, `Invite` au client pour afficher
--- l'invite. L'invite est plus large que la portée : voir « E » à l'écran puis
--- s'apercevoir qu'on est trop loin est plus agréable que l'inverse.
ARK_RECOLTE.Portee = 150
ARK_RECOLTE.Invite = 240

--- Jusqu'où l'étiquette 3D d'un gisement se lit.
---
--- TROIS PORTÉES, ET ELLES NE FONT PAS LE MÊME MÉTIER. Le nom d'un gisement
--- sert à le REPÉRER — de loin, en traversant une clairière, comme le nom d'un
--- coffre se lit d'un bout à l'autre d'une pièce. Le badge « E » sert à dire
--- « c'est maintenant », et il doit rester collé à ce que le serveur accepte.
---
--- Les confondre donnait le choix entre deux défauts : un nom qu'on ne voit
--- qu'une fois le nez dessus, ou un « E » qui s'affiche à trente mètres et ne
--- répond pas. Séparées, chacune fait ce pour quoi elle est là.
ARK_RECOLTE.Etiquette = 900

--- À quel point il faut regarder le nœud. 1 = pile dessus, 0 = n'importe où.
ARK_RECOLTE.Visee = 0.55

--- Le délai de repousse. TROIS CENTS SECONDES, POUR TOUS LES POINTS.
---
--- UN SEUL DÉFAUT, ÉCRIT UNE FOIS. Il vivait en dur dans `Epuiser`, loin de la
--- configuration : deux endroits à penser, dont un qu'on ne relit jamais. Ce
--- n'est PAS un second système de repousse — le point s'éteint et se rallume
--- toujours sur place, même entité, même position ; seule la durée vient d'ici.
---
--- IL N'Y A PLUS AUCUNE SURCHARGE, ET C'EST LA REGLE.
---
--- Vingt-et-une valeurs differentes trainaient dans les decors et les fiches —
--- 40, 70, 90, 95, 110, 140, 150, 170, 180, 190, 200, 220 — sans qu'aucune ne
--- soit justifiee nulle part. Elles sont toutes retirees : chaque point
--- repousse en cinq minutes.
---
--- Une exception reste possible, mais elle doit etre ECRITE : on remet un
--- `repousse = <n>` dans la fiche concernee, avec le commentaire qui dit
--- pourquoi. Sans commentaire, c'est une derive, pas une exception.
ARK_RECOLTE.RepousseDefaut = 300

--- Le temps minimal entre deux récoltes du même joueur.
---
--- Ce n'est pas un confort, c'est l'anti-macro : sans lui, un script qui
--- relance la récolte à la seconde où la précédente aboutit moissonne en
--- continu, joueur absent. La cadence réseau, elle, est bridée à part.
ARK_RECOLTE.Repos = 0.6

--- Combien de gestes une recolte demande. Trois : on frappe, on frappe, on
--- frappe, et c'est fini. La duree suit ce compte, jamais l'inverse.
ARK_RECOLTE.Coups = 3

--- Au-dela, on cesse d'attendre l'animation et on la comprime.
---
--- Sans ce plafond, une sequence de quatre secondes ferait durer la recolte
--- douze secondes — personne ne tiendrait la touche aussi longtemps. Passe ce
--- point, mieux vaut un geste un peu rapide qu'une recolte interminable.
ARK_RECOLTE.CadenceMax = 2.0

-- ── Les trois actions ───────────────────────────────────────────────────────
--
--  MINER, COUPER, RAMASSER. Trois gestes, trois animations, et le type est
--  ECRIT sur chaque point — jamais deviné d'après le nom de la ressource. Un
--  éclat nocturne se mine alors qu'il pousse en grotte comme les spores, qui se
--  ramassent : aucune règle tirée du décor n'aurait donné les deux.
--
--  `sequence` est un nom de séquence du modèle joueur, apporté par l'extension
--  d'animation `anim_extension_*_mod20`. TOUS LES JOUEURS NE L'ONT PAS : un
--  modèle sans cette extension ne connaît pas ces noms. D'où `repli`, une
--  activité de base que tout squelette Half-Life possède. On vérifie avec
--  `LookupSequence` et on retombe dessus — la récolte n'est JAMAIS bloquée par
--  une animation manquante.
--
--  `cadence` : les secondes entre deux coups. Elle rythme le SON, et — pour
--  les gestes de type « coup » — la relance de l'animation. Les deux partent
--  au meme tour : un coup de pioche qu'on entend sans le voir se remarque
--  tout de suite.
--
--  `geste` : « coup » ou « boucle ». Un COUP est une sequence qui frappe une
--  fois ; on la rejoue a chaque cadence, sinon le joueur pioche une seule fois
--  pour trois impacts sonores. Une BOUCLE tourne d'elle-meme ; la relancer la
--  ferait repartir du debut a chaque fois et hacherait le mouvement.
--
--  LA CADENCE EST UN PLANCHER, PAS UNE LOI.
--
--  Un geste plus long qu'elle etait d'abord COUPE en plein mouvement — la hache
--  se levait trois fois sans jamais tomber. On l'a ensuite ACCELERE pour le
--  faire tenir : il est devenu frenetique. C'est la recolte qui cede
--  desormais. Le serveur mesure la sequence sur le modele du joueur, prend le
--  plus grand des deux, et rallonge la recolte d'autant. Le geste joue a sa
--  vitesse naturelle, entier, trois fois.
--  `outil` : le modele mis dans la main droite pendant l'action. C'est un
--  DECOR, pas un objet : aucune entite physique, aucune arme, rien dans le sac.
--
--  CINQ CHAMPS, ET `grip` EST LE PLUS IMPORTANT.
--
--     modele   le fichier
--     grip     LE POINT DU MODELE QUE LA MAIN TIENT, en coordonnees du modele
--     ang      comment l'outil est oriente par rapport a l'os de la main
--     pos      un ajustement fin APRES le calage du grip, dans le repere de l'os
--     echelle  la taille
--
--  ON NE SE FIE PAS A L'ORIGINE DU MODELE : elle n'est pas au meme endroit
--  d'un outil a l'autre. `grip` dit ou est la POIGNEE, et le rendu calcule le
--  reste. Il s'exprime en unites du modele, avant echelle.
--
--  CE QUI A ETE DIT DE CES DEUX MODELES, ET CE QUI A ETE DECIDE.
--
--  Une passe d'aout a conclu que `props_mining/pickaxe01.mdl` et
--  `props_forest/axe.mdl` n'existaient chez personne : `props_mining` et
--  `props_forest` viennent de Counter-Strike, ni dans la collection workshop
--  du serveur ni dans le contenu de base de GMod. Le serveur repondait vrai a
--  `util.IsValidModel` — la machine avait les jeux — pendant que le client ne
--  posait rien. Ils ont donc ete remplaces par une pelle et une hache de
--  bucheron du pack livre.
--
--  SLAYN A TRANCHE LE 31 AOUT 2026 : ce sont ces deux chemins-ci, et pas
--  d'autres. `banc_outil_modeles.lua` les exige au caractere pres.
--
--  Une chose a change entre-temps, et elle compte : `ARK_RECOLTE.OutilCreer`
--  ne demande plus l'avis du disque. Il cree d'abord par `ClientsideModel` et
--  juge l'entite obtenue ; `util.IsValidModel` n'a plus de droit de veto,
--  seulement une ligne d'information. Un modele monte par le workshop s'affiche
--  donc meme quand le systeme de fichiers dit non — ce qui etait justement le
--  defaut de l'editeur, et peut-etre celui-ci.
--
--  SI LA PIOCHE RESTE INVISIBLE EN JEU, c'est que le modele n'est vraiment pas
--  chez le client, et la reponse est de l'ajouter au contenu distribue — pas
--  de rechanger cette ligne.
--
--  ON NE SE FIE PAS A L'ORIGINE DU MODELE : elle n'est pas au meme endroit
--  d'un outil a l'autre. `grip` dit ou est la POIGNEE, et le rendu calcule le
--  reste. Il s'exprime en unites du modele, avant echelle. Les deux calages
--  ci-dessous different parce que les deux modeles n'ont pas le meme axe : la
--  pioche est longue en Z, la hache est couchee sur Y.
--
--  L'EDITEUR EN JEU REGLE LE RESTE. `ark_recolte_calib_*` et le menu de calage
--  permettent d'ajuster grip, angle, position et echelle a chaud : les valeurs
--  ci-dessous sont un point de depart raisonne, pas une verite.
ARK_RECOLTE.Actions = {
    -- TROIS COUPS EN TROIS SECONDES, POUR LES TROIS GESTES.
    --
    -- `pick_axe_hit_01` frappe une fois : c'est un coup, pas une boucle. Avec
    -- une duree de 3 s et une cadence de 1 s, la pioche tombe a 0, 1 et 2
    -- secondes — trois fois, chaque fois avec son impact sonore.
    miner    = { sequence = "toshi_arkaia_pickaxe_pick_axe_hit_01",
                 repli = ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE,
                 cadence = 1.0, geste = "coup",
                 -- CES DEUX CHEMINS SONT UNE DECISION VISUELLE DE SLAYN.
                 --
                 -- La pioche et la hache ont ete remplacees une fois par une
                 -- pelle et une hache de bucheron, au motif qu'elles seraient
                 -- invisibles chez les clients. Slayn a tranche le 31 aout :
                 -- ce sont ces modeles-ci, et pas d'autres. `banc_outil_modeles`
                 -- les exige au caractere pres — on ne les remplace plus « en
                 -- passant » parce qu'un controle par le nom de fichier a dit
                 -- non.
                 --
                 -- LA MAIN TIENT LE BAS DU MANCHE, pas son extremite : 8 unites
                 -- au-dessus du pied, la ou se ferme un poing.
                 --
                 -- POSITION ET ANGLE RELEVES A L'OEIL, dans l'editeur en jeu
                 -- (`ark_recolte_calib_menu`), et recopies tels quels. Ce ne
                 -- sont pas des chiffres calcules : ils viennent de ce que
                 -- Slayn voit sur son ecran, et c'est la seule mesure qui vaut
                 -- pour une prise en main.
                 outil = { modele = "models/props_mining/pickaxe01.mdl",
                           grip = Vector(0, 0, 8),
                           ang  = Angle(180.56, -35.93, 0),
                           pos  = Vector(3.21, -2.56, 9.23),
                           echelle = 1 } },
    -- LA HACHE FRAPPE AUSSI, MAINTENANT.
    --
    -- `chop_loop_01` porte « loop » dans son nom et a longtemps tourne d'un
    -- bloc : on voyait une coupe continue pendant que le son, lui, battait la
    -- mesure. Relancee sans bouclage a chaque cadence, elle joue une passe par
    -- coup, comme la pioche.
    --
    -- SI ELLE PARAIT HACHEE EN JEU, c'est que le cycle dure plus d'une
    -- seconde et se fait couper au milieu. Une seule ligne a changer alors :
    -- `geste = "boucle"` la remet d'un bloc, et elle repart comme avant.
    couper   = { sequence = "toshi_arkaia_chop_chop_loop_01",
                 repli = ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE,
                 cadence = 1.0, geste = "coup",
                 -- LA HACHE EST COUCHEE dans son propre repere : son manche
                 -- suit Y, pas Z — d'ou son grip sur Y la ou la pioche a le
                 -- sien sur Z, et le roulis qui remet les deux outils dans la
                 -- meme main.
                 --
                 -- Comme pour la pioche, position et angle sont releves a
                 -- l'oeil dans l'editeur en jeu, pas calcules.
                 outil = { modele = "models/props_forest/axe.mdl",
                           grip = Vector(0, 12, 0),
                           ang  = Angle(182.94, -194.69, -88.1),
                           pos  = Vector(3.33, -2.03, 8.52),
                           echelle = 1 } },
    -- RAMASSER N'A PAS D'OUTIL. On cueille a la main, et le dire explicitement
    -- vaut mieux qu'un `nil` qu'on prendrait pour un oubli.
    -- ON SE BAISSE TROIS FOIS, comme on frappe trois fois. C'est un geste
    -- unique : il partait une fois pour toute la cueillette, et les
    -- froissements suivants venaient d'un joueur immobile.
    --
    -- `arkaia_emotes_v2_pick` REMPLACE `toshi_arkaia_harvest_standing_
    -- harvest_down` depuis le 31 aout, choix de Slayn. Le pack d'emotes v2 est
    -- deja monte — `ark_academie_assis` y puise son `sit2`.
    ramasser = { sequence = "arkaia_emotes_v2_pick",
                 repli = ACT_GMOD_GESTURE_ITEM_GIVE,
                 cadence = 1.0, geste = "coup",
                 outil = nil }
}

--- L'os de la main droite. Un seul endroit, au cas ou un modele joueur nomme
--- le sien autrement un jour.
ARK_RECOLTE.OsMainDroite = "ValveBiped.Bip01_R_Hand"

--- Le numero d'un outil, pour le reseau. 0 = aucun / retire.
ARK_RECOLTE.OUTILS = { "miner", "couper" }
ARK_RECOLTE.OUTIL_ID = {}
for i, a in ipairs(ARK_RECOLTE.OUTILS) do ARK_RECOLTE.OUTIL_ID[a] = i end
ARK_RECOLTE.BITS_OUTIL = 3

--- L'outil d'une action, ou nil.
function ARK_RECOLTE.Outil(action)
    local a = ARK_RECOLTE.Actions[action]
    return a and a.outil or nil
end

-- ── Les décors ──────────────────────────────────────────────────────────────
--
--  Le modèle, le geste, le son et la durée par famille de gisement. Chaque
--  ressource peut redéfinir n'importe laquelle de ces valeurs.
-- TROIS SECONDES PARTOUT, ET TROIS GESTES.
--
--  Les durees allaient de 1,6 a 3 s pour une cadence de 0,7 ou 0,9 : aucun
--  compte ne tombait rond. Le dernier impact sonnait a mi-chemin d'un geste qui
--  n'existait pas, et les cueillettes courtes s'expediaient en deux sons.
--
--  Une seule regle desormais : trois secondes, une cadence d'une seconde,
--  trois gestes qu'on voit et qu'on entend ensemble. Une ressource peut
--  toujours redefinir sa duree — mais qu'elle le fasse alors par multiple
--  entier de la cadence, sans quoi le dernier geste retombe dans le vide.
ARK_RECOLTE.Decors = {
    mine   = { modele = "models/props_wasteland/rock_cluster01a.mdl",
               action = "miner", son = "roche", duree = 3.0},
    bois   = { modele = "models/toshi/arkaia/kr/nature/villageoak.mdl",
               action = "ramasser", son = "bois", duree = 3.0},
    arbre  = { modele = "models/toshi/arkaia/kr/nature/tree_apple_01.mdl",
               action = "couper", son = "bois", duree = 3.0},
    plante = { modele = "models/toshi/arkaia/kr/foret/fern.mdl",
               action = "ramasser", son = "plante", duree = 3.0},
    grotte = { modele = "models/toshi/arkaia/kr/foret/mushroom.mdl",
               action = "ramasser", son = "roche", duree = 3.0},
    source = { modele = "models/toshi/arkaia/kr/palais/well.mdl",
               action = "ramasser", son = "eau", duree = 3.0},

    -- ── LES MATIERES ANIMALES, DEVENUES DES POINTS COMME LES AUTRES ────────
    --
    --  Ce decor etait annonce comme temporaire, le temps que les betes
    --  arrivent. Les betes ne viendront pas : `ark_creature`, l'araignee et le
    --  sanglier ont ete retires du jeu, avec leurs zones.
    --
    --  Os, corne et venin sont donc des POINTS DE RECOLTE DEFINITIFS. On les
    --  pose au menu Q comme un filon ou une plante, on les recolte au meme
    --  geste, ils repoussent en cinq minutes, et AUCUNE bete n'apparait.
    --
    --  `source = "reste_animal"` reste : elle dit d'ou vient la matiere, et
    --  une mission qui compterait « ramasser du venin » sait la distinguer
    --  d'un filon. Elle n'a plus rien de transitoire.
    reste_animal = { modele = "models/props_junk/wood_crate001a.mdl",
                     action = "ramasser", son = "plante", duree = 3.0 }
}

-- ── LES SONS D'ORIGINE, PLUS JOUES ─────────────────────────────────────────
--
--  Ces six sons du jeu de base tenaient lieu de bruitage avant l'arrivee des
--  enregistrements du workshop. `Gisement()` remplit toujours le champ `son`
--  avec eux, mais PLUS PERSONNE NE LE LIT : la recolte passe desormais par
--  `SonsRecolte` et `Variante`, juste en dessous.
--
--  On les garde le temps que les fichiers du workshop soient distribues a
--  tous les clients. Le champ `son` des gisements reste par ailleurs une
--  etiquette de matiere lisible — roche, metal, bois — independamment de ce
--  qu'on en fait sonner.
ARK_RECOLTE.Sons = {
    roche  = "physics/concrete/concrete_break2.wav",
    metal  = "physics/metal/metal_box_impact_hard2.wav",
    bois   = "physics/wood/wood_plank_break1.wav",
    plante = "physics/cardboard/cardboard_box_impact_soft2.wav",
    eau    = "ambient/water/water_spray1.wav",
    prise  = "items/ammo_pickup.wav"
}

-- ── LES SONS DE RECOLTE, PAR FAMILLE DE GESTE ──────────────────────────────
--
--  Trois familles, deux moments chacune : le COUP qui se repete pendant
--  l'effort, et la FIN qui ne sonne qu'une fois.
--
--  AUCUN WAV N'EST DANS CE DEPOT. Les fichiers vivent dans l'item Workshop et
--  arrivent chez le joueur par la collection ; on ne reference que leur
--  chemin. Copier deux mega-octets de son dans un depot de code, c'est le
--  gonfler pour rien et se condamner a le refaire a chaque retouche.
--
--  QUE DES SONS COURTS. Pas un seul en boucle : la cadence vient du serveur,
--  qui rejoue un coup a intervalle regulier. Un son boucle survivrait a
--  l'arret de la recolte et resterait colle au point.
ARK_RECOLTE.SonsRecolte = {
    -- Le pic sur la pierre et le metal.
    miner = {
        coup = { "arkaia/recolte/miner_hit_01.wav",
                 "arkaia/recolte/miner_hit_02.wav",
                 "arkaia/recolte/miner_hit_03.wav" },
        fin  = { "arkaia/recolte/miner_break_01.wav",
                 "arkaia/recolte/miner_break_02.wav",
                 "arkaia/recolte/miner_break_03.wav" },
    },
    -- La hache dans le bois.
    couper = {
        coup = { "arkaia/recolte/tree_hit_01.wav",
                 "arkaia/recolte/tree_hit_02.wav",
                 "arkaia/recolte/tree_hit_03.wav" },
        fin  = { "arkaia/recolte/tree_break_01.wav",
                 "arkaia/recolte/tree_break_02.wav",
                 "arkaia/recolte/tree_break_03.wav" },
    },
    -- La main dans les plantes, les branches et les restes. Pas de `fin` :
    -- une touffe d'herbe ne se BRISE pas, elle se cueille jusqu'a la derniere.
    -- C'est `gain` qui marque la reussite du ramassage.
    ramasser = {
        coup = { "arkaia/recolte/gather_rustle_01.wav",
                 "arkaia/recolte/gather_rustle_02.wav",
                 "arkaia/recolte/gather_rustle_03.wav",
                 "arkaia/recolte/gather_rustle_04.wav" },
        gain = { "arkaia/recolte/gather_gain_01.wav",
                 "arkaia/recolte/gather_gain_02.wav",
                 "arkaia/recolte/gather_gain_03.wav",
                 "arkaia/recolte/gather_gain_04.wav" },
    },
}

--- Une variante, jamais la meme deux fois de suite.
---
--- `memoire` est la table de la SESSION du joueur : deux personnes qui
--- recoltent deux points differents ne partagent donc rien. Sans ca, l'une
--- interdirait a l'autre la variante qu'elle vient d'entendre — et sur un
--- filon a deux, les sons se mettraient a alterner tout seuls.
---
--- Rend `nil` si la famille n'existe pas : la recolte continue en silence
--- plutot que de faire jouer au moteur son son de remplacement.
function ARK_RECOLTE.Variante(memoire, action, moment)
    local fam = ARK_RECOLTE.SonsRecolte[action]
    local jeu = fam and fam[moment]
    if not jeu or #jeu == 0 then return nil end
    if #jeu == 1 then return jeu[1] end

    local cle = action .. ":" .. moment
    local dernier = memoire and memoire[cle]
    local i = math.random(#jeu)
    -- Un seul re-tirage suffit : avec trois variantes ou plus, tomber deux
    -- fois de suite sur l'interdite est impossible apres decalage.
    if jeu[i] == dernier then i = (i % #jeu) + 1 end
    if memoire then memoire[cle] = jeu[i] end
    return jeu[i]
end

ARK_RECOLTE.Gestes = {
    pioche  = ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE,
    coupe   = ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE,
    cueille = ACT_GMOD_GESTURE_ITEM_GIVE,
    puise   = ACT_GMOD_GESTURE_ITEM_GIVE
}

-- ── Les gisements ───────────────────────────────────────────────────────────
--
--  `min`/`max` : ce qu'on tire d'une récolte. `charges` : combien de fois avant
--  épuisement. `repousse` : les secondes avant réapparition, quand elle diffère
--  de celle du décor.
--
--  LA RÉPARTITION EST UNE RÈGLE DE JEU, pas un détail : la spec §2 interdit de
--  tout mettre dans la mine. Les plantes sont en forêt, l'eau aux sources, les
--  spores dans les grottes humides.
ARK_RECOLTE.Gisements = {
    -- Mine et grottes
    fer               = { decor = "mine", action = "miner",
                        modele = "models/slayn/arkaia/palia/arkaia_iron.mdl",   son = "metal", min = 1, max = 2, charges = 5 },
    cuivre            = { decor = "mine", action = "miner",
                        modele = "models/slayn/arkaia/palia/arkaia_copper.mdl",   son = "metal", min = 1, max = 2, charges = 5 },
    etain             = { decor = "mine", action = "miner",
                        modele = "models/slayn/arkaia/palia/arkaia_tin.mdl",   son = "metal", min = 1, max = 2, charges = 5 },
    argent            = { decor = "mine", action = "miner",
                        modele = "models/slayn/arkaia/palia/arkaia_silver.mdl",   son = "metal", min = 1, max = 1, charges = 4 },
    -- Entre crochets : `or` est un mot-clé Lua, il ne peut pas s'écrire nu.
    ["or"]            = { decor = "mine", action = "miner",
                        modele = "models/slayn/arkaia/palia/arkaia_gold.mdl",   son = "metal", min = 1, max = 1, charges = 3},
    titane            = { decor = "mine", action = "miner",
                        modele = "models/slayn/arkaia/palia/arkaia_titanium.mdl",   son = "metal", min = 1, max = 1, charges = 3},
    charbon           = { decor = "mine", action = "miner",
                        modele = "models/slayn/arkaia/palia/arkaia_coal.mdl",   min = 1, max = 3, charges = 6 },
    -- LA PIERRE A ENFIN LE SIEN.
    --
    -- Elle a porte `props_mining/caverocks_cluster01.mdl` — du contenu
    -- Counter-Strike, que GMod ne monte pas d'office : les clients sans CS
    -- voyaient un gisement INVISIBLE sur lequel la touche repondait quand
    -- meme. On l'avait alors laissee sans modele, a heriter du rocher de sa
    -- famille, qui s'est revele introuvable lui aussi.
    --
    -- `arkaia_stone` la remet dans le meme item workshop que ses voisines de
    -- filon — fer, charbon, cuivre. Une seule source de contenu pour toute la
    -- mine, et plus de rocher emprunte a un jeu que personne n'a.
    pierre            = { decor = "mine", action = "miner",
                        modele = "models/slayn/arkaia/palia/arkaia_stone.mdl",
                        min = 2, max = 3, charges = 6},
    obsidienne        = { decor = "mine", action = "miner",
                        modele = "models/slayn/arkaia/palia/arkaia_obsidian.mdl",   min = 1, max = 2, charges = 4 },
    cristal           = { decor = "mine", action = "miner",
                        modele = "models/slayn/arkaia/palia/arkaia_crystal.mdl",   min = 1, max = 2, charges = 4},
    ambre             = { decor = "mine", action = "miner",
                        modele = "models/slayn/arkaia/palia/arkaia_amber_02.mdl",   min = 1, max = 1, charges = 3},
    spores_brutes     = { decor = "grotte", action = "ramasser",
                        modele = "models/slayn/arkaia/palia/arkaia_oregano_01.mdl", min = 1, max = 2, charges = 5 },
    eclat_nocturne    = { decor = "grotte", action = "miner",
                        modele = "models/slayn/arkaia/palia/arkaia_shard_of_night_02.mdl", min = 1, max = 1, charges = 3},

    -- ── L'ARBRE A SEVE ─────────────────────────────────────────────────────
    --
    --  LE PREMIER POINT QUI NE PORTE PAS LE NOM D'UNE RESSOURCE. Partout
    --  ailleurs la clé EST une ressource d'artisanat : c'est elle qui donne le
    --  nom affiché, l'icône et ce qui est crédité. Un arbre qui donne deux
    --  choses ne rentre pas dans ce moule — il ne peut pas s'appeler
    --  `branche`, il y aurait deux points du même nom et le panneau les
    --  confondrait.
    --
    --  Alors il DÉCLARE ce qu'il produit au lieu de l'être. `produit` porte le
    --  nom, l'icône et le crédit principal ; `bonus` la récompense secondaire,
    --  qui ne tombe pas à tous les coups.
    --
    --  UNE SEULE CHARGE PAR CYCLE, même quand les deux tombent. La charge se
    --  consomme une fois, avant les crédits — sinon un arbre chanceux se
    --  viderait deux fois plus vite qu'un arbre ordinaire.
    --  `nom` PARCE QUE LE POINT N'EST PAS SA RECOMPENSE. Sans lui, l'arbre
    --  empruntait le libellé de ce qu'il produit et s'affichait « Branche » —
    --  le même nom que la bûche posée au sol, dans le panneau comme dans le
    --  HUD. Deux points différents, deux noms. Les messages de gain, eux, ne
    --  changent pas : ils nomment la RESSOURCE créditée, branche ou sève.
    arbre_seve        = { decor = "arbre", action = "couper",
                        nom = "Arbre à sève",
                        modele = "models/toshi/arkaia/kr/nature/tree_apple_01.mdl",
                        produit = "branche",
                        min = 2, max = 4, charges = 8, duree = 3.0,
                        bonus = { res = "seve_brute", chance = 0.60, min = 1, max = 2 } },

    -- Forêts et plaines
    branche           = { decor = "bois", action = "ramasser",
                        modele = "models/slayn/arkaia/palia/arkaia_ebonywood_01.mdl",   min = 1, max = 3, charges = 6 },
    -- LA SEVE NE SE RAMASSE PLUS AU SOL. Une fiole posee dans l'herbe ne
    -- racontait rien : la seve vient d'un arbre qu'on entaille. Elle reste un
    -- objet F4 et un ingredient — seule sa PROVENANCE change, et c'est
    -- `arbre_seve` plus bas qui la donne desormais, en recompense secondaire.
    seve_brute        = { decor = "arbre", action = "ramasser", posable = false,
                        modele = "models/toshi/arkaia/sm_bottle_1_v01.mdl",  min = 1, max = 2, charges = 5 },
    fibre_vegetale    = { decor = "plante", action = "ramasser",
                        modele = "models/toshi/arkaia/sm_plant_5_v01.mdl", min = 1, max = 2, charges = 6 },
    herbe_medicinale  = { decor = "plante", action = "ramasser",
                        modele = "models/toshi/arkaia/sm_plant_4_v01.mdl", min = 1, max = 2, charges = 5 },
    fleur_de_celerite = { decor = "plante", action = "ramasser",
                        modele = "models/toshi/arkaia/sm_plant_2_v01.mdl", min = 1, max = 1, charges = 4},
    fleur_nocturne    = { decor = "plante", action = "ramasser",
                        modele = "models/slayn/arkaia/palia/arkaia_shard_of_night_01.mdl", min = 1, max = 1, charges = 4},

    -- ── Sources — PAS ENCORE POSABLE ───────────────────────────────────────
    --
    --  `eau_pure` ne se ramasse pas sur un prop pose au sol : elle se puise
    --  PRES DE L'EAU, et ce mecanisme n'existe pas encore. En attendant, elle
    --  n'a volontairement pas de cle `modele` — mais ca ne suffisait pas : le
    --  repli `g.modele or d.modele` lui faisait heriter du puits du decor
    --  `source`, et elle se posait comme un gisement ordinaire, avec un puits
    --  au milieu d'un champ. `posable = false` ferme la porte a l'endroit ou
    --  elle etait ouverte.
    eau_pure          = { decor = "source", action = "ramasser", min = 1, max = 2, charges = 8,
                          posable = false },

    -- ── LE PUITS — UNE SOURCE, PAS UN GISEMENT ─────────────────────────────
    --
    --  Il donne `eau_pure` sans jamais se vider : aucune charge consommee,
    --  aucun epuisement, aucune repousse, aucun temps mort entre deux seaux.
    --  Seule la duree de maintien de la touche s'applique encore — c'est elle
    --  qui fait le geste, et elle reste celle d'un ramassage ordinaire.
    --
    --  IL SE POSE, LUI. `eau_pure` reste non posable — elle attend sa recolte
    --  au bord de l'eau. Le puits est l'autre chemin vers la meme matiere :
    --  un decor qu'on installe, qui ne s'use pas, et qu'on retrouve intact.
    --
    --  MEMES QUANTITES QUE `eau_pure` : un a deux seaux. Ce n'est pas une
    --  source plus genereuse, c'est une source qui dure.
    puits_eau         = { decor = "source", action = "ramasser",
                          modele = "models/toshi/arkaia/kr/palais/well.mdl",
                          produit = "eau_pure", nom = "Puits",
                          min = 1, max = 2,
                          inepuisable = true },

    -- ── Restes animaux — SOURCE TEMPORAIRE ─────────────────────────────────
    --
    --  La spec §4 veut que ces trois matières tombent de créatures réellement
    --  tuées, « JAMAIS node immobile ». C'est toujours la cible. Mais les bêtes
    --  sont reportées, et sans elles VINGT-DEUX recettes sur cent cinquante-cinq
    --  sont introuvables : les quatre familles de colliers, `plaque_osseuse`,
    --  `manche_renforce`, `bottes_resistance_t1`, et trois préparations
    --  d'alchimie. Un métier entier attend trois matières qui n'entrent nulle
    --  part dans le jeu.
    --
    --  On les rend donc ramassables au sol, EN LE DISANT. `source` marque ces
    --  points d'un nom qui n'appartient qu'à eux, et l'événement de récolte le
    --  porte jusqu'aux missions.
    --
    --  LES RENDEMENTS SUIVENT CE QUE LÂCHAIENT LES BÊTES, à une nuance près :
    --  un point au sol n'a pas de jet de chance. La corne tombait à 45 % du
    --  sanglier — elle reste donc à une unité et trois charges, pour ne pas
    --  devenir la matière commune qu'elle n'est pas.
    os     = { decor = "reste_animal", action = "ramasser", source = "reste_animal",
               modele = "models/toshi/arkaia/sm_bone_1.mdl",
               min = 1, max = 3, charges = 5},

    corne  = { decor = "reste_animal", action = "ramasser", source = "reste_animal",
               modele = "models/toshi/arkaia/sm_horn.mdl",
               min = 1, max = 1, charges = 3},

    -- LA FIOLE PLUTÔT QUE L'ARAIGNÉE. Poser le modèle entier de la bête, ce
    -- serait annoncer la créature qu'on vient justement de reporter — et un
    -- cadavre d'araignée immobile qu'on « cueille » ne raconte rien de bon.
    -- `props_lab/jar01a` est un modèle Source standard, donc présent chez tout
    -- le monde sans dépendre du contenu workshop, et `ark_medical` le pose déjà
    -- dans le monde pour ses échantillons.
    venin  = { decor = "reste_animal", action = "ramasser", source = "reste_animal",
               modele = "models/toshi/arkaia/sm_toad.mdl",
               min = 1, max = 2, charges = 4}
}

--- Les matières d'origine animale : os, corne, venin.
---
--- Sert aux commandes : `ark_gisement_poser` les refuse, `ark_reste_poser` ne
--- prend qu'elles. Deux vocabulaires étanches — non plus parce que l'une des
--- deux serait provisoire, mais parce qu'un administrateur qui cherche un
--- filon et un autre qui cherche du venin ne cherchent pas la même chose.
---
--- Au menu Q elles n'ont AUCUNE difference : ce sont des points comme les
--- autres, `ark_node_os`, `ark_node_corne`, `ark_node_venin`.
function ARK_RECOLTE.EstReste(id)
    local g = ARK_RECOLTE.Gisements[id]
    return (g and g.source == "reste_animal") and true or false
end

--- Les identifiants des restes, triés.
function ARK_RECOLTE.Restes()
    local t = {}
    for id in pairs(ARK_RECOLTE.Gisements) do
        if ARK_RECOLTE.EstReste(id) then t[#t + 1] = id end
    end
    table.sort(t)
    return t
end

--- Les identifiants des VRAIS gisements — tout sauf les restes.
---
--- CE QUI NE SE POSE PAS N'APPARAIT PAS. C'est cette liste que lisent le
--- panneau PVE et les commandes ; y laisser une ressource qu'on refusera
--- ensuite, c'est promettre un bouton qui ne marche pas.
function ARK_RECOLTE.Permanents()
    local t = {}
    for id in pairs(ARK_RECOLTE.Gisements) do
        if not ARK_RECOLTE.EstReste(id) and ARK_RECOLTE.Posable(id) then
            t[#t + 1] = id
        end
    end
    table.sort(t)
    return t
end

-- ── Les bêtes ───────────────────────────────────────────────────────────────
--
--  `depouille` : ce qu'on trouve sur la carcasse, avec sa chance propre — une
--  corne ne se ramasse pas aussi souvent qu'un os.
--
--  `agressive` : elle charge quand on la frappe, au lieu de détaler. Un
--  sanglier charge ; un cerf s'enfuirait.
--
--  LA DÉPOUILLE EST COHÉRENTE AVEC LA BÊTE, la spec §4 y insiste : « sanglier :
--  os, pas de venin ». Le venin viendra d'une bête qui en a.
ARK_RECOLTE.Creatures = {
    sanglier = {
        nom           = "Sanglier",
        vie           = 90,
        degats        = 12,
        cadence       = 1.4,          -- secondes entre deux coups
        vitesse       = 90,           -- unités par seconde, au pas
        rayon         = 500,          -- de combien il s'écarte de son coin
        agressive     = true,
        duree_colere  = 9,
        depouille = {
            { res = "os",    min = 1, max = 3, chance = 100 },
            { res = "corne", min = 1, max = 1, chance = 45 }
        }
    },

    --  Le venin ne pouvait venir d'un sanglier : la spec le dit en toutes
    --  lettres. Il fallait donc une bête qui en porte.
    --
    --  Plus fragile et plus rapide que le sanglier, mais elle empoisonne — un
    --  adversaire qu'on ne traite pas de la même façon, ce qui est le seul
    --  intérêt d'avoir deux bêtes plutôt qu'une avec deux dépouilles.
    araignee = {
        nom           = "Araignée des bois",
        vie           = 55,
        degats        = 9,
        cadence       = 1.1,
        vitesse       = 130,
        rayon         = 400,
        agressive     = true,
        duree_colere  = 11,
        poison        = { duree = 6, intervalle = 1.5, degats = 3 },
        depouille = {
            { res = "venin", min = 1, max = 2, chance = 85 },
            { res = "fibre_vegetale", min = 1, max = 2, chance = 40 }
        }
    }
}

--- La fiche d'une bête, ou `nil`.
function ARK_RECOLTE.Creature(espece)
    return ARK_RECOLTE.Creatures[espece]
end

--- Tout ce qu'il faut savoir pour récolter `id`, ou `nil`.
---
--- Le décor et la ressource sont recollés ici, une fois par appel. La table
--- rendue est NEUVE : elle est lue au démarrage d'une récolte, pas par image,
--- donc l'allocation ne coûte rien — et une table partagée qu'un appelant
--- modifierait par mégarde coûterait beaucoup plus.
function ARK_RECOLTE.Gisement(id)
    local g = ARK_RECOLTE.Gisements[id]
    if not g then return nil end

    local d = ARK_RECOLTE.Decors[g.decor]
    if not d then return nil end

    -- Le nom et l'icône viennent du registre de l'artisanat : ils n'existent
    -- qu'à un seul endroit.
    -- CE QU'IL PRODUIT, PAS COMMENT IL S'APPELLE. Un point ordinaire produit
    -- la ressource qui lui donne son nom ; l'arbre produit `branche` tout en
    -- s'appelant `arbre_seve`. Le nom affiché et l'icône suivent le produit.
    local produit = g.produit or id
    local r = ARK_CRAFT and ARK_CRAFT.RES and ARK_CRAFT.RES[produit]

    return {
        id       = id,
        produit  = produit,
        bonus    = g.bonus,
        -- LE NOM DU POINT D'ABORD, celui de sa recompense ensuite. Presque
        -- tous les points n'ont pas de `nom` : ils s'appellent comme ce qu'ils
        -- donnent, et rien ne change pour eux.
        label    = g.nom or (r and r.label) or id,
        icone    = r and r.icone,
        -- D'OÙ ÇA VIENT, ET C'EST TRANSMIS JUSQU'À L'ÉVÉNEMENT. Le chemin de
        -- récolte écrivait « gisement » en dur : un reste animal se serait
        -- annoncé comme un filon de minerai.
        source   = g.source or "gisement",
        modele   = g.modele or d.modele,
        -- L'ACTION EST TRANSMISE, PAS RECALCULEE. Le serveur la lit une fois
        -- au démarrage d'une récolte et ne la redemande plus.
        action   = g.action or d.action,
        son      = ARK_RECOLTE.Sons[g.son or d.son] or ARK_RECOLTE.Sons.roche,
        duree    = g.duree or d.duree,
        repousse = g.repousse or d.repousse or ARK_RECOLTE.RepousseDefaut,
        min      = g.min or 1,
        max      = g.max or 1,
        charges  = g.charges or 4,
        -- UNE SOURCE NE SE VIDE PAS. Le drapeau est explicite parce que le
        -- contraire — un compteur enorme — serait un mensonge : il finirait
        -- par tomber, le point disparaitrait, et personne ne saurait pourquoi
        -- des mois plus tard. Ici la regle se lit, et le compteur du puits ne
        -- bouge jamais d'un cran.
        inepuisable = g.inepuisable == true
    }
end

--- Ce gisement existe-t-il ?
function ARK_RECOLTE.Existe(id)
    return ARK_RECOLTE.Gisements[id] ~= nil
end

--- Peut-on POSER un point de cette ressource ?
---
--- EXISTER ET SE POSER SONT DEUX CHOSES. `eau_pure` existe — elle est une
--- ressource d'artisanat, elle a un nom, une icone, des charges — mais elle ne
--- doit pas se poser tant que sa recolte pres de l'eau n'est pas ecrite. Une
--- ressource sans `posable` reste posable : le defaut ne change pour personne.
function ARK_RECOLTE.Posable(id)
    local g = ARK_RECOLTE.Gisements[id]
    if not g then return false end
    return g.posable ~= false
end

--- Les identifiants POSABLES, triés. Sert au menu de pose et aux commandes.
function ARK_RECOLTE.Liste()
    local t = {}
    for id in pairs(ARK_RECOLTE.Gisements) do
        if ARK_RECOLTE.Posable(id) then t[#t + 1] = id end
    end
    table.sort(t)
    return t
end

