-- oink.industries
-- lua source: addons/kvn_police/lua/entities/kvn_enquete_plot.lua








AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Plot numéroté"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Numero")
end

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/props_junk/PopCan01a.mdl")
		self:SetSolid(SOLID_NONE)
		self:SetMoveType(MOVETYPE_NONE)
		self:DrawShadow(false)
		local d = KvnPolice and KvnPolice.Enquete and KvnPolice.Enquete.Config.DureePose or 1200
		SafeRemoveEntityDelayed(self, d)
	end
	return
end


local H, P, L = 8, 3.2, 3.5
local FACES = {

	{ Vector(0, -L, H), Vector(0, L, H), Vector(P, L, 0), Vector(P, -L, 0) },
	{ Vector(0, L, H), Vector(0, -L, H), Vector(-P, -L, 0), Vector(-P, L, 0) },
}
local COLS, LIGNES = 8, 4

function ENT:Initialize()
	self:SetRenderBounds(Vector(-6, -6, -1), Vector(6, 6, 10))
end

function ENT:Draw()
	local en = KvnPolice and KvnPolice.Enquete
	if not en or not en.Matiere then return end
	local n = self:GetNumero()
	if n < 1 then return end

	if not self.Coins or self.CoinsPos ~= self:GetPos() then
		self.CoinsPos = self:GetPos()
		self.Coins = {}
		for f, face in ipairs(FACES) do
			self.Coins[f] = {}
			for k, v in ipairs(face) do self.Coins[f][k] = self:LocalToWorld(v) end
		end
	end
	local t = CurTime()
	if t > (self.LumiereT or 0) then
		self.LumiereT = t + 1
		local l = render.GetLightColor(self:GetPos() + Vector(0, 0, 4))
		self.Lum = math.floor(255 * math.Clamp(math.max(l.x, l.y, l.z) * 1.6, 0.2, 1))
	end
	local lum = self.Lum or 255
	local k = (n - 1) % (COLS * LIGNES)
	local u0, v0 = (k % COLS) / COLS, math.floor(k / COLS) / LIGNES
	local u1, v1 = u0 + 1 / COLS, v0 + 1 / LIGNES
	render.SetMaterial(en.Matiere("plots"))
	mesh.Begin(MATERIAL_QUADS, 2)
	for f = 1, 2 do
		local c = self.Coins[f]
		mesh.Position(c[1]) mesh.TexCoord(0, u0, v0) mesh.Color(lum, lum, lum, 255) mesh.AdvanceVertex()
		mesh.Position(c[2]) mesh.TexCoord(0, u1, v0) mesh.Color(lum, lum, lum, 255) mesh.AdvanceVertex()
		mesh.Position(c[3]) mesh.TexCoord(0, u1, v1) mesh.Color(lum, lum, lum, 255) mesh.AdvanceVertex()
		mesh.Position(c[4]) mesh.TexCoord(0, u0, v1) mesh.Color(lum, lum, lum, 255) mesh.AdvanceVertex()
	end
	mesh.End()
end

