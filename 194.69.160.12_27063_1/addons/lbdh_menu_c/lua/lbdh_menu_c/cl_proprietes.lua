-- oink.industries
-- lua source: addons/lbdh_menu_c/lua/lbdh_menu_c/cl_proprietes.lua
--[[ Menu C : clic droit sur une entité (menu Propriétés de GMod) au style v3.
     La logique de GMod reste entière (Filter, MenuOpen, toggles, radio, DoClick) : pendant l'appel d'origine,
     la globale DermaMenu est remplacée par une version qui habille chaque menu créé, puis rendue aussitôt.
     Seulement quand C est ouvert : les autres DermaMenu du serveur ne changent pas.

     Ce menu reste celui de GMod (DMenu et ses DMenuOption, que les propriétés des autres addons remplissent) : il
     ne peut pas être remplacé par des composants de la lib. Son dessin, lui, ne passe que par elle (10/11) :
     cadre UI.Box, textes UI.Font aux tailles sûres (13, 14), icônes Phosphor en 14 ou 18, couleurs lues dans
     UI.Colors au dessin. ]]

local M = LBDH_MenuC

local function S(v) return Limule.UI.S(v) end

-- Original gardé une seule fois (rechargement : pas d'enveloppe sur l'enveloppe).
lbdh_menuc_orig_open = lbdh_menuc_orig_open or (properties and properties.OpenEntityMenu)

local DANGER = { ["#remove"] = true }

--[[ Icônes 16 px d'origine remplacées par Phosphor quand le nom est connu : toutes les propriétés de GMod
     (lua/autorun/properties) et celles des addons du serveur (clergé, ARC9, GmodAdminSuite). La propriété d'un
     addon inconnu garde son icône 16 px : elle dit ce que fait la ligne, une icône passe-partout ne le dirait pas. ]]
local ICONES = {
    ["icon16/collision_off.png"] = "intersect",
    ["icon16/collision_on.png"] = "intersect",
    ["icon16/vector.png"] = "bone",
    ["icon16/tux.png"] = "person-arms-spread",
    ["icon16/control_stop.png"] = "stop",
    ["icon16/user_red.png"] = "user-focus",
    ["icon16/group_edit.png"] = "users",
    ["icon16/database_lightning.png"] = "database",
    ["icon16/delete.png"] = "trash",
    ["icon16/fire.png"] = "fire",
    ["icon16/water.png"] = "drop",
    ["icon16/arrow_up.png"] = "arrow-up",
    ["icon16/lock.png"] = "lock",
    ["icon16/lock_open.png"] = "lock-open",
    ["icon16/pencil.png"] = "pencil-simple",
    ["icon16/picture_edit.png"] = "palette",
    ["icon16/link_edit.png"] = "stack",
    ["icon16/link.png"] = "link",
    ["icon16/joystick.png"] = "game-controller",
    ["icon16/car.png"] = "car",
    ["icon16/wrench.png"] = "wrench",
    ["icon16/user.png"] = "user",
    ["icon16/magnifier_zoom_in.png"] = "magnifying-glass-plus",
    ["icon16/magnifier_zoom_out.png"] = "magnifying-glass-minus",
}

local transparent = Color(0, 0, 0, 0)

local function Libelle(t)
    t = tostring(t or "")
    if string.sub(t, 1, 1) == "#" then return language.GetPhrase(string.sub(t, 2)) end
    return t
end

