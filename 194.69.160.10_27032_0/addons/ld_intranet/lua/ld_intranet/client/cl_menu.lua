-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_menu.lua
-- LD Intranet · tablette A.R.O.S. · .cursor/DESIGN_NET.md
LD_Intranet = LD_Intranet or {}

local FRAME

--[[
Hub radial dans host (+ bandeau alerte si statut serveur actif).
@param host Panel
]]
local function openHomeRadial(host)
	host:Clear()
	local _, _, alertOverlay
	if LD_Intranet.AlertBanner then
		_, _, alertOverlay = LD_Intranet.AlertBanner(host)
	end
	LDNet.HomeRadial(host, {
		onSelect = function(id)
			if LD_Intranet.OpenDeptHub then
				LD_Intranet.OpenDeptHub(host, id, function()
					openHomeRadial(host)
				end)
			end
		end,
	})
	-- Overlay critique au-dessus du radial (clics laisses passer)
	if IsValid(alertOverlay) then
		alertOverlay:MoveToFront()
	end
end

--[[
Ferme la tablette si ouverte.
]]
function LD_Intranet.Close()
	if not IsValid(FRAME) then return end
	FRAME:Close()
	FRAME = nil
end

--[[
@return boolean
]]
function LD_Intranet.IsOpen()
	return IsValid(FRAME)
end

--[[
True si le joueur tient le SWEP tablette (arme active).
@param ply Player|nil
@return boolean
]]
function LD_Intranet.HoldingTablet(ply)
	ply = ply or LocalPlayer()
	if not IsValid(ply) then return false end
	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) then return false end
	if wep.LD_Intranet then return true end
	local class = (LD_Intranet.Config and LD_Intranet.Config.WeaponClass) or "weapon_ld_intranet"
	return wep:GetClass() == class
end

--[[
SuperAdmin peut ouvrir sans tablette (debug / staff).
@param ply Player|nil
@return boolean
]]
function LD_Intranet.CanBypassTablet(ply)
	ply = ply or LocalPlayer()
	return IsValid(ply) and ply:IsSuperAdmin()
end

--[[
Autorise l'ouverture (tablette en main, ou bypass SuperAdmin).
@param ply Player|nil
@return boolean
]]
function LD_Intranet.CanOpen(ply)
	ply = ply or LocalPlayer()
	return LD_Intranet.HoldingTablet(ply) or LD_Intranet.CanBypassTablet(ply)
end

--[[
Ouvre / ferme la tablette intranet.
Joueurs: SWEP requis. SuperAdmin: libre (ex. commande intranet).
]]
function LD_Intranet.Open()
	if LD_Intranet.IsOpen() then
		LD_Intranet.Close()
		return
	end

	if not LD_Intranet.CanOpen() then
		return
	end

	-- Session ouverte sans SWEP (SA) : ne pas auto-fermer au switch d'arme
	local bypassSession = not LD_Intranet.HoldingTablet() and LD_Intranet.CanBypassTablet()

	-- Clearance reelle (keycards via ld_docs), pas une valeur de demo
	local plyClr = 0
	if LD_Docs and LD_Docs.GetPlayerClearance then
		plyClr = LD_Docs.GetPlayerClearance(LocalPlayer()) or 0
	end

	local fr = LDNet.Tablet({
		clearance = plyClr,
		wFrac = 0.88,
		hFrac = 0.90,
		onClose = function()
			FRAME = nil
			LD_Intranet._frame = nil
			LD_Intranet._bypassSession = nil
		end,
		onRemove = function()
			FRAME = nil
			LD_Intranet._frame = nil
			LD_Intranet._bypassSession = nil
		end,
	})
	FRAME = fr
	LD_Intranet._frame = fr
	LD_Intranet._bypassSession = bypassSession or nil

	local host = fr._content

	local app = vgui.Create("DPanel", host)
	app:Dock(FILL)
	app:SetVisible(false)
	app.Paint = function() end

	LDNet.AuthGate(host, {
		charDelay = 0.04,
		hold = 0.15,
		fade = 0.18,
	}, function()
		if not IsValid(app) then return end
		if not LD_Intranet.CanOpen() then
			LD_Intranet.Close()
			return
		end
		openHomeRadial(app)
		app:SetVisible(true)
		app:SetAlpha(0)
		app:AlphaTo(255, 0.12, 0)
	end)
end

-- Fermer si la tablette n'est plus active (sauf session SuperAdmin bypass)
hook.Add("Think", "LD_Intranet.RequireTablet", function()
	if not LD_Intranet.IsOpen() then return end
	if LD_Intranet._bypassSession and LD_Intranet.CanBypassTablet() then return end
	if LD_Intranet.HoldingTablet() then return end
	LD_Intranet.Close()
end)

-- Commandes console: SuperAdmin only
concommand.Add("intranet", function()
	if not LD_Intranet.CanBypassTablet() then return end
	LD_Intranet.Open()
end)
concommand.Add("aros", function()
	if not LD_Intranet.CanBypassTablet() then return end
	LD_Intranet.Open()
end)

