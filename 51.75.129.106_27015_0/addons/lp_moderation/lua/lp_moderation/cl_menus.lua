-- oink.industries
-- lua source: addons/lp_moderation/lua/lp_moderation/cl_menus.lua
-- Menus contextuels du panneau F6 et des commandes accessibles hors panneau.
local H, M = LPHud, LPMod.Panneau
if not H or not M then return end
local S, C, P, L = H.S, H.Config.Couleurs, M.P, M.L
local noir = { 0, 4, 14 }

function M.FondMenu(x, y, w, h)
    H.Boite(x-S(4), y, w+S(8), h+S(9), S(18), noir, 65)
    H.Boite(x-S(2), y, w+S(4), h+S(5), S(16), noir, 100)
    H.BoiteBord(x, y, w, h, S(14), C.F4Fond, C.ActifBord)
end

function M.EnteteJoueur(j, x, y, w, detail)
    local ply = player.GetBySteamID64(j.sid)
    local actif = IsValid(ply)
    local etat = actif and "En ligne" or "Hors ligne"
    local couleur = actif and C.Vert or C.TexteGris
    local cx, cy = x+S(18), y+S(18)
    H.Rond(cx, cy, S(18), C.Actif)
    H.Icone("user", cx, cy, S(18), C.Texte)
    H.Rond(cx+S(13), cy+S(13), S(6), C.F4Fond)
    H.Rond(cx+S(13), cy+S(13), S(4), couleur)
    x, w = x+S(48), w-S(48)
    H.Texte(H.Couper(j.nom, P.Nom, w), P.Nom, x, y, C.Texte)
    local sousTitre = detail and actif and (etat .. " · " .. ply:Nick()) or etat .. " · " .. util.SteamIDFrom64(j.sid)
    H.Texte(H.Couper(sousTitre, P.Petit, w), P.Petit, x, y+L.Nom+S(3), C.TexteGris)
end

local Menu = {}
Menu.__index = Menu
function M.Menu(titre, icone, joueur)
    return setmetatable({ titre=titre, icone=icone or "notes", joueur=joueur, lignes={} }, Menu)
end

