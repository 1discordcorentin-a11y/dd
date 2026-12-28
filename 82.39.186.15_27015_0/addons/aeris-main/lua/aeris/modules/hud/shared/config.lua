-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/shared/config.lua
Aeris.HUD.Config = Aeris.HUD.Config or {}

Aeris.HUD.Config.DefaultCam = {
    cam_pos = Vector(25, -10, 15),
    cam_angle = Vector(0, 0, 15),
    fov = 50,
}

Aeris.HUD.Config.MinimapZoom = {
    default = 900,
    sprint = 1000,
}

Aeris.HUD.Config.VoicePanels = {
	MaxShown = 5,
	Top = 540,
	HoldTime = 0.3,
	FadeTime = 0.2,
	VolumeGain = 2.5,
	PortraitLifetime = 60
}

Aeris.HUD.Config.MapFloors = {
    {
        name = "Étage 1",
        material = "aeris/map/test.png",
        mins = Vector(-14998, -14958, 0),
        maxs = Vector(15002, 15042, 0),
        zMin = -16384,
        zMax = -4080,
    },
    {
        name = "Étage 2",
        material = "aeris/map/etage2.png",
        mins = Vector(-14998, -14958, 0),
        maxs = Vector(15002, 15042, 0),
        zMin = -4080,
        zMax = 5000,
    },
    -- {
        -- name = "Étage 3",
        -- material = "aeris/map/etage3.png",
        -- mins = Vector(-14998, -14958, 0),
        -- maxs = Vector(15002, 15042, 0),
        -- zMin = 5000,
        -- zMax = 16384,
    -- },
}

Aeris.HUD.Config.MinimapBlips = {
    {icon = "aeris/minimap/blips/centrepokemon.png", pos = Vector(-8300, -2070, -7920)},
    {icon = "aeris/minimap/blips/shopnpc.png", pos = Vector(-7130, -2950, -7936)},
    {icon = "aeris/minimap/blips/centrepokemon.png", pos = Vector(0, 9030, -7570)},
    {icon = "aeris/minimap/blips/shopnpc.png", pos = Vector(1030, 8430, -7586)},
    {icon = "aeris/minimap/blips/centrepokemon.png", pos = Vector(8300, -3370, -7620)},
    {icon = "aeris/minimap/blips/shopnpc.png", pos = Vector(9330, -3970, -7636)},
    {icon = "aeris/minimap/blips/centrepokemon.png", pos = Vector(-8300, -2470, -2796)},
    {icon = "aeris/minimap/blips/shopnpc.png", pos = Vector(-7270, -3070, -2812)},
    {icon = "aeris/minimap/blips/centrepokemon.png", pos = Vector(-2600, 6630, -2426)},
    {icon = "aeris/minimap/blips/shopnpc.png", pos = Vector(-1570, 6030, -2442)},
    {icon = "aeris/minimap/blips/centrepokemon.png", pos = Vector(8000, -3070, -2576)},
    {icon = "aeris/minimap/blips/shopnpc.png", pos = Vector(9030, -3670, -2592)},
    -- {icon = "aeris/minimap/blips/centrepokemon.png", pos = Vector(-7550, -4950, 10644)},
    -- {icon = "aeris/minimap/blips/shopnpc.png", pos = Vector(-6850, -6270, 10628)},
    -- {icon = "aeris/minimap/blips/centrepokemon.png", pos = Vector(-720, 8020, 11901)},
    -- {icon = "aeris/minimap/blips/shopnpc.png", pos = Vector(780, 8200, 11896)},
    -- {icon = "aeris/minimap/blips/centrepokemon.png", pos = Vector(6720, -4050, 10980)},
    -- {icon = "aeris/minimap/blips/shopnpc.png", pos = Vector(8240, -4060, 10964)},
    {icon = "aeris/minimap/blips/tp_ile_secrete.png", pos = Vector(-12048, -12016, -2918)},
    {icon = "aeris/minimap/blips/tp_plaine.png", pos = Vector(-11184, -11408, -8096)},
    {icon = "aeris/minimap/blips/tp_neiges.png", pos = Vector(-11888, 11728, -7627)},
    {icon = "aeris/minimap/blips/tp_sources.png", pos = Vector(-11440, 11920, -2308)},
    {icon = "aeris/minimap/blips/tp_caverne.png", pos = Vector(11248, -10576, -7152)},
    {icon = "aeris/minimap/blips/tp_temple.png", pos = Vector(11152, -10288, -2308)},
    {icon = "aeris/minimap/blips/tp_ile_secrete.png", pos = Vector(-12176, -12368, -2918)},
    -- {icon = "aeris/minimap/blips/tp_marais.png", pos = Vector(-13296, -13680, 10523)},
    {icon = "aeris/minimap/blips/tp_temple.png", pos = Vector(11280, -10640, -2308)},
    -- {icon = "aeris/minimap/blips/tp_foret.png", pos = Vector(-8976, 10096, 12091)},
    {icon = "aeris/minimap/blips/tp_sources.png", pos = Vector(-11792, 11792, -2310)},
    -- {icon = "aeris/minimap/blips/tp_spectre.png", pos = Vector(7728, -13424, 10700)},

    {
        icon = "aeris/hud/types/icons_arena/plant.png",
        pos = Vector(-4400, -10100, -7930),
    },
    {
        icon = "aeris/hud/types/icons_arena/ice.png",
        pos = Vector(6100, 9300, -7520),
    },
    {
        icon = "aeris/hud/types/icons_arena/rock.png",
        pos = Vector(5300, -10000, -7560),
    },
    {
        icon = "aeris/hud/types/icons_arena/water.png",
        pos = Vector(-5000, -10400, -2835),
    },
    {
        icon = "aeris/hud/types/icons_arena/fire.png",
        pos = Vector(-6900, 9000, -2310),
    },
    {
        icon = "aeris/hud/types/icons_arena/neutral.png",
        size = 20,
        pos = Vector(4700, -10400, -2556),
    },
    {
        icon = "aeris/badges/fairy.png",
        -- pos = Vector(0, 10100, 11894),
    },
    {
        icon = "aeris/hud/types/icons_arena/ghost.png",
        -- pos = Vector(7600, -2380, 10974),
    },
}

