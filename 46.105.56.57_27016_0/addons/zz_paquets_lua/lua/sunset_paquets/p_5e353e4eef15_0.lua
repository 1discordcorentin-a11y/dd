-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_5e353e4eef15.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/languages/bricks_gangs/english.lua",[=[
BRICKS_SERVER.Func.AddLanguageStrings( "english", {
    ["gang"] = "Gang",
    ["gangNew"] = "New Gang",
    ["gangRequestCooldown"] = "Please wait before requesting more gangs!",
    ["gangRequestDataCooldown"] = "Please wait before requesting data about another gang!",
    ["gangNewUpgrade"] = "New Upgrade",
    ["gangUpgradeTierEdit"] = "%s - Tier %d",
    ["gangNewAchievement"] = "New Achievement",
    ["gangNewTerritory"] = "New Territory",
    ["gangRewardTime"] = "Reward Time",
    ["gangRewardTimeQuery"] = "How often should the occupying gang receive rewards?",
    ["gangRewards"] = "Rewards",
    ["gangNewLeaderboard"] = "New Leaderboard",
    ["gangRankQuery"] = "What rank would you like to set them to?",
    ["gangPlayerAlreadyRank"] = "The player is already this rank!",
    ["gangInvalidRank"] = "Invalid rank.",
    ["gangKick"] = "Kick",
    ["gangKickConfirm"] = "Are you sure you want to kick this member?",
    ["gangSetOwner"] = "Set owner",

    ["gangInbox"] = "GANG INBOX",
    ["gangNoNotifications"] = "You have no notifications!",
    ["gangTimeAgo"] = "%s ago",
    ["gangNotification"] = "Gang Notification",
    ["gangNotificationHeader"] = "What would you like the header of the notification to be?",
    ["gangAdminNotification"] = "Admin Notification",
    ["gangNotificationBody"] = "What would you like the main body of the notification to be?",
    ["gangAdminNotificationSent"] = "Sent an admin gang notification to %s!",

    ["gangVariables"] = "Variables",

    ["gangClaimedAchievement"] = "Successfully claimed achievement rewards!",
    ["gangAlreadyAssociation"] = "Your gang already has this type of association with the other gang!",
    ["gangAlreadySentAssociation"] = "Your gang has already sent them an association invite!",
    ["gangAssociationSent"] = "Association invite sent!",
    ["gangAssociationAccepted"] = "Association invite accepted!",
    ["gangNoAssociation"] = "Your gang does not have any association with this gang!",
    ["gangAssociationDissolved"] = "Association dissolved!",

    ["gangOwner"] = "Owner",
    ["gangOfficer"] = "Officer",
    ["gangMember"] = "Member",

    ["gangCannotDeposit"] = "You cannot deposit this weapon!",
    ["gangStorageFullError"] = "Your gang storage is full!",
    ["gangDepositedItem"] = "You have deposited an item into your gang's storage!",
    ["gangDroppedItem"] = "Dropped 1 item from your gang storage.",
    ["gangUsedItem"] = "Used 1 item from your gang storage.",
    ["gangCantUse"] = "You can't use that!",

    ["gangKicked"] = "You have been kicked from the gang %s!",
    ["gangAlreadyIn"] = "You are already in a gang!",
    ["gangNameLength"] = "The gang name cannot be longer than %d characters!",
    ["gangIconLength"] = "The gang icon URL cannot be longer than %d characters!",
    ["gangIconWhitelisted"] = "Your gang icon image URL is not whitelisted, try using imgur instead.",
    ["gangCreatedFor"] = "Your new gang has been created for %s!",
    ["gangCreated"] = "Your new gang has been created!",
    ["gangCreationNoMoney"] = "You don't have enough money, you need %s!",
    ["gangWaitBeforeSaving"] = "Please wait %d seconds before saving your changes again!",
    ["gangRolesUpdated"] = "Gang roles updated!",
    ["gangCannotTarget"] = "You cannot target this player!",
    ["gangRankNotExists"] = "This rank doesn't exist!",
    ["gangCantPromote"] = "You can't promote someone to a rank higher than or the same as yours!",
    ["gangRankSet"] = "Rank successfully set!",
    ["gangRankSetFail"] = "Failed to set rank!",
    ["gangSettingsUpdated"] = "Gang settings updated!",
    ["gangPlayerKicked"] = "Successfully kicked %s from your gang!",
    ["gangPlayerKickError"] = "Error when kicking gang member!",
    ["gangWaitBeforeInvite"] = "Please wait 5 seconds before inviting another player!",
    ["gangPlayerOffline"] = "This player is no longer online!",
    ["gangPlayerAlreadyInvited"] = "This player has already been invited!",
    ["gangPlayerInvited"] = "You have invited %s to your gang!",
    ["gangInviteReceived"] = "You have been invited to the gang %s! Type !gang to accept.",
    ["gangLeaveCurrent"] = "You must leave your current gang first!",
    ["gangReachedMemberLimit"] = "The gang has reached its member limit!",
    ["gangJoined"] = "Successfully joined %s!",
    ["gangNotEnoughMoney"] = "You don't have enough money!",
    ["gangDepositedMoney"] = "Successfully deposited %s into your gang!",
    ["gangWithdrewMoney"] = "Successfully withdrew %s from your gang!",
    ["gangDisbanded"] = "Successfully disbanded %s!",
    ["gangOwnershipTransfered"] = "Successfully transfered ownership of %s to %s!",
    ["gangLeft"] = "You have left %s!",

    ["gangTerritoryCaptured"] = "Your gang has captured the %s territory!",
    ["gangIncorrectLevel"] = "Your gang is not the right level to purchase this upgrade!",
    ["gangIncorrectGroup"] = "You are not the right group to buy this upgrade!",
    ["gangUpgradeBought"] = "Upgrade purchased for %s!",
    ["gangNotEnoughFunds"] = "Your gang doesn't have enough funds to purchase this upgrade!",

    ["gangAddAchievement"] = "Add Achievement",
    ["gangNewAchievementType"] = "What should the new achivement's type be?",
    ["gangAddLeaderboard"] = "Add Leaderboard",
    ["gangNewLeaderboardType"] = "What should the new leaderboard type be?",
    ["gangAddTerritory"] = "Add Territory",
    ["gangAddTier"] = "Add Tier",
    ["gangTierX"] = "Tier %d",
    ["gangNewUpgradeType"] = "What should the new upgrade type be?",
    ["gangNewUpgradeDesc"] = "New upgrade description.",

    ["gangDepositMenu"] = "Gang Deposit Menu",
    ["gangDepositInventoryQuery"] = "Are you want to deposit %s from your inventory?",
    ["gangDepositPlayerQuery"] = "Are you want to deposit %s from your player's loadout?",
    ["gangNoDepositItems"] = "You don't have any items that can be deposited!",

    ["gangMenu"] = "Gang Menu",
    ["gangNone"] = "No gang",
    ["gangID"] = "ID: %d",
    ["gangDashboard"] = "Dashboard",
    ["gangMembers"] = "Members",
    ["gangStorage"] = "Storage",
    ["gangUpgrades"] = "Upgrades",
    ["gangBalance"] = "Balance",
    ["gangAchievements"] = "Achievements",
    ["gangAssociations"] = "Associations",
    ["gangLeaderboards"] = "Leaderboards",
    ["gangTerritories"] = "Territories",
    ["gangRanks"] = "Ranks",
    ["gangCreate"] = "Create gang",
    ["gangProgress"] = "Progress: %s",

    ["gangNoneFound"] = "No gangs found matching your search.",
    ["gangMemberCount"] = "%d/%d Members",
    ["gangFailedToLoad"] = "Failed to load gang data!",
    ["gangSetRank"] = "Set rank",
    ["gangDissolveAssociation"] = "Would you like to dissolve this association?",
    ["gangAssociationStatus"] = "Status: %s",
    ["gangNeutral"] = "Neutral",
    ["gangCreateString"] = "Create gang for %s",
    ["gangName"] = "Gang Name:",
    ["gangIcon"] = "Icon URL:",
    
    ["gangInformation"] = "GANG STATISTICS",
    ["gangChat"] = "GANG CHAT",
    ["gangMessage"] = "Message gang",
    ["gangActions"] = "GANG ACTIONS",
    ["gangDepositMoney"] = "Deposit money",
    ["gangDepositMoneyQuery"] = "How much would you like to deposit?",
    ["gangDepositMoneyLess"] = "You cannot deposit less than %s!",
    ["gangDepositMoneyMuch"] = "Your gang balance cannot hold this much, you must upgrade your balance storage!",
    ["gangWithdrawMoney"] = "Withdraw money",
    ["gangWithdrawMoneyQuery"] = "How much would you like to withdraw?",
    ["gangWithdrawMoneyLess"] = "You cannot withdraw less than %s!",
    ["gangWithdrawMoneyMuch"] = "Your gang does not have enough funds!",
    ["gangInvitePlayer"] = "Invite player",
    ["gangInvitePlayerQuery"] = "What player would you like to invite?",
    ["gangDisband"] = "Disband gang",
    ["gangDisbandQuery"] = "Deleting your gang cannot be undone, type %s to delete it.",
    ["gangTransfer"] = "Transfer ownership",
    ["gangTransferQuery"] = "Who would you like to transfer ownership to?",
    ["gangLeave"] = "Leave gang",
    ["gangLeaveQuery"] = "Are you sure you want to leave this gang?",
    ["gangMemberUpper"] = "GANG MEMBERS",
    ["gangHighestRank"] = "Highest Rank",
    ["gangLowestRank"] = "Lowest Rank",

    ["gangUnsavedChanges"] = "You have unsaved changes.",
    ["gangSaveChanges"] = "Save changes",
    ["gangReset"] = "Reset Changes",
    ["gangRanksUpper"] = "GANG RANKS",
    ["gangNewRank"] = "New rank",
    ["gangRankName"] = "Rank Name",
    ["gangRankColor"] = "Rank Color",
    ["gangClearPerms"] = "Clear Permissions",
    ["gangDeleteRank"] = "Delete Rank",
    ["gangDeleteRankQuery"] = "Are you sure you want to delete this rank?",

    ["gangStorageUpper"] = "GANG STORAGE",
    ["gangStorageProgress"] = "Storage %d/%d",
    ["gangClaimed"] = "Claimed",
    ["gangUnclaimed"] = "Unclaimed",
    ["gangClaimedAgo"] = "Claimed %s ago",
    ["gangRewardsEvery"] = "Given every %s",
    ["gangBuyUpgrade"] = "Do you want to buy this upgrade for %s?",
    ["gangUpgradeTier"] = "Upgrade Tier %d/%d",
    ["gangCurrent"] = "Current: %s",
    ["gangNext"] = "Next Tier: %s",

    ["gangTerritoryUpper"] = "TERRITTORY",
    ["gangCaptured"] = "CAPTURED",
    ["gangTerritoryAlready"] = "Your gang has already captured this territory!",
    ["gangCaptureFail"] = "You moved too far away or died, capture failed!",
    ["gangTerritoryPlaced"] = "Territory succesfully placed.",
    ["gangInvalidTerritory"] = "Invalid territory, choose a valid one from the tool menu.",
    ["gangTerritoryRemoved"] = "Territory succesfully removed.",
    ["gangTerritoryRemoveFail"] = "You can only use this tool to remove/create an territories.",
    ["gangTerritoryDesc"] = "Places and removes Territories from Brick's Server, LeftClick - place, RightClick - remove.",
    ["gangTerritory"] = "Territory",
    ["gangTerritoryPlacer"] = "Territory Placer",
    ["gangTerritoryDescSmall"] = "Places and removes Territories from Brick's Server.",
    ["gangTerritoryInstructions"] = "LeftClick - place, RightClick - remove.",

    ["gangSettings"] = "Settings",
    ["gangManagement"] = "Management",
    ["gangChatLower"] = "Gang Chat",
    ["gangDepositItems"] = "Deposit items",
    ["gangWithdrawItems"] = "Withdraw items",
    ["gangViewStorage"] = "View storage",
    ["gangEditRoles"] = "Edit roles",
    ["gangEditSettings"] = "Edit settings",
    ["gangInvitePlayers"] = "Invite players",
    ["gangKickPlayers"] = "Kick players",
    ["gangChangeRank"] = "Change players' rank",
    ["gangPurchaseUpgrades"] = "Purchase upgrades",
    ["gangAcceptDeclineInbox"] = "Accept/decline inbox notifications",
    ["gangAssociationSend"] = "Send association requests",
    ["gangAssociationAccept"] = "Accept association requests",
    ["gangSendChatMessages"] = "Send chat messages",
    ["gangMaxMembers"] = "Max Members",
    ["gangMaxBalance"] = "Max Balance",
    ["gangStorageSlots"] = "Storage Slots",
    ["gangXSlots"] = "%d Slots",
    ["gangSlots"] = "Slots",
    ["gangIncreasedHealth"] = "Increased Health",
    ["gangExtraHealth"] = "Extra Health",
    ["gangXHP"] = "+%d HP",
    ["gangIncreasedArmor"] = "Increased Armor",
    ["gangXAP"] = "+%d AP",
    ["gangExtraArmor"] = "Extra Armor",
    ["gangIncreasedSalary"] = "Increased Salary",
    ["gangExtraSalary"] = "Extra Salary",
    ["gangPermWeapon"] = "Permanent Weapon",
    ["gangWeapon"] = "Weapon",
    ["gangBalanceFull"] = "Gang Balance",
    ["gangMembersFull"] = "Gang Members",
    ["gangStorageFull"] = "Gang Storage",
    ["gangItems"] = "Items",
    ["gangItem"] = "Item",
    ["gangLevel"] = "Gang Level",
    ["gangInvite"] = "Gang Invite",
    ["gangInviteReceivedInbox"] = "You have been invited to join the gang %s!",
    ["gangAssociationInvite"] = "Association Invite",
    ["gangAssociationInviteInbox"] = "The gang %s has requested the association '%s' with your gang!",
    ["gangAssociationCreated"] = "Association Created",
    ["gangAssociationCreatedInbox"] = "Your gang now has the association '%s' with the gang %s!",
    ["gangAssociationDissolved"] = "Association Dissolved",
    ["gangAssociationDissolvedInbox"] = "Your association with the gang %s has been dissolved!",
    ["gangInboxAchievement"] = "Gang Achievement",
    ["gangInboxAchievementCompleted"] = "Your gang has completed the '%s' achievement!",
    ["gangInboxAchievementCompletedReward"] = "Your gang has completed the '%s' achievement, rewards: %s!",
    ["gangExperienceFull"] = "Gang Experience",
    ["gangJobWhitelist"] = "Job Whitelist",
    ["gangJobs"] = "Jobs",
    ["gangJobsSelect"] = "Select the teams which the players are whitelisted as.",
    ["gangStorageItems"] = "Storage Items",
    ["gangAllyRequest"] = "Are you sure you want to request to ally with this gang?",
    ["gangWarRequest"] = "Are you sure you want to request a war with this gang?",
    ["gangSetLevel"] = "Set Level",
    ["gangSetLevelQuery"] = "What should the gang's new level be?",
    ["gangSetLevelMsg"] = "Succesfully set the level of the gang %s to %d!",
    ["gangAddExperience"] = "Add Experience",
    ["gangAddExperienceQuery"] = "How much experience would you like to add to the gang?",
    ["gangAddExperienceMsg"] = "Succesfully added %s experience to the gang %s!",
    ["gangSetBalance"] = "Set Balance",
    ["gangSetBalanceQuery"] = "What should the gang's new balance to be?",
    ["gangSetBalanceMsg"] = "Succesfully set the balance of the gang %s to %s!",
    ["gangAddBalance"] = "Add Balance",
    ["gangAddBalanceQuery"] = "How much money would you like to add to the gang's balance?",
    ["gangAddBalanceMsg"] = "Succesfully added %s balance to the gang %s!",
    ["gangViewMembers"] = "View Members",
    ["gangCantKickOwner"] = "You cannot kick the owner of the gang!",
    ["gangKickSuccessAdmin"] = "Successfully kicked member from gang!",
    ["gangKickFailAdmin"] = "Failed to kick member from gang!",
    ["gangSetRankSuccessAdmin"] = "Successfully set rank of member!",
    ["gangSetRankFailAdmin"] = "Failed to set rank of member!",
    ["gangMemberAlreadyOwner"] = "This member is already the owner of this gang!",
    ["gangNotMember"] = "This player is not a member of this gang!",
    ["gangOwnershipTransferedAdmin"] = "Successfully transfered gang ownership!",
    ["gangDeleteAdminQuery"] = "Deleting a gang cannot be undone, type %s to delete it.",
    ["gangDeleteSuccessAdmin"] = "Successfully deleted the gang %s!",
    ["gangMenuBind"] = "Gang Menu Bind",

    ["gangTerritoryBeingCaptured"] = "Your gang territory %s is being captured!",
    ["gangXMessage"] = "%d MESSAGE",
    ["gangXMessages"] = "%d MESSAGES",
    ["gangInfo"] = "GANG INFO",
    ["gangMessageDisabled"] = "The gang chat is currently disabled.",
    ["gangPrinters"] = "Printers",
    ["gangPurchasePrinters"] = "Purchase printers",
    ["gangUpgradePrinters"] = "Upgrade printers",
    ["gangPlacePrinters"] = "Place printers",
    ["gangPrinterUpgrades"] = "Printer Upgrades",

    ["gangRankLimit"] = "You have reached the rank limit of %d!",
    ["gangRankLowLimit"] = "You must have at least 1 rank!"
} )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/languages/bricks_gangs/french.lua",[=[
BRICKS_SERVER.Func.AddLanguageStrings( "french", {
    ["gang"] = "Famille",
    ["gangNew"] = "Nouveau Famille",
    ["gangRequestCooldown"] = "Veuillez patienter avant de refaire une demande!",
    ["gangRequestDataCooldown"] = "Veuillez patienter avant de refaire une demande!",
    ["gangNewUpgrade"] = "Nouvelle Amélioration",
    ["gangUpgradeTierEdit"] = "%s - Tier %d",
    ["gangNewAchievement"] = "Nouveau Succès",
    ["gangNewTerritory"] = "Nouveau Territoire",
    ["gangRewardTime"] = "Cooldown des récompenses",
    ["gangRewardTimeQuery"] = "À quelle fréquence la famille occupant doit-il recevoir des récompenses ?",
    ["gangRewards"] = "Récompenses",
    ["gangNewLeaderboard"] = "Nouveau Classement",
    ["gangRankQuery"] = "Quel rang souhaitez-vous lui attribuer ?",
    ["gangPlayerAlreadyRank"] = "Le joueur est déjà de ce rang !",
    ["gangInvalidRank"] = "Rang invalide.",
    ["gangKick"] = "Kick",
    ["gangKickConfirm"] = "Êtes-vous sûr de vouloir virer ce membre ?",
    ["gangSetOwner"] = "Mettre chef",

    ["gangInbox"] = "Boite de réception de la famille",
    ["gangNoNotifications"] = "Vous n'avez pas de notification",
    ["gangTimeAgo"] = "il y a %s secondes",
    ["gangNotification"] = "Notification de la famille",
    ["gangNotificationHeader"] = "Que voudriez-vous que l'en-tête de la notification soit?",
    ["gangAdminNotification"] = "Admin Notification",
    ["gangNotificationBody"] = "Que souhaitez-vous que le contenu principal de la notification soit?",
    ["gangAdminNotificationSent"] = "Vous avez envoyer une notification à %s!",

    ["gangVariables"] = "Variable de la famille",
    ["gangUpgrades"] = "Amélioration de la famille",
    ["gangAchievements"] = "Succès de la famille",
    ["gangTerritories"] = "Territoires de la famille",
    ["gangLeaderboards"] = "Classement des familles",

    ["gangClaimedAchievement"] = "Vous avez réclamer les récompenses avec succès!",
    ["gangAlreadyAssociation"] = "Votre famille est déjà en guerre avec cette famille!",
    ["gangAlreadySentAssociation"] = "Votre famille a déjà envoyé une déclaration de guerre!",
    ["gangAssociationSent"] = "Déclaration de guerre envoyée!",
    ["gangAssociationAccepted"] = "Guerre acceptée!",
    ["gangNoAssociation"] = "Votre famille n'est pas en guerre avec cette famille!",
    ["gangAssociationDissolved"] = "Guerre terminée!",

    ["gangOwner"] = "Chef",
    ["gangOfficer"] = "Officier",
    ["gangMember"] = "Membre",

    ["gangCannotDeposit"] = "Vous ne pouvez pas déposer cette arme!",
    ["gangStorageFullError"] = "L'entrepôt de votre famille est plein!",
    ["gangDepositedItem"] = "Vous avez déposez un item dans l'entrepôt de la famille!",
    ["gangDroppedItem"] = "Vous avez sortit un objet de l'entrepôt de la famille.",
    ["gangUsedItem"] = "Vous avez utiliez un objet depuis l'entrepôt de la famille.",
    ["gangCantUse"] = "Vous ne pouvez pas l'utilisez!",

    ["gangKicked"] = "Vous avez été viré de la famille %s!",
    ["gangAlreadyIn"] = "Vous êtes déjà dans une famille!",
    ["gangNameLength"] = "Le nom de la famille ne peut être plus long que %d caractères!",
    ["gangIconLength"] = "L'URL de l'icône de la famille ne peut pas être plus longue que %d caractères!",
    ["gangCreatedFor"] = "Votre nouveau famille a été créé pour %s!",
    ["gangCreated"] = "Votre nouveau famille a été créé!",
    ["gangCreationNoMoney"] = "Vous n'avez pas assez d'argent, vous avez besoin de %s!",
    ["gangCreationNoSunCoins"] = "Vous n'avez pas assez de Suncoins, il vous en faut %s!",
    ["gangCreatedSunCoins"] = "Votre nouvelle famille a été créée pour %s Suncoins!",
    ["gangMemberSlotBought"] = "Vous avez acheté une place de membre pour %s Suncoins!",
    ["gangMemberSlotNoSunCoins"] = "Vous n'avez pas assez de Suncoins, il vous en faut %s!",
    ["gangMemberSlotMax"] = "Votre famille a déjà atteint le maximum de %s membres!",
    ["gangRankLimitLocked"] = "Votre famille n'a pas débloqué assez de rangs ! Achetez-en dans l'onglet Améliorations.",
    ["gangShopUpgradeMax"] = "Cette amélioration est déjà au maximum!",
    ["gangCraftNoBank"] = "La banque de votre famille n'a pas assez de fonds pour fabriquer cette arme!",
    ["gangCraftInvalid"] = "Cette arme n'est pas disponible.",
    ["gangCraftDone"] = "Vous avez fabriqué : %s pour %s (banque de la famille)!",
    ["gangCraftLocked"] = "Cette arme doit d'abord être débloquée par votre famille!",
    ["gangCraftAlreadyUnlocked"] = "Cette arme est déjà débloquée pour votre famille.",
    ["gangCraftUnlockNoSunCoins"] = "Il vous faut %s Suncoins pour débloquer cette arme!",
    ["gangCraftUnlocked"] = "Arme débloquée pour la famille : %s (%s Suncoins)!",
    ["gangCarLocked"] = "Cette voiture doit d'abord être débloquée par votre famille!",
    ["gangCarAlreadyUnlocked"] = "Cette voiture est déjà débloquée pour votre famille.",
    ["gangCarUnlockNoSunCoins"] = "Il vous faut %s Suncoins pour débloquer cette voiture!",
    ["gangCarUnlocked"] = "Voiture débloquée pour la famille : %s (%s Suncoins)!",
    ["gangCarNoBank"] = "La banque de votre famille n'a pas assez de fonds pour faire apparaître cette voiture!",
    ["gangCarInvalid"] = "Cette voiture n'est pas disponible sur le serveur.",
    ["gangCarNoNPC"] = "Approchez-vous du PNJ Garage pour faire apparaître une voiture.",
    ["gangCarBlocked"] = "L'emplacement devant le garage est obstrué, dégagez la zone!",
    ["gangCarSpawned"] = "Voiture sortie du garage : %s (%s depuis la banque de la famille)!",
    ["gangCarAlreadyOne"] = "Tu as déjà une voiture sortie du garage. Supprime-la d'abord (au PNJ Garage)!",
    ["gangCarRemovedMine"] = "Ta voiture a été supprimée. Tu peux en faire sortir une autre.",
    ["gangAnnounceCooldown"] = "Patientez avant de refaire une annonce!",
    ["gangBoostNoSunCoins"] = "Il vous faut %s Suncoins pour activer le boost de famille!",
    ["gangBoostActivated"] = "Boost de famille activé : x2 XP et x2 récompenses de territoire!",
    ["gangBoostMemberNotify"] = "%s a activé un boost de famille : x2 XP et x2 récompenses de territoire!",
    ["gangNotInGang"] = "Vous n'êtes membre d'aucune famille!",
    ["gangNoPermission"] = "Vous n'avez pas la permission nécessaire!",
    ["gangZoneCorner1"] = "Premier coin de la zone placé. Clique le coin opposé pour créer la zone.",
    ["gangZoneSaved"] = "Zone créée : %s!",
    ["gangZoneCleared"] = "Zone supprimée : %s.",
    ["gangZoneNoTerritory"] = "Sélectionne d'abord un territoire dans les options de l'outil.",
    ["gangZoneNoneHere"] = "Aucune zone ici. Vise à l'intérieur d'une zone pour la supprimer.",
    ["gangZoneToolName"] = "Nom de la zone",
    ["gangZoneNamePlaceholder"] = "Nom du territoire à créer...",
    ["gangZoneToolInstructions"] = "Tape un nom, puis clique 2 coins pour créer la zone. Clic droit dans une zone pour la supprimer.",
    ["gangGaragePlaced"] = "PNJ Garage n°%s placé. Clic droit pour définir le point d'apparition.",
    ["gangGarageSpawnSet"] = "Point d'apparition défini pour le garage n°%s.",
    ["gangGarageRemoved"] = "Garage n°%s supprimé.",
    ["gangGarageNone"] = "Aucun garage à proximité. Place-en un d'abord (clic gauche).",
    ["gangGarageNoneClose"] = "Aucun garage proche à supprimer.",
    ["gangFlagsCleared"] = "%d ancien(s) drapeau(x) de territoire supprimé(s).",
    ["gangZoneOwnerNone"] = "Zone libre",
    ["gangZoneCapturing"] = "Capture en cours",
    ["gangShopUpgradeNoSunCoins"] = "Vous n'avez pas assez de Suncoins, il vous en faut %s!",
    ["gangShopUpgradeBought"] = "Amélioration '%s' achetée avec succès!",
    ["gangWaitBeforeSaving"] = "Veuillez patienter %d quelques secondes avant de sauvegarder à nouveau vos modifications !",
    ["gangRolesUpdated"] = "Rôles de la famille mis à jour!",
    ["gangCannotTarget"] = "Vous ne pouvez pas cibler ce joueur!",
    ["gangRankNotExists"] = "Ce rang n'existe pas !",
    ["gangCantPromote"] = "Vous ne pouvez pas promouvoir quelqu'un à un rang supérieur ou égal au vôtre !",
    ["gangRankSet"] = "Rang attribué avec succès !",
    ["gangRankSetFail"] = "Impossible de fixer le rang !",
    ["gangSettingsUpdated"] = "Paramètres de la familles mis à jour !",
    ["gangPlayerKicked"] = "Vous avez viré avec succès  %s de votre famille !",
    ["gangPlayerKickError"] = "Erreur lors du renvoi du membre de la famille!",
    ["gangWaitBeforeInvite"] = "Veuillez attendre 5 secondes avant d'inviter un autre joueur !",
    ["gangPlayerOffline"] = "Ce joueur n'est plus en ligne !",
    ["gangPlayerAlreadyInvited"] = "Ce joueur a déjà été invité !",
    ["gangPlayerInvited"] = "Vous avez invité  %s dans votre famille !",
    ["gangInviteReceived"] = "Vous avez été invité à rejoindre la famille %s ! Tapez !famille pour accepter.",
    ["gangLeaveCurrent"] = "Vous devez d'abord quitter votre famille actuel !",
    ["gangReachedMemberLimit"] = "La famille a atteint sa limite de membres !",
    ["gangJoined"] = "Vous avez rejoint avec succèsle famille %s!",
    ["gangNotEnoughMoney"] = "Vous n'avez pas assez d'argent !",
    ["gangDepositedMoney"] = "Vous avez réussi à déposer %s dans votre famille !",
    ["gangWithdrewMoney"] = "Vous avez réussi à retirer  %s de votre famille !",
    ["gangDisbanded"] = "Vous avez dissous : %s!",
    ["gangOwnershipTransfered"] = "Transfert de la propriété de %s à %s réussi !",
    ["gangLeft"] = "Vous avez quitté le famille : %s!",

    ["gangTerritoryCaptured"] = "Votre famille a conquis le territoire suivant : %s!",
    ["gangTerritoryAbandoned"] = "Territoire perdu (abandonné, plus aucun membre sur place) : %s.",
    ["gangIncorrectLevel"] = "Votre famille n'est pas le bon niveau pour acheter cette amélioration !",
    ["gangIncorrectGroup"] = "Vous n'êtes pas dans le bon groupe pour acheter cette amélioration !",
    ["gangUpgradeBought"] = "Amélioration achetée pour %s!",
    ["gangNotEnoughFunds"] = "Votre famille n'a pas assez de fonds pour acheter cette amélioration !",

    ["gangAddAchievement"] = "Ajouter un succès",
    ["gangNewAchievementType"] = "Quel doit être le type de ce nouveau succès ?",
    ["gangAddLeaderboard"] = "Ajouter un classement",
    ["gangNewLeaderboardType"] = "Quel devrait être le type du nouveau classement ?",
    ["gangAddTerritory"] = "Ajouter un Territoire",
    ["gangAddTier"] = "Ajouter un Tier",
    ["gangTierX"] = "Tier %d",
    ["gangNewUpgradeType"] = "Quel devrait être le type de l'amélioration?",
    ["gangNewUpgradeDesc"] = "Description de la nouvelle amélioration.",

    ["gangDepositMenu"] = "Famille - Menu de dépôt",
    ["gangDepositInventoryQuery"] = "Souhaitez-vous déposer %s de votre inventaire?",
    ["gangDepositPlayerQuery"] = "Vous voulez déposer %s depuis votre équipement?",
    ["gangNoDepositItems"] = "Vous n'avez aucun objet pouvant être déposé !",

    ["gangMenu"] = "Menu de famille",
    ["gangNone"] = "Aucune famille",
    ["gangID"] = "ID: %d",
    ["gangDashboard"] = "Accueil",
    ["gangMembers"] = "Membres",
    ["gangStorage"] = "Stockage",
    ["gangUpgrades"] = "AmÉliorations",
    ["gangBalance"] = "Banque",
    ["gangAchievements"] = "SuccÈs",
    ["gangAssociations"] = "Guerres",
    ["gangLeaderboards"] = "Classements",
    ["gangTerritories"] = "Territoires",
    ["gangRanks"] = "Rangs",
    ["gangCreate"] = "Créer",
    ["gangProgress"] = "Progression: %s",

    ["gangNoneFound"] = "Aucune famille n'a été trouvé correspondant à votre recherche.",
    ["gangMemberCount"] = "%d/%d Membres",
    ["gangFailedToLoad"] = "Échec du chargement des données sur la famille!",
    ["gangSetRank"] = "Modifier le rang",
    ["gangDissolveAssociation"] = "Souhaitez-vous cesser cette guerre?",
    ["gangAssociationStatus"] = "Status: %s",
    ["gangNeutral"] = "Neutre",
    ["gangCreateString"] = "Créer une famille pour %s",
    ["gangName"] = "Nom du Famille:",
    ["gangIcon"] = "Icon URL:",
    
    ["gangInformation"] = "INFORMATIONS DE LA FAMILLE",
    ["gangChat"] = "CHAT",
    ["gangMessage"] = "Message de la famille",
    ["gangActions"] = "ACTIONS",
    ["gangDepositMoney"] = "DÉposer de l'argent",
    ["gangDepositMoneyQuery"] = "Quel montant souhaitez-vous déposer ?",
    ["gangDepositMoneyLess"] = "Vous ne pouvez pas déposer moins de %s!",
    ["gangDepositMoneyMuch"] = "Votre compte de la famille ne peut pas contenir autant, vous devez améliorer votre stockage d'argent !",
    ["gangWithdrawMoney"] = "Retirer de l'argent",
    ["gangWithdrawMoneyQuery"] = "Quel montant souhaitez-vous retirer ?",
    ["gangWithdrawMoneyLess"] = "Vous ne pouvez pas retirer moins de %s!",
    ["gangWithdrawMoneyMuch"] = "Votre famille n'a pas assez de fonds!",
    ["gangInvitePlayer"] = "Inviter un joueur",
    ["gangInvitePlayerQuery"] = "Quel joueur souhaitez-vous inviter ?",
    ["gangDisband"] = "Dissoudre la famille",
    ["gangDisbandQuery"] = "La suppression de votre famille ne peut pas être annulée, tapez %s pour la supprimer.",
    ["gangTransfer"] = "Transfert de propriÉtÉ",
    ["gangTransferQuery"] = "À qui souhaitez-vous transférer la propriété de la famille?",
    ["gangLeave"] = "Quitter la famille",
    ["gangLeaveQuery"] = "Êtes-vous sûr de vouloir quitter cette famille ?",
    ["gangMemberUpper"] = "MEMBRES DE LA FAMILLE",
    ["gangHighestRank"] = "Rang le plus élevé",
    ["gangLowestRank"] = "Rang le plus bas",

    ["gangUnsavedChanges"] = "Attention ! Vous avez des modifications non sauvegardées.",
    ["gangSaveChanges"] = "Enregistrer les modifications",
    ["gangReset"] = "Reset",
    ["gangRanksUpper"] = "RANGS",
    ["gangNewRank"] = "Nouveau rang",
    ["gangRankName"] = "Nom du Rang",
    ["gangRankColor"] = "Couleur",
    ["gangClearPerms"] = "Nettoyer les permissions",
    ["gangDeleteRank"] = "Supprimer le rang",
    ["gangDeleteRankQuery"] = "Êtes-vous sûr de vouloir supprimer ce rang ?",

    ["gangStorageUpper"] = "STOCKAGE",
    ["gangStorageProgress"] = "Stockage %d/%d",
    ["gangClaimed"] = "Déjà Réclamé",
    ["gangUnclaimed"] = "Disponible",
    ["gangClaimedAgo"] = "Réclamé il y a %s secondes",
    ["gangRewardsEvery"] = "Donner toutes les %s secondes",
    ["gangBuyUpgrade"] = "Voulez-vous acheter cette amélioration pour %s?",
    ["gangUpgradeTier"] = "Tier d'amélioration %d/%d",
    ["gangCurrent"] = "Tier actuel: %s",
    ["gangNext"] = "Prochain tier: %s",

    ["gangTerritoryUpper"] = "TERRITOIRE",
    ["gangCaptured"] = "CAPTURÉ",
    ["gangTerritoryAlready"] = "Votre famille a déjà conquis ce territoire !",
    ["gangCaptureFail"] = "Vous vous êtes trop éloigné ou vous êtes mort, la capture a échoué !",
    ["gangTerritoryPlaced"] = "Territoire placé avec succès.",
    ["gangInvalidTerritory"] = "Territoire non valide, choisissez un territoire valide dans le menu outil.",
    ["gangTerritoryRemoved"] = "Territoire retiré avec succès.",
    ["gangTerritoryRemoveFail"] = "Vous ne pouvez utiliser cet outil que pour supprimer/créer un territoire.",
    ["gangTerritoryDesc"] = "Placer et retirer des territoires du serveur, Clic gauche - placer, Clic droit - retirer.",
    ["gangTerritory"] = "Territoire",
    ["gangTerritoryPlacer"] = "Outil de territoire",
    ["gangTerritoryDescSmall"] = "Placer et supprimer des territoires",
    ["gangTerritoryInstructions"] = "Clic gauche - placer, Clic droit - supprimer.",

    ["gangSettings"] = "ParamÈtres",
    ["gangManagement"] = "Gestion",
    ["gangChatLower"] = "Chat de la famille",
    ["gangDepositItems"] = "Déposer des objets",
    ["gangWithdrawItems"] = "Retirer des objets",
    ["gangViewStorage"] = "Voir le stockage",
    ["gangEditRoles"] = "Modifier les rôles",
    ["gangEditSettings"] = "Modifier les paramètres",
    ["gangInvitePlayers"] = "Inviter des joueurs",
    ["gangKickPlayers"] = "Exclure des joueurs",
    ["gangChangeRank"] = "Changer le rang des joueurs",
    ["gangPurchaseUpgrades"] = "Acheter des améliorations",
    ["gangAcceptDeclineInbox"] = "Accepter/décliner les notifications",
    ["gangAssociationSend"] = "Déclarer / cesser une guerre",
    ["gangAssociationAccept"] = "Accepter une guerre",
    ["gangSendChatMessages"] = "Envoyer un message dans le chat",
    ["gangMaxMembers"] = "Nombre de membres maximum",
    ["gangMaxBalance"] = "Argent maximum dans la banque",
    ["gangStorageSlots"] = "Slots de stockages",
    ["gangXSlots"] = "%d Slots",
    ["gangSlots"] = "Slots",
    ["gangIncreasedHealth"] = "Une santé accrue",
    ["gangExtraHealth"] = "Santé supplémentaire",
    ["gangXHP"] = "+%d HP",
    ["gangIncreasedArmor"] = "Un blindage renforcé",
    ["gangXAP"] = "+%d AP",
    ["gangExtraArmor"] = "Armure supplémentaire",
    ["gangIncreasedSalary"] = "Augmentation du salaire",
    ["gangExtraSalary"] = "Salaire supplémentaire",
    ["gangPermWeapon"] = "Arme permanente",
    ["gangWeapon"] = "Arme",
    ["gangBalanceFull"] = "Banque de la famille",
    ["gangMembersFull"] = "Membres de la famille",
    ["gangStorageFull"] = "Stockage de la famille",
    ["gangItems"] = "Items",
    ["gangItem"] = "Item",
    ["gangLevel"] = "Niveau de la famille",
    ["gangInvite"] = "Invitations",
    ["gangInviteReceivedInbox"] = "Vous avez été invité à rejoindre la famille %s !",
    ["gangAssociationInvite"] = "Déclarations de guerre",
    ["gangAssociationInviteInbox"] = "La famille %s vous a déclaré la guerre!",
    ["gangAssociationCreated"] = "Guerre déclarée",
    ["gangAssociationCreatedInbox"] = "Votre famille est maintenant en guerre avec la famille %s !",
    ["gangAssociationDissolved"] = "Guerre terminée",
    ["gangAssociationDissolvedInbox"] = "La guerre avec la famille %s est terminée!",
    ["gangInboxAchievement"] = "SuccÈs",
    ["gangInboxAchievementCompleted"] = " Votre famille a accomplis le succès '%s!",
    ["gangInboxAchievementCompletedReward"] = "Votre famille a accomplis le succès '%s', récompenses : %s!",
    ["gangExperienceFull"] = "Expérience de la Famille",
    ["gangJobWhitelist"] = "Job Whitelist",
    ["gangJobs"] = "Jobs",
    ["gangJobsSelect"] = "Sélectionnez les métiers dont les joueurs sont inscrits sur la whitelist.",
    ["gangStorageItems"] = "Objets de stockage",
    ["gangAllyRequest"] = "Êtes-vous sûr de vouloir demander à vous allier à cette famille?",
    ["gangWarRequest"] = "Êtes-vous sûr de vouloir demander une guerre avec cette famille?",
    ["gangSetLevel"] = "Set Level",
    ["gangSetLevelQuery"] = "Quel devrait être le nouveau niveau de la famille ?",
    ["gangSetLevelMsg"] = "Vous avez réussi à fixer le niveau de la famille %s à %d!",
    ["gangAddExperience"] = "Ajouter de l'expérience",
    ["gangAddExperienceQuery"] = "Combien d'expérience souhaitez-vous ajouter au famille?",
    ["gangAddExperienceMsg"] = "Vous avez ajouter %s  d'expérience au famille %s!",
    ["gangSetBalance"] = "Changer le solde ",
    ["gangSetBalanceQuery"] = "Quel devrait être le nouveau solde de la banque de la famille ??",
    ["gangSetBalanceMsg"] = "Vous avez réussi à mettre à jour le solde de %s de la famille %s!",
    ["gangAddBalance"] = "Ajouter de l'argent",
    ["gangAddBalanceQuery"] = "Combien d'argent souhaitez-vous ajouter au solde de la famille?",
    ["gangAddBalanceMsg"] = "Vous avez ajouté %s au solde de la famille %s!",
    ["gangViewMembers"] = "Voir les membres",
    ["gangCantKickOwner"] = "Vous ne pouvez pas donner exclure le propriétaire de la famille!",
    ["gangKickSuccessAdmin"] = "Vous avez exclus le membre de la famille!",
    ["gangKickFailAdmin"] = "Impossible d'exclure le membre de la famille!",
    ["gangSetRankSuccessAdmin"] = "Vous avez mis à jour le rang de ce membre!",
    ["gangSetRankFailAdmin"] = "Impossible de changer le rang de ce membre!",
    ["gangMemberAlreadyOwner"] = "Ce membre est déjà le propriétaire de cette famille!",
    ["gangNotMember"] = "Ce joueur n'est pas membre du famille!",
    ["gangOwnershipTransferedAdmin"] = "Vous avez transférer le rôle de chef de la famille!",
    ["gangDeleteAdminQuery"] = "La suppression d'une famille ne peut pas être annulée, tapez %s pour le supprimer.",
    ["gangDeleteSuccessAdmin"] = "Vous avez supprimer la famille %s!",
    ["gangMenuBind"] = "Touche pour le menu des familles",

    ["gangPurchasePrinters"] = "Acheter des printers",
    ["gangUpgradePrinters"] = "Améliorer des printers",
    ["gangPlacePrinters"] = "Placer des printers",

} )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/languages/bricks_gangs/german.lua",[=[
BRICKS_SERVER.Func.AddLanguageStrings( "german", {
    ["gang"] = "Gang",
    ["gangNew"] = "Neue Gang",
    ["gangRequestCooldown"] = "Bitte warte, bevor du weitere Gangs anforderst!",
    ["gangRequestDataCooldown"] = "Bitte warte, bevor du Daten über eine andere Gang anforderst.",
    ["gangNewUpgrade"] = "Neue Verbesserung",
    ["gangUpgradeTierEdit"] = "%s - Stufe %d",
    ["gangNewAchievement"] = "Neuen Erfolg",
    ["gangNewTerritory"] = "Neues Gebiet",
    ["gangRewardTime"] = "Belohnungszeit",
    ["gangRewardTimeQuery"] = "Wie oft sollen Gangmitglieder Belohnungen erhalten?",
    ["gangRewards"] = "Belohnungen",
    ["gangNewLeaderboard"] = "Neue Bestenliste",
    ["gangRankQuery"] = "Auf welchen Rang möchtest du das setzen?",
    ["gangPlayerAlreadyRank"] = "Der Spieler hat schon diesen Rang.",
    ["gangInvalidRank"] = "Ungültiger Rang.",
    ["gangKick"] = "Rauswerfen",
    ["gangKickConfirm"] = "Bist du dir sicher, dass du diesen Spieler aus der Gang werfen möchtest?",
    ["gangSetOwner"] = "Leiter einstellen",

    ["gangInbox"] = "GANG-POSTEINGANG",
    ["gangNoNotifications"] = "Du hast keine Benachrichtigungen.",
    ["gangTimeAgo"] = "vor %s",
    ["gangNotification"] = "Gang Benachrichtigung",
    ["gangNotificationHeader"] = "Was soll der Titel der Benachrichtigung sein?",
    ["gangAdminNotification"] = "Admin-Benachrichtigung",
    ["gangNotificationBody"] = "Was soll der Inhalt der Benachrichtigung sein?",
    ["gangAdminNotificationSent"] = "Sende eine Admin-Benachrichtigung an %s!",

    ["gangVariables"] = "Gangvariablen",
    ["gangUpgrades"] = "Gangverbesserungen",
    ["gangAchievements"] = "Gangerfolge",
    ["gangTerritories"] = "Ganggebiete",
    ["gangLeaderboards"] = "Gang-Bestenlisten",

    ["gangClaimedAchievement"] = "Erfolgreich beanspruchte Belohnungen",
    ["gangAlreadyAssociation"] = "Deine Gang führt bereits eine Art dieser Diplomatie mit einer anderen Gang.",
    ["gangAlreadySentAssociation"] = "Deine Gang hat bereits eine Diplomatie-Anfrage an diese Gang versendet!",
    ["gangAssociationSent"] = "Diplomatie-Anfrage erfolgreich versendet.",
    ["gangAssociationAccepted"] = "Diplomatie-Anfrage angenommen.",
    ["gangNoAssociation"] = "Deine Gang führt keine Diplomatie mit dieser Gang.",
    ["gangAssociationDissolved"] = "Diplomatie aufgelöst!",

    ["gangOwner"] = "Besitzer",
    ["gangOfficer"] = "Offizier",
    ["gangMember"] = "Mitglied",

    ["gangCannotDeposit"] = "Du kannst diese Waffe nicht einlagern.",
    ["gangStorageFullError"] = "Dein Ganglager ist voll!",
    ["gangDepositedItem"] = "Du hast einen Gegenstand in das Lager deiner Gang eingezahlt.",
    ["gangDroppedItem"] = "Einen Gegenstand aus dem Lager der Gang fallen gelassen.",
    ["gangUsedItem"] = "Benutze einen Gegenstand aus dem Lager deiner Gang.",
    ["gangCantUse"] = "Du kannst das nicht benutzen!",

    ["gangKicked"] = "Du wurdest aus der Gang %s geworfen!",
    ["gangAlreadyIn"] = "Du bist bereits Mitglied einer Gang!",
    ["gangNameLength"] = "Der Gangname kann nicht länger als %d Zeichen sein!",
    ["gangIconLength"] = "Die URL des Ganglogos kann nicht länger als %d Zeichen sein!",
    ["gangCreatedFor"] = "Du hast eine neue Gang für %s erstellt!",
    ["gangCreated"] = "Deine neue Gang wurde erstellt.",
    ["gangCreationNoMoney"] = "Du hast nicht genügend Geld, du brauchst %s!",
    ["gangWaitBeforeSaving"] = "Bitte warte %d Sekunden warten, bevor du erneut Änderungen speicherst.",
    ["gangRolesUpdated"] = "Gangrollen aktualisiert!",
    ["gangCannotTarget"] = "Du kannst diesen Spieler nicht auswählen!",
    ["gangRankNotExists"] = "Dieser Rang existiert nicht.",
    ["gangCantPromote"] = "Du kannst niemanden in einen höheren oder gleichrangigen Rang befördern.",
    ["gangRankSet"] = "Der Rang wurde erfolgreich gesetzt.",
    ["gangRankSetFail"] = "Es gab einen Fehler bei der Rangvergabe.",
    ["gangSettingsUpdated"] = "Gangeinstellungen erfolgreich aktualisiert.",
    ["gangPlayerKicked"] = "Du hast den Spieler %s aus deiner Gang geworfen.",
    ["gangPlayerKickError"] = "Es gab einen Fehler beim Rauswurf aus der Gang.",
    ["gangWaitBeforeInvite"] = "Bitte warte 5 Sekunden, bevor du einen neuen Spieler einlädst.",
    ["gangPlayerOffline"] = "Dieser Spieler ist nicht länger online.",
    ["gangPlayerAlreadyInvited"] = "Dieser Spieler wurde bereits eingeladen.",
    ["gangPlayerInvited"] = "Du hast den Spieler %s in deine Gang eingeladen.",
    ["gangInviteReceived"] = "Du wurdest eingeladen, der Gang %s beizutreten! Schreibe !gang um beizutreten.",
    ["gangLeaveCurrent"] = "Du musst zuerst deine aktuelle Gang verlassen.",
    ["gangReachedMemberLimit"] = "Die Gang hat bereits ihr Mitgliederlimit erreicht.",
    ["gangJoined"] = "Du bist erfolgreich der Gang %s beizutreten!",
    ["gangNotEnoughMoney"] = "Du hast nicht genügend Geld dabei!",
    ["gangDepositedMoney"] = "Du hast %s in die Gang eingezahlt.",
    ["gangWithdrewMoney"] = "Du hast dir %s aus der Gang ausgezahlt.",
    ["gangDisbanded"] = "Du hast die Gang %s erfolgreich aufgelöst!",
    ["gangOwnershipTransfered"] = "Du hast die Besitztümerrechte der Gang %s auf %s übertragen!",
    ["gangLeft"] = "Du hast die Gang %s verlassen!",

    ["gangTerritoryCaptured"] = "Deine Gang hat das Gebiet %s erfolgreich eingenommen!",
    ["gangIncorrectLevel"] = "Deine Gang hat nicht die benötigte Stufe, um diese Verbesserung freizuschalten.",
    ["gangIncorrectGroup"] = "Du hast nicht den richtigen Rang, um die Verbesserung freizuschalten.",
    ["gangUpgradeBought"] = "Verbesserung für %s gekauft!",
    ["gangNotEnoughFunds"] = "Deine Gang hat nicht genügend Geld, um diese Verbesserung zu kaufen.",

    ["gangAddAchievement"] = "Erfolg hinzufügen",
    ["gangNewAchievementType"] = "Welche Art von Erfolg möchtest du hinzufügen?",
    ["gangAddLeaderboard"] = "Bestenliste hinzufügen",
    ["gangNewLeaderboardType"] = "Welche Art von Bestenliste möchtest du hinzufügen?",
    ["gangAddTerritory"] = "Gebiet hinzufügen",
    ["gangAddTier"] = "Stufe hinzufügen",
    ["gangTierX"] = "Stufe %d",
    ["gangNewUpgradeType"] = "Was soll die neue Verbesserung sein?",
    ["gangNewUpgradeDesc"] = "Beschreibung der neuen Verbesserung",

    ["gangDepositMenu"] = "Gang - Einzahlungsmenü",
    ["gangDepositInventoryQuery"] = "Möchtest du %s aus deinem Inventar einzahlen?",
    ["gangDepositPlayerQuery"] = "Möchtest du %s einzahlen?",
    ["gangNoDepositItems"] = "Du hast keinen Gegenstand, der eingezahlt werden kann.",

    ["gangMenu"] = "Gang Menü",
    ["gangNone"] = "Keine Gang",
    ["gangID"] = "ID: %d",
    ["gangDashboard"] = "Startseite",
    ["gangMembers"] = "Mitglieder",
    ["gangStorage"] = "Lager",
    ["gangUpgrades"] = "Verbesserungen",
    ["gangBalance"] = "Kontostand",
    ["gangAchievements"] = "Erfolge",
    ["gangAssociations"] = "Diplomatie",
    ["gangLeaderboards"] = "Bestenlisten",
    ["gangTerritories"] = "Gebiete",
    ["gangRanks"] = "Ränge",
    ["gangCreate"] = "Erstelle eine Gang",
    ["gangProgress"] = "Fortschritt: %s",

    ["gangNoneFound"] = "Es wurde keine Gang gefunden, die deiner Suchanfrage entspricht.",
    ["gangMemberCount"] = "%d/%d Mitglieder",
    ["gangFailedToLoad"] = "Es gab einen Fehler beim Laden der Gangdata!",
    ["gangSetRank"] = "Setze Rang",
    ["gangDissolveAssociation"] = "Möchtest du diese diplomatische Beziehung auflösen?",
    ["gangAssociationStatus"] = "Status: %s",
    ["gangNeutral"] = "Neutral",
    ["gangCreateString"] = "Erstelle eine Gang für %s",
    ["gangName"] = "Gangname:",
    ["gangIcon"] = "Logo URL:",
    
    ["gangInformation"] = "GANG INFORMATION",
    ["gangChat"] = "GANG CHAT",
    ["gangMessage"] = "Schreibe eine Nachricht",
    ["gangActions"] = "GANG AKTIONEN",
    ["gangDepositMoney"] = "Geld einzahlen",
    ["gangDepositMoneyQuery"] = "Wie viel Geld möchtest du einzahlen?",
    ["gangDepositMoneyLess"] = "Du kannst nicht weniger als %s einzahlen!",
    ["gangDepositMoneyMuch"] = "Dein Gangkonto kann die Summe nicht halten, du musst den maximalen Kontostand erhöhen!",
    ["gangWithdrawMoney"] = "Geld auszahlen",
    ["gangWithdrawMoneyQuery"] = "Wie viel Geld möchtest du auszahlen?",
    ["gangWithdrawMoneyLess"] = "Du kannst nicht weniger als %s auszahlen!",
    ["gangWithdrawMoneyMuch"] = "Deine Gang hat nicht genug Geld auf dem Konto!",
    ["gangInvitePlayer"] = "Spieler einladen",
    ["gangInvitePlayerQuery"] = "Welchen Spieler möchtest du in die Gang einladen?",
    ["gangDisband"] = "Gang auflösen",
    ["gangDisbandQuery"] = "Die Löschung einer Gang kann nicht widerrufen werden, gebe %s zur Bestätigung ein.",
    ["gangTransfer"] = "Eigentum übertragen",
    ["gangTransferQuery"] = "Wer soll der neue Eigentümer der Gang sein?",
    ["gangLeave"] = "Gang verlassen",
    ["gangLeaveQuery"] = "Bist du dir sicher, dass du diese Gang verlassen möchtest?",
    ["gangMemberUpper"] = "GANG MITGLIEDER",
    ["gangHighestRank"] = "Höchster Rang",
    ["gangLowestRank"] = "Niedrigster Rang",

    ["gangUnsavedChanges"] = "Warnung! Du hast ungespeicherte Änderungen vorgenommen.",
    ["gangSaveChanges"] = "Änderungen speichern",
    ["gangReset"] = "Zurücksetzen",
    ["gangRanksUpper"] = "GANGRÄNGE",
    ["gangNewRank"] = "Neuer Rang",
    ["gangRankName"] = "Rangname",
    ["gangRankColor"] = "Rangfarbe",
    ["gangClearPerms"] = "Berechtigungen löschen",
    ["gangDeleteRank"] = "Lösche Rang",
    ["gangDeleteRankQuery"] = "Bist du dir sicher, dass du diesen Rang entfernen möchtest?",

    ["gangStorageUpper"] = "GANGLAGER",
    ["gangStorageProgress"] = "Lagerbestand %d/%d",
    ["gangClaimed"] = "Erobert",
    ["gangUnclaimed"] = "Frei",
    ["gangClaimedAgo"] = "Vor %s erobert",
    ["gangRewardsEvery"] = "Alle %s vergeben",
    ["gangBuyUpgrade"] = "Möchtest du diese Verbesserung für %s kaufen?",
    ["gangUpgradeTier"] = "Verbesserungsstufe %d/%d",
    ["gangCurrent"] = "Aktuell: %s",
    ["gangNext"] = "Nächste Stufe: %s",

    ["gangTerritoryUpper"] = "GEBIETE",
    ["gangCaptured"] = "EROBERT",
    ["gangTerritoryAlready"] = "Deine Gang hat dieses Gebiet bereits erobert!",
    ["gangCaptureFail"] = "Du bist zu weit entfernt oder gestorben, Eroberung fehlgeschlagen!",
    ["gangTerritoryPlaced"] = "Gebiet erfolgreich platziert.",
    ["gangInvalidTerritory"] = "Ungültiges Gebiet, wähle ein gültiges Gebiet im Toolgun Menü.",
    ["gangTerritoryRemoved"] = "Gebiet erfolgreich entfernt.",
    ["gangTerritoryRemoveFail"] = "Du kannst dieses Tool nur zum Platzieren/Entfernen von Gebieten genutzt werden.",
    ["gangTerritoryDesc"] = "Entfernt und Platziert Gebiete von Bricks Servers, Linksklick - Platzieren, Rechtsklick - Entfernen.",
    ["gangTerritory"] = "Gebiet",
    ["gangTerritoryPlacer"] = "Gebieteplatzierer",
    ["gangTerritoryDescSmall"] = "Platziert und Entfernt Gebiete von Bricks Servers.",
    ["gangTerritoryInstructions"] = "Linksklick - Platzieren, Rechtsklick - Entfernen.",

    ["gangSettings"] = "Einstellungen",
    ["gangManagement"] = "Management",
    ["gangChatLower"] = "Gangchat",
    ["gangDepositItems"] = "Gegenstände einlagern",
    ["gangWithdrawItems"] = "Gegenstände auslagern",
    ["gangViewStorage"] = "Lagerbestand ansehen",
    ["gangEditRoles"] = "Gruppen bearbeiten",
    ["gangEditSettings"] = "Einstellungen bearbeiten",
    ["gangInvitePlayers"] = "Spieler einladen",
    ["gangKickPlayers"] = "Spieler rauswerfen",
    ["gangChangeRank"] = "Ändert den Rang eines Spielers",
    ["gangPurchaseUpgrades"] = "Kaufe Verbesserungen",
    ["gangAcceptDeclineInbox"] = "Posteingangs-Benachrichtigungen akzeptieren/ablehnen",
    ["gangAssociationSend"] = "Sende Diplomatieanfrage",
    ["gangAssociationAccept"] = "Akzeptiere Diplomatieeinladung",
    ["gangSendChatMessages"] = "Sende Chatnachrichten",
    ["gangMaxMembers"] = "Max Mitglieder",
    ["gangMaxBalance"] = "Max Kontostand",
    ["gangStorageSlots"] = "Lagerplätze",
    ["gangXSlots"] = "%d Plätze",
    ["gangSlots"] = "Plätze",
    ["gangIncreasedHealth"] = "Verbesserte Gesundheit",
    ["gangExtraHealth"] = "Extra Gesundheit",
    ["gangXHP"] = "+%d HP",
    ["gangIncreasedArmor"] = "Verbesserte Rüstung",
    ["gangXAP"] = "+%d AP",
    ["gangExtraArmor"] = "Extra Rüstung",
    ["gangIncreasedSalary"] = "Erhöhtes Gehalt",
    ["gangExtraSalary"] = "Extra Gehalt",
    ["gangPermWeapon"] = "Permanente Waffe",
    ["gangWeapon"] = "Waffen",
    ["gangBalanceFull"] = "Gang-Kontostand",
    ["gangMembersFull"] = "Gangmitglieder",
    ["gangStorageFull"] = "Ganglager",
    ["gangItems"] = "Gegenstände",
    ["gangItem"] = "Gegenstand",
    ["gangLevel"] = "Ganglevel",
    ["gangInvite"] = "Gangeinladung",
    ["gangInviteReceivedInbox"] = "Du wurdest eingeladen, der Gang %s beizutreten!",
    ["gangAssociationInvite"] = "Diplomatie-Anfrage",
    ["gangAssociationInviteInbox"] = "Die Gang %s hat angefragt, die Diplomatie mit eurer Gang auf '%s' zu setzen!",
    ["gangAssociationCreated"] = "Diplomatie gestartet",
    ["gangAssociationCreatedInbox"] = "Deine Gang führt nur die Diplomatieart '%s'mit der Gang %s!",
    ["gangAssociationDissolved"] = "Diplomatisches Verhältnis aufgelöst!",
    ["gangAssociationDissolvedInbox"] = "Euer diplomatisches Verhältnis mit der Gang %s wurde aufgelöst.",
    ["gangInboxAchievement"] = "Gangerfolg",
    ["gangInboxAchievementCompleted"] = "Deine Gang hat den Erfolg '%s' erreicht.",
    ["gangInboxAchievementCompletedReward"] = "Deine Gang hat den Erfolg '%s' abgeschlossen, Belohnung(en): %s!",
    ["gangExperienceFull"] = "Gangerfahrung",
    ["gangJobWhitelist"] = "Job Whitelist",
    ["gangJobs"] = "Jobs",
    ["gangJobsSelect"] = "Wähle die Teams aus, für welche die Spieler gewhitelistet werden.",
    ["gangStorageItems"] = "Lagere Gegenstände",
    ["gangAllyRequest"] = "Bist du dir sicher, dass du mit dieser Gang ein Bündnis anfragen möchtest?",
    ["gangWarRequest"] = "Bist du dir sicher, dass du mit dieser Gang Krieg führen möchtest?",
    ["gangSetLevel"] = "Setze Level",
    ["gangSetLevelQuery"] = "Was soll das neue Level der Gang sein?",
    ["gangSetLevelMsg"] = "Das Level der Gang %s wurde auf %d gesetzt!",
    ["gangAddExperience"] = "Füge Erfahrung hinzu",
    ["gangAddExperienceQuery"] = "Wie viel Erfahrung möchtest du dieser Gang hinzufügen?",
    ["gangAddExperienceMsg"] = "Du hast %s Erfahrungspunkte der Gang %s hinzugefügt!",
    ["gangSetBalance"] = "Setze Kontostand",
    ["gangSetBalanceQuery"] = "Was soll der neue Kontostand der Gang sein?",
    ["gangSetBalanceMsg"] = "Du hast den Kontostand der Gang %s auf %s gesetzt!",
    ["gangAddBalance"] = "Kontostand erhöhen",
    ["gangAddBalanceQuery"] = "Wie viel Geld möchtest du der Gang hinzufügen?",
    ["gangAddBalanceMsg"] = "Du hast %s dem Kontostand der Gang %s hinzugefügt!",
    ["gangViewMembers"] = "Mitglieder ansehen",
    ["gangCantKickOwner"] = "Du kannst den Besitzer der Gang nicht rauswerfen!",
    ["gangKickSuccessAdmin"] = "Du hast das Mitglied der Gang erfolgreich rausgeworfen.",
    ["gangKickFailAdmin"] = "Es gab einen Fehler beim Rauswurf des Gangmitglieds.",
    ["gangSetRankSuccessAdmin"] = "Den Rang des Gangmitglieds erfolgreich gesetzt.",
    ["gangSetRankFailAdmin"] = "Es gab einen Fehler beim Setzen des Rangs des Gangmitglieds.",
    ["gangMemberAlreadyOwner"] = "Dieser Spieler ist bereits der Besitzer der Gang.",
    ["gangNotMember"] = "Dieser Spieler ist nicht Mitglied der Gang.",
    ["gangOwnershipTransferedAdmin"] = "Besitztumsrechte der Gang erfolgreich übertragen.",
    ["gangDeleteAdminQuery"] = "Die Löschung einer Gang kann nicht widerrufen werden, gebe %s zur Bestätigung ein.",
    ["gangDeleteSuccessAdmin"] = "Du hast die Gang %s erfolgreich gelöscht!",
    ["gangMenuBind"] = "Gangmenü - Bind",

    ["gangTerritoryBeingCaptured"] = "Dein Ganggebiet %s wird gerade erobert!",
} )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/languages/bricks_gangs/polish.lua",[=[
BRICKS_SERVER.Func.AddLanguageStrings( "polish", {
    ["gang"] = "Gang",
    ["gangNew"] = "Nowy Gang",
    ["gangRequestCooldown"] = "Poczekaj prosze, zanim złożysz prośbe o nowy gang!",
    ["gangRequestDataCooldown"] = "Poczekaj prosze, zanim złożysz prośbe o informacje o kolejnym gangu!",
    ["gangNewUpgrade"] = "Nowe ulepszenie",
    ["gangUpgradeTierEdit"] = "%s - Tier %d",
    ["gangNewAchievement"] = "Nowe osiągnięcie",
    ["gangNewTerritory"] = "Nowe terytorium",
    ["gangRewardTime"] = "Czas nagrody",
    ["gangRewardTimeQuery"] = "Jak często okupujący gang powinien dostawać nagrody?",
    ["gangRewards"] = "Nagrody",
    ["gangNewLeaderboard"] = "Nowa tablica wyników",
    ["gangRankQuery"] = "Jaką range chciałbyś im ustawić?",
    ["gangPlayerAlreadyRank"] = "Gracz ma obecnie tą range!",
    ["gangInvalidRank"] = "Niepoprawna ranga.",
    ["gangKick"] = "Kick",
    ["gangKickConfirm"] = "Jesteś pewien ,że chcesz wyrzucić członka?",
    ["gangSetOwner"] = "Ustaw właściciela",
 
    ["gangInbox"] = "GANG INBOX",
    ["gangNoNotifications"] = "Nie masz żadnych powiadomień!",
    ["gangTimeAgo"] = "%s temu",
    ["gangNotification"] = "Powiadomienia odnośnie gangu",
    ["gangNotificationHeader"] = "Jaki ma być nagłówek powiadomienia?",
    ["gangAdminNotification"] = "Powiadomienia admina",
    ["gangNotificationBody"] = "Jaka ma być treść powiadomienia?",
    ["gangAdminNotificationSent"] = "Wyślij powiadomienie admina gangu do %s!",
 
    ["gangVariables"] = "Zmienne gangu",
    ["gangUpgrades"] = "Ulepszenia gangu",
    ["gangAchievements"] = "Osiągnięcia gangu",
    ["gangTerritories"] = "Terytoria gangu",
    ["gangLeaderboards"] = "Wynik gangu",
 
    ["gangClaimedAchievement"] = "Pomyślnie odebrano nagrody za osiągnięcie!",
    ["gangAlreadyAssociation"] = "Twój gang ma już tego typu powiązania z innym gangiem!",
    ["gangAlreadySentAssociation"] = "Twój gang już im wysłał zaproszenie do sojuszu!",
    ["gangAssociationSent"] = "Oferta sojuszu wysłana!",
    ["gangAssociationAccepted"] = "Zaakceptowano oferte soujusz!",
    ["gangNoAssociation"] = "Twój gang nie ma żadnego powiązanai z tym gangiem!",
    ["gangAssociationDissolved"] = "Sojusz zerwano!",
 
    ["gangOwner"] = "Właściciel",
    ["gangOfficer"] = "Officer",
    ["gangMember"] = "Członek",
 
    ["gangCannotDeposit"] = "Nie możesz zdepozytować tej broni!",
    ["gangStorageFull"] = "Magazyn twojego gangu jest pełny!",
    ["gangDepositedItem"] = "You have deposited an item into your gang's storage!",
    ["gangDroppedItem"] = "Wyrzucono 1 przedmiot z magazynu gangu.",
    ["gangUsedItem"] = "Użyto 1 przedmiotu z magazynu gangu.",
    ["gangCantUse"] = "Nie możesz tego użyć!",
 
    ["gangKicked"] = "Zostałeś wykopany z gangu %s!",
    ["gangAlreadyIn"] = "Już jesteś w gangu!",
    ["gangNameLength"] = "Nazwagangu nie może być dłuższa niż %d liter!",
    ["gangIconLength"] = "Ikona gangu URL nie może być dłuższy %d liter!",
    ["gangCreatedFor"] = "Twój nowy gang został stworzony na %s!",
    ["gangCreated"] = "Twój nowy gang został stworzony!",
    ["gangCreationNoMoney"] = "Nie masz wystarczjąco pieniędzy, potrzebujesz %s!",
    ["gangWaitBeforeSaving"] = "Prosze poczekaj %d zanim zapiszesz swoje zmiany!",
    ["gangRolesUpdated"] = "	Role w gangu zuaktualizowane!",
    ["gangCannotTarget"] = "You cannot target this player!",
    ["gangRankNotExists"] = "Ta ranga nie istnieje!",
    ["gangCantPromote"] = "	Nie możesz awansować kogoś z wyższą rangą niż twoją!",
    ["gangRankSet"] = "Ranga ustawiona!",
    ["gangRankSetFail"] = "Niepowodzenie w ustawianiu rangi!",
    ["gangSettingsUpdated"] = "Ustawienia gangu zaktualizowane!",
    ["gangPlayerKicked"] = "Wyrzucono %s z twojego gangu!",
    ["gangPlayerKickError"] = "Bład przy wyrzucaniu członka gangu!",
    ["gangWaitBeforeInvite"] = "Prosze poczekaj 5 sekund zanim zaprosisz kolejną osobe!",
    ["gangPlayerOffline"] = "Ten gracz nie jest już online!",
    ["gangPlayerAlreadyInvited"] = "Ten gracz już został zaproszony!",
    ["gangPlayerInvited"] = "Zaprosiłeś %s do swojego gangu!",
    ["gangInviteReceived"] = "Zostałeś zaproszony do gangu %s! wpisz !gang aby zaakceptować.",
    ["gangLeaveCurrent"] = "Musisz pierw opuścić swój gang!",
    ["gangReachedMemberLimit"] = "Gang osiągnąl maksymalną liczbe członków!",
    ["gangJoined"] = "Pomyślnie dołączono %s!",
    ["gangNotEnoughMoney"] = "Nie masz wystarczająco pieniędzy!",
    ["gangDepositedMoney"] = "Pomyślnie wpłacomo %s do twojego gangu!",
    ["gangWithdrewMoney"] = "Pomyślnie wypłacono %s z twojego gangu!",
    ["gangDisbanded"] = "	Pomyśłnie rozwiązano %s!",
    ["gangOwnershipTransfered"] = "Zmieniono posiadacza gangu z %s na %s!",
    ["gangLeft"] = "Odeszłeś od %s!",
 
    ["gangTerritoryCaptured"] = "Twój gang zajął %s terytorium!",
    ["gangIncorrectLevel"] = "Twój gang nie jest na wystarczającym poziomie by kupić to ulepszenie!",
    ["gangIncorrectGroup"] = "Nie jesteś uprawnioną grupą by kupić to ulepszenie!",
    ["gangUpgradeBought"] = "Ulepszenie zakupione za %s!",
    ["gangNotEnoughFunds"] = "Twój gang nie ma wystarczająco pieniędzy by kupić to ulepzenie!",
 
    ["gangAddAchievement"] = "Dodaj osiągnięcie",
    ["gangNewAchievementType"] = "Jaki powinien być typ nowego osiągnięcia?",
    ["gangAddLeaderboard"] = "Dodaj ranking",
    ["gangNewLeaderboardType"] = "Jaki powinien być nowy typ tabeli wyników?",
    ["gangAddTerritory"] = "Dodaj terytorium",
    ["gangAddTier"] = "Dodaj poziom",
    ["gangTierX"] = "Poziom %d",
    ["gangNewUpgradeType"] = "Jaki powinien byc nowy typ ulepszenia?",
    ["gangNewUpgradeDesc"] = "Opis nowego ulepszenia.",
 
    ["gangDepositMenu"] = "Menu wpłat gangu",
    ["gangDepositInventoryQuery"] = "Czy chcesz zdepozytować %s z twojego ekwipunku?",
    ["gangDepositPlayerQuery"] = "Czy chcesz zdepozytować %s z wyposażenia?",
    ["gangNoDepositItems"] = "Nie masz żadnych itemów które możesz zdepozytować!",
 
    ["gangMenu"] = "Menu gangu",
    ["gangNone"] = "Brak gangu",
    ["gangID"] = "ID: %d",
    ["gangDashboard"] = "Dashboard",
    ["gangMembers"] = "Członkowie",
    ["gangStorage"] = "Magazyn",
    ["gangUpgrades"] = "Ulepszenia",
    ["gangBalance"] = "Środki",
    ["gangAchievements"] = "Osiągnięcia",
    ["gangAssociations"] = "Sojusze",
    ["gangLeaderboards"] = "Tablica wyników",
    ["gangTerritories"] = "Terytorium",
    ["gangRanks"] = "Rangi",
    ["gangCreate"] = "Stwóz gang",
    ["gangProgress"] = "Progres: %s",
 
    ["gangNoneFound"] = "Nie znaleziono gangów pasujących do Twojego wyszukiwania.",
    ["gangMemberCount"] = "%d/%d członków",
    ["gangFailedToLoad"] = "Niepowodzenie w wczytywaniu danych!",
    ["gangSetRank"] = "Ustaw range",
    ["gangDissolveAssociation"] = "Czy chciałbyś rozwiązać to stowarzyszenie?",
    ["gangAssociationStatus"] = "Status: %s",
    ["gangNeutral"] = "Neutral",
    ["gangCreateString"] = "Stwórz gang po %s",
    ["gangName"] = "Nazwa gangu:",
    ["gangIcon"] = "Icon URL:",
 
    ["gangInformation"] = "INFORMACJE GANGU",
    ["gangChat"] = "CHAT GANGU",
    ["gangMessage"] = "Wiadomości gangu",
    ["gangActions"] = "Akcje gangu",
    ["gangDepositMoney"] = "Wpłać pieniądze",
    ["gangDepositMoneyQuery"] = "Ile chciałbyś wpłacić?",
    ["gangDepositMoneyLess"] = "Nie możesz zdepozytować mniej niż %s!",
    ["gangDepositMoneyMuch"] = "Środki twojego gangu nie pokryją tego, musisz ulepszyć środki gangu!",
    ["gangWithdrawMoney"] = "Wypłać pieniądze",
    ["gangWithdrawMoneyQuery"] = "Ile chciałbyś wypłacić?",
    ["gangWithdrawMoneyLess"] = "Nie możesz wypłacić mniej niż %s!",
    ["gangWithdrawMoneyMuch"] = "Twój gang nie ma wystarczających funduszy!",
    ["gangInvitePlayer"] = "Zaproś gracza",
    ["gangInvitePlayerQuery"] = "Jakiego gracza chciałbyś zaprosić?",
    ["gangDisband"] = "Rozwiąż gang",
    ["gangDisbandQuery"] = "Usunięcie gangu jest pernamentne, wpisz %s aby go usunąć.",
    ["gangTransfer"] = "Zamień włąściciela",
    ["gangTransferQuery"] = "Komu chciałbyś przekazać opieke nad gangiem?",
    ["gangLeave"] = "Opuść gang",
    ["gangLeaveQuery"] = "Jetseś pewny ,że chcesz opuścić gang?",
    ["gangMemberUpper"] = "CZŁONKOWIE GANGU",
    ["gangHighestRank"] = "Najwyższa ranga",
    ["gangLowestRank"] = "Najniższa ranga",
 
    ["gangUnsavedChanges"] = "Uwaga! Masz niezapisane zmiany.",
    ["gangSaveChanges"] = "Zapisz zmiany",
    ["gangReset"] = "Reset",
    ["gangRanksUpper"] = "RANGI GANGU",
    ["gangNewRank"] = "Rangi gangu",
    ["gangRankName"] = "Nazwa rangi",
    ["gangRankColor"] = "Rank Color",
    ["gangClearPerms"] = "Wyczyść uprawnienia",
    ["gangDeleteRank"] = "Usuń range",
    ["gangDeleteRankQuery"] = "Jesteś pewien że chcesz usunąć tą range?",
 
    ["gangStorageUpper"] = "MAGAZYN GANGU",
    ["gangStorageProgress"] = "Miejsce %d/%d",
    ["gangClaimed"] = "odebrane",
    ["gangUnclaimed"] = "nieodebrane",
    ["gangClaimedAgo"] = "Odebrane %s temu",
    ["gangRewardsEvery"] = "Biorąc pod uwagę każdy %s",
    ["gangBuyUpgrade"] = "Czy chcesz kupić to ulepszenie za %s?",
    ["gangUpgradeTier"] = "Ulepsz poziom %d/%d",
    ["gangCurrent"] = "Obecne: %s",
    ["gangNext"] = "Następny poziom: %s",
 
    ["gangTerritoryUpper"] = "TERYTORIUM",
    ["gangCaptured"] = "ZAJĘTY",
    ["gangTerritoryAlready"] = "Twój gang już zajął te terytorium!",
    ["gangCaptureFail"] = "Odsunąłeś się za daleko lub zginąłeś, złajmowanie nie powiodło się!",
    ["gangTerritoryPlaced"] = "Terytorium zostało wyznaczone.",
    ["gangInvalidTerritory"] = "Niewłaściwy teren, wybierz właściwy teren na menu narzędzi.",
    ["gangTerritoryRemoved"] = "Terytorium usunięte.",
    ["gangTerritoryRemoveFail"] = "Możesz używać tego narzędzia by usuwać/tworzyć an terytoria.",
    ["gangTerritoryDesc"] = "Tworzy i usuwa terytoria na serwerach Bricks, LeftClick - ustaw, RightClick - usuń.",
    ["gangTerritory"] = "Terytoria",
    ["gangTerritoryPlacer"] = "Ustawiacz terytoriów",
    ["gangTerritoryDescSmall"] = "Umieszcza i usuwa terytoria z Brick's Server.",
    ["gangTerritoryInstructions"] = "LeftClick - umieść, RightClick - usuń.",
 
    ["gangSettings"] = "Ustawa",
    ["gangManagement"] = "Zarządzanie",
    ["gangChatLower"] = "Czat gangu",
    ["gangDepositItems"] = "Wpłać przedmioty",
    ["gangWithdrawItems"] = "wypłać przedmioty",
    ["gangViewStorage"] = "Zobacz magazyn",
    ["gangEditRoles"] = "Edytuj role",
    ["gangEditSettings"] = "Edytuj ustawienia",
    ["gangInvitePlayers"] = "Zaproś graczy",
    ["gangKickPlayers"] = "Wyrzuć graczy",
    ["gangChangeRank"] = "Zmień range graczy",
    ["gangPurchaseUpgrades"] = "Kup ulepszenie",
    ["gangAcceptDeclineInbox"] = "Akceptuj/odrzuć powiadomienia w skrzynce",
    ["gangAssociationSend"] = "Wyślij propozycje sojuszu",
    ["gangAssociationAccept"] = "Akceptuj ",
    ["gangSendChatMessages"] = "Wyślij wiadomość głosową",
    ["gangMaxMembers"] = "Max Members",
    ["gangMaxBalance"] = "Max Balance",
    ["gangStorageSlots"] = "Sloty w magazynie",
    ["gangXSlots"] = "%d Slotów",
    ["gangSlots"] = "Sloty",
    ["gangIncreasedHealth"] = "Zwiększone życie",
    ["gangExtraHealth"] = "Dodatkowe życie",
    ["gangXHP"] = "+%d HP",
    ["gangIncreasedArmor"] = "Zwiększony pancerz",
    ["gangXAP"] = "+%d AP",
    ["gangExtraArmor"] = "Dodatkowy pancerz",
    ["gangIncreasedSalary"] = "Increased Salary",
    ["gangExtraSalary"] = "Extra Salary",
    ["gangPermWeapon"] = "Pernamenta broń",
    ["gangWeapon"] = "Broń",
    ["gangBalanceFull"] = "Środki Gangu",
    ["gangMembersFull"] = "Członkowie Gangu",
    ["gangStorageFull"] = "Magazyn Gangu",
    ["gangItems"] = "Przedmioty",
    ["gangItem"] = "Przedmiot",
    ["gangLevel"] = "Poziom Gangu",
    ["gangInvite"] = "Zaproszenia gangu",
    ["gangInviteReceivedInbox"] = "Zostałeś zaproszony do gangu %s!",
    ["gangAssociationInvite"] = "Zaproszenie do sojuszu",
    ["gangAssociationInviteInbox"] = "Gang %s zaproponował sojusz '%s' z twoim gangiem!",
    ["gangAssociationCreated"] = "Sojusz stworzony",
    ["gangAssociationCreatedInbox"] = "Twój gang ma teraz sojusz '%s' z gangiem %s!",
    ["gangAssociationDissolved"] = "sojusz rozwiązany",
    ["gangAssociationDissolvedInbox"] = "Twój sojusz z gangiem %s został rozwiązany!",
    ["gangInboxAchievement"] = "Gang Achievement",
    ["gangInboxAchievementCompleted"] = "Twój gang zdobył '%s' osiągnięcie!",
    ["gangInboxAchievementCompletedReward"] = "Twój gang zdobył '%s' osiągnięcie, nagrody: %s!",
    ["gangExperienceFull"] = "Doświadczenie gangu",
    ["gangJobWhitelist"] = "Lista prac",
    ["gangJobs"] = "Prace",
    ["gangJobsSelect"] = "Wybierz drużyny, na których znajdują się gracze na białej liście.",
    ["gangStorageItems"] = "Przedmioty w magazynie",
    ["gangAllyRequest"] = "Czy na pewno chcesz poprosić o sojusz z tym gangiem?",
    ["gangWarRequest"] = "Czy napewno chcesz zacząć wojne z tym gangiem?",
    ["gangSetLevel"] = "Ustaw poziom",
    ["gangSetLevelQuery"] = "Jaki powinien być nowy poziom gangu?",
    ["gangSetLevelMsg"] = "Ustawiono poziom gangu z %s to %d!",
    ["gangAddExperience"] = "Dodaj XP",
    ["gangAddExperienceQuery"] = "How much experience would you like to add to the gang?",
    ["gangAddExperienceMsg"] = "Pomyśłnie dodano %s punktó XP do gangu %s!",
    ["gangSetBalance"] = "Ustaw środki",
    ["gangSetBalanceQuery"] = "Jakie powiiny być środki gangu?",
    ["gangSetBalanceMsg"] = "Zmieniono środki gangu z %s na %s!",
    ["gangAddBalance"] = "Dodaj środki",
    ["gangAddBalanceQuery"] = "Ile pieniędzy chciałeś dodać gangowi?",
    ["gangAddBalanceMsg"] = "Dodano %s pieniędzy do środków gangu %s!",
    ["gangViewMembers"] = "Zobacz członków",
    ["gangCantKickOwner"] = "Nie możesz wyrzucić właściciela gangu!",
    ["gangKickSuccessAdmin"] = "Pomyślnie wykopano członka gangu!",
    ["gangKickFailAdmin"] = "Niepowodzenie wyrzucania członka z gangu!",
    ["gangSetRankSuccessAdmin"] = "Ustawiono range członkowi gangu!",
    ["gangSetRankFailAdmin"] = "Nieudało się ustawić rangi członkowi gangu!",
    ["gangMemberAlreadyOwner"] = "Ten członek jest już włąścicielem gangu!",
    ["gangNotMember"] = "Ten gracz nie jest członkiem tego gangu!",
    ["gangOwnershipTransferedAdmin"] = "Pomyśłnie zmieniono właściciela gangu!",
    ["gangDeleteAdminQuery"] = "Usunięcia gangu nie można cofnąć, wpisz %s aby go usunąć.",
    ["gangDeleteSuccessAdmin"] = "Pomyślnie usunięto gang %s!",
    ["gangMenuBind"] = "Gang Menu Bind",
} )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/languages/bricks_gangs/russian.lua",[=[
BRICKS_SERVER.Func.AddLanguageStrings( "russian", {
    ["gang"] = "Банда",
    ["gangNew"] = "Создать банду",
    ["gangRequestCooldown"] = "Пожалуйста подождите, прежде чем запросить другие банды!",
    ["gangRequestDataCooldown"] = "Пожалуйста подождите, прежде чем запросить данную про банды!",
    ["gangNewUpgrade"] = "Новое улучшение",
    ["gangUpgradeTierEdit"] = "%s - Уровень %d",
    ["gangNewAchievement"] = "Новое достижение",
    ["gangNewTerritory"] = "Новая территория",
    ["gangRewardTime"] = "Время приза",
    ["gangRewardTimeQuery"] = "Как часто банда которая одержала терреторию, должна получать награды?",
    ["gangRewards"] = "Награды",
    ["gangNewLeaderboard"] = "Новое меню лидеров",
    ["gangRankQuery"] = "Какой ранг вы хотели бы установить?",
    ["gangPlayerAlreadyRank"] = "Данный игрок уже имеет данный ранг!",
    ["gangInvalidRank"] = "Неверный ранг.",
    ["gangKick"] = "Выгнать",
    ["gangKickConfirm"] = "Вы уверены что хотите выгнать данного игрока?",
    ["gangSetOwner"] = "Установить владельца",

    ["gangInbox"] = "Криминальная почта",
    ["gangNoNotifications"] = "У вас нет новых уведомлений!",
    ["gangTimeAgo"] = "%s назад",
    ["gangNotification"] = "новое уведомление",
    ["gangNotificationHeader"] = "Какой будет заголовок уведомления?",
    ["gangAdminNotification"] = "Админское уведомление",
    ["gangNotificationBody"] = "Что вы напишите в основной части уведомления?",
    ["gangAdminNotificationSent"] = "Админское уведомление отправлено %s!",

    ["gangVariables"] = "Вариации Банды",
    ["gangUpgrades"] = "Улучшение банды",
    ["gangAchievements"] = "Достижения банды",
    ["gangTerritories"] = "Территория банды",
    ["gangLeaderboards"] = "Доска лидеров",

    ["gangClaimedAchievement"] = "Успешно, получено достижение!",
    ["gangAlreadyAssociation"] = "Ваша банда уже имеет такой тип связи с другой бандой!",
    ["gangAlreadySentAssociation"] = "Ваша банда уже отправила им приглашение, в ассоциацию!",
    ["gangAssociationSent"] = "Приглашение ассоциации отправлено!",
    ["gangAssociationAccepted"] = "Приглашение ассоциации принято!",
    ["gangNoAssociation"] = "Ваша банда не имеет никакого отношения к этой банде!",
    ["gangAssociationDissolved"] = "Ассоциация распущена!",

    ["gangOwner"] = "Владелец",
    ["gangOfficer"] = "Офицер",
    ["gangMember"] = "Участник",

    ["gangCannotDeposit"] = "Вы не можете положить это оружие!",
    ["gangStorageFullError"] = "Хранилище банды переполнено!",
    ["gangDepositedItem"] = "Вы поклали предмет в хранилище банды!",
    ["gangDroppedItem"] = "Выброшено 1 предмет из вашего хранилища банды.",
    ["gangUsedItem"] = "Использован 1 предмет из вашего хранилища банды.",
    ["gangCantUse"] = "Вы не можете использовать это!",

    ["gangKicked"] = "Вас выгнали из банды %s!",
    ["gangAlreadyIn"] = "Вы уже в банде!",
    ["gangNameLength"] = "Название банды не может быть длиннее %d символов!",
    ["gangIconLength"] = "URL значка банды не может быть длиннее %d символов!",
    ["gangCreatedFor"] = "Ваша новая банда была создана для %s!",
    ["gangCreated"] = "Ваша банда создана!",
    ["gangCreationNoMoney"] = "Вам не хватает денег, вам нужно %s!",
    ["gangWaitBeforeSaving"] = "Пожалуйста, подождите %d секунд, прежде чем сохранить изменения!",
    ["gangRolesUpdated"] = "Ранги банды обновлены!",
    ["gangCannotTarget"] = "Вы не можете трогать его!",
    ["gangRankNotExists"] = "Данный ранг не найден!",
    ["gangCantPromote"] = "Вы не можете повысить кого-либо на уровень выше, или такой же как у вас!",
    ["gangRankSet"] = "Ранг успешно установлен!",
    ["gangRankSetFail"] = "Не удалось установить ранг!",
    ["gangSettingsUpdated"] = "Настройки банды обновлены!",
    ["gangPlayerKicked"] = "Удачно выгнан %s с вашей банды!",
    ["gangPlayerKickError"] = "Ошибка при изгнании учасника!",
    ["gangWaitBeforeInvite"] = "Пожалуйста, подождите 5 секунд прежде чем пригласить другого игрока!",
    ["gangPlayerOffline"] = "Этот игрок больше не в сети!",
    ["gangPlayerAlreadyInvited"] = "Этот игрок уже имеет активное приглашение!",
    ["gangPlayerInvited"] = "Вы пригласили, %s в вашу банду!",
    ["gangInviteReceived"] = "Вы были приглашены в банду %s! Введите !gang дабы принять.",
    ["gangLeaveCurrent"] = "Вы должны покинуть свою текущую банду в первую очередь!",
    ["gangReachedMemberLimit"] = "Банда достигла предела своих участников!",
    ["gangJoined"] = "Успешно вступили в %s!",
    ["gangNotEnoughMoney"] = "Вам не хватает денег!",
    ["gangDepositedMoney"] = "Вы успешно внесли %s в вашу банду!",
    ["gangWithdrewMoney"] = "Вы успешно сняли %s с вашей банды!",
    ["gangDisbanded"] = "Ваша банда успешно распущена %s!",
    ["gangOwnershipTransfered"] = "Успешно передано право владения банды с %s на %s!",
    ["gangLeft"] = "Вы покинули %s!",

    ["gangTerritoryCaptured"] = "Ваша банда захватила %s территорию!",
    ["gangIncorrectLevel"] = "Ваша банда не имеет нужный уровень, чтобы купить это обновление!",
    ["gangIncorrectGroup"] = "Вы не подходящая группа, чтобы купить это обновление!",
    ["gangUpgradeBought"] = "Обновление куплено для банды %s!",
    ["gangNotEnoughFunds"] = "У вашей банды недостаточно средств для покупки этого улучшения!",

    ["gangAddAchievement"] = "Добавить достижение",
    ["gangNewAchievementType"] = "Каким должен быть новый тип достижений?",
    ["gangAddLeaderboard"] = "Добавить таблицу лидеров",
    ["gangNewLeaderboardType"] = "Каким должен быть новый тип таблицы лидеров??",
    ["gangAddTerritory"] = "Добавить территорию",
    ["gangAddTier"] = "Добавить уровень",
    ["gangTierX"] = "Уровень %d",
    ["gangNewUpgradeType"] = "Каким должен быть новый тип улучшения?",
    ["gangNewUpgradeDesc"] = "Новое описание улучшения.",

    ["gangDepositMenu"] = "Меню депозита",
    ["gangDepositInventoryQuery"] = "Вы хотите внести депозит %s с вашего инвентаря?",
    ["gangDepositPlayerQuery"] = "Вы хотите внести депозит %s с вашего владения?",
    ["gangNoDepositItems"] = "У вас нет предметов, которые можно сдать на в хранилище банды!",

    ["gangMenu"] = "Меню банды",
    ["gangNone"] = "Нет банды",
    ["gangID"] = "ID: %d",
    ["gangDashboard"] = "Управление",
    ["gangMembers"] = "Участники",
    ["gangStorage"] = "Хранилище",
    ["gangUpgrades"] = "Улучшения",
    ["gangBalance"] = "Баланс",
    ["gangAchievements"] = "Достижения",
    ["gangAssociations"] = "Ассоциации",
    ["gangLeaderboards"] = "Таблица лидеров",
    ["gangTerritories"] = "Территории",
    ["gangRanks"] = "Ранги",
    ["gangCreate"] = "Создать банду",
    ["gangProgress"] = "Прогресс: %s",

    ["gangNoneFound"] = "По вашему запросу ничего не найдено.",
    ["gangMemberCount"] = "%d/%d Участники",
    ["gangFailedToLoad"] = "Произошла ошибка при загрузке данных!",
    ["gangSetRank"] = "Установить ранг",
    ["gangDissolveAssociation"] = "Хотели бы вы расторгнуть эту ассоциацию??",
    ["gangAssociationStatus"] = "Статус: %s",
    ["gangNeutral"] = "Нейтрально",
    ["gangCreateString"] = "Создать банду для %s",
    ["gangName"] = "Название:",
    ["gangIcon"] = "URL Значка:",
    
    ["gangInformation"] = "ИНФОРМАЦИЯ О БАНДЕ",
    ["gangChat"] = "ЧАТ БАНДЫ",
    ["gangMessage"] = "Сообщение банды",
    ["gangActions"] = "ДЕЙСТВИЯ БАНДЫ",
    ["gangDepositMoney"] = "Внести деньги",
    ["gangDepositMoneyQuery"] = "Сколько бы вы хотели внести на депозит?",
    ["gangDepositMoneyLess"] = "Вы не можете внести депозит меньше, чем %s!",
    ["gangDepositMoneyMuch"] = "Баланс вашей банды не может вместить так много, вы должны улучшить хранилище баланса!",
    ["gangWithdrawMoney"] = "Снять деньги",
    ["gangWithdrawMoneyQuery"] = "Сколько бы вы хотели снять?",
    ["gangWithdrawMoneyLess"] = "Вы не можете снять меньше, чем %s!",
    ["gangWithdrawMoneyMuch"] = "Вашей банде не хватает средств!",
    ["gangInvitePlayer"] = "Пригласить игрока",
    ["gangInvitePlayerQuery"] = "Какого игрока вы бы хотели пригласить?",
    ["gangDisband"] = "Распустить банду",
    ["gangDisbandQuery"] = "Удаление вашей банды не может быть отменено, введите %s дабы удалить банду.",
    ["gangTransfer"] = "Передать права на банду",
    ["gangTransferQuery"] = "Кому бы вы хотели передать права банды?",
    ["gangLeave"] = "Покинуть банду",
    ["gangLeaveQuery"] = "Вы уверены, что хотите покинуть эту банду??",
    ["gangMemberUpper"] = "УЧАСТНИКИ БАНДЫ",
    ["gangHighestRank"] = "Наивысший ранг",
    ["gangLowestRank"] = "Самый низкий ранг",

    ["gangUnsavedChanges"] = "Внимание! У вас есть несохраненные изменения.",
    ["gangSaveChanges"] = "Сохранить изменения",
    ["gangReset"] = "Сбросить",
    ["gangRanksUpper"] = "РАНГИ БАНДЫ",
    ["gangNewRank"] = "Новый ранг",
    ["gangRankName"] = "Название ранга",
    ["gangRankColor"] = "Цвет ранга",
    ["gangClearPerms"] = "Очистить права",
    ["gangDeleteRank"] = "Удалить ранг",
    ["gangDeleteRankQuery"] = "Вы уверены, что хотите удалить этот ранг?",

    ["gangStorageUpper"] = "ХРАНИЛИЩЕ БАНДЫ",
    ["gangStorageProgress"] = "Заполненость %d/%d",
    ["gangClaimed"] = "Создано",
    ["gangUnclaimed"] = "Не создано",
    ["gangClaimedAgo"] = "Создано %s назад",
    ["gangRewardsEvery"] = "Учитывая каждый %s",
    ["gangBuyUpgrade"] = "Вы хотите купить это обновление для %s?",
    ["gangUpgradeTier"] = "Уровень улучшения %d/%d",
    ["gangCurrent"] = "Текущий уровень: %s",
    ["gangNext"] = "Следующий уровень: %s",

    ["gangTerritoryUpper"] = "ТЕРРИТОРИИ",
    ["gangCaptured"] = "ЗАХВАЧЕНО",
    ["gangTerritoryAlready"] = "Ваша банда уже захватила эту территорию!",
    ["gangCaptureFail"] = "Вы отошли слишком далеко или погибли, захват не удался!",
    ["gangTerritoryPlaced"] = "Территория успешно размещена.",
    ["gangInvalidTerritory"] = "Неверная территория, выберите действительную из меню инструментов.",
    ["gangTerritoryRemoved"] = "Территория успешно удалена.",
    ["gangTerritoryRemoveFail"] = "Вы можете использовать этот инструмент только для удаления/создания территорий.",
    ["gangTerritoryDesc"] = "Размещает и удаляет территории с Easy RP - Familles. Щелкните левой кнопкой мыши - поместите, щелкните правой кнопкой мыши - удалите.",
    ["gangTerritory"] = "ТЕРРИТОРИЯ",
    ["gangTerritoryPlacer"] = "Место территории",
    ["gangTerritoryDescSmall"] = "Размещает и удаляет территории с сервера Брик.",
    ["gangTerritoryInstructions"] = "Левый клик - разместить, правый клик - удалить.",

    ["gangSettings"] = "Настройки",
    ["gangManagement"] = "Управление",
    ["gangChatLower"] = "Чат банды",
    ["gangDepositItems"] = "Депозит предметами",
    ["gangWithdrawItems"] = "Забрать предметы",
    ["gangViewStorage"] = "Посмотреть хранилище",
    ["gangEditRoles"] = "Изменить ранги",
    ["gangEditSettings"] = "Изменить настройки",
    ["gangInvitePlayers"] = "Пригласить игроков",
    ["gangKickPlayers"] = "Выгнать игроков",
    ["gangChangeRank"] = "Изменить ранг игрока",
    ["gangPurchaseUpgrades"] = "Купить улучшение",
    ["gangAcceptDeclineInbox"] = "Принять или отклонить входящие уведомления",
    ["gangAssociationSend"] = "Отправить запросы на ассоциацию",
    ["gangAssociationAccept"] = "Принять запросы на ассоциацию",
    ["gangSendChatMessages"] = "Отправить сообщение в чат",
    ["gangMaxMembers"] = "Макс. Участников",
    ["gangMaxBalance"] = "Макс. Баланс",
    ["gangStorageSlots"] = "Слоты хранилища",
    ["gangXSlots"] = "%d Слотов",
    ["gangSlots"] = "Слотов",
    ["gangIncreasedHealth"] = "Увеличение здоровья",
    ["gangExtraHealth"] = "Дополнительное здоровье",
    ["gangXHP"] = "+%d ХП",
    ["gangIncreasedArmor"] = "Усиленная броня",
    ["gangXAP"] = "+%d ЗАЩИТЫ",
    ["gangExtraArmor"] = "Дополнительная броня",
    ["gangIncreasedSalary"] = "Увеличение зарплаты",
    ["gangExtraSalary"] = "Дополнительная зарплата",
    ["gangPermWeapon"] = "Вечное оружие",
    ["gangWeapon"] = "Оружие",
    ["gangBalanceFull"] = "Баланс банды",
    ["gangMembersFull"] = "Участники банды",
    ["gangStorageFull"] = "Хранилище банды",
    ["gangItems"] = "Предметы",
    ["gangItem"] = "Предмет",
    ["gangLevel"] = "Уровень банды",
    ["gangInvite"] = "Пригласить в банду",
    ["gangInviteReceivedInbox"] = "Вас пригласили вступить в банду %s!",
    ["gangAssociationInvite"] = "Приглашение ассоциации",
    ["gangAssociationInviteInbox"] = "Банда %s запросила ассоциацию '%s' с вашей бандой!",
    ["gangAssociationCreated"] = "Ассоциация создана",
    ["gangAssociationCreatedInbox"] = "Ваша банда теперь имеет ассоциацию '%s' с бандой %s!",
    ["gangAssociationDissolved"] = "Ассоциация распущена",
    ["gangAssociationDissolvedInbox"] = "Ваша связь с бандой %s распущена!",
    ["gangInboxAchievement"] = "Достижение банды",
    ["gangInboxAchievementCompleted"] = "Ваша банда завершила '%s' достижение!",
    ["gangInboxAchievementCompletedReward"] = "Ваша банда завершила '%s' достижение, ваша награда: %s!",
    ["gangExperienceFull"] = "Опыт банды",
    ["gangJobWhitelist"] = "Белый список профессий",
    ["gangJobs"] = "Работы",
    ["gangJobsSelect"] = "Выберите команды, в которых игроки занесены в белый список.",
    ["gangStorageItems"] = "Хранение предметов",
    ["gangAllyRequest"] = "Вы уверены, что хотите запросить союз с этой бандой?",
    ["gangWarRequest"] = "Вы уверены, что хотите запросить войну с этой бандой?",
    ["gangSetLevel"] = "Установить уровень",
    ["gangSetLevelQuery"] = "Каким должен быть новый уровень банды?",
    ["gangSetLevelMsg"] = "Успешно установлен уровень банды с %s на %d!",
    ["gangAddExperience"] = "Добавить опыт",
    ["gangAddExperienceQuery"] = "Какой опыт вы бы хотели добавить в банду?",
    ["gangAddExperienceMsg"] = "Успешно добавил %s опыта в банду %s!",
    ["gangSetBalance"] = "Установить баланс",
    ["gangSetBalanceQuery"] = "Каким должен быть новый баланс банды?",
    ["gangSetBalanceMsg"] = "Успешно установлен баланс банды с %s на %s!",
    ["gangAddBalance"] = "Добавить баланс",
    ["gangAddBalanceQuery"] = "Сколько денег вы хотели бы добавить на баланс банды?",
    ["gangAddBalanceMsg"] = "Успешно добавлено %s баланс для банды %s!",
    ["gangViewMembers"] = "Просмотр участников",
    ["gangCantKickOwner"] = "Вы не можете выгнать владельца банды!",
    ["gangKickSuccessAdmin"] = "Успешно выгнали участника из банды!",
    ["gangKickFailAdmin"] = "Не удалось выгнать участника из банды!",
    ["gangSetRankSuccessAdmin"] = "Успешно установить ранг участника!",
    ["gangSetRankFailAdmin"] = "Не удалось установить ранг участника!",
    ["gangMemberAlreadyOwner"] = "Этот участник уже является владельцем этой банды!",
    ["gangNotMember"] = "Этот игрок не является участником этой банды!",
    ["gangOwnershipTransferedAdmin"] = "Успешно переданы права на банду!",
    ["gangDeleteAdminQuery"] = "Удаление банды не может быть отменено, введите %s дабы удалить.",
    ["gangDeleteSuccessAdmin"] = "Успешно удалили банду %s!",
    ["gangMenuBind"] = "Хоткей(Бинд) для меню банды",
} )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/languages/bricks_gangs/turkish.lua",[=[
BRICKS_SERVER.Func.AddLanguageStrings( "turkish", {
    ["gang"] = "Çete",
    ["gangNew"] = "Yeni Çete",
    ["gangRequestCooldown"] = "Daha fazla çete için lütfen bekleyiniz!",
    ["gangRequestDataCooldown"] = "Başka bi çete hakkında veri edinmek için lütfen biraz bekleyiniz!",
    ["gangNewUpgrade"] = "Yeni Geliştirme",
    ["gangUpgradeTierEdit"] = "%s - Seviye %d",
    ["gangNewAchievement"] = "Yeni Başarı",
    ["gangNewTerritory"] = "Yeni Bölge",
    ["gangRewardTime"] = "Ödül Zamanı",
    ["gangRewardTimeQuery"] = "Ele geçiren çete ne kadar kazansın?",
    ["gangRewards"] = "Ödüller",
    ["gangNewLeaderboard"] = "Yeni Liderlik Tablosu",
    ["gangRankQuery"] = "Hangi rütbeye ayarlamak istiyorsun?",
    ["gangPlayerAlreadyRank"] = "Bu oyuncu zaten bu rütbeye sahip!",
    ["gangInvalidRank"] = "Geçersiz rütbe.",
    ["gangKick"] = "At",
    ["gangKickConfirm"] = "Bu üyeyi atmak istediğine emin misin?",
    ["gangSetOwner"] = "Sahip Ayarla",

    ["gangInbox"] = "ÇETE KUTUSU",
    ["gangNoNotifications"] = "Hiç bildiriminiz yok!",
    ["gangTimeAgo"] = "%s geçe",
    ["gangNotification"] = "Çete Bildirimleri",
    ["gangNotificationHeader"] = "Baştaki bildirim ne olsun?",
    ["gangAdminNotification"] = "Admin Bildirimi",
    ["gangNotificationBody"] = "Ana bildirimler neler olsun?",
    ["gangAdminNotificationSent"] = "Admin çete bildirimleri %s'ya gönderildi!",

    ["gangVariablesFull"] = "Çete Değişkenleri",
    ["gangUpgradesFull"] = "Çete Geliştirmeleri",
    ["gangAchievementsFull"] = "Çete Başvuruları",
    ["gangTerritoriesFull"] = "Çete Bölgeleri",
    ["gangLeaderboardsFull"] = "Çete Liderlik Tablosu",

    ["gangClaimedAchievement"] = "Başarım ödülleri alındı!",
    ["gangAlreadyAssociation"] = "Başka bir çeteyle böyle bir tür bağlantıya sahipsiniz!",
    ["gangAlreadySentAssociation"] = "Çeten zaten diğer çeteye bir bağlantı isteği attı!",
    ["gangAssociationSent"] = "Bağlantı isteği atıldı!",
    ["gangAssociationAccepted"] = "Bağlantı isteği kabul edildi!",
    ["gangNoAssociation"] = "Çeten bu çete ile bağlantı içerisinde değil!",
    ["gangAssociationDissolved"] = "Bağlantınız bitirildi!",

    ["gangOwner"] = "Sahip",
    ["gangOfficer"] = "Subay",
    ["gangMember"] = "Üye",

    ["gangCannotDeposit"] = "Bu silahı depolayamazsın!",
    ["gangStorageFullError"] = "Çetenizin deposu full!",
    ["gangDepositedItem"] = "Çetenizin deposuna bir eşya koydun!",
    ["gangDroppedItem"] = "Çetenin deposundan 1 tane eşya bıraktınız.",
    ["gangUsedItem"] = "Çetenin deposundan eşya kullandın.",
    ["gangCantUse"] = "Bunu kullanamazsın!",

    ["gangKicked"] = "%s çetesinden atıldın!",
    ["gangAlreadyIn"] = "Zaten bir çetede bulunuyorsun!",
    ["gangNameLength"] = "Çete ismi %d karakterden fazla olamaz!",
    ["gangIconLength"] = "Çete ikonunun URL'si %d karakterden fazla olamaz!",
    ["gangCreatedFor"] = "Yeni çeten %s karşılığında kuruldu!",
    ["gangCreated"] = "Yeni çeten kuruldu!",
    ["gangCreationNoMoney"] = "Yeterli paran yok, %s'a ihtiyacın var!",
    ["gangWaitBeforeSaving"] = "Ayarları kaydetmek için lütfen %d dakika bekleyin!",
    ["gangRolesUpdated"] = "Çete Rolleri Güncellendi!",
    ["gangCannotTarget"] = "Bu oyuncuyu hedef alamazsın!",
    ["gangRankNotExists"] = "Bu rütbe bulunmamakta!",
    ["gangCantPromote"] = "Başka birini kendinden daha yüksek bir rütbeye çıkartamazsın!",
    ["gangRankSet"] = "Rütbe başarıyla ayarlandı!",
    ["gangRankSetFail"] = "Rütbe ayarlanırken ahta çıktı!",
    ["gangSettingsUpdated"] = "Çete ayarları güncellendi!",
    ["gangPlayerKicked"] = "%s'yı çeteden kovdun!",
    ["gangPlayerKickError"] = "Çete üyesini atarken hata oluştu!",
    ["gangWaitBeforeInvite"] = "Diğer oyuncuları davet etmeden önce 5 saniye bekleyin!",
    ["gangPlayerOffline"] = "Bu oyuncu çevrimiçi değil!",
    ["gangPlayerAlreadyInvited"] = "Bu oyuncu zaten davet edildi!",
    ["gangPlayerInvited"] = "%s'yı çetene davet ettin!",
    ["gangInviteReceived"] = "%s çetesine davet edildin! !gang yazarak kabul et.",
    ["gangLeaveCurrent"] = "İlk başta şu anki çetenden ayrılman lazım!",
    ["gangReachedMemberLimit"] = "Çeten üye limitine ulaştı!",
    ["gangJoined"] = "%s'ya başarıyla katıldın!",
    ["gangNotEnoughMoney"] = "Yeterli paran yok!",
    ["gangDepositedMoney"] = "%s'yı çetene depoladın!",
    ["gangWithdrewMoney"] = "%s'yı çetenden çektin!",
    ["gangDisbanded"] = "%s'yı dağıttın!",
    ["gangOwnershipTransfered"] = "%s'nın sahipliğini başarıyla %s'ya aktardın!",
    ["gangLeft"] = "%s'dan ayrıldın!",

    ["gangTerritoryCaptured"] = "Çeten %s bölgesini ele geçirdi!",
    ["gangIncorrectLevel"] = "Çeten bu geliştirmeyi almak için yeterli seviyeye sahip değil!",
    ["gangIncorrectGroup"] = "Bu güncellemeyi almak için doğru grupta değilsin!",
    ["gangUpgradeBought"] = "Geliştirme %s karşılığında alındı!",
    ["gangNotEnoughFunds"] = "Çetenin bu geliştirmeye yetecek parası yok!",

    ["gangAddAchievement"] = "Başarım Ekle",
    ["gangNewAchievementType"] = "Başarımın türü ne olsun?",
    ["gangAddLeaderboard"] = "Liderlik Tahtası Ekle",
    ["gangNewLeaderboardType"] = "Liderlik Tablosunun türü ne olsun?",
    ["gangAddTerritory"] = "Bölge Ekle",
    ["gangAddTier"] = "Seviye Ekle",
    ["gangTierX"] = "Aşama %d",
    ["gangNewUpgradeType"] = "Yeni güncelleme türü ne olsun?",
    ["gangNewUpgradeDesc"] = "Yeni güncelleme açıklaması.",

    ["gangDepositMenu"] = "Çete Depolama Menüsü",
    ["gangDepositInventoryQuery"] = "%s'yı envanterinden buraya depolamak istediğine emin misin?",
    ["gangDepositPlayerQuery"] = "Oyuncunun ekipmanlarından %s'yı depolamak istediğine emin misin?",
    ["gangNoDepositItems"] = "Depolayılacak herhangi bir ekipmana sahip değilsin!",

    ["gangMenu"] = "Çete Menüsü",
    ["gangNone"] = "Çete Yok",
    ["gangID"] = "Kimlik: %d",
    ["gangDashboard"] = "Gösterge Tablosu",
    ["gangMembers"] = "Üyeler",
    ["gangStorage"] = "Depo",
    ["gangUpgrades"] = "Geliştirmeler",
    ["gangBalance"] = "Bakiye",
    ["gangAchievements"] = "Başarımlar",
    ["gangAssociations"] = "Bağlantılar",
    ["gangLeaderboards"] = "Liderlik Tabloları",
    ["gangTerritories"] = "Bölgeler",
    ["gangRanks"] = "Rütbeler",
    ["gangCreate"] = "Çete Oluştur",
    ["gangProgress"] = "İlerleme: %s",

    ["gangNoneFound"] = "Aradığın çete bulunamadı.",
    ["gangMemberCount"] = "%d/%d Üye",
    ["gangFailedToLoad"] = "Çete verisi yüklenirken hata oluştu!",
    ["gangSetRank"] = "Rütbe ayarla",
    ["gangDissolveAssociation"] = "Bu bağlantıyı bozmak istediğine emin misin?",
    ["gangAssociationStatus"] = "Durum: %s",
    ["gangNeutral"] = "Nötr",
    ["gangCreateString"] = "%s karşılığında çete kur",
    ["gangName"] = "Çete İsmi:",
    ["gangIcon"] = "Ikon URL'si:",
    
    ["gangInformation"] = "ÇETE BİLGİSİ",
    ["gangChat"] = "ÇETE SOHBETİ",
    ["gangMessage"] = "Çeteye Mesaj Gönder",
    ["gangActions"] = "ÇETE EYLEMLERİ",
    ["gangDepositMoney"] = "Para depola",
    ["gangDepositMoneyQuery"] = "Ne kadar depolamak istiyorsun?",
    ["gangDepositMoneyLess"] = "%s'nın altında bir miktar depolayamazsın!",
    ["gangDepositMoneyMuch"] = "Çete bu kadar bakiyeyi taşıyamaz, bakiyenin deposunu geliştirmen lazım!",
    ["gangWithdrawMoney"] = "Para çek",
    ["gangWithdrawMoneyQuery"] = "Ne kadar çekmek istiyorsun?",
    ["gangWithdrawMoneyLess"] = "%s'nın altında bir miktar çekemezsin!",
    ["gangWithdrawMoneyMuch"] = "Çeten yeterli paraya sahip değil!",
    ["gangInvitePlayer"] = "Oyuncu davet et",
    ["gangInvitePlayerQuery"] = "Kimi davet etmek istiyorsun?",
    ["gangDisband"] = "Çeteyi dağıt",
    ["gangDisbandQuery"] = "Çeteyi silersen birdaha geri getiremezsin, %s yazarak silebilirsin.",
    ["gangTransfer"] = "Sahipliği aktar",
    ["gangTransferQuery"] = "Sahipliği kime aktarmak istiyorsun?",
    ["gangLeave"] = "Çeteden ayrıl",
    ["gangLeaveQuery"] = "Bu çeteden ayrılmak istediğine emin misin?",
    ["gangMemberUpper"] = "ÇETE ÜYELERİ",
    ["gangHighestRank"] = "En Yüksek Rütbe",
    ["gangLowestRank"] = "En Düşük Rütbe",

    ["gangUnsavedChanges"] = "Uyarı! Kaydedilmemiş değişiklikler bulunmakta.",
    ["gangSaveChanges"] = "Değişiklikleri Kaydet",
    ["gangReset"] = "Sıfırla",
    ["gangRanksUpper"] = "ÇETE RÜTBELERİ",
    ["gangNewRank"] = "Yeni Rütbe",
    ["gangRankName"] = "Rütbe İsmi",
    ["gangRankColor"] = "Rütbe Rengi",
    ["gangClearPerms"] = "İzinleri Temizle",
    ["gangDeleteRank"] = "Rütbeyi Sil",
    ["gangDeleteRankQuery"] = "Bu rütbyi silmek istediğine emin misin?",

    ["gangStorageUpper"] = "ÇETE DEPOSU",
    ["gangStorageProgress"] = "Depo %d/%d",
    ["gangClaimed"] = "Alınmış",
    ["gangUnclaimed"] = "Alınmamış",
    ["gangClaimedAgo"] = "%s önce alınmış",
    ["gangRewardsEvery"] = "Bütün %s'lara verildi",
    ["gangBuyUpgrade"] = "Bu geliştirmeyi %s fiyatına almak istediğine emin misin?",
    ["gangUpgradeTier"] = "Gelişme Aşaması %d/%d",
    ["gangCurrent"] = "Şu Anki: %s",
    ["gangNext"] = "Sonraki Aşama: %s",

    ["gangTerritoryUpper"] = "BÖLGE",
    ["gangCaptured"] = "ELE GEÇİRİLMİŞ",
    ["gangTerritoryAlready"] = "Çeten zaten bu bölgeyi ele geçirmiş durumda!",
    ["gangCaptureFail"] = "Bölgeden çok uzaklaştın veya öldün, ele geçirme iptal!",
    ["gangTerritoryPlaced"] = "Bölge başarıyla yerleştirildi.",
    ["gangInvalidTerritory"] = "Geçersiz bölge, aletler menüsünden geçerli birini seçiniz.",
    ["gangTerritoryRemoved"] = "Bölge başarıyla kaldırıldı.",
    ["gangTerritoryRemoveFail"] = "Bu aleti sadece bölge kaldırma/oluşturma işlemlerinde kullanabilirsin.",
    ["gangTerritoryDesc"] = "Sunucuya Bölge Ekleme ve Kaldırma İşlemlerini Yapar, Sol Tık - yerleştir, Sağ Tık - kaldır.",
    ["gangTerritory"] = "Bölge",
    ["gangTerritoryPlacer"] = "Bölge yerleştiricisi",
    ["gangTerritoryDescSmall"] = "Sunucuya bölge yerleştirip kaldırtır.",
    ["gangTerritoryInstructions"] = "Sol Tık - yerleştir, Sağ Tık - kaldır.",

    ["gangSettings"] = "Ayarlar",
    ["gangManagement"] = "Yönetim",
    ["gangChatLower"] = "Çete Sohbeti",
    ["gangDepositItems"] = "Eşya depola",
    ["gangWithdrawItems"] = "Eşya çek",
    ["gangViewStorage"] = "Depoyu görüntüle",
    ["gangEditRoles"] = "Rolleri düzenle",
    ["gangEditSettings"] = "Ayarları düzenle",
    ["gangInvitePlayers"] = "Oyuncu davet et",
    ["gangKickPlayers"] = "Oyuncu at",
    ["gangChangeRank"] = "Oyuncuların' rütbesini değiştir",
    ["gangPurchaseUpgrades"] = "Geliştirme satın al",
    ["gangAcceptDeclineInbox"] = "Gelen kutusu bildirimlerini Kabul Et/Reddet",
    ["gangAssociationSend"] = "Bağlantı isteklerini gönder",
    ["gangAssociationAccept"] = "Bağlantı isteklerini kabul et",
    ["gangSendChatMessages"] = "Sohbet mesajı gönder",
    ["gangMaxMembers"] = "Maksimum Üye",
    ["gangMaxBalance"] = "Maksimum Bakiye",
    ["gangStorageSlots"] = "Depo Yuvaları",
    ["gangXSlots"] = "%d Yuva",
    ["gangSlots"] = "Yuvalar",
    ["gangIncreasedHealth"] = "Arttırılmış Sağlık",
    ["gangExtraHealth"] = "Ekstra Sağlık",
    ["gangXHP"] = "+%d SP",
    ["gangIncreasedArmor"] = "Yükseltilmiş Zırh",
    ["gangXAP"] = "+%d ZP",
    ["gangExtraArmor"] = "Ekstra Zırh",
    ["gangIncreasedSalary"] = "Arttırılmış Maaş",
    ["gangExtraSalary"] = "Ekstra Maaş",
    ["gangPermWeapon"] = "Kalıcı Silah",
    ["gangWeapon"] = "Silah",
    ["gangBalanceFull"] = "Çete Bakiyesi",
    ["gangMembersFull"] = "Çete Üyeleri",
    ["gangStorageFull"] = "Çete Deposu",
    ["gangItems"] = "Eşyalar",
    ["gangItem"] = "Eşya",
    ["gangLevel"] = "Çete Seviyesi",
    ["gangInvite"] = "Çete Daveti",
    ["gangInviteReceivedInbox"] = "%s çetesine davet edildin!",
    ["gangAssociationInvite"] = "Bağlantı Daveti",
    ["gangAssociationInviteInbox"] = "Çeten %s '%s' ile bağlantı kurmak için istek atmış bulunmakta!",
    ["gangAssociationCreated"] = "Bağlantı Kuruldu",
    ["gangAssociationCreatedInbox"] = "Çeten artık '%s' ile %s çetesiyle bağlantı içinde!",
    ["gangAssociationDissolved"] = "Bağlantı Bitirildi",
    ["gangAssociationDissolvedInbox"] = "%s çetesiyle olan bağlantın bozuldu!",
    ["gangInboxAchievement"] = "Çete Başarımları",
    ["gangInboxAchievementCompleted"] = "Çeten '%s' başarımını bitirdi!",
    ["gangInboxAchievementCompletedReward"] = "Çeten '%s' başarımını bitirdi, ödüller: %s!",
    ["gangExperienceFull"] = "Çete Tecrübesi",
    ["gangJobWhitelist"] = "Meslek Beyaz Listesi",
    ["gangJobs"] = "Meslekler",
    ["gangJobsSelect"] = "Beyaz Listeye alınacak meslekleri seçiniz.",
    ["gangStorageItems"] = "Depo Eşyaları",
    ["gangAllyRequest"] = "Bu çete ile dost olmak istiyor musun?",
    ["gangWarRequest"] = "Bu çeteyle savşa girmek istiyor musun?",
    ["gangSetLevel"] = "Seviye Ayarla",
    ["gangSetLevelQuery"] = "Çetenin yeni seviyesi ne olsun?",
    ["gangSetLevelMsg"] = "Çetenin seviyesini %s'dan %d'ya ayarladın!",
    ["gangAddExperience"] = "Tecrübe Puanı Ekle",
    ["gangAddExperienceQuery"] = "Çeteye ne kadar TP eklensin?",
    ["gangAddExperienceMsg"] = "%s tecrübe puanı başarıyla %s çetesine verildi!",
    ["gangSetBalance"] = "Bakiye ayarla",
    ["gangSetBalanceQuery"] = "Çetenin yeni bakiyesi ne olarak ayarlansın?",
    ["gangSetBalanceMsg"] = "Çetenin yeni bakiyesi %s'dan %s'ya ayarlandı!",
    ["gangAddBalance"] = "Bakiye Ekle",
    ["gangAddBalanceQuery"] = "Çetenin bakiyesine ne kadar para eklemek istiyorsun?",
    ["gangAddBalanceMsg"] = "%s miktarda para başarıyla %s çetesine eklendi!",
    ["gangViewMembers"] = "Üyeleri Göster",
    ["gangCantKickOwner"] = "Çetenin sahibin atamazsın!",
    ["gangKickSuccessAdmin"] = "Üye çeteden başarıyla kovuldu!",
    ["gangKickFailAdmin"] = "Üye çeteden atılırken hata oluşturdu!",
    ["gangSetRankSuccessAdmin"] = "Üyenin rütbesi ayarlandı!",
    ["gangSetRankFailAdmin"] = "Üyenin rütbesi ayarlanırken bir hata oluştu!",
    ["gangMemberAlreadyOwner"] = "Bu üye zaten çetenin kurucusu!",
    ["gangNotMember"] = "Bu oyuncu çetenin bir üyesi değil!",
    ["gangOwnershipTransferedAdmin"] = "Çete sahipliği başarıyla aktarıldı!",
    ["gangDeleteAdminQuery"] = "Çete silme işlemi geri alınamaz, %s yazarak sil.",
    ["gangDeleteSuccessAdmin"] = "%s çetesi başarıyla silindi!",
    ["gangMenuBind"] = "Çete Menüsü Atama",

    ["gangTerritoryBeingCaptured"] = "Çetenin bölgesi olan %s ele geçiriliyor!",
} )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/languages/bricks_gangs/ukrainian.lua",[=[
BRICKS_SERVER.Func.AddLanguageStrings( "ukrainian", {
    ["gang"] = "Банда",
    ["gangNew"] = "Створити банду",
    ["gangRequestCooldown"] = "Будь Ласка зачекайте, перед тим запросити другие банди!",
    ["gangRequestDataCooldown"] = "Будь Ласка зачекайте, перед тим запросити данную про банди!",
    ["gangNewUpgrade"] = "Нове улучшение",
    ["gangUpgradeTierEdit"] = "%s - Лвл %d",
    ["gangNewAchievement"] = "Нове досягненя",
    ["gangNewTerritory"] = "Нове Тереторiя",
    ["gangRewardTime"] = "Время приза",
    ["gangRewardTimeQuery"] = "Как часто банда которая одержала терреторию, должна получать награди?",
    ["gangRewards"] = "Награди",
    ["gangNewLeaderboard"] = "Нове меню лiдеров",
    ["gangRankQuery"] = "Який ранг ви хотели би установить?",
    ["gangPlayerAlreadyRank"] = "Данний игрок вже имеет данний ранг!",
    ["gangInvalidRank"] = "Неверний ранг.",
    ["gangKick"] = "Вигнать",
    ["gangKickConfirm"] = "Ви уверени что хотите вигнать данного игрока?",
    ["gangSetOwner"] = "Установить владельца",

    ["gangInbox"] = "Крiмiнальна почта",
    ["gangNoNotifications"] = "У вас нет нових уведомлений!",
    ["gangTimeAgo"] = "%s назад",
    ["gangNotification"] = "Нове уведомление",
    ["gangNotificationHeader"] = "Який будет заголовок повiдомленя?",
    ["gangAdminNotification"] = "Админское уведомление",
    ["gangNotificationBody"] = "Что ви напишите в основной части повiдомленя?",
    ["gangAdminNotificationSent"] = "Админское уведомление отправлено %s!",

    ["gangVariables"] = "Вариации Банди",
    ["gangUpgrades"] = "Оновленя банди",
    ["gangAchievements"] = "Досягненя банди",
    ["gangTerritories"] = "Тереторiя банди",
    ["gangLeaderboards"] = "Доска лiдеров",

    ["gangClaimedAchievement"] = "Успiх!, получено досягненя!",
    ["gangAlreadyAssociation"] = "Ваша банда вже имеет такой тип связи с другой бандой!",
    ["gangAlreadySentAssociation"] = "Ваша банда вже отправила им приглашение, в ассоциацию!",
    ["gangAssociationSent"] = "Приглашение ассоциации отправлено!",
    ["gangAssociationAccepted"] = "Приглашение ассоциации принято!",
    ["gangNoAssociation"] = "Ваша банда не имеет никакого отношения к этой банде!",
    ["gangAssociationDissolved"] = "Ассоциация распущена!",

    ["gangOwner"] = "Владелец",
    ["gangOfficer"] = "Офицер",
    ["gangMember"] = "Участник",

    ["gangCannotDeposit"] = "Ви не можете положить это оружие!",
    ["gangStorageFull"] = "Хранилище банди переполнено!",
    ["gangDepositedItem"] = "Ви поклали предмет в хранилище банди!",
    ["gangDroppedItem"] = "Виброшено 1 предмет из вашего хранилища банди.",
    ["gangUsedItem"] = "Использован 1 предмет из вашего хранилища банди.",
    ["gangCantUse"] = "Ви не можете использовать это!",

    ["gangKicked"] = "Вас вигнали из банди %s!",
    ["gangAlreadyIn"] = "Ви вже в банде!",
    ["gangNameLength"] = "Название банди не может бить длиннее %d символов!",
    ["gangIconLength"] = "URL значка банди не может бить длиннее %d символов!",
    ["gangCreatedFor"] = "Ваша Нове банда била создана для %s!",
    ["gangCreated"] = "Ваша банда создана!",
    ["gangCreationNoMoney"] = "Вам не хватает денег, вам нужно %s!",
    ["gangWaitBeforeSaving"] = "Будь Ласка, зачекайте %d секунд, перед тим чем сохранить изменения!",
    ["gangRolesUpdated"] = "Ранги банди обновлени!",
    ["gangCannotTarget"] = "Ви не можете трогать его!",
    ["gangRankNotExists"] = "Данний ранг не найден!",
    ["gangCantPromote"] = "Ви не можете повисить кого-либо на Лвл више, или такой же как у вас!",
    ["gangRankSet"] = "Ранг Успiх! установлен!",
    ["gangRankSetFail"] = "Не удалось установить ранг!",
    ["gangSettingsUpdated"] = "Настройки банди обновлени!",
    ["gangPlayerKicked"] = "Удачно вигнан %s с вашей банди!",
    ["gangPlayerKickError"] = "Ошибка при изгнании учасника!",
    ["gangWaitBeforeInvite"] = "Будь Ласка, зачекайте 5 секунд перед тим чем Пригласити другого игрока!",
    ["gangPlayerOffline"] = "Этот игрок больше не в сети!",
    ["gangPlayerAlreadyInvited"] = "Этот игрок вже имеет активное приглашение!",
    ["gangPlayerInvited"] = "Ви пригласили, %s в вашу банду!",
    ["gangInviteReceived"] = "Ви били приглашени в банду %s! Введите !gang даби принять.",
    ["gangLeaveCurrent"] = "Ви должни покинуть свою текущую банду в первую очередь!",
    ["gangReachedMemberLimit"] = "Банда достигла предела своих участников!",
    ["gangJoined"] = "Успiх! вступили в %s!",
    ["gangNotEnoughMoney"] = "Вам не хватает денег!",
    ["gangDepositedMoney"] = "Ви Успiх! внесли %s в вашу банду!",
    ["gangWithdrewMoney"] = "Ви Успiх! сняли %s с вашей банди!",
    ["gangDisbanded"] = "Ваша банда Успiх! распущена %s!",
    ["gangOwnershipTransfered"] = "Успiх! передано право владения банди с %s на %s!",
    ["gangLeft"] = "Ви покинули %s!",

    ["gangTerritoryCaptured"] = "Ваша банда захватила %s территорию!",
    ["gangIncorrectLevel"] = "Ваша банда не имеет нужний Лвл, чтоби купить это обновление!",
    ["gangIncorrectGroup"] = "Ви не подходящая группа, чтоби купить это обновление!",
    ["gangUpgradeBought"] = "Обновление куплено для банди %s!",
    ["gangNotEnoughFunds"] = "У вашей банди недостаточно средств для покупки этого улучшения!",

    ["gangAddAchievement"] = "Добавить досягненя",
    ["gangNewAchievementType"] = "Каким должен бить новий тип достижений?",
    ["gangAddLeaderboard"] = "Добавить таблицу лiдеров",
    ["gangNewLeaderboardType"] = "Каким должен бить новий тип таблици лiдеров??",
    ["gangAddTerritory"] = "Добавить территорию",
    ["gangAddTier"] = "Добавить Лвл",
    ["gangTierX"] = "Лвл %d",
    ["gangNewUpgradeType"] = "Каким должен бить новий тип улучшения?",
    ["gangNewUpgradeDesc"] = "Нове описание улучшения.",

    ["gangDepositMenu"] = "Меню депозита",
    ["gangDepositInventoryQuery"] = "Ви хотите внести депозит %s с вашего инвентаря?",
    ["gangDepositPlayerQuery"] = "Ви хотите внести депозит %s с вашего владения?",
    ["gangNoDepositItems"] = "У вас нет предметов, которие можно сдать на в хранилище банди!",

    ["gangMenu"] = "Меню банди",
    ["gangNone"] = "Нет банди",
    ["gangID"] = "ID: %d",
    ["gangDashboard"] = "Управление",
    ["gangMembers"] = "Участники",
    ["gangStorage"] = "Хранилище",
    ["gangUpgrades"] = "Улучшения",
    ["gangBalance"] = "Баланс",
    ["gangAchievements"] = "Досягненя",
    ["gangAssociations"] = "Ассоциации",
    ["gangLeaderboards"] = "Таблица лiдеров",
    ["gangTerritories"] = "Территории",
    ["gangRanks"] = "Ранги",
    ["gangCreate"] = "Создать банду",
    ["gangProgress"] = "Прогресс: %s",

    ["gangNoneFound"] = "По вашему запросу ничего не найдено.",
    ["gangMemberCount"] = "%d/%d Участники",
    ["gangFailedToLoad"] = "Произошла ошибка при загрузке данних!",
    ["gangSetRank"] = "Установить ранг",
    ["gangDissolveAssociation"] = "Хотели би ви расторгнуть цю ассоциацию??",
    ["gangAssociationStatus"] = "Статус: %s",
    ["gangNeutral"] = "Нейтрально",
    ["gangCreateString"] = "Создать банду для %s",
    ["gangName"] = "Название:",
    ["gangIcon"] = "URL Значка:",
    
    ["gangInformation"] = "ИНФОРМАЦИЯ О БАНДЕ",
    ["gangChat"] = "ЧАТ БАНДи",
    ["gangMessage"] = "Сообщение банди",
    ["gangActions"] = "ДЕЙСТВИЯ БАНДи",
    ["gangDepositMoney"] = "Внести грошi",
    ["gangDepositMoneyQuery"] = "Сколько би ви хотели внести на депозит?",
    ["gangDepositMoneyLess"] = "Ви не можете внести депозит меньше, чем %s!",
    ["gangDepositMoneyMuch"] = "Баланс вашей банди не может вместить так много, ви должни улучшить хранилище баланса!",
    ["gangWithdrawMoney"] = "Снять деньги",
    ["gangWithdrawMoneyQuery"] = "Сколько би ви хотели снять?",
    ["gangWithdrawMoneyLess"] = "Ви не можете снять меньше, чем %s!",
    ["gangWithdrawMoneyMuch"] = "Вашей банде не хватает средств!",
    ["gangInvitePlayer"] = "Пригласити игрока",
    ["gangInvitePlayerQuery"] = "Какого игрока ви би хотели Пригласити?",
    ["gangDisband"] = "Распустити банду",
    ["gangDisbandQuery"] = "Видаленя вашей банди не может бить отменено, введите %s даби Видалити банду.",
    ["gangTransfer"] = "Передать права на банду",
    ["gangTransferQuery"] = "Кому би ви хотели передать права банди?",
    ["gangLeave"] = "Покинуть банду",
    ["gangLeaveQuery"] = "Ви уверени, что хотите покинуть цю банду??",
    ["gangMemberUpper"] = "УЧАСТНИКИ БАНДи",
    ["gangHighestRank"] = "Наивисший ранг",
    ["gangLowestRank"] = "Самий низкий ранг",

    ["gangUnsavedChanges"] = "Внимание! У вас есть несохраненние изменения.",
    ["gangSaveChanges"] = "Сохранить изменения",
    ["gangReset"] = "Сбросить",
    ["gangRanksUpper"] = "РАНГИ БАНДи",
    ["gangNewRank"] = "Новий ранг",
    ["gangRankName"] = "Название ранга",
    ["gangRankColor"] = "Цвет ранга",
    ["gangClearPerms"] = "Очистить права",
    ["gangDeleteRank"] = "Видалити ранг",
    ["gangDeleteRankQuery"] = "Ви уверени, что хотите Видалити этот ранг?",

    ["gangStorageUpper"] = "ХРАНИЛИЩЕ БАНДи",
    ["gangStorageProgress"] = "Заполненость %d/%d",
    ["gangClaimed"] = "Создано",
    ["gangUnclaimed"] = "Не создано",
    ["gangClaimedAgo"] = "Создано %s назад",
    ["gangRewardsEvery"] = "Учитивая каждий %s",
    ["gangBuyUpgrade"] = "Ви хотите купить это обновление для %s?",
    ["gangUpgradeTier"] = "Лвл улучшения %d/%d",
    ["gangCurrent"] = "Текущий Лвл: %s",
    ["gangNext"] = "Следующий Лвл: %s",

    ["gangTerritoryUpper"] = "ТЕРРИТОРИИ",
    ["gangCaptured"] = "ЗАХВАЧЕНО",
    ["gangTerritoryAlready"] = "Ваша банда вже захватила цю территорию!",
    ["gangCaptureFail"] = "Ви отошли слишком далеко или погибли, захват не удался!",
    ["gangTerritoryPlaced"] = "Тереторiя Успiх! размещена.",
    ["gangInvalidTerritory"] = "Неверная Тереторiя, виберите действительную из меню инструментов.",
    ["gangTerritoryRemoved"] = "Тереторiя Успiх! удалена.",
    ["gangTerritoryRemoveFail"] = "Ви можете использовать этот инструмент только для удаления/создания территорий.",
    ["gangTerritoryDesc"] = "Розмiшюе и видаляе территории с Easy RP - Familles. Щелкните левой кнопкой миши - поместите, щелкните правой кнопкой миши - удалите.",
    ["gangTerritory"] = "Тереторiя",
    ["gangTerritoryPlacer"] = "Место территории",
    ["gangTerritoryDescSmall"] = "Розмiшюе i видаляе территории с сервера Брик.",
    ["gangTerritoryInstructions"] = "Левий клик - розмiстити, правий клик - Видалити.",

    ["gangSettings"] = "Налаштуваня",
    ["gangManagement"] = "Керуваня",
    ["gangChatLower"] = "Чат банди",
    ["gangDepositItems"] = "Депозит предметами",
    ["gangWithdrawItems"] = "Забрать предмети",
    ["gangViewStorage"] = "Посмотреть хранилище",
    ["gangEditRoles"] = "Изменить ранги",
    ["gangEditSettings"] = "Изменить настройки",
    ["gangInvitePlayers"] = "Пригласити игроков",
    ["gangKickPlayers"] = "Вигнать игроков",
    ["gangChangeRank"] = "Изменить ранг игрока",
    ["gangPurchaseUpgrades"] = "Купить улучшение",
    ["gangAcceptDeclineInbox"] = "Принять или отклонить входящие повiдомленя",
    ["gangAssociationSend"] = "Отправить запроси на ассоциацию",
    ["gangAssociationAccept"] = "Принять запроси на ассоциацию",
    ["gangSendChatMessages"] = "Отправить сообщение в чат",
    ["gangMaxMembers"] = "Макс. Участников",
    ["gangMaxBalance"] = "Макс. Баланс",
    ["gangStorageSlots"] = "Слоти хранилища",
    ["gangXSlots"] = "%d Слотов",
    ["gangSlots"] = "Слотов",
    ["gangIncreasedHealth"] = "Увеличение здоровья",
    ["gangExtraHealth"] = "Дополнительное здоровье",
    ["gangXHP"] = "+%d ХП",
    ["gangIncreasedArmor"] = "Усиленная броня",
    ["gangXAP"] = "+%d ЗАЩИТи",
    ["gangExtraArmor"] = "Дополнительная броня",
    ["gangIncreasedSalary"] = "Увеличение зарплати",
    ["gangExtraSalary"] = "Дополнительная зарплата",
    ["gangPermWeapon"] = "Вечное оружие",
    ["gangWeapon"] = "Оружие",
    ["gangBalanceFull"] = "Баланс банди",
    ["gangMembersFull"] = "Участники банди",
    ["gangStorageFull"] = "Хранилище банди",
    ["gangItems"] = "Предмети",
    ["gangItem"] = "Предмет",
    ["gangLevel"] = "Лвл банди",
    ["gangInvite"] = "Пригласити в банду",
    ["gangInviteReceivedInbox"] = "Вас пригласили вступить в банду %s!",
    ["gangAssociationInvite"] = "Приглашение ассоциации",
    ["gangAssociationInviteInbox"] = "Банда %s запросила ассоциацию '%s' с вашей бандой!",
    ["gangAssociationCreated"] = "Ассоциация создана",
    ["gangAssociationCreatedInbox"] = "Ваша банда теперь имеет ассоциацию '%s' с бандой %s!",
    ["gangAssociationDissolved"] = "Ассоциация распущена",
    ["gangAssociationDissolvedInbox"] = "Ваша связь с бандой %s распущена!",
    ["gangInboxAchievement"] = "досягненя банди",
    ["gangInboxAchievementCompleted"] = "Ваша банда завершила '%s' досягненя!",
    ["gangInboxAchievementCompletedReward"] = "Ваша банда завершила '%s' досягненя, ваша награда: %s!",
    ["gangExperienceFull"] = "Опит банди",
    ["gangJobWhitelist"] = "Белий список профессий",
    ["gangJobs"] = "Работи",
    ["gangJobsSelect"] = "Виберите команди, в которих игроки занесени в белий список.",
    ["gangStorageItems"] = "Хранение предметов",
    ["gangAllyRequest"] = "Ви уверени, что хотите запросити союз с этой бандой?",
    ["gangWarRequest"] = "Ви уверени, что хотите запросити войну с этой бандой?",
    ["gangSetLevel"] = "Установить Лвл",
    ["gangSetLevelQuery"] = "Каким должен бить новий Лвл банди?",
    ["gangSetLevelMsg"] = "Успiх! установлен Лвл банди с %s на %d!",
    ["gangAddExperience"] = "Добавить опит",
    ["gangAddExperienceQuery"] = "Який опит ви би хотели добавить в банду?",
    ["gangAddExperienceMsg"] = "Успiх! добавил %s опита в банду %s!",
    ["gangSetBalance"] = "Установить баланс",
    ["gangSetBalanceQuery"] = "Каким должен бить новий баланс банди?",
    ["gangSetBalanceMsg"] = "Успiх! установлен баланс банди с %s на %s!",
    ["gangAddBalance"] = "Добавить баланс",
    ["gangAddBalanceQuery"] = "Сколько денег ви хотели би добавить на баланс банди?",
    ["gangAddBalanceMsg"] = "Успiх! добавлено %s баланс для банди %s!",
    ["gangViewMembers"] = "Просмотр участников",
    ["gangCantKickOwner"] = "Ви не можете вигнать владельца банди!",
    ["gangKickSuccessAdmin"] = "Успiх! вигнали участника из банди!",
    ["gangKickFailAdmin"] = "Не удалось вигнать участника из банди!",
    ["gangSetRankSuccessAdmin"] = "Успiх! установить ранг участника!",
    ["gangSetRankFailAdmin"] = "Не удалось установить ранг участника!",
    ["gangMemberAlreadyOwner"] = "Этот участник вже является владельцем этой банди!",
    ["gangNotMember"] = "Этот игрок не является участником этой банди!",
    ["gangOwnershipTransferedAdmin"] = "Успiх! передани права на банду!",
    ["gangDeleteAdminQuery"] = "Видаленя банди не может бить отменено, введите %s даби Видалити.",
    ["gangDeleteSuccessAdmin"] = "Успiх! удалили банду %s!",
    ["gangMenuBind"] = "Хоткей(Бинд) для меню банди",
} )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/client/cl_gang_admin.lua",[=[
net.Receive( "BRS.Net.SendAdminGangTables", function()
    hook.Run( "BRS.Hooks.RefreshGangAdmin", net.ReadTable() or {} )
end )

