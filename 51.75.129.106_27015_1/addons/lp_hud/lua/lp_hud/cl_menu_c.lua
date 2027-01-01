-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_menu_c.lua
--[[-------------------------------------------------------------------------
    LP HUD : menu C (client)
    Maintenir C : panneau sombre à droite (joueur, entrées, 3e personne).
    Autres addons : hook.Add("LPHud_MenuC", id, function(items) items[#items + 1] = {
      label = "…" ou function, icone = "…", fn = function() end,
      visible = function() return bool end, interrupteur = function() return bool end } end)
    Ajouter staff = true aux entrées de modération pour les isoler dans l’onglet Staff.
    Touches 1 à 9 dans la liste joueur : activent l'entrée sans changer d'arme.
    « Appeler un admin » ouvre une petite fenêtre de saisie (validée par le serveur).
---------------------------------------------------------------------------]]

local H   = LPHud
local cfg = H.Config
local C   = cfg.Couleurs
local S   = H.S
local floor, max, min = math.floor, math.max, math.min

H.MenuC = H.MenuC or {}
local M = H.MenuC

local P, L = {}, {}
local function polices()
    P.Logo   = H.Police("McLogo", 800, 13)
    P.Petit  = H.Police("McPetit", 600, 12)
    P.Nom    = H.Police("McNom", 700, 14)
    P.Ligne  = H.Police("McLigne", 600, 13)
    P.Touche = H.Police("McTouche", 700, 11)
    P.Titre  = H.Police("McTitre", 800, 18)
    P.Corps  = H.Police("McCorps", 500, 12)
    P.Bouton = H.Police("McBouton", 800, 13)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPHud.MenuC", polices)

local function nonConfigure(it) H.Notifier(tostring(it.label) .. " : option pas encore configurée.", 0, 3) end

---------------------------------------------------------------- fenêtre « Appeler un admin »
function M.AppelAdmin()
    if IsValid(M.appel) then return end
    local ac = cfg.MenuC.AppelAdmin
    local w, h = S(420), S(250)
    local fond = vgui.Create("EditablePanel")
    fond:SetSize(ScrW(), ScrH())
    fond:MakePopup()
    fond.Paint = function(_, pw, ph) surface.SetDrawColor(6, 7, 9, 170) surface.DrawRect(0, 0, pw, ph) end
    fond.OnMousePressed = function() fond:Remove() end
    M.appel = fond

    local f = vgui.Create("EditablePanel", fond)
    f:SetSize(w, h)
    f:Center()
    f.OnMousePressed = function() end
    f.Paint = function(_, pw, ph)
        H.BoiteBord(0, 0, pw, ph, S(16), C.F4Fond, C.F4Bord)
        H.Texte("Appeler un admin", P.Titre, S(22), S(20), C.Texte)
        H.Texte("Explique ce qui se passe et où tu te trouves.", P.Corps, S(22), S(20) + L.Titre + S(6), C.TexteGris)
    end
    local zoneY = S(20) + L.Titre + S(6) + L.Corps + S(16)
    local champ = vgui.Create("DPanel", f)
    champ:SetPos(S(22), zoneY)
    champ:SetSize(w - S(44), S(84))
    local saisie = vgui.Create("DTextEntry", champ)
    saisie:SetPos(S(12), S(8))
    saisie:SetSize(w - S(44) - S(24), S(84) - S(22) - L.Touche)
    saisie:SetMultiline(true)
    saisie:SetFont(P.Corps)
    saisie:SetDrawLanguageID(false)
    local cT, cS = Color(C.Texte[1], C.Texte[2], C.Texte[3]), Color(49, 67, 97)
    saisie.Paint = function(self) self:DrawTextEntryText(cT, cS, cT) end
    saisie:RequestFocus()
    champ.Paint = function(_, pw, ph)
        local n = utf8.len(string.Trim(saisie:GetValue())) or 0
        local tropLong = n > ac.MaxLongueur
        H.BoiteBord(0, 0, pw, ph, S(10), C.Champ, tropLong and C.Rouge or (saisie:HasFocus() and C.Or or C.Bord))
        local aide = n < ac.MinLongueur and (ac.MinLongueur .. " caractères minimum") or (tropLong and "Raccourcis ton message" or "")
        H.Texte(aide, P.Touche, S(12), ph - S(8) - L.Touche, tropLong and C.Rouge or C.TexteGris)
        H.Texte(n .. " / " .. ac.MaxLongueur, P.Touche, pw - S(10), ph - S(8) - L.Touche, tropLong and C.Rouge or C.TexteGris, 255, 2)
    end

    local by = h - S(22) - S(40)
    local bw = (w - S(44) - S(10)) / 2
    local function bouton(x, label, principal, action)
        local b = vgui.Create("DButton", f)
        b:SetText("")
        b:SetPos(x, by)
        b:SetSize(bw, S(40))
        b.Paint = function(self, pw, ph)
            if principal then H.Boite(0, 0, pw, ph, ph / 2, self:IsHovered() and C.Ivoire or C.Or)
            else H.Boite(0, 0, pw, ph, ph / 2, self:IsHovered() and C.Actif or C.Champ) end
            H.Texte(label, P.Bouton, pw / 2, (ph - L.Bouton) / 2, principal and C.BoutonTexte or C.Texte, 255, 1)
        end
        b.DoClick = action
    end
    bouton(S(22), "Annuler", false, function() fond:Remove() end)
    bouton(S(22) + bw + S(10), "Envoyer", true, function()
        local msg = string.Trim(saisie:GetValue() or "")
        local n = utf8.len(msg) or 0
        if n < ac.MinLongueur then H.Notifier("Message trop court : décris la situation en quelques mots.", 1) return end
        if n > ac.MaxLongueur then H.Notifier("Message trop long (" .. ac.MaxLongueur .. " caractères maximum).", 1) return end
        net.Start("LPHud.AppelAdmin")
            net.WriteString(msg)
        net.SendToServer()
        fond:Remove()
    end)
