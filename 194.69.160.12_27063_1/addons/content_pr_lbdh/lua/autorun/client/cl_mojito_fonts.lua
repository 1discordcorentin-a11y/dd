-- oink.industries
-- lua source: addons/content_pr_lbdh/lua/autorun/client/cl_mojito_fonts.lua
-- Polices "Mojito.Equipement.FontXX" utilisees par plusieurs addons (kits_armes, boitedemun...).
-- Creees ici, dans le framework de base toujours charge, pour ne pas dependre
-- de l'ordre de chargement ou de la presence de l'addon kits_armes.
local function CreateMojitoEquipementFonts()
	for _, size in ipairs( { 8, 10, 11, 12, 14, 16, 18, 20, 22 } ) do
		surface.CreateFont( "Mojito.Equipement.Font" .. size, {
			size = size * 2,
			weight = 300,
			antialias = true,
			font = "Arial",
			extended = true,
		} )
	end
end

CreateMojitoEquipementFonts()
hook.Add( "OnScreenSizeChanged", "Mojito.Equipement.RecreateFonts", CreateMojitoEquipementFonts )

