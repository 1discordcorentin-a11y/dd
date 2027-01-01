-- oink.industries
-- lua source: lua/autorun/pn_options.lua
-- Choix du haut, du pantalon, du grade, de l'écusson, de la coiffe, du gilet et des chaussures d'une tenue.
-- Tout est dans le menu de base : menu C > clic droit sur un policier, un ragdoll ou un joueur en tenue > Bodygroups.
-- Pour soi-même : commande pn_tenue.
if SERVER then AddCSLuaFile() end

PNTenues = PNTenues or {}
include( "pn_accessoires.lua" )

local DOSSIER = "models/pn_tenues/"

-- Écusson pn_grade_<numéro>, le même sur tous les hauts et gilets.
-- calot = broderie d'origine du calot la plus proche (0 à 11)
PNTenues.Grades = {
    { nom = "Réserviste (RES)", calot = 0 },
    { nom = "Policier adjoint (PA)", calot = 0 },
    { nom = "Élève gardien de la paix (EGPX)", calot = 0 },
    { nom = "Gardien de la paix stagiaire (GPXS)", calot = 1 },
    { nom = "Gardien de la paix (GPX)", calot = 2 },
    { nom = "Sous-brigadier (SB)", calot = 2 },
    { nom = "Brigadier (BIER)", calot = 3 },
    { nom = "Brigadier-chef (B)", calot = 4 },
    { nom = "Major (MJR)", calot = 5 },
    { nom = "Major à l'échelon exceptionnel (MEEX)", calot = 5 },
    { nom = "Major RULP", calot = 5 },
    { nom = "Élève lieutenant (ELT)", calot = 0 },
    { nom = "Lieutenant stagiaire (LTS)", calot = 6 },
    { nom = "Lieutenant (LTN)", calot = 7 },
    { nom = "Capitaine (CNE)", calot = 8 },
    { nom = "Commandant (CDT)", calot = 9 },
    { nom = "Commandant divisionnaire (CDT DIV)", calot = 9 },
    { nom = "Commandant divisionnaire fonctionnel (CDT EF)", calot = 9 },
    { nom = "Élève commissaire (ECP)", calot = 0 },
    { nom = "Commissaire (CRE)", calot = 10 },
    { nom = "Commissaire divisionnaire (CD)", calot = 11 },
}

-- le numéro d'un écusson est aussi celui de sa texture : « retire » le cache du menu sans décaler les suivants
PNTenues.Ecussons = {
    "Sécurité publique (couleur)", "Sécurité publique (basse visibilité)", "BST", "DOPC CM", "DOPC", "OPJ (1)", "OPJ (PJ)",
    "OPJ (basse visibilité)", "DCPJ Paris", { nom = "DCPJ (basse visibilité)", retire = true }, "DRCPN", "DOPC CC", "BAC 75N", "DFPN", "CSI",
    "RAID", "RAID (basse visibilité)", "CRS",
    "CRS (écusson rouge sur la poitrine)", -- pièce à part dans le modèle
    "BAC 92",
}

local ECUSSON_CRS = 18
local ECUSSON_CRS_ROUGE = 19

-- numéros des pièces dans le modèle (voir nc_kit_work\pn\build_tous.ps1)
local BLASON_ROUGE = 11 -- groupe « ecusson » : 0 à 10 = épaules pour chaque haut, 11 à 21 = avec le blason rouge
local SOUS_GILET = 9 -- groupe « haut » : 11 à 19 = pull, vestes et combinaison 2 à 10 amincis pour passer sous un gilet
local SANS_GILET = 1
local SANS_CHOIX = 0
local TETE_NUE = 1

-- groupe = forme du haut ; piece = texture ; epais = a une version sous gilet ; court = bras nus
-- epaule = vrai grade d'épaule (pn_ep_<epaule>_<grade>)
-- autres packs : civil = sans grade ni écusson ; base = matière du modèle ; sousGilet = décalage de la version
-- sous gilet ; capuche = relevée, donc pas de chapeau. Chaussures basses : le pantalon prend sa version longue
-- (long = décalage de cette version dans le groupe « pantalon »)
-- ecusson / pantalon = choisis en même temps que ce haut ; fin = ceinturon serré malgré veste = true
PNTenues.Hauts = {
    { nom = "Polo bleu, manches longues", groupe = 0, piece = "pn_polo" },
    { nom = "Polo noir, manches longues", groupe = 0, piece = "pn_polonoir" },
    { nom = "Polo blanc, manches longues", groupe = 0, piece = "pn_poloblanc" },
    { nom = "Polo bleu, manches courtes", groupe = 1, piece = "pn_court", court = true },
    { nom = "Polo noir, manches courtes", groupe = 1, piece = "pn_courtnoir", court = true },
    { nom = "Polo blanc, manches courtes", groupe = 1, piece = "pn_courtblanc", court = true },
    { nom = "Pull", groupe = 2, piece = "pn_pull", epaule = "pull", epais = true },
    { nom = "Veste CRS", groupe = 3, piece = "pn_vcrs", epais = true, veste = true },
    { nom = "Veste de service courant", groupe = 4, piece = "pn_vcourante", epaule = "vcourante", epais = true, veste = true },
    { nom = "Veste de service général", groupe = 5, piece = "pn_vgenerale", epaule = "vgenerale", epais = true, veste = true },
    { nom = "Veste d'été", groupe = 6, piece = "pn_vete", epaule = "vete", epais = true, veste = true },
    { nom = "Veste moto", groupe = 7, piece = "pn_vmoto", epais = true, veste = true },
    { nom = "Coupe-vent", groupe = 8, piece = "pn_vcoupevent", epais = true, veste = true },
    { nom = "Veste d'hiver", groupe = 9, piece = "pn_vhiver", epaule = "vhiver", epais = true, veste = true },
    { nom = "Polo CRS noir, manches courtes", groupe = 1, piece = "pn_courtnoir", court = true, ecusson = ECUSSON_CRS },
    { nom = "Polo CRS blanc, manches courtes", groupe = 1, piece = "pn_courtblanc", court = true, ecusson = ECUSSON_CRS },
    { nom = "Combinaison d'intervention", groupe = 10, piece = "pn_combi", epais = true, veste = true, fin = true, pantalon = "pn_combibas" },
}

