-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_s/cl_ecran.lua
-- cl_ecran.lua : teinte de l'image et du ciel, secousse de caméra, messages du serveur
local S = ARK_KATON_S
S.ECRAN = S.ECRAN or { t = 0, k = 0, ciel = 0, image = -1 }
local E = S.ECRAN
-- valeurs du sort dessiné ; plusieurs sorts dans la même image : le plus fort gagne
function S.Teinter(k, ciel)
    local f = FrameNumber()
    if E.image ~= f then E.image, E.k, E.ciel = f, k, ciel else E.k, E.ciel = math.max(E.k, k), math.max(E.ciel, ciel) end
    E.t = CurTime()
end
local CM = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
-- Arkaia (12/12/2026) : les quatre crochets ne sont poses que pendant un sort (S.Eveiller, appele par chaque sort qui apparait
-- chez le client) et se retirent seuls quand plus aucun sort ne peut etre dessine ; avant, ils tournaient a chaque image chez tous.
local Dormir
local function Teinte()
    if CurTime() - E.t > 0.2 then
        if CurTime() > (E.reveil or 0) + S.DM.T_FIN + 1.5 then Dormir() end
        return
    end
    local k = math.Clamp(E.k, 0, 1)
    if k <= 0.01 then return end
    CM["$pp_colour_addr"], CM["$pp_colour_addg"], CM["$pp_colour_brightness"] = 0.05 * k, 0.012 * k, -0.08 * k
    CM["$pp_colour_contrast"], CM["$pp_colour_colour"] = 1 + 0.2 * k, 1 + 0.15 * k
    DrawColorModify(CM)
end
local M_GRAD = Material("gui/gradient_up")
local function Ciel(c)
    render.OverrideDepthEnable(true, false)
    cam.Start2D()
    surface.SetDrawColor(30, 7, 10, 248 * c)
    surface.DrawRect(0, 0, ScrW(), ScrH())
    surface.SetMaterial(M_GRAD)
    surface.SetDrawColor(205, 58, 18, 200 * c)
    surface.DrawTexturedRect(0, ScrH() * 0.25, ScrW(), ScrH() * 0.75)
    cam.End2D()
    render.OverrideDepthEnable(false, false)
end
-- après le ciel 3D (collines lointaines comprises) ; carte sans ciel 3D : sur le ciel 2D
local function AvantCiel() S.DANS_CIEL = true end
local function ApresCiel()
    S.DANS_CIEL = false
    E.ciel3d = CurTime()
    if CurTime() - E.t > 0.2 or E.ciel < 0.01 then return end
    Ciel(math.Clamp(E.ciel, 0, 1))
end
local function ApresCiel2D()
    if CurTime() - (E.ciel3d or -10) < 0.5 or CurTime() - E.t > 0.2 or E.ciel < 0.01 then return end
    Ciel(math.Clamp(E.ciel, 0, 1))
end
local eveille = false
function S.Eveiller()
    E.reveil = CurTime()
    if eveille then return end
    eveille = true
    hook.Add("RenderScreenspaceEffects", "ArkKatonS_Teinte", Teinte)
    hook.Add("PreDrawSkyBox", "ArkKatonS_Ciel", AvantCiel)
    hook.Add("PostDrawSkyBox", "ArkKatonS_Ciel", ApresCiel)
    hook.Add("PostDraw2DSkyBox", "ArkKatonS_Ciel", ApresCiel2D)
end
function Dormir()
    eveille = false
    S.DANS_CIEL = false
    hook.Remove("RenderScreenspaceEffects", "ArkKatonS_Teinte")
    hook.Remove("PreDrawSkyBox", "ArkKatonS_Ciel")
    hook.Remove("PostDrawSkyBox", "ArkKatonS_Ciel")
    hook.Remove("PostDraw2DSkyBox", "ArkKatonS_Ciel")
end
function S.Secouer(amp, dur) util.ScreenShake(EyePos(), amp, 12, dur, 500) end
net.Receive("ArkKatonS_Brule", function()
    local e, i, d = net.ReadEntity(), net.ReadUInt(13), net.ReadFloat()
    if IsValid(e) then e.DMBR = e.DMBR or {} e.DMBR[i] = CurTime() + d end
end)
net.Receive("ArkKatonS_Geste", function()
    local p = net.ReadEntity()
    if IsValid(p) and p:IsPlayer() then p:AnimRestartGesture(GESTURE_SLOT_CUSTOM, ACT_FLINCH_PHYSICS, true) end
end)