function BRICKS_SERVER.Func.RequestAdminGangs( searchString )
    if( not BRICKS_SERVER.Func.HasAdminAccess( LocalPlayer() ) ) then return false end

    if( CurTime() < (BRS_REQUEST_ADMINGANG_COOLDOWN or 0) ) then return false, BRICKS_SERVER.Func.L( "gangRequestCooldown" ), ((BRS_REQUEST_ADMINGANG_COOLDOWN or 0)-CurTime()) end

    BRS_REQUEST_ADMINGANG_COOLDOWN = CurTime()+3

    net.Start( "BRS.Net.RequestAdminGangs" )
        net.WriteString( searchString )
    net.SendToServer()

    return true
end

net.Receive( "BRS.Net.SendAdminGangData", function()
    local gangID = net.ReadUInt( 16 )
    local gangTable = net.ReadTable()

    hook.Run( "BRS.Hooks.RefreshGangAdminData", gangID, gangTable )
end )

function BRICKS_SERVER.Func.RequestAdminGangData( gangID )
    if( not BRICKS_SERVER.Func.HasAdminAccess( LocalPlayer() ) ) then return false end

    if( CurTime() < (BRS_REQUEST_ADMINGANGDATA_COOLDOWN or 0) ) then return false, BRICKS_SERVER.Func.L( "gangRequestDataCooldown" ), ((BRS_REQUEST_ADMINGANGDATA_COOLDOWN or 0)-CurTime()) end

    BRS_REQUEST_ADMINGANGDATA_COOLDOWN = CurTime()+2

    net.Start( "BRS.Net.RequestAdminGangData" )
        net.WriteUInt( gangID, 16 )
    net.SendToServer()

    return true
