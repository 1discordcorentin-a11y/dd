-- oink.industries
-- lua source: addons/w4_-_props_&_components_2860618104/lua/autorun/photon/library/auto/w4nou_pmv_fr.lua
AddCSLuaFile()

local rows = 6
local cols = 49

local letterCoords = {}
letterCoords.A = {{1, 7}, {1, 6}, {1, 5}, {1, 4}, {1, 3}, {1, 2}, {2, 1}, {2, 5}, {3, 1}, {3, 5},{4, 1}, {4, 5}, {5, 2}, {5, 3}, {5, 4}, {5, 5}, {5, 6}, {5, 7}}
letterCoords.B = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 1}, {2, 4}, {2, 7}, {3, 1}, {3, 4}, {3, 7},{4, 1}, {4, 4}, {4, 7}, {5, 2}, {5, 3}, {5, 5}, {5, 6}}
letterCoords.C = {{1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {2, 1}, {2, 7}, {3, 1}, {3, 7}, {4, 1}, {4, 7}, {5, 2}, {5, 6}}
letterCoords.D = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 1}, {2, 7}, {3, 1}, {3, 7}, {4, 2}, {5, 3}, {5, 4}, {5, 5}, {4, 6}}
letterCoords.E = {{1, 1}, {2, 1}, {3, 1},{4, 1},{5, 1}, {1, 2}, {1, 3}, {1, 4}, {2, 4}, {3, 4},{4, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 7}, {3, 7},{4, 7},{5, 7}}
letterCoords.F = {{1, 1}, {2, 1}, {3, 1},{4, 1}, {5, 1},{1, 2}, {1, 3}, {1, 4}, {2, 4}, {3, 4}, {4, 4}, {1, 5}, {1, 6}, {1, 7}}
letterCoords.G = {{1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {2, 1}, {2, 7}, {3, 1}, {3, 7}, {4, 1}, {4, 7}, {4, 4},{5, 2}, {5, 6}, {5, 5}, {3, 4}}
letterCoords.H = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 4},{3, 4},{4, 4}, {5, 1}, {5, 2}, {5, 3}, {5, 4}, {5, 5}, {5, 6}, {5, 7}}
letterCoords.I = {{2, 1}, {3, 1}, {4, 1}, {3, 2}, {3, 3}, {3, 4}, {3, 5}, {3, 6}, {3, 7}, {2, 7}, {4, 7}}
letterCoords.J = {{1, 8 - 3}, {1, 8 - 2}, {2, 8 - 1}, {3, 8 - 2}, {3, 8 - 3}, {3, 8 - 4}, {3, 8 - 5}, {3, 8 - 6}, {3, 8 - 7}, {2, 8 - 7}, {4, 8 - 7}}
letterCoords.K = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 4}, {3, 3}, {3, 5},{4, 2}, {5, 1},{4, 6}, {5, 7}}
letterCoords.L = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 7}, {3, 7}, {4, 7}, {5, 7}}
letterCoords.M = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 2}, {3, 3}, {4, 2}, {5, 1}, {5, 2}, {5, 3}, {5, 4}, {5, 5}, {5, 6}, {5, 7}}
letterCoords.N = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 3}, {3, 4}, {4, 5}, {5, 1}, {5, 2}, {5, 3}, {5, 4}, {5, 5}, {5, 6}, {5, 7}}
letterCoords.O = {{1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {2, 1}, {2, 7},{3, 1}, {3, 7},{4, 1}, {4, 7}, {5, 2}, {5, 3}, {5, 4}, {5, 5}, {5, 6}}
letterCoords.P = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 1}, {2, 4}, {3, 1},{4, 1}, {5, 2}, {5, 3}, {4, 4},{3, 4}}
letterCoords.Q = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {2, 1}, {2, 4}, {3, 1}, {3, 2}, {3, 3}, {3, 4}, {3, 5}, {3, 6}, {3, 7},}
letterCoords.R = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {1, 7}, {2, 1}, {2, 4}, {3, 1},{4, 1}, {5, 2}, {5, 3}, {4, 4},{3, 4}, {2, 5}, {3, 6},{4, 7}}
letterCoords.S = {{1, 2},{1, 3},{1, 6},{2, 1},{3, 1},{4, 4},{2, 4},{3, 4},{4, 4},{2, 7},{3, 7},{4, 7},{5, 6},{5, 5},{4, 1},{5, 2},}
letterCoords.T = {{1, 1}, {2, 1}, {3, 1},{4, 1}, {5, 1}, {3, 2}, {3, 3}, {3, 4}, {3, 5}, {3, 6}, {3, 7}}
letterCoords.U = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {2, 7}, {3, 7},{4, 7}, {5, 1}, {5, 2}, {5, 3}, {5, 4}, {5, 5}, {5, 6}}
letterCoords.V = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {2, 6}, {3, 7}, {4, 6}, {5, 5}, {5, 4}, {5, 3}, {5, 2}, {5, 1}}
letterCoords.W = {{1, 8 - 1}, {1, 8 - 2}, {1, 8 - 3}, {1, 8 - 4}, {1, 8 - 5}, {1, 8 - 6}, {1, 8 - 7}, {2, 8 - 2}, {3, 8 - 3}, {4, 8 - 2}, {5, 8 - 1}, {5, 8 - 2}, {5, 8 - 3}, {5, 8 - 4}, {5, 8 - 5}, {5, 8 - 6}, {5, 8 - 7}}
letterCoords.X = {{1, 1}, {1, 2}, {1, 7}, {1, 6}, {2, 3}, {2, 5}, {3, 4}, {4, 3}, {4, 5}, {5, 1}, {5, 2}, {5, 6}, {5, 7}}
letterCoords.Y = {{1, 1}, {5, 1}, {1, 2}, {5, 2}, {1, 3}, {5, 3}, {2, 4},{4, 4}, {3, 5}, {3, 6}, {3, 7}}
letterCoords.Z = {{1, 1}, {2, 1}, {3, 1},{4, 1}, {5, 1}, {5, 2}, {4, 3}, {3, 4}, {2, 5}, {1, 6}, {1, 7}, {2, 7}, {3, 7},{4, 7},{5, 7}}
letterCoords["<"] = {{1, 4}, {2, 3}, {2, 5}, {3, 2}, {3, 6}, {4, 1},  {4, 7}}
letterCoords[">"] = {{5, 4}, {4, 3}, {4, 5}, {3, 2}, {3, 6}, {2, 1},  {2, 7}}
letterCoords["-"] = { {2, 4}, {3, 4}, {4, 4}}

