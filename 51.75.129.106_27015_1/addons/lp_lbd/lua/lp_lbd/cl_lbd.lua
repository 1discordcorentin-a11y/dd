-- oink.industries
-- lua source: addons/lp_lbd/lua/lp_lbd/cl_lbd.lua
--[[-------------------------------------------------------------------------
    lp_lbd : client — balle visible en vol, effets d'écran de la cible, confirmation de touche du tireur
    Rien n'est envoyé au serveur. Les hooks de dessin n'existent que pendant qu'ils servent.
---------------------------------------------------------------------------]]
local L = LPLBD
local cfg = L.Config

-- bras opaques alors que l'arme c_smg1 est masquée (voir weapons/lp_lbd.lua)
hook.Add("PreDrawPlayerHands", "LPLBD.Bras", function(_, _, _, arme)
    if IsValid(arme) and arme:GetClass() == cfg.Classe then render.SetBlend(1) end
end)

---------------------------------------------------------------- balles en vol (visuel seulement)
local balles = {}
local NOIR = Color(11, 20, 40)

local function dessiner()
    local dt = FrameTime()
    local t = CurTime()
    for i = #balles, 1, -1 do
        local b = balles[i]
        local vers = L.Avancer(b, dt)
        local tr = util.TraceLine({ start = b.pos, endpos = vers, filter = b.tireur, mask = MASK_SHOT })
        if tr.Hit or t >= b.fin then
            if tr.Hit then
                local e = EffectData()
                e:SetOrigin(tr.HitPos)
                e:SetNormal(tr.HitNormal)
                e:SetScale(0.6)
                util.Effect("GlassImpact", e, true, true)
            end
            table.remove(balles, i)
        else
            b.pos = vers
            render.SetColorMaterial()
            render.DrawSphere(b.pos, 1.3, 8, 8, NOIR)
        end
    end
    if #balles == 0 then hook.Remove("PostDrawOpaqueRenderables", "LPLBD.Balles") end
end

net.Receive("LPLBD.Tir", function()
    local src, vel, tireur = net.ReadVector(), net.ReadVector(), net.ReadEntity()
    if #balles >= 16 then return end
    balles[#balles + 1] = { pos = src, vel = vel, tireur = tireur, fin = CurTime() + cfg.DureeVol }
    hook.Add("PostDrawOpaqueRenderables", "LPLBD.Balles", dessiner)
    -- fumée à la bouche
    local e = EffectData()
    e:SetOrigin(src + vel:GetNormalized() * 30)
    e:SetNormal(vel:GetNormalized())
    e:SetScale(1)
    util.Effect("MuzzleEffect", e, true, true)
end)

---------------------------------------------------------------- cible : sonnée
local sonneDebut, sonneFin, sonneTete = 0, 0, false
local TAB = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }

local function force()
    local t = CurTime()
    if t >= sonneFin then return 0 end
    local reste = (sonneFin - t) / math.max(0.1, sonneFin - sonneDebut)
    return math.Clamp(reste * 1.4, 0, 1)          -- plein effet au début, s'estompe sur la fin
end

local function ecran()
    local f = force()
    if f <= 0 or not LocalPlayer():Alive() then
        hook.Remove("RenderScreenspaceEffects", "LPLBD.Sonne")
        hook.Remove("HUDPaint", "LPLBD.Sonne")
        return
    end
    TAB["$pp_colour_colour"] = 1 - 0.65 * f
    TAB["$pp_colour_contrast"] = 1 + 0.15 * f
    TAB["$pp_colour_brightness"] = -0.04 * f
    DrawColorModify(TAB)
    DrawMotionBlur(0.25, (sonneTete and 0.85 or 0.6) * f, 0.01)
end

local function bandeau()
    local reste = sonneFin - CurTime()
    if reste <= 0 then return end
    local w, h = ScrW(), ScrH()
    -- voile rouge bref au moment de l'impact
    local flash = math.Clamp(1 - (CurTime() - sonneDebut) / 0.35, 0, 1)
    if flash > 0 then
        surface.SetDrawColor(150, 10, 10, 110 * flash)
        surface.DrawRect(0, 0, w, h)
    end
    local txt = "Touché par une balle de défense · ralenti " .. math.ceil(reste) .. " s"
    surface.SetFont("LPLBD.Bandeau")
    local tw, th = surface.GetTextSize(txt)
    local x, y = (w - tw) / 2 - 14, h * 0.78
    draw.RoundedBox(6, x, y, tw + 28, th + 14, Color(11, 20, 40, 210))
    surface.SetDrawColor(214, 64, 52, 255)
    surface.DrawRect(x, y + th + 12, (tw + 28) * math.Clamp(reste / math.max(0.1, sonneFin - sonneDebut), 0, 1), 2)
    draw.SimpleText(txt, "LPLBD.Bandeau", w / 2, y + 7, Color(243, 239, 227), TEXT_ALIGN_CENTER)
end

surface.CreateFont("LPLBD.Bandeau", { font = "Montserrat", size = 19, weight = 600, extended = true })

net.Receive("LPLBD.Sonne", function()
    local duree = net.ReadFloat()
    sonneTete = net.ReadBool()
    sonneDebut = CurTime()
    sonneFin = math.max(sonneFin, sonneDebut + math.Clamp(duree, 0, 15))
    hook.Add("RenderScreenspaceEffects", "LPLBD.Sonne", ecran)
    hook.Add("HUDPaint", "LPLBD.Sonne", bandeau)
    surface.PlaySound("player/pl_pain" .. math.random(5, 7) .. ".wav")
end)

---------------------------------------------------------------- tireur : confirmation de touche
local toucheFin, toucheTete = 0, false
local function croix()
    local reste = toucheFin - CurTime()
    if reste <= 0 then hook.Remove("HUDPaint", "LPLBD.Touche") return end
    local a = 255 * math.Clamp(reste / 0.25, 0, 1)
    local x, y = ScrW() / 2, ScrH() / 2
    surface.SetDrawColor(toucheTete and 255 or 240, toucheTete and 120 or 240, toucheTete and 110 or 236, a)
    for _, d in ipairs({ { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } }) do
        surface.DrawLine(x + d[1] * 6, y + d[2] * 6, x + d[1] * 12, y + d[2] * 12)
    end
end
net.Receive("LPLBD.Touche", function()
    toucheTete = net.ReadBool()
    toucheFin = CurTime() + 0.25
    hook.Add("HUDPaint", "LPLBD.Touche", croix)
    surface.PlaySound(cfg.Sons.Touche)
end)

