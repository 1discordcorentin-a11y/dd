-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/cl_radio.lua





local C = KvnPompiers.Config
local OP = KvnPompiers.OP

local DEFAUT = C.ToucheRadio or KEY_B or 12
local cvTouche = CreateClientConVar(C.ConvarRadio or "kvn_pompiers_radio", tostring(DEFAUT), true, false,
	"Touche de la radio des pompiers, maintenue pour parler (code de touche, B par défaut)")

function KvnPompiers.ToucheRadio()
	local v = cvTouche:GetInt()
	if not v or v <= 0 then v = DEFAUT end
	return v
end

local ouverte, dernierEnvoi, enChat = false, 0, false
hook.Add("StartChat", "KvnPompiers_Radio", function() enChat = true end)
hook.Add("FinishChat", "KvnPompiers_Radio", function() enChat = false end)






local rappelT = 0
local function toucheMicro()
	local t = input.LookupBinding("+voicerecord", true)
	return t and string.upper(t) or nil
end
local function rappelMicro(touche)
	local p = LocalPlayer()
	if IsValid(p) and p:IsSpeaking() then return end
	if RealTime() < rappelT then return end
	rappelT = RealTime() + 12
	local micro = toucheMicro()
	local texte = "Radio : garde " .. touche .. " et tiens aussi ta touche de micro" .. (micro and (" (" .. micro .. ")") or "") .. " pour être entendu."
	notification.AddLegacy(texte, NOTIFY_HINT, 6)
	surface.PlaySound("buttons/button16.wav")
	if not KvnPompiers.RadioAstuce then
		KvnPompiers.RadioAstuce = true
		chat.AddText(Color(255, 209, 102), "Radio : ", Color(235, 235, 235), "pour parler avec " .. touche .. " seul, écris ", Color(255, 209, 102), "kvn_radio_micro_pompiers", Color(235, 235, 235), " dans la console (F10) et accepte l'autorisation du micro.")
	end
end
concommand.Add("kvn_radio_micro_pompiers", function()
	if not (permissions and isfunction(permissions.EnableVoiceChat)) then return end

	pcall(permissions.EnableVoiceChat, true)
	timer.Simple(0.2, function() pcall(permissions.EnableVoiceChat, false) end)
end)

local function micro(actif)
	if permissions and isfunction(permissions.EnableVoiceChat) and isfunction(permissions.IsGranted) and permissions.IsGranted("voicerecord") then
		if pcall(permissions.EnableVoiceChat, actif) then return end
	end
	if actif then rappelMicro(string.upper(input.GetKeyName(KvnPompiers.ToucheRadio()) or "B")) end
end

local function peutParler()
	if not KvnPompiers.EnService() then return false end
	local p = LocalPlayer()
	if not IsValid(p) or not p:Alive() then return false end
	if enChat or gui.IsGameUIVisible() or gui.IsConsoleVisible() or IsValid(vgui.GetKeyboardFocus()) then return false end
	if KvnPompiers.MenuOuvert and KvnPompiers.MenuOuvert() then return false end
	return true
end

local function basculer(actif)
	if actif == ouverte then return end
	ouverte = actif
	micro(actif)
	KvnPompiers.Envoyer(OP.RADIO, { actif = actif })
	dernierEnvoi = RealTime()
	if KvnPompiers.SonRadio then KvnPompiers.SonRadio(actif) end
end

function KvnPompiers.RadioOuverte() return ouverte end

hook.Add("Think", "KvnPompiers_Radio", function()
	local veut = false
	if peutParler() then veut = input.IsButtonDown(KvnPompiers.ToucheRadio()) end
	if veut ~= ouverte then
		basculer(veut)
	elseif ouverte and RealTime() - dernierEnvoi > 20 then

		KvnPompiers.Envoyer(OP.RADIO, { actif = true })
		dernierEnvoi = RealTime()
	end
end)


hook.Add("PlayerBindPress", "KvnPompiers_RadioTouche", function(ply, bind, presse, code)
	if code == nil or not KvnPompiers.EnService() then return end
	if code == KvnPompiers.ToucheRadio() then return true end
end)