end]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/client/cl_gang_announcements.lua",[=[
-- Annonces de famille : en haut à gauche, affichées quelques secondes à réception d'une annonce d'un membre.
-- SUNSET 13/12/2026 : style « Épuré » (outils communs Sunset.Epure de la lib Sunset) : plus de carte bleu
-- nuit, un trait orange, « ANNONCE · FAMILLE » et le message sans fond. La place en haut à gauche est
-- donnée par Sunset.Epure.Pile (sous le rappel des touches et la radio, au-dessus du territoire et des notifs).

local cOr   = Color( 255, 177, 85 )
local cTxt  = Color( 238, 240, 255 )

local current = nil        -- { name, msg, start, expiry, lines }
BRS_GANG_ANNOUNCE_H = 0    -- hauteur occupée (global lu par le HUD des territoires pour se décaler)

local function WrapText( text, font, maxW )
    surface.SetFont( font )
    local lines, cur = {}, ""
    for _, word in ipairs( string.Explode( " ", text ) ) do
        local test = (cur == "") and word or (cur .. " " .. word)
        if( surface.GetTextSize( test ) > maxW and cur ~= "" ) then
            lines[#lines+1] = cur
            cur = word
        else
            cur = test
        end
    end
    if( cur ~= "" ) then lines[#lines+1] = cur end
    return lines
end

net.Receive( "BRS.Net.GangAnnouncement", function()
    local name = net.ReadString()
    local msg = net.ReadString()
    local dur = BRICKS_SERVER.DEVCONFIG.GangAnnounceDuration or 5

    current = { name = name, msg = msg, start = CurTime(), expiry = CurTime() + dur }
    surface.PlaySound( "ambient/water/drip3.wav" )
end )

hook.Add( "HUDPaint", "BRS_GangAnnounceHUD", function()
    if( not current ) then BRS_GANG_ANNOUNCE_H = 0 return end

    local E = Sunset and Sunset.Epure
    if( not E ) then return end

    local now = CurTime()
    if( now >= current.expiry ) then current = nil BRS_GANG_ANNOUNCE_H = 0 return end

    local U = E.U
    local fLbl, fMsg = Sunset:CreateFont( "Bold", 14 ), Sunset:CreateFont( "Bold", 18 )

    -- Découpe du message (mise en cache, refaite si la résolution change)
    if( not current.lines or current.sw ~= ScrW() ) then
        current.lines = WrapText( current.msg, fMsg, U( 440 ) )
        current.sw = ScrW()
    end

    local _, lblH = E.Largeur( "A", fLbl )
    local _, lineH = E.Largeur( "A", fMsg )
    local h = lblH + #current.lines * lineH

    -- Fondu entrée / sortie
    local a = 1
    if( now - current.start < 0.2 ) then a = (now - current.start) / 0.2 end
    if( current.expiry - now < 0.5 ) then a = (current.expiry - now) / 0.5 end
    a = math.Clamp( a, 0, 1 )

    local x = U( 25 )
    local y = E.Pile( "hg", "famille_annonce", 3, h )
    local tx = x + E.Trait( x, y, h, cOr, a ) + U( 10 )

    E.Texte( "ANNONCE · " .. string.upper( current.name or "" ), fLbl, tx, y, cOr, nil, TEXT_ALIGN_TOP, a )

    local yy = y + lblH
    for _, line in ipairs( current.lines ) do
        E.Texte( line, fMsg, tx, yy, cTxt, nil, TEXT_ALIGN_TOP, a )
        yy = yy + lineH
    end

    BRS_GANG_ANNOUNCE_H = h + U( 10 )
end )
]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/client/cl_gang_configpopups.lua",[=[
function BRICKS_SERVER.Func.CreateConfigPopup( onSave, onCancel, lastActionFunc )
	BRS_CONFIG_POPUP = vgui.Create( "DFrame" )
	BRS_CONFIG_POPUP:SetSize( ScrW(), ScrH() )
	BRS_CONFIG_POPUP:Center()
	BRS_CONFIG_POPUP:SetTitle( "" )
	BRS_CONFIG_POPUP:ShowCloseButton( false )
	BRS_CONFIG_POPUP:SetDraggable( false )
	BRS_CONFIG_POPUP:MakePopup()
	BRS_CONFIG_POPUP:SetAlpha( 0 )
	BRS_CONFIG_POPUP:AlphaTo( 255, 0.1, 0 )
	BRS_CONFIG_POPUP.Paint = function( self2 ) 
		BRICKS_SERVER.Func.DrawBlur( self2, 4, 4 )
	end

	local backgroundPanel = vgui.Create( "DPanel", BRS_CONFIG_POPUP )
	backgroundPanel.Paint = function( self2, w, h ) 
		local x, y = self2:LocalToScreen( 0, 0 )

		BRICKS_SERVER.BSHADOWS.BeginShadow()
		draw.RoundedBox( 5, x, y, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )			
		BRICKS_SERVER.BSHADOWS.EndShadow( 1, 2, 2, 255, 0, 0, false )
	end

	local backRightPanel = vgui.Create( "DPanel", backgroundPanel )
	backRightPanel:Dock( RIGHT )
	backRightPanel.Paint = function( self2, w, h ) 
		draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
	end

	local backLeftPanel = vgui.Create( "DPanel", backgroundPanel )
	backLeftPanel:Dock( LEFT )
	backLeftPanel.Paint = function( self2, w, h ) 
		if( self2.iconMat ) then
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( self2.iconMat )
			local iconSize = 64
			surface.DrawTexturedRect( (w/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )
		end
	end

	backgroundPanel.OnSizeChanged = function( self2, w, h )
		backRightPanel:SetWide( w/2 )
		backLeftPanel:SetWide( w/2 )
	end
	
	backgroundPanel:SetWide( 800 )
	backgroundPanel:Center()

	function backRightPanel.FillOptions( configTable, actions, extraActionsCount )
		backRightPanel:Clear()

		function backRightPanel.AddAction( v, k )
			local actionButton
			if( v[3] ) then
				actionButton = vgui.Create( "DButton", backRightPanel )
				actionButton:SetText( "" )
			else
				actionButton = vgui.Create( "DPanel", backRightPanel )
			end
			actionButton:Dock( TOP )
			local margin = (v[2] and 10) or 15
			actionButton:DockMargin( margin, 10, margin, 0 )
			actionButton:SetTall( 40 )
			local changeAlpha = 0
			actionButton.Paint = function( self2, w, h )
				draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
				
				if( v[3] ) then
					if( self2:IsHovered() and not self2:IsDown() ) then
						changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
					else
						changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
					end

					surface.SetAlphaMultiplier( changeAlpha/255 )
						draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
					surface.SetAlphaMultiplier( 1 )

					BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
				end

				if( v[2] ) then
					surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
					surface.SetMaterial( v[2] )
					local iconSize = 24
					surface.DrawTexturedRect( (h-iconSize)/2, (h/2)-(iconSize/2), iconSize, iconSize )
				end

				if( v[4] and configTable[v[4]] and not v[5] ) then
					draw.SimpleText( v[1] .. " - " .. string.sub( configTable[v[4]], 1, 15 ) .. ((string.len( configTable[v[4]] ) > 15 and "...") or ""), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				elseif( v[5] and isfunction( v[5] ) ) then
					draw.SimpleText( v[1] .. " - " .. v[5](), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				else
					draw.SimpleText( v[1], "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				end
			end
			if( v[3] ) then
				actionButton.DoClick = v[3]
			end

			if( (k or 0) == #actions and backRightPanel.lastActionFunc ) then
				local extraToAdd = backRightPanel.lastActionFunc( extraActionsCount )
				extraActionsCount = (extraActionsCount or 0)+(extraToAdd or 0)
			end
		end

		for k, v in ipairs( actions or {} ) do
			backRightPanel.AddAction( v, k )
		end

		local buttonPanel = vgui.Create( "DPanel", backRightPanel )
		buttonPanel:Dock( BOTTOM )
		buttonPanel:DockMargin( 10, 10, 10, 10 )
		buttonPanel:SetTall( 40 )
		buttonPanel.Paint = function( self2, w, h ) end

		local leftButton = vgui.Create( "DButton", buttonPanel )
		leftButton:Dock( LEFT )
		leftButton:SetText( "" )
		leftButton:DockMargin( 0, 0, 0, 0 )
		local changeAlpha = 0
		leftButton.Paint = function( self2, w, h )
			if( self2:IsHovered() and not self2:IsDown() ) then
				changeAlpha = math.Clamp( changeAlpha+10, 0, 75 )
			else
				changeAlpha = math.Clamp( changeAlpha-10, 0, 75 )
			end
			
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.Green )
	
			surface.SetAlphaMultiplier( changeAlpha/255 )
				draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen )
			surface.SetAlphaMultiplier( 1 )

			BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen )
	
			draw.SimpleText( BRICKS_SERVER.Func.L( "save" ), "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		leftButton.DoClick = function()
			onSave( configTable )

			BRS_CONFIG_POPUP:AlphaTo( 0, 0.1, 0, function()
				if( IsValid( BRS_CONFIG_POPUP ) ) then
					BRS_CONFIG_POPUP:Remove()
				end
			end )
		end

		local rightButton = vgui.Create( "DButton", buttonPanel )
		rightButton:Dock( RIGHT )
		rightButton:SetText( "" )
		rightButton:DockMargin( 0, 0, 0, 0 )
		local changeAlpha = 0
		rightButton.Paint = function( self2, w, h )
			if( self2:IsHovered() and not self2:IsDown() ) then
				changeAlpha = math.Clamp( changeAlpha+10, 0, 75 )
			else
				changeAlpha = math.Clamp( changeAlpha-10, 0, 75 )
			end
			
			draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.Red )
	
			surface.SetAlphaMultiplier( changeAlpha/255 )
				draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed )
			surface.SetAlphaMultiplier( 1 )

			BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed )
	
			draw.SimpleText( BRICKS_SERVER.Func.L( "cancel" ), "BRICKS_SERVER_Font25", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		rightButton.DoClick = function()
			onCancel()

			BRS_CONFIG_POPUP:AlphaTo( 0, 0.1, 0, function()
				if( IsValid( BRS_CONFIG_POPUP ) ) then
					BRS_CONFIG_POPUP:Remove()
				end
			end )
		end

		backgroundPanel:SetTall( math.max( ScrH()*0.45, buttonPanel:GetTall()+(2*10)+((#actions+(extraActionsCount or 0))*50) ) )
		backgroundPanel:Center()

		leftButton:SetWide( (backRightPanel:GetWide()-30)/2 )
		rightButton:SetWide( (backRightPanel:GetWide()-30)/2 )
	end

	function backLeftPanel.Refresh()
		backLeftPanel:Clear()

		local topMargin, bottomMargin = backgroundPanel:GetTall()*0.075, 145

		local itemInfoDisplay = vgui.Create( "DPanel", backLeftPanel )
		itemInfoDisplay:SetSize( backLeftPanel:GetWide(), backgroundPanel:GetTall()-topMargin-bottomMargin )
		itemInfoDisplay:SetPos( backLeftPanel:GetWide()-itemInfoDisplay:GetWide(), topMargin )
		itemInfoDisplay.Paint = function( self2, w, h ) 
			draw.SimpleText( (backLeftPanel.Name or BRICKS_SERVER.Func.L( "nil" )), "BRICKS_SERVER_Font25", w/2, 5, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, 0 )
		end

		local itemInfoNoticeBack = vgui.Create( "DPanel", itemInfoDisplay )
		itemInfoNoticeBack:SetSize( 0, 35 )
		itemInfoNoticeBack:SetPos( (itemInfoDisplay:GetWide()/2)-(itemInfoNoticeBack:GetWide()/2), 5+28 )
		itemInfoNoticeBack.Paint = function( self2, w, h ) end

		for k, v in pairs( backLeftPanel.Notices or {} ) do
			surface.SetFont( "BRICKS_SERVER_Font20" )
			local textX, textY = surface.GetTextSize( v[1] )
			local boxW, boxH = textX+10, textY

			local itemInfoNotice = vgui.Create( "DPanel", itemInfoNoticeBack )
			itemInfoNotice:Dock( LEFT )
			itemInfoNotice:DockMargin( 0, 0, 5, 0 )
			itemInfoNotice:SetWide( boxW )
			itemInfoNotice.Paint = function( self2, w, h ) 
				draw.RoundedBox( 5, 0, 0, w, h, (v[2] or BRICKS_SERVER.Func.GetTheme( 5 )) )
				draw.SimpleText( v[1], "BRICKS_SERVER_Font20", w/2, (h/2)-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			end

			if( itemInfoNoticeBack:GetWide() <= 5 ) then
				itemInfoNoticeBack:SetSize( itemInfoNoticeBack:GetWide()+boxW, boxH )
			else
				itemInfoNoticeBack:SetSize( itemInfoNoticeBack:GetWide()+5+boxW, boxH )
			end
			itemInfoNoticeBack:SetPos( (itemInfoDisplay:GetWide()/2)-(itemInfoNoticeBack:GetWide()/2), 5+28 )
		end
	end

	return backgroundPanel, backRightPanel, backLeftPanel
end

function BRICKS_SERVER.Func.CreateUpgradeEditor( oldUpgradeTable, upgradeKey, onSave, onCancel )
	local upgradeTable = table.Copy( oldUpgradeTable )

	local backgroundPanel, backRightPanel, backLeftPanel = BRICKS_SERVER.Func.CreateConfigPopup( onSave, onCancel )

	backRightPanel.lastActionFunc = function()
		local reqInfoTable = upgradeTable.Default or {}
		if( (BRICKS_SERVER.DEVCONFIG.GangUpgrades[upgradeTable.Type or upgradeKey] or {}).Unlimited ) then
			reqInfoTable = upgradeTable.ReqInfo or {}
		end

		for k, v in pairs( BRICKS_SERVER.DEVCONFIG.GangUpgrades[upgradeTable.Type or upgradeKey].ReqInfo ) do
			local actionButton = vgui.Create( "DButton", backRightPanel )
			actionButton:SetText( "" )
			actionButton:Dock( TOP )
			actionButton:DockMargin( 15, 10, 15, 0 )
			actionButton:SetTall( 40 )
			local changeAlpha = 0
			actionButton.Paint = function( self2, w, h )
				if( self2:IsDown() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
				elseif( self2:IsHovered() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
				else
					changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
				end
				
				draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
		
				surface.SetAlphaMultiplier( changeAlpha/255 )
					draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
				surface.SetAlphaMultiplier( 1 )

				if( v[2] == "bool" ) then
					draw.SimpleText( v[1] .. " - " .. ((reqInfoTable[k] and "TRUE") or "FALSE"), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				elseif( reqInfoTable[k] ) then
					draw.SimpleText( v[1] .. " - " .. reqInfoTable[k], "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				else
					draw.SimpleText( v[1], "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				end
			end
			actionButton.DoClick = function()
				if( v[2] == "string" or v[2] == "integer" ) then 
					BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "valueQuery", v[1] ), (reqInfoTable[k] or 0), function( text ) 
						reqInfoTable[k] = text
						backLeftPanel.RefreshInfo()
					end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), (v[2] == "integer") )
				elseif( v[2] == "bool" ) then 
					reqInfoTable[k] = not reqInfoTable[k]
					backLeftPanel.RefreshInfo()
				elseif( v[2] == "table" and v[3] and BRICKS_SERVER.Func.GetList( v[3] ) ) then 
					BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "dataValueQuery" ), (reqInfoTable[k] or ""), BRICKS_SERVER.Func.GetList( v[3] ), function( value, data ) 
						if( BRICKS_SERVER.Func.GetList( v[3] )[data] ) then
							reqInfoTable[k] = data

							if( v[4] ) then
								local newupgradeTable = v[4]( upgradeTable ) 
								if( newupgradeTable ) then
									upgradeTable = newupgradeTable
								end
							end
							backLeftPanel.RefreshInfo()
						else
							notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidChoice" ), 1, 3 )
						end
					end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
				end
			end
		end
	end

	local devConfigTable = BRICKS_SERVER.DEVCONFIG.GangUpgrades[upgradeTable.Type or upgradeKey]
	function backLeftPanel.RefreshInfo()
		backLeftPanel:Clear()

		devConfigTable = BRICKS_SERVER.DEVCONFIG.GangUpgrades[upgradeTable.Type or upgradeKey]
        
        if( upgradeTable.Icon ) then
            BRICKS_SERVER.Func.GetImage( upgradeTable.Icon, function( mat ) 
                backLeftPanel.iconMat = mat 
            end )
        end

		backLeftPanel.Name = upgradeTable.Name or BRICKS_SERVER.Func.L( "gangNewUpgrade" )

		backLeftPanel.Notices = {}

		if( devConfigTable.Unlimited ) then
			table.insert( backLeftPanel.Notices, { DarkRP.formatMoney( upgradeTable.Price ), BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen } )
		end

		if( upgradeTable.Level ) then
			table.insert( backLeftPanel.Notices, { BRICKS_SERVER.Func.L( "levelX", upgradeTable.Level ) } )
		end

		if( upgradeTable.Group ) then
			local groupTable
			for k, v in pairs( BRICKS_SERVER.CONFIG.GENERAL.Groups ) do
				if( v[1] == upgradeTable.Group ) then
					groupTable = v
				end
			end

			if( groupTable ) then
				table.insert( backLeftPanel.Notices, { (groupTable[1] or BRICKS_SERVER.Func.L( "none" )), groupTable[3] } )
			end
		end

		backLeftPanel.Refresh()
    end

	local actions = {
		[1] = { BRICKS_SERVER.Func.L( "name" ), Material( "materials/bricks_server/name.png" ), function()
			BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newNameQuery" ), upgradeTable.Name, function( text ) 
				upgradeTable.Name = text
				backLeftPanel.RefreshInfo()
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
		end, "Name" },
		[2] = { BRICKS_SERVER.Func.L( "description" ), Material( "materials/bricks_server/info.png" ), function()
			BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newDescriptionQuery" ), upgradeTable.Description, function( text ) 
				upgradeTable.Description = text
				backLeftPanel.RefreshInfo()
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
		end, "Description" },
		[3] = { BRICKS_SERVER.Func.L( "icon" ), Material( "materials/bricks_server/icon.png" ), function()
			BRICKS_SERVER.Func.MaterialRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newIconQuery" ), (upgradeTable.Icon or ""), function( icon ) 
				upgradeTable.Icon = icon
				backLeftPanel.RefreshInfo()
			end, function() end, BRICKS_SERVER.Func.L( "confirm" ), BRICKS_SERVER.Func.L( "cancel" ) )
		end, "Icon" }
	}

    if( devConfigTable.Unlimited ) then
        table.insert( actions, { BRICKS_SERVER.Func.L( "group" ), Material( "materials/bricks_server/group.png" ), function()
			local options = {}
			options["None"] = BRICKS_SERVER.Func.L( "none" )
			for k, v in pairs( (BS_ConfigCopyTable or BRICKS_SERVER.CONFIG).GENERAL.Groups ) do
				options[k] = v[1]
			end
			BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "groupRequirementQuery" ), (upgradeTable.Group or ""), options, function( value, data ) 
				if( (BS_ConfigCopyTable or BRICKS_SERVER.CONFIG).GENERAL.Groups[data] ) then
					upgradeTable.Group = value
					backLeftPanel.RefreshInfo()
				elseif( data == "None" ) then
					upgradeTable.Group = nil
					backLeftPanel.RefreshInfo()
				else
					notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidGroup" ), 1, 3 )
				end
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
        end, "Group" } )
        
		table.insert( actions, { BRICKS_SERVER.Func.L( "level" ), Material( "materials/bricks_server/level.png" ), function()
			BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "levelRequirementQuery" ), upgradeTable.Level, function( number ) 
				if( number > 0 ) then
					upgradeTable.Level = number
				else
					upgradeTable.Level = nil
				end
				backLeftPanel.RefreshInfo()
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
		end, "Level" } )

		table.insert( actions, { BRICKS_SERVER.Func.L( "price" ), Material( "materials/bricks_server/currency.png" ), function()
			BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newPriceQuery" ), upgradeTable.Price, function( text ) 
				upgradeTable.Price = text
				backLeftPanel.RefreshInfo()
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
		end, "Price" } )
		
		table.insert( actions, { BRICKS_SERVER.Func.L( "type" ), Material( "materials/bricks_server/amount.png" ), function()
			local options = {}
			for k, v in pairs( BRICKS_SERVER.DEVCONFIG.GangUpgrades ) do
				if( not v.Unlimited ) then continue end

				options[k] = v.Name
			end

			BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newTypeQuery" ), (upgradeTable.Type or ""), options, function( value, data ) 
				if( options[data] ) then
					upgradeTable.Type = data
					backLeftPanel.RefreshInfo()
					backRightPanel.FillOptions( upgradeTable, actions )
				else
					notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidType" ), 1, 3 )
				end
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
        end, "Type" } )
	end
	
	backRightPanel.FillOptions( upgradeTable, actions )
	backLeftPanel.RefreshInfo()
end

function BRICKS_SERVER.Func.CreateUpgradeTierEditor( oldTierTable, tierKey, upgradeTable, upgradeKey, onSave, onCancel )
	local tierTable = table.Copy( oldTierTable )
	
	local backgroundPanel, backRightPanel, backLeftPanel = BRICKS_SERVER.Func.CreateConfigPopup( onSave, onCancel )

	local reqInfoIcon = Material( "bricks_server/more_24.png" )
	backRightPanel.lastActionFunc = function()
		for k, v in pairs( BRICKS_SERVER.DEVCONFIG.GangUpgrades[upgradeKey or ""].ReqInfo or {} ) do
			local actionButton = vgui.Create( "DButton", backRightPanel )
			actionButton:SetText( "" )
			actionButton:Dock( TOP )
			actionButton:DockMargin( 10, 10, 10, 0 )
			actionButton:SetTall( 40 )
			local changeAlpha = 0
			actionButton.Paint = function( self2, w, h )
				if( self2:IsDown() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
				elseif( self2:IsHovered() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
				else
					changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
				end
				
				draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
		
				surface.SetAlphaMultiplier( changeAlpha/255 )
					draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
				surface.SetAlphaMultiplier( 1 )

				surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6 ) )
				surface.SetMaterial( reqInfoIcon )
				local iconSize = 24
				surface.DrawTexturedRect( (h-iconSize)/2, (h/2)-(iconSize/2), iconSize, iconSize )

				if( v[2] == "bool" ) then
					draw.SimpleText( v[1] .. " - " .. (((tierTable.ReqInfo or {})[k] and BRICKS_SERVER.Func.L( "true" )) or BRICKS_SERVER.Func.L( "false" )), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				elseif( (tierTable.ReqInfo or {})[k] ) then
					draw.SimpleText( v[1] .. " - " .. (tierTable.ReqInfo or {})[k], "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				else
					draw.SimpleText( v[1], "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				end
			end
			actionButton.DoClick = function()
				if( v[2] == "string" or v[2] == "integer" ) then 
					BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "valueQuery", v[1] ), ((tierTable.ReqInfo or {})[k] or 0), function( text ) 
						tierTable.ReqInfo = tierTable.ReqInfo or {}
						tierTable.ReqInfo[k] = text
						backLeftPanel.RefreshInfo()
					end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), (v[2] == "integer") )
				elseif( v[2] == "bool" ) then 
					tierTable.ReqInfo = tierTable.ReqInfo or {}
					tierTable.ReqInfo[k] = not tierTable.ReqInfo[k]
					backLeftPanel.RefreshInfo()
				elseif( v[2] == "table" and v[3] and BRICKS_SERVER.Func.GetList( v[3] ) ) then 
					BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "dataValueQuery" ), ((tierTable.ReqInfo or {})[k] or ""), BRICKS_SERVER.Func.GetList( v[3] ), function( value, data ) 
						if( BRICKS_SERVER.Func.GetList( v[3] )[data] ) then
							tierTable.ReqInfo[k] = data

							if( v[4] ) then
								local newtierTable = v[4]( tierTable ) 
								if( newtierTable ) then
									tierTable = newtierTable
								end
							end
							backLeftPanel.RefreshInfo()
						else
							notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidChoice" ), 1, 3 )
						end
					end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
				end
			end
		end
	end

	if( upgradeTable.Icon ) then
		BRICKS_SERVER.Func.GetImage( upgradeTable.Icon, function( mat ) 
			backLeftPanel.iconMat = mat 
		end )
	end

	function backLeftPanel.RefreshInfo()
		backLeftPanel.Name = BRICKS_SERVER.Func.L( "gangUpgradeTierEdit", (upgradeTable.Name or BRICKS_SERVER.Func.L( "gangNewUpgrade" )), tierKey )

		backLeftPanel.Notices = {}

		table.insert( backLeftPanel.Notices, { DarkRP.formatMoney( tierTable.Price or 0 ), BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen } )

		if( tierTable.Level ) then
			table.insert( backLeftPanel.Notices, { BRICKS_SERVER.Func.L( "levelX", tierTable.Level ) } )
		end

		if( tierTable.Group ) then
			local groupTable
			for k, v in pairs( BRICKS_SERVER.CONFIG.GENERAL.Groups ) do
				if( v[1] == tierTable.Group ) then
					groupTable = v
				end
			end

			if( groupTable ) then
				table.insert( backLeftPanel.Notices, { (groupTable[1] or BRICKS_SERVER.Func.L( "none" )), groupTable[3] } )
			end
		end

		backLeftPanel.Refresh()
    end
    
    local devConfigTable = BRICKS_SERVER.DEVCONFIG.GangUpgrades[upgradeKey or ""]

	local actions = {
		[1] = { BRICKS_SERVER.Func.L( "price" ), Material( "materials/bricks_server/currency.png" ), function()
			BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newPriceQuery" ), tierTable.Price, function( text ) 
				tierTable.Price = text
				backLeftPanel.RefreshInfo()
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
		end, "Price" },
		[2] = { BRICKS_SERVER.Func.L( "group" ), Material( "materials/bricks_server/group.png" ), function()
			local options = {}
			options["None"] = BRICKS_SERVER.Func.L( "none" )
			for k, v in pairs( (BS_ConfigCopyTable or BRICKS_SERVER.CONFIG).GENERAL.Groups ) do
				options[k] = v[1]
			end
			BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "groupRequirementQuery" ), (tierTable.Group or ""), options, function( value, data ) 
				if( (BS_ConfigCopyTable or BRICKS_SERVER.CONFIG).GENERAL.Groups[data] ) then
					tierTable.Group = value
					backLeftPanel.RefreshInfo()
				elseif( data == "None" ) then
					tierTable.Group = nil
					backLeftPanel.RefreshInfo()
				else
					notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidGroup" ), 1, 3 )
				end
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
        end, "Group" },

	}

	table.insert( actions, { BRICKS_SERVER.Func.L( "level" ), Material( "materials/bricks_server/level.png" ), function()
		BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "levelRequirementQuery" ), tierTable.Level, function( text ) 
			tierTable.Level = text
			backLeftPanel.RefreshInfo()
		end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
	end, "Level" } )
	
	backRightPanel.FillOptions( tierTable, actions )
	backLeftPanel.RefreshInfo()
end

function BRICKS_SERVER.Func.CreateAchievementEditor( oldAchievementTable, onSave, onCancel )
	local achievementTable = table.Copy( oldAchievementTable )

	local backgroundPanel, backRightPanel, backLeftPanel = BRICKS_SERVER.Func.CreateConfigPopup( onSave, onCancel )

	local function GetNextQuery( currentQuery, k, v )
		local reqInfo = BRICKS_SERVER.DEVCONFIG.GangRewards[k].ReqInfo

		currentQuery = currentQuery+1

		if( currentQuery > #reqInfo ) then return end

		local reqInfoEntry = reqInfo[currentQuery]

		if( reqInfoEntry[2] == "string" or reqInfoEntry[2] == "integer" ) then 
			BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "valueQuery", reqInfoEntry[1] ), ((achievementTable.Rewards[k] or {})[currentQuery] or 0), function( text ) 
				achievementTable.Rewards[k] = achievementTable.Rewards[k] or {}
				achievementTable.Rewards[k][currentQuery] = text
				backLeftPanel.RefreshInfo()
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), (reqInfoEntry[2] == "integer") )
		elseif( reqInfoEntry[2] == "bool" ) then 
			achievementTable.Rewards[k] = achievementTable.Rewards[k] or {}
			achievementTable.Rewards[k][currentQuery] = not achievementTable.Rewards[k][currentQuery]
			backLeftPanel.RefreshInfo()
		elseif( reqInfoEntry[2] == "table" and reqInfoEntry[3] and BRICKS_SERVER.Func.GetList( reqInfoEntry[3] ) ) then 
			BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "dataValueQuery" ), ((achievementTable.Rewards[k] or {})[currentQuery] or ""), BRICKS_SERVER.Func.GetList( reqInfoEntry[3] ), function( value, data ) 
				if( BRICKS_SERVER.Func.GetList( reqInfoEntry[3] )[data] ) then
					achievementTable.Rewards[k][currentQuery] = data

					if( reqInfoEntry[4] ) then
						local newupgradeTable = reqInfoEntry[4]( upgradeTable ) 
						if( newupgradeTable ) then
							upgradeTable = newupgradeTable
						end
					end
					backLeftPanel.RefreshInfo()
				else
					notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidChoice" ), 1, 3 )
				end
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
		end

		GetNextQuery( currentQuery, k, v )
	end

	backRightPanel.lastActionFunc = function( extraActionsCount )
		for k, v in pairs( BRICKS_SERVER.DEVCONFIG.GangAchievements[(achievementTable.Type or "")].ReqInfo or {} ) do
			local actionButton = vgui.Create( "DButton", backRightPanel )
			actionButton:SetText( "" )
			actionButton:Dock( TOP )
			actionButton:DockMargin( 15, 10, 15, 0 )
			actionButton:SetTall( 40 )
			local changeAlpha = 0
			actionButton.Paint = function( self2, w, h )
				if( self2:IsDown() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
				elseif( self2:IsHovered() ) then
					changeAlpha = math.Clamp( changeAlpha+10, 0, 255 )
				else
					changeAlpha = math.Clamp( changeAlpha-10, 0, 255 )
				end
				
				draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
		
				surface.SetAlphaMultiplier( changeAlpha/255 )
					draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 5 ) )
				surface.SetAlphaMultiplier( 1 )

				if( v[2] == "bool" ) then
					draw.SimpleText( v[1] .. " - " .. (((achievementTable.ReqInfo or {})[k] and "TRUE") or "FALSE"), "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				elseif( (achievementTable.ReqInfo or {})[k] ) then
					draw.SimpleText( v[1] .. " - " .. (achievementTable.ReqInfo or {})[k], "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				else
					draw.SimpleText( v[1], "BRICKS_SERVER_Font25", w/2, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				end
			end
			actionButton.DoClick = function()
				if( v[2] == "string" or v[2] == "integer" ) then 
					BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "valueQuery", v[1] ), ((achievementTable.ReqInfo or {})[k] or 0), function( text ) 
						achievementTable.ReqInfo = achievementTable.ReqInfo or {}
						achievementTable.ReqInfo[k] = text
						backLeftPanel.RefreshInfo()
					end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), (v[2] == "integer") )
				elseif( v[2] == "bool" ) then 
					achievementTable.ReqInfo = achievementTable.ReqInfo or {}
					achievementTable.ReqInfo[k] = not achievementTable.ReqInfo[k]
					backLeftPanel.RefreshInfo()
				elseif( v[2] == "table" and v[3] and BRICKS_SERVER.Func.GetList( v[3] ) ) then 
					BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "dataValueQuery" ), ((achievementTable.ReqInfo or {})[k] or ""), BRICKS_SERVER.Func.GetList( v[3] ), function( value, data ) 
						if( BRICKS_SERVER.Func.GetList( v[3] )[data] ) then
							achievementTable.ReqInfo[k] = data

							if( v[4] ) then
								local newachievementTable = v[4]( achievementTable ) 
								if( newachievementTable ) then
									achievementTable = newachievementTable
								end
							end
							backLeftPanel.RefreshInfo()
						else
							notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidChoice" ), 1, 3 )
						end
					end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
				end
			end
		end

		backRightPanel.AddAction( { "Rewards", Material( "materials/bricks_server/more_24.png" ), false } )
	
		achievementTable.Rewards = achievementTable.Rewards or {}
		for key, val in pairs( BRICKS_SERVER.DEVCONFIG.GangRewards ) do
			backRightPanel.AddAction( { val.Name, false, function()
				GetNextQuery( 0, key, val )
			end, false, function() return val.FormatDescription( achievementTable.Rewards[key] or {} ) end } )
		end

		return table.Count( BRICKS_SERVER.DEVCONFIG.GangAchievements[(achievementTable.Type or "")].ReqInfo or {} )+1
	end

	local devConfigTable = BRICKS_SERVER.DEVCONFIG.GangAchievements[achievementTable.Type or ""]
	function backLeftPanel.RefreshInfo()
		backLeftPanel:Clear()

		devConfigTable = BRICKS_SERVER.DEVCONFIG.GangAchievements[achievementTable.Type or ""]
        
        if( achievementTable.Icon ) then
            BRICKS_SERVER.Func.GetImage( achievementTable.Icon, function( mat ) 
                backLeftPanel.iconMat = mat 
            end )
        end

		backLeftPanel.Name = achievementTable.Name or BRICKS_SERVER.Func.L( "gangNewAchievement" )

		backLeftPanel.Refresh()
    end

	local actions = {
		[1] = { BRICKS_SERVER.Func.L( "name" ), Material( "materials/bricks_server/name.png" ), function()
			BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newNameQuery" ), achievementTable.Name, function( text ) 
				achievementTable.Name = text
				backLeftPanel.RefreshInfo()
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
		end, "Name" },
		[2] = { BRICKS_SERVER.Func.L( "description" ), Material( "materials/bricks_server/info.png" ), function()
			BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newDescriptionQuery" ), achievementTable.Description, function( text ) 
				achievementTable.Description = text
				backLeftPanel.RefreshInfo()
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
		end, "Description" },
		[3] = { BRICKS_SERVER.Func.L( "icon" ), Material( "materials/bricks_server/icon.png" ), function()
			BRICKS_SERVER.Func.MaterialRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newIconQuery" ), (achievementTable.Icon or ""), function( icon ) 
				achievementTable.Icon = icon
				backLeftPanel.RefreshInfo()
			end, function() end, BRICKS_SERVER.Func.L( "confirm" ), BRICKS_SERVER.Func.L( "cancel" ) )
		end, "Icon" },
		[4] = { BRICKS_SERVER.Func.L( "category" ), Material( "materials/bricks_server/more_24.png" ), function()
			BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newCategoryQuery" ), achievementTable.Category, function( text ) 
				achievementTable.Category = text
				backLeftPanel.RefreshInfo()
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
		end, "Category" },
	}

	table.insert( actions, { BRICKS_SERVER.Func.L( "type" ), Material( "materials/bricks_server/amount.png" ), function()
		local options = {}
		for k, v in pairs( BRICKS_SERVER.DEVCONFIG.GangAchievements ) do
			options[k] = v.Name
		end

		BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newTypeQuery" ), (achievementTable.Type or ""), options, function( value, data ) 
			if( options[data] ) then
				achievementTable.Type = data
				backLeftPanel.RefreshInfo()
				backRightPanel.FillOptions( achievementTable, actions, table.Count( BRICKS_SERVER.DEVCONFIG.GangRewards ) )
			else
				notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidType" ), 1, 3 )
			end
		end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
	end, "Type" } )
	
	backRightPanel.FillOptions( achievementTable, actions, table.Count( BRICKS_SERVER.DEVCONFIG.GangRewards ) )
	backLeftPanel.RefreshInfo()
