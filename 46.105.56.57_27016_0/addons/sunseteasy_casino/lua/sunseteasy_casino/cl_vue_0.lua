-- oink.industries
-- lua source: addons/sunseteasy_casino/lua/sunseteasy_casino/cl_vue.lua
--[[
    Vue de près, commune aux machines et aux tables : caméra qui glisse du siège vers le jeu, panneau plein écran pour la souris
    (le clavier reste au jeu : tchat, micro, E pour se lever), le petit texte "E  Jouer" devant une place,
    et le gain animé des tables (roulette, poker) : montant qui monte, rayons, pluie de jetons.
]]
local V = SunsetCasinoBati

local function doux(k) return k * k * (3 - 2 * k) end
-- vers, cible : où se met la caméra et ce qu'elle regarde ; gene(joueur) : true = ce joueur bouche la vue, on ne le dessine pas
-- panneau:Aller(vers, cible, fov, durée) la fait glisser ailleurs (la roulette : du tapis à la roue)
-- SUNSET PERF 22/12/2026 : tailles des textes animés des gains (ici et dans cl_machines), créées d'un coup en s'asseyant et plus
-- une par une pendant l'animation (chaque création vide les lettres prêtes du jeu)
local TAILLES = { 18, 26, 28, 32, 36, 40, 44, 46, 48, 50, 52, 54, 56, 58, 60, 64, 68, 72 }
function V.OuvrirVue(vers, cible, fov, gene)
    if IsValid(V.Vue) then V.Vue:Remove() end
    if Sunset and Sunset.CreateFont then
        for _, t in ipairs(TAILLES) do Sunset:CreateFont("Bold", t) end
    end
    local p = vgui.Create("EditablePanel")
    V.Vue = p
    p.depuis, p.touches, p.vers, p.cible, p.fov, p.gene = RealTime(), {}, vers, cible, fov, gene
    p.t0, p.duree = p.depuis, .55
    p:SetSize(ScrW(), ScrH())
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    input.SetCursorPos(ScrW() / 2, ScrH() * .62)
    -- la vue à la troisième personne prendrait la caméra : mise de côté le temps de jouer
    local tiers = (hook.GetTable().CalcView or {})["SimpleTP.VueCamera"]
    if tiers then hook.Remove("CalcView", "SimpleTP.VueCamera") end
    function p:OnRemove()
        if tiers then hook.Add("CalcView", "SimpleTP.VueCamera", tiers) end
    end
    function p:Ou() -- position, point regardé et champ en ce moment
        local k = doux(math.Clamp((RealTime() - self.t0) / self.duree, 0, 1))
        return LerpVector(k, self.pos0 or self.vers, self.vers), LerpVector(k, self.cible0 or self.cible, self.cible), Lerp(k, self.fov0 or self.fov, self.fov)
    end
    function p:Aller(ou, quoi, champ, duree)
        self.pos0, self.cible0, self.fov0 = self:Ou()
        self.vers, self.cible, self.fov, self.t0, self.duree = ou, quoi, champ, RealTime(), duree
    end
    -- touche qui vient d'être enfoncée, touche tenue (rien pendant qu'on écrit ou dans le menu du jeu)
    function p:Appui(k)
        local bas = input.IsKeyDown(k) and not IsValid(vgui.GetKeyboardFocus()) and not gui.IsGameUIVisible() and not gui.IsConsoleVisible()
        local nouveau = bas and not self.touches[k]
        self.touches[k] = bas
        return nouveau, bas
    end
    return p
end

hook.Add("CalcView", "SunsetCasinoBati.Vue", function(_, pos, _, fov)
    local p = V.Vue
    if not IsValid(p) then return end
    p.pos0, p.fov0 = p.pos0 or pos, p.fov0 or fov
    local o, c, f = p:Ou()
    return { origin = o, angles = (c - o):Angle(), fov = f, znear = 2, drawviewer = false }
end)
function V.DePres() return IsValid(V.Vue) end -- arme et mains cachées pendant qu'on joue (autorun/sunseteasy_casino.lua)
function V.Gene(ply) return IsValid(V.Vue) and ply ~= LocalPlayer() and V.Vue.gene(ply) end
hook.Add("HUDShouldDraw", "SunsetCasinoBati.Vue", function(n)
    if IsValid(V.Vue) and (n == "CHudCrosshair" or n == "CHudWeaponSelection") then return false end
end)
hook.Add("PlayerBindPress", "SunsetCasinoBati.Vue", function(_, b)
    if IsValid(V.Vue) and string.sub(b, 1, 4) == "slot" then return true end -- les chiffres servent à jouer
end)

