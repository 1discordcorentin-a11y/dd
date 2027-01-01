-- oink.industries
-- lua source: addons/lp_personnages/lua/lp_personnages/cl_intro.lua
--[[-------------------------------------------------------------------------
    lp_personnages : arrivée sur le serveur (CLIENT)
    - caméra cinématique pendant l'écran de personnage
    - fondus au noir et titre de bienvenue (hook DrawOverlay : au-dessus de tout)
    - HUD masqué tant que l'écran est ouvert
    Aucun calcul côté serveur : tout est local, et n'existe que pendant l'intro.
---------------------------------------------------------------------------]]
local cfg = LPPerso.Config

-- Photon 2 prépare normalement toute sa file au premier HUDPaint après le menu.
-- Commencer dès l'intro et laisser les contrôleurs attendre Materials.Ready.
local function preparerPhoton()
    local m = Photon2 and Photon2.Materials
    local original = "Photon2:MaterialsInit"
    local dessin = hook.GetTable().HUDPaint
    if not m or m.Ready or not istable(m.Queue) or not isfunction(m.ProcessQueue)
        or not dessin or dessin[original] ~= m.ProcessQueue then return end
    for nom, mat in pairs(m.Queue) do
        if not istable(mat) or mat.Name ~= nom or not isfunction(mat.Generate) then return end
    end

    -- Livrées des véhicules fournis en exemple par Photon 2. Leurs PNG
    -- sont installés avec Photon même si les véhicules ne sont pas montés.
    local bases = {
        sgm_char15 = "15charger_fm2_sgm", sgm_chevcap13 = "13caprice_sgm",
        sgm_chevcap91 = "91caprice_sgm", sgm_cvpi96 = "96cvpi_sgm",
        sgm_durang21 = "21durango_sgm", sgm_fpis13 = "13fpis_sgm",
        sgm_fpiu13 = "13fpiu_sgm", sgm_fpiu20 = "20fpiu_new_sgm",
        sm_f15018 = "smfordresponder", sm_fpiu16 = "sm16fpiu"
    }
    local vehicules = list.GetForEdit("Vehicles")
    local ignores = 0
    if vehicules and next(vehicules) and m.Index then
        for nom, mat in pairs(m.Queue) do
            local tex = mat.Parameters and mat.Parameters["$basetexture"]
            local exemple = type(nom) == "string" and (nom:match("^schmal_") or nom:match("^noble_")
                or nom == "arizonadps_glass" or nom == "arizonadps_sticker")
            if exemple and type(tex) == "string" and (tex:match("^schmal/") or tex:match("^noble/")) then
                local base = bases[tex:match("^[^/]+/liveries/([^/]+)/[^/]+%.png$")]
                if base and not vehicules[base] and not scripted_ents.GetStored(base) then
                    -- Garder la définition pour une éventuelle mise à jour par Photon.
                    m.Index[nom], m.Queue[nom] = mat, nil
                    ignores = ignores + 1
                end
            end
        end
    end

    local id = "LP_Perso_MateriauxPhoton"
    local lent, duree = "-", 0
    local image, nombre, pic = nil, 0, 0
    local function terminer()
        hook.Remove("DrawOverlay", id)
        hook.Remove("HUDPaint", id)
    end
    local function avancer()
        if not Photon2 or Photon2.Materials ~= m or m.Ready then return terminer() end
        local frame = FrameNumber()
        if image == frame then return end
        image = frame
        local debut = SysTime()
        repeat
            local nom, mat = next(m.Queue)
            if not nom then
                terminer()
                -- La file vide, Photon finalise lui-même son état.
                m.ProcessQueue()
                print(string.format("[LP Perso] Photon 2 : %d matériaux, %d livrées ignorées, lot maximal %.1f ms, plus lent %s (%.1f ms)",
                    nombre, ignores, pic * 1000, lent, duree * 1000))
                return
            end
            -- Generate enregistre le matériau dans Index et le retire de Queue.
            local t = SysTime()
            local ok, err = pcall(mat.Generate, mat)
            local dt = SysTime() - t
            if dt > duree then lent, duree = nom, dt end
            if m.Queue[nom] == mat then m.Queue[nom] = nil end
            if not ok then ErrorNoHalt("[LP Perso] Photon 2 " .. tostring(nom) .. " : " .. tostring(err) .. "\n") end
            nombre = nombre + 1
            pic = math.max(pic, SysTime() - debut)
        until SysTime() - debut >= 0.002
    end

    hook.Remove("HUDPaint", original)
    -- DrawOverlay fonctionne aussi quand le HUD est masqué par la sélection.
    hook.Add("DrawOverlay", id, avancer)
    hook.Add("HUDPaint", id, avancer)
