-- oink.industries
-- lua source: @militaryrp/entities/weapons/mrp_gameroom_tool/shared.lua
SWEP.PrintName = "OUTIL SALLE DE JEU"
SWEP.Author = "Paradox MilitaryRP"
SWEP.Instructions = "Clic G : Poser · Clic D : Choisir / Déplacer · Molette : Pivoter · R : Retirer"
SWEP.Category = "Paradox MilitaryRP"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/c_toolgun.mdl"
SWEP.WorldModel = "models/weapons/w_toolgun.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 54
SWEP.HoldType = "revolver"

SWEP.Slot = 5
SWEP.SlotPos = 12
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

ParadoxMRP = ParadoxMRP or {}
ParadoxMRP.GameRoomTool = ParadoxMRP.GameRoomTool or {}

local Tool = ParadoxMRP.GameRoomTool

Tool.WEAPON_CLASS = "mrp_gameroom_tool"
Tool.NET_ACTION = "ParadoxMRP:GameRoomToolAction"
Tool.NET_RESULT = "ParadoxMRP:GameRoomToolResult"
Tool.PRIVILEGE = "paradoxrp:persistence"
Tool.Action = {SPAWN = 0, MOVE = 1, DELETE = 2, SAVE = 3}
Tool.ACTION_BITS = 2
Tool.MAX_DIST = 600
Tool.MAX_DIST_SQR = Tool.MAX_DIST * Tool.MAX_DIST
Tool.MAX_COORD = 16384
Tool.YAW_STEP = 15
Tool.YAW_FINE_STEP = 1

local function slot(theme, label, skin)
local path = "models/tragamonedas_casino/"

return {
id = "slot_" .. theme,
class = "traga_" .. theme,
label = "Machine à sous · " .. label,
category = "Casino",
skin = skin,
model = path .. "maquina.mdl",
parts = {
{model = path .. "adorno_" .. theme .. ".mdl", pos = Vector(0, 0, 0), ang = Angle(0, 0, 0)},
{model = path .. "banqueta.mdl", pos = Vector(0, -33, 0), ang = Angle(0, 0, 0)},
{model = path .. "palanca_" .. theme .. ".mdl", pos = Vector(19.6, -6, 39), ang = Angle(0, 0, 14)},
},
mins = Vector(-30, -44, 0),
maxs = Vector(30, 16, 80),
}
end

local function pool(cloth, label)
return {
id = "pool_" .. cloth,
class = "pool_mesa",
label = "Billard · " .. label,
category = "Billards",
skin = cloth - 1,
cfg = {tela = cloth},
model = "models/pool_bar/mesa.mdl",
mins = Vector(-58, -38, 0),
maxs = Vector(58, 38, 32),
}
end

local function chess(style, label)
return {
id = "chess_" .. style,
class = "ajedrez_mesa",
label = "Échecs · " .. label,
category = "Échecs",
skin = style - 1,
cfg = {estilo = style},
model = "models/ajedrez_clasico/mesa.mdl",
parts = {
{model = "models/ajedrez_clasico/tablero.mdl", pos = Vector(0, 0, 30), ang = Angle(0, 0, 0), skin = style - 1},
},
mins = Vector(-34, -44, 0),
maxs = Vector(34, 44, 34),
}
end

local function gameTable(class, label, category, model, mins, maxs)
return {id = class, class = class, label = label, category = category, model = model, mins = mins, maxs = maxs}
end



Tool.Catalog = {
slot("clasica", "Lucky Sevens", 1),
slot("egipto", "Égypte", 2),
slot("navidad", "Noël", 0),
slot("piratas", "Pirates", 3),
slot("zombies", "Zombies", 4),
gameTable("ruleta_mesa", "Roulette", "Casino", "models/ruleta_casino/mesa.mdl",
Vector(-82, -44, 0), Vector(82, 44, 57)),
gameTable("blackjack_mesa", "Blackjack", "Casino", "models/blackjack_casino/mesa.mdl",
Vector(-72, -36, 0), Vector(72, 64, 72)),
gameTable("poker_mesa", "Poker", "Casino", "models/poker_texas/mesa.mdl",
Vector(-94, -38, 0), Vector(94, 38, 33)),
pool(1, "tapis vert"),
pool(2, "tapis bleu"),
pool(3, "tapis bordeaux"),
pool(4, "tapis camel"),
chess(1, "bois"),
chess(2, "marbre"),
chess(3, "tournoi"),
gameTable("magnate_mesa", "Magnate", "Jeux de société", "models/magnate_juego/mesa.mdl",
Vector(-64, -64, 0), Vector(64, 64, 35)),
gameTable("isla_mesa", "Embershore", "Jeux de société", "models/isla_brava/mesa.mdl",
Vector(-60, -60, 0), Vector(60, 60, 32)),
gameTable("lastcard_mesa", "Last Card", "Jeux de société", "models/last_card/mesa.mdl",
Vector(-64, -64, 0), Vector(64, 64, 31)),
}

local function isRegistered(entry)
return scripted_ents.GetStored(entry.class) ~= nil
end

function Tool.GetEntry(id)
for _, entry in ipairs(Tool.Catalog) do
if entry.id == id and isRegistered(entry) then return entry end
end
end


function Tool.GetEntryForEntity(ent)
local class, skin = ent:GetClass(), ent:GetSkin()
local found

for _, entry in ipairs(Tool.Catalog) do
if entry.class == class then
if entry.skin == skin then return entry end

found = found or entry
end
end

return found
end

function Tool.IsFinite(value)
return value == value and math.abs(value) <= Tool.MAX_COORD
end

function Tool.CanManage(ply)
if CLIENT then return ParadoxMRP.Access.HasPrivilege(ply, Tool.PRIVILEGE) == true end

return ply:IsFullyAuthenticated() and Paradox.Persistence.CanManage(ply) == true
end

function SWEP:Initialize()
self:SetHoldType(self.HoldType)
end

