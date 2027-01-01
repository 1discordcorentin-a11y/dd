-- oink.industries
-- lua source: addons/avdrones/lua/avdrones/config/avdrones.lua
AVDrones.Config = {}

AVDrones.Config.SelectedLanguage = "en" -- "en", "fr", "es", "de", "ru" and "ua"

-- Here you can enable modules, but there is no module available at the moment, except for darkrp
AVDrones.Config.EnabledModules = {

	-- These parameters are for gamemode support. Unless you have multiple gamemode running at the same time
	-- on the same server, you should always have only one of them to 'true'
	
	darkrp = false,
	basewar = false, -- Not implemented, it's for example purpose only
	ttt = false -- Not implemented, it's for example purpose only

	-- Here should go the other modules
}

-- The drone controller is a SWEP
AVDrones.Config.Controller = {

	Slot = 2, -- Slot in the weapon selection menu, starts with 0
	SlotPos = 3 -- Position in the slot, should be in the range 0-128
}

-- The drone is an ENTITY
AVDrones.Config.Drone = {

	CanPlayersPickupWithGravGun = true, -- Turn to 'false' to prevent people to pickup the drone with their gravity gun
	CanPlayersPickupWithGravGunWhenActive = false, -- Turn to 'true' to be able to pickup the drone with the gravity gun WHEN ACTIVE
	OnlyAllowOwnerToLink = true, -- If 'true', only the one who spawned it can link his controller
	EnableSound = true, -- Enable/Disable the sound of the drones

	Transporter = {
		CanPlayersPickupItemWithGravGun = true, -- Turn to 'false' to prevent people to use their gravity gun on grabbed entities

		UseFilterSystem = false, -- Will still use a rope but it will be much more stable, you'll need to add your entities in the AllowedEntities array below

		-- AllowedEntities will only work if UseFilterSystem is true
		AllowedEntities = {"spawned_weapon", "spawned_shipment"}

	}
}

AVDrones.Config.Energy = {
	Enabled = true,
	LossPerTick = 0.1
}

AVDrones.Config.Jammer = {
	MaxSignalLoss = 1
}

if CLIENT then
	-- The HUD is only visible when you control the drone,
	-- If you have some conflict with your own HUD, try to change the X and Y offset
	AVDrones.Config.Hud = {

		Disable = false,
		OffsetX = ScrW() - 255,
		OffsetY = 5,
		Weight = 250
	}
end

