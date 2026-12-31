-- oink.industries
-- lua source: addons/lp_armurier/lua/lp_armurier/cl_staff.lua
--[[-------------------------------------------------------------------------
    lp_armurier : page « Vendeur d'armes » du panneau staff (F6, lp_moderation)
    Visible pour la direction avec l’accès lp_mod_armurier.
    État (en ville / absent, temps restant, prochain passage, marché), « Faire venir » (au hasard ou sur un point),
    « Faire partir ». Le serveur revérifie l'accès ; chaque action est journalisée (logs staff).
    1.1.4 : fondateur (groupe superadmin) : position et distance de chaque point, « Y aller » (téléportation),
    « Repères en jeu » (points et vendeur dessinés à travers les murs, même F6 fermé).
---------------------------------------------------------------------------]]
local A = LPArm
local H = LPHud
local M = LPMod and LPMod.Panneau
if not H or not M then return end
local C = H.Config.Couleurs
local S = H.S

local P, L = {}, {}
local function polices()
    local police = LPMod.Police or H.Police
    P.Titre  = police("ArmStTitre", 800, 18)
    P.Nom    = police("ArmStNom", 700, 13)
    P.Texte  = police("ArmStTexte", 600, 12)
    P.Petit  = police("ArmStPetit", 600, 11)
    P.Bouton = police("ArmStBouton", 700, 12)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPArm.Staff", polices)

local etat = { recu = false, actif = false, fin = 0, zone = "", prochain = 0, eco = 1, arrivee = false, points = {}, message = "", ok = true, messageT = 0 }

local function demander(action, id)
    net.Start("LPArm.Staff")
    net.WriteUInt(action or 0, 2)
    net.WriteUInt(id or 0, 16)
    net.SendToServer()
end

