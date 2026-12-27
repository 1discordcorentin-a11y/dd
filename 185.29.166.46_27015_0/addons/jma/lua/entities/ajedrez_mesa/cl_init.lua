-- oink.industries
-- lua source: addons/jma/lua/entities/ajedrez_mesa/cl_init.lua
include("shared.lua")

function ENT:Initialize() self:SetRenderBounds(Vector(-50, -60, -4), Vector(50, 60, 100)) end
function ENT:Draw() AJEDREZ.C.DibujarMesa(self) end
function ENT:DrawTranslucent() AJEDREZ.C.DibujarEfectos(self) end

function ENT:Think()
	AJEDREZ.C.Cuida(self)
	self:SetNextClientThink(CurTime() + .02)
	return true
end

function ENT:OnRemove(entero)
	if (entero) then return end
	AJEDREZ.C.Olvida(self:EntIndex())
end

