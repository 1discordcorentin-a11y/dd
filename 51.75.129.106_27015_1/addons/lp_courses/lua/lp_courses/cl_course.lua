-- oink.industries
-- lua source: addons/lp_courses/lua/lp_courses/cl_course.lua
--[[-------------------------------------------------------------------------
    lp_courses : affichage pendant la course (client). Ne décide de rien : points, rang et gains viennent du serveur.
    - Compte à rebours au centre (3, 2, 1, GO), bandeau en haut (parcours, point, chrono, position), classement à droite.
    - Prochain point : colonne de lumière dans le monde + repère au bord de l'écran ; le suivant en plus discret ;
      arrivée en vert. Résultat affiché 8 s à la fin (rang, temps, gain) ou raison de l'élimination.
    NB : se charge avant lp_hud : LPHud est lu à l'affichage, jamais au chargement du fichier.
---------------------------------------------------------------------------]]
local R = LPCourses
local cfg = R.Config

R.Ma = nil            -- course en cours : { id, nom, points, goT, pot, suivant, classement, fin, finT }

local P, LH = {}, {}
local policesFaites = false
local function polices()
    local H = LPHud
    if not H then return false end
    P.Rebours = H.Police("LPCourRebours", 900, 96)
    P.Titre   = H.Police("LPCourTitre", 800, 15)
    P.Texte   = H.Police("LPCourTexte", 600, 13)
    P.Petit   = H.Police("LPCourPetit", 700, 11)
    P.Chrono  = H.Police("LPCourChrono", 800, 22)
    P.Grand   = H.Police("LPCourGrand", 900, 34)
    for k, v in pairs(P) do LH[k] = H.Hauteur(v) end
    policesFaites = true
    return true
end
hook.Add("LPHud_Echelle", "LPCourses.Polices", function() if policesFaites then polices() end end)

local NUIT, IVOIRE, GRIS, OR, ROUGE, VERT = { 14, 16, 20 }, { 243, 239, 227 }, { 150, 156, 168 }, { 255, 190, 40 }, { 235, 70, 60 }, { 90, 220, 120 }
local function son(s) if s then surface.PlaySound(s) end end
local function ordinal(n) return n == 1 and "1er" or (n .. "e") end

---------------------------------------------------------------- réseau
net.Receive("LPCourses.Course", function()
    local typ = net.ReadUInt(3)
    if typ == 1 then
        local c = { id = net.ReadUInt(16), nom = net.ReadString(), points = {} }
        for i = 1, net.ReadUInt(8) do c.points[i] = net.ReadVector() end
        c.goT = net.ReadFloat()
        c.pot = net.ReadUInt(32)
        c.suivant, c.classement, c.dernierBip = 2, {}, -1
        R.Ma = c
    elseif not R.Ma then
        return
    elseif typ == 2 then
        R.Ma.suivant = net.ReadUInt(8)
        son(cfg.Sons.Point)
    elseif typ == 3 then
        local l = {}
        for i = 1, net.ReadUInt(3) do
            l[i] = { ply = net.ReadEntity(), nom = net.ReadString(), suivant = net.ReadUInt(8), fini = net.ReadBool(), elimine = net.ReadBool() }
        end
        R.Ma.classement = l
    elseif typ == 4 then
        local f = { rang = net.ReadUInt(3), temps = net.ReadFloat(), gain = net.ReadUInt(32), texte = net.ReadString() }
        R.Ma.fin, R.Ma.finT = f, RealTime()
        if f.rang == 0 then son(cfg.Sons.Elimine) else son(cfg.Sons.Arrivee) R.Ma.suivant = #R.Ma.points + 1 end
    elseif typ == 5 then
        local raison = net.ReadString()
        R.Ma = nil
        if LPHud and LPHud.Notifier then LPHud.Notifier("Course annulée : " .. raison, 1, 6) end
    end
end)

---------------------------------------------------------------- monde : colonnes de lumière
local faisceau = Material("trails/laser")
local lueur = Material("sprites/light_glow02_add")
local function colonne(pos, c, alpha, largeur)
    local haut = pos + Vector(0, 0, 900)
    render.SetMaterial(faisceau)
    render.DrawBeam(pos, haut, largeur, 0, 1, Color(c[1], c[2], c[3], alpha))
    render.SetMaterial(lueur)
    render.DrawSprite(pos + Vector(0, 0, 30), largeur * 4, largeur * 4, Color(c[1], c[2], c[3], alpha))