-- à partir de Lieutenant, choisir un grade met un polo blanc (les manches courtes restent courtes)
local PREMIER_OFFICIER = 14
local BLANC_LONG, BLANC_COURT = 3, 6

local PANTALON_MOTO = { nom = "Pantalon moto", groupe = 6, piece = "pn_motoa", moto = true }

PNTenues.Pantalons = {
    { nom = "GK Guardian", groupe = 0, piece = "pn_pantalon" },
    { nom = "GK Ultimate", groupe = 1, piece = "pn_ultimate" },
    { nom = "GK Ultimate PMO (bandes fluo)", groupe = 2, piece = "pn_pmo" },
    { nom = "NG bleu", groupe = 3, piece = "pn_ng" },
    { nom = "NG noir", groupe = 3, piece = "pn_ng3" },
    { nom = "Montagne", groupe = 4, piece = "pn_montagne" },
    { nom = "Striker bleu", groupe = 5, piece = "pn_striker" },
    { nom = "Striker noir", groupe = 5, piece = "pn_strikernoir" },
    PANTALON_MOTO,
    { nom = "Pantalon moto à bretelles", groupe = 7, piece = "pn_motob", moto = true, sansBretelles = PANTALON_MOTO },
    { nom = "Combinaison bleu nuit (bas)", groupe = 8, piece = "pn_combibas" },
    { nom = "Combinaison noire (bas)", groupe = 8, piece = "pn_combibasnoir" },
}

PNTenues.Rangers = {
    { nom = "Rangers noires", groupe = 0, piece = "pn_rangers" },
    { nom = "Bottes de motard", groupe = 1, piece = "pn_bike" },
}

-- choisir un pantalon met les chaussures qui vont avec
local CHAUSSURES, BOTTES_MOTO = 1, 2

-- groupe = choix du groupe « coiffe » du modèle ; piece / matiere = texture de ce chapeau
PNTenues.Coiffes = {
    { nom = "Tête nue", groupe = 1 },
    { nom = "Casquette", groupe = 0 },
    { nom = "Calot Police", groupe = 2, crs = false },
    { nom = "Calot CRS", groupe = 2, crs = true },
    { nom = "Bonnet noir", groupe = 3, piece = "pn_bonnet", matiere = "pn_bonnet" },
    { nom = "Bonnet bleu", groupe = 3, piece = "pn_bonnet", matiere = "pn_bonnet_bleu" },
    { nom = "Casque TC3 Police, visière fermée", groupe = 4, piece = "pn_tc3", matiere = "pn_tc3" },
    { nom = "Casque TC3 Police, visière ouverte", groupe = 5, piece = "pn_tc3", matiere = "pn_tc3" },
    { nom = "Casque TC3 CRS, visière fermée", groupe = 4, piece = "pn_tc3", matiere = "pn_tc3_crs" },
    { nom = "Casque TC3 CRS, visière ouverte", groupe = 5, piece = "pn_tc3", matiere = "pn_tc3_crs" },
    { nom = "Casque moto Police, fermé", groupe = 6, pack = "" },
    { nom = "Casque moto Police, ouvert", groupe = 7, pack = "" },
}

