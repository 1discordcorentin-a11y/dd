-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biomes/client/cl_ville_points.lua
if not AerisArenes.CITY then return end

Aeris.Biomes.Config.CityChimneys = {
	["models/aeris/ville/angle_a.mdl"] = {Vector(-211.9, 84.6, 984), Vector(94.1, -212, 984)},
	["models/aeris/ville/angle_b.mdl"] = {Vector(-211.9, 84.6, 864), Vector(94.1, -212, 864)},
	["models/aeris/ville/angle_cafe.mdl"] = {Vector(-211.9, 84.6, 864), Vector(94.1, -212, 864)},
	["models/aeris/ville/banque.mdl"] = {Vector(84.7, 272, 764), Vector(94.1, -272, 764)},
	["models/aeris/ville/commerce_boulangerie.mdl"] = {Vector(75.7, 154, 864), Vector(84.1, -154, 864)},
	["models/aeris/ville/commerce_brocante.mdl"] = {Vector(75.7, 154, 864), Vector(84.1, -154, 864)},
	["models/aeris/ville/commerce_cafe.mdl"] = {Vector(75.7, 272, 864), Vector(84.1, -272, 864)},
	["models/aeris/ville/commerce_epicerie.mdl"] = {Vector(75.7, 213, 864), Vector(84.1, -213, 864)},
	["models/aeris/ville/commerce_fleuriste.mdl"] = {Vector(75.7, 154, 744), Vector(84.1, -154, 744)},
	["models/aeris/ville/commerce_horloger.mdl"] = {Vector(75.7, 154, 984), Vector(84.1, -154, 984)},
	["models/aeris/ville/commerce_librairie.mdl"] = {Vector(75.7, 213, 864), Vector(84.1, -213, 864)},
	["models/aeris/ville/commerce_patisserie.mdl"] = {Vector(75.7, 272, 864), Vector(84.1, -272, 864)},
	["models/aeris/ville/courbe_boulevard_6400.mdl"] = {Vector(65.5, 359.5, 984), Vector(73.8, -360.1, 984)},
	["models/aeris/ville/courbe_place_1700.mdl"] = {Vector(99.6, 295.9, 984), Vector(107.9, -294.4, 984)},
	["models/aeris/ville/courbe_place_1700_cafe.mdl"] = {Vector(99.6, 295.9, 984), Vector(107.9, -294.4, 984)},
	["models/aeris/ville/courbe_rue_3200.mdl"] = {Vector(61.3, 297.6, 864), Vector(69.7, -298.4, 864)},
	["models/aeris/ville/courbe_rue_3200_commerce.mdl"] = {Vector(61.3, 297.6, 864), Vector(69.7, -298.4, 864)},
	["models/aeris/ville/courbe_rue_3700.mdl"] = {Vector(91.2, 344.6, 864), Vector(99.5, -343.8, 864)},
	["models/aeris/ville/courbe_rue_3700_commerce.mdl"] = {Vector(91.2, 344.6, 864), Vector(99.5, -343.8, 864)},
	["models/aeris/ville/immeuble_3a.mdl"] = {Vector(75.7, 154, 864), Vector(84.1, -154, 864)},
	["models/aeris/ville/immeuble_3c.mdl"] = {Vector(75.7, 154, 984), Vector(84.1, -154, 984)},
	["models/aeris/ville/immeuble_4a.mdl"] = {Vector(75.7, 213, 864), Vector(84.1, -213, 864)},
	["models/aeris/ville/immeuble_5a.mdl"] = {Vector(75.7, 272, 984), Vector(84.1, -272, 984)},
	["models/aeris/ville/immeuble_5b.mdl"] = {Vector(75.7, 272, 864), Vector(84.1, -272, 864)},
	["models/aeris/ville/immeuble_5c.mdl"] = {Vector(75.7, 272, 864), Vector(84.1, -272, 864)},
	["models/aeris/ville/immeuble_6b.mdl"] = {Vector(75.7, 331, 744), Vector(84.1, -331, 744)},
	["models/aeris/ville/immeuble_7a.mdl"] = {Vector(75.7, 390, 984), Vector(84.1, -390, 984)},
	["models/aeris/ville/isole_5.mdl"] = {Vector(0.1, -90, 842), Vector(0.1, 90, 842)},
	["models/aeris/ville/coiffeur_ext.mdl"] = {Vector(-119.9, -215, 800), Vector(80.1, 215, 800)},
	["models/aeris/ville/tatoueur_ext.mdl"] = {Vector(-119.9, -215, 800), Vector(80.1, 215, 800)},
	["models/aeris/ville/vetements_ext.mdl"] = {Vector(-119.9, -215, 832), Vector(80.1, 215, 832)},
	["models/aeris/ville/lieux/bistrot_etages.mdl"] = {Vector(-269.9, -155, 768), Vector(-269.9, 155, 768)},
	["models/aeris/ville/lieux/casino_toit.mdl"] = {Vector(-329.9, -438, 664), Vector(-39.9, 470, 664)},
	["models/aeris/ville/lieux/gastro_etages.mdl"] = {Vector(-229.9, -185, 796), Vector(-229.9, 185, 796)},
	["models/aeris/ville/lieux/velos_etages.mdl"] = {Vector(-117.9, -125, 788), Vector(-117.9, 125, 788)}
}

