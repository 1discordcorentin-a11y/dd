-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/evolution/shared/scene.lua
Aeris.Evolution.Scene = Aeris.Evolution.Scene or {}

local SCENE = Aeris.Evolution.Scene

SCENE.Config = {
	Coat = 0.9,
	Fill = 1.7,
	Morph = 2.9,
	Burst = 5,
	Peel = 1.15,
	CryDelay = 0.45,
	Duration = 8,
	Tail = 1.4,
	ModelDelay = 0.3,
	Swaps = {0.2, 0.36, 0.5, 0.62, 0.72, 0.8, 0.87, 0.93, 0.98},
	SkipDelay = 1,
	HoverHeight = 120,
	MaxDrift = 120,
	ViewDistance = 5000,
	DetailDistance = 1800,
	DetailedScenes = 3,
	ImageFolder = "aeris/evolution/",
	Images = {"ruban", "cercle", "sceau", "onde", "rayons", "halo", "etoile", "bruit"},
	Sounds = {Rise = "aeris/evolution/montee.ogg", Burst = "aeris/evolution/eclat.ogg"},
	SoundLevel = 80,
	Effects = {
		Aura = 1,
		Gather = 80,
		Rise = 46,
		Sparkle = 26,
		Ribbons = {5, 13},
		RibbonStart = {0.3, 1.2},
		RibbonLife = 1,
		RibbonReach = 1,
		RibbonWidth = 1,
		BurstRibbons = 9,
		Sparks = 90,
		SparkForce = 1,
		Petals = 34,
	},
}

SCENE.Switch = {
	Coat = 0,
	Fill = 0.45,
	Morph = 0.45,
	Burst = 1.3,
	Peel = 0.5,
	CryDelay = 0.1,
	Duration = 2,
	Tail = 0.5,
	Swaps = {0.5},
	SkipDelay = 2,
	Sounds = {Rise = "aeris/evolution/pc_montee.ogg", Burst = "aeris/evolution/pc_eclat.ogg"},
	SoundLevel = 65,
	Effects = {
		Aura = 0.6,
		Gather = 26,
		Rise = 24,
		Sparkle = 12,
		Ribbons = {6, 6},
		RibbonStart = {0, 0.2},
		RibbonLife = 0.6,
		RibbonReach = 0.6,
		RibbonWidth = 0.6,
		BurstRibbons = 3,
		Sparks = 18,
		SparkForce = 0.4,
		Petals = 0,
	},
}

local CFG = SCENE.Config
local NW_END = "Aeris.Evolution.SceneEnd"
local SWIM_LEVEL = 2

SCENE.NW_END = NW_END

function SCENE:IsActive(ply)
	return ply:GetNWFloat(NW_END) > CurTime()
end

local function isFloating(ply)
	if ply:OnGround() then return false end
	if ply:WaterLevel() >= SWIM_LEVEL or ply:GetIsFlying() then return true end

	local origin = ply:GetPos()

	return util.TraceEntity({
		start = origin,
		endpos = origin - Vector(0, 0, CFG.HoverHeight),
		filter = ply,
		mask = MASK_PLAYERSOLID,
	}, ply).Hit == false
end

SCENE.IsFloating = isFloating

hook.Add("StartCommand", "aeris/evolution/hold-still", function(ply, cmd)
	if not SCENE:IsActive(ply) then return end

	if SERVER then SCENE:ReadSkip(ply, cmd) end
	cmd:ClearMovement()
	cmd:SetButtons(CLIENT and bit.band(cmd:GetButtons(), IN_JUMP) or 0)
end)

hook.Add("Move", "aeris/evolution/hold-still", function(ply, mv)
	if not SCENE:IsActive(ply) then return end

	local isHeld = isFloating(ply)
	mv:SetVelocity(Vector(0, 0, isHeld and 0 or math.min(mv:GetVelocity().z, 0)))
	if isHeld then return true end
end)

