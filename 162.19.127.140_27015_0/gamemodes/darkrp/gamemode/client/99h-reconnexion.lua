-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/99h-reconnexion.lua











local R = KAVEN.Reconnexion
local N = KAVEN.Net

R.Seuil = 4
R.SeuilPrevu = 1
R.Patience = 900
R.AvantMoteur = 50
R.Insistance = 8
R.Sondage = 2.5
R.Perso = 180
R.PrevuMax = 180
R.SansAdresse = 150
R.Long = 360
R.Compte = 3
R.Etale = 5
R.Attendu = 90
R.Fichier = "kaven_reco_timeout.txt"
R.Internet = "https://www.google.com/generate_204"

local E = nil
local annonce = nil
local plein, bandeau = nil, nil



local function page(parent, quand)
	local p = vgui.Create("DHTML", parent)
	p:Dock(FILL)
	p:SetAllowLua(false)
	p.pret, p.attente = false, {}
	p.OnDocumentReady = function()
		if p.pret then return end
		p.pret = true

		p:AddFunction("kaven", "quitter", function() RunConsoleCommand("disconnect") end)
		p:AddFunction("kaven", "reessayer", function() R.Relancer() end)
		for _, code in ipairs(p.attente) do p:QueueJavascript(code) end
		p.attente = {}
		if quand then quand(p) end
	end
	p:SetHTML(table.concat(KAVEN.RecoWeb or {}))
	return p
end

