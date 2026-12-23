-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/60b-caisses-ville.lua



















local C = KAVEN.Caisses
local N = KAVEN.Net

C.Ville = C.Ville or {}
local V = C.Ville



V.Classement = {
	taille = 50,
	skins = 12,
	recalcul = 120,


	exclus = {},
}




V.PaliersMontres = { S = true, M = true, L = true, E = true }









V.Facade = { centre = Vector(-5631, 3464, 513), normale = Vector(0, -1, 0), l = 974, h = 113.6, decalage = 1 }





V.Borne = { pos = Vector(-5385, 3430, 34), ang = Angle(0, -90, 0) }
V.RayonBorne = 130
V.RayonSpectateurs = 1600
V.Nombres = { [1] = true, [3] = true, [5] = true }
V.FileMax = 15


V.Duree = { [1] = 7.8, [3] = 6.2, [5] = 7.1 }


V.DureeRevele = { S = 8, M = 6, L = 3.5, E = 2, R = 1.5, C = 1.5 }







N.Declarer("kvn.caisses.classement", {
	cadence = 4,
	champs = {
		{ nom = "page", type = "entier", min = 0, max = 1000 },
		{ nom = "texte", type = "chaine", max = 32 },
	},
})


N.Declarer("kvn.caisses.collection", {
	cadence = 4,
	champs = { { nom = "joueur", type = "entier", min = 0, max = 2147483647 } },
})

N.Declarer("kvn.caisses.ville", {
	cadence = 2,
	champs = {
		{ nom = "caisse", type = "chaine", max = 24 },
		{ nom = "nombre", type = "entier", min = 1, max = 5 },
	},
})

N.Declarer("kvn.caisses.unclic", {
	cadence = 1,
	champs = {
		{ nom = "caisse", type = "chaine", max = 24 },
		{ nom = "nombre", type = "entier", min = 1, max = 100 },
		{ nom = "clic", type = "chaine", max = 100 },
		{ nom = "majeur", type = "booleen" },
	},
})

N.Declarer("kvn.caisses.unclicEtat", { cadence = 1, champs = {} })

N.Declarer("kvn.caisses.oublier", { cadence = 1, champs = {} })

N.Declarer("kvn.caisses.ecran", {})









V.BorneBoite = { mins = Vector(-18, -24, -34), maxs = Vector(18, 24, 32) }
V.BorneSol = -34

local ENT = {}
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Borne des caisses"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.KvnBorneCaisses = true

if CLIENT then
	function ENT:Initialize()
		self:SetRenderBounds(V.BorneBoite.mins, V.BorneBoite.maxs)
	end
	function ENT:Draw()
		if C.DessinerBorne then C.DessinerBorne(self) end
	end
end

if SERVER then
	function ENT:Initialize()

		self:SetModel("models/props_junk/PopCan01a.mdl")
		self:PhysicsInitBox(V.BorneBoite.mins, V.BorneBoite.maxs)
		self:SetCollisionBounds(V.BorneBoite.mins, V.BorneBoite.maxs)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetUseType(SIMPLE_USE)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then phys:EnableMotion(false) end
	end
	function ENT:Use(ply)
		if IsValid(ply) and ply:IsPlayer() and C.VilleBorne then C.VilleBorne(ply, self) end
	end

	function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end

	function ENT:CanTool() return false end
	function ENT:PhysgunPickup() return false end
end

scripted_ents.Register(ENT, "kvn_borne_caisses")

