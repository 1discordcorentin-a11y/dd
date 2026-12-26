-- oink.industries
-- lua source: addons/lbdh_menu_c/lua/lbdh_menu_c/cl_menu.lua
--[[ Menu C : montage dans g_ContextMenu (Sandbox), placement, voile, commandes.
     Nos panneaux sont des enfants directs de g_ContextMenu, placés en absolu : ils s'affichent et
     disparaissent avec C, et meurent avec lui (spawnmenu_reload). Aucun panneau plein écran.

     Refait le 10/11 avec les composants de LimuleLib v3 :
       - la barre des tuiles, le volet « Réglages » et le panneau du bas sont des LimuleUISurface (cadre bordé de
         la lib ; dans le panneau du bas, c'est elle qui tire le trait entre la carte du joueur et les actions) ;
       - la zone qui défile est un LimuleUIScroll ;
       - les actions rapides sont des LimuleUIButton rangés par un LimuleUIGrid.
     Les tuiles, les lignes, les liens et la bascule des modes sont dans cl_vgui.lua. ]]

local M = LBDH_MenuC

local function S(v) return Limule.UI.S(v) end

M.sig = M.sig or {}

local ACTION_H, LIGNE_H, ECART = 38, 36, 6 -- px à 1080p

--[[ Création / destruction ]]

local function Retirer()
    local P = M.P
    M.P = nil
    M.sig = {}
    M.volet = false
    if not P then return end
    -- les tuiles sont dans la barre, les ronds dans la colonne : ils partent avec elles
    for _, k in ipairs({ "barre", "liens", "volet", "bulle", "panneau" }) do
        if IsValid(P[k]) then P[k]:Remove() end
    end
end

--[[ Volet « Réglages » (sous sa tuile) ]]

function M.VoletOuvert() return M.volet == true end
function M.BasculerVolet()
    M.volet = not M.volet
    -- son d'un volet qui s'ouvre ou se ferme (à la place du clic de la tuile, coupé dans cl_vgui.lua)
    M.Son(M.volet and "dropdown_open" or "dropdown_close")
    local P = M.P
    if P and IsValid(P.volet) then
        P.volet:SetVisible(M.volet)
        if M.volet and M.EntreeVolet then M.EntreeVolet(P.volet) end
    end
    if IsValid(g_ContextMenu) then g_ContextMenu:InvalidateLayout(true) end
end

--[[ Bulle de survol : à gauche des liens (colonne de droite), au-dessus des actions (en bas) ]]

function M.MontrerBulle(pnl, titre, sous)
    local P = M.P
    if not P or not IsValid(P.bulle) or not IsValid(pnl) or not isstring(titre) then return end
    local b = P.bulle
    b:Setup(titre, sous)
    local cm = g_ContextMenu
    local W = IsValid(cm) and cm:GetWide() or ScrW()
    local H = IsValid(cm) and cm:GetTall() or ScrH()
    local x, y = pnl:LocalToScreen(0, 0)
    if IsValid(cm) then x, y = cm:ScreenToLocal(x, y) end
    local bx, by
    if x > W * 2 / 3 then
        bx = x - b:GetWide() - S(10)
        by = math.Round(y + pnl:GetTall() / 2 - b:GetTall() / 2)
    else
        bx = math.Round(x + pnl:GetWide() / 2 - b:GetWide() / 2)
        by = y < H / 2 and (y + pnl:GetTall() + S(8)) or (y - b:GetTall() - S(8))
    end
    bx = math.Clamp(bx, S(8), math.max(S(8), W - S(8) - b:GetWide()))
    by = math.Clamp(by, S(8), math.max(S(8), H - S(8) - b:GetTall()))
    b:SetPos(bx, by)
    b.pour = pnl
    b:SetVisible(true)
    b:MoveToFront()
end
function M.CacherBulle(pnl)
    local P = M.P
    if P and IsValid(P.bulle) and P.bulle.pour == pnl then P.bulle:SetVisible(false) end
end

--[[ Entrée à l'ouverture (UI.Play / UI.Progress de la lib) : chaque bloc glisse de quelques px et apparaît,
     les tuiles et les ronds en cascade. Placer donne la place finale (Poser) ; le Think du panneau y ajoute
     le décalage qui reste tant que l'animation joue. ]]

local function Animer(s)
    local UI = Limule.UI
    local e = s._entree
    if not e then return end
    local t = UI.Progress(s, "entree", e.ease)
    local x, y = (s._bx or 0) + e.dx * (1 - t), (s._by or 0) + e.dy * (1 - t)
    s:SetPos(math.Round(x), math.Round(y))
    s:SetAlpha(math.Clamp(255 * UI.Progress(s, "entree", UI.Ease.out) * 1.15, 0, 255))
    if not UI.Playing(s, "entree") and RealTime() > (e.fin or 0) then
        s._entree = nil
        s:SetPos(s._bx or 0, s._by or 0)
        s:SetAlpha(255)
    end
end

-- Place finale d'un panneau animé.
local function Poser(p, x, y)
    p._bx, p._by = x, y
    if p._entree then Animer(p) else p:SetPos(x, y) end
end

-- Lance l'entrée : décalage (dx, dy) en px 1080p, retard et durée en secondes.
local function Entree(p, dx, dy, retard, duree, ease)
    if not IsValid(p) then return end
    local UI = Limule.UI
    duree = duree or UI.Motion.slow
    p._entree = { dx = S(dx), dy = S(dy), ease = ease or UI.Ease.out, fin = RealTime() + (retard or 0) + duree }
    UI.Play(p, "entree", duree, retard)
    if not p._thinkEntree then
        local avant = p.Think
        p.Think = function(s, ...)
            if s._entree then Animer(s) end
            if avant then return avant(s, ...) end
        end
        p._thinkEntree = true
    end
    Animer(p)
end

-- Volet « Réglages » : court glissé vers le bas.
function M.EntreeVolet(v) Entree(v, 0, -8, 0, Limule.UI.Motion.base) end

function M.JouerEntree()
    local P = M.P
    if not P then return end
    local UI = Limule.UI
    local ease = UI.Ease.back
    Entree(P.barre, 0, -12, 0, UI.Motion.slow)
    -- les tuiles glissent dans la marge de leur cadre (6 px) : rien n'est coupé
    for i, t in ipairs(P.tuiles) do Entree(t, 0, -6, 0.04 + (i - 1) * 0.03, UI.Motion.slow, ease) end
    Entree(P.liens, 18, 0, 0.05, UI.Motion.slow)
    for i, r in ipairs(P.ronds or {}) do Entree(r, 10, 0, 0.08 + (i - 1) * 0.025, UI.Motion.slow, ease) end
    Entree(P.panneau, 0, 18, 0.06, UI.Motion.slow)
end

-- Placement (appelé par le PerformLayout de g_ContextMenu).
function M.Placer(cm, W, H)
    local P = M.P
    if not P or not IsValid(P.panneau) then return end
    local cfg = M.Config
    local m = S(cfg.Marge)
    local tw, th, tg = S(cfg.Tuile.w), S(cfg.Tuile.h), S(cfg.Tuile.gap)
    local pad = S(cfg.Bord or 6)

    -- Colonne de liens : une gélule (bord droit, centrée en hauteur), un filet entre deux groupes.
    local ronds = P.ronds or {}
    local nL = #ronds
    local r, rg = S(cfg.Rond), S(cfg.EcartRonds)
    local sepH = S(13)
    local y = pad
    P.sepsLiens = {}
    for i, b in ipairs(ronds) do
        if IsValid(b) then
            local prec = ronds[i - 1]
            if IsValid(prec) and prec.def and b.def and prec.def.groupe ~= b.def.groupe then
                P.sepsLiens[#P.sepsLiens + 1] = y - rg + math.floor((sepH + rg) / 2)
                y = y + sepH
            end
            b:SetSize(r, r)
            Poser(b, pad, y)
            y = y + r + rg
        end
    end
    local lw = nL > 0 and (r + pad * 2) or 0
    local lh = nL > 0 and (y - rg + pad) or 0
    P.liens:SetVisible(nL > 0)
    P.liens:SetSize(math.max(lw, 1), math.max(lh, 1))
    Poser(P.liens, W - m - lw, math.max(m, math.Round(H / 2 - lh / 2)))

    local limite = W - m - lw - S(16)

    -- Tuiles : un cadre (LimuleUISurface), une rangée dedans ; retour à la ligne seulement si l'écran est trop
    -- étroit. Les tuiles sont placées dans la rangée, à « pad » du cadre.
    local n = #P.tuiles
    local cols = math.max(1, math.min(math.max(n, 1), math.floor((limite - m - pad * 2 + tg) / (tw + tg))))
    local droite, basR = pad, pad
    for i, b in ipairs(P.tuiles) do
        if IsValid(b) then
            local c, rr = (i - 1) % cols, math.floor((i - 1) / cols)
            b:SetSize(tw, th)
            Poser(b, pad + c * (tw + tg), pad + rr * (th + tg))
            droite = math.max(droite, pad + c * (tw + tg) + tw)
            basR = math.max(basR, pad + rr * (th + tg) + th)
        end
    end
    local bas = m
    if IsValid(P.barre) then
        local bw, bh = droite + pad, basR + pad
        P.barre:SetVisible(n > 0)
        if IsValid(P.rangee) then P.rangee:SetTall(bh) end -- le cadre prend la hauteur de sa rangée
        P.barre:SetSize(math.max(bw, 1), math.max(bh, 1))
        Poser(P.barre, m, m)
        if n > 0 then bas = m + bh end
    end

    -- Volet « Réglages » sous sa tuile (sa hauteur vient de ses lignes : LimuleUISurface)
    if IsValid(P.volet) then
        local t = P.tuileVolet
        local vw = S(cfg.LargeurVolet)
        local vx = IsValid(t) and (m + (t._bx or 0)) or m
        local vy = bas + S(8)
        P.volet:SetSize(vw, math.max(P.voletH or 0, 1))
        Poser(P.volet, math.min(vx, W - m - vw), vy)
        P.volet:SetVisible(M.volet == true and (P.voletH or 0) > 0)
        if P.volet:IsVisible() then P.volet:MoveToFront() end
    end

    -- Panneau du bas : carte du joueur, puis les actions et le staff dans la zone qui défile. La zone prend la
    -- hauteur de son contenu, bornée par la place libre sous la barre ; le cadre prend celle de ses deux enfants.
    local panW = S(cfg.LargeurPanneau)
    local carteH = S(M.HauteurCarte or 88)
    local contenu = P.contenuH or 0
    local panH = carteH
    if IsValid(P.scroll) then
        P.scroll:SetVisible(contenu > 0)
        if contenu > 0 then
            local marges = pad * 2
            local dispo = H - bas - S(24) - m - carteH - marges
            local zone = math.min(contenu, math.max(dispo, S(ACTION_H)))
            P.scroll:SetTall(zone)
            panH = carteH + marges + zone
        end
    end
    P.panneau:SetSize(panW, panH)
    Poser(P.panneau, m, H - m - panH)
end

-- PerformLayout de g_ContextMenu (surcharge d'instance) : celui de Sandbox, puis le nôtre.
local function LayoutC(s, w, h)
    local base = vgui.GetControlTable("ContextMenu")
    if base and base.PerformLayout then base.PerformLayout(s, w, h) end
    if not M.P or not M.Actif() then return end
    w, h = s:GetWide(), s:GetTall()
    if w <= 0 or h <= 0 then w, h = ScrW(), ScrH() end
    M.Placer(s, w, h)
    -- Panneau d'outil (à droite) : décalé à gauche de la colonne de liens.
    local cv, P = s.Canvas, M.P
    if IsValid(cv) and cv:IsVisible() and IsValid(P.liens) and P.liens:IsVisible() then
        local bord = P.liens:GetX() - S(12)
        if cv:GetX() + cv:GetWide() > bord then cv:SetPos(bord - cv:GetWide(), cv:GetY()) end
    end
end

function M.Construire(cm)
    Retirer()
    local P = { tuiles = {}, ronds = {} }
    M.P = P
    local pad = S(M.Config.Bord or 6)

    -- Barre des tuiles : cadre de la lib, et une rangée qui porte les tuiles.
    P.barre = cm:Add("LimuleUISurface")
    P.rangee = P.barre:Add("LBDH_MenuC_Rangee")
    P.rangee:Dock(TOP)

    P.liens = cm:Add("LBDH_MenuC_Colonne")

    -- Volet « Réglages » : cadre de la lib, lignes empilées (sans trait entre elles : noSeparator).
    P.volet = cm:Add("LimuleUISurface")
    P.volet:DockPadding(pad, pad, pad, pad)
    P.volet:SetVisible(false)

    -- Panneau du bas : cadre de la lib ; il tire lui-même le trait entre la carte et la zone des actions.
    P.panneau = cm:Add("LimuleUISurface")
    P.carte = P.panneau:Add("LBDH_MenuC_Carte")
    P.carte:Dock(TOP)
    P.carte:SetTall(S(M.HauteurCarte or 88))
    P.scroll = P.panneau:Add("LimuleUIScroll")
    P.scroll:Dock(TOP)
    P.scroll:DockMargin(pad, pad, pad, pad)
    P.scroll:SetVisible(false)

    P.bulle = cm:Add("LBDH_MenuC_Bulle")
    P.bulle:SetVisible(false)

    cm._lbdhMC = true
    cm.PerformLayout = LayoutC
end

local function Signature(liste)
    local t = {}
    for i, v in ipairs(liste) do t[i] = v.sep and "-" or tostring(v.id) end
    return table.concat(t, ",")
end

-- Le menu est refait au tick suivant : un bouton ne se supprime pas lui-même pendant son clic.
local function RafraichirBientot()
    timer.Simple(0, function()
        if not M.P or not IsValid(g_ContextMenu) then return end
        local ok, err = pcall(M.Rafraichir, g_ContextMenu)
        if not ok then ErrorNoHalt("[Menu C] " .. tostring(err) .. "\n") end
    end)
end

-- Données relues à chaque ouverture ; les panneaux ne sont refaits que si la liste a changé.
function M.Rafraichir(cm)
    local P = M.P
    if not P then return end

    -- Tuiles et volet « Réglages »
    local serveur, reglages = M.Tuiles()
    local sigT = Signature(serveur) .. "|" .. Signature(reglages)
    if sigT ~= M.sig.tuiles then
        for _, p in ipairs(P.tuiles) do if IsValid(p) then p:Remove() end end
        P.tuiles, P.tuileVolet = {}, nil
        for _, def in ipairs(serveur) do
            local b = P.rangee:Add("LBDH_MenuC_Tuile")
            b:Setup(def)
            P.tuiles[#P.tuiles + 1] = b
            if def.volet then P.tuileVolet = b end
        end
        P.volet:Clear()
        local hh = 0
        for _, def in ipairs(reglages) do
            local action = def.action
            local l = P.volet:Add("LBDH_MenuC_Ligne")
            l:Setup({ id = def.id, ico = def.ico, label = def.label, Func = function()
                M.volet = false
                if M.P and IsValid(M.P.volet) then M.P.volet:SetVisible(false) end
                M.Appeler(action)
            end })
            l:Dock(TOP)
            l:SetTall(S(LIGNE_H))
            l.noSeparator = true
            hh = hh + S(LIGNE_H)
        end
        P.voletH = hh > 0 and (hh + S(M.Config.Bord or 6) * 2) or 0
        M.sig.tuiles = sigT
    end

    -- Liens
    local liens = M.Liens()
    local sigL = Signature(liens)
    if sigL ~= M.sig.liens then
        P.liens:Clear()
        P.ronds = {}
        for _, l in ipairs(liens) do
            local b = P.liens:Add("LBDH_MenuC_Rond")
            b:Setup(l)
            P.ronds[#P.ronds + 1] = b
        end
        M.sig.liens = sigL
    end

    -- Panneau du bas : actions rapides, puis « Outils staff » replié
    local staff = M.Staff()
    local actions = M.Actions()
    local ouvert = M.staffOuvert == true
    local sigP = Signature(actions) .. "|" .. (staff and ("S" .. (ouvert and "o" or "f") .. (staff.admin and "a" or "")
        .. (staff.rp and "r" or "") .. Signature(staff.lignes)) or "")
    if sigP ~= M.sig.panneau then
        P.scroll:Clear()
        local total = 0
        local function Item(cls, h)
            local p = P.scroll:Add(cls)
            p:Dock(TOP)
            p:SetTall(h)
            total = total + h
            return p
        end
        if #actions > 0 then
            -- grille de la lib, deux colonnes ; son écart (16 px par défaut) est ramené à celui du menu
            local rangs = math.ceil(#actions / 2)
            local prevu = rangs * S(ACTION_H) + (rangs - 1) * S(ECART)
            local g = Item("LimuleUIGrid", prevu)
            g.gap = S(ECART) -- champ de la grille (elle n'a pas de SetGap) : voir la hauteur relue plus bas
            g:SetColumns(2)
            for _, a in ipairs(actions) do
                local b = g:Add("LimuleUIButton")
                b:SetVariant("secondary")
                b:SetIcon(a.ico or "dot")
                b:SetLabel(a.label or "")
                b:SetTall(S(ACTION_H))
                b.DoClick = function() M.Appeler(a.Func) end
                -- survol : même son que les tuiles, les lignes et les liens ; bulle si l'action a une aide
                b.OnCursorEntered = function(s)
                    M.Son("hover")
                    if a.aide then M.MontrerBulle(s, a.label, a.aide) end
                end
                if a.aide then b.OnCursorExited = function(s) M.CacherBulle(s) end end
            end
            --[[ La grille fixe elle-même sa hauteur à sa mise en page : le total reprend la sienne plutôt que
                 le calcul fait ici. Si la lib change son écart, la dernière rangée n'est pas rognée. ]]
            g:InvalidateLayout(true)
            total = total + (g:GetTall() - prevu)
        end
        if staff then
            if #actions > 0 then Item("LBDH_MenuC_Sep", S(13)) end
            Item("LBDH_MenuC_Ligne", S(LIGNE_H)):Setup({ id = "staff", ico = "shield-star", label = "Outils staff",
                sansSon = true,
                chevron = function() return M.staffOuvert == true end,
                Func = function()
                    M.staffOuvert = not M.staffOuvert
                    M.Son(M.staffOuvert and "expand" or "collapse")
                    RafraichirBientot()
                end })
            if ouvert then
                if staff.admin or staff.rp then Item("LBDH_MenuC_Modes", S(44)):Setup(staff) end
                for _, l in ipairs(staff.lignes) do Item("LBDH_MenuC_Ligne", S(LIGNE_H)):Setup(l) end
            end
        end
        P.contenuH = total
        M.sig.panneau = sigP
    elseif staff then
        -- même liste : on garde les panneaux, la bascule relit l'état elle-même
        for _, p in ipairs(P.scroll:GetCanvas():GetChildren()) do
            if p.Setup and p.staff then p.staff = staff end
        end
    end

    -- Carte du joueur (une erreur ici ne doit pas empêcher le placement plus bas)
    local okC, errC = pcall(function() P.carte:Maj(M.DonneesJoueur()) end)
    if not okC then ErrorNoHalt("[Menu C] carte : " .. tostring(errC) .. "\n") end

    cm:InvalidateLayout(true)
    if IsValid(P.scroll) then P.scroll:InvalidateLayout(true) end
end

function M.Demonter(cm)
    Retirer()
    M.Ouvert = false
    if not IsValid(cm) then return end
    cm._lbdhMC = nil
    cm.PerformLayout = nil
    if IsValid(cm.DesktopWidgets) then cm.DesktopWidgets:SetVisible(true) end
    if cm:IsVisible() and menubar and IsValid(menubar.Control) and menubar.Control:GetParent() == cm then
        menubar.Control:SetVisible(true)
    end
    cm:InvalidateLayout()
end

-- Bureau de Sandbox et barre de menus : cachés (pas supprimés).
local function MasquerBureau(cm)
    if IsValid(cm.DesktopWidgets) then cm.DesktopWidgets:SetVisible(false) end
    if menubar and IsValid(menubar.Control) and menubar.Control:GetParent() == cm then menubar.Control:SetVisible(false) end
end

--[[ Ouverture de C (après Open() et menubar.ParentTo, même image) ]]
function M.SurOuverture()
    local cm = g_ContextMenu
    if not IsValid(cm) then return end
    if not M.Actif() then
        if cm._lbdhMC then M.Demonter(cm) end
        return
    end
    if not cm._lbdhMC or not M.P or not IsValid(M.P.panneau) then M.Construire(cm) end
    MasquerBureau(cm)
    local ok, err = pcall(M.Rafraichir, cm)
    if not ok then
        ErrorNoHalt("[Menu C] " .. tostring(err) .. "\n")
        -- placer quand même ce qui a été construit (sinon les panneaux restent en 0,0)
        pcall(cm.InvalidateLayout, cm, true)
    end
    M.Ouvert = true
    if ok then pcall(M.JouerEntree) end
end

hook.Add("ContextMenuOpened", "LBDH_MenuC", function() M.SurOuverture() end)
hook.Add("ContextMenuClosed", "LBDH_MenuC", function()
    M.Ouvert = false
    M.volet = false
    local P = M.P
    if P and IsValid(P.volet) then P.volet:SetVisible(false) end
    if P and IsValid(P.bulle) then P.bulle:SetVisible(false) end
end)
-- Panneau d'outil que Sandbox affiche dans C (celui choisi dans le menu Q) : jamais (demande du 11/11),
-- les réglages de l'outil restent dans le menu Q. Sandbox ne reparente alors pas le panneau.
hook.Add("ContextMenuShowTool", "LBDH_MenuC", function()
    if M.Actif() then return false end
end)
hook.Add("ContextMenuCreated", "LBDH_MenuC", function(cm)
    -- nouveau g_ContextMenu : nos panneaux sont morts avec l'ancien, on refera tout à l'ouverture
    M.P, M.sig = nil, {}
end)

-- Voile léger sous le HUD (les boutons staff 2D, dessinés en HUDPaint, restent nets) : la couleur du thème.
hook.Add("HUDPaintBackground", "LBDH_MenuC_Voile", function()
    if not M.Ouvert then return end
    local cm = g_ContextMenu
    if not IsValid(cm) or not cm:IsVisible() then M.Ouvert = false return end
    local UI = M.UI()
    if not UI then return end
    surface.SetDrawColor(UI.Alpha(UI.Colors.Veil, 56))
    surface.DrawRect(0, 0, ScrW(), ScrH())
end)

-- Échelle, taille d'écran, réglage du joueur : tout est refait.
local function Reconstruire()
    local cm = g_ContextMenu
    if not IsValid(cm) or not cm._lbdhMC then return end
    Retirer()
    cm._lbdhMC = nil
    if cm:IsVisible() then M.SurOuverture() end
end
hook.Add("Limule.UI.ScaleChanged", "LBDH_MenuC", Reconstruire)
hook.Add("OnScreenSizeChanged", "LBDH_MenuC", function() timer.Simple(0, Reconstruire) end)

cvars.AddChangeCallback("lbdh_menuc", function(_, _, nouveau)
    local cm = g_ContextMenu
    if not IsValid(cm) then return end
    if tonumber(nouveau) == 0 then
        M.Demonter(cm)
    elseif cm:IsVisible() then
        M.SurOuverture()
    end
end, "LBDH_MenuC")

--[[ Commandes de vérification ]]

concommand.Add("lbdh_menuc_test", function()
    local cm = g_ContextMenu
    if not IsValid(cm) then print("[Menu C] g_ContextMenu absent.") return end
    if cm:IsVisible() then
        cm:SetHangOpen(false)
        cm:Close()
        hook.Run("ContextMenuClosed")
        return
    end
    if not M.Actif() then print("[Menu C] LimuleLib v3 absente ou lbdh_menuc 0 : menu C d'origine.") end
    cm:Open()
    if menubar and menubar.ParentTo then menubar.ParentTo(cm) end
    hook.Run("ContextMenuOpened")
    cm:SetHangOpen(true)   -- reste ouvert sans tenir C ; relancer la commande pour fermer
end, nil, "Ouvre (ou ferme) l'aperçu du menu C sans tenir C.")

concommand.Add("lbdh_menuc_reload", function()
    local cm = g_ContextMenu
    if IsValid(cm) and cm._lbdhMC then M.Demonter(cm) end
    for _, f in ipairs(LBDH_MenuC.Fichiers or {}) do include(f) end
    local cm2 = g_ContextMenu
    if IsValid(cm2) and cm2:IsVisible() then LBDH_MenuC.SurOuverture() end
    print("[Menu C] rechargé.")
end, nil, "Recharge le menu C v3.")

-- Rechargement à chaud de ce fichier : panneaux refaits.
if IsValid(g_ContextMenu) and g_ContextMenu._lbdhMC then
    M.Demonter(g_ContextMenu)
    if g_ContextMenu:IsVisible() then M.SurOuverture() end
end

