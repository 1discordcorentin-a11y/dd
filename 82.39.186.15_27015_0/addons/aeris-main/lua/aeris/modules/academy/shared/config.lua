-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/academy/shared/config.lua
Aeris.Academy.Config = {
	BoardClass = "ent_aeris_blackboard",
	Model = "models/aeris/academie/tableau.mdl",
	ChalkModel = "models/aeris/academie/craie.mdl",
	BrushModel = "models/aeris/academie/brosse.mdl",
	SurfaceMaterial = "models/aeris/academie/ardoise",

	Surface = {width = 224, height = 84, depth = 2.2},
	Canvas = {width = 4096, height = 1536},
	FloorHeight = 75,

	UseDistance = 220,
	WatchDistance = 1500,
	ForgetDistance = 2000,
	ClassDistance = 700,

	Colors = {
		{name = "Blanc", color = Color(244, 243, 236)},
		{name = "Jaune", color = Color(252, 226, 120)},
		{name = "Rouge", color = Color(244, 128, 134)},
		{name = "Bleu", color = Color(132, 198, 246)},
		{name = "Vert", color = Color(150, 222, 146)},
		{name = "Orange", color = Color(248, 178, 104)},
		{name = "Violet", color = Color(204, 166, 238)},
		{name = "Brun", color = Color(196, 152, 118)},
	},
	ChalkSizes = {12, 20, 36, 7},
	BrushSizes = {80, 150, 270},
	TextSizes = {7, 11, 18, 4.6, 27},
	PlayerSizes = 3,

	MaxText = 200,
	MaxTextLines = 12,
	MaxStrokePoints = 500,
	MaxOps = 8000,
	MaxPoints = 160000,

	PointsPerSecond = 140,
	PointsBurst = 420,
	MessagesPerSecond = 14,
	MessagesBurst = 28,

	SaveDelay = 3,
	PageSize = 200,
	ArchivesPerBoard = 10,
	LessonsPerTeacher = 12,

	Sessions = {
		{id = "course", name = "Cours", short = "Cours", hint = "Leçon en classe", icon = "lecon"},
		{id = "practical", name = "Cours pratique", short = "Pratique", hint = "Sur le terrain", icon = "main"},
		{id = "expedition", name = "Expédition", short = "Expédition", hint = "Sortie dans la région", icon = "enquete"},
	},
	PresenceDelay = 30 * 60,
	RegisterLimit = 100,
	RegisterSorts = {"Plus récents", "Nom", "Présences"},
	SearchLength = 40,

	RaiseHandCooldown = 20,
	LessonDelay = 1.1,

	Quiz = {
		Durations = {15, 20, 30, 45},
		MinDuration = 10,
		MaxDuration = 60,
		RevealDelay = 5,
		MaxQuestions = 10,
		MaxQuestionLength = 120,
		MaxAnswerLength = 40,
		SpeedBonus = 5,
		GoodAnswer = 10,
	},
}

Aeris.Academy.MODE_LOCKED = 0
Aeris.Academy.MODE_CHALK = 1
Aeris.Academy.MODE_FREE = 2

Aeris.Academy.KIND_CHALK = 1
Aeris.Academy.KIND_BRUSH = 2
Aeris.Academy.KIND_TEXT = 3

local CHALK_TINT = 0.6
local PLAYER_COLORS = #Aeris.Academy.Config.Colors

Aeris.Academy.PLAYER_COLORS = PLAYER_COLORS

local function loadTypeColors()
	local tColors = Aeris.Academy.Config.Colors
	if #tColors > PLAYER_COLORS then return end

	Aeris.Academy.TypeColors = {}
	for sType, tType in SortedPairs(Aeris.Config.PokemonTypes) do
		local cType = tType.color1
		tColors[#tColors + 1] = {
			type = sType,
			color = Color(
				Lerp(CHALK_TINT, cType.r, 255),
				Lerp(CHALK_TINT, cType.g, 255),
				Lerp(CHALK_TINT, cType.b, 255)
			),
		}
		Aeris.Academy.TypeColors[sType] = #tColors
	end
end

hook.Add("Aeris:Loaded", "aeris/academy/type-colors", loadTypeColors)
if Aeris.Config and Aeris.Config.PokemonTypes then loadTypeColors() end

function Aeris.Academy:GetName(pPlayer)
	return pPlayer:getDarkRPVar("rpname") or pPlayer:Nick()
end

function Aeris.Academy:IsTeacher(pPlayer)
	return pPlayer:GetNWBool("AerisAcademyTeacher", false)
end

function Aeris.Academy:HasDiploma(pPlayer, iSlot)
	return pPlayer:GetNWBool("AerisAcademyDiploma" .. (iSlot or pPlayer:GetCharacterSlot() or 0), false)
end

function Aeris.Academy:CanManage(pPlayer)
	return self:IsTeacher(pPlayer) or Aeris:IsStaff(pPlayer)
end

function Aeris.Academy:HasChalk(pPlayer)
	return pPlayer:GetNWBool("AerisAcademyChalk", false)
end

function Aeris.Academy:CanWrite(pPlayer, eBoard)
	if self:CanManage(pPlayer) then return true end

	local iMode = eBoard:GetMode()

	return iMode == self.MODE_FREE or iMode == self.MODE_CHALK and self:HasChalk(pPlayer)
end

function Aeris.Academy:IsNearBoard(pPlayer, eBoard)
	local vLocal = eBoard:WorldToLocal(pPlayer:EyePos())
	local tSurface, fDistance = self.Config.Surface, self.Config.UseDistance

	return vLocal.x > 0
		and vLocal.x < fDistance
		and math.abs(vLocal.y) < tSurface.width / 2 + fDistance / 2
		and math.abs(vLocal.z) < fDistance
end

