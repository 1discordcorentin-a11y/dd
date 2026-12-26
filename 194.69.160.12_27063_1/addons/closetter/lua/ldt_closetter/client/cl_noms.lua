-- oink.industries
-- lua source: addons/closetter/lua/ldt_closetter/client/cl_noms.lua
--[[----------------------------------------------------------------------------
    LBDH : noms français des bodygroups et de leurs pièces, et type d'affichage.

    Les modèles du serveur nomment leurs pièces en anglais technique
    (« m37tanker_s1_01_us_garrisoncap_1.smd »). On nettoie le nom (préfixes de
    modèle, numéros, extension), puis on cherche des mots-clés connus ; à défaut,
    on affiche le nom nettoyé avec une majuscule.
------------------------------------------------------------------------------]]

-- Nom de pièce nettoyé : « garrisoncap », « m42 helmet strapdown », « close combat clasps »…
local function Nettoyer(piece)
    local p = string.lower(tostring(piece or ""))
    p = string.gsub(p, "\\", "/")
    p = string.match(p, "([^/]*)$") or p
    p = string.gsub(p, "%.smd$", "")
    p = string.gsub(p, "%.dmx$", "")
    -- préfixe technique des pièces maison (« lbdh_calot_kaki » → « calot kaki »)
    p = string.gsub(p, "^lbdh[_%-]", "")
    return p
end

local function Mots(p)
    return " " .. string.gsub(string.gsub(p, "[_%-]", " "), "%s+", " ") .. " "
end

