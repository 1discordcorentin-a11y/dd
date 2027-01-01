-- oink.industries
-- lua source: addons/lp_bar/lua/lp_bar/cl_ivresse.lua
--[[-------------------------------------------------------------------------
    lp_bar 2.1.0 : effets de l'alcool (client, joueur local seulement) — nettement visibles
    Taux lu dans les NW2 posées par le serveur (calcul partagé LPBar.Taux). Trois paliers (Config.Alcool) :
      ≥ Effets   (0,3 g/L, ~1-2 verres)  ÉMÉCHÉ   : flou de mouvement, l'écran tangue doucement, couleurs chaudes.
      ≥ Fort     (0,6 g/L, ~3 verres)    IVRE     : vision double qui ondule, tangage marqué (rotation de l'écran),
                                                    bords assombris, la vue dérive, on marche de travers.
      ≥ TresFort (1,2 g/L, ~5-6 verres)  IVRE MORT : vision double forte, voiles noirs par vagues, trébuche
                                                    (secousse de la vue + pas de côté) toutes les 6 à 14 s.
    Intensité continue entre les paliers (pas de saut brutal), qui retombe avec l'élimination.
    Rendu : copie de l'image (_rt_FullFrameFB) redessinée tournée / décalée par-dessus l'image normale.
    Coût : rien en dessous de 0,3 g/L ; au-dessus, 1 copie d'écran + 2 à 3 dessins plein écran par image.
---------------------------------------------------------------------------]]
local B = LPBar
local cfg = B.Config.Alcool
local TRES = cfg.TresFort or (cfg.Fort * 2)

local ecran = CreateMaterial("LPBarIvresseEcran", "UnlitGeneric", {
    ["$basetexture"] = "_rt_FullFrameFB", ["$translucent"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1, ["$ignorez"] = 1,
})
local gradH, gradB = Material("vgui/gradient-u"), Material("vgui/gradient-d")
local gradG, gradD = Material("vgui/gradient-l"), Material("vgui/gradient-r")

-- 0..1 entre deux seuils
local function entre(t, a, b) return math.Clamp((t - a) / math.max(0.01, b - a), 0, 1) end

local function taux()
    local moi = LocalPlayer()
    if not IsValid(moi) or not moi:Alive() then return 0 end
    return B.Taux(moi)
end
B.TauxLocal = taux

---------------------------------------------------------------- image
hook.Add("RenderScreenspaceEffects", "LPBar.Ivresse", function()
    local t = taux()
    if t < cfg.Effets then return end
    local k1 = entre(t, cfg.Effets, cfg.Fort)          -- éméché → ivre
    local k2 = entre(t, cfg.Fort, TRES)                 -- ivre → ivre mort
    local k3 = entre(t, TRES, cfg.Max)                  -- ivre mort → maximum
    local temps = CurTime()
    local w, h = ScrW(), ScrH()

    -- 1. tangage : toute l'image tourne et ondule (agrandie pour ne pas montrer les bords)
    render.UpdateScreenEffectTexture()
    cam.Start2D()
    local roll = math.sin(temps * 0.9) * (1.2 * k1 + 3.5 * k2 + 2.5 * k3) + math.sin(temps * 2.3) * 0.6 * k2
    local echelle = 1.04 + 0.05 * k2 + 0.03 * k3
    local dx = math.sin(temps * 0.6) * w * 0.006 * (k1 + k2)
    local dy = math.cos(temps * 0.8) * h * 0.005 * (k1 + k2)
    surface.SetMaterial(ecran)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRectRotated(w / 2 + dx, h / 2 + dy, w * echelle, h * echelle, roll)

    -- 2. vision double : la même image décalée, qui s'écarte et se rapproche
    if t >= cfg.Fort * 0.75 then
        local kd = math.Clamp(entre(t, cfg.Fort * 0.75, cfg.Fort) * 0.6 + k2 * 0.7 + k3 * 0.3, 0, 1)
        local ecart = (0.012 + 0.03 * k2 + 0.02 * k3) * w * (0.55 + 0.45 * math.sin(temps * 1.3))
        local a = 70 + 60 * kd
        surface.SetDrawColor(255, 255, 255, a)
        surface.DrawTexturedRectRotated(w / 2 + dx + ecart, h / 2 + dy - ecart * 0.25, w * echelle, h * echelle, roll + 1.5 * kd)
        if k2 > 0.4 then
            surface.SetDrawColor(255, 255, 255, a * 0.45)
            surface.DrawTexturedRectRotated(w / 2 + dx - ecart * 0.8, h / 2 + dy + ecart * 0.3, w * echelle, h * echelle, roll - kd)
        end
    end

    cam.End2D()

    -- 3. flou de mouvement (traînées) et couleurs chaudes / délavées
    DrawMotionBlur(0.12 - 0.07 * k2, 0.55 + 0.35 * k1 + 0.1 * k2, 0.01)
    DrawColorModify({
        ["$pp_colour_addr"] = 0.02 * k1 + 0.02 * k2, ["$pp_colour_addg"] = 0.008 * k1, ["$pp_colour_addb"] = 0,
        ["$pp_colour_brightness"] = -0.02 * k2 - 0.04 * k3, ["$pp_colour_contrast"] = 1 + 0.1 * k1 - 0.1 * k3,
        ["$pp_colour_colour"] = 1 + 0.15 * k1 - 0.35 * k2 - 0.25 * k3,
        ["$pp_colour_mulr"] = 0.4 * k1, ["$pp_colour_mulg"] = 0.1 * k1, ["$pp_colour_mulb"] = 0,
    })

    -- 4. bords assombris (vignette) qui « respirent », et voiles noirs par vagues au-delà d'« ivre mort »
    cam.Start2D()
    local v = (0.35 * k1 + 0.45 * k2 + 0.2 * k3) * (0.85 + 0.15 * math.sin(temps * 1.7))
    if v > 0.01 then
        local bord = math.floor(h * (0.18 + 0.12 * k2 + 0.15 * k3))
        surface.SetDrawColor(0, 0, 0, 255 * v)
        surface.SetMaterial(gradB) surface.DrawTexturedRect(0, 0, w, bord)
        surface.SetMaterial(gradH) surface.DrawTexturedRect(0, h - bord, w, bord)
        surface.SetMaterial(gradD) surface.DrawTexturedRect(0, 0, bord, h)
        surface.SetMaterial(gradG) surface.DrawTexturedRect(w - bord, 0, bord, h)
    end
    if k2 > 0.5 then
        local vague = math.max(0, math.sin(temps * 0.45)) ^ 6 * (0.35 + 0.5 * k3)
        if vague > 0.01 then
            surface.SetDrawColor(0, 0, 0, 255 * vague)
            surface.DrawRect(0, 0, w, h)
        end
    end
    cam.End2D()
end)

---------------------------------------------------------------- vue et déplacements (à pied)
local prochaineChute, chute = 0, nil
hook.Add("CreateMove", "LPBar.Ivresse", function(cmd)
    local moi = LocalPlayer()
    if not IsValid(moi) or not moi:Alive() or moi:InVehicle() then return end
    local t = B.Taux(moi)
    if t < cfg.Effets then return end
    local k1 = entre(t, cfg.Effets, cfg.Fort)
    local k2 = entre(t, cfg.Fort, TRES)
    local k3 = entre(t, TRES, cfg.Max)
    local ft = FrameTime()
    local temps = CurTime()

    -- la vue dérive (le joueur doit corriger à la souris)
    local a = cmd:GetViewAngles()
    a.y = a.y + math.sin(temps * 0.7) * (3 * k1 + 9 * k2 + 6 * k3) * ft
    a.p = math.Clamp(a.p + math.sin(temps * 1.1 + 1.3) * (1.5 * k1 + 5 * k2) * ft, -89, 89)

    -- on marche de travers : la marche tire d'un côté puis de l'autre
    local avance = cmd:GetForwardMove()
    if k1 > 0.5 and (avance ~= 0 or cmd:GetSideMove() ~= 0) then
        local derive = math.sin(temps * 0.9 + 0.7) * (0.25 * k1 + 0.45 * k2 + 0.3 * k3)
        cmd:SetSideMove(cmd:GetSideMove() + math.abs(avance ~= 0 and avance or 200) * derive)
        if k2 > 0 then cmd:SetForwardMove(avance * (1 - 0.25 * k2)) end
    end

    -- ivre mort : trébuche de temps en temps (secousse + pas de côté pendant 0,6 s)
    if k2 >= 0.99 or k3 > 0 then
        if temps > prochaineChute then
            prochaineChute = temps + math.Rand(6, 14) * (1 - 0.4 * k3)
            chute = { fin = temps + 0.6, cote = math.random(0, 1) == 0 and -1 or 1 }
            moi:EmitSound("player/pl_fallpain1.wav", 45, math.random(105, 120), 0.35)
        end
        if chute and temps < chute.fin then
            local p = (chute.fin - temps) / 0.6
            a.r = 0
            a.p = math.Clamp(a.p + 22 * p * ft, -89, 89)
            a.y = a.y + chute.cote * 30 * p * ft
            cmd:SetSideMove(chute.cote * 260 * p)
            cmd:SetForwardMove(cmd:GetForwardMove() * 0.3)
        end
    else
        prochaineChute = math.max(prochaineChute, temps + 4)
    end
    cmd:SetViewAngles(a)
end)

