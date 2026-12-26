-- oink.industries
-- lua source: addons/limule_kits/lua/entities/limkits_armory/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Armurerie · allemande"
ENT.Author = "Limule"
ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.Category = "LBDH"
-- BOTH : ratelier et armes en passe opaque, etiquette en passe translucide (sinon ce qui est dessine apres,
-- armoire ou feuillage, se peint par-dessus meme s'il est derriere).
ENT.RenderGroup = RENDERGROUP_BOTH

-- LBDH : ratelier vertical (LBDH PROPS PACK 3775318930), origine au sol et au centre.
-- Les armes posees dessus sont dessinees cote client (cl_armes.lua), selon le camp.
ENT.ModeleRatelier = "models/codww2/auto/dun_gun_rack_vertical_01.mdl"
ENT.Camp = "DE"

-- Bornes du maillage du ratelier, et de ce qui est dessine avec les armes (crosse du BAR a y 17, StG 44 a z 53).
ENT.BornesMin = Vector(-17.15, -11.84, 0)
ENT.BornesMax = Vector(17.15, 11.84, 44.73)
ENT.RenduMin = Vector(-20, -20, -2)
ENT.RenduMax = Vector(20, 20, 60)

