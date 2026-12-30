-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_jikuton_zone_temporelle/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Bulle de dilatation temporelle : rendu et effets sur le joueur pris dedans.
--
-- Le dome n'est PAS un modele : il est trace (render.DrawSphere), gris sobre,
-- au rayon EXACT de la zone. Les deux modeles de sphere essayes provoquaient
-- un a-coup au premier chargement et leur rendu ne convenait pas. Ici : rien a
-- charger, rien a uploader, et le visuel colle a l'effet au centimetre.
--
-- Le joueur dilate l'est PARTOUT, pas seulement dans ses jambes :
--   * ecran desature qui traine (fantomes de mouvement) ;
--   * VISEE ralentie — la souris repond au facteur du temps ;
--   * menus qui s'ouvrent au ralenti ;
--   * sa voix parvient etouffee aux autres.
-- La verite vient de GetLaggedMovementValue, repliquee par le moteur au client
-- concerne : elle integre d'office l'immunite anti-CC et l'exclusion du
-- lanceur, aucune estimation par distance.
-- ───────────────────────────────────────────────────────────────

include("shared.lua")

-- Couleurs du dome SANS alpha fige : l'opacite vient du panneau d'equilibrage
-- (NetworkVar DomeAlpha), les deux objets sont reutilises chaque frame.
local COL_DOME_OUT = Color(155, 162, 172, 34)
local COL_DOME_IN  = Color(140, 148, 160, 24)
local COL_RING     = Color(205, 212, 222, 150)
local COL_MARKS    = Color(220, 226, 235, 190)
local COL_HOUR     = Color(245, 248, 252, 225)
local COL_MIN      = Color(215, 222, 232, 205)
local COL_SEC      = Color(170, 180, 195, 185)
local COL_HUB      = Color(240, 244, 250, 255)
local COL_GLOW     = Color(120, 128, 140, 22)

function ENT:Initialize()
    -- Le modele serveur est un cube minuscule : sans bornes de rendu elargies,
    -- le moteur cesserait de nous dessiner des que le centre sort de l'ecran.
    local r = math.max(self:GetZoneRadius(), 1000)
    self:SetRenderBounds(Vector(-r, -r, -r), Vector(r, r, r))
end

function ENT:Draw()
end

local function DrawHand(len, w, angDeg, col)
    local rad = math.rad(angDeg)
    local cx  = math.sin(rad) * len * 0.5
    local cy  = -math.cos(rad) * len * 0.5
    surface.SetDrawColor(col)
    surface.DrawTexturedRectRotated(cx, cy, w, len, -angDeg)
end

function ENT:DrawTranslucent()
    local radius = self:GetZoneRadius()
    if radius <= 0 then return end

    local pos = self:GetPos()

    -- ── Dome trace : deux passes, faces exterieures puis interieures ───────
    -- (rayon negatif = l'interieur ; sans lui le dome disparait des qu'on
    -- entre dedans). Materiau couleur unie : aucun asset.
    local domeA = self:GetDomeAlpha()
    if domeA <= 0 then domeA = 34 end
    COL_DOME_OUT.a = domeA
    COL_DOME_IN.a  = math.max(1, math.floor(domeA * 0.7))

    render.SetColorMaterial()
    render.DrawSphere(pos, radius, 32, 24, COL_DOME_OUT)
    render.DrawSphere(pos, -radius, 32, 24, COL_DOME_IN)

    -- ── Horloge au sol ─────────────────────────────────────────────────────
    local factor = self:GetTimeFactor()
    local cs = self:GetClockScale()
    local clockR = radius * (cs > 0 and cs or 0.62)

    local t      = CurTime() * factor
    local secAng = (t % 60) * 6
    local minAng = (t % 3600) * 0.1
    local hrAng  = (t % 43200) * (1 / 120)

    cam.Start3D2D(pos + Vector(0, 0, 4), Angle(0, 0, 0), 1)
        draw.NoTexture()

        surface.SetDrawColor(COL_GLOW)
        surface.DrawTexturedRectRotated(0, 0, clockR * 2.3, clockR * 2.3, 0)

        surface.SetDrawColor(COL_RING)
        for i = 0, 47 do
            local a = math.rad(i * 7.5)
            surface.DrawTexturedRectRotated(math.cos(a) * clockR, math.sin(a) * clockR,
                clockR * 0.085, 3, -i * 7.5)
        end

        surface.SetDrawColor(COL_MARKS)
        for i = 0, 11 do
            local a = math.rad(i * 30)
            local r2 = clockR * 0.9
            surface.DrawTexturedRectRotated(math.cos(a) * r2, math.sin(a) * r2,
                clockR * 0.1, 6, -i * 30 + 90)
        end

        DrawHand(clockR * 0.5,  9, hrAng,  COL_HOUR)
        DrawHand(clockR * 0.74, 6, minAng, COL_MIN)
        DrawHand(clockR * 0.88, 3, secAng, COL_SEC)

        surface.SetDrawColor(COL_HUB)
        surface.DrawTexturedRectRotated(0, 0, 14, 14, 45)
    cam.End3D2D()
