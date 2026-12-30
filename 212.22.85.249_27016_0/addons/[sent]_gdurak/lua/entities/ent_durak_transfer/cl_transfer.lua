-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/entities/ent_durak_transfer/cl_transfer.lua
local BASE = baseclass.Get("ent_durak_base")

local mat

local function icon()
    mat = mat or Material("cards/transfer.png", "noclamp smooth")
    return mat
end

function ENT:TransferIconPos(pos, ang, top)
    local colStep = self.CardW + 4

    local ax = -colStep
    local ay = -3 + self.CardW + self.CardH

    return pos + ang:Forward() * ax + ang:Right() * ay + ang:Up() * (top + self.Lift)
end

function ENT:DrawTransferIcon(pos, ang, top)
    if not durak.CanTransfer(self, durak.MySeat()) then return end

    local m = icon()
    if not m or m:IsError() then return end

    local w, h = self.CardW, self.CardH
    local iconPos = self:TransferIconPos(pos, ang, top)

    cam.Start3D2D(iconPos, Angle(0, ang.y, 0), 0.1)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(m)
        surface.DrawTexturedRect(-w * 5, -h * 5, w * 10, h * 10)
    cam.End3D2D()
end

function ENT:DrawTranslucent()
    BASE.DrawTranslucent(self)

    self:DrawTransferIcon(self:GetPos(), self:GetAngles(), self:Top())
end
