-- oink.industries
-- lua source: addons/jma/lua/entities/ruleta_mesa/cl_init.lua
include("shared.lua")

function ENT:Initialize() self:SetRenderBounds(Vector(-90, -70, -4), Vector(90, 70, 90)) end
function ENT:Draw() RULETA.C.DibujarMesa(self) end
function ENT:DrawTranslucent() RULETA.C.DibujarEfectos(self) end

function ENT:Think()
	RULETA.C.Cuida(self)
	self:SetNextClientThink(CurTime() + .02)
	return true
end

function ENT:OnRemove(entero)
	if (entero) then return end
	RULETA.C.Olvida(self:EntIndex())
end

