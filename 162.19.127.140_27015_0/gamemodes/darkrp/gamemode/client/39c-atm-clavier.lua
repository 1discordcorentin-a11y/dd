-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/39c-atm-clavier.lua










local CHIFFRES = {
	[KEY_PAD_0] = "0", [KEY_PAD_1] = "1", [KEY_PAD_2] = "2", [KEY_PAD_3] = "3", [KEY_PAD_4] = "4",
	[KEY_PAD_5] = "5", [KEY_PAD_6] = "6", [KEY_PAD_7] = "7", [KEY_PAD_8] = "8", [KEY_PAD_9] = "9",
}
local VALIDER = { [KEY_PAD_ENTER] = true, [KEY_ENTER] = true }
local EFFACER = KEY_BACKSPACE
local LONGUEUR_MAX = 12
local PORTEE2 = 120 * 120
local FACE = 0.5

local TOUCHES = {}
for k in pairs(CHIFFRES) do TOUCHES[#TOUCHES + 1] = k end
for k in pairs(VALIDER) do TOUCHES[#TOUCHES + 1] = k end
TOUCHES[#TOUCHES + 1] = EFFACER

local enfoncee = {}


local function distributeurActif(ply)
	local cache = SlownLS and SlownLS.ATM and SlownLS.ATM.Cache
	if not cache then return end
	local oeil = ply:EyePos()
	local regard = ply:EyeAngles():Forward()
	local meilleur, dMin
	for _, ent in pairs(cache) do
		if IsValid(ent) and ent.funcValid and isstring(ent.strKeypad) then
			local d2 = ent:GetPos():DistToSqr(ply:GetPos())
			if d2 <= PORTEE2 and (not dMin or d2 < dMin) then
				local vers = ent:WorldSpaceCenter() - oeil
				vers:Normalize()
				if vers:Dot(regard) >= FACE then meilleur, dMin = ent, d2 end
			end
		end
	end
	return meilleur
end

local function clavierPris(ply)
	return IsValid(vgui.GetKeyboardFocus()) or gui.IsGameUIVisible() or gui.IsConsoleVisible() or ply:IsTyping()
end

hook.Add("Think", "KVN_ATM_Clavier", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end


	local appuis
	for _, k in ipairs(TOUCHES) do
		local bas = input.IsKeyDown(k)
		if bas and not enfoncee[k] then
			appuis = appuis or {}
			appuis[#appuis + 1] = k
		end
		enfoncee[k] = bas
	end
	if not appuis or clavierPris(ply) then return end

	local ent = distributeurActif(ply)
	if not ent then return end

	for _, k in ipairs(appuis) do
		if CHIFFRES[k] then
			if #ent.strKeypad < LONGUEUR_MAX then ent.strKeypad = ent.strKeypad .. CHIFFRES[k] end
		elseif k == EFFACER then
			ent.strKeypad = string.sub(ent.strKeypad, 1, -2)
		elseif VALIDER[k] then
			ent.funcValid()
			return
		end
	end
end)

