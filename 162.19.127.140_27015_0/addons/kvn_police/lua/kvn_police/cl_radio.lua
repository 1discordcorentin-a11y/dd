-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_radio.lua







if SERVER then return end

local K = KvnPolice
local H = K.Hud

local function cfg() return K.Config or {} end

local DEFAUT = (cfg().ToucheRadio) or KEY_B or 12
local cvTouche = CreateClientConVar(cfg().ConvarRadio or "kvn_police_radio", tostring(DEFAUT), true, false,
	"Touche de la radio police, maintenue pour parler (code de touche, B par défaut)")


function H.ToucheRadio()
	local v = cvTouche:GetInt()
	if not v or v <= 0 then v = DEFAUT end
	return v
end







local allumee = false
local ouverte = false
local dernierEnvoi = 0
local etaitBas = false
local enChat = false
hook.Add("StartChat", "KvnPolice_Radio", function() enChat = true end)
hook.Add("FinishChat", "KvnPolice_Radio", function() enChat = false end)

local function toucheMicro()
	local t = input.LookupBinding("+voicerecord", true)
	return t and string.upper(t) or nil
end

local function peutParler()
	if H.Demo or not H.EnService() then return false end
	local p = LocalPlayer()
	if not IsValid(p) or not p:Alive() then return false end
	return true
end


local function peutBasculer()
	if not peutParler() then return false end
	if enChat or gui.IsGameUIVisible() or gui.IsConsoleVisible() then return false end
	if IsValid(vgui.GetKeyboardFocus())
		and not (KvnGnTab and KvnGnTab.Page and KvnGnTab.Page.RadioLibre and KvnGnTab.Page.RadioLibre()) then return false end
	if H.MenuOuvert and H.MenuOuvert() then return false end
	return true
end

local function basculer(actif)
	if actif == ouverte then return end
	ouverte = actif
	H.Envoyer("RADIO", { actif = actif })
	dernierEnvoi = RealTime()
	if H.SonRadio then H.SonRadio(actif) end
end

local function allumer(on)
	if on == allumee then return end
	allumee = on
	local touche = string.upper(input.GetKeyName(H.ToucheRadio()) or "B")
	if on then
		local micro = toucheMicro()
		notification.AddLegacy("Radio allumée : parle avec ta touche micro" .. (micro and (" (" .. micro .. ")") or "") .. ", toute la gendarmerie t'entend. " .. touche .. " pour la couper.", NOTIFY_HINT, 5)
		surface.PlaySound("buttons/button17.wav")
	else
		notification.AddLegacy("Radio coupée.", NOTIFY_GENERIC, 3)
		surface.PlaySound("buttons/button16.wav")
	end
end


function H.RadioOuverte() return ouverte end
function H.RadioAllumee() return allumee end

hook.Add("Think", "KvnPolice_Radio", function()
	local code = H.ToucheRadio()
	local bas = code ~= nil and input.IsButtonDown(code)
	if bas and not etaitBas and peutBasculer() then allumer(not allumee) end
	etaitBas = bas

	if allumee and not peutParler() then allumer(false) end
	local p = LocalPlayer()
	local veut = allumee and IsValid(p) and p:IsSpeaking() == true
	if veut ~= ouverte then
		basculer(veut)
	elseif ouverte and RealTime() - dernierEnvoi > 20 then

		H.Envoyer("RADIO", { actif = true })
		dernierEnvoi = RealTime()
	end
end)


hook.Add("HUDPaint", "KvnPolice_RadioVoyant", function()
	if not allumee then return end
	local w, h = ScrW(), ScrH()
	local texte = ouverte and "RADIO · tu parles à la gendarmerie" or "RADIO allumée"
	surface.SetFont("DermaDefaultBold")
	local tw, th = surface.GetTextSize(texte)
	local bw, bh = tw + 34, th + 12
	local x, y = math.floor(w / 2 - bw / 2), h - 168
	draw.RoundedBox(8, x, y, bw, bh, Color(15, 42, 51, 215))
	local pulse = ouverte and (0.6 + 0.4 * math.abs(math.sin(RealTime() * 6))) or 1
	draw.RoundedBox(4, x + 10, y + bh / 2 - 4, 8, 8, ouverte and Color(240, 106, 90, 255 * pulse) or Color(127, 232, 220))
	draw.SimpleText(texte, "DermaDefaultBold", x + 24, y + bh / 2, Color(244, 247, 243), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end)


hook.Add("PlayerBindPress", "KvnPolice_RadioTouche", function(ply, bind, presse, code)
	if code == nil or H.Demo or not H.EnService() then return end
	if code == H.ToucheRadio() then return true end
end)




