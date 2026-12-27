-- oink.industries
-- lua source: addons/jma/lua/entities/poker_mesa/cl_init.lua
include("shared.lua")

function ENT:Initialize() self:SetRenderBounds(Vector(-90, -80, -4), Vector(90, 80, 90)) end
function ENT:Draw() POKER.C.DibujarMesa(self) end
function ENT:DrawTranslucent() POKER.C.DibujarEfectos(self) end

function ENT:Think()
	POKER.C.Cuida(self)
	self:SetNextClientThink(CurTime() + .05)
	return true
end

function ENT:OnRemove(entero)
	if (entero) then return end
	POKER.C.Olvida(self:EntIndex())
end

