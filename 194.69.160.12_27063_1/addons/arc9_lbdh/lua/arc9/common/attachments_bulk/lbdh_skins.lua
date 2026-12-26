-- oink.industries
-- lua source: addons/arc9_lbdh/lua/arc9/common/attachments_bulk/lbdh_skins.lua
-- Skins realistes LBDH v4 (17/09/2026), gagnes dans les caisses LBDH : 4 etats d'usure
-- pour toutes les armes, gravure d'armurier, finitions d'epoque propres a chaque arme (fabricants,
-- bois, bleuissages, phosphatations, peintures), camouflages 3D, et marquages (insignes de division,
-- poincons, numeros de ratelier, encoches : decalques sur l'emplacement MARQUAGE). Textures, modeles et
-- icones dans le pack Workshop ARC9 LBDH (materials/models/weapons/arc9_lbdh/skins/<arme>/,
-- models/weapons/arc9_lbdh/feuillage/, materials/arc9_lbdh/icones/).
-- Un skin remplace des materiaux du modele par leur index (SubMaterial<i>, pose par ARC9 sur la vue
-- et le modele monde) ; un camouflage est un accessoire a modele sur l'emplacement CAMOUFLAGE
-- (ATT.Model : version degagee de la ligne de mire pour la vue a la premiere personne).
-- Verrou, filtre et pose du skin : arc9/common/sh_lbdh_finitions.lua. Fichier GENERE par
-- skins-arc9/integrer3.py : ne pas editer a la main.

local RESERVE = "\n\nÀ gagner dans les caisses (!caisses), arme par arme."

-- Icone : rendu de l'arme en jeu, detoure (PNG 256x256 en puissance de 2, voir gmod-png-mips).
local function Icone(nom)
    if SERVER then return nil end
    return Material("arc9_lbdh/icones/" .. nom .. ".png", "mips smooth")
end

-- Enregistrement stable. Si ce fichier est recharge a chaud (autorefresh en local, ecriture SFTP
-- sur un serveur qui tourne), ARC9.LoadAttachment sans identifiant donne un NOUVEAU numero a chaque
-- accessoire sans recalculer ARC9.Attachments_Bits : au-dela de 2^bits, la pose part sur le reseau
-- avec un numero tronque et le serveur la refuse (vu le 16/09 : 342 accessoires pour 8 bits, la
-- plupart des skins impossibles a poser). On garde le numero deja attribue, et la taille reseau
-- suit le nombre d'accessoires.
local function Charger(att, nom)
    local ancien = ARC9.Attachments[nom]
    ARC9.LoadAttachment(att, nom, ancien and ancien.ID or nil)
    local bits = math.min(math.ceil(math.log(ARC9.Attachments_Count + 1, 2)), 32)
    if bits > ARC9.Attachments_Bits then ARC9.Attachments_Bits = bits end
end

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_etat0")
ATT.Category = "lbdh_skin_k98"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial11 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_e0_metal"
ATT.SubMaterial12 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_e0_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_etat1")
ATT.Category = "lbdh_skin_k98"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial11 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_e1_metal"
ATT.SubMaterial12 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_e1_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_etat3")
ATT.Category = "lbdh_skin_k98"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial11 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_e3_metal"
ATT.SubMaterial12 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_e3_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_etat4")
ATT.Category = "lbdh_skin_k98"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial11 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_e4_metal"
ATT.SubMaterial12 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_e4_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans le métal poli, bois sculpté en relief : arme de présentation offerte à un officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_gravure")
ATT.Category = "lbdh_skin_k98"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/kar98k/metal_grave"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/kar98k/bois_sculpte"
ATT.SubMaterial11 = "models/weapons/arc9_lbdh/skins/kar98k/metal_grave"
ATT.SubMaterial12 = "models/weapons/arc9_lbdh/skins/kar98k/bois_sculpte"
ATT.SubMaterial13 = "models/weapons/arc9_lbdh/skins/kar98k/bois_sculpte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_gravure")

ATT = {}
ATT.PrintName = "Pièce d'apparat"
ATT.CompactName = "Pièce d'apparat"
ATT.Description = "Sortie des ateliers de Suhl pour être offerte, jamais pour la boue : gravée sur toutes ses faces, les rinceaux remplis d'or, la crosse sculptée et frappée d'un médaillon au loup." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_h_apparat")
ATT.Category = "lbdh_skin_k98"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial11 = "models/weapons/arc9_lbdh/skins/kar98k/h_apparat_0"
ATT.SubMaterial12 = "models/weapons/arc9_lbdh/skins/kar98k/h_apparat_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_h_apparat")

ATT = {}
ATT.PrintName = "Trempe des maîtres"
ATT.CompactName = "Trempe des maîtres"
ATT.Description = "Boîtier passé au charbon d'os chez un maître armurier : la trempe y a laissé ses nuages de bleu paon, de paille et de gris-violet. Le canon reste bleui, le bois est une loupe de noyer polie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_h_trempe")
ATT.Category = "lbdh_skin_k98"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial11 = "models/weapons/arc9_lbdh/skins/kar98k/h_trempe_0"
ATT.SubMaterial12 = "models/weapons/arc9_lbdh/skins/kar98k/h_trempe_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_h_trempe")

ATT = {}
ATT.PrintName = "Crosse sculptée"
ATT.CompactName = "Crosse sculptée"
ATT.Description = "Crosse reprise au ciseau par un sculpteur sur bois : un renard cerné d'un médaillon creusé dans le noyer, le champ abaissé autour du sujet." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_h_sculptee")
ATT.Category = "lbdh_skin_k98"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial11 = "models/weapons/arc9_lbdh/skins/kar98k/h_sculptee_0"
ATT.SubMaterial12 = "models/weapons/arc9_lbdh/skins/kar98k/h_sculptee_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_h_sculptee")

ATT = {}
ATT.PrintName = "Chaulage d'hiver"
ATT.CompactName = "Chaulage"
ATT.Description = "Lait de chaux passé au pinceau sur tout le fusil pour l'hiver, usé aux mains et aux arêtes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_chaulage")
ATT.Category = "lbdh_skin_k98"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/kar98k/metal_chaulage"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/kar98k/bois_chaulage"
ATT.SubMaterial11 = "models/weapons/arc9_lbdh/skins/kar98k/metal_chaulage"
ATT.SubMaterial12 = "models/weapons/arc9_lbdh/skins/kar98k/bois_chaulage"
ATT.SubMaterial13 = "models/weapons/arc9_lbdh/skins/kar98k/bois_chaulage"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_chaulage")

ATT = {}
ATT.PrintName = "Crosse en hêtre"
ATT.CompactName = "Hêtre"
ATT.Description = "Crosse en hêtre clair, bois de remplacement du noyer dans les usines Mauser dès 1937." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_f_hetre")
ATT.Category = "lbdh_skin_k98"
ATT.SortOrder = 10
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial11 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_f_k98_hetre_metal"
ATT.SubMaterial12 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_f_k98_hetre_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_f_hetre")

ATT = {}
ATT.PrintName = "Noyer d'avant-guerre"
ATT.CompactName = "Noyer"
ATT.Description = "Crosse en noyer massif et bleuissage profond des premiers Kar98k, de 1935 à 1938." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_f_noyer")
ATT.Category = "lbdh_skin_k98"
ATT.SortOrder = 11
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial11 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_f_k98_noyer_metal"
ATT.SubMaterial12 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_f_k98_noyer_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_f_noyer")

ATT = {}
ATT.PrintName = "Crosse lamellée"
ATT.CompactName = "Lamellée"
ATT.Description = "Crosse en contreplaqué de hêtre (Schichtholz), strates visibles sur les arrondis : le standard à partir de 1940." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_f_lamelle")
ATT.Category = "lbdh_skin_k98"
ATT.SortOrder = 12
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial11 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_f_k98_lamelle_metal"
ATT.SubMaterial12 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_f_k98_lamelle_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_f_lamelle")

ATT = {}
ATT.PrintName = "Bruni à la rouille"
ATT.CompactName = "Bruni"
ATT.Description = "Brunissage à la rouille des arsenaux : acier noir-brun aux reflets chauds." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_f_brunissage")
ATT.Category = "lbdh_skin_k98"
ATT.SortOrder = 13
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial11 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_f_k98_brunissage_metal"
ATT.SubMaterial12 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_f_k98_brunissage_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_f_brunissage")

ATT = {}
ATT.PrintName = "Fin de guerre 1945"
ATT.CompactName = "1945"
ATT.Description = "Arme de 1945 : acier phosphaté grossier, crosse en bois brut à peine huilé." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_f_fin_guerre")
ATT.Category = "lbdh_skin_k98"
ATT.SortOrder = 14
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial11 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_f_k98_fin_guerre_metal"
ATT.SubMaterial12 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_f_k98_fin_guerre_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_f_fin_guerre")

ATT = {}
ATT.PrintName = "Arme de précision"
ATT.CompactName = "Précision"
ATT.Description = "Arme choisie au banc de tir pour les tireurs d'élite : noyer sélectionné, bleuissage soigné." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_f_precision")
ATT.Category = "lbdh_skin_k98"
ATT.SortOrder = 15
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial11 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_f_k98_precision_metal"
ATT.SubMaterial12 = "models/weapons/arc9_lbdh/skins/kar98k/kar98k_worn_f_k98_precision_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_f_precision")

ATT = {}
ATT.PrintName = "Souvenir de Russie"
ATT.CompactName = "Souvenir de Russie"
ATT.Description = "Art de tranchée : un vétéran du front de l'Est a sculpté ses campagnes dans la crosse." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_p_russland")
ATT.Category = "lbdh_skin_k98"
ATT.SortOrder = 16
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial11 = "models/weapons/arc9_lbdh/skins/kar98k/p_russland_0"
ATT.SubMaterial12 = "models/weapons/arc9_lbdh/skins/kar98k/p_russland_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_p_russland")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_etat0")
ATT.Category = "lbdh_skin_springfield"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial7 = "models/weapons/arc9_lbdh/skins/springfield/springfield_worn_e0_metal"
ATT.SubMaterial8 = "models/weapons/arc9_lbdh/skins/springfield/springfield_worn_e0_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_etat1")
ATT.Category = "lbdh_skin_springfield"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial7 = "models/weapons/arc9_lbdh/skins/springfield/springfield_worn_e1_metal"
ATT.SubMaterial8 = "models/weapons/arc9_lbdh/skins/springfield/springfield_worn_e1_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_etat3")
ATT.Category = "lbdh_skin_springfield"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial7 = "models/weapons/arc9_lbdh/skins/springfield/springfield_worn_e3_metal"
ATT.SubMaterial8 = "models/weapons/arc9_lbdh/skins/springfield/springfield_worn_e3_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_etat4")
ATT.Category = "lbdh_skin_springfield"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial7 = "models/weapons/arc9_lbdh/skins/springfield/springfield_worn_e4_metal"
ATT.SubMaterial8 = "models/weapons/arc9_lbdh/skins/springfield/springfield_worn_e4_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans le métal poli, bois sculpté en relief : arme de présentation offerte à un officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_gravure")
ATT.Category = "lbdh_skin_springfield"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/springfield/metal_grave"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/springfield/bois_sculpte"
ATT.SubMaterial7 = "models/weapons/arc9_lbdh/skins/springfield/metal_grave"
ATT.SubMaterial8 = "models/weapons/arc9_lbdh/skins/springfield/bois_sculpte"
ATT.SubMaterial9 = "models/weapons/arc9_lbdh/skins/springfield/bois_sculpte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_gravure")

ATT = {}
ATT.PrintName = "Pièce d'apparat"
ATT.CompactName = "Pièce d'apparat"
ATT.Description = "Fusil de tir de concours devenu cadeau d'adieu : gravure intégrale rehaussée d'or et crosse sculptée au médaillon de l'aigle." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_h_apparat")
ATT.Category = "lbdh_skin_springfield"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial7 = "models/weapons/arc9_lbdh/skins/springfield/h_apparat_0"
ATT.SubMaterial8 = "models/weapons/arc9_lbdh/skins/springfield/h_apparat_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_h_apparat")

ATT = {}
ATT.PrintName = "Trempe des maîtres"
ATT.CompactName = "Trempe des maîtres"
ATT.Description = "Boîtier passé au charbon d'os chez un maître armurier : la trempe y a laissé ses nuages de bleu paon, de paille et de gris-violet. Le canon reste bleui, le bois est une loupe de noyer polie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_h_trempe")
ATT.Category = "lbdh_skin_springfield"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial7 = "models/weapons/arc9_lbdh/skins/springfield/h_trempe_0"
ATT.SubMaterial8 = "models/weapons/arc9_lbdh/skins/springfield/h_trempe_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_h_trempe")

ATT = {}
ATT.PrintName = "Crosse sculptée"
ATT.CompactName = "Crosse sculptée"
ATT.Description = "Crosse reprise au ciseau : une étoile dans une couronne de chêne, creusée en médaillon dans le fût de noyer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_h_sculptee")
ATT.Category = "lbdh_skin_springfield"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial7 = "models/weapons/arc9_lbdh/skins/springfield/h_sculptee_0"
ATT.SubMaterial8 = "models/weapons/arc9_lbdh/skins/springfield/h_sculptee_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_h_sculptee")

ATT = {}
ATT.PrintName = "Bleui d'avant-guerre"
ATT.CompactName = "1930"
ATT.Description = "M1903 de Rock Island bleui noir, noyer huilé, fabrication des années 1930." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_f_bleui_1930")
ATT.Category = "lbdh_skin_springfield"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial7 = "models/weapons/arc9_lbdh/skins/springfield/springfield_worn_f_springfield_bleui_1930_metal"
ATT.SubMaterial8 = "models/weapons/arc9_lbdh/skins/springfield/springfield_worn_f_springfield_bleui_1930_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_f_bleui_1930")

ATT = {}
ATT.PrintName = "M1903A3 Remington"
ATT.CompactName = "Remington"
ATT.Description = "Version de guerre de Remington : pièces embouties parkérisées gris-vert, crosse en bouleau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_f_a3_remington")
ATT.Category = "lbdh_skin_springfield"
ATT.SortOrder = 10
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial7 = "models/weapons/arc9_lbdh/skins/springfield/springfield_worn_f_springfield_a3_remington_metal"
ATT.SubMaterial8 = "models/weapons/arc9_lbdh/skins/springfield/springfield_worn_f_springfield_a3_remington_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_f_a3_remington")

ATT = {}
ATT.PrintName = "Smith-Corona 1943"
ATT.CompactName = "Smith-Corona"
ATT.Description = "Fabriqué par la marque de machines à écrire : parkérisation gris foncé, bouleau teinté rouge." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_f_smith_corona")
ATT.Category = "lbdh_skin_springfield"
ATT.SortOrder = 11
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial7 = "models/weapons/arc9_lbdh/skins/springfield/springfield_worn_f_springfield_smith_corona_metal"
ATT.SubMaterial8 = "models/weapons/arc9_lbdh/skins/springfield/springfield_worn_f_springfield_smith_corona_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_f_smith_corona")

ATT = {}
ATT.PrintName = "M1903A1 des Marines"
ATT.CompactName = "USMC"
ATT.Description = "Arme de tireur d'élite du Corps des Marines : noyer sélectionné, bleuissage soigné." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_f_usmc")
ATT.Category = "lbdh_skin_springfield"
ATT.SortOrder = 12
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial7 = "models/weapons/arc9_lbdh/skins/springfield/springfield_worn_f_springfield_usmc_metal"
ATT.SubMaterial8 = "models/weapons/arc9_lbdh/skins/springfield/springfield_worn_f_springfield_usmc_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_f_usmc")

ATT = {}
ATT.PrintName = "Crosse en bouleau"
ATT.CompactName = "Bouleau"
ATT.Description = "Crosse de remplacement en bouleau pâle." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_f_bouleau")
ATT.Category = "lbdh_skin_springfield"
ATT.SortOrder = 13
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial8 = "models/weapons/arc9_lbdh/skins/springfield/springfield_worn_f_springfield_bouleau_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_f_bouleau")

ATT = {}
ATT.PrintName = "Vétéran de 1918"
ATT.CompactName = "Vétéran de 1918"
ATT.Description = "Springfield de la Grande Guerre ressorti en 1942 : noyer sombre patiné, « ARGONNE 1918 » gravé par son premier propriétaire." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_p_argonne")
ATT.Category = "lbdh_skin_springfield"
ATT.SortOrder = 14
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial7 = "models/weapons/arc9_lbdh/skins/springfield/p_argonne_0"
ATT.SubMaterial8 = "models/weapons/arc9_lbdh/skins/springfield/p_argonne_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_p_argonne")

ATT = {}
ATT.PrintName = "Coussinet de tireur"
ATT.CompactName = "Coussinet de tireur"
ATT.Description = "Tireur d'élite : coussinet de joue en cuir lacé sur la crosse (comme sur les M1903A4 et M1C)." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_p_cuir")
ATT.Category = "lbdh_skin_springfield"
ATT.SortOrder = 15
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial7 = "models/weapons/arc9_lbdh/skins/springfield/p_cuir_0"
ATT.SubMaterial8 = "models/weapons/arc9_lbdh/skins/springfield/p_cuir_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_p_cuir")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_etat0")
ATT.Category = "lbdh_skin_garand"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial9 = "models/weapons/arc9_lbdh/skins/garand/garand_worn_e0_metal"
ATT.SubMaterial10 = "models/weapons/arc9_lbdh/skins/garand/garand_worn_e0_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_etat1")
ATT.Category = "lbdh_skin_garand"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial9 = "models/weapons/arc9_lbdh/skins/garand/garand_worn_e1_metal"
ATT.SubMaterial10 = "models/weapons/arc9_lbdh/skins/garand/garand_worn_e1_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_etat3")
ATT.Category = "lbdh_skin_garand"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial9 = "models/weapons/arc9_lbdh/skins/garand/garand_worn_e3_metal"
ATT.SubMaterial10 = "models/weapons/arc9_lbdh/skins/garand/garand_worn_e3_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_etat4")
ATT.Category = "lbdh_skin_garand"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial9 = "models/weapons/arc9_lbdh/skins/garand/garand_worn_e4_metal"
ATT.SubMaterial10 = "models/weapons/arc9_lbdh/skins/garand/garand_worn_e4_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans le métal poli, bois sculpté en relief : arme de présentation offerte à un officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_gravure")
ATT.Category = "lbdh_skin_garand"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/garand/metal_grave"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/garand/bois_sculpte"
ATT.SubMaterial9 = "models/weapons/arc9_lbdh/skins/garand/metal_grave"
ATT.SubMaterial10 = "models/weapons/arc9_lbdh/skins/garand/bois_sculpte"
ATT.SubMaterial11 = "models/weapons/arc9_lbdh/skins/garand/bois_sculpte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_gravure")

ATT = {}
ATT.PrintName = "Pièce d'apparat"
ATT.CompactName = "Pièce d'apparat"
ATT.Description = "Offert par l'arsenal pour un anniversaire de régiment : boîtier gravé partout, filets d'or, crosse sculptée et médaillon à l'aigle." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_h_apparat")
ATT.Category = "lbdh_skin_garand"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial9 = "models/weapons/arc9_lbdh/skins/garand/h_apparat_0"
ATT.SubMaterial10 = "models/weapons/arc9_lbdh/skins/garand/h_apparat_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_h_apparat")

ATT = {}
ATT.PrintName = "Trempe des maîtres"
ATT.CompactName = "Trempe des maîtres"
ATT.Description = "Boîtier passé au charbon d'os chez un maître armurier : la trempe y a laissé ses nuages de bleu paon, de paille et de gris-violet. Le canon reste bleui, le bois est une loupe de noyer polie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_h_trempe")
ATT.Category = "lbdh_skin_garand"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial9 = "models/weapons/arc9_lbdh/skins/garand/h_trempe_0"
ATT.SubMaterial10 = "models/weapons/arc9_lbdh/skins/garand/h_trempe_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_h_trempe")

ATT = {}
ATT.PrintName = "Crosse sculptée"
ATT.CompactName = "Crosse sculptée"
ATT.Description = "Crosse reprise au ciseau : une étoile dans une couronne de chêne, creusée en médaillon dans le fût de noyer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_h_sculptee")
ATT.Category = "lbdh_skin_garand"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial9 = "models/weapons/arc9_lbdh/skins/garand/h_sculptee_0"
ATT.SubMaterial10 = "models/weapons/arc9_lbdh/skins/garand/h_sculptee_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_h_sculptee")

ATT = {}
ATT.PrintName = "Springfield Armory 1944"
ATT.CompactName = "SA 1944"
ATT.Description = "Parkérisation gris-vert et crosse en noyer de l'arsenal de Springfield, 1944." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_f_springfield44")
ATT.Category = "lbdh_skin_garand"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial9 = "models/weapons/arc9_lbdh/skins/garand/garand_worn_f_garand_springfield44_metal"
ATT.SubMaterial10 = "models/weapons/arc9_lbdh/skins/garand/garand_worn_f_garand_springfield44_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_f_springfield44")

ATT = {}
ATT.PrintName = "Winchester"
ATT.CompactName = "Winchester"
ATT.Description = "Garand de Winchester : parkérisation aux reflets prune, noyer rougeâtre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_f_winchester")
ATT.Category = "lbdh_skin_garand"
ATT.SortOrder = 10
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial9 = "models/weapons/arc9_lbdh/skins/garand/garand_worn_f_garand_winchester_metal"
ATT.SubMaterial10 = "models/weapons/arc9_lbdh/skins/garand/garand_worn_f_garand_winchester_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_f_winchester")

ATT = {}
ATT.PrintName = "Reconditionné arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Revenu d'arsenal : parkérisation noire refaite, crosse neuve huilée." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_f_reconditionne")
ATT.Category = "lbdh_skin_garand"
ATT.SortOrder = 11
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial9 = "models/weapons/arc9_lbdh/skins/garand/garand_worn_f_garand_reconditionne_metal"
ATT.SubMaterial10 = "models/weapons/arc9_lbdh/skins/garand/garand_worn_f_garand_reconditionne_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_f_reconditionne")