end

-- ── Effets sur le joueur dilate ────────────────────────────────────────────
--
-- DOUBLE source de verite, rafraichie a 10 Hz dans une variable locale que les
-- hooks par frame se contentent de lire (jamais de GetNW par frame, regle du
-- projet) : l'echelle de temps du moteur d'abord — repliquee au client pour la
-- prediction — et le couple NWBool/NWFloat pose par le serveur en repli, au
-- cas ou la replication de l'echelle ferait defaut. L'effet ne peut plus
-- dependre d'un seul canal.
local dilF     = 1
local mouseF   = 0.25
local scrCol   = 0.22
local scrBlur  = 0.88
local menuSlow = 0.45
local nextDil  = 0

hook.Add("Think", "Jikuton_TimeZone_Factor", function()
    local now = CurTime()
    if now < nextDil then return end
    nextDil = now + 0.1

    local lp = LocalPlayer()
    if not IsValid(lp) then dilF = 1 return end

    local lagged = lp:GetLaggedMovementValue() or 1
    if lagged < 0.999 then
        dilF = lagged
    elseif lp:GetNWBool("Ark_TimeDilated", false) then
        dilF = lp:GetNWFloat("Ark_TimeFactor", 0.35)
    else
        dilF = 1
        return
    end

    -- Reglages publies par le serveur au moment de la pose : tout vient du
    -- panneau d'equilibrage, rien n'est fige dans ce fichier.
    mouseF   = lp:GetNWFloat("Ark_TimeMouse",   0.25)
    scrCol   = lp:GetNWFloat("Ark_TimeScrCol",  0.22)
    scrBlur  = lp:GetNWFloat("Ark_TimeScrBlur", 0.88)
    menuSlow = lp:GetNWFloat("Ark_TimeMenu",    0.45)
end)

local colorMod = {
    ["$pp_colour_addr"]        = 0,
    ["$pp_colour_addg"]        = 0.004,
    ["$pp_colour_addb"]        = 0.012,
    ["$pp_colour_brightness"]  = -0.03,
    ["$pp_colour_contrast"]    = 1.07,
    ["$pp_colour_colour"]      = 0.3,
    ["$pp_colour_mulr"]        = 0,
    ["$pp_colour_mulg"]        = 0,
    ["$pp_colour_mulb"]        = 0,
}

hook.Add("RenderScreenspaceEffects", "Jikuton_TimeZone_Screen", function()
    if dilF >= 0.999 then return end

    -- Presque monochrome, et des fantomes de mouvement APPUYES : l'image
    -- elle-meme traine derriere le temps. Saturation et force des fantomes
    -- viennent du panneau.
    colorMod["$pp_colour_colour"] = scrCol
    DrawColorModify(colorMod)
    DrawMotionBlur(0.05, scrBlur, 0.012)
end)