-- groupe = choix du groupe « gilet » du modèle ; piece = matière du modèle ; matiere = texture posée dessus.
-- modele = gilet trop lourd pour les personnages : accroché par-dessus comme un holster (nc_kit_work\pn\gilets.ps1).
-- pn_bac retrouve ces choix par leur nom.
PNTenues.Gilets = {
    { nom = "Gilet GK Police", famille = "Police", groupe = 0, piece = "pn_gilet" },
    { nom = "Sans gilet", groupe = SANS_GILET },
    { nom = "Gilet GK CRS", famille = "CRS", groupe = 0, piece = "pn_gilet", matiere = "pn_gilet_crs" },
    { nom = "HPB Patrol Police", famille = "Police", groupe = 2, piece = "pn_hpb" },
    { nom = "Viking Police", famille = "Police", groupe = 3, piece = "pn_viking" },
    { nom = "Viking RAID", famille = "RAID", modele = "g_vik1", matiere = "g_vik1_raid" },
    { nom = "Gilet lourd Police", famille = "Police", groupe = 5, piece = "pn_lourd" },
    { nom = "Gilet lourd d'intervention", famille = "Police", groupe = 6, piece = "pn_intervention" },
    { nom = "Gilet tactique fluo", famille = "Discrets et fluo", groupe = 7, piece = "pn_fluo" },
    { nom = "TimeCop II (discret)", famille = "Discrets et fluo", groupe = 8, piece = "pn_timecop" },

    { nom = "Gilet GK Police, avec étui", famille = "Police", modele = "g_gk2", matiere = "g_gk2_pn" },
    { nom = "Gilet GK Police, avec Taser", famille = "Police", modele = "g_gk3", matiere = "g_gk3_pn" },
    { nom = "HPB Police, équipé 1 (Taser)", famille = "Police", modele = "g_hpb1", matiere = "g_hpb1_pn" },
    { nom = "HPB Police, équipé 2", famille = "Police", modele = "g_hpb2", matiere = "g_hpb2_pn" },
    { nom = "HPB Police, équipé 3 (étui)", famille = "Police", modele = "g_hpb3", matiere = "g_hpb3_pn" },
    { nom = "HPB Police, équipé 4", famille = "Police", modele = "g_hpb4", matiere = "g_hpb4_pn" },
    { nom = "Viking Police, équipé 1", famille = "Police", modele = "g_vik1", matiere = "g_vik1_pn" },
    { nom = "Viking Police, équipé 2 (étui)", famille = "Police", modele = "g_vik2", matiere = "g_vik2_pn" },
    { nom = "Viking Police, équipé 3 (Taser)", famille = "Police", modele = "g_vik3", matiere = "g_vik3_pn" },

    { nom = "Gilet GK CRS, avec étui", famille = "CRS", modele = "g_gk2", matiere = "g_gk2_crs" },
    { nom = "Gilet GK CRS, avec Taser", famille = "CRS", modele = "g_gk3", matiere = "g_gk3_crs" },

    { nom = "HPB Police judiciaire", famille = "Police judiciaire", groupe = 2, piece = "pn_hpb", matiere = "pn_hpb_pj" },
    { nom = "HPB Police judiciaire, équipé", famille = "Police judiciaire", modele = "g_hpb4", matiere = "g_hpb4_pj" },
    { nom = "Viking Police judiciaire", famille = "Police judiciaire", groupe = 3, piece = "pn_viking", matiere = "pn_viking_pj" },

    { nom = "Gilet GK BST", famille = "BST", groupe = 0, piece = "pn_gilet", matiere = "pn_gilet_bst" },
    { nom = "Gilet GK BST, avec étui", famille = "BST", modele = "g_gk2", matiere = "g_gk2_bst" },
    { nom = "Gilet GK BST, avec Taser", famille = "BST", modele = "g_gk3", matiere = "g_gk3_bst" },
    { nom = "HPB BST", famille = "BST", groupe = 2, piece = "pn_hpb", matiere = "pn_hpb_bst" },
    { nom = "HPB BST, équipé 1 (Taser)", famille = "BST", modele = "g_hpb1", matiere = "g_hpb1_bst" },
    { nom = "HPB BST, équipé 2", famille = "BST", modele = "g_hpb2", matiere = "g_hpb2_bst" },
    { nom = "HPB BST, équipé 3 (étui)", famille = "BST", modele = "g_hpb3", matiere = "g_hpb3_bst" },
    { nom = "HPB BST, équipé 4", famille = "BST", modele = "g_hpb4", matiere = "g_hpb4_bst" },
    { nom = "Viking BST", famille = "BST", groupe = 3, piece = "pn_viking", matiere = "pn_viking_bst" },
    { nom = "Viking BST, équipé 1", famille = "BST", modele = "g_vik1", matiere = "g_vik1_bst" },
    { nom = "Viking BST, équipé 2 (étui)", famille = "BST", modele = "g_vik2", matiere = "g_vik2_bst" },
    { nom = "Viking BST, équipé 3 (Taser)", famille = "BST", modele = "g_vik3", matiere = "g_vik3_bst" },

    { nom = "Gilet GK Moto", famille = "Brigade motocycliste", groupe = 0, piece = "pn_gilet", matiere = "pn_gilet_moto" },
    { nom = "Gilet GK Moto, avec étui", famille = "Brigade motocycliste", modele = "g_gk2", matiere = "g_gk2_moto" },
    { nom = "Gilet GK Moto, avec Taser", famille = "Brigade motocycliste", modele = "g_gk3", matiere = "g_gk3_moto" },

    { nom = "Versibag (discret)", famille = "Discrets et fluo", modele = "g_versibag", matiere = "g_versibag_pn" },
    { nom = "Viking uni, sans marquage", famille = "Discrets et fluo", modele = "g_vikuni", matiere = "g_vikuni_uni" },
    { nom = "Chasuble jaune", famille = "Discrets et fluo", modele = "g_chasuble", matiere = "g_chasuble_jaune" },
    { nom = "Chasuble blanche", famille = "Discrets et fluo", modele = "g_chasuble", matiere = "g_chasuble_blanc" },
}

PNTenues.Visages = {}
for i = 1, 9 do
    PNTenues.Visages[i] = DOSSIER .. ( i == 7 and "pn_polo_long.mdl" or "pn_polo_long_0" .. i .. ".mdl" )
end

-- Chaque tête existe en plusieurs apparences (barbe, cheveux) livrées avec le jeu. Ce sont les peaux du modèle :
-- « Apparence » du clic droit les change partout, même sur un ragdoll. Voir nc_kit_work\pn\versions_tete.ps1.
PNTenues.Versions = { "Version 1 (d'origine)", "Version 2", "Version 3", "Version 4" }

local TETE_A_TROIS_VERSIONS = 5

function PNTenues.NombreVersions( visage )
    return visage == TETE_A_TROIS_VERSIONS and #PNTenues.Versions - 1 or #PNTenues.Versions
end

local RUBRIQUES = {
    { cle = "haut", nom = "Haut", icone = "icon16/user_gray.png", choix = PNTenues.Hauts },
    { cle = "pantalon", nom = "Pantalon", icone = "icon16/user_edit.png", choix = PNTenues.Pantalons },
    { cle = "grade", nom = "Grade", icone = "icon16/award_star_gold_1.png", choix = PNTenues.Grades },
    { cle = "ecusson", nom = "Écusson", icone = "icon16/shield.png", choix = PNTenues.Ecussons, pack = "" },
    { cle = "coiffe", nom = "Chapeau", icone = "icon16/user_suit.png", choix = PNTenues.Coiffes },
    { cle = "gilet", nom = "Gilet", icone = "icon16/lock.png", choix = PNTenues.Gilets },
    { cle = "version", nom = "Version du visage", icone = "icon16/emoticon_smile.png", choix = PNTenues.Versions },
    { cle = "rangers", nom = "Chaussures", icone = "icon16/bullet_black.png", choix = PNTenues.Rangers },
    { cle = "ceinturon", nom = "Ceinturon", icone = "icon16/wrench.png", choix = PNTenues.Ceinturons, accessoire = true },
    { cle = "holster", nom = "Holster", icone = "icon16/gun.png", choix = PNTenues.Holsters, accessoire = true },
    { cle = "cuisse", nom = "Cuisse gauche", icone = "icon16/lightning.png", choix = PNTenues.CuisseGauche, accessoire = true },
}
PNTenues.Rubriques = RUBRIQUES

-- Un autre addon (pn_bac) a ses propres modèles, dans models/pn_tenues/<pack>/, et ajoute des rubriques et
-- des choix marqués pack = "...". Ses personnages n'ont pas les hauts et pantalons de police secours ("").
local PROPRES_AU_PACK = { haut = true, pantalon = true }
PNTenues.VisagesParPack = { [""] = PNTenues.Visages }

