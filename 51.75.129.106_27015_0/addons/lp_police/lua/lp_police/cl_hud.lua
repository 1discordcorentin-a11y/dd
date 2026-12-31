-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_hud.lua
--[[-------------------------------------------------------------------------
    lp_police : éléments à l'écran (client)
    - anneau de menottage (agent et suspect)
    - bandeau du menotté, bandeau de l'agent qui escorte
    - compte à rebours en cellule
    - menu C : tablette (agents), mon permis (tout le monde)
    Rien n'est dessiné quand rien ne concerne le joueur (retour immédiat).
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPolice.UI
local C = U.C
local S = U.S

local function bandeau(texte, sous, couleur, y, a)
    local P = U.P
    local w = math.max(H.Largeur(texte, P.Gras), sous and H.Largeur(sous, P.Petit) or 0) + S(58)
    local h = sous and S(54) or S(40)
    local x = (ScrW() - w) / 2
    H.BoiteBord(x, y, w, h, h / 2, C.Fond, C.Bord, a)
    H.Rond(x + S(22), y + h / 2, S(5), couleur, a)
    H.Texte(texte, P.Gras, x + S(38), y + (sous and S(9) or (h - U.LH.Gras) / 2), C.Texte, a)
    if sous then H.Texte(sous, P.Petit, x + S(38), y + S(9) + U.LH.Gras + S(2), C.Gris, a) end
end

local fondu = { menotte = 0, escorte = 0, cellule = 0, grade = 0 }
local dernierEscorte
local progAff = nil   -- progression affichée (glisse vers la vraie valeur)

-- haut-gauche : pastille du grade de l'agent en service.
-- Médaillon rond (tracé de l'insigne, anneau de progression jusqu'au grade suivant) + nom du grade
-- + logos de spécialité. Sous les compteurs du staff (lp_moderation) quand ils sont affichés.
local function carteGrade(moi)
    local agent = LPPolice.Corps(moi) ~= nil and moi:Alive()
    fondu.grade = U.Approche(fondu.grade, agent and 1 or 0, 6)
    if fondu.grade < 0.01 then progAff = nil return end
    local g = U.InfosGrade(moi)
    if not g then return end
    local info = LPPolice.InfoMetier(moi) or {}
    local corps = LPPolice.Corps(moi)
    local P, LH = U.P, U.LH
    local f = fondu.grade
    local a = 255 * f

    local y = S(18)
    local hg = H.HautGaucheBas
    if hg and hg.t and RealTime() - hg.t < 0.5 then y = hg.bas + S(10) end
    local x = S(24) - (1 - U.Sortie(f)) * S(20)
    local h = S(36)

    local spes = {}
    for id in string.gmatch(moi:GetNW2String("LPPol_Spes", ""), "[^,]+") do
        local def = LPPolice.Config.Specialites[id]
        local logo = def and def.corps ~= "raid" and U.LogoSpe(id)   -- RAID : le logo est déjà dans le médaillon
        if logo then spes[#spes + 1] = logo end
    end
    local tl = S(20)
    local indicatif = moi:GetNW2String("LPPol_Patrouille", "")   -- affectation (TV ALPHA…), lp_police 1.1
    local wInd = indicatif ~= "" and (H.Largeur(indicatif, P.Gras) + S(22)) or 0
    local w = h + S(6) + H.Largeur(g.nom, P.Gras) + S(14) + #spes * (tl + S(4)) + wInd

    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("gradePolice", x, y, w, h, 0, 0) end
    -- éclat après une annonce de carrière (cl_carriere.lua)
    local e = 0
    local t0 = U.EclatGrade
    if t0 and RealTime() >= t0 then e = math.max(0, 1 - (RealTime() - t0) / 2.5) end
    if e > 0 then
        local pulse = e * (0.55 + 0.45 * math.sin((RealTime() - t0) * 9))
        H.Boite(x - S(3), y - S(3), w + S(6), h + S(6), h / 2 + S(3), g.couleur, 120 * pulse * f)
    end
    H.BoiteBord(x, y, w, h, h / 2, C.Fond, C.Bord, 230 * f)

    -- médaillon
    local cx, cy = x + h / 2, y + h / 2
    local c = g.couleur
    H.Rond(cx, cy, S(13), { c[1] * 0.2, c[2] * 0.2, c[3] * 0.24 }, a)
    if g.p then
        progAff = progAff and Lerp(math.min(1, FrameTime() * 3), progAff, g.p) or g.p
        U.Anneau(cx, cy, S(16), S(2), 1, C.Bord, a)
        U.Anneau(cx, cy, S(16), S(2), progAff, c, a)
    else
        U.Anneau(cx, cy, S(16), S(2), 1, c, 150 * f)
    end
    local glyphe, logo = U.Glyphe(corps, moi:GetNW2Int("LPPol_GradeNum", 0), info.chefRaid)
    if glyphe then
        local t = logo and S(22) or S(18)
        U.Image(glyphe, cx - t / 2, cy - t / 2, t, t, a)
    else
        H.Texte(g.code, P.Label, cx, cy - LH.Label / 2, c, a, 1)
    end

    -- nom du grade, logos de spécialité
    local tx = x + h + S(6)
    tx = tx + H.Texte(g.nom, P.Gras, tx, y + (h - LH.Gras) / 2 - S(1), C.Texte, a) + S(8)
    for _, l in ipairs(spes) do
        U.Image(l, tx, y + (h - tl) / 2, tl, tl, a)
        tx = tx + tl + S(4)
    end
    if indicatif ~= "" then
        H.Rect(tx, y + S(9), 1, h - S(18), C.Bord, a)
        H.Texte(indicatif, P.Gras, tx + S(10), y + (h - LH.Gras) / 2 - S(1), C.BleuC, a)
    end
    if disposition then disposition.Fin() end
end

hook.Add("HUDPaint", "LPPolice.HUD", function()
    local moi = LocalPlayer()
    if not IsValid(moi) then return end
    local t = CurTime()

    carteGrade(moi)

    -- menottage en cours (côté agent ou côté suspect)
    local fin = moi:GetNW2Float("LPPol_Menottage", 0)
    local texte = "Menottage…"
    if fin == 0 then fin = moi:GetNW2Float("LPPol_SubitMenottage", 0) texte = "On te passe les menottes" end
    if fin > 0 and fin > t then
        local duree = LPPolice.Config.Menottes.Duree
        local p = 1 - (fin - t) / duree
        local cx, cy = ScrW() / 2, ScrH() / 2 + S(70)
        H.Rond(cx, cy, S(30), C.Fond, 235)
        U.Anneau(cx, cy, S(26), S(4), 1, C.Bord, 255)
        U.Anneau(cx, cy, S(26), S(4), p, C.Bleu, 255)
        H.Icone("lock", cx, cy, S(18), C.Texte)
        H.Texte(texte, U.P.Gras, cx, cy + S(40), C.Texte, 255, 1)
    end

    -- aide « E : escorter » quand un agent sans menottes en main vise un menotté
    if LPPolice.EstAgent(moi) and not LPPolice.EstMenotte(moi) and not moi:InVehicle() then
        local w = moi:GetActiveWeapon()
        if not (IsValid(w) and w:GetClass() == LPPolice.Config.Menottes.Objet) then
            local depart = moi:GetShootPos()
            local tr = util.TraceHull({ start = depart, endpos = depart + moi:GetAimVector() * 110, filter = moi,
                mins = Vector(-5, -5, -5), maxs = Vector(5, 5, 5), mask = MASK_SHOT_HULL })
            local e = tr.Entity
            if IsValid(e) and e:IsPlayer() and LPPolice.EstMenottePolice(e) and not e:InVehicle() then
                local P, LH = U.P, U.LH
                local texte = e:GetNW2Entity("LPPol_Escorte") == moi and "Lâcher" or "Escorter"
                local x, y, h = ScrW() / 2 + S(34), ScrH() / 2 + S(14), S(22)
                local kw = H.Largeur("E", P.Label) + S(14)
                H.Boite(x, y, kw, h, S(6), C.Blanc, 235)
                H.Texte("E", P.Label, x + kw / 2, y + (h - LH.Label) / 2, { 17, 17, 17 }, 255, 1)
                H.Texte(texte, P.Texte, x + kw + S(8), y + (h - LH.Texte) / 2, C.Texte, 255)
            end
        end
    end

    -- suspect menotté
    local menotte = moi:GetNW2Bool("LPPol_Menotte", false) and not moi:GetNW2Bool("LP_Serflex", false)   -- serflex : cl_serflex.lua
    fondu.menotte = U.Approche(fondu.menotte, menotte and 1 or 0, 8)
    if fondu.menotte > 0.01 then
        local escorte = moi:GetNW2Entity("LPPol_Escorte")
        local par = moi:GetNW2Entity("LPPol_Par")
        local sous = IsValid(escorte) and ("Escorté par " .. H.NomVisible(escorte)) or (IsValid(par) and ("Par " .. H.NomVisible(par)) or nil)
        bandeau("Tu es menotté", sous, C.Rouge, ScrH() - S(170) + (1 - fondu.menotte) * S(20), 255 * fondu.menotte)
    end

    -- agent qui escorte
    -- agent qui escorte : bandeau tant que l'escorte dure
    local escorte = LPPolice.EstAgent(moi) and LPPolice.Escorte and LPPolice.Escorte(moi) or nil
    fondu.escorte = U.Approche(fondu.escorte, escorte and 1 or 0, 8)
    if escorte then dernierEscorte = escorte end
    if fondu.escorte > 0.01 and IsValid(dernierEscorte) then
        local w = moi:GetActiveWeapon()
        local avecMenottes = IsValid(w) and w:GetClass() == LPPolice.Config.Menottes.Objet
        local sous = avecMenottes and "E sur lui : lâcher · clic droit sur un véhicule : l'y installer · R : fouiller"
            or "E sur lui : lâcher · sors tes menottes pour le fouiller ou le mettre en véhicule"
        bandeau("Tu escortes " .. H.NomVisible(dernierEscorte), sous, C.Bleu,
            ScrH() - S(170) + (1 - fondu.escorte) * S(20), 255 * fondu.escorte)
    end

    -- cellule
    local finCellule = moi:GetNW2Float("LPPol_FinCellule", 0)
    fondu.cellule = U.Approche(fondu.cellule, finCellule > 0 and 1 or 0, 8)
    if fondu.cellule > 0.01 then
        local reste = math.max(0, finCellule - t)
        local a = 255 * fondu.cellule
        local w, h = S(380), S(78)
        local x, y = (ScrW() - w) / 2, S(26) - (1 - fondu.cellule) * S(20)
        H.BoiteBord(x, y, w, h, S(18), C.Fond, C.Bord, a)
        H.Texte("EN CELLULE", U.P.Label, x + S(20), y + S(14), C.RougeC, a)
        H.Texte(string.format("%02d:%02d", math.floor(reste / 60), math.floor(reste % 60)), U.P.Grand, x + w - S(20), y + (h - U.LH.Grand) / 2, C.Texte, a, 2)
        local motif = moi:GetNW2String("LPPol_Motif", "")
        H.Texte(H.Couper(motif ~= "" and motif or "Peine en cours", U.P.Petit, w - S(150)), U.P.Petit, x + S(20), y + S(14) + U.LH.Label + S(6), C.Gris, a)
        H.Texte("Tes affaires te seront rendues à la sortie.", U.P.Petit, x + S(20), y + S(14) + U.LH.Label + U.LH.Petit + S(9), C.Doux, a)
    end
end)

---------------------------------------------------------------- menu C
hook.Add("LPHud_MenuC", "LPPolice", function(items)
    local moi = LocalPlayer()
    if LPPolice.EstAgent(moi) then
        table.insert(items, 1, { label = "Tablette police", icone = "police", fn = function()
            if H.MenuC and H.MenuC.Fermer then H.MenuC.Fermer() end
            if LPPolice.OuvrirTablette then LPPolice.OuvrirTablette() end
        end })
    end
    -- le permis se consulte avec l'objet « Permis de conduire » (clic droit), plus depuis le menu C
end)

concommand.Add("lp_police_tablette", function() if LPPolice.OuvrirTablette then LPPolice.OuvrirTablette() end end)

