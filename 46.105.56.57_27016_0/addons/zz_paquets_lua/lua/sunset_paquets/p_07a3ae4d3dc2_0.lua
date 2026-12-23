-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_07a3ae4d3dc2.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/darkrpmodification/lua/","darkrp_config/disabled_defaults.lua",[=[
--[[---------------------------------------------------------------------------
Éléments par défaut de DarkRP désactivés
---------------------------------------------------------------------------

DarkRP est livré avec plein d'éléments par défaut :
    - des tas de modules
    - des métiers par défaut
    - des cargaisons et des armes
    - des entités (comme l'imprimante à billets)
    et bien d'autres

Pour désactiver ou remplacer un élément par défaut, c'est ici qu'il faut le désactiver.

Remarque : pour modifier par exemple le métier officiel de médecin, vous DEVEZ désactiver celui par défaut dans ce fichier !
Copiez ensuite le médecin de DarkRP et collez-le dans darkrp_customthings/jobs.lua

Les noms entre crochets sont les noms internes de DarkRP : ne pas les traduire.
---------------------------------------------------------------------------]]


--[[---------------------------------------------------------------------------
Liste des modules désactivés. true pour désactiver, false pour activer.
Les modules absents de cette liste sont activés par défaut.
Certains addons remplacent un des modules ci-dessous et ont besoin qu'il reste activé pour fonctionner.
Dans ces rares cas, on s'en rend vite compte : on attend que quelque chose se passe, et rien ne se passe.
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["modules"] = {
    ["afk"]              = true,
    ["chatsounds"]       = true,
    ["events"]           = true, -- feu/props inflammables non utilises (timer FlammableProps 10x/s economise)
    ["fpp"]              = false,
    ["f1menu"]           = true,
    ["f4menu"]           = true,
    ["hitmenu"]          = false,
    ["hud"]              = false,
    ["hungermod"]        = false,
    ["playerscale"]      = false,
    ["sleep"]            = true,
    ["fadmin"]           = false,
    ["animations"]       = false,
    ["chatindicator"]    = false,
}

--[[---------------------------------------------------------------------------
Métiers par défaut désactivés. true pour désactiver, false pour activer.

REMARQUE : si vous désactivez un métier puis le recréez, ce qui dépend de ce métier risque de ne plus marcher.
Par exemple, si vous désactivez le vendeur d'armes et créez un nouveau métier TEAM_GUN, il faut recréer
les cargaisons, groupes de portes, etc. en y incluant votre métier pour qu'ils fonctionnent avec lui.
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["jobs"] = {
    ["chief"]     = true,
    ["citizen"]   = true,
    ["cook"]      = true, -- Hungermod uniquement
    ["cp"]        = true,
    ["gangster"]  = true,
    ["gundealer"] = true,
    ["hobo"]      = true,
    ["mayor"]     = true,
    ["medic"]     = true,
    ["mobboss"]   = true,
}

--[[---------------------------------------------------------------------------
Cargaisons et pistolets
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["shipments"] = {
    ["AK47"]         = true,
    ["Desert eagle"] = true,
    ["Fiveseven"]    = true,
    ["Glock"]        = true,
    ["M4"]           = true,
    ["Mac 10"]       = true,
    ["MP5"]          = true,
    ["P228"]         = true,
    ["Pump shotgun"] = true,
    ["Sniper rifle"] = true,
}

--[[---------------------------------------------------------------------------
Entités
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["entities"] = {
    ["Drug lab"]      = true,
    ["Gun lab"]       = true,
    ["Money printer"] = true,
    ["Microwave"]     = true, -- Hungermod uniquement
    ["Tip Jar"]       = true,
}

--[[---------------------------------------------------------------------------
Véhicules
(il n'y a pour l'instant aucun véhicule par défaut)
Peut servir à désactiver les véhicules ajoutés dans le vehicles.lua du dossier darkrp_customthings.
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["vehicles"] = {

}

--[[---------------------------------------------------------------------------
Nourriture
La nourriture n'est active que si le module hungermod est activé (voir les modules plus haut).
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["food"] = {
    ["Banana"]           = true,
    ["Bunch of bananas"] = true,
    ["Melon"]            = true,
    ["Glass bottle"]     = true,
    ["Pop can"]          = true,
    ["Plastic bottle"]   = true,
    ["Milk"]             = true,
    ["Bottle 1"]         = true,
    ["Bottle 2"]         = true,
    ["Bottle 3"]         = true,
    ["Orange"]           = true,
}

--[[---------------------------------------------------------------------------
Groupes de portes
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["doorgroups"] = {
    ["Cops and Mayor only"] = false,
    ["Gundealer only"]      = false,
}


--[[---------------------------------------------------------------------------
Boîtes de munitions
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["ammo"] = {
    ["Pistol ammo"]  = true,
    ["Rifle ammo"]   = true,
    ["Shotgun ammo"] = true,
}

--[[---------------------------------------------------------------------------
Agendas
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["agendas"] = {
    ["Gangster's agenda"] = true,
    ["Police agenda"] = true,
}

--[[---------------------------------------------------------------------------
Chats de groupe (chat avec /g)
Les chats de groupe n'ont pas de nom : on utilise leur numéro.
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["groupchat"] = {
    [1] = false, -- Chat de groupe de la police (maire, policiers, chef et/ou vos métiers de police personnalisés)
    [2] = false, -- Chat de groupe entre les gangsters et le parrain
    [3] = false, -- Chat de groupe entre joueurs du même métier
}

--[[---------------------------------------------------------------------------
Métiers de tueur à gages
true pour désactiver
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["hitmen"] = {
    ["mobboss"] = false,
}

--[[---------------------------------------------------------------------------
Groupes de rétrogradation
Un joueur rétrogradé de n'importe quel métier du groupe est temporairement banni
de tous les métiers du groupe
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["demotegroups"] = {
    ["Cops"]      = false,
    ["Gangsters"] = false,
}

--[[---------------------------------------------------------------------------
Contournements

DarkRP contourne certains bugs de GMod et d'autres addons mal (ou pas) maintenus.
Désactiver un contournement fait réapparaître le bug correspondant.
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["workarounds"] = {
    ["os.date() Windows crash"]                      = false,
    ["SkidCheck"]                                    = false,
    ["Error on edict limit"]                         = false,
    ["Durgz witty sayings"]                          = false,
    ["ULX /me command"]                              = false,
    ["gm_save"]                                      = false,
    ["rp_downtown_v4c_v2 rooftop spawn"]             = false,
    ["White flashbang flashes"]                      = false,
    ["APAnti"]                                       = false,
    ["Wire field generator exploit fix"]             = false,
    ["Door tool class fix"]                          = false,
    ["Constraint crash exploit fix"]                 = false,
    ["Deprecated console commands"]                  = false,
    ["disable CAC"]                                  = false,
}
]=])
A("addons/darkrpmodification/lua/","darkrp_config/licenseweapons.lua",[=[
--[[---------------------------------------------------------------------------
Armes sous permis
Ajoutez ici les armes qui NE nécessitent PAS de permis
TOUTES les autres armes nécessiteront un permis

Remarque : ne s'applique que si le paramètre license est activé (settings.lua)
---------------------------------------------------------------------------]]
GM.NoLicense["weapon_physcannon"] = true
GM.NoLicense["weapon_physgun"]    = true
GM.NoLicense["weapon_bugbait"]    = true
GM.NoLicense["gmod_tool"]         = true
GM.NoLicense["gmod_camera"]       = true
]=])
A("addons/darkrpmodification/lua/","darkrp_config/settings.lua",[=[
--[[-------------------------------------------------------------------------
Paramètres de configuration de DarkRP.
-----------------------------------------------------------------------------

Voici le fichier des paramètres de DarkRP. Tous les paramètres de DarkRP y sont listés.

Attention :
S'il manque des paramètres dans ce fichier (par exemple après une mise à jour), DarkRP utilise leur valeur par défaut.
Inutile donc de mettre ce fichier à jour. Si un nouveau paramètre apparaît, vous pouvez l'ajouter ici vous-même.
---------------------------------------------------------------------------]]


--[[
Paramètres activés / désactivés.
Valeur : true (activé) ou false (désactivé).
]]

-- voice3D - Active/désactive la voix en 3D (spatialisée).
GM.Config.voice3D                       = true
-- AdminsCopWeapons - Active/désactive l'apparition des admins avec les armes de police.
GM.Config.AdminsCopWeapons              = false
-- adminBypassJobCustomCheck - Autorise ou non un admin à forcer un métier même quand son customCheck renvoie false.
GM.Config.adminBypassJobRestrictions    = true
-- Acts/Taunts - Active/désactive les provocations (ex. : act salute).
GM.Config.allowActs                     = false
-- Autorise les joueurs à échanger leur métier entre eux.
GM.Config.allowjobswitch                = true
-- allowrpnames - Autorise les joueurs à choisir leur nom RP avec la commande /rpname.
GM.Config.allowrpnames                  = false
-- allowsprays - Active/désactive les sprays sur le serveur.
GM.Config.allowsprays                   = false
-- allowvehicleowning - Active/désactive la possession de véhicules par les joueurs.
GM.Config.allowvehicleowning            = true
-- allowvnocollide - Active/désactive le no-collide sur les véhicules (sécurité).
GM.Config.allowvnocollide               = false
-- alltalk - Activé : chat global ; désactivé : chat local.
GM.Config.alltalk                       = false
-- antimultirun - Empêche de rejoindre votre ou vos serveurs deux fois avec le même compte.
GM.Config.antimultirun                  = true
-- autovehiclelock - Active/désactive le verrouillage automatique d'un véhicule quand un joueur en sort.
GM.Config.autovehiclelock               = false
-- babygod - Les joueurs apparaissent invincibles quelques secondes (évite le spawn kill).
GM.Config.babygod                       = true
-- canforcedooropen - Permet ou non de forcer une porte non achetable (crochet, bélier, etc.).
GM.Config.canforcedooropen              = true
-- chatsounds - Des sons sont joués quand certaines phrases sont dites dans le chat.
GM.Config.chatsounds                    = false
-- chiefjailpos - Autorise le chef de la police à définir les positions de prison.
GM.Config.chiefjailpos                  = false
-- cit_propertytax - Active/désactive la taxe foncière réservée aux citoyens.
GM.Config.cit_propertytax               = false
-- copscanunfreeze - Autorise ou non les policiers à dégeler les props des autres.
GM.Config.copscanunfreeze               = false
-- copscanunweld - Autorise ou non les policiers à dessouder les props des autres.
GM.Config.copscanunweld                 = false
-- cpcanarrestcp - Autorise ou non les policiers à arrêter d'autres policiers.
GM.Config.cpcanarrestcp                 = true
-- currencyLeft - Position du symbole monétaire : true à gauche, false à droite.
GM.Config.currencyLeft                  = true
-- customjobs - Active/désactive la commande /job (nom de métier personnalisé).
GM.Config.customjobs                    = false
-- customspawns - Active/désactive les points d'apparition personnalisés.
GM.Config.customspawns                  = true
-- deathblack - L'écran devient noir ou non à la mort.
GM.Config.deathblack                    = false
-- showdeaths - Affiche les morts en haut à droite de l'écran de tout le monde.
GM.Config.showdeaths                    = true
-- deadtalk - Permet ou non de parler et d'utiliser les commandes une fois mort.
GM.Config.deadtalk                      = false
-- deadvoice - Permet ou non de parler au micro une fois mort.
GM.Config.deadvoice                     = false
-- deathpov - Les joueurs voient ou non leur mort à la première personne.
GM.Config.deathpov                      = false
-- decalcleaner - Active/désactive le nettoyage des décalques (impacts, sang) de tous les joueurs.
GM.Config.decalcleaner                  = false
-- disallowClientsideScripts - Interdit les scripts côté client (utiles pour personnaliser le HUD ou aider à construire).
GM.Config.disallowClientsideScripts     = true
-- doorwarrants - Exige ou non un mandat pour entrer dans une propriété.
GM.Config.doorwarrants                  = false
-- dropmoneyondeath - Les joueurs lâchent ou non de l'argent à leur mort.
GM.Config.dropmoneyondeath              = false
-- droppocketarrest - Les joueurs lâchent ou non le contenu de leur poche quand ils sont arrêtés.
GM.Config.droppocketarrest              = false
-- droppocketdeath - Les joueurs lâchent ou non le contenu de leur poche à leur mort.
GM.Config.droppocketdeath               = false
-- dropweapondeath - Les joueurs lâchent ou non leur arme en main à leur mort.
GM.Config.dropweapondeath               = false
-- Les joueurs peuvent-ils lâcher les armes avec lesquelles ils apparaissent ?
GM.Config.dropspawnedweapons            = false
-- dynamicvoice - Seules les personnes dans la même pièce que vous entendent votre micro.
GM.Config.dynamicvoice                  = true
-- earthquakes - Active/désactive les tremblements de terre.
GM.Config.earthquakes                   = false
-- enablebuypistol - Active/désactive la commande /buy.
GM.Config.enablebuypistol               = false
-- enforceplayermodel - Impose ou non aux joueurs le modèle de personnage de leur métier.
GM.Config.enforceplayermodel            = true
-- globalshow - Affiche ou non les infos des joueurs au-dessus de leur tête.
GM.Config.globalshow                    = false
-- ironshoot - Oblige ou non à viser pour tirer.
GM.Config.ironshoot                     = true
-- showjob - Affiche ou non le métier d'un joueur au-dessus de sa tête.
GM.Config.showjob                       = true
-- letters - Active/désactive l'écriture de lettres (à la main ou à la machine).
GM.Config.letters                       = true
-- license - Oblige ou non à avoir un permis pour ramasser des armes.
GM.Config.license                       = false
-- lockdown - Autorise ou non le maire à déclencher un couvre-feu.
GM.Config.lockdown                      = true
-- lockpickfading - Autorise ou non le crochetage des fading doors.
GM.Config.lockpickfading                = true
-- logging - Active/désactive la journalisation de tout ce qui se passe.
GM.Config.logging                       = true
-- lottery - Autorise ou non le maire à lancer des loteries.
GM.Config.lottery                       = true
-- showname - Affiche ou non le nom d'un joueur au-dessus de sa tête.
GM.Config.showname                      = true
-- showhealth - Affiche ou non la vie d'un joueur au-dessus de sa tête.
GM.Config.showhealth                    = false
-- needwantedforarrest - Les policiers ne peuvent arrêter que les joueurs recherchés.
GM.Config.needwantedforarrest           = false
-- noguns - Interdit les armes et les vendeurs d'armes.
GM.Config.noguns                        = false
-- norespawn - Activé : les joueurs ne réapparaissent pas quand ils changent de métier.
GM.Config.norespawn                     = false
-- keepPickedUp - Les joueurs gardent ou non les armes ramassées en changeant de métier.
GM.Config.keepPickedUp                  = false
-- instantjob - Réapparition immédiate au changement de métier (quand norespawn vaut false).
GM.Config.instantjob                    = true
-- npcarrest - Autorise ou non l'arrestation des PNJ.
GM.Config.npcarrest                     = false
-- ooc - Active ou non les balises HRP (OOC).
GM.Config.ooc                           = true
-- propertytax - Active/désactive la taxe foncière.
GM.Config.propertytax                   = false
-- proppaying - Les joueurs paient ou non pour faire apparaître des props.
GM.Config.proppaying                    = false
-- propspawning - Active/désactive l'apparition de props. S'applique aussi aux admins.
GM.Config.propspawning                  = true
-- removeclassitems - Supprime ou non les cargaisons, micro-ondes, etc. quand le joueur change de métier.
GM.Config.removeclassitems              = true
-- removeondisconnect - Supprime ou non les cargaisons, micro-ondes, etc. quand le joueur se déconnecte.
GM.Config.removeondisconnect            = true
-- respawninjail - Les joueurs réapparaissent ou non en prison s'ils meurent pendant leur peine.
GM.Config.respawninjail                 = true
-- restrictallteams - Activé : les joueurs restent citoyens tant qu'un admin ne les autorise pas.
GM.Config.restrictallteams              = false
-- restrictbuypistol - Réserve la commande /buy aux vendeurs d'armes.
GM.Config.restrictbuypistol             = false
-- restrictdrop - Limite les armes que l'on peut lâcher. Activé : les armes issues de cargaisons ne peuvent pas être lâchées.
GM.Config.restrictdrop                  = false
-- revokeLicenseOnJobChange - Retire ou non les permis quand un joueur change de métier.
GM.Config.revokeLicenseOnJobChange      = true
-- shouldResetLaws - Remet ou non les lois par défaut quand le maire change.
GM.Config.shouldResetLaws               = false
-- strictsuicide - Les joueurs réapparaissent ou non à l'endroit de leur suicide.
GM.Config.strictsuicide                 = false
-- telefromjail - Active/désactive la téléportation à la sortie de prison.
GM.Config.telefromjail                  = true
-- teletojail - Active/désactive la téléportation en prison.
GM.Config.teletojail                    = true
-- unlockdoorsonstart - Déverrouille ou non toutes les portes au lancement de la carte.
GM.Config.unlockdoorsonstart            = false
-- voiceradius - Active/désactive le chat vocal local (portée limitée).
GM.Config.voiceradius                   = true
-- tax - Les joueurs paient ou non un impôt sur leur portefeuille.
GM.Config.wallettax                     = false
-- wantedrespawn - Les joueurs restent ou non recherchés après leur réapparition.
GM.Config.wantedrespawn                 = false
-- wantedsuicide - Autorise ou non le suicide quand on est recherché par la police.
GM.Config.wantedsuicide                 = false
-- realisticfalldamage - Active/désactive les dégâts de chute réalistes. Mettre mp_falldamage à 1 prend le dessus.
GM.Config.realisticfalldamage           = true
-- printeroverheat - L'imprimante à billets par défaut peut surchauffer d'elle-même ou non.
GM.Config.printeroverheat               = true
-- weaponCheckerHideDefault - Masque les armes par défaut lors d'une fouille.
GM.Config.weaponCheckerHideDefault      = true
-- weaponCheckerHideNoLicense - Masque les armes qui ne nécessitent pas de permis lors d'une fouille.
GM.Config.weaponCheckerHideNoLicense    = false

--[[
Paramètres à valeur
]]
-- adminnpcs - Qui peut faire apparaître des PNJ. 0 = tout le monde, 1 = admin ou plus, 2 = superadmin ou plus, 3 = console rcon uniquement
GM.Config.adminnpcs                     = 2
-- adminsents - Qui peut faire apparaître des SENT. 0 = tout le monde, 1 = admin ou plus, 2 = superadmin ou plus, 3 = console rcon uniquement
GM.Config.adminsents                    = 2
-- adminvehicles - Qui peut faire apparaître des véhicules. 0 = tout le monde, 1 = admin ou plus, 2 = superadmin ou plus, 3 = console rcon uniquement
GM.Config.adminvehicles                 = 2
-- adminweapons - Qui peut faire apparaître des armes : 0 = admins seulement, 1 = superadmins seulement, 2 = personne, 3 = tout le monde
GM.Config.adminweapons                  = 2
-- arrestspeed - Vitesse maximale d'un joueur arrêté.
GM.Config.arrestspeed                   = 120
-- babygodtime - Durée de l'invincibilité à l'apparition.
GM.Config.babygodtime                   = 5
-- chatsoundsdelay - Délai avant qu'un joueur puisse de nouveau déclencher un son depuis le chat.
-- Laissez au moins quelques secondes pour éviter le spam de sons. 0 pour désactiver.
GM.Config.chatsoundsdelay               = 5
-- deathfee - Somme d'argent lâchée à la mort.
GM.Config.deathfee                      = 500
-- decaltimer - Délai de nettoyage des décalques côté client (en secondes).
GM.Config.decaltimer                    = 120
-- demotetime - Nombre de secondes avant de pouvoir reprendre un métier après en avoir été rétrogradé.
GM.Config.demotetime                    = 600
-- doorcost - Prix d'une porte.
GM.Config.doorcost                      = 30
-- entremovedelay - Délai avant la suppression d'une entité achetée après une déconnexion.
GM.Config.entremovedelay                = 0
-- gunlabweapon - Arme produite par la fabrique d'armes.
GM.Config.gunlabweapon                  = "weapon_p2282"
-- jailtimer - Durée de la prison (en secondes).
GM.Config.jailtimer                     = 120
-- lockdowndelay - Délai que le maire doit attendre avant de déclencher un nouveau couvre-feu.
GM.Config.lockdowndelay                 = 120
-- maxadvertbillboards - Nombre maximum de panneaux /advert qu'un joueur peut poser.
GM.Config.maxadvertbillboards           = 0
-- maxCheques - Nombre maximum de chèques qu'un joueur peut faire.
GM.Config.maxCheques                    = 1
-- maxdoors - Nombre maximum de portes qu'un joueur peut posséder.
GM.Config.maxdoors                      = 15
-- maxdrugs - Nombre maximum de drogues.
GM.Config.maxdrugs                      = 0
-- maxfoods - Nombre maximum de plats par propriétaire de micro-ondes.
GM.Config.maxfoods                      = 2
-- maxfooditems - Nombre maximum d'aliments qu'un joueur peut acheter dans le menu F4.
GM.Config.maxfooditems                  = 20
-- maxlawboards - Nombre maximum de tableaux des lois que le maire peut poser.
GM.Config.maxlawboards                  = 2
-- maxletters - Nombre maximum de lettres.
GM.Config.maxletters                    = 1
-- maxlotterycost - Prix de participation maximum qu'un maire peut fixer pour une loterie.
GM.Config.maxlotterycost                = 250
-- maxvehicles - Nombre de véhicules qu'un joueur peut acheter.
GM.Config.maxvehicles                   = 5
-- microwavefoodcost - Prix de vente des plats du micro-ondes.
GM.Config.microwavefoodcost             = 50
-- gunlabguncost - Prix de départ d'une arme de la fabrique d'armes.
-- Le propriétaire de la fabrique peut le modifier.
GM.Config.gunlabguncost                 = 200
-- druglabdrugcost - Prix de départ de la drogue du laboratoire.
-- Le propriétaire du laboratoire peut le modifier.
GM.Config.druglabdrugcost               = 100
-- minlotterycost - Prix de participation minimum qu'un maire peut fixer pour une loterie.
GM.Config.minlotterycost                = 30
-- Les liasses de billets non ramassées disparaissent au bout de ce délai (en secondes). 0 pour désactiver.
GM.Config.moneyRemoveTime               = 600
-- mprintamount - Montant produit à chaque fois par l'imprimante à billets.
GM.Config.mprintamount                  = 250
-- normalsalary - Salaire de départ des nouveaux joueurs.
GM.Config.normalsalary                  = 45
-- npckillpay - Somme gagnée pour chaque PNJ tué.
GM.Config.npckillpay                    = 0
-- paydelay - Intervalle entre deux paies (en secondes).
GM.Config.paydelay                      = 120
-- pocketitems - Nombre d'objets que peut contenir la poche.
GM.Config.pocketitems                   = 10
-- pricecap - Prix maximum des objets (avec /price).
GM.Config.pricecap                      = 500
-- pricemin - Prix minimum des objets (avec /price).
GM.Config.pricemin                      = 50
-- propcost - Prix d'un prop (seulement si proppaying est activé).
GM.Config.propcost                      = 0
-- quakechance - Probabilité d'un tremblement de terre (plus c'est haut, plus c'est rare).
GM.Config.quakechance                   = 4000
-- respawntime - Nombre minimum de secondes à attendre avant de réapparaître.
GM.Config.respawntime                   = 1
-- changejobtime - Nombre minimum de secondes à attendre avant de changer de métier.
GM.Config.changejobtime                 = 10
-- runspeed - Vitesse de course maximale.
GM.Config.runspeed                      = 240
-- runspeedcp - Vitesse de course maximale des métiers de police.
GM.Config.runspeedcp                    = 245
-- searchtime - Durée de validité d'un mandat de perquisition (en secondes).
GM.Config.searchtime                    = 600
-- ShipmentSpamTime - Délai anti-spam entre deux apparitions de cargaisons.
GM.Config.ShipmentSpamTime              = 1
-- shipmentspawntime - Nombre de secondes avant qu'une cargaison apparaisse.
GM.Config.shipmentspawntime             = 5
-- startinghealth - Vie à l'apparition.
GM.Config.startinghealth                = 100
-- startingmoney - Argent dans le portefeuille à la toute première connexion.
GM.Config.startingmoney                 = 100000
-- stunstickdamage - Dégâts de la matraque électrique sur les entités.
-- Entre 0 et 1 : dégâts relatifs (1 retire toute la vie de l'entité).
-- Au-dessus de 1 : dégâts absolus.
GM.Config.stunstickdamage               = 1000
-- vehiclecost - Prix pour devenir propriétaire d'un véhicule.
GM.Config.vehiclecost                   = 40
-- wallettaxmax - Pourcentage d'impôt maximum.
GM.Config.wallettaxmax                  = 5
-- wallettaxmin - Pourcentage d'impôt minimum.
GM.Config.wallettaxmin                  = 1
-- wallettaxtime - Intervalle en secondes entre deux prélèvements d'impôt. Nécessite un redémarrage du serveur.
GM.Config.wallettaxtime                 = 600
-- wantedtime - Durée d'un avis de recherche (en secondes).
GM.Config.wantedtime                    = 300
-- walkspeed - Vitesse de marche maximale.
GM.Config.walkspeed                     = 160
-- falldamagedamper - Atténuation des dégâts de chute réalistes. 15 par défaut. Plus c'est bas, plus ça fait mal.
GM.Config.falldamagedamper              = 15
-- falldamageamount - Dégâts de base d'une chute (dégâts de chute fixes). 10 par défaut.
GM.Config.falldamageamount              = 10
-- printeroverheatchance - Probabilité de surchauffe d'une imprimante. Plus c'est haut, plus c'est rare (minimum 3, 22 par défaut).
GM.Config.printeroverheatchance         = 22
-- printerreward - Récompense pour la destruction d'une imprimante à billets.
GM.Config.printerreward                 = 950

--[[---------------------------------------------------------------------------
Distances du chat
Distances en unités Source (à peu près des pouces)
---------------------------------------------------------------------------]]
GM.Config.talkDistance    = 250
GM.Config.whisperDistance = 90
GM.Config.yellDistance    = 550
GM.Config.meDistance      = 250
GM.Config.voiceDistance   = 550

--[[---------------------------------------------------------------------------
Autres paramètres
---------------------------------------------------------------------------]]

-- Classe des liasses de billets. Changez-la pour utiliser votre propre entité d'argent !
-- Remarque : l'entité doit gérer la méthode "Setamount" (ou la DTVar amount).
GM.Config.MoneyClass = "spawned_money"
-- Pour garder l'argent par défaut mais changer son modèle, c'est ici :
GM.Config.moneyModel = "models/props/cs_assault/money.mdl"
-- Son joué pour tous les joueurs quand un couvre-feu est déclenché.
-- Remarque : n'oubliez pas le dossier où se trouve le fichier son.
GM.Config.lockdownsound = "npc/overwatch/cityvoice/f_confirmcivilstatus_1_spkr.wav"

-- Thème d'interface de DarkRP. Mettre "default" pour le thème derma par défaut de GMod.
GM.Config.DarkRPSkin = "DarkRP"
GM.Config.currency = "€"
GM.Config.currencyThousandSeparator = ","
GM.Config.chatCommandPrefix = "/"
GM.Config.F1MenuHelpPage = "https://darkrp.miraheze.org/wiki/Main_Page"
GM.Config.F1MenuHelpPageTitle = "Wiki DarkRP"

-- Son joué à chaque notification DarkRP
GM.Config.notificationSound = "buttons/lightswitch2.wav"

-- SteamID et rangs : les joueurs listés reçoivent ce rang à leur connexion.
GM.Config.DefaultPlayerGroups = {
    ["STEAM_0:0:00000000"] = "superadmin",
    ["STEAM_0:0:11111111"] = "admin",
}

-- Modules de cet addon qui sont désactivés.
GM.Config.DisabledCustomModules = {
    ["hudreplacement"] = false,
    ["extraf4tab"] = false,
}

-- Armes que les joueurs n'ont pas le droit de lâcher. Les armes à true ne peuvent pas être lâchées.
GM.Config.DisallowDrop = {
    ["arrest_stick"] = true,
    ["door_ram"] = true,
    ["gmod_camera"] = true,
    ["gmod_tool"] = true,
    ["keys"] = true,
    ["lockpick"] = true,
    ["med_kit"] = true,
    ["pocket"] = true,
    ["stunstick"] = true,
    ["unarrest_stick"] = true,
    ["weapon_keypadchecker"] = true,
    ["weapon_physcannon"] = true,
    ["weapon_physgun"] = true,
    ["weaponchecker"] = true,
    ["tfa_acr"] = true,
    ["tfa_auga3"] = true,
    ["tfa_m416"] = true,
    ["tfa_l85"] = true,
    ["tfa_m4a1"] = true,
    ["tfa_minigun"] = true,
    ["tfa_m249lmg"] = true,
    ["tfa_pkm"] = true,
    ["tfa_glock"] = true,
    ["tfa_hk45"] = true,
    ["tfa_m29satan"] = true,
    ["tfa_luger"] = true,
    ["tfa_ithacam37"] = true,
    ["tfa_spas12"] = true,
    ["tfa_1887winchester"] = true,
    ["tfa_honeybadger"] = true,
    ["tfa_vector"] = true,
    ["tfa_mp40"] = true,
    ["tfa_thompson"] = true,
    ["weapon_r_handcuffs"] = true,
    ["vc_spikestrip_wep"] = true,
    ["vc_jerrycan"] = true,
    ["vc_wrench"] = true,
    ["weapon_catswep"] = true,
    ["weapon_dogswep"] = true,
    ["bandage"] = true,
    ["smedicmod_defrib"] = true,
    ["smedicmod_admindefrib"] = true,
    ["smedicmod_medkit"] = true,
    ["smedicmod_syrheal"] = true,
    ["smedicmod_syrpoison"] = true,
    ["mkfishs_rod"] = true,
    ["mkmecanic_wrench"] = true,
    ["weapon_357"] = true,
    ["weapon_ar2"] = true,
    ["weapon_bugbait"] = true,
    ["weapon_crossbow"] = true,
    ["weapon_crowbar"] = true,
    ["weapon_frag"] = true,
    ["weapon_physcannon"] = true,
    ["weapon_pistol"] = true,
    ["weapon_rpg"] = true,
    ["weapon_shotgun"] = true,
    ["weapon_slam"] = true,
    ["weapon_smg1"] = true,
    ["weapon_stunstick"] = true,
    ["dps_weapon"] = true,
    ["weapon_stungun"] = true,
    ["bkeypads_cracker"] = true,
    ["bkeycard"] = true,
    ["tfa_ins2_arx160"] = true,
    ["weapon_squid_knife"] = true,
    ["weapon_neon_rifle"] = true,
    ["tfa_ins2_akvalentin"] = true,
    ["tfa_bat"] = true,
    ["tfa_cane"] = true,
    ["tfa_paddle"] = true,
    ["tfa_paddle2"] = true,
    ["tfa_pump"] = true,
    ["tfa_rose"] = true,
    ["tfa_roses"] = true,
    ["tfa_whip"] = true,
    ["tfa_whip2"] = true,
    ["tfa_wine"] = true,
    ["tfa_watergun"] = true,
    ["tfa_knif_pool_m"] = true,
    ["tfa_mw_aac_deepspace"] = true,
    ["tfa_ins2_warface_amp_dsr1_nikke_d"] = true,
    -- cocktails Molotov (sunseteasy_pompier) : ni /drop, ni coffre de gang
    ["weapon_sunseteasy_molotov"] = true,
    ["weapon_sunseteasy_pyromane"] = true,
}

-- Armes données à chaque apparition.
GM.Config.DefaultWeapons = {
    "keys",
    "weapon_physcannon",
    "gmod_camera",
    "gmod_tool",
    "weapon_physgun",
    "weapon_fists",
    "itemstore_pickup"
}

-- Remplacement des catégories.
-- REMARQUE : la catégorie se choisit dans le champ "category" de vos métiers, cargaisons, entités, munitions, pistolets et véhicules.
-- Ce tableau sert UNIQUEMENT à changer la catégorie des éléments _par défaut_ de DarkRP.
-- Il ne marche PAS pour vos propres éléments.
-- La catégorie doit exister dans darkrp_customthings/categories.lua, sinon ça ne marchera pas !
-- Les noms à gauche sont les noms internes des éléments de DarkRP : ne pas les traduire.
GM.Config.CategoryOverride = {
    jobs = {
        ["Citizen"]                             = "Citizens",
        ["Hobo"]                                = "Citizens",
        ["Gun Dealer"]                          = "Citizens",
        ["Medic"]                               = "Citizens",
        ["Civil Protection"]                    = "Civil Protection",
        ["Gangster"]                            = "Gangsters",
        ["Mob boss"]                            = "Gangsters",
        ["Civil Protection Chief"]              = "Civil Protection",
        ["Mayor"]                               = "Civil Protection",
    },
    entities = {
        ["Drug lab"]                            = "Other",
        ["Money printer"]                       = "Other",
        ["Gun lab"]                             = "Other",

    },
    shipments = {
        ["AK47"]                                = "Rifles",
        ["MP5"]                                 = "Rifles",
        ["M4"]                                  = "Rifles",
        ["Mac 10"]                              = "Other",
        ["Pump shotgun"]                        = "Shotguns",
        ["Sniper rifle"]                        = "Snipers",

    },
    weapons = {
        ["Desert eagle"]                        = "Pistols",
        ["Fiveseven"]                           = "Pistols",
        ["Glock"]                               = "Pistols",
        ["P228"]                                = "Pistols",
    },
    vehicles = {}, -- Il n'y a aucun véhicule par défaut.
    ammo = {
        ["Pistol ammo"]                         = "Other",
        ["Shotgun ammo"]                        = "Other",
        ["Rifle ammo"]                          = "Other",
    },
}

-- Armes données aux admins, en plus des armes par défaut, des armes du métier et de GM.Config.AdminsCopWeapons.
GM.Config.AdminWeapons = {
    "weapon_keypadchecker",
}

-- Lois par défaut : elles ne peuvent pas être modifiées en jeu.
GM.Config.DefaultLaws = {
    "Loi de la Ville de Sunset Easy RP",
}

GM.Config.PocketBlacklist = {
    ["fadmin_jail"] = true,
    ["meteor"] = true,
    ["door"] = true,
    ["func_"] = true,
    ["player"] = true,
    ["beam"] = true,
    ["worldspawn"] = true,
    ["env_"] = true,
    ["path_"] = true,
    ["prop_physics"] = true,
    ["money_printer"] = true,
    ["gunlab"] = true,
    ["prop_dynamic"] = true,
    ["prop_vehicle_prisoner_pod"] = true,
    ["keypad_wire"] = true,
    ["gmod_button"] = true,
    ["gmod_rtcameraprop"] = true,
    ["gmod_cameraprop"] = true,
    ["gmod_dynamite"] = true,
    ["gmod_thruster"] = true,
    ["gmod_light"] = true,
    ["gmod_lamp"] = true,
    ["gmod_emitter"] = true,
}

-- Ces armes sont considérées comme « légales » lors d'une fouille : elles ne sont pas confisquées.
-- Ce paramètre s'ajoute à GM.Config.weaponCheckerHideDefault et GM.Config.weaponCheckerHideNoLicense.
-- Le premier rend légales les armes par défaut (GM.Config.DefaultWeapons et, pour un admin, GM.Config.AdminWeapons) ainsi que les armes du métier.
-- Le second rend légales les armes de GM.NoLicense (voir licenseweapons.lua).
-- Même format que GM.Config.DisallowDrop.
GM.Config.noStripWeapons = {

}

-- Les entités listées ici ne sont pas supprimées quand un joueur change de métier.
-- Ne s'applique que si removeclassitems vaut true.
-- Remarque : une entité n'est supprimée que si le nouveau métier n'a pas le droit de l'avoir.
GM.Config.preventClassItemRemoval = {
    ["gunlab"] = false,
    ["microwave"] = false,
    ["spawned_shipment"] = false,
}

-- Propriétés du menu contextuel (clic droit) : true = autorisée. À false ou absente de la liste = bloquée.
GM.Config.allowedProperties = {
    remover = false,
    ignite = false,
    extinguish = false,
    keepupright = false,
    gravity = false,
    collision = false,
    skin = true,
    bodygroups = true,
}

--[[---------------------------------------------------------------------------
Menu F4
---------------------------------------------------------------------------]]
-- Masque (au lieu de griser) les objets que vous ne pouvez pas acheter et les métiers que vous ne pouvez pas prendre.
-- Masque dans tous les cas : pas assez d'argent, métier complet ou toute autre raison.
GM.Config.hideNonBuyable = false

-- Masque uniquement ce qui n'est pas pour votre métier (ou ce que le customCheck refuse).
-- Avec cette option à true et hideNonBuyable à false, vous VERREZ par exemple les objets trop chers pour vous,
-- mais pas les cargaisons du vendeur d'armes si vous êtes citoyen.
GM.Config.hideTeamUnbuyable = true

--[[---------------------------------------------------------------------------
Module AFK
---------------------------------------------------------------------------]]
-- Durée d'inactivité avant la rétrogradation.
GM.Config.afkdemotetime = 600
-- Empêche de passer AFK en boucle.
GM.Config.AFKDelay = 300

--[[---------------------------------------------------------------------------
Module des contrats (tueur à gages)
---------------------------------------------------------------------------]]
-- Prix minimum d'un contrat.
GM.Config.minHitPrice = 200
-- Prix maximum d'un contrat.
GM.Config.maxHitPrice = 50000
-- Distance minimum entre le tueur à gages et son client au moment de conclure le contrat.
GM.Config.minHitDistance = 150
-- Texte indiquant qu'on peut appuyer sur E sur le tueur à gages pour lui demander un contrat.
GM.Config.hudText = "Je suis tueur à gages.\nAppuyez sur E sur moi pour demander un contrat !"
-- Texte affiché au-dessus du tueur à gages quand il a un contrat.
GM.Config.hitmanText = "Contrat\naccepté !"
-- Délai de protection d'une cible (pour éviter qu'elle soit tuée en boucle).
GM.Config.hitTargetCooldown = 120
-- Délai avant qu'un client puisse commander un autre contrat (à partir de l'acceptation du contrat).
GM.Config.hitCustomerCooldown = 240

--[[---------------------------------------------------------------------------
Module de la faim
---------------------------------------------------------------------------]]
-- hungerspeed <Quantité> - Vitesse à laquelle les joueurs ont faim (2 par défaut).
GM.Config.hungerspeed = 0.15
-- starverate <Quantité> - Vie retirée chaque seconde à un joueur affamé (3 par défaut).
GM.Config.starverate = 1
]=])
A("addons/darkrpmodification/lua/","darkrp_customthings/agendas.lua",[=[
--[[---------------------------------------------------------------------------
Agendas de DarkRP
---------------------------------------------------------------------------
Un agenda est rédigé par son gestionnaire et lu par le gestionnaire et les métiers qui y sont rattachés.


CRÉER UN AGENDA :
AddAgenda(Titre de l'agenda, Gestionnaire (qui le rédige), {Lecteurs (ceux qui le voient et le suivent)})
---------------------------------------------------------------------------]]
-- Exemple : AddAgenda("Agenda des gangsters", TEAM_MOB, {TEAM_GANG})
-- Exemple : AddAgenda("Agenda de la police", TEAM_MAYOR, {TEAM_CHIEF, TEAM_POLICE})
]=])
A("addons/darkrpmodification/lua/","darkrp_customthings/ammo.lua",[=[
--[[---------------------------------------------------------------------------
Types de munitions
---------------------------------------------------------------------------
Boîtes de munitions achetables dans le menu F4.

Ajoutez vos munitions personnalisées dans ce fichier. Voici la syntaxe :
DarkRP.createAmmoType("typeDeMunition", {
    name = "Nom des munitions",
    model = "Modèle",
    price = 1234,
    amountGiven = 5678,
    customCheck = function(ply) return ply:IsAdmin()
})

typeDeMunition : le nom de la munition reconnu par Garry's Mod.
   Dans le shared.lua de votre SWEP, il se trouve à côté de
   SWEP.Primary.Ammo = "NOM DE LA MUNITION"
   ou
   SWEP.Secondary.Ammo = "NOM DE LA MUNITION"
   Les munitions par défaut de GMod sont listées ici : https://wiki.facepunch.com/gmod/Default_Ammo_Types

name : le nom que vous voulez donner aux munitions. Libre.

model : le modèle des munitions dans le menu F4.

price : le prix des munitions.

amountGiven : le nombre de balles données à chaque achat.

customCheck : (Facultatif ! Avancé !) une fonction Lua qui décide qui peut acheter ces munitions.
    Même principe que le customCheck des métiers et des cargaisons.
    Paramètres :
        ply : le joueur qui essaie d'acheter les munitions

Exemples ci-dessous !

Munitions de pistolet. Utilisées par le P228, le Desert Eagle et tous les autres pistolets.
Cet exemple se distingue des trois suivants par l'utilisation du « custom check ».
Exemple 1 :

DarkRP.createAmmoType("pistol", {
    name = "Munitions de pistolet",
    model = "models/Items/BoxSRounds.mdl",
    price = 30,
    amountGiven = 24,
    customCheck = function(ply) return
        table.HasValue({TEAM_EX_CONNORKENWAY}, ply:Team())
    end,
    CustomCheckFailMsg = "Ces munitions sont réservées à Connor !",
})

Cartouches, pour les fusils à pompe
Exemple 2 :

DarkRP.createAmmoType("buckshot", {
    name = "Munitions de fusil à pompe",
    model = "models/Items/BoxBuckshot.mdl",
    price = 50,
    amountGiven = 8
})

Munitions de fusil, en général pour les fusils d'assaut
Exemple 3 :

DarkRP.createAmmoType("ar2", {
    name = "Munitions de fusil",
    model = "models/Items/BoxMRounds.mdl",
    price = 80,
    amountGiven = 30
})

Munitions de SMG, en général pour les petites armes automatiques légères.
Exemple 4 :
DarkRP.createAmmoType("smg1", {
    name = "Munitions de SMG",
    model = "models/Items/BoxMRounds.mdl",
    price = 20,
    amountGiven = 30
})

Ajoutez les nouveaux types de munitions sous la ligne suivante !
---------------------------------------------------------------------------]]
]=])
A("addons/darkrpmodification/lua/","darkrp_customthings/categories.lua",[=[
--[[-----------------------------------------------------------------------
Catégories
---------------------------------------------------------------------------
Les catégories du menu F4.

Plus d'informations sur cette page :
https://darkrp.miraheze.org/wiki/DarkRP:Categories

Si la page est inaccessible, voici un exemple commenté :

DarkRP.createCategory{
    name = "Citoyens", -- Nom de la catégorie.
    categorises = "jobs", -- Ce qu'elle classe. OBLIGATOIREMENT "jobs", "entities", "shipments", "weapons", "vehicles" ou "ammo".
    startExpanded = true, -- La catégorie est-elle dépliée à l'ouverture du menu F4 ?
    color = Color(0, 107, 0, 255), -- Couleur de l'en-tête de la catégorie.
    canSee = function(ply) return true end, -- FACULTATIF : le joueur peut-il voir cette catégorie ET TOUT SON CONTENU ?
    sortOrder = 100, -- FACULTATIF : position de la catégorie. Petit nombre = en haut, grand nombre = en bas. 100 par défaut.
}

Attention : le nom d'une catégorie sert d'identifiant. Le renommer oblige à mettre à jour
le champ category de tous les métiers et objets qui l'utilisent.

Ajoutez les nouvelles catégories sous la ligne suivante !
---------------------------------------------------------------------------]]

DarkRP.createCategory{
    name = "Citoyen",
    categorises = "jobs",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    sortOrder = 0,
}

DarkRP.createCategory{
    name = "Légal",
    categorises = "jobs",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    sortOrder = 1,
}

DarkRP.createCategory{
    name = "Illégal",
    categorises = "jobs",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    sortOrder = 2,
}

DarkRP.createCategory{
    name = "Services Publics",
    categorises = "jobs",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    sortOrder = 2,
}

DarkRP.createCategory{
    name = "Fun",
    categorises = "jobs",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    sortOrder = 2,
}

DarkRP.createCategory{
    name = "Police",
    categorises = "jobs",
    startExpanded = true,
    color = Color(0, 95, 228),
    sortOrder = 2,
}

DarkRP.createCategory{
    name = "Mairie",
    categorises = "jobs",
    startExpanded = true,
    color = Color(248, 8, 8),
    sortOrder = 2,
}]=])
A("addons/darkrpmodification/lua/","darkrp_customthings/demotegroups.lua",[=[
--[[---------------------------------------------------------------------------
Groupes de rétrogradation
---------------------------------------------------------------------------
Quand un chef de la police est rétrogradé, on veut aussi l'empêcher de redevenir simple policier.
C'est à ça que servent les groupes de rétrogradation.

Un joueur rétrogradé d'un métier du groupe est banni de TOUS les métiers du groupe.
Les exemples ci-dessous sont les groupes de rétrogradation par défaut.

CRÉER UN GROUPE DE RÉTROGRADATION :
DarkRP.createDemoteGroup("Nom du groupe", {TEAM1, TEAM2})
---------------------------------------------------------------------------]]


-- Exemple : DarkRP.createDemoteGroup("Policiers", {TEAM_POLICE, TEAM_CHIEF})
-- Exemple : DarkRP.createDemoteGroup("Gangsters", {TEAM_GANG, TEAM_MOB})
]=])
A("addons/darkrpmodification/lua/","darkrp_customthings/doorgroups.lua",[=[
--[[---------------------------------------------------------------------------
Groupes de portes
---------------------------------------------------------------------------
Le propriétaire du serveur peut attribuer certaines portes à un groupe de personnes, défini par leurs métiers.


CRÉER UN GROUPE DE PORTES :
AddDoorGroup("NOM DU GROUPE, affiché quand on regarde la porte", Team1, Team2, team3, team4, etc.)

Attention : les portes enregistrent le NOM du groupe. Renommer un groupe détache les portes
qui lui étaient attribuées : il faut alors les réattribuer en jeu.
---------------------------------------------------------------------------]]


-- Exemple : AddDoorGroup("Policiers et maire uniquement", TEAM_CHIEF, TEAM_POLICE, TEAM_MAYOR)
-- Exemple : AddDoorGroup("Vendeur d'armes uniquement", TEAM_GUN)

AddDoorGroup("Vendeur d'armes", TEAM_GUN)
AddDoorGroup("Medecin", TEAM_MEDIC)
AddDoorGroup("Caserne des pompiers", TEAM_CHEFPOMPIER, TEAM_POMPIER)
AddDoorGroup("Police", TEAM_CHIEF, TEAM_POLICE)
AddDoorGroup("Banque", TEAM_BANQUIER)
AddDoorGroup("Mairie", TEAM_MAYOR, TEAM_SECMAIRE, TEAM_GARDEMAIRE)]=])
A("addons/darkrpmodification/lua/","darkrp_customthings/entities.lua",[=[
--[[---------------------------------------------------------------------------
Entités personnalisées de DarkRP
---------------------------------------------------------------------------

Ce fichier contient vos entités personnalisées,
ainsi que les entités de DarkRP que vous avez modifiées.

Remarque : pour modifier une entité par défaut de DarkRP, désactivez-la d'abord dans darkrp_config/disabled_defaults.lua,
    puis copiez-collez-la dans ce fichier et modifiez-la.

Les entités par défaut se trouvent ici :
https://github.com/FPtje/DarkRP/blob/master/gamemode/config/addentities.lua#L111

Exemples et explications sur cette page du wiki :
http://wiki.darkrp.com/index.php/DarkRP:CustomEntityFields

Ajoutez les entités sous la ligne suivante :
---------------------------------------------------------------------------]]

DarkRP.createEntity("Caisse enregistreuse", {
    ent = "mkguns_cashregister",
    model = "models/sickness/cashregister_pos.mdl",
    price = 100,
    max = 1,
    cmd = "armecaisse",
    allowed = {TEAM_GUN},
})

DarkRP.createEntity("Bureau d'entreprise", {
    ent = "mkentrep_tent",
    model = "models/props_wasteland/controlroom_desk001a.mdl",
    price = 100,
    max = 4,
    cmd = "nouvellecomandepdg",
    allowed = {TEAM_PDG},
})

-----------------------------Drogue-----------------------------

DarkRP.createEntity("Production de Meth", {
    ent = "mkmeth_tent",
    model = "models/zerochain/zmlab/zmlab_combiner.mdl",
    price = 100,
    max = 1,
    cmd = "methjob",
    allowed = {TEAM_METH},
})

DarkRP.createEntity("Production de Weed", {
    ent = "mkweed_tent",
    model = "models/zerochain/props_growop2/zgo2_tent01.mdl",
    price = 100,
    max = 1,
    cmd = "weedjob",
    allowed = {TEAM_WEED},
})

DarkRP.createEntity("Production de Cocaine", {
    ent = "mkcocaine_tent",
    model = "models/props_c17/furnitureStove001a.mdl",
    price = 100,
    max = 1,
    cmd = "cocainejob",
    allowed = {TEAM_COCAINE},
})

-----------------------------Categorie-----------------------------
-- Les noms "Other", "Rifles", "Pistols"... sont des identifiants : DarkRP range d'office dans "Other"
-- tout ce qui n'a pas de catégorie, et d'autres addons (bKeypads...) utilisent "Other". Ne pas les renommer.

DarkRP.createCategory{
    name = "Other",
    categorises = "entities",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 255,
}

DarkRP.createCategory{
    name = "Other",
    categorises = "shipments",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 255,
}

DarkRP.createCategory{
    name = "Rifles",
    categorises = "shipments",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 100,
}

DarkRP.createCategory{
    name = "illegale",
    categorises = "shipments",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 103,
}

DarkRP.createCategory{
    name = "Shotguns",
    categorises = "shipments",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 101,
}

DarkRP.createCategory{
    name = "Snipers",
    categorises = "shipments",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 102,
}

DarkRP.createCategory{
    name = "Pistols",
    categorises = "weapons",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 100,
}

DarkRP.createCategory{
    name = "Other",
    categorises = "weapons",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 255,
}

DarkRP.createCategory{
    name = "Other",
    categorises = "vehicles",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 255,
}
]=])
A("addons/darkrpmodification/lua/","darkrp_customthings/food.lua",[=[
--[[---------------------------------------------------------------------------
Nourriture personnalisée de DarkRP
---------------------------------------------------------------------------

Ce fichier contient votre nourriture personnalisée,
ainsi que la nourriture de DarkRP que vous avez modifiée.

CE FICHIER N'EST CHARGÉ QUE SI LE MODULE HUNGERMOD EST ACTIVÉ DANS darkrp_config/disabled_defaults.lua.
IL EST DÉSACTIVÉ PAR DÉFAUT.

Remarque : pour modifier un aliment par défaut de DarkRP, désactivez-le d'abord dans darkrp_config/disabled_defaults.lua,
    puis copiez-collez-le dans ce fichier et modifiez-le.

La nourriture par défaut se trouve ici :
https://github.com/FPtje/DarkRP/blob/master/gamemode/modules/hungermod/sh_init.lua#L33

Ajoutez la nourriture sous la ligne suivante :
---------------------------------------------------------------------------]]
]=])
A("addons/darkrpmodification/lua/","darkrp_customthings/groupchats.lua",[=[
--[[---------------------------------------------------------------------------
Chats de groupe
---------------------------------------------------------------------------
Chat d'équipe réservé à certains métiers.
Par exemple, avec le chat de groupe de la police par défaut, les policiers, les chefs et le maire
peuvent se parler avec /g ou le chat d'équipe.

CRÉER UN CHAT DE GROUPE :
Méthode simple :
GAMEMODE:AddGroupChat(Liste des variables de métier séparées par des virgules)

Méthode avancée :
GAMEMODE:AddGroupChat(une fonction qui prend ply en argument et renvoie si ce joueur fait partie du groupe)
Réservé à ceux qui savent coder en Lua.

---------------------------------------------------------------------------]]
-- Exemple : GAMEMODE:AddGroupChat(TEAM_MOB, TEAM_GANG)
-- Exemple : GAMEMODE:AddGroupChat(function(ply) return ply:isCP() end)
]=])
A("addons/darkrpmodification/lua/","darkrp_customthings/jobs.lua",[=[
--[[---------------------------------------------------------------------------
Métiers personnalisés de DarkRP
---------------------------------------------------------------------------
Ce fichier contient vos métiers personnalisés,
ainsi que les métiers de DarkRP que vous avez modifiés.

Remarque : pour modifier un métier par défaut de DarkRP, désactivez-le d'abord dans darkrp_config/disabled_defaults.lua,
      puis copiez-collez-le dans ce fichier et modifiez-le.

Les métiers par défaut se trouvent ici :
https://github.com/FPtje/DarkRP/blob/master/gamemode/config/jobrelated.lua

Exemples et explications sur cette page du wiki :
https://darkrp.miraheze.org/wiki/DarkRP:CustomJobFields

Ajoutez vos métiers personnalisés sous la ligne suivante :
---------------------------------------------------------------------------]]

TEAM_CITIZEN = DarkRP.createJob("Citoyen", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/Group01/Female_01.mdl",
        "models/player/Group01/Female_02.mdl",
        "models/player/Group01/Female_03.mdl",
        "models/player/Group01/Female_04.mdl",
        "models/player/Group01/Female_06.mdl",
        "models/player/group01/male_01.mdl",
        "models/player/Group01/Male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/Male_04.mdl",
        "models/player/Group01/Male_05.mdl",
        "models/player/Group01/Male_06.mdl",
        "models/player/Group01/Male_07.mdl",
        "models/player/Group01/Male_08.mdl",
        "models/player/Group01/Male_09.mdl"
    },
    description = [[Le métier de départ de tout joueur : pas de limite de places, pas d'équipement.
C'est le seul métier admis dans la Zone Gunfight : appuyez sur E sur le PNJ « Zone Gunfight » (ou tapez zonegf dans la console).
Dans l'arène (10 joueurs max), choisissez un kit d'armes ou gardez les vôtres : chaque kill vous rend toute votre vie et 100 d'armure.
C'est aussi le seul métier qui garde l'apparence de votre personnage personnalisé.
Vous redevenez Citoyen automatiquement si vous passez AFK.]],
    weapons = {},
    command = "bexfdvgr",
    max = 0,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Citoyen"
})

TEAM_PECHE = DarkRP.createJob("Pecheur", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/zelpa/fisherman.mdl"
    },
    description = [[Pêchez dans les zones de pêche de la ville avec votre canne.
Dans une zone, faites clic gauche : vous restez immobile 5 secondes puis attrapez un poisson.
Votre sac contient 100 poissons maximum.
Revendez tout le sac d'un coup au PNJ « Revendeur de poissons » (touche E).
Prix : Sardine 50€, Merlan 75€, Dorade 100€, Thon 200€, Espadon 300€, et le Requin (1% de chance) : 10 000€ !
VIP Or, Diamant et Légendaire : appuyez sur E pendant la pêche pour pêcher automatiquement.
Attention : votre sac se vide si vous mourez.]],
    weapons = {"mkfishs_rod"},
    command = "bezrzxfdvgr",
    max = 0,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Légal"
})

TEAM_HOBOO = DarkRP.createJob("Clochard", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/eli.mdl"
    },
    description = [[Survivez dans la rue, sans rien d'autre que vos deux armes... très personnelles.
« Rots & Pets » : clic gauche pour péter (nuage vert), clic droit pour roter (nuage jaune), entendu par tout le voisinage.
« Lance caca » : clic gauche pour lancer un caca, sans dégâts, qui reste 5 secondes au sol.
La police ne peut pas vous confisquer ces deux objets.
Pour gagner de quoi vivre, faites la manche : les passants vous donnent ce qu'ils veulent (/give).]],
    weapons = {"shobojob_actionwep", "shobojob_poop"},
    command = "grosclochard",
    max = 4,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Fun"
})

-- Père Noël : réservé aux VIP payants de la boutique (VIP Or, Diamant, Légendaire) et aux superadmins,
-- comme le Pyromane et le Chef des pompiers. Rangé dans « Fun » du F4 (sunset_f4menu/sh_config.lua).
local PERENOEL_GROUPS = {
    vipor = true, vipdiamond = true, viplegendary = true,
    superadmin = true,
}
TEAM_PERENOEL = DarkRP.createJob("Père Noel", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/christmas/santa.mdl"
    },
    description = [[Enfilez le costume rouge et faites vivre Noël en ville. Réservé aux VIP (VIP Or, Diamant ou Légendaire, en boutique).
Saluez les passants, posez pour les photos, écoutez les vœux des habitants et offrez des cadeaux si le cœur vous en dit.
Gardez la magie de Noël : petits et grands vous reconnaîtront de loin.]],
    weapons = {""},
    command = "gfsdgsd",
    max = 2,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Fun",
    customCheck = function(ply)
        if SunsetVIP then return SunsetVIP.Dans(ply, PERENOEL_GROUPS) end
        return PERENOEL_GROUPS[ply:GetUserGroup()] == true
    end,
    CustomCheckFailMsg = "Métier réservé aux VIP (VIP Or, Diamant ou Légendaire) : rendez-vous en boutique.",
})

TEAM_MECA = DarkRP.createJob("Mecanicien", {
    color = Color(255, 214, 9),
    model = {
        "models/player/odessa.mdl"
    },
    description = [[Réparez les véhicules de la ville avec votre clé.
Clé en main, vous voyez l'état (en %) de tous les véhicules autour de vous.
Visez un véhicule vide et faites clic gauche : il est réparé instantanément à 100%, fumée et incendie compris.
Les réparations ne sont pas payées automatiquement : fixez votre prix avec le client (/give).
Les joueurs vous appellent depuis l'application Services de leur téléphone (« Mécanicien ») : acceptez l'appel pour voir leur position pendant 60 secondes.
Soyez compétitif : le PNJ « Réparateur de véhicule » facture 25 000€ la réparation.]],
    weapons = {"mkmecanic_wrench"},
    command = "bexzdzfdvgr",
    max = 3,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Services Publics"
})

TEAM_GUN = DarkRP.createJob("Vendeur d'armes", {
    color = Color(255, 140, 0, 255),
    model = "models/player/monk.mdl",
    description = [[Commandez des armes en gros et revendez-les aux habitants.
Achetez une « Caisse enregistreuse » dans l'onglet Entités (100€) et appuyez sur E dessus pour ouvrir le site ARMURERIE-EASYRP.
Vous payez la commande au prix de gros : pistolets 5 000 à 7 500€, SMG 10 000 à 15 000€, fusils d'assaut 20 000 à 75 000€, Mossberg 40 000€, kevlar 5 000 à 30 000€, munitions par boîtes de 50.
9 articles maximum par commande (1 de chaque arme) et 4 caisses en attente au plus.
La caisse de livraison apparaît à côté de votre caisse enregistreuse : attention, n'importe qui peut l'ouvrir avec E.
Votre bénéfice, c'est le prix que vous négociez avec le client.
VIP : -10% (Or), -25% (Diamant), -50% (Légendaire) sur vos commandes.
Vos caisses disparaissent si vous vous déconnectez ou changez de métier.
Rappelez à vos clients le permis de port d'arme (léger pour les pistolets, lourd pour le reste) : la police le contrôle.]],
    weapons = {},
    command = "gundezzzaler",
    max = 2,
    salary = GAMEMODE.Config.normalsalary,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Services Publics",
})

TEAM_CITYWORKER = DarkRP.createJob("Agent d'entretien", {
    color = Color(20, 150, 20, 255),
    model = "models/player/eli.mdl",
    description = [[Réparez la ville : dès que vous n'avez plus d'intervention, une nouvelle vous est attribuée en moins de 15 secondes.
Suivez le repère à l'écran jusqu'au lieu, puis faites clic gauche avec le bon outil :
- Débris : Pelle
- Fuite d'eau ou bouche d'incendie : Clé
- Problème électrique : Pince électrique
Vous restez immobile 20 secondes pendant la réparation, puis touchez 4 000€.
F2 ou vous éloigner annule la réparation.]],
    weapons = {"cityworker_pliers", "cityworker_shovel", "cityworker_wrench"},
    command = "cityworking",
    max = 4,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Services Publics"
})

TEAM_TAXI = DarkRP.createJob("Conducteur de Taxi", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/group01/male_01.mdl",
        "models/player/Group01/Male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/Male_07.mdl",
        "models/player/Group01/Male_08.mdl",
        "models/player/Group01/Male_09.mdl"
    },
    description = [[Transportez les habitants d'un bout à l'autre de la ville.
Des clients vous attendent automatiquement en ville : suivez le repère, arrêtez-vous à côté du client avec la Peugeot 406 Taxi (ils ne montent que dans celle-ci), il monte à bord. Déposez-le à sa destination pour toucher 5 000€ par course (!annulercourse pour annuler).
Le client vous note sur 5 étoiles : chaque accident pendant la course lui en fait perdre une, et vous perdez 20 % de la prime par étoile perdue.
Les joueurs peuvent aussi vous appeler depuis l'application Services de leur téléphone (« Taxi ») : fixez le prix avec eux et faites-vous payer en main propre (/give).
Aucune voiture n'est fournie : la Peugeot 406 Taxi s'achète au Marketplace.]],
    weapons = {""},
    command = "taximen",
    max = 4,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Légal"
})

TEAM_CHIEN = DarkRP.createJob("Chien", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/dizcordum/skyrim/dawnguard_husky.mdl"
    },
    description = [[Incarnez un chien : interdit de parler, communiquez uniquement en aboyant.
Clic gauche : mordre (25 dégâts).
Clic droit : aboiement agressif.
R : aboiement amical.
Trouvez-vous un maître parmi les habitants, ou vivez votre vie de chien errant.]],
    weapons = {"weapon_dogswep"},
    command = "marleylegentil",
    max = 4,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Fun"
})

TEAM_CHAT = DarkRP.createJob("Chat", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/yevocore/cat/cat.mdl"
    },
    description = [[Incarnez un chat : interdit de parler, communiquez uniquement en miaulant.
Clic gauche : griffer (25 dégâts).
Clic droit : miauler.
R : grogner.
Trouvez-vous un maître parmi les habitants, ou vivez votre vie de chat de gouttière.]],
    weapons = {"weapon_catswep"},
    command = "mioulechatdehans",
    max = 4,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Fun"
})

TEAM_BIGFOOT = DarkRP.createJob("BigFoot", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/winningrook/gtav/bigfoot/bigfoot.mdl"
    },
    description = [[Incarnez la créature légendaire qui rôde autour de la ville.
Restez caché : laissez-vous apercevoir de loin, effrayez les passants, puis disparaissez.
Personne ne doit pouvoir prouver que vous existez : entretenez la légende.]],
    weapons = {""},
    command = "bigfoot",
    max = 2,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Fun"
})

TEAM_GARDE = DarkRP.createJob("Agent de sécurité", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/barney.mdl"
    },
    description = [[Proposez vos services de protection : garde d'un commerce, d'une entreprise ou d'un PDG, escorte de convoi, surveillance d'un bâtiment.
Aucun salaire en plus de la paie : négociez votre tarif avec le client (/give).
Aucune arme n'est fournie : équipez-vous chez le Vendeur d'armes, avec le permis de port d'arme adapté (léger pour les pistolets, lourd pour le reste).]],
    weapons = {""},
    command = "garderandom",
    max = 8,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Services Publics"
})

TEAM_LIVREUR = DarkRP.createJob("Livreur", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/barney.mdl"
    },
    description = [[Prenez une mission auprès du PNJ « Livraisons » (touche E) : 5 livraisons à enchaîner.
Pour chaque livraison, un repère vous indique le lieu, l'objet à livrer et la distance : elle est validée dès que vous arrivez sur place.
Chaque livraison rapporte 8 000€, soit 40 000€ la mission complète.
La prime n'est versée qu'en revenant au PNJ : « Récupérer ma prime ».
Si vous mourez, la mission est annulée et la prime non récupérée est perdue.
Boutique du PNJ : « Meilleure rentabilité », +25% par niveau (3 niveaux, 500 Suncoins chacun), jusqu'à 14 000€ par livraison.]],
    weapons = {""},
    command = "grsdfdfddsfez",
    max = 8,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Légal"
})

-- Addon sunseteasy_journaliste : appareil photo, redaction de la une et pile de journaux a vendre.
-- Prix d'un exemplaire, prime de la ville par vente, taille de la pellicule : sh_config.lua de l'addon.
TEAM_JOURNALISTE = DarkRP.createJob("Journaliste", {
    color = Color(232, 176, 60, 255),
    model = {
        "models/player/magnusson.mdl",
        "models/player/mossman_arctic.mdl"
    },
    description = [[Faites l'actualité de la ville dans « Sunset Easy RP », le journal du serveur.
Appareil photo en main : clic gauche pour photographier, clic droit pour le viseur (molette : zoom, R : noir et blanc ou sépia).
Touche R (ou !redaction) : la rédaction. Cliquez sur les textes de la une pour les écrire et glissez vos photos dans les cadres, puis publiez l'édition en fixant son prix.
Chaque journaliste publie son propre journal, numéroté pour lui (votre n°1, n°2...).
Pile de journaux en main : clic droit pour choisir l'édition à vendre, clic gauche sur un joueur pour la lui proposer. Vous touchez 100% du prix.
Les acheteurs lisent le journal en cliquant dessus, retrouvent leurs anciens numéros avec le clic droit (ou !journaux) et peuvent le jeter avec R.]],
    weapons = {"sunseteasy_appareil_photo", "sunseteasy_journal_vente"},
    command = "journalistqzxkr",
    max = 4,
    salary = GAMEMODE.Config.normalsalary,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Légal"
})

TEAM_PDG = DarkRP.createJob("PDG d'entreprise", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/spike/michael.mdl"
    },
    description = [[Montez votre entreprise : achetez un « Bureau d'entreprise » dans l'onglet Entités (100€, 4 max).
Sur la tablette du bureau (touche E), cliquez « Lancer mon entreprise » puis choisissez votre activité :
- Légale : fournitures Papier, Stylo, Dossier, Client.
- Illégale : fournitures Bitcoin, Virus, Serveur, Botnet, pour une production 1,5 fois plus rentable.
Achetez vos fournitures (10€ l'unité, 5 de chaque en stock), puis « Lancer la production » : un cycle de 60 secondes consomme 1 de chaque et produit 0,1 document.
« Revendre les documents » : 2 875€ le document.
Améliorez la tablette (2 500€ le niveau, 10 max) : +2% de production par niveau.
Boutique Suncoins : production, revente et vitesse +12,5% par niveau, stockage agrandi, machine silencieuse, production automatique.]],
    weapons = {""},
    command = "gdfjfpolreznkgv",
    max = 8,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Légal"
})

TEAM_WEED = DarkRP.createJob("Cannabis EasyRP", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/voikanaa/snoop_dogg.mdl"
    },
    description = [[Produisez de la weed dans votre tente : achetez « Production de Weed » dans l'onglet Entités (100€, 1 max).
Sur la tablette de la tente (touche E), cliquez « Revendiquer cette tente », puis achetez vos ingrédients (graines, terre, eau, engrais : 10€ l'unité, 5 de chaque en stock).
Lancez la production : un cycle de 60 secondes consomme 1 de chaque ingrédient et produit 0,1 kg (environ 1 700€).
Retirez la production (boîte de revente) et apportez-la au PNJ « Revendeur de drogues » (touche E) : 17 000€ le kilo.
Surveillez vos boîtes : un autre joueur du même métier peut les revendre à votre place.
Améliorez la tablette (2 500€ le niveau, 10 max) : +2% de production par niveau.
Boutique Suncoins : production, revente et vitesse +12,5% par niveau, stockage agrandi, machine silencieuse, production automatique.]],
    weapons = {},
    command = "weedcvsdfman",
    max = 0,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal"
})

TEAM_COCAINE = DarkRP.createJob("Cocaine", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/spike/michael.mdl"
    },
    description = [[Produisez de la cocaïne dans votre tente : achetez « Production de Cocaine » dans l'onglet Entités (100€, 1 max).
Sur la tablette de la tente (touche E), cliquez « Revendiquer cette tente », puis achetez vos ingrédients (feuilles de coca, éther, acide, bicarbonate : 10€ l'unité, 5 de chaque en stock).
Lancez la production : un cycle de 60 secondes consomme 1 de chaque ingrédient et produit 0,1 kg (environ 1 700€).
Retirez la production (boîte de revente) et apportez-la au PNJ « Revendeur de drogues » (touche E) : 17 000€ le kilo.
Surveillez vos boîtes : un autre joueur du même métier peut les revendre à votre place.
Améliorez la tablette (2 500€ le niveau, 10 max) : +2% de production par niveau.
Boutique Suncoins : production, revente et vitesse +12,5% par niveau, stockage agrandi, machine silencieuse, production automatique.]],
    weapons = {},
    command = "cocainecvsdfman",
    max = 0,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal"
})

TEAM_METH = DarkRP.createJob("Meth", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/walter/playermodels/walter.mdl"
    },
    description = [[Produisez de la meth dans votre tente : achetez « Production de Meth » dans l'onglet Entités (100€, 1 max).
Sur la tablette de la tente (touche E), cliquez « Revendiquer cette tente », puis achetez vos ingrédients (ammoniac, éphédrine, acide, aluminium : 10€ l'unité, 5 de chaque en stock).
Lancez la production : un cycle de 60 secondes consomme 1 de chaque ingrédient et produit 0,1 kg (environ 1 700€).
Retirez la production (boîte de revente) et apportez-la au PNJ « Revendeur de drogues » (touche E) : 17 000€ le kilo.
Surveillez vos boîtes : un autre joueur du même métier peut les revendre à votre place.
Améliorez la tablette (2 500€ le niveau, 10 max) : +2% de production par niveau.
Boutique Suncoins : production, revente et vitesse +12,5% par niveau, stockage agrandi, machine silencieuse, production automatique.]],
    weapons = {},
    command = "methcvsdfman",
    max = 0,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal"
})

TEAM_PSY = DarkRP.createJob("Psychopathe", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/winningrook/gtav/clowns/clown_000.mdl"
    },
    description = [[Semez la peur en ville sous votre masque de clown, pied-de-biche en main (impossible à lâcher).
Rôdez, surprenez, faites monter la tension... mais restez dans le roleplay : pas de meurtre sans raison.]],
    weapons = {"weapon_crowbar"},
    command = "clowntueur",
    max = 3,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Fun"
})

TEAM_VOLEUR = DarkRP.createJob("Voleur", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/terrorist/terrorist.mdl"
    },
    description = [[Volez sans vous faire prendre.
Crochet : clic gauche sur une porte, un véhicule ou un joueur menotté (pour le libérer). Cliquez quand l'arc passe dans la zone verte pour aller plus vite (20 secondes max).
Casseur de digicode : posez-le sur un digicode, il l'ouvre en 15 secondes. La police peut le détruire.
Vol de voiture : amenez une voiture volée (vide, arrêtée, propriétaire connecté) au PNJ « NPC REVENDEUR » : vous touchez 5% de son prix (100 000€ max).
Braquage de supérette : E sur le commerçant (4 policiers connectés minimum), restez 30 secondes dans la zone, puis ramassez vite les sacs (30 000 à 40 000€ au total) avant qu'un autre ne le fasse. 30 minutes d'attente par commerce.]],
    weapons = {"lockpick", "bkeypads_cracker"},
    command = "voleurdevoiture",
    max = 6,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal"
})

TEAM_TUEURAGAGE = DarkRP.createJob("Tueur à gage", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/terrorist/terrorist.mdl"
    },
    description = [[Exécutez des contrats en toute discrétion.
Trouvez vos clients via les annonces anonymes du Darknet sur le téléphone (catégorie Services) et négociez le prix du contrat.
Aucune arme n'est fournie : équipez-vous chez le Vendeur d'armes.
Chaque contrat doit avoir une raison roleplay : pas de meurtre gratuit.]],
    weapons = {""},
    command = "tueuragege",
    max = 2,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal"
})

TEAM_BLOODS = DarkRP.createJob("Bloods", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/bloodz/slow_1.mdl",
        "models/player/bloodz/slow_2.mdl",
        "models/player/bloodz/slow_3.mdl"
    },
    description = [[Membre du gang des Bloods, armé d'une matraque électrique.
Tenez votre quartier et défendez vos membres face aux Crips.
Rejoignez ou créez une famille (!famille) pour capturer les territoires de la ville : ils rapportent de l'argent à la banque de la famille.]],
    weapons = {"weapon_stunstick"},
    command = "bloodsgang",
    max = 6,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal"
})

TEAM_CRIPS = DarkRP.createJob("Crips", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/cripz/slow_1.mdl",
        "models/player/cripz/slow_2.mdl",
        "models/player/cripz/slow_3.mdl"
    },
    description = [[Membre du gang des Crips, armé d'une matraque électrique.
Tenez votre quartier et défendez vos membres face aux Bloods.
Rejoignez ou créez une famille (!famille) pour capturer les territoires de la ville : ils rapportent de l'argent à la banque de la famille.]],
    weapons = {"weapon_stunstick"},
    command = "cropsgang",
    max = 6,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal"
})

TEAM_BRAQ = DarkRP.createJob("Braqueur", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/payday2/hoxtonold.mdl"
    },
    description = [[Braquez la banque et les supérettes. Crochet et casseur de digicode fournis.
Banque (RockFord Bank) : 4 Policiers connectés minimum. Appuyez sur E sur le coffre : il reste ouvert 60 secondes et chaque E fait tomber une mallette de 100 000€ (5 max). Vous devenez recherché et la police est alertée.
Les mallettes restent verrouillées près du coffre : éloignez-vous d'une quarantaine de mètres, puis appuyez sur E pour les encaisser. Un policier qui en récupère une la renvoie au coffre.
Un braquage de banque par heure maximum.
Supérette : E sur le commerçant (4 policiers connectés), restez 30 secondes dans la zone (20 si vous le braquez avec une arme), puis ramassez 30 000 à 40 000€ en sacs. 30 minutes d'attente par commerce.]],
    weapons = {"lockpick", "bkeypads_cracker"},
    command = "braqueur",
    max = 6,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal"
})

-- Addon sunseteasy_pompier : cocktail Molotov sans munition, un lancer toutes les 10 min
-- (Config.Pyromane.Delai). Le delai suit le joueur (SteamID) : mourir, changer de metier ou
-- se reconnecter ne le remet pas a zero. Sans pompier en service, le feu s'eteint tout seul
-- au bout de Config.NoFirefighterLifetime secondes (60).
-- Reserve aux VIP payants de la boutique (comme SBuy.Config.VIPsRanks) et aux superadmins.
local PYROMANE_GROUPS = {
    -- VIP boutique
    vipor = true, vipdiamond = true, viplegendary = true,
    -- Le staff n'y est plus (15/12/2026) : il lui faut le VIP, comme tout le monde
    superadmin = true,
}
TEAM_PYROMANE = DarkRP.createJob("Pyromane", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/phoenix.mdl",
        "models/player/leet.mdl"
    },
    description = [[Mettez le feu à la ville avec votre cocktail Molotov. Réservé aux VIP (VIP Or, Diamant ou Légendaire, en boutique).
Maintenez clic gauche pour allumer le chiffon, relâchez pour lancer : la bouteille se brise et l'essence s'enflamme.
Un seul cocktail toutes les 10 minutes : mourir ou changer de métier ne remet pas le délai à zéro.
Les pompiers sont alertés à chaque incendie. Sans pompier en service, le feu s'éteint de lui-même au bout d'une minute.
Restez dans le roleplay : pas d'incendie sans raison.]],
    weapons = {"weapon_sunseteasy_pyromane"},
    command = "pyromane",
    max = 2,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal",
    customCheck = function(ply)
        -- Grade SAM (staff) OU VIP à part (addon sunseteasy_vip, 14/12/2026)
        if SunsetVIP then return SunsetVIP.Dans(ply, PYROMANE_GROUPS) end
        return PYROMANE_GROUPS[ply:GetUserGroup()] == true
    end,
    CustomCheckFailMsg = "Métier réservé aux VIP (VIP Or, Diamant ou Légendaire) : rendez-vous en boutique.",
})

TEAM_MEDIC = DarkRP.createJob("Medecin", {
    color = Color(47, 79, 79, 255),
    model = "models/player/kleiner.mdl",
    description = [[Réanimez les joueurs tombés dans le coma.
Défibrillateur en main, faites clic gauche sur le corps puis suivez les 3 étapes : massage cardiaque (cliquez 10 fois sur le cœur), oxygène (maintenez le clic), choc électrique.
Le patient choisit ensuite : revivre sur place, être transporté à l'hôpital (déposez-le sur un lit : il revit en 10 secondes) ou rester mort.
Chaque intervention rapporte 7 500€ (une prime par minute au maximum).
Trousse de soins : clic gauche sur un joueur pour lui rendre 5 PV par clic.
Tant qu'un médecin est connecté, les morts restent 70 secondes dans le coma avant de pouvoir réapparaître.
Les appels « Médecin » de l'application Services du téléphone vous arrivent : acceptez pour voir la position du patient.]],
    weapons = {"smedicmod_defrib", "smedicmod_medkit"},
    command = "jdkvhoiezbjkvhoiez",
    max = 6,
    salary = GAMEMODE.Config.normalsalary,
    admin = 0,
    vote = false,
    hasLicense = false,
    medic = true,
    category = "Services Publics",
})

-- Addon sunseteasy_pompier : modele, lance et feux. La tenue de feu divise les brulures par 5
-- (Config.DamageTeams de l'addon) ; pompier_casque / pompier_ari retirent ou remettent l'equipement.
TEAM_POMPIER = DarkRP.createJob("Sapeur-pompier", {
    color = Color(200, 35, 30, 255),
    model = "models/sunseteasy_pompier/sapeur_pompier.mdl",
    description = [[Éteignez les incendies de la ville avec votre lance.
Chaque départ de feu vous est signalé : suivez le repère à l'écran jusqu'au sinistre.
Clic gauche pour arroser (la lance ne s'ouvre qu'à proximité d'un feu).
Chaque incendie éteint rapporte une prime de 2 000 à 4 000€ (20 000€ pour un incendie majeur).
Pas de feu ? Tapez !ronde pour une ronde de prévention (5 000€).
Votre tenue de feu vous protège : le feu vous blesse cinq fois moins.
Montez en grade en jouant, de Sapeur de 2e classe à Capitaine : +15€ de salaire par grade.]],
    weapons = {"weapon_sunseteasy_lance"},
    command = "spfeuxkdzqzmr",
    max = 6,
    salary = GAMEMODE.Config.normalsalary,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Services Publics",
})

-- Chef des pompiers : reserve aux VIP payants de la boutique (rangs vipor / vipdiamond /
-- viplegendary, comme SBuy.Config.VIPsRanks) et aux superadmins. Aucune condition d'heures de jeu.
-- Il a sa propre table de grades (opti_gms_police_rank, table 4) et il est
-- pompier pour l'addon sunseteasy_pompier (alertes, primes, rondes, tenue de feu).
local CHEFPOMPIER_GROUPS = {
    -- VIP boutique
    vipor = true, vipdiamond = true, viplegendary = true,
    -- Le staff n'y est plus (15/12/2026) : il lui faut le VIP, comme tout le monde
    superadmin = true,
}
TEAM_CHEFPOMPIER = DarkRP.createJob("*VIP* Chef des pompiers", {
    color = Color(170, 20, 20, 255),
    model = "models/sunseteasy_pompier/sapeur_pompier.mdl",
    description = [[Commandez les sapeurs-pompiers. Réservé aux VIP (VIP Or, Diamant ou Légendaire, en boutique).
Vous intervenez comme un sapeur : alertes et repère GPS, lance, primes d'intervention, rondes de prévention (!ronde).
Radio : fréquence 18, réservée aux pompiers.
Montez en grade avec votre temps de jeu, de Commandant des pompiers (0 h) à Directeur départemental (60 h) : +15€ de salaire par grade.]],
    weapons = {"weapon_sunseteasy_lance"},
    command = "chefpompzqxkdmr",
    max = 2,
    salary = 250,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Services Publics",
    customCheck = function(ply)
        -- Grade SAM (staff) OU VIP à part (addon sunseteasy_vip, 14/12/2026)
        if SunsetVIP then return SunsetVIP.Dans(ply, CHEFPOMPIER_GROUPS) end
        return CHEFPOMPIER_GROUPS[ply:GetUserGroup()] == true
    end,
    CustomCheckFailMsg = "Métier réservé aux VIP (VIP Or, Diamant ou Légendaire) : rendez-vous en boutique.",
})

TEAM_POLICE = DarkRP.createJob("Policier", {
    color = Color(0, 20, 255, 255),
    model = "models/dorian_/sunset/male/pn/pn_02.mdl",
    description = [[Faites respecter la loi. Pour entrer dans la police, réussissez le questionnaire (10 questions, 70% de bonnes réponses, 30 minutes d'attente en cas d'échec).
Équipez-vous aux armoires du commissariat (touche E) : radio, menottes, spray au poivre et kevlar gratuits ; le Beretta, l'UMP45 et le taser se débloquent au grade Gardien de la Paix. Munitions à la boîte de munitions, véhicule au stand de véhicules.
Menottes : clic gauche pour menotter, clic droit pour escorter ou mettre en voiture, R pour fouiller et confisquer les armes.
Amendes (carnet d'amendes) à partir du grade Sous-Brigadier de Police : vous touchez 10% de chaque amende payée.
Prison : amenez le suspect au PNJ « Prison » (touche E), de 1 à 10 minutes.
Bélier : clic droit pour l'armer. Une porte à digicode ne se force que si son propriétaire est recherché ou visé par un mandat.
Ordinateur de police (ou touche I) : caméras, casiers, rapports, plaques.
!verifppa : contrôle le permis de port d'arme du joueur visé. Radio : canaux 911 et 912.
Rapporter une mallette volée à la banque vous rapporte 10 000€.
Montez en grade avec votre temps de jeu, de Gardien de la Paix Stagiaire (0 h) à Commandant (180 h) : +15€ de salaire par grade.]],
    weapons = {"door_ram", "weaponchecker", "itemstore_checker"},
    command = "zgzgpgdsoliceblackmssenzgzg",
    max = 15,
    salary = 100,
    admin = 0,
    vote = false,
    hasLicense = true,
    candemote = true,
    category = "Police"
})

TEAM_CHIEF = DarkRP.createJob("*VIP* Chef de Police", {
    color = Color(20, 20, 255, 255),
    model = "models/dorian_/sunset/male/pn/commissaire_06.mdl",
    description = [[Dirigez les forces de police. Réservé aux VIP (VIP Or, Diamant ou Légendaire, en boutique).
Vous avez tout l'équipement du Policier, sans les restrictions du grade Stagiaire.
Carnet d'amendes : jusqu'à 2 infractions par amende, de 1 000 à 10 000€ pour une personne, de 320 à 3 000€ pour un véhicule.
Vous touchez 10% de chaque amende payée. Un joueur qui refuse de payer devient recherché pendant 2 minutes.
Montez en grade avec votre temps de jeu, de Commissaire de Police (0 h) à Directeur des Services Actifs (60 h) : +15€ de salaire par grade.]],
    weapons = {"door_ram", "weaponchecker", "itemstore_checker"},
    command = "chdzdzdzief",
    max = 4,
    salary = 500,
    admin = 0,
    vote = false,
    hasLicense = true,
    chief = true,
    category = "Police",
})

TEAM_MAYOR = DarkRP.createJob("Maire", {
    color = Color(150, 20, 20, 255),
    model = "models/player/donald_trump.mdl",
    description = [[Dirigez la ville. Le poste ne se prend pas dans le F4 : présentez-vous au PNJ « S'inscrire pour devenir Maire » ou dans l'application Gouvernement du téléphone. Le vote démarre 60 secondes après l'inscription du 2e candidat.
Sur l'ordinateur de la mairie (touche E) :
- Impôts de 0 à 50% par métier, prélevés sur les salaires et versés dans les fonds de la ville.
- Fonds de la ville : augmentez le salaire de la police, agrandissez le coffre, versez des primes aux policiers.
- Lois, couvre-feu, avis de recherche (5 minutes) et mandats de perquisition (10 minutes).
- Messages à la ville (150 caractères), diffusés sur les télévisions et les téléphones.
Le coffre de la ville s'ouvre avec E : tant qu'il est ouvert, n'importe qui peut y déposer ou retirer de l'argent.
!verifppa : contrôle le permis de port d'arme du joueur visé.
Si vous mourez, vous redevenez Citoyen et tout est remis à zéro (fonds, impôts, lois).]],
    weapons = {},
    command = "maydzdzorbg",
    max = 1,
    salary = 100,
    admin = 0,
    vote = true,
    hasLicense = false,
    mayor = true,
    category = "Mairie",
    PlayerDeath = function(ply)
        -- On vérifie le métier : le joueur est-il bien le maire ?
              if ply:Team() == TEAM_MAYOR then
                -- Si c'est bien le maire et qu'il meurt, il redevient citoyen
                      ply:changeTeam( TEAM_CITIZEN, true )
                      for k,v in pairs( player.GetAll() ) do
                        -- DarkRP prévient tout le serveur que le maire a été tué
                              DarkRP.notify(v, 1, 4, "Le maire vient de mourir !")
                      end
              end
      end,
})

TEAM_GARDEMAIRE = DarkRP.createJob("Garde du maire", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/barney.mdl"
    },
    description = [[Assurez la protection rapprochée du Maire : s'il meurt, il perd son poste et la ville perd ses fonds, ses impôts et ses lois.
Vous avez accès aux portes de la Mairie.
Aucune arme n'est fournie : équipez-vous chez le Vendeur d'armes, avec le permis de port d'arme adapté.]],
    weapons = {""},
    command = "gardedumaire",
    max = 6,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Mairie"
})

TEAM_SECMAIRE = DarkRP.createJob("Secretaire du Maire", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/mossman.mdl"
    },
    description = [[Gérez l'agenda du Maire : prenez les rendez-vous des habitants, accueillez-les à la mairie et transmettez leurs demandes.
Vous avez accès aux portes de la Mairie.
Seul le Maire peut utiliser l'ordinateur de la mairie : préparez-lui les lois, impôts et annonces à publier.]],
    weapons = {""},
    command = "secretairedumaire",
    max = 1,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Mairie"
})

TEAM_BANQUIER = DarkRP.createJob("Banquier", {
    color = Color(20, 150, 20, 255),
    model = {
        "models/player/gman_high.mdl"
    },
    description = [[Gardez en sécurité les imprimantes à billets des habitants, contre une commission que vous fixez avec eux.
Vous êtes le seul à avoir accès aux portes de la Banque.
Attention : n'importe qui peut vider une imprimante en appuyant sur E, et la police touche 250€ par imprimante saisie. Surveillez bien celles qu'on vous confie.]],
    weapons = {""},
    command = "banquierdeouf",
    max = 2,
    salary = 45,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Services Publics"
})

if not DarkRP.disabledDefaults["modules"]["hungermod"] then
    TEAM_COOK = DarkRP.createJob("Cuisinier", {
        color = Color(238, 99, 99, 255),
        model = "models/player/mossman.mdl",
        description = [[Tenez le restaurant de la ville : tant qu'un cuisinier est dans le coin, mains de cuisinier en main, des clients s'installent et commandent le plat du jour.
Clic gauche : prendre, poser, servir, prendre une commande. Maintenir clic droit : couper, pétrir, laver. R (ou !recettes) : livre de recettes. !cuisine : aide.
Chaque assiette servie rapporte (800€ + 150€ par supplément) × le multiplicateur du plat : de 0,8 (salade, burger, tacos) à 1,6 (sauté au wok). Les ingrédients sont gratuits.
Ne laissez rien sur le feu : le plat brûle et l'appareil prend feu (4 clics gauches pour l'éteindre).
Vous pouvez aussi vendre vos plats aux joueurs (clic gauche sur eux) : manger rend 40 de faim.
La faim des joueurs ne baisse que lorsqu'un cuisinier est connecté.
Améliorations permanentes (500 Suncoins chacune) : pourboires +25%, couteau, four rapide, lave-vaisselle, restaurant réputé.]],
        weapons = { "platup_hands" },
        command = "cooook",
        max = 2,
        salary = 45,
        admin = 0,
        vote = false,
        hasLicense = false,
        cook = true,
        category = "Services Publics"
    })
end

--[[---------------------------------------------------------------------------
Métier des joueurs à leur arrivée, et métier retrouvé après une rétrogradation
---------------------------------------------------------------------------]]
GAMEMODE.DefaultTeam = TEAM_CITIZEN
--[[---------------------------------------------------------------------------
Métiers qui font partie des forces de l'ordre
Les forces de l'ordre peuvent demander des mandats, lancer des avis de recherche et d'autres actions de police
---------------------------------------------------------------------------]]
GAMEMODE.CivilProtection = {
    [TEAM_POLICE] = true,
    [TEAM_CHIEF] = true,
    [TEAM_MAYOR] = true,
}
--[[---------------------------------------------------------------------------
Métiers de tueur à gages (active le menu des contrats)
---------------------------------------------------------------------------]]
DarkRP.addHitmanTeam(TEAM_MOB)
]=])
A("addons/darkrpmodification/lua/","darkrp_customthings/shipments.lua",[=[
--[[---------------------------------------------------------------------------
Cargaisons et armes personnalisées de DarkRP
---------------------------------------------------------------------------

Ce fichier contient vos cargaisons et armes personnalisées,
ainsi que les cargaisons et armes de DarkRP que vous avez modifiées.

Remarque : pour modifier une cargaison par défaut de DarkRP, désactivez-la d'abord dans darkrp_config/disabled_defaults.lua,
    puis copiez-collez-la dans ce fichier et modifiez-la.

Les cargaisons et armes par défaut se trouvent ici :
https://github.com/FPtje/DarkRP/blob/master/gamemode/config/addentities.lua

Exemples et explications sur cette page du wiki :
https://darkrp.miraheze.org/wiki/DarkRP:CustomShipmentFields


Ajoutez les cargaisons et les armes sous la ligne suivante :
---------------------------------------------------------------------------]]
]=])
A("addons/darkrpmodification/lua/","darkrp_customthings/vehicles.lua",[=[
--[[---------------------------------------------------------------------------
Véhicules personnalisés de DarkRP
---------------------------------------------------------------------------

Ce fichier contient vos véhicules personnalisés,
ainsi que les véhicules de DarkRP que vous avez modifiés.

Exemples et explications sur cette page du wiki :
https://darkrp.miraheze.org/wiki/DarkRP:Vehicles

Pour désactiver un véhicule sans supprimer ni commenter son code, ajoutez-le à la section
DarkRP.disabledDefaults["vehicles"] du fichier disabled_defaults.lua du dossier darkrp_config.

Ajoutez les véhicules sous la ligne suivante :
---------------------------------------------------------------------------]]
]=])
A("addons/darkrpmodification/lua/","darkrp_language/chatcommands.lua",[=[
--[[---------------------------------------------------------------------------
Traduction des descriptions des commandes du chat (en français)
---------------------------------------------------------------------------

Ce fichier contient les descriptions des commandes du chat.
À gauche se trouve la commande, à droite sa description.
En traduisant, gardez bien les guillemets (" ") et les virgules !

= Attention =
Quand DarkRP est mis à jour, des commandes peuvent être ajoutées, modifiées ou supprimées.
Une commande sans traduction garde sa description anglaise.
Une traduction de commande qui n'existe pas est simplement ignorée.


= Traduire les commandes manquantes =
1. Démarrez le serveur
2. Rejoignez-le
3. Dans la console, tapez la commande suivante :
    darkrp_translateChatCommands
4. Revenez dans ce fichier
5. Collez le résultat sous la ligne « Ajoutez les nouvelles traductions sous cette ligne »

= Langue =
Contrairement aux phrases, DarkRP ne se rabat PAS sur "en" pour les commandes : il faut
enregistrer la traduction pour chaque langue de jeu. On l'enregistre donc pour "en", "fr"
et la langue du jeu (voir tout en bas), pour que tout le monde la voie.
---------------------------------------------------------------------------]]

local descriptions = {
    ["/"]                     = "Chat global du serveur.",
    ["a"]                     = "Chat global du serveur.",
    ["addjailpos"]            = "Ajouter une position de prison là où vous vous trouvez.",
    ["addlaw"]                = "Ajouter une loi au tableau des lois.",
    ["addowner"]              = "Inviter quelqu'un à devenir copropriétaire de la porte visée.",
    ["addspawn"]              = "Ajouter un point d'apparition pour un métier (la commande du métier en argument).",
    ["addzombie"]             = "Ajouter un point d'apparition de zombie.",
    ["advert"]                = "Faire une annonce à tout le serveur.",
    ["agenda"]                = "Définir l'agenda.",
    ["ao"]                    = "Inviter quelqu'un à devenir copropriétaire de la porte visée.",
    ["broadcast"]             = "Faire une annonce en tant que maire.",
    ["buy"]                   = "Acheter un pistolet.",
    ["buyammo"]               = "Acheter des munitions.",
    ["buydruglab"]            = "Acheter un laboratoire de drogue.",
    ["buygunlab"]             = "Acheter une fabrique d'armes.",
    ["buymoneyprinter"]       = "Acheter une imprimante à billets.",
    ["buyshipment"]           = "Acheter une cargaison.",
    ["buyvehicle"]            = "Acheter un véhicule.",
    ["channel"]               = "Se régler sur un canal radio.",
    ["check"]                 = "Faire un chèque à une personne.",
    ["cheque"]                = "Faire un chèque à une personne.",
    ["chief"]                 = "Devenir chef de la police.",
    ["citizen"]               = "Devenir citoyen.",
    ["cp"]                    = "Devenir policier sans passer par le vote.",
    ["cr"]                    = "Appeler à l'aide : la police viendra (normalement) !",
    ["credits"]               = "Envoyer les crédits de DarkRP à quelqu'un.",
    ["demote"]                = "Rétrograder un joueur de son métier.",
    ["demotelicense"]         = "Lancer un vote pour retirer le permis de port d'arme de quelqu'un.",
    ["disablestorm"]          = "Désactiver les pluies de météores.",
    ["disablezombie"]         = "Désactiver le mode zombie.",
    ["dropmoney"]             = "Jeter de l'argent par terre.",
    ["enablestorm"]           = "Activer les pluies de météores.",
    ["enablezombie"]          = "Activer le mode zombie.",
    ["g"]                     = "Chat de groupe.",
    ["gangster"]              = "Devenir gangster.",
    ["give"]                  = "Donner de l'argent au joueur visé.",
    ["givelicense"]           = "Donner un permis de port d'arme à quelqu'un.",
    ["gundealer"]             = "Devenir vendeur d'armes.",
    ["hitprice"]              = "Fixer le prix de vos contrats.",
    ["hobo"]                  = "Devenir clochard.",
    ["jailpos"]               = "Supprimer les positions de prison et en créer une là où vous êtes.",
    ["job"]                   = "Changer le nom de votre métier.",
    ["jobswitch"]             = "Échanger votre métier avec le joueur visé.",
    ["lockdown"]              = "Déclencher un couvre-feu : tout le monde doit rester à l'intérieur.",
    ["lottery"]               = "Lancer une loterie.",
    ["makeshipment"]          = "Créer une cargaison à partir d'une arme posée au sol.",
    ["maxzombie"]             = "Définir le nombre maximum de zombies sur la carte.",
    ["maxzombies"]            = "Définir le nombre maximum de zombies sur la carte.",
    ["mayor"]                 = "Devenir maire sans passer par le vote.",
    ["me"]                    = "Décrire en roleplay une action que vous ne pouvez pas montrer autrement.",
    ["medic"]                 = "Devenir médecin.",
    ["mobboss"]               = "Devenir parrain de la mafia.",
    ["moneydrop"]             = "Jeter de l'argent par terre.",
    ["name"]                  = "Choisir votre nom RP.",
    ["nick"]                  = "Choisir votre nom RP.",
    ["ooc"]                   = "Chat global du serveur.",
    ["placelaws"]             = "Poser un tableau des lois.",
    ["pm"]                    = "Envoyer un message privé à quelqu'un.",
    ["price"]                 = "Fixer le prix du micro-ondes ou de la fabrique d'armes visé.",
    ["radio"]                 = "Parler à la radio.",
    ["removelaw"]             = "Retirer une loi du tableau des lois.",
    ["removeletters"]         = "Supprimer toutes vos lettres.",
    ["removeowner"]           = "Retirer un propriétaire de la porte visée.",
    ["removespawn"]           = "Supprimer un point d'apparition d'un métier (la commande du métier en argument).",
    ["removezombie"]          = "Supprimer un point d'apparition de zombie par son numéro (voir /showzombie).",
    ["requesthit"]            = "Demander un contrat au joueur visé.",
    ["requestlicense"]        = "Demander un permis de port d'arme.",
    ["ro"]                    = "Retirer un propriétaire de la porte visée.",
    ["rpname"]                = "Choisir votre nom RP.",
    ["setprice"]              = "Fixer le prix du micro-ondes ou de la fabrique d'armes visé.",
    ["setspawn"]              = "Remplacer les points d'apparition d'un métier par un seul, là où vous êtes (la commande du métier en argument).",
    ["showzombie"]            = "Afficher les points d'apparition des zombies.",
    ["sleep"]                 = "Dormir ou se réveiller.",
    ["splitshipment"]         = "Diviser la cargaison visée.",
    ["switchjob"]             = "Échanger votre métier avec le joueur visé.",
    ["switchjobs"]            = "Échanger votre métier avec le joueur visé.",
    ["teamban"]               = "Interdire un métier à quelqu'un.",
    ["teamunban"]             = "Lever l'interdiction d'un métier.",
    ["title"]                 = "Donner un nom à la porte visée.",
    ["togglegroupownable"]    = "Réserver cette porte à un groupe de portes.",
    ["toggleown"]             = "Acheter ou vendre la porte visée.",
    ["toggleownable"]         = "Rendre cette porte achetable ou non.",
    ["toggleteamownable"]     = "Rendre cette porte achetable ou non par un métier donné.",
    ["type"]                  = "Taper une lettre à la machine.",
    ["unlockdown"]            = "Arrêter le couvre-feu.",
    ["unownalldoors"]         = "Vendre toutes vos portes.",
    ["unwanted"]              = "Annuler l'avis de recherche d'un joueur.",
    ["votecp"]                = "Lancer un vote pour devenir policier.",
    ["votemayor"]             = "Lancer un vote pour devenir maire.",
    ["w"]                     = "Chuchoter.",
    ["wake"]                  = "Dormir ou se réveiller.",
    ["wakeup"]                = "Dormir ou se réveiller.",
    ["wanted"]                = "Lancer un avis de recherche contre un joueur. Nécessaire pour pouvoir l'arrêter.",
    ["warrant"]               = "Obtenir un mandat de perquisition contre un joueur : il permet de fouiller son domicile.",
    ["write"]                 = "Écrire une lettre.",
    ["y"]                     = "Crier.",
    ["zombiemax"]             = "Définir le nombre maximum de zombies sur la carte.",

    -- Ajoutez les nouvelles traductions sous cette ligne :

}

-- Enregistrée pour l'anglais, le français et la langue actuelle du jeu (si c'en est une autre).
DarkRP.addChatCommandsLanguage("en", descriptions)
DarkRP.addChatCommandsLanguage("fr", descriptions)

local langueDuJeu = GetConVar("gmod_language"):GetString()
if langueDuJeu ~= "" and langueDuJeu ~= "en" and langueDuJeu ~= "fr" then
    DarkRP.addChatCommandsLanguage(langueDuJeu, descriptions)
end
]=])

