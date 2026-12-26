-- oink.industries
-- lua source: addons/boitedemun/lua/entities/boitedemunlimule/cl_init.lua
include("shared.lua")

--[[ Boîte de munitions : étiquette au-dessus de la boîte.
     10/11 : refaite avec LimuleLib v3 (icône Phosphor et police de la lib). Avant : une police « Mojito.Equipement.Font18 »
     qui n'existe nulle part (le jeu retombait sur sa police par défaut) et un Material() relu à chaque image.
     Le menu « Ravitaillement Médical » qui suivait est retiré : ses réglages (ENT.MedicalConfig) n'étaient définis
     nulle part, il ne s'ouvrait donc jamais ; le ravitaillement médical se fait à la caisse médicale
     (limule_medical_box). Sans la lib v3 : le nom en police du jeu. ]]

local DISTANCE = 400 * 400

function ENT:Draw()
    self:DrawModel()

    local ply = LocalPlayer()
    if not IsValid(ply) or ply:GetPos():DistToSqr(self:GetPos()) > DISTANCE then return end

    local UI = Limule and Limule.UI
    local pos = self:GetPos() + Vector(0, 0, 25)
    cam.Start3D2D(pos, Angle(0, ply:EyeAngles().y - 90, 90), 0.1)
        if UI and UI.Colors and UI.Font and UI.DrawIcon and UI.RoundRect then
            local C = UI.Colors
            -- pastille : icône dans un rond, nom à côté
            local police = UI.Font(20, 700)
            surface.SetFont(police)
            local tw = surface.GetTextSize("Munitions")
            local w, h = 44 + 10 + tw + 20, 44
            UI.RoundRect(-w / 2, -h / 2, w, h, h / 2, C.Surface1)
            UI.RoundRect(-w / 2 + 4, -h / 2 + 4, 36, 36, 18, UI.Mix(C.Surface1, C.Accent, 0.2))
            UI.DrawIcon("package", -w / 2 + 22, 0, 18, C.Accent)
            draw.SimpleText("Munitions", police, -w / 2 + 54, 0, C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText("Munitions", "DermaLarge", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    cam.End3D2D()
end

