-- oink.industries
-- lua source: addons/cash_logistics_system/lua/cash_logistics_system/config.lua
-- KAVEN -----------------------------------------------------------------------
-- La configuration de Cash Logistics System, ecrite par tools/lot3.py
-- (25/09/2026) A LA PLACE de celle livree. La livree citait des metiers qui
-- n'existent pas ici (TEAM_CHIEF, TEAM_MOB, TEAM_GANG : « table index is nil »
-- au chargement, et plus rien ne marchait) et des positions d'une autre carte.
--
-- Les metiers, la police et le VIP sont reposes apres le demarrage par
-- commun/07-addons.lua (A.Braquages), depuis les tables KAVEN : ici, ce qui
-- doit exister au moment ou le script se charge (OnGamemodeLoaded, apres
-- jobs.lua : nos TEAM_ existent).
local CONFIG = UBS_GLOBAL.Cfg

CONFIG.Lang = "fr"
-- Le contenu vient de l'atelier (pack 1822967888 dans la collection). En mode
-- 3, le script annoncait en plus ses 79 fichiers un par un au FastDL, que nous
-- n'avons pas : chaque nouveau joueur les aurait tires du serveur lui-meme.
CONFIG.DLMethod = 2
-- Complete par 07-addons.lua avec les grades VIP, booster et staff.
CONFIG.DonatorRanks = { ["superadmin"] = true }

CONFIG.ConveyorMdl = "models/breen.mdl"
CONFIG.RemoveVehicleOnFail = true
CONFIG.RemoveVehicleOnStop = true
-- Ou apparait le fourgon (TDMCars Courier Truck, pack 777864203 de la
-- collection) : dans la rue a l'est de la banque, devant sa porte laterale
-- (releve en jeu le 25/09/2026 : la banque donne a l'est, pas a l'ouest).
CONFIG.VehicleSpawnPoints = {
    { Vector(-4850, 5870, 30), Angle(0, 180, 0) },   -- le long du trottoir, face au nord (le script tourne de -90)
    { Vector(-4850, 5600, 30), Angle(0, 180, 0) },   -- un peu plus au sud, si la premiere place est prise
}

--| Metiers (reposes par 07-addons.lua ; la liste doit etre non vide ici : le
--| script compte les braqueurs au chargement pour savoir s'il en limite)
CONFIG.ConveyorTeams = {}
CONFIG.CopsTeams = {}
CONFIG.RaiderTeams = {}
for _, t in ipairs({ TEAM_BRINKS, TEAM_CONVEYOR }) do if isnumber(t) then CONFIG.ConveyorTeams[t] = true end end
for _, t in ipairs({ TEAM_COMMISSAIRE, TEAM_GIPN, TEAM_POLICE }) do if isnumber(t) then CONFIG.CopsTeams[t] = true end end
for _, t in ipairs({ TEAM_CHEFMAFIEUX, TEAM_CHEFYAKUZA, TEAM_CHEFBLOODZ, TEAM_MAFIEUX, TEAM_YAKUZA, TEAM_CRIPZ, TEAM_BLOODZ }) do
    if isnumber(t) then CONFIG.RaiderTeams[t] = true end
end

--| Ce que rapporte une mission : une part du transfert (economie V2, 24/09/2026 :
--| un bon farmeur fait ~150 000 $ de l'heure ; le Brinks a 50 000 $ de salaire
--| et, a 8 % de transferts de 60 000 a 120 000 $, 5 000 a 10 000 $ par mission,
--| douze missions par heure au plus).
CONFIG.MissionReward = 8
CONFIG.DonatorReward = 10
CONFIG.CopsReward = 4

--| Delais (secondes)
CONFIG.TransferTime = 1800          -- une mallette deposee au coffre y reste 30 min : le coffre se braque
CONFIG.VehicleSpawnCooldown = 30
CONFIG.FailCooldown = 300
CONFIG.SuccessCooldown = 120

--| Le braquage
CONFIG.RaidKey = KEY_LSHIFT         -- maintenir Maj face a la porte arriere du fourgon, au coffre, a la mallette
CONFIG.RaidDelay = 15               -- ouvrir le fourgon
CONFIG.SafeRaidDelay = 30           -- ouvrir le coffre de la banque
CONFIG.CopsReturnDelay = 5          -- un policier rapporte une mallette

CONFIG.MakePlayerWanted = true
CONFIG.CaseLockDurability = 20
CONFIG.AlarmDurability = 50
CONFIG.AlarmRingDuration = 30
CONFIG.AlarmRepairTime = 120
CONFIG.RaidDistance = 3000          -- une mallette volee s'ouvre loin de la banque
CONFIG.RaidMinimumCops = 2          -- repose par 07-addons.lua (KAVEN.Braquages.PoliceMin)

--| Les armes qui ouvrent un fourgon ou un coffre
CONFIG.SafeRaidWeapons = { "arc9_go_ak47", "arc9_go_m4a1", "arc9_go_famas", "arc9_go_nova", "arc9_go_xm1014", "arc9_go_sawedoff", "arc9_go_scout", "arc9_go_awp" }
CONFIG.TruckRaidWeapons = { "arc9_go_ak47", "arc9_go_m4a1", "arc9_go_famas", "arc9_go_nova", "arc9_go_xm1014", "arc9_go_sawedoff", "arc9_go_scout", "arc9_go_awp" }

--| Les commercants (le nom ne s'affiche pas : c'est une cle)
UBS_GLOBAL:AddNPC({ name = "Mme Morel", model = "models/mossman.mdl" })
UBS_GLOBAL:AddNPC({ name = "M. Lefèvre", model = "models/Humans/Group01/Male_04.mdl" })

--| Les missions : un commercant, le montant du transfert, le delai (secondes),
--| et ou il attend le Brinks, sur rp_rockford_glife_new_v1b. Releve en jeu le
--| 25/09/2026 (phase 2) ; sans mission, le PNJ de la banque n'en propose aucune.
UBS_GLOBAL:AddMission({ name = "Bar", transfer = 60000, time = 150, pos = Vector(-10331, 5423, 8), ang = Angle(0, 0, 0) })
UBS_GLOBAL:AddMission({ name = "Boutique 6", transfer = 70000, time = 165, pos = Vector(-9161, 1384, 8), ang = Angle(0, 270, 0) })
UBS_GLOBAL:AddMission({ name = "Boutique 1", transfer = 75000, time = 165, pos = Vector(-1992, 5360, 8), ang = Angle(0, 90, 0) })
UBS_GLOBAL:AddMission({ name = "Boutique 2", transfer = 75000, time = 165, pos = Vector(-1884, 4984, 8), ang = Angle(0, 270, 0) })
UBS_GLOBAL:AddMission({ name = "Boutique 5", transfer = 80000, time = 170, pos = Vector(-9967, 1383, 8), ang = Angle(0, 270, 0) })
UBS_GLOBAL:AddMission({ name = "Entrepôt 1", transfer = 120000, time = 210, pos = Vector(-2082, -4512, 8), ang = Angle(0, 180, 0) })

--| Couleurs (celles livrees)
if !CLIENT then return end

CONFIG.Colors = {
    [1] = Color(246, 250, 251),
    [2] = Color(20, 22, 24),
    [3] = Color(188, 200, 200),
    [4] = Color(40, 44, 48, 210),
    [5] = Color(52, 152, 219),
    [6] = Color(243, 156, 18),
    [7] = Color(46, 204, 113)
}

