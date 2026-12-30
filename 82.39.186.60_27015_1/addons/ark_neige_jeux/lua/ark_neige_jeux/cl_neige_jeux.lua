-- oink.industries
-- lua source: addons/ark_neige_jeux/lua/ark_neige_jeux/cl_neige_jeux.lua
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

--
--  ARK_NEIGE — LE CLIENT
--
--  LA TOUCHE E EST LUE À LA SOURCE (comme la récolte) : l'étourdissement retire
--  IN_USE de la commande, et la neige cesserait de marcher pour une raison sans
--  rapport. Le client n'envoie « j'appuie » que s'il vise de la neige ou un
--  bonhomme : appuyer sur E devant une porte ne coûte rien au serveur.
--
--  LE CLIC GAUCHE LANCE, SEULEMENT AVEC UNE BOULE EN MAIN ET HORS MODE COMBAT.
--  Le clic est alors pris (l'arme tenue ne frappe pas) ; sans boule, rien ne
--  change. En mode combat, le serveur fait fondre les boules gardées.
--
--  LE HUD SUIT LA RÉCOLTE : une pastille de verre fumé à 72 % de la hauteur, la
--  jauge en fond, rien au centre de l'écran. Aucune allocation au dessin.

local N = ARK_NEIGE
local CFG = N.CFG

local UI, S
local function Charte()
    if not UI then
        UI = ARK_UI
        S = UI and UI.S
    end
    return UI
end

-- ── POLICES (noms vérifiés libres : grep 'CreateFont("ArkNeige' addons/) ────
local POLICES = {
    { "ArkNeige_Info", 13, 12, "Poppins", 500 },
    { "ArkNeige_Chif", 13, 12, "Chakra Petch", 700 },
    { "ArkNeige_Touche", 12, 11, "Chakra Petch", 700 },
    { "ArkNeige_Msg", 16, 12, "Chinese Rocks Rg", 500 },
}
local function Polices()
    local e = ScrH() / 1080
    for _, d in ipairs(POLICES) do
        surface.CreateFont(d[1], { font = d[4], size = math.max(d[3], math.floor(d[2] * e)),
                                   weight = d[5], antialias = true, extended = true })
    end
end
Polices()
hook.Add("OnScreenSizeChanged", "ArkNeige_Polices", Polices)

local kFond  = Color(10, 22, 33, 232)
local kTexte = Color(226, 238, 240, 255)
local kMuted = Color(150, 172, 186, 255)
local kGlace = Color(150, 206, 246, 255)
local kBord  = Color(56, 92, 114, 255)
local kBadge = Color(5, 12, 19, 235)
local kBlanc = Color(255, 255, 255, 255)

-- ── ÉTAT ────────────────────────────────────────────────────────────────────

local jauge          -- { libelle, debut, duree }
local messages = {}  -- { texte, ne }
local conseil, conseilTouche, conseilSous   -- ce que E ferait là (lu 5 fois par seconde) ; conseilSous : rappel discret
local appuiEnvoye = false
local tenu = false
local givre = 0      -- CurTime() de la dernière boule reçue
local givreFort = 1

local function Message(texte)
    messages[#messages + 1] = { texte = texte, ne = CurTime() }
    if #messages > 3 then table.remove(messages, 1) end
end

-- ── CE QUE E FERAIT ─────────────────────────────────────────────────────────

local function Combat(lp)
    return lp:GetNWBool("InCombatMode", false) or lp:GetNWBool("InKenjutsu", false)
end

--- Staff : posé par le serveur au spawn (sv_neige_jeux.lua), pour que le conseil
--- affiché (« Démolir le bonhomme ») soit celui que le serveur appliquera.
function N.EstStaff(ply) return IsValid(ply) and ply:GetNW2Bool("ArkNeige_Staff", false) end

local function Lire()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() or lp:InVehicle() or Combat(lp)
        or not N.cvActif:GetBool() then
        return nil
    end
    local bh = N.BonhommeVise(lp)
    if bh then
        local action, libelle = N.ActionBonhomme(lp, bh)
        -- son propre bonhomme : rappeler qu'on peut le démolir (accroupi + E), sans que ce rappel déclenche E
        local sous = (bh:GetProprio() == lp and not lp:Crouching()) and "Accroupi + E : démolir" or nil
        if not action then return nil, nil, sous end
        return libelle, "E", sous
    end
    local pos = N.NeigeVisee(lp)
    if not pos then return nil end
    if lp:Crouching() then return "Rouler un bonhomme de neige", "E" end
    -- mains pleines : E reste envoyé, le serveur dit pourquoi rien ne vient
    if lp:GetNW2Int("ArkNeige_Boules", 0) >= CFG.boules_max then return "Mains pleines : lance d'abord", nil end
    return "Faire une boule de neige", "E"
end

local prochaineLecture = 0
local toucheE, toucheLue = nil, 0
local function ToucheTenue()
    local now = RealTime()
    if now >= toucheLue then      -- la touche liée à +use, relue deux fois par seconde
        toucheLue = now + 0.5
        local b = input.LookupBinding("+use")
        toucheE = b and input.GetKeyCode(b) or nil
    end
    return toucheE and toucheE > 0 and input.IsButtonDown(toucheE) or false
end

hook.Add("Think", "ArkNeige_Touche", function()
    local now = CurTime()
    if now >= prochaineLecture then
        prochaineLecture = now + 0.2
        conseil, conseilTouche, conseilSous = Lire()
    end

    if vgui.CursorVisible() then
        if appuiEnvoye then
            appuiEnvoye = false
            net.Start("ArkNeige_Lache") net.SendToServer()
        end
        tenu = false
        return
    end

    local t = ToucheTenue()
    if t and not tenu then
        tenu = true
        -- seulement devant de la neige ou un bonhomme : relire tout de suite
        conseil, conseilTouche, conseilSous = Lire()
        prochaineLecture = now + 0.2
        if conseil then
            appuiEnvoye = true
            net.Start("ArkNeige_Appui") net.SendToServer()
        end
    elseif not t and tenu then
        tenu = false
        if appuiEnvoye then
            appuiEnvoye = false
            net.Start("ArkNeige_Lache") net.SendToServer()
        end
    end
end)

net.Receive("ArkNeige_Jauge", function()
    if net.ReadBool() then
        jauge = { libelle = net.ReadString(), duree = net.ReadFloat(), debut = CurTime() }
    else
        jauge = nil
    end
end)

net.Receive("ArkNeige_Refus", function()
    Message(net.ReadString())
end)

-- ── LES BOULES EN VOL ───────────────────────────────────────────────────────

local vols = {}
local SPHERE = "models/hunter/misc/sphere1x1.mdl"

local function NouveauVol(pos, vel)
    if #vols >= 64 then table.remove(vols, 1) end
    vols[#vols + 1] = { pos = pos, vel = vel, t = 0, trace = 0 }
end

net.Receive("ArkNeige_Vol", function()
    local pos, vel = net.ReadVector(), net.ReadVector()
    NouveauVol(pos, vel)
end)

--- Le clic gauche lance, avec une boule en main et hors combat.
local prochainLancer = 0
hook.Add("PlayerBindPress", "ArkNeige_Lancer", function(ply, bind, presse)
    if not presse or ply ~= LocalPlayer() then return end
    if ply:GetNW2Int("ArkNeige_Boules", 0) <= 0 then return end
    if not bind:find("+attack", 1, true) or bind:find("+attack2", 1, true) then return end
    if Combat(ply) or ply:InVehicle() or not ply:Alive() or not N.cvActif:GetBool() then return end
    local now = CurTime()
    if now >= prochainLancer then
        prochainLancer = now + CFG.lancer_cd
        net.Start("ArkNeige_Lancer") net.SendToServer()
        local pos, vel = N.Depart(ply)
        NouveauVol(pos, vel)
    end
    return true
end)

-- le départ d'une boule : même formule que le serveur (sv_neige_jeux.lua)
function N.Depart(ply)
    local aim = ply:GetAimVector()
    local pos = ply:EyePos() + aim * 16 + ply:EyeAngles():Right() * 6 - Vector(0, 0, 5)
    local vel = aim * CFG.vitesse + Vector(0, 0, 60) + ply:GetVelocity() * 0.5
    return pos, vel
end

local MAT_FLOCON = Material("slayn/arkaia/arkaia_meteo/arkaia_flocon")
local MAT_FUMEE = Material("particle/particle_smokegrenade")
local emetteur

local function Emetteur(pos)
    if not emetteur or not emetteur:IsValid() then emetteur = ParticleEmitter(pos) end
    emetteur:SetPos(pos)
    return emetteur
end

local trC = { start = Vector(), endpos = Vector(), mins = Vector(-3, -3, -3), maxs = Vector(3, 3, 3),
              mask = MASK_SHOT_HULL, output = {} }
local vB = Vector()

--- Un pas de vol, identique à celui du serveur (Euler au pas du tick) : rend true si la boule s'arrête.
local function Pas(v, dt, g, lp)
    vB:Set(v.vel)
    vB:Mul(dt)
    vB:Add(v.pos)
    v.vel.z = v.vel.z - g * dt
    trC.start:Set(v.pos)
    trC.endpos:Set(vB)
    trC.filter = lp
    util.TraceHull(trC)
    if trC.output.Hit then return true end
    v.pos:Set(vB)
    return false
end

hook.Add("Think", "ArkNeige_Vols", function()
    local n = #vols
    if n == 0 then return end
    local dt = FrameTime()
    local pas = engine.TickInterval()
    local g = GetConVarNumber("sv_gravity")
    local lp = LocalPlayer()
    for i = n, 1, -1 do
        local v = vols[i]
        v.t = v.t + dt
        -- au pas du serveur : la courbe dessinée est celle qui décide de l'impact
        v.acc = (v.acc or 0) + dt
        local fini = false
        while v.acc >= pas and not fini do
            v.acc = v.acc - pas
            fini = Pas(v, pas, g, lp)
        end
        if fini or v.t > CFG.vol_max then
            table.remove(vols, i)       -- l'impact vient du serveur
        else
            -- une traînée légère : un flocon toutes les 30 ms
            v.trace = v.trace + dt
            if v.trace > 0.03 then
                v.trace = 0
                local em = Emetteur(v.pos)
                local p = em:Add(MAT_FLOCON, v.pos)
                if p then
                    p:SetDieTime(0.45)
                    p:SetStartAlpha(200) p:SetEndAlpha(0)
                    p:SetStartSize(2.2) p:SetEndSize(0.5)
                    p:SetVelocity(VectorRand() * 8)
                    p:SetGravity(Vector(0, 0, -60))
                end
            end
        end
    end
end)

local mat = Matrix()
local vEch = Vector()
local function DessinerBoule(pos, rayon, ang)
    local cs = N.Modele(SPHERE)
    if not cs then return end
    local _, ma = N.Bornes(SPHERE)
    local e = rayon / math.max(1, ma.z)
    cs:SetPos(pos)
    cs:SetAngles(ang or angle_zero)
    vEch:SetUnpacked(e, e, e)
    mat:Identity()
    mat:Scale(vEch)
    cs:EnableMatrix("RenderMultiply", mat)
    cs:InvalidateBoneCache()
    cs:SetupBones()
    render.MaterialOverride(N.MAT_NEIGE)
    cs:DrawModel()
    render.MaterialOverride(nil)
end

local angVol = Angle()
local vD = Vector()
hook.Add("PostDrawOpaqueRenderables", "ArkNeige_Boules", function(depth, sky, ciel3d)
    if depth or ciel3d or (sky and render.GetRenderTarget()) then return end
    local n = #vols
    for i = 1, n do
        local v = vols[i]
        angVol:SetUnpacked(v.t * 720, v.t * 540, 0)
        -- entre deux pas : la position interpolée (pas de saccade à haute fréquence d'image)
        vD:Set(v.vel)
        vD:Mul(v.acc or 0)
        vD:Add(v.pos)
        DessinerBoule(vD, CFG.rayon + 0.4, angVol)
    end

    -- la boule tenue, vue à la première personne
    local lp = LocalPlayer()
    if IsValid(lp) and lp:Alive() and not lp:ShouldDrawLocalPlayer()
        and lp:GetNW2Int("ArkNeige_Boules", 0) > 0 and not Combat(lp) then
        local ang = lp:EyeAngles()
        local pos = EyePos() + ang:Forward() * 24 + ang:Right() * 10.5 - ang:Up() * 9
        DessinerBoule(pos, 2.5, ang)
    end
end)

-- la boule tenue, vue par les autres (et par soi en vue extérieure)
local OS_MAIN = "ValveBiped.Bip01_R_Hand"
hook.Add("PostPlayerDraw", "ArkNeige_Main", function(ply)
    if ply:GetNW2Int("ArkNeige_Boules", 0) <= 0 then return end
    if EyePos():DistToSqr(ply:GetPos()) > 1500 * 1500 then return end
    local os = ply:LookupBone(OS_MAIN)
    if not os then return end
    local m = ply:GetBoneMatrix(os)
    if not m then return end
    local pos = m:GetTranslation()
    local ang = m:GetAngles()
    pos = pos + ang:Forward() * 3.5 + ang:Right() * 1.5
    DessinerBoule(pos, 3.2, ang)
end)

-- ── LES IMPACTS ─────────────────────────────────────────────────────────────

local SONS = {}
for i = 1, 6 do SONS[i] = "player/footsteps/snow" .. i .. ".wav" end
local SONS_MOUS = {}
for i = 1, 7 do SONS_MOUS[i] = "physics/body/body_medium_impact_soft" .. i .. ".wav" end

--- Un nuage de neige (impact, bonhomme qui grandit ou tombe).
function N.Pouf(pos, force, normale)
    force = force or 1
    local em = Emetteur(pos)
    normale = normale or vector_up
    -- (banc du 26/11 : 6 bouffées de 14-20 u ne se voyaient plus à 400 u sur un joueur)
    for _ = 1, math.floor(10 * force) do
        local p = em:Add(MAT_FUMEE, pos + VectorRand() * 4)
        if p then
            p:SetVelocity((normale + VectorRand() * 0.9) * math.Rand(40, 90) * force)
            p:SetAirResistance(110)
            p:SetGravity(Vector(0, 0, -30))
            p:SetDieTime(math.Rand(0.9, 1.5))
            p:SetStartAlpha(215) p:SetEndAlpha(0)
            p:SetStartSize(7 * force) p:SetEndSize(math.Rand(22, 32) * force)
            p:SetRoll(math.Rand(0, 360)) p:SetRollDelta(math.Rand(-1, 1))
            p:SetColor(246, 250, 255)
        end
    end
    for _ = 1, math.floor(18 * force) do
        local p = em:Add(MAT_FLOCON, pos)
        if p then
            p:SetVelocity((normale * 0.9 + VectorRand()) * math.Rand(70, 190))
            p:SetGravity(Vector(0, 0, -420))
            p:SetAirResistance(30)
            p:SetDieTime(math.Rand(0.7, 1.3))
            p:SetStartAlpha(255) p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(1.8, 3.4)) p:SetEndSize(0.8)
            p:SetCollide(true) p:SetBounce(0.1)
        end
    end
end

net.Receive("ArkNeige_Impact", function()
    local pos = net.ReadVector()
    local nrm = net.ReadNormal()
    local cible = net.ReadEntity()
    N.Pouf(pos, 1, nrm)
    sound.Play(SONS[math.random(#SONS)], pos, 66, math.random(118, 140), 0.9)
    sound.Play(SONS_MOUS[math.random(#SONS_MOUS)], pos, 60, math.random(120, 135), 0.35)
    if cible == LocalPlayer() then
        givre = CurTime()
        givreFort = 1
        surface.PlaySound(SONS[math.random(#SONS)])
    end
end)

net.Receive("ArkNeige_Pouf", function()
    local pos = net.ReadVector()
    local f = net.ReadFloat()
    N.Pouf(pos, f)
end)

-- ── LE HUD ──────────────────────────────────────────────────────────────────
-- MINIMAL (Slayn 26/11/2026 : « trop visible, ça prend trop de place à l'écran ») : sous le viseur, une petite
-- touche cerclée et un texte court semi-transparents, sans fond ni cadre ; la jauge = un trait fin ; les boules
-- en main = trois points. Rien n'est alloué au dessin.
local cTouche  = Color(255, 255, 255, 170)
local cTexte   = Color(255, 255, 255, 190)
local cOmbre   = Color(0, 0, 0, 110)
local cFondT   = Color(0, 0, 0, 60)
local cSous    = Color(225, 238, 250, 120)
local cPiste   = Color(255, 255, 255, 35)
local cJauge   = Color(205, 232, 255, 200)
local cPlein   = Color(255, 255, 255, 200)
local cVide    = Color(255, 255, 255, 45)
local function Largeur(texte, police)
    surface.SetFont(police)
    return (surface.GetTextSize(texte))
end
local function Texte(texte, police, x, y, col, ax)
    draw.SimpleText(texte, police, x + 1, y + 1, cOmbre, ax, TEXT_ALIGN_CENTER)
    draw.SimpleText(texte, police, x, y, col, ax, TEXT_ALIGN_CENTER)
end
--- Une ligne : [E] texte, centrée ; la jauge en trait fin dessous. Rend la hauteur prise.
local function Indice(cx, y, touche, texte, prog)
    local h = S(16)
    local tw = Largeur(texte, "ArkNeige_Info")
    local bw = touche and math.max(h, Largeur(touche, "ArkNeige_Touche") + S(8)) or 0
    local gap = touche and S(6) or 0
    local w = bw + gap + tw
    local x = cx - w * 0.5
    if touche then
        UI.Draw(S(3), x, y, bw, h, cFondT)
        UI.Out(S(3), x, y, bw, h, cTouche, 1)
        draw.SimpleText(touche, "ArkNeige_Touche", x + bw * 0.5, y + h * 0.5, cTouche, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    Texte(texte, "ArkNeige_Info", x + bw + gap, y + h * 0.5, cTexte, TEXT_ALIGN_LEFT)
    if not prog then return h end
    local by = y + h + S(4)
    UI.Draw(0, x, by, w, S(2), cPiste)
    UI.Draw(0, x, by, w * math.Clamp(prog, 0, 1), S(2), cJauge)
    return h + S(6)
end
local DUREE_MSG = 2.2
-- les boules en main : trois points, et « clic gauche »
local function Boules(cx, y, n)
    local r, esp = S(3), S(10)
    local txt = "clic gauche"
    local tw = Largeur(txt, "ArkNeige_Info")
    local w = CFG.boules_max * esp + S(4) + tw
    local x = cx - w * 0.5
    for i = 1, CFG.boules_max do
        UI.Draw(r, x + (i - 1) * esp, y + S(8) - r, r * 2, r * 2, i <= n and cPlein or cVide)
    end
    Texte(txt, "ArkNeige_Info", x + CFG.boules_max * esp + S(4), y + S(8), cSous, TEXT_ALIGN_LEFT)
    return S(16)
end
local GRADIENTS = {
    Material("vgui/gradient-u"), Material("vgui/gradient-d"),
    Material("vgui/gradient-l"), Material("vgui/gradient-r"),
}
hook.Add("HUDPaint", "ArkNeige_HUD", function()
    if not Charte() then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local now = CurTime()
    local W, H = ScrW(), ScrH()
    -- le givre : une boule en pleine figure blanchit les bords de l'écran
    local age = now - givre
    if age < 1.6 then
        local a = math.floor(150 * givreFort * (1 - age / 1.6))
        surface.SetDrawColor(235, 244, 255, a)
        local bord = math.floor(H * 0.22)
        surface.SetMaterial(GRADIENTS[1]) surface.DrawTexturedRect(0, 0, W, bord)
        surface.SetMaterial(GRADIENTS[2]) surface.DrawTexturedRect(0, H - bord, W, bord)
        surface.SetMaterial(GRADIENTS[3]) surface.DrawTexturedRect(0, 0, bord, H)
        surface.SetMaterial(GRADIENTS[4]) surface.DrawTexturedRect(W - bord, 0, bord, H)
    end
    if not lp:Alive() or _G.ARK_ECRAN_VIDE then return end   -- écran vide (F6) : le givre seul
    local cx, y = W * 0.5, H * 0.5 + S(30)
    if jauge then
        y = y + Indice(cx, y, nil, jauge.libelle, (now - jauge.debut) / math.max(0.05, jauge.duree)) + S(5)
    elseif conseil and not tenu then
        y = y + Indice(cx, y, conseilTouche, conseil, nil) + S(5)
    end
    if conseilSous and not jauge then
        Texte(conseilSous, "ArkNeige_Info", cx, y + S(7), cSous, TEXT_ALIGN_CENTER)
        y = y + S(16)
    end
    local n = lp:GetNW2Int("ArkNeige_Boules", 0)
    if n > 0 and not Combat(lp) then
        y = y + Boules(cx, y, n) + S(4)
    end
    for i = #messages, 1, -1 do
        if now - messages[i].ne > DUREE_MSG then table.remove(messages, i) end
    end
    for i = 1, #messages do
        local m = messages[i]
        local k = 1 - (now - m.ne) / DUREE_MSG
        cSous.a = math.floor(150 * math.min(1, k * 2))
        Texte(m.texte, "ArkNeige_Info", cx, y + S(7), cSous, TEXT_ALIGN_CENTER)
        y = y + S(16)
    end
    cSous.a = 120
end)
hook.Add("ShutDown", "ArkNeige_Fin", function()
    if emetteur and emetteur:IsValid() then emetteur:Finish() end
end)

