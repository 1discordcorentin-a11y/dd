-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_entr_reco_cible/cl_init.lua
include("shared.lua")

-- Bascule animée (0,35 s) : le serveur pose la silhouette d'un coup (collisions justes), le client dessine la bascule
-- entre la pose levée (PosBase / AngBase) et la pose couchée, avec LBDH_ENTR.Reco.Pose (même calcul des deux côtés).
local DUREE = 0.35

function ENT:Draw()
    local R = LBDH_ENTR and LBDH_ENTR.Reco
    local k = math.Clamp((CurTime() - self:GetNW2Float("LeveeT", 0)) / DUREE, 0, 1)
    if R and k < 1 then
        local pb, ab = self:GetNW2Vector("PosBase"), self:GetNW2Angle("AngBase")
        if pb and ab and pb:LengthSqr() > 0 then
            local levee = self:GetNW2Bool("Levee", true)
            local e = k * k * (3 - 2 * k)               -- douceur
            local frac = levee and e or (1 - e)
            local pos, ang = R.Pose(pb, ab, self:OBBMins(), self:OBBMaxs(), frac)
            self:SetRenderOrigin(pos)
            self:SetRenderAngles(ang)
            self:SetupBones()
            self:DrawModel()
            self:SetRenderOrigin(nil)
            self:SetRenderAngles(nil)
            return
        end
    end
    self:DrawModel()
end