local function js(p, code)
	if not IsValid(p) then return end
	if p.pret then p:QueueJavascript(code) else p.attente[#p.attente + 1] = code end
end





function R.Reculer()
	local cv = GetConVar("cl_timeout")
	local actuel = cv and cv:GetFloat() or 60
	if actuel >= R.Patience then return end
	if not file.Exists(R.Fichier, "DATA") then file.Write(R.Fichier, tostring(actuel)) end
	RunConsoleCommand("cl_timeout", tostring(R.Patience))
end

function R.Rendre()
	local v = tonumber(file.Read(R.Fichier, "DATA") or "")
	if not v then return end
	RunConsoleCommand("cl_timeout", tostring(v))
	file.Delete(R.Fichier)
end



function R.Ecran(compte)
	if not E then return end
	if not IsValid(plein) then
		plein = vgui.Create("EditablePanel")
		plein:SetPos(0, 0)
		plein:SetSize(ScrW(), ScrH())
		plein:SetZPos(32767)
		plein.debut = SysTime()

		plein.Paint = function(self) Derma_DrawBackgroundBlur(self, self.debut) end
		plein.page = page(plein)
		plein:MakePopup()

		plein:SetKeyboardInputEnabled(false)
	end
	js(plein.page, "KavenReco.ecran(" .. util.TableToJSON({
		mode = E.mode,
		ecoule = math.max(0, RealTime() - E.debut),
		attendu = R.Attendu,
		compte = compte,
	}) .. ");")
end

function R.FermerPlein()
	if IsValid(plein) then plein:Remove() end
	plein = nil
end

local function echelle() return ScrH() / 108 end

function R.Bandeau(t)
	local montrer = annonce and t < annonce + 2 and not E
	if not montrer then
		if IsValid(bandeau) then bandeau:Remove() bandeau = nil end
		if KAVEN.Zones and KAVEN.Zones.Retirer then KAVEN.Zones.Retirer("reconnexion") end
		return
	end
	if not IsValid(bandeau) then
		local reste = math.max(0, annonce - t)
		bandeau = vgui.Create("EditablePanel")
		bandeau:SetPos(0, 0)
		bandeau:SetSize(ScrW(), math.ceil(13 * echelle()))
		bandeau:SetMouseInputEnabled(false)
		bandeau:SetKeyboardInputEnabled(false)
		bandeau.page = page(bandeau)
		bandeau.page:SetMouseInputEnabled(false)
		js(bandeau.page, "KavenReco.bandeau(" .. util.TableToJSON({ dans = reste, duree = R.Annonce, rem = echelle() }) .. ");")
	end

	local Z = KAVEN.Zones
	if Z and Z.Poser then
		local s = echelle()
		Z.Poser("reconnexion", math.floor(ScrW() / 2 - 23 * s), 0, math.floor(46 * s), math.floor(11 * s), 1)
	end
end




function R.Prevu(t)
	if annonce and t > annonce - R.Annonce - 5 and t < annonce + 120 then return true end
	local ecart = os.time() - R.CoupeDuJour()
	return ecart > -10 and ecart < 120
end

function R.Commencer(t, depuis, prevu)
	E = { debut = t - depuis, prevu = prevu, mode = prevu and "redemarrage" or "recherche", echecs = 0, prochain = 0 }
	R.Reculer()
	R.Bandeau(t)
	R.Ecran()
end

function R.Finir()
	E = nil
	R.FermerPlein()

end

function R.Relancer(insister)
	if E then E.parti = RealTime() end
	if insister then RunConsoleCommand("cl_resend", tostring(R.Insistance)) end
	RunConsoleCommand("retry")
end


function R.Retour(t, mode)
	E.mode = mode
	local compte = R.Compte + math.random() * R.Etale
	E.relance = t + compte
	R.Ecran(compte)
end



function R.Sonder(t)
	if E.enVol or t < E.prochain then return end
	E.enVol, E.prochain = true, t + R.Sondage
	local coupure = E
	local function fin(d)
		if coupure ~= E then return end
		E.enVol = false
		if d then
			E.dernier, E.echecs, E.internet = d, 0, true
			if not d.enLigne then E.vuHorsLigne = true end
			return
		end
		E.dernier, E.echecs = nil, E.echecs + 1
		HTTP({ url = R.Internet, method = "GET", timeout = 4,
			success = function(code) if coupure == E then E.internet = code == 204 or code == 200 end end,
			failed = function() if coupure == E then E.internet = false end end })
	end
	HTTP({
		url = R.Adresse .. "?t=" .. math.floor(t * 1000),
		method = "GET",
		timeout = 4,
		success = function(code, corps)
			local d = code == 200 and util.JSONToTable(corps or "") or nil
			fin(istable(d) and d.enLigne ~= nil and d or nil)
		end,
		failed = function() fin(nil) end,
	})
end

function R.Decider(t)
	local ecoule = t - E.debut

	if E.manuel then return end
	if E.relance then
		if t >= E.relance and not E.parti then R.Relancer() end
		return
	end
	local d, mode = E.dernier, E.mode
	if d then
		if d.enLigne then

			if E.vuHorsLigne then return R.Retour(t, "retour") end
			if E.prevu then

				if ecoule > R.PrevuMax then return R.Retour(t, "perso") end
				mode = "redemarrage"
			else

				if ecoule > R.Perso then return R.Retour(t, "perso") end
				mode = "recherche"
			end
		else
			mode = E.prevu and "redemarrage" or "plantage"
		end
	elseif E.echecs >= 2 then
		if E.internet == false then
			mode = "connexion"
		elseif E.internet then

			mode = E.prevu and "redemarrage" or "plantage"
			if ecoule > R.SansAdresse then return R.Retour(t, "perso") end
		end
	end
	if ecoule > R.Long and mode ~= "connexion" then mode = "long" end
	if mode ~= E.mode then
		E.mode = mode
		R.Ecran()
	end
end

function R.Tic(t)
	local _, depuis = GetTimeoutInfo()
	depuis = tonumber(depuis) or 0
	if not E then
		R.Bandeau(t)
		local prevu = R.Prevu(t)
		if depuis >= (prevu and R.SeuilPrevu or R.Seuil) then R.Commencer(t, depuis, prevu) end
		return
	end
	if E.essai then return end
	if depuis < 1 and not E.parti then return R.Finir() end
	if not (E.parti or E.manuel or R.Protege) and depuis >= R.AvantMoteur then return R.Relancer(true) end
	if E.parti then


		if t > E.parti + 20 then
			E.parti, E.relance, E.mode, E.manuel = nil, nil, "long", true
			R.Reculer()
			R.Ecran()
		end
		return
	end
	R.Sonder(t)
	R.Decider(t)
end

local prochainTic, erreurs = 0, 0
hook.Add("Think", "kaven_reconnexion", function()
	local t = RealTime()
	if t < prochainTic then return end
	prochainTic = t + 0.1
	local ok, err = pcall(R.Tic, t)
	if not ok and erreurs < 5 then
		erreurs = erreurs + 1
		ErrorNoHalt("[KAVEN] reconnexion : " .. tostring(err) .. "\n")
	end
end)

N.Recevoir("kvn.reco.annonce", function(d)
	annonce = RealTime() + (tonumber(d.dans) or 0)
end)



hook.Add("InitPostEntity", "kaven_reconnexion", function() R.Arrivee() end)
hook.Add("ShutDown", "kaven_reconnexion", function() if not E then R.Rendre() end end)
hook.Add("OnScreenSizeChanged", "kaven_reconnexion", function()
	if IsValid(plein) then plein:SetSize(ScrW(), ScrH()) end
	if IsValid(bandeau) then bandeau:Remove() bandeau = nil end
end)



concommand.Add("kaven_reco_essai", function(_, _, args)
	local m = args[1]
	if m == "avant" then annonce = RealTime() + 30 return end
	if not m then annonce = nil R.Finir() return end
	E = { debut = RealTime() - 42, prevu = m == "redemarrage", mode = m, echecs = 0, prochain = math.huge, essai = true }
	R.Ecran(m == "retour" and 3 or nil)
	timer.Simple(12, function() if E and E.essai then R.Finir() end end)
end)







function R.Arrivee()
	local cv = GetConVar("cl_timeout")
	R.Protege = (cv and cv:GetFloat() or 0) >= R.Patience

	local rs = GetConVar("cl_resend")
	if rs and rs:GetFloat() == R.Insistance then RunConsoleCommand("cl_resend", rs:GetDefault()) end
end

R.Reculer()