ATT = {}
ATT.PrintName = "Crosse en bouleau"
ATT.CompactName = "Bouleau"
ATT.Description = "Crosse de remplacement en bouleau pâle, montée au front sans teinte." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_f_bouleau")
ATT.Category = "lbdh_skin_garand"
ATT.SortOrder = 12
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial10 = "models/weapons/arc9_lbdh/skins/garand/garand_worn_f_garand_bouleau_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_f_bouleau")

ATT = {}
ATT.PrintName = "Huile de lin"
ATT.CompactName = "Lin"
ATT.Description = "Crosse fraîchement passée à l'huile de lin, rouge et luisante, parkérisation neuve." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_f_huile_lin")
ATT.Category = "lbdh_skin_garand"
ATT.SortOrder = 13
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial9 = "models/weapons/arc9_lbdh/skins/garand/garand_worn_f_garand_huile_lin_metal"
ATT.SubMaterial10 = "models/weapons/arc9_lbdh/skins/garand/garand_worn_f_garand_huile_lin_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_f_huile_lin")

ATT = {}
ATT.PrintName = "D'Omaha à Saint-Lô"
ATT.CompactName = "D'Omaha à Saint-Lô"
ATT.Description = "Crosse sculptée de la route de la 29e division : Omaha, Isigny, Saint-Lô." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_p_omaha_stlo")
ATT.Category = "lbdh_skin_garand"
ATT.SortOrder = 14
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial9 = "models/weapons/arc9_lbdh/skins/garand/p_omaha_stlo_0"
ATT.SubMaterial10 = "models/weapons/arc9_lbdh/skins/garand/p_omaha_stlo_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_p_omaha_stlo")

ATT = {}
ATT.PrintName = "Rafistolé au front"
ATT.CompactName = "Rafistolé au front"
ATT.Description = "Crosse fendue réparée : morceau de bois neuf, fil de fer et chatterton." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_p_rafistole")
ATT.Category = "lbdh_skin_garand"
ATT.SortOrder = 15
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 1
ATT.LBDH_SkinPeint = 1
ATT.SubMaterial9 = "models/weapons/arc9_lbdh/skins/garand/p_rafistole_0"
ATT.SubMaterial10 = "models/weapons/arc9_lbdh/skins/garand/p_rafistole_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_p_rafistole")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_etat0")
ATT.Category = "lbdh_skin_g43"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g43/g43_worn_e0_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g43/g43_worn_e0_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_etat1")
ATT.Category = "lbdh_skin_g43"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g43/g43_worn_e1_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g43/g43_worn_e1_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_etat3")
ATT.Category = "lbdh_skin_g43"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g43/g43_worn_e3_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g43/g43_worn_e3_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_etat4")
ATT.Category = "lbdh_skin_g43"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g43/g43_worn_e4_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g43/g43_worn_e4_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans le métal poli, bois sculpté en relief : arme de présentation offerte à un officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_gravure")
ATT.Category = "lbdh_skin_g43"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g43/metal_grave"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g43/bois_sculpte"
ATT.SubMaterial7 = "models/weapons/arc9_lbdh/skins/g43/bois_sculpte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_gravure")

ATT = {}
ATT.PrintName = "Trempe des maîtres"
ATT.CompactName = "Trempe des maîtres"
ATT.Description = "Boîtier passé au charbon d'os chez un maître armurier : la trempe y a laissé ses nuages de bleu paon, de paille et de gris-violet. Le canon reste bleui, le bois est une loupe de noyer polie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_h_trempe")
ATT.Category = "lbdh_skin_g43"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g43/h_trempe_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g43/h_trempe_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_h_trempe")

ATT = {}
ATT.PrintName = "Crosse sculptée"
ATT.CompactName = "Crosse sculptée"
ATT.Description = "Crosse reprise au ciseau par un sculpteur sur bois : un renard cerné d'un médaillon creusé dans le noyer, le champ abaissé autour du sujet." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_h_sculptee")
ATT.Category = "lbdh_skin_g43"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g43/h_sculptee_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g43/h_sculptee_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_h_sculptee")

ATT = {}
ATT.PrintName = "Walther ac 44"
ATT.CompactName = "ac 44"
ATT.Description = "Production Walther de 1944 : acier phosphaté gris, garde-main en hêtre lamellé." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_f_walther_ac44")
ATT.Category = "lbdh_skin_g43"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g43/g43_worn_f_g43_walther_ac44_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g43/g43_worn_f_g43_walther_ac44_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_f_walther_ac44")

ATT = {}
ATT.PrintName = "Bleui de 1943"
ATT.CompactName = "Bleui"
ATT.Description = "Premières séries bleuies, crosse en hêtre huilé." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_f_bleui_1943")
ATT.Category = "lbdh_skin_g43"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g43/g43_worn_f_g43_bleui_1943_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g43/g43_worn_f_g43_bleui_1943_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_f_bleui_1943")

ATT = {}
ATT.PrintName = "Berlin-Lübecker duv"
ATT.CompactName = "duv"
ATT.Description = "Série de Lübeck : phosphatation vert-gris, crosse en noyer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_f_duv")
ATT.Category = "lbdh_skin_g43"
ATT.SortOrder = 10
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g43/g43_worn_f_g43_duv_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g43/g43_worn_f_g43_duv_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_f_duv")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g41_etat0")
ATT.Category = "lbdh_skin_g41"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g41/gewehr_41_e0_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g41/gewehr_41_ammo_e0_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g41_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g41_etat1")
ATT.Category = "lbdh_skin_g41"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g41/gewehr_41_e1_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g41/gewehr_41_ammo_e1_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g41_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g41_etat3")
ATT.Category = "lbdh_skin_g41"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g41/gewehr_41_e3_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g41/gewehr_41_ammo_e3_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g41_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g41_etat4")
ATT.Category = "lbdh_skin_g41"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g41/gewehr_41_e4_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g41/gewehr_41_ammo_e4_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g41_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans le métal poli, bois sculpté en relief : arme de présentation offerte à un officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g41_gravure")
ATT.Category = "lbdh_skin_g41"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g41/gewehr_41_grave_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g41_gravure")

ATT = {}
ATT.PrintName = "Walther G 41(W)"
ATT.CompactName = "Walther"
ATT.Description = "Série Walther de 1942 : bleuissage profond, crosse en noyer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g41_f_walther")
ATT.Category = "lbdh_skin_g41"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g41/gewehr_41_f_g41_walther_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g41/gewehr_41_ammo_f_g41_walther_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g41_f_walther")

ATT = {}
ATT.PrintName = "Mauser G 41(M)"
ATT.CompactName = "Mauser"
ATT.Description = "Rare G 41 de Mauser, à peine 6 700 exemplaires en 1941 : bleuissage brillant, crosse en hêtre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g41_f_mauser")
ATT.Category = "lbdh_skin_g41"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g41/gewehr_41_f_g41_mauser_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g41/gewehr_41_ammo_f_g41_mauser_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g41_f_mauser")

ATT = {}
ATT.PrintName = "Phosphaté de campagne"
ATT.CompactName = "Phosphaté"
ATT.Description = "Revenu du front de l'Est : acier phosphaté gris, crosse en hêtre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g41_f_phosphate")
ATT.Category = "lbdh_skin_g41"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g41/gewehr_41_f_g41_phosphate_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g41/gewehr_41_ammo_f_g41_phosphate_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g41_f_phosphate")

ATT = {}
ATT.PrintName = "Rafistolé au fil de fer"
ATT.CompactName = "Rafistolé au fil de f…"
ATT.Description = "Crosse fendue tenue par du fil de fer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g41_p_rafistole")
ATT.Category = "lbdh_skin_g41"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/g41/p_rafistole_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/g41/p_rafistole_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g41_p_rafistole")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_etat0")
ATT.Category = "lbdh_skin_m1a1"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1a1/m1a1_e0_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1a1/m1a1_e0_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_etat1")
ATT.Category = "lbdh_skin_m1a1"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1a1/m1a1_e1_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1a1/m1a1_e1_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_etat3")
ATT.Category = "lbdh_skin_m1a1"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1a1/m1a1_e3_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1a1/m1a1_e3_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_etat4")
ATT.Category = "lbdh_skin_m1a1"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1a1/m1a1_e4_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1a1/m1a1_e4_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans le métal poli, bois sculpté en relief : arme de présentation offerte à un officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_gravure")
ATT.Category = "lbdh_skin_m1a1"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1a1/metal_grave"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1a1/bois_sculpte"
ATT.SubMaterial5 = "models/weapons/arc9_lbdh/skins/m1a1/bois_sculpte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_gravure")

ATT = {}
ATT.PrintName = "Trempe des maîtres"
ATT.CompactName = "Trempe des maîtres"
ATT.Description = "Boîtier passé au charbon d'os chez un maître armurier : la trempe y a laissé ses nuages de bleu paon, de paille et de gris-violet. Le canon reste bleui, le bois est une loupe de noyer polie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_h_trempe")
ATT.Category = "lbdh_skin_m1a1"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1a1/h_trempe_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1a1/h_trempe_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_h_trempe")

ATT = {}
ATT.PrintName = "Inland 1943"
ATT.CompactName = "Inland"
ATT.Description = "Carabine d'Inland (General Motors) : parkérisation grise, crosse en noyer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_f_inland")
ATT.Category = "lbdh_skin_m1a1"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1a1/m1a1_f_m1a1_inland_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1a1/m1a1_f_m1a1_inland_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_f_inland")

ATT = {}
ATT.PrintName = "Rock-Ola"
ATT.CompactName = "Rock-Ola"
ATT.Description = "Carabine du fabricant de juke-box Rock-Ola : parkérisation gris-vert, bouleau teinté rouge." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_f_rockola")
ATT.Category = "lbdh_skin_m1a1"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1a1/m1a1_f_m1a1_rockola_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1a1/m1a1_f_m1a1_rockola_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_f_rockola")

ATT = {}
ATT.PrintName = "Underwood"
ATT.CompactName = "Underwood"
ATT.Description = "Underwood Elliott Fisher, fabricant de machines à écrire : parkérisation grise, crosse en bouleau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_f_underwood")
ATT.Category = "lbdh_skin_m1a1"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1a1/m1a1_f_m1a1_underwood_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1a1/m1a1_f_m1a1_underwood_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_f_underwood")

ATT = {}
ATT.PrintName = "Reconditionné arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Carabine repassée en arsenal : parkérisation noire, crosse remplacée." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_f_reconditionne")
ATT.Category = "lbdh_skin_m1a1"
ATT.SortOrder = 10
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1a1/m1a1_f_m1a1_reconditionne_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1a1/m1a1_f_m1a1_reconditionne_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_f_reconditionne")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_etat0")
ATT.Category = "lbdh_skin_stg44"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/stg44/stg_e0_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/stg44/stg_e0_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_etat1")
ATT.Category = "lbdh_skin_stg44"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/stg44/stg_e1_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/stg44/stg_e1_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_etat3")
ATT.Category = "lbdh_skin_stg44"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/stg44/stg_e3_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/stg44/stg_e3_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_etat4")
ATT.Category = "lbdh_skin_stg44"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/stg44/stg_e4_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/stg44/stg_e4_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans le métal poli, bois sculpté en relief : arme de présentation offerte à un officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_gravure")
ATT.Category = "lbdh_skin_stg44"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/stg44/metal_grave"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/stg44/bois_sculpte"
ATT.SubMaterial6 = "models/weapons/arc9_lbdh/skins/stg44/bois_sculpte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_gravure")

ATT = {}
ATT.PrintName = "Pièce d'apparat"
ATT.CompactName = "Pièce d'apparat"
ATT.Description = "La première de série, gardée par l'ingénieur en chef : boîtier entièrement gravé, or dans les rinceaux, crosse sculptée au médaillon du loup." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_h_apparat")
ATT.Category = "lbdh_skin_stg44"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/stg44/h_apparat_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/stg44/h_apparat_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_h_apparat")

ATT = {}
ATT.PrintName = "Crosse sculptée"
ATT.CompactName = "Crosse sculptée"
ATT.Description = "Crosse reprise au ciseau par un sculpteur sur bois : un renard cerné d'un médaillon creusé dans le noyer, le champ abaissé autour du sujet." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_h_sculptee")
ATT.Category = "lbdh_skin_stg44"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/stg44/h_sculptee_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/stg44/h_sculptee_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_h_sculptee")

ATT = {}
ATT.PrintName = "Phosphaté vert-gris"
ATT.CompactName = "Vert-gris"
ATT.Description = "Tôle phosphatée vert-gris de 1944, mate et grenue." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_vertgris")
ATT.Category = "lbdh_skin_stg44"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/stg44/metal_phosphate"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_vertgris")

ATT = {}
ATT.PrintName = "MP 43/1 de 1943"
ATT.CompactName = "MP 43"
ATT.Description = "Présérie de 1943 : tôles bleuies noir satiné, crosse en noyer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_f_mp43")
ATT.Category = "lbdh_skin_stg44"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/stg44/stg_f_stg44_mp43_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/stg44/stg_f_stg44_mp43_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_f_mp43")

ATT = {}
ATT.PrintName = "Phosphaté gris"
ATT.CompactName = "Phosphaté"
ATT.Description = "Tôles phosphatées gris clair de la production de 1944." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_f_phosphate")
ATT.Category = "lbdh_skin_stg44"
ATT.SortOrder = 10
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/stg44/stg_f_stg44_phosphate_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_f_phosphate")

ATT = {}
ATT.PrintName = "Crosse en hêtre"
ATT.CompactName = "Hêtre"
ATT.Description = "Crosse de série en hêtre clair." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_f_hetre")
ATT.Category = "lbdh_skin_stg44"
ATT.SortOrder = 11
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/stg44/stg_f_stg44_hetre_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_f_hetre")

ATT = {}
ATT.PrintName = "Haenel 1945"
ATT.CompactName = "Haenel"
ATT.Description = "Dernières séries C.G. Haenel de Suhl : phosphatation brute, crosse en bois brut." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_f_haenel")
ATT.Category = "lbdh_skin_stg44"
ATT.SortOrder = 12
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/stg44/stg_f_stg44_haenel_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/stg44/stg_f_stg44_haenel_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_f_haenel")

ATT = {}
ATT.PrintName = "Prise de Falaise"
ATT.CompactName = "Prise de Falaise"
ATT.Description = "Ramené de la poche de Falaise (août 1944) par un Canadien." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_p_falaise")
ATT.Category = "lbdh_skin_stg44"
ATT.SortOrder = 13
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/stg44/p_falaise_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/stg44/p_falaise_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_p_falaise")

ATT = {}
ATT.PrintName = "Rafistolé"
ATT.CompactName = "Rafistolé"
ATT.Description = "Crosse recollée, bois neuf et chatterton." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_p_rafistole")
ATT.Category = "lbdh_skin_stg44"
ATT.SortOrder = 14
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/stg44/p_rafistole_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/stg44/p_rafistole_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_p_rafistole")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mkb42w_etat0")
ATT.Category = "lbdh_skin_mkb42w"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mkb42w/mkb42_w_main_e0_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mkb42w/mkb_42_w_ammo_e0_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mkb42w_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mkb42w_etat1")
ATT.Category = "lbdh_skin_mkb42w"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mkb42w/mkb42_w_main_e1_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mkb42w/mkb_42_w_ammo_e1_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mkb42w_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mkb42w_etat3")
ATT.Category = "lbdh_skin_mkb42w"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mkb42w/mkb42_w_main_e3_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mkb42w/mkb_42_w_ammo_e3_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mkb42w_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mkb42w_etat4")
ATT.Category = "lbdh_skin_mkb42w"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mkb42w/mkb42_w_main_e4_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mkb42w/mkb_42_w_ammo_e4_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mkb42w_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans le métal poli, bois sculpté en relief : arme de présentation offerte à un officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mkb42w_gravure")
ATT.Category = "lbdh_skin_mkb42w"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mkb42w/mkb42_w_main_grave_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mkb42w_gravure")

ATT = {}
ATT.PrintName = "Crosse sculptée"
ATT.CompactName = "Crosse sculptée"
ATT.Description = "Crosse reprise au ciseau par un sculpteur sur bois : un renard cerné d'un médaillon creusé dans le noyer, le champ abaissé autour du sujet." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mkb42w_h_sculptee")
ATT.Category = "lbdh_skin_mkb42w"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mkb42w/h_sculptee_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mkb42w/h_sculptee_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mkb42w_h_sculptee")

ATT = {}
ATT.PrintName = "Walther 1942"
ATT.CompactName = "Walther"
ATT.Description = "MKb 42(W) de l'essai sur le front de l'Est : bleuissage profond, crosse en noyer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mkb42w_f_walther")
ATT.Category = "lbdh_skin_mkb42w"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mkb42w/mkb42_w_main_f_mkb42w_walther_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mkb42w/mkb_42_w_ammo_f_mkb42w_walther_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mkb42w_f_walther")

ATT = {}
ATT.PrintName = "Phosphaté de campagne"
ATT.CompactName = "Phosphaté"
ATT.Description = "Tôles phosphatées grises, crosse en hêtre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mkb42w_f_phosphate")
ATT.Category = "lbdh_skin_mkb42w"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mkb42w/mkb42_w_main_f_mkb42w_phosphate_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mkb42w/mkb_42_w_ammo_f_mkb42w_phosphate_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mkb42w_f_phosphate")

ATT = {}
ATT.PrintName = "Usé à Kholm"
ATT.CompactName = "Kholm"
ATT.Description = "Arme revenue de la poche de Kholm : phosphatation terne, bois délavé." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mkb42w_f_brut")
ATT.Category = "lbdh_skin_mkb42w"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mkb42w/mkb42_w_main_f_mkb42w_brut_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mkb42w/mkb_42_w_ammo_f_mkb42w_brut_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mkb42w_f_brut")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_etat0")
ATT.Category = "lbdh_skin_ithaca"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_e0_bois"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_e0_metal"
ATT.SubMaterial4 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_addons_e0_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_etat1")
ATT.Category = "lbdh_skin_ithaca"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_e1_bois"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_e1_metal"
ATT.SubMaterial4 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_addons_e1_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_etat3")
ATT.Category = "lbdh_skin_ithaca"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_e3_bois"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_e3_metal"
ATT.SubMaterial4 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_addons_e3_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_etat4")
ATT.Category = "lbdh_skin_ithaca"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_e4_bois"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_e4_metal"
ATT.SubMaterial4 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_addons_e4_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans le métal poli, bois sculpté en relief : arme de présentation offerte à un officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_gravure")
ATT.Category = "lbdh_skin_ithaca"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_grave_bois"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_grave_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_gravure")

ATT = {}
ATT.PrintName = "Trempe des maîtres"
ATT.CompactName = "Trempe des maîtres"
ATT.Description = "Boîtier passé au charbon d'os chez un maître armurier : la trempe y a laissé ses nuages de bleu paon, de paille et de gris-violet. Le canon reste bleui, le bois est une loupe de noyer polie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_h_trempe")
ATT.Category = "lbdh_skin_ithaca"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ithaca/h_trempe_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/ithaca/h_trempe_1"
ATT.SubMaterial4 = "models/weapons/arc9_lbdh/skins/ithaca/h_trempe_4"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_h_trempe")

ATT = {}
ATT.PrintName = "Trench gun des Marines"
ATT.CompactName = "USMC"
ATT.Description = "Fusil de tranchée du Corps des Marines : parkérisation noire, noyer huilé." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_f_trench_usmc")
ATT.Category = "lbdh_skin_ithaca"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_f_ithaca_trench_usmc_bois"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_f_ithaca_trench_usmc_metal"
ATT.SubMaterial4 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_addons_f_ithaca_trench_usmc_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_f_trench_usmc")

ATT = {}
ATT.PrintName = "Modèle 37 commercial"
ATT.CompactName = "Commercial"
ATT.Description = "Fusil de chasse civil réquisitionné : bleuissage brillant, noyer verni." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_f_commercial")
ATT.Category = "lbdh_skin_ithaca"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_f_ithaca_commercial_bois"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_f_ithaca_commercial_metal"
ATT.SubMaterial4 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_addons_f_ithaca_commercial_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_f_commercial")

ATT = {}
ATT.PrintName = "US Navy 1943"
ATT.CompactName = "Navy"
ATT.Description = "Arme de garde de l'US Navy : parkérisation grise, crosse en bouleau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_f_navy")
ATT.Category = "lbdh_skin_ithaca"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_f_ithaca_navy_bois"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_f_ithaca_navy_metal"
ATT.SubMaterial4 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_addons_f_ithaca_navy_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_f_navy")

ATT = {}
ATT.PrintName = "Garde de dépôt"
ATT.CompactName = "Dépôt"
ATT.Description = "Fusil de garde de dépôt : parkérisation passée, bois terni." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_f_use")
ATT.Category = "lbdh_skin_ithaca"
ATT.SortOrder = 10
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_f_ithaca_use_bois"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_f_ithaca_use_metal"
ATT.SubMaterial4 = "models/weapons/arc9_lbdh/skins/ithaca/ithaca_addons_f_ithaca_use_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_f_use")

ATT = {}
ATT.PrintName = "Military Police"
ATT.CompactName = "Military Police"
ATT.Description = "Fusil à pompe de la police militaire : « MP » au pochoir blanc." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_p_mp")
ATT.Category = "lbdh_skin_ithaca"
ATT.SortOrder = 11
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ithaca/p_mp_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/ithaca/p_mp_1"
ATT.SubMaterial4 = "models/weapons/arc9_lbdh/skins/ithaca/p_mp_4"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_p_mp")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_etat0")
ATT.Category = "lbdh_skin_thompson"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/thompson_m1a1_e0_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/thompson_m1a1_e0_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_etat1")
ATT.Category = "lbdh_skin_thompson"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/thompson_m1a1_e1_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/thompson_m1a1_e1_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_etat3")
ATT.Category = "lbdh_skin_thompson"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/thompson_m1a1_e3_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/thompson_m1a1_e3_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_etat4")
ATT.Category = "lbdh_skin_thompson"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/thompson_m1a1_e4_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/thompson_m1a1_e4_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans le métal poli, bois sculpté en relief : arme de présentation offerte à un officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_gravure")
ATT.Category = "lbdh_skin_thompson"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/metal_grave"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/bois_sculpte"
ATT.SubMaterial4 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/bois_sculpte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_gravure")

