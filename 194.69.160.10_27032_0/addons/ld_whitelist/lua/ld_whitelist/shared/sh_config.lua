-- oink.industries
-- lua source: addons/ld_whitelist/lua/ld_whitelist/shared/sh_config.lua
-- LD_Whitelist · config (seeds Lua ; runtime = SQLite sv.db)
LD_Whitelist = LD_Whitelist or {}
LD_Whitelist.PRIV = "LD_Whitelist_Admin"

LD_Whitelist.Config = {
	-- true = kick les joueurs absents de la liste
	Enabled = false,
	-- si la liste SQL est vide, ne kick personne (evite un lockout)
	AllowIfEmpty = true,
	KickMessage = "Serveur en whitelist.",
	-- STEAM_0:x:x ou SteamID64. Insertes au boot (INSERT OR IGNORE).
	SteamIDs = {
		 "STEAM_0:0:75716733",
	},
}

if CAMI and CAMI.RegisterPrivilege then
	CAMI.RegisterPrivilege({
		Name = LD_Whitelist.PRIV,
		MinAccess = "superadmin",
		Description = "Gerer la whitelist SteamID LockDown",
	})
end

