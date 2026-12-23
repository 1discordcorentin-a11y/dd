-- oink.industries
-- lua source: addons/kvn_ombres/lua/kvn_ombres/sh_config.lua



KvnOmbres = KvnOmbres or {}
KvnOmbres.Config = KvnOmbres.Config or {}
local C = KvnOmbres.Config

C.Outil = "kvn_ombre"
C.Variable = "kvn_ombre"
C.Global = "kvn_ombre_niveau"


C.Classes = { prop_physics = true, prop_physics_multiplayer = true, prop_physics_override = true }









C.Niveau = 28
C.NiveauMin = 5
C.NiveauMax = 60



C.Rayon = 300
C.ParAppui = 40



C.DelaiClic = 0.15
C.DelaiGroupe = 1.5


function KvnOmbres.NiveauBorne(v)
	v = tonumber(v)
	if not v or v ~= v then return C.Niveau end
	v = math.floor(v + 0.5)
	if v < C.NiveauMin then return C.NiveauMin end
	if v > C.NiveauMax then return C.NiveauMax end
	return v
end

