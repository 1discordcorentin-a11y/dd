-- oink.industries
-- lua source: addons/ark_luge/lua/entities/ark_luge_comptoir/cl_init.lua
include("shared.lua")

ENT.RenderGroup = RENDERGROUP_BOTH

local LOIN2 = 1600 * 1600
local VERRE = Color(13, 17, 25)

function ENT:Initialize()
    self:SetRenderBounds(Vector(-90, -250, -30), Vector(90, 90, 130))
end

--- Le tableau se tient à côté de l'étal, tourné vers celui qui s'inscrit.
local function Place(self)
    local a = self:GetAngles()
    local o = self:GetPos() + a:Forward() * 26 + a:Right() * 160
    a:RotateAroundAxis(a:Up(), 18)
    return o, a
end

-- Deux jalons à lanterne tiennent le tableau.
function ENT:Draw()
    local o, a = Place(self)
    self.jalons = self.jalons or {}
    for k, sg in ipairs({ -1, 1 }) do
        local m = self.jalons[k]
        if not IsValid(m) then
            m = ClientsideModel(ARK_LUGE.LAMPADAIRE, RENDERGROUP_OPAQUE)
            if not IsValid(m) then return end
            m:SetNoDraw(true)
            self.jalons[k] = m
        end
        m:SetPos(o + a:Right() * (63 * sg))
        m:SetAngles(Angle(0, a.y - 90, 0))
        m:SetupBones()
        m:DrawModel()
    end
end

function ENT:DrawTranslucent()
    if not ARK_LUGE or EyePos():DistToSqr(self:GetPos()) > LOIN2 then return end
    local o, a = Place(self)
    local devant = (EyePos() - o):Dot(a:Forward()) > 0
    local haut = o + a:Up() * 106
    local b = Angle(0, a.y + (devant and 90 or -90), 90)
    cam.Start3D2D(haut, b, 0.105)
        if devant then
            ARK_LUGE.DessinerTableau()
        else
            surface.SetDrawColor(VERRE)
            surface.DrawRect(-550, 0, 1100, 760)
        end
    cam.End3D2D()
end

function ENT:OnRemove()
    for _, m in ipairs(self.jalons or {}) do if IsValid(m) then m:Remove() end end
end

