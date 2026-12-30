-- oink.industries
-- lua source: addons/ark_battle/lua/sam/modules/ark_sam_battle.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- Les commandes du staff : ouvrir, essayer avec des joueurs choisis, arrêter, voir où l'on en est, poser les points,
-- choisir le lieu. Les noms des commandes restent « battle_… » ; ce que le staff lit dit « L'Escarmouche ».

if SAM_LOADED then return end

local sam, command = sam, sam.command
-- SAM lit ses modules depuis autorun/sam.lua, AVANT autorun/sh_ark_battle_init.lua (ordre alphabétique) : ARK_BATTLE
-- n'existe pas encore ici. Le jeu est donc lu au moment de la commande, jamais au chargement. Avant le 18/12 18:15,
-- un « if not BN then return end » à cet endroit laissait le menu SAM sans aucune commande de l'Escarmouche.
local BN = setmetatable({}, { __index = function(_, k) local b = ARK_BATTLE return b and b[k] end })

command.set_category("L'Escarmouche")

local function Dire(ply, texte)
    local nom = BN.NOM or "L'Escarmouche"
    if IsValid(ply) then ply:ChatPrint("[" .. nom .. "] " .. tostring(texte)) else print("[" .. nom .. "] " .. tostring(texte)) end
end
local function Suite(ply, _, texte) Dire(ply, texte) end

-- 18/12/2026, Slayn : « Retire complètement le système d'essai, permet juste qu'on envoie une battle, c'est tout. […]
-- On n'est que 2 ». Le superadmin lance : l'interrupteur du panel ne bloque pas sa commande, un joueur suffit. Plus
-- d'essai privé, de lieu ni d'outil au menu : tout le pays neutre est l'arène, les points de retour sont dans le code.
command.new("battle_lancer"):SetPermission("ark_battle_admin", "superadmin")
    :Help("Lancer une partie : tout le pays neutre, dès un joueur")
    :OnExecute(function(ply) Suite(ply, BN.Lancer(ply, false, nil, nil, true)) end):End()

command.new("battle_arreter"):SetPermission("ark_battle_admin", "superadmin")
    :Help("Arrêter la partie : chacun retrouve sa place et sa vie, aucune récompense")
    :OnExecute(function(ply) Suite(ply, BN.Fermer("arrêt du staff")) end):End()

command.new("battle_robots"):SetPermission("ark_battle_admin", "superadmin")
    :Help("Ajouter des robots à la partie (serveur presque vide)")
    :AddArg("number", { hint = "combien", min = 1, max = 40, round = true, default = 10 })
    :OnExecute(function(ply, n) Suite(ply, BN.AjouterRobots(n)) end):End()

-- pour tester : la partie où elles servent ne verse plus aucune récompense
command.new("battle_niveau"):SetPermission("ark_battle_admin", "superadmin")
    :Help("Test : faire gagner des niveaux d'un coup, avec leurs cartes (la partie ne récompense plus)")
    :AddArg("player", { single_target = true, allow_higher_target = true })
    :AddArg("number", { hint = "niveaux", min = 1, max = 50, round = true, default = 5 })
    :OnExecute(function(ply, cibles, n) Suite(ply, BN.EssaiNiveaux(cibles and cibles[1], n)) end):End()

command.new("battle_carte"):SetPermission("ark_battle_admin", "superadmin")
    :Help("Test : donner une carte précise, identifiant ou nom (la partie ne récompense plus)")
    :AddArg("player", { single_target = true, allow_higher_target = true })
    :AddArg("text", { hint = "carte" })
    :OnExecute(function(ply, cibles, id) Suite(ply, BN.EssaiCarte(cibles and cibles[1], id)) end):End()

command.new("battle_etat"):SetPermission("ark_battle_admin", "superadmin")
    :Help("Où en est la partie")
    :OnExecute(function(ply) for _, l in ipairs(BN.Statut()) do Dire(ply, l) end end):End()

