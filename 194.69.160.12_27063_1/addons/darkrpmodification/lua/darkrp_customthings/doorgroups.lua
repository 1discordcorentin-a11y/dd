-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/doorgroups.lua
--[[---------------------------------------------------------------------------
GROUPES DE PORTES — refonte des grades (2026-08-30)
---------------------------------------------------------------------------
Les grades ont ete refondus : chaque regiment est passe de 14-16 grades a 5 ou 6
(Recruit / Enlisted Man / Junior NCO / Senior NCO / Commissioned Officer /
General officer cote US, Anwarter / Mannschaft / Unteroffizier ohne Portepee /
Unteroffizier mit Portepee / Offizier / General cote allemand).

Ce fichier listait encore les ANCIENS TEAM_* (TEAM_US3, TEAM_ALL9, TEAM_MP07...).
Une variable globale inexistante vaut nil : `DarkRP.createEntityGroup` recevait
donc des trous, et `table.HasValue` ne pouvait plus reconnaitre que les rares
grades survivants. Concretement, une porte marquee « 37. Panzergrenadier-Regiment »
n'etait ouvrable que par les deux ou trois grades encore listes, et le groupe
« 8. Fallschirmjager Regiment » etait entierement vide (regiment supprime) : ses
portes n'appartenaient plus a personne.

Deux regiments crees depuis (USAAF et Luftwaffe) n'avaient au contraire AUCUN
groupe : impossible de leur reserver une porte.

⚠️ LES NOMS DE GROUPE NE DOIVENT PAS CHANGER. Une porte sauvegardee retient le
NOM de son groupe (`DarkRPDoorGroup`, sv_data.lua) ; renommer un groupe orpheline
toutes les portes deja posees sur la carte. Les deux groupes des regiments
supprimes sont donc CONSERVES comme alias, avec le contenu de leur successeur,
le temps que les portes concernees soient re-marquees en jeu.
---------------------------------------------------------------------------]]

-- =========================================================================
-- ALLEMANDS
-- =========================================================================

-- 37. PANZERGRENADIER-REGIMENT — grades + specialites + service de sante.
DarkRP.createEntityGroup("37. Panzergrenadier-Regiment",
    TEAM_ALL1, TEAM_ALL2, TEAM_ALL5, TEAM_ALL7, TEAM_ALL10, TEAM_ALL15,

    TEAM_GER_SPECIALITE_MG, TEAM_GER_SPECIALITE_FUNKER,
    TEAM_GER_SPECIALITE_STURMTRUPP, TEAM_GER_SPECIALITE_STURMTRUPPE,

    TEAM_LBDH_ALL_PANZERJAGER_0,
    TEAM_LBDH_ALL_PIONNIER_0, TEAM_LBDH_ALL_PIONNIER_15,
    TEAM_LBDH_ALL_PIONNIER_45, TEAM_LBDH_ALL_PIONNIER_75,
    TEAM_LBDH_ALL_BEOBACHTER, TEAM_LBDH_ALL_SCHARFSCHUTZE,
    TEAM_LBDH_ALL_ARTILLERIE_0, TEAM_LBDH_ALL_ARTILLERIE_15,
    TEAM_LBDH_ALL_ARTILLERIE_45, TEAM_LBDH_ALL_ARTILLERIE_75,
    TEAM_LBDH_ALL_FLAMMENWERFER, TEAM_LBDH_ALL_FORMATEUR,

    TEAM_KRKNT, TEAM_KRKNS, TEAM_DKT
)

-- 17. PANZER-ABTEILUNG
DarkRP.createEntityGroup("17. Panzer-Abteilung",
    TEAM_ALL20, TEAM_ALL24, TEAM_ALL26, TEAM_ALL29, TEAM_ALL34
)

-- FELDGENDARMERIE-KOMPANIE 17 (nom de groupe historique : « Feldgendarmerie »).
DarkRP.createEntityGroup("Feldgendarmerie",
    TEAM_FELD01, TEAM_FELD05, TEAM_FELD07, TEAM_FELD10, TEAM_FELD15
)

