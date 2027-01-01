-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/tbfy_pdrobbery/languages/english.lua

PDRobberyConfig.Language = PDRobberyConfig.Language or {}
PDRobberyConfig.Language["English"] = {
    SavedDepositBoxes = "Successfully saved %s deposit boxes.",
    SavedCameras = "Successfully saved %s security cameras.",
    SavedCaches = "Successfully saved %s caches.",
    SavedDetectionSystem = "Successfully saved %s detection systems.",
    SavedSafes = "Successfully saved %s safes.",
    SavedVans = "Successfully saved %s vans.",
    SavedPoliceDropOffs = "Successfully saved %s police drop-offs.",
    SavedKeycardSystems = "Successfully saved %s keycard systems.",

    CacheWeapon = "Weapon Cache",
    DepositedMoney = "Deposited Money",
    Drill = "Drill",
    Keycard = "Keycard",
    Explosive = "Explosive",
    EMP = "EMP",

    CantPocket = "You can't put that in your pocket!",
    ExplosivesDisabled = "Placing explosives on safes has been disabled by the server owner.",
    CameraSettingsMenu = "Security Camera Options",
    CamUpDown = "Up/Down",
    CamLeftRight = "Left/Right",
    CamPan = "Pan?",
    CameraUpdateSettings = "Update Settings",
    CameraSettingsUpdated = "The security camera was successfully updated.",
    CarryingItem = "You are carrying: %s",
    ButtonToDrop = "Press %s in order to drop",

    DetectName = "DETECTOR SYSTEM",
    DetectOnline = "ONLINE",
    DetectOffline = "OFFLINE",
    DetectAlarmTrig = "ALARM TRIGGERED",
    BagOfCash = "Bag of cash",
    CCTVDetected = "Illegal Weapon",

    NotEnoughCPs = "There has to be at least %s CPs!",
    NotEnoughPlayers = "There has to be at least %s players!",
    NotEnoughBankers = "There has to be at least %s bankers!",
    AlreadyHaveKeycard = "You already have a keycard!",
    SomeoneRobbingLocation = "The alarm just went off, someone is robbing the %s",

    TurnInCache = "You received a %s from the cache.",
    TurnInItem = "You received %s for the item.",
    TurnInCachePolice = "You received %s for returning the weapon cache.",
    TurnInItemPolice = "You received %s for returning the item.",
    TurnInPlayerMoneybag = "The money inside the bag belonged to another player and its content was returned to its owner.",
    PlayerMoneybagBack = "Your deposited money was returned to you by a government official through a government drop-off station.",
    PickedUpDepositMoney = "You picked up %s from your deposit box money.",
}
