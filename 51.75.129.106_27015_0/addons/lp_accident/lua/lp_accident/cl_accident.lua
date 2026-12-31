-- oink.industries
-- lua source: addons/lp_accident/lua/lp_accident/cl_accident.lua
--[[-------------------------------------------------------------------------
    lp_accident : client
    Effet d'écran après un accident, proportionnel à sa violence :
    noir (perte de connaissance), puis vision trouble et terne qui revient peu à peu ; paupières lourdes et battements
    de cœur pour les accidents graves ; sifflement dans les oreilles.
    Le hook d'affichage n'existe que pendant l'effet.

    1.1.3 : « player/heartbeat1.wav » est un son EN BOUCLE. Lancé par EmitSound (1.1.0 à 1.1.2), il ne s'arrêtait jamais.
    Il est maintenant joué par un CSoundPatch que l'on baisse puis que l'on coupe nous-mêmes, avec un minuteur de sécurité.
---------------------------------------------------------------------------]]
local cfg = LPAccident.Config
local debut, noir, sonne, force, niveau = 0, 0, 1, 0, 0
local OUVERTURE = 1.2               -- secondes pour rouvrir les yeux après le noir
local SON_COEUR = "player/heartbeat1.wav"
local coeur, coeurBat, sifflement = nil, false, false
local couleur = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}

-- fin de l'effet : plus d'affichage, plus aucun son
local function arreter()
    hook.Remove("RenderScreenspaceEffects", "LPAccident")
    timer.Remove("LPAccident.Fin")
    if coeur then coeur:Stop() end
    coeur, coeurBat = nil, false
    local lp = LocalPlayer()
    if IsValid(lp) then
        lp:StopSound(SON_COEUR)                         -- aussi un battement lancé par une ancienne version
        if sifflement then lp:SetDSP(1, false) end      -- filtre sonore remis au neutre (comme Glide en sortie de véhicule)
    end
    sifflement = false
end

local function dessiner()
    local t = CurTime() - debut
    local lp = LocalPlayer()
    if t >= noir + sonne or t < 0 or not IsValid(lp) or not lp:Alive() then return arreter() end
    if t < noir then                                    -- inconscient : écran noir
        couleur["$pp_colour_brightness"], couleur["$pp_colour_contrast"], couleur["$pp_colour_colour"] = -1, 1, 0
        DrawColorModify(couleur)
        return
    end
    local u = t - noir
    local k = 1 - u / sonne                             -- 1 juste après le choc → 0 à la fin
    local p = (0.35 + 0.65 * force) * k
    local yeux = noir > 0 and math.min(u / OUVERTURE, 1) or 1
    local paupieres = niveau >= 3 and 0.22 * p * (0.5 + 0.5 * math.sin(u * 2.4)) or 0
    DrawMotionBlur(0.6 - 0.52 * p, math.min(1, p * 1.5), 0.01)
    couleur["$pp_colour_brightness"] = -(1 - yeux) - (0.10 * p + paupieres) * yeux
    couleur["$pp_colour_contrast"] = 1 + 0.15 * p
    couleur["$pp_colour_colour"] = 1 - 0.65 * p
    DrawColorModify(couleur)
    if cfg.Coeur and niveau >= 3 then                   -- battements de cœur : pendant les deux premiers tiers, puis ils s'éteignent
        if k > 0.35 then
            if not coeurBat then
                coeur = coeur or CreateSound(lp, SON_COEUR)
                coeur:PlayEx(0.25 + 0.35 * p, 100)
                coeurBat = true
            end
        elseif coeurBat then
            coeur:FadeOut(1.5)
            coeurBat = false
        end
    end
end

net.Receive("LPAccident.Choc", function()
    local n, f, s, b = net.ReadUInt(3), net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
    if f ~= f or s ~= s or b ~= b or s <= 0 then return end
    arreter()                                           -- un effet précédent encore en cours est remplacé proprement
    niveau = n
    force = math.Clamp(f, 0, 1)
    sonne = math.Clamp(s, 0.5, 60)
    noir = math.Clamp(b, 0, 20)
    debut = CurTime()
    hook.Add("RenderScreenspaceEffects", "LPAccident", dessiner)
    -- sécurité : si l'affichage ne tourne pas à ce moment-là (menu, changement de carte), les sons sont coupés quand même
    timer.Create("LPAccident.Fin", noir + sonne + 0.5, 1, arreter)
    local lp = LocalPlayer()
    if cfg.Son and niveau >= 2 and IsValid(lp) then
        lp:SetDSP(cfg.Son, false)
        sifflement = true
    end
end)

