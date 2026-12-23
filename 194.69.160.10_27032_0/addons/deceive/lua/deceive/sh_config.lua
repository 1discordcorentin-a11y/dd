-- oink.industries
-- lua source: addons/deceive/lua/deceive/sh_config.lua

deceive.Config = {}

deceive.Config.NoDisguiseAsJobs = {
    -- Liste des métiers autorisés à utiliser un déguisement.

	"Classe-D", "Groupe D'intérêt", "Classe-D Contrebandier",
}

deceive.Config.NoDisguiseIntoJobs = {
    -- Liste des métiers dont l'apparence peut être copiée.
	"Cuisinier", "Technicien", "Assistant scientifique", "Docteur",
	"Unité de Désinfection", "Concierge", "Surveillant Stagiaire",
	"Psychologue", "Avocat", "Secrétaire",
	"Ingénierie · Chercheur junior", "Sciences sociales · Chercheur junior",
}

deceive.Config.AllowedUserGroups = {
    -- In here, put names of usergroups that players need to have in order to disguise.
    -- Leave empty to let everyone disguise.

	-- "donator", -- this is an example
}

-- Message that shows up if you try to disguise with an incorrect usergroup.
deceive.Config.DonatorOnlyMessage = "You need to donate in order to use our server's Disguise feature!"

-- The command people will have to input in the chat / console to remove their own disguise.
-- Default is "undisguise".
deceive.Config.UndisguiseCommand = "undisguise"

-- Time in seconds until a player is able to disguise again after disguising.
-- 0 will disable the cooldown.
deceive.Config.UseCooldown = 10

-- Number of times a disguise drawer can be used until it breaks.
-- 0 will make the number of uses infinite.
deceive.Config.DrawerMaxUses = 0

-- Amount of damage a disguise drawer can take before breaking.
-- 0 will make the disguise drawer unbreakable.
deceive.Config.DrawerHealth = 0

-- If true, the disguised player's job will show as the job of their target.
-- Set to false if you don't want this.
deceive.Config.FakeJob = true

-- If true, the disguised player will show as the name of their target.
-- Set to false if you don't want this.
deceive.Config.FakeName = false

-- If true, the disguised player will appear as the model of their target.
-- Set to false if you don't want this.
deceive.Config.FakeModel = true

-- If true, the disguised player's model color will appear as the model color of their target.
-- Set to false if you don't want this.
deceive.Config.FakeModelColor = true

-- If true, we will use the default shipments included with the addon.
-- Set to false if you want to have your own way of handling the shipments.
-- Feel free to change them to your liking if they suffice in this state.
deceive.Config.NoDefaultShipments = true

-- If true, a disguised player will have their disguise removed when firing a weapon.
-- Not supported for everything, if you find out disguises don't get removed when they should, please create a support ticket telling me that, with a link to the weapon you're using so I can troubleshoot.
deceive.Config.RemoveOnAttack = false