ATT = {}
ATT.PrintName = "Pièce d'apparat"
ATT.CompactName = "Pièce d'apparat"
ATT.Description = "Montée pour une remise de décoration : boîtier gravé d'un bout à l'autre, or dans les sillons, crosse sculptée et aigle en médaillon." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_h_apparat")
ATT.Category = "lbdh_skin_thompson"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/h_apparat_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/h_apparat_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_h_apparat")

ATT = {}
ATT.PrintName = "Crosse sculptée"
ATT.CompactName = "Crosse sculptée"
ATT.Description = "Crosse reprise au ciseau : une étoile dans une couronne de chêne, creusée en médaillon dans le fût de noyer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_h_sculptee")
ATT.Category = "lbdh_skin_thompson"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/h_sculptee_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/h_sculptee_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_h_sculptee")

ATT = {}
ATT.PrintName = "Savage Arms"
ATT.CompactName = "Savage"
ATT.Description = "M1A1 de Savage Arms : parkérisation grise, noyer rougeâtre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_f_savage")
ATT.Category = "lbdh_skin_thompson"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/thompson_m1a1_f_thompson_savage_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/thompson_m1a1_f_thompson_savage_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_f_savage")

ATT = {}
ATT.PrintName = "Auto-Ordnance Bridgeport"
ATT.CompactName = "Bridgeport"
ATT.Description = "Arme d'Auto-Ordnance à Bridgeport : parkérisation noire, noyer sombre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_f_auto_ordnance")
ATT.Category = "lbdh_skin_thompson"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/thompson_m1a1_f_thompson_auto_ordnance_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/thompson_m1a1_f_thompson_auto_ordnance_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_f_auto_ordnance")

ATT = {}
ATT.PrintName = "Crosse en bouleau"
ATT.CompactName = "Bouleau"
ATT.Description = "Crosse et poignée de remplacement en bouleau pâle." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_f_bouleau")
ATT.Category = "lbdh_skin_thompson"
ATT.SortOrder = 10
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/thompson_m1a1_f_thompson_bouleau_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_f_bouleau")

ATT = {}
ATT.PrintName = "Chatterton et fil de fer"
ATT.CompactName = "Chatterton et fil de…"
ATT.Description = "Réparé au front, crosse enroulée de chatterton." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_p_chatterton")
ATT.Category = "lbdh_skin_thompson"
ATT.SortOrder = 11
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/p_chatterton_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson_m1a1/p_chatterton_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_p_chatterton")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_etat0")
ATT.Category = "lbdh_skin_tommy"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson/thompson_e0_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson/thompson_e0_bois"
ATT.SubMaterial2 = "models/weapons/arc9_lbdh/skins/thompson/thompson_drum_e0_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_etat1")
ATT.Category = "lbdh_skin_tommy"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson/thompson_e1_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson/thompson_e1_bois"
ATT.SubMaterial2 = "models/weapons/arc9_lbdh/skins/thompson/thompson_drum_e1_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_etat3")
ATT.Category = "lbdh_skin_tommy"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson/thompson_e3_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson/thompson_e3_bois"
ATT.SubMaterial2 = "models/weapons/arc9_lbdh/skins/thompson/thompson_drum_e3_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_etat4")
ATT.Category = "lbdh_skin_tommy"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson/thompson_e4_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson/thompson_e4_bois"
ATT.SubMaterial2 = "models/weapons/arc9_lbdh/skins/thompson/thompson_drum_e4_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans le métal poli, bois sculpté en relief : arme de présentation offerte à un officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_gravure")
ATT.Category = "lbdh_skin_tommy"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson/thompson_grave_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson/thompson_grave_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_gravure")

ATT = {}
ATT.PrintName = "Trempe des maîtres"
ATT.CompactName = "Trempe des maîtres"
ATT.Description = "Boîtier passé au charbon d'os chez un maître armurier : la trempe y a laissé ses nuages de bleu paon, de paille et de gris-violet. Le canon reste bleui, le bois est une loupe de noyer polie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_h_trempe")
ATT.Category = "lbdh_skin_tommy"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson/h_trempe_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson/h_trempe_1"
ATT.SubMaterial2 = "models/weapons/arc9_lbdh/skins/thompson/h_trempe_2"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_h_trempe")

ATT = {}
ATT.PrintName = "Colt 1921 bleui"
ATT.CompactName = "Colt 1921"
ATT.Description = "Premières Thompson assemblées par Colt en 1921 : bleuissage profond, noyer verni." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_f_colt_1921")
ATT.Category = "lbdh_skin_tommy"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson/thompson_f_tommy_colt_1921_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson/thompson_f_tommy_colt_1921_bois"
ATT.SubMaterial2 = "models/weapons/arc9_lbdh/skins/thompson/thompson_drum_f_tommy_colt_1921_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_f_colt_1921")

ATT = {}
ATT.PrintName = "M1928A1 Savage"
ATT.CompactName = "Savage"
ATT.Description = "M1928A1 de Savage Arms : parkérisation grise, crosse en noyer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_f_savage_1928")
ATT.Category = "lbdh_skin_tommy"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson/thompson_f_tommy_savage_1928_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson/thompson_f_tommy_savage_1928_bois"
ATT.SubMaterial2 = "models/weapons/arc9_lbdh/skins/thompson/thompson_drum_f_tommy_savage_1928_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_f_savage_1928")

ATT = {}
ATT.PrintName = "Modèle Navy 1928"
ATT.CompactName = "Navy"
ATT.Description = "Thompson de l'US Navy : bleuissage satiné, noyer huilé." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_f_navy_1928")
ATT.Category = "lbdh_skin_tommy"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/thompson/thompson_f_tommy_navy_1928_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson/thompson_f_tommy_navy_1928_bois"
ATT.SubMaterial2 = "models/weapons/arc9_lbdh/skins/thompson/thompson_drum_f_tommy_navy_1928_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_f_navy_1928")

ATT = {}
ATT.PrintName = "Crosse en bouleau"
ATT.CompactName = "Bouleau"
ATT.Description = "Crosse et poignées de remplacement en bouleau pâle." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_f_bouleau")
ATT.Category = "lbdh_skin_tommy"
ATT.SortOrder = 10
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/thompson/thompson_f_tommy_bouleau_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_f_bouleau")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp40_etat0")
ATT.Category = "lbdh_skin_mp40"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp40/mp40_e0_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mp40/mp40_e0_bakelite"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp40_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp40_etat1")
ATT.Category = "lbdh_skin_mp40"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp40/mp40_e1_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mp40/mp40_e1_bakelite"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp40_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp40_etat3")
ATT.Category = "lbdh_skin_mp40"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp40/mp40_e3_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mp40/mp40_e3_bakelite"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp40_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp40_etat4")
ATT.Category = "lbdh_skin_mp40"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp40/mp40_e4_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mp40/mp40_e4_bakelite"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp40_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans l'acier poli : arme de présentation d'officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp40_gravure")
ATT.Category = "lbdh_skin_mp40"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp40/metal_grave"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp40_gravure")

ATT = {}
ATT.PrintName = "Pièce d'apparat"
ATT.CompactName = "Pièce d'apparat"
ATT.Description = "Pièce de présentation montée à la main : tôle gravée sur toute sa longueur, filets d'or et poignée ivoirine — une arme qu'on pose sur un bureau, pas dans un half-track." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp40_h_apparat")
ATT.Category = "lbdh_skin_mp40"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp40/h_apparat_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mp40/h_apparat_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp40_h_apparat")

ATT = {}
ATT.PrintName = "Chaulage d'hiver"
ATT.CompactName = "Chaulage"
ATT.Description = "Lait de chaux passé au pinceau pour l'hiver, usé aux mains et aux arêtes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp40_chaulage")
ATT.Category = "lbdh_skin_mp40"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp40/metal_chaulage"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp40_chaulage")

ATT = {}
ATT.PrintName = "MP 38 bleui"
ATT.CompactName = "MP 38"
ATT.Description = "Tôles bleuies noir profond des premières séries, avant la phosphatation." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp40_f_mp38")
ATT.Category = "lbdh_skin_mp40"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp40/mp40_f_mp40_mp38_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp40_f_mp38")

ATT = {}
ATT.PrintName = "Bakélite brun-rouge"
ATT.CompactName = "Brun-rouge"
ATT.Description = "Poignée et garde-main en bakélite brun-rouge, courants en 1941." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp40_f_bakelite_rouge")
ATT.Category = "lbdh_skin_mp40"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mp40/mp40_f_mp40_bakelite_rouge_bakelite"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp40_f_bakelite_rouge")

ATT = {}
ATT.PrintName = "Steyr bnz 1944"
ATT.CompactName = "Steyr"
ATT.Description = "Arme de Steyr : acier phosphaté gris et bakélite noire." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp40_f_steyr")
ATT.Category = "lbdh_skin_mp40"
ATT.SortOrder = 10
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp40/mp40_f_mp40_steyr_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mp40/mp40_f_mp40_steyr_bakelite"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp40_f_steyr")

ATT = {}
ATT.PrintName = "Erma 1945"
ATT.CompactName = "Erma"
ATT.Description = "Dernières MP 40 d'Erma : phosphatation terne, bakélite brune éraflée." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp40_f_fin_guerre")
ATT.Category = "lbdh_skin_mp40"
ATT.SortOrder = 11
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp40/mp40_f_mp40_fin_guerre_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mp40/mp40_f_mp40_fin_guerre_bakelite"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp40_f_fin_guerre")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp34_etat0")
ATT.Category = "lbdh_skin_mp34"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp34/mp_34o_e0_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mp34/mp_34o_ammo_e0_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp34_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp34_etat1")
ATT.Category = "lbdh_skin_mp34"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp34/mp_34o_e1_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mp34/mp_34o_ammo_e1_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp34_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp34_etat3")
ATT.Category = "lbdh_skin_mp34"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp34/mp_34o_e3_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mp34/mp_34o_ammo_e3_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp34_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp34_etat4")
ATT.Category = "lbdh_skin_mp34"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp34/mp_34o_e4_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mp34/mp_34o_ammo_e4_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp34_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans le métal poli, bois sculpté en relief : arme de présentation offerte à un officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp34_gravure")
ATT.Category = "lbdh_skin_mp34"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp34/mp_34o_grave_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp34_gravure")

ATT = {}
ATT.PrintName = "Steyr-Solothurn bleui"
ATT.CompactName = "Solothurn"
ATT.Description = "Arme de Steyr-Solothurn au bleuissage profond, crosse en noyer huilé." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp34_f_steyr_solothurn")
ATT.Category = "lbdh_skin_mp34"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp34/mp_34o_f_mp34_steyr_solothurn_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mp34/mp_34o_ammo_f_mp34_steyr_solothurn_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp34_f_steyr_solothurn")

ATT = {}
ATT.PrintName = "Police autrichienne"
ATT.CompactName = "Police"
ATT.Description = "Arme de la police autrichienne reprise en 1938 : bleuissage satiné, crosse en hêtre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp34_f_police")
ATT.Category = "lbdh_skin_mp34"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp34/mp_34o_f_mp34_police_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mp34/mp_34o_ammo_f_mp34_police_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp34_f_police")

ATT = {}
ATT.PrintName = "Fin de guerre"
ATT.CompactName = "1945"
ATT.Description = "Phosphatation grossière et bois brut des dernières armes remises en service." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp34_f_fin_guerre")
ATT.Category = "lbdh_skin_mp34"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mp34/mp_34o_f_mp34_fin_guerre_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mp34/mp_34o_ammo_f_mp34_fin_guerre_chargeur"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp34_f_fin_guerre")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m3_etat0")
ATT.Category = "lbdh_skin_m3"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m3/m3_e0_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m3_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m3_etat1")
ATT.Category = "lbdh_skin_m3"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m3/m3_e1_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m3_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, crasse dans les creux." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m3_etat3")
ATT.Category = "lbdh_skin_m3"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m3/m3_e3_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m3_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, piqûres, métal à nu." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m3_etat4")
ATT.Category = "lbdh_skin_m3"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m3/m3_e4_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m3_etat4")

ATT = {}
ATT.PrintName = "Guide Lamp 1943"
ATT.CompactName = "Guide Lamp"
ATT.Description = "Grease gun de Guide Lamp (General Motors) : parkérisation gris-vert." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m3_f_guide_lamp")
ATT.Category = "lbdh_skin_m3"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m3/m3_f_m3_guide_lamp_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m3_f_guide_lamp")

ATT = {}
ATT.PrintName = "Sortie de chaîne"
ATT.CompactName = "Brut"
ATT.Description = "Tôle emboutie à peine traitée, telle qu'elle sort de la chaîne." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m3_f_brut")
ATT.Category = "lbdh_skin_m3"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m3/m3_f_m3_brut_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m3_f_brut")

ATT = {}
ATT.PrintName = "Cobra King"
ATT.CompactName = "Cobra King"
ATT.Description = "Le PM de l'équipage du Sherman « Cobra King » (37e bataillon de chars) : nom peint comme sur le char." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m3_p_cobra_king")
ATT.Category = "lbdh_skin_m3"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m3/p_cobra_king_0"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m3_p_cobra_king")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_carbine_etat0")
ATT.Category = "lbdh_skin_c96_carbine"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/c96/c96_e0_bois"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/c96/c96_e0_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_carbine_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_carbine_etat1")
ATT.Category = "lbdh_skin_c96_carbine"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/c96/c96_e1_bois"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/c96/c96_e1_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_carbine_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_carbine_etat3")
ATT.Category = "lbdh_skin_c96_carbine"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/c96/c96_e3_bois"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/c96/c96_e3_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_carbine_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_carbine_etat4")
ATT.Category = "lbdh_skin_c96_carbine"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/c96/c96_e4_bois"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/c96/c96_e4_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_carbine_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans l'acier poli : arme de présentation d'officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_carbine_gravure")
ATT.Category = "lbdh_skin_c96_carbine"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/c96/metal_grave"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_carbine_gravure")

ATT = {}
ATT.PrintName = "Schnellfeuer commercial"
ATT.CompactName = "Commercial"
ATT.Description = "M712 de Mauser au bleuissage commercial, crosse-étui en noyer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_carbine_f_commercial")
ATT.Category = "lbdh_skin_c96_carbine"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/c96/c96_f_c96_carbine_commercial_bois"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/c96/c96_f_c96_carbine_commercial_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_carbine_f_commercial")

ATT = {}
ATT.PrintName = "Crosse en hêtre"
ATT.CompactName = "Hêtre"
ATT.Description = "Crosse-étui en hêtre clair des livraisons de guerre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_carbine_f_hetre")
ATT.Category = "lbdh_skin_c96_carbine"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/c96/c96_f_c96_carbine_hetre_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_carbine_f_hetre")

ATT = {}
ATT.PrintName = "Copie chinoise"
ATT.CompactName = "Chine"
ATT.Description = "Copie d'arsenal chinois : bleuissage terne, bois clair mal fini." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_carbine_f_chine")
ATT.Category = "lbdh_skin_c96_carbine"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/c96/c96_f_c96_carbine_chine_bois"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/c96/c96_f_c96_carbine_chine_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_carbine_f_chine")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_etat0")
ATT.Category = "lbdh_skin_bar"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bar/bar_e0_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bar/bar_e0_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_etat1")
ATT.Category = "lbdh_skin_bar"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bar/bar_e1_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bar/bar_e1_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_etat3")
ATT.Category = "lbdh_skin_bar"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bar/bar_e3_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bar/bar_e3_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_etat4")
ATT.Category = "lbdh_skin_bar"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bar/bar_e4_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bar/bar_e4_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans le métal poli, bois sculpté en relief : arme de présentation offerte à un officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_gravure")
ATT.Category = "lbdh_skin_bar"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bar/bar_grave_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bar/bar_grave_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_gravure")

ATT = {}
ATT.PrintName = "Crosse sculptée"
ATT.CompactName = "Crosse sculptée"
ATT.Description = "Crosse reprise au ciseau : une étoile dans une couronne de chêne, creusée en médaillon dans le fût de noyer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_h_sculptee")
ATT.Category = "lbdh_skin_bar"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bar/h_sculptee_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bar/h_sculptee_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_h_sculptee")

ATT = {}
ATT.PrintName = "New England Small Arms"
ATT.CompactName = "NESA"
ATT.Description = "BAR de New England Small Arms : parkérisation grise, crosse en noyer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_f_new_england")
ATT.Category = "lbdh_skin_bar"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bar/bar_f_bar_new_england_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bar/bar_f_bar_new_england_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_f_new_england")

ATT = {}
ATT.PrintName = "IBM 1944"
ATT.CompactName = "IBM"
ATT.Description = "BAR fabriqué par IBM : parkérisation gris-vert, crosse en bouleau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_f_ibm")
ATT.Category = "lbdh_skin_bar"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bar/bar_f_bar_ibm_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bar/bar_f_bar_ibm_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_f_ibm")

ATT = {}
ATT.PrintName = "Winchester 1918 bleui"
ATT.CompactName = "1918"
ATT.Description = "BAR de Winchester de la Grande Guerre : bleuissage profond, noyer huilé." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_f_winchester_1918")
ATT.Category = "lbdh_skin_bar"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bar/bar_f_bar_winchester_1918_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bar/bar_f_bar_winchester_1918_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_f_winchester_1918")

ATT = {}
ATT.PrintName = "Crosse en bouleau"
ATT.CompactName = "Bouleau"
ATT.Description = "Crosse de remplacement en bouleau pâle." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_f_bouleau")
ATT.Category = "lbdh_skin_bar"
ATT.SortOrder = 10
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bar/bar_f_bar_bouleau_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_f_bouleau")

ATT = {}
ATT.PrintName = "Omaha Beach"
ATT.CompactName = "Omaha Beach"
ATT.Description = "Sculpture « OMAHA · 6 JUNE 44 » dans la crosse." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_p_omaha")
ATT.Category = "lbdh_skin_bar"
ATT.SortOrder = 11
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bar/p_omaha_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bar/p_omaha_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_p_omaha")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg42_etat0")
ATT.Category = "lbdh_skin_mg42"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mg42/mg42_e0_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mg42/mg42_e0_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg42_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg42_etat1")
ATT.Category = "lbdh_skin_mg42"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mg42/mg42_e1_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mg42/mg42_e1_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg42_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg42_etat3")
ATT.Category = "lbdh_skin_mg42"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mg42/mg42_e3_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mg42/mg42_e3_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg42_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg42_etat4")
ATT.Category = "lbdh_skin_mg42"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mg42/mg42_e4_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mg42/mg42_e4_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg42_etat4")

ATT = {}
ATT.PrintName = "Laqué noir d'usine"
ATT.CompactName = "Laqué"
ATT.Description = "Boîte de culasse laquée noire satinée, crosse en bakélite brune." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg42_f_laque_noir")
ATT.Category = "lbdh_skin_mg42"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mg42/mg42_f_mg42_laque_noir_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mg42/mg42_f_mg42_laque_noir_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg42_f_laque_noir")

ATT = {}
ATT.PrintName = "Phosphaté gris"
ATT.CompactName = "Phosphaté"
ATT.Description = "Tôles phosphatées grises des productions de 1943." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg42_f_phosphate")
ATT.Category = "lbdh_skin_mg42"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mg42/mg42_f_mg42_phosphate_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mg42/mg42_f_mg42_phosphate_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg42_f_phosphate")

ATT = {}
ATT.PrintName = "Gustloff-Werke 1944"
ATT.CompactName = "Gustloff"
ATT.Description = "Arme de Gustloff : phosphatation terne, bakélite noire." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg42_f_gustloff")
ATT.Category = "lbdh_skin_mg42"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mg42/mg42_f_mg42_gustloff_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mg42/mg42_f_mg42_gustloff_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg42_f_gustloff")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg34_etat0")
ATT.Category = "lbdh_skin_mg34"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mg34/mg34_e0_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mg34/mg34_e0_mixte"
ATT.SubMaterial2 = "models/weapons/arc9_lbdh/skins/mg34/mg34_magazine_e0_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg34_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg34_etat1")
ATT.Category = "lbdh_skin_mg34"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mg34/mg34_e1_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mg34/mg34_e1_mixte"
ATT.SubMaterial2 = "models/weapons/arc9_lbdh/skins/mg34/mg34_magazine_e1_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg34_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg34_etat3")
ATT.Category = "lbdh_skin_mg34"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mg34/mg34_e3_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mg34/mg34_e3_mixte"
ATT.SubMaterial2 = "models/weapons/arc9_lbdh/skins/mg34/mg34_magazine_e3_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg34_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg34_etat4")
ATT.Category = "lbdh_skin_mg34"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mg34/mg34_e4_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mg34/mg34_e4_mixte"
ATT.SubMaterial2 = "models/weapons/arc9_lbdh/skins/mg34/mg34_magazine_e4_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg34_etat4")

ATT = {}
ATT.PrintName = "Bleui d'avant-guerre"
ATT.CompactName = "Bleui"
ATT.Description = "MG 34 de 1936 au bleuissage profond, crosse en noyer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg34_f_bleui_1936")
ATT.Category = "lbdh_skin_mg34"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mg34/mg34_f_mg34_bleui_1936_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mg34/mg34_f_mg34_bleui_1936_mixte"
ATT.SubMaterial2 = "models/weapons/arc9_lbdh/skins/mg34/mg34_magazine_f_mg34_bleui_1936_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg34_f_bleui_1936")

ATT = {}
ATT.PrintName = "Phosphaté 1944"
ATT.CompactName = "1944"
ATT.Description = "Phosphatation grise de guerre, crosse en bakélite noire." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg34_f_phosphate_1944")
ATT.Category = "lbdh_skin_mg34"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mg34/mg34_f_mg34_phosphate_1944_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mg34/mg34_f_mg34_phosphate_1944_mixte"
ATT.SubMaterial2 = "models/weapons/arc9_lbdh/skins/mg34/mg34_magazine_f_mg34_phosphate_1944_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg34_f_phosphate_1944")