end

function BRICKS_SERVER.Func.CreateTerritoryEditor( oldTerritoryTable, onSave, onCancel )
	local territoryTable = table.Copy( oldTerritoryTable )

	local backgroundPanel, backRightPanel, backLeftPanel = BRICKS_SERVER.Func.CreateConfigPopup( onSave, onCancel )

	function backLeftPanel.RefreshInfo()
		backLeftPanel:Clear()

		backLeftPanel.Name = territoryTable.Name or BRICKS_SERVER.Func.L( "gangNewTerritory" )

		backLeftPanel.Refresh()
    end

	local actions = {
		[1] = { BRICKS_SERVER.Func.L( "name" ), Material( "materials/bricks_server/name.png" ), function()
			BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newNameQuery" ), territoryTable.Name, function( text ) 
				territoryTable.Name = text
				backLeftPanel.RefreshInfo()
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
		end, "Name" },
		[2] = { BRICKS_SERVER.Func.L( "color" ), Material( "materials/bricks_server/color.png" ), function()
			BRICKS_SERVER.Func.ColorRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newColorQuery" ), territoryTable.Color, function( color ) 
				territoryTable.Color = color
				backLeftPanel.RefreshInfo()
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
		end },
		[3] = { BRICKS_SERVER.Func.L( "gangRewardTime" ), Material( "materials/bricks_server/chance.png" ), function()
			BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "gangRewardTimeQuery" ), territoryTable.RewardTime, function( text ) 
				territoryTable.RewardTime = text
				backLeftPanel.RefreshInfo()
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
		end, "RewardTime" },
		[4] = { BRICKS_SERVER.Func.L( "gangRewards" ), Material( "materials/bricks_server/more_24.png" ), false }
	}

	local function GetNextQuery( currentQuery, k, v )
		local reqInfo = BRICKS_SERVER.DEVCONFIG.GangRewards[k].ReqInfo

		currentQuery = currentQuery+1

		if( currentQuery > #reqInfo ) then return end

		local reqInfoEntry = reqInfo[currentQuery]

		if( reqInfoEntry[2] == "string" or reqInfoEntry[2] == "integer" ) then 
			BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "valueQuery", reqInfoEntry[1] ), ((territoryTable.Rewards[k] or {})[currentQuery] or 0), function( text ) 
				territoryTable.Rewards[k] = territoryTable.Rewards[k] or {}
				territoryTable.Rewards[k][currentQuery] = text
				backLeftPanel.RefreshInfo()
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), (reqInfoEntry[2] == "integer") )
		elseif( reqInfoEntry[2] == "bool" ) then 
			territoryTable.Rewards[k] = territoryTable.Rewards[k] or {}
			territoryTable.Rewards[k][currentQuery] = not territoryTable.Rewards[k][currentQuery]
			backLeftPanel.RefreshInfo()
		elseif( reqInfoEntry[2] == "table" and reqInfoEntry[3] and BRICKS_SERVER.Func.GetList( reqInfoEntry[3] ) ) then 
			BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "dataValueQuery" ), ((territoryTable.Rewards[k] or {})[currentQuery] or ""), BRICKS_SERVER.Func.GetList( reqInfoEntry[3] ), function( value, data ) 
				if( BRICKS_SERVER.Func.GetList( reqInfoEntry[3] )[data] ) then
					territoryTable.Rewards[k][currentQuery] = data

					if( reqInfoEntry[4] ) then
						local newupgradeTable = reqInfoEntry[4]( upgradeTable ) 
						if( newupgradeTable ) then
							upgradeTable = newupgradeTable
						end
					end
					backLeftPanel.RefreshInfo()
				else
					notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidChoice" ), 1, 3 )
				end
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
		elseif( reqInfoEntry[2] == "custom" and reqInfoEntry[3] ) then 
			territoryTable.Rewards[k] = territoryTable.Rewards[k] or {}
			reqInfoEntry[3]( territoryTable.Rewards, k, currentQuery, (territoryTable.Rewards[k] or {})[currentQuery] or {} )
		end

		GetNextQuery( currentQuery, k, v )
	end

	territoryTable.Rewards = territoryTable.Rewards or {}
	for k, v in pairs( BRICKS_SERVER.DEVCONFIG.GangRewards ) do
		table.insert( actions, { v.Name, false, function()
			GetNextQuery( 0, k, v )
		end, false, function() return v.FormatDescription( territoryTable.Rewards[k] or {} ) end } )
	end
	
	backRightPanel.FillOptions( territoryTable, actions )
	backLeftPanel.RefreshInfo()
