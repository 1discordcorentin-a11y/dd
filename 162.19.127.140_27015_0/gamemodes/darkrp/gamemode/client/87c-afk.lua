-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/87c-afk.lua



local C = KAVEN.Charte
local N = KAVEN.Net
local A = KAVEN.AFK

local function argent(n)
	return DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(n) or (string.Comma(n) .. " $")
end


local function kristaux(n)
	local K = KAVEN.Credits
	return K and K.Texte and K.Texte(n) or (n .. " Kristaux")
end

N.Recevoir("kvn.afk.chat", function(d)
	if not (chat and chat.AddText) then return end
	local nom = d.nom or ""



	if d.op == 1 then
		local minutes = math.max(1, math.floor(((A and A.Intervalle) or 900) / 60))
		local k = tonumber(d.texte) or 0
		chat.AddText(C.Turquoise, "AFK · ", C.Craie, "Tu pars en pause au Salon AFK : personne ne peut te toucher. ",
			C.Etincelle, argent(d.a or 0), C.CraieFaible, " toutes les " .. minutes .. " min"
			.. (k > 0 and (" et " .. kristaux(k) .. " par heure") or "") .. ", et ça monte plus tu restes. Tape ",
			C.Etincelle, "/afk", C.CraieFaible, " pour revenir.")
	elseif d.op == 2 then
		local gagne, k = d.a or 0, tonumber(d.texte) or 0
		if gagne > 0 then
			chat.AddText(C.Turquoise, "AFK · ", C.Craie, "Te revoilà en ville. ", C.CraieFaible, "Le Salon t'a rapporté ",
				C.Etincelle, argent(gagne), C.CraieFaible, k > 0 and (" et " .. kristaux(k) .. ".") or ".")
		else
			chat.AddText(C.Turquoise, "AFK · ", C.Craie, "Te revoilà en ville.")
		end
	elseif d.op == 3 then
		chat.AddText(C.Turquoise, "AFK · ", C.CraieFaible, "Le Salon ferme de 16 h à 22 h. Il rouvre à 22 h.")
	elseif d.op == 4 then

		if nom ~= "" then
			chat.AddText(C.Turquoise, "AFK · ", C.Etincelle, "JACKPOT ! ", C.Craie, nom, C.CraieFaible, " vient de toucher ",
				C.Etincelle, argent(d.a or 0), C.CraieFaible, " en AFK. Tape ", C.Etincelle, "/afk", C.CraieFaible, ".")
		else
			chat.AddText(C.Turquoise, "AFK · ", C.Etincelle, "JACKPOT ! ", C.Etincelle, argent(d.a or 0), C.CraieFaible,
				" viennent de tomber en AFK. Tape ", C.Etincelle, "/afk", C.CraieFaible, " avant de partir.")
		end
	elseif d.op == 5 then
		chat.AddText(C.Turquoise, "AFK · ", C.Craie, nom, C.CraieFaible, " gagne une clé de caisse ", C.Etincelle,
			d.texte or "", C.CraieFaible, " au Salon AFK.")
	elseif d.op == 6 then
		local texte = A and A.Rappels and A.Rappels[d.a or 0]
		if not texte then return end

		chat.AddText(C.Turquoise, "AFK · ", C.Craie, texte)
	end
end)