ATT = {}
ATT.PrintName = "Sable Afrikakorps"
ATT.CompactName = "Sable"
ATT.Description = "Peinture sable de l'Afrikakorps passée sur l'acier, écaillée sur les arêtes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg34_f_sable_dak")
ATT.Category = "lbdh_skin_mg34"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/mg34/mg34_f_mg34_sable_dak_mixte"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/mg34/mg34_f_mg34_sable_dak_mixte"
ATT.SubMaterial2 = "models/weapons/arc9_lbdh/skins/mg34/mg34_magazine_f_mg34_sable_dak_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg34_f_sable_dak")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1919_etat0")
ATT.Category = "lbdh_skin_m1919"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1919/m1919_e0_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1919_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1919_etat1")
ATT.Category = "lbdh_skin_m1919"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1919/m1919_e1_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1919_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, crasse dans les creux." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1919_etat3")
ATT.Category = "lbdh_skin_m1919"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1919/m1919_e3_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1919_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, piqûres, métal à nu." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1919_etat4")
ATT.Category = "lbdh_skin_m1919"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1919/m1919_e4_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1919_etat4")

ATT = {}
ATT.PrintName = "Parkérisé noir"
ATT.CompactName = "Noir"
ATT.Description = "Parkérisation noire de sortie d'arsenal." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1919_f_parkerise_noir")
ATT.Category = "lbdh_skin_m1919"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1919/m1919_f_m1919_parkerise_noir_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1919_f_parkerise_noir")

ATT = {}
ATT.PrintName = "Buffalo Arms 1943"
ATT.CompactName = "Buffalo"
ATT.Description = "M1919A4 de Buffalo Arms : parkérisation grise." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1919_f_buffalo_arms")
ATT.Category = "lbdh_skin_m1919"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1919/m1919_f_m1919_buffalo_arms_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1919_f_buffalo_arms")

ATT = {}
ATT.PrintName = "Saginaw Steering Gear"
ATT.CompactName = "Saginaw"
ATT.Description = "Mitrailleuse du fabricant de directions automobiles Saginaw : parkérisation gris-vert." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1919_f_saginaw")
ATT.Category = "lbdh_skin_m1919"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1919/m1919_f_m1919_saginaw_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1919_f_saginaw")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_m1919_etat0")
ATT.Category = "lbdh_skin_waw_m1919"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/waw_m1919/m1919_e0_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_m1919_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_m1919_etat1")
ATT.Category = "lbdh_skin_waw_m1919"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/waw_m1919/m1919_e1_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_m1919_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, crasse dans les creux." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_m1919_etat3")
ATT.Category = "lbdh_skin_waw_m1919"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/waw_m1919/m1919_e3_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_m1919_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, piqûres, métal à nu." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_m1919_etat4")
ATT.Category = "lbdh_skin_waw_m1919"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/waw_m1919/m1919_e4_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_m1919_etat4")

ATT = {}
ATT.PrintName = "Rock Island Arsenal"
ATT.CompactName = "Rock Island"
ATT.Description = "Mitrailleuse reconditionnée à Rock Island : parkérisation noire." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_m1919_f_rock_island")
ATT.Category = "lbdh_skin_waw_m1919"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/waw_m1919/m1919_f_waw_m1919_rock_island_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_m1919_f_rock_island")

ATT = {}
ATT.PrintName = "Parkérisé gris-vert"
ATT.CompactName = "Gris-vert"
ATT.Description = "Parkérisation gris-vert de 1944." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_m1919_f_gris_vert")
ATT.Category = "lbdh_skin_waw_m1919"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/waw_m1919/m1919_f_waw_m1919_gris_vert_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_m1919_f_gris_vert")

ATT = {}
ATT.PrintName = "Peint vert olive"
ATT.CompactName = "O.D."
ATT.Description = "Carcasse repeinte en vert olive au front." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_m1919_f_peint_od")
ATT.Category = "lbdh_skin_waw_m1919"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/waw_m1919/m1919_f_waw_m1919_peint_od_metal"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_m1919_f_peint_od")

ATT = {}
ATT.PrintName = "Special Delivery"
ATT.CompactName = "Special Delivery"
ATT.Description = "Les GI écrivaient des messages à la craie sur leurs armes et leurs munitions." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_m1919_p_special_delivery")
ATT.Category = "lbdh_skin_waw_m1919"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/waw_m1919/p_special_delivery_0"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_m1919_p_special_delivery")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_luger_etat0")
ATT.Category = "lbdh_skin_luger"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/lugerp08/lp08_e0_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/lugerp08/lp08_e0_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_luger_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_luger_etat1")
ATT.Category = "lbdh_skin_luger"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/lugerp08/lp08_e1_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/lugerp08/lp08_e1_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_luger_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_luger_etat3")
ATT.Category = "lbdh_skin_luger"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/lugerp08/lp08_e3_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/lugerp08/lp08_e3_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_luger_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_luger_etat4")
ATT.Category = "lbdh_skin_luger"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/lugerp08/lp08_e4_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/lugerp08/lp08_e4_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_luger_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans l'acier poli : arme de présentation d'officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_luger_gravure")
ATT.Category = "lbdh_skin_luger"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/lugerp08/metal_grave"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_luger_gravure")

ATT = {}
ATT.PrintName = "Pièce d'apparat"
ATT.CompactName = "Pièce d'apparat"
ATT.Description = "Une commande spéciale de la manufacture : carcasse et genouillère gravées d'un bout à l'autre, or au fond des sillons, plaquettes taillées dans l'ivoire." .. RESERVE
ATT.Icon = Icone("lbdh_skin_luger_h_apparat")
ATT.Category = "lbdh_skin_luger"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/lugerp08/h_apparat_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/lugerp08/h_apparat_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_luger_h_apparat")

ATT = {}
ATT.PrintName = "Bleui Kriegsmarine"
ATT.CompactName = "Bleui"
ATT.Description = "Bleuissage profond et brillant d'une arme de la Kriegsmarine." .. RESERVE
ATT.Icon = Icone("lbdh_skin_luger_kriegsmarine")
ATT.Category = "lbdh_skin_luger"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/lugerp08/metal_bleui"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_luger_kriegsmarine")

ATT = {}
ATT.PrintName = "DWM 1917 Artillerie"
ATT.CompactName = "DWM 1917"
ATT.Description = "Luger de la Grande Guerre sortie des usines DWM : bleuissage profond, plaquettes en noyer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_luger_f_dwm_1917")
ATT.Category = "lbdh_skin_luger"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/lugerp08/lp08_f_luger_dwm_1917_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/lugerp08/lp08_f_luger_dwm_1917_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_luger_f_dwm_1917")

ATT = {}
ATT.PrintName = "Mauser byf 41"
ATT.CompactName = "byf 41"
ATT.Description = "Luger de Mauser, 1941 : bleuissage satiné, plaquettes en bakélite noire." .. RESERVE
ATT.Icon = Icone("lbdh_skin_luger_f_byf41")
ATT.Category = "lbdh_skin_luger"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/lugerp08/lp08_f_luger_byf41_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/lugerp08/lp08_f_luger_byf41_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_luger_f_byf41")

ATT = {}
ATT.PrintName = "Krieghoff de la Luftwaffe"
ATT.CompactName = "Krieghoff"
ATT.Description = "Luger de Krieghoff pour la Luftwaffe : bleuissage soigné, plaquettes brunes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_luger_f_krieghoff")
ATT.Category = "lbdh_skin_luger"
ATT.SortOrder = 10
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/lugerp08/lp08_f_luger_krieghoff_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/lugerp08/lp08_f_luger_krieghoff_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_luger_f_krieghoff")

ATT = {}
ATT.PrintName = "Erfurt 1916"
ATT.CompactName = "Erfurt"
ATT.Description = "Luger de l'arsenal d'Erfurt, bruni par vingt ans de service." .. RESERVE
ATT.Icon = Icone("lbdh_skin_luger_f_erfurt")
ATT.Category = "lbdh_skin_luger"
ATT.SortOrder = 11
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/lugerp08/lp08_f_luger_erfurt_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/lugerp08/lp08_f_luger_erfurt_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_luger_f_erfurt")

ATT = {}
ATT.PrintName = "Plaquettes d'ivoire"
ATT.CompactName = "Plaquettes d'ivoire"
ATT.Description = "Luger de présentation : ivoire et bleu profond." .. RESERVE
ATT.Icon = Icone("lbdh_skin_luger_p_ivoire")
ATT.Category = "lbdh_skin_luger"
ATT.SortOrder = 12
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/lugerp08/p_ivoire_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/lugerp08/p_ivoire_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_luger_p_ivoire")

ATT = {}
ATT.PrintName = "Luger nickelé"
ATT.CompactName = "Luger nickelé"
ATT.Description = "Nickelage commercial d'avant-guerre, plaquettes de noyer ronceux." .. RESERVE
ATT.Icon = Icone("lbdh_skin_luger_p_nickel")
ATT.Category = "lbdh_skin_luger"
ATT.SortOrder = 13
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/lugerp08/p_nickel_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/lugerp08/p_nickel_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_luger_p_nickel")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_p38_etat0")
ATT.Category = "lbdh_skin_p38"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/p38/p38_e0_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/p38/p38_e0_bakelite"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_p38_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_p38_etat1")
ATT.Category = "lbdh_skin_p38"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/p38/p38_e1_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/p38/p38_e1_bakelite"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_p38_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_p38_etat3")
ATT.Category = "lbdh_skin_p38"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/p38/p38_e3_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/p38/p38_e3_bakelite"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_p38_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_p38_etat4")
ATT.Category = "lbdh_skin_p38"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/p38/p38_e4_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/p38/p38_e4_bakelite"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_p38_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans l'acier poli : arme de présentation d'officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_p38_gravure")
ATT.Category = "lbdh_skin_p38"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/p38/metal_grave"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_p38_gravure")

ATT = {}
ATT.PrintName = "Walther ac 41"
ATT.CompactName = "ac 41"
ATT.Description = "P38 de Walther de 1941 : bleuissage poli, plaquettes en bakélite noire." .. RESERVE
ATT.Icon = Icone("lbdh_skin_p38_f_ac41")
ATT.Category = "lbdh_skin_p38"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/p38/p38_f_p38_ac41_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/p38/p38_f_p38_ac41_bakelite"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_p38_f_ac41")

ATT = {}
ATT.PrintName = "Spreewald cyq"
ATT.CompactName = "cyq"
ATT.Description = "P38 de Spreewerk : phosphatation grise, plaquettes brun-rouge." .. RESERVE
ATT.Icon = Icone("lbdh_skin_p38_f_cyq")
ATT.Category = "lbdh_skin_p38"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/p38/p38_f_p38_cyq_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/p38/p38_f_p38_cyq_bakelite"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_p38_f_cyq")

ATT = {}
ATT.PrintName = "Mauser svw 45"
ATT.CompactName = "svw 45"
ATT.Description = "Dernières P38 de Mauser en 1945 : phosphatation vert-gris, plaquettes brunes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_p38_f_svw45")
ATT.Category = "lbdh_skin_p38"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/p38/p38_f_p38_svw45_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/p38/p38_f_p38_svw45_bakelite"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_p38_f_svw45")

ATT = {}
ATT.PrintName = "Mauser byf 44"
ATT.CompactName = "byf 44"
ATT.Description = "P38 de Mauser de 1944, phosphatation usée, plaquettes noires." .. RESERVE
ATT.Icon = Icone("lbdh_skin_p38_f_byf44")
ATT.Category = "lbdh_skin_p38"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/p38/p38_f_p38_byf44_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/p38/p38_f_p38_byf44_bakelite"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_p38_f_byf44")

ATT = {}
ATT.PrintName = "Plaquettes rouges de 1940"
ATT.CompactName = "Plaquettes rouges de…"
ATT.Description = "Les premiers P38 avaient des plaquettes en bakélite brun-rouge." .. RESERVE
ATT.Icon = Icone("lbdh_skin_p38_p_rouge")
ATT.Category = "lbdh_skin_p38"
ATT.SortOrder = 10
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/p38/p_rouge_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/p38/p_rouge_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_p38_p_rouge")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1911_etat0")
ATT.Category = "lbdh_skin_m1911"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1911/m1911_e0_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1911/m1911_e0_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1911_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1911_etat1")
ATT.Category = "lbdh_skin_m1911"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1911/m1911_e1_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1911/m1911_e1_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1911_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1911_etat3")
ATT.Category = "lbdh_skin_m1911"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1911/m1911_e3_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1911/m1911_e3_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1911_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1911_etat4")
ATT.Category = "lbdh_skin_m1911"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1911/m1911_e4_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1911/m1911_e4_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1911_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans l'acier poli : arme de présentation d'officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1911_gravure")
ATT.Category = "lbdh_skin_m1911"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1911/metal_grave"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1911_gravure")

ATT = {}
ATT.PrintName = "Pièce d'apparat"
ATT.CompactName = "Pièce d'apparat"
ATT.Description = "Le Colt d'un général : carcasse et glissière couvertes de rinceaux, or au fond de la gravure, détente et chien dorés, plaquettes d'ivoire." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1911_h_apparat")
ATT.Category = "lbdh_skin_m1911"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1911/h_apparat_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1911/h_apparat_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1911_h_apparat")

ATT = {}
ATT.PrintName = "Colt commercial bleui"
ATT.CompactName = "Colt"
ATT.Description = "Colt d'avant-guerre au bleuissage poli, plaquettes en noyer quadrillé." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1911_f_colt_commercial")
ATT.Category = "lbdh_skin_m1911"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1911/m1911_f_m1911_colt_commercial_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1911/m1911_f_m1911_colt_commercial_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1911_f_colt_commercial")

ATT = {}
ATT.PrintName = "Remington Rand 1943"
ATT.CompactName = "Rem. Rand"
ATT.Description = "Parkérisation gris foncé et plaquettes en plastique brun de Remington Rand." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1911_f_remington_rand")
ATT.Category = "lbdh_skin_m1911"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1911/m1911_f_m1911_remington_rand_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1911/m1911_f_m1911_remington_rand_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1911_f_remington_rand")

ATT = {}
ATT.PrintName = "Union Switch & Signal"
ATT.CompactName = "US&S"
ATT.Description = "Finition Du-Lite brun-gris, à peine 55 000 pistolets livrés en 1943." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1911_f_union_switch")
ATT.Category = "lbdh_skin_m1911"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1911/m1911_f_m1911_union_switch_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1911/m1911_f_m1911_union_switch_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1911_f_union_switch")

ATT = {}
ATT.PrintName = "Ivoire du général"
ATT.CompactName = "Ivoire du général"
ATT.Description = "Plaquettes d'ivoire et métal poli, à la manière des armes personnelles des généraux." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1911_p_ivoire")
ATT.Category = "lbdh_skin_m1911"
ATT.SortOrder = 10
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1911/p_ivoire_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1911/p_ivoire_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1911_p_ivoire")

ATT = {}
ATT.PrintName = "Nickel d'officier"
ATT.CompactName = "Nickel d'officier"
ATT.Description = "Nickelé, plaquettes en noyer ronceux." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1911_p_nickel")
ATT.Category = "lbdh_skin_m1911"
ATT.SortOrder = 11
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/m1911/p_nickel_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/m1911/p_nickel_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1911_p_nickel")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_browninghp_etat0")
ATT.Category = "lbdh_skin_browninghp"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/browninghp/browninghp_e0_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/browninghp/browninghp_e0_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_browninghp_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_browninghp_etat1")
ATT.Category = "lbdh_skin_browninghp"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/browninghp/browninghp_e1_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/browninghp/browninghp_e1_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_browninghp_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_browninghp_etat3")
ATT.Category = "lbdh_skin_browninghp"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/browninghp/browninghp_e3_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/browninghp/browninghp_e3_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_browninghp_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_browninghp_etat4")
ATT.Category = "lbdh_skin_browninghp"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/browninghp/browninghp_e4_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/browninghp/browninghp_e4_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_browninghp_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans l'acier poli : arme de présentation d'officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_browninghp_gravure")
ATT.Category = "lbdh_skin_browninghp"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/browninghp/metal_grave"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_browninghp_gravure")

ATT = {}
ATT.PrintName = "Inglis canadien"
ATT.CompactName = "Inglis"
ATT.Description = "Hi-Power de John Inglis à Toronto : parkérisation noire, plaquettes en bakélite noire." .. RESERVE
ATT.Icon = Icone("lbdh_skin_browninghp_f_inglis")
ATT.Category = "lbdh_skin_browninghp"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/browninghp/browninghp_f_browninghp_inglis_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/browninghp/browninghp_f_browninghp_inglis_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_browninghp_f_inglis")

ATT = {}
ATT.PrintName = "FN d'avant-guerre"
ATT.CompactName = "FN 1935"
ATT.Description = "Hi-Power de la FN de Herstal avant l'invasion : bleuissage profond, plaquettes en noyer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_browninghp_f_fn_1935")
ATT.Category = "lbdh_skin_browninghp"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/browninghp/browninghp_f_browninghp_fn_1935_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/browninghp/browninghp_f_browninghp_fn_1935_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_browninghp_f_fn_1935")

ATT = {}
ATT.PrintName = "Pistole 640(b)"
ATT.CompactName = "640(b)"
ATT.Description = "Hi-Power produit sous occupation pour la Wehrmacht : phosphatation grise, bois usé." .. RESERVE
ATT.Icon = Icone("lbdh_skin_browninghp_f_p640b")
ATT.Category = "lbdh_skin_browninghp"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/browninghp/browninghp_f_browninghp_p640b_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/browninghp/browninghp_f_browninghp_p640b_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_browninghp_f_p640b")

ATT = {}
ATT.PrintName = "Sweetheart"
ATT.CompactName = "Sweetheart"
ATT.Description = "Plaquettes en plexiglas avec photo." .. RESERVE
ATT.Icon = Icone("lbdh_skin_browninghp_p_sweetheart")
ATT.Category = "lbdh_skin_browninghp"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/browninghp/p_sweetheart_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/browninghp/p_sweetheart_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_browninghp_p_sweetheart")

ATT = {}
ATT.PrintName = "Libération 1944"
ATT.CompactName = "Libération 1944"
ATT.Description = "Browning parachuté à la Résistance : croix de Lorraine sur les plaquettes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_browninghp_p_liberation")
ATT.Category = "lbdh_skin_browninghp"
ATT.SortOrder = 10
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/browninghp/p_liberation_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/browninghp/p_liberation_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_browninghp_p_liberation")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_etat0")
ATT.Category = "lbdh_skin_c96"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/c96/c96_e0_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/c96/c96_e0_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_etat1")
ATT.Category = "lbdh_skin_c96"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/c96/c96_e1_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/c96/c96_e1_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_etat3")
ATT.Category = "lbdh_skin_c96"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/c96/c96_e3_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/c96/c96_e3_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_etat4")
ATT.Category = "lbdh_skin_c96"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/c96/c96_e4_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/c96/c96_e4_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans l'acier poli : arme de présentation d'officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_gravure")
ATT.Category = "lbdh_skin_c96"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/c96/metal_grave"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_gravure")

ATT = {}
ATT.PrintName = "Commercial bleui"
ATT.CompactName = "Commercial"
ATT.Description = "C96 commercial de Mauser : bleuissage profond, plaquettes en noyer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_f_commercial")
ATT.Category = "lbdh_skin_c96"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/c96/c96_f_c96_commercial_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/c96/c96_f_c96_commercial_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_f_commercial")

ATT = {}
ATT.PrintName = "Bolo Mauser"
ATT.CompactName = "Bolo"
ATT.Description = "« Bolo » à canon court des années 1920, bleuissage satiné, plaquettes en noyer strié." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_f_bolo")
ATT.Category = "lbdh_skin_c96"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/c96/c96_f_c96_bolo_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/c96/c96_f_c96_bolo_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_f_bolo")

ATT = {}
ATT.PrintName = "Prussien 1916"
ATT.CompactName = "1916"
ATT.Description = "C96 de la commande prussienne de 1916, bruni par le service." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_f_prussien_1916")
ATT.Category = "lbdh_skin_c96"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/c96/c96_f_c96_prussien_1916_metal"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/c96/c96_f_c96_prussien_1916_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_f_prussien_1916")

ATT = {}
ATT.PrintName = "Red 9"
ATT.CompactName = "Red 9"
ATT.Description = "Le Mauser C96 M1916 chambré en 9 mm : un grand « 9 » rouge brûlé dans les plaquettes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_p_red9")
ATT.Category = "lbdh_skin_c96"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/c96/p_red9_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/c96/p_red9_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_p_red9")

ATT = {}
ATT.PrintName = "Ronce et bleu feu"
ATT.CompactName = "Ronce et bleu feu"
ATT.Description = "Plaquettes en noyer ronceux, bleu profond." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_p_ronce")
ATT.Category = "lbdh_skin_c96"
ATT.SortOrder = 10
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/c96/p_ronce_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/c96/p_ronce_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_p_ronce")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ppk_etat0")
ATT.Category = "lbdh_skin_ppk"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ppk/walther_pp_main_e0_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ppk_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ppk_etat1")
ATT.Category = "lbdh_skin_ppk"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ppk/walther_pp_main_e1_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ppk_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ppk_etat3")
ATT.Category = "lbdh_skin_ppk"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ppk/walther_pp_main_e3_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ppk_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ppk_etat4")
ATT.Category = "lbdh_skin_ppk"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ppk/walther_pp_main_e4_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ppk_etat4")

ATT = {}
ATT.PrintName = "Walther commercial bleui"
ATT.CompactName = "Commercial"
ATT.Description = "PPK commercial de Zella-Mehlis : bleuissage profond et poli, plaquettes en bakélite noire." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ppk_f_commercial")
ATT.Category = "lbdh_skin_ppk"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ppk/walther_pp_main_f_ppk_commercial_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ppk_f_commercial")

ATT = {}
ATT.PrintName = "Nickelé"
ATT.CompactName = "Nickel"
ATT.Description = "PPK nickelé de présentation, rare cadeau d'avant-guerre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ppk_f_nickele")
ATT.Category = "lbdh_skin_ppk"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ppk/walther_pp_main_f_ppk_nickele_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ppk_f_nickele")

ATT = {}
ATT.PrintName = "Police 1938"
ATT.CompactName = "Police"
ATT.Description = "PPK de la police, bleuissage usé par l'étui." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ppk_f_police")
ATT.Category = "lbdh_skin_ppk"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ppk/walther_pp_main_f_ppk_police_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ppk_f_police")