end
hook.Add("PostDrawTranslucentRenderables", "LPCourses.Points", function(profondeur, ciel)
    local c = R.Ma
    if not c or c.fin or ciel then return end
    local n = #c.points
    local s = c.suivant
    if s <= n then
        local couleur = s == n and cfg.Couleurs.Arrivee or cfg.Couleurs.Point
        colonne(c.points[s], couleur, 230, 70 + 10 * math.sin(RealTime() * 5))
        if s + 1 <= n then colonne(c.points[s + 1], s + 1 == n and cfg.Couleurs.Arrivee or cfg.Couleurs.Point, 70, 40) end
    end
    if CurTime() < c.goT then colonne(c.points[1], cfg.Couleurs.Depart, 160, 60) end
end)

---------------------------------------------------------------- écran
local function monRang(c)
    for i, l in ipairs(c.classement or {}) do if l.ply == LocalPlayer() then return i, #c.classement end end
    return nil, #(c.classement or {})
end

hook.Add("HUDPaint", "LPCourses.HUD", function()
    local c = R.Ma
    if not c then return end
    local H = LPHud
    if not H or (not policesFaites and not polices()) then return end
    local S = H.S
    local W, Hh = ScrW(), ScrH()
    local maintenant = CurTime()

    -- résultat (8 s) puis fin de l'affichage
    if c.fin then
        local e = math.Clamp((RealTime() - c.finT) / 0.3, 0, 1)
        if RealTime() - c.finT > 8 then R.Ma = nil return end
        local w, h = S(420), S(150)
        local x, y = W / 2 - w / 2, Hh * 0.28
        H.Boite(x, y, w, h, S(16), NUIT, 235 * e)
        local f = c.fin
        if f.rang == 0 then
            H.Texte("ÉLIMINÉ", P.Grand, W / 2, y + S(22), ROUGE, 255 * e, TEXT_ALIGN_CENTER)
            H.Texte(f.texte ~= "" and (string.upper(string.sub(f.texte, 1, 1)) .. string.sub(f.texte, 2)) or "", P.Texte, W / 2, y + S(22) + LH.Grand + S(6), GRIS, 255 * e, TEXT_ALIGN_CENTER)
            H.Texte("Ta mise est perdue.", P.Petit, W / 2, y + h - S(30), GRIS, 255 * e, TEXT_ALIGN_CENTER)
        else
            H.Texte(ordinal(f.rang) .. (f.rang == 1 and " · VICTOIRE" or ""), P.Grand, W / 2, y + S(18), f.rang == 1 and OR or IVOIRE, 255 * e, TEXT_ALIGN_CENTER)
            H.Texte("Temps : " .. R.Chrono(f.temps), P.Chrono, W / 2, y + S(18) + LH.Grand + S(4), IVOIRE, 255 * e, TEXT_ALIGN_CENTER)
            local g = f.gain > 0 and ("+ " .. (LPCore and LPCore.Argent and LPCore.Argent(f.gain) or (f.gain .. " €")) .. " " .. f.texte) or "Pas de gain à cette place."
            H.Texte(g, P.Texte, W / 2, y + h - S(32), f.gain > 0 and VERT or GRIS, 255 * e, TEXT_ALIGN_CENTER)
        end
        return
    end

    -- compte à rebours
    local reste = c.goT - maintenant
    if reste > 0 then
        local n = math.ceil(reste)
        if n ~= c.dernierBip then c.dernierBip = n if n <= 3 then son(cfg.Sons.Bip) end end
        local t = n <= 3 and tostring(n) or "PRÊTS ?"
        local echelle = 1 - (reste % 1)
        H.Texte(t, P.Rebours, W / 2, Hh * 0.30 - LH.Rebours / 2, n <= 1 and OR or IVOIRE, 255 * (0.4 + 0.6 * (1 - echelle)), TEXT_ALIGN_CENTER)
        H.Texte("Faux départ = +" .. cfg.FauxDepart.Penalite .. " s", P.Texte, W / 2, Hh * 0.30 + LH.Rebours / 2 + S(6), GRIS, 220, TEXT_ALIGN_CENTER)
    elseif reste > -1.2 then
        if not c.goJoue then c.goJoue = true son(cfg.Sons.Go) end
        H.Texte("GO !", P.Rebours, W / 2, Hh * 0.30 - LH.Rebours / 2, VERT, 255 * (1 + reste / 1.2), TEXT_ALIGN_CENTER)
    end

    -- bandeau du haut
    local total = #c.points - 1
    local faits = math.Clamp(c.suivant - 2, 0, total)
    local rang, nb = monRang(c)
    local bw, bh = S(520), S(56)
    local bx, by = W / 2 - bw / 2, H.HautY and H.HautY("course", bh, 50) or S(18)   -- 1.0.2 : file commune (lp_hud 2.3.11)
    H.Boite(bx, by, bw, bh, S(14), NUIT, 225)
    H.Texte(c.nom, P.Petit, bx + S(18), by + S(10), GRIS, 255)
    H.Texte(string.format("Point %d / %d", math.min(faits + 1, total), total), P.Titre, bx + S(18), by + S(10) + LH.Petit + S(3), IVOIRE, 255)
    H.Texte(R.Chrono(math.max(0, maintenant - c.goT)), P.Chrono, bx + bw / 2, by + (bh - LH.Chrono) / 2, IVOIRE, 255, TEXT_ALIGN_CENTER)
    H.Texte(rang and (ordinal(rang) .. " / " .. nb) or "—", P.Chrono, bx + bw - S(18), by + (bh - LH.Chrono) / 2, rang == 1 and OR or IVOIRE, 255, TEXT_ALIGN_RIGHT)
    -- barre de progression
    H.Boite(bx + S(14), by + bh - S(7), bw - S(28), S(3), S(1.5), { 60, 64, 72 }, 255)
    if total > 0 then H.Boite(bx + S(14), by + bh - S(7), (bw - S(28)) * faits / total, S(3), S(1.5), OR, 255) end

    -- classement à droite
    local y = math.floor(Hh * 0.32)                     -- 1.0.2 : sous les notifications (en haut à droite)
    for i, l in ipairs(c.classement or {}) do
        local moi = l.ply == LocalPlayer()
        H.Boite(W - S(230), y, S(210), S(28), S(8), moi and { 40, 46, 60 } or NUIT, 210)
        H.Texte(i .. ".", P.Texte, W - S(218), y + (S(28) - LH.Texte) / 2, l.elimine and ROUGE or (i == 1 and OR or GRIS), 255)
        H.Texte(H.Couper and H.Couper(l.nom, P.Texte, S(130)) or l.nom, P.Texte, W - S(194), y + (S(28) - LH.Texte) / 2, l.elimine and GRIS or IVOIRE, 255)
        local etat = l.elimine and "éliminé" or (l.fini and "arrivé" or ("pt " .. math.max(0, l.suivant - 2) .. "/" .. total))
        H.Texte(etat, P.Petit, W - S(30), y + (S(28) - LH.Petit) / 2, l.fini and VERT or GRIS, 255, TEXT_ALIGN_RIGHT)
        y = y + S(32)
    end

    -- repère du prochain point (au bord de l'écran s'il est hors champ)
    local cible = c.points[c.suivant]
    if cible then
        local sc = (cible + Vector(0, 0, 120)):ToScreen()
        local x, yy = sc.x, sc.y
        if not sc.visible then x, yy = W - x, Hh - yy end
        local bord = S(50)
        x, yy = math.Clamp(x, bord, W - bord), math.Clamp(yy, bord + S(70), Hh - S(150))
        local col = c.suivant == #c.points and cfg.Couleurs.Arrivee or cfg.Couleurs.Point
        H.Rond(x, yy, S(16), col, 230)
        local m = IsValid(LocalPlayer()) and math.floor(LocalPlayer():GetPos():Distance(cible) * 0.01905) or 0
        H.Texte(m .. " m", P.Petit, x, yy + S(20), IVOIRE, 255, TEXT_ALIGN_CENTER)
        H.Texte(c.suivant == #c.points and "ARRIVÉE" or tostring(c.suivant - 1), P.Petit, x, yy - LH.Petit / 2, NUIT, 255, TEXT_ALIGN_CENTER)
    end
end)

