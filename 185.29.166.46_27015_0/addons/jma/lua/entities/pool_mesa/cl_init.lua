-- oink.industries
-- lua source: addons/jma/lua/entities/pool_mesa/cl_init.lua
include("shared.lua")

function ENT:Initialize() self:SetRenderBounds(Vector(-90, -75, -4), Vector(90, 75, 210)) end
function ENT:Draw() POOLBAR.C.DibujarMesa(self) end
function ENT:DrawTranslucent() POOLBAR.C.DibujarEfectos(self) end

function ENT:Think()
	POOLBAR.C.Cuida(self)
	self:SetNextClientThink(CurTime() + 0)
	return true
end

function ENT:OnRemove(entero)
	if (entero) then return end
	POOLBAR.C.Olvida(self:EntIndex())
end