local function letterToCoords(letter) return table.Copy(letterCoords[letter]) end
local function letterToGrid(letter, x)
	if letter == ' ' then return {width = 0} end
	if letter == '|' then return {width = 1} end

	if not x then x = 0 end
	local width = 0

	local nodes = letterToCoords(letter)
	if not nodes then return false end

	local out = {}
	for _, node in ipairs(nodes) do
		width = math.max(node[1], width)
		node[1] = node[1] + x
		node[2] = node[2] - 1
		if node[1] <= (cols + 1) and node[2] <= rows then
			table.insert(out, node)
		end
	end
	out.width = width

	return out
end
local function wordToGrid(word, x, gap)
	if not x then x = 0 end
	if not gap then gap = 0 end

	local coords = {}
	for i = 1, #word do
		local nodes = letterToGrid(word[i], x)
		if nodes then
			x = x + nodes.width + gap
			nodes.width = nil
			table.Add(coords, nodes)
		end
	end

	return coords
end

local A = "AMBER"
local function wordToSection(word, gap)
	local coords = wordToGrid(word, x, gap, max)
	for id, coord in ipairs(coords) do
		coords[id] = {(coord[2] * (cols + 1)) + coord[1], A}
	end

	return coords
end


local name = "PMV FR"
local COMPONENT = {}
COMPONENT.Model = "models/w4nou/pmv_fr.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = {}
COMPONENT.NotLegacy = true
COMPONENT.ColorInput = 0
COMPONENT.Category = "Interior"
COMPONENT.DefaultColors = {}

COMPONENT.Meta = {
	main = {
		AngleOffset = 90,
		W = 1,
		H = 1,
		Sprite = "sprites/emv/circular_src",
		Scale = 0.075,
		WMult = 0.075,
	},
}

local test = 6