--[[ En-tête : nom lisible de l'entité + pilule « à toi » ]]

local function NomModele(mdl)
    local f = string.StripExtension(string.GetFileFromFilename(mdl or ""))
    f = string.gsub(f, "_", " ")
    if f == "" then return nil end
    -- nom de fichier du modèle : seule l'initiale passe en capitale
    return string.upper(string.sub(f, 1, 1)) .. string.sub(f, 2)
end

local function NomLisible(ent)
    if ent:IsPlayer() then return ent:Nick() end
    if isfunction(ent.GetSpawn_List) then
        local ok, k = pcall(ent.GetSpawn_List, ent)
        local v = ok and isstring(k) and list.GetForEdit("simfphys_vehicles")[k]
        if istable(v) and isstring(v.Name) and v.Name ~= "" then return v.Name end
    end
    if ent:IsVehicle() and isfunction(ent.GetVehicleClass) then
        local ok, k = pcall(ent.GetVehicleClass, ent)
        local v = ok and isstring(k) and list.GetForEdit("Vehicles")[k]
        if istable(v) and isstring(v.Name) and v.Name ~= "" then return v.Name end
    end
    local pn = ent.PrintName
    if isstring(pn) and pn ~= "" then return Libelle(pn) end
    local cls = ent:GetClass()
    if not string.find(cls, "^prop_") then
        local ph = language.GetPhrase(cls)
        if ph ~= cls then return ph end
    end
    return NomModele(ent:GetModel()) or cls
end

local function IconeEntite(ent)
    if ent:IsVehicle() or isfunction(ent.GetSpawn_List) or ent.LVS then return "jeep" end
    if ent:IsNPC() then return "user" end
    return "cube"
end

local function AjouterEntete(m, ent)
    local nom = NomLisible(ent)
    local toi = false
    if isfunction(ent.CPPIGetOwner) then
        local ok, o = pcall(ent.CPPIGetOwner, ent)
        toi = ok and o == LocalPlayer()
    end
    local ico = IconeEntite(ent)

    local h = vgui.Create("DPanel", m)
    m:AddPanel(h)
    h:SetMouseInputEnabled(false)
    h.SetChecked = function() end
    h.GetChecked = function() return false end
    h.PerformLayout = function(s)
        local UI = Limule.UI
        s:SetTall(S(38))
        local pw = toi and (UI.TextW("à toi", UI.Font(13, 600)) + S(16) + S(8)) or 0
        s._largeur = S(10) + S(18) + S(11) + UI.TextW(nom, UI.Font(14, 700)) + pw + S(9)
    end
    h.Paint = function(s, w, hh)
        local UI, C = Limule.UI, Limule.UI.Colors
        local x0 = S(10) + S(18) + S(11)
        UI.DrawIcon(ico, S(10) + S(9), hh / 2, 18, C.Accent)
        local reserve = 0
        if toi then
            local f = UI.Font(13, 600)
            local pw, ph = UI.TextW("à toi", f) + S(16), S(22)
            local px = w - S(9) - pw
            M.PiluleFilet(px, math.Round((hh - ph) / 2), pw, ph, C.Surface1, C.Line2)
            UI.TextMid("à toi", f, px + pw / 2, hh / 2, C.Text2, TEXT_ALIGN_CENTER)
            reserve = pw + S(8)
        end
        UI.TextMidFit(s, nom, UI.Font(14, 700), x0, hh / 2, w - x0 - S(9) - reserve, C.Text)
        return true
    end
    m:AddSpacer()
end

--[[ Lignes ]]

local function StylerOption(o)
    o._lbdh = true
    o:SetTextColor(transparent)   -- le texte est dessiné dans Paint, avec la police v3
    -- GetText peut rendre « #remove » ou le texte déjà traduit selon la version : on teste les deux
    local txt = o:GetText()
    o._danger = DANGER[txt] or txt == language.GetPhrase("remove") or false

    local enter, dci = o.OnCursorEntered, o.DoClickInternal
    o.OnCursorEntered = function(s, ...)
        if s:IsEnabled() then M.Son("hover") end
        return enter(s, ...)
    end
    o.DoClickInternal = function(s, ...)
        M.Son(s:GetIsCheckable() and (s:GetChecked() and "toggle_off" or "toggle_on") or "click")
        return dci(s, ...)
    end

    o.PerformLayout = function(s, w, h)
        local UI = Limule.UI
        local ROW = S(34)
        if s:GetTall() ~= ROW then s:SetTall(ROW) end
        s._libelle = Libelle(s:GetText())
        local droite = (IsValid(s.SubMenu) and S(22) or 0)
        s._largeur = S(10) + S(18) + S(11) + UI.TextW(s._libelle, UI.Font(14, 600)) + S(14) + droite
        if IsValid(s.SubMenuArrow) then s.SubMenuArrow:SetVisible(false) end
        s._phos = nil
        if IsValid(s.m_Image) then
            local nom = ICONES[s.m_Image:GetImage() or ""]
            if nom and UI.Icon(nom) then s._phos = nom end
            s.m_Image:SetVisible(s._phos == nil)
            s.m_Image:SetSize(16, 16)
            s.m_Image:SetPos(S(10) + math.floor((S(18) - 16) / 2), math.floor((ROW - 16) / 2))
        end
    end

    o.Paint = function(s, w, h)
        local UI, C = Limule.UI, Limule.UI.Colors
        local actif = s:IsEnabled()
        local survol = actif and (s.Hovered or s.Highlight) and true or false
        local ouvert = IsValid(s.SubMenu) and s.SubMenu:IsVisible()
        local a = UI.Anim(s, "h", survol and 1 or 0, 22)
        M.FondSurvol(s, w, h, a, s._danger, ouvert and C.Surface2 or nil)   -- ligne dont le sous-menu est ouvert

        local danger = s._danger
        local col
        if not actif then col = C.Text3
        elseif danger then col = C.Bad
        else col = UI.LerpColor(UI.PC(s, "fg"), a, C.Text, C.AccentHover) end
        local icol = danger and C.Bad or UI.LerpColor(UI.PC(s, "ic"), a, C.Text2, C.Accent)

        local cx = S(10) + S(18) / 2
        local aIcone = s._phos ~= nil or (IsValid(s.m_Image) and s.m_Image:IsVisible())
        if s._phos then UI.DrawIcon(s._phos, cx, h / 2, 18, icol) end
        if s:GetChecked() then
            if aIcone then
                UI.DrawIcon("check", w - S(14) - (IsValid(s.SubMenu) and S(18) or 0), h / 2, 14, C.Accent, "bold")
            else
                UI.DrawIcon("check", cx, h / 2, 14, C.Accent, "bold")
            end
        end
        UI.TextMid(s._libelle or Libelle(s:GetText()), UI.Font(14, 600), S(10) + S(18) + S(11), h / 2, col)
        if IsValid(s.SubMenu) then
            UI.DrawIcon("caret-right", w - S(14), h / 2, 14, survol and C.Accent or (ouvert and C.Text or C.Text3))
        end
        return true
    end
    o:InvalidateLayout()
end

--[[ Menu ]]

local function StylerMenu(m, ent)
    m._lbdh = true
    m:SetMinimumWidth(S(210))

    local addSp = m.AddSpacer
    m.AddSpacer = function(s, ...)
        local p = addSp(s, ...)
        if IsValid(p) then
            p._sep = true
            p:SetTall(S(11))
            p.Paint = function(_, w, h)
                M.Filet(S(6), math.floor(h / 2), w - S(12), 1)
            end
            p.SetChecked = function() end
            p.GetChecked = function() return false end
        end
        return p
    end

    if IsValid(ent) then AjouterEntete(m, ent) end

    m.Paint = function(s, w, h)
        local UI = Limule.UI
        UI.Box(0, 0, w, h, UI.Colors.Surface1, UI.Colors.Line)
        return true
    end

    m.PerformLayout = function(s, w, h)
        local PAD = S(5)
        local kids = s:GetCanvas():GetChildren()
        local minW = s:GetMinimumWidth()
        for _, p in ipairs(kids) do
            if p.ToggleCheck and not p._lbdh then StylerOption(p) end
            p:InvalidateLayout(true)
            minW = math.max(minW, p._largeur or p:GetWide())
        end
        local y = PAD
        for _, p in ipairs(kids) do
            p:SetWide(minW)
            p:SetPos(PAD, y)
            y = y + p:GetTall()
        end
        local hh = math.min(y + PAD, s:GetMaxHeight())
        s:SetWide(minW + PAD * 2)
        s:SetTall(hh)
        DScrollPanel.PerformLayout(s, s:GetWide(), hh)
    end

    -- Sous-menu collé au menu (4 px), retourné à gauche s'il sort de l'écran (recopie de dmenu.lua:106).
    m.OpenSubMenu = function(s, item, sub)
        local o = s:GetOpenSubMenu()
        if IsValid(o) and o:IsVisible() then
            if sub and o == sub then return end
            s:CloseSubMenu(o)
        end
        if not IsValid(sub) then return end
        sub:InvalidateLayout(true)
        local x = s:LocalToScreen(s:GetWide() + S(4), 0)
        local _, iy = item:LocalToScreen(0, 0)
        if x + sub:GetWide() > ScrW() then x = s:LocalToScreen(0, 0) - sub:GetWide() - S(4) end
        sub:Open(x, iy - S(5), false, item)
        s:SetOpenSubMenu(sub)
    end
end

--[[ Quatre coins or autour de l'entité visée, tant que son menu est ouvert ]]

local tmp = Vector()
local function BoiteEcran(ent)
    local mn, mx = ent:OBBMins(), ent:OBBMaxs()
    local x1, y1, x2, y2 = math.huge, math.huge, -math.huge, -math.huge
    for i = 0, 7 do
        tmp:SetUnpacked(bit.band(i, 1) ~= 0 and mx.x or mn.x, bit.band(i, 2) ~= 0 and mx.y or mn.y, bit.band(i, 4) ~= 0 and mx.z or mn.z)
        local p = ent:LocalToWorld(tmp):ToScreen()
        if not p.visible then return nil end
        if p.x < x1 then x1 = p.x end
        if p.y < y1 then y1 = p.y end
        if p.x > x2 then x2 = p.x end
        if p.y > y2 then y2 = p.y end
    end
    return x1, y1, x2, y2
end

local function DessinerCoins()
    local ent, menu = M.Cible, M.MenuCible
    if not (IsValid(ent) and IsValid(menu) and menu:IsVisible()) or not M.UI() then
        M.Cible, M.MenuCible = nil, nil
        hook.Remove("HUDPaint", "LBDH_MenuC_Coins")
        return
    end
    local x1, y1, x2, y2 = BoiteEcran(ent)
    if not x1 then return end
    local pad = S(6)
    x1, y1, x2, y2 = math.Round(x1 - pad), math.Round(y1 - pad), math.Round(x2 + pad), math.Round(y2 + pad)
    local mini = S(28)
    if x2 - x1 < mini then local c = (x1 + x2) / 2 x1, x2 = math.Round(c - mini / 2), math.Round(c + mini / 2) end
    if y2 - y1 < mini then local c = (y1 + y2) / 2 y1, y2 = math.Round(c - mini / 2), math.Round(c + mini / 2) end
    local L, t = S(16), math.max(2, S(2))
    local col = Limule.UI.Colors.Accent
    surface.SetDrawColor(col.r, col.g, col.b, 255)
    surface.DrawRect(x1, y1, L, t)         surface.DrawRect(x1, y1, t, L)
    surface.DrawRect(x2 - L, y1, L, t)     surface.DrawRect(x2 - t, y1, t, L)
    surface.DrawRect(x1, y2 - t, L, t)     surface.DrawRect(x1, y2 - L, t, L)
    surface.DrawRect(x2 - L, y2 - t, L, t) surface.DrawRect(x2 - t, y2 - L, t, L)
end

--[[ Détour ]]

if properties and isfunction(lbdh_menuc_orig_open) then
    function properties.OpenEntityMenu(ent, tr)
        local orig = lbdh_menuc_orig_open
        local cm = g_ContextMenu
        if M.dans or not M.Actif() or not (IsValid(cm) and cm:IsVisible()) then return orig(ent, tr) end

        M.dans = true
        local avant = DermaMenu
        local racine
        DermaMenu = function(parentmenu, parent)
            local m = avant(parentmenu, parent)
            if IsValid(m) then
                local premier = not parentmenu and not racine
                if premier then racine = m end
                local ok, err = pcall(StylerMenu, m, premier and ent or nil)
                if not ok then ErrorNoHalt("[Menu C] " .. tostring(err) .. "\n") end
            end
            return m
        end
        local ok, err = xpcall(orig, debug.traceback, ent, tr)
        DermaMenu = avant
        M.dans = false
        if not ok then ErrorNoHalt("[Menu C] " .. tostring(err) .. "\n") end

        if IsValid(racine) and IsValid(ent) then
            M.Cible, M.MenuCible = ent, racine
            hook.Add("HUDPaint", "LBDH_MenuC_Coins", DessinerCoins)
        end
    end
end

