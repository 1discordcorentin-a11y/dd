-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/64-recrutement-staff.lua









KAVEN.RecrutementStaff = KAVEN.RecrutementStaff or {}
local R = KAVEN.RecrutementStaff
local N = KAVEN.Net

R.Premier = 15 * 60
R.Periode = 30 * 60
R.JoueursMin = 6
R.Lien = "discord.gg/kavenrp"
R.Texte = "Kaven recrute des modérateurs. Candidature sur le Discord : "


if not (N.Messages and N.Messages["kvn.staff.recrute"]) then
	N.Declarer("kvn.staff.recrute", { champs = {} })
end

if SERVER then

	function R.Joueurs() return player.GetHumans() end


	R.Prochaine = R.Prochaine or (CurTime() + R.Premier)


	function R.Passer()
		if CurTime() < R.Prochaine or #R.Joueurs() < R.JoueursMin then return false end
		R.Prochaine = CurTime() + R.Periode
		N.Envoyer("kvn.staff.recrute", nil, {})
		return true
	end

	timer.Create("kaven_recrutement_staff", 10, 0, function() R.Passer() end)
else
	local function afficher()
		if not (chat and chat.AddText) then return end
		local C = KAVEN.Charte
		chat.AddText(C.Turquoise, "Staff · ", C.Craie, R.Texte, C.Etincelle, R.Lien)
	end

	local function brancher() if N.Recevoir then N.Recevoir("kvn.staff.recrute", afficher) end end
	if N.Recevoir then brancher() else hook.Add("PostGamemodeLoaded", "kaven_recrutement_staff", function() brancher() end) end
end

