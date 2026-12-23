-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_unite.lua




if SERVER then return end

local K = KvnPolice
local OP = K.OP
OP.CODE_CHOISIR = 70
OP.CODE_OUVRIR = 220

local ouverte

K.Recevoir[OP.CODE_OUVRIR] = function(t)
	if not istable(t) then return end
	if IsValid(ouverte) then ouverte:Remove() end
	local min, max = tonumber(t.min) or 3, tonumber(t.max) or 14
	local texte = "Ton nom de code remplace ton nom au-dessus de ta tête et sur ta carte de service.\n"
		.. min .. " à " .. max .. " caractères : lettres, chiffres, espace, tiret."
	if isstring(t.raison) and t.raison ~= "" then texte = t.raison .. "\n\n" .. texte end
	ouverte = Derma_StringRequest("GIGN · Nom de code", texte, isstring(t.code) and t.code or "",
		function(code)
			K.Envoyer(OP.CODE_CHOISIR, { code = string.sub(code or "", 1, 64) })
		end, nil, "Valider", "Plus tard")
end