-- Pièces vues dans l'audit des 225 tenues des postes (30/10) : cherchées avant PIECES, le premier qui correspond gagne.
local PRIORITE = {
    -- insignes et décorations dont un mot (« assault », « officer ») partait dans l'équipement
    { "panzer assault badge", "Insigne d'assaut des blindés" }, { "tank assault badge", "Insigne d'assaut des blindés" },
    { "officer stripe", "Bande d'officier" }, { "nco stripe", "Bande de sous-officier" },
    { "anti partisan badge in bronze", "Insigne anti-partisans (bronze)" }, { "anti partisan badge in silver", "Insigne anti-partisans (argent)" },
    { "war merit first class", "Croix du mérite de guerre de 1re classe" }, { "war merit second class", "Croix du mérite de guerre de 2e classe" },
    { "knights cross of the iron cross with o 2", "Croix de chevalier, feuilles de chêne et glaives" },
    { "knights cross of the iron cross with o", "Croix de chevalier avec feuilles de chêne" },
    { "knights cross of the iron cross with s", "Croix de chevalier avec glaives" },
    { "knights cross of the iron cross with g", "Croix de chevalier avec feuilles de chêne en or" },
    { "knights cross of the iron cross", "Croix de chevalier" },
    { "germancross silver", "Croix allemande en argent" }, { "germancross gold", "Croix allemande en or" },
    { "nsdap goldmembership", "Insigne du parti en or" }, { "nsdap", "Insigne du parti" },
    { "fallschirmjager badge", "Insigne de parachutiste" }, { "pilots observers badge brilliant", "Insigne de pilote-observateur avec brillants" },
    { "pilots observers badge", "Insigne de pilote-observateur" }, { "pilots badge", "Insigne de pilote" },
    { "medal of honor", "Medal of Honor" }, { "distinguished service cross", "Distinguished Service Cross" },
    { "distinguished service medal", "Distinguished Service Medal" }, { "silver star", "Silver Star" }, { "bronze star", "Bronze Star" },
    { "purple heart", "Purple Heart" }, { "soldiers medal", "Soldier's Medal" }, { "commendation medal", "Army Commendation Medal" },
    { "good conduct medal", "Good Conduct Medal" }, { "american campaign", "American Campaign Medal" }, { "air medal", "Air Medal" },
    { "meritorious unit commendation", "Meritorious Unit Commendation" }, { "presidential unit citation", "Presidential Unit Citation" },
    { "combat infantry badge", "Combat Infantry Badge" }, { "combat medical badge", "Combat Medical Badge" },
    { "parachutist badge", "Parachutist Badge" },
    { "2nd armored division", "Écusson 2nd Armored" },
    -- 03/12 : manteaux allemands (models/lbdh/manteau_all/), pièces nommées en français ; depuis le 05/12 un modèle
    -- par tête (troupe_01, troupe_04…) : la coiffe et les lunettes n'ont plus le numéro de la tête (« coiffe_m42 »)
    { "^ coiffe m42 $", "Casque M42" }, { "^ coiffe m43 feldgrau $", "Casquette M43 feldgrau" },
    { "^ coiffe calot feldgrau $", "Calot M40 feldgrau" }, { "^ coiffe m43 noir ecouteurs $", "Casquette M43 noire et écouteurs" },
    { "^ coiffe m43 noir $", "Casquette M43 noire" }, { "^ coiffe calot noir $", "Calot M40 noir" },
    { "^ coiffe casquette $", "Casquette d'officier" }, { "^ coiffe m43 $", "Casquette M43" },
    -- 06/12 (v8) : M43 noire d'officier du PM Panzer, écouteurs au cou
    { "^ coiffe m43 noir ecouteurs cou $", "Casquette M43 noire, écouteurs au cou" },
    { "^ lunettes $", "Lunettes" },
    { "^ hausse col feld $", "Hausse-col de la Feldgendarmerie" }, { "^ laryngophone $", "Laryngophone" },
    { "^ manche aigle ss $", "Aigle de manche" }, { "^ manche ecusson feld $", "Écusson de la Feldgendarmerie" },
    { "^ pantalon feldgrau $", "Pantalon feldgrau" }, { "^ pantalon noir panzer $", "Pantalon noir de tankiste" },
    { "^ culotte $", "Culotte de cheval" }, { "^ pantalon droit $", "Pantalon droit" },
    { "^ mains nues $", "Mains nues" }, { "^ gants laine $", "Gants de laine" }, { "^ mitaines $", "Mitaines" },
    { "^ gants cuir $", "Gants de cuir" }, { "^ gants noirs $", "Gants noirs" }, { "^ gants blancs $", "Gants blancs" },
    { "^ brelage gourde $", "Brêlage et gourde" }, { "^ brelage $", "Brêlage" }, { "^ pain gourde $", "Musette à pain et gourde" },
    { "^ masque a gaz $", "Boîte du masque à gaz" }, { "^ pelle $", "Pelle" }, { "^ pelle sans baionnette $", "Pelle sans baïonnette" },
    { "^ pelle baionnette $", "Pelle et baïonnette" }, { "^ cartouchieres k98 $", "Cartouchières K98" },
    { "^ cartouchieres mp44 $", "Cartouchières StG 44" }, { "^ baudrier $", "Baudrier" }, { "^ etui ppk $", "Étui de PPK" },
    { "^ porte carte $", "Porte-cartes" },
    { "^ grade blanc (%d) $", "Grade, liseré blanc" }, { "^ grade rose (%d) $", "Grade, liseré rose" },
    { "^ grade orange (%d) $", "Grade, liseré orange" },
    -- 05/12 v6 : grades de sous-officier (PM nco), kits et décorations des PM d'origine posés sur les manteaux
    { "^ grade sof blanc 1 $", "Unterscharführer, liseré blanc" }, { "^ grade sof blanc 2 $", "Scharführer, liseré blanc" },
    { "^ grade sof blanc 3 $", "Oberscharführer, liseré blanc" }, { "^ grade sof blanc 4 $", "Hauptscharführer, liseré blanc" },
    { "^ grade sof blanc 5 $", "Sturmscharführer, liseré blanc" },
    { "^ grade sof rose 1 $", "Unterscharführer, liseré rose" }, { "^ grade sof rose 2 $", "Scharführer, liseré rose" },
    { "^ grade sof rose 3 $", "Oberscharführer, liseré rose" }, { "^ grade sof rose 4 $", "Hauptscharführer, liseré rose" },
    { "^ grade sof rose 5 $", "Sturmscharführer, liseré rose" },
    { "^ grade sof orange 1 $", "Unterscharführer, liseré orange" }, { "^ grade sof orange 2 $", "Scharführer, liseré orange" },
    { "^ grade sof orange 3 $", "Oberscharführer, liseré orange" }, { "^ grade sof orange 4 $", "Hauptscharführer, liseré orange" },
    { "^ grade sof orange 5 $", "Sturmscharführer, liseré orange" },
    { "^ kit k98 $", "Cartouchières K98" }, { "^ kit mp40 $", "Porte-chargeurs MP40" },
    { "^ kit mp44 $", "Porte-chargeurs StG 44" }, { "^ kit g43 $", "Porte-chargeurs G43" },
    { "^ kit mg $", "Équipement de mitrailleur" }, { "^ kit porte carte etui $", "Porte-cartes et étui de pistolet" },
    { "^ kit etui panzer $", "Étui de pistolet (tankiste)" }, { "^ kit etui officier $", "Étui de pistolet d'officier" },
    { "^ kit officier panzer $", "Équipement d'officier (tankiste)" }, { "^ paquetage $", "Paquetage d'assaut" },
    { "^ deco croix de fer 1 $", "Croix de fer de 1re classe" },
    { "^ ruban croix de fer agrafe honneur $", "Ruban de la croix de fer et agrafe d'honneur" },
    { "^ ruban croix de fer merite $", "Rubans de la croix de fer et du mérite de guerre" },
    { "^ ruban croix de fer $", "Ruban de la croix de fer" }, { "^ ruban merite $", "Ruban de la croix du mérite de guerre" },
    { "^ deco merite glaives $", "Croix du mérite de guerre avec glaives" }, { "^ deco merite $", "Croix du mérite de guerre" },
    { "^ deco blessure (%d) $", "Insigne des blessés" }, { "^ deco agrafe (%d) $", "Agrafe de combat rapproché" },
    { "^ deco assaut general $", "Insigne d'assaut général" }, { "^ deco assaut infanterie (%d) $", "Insigne d'assaut d'infanterie" },
    { "^ deco assaut panzer (%d) $", "Insigne d'assaut des blindés" },
    { "^ deco anti partisans (%d) $", "Insigne de lutte anti-partisans" },
    { "^ deco croix chevalier chene glaives $", "Croix de chevalier, feuilles de chêne et glaives" },
    { "^ deco croix chevalier chene $", "Croix de chevalier avec feuilles de chêne" },
    { "^ deco croix chevalier merite glaives $", "Croix de chevalier du mérite de guerre avec glaives" },
    { "^ deco croix chevalier merite $", "Croix de chevalier du mérite de guerre" },
    { "^ deco croix chevalier $", "Croix de chevalier de la croix de fer" },
    { "^ deco croix allemande argent $", "Croix allemande en argent" }, { "^ deco croix allemande or $", "Croix allemande en or" },
    { "^ deco service (%d) $", "Rubans d'ancienneté" },
    -- manteau US (lbdh_m_*)
    { "branche infantry", "Infanterie" }, { "branche armored", "Blindés" }, { "branche artillery", "Artillerie" },
    { "branche mp", "Police militaire" }, { "branche medical", "Service de santé" }, { "branche aircorps", "Air Corps" },
    { "branche cac", "Artillerie côtière (DCA)" },
    { "manteau 01", "Manteau, col rabattu" }, { "manteau 02", "Manteau, col relevé" },
    { "chemise officier beige", "Chemise beige et cravate" }, { "chemise officier", "Chemise olive et cravate" },
    { "undershirt", "Maillot de corps" }, { "echarpe", "Écharpe" },
    { "pantalon m43", "Pantalon M43" }, { "pantalon olive", "Pantalon de sortie olive" }, { "pantalon fonce", "Pantalon de sortie foncé" },
    { "gants laine", "Gants de laine" }, { "gants brown", "Gants de cuir marron" }, { "gants black", "Gants de cuir noirs" },
    { "gants white", "Gants blancs" }, { "calot beige", "Calot beige" }, { "casquette hdr", "Casquette de sortie" },
    { "casquette officier", "Casquette d'officier" }, { "ceinturon pistolet", "Ceinturon et étui de pistolet" }, { "ceinture cuir", "Ceinture de cuir" },
    { "trousse officier", "Trousse d'officier" }, { "jumelles", "Jumelles" }, { "baudrier", "Étui d'épaule" },
    -- 08/11 : casques, brassards, écusson du manteau (les noms longs avant les courts : « casque medic filet » avant « casque medic »)
    { "casque medic filet", "Casque de médecin avec filet" }, { "casque medic", "Casque de médecin" },
    { "casque mp2", "Casque MP 2nd Armored" }, { "casque mp", "Casque MP" },
    { "brassard medic", "Brassard de médecin" }, { "brassard mp", "Brassard MP" }, { "ecusson 2nd armored", "Écusson 2nd Armored" },
    -- coiffures
    { "m42cap", "Casquette M42" }, { "m43cap", "Casquette M43" }, { "m43panzer cod", "Casquette M43 de tankiste" },
    { "us crusher", "Casquette « crusher »" }, { "afrika pitch se3 6 green", "Casque colonial vert" },
    { "afrika pitch se3 6 tan", "Casque colonial beige" }, { "hat goggles", "Lunettes sur la casquette" },
    { "panzer headphones 01 off", "Écouteurs autour du cou" }, { "panzer headphones", "Écouteurs" },
    { "fedora", "Feutre" }, { "civ hat", "Chapeau" }, { " hat ", "Chapeau" }, { "nurse", "Coiffe d'infirmière" },
    -- mains
    { "wintergloves", "Gants d'hiver" }, { "ssgloves black", "Gants noirs" }, { "ssgloves white", "Gants blancs" },
    -- tenue
    { "uniform m37", "Vareuse M37" }, { "uniform m40 shorts", "Short" }, { "heer v2 gd", "Vareuse M40 (Großdeutschland)" },
    { "wss v2 spiess", "Vareuse M40 de Spieß" }, { "s1 wss medic", "Vareuse M40 d'infirmier" }, { "s2 wss medic", "Vareuse M40 d'infirmier, modèle 2" },
    { "uniform m40 s1", "Vareuse M40" }, { "uniform m40 s2", "Vareuse M40, modèle 2" },
    { "fullbody us pilot", "Combinaison de pilote" }, { "tenue jacket 01 chemise", "Blouson de pilote et chemise" },
    { "tenue jacket 01 echarpe", "Blouson de pilote et écharpe" }, { "tenue jacket 01", "Blouson de pilote" },
    { "tenue jacket 02", "Blouson de pilote, modèle 2" }, { "uniform scarf", "Écharpe" },
    { "civ casuallower", "Pantalon de ville" }, { "civ suitlower", "Pantalon de costume" }, { "civ openvest", "Gilet ouvert" },
    { "suit top open tie", "Veste de costume et cravate" }, { "suit top open", "Veste de costume" },
    { "sweatervest", "Pull sans manches" }, { "civ sweater", "Pull" }, { "^ coat $", "Manteau" },
    -- équipement
    { "hll rifleman full kit", "Équipement complet de fusilier" }, { "rifleman", "Équipement de fusilier" },
    { "medic 01 kit", "Équipement d'infirmier" }, { "medic kit", "Équipement d'infirmier" }, { "pioneer kit", "Équipement de pionnier" },
    { "mp kit", "Équipement de police militaire" }, { "gear pack medic", "Paquetage d'infirmier" }, { "gear pack", "Paquetage" },
    { "kar98 pouch", "Cartouchières K98" }, { "mg42mag", "Bandes de MG42" }, { "grenadebags", "Sacs à grenades" },
    { "messkit", "Gamelle" }, { "zelt", "Toile de tente" }, { "aframe", "Brêlage d'assaut" }, { "binoculars", "Jumelles" },
    { "sssword", "Sabre" }, { "dague", "Dague" }, { "gorget", "Hausse-col de la Feldgendarmerie" },
    { "medkit", "Trousse d'infirmier" }, { "mask gray", "Masque" }, { "lifevest", "Gilet de sauvetage" },
    { "parachute", "Parachute" }, { "throatmic", "Laryngophone" }, { "^ strap $", "Sangle" }, { "sidestrap", "Sangle de ceinturon" },
    -- insignes de fonction
    { "nco aspirant", "Galon d'aspirant sous-officier" }, { "spiess", "Galons de Spieß" },
    { "a501 hands", "Mains nues" }, { "honou?r chevron", "Chevron d'honneur" }, { "head bfv custom", "Casque (variante)" }, { "player american 01 body1", "Sac à dos" },
    -- visage
    { "reznov", "Barbe" }, { "barbe", "Barbe" }, { "eye 0", "Yeux" },
}

