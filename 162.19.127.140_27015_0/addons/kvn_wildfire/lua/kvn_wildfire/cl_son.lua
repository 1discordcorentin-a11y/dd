-- oink.industries
-- lua source: addons/kvn_wildfire/lua/kvn_wildfire/cl_son.lua





local W = KvnWildfire

local SONS = {}
function W.SonFichier(nom)
	if SONS[nom] ~= nil then return SONS[nom] or nil end
	local t = KVN_WF_SONS and KVN_WF_SONS[nom]
	SONS[nom] = false
	if not t then return nil end
	local parts = {}
	for i = 1, t.n do
		if not t[i] then return nil end
		parts[i] = t[i]
	end
	local octets = util.Base64Decode(table.concat(parts))
	if not octets then return nil end
	file.CreateDir("kvn_wildfire")
	local chemin = "kvn_wildfire/" .. nom .. ".ogg"
	if file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
	if file.Size(chemin, "DATA") ~= #octets then return nil end
	SONS[nom] = "data/" .. chemin
	return SONS[nom]
end

function W.Jouer(nom, volume)
	local f = W.SonFichier(nom)
	if not f then return end
	sound.PlayFile(f, "", function(ch) if IsValid(ch) then ch:SetVolume(volume or 0.5) ch:Play() end end)
end

local cvMusique = CreateClientConVar("kvn_wildfire_musique", "1", true, false, "La musique de WILDFIRE : 1 oui, 0 non (!musique).")
local musique, morceau
local function couper()
	if IsValid(musique) then musique:Stop() end
	musique, morceau = nil, nil
end

local function voulu()
	local p = W.Phase()
	if p == W.FEU then return "feu" end
	if p == W.QUALIF or p == W.FINALE then return "finale" end
	return nil
end


timer.Create("kvn_wildfire_musique", 1, 0, function()
	local v = cvMusique:GetBool() and voulu() or nil
	if v == morceau then return end
	local ancien = musique
	if IsValid(ancien) then
		local pas = 0
		timer.Create("kvn_wf_fondu", 0.1, 15, function()
			pas = pas + 1
			if IsValid(ancien) then ancien:SetVolume(math.max(0, 0.3 * (1 - pas / 15))) if pas >= 15 then ancien:Stop() end end
		end)
	end
	musique, morceau = nil, v
	if not v then return end
	local f = W.SonFichier(v)
	if not f then return end
	sound.PlayFile(f, "noplay", function(ch)
		if not IsValid(ch) then return end
		if morceau ~= v then ch:Stop() return end
		musique = ch
		ch:EnableLooping(true)
		ch:SetVolume(0.3)
		ch:Play()
	end)
end)




local derniereVoix = 0
function W.Voix(id, delai)
	timer.Simple(delai or 0, function()
		if CurTime() - derniereVoix < 2.5 then return end
		derniereVoix = CurTime()
		W.Jouer("voix_" .. id, 0.95)
	end)
end


hook.Add("KvnWildfireAnnonce", "kvn_wildfire_son", function(id)
	if id == "approche" then W.Voix("approche", 1.5)
	elseif id == "preparation" then W.Jouer("sirene", 0.32) W.Voix("preparation", 3)
	elseif id == "feu" then W.Jouer("depart", 0.6) W.Voix("feu", 1.2)
	elseif id == "dix" then W.Voix("dix", 0.5)
	elseif id == "finale" then W.Jouer("depart", 0.5) W.Voix("combat", 0.2)
	elseif id == "qualifie" or id == "pas_qualifie" then W.Voix("finale", 0.6)
	elseif id == "largage" then surface.PlaySound("ambient/alarms/warningbell1.wav") W.Voix("largage", 1.2)
	end
end)
hook.Add("KvnWildfireResultats", "kvn_wildfire_son", function() W.Jouer("victoire", 0.6) W.Voix("resultats", 2.5) end)


local roiAvant, roiT = nil, 0
timer.Create("kvn_wildfire_voix_roi", 1, 0, function()
	if W.Phase() ~= W.FEU then roiAvant = nil return end
	local r = GetGlobal2Entity("kvn_wf_roi", NULL)
	if IsValid(r) and r ~= roiAvant then
		if roiAvant ~= nil and CurTime() - roiT > 45 then roiT = CurTime() W.Voix("roi") end
		roiAvant = r
	end
end)

net.Receive(W.Net.musique, function()
	local on = not cvMusique:GetBool()
	RunConsoleCommand("kvn_wildfire_musique", on and "1" or "0")
	if not on then couper() end
	chat.AddText(Color(255, 112, 46), "★ ", Color(255, 240, 226), on and "Musique de WILDFIRE : remise." or "Musique de WILDFIRE : coupée (!musique pour la remettre).")
end)

