-- oink.industries
-- lua source: addons/suggestions/lua/suggestions/language/sh_english.lua
--[[-------------------------------------------

    Suggestions - give your players a voice! 

    Licensed to 76561198111699194
	Version: 1.0.2

	By: SaturdaysHeroes & Djuk

--]]-------------------------------------------
local LANGUAGE = {}
LANGUAGE["Active"] = "Active"
LANGUAGE["Denied"] = "Denied"
LANGUAGE["Accepted"] = "Accepted"
LANGUAGE["Accept"] = "Accept"
LANGUAGE["Edit"] = "Edit"
LANGUAGE["Remove"] = "Remove"
LANGUAGE["Deny"] = "Deny"
LANGUAGE["Submit"] = "Submit"
LANGUAGE["Title"] = "Title"
LANGUAGE["Description"] = "Description"
LANGUAGE["Upvote"] = "Upvote"
LANGUAGE["Downvote"] = "Downvote"
LANGUAGE["Attachment"] = "Attachment"
LANGUAGE["Add Attachment"] = "Add Attachment"
LANGUAGE["By"] = "By"
LANGUAGE["Status"] = "Status"
LANGUAGE["New Suggestion"] = "New Suggestion"
LANGUAGE["Edit Suggestion"] = "Edit Suggestion"
LANGUAGE["Suggestions Menu"] = "Suggestion Menu"
LANGUAGE["Welcome Message"] = "This server is using the Suggestions script, use the %s command to open the menu!"
LANGUAGE["Suggestion Created"] = "Your suggestion has been created!"
LANGUAGE["Suggestion Upvote"] = "You have upvoted this suggestion!"
LANGUAGE["Suggestion Downvote"] = "You have downvoted this suggestion!"
LANGUAGE["Suggestion Removed"] = "The requested suggestion has been removed!"
LANGUAGE["Suggestion Status"] = "Successfully set the status of this suggestion to %s!"
LANGUAGE["Suggestion Cant"] = "You cannot create more suggestions!"
LANGUAGE["Suggestion Identical"] = "An identical suggestion already exists!"
LANGUAGE["Suggestion Edited"] = "The suggestion has been edited!"
LANGUAGE["Valid URL"] = "Please add a valid URL!"
LANGUAGE["Cant Add Attachment"] = "You can't add more than %s attachments!"
LANGUAGE["Too Long"] = "The title or description is too long!"
LANGUAGE["Too Short"] = "The title or description is too short!"
LANGUAGE["Cooldown"] = "You're on cooldown, please wait a second!"
LANGUAGE["Self Vote"] = "You can't vote on your own suggestion!"
LANGUAGE["Inactive Suggestion"] = "You can't %s %s suggestions!"
LANGUAGE["Already Voted"] = "You have already voted on this suggestion!"
LANGUAGE["Already Upvoted"] = "You have alredy upvoted this suggestion!"
LANGUAGE["Already Downvoted"] = "You have already downvoted this suggestion!"
LANGUAGE["Empty"] = "Select a suggestion or submit a new one."

Suggestions.Languages:Register("English", LANGUAGE)
