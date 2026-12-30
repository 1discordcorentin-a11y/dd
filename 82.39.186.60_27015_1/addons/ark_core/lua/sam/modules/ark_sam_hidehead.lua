-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_hidehead.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Commande SAM : cache/affiche TEMPORAIREMENT la tête (ARKHead) d'un joueur.
-- Usage animateurs (anims animales : le body change mais la tête reste visible et est
-- forcée dans plein de code de rendu). Temporaire : NWBool Ark_HideHead seulement, aucune
-- persistance BDD ; se remet naturellement a la deconnexion / au changement de map.
-- ───────────────────────────────────────────────────────────────

if SAM_LOADED then return end

local sam, command = sam, sam.command

local function arkMsg(ply, msg)
    if sam and sam.player and sam.player.send_message then
        sam.player.send_message(ply, msg)
    elseif IsValid(ply) then
        ply:ChatPrint(msg)
    end
end

command.set_category("Arkaia")

command.new("hidehead")
    :Aliases("arkhidehead", "ark_hide_head")
    :SetPermission("ark_hide_head", "admin")
    :Help("Cache/affiche temporairement la tete d'un joueur (pour les anims animales).")
    :AddArg("player", { single_target = true })
    :AddArg("dropdown", { hint = "etat", options = { "Cacher", "Afficher" } })
    :OnExecute(function(ply, targets, label)
        if not SERVER then return end
        local target = targets and targets[1]
        if not IsValid(target) then arkMsg(ply, "[ARK] Joueur invalide.") return end

        local hide = (label == "Cacher")
        target:SetNWBool("Ark_HideHead", hide)   -- replique a tous les clients, non persiste
        arkMsg(ply, "[ARK] Tete de " .. target:Nick() .. " : " .. (hide and "CACHEE" or "AFFICHEE"))
    end)
:End()