ATT = {}
ATT.PrintName = "Nacre et nickel"
ATT.CompactName = "Nacre et nickel"
ATT.Description = "PPK de luxe : plaquettes en nacre, carcasse nickelée." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ppk_p_nacre")
ATT.Category = "lbdh_skin_ppk"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/ppk/p_nacre_0"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ppk_p_nacre")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie de l'arsenal : bleuissage bleu-noir profond et brillant, bois huilé sans une rayure." .. RESERVE
ATT.Icon = Icone("lbdh_skin_sw1917_etat0")
ATT.Category = "lbdh_skin_sw1917"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/sw1917/sw1917_e0_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_sw1917_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "L'arme d'un soldat soigneux : bleuissage à peine usé sur les arêtes, bois patiné aux mains, quelques rayures fines." .. RESERVE
ATT.Icon = Icone("lbdh_skin_sw1917_etat1")
ATT.Category = "lbdh_skin_sw1917"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/sw1917/sw1917_e1_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_sw1917_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : bleuissage parti par plaques, arêtes à nu, rayures, bois terni et usé aux mains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_sw1917_etat3")
ATT.Category = "lbdh_skin_sw1917"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/sw1917/sw1917_e3_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_sw1917_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : patine brune, rouille dans les creux, métal à nu, bois délavé, cabossé et crotté." .. RESERVE
ATT.Icon = Icone("lbdh_skin_sw1917_etat4")
ATT.Category = "lbdh_skin_sw1917"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/sw1917/sw1917_e4_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_sw1917_etat4")

ATT = {}
ATT.PrintName = "Gravure d'armurier"
ATT.CompactName = "Gravée"
ATT.Description = "Rinceaux de chêne gravés dans l'acier poli : arme de présentation d'officier." .. RESERVE
ATT.Icon = Icone("lbdh_skin_sw1917_gravure")
ATT.Category = "lbdh_skin_sw1917"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/sw1917/sw1917_grave_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_sw1917_gravure")

ATT = {}
ATT.PrintName = "Trempe des maîtres"
ATT.CompactName = "Trempe des maîtres"
ATT.Description = "Boîtier passé au charbon d'os chez un maître armurier : la trempe y a laissé ses nuages de bleu paon, de paille et de gris-violet. Le canon reste bleui, le bois est une loupe de noyer polie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_sw1917_h_trempe")
ATT.Category = "lbdh_skin_sw1917"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/sw1917/h_trempe_0"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_sw1917_h_trempe")

ATT = {}
ATT.PrintName = "Smith & Wesson commercial"
ATT.CompactName = "Commercial"
ATT.Description = "Revolver commercial de Smith & Wesson : bleuissage profond, plaquettes en noyer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_sw1917_f_commercial")
ATT.Category = "lbdh_skin_sw1917"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/sw1917/sw1917_f_sw1917_commercial_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_sw1917_f_commercial")

ATT = {}
ATT.PrintName = "Parkérisé de réforme"
ATT.CompactName = "Parkérisé"
ATT.Description = "M1917 reparkérisé en arsenal pendant la guerre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_sw1917_f_parkerise")
ATT.Category = "lbdh_skin_sw1917"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/sw1917/sw1917_f_sw1917_parkerise_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_sw1917_f_parkerise")

ATT = {}
ATT.PrintName = "Contrat brésilien 1937"
ATT.CompactName = "Brésil"
ATT.Description = "Revolver du contrat brésilien de 1937 : bleuissage brillant, noyer sélectionné." .. RESERVE
ATT.Icon = Icone("lbdh_skin_sw1917_f_bresil_1937")
ATT.Category = "lbdh_skin_sw1917"
ATT.SortOrder = 9
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/sw1917/sw1917_f_sw1917_bresil_1937_mixte"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_sw1917_f_bresil_1937")

ATT = {}
ATT.PrintName = "Corne de cerf"
ATT.CompactName = "Corne de cerf"
ATT.Description = "Plaquettes en corne de cerf, très prisées des officiers." .. RESERVE
ATT.Icon = Icone("lbdh_skin_sw1917_p_cerf")
ATT.Category = "lbdh_skin_sw1917"
ATT.SortOrder = 10
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/sw1917/p_cerf_0"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_sw1917_p_cerf")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie d'usine : peinture intacte et satinée, pas un éclat." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bazooka_etat0")
ATT.Category = "lbdh_skin_bazooka"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bazooka/bazooka_e0_peint"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bazooka/bazooka_e0_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bazooka_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "Bien entretenue : peinture à peine marquée sur les arêtes, quelques rayures." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bazooka_etat1")
ATT.Category = "lbdh_skin_bazooka"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bazooka/bazooka_e1_peint"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bazooka/bazooka_e1_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bazooka_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : peinture passée au soleil, écaillée sur les arêtes, rayée." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bazooka_etat3")
ATT.Category = "lbdh_skin_bazooka"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bazooka/bazooka_e3_peint"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bazooka/bazooka_e3_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bazooka_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : peinture écaillée jusqu'au métal, rouille dans les éclats, boue séchée." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bazooka_etat4")
ATT.Category = "lbdh_skin_bazooka"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bazooka/bazooka_e4_peint"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bazooka/bazooka_e4_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bazooka_etat4")

ATT = {}
ATT.PrintName = "Vert olive neuf"
ATT.CompactName = "O.D."
ATT.Description = "Tube repeint en vert olive terne, peinture fraîche." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bazooka_f_od_neuf")
ATT.Category = "lbdh_skin_bazooka"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bazooka/bazooka_f_bazooka_od_neuf_peint"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bazooka/bazooka_f_bazooka_od_neuf_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bazooka_f_od_neuf")

ATT = {}
ATT.PrintName = "Peint sable, Italie"
ATT.CompactName = "Sable"
ATT.Description = "Tube peint en sable pour la campagne d'Italie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bazooka_f_sable")
ATT.Category = "lbdh_skin_bazooka"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bazooka/bazooka_f_bazooka_sable_peint"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bazooka/bazooka_f_bazooka_sable_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bazooka_f_sable")

ATT = {}
ATT.PrintName = "Chaulage d'hiver"
ATT.CompactName = "Chaux"
ATT.Description = "Lait de chaux passé à la main pour l'hiver des Ardennes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bazooka_f_chaux")
ATT.Category = "lbdh_skin_bazooka"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bazooka/bazooka_f_bazooka_chaux_peint"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bazooka/bazooka_f_bazooka_chaux_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bazooka_f_chaux")

ATT = {}
ATT.PrintName = "Rosie the Rocketer"
ATT.CompactName = "Rosie the Rocketer"
ATT.Description = "Du nom de l'avion du « Bazooka Charlie » (Maj. Carpenter, 1944), peint sur le tube." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bazooka_p_rosie")
ATT.Category = "lbdh_skin_bazooka"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/bazooka/p_rosie_0"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/bazooka/p_rosie_1"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bazooka_p_rosie")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie d'usine : peinture intacte et satinée, pas un éclat." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_bazooka_etat0")
ATT.Category = "lbdh_skin_waw_bazooka"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/waw_bazooka/bazooka_e0_peint"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_bazooka_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "Bien entretenue : peinture à peine marquée sur les arêtes, quelques rayures." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_bazooka_etat1")
ATT.Category = "lbdh_skin_waw_bazooka"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/waw_bazooka/bazooka_e1_peint"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_bazooka_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : peinture passée au soleil, écaillée sur les arêtes, rayée." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_bazooka_etat3")
ATT.Category = "lbdh_skin_waw_bazooka"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/waw_bazooka/bazooka_e3_peint"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_bazooka_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : peinture écaillée jusqu'au métal, rouille dans les éclats, boue séchée." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_bazooka_etat4")
ATT.Category = "lbdh_skin_waw_bazooka"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/waw_bazooka/bazooka_e4_peint"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_bazooka_etat4")

ATT = {}
ATT.PrintName = "Vert olive M9"
ATT.CompactName = "O.D."
ATT.Description = "Bazooka M9 en vert olive réglementaire." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_bazooka_f_od")
ATT.Category = "lbdh_skin_waw_bazooka"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/waw_bazooka/bazooka_f_waw_bazooka_od_peint"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_bazooka_f_od")

ATT = {}
ATT.PrintName = "Peint sable"
ATT.CompactName = "Sable"
ATT.Description = "Tube repeint en sable au front." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_bazooka_f_sable")
ATT.Category = "lbdh_skin_waw_bazooka"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/waw_bazooka/bazooka_f_waw_bazooka_sable_peint"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_bazooka_f_sable")

ATT = {}
ATT.PrintName = "Chaulage d'hiver"
ATT.CompactName = "Chaux"
ATT.Description = "Chaulé à la main pour la neige." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_bazooka_f_chaux")
ATT.Category = "lbdh_skin_waw_bazooka"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/waw_bazooka/bazooka_f_waw_bazooka_chaux_peint"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_bazooka_f_chaux")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie d'usine : peinture intacte et satinée, pas un éclat." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerschreck_etat0")
ATT.Category = "lbdh_skin_panzerschreck"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/panzerschreck/panzerschreck_e0_peint"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/panzerschreck/panzerschreck_e0_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerschreck_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "Bien entretenue : peinture à peine marquée sur les arêtes, quelques rayures." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerschreck_etat1")
ATT.Category = "lbdh_skin_panzerschreck"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/panzerschreck/panzerschreck_e1_peint"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/panzerschreck/panzerschreck_e1_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerschreck_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : peinture passée au soleil, écaillée sur les arêtes, rayée." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerschreck_etat3")
ATT.Category = "lbdh_skin_panzerschreck"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/panzerschreck/panzerschreck_e3_peint"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/panzerschreck/panzerschreck_e3_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerschreck_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : peinture écaillée jusqu'au métal, rouille dans les éclats, boue séchée." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerschreck_etat4")
ATT.Category = "lbdh_skin_panzerschreck"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/panzerschreck/panzerschreck_e4_peint"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/panzerschreck/panzerschreck_e4_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerschreck_etat4")

ATT = {}
ATT.PrintName = "Gris panzer 1943"
ATT.CompactName = "Gris"
ATT.Description = "Premières livraisons de 1943 en gris panzer." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerschreck_f_panzergrau")
ATT.Category = "lbdh_skin_panzerschreck"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/panzerschreck/panzerschreck_f_panzerschreck_panzergrau_peint"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/panzerschreck/panzerschreck_f_panzerschreck_panzergrau_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerschreck_f_panzergrau")

ATT = {}
ATT.PrintName = "Dunkelgelb uni"
ATT.CompactName = "Dunkelgelb"
ATT.Description = "Jaune sable foncé d'usine, sans motif." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerschreck_f_dunkelgelb")
ATT.Category = "lbdh_skin_panzerschreck"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/panzerschreck/panzerschreck_f_panzerschreck_dunkelgelb_peint"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/panzerschreck/panzerschreck_f_panzerschreck_dunkelgelb_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerschreck_f_dunkelgelb")

ATT = {}
ATT.PrintName = "Chaulage d'hiver"
ATT.CompactName = "Chaux"
ATT.Description = "Lait de chaux passé à la main pour l'hiver." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerschreck_f_chaux")
ATT.Category = "lbdh_skin_panzerschreck"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/panzerschreck/panzerschreck_f_panzerschreck_chaux_peint"
ATT.SubMaterial1 = "models/weapons/arc9_lbdh/skins/panzerschreck/panzerschreck_f_panzerschreck_chaux_bois"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerschreck_f_chaux")

ATT = {}
ATT.PrintName = "Sortie d'arsenal"
ATT.CompactName = "Arsenal"
ATT.Description = "Sortie d'usine : peinture intacte et satinée, pas un éclat." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerfaust_etat0")
ATT.Category = "lbdh_skin_panzerfaust"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/panzerfaust/panzerfaust_camo_e0_peint"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerfaust_etat0")

ATT = {}
ATT.PrintName = "Bien entretenue"
ATT.CompactName = "Entretenue"
ATT.Description = "Bien entretenue : peinture à peine marquée sur les arêtes, quelques rayures." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerfaust_etat1")
ATT.Category = "lbdh_skin_panzerfaust"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/panzerfaust/panzerfaust_camo_e1_peint"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerfaust_etat1")

ATT = {}
ATT.PrintName = "Usure de campagne"
ATT.CompactName = "Campagne"
ATT.Description = "Des mois de campagne : peinture passée au soleil, écaillée sur les arêtes, rayée." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerfaust_etat3")
ATT.Category = "lbdh_skin_panzerfaust"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/panzerfaust/panzerfaust_camo_e3_peint"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerfaust_etat3")

ATT = {}
ATT.PrintName = "Vétérane du front"
ATT.CompactName = "Vétérane"
ATT.Description = "Une arme qui a tout traversé : peinture écaillée jusqu'au métal, rouille dans les éclats, boue séchée." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerfaust_etat4")
ATT.Category = "lbdh_skin_panzerfaust"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/panzerfaust/panzerfaust_camo_e4_peint"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerfaust_etat4")

ATT = {}
ATT.PrintName = "Dunkelgelb uni"
ATT.CompactName = "Dunkelgelb"
ATT.Description = "Peinture d'usine jaune sable foncé (RAL 7028), sans motif." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerfaust_f_dunkelgelb")
ATT.Category = "lbdh_skin_panzerfaust"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/panzerfaust/panzerfaust_camo_f_panzerfaust_dunkelgelb_peint"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerfaust_f_dunkelgelb")

ATT = {}
ATT.PrintName = "Vert olive RAL 6003"
ATT.CompactName = "Olive"
ATT.Description = "Tube peint en vert olive, livré aux unités de 1945." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerfaust_f_ral6003")
ATT.Category = "lbdh_skin_panzerfaust"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/panzerfaust/panzerfaust_camo_f_panzerfaust_ral6003_peint"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerfaust_f_ral6003")

ATT = {}
ATT.PrintName = "Chaulage d'hiver"
ATT.CompactName = "Chaux"
ATT.Description = "Lait de chaux passé à la main pour l'hiver, usé aux prises." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerfaust_f_chaux")
ATT.Category = "lbdh_skin_panzerfaust"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/panzerfaust/panzerfaust_camo_f_panzerfaust_chaux_peint"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerfaust_f_chaux")

ATT = {}
ATT.PrintName = "Achtung! Feuerstrahl!"
ATT.CompactName = "Achtung! Feuerstrahl!"
ATT.Description = "L'avertissement en rouge qui était peint sur les vrais Panzerfaust." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerfaust_p_feuerstrahl")
ATT.Category = "lbdh_skin_panzerfaust"
ATT.SortOrder = 8
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.LBDH_Skin = 0
ATT.LBDH_SkinPeint = 0
ATT.SubMaterial0 = "models/weapons/arc9_lbdh/skins/panzerfaust/p_feuerstrahl_0"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerfaust_p_feuerstrahl")

ATT = {}
ATT.PrintName = "Feuillage de chêne"
ATT.CompactName = "Chêne"
ATT.Description = "Feuilles de chêne, paille et bandes de jute nouées sur le bois : le camouflage des haies du bocage." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_feuillage")
ATT.Category = "lbdh_feuillage_k98"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/kar98k_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/kar98k.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_feuillage")

ATT = {}
ATT.PrintName = "Feuillage d'automne"
ATT.CompactName = "Automne"
ATT.Description = "Feuilles rousses et sèches glissées sous des bandes de jute : les haies normandes à l'automne 1944." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_automne")
ATT.Category = "lbdh_feuillage_k98"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/kar98k_automne_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/kar98k_automne.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_automne")

ATT = {}
ATT.PrintName = "Rameaux d'épicéa"
ATT.CompactName = "Épicéa"
ATT.Description = "Rameaux d'épicéa coupés en forêt et serrés sous la ficelle : le camouflage des Vosges et des Ardennes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_epicea")
ATT.Category = "lbdh_feuillage_k98"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/kar98k_epicea_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/kar98k_epicea.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_epicea")

ATT = {}
ATT.PrintName = "Fougères"
ATT.CompactName = "Fougères"
ATT.Description = "Fougères aigles, vertes et rousses, glissées le long du fût : les sous-bois de la forêt de Cerisy." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_fougere")
ATT.Category = "lbdh_feuillage_k98"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/kar98k_fougere_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/kar98k_fougere.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_fougere")

ATT = {}
ATT.PrintName = "Sapin sous la neige"
ATT.CompactName = "Neige"
ATT.Description = "Toile blanche et rameaux de sapin givrés : l'hiver 1944 dans les Ardennes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_neige")
ATT.Category = "lbdh_feuillage_k98"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/kar98k_neige_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/kar98k_neige.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_neige")

ATT = {}
ATT.PrintName = "Lambeaux de Zeltbahn"
ATT.CompactName = "Zeltbahn"
ATT.Description = "Toile de tente Splittertarn déchirée en bandes, enroulée sur le bois, pans qui flottent." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_zeltbahn")
ATT.Category = "lbdh_feuillage_k98"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/kar98k_zeltbahn_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/kar98k_zeltbahn.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_zeltbahn")

ATT = {}
ATT.PrintName = "Filet et raphia"
ATT.CompactName = "Tarnnetz"
ATT.Description = "Chute de filet de camouflage allemand garnie de raphia, nouée autour du bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_tarnnetz")
ATT.Category = "lbdh_feuillage_k98"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/kar98k_tarnnetz_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/kar98k_tarnnetz.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_tarnnetz")

ATT = {}
ATT.PrintName = "Feuillage de chêne"
ATT.CompactName = "Chêne"
ATT.Description = "Feuilles de chêne, paille et bandes de jute nouées sur le bois : le camouflage des haies du bocage." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_feuillage")
ATT.Category = "lbdh_feuillage_springfield"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/springfield_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/springfield.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_feuillage")

ATT = {}
ATT.PrintName = "Herbes sèches"
ATT.CompactName = "Herbes"
ATT.Description = "Touffes d'herbes sèches et de paille coincées sous des tours de ficelle : pour se fondre dans les blés et les talus." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_herbes")
ATT.Category = "lbdh_feuillage_springfield"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/springfield_herbes_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/springfield_herbes.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_herbes")

ATT = {}
ATT.PrintName = "Toile de jute"
ATT.CompactName = "Jute"
ATT.Description = "Bois emmailloté de bandes de jute en spirale, lambeaux effilochés qui pendent : casse la silhouette de l'arme." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_jute")
ATT.Category = "lbdh_feuillage_springfield"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/springfield_jute_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/springfield_jute.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_jute")

ATT = {}
ATT.PrintName = "Fougères"
ATT.CompactName = "Fougères"
ATT.Description = "Fougères aigles, vertes et rousses, glissées le long du fût : les sous-bois de la forêt de Cerisy." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_fougere")
ATT.Category = "lbdh_feuillage_springfield"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/springfield_fougere_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/springfield_fougere.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_fougere")

ATT = {}
ATT.PrintName = "Lierre grimpant"
ATT.CompactName = "Lierre"
ATT.Description = "Une liane de lierre arrachée à un mur de ferme et enroulée autour du bois, feuilles serrées." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_lierre")
ATT.Category = "lbdh_feuillage_springfield"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/springfield_lierre_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/springfield_lierre.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_lierre")

ATT = {}
ATT.PrintName = "Toile O.D. et chatterton"
ATT.CompactName = "Toile O.D."
ATT.Description = "Bandes de toile olive drab tenues par du ruban adhésif noir, à la manière des paras américains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_toile_od")
ATT.Category = "lbdh_feuillage_springfield"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/springfield_toile_od_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/springfield_toile_od.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_toile_od")

ATT = {}
ATT.PrintName = "Filet de casque garni"
ATT.CompactName = "Filet"
ATT.Description = "Filet de casque récupéré, garni de lanières de toile teinte vert et brun, comme chez les Britanniques." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_filet")
ATT.Category = "lbdh_feuillage_springfield"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/springfield_filet_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/springfield_filet.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_filet")

ATT = {}
ATT.PrintName = "Feuillage de chêne"
ATT.CompactName = "Chêne"
ATT.Description = "Feuilles de chêne, paille et bandes de jute nouées sur le bois : le camouflage des haies du bocage." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_feuillage")
ATT.Category = "lbdh_feuillage_garand"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/garand_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/garand.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_feuillage")

ATT = {}
ATT.PrintName = "Feuillage d'automne"
ATT.CompactName = "Automne"
ATT.Description = "Feuilles rousses et sèches glissées sous des bandes de jute : les haies normandes à l'automne 1944." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_automne")
ATT.Category = "lbdh_feuillage_garand"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/garand_automne_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/garand_automne.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_automne")

ATT = {}
ATT.PrintName = "Toile de jute"
ATT.CompactName = "Jute"
ATT.Description = "Bois emmailloté de bandes de jute en spirale, lambeaux effilochés qui pendent : casse la silhouette de l'arme." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_jute")
ATT.Category = "lbdh_feuillage_garand"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/garand_jute_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/garand_jute.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_jute")

ATT = {}
ATT.PrintName = "Rameaux d'épicéa"
ATT.CompactName = "Épicéa"
ATT.Description = "Rameaux d'épicéa coupés en forêt et serrés sous la ficelle : le camouflage des Vosges et des Ardennes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_epicea")
ATT.Category = "lbdh_feuillage_garand"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/garand_epicea_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/garand_epicea.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_epicea")

ATT = {}
ATT.PrintName = "Sapin sous la neige"
ATT.CompactName = "Neige"
ATT.Description = "Toile blanche et rameaux de sapin givrés : l'hiver 1944 dans les Ardennes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_neige")
ATT.Category = "lbdh_feuillage_garand"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/garand_neige_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/garand_neige.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_neige")

ATT = {}
ATT.PrintName = "Toile O.D. et chatterton"
ATT.CompactName = "Toile O.D."
ATT.Description = "Bandes de toile olive drab tenues par du ruban adhésif noir, à la manière des paras américains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_toile_od")
ATT.Category = "lbdh_feuillage_garand"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/garand_toile_od_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/garand_toile_od.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_toile_od")

ATT = {}
ATT.PrintName = "Feuillage de chêne"
ATT.CompactName = "Chêne"
ATT.Description = "Feuilles de chêne, paille et bandes de jute nouées sur le bois : le camouflage des haies du bocage." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_feuillage")
ATT.Category = "lbdh_feuillage_g43"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/g43_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/g43.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_feuillage")

