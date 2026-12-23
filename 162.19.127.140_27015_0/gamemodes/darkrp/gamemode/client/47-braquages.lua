-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/47-braquages.lua












KAVEN.BraquagesClient = KAVEN.BraquagesClient or {}
local T = KAVEN.BraquagesClient

T.Textes = {
	["[USE] OPEN/CLOSE"] = "[E] OUVRIR / FERMER",
	["[USE] TAKE BRIEFCASE"] = "[E] PRENDRE LA MALLETTE",
	["READY"] = "PRÊT",
	["Percentage :"] = "Ta part (%) :",
}



local memo, n = {}, 0
local function traduire(texte)
	if not isstring(texte) then return texte end
	local t = memo[texte]
	if t then return t end
	t = T.Textes[texte]
	if not t and string.match(texte, "^%[.-%] UNLOCK$") then t = "[MAJ] FORCER" end
	if not t then

		t = string.gsub(texte, "^%[USE%] ", "[E] ")
		t = string.gsub(t, "^%[L?SHIFT%] ", "[MAJ] ")
	end
	if n > 500 then memo, n = {}, 0 end
	memo[texte], n = t, n + 1
	return t
end



local st, sto
local function simple(texte, ...) return st(traduire(texte), ...) end
local function contour(texte, ...) return sto(traduire(texte), ...) end
local function pendant(f, ...)
	st, sto = draw.SimpleText, draw.SimpleTextOutlined
	draw.SimpleText, draw.SimpleTextOutlined = simple, contour
	local ok, err = pcall(f, ...)
	draw.SimpleText, draw.SimpleTextOutlined = st, sto
	if not ok then ErrorNoHalt(tostring(err) .. "\n") end
end



local function envelopper(classe)
	local stock = scripted_ents.GetStored(classe)
	local t = stock and stock.t
	if not (t and isfunction(t.Draw)) then return false end
	if t.Draw ~= t.KavenEnveloppeDraw then t.KavenOrigineDraw = t.Draw end
	t.KavenEnveloppeDraw = function(self, ...) pendant(t.KavenOrigineDraw, self, ...) end
	t.Draw = t.KavenEnveloppeDraw
	for _, e in ipairs(ents.FindByClass(classe)) do e.Draw = t.KavenEnveloppeDraw end
	return true
end




local function poserCercle()
	if not (UBS_GLOBAL and isfunction(UBS_GLOBAL.StartProgression)) then return false end
	if UBS_GLOBAL.StartProgression ~= T.EnveloppeCercle then T.OrigineCercle = UBS_GLOBAL.StartProgression end
	T.EnveloppeCercle = function(self, ...)
		local monde = vgui.GetWorldPanel()
		local avant = {}
		for _, p in ipairs(monde:GetChildren()) do avant[p] = true end
		local r = T.OrigineCercle(self, ...)
		for _, p in ipairs(monde:GetChildren()) do
			if not avant[p] and IsValid(p) and p:GetClassName() == "DPanel" and isfunction(p.Paint) and not p.KavenOriginePaint then
				p.KavenOriginePaint = p.Paint
				p.Paint = function(pnl, w, h) pendant(pnl.KavenOriginePaint, pnl, w, h) end
			end
		end
		return r
	end
	UBS_GLOBAL.StartProgression = T.EnveloppeCercle
	return true
end





local function poserReceleur()
	local recepteurs = net.Receivers
	local orig = recepteurs and recepteurs["advancedrobberynetworking"]
	if not isfunction(orig) then return false end
	if orig ~= T.EnveloppeReseau then T.OrigineReseau = orig end
	local creer = vgui.Create
	local function creerTraduit(classe, ...)
		local p = creer(classe, ...)
		if classe == "DNumSlider" and IsValid(p) then
			local setText = p.SetText
			p.SetText = function(pnl, texte, ...) return setText(pnl, traduire(texte), ...) end
		end
		return p
	end
	T.EnveloppeReseau = function(...)
		vgui.Create = creerTraduit
		local ok, err = pcall(T.OrigineReseau, ...)
		vgui.Create = creer
		if not ok then ErrorNoHalt(tostring(err) .. "\n") end
	end
	recepteurs["advancedrobberynetworking"] = T.EnveloppeReseau
	return true
end

function T.Poser()
	local coffre = envelopper("ubs_safebox")
	local bouton = envelopper("ubs_button")
	local mallette = envelopper("ubs_briefcase")
	local cercle = poserCercle()
	local receleur = poserReceleur()
	return coffre and bouton and mallette and cercle and receleur
end

hook.Add("InitPostEntity", "kaven_braquages_client", function() T.Poser() end)
hook.Add("OnReloaded", "kaven_braquages_client", function() T.Poser() end)