-- Pièces : { motif (sur le nom nettoyé, espaces autour), libellé }. Le premier qui correspond gagne.
local PIECES = {
    -- vide
    { "^ empty $", "Aucun" }, { "^ none $", "Aucun" }, { "^  $", "Aucun" },
    -- coiffures
    { "tankerhelmet", "Casque de tankiste" },
    { "mp helmet", "Casque MP" },
    { "stahlhelm camocover", "Couvre-casque camouflé" },
    { "stahlhelm wiremesh", "Grillage de camouflage" },
    { "stahlhelm goggles", "Lunettes sur le casque" },
    { "stahlhelm strap", "Jugulaire" },
    { "camoshell white", "Peinture blanche d'hiver" },
    { "camoshell", "Peinture camouflée" },
    { "decals pre1940", "Insignes d'avant 1940" },
    { "decals post1940", "Insignes d'après 1940" },
    { "helmet m38 gogglestop", "Lunettes M38 sur le casque" },
    { "cover%d?", "Couvre-casque" },
    { "headphones on", "Calot, écouteurs sur les oreilles" },
    { "headphones off", "Calot, écouteurs autour du cou" },
    { "signal headphones", "Écouteurs de transmission" },
    { "knautschmutze", "Casquette souple" },
    { "schirmmutze", "Casquette à visière" },
    { "visorcap", "Casquette à visière" },
    { "garrisoncap", "Calot" },
    { "sidecap", "Calot (Feldmütze)" },
    { "feldmutze", "Calot (Feldmütze)" },
    { "m43 ?cod", "Casquette M43" },
    { "m42 cod", "Casquette M42" },
    { "m34 cod", "Casquette M34" },
    { "jeepcap", "Bonnet de laine" },
    { "beanie", "Bonnet tricoté" },
    { "strap ?on", "Jugulaire attachée" },
    { "strap ?down", "Jugulaire au menton" },
    { "strap ?up", "Jugulaire relevée" },
    { "strap ?off", "Jugulaire détachée" },
    { "stahlhelm", "Casque" }, { "helmet", "Casque" },
    -- visage
    { "gasmask", "Masque à gaz" },
    { "faceveil", "Voile de camouflage" },
    { "goog?gles on reflective", "Lunettes, verres réfléchissants" },
    { "goog?gles on green", "Lunettes, verres verts" },
    { "goog?gles", "Lunettes de protection" },
    { "glasses", "Lunettes" },
    { " beast ", "Barbe fournie" }, { " chopper ", "Moustache tombante" }, { " toothbrush ", "Moustache en brosse" },
    { " hollywood ", "Bouc" }, { " thin ", "Moustache fine" }, { " large ", "Grosse moustache" },
    { " med ", "Moustache" }, { " mauser ", "Moustache épaisse" }, { " handlebar ", "Moustache en guidon" },
    { " stubble ", "Barbe de trois jours" },
    -- mains
    { "nogloves", "Mains nues" }, { "fingerless", "Mitaines" }, { "tankergloves", "Gants de tankiste" },
    { "leathergloves", "Gants de cuir" }, { "woolgloves", "Gants de laine" },
    { "watch", "Montre" },
    -- tenue
    { "hbtshirt", "Chemise HBT" }, { "hbt pants", "Pantalon HBT" },
    { "wool pants", "Pantalon de laine" }, { "cotton pants", "Pantalon de coton" }, { "formal pants", "Pantalon de sortie" },
    { "slacks", "Pantalon de sortie" }, { "pants", "Pantalon" }, { " legs ", "Pantalon" },

    { "tankerjacket", "Blouson de tankiste" }, { "m41jacket", "Veste M41" }, { "leathercoat", "Manteau de cuir" },
    { "greatcoat", "Capote" }, { "smock", "Blouse camouflée" }, { "tunic", "Vareuse" }, { "shirt", "Chemise" },
    { "panzerwrap", "Vareuse de tankiste" },
    -- équipement
    { "canteenpack", "Bretelles en Y et gourde" }, { "canteen", "Gourde" }, { "firstaid", "Trousse de secours" },
    { "entrench bayonet", "Pelle et baïonnette" }, { "entrench nobayonet", "Pelle sans baïonnette" }, { "entrench", "Pelle" },
    { "etool", "Pelle" }, { "bayonet", "Baïonnette" }, { "breadbag", "Musette à pain" }, { "haversack", "Musette et pelle" },
    { "gpbag", "Musette" }, { "pioneerpack", "Bretelles en Y, paquetage de pionnier" }, { "ystraps", "Bretelles en Y" },
    { "gascan", "Boîte du masque à gaz" }, { "mapcase", "Porte-cartes" }, { "chestholster 1911", "Étui de poitrine, Colt" },
    { "chestholster", "Étui de poitrine" }, { "holster", "Étui de pistolet" }, { "flashlight", "Lampe torche" },
    { "t30 mic", "Laryngophone" }, { "backpack radio", "Poste radio dorsal" }, { "m1 bag", "Sacoche de tankiste" },
    { "backpack", "Sac à dos" }, { "beltstraps", "Bretelles de suspension" }, { "bandolier", "Cartouchière" },
    { "m23belt", "Ceinturon M1923" }, { "barbelt", "Ceinturon BAR" }, { "belt", "Ceinturon" },
    { "k98", "Cartouchières K98" }, { "g43", "Cartouchières G43" }, { "mp40", "Porte-chargeurs MP40" },
    { "mp44", "Porte-chargeurs StG 44" }, { "stg44", "Porte-chargeurs StG 44" }, { "mg ?kit", "Trousse de mitrailleur" },
    { "mggear", "Trousse de mitrailleur" }, { "officer", "Équipement d'officier" },
    -- insignes d'assaut AVANT « assault » (équipement)
    { "infantry assault badge", "Insigne d'assaut d'infanterie" }, { "general assault badge", "Insigne d'assaut général" },
    { "assault", "Équipement d'assaut" },
    -- décorations
    { "close combat clasp", "Agrafe de combat rapproché" }, { "wounded badge", "Insigne des blessés" },
    { "infantry assault badge", "Insigne d'assaut d'infanterie" }, { "general assault badge", "Insigne d'assaut général" },
    { "kn iron cross", "Croix de chevalier" }, { "knightscross", "Croix de chevalier" }, { "kn war merit", "Croix de chevalier du mérite de guerre" },
    { "iron ?cross ?1st ?class", "Croix de fer de 1re classe" }, { "iron cross first class", "Croix de fer de 1re classe" },
    { "iron ?cross ?2nd ?class", "Croix de fer de 2e classe" }, { "iron cross second class", "Croix de fer de 2e classe" },
    { "ironcross", "Croix de fer" }, { "war merit cross swords", "Croix du mérite de guerre avec glaives" },
    { "war merit cross", "Croix du mérite de guerre" }, { "germancross in gold", "Croix allemande en or" },
    { "german cross in gold", "Croix allemande en or" }, { "germancross in silver", "Croix allemande en argent" },
    { "german cross in silver", "Croix allemande en argent" }, { "tank destruction badge or", "Insigne de destruction de char en or" },
    { "tank destruction badge argent", "Insigne de destruction de char en argent" }, { "honor clasp", "Agrafe d'honneur" },
    { "anti partisan", "Insigne de lutte anti-partisans" }, { "long service medal", "Médaille d'ancienneté" },
    { "legion of merit officer", "Legion of Merit (officier)" }, { "legion of merit", "Legion of Merit" },
    { "adjutant aiguillette", "Aiguillette d'aide de camp" }, { "aiguillette", "Aiguillette" },
    { "honorchevron", "Chevron d'honneur" }, { "cuff title afrika", "Bande de bras « Afrika »" },
    { "waffenfarbe", "Liseré d'arme" }, { "sleeve ss eagle", "Aigle de manche" }, { "insignia", "Insigne de manche" },
    { "hell on wheels", "Écusson 2nd Armored « Hell on Wheels »" }, { "101st", "Écusson 101st Airborne" },
    { "2ndtank", "Écusson 2nd Armored" }, { "mp arms", "Brassard MP" }, { "ribbon", "Barrette de rubans" },
    -- veste selon le rang (groupes « rank » des tenues US)
    { " nco ", "Sous-officier" }, { " co ", "Officier" }, { " en ", "Homme du rang" }, { "decal co", "Officier" },
}

