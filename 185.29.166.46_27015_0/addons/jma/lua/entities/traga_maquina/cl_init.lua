-- oink.industries
-- lua source: addons/jma/lua/entities/traga_maquina/cl_init.lua
include("shared.lua")

function ENT:Initialize() self:SetRenderBounds(Vector(-70, -90, -4), Vector(70, 60, 130)) end
function ENT:Draw() TRAGA.C.DibujarMaquina(self) end
function ENT:DrawTranslucent() TRAGA.C.DibujarEfectos(self) end

function ENT:Think()
	TRAGA.C.Cuida(self)
	self:SetNextClientThink(CurTime() + .02)
	return true
end

function ENT:OnRemove(entero)
	if (entero) then return end
	TRAGA.C.vistas[self:EntIndex()] = nil
end

