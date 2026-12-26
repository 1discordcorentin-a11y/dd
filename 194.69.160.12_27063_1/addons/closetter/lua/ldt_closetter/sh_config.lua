-- oink.industries
-- lua source: addons/closetter/lua/ldt_closetter/sh_config.lua
LDT_Closetter = LDT_Closetter or {}
LDT_Closetter.Config = LDT_Closetter.Config or {}

LDT_Closetter.Config.Language = "fr" -- LBDH : en français. Currently there are en, fr, pl, de, tr, sp, it and ru translations available.

LDT_Closetter.Config.AdminRanks = {
    ["superadmin"] = true,
    ["developpeur"] = true,
    ["administrateur"] = true,
    ["super_admin"]    = true,
    ["admin"] = true
} -- These are the ranks that can spawn new closets. You can add more ranks if you want to.
  -- These ranks will also have access to all of the blocked bodygroups and skins.

LDT_Closetter.Config.ContextMenuRanks = {
    ["superadmin"] = true,
    ["developpeur"] = true,
    ["administrateur"] = true,
    ["super_admin"]    = true,
    ["admin"] = true
} -- These are the ranks that can open the closet from the context menu. You can add more ranks if you want to.

LDT_Closetter.Config.ContextMenuJobs = {
    ["Admin Job"] = true,
} -- These are the ranks that can open the closet from the context menu. You can add more ranks if you want to.

LDT_Closetter.Config.OpenFromContextMenuOverride = true -- If this is set to true anyone can open the closet from the context menu.

-- If this is set to true, then players can open the closetter menu using chat commands.
-- THE PERMISSIONS FOR CONTEXT MENU AND COMMANDS ARE SHARED!
LDT_Closetter.Config.EnableOpeningClosetterUsingCommand = true
LDT_Closetter.Config.OpenClosetterCommand = '!closetter'


--[[ 📌 WHITELIST SYSTEM
To whitelist only certain bodygroups or skins you need to modify your DarkRP jobs.
Here is an example of how to block bodygroups and skins for a template job:

Example:
TEAM_TEMPLATE = DarkRP.createJob("TEMPLATE JOB", {
    color = Color(20, 150, 20, 255),
    model = {
        // SOME PLAYERMODELS
    },
    description = "",
    weapons = {},
    command = "TEMPLATEJOB",
    max = 0,
    salary = GAMEMODE.Config.normalsalary,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Citizens",


    !! This is the part that you need to add to block bodygroups and skins !!
    If you don't add this part, the player will be able to change skins freely.
    skins = { 0, 1, 2 }, -- This is the list of skins that the player can use.

    If a bodygroup is not listed here or your do not add this part, the player will be able to change it freely.
    bodygroups = { -- This is the list of bodygroups that the player can use.
        ["Head"] = { 0, 3 }, -- This is the bodygroup name and the list of allowed values.
        ["Body"] = { 0, 1, 2 }, -- This is the bodygroup name and the list of allowed values.
    }
})
--]]


--[[ 📌 USERGROUP WHITELIST SYSTEM
This feature lets you restrict specific skins and bodygroups based on a player's usergroup (e.g., vip, admin).
It works alongside the default whitelist but has higher priority.

🔒 Priority Explanation:
If a skin or bodygroup is allowed in the default whitelist AND in the userGroupWhitelist,
only players in the specified usergroup(s) will be able to use it.
Other players will be restricted from using those options.

Example:
TEAM_TEMPLATE = DarkRP.createJob("TEMPLATE JOB", {
    color = Color(20, 150, 20, 255),
    model = {
        // SOME PLAYERMODELS
    },
    description = "",
    weapons = {},
    command = "TEMPLATEJOB",
    max = 0,
    salary = GAMEMODE.Config.normalsalary,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Citizens",
    
    -- This is the part that you need to add to block bodygroups and skins using usergroups!!
    userGroupWhitelist = {
        ['vip'] = { -- This is the usergroup name
            skins = { 0, 1, 2 }, -- Only VIPs can use these skins
            bodygroups = {
                ["Helmet"] = { 1, 2 } -- Only VIPs can use Helmet values 1 and 2
            }
        }
    }
})
--]]


