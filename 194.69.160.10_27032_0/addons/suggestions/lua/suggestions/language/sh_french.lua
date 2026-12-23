-- oink.industries
-- lua source: addons/suggestions/lua/suggestions/language/sh_french.lua
--[[-------------------------------------------

    Suggestions - give your players a voice! 

    Licensed to 76561198111699194
	Version: 1.0.2

	By: SaturdaysHeroes & Djuk

--]]-------------------------------------------
local LANGUAGE = {}
LANGUAGE["Active"] = "Actif"
LANGUAGE["Denied"] = "Refusé"
LANGUAGE["Accepted"] = "Accepté"
LANGUAGE["Accept"] = "Accepter"
LANGUAGE["Edit"] = "Modifier"
LANGUAGE["Remove"] = "Supprimer"
LANGUAGE["Deny"] = "Refuser"
LANGUAGE["Submit"] = "Créer"
LANGUAGE["Title"] = "Titre"
LANGUAGE["Description"] = "Description"
LANGUAGE["Upvote"] = "Vote favorable"
LANGUAGE["Downvote"] = "Vote défavorable"
LANGUAGE["Attachment"] = "Pièce jointe"
LANGUAGE["Add Attachment"] = "Ajouter une pièce jointe"
LANGUAGE["By"] = "Par"
LANGUAGE["Status"] = "Statut"
LANGUAGE["New Suggestion"] = "Nouvelle suggestion"
LANGUAGE["Edit Suggestion"] = "Modifier une suggestion"
LANGUAGE["Suggestions Menu"] = "Menu des suggestions"
LANGUAGE["Welcome Message"] = "Ce serveur utilise un script de suggestions, utilisez la commande %s pour ouvrir le menu !"
LANGUAGE["Suggestion Created"] = "Votre suggestion a été créée !"
LANGUAGE["Suggestion Upvote"] = "Vous avez voté pour cette suggestion !"
LANGUAGE["Suggestion Downvote"] = "Vous avez voté contre cette suggestion !"
LANGUAGE["Suggestion Removed"] = "La suggestion demandée a été supprimée !"
LANGUAGE["Suggestion Status"] = "Le statut de cette suggestion a été changé à %s avec succès !"
LANGUAGE["Suggestion Cant"] = "Vous ne pouvez pas créer plus de suggestions !"
LANGUAGE["Suggestion Identical"] = "Une suggestion identique existe déjà !"
LANGUAGE["Suggestion Edited"] = "La suggestion a été modifiée !"
LANGUAGE["Valid URL"] = "Merci d'ajouter une URL valide !"
LANGUAGE["Cant Add Attachment"] = "Vous ne pouvez pas acheter plus de %s pièces jointes !"
LANGUAGE["Too Long"] = "Le titre ou la description est trop long !"
LANGUAGE["Too Short"] = "Le titre ou la description est trop court !"
LANGUAGE["Cooldown"] = "Vous êtes soumis à un délai, merci d'attendre quelques instants !"
LANGUAGE["Self Vote"] = "Vous ne pouvez pas émettre de vote sur votre propre suggestion !"
LANGUAGE["Inactive Suggestion"] = "Vous ne pouvez pas %s %s suggestions!"
LANGUAGE["Already Voted"] = "Vous avez déjà émis un vote pour cette suggestion !"
LANGUAGE["Already Upvoted"] = "Vous avez déjà voté pour cette suggestion !"
LANGUAGE["Already Downvoted"] = "Vous avez déjà voté contre cette suggestion !"
LANGUAGE["Empty"] = "Sélectionnez une suggestion ou envoyez-en une nouvelle."

Suggestions.Languages:Register("French", LANGUAGE)
