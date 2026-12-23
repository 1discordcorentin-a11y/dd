-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_a9de5b63fe50.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_bkeypads/lua/","bkeypads/lang/english.lua",[=[
return {
	Name = "English",
	Flag = "flag16/gb.png",
	Phrases = {
		-- 4.0.0
		Welcome = "Welcome",
		TutorialWelcomeTip = "Welcome to Billy's Keypads!",
		TutorialPlacingKeypads = "Placing Keypads",
		TutorialPlacingKeypadsTip = "Learn how to place keypads with the toolgun",
		TutorialWhatIsKeypad = "What's a Keypad?",
		TutorialKeypadAppearance = "Keypad Appearance",
		TutorialKeypadAppearanceTip = "Customizing the appearance of your keypads",
		TutorialKeypadAccess = "Keypad Access",
		TutorialKeypadAccessTip = "Controlling who has access and who doesn't have access to your keypads",
		TutorialWhatIsFadingDoor = "What's a Fading Door?",
		Linking = "Linking",
		TutorialLinkingKeypads = "Linking Keypads",
		TutorialLinkingKeypadsTip = "Linking keypads together to form a network of access rules",
		TutorialLinkingFadingDoors = "Linking Fading Doors",
		TutorialLinkingFadingDoorsTip = "Linking keypads to fading doors",
		TutorialLinkingMapObjects = "Linking Map Objects",
		TutorialLinkingMapObjectsTip = "Linking keypads to map objects (doors, buttons, etc.)",
		TutorialKeypadTypes = "Keypad Types", -- Types = types of keypad: FaceID, PIN, keycard, etc.
		KeycardScanner = "Keycard Scanner",
		TutorialPINTip = "Keypads that you punch a numeric code into (e.g. 6969)",
		TutorialKeycardScannerTip = "Keypads that you insert a keycard into",
		TutorialFaceIDTip = "Keypads that you scan your face",
		Language = "Language",
		TutorialLanguageMsg = "You can change the language of Billy's Keypads by changing Garry's Mod's language in the bottom right.\nIf everything is still English for you, then it means we haven't translated Billy's Keypads to your language yet, sorry!",
		TutorialSettingsMsg = "You can access your personal settings for Billy's Keypads (this will carry across servers) in Q > Options > Billy's Keypads.\nWe've opened it for you! If you want to close the spawnmenu, click the empty space outside of it.",
		TutorialConfiguringFadingDoors = "Configuring Fading Doors",
		TutorialMapDoors = "Map Doors",
		TutorialMapButtons = "Buttons",
		MapObjects = "Map Objects",
		TutorialQuickStart = "Quick Start / TL;DR",

		YouTubeTutorials = "YouTube Tutorials",
		YouTubeTutorialsTip = "A collection of YouTube tutorials created by the community",

		TutorialWhatIsFadingDoorCaption = "Fading Doors are props which momentarily become translucent and passable when opened",
		TutorialWhatIsFadingDoorCaption2 = "You can create them using the \"%tool.bkeypads_fading_door.name%\" tool",
		TutorialWhatIsFadingDoorCaption3 = "You can't get stuck in fading doors; they will not close on you.",
		TutorialWhatIsFadingDoorCaption4 = "They will close as you exit them.",

		TutorialWhatIsKeypadCaption1 = "Keypads are devices that can be used to secure access to a wide variety of systems, doors and objects",
		TutorialWhatIsKeypadCaption2 = "There are three different types of keypad: FaceID, PIN and Keycard Scanners",
		TutorialWhatIsKeypadCaption3 = "Here's a keypad in action!",

		TutorialKeypadAccessCaption1 = "Keypads are capable of very advanced access configurations, i.e., who has access, and who doesn't?",
		TutorialKeypadAccessCaption2 = "Each keypad has a whitelist and a blacklist configured by its creator",
		TutorialKeypadAccessCaption3 = "A wide variety of different access groups can be whitelisted or blacklisted to keypads",
		TutorialKeypadAccessCaption4 = "Give it a try!",

		TutorialLinkingFadingDoorsStep1 = "First, create the Fading Door (if you haven't already)",
		TutorialLinkingFadingDoorsStep2 = "Next, get out your \"%tool.bkeypads_linker.name%\" tool and click the keypad",
		TutorialLinkingFadingDoorsStep3 = "Finally, simply click on the Fading Door",
		TutorialLinkingFadingDoorsStep4 = "Let's test it!",
		TutorialLinkingFadingDoorsStep5 = "Nice.",

		TutorialPaymentKeypads = "Payment Keypads",
		TutorialPaymentKeypadsCaption1 = "Keypads can be set up with an access charge",
		TutorialPaymentKeypadsCaption2 = "The keypad will behave like a normal keypad to the creator of the keypad",
		TutorialPaymentKeypadsCaption3 = "But, to anyone else, they'll be charged money for access",
		TutorialPaymentKeypadsCaption4 = "Payment keypads can also be configured to only charge non-whitelisted people",

		TutorialEasy = "Easy!",

		-- 3.3.1
		Setting_Dyslexia = "Dyslexia",
		Setting_DyslexiaTip = "Enable dyslexia font",

		-- 3.3.0
		PermaProps = "What are you doing? That's the wrong tool for making keypads persistent bro.",
		PermaProps_AlreadySaved = "This entity has already been saved by Billy's Keypads. There is no need to PermaProp it.",
		Nevermind = "Nevermind",
		MirrorPlacement = "Mirror Placement", -- Mirror Placement will place the keypad on the opposite side of the prop too
		MirrorPlacementTip = "Mirrors the placement of the keypad on the prop.\nThe mirrored keypad will not count towards your keypad limit.\nThey are welded together, and removing either of the keypads will remove the other.\nThey will be automatically linked together for you.",

		-- 3.2.0
		RainbowBackground = "Rainbow Background",

		-- 3.1.0
		KeypadOnlyFadingDoors = "NOT A FADING DOOR",

		-- 3.0.2
		PaymentPrompt = "This keypad will charge you %s for access.\nWould you like to continue?",
		PaymentNamedPrompt = "\"%s\" will charge you %s for access.\nWould you like to continue?",
		PaymentPromptTitle = "Payment Required",

		-- 3.0.1
		CrackerNotLinked = "NOT LINKED",

		-- 3.0.0
		CrackerWaiting = "WAITING",
		CrackerTooFar = "TOO FAR",
		CrackerReady = "READY",
		CrackerCantCrack = "CANT CRACK",
		CrackSuccess = "SUCCESS",
		CrackFailed = "FAILED",
		KeypadCracker = "Keypad Cracker",
		NoneProfileError = "You cannot use the persistent keypads tool whilst the \"none\" profile is active",
		NoneProfileToolscreen = "\"none\" profile is active",

		-- 2.4.0
		DoorLock = "Lock Door",
		DoorLockTip = "Locks the door automatically for you",
		DisableMapObjTip = "When enabled, the map object will be disabled; nothing will be able to interact with it (including battering rams, lockpicks, etc.) and it can only be interacted with via the keypad.\n\nFor doors, this will automatically keep them locked.",
		Undo_bkeycard_pickup = "Undo Dropped Keycard",
		Undone_bkeycard_pickup = "Undone Dropped Keycard",
		FlagName = "Flag: %s",
		HelixFlag = "Helix Flag", -- do not translate Helix
		Flag = "Flag",

		-- 2.3.0
		KeypadImages = "Keypad Images",
		BanFromFeature = "Ban Player from Feature",
		UnbanFromFeature = "Unban Player from Feature",
		BannedFromFeature = "You are banned from this feature!",
		BannedFromFeatureAdmin = "Player successfully BANNED from feature",
		UnbannedFromFeatureAdmin = "Player successfully UNBANNED from feature",
		FadingDoorKey = "Open Key", -- key on keyboard that opens fading door
		FadingDoorKeyTip = "The key on your keyboard that opens the fading door",
		FadingDoorLinkTip = "You can link fading doors to keypads using the Linker tool",
		UncrackableIncompatibilitiesTip = "NOTE: Some keypad crackers may not be compatible and may ignore this",

		-- 2.2.0
		Access = "Access",
		AccessCharge = "Access Charge",
		AccessDenied = "Access Denied",
		AccessDeniedKey = "Access Denied Key",
		AccessDeniedKeyTip = "The key that will be pressed on your keyboard when access is denied",
		AccessDeniedNotificationTip = "Receive notifications when access is DENIED from someone on this keypad?",
		AccessGranted = "Access Granted",
		AccessGrantedKey = "Access Granted Key",
		AccessGrantedKeyTip = "The key that will be pressed on your keyboard when access is granted",
		AccessGrantedNotificationTip = "Receive notifications when access is GRANTED to someone on this keypad?",
		AccessLogs = "Access Logs",
		KeypadAccessLogs = "Keypad Access Logs",
		AccessLogsWarrant = "You need a warrant in order to be able to view the access logs of this keypad.",
		AccessTable = "Access Table",
		ActiveSound = "Active Sound",
		AddGroup = "Add %s",
		Added = "Added",
		AdminMenu = "Admin Menu",
		AdminTool = "Admin Tool",
		All = "All",
		AllSuperiorKeycards = "All Superior Keycards",
		AllSuperiorRanks = "All Superior Ranks",
		Appearance = "Appearance",
		AreYouSureDeleteImage = "Are you sure you want to delete this image?",
		AuthMode = "Auth Mode",
		AutoFadingDoor = "Auto Fading Door",
		AutoFadingDoorTip = "Automatically create & link fading doors when creating a keypad on the prop you're looking at",
		BackgroundColor = "Background Color",
		Behaviour = "Behaviour",
		Blacklist = "Blacklist",
		BlacklistTip = "Who should access be denied from?\nThe blacklist is prioritized over the whitelist.",
		Blacklisted = "Blacklisted",
		Broken = "Broken",
		Buttons = "Buttons",
		CanKeypadCrack = "Can Keypad Crack",
		Cancel = "Cancel",
		Charge = "Charge",
		ChargeUnauthorized = "Only charge unauthorized users",
		ChargeUnauthorizedTip = "Should only unauthorized (blacklisted/not whitelisted) users be charged for access,\nor should everyone be charged for access?",
		CheckingURL = "Checking URL... please wait",
		Cleaned__bkeypads_fading_doors = "Cleaned Fading Doors (bKeypads)",
		Cleaned_bKeypads = "Cleaned Keypads",
		Cleanup__bkeypads_fading_doors = "Fading Doors (bKeypads)",
		Clear = "Clear",
		ClearAccessMatrixConfirm = "Are you sure you want to clear the access table?",
		CloseSound = "Close Sound",
		Configuration = "Configuration",
		CopiedExclamation = "Copied!",
		CopyName = "Copy Name",
		CopySteamID = "Copy SteamID",
		CopySteamID64 = "Copy SteamID64",
		CopyValue = "Copy Value",
		CustomEllipsis = "Custom...",
		DBinderTip = "Right click to remove",
		Delay = "Delay",
		Delete = "Delete",
		DeleteImage = "Delete Image",
		DeleteSaveConfirm = "Are you sure you want to delete save \"%s\"?",
		Denied = "Denied",
		Destructible = "Destructible",
		Destruction = "Destruction",
		DisableMapObj = "Disable Map Object",
		Dismiss = "Dismiss",
		DomainNotWhitelisted = "That domain is not whitelisted!",
		Done = "Done",
		Doors = "Doors",
		DroppedKeycard = "Dropped Keycard",
		DroppedKeycardHideToHolders = "Hide To Holders",
		DroppedKeycardHideToHoldersTip = "If checked then players who pickup this keycard will not be able to see it on the ground afterwards.\n\nWARNING: Due to a Gmod bug, currently it is not possible to hide the keycards and prevent players colliding with them, meaning they could get pushed around by confused players who can't see them.",
		DroppedKeycardLevel = "Level(s)",
		DroppedKeycardPersistenceTip = "If checked this dropped keycard will spawn every time the map is loaded.\n\nRight click on the dropped keycard with the Billy's Keypads Persistence tool (found in Spawn Menu > Admin Tab > Persistence) to delete it from the map.\n\nYou can also manipulate the keycard with your physgun to place + save it to a more desirable location.",
		DroppedKeycardPhysics = "Enable Physics",
		DroppedKeycardPhysicsTip = "If checked then the dropped keycard can be moved around.\n\nIf persistent, this will disable the keycard's position being saved on server shut down or when moved with the physgun.",
		DroppedKeycardPlayerModel = "Player Model",
		DroppedKeycardQuantity = "Quantity",
		DroppedKeycardQuantityInfinite = "Infinite",
		DroppedKeycardTouchToPickup = "Touch To Pickup",
		DroppedKeycardTouchToPickupTip = "If checked then players can walk over/touch this keycard to pick it up, as well as press E on it.",
		Enable = "Enable",
		EnterUsergroup = "Enter the name of the usergroup",
		Error = "Error",
		FaceID = "FaceID",
		FaceIDTip = "Use facial scanning for authentication",
		FadingDoor = "Fading Door",
		FadingDoorCreated = "Fading door created!",
		FadingDoorHelp = "The Fading Door tool allows you to make almost any prop into a door!\n\nFading Doors can linked to a keypad using the Linker tool, allowing you to control access to your base, creations or valuables.",
		FadingDoorRemoved = "Fading door removed!",
		FadingDoorSettingsCopied = "Fading door settings copied!",
		FadingDoorUpdated = "Fading door updated!",
		Finished = "Finished",
		Freeze = "Freeze",
		FreezeTip = "Whether the keypad should be frozen when it is spawned",
		Friends = "Friends",
		General = "General",
		Granted = "Granted",
		GroupAgendaGroup = "Agenda Group",
		GroupCustomLuaFunction = "Custom Lua Function",
		GroupCustomTeamGroup = "Custom Team Group",
		GroupDemoteGroup = "Demote Group",
		GroupDoorGroup = "Door Group",
		GroupJobCategory = "Job Category",
		GroupKeycardLevel = "Keycard Level",
		GroupMe = "Me",
		Hacked = "Hacked",
		HealthAdded = "+%d HP",
		Help = "Help",
		HideMapObj = "Hide",
		HideMapObjTip = "This will prevent the button from being rendered in the world.\n\nThis may not work on some buttons due to the map; redirect +use may be more appropriate if so.",
		HoldLength = "Hold Length:",
		HoldLengthTip = "How long should the keypad output for in seconds?",
		Idle = "Idle",
		ImageAlreadyExists = "You've already added this image (\"%s\")",
		ImageName = "Image name...",
		ImageURL = "Image URL",
		Indestructible = "Indestructible",
		InitialDelay = "Initial Delay:",
		InitialDelayTip = "How long should the keypad wait in seconds before outputting?",
		InvalidImage = "Invalid image:\n",
		InvalidURL = "That was an invalid URL. Examples:\n\nhttps://i.imgur.com/9j3U3SY.jpg\nhttps://i.imgur.com/auA1H2y.jpg",
		Job = "Job",
		Jobs = "Jobs",
		JobsSelector = "Job(s) Selector",
		Key = "Key",
		Keycard = "Keycard",
		KeycardDrop = "Drop",
		KeycardInstructions = "Left click on a keycard scanner to insert your keycard\n\nRight click to identify yourself\n\nR/RELOAD to open the keycard inventory",
		KeycardLevel = "Level %d",
		KeycardLevels = "Levels",
		KeycardSwitch = "Switch",
		KeycardTip = "Use keycards for authentication",
		KeypadAccessMatrixCopied = "Copied keypad access table!",
		KeypadAccessMatrixCopyError = "There was an error copying the access table of this keypad - sorry!",
		KeypadAccessMatrixCopying = "Downloading keypad access table...",
		KeypadAccessTip2 = "Right-click on a line to remove it",
		KeypadBattery = "Keypad Battery",
		KeypadBroken = "Keypad broken!",
		KeypadHackedAdminHidden = "[CLICK TO VIEW]",
		KeypadMethod = "Method",
		KeypadNameTip = "Give a friendly name to your keypad.\nThis will show up in notifications, and can help staff members identify your keypad in the logs.",
		KeypadOnlyFadingDoor = "This fading door can only be opened and closed via a keypad!",
		KeypadRepaired = "Keypad repaired!",
		KeypadShield = "Keypad Shield",
		KeypadShieldBattery = "Keypad Shield Battery",
		LastSaved = "Last Saved: %s",
		LastUpdated = "Last Updated",
		LinkTypeButton = "MAP BUTTON LINK",
		LinkTypeDoor = "MAP DOOR LINK",
		LinkTypeFadingDoor = "FADING DOOR LINK",
		LinkTypeKeypad = "KEYPAD LINK",
		LinkTypeMap = "MAP OBJECT LINK",
		LinkedSuccessfully = "Linked successfully!",
		Linker = "Linker",
		LinkerHelp = "The Linker tool allows you to link fading doors, map doors and map buttons to keypads.\n\nWith the Linker tool, you can even link two keypads together, meaning they'll share the same access configuration!",
		LoadSave = "Load Save",
		LoadSaveFailed = "Failed to load this save! It may be corrupted, too old, or a bug/error occurred.",
		LoadSaveWarning = "Are you sure you want to load save \"%s\"?\nYou will lose any unsaved settings.",
		LoadingEllipsis = "Loading...",
		LogoImage = "Logo/Image",
		Look = "Look",
		ManualSteamID = "SteamID/SteamID64/Steam Profile Link",
		ManualSteamIDError = "We could not recognize the SteamID, SteamID64 or Steam Profile Link you entered.\nExamples:\n\nSteamID: %s\nSteamID64: %s\nSteam Profile Link: %s\nSteam Profile Link: %s",
		ManualSteamIDNetworkError = "There was a network error that prevented us from parsing this Steam profile link.\nPlease try again later or manually enter a SteamID/SteamID64.",
		ManualSteamIDProfileError = "We couldn't extract a SteamID from this Steam profile link - please check the link and try again.",
		ManualSteamIDProfileNotFound = "There is no Steam user at this profile link!\nPlease try again later or manually enter a SteamID/SteamID64.",
		MapDoorToggleTip = "This will cause the door to be opened or closed but not reverted when the keypad has finished its output.",
		MapDoubleToggle = "Double Toggle",
		MapDoubleToggleTip = "This will cause the button be toggled twice (PRESS .. PRESS).",
		MapHold = "Hold",
		MapHoldTip = "This will cause the button to be held down until the keypad has completed its \"Hold Length\" (PRESS .. WAIT .. DEPRESS)",
		MapLinking = "Map Linking",
		MapPreventLockpick = "Prevent Lockpick",
		MapPreventLockpickTip = "On DarkRP, this will prevent the door from being lockpicked.",
		MapRedirectUse = "Redirect +use to Keypad",
		MapRedirectUseTip = "This will cause any player trying to use the map object to have that +use redirected to the keypad.",
		MapToggle = "Toggle",
		MapToggleTip = "This will cause the button to be toggled once (PRESS) rather than the default (PRESS .. DEPRESS).",
		MaxHealth = "Max Health",
		Mode = "Mode",
		Mouse = "Mouse",
		Name = "Name",
		Nearby = "Nearby",
		NewImage = "+ New",
		NewImageSubtitle = "Enter the URL of the image.\n\n* Must be hosted on a whitelisted domain\n* Recommended dimensions: 256x256\n* Must be a JPEG or PNG\n* Maximum size: 2 MB\n* Maximum dimensions: 1024x1024",
		NewImageTitle = "New Image",
		No = "No",
		NoCollide = "No Collide",
		NoCollideTip = "Whether the keypad should collide with players and entities or not - don't worry, it won't fall out of the world",
		NoData = "No Data",
		None = "None",
		NotPersistent = "Not Persistent",
		Notification_Access = "Access was %s to %s",
		Notification_Access_Named = "Access was %s to %s for keypad %s",
		Notification_DENIED = "DENIED",
		Notification_GRANTED = "GRANTED",
		Notification_PaymentCantAfford = "You can't afford the %s charge for access to this keypad!",
		Notification_PaymentCantAfford_Named = "You can't afford the %s charge for access to %s!",
		Notification_PaymentReceived = "You've received %s from %s for keypad access!",
		Notification_PaymentReceived_Named = "You've received %s from %s for access to %s!",
		Notification_PaymentTaken = "You've paid %s to access this keypad",
		Notification_PaymentTaken_Named = "You've paid %s to access %s",
		Notifications = "Notifications",
		Offline = "Offline",
		Online = "Online",
		OpenSound = "Open Sound",
		Optimizing = "Optimizing: %s",
		OwnedBy = "Owned By",
		PIN = "PIN",
		PINTip = "Use 1 to 6 digit PINs for authentication\nTIP: You can use your numpad to input PINs on keypads!",
		Payment = "Payment",
		PaymentAboveMaximum = "The maximum amount you can charge is %s",
		PaymentBelowMinimum = "The minimum amount you can charge is %s",
		PaymentEntry = "Enter how much you want to charge people for entry.\nThey will be warned before they are charged.",
		PaymentMaximum = "Maximum: %s",
		PaymentMinimum = "Minimum: %s",
		Persistence = "Persistence",
		PersistenceHelp = "This tool allows you to create persistent keypads - keypads that persist after a server restart.\n\nThe tool also has a powerful feature called profiles, which allow you to create separate persistent keypad configurations on the same map, and switch between them on the fly.\n\nNOTE: If you've made changes to a persistent keypad, such as moving its position or angle, you'll need to press your RELOAD key on it to save the changes.",
		Persistent = "Persistent",
		PersistentKeycardSave = "Persistent dropped keycard saved!",
		Player = "Player",
		Players = "Players",
		PlayersSelector = "Player(s) Selector",
		Preview = "Preview",
		Profile = "Profile",
		ProfileSwitchedChat = "Persistent profile switched to \"%s\"",
		Profiles = "Profiles",
		Properties = "Properties",
		PseudoMapLink = "Pseudolink",
		PseudoMapLinkTip = "When enabled, the linked keypad will simply do nothing to the map object when access is granted/denied. This allows you to simply just disable lockpicking, +redirect use, disable or hide buttons and doors without the keypad affecting them.",
		Recent = "Recent",
		Refresh = "Refresh",
		Remove = "Remove",
		RepeatDelay = "Repeat Delay:",
		RepeatDelayTip = "How long should the keypad wait in seconds in between output repeats?",
		Repeats = "Repeats:",
		RepeatsTip = "How many times should the keypad repeat its output?",
		Reset = "Reset",
		ResetAllData = "Reset All Billy's Keypads Data",
		ResetAllDataAreYouSure = "Are you sure you want to reset all Billy's Keypads Data?\nThis can be used to fix errors if your local files have been corrupted.\nThis will reset all your settings, saved keypads, caches, etc and return Billy's Keypads back to a clean slate for you.\n\nIf you're only getting errors on this server, Billy's Keypads might be outdated. Ask the server owner if they have kept the script up to date!",
		ResetSettings = "Reset Settings",
		ResetSettingsAreYouSure = "Are you sure you want to reset the settings?\nThe spawn menu will be reloaded.",
		Reversed = "Reversed",
		SBoxLimit__bkeypads_fading_doors = "You've hit the Fading Doors (bKeypads) limit!",
		SBoxLimit_bKeypads = "You've hit the Keypads limit!",
		Save = "Save",
		SaveKeypad = "Save Keypad",
		SaveKeypadAlreadyExists = "This file already exists, would you like to overwrite it?\nFile was last modified on %s",
		SaveKeypadFileName = "Saved keypad file name:",
		SaveLoadTip = "You can save and load keypad configurations here!",
		SavePersistentKeypads = "Save Persistent Keypads",
		SavedKeypads = "Saved Keypads",
		Scanning = "Scanning",
		ScanningStatus = "Scanning Status",
		Search = "Search",
		SearchEllipsis = "Search...",
		SetLogoImage = "Set Logo/Image",
		SetPayment = "Set Payment",
		SetPaymentTip = "Charge people for access to this keypad",
		Setting_3D2DDistance = "3D2D Render Distance",
		Setting_3D2DDistanceTip = "At what distance should 3D2D GUI start to fade out? (e.g. keypad screens, keycard decals, keycard identification etc.)",
		Setting_Accessibility = "Accessibility",
		Setting_AutoThreshold = "Auto FPS Threshold",
		Setting_AutoThresholdTip = "What FPS should Auto start making optimizations at?",
		Setting_CustomImages = "Custom Images",
		Setting_CustomImagesTip = "If you don't want to see custom images on keypads, you can force disable them here. You'll still be able to see your own custom images.",
		Setting_CustomImages_Imgur = "Imgur only",
		Setting_CustomImages_ImgurTip = "Custom images can be used to identify your IP address. It is very difficult to link an IP address to each player on the server, but if you are concerned about security you can force custom images to be Imgur.com only.\n\nNOTE: By default, Imgur is the only whitelisted custom images source but this can be changed by the server owner (who already knows your IP address anyway)",
		Setting_DrawKeypadProperties = "Draw Keypad Properties",
		Setting_DrawKeypadPropertiesTip = "Draws keypad properties under keypads you are about to place.",
		Setting_KeycardTextures = "Disable Dynamic Keycard Textures",
		Setting_KeycardTexturesTip = "Dynamic Keycard Textures are generally very well optimized but low end PCs or FPS draining servers may struggle.",
		Setting_NotificationsMax = "Maximum Notifications",
		Setting_NotificationsMaxTip = "The maximum number of notifications that can appear before old ones are discarded.",
		Setting_NotificationsTextSize = "Text Size",
		Setting_NotificationsTime = "Notification Time",
		Setting_NotificationsTimeTip = "How long should notifications be shown for before disappearing?",
		Setting_Optimizations = "Optimizations",
		Setting_OptimizationsTip = "Billy's Keypads makes performance optimizations based on your game's FPS.\n\nAuto: Tracks your FPS and makes optimizations on the fly\nNone: No optimizations are made\nPotato: All optimizations are forced",
		Setting_Optimizations_Auto = "Auto",
		Setting_Optimizations_Potato = "Potato",
		Setting_Other = "Other",
		Setting_PINInputMode = "PIN Input Mode",
		Setting_PINInputModeTip = "How do you prefer to enter keypad PINs?\n\nLook = Look at each button and press E\nMouse = Press E on keypad to release mouse and click buttons",
		Setting_TooltipSize = "Tooltip Text Size",
		Settings = "Settings",
		Shield = "Shield",
		ShieldAdded = "+%d Shield",
		Size = "Size",
		Slant = "Slant Keypad",
		SlantTip = "Gives the (randomized) effect of the keypad just barely hanging onto the wall",
		Slanted = "Slanted",
		Sounds = "Sounds",
		Spawn = "Spawn",
		SpawnDroppedKeycard = "Spawn Dropped Keycard",
		SpawnMenuKeypad = " Keypad",
		SteamFriends = "Steam Friends",
		SteamIDFinder = "SteamID Finder",
		Switch = "Switch",
		Team = "Team",
		Teams = "Teams",
		Time = "Time",
		ToggleActive = "Toggle Active",
		ToolHelp1 = "Keypads allow you to control access to doors, fading doors, Wiremod components, and more.",
		ToolHelp2 = "You can give people access to keypads through keycards and facial recognition, which can detect the SteamID, usergroup, job/team of a friend.",
		ToolHelp3 = "Through custom Lua functions, the server developers can add more functionality, such as level, gangs/parties, etc.",
		ToolHelp4 = "However, your keypads can be cracked by keypad crackers; listen out for beeping noises!",
		ToolScreenNoPermission = "You don't have permission to use this!",
		ToolScreenNoPermissionEnt = "You don't have permission for this entity!",
		Tutorial = "Tutorial",
		Type = "Type",
		Uncrackable = "Uncrackable",
		UncrackableTip = "Whether the keypad is crackable by a keypad cracker",
		Undo_bKeypad = "Keypad",
		Undo_bKeypads_Button_Link = "Button Link (bKeypads)",
		Undo_bKeypads_Door_Link = "Door Link (bKeypads)",
		Undo_bKeypads_FadingDoor = "Fading Door (bKeypads)",
		Undo_bKeypads_FadingDoor_Link = "Fading Door Link (bKeypads)",
		Undo_bKeypads_Keypad_Link = "Keypad Link (bKeypads)",
		Undo_bKeypads_Map_Link = "Map Link (bKeypads)",
		Undone_bKeypad = "Undone Keypad",
		Undone_bKeypads_Button_Link = "Undone Button Link (bKeypads)",
		Undone_bKeypads_Door_Link = "Undone Door Link (bKeypads)",
		Undone_bKeypads_FadingDoor = "Undone Fading Door (bKeypads)",
		Undone_bKeypads_FadingDoor_Link = "Undone Fading Door Link (bKeypads)",
		Undone_bKeypads_Keypad_Link = "Undone Keypad Link (bKeypads)",
		Undone_bKeypads_Map_Link = "Undone Map Link (bKeypads)",
		Unknown = "Unknown",
		UnlinkedSuccessfully = "Unlinked successfully!",
		Unnamed = "(Unnamed)",
		Usergroup = "Usergroup",
		Value = "Value",
		ViewProfile = "View Profile",
		Weld = "Weld",
		WeldTip = "Whether the keypad should be welded when it is spawned",
		When = "When",
		Whitelist = "Whitelist",
		WhitelistTip = "Who should access be granted to?",
		Whitelisted = "Whitelisted",
		WhitelistedDomains = "Whitelisted Domains",
		WhitelistedDomainsTip = "This server only allows the following image URL domains:",
		Who = "Who",
		WiremodTip = "Whether to enable Wiremod inputs and outputs on this keypad or not",
		Yes = "Yes",
		s_hour = "%d hour ago",
		s_hours = "%d hours ago",
		s_minute = "%d minute ago",
		s_minutes = "%d minutes ago",
		s_second = "%d second ago",
		s_seconds = "%d seconds ago",
		["tool.bkeypads.copy"] = "Copy Keypad Access Table",
		["tool.bkeypads.create_update"] = "Create/Update Keypad",
		["tool.bkeypads.desc"] = "Creates keypads for securing access to doors, fading doors, etc.",
		["tool.bkeypads.name"] = "Billy's Keypads",
		["tool.bkeypads.switch_linker"] = "Switch to Linker Tool",
		["tool.bkeypads_admin_tool.desc"] = "View keypad links, access tables, properties and access logs",
		["tool.bkeypads_admin_tool.focus"] = "Focus on keypad",
		["tool.bkeypads_admin_tool.help"] = "The admin tool can be used to view a variety of information about a keypad.\n\nLook at a keypad to show its properties.\n\nLeft click to focus on the keypad.\nRight click to unfocus the keypad.\n\nPress RELOAD to open the admin menu (properties, access logs, access table.)",
		["tool.bkeypads_admin_tool.menu"] = "View admin menu",
		["tool.bkeypads_admin_tool.name"] = "Admin Tool",
		["tool.bkeypads_admin_tool.unfocus"] = "Unfocus",
		["tool.bkeypads_breaker.break_keypad"] = "Break keypad",
		["tool.bkeypads_breaker.desc"] = "\"Breaks\" keypads for cinematic effect",
		["tool.bkeypads_breaker.help"] = "\"Breaks\" keypads for cinematic effect. Broken keypads cannot be used, and will keep any linked map entities, doors, fading doors and keys open & unlocked.\n\nThis is great for server events where you want to simulate hacked or faulty security systems.",
		["tool.bkeypads_breaker.name"] = "Keypad Breaker",
		["tool.bkeypads_breaker.repair_keypad"] = "Repair keypad",
		["tool.bkeypads_fading_door.copy"] = "Copy settings",
		["tool.bkeypads_fading_door.desc"] = "Makes anything into a fading door",
		["tool.bkeypads_fading_door.door"] = "Create/update fading door",
		["tool.bkeypads_fading_door.info1"] = "Fading doors allow you to turn any prop into a door which players can walk through",
		["tool.bkeypads_fading_door.info2"] = "The fading door can only be opened and closed via a keypad",
		["tool.bkeypads_fading_door.info3"] = "Use the Linker tool to link keypads to fading doors",
		["tool.bkeypads_fading_door.name"] = "Fading Doors",
		["tool.bkeypads_fading_door.remove"] = "Remove fading door",
		["tool.bkeypads_linker.Finished"] = "Finished",
		["tool.bkeypads_linker.desc"] = "Links keypads to fading doors, map objects and other keypads",
		["tool.bkeypads_linker.link_all"] = "Link to Keypad/Fading Door/Map Object",
		["tool.bkeypads_linker.link_fading_door"] = "Link to Fading Door",
		["tool.bkeypads_linker.link_keypad"] = "Link to Keypad",
		["tool.bkeypads_linker.link_map_obj"] = "Link to Map Object",
		["tool.bkeypads_linker.link_map_obj_info"] = "Don't forget to configure map object links to your liking in the tool settings!",
		["tool.bkeypads_linker.name"] = "Linker",
		["tool.bkeypads_linker.on_access_denied"] = "On Access Denied...",
		["tool.bkeypads_linker.on_access_granted"] = "On Access Granted...",
		["tool.bkeypads_linker.select"] = "Select Keypad",
		["tool.bkeypads_linker.switch_access"] = "Switch Access Mode",
		["tool.bkeypads_linker.switch_keypads"] = "Switch to Keypads Tool",
		["tool.bkeypads_linker.unlink_fading_door"] = "Unlink from Fading Door",
		["tool.bkeypads_linker.unlink_keypad"] = "Unlink from Keypad",
		["tool.bkeypads_linker.unlink_map_obj"] = "Unlink from Map Object",
		["tool.bkeypads_persistence.delete"] = "Delete Persistent Keypad",
		["tool.bkeypads_persistence.desc"] = "Allows you to create keypads that persist after server restarts",
		["tool.bkeypads_persistence.make_persistent"] = "Make Persistent",
		["tool.bkeypads_persistence.name"] = "Persistence",
		["tool.bkeypads_persistence.notification.created"] = "Created persistent keypad for profile \"%s\"",
		["tool.bkeypads_persistence.notification.deleted"] = "Deleted persistent keypad from profile \"%s\"",
		["tool.bkeypads_persistence.notification.updated"] = "Saved persistent keypad to profile \"%s\"",
		["tool.bkeypads_persistence.update"] = "Update Persistent Keypad",
	}
}]=])
A("addons/gms_bkeypads/lua/","bkeypads/lang/french.lua",[=[
-- Contributors:
-- yam (STEAM_0:0:89734076)
-- AL4aZ (STEAM_0:1:36450381)

return {
	Name = "French",
	Flag = "flag16/fr.png",
	Phrases = {
		-- 3.2.0
		RainbowBackground = "Fond arc-en-ciel",

		-- 3.1.0
		KeypadOnlyFadingDoors = "PAS DE FADING DOOR",

		-- 3.0.2
		PaymentPrompt = "Ce keypad vous facturera %s pour l'accès.\nVoulez-vous continuer?",
		PaymentNamedPrompt = "\"%s\" vous facturera %s pour l'accès.\nVoulez-vous continuer?",
		PaymentPromptTitle = "Paiement Requis",

		-- 3.0.1
		CrackerNotLinked = "NON LIÉ",

		-- 3.0.0
		CrackerWaiting = "ATTENDRE",
		CrackerTooFar = "TROP LOIN",
		CrackerReady = "PRÊT",
		CrackerCantCrack = "NE PEUT PAS CRACKER",
		CrackSuccess = "SUCCESS",
		CrackFailed = "FAILED",
		KeypadCracker = "Keypad Cracker",
		NoneProfileError = "Vous ne pouvez pas utiliser des keypads persistants lorsque \"none\" le profil est actif",
		NoneProfileToolscreen = "\"none\" le profil est actif",

		-- 2.4.0
		DoorLock = "Verrouiller la porte",
		DoorLockTip = "Verrouille la porte automatiquement pour vous",
		DisableMapObjTip = "Lorsqu'il est activé, l'objet de la carte sera désactivé; rien ne pourra interagir avec lui (y compris les béliers, les crochets, etc.) et il ne peut être interagi que via le keypad.\n\nPour les portes, cela les maintiendra automatiquement verrouillées.",
		Undo_bkeycard_pickup = "Annuler la carte abandonnée",
		Undone_bkeycard_pickup = "Carte-clé perdue annulée",
		FlagName = "Drapeau: %s",
		HelixFlag = "Helix Flag", -- do not translate Helix
		Flag = "Flag",

		-- 2.3.0
		KeypadImages = "Keypad Images",
		BanFromFeature = "Interdire le joueur de la fonctionnalité",
		UnbanFromFeature = "Retirer le joueur de la fonctionnalité",
		BannedFromFeature = "Vous êtes banni de cette fonctionnalité!",
		BannedFromFeatureAdmin = "Joueur banni avec succès de la fonctionnalité",
		UnbannedFromFeatureAdmin = "Joueur déban avec succès de la fonctionnalité",
		FadingDoorKey = "Ouvrir la clé", -- touche du keypad qui ouvre la porte qui s'efface
		FadingDoorKeyTip = "La touche de votre keypad qui ouvre la porte qui s'estompe",
		FadingDoorLinkTip = "Vous pouvez lier les portes qui s'effacent aux keypads à l'aide de l'outil Linker",
		UncrackableIncompatibilitiesTip = "NOTE: Certains crackers de keypad peuvent ne pas être compatibles et peuvent ignorer cela",

		-- 2.2.0
		Access = "Accès",
		AccessCharge = "Accès taxé",
		AccessDenied = "Accès refusé",
		AccessDeniedKey = "Touche accès non autorisé",
		AccessDeniedKeyTip = "Correspond à la touche de votre clavier activée lorsque vous obtenez un accès refusé",
		AccessDeniedNotificationTip = "Voulez vous recevoir des notifiations lorsqu'une personne obtient un accès non autorisé sur ce pavé numérique ?",
		AccessGranted = "Accès autorisé",
		AccessGrantedKey = "Touche accès autorisé",
		AccessGrantedKeyTip = "Correspond à la touche de votre clavier activée lorsque vous obtenez un accès autorisé",
		AccessGrantedNotificationTip = "Voulez-vous recevoir des notifications lorsqu'une personne obtient un accès autorisé sur ce pavé numérique ?",
		AccessLogs = "Historique des accès",
		AccessLogsTitle = "Historique des accès du pavé numérique",
		AccessLogsWarrant = "Vous devez avoir une autorisation pour consulter l'historique des accès de ce pavé numérique.",
		AccessTable = "Liste des accès",
		ActiveSound = "Son d'activation",
		AddGroup = "Ajouter %s",
		Added = "Ajouté",
		AdminMenu = "Menu Administrateur",
		AdminTool = "Outil Administrateur",
		All = "Tous",
		AllSuperiorKeycards = "Toutes les cartes d'accès supérieures",
		Appearance = "Apparence",
		AreYouSureDeleteImage = "Êtes-vous sûr de vouloir supprimer cette image?",
		AuthMode = "Mode d'authentification",
		AutoFadingDoor = "Création d'une porte automatique (Fading Door)", -- might be good to refer to the fading door expression as a lot of people better know this
		AutoFadingDoorTip = "Créer automatiquement une porte sur le prop ciblé lorsque vous y mettez un pavé numérique",
		BackgroundColor = "Couleur d'arrière plan",
		Behaviour = "Comportement",
		Blacklist = "Liste noire",
		BlacklistTip = "Les personnes qui se verront refuser l'accès?\nLa liste noire (blacklist) est prioritaire sur la liste blanche (whitelist).",
		Blacklisted = "Mis sur liste noire",
		Broken = "Cassé",
		Buttons = "Boutons",
		CanKeypadCrack = "Possibilité de pirater le pavé numérique",
		Cancel = "Annuler",
		Charge = "Taxer",
		ChargeUnauthorized = "Taxer uniquement les personnes non autorisées",
		ChargeUnauthorizedTip = "Est-ce que les personnes non autorisés (dans la liste noire/pas dans la liste blanche) sont les seules à être taxées pour l'accès,\nou alors est-ce que l'on taxe toutes les personnes sans distinctions?",
		CheckingURL = "Vérification de l'URL... veuillez patienter",
		Cleaned__bkeypads_fading_doors = "Portes automatiques nettoyées(bKeypads)",
		Cleaned_bKeypads = "Pavés numériques néttoyés",
		Cleanup__bkeypads_fading_doors = "Portes automatiques (bKeypads)",
		Clear = "Nettoyer",
		ClearAccessMatrixConfirm = "Êtes-vous sûr de vouloir effacer la liste des accès ?",
		CloseSound = "Son de fermeture",
		Configuration = "Configuration",
		CopiedExclamation = "Copié!",
		CopyName = "Copier le nom",
		CopySteamID = "Copier le SteamID",
		CopySteamID64 = "Copier le SteamID64",
		CopyValue = "Copier la valeur",
		CustomEllipsis = "Personnalisé...",
		DBinderTip = "Faites un clic droit pour supprimer",
		Delay = "Délai",
		Delete = "Supprimer",
		DeleteImage = "Supprimer l'image",
		DeleteSaveConfirm = "Êtes-vous sûr de vouloir supprimer la sauvegarde \"%s\"?",
		Denied = "Refusé",
		Destructible = "Déstructible",
		Destruction = "Déstruction",
		DisableMapObj = "Désactiver les objets de la carte",
		Dismiss = "Ignorer",
		DomainNotWhitelisted = "Ce nom de domaine n'est pas autorisé !",
		Done = "Fait",
		Doors = "Porte",
		DroppedKeycard = "Déposer carte d'accès",
		DroppedKeycardHideToHolders = "Cacher aux personnes déjà en possession d'une carte",
		DroppedKeycardHideToHoldersTip = "Si coché alors les joueurs, ayant ramassé une carte d'accès, ne seront pas en mesure de les voir de nouveau au sol.\n\nATTENTION : Du fait d'un bug Gmod, il est actuellement impossible de cacher et d'enlever la collision des cartes avec les joueurs, autrement dit elles pourraient être pousées par des joueurs ne les voyant pas.",
		DroppedKeycardLevel = "Niveau(x)",
		DroppedKeycardPersistenceTip = "Si coché alors cette carte d'accès apparaitra à chaque chargement de la map.\n\nFaites clique droit sur la carte d'accès avec l'outil de persistence < Billy's Keypads > (vous pouvez le trouver dans Spawn Menu > Admin Tab > Persistence) afin de le supprimer définitivement de la map. \n\nVous pouvez aussi manipuler la carte d'accès avec votre physgun afin de la déplacer et de la sauvegarder à un meilleur emplacement.",
		DroppedKeycardPhysics = "Activer la physique",
		DroppedKeycardPhysicsTip = "Si coché alors la carte d'accès peut être déplacée à volonté.\n\nSi persistant alors la dernière position ne sera pas prise en compte, que ce soit la derniere avant l'extinction du serveur ou celle à la suite d'un déplacement via physgun.",
		DroppedKeycardPlayerModel = "Modèle du joueur",
		DroppedKeycardQuantity = "Quantité",
		DroppedKeycardQuantityInfinite = "Infini",
		DroppedKeycardTouchToPickup = "Toucher pour ramasser",
		DroppedKeycardTouchToPickupTip = "Si coché alors les joueurs pourront ramasser la carte juste en la touchant ou en passant dessus, de même lorsque l'on appuiera sur E.",
		Enable = "Activer",
		EnterUsergroup = "Entrer le nom du groupe utilisateur",
		Error = "Erreur",
		FaceID = "FaceID",
		FaceIDTip = "Utiliser la reconnaissance faciale comme mode d'authentification",
		FadingDoor = "Porte Automatique",
		FadingDoorCreated = "< Porte automatique > créée !",
		FadingDoorHelp = "L'outil < Porte automatique > permet de transformer n'importe quel prop en porte!\n\nLes portes peuvent être liées à des pavés numériques en utilisant l'outil < Liaison >, vous permettant de contrôler l'accès à vos bases, vos créations ou vos biens.",
		FadingDoorRemoved = "< Porte automatique > supprimée!",
		FadingDoorSettingsCopied = "Les propriétés de la porte automatique ont été copiées!",
		FadingDoorUpdated = "Porte automatique mise à jour!",
		Finished = "Terminé",
		Freeze = "Figer",
		FreezeTip = "Si le pavé numérique doit être figé ou non lorsqu'il apparaît",
		Friends = "Amis",
		General = "Général",
		Granted = "Autorisé",
		GroupAgendaGroup = "Groupe agenda",
		GroupCustomLuaFunction = "Fonctions Lua personnalisées",
		GroupCustomTeamGroup = "Groupe équipes",
		GroupDemoteGroup = "Groupe rétrogradés",
		GroupDoorGroup = "Groupe de porte",
		GroupJobCategory = "Catégorie métier",
		GroupKeycardLevel = "Niveau carte d'accès",
		GroupMe = "Moi",
		Hacked = "Piraté",
		HealthAdded = "+%d de Santé",
		Help = "Aide",
		HideMapObj = "Cacher",
		HideMapObjTip = "Cela permet de ne pas afficher le rendu du bouton.\n\nIl y'a un risque que ça ne marche pas sur certaines cartes; rediriger l'utilisation +use est plus approprié dans ce cas.",
		HoldLength = "Durée maintien:",
		HoldLengthTip = "Combien de temps va durer l'action du pavé numérique (en secondes)?",
		Idle = "Inactif",
		ImageAlreadyExists = "Vous avez déjà ajouté cette image (\"%s\")",
		ImageName = "Nom de l'image...",
		ImageURL = "URL de l'image",
		Indestructible = "Indéstructible",
		InitialDelay = "Délai initial:",
		InitialDelayTip = "Combien de temps va attendre un pavé numérique avant d'émettre une action?",
		InvalidImage = "Image invalide:\n",
		InvalidURL = "URL invalide. Exemples:\n\nhttps://i.imgur.com/9j3U3SY.jpg\nhttps://i.imgur.com/auA1H2y.jpg",
		Job = "Métier",
		Jobs = "Métiers",
		JobsSelector = "Sélecteur métier(s)",
		Key = "Clé",
		Keycard = "Carte d'accès",
		KeycardDrop = "Déposer",
		KeycardInstructions = "Clique gauche sur un scanneur pour passer votre carte d'accès\n\nClique droit pour vous identifier\n\nR/Recharger pour ouvrir l'inventaire de vos cartes",
		KeycardLevel = "Niveau %d",
		KeycardLevels = "Niveaux",
		KeycardSwitch = "Échanger",
		KeycardTip = "Utilise les cartes d'accès comme mode d'authentification",
		KeypadAccessLogs = "Scanneur d'historique",
		KeypadAccessMatrixCopied = "Liste des accès du pavé numérique copié !",
		KeypadAccessMatrixCopyError = "Il y'a eu une erreur lors de la copie de la liste des accès - désolé!",
		KeypadAccessMatrixCopying = "Téléchargement de la liste des accès du pavé numérique...",
		KeypadAccessTip2 = "Clique droit sur une ligne afin de la supprimer",
		KeypadBattery = "Batterie keypad",
		KeypadBroken = "Pavé numérique détérioré!",
		KeypadHackedAdminHidden = "[CLIQUER POUR VISUALISER]",
		KeypadMethod = "Méthode",
		KeypadNameTip = "Donnez un nom adapté à votre pavé numérique.\nIl va apparaître dans les notifications et peut aider les membres du staff à être identifié dans l'historique.",
		KeypadOnlyFadingDoor = "Cette porte automatique peut être uniquement ouverte et fermée via un pavé numérique!",
		KeypadRepaired = "Pavé numérique réparé!",
		KeypadShield = "Protection pour pavé numérique",
		KeypadShieldBattery = "Batterie protection keypad",
		LastSaved = "Dernière sauvegarde: %s",
		LastUpdated = "Dernière mise à jour",
		LinkTypeButton = "LIEN AVEC UN BOUTON DE LA CARTE",
		LinkTypeDoor = "LIEN AVEC UNE PORTE DE LA CARTE",
		LinkTypeFadingDoor = "LIEN AVEC UNE PORTE AUTOMATIQUE",
		LinkTypeKeypad = "LIEN AVEC UN PAVE NUMERIQUE",
		LinkTypeMap = "LIEN AVEC UN OBJET DE LA CARTE",
		LinkedSuccessfully = "Lié avec succès!",
		Linker = "Système de liaison",
		LinkerHelp = "L'outil de liaison vous permet de lier les portes automatiques, les portes et les boutons de la map à des pavés numériques.\n\nAvec cet outil, vous êtes également en mesure de lier deux pavés numériques ensemble, ce qui signifie qu'ils partageront la même configuration d'accès!",
		LoadSave = "Charger",
		LoadSaveFailed = "Échec de la sauvegarde! Cette sauvegarde est potentiellement corrompue, trop vielle ou une erreur s'est produite.",
		LoadSaveWarning = "Êtes-vous sûr de vouloir charger la sauvegarde \"%s\"?\nVous allez perdre tous les paramètres non sauvegardés.",
		LoadingEllipsis = "Chargement...",
		LogoImage = "Logo/Image",
		Look = "Regard",
		ManualSteamID = "SteamID/SteamID64/Lien profil Steam",
		ManualSteamIDError = "Nous n'avons pas reconnu le SteamID, SteamID64 ou le lien de profil Steam saisi.\nExemples:\n\nSteamID: %s\nSteamID64: %s\nLien profil Steam: %s\nLien profil Steam: %s",
		ManualSteamIDNetworkError = "Une erreur réseau nous a empêché d'analyser le lien du profil Steam.\nVeuillez s'il vous plaît essayer plus tard de nouveau ou entrer un SteamID/SteamID64.",
		ManualSteamIDProfileError = "Nous n'avons pas pu extraire un SteamID depuis ce lien profil Steam - veuillez vérifier le lien et essayer de nouveau.",
		ManualSteamIDProfileNotFound = "Il n'existe pas d'utilisateur Steam pour ce lien !\nVeuillez réessayer plus tard ou entrer manuelle un SteamID/SteamID64.",
		MapDoorToggleTip = "Cela va permettre d'ouvrir ou de fermer la porte mais ne permettra pas de rétablir son état intial suite à l'action du pavé numérique.",
		MapDoubleToggle = "Double basculement",
		MapDoubleToggleTip = "Cela va permettre d'actionner deux fois le bouton (APPUYER .. APPUYER).",
		MapHold = "Maintenir",
		MapHoldTip = "Cela va permettre au bouton d'attendre un certain moment avant de terminer son action (APPUYER .. ATTENDRE .. RELACHER)",
		MapLinking = "Liaison de la carte",
		MapPreventLockpick = "Désactiver les pieds de biche",
		MapPreventLockpickTip = "Dans le cadre du DarkRP, cela interdit simplement l'utilisation des pieds de biche sur les portes automatiques.",
		MapRedirectUse = "Redirection < +use > vers un pavé numérique",
		MapRedirectUseTip = "Cela permet de transmettre toutes les actions d'un joueur sur un objet de la map vers l'utilisation d'un pavé numérique.",
		MapToggle = "Bascule",
		MapToggleTip = "Cela permet au bouton de basculer, ce qui équivaut au comportement (APPUYER) plutôt que le comportement par défaut (APPUYER .. RELACHER).",
		MaxHealth = "Vie maximale",
		Mode = "Mode",
		Mouse = "Souris",
		Name = "Nom",
		Nearby = "A proximité",
		NewImage = "+ Nouveau",
		NewImageSubtitle = "Entrer l'URL de l'image.\n\n* Doit obligatoirement être hebergé sur un nom de domaine autorisé\n* Dimensions recommandées: 256x256\n* Doit être de type JPEG or PNG\n* Taille maximale: 2 MB",
		NewImageTitle = "Nouvelle image",
		No = "Non",
		NoCollide = "Pas de collisions",
		NoCollideTip = "Est-ce que le pavé numérique aura des collisions avec les joueurs et entités ? - ne vous inquiétez pas, ça ne tombera pas en dehors de la carte si vous désactivez les collisions.",
		NoData = "Aucune donnée",
		None = "Aucune",
		NotPersistent = "Non persistant",
		Notification_Access = "L'accès a été %s à %s",
		Notification_Access_Named = "L'accès a été %s à %s pour le pavé numérique %s",
		Notification_DENIED = "REFUSÉ",
		Notification_GRANTED = "AUTORISÉ",
		Notification_PaymentCantAfford = "Vous ne pouvez pas payer les frais de %s pour accéder à ce pavé numérique!",
		Notification_PaymentCantAfford_Named = "Vous ne pouvez pas payer les frais de %s pour accéder à %s!",
		Notification_PaymentReceived = "Vous avez reçu %s de la part de %s pour un accès au pavé numérique!",
		Notification_PaymentReceived_Named = "Vous avez reçu %s de la part de %s pour l'accès à %s!",
		Notification_PaymentTaken = "Vous avez payé %s pour accéder à ce pavé numérique",
		Notification_PaymentTaken_Named = "Vous avez payé %s pour accéder à %s",
		Notifications = "Notifications",
		Offline = "Hors Ligne",
		Online = "En Ligne",
		OpenSound = "Son d'ouverture",
		Optimizing = "Optimisations: %s",
		OwnedBy = "Possédé par",
		PIN = "Code PIN",
		PINTip = "Utilise un code pin de 1 à 6 chiffres comme mode d'authentification\nAIDE: Vous pouvez utiliser votre pavé numérique d'ordinateur pour entrer le code PIN!",
		Payment = "Paiement",
		PaymentAboveMaximum = "La taxe maximale est de %s",
		PaymentBelowMinimum = "La taxe minimale est de %s",
		PaymentEntry = "Entrer le montant de la taxe pour y accéder.\nIls seront alertés de la taxe avant tout paiement de cette dernière.",
		PaymentMaximum = "Maximum: %s",
		PaymentMinimum = "Minimum: %s",
		Persistence = "Persistence",
		PersistenceHelp = "Cet outil vous permet de créer des pavés numériques permanents - Les pavés numériques permanents sont bien entendu présents après chaque relance du serveur.\n\nL'outil a également une fonctionnalité supplémentaire puissante qui vous permet de créer des configurations différentes pour la même carte, tout en sautant de l'une à l'autre à la volée.\n\nNOTE: Si vous avez effectué des modifications sur un pavé numériqué permanent, comme modifier sa position ou son angle, vous devrez appuyer sur votre touche \"Rechargement\" pour sauvegarder les modifications.",
		Persistent = "Persistant",
		PersistentKeycardSave = "Cartes d'accès permanentes sauvegardées!",
		Player = "Joueur",
		Players = "Joueurs",
		PlayersSelector = "Sélecteur Joueur(s)",
		Preview = "Prévisualisation",
		Profile = "Profil",
		ProfileSwitchedChat = "Profil permanent changé à \"%s\"",
		Profiles = "Profils",
		Properties = "Propriétés",
		PseudoMapLink = "Faux lien",
		PseudoMapLinkTip = "Si il est activé, le pavé numérique relié n'aura pas d'incidence sur l'objet de la carte lors de l'autorisation ou du dénie. Cela permet simplement de désactiver l'utilisation du pied de biche, de rediriger son utilisation, de désactiver ou de cacher les boutons et portes sans que le pavé numérique puisse les affécter.",
		Recent = "Récent",
		Refresh = "Actualiser",
		Remove = "Supprimer",
		RepeatDelay = "Répéter le délai:",
		RepeatDelayTip = "Quel est le temps d'attente en secondes entre les différentes répétitions du pavé numérique?",
		Repeats = "Répétitions:",
		RepeatsTip = "Combien de répétitions vont être appliquées par le pavé numérique?",
		Reset = "Réinitialiser",
		ResetAllData = "Réinitialiser toutes les données du script < Billy's Keypads >",
		ResetAllDataAreYouSure = "Êtes-vous sûr de vouloir supprimer les données du script < Billy's Keypads >?\nVous pouvez par exemple utiliser cette action pour des fichiers corrompus.\nCela engendrera la réinitialisation de tous les paramètres, les pavés numériques sauvegardés, les caches, etc et vous permettra de faire table rase.\n\nSi vous avez continuellement des erreurs sur votre serveur, le script < Billy's Keypads > n'est sûrement plus à jour. Demandez aux propriétaires du serveur si ils ont maintenu le script à jour!",
		ResetSettings = "Réinitialiser les paramètres",
		ResetSettingsAreYouSure = "Êtes-vous sûr de vouloir réinitialiser les paramètres?\nLe \"spawn menu\" va être rechargé.",
		Reversed = "Revenir",
		SBoxLimit__bkeypads_fading_doors = "Vous avez atteint la limite de porte automatique (bKeypads) !",
		SBoxLimit_bKeypads = "Vous avez atteint la limite de pavé numérique (bKeypads)!",
		Save = "Sauvegarder",
		SaveKeypad = "Sauvegarder le pavé numérique",
		SaveKeypadAlreadyExists = "Ce fichier existe déjà, voulez-vous le remplacer?\nLa dernière modification du fichier date de %s",
		SaveKeypadFileName = "Sauvegarde effectué pour le pavé numérique nommé :",
		SaveLoadTip = "Vous pouvez sauvegarder et charger des configurations de pavé numérique ici!",
		SavePersistentKeypads = "Sauvegarder les keypads permanents",
		SavedKeypads = "Pavés numériques sauvegardés",
		Scanning = "Scan en cours",
		ScanningStatus = "Statut du scan",
		Search = "Recherche",
		SearchEllipsis = "Recherche...",
		SetLogoImage = "Mettre le logo/l'image",
		SetPayment = "Mettre des frais d'accès",
		SetPaymentTip = "Taxer les personnes accédant à ce pavé numérique",
		Setting_3D2DDistance = "Distance rendu",
		Setting_3D2DDistanceTip = "A quelle distance doit on arrêter le rendu 3D2D ? (exemple, les écrans des pavés numériques, leurs formes, leurs identifications etc.)",
		Setting_Accessibility = "Accessibilité",
		Setting_AutoThreshold = "Seuil de FPS",
		Setting_AutoThresholdTip = "Quel est le seuil de FPS à partir duquel des optimisations seront automatiquement appliquées?",
		Setting_CustomImages = "Images personnalisées",
		Setting_CustomImagesTip = "Si vous ne voulez pas voir des images personnalisées sur les pavés numériques, vous pouvez forcer leur interdiction ici. Vous serez toujours en mesure de voir vos propres images personnalisées.",
		Setting_CustomImages_Imgur = "Uniquement Imgur",
		Setting_CustomImages_ImgurTip = "Les images personnalisées peuvent être utilisées pour trouver votre adresse IP. C'est très difficile de lier une adresse IP à chaque joueur sur le serveur mais si vous êtes soucieux de la sécurité vous pouvez restreindre les images uniquement en provenance de Imgur.\n\nNOTE: Par défaut, Imgur est la seule source d'image autorisée mais c'est à la main du propriétaire du serveur (qui connait déjà votre adresse IP au passage)",
		Setting_DrawKeypadProperties = "Afficher les propriétés du pavé numérique",
		Setting_DrawKeypadPropertiesTip = "Permet d'afficher les propriétés en dessous des pavés numériques que vous vous apprêtez à placer.",
		Setting_KeycardTextures = "Désactiver les textures dynamiques des pavés numériques",
		Setting_KeycardTexturesTip = "Les textures dynamiques sont généralement bien optimisées mais les PCs bas de gamme ou les serveurs en manque de FPS vont avoir des difficultés.",
		Setting_NotificationsMax = "Limite max notifs",
		Setting_NotificationsMaxTip = "Le nombre maximale de notifications pouvant apparaître avant de devoir effacer les anciennes",
		Setting_NotificationsTextSize = "Taille du texte",
		Setting_NotificationsTime = "Temps des notifs",
		Setting_NotificationsTimeTip = "Quelle est la durée d'affichage d'une notification avant de devoir la supprimer ?",
		Setting_Optimizations = "Optimisations",
		Setting_OptimizationsTip = "Le script < Billy's Keypads > adapte ses optimisations de performance en fonction de vos FPS.\n\nAuto: Surveille vos FPS et fait des optimisations à la volée\nAucune: Pas d'optimisations\nPatate: Toutes les optimisations sont forcées",
		Setting_Optimizations_Auto = "Auto",
		Setting_Optimizations_Potato = "Patate",
		Setting_Other = "Autre",
		Setting_PINInputMode = "Mode de saisie",
		Setting_PINInputModeTip = "Comment souhaitez vous saisir le code PIN?\n\nRegard = Regarder les differents boutons et appuyer sur E\nSouris = Appuyer sur E sur le pavé numérique et utiliser la souris pour intéragir avec les boutons",
		Setting_TooltipSize = "Taille texte aides",
		Settings = "Paramètres",
		Shield = "Protection",
		ShieldAdded = "+%d Protection",
		Size = "Taille",
		Slant = "Pavé numérique pendant/incliné",
		SlantTip = "Donne un effet au pavé numérique et nous laisse à penser qu'il est cassé tout en pendant sur le mur",
		Slanted = "Incliné",
		Sounds = "Sons",
		Spawn = "Apparaître",
		SpawnDroppedKeycard = "Faire apparaître une carte d'accès qui sera deposée",
		SpawnMenuKeypad = " " .. "Pavé numérique",
		SteamFriends = "Amis Steam",
		SteamIDFinder = "SteamID Finder",
		Switch = "Changer",
		Team = "Équipe",
		Teams = "Équipes",
		Time = "Temps",
		ToggleActive = "Basculement activé",
		ToolHelp1 = "Les pavés numériques vous permettent de contrôler l'accès des portes, des portes automatiques, des composants Wiremod et bien plus.",
		ToolHelp2 = "Vous pouvez donner des droits d'accès aux pavés numériques via des cartes d'accès ou par reconnaissance faciale, et ce par détection du SteamID, d'un groupe utilisateur, d'un métier/d'une équipe d'un ami.",
		ToolHelp3 = "A travers l'utilisation de fonctions Lua personnalisées, les développeurs peuvent ajouter plus de fonctionnalités comme la gestion des levels, des gangs/des clubs etc...",
		ToolHelp4 = "Cependant, vos pavés numériques sont exposés à des piratages notamment les < keypads crackers >, faites attention aux bruits des bips!",
		ToolScreenNoPermission = "Vous n'avez pas la permission pour utiliser cela!",
		ToolScreenNoPermissionEnt = "Vous n'avez pas la permission pour cette entité!",
		Tutorial = "Tutoriel",
		Type = "Type",
		Uncrackable = "Protéger des piratages",
		UncrackableTip = "Est-ce que le pavé numérique est résistant au piratage des < keypad crackers >",
		Undo_bKeypad = "Pavé numérique",
		Undo_bKeypads_Button_Link = "Lien bouton (bKeypads)",
		Undo_bKeypads_Door_Link = "Lien porte (bKeypads)",
		Undo_bKeypads_FadingDoor = "Porte automatique (bKeypads)",
		Undo_bKeypads_FadingDoor_Link = "Lien porte automatique (bKeypads)",
		Undo_bKeypads_Keypad_Link = "Lien pavé numérique (bKeypads)",
		Undo_bKeypads_Map_Link = "Lien objet map (bKeypads)",
		Undone_bKeypad = "Annulation pavé numérique",
		Undone_bKeypads_Button_Link = "Annulation lien bouton (bKeypads)",
		Undone_bKeypads_Door_Link = "Annulation lien porte (bKeypads)",
		Undone_bKeypads_FadingDoor = "Annulation porte automatique (bKeypads)",
		Undone_bKeypads_FadingDoor_Link = "Annulation lien porte automatique (bKeypads)",
		Undone_bKeypads_Keypad_Link = "Annulation lien pavé numérique (bKeypads)",
		Undone_bKeypads_Map_Link = "Annulation lien objet map (bKeypads)",
		Unknown = "Inconnu",
		UnlinkedSuccessfully = "Lien dissocié avec succès!",
		Unnamed = "(Anonyme)",
		Usergroup = "Groupe utilisateur",
		Value = "Valeur",
		ViewProfile = "Visualiser profil",
		Weld = "Souder",
		WeldTip = "Est-ce que le pavé numérique doit être soudé quand il apparaît?",
		When = "Quand",
		Whitelist = "Liste blanche",
		WhitelistTip = "A qui l'accès doit-il être accordé?",
		Whitelisted = "Mis sur liste blanche",
		WhitelistedDomains = "Domaines autorisés",
		WhitelistedDomainsTip = "Ce serveur permet uniquement de sourcer les images à partir des domaines suivants:",
		Who = "Qui",
		WiremodTip = "Voulez-vous activer les entrées/sorties Wiremod pour ce pavé numérique?",
		Yes = "Oui",
		s_hour = "il y'a %d heure",
		s_hours = "il y'a %d heures",
		s_minute = "il y'a %d minute",
		s_minutes = "il y'a %d minutes",
		s_second = "il y'a %d seconde",
		s_seconds = "il y'a %d secondes",
		["tool.bkeypads.copy"] = "Copier la liste des accès du pavé numérique",
		["tool.bkeypads.create_update"] = "Créer/Mettre à jour le pavé numérique",
		["tool.bkeypads.desc"] = "Créer des pavés numériques pour protéger l'accès des portes etc...",
		["tool.bkeypads.name"] = "Billy's Keypads",
		["tool.bkeypads.switch_linker"] = "Changer pour l'outil de Liaison",
		["tool.bkeypads_admin_tool.desc"] = "Visualiser les liens des pavés numériques, les listes des accès, les propriétés et l'historique",
		["tool.bkeypads_admin_tool.focus"] = "Cibler un pavé numérique",
		["tool.bkeypads_admin_tool.help"] = "L'outil administrateur peut être utilisé pour visualiser une variété d'informations à propos d'un pavé numérique.\n\nRegarder un pavé numérique pour afficher ses propriétés.\n\nClique gauche pour cibler un pavé numérique.\nClique droit pour ne plus cibler un pavé numérique.\n\nAppuyer \"Rechargement\" pour ouvrir l'interface administrateur (propriétés, historique d'accès, liste des accès.)",
		["tool.bkeypads_admin_tool.menu"] = "Voir l'interface administrateur",
		["tool.bkeypads_admin_tool.name"] = "Outil Administrateur",
		["tool.bkeypads_admin_tool.unfocus"] = "Ne plus cibler",
		["tool.bkeypads_breaker.break_keypad"] = "Casser le pavé numérique",
		["tool.bkeypads_breaker.desc"] = "\"Casse\" les pavés numériques et leur donne un effet de pendaison",
		["tool.bkeypads_breaker.help"] = "\"Casse\" les pavés numériques et leur donne un effet de pendaison. Les pavés numériques détériorés ne peuvent plus être utilisés et garderont tous les liens sur la map avec les entités, les portes et les états bloquées ou débloqués.\n\nC'est sympa pour les événements de serveur où l'on veut simuler une brèche ou une défaillance des systèmes de sécurité.",
		["tool.bkeypads_breaker.name"] = "Destructeur de pavé numérique",
		["tool.bkeypads_breaker.repair_keypad"] = "Réparer le pavé numérique",
		["tool.bkeypads_fading_door.copy"] = "Copier les paramètres",
		["tool.bkeypads_fading_door.desc"] = "Peut transformer n'importe quoi en une porte automatique",
		["tool.bkeypads_fading_door.door"] = "Créer/Mettre à jour une porte automatique",
		["tool.bkeypads_fading_door.info1"] = "Les portes automatiques vous permettent de transformer n'importe quel prop en une porte utilisable par tous",
		["tool.bkeypads_fading_door.info2"] = "La porte automatique peut seulement être ouverte et fermée via un pavé numérique",
		["tool.bkeypads_fading_door.info3"] = "Utiliser l'outil liaison afin de lier des pavés numériques à des portes automatiques",
		["tool.bkeypads_fading_door.name"] = "Portes automatiques",
		["tool.bkeypads_fading_door.remove"] = "Supprimer une porte automatique",
		["tool.bkeypads_linker.Finished"] = "Terminé",
		["tool.bkeypads_linker.desc"] = "Lier les pavés numériques aux portes automatiques, aux objets de la carte et à d'autres pavés numériques",
		["tool.bkeypads_linker.link_all"] = "Lier à un pavé numérique/une porte automatique/un objet de la carte",
		["tool.bkeypads_linker.link_fading_door"] = "Lier à une porte automatique",
		["tool.bkeypads_linker.link_keypad"] = "Lier à un pavé numérique",
		["tool.bkeypads_linker.link_map_obj"] = "Lier à un objet de la map",
		["tool.bkeypads_linker.link_map_obj_info"] = "N'oubliez pas de configurer les liens des objets de la carte selon vos souhaits et ce dans la partie paramètre de l'outil!",
		["tool.bkeypads_linker.name"] = "Liaison",
		["tool.bkeypads_linker.on_access_denied"] = "Pour un accès refusé...",
		["tool.bkeypads_linker.on_access_granted"] = "Pour un accès autorisé...",
		["tool.bkeypads_linker.select"] = "Sélectionner un pavé numérique",
		["tool.bkeypads_linker.switch_access"] = "Échanger le mode d'accès",
		["tool.bkeypads_linker.switch_keypads"] = "Changer pour l'outil pavé numérique",
		["tool.bkeypads_linker.unlink_fading_door"] = "Dissocier de la porte automatique",
		["tool.bkeypads_linker.unlink_keypad"] = "Dissocier du pavé numérique",
		["tool.bkeypads_linker.unlink_map_obj"] = "Dissocier de l'objet",
		["tool.bkeypads_persistence.delete"] = "Supprimer un pavé numérique permanent",
		["tool.bkeypads_persistence.desc"] = "Permet de créer des pavés numériques persistants même aprés la relance des serveurs",
		["tool.bkeypads_persistence.make_persistent"] = "En faire un pavé numérique persistant",
		["tool.bkeypads_persistence.name"] = "Persistence",
		["tool.bkeypads_persistence.notification.created"] = "Création d'un pavé numérique persistant pour le profil \"%s\"",
		["tool.bkeypads_persistence.notification.deleted"] = "Suppression d'un pavé numérique persistant depuis le profil \"%s\"",
		["tool.bkeypads_persistence.notification.updated"] = "Sauvegarde d'un pavé numérique persistant pour le profil \"%s\"",
		["tool.bkeypads_persistence.update"] = "Mettre à jour le pavé numérique persistant",
	}
}]=])
A("addons/gms_bkeypads/lua/","bkeypads/lang/german.lua",[=[
-- Contributors:
-- Aevoa (STEAM_0:0:80308585)

return {
	Name = "German",
	Flag = "flag16/de.png",
	Phrases = {
		-- 4.0.0
		Welcome = "Willkommen",
		TutorialWelcomeTip = "Willkommen zu Billy's Keypads!",
		TutorialPlacingKeypads = "Keypads platzieren ",
		TutorialPlacingKeypadsTip = "Lerne, wie du mit der Toolgun Keypads platzierst",
		TutorialWhatIsKeypad = "Was is ein Keypad?",
		TutorialKeypadAppearance = "Keypad Aussehen",
		TutorialKeypadAppearanceTip = "Das Aussehen deines Keypads anpassen",
		TutorialKeypadAccess = "Keypad Zugang",
		TutorialKeypadAccessTip = "Kontrolliere, wer Zugriff hat und wer keinen Zugriff auf dein Keypad hat",
		TutorialWhatIsFadingDoor = "Was ist eine Fading Door?",
		Linking = "Verknüpfung",
		TutorialLinkingKeypads = "Keypads Verknüpfen",
		TutorialLinkingKeypadsTip = "Keypads miteinander Verknüpfen um ein Netzwerk aus Zugangsregeln zu erstellen",
		TutorialLinkingFadingDoors = "Fading Doors Verknüpfen",
		TutorialLinkingFadingDoorsTip = "Keypads mit Fading Doors verknüpfen",
		TutorialLinkingMapObjects = "Map Objekte Verknüpfen",
		TutorialLinkingMapObjectsTip = "Keypads mit Map Objekten verknüpfen (Türen, Knöpfe, etc.)",
		TutorialKeypadTypes = "Keypad Typen", -- Types = types of keypad: FaceID, PIN, keycard, etc.
		KeycardScanner = "Karten Scanner",
		TutorialPINTip = "Keypads in welche du numerischer Codes eingibst (z.b. 0187)",
		TutorialKeycardScannerTip = "Keypads in welchen du eine Karte scannst",
		TutorialFaceIDTip = "Keypads welche dein Gesicht scannen",
		Language = "Sprache",
		TutorialLanguageMsg = "Du kannst die Sprache von Billy's Keypads ändern, indem du die Garry's Mod Sprache unten rechts änderst.\nFalls immernoch alles auf Englisch ist, ist Billy's Keypads noch nicht in diese Sprache übersetzt, Sorry!",
		TutorialSettingsMsg = "Du kannst deine Persönlichen Billy's Keypads einstellungen (Werden auf andere Server übertragen) unter Q > Optionen > Billy's Keypads ändern.\nWir haben es für dich geöffnet! Wenn du das Spawnmenü schließen möchtest, klicke auf den leeren Bereich außerhalb des Menüs.",
		TutorialConfiguringFadingDoors = "Fading Doors Konfigurieren",
		TutorialMapDoors = "Karten Türen",
		TutorialMapButtons = "Knöpfe",
		MapObjects = "Map Objekte",
		TutorialQuickStart = "Schnellstart / TL;DR",

		YouTubeTutorials = "YouTube Tutorials",
		YouTubeTutorialsTip = "Eine Kollektion von YouTube Tutorials erstellt von der Community",

		TutorialWhatIsFadingDoorCaption = "Fading Doors sind Props, welche Temporär transparent und passierbar werden, wenn geöffnet",
		TutorialWhatIsFadingDoorCaption2 = "Du kannst sie mithilfe des \"%tool.bkeypads_fading_door.name%\" Werkzeugs erstellen",
		TutorialWhatIsFadingDoorCaption3 = "Du kannst nicht stecken bleiben; Sie schließen nicht solange du in ihnen bist.",
		TutorialWhatIsFadingDoorCaption4 = "Sie schließen wenn du sie verlassen hast.",

		TutorialWhatIsKeypadCaption1 = "Keypads sind geräte, welche benutzt werden um den Zugang zu einer großen vielfalt an Systemen, Türen und Objekten zu sichern",
		TutorialWhatIsKeypadCaption2 = "Es gibt drei Arten von Keypads: FaceID, PIN und Karten leser",
		TutorialWhatIsKeypadCaption3 = "Hier ist ein Keypad in aktion!",

		TutorialKeypadAccessCaption1 = "Keypads sind in der Lage, sehr fortschrittliche Zugriffskonfigurationen, d.h. wer hat Zugriff, und wer nicht zu verwalten",
		TutorialKeypadAccessCaption2 = "Jedes Keypad hat eine Whitelist und eine Blacklist, konfiguriert von seinem Ersteller",
		TutorialKeypadAccessCaption3 = "Eine Vielzahl verschiedener Zugriffsgruppen können auf das Keypad in die Whitelist- oder Blacklist aufgenommen werden",
		TutorialKeypadAccessCaption4 = "Probier es aus!",

		TutorialLinkingFadingDoorsStep1 = "Als erstes, erstelle eine Fading Door (falls du das noch nicht hast)",
		TutorialLinkingFadingDoorsStep2 = "Als nächstes, benutze dein \"%tool.bkeypads_linker.name%\" Werkzeug und klicke auf das Keypad",
		TutorialLinkingFadingDoorsStep3 = "Danach, klicke einfach auf die Fading Door",
		TutorialLinkingFadingDoorsStep4 = "Testen wir es!",
		TutorialLinkingFadingDoorsStep5 = "Nice.",

		TutorialPaymentKeypads = "Zahlungs Keypads",
		TutorialPaymentKeypadsCaption1 = "Keypads können mit einer Zugangsgebühr eingerichtet werden",
		TutorialPaymentKeypadsCaption2 = "Das Keypad verhält sich wie ein normales Keypad für den Besitzer des Keypads",
		TutorialPaymentKeypadsCaption3 = "Aber, alle anderen müssen eine Gebühr für den Zugang bezahlen",
		TutorialPaymentKeypadsCaption4 = "Zahlungs Keypads können auch so konfiguriert werden, dass nur Personen belastet werden, die nicht auf der Whitelist stehen",

		TutorialEasy = "Leicht!",

		-- 3.3.1
		Setting_Dyslexia = "Dyslexie",
		Setting_DyslexiaTip = "Dyslexie Schriftart aktivieren",

		-- 3.3.0
		PermaProps = "Was machst du? Bruder das ist das falsche Werkzeug, um Tastaturen permanent zu machen!",
		PermaProps_AlreadySaved = "Dieses Entitie wurde bereits durch Billy's Keypads gespeichert. PermaProp wird nicht benötigt.",
		Nevermind = "Egal",
		MirrorPlacement = "Platzierung spiegeln", -- Mirror Placement will place the keypad on the opposite side of the prop too
		MirrorPlacementTip = "Spiegelt die Platzierung des Keypads.\nDas gespiegelte Keypad wird nicht bei dem Keypad limit gezählt.\nSie sind miteinander verschweißt, und das entfernen eines der beiden, entfernt das andere ebenfalls.\nSie werden automatisch miteinander verknüpft.",

		-- 3.2.0
		RainbowBackground = "Regenbogen Hintergrund",

		-- 3.1.0
		KeypadOnlyFadingDoors = "KEINE FADING DOOR",

		-- 3.0.2
		PaymentPrompt = "Dieses Keypad berechnet Ihnen %s für den Zugang.\nMöchtest Du fortfahren?",
		PaymentNamedPrompt = "\"%s\" berechnet Ihnen %s für den Zugang.\nMöchtest Du fortfahren?",
		PaymentPromptTitle = "Zahlung benötigt",

		-- 3.0.1
		CrackerNotLinked = "NICHT VERBUNDEN",

		-- 3.0.0
		CrackerWaiting = "WARTEN",
		CrackerTooFar = "ZU WEIT",
		CrackerReady = "BEREIT",
		CrackerCantCrack = "NICHT KNACKBAR",
		CrackSuccess = "ERFOLG",
		CrackFailed = "FEHLGESCHLAGEN",
		KeypadCracker = "Keypad Knacker",
		NoneProfileError = "Du kannst das Tool für dauerhafte Keypads nicht verwenden, während das \"none\" profil aktiv ist",
		NoneProfileToolscreen = "\"none\" profil ist aktiv",

		-- 2.4.0
		DoorLock = "Tür abschließen",
		DoorLockTip = "Schließt die Tür automatisch für dich",
		DisableMapObjTip = "Wenn aktiviert, wird das Karten Objekt deaktiviert; nichts wird damit mehr interagieren können (inklusive Rammbock, Lockpicks usw.) und es kann nur über das Keypad interagiert werden. \n\nTüren werden automatisch abgeschlossen bleiben.",
		Undo_bkeycard_pickup = "Rückgängig Machen: abgelegte Schlüsselkarte",
		Undone_bkeycard_pickup = "abgelegte Schlüsselkarte rückgangig gemacht",
		FlagName = "Flagge: %s",
		HelixFlag = "Helix Flagge", -- do not translate Helix
		Flag = "Flagge",

		-- 2.3.0
		KeypadImages = "Keypad Bilder",
		BanFromFeature = "Spieler von Feature bannen",
		UnbanFromFeature = "Spieler von Feature entbannen",
		BannedFromFeature = "Du bist von diesem Feature gebannt!",
		BannedFromFeatureAdmin = "Spieler erfolgreich von Feature GEBANNT",
		UnbannedFromFeatureAdmin = "Spieler erfolgreich von Feature ENTBANNT",
		FadingDoorKey = "Öffnen Taste", -- key on keyboard that opens fading door
		FadingDoorKeyTip = "Die Taste auf der Tastatur, die die Fading Door öffnet",
		FadingDoorLinkTip = "Du kannst Fading Doors mit dem Verbinder Werkzeug mit Keypads verbinden",
		UncrackableIncompatibilitiesTip = "HINWEIS: Einige Keypad Knacker sind möglicherweise nicht kompatibel und ignorieren dies",

		-- 2.2.0
		Access = "Zugang",
		AccessCharge = "Zugangsgebühr",
		AccessDenied = "Zugriff verweigert",
		AccessDeniedKey = "Zugriff verweigert Taste",
		AccessDeniedKeyTip = "Die Taste, welche gedrückt wird, wenn der Zugriff verweigert wird",
		AccessDeniedNotificationTip = "Benachrichtigungen erhalten, wenn der Zugriff von jemandem über dieses Keypad VERWEIGERT wird?",
		AccessGranted = "Zugriff gewährt",
		AccessGrantedKey = "Zugriff gewährt Taste",
		AccessGrantedKeyTip = "Die Taste, welche gedrückt wird, wenn der Zugriff gewährt wird",
		AccessGrantedNotificationTip = "Benachrichtigungen erhalten, wenn der Zugriff von jemandem über dieses Keypad GEWÄHRT wird?",
		AccessLogs = "Zugriff Logs",
		AccessLogsTitle = "Keypad Zugriff Logs",
		AccessLogsWarrant = "Du benötigst einen Haftbefehl, um die Zugriff Logs dieses Keypads ansehen zu können.",
		AccessTable = "Zugriffstabelle",
		ActiveSound = "Aktivierungs Sound",
		AddGroup = "%s hinzufügen",
		Added = "Hinzugefügt",
		AdminMenu = "Admin Menü",
		AdminTool = "Admin Werkzeug",
		All = "Alle",
		AllSuperiorKeycards = "Alle überlegenen Schlüsselkarten",
		Appearance = "Aussehen",
		AreYouSureDeleteImage = "Bist du dir sicher, dass du dieses Bild löschen möchtest?",
		AuthMode = "Authentifizierungsmodus",
		AutoFadingDoor = "Auto Fading Door", -- Doesn't make sense when translated to german, German translation would be "Verblassende Tür" tho (If you decide to change it, you have to change Line 30 aswell)
		AutoFadingDoorTip = "Erstellt und verlinkt die Fading Door automatisch, wenn du ein Keypad für ein Prop erstellst, welches du gerade anguckst",
		BackgroundColor = "Hintergrundfarbe",
		Behaviour = "Verhalten",
		Blacklist = "Blacklist", -- Doesn't make sense when translated to german, German translation would be "Schwarze Liste" tho (If you decide to change it, you have to change Line 33 aswell)
		BlacklistTip = "Wem sollte der Zugang verweigert werden? \nDie Blacklist hat Vorrang vor der Whitelist.",
		Blacklisted = "Blacklisted", -- Litterally no fitting German word for this existing
		Broken = "Kaputt",
		Buttons = "Tasten",
		CanKeypadCrack = "Kann geknackt werden",
		Cancel = "Abbrechen",
		Charge = "Gebühr",
		ChargeUnauthorized = "Nur nicht autorisierte Spieler müssen die Gebühr bezahlen",
		ChargeUnauthorizedTip = "Sollen nur nicht autorisierte Benutzer (auf der Blacklist / Whitelist) für den Zugang eine Gebühr bezahlen, \noder soll jeder für den Zugang bezahlen müssen?",
		CheckingURL = "Überprüfe URL... bitte warten",
		Cleaned__bkeypads_fading_doors = "Fading Doors aufgeräumt (bKeypads)",
		Cleaned_bKeypads = "Keypads aufgeräumt",
		Cleanup__bkeypads_fading_doors = "Fading Doors (bKeypads)",
		Clear = "Bereinigen", -- Ask Billy about this one
		ClearAccessMatrixConfirm = "Bist du dir sicher, dass du die Zugriffstabelle löschen möchtest?",
		CloseSound = "Schließen Sound",
		Configuration = "Konfiguration",
		CopiedExclamation = "Kopiert!",
		CopyName = "Namen kopieren",
		CopySteamID = "SteamID kopieren",
		CopySteamID64 = "SteamID64 kopieren",
		CopyValue = "Wert kopieren",
		CustomEllipsis = "Benutzerdefiniert...",
		DBinderTip = "Rechtsklick um die Zugriff gewährt/verweigert Taste zu löschen",
		Delay = "Verzögerung",
		Delete = "Löschen",
		DeleteImage = "Bild löschen",
		DeleteSaveConfirm = "Bist du dir sicher, dass du den Save \"%s\" löschen möchtest?",
		Denied = "Verweigert",
		Destructible = "Zerstörbar",
		Destruction = "Zerstörung",
		DisableMapObj = "Map Objekte Deaktivieren",
		Dismiss = "Schließen",
		DomainNotWhitelisted = "Diese Domain ist nicht auf der Whitelist!",
		Done = "Fertig",
		Doors = "Türen",
		DroppedKeycardHideToHolders = "Vor besitzern verstecken",
		DroppedKeycardHideToHoldersTip = "Wenn diese Option aktiviert ist, können Spieler, die diese Karte aufsammeln, sie später nicht ehr auf dem Boden sehen.\n\nACHTUNG: Aufgrund eines Gmod Bugs ist es derzeit nicht möglich, die Schlüsselkarten auszublenden und zu verhindern, dass Spieler mit ihnen kollidieren, was manche Spieler verwirren könnte.",
		DroppedKeycardLevel = "Stufe(n)",
		DroppedKeycardPersistenceTip = "Wenn diese Option aktiviert ist, werden neue Karten gespawnt, wenn die Map geladen wird.\n\nRechtsklick auf eine Karte mit dem Billy's Keypads Persistence Werkzeug (im Spawn Menü > Admin Reiter > Persistence) um die Karte von der Map zu entfernen. \n\nDu kannst die Schlüsselkarte auch mit der Physgun bewegen um sie an dem gewünschten Ort zu platzieren und zu speichern.",
		DroppedKeycardPhysics = "Physik aktivieren",
		DroppedKeycardPhysicsTip = "Wenn diese Option aktiviert ist, kann die Karte verschoben werden.\n\nWenn die Schlüsselkarte permanent ist, wird die Position der Karte nicht gespeichert nach dem Herunterfahren oder bewegen mit der Physgun.",
		DroppedKeycardPlayerModel = "Spielermodell",
		DroppedKeycardQuantity = "Menge",
		DroppedKeycardQuantityInfinite = "Unendlich",
		DroppedKeycardTouchToPickup = "Berühren Zum Aufsammeln",
		DroppedKeycardTouchToPickupTip = "Wenn diese Option aktiviert ist, können die Spieler über die Schlüsselkarte gehen / sie berühren, um sie aufzuheben oder E darauf drücken.",
		Enable = "Aktivieren",
		EnterUsergroup = "Gib den Namen der Benutzergruppe ein",
		Error = "Fehler",
		FaceID = "FaceID",
		FaceIDTip = "Benutze Gesichtserkennung zur Authentifizierung",
		FadingDoorCreated = "Fading door erstellt!",
		FadingDoorHelp = "Das Fading Door Werkzeug erlaubt es dir, fast jedes Prop in eine Tür zu verwandeln!\n\nFading Doors können mit hilfe des Verbinder Werkzeugs mit einem Keypad verbunden werden, welches den Zugang zu deiner Base, Kreationen und Wergegenständen kontrolliert.",
		FadingDoorRemoved = "Fading door entfernt!",
		FadingDoorSettingsCopied = "Fading door Einstellungen kopiert!",
		FadingDoorUpdated = "Fading door aktualisiert!",
		Finished = "Abgeschloßen",
		Freeze = "Einfrieren",
		FreezeTip = "Gibt an, ob die Tastatur beim Spawnen eingefroren werden soll",
		Friends = "Freunde",
		General = "Allgemein",
		Granted = "Gewährt",
		GroupAgendaGroup = "Agenda-Gruppe",
		GroupCustomLuaFunction = "Benutzerdefinierte Lua-Funktion",
		GroupCustomTeamGroup = "Benutzerdefinierte Teamgruppe",
		GroupDemoteGroup = "Herabstufungsgruppe",
		GroupDoorGroup = "Tür Gruppe",
		GroupJobCategory = "Job Kategorie",
		GroupKeycardLevel = "Keycard Stufe",
		GroupMe = "Ich",
		Hacked = "Gehackt",
		HealthAdded = "+%d HP",
		Help = "Hilfe",
		HideMapObj = "Verstecken",
		HideMapObjTip = "Dies verhindert, dass die Schaltfläche in der Welt gerendert wird.\n\nDies funktioniert bei einigen Schaltflächen aufgrund der Karte möglicherweise nicht; umleitung +use kann in diesem Fall angemessener sein.",
		HoldLength = "Länge halten:",
		HoldLengthTip = "Wie lange sollte das Keypad in Sekunden ein Signal ausgeben?",
		Idle = "Inaktiv",
		ImageAlreadyExists = "Du hast dieses Bild bereits hinzugefügt (\"%s\")",
		ImageName = "Bild name...",
		ImageURL = "Bild URL",
		Indestructible = "Unzerstörbar",
		InitialDelay = "Anfängliche Verzögerung:",
		InitialDelayTip = "Wie lange sollte das Keypad in Sekunden warten, bevor ein Signal ausgegeben wird?",
		InvalidImage = "Ungültiges Bild:\n",
		InvalidURL = "Das war eine ungültige URL. Beispiel:\n\nhttps://i.imgur.com/9j3U3SY.jpg\nhttps://i.imgur.com/auA1H2y.jpg",
		Job = "Job",
		Jobs = "Jobs",
		JobsSelector = "Job(s) Wähler",
		Key = "Taste",
		Keycard = "Schlüsselkarte",
		KeycardDrop = "Fallenlassen",
		KeycardInstructions = "Linksklick auf einen Schlüsselkartenscanner, um deine Schlüsselkarte einzufügen\n\nRechtsklick um dich zu identifizieren\n\nR/NACHLADEN um das Schlüsselkarten Inventar zu öffnen",
		KeycardLevel = "Stufe %d",
		KeycardLevels = "Stufen",
		KeycardSwitch = "Wechseln",
		KeycardTip = "Verwende zur Authentifizierung eine Schlüsselkarten",
		KeypadAccessMatrixCopied = "Keypad Zugriffstabelle kopiert!",
		KeypadAccessMatrixCopyError = "Beim Kopieren der Zugriffstabelle dieses Keypads ist ein Fehler aufgetreten - sorry!",
		KeypadAccessMatrixCopying = "Keypad Zugriffstabelle wird runtergeladen...",
		KeypadAccessTip2 = "Rechtsklick auf eine Zeile um sie zu entfernen",
		KeypadBattery = "Keypad Batterie",
		KeypadBroken = "Keypad kapput!",
		KeypadHackedAdminHidden = "[KLICKE ZUM ZEIGEN]",
		KeypadMethod = "Methode",
		KeypadNameTip = "Gib deinem Keypad einen freundlichen Namen.\nDieser wird in Benachrichtigungen angezeigt und kann Team Mitgliedern beim Identifizieren in den Logs helfen.",
		KeypadOnlyFadingDoor = "Diese Fading Door kann nur über ein Keypad geöffnet und geschlossen werden!",
		KeypadRepaired = "Keypad repariert!",
		KeypadShield = "Keypad Schild",
		LastSaved = "Zuletzt gespeichert: %s",
		LastUpdated = "Zuletzt aktualisiert",
		LinkTypeButton = "KARTEN KNOPF VERKNÜPFUNG",
		LinkTypeDoor = "KARTEN TÜR VERKNÜPFUNG",
		LinkTypeFadingDoor = "FADING DOOR VERKNÜPFUNG",
		LinkTypeKeypad = "KEYPAD VERKNÜPFUNG",
		LinkTypeMap = "KARTEN OBJEKT VERKNÜPFUNG",
		LinkedSuccessfully = "Erfolgreich verknüpft!",
		LinkerHelp = "Das Verbinder Werkzeug erlaubt es dir, eine verknüpfung zwischen Fading Doors, Karten Türen, Karten Knöpfen und einem Keypad herzustellen.\n\nMit dem Verbinder Werkzeug, kannst du sogar zwei Keypads miteinander verbinden, das heißt, das sie die Selbe Zugriffskonfiguration miteinander teilen!",
		LoadSave = "Speicherstand Laden",
		LoadSaveFailed = "Fehler beim Laden dieses Speicherstands! Es kann beschädigt sein, zu alt, oder ein Fehler aufgetreten.",
		LoadSaveWarning = "Bist du sicher, dass du diesen Speicherstand laden möchten? \"%s\"?\nUngespeicherte einstellungen werden verloren gehen.",
		LoadingEllipsis = "Lädt...",
		LogoImage = "Logo/Bild",
		ManualSteamID = "SteamID/SteamID64/Steam Profil Link",
		ManualSteamIDError = "Die von Ihnen eingegebene SteamID, SteamID64 oder Steam Profil Link konnten nicht erkannt werden.\nBeispiel:\n\nSteamID: %s\nSteamID64: %s\nSteam Profil Link: %s\nSteam Profil Link: %s",
		ManualSteamIDNetworkError = "Es gab einen Netzwerkfehler, der uns daran hinderte, diese Steam-Profilverbindung zu analysieren.\nBitte versuche es später erneut oder gib eine SteamID/SteamID64 manuell ein.",
		ManualSteamIDProfileError = "Aus diesem Steam-Profillink konnte keine SteamID extrahiert werden. Bitte überprüfen Sie den Link und versuchen Sie es erneut.",
		ManualSteamIDProfileNotFound = "Es gibt keinen Steam-Benutzer mit diesem Profillink!\nBitte versuche es später erneut oder gib eine SteamID/SteamID64 manuell ein.",
		MapDoorToggleTip = "Dadurch wird die Tür geöffnet oder geschlossen, aber nicht umgekehrt, wenn das Keypad die Ausgabe beendet hat.",
		MapDoubleToggle = "Doppel Umschalten",
		MapDoubleToggleTip = "Dadurch wird die Taste zweimal umgeschaltet (DRÜCK .. DRÜCK).",
		MapHold = "Halten",
		MapHoldTip = "Dadurch wird die Taste gedrückt gehalten, bis das Keypad die \"Halte Länge\" erreicht hat (DRÜCK .. WARTE .. LOSLASSEN)",
		MapLinking = "Karten Verknüpfung",
		MapPreventLockpick = "Entsperren verhindern",
		MapPreventLockpickTip = "Bei DarkRP verhindert dies, dass die Tür geknackt werden kann.",
		MapRedirectUse = "+use an das Keypad weiterleiten",
		MapRedirectUseTip = "Dies führt dazu, dass jeder Spieler, der versucht, das Kartenobjekt zu verwenden, +use auf das Keypad umleitet.",
		MapToggle = "Umschalten",
		MapToggleTip = "Dadurch wird die Schaltfläche einmal umgeschaltet (DRÜCK) anstelle des Standarts (DRÜCK .. LOSLASSEN).",
		MaxHealth = "Max HP",
		Mode = "Modus",
		Name = "Name",
		Nearby = "In der Nähe",
		NewImage = "+ Neu",
		NewImageSubtitle = "Geben Sie die URL des Bildes ein.\n\n* Muss auf einer Gewhitelisten Domain gehostet werden\n* Empfohlene Abmessungen: 256x256\n* Muss ein JPEG oder PNG sein\n* Maximale Größe: 2 MB",
		NewImageTitle = "Neues Bild",
		No = "Nein",
		NoCollide = "Keine Kollision",
		NoCollideTip = "Ob das Keypad mit Spielern und Entities kollidieren soll oder nicht - keine Sorge, es fällt nicht aus der Welt",
		NoData = "Keine Daten",
		None = "Keine",
		NotPersistent = "Nicht Permanent",
		Notification_Access = "Zugriff war %s auf %s",
		Notification_Access_Named = "Zugriff war %s auf %s für Keypad %s",
		Notification_DENIED = "VERWEIGERT",
		Notification_GRANTED = "GEWÄHRT",
		Notification_PaymentCantAfford = "Du kannst dir die %s Gebühr für den Zugang auf dieses Keypad nicht leisten!",
		Notification_PaymentCantAfford_Named = "Sie können sich die %s Gebühr für den Zugriff auf %s! nicht leisten.",
		Notification_PaymentReceived = "Du hast %s von %s für den Keypad Zugang erhalten!",
		Notification_PaymentReceived_Named = "Du hast %s von %s für den Zugang auf %s erhalten!",
		Notification_PaymentTaken = "Du hast %s bezahlt, um auf dieses Keypad zuzugreifen!",
		Notification_PaymentTaken_Named = "Du hast %s bezahlt, um auf %s zuzugreifen!",
		Notifications = "Benachrichtigungen",
		Offline = "Offline",
		Online = "Online",
		OpenSound = "Sound öffnen",
		Optimizing = "Optimiere: %s",
		OwnedBy = "Im Besitz von",
		PIN = "PIN",
		PINTip = "1- bis 6-stellige PINs zur Authentifizierung verwenden\nTIPP: Du kannst mit deinem Numpad PINs auf Keypads eingeben!",
		Payment = "Zahlung",
		PaymentAboveMaximum = "Der Maximal zu zahlende Betrag beträgt %s",
		PaymentBelowMinimum = "Der Mindestbetrag, den Sie berechnen können, ist %s",
		PaymentEntry = "Geben Sie ein, wie viel du den Spielern für den Zugang berechnen möchtest.\nSie werden gewarnt, bevor sie belastet werden.",
		PaymentMaximum = "Maximal: %s",
		PaymentMinimum = "Minimum: %s",
		Persistence = "Permanent",
		PersistenceHelp = "Mit diesem Tool kannst Du Permanente Keypads erstellen - Keypads, die nach einem Neustart des Servers bestehen bleiben.\n\nDas Werkzeug hat auch eine leistungsstarke Funktion namens Profile. Dadurch können Sie separate Permanente Tastaturbelegungskonfigurationen auf derselben Karte erstellen und zwischen diesen im Handumdrehen wechseln.\n\nHINWEIS: Wenn Du Änderungen an einer Permanenten Tastatur vorgenommen haben, wie z. B. das Verschieben der Position oder des Winkels, musst du die NACHLADEN-Taste drücken, um die Änderungen zu speichern.",
		Persistent = "Permanent",
		PersistentKeycardSave = "Permanente Fallengelassene Schlüsselkarte gespeichert!",
		Player = "Spieler",
		Players = "Spieler",
		PlayersSelector = "Spieler-Auswahl",
		Preview = "Vorschau",
		Profile = "Profil",
		ProfileSwitchedChat = "Dauerhaftes Profil umgeschaltet auf \"%s\"",
		Profiles = "Profile",
		Properties = "Eigenschaften",
		PseudoMapLink = "Pseudolink",
		PseudoMapLinkTip = "Wenn diese Option aktiviert ist, bewirkt die verknüpfte Zehnertastatur nichts für das Kartenobjekt, wenn der Zugriff gewährt/verweigert wird. So kannst du einfach die Entsperrung deaktivieren, +redirect, Tasten und Türen deaktivieren oder ausblenden, ohne dass die Tastatur sie beeinflusst.",
		Recent = "Zuletzt",
		Refresh = "Aktualisieren",
		Remove = "Entfernen",
		RepeatDelay = "Wiederholungs Verzögerung:",
		RepeatDelayTip = "Wie lange sollte das Keypad in Sekunden warten, bis die Ausgabe wiederholt wird?",
		Repeats = "Wiederholungen:",
		RepeatsTip = "Wie oft sollte die Tastatur die Ausgabe wiederholen?",
		Reset = "zurücksetzen",
		ResetAllData = "Alle Billy-Keypads Daten zurücksetzen",
		ResetAllDataAreYouSure = "Bist du dir sicher, dass du alle Billy's Keypads Daten zurücksetzen möchtest?\nDies kann verwendet werden, um Fehler zu beheben, wenn deine lokalen Dateien beschädigt wurden.\nDies wird alle Ihre Einstellungen zurücksetzen, gespeicherte Tastaturen, Caches usw. und Billy's Keypads zurück in einen sauberen Zustand setzen.\n\nWenn du nur auf diesem Server fehler auftreten, könnte Billy's Keyapds outdated sein. Frage den Server Besitzer ob er das Script up to date gehalten hat!",
		ResetSettings = "Einstellungen zurücksetzen",
		ResetSettingsAreYouSure = "Bist du dir sicher, dass du die Einstellungen zurücksetzen möchten?\nDas Spawn menü wird neu geladen.",
		Reversed = "Umgekehrt",
		SBoxLimit__bkeypads_fading_doors = "Du hast die Grenze für Fading Doors (bKeypads) erreicht!",
		SBoxLimit_bKeypads = "Dz hast die Grenze für Keypads (bKeypads) erreicht!",
		Save = "Speichern",
		SaveKeypad = "Keypad Speichern",
		SaveKeypadAlreadyExists = "Diese Datei ist bereits vorhanden. Möchtest du sie überschreiben?\nDie Datei wurde zuletzt am %s geändert.",
		SaveKeypadFileName = "Gespeichertes Keypad Dateiname:",
		SaveLoadTip = "Du kannst Konfigurationen hier speichern und laden!",
		SavePersistentKeypads = "Permanente Keypads speichern",
		SavedKeypads = "Keypads Gespeichert",
		Scanning = "Scannen",
		ScanningStatus = "Scanstatus",
		Search = "Suchen",
		SearchEllipsis = "Suchen...",
		SetLogoImage = "Logo/Bild festlegen",
		SetPayment = "Zahlung festlegen",
		SetPaymentTip = "Personen für den Zugriff auf diese Keypad belasten",
		Setting_3D2DDistance = "3D2D-Renderabstand",
		Setting_3D2DDistanceTip = "In welcher Entfernung sollte die 3D2D-GUI verschwinden? (z. B. Tastaturbildschirme, Tastaturabziehbilder, Schlüsselkartenidentifizierung usw.))",
		Setting_AutoThreshold = "Automatisch FPS-Schwellenwert",
		Setting_AutoThresholdTip = "Bei wievielen FPS sollte die automatische Optimierung beginnen?",
		Setting_CustomImages = "Benutzerdefinierte Bilder",
		Setting_CustomImagesTip = "Wenn du keine benutzerdefinierten Bilder auf den Keypads sehen möchten, kannst du sie hier deaktivieren. Du kannst weiterhin deine eigenen benutzerdefinierten Bilder sehen.",
		Setting_CustomImages_Imgur = "Nur Imgur",
		Setting_CustomImages_ImgurTip = "Benutzerdefinierte Bilder können verwendet werden, um deine IP-Adresse zu identifizieren. Es ist sehr schwierig, eine IP-Adresse mit jedem Player auf dem Server zu verknüpfen, aber wenn du dich um deine Sicherheit sorgst, kannst du benutzerdefinierte Bilder auf Imgur.com beschränken.\n\nHINWEIS: Imgur ist standardmäßig die einzige Quelle für benutzerdefinierte Bilder mit Whitelist, kann jedoch vom Serverbesitzer geändert werden (der deine IP-Adresse bereits kennt)",
		Setting_DrawKeypadProperties = "Eigenschaften der Zehnertastatur",
		Setting_DrawKeypadPropertiesTip = "Zeichnet die Eigenschaften der Zehnertastatur unter den Zehnertastaturen, die du gerade platzierst.",
		Setting_KeycardTextures = "Dynamische Tastaturtexte deaktivieren",
		Setting_KeycardTexturesTip = "Dynamische Schlüsselkarten-Texturen sind im Allgemeinen sehr gut optimiert, aber Low-End-PCs oder FPS-Entleerungsserver können Probleme haben.",
		Setting_NotificationsMax = "Maximale Benachrichtigungen",
		Setting_NotificationsMaxTip = "Die maximale Anzahl von Benachrichtigungen, die angezeigt werden können, bevor alte Benachrichtigungen verworfen werden.",
		Setting_NotificationsTextSize = "Textgröße",
		Setting_NotificationsTime = "Benachrichtigungszeit",
		Setting_NotificationsTimeTip = "Wie lange sollten Benachrichtigungen angezeigt werden, bevor sie verschwinden?",
		Setting_Optimizations = "Optimierungen",
		Setting_OptimizationsTip = "Billy's Keypads führt Leistungsoptimierungen basierend auf den FPS deines Spiels durch.\n\nAuto: Verfolgt Ihre FPS und führt sofort Optimierungen durch\nKeine: Es werden keine Optimierungen vorgenommen\nKartoffel: Alle Optimierungen sind erzwungen",
		Setting_Optimizations_Auto = "Auto",
		Setting_Optimizations_Potato = "Kartoffel",
		Setting_Other = "Sonstige",
		Setting_TooltipSize = "Textgröße der QuickInfo",
		Settings = "Einstellungen",
		Shield = "Schild",
		ShieldAdded = "+%d Schild",
		Size = "Größe",
		Slant = "Slant Keypad",
		SlantTip = "Gibt den (zufälligen) Effekt dass das keypad gerade noch an der Wand hängt",
		Slanted = "Schräg",
		Sounds = "Sounds",
		Spawn = "Spawnen",
		SpawnDroppedKeycard = "Fallengelassene Schlüsselkarte spawnen",
		SteamFriends = "Steam Freunde",
		SteamIDFinder = "SteamID-Finder",
		Switch = "Umschalten",
		Team = "Team",
		Teams = "Teams",
		Time = "Zeit",
		ToggleActive = "Aktiv umschalten",
		ToolHelp1 = "Mit den Keypads kannst du den Zugriff auf Türen, Fading Doors, Wiremod-Komponenten und mehr steuern.",
		ToolHelp2 = "Du kannst Spielern Zugriff auf Tastaturen durch Keycards und Gesichtserkennung geben, durch eingabe der SteamID, Benutzergruppe, Job / Team eines Freundes.",
		ToolHelp3 = "Durch benutzerdefinierte Lua-Funktionen können die Serverentwickler weitere Funktionen hinzufügen, z. B. Level, Gangs/Partys usw..",
		ToolHelp4 = "Allerdings können Ihre Tastaturen von Keypad crackern geknackt werden; achte auf Signaltöne!",
		ToolScreenNoPermission = "Du hast keine Erlaubnis, das zu benutzen!",
		ToolScreenNoPermissionEnt = "Sie haben keine Berechtigung für dieses Entitie!",
		Tutorial = "Tutorial",
		Type = "Typ",
		Uncrackable = "Unknackbar",
		UncrackableTip = "Gibt an, ob die Tastatur von einem Keypad Knacker geknackt werden kann",
		Undo_bKeypad = "Keypad",
		Undo_bKeypads_Button_Link = "Knopf Verknüpfung (bKeypads)",
		Undo_bKeypads_Door_Link = "Tür Verknüpfung (bKeypads)",
		Undo_bKeypads_FadingDoor = "Fading Door (bKeypads)",
		Undo_bKeypads_FadingDoor_Link = "Fading Door verknüpfung (bKeypads)",
		Undo_bKeypads_Keypad_Link = "Keypad Verknüpfung (bKeypads)",
		Undo_bKeypads_Map_Link = "Verknüpfung zuordnen (bKeypads)",
		Undone_bKeypad = "Rückgängig-Taste",
		Undone_bKeypads_Button_Link = "Rückgängig: Knopf Verknüpfung (bKeypads)",
		Undone_bKeypads_Door_Link = "Rückgängig: Tür Verknüpfung (bKeypads)",
		Undone_bKeypads_FadingDoor = "Rückgängig: Fading Door (bKeypads)",
		Undone_bKeypads_FadingDoor_Link = "Rückgängig: Fading Door Verknüpfung (bKeypads)",
		Undone_bKeypads_Keypad_Link = "Rückgängig: Keypad Verknüpfung (bKeypads)",
		Undone_bKeypads_Map_Link = "Rückgängig: Karten Verknüpfung (bKeypads)",
		Unknown = "Unbekannt",
		UnlinkedSuccessfully = "Verknüpfung erfolgreich aufgehoben!",
		Unnamed = "(Unbenannt)",
		Usergroup = "Benutzergruppe",
		Value = "Wert",
		ViewProfile = "Profil anzeigen",
		Weld = "Weld",
		WeldTip = "Legt fest, ob die Tastatur beim Spawnen verschweißt werden soll",
		When = "Wann",
		Whitelist = "Whitelist",
		WhitelistTip = "Wem sollte der Zugang gewährt werden?",
		Whitelisted = "Whitelisted",
		WhitelistedDomains = "Whitelisted Domains",
		WhitelistedDomainsTip = "Dieser Server lässt nur die folgenden Bild-URL-Domains zu:",
		Who = "Wer",
		WiremodTip = "Gibt an, ob Wiremode Ein- und Ausgänge auf dieser Tastatur aktiviert werden sollen oder nicht",
		Yes = "Ja",
		s_hour = "Vor %d Stunde",
		s_hours = "Vor %d Stunden",
		s_minute = "Vor %d Minute",
		s_minutes = "Vor %d Minuten",
		s_second = "Vor %d Sekunde",
		s_seconds = "Vor %d Sekunden",
		["tool.bkeypads.copy"] = "Zugriffstabelle Kopieren",
		["tool.bkeypads.create_update"] = "Keypad Erstellen/Aktualisieren",
		["tool.bkeypads.desc"] = "Erstellt Keypads für den sicheren Zugriff auf Türen, Fading Doors usw.",
		["tool.bkeypads.name"] = "Billy's Keypads",
		["tool.bkeypads.switch_linker"] = "Wechsel zum Verbinder Werkzeug",
		["tool.bkeypads_admin_tool.desc"] = "Zeige Keypad Verknüpfungen, Zugriffstabellen, Eigenschaften und Zugriffsprotokoll an",
		["tool.bkeypads_admin_tool.focus"] = "Auf Tastatur konzentrieren",
		["tool.bkeypads_admin_tool.help"] = "Das Admin-Tool kann verwendet werden, um eine Vielzahl von Informationen über ein Keypad anzuzeigen.\n\nSehen Sie sich eine Tastatur an, um ihre Eigenschaften anzuzeigen.\n\nLinksklick um auf das Keypad zu fokusieren\nRechtsklick um den Fokus auf das Keypad aufheben.\n\nDrück NACHLADEN um das Admin Menü zu öffnen (Eigenschaften, Zugriffsprotokoll, Zugriffstabelle)",
		["tool.bkeypads_admin_tool.menu"] = "Öffne das Admin Menü",
		["tool.bkeypads_admin_tool.name"] = "Admin Werkzeug",
		["tool.bkeypads_admin_tool.unfocus"] = "Fokus aufheben",
		["tool.bkeypads_breaker.break_keypad"] = "Keypad zerstören",
		["tool.bkeypads_breaker.desc"] = "\"Zerstört\" Keypads für einen Kinoeffekt",
		["tool.bkeypads_breaker.help"] = "\"Zerstört\" Keypads für einen Kinoeffekt. Zerstörte Keypads können nicht verwendet werden und lassen alle Verknüpften Karten Entities, Türen, Fading Doors und Tasten geöffnet und aufgeschlossen halten.\n\nDies ist perfekt für Server Events, bei welchen ein Gehacktes oder Kapputes Sicherheitssystem Simuliert werden soll.",
		["tool.bkeypads_breaker.name"] = "Keypad Zerstörer",
		["tool.bkeypads_breaker.repair_keypad"] = "Keypad reparieren",
		["tool.bkeypads_fading_door.copy"] = "Einstellungen kopieren",
		["tool.bkeypads_fading_door.desc"] = "Macht alles zu einer Fading Door",
		["tool.bkeypads_fading_door.door"] = "Erstellt/Aktualisiert Fading Door",
		["tool.bkeypads_fading_door.info1"] = "Mit Fading Doors kannst du jedes Prop in eine Tür, durch welche Spieler durch gehen können verwandeln",
		["tool.bkeypads_fading_door.info2"] = "Die Fading Door kann nur durch ein Keypad geöffnet und geschlossen werden",
		["tool.bkeypads_fading_door.info3"] = "Verwende das Verbinder Werkzeug, um die Fading Door mit einem Keypad zu verbinden",
		["tool.bkeypads_fading_door.name"] = "Fading Doors",
		["tool.bkeypads_fading_door.remove"] = "Fading Door entfernen",
		["tool.bkeypads_linker.Finished"] = "Fertig",
		["tool.bkeypads_linker.desc"] = "Verknüpft Keypads mit Fading Doors, Kartenobjekten und anderen Tastaturen",
		["tool.bkeypads_linker.link_all"] = "Verknüpfung zu Tastatur/Fading Door/Kartenobjekt",
		["tool.bkeypads_linker.link_fading_door"] = "Mit Fading Door Verknüpfen",
		["tool.bkeypads_linker.link_keypad"] = "Mit Keypad Verknüpfen",
		["tool.bkeypads_linker.link_map_obj"] = "Mit Kartenobjekt Verknüpfen",
		["tool.bkeypads_linker.link_map_obj_info"] = "Vergiss nicht, in den Werkzeugeinstellungen Map-Objekt-Verbindungen nach deinen Wünschen zu konfigurieren!",
		["tool.bkeypads_linker.name"] = "Verbinder",
		["tool.bkeypads_linker.on_access_denied"] = "Bei Zugriff verweigert...",
		["tool.bkeypads_linker.on_access_granted"] = "Bei Zugriff gewährt...",
		["tool.bkeypads_linker.select"] = "Keypad auswählen",
		["tool.bkeypads_linker.switch_access"] = "Zugriffsmodus wechseln",
		["tool.bkeypads_linker.switch_keypads"] = "Zu Keypad Werkzeug wechseln",
		["tool.bkeypads_linker.unlink_fading_door"] = "Fading Door Verknüpfung aufheben",
		["tool.bkeypads_linker.unlink_keypad"] = "Keypad Verknüpfung aufheben",
		["tool.bkeypads_linker.unlink_map_obj"] = "Map Objekt Verknüpfung aufheben",
		["tool.bkeypads_persistence.delete"] = "Permanente Keypads löschen",
		["tool.bkeypads_persistence.desc"] = "Ermöglicht das Erstellen von Tastaturen, die nach dem Neustart des Servers erhalten bleiben",
		["tool.bkeypads_persistence.make_persistent"] = "Permanent machen",
		["tool.bkeypads_persistence.name"] = "Permanent",
		["tool.bkeypads_persistence.notification.created"] = "Permanentes Keypad für Profil \"%s\" erstellt",
		["tool.bkeypads_persistence.notification.deleted"] = "Permanentes Keypad für Profil \"%s\" gelöscht",
		["tool.bkeypads_persistence.notification.updated"] = "Permanente Keypads für Profil \"%s\" gespeichert",
		["tool.bkeypads_persistence.update"] = "Permanente Keypads aktualisieren",
	}
}]=])
A("addons/gms_bkeypads/lua/","bkeypads/lang/russian.lua",[=[
-- Contributors:
-- Eysti (STEAM_0:0:100962542)

return {
	Name = "Russian",
	Flag = "flag16/ru.png",
	Phrases = {
		Access = "Доступ",
		AccessCharge = "Плата за доступ",
		AccessDenied = "Доступ запрещен",
		AccessDeniedKey = "Клавиша при отказе в доступе",
		AccessDeniedKeyTip = "Клавиша, которая будет нажата при неверном вводе кода",
		AccessDeniedNotificationTip = "Получать уведомление, когда на кейпаде введён НЕВЕРНЫЙ код?",
		AccessGranted = "Доступ разрешён",
		AccessGrantedKey = "Клавиша при получении доступа",
		AccessGrantedKeyTip = "Клавиша, которая будет нажата при верном вводе кода",
		AccessGrantedNotificationTip = "Получать уведомление, когда на кейпаде введён ВЕРНЫЙ код?",
		AccessLogs = "Журнал доступа",
		AccessLogsWarrant = "Вам нужен ордер, чтобы иметь возможность просматривать журнал доступа этого кейпада.",
		AccessTable = "Таблица доступа",
		ActiveSound = "Звук если дверь открыта",
		AddGroup = "Добавить %s",
		Added = "Добавлен",
		AdminMenu = "Меню Администратора",
		AdminTool = "Инструмент Администратора",
		All = "Все",
		AllSuperiorKeycards = "Все ключ-карты выше по уровню",
		Appearance = "Внешний вид",
		AreYouSureDeleteImage = "Вы уверены, что хотите удалить картинку?",
		AuthMode = "Режим аутентификации",
		AutoFadingDoor = "Авто-скрывающаяся дверь",
		AutoFadingDoorTip = "Автоматически создавать и подключать скрывающуюся дверь, когда создаётся кейпад для объекта, на который вы сейчас смотрите",
		BackgroundColor = "Цвет заднего плана",
		Behaviour = "Поведение",
		Blacklist = "Чёрный список",
		BlacklistTip = "Кому нужно всегда отказывать в доступе?\nЧёрный список имеет более высокий приоритет, чем белый список.",
		Blacklisted = "В чёрном списке",
		Broken = "Сломан",
		Buttons = "Кнопки",
		CanKeypadCrack = "Может ли быть взломан",
		Cancel = "Отмена",
		Charge = "Плата за доступ",
		ChargeUnauthorized = "Плата только для неавторизированных",
		ChargeUnauthorizedTip = "Только неавторизированные (в чёрном списке/не в белом списке) пользователи должны платить за доступ\nили все должны него платить?",
		CheckingURL = "Проверяем URL-адрес... пожалуйста подождите",
		Cleaned__bkeypads_fading_doors = "Очищены скрывающиеся двери (bKeypads)",
		Cleaned_bKeypads = "Очищены кейпады",
		Cleanup__bkeypads_fading_doors = "Скрывающиеся двери (bKeypads)",
		Clear = "Очистить",
		ClearAccessMatrixConfirm = "Вы уверены, что хотите очистить таблицу доступа?",
		CloseSound = "Звук закрытия",
		Configuration = "Конфигурация",
		CopiedExclamation = "Скопировано!",
		CopyName = "Скопировать имя",
		CopySteamID = "Скопировать SteamID",
		CopySteamID64 = "Скопировать SteamID64",
		CopyValue = "Скопировать значение",
		CustomEllipsis = "Пользовательская...",
		DBinderTip = "Нажмите правой кнопкой мыши, чтобы убрать",
		Delay = "Задержка",
		Delete = "Удалить",
		DeleteImage = "Удалить картинку",
		DeleteSaveConfirm = "Вы уверены, что хотите удалить сохранение \"%s\"?",
		Denied = "Отклонено",
		Destructible = "Разрушаемый",
		Destruction = "Разрушение",
		DisableMapObj = "Отключить объект карты",
		DisableMapObjTip = "Когда включено, объект карты будет отключён; игроки не смогут взаимодействовать с ним напрямую, только через кейпады.\n\nЕсли применяется на дверь, то она будет автоматически закрыта.",
		Dismiss = "Отклонить",
		DomainNotWhitelisted = "Этот домен не находится в списке разрешённых доменов!",
		Done = "Готово",
		Doors = "Двери",
		DroppedKeycard = "Выброшенная ключ-карта",
		DroppedKeycardHideToHolders = "Делать невидимой при подборе",
		DroppedKeycardHideToHoldersTip = "Если включено, то игроки, подбирающие ключ-карту, перестанут её видеть на земле.\n\nВНИМАНИЕ: Из-за бага Гмода, на данный момент невозможно спрятать ключ-карты и отключить им коллизию с игроками, поэтому их могут толкать игроки, которые их даже не видят.",
		DroppedKeycardLevel = "Уровень(s)",
		DroppedKeycardPersistenceTip = "Если включено, то эта ключ-карта будет появляться при каждой загрузке карты.\n\nНажмите Правой Кнопкой Мыши на лежащую ключ-карту держа в руках инструмент постоянства Billy (который можно найти в Меню создания > Вкладка Admin > Постоянность).\n\nВы также можете управлять ключ-картой вашим физганом, чтобы поместить + сохранить это в более желательное место.",
		DroppedKeycardPhysics = "Включить физические свойства",
		DroppedKeycardPhysicsTip = "Если включено, то лежащую ключ-карту можно будет подвинуть.\n\nЕсли постоянна, то это отключит позицию ключ-карты перед созданением при перезагрузки сервера или когда была подвинута физганом.",
		DroppedKeycardPlayerModel = "Модель игрока",
		DroppedKeycardQuantity = "Количество",
		DroppedKeycardQuantityInfinite = "Бесконечная",
		DroppedKeycardTouchToPickup = "Дотронуться, чтобы подобрать",
		DroppedKeycardTouchToPickupTip = "Если включено, то игроки могут наступить на ключ-карту, чтобы подобрать её также, как и при нажатии кнопки E на неё.",
		Enable = "Включить",
		EnterUsergroup = "Введите название ранга",
		Error = "Ошибка",
		FaceID = "FaceID",
		FaceIDTip = "Использовать сканер лица для получения доступа",
		FadingDoor = "Скрывающаяся дверь",
		FadingDoorCreated = "Скрывающаяся дверь создана!",
		FadingDoorHelp = "Скрывающаяся дверь позволяет вам превратить почти любой объект в дверь!\n\nСкрывающаяся Дверь может быть подключена с помощью инструмента 'Подключатель', позволяет вам контролировать вашу базу, творения или ценности.",
		FadingDoorRemoved = "Скрывающаяся дверь удалена!",
		FadingDoorSettingsCopied = "Настройки скрывающейся двери скопированы!",
		FadingDoorUpdated = "Скрывающаяся дверь обновлена!",
		Finished = "Закончить",
		Freeze = "Заморозить",
		FreezeTip = "Должнен ли кейпад быть заморожен сразу после создания",
		Friends = "Друзья",
		General = "Общее",
		Granted = "Предоставлен",
		GroupAgendaGroup = "Группа агенды",
		GroupCustomLuaFunction = "Пользовательская Lua функция",
		GroupCustomTeamGroup = "Пользовательская команда",
		GroupDemoteGroup = "Группа понижений",
		GroupDoorGroup = "Группа дверей",
		GroupJobCategory = "Категория работ",
		GroupKeycardLevel = "Уровень ключ-карты",
		GroupMe = "Меня",
		Hacked = "Взломан",
		HealthAdded = "+%d ХП",
		Help = "Помощь",
		HideMapObj = "Спрятать",
		HideMapObjTip = "Это прикратит прорисовку кнопки в мире.\n\nЭто может работать для некоторых кнопок из-за карты; перенаправление +use может быть более эффективным в таком случае.",
		HoldLength = "Длина удержания:",
		HoldLengthTip = "Как долго дверь должна держаться открытой в секундах?",
		Idle = "Бездействие",
		ImageAlreadyExists = "Вы уже добавили эту картинку (\"%s\")",
		ImageName = "Название картинки...",
		ImageURL = "URL-адрес картинки",
		Indestructible = "Неразрушаемый",
		InitialDelay = "Задержка перед нажатием:",
		InitialDelayTip = "Как долго кейпад должен ждать перед тем, чтобы открыть дверь?",
		InvalidImage = "Недействительный картинка:\n",
		InvalidURL = "URL-адрес был недействителен. Примеры:\n\nhttps://i.imgur.com/9j3U3SY.jpg\nhttps://i.imgur.com/auA1H2y.jpg",
		Job = "Работа",
		Jobs = "Работы",
		JobsSelector = "Выбор работ",
		Key = "Клавиша",
		Keycard = "Ключ-карта",
		KeycardDrop = "Выбросить",
		KeycardInstructions = "Нажмите Левую Кнопку Мыши смотря на кейпад, чтобы вставить ключ-карту\n\nНажмите Правую Кнопку Мыши, чтобы идентифицировать себя\n\nR/ПЕРЕЗАРЯДКА, чтобы открыть инвентарь ключ-карт",
		KeycardLevel = "Уровень %d",
		KeycardLevels = "Уровни",
		KeycardSwitch = "Сменить",
		KeycardTip = "Используйте ключ-карты для идентификации",
		KeypadAccessLogs = "Журнал доступа кейпада",
		KeypadAccessMatrixCopied = "Скопирована таблица доступа кейпада!",
		KeypadAccessMatrixCopyError = "Произашла ошибка при копировании таблицы доступа кейпада - простите!",
		KeypadAccessMatrixCopying = "Скачиваем таблицу доступа кейпада...",
		KeypadAccessTip2 = "Нажмите правую кнопку мыши на строку, чтобы удалить её",
		KeypadBattery = "Батарея кейпада",
		KeypadBroken = "Кейпад сломан!",
		KeypadHackedAdminHidden = "[НАЖМИТЕ ДЛЯ ПРОСМОТРА]",
		KeypadMethod = "Метод",
		KeypadNameTip = "Задайте дружелюбное название вашему кейпаду.\nОно будет показываться в уведомлениях и может помочь администрации идентифицировать ваш кейпад в логах.",
		KeypadOnlyFadingDoor = "Эту дверь можно открывать и закрывать только с помощью кейпада!",
		KeypadRepaired = "Кейпад отремонтирован!",
		KeypadShield = "Щит кейпада",
		KeypadShieldBattery = "Батарея для щита кейпада",
		LastSaved = "Последнее сохранение: %s",
		LastUpdated = "Последнее обновление",
		LinkTypeButton = "ПОДКЛЮЧЕНИЕ КНОПКИ КАРТЫ",
		LinkTypeDoor = "ПОДКЛЮЧЕНИЕ ДВЕРИ КАРТЫ",
		LinkTypeFadingDoor = "ПОДКЛЮЧЕНИЕ СКРЫВАЮЩЕЙСЯ ДВЕРИ",
		LinkTypeKeypad = "ПОДКЛЮЧЕНИЕ КЕЙПАДА",
		LinkTypeMap = "ПОДКЛЮЧЕНИЕ ОБЪЕКТА КАРТЫ",
		LinkedSuccessfully = "Подключение произошло успешно!",
		Linker = "Подключатель",
		LinkerHelp = "Подключатель позволяет подключить скрывающуюся дверь, двери карты и кнопки карты к кейпадам.\n\nС помощью Подключателя ты даже можешь подключить два кейпада друг к другу, тогда они будут использовать одни и те же настройки!",
		LoadSave = "Загрузить сохранение",
		LoadSaveFailed = "Не удалось загрузить это сохранение! Взможно, оно повреждено, устарело или баг/ошибка случилась.",
		LoadSaveWarning = "Вы уверены, что хотите загрузить сохранение \"%s\"?\nВы потеряете все несохранённые настройки.",
		LoadingEllipsis = "Загрузка...",
		LogoImage = "Логотип/Картинка",
		Look = "Смотря",
		ManualSteamID = "SteamID/SteamID64/Ссылка на профиль Steam",
		ManualSteamIDError = "Мы не можем распознать SteamID, SteamID64 или ссылку на профиль Steam, которую вы ввели.\nПримеры:\n\nSteamID: %s\nSteamID64: %s\nСсылка на профиль Steam: %s\nСсылка на профиль Steam: %s",
		ManualSteamIDNetworkError = "Произошла сетевая ошибка, которая помешала нам опознать эту Ссылку на профиль Steam.\nПожалуйста, попытайтесь снова позже или введите SteamID/SteamID64 вручную.",
		ManualSteamIDProfileError = "Мы не можем извлечь SteamID из этой Ссылки на профиль Steam - пожалуйста, проверьте ссылку и попытайтесь снова.",
		ManualSteamIDProfileNotFound = "Не был найден пользователь Steam по этой ссылке!\nПожалуйста, попытайтесь снова позже или введите SteamID/SteamID64 вручную.",
		MapDoorToggleTip = "Это приведет к тому, что дверь будет открыта или закрыта, но не будет возвращена назад, когда кейпад закончит свой вывод.",
		MapDoubleToggle = "Двойное нажатие",
		MapDoubleToggleTip = "Это приведет к тому, что кнопка будет нажата дважды (НАЖАТИЕ .. НАЖАТИЕ).",
		MapHold = "Удерживание",
		MapHoldTip = "Это приведет к тому, что кнопка будет удерживаться до тех пор, пока кейпад не завершит свою \"Длину Нажатия\" (НАЖАТИЕ .. ОЖИДАНИЕ .. ОТЖАТИЕ)",
		MapLinking = "Подключение карты",
		MapPreventLockpick = "Предотвратить взлом",
		MapPreventLockpickTip = "На DarkRP отключит возможность взламывать эту дверь.",
		MapRedirectUse = "Перенаправить +use на кейпад",
		MapRedirectUseTip = "Это приведет к тому, что любой игрок, пытающийся использовать объект карты, будет перенаправлен на кейпад.",
		MapToggle = "Переключение",
		MapToggleTip = "Это приведет к тому, что кнопка будет переключена один раз (НАЖАТИЕ), а не по умолчанию (НАЖАТИЕ .. ОТЖАТИЕ).",
		MaxHealth = "Макс. прочность",
		Mode = "Режим",
		Mouse = "Мышью",
		Name = "Имя",
		Nearby = "Рядом",
		NewImage = "+ Новый",
		NewImageSubtitle = "Введите URL-адрес картинки.\n\n* Должно находиться на разрешённом домене\n* Рекомендованное разрешение: 256x256\n* Должно иметь формат JPEG или PNG\n* Максимальный размер: 2 MB",
		NewImageTitle = "Новая картинка",
		No = "Нет",
		NoCollide = "Без коллизии",
		NoCollideTip = "Должен ли кейпад иметь коллизию с игроками и объектами или нет - не волнуйтесь, он не сможет выпасть из мира",
		NoData = "Нет данных",
		None = "None",
		NotPersistent = "Не постоянен",
		Notification_Access = "Доступ был %s для %s",
		Notification_Access_Named = "Доступ был %s для %s для кейпада %s",
		Notification_DENIED = "ЗАПРЕЩЁН",
		Notification_GRANTED = "РАЗРЕШЁН",
		Notification_PaymentCantAfford = "Вы не можете позволить себе %s для доступа к кейпаду!",
		Notification_PaymentCantAfford_Named = "Вы не можете позволить себе %s для доступа к %s!",
		Notification_PaymentReceived = "Вы получили %s от %s за доступ к кейпаду!",
		Notification_PaymentReceived_Named = "Вы получили %s от %s за доступ к %s!",
		Notification_PaymentTaken = "Вы заплатили %s для доступа к этому кейпаду",
		Notification_PaymentTaken_Named = "Вы заплатили %s для доступа к %s",
		Notifications = "Уведомления",
		Offline = "Оффлайн",
		Online = "Онлайн",
		OpenSound = "Звук открытия",
		Optimizing = "Оптимизирование: %s",
		OwnedBy = "Владелец",
		PIN = "ПИН",
		PINTip = "Используйте цифровой ПИН-КОД с размеров от 1 до 6 цифр для аутентификации\nСОВЕТ: Вы можете использовать нумпад на вашей клавиатуре для ввода!",
		Payment = "Плата",
		PaymentAboveMaximum = "Максимальный размер платы за вход - %s",
		PaymentBelowMinimum = "Минимальный размер платы за вход -  %s",
		PaymentEntry = "Введите кол-во денег, которое будут платить люди, чтобы получить доступ.\nОни будут предупреждены о том, что им нужно платить.",
		PaymentMaximum = "Максимум: %s",
		PaymentMinimum = "Минимум: %s",
		Persistence = "Постоянность",
		PersistenceHelp = "Этот инструмент позволяет создать постоянные кейпады - кейпады, которые остаются после перезапуска сервера\n\nТакже этот инструмент имеет мощную функцию - профили, который позволяет создать отдельные постоянные конфигурации кейпада на одной карте и переключаться между ними на лету.",
		Persistent = "Постоянный",
		PersistentKeycardSave = "Постоянный спавн ключ-карты сохранён!",
		Player = "Игрока",
		Players = "Игроки",
		PlayersSelector = "Выбор игрока(ов)",
		Preview = "Предпросмотр",
		Profile = "Профиль",
		ProfileSwitchedChat = "Постоянный профиль переключён на \"%s\"",
		Profiles = "Профили",
		Properties = "Свойства",
		PseudoMapLink = "Псевдосвязь",
		PseudoMapLinkTip = "Когда включено, подключенный кейпад не будет что-либо делать с объектом карты, когда доступ разрешён/запрещён. Это позволяет по простому отключить возможность взлома, перенаправить +use, отключить или спрятать кнопки и двери без влияния кейпада на них.",
		Recent = "Недавние",
		Refresh = "Обновить",
		Remove = "Убрать",
		RepeatDelay = "Задержка повторений:",
		RepeatDelayTip = "Как долго кейпад должен ждать в секундах, чтобы совершить повторение?",
		Repeats = "Повторения:",
		RepeatsTip = "Сколько раз кейпад должен повторить заданное действие?",
		Reset = "Сбросить",
		ResetAllData = "Сбросить все данные о кейпадах Billy",
		ResetAllDataAreYouSure = "Вы уверены, что хотите сбросить все данные о кейпадах Billy?\nЭто может помочь исправить ошибки, если ваши локальные файлы были повреждены.\nЭто сбросит все ваши настройки, сохранённые кейпады, кэши, и т.д. и вернёт кейпады Billy в изначальное состояние для вас.\n\nЕсли вы получаете ошибки только на этом сервере, скорее всего кейпады Billy устарели. Свяжитесь с владельцем сервера, чтобы узнать о том, последней ли версии скрипт!",
		ResetSettings = "Сбросить настройки",
		ResetSettingsAreYouSure = "Вы уверены, что хотите сбросить настройки?\nМеню создания будет перезагружено",
		Reversed = "Открыть после установки",
		SBoxLimit__bkeypads_fading_doors = "Вы достигли лимита скрывающихся дверей (bKeypads)!",
		SBoxLimit_bKeypads = "Вы достигли лимита кейпадов!",
		Save = "Сохранить",
		SaveKeypad = "Сохранить кейпад",
		SaveKeypadAlreadyExists = "Такой файл уже существует, хотите ли вы его перезаписать?\nПоследнее изменение файла было %s",
		SaveKeypadFileName = "Название сохранения кейпада:",
		SaveLoadTip = "Вы можете сохранять и загружать настройки тут!",
		SavePersistentKeypads = "Сохранить постоянные кейпады",
		SavedKeypads = "Сохранённые кейпады",
		Scanning = "Сканирование",
		ScanningStatus = "Статус сканирования",
		Search = "Поиск",
		SearchEllipsis = "Поиск...",
		SetLogoImage = "Установить логотип/картинку",
		SetPayment = "Установить плату",
		SetPaymentTip = "Брать плату с людей за доступ к этому кейпаду",
		Setting_3D2DDistance = "3D2D Дистанция прогрузки",
		Setting_3D2DDistanceTip = "На какой дистанции 3D2D Интерфейс должен пропадать? (например, экраны кейпадов, декали кейпадов, идентификация ключ-карты и т.д.)",
		Setting_Accessibility = "Доступность",
		Setting_AutoThreshold = "Порог FPS для автоматического режима",
		Setting_AutoThresholdTip = "На каком FPS должен включиться режим оптимизации??",
		Setting_CustomImages = "Пользовательские картинки",
		Setting_CustomImagesTip = "Если вы не хотите видеть пользовательские картинки, то вы можете выключить их здесь. Вы всё-равно будете видеть ваши пользовательские картинки.",
		Setting_CustomImages_Imgur = "Только Imgur",
		Setting_CustomImages_ImgurTip = "Пользовательские картинки могут быть использованы для получения вашего IP адреса. Очень сложно узнать IP адрес каждого игрока на сервере, но если вы сильно обеспокоены своей безопасностью, то вы можете включить только картинки с Imgur.com(Безопасный сайт).\n\nПРИМЕЧАНИЕ: Изначально, Imgur - единственный разрешённый источник картинок, но это может быть именено владельцем сервера (который и так знает ваш IP адрес)",
		Setting_DrawKeypadProperties = "Отображать свойства кейпадов",
		Setting_DrawKeypadPropertiesTip = "Отображает свойства кейпада под ним когда вы его ставите.",
		Setting_KeycardTextures = "Отключить динамические текстуры ключ-Карты",
		Setting_KeycardTexturesTip = "Динамические текстуры ключ-Карты и так хорошо оптимизированы, но ПК или нагруженные сервера могут испытывать трудности.",
		Setting_NotificationsMax = "Максимум уведомлений",
		Setting_NotificationsMaxTip = "Максимальное число уведомлений, которое может появиться перед пропажей старых.",
		Setting_NotificationsTextSize = "Размер текста",
		Setting_NotificationsTime = "Длительность уведомлений",
		Setting_NotificationsTimeTip = "Как долго уведомления должны показываться перед тем, как исчезнуть?",
		Setting_Optimizations = "Оптимизации",
		Setting_OptimizationsTip = "Кейпады Billy делают оптимизацию производительности на основе FPS вашей игры.\n\nАвто: Отслеживает ваш FPS и на лету меняет оптимизацию\nНет: Никакие оптимизации не делаются\nКартошка: Применяются все оптимизации",
		Setting_Optimizations_Auto = "Авто",
		Setting_Optimizations_Potato = "Картошка",
		Setting_Other = "Остальное",
		Setting_PINInputMode = "Режим ввода ПИН-кода",
		Setting_PINInputModeTip = "Как вы предпочитаете вводить ПИН-код в кейпад?\n\nСмотря: Смотреть на каждые кнопки и нажимать E\nМышью: Нажать E на кейпад, чтобы освободить мышку и нажимать на кнопки",
		Setting_TooltipSize = "Размер текста у подсказок",
		Settings = "Настройки",
		Shield = "Щит",
		ShieldAdded = "+%d к щиту",
		Size = "Размер",
		Slant = "Наклон кейпада",
		SlantTip = "Даёт (случайный) эффект того, что кейпад еле держится на стене",
		Slanted = "Наклонён",
		Sounds = "Звуки",
		Spawn = "Создать",
		SpawnDroppedKeycard = "Создать спавн ключ-карты",
		SpawnMenuKeypad = " " .. "Кейпад",
		SteamFriends = "Друзья из Steam",
		SteamIDFinder = "Узнать SteamID",
		Switch = "Переключить",
		Team = "Команда",
		Teams = "Команды",
		Time = "Время",
		ToggleActive = "Переключение по нажатию",
		ToolHelp1 = "Кейпады позволяют контролировать доступ к дверям, скрывающимся дверям, компонентам Wiremod и т.д.",
		ToolHelp2 = "Вы можете дать доступ к кейпадам через ключ-карты или распознование лица, которое может распозавать SteamID, ранг, работу/команду друга.",
		ToolHelp3 = "Через пользовательские Lua функции, владельцы серверов могут добавлять больше возможностей, например, уровень, банда/тусовка, и т.д.",
		ToolHelp4 = "Однако ваши кейпады могут быть взломаны взломщиками кейпадов; прислушивайтесь, чтобы услышать звуковые сигналы!",
		ToolScreenNoPermission = "У вас нету доступа для использования этого!",
		ToolScreenNoPermissionEnt = "У вас нету доступа к этому энтити!",
		Tutorial = "Руководство",
		Type = "Тип",
		Uncrackable = "Невзламываемый",
		UncrackableTip = "Может ли кейпад быть взломан взломщиком кейпадов",
		Undo_bKeypad = "Кейпад",
		Undo_bKeypads_Button_Link = "Подключение кнопки (bKeypads)",
		Undo_bKeypads_Door_Link = "Подключение двери (bKeypads)",
		Undo_bKeypads_FadingDoor = "Скрывающаяся дверь (bKeypads)",
		Undo_bKeypads_FadingDoor_Link = "Подключение скрывающейся двери (bKeypads)",
		Undo_bKeypads_Keypad_Link = "Подключение кейпада (bKeypads)",
		Undo_bKeypads_Map_Link = "Подключение карты (bKeypads)",
		Undone_bKeypad = "Отменён кейпад",
		Undone_bKeypads_Button_Link = "Отменёно подключение кнопки (bKeypads)",
		Undone_bKeypads_Door_Link = "Отменёно подключение двери (bKeypads)",
		Undone_bKeypads_FadingDoor = "Отменёна Скрывающаяся дверь (bKeypads)",
		Undone_bKeypads_FadingDoor_Link = "Отменёно подключение скрывающейся двери (bKeypads)",
		Undone_bKeypads_Keypad_Link = "Отменёно подключение кейпада (bKeypads)",
		Undone_bKeypads_Map_Link = "Отменёно подключение карты (bKeypads)",
		Unknown = "Неизвестное",
		UnlinkedSuccessfully = "Отключено успешно!",
		Unnamed = "(Безымянное)",
		Usergroup = "Ранг",
		Value = "Значение",
		ViewProfile = "Просмотр профиля",
		Weld = "Сварка",
		WeldTip = "Должен ли быть кейпад приварен после создания?",
		When = "Когда",
		Whitelist = "Белый список",
		WhitelistTip = "Кому доступ должен быть разрешён?",
		Whitelisted = "В белом списке",
		WhitelistedDomains = "Разрешённые Домены",
		WhitelistedDomainsTip = "Этот сервер допускает только следующие домены URL-адресов изображений:",
		Who = "Кто",
		WiremodTip = "Должны ли быть включены входы/выходы Wiremod-а для этого кейпада",
		Yes = "Да",
		s_hour = "%d час назад",
		s_hours = "%d часов назад",
		s_minute = "%d минуту назад",
		s_minutes = "%d минут назад",
		s_second = "%d секунду назад",
		s_seconds = "%d секунд назад",
		["tool.bkeypads.copy"] = "Скопировать таблицу доступа кейпада",
		["tool.bkeypads.create_update"] = "Создать/Обновить кейпад",
		["tool.bkeypads.desc"] = "Создаёт кейпад для защиты доступа к дверям, скрывающимся дверям и т.д.",
		["tool.bkeypads.name"] = "Кейпады Billy",
		["tool.bkeypads.switch_linker"] = "Переключится на подключатель",
		["tool.bkeypads_admin_tool.desc"] = "Просмотр подключений кейпадов, таблиц доступа, свойств и журнала доступа",
		["tool.bkeypads_admin_tool.focus"] = "Сфокусироваться на кейпаде",
		["tool.bkeypads_admin_tool.help"] = "Инструмент Администратора может быть использован для просмотра разной информации о кейпаде.\n\nПосмотрите на кейпад, чтобы увидеть его свойства\n\nНажмите левую кнопки мыши на кейпад, чтобы сфокусироваться на нём.\nНажмите правую кнопки мыши на кейпад, чтобы разфокусировать кейпад.\n\nНажмите кнопку ПЕРЕЗАРЯДКИ, чтобы открыть меню администратора (свойства, логи доступа, таблица доступа.)",
		["tool.bkeypads_admin_tool.menu"] = "Просмотр Админ-меню",
		["tool.bkeypads_admin_tool.name"] = "Инструмент Администратора",
		["tool.bkeypads_admin_tool.unfocus"] = "Разфокусироваться",
		["tool.bkeypads_breaker.break_keypad"] = "Сломать кейпад",
		["tool.bkeypads_breaker.desc"] = "\"Ломает\" кейпады для кинематографического эффекта",
		["tool.bkeypads_breaker.help"] = "\"Ломает\" кейпады для кинематографического эффекта. Сломанные кейпады не могут быть использованы и они будут хранить подключения к объектам карты, дверям, скрываюшимся дверям и клавиши открытыми и разблокированными.\n\nЭто подходит для ивентов шде вы можете симулировать взломанные или неисправные системы безопасности.",
		["tool.bkeypads_breaker.name"] = "Ломатель кейпадов",
		["tool.bkeypads_breaker.repair_keypad"] = "Починить кейпад",
		["tool.bkeypads_fading_door.copy"] = "Скопировать настройки",
		["tool.bkeypads_fading_door.desc"] = "Превращает всё в скрывающуюся дверь",
		["tool.bkeypads_fading_door.door"] = "Создать/обновить скрывающуюся дверь",
		["tool.bkeypads_fading_door.info1"] = "Скрывающаяся дверь позволяет превратить любой проп в дверь, через которую игроки могут проходить",
		["tool.bkeypads_fading_door.info2"] = "Скрывающаяся дверь может быть открыта и закрыта только через",
		["tool.bkeypads_fading_door.info3"] = "Используйте подключатель, чтобы соедитнить кейпад со скрывающейся дверью",
		["tool.bkeypads_fading_door.name"] = "Скрывающаяся дверь",
		["tool.bkeypads_fading_door.remove"] = "Убрать скрывающуюся дверь",
		["tool.bkeypads_linker.Finished"] = "Закончено",
		["tool.bkeypads_linker.desc"] = "Подключает кейпады к скрывающимся дверям, объектам карты и другим кейпадам",
		["tool.bkeypads_linker.link_all"] = "Подключить к кейпаду/скрывающейся двери/объекту карты",
		["tool.bkeypads_linker.link_fading_door"] = "Подключить к скрывающейся двери",
		["tool.bkeypads_linker.link_keypad"] = "Подключить к кейпаду",
		["tool.bkeypads_linker.link_map_obj"] = "Подключить к объекту карты",
		["tool.bkeypads_linker.link_map_obj_info"] = "Не забудьте настроить подключения объектов карты на ваш вкус в настройках инструмента!",
		["tool.bkeypads_linker.name"] = "Подключатель",
		["tool.bkeypads_linker.on_access_denied"] = "При получении доступа...",
		["tool.bkeypads_linker.on_access_granted"] = "При отказе в доступе...",
		["tool.bkeypads_linker.select"] = "Выбрать кейпад",
		["tool.bkeypads_linker.switch_access"] = "Сменить режим доступа",
		["tool.bkeypads_linker.switch_keypads"] = "Сменить на инструмент кейпада",
		["tool.bkeypads_linker.unlink_fading_door"] = "Отключить от скрывающейся двери",
		["tool.bkeypads_linker.unlink_keypad"] = "Отключить от кейпада",
		["tool.bkeypads_linker.unlink_map_obj"] = "Отключить от объекта карты ",
		["tool.bkeypads_persistence.delete"] = "Удалить постоянный кейпад",
		["tool.bkeypads_persistence.desc"] = "Позволяет вам создать кейпады, которые остаются после перезагрузки сервера",
		["tool.bkeypads_persistence.make_persistent"] = "Сделать постоянным",
		["tool.bkeypads_persistence.name"] = "Постоянность",
		["tool.bkeypads_persistence.notification.created"] = "Создан постоянный кейпад для профиля \"%s\"",
		["tool.bkeypads_persistence.notification.deleted"] = "Удалён постоянный кейпад для профиля \"%s\"",
		["tool.bkeypads_persistence.notification.updated"] = "Сохранён постоянный кейпад для профиля \"%s\"",
		["tool.bkeypads_persistence.update"] = "Обновить постоянный кейпад",
	}
}]=])
A("addons/gms_bkeypads/lua/","bkeypads/lib/clip.lua",[=[
AddCSLuaFile()
if SERVER then return end

local render = render
local Vector = Vector
local STENCIL_ALWAYS = STENCIL_ALWAYS
local STENCIL_KEEP = STENCIL_KEEP
local STENCIL_REPLACE = STENCIL_REPLACE
local STENCIL_EQUAL = STENCIL_EQUAL
local MATERIAL_CULLMODE_CW = MATERIAL_CULLMODE_CW
local MATERIAL_CULLMODE_CCW = MATERIAL_CULLMODE_CCW

local transparent = Color(0, 0, 0, 0)
local clipping = false

local clip = {}
setmetatable(clip, {
	__call = function()
		if clipping then
			clipping = false
			render.SetStencilEnable(false)
			return true
		end
		return false
	end
})
setfenv(1, clip)

local stencil do
local stenciling = false
function stencil()
	if stenciling then
		render.SetStencilCompareFunction(STENCIL_EQUAL)
		stenciling = false
		return
	end

	render.SetStencilWriteMask(0xFF)
	render.SetStencilTestMask(0xFF)
	render.SetStencilReferenceValue(0)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_KEEP)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.ClearStencil()

	render.SetStencilEnable(true)
	render.SetStencilReferenceValue(1)

	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)

	stenciling = true
end end

do
	local vert1, vert2, vert3, vert4 = Vector(), Vector(), Vector(), Vector()
	function clip:Scissor2D(w, h, x, y, z)
		if clip() then return end

			vert1:SetUnpacked(
				x or 0,
				y or 0,
				z or 0
			)

			vert2:SetUnpacked(
				x or 0,
				h + (y or 0),
				z or 0
			)

			vert3:SetUnpacked(
				w + (x or 0),
				h + (y or 0),
				z or 0
			)

			vert4:SetUnpacked(
				w + (x or 0),
				y or 0,
				z or 0
			)

		stencil()

			render.CullMode(MATERIAL_CULLMODE_CW)
				render.SetColorMaterial()
				render.DrawQuad(vert1, vert2, vert3, vert4, transparent)
			render.CullMode(MATERIAL_CULLMODE_CCW)

		stencil()

		clipping = true
	end
end

do
	function clip:Scissor3D(pos, ang, mins, maxs)
		if clip() then return end

		stencil()

			render.SetColorMaterial()
			render.DrawBox(pos, ang, mins, maxs, transparent, true)

		stencil()

		clipping = true
	end
end

return clip]=])
A("addons/gms_bkeypads/lua/","bkeypads/lib/ease.lua",[=[
-- FIXME https://github.com/Facepunch/garrysmod/pull/1755
-- probably won't get merged for years, so here we are

local math = math

local ease = {}
setfenv(1, ease)

--[[---------------------------------------------------------
	Source code of functions
-----------------------------------------------------------]]

-- https://github.com/Facepunch/garrysmod/pull/1755
-- https://web.archive.org/web/20201212082306/https://easings.net/
-- https://web.archive.org/web/20201218211606/https://raw.githubusercontent.com/ai/easings.net/master/src/easings.yml

--[[---------------------------------------------------------
	Easing constants
-----------------------------------------------------------]]

local c1 = 1.70158
local c3 = c1 + 1
local c2 = c1 * 1.525
local c4 = ( 2 * math.pi ) / 3
local c5 = ( 2 * math.pi ) / 4.5
local n1 = 7.5625
local d1 = 2.75

--[[---------------------------------------------------------
	Easing functions
-----------------------------------------------------------]]

function InSine( x )
	return 1 - math.cos( ( x * math.pi ) / 2 )
end

function OutSine( x )
	return math.sin( ( x * math.pi ) / 2 )
end

function InOutSine( x )
	return -( math.cos( math.pi * x ) - 1 ) / 2
end

function InQuad( x )
	return x * x
end

function OutQuad( x )
	return 1 - ( 1 - x ) * ( 1 - x )
end

function InOutQuad( x )
	return x < 0.5 && 2 * x * x || 1 - ( ( -2 * x + 2 ) ^ 2 ) / 2
end

function InCubic( x )
	return x * x * x
end

function OutCubic( x )
	return 1 - ( ( 1 - x ) ^ 3 )
end

function InOutCubic( x )
	return x < 0.5 && 4 * x * x * x || 1 - ( ( -2 * x + 2 ) ^ 3 ) / 2
end

function InQuart( x )
	return x * x * x * x
end

function OutQuart( x )
	return 1 - ( ( 1 - x ) ^ 4 )
end

function InOutQuart( x )
	return x < 0.5 && 8 * x * x * x * x || 1 - ( ( -2 * x + 2 ) ^ 4 ) / 2
end

function InQuint( x )
	return x * x * x * x * x
end

function OutQuint( x )
	return 1 - ( ( 1 - x ) ^ 5 )
end

function InOutQuint( x )
	return x < 0.5 && 16 * x * x * x * x * x || 1 - ( ( -2 * x + 2 ) ^ 5 ) / 2
end

function InExpo( x )
	return x == 0 && 0 || ( 2 ^ ( 10 * x - 10 ) )
end

function OutExpo( x )
	return x == 1 && 1 || 1 - ( 2 ^ ( -10 * x ) )
end

function InOutExpo( x )
	return x == 0
		&& 0
		|| x == 1
		&& 1
		|| x < 0.5 && ( 2 ^ ( 20 * x - 10 ) ) / 2
		|| ( 2 - ( 2 ^ ( -20 * x + 10 ) ) ) / 2
end

function InCirc( x )
	return 1 - math.sqrt( 1 - ( x ^ 2 ) )
end

function OutCirc( x )
	return math.sqrt( 1 - ( ( x - 1 ) ^ 2 ) )
end

function InOutCirc( x )
	return x < 0.5
		&& ( 1 - math.sqrt( 1 - ( ( 2 * x ) ^ 2 ) ) ) / 2
		|| ( math.sqrt( 1 - ( ( -2 * x + 2 ) ^ 2 ) ) + 1 ) / 2
end

function InBack( x )
	return c3 * x * x * x - c1 * x * x
end

function OutBack( x )
	return 1 + c3 * ( ( x - 1 ) ^ 3 ) + c1 * ( ( x - 1 ) ^ 2 )
end

function InOutBack( x )
	return x < 0.5
		&& ( ( ( 2 * x ) ^ 2 ) * ( ( c2 + 1 ) * 2 * x - c2 ) ) / 2
		|| ( ( ( 2 * x - 2 ) ^ 2 ) * ( ( c2 + 1 ) * ( x * 2 - 2 ) + c2 ) + 2 ) / 2
end

function InElastic( x )
	return x == 0
		&& 0
		|| x == 1
		&& 1
		|| -( 2 ^ ( 10 * x - 10 ) ) * math.sin( ( x * 10 - 10.75 ) * c4 )
end

function OutElastic( x )
	return x == 0
		&& 0
		|| x == 1
		&& 1
		|| ( 2 ^ ( -10 * x ) ) * math.sin( ( x * 10 - 0.75 ) * c4 ) + 1
end

function InOutElastic( x )
	return x == 0
		&& 0
		|| x == 1
		&& 1
		|| x < 0.5
		&& -( ( 2 ^ ( 20 * x - 10 ) ) * math.sin( ( 20 * x - 11.125 ) * c5 ) ) / 2
		|| ( ( 2 ^ ( -20 * x + 10 ) ) * math.sin( ( 20 * x - 11.125 ) * c5 ) ) / 2 + 1
end

function InBounce( x )
	return 1 - easeOutBounce( 1 - x )
end

function OutBounce( x )
	if ( x < 1 / d1 ) then
		return n1 * x * x
	elseif ( x < 2 / d1 ) then
		x = x - ( 1.5 / d1 )
		return n1 * x * x + 0.75
	elseif ( x < 2.5 / d1 ) then
		x = x - ( 2.25 / d1 )
		return n1 * x * x + 0.9375
	else
		x = x - ( 2.625 / d1 )
		return n1 * x * x + 0.984375
	end
end

function InOutBounce( x )
	return x < 0.5
		&& ( 1 - easeOutBounce( 1 - 2 * x ) ) / 2
		|| ( 1 + easeOutBounce( 2 * x - 1 ) ) / 2
end

return ease]=])
A("addons/gms_bkeypads/lua/","bkeypads/lib/markup.lua",[=[
-- FIXME https://github.com/Facepunch/garrysmod/pull/1732
-- probably won't get merged for years, so here we are

local string = string
local table = table
local surface = surface
local tostring = tostring
local ipairs = ipairs
local setmetatable = setmetatable
local math = math
local utf8 = utf8
local _Color = Color

local MarkupObject = {}
MarkupObject.__index = MarkupObject
--debug.getregistry().MarkupObject = MarkupObject

local markup = {}
setfenv(1, markup)

--[[---------------------------------------------------------
	Name: Constants used for text alignment.
		  These must be the same values as in the draw module.
-----------------------------------------------------------]]
TEXT_ALIGN_LEFT		= 0
TEXT_ALIGN_CENTER	= 1
TEXT_ALIGN_RIGHT	= 2
TEXT_ALIGN_TOP		= 3
TEXT_ALIGN_BOTTOM	= 4

--[[---------------------------------------------------------
	Name: Color(Color(r, g, b, a))
	Desc: Convenience function which converts a Color object into a string
	      which can be used in the <color=r,g,b,a></color> tag

	      e.g. Color(255, 0, 0, 150) -> 255,0,0,150
	           Color(255, 0, 0)      -> 255,0,0
	           Color(255, 0, 0, 255) -> 255,0,0

	Usage: markup.Color(Color(r, g, b, a))
-----------------------------------------------------------]]
function Color( col )
	return
		col.r .. "," ..
		col.g .. "," ..
		col.b ..
		-- If the alpha value is 255, we don't need to include it in the <color> tag, so just omit it:
		( col.a == 255 and "" or ( "," .. col.a ) )
end

local Color = _Color

--[[---------------------------------------------------------
	Name: Temporary information used when building text frames.
-----------------------------------------------------------]]
local colour_stack = { Color( 255, 255, 255 ) }
local font_stack = { "DermaDefault" }
local blocks = {}

local colourmap = {

-- it's all black and white
	["black"] =		Color( 0, 0, 0 ),
	["white"] =		Color( 255, 255, 255 ),

-- it's greys
	["dkgrey"] =	Color( 64, 64, 64 ),
	["grey"] =		Color( 128, 128, 128 ),
	["ltgrey"] =	Color( 192, 192, 192 ),

-- account for speeling mistakes
	["dkgray"] =	Color( 64, 64, 64 ),
	["gray"] =		Color( 128, 128, 128 ),
	["ltgray"] =	Color( 192, 192, 192 ),

-- normal colours
	["red"] =		Color( 255, 0, 0 ),
	["green"] =		Color( 0, 255, 0 ),
	["blue"] =		Color( 0, 0, 255 ),
	["yellow"] =	Color( 255, 255, 0 ),
	["purple"] =	Color( 255, 0, 255 ),
	["cyan"] =		Color( 0, 255, 255 ),
	["turq"] =		Color( 0, 255, 255 ),

-- dark variations
	["dkred"] =		Color( 128, 0, 0 ),
	["dkgreen"] =	Color( 0, 128, 0 ),
	["dkblue"] =	Color( 0, 0, 128 ),
	["dkyellow"] =	Color( 128, 128, 0 ),
	["dkpurple"] =	Color( 128, 0, 128 ),
	["dkcyan"] =	Color( 0, 128, 128 ),
	["dkturq"] =	Color( 0, 128, 128 ),

-- light variations
	["ltred"] =		Color( 255, 128, 128 ),
	["ltgreen"] =	Color( 128, 255, 128 ),
	["ltblue"] =	Color( 128, 128, 255 ),
	["ltyellow"] =	Color( 255, 255, 128 ),
	["ltpurple"] =	Color( 255, 128, 255 ),
	["ltcyan"] =	Color( 128, 255, 255 ),
	["ltturq"] =	Color( 128, 255, 255 ),

}

--[[---------------------------------------------------------
	Name: colourMatch(c)
	Desc: Match a colour name to an rgb value.
	Usage: ** INTERNAL ** Do not use!
-----------------------------------------------------------]]
local function colourMatch( c )
	return colourmap[ string.lower( c ) ]
end

--[[---------------------------------------------------------
	Name: ExtractParams(p1,p2,p3)
	Desc: This function is used to extract the tag information.
	Usage: ** INTERNAL ** Do not use!
-----------------------------------------------------------]]
local function ExtractParams( p1, p2, p3 )

	if ( string.sub( p1, 1, 1 ) == "/" ) then

		local tag = string.sub( p1, 2 )

		if ( tag == "color" or tag == "colour" ) then
			table.remove( colour_stack )
		elseif ( tag == "font" or tag == "face" ) then
			table.remove( font_stack )
		end

	else

		if ( p1 == "color" or p1 == "colour" ) then

			local rgba = colourMatch( p2 )

			if ( rgba == nil ) then
				rgba = {}
				local x = { "r", "g", "b", "a" }
				local n = 1
				for k, v in string.gmatch( p2, "(%d+),?" ) do
					rgba[ x[ n ] ] = k
					n = n + 1
				end
			end

			table.insert( colour_stack, rgba )

		elseif ( p1 == "font" or p1 == "face" ) then

			table.insert( font_stack, tostring( p2 ) )

		end

	end
end

--[[---------------------------------------------------------
	Name: CheckTextOrTag(p)
	Desc: This function places data in the "blocks" table
		  depending of if p is a tag, or some text
	Usage: ** INTERNAL ** Do not use!
-----------------------------------------------------------]]
local function CheckTextOrTag( p )
	if ( p == "" ) then return end
	if ( p == nil ) then return end

	if ( string.sub( p, 1, 1 ) == "<" ) then
		string.gsub( p, "<([/%a]*)=?([^>]*)", ExtractParams )
	else

		local text_block = {}
		text_block.text = p
		text_block.colour = colour_stack[ #colour_stack ]
		text_block.font = font_stack[ #font_stack ]
		table.insert( blocks, text_block )

	end
end

--[[---------------------------------------------------------
	Name: ProcessMatches(p1,p2,p3)
	Desc: CheckTextOrTag for 3 parameters. Called by string.gsub
	Usage: ** INTERNAL ** Do not use!
-----------------------------------------------------------]]
local function ProcessMatches( p1, p2, p3 )
	if ( p1 ) then CheckTextOrTag( p1 ) end
	if ( p2 ) then CheckTextOrTag( p2 ) end
	if ( p3 ) then CheckTextOrTag( p3 ) end
end

--[[---------------------------------------------------------
	Name: MarkupObject:GetWidth()
	Desc: Returns the width of a markup block
	Usage: ml:GetWidth()
-----------------------------------------------------------]]
function MarkupObject:GetWidth()
	return self.totalWidth
end

--[[---------------------------------------------------------
	Name: MarkupObject:GetMaxWidth()
	Desc: Returns the maximum width of a markup block
	Usage: ml:GetMaxWidth()
-----------------------------------------------------------]]
function MarkupObject:GetMaxWidth()
	return self.maxWidth or self.totalWidth
end

--[[---------------------------------------------------------
	Name: MarkupObject:GetHeight()
	Desc: Returns the height of a markup block
	Usage: ml:GetHeight()
-----------------------------------------------------------]]
function MarkupObject:GetHeight()
	return self.totalHeight
end

function MarkupObject:Size()
	return self.totalWidth, self.totalHeight
end

--[[---------------------------------------------------------
	Name: MarkupObject:Draw(xOffset, yOffset, halign, valign, alphaoverride)
	Desc: Draw the markup text to the screen as position xOffset, yOffset.
		  Halign and Valign can be used to align the text relative to its offset.
		  Alphaoverride can be used to override the alpha value of the text-colour.
		  textAlign can be used to align the actual text inside of its bounds.
	Usage: MarkupObject:Draw(100, 100)
-----------------------------------------------------------]]
function MarkupObject:Draw( xOffset, yOffset, halign, valign, alphaoverride, textAlign )
	for i, blk in ipairs( self.blocks ) do
		local y = yOffset + ( blk.height - blk.thisY ) + blk.offset.y
		local x = xOffset

		if ( halign == TEXT_ALIGN_CENTER ) then		x = x - ( self.totalWidth / 2 )
		elseif ( halign == TEXT_ALIGN_RIGHT ) then	x = x - self.totalWidth
		end

		x = x + blk.offset.x

		if ( valign == TEXT_ALIGN_CENTER ) then		y = y - ( self.totalHeight / 2 )
		elseif ( valign == TEXT_ALIGN_BOTTOM ) then	y = y - self.totalHeight
		end

		local alpha = blk.colour.a
		if ( alphaoverride ) then alpha = alphaoverride end

		surface.SetFont( blk.font )
		surface.SetTextColor( blk.colour.r, blk.colour.g, blk.colour.b, alpha )

		surface.SetTextPos( x, y )
		if ( textAlign ~= TEXT_ALIGN_LEFT and self.maxWidth ) then
			local lineWidth = self.lineWidths[ blk.offset.y ]
			if ( lineWidth ) then
				if ( textAlign == TEXT_ALIGN_CENTER ) then
					surface.SetTextPos( x + ( ( self.maxWidth - lineWidth ) / 2 ), y )
				elseif ( textAlign == TEXT_ALIGN_RIGHT ) then
					surface.SetTextPos( x + ( self.maxWidth - lineWidth ), y )
				end
			end
		end

		surface.DrawText( blk.text )
	end
end

--[[---------------------------------------------------------
	Name: Escape(str)
	Desc: Converts a string to its escaped, markup-safe equivalent
	Usage: markup.Escape("<font=Default>The font will remain unchanged & these < > & symbols will also appear normally</font>")
-----------------------------------------------------------]]
local escapeEntities, unescapeEntities = {
	["&"] = "&amp;",
	["<"] = "&lt;",
	[">"] = "&gt;"
}, {
	["&amp;"] = "&",
	["&lt;"] = "<",
	["&gt;"] = ">"
}
function Escape( str )
	return ( string.gsub( tostring( str ), "[&<>]", escapeEntities ) )
end

--[[---------------------------------------------------------
	Name: Parse(ml, maxwidth)
	Desc: Parses the pseudo-html markup language, and creates a
		  MarkupObject, which can be used to the draw the
		  text to the screen. Valid tags are: font and colour.
		  \n and \t are also available to move to the next line,
		  or insert a tab character.
		  Maxwidth can be used to make the text wrap to a specific
		  width and allows for text alignment (e.g. centering) inside
		  the bounds.
	Usage: markup.Parse("<font=Default>changed font</font>\n<colour=255,0,255,255>changed colour</colour>")
-----------------------------------------------------------]]
function Parse( ml, maxwidth )

	ml = utf8.force( ml ) -- Ensure we have valid UTF-8 data

	colour_stack = { Color( 255, 255, 255 ) }
	font_stack = { "DermaDefault" }
	blocks = {}

	if ( !string.find( ml, "<" ) ) then
		ml = ml .. "<nop>"
	end

	string.gsub( ml, "([^<>]*)(<[^>]+.)([^<>]*)", ProcessMatches )

	local xOffset = 0
	local yOffset = 0
	local xSize = 0
	local xMax = 0
	local thisMaxY = 0
	local new_block_list = {}
	local ymaxes = {}
	local lineWidths = {}

	local lineHeight = 0
	for i, blk in ipairs( blocks ) do

		surface.SetFont( blk.font )

		blk.text = string.gsub( blk.text, "(&.-;)", unescapeEntities )

		local thisY = 0
		local curString = ""
		for j, c in utf8.codes( blk.text ) do

			local ch = utf8.char( c )

			if ( ch == "\n" ) then

				if ( thisY == 0 ) then
					thisY = lineHeight
					thisMaxY = lineHeight
				else
					lineHeight = thisY
				end

				if ( string.len( curString ) > 0 ) then
					local x1 = surface.GetTextSize( curString )

					local new_block = {
						text = curString,
						font = blk.font,
						colour = blk.colour,
						thisY = thisY,
						thisX = x1,
						offset = {
							x = xOffset,
							y = yOffset
						}
					}
					table.insert( new_block_list, new_block )
					if ( xOffset + x1 > xMax ) then
						xMax = xOffset + x1
					end
				end

				xOffset = 0
				xSize = 0
				yOffset = yOffset + thisMaxY
				thisY = 0
				curString = ""
				thisMaxY = 0

			elseif ( ch == "\t" ) then

				if ( string.len( curString ) > 0 ) then
					local x1 = surface.GetTextSize( curString )

					local new_block = {
						text = curString,
						font = blk.font,
						colour = blk.colour,
						thisY = thisY,
						thisX = x1,
						offset = {
							x = xOffset,
							y = yOffset
						}
					}
					table.insert( new_block_list, new_block )
					if ( xOffset + x1 > xMax ) then
						xMax = xOffset + x1
					end
				end

				curString = ""

				local xOldSize = xSize
				xSize = 0
				local xOldOffset = xOffset
				xOffset = math.ceil( ( xOffset + xOldSize ) / 50 ) * 50

				if ( xOffset == xOldOffset ) then
					xOffset = xOffset + 50

					if ( maxwidth and xOffset > maxwidth ) then
						-- Needs a new line
						if ( thisY == 0 ) then
							thisY = lineHeight
							thisMaxY = lineHeight
						else
							lineHeight = thisY
						end
						xOffset = 0
						yOffset = yOffset + thisMaxY
						thisY = 0
						thisMaxY = 0
					end
				end
			else
				local x, y = surface.GetTextSize( ch )

				if ( x == nil ) then return end

				if ( maxwidth and maxwidth > x ) then
					if ( xOffset + xSize + x >= maxwidth ) then

						-- need to: find the previous space in the curString
						--          if we can't find one, take off the last character
						--          and insert as a new block, incrementing the y etc

						local lastSpacePos = string.len( curString )
						for k = 1,string.len( curString ) do
							local chspace = string.sub( curString, k, k )
							if ( chspace == " " ) then
								lastSpacePos = k
							end
						end

						local previous_block = new_block_list[ #new_block_list ]
						local wrap = lastSpacePos == string.len( curString ) && lastSpacePos > 0
						if ( previous_block and previous_block.text:match(" $") and wrap and surface.GetTextSize( blk.text ) < maxwidth ) then
							-- If the block was preceded by a space, wrap the block onto the next line first, as we can probably fit it there
							local trimmed, trimCharNum = previous_block.text:gsub(" +$", "")
							if ( trimCharNum > 0 ) then
								previous_block.text = trimmed
								previous_block.thisX = surface.GetTextSize( previous_block.text )
							end
						else
							if ( wrap ) then
								-- If the block takes up multiple lines (and has no spaces), split it up
								local sequenceStartPos = utf8.offset( curString, 0, lastSpacePos )
								ch = string.match( curString, utf8.charpattern, sequenceStartPos ) .. ch
								j = utf8.offset( curString, 1, sequenceStartPos )
								curString = string.sub( curString, 1, sequenceStartPos - 1 )
							else
								-- Otherwise, strip the trailing space and start a new line
								ch = string.sub( curString, lastSpacePos + 1 ) .. ch
								j = lastSpacePos + 1
								curString = string.sub( curString, 1, math.max( lastSpacePos - 1, 0 ) )
							end

							local m = 1
							while string.sub( ch, m, m ) == " " do
								m = m + 1
							end
							ch = string.sub( ch, m )

							local x1,y1 = surface.GetTextSize( curString )

							if ( y1 > thisMaxY ) then
								thisMaxY = y1
								ymaxes[ yOffset ] = thisMaxY
								lineHeight = y1
							end

							local new_block = {
								text = curString,
								font = blk.font,
								colour = blk.colour,
								thisY = thisY,
								thisX = x1,
								offset = {
									x = xOffset,
									y = yOffset
								}
							}
							table.insert( new_block_list, new_block )

							if ( xOffset + x1 > xMax ) then
								xMax = xOffset + x1
							end

							curString = ""
						end

						xOffset = 0
						xSize = 0
						x, y = surface.GetTextSize( ch )
						yOffset = yOffset + thisMaxY
						thisY = 0
						thisMaxY = 0
					end
				end

				curString = curString .. ch

				thisY = y
				xSize = xSize + x

				if ( y > thisMaxY ) then
					thisMaxY = y
					ymaxes[ yOffset ] = thisMaxY
					lineHeight = y
				end
			end
		end

		if ( string.len( curString ) > 0 ) then

			local x1 = surface.GetTextSize( curString )

			local new_block = {
				text = curString,
				font = blk.font,
				colour = blk.colour,
				thisY = thisY,
				thisX = x1,
				offset = {
					x = xOffset,
					y = yOffset
				}
			}
			table.insert( new_block_list, new_block )

			lineHeight = thisY

			if ( xOffset + x1 > xMax ) then
				xMax = xOffset + x1
			end
			xOffset = xOffset + x1
		end
		xSize = 0
	end

	local totalHeight = 0
	for i, blk in ipairs( new_block_list ) do
		blk.height = ymaxes[ blk.offset.y ]

		if ( blk.offset.y + blk.height > totalHeight ) then
			totalHeight = blk.offset.y + blk.height
		end

		lineWidths[ blk.offset.y ] = math.max( lineWidths[ blk.offset.y ] or 0, blk.offset.x + blk.thisX )
	end

	return setmetatable( {
		totalHeight = totalHeight,
		totalWidth = xMax,
		maxWidth = maxwidth,
		lineWidths = lineWidths,
		blocks = new_block_list
	}, MarkupObject )
end

return markup]=])
A("addons/gms_bkeypads/lua/","bkeypads/lib/md5.lua",[=[
local md5 = {
  _VERSION     = "md5.lua 1.1.0",
  _DESCRIPTION = "MD5 computation in Lua (5.1-3, LuaJIT)",
  _URL         = "https://github.com/kikito/md5.lua",
  _LICENSE     = [[
    MIT LICENSE

    Copyright (c) 2013 Enrique García Cota + Adam Baldwin + hanzao + Equi 4 Software

    Permission is hereby granted, free of charge, to any person obtaining a
    copy of this software and associated documentation files (the
    "Software"), to deal in the Software without restriction, including
    without limitation the rights to use, copy, modify, merge, publish,
    distribute, sublicense, and/or sell copies of the Software, and to
    permit persons to whom the Software is furnished to do so, subject to
    the following conditions:

    The above copyright notice and this permission notice shall be included
    in all copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS
    OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
    MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
    IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY
    CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
    TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE
    SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
  ]]
}

-- bit lib implementions

local char, byte, format, rep, sub =
  string.char, string.byte, string.format, string.rep, string.sub
local bit_or, bit_and, bit_not, bit_xor, bit_rshift, bit_lshift = bit.bor, bit.band, bit.bnot, bit.bxor, bit.rshift, bit.lshift

-- convert little-endian 32-bit int to a 4-char string
local function lei2str(i)
  local f=function (s) return char( bit_and( bit_rshift(i, s), 255)) end
  return f(0)..f(8)..f(16)..f(24)
end

-- convert raw string to big-endian int
local function str2bei(s)
  local v=0
  for i=1, #s do
    v = v * 256 + byte(s, i)
  end
  return v
end

-- convert raw string to little-endian int
local function str2lei(s)
  local v=0
  for i = #s,1,-1 do
    v = v*256 + byte(s, i)
  end
  return v
end

-- cut up a string in little-endian ints of given size
local function cut_le_str(s,...)
  local o, r = 1, {}
  local args = {...}
  for i=1, #args do
    table.insert(r, str2lei(sub(s, o, o + args[i] - 1)))
    o = o + args[i]
  end
  return r
end

local swap = function (w) return str2bei(lei2str(w)) end

-- An MD5 mplementation in Lua, requires bitlib (hacked to use LuaBit from above, ugh)
-- 10/02/2001 jcw@equi4.com

local CONSTS = {
  0xd76aa478, 0xe8c7b756, 0x242070db, 0xc1bdceee,
  0xf57c0faf, 0x4787c62a, 0xa8304613, 0xfd469501,
  0x698098d8, 0x8b44f7af, 0xffff5bb1, 0x895cd7be,
  0x6b901122, 0xfd987193, 0xa679438e, 0x49b40821,
  0xf61e2562, 0xc040b340, 0x265e5a51, 0xe9b6c7aa,
  0xd62f105d, 0x02441453, 0xd8a1e681, 0xe7d3fbc8,
  0x21e1cde6, 0xc33707d6, 0xf4d50d87, 0x455a14ed,
  0xa9e3e905, 0xfcefa3f8, 0x676f02d9, 0x8d2a4c8a,
  0xfffa3942, 0x8771f681, 0x6d9d6122, 0xfde5380c,
  0xa4beea44, 0x4bdecfa9, 0xf6bb4b60, 0xbebfbc70,
  0x289b7ec6, 0xeaa127fa, 0xd4ef3085, 0x04881d05,
  0xd9d4d039, 0xe6db99e5, 0x1fa27cf8, 0xc4ac5665,
  0xf4292244, 0x432aff97, 0xab9423a7, 0xfc93a039,
  0x655b59c3, 0x8f0ccc92, 0xffeff47d, 0x85845dd1,
  0x6fa87e4f, 0xfe2ce6e0, 0xa3014314, 0x4e0811a1,
  0xf7537e82, 0xbd3af235, 0x2ad7d2bb, 0xeb86d391,
  0x67452301, 0xefcdab89, 0x98badcfe, 0x10325476
}

local f=function (x,y,z) return bit_or(bit_and(x,y),bit_and(-x-1,z)) end
local g=function (x,y,z) return bit_or(bit_and(x,z),bit_and(y,-z-1)) end
local h=function (x,y,z) return bit_xor(x,bit_xor(y,z)) end
local i=function (x,y,z) return bit_xor(y,bit_or(x,-z-1)) end
local z=function (ff,a,b,c,d,x,s,ac)
  a=bit_and(a+ff(b,c,d)+x+ac,0xFFFFFFFF)
  -- be *very* careful that left shift does not cause rounding!
  return bit_or(bit_lshift(bit_and(a,bit_rshift(0xFFFFFFFF,s)),s),bit_rshift(a,32-s))+b
end

local function transform(A,B,C,D,X)
  local a,b,c,d=A,B,C,D
  local t=CONSTS

  a=z(f,a,b,c,d,X[ 0], 7,t[ 1])
  d=z(f,d,a,b,c,X[ 1],12,t[ 2])
  c=z(f,c,d,a,b,X[ 2],17,t[ 3])
  b=z(f,b,c,d,a,X[ 3],22,t[ 4])
  a=z(f,a,b,c,d,X[ 4], 7,t[ 5])
  d=z(f,d,a,b,c,X[ 5],12,t[ 6])
  c=z(f,c,d,a,b,X[ 6],17,t[ 7])
  b=z(f,b,c,d,a,X[ 7],22,t[ 8])
  a=z(f,a,b,c,d,X[ 8], 7,t[ 9])
  d=z(f,d,a,b,c,X[ 9],12,t[10])
  c=z(f,c,d,a,b,X[10],17,t[11])
  b=z(f,b,c,d,a,X[11],22,t[12])
  a=z(f,a,b,c,d,X[12], 7,t[13])
  d=z(f,d,a,b,c,X[13],12,t[14])
  c=z(f,c,d,a,b,X[14],17,t[15])
  b=z(f,b,c,d,a,X[15],22,t[16])

  a=z(g,a,b,c,d,X[ 1], 5,t[17])
  d=z(g,d,a,b,c,X[ 6], 9,t[18])
  c=z(g,c,d,a,b,X[11],14,t[19])
  b=z(g,b,c,d,a,X[ 0],20,t[20])
  a=z(g,a,b,c,d,X[ 5], 5,t[21])
  d=z(g,d,a,b,c,X[10], 9,t[22])
  c=z(g,c,d,a,b,X[15],14,t[23])
  b=z(g,b,c,d,a,X[ 4],20,t[24])
  a=z(g,a,b,c,d,X[ 9], 5,t[25])
  d=z(g,d,a,b,c,X[14], 9,t[26])
  c=z(g,c,d,a,b,X[ 3],14,t[27])
  b=z(g,b,c,d,a,X[ 8],20,t[28])
  a=z(g,a,b,c,d,X[13], 5,t[29])
  d=z(g,d,a,b,c,X[ 2], 9,t[30])
  c=z(g,c,d,a,b,X[ 7],14,t[31])
  b=z(g,b,c,d,a,X[12],20,t[32])

  a=z(h,a,b,c,d,X[ 5], 4,t[33])
  d=z(h,d,a,b,c,X[ 8],11,t[34])
  c=z(h,c,d,a,b,X[11],16,t[35])
  b=z(h,b,c,d,a,X[14],23,t[36])
  a=z(h,a,b,c,d,X[ 1], 4,t[37])
  d=z(h,d,a,b,c,X[ 4],11,t[38])
  c=z(h,c,d,a,b,X[ 7],16,t[39])
  b=z(h,b,c,d,a,X[10],23,t[40])
  a=z(h,a,b,c,d,X[13], 4,t[41])
  d=z(h,d,a,b,c,X[ 0],11,t[42])
  c=z(h,c,d,a,b,X[ 3],16,t[43])
  b=z(h,b,c,d,a,X[ 6],23,t[44])
  a=z(h,a,b,c,d,X[ 9], 4,t[45])
  d=z(h,d,a,b,c,X[12],11,t[46])
  c=z(h,c,d,a,b,X[15],16,t[47])
  b=z(h,b,c,d,a,X[ 2],23,t[48])

  a=z(i,a,b,c,d,X[ 0], 6,t[49])
  d=z(i,d,a,b,c,X[ 7],10,t[50])
  c=z(i,c,d,a,b,X[14],15,t[51])
  b=z(i,b,c,d,a,X[ 5],21,t[52])
  a=z(i,a,b,c,d,X[12], 6,t[53])
  d=z(i,d,a,b,c,X[ 3],10,t[54])
  c=z(i,c,d,a,b,X[10],15,t[55])
  b=z(i,b,c,d,a,X[ 1],21,t[56])
  a=z(i,a,b,c,d,X[ 8], 6,t[57])
  d=z(i,d,a,b,c,X[15],10,t[58])
  c=z(i,c,d,a,b,X[ 6],15,t[59])
  b=z(i,b,c,d,a,X[13],21,t[60])
  a=z(i,a,b,c,d,X[ 4], 6,t[61])
  d=z(i,d,a,b,c,X[11],10,t[62])
  c=z(i,c,d,a,b,X[ 2],15,t[63])
  b=z(i,b,c,d,a,X[ 9],21,t[64])

  return bit_and(A+a,0xFFFFFFFF),bit_and(B+b,0xFFFFFFFF),
         bit_and(C+c,0xFFFFFFFF),bit_and(D+d,0xFFFFFFFF)
end

----------------------------------------------------------------

local function md5_update(self, s)
  self.pos = self.pos + #s
  s = self.buf .. s
  for ii = 1, #s - 63, 64 do
    local X = cut_le_str(sub(s,ii,ii+63),4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4)
    assert(#X == 16)
    X[0] = table.remove(X,1) -- zero based!
    self.a,self.b,self.c,self.d = transform(self.a,self.b,self.c,self.d,X)
  end
  self.buf = sub(s, math.floor(#s/64)*64 + 1, #s)
  return self
end

local function md5_finish(self)
  local msgLen = self.pos
  local padLen = 56 - msgLen % 64

  if msgLen % 64 > 56 then padLen = padLen + 64 end

  if padLen == 0 then padLen = 64 end

  local s = char(128) .. rep(char(0),padLen-1) .. lei2str(bit_and(8*msgLen, 0xFFFFFFFF)) .. lei2str(math.floor(msgLen/0x20000000))
  md5_update(self, s)

  assert(self.pos % 64 == 0)
  return lei2str(self.a) .. lei2str(self.b) .. lei2str(self.c) .. lei2str(self.d)
end

----------------------------------------------------------------

function md5.new()
  return { a = CONSTS[65], b = CONSTS[66], c = CONSTS[67], d = CONSTS[68],
           pos = 0,
           buf = '',
           update = md5_update,
           finish = md5_finish }
end

function md5.tohex(s)
  return format("%08x%08x%08x%08x", str2bei(sub(s, 1, 4)), str2bei(sub(s, 5, 8)), str2bei(sub(s, 9, 12)), str2bei(sub(s, 13, 16)))
end

function md5.sum(s)
  return md5.new():update(s):finish()
end

function md5.sumhexa(s)
  return md5.tohex(md5.sum(s))
end

return md5]=])
A("addons/gms_bkeypads/lua/","bkeypads/sh_access_logs.lua",[=[
local L = bKeypads.L

bKeypads.AccessLogs = {}
bKeypads.AccessLogs.Keypads = {}

if CLIENT then
	local accessLogsCallbacks = {}
	local callbackId = 0
	function bKeypads.AccessLogs:GetPage(keypad, fromIndex, callback)
		accessLogsCallbacks[keypad] = callback
		callbackId = callbackId + 1

		net.Start("bKeypads.AccessLogs.GetPage")
			net.WriteEntity(keypad)
			if fromIndex == -1 then
				net.WriteBool(true)
			else
				net.WriteBool(false)
				net.WriteUInt(fromIndex, 16)
			end
			net.WriteUInt(callbackId, 16)
		net.SendToServer()
	end

	net.Receive("bKeypads.AccessLogs.GetPage", function()
		local keypad = net.ReadEntity()
		local _callbackId = net.ReadUInt(16)
		if callbackId ~= _callbackId or not IsValid(keypad) or not accessLogsCallbacks[keypad] then return end

		local totalLogs = net.ReadUInt(32)

		local accessLogs = {}
		while (net.ReadBool()) do
			table.insert(accessLogs, {
				index = net.ReadUInt(32),
				ply = net.ReadString(),
				authMode = net.ReadUInt(2),
				granted = net.ReadBool(),
				charge = net.ReadUInt(32),
				time = net.ReadUInt(32),
				hacked = net.ReadBool()
			})
		end

		accessLogsCallbacks[keypad](totalLogs, accessLogs)
		accessLogsCallbacks[keypad] = nil
	end)
end

if CLIENT then
	local function PaginationPerformLayout(self, w, h)
		self.Left:CenterHorizontal(0.4)
		self.Page:CenterHorizontal(0.5)
		self.Right:CenterHorizontal(0.6)

		self.Left:CenterVertical()
		self.Page:CenterVertical()
		self.Right:CenterVertical()
	end

	local function PageAllowInput(self, c)
		return not c:match("%d")
	end

	local function PageOnChange(self)
		local UI = self:GetParent():GetParent()
		local val = tonumber(self:GetValue())
		if self.Value == -1 then
			bKeypads.AccessLogs:GetPage(UI.Keypad, -1, UI.ReceiveData)
		else
			local index = self.MaxIndex - (val - 1) * 30
			if val and val > 0 and index > 0 and index < (2^32)-1 then
				if self:GetText() ~= tostring(val) then self:SetText(val) end
				self.Value = val
				self:SetText(val)

				self:GetParent().Left:SetDisabled(val <= 1)
				self:GetParent().Right:SetDisabled(index - 30 <= 1)

				UI.List:Clear()
				UI.List:AddLine(L"LoadingEllipsis")
				bKeypads.AccessLogs:GetPage(UI.Keypad, index, UI.ReceiveData)
			else
				self:SetText(self.Value)
			end
		end
	end

	local function PrevPage(self)
		self:GetParent().Page:SetText(self:GetParent().Page.Value - 1)
		PageOnChange(self:GetParent().Page)
	end

	local function NextPage(self)
		self:GetParent().Page:SetText(self:GetParent().Page.Value + 1)
		PageOnChange(self:GetParent().Page)
	end

	local function ListOnRowSelected(self, index, line)
		if line.SteamID64 then
			surface.PlaySound("garrysmod/ui_return.wav")

			local menu = DermaMenu()

			local name, sid64, sid32 = line.plyName, line.SteamID64, util.SteamIDFrom64(line.SteamID64)

			line.DMenuNameOption = menu:AddOption(name, function(self)
				SetClipboardText(self.UpdatedName or (IsValid(line) and line.plyName or name))
				surface.PlaySound("garrysmod/content_downloaded.wav")
				notification.AddLegacy(L"CopiedExclamation", NOTIFY_GENERIC, 2)
			end)
			line.DMenuNameOption:SetIcon("icon16/box.png")
			line.DMenuNameOption.m_Image.AvatarImage = vgui.Create("AvatarImage", line.DMenuNameOption.m_Image)
			line.DMenuNameOption.m_Image.AvatarImage:Dock(FILL)
			line.DMenuNameOption.m_Image.AvatarImage:SetSteamID(sid64, 32)

			menu:AddOption(sid32, function()
				SetClipboardText(sid32)
				surface.PlaySound("garrysmod/content_downloaded.wav")
				notification.AddLegacy(L"CopiedExclamation", NOTIFY_GENERIC, 2)
			end):SetIcon("icon16/user.png")

			menu:AddOption(sid64, function()
				SetClipboardText(sid64)
				surface.PlaySound("garrysmod/content_downloaded.wav")
				notification.AddLegacy(L"CopiedExclamation", NOTIFY_GENERIC, 2)
			end):SetIcon("icon16/user_gray.png")

			menu:Open()
		end
	end

	function bKeypads.AccessLogs:OpenUI(keypad, animate, UI, wep)
		local AuthModeStrs = {
			[bKeypads.AUTH_MODE.PIN] = L"PIN",
			[bKeypads.AUTH_MODE.FACEID] = L"FaceID",
			[bKeypads.AUTH_MODE.KEYCARD] = L"Keycard"
		}

		if not UI then
			UI = UI or vgui.Create("DFrame")
			--UI:SetSkin("bKeypads_Dark")
			UI:SetTitle(L"KeypadAccessLogs")
			UI:SetIcon("icon16/calculator.png")
			UI:SetSize(450, 500)
			UI:MakePopup()
			if wep then
				UI.OnClose = function()
					if IsValid(wep) and LocalPlayer():GetActiveWeapon() == wep then
						net.Start("bKeypads.AccessLogs.Closed")
							net.WriteEntity(keypad)
						net.SendToServer()
					end
				end
			end

			if animate then
				UI:SetPos((ScrW() - UI:GetWide()) / 2, ScrH())

				local y = (ScrH() + UI:GetTall()) / 2
				UI:NewAnimation(1, 0, .5).Think = function(_, pnl, f)
					local f = bKeypads.ease.OutBack(f)

					local x = pnl:GetPos()
					pnl:SetPos(x, ScrH() - (y * f))

					pnl:SetAlpha(f * 255)
				end
			else
				UI:Center()
			end
		end
		UI.Keypad = keypad

		UI.List = vgui.Create("DListView", UI)
		UI.List:SetMultiSelect(false)
		UI.List:Dock(FILL)
		UI.List:AddColumn(L"When")
		UI.List:AddColumn(L"Mode")
		UI.List:AddColumn(L"Who")
		UI.List:AddColumn(L"Access")
		if bKeypads.Economy:HasCashSystem() then UI.List:AddColumn(L"Charge") end
		UI.List:AddLine(L"LoadingEllipsis")
		UI.List.OnRowSelected = ListOnRowSelected

		UI.Pagination = vgui.Create("DPanel", UI)
		UI.Pagination:Dock(TOP)
		UI.Pagination:DockPadding(10, 10, 10, 10)
		UI.Pagination:SetTall(25 + 20)
		UI.Pagination.PerformLayout = PaginationPerformLayout
		UI.Pagination.Paint = nil

		UI.Pagination.Left = vgui.Create("DButton", UI.Pagination)
		UI.Pagination.Left:SetText("<")
		UI.Pagination.Left:SetSize(25, 25)
		UI.Pagination.Left:SetDisabled(true)
		UI.Pagination.Left.DoClick = PrevPage

		UI.Pagination.Page = vgui.Create("DTextEntry", UI.Pagination)
		UI.Pagination.Page:SetText("1")
		UI.Pagination.Page:SetSize(50, 25)
		UI.Pagination.Page:SetDisabled(true)
		UI.Pagination.Page.Value = -1
		UI.Pagination.Page.AllowInput = PageAllowInput
		UI.Pagination.Page.OnEnter = PageOnChange
		UI.Pagination.Page.OnFocusChanged = function(self, focused) if not focused and self:GetText() ~= tostring(self.Value) then PageOnChange(self) end end

		UI.Pagination.Right = vgui.Create("DButton", UI.Pagination)
		UI.Pagination.Right:SetText(">")
		UI.Pagination.Right:SetSize(25, 25)
		UI.Pagination.Right:SetDisabled(true)
		UI.Pagination.Right.DoClick = NextPage

		UI.ReceiveData = function(totalLogs, accessLogs)
			if UI.Pagination.Page.Value == -1 then
				UI.Pagination.Page.Value = 1
				if totalLogs > 30 then
					UI.Pagination.Right:SetDisabled(false)
				end
			end
			UI.Pagination.Page.MaxIndex = totalLogs
			UI.Pagination.Page:SetDisabled(false)

			UI.List:Clear()
			if #accessLogs > 0 then
				for _, log in ipairs(accessLogs) do
					local plyName, steamWorksRequest
					if log.ply ~= "" and log.ply:match("^7656119%d+$") then
						plyName = util.SteamIDFrom64(log.ply)
						local ply = bKeypads.player.GetBySteamID64(log.ply)
						if IsValid(ply) then
							plyName = ply:Nick()
						else
							local steamName = steamworks.GetPlayerName(log.ply)
							if #steamName > 0 then
								plyName = steamName
							else
								steamWorksRequest = log.ply
							end
						end
					else
						plyName = L"Unknown"
					end

					local line = UI.List:AddLine(
						bKeypads:FormatTimeDelta(os.time(), log.time),
						AuthModeStrs[log.authMode] or L"Unknown",
						log.hacked and L"KeypadHackedAdminHidden" or plyName,
						log.granted == true and ((log.hacked or log.ply == "") and "=̨̘͎͖̈̋̋̏́̌̀͜͠=̣̖̦̗̜͌̓͌̆̊̀͋̍͜ͅ=̷̢̱̤̪̘̩̠̆̇̂̎̇͠͝=̴̡̢̟̙̲̙̠̰̟͐̊͂͊͐̍̚͢≠̛̛͎̮̜͚͕̊̽̓̂͊̽͟͜͞=͕̹̻̝̥̤͚͛̋̈̌͆̋͒" or L"Granted") or L"Denied",
						bKeypads.Economy:HasCashSystem() and (log.charge == 0 and "" or bKeypads.Economy:formatMoney(log.charge)) or nil
					)
					line.SteamID64 = log.ply ~= "" and log.ply
					line.plyName = plyName

					if steamWorksRequest then
						steamworks.RequestPlayerInfo(steamWorksRequest, function(name)
							if #name == 0 then return end
							line:SetColumnText(3, name)
							line.plyName = name
							if IsValid(line.DMenuNameOption) then
								line.DMenuNameOption:SetText(name)
								line.DMenuNameOption:InvalidateParent()
							end
						end)
					end
				end
			else
				UI.List:AddLine(L"NoData")
			end
		end

		PageOnChange(UI.Pagination.Page)
	end

	net.Receive("bKeypads.AccessLogs", function()
		bKeypads.AccessLogs:OpenUI(net.ReadEntity(), true, nil, net.ReadEntity())
	end)
end]=])
A("addons/gms_bkeypads/lua/","bkeypads/sh_context_menu.lua",[=[
bKeypads.ContextMenu = {}

local function recursiveFilterCheck(member, ent, ply)
	for _, child in ipairs(member.Members) do
		if child.Filter and child:Filter(ent, ply) and ((not child.Members or #child.Members == 0) or (recursiveFilterCheck(child, ent, ply) == true)) then
			return true
		end
	end
	return false
end

local net_ids = { incr = 0, registry = {} }
bKeypads.ContextMenu.NetReceivers = {}
if SERVER then
	function bKeypads.ContextMenu:Receive(_, ply)
		local net_id = net.ReadUInt(8)
		if bKeypads.ContextMenu.NetReceivers[net_id] then
			local ent = net.ReadEntity()
			if not bKeypads.ContextMenu.NetReceivers[net_id].Filter or bKeypads.ContextMenu.NetReceivers[net_id]:Filter(ent, ply) == true then
				bKeypads.ContextMenu.NetReceivers[net_id].Callback(bKeypads.ContextMenu.NetReceivers[net_id], ent, ply)
			end
		end
	end
end

local memberMeta = {}
memberMeta.__index = memberMeta

function memberMeta:AddMember(name, icon, filter, callback, net_receiver)
	self.Members = self.Members or {}
	return self.Members[table.insert(self.Members, setmetatable({}, memberMeta)(name, icon, filter, callback, net_receiver))]
end

if CLIENT then
	local function interpolateIcon(member, option, ent)
		if isfunction(member.MenuIcon) then
			return member:MenuIcon(option, ent)
		else
			return member.MenuIcon
		end
	end
	function memberMeta:MenuOpen(submenu, ent, tr)
		if submenu.SetIcon then
			submenu = submenu:AddSubMenu()
		end
		for _, member in ipairs(self.Members) do
			if not member.Filter or member:Filter(ent, LocalPlayer()) == true then
				if not member.Members or #member.Members == 0 then
					local option = submenu:AddOption(member.MenuLabel, function()
						member.NetworkEnt = ent
						member:Callback(ent, LocalPlayer(), tr)
					end)
					option:SetIcon(interpolateIcon(member, option, ent))
				elseif recursiveFilterCheck(member, ent, LocalPlayer()) then
					local submenu, _ = submenu:AddSubMenu(member.MenuLabel)
					_:SetIcon(interpolateIcon(member, _, ent))
					member:MenuOpen(submenu, ent, LocalPlayer(), tr)
				end
			end
		end
	end
end

function memberMeta:__call(name, icon, filter, callback, net_receiver)
	self.MenuLabel = name
	self.MenuIcon = icon
	self.Filter = filter
	self.Callback = callback

	if net_receiver then
		local net_id = net_ids.registry[name]
		if not net_id then
			net_ids.incr = net_ids.incr + 1
			net_id, net_ids.registry[name] = net_ids.incr, net_ids.incr
		end
		self.NetID = net_id
		bKeypads.ContextMenu.NetReceivers[net_id] = self
	end

	return self
end

function memberMeta:Network()
	if not self.m_bNetworking then
		self.m_bNetworking = true

		bKeypads.ContextMenu:MsgStart()
		net.WriteUInt(self.NetID, 8)
		net.WriteEntity(self.NetworkEnt)
	else
		self.m_bNetworking = nil

		bKeypads.ContextMenu:MsgEnd()
	end
end

local function mergemetatables(dest, source)
	for k, v in pairs(source) do
		if k == "__index" then continue end
		if istable(v) and istable(dest[k]) then
			table.Merge(dest[k], v)
		else
			dest[k] = v
		end
	end

	return dest
end
properties.Add("bkeypads", bKeypads.ContextMenu)

setmetatable(bKeypads.ContextMenu, mergemetatables(table.Copy(getmetatable(bKeypads.ContextMenu)), memberMeta))("Billy's Keypads", "icon16/calculator.png", function(self, ent, ply)
	return recursiveFilterCheck(self, ent, ply)
end)

bKeypads.ContextMenu:AddMember(
	"#bKeypads_OwnedBy",

	-- Icon/Text
	function(self, option, ent)
		local owner = ent:GetKeypadOwner()
		self.m_Clipboard = owner:SteamID()

		option:SetText(owner:Nick())

		option:SetIcon("icon16/user.png")
		option.m_Image.AvatarImage = vgui.Create("AvatarImage", option.m_Image)
		option.m_Image.AvatarImage:SetSteamID(owner:SteamID64(), 32)
		option.m_Image.AvatarImage:Dock(FILL)

		return "icon16/user.png"
	end,

	-- Filter
	function(self, ent, ply)
		return ent.bKeypad and IsValid(ent:GetKeypadOwner())
	end,

	-- Callback
	function(self, ent, ply)
		if self.m_Clipboard then
			SetClipboardText(self.m_Clipboard)
			surface.PlaySound("garrysmod/content_downloaded.wav")
			notification.AddLegacy(bKeypads.L"CopiedExclamation", NOTIFY_GENERIC, 2)
		end
	end
)]=])