ATT = {}
ATT.PrintName = "Herbes sèches"
ATT.CompactName = "Herbes"
ATT.Description = "Touffes d'herbes sèches et de paille coincées sous des tours de ficelle : pour se fondre dans les blés et les talus." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_herbes")
ATT.Category = "lbdh_feuillage_g43"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/g43_herbes_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/g43_herbes.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_herbes")

ATT = {}
ATT.PrintName = "Bandes d'hiver"
ATT.CompactName = "Hiver"
ATT.Description = "Bandes de toile blanche enroulées sur le bois pour la neige, salies par la boue et la poudre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_hiver")
ATT.Category = "lbdh_feuillage_g43"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/g43_hiver_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/g43_hiver.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_hiver")

ATT = {}
ATT.PrintName = "Lierre grimpant"
ATT.CompactName = "Lierre"
ATT.Description = "Une liane de lierre arrachée à un mur de ferme et enroulée autour du bois, feuilles serrées." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_lierre")
ATT.Category = "lbdh_feuillage_g43"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/g43_lierre_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/g43_lierre.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_lierre")

ATT = {}
ATT.PrintName = "Bruyère en fleur"
ATT.CompactName = "Bruyère"
ATT.Description = "Brins de bruyère violette coincés sous la ficelle : les landes de Bretagne et des monts d'Arrée." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_bruyere")
ATT.Category = "lbdh_feuillage_g43"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/g43_bruyere_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/g43_bruyere.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_bruyere")

ATT = {}
ATT.PrintName = "Lambeaux de Zeltbahn"
ATT.CompactName = "Zeltbahn"
ATT.Description = "Toile de tente Splittertarn déchirée en bandes, enroulée sur le bois, pans qui flottent." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_zeltbahn")
ATT.Category = "lbdh_feuillage_g43"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/g43_zeltbahn_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/g43_zeltbahn.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_zeltbahn")

ATT = {}
ATT.PrintName = "Feuillage d'automne"
ATT.CompactName = "Automne"
ATT.Description = "Feuilles rousses et sèches glissées sous des bandes de jute : les haies normandes à l'automne 1944." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g41_automne")
ATT.Category = "lbdh_feuillage_g41"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/g41_automne_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/g41_automne.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g41_automne")

ATT = {}
ATT.PrintName = "Herbes sèches"
ATT.CompactName = "Herbes"
ATT.Description = "Touffes d'herbes sèches et de paille coincées sous des tours de ficelle : pour se fondre dans les blés et les talus." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g41_herbes")
ATT.Category = "lbdh_feuillage_g41"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/g41_herbes_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/g41_herbes.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g41_herbes")

ATT = {}
ATT.PrintName = "Bandes d'hiver"
ATT.CompactName = "Hiver"
ATT.Description = "Bandes de toile blanche enroulées sur le bois pour la neige, salies par la boue et la poudre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g41_hiver")
ATT.Category = "lbdh_feuillage_g41"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/g41_hiver_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/g41_hiver.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g41_hiver")

ATT = {}
ATT.PrintName = "Lierre grimpant"
ATT.CompactName = "Lierre"
ATT.Description = "Une liane de lierre arrachée à un mur de ferme et enroulée autour du bois, feuilles serrées." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g41_lierre")
ATT.Category = "lbdh_feuillage_g41"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/g41_lierre_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/g41_lierre.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g41_lierre")

ATT = {}
ATT.PrintName = "Filet et raphia"
ATT.CompactName = "Tarnnetz"
ATT.Description = "Chute de filet de camouflage allemand garnie de raphia, nouée autour du bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g41_tarnnetz")
ATT.Category = "lbdh_feuillage_g41"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/g41_tarnnetz_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/g41_tarnnetz.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g41_tarnnetz")

ATT = {}
ATT.PrintName = "Herbes sèches"
ATT.CompactName = "Herbes"
ATT.Description = "Touffes d'herbes sèches et de paille coincées sous des tours de ficelle : pour se fondre dans les blés et les talus." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_herbes")
ATT.Category = "lbdh_feuillage_m1a1"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1a1_herbes_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1a1_herbes.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_herbes")

ATT = {}
ATT.PrintName = "Fougères"
ATT.CompactName = "Fougères"
ATT.Description = "Fougères aigles, vertes et rousses, glissées le long du fût : les sous-bois de la forêt de Cerisy." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_fougere")
ATT.Category = "lbdh_feuillage_m1a1"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1a1_fougere_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1a1_fougere.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_fougere")

ATT = {}
ATT.PrintName = "Lierre grimpant"
ATT.CompactName = "Lierre"
ATT.Description = "Une liane de lierre arrachée à un mur de ferme et enroulée autour du bois, feuilles serrées." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_lierre")
ATT.Category = "lbdh_feuillage_m1a1"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1a1_lierre_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1a1_lierre.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_lierre")

ATT = {}
ATT.PrintName = "Sapin sous la neige"
ATT.CompactName = "Neige"
ATT.Description = "Toile blanche et rameaux de sapin givrés : l'hiver 1944 dans les Ardennes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_neige")
ATT.Category = "lbdh_feuillage_m1a1"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1a1_neige_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1a1_neige.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_neige")

ATT = {}
ATT.PrintName = "Toile O.D. et chatterton"
ATT.CompactName = "Toile O.D."
ATT.Description = "Bandes de toile olive drab tenues par du ruban adhésif noir, à la manière des paras américains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_toile_od")
ATT.Category = "lbdh_feuillage_m1a1"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1a1_toile_od_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1a1_toile_od.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_toile_od")

ATT = {}
ATT.PrintName = "Filet de casque garni"
ATT.CompactName = "Filet"
ATT.Description = "Filet de casque récupéré, garni de lanières de toile teinte vert et brun, comme chez les Britanniques." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_filet")
ATT.Category = "lbdh_feuillage_m1a1"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1a1_filet_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1a1_filet.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_filet")

ATT = {}
ATT.PrintName = "Feuillage d'automne"
ATT.CompactName = "Automne"
ATT.Description = "Feuilles rousses et sèches glissées sous des bandes de jute : les haies normandes à l'automne 1944." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_automne")
ATT.Category = "lbdh_feuillage_stg44"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/stg44_automne_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/stg44_automne.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_automne")

ATT = {}
ATT.PrintName = "Bandes d'hiver"
ATT.CompactName = "Hiver"
ATT.Description = "Bandes de toile blanche enroulées sur le bois pour la neige, salies par la boue et la poudre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_hiver")
ATT.Category = "lbdh_feuillage_stg44"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/stg44_hiver_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/stg44_hiver.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_hiver")

ATT = {}
ATT.PrintName = "Rameaux d'épicéa"
ATT.CompactName = "Épicéa"
ATT.Description = "Rameaux d'épicéa coupés en forêt et serrés sous la ficelle : le camouflage des Vosges et des Ardennes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_epicea")
ATT.Category = "lbdh_feuillage_stg44"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/stg44_epicea_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/stg44_epicea.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_epicea")

ATT = {}
ATT.PrintName = "Fougères"
ATT.CompactName = "Fougères"
ATT.Description = "Fougères aigles, vertes et rousses, glissées le long du fût : les sous-bois de la forêt de Cerisy." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_fougere")
ATT.Category = "lbdh_feuillage_stg44"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/stg44_fougere_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/stg44_fougere.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_fougere")

ATT = {}
ATT.PrintName = "Lierre grimpant"
ATT.CompactName = "Lierre"
ATT.Description = "Une liane de lierre arrachée à un mur de ferme et enroulée autour du bois, feuilles serrées." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_lierre")
ATT.Category = "lbdh_feuillage_stg44"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/stg44_lierre_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/stg44_lierre.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_lierre")

ATT = {}
ATT.PrintName = "Sapin sous la neige"
ATT.CompactName = "Neige"
ATT.Description = "Toile blanche et rameaux de sapin givrés : l'hiver 1944 dans les Ardennes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_neige")
ATT.Category = "lbdh_feuillage_stg44"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/stg44_neige_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/stg44_neige.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_neige")

ATT = {}
ATT.PrintName = "Lambeaux de Zeltbahn"
ATT.CompactName = "Zeltbahn"
ATT.Description = "Toile de tente Splittertarn déchirée en bandes, enroulée sur le bois, pans qui flottent." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_zeltbahn")
ATT.Category = "lbdh_feuillage_stg44"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/stg44_zeltbahn_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/stg44_zeltbahn.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_zeltbahn")

ATT = {}
ATT.PrintName = "Feuillage de chêne"
ATT.CompactName = "Chêne"
ATT.Description = "Feuilles de chêne, paille et bandes de jute nouées sur le bois : le camouflage des haies du bocage." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mkb42w_feuillage")
ATT.Category = "lbdh_feuillage_mkb42w"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mkb42w_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mkb42w.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mkb42w_feuillage")

ATT = {}
ATT.PrintName = "Bandes d'hiver"
ATT.CompactName = "Hiver"
ATT.Description = "Bandes de toile blanche enroulées sur le bois pour la neige, salies par la boue et la poudre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mkb42w_hiver")
ATT.Category = "lbdh_feuillage_mkb42w"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mkb42w_hiver_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mkb42w_hiver.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mkb42w_hiver")

ATT = {}
ATT.PrintName = "Rameaux d'épicéa"
ATT.CompactName = "Épicéa"
ATT.Description = "Rameaux d'épicéa coupés en forêt et serrés sous la ficelle : le camouflage des Vosges et des Ardennes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mkb42w_epicea")
ATT.Category = "lbdh_feuillage_mkb42w"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mkb42w_epicea_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mkb42w_epicea.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mkb42w_epicea")

ATT = {}
ATT.PrintName = "Sapin sous la neige"
ATT.CompactName = "Neige"
ATT.Description = "Toile blanche et rameaux de sapin givrés : l'hiver 1944 dans les Ardennes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mkb42w_neige")
ATT.Category = "lbdh_feuillage_mkb42w"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mkb42w_neige_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mkb42w_neige.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mkb42w_neige")

ATT = {}
ATT.PrintName = "Lambeaux de Zeltbahn"
ATT.CompactName = "Zeltbahn"
ATT.Description = "Toile de tente Splittertarn déchirée en bandes, enroulée sur le bois, pans qui flottent." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mkb42w_zeltbahn")
ATT.Category = "lbdh_feuillage_mkb42w"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mkb42w_zeltbahn_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mkb42w_zeltbahn.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mkb42w_zeltbahn")

ATT = {}
ATT.PrintName = "Feuillage d'automne"
ATT.CompactName = "Automne"
ATT.Description = "Feuilles rousses et sèches glissées sous des bandes de jute : les haies normandes à l'automne 1944." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_automne")
ATT.Category = "lbdh_feuillage_ithaca"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/ithaca_automne_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/ithaca_automne.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_automne")

ATT = {}
ATT.PrintName = "Toile de jute"
ATT.CompactName = "Jute"
ATT.Description = "Bois emmailloté de bandes de jute en spirale, lambeaux effilochés qui pendent : casse la silhouette de l'arme." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_jute")
ATT.Category = "lbdh_feuillage_ithaca"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/ithaca_jute_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/ithaca_jute.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_jute")

ATT = {}
ATT.PrintName = "Rameaux d'épicéa"
ATT.CompactName = "Épicéa"
ATT.Description = "Rameaux d'épicéa coupés en forêt et serrés sous la ficelle : le camouflage des Vosges et des Ardennes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_epicea")
ATT.Category = "lbdh_feuillage_ithaca"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/ithaca_epicea_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/ithaca_epicea.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_epicea")

ATT = {}
ATT.PrintName = "Fougères"
ATT.CompactName = "Fougères"
ATT.Description = "Fougères aigles, vertes et rousses, glissées le long du fût : les sous-bois de la forêt de Cerisy." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_fougere")
ATT.Category = "lbdh_feuillage_ithaca"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/ithaca_fougere_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/ithaca_fougere.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_fougere")

ATT = {}
ATT.PrintName = "Bruyère en fleur"
ATT.CompactName = "Bruyère"
ATT.Description = "Brins de bruyère violette coincés sous la ficelle : les landes de Bretagne et des monts d'Arrée." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_bruyere")
ATT.Category = "lbdh_feuillage_ithaca"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/ithaca_bruyere_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/ithaca_bruyere.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_bruyere")

ATT = {}
ATT.PrintName = "Toile O.D. et chatterton"
ATT.CompactName = "Toile O.D."
ATT.Description = "Bandes de toile olive drab tenues par du ruban adhésif noir, à la manière des paras américains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_toile_od")
ATT.Category = "lbdh_feuillage_ithaca"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/ithaca_toile_od_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/ithaca_toile_od.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_toile_od")

ATT = {}
ATT.PrintName = "Filet de casque garni"
ATT.CompactName = "Filet"
ATT.Description = "Filet de casque récupéré, garni de lanières de toile teinte vert et brun, comme chez les Britanniques." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_filet")
ATT.Category = "lbdh_feuillage_ithaca"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/ithaca_filet_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/ithaca_filet.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_filet")

ATT = {}
ATT.PrintName = "Feuillage de chêne"
ATT.CompactName = "Chêne"
ATT.Description = "Feuilles de chêne, paille et bandes de jute nouées sur le bois : le camouflage des haies du bocage." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_feuillage")
ATT.Category = "lbdh_feuillage_thompson"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_feuillage")

ATT = {}
ATT.PrintName = "Feuillage d'automne"
ATT.CompactName = "Automne"
ATT.Description = "Feuilles rousses et sèches glissées sous des bandes de jute : les haies normandes à l'automne 1944." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_automne")
ATT.Category = "lbdh_feuillage_thompson"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_automne_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_automne.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_automne")

ATT = {}
ATT.PrintName = "Toile de jute"
ATT.CompactName = "Jute"
ATT.Description = "Bois emmailloté de bandes de jute en spirale, lambeaux effilochés qui pendent : casse la silhouette de l'arme." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_jute")
ATT.Category = "lbdh_feuillage_thompson"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_jute_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_jute.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_jute")

ATT = {}
ATT.PrintName = "Sapin sous la neige"
ATT.CompactName = "Neige"
ATT.Description = "Toile blanche et rameaux de sapin givrés : l'hiver 1944 dans les Ardennes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_neige")
ATT.Category = "lbdh_feuillage_thompson"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_neige_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_neige.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_neige")

ATT = {}
ATT.PrintName = "Toile O.D. et chatterton"
ATT.CompactName = "Toile O.D."
ATT.Description = "Bandes de toile olive drab tenues par du ruban adhésif noir, à la manière des paras américains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_toile_od")
ATT.Category = "lbdh_feuillage_thompson"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_toile_od_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_toile_od.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_toile_od")

ATT = {}
ATT.PrintName = "Filet de casque garni"
ATT.CompactName = "Filet"
ATT.Description = "Filet de casque récupéré, garni de lanières de toile teinte vert et brun, comme chez les Britanniques." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_filet")
ATT.Category = "lbdh_feuillage_thompson"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_filet_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_filet.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_filet")

ATT = {}
ATT.PrintName = "Herbes sèches"
ATT.CompactName = "Herbes"
ATT.Description = "Touffes d'herbes sèches et de paille coincées sous des tours de ficelle : pour se fondre dans les blés et les talus." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_herbes")
ATT.Category = "lbdh_feuillage_tommy"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_herbes_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_herbes.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_herbes")

ATT = {}
ATT.PrintName = "Toile de jute"
ATT.CompactName = "Jute"
ATT.Description = "Bois emmailloté de bandes de jute en spirale, lambeaux effilochés qui pendent : casse la silhouette de l'arme." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_jute")
ATT.Category = "lbdh_feuillage_tommy"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_jute_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_jute.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_jute")

ATT = {}
ATT.PrintName = "Rameaux d'épicéa"
ATT.CompactName = "Épicéa"
ATT.Description = "Rameaux d'épicéa coupés en forêt et serrés sous la ficelle : le camouflage des Vosges et des Ardennes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_epicea")
ATT.Category = "lbdh_feuillage_tommy"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_epicea_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_epicea.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_epicea")

ATT = {}
ATT.PrintName = "Lierre grimpant"
ATT.CompactName = "Lierre"
ATT.Description = "Une liane de lierre arrachée à un mur de ferme et enroulée autour du bois, feuilles serrées." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_lierre")
ATT.Category = "lbdh_feuillage_tommy"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_lierre_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_lierre.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_lierre")

ATT = {}
ATT.PrintName = "Bruyère en fleur"
ATT.CompactName = "Bruyère"
ATT.Description = "Brins de bruyère violette coincés sous la ficelle : les landes de Bretagne et des monts d'Arrée." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_bruyere")
ATT.Category = "lbdh_feuillage_tommy"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_bruyere_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_bruyere.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_bruyere")

ATT = {}
ATT.PrintName = "Sapin sous la neige"
ATT.CompactName = "Neige"
ATT.Description = "Toile blanche et rameaux de sapin givrés : l'hiver 1944 dans les Ardennes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_neige")
ATT.Category = "lbdh_feuillage_tommy"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_neige_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_neige.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_neige")

ATT = {}
ATT.PrintName = "Filet de casque garni"
ATT.CompactName = "Filet"
ATT.Description = "Filet de casque récupéré, garni de lanières de toile teinte vert et brun, comme chez les Britanniques." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_filet")
ATT.Category = "lbdh_feuillage_tommy"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_filet_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_filet.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_filet")

ATT = {}
ATT.PrintName = "Feuillage de chêne"
ATT.CompactName = "Chêne"
ATT.Description = "Feuilles de chêne, paille et bandes de jute nouées sur le bois : le camouflage des haies du bocage." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp34_feuillage")
ATT.Category = "lbdh_feuillage_mp34"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mp34_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mp34.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp34_feuillage")

ATT = {}
ATT.PrintName = "Lierre grimpant"
ATT.CompactName = "Lierre"
ATT.Description = "Une liane de lierre arrachée à un mur de ferme et enroulée autour du bois, feuilles serrées." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp34_lierre")
ATT.Category = "lbdh_feuillage_mp34"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mp34_lierre_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mp34_lierre.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp34_lierre")

ATT = {}
ATT.PrintName = "Sapin sous la neige"
ATT.CompactName = "Neige"
ATT.Description = "Toile blanche et rameaux de sapin givrés : l'hiver 1944 dans les Ardennes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp34_neige")
ATT.Category = "lbdh_feuillage_mp34"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mp34_neige_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mp34_neige.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp34_neige")

ATT = {}
ATT.PrintName = "Lambeaux de Zeltbahn"
ATT.CompactName = "Zeltbahn"
ATT.Description = "Toile de tente Splittertarn déchirée en bandes, enroulée sur le bois, pans qui flottent." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp34_zeltbahn")
ATT.Category = "lbdh_feuillage_mp34"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mp34_zeltbahn_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mp34_zeltbahn.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp34_zeltbahn")

ATT = {}
ATT.PrintName = "Filet et raphia"
ATT.CompactName = "Tarnnetz"
ATT.Description = "Chute de filet de camouflage allemand garnie de raphia, nouée autour du bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp34_tarnnetz")
ATT.Category = "lbdh_feuillage_mp34"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mp34_tarnnetz_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mp34_tarnnetz.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp34_tarnnetz")

ATT = {}
ATT.PrintName = "Feuillage d'automne"
ATT.CompactName = "Automne"
ATT.Description = "Feuilles rousses et sèches glissées sous des bandes de jute : les haies normandes à l'automne 1944." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_carbine_automne")
ATT.Category = "lbdh_feuillage_c96_carbine"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/c96_carbine_automne_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/c96_carbine_automne.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_carbine_automne")

ATT = {}
ATT.PrintName = "Lierre grimpant"
ATT.CompactName = "Lierre"
ATT.Description = "Une liane de lierre arrachée à un mur de ferme et enroulée autour du bois, feuilles serrées." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_carbine_lierre")
ATT.Category = "lbdh_feuillage_c96_carbine"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/c96_carbine_lierre_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/c96_carbine_lierre.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_carbine_lierre")

ATT = {}
ATT.PrintName = "Bruyère en fleur"
ATT.CompactName = "Bruyère"
ATT.Description = "Brins de bruyère violette coincés sous la ficelle : les landes de Bretagne et des monts d'Arrée." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_carbine_bruyere")
ATT.Category = "lbdh_feuillage_c96_carbine"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/c96_carbine_bruyere_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/c96_carbine_bruyere.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_carbine_bruyere")

ATT = {}
ATT.PrintName = "Lambeaux de Zeltbahn"
ATT.CompactName = "Zeltbahn"
ATT.Description = "Toile de tente Splittertarn déchirée en bandes, enroulée sur le bois, pans qui flottent." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_carbine_zeltbahn")
ATT.Category = "lbdh_feuillage_c96_carbine"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/c96_carbine_zeltbahn_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/c96_carbine_zeltbahn.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_carbine_zeltbahn")

ATT = {}
ATT.PrintName = "Filet et raphia"
ATT.CompactName = "Tarnnetz"
ATT.Description = "Chute de filet de camouflage allemand garnie de raphia, nouée autour du bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_carbine_tarnnetz")
ATT.Category = "lbdh_feuillage_c96_carbine"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/c96_carbine_tarnnetz_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/c96_carbine_tarnnetz.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_carbine_tarnnetz")

ATT = {}
ATT.PrintName = "Feuillage de chêne"
ATT.CompactName = "Chêne"
ATT.Description = "Feuilles de chêne, paille et bandes de jute nouées sur le bois : le camouflage des haies du bocage." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_feuillage")
ATT.Category = "lbdh_feuillage_bar"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/bar_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/bar.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_feuillage")

ATT = {}
ATT.PrintName = "Feuillage d'automne"
ATT.CompactName = "Automne"
ATT.Description = "Feuilles rousses et sèches glissées sous des bandes de jute : les haies normandes à l'automne 1944." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_automne")
ATT.Category = "lbdh_feuillage_bar"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/bar_automne_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/bar_automne.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_automne")

ATT = {}
ATT.PrintName = "Toile de jute"
ATT.CompactName = "Jute"
ATT.Description = "Bois emmailloté de bandes de jute en spirale, lambeaux effilochés qui pendent : casse la silhouette de l'arme." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_jute")
ATT.Category = "lbdh_feuillage_bar"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/bar_jute_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/bar_jute.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_jute")

