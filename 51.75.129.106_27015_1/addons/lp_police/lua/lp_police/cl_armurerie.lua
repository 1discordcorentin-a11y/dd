-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_armurerie.lua
--[[-------------------------------------------------------------------------
    lp_police : fenêtre de l'armurerie du commissariat et de l'arsenal du RAID (client) — v1.14.1
    Deux colonnes :
      - à gauche : la liste des armes (vignette 3D, nom, état) puis l'équipement (gilet de service, objets) ;
      - à droite : l'arme choisie en grand (aperçu 3D, caractéristiques, un seul bouton d'action),
        puis les munitions des armes que l'agent porte, en un clic (+1 chargeur / +3 chargeurs).
    Sans arme à prendre (petit grade) : une seule colonne, munitions puis équipement.
    Chaque bouton envoie une demande ; le serveur revérifie tout et renvoie les données : la fenêtre est
    alors mise à jour sur place (même arme choisie, même défilement, sans rejouer l'animation d'ouverture).
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPolice.UI
local C = U.C
local S = U.S

local fenetre          -- { voile, f, ent, sel, corps, defil = { gauche, droite } }

---------------------------------------------------------------- envois
local function envoyerMunitions(ent, c, q)
    if q <= 0 then return end
    net.Start("LPPolice.Armurerie")
        net.WriteEntity(ent)
        net.WriteUInt(1, 4)
        net.WriteString(c)
        net.WriteUInt(math.Clamp(q, 0, 9999), 14)
    net.SendToServer()
end
local function envoyerArme(ent, a)
    net.Start(a.kind == "service" and "LPPolice.ArmurerieService" or "LPPolice.ArmurerieArme")
        net.WriteEntity(ent)
        net.WriteUInt(a.i, 6)
    net.SendToServer()
end

---------------------------------------------------------------- données d'une arme
local TYPES = {
    ["submachine gun"] = "Pistolet-mitrailleur", ["smg"] = "Pistolet-mitrailleur",
    ["shotgun"] = "Fusil à pompe", ["rifle"] = "Fusil d'assaut", ["assault rifle"] = "Fusil d'assaut",
    ["carbine"] = "Fusil d'assaut", ["battle rifle"] = "Fusil de combat", ["sniper rifle"] = "Fusil de précision",
    ["designated marksman rifle"] = "Fusil de précision", ["pistol"] = "Pistolet", ["revolver"] = "Revolver",
    ["light machine gun"] = "Mitrailleuse", ["machine gun"] = "Mitrailleuse",
}
-- 1.15.0 : armes FA:S (pas de champ Type) : famille déduite du type de munitions (lp_armes 1.1.0)
local TYPES_MUN = { pistol = "Pistolet", ["357"] = "Revolver", smg1 = "Pistolet-mitrailleur", ar2 = "Fusil d'assaut",
    buckshot = "Fusil à pompe", SniperPenetratedRound = "Fusil de précision" }
local function fiche(c)
    local t = weapons.Get(c or "") or {}
    local P, PT = t.Primary or {}, t.Primary_TFA or {}
    local n = tonumber(P.NumShots or PT.NumShots) or 1
    local dg = tonumber(P.Damage or PT.Damage)
    local typ = TYPES[string.lower(tostring(t.Type or ""))] or (n > 1 and "Fusil à pompe") or nil
    local cadence = tonumber(P.RPM or PT.RPM)
    if t.IsFAS2Weapon then
        local voulu, plombs
        if LPArmes and LPArmes.Valeur then voulu, plombs = LPArmes.Valeur(c) end
        n = plombs or tonumber(t.Shots) or 1
        dg = voulu or tonumber(t.Damage)
        typ = TYPES_MUN[tostring(P.Ammo)] or (n > 1 and "Fusil à pompe") or nil
        local delai = tonumber(t.FireDelay) or 0
        cadence = delai > 0 and math.Round(60 / delai) or nil
    end
    return {
        type = typ,
        degats = dg and dg > 0 and dg * math.max(n, 1) or nil,
        degatsTxt = dg and dg > 0 and (n > 1 and (n .. " × " .. math.Round(dg)) or tostring(math.Round(dg))) or nil,
        cadence = cadence,
        chargeur = tonumber(P.ClipSize or PT.ClipSize),
    }
end

-- service + arsenal → une seule liste { kind, i, c, nom, etat = porte | dispo | bloque, note, tag }
local function listeArmes(d)
    local l = {}
    for _, a in ipairs(d.service or {}) do
        l[#l + 1] = { kind = "service", i = a.i, c = a.c, nom = a.nom,
            etat = a.porte and "porte" or (a.bloque and "bloque" or "dispo"),
            note = a.bloque and ("Rends d'abord ton " .. a.bloque .. " : une seule arme longue à la fois.") or nil }
    end
    for _, a in ipairs(d.armes or {}) do
        l[#l + 1] = { kind = "arsenal", i = a.i, c = a.c, nom = a.nom,
            etat = a.etat == "rendre" and "porte" or "dispo",
            tag = a.reserve and "THP / Chef" or nil }
    end
    return l
end

local ETATS = {
    porte  = { "Sur toi",     C.VertF,  C.VertC },
    dispo  = { "Disponible",  C.BleuF,  C.BleuC },
    bloque = { "Indisponible", C.AmbreF, C.Ambre },
}

---------------------------------------------------------------- petits éléments
local function titreSection(parent, texte, y, w)
    local p = vgui.Create("DPanel", parent)
    p:SetPos(0, y) p:SetSize(w, S(26))
    p.Paint = function() H.Texte(texte, U.P.Sur, S(2), S(4), C.Doux) end
    return S(30)
end

local function barre(x, y, w, h, v, a)
    H.Boite(x, y, w, h, h / 2, C.Fond, a)
    if v > 0 then H.Boite(x, y, math.max(h, w * math.Clamp(v, 0, 1)), h, h / 2, C.Bleu, a) end
end

---------------------------------------------------------------- construction
local construireCorps

local function animer(p, rang, premier)
    if premier then U.Echelonner(p, rang) else p.t0 = 0 end
end
local function prog(p) return U.Progression(p) end

-- carte de l'arme choisie (colonne de droite)
local function carteDetail(parent, ent, a, w, premier)
    local P, LH = U.P, U.LH
    local fi = fiche(a.c)
    local hPrev = S(200)
    local h = S(12) + hPrev + S(14) + LH.Moyen + S(6) + LH.Petit + S(14) + 3 * S(22) + S(12) + S(42) + S(14)
    local p = vgui.Create("EditablePanel", parent)
    p:SetSize(w, h)
    animer(p, 1, premier)

    local ap = LPPolice.ApercuArme(p, a.c, { balance = true, tourner = true })
    ap:SetPos(S(12), S(12))
    ap:SetSize(w - S(24), hPrev)

    local yNom = S(12) + hPrev + S(14)
    local yEtat = yNom + LH.Moyen + S(6)
    local yStats = yEtat + LH.Petit + S(14)
    local stats = {
        { "Dégâts par tir", fi.degats and fi.degats / 50, fi.degatsTxt },
        { "Cadence", fi.cadence and fi.cadence / 1000, fi.cadence and (math.Round(fi.cadence) .. " coups/min") },
        { "Chargeur", fi.chargeur and fi.chargeur / 40, fi.chargeur and (fi.chargeur .. (fi.chargeur > 1 and " cartouches" or " cartouche")) },
    }
    local e = ETATS[a.etat] or ETATS.dispo
    p.Paint = function(self, pw, ph)
        local pr = prog(self)
        local al = 255 * pr
        ap.alpha = al
        H.BoiteBord(0, 0, pw, ph, S(16), C.Carte, C.Bord, al)
        H.Texte(H.Couper(a.nom, P.Moyen, pw - S(150)), P.Moyen, S(18), yNom, C.Texte, al)
        local x = pw - S(18)
        local tw = H.Largeur(e[1], P.Label) + S(16)
        U.Pastille(e[1], x - tw, yNom + (LH.Moyen - S(20)) / 2, e[2], e[3], al)
        local morceaux = {}
        if fi.type then morceaux[#morceaux + 1] = fi.type end
        morceaux[#morceaux + 1] = a.kind == "arsenal" and "Arsenal du RAID" or "Arme de service"
        if a.tag then morceaux[#morceaux + 1] = a.tag end
        local ligne = a.note or table.concat(morceaux, " · ")
        H.Texte(H.Couper(ligne, P.Petit, pw - S(36)), P.Petit, S(18), yEtat, a.note and C.Ambre or C.Gris, al)
        for k, s in ipairs(stats) do
            local yy = yStats + (k - 1) * S(22)
            H.Texte(s[1], P.Label, S(18), yy + (S(12) - LH.Label) / 2, C.Doux, al)
            if s[3] then
                barre(S(130), yy + S(3), pw - S(130) - S(150), S(6), s[2] or 0, al)
                H.Texte(s[3], P.Label, pw - S(18), yy + (S(12) - LH.Label) / 2, C.Texte, al, TEXT_ALIGN_RIGHT)
            else
                H.Texte("—", P.Label, S(130), yy + (S(12) - LH.Label) / 2, C.Doux, al)
            end
        end
    end
    local texte, style, actif
    if a.etat == "porte" then texte, style, actif = (a.kind == "arsenal" and "Rendre à l'arsenal" or "Rendre à l'armurerie"), "neutre", true
    elseif a.etat == "dispo" then texte, style, actif = "Prendre " .. a.nom, "primaire", true
    else texte, style, actif = "Indisponible", "fantome", false end
    local b = U.Bouton(p, texte, style, function() envoyerArme(ent, a) end)
    b:SetPos(S(14), h - S(14) - S(42))
    b:SetSize(w - S(28), S(42))
    b:SetActif(actif)
    return h
end

-- vignette d'arme (colonne de gauche)
local function vignette(parent, a, y, w, rang, premier, choisie, choisir)
    local P, LH = U.P, U.LH
    local h = S(72)
    local fi = fiche(a.c)
    local p = vgui.Create("DButton", parent)
    p:SetText("")
    p:SetPos(0, y) p:SetSize(w, h)
    animer(p, rang, premier)
    p.survol = 0
    local ap = LPPolice.ApercuArme(p, a.c, { fond = false })
    ap:SetPos(S(8), S(6))
    ap:SetSize(S(104), h - S(12))
    local e = ETATS[a.etat] or ETATS.dispo
    p.Paint = function(self, pw, ph)
        local pr = prog(self)
        local al = 255 * pr
        ap.alpha = al
        self.survol = U.Approche(self.survol, self:IsHovered() and 1 or 0, 14)
        local sel = choisie()
        local fond = sel and C.Actif or H.Melange(C.Champ, C.Survol, self.survol)
        H.BoiteBord(0, 0, pw, ph, S(14), fond, sel and C.Bleu or fond, al)
        H.Boite(S(8), S(6), S(104), ph - S(12), S(10), { 11, 20, 40 }, al)
        local x = S(124)
        H.Texte(H.Couper(a.nom, P.Gras, pw - x - S(10)), P.Gras, x, S(12), C.Texte, al)
        H.Texte(H.Couper(fi.type or "Arme", P.Petit, pw - x - S(10)), P.Petit, x, S(12) + LH.Gras + S(1), C.Gris, al)
        U.Pastille(e[1], x, ph - S(28), e[2], e[3], al)
    end
    p.DoClick = function() surface.PlaySound("ui/buttonclick.wav") choisir() end
    return h
end

-- ligne de munitions (colonne de droite) : +1 / +3 chargeurs en un clic
local function ligneMunition(parent, ent, l, y, w, rang, premier)
    local P, LH = U.P, U.LH
    local h = S(58)
    local p = vgui.Create("EditablePanel", parent)
    p:SetPos(0, y) p:SetSize(w, h)
    animer(p, rang, premier)
    local noms = {}
    for _, c in ipairs(l.armes or { l.c }) do
        if LocalPlayer():HasWeapon(c) or #(l.armes or {}) <= 1 then noms[#noms + 1] = (weapons.Get(c) or {}).PrintName or c end
    end
    local titre = #noms > 0 and table.concat(noms, ", ") or (l.arme or l.mun)
    local ch = math.max(1, l.chargeur or 1)
    p.Paint = function(self, pw, ph)
        local al = 255 * prog(self)
        H.Boite(0, 0, pw, ph, S(14), C.Champ, al)
        local lt = pw - S(268)
        H.Texte(H.Couper(titre, P.Gras, lt), P.Gras, S(16), S(11), C.Texte, al)
        H.Texte(H.Couper(l.mun .. " · réserve " .. (l.actuel or 0), P.Petit, lt), P.Petit, S(16), S(11) + LH.Gras + S(2), C.Gris, al)
    end
    local function bouton(texte, x, wb, q)
        local b = U.Bouton(p, texte, "neutre", function() envoyerMunitions(ent, l.c, q) end)
        b:SetPos(x, (h - S(34)) / 2) b:SetSize(wb, S(34))
    end
    if ch > 1 then
        bouton("+1 chargeur", w - S(252), S(118), ch)
        bouton("+3 chargeurs", w - S(128), S(118), ch * 3)
    else
        bouton("+1", w - S(140), S(60), 1)
        bouton("+3", w - S(72), S(60), 3)
    end
    return h
end

-- gilet et objets (colonne de gauche)
local function carteEquipement(parent, ent, d, y, w, rang, premier)
    local P, LH = U.P, U.LH
    local gilet = d.gilet or {}
    local h0 = y
    if (gilet.max or 0) > 0 then
        rang = rang + 1
        local h = S(100)
        local p = vgui.Create("EditablePanel", parent)
        p:SetPos(0, y) p:SetSize(w, h)
        animer(p, rang, premier)
        local plein = (gilet.actuel or 0) >= gilet.max
        p.Paint = function(self, pw, ph)
            local al = 255 * prog(self)
            H.Boite(0, 0, pw, ph, S(14), C.Champ, al)
            H.Texte("Gilet de service", P.Gras, S(14), S(12), C.Texte, al)
            H.Texte((gilet.actuel or 0) .. " / " .. gilet.max, P.Label, pw - S(14), S(14), C.Gris, al, TEXT_ALIGN_RIGHT)
            barre(S(14), S(12) + LH.Gras + S(8), pw - S(28), S(6), (gilet.actuel or 0) / math.max(gilet.max, 1), al)
            if gilet.perso then H.Texte("Gilet personnel porté : range-le d'abord.", P.Label, S(14), ph - S(26), C.Ambre, al) end
        end
        if not gilet.perso then
            local b = U.Bouton(p, plein and "Complet" or "Recharger", plein and "fantome" or "primaire", function()
                net.Start("LPPolice.ArmurerieGilet") net.WriteEntity(ent) net.SendToServer()
            end)
            b:SetPos(S(14), h - S(12) - S(30)) b:SetSize(w - S(28), S(30))
            b:SetActif(not plein)
        end
        y = y + h + S(8)
    end
    for _, o in ipairs(d.objets or {}) do
        rang = rang + 1
        local h = S(58)
        local p = vgui.Create("EditablePanel", parent)
        p:SetPos(0, y) p:SetSize(w, h)
        animer(p, rang, premier)
        local plein = (o.n or 0) >= (o.max or 1)
        p.Paint = function(self, pw, ph)
            local al = 255 * prog(self)
            H.Boite(0, 0, pw, ph, S(14), C.Champ, al)
            H.Texte(H.Couper(o.nom, P.Gras, pw - S(130)), P.Gras, S(14), S(11), C.Texte, al)
            H.Texte("Porté : " .. (o.n or 0) .. " / " .. (o.max or 1), P.Petit, S(14), S(11) + LH.Gras + S(2), C.Gris, al)
        end
        local b = U.Bouton(p, plein and "Maximum" or "Prendre", plein and "fantome" or "primaire", function()
            net.Start("LPPolice.ArmurerieObjet") net.WriteEntity(ent) net.WriteUInt(o.i, 6) net.SendToServer()
        end)
        b:SetPos(w - S(110), (h - S(32)) / 2) b:SetSize(S(98), S(32))
        b:SetActif(not plein)
        y = y + h + S(8)
    end
    return y - h0, rang
end

local function vide(parent, texte, y, w)
    local p = vgui.Create("DPanel", parent)
    p:SetPos(0, y) p:SetSize(w, S(52))
    p.Paint = function(_, pw, ph)
        H.Boite(0, 0, pw, ph, S(14), C.Champ)
        H.Texte(texte, U.P.Petit, S(16), (ph - U.LH.Petit) / 2, C.Gris)
    end
    return S(60)
end

construireCorps = function(d, premier)
    local f, ent = fenetre.f, fenetre.ent
    local anciens = { 0, 0 }
    if IsValid(fenetre.corps) then
        for k, sp in ipairs(fenetre.defil or {}) do if IsValid(sp) then anciens[k] = sp:GetVBar():GetScroll() end end
        fenetre.corps:Remove()
    end
    local pad, haut = S(24), S(84)
    local corps = vgui.Create("EditablePanel", f)
    corps:SetPos(pad, haut)
    corps:SetSize(f:GetWide() - pad * 2, f:GetTall() - haut - pad)
    fenetre.corps = corps

    local armes = listeArmes(d)
    local lignes = {}
    for _, l in ipairs(d.lignes or {}) do
        if l.porte or l.porte == nil and LocalPlayer():HasWeapon(l.c) then lignes[#lignes + 1] = l end
    end
    local W, Hc = corps:GetWide(), corps:GetTall()

    -- arme choisie : celle d'avant, sinon celle portée, sinon la première disponible
    local sel
    for _, a in ipairs(armes) do if a.c == fenetre.sel then sel = a end end
    if not sel then for _, a in ipairs(armes) do if a.etat == "porte" then sel = a break end end end
    if not sel then for _, a in ipairs(armes) do if a.etat == "dispo" then sel = a break end end end
    sel = sel or armes[1]
    fenetre.sel = sel and sel.c

    local function colonne(x, w)
        local sp = U.Defilement(corps)
        sp:SetPos(x, 0) sp:SetSize(w, Hc)
        return sp, w - S(12)
    end

    if #armes == 0 then
        -- une colonne : munitions puis équipement
        local sp, w = colonne(0, W)
        fenetre.defil = { sp }
        local y, rang = 0, 0
        y = y + titreSection(sp, "MUNITIONS", y, w)
        if #lignes == 0 then y = y + vide(sp, "Aucune arme portée n'utilise ces munitions.", y, w) end
        for _, l in ipairs(lignes) do rang = rang + 1 y = y + ligneMunition(sp, ent, l, y, w, rang, premier) + S(8) end
        y = y + S(8)
        if (d.gilet and (d.gilet.max or 0) > 0) or #(d.objets or {}) > 0 then
            y = y + titreSection(sp, "ÉQUIPEMENT", y, w)
            carteEquipement(sp, ent, d, y, w, rang, premier)
        end
    else
        local wg, ecart = S(300), S(18)
        local gauche, w1 = colonne(0, wg)
        local droite, w2 = colonne(wg + ecart, W - wg - ecart)
        fenetre.defil = { gauche, droite }

        -- gauche : armes puis équipement
        local y, rang = 0, 0
        y = y + titreSection(gauche, "ARMES", y, w1)
        for _, a in ipairs(armes) do
            rang = rang + 1
            y = y + vignette(gauche, a, y, w1, rang, premier, function() return fenetre and fenetre.sel == a.c end, function()
                if fenetre.sel == a.c then return end
                fenetre.sel = a.c
                construireCorps(fenetre.d, false)
            end) + S(8)
        end
        if (d.gilet and (d.gilet.max or 0) > 0) or #(d.objets or {}) > 0 then
            y = y + S(8)
            y = y + titreSection(gauche, "ÉQUIPEMENT", y, w1)
            carteEquipement(gauche, ent, d, y, w1, rang, premier)
        end

        -- droite : arme choisie puis munitions
        local yd = 0
        local carte = vgui.Create("EditablePanel", droite)
        carte:SetPos(0, yd)
        local hc = carteDetail(carte, ent, sel, w2, premier)
        carte:SetSize(w2, hc)
        yd = yd + hc + S(18)
        yd = yd + titreSection(droite, "MUNITIONS", yd, w2)
        if #lignes == 0 then yd = yd + vide(droite, "Aucune arme portée n'utilise ces munitions.", yd, w2) end
        for i, l in ipairs(lignes) do yd = yd + ligneMunition(droite, ent, l, yd, w2, i + 1, premier) + S(8) end
    end

    -- même défilement qu'avant la mise à jour
    if not premier then
        timer.Simple(0, function()
            if not fenetre then return end
            for k, sp in ipairs(fenetre.defil or {}) do
                if IsValid(sp) and anciens[k] > 0 then sp:GetVBar():SetScroll(anciens[k]) end
            end
        end)
    end
end

local function ouvrir(d)
    local ent = Entity(d.ent or 0)
    if not IsValid(ent) then return end
    local deux = #listeArmes(d) > 0
    local largeur = deux and S(900) or S(580)
    local hauteur = math.min(deux and S(780) or S(480), math.floor(ScrH() * 0.88))
    local voile, f = U.Ouvrir(largeur, hauteur, {
        garder = function()
            local moi = LocalPlayer()
            return IsValid(ent) and IsValid(moi) and moi:Alive() and moi:GetPos():DistToSqr(ent:GetPos()) < 220 * 220
        end,
        fermer = function() fenetre = nil end,
    })
    fenetre = { voile = voile, f = f, ent = ent, d = d, deux = deux }
    local P, LH = U.P, U.LH
    f.Paint = function(self, w, h)
        local dd = fenetre and fenetre.d or d
        H.BoiteBord(0, 0, w, h, S(20), C.Fond, C.Bord)
        H.Texte(dd.titre or "Armurerie", P.Titre, S(24), S(22), C.Texte)
        H.Texte(deux and "Choisis une arme à gauche · munitions en un clic à droite" or "Munitions de service et équipement",
            P.Petit, S(24), S(22) + LH.Titre + S(2), C.Gris)
    end
    local fermer = U.Bouton(f, "Fermer", "fantome", function() voile:Fermer() end)
    fermer:SetPos(f:GetWide() - S(24) - S(96), S(24))
    fermer:SetSize(S(96), S(32))
    construireCorps(d, true)
end

-- ouverture, et mise à jour sur place après chaque action
LPPolice.Recu.armurerie = function(d)
    local ent = Entity(d.ent or 0)
    if fenetre and IsValid(fenetre.voile) and not fenetre.voile.sortie and fenetre.ent == ent
        and fenetre.deux == (#listeArmes(d) > 0) then
        fenetre.d = d
        construireCorps(d, false)
        return
    end
    if fenetre and IsValid(fenetre.voile) then
        local v = fenetre.voile
        fenetre = nil
        v:Remove()
    end
    ouvrir(d)
end