end

function BRICKS_SERVER.Func.CreateLeaderboardEditor( oldLeaderboardTable, onSave, onCancel )
	local leaderboardTable = table.Copy( oldLeaderboardTable )

	local backgroundPanel, backRightPanel, backLeftPanel = BRICKS_SERVER.Func.CreateConfigPopup( onSave, onCancel )

	function backLeftPanel.RefreshInfo()
		backLeftPanel:Clear()

		backLeftPanel.Name = leaderboardTable.Name or BRICKS_SERVER.Func.L( "gangNewLeaderboard" )

		backLeftPanel.Refresh()
    end

	local actions = {
		[1] = { BRICKS_SERVER.Func.L( "name" ), Material( "materials/bricks_server/name.png" ), function()
			BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newNameQuery" ), leaderboardTable.Name, function( text ) 
				leaderboardTable.Name = text
				backLeftPanel.RefreshInfo()
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
		end, "Name" },
		[2] = { BRICKS_SERVER.Func.L( "type" ), Material( "materials/bricks_server/amount.png" ), function()
			local options = {}
			for k, v in pairs( BRICKS_SERVER.DEVCONFIG.GangLeaderboards ) do
				options[k] = v.Name
			end
	
			BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "newTypeQuery" ), (leaderboardTable.Type or ""), options, function( value, data ) 
				if( options[data] ) then
					leaderboardTable.Type = data
					backLeftPanel.RefreshInfo()
					backRightPanel.FillOptions( leaderboardTable, actions )
				else
					notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidType" ), 1, 3 )
				end
			end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
		end, "Type" }
	}
	
	backRightPanel.FillOptions( leaderboardTable, actions )
	backLeftPanel.RefreshInfo()
