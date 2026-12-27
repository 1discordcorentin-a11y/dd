-- oink.industries
-- lua source: addons/jma/lua/entities/magnate_mesa/cl_init.lua
include("shared.lua")

function ENT:Initialize() self:SetRenderBounds(Vector(-90, -90, -4), Vector(90, 90, 100)) end
function ENT:Draw() MAGNATE.C.DibujarMesa(self) end
function ENT:DrawTranslucent() MAGNATE.C.DibujarEfectos(self) end

function ENT:Think()
	MAGNATE.C.Cuida(self)
	self:SetNextClientThink(CurTime() + .02)
	return true
end

function ENT:OnRemove(entero)
	if (entero) then return end
	MAGNATE.C.Olvida(self:EntIndex())
end

