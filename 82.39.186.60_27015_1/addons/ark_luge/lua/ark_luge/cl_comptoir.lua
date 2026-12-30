-- oink.industries
-- lua source: addons/ark_luge/lua/ark_luge/cl_comptoir.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- LE PANNEAU DU COMPTOIR : mise, pot, inscrits, départ ; s'inscrire, se retirer, suivre la course. Les nombres viennent
-- du serveur ; le bouton n'envoie que le numéro de la course affichée. À droite, la colonne de l'animateur (cl_mj.lua).

if SERVER then return end

local L = ARK_LUGE
local S, COL, PH = L.S, L.COL, L.PHASE
local GA, DR, CE, HA = TEXT_ALIGN_LEFT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP

local panneau

local function Clic() surface.PlaySound("ark_peche/ui_clic.wav") end

--- Un bouton. `genre` : "or" (l'action), "verre" (le reste), "rouge".
function L.Bouton(parent, texte, genre, f)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.texte, b.survol = texte, 0
    function b:Paint(w, h)
        local UI = ARK_UI
        self.survol = Lerp(math.min(1, RealFrameTime() * 14), self.survol, self:IsEnabled() and self:IsHovered() and 1 or 0)
        local s = self.survol
        local txt = isfunction(self.texte) and self.texte() or self.texte
        if not self:IsEnabled() then
            if UI then UI.Draw(S(8), 0, 0, w, h, L.C(COL.BLANC, 10)) end
            L.Ecrire(txt, "ARK_Luge_Fort", w / 2, h / 2 - 1, COL.MUET, CE, CE, 150)
        elseif genre == "or" then
            if UI then
                UI.Draw(S(8), 0, 0, w, h, L.C(COL.OR, 255))
                UI.Draw(S(8), 0, 0, w, h, L.C(COL.BLANC, 46 * s))
            end
            L.Ecrire(txt, "ARK_Luge_Fort", w / 2, h / 2 - 1, COL.ENCRE, CE, CE)
        else
            if UI then
                UI.Draw(S(8), 0, 0, w, h, L.C(COL.BLANC, 14 + 18 * s))
                UI.Out(S(8), 0, 0, w, h, L.C(genre == "rouge" and COL.ROUGE or COL.BLANC, (genre == "rouge" and 110 or 34) + 60 * s), 1)
            end
            L.Ecrire(txt, "ARK_Luge_Fort", w / 2, h / 2 - 1, genre == "rouge" and COL.ROUGE or COL.TEXTE, CE, CE)
        end
        return true
    end
    function b:DoClick() Clic() f(self) end
    return b
end

local function Inscrit()
    local moi = LocalPlayer():EntIndex()
    for _, j in ipairs(L.Etat.inscrits) do if j.ent == moi then return j end end
end

local function Reste(h)
    local r = math.max(0, math.ceil(h - CurTime()))
    return string.format("%d:%02d", math.floor(r / 60), r % 60)
end

--- Une ligne « libellé … valeur ».
local function Ligne(x, y, w, gauche, droite, colD, polD)
    L.Ecrire(gauche, "ARK_Luge_Corps", x, y, COL.MUET, GA, HA)
    L.Ecrire(droite, polD or "ARK_Luge_Chiffre", x + w, y, colD or COL.TEXTE, DR, HA)
end

local SOUS = {
    [PH.FERMEE] = "Aucune course annoncée pour le moment.",
    [PH.INSCRIPTION] = "Inscriptions ouvertes. La mise est rendue si tu te retires avant le départ.",
    [PH.DEPART] = "Les coureurs sont sur la grille.",
    [PH.COURSE] = "La course est lancée.",
    [PH.PODIUM] = "La course est finie.",
}

local SOUS_KART = "Cases mystères : fonce dans un paquet, puis clique pour t'en servir."

local function Contenu(p, mj, grille, pres, staff)
    local m = S(32)
    local lg = S(380)                       -- colonne de gauche
    local g = vgui.Create("EditablePanel", p)
    g:SetPos(m, S(112))
    g:SetSize(lg, p:GetTall() - S(112) - m)
    function g:Paint(w, h)
        local e = L.Etat
        local ouvert = e.phase > 0
        -- trois nombres
        local t3 = w / 3
        local a = ouvert and 255 or 110
        L.Ecrire("Mise", "ARK_Luge_Corps", 0, 0, COL.MUET, GA, HA)
        L.Ecrire(ouvert and L.Ryos(e.mise) or "-", "ARK_Luge_Gros", 0, S(18), COL.TEXTE, GA, HA, a)
        L.Ecrire("Pot", "ARK_Luge_Corps", t3, 0, COL.MUET, GA, HA)
        L.Ecrire(ouvert and L.Ryos(e.pot) or "-", "ARK_Luge_Gros", t3, S(18), COL.GLACE_T, GA, HA, a)
        L.Ecrire(e.phase >= PH.COURSE and "Temps" or "Départ", "ARK_Luge_Corps", t3 * 2, 0, COL.MUET, GA, HA)
        local d = "-"
        if e.phase == PH.INSCRIPTION or e.phase == PH.DEPART then d = Reste(e.heure)
        elseif e.phase == PH.COURSE then d = Reste(2 * CurTime() - e.heure) end
        L.Ecrire(d, "ARK_Luge_Gros", t3 * 2, S(18), COL.TEXTE, GA, HA, a)
        local y = S(86)
        surface.SetDrawColor(COL.FILET)
        surface.DrawRect(0, y, w, 1)
        y = y + S(18)
        L.Ecrire("Partage du pot", "ARK_Luge_Fort", 0, y, COL.TEXTE, GA, HA)
        y = y + S(32)
        -- le partage d'aujourd'hui : à deux, le premier prend tout
        local pa = ouvert and e.parts or { 60, 25, 15 }
        local n = #e.inscrits
        for i = 1, 3 do
            local part = pa[i] or 0
            if ouvert and n == 2 then part = i == 1 and 100 or 0 end
            local gain = math.floor(e.pot * part / 100)
            local col = part > 0 and COL.TEXTE or COL.MUET
            local avec = ouvert and e.pot > 0
            Ligne(0, y, avec and w - S(130) or w, L.Rang(i), part .. " %", avec and COL.MUET or col)
            if avec then L.Ecrire(L.Ryos(gain) .. " ryos", "ARK_Luge_Chiffre", w, y, col, DR, HA) end
            y = y + S(26)
        end
        y = y + S(8)
        surface.SetDrawColor(COL.FILET)
        surface.DrawRect(0, y, w, 1)
        y = y + S(18)
        L.Ecrire("Pendant la course, ni dégâts ni techniques.", "ARK_Luge_Petit", 0, y, COL.MUET, GA, HA)
        L.Ecrire("Tu retrouves ta place, ta vie et ton chakra à la fin.", "ARK_Luge_Petit", 0, y + S(20), COL.MUET, GA, HA)
        L.Ecrire("Quitter en pleine course laisse ta mise dans le pot.", "ARK_Luge_Petit", 0, y + S(40), COL.MUET, GA, HA)
    end

    local bh = S(46)
    local b = L.Bouton(g, "", "or", function(self) if self.agir then self.agir() end end)
    b:SetSize(lg, bh)
    b:SetPos(0, g:GetTall() - bh)
    local retirer = L.Bouton(g, "Se retirer et reprendre ma mise", "verre", function() L.Demander(L.DEMANDE.RETIRER) end)
    retirer:SetSize(lg, bh)
    retirer:SetPos(0, g:GetTall() - bh)
    function g:Think()
        local e = L.Etat
        local ins = Inscrit()
        local peutRetirer = e.phase == PH.INSCRIPTION and ins ~= nil
        retirer:SetVisible(peutRetirer)
        retirer.texte = e.mise > 0 and "Se retirer et reprendre ma mise" or "Se retirer"
        b:SetVisible(not peutRetirer)
        if e.phase == PH.INSCRIPTION then
            local plein = #e.inscrits >= e.places
            b.texte = plein and "Complet" or not pres and "Va au comptoir pour t'inscrire"
                or (e.mise > 0 and ("S'inscrire pour " .. L.Ryos(e.mise) .. " ryos") or "S'inscrire")
            b:SetEnabled(not plein and pres)
            b.agir = function()
                local v = L.Etat.v
                L.Demander(L.DEMANDE.INSCRIRE, function() net.WriteUInt(v, 16) end)
            end
        elseif e.phase == PH.COURSE or e.phase == PH.DEPART then
            b.texte = "Suivre la course"
            b:SetEnabled(L.Moi() == nil)
            b.agir = function()
                L.Demander(L.DEMANDE.REGARDER)
                if IsValid(panneau) then panneau:Fermer() end
            end
        else
            b.texte = "Pas de course en ce moment"
            b:SetEnabled(false)
        end
    end

    -- ── les inscrits ──
    local li = vgui.Create("EditablePanel", p)
    li:SetPos(m + lg + S(36), S(112))
    li:SetSize(S(300), p:GetTall() - S(112) - m)
    local moi = LocalPlayer():EntIndex()
    function li:Paint(w, h)
        local e = L.Etat
        local places = e.phase > 0 and e.places or 8
        L.Ecrire("Inscrits", "ARK_Luge_Fort", 0, 0, COL.TEXTE, GA, HA)
        L.Ecrire(#e.inscrits .. " / " .. places, "ARK_Luge_Chiffre", w, S(2), COL.GLACE_T, DR, HA)
        local rh = math.min(S(34), (h - S(34)) / math.max(8, places))
        for i = 1, places do
            local y = S(34) + (i - 1) * rh
            local j = e.inscrits[i]
            if i > 1 then surface.SetDrawColor(255, 255, 255, 12) surface.DrawRect(0, y, w, 1) end
            local ty = y + rh / 2 - S(11)
            L.Ecrire(tostring(i), "ARK_Luge_Chiffre", S(18), ty, j and COL.MUET or COL.MUET, DR, HA, j and 255 or 90)
            if j then
                L.Nom(L.NomDe(j.ent), "ARK_Luge_Corps", "ARK_Luge_CorpsB", S(34), ty, j.ent == moi and COL.GLACE or COL.TEXTE, w - S(64), 255, true)
            else
                L.Ecrire("libre", "ARK_Luge_Corps", S(34), ty, COL.MUET, GA, HA, 90)
            end
        end
    end
    if mj then
        -- l'animateur retire un inscrit d'un clic sur sa ligne
        for i = 1, L.COURSE.PLACES_MAX do
            local x = vgui.Create("DButton", li)
            x:SetText("")
            x:SetSize(S(22), S(22))
            function x:Think()
                local e = L.Etat
                local places = e.phase > 0 and e.places or 8
                local rh = math.min(S(34), (li:GetTall() - S(34)) / math.max(8, places))
                self:SetPos(li:GetWide() - S(22), S(34) + (i - 1) * rh + (rh - S(22)) / 2)
                self:SetAlpha(e.inscrits[i] and e.phase < PH.PODIUM and 255 or 0)
                self:SetMouseInputEnabled(e.inscrits[i] ~= nil and e.phase < PH.PODIUM)
            end
            function x:Paint(w, h)
                L.Ecrire("×", "ARK_Luge_Fort", w / 2, h / 2 - 1, self:IsHovered() and COL.ROUGE or COL.MUET, CE, CE)
                return true
            end
            x:SetTooltip("Retirer de la course")
            function x:DoClick()
                local j = L.Etat.inscrits[i]
                if not j then return end
                Clic()
                L.DemanderMJ(L.MJ.EXCLURE, function() net.WriteUInt(j.n, 6) end)
            end
        end
        local c = L.ColonneMJ(p, grille)
        local cx = m + lg + S(36) + S(300) + S(36)
        c:SetPos(cx, S(112))
        c:SetSize(S(300), p:GetTall() - S(112) - m)
        c:Construire()
        if staff then L.Interrupteurs(p, S(420)):SetPos(cx - S(120), S(64)) end
    end
end

function L.OuvrirPanneau(mj, _, grille, pres, staff)
    if IsValid(panneau) then panneau:Remove() end
    if not ARK_UI then return end
    local p = vgui.Create("EditablePanel")
    panneau = p
    p:SetSize(S(mj and 1116 or 780), S(532))
    p:Center()
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)                 -- le clavier reste au jeu
    p.ne = RealTime()
    p:SetAlpha(0)
    p:AlphaTo(255, 0.18)
    function p:Paint(w, h)
        local UI = ARK_UI
        UI.Blur(0, 0, w, h)
        UI.Draw(S(14), 0, 0, w, h, L.C(COL.VERRE, 238))
        UI.Out(S(14), 0, 0, w, h, L.C(COL.BLANC, 26), 1)
        L.Ecrire("Course de luge", "ARK_Luge_Titre", S(32), S(26), COL.BLANC, GA, HA)
        local sous = not L.Actif() and "La course de luge est éteinte."
            or L.Etat.kart and L.Etat.phase == PH.INSCRIPTION and SOUS_KART or SOUS[L.Etat.phase]
        L.Ecrire(sous, "ARK_Luge_Corps", S(32), S(74), COL.MUET, GA, HA)
    end
    function p:Fermer()
        if self.ferme then return end
        self.ferme = true
        self:SetMouseInputEnabled(false)
        self:AlphaTo(0, 0.14, 0, function() if IsValid(p) then p:Remove() end end)
    end
    local depart = LocalPlayer():GetPos()
    function p:Think()
        -- s'éloigner du comptoir, mourir ou partir sur la grille le ferme
        local lp = LocalPlayer()
        if not lp:Alive() or L.Moi() or (not mj and lp:GetPos():DistToSqr(depart) > 160000) then self:Fermer() end
    end
    local x = vgui.Create("DButton", p)
    x:SetText("")
    x:SetSize(S(34), S(34))
    x:SetPos(p:GetWide() - S(34) - S(18), S(18))
    function x:Paint(w, h)
        L.Ecrire("×", "ARK_Luge_Gros", w / 2, h / 2 - 2, self:IsHovered() and COL.BLANC or COL.MUET, CE, CE)
        return true
    end
    function x:DoClick() Clic() p:Fermer() end
    if ARK_UI.PrendreEchap then ARK_UI.PrendreEchap(p, function(q) q:Fermer() end) end
    Contenu(p, mj, grille, pres, staff)
    surface.PlaySound("ark_peche/ui_ouvrir.wav")
end

--- La course change pendant que le panneau est ouvert : tout se relit à chaque image, rien à reconstruire.
function L.PanneauChange(avant, apres)
    if IsValid(panneau) and avant.phase == PH.INSCRIPTION and apres.phase == PH.DEPART and not Inscrit() then
        surface.PlaySound("ark_peche/ui_clic.wav")
    end
end