function PNTenues.Pack( ent )
    return string.match( string.lower( ent:GetModel() or "" ), "^" .. DOSSIER .. "(%w+)/" ) or ""
end

function PNTenues.VisagesDe( ent )
    return PNTenues.VisagesParPack[PNTenues.Pack( ent )] or PNTenues.Visages
end

local function propose( rubrique, choix, pack )
    if istable( choix ) and choix.retire then return false end
    if rubrique.pack and rubrique.pack ~= pack then return false end
    if istable( choix ) and choix.pack then return choix.pack == pack end
    return pack == "" or not PROPRES_AU_PACK[rubrique.cle]
end

hook.Run( "PnTenuesPret" ) -- les listes sont prêtes : pn_bac ajoute les siennes

function PNTenues.EstTenue( ent )
    if not IsValid( ent ) then return false end
    local modele = string.lower( ent:GetModel() or "" )
    -- les ceinturons, holsters et brassards sont dans le même dossier, mais ne s'habillent pas
    return string.StartWith( modele, DOSSIER ) and not string.StartWith( modele, DOSSIER .. "acc/" )
end

local function poser( ent, piece, matiere )
    for i, nom in ipairs( ent:GetMaterials() ) do
        if string.GetFileFromFilename( string.lower( nom ) ) == piece then
            ent:SetSubMaterial( i - 1, matiere and DOSSIER .. matiere or "" ) -- sans matiere : celle du modèle
            return
        end
    end
end

-- chaque skin du modèle a sa propre matière de calot : toutes reçoivent la broderie choisie
local function poserCalot( ent, matiere )
    for i, nom in ipairs( ent:GetMaterials() ) do
        if string.StartWith( string.GetFileFromFilename( string.lower( nom ) ), "pn_calot" ) then
            ent:SetSubMaterial( i - 1, DOSSIER .. matiere )
        end
    end
end

local function suffixe( n )
    return n > 0 and "_" .. n or ""
end

-- choix qui correspond à la pièce affichée par le modèle, quand rien n'a été choisi au menu
local function choixActuel( ent, groupe, choix )
    local n, pack, premier = ent:GetBodygroup( ent:FindBodygroupByName( groupe ) ), PNTenues.Pack( ent )
    for i, c in ipairs( choix ) do
        if not PROPRES_AU_PACK[groupe] or ( c.pack or "" ) == pack then
            premier = premier or i
            if c.groupe == n or c.long and c.groupe + c.long == n or c.epais and c.groupe + ( c.sousGilet or SOUS_GILET ) == n then return i end
        end
    end
    return premier or 1
end

-- coque du casque (0 aucune, 1 TC3, 2 moto), commune aux versions ouverte et fermée du groupe « coiffe »
local COQUES = { [4] = 1, [5] = 1, [6] = 2, [7] = 2 }

-- grade montré par le modèle tant que rien n'a été choisi
local GRADE_ORIGINE = 2

local function appliquerGrade( ent, grade, haut )
    poser( ent, "pn_grade", grade and "pn_grade_" .. grade or nil )
    if haut.epaule then poser( ent, "pn_epaule", "pn_ep_" .. haut.epaule .. "_" .. ( grade or GRADE_ORIGINE ) ) end
end

local function appliquerHaut( ent, haut, giletPorte )
    local groupe = haut.groupe + ( haut.epais and giletPorte and ( haut.sousGilet or SOUS_GILET ) or 0 )
    ent:SetBodygroup( ent:FindBodygroupByName( "haut" ), groupe )
    ent:SetBodygroup( ent:FindBodygroupByName( "mains" ), haut.court and 1 or 0 )
    poser( ent, haut.base or "pn_polo", haut.piece )
end

local function appliquerPantalon( ent, pantalon, haut, giletPorte, rangers )
    -- les bretelles traverseraient une veste ou un gilet : même pantalon, sans bretelles
    if pantalon.sansBretelles and ( haut.veste or giletPorte ) then pantalon = pantalon.sansBretelles end
    ent:SetBodygroup( ent:FindBodygroupByName( "pantalon" ), pantalon.groupe + ( rangers.basses and pantalon.long or 0 ) )
    poser( ent, pantalon.base or "pn_pantalon", pantalon.piece )
end

local function appliquerEcusson( ent, ecusson, haut, giletPorte )
    if haut.civil then return end

    local id = ent:FindBodygroupByName( "ecusson" )
    local rouge = ecusson == ECUSSON_CRS_ROUGE
    if not ecusson then rouge = ent:GetBodygroup( id ) >= BLASON_ROUGE end

    -- sous un gilet, le blason de poitrine est caché : il reste l'écusson CRS des épaules
    if rouge and giletPorte then ecusson = ECUSSON_CRS end
    ent:SetBodygroup( id, haut.groupe + ( rouge and not giletPorte and BLASON_ROUGE or 0 ) )

    if ecusson ~= ECUSSON_CRS_ROUGE then
        poser( ent, "pn_ecusson", ecusson and "pn_ecusson_" .. ( ecusson - 1 ) or nil )
    end
end

local function groupesActuels( ent )
    local groupes = {}
    for _, g in ipairs( ent:GetBodyGroups() ) do
        groupes[g.name] = ent:GetBodygroup( g.id )
    end
    return groupes
end

local function retirerAccessoires( ent )
    for _, accessoire in pairs( ent.pnAccessoires or {} ) do SafeRemoveEntity( accessoire ) end
    ent.pnAccessoires = nil
end

-- modèle accroché au personnage pour cette rubrique (créé si besoin)
local function accrocher( ent, cle, choix )
    local accessoire = ent.pnAccessoires[cle]
    if not IsValid( accessoire ) then
        accessoire = ents.Create( "pn_accessoire" )
        accessoire:SetModel( DOSSIER .. "acc/" .. choix.modele .. ".mdl" )
        accessoire:Spawn()
        accessoire:Porter( ent )
        ent.pnAccessoires[cle] = accessoire
    end

    accessoire:SetModel( DOSSIER .. "acc/" .. choix.modele .. ".mdl" )
    return accessoire
