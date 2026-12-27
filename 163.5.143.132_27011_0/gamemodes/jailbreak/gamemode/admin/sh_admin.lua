-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/admin/sh_admin.lua
-- Jailbreak admin menu (!jb in the chat, or the console command jb_admin).
-- Ban / kick / ranks stay in SAM. This menu only adds the gamemode's own actions, and every action
-- needs a SAM permission (registered in sh_admin_sam.lua). Without SAM: admin / superadmin.

JailBreak.AdminConfig = {
    deathsKept = 5,          -- deaths remembered per player (memory only, cleared on map change)
    combatGap = 10,          -- seconds without damage before a new hit starts a new "combat" (Kevlar refund)
    -- Resources: only what the death really took away is refunded (inventory compared right after the death).
    -- Kept on a team kill (user rule 2026-12-15) = nothing to give back.
    -- SAM announces every command in everybody's chat: false = only the admin who ran it sees SAM's message.
    samBroadcast = false,
    -- Where "Évadé" teleports the player (outside the prison). nil = he becomes escaped where he stands.
    -- The admin command jb_admin_exitpos prints the line to paste here.
    exitPos = nil,
    logFile = "jailbreak/admin_log.txt",
    refundFile = "jailbreak/refunds.txt",
    refundsKept = 100,       -- refunds kept in memory
    eventsKept = 40,         -- lines in the stats event feed
}

-- { permission, default SAM rank, description }
JailBreak.AdminPerms = {
    { "jb_menu",       "admin",      "Ouvrir le menu admin Jailbreak" },
    -- Logs tab (gamemode/logs). User rule 2026-12-22: while playing, an admin does not read the round in progress,
    -- he has to go on duty. jb_logs_live lifts that.
    { "jb_logs",       "admin",      "Lire les logs (round en cours : seulement en service)" },
    { "jb_logs_live",  "superadmin", "Lire les logs du round en cours même en jouant" },
    { "jb_refund",     "admin",      "Rembourser une mort du round en cours" },
    { "jb_refund_old", "superadmin", "Rembourser une mort d'un round précédent" },
    { "jb_setteam",    "admin",      "Changer le rôle d'un joueur" },
    { "jb_teleport",   "admin",      "Téléporter un joueur" },
    { "jb_give",       "admin",      "Donner matériaux, outils, armes, argent, soins" },
    { "jb_round",      "superadmin", "Finir, relancer ou rallonger le round" },
    { "jb_world",      "admin",      "Réparer les obstacles, nettoyer la carte" },
    { "jb_kill",       "superadmin", "Tuer un joueur" },
    -- Staff duty mode (gamemode/moderation): !service, ESP, context menu, tickets
    { "jb_duty",       "admin",      "Prendre son service de modération (ESP, tickets)" },
    { "jb_kick",       "admin",      "Kick depuis le menu de modération" },
    { "jb_ban",        "superadmin", "Ban instantané depuis le menu de modération" },
    -- Warnings (admin/sh_admin_warns.lua). In SAM's default ranks, admin = moderator: give jb_menu + jb_warn
    -- to a moderator rank in the SAM menu if you create one.
    { "jb_warn",        "admin",      "Avertir un joueur (mineur, majeur)" },
    { "jb_warn_severe", "superadmin", "Avertir un joueur (grave)" },
    { "jb_warn_revoke", "admin",      "Annuler un avertissement" },
    { "jb_warns_self",  "user",       "Voir ses propres avertissements (!warns)" },
    -- Badges (badges/sv_badges.lua)
    { "jb_badges",      "superadmin", "Créer, modifier et supprimer les badges" },
    { "jb_badge_give",  "admin",      "Donner ou retirer un badge à un joueur" },
    -- Class titles (classes/sv_titles.lua)
    { "jb_titles",      "superadmin", "Voir, donner et retirer les titres des joueurs" },
    -- Anti-cheat (gamemode/detect)
    { "jb_detect",      "admin",      "Voir et classer les détections de l'anti-cheat" },
    { "jb_detect_cfg",  "superadmin", "Régler l'anti-cheat" },
    { "jb_grab",        "admin",      "Capturer l'écran du jeu d'un joueur" },
    -- Coins (coins/sv_coins.lua): kept for good, so superadmins only by default
    { "jb_coins",       "superadmin", "Donner ou retirer des coins, lancer un cadeau gratuit" },
    -- XP (quests/sv_quests.lua) and class levels (classes/sv_classes.lua): kept for good too
    { "jb_xp",          "superadmin", "Donner ou retirer de l'XP et des niveaux de classe" },
    -- Damage of the guns (arccw/sv_gun_damage.lua)
    { "jb_weapons",     "superadmin", "Régler les dégâts des armes" },
}

local DEFAULT_RANK = {}
for _, p in ipairs(JailBreak.AdminPerms) do DEFAULT_RANK[p[1]] = p[2] end

-- Classes every role gets at spawn: never part of a refund, never removed by it
JailBreak.AdminLoadoutClasses = {
    weapon_jb_hands = true, weapon_jb_pickaxe = true, weapon_jb_handcuffs = true, weapon_jb_taser = true,
    weapon_jb_medkit = true, -- medic class
}

function JailBreak:AdminCan(ply, perm)
    if not IsValid(ply) then return true end -- server console
    if sam and ply.HasPermission then return ply:HasPermission(perm) == true end
    if DEFAULT_RANK[perm] == "user" then return true end
    if DEFAULT_RANK[perm] == "admin" then return ply:IsAdmin() end
    return ply:IsSuperAdmin()
end

function JailBreak:AdminPermMap(ply)
    local out = {}
    for _, p in ipairs(self.AdminPerms) do out[p[1]] = self:AdminCan(ply, p[1]) end
    return out
end

-- Key used to remember a player's deaths across reconnects
function JailBreak:AdminKey(ply)
    if ply:IsBot() then return "bot" .. ply:UserID() end
    return ply:SteamID64() or ("u" .. ply:UserID())
end

