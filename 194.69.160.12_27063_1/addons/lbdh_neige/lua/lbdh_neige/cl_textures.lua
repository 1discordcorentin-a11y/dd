-- oink.industries
-- lua source: addons/lbdh_neige/lua/lbdh_neige/cl_textures.lua
-- LBDH Neige : textures enneigées
-- Les textures sont préparées à l'avance (materials/lbdh_neige/*.vtf, téléchargées une fois)
-- à partir des vraies textures de Cavigny : la neige s'accumule dans les creux (sillons,
-- joints des pavés, rangs de tuiles) et le sol se voit par endroits, selon la zone.

local N = LBDH_Neige

local presentes = {}

-- Vrai si la texture enneigée est bien sur le disque du joueur (sinon on ne touche à rien,
-- pour ne jamais afficher de damier d'erreur)
function N.TexturePresente(nom)
	local p = presentes[nom]
	if p == nil then
		p = file.Exists("materials/" .. nom .. ".vtf", "GAME")
		presentes[nom] = p
	end
	return p
end

