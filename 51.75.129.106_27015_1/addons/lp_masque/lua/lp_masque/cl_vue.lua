-- oink.industries
-- lua source: addons/lp_masque/lua/lp_masque/cl_vue.lua
--[[-------------------------------------------------------------------------
    lp_masque : vue sous le masque, touche, respiration (client, joueur local)

    Vue à la première personne seulement (rien en 3e personne : on voit alors le masque sur le personnage).
      - mettre : le contour du masque descend du haut de l'écran, bref noir au moment où il passe
        devant les yeux ; enlever : l'inverse ;
      - porté : contour intérieur du masque, image un peu assombrie et désaturée, buée qui monte
        à chaque expiration (plus forte en courant), respiration filtrée.
    Dessiné sous l'interface (HUDPaintBackground) : le HUD reste lisible.
---------------------------------------------------------------------------]]
local M = LPMasque
local cfg = M.Config
local V = cfg.Vue

local matVue = Material("libertyparis/masque/vue_masque.png", "smooth")
local matBuee = Material("libertyparis/masque/buee.png", "smooth")
local vueOk = matVue and not matVue:IsError()
local bueeOk = matBuee and not matBuee:IsError()

---------------------------------------------------------------- touche
local cvTouche = CreateClientConVar("lp_masque_touche", tostring(cfg.Touche), true, false,
    "Touche du masque à gaz (code KEY_*, ex. " .. KEY_H .. " = H)")

local dernier = 0
function M.Demander()
    if CurTime() - dernier < 0.4 then return end
    dernier = CurTime()
    net.Start("LPMasque.Basculer")
    net.SendToServer()
end
concommand.Add("lp_masque", function() M.Demander() end, nil, "Mettre / enlever le masque à gaz")

hook.Add("PlayerButtonDown", "LPMasque.Touche", function(ply, bouton)
    if ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
    if bouton ~= cvTouche:GetInt() then return end
    if gui.IsGameUIVisible() or ply:IsTyping() or vgui.GetKeyboardFocus() ~= nil then return end
    M.Demander()
end)

---------------------------------------------------------------- état de la vue
local function lisse(a, b, x) x = math.Clamp((x - a) / (b - a), 0, 1) return x * x * (3 - 2 * x) end

-- couverture (0 : pas de masque, 1 : masque en place) et voile noir du passage devant les yeux
local function couverture(ply)
    local e = ply:GetNW2Int("LPMasque", 0)
    if e == M.AUCUN then return 0, 0 end
    if e == M.PORTE then return 1, 0 end
    local p = M.Avancement(ply)
    local noir = math.max(0, 1 - math.abs(p - 0.5) / 0.12) * 0.75
    if e == M.MISE then return lisse(0.30, 0.58, p), noir end
    return 1 - lisse(0.42, 0.70, p), noir
end

local function premierePersonne(ply)
    return IsValid(ply) and ply:Alive() and not ply:ShouldDrawLocalPlayer() and GetViewEntity() == ply
end

---------------------------------------------------------------- respiration (cycle rejoué, hauteur variable)
local prochainSouffle, debutCycle, dureeCycle, effort = 0, 0, cfg.Sons.DureeCycle, 0
local function enCourse(ply)
    return ply:KeyDown(IN_SPEED) and ply:GetVelocity():Length2DSqr() > 150 * 150
end

hook.Add("Think", "LPMasque.Respiration", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() or ply:GetNW2Int("LPMasque", 0) ~= M.PORTE then
        prochainSouffle = 0
        return
    end
    effort = Lerp(FrameTime() * 0.6, effort, enCourse(ply) and 1 or 0)
    local t = CurTime()
    if prochainSouffle == 0 then prochainSouffle = t + 0.4 end
    if t >= prochainSouffle then
        local hauteur = math.random(96, 104) + effort * 14
        dureeCycle = cfg.Sons.DureeCycle * 100 / hauteur + (1 - effort) * math.Rand(0.3, 0.9)
        debutCycle = t
        prochainSouffle = t + dureeCycle
        if V.Respiration > 0 then
            ply:EmitSound(cfg.Sons.Respiration, 60, hauteur, V.Respiration * (0.85 + effort * 0.3), CHAN_STATIC)
        end
    end
end)

-- buée : monte avec l'expiration (≈ 43 % → 85 % du cycle sonore), puis s'efface
local function buee()
    if debutCycle == 0 then return 0 end
    local duree = cfg.Sons.DureeCycle * 100 / (100 + effort * 14)
    local x = (CurTime() - debutCycle) / duree
    local monte = lisse(0.42, 0.62, x)
    local efface = 1 - lisse(0.70, 1.15, x)
    return monte * efface * Lerp(effort, V.Buee, V.BueeEffort)
end

---------------------------------------------------------------- dessin
hook.Add("RenderScreenspaceEffects", "LPMasque.Vue", function()
    local ply = LocalPlayer()
    if not premierePersonne(ply) then return end
    local c = couverture(ply)
    if c <= 0 then return end
    DrawColorModify({
        ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
        ["$pp_colour_brightness"] = -V.Assombrir * 0.3 * c,
        ["$pp_colour_contrast"] = 1 - V.Assombrir * 0.5 * c,
        ["$pp_colour_colour"] = 1 - V.Desaturer * c,
        ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
    })
end)

hook.Add("HUDPaintBackground", "LPMasque.Vue", function()
    local ply = LocalPlayer()
    if not premierePersonne(ply) then return end
    local c, noir = couverture(ply)
    if c <= 0 and noir <= 0 then return end
    local w, h = ScrW(), ScrH()
    -- le contour arrive par le haut (mettre) / repart vers le haut (enlever)
    local dy = -(1 - c) * h * 1.1
    if c > 0 then
        local b = buee()
        if b > 0.01 and bueeOk then
            surface.SetMaterial(matBuee)
            surface.SetDrawColor(255, 255, 255, 255 * b)
            surface.DrawTexturedRect(0, dy, w, h)
        end
        if vueOk then
            surface.SetMaterial(matVue)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRect(-w * 0.02, dy - h * 0.02, w * 1.04, h * 1.04)
        else
            -- pack de contenu absent : bords sombres simples
            surface.SetDrawColor(8, 8, 9, 235)
            surface.DrawRect(0, dy, w, h * 0.06)
            surface.DrawRect(0, dy + h * 0.86, w, h * 0.14)
            surface.DrawRect(0, dy, w * 0.04, h)
            surface.DrawRect(w * 0.96, dy, w * 0.04, h)
        end
    end
    if noir > 0 then
        surface.SetDrawColor(0, 0, 0, 255 * noir)
        surface.DrawRect(0, 0, w, h)
    end
end)

