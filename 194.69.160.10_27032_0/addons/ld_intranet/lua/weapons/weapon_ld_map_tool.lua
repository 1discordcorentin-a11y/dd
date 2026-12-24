-- oink.industries
-- lua source: addons/ld_intranet/lua/weapons/weapon_ld_map_tool.lua
if SERVER then AddCSLuaFile() end

local class = "weapon_ld_map_tool"

SWEP.Base = "weapon_base"
SWEP.PrintName = "Cartographie A.R.O.S."
SWEP.Category = "LockDown"
SWEP.Instructions = "Clic gauche : créer. Clic droit : enregistrer le second arrêt. Recharger : ouvrir la carte."
SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.ViewModel = "models/weapons/c_arms_animations.mdl"
SWEP.WorldModel = "models/MaxOfS2D/camera.mdl"
SWEP.UseHands = true
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 5
SWEP.Primary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}
SWEP.Secondary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}

-- Initialise la posture de l’outil.
function SWEP:Initialize()
	self:SetHoldType("camera")
end

-- Ouvre le formulaire sur le client propriétaire.
function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.4)
	if SERVER then
		if game.SinglePlayer() then self:CallOnClient("PrimaryAttack") end
		return
	end
	if not game.SinglePlayer() and not IsFirstTimePredicted() then return end
	local intranet = _G.LD_Intranet
	if intranet and intranet.OpenMapTool then intranet.OpenMapTool(self) end
end

-- Enregistre le second palier sans rouvrir le formulaire.
function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.4)
	if SERVER then
		if game.SinglePlayer() then self:CallOnClient("SecondaryAttack") end
		return
	end
	if not game.SinglePlayer() and not IsFirstTimePredicted() then return end
	local intranet = _G.LD_Intranet
	if intranet and intranet.FinishMapToolLift then intranet.FinishMapToolLift(self) end
end

-- Ouvre la carte sur la touche de rechargement du joueur.
function SWEP:Reload()
	if SERVER then
		local owner = self:GetOwner()
		if game.SinglePlayer() and IsValid(owner) and owner:KeyPressed(IN_RELOAD) then
			self:CallOnClient("Reload")
		end
		return
	end
	if not game.SinglePlayer() and not IsFirstTimePredicted() then return end
	local intranet = _G.LD_Intranet
	if intranet and intranet.OpenMapToolMap then intranet.OpenMapToolMap(self) end
end

if CLIENT then
	local mouseKeys = {MOUSE1 = "Clic gauche", MOUSE2 = "Clic droit"}

	-- Formate le raccourci configuré dans le jeu.
	-- @param command string  @return string
	local function keyLabel(command)
		local binding = input.LookupBinding(command)
		if not binding then return "Non assigné" end
		local key = string.upper(binding)
		return mouseKeys[key] or key
	end

	-- Affiche les trois commandes sous la vue du joueur.
	function SWEP:DrawHUD()
		local ui, intranet = _G.LDUI, _G.LD_Intranet
		if not ui or not intranet or not intranet.CanManageMapLocations(LocalPlayer()) or not intranet.IsModuleEnabled("map") then return end
		local S, C = ui.S, ui.C
		local text = keyLabel("+attack") .. " · Créer un lieu ou un ascenseur   |   "
			.. keyLabel("+attack2") .. " · Second arrêt   |   " .. keyLabel("+reload") .. " · Ouvrir la carte"
		local font = "LD.HUD.Body"
		surface.SetFont(font)
		local textWidth = surface.GetTextSize(text)
		local w, h = math.min(textWidth + S(32), ScrW() - S(32)), S(40)
		local x, y = (ScrW() - w) * 0.5, ScrH() - h - S(24)
		ui.PaintBevel(x, y, w, h, S(8), C.surface, C.border)
		draw.SimpleText(ui.Truncate(text, font, w - S(32)), font, ScrW() * 0.5, y + h * 0.5, C.text,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

if SERVER then
	-- Vérifie le droit de prendre l’outil de cartographie.
	-- @param ply Player  @return boolean
	local function canTakeTool(ply)
		local intranet = _G.LD_Intranet
		return intranet ~= nil and intranet.CanManageMapLocations(ply) and intranet.IsModuleEnabled("map")
	end

	-- Bloque l’obtention de l’outil et laisse les autres armes au gamemode.
	-- @param ply Player  @param weaponClass string  @return boolean|nil
	local function checkAccess(ply, weaponClass)
		if weaponClass == class and not canTakeTool(ply) then return false end
	end

	-- Certains hooks SAM rendent leur décision avant les hooks de l’addon.
	-- @param owner Player
	function SWEP:Equip(owner)
		if canTakeTool(owner) then return end
		timer.Simple(0, function()
			if IsValid(self) and self:GetOwner() == owner and not canTakeTool(owner) then self:Remove() end
		end)
	end
	hook.Add("PlayerGiveSWEP", "LD_Intranet.MapTool", checkAccess)
	hook.Add("PlayerSpawnSWEP", "LD_Intranet.MapTool", checkAccess)
	hook.Add("PlayerCanPickupWeapon", "LD_Intranet.MapTool", function(ply, weapon)
		if IsValid(weapon) then return checkAccess(ply, weapon:GetClass()) end
	end)
end

