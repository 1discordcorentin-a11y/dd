-- oink.industries
-- lua source: addons/ld_3descape/lua/ld_3descape/shared/sh_config.lua
-- LD 3D Escape · config · dépend ld_ui · .cursor/DESIGN.md
LD_3DEscape = LD_3DEscape or {}

LD_3DEscape.Config = {
	DeathrunWorkaround = false,

	Header = {
		Title = "LOCKDOWN",
		Subtitle = "SCP-RP",
	},

	-- Position / echelle monde
	Scale = 0.14,
	OffsetRight = -42,
	OffsetYaw = -28,
	CameraDistance = 105,
	CameraHeight = 12,

	-- Format: { "Category", "LABEL" }
	--         { "Button", "Label", "URL"|"Command"|"Lua"|"Hub"|"Chat"|"Popup"|"None", argument? }
	-- "Hub" ouvre une route de ld_hub, "Chat" affiche un message local, "None" désactive l'action.
	-- "Popup" ouvre une fenêtre avec le libellé du bouton comme titre et l'argument comme message.
	Entries = {
		{ "Category", "COMMUNAUTÉ" },
		{ "Button", "Discord", "URL", "https://discord.gg/R8zWGsd" },
		{ "Button", "Règles", "Hub", "rules" },
		{ "Button", "Boutique", "Popup", "AH ! J'ai fais du gameplay ma priorité de développement plutôt que celui de la boutique. Je ne sais pas encore si il y aura des fonctionnalités payantes, sûrement mais lorsque la qualité sera au rendez-vous. Mais si tu souhaites aider à payer le serveur ou autre ! Contactes moi sur Discord. -Raven" },
		{ "Button", "Collection Mods", "URL", "https://steamcommunity.com/sharedfiles/filedetails/?id=3809857511" },
	},
}

