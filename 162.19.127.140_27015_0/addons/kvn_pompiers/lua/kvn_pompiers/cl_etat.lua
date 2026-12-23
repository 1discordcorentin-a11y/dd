-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/cl_etat.lua








local OP = KvnPompiers.OP
local R = KvnPompiers.Recevoir

KvnPompiers.Effectif = KvnPompiers.Effectif or {}
KvnPompiers.Alertes = KvnPompiers.Alertes or {}
KvnPompiers.Radio = KvnPompiers.Radio or {}


function KvnPompiers.EnService()
	return KvnPompiers.EstPompier(LocalPlayer())
end


local ecart = 0
function KvnPompiers.Horloge() return os.time() + ecart end

R[OP.ETAT] = function(t)
	if isnumber(t.maintenant) then ecart = t.maintenant - os.time() end
	t.recu = RealTime()
	KvnPompiers.Moi = t
	hook.Run("KvnPompiers_Etat", t)
end

R[OP.EFFECTIF] = function(t)
	KvnPompiers.Effectif = t
	hook.Run("KvnPompiers_Effectif", t)
end

R[OP.PRISE] = function(t)

	table.Empty(KvnPompiers.Radio)
	hook.Run("KvnPompiers_Prise", t)
end

R[OP.PROMOTION] = function(t)
	hook.Run("KvnPompiers_Promotion", t)
end

R[OP.ALERTE] = function(t)
	t.recu = RealTime()
	t.pos = KvnPompiers.Vecteur(t.pos)
	KvnPompiers.Alertes[t.id] = t
	hook.Run("KvnPompiers_Alerte", t)
end

R[OP.FIN] = function(t)
	KvnPompiers.Alertes[t.id] = nil
	hook.Run("KvnPompiers_Fin", t)
end

R[OP.RADIO_PARLE] = function(t)
	if t.actif then
		KvnPompiers.Radio[t.e] = { nom = t.nom, depuis = RealTime() }
	else
		KvnPompiers.Radio[t.e] = nil
	end
	hook.Run("KvnPompiers_Radio", t)
end

R[OP.INDICE] = function(t)
	hook.Run("KvnPompiers_Indice", t.texte)
end


local ROUGE, CRAIE, GRIS = Color(232, 72, 60), Color(244, 247, 243), Color(190, 200, 205)
R[OP.CHAT] = function(t)
	local g = tostring(t.grade or "")

	local quoi = (t.genre == "prise" and "Prise de service " or "Fin de service ") .. (string.find(g, "^[AEIOU]") and "de l'" or "du ")
	chat.AddText(ROUGE, "[Pompiers] ", GRIS, quoi, CRAIE, g .. " " .. tostring(t.nom or ""), GRIS, ".")
end


hook.Add("InitPostEntity", "KvnPompiers_Etat", function()
	timer.Simple(3, function() KvnPompiers.Envoyer(OP.ETAT_DEMANDE, {}) end)
end)



KvnPompiers.Feux = KvnPompiers.Feux or {}
local feux = KvnPompiers.Feux
hook.Add("OnEntityCreated", "KvnPompiers_Feux", function(e)
	if IsValid(e) and e:GetClass() == "kvn_pompiers_feu" then feux[e] = true end
end)



local function parti(e)
	if feux[e] then
		feux[e] = nil
		hook.Run("KvnPompiers_FeuParti", e)
	end
end
hook.Add("EntityRemoved", "KvnPompiers_Feux", function(e, complete)
	if complete then return end
	parti(e)
end)
timer.Create("kvn_pompiers_feux_nettoyage", 2, 0, function()
	for e in pairs(feux) do
		if not IsValid(e) then parti(e) end
	end
end)

for _, e in ipairs(ents.FindByClass("kvn_pompiers_feu")) do feux[e] = true end