COMPONENT.Positions = {}
for row = 0, rows do
    for col = 0, cols do
		if col > 39 then
            table.insert(COMPONENT.Positions, {Vector(19.575- (col * 0.775) - 0.135 - 0.135 - 0.135- 0.135- 0.135- 0.135 - 0.135 - 0.135, 2.25 , 3.05 - (row * 1.025)), Angle(0, 180, 0), "main"})
	    elseif col > 34 then
            table.insert(COMPONENT.Positions, {Vector(19.575- (col * 0.775) - 0.135 - 0.135 - 0.135- 0.135- 0.135 - 0.135- 0.135, 2.25 , 3.05 - (row * 1.025)), Angle(0, 180, 0), "main"})
		elseif col > 29 then
            table.insert(COMPONENT.Positions, {Vector(19.575- (col * 0.775) - 0.135 - 0.135 - 0.135- 0.135- 0.135- 0.135, 2.25 , 3.05 - (row * 1.025)), Angle(0, 180, 0), "main"})
	    elseif col > 24 then
            table.insert(COMPONENT.Positions, {Vector(19.575- (col * 0.775) - 0.135 - 0.135 - 0.135- 0.135- 0.135, 2.25 , 3.05 - (row * 1.025)), Angle(0, 180, 0), "main"})
        elseif col > 19 then
            table.insert(COMPONENT.Positions, {Vector(19.575- (col * 0.775) - 0.135 - 0.135 - 0.135- 0.135, 2.25 , 3.05 - (row * 1.025)), Angle(0, 180, 0), "main"})
	    elseif col > 14 then
            table.insert(COMPONENT.Positions, {Vector(19.575- (col * 0.775) - 0.135- 0.135- 0.135, 2.25 , 3.05 - (row * 1.025)), Angle(0, 180, 0), "main"})
	    elseif col > 9 then
            table.insert(COMPONENT.Positions, {Vector(19.575- (col * 0.775) - 0.135- 0.135, 2.25 , 3.05 - (row * 1.025)), Angle(0, 180, 0), "main"})
        elseif col > 4 then
            table.insert(COMPONENT.Positions, {Vector(19.575- (col * 0.775) - 0.135, 2.25 , 3.05 - (row * 1.025)), Angle(0, 180, 0), "main"})
        else
            table.insert(COMPONENT.Positions, {Vector(19.575- (col * 0.775), 2.25 , 3.05 - (row * 1.025)), Angle(0, 180, 0), "main"})
        end
    end
end

COMPONENT.Sections = {["auto_internet_arrowboardmed"] = {{}}}

for i = 1, #COMPONENT.Positions do
	COMPONENT.Sections.auto_internet_arrowboardmed[1][i] = {i, A}
end

COMPONENT.Sections.auto_internet_arrowboardmed[2] = wordToSection("HAAGRAH")
COMPONENT.Sections.auto_internet_arrowboardmed[3] = wordToSection("PATROUI|LLE")
COMPONENT.Sections.auto_internet_arrowboardmed[4] = wordToSection("GENDARMERI|E||||||SUI|VEZ-MOI||||||")
COMPONENT.Sections.auto_internet_arrowboardmed[5] = wordToSection("ENDARMERI|E||||||SUI|VEZ-MOI||||||G")
COMPONENT.Sections.auto_internet_arrowboardmed[6] = wordToSection("NDARMERI|E||||||SUI|VEZ-MOI||||||GE")
COMPONENT.Sections.auto_internet_arrowboardmed[7] = wordToSection("DARMERI|E||||||SUI|VEZ-MOI||||||GEN")
COMPONENT.Sections.auto_internet_arrowboardmed[8] = wordToSection("ARMERI|E||||||SUI|VEZ-MOI||||||GEND")
COMPONENT.Sections.auto_internet_arrowboardmed[9] = wordToSection("RMERI|E||||||SUI|VEZ-MOI||||||GENDA")
COMPONENT.Sections.auto_internet_arrowboardmed[10] = wordToSection("MERI|E||||||SUI|VEZ-MOI||||||GENDAR")
COMPONENT.Sections.auto_internet_arrowboardmed[11] = wordToSection("ERI|E||||||SUI|VEZ-MOI||||||GENDARM")
COMPONENT.Sections.auto_internet_arrowboardmed[12] = wordToSection("RI|E||||||SUI|VEZ-MOI||||||GENDARME")
COMPONENT.Sections.auto_internet_arrowboardmed[13] = wordToSection("I|E||||||SUI|VEZ-MOI||||||GENDARMER")
COMPONENT.Sections.auto_internet_arrowboardmed[14] = wordToSection("E||||||SUI|VEZ-MOI||||||GENDARMERI|")
COMPONENT.Sections.auto_internet_arrowboardmed[15] = wordToSection("||||||SUI|VEZ-MOI||||||GENDARMERI|E")
COMPONENT.Sections.auto_internet_arrowboardmed[16] = wordToSection("SUI|VEZ-MOI||||||GENDARMERI|E||||||")
COMPONENT.Sections.auto_internet_arrowboardmed[17] = wordToSection("UI|VEZ-MOI||||||GENDARMERI|E||||||S")
COMPONENT.Sections.auto_internet_arrowboardmed[18] = wordToSection("I|VEZ-MOI||||||GENDARMERI|E||||||SU")
COMPONENT.Sections.auto_internet_arrowboardmed[19] = wordToSection("VEZ-MOI||||||GENDARMERI|E||||||SUI|")
COMPONENT.Sections.auto_internet_arrowboardmed[20] = wordToSection("EZ-MOI||||||GENDARMERI|E||||||SUI|V")
COMPONENT.Sections.auto_internet_arrowboardmed[21] = wordToSection("Z-MOI||||||GENDARMERI|E||||||SUI|VE")
COMPONENT.Sections.auto_internet_arrowboardmed[22] = wordToSection("-MOI||||||GENDARMERI|E||||||SUI|VEZ")
COMPONENT.Sections.auto_internet_arrowboardmed[23] = wordToSection("MOI||||||GENDARMERI|E||||||SUI|VEZ-")
COMPONENT.Sections.auto_internet_arrowboardmed[24] = wordToSection("OI||||||GENDARMERI|E||||||SUI|VEZ-M")
COMPONENT.Sections.auto_internet_arrowboardmed[25] = wordToSection("I||||||GENDARMERI|E||||||SUI|VEZ-MO")
COMPONENT.Sections.auto_internet_arrowboardmed[26] = wordToSection("||||||GENDARMERI|E||||||SUI|VEZ-MOI")
for i = 0, 5 do
	COMPONENT.Sections.auto_internet_arrowboardmed[27 + i] = wordToSection(string.rep('> >', i) .. "> >", 0)
