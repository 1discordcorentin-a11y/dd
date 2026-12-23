-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/sh_objets_modeles.lua















KvnMairie = KvnMairie or {}
KvnMairie.Modeles = KvnMairie.Modeles or {}
local M = KvnMairie.Modeles


M.Coffre = "models/hunter/blocks/cube05x05x05.mdl"
M.Ordinateur = "models/hunter/blocks/cube025x025x025.mdl"
M.Guichet = "models/player/suits/group1/male_07_open_tie.mdl"
M.Sac = "models/player/spike/bag.mdl"


M.Visuels = {
	Ecran = "models/imacpro/imacpro.mdl",
	Clavier = "models/keyboard/keyboard.mdl",
	Souris = "models/mouse/mouse.mdl",
	Liasse = "models/player/spike/stack.mdl",
	Billets = "models/player/spike/money.mdl",
	Sac = "models/player/spike/bag.mdl",
	Banquier = "models/player/suits/group1/male_07_open_tie.mdl",
}


M.Boites = {
	kvn_mairie_coffre = { Vector(-14, -17, 0), Vector(14.5, 17, 56) },
	kvn_mairie_ordinateur = { Vector(-5, -15.7, 0), Vector(5.4, 16.6, 26.3) },
}

if SERVER then

	local function envelopper(classe)
		local stock = scripted_ents.GetStored(classe)
		local t = stock and stock.t
		if not t or t.KvnBoiteV then return end
		local init = t.Initialize
		t.KvnBoiteV = true
		t.Initialize = function(self, ...)
			if init then init(self, ...) end
			local b = M.Boites[classe]
			if not b then return end
			self:PhysicsInitBox(b[1], b[2])
			self:SetCollisionBounds(b[1], b[2])
			self:SetMoveType(MOVETYPE_VPHYSICS)
			self:SetSolid(SOLID_VPHYSICS)


			self:EnableCustomCollisions(true)
			if KvnMairie.Figer then KvnMairie.Figer(self) end
		end
	end
	local function tout()
		for classe in pairs(M.Boites) do envelopper(classe) end
	end
	hook.Add("Initialize", "KvnMairie_ObjetsBoites", function() tout() end)
	hook.Add("OnReloaded", "KvnMairie_ObjetsBoites", function() tout() end)
	timer.Simple(0, tout)
end