end]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/client/cl_gang_data.lua",[=[
net.Receive( "BRS.Net.SetGangID", function()
    -- BRS_GANGID = net.ReadUInt( 16 )
    
    timer.Simple( 0.1, function() 
        hook.Run( "BRS.Hooks.RefreshGang" ) 
    end )
end )

net.Receive( "BRS.Net.SetGangTable", function()
    local gangID = net.ReadUInt( 16 )
    local gangTable = net.ReadTable()

    if( not BRICKS_SERVER_GANGS ) then
        BRICKS_SERVER_GANGS = {}
    end

    BRICKS_SERVER_GANGS[gangID] = gangTable

    hook.Run( "BRS.Hooks.RefreshGang" )
end )

net.Receive( "BRS.Net.SetGangTableValues", function()
    local gangID = net.ReadUInt( 16 )
    local valuesTable = net.ReadTable()

    if( not BRICKS_SERVER_GANGS ) then
        BRICKS_SERVER_GANGS = {}
    end

    if( not BRICKS_SERVER_GANGS[gangID] ) then
        BRICKS_SERVER_GANGS[gangID] = {}
    end

    local valuesChanged = {}
    for k, v in pairs( valuesTable ) do
        BRICKS_SERVER_GANGS[gangID][k] = v

        valuesChanged[k] = true
    end

    hook.Run( "BRS.Hooks.RefreshGang", valuesChanged )
end )

net.Receive( "BRS.Net.SetGangTableValue", function()
    local gangID = net.ReadUInt( 16 )
    local tableKey = net.ReadString()

    local dataType = (BRICKS_SERVER.DEVCONFIG.GangTableKeys[tableKey] or {})[2]

    if( not dataType ) then return end

    local tableValue
    if( dataType == "string" ) then
        tableValue = net.ReadString()
    elseif( dataType == "integer" ) then
        tableValue = net.ReadUInt( 32 )
    elseif( dataType == "table" ) then
        tableValue = net.ReadTable()
    end

    if( not tableValue ) then return end
    
    if( not BRICKS_SERVER_GANGS ) then
        BRICKS_SERVER_GANGS = {}
    end

    if( not BRICKS_SERVER_GANGS[gangID] ) then
        BRICKS_SERVER_GANGS[gangID] = {}
    end

    BRICKS_SERVER_GANGS[gangID][tableKey] = tableValue 

    hook.Run( "BRS.Hooks.RefreshGang", { [tableKey] = true } )
end )]=])