end

---------------------------------------------------------------- entrées
-- texte d'une entrée (peut être une fonction : libellé dynamique)
local function libelle(it) return isfunction(it.label) and tostring(it.label()) or tostring(it.label or "") end

local function activer(it)
    if LPTuto and LPTuto.etape then
        if it.tuto then it.fn() end
        return
    end
    local ply = LocalPlayer()
    if isfunction(it.fn) then it.fn() return end
    if it.action == "stopsound" then
        RunConsoleCommand("stopsound")
        H.Notifier("Sons coupés.", 4, 2.5)
    elseif it.action == "thirdperson" then
        local TP = H.TroisiemePersonne
        local allume = not TP.Active()      -- la convar ne change qu'après RunConsoleCommand : état lu avant
        if not TP.Basculer() then H.Notifier("La 3e personne est désactivée sur ce serveur.", 1)
        elseif allume and TP.Forcee and TP.Forcee(ply) then H.Notifier("Arme en main : 1re personne obligatoire. La 3e personne reviendra quand tu rangeras ton arme.", 3, 4) end
    elseif it.action == "calladmin" then
        M.Fermer()
        M.AppelAdmin()
    elseif it.action == "url" then
        if isstring(it.url) and it.url ~= "" then
            local u = it.url
            if not string.find(u, "^https?://") then u = "https://" .. u end
            gui.OpenURL(u)
        else nonConfigure(it) end
    elseif it.action == "command" then
        if isstring(it.command) and it.command ~= "" then M.Fermer() ply:ConCommand(it.command) else nonConfigure(it) end
    elseif it.action == "chat" then
        if isstring(it.text) and it.text ~= "" then M.Fermer() RunConsoleCommand("say", it.text) else nonConfigure(it) end
    end
end
M.Activer = activer

---------------------------------------------------------------- panneau
function M.EstOuvert() return IsValid(M.panneau) end

function M.Fermer()
    if IsValid(M.panneau) then M.panneau:Remove() end
    M.panneau = nil
end