end
hook.Add("InitPostEntity", "LP_Perso_Photon", preparerPhoton)


LPPerso.Intro = LPPerso.Intro or { actif = false, debut = 0 }
local Intro = LPPerso.Intro

local function Adoucir(t) t = math.Clamp(t, 0, 1) return t * t * (3 - 2 * t) end
local function Sortie(t) t = math.Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end
LPPerso.Adoucir, LPPerso.Sortie = Adoucir, Sortie

---------------------------------------------------------------- caméra
function LPPerso.DemarrerIntro()
    -- Repli si un autre addon a interrompu InitPostEntity.
    preparerPhoton()
    Intro.actif = true
    Intro.derniereVue = nil
    Intro.pointFixe = nil
    Intro.debut = RealTime()
end

function LPPerso.ArreterIntro()
    Intro.actif = false
end

-- Catmull-Rom : passe par tous les points, sans à-coups
local function CatmullRom(p0, p1, p2, p3, t)
    local t2, t3 = t * t, t * t * t
    return 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)
end

-- Garder un peu de marge pour le plan de coupe de la caméra.
local mins, maxs = Vector(-8, -8, -8), Vector(8, 8, 8)
local function TraceCamera(depart, cible)
    return util.TraceHull({
        start = depart, endpos = cible, mins = mins, maxs = maxs,
        mask = MASK_SOLID_BRUSHONLY
    })
end

local function Libre(pos)
    local tr = TraceCamera(pos, pos)
    return not tr.StartSolid and not tr.AllSolid and not tr.Hit
end

local function VueSecours(origine, angles, temps)
    local a = math.rad(temps * 3.5)
    local cible = origine + Vector(math.cos(a) * 650, math.sin(a) * 650, 256)
    local tr = TraceCamera(origine, cible)
    if tr.StartSolid or tr.AllSolid or tr.Fraction < 0.06 then
        return origine, angles
    end
    local pos = LerpVector(math.max(0, tr.Fraction - 0.02), origine, cible)
    return pos, (origine - pos):Angle()
end

local function CameraIntro(origine, angles)
    local pts = LPPerso.Config.Camera or {}
    local n = #pts
    local temps = RealTime() - Intro.debut

    if n == 0 then
        return VueSecours(origine, angles, temps)
    elseif n == 1 then
        local p = pts[1]
        -- La géométrie de la carte ne change pas pour ce cadrage fixe.
        if Intro.pointFixe ~= p then
            Intro.pointFixe = p
            Intro.libre = Libre(p.pos)
        end
        if Intro.libre then return p.pos, p.ang end
        return VueSecours(origine, angles, temps)
    end

    local s = temps / math.max(LPPerso.Config.DureeSegment, 1)
    local i = math.floor(s) % n
    local f = s - math.floor(s)
    local function P(k) return pts[(k % n) + 1] end
    local pos = CatmullRom(P(i - 1).pos, P(i).pos, P(i + 1).pos, P(i + 2).pos, f)
    local ang = LerpAngle(Adoucir(f), P(i).ang, P(i + 1).ang)
    -- Une courbe entre deux cadrages valides peut traverser un bâtiment.
    -- Garder le dernier cadrage libre et reprendre dès la sortie du mur.
    if Libre(pos) then
        Intro.derniereVue = { pos = pos, ang = ang }
        return pos, ang
    end
    local vue = Intro.derniereVue
    if vue then return vue.pos, vue.ang end
    for k = 1, n do
        local p = P(i + k)
        if Libre(p.pos) then
            Intro.derniereVue = p
            return p.pos, p.ang
        end
    end
    return VueSecours(origine, angles, temps)
end

-- Éviter la traînée du changement instantané de point de vue.
local finTransition = 0
hook.Add("GetMotionBlurValues", "LP_Perso_Transition", function()
    if Intro.actif or RealTime() < finTransition then return 0, 0, 0, 0 end
end)

function LPPerso.EffetArrivee()
    finTransition = RealTime() + 0.3
end

hook.Add("CalcView", "LP_Perso_Intro", function(ply, origine, angles, fov)
    if Intro.actif then
        local pos, ang = CameraIntro(origine, angles)
        return { origin = pos, angles = ang, fov = cfg.FOVIntro, drawviewer = false }
    end
end)

