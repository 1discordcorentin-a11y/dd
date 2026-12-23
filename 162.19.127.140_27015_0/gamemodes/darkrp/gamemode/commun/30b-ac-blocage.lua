-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/30b-ac-blocage.lua















KAVEN.AntiCheat = KAVEN.AntiCheat or {}
KAVEN.AntiCheat.Blocage = KAVEN.AntiCheat.Blocage or {}
local B = KAVEN.AntiCheat.Blocage

B.NW       = "kvn_bloque"
B.NWReste  = "kvn_bloque_reste"
B.NWPose   = "kvn_bloque_pose"




function B.EstArme(arme)
	if not IsValid(arme) then return false end
	if arme.ARC9 then return true end
	if (arme.GetMaxClip1 and arme:GetMaxClip1() > 0) or (arme.GetPrimaryAmmoType and arme:GetPrimaryAmmoType() >= 0) then
		return true
	end
	local c = arme:GetClass()
	if string.sub(c, 1, 5) == "csgo_" then return true end
	local base = tostring(arme.Base or "")
	return base == "csgo_baseknife" or string.find(base, "knife", 1, true) ~= nil or string.find(base, "melee", 1, true) ~= nil
end


function B.DureeTexte(secondes)
	local m = math.max(1, math.ceil((secondes or 0) / 60))
	if m < 60 then return m .. " min" end
	local h, r = math.floor(m / 60), m % 60
	return r > 0 and string.format("%d h %02d", h, r) or (h .. " h")
end

















local PLEINE, PAS_CLAVIER = 10000, 2500

local function surGrille(v)
	local r = v % PAS_CLAVIER
	return r <= 1 or r >= PAS_CLAVIER - 1
end

local function sens(v) return (v > 0 and 1) or (v < 0 and -1) or 0 end

local function bornerVue(cmd)
	local a = cmd:GetViewAngles()
	local p = a.p - 360 * math.floor((a.p + 180) / 360)
	local r = a.r - 360 * math.floor((a.r + 180) / 360)
	if p > 90.1 or p < -90.1 or r > 50.1 or r < -50.1 then
		cmd:SetViewAngles(Angle(math.Clamp(p, -89, 89), a.y, math.Clamp(r, -50, 50)))
	end
end

function B.CouperMouvement(ply, cmd)
	if ply:InVehicle() then return end
	bornerVue(cmd)
	if ply:GetMoveType() ~= MOVETYPE_WALK then return end
	local eau = ply:WaterLevel() >= 2
	if not eau and cmd:KeyDown(IN_JUMP) then cmd:RemoveKey(IN_JUMP) end

	local avant, cote = cmd:GetForwardMove(), cmd:GetSideMove()
	local a, c = avant, cote
	if SERVER then
		local s = sens(cote)
		if s ~= 0 then
			if ply.kvnBloqueCote == -s then c = 0 end
			ply.kvnBloqueCote = s
		end
	end
	if not eau and not ply:IsOnGround() then c = 0 end
	if not (surGrille(a) and surGrille(c)) then
		local m = math.min(PLEINE, math.max(math.abs(a), math.abs(c)))
		a = math.abs(a) >= m / 2 and sens(a) * m or 0
		c = math.abs(c) >= m / 2 and sens(c) * m or 0
	end
	if a ~= avant then cmd:SetForwardMove(a) end
	if c ~= cote then cmd:SetSideMove(c) end
end

hook.Add("StartCommand", "kaven_ac_blocage", function(ply, cmd)
	if not ply:GetNW2Bool(B.NW, false) then return end
	B.CouperMouvement(ply, cmd)
	if not (cmd:KeyDown(IN_ATTACK) or cmd:KeyDown(IN_ATTACK2)) then return end
	if not B.EstArme(ply:GetActiveWeapon()) then return end

	if CLIENT and KAVEN.Columns and (KAVEN.Columns.Pending or KAVEN.Columns.BlockAttack) then return end
	cmd:RemoveKey(IN_ATTACK)
	cmd:RemoveKey(IN_ATTACK2)
	if SERVER and (ply.KvnBloqueDit or 0) < CurTime() then
		ply.KvnBloqueDit = CurTime() + 5
		if DarkRP and DarkRP.notify then
			DarkRP.notify(ply, 1, 5, "Anti-triche : tes armes sont bloquées. Encore "
				.. B.DureeTexte(ply:GetNW2Int(B.NWReste, 0)) .. " de jeu.")
		end
	end
end)

