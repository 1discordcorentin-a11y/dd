-- oink.industries
-- lua source: addons/jma/lua/entities/isla_mesa/cl_init.lua
include("shared.lua")

function ENT:Initialize() self:SetRenderBounds(Vector(-80, -80, -4), Vector(80, 80, 100)) end
function ENT:Draw() ISLA.C.DibujarMesa(self) end
function ENT:DrawTranslucent() ISLA.C.DibujarEfectos(self) end

function ENT:Think()
	ISLA.C.Cuida(self)
	self:SetNextClientThink(CurTime() + .02)
	return true
end

function ENT:OnRemove(entero)
	if (entero) then return end
	ISLA.C.Olvida(self:EntIndex())
end