-- arme en main masquée pendant l'intro et tant que l'écran de personnage est ouvert
hook.Add("PreDrawViewModel", "LP_Perso_Intro", function()
    if Intro.actif or (IsValid(LPPerso.Ecran) and LPPerso.Ecran:IsVisible()) then return true end
end)
hook.Add("PreDrawPlayerHands", "LP_Perso_Intro", function()
    if Intro.actif or (IsValid(LPPerso.Ecran) and LPPerso.Ecran:IsVisible()) then return true end
end)

---------------------------------------------------------------- HUD masqué
hook.Add("HUDShouldDraw", "LP_Perso_Intro", function(nom)
    if Intro.actif or (IsValid(LPPerso.Ecran) and LPPerso.Ecran:IsVisible()) then return false end
end)

---------------------------------------------------------------- fondus et titre
local fondu = { de = 0, a = 0, debut = 0, duree = 0, fin = nil }

-- LPPerso.Fondu(1, 0.5, fn) : vers le noir en 0,5 s puis appelle fn
-- depuis (facultatif) : niveau de départ imposé (1 = noir complet)
function LPPerso.Fondu(cible, duree, fin, depuis)
    local maintenant = depuis or LPPerso.NiveauFondu()
    fondu.de, fondu.a, fondu.debut, fondu.duree, fondu.fin = maintenant, cible, RealTime(), duree, fin
end

function LPPerso.NiveauFondu()
    local t = (RealTime() - fondu.debut) / math.max(fondu.duree, 0.001)
    return Lerp(Adoucir(t), fondu.de, fondu.a)
end

local titre = { texte = nil, sous = nil, debut = 0, duree = 0 }
function LPPerso.Titre(texte, sous, duree)
    titre.texte, titre.sous, titre.debut, titre.duree = texte, sous, RealTime(), duree
end

surface.CreateFont("LP_Perso_Bienvenue", { font = "Roboto", size = math.Round(ScrH() / 1080 * 44), weight = 300, extended = true })
surface.CreateFont("LP_Perso_BienvenueSous", { font = "Roboto", size = math.Round(ScrH() / 1080 * 18), weight = 600, extended = true })

local champagne = Color(198, 163, 94)
hook.Add("DrawOverlay", "LP_Perso_Fondu", function()
    -- fondu au noir
    local t = (RealTime() - fondu.debut) / math.max(fondu.duree, 0.001)
    local niveau = LPPerso.NiveauFondu()
    if t >= 1 and fondu.fin then
        local fn = fondu.fin
        fondu.fin = nil
        fn()
    end
    if niveau > 0.002 then
        surface.SetDrawColor(5, 8, 14, niveau * 255)
        surface.DrawRect(0, 0, ScrW(), ScrH())
    end

    -- titre de bienvenue (apparition, maintien, disparition)
    if titre.texte then
        local e = RealTime() - titre.debut
        if e > titre.duree then titre.texte = nil return end
        local a = math.min(Sortie(e / 0.8), 1 - Adoucir((e - titre.duree + 0.9) / 0.9))
        if a <= 0 then return end
        local cx, cy = ScrW() / 2, ScrH() * 0.42
        local largeur = 220 * Sortie(e / 1.2) * ScrH() / 1080
        draw.SimpleText(titre.texte, "LP_Perso_Bienvenue", cx, cy - 8 * (1 - a), ColorAlpha(color_white, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        surface.SetDrawColor(champagne.r, champagne.g, champagne.b, 220 * a)
        surface.DrawRect(cx - largeur / 2, cy + 8, largeur, 1)
        if titre.sous then
            draw.SimpleText(string.upper(titre.sous), "LP_Perso_BienvenueSous", cx, cy + 20, ColorAlpha(champagne, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end
end)

---------------------------------------------------------------- outil : points de caméra
-- Se placer au cadrage voulu (noclip) puis taper « lp_perso_camera » :
-- la ligne à coller dans sh_config.lua (Camera = { ... }) est copiée.
concommand.Add("lp_perso_camera", function(ply)
    local p, a = ply:EyePos(), ply:EyeAngles()
    local ligne = string.format("{ pos = Vector(%d, %d, %d), ang = Angle(%d, %d, 0) },", p.x, p.y, p.z, a.p, a.y)
    SetClipboardText(ligne)
    print(ligne .. "   (copié dans le presse-papiers)")
end)