end

COMPONENT.Sections.auto_internet_arrowboardmed[33] = wordToSection("||||| ||||| ||||| ||||| ||||| ||||| ||||| ||||| < | <| < | <|")
COMPONENT.Sections.auto_internet_arrowboardmed[34] = wordToSection("||||| ||||| ||||| ||||| ||||| ||||| < | <| < | <| < | <|")
COMPONENT.Sections.auto_internet_arrowboardmed[35] = wordToSection("||||| ||||| ||||| ||||| < | <| < | <| < | <| < | <|")
COMPONENT.Sections.auto_internet_arrowboardmed[36] = wordToSection("||||| ||||| < | <| < | <| < | <| < | <| < | <| < | <| < | <| < | <|")
COMPONENT.Sections.auto_internet_arrowboardmed[37] = wordToSection("< | <| < | <| < | <| < | <| < | <| < | <| < | <| < | <| < | <| < | <|")

COMPONENT.Sections.auto_internet_arrowboardmed[38] = wordToSection("||||| ||||| ||||| ||||| <|> ||||| ||||| ||||| ||||| ||||| |||||")
COMPONENT.Sections.auto_internet_arrowboardmed[39] = wordToSection("||||| ||||| |||||  <| <|>> ||||| ||||| ||||| |||||")
COMPONENT.Sections.auto_internet_arrowboardmed[40] = wordToSection("||||| ||||| <| <| <|> > > ||||| ||||| |||||")
COMPONENT.Sections.auto_internet_arrowboardmed[41] = wordToSection("||||| <| <| <| <|> > > > ||||| |||||")
COMPONENT.Sections.auto_internet_arrowboardmed[42] = wordToSection("<| <| <| <| <|> > > > >")


COMPONENT.Sections.auto_internet_arrowboardmed[43] = wordToSection("ATTENTION ")
COMPONENT.Sections.auto_internet_arrowboardmed[44] = wordToSection("ACCIDENT")

COMPONENT.Patterns = {
	["auto_internet_arrowboardmed"] = {
		code1 = {0},
		patrouille = {3},
		right = {27,27,28,28,29,29,30,30,31,31,32,32},
		right_att_acc = {43,43,43,43,44,44,44,44,27,27,28,28,29,29,30,30,31,31,32,32},
		left = {33,33,34,34,35,35,36,36,37,37},
		left_att_acc = {43,43,43,43,44,44,44,44,33,33,34,34,35,35,36,36,37,37},
		diverge = {38,38,39,39,40,40,41,41,42,42},
		diverge_att_ac = {43,43,43,43,44,44,44,44,38,38,39,39,40,40,41,41,42,42},
		gnsv = {4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13,14,14,15,15,16,16,17,17,18,18,19,19,20,20,21,21,22,22,23,23,24,24,25,25,26,26},
	}
}

COMPONENT.Modes = {
	Primary = {
		M1 = {["auto_internet_arrowboardmed"] = "code1"},
		M2 = {["auto_internet_arrowboardmed"] = "code2"},
		M3 = {["auto_internet_arrowboardmed"] = "code3"},
	},
	Auxiliary = {
		GNSV = {["auto_internet_arrowboardmed"] = "gnsv"},
		L = {["auto_internet_arrowboardmed"] = "left"},
		R = {["auto_internet_arrowboardmed"] = "right"},
		D = {["auto_internet_arrowboardmed"] = "diverge"},
		P = {["auto_internet_arrowboardmed"]= "patrouille"}
	},
	Illumination = {}
}

EMVU:AddAutoComponent(COMPONENT, name)
