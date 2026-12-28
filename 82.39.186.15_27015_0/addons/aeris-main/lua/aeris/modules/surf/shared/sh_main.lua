-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/surf/shared/sh_main.lua
local Surf = Aeris.Surf
local CFG = Surf.Config

local NW_BOARD = "Aeris.Surf.Board"
local FOLDER = "aeris/surf/"
local QUEST_RARITY = 5

Surf.NW_BOARD = NW_BOARD
Surf.Boards = {}

local function register(board)
	board.path = FOLDER .. board.texture .. ".png"
	board.icon = FOLDER .. board.texture .. "_icone.png"
	Surf.Boards[board.class] = board

	Aeris.Items[board.class] = {
		name = board.name,
		icon = board.icon,
		color = board.color,
		rarity = 2,
		description = "Une planche de surf pour la mer. Utilisez-la dans l'eau pour monter dessus ou la ranger. "
			.. "Espace : sauter.",
		category = "equipables",
		useType = "surfboard",
	}
end

for _, board in ipairs(CFG.Boards) do register(board) end

for _, board in ipairs(CFG.QuestBoards) do
	register(board)
	local item = Aeris.Items[board.class]
	item.rarity = QUEST_RARITY
	item.preventDrop = true
	item.description = item.description .. " Récompense de quête, introuvable en magasin."
end

Aeris.Inventory.Config.UseTypeAllowedCharacter["surfboard"] = "trainer"

Aeris.Inventory.Config.UseTypes["surfboard"] = function(ply, item)
	Surf:Toggle(ply, item.classname)

	return false
end

function Surf:GetBoard(ply)
	return self.Boards[ply:GetNWString(NW_BOARD)]
end

function Surf:GetSeaLevel()
	return Aeris.Waves.Config.SeaLevels[game.GetMap()]
end

function Surf:IsAfloat(ply)
	if not self:GetBoard(ply) then return false end

	local level = self:GetSeaLevel()

	return level ~= nil and math.abs(ply:GetPos().z - level - CFG.DeckHeight) < CFG.SnapHeight
end