-- LUFTWAFFE – LUFTFLOTTE 3 (regiment ajoute apres la refonte : aucun groupe
-- n'existait, ses portes ne pouvaient pas etre reservees).
DarkRP.createEntityGroup("Luftwaffe – Luftflotte 3",
    TEAM_LW_MANN, TEAM_LW_UFFZ, TEAM_LW_UFFZP, TEAM_LW_OFFZ, TEAM_LW_GEN,
    TEAM_LBDH_ALL_FLAKARTILLERIST
)

-- 8. FALLSCHIRMJÄGER — REGIMENT SUPPRIME. Groupe conserve pour ne pas orpheliner
-- les portes deja marquees ; il pointe sur le 37. Panzergrenadier, seul regiment
-- de ligne allemand restant. A retirer une fois les portes re-marquees en jeu.
DarkRP.createEntityGroup("8. Fallschirmjäger Regiment",
    TEAM_ALL1, TEAM_ALL2, TEAM_ALL5, TEAM_ALL7, TEAM_ALL10, TEAM_ALL15
)

-- =========================================================================
-- AMERICAINS
-- =========================================================================

-- 41ST ARMORED INFANTRY REGIMENT — grades + specialites + service de sante.
DarkRP.createEntityGroup("41st Armored Infantry Regiment",
    TEAM_US1, TEAM_US2, TEAM_US4, TEAM_US6, TEAM_US10, TEAM_US110,

    TEAM_US_SPECIALITE_MG, TEAM_US_SPECIALITE_RADIOMAN,
    TEAM_US_SPECIALITE_ASSAULT, TEAM_US_SPECIALITE_GRENADIER,

    TEAM_LBDH_US_ANTITANK_0,
    TEAM_LBDH_US_ENGINEER_0, TEAM_LBDH_US_ENGINEER_15,
    TEAM_LBDH_US_ENGINEER_45, TEAM_LBDH_US_ENGINEER_75,
    TEAM_LBDH_US_OBSERVER, TEAM_LBDH_US_MARKSMAN,
    TEAM_LBDH_US_ARTILLERY_0, TEAM_LBDH_US_ARTILLERY_15,
    TEAM_LBDH_US_ARTILLERY_45, TEAM_LBDH_US_ARTILLERY_75,
    TEAM_LBDH_US_FLAMETHROWER, TEAM_LBDH_US_FORMATEUR,

    TEAM_BRA, TEAM_INF, TEAM_DOC
)

-- 67TH ARMORED REGIMENT
DarkRP.createEntityGroup("67th Armored Regiment",
    TEAM_US20, TEAM_US23, TEAM_US25, TEAM_U28, TEAM_US29
)

-- 2ND MILITARY POLICE PLATOON (nom de groupe historique : « Military Police »).
DarkRP.createEntityGroup("Military Police",
    TEAM_MP01, TEAM_MP04, TEAM_MP06, TEAM_MP09, TEAM_MP14
)

-- USAAF – IX TACTICAL AIR COMMAND (regiment ajoute apres la refonte : aucun
-- groupe n'existait, ses portes ne pouvaient pas etre reservees).
DarkRP.createEntityGroup("USAAF – IX Tactical Air Command",
    TEAM_USAAF_EN, TEAM_USAAF_JNCO, TEAM_USAAF_SNCO, TEAM_USAAF_CO, TEAM_USAAF_GO,
    TEAM_LBDH_US_ANTIAIR
)

-- 506TH — REGIMENT SUPPRIME. Meme raison que le 8. Fallschirmjager : le groupe
-- reste pour les portes deja marquees, avec les grades du 41st (c'est deja ce
-- qu'il contenait avant la refonte). A retirer apres re-marquage.
DarkRP.createEntityGroup("506th Airborne",
    TEAM_US1, TEAM_US2, TEAM_US4, TEAM_US6, TEAM_US10, TEAM_US110
)

-- =========================================================================
-- GROUPES TRANSVERSES — specialites des deux camps
-- =========================================================================

-- Les paliers 15/45/75 n'existent QUE pour Engineer/Pionnier et Artillery/
-- Artillerie. Anti-Tank et Panzerjager n'ont plus qu'un seul job (palier 0) :
-- les listes precedentes reclamaient _15/_45/_75 pour eux, qui valaient nil.
DarkRP.createEntityGroup("Spéc ALL",
    TEAM_GER_SPECIALITE_MG, TEAM_GER_SPECIALITE_FUNKER,
    TEAM_GER_SPECIALITE_STURMTRUPP, TEAM_GER_SPECIALITE_STURMTRUPPE,

    TEAM_LBDH_ALL_PANZERJAGER_0,

    TEAM_LBDH_ALL_PIONNIER_0, TEAM_LBDH_ALL_PIONNIER_15,
    TEAM_LBDH_ALL_PIONNIER_45, TEAM_LBDH_ALL_PIONNIER_75,

    TEAM_LBDH_ALL_BEOBACHTER, TEAM_LBDH_ALL_SCHARFSCHUTZE,

    TEAM_LBDH_ALL_ARTILLERIE_0, TEAM_LBDH_ALL_ARTILLERIE_15,
    TEAM_LBDH_ALL_ARTILLERIE_45, TEAM_LBDH_ALL_ARTILLERIE_75,

    TEAM_LBDH_ALL_FLAMMENWERFER
)

DarkRP.createEntityGroup("Spéc US",
    TEAM_US_SPECIALITE_MG, TEAM_US_SPECIALITE_RADIOMAN,
    TEAM_US_SPECIALITE_ASSAULT, TEAM_US_SPECIALITE_GRENADIER,

    TEAM_LBDH_US_ANTITANK_0,

    TEAM_LBDH_US_ENGINEER_0, TEAM_LBDH_US_ENGINEER_15,
    TEAM_LBDH_US_ENGINEER_45, TEAM_LBDH_US_ENGINEER_75,

    TEAM_LBDH_US_OBSERVER, TEAM_LBDH_US_MARKSMAN,

    TEAM_LBDH_US_ARTILLERY_0, TEAM_LBDH_US_ARTILLERY_15,
    TEAM_LBDH_US_ARTILLERY_45, TEAM_LBDH_US_ARTILLERY_75,

    TEAM_LBDH_US_FLAMETHROWER
)