end

local function decrocher( ent, cle )
    SafeRemoveEntity( ent.pnAccessoires[cle] )
    ent.pnAccessoires[cle] = nil
end

local function equiperGilet( ent, tenue )
    ent.pnAccessoires = ent.pnAccessoires or {}
    local gilet = PNTenues.Gilets[tenue.gilet or SANS_CHOIX]
    if not gilet or not gilet.modele then return decrocher( ent, "gilet" ) end

    local accessoire = accrocher( ent, "gilet", gilet )
    accessoire:SetSubMaterial()
    poser( accessoire, gilet.modele, "acc/" .. gilet.matiere )
    poser( accessoire, "pn_grade", tenue.grade and "pn_grade_" .. tenue.grade or nil )
end

-- Les accessoires de cuisse ont une taille par forme de pantalon (nc_kit_work\pn\jambes.ps1).
-- forme = rang dans leurs groupes « jambe » et « ajust » ; arme = position de l'étui
local FORME_DROITE = { forme = 0, arme = 0 }
local FORMES = {
    pn_ng = { forme = 1, arme = 1 },
    pn_ng3 = { forme = 1, arme = 1 },
    pn_montagne = { forme = 2, arme = 2 },
    pn_striker = { forme = 3, arme = 1 },
    pn_strikernoir = { forme = 3, arme = 1 },
    pn_combibas = { forme = 3, arme = 1 },
    pn_combibasnoir = { forme = 3, arme = 1 },
    pn_motoa = { forme = 4, arme = 2 },
    pn_motob = { forme = 4, arme = 2 },
}

local function ajuster( accessoire, pantalon, large )
    local serrage = large and 1 or 0
    local jambe = accessoire:FindBodygroupByName( "jambe" )

    if jambe ~= -1 then
        local taille = FORMES[pantalon.piece] or FORME_DROITE
        accessoire:SetBodygroup( jambe, taille.forme )

        -- étui porté à la ceinture : seule sa sangle de cuisse suit la forme du pantalon
        local arme = accessoire:FindBodygroupByName( "arme" )
        if arme ~= -1 then
            accessoire:SetBodygroup( arme, taille.arme )
            serrage = serrage + taille.forme * 2
        end
    end

    accessoire:SetBodygroup( accessoire:FindBodygroupByName( "ajust" ), serrage )
end

-- large = par-dessus une veste ; sinon ajusté au polo et au pull. Le brassard suit la manche : large dès le pull.
local function equiper( ent, tenue, pantalon, large, mancheEpaisse )
    ent.pnAccessoires = ent.pnAccessoires or {}

    for _, rubrique in ipairs( RUBRIQUES ) do
        if rubrique.accessoire then
            local choix = rubrique.choix[tenue[rubrique.cle] or 1]

            if not choix.modele then
                decrocher( ent, rubrique.cle )
            else
                local accessoire = accrocher( ent, rubrique.cle, choix )
                accessoire:SetSubMaterial( 0, choix.matiere and DOSSIER .. "acc/" .. choix.matiere or "" )
                local ajust = large
                if rubrique.cle == "brassard" then ajust = mancheEpaisse end
                ajuster( accessoire, pantalon, ajust )
            end
        end
    end
end

-- Bras baissés, l'avant-bras traverserait l'arme portée à la hanche : le haut du bras s'écarte de quelques degrés.
local ECART_AJUSTE, ECART_LARGE, ECART_CUISSE = 10, 13, 10
-- rotation d'un degré vers l'extérieur, mesurée en jeu sur la pose debout
local BRAS = {
    droit = { os = "ValveBiped.Bip01_R_UpperArm", pitch = 0.92, yaw = 0.35 },
    gauche = { os = "ValveBiped.Bip01_L_UpperArm", pitch = -0.85, yaw = 0.48 },
}

-- une arme en main place déjà les bras : l'écart fausserait la visée
local function brasLibres( ent )
    if not ent:IsPlayer() then return string.StartWith( ent:GetClass(), "pn_policier" ) end
    if not ent:Alive() or ent:InVehicle() then return false end
    local arme = ent:GetActiveWeapon()
    return not IsValid( arme ) or arme:GetHoldType() == "normal"
end

local function ecarterBras( ent )
    local droit, gauche = 0, 0

    if ent.pnAccessoires and brasLibres( ent ) then
        local holster, cuisse = ent.pnAccessoires.holster, ent.pnAccessoires.cuisse
        if IsValid( holster ) then droit = holster:GetBodygroup( 0 ) % 2 == 1 and ECART_LARGE or ECART_AJUSTE end
        gauche = IsValid( cuisse ) and ECART_CUISSE or droit / 2
    end

    local cle = droit .. "/" .. gauche
    if ( ent.pnEcart or "0/0" ) == cle then return end
    ent.pnEcart = cle

    for cote, degres in pairs( { droit = droit, gauche = gauche } ) do
        local bras = BRAS[cote]
        local os = ent:LookupBone( bras.os )
        if os then ent:ManipulateBoneAngles( os, Angle( bras.pitch * degres, bras.yaw * degres, 0 ) ) end
    end
end

-- accessoire choisi mais effacé (nettoyage de la carte, autre outil)
local function accessoirePerdu( ent )
    for _, accessoire in pairs( ent.pnAccessoires or {} ) do
        if not IsValid( accessoire ) then return true end
    end
    return false
end

-- « coiffe » et « gilet » : 0 = rien dans les autres packs, 1 = rien dans police secours
local function numeroPiece( ent, n )
    if PNTenues.Pack( ent ) == "" or n > 1 then return n end
    return 1 - n
end

