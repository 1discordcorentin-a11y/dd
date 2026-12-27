-- oink.industries
-- lua source: addons/jma/lua/entities/lastcard_mesa/cl_init.lua
include("shared.lua")

function ENT:Initialize() self:SetRenderBounds(Vector(-90, -90, -4), Vector(90, 90, 100)) end
function ENT:Draw() LASTCARD.C.DibujarMesa(self) end
function ENT:DrawTranslucent() LASTCARD.C.DibujarEfectos(self) end

function ENT:Think()
	LASTCARD.C.Cuida(self)
	self:SetNextClientThink(CurTime() + .02)
	return true
end

function ENT:OnRemove(entero)
	if (entero) then return end
	LASTCARD.C.Olvida(self:EntIndex())
end