-- Grades : cherchés AVANT les pièces (« m41jacket_nco_4 » est un galon, pas une veste ; « insignia_captain » un grade)
local GRADES = {
    -- généraux US (us_general_0X_rank_N : une étoile de plus à chaque rang)
    { "general %d+ rank 1 $", "Général de brigade (1 étoile)" }, { "general %d+ rank 2 $", "Général de division (2 étoiles)" },
    { "general %d+ rank 3 $", "Général de corps d'armée (3 étoiles)" }, { "general %d+ rank 4 $", "Général d'armée (4 étoiles)" },
    { "general %d+ rank 5 $", "Général de l'armée (5 étoiles)" },
    { "volksmarshal", "Maréchal" }, { "schutze", "Schütze" },
    -- galons des vestes US (m41jacket / tankerjacket _en_n / _nco_n), identifiés sur les icônes rendues
    { "jacket en 1 $", "Soldat de 1re classe (PFC)" }, { "jacket en 2 $", "Technicien T/5" }, { "jacket en 3 $", "Caporal" },
    { "jacket nco 1 $", "Technicien T/4" }, { "jacket nco 2 $", "Sergent" }, { "jacket nco 3 $", "Technicien T/3" },
    { "jacket nco 4 $", "Sergent-chef (Staff Sergeant)" },
    { "jacket nco 5 $", "Sergent technique (Tech. Sgt.)" }, { "jacket nco 6 $", "Premier sergent (First Sergeant)" },
    { "jacket nco 7 $", "Sergent-major (Master Sergeant)" },
    -- grades US (insignes)
    { "lieutenant 2nd", "Sous-lieutenant" }, { "lieutenant 1st", "Lieutenant" }, { "lt ?colonel", "Lieutenant-colonel" },
    { "private first class", "Soldat de 1re classe (PFC)" }, { "technician fifth grade", "Technicien T/5" },
    { "technician fourth grade", "Technicien T/4" }, { "technician third grade", "Technicien T/3" },
    { "staff sergeant", "Sergent-chef (Staff Sergeant)" }, { "technical sergeant", "Sergent technique (Tech. Sgt.)" },
    { "first sergeant", "Premier sergent (First Sergeant)" }, { "master sergeant", "Sergent-major (Master Sergeant)" },
    { "corporal", "Caporal" }, { "sergeant", "Sergent" },
    { "second lieutenant", "Sous-lieutenant" }, { "first lieutenant", "Lieutenant" }, { "lieutenant colonel", "Lieutenant-colonel" },
    { "captain", "Capitaine" }, { "colonel", "Colonel" }, { "major ?gen", "Général de division" }, { "ltgen", "Général de corps d'armée" },
    { "brig", "Général de brigade" }, { " gen ", "Général" }, { " major ", "Commandant (Major)" },
    -- grades allemands (SS d'abord : « oberst » est contenu dans obersturmführer et oberstgruppenführer)
    { "oberstgruppenfuhrer", "Général d'armée (Oberstgruppenführer)" }, { "obergruppenfuhrer", "Général de corps d'armée (Obergruppenführer)" },
    { "gruppenfuhrer", "Général de division (Gruppenführer)" }, { "brigadefuhrer", "Général de brigade (Brigadeführer)" },
    { "oberfuhrer", "Oberführer" }, { "standartenfuhrer", "Colonel (Standartenführer)" },
    { "obersturmbannfuhrer", "Lieutenant-colonel (Obersturmbannführer)" }, { "sturmbannfuhrer", "Commandant (Sturmbannführer)" },
    { "hauptsturmfuhrer", "Capitaine (Hauptsturmführer)" }, { "obersturmfuhrer", "Lieutenant (Obersturmführer)" },
    { "untersturmfuhrer", "Sous-lieutenant (Untersturmführer)" }, { "sturmscharfuhrer", "Sturmscharführer" },
    { "hauptscharfuhrer", "Hauptscharführer" }, { "oberscharfuhrer", "Oberscharführer" }, { "unterscharfuhrer", "Unterscharführer" },
    { "scharfuhrer", "Scharführer" }, { "rottenfuhrer", "Rottenführer" }, { "sturmmann", "Sturmmann" },
    { "generaloberst", "Général d'armée (Generaloberst)" }, { "generalleutnant", "Général de division (Generalleutnant)" },
    { "generalmajor", "Général de brigade (Generalmajor)" },
    { "oberstleutnant", "Lieutenant-colonel (Oberstleutnant)" }, { "oberleutnant", "Lieutenant (Oberleutnant)" },
    { "leutnant", "Sous-lieutenant (Leutnant)" }, { "hauptmann", "Capitaine (Hauptmann)" }, { "oberst", "Colonel (Oberst)" },
    { "stabsfeldwebel", "Stabsfeldwebel" }, { "oberfeldwebel", "Oberfeldwebel" }, { "unterfeldwebel", "Unterfeldwebel" },
    { "feldwebel", "Feldwebel" }, { "unteroffizier", "Unteroffizier" }, { "stabsgefreiter", "Stabsgefreiter" },
    { "obergefreiter", "Obergefreiter" }, { "gefreiter", "Gefreiter" }, { "oberschutze", "Oberschütze" },
}

-- Groupes : nom normalisé (minuscules, sans espaces ni _) → libellé, ordre, type.
-- types : "tete" (vignettes sur la tête), "buste" (vignettes sur le buste), "liste" (cases nommées)
local GROUPES = {
    headwear = { "Casque", 1, "tete" }, helmets = { "Casque", 1, "tete" }, helmet = { "Casque", 1, "tete" },
    casque = { "Coiffure", 1, "tete" }, headgear = { "Coiffure", 1, "tete" }, headwear2 = { "Coiffure", 1, "tete" },
    hats = { "Coiffure", 2, "tete" }, hat = { "Coiffure", 2, "tete" },
    helmetaccessory = { "Sur le casque", 3, "tete" }, accesoirecasque = { "Sur le casque", 3, "tete" }, accesoiredecasque = { "Sur le casque", 3, "tete" },
    headwearcamo = { "Couvre-casque", 3, "tete" }, helmetpaints = { "Peinture du casque", 3, "tete" }, helmetdecals = { "Insignes du casque", 3, "tete" },
    facewear = { "Lunettes", 4, "tete" }, lunette = { "Lunettes", 4, "tete" }, glasses = { "Lunettes", 4, "tete" },
    facialfeatures = { "Pilosité", 5, "tete" }, faceveil = { "Voile de visage", 5, "tete" },
    tunic = { "Vareuse", 10, "buste" }, upper = { "Vareuse", 10, "buste" }, coat = { "Manteau", 10, "buste" }, manches = { "Manches", 11, "buste" },
    trousers = { "Pantalon", 12, "liste" }, pantalons = { "Pantalon", 12, "liste" }, legs = { "Pantalon", 12, "liste" }, lower = { "Pantalon", 12, "liste" },
    hands = { "Mains", 13, "liste" }, gloves = { "Mains", 13, "liste" }, gants = { "Mains", 13, "liste" }, watch = { "Montre", 14, "liste" },
    rank = { "Grade", 20, "liste" }, ranks = { "Grade", 20, "liste" }, rangs = { "Grade", 20, "liste" },
    rankdecal = { "Grade sur le calot", 21, "liste" }, garrisoncaprankpins = { "Grade sur le calot", 21, "liste" },
    headwearrank = { "Grade sur le casque", 21, "liste" }, rankgarrisoncap = { "Grade sur le calot", 21, "liste" },
    kit = { "Cartouchières", 30, "liste" }, munitions = { "Cartouchières", 30, "liste" }, pouches = { "Cartouchières", 30, "liste" },
    extragear = { "Équipement en plus", 31, "liste" }, backpack = { "Sac", 32, "liste" },
    ystraps = { "Brêlage", 33, "liste" }, ystrap = { "Brêlage", 33, "liste" }, packgear = { "Brêlage", 33, "liste" },
    belt = { "Ceinturon", 34, "liste" }, m23belt = { "Ceinturon", 34, "liste" }, bandolier = { "Cartouchière", 35, "liste" },
    entrenchingtools = { "Pelle", 36, "liste" }, etool = { "Pelle", 36, "liste" }, etoolbayonet = { "Pelle et baïonnette", 36, "liste" },
    bayonet = { "Baïonnette", 37, "liste" }, canteen = { "Gourde", 38, "liste" }, firstaid = { "Trousse de secours", 39, "liste" },
    gpbag = { "Musette", 40, "liste" }, gascanister = { "Masque à gaz", 41, "liste" }, holster = { "Étui de pistolet", 42, "liste" },
    mapcase = { "Porte-cartes", 43, "liste" }, flashlight = { "Lampe torche", 44, "liste" }, throatmic = { "Laryngophone", 45, "liste" },
    patch = { "Écusson", 50, "liste" }, patchinsignia = { "Écusson", 50, "liste" }, insignia = { "Insigne de manche", 51, "liste" },
    waffenfarbe = { "Liseré d'arme", 52, "liste" }, afrika = { "Bande de bras", 53, "liste" },

    -- audit des 225 tenues des postes (30/10) : groupes qui tombaient sous « Décorations » ou restaient en anglais
    -- manteau US
    torso = { "Manteau", 10, "buste" }, undershirt = { "Chemise et écharpe", 11, "buste" }, grade = { "Grade", 20, "liste" },
    branche = { "Insigne de branche (chemise à cravate)", 22, "liste" }, branchecol = { "Insigne de branche (chemise à cravate)", 22, "liste" }, jumelles = { "Jumelles", 46, "liste" }, baudrier = { "Étui d'épaule", 42, "liste" },
    brassard = { "Brassard", 23, "liste" },   -- 08/11 : manteau (médic / MP) ; l'écusson passe par le groupe « patch »
    -- tenue, visage
    shirtstyle = { "Chemise", 11, "buste" }, scarf = { "Écharpe", 11, "buste" }, tenue = { "Tenue", 10, "buste" },
    ["barbes/beards"] = { "Pilosité", 5, "tete" }, ["chapeau/hat"] = { "Coiffure", 2, "tete" }, ["yeux/eyes"] = { "Yeux", 6, "tete" },
    goggles = { "Lunettes de protection", 4, "tete" }, mask = { "Masque", 5, "tete" }, oxygenmask = { "Masque à oxygène", 5, "tete" },
    helmetcovers = { "Couvre-casque", 3, "tete" },
    -- 03/12 : manteaux allemands, groupes nommés en français
    coiffe = { "Coiffure", 1, "tete" }, lunettes = { "Lunettes", 4, "tete" },
    manteau = { "Manteau", 10, "buste" }, haussecol = { "Hausse-col", 15, "buste" },
    pantalon = { "Pantalon", 12, "liste" }, culotte = { "Pantalon", 12, "liste" }, insignemanche = { "Insigne de manche", 51, "liste" },
    laryngophone = { "Laryngophone", 45, "liste" }, cartouchieres = { "Cartouchières", 30, "liste" }, brelage = { "Brêlage", 33, "liste" },
    ceinturon = { "Ceinturon", 34, "liste" }, pelle = { "Pelle", 36, "liste" }, paingourde = { "Musette à pain et gourde", 40, "liste" },
    masqueagaz = { "Masque à gaz", 41, "liste" }, etui = { "Étui de pistolet", 42, "liste" }, portecarte = { "Porte-cartes", 43, "liste" },
    -- 05/12 v6 (manteaux allemands)
    col = { "Hausse-col ou laryngophone", 15, "liste" }, equipement = { "Équipement", 30, "liste" },
    croixdefer = { "Croix de fer", 60, "liste" }, ruban = { "Rubans de boutonnière", 60, "liste" },
    meritedeguerre = { "Croix du mérite de guerre", 60, "liste" }, blessure = { "Insigne des blessés", 60, "liste" },
    agrafecombat = { "Agrafe de combat rapproché", 60, "liste" }, insigneassaut = { "Insigne d'assaut", 60, "liste" },
    cravate = { "Décoration de cou", 60, "liste" }, croixpoitrine = { "Croix de poitrine", 60, "liste" },
    croixallemande = { "Croix allemande", 60, "liste" }, service = { "Rubans d'ancienneté", 60, "liste" },
    -- grades et insignes de fonction
    helmetrankdecals = { "Grade sur le casque", 21, "liste" }, helmetstripes = { "Bande du casque", 21, "liste" },
    ncoaspirant = { "Galon d'aspirant", 22, "liste" }, spiess = { "Galons de Spieß", 22, "liste" },
    gorget = { "Hausse-col", 15, "buste" }, divisions = { "Écusson de division", 50, "liste" },
    -- équipement
    aframe = { "Brêlage d'assaut", 33, "liste" }, zeltbahn = { "Toile de tente", 33, "liste" }, paquetage = { "Paquetage", 32, "liste" },
    grenadebags = { "Sacs à grenades", 31, "liste" }, mg42pouches = { "Bandes de MG42", 31, "liste" }, lifevest = { "Gilet de sauvetage", 31, "liste" },
    parachute = { "Parachute", 32, "liste" }, leftpouch = { "Cartouchière gauche", 30, "liste" }, rightpouch = { "Cartouchière droite", 30, "liste" },
    sidestrap = { "Sangle de ceinturon", 34, "liste" }, beltstrap = { "Sangle de ceinturon", 34, "liste" }, strap = { "Sangle", 35, "liste" },
    messkit = { "Gamelle", 38, "liste" }, medicaluniform = { "Trousse d'infirmier", 39, "liste" }, breadbag = { "Musette à pain", 40, "liste" },
    gascan = { "Boîte du masque à gaz", 41, "liste" }, binos = { "Jumelles", 46, "liste" }, dague = { "Dague", 47, "liste" },
    -- décorations (ordre 60 : réunies sous le point « Décorations »)
    agrafedecombatrapproche = { "Agrafe de combat rapproché", 60, "liste" }, closecombatclasp = { "Agrafe de combat rapproché", 60, "liste" },
    aiguilette = { "Aiguillette", 60, "liste" }, airmedal = { "Air Medal", 60, "liste" }, americancampaign = { "American Campaign Medal", 60, "liste" },
    antitankawardgold = { "Insigne de destruction de char (or)", 60, "liste" }, antitankawardsilver = { "Insigne de destruction de char (argent)", 60, "liste" },
    armycommendationmedal = { "Army Commendation Medal", 60, "liste" }, armydistinguishedservicemedal = { "Distinguished Service Medal", 60, "liste" },
    armygoodconductmedal = { "Good Conduct Medal", 60, "liste" }, armysoldiersmedal = { "Soldier's Medal", 60, "liste" },
    awardslot1 = { "Insigne de poitrine", 60, "liste" }, awardslot2 = { "Croix de poitrine", 60, "liste" },
    banditwarfarebadge = { "Insigne de lutte anti-partisans", 60, "liste" }, antipartisanbadge = { "Insigne de lutte anti-partisans", 60, "liste" },
    bronzestar = { "Bronze Star", 60, "liste" }, buttonholeribbonslot = { "Ruban à la boutonnière", 60, "liste" },
    combatinfantrybadge = { "Combat Infantry Badge", 60, "liste" }, combatmedicalbadge = { "Combat Medical Badge", 60, "liste" },
    croixdefer1ereclasse = { "Croix de fer de 1re classe", 60, "liste" }, ironcross1stclass = { "Croix de fer de 1re classe", 60, "liste" },
    croixdumeritedeguerre = { "Croix du mérite de guerre", 60, "liste" }, warmeritcross = { "Croix du mérite de guerre", 60, "liste" },
    decorationdeservice = { "Médaille d'ancienneté", 60, "liste" }, longservicemedal = { "Médaille d'ancienneté", 60, "liste" },
    heerlongservicemedal = { "Médaille d'ancienneté", 60, "liste" }, distinguishedservicecross = { "Distinguished Service Cross", 60, "liste" },
    germancross = { "Croix allemande", 60, "liste" }, germancrossawards = { "Croix allemande", 60, "liste" },
    generalassaultbadge = { "Insigne d'assaut général", 60, "liste" }, insignedassautgeneral = { "Insigne d'assaut général", 60, "liste" },
    infantryassaultbadge = { "Insigne d'assaut d'infanterie", 60, "liste" }, insignedassautdinfanterie = { "Insigne d'assaut d'infanterie", 60, "liste" },
    panzerassaultbadge = { "Insigne d'assaut des blindés", 60, "liste" },
    heerhonorclasp = { "Agrafe d'honneur", 60, "liste" }, honorclasp = { "Agrafe d'honneur", 60, "liste" },
    honorchevron = { "Chevron d'honneur", 60, "liste" }, honourchevron = { "Chevron d'honneur", 60, "liste" },
    woundedbadge = { "Insigne des blessés", 60, "liste" }, insignedesblesses = { "Insigne des blessés", 60, "liste" },
    ironcross = { "Croix de fer", 60, "liste" }, ironcross2ndclass = { "Croix de fer de 2e classe", 60, "liste" },
    ironcross2ndclas = { "Croix de fer de 2e classe", 60, "liste" },
    knightcross = { "Croix de chevalier", 60, "liste" }, knightscross = { "Croix de chevalier", 60, "liste" },
    knightscrossoftheironcross = { "Croix de chevalier", 60, "liste" }, knightscrosses = { "Croix de chevalier", 60, "liste" },
    legionofmerit = { "Legion of Merit", 60, "liste" }, medalofhonor = { "Medal of Honor", 60, "liste" },
    meritoriousunitcommendation = { "Meritorious Unit Commendation", 60, "liste" }, neckaward = { "Décoration de cou", 60, "liste" },
    nsdappin = { "Insigne du parti", 60, "liste" }, parachutistbadge = { "Parachutist Badge", 60, "liste" },
    pilotsbadge = { "Insigne de pilote", 60, "liste" }, presidentialunitcitationarmy = { "Presidential Unit Citation", 60, "liste" },
    purpleheart = { "Purple Heart", 60, "liste" }, silverstar = { "Silver Star", 60, "liste" },
    ribbons = { "Barrette de rubans", 60, "liste" }, ribbonsecondary = { "Ruban à la boutonnière", 60, "liste" },
    ribbonironcross = { "Ruban de la croix de fer", 60, "liste" }, rubancroixdefer = { "Ruban de la croix de fer", 60, "liste" },
    ribbonwarmeritcross = { "Ruban de la croix du mérite de guerre", 60, "liste" },
    rubancroixdumeritedeguerre = { "Ruban de la croix du mérite de guerre", 60, "liste" },
}

local cacheGroupe, cachePiece = {}, {}

-- Libellé, ordre et type d'un groupe ; les groupes inconnus de décorations vont en fin de liste.
function LDT_Closetter.InfoGroupe(nom)
    if cacheGroupe[nom] then return cacheGroupe[nom] end
    local cle = string.gsub(string.lower(tostring(nom or "")), "[%s_%-]", "")
    local g = GROUPES[cle]
    local info
    if g then
        info = { libelle = g[1], ordre = g[2], type = g[3] }
    else
        local propre = string.gsub(string.gsub(string.lower(tostring(nom or "")), "_", " "), "^%l", string.upper)
        -- une décoration connue sert de titre (« close combat clasp » → Agrafe de combat rapproché)
        local deco = LDT_Closetter.NomPiece(nom)
        -- un groupe inconnu n'est rangé sous « Décorations » que si son nom en est une ; sinon il a son
        -- propre point (30/10 : grades, insignes de branche, jumelles du manteau tombaient sous « Décorations »)
        local n = string.lower(tostring(nom or ""))
        local estDeco = false
        for _, mot in ipairs({ "medal", "cross", "croix", "badge", "award", "clasp", "agrafe", "ribbon", "ruban", "chevron",
            "aiguil", "star", "heart", "citation", "commendation", "decoration", "merit", "medaille", "médaille" }) do
            if string.find(n, mot, 1, true) then estDeco = true break end
        end
        info = { libelle = (deco ~= LDT_Closetter.Propre(nom)) and deco or propre, ordre = estDeco and 60 or 48, type = "liste" }
    end
    cacheGroupe[nom] = info
    return info
end

function LDT_Closetter.Propre(piece)
    local p = Nettoyer(piece)
    p = string.gsub(p, "_", " ")
    p = string.gsub(p, "%s+", " ")
    p = string.Trim(p)
    if p == "" then return "Aucun" end
    return (string.gsub(p, "^%l", string.upper))
end

-- 11/11 : coiffures du manteau US avec grade d'officier (lbdh_m_coiffe_<coiffure>_<grade>) : « Casque, capitaine »
local COIFFES_GRADE = {
    casque = "Casque", jugulaire = "Casque, jugulaire attachée", calot = "Calot", calotbeige = "Calot beige",
}

-- Libellé français d'une pièce (nom de sous-modèle du bodygroup).
function LDT_Closetter.NomPiece(piece)
    piece = tostring(piece or "")
    if cachePiece[piece] then return cachePiece[piece] end
    local m = Mots(Nettoyer(piece))
    local res
    local coiffe, reste = string.match(m, "^ m coiffe (%a+) (.*)$")
    if coiffe and COIFFES_GRADE[coiffe] then
        for _, r in ipairs(GRADES) do
            if string.find(" " .. reste, r[1]) then
                res = COIFFES_GRADE[coiffe] .. ", " .. string.lower(string.sub(r[2], 1, 1)) .. string.sub(r[2], 2)
                break
            end
        end
        res = res or COIFFES_GRADE[coiffe]
        cachePiece[piece] = res
        return res
    end
    -- 11/11 : grade d'officier du manteau = insigne du col de la chemise à cravate, à préciser dans la liste
    local grOff = string.match(m, "^ m gradeoff (.*)$")
    if grOff then
        for _, r in ipairs(GRADES) do
            if string.find(" " .. grOff, r[1]) then res = r[2] break end
        end
        res = (res or LDT_Closetter.Propre(piece)) .. " (col, chemise à cravate)"
        cachePiece[piece] = res
        return res
    end
    for _, r in ipairs(GRADES) do
        if string.find(m, r[1]) then res = r[2] break end
    end
    if not res then
        for _, r in ipairs(PRIORITE) do
            if string.find(m, r[1]) then res = r[2] break end
        end
    end
    if not res then
        for _, r in ipairs(PIECES) do
            if string.find(m, r[1]) then res = r[2] break end
        end
    end
    res = res or LDT_Closetter.Propre(piece)
    cachePiece[piece] = res
    return res
end

-- Libellés d'un groupe entier : deux pièces au même nom reçoivent un numéro (« Calot 1 », « Calot 2 »).
function LDT_Closetter.NomsPieces(submodels, nb)
    local noms, vus = {}, {}
    for i = 0, nb - 1 do
        local n = LDT_Closetter.NomPiece(submodels and submodels[i] or "")
        noms[i] = n
        vus[n] = (vus[n] or 0) + 1
    end
    local rang = {}
    for i = 0, nb - 1 do
        local n = noms[i]
        if vus[n] > 1 and n ~= "Aucun" then
            rang[n] = (rang[n] or 0) + 1
            noms[i] = n .. " " .. rang[n]
        end
    end
    return noms
end

-- Rang hiérarchique d'un libellé de grade, pour ranger les grades du plus bas au plus haut.
local POIDS_GRADES = {
    ["Aucun"] = 0, ["Homme du rang"] = 1, ["Soldat de 1re classe (PFC)"] = 2, ["Technicien T/5"] = 3, ["Gefreiter"] = 3,
    ["Caporal"] = 4, ["Obergefreiter"] = 4, ["Technicien T/4"] = 5, ["Sergent"] = 6, ["Unteroffizier"] = 6,
    ["Technicien T/3"] = 7, ["Unterfeldwebel"] = 7, ["Sergent-chef (Staff Sergeant)"] = 8, ["Feldwebel"] = 8,
    ["Sergent technique (Tech. Sgt.)"] = 9, ["Oberfeldwebel"] = 9, ["Premier sergent (First Sergeant)"] = 10,
    ["Stabsfeldwebel"] = 10, ["Sergent-major (Master Sergeant)"] = 11, ["Sous-officier"] = 12, ["Officier"] = 19,
    ["Sous-lieutenant"] = 20, ["Sous-lieutenant (Leutnant)"] = 20, ["Sous-lieutenant (Untersturmführer)"] = 20,
    ["Lieutenant"] = 21, ["Lieutenant (Oberleutnant)"] = 21, ["Lieutenant (Obersturmführer)"] = 21,
    ["Capitaine"] = 22, ["Capitaine (Hauptmann)"] = 22, ["Capitaine (Hauptsturmführer)"] = 22,
    ["Commandant (Major)"] = 23, ["Commandant (Sturmbannführer)"] = 23, ["Lieutenant-colonel"] = 24,
    ["Lieutenant-colonel (Oberstleutnant)"] = 24, ["Colonel"] = 25, ["Colonel (Oberst)"] = 25,
    ["Général de brigade"] = 26, ["Général de division"] = 27, ["Général de corps d'armée"] = 28, ["Général"] = 29,
    ["Oberschütze"] = 2, ["Sturmmann"] = 3, ["Rottenführer"] = 4, ["Stabsgefreiter"] = 5, ["Unterscharführer"] = 6,
    ["Scharführer"] = 8, ["Oberscharführer"] = 9, ["Hauptscharführer"] = 10, ["Sturmscharführer"] = 11,
    ["Lieutenant-colonel (Obersturmbannführer)"] = 24, ["Colonel (Standartenführer)"] = 25, ["Oberführer"] = 25.5,
    ["Général de brigade (Brigadeführer)"] = 26, ["Général de brigade (Generalmajor)"] = 26,
    ["Général de division (Gruppenführer)"] = 27, ["Général de division (Generalleutnant)"] = 27,
    ["Général de corps d'armée (Obergruppenführer)"] = 28, ["Général d'armée (Oberstgruppenführer)"] = 29,
    ["Général d'armée (Generaloberst)"] = 29,
    ["Schütze"] = 1, ["Général de brigade (1 étoile)"] = 26, ["Général de division (2 étoiles)"] = 27,
    ["Général de corps d'armée (3 étoiles)"] = 28, ["Général d'armée (4 étoiles)"] = 29, ["Général de l'armée (5 étoiles)"] = 30,
    ["Maréchal"] = 31,
}
function LDT_Closetter.PoidsGrade(libelle)
    local base = string.gsub(tostring(libelle or ""), " %d+$", "")
    return POIDS_GRADES[base] or 50
end

-- Vrai si le groupe est « avec ou sans » : deux pièces dont une vide.
function LDT_Closetter.EstAvecOuSans(submodels, nb)
    if nb ~= 2 then return false end
    local a, b = Nettoyer(submodels and submodels[0] or ""), Nettoyer(submodels and submodels[1] or "")
    local vide = function(s) return s == "" or s == "empty" or s == "none" or s == "blank" end
    return vide(a) ~= vide(b), vide(a) and 1 or 0
end

-- 10/12 : nom lisible d'un modèle de la liste du poste (point « Modèle ») : « Tankiste M41 · 2 » au lieu de
-- « Modèle 5 », pour retrouver les tenues de blindés. Famille d'après le nom du fichier ; le numéro est le rang
-- parmi les modèles de la même famille (les visages). Modèle inconnu : « Modèle i » comme avant.
local FAMILLES_MODELE = {
    { "m37tanker", "Tankiste M37" }, { "m41tanker", "Tankiste M41" }, { "tankiste_us", "Tankiste" },
    { "formal_", "Tenue de sortie" }, { "general_", "Tenue de général" }, { "manteau", "Manteau" },
}
local function FamilleModele(chemin)
    local b = string.lower(string.match(chemin or "", "([^/\\]+)%.mdl$") or "")
    for _, f in ipairs(FAMILLES_MODELE) do
        if string.find(b, f[1], 1, true) then return f[2] end
    end
end
function LDT_Closetter.NomModele(liste, i)
    local fam = FamilleModele(liste[i])
    if not fam then return "Modèle " .. i end
    local k, n = 0, 0
    for j, m in ipairs(liste) do
        if FamilleModele(m) == fam then
            n = n + 1
            if j <= i then k = k + 1 end
        end
    end
    return n > 1 and (fam .. " · " .. k) or fam
end

