-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/sh_config.lua
--[[
    lovelyHud – Server settings

    These apply to everyone. The HUD is customized in-game with the editor
    (chat command below or "lovelyhud_edit" in the console). Who may do that
    is set per gamemode in "Editing".

    Superadmins can change these in-game too, without this file: editor → Server tab. What they
    change there is saved in data/lovelyhud/config.json and counts over this file; "Reset server
    settings" in that tab goes back to the values here. (DefaultTheme: there, admins save the
    whole HUD for everyone instead.)

    lovelyHud only runs in DarkRP and Sandbox. In every other gamemode it stays off.
]]

LovelyHud.Config = {
    -- Master switch. false = lovelyHud is off for everyone, without uninstalling it: GMod's,
    -- DarkRP's and other addons' own HUD, chat, scoreboard and menus come back. Superadmins can
    -- still open the editor (chat command below) and turn it back on in its Server tab.
    Enabled = true,

    -- Overall size (1 = normal, 1.2 = 20% bigger)
    Scale = 1,

    -- lovelyHud's HUD boxes (name, health, armor, ammo, …) instead of GMod's and DarkRP's HUD.
    -- false = lovelyHud draws no boxes and leaves the default HUD alone, so GMod's own HUD or
    -- another HUD addon takes over. Everything else (chat, scoreboard, …) keeps working.
    Hud = true,

    -- Show job, money and salary when the server runs DarkRP
    ShowDarkRP = true,

    -- Health at which the heart starts beating (0.25 = 25%)
    LowHealth = 0.25,

    -- Ammo left in the clip at which the number changes color (0.25 = 25%)
    LowAmmo = 0.25,

    -- Replace the default weapon selection (number keys / mouse wheel) with lovelyHud's
    WeaponSelector = true,

    -- Replace the scoreboard (holding TAB) with lovelyHud's, also instead of FAdmin's on DarkRP
    Scoreboard = true,

    -- lovelyHud's admin menu (scoreboard button or "lovelyhud_admin" in the console). Works with
    -- SAM, ULX, sAdmin, Lyn and FAdmin: it runs their commands, so their permissions still apply.
    -- false = the scoreboard button opens the admin mod's own menu instead.
    AdminMenu = true,

    -- DarkRP: lovelyHud's F4 menu (jobs and shop) instead of DarkRP's. Buying and job changes
    -- still go through DarkRP. Tabs other addons add stay reachable through "Classic menu".
    F4Menu = true,

    -- DarkRP: who owns the door you look at as a card below the crosshair, and the door menu
    -- (F2, or reload with the keys) in the look of the HUD. Its buttons run DarkRP's commands.
    Doors = true,

    -- lovelyHud's chat instead of GMod's chat box. Superadmins set icons per rank and job
    -- in the editor (Chat tab).
    Chat = true,

    -- Who's talking (voice chat) in the look of the HUD, instead of GMod's green boxes and
    -- DarkRP's red speaker
    Voice = true,

    -- Kill feed at the top right in the look of the HUD, instead of GMod's death notices
    Killfeed = true,

    -- DarkRP: wanted, arrested and lockdown banners at the top and the agenda at the top left,
    -- in the look of the HUD instead of DarkRP's texts
    Banners = true,

    -- Locations: admins mark areas of the map and name them (Airport, City, …) with the toolgun
    -- they get in the editor's Locations tab. The HUD shows the area you're in.
    Locations = true,

    -- Who can customize the HUD in each gamemode:
    --   "everyone" = every player makes their own HUD (admins can also set a default)
    --   "admins"   = only admins can edit, and everyone sees the HUD they save
    -- Players who aren't allowed get no hint at all: the chat command just does nothing.
    Editing = {
        sandbox = "everyone",
        darkrp = "admins",
    },

    -- Chat command that opens the editor
    ChatCommand = "!hud",

    -- Usergroups that may save a layout as the server default
    AdminGroups = { superadmin = true, admin = true },

    -- Theme players start with until an admin saves a server default (see cl_themes.lua)
    DefaultTheme = "Lovely",
}