function Menu:AddOption(label, action, icone)
    local item = { label=label, action=action, icone=icone or "arrow" }
    self.lignes[#self.lignes+1] = item
    return item
end

function Menu:AddSubMenu(label, icone, joueur)
    local sub = M.Menu(label, icone, joueur)
    sub.parent = self
    self:AddOption(label, nil, icone or "notes").sub = sub
    return sub
end

function Menu:AddSpacer()
    self.lignes[#self.lignes+1] = { separation=true }
end

function Menu:Open()
    if IsValid(M.menuActif) then M.menuActif:Remove() end
    local voile = vgui.Create("EditablePanel")
    M.menuActif = voile
    voile:SetSize(ScrW(), ScrH())
    voile:MakePopup()
    local function fermer()
        voile:Remove()
        M.menuActif = nil
        M.echapMenu = input.IsKeyDown(KEY_ESCAPE)
    end
    voile.OnMousePressed = fermer
    local mx, my = gui.MousePos()
    local marge, pas = S(14), math.max(S(34), L.Texte+S(14))
    local carte = vgui.Create("EditablePanel", voile)
    carte.OnMousePressed = function() end
    local courant
    local function afficher(menu)
        courant = menu
        carte:Clear()
        local recherche = #menu.lignes >= 10 and not menu.joueur
        local haut = menu.joueur and S(68) or S(54)
        local debut = haut + (recherche and S(46) or S(8))
        local total, w = 0, S(306)
        for _, item in ipairs(menu.lignes) do
            total = total + (item.separation and S(11) or pas)
            if item.label then w = math.max(w, H.Largeur(item.label, P.Texte)+S(94)) end
        end
        w = math.min(w, S(460), ScrW()-2*marge)
        local h = debut + math.min(math.max(total, pas), pas*10, ScrH()-2*marge-debut-S(8)) + S(8)
        carte:SetSize(w, h)
        local x = math.Clamp(mx+S(6), marge, ScrW()-w-marge)
        local y = math.Clamp(my-S(12), marge, ScrH()-h-marge)
        carte:SetPos(x, y)
        voile.Paint = function() M.FondMenu(x, y, w, h) end
        carte.Paint = function()
            local gauche = menu.parent and S(46) or marge
            if menu.joueur then
                M.EnteteJoueur(menu.joueur, gauche, S(15), w-gauche-S(44))
            else
                H.Icone(menu.icone, gauche+S(10), haut/2, S(18), C.Armure)
                H.Texte(H.Couper(menu.titre, P.Nom, w-gauche-S(74)), P.Nom, gauche+S(28), (haut-L.Nom)/2, C.Texte)
            end
            H.Rect(marge, haut, w-2*marge, 1, C.F4Ligne)
        end
        local function controle(px, icone, action)
            local b = M.Bouton(carte)
            b:SetSize(S(30), S(30))
            b:SetPos(px, (haut-S(30))/2)
            b.Paint = function(self, bw, bh)
                if self:IsHovered() then H.Boite(0, 0, bw, bh, S(8), C.Actif) end
                H.Icone(icone, bw/2, bh/2, S(15), C.Texte)
            end
            b.DoClick = action
        end
        controle(w-S(39), "cross", fermer)
        if menu.parent then controle(S(9), "left", function() afficher(menu.parent) end) end

        local liste = vgui.Create("DScrollPanel", carte)
        liste:SetPos(S(8), debut)
        liste:SetSize(w-S(16), h-debut-S(8))
        M.Defilement(liste)
        local function remplir(q)
            liste:Clear()
            liste:GetVBar():SetScroll(0)
            q = string.lower(string.Trim(q))
            local dy, largeur = 0, liste:GetWide() - (total > liste:GetTall() and S(10) or 0)
            for _, item in ipairs(menu.lignes) do
                if item.separation then
                    if q == "" then
                        local trait = vgui.Create("DPanel", liste)
                        trait:SetPos(S(8), dy)
                        trait:SetSize(largeur-S(16), S(11))
                        trait.Paint = function(_, bw, bh) H.Rect(0, bh/2, bw, 1, C.F4Ligne) end
                        dy = dy+S(11)
                    end
                elseif string.find(string.lower(item.label), q, 1, true) then
                    local b = M.Bouton(liste)
                    b:SetPos(0, dy)
                    b:SetSize(largeur, pas)
                    local actif = item.sub or item.action
                    local label = H.Couper(item.label, P.Texte, largeur-S(66))
                    b.Paint = function(self, bw, bh)
                        local survol = actif and self:IsHovered()
                        if survol then H.Boite(0, 1, bw, bh-2, S(9), C.Survol) end
                        H.Icone(item.icone, S(20), bh/2, S(15), survol and C.Armure or C.TexteDoux)
                        H.Texte(label, P.Texte, S(38), (bh-L.Texte)/2, actif and C.Texte or C.TexteGris)
                        if item.sub then H.Icone("right", bw-S(16), bh/2, S(14), C.TexteGris) end
                    end
                    if not actif then b:SetCursor("arrow") end
                    b.DoClick = function()
                        if item.sub then return afficher(item.sub) end
                        if item.action then fermer() item.action() end
                    end
                    dy = dy+pas
                end
            end
            liste.Paint = function(_, bw)
                if dy == 0 then H.Texte("Aucun résultat", P.Petit, bw/2, (pas-L.Petit)/2, C.TexteGris, 255, 1) end
            end
        end
        if recherche then
            local champ = M.ChampTexte(carte, w-2*marge, S(32), "Rechercher…", remplir)
            champ:SetPos(marge, haut+S(8))
            champ.saisie:RequestFocus()
        end
        remplir("")
    end
    voile.Retour = function()
        if courant.parent then afficher(courant.parent) else fermer() end
    end
    voile.Think = function()
        if not IsValid(M.fond) and input.IsKeyDown(KEY_ESCAPE) then
            gui.HideGameUI()
            if not voile.echap then voile.Retour() end
            voile.echap = true
        else
            voile.echap = false
        end
    end
    afficher(self)
    voile:SetAlpha(0)
    voile:AlphaTo(255, 0.1, 0)
end