-- Devant une place. V.Invites.nom = function(joueur) : renvoie le texte et true si c'est pris, ou rien
V.Invites = V.Invites or {}
local texte, pris, prochaine
hook.Add("HUDPaint", "SunsetCasinoBati.Vue", function()
    if IsValid(V.Vue) or not GetGlobalBool("SunsetCasinoBati", false) then return end
    local t = RealTime()
    if t > (prochaine or 0) then
        prochaine, texte = t + .15, nil
        local moi = LocalPlayer()
        if V.Piece(EyePos()) and moi:Alive() and not moi:InVehicle() then
            for _, f in pairs(V.Invites) do
                texte, pris = f(moi)
                if texte then break end
            end
        end
    end
    local E = texte and Sunset and Sunset.Epure
    if not E then return end
    local police, y = Sunset:CreateFont("Bold", 16), ScrH() * .62
    local lt = pris and 0 or E.LargeurTouche("E", 15) + E.U(8)
    local x = ScrW() / 2 - (lt + E.Largeur(texte, police)) / 2
    if not pris then E.Touche(x, y, "E", 15) end
    E.Texte(texte, police, x + lt, y, pris and E.cGris or E.cTexte)
end)

-- ------------------------------------------------------------ gain animé
V.Jetons = { { 5000, 3 }, { 1000, 2 }, { 500, 1 }, { 100, 0 }, { 50, 5 }, { 10, 4 } } -- valeur et dessin sur la planche, pour toutes les tables
local PLANCHE = Material("models/sunseteasy/casino/cartes_jeu")
local OMBRE, DESSUS = 53, 54 -- cases de la planche (_outils/casino/jeux_cartes.py)
local sin, cos, floor, min, max = math.sin, math.cos, math.floor, math.min, math.max
local function rectangle(k, x, y, l, h) -- une case de la planche à l'écran
    local u, v = (k % 16 * 128 + 2) / 2048, (floor(k / 16) * 204 + 2) / 1024
    surface.SetMaterial(PLANCHE)
    surface.DrawTexturedRectUV(x, y, l, h, u, v, u + 124 / 2048, v + 200 / 1024)
end

-- Durée du montant qui monte, selon ce que le coup rapporte (gain divisé par la mise)
function V.DureeGain(x) return min(2.2, .7 + .35 * math.log(max(1, x))) end

-- Pluie de jetons lancés du bas de l'écran, en plusieurs vagues quand le coup est beau
function V.Fete(p, x, beau)
    p.fete = {}
    for k = 1, beau and 70 or x > 2 and 26 or 12 do
        p.fete[k] = { x = math.Rand(-.1, .1), y = 0, vx = math.Rand(-.5, .5), vy = -math.Rand(.6, 1.2), l = math.Rand(.6, 1.15), t = math.Rand(0, 6), part = math.Rand(0, beau and 1.6 or .3), s = V.Jetons[math.random(2, #V.Jetons)][2] }
    end
end
function V.DessinFete(p, l, h)
    local E, dt = Sunset.Epure, FrameTime()
    for k, q in pairs(p.fete or {}) do
        q.part = q.part - dt
        if q.part <= 0 then
            q.x, q.y, q.vy = q.x + q.vx * dt, q.y + q.vy * dt, q.vy + 1.4 * dt
            local w, s = E.U(60) * q.l, max(.12, math.abs(cos(RealTime() * 5 + q.t)))
            surface.SetDrawColor(255, 255, 255, 255)
            rectangle(DESSUS + q.s, l / 2 + q.x * h - w * s / 2, h * .86 + q.y * h - w / 2, w * s, w)
            if q.y > .3 then p.fete[k] = nil end
        end
    end
end

-- G = { depuis (RealTime), montant, duree, beau (rayons, plus gros), mention } ; tic(avancement) : le son du compteur
function V.DessinGain(p, G, l, h, y, tic)
    local E, depuis = Sunset.Epure, RealTime() - G.depuis
    local f, beau, la = math.Clamp(depuis / G.duree, 0, 1), G.beau, min(1, depuis * 8)
    local choc = max(0, 1 - depuis / .3) + max(0, 1 - math.abs(depuis - G.duree) / .16)
    if beau then
        draw.NoTexture()
        for k = 0, 11 do
            local an, e, long = depuis * .5 + k * math.pi / 6, .11, h * .34
            surface.SetDrawColor(255, 200, 90, (k % 2 == 0 and 38 or 20) * min(1, depuis * 3) * (.75 + .25 * sin(depuis * 5)))
            surface.DrawPoly({ { x = l / 2, y = y }, { x = l / 2 + cos(an - e) * long, y = y + sin(an - e) * long }, { x = l / 2 + cos(an + e) * long, y = y + sin(an + e) * long } })
        end
    end
    local lt = E.U(beau and 420 or 330)
    surface.SetDrawColor(0, 0, 0, 190 * la) -- l'ombre ronde des jetons, étirée : un fond sombre sans bord, pour lire le montant sur le feutre
    rectangle(OMBRE, l / 2 - lt, y - E.U(82), lt * 2, E.U(168))
    local montant = f < 1 and floor(G.montant * f / 10 + .5) * 10 or G.montant
    E.Texte("+ " .. V.Argent(montant), Sunset:CreateFont("Bold", (beau and 60 or 46) + 4 * math.Round(choc * 3)), l / 2, y - E.U(8), E.cVert, TEXT_ALIGN_CENTER, nil, la)
    E.Texte(G.mention, Sunset:CreateFont("Bold", 18), l / 2, y + E.U(30), E.cOr, TEXT_ALIGN_CENTER, nil, la)
    if f < 1 and RealTime() > (p.compte or 0) then
        p.compte = RealTime() + .075
        tic(f)
    end
end