-- choix en cours, pour les cocher dans le menu : "haut=3 gilet=2"
local function publierChoix( ent, tenue )
    local porte = {}
    for _, rubrique in ipairs( RUBRIQUES ) do
        local cle, n = rubrique.cle, tenue[rubrique.cle]
        if rubrique.accessoire then
            n = n or 1
        elseif not n and ( cle == "haut" or cle == "pantalon" or cle == "rangers" ) then
            n = choixActuel( ent, cle, rubrique.choix )
        elseif not n and ( cle == "coiffe" or cle == "gilet" ) then
            local piece = numeroPiece( ent, ent:GetBodygroup( ent:FindBodygroupByName( cle ) ) )
            for i, choix in ipairs( rubrique.choix ) do
                if choix.groupe == piece and ( choix.pack or PNTenues.Pack( ent ) ) == PNTenues.Pack( ent ) then n = i break end
            end
        end
        if n and cle ~= "version" then porte[#porte + 1] = cle .. "=" .. n end
    end
    ent:SetNWString( "pnChoix", table.concat( porte, " " ) )
end

-- tenue = { grade, haut, pantalon, ecusson, coiffe, gilet, rangers, ceinturon, holster, cuisse, brassard } : numéros de choix.
-- Une rubrique absente garde ce que montre le modèle.
function PNTenues.Appliquer( ent, tenue )
    local pack = PNTenues.Pack( ent )
    if tenue.haut and ( PNTenues.Hauts[tenue.haut].pack or "" ) ~= pack then tenue.haut = nil end
    if tenue.rangers and ( PNTenues.Rangers[tenue.rangers].pack or pack ) ~= pack then tenue.rangers = nil end
    if tenue.pantalon and ( PNTenues.Pantalons[tenue.pantalon].pack or "" ) ~= pack then tenue.pantalon = nil end

    local haut = PNTenues.Hauts[tenue.haut or choixActuel( ent, "haut", PNTenues.Hauts )]
    local coiffe = PNTenues.Coiffes[haut.capuche and TETE_NUE or tenue.coiffe or 0]

    if coiffe then
        ent:SetBodygroup( ent:FindBodygroupByName( "coiffe" ), numeroPiece( ent, coiffe.groupe ) )
        if coiffe.piece then poser( ent, coiffe.piece, coiffe.matiere ) end
    end

    local casque = ent:GetBodygroup( ent:FindBodygroupByName( "coiffe" ) )
    ent:SetBodygroup( ent:FindBodygroupByName( "coque" ), COQUES[casque] or 0 )

    local gilet = PNTenues.Gilets[tenue.gilet or 0]

    if gilet then
        ent:SetBodygroup( ent:FindBodygroupByName( "gilet" ), numeroPiece( ent, gilet.groupe or SANS_GILET ) )
        if gilet.piece then poser( ent, gilet.piece, gilet.matiere or gilet.piece ) end
    end

    -- le haut, le pantalon et l'écusson s'adaptent les uns aux autres et au gilet
    local giletPorte = numeroPiece( ent, ent:GetBodygroup( ent:FindBodygroupByName( "gilet" ) ) ) ~= SANS_GILET
        or gilet ~= nil and gilet.modele ~= nil
    local pantalon = PNTenues.Pantalons[tenue.pantalon or choixActuel( ent, "pantalon", PNTenues.Pantalons )]
    local rangers = PNTenues.Rangers[tenue.rangers or choixActuel( ent, "rangers", PNTenues.Rangers )]

    appliquerHaut( ent, haut, giletPorte )
    appliquerGrade( ent, tenue.grade, haut )
    appliquerPantalon( ent, pantalon, haut, giletPorte, rangers )
    appliquerEcusson( ent, tenue.ecusson, haut, giletPorte )

    -- les calots gardent leurs broderies d'origine
    if coiffe and coiffe.crs ~= nil then ent.pnCalotCrs = coiffe.crs end
    local rang = tenue.grade and PNTenues.Grades[tenue.grade].calot or 0
    poserCalot( ent, ent.pnCalotCrs and "pn_calot_crs_" .. rang or "pn_calot" .. suffixe( rang ) )

    ent:SetBodygroup( ent:FindBodygroupByName( "rangers" ), rangers.groupe )
    poser( ent, rangers.base or "pn_rangers", rangers.piece )

    -- les bretelles épaississent la taille autant qu'une veste
    if SERVER then equiper( ent, tenue, pantalon, haut.veste and not haut.fin or ( pantalon.sansBretelles and not giletPorte ), haut.epais and not haut.court ) end

    if SERVER then equiperGilet( ent, tenue ) end
    if SERVER then publierChoix( ent, tenue ) end
    ent.pnGroupes = groupesActuels( ent )
    ent.pnModele = ent:GetModel()
end

-- tenue complète toute faite ; le grade et l'écusson déjà choisis sont gardés
function PNTenues.Habiller( ent, tenue )
    local avant = ent.pnTenue or {}
    ent.pnTenue = table.Copy( tenue )
    ent.pnTenue.grade, ent.pnTenue.ecusson = avant.grade or tenue.grade, avant.ecusson
    ent.pnTenue.version = avant.version
    ent.pnHautAvant = nil
    PNTenues.Appliquer( ent, ent.pnTenue )
end

-- le haut porté avant le polo blanc revient si le grade redescend, sauf si un autre haut a été choisi entre-temps
local function accorderHaut( ent, tenue, grade )
    local porte = tenue.haut or choixActuel( ent, "haut", PNTenues.Hauts )
    if PNTenues.Hauts[porte].civil then return end

    if grade >= PREMIER_OFFICIER then
        local blanc = PNTenues.Hauts[porte].court and BLANC_COURT or BLANC_LONG
        if porte == blanc then return end
        ent.pnHautAvant = { blanc = blanc, haut = porte }
        tenue.haut = blanc
        return
    end

    local avant = ent.pnHautAvant
    ent.pnHautAvant = nil
    if avant and avant.blanc == porte then tenue.haut = avant.haut end
end

-- la combinaison vient avec son bas, le polo CRS avec son écusson
local function accorderAvecHaut( tenue, haut )
    tenue.ecusson = haut.ecusson or tenue.ecusson
    for n, pantalon in ipairs( PNTenues.Pantalons ) do
        if haut.pantalon and pantalon.piece == haut.pantalon then tenue.pantalon = n end
    end
end

local function recaler( ent )
    if not PNTenues.EstTenue( ent ) then
        if ent.pnAccessoires then retirerAccessoires( ent ) end
        if ent.pnEcart then ecarterBras( ent ) end
        return
    end

    -- autre modèle : les textures posées sur l'ancien ne correspondent plus
    if ent.pnModele and ent.pnModele ~= ent:GetModel() then ent:SetSubMaterial() end

    local avant, change = ent.pnGroupes, ent:GetModel() ~= ent.pnModele or accessoirePerdu( ent )
    ent.pnTenue = ent.pnTenue or {}

    for nom, n in pairs( groupesActuels( ent ) ) do
        if not avant or avant[nom] ~= n then
            change = true
            ent.pnTenue[nom] = nil
        end
    end

    if change then PNTenues.Appliquer( ent, ent.pnTenue ) end
    if SERVER then ecarterBras( ent ) end
end

-- Un autre addon change une pièce : la forme et sa texture doivent partir ensemble, sinon le tissu
-- s'affiche un instant avec l'image de l'ancien haut (taches blanches). Les originaux sont gardés
-- dans PNTenues pour qu'un rechargement du fichier ne les double pas.
local ENTITE = FindMetaTable( "Entity" )
PNTenues.Origine = PNTenues.Origine or { SetBodygroup = ENTITE.SetBodygroup, SetBodyGroups = ENTITE.SetBodyGroups }

local aRecaler = {}

local function noter( ent )
    -- côté client, seuls les aperçus de menu : les vraies entités sont réglées par le serveur
    if CLIENT and ent:EntIndex() ~= -1 then return end
    if PNTenues.EstTenue( ent ) then aRecaler[ent] = true end
end

function ENTITE:SetBodygroup( groupe, valeur )
    PNTenues.Origine.SetBodygroup( self, groupe, valeur )
    noter( self )
end

function ENTITE:SetBodyGroups( valeurs )
    PNTenues.Origine.SetBodyGroups( self, valeurs )
    noter( self )
end

hook.Add( SERVER and "Think" or "PreRender", "PnTenuesRecaler", function()
    if next( aRecaler ) == nil then return end

    local liste = aRecaler
    aRecaler = {}
    for ent in pairs( liste ) do
        if IsValid( ent ) then recaler( ent ) end
    end
    -- la réadaptation change elle-même des pièces : rien de plus à faire pour celles-là
    aRecaler = {}
end )
if SERVER then
    util.AddNetworkString( "pn_tenue" )

    local function autorise( ply, ent )
        if ent == ply then return true end
        return properties.CanBeTargeted( ent, ply ) and hook.Run( "CanProperty", ply, "bodygroups", ent ) ~= false
    end

    -- peau réglée dans « Modèle du joueur » (menu C)
    local function peauDuMenu( ent )
        return ent:IsPlayer() and ent:GetInfoNum( "cl_playerskin", 0 ) or 0
    end

    net.Receive( "pn_tenue", function( _, ply )
        local ent, cle, n = net.ReadEntity(), net.ReadString(), net.ReadUInt( 6 )
        if ( ply.pnProchain or 0 ) > CurTime() then return end
        ply.pnProchain = CurTime() + 0.1

        if not PNTenues.EstTenue( ent ) or not autorise( ply, ent ) then return end

        ent.pnTenue = ent.pnTenue or {}

        if cle == "visage" then
            local visage = PNTenues.VisagesDe( ent )[n]
            if not ent.ChangerVisage or not visage then return end
            ent:SetSkin( 0 )
            ent.pnTenue.version = nil
            ent:ChangerVisage( visage )
            ent:SetSubMaterial()
            PNTenues.Appliquer( ent, ent.pnTenue )
            return
        end

        for _, rubrique in ipairs( RUBRIQUES ) do
            if rubrique.cle == cle and rubrique.choix[n] and propose( rubrique, rubrique.choix[n], PNTenues.Pack( ent ) ) then
                if rubrique.complete then
                    PNTenues.Habiller( ent, rubrique.choix[n].tenue )
                    return
                end

                ent.pnTenue[cle] = n
                if cle == "version" then
                    if n > ent:SkinCount() then return end
                    ent:SetSkin( n - 1 )
                    ent.pnPeauMenu = peauDuMenu( ent )
                    if ent == ply then PNTenues.Retenir( ply ) end
                    return
                end
                -- les chaussures civiles restent, elles vont avec tous les jeans
                local portees = PNTenues.Rangers[ent.pnTenue.rangers or choixActuel( ent, "rangers", PNTenues.Rangers )]
                if cle == "pantalon" and not portees.pack then
                    ent.pnTenue.rangers = rubrique.choix[n].moto and BOTTES_MOTO or CHAUSSURES
                end
                if cle == "grade" then accorderHaut( ent, ent.pnTenue, n ) end
                if cle == "haut" then
                    ent.pnHautAvant = nil
                    accorderAvecHaut( ent.pnTenue, rubrique.choix[n] )
                end
                PNTenues.Appliquer( ent, ent.pnTenue )
                if ent == ply then PNTenues.Retenir( ply ) end
                return
            end
        end
    end )

    -- Une pièce changée hors de ce menu (Bodygroups du clic droit, sélecteur de modèle, autre outil)
    -- reçoit aussi sa texture : les choix devenus faux sont oubliés, puis la tenue est réadaptée.
    local SURVEILLES = { "player", "pn_policier*", "prop_ragdoll", "prop_physics", "prop_dynamic", "npc_*" }

    timer.Create( "PnTenuesRecaler", 0.3, 0, function()
        for _, classe in ipairs( SURVEILLES ) do
            for _, ent in ipairs( ents.FindByClass( classe ) ) do recaler( ent ) end
        end
    end )

    -- à la réapparition : remet les choix, ou nettoie si le joueur a changé de modèle
    hook.Add( "PlayerSpawn", "PnTenues", function( ply )
        timer.Simple( 0.1, function()
            if not IsValid( ply ) then return end
            local enTenue = PNTenues.EstTenue( ply )
            if not enTenue and not ply.pnTenue then return end

            ply:SetSubMaterial()
            ply.pnTenue = enTenue and ( ply.pnTenue or {} ) or nil
            if not enTenue then return end

            PNTenues.Appliquer( ply, ply.pnTenue )
            -- la version choisie au clic droit reste, sauf si une autre peau a été réglée depuis dans le menu C
            local version = ply.pnTenue.version
            if version and ply.pnPeauMenu == peauDuMenu( ply ) then ply:SetSkin( version - 1 ) end
        end )
    end )

    -- ragdoll sorti du menu Q : textures du haut et du pantalon d'après ses pièces
    hook.Add( "PlayerSpawnedRagdoll", "PnTenues", function( _, _, ent )
        if PNTenues.EstTenue( ent ) then PNTenues.Appliquer( ent, {} ) end
    end )

    return
end

-- le corps d'un joueur mort garde les textures de sa tenue
local DERNIERE_MATIERE = 31

hook.Add( "CreateClientsideRagdoll", "PnTenues", function( ent, corps )
    if not PNTenues.EstTenue( ent ) then return end
    for i = 0, DERNIERE_MATIERE do
        local matiere = ent:GetSubMaterial( i )
        if matiere ~= "" then corps:SetSubMaterial( i, matiere ) end
    end

    for _, accessoire in ipairs( ent:GetChildren() ) do
        if accessoire:GetClass() == "pn_accessoire" then
            local copie = ClientsideModel( accessoire:GetModel() )
            copie:SetParent( corps )
            copie:AddEffects( EF_BONEMERGE )
            for _, groupe in ipairs( accessoire:GetBodyGroups() ) do
                copie:SetBodygroup( groupe.id, accessoire:GetBodygroup( groupe.id ) )
            end
            for i in ipairs( accessoire:GetMaterials() ) do
                copie:SetSubMaterial( i - 1, accessoire:GetSubMaterial( i - 1 ) )
            end
            corps:CallOnRemove( "PnAccessoire" .. accessoire:EntIndex(), function() SafeRemoveEntity( copie ) end )
        end
    end
end )

local function envoyer( ent, cle, n )
    net.Start( "pn_tenue" )
    net.WriteEntity( ent )
    net.WriteString( cle )
    net.WriteUInt( n, 6 )
    net.SendToServer()
end

local function choixPorte( ent, cle )
    return tonumber( string.match( " " .. ent:GetNWString( "pnChoix" ), " " .. cle .. "=(%d+)" ) )
end

local function ajouterChoix( menu, nom, porte, action )
    local ligne = menu:AddOption( nom )
    ligne:SetRadio( true )
    ligne:SetIsCheckable( true )
    ligne:SetChecked( porte )
    ligne.OnChecked = function( _, coche ) if coche then action() end end
end

local function remplirRubrique( menu, ent, rubrique, pack )
    local porte = rubrique.cle == "version" and ent:GetSkin() + 1 or choixPorte( ent, rubrique.cle )
    local sous, ligne = menu:AddSubMenu( rubrique.nom )
    ligne:SetIcon( rubrique.icone )
    local familles = {}

    for n, choix in ipairs( rubrique.choix ) do
        if propose( rubrique, choix, pack ) and ( rubrique.cle ~= "version" or n <= ent:SkinCount() ) then
            local parent = sous
            if choix.famille then
                familles[choix.famille] = familles[choix.famille] or sous:AddSubMenu( choix.famille )
                parent = familles[choix.famille]
            end
            ajouterChoix( parent, choix.nom or choix, n == porte, function() envoyer( ent, rubrique.cle, n ) end )
        end
    end
end

local function remplir( menu, ent )
    local pack = PNTenues.Pack( ent )
    local capuche = PNTenues.Hauts[choixActuel( ent, "haut", PNTenues.Hauts )].capuche

    for _, rubrique in ipairs( RUBRIQUES ) do
        local utile = not rubrique.pack or rubrique.pack == pack
        if capuche and rubrique.cle == "coiffe" then utile = false end
        if utile then remplirRubrique( menu, ent, rubrique, pack ) end
    end

    if not ent.ChangerVisage then return end

    local sous, ligne = menu:AddSubMenu( "Visage" )
    ligne:SetIcon( "icon16/user.png" )
    local modele = string.lower( ent:GetModel() )
    for n, visage in ipairs( PNTenues.VisagesDe( ent ) ) do
        ajouterChoix( sous, "Visage " .. n, visage == modele, function() envoyer( ent, "visage", n ) end )
    end
end

-- « Bodygroups » du menu de base : pour une tenue, il propose directement les vrais choix (couleurs, grades,
-- ceinturons...) au lieu des numéros de pièces. Rien ne change pour les autres modèles.
local function brancherBodygroups()
    local base = properties.List.bodygroups
    if not base then return end

    PNTenues.BodygroupsOrigine = PNTenues.BodygroupsOrigine or { Filter = base.Filter, MenuOpen = base.MenuOpen }
    local origine = PNTenues.BodygroupsOrigine

    base.Filter = function( self, ent, ply )
        if not PNTenues.EstTenue( ent ) then return origine.Filter( self, ent, ply ) end
        return hook.Run( "CanProperty", ply, "bodygroups", ent ) ~= false
    end

    base.MenuOpen = function( self, option, ent, tr )
        if not PNTenues.EstTenue( ent ) then return origine.MenuOpen( self, option, ent, tr ) end
        remplir( option:AddSubMenu(), ent )
    end
end

properties.List.pn_tenue = nil
hook.Add( "InitPostEntity", "PnTenuesBodygroups", brancherBodygroups )
brancherBodygroups()
concommand.Add( "pn_tenue", function( ply )
    if not PNTenues.EstTenue( ply ) then
        chat.AddText( "Choisis d'abord un modèle de joueur « Police Nationale »." )
        return
    end

    local menu = DermaMenu()
    remplir( menu, ply )
    menu:Open( ScrW() / 2, ScrH() / 3 )
    menu:MakePopup()
end )

