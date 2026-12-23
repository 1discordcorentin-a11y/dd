-- oink.industries
-- lua source: addons/kvn_bus/lua/kvn_bus/cl_girouette.lua





local C = KvnBus.Config
local CG = C.Girouette
local AMBRE = C.Couleurs.ambre

local bus = {}
timer.Create("KvnBus_Girouettes", 1, 0, function()
	bus = {}
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local p = moi:GetPos()
	for _, e in ipairs(ents.FindByClass("prop_vehicle_jeep*")) do
		if e:GetNW2Bool("kvn_bus", false) and e:GetPos():DistToSqr(p) < CG.distance * CG.distance then bus[#bus + 1] = e end
	end
end)

local polices = false
local function preparerPolices()
	if polices then return end
	polices = true
	for _, f in ipairs({ { "KvnBus.Gir", 0 }, { "KvnBus.GirLueur", 6 } }) do
		surface.CreateFont(f[1], { font = "Kaven Texte Gras", size = 64, weight = 400, antialias = true, extended = true,
			blursize = f[2], additive = f[2] > 0 })
	end
	for _, f in ipairs({ { "KvnBus.GirNum", 0 }, { "KvnBus.GirNumLueur", 6 } }) do
		surface.CreateFont(f[1], { font = "Kaven Titre", size = 70, weight = 400, antialias = true, extended = true,
			blursize = f[2], additive = f[2] > 0 })
	end
end

local ANG = Angle(0, 0, 90)
local FOND = Color(8, 10, 9, 255)
local LUEUR = Color(AMBRE.r, AMBRE.g, AMBRE.b, 150)
local textes = setmetatable({}, { __mode = "k" })

local function lire(e)
	local brut = e:GetNW2String("kvn_bus_g", "")
	local c = textes[e]
	if c and c.brut == brut then return c end
	c = { brut = brut }
	local num, dest = string.match(brut, "^(%d+)|(.+)$")
	c.num = num
	c.dest = dest and KvnBus.Majuscules(dest) or "HORS SERVICE"
	textes[e] = c
	return c
end

hook.Add("PostDrawTranslucentRenderables", "KvnBus_Girouette", function(profondeur, ciel)
	if profondeur or ciel or #bus == 0 then return end
	preparerPolices()
	local oeil = EyePos()
	for _, e in ipairs(bus) do
		if IsValid(e) then
			local pos = e:LocalToWorld(CG.pos)
			local avant = -e:GetRight()

			if (oeil - pos):Dot(avant) > 0 then
				local ang = e:LocalToWorldAngles(CG.ang)
				local c = lire(e)
				local w, h = CG.largeur, CG.hauteur
				cam.Start3D2D(pos, ang, CG.echelle)
				surface.SetDrawColor(FOND)
				surface.DrawRect(-w / 2, -h / 2, w, h)
				local x = -w / 2 + 24
				if c.num then
					draw.SimpleText(c.num, "KvnBus.GirNumLueur", x, 0, LUEUR, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					local lw = draw.SimpleText(c.num, "KvnBus.GirNum", x, 0, AMBRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					x = x + lw + 36
				end
				local reste = w / 2 - 24 - x
				surface.SetFont("KvnBus.Gir")
				local tw = surface.GetTextSize(c.dest)
				local cx = x + reste / 2
				local dest = c.dest
				if tw > reste then

					while tw > reste and #dest > 4 do
						dest = string.match(dest, "^(.*)%s+%S+$") or string.sub(dest, 1, #dest - 1)
						tw = surface.GetTextSize(dest)
					end
					c.dest = dest
				end
				draw.SimpleText(c.dest, "KvnBus.GirLueur", cx, 0, LUEUR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(c.dest, "KvnBus.Gir", cx, 0, AMBRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				cam.End3D2D()
			end
		end
	end
end)