function M.Ouvrir()
    if LPTuto and LPTuto.etape and LPTuto.etape ~= 6 then return end
    if IsValid(M.panneau) then return end
    local ply = LocalPlayer()
    -- entrées : configuration + entrées ajoutées par d'autres addons (hook LPHud_MenuC),
    -- filtrées par it.visible() si présent
    local items = {}
    for _, it in ipairs(cfg.MenuC.Items or {}) do items[#items + 1] = it end
    hook.Run("LPHud_MenuC", items)
    if LPTuto and LPTuto.etape == 6 then
        -- Les menus réservés à d’autres métiers ne servent pas à cet exercice.
        for i = #items, 1, -1 do
            local it = items[i]
            if not (it.tuto or it.action == "calladmin" or it.action == "thirdperson" or
                it.action == "stopsound" or it.action == "url" or it.label == "Changer de vêtements") then
                table.remove(items,i)
            end
        end
    end
    for i = #items, 1, -1 do
        local it = items[i]
        if isfunction(it.visible) and not it.visible() then table.remove(items, i) end
    end
    local rp, staff = H.SeparerActions(items)
    M.items = rp
    local w = S(320)
    local pad = S(16)
    local hLigne, gap = S(34), S(2)
    local enteteH = S(14) + L.Logo + S(10)
    local joueurH = S(54)
    local listeY = enteteH + joueurH + S(8)
    local ongletsY = listeY
    if #staff > 0 then listeY = listeY + S(38) end
    local piedH = S(10) + L.Petit + S(12)
    -- Garder des lignes entières et laisser la carte du joueur hors du défilement.
    local pas = hLigne + gap
    local place = floor(ScrH() * 0.60) - listeY - piedH
    local lignes = min(max(#rp, #staff), 12, max(1, floor((place + gap) / pas)))
    local listeH = max(0, lignes * pas - gap)
    local defile = #rp > lignes
    local aide = "Maintiens " .. string.upper(input.LookupBinding("+menu_context") or "C") ..
        (defile and "  ·  1 à 9  ·  Molette pour défiler" or "  ·  touches 1 à 9")
    local h = listeY + listeH + piedH

    local p = vgui.Create("EditablePanel")
    p:SetSize(w, h)
    p:SetPos(ScrW() - S(28) - w, floor((ScrH() - h) / 2))
    p:SetAlpha(0)
    p:AlphaTo(255, 0.12, 0)
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)          -- C reste détectée par le jeu (menu « maintenu »)
    M.panneau = p

    local av = vgui.Create("AvatarImage", p)
    av:SetSize(S(38), S(38))
    av:SetPos(pad + S(12), enteteH + (joueurH - S(38)) / 2)
    av:SetPlayer(ply, 64)
    av:SetPaintedManually(true)

    p.Paint = function(_, pw, ph)
        H.BoiteBord(0, 0, pw, ph, S(16), C.F4Fond, C.F4Bord)
        local a, b = cfg.F4.LogoA or "LIBERTY", cfg.F4.LogoB or "PARIS"
        local lw = H.Texte(a, P.Logo, pad + S(4), S(14), C.Texte)
        H.Texte(b, P.Logo, pad + S(4) + lw + H.Largeur(" ", P.Logo), S(14), C.TexteDoux)
        H.Texte("Menu", P.Petit, pw - pad - S(4), S(14) + (L.Logo - L.Petit) / 2, C.TexteDoux, 255, 2)

        -- carte du joueur
        local cy = enteteH
        H.Boite(pad, cy, pw - pad * 2, joueurH, S(12), C.Carte)
        local d = S(38)
        local ax, ay = pad + S(12), cy + (joueurH - d) / 2
        H.Masque(ax, ay, d, d, d / 2)
        av:PaintManual()
        H.FinMasque()
        local nx = ax + d + S(11)
        local mw = pw - pad - S(12) - nx
        H.Texte(H.Couper(ply:Nick(), P.Nom, mw), P.Nom, nx, cy + joueurH / 2 - L.Nom - S(1), C.Texte)
        local tc = team.GetColor(ply:Team()) or Color(255, 255, 255)
        H.Rond(nx + S(3), cy + joueurH / 2 + S(2) + L.Petit / 2, S(3), { tc.r, tc.g, tc.b })
        local job = tostring(H.DV(ply, "job", team.GetName(ply:Team())))
        H.Texte(H.Couper(job .. "  ·  " .. H.Duree(H.TempsJeu(ply)), P.Petit, mw - S(12)), P.Petit, nx + S(12), cy + joueurH / 2 + S(2), C.TexteGris)

        H.Texte(aide, P.Petit, pw / 2, ph - S(12) - L.Petit, C.TexteDoux, 255, 1)
    end

    local function creerListe(items, moderation)
        local defile = #items > lignes
        local liste = vgui.Create("DScrollPanel", p)
        liste:SetPos(pad, listeY)
        liste:SetSize(w - pad * 2, listeH)
        local barre = liste:GetVBar()
        barre:SetWide(S(8))
        barre:SetHideButtons(true)
        barre.Paint = function() end
        barre.btnGrip.Paint = H.Poignee

        for i, it in ipairs(items) do
            local b = vgui.Create("DButton", liste:GetCanvas())
            b:SetText("")
            b:SetPos(0, (i - 1) * pas)
            b:SetSize(w - pad * 2 - (defile and S(8) or 0), hLigne)
            b.Paint = function(self, bw, bh)
                local survol = self:IsHovered()
                if survol then H.Boite(0, 0, bw, bh, S(10), C.Survol) end
                local c = moderation and H.VioletStaff or survol and C.Texte or C.TexteGris
                H.Icone(it.icone or "dot", S(12) + S(8), bh / 2, S(16), c)
                H.Texte(libelle(it), P.Ligne, S(12) + S(16) + S(12), (bh - L.Ligne) / 2, survol and C.Texte or { 205, 206, 210 })
                if it.action == "thirdperson" or isfunction(it.interrupteur) then
                    -- interrupteur
                    local on
                    if isfunction(it.interrupteur) then on = it.interrupteur() == true else on = H.TroisiemePersonne.Active() end
                    self.anim = H.Lisser(self.anim or (on and 1 or 0), on and 1 or 0, 14)
                    local iw, ih = S(34), S(20)
                    local ix, iy = bw - S(12) - iw, (bh - ih) / 2
                    H.Boite(ix, iy, iw, ih, ih / 2, H.Melange(C.Champ, C.Vert, self.anim))
                    H.Rond(ix + ih / 2 + (iw - ih) * self.anim, iy + ih / 2, ih / 2 - S(3), C.Texte)
                elseif not moderation and i <= 9 then
                    local tw = S(20)
                    H.Boite(bw - S(12) - tw, (bh - tw) / 2, tw, tw, S(6), C.Champ)
                    H.Texte(tostring(i), P.Touche, bw - S(12) - tw / 2, (bh - L.Touche) / 2, C.TexteDoux, 255, 1)
                end
            end
            if it.tuto then M.boutonGuide = b end
            b.DoClick = function()
                if not liste:IsVisible() then return end
                surface.PlaySound("garrysmod/ui_click.wav")
                activer(it)
            end
        end
        return liste
    end
    local joueur = creerListe(rp, false)
    if #staff > 0 then
        local outils = creerListe(staff, true)
        outils:SetVisible(false)
        local aideRP = aide
        H.OngletsStaff(p, pad, ongletsY, w - pad * 2, P.Petit, function(actif)
            joueur:SetVisible(not actif)
            outils:SetVisible(actif)
            M.items = not actif and rp or nil
            aide = actif and "STAFF  ·  Clic uniquement" or aideRP
        end)
    end
end

hook.Add("OnContextMenuOpen", "LPHud.MenuC", function()
    M.Ouvrir()
    return true          -- remplace le menu contextuel par défaut
end)
hook.Add("OnContextMenuClose", "LPHud.MenuC", function() M.Fermer() end)

-- touches 1 à 9 : activent l'entrée au lieu de changer d'arme
hook.Add("PlayerBindPress", "LPHud.MenuC", function(_, bind, presse)
    if not M.EstOuvert() then return end
    if bind == "invnext" or bind == "invprev" then return true end
    local n = tonumber(string.match(bind, "^slot(%d)$"))
    if n then
        local it = (M.items or {})[n]
        if presse and it then activer(it) end
        return true
    end
end)

