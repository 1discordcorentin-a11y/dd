-- oink.industries
-- lua source: addons/ld_sck/lua/ld_sck/shared/sh_config.lua
-- LD SCK Pose · config partagee
LDSck = LDSck or {}

LDSck.Config = {
	Command = "ld_sck_edit",
	-- nil = tout le monde (outil dev) ; sinon predicate joueur
	CanUse = function(ply)
		if not IsValid(ply) then return false end
		if ply.HasPermission and ply:HasPermission("LD_SCK_Edit") then return true end
		if CAMI and CAMI.PlayerHasAccess then
			return CAMI.PlayerHasAccess(ply, "LD_SCK_Edit", nil, nil, { Fallback = "superadmin" })
		end
		return ply:IsSuperAdmin()
	end,
	-- Sensibilite souris (ALT + move)
	SensTranslate = 0.04,
	SensRotate = 0.35,
	SensScale = 0.002,
	-- Longueur axes gizmo (unites source)
	AxisLenView = 8,
	AxisLenWorld = 12,
}