ATT = {}
ATT.PrintName = "Fougères"
ATT.CompactName = "Fougères"
ATT.Description = "Fougères aigles, vertes et rousses, glissées le long du fût : les sous-bois de la forêt de Cerisy." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_fougere")
ATT.Category = "lbdh_feuillage_bar"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/bar_fougere_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/bar_fougere.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_fougere")

ATT = {}
ATT.PrintName = "Toile O.D. et chatterton"
ATT.CompactName = "Toile O.D."
ATT.Description = "Bandes de toile olive drab tenues par du ruban adhésif noir, à la manière des paras américains." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_toile_od")
ATT.Category = "lbdh_feuillage_bar"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/bar_toile_od_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/bar_toile_od.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_toile_od")

ATT = {}
ATT.PrintName = "Filet de casque garni"
ATT.CompactName = "Filet"
ATT.Description = "Filet de casque récupéré, garni de lanières de toile teinte vert et brun, comme chez les Britanniques." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_filet")
ATT.Category = "lbdh_feuillage_bar"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/bar_filet_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/bar_filet.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_filet")

ATT = {}
ATT.PrintName = "Bandes d'hiver"
ATT.CompactName = "Hiver"
ATT.Description = "Bandes de toile blanche enroulées sur le bois pour la neige, salies par la boue et la poudre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg34_hiver")
ATT.Category = "lbdh_feuillage_mg34"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mg34_hiver_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mg34_hiver.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg34_hiver")

ATT = {}
ATT.PrintName = "Fougères"
ATT.CompactName = "Fougères"
ATT.Description = "Fougères aigles, vertes et rousses, glissées le long du fût : les sous-bois de la forêt de Cerisy." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg34_fougere")
ATT.Category = "lbdh_feuillage_mg34"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mg34_fougere_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mg34_fougere.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg34_fougere")

ATT = {}
ATT.PrintName = "Lierre grimpant"
ATT.CompactName = "Lierre"
ATT.Description = "Une liane de lierre arrachée à un mur de ferme et enroulée autour du bois, feuilles serrées." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg34_lierre")
ATT.Category = "lbdh_feuillage_mg34"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mg34_lierre_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mg34_lierre.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg34_lierre")

ATT = {}
ATT.PrintName = "Bruyère en fleur"
ATT.CompactName = "Bruyère"
ATT.Description = "Brins de bruyère violette coincés sous la ficelle : les landes de Bretagne et des monts d'Arrée." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg34_bruyere")
ATT.Category = "lbdh_feuillage_mg34"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mg34_bruyere_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mg34_bruyere.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg34_bruyere")

ATT = {}
ATT.PrintName = "Sapin sous la neige"
ATT.CompactName = "Neige"
ATT.Description = "Toile blanche et rameaux de sapin givrés : l'hiver 1944 dans les Ardennes." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg34_neige")
ATT.Category = "lbdh_feuillage_mg34"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mg34_neige_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mg34_neige.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg34_neige")

ATT = {}
ATT.PrintName = "Filet et raphia"
ATT.CompactName = "Tarnnetz"
ATT.Description = "Chute de filet de camouflage allemand garnie de raphia, nouée autour du bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg34_tarnnetz")
ATT.Category = "lbdh_feuillage_mg34"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mg34_tarnnetz_vue.mdl" -- vue a la premiere personne : sous la ligne de mire
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mg34_tarnnetz.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg34_tarnnetz")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Onze encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_m_de_tally")
ATT.Category = "lbdh_marquage_k98"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/kar98k_de_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/kar98k_de_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_m_de_tally")

ATT = {}
ATT.PrintName = "21. Panzer-Division"
ATT.CompactName = "21. Pz"
ATT.Description = "Le « D » barré de la 21e division blindée, face aux Britanniques devant Caen." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_m_de_21pz")
ATT.Category = "lbdh_marquage_k98"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/kar98k_de_21pz.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/kar98k_de_21pz.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_m_de_21pz")

ATT = {}
ATT.PrintName = "Panzer-Lehr-Division"
ATT.CompactName = "Lehr"
ATT.Description = "Le « L » blanc de la Panzer-Lehr, en Normandie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_m_de_lehr")
ATT.Category = "lbdh_marquage_k98"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/kar98k_de_lehr.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/kar98k_de_lehr.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_m_de_lehr")

ATT = {}
ATT.PrintName = "Edelweiss"
ATT.CompactName = "Edelweiss"
ATT.Description = "La fleur des troupes de montagne, les Gebirgsjäger." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_m_de_edelweiss")
ATT.Category = "lbdh_marquage_k98"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/kar98k_de_edelweiss.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/kar98k_de_edelweiss.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_m_de_edelweiss")

ATT = {}
ATT.PrintName = "Hans 43"
ATT.CompactName = "Hans 43"
ATT.Description = "Un prénom et une année gravés au couteau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_m_de_nom")
ATT.Category = "lbdh_marquage_k98"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/kar98k_de_nom.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/kar98k_de_nom.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_m_de_nom")

ATT = {}
ATT.PrintName = "Großdeutschland et encoches"
ATT.CompactName = "GD +"
ATT.Description = "Le casque de la Großdeutschland et les encoches d'un vétéran du front de l'Est." .. RESERVE
ATT.Icon = Icone("lbdh_skin_k98_m_de_gd_tally")
ATT.Category = "lbdh_marquage_k98"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/kar98k_de_gd_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/kar98k_de_gd_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_k98_m_de_gd_tally")

ATT = {}
ATT.PrintName = "Numéro de râtelier"
ATT.CompactName = "N° 37"
ATT.Description = "Numéro d'arme peint au pochoir pour le râtelier de la compagnie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_m_us_rack")
ATT.Category = "lbdh_marquage_springfield"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/springfield_us_rack.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/springfield_us_rack.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_m_us_rack")

ATT = {}
ATT.PrintName = "Poinçons d'arsenal"
ATT.CompactName = "Poinçons"
ATT.Description = "Cartouche « S.A. / G.H.S. » et bombe enflammée de l'Ordnance frappés à l'encre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_m_us_cartouche")
ATT.Category = "lbdh_marquage_springfield"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/springfield_us_cartouche.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/springfield_us_cartouche.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_m_us_cartouche")

ATT = {}
ATT.PrintName = "Betty"
ATT.CompactName = "Betty"
ATT.Description = "Le prénom de la fiancée restée au pays, gravé au couteau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_m_us_nom")
ATT.Category = "lbdh_marquage_springfield"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/springfield_us_nom.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/springfield_us_nom.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_m_us_nom")

ATT = {}
ATT.PrintName = "2e bataillon de Rangers"
ATT.CompactName = "Rangers"
ATT.Description = "Le losange des Rangers qui ont escaladé la pointe du Hoc." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_m_us_ranger")
ATT.Category = "lbdh_marquage_springfield"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/springfield_us_ranger.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/springfield_us_ranger.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_m_us_ranger")

ATT = {}
ATT.PrintName = "3e division d'infanterie"
ATT.CompactName = "3e DI"
ATT.Description = "Les trois bandes blanches de la « Rock of the Marne », d'Anzio à la Provence." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_m_us_3id")
ATT.Category = "lbdh_marquage_springfield"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/springfield_us_3id.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/springfield_us_3id.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_m_us_3id")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Treize encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_m_us_tally")
ATT.Category = "lbdh_marquage_springfield"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/springfield_us_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/springfield_us_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_m_us_tally")

ATT = {}
ATT.PrintName = "2e division blindée"
ATT.CompactName = "2e DB US"
ATT.Description = "Le triangle « Hell on Wheels » de la 2e division blindée américaine." .. RESERVE
ATT.Icon = Icone("lbdh_skin_springfield_m_us_2ad")
ATT.Category = "lbdh_marquage_springfield"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/springfield_us_2ad.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/springfield_us_2ad.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_springfield_m_us_2ad")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Treize encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_m_us_tally")
ATT.Category = "lbdh_marquage_garand"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/garand_us_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/garand_us_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_m_us_tally")

ATT = {}
ATT.PrintName = "Big Red One"
ATT.CompactName = "1re DI"
ATT.Description = "Insigne de la 1re division d'infanterie américaine peint sur l'arme : Omaha Beach, 6 juin 1944." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_m_us_bro")
ATT.Category = "lbdh_marquage_garand"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/garand_us_bro.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/garand_us_bro.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_m_us_bro")

ATT = {}
ATT.PrintName = "29e division « Blue and Gray »"
ATT.CompactName = "29e DI"
ATT.Description = "Le monad bleu et gris de la 29e division d'infanterie, débarquée à Omaha Beach." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_m_us_29")
ATT.Category = "lbdh_marquage_garand"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/garand_us_29.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/garand_us_29.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_m_us_29")

ATT = {}
ATT.PrintName = "4e division « Ivy »"
ATT.CompactName = "4e DI"
ATT.Description = "Les quatre feuilles de lierre de la 4e division d'infanterie, débarquée à Utah Beach." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_m_us_4id")
ATT.Category = "lbdh_marquage_garand"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/garand_us_4id.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/garand_us_4id.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_m_us_4id")

ATT = {}
ATT.PrintName = "Normandy 44"
ATT.CompactName = "Normandy"
ATT.Description = "Souvenir gravé au couteau après le débarquement." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_m_us_normandy")
ATT.Category = "lbdh_marquage_garand"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/garand_us_normandy.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/garand_us_normandy.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_m_us_normandy")

ATT = {}
ATT.PrintName = "Big Red One et encoches"
ATT.CompactName = "1re DI +"
ATT.Description = "L'insigne de la 1re division et les encoches d'un vétéran d'Afrique du Nord, de Sicile et de Normandie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_garand_m_us_bro_tally")
ATT.Category = "lbdh_marquage_garand"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/garand_us_bro_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/garand_us_bro_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_garand_m_us_bro_tally")

ATT = {}
ATT.PrintName = "Numéro de compagnie"
ATT.CompactName = "3./Kp."
ATT.Description = "Numéro d'arme et de compagnie peint au pochoir." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_m_de_rack")
ATT.Category = "lbdh_marquage_g43"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/g43_de_rack.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/g43_de_rack.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_m_de_rack")

ATT = {}
ATT.PrintName = "Poinçon de réception"
ATT.CompactName = "WaA"
ATT.Description = "Poinçon du Waffenamt « WaA 214 » et code d'usine frappés à l'encre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_m_de_waa")
ATT.Category = "lbdh_marquage_g43"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/g43_de_waa.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/g43_de_waa.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_m_de_waa")

ATT = {}
ATT.PrintName = "2. Panzer-Division"
ATT.CompactName = "2. Pz"
ATT.Description = "Le trident de la 2e division blindée de Vienne." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_m_de_2pz")
ATT.Category = "lbdh_marquage_g43"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/g43_de_2pz.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/g43_de_2pz.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_m_de_2pz")

ATT = {}
ATT.PrintName = "Windhund"
ATT.CompactName = "Windhund"
ATT.Description = "Le lévrier de la 116. Panzer-Division, de la Normandie à Aix-la-Chapelle." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_m_de_116")
ATT.Category = "lbdh_marquage_g43"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/g43_de_116.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/g43_de_116.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_m_de_116")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Onze encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_m_de_tally")
ATT.Category = "lbdh_marquage_g43"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/g43_de_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/g43_de_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_m_de_tally")

ATT = {}
ATT.PrintName = "Grete"
ATT.CompactName = "Grete"
ATT.Description = "Un cœur et le prénom d'une fiancée gravés au couteau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_g43_m_de_grete")
ATT.Category = "lbdh_marquage_g43"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/g43_de_grete.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/g43_de_grete.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_g43_m_de_grete")

ATT = {}
ATT.PrintName = "Poinçons d'arsenal"
ATT.CompactName = "Poinçons"
ATT.Description = "Cartouche « S.A. / G.H.S. » et bombe enflammée de l'Ordnance frappés à l'encre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_m_us_cartouche")
ATT.Category = "lbdh_marquage_m1a1"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1a1_us_cartouche.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1a1_us_cartouche.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_m_us_cartouche")

ATT = {}
ATT.PrintName = "Lucky Lady"
ATT.CompactName = "Lucky Lady"
ATT.Description = "Nom de baptême peint à la main, comme sur le nez des bombardiers." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_m_us_pinup")
ATT.Category = "lbdh_marquage_m1a1"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1a1_us_pinup.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1a1_us_pinup.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_m_us_pinup")

ATT = {}
ATT.PrintName = "2e division blindée"
ATT.CompactName = "2e DB US"
ATT.Description = "Le triangle « Hell on Wheels » de la 2e division blindée américaine." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_m_us_2ad")
ATT.Category = "lbdh_marquage_m1a1"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1a1_us_2ad.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1a1_us_2ad.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_m_us_2ad")

ATT = {}
ATT.PrintName = "3e division d'infanterie"
ATT.CompactName = "3e DI"
ATT.Description = "Les trois bandes blanches de la « Rock of the Marne », d'Anzio à la Provence." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_m_us_3id")
ATT.Category = "lbdh_marquage_m1a1"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1a1_us_3id.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1a1_us_3id.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_m_us_3id")

ATT = {}
ATT.PrintName = "29e division « Blue and Gray »"
ATT.CompactName = "29e DI"
ATT.Description = "Le monad bleu et gris de la 29e division d'infanterie, débarquée à Omaha Beach." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1a1_m_us_29")
ATT.Category = "lbdh_marquage_m1a1"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1a1_us_29.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1a1_us_29.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1a1_m_us_29")

ATT = {}
ATT.PrintName = "Numéro de compagnie"
ATT.CompactName = "3./Kp."
ATT.Description = "Numéro d'arme et de compagnie peint au pochoir." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_m_de_rack")
ATT.Category = "lbdh_marquage_stg44"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/stg44_de_rack.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/stg44_de_rack.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_m_de_rack")

ATT = {}
ATT.PrintName = "Poinçon de réception"
ATT.CompactName = "WaA"
ATT.Description = "Poinçon du Waffenamt « WaA 214 » et code d'usine frappés à l'encre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_m_de_waa")
ATT.Category = "lbdh_marquage_stg44"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/stg44_de_waa.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/stg44_de_waa.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_m_de_waa")

ATT = {}
ATT.PrintName = "Großdeutschland"
ATT.CompactName = "GD"
ATT.Description = "Le casque blanc de la division Großdeutschland." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_m_de_gd")
ATT.Category = "lbdh_marquage_stg44"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/stg44_de_gd.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/stg44_de_gd.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_m_de_gd")

ATT = {}
ATT.PrintName = "Windhund"
ATT.CompactName = "Windhund"
ATT.Description = "Le lévrier de la 116. Panzer-Division, de la Normandie à Aix-la-Chapelle." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_m_de_116")
ATT.Category = "lbdh_marquage_stg44"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/stg44_de_116.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/stg44_de_116.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_m_de_116")

ATT = {}
ATT.PrintName = "21. Panzer-Division"
ATT.CompactName = "21. Pz"
ATT.Description = "Le « D » barré de la 21e division blindée, face aux Britanniques devant Caen." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_m_de_21pz")
ATT.Category = "lbdh_marquage_stg44"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/stg44_de_21pz.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/stg44_de_21pz.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_m_de_21pz")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Onze encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_m_de_tally")
ATT.Category = "lbdh_marquage_stg44"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/stg44_de_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/stg44_de_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_m_de_tally")

ATT = {}
ATT.PrintName = "Großdeutschland et encoches"
ATT.CompactName = "GD +"
ATT.Description = "Le casque de la Großdeutschland et les encoches d'un vétéran du front de l'Est." .. RESERVE
ATT.Icon = Icone("lbdh_skin_stg44_m_de_gd_tally")
ATT.Category = "lbdh_marquage_stg44"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/stg44_de_gd_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/stg44_de_gd_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_stg44_m_de_gd_tally")

ATT = {}
ATT.PrintName = "Großdeutschland"
ATT.CompactName = "GD"
ATT.Description = "Le casque blanc de la division Großdeutschland." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mkb42w_m_de_gd")
ATT.Category = "lbdh_marquage_mkb42w"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mkb42w_de_gd.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mkb42w_de_gd.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mkb42w_m_de_gd")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Onze encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mkb42w_m_de_tally")
ATT.Category = "lbdh_marquage_mkb42w"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mkb42w_de_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mkb42w_de_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mkb42w_m_de_tally")

ATT = {}
ATT.PrintName = "Hans 43"
ATT.CompactName = "Hans 43"
ATT.Description = "Un prénom et une année gravés au couteau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mkb42w_m_de_nom")
ATT.Category = "lbdh_marquage_mkb42w"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mkb42w_de_nom.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mkb42w_de_nom.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mkb42w_m_de_nom")

ATT = {}
ATT.PrintName = "Numéro de râtelier"
ATT.CompactName = "N° 37"
ATT.Description = "Numéro d'arme peint au pochoir pour le râtelier de la compagnie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_m_us_rack")
ATT.Category = "lbdh_marquage_ithaca"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/ithaca_us_rack.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/ithaca_us_rack.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_m_us_rack")

ATT = {}
ATT.PrintName = "Betty"
ATT.CompactName = "Betty"
ATT.Description = "Le prénom de la fiancée restée au pays, gravé au couteau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_m_us_nom")
ATT.Category = "lbdh_marquage_ithaca"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/ithaca_us_nom.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/ithaca_us_nom.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_m_us_nom")

ATT = {}
ATT.PrintName = "2e bataillon de Rangers"
ATT.CompactName = "Rangers"
ATT.Description = "Le losange des Rangers qui ont escaladé la pointe du Hoc." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_m_us_ranger")
ATT.Category = "lbdh_marquage_ithaca"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/ithaca_us_ranger.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/ithaca_us_ranger.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_m_us_ranger")

ATT = {}
ATT.PrintName = "3e division d'infanterie"
ATT.CompactName = "3e DI"
ATT.Description = "Les trois bandes blanches de la « Rock of the Marne », d'Anzio à la Provence." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_m_us_3id")
ATT.Category = "lbdh_marquage_ithaca"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/ithaca_us_3id.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/ithaca_us_3id.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_m_us_3id")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Treize encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_m_us_tally")
ATT.Category = "lbdh_marquage_ithaca"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/ithaca_us_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/ithaca_us_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_m_us_tally")

ATT = {}
ATT.PrintName = "Normandy 44"
ATT.CompactName = "Normandy"
ATT.Description = "Souvenir gravé au couteau après le débarquement." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ithaca_m_us_normandy")
ATT.Category = "lbdh_marquage_ithaca"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/ithaca_us_normandy.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/ithaca_us_normandy.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ithaca_m_us_normandy")

ATT = {}
ATT.PrintName = "Numéro de râtelier"
ATT.CompactName = "N° 37"
ATT.Description = "Numéro d'arme peint au pochoir pour le râtelier de la compagnie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_m_us_rack")
ATT.Category = "lbdh_marquage_thompson"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_us_rack.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_us_rack.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_m_us_rack")

ATT = {}
ATT.PrintName = "2e bataillon de Rangers"
ATT.CompactName = "Rangers"
ATT.Description = "Le losange des Rangers qui ont escaladé la pointe du Hoc." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_m_us_ranger")
ATT.Category = "lbdh_marquage_thompson"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_us_ranger.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_us_ranger.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_m_us_ranger")

ATT = {}
ATT.PrintName = "Big Red One"
ATT.CompactName = "1re DI"
ATT.Description = "Insigne de la 1re division d'infanterie américaine peint sur l'arme : Omaha Beach, 6 juin 1944." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_m_us_bro")
ATT.Category = "lbdh_marquage_thompson"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_us_bro.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_us_bro.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_m_us_bro")

ATT = {}
ATT.PrintName = "Lucky Lady"
ATT.CompactName = "Lucky Lady"
ATT.Description = "Nom de baptême peint à la main, comme sur le nez des bombardiers." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_m_us_pinup")
ATT.Category = "lbdh_marquage_thompson"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_us_pinup.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_us_pinup.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_m_us_pinup")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Treize encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_m_us_tally")
ATT.Category = "lbdh_marquage_thompson"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_us_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_us_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_m_us_tally")

ATT = {}
ATT.PrintName = "Normandy 44"
ATT.CompactName = "Normandy"
ATT.Description = "Souvenir gravé au couteau après le débarquement." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_m_us_normandy")
ATT.Category = "lbdh_marquage_thompson"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_us_normandy.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_us_normandy.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_m_us_normandy")

ATT = {}
ATT.PrintName = "82e Airborne"
ATT.CompactName = "82e"
ATT.Description = "Insigne « All American » de la 82e division aéroportée, larguée sur Sainte-Mère-Église." .. RESERVE
ATT.Icon = Icone("lbdh_skin_thompson_m_us_82")
ATT.Category = "lbdh_marquage_thompson"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_us_82.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_m1a1_us_82.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_thompson_m_us_82")

ATT = {}
ATT.PrintName = "Numéro de râtelier"
ATT.CompactName = "N° 37"
ATT.Description = "Numéro d'arme peint au pochoir pour le râtelier de la compagnie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_m_us_rack")
ATT.Category = "lbdh_marquage_tommy"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_us_rack.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_us_rack.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_m_us_rack")

ATT = {}
ATT.PrintName = "Lucky Lady"
ATT.CompactName = "Lucky Lady"
ATT.Description = "Nom de baptême peint à la main, comme sur le nez des bombardiers." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_m_us_pinup")
ATT.Category = "lbdh_marquage_tommy"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_us_pinup.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_us_pinup.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_m_us_pinup")

ATT = {}
ATT.PrintName = "Betty"
ATT.CompactName = "Betty"
ATT.Description = "Le prénom de la fiancée restée au pays, gravé au couteau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_m_us_nom")
ATT.Category = "lbdh_marquage_tommy"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_us_nom.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_us_nom.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_m_us_nom")

ATT = {}
ATT.PrintName = "3e division d'infanterie"
ATT.CompactName = "3e DI"
ATT.Description = "Les trois bandes blanches de la « Rock of the Marne », d'Anzio à la Provence." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_m_us_3id")
ATT.Category = "lbdh_marquage_tommy"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_us_3id.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_us_3id.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_m_us_3id")

ATT = {}
ATT.PrintName = "2e division blindée"
ATT.CompactName = "2e DB US"
ATT.Description = "Le triangle « Hell on Wheels » de la 2e division blindée américaine." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_m_us_2ad")
ATT.Category = "lbdh_marquage_tommy"
ATT.SortOrder = 5
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_us_2ad.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_us_2ad.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_m_us_2ad")

