-- oink.industries
-- lua source: addons/ark_3dtext/lua/entities/sammyservers_textscreen/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

include("shared.lua")

local render_convar_range = CreateClientConVar("ss_render_range", 1500, true, false, "Determines the render range for Textscreens. Default 1500")
local render_rainbow = CreateClientConVar("ss_render_rainbow", 1, true, false, "Determines if rainbow screens are rendered. If disabled (0), will render as solid white. Default enabled (1)", 0, 1)
local render_range = render_convar_range:GetInt() * render_convar_range:GetInt()
local rainbow_enabled = cvars.Number("ss_enable_rainbow", 1)
local textscreenFonts = textscreenFonts
local screenInfo = {}
local shouldDrawBoth = false

local widthBoundsDivider = 7.9
local heightBoundsDivider = 12.4

local FONT = 1
local TEXT = 2
local POSX = 3
local POSY = 4
local COL = 5
local LEN = 6
local SIZE = 7
local CAMSIZE = 8
local RAINBOW = 9

hook.Add("Think", "ss_should_draw_both_sides", function()
	shouldDrawBoth = LocalPlayer():ShouldDrawLocalPlayer()
end)

local function ValidFont(f)
	if textscreenFonts[f] ~= nil then
		return textscreenFonts[f]
	elseif table.HasValue(textscreenFonts, f) then
		return f
	else
		return false
	end
end

cvars.AddChangeCallback("ss_render_range", function(convar_name, value_old, value_new)
	render_range = tonumber(value_new) * tonumber(value_new)
end, "3D2DScreens")

cvars.AddChangeCallback("ss_render_rainbow", function(convar_name, value_old, value_new)
	render_rainbow = tonumber(value_new)
end, "3D2DScreens")

function ENT:Initialize()
	self:SetMaterial("models/effects/vol_light001")
	self:SetRenderMode(RENDERMODE_NONE)
	net.Start("textscreens_download")
	net.WriteEntity(self)
	net.SendToServer()
end

-- Palette arc-en-ciel précalculée : HSVToColor allouait une Color par
-- caractère par frame sur chaque écran rainbow visible
local rainbowPalette = {}
for h = 0, 359 do
	rainbowPalette[h] = HSVToColor(h, 1, 1)
end

local product
local function IsInFront(entPos, plyShootPos, direction)
	product = (entPos.x - plyShootPos.x) * direction.x +
		(entPos.y - plyShootPos.y) * direction.y +
		(entPos.z - plyShootPos.z) * direction.z
	return product < 0
end

local function Draw3D2D(ang, pos, camangle, data)

	for i = 1, data[LEN] do
		if not data[i] or not data[i][TEXT] then continue end

		cam.Start3D2D(pos, camangle, data[i][CAMSIZE] )
			render.PushFilterMin(TEXFILTER.ANISOTROPIC)

			surface.SetFont(data[i][FONT])

			surface.SetTextPos(data[i][POSX], data[i][POSY])

			if data[i][RAINBOW] ~= nil and data[i][RAINBOW] ~= 0 then
				for j = 1, #data[i][TEXT] do

					if rainbow_enabled == 1 and render_rainbow ~= 0 then
						surface.SetTextColor(rainbowPalette[math.floor((CurTime() * 60 + (j * 5)) % 360)])
					else

						surface.SetTextColor(255, 255, 255)
					end

					surface.DrawText(data[i][TEXT][j])
				end
			else

				surface.SetTextColor(data[i][COL])

				surface.DrawText(data[i][TEXT])
			end

			render.PopFilterMin()
		cam.End3D2D()
	end

end

local plyShootPos, ang, pos, camangle, showFront, data
function ENT:DrawTranslucent()

	plyShootPos = LocalPlayer():GetShootPos()

	-- Moins de copies par ecran affiche et par image (19/12/2026) : GetPos et GetAngles rendent des copies neuves,
	-- on lit donc la position une seule fois et on la decale sur place, le haut de l'ecran est calcule une fois, et
	-- l'angle lu sert directement de camera (Draw3D2D ne se sert pas de son premier argument). Meme rendu.
	local p = screenInfo[self] ~= nil and self:GetPos()
	if p and p:DistToSqr(plyShootPos) < render_range then
		ang = self:GetAngles()
		local up = ang:Up()
		p:Add(up)
		pos = p
		camangle = ang
		data = screenInfo[self]

		if shouldDrawBoth then
			Draw3D2D(ang, pos, camangle, data)
			camangle:RotateAroundAxis(camangle:Right(), 180)
			Draw3D2D(ang, pos, camangle, data)
		else

			showFront = IsInFront(pos, plyShootPos, up)

			if showFront then
				Draw3D2D(ang, pos, camangle, data)
			else

				camangle:RotateAroundAxis(camangle:Right(), 180)
				Draw3D2D(ang, pos, camangle, data)
			end
		end
	end
end

local function AddDrawingInfo(ent, rawData)
	local drawData = {}
	local textSize = {}

	local totalHeight = 0
	local maxWidth = 0
	local currentHeight = 0

	for i = 1, #rawData do

		if not rawData[i] or not rawData[i].text then continue end
		drawData[i] = {}
		textSize[i] = {}

		drawData[i][TEXT] = rawData[i].text

		drawData[i][FONT] = (ValidFont(rawData[i].font) or textscreenFonts[1])

		surface.SetFont(drawData[i][FONT])
		textSize[i][1], textSize[i][2] = surface.GetTextSize(drawData[i][TEXT])
		textSize[i][2] = rawData[i].size

		maxWidth = maxWidth > textSize[i][1] and maxWidth or textSize[i][1]

		totalHeight = totalHeight + textSize[i][2]

		drawData[i][COL] = Color(rawData[i].color.r, rawData[i].color.g, rawData[i].color.b, 255)

		drawData[i][SIZE] = rawData[i]["size"]

		if string.len(drawData[i][TEXT]) == 0 or string.len(string.Replace( drawData[i][TEXT], " ", "" )) == 0 then drawData[i][TEXT] = nil end

		drawData[i][RAINBOW] = rawData[i]["rainbow"] or 0
	end

	for i = 1, #rawData do
		if not rawData[i] then continue end

		drawData[i][POSX] = math.ceil(-textSize[i][1] / 2)

		drawData[i][POSY] = math.ceil(-(totalHeight / 2) + currentHeight)

		drawData[i][CAMSIZE] = (0.25 * drawData[i][SIZE]) / 100

		drawData[i][POSY] = (0.25 / drawData[i][CAMSIZE] * drawData[i][POSY])

		currentHeight = currentHeight + textSize[i][2]
	end

	drawData[LEN] = #drawData

	screenInfo[ent] = drawData

	local x = maxWidth / widthBoundsDivider
	local y = currentHeight / heightBoundsDivider + 13

	ent:SetRenderBounds(Vector(-x, -y, -1.75), Vector(x, y, 1.75))
end

net.Receive("textscreens_update", function(len)
	local ent = net.ReadEntity()

	if IsValid(ent) and ent:GetClass() == "sammyservers_textscreen" then

		local t = net.ReadTable()

		ent.lines = t

		AddDrawingInfo(ent, t)
	end
end)

if IsValid(LocalPlayer()) then
	local screens = ents.FindByClass("sammyservers_textscreen")
	for k, v in ipairs(screens) do
		if screenInfo[v] == nil and v.lines ~= nil then
			AddDrawingInfo(v, v.lines)
		end
	end
end

