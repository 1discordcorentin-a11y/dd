-- oink.industries
-- lua source: addons/ark_accueil/lua/ark_accueil/cl_accueil_arrivee.lua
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

-- ============================================================================
--  L'ARRIVEE : une petite cinematique sur le village, 16 a 24 s, passable.
--
--  DEUX PLANS quand le staff a pose la vue du village (outil /reperes,
--  « Accueil : vue du village ») :
--    1. la vue, qui avance doucement : le nom du village, la bienvenue ;
--    2. un tour autour du nouveau, qui descend et rend la camera de jeu :
--       les touches des menus.
--  Sans point pose : le tour seul, un peu plus long.
--
--  La camera passe par ARK_CINE (elle part du jeu et y revient). Les
--  raccords (vers la vue, entre les plans, et quand on passe) tombent dans
--  un clignement dessine ici : le HUD de base est coupe pendant le plan
--  (CHudGMod), celui d'ARK_CINE avec.
--
--  Tout est pose a l'entree et retire a la sortie : aucun crochet ne reste.
-- ============================================================================

if not CLIENT then return end

local A = ARK_ACCUEIL
local C = A.C
local S = A.S
local COL = A.COL

local NOM = "ARK_Accueil_Arrivee"

local DUREE_VUE, DUREE_TOUR, DUREE_SEUL = 10, 13, 16
local FERMER, OUVRIR = 0.28, 0.55      -- le clignement
local MAINTENIR = 1.0                   -- s d'ESPACE pour passer
local BANDE = 78                        -- hauteur des bandes (1080p)

local PLANS = { "1 / 2", "2 / 2" }      -- le numero du plan, ecrit une fois

local cine = nil                        -- la cinematique en cours
local voile = nil                       -- le panneau qui dessine tout

