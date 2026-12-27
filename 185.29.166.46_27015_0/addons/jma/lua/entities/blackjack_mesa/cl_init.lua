-- oink.industries
-- lua source: addons/jma/lua/entities/blackjack_mesa/cl_init.lua
include("shared.lua")

function ENT:Initialize() self:SetRenderBounds(Vector(-90, -70, -4), Vector(90, 70, 90)) end
function ENT:Draw() BLACKJACK.C.DibujarMesa(self) end
function ENT:DrawTranslucent() BLACKJACK.C.DibujarEfectos(self) end

function ENT:Think()
	BLACKJACK.C.Cuida(self)
	self:SetNextClientThink(CurTime() + .02)
	return true
end

function ENT:OnRemove(entero)
	if (entero) then return end
	BLACKJACK.C.Olvida(self:EntIndex())
end