ATT = {}
ATT.PrintName = "As de pique"
ATT.CompactName = "Pique"
ATT.Description = "Pique blanc du 506e régiment parachutiste, peint comme sur les casques." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_m_us_pique")
ATT.Category = "lbdh_marquage_tommy"
ATT.SortOrder = 6
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_us_pique.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_us_pique.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_m_us_pique")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Treize encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_tommy_m_us_tally")
ATT.Category = "lbdh_marquage_tommy"
ATT.SortOrder = 7
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/thompson_us_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/thompson_us_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_tommy_m_us_tally")

ATT = {}
ATT.PrintName = "Numéro de compagnie"
ATT.CompactName = "3./Kp."
ATT.Description = "Numéro d'arme et de compagnie peint au pochoir." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp40_m_de_rack")
ATT.Category = "lbdh_marquage_mp40"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mp40_de_rack.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mp40_de_rack.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp40_m_de_rack")

ATT = {}
ATT.PrintName = "Edelweiss"
ATT.CompactName = "Edelweiss"
ATT.Description = "La fleur des troupes de montagne, les Gebirgsjäger." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp40_m_de_edelweiss")
ATT.Category = "lbdh_marquage_mp40"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mp40_de_edelweiss.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mp40_de_edelweiss.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp40_m_de_edelweiss")

ATT = {}
ATT.PrintName = "Panzer-Lehr-Division"
ATT.CompactName = "Lehr"
ATT.Description = "Le « L » blanc de la Panzer-Lehr, en Normandie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp40_m_de_lehr")
ATT.Category = "lbdh_marquage_mp40"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mp40_de_lehr.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mp40_de_lehr.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp40_m_de_lehr")

ATT = {}
ATT.PrintName = "Numéro de compagnie"
ATT.CompactName = "3./Kp."
ATT.Description = "Numéro d'arme et de compagnie peint au pochoir." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp34_m_de_rack")
ATT.Category = "lbdh_marquage_mp34"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mp34_de_rack.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mp34_de_rack.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp34_m_de_rack")

ATT = {}
ATT.PrintName = "Edelweiss"
ATT.CompactName = "Edelweiss"
ATT.Description = "La fleur des troupes de montagne, les Gebirgsjäger." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp34_m_de_edelweiss")
ATT.Category = "lbdh_marquage_mp34"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mp34_de_edelweiss.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mp34_de_edelweiss.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp34_m_de_edelweiss")

ATT = {}
ATT.PrintName = "2. Panzer-Division"
ATT.CompactName = "2. Pz"
ATT.Description = "Le trident de la 2e division blindée de Vienne." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp34_m_de_2pz")
ATT.Category = "lbdh_marquage_mp34"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mp34_de_2pz.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mp34_de_2pz.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp34_m_de_2pz")

ATT = {}
ATT.PrintName = "Grete"
ATT.CompactName = "Grete"
ATT.Description = "Un cœur et le prénom d'une fiancée gravés au couteau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mp34_m_de_grete")
ATT.Category = "lbdh_marquage_mp34"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mp34_de_grete.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mp34_de_grete.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mp34_m_de_grete")

ATT = {}
ATT.PrintName = "82e Airborne"
ATT.CompactName = "82e"
ATT.Description = "Insigne « All American » de la 82e division aéroportée, larguée sur Sainte-Mère-Église." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m3_m_us_82")
ATT.Category = "lbdh_marquage_m3"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m3_us_82.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m3_us_82.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m3_m_us_82")

ATT = {}
ATT.PrintName = "2e division blindée"
ATT.CompactName = "2e DB US"
ATT.Description = "Le triangle « Hell on Wheels » de la 2e division blindée américaine." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m3_m_us_2ad")
ATT.Category = "lbdh_marquage_m3"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m3_us_2ad.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m3_us_2ad.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m3_m_us_2ad")

ATT = {}
ATT.PrintName = "Lucky Lady"
ATT.CompactName = "Lucky Lady"
ATT.Description = "Nom de baptême peint à la main, comme sur le nez des bombardiers." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m3_m_us_pinup")
ATT.Category = "lbdh_marquage_m3"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m3_us_pinup.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m3_us_pinup.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m3_m_us_pinup")

ATT = {}
ATT.PrintName = "2e bataillon de Rangers"
ATT.CompactName = "Rangers"
ATT.Description = "Le losange des Rangers qui ont escaladé la pointe du Hoc." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m3_m_us_ranger")
ATT.Category = "lbdh_marquage_m3"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m3_us_ranger.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m3_us_ranger.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m3_m_us_ranger")

ATT = {}
ATT.PrintName = "Numéro de compagnie"
ATT.CompactName = "3./Kp."
ATT.Description = "Numéro d'arme et de compagnie peint au pochoir." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_carbine_m_de_rack")
ATT.Category = "lbdh_marquage_c96_carbine"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/c96_carbine_de_rack.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/c96_carbine_de_rack.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_carbine_m_de_rack")

ATT = {}
ATT.PrintName = "Grete"
ATT.CompactName = "Grete"
ATT.Description = "Un cœur et le prénom d'une fiancée gravés au couteau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_carbine_m_de_grete")
ATT.Category = "lbdh_marquage_c96_carbine"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/c96_carbine_de_grete.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/c96_carbine_de_grete.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_carbine_m_de_grete")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Onze encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_carbine_m_de_tally")
ATT.Category = "lbdh_marquage_c96_carbine"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/c96_carbine_de_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/c96_carbine_de_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_carbine_m_de_tally")

ATT = {}
ATT.PrintName = "29e division « Blue and Gray »"
ATT.CompactName = "29e DI"
ATT.Description = "Le monad bleu et gris de la 29e division d'infanterie, débarquée à Omaha Beach." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_m_us_29")
ATT.Category = "lbdh_marquage_bar"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/bar_us_29.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/bar_us_29.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_m_us_29")

ATT = {}
ATT.PrintName = "4e division « Ivy »"
ATT.CompactName = "4e DI"
ATT.Description = "Les quatre feuilles de lierre de la 4e division d'infanterie, débarquée à Utah Beach." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_m_us_4id")
ATT.Category = "lbdh_marquage_bar"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/bar_us_4id.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/bar_us_4id.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_m_us_4id")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Treize encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_m_us_tally")
ATT.Category = "lbdh_marquage_bar"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/bar_us_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/bar_us_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_m_us_tally")

ATT = {}
ATT.PrintName = "Big Red One et encoches"
ATT.CompactName = "1re DI +"
ATT.Description = "L'insigne de la 1re division et les encoches d'un vétéran d'Afrique du Nord, de Sicile et de Normandie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bar_m_us_bro_tally")
ATT.Category = "lbdh_marquage_bar"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/bar_us_bro_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/bar_us_bro_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bar_m_us_bro_tally")

ATT = {}
ATT.PrintName = "Edelweiss"
ATT.CompactName = "Edelweiss"
ATT.Description = "La fleur des troupes de montagne, les Gebirgsjäger." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg34_m_de_edelweiss")
ATT.Category = "lbdh_marquage_mg34"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mg34_de_edelweiss.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mg34_de_edelweiss.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg34_m_de_edelweiss")

ATT = {}
ATT.PrintName = "Großdeutschland"
ATT.CompactName = "GD"
ATT.Description = "Le casque blanc de la division Großdeutschland." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg34_m_de_gd")
ATT.Category = "lbdh_marquage_mg34"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mg34_de_gd.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mg34_de_gd.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg34_m_de_gd")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Onze encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_mg34_m_de_tally")
ATT.Category = "lbdh_marquage_mg34"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/mg34_de_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/mg34_de_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_mg34_m_de_tally")

ATT = {}
ATT.PrintName = "2e division blindée"
ATT.CompactName = "2e DB US"
ATT.Description = "Le triangle « Hell on Wheels » de la 2e division blindée américaine." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1919_m_us_2ad")
ATT.Category = "lbdh_marquage_m1919"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1919_us_2ad.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1919_us_2ad.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1919_m_us_2ad")

ATT = {}
ATT.PrintName = "29e division « Blue and Gray »"
ATT.CompactName = "29e DI"
ATT.Description = "Le monad bleu et gris de la 29e division d'infanterie, débarquée à Omaha Beach." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1919_m_us_29")
ATT.Category = "lbdh_marquage_m1919"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1919_us_29.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1919_us_29.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1919_m_us_29")

ATT = {}
ATT.PrintName = "Big Red One"
ATT.CompactName = "1re DI"
ATT.Description = "Insigne de la 1re division d'infanterie américaine peint sur l'arme : Omaha Beach, 6 juin 1944." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1919_m_us_bro")
ATT.Category = "lbdh_marquage_m1919"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1919_us_bro.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1919_us_bro.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1919_m_us_bro")

ATT = {}
ATT.PrintName = "4e division « Ivy »"
ATT.CompactName = "4e DI"
ATT.Description = "Les quatre feuilles de lierre de la 4e division d'infanterie, débarquée à Utah Beach." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_m1919_m_us_4id")
ATT.Category = "lbdh_marquage_waw_m1919"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/waw_m1919_us_4id.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/waw_m1919_us_4id.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_m1919_m_us_4id")

ATT = {}
ATT.PrintName = "3e division d'infanterie"
ATT.CompactName = "3e DI"
ATT.Description = "Les trois bandes blanches de la « Rock of the Marne », d'Anzio à la Provence." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_m1919_m_us_3id")
ATT.Category = "lbdh_marquage_waw_m1919"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/waw_m1919_us_3id.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/waw_m1919_us_3id.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_m1919_m_us_3id")

ATT = {}
ATT.PrintName = "82e Airborne"
ATT.CompactName = "82e"
ATT.Description = "Insigne « All American » de la 82e division aéroportée, larguée sur Sainte-Mère-Église." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_m1919_m_us_82")
ATT.Category = "lbdh_marquage_waw_m1919"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/waw_m1919_us_82.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/waw_m1919_us_82.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_m1919_m_us_82")

ATT = {}
ATT.PrintName = "Poinçon de réception"
ATT.CompactName = "WaA"
ATT.Description = "Poinçon du Waffenamt « WaA 214 » et code d'usine frappés à l'encre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_luger_m_de_waa")
ATT.Category = "lbdh_marquage_luger"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/lugerp08_de_waa.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/lugerp08_de_waa.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_luger_m_de_waa")

ATT = {}
ATT.PrintName = "Hans 43"
ATT.CompactName = "Hans 43"
ATT.Description = "Un prénom et une année gravés au couteau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_luger_m_de_nom")
ATT.Category = "lbdh_marquage_luger"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/lugerp08_de_nom.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/lugerp08_de_nom.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_luger_m_de_nom")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Onze encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_luger_m_de_tally")
ATT.Category = "lbdh_marquage_luger"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/lugerp08_de_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/lugerp08_de_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_luger_m_de_tally")

ATT = {}
ATT.PrintName = "Grete"
ATT.CompactName = "Grete"
ATT.Description = "Un cœur et le prénom d'une fiancée gravés au couteau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_luger_m_de_grete")
ATT.Category = "lbdh_marquage_luger"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/lugerp08_de_grete.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/lugerp08_de_grete.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_luger_m_de_grete")

ATT = {}
ATT.PrintName = "Poinçon de réception"
ATT.CompactName = "WaA"
ATT.Description = "Poinçon du Waffenamt « WaA 214 » et code d'usine frappés à l'encre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_p38_m_de_waa")
ATT.Category = "lbdh_marquage_p38"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/p38_de_waa.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/p38_de_waa.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_p38_m_de_waa")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Onze encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_p38_m_de_tally")
ATT.Category = "lbdh_marquage_p38"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/p38_de_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/p38_de_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_p38_m_de_tally")

ATT = {}
ATT.PrintName = "Hans 43"
ATT.CompactName = "Hans 43"
ATT.Description = "Un prénom et une année gravés au couteau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_p38_m_de_nom")
ATT.Category = "lbdh_marquage_p38"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/p38_de_nom.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/p38_de_nom.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_p38_m_de_nom")

ATT = {}
ATT.PrintName = "Betty"
ATT.CompactName = "Betty"
ATT.Description = "Le prénom de la fiancée restée au pays, gravé au couteau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1911_m_us_nom")
ATT.Category = "lbdh_marquage_m1911"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1911_us_nom.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1911_us_nom.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1911_m_us_nom")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Treize encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1911_m_us_tally")
ATT.Category = "lbdh_marquage_m1911"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1911_us_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1911_us_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1911_m_us_tally")

ATT = {}
ATT.PrintName = "As de pique"
ATT.CompactName = "Pique"
ATT.Description = "Pique blanc du 506e régiment parachutiste, peint comme sur les casques." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1911_m_us_pique")
ATT.Category = "lbdh_marquage_m1911"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1911_us_pique.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1911_us_pique.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1911_m_us_pique")

ATT = {}
ATT.PrintName = "82e Airborne"
ATT.CompactName = "82e"
ATT.Description = "Insigne « All American » de la 82e division aéroportée, larguée sur Sainte-Mère-Église." .. RESERVE
ATT.Icon = Icone("lbdh_skin_m1911_m_us_82")
ATT.Category = "lbdh_marquage_m1911"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/m1911_us_82.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/m1911_us_82.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_m1911_m_us_82")

ATT = {}
ATT.PrintName = "Red 9"
ATT.CompactName = "Red 9"
ATT.Description = "Le « 9 » brûlé et peint en rouge des C96 recalibrés en 9 mm pour l'armée prussienne en 1916." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_m_red9")
ATT.Category = "lbdh_marquage_c96"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/c96_red9.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/c96_red9.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_m_red9")

ATT = {}
ATT.PrintName = "Poinçon de réception"
ATT.CompactName = "WaA"
ATT.Description = "Poinçon du Waffenamt « WaA 214 » et code d'usine frappés à l'encre." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_m_de_waa")
ATT.Category = "lbdh_marquage_c96"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/c96_de_waa.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/c96_de_waa.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_m_de_waa")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Onze encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_m_de_tally")
ATT.Category = "lbdh_marquage_c96"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/c96_de_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/c96_de_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_m_de_tally")

ATT = {}
ATT.PrintName = "Hans 43"
ATT.CompactName = "Hans 43"
ATT.Description = "Un prénom et une année gravés au couteau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_c96_m_de_nom")
ATT.Category = "lbdh_marquage_c96"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/c96_de_nom.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/c96_de_nom.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_c96_m_de_nom")

ATT = {}
ATT.PrintName = "Hans 43"
ATT.CompactName = "Hans 43"
ATT.Description = "Un prénom et une année gravés au couteau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ppk_m_de_nom")
ATT.Category = "lbdh_marquage_ppk"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/ppk_de_nom.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/ppk_de_nom.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ppk_m_de_nom")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Onze encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_ppk_m_de_tally")
ATT.Category = "lbdh_marquage_ppk"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/ppk_de_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/ppk_de_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_ppk_m_de_tally")

ATT = {}
ATT.PrintName = "Betty"
ATT.CompactName = "Betty"
ATT.Description = "Le prénom de la fiancée restée au pays, gravé au couteau." .. RESERVE
ATT.Icon = Icone("lbdh_skin_sw1917_m_us_nom")
ATT.Category = "lbdh_marquage_sw1917"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/sw1917_us_nom.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/sw1917_us_nom.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_sw1917_m_us_nom")

ATT = {}
ATT.PrintName = "Encoches"
ATT.CompactName = "Encoches"
ATT.Description = "Treize encoches taillées au couteau dans le bois." .. RESERVE
ATT.Icon = Icone("lbdh_skin_sw1917_m_us_tally")
ATT.Category = "lbdh_marquage_sw1917"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/sw1917_us_tally.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/sw1917_us_tally.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_sw1917_m_us_tally")

ATT = {}
ATT.PrintName = "Big Red One"
ATT.CompactName = "1re DI"
ATT.Description = "Insigne de la 1re division d'infanterie américaine peint sur l'arme : Omaha Beach, 6 juin 1944." .. RESERVE
ATT.Icon = Icone("lbdh_skin_sw1917_m_us_bro")
ATT.Category = "lbdh_marquage_sw1917"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/sw1917_us_bro.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/sw1917_us_bro.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_sw1917_m_us_bro")

ATT = {}
ATT.PrintName = "2e division blindée"
ATT.CompactName = "2e DB US"
ATT.Description = "Le triangle « Hell on Wheels » de la 2e division blindée américaine." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bazooka_m_us_2ad")
ATT.Category = "lbdh_marquage_bazooka"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/bazooka_us_2ad.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/bazooka_us_2ad.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bazooka_m_us_2ad")

ATT = {}
ATT.PrintName = "29e division « Blue and Gray »"
ATT.CompactName = "29e DI"
ATT.Description = "Le monad bleu et gris de la 29e division d'infanterie, débarquée à Omaha Beach." .. RESERVE
ATT.Icon = Icone("lbdh_skin_bazooka_m_us_29")
ATT.Category = "lbdh_marquage_bazooka"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/bazooka_us_29.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/bazooka_us_29.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_bazooka_m_us_29")

ATT = {}
ATT.PrintName = "Désignation au pochoir"
ATT.CompactName = "Pochoir"
ATT.Description = "Désignation du lance-roquettes peinte au pochoir jaune sur le tube." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_bazooka_m_baz_pochoir")
ATT.Category = "lbdh_marquage_waw_bazooka"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/waw_bazooka_baz_pochoir.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/waw_bazooka_baz_pochoir.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_bazooka_m_baz_pochoir")

ATT = {}
ATT.PrintName = "82e Airborne"
ATT.CompactName = "82e"
ATT.Description = "Insigne « All American » de la 82e division aéroportée, larguée sur Sainte-Mère-Église." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_bazooka_m_us_82")
ATT.Category = "lbdh_marquage_waw_bazooka"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/waw_bazooka_us_82.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/waw_bazooka_us_82.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_bazooka_m_us_82")

ATT = {}
ATT.PrintName = "Big Red One"
ATT.CompactName = "1re DI"
ATT.Description = "Insigne de la 1re division d'infanterie américaine peint sur l'arme : Omaha Beach, 6 juin 1944." .. RESERVE
ATT.Icon = Icone("lbdh_skin_waw_bazooka_m_us_bro")
ATT.Category = "lbdh_marquage_waw_bazooka"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/waw_bazooka_us_bro.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/waw_bazooka_us_bro.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_waw_bazooka_m_us_bro")

ATT = {}
ATT.PrintName = "Numéro de compagnie"
ATT.CompactName = "3./Kp."
ATT.Description = "Numéro d'arme et de compagnie peint au pochoir." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerschreck_m_de_rack")
ATT.Category = "lbdh_marquage_panzerschreck"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/panzerschreck_de_rack.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/panzerschreck_de_rack.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerschreck_m_de_rack")

ATT = {}
ATT.PrintName = "2. Panzer-Division"
ATT.CompactName = "2. Pz"
ATT.Description = "Le trident de la 2e division blindée de Vienne." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerschreck_m_de_2pz")
ATT.Category = "lbdh_marquage_panzerschreck"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/panzerschreck_de_2pz.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/panzerschreck_de_2pz.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerschreck_m_de_2pz")

ATT = {}
ATT.PrintName = "21. Panzer-Division"
ATT.CompactName = "21. Pz"
ATT.Description = "Le « D » barré de la 21e division blindée, face aux Britanniques devant Caen." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerschreck_m_de_21pz")
ATT.Category = "lbdh_marquage_panzerschreck"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/panzerschreck_de_21pz.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/panzerschreck_de_21pz.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerschreck_m_de_21pz")

ATT = {}
ATT.PrintName = "Windhund"
ATT.CompactName = "Windhund"
ATT.Description = "Le lévrier de la 116. Panzer-Division, de la Normandie à Aix-la-Chapelle." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerschreck_m_de_116")
ATT.Category = "lbdh_marquage_panzerschreck"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/panzerschreck_de_116.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/panzerschreck_de_116.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerschreck_m_de_116")

ATT = {}
ATT.PrintName = "Achtung ! Feuerstrahl !"
ATT.CompactName = "Achtung"
ATT.Description = "Avertissement au pochoir rouge : jet de flammes à l'arrière du tube." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerfaust_m_pf_achtung")
ATT.Category = "lbdh_marquage_panzerfaust"
ATT.SortOrder = 1
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/panzerfaust_pf_achtung.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/panzerfaust_pf_achtung.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerfaust_m_pf_achtung")

ATT = {}
ATT.PrintName = "Numéro de compagnie"
ATT.CompactName = "3./Kp."
ATT.Description = "Numéro d'arme et de compagnie peint au pochoir." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerfaust_m_de_rack")
ATT.Category = "lbdh_marquage_panzerfaust"
ATT.SortOrder = 2
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/panzerfaust_de_rack.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/panzerfaust_de_rack.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerfaust_m_de_rack")

ATT = {}
ATT.PrintName = "Panzer-Lehr-Division"
ATT.CompactName = "Lehr"
ATT.Description = "Le « L » blanc de la Panzer-Lehr, en Normandie." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerfaust_m_de_lehr")
ATT.Category = "lbdh_marquage_panzerfaust"
ATT.SortOrder = 3
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/panzerfaust_de_lehr.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/panzerfaust_de_lehr.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerfaust_m_de_lehr")

ATT = {}
ATT.PrintName = "Windhund"
ATT.CompactName = "Windhund"
ATT.Description = "Le lévrier de la 116. Panzer-Division, de la Normandie à Aix-la-Chapelle." .. RESERVE
ATT.Icon = Icone("lbdh_skin_panzerfaust_m_de_116")
ATT.Category = "lbdh_marquage_panzerfaust"
ATT.SortOrder = 4
ATT.LBDH = true
ATT.LBDH_Reserve = true
ATT.Model = "models/weapons/arc9_lbdh/feuillage/panzerfaust_de_116.mdl" -- decalque plaque sur le flanc droit, meme modele en vue et en monde
ATT.WorldModel = "models/weapons/arc9_lbdh/feuillage/panzerfaust_de_116.mdl"
ATT.Free = true
ATT.AttNotForNPCs = true
ATT.DoNotRegister = true
Charger(ATT, "lbdh_skin_panzerfaust_m_de_116")