LDT_Closetter.Config.ConvertOldClosetterLocations = {
    ["superadmin"] = true,
    ["developpeur"] = true,
    ["super_admin"] = true
} -- These are the ranks that can run the command to convert the Arizard's Bodygroupr locations to this system. You can add more ranks if you want to.

-- The chat command to convert the Arizard's Bodygroupr locations to this system is "!closetter convert locations".

LDT_Closetter.Config.CanClosetBreak = false -- If this is set to false, the closets will not break when they reach 0 health.
LDT_Closetter.Config.ClosetHealth = 100 -- This is the health of the closet.

LDT_Closetter.Config.EnableRandomize = true -- If this is set to true, the randomize button will be displayed and enabled.
LDT_Closetter.Config.EnableCloning = true -- If this is set to true, the clone from other users feature will be displayed and enabled.

LDT_Closetter.Config.AdminMenuCommand = "!admin_closetter" -- This is the chat command to open the admin menu.

-- LBDH : armoire metallique de Hour of Victory (LBDH PROPS PACK 3775318930), portes en +X comme l'ancienne.
LDT_Closetter.Config.ClosetModel = "models/hourofvictory/storage_cabinet_1.mdl" -- This is the model of the closet.
LDT_Closetter.Config.ModelIsNPC = false -- If this is set to true, the closet will be treated as an NPC and will use the base_ai entity. Which will make the model not T-Pose when the closet is spawned.
LDT_Closetter.Config.ClosetGroundOffset = 39 -- This is the offset of the closet from the ground. This is used to make the closet sit on the ground properly. Beacuse each model has different sizes, this value may need to be adjusted.
-- LBDH : les positions enregistrees (save_locations.json, outil de pose, physgun) restent celles de l'ancienne armoire
-- (controlroom_storagecloset001a, origine au centre, 39 u au-dessus du sol) : c'est l'« ancre ». L'entite place
-- le modele a partir de l'ancre (LDT_Closetter.AncreVersOrigine) : sol = ancre - 39 u, puis ce decalage local
-- du sol vers l'origine du modele. storage_cabinet_1 flotte 32,89 u au-dessus de son origine et il est decentre
-- (centre a x -12,77, y +3,24) : ce decalage le pose au sol, centre sur l'ancre. Changer de modele = changer ceci.
LDT_Closetter.Config.ClosetModelOffset = Vector(12.77, -3.24, -32.89)


-- These are the colors for every element of the UI. Feel free to change them to your liking.
-- LBDH : couleurs du serveur (fonds sombres, accent doré) à la place du bleu d'origine.
-- Les noms « Blue » sont gardés pour ne pas toucher au reste du code : Blue = l'accent.
LDT_Closetter.Config.Red = Color(214, 88, 76)
LDT_Closetter.Config.RedHover = Color(232, 104, 90)
LDT_Closetter.Config.White = Color(234, 232, 228)
LDT_Closetter.Config.Grey = Color(38, 38, 45)
LDT_Closetter.Config.GreyHover = Color(50, 50, 58)
LDT_Closetter.Config.GreySecond = Color(23, 23, 28)
LDT_Closetter.Config.GreyTrans = Color(17, 17, 21, 235)
LDT_Closetter.Config.Blue = Color(210, 160, 50)
LDT_Closetter.Config.BlueSecond = Color(228, 182, 76)
LDT_Closetter.Config.TexteSurAccent = Color(24, 21, 15) -- LBDH : texte des boutons dorés
LDT_Closetter.Config.ToolBlock = Color(0, 0, 0,220)
LDT_Closetter.Config.Black = Color(0, 0, 0)
LDT_Closetter.Config.BlackEntity = Color(0, 0, 0, 95)

-- These are the materials for every element of the UI. Feel free to change them to your liking.
LDT_Closetter.Materials = LDT_Closetter.Materials or {}
LDT_Closetter.Materials.ToolBG = Material("LDT_Closetter/display_bg_small.png", "ignorez")
LDT_Closetter.Materials.XIcon = Material("LDT_Closetter/x.png", "noclamp smooth")
LDT_Closetter.Materials.TrashCan = Material("LDT_Closetter/trash-can.png", "noclamp smooth")
