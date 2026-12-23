-- oink.industries
-- lua source: addons/kvn_urssaf/lua/kvn_urssaf/cl_titre.lua




local H
local branche = false

local function dessiner()
	local p = LocalPlayer()
	local e = p:GetEyeTrace().Entity
	if not (IsValid(e) and e:IsPlayer()) then return end
	local titre = e:GetNW2String("kvn_urssaf_titre", "")
	if titre == "" or e:GetPos():DistToSqr(p:GetPos()) > 350 * 350 then return end
	H = H or KvnUrssaf.Hud
	if not H then return end
	local s = (e:EyePos() + Vector(0, 0, 14)):ToScreen()
	if not s.visible then return end
	local texte = titre .. " de l'URSSAF"
	local l = H.Largeur(texte, "KvnUrssaf.Moyen14") + H.S(40)
	local h = H.S(28)
	local x, y = s.x - l / 2, s.y - h
	H.Boite(x, y, l, h, h / 2, H.A(H.Encre, 225), H.A(H.Or, 150), H.S(2))
	H.Disque(x + H.S(15), y + h / 2, H.S(5), H.Or)
	H.Texte(texte, "KvnUrssaf.Moyen14", x + H.S(28), y + H.S(5), H.Craie)
end

timer.Create("KvnUrssaf_Titre", 2, 0, function()
	local present = false
	for _, p in ipairs(player.GetAll()) do
		if p:GetNW2String("kvn_urssaf_titre", "") ~= "" then present = true break end
	end
	if present and not branche then hook.Add("HUDPaint", "KvnUrssaf_Titre", dessiner)
	elseif not present and branche then hook.Remove("HUDPaint", "KvnUrssaf_Titre") end
	branche = present
end)