net.Receive("LPArm.StaffEtat", function()
    etat.recu = true
    etat.actif = net.ReadBool()
    etat.fin = net.ReadFloat()
    etat.zone = net.ReadString()
    etat.prochain = net.ReadFloat()
    etat.eco = net.ReadFloat()
    etat.arrivee = net.ReadBool()
    etat.points = {}
    for i = 1, net.ReadUInt(8) do etat.points[i] = { id = net.ReadUInt(16), nom = net.ReadString() } end
    local msg, ok = net.ReadString(), net.ReadBool()
    if msg ~= "" then etat.message, etat.ok, etat.messageT = msg, ok, RealTime() end
    -- 1.1.4 : positions (fondateur seulement)
    etat.fondateur = net.ReadBool()
    etat.pnjPos = nil
    if etat.fondateur then
        for i = 1, #etat.points do etat.points[i].pos = net.ReadVector() end
        if net.ReadBool() then etat.pnjPos = net.ReadVector() end
    end
    -- liste reconstruite seulement si les points ont changé (sinon le défilement repartirait en haut toutes les 3 s)
    local sig = {}
    for _, p in ipairs(etat.points) do sig[#sig + 1] = p.id .. ":" .. p.nom end
    sig[#sig + 1] = tostring(etat.fondateur)
    sig = table.concat(sig, "|")
    if sig ~= etat.signature then
        etat.signature = sig
        if M.ArmRemplir then M.ArmRemplir() end
    end
end)

local function mmss(s)
    s = math.max(0, math.floor(s))
    if s >= 3600 then return string.format("%d h %02d", math.floor(s / 3600), math.floor(s % 3600 / 60)) end
    return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

local function bouton(parent, texte, danger, actif, clic)
    local b = M.Bouton(parent)
    b.Paint = function(self, w, h)
        local on = actif()
        local fond = not on and C.Champ or (danger and (self:IsHovered() and { 240, 90, 95 } or C.Rouge) or (self:IsHovered() and { 255, 255, 255 } or C.Bouton))
        H.Boite(0, 0, w, h, S(10), fond)
        H.Texte(texte, P.Bouton, w / 2, (h - L.Bouton) / 2, not on and C.TexteDoux or (danger and { 255, 255, 255 } or C.BoutonTexte), 255, 1)
    end
    b.DoClick = function() if actif() then surface.PlaySound("ui/buttonclick.wav") clic() end end
    b:SetSize(H.Largeur(texte, P.Bouton) + S(36), S(38))
    return b
end

local function page(zone)
    local zw, zh = zone:GetSize()
    local pad = S(26)
    etat.signature = nil
    demander(0)

    -- carte d'état
    local carte = vgui.Create("DPanel", zone)
    carte:SetPos(pad, S(20))
    carte:SetSize(zw - pad * 2, S(116))
    carte.Paint = function(_, w, h)
        H.Boite(0, 0, w, h, S(14), C.Carte)
        if not etat.recu then return H.Texte("Chargement…", P.Texte, S(20), S(20), C.TexteGris) end
        local col = etat.actif and C.Vert or (etat.arrivee and C.Faim or C.TexteDoux)
        H.Rond(S(20) + S(5), S(20) + L.Titre / 2, S(5), col, 255)
        local titre = etat.actif and "En ville" or (etat.arrivee and "Arrivée en cours…" or "Absent")
        H.Texte(titre, P.Titre, S(20) + S(18), S(20), C.Texte)
        local l1, l2
        if etat.actif then
            l1 = "Point : " .. etat.zone .. "   ·   part dans " .. mmss(etat.fin - CurTime())
        else
            l1 = "Prochain passage automatique dans " .. mmss(etat.prochain - CurTime())
        end
        l2 = string.format("Marché × %.2f   ·   %d point(s) d'apparition sur cette carte", etat.eco, #etat.points)
        H.Texte(l1, P.Texte, S(20), S(20) + L.Titre + S(10), C.TexteGris)
        H.Texte(l2, P.Petit, S(20), S(20) + L.Titre + S(10) + L.Texte + S(6), C.TexteDoux)
        if etat.message ~= "" and RealTime() - etat.messageT < 6 then
            H.Texte(etat.message, P.Texte, w - S(20), S(20) + (L.Titre - L.Texte) / 2, etat.ok and C.Vert or C.Rouge, 255, 2)
        end
    end

    -- actions
    local y = S(20) + S(116) + S(16)
    local venir = bouton(zone, "Faire venir (point au hasard)", false,
        function() return etat.recu and not etat.actif and not etat.arrivee and #etat.points > 0 end,
        function() demander(1, 0) end)
    venir:SetPos(pad, y)
    local partir = bouton(zone, "Faire partir", true, function() return etat.actif end, function() demander(2, 0) end)
    partir:SetPos(pad + venir:GetWide() + S(10), y)
    -- 1.1.4 : repères en jeu (fondateur) — bouton visible seulement si le serveur a envoyé les positions
    local reperes = bouton(zone, "Repères en jeu", false, function() return etat.fondateur == true end, function()
        A.Reperes = not A.Reperes
        surface.PlaySound(A.Reperes and "buttons/button14.wav" or "buttons/button15.wav")
    end)
    local peindre = reperes.Paint
    reperes.Paint = function(self, w, h)
        if not etat.fondateur then return end
        if A.Reperes then H.Boite(0, 0, w, h, S(10), C.Vert) H.Texte("Repères en jeu : affichés", P.Bouton, w / 2, (h - L.Bouton) / 2, { 255, 255, 255 }, 255, 1) return end
        peindre(self, w, h)
    end
    reperes:SetWide(H.Largeur("Repères en jeu : affichés", P.Bouton) + S(36))
    reperes:SetPos(pad + venir:GetWide() + S(10) + partir:GetWide() + S(10), y)
    y = y + S(38) + S(22)

    -- points
    local titrePoints = vgui.Create("DPanel", zone)
    titrePoints:SetPos(pad, y)
    titrePoints:SetSize(zw - pad * 2, L.Nom + S(4))
    titrePoints.Paint = function() H.Texte("Points d’apparition (lp_armurier_poser)", P.Nom, 0, 0, C.TexteGris) end
    y = y + L.Nom + S(12)

    local liste = vgui.Create("DScrollPanel", zone)
    liste:SetPos(pad, y)
    liste:SetSize(zw - pad * 2, zh - y - S(56))
    if M.Defilement then M.Defilement(liste) end

    local pied = vgui.Create("DPanel", zone)
    pied:SetPos(pad, zh - S(40))
    pied:SetSize(zw - pad * 2, S(24))
    pied.Paint = function() H.Texte("Chaque action est enregistrée dans les logs staff.", P.Petit, 0, 0, C.TexteDoux) end

    M.ArmRemplir = function()
        if not IsValid(liste) then M.ArmRemplir = nil return end
        liste:Clear()
        if #etat.points == 0 then
            local vide = vgui.Create("DPanel", liste)
            vide:Dock(TOP)
            vide:SetTall(S(50))
            vide.Paint = function(_, w, h)
                H.Boite(0, 0, w, h, S(12), C.Carte)
                H.Texte("Aucun point sur cette carte : pose-les en jeu avec lp_armurier_poser <nom>.", P.Texte, S(16), (h - L.Texte) / 2, C.TexteGris)
            end
            return
        end
        for _, pt in ipairs(etat.points) do
            local ligne = vgui.Create("DPanel", liste)
            ligne:Dock(TOP)
            ligne:DockMargin(0, 0, S(10), S(8))
            ligne:SetTall(S(52))
            ligne.Paint = function(_, w, h)
                local ici = etat.actif and etat.zone == (pt.nom ~= "" and pt.nom or ("point n° " .. pt.id))
                H.Boite(0, 0, w, h, S(12), ici and C.Actif or C.Carte)
                H.Texte("n° " .. pt.id, P.Nom, S(16), (h - L.Nom) / 2, C.TexteDoux)
                H.Texte(pt.nom ~= "" and pt.nom or "sans nom", P.Nom, S(16) + S(56), (h - L.Nom) / 2, C.Texte)
                local droite = etat.fondateur and S(310) or S(190)
                if ici then H.Texte("il est ici", P.Petit, w - droite, (h - L.Petit) / 2, C.Vert, 255, 2) end
                if etat.fondateur and pt.pos then                  -- 1.1.4 : position et distance (fondateur)
                    local moi = LocalPlayer()
                    local d = IsValid(moi) and math.floor(moi:GetPos():Distance(pt.pos) / 52.5) or 0
                    H.Texte(string.format("%d, %d, %d  ·  %d m", pt.pos.x, pt.pos.y, pt.pos.z, d), P.Petit,
                        S(16) + S(56) + H.Largeur(pt.nom ~= "" and pt.nom or "sans nom", P.Nom) + S(16), (h - L.Petit) / 2, C.TexteDoux)
                end
            end
            local b = bouton(ligne, "Faire venir ici", false,
                function() return not etat.actif and not etat.arrivee end,
                function() demander(1, pt.id) end)
            b:SetSize(S(160), S(34))
            local tp
            if etat.fondateur then
                tp = bouton(ligne, "Y aller", false, function() return true end, function() demander(3, pt.id) end)
                tp:SetSize(S(110), S(34))
            end
            ligne.PerformLayout = function(_, w, h)
                b:SetPos(w - S(160) - S(9), (h - S(34)) / 2)
                if IsValid(tp) then tp:SetPos(w - S(160) - S(9) - S(110) - S(8), (h - S(34)) / 2) end
            end
        end
    end
    M.ArmRemplir()

    -- actualisation pendant que la page est ouverte (temps restant, arrivée)
    local prochaine = RealTime() + 3
    zone.Think = function()
        if RealTime() >= prochaine then
            prochaine = RealTime() + 3
            demander(0)
        end
    end
end

M.PagesExtra = M.PagesExtra or {}
local def = { id = "armurier", titre = "Vendeur d'armes", icone = "target", acces = A.ACCES_STAFF, construire = page }
local present = false
for i, p in ipairs(M.PagesExtra) do if p.id == def.id then M.PagesExtra[i] = def present = true end end
if not present then M.PagesExtra[#M.PagesExtra + 1] = def end

---------------------------------------------------------------- 1.1.4 : repères à travers les murs (fondateur)
-- Activés depuis la page F6 ; restent affichés panneau fermé. État relu toutes les 5 s pendant l'affichage.
local VERT, GRIS, OR = Color(90, 220, 130), Color(200, 205, 215), Color(255, 200, 90)
local relu = 0
hook.Add("HUDPaint", "LPArm.Reperes", function()
    if not A.Reperes then return end
    if not etat.fondateur then
        if RealTime() > relu then relu = RealTime() + 5 demander(0) end
        return
    end
    if RealTime() > relu then relu = RealTime() + 5 demander(0) end
    local moi = LocalPlayer()
    if not IsValid(moi) then return end
    local function repere(pos, titre, sous, col)
        local ec = (pos + Vector(0, 0, 70)):ToScreen()
        if not ec.visible then return end
        local x, y = math.floor(ec.x), math.floor(ec.y)
        draw.RoundedBox(4, x - 4, y - 4, 8, 8, col)
        draw.SimpleTextOutlined(titre, "DermaDefaultBold", x, y - 8, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
        draw.SimpleTextOutlined(sous, "DermaDefault", x, y + 8, GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
    end
    for _, pt in ipairs(etat.points) do
        if pt.pos then
            local ici = etat.actif and etat.zone == (pt.nom ~= "" and pt.nom or ("point n° " .. pt.id))
            if not ici then
                repere(pt.pos, "Point n° " .. pt.id .. (pt.nom ~= "" and (" · " .. pt.nom) or ""),
                    math.floor(moi:GetPos():Distance(pt.pos) / 52.5) .. " m", GRIS)
            end
        end
    end
    if etat.pnjPos then
        repere(etat.pnjPos, "Vendeur d'armes · en ville", math.floor(moi:GetPos():Distance(etat.pnjPos) / 52.5) .. " m"
            .. (etat.fin > 0 and ("  ·  part dans " .. mmss(etat.fin - CurTime())) or ""), VERT)
    end
    draw.SimpleTextOutlined("Repères du vendeur d'armes (F6 pour masquer)", "DermaDefault", ScrW() / 2, 8, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
end)

