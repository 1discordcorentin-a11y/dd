-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_ranger_cosmetiques.lua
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

-- Commande SAM : range les accessoires (et le familier) d'un joueur ou de tout
-- le monde. Option pour ranger aussi les armes.
--
-- RANGER = DÉSÉQUIPER VERS LE SAC. Les objets quittent les emplacements
-- d'équipement et atterrissent dans le sac du joueur. Rien n'est détruit, rien
-- n'est créé, et il peut tout ré-équiper lui-même.
--
-- Toute la mécanique vit dans `ARK_RANGEMENT.Desequiper` (ark_inventory), partagée
-- avec l'uniforme de l'académie : un seul endroit à corriger si le modèle
-- d'inventaire bouge.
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

command.new("rangercosmetiques")
    :Aliases("rangeraccessoires", "arkranger", "cosmetiques")
    :SetPermission("ark_ranger_cosmetiques", "admin")
    :Help("Desequipe les accessoires et le familier d'un joueur (ou de tout le monde) "
        .. "et les range dans son SAC. Rien n'est detruit : il peut tout remettre. "
        .. "Choisir « Accessoires + armes » range aussi le kunai et l'epee en main.")
    :AddArg("player")                     -- accepte @all, ^, un nom, une liste
    :AddArg("dropdown", { hint = "quoi", options = { "Accessoires", "Accessoires + armes" } })
    :OnExecute(function(ply, targets, choix)
        if not SERVER then return end

        if not ARK_RANGEMENT or not ARK_RANGEMENT.Desequiper then
            arkMsg(ply, "[ARK] Module de rangement indisponible.")
            return
        end

        local avecArmes = (choix == "Accessoires + armes")

        local touches, objets = 0, 0
        for _, target in ipairs(targets or {}) do
            if IsValid(target) then
                local n = ARK_RANGEMENT.Desequiper(target, {
                    cosmetiques = true,
                    armes       = avecArmes,
                })
                if n > 0 then
                    touches = touches + 1
                    objets  = objets + n
                end
            end
        end

        if touches == 0 then
            arkMsg(ply, "[ARK] Personne n'avait quoi que ce soit d'equipe.")
            return
        end

        sam.player.send_message(nil, "{A} a range " .. objets .. " objet(s) dans le sac de {V}", {
            A = ply,
            V = (touches == 1 and targets[1]) or (touches .. " joueurs"),
        })
    end)
:End()