-- ── Les touches montrees (lues une fois, a l'entree) ────────────────────────

local MENUS = {
    { id = "perso_menu",       defaut = "F4", titre = "Techniques", sous = "nature, clan, classe" },
    { id = "combat_menu",      defaut = "F3", titre = "Combat",     sous = "ta barre de techniques" },
    { id = "inventory_toggle", defaut = "I",  titre = "Sac",        sous = "objets, tenues" },
    { id = "squad_menu",       defaut = "K",  titre = "Escouade",   sous = "jouer à plusieurs" },
}

-- ── Le HUD coupe pendant le plan ────────────────────────────────────────────

local panneauxCaches = {}

-- CHudGMod coupe tous les HUDPaint ; le reste, ce que le moteur dessine seul
local MOTEUR_CACHE = {
    CHudGMod = true, CHudCrosshair = true, CHudHealth = true, CHudBattery = true,
    CHudAmmo = true, CHudSecondaryAmmo = true, CHudWeaponSelection = true,
    CHudDamageIndicator = true, CHudPoisonDamageIndicator = true,
}

local function MasquerMoteur(nom)
    if MOTEUR_CACHE[nom] then return false end
end

local function CacherHUD(oui)
    if oui then
        hook.Add("HUDShouldDraw", NOM, MasquerMoteur)
        if ArkCam and ArkCam.PanneauxHUD then
            for nom, f in pairs(ArkCam.PanneauxHUD) do
                local ok, p = pcall(f)
                if ok and IsValid(p) and p:IsVisible() then
                    p:SetVisible(false)
                    panneauxCaches[nom] = p
                end
            end
        end
    else
        hook.Remove("HUDShouldDraw", NOM)
        for nom, p in pairs(panneauxCaches) do
            if IsValid(p) then p:SetVisible(true) end
            panneauxCaches[nom] = nil
        end
    end
end

-- Le nouveau ne bouge pas pendant la cinematique.
local function Immobile(cmd)
    cmd:ClearMovement()
    cmd:ClearButtons()
end

-- ── Les plans ───────────────────────────────────────────────────────────────

local function Doux(t) t = math.Clamp(t, 0, 1) return t * t * (3 - 2 * t) end

local _o, _a, _c = Vector(), Angle(), Vector()

--- Plan 1 : la vue du village, qui avance et tourne a peine.
local function PlanVue(_, t)
    local v = cine and cine.vue
    if not v then return nil end
    local e = Doux(t)
    local yaw = v.cap - 3 + 6 * e
    local rad = math.rad(yaw)
    _o.x = v.pos.x + math.cos(rad) * 140 * e
    _o.y = v.pos.y + math.sin(rad) * 140 * e
    _o.z = v.pos.z + 72 + 10 * e
    _a.p, _a.y, _a.r = 9 - 2 * e, yaw, 0
    return _o, _a, 68
end

--- Plan 2 : un tour autour du nouveau, de haut et loin a derriere lui.
local function PlanTour(ply, t)
    if not cine then return nil end
    local e = Doux(t)
    local p = ply:GetPos()
    _c.x, _c.y, _c.z = p.x, p.y, p.z + 52
    local phi = math.rad(cine.yaw + 180 + 150 * (1 - e))
    local r = 540 + (150 - 540) * e
    _o.x = _c.x + math.cos(phi) * r
    _o.y = _c.y + math.sin(phi) * r
    _o.z = _c.z + 320 + (34 - 320) * e
    local dx, dy, dz = _c.x - _o.x, _c.y - _o.y, _c.z - _o.z
    _a.p = -math.deg(math.atan2(dz, math.sqrt(dx * dx + dy * dy)))
    _a.y = math.deg(math.atan2(dy, dx))
    _a.r = 0
    return _o, _a, 70
end

-- ── La fin ──────────────────────────────────────────────────────────────────

local Terminer

local function Retirer()
    hook.Remove("CreateMove", NOM)
    CacherHUD(false)
    if IsValid(voile) then voile:Remove() end
    voile = nil
    -- rendu seulement s'il est de nous et que le joueur n'a pas pris l'ecran vide entre-temps
    if cine and cine.drapeau and not _G.ARK_ECRAN_VIDE then _G.ARK_CINEMA_ACTIVE = false end
    cine = nil
end

local function EnvoyerVu()
    if cine and not cine.envoye then
        cine.envoye = true
        A.Action(A.ACT.VU)
    end
end

--- Fin de la cinematique. `douce` : le plan a rendu la camera de lui-meme,
--- le voile s'efface. Sinon (passee, coupee) : un clignement couvre le retour.
Terminer = function(douce)
    if not cine or cine.fin then return end
    cine.fin = CurTime()
    if douce then
        cine.douce = true
        hook.Remove("CreateMove", NOM)
        CacherHUD(false)
        EnvoyerVu()
        timer.Create(NOM .. "_Retrait", 0.5, 1, Retirer)
        return
    end
    -- les paupieres se ferment, la camera revient dans le noir
    timer.Create(NOM .. "_Fin", FERMER, 1, function()
        if ARK_CINE and ARK_CINE.Stop then ARK_CINE.Stop() end
        hook.Remove("CreateMove", NOM)
        CacherHUD(false)
        EnvoyerVu()
        timer.Create(NOM .. "_Retrait", OUVRIR + 0.1, 1, Retirer)
    end)
end

function A.ArreterArrivee()
    timer.Remove(NOM .. "_Fin")
    timer.Remove(NOM .. "_Retrait")
    timer.Remove(NOM .. "_Plan")
    if cine and ARK_CINE and ARK_CINE.Stop then ARK_CINE.Stop() end
    Retirer()
end

-- ── Le dessin ───────────────────────────────────────────────────────────────

--- 0 = ouvert, 1 = ferme, pour le clignement a l'instant `t` (temps de la cinematique).
local function Paupieres(t)
    local k = 0
    for i = 1, #cine.raccords do
        local r = cine.raccords[i]
        if t >= r - FERMER and t < r + OUVRIR then
            if t < r then k = math.max(k, Doux((t - (r - FERMER)) / FERMER))
            else k = math.max(k, 1 - Doux((t - r) / OUVRIR)) end
        end
    end
    if cine.fin and not cine.douce then
        local u = CurTime() - cine.fin
        if u < FERMER then k = math.max(k, Doux(u / FERMER))
        else k = math.max(k, 1 - Doux((u - FERMER) / OUVRIR)) end
    end
    return k
end

--- Un fondu d'entree et de sortie sur [a, b].
local function Fondu(t, a, b, f)
    f = f or 0.7
    if t < a or t > b then return 0 end
    return math.min(Doux((t - a) / f), Doux((b - t) / f))
end

local VILLAGE_INCONNU = { nom = "", pays = "" }

local function DessinerTitre(w, h, alpha)
    if alpha <= 0 then return end
    local x = S(110)
    local yB = h - S(300) - S(34)            -- haut de la ligne de bienvenue
    local v = A.VILLAGES[C.faction or ""] or VILLAGE_INCONNU
    A.Texte(v.nom, "ARK_Accueil_Village", x - S(4), yB - S(6), COL.BLANC,
        TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, alpha)
    A.Texte(string.upper(v.pays), "ARK_Accueil_Sur", x, yB - S(129), COL.GLACE,
        TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, alpha)
    local yN = yB - S(9)                     -- haut de la cellule (la majuscule est 11 px plus bas)
    local wb = A.Texte("Bienvenue, ", "ARK_Accueil_Bienv", x, yN, COL.TEXTE,
        TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, alpha)
    A.Nom(C.prenom or "", C.nom or "", "ARK_Accueil_Bienv", "ARK_Accueil_BienvB",
        x + wb, yN, COL.TEXTE, TEXT_ALIGN_LEFT, alpha)
end

local function DessinerMenus(w, h, alpha)
    if alpha <= 0 then return end
    local x, y = S(110), h - S(140) - S(40)
    local hT = S(40)
    for i = 1, #cine.menus do
        local m = cine.menus[i]
        local tw = A.Touche(m.touche, x, y, hT, "ARK_Accueil_ToucheG", alpha)
        local tx = x + tw + S(14)
        local w1 = A.Texte(m.titre, "ARK_Accueil_Titre", tx, y - S(8), COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, alpha)
        local w2 = A.Texte(m.sous, "ARK_Accueil_Petit", tx, y + S(16), COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, alpha)
        x = tx + math.max(w1 or 0, w2 or 0) + S(56)
    end
end

local function Peindre(self, w, h)
    local UI = ARK_UI
    if not cine or not UI then return end
    local t = CurTime() - cine.debut
    local entree = Doux(t / 0.6)
    local sortie = 1
    if cine.fin then
        sortie = 1 - Doux((CurTime() - cine.fin - (cine.douce and 0 or FERMER)) / (cine.douce and 0.45 or 0.3))
    end
    local a = 255 * entree * sortie

    -- degrade bas, court, pour lire le titre
    local bande = S(BANDE) * entree * sortie
    surface.SetMaterial(cine.degrade)
    surface.SetDrawColor(4, 6, 10, 230 * entree * sortie)
    surface.DrawTexturedRect(0, h - bande - S(460), w, S(460))
    -- et un second, plus court, sous la rangee des menus
    surface.SetDrawColor(4, 6, 10, 150 * entree * sortie)
    surface.DrawTexturedRect(0, h - bande - S(240), w, S(240))

    local fin = cine.duree
    DessinerTitre(w, h, a * Fondu(t, cine.titre[1], cine.titre[2]))
    DessinerMenus(w, h, a * Fondu(t, cine.touches[1], cine.touches[2]))

    -- en haut a droite : le jour et le plan
    local ae = a * Fondu(t, 0.8, fin - 0.4)
    if ae > 0 then
        A.Texte("PREMIER JOUR", "ARK_Accueil_Sur", w - S(90), S(112), COL.GLACE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, ae)
        if #cine.raccords > 1 then
            A.Texte(PLANS[cine.plan] or "", "ARK_Accueil_Chiffre", w - S(90), S(134), COL.TEXTE,
                TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, ae * 0.75)
        end
    end

    -- maintenir ESPACE pour passer : l'anneau se remplit
    local ap = a * Fondu(t, 1.2, fin - 0.4)
    if ap > 0 then
        local rx, ry = w - S(90), h - S(112)
        local tw = A.Texte("pour passer", "ARK_Accueil_Texte", rx, ry, COL.TEXTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, ap * 0.75)
        local kx = rx - tw - S(8)
        surface.SetFont("ARK_Accueil_Petit")
        local kw = math.max(S(26) * 1.13, surface.GetTextSize("ESPACE") + S(18))
        A.Touche("ESPACE", kx - kw, ry - S(13), S(26), "ARK_Accueil_Petit", ap)
        local mx = kx - kw - S(8)
        local mw = A.Texte("Maintenir", "ARK_Accueil_Texte", mx, ry, COL.TEXTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, ap * 0.75)
        local cx, cy, rr = mx - mw - S(22), ry, S(13)
        UI.Draw(rr, cx - rr, cy - rr, rr * 2, rr * 2, UI.C(COL.BLANC, 46 * ap / 255))
        local k = cine.espace and math.Clamp((CurTime() - cine.espace) / MAINTENIR, 0, 1) or 0
        if k > 0 then
            -- l'anneau d'or en secteurs (aucune table : un arc dessine par petits pas)
            draw.NoTexture()
            surface.SetDrawColor(COL.OR.r, COL.OR.g, COL.OR.b, ap)
            local pas = 24
            local n = math.ceil(pas * k)
            for i = 0, n - 1 do
                local a1 = math.rad(-90 + 360 * i / pas)
                local a2 = math.rad(-90 + 360 * math.min(i + 1, pas * k) / pas)
                local p = cine.poly
                p[1].x, p[1].y = cx, cy
                p[2].x, p[2].y = cx + math.cos(a1) * rr, cy + math.sin(a1) * rr
                p[3].x, p[3].y = cx + math.cos(a2) * rr, cy + math.sin(a2) * rr
                surface.DrawPoly(p)
            end
        end
        UI.Draw(rr - S(4), cx - rr + S(4), cy - rr + S(4), (rr - S(4)) * 2, (rr - S(4)) * 2, UI.C(COL.NOIR, 150 * ap / 255))
    end

    -- la ligne du temps
    if a > 0 then
        local lx, lw, ly = S(110), w - S(110) - S(90), h - S(98)
        surface.SetDrawColor(255, 255, 255, 30 * a / 255)
        surface.DrawRect(lx, ly, lw, S(2))
        surface.SetDrawColor(255, 255, 255, 140 * a / 255)
        surface.DrawRect(lx, ly, lw * math.Clamp(t / fin, 0, 1), S(2))
    end

    -- les bandes
    surface.SetDrawColor(0, 0, 0, 255)
    surface.DrawRect(0, 0, w, bande)
    surface.DrawRect(0, h - bande, w, bande)

    -- le clignement par-dessus tout
    local k = Paupieres(t)
    if k > 0.001 then
        local p = h * 0.52 * k
        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawRect(0, 0, w, p)
        surface.DrawRect(0, h - p, w, p)
    end
end

-- ── La garde : passer, coupures ─────────────────────────────────────────────

local function PV(lp)
    return lp:GetNWInt("Ark_HP", lp:Health())
end

local function Garder(self)
    if not cine or cine.fin then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then Terminer() return end
    -- frappe : on rend la main tout de suite
    local pv = PV(lp)
    if pv < cine.pv then Terminer() return end
    -- un ecran de personnage s'ouvre (selection, createur)
    if IsValid(_G.ARK_CharacterSelectMenu) or (ArkCreator and IsValid(ArkCreator._frame)) then Terminer() return end
    -- ESPACE maintenu (pas pendant la saisie dans le chat)
    if input.IsKeyDown(KEY_SPACE) and not vgui.GetKeyboardFocus() and not gui.IsGameUIVisible() then
        cine.espace = cine.espace or CurTime()
        if CurTime() - cine.espace >= MAINTENIR then Terminer() return end
    else
        cine.espace = nil
    end
    -- la camera a ete coupee ailleurs (mort, autre cinematique) : fin propre
    local t = CurTime() - cine.debut
    if cine.plan > 0 and ARK_CINE and ARK_CINE.Actif and not ARK_CINE.Actif() and t < cine.duree - 0.2 then
        Terminer()
    end
end

-- ── Le lancement ────────────────────────────────────────────────────────────

local function JouerTour(duree, blendIn)
    if not cine then return end
    cine.plan = cine.vue and 2 or 1
    ARK_CINE.Play({
        duration = duree, blendIn = blendIn, blendOut = 1.6, blink = 0,
        shot = PlanTour,
        onEnd = function() if cine and not cine.fin then Terminer(true) end end,
    })
end

function A.LancerArrivee()
    if cine then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() or not ARK_CINE or not ARK_CINE.Play then
        A.Action(A.ACT.VU)
        return
    end

    local vue = C.vue
    -- une vue a l'autre bout de la carte (autre village) ne sert pas
    if vue and vue.pos:DistToSqr(lp:GetPos()) > 20000 * 20000 then vue = nil end

    local menus = {}
    for i, m in ipairs(MENUS) do
        menus[i] = { touche = A.ToucheDe(m.id, m.defaut), titre = m.titre, sous = m.sous }
    end

    local debut = CurTime()
    cine = {
        debut = debut, vue = vue, yaw = lp:EyeAngles().y, plan = 0, menus = menus,
        pv = PV(lp), degrade = Material("gui/gradient_up"),
        poly = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } },
    }

    if vue then
        -- clignement d'entree, la vue, clignement, le tour
        local t1 = FERMER
        local t2 = t1 + DUREE_VUE
        cine.raccords = { t1, t2 }
        cine.duree = t2 + DUREE_TOUR
        cine.titre = { 0.9, t2 - 0.3 }
        cine.touches = { t2 + 1.2, cine.duree - 1.0 }
        timer.Create(NOM .. "_Plan", t1, 1, function()
            if not cine or cine.fin then return end
            cine.plan = 1
            ARK_CINE.Play({
                duration = DUREE_VUE, blendIn = 0, blendOut = 0, blink = 0, libre = true,
                shot = PlanVue,
                -- jamais de nouveau crochet de camera depuis l'interieur du
                -- crochet qui se termine : le plan suivant part a l'image d'apres,
                -- dans le noir du clignement
                onEnd = function()
                    if not cine then return end
                    cine.plan = 0
                    timer.Simple(0, function()
                        if cine and not cine.fin then JouerTour(DUREE_TOUR, 0) end
                    end)
                end,
            })
        end)
    else
        cine.raccords = {}
        cine.duree = DUREE_SEUL
        cine.titre = { 0.9, 8.2 }
        cine.touches = { 8.8, DUREE_SEUL - 1.0 }
        JouerTour(DUREE_SEUL, 1.2)
    end

    CacherHUD(true)
    hook.Add("CreateMove", NOM, Immobile)
    -- les autres ecrans d'arrivee (avertissements, provenance) attendent une
    -- cinematique en cours : ils lisent ce drapeau. Les bandes du mode cinema
    -- passent par HUDPaint, coupe ici : pas de doublon.
    if not _G.ARK_CINEMA_ACTIVE then
        _G.ARK_CINEMA_ACTIVE = true
        cine.drapeau = true
    end

    voile = vgui.Create("DPanel")
    voile:SetPos(0, 0)
    voile:SetSize(ScrW(), ScrH())
    voile:SetMouseInputEnabled(false)
    voile:SetKeyboardInputEnabled(false)
    voile.Paint = Peindre
    voile.Think = Garder
end