if SERVER then return end



local ROUGE = Color(240, 106, 90)
local BLANC = Color(244, 247, 243)
local ECRAN = 9
local ecranDebut, ecranFin, frais = 0, 0, true
local vu = false

local function alpha(c, a) return Color(c.r, c.g, c.b, a) end


timer.Create("kaven_ac_blocage", 0.25, 0, function()
	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	local oui = lp:GetNW2Bool(B.NW, false)
	if oui and not vu then
		local pose = lp:GetNW2Float(B.NWPose, 0)
		frais = pose > 0 and CurTime() - pose < 60
		ecranDebut, ecranFin = RealTime(), RealTime() + ECRAN
		surface.PlaySound("ambient/alarms/klaxon1.wav")
		timer.Simple(1.6, function() if RealTime() < ecranFin then surface.PlaySound("ambient/alarms/klaxon1.wav") end end)
	end
	vu = oui
end)

hook.Add("DrawOverlay", "kaven_ac_blocage", function()
	local t = RealTime()
	if t >= ecranFin then return end
	local lp = LocalPlayer()
	if not IsValid(lp) or not lp:GetNW2Bool(B.NW, false) then ecranFin = 0 return end
	local w, h = ScrW(), ScrH()
	local a = math.min(1, (t - ecranDebut) / 0.25) * math.min(1, (ecranFin - t) / 0.6)
	local pouls = 0.5 + 0.5 * math.sin(t * 6)

	surface.SetDrawColor(24, 3, 5, 232 * a)
	surface.DrawRect(0, 0, w, h)
	local e = math.floor(6 + 4 * pouls)
	surface.SetDrawColor(ROUGE.r, ROUGE.g, ROUGE.b, 255 * a)
	surface.DrawRect(0, 0, w, e) surface.DrawRect(0, h - e, w, e)
	surface.DrawRect(0, 0, e, h) surface.DrawRect(w - e, 0, e, h)

	local rouge, blanc = alpha(ROUGE, 255 * a), alpha(BLANC, 255 * a)
	local y = h * 0.34
	draw.SimpleText("ANTI-TRICHE KAVEN", "Kaven.Titre", w / 2, y, rouge, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(frais and "Triche détectée." or "Tu es toujours bloqué.", "Kaven.SousTitre", w / 2, y + 56, blanc,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("Tes armes sont bloquées : tu ne peux plus tirer, ni blesser personne, ni sauter.", "Kaven.Corps", w / 2, y + 104,
		blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("Encore " .. B.DureeTexte(lp:GetNW2Int(B.NWReste, 0)) .. " de jeu. Recommence, et c'est le ban.",
		"Kaven.Corps", w / 2, y + 134, blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)


hook.Add("HUDPaint", "kaven_ac_blocage", function()
	local lp = LocalPlayer()
	if not IsValid(lp) or not lp:GetNW2Bool(B.NW, false) or RealTime() < ecranFin then return end
	local w, h = ScrW(), ScrH()
	local titre = "BLOQUÉ PAR L'ANTI-TRICHE"
	local ligne = "Plus d'armes, plus de saut  ·  encore " .. B.DureeTexte(lp:GetNW2Int(B.NWReste, 0)) .. " de jeu"
	surface.SetFont("Kaven.Fort")
	local l1 = surface.GetTextSize(titre)
	surface.SetFont("Kaven.Petit")
	local l2 = surface.GetTextSize(ligne)
	local bw, bh = math.max(l1, l2) + 48, 58
	local x, y = math.floor((w - bw) / 2), math.floor(h * 0.085)
	local pouls = 0.5 + 0.5 * math.sin(RealTime() * 4)
	draw.RoundedBox(10, x - 2, y - 2, bw + 4, bh + 4, alpha(ROUGE, 120 + 110 * pouls))
	draw.RoundedBox(9, x, y, bw, bh, Color(28, 6, 8, 235))
	draw.SimpleText(titre, "Kaven.Fort", w / 2, y + 19, ROUGE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(ligne, "Kaven.Petit", w / 2, y + 41, BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