-- La VISEE suit le temps : la souris repond au facteur de la bulle. C'est ce
-- qui rend la dilatation reelle pour celui qui la subit — son regard lui-meme
-- est englue, pas seulement ses jambes.
local sensCv = GetConVar("sensitivity")

hook.Add("InputMouseApply", "Jikuton_TimeZone_Mouse", function(cmd, x, y, ang)
    if dilF >= 0.999 then return end

    -- On refait l'application moteur (m_pitch/m_yaw ~ 0.022 * sensibilite) au
    -- facteur SOURIS du panneau — independant de celui des jambes : c'est la
    -- souris qui porte la sensation, elle a son propre reglage.
    local s = (sensCv and sensCv:GetFloat() or 3) * 0.022 * mouseF
    ang.p = math.Clamp(ang.p + y * s, -89, 89)
    ang.y = ang.y - x * s
    cmd:SetViewAngles(ang)
    return true
end)

-- Les menus s'ouvrent au ralenti : le gestionnaire central du projet est
-- enveloppe UNE fois, et chaque fenetre qu'il pose s'estompe a l'ouverture sur
-- une duree dictee par le facteur du temps. Hors bulle, rien ne change.
timer.Simple(3, function()
    if not ARK_MENU or ARK_MENU._JikutonTimeWrapped or not ARK_MENU.Set then return end
    ARK_MENU._JikutonTimeWrapped = true

    local orig = ARK_MENU.Set
    ARK_MENU.Set = function(self, pnl, ...)
        local ok = orig(self, pnl, ...)

        if ok ~= false and IsValid(pnl) then
            if dilF < 0.999 then
                pnl:SetAlpha(0)
                pnl:AlphaTo(255, math.Clamp(menuSlow / math.max(dilF, 0.05), 0.3, 3), 0)
            end
        end

        return ok
    end
end)

-- La voix d'un joueur dilate parvient ETOUFFEE aux autres. La hauteur du chat
-- vocal n'est pas modifiable (aucune API moteur, ni serveur ni client) : le
-- volume est l'axe qui reste, et il suffit a vendre l'effet — une voix
-- lointaine, comme derriere une vitre.
local Muffled = {}

hook.Add("PlayerStartVoice", "Jikuton_TimeZone_Voice", function(ply)
    if not IsValid(ply) or ply == LocalPlayer() then return end
    if ply:GetNWBool("Ark_TimeDilated", false) then
        Muffled[ply] = true
        ply:SetVoiceVolumeScale(ply:GetNWFloat("Ark_TimeVoice", 0.12))
    end
end)

-- Synchronisation DANS LES DEUX SENS, deux fois par seconde.
--
-- L'evenement de prise de parole ne suffit pas : quelqu'un qui parlait DEJA en
-- entrant dans la bulle ne redeclenche rien, et gardait sa voix pleine. Et a
-- l'inverse, sans releve, une sourdine posee persistait apres la bulle et le
-- joueur restait inaudible sans que rien ne l'indique. Balayage 2 Hz sur la
-- liste des joueurs, deux lectures par joueur : negligeable, et conforme aux
-- regles du projet (jamais de lecture reseau par frame).
timer.Create("Jikuton_TimeZone_VoiceSync", 0.5, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        if ply == LocalPlayer() then continue end

        local dilated = ply:GetNWBool("Ark_TimeDilated", false)

        if dilated and not Muffled[ply] then
            Muffled[ply] = true
            ply:SetVoiceVolumeScale(ply:GetNWFloat("Ark_TimeVoice", 0.12))
        elseif not dilated and Muffled[ply] then
            Muffled[ply] = nil
            if ARK_SQUAD_VOICE and ARK_SQUAD_VOICE.Apply then
                ARK_SQUAD_VOICE.Apply(ply)   -- rend la main au reglage d'escouade
            else
                ply:SetVoiceVolumeScale(1)
            end
        end
    end

    -- Purge des cles invalides (deconnexions).
    for ply in pairs(Muffled) do
        if not IsValid(ply) then Muffled[ply] = nil end
    end
end)

