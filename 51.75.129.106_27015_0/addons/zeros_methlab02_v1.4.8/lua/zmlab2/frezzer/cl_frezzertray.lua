-- oink.industries
-- lua source: addons/zeros_methlab02_v1.4.8/lua/zmlab2/frezzer/cl_frezzertray.lua
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.8 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.FrezzerTray = zmlab2.FrezzerTray or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 964f482cbb8fc64ecdc3b0a6315542d2c853b272ef7871b29b57ac0d581f9cbf
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f1371a994ddd0f6018f1ee6fcf4f2802a7343f66d36f0f5b2ec8a365e80b30be

/*
    ProcessState
    0 = Empty
    1 = Liquid
    2 = Frozen
*/

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f7a6cf6b69381daa018eeb7b28304b1dbbdf2774499a979b5b0b8b66cebe9143

function zmlab2.FrezzerTray.Initialize(FrezzerTray)
    // Fixes the tray follwing the frezzer attachments correctly
	//FrezzerTray:SetPredictable(true) BUG Causes the entity while being moved to look like its lagging
end

function zmlab2.FrezzerTray.Draw(FrezzerTray)
    if zmlab2.config.Frezzer.Tray_DisplayState and zclib.util.InDistance(LocalPlayer():GetPos(),FrezzerTray:GetPos(), 1000) and zclib.Convar.Get("zmlab2_cl_drawui") == 1 then

        cam.Start3D2D(FrezzerTray:LocalToWorld(Vector(0, 0, 0.5)), FrezzerTray:LocalToWorldAngles(Angle(0, 180, 0)), 0.5)
            local state = FrezzerTray:GetProcessState()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 503159e145157bd5c16a1b221b564f22d13a5e325631046adf4473facaec61d4

            if state == 1 then
                surface.SetDrawColor(color_white)
                surface.SetMaterial(zclib.Materials.Get("icon_box01"))
                surface.DrawTexturedRectRotated(0, 0, 20, 20, 0)

                surface.SetDrawColor(color_white)
                surface.SetMaterial(zclib.Materials.Get("icon_cold"))
                surface.DrawTexturedRectRotated(0, 0, 15, 15, 0)
            elseif state == 2 then
                surface.SetDrawColor(color_white)
                surface.SetMaterial(zclib.Materials.Get("icon_box01"))
                surface.DrawTexturedRectRotated(0, 0, 20, 20, 0)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 33f56521df377004301dcf7ac8ae3e37aa9274160667e64d185445c32a432b7e

                surface.SetDrawColor(color_white)
                surface.SetMaterial(zclib.Materials.Get("icon_breaking"))
                surface.DrawTexturedRectRotated(0, 0, 15, 15, 0)
            end
        cam.End3D2D()
    end
end