local city = AerisArenes.CITY
if city then
	local floors = Aeris.HUD.Config.MapFloors
	for i, floor in ipairs(floors) do
		floor.fallback = floor.material
		floor.material = "aeris/map/v2_etage" .. i .. ".png"
		floor.row = i
	end

	floors[2].zMax = city.MinZ
	floors[3] = {
		name = city.Name,
		material = "aeris/map/ville.png",
		mins = Vector(-7680, -7680, 0),
		maxs = Vector(7680, 7680, 0),
		zMin = city.MinZ,
		zMax = city.MaxZ,
		row = 0
	}

	local blips = AerisArenes.ForMap(Aeris.HUD.Config.MinimapBlips, "Blips")
	for i = #blips, 1, -1 do
		if string.find(blips[i].icon, "blips/tp_", 1, true) then table.remove(blips, i) end
	end

	local ICON_DIR = "aeris/minimap/blips/"
	local NEAR_RANGE = 1500
	local ICONS = {
		academie = "academie.png",
		poke_police = "dppaicon.png",
		vetements = "vetements.png",
		coiffeur = "coiffeur.png",
		tatoueur = "tatoueur.png",
		casino = "casino.png",
		restaurant_gastronomique = "restaurant.png",
		cafe_bistrot = "cafe.png",
		magasin_velos = "velos.png"
	}

	for _, building in ipairs(city.Buildings) do
		local icon = ICONS[building.name]
		if icon then blips[#blips + 1] = {icon = ICON_DIR .. icon, pos = building.pos, range = NEAR_RANGE} end
	end
	blips[#blips + 1] = {icon = ICON_DIR .. "musee.png", pos = Vector(3432.67, 4724.66, 6400), range = NEAR_RANGE}

	Aeris.HUD.Config.MinimapBlips = blips
end

