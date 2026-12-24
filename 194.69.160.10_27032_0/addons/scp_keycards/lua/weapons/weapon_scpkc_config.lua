-- oink.industries
-- lua source: addons/scp_keycards/lua/weapons/weapon_scpkc_config.lua
AddCSLuaFile()

SWEP.PrintName = "Configurateur keycards"
SWEP.Category = "SCP - Keycards"
SWEP.Author = "LockDown"
SWEP.Instructions = "LMB: appliquer · RMB: effacer · R: copier · Menu: panneau config"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

SWEP.Slot = 5
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModel = "models/weapons/c_toolgun.mdl"
SWEP.WorldModel = "models/weapons/w_toolgun.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 54

local ACTION_CD = 0.45

function SWEP:Initialize()
	self:SetHoldType("pistol")
	self._reloadHeld = false
	self._fontsReady = false
end

local function IsAdmin(ply)
	return SCPKC and SCPKC.Config and SCPKC.Config.IsAdmin(ply)
end

function SWEP:CanAction(which)
	local now = CurTime()
	if which == "primary" then
		if now < self:GetNextPrimaryFire() then return false end
		self:SetNextPrimaryFire(now + ACTION_CD)
		self:SetNextSecondaryFire(now + ACTION_CD)
	else
		if now < self:GetNextSecondaryFire() then return false end
		self:SetNextSecondaryFire(now + ACTION_CD)
		self:SetNextPrimaryFire(now + ACTION_CD)
	end
	return true
end

function SWEP:PrimaryAttack()
	if not self:CanAction("primary") then return end
	if not IsFirstTimePredicted() then return end

	local ply = self:GetOwner()
	if not IsValid(ply) or not IsAdmin(ply) then return end
	if not CLIENT then return end

	local ent = SCPKC.FindTarget(ply, nil, true)
	if not IsValid(ent) then
		SCPKC.OpenConfigMenu()
		return
	end
	SCPKC.SendApply(ent)
end

function SWEP:SecondaryAttack()
	if not self:CanAction("secondary") then return end
	if not IsFirstTimePredicted() then return end

	local ply = self:GetOwner()
	if not IsValid(ply) or not IsAdmin(ply) then return end
	if not CLIENT then return end

	local ent = SCPKC.FindTarget(ply, nil, true)
	if IsValid(ent) then
		SCPKC.SendClear(ent)
	end
end

function SWEP:DoReloadAction()
	local now = CurTime()
	if self._nextReload and now < self._nextReload then return end
	self._nextReload = now + ACTION_CD

	local ply = self:GetOwner()
	if not IsValid(ply) or not IsAdmin(ply) then return end

	local ent = SCPKC.FindTarget(ply, nil, true)
	if IsValid(ent) then
		SCPKC.CopyFromEntity(ent)
	else
		SCPKC.OpenConfigMenu()
	end
end

-- Reload() is called every tick while R is held — edge-trigger in Think instead
function SWEP:Reload() end

function SWEP:Think()
	if not CLIENT then return end

	local ply = self:GetOwner()
	if not IsValid(ply) or ply ~= LocalPlayer() then return end

	local down = ply:KeyDown(IN_RELOAD)
	if down and not self._reloadHeld then
		self._reloadHeld = true
		if IsAdmin(ply) then
			self:DoReloadAction()
		end
	elseif not down then
		self._reloadHeld = false
	end
end

if CLIENT then
	function SWEP:DrawHUD()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local st = SCPKC.GetConfigState()
		-- Cache cible ~10 Hz (évite FindInSphere chaque frame)
		local now = RealTime()
		if not self._hudCacheT or now >= self._hudCacheT then
			self._hudCacheT = now + 0.1
			self._hudEnt = SCPKC.FindTarget(ply, nil, true)
		end
		local ent = self._hudEnt

		local x, y = ScrW() * 0.5, ScrH() * 0.78

		local target = "aucune"
		local targetCol = Color(220, 80, 80)
		if IsValid(ent) then
			local id = ent:MapCreationID()
			local cls = ent:GetClass()
			if SCPKC.IsClientBrushProxy and SCPKC.IsClientBrushProxy(cls) then
				cls = "brush"
			end
			target = string.format("%s #%d", cls, (id and id >= 0) and id or ent:EntIndex())
			if SCPKC.IsConfigured(ent) then
				target = target .. " · LOCK"
			end
			targetCol = color_white
		else
			self._hudEnt = nil
		end

		local accreds = {}
		for id, on in pairs(st.accreds or {}) do
			if on and SCPKC.AccredById[id] then
				accreds[#accreds + 1] = SCPKC.AccredById[id].name
			end
		end

		if not self._fontsReady then
			local ui = rawget(_G, "LDUI")
			if istable(ui) and ui.CreateFonts then
				ui.CreateFonts()
				self._fontsReady = true
			end
		end
		local font = self._fontsReady and "LD.Small" or "DermaDefault"

		draw.SimpleText("Cible: " .. target, font, x, y, targetCol, TEXT_ALIGN_CENTER)
		draw.SimpleText(("Preset: LVL %d%s"):format(st.level or 0, st.hackBlock and " · HACK BLOCK" or ""), font, x, y + 16, Color(196, 168, 140), TEXT_ALIGN_CENTER)
		if #accreds > 0 then
			draw.SimpleText(table.concat(accreds, ", "), font, x, y + 32, Color(200, 200, 200), TEXT_ALIGN_CENTER)
		end
	end
end

