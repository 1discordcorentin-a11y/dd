-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/35-voix-journal.lua
















KAVEN.VoixJournal = KAVEN.VoixJournal or {}
local J = KAVEN.VoixJournal

local cv = CreateClientConVar("kaven_voix_journal", "0", true, false, "Journal de la voix dans data/kaven_voix (toujours chez les fondateurs)")
local DOSSIER, FICHIER, ANCIEN = "kaven_voix", "kaven_voix/journal.txt", "kaven_voix/journal_ancien.txt"
local MAX = 2 * 1024 * 1024
local RETARD = 0.15
local SANS_LIGNE = 0.6
local SANS_VOIX = 2

J.Actif = false
local tampon = {}

function J.Ecrire(genre, texte)
	tampon[#tampon + 1] = string.format("%s %9.3f [%s] %s", os.date("%H:%M:%S"), RealTime(), genre, texte)
end

function J.Qui(ply, e)
	if IsValid(ply) then return "#" .. ply:EntIndex() .. " " .. ply:Nick() end
	return "#" .. tostring(e) .. " (hors de vue)"
end

local function vider()
	if #tampon == 0 then return end
	if not file.IsDir(DOSSIER, "DATA") then file.CreateDir(DOSSIER) end
	if (file.Size(FICHIER, "DATA") or 0) > MAX then
		if isfunction(file.Rename) then
			file.Delete(ANCIEN)
			file.Rename(FICHIER, ANCIEN)
		else
			file.Delete(FICHIER)
		end
	end
	file.Append(FICHIER, table.concat(tampon, "\n") .. "\n")
	tampon = {}
end

local function reglage(nom)
	local c = GetConVar(nom)
	return c and c:GetString() or "?"
end

local function entete()
	local VM = KAVEN.VoixMoi
	local touches, bascule = {}, false
	if VM and isfunction(VM.Touches) then
		local t, b = VM.Touches()
		bascule = b
		for _, code in ipairs(t or {}) do touches[#touches + 1] = string.upper(input.GetKeyName(code) or tostring(code)) end
	end
	J.Ecrire("debut", string.format("carte %s, ecran %dx%d, voice_enable %s, voice_vox %s, voice_scale %s, snd_mix_async %s, "
		.. "touches pour parler : %s%s", game.GetMap(), ScrW(), ScrH(), reglage("voice_enable"), reglage("voice_vox"),
		reglage("voice_scale"), reglage("snd_mix_async"), #touches > 0 and table.concat(touches, ", ") or "aucune lue",
		bascule and " (+ une parole a bascule)" or ""))
end


local function relire()
	local p = LocalPlayer()
	local avant = J.Actif
	J.Actif = cv:GetBool() or (IsValid(p) and p.GetUserGroup and p:GetUserGroup() == "fondateur") or false
	if J.Actif and not avant then entete() end
	if avant and not J.Actif then vider() end
end
timer.Create("kaven_voix_journal_grade", 5, 0, relire)
cvars.AddChangeCallback("kaven_voix_journal", function() relire() end, "kaven_voix_journal")




hook.Add("PlayerStartVoice", "kaven_voix_journal", function(ply, e)
	if not J.Actif then return end
	local moi = LocalPlayer()
	if IsValid(ply) and ply == moi then
		local VM = KAVEN.VoixMoi
		local depuis = VM and isfunction(VM.AppuiDepuis) and VM.AppuiDepuis()
		if depuis then
			local r = RealTime() - depuis
			J.Ecrire(r > RETARD and "ANOMALIE" or "moi", string.format("%smoteur : micro ouvert %.0f ms apres la touche",
				r > RETARD and "RETARD DU MOTEUR : " or "", r * 1000))
		else
			local vox = GetConVar("voice_vox")
			local H = KvnPolice and KvnPolice.Hud
			local radio = H and isfunction(H.RadioOuverte) and H.RadioOuverte() == true
			J.Ecrire((vox and vox:GetBool() or radio or gui.IsConsoleVisible()) and "moi" or "ANOMALIE", string.format(
				"%smoteur : micro ouvert sans touche vue (activation vocale %s, radio %s, console %s, jeu au premier plan %s, zone de texte %s)",
				(vox and vox:GetBool() or radio or gui.IsConsoleVisible()) and "" or "MICRO SANS TOUCHE : ",
				tostring(vox and vox:GetBool()), tostring(radio), tostring(gui.IsConsoleVisible()), tostring(system.HasFocus()),
				tostring(IsValid(vgui.GetKeyboardFocus()))))
		end
		return
	end
	J.Ecrire("autre", "moteur : debut de la voix de " .. J.Qui(ply, e) .. (IsValid(ply) and string.format(" (IsSpeaking %s)", tostring(ply:IsSpeaking())) or ""))
end)

hook.Add("PlayerEndVoice", "kaven_voix_journal", function(ply, e)
	if not J.Actif then return end
	if IsValid(ply) and ply == LocalPlayer() then
		J.Ecrire("moi", "moteur : micro ferme")
		return
	end
	J.Ecrire("autre", "moteur : fin de la voix de " .. J.Qui(ply, e))
end)



local iterer = player.Iterator or function() return ipairs(player.GetAll()) end
local dernier = ""
local sansLigne, sansVoix = {}, {}
local notes = {}

timer.Create("kaven_voix_journal_releve", 0.25, 0, function()
	if not J.Actif then return end
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local V = KAVEN.VoixListe or {}
	local t = RealTime()
	local lignes = {}
	for _, l in ipairs(V.Lignes or {}) do lignes[l.e] = l end

	local morceaux, cle = {}, {}
	local vus = {}
	for _, ply in iterer() do
		if ply ~= moi then
			local e = ply:EntIndex()
			local parle = ply:IsSpeaking()
			local vol = ply:VoiceVolume()
			local l = lignes[e]
			if parle or l then
				vus[e] = true
				local etat = not l and "aucune ligne" or (l.k or 0) >= 0.5 and "ligne visible" or "ligne cachee"
				if l and l.fin then etat = etat .. ", finie" .. (l.oubli and " (oubli)" or "") end
				morceaux[#morceaux + 1] = string.format("%s parle=%s vol=%.2f %s", J.Qui(ply, e), parle and "oui" or "non", vol, etat)
				cle[#cle + 1] = e .. (parle and "p" or "-") .. etat

				local visible = l and (l.k or 0) >= 0.5
				if parle and vol > 0.01 and not visible and V.Cache == nil then
					sansLigne[e] = sansLigne[e] or t
					if t - sansLigne[e] >= SANS_LIGNE and notes[e] ~= "sans_ligne" then
						notes[e] = "sans_ligne"
						J.Ecrire("ANOMALIE", string.format("PARLE SANS LIGNE depuis %.1f s : %s (places %s, en trop %s)",
							t - sansLigne[e], J.Qui(ply, e), tostring(V.Places), tostring(V.Caches)))
					end
				else
					sansLigne[e] = nil
					if notes[e] == "sans_ligne" then notes[e] = nil end
				end

				if visible and not parle and not l.fin then
					sansVoix[e] = sansVoix[e] or t
					if t - sansVoix[e] >= SANS_VOIX and notes[e] ~= "sans_voix" then
						notes[e] = "sans_voix"
						J.Ecrire("ANOMALIE", string.format("LIGNE SANS VOIX depuis %.1f s : %s", t - sansVoix[e], J.Qui(ply, e)))
					end
				else
					sansVoix[e] = nil
					if notes[e] == "sans_voix" then notes[e] = nil end
				end
			end
		end
	end
	for e in pairs(sansLigne) do if not vus[e] then sansLigne[e] = nil end end
	for e in pairs(sansVoix) do if not vus[e] then sansVoix[e] = nil end end

	local VM = KAVEN.VoixMoi
	local moiParle = moi.DRPIsTalking == true
	local anticipe = VM and isfunction(VM.Anticipe) and VM.Anticipe() or false
	if moiParle or anticipe then
		cle[#cle + 1] = "moi" .. (moiParle and "M" or "") .. (anticipe and "A" or "")
		morceaux[#morceaux + 1] = "moi : micro " .. (moiParle and "ouvert" or "pas encore ouvert (touche enfoncee)")
	end
	if #morceaux == 0 then
		if dernier ~= "" then J.Ecrire("releve", "plus personne ne parle") end
		dernier = ""
		return
	end
	local k = table.concat(cle, ";") .. "|" .. tostring(V.Cache)
	if k == dernier then return end
	dernier = k
	J.Ecrire("releve", table.concat(morceaux, " ; ") .. (V.Cache and (" | liste cachee : " .. V.Cache) or ""))
end)

timer.Create("kaven_voix_journal_ecrire", 5, 0, function() if J.Actif then vider() end end)
hook.Add("ShutDown", "kaven_voix_journal", function() if J.Actif then vider() end end)

concommand.Add("kaven_voix_journal_voir", function()
	vider()
	print("[KAVEN] journal de la voix : " .. (J.Actif and "actif" or "eteint") .. ", data/" .. FICHIER .. " (" .. (file.Size(FICHIER, "DATA") or 0) .. " octets)")
end, nil, "Etat du journal de la voix")

