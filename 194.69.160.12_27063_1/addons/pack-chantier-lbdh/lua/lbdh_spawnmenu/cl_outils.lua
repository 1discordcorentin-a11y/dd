-- oink.industries
-- lua source: addons/pack-chantier-lbdh/lua/lbdh_spawnmenu/cl_outils.lua
--[[ LBDH — Menu Q : colonne de droite, outils du toolgun (liste par catégorie + panneau d'options de
     l'outil actif) et les autres onglets d'outils de GMod (Utilitaires, Options…).
     Les panneaux d'options sont ceux de GMod (controlpanel.Get + CPanelFunction de chaque outil), reparentés
     ici et peints par le skin du menu (cl_theme.lua).

     Refait le 10/11 avec LimuleLib v3 : les onglets sont des LimuleUIButton (plein = onglet ouvert), les deux
     zones qui défilent des LimuleUIScroll, la carte, les lignes d'outils et les titres de catégories sont
     dessinés par UI.RoundRect, UI.DrawIcon, UI.TextMid / UI.TextMidFit, couleurs lues dans UI.Colors.
     Avant : DButton peints à la main, DScrollPanel, DermaMenu, titres de catégories en capitales. ]]--

local SM = LBDH_SpawnMenu
local T = SM.T

SM.Outils = SM.Outils or {}
local O = SM.Outils

local function Phrase(s)
    s = tostring(s or "")
    if string.sub(s, 1, 1) == "#" then return language.GetPhrase(string.sub(s, 2)) end
    return s
end
O.Phrase = Phrase

-- Onglet « Main » de GMod (les outils du toolgun) et les autres (Utilities, Options, PostProcessing…).
function O.OngletOutils()
    for _, tab in ipairs(spawnmenu.GetTools() or {}) do
        if tab.Name == "AAAAAAA_Main" or tab.Name == "Main" then return tab end
    end
end

function O.AutresOnglets()
    local out = {}
    for _, tab in ipairs(spawnmenu.GetTools() or {}) do
        if tab.Name ~= "AAAAAAA_Main" and tab.Name ~= "Main" then out[#out + 1] = tab end
    end
    return out
end

-- Catégories d'un onglet : { { nom, items = { {ItemName, Text, Command, CPanelFunction} } } }, triées comme GMod.
function O.Categories(tab)
    local cats = {}
    for _, cat in pairs(tab and tab.Items or {}) do
        if istable(cat) then
            local items = {}
            for _, it in ipairs(cat) do
                if istable(it) and it.ItemName then
                    items[#items + 1] = it
                end
            end
            table.sort(items, function(a, b) return string.lower(Phrase(a.Text or a.ItemName)) < string.lower(Phrase(b.Text or b.ItemName)) end)
            if #items > 0 then
                cats[#cats + 1] = { nom = Phrase(cat.Text or cat.ItemName), id = cat.ItemName, items = items }
            end
        end
    end
    table.sort(cats, function(a, b) return string.lower(a.nom) < string.lower(b.nom) end)
    return cats
end

-- Active un outil / une page d'options : commande GMod, puis son panneau dans l'hôte donné (zone qui défile).
function O.Activer(item, hote)
    if not item or not item.ItemName then return end
    if isstring(item.Command) and #item.Command > 1 then
        RunConsoleCommand(unpack(string.Split(item.Command, " ")))
    end
    local cp = controlpanel.Get(item.ItemName)
    if not IsValid(cp) then return end
    if not cp:GetInitialized() then
        local ok, err = pcall(cp.FillViaTable, cp, { Text = Phrase(item.Text), ControlPanelBuildFunction = item.CPanelFunction })
        if not ok then MsgN("[lbdh_spawnmenu] panneau d'outil « " .. tostring(item.ItemName) .. " » : " .. tostring(err)) end
    end
    spawnmenu.SetActiveControlPanel(cp)
    if not IsValid(hote) then return end
    local S = Limule.UI.S
    for _, c in ipairs(hote:GetCanvas():GetChildren()) do
        if c ~= cp then c:SetVisible(false) end
    end
    hote:AddItem(cp)
    cp:Dock(TOP)
    cp:DockMargin(S(8), S(8), S(8), S(8)) -- à l'intérieur de la carte de l'hôte
    cp:SetVisible(true)
    cp:InvalidateLayout(true)
    hote:GetVBar():SetScroll(0)
    hote:InvalidateLayout(true)
end

function O.OutilActif()
    local cv = GetConVar("gmod_toolmode")
    return cv and cv:GetString() or ""
end

-- ------------------------------------------------------------------ ligne d'outil

local LIGNE = {}

function LIGNE:Init()
    self:SetText("")
    self:SetCursor("hand")
    self:SetTall(Limule.UI.S(30))
end

function LIGNE:Setup(item, colonne)
    self.item = item
    self.colonne = colonne
    self.nom = Phrase(item.Text or item.ItemName)
    self.convar = GetConVar("toolmode_allow_" .. item.ItemName)
    self:SetTooltip(false)
end

function LIGNE:Actif()
    local col = self.colonne
    if IsValid(col) and col.ongletActif ~= 1 then return col.itemActif == self.item end
    return O.OutilActif() == self.item.ItemName
end

function LIGNE:Paint(w, h)
    local UI = Limule.UI
    local C, S = UI.Colors, UI.S
    local actif = self:Actif()
    local desactive = self.convar and not self.convar:GetBool()
    local hov = UI.Anim(self, "h", self:IsHovered() and 1 or 0, 18)
    -- outil en main = pastille or pleine
    if actif then
        UI.RoundRect(0, 0, w, h, S(8), C.Accent)
    elseif hov > 0 then
        UI.RoundRect(0, 0, w, h, S(8), UI.Alpha(C.Surface3, 255 * hov))
    end
    UI.TextMidFit(self, self.nom, UI.Font(13, actif and 700 or 500), S(9), h / 2, w - S(16),
        actif and C.OnAccent or (desactive and C.Text3 or C.Text2))
    return true
end

function LIGNE:DoClick()
    if IsValid(self.colonne) then self.colonne:Choisir(self.item) end
end

function LIGNE:DoRightClick()
    local nom = self.item.ItemName
    T.Contexte(SM.Menu and SM.Menu.Frame, {
        { "Copier le nom", "copy", function()
            SetClipboardText(nom)
            Limule.UI.Sound("copy")
        end },
    })
end

vgui.Register("LBDH_SM_OutilLigne", LIGNE, "DButton")

-- ------------------------------------------------------------------ colonne des outils

--[[ Disposition de GMod (07/11 : « les gens perdent leurs repères ») : onglets Outils / Utilitaires / Options
     en haut de la colonne, liste des outils à gauche, panneau d'options à droite sur toute la hauteur, dès le
     premier clic. ]]--

local COL = {}

function COL:Init()
    local UI = Limule.UI
    local S = UI.S
    self.onglets = {}
    self.lignes = {}
    self.ongletActif = 1

    -- Barre des onglets : ils passent à la ligne s'ils ne tiennent pas (onglets ajoutés par d'autres addons).
    self.barre = vgui.Create("Panel", self)
    self.barre:Dock(TOP)
    self.barre:SetTall(S(34) + S(9))
    self.barre:DockMargin(S(10), S(10), S(10), S(6))
    self.barre.PerformLayout = function(s, w)
        local x, y, lh = 0, 0, S(34)
        for _, o in ipairs(self.onglets) do
            local b = o.bouton
            if IsValid(b) then
                if x > 0 and x + b:GetWide() > w then x, y = 0, y + lh + S(4) end
                b:SetPos(x, y)
                x = x + b:GetWide() + S(4)
            end
        end
        s.finX, s.finY = x, y
        local h = y + lh + S(9)
        if s:GetTall() ~= h then
            s:SetTall(h)
            s:InvalidateParent()
        end
    end
    self.barre.Paint = function(s, w, h)
        local C = UI.Colors
        local ply = LocalPlayer()
        if IsValid(ply) and not ply:HasWeapon("gmod_tool") then
            -- sur la dernière rangée d'onglets, à droite, s'il reste la place
            local police = UI.Font(13, 500)
            local tw = UI.TextW("sans toolgun", police)
            if (s.finX or 0) + S(8) + S(20) + tw <= w then
                local cy = (s.finY or 0) + S(17)
                UI.TextMid("sans toolgun", police, w - S(2), cy, C.Warn, TEXT_ALIGN_RIGHT)
                UI.DrawIcon("warning", w - S(2) - tw - S(12), cy, 14, C.Warn)
            end
        end
        surface.SetDrawColor(C.Line)
        surface.DrawRect(0, h - 1, w, 1)
    end

    self.corps = vgui.Create("Panel", self)
    self.corps:Dock(FILL)
    self.corps:DockMargin(S(10), 0, S(10), S(10))

    self.liste = vgui.Create("LimuleUIScroll", self.corps)
    self.liste:Dock(LEFT)
    self.liste:SetWide(S(160))
    self.liste:DockMargin(0, 0, S(8), 0)

    self.hote = vgui.Create("LimuleUIScroll", self.corps)
    self.hote:Dock(FILL)
    -- panneau d'options : carte bordée, comme les cartes d'addons du menu de la lib
    self.hote.Paint = function(_, w, h)
        local C = UI.Colors
        UI.RoundRect(0, 0, w, h, S(10), C.Line)
        UI.RoundRect(1, 1, w - 2, h - 2, S(10) - 1, C.Surface2)
    end

    self:ConstruireOnglets()
    self:Onglet(1, true)
end

function COL:Paint(w, h)
    local UI = Limule.UI
    local C, S = UI.Colors, UI.S
    UI.RoundRect(0, 0, w, h, S(12), C.Line)
    UI.RoundRect(1, 1, w - 2, h - 2, S(12) - 1, C.Surface1)
end

-- Onglets : « Outils » (le Main de GMod) puis les autres (Utilitaires, Options, Post-traitement…).
function COL:ConstruireOnglets()
    for _, o in ipairs(self.onglets) do if IsValid(o.bouton) then o.bouton:Remove() end end
    self.onglets = {}
    local tabs = { O.OngletOutils() }
    for _, t in ipairs(O.AutresOnglets()) do tabs[#tabs + 1] = t end
    for i, tab in ipairs(tabs) do
        if tab then
            local index = #self.onglets + 1
            local nom = (i == 1) and "Outils" or Phrase(tab.Label or tab.Name)
            local b = vgui.Create("LimuleUIButton", self.barre)
            b:SetVariant("ghost")
            b:SetLabel(nom)
            b.noClickSound = true -- le son d'onglet est joué par Onglet()
            b.DoClick = function() self:Onglet(index) end
            self.onglets[index] = { tab = tab, nom = nom, bouton = b }
        end
    end
    self.barre:InvalidateLayout()
end

function COL:Onglet(index, silencieux)
    local o = self.onglets[index]
    if not o then return end
    self.ongletActif = index
    for i, oo in ipairs(self.onglets) do
        if IsValid(oo.bouton) then oo.bouton:SetVariant(i == index and "primary" or "ghost") end
    end
    if not silencieux then Limule.UI.Sound("tab") end
    self:ConstruireListe(o.tab)
    -- panneau : celui de l'outil en main pour « Outils », sinon le premier item de l'onglet
    if index == 1 then
        self.itemActif = nil
        if not self:MontrerActif() then self:ViderHote() end
    else
        local premier = self.lignes[1] and self.lignes[1].item
        if premier then self:Choisir(premier, true) else self:ViderHote() end
    end
end

function COL:ViderHote()
    for _, c in ipairs(self.hote:GetCanvas():GetChildren()) do c:SetVisible(false) end
end

function COL:ConstruireListe(tab)
    local UI = Limule.UI
    local S = UI.S
    self.liste:Clear()
    self.lignes = {}
    if not tab then return end
    for _, cat in ipairs(O.Categories(tab)) do
        local e = vgui.Create("Panel", self.liste)
        e:Dock(TOP)
        e:SetTall(S(26))
        e:DockMargin(0, S(6), S(6), S(2))
        e.nom = cat.nom
        e.Paint = function(s, w, h)
            UI.TextMidFit(s, s.nom, UI.Font(13, 700), S(8), h / 2, w - S(8), UI.Colors.Text3)
        end
        for _, it in ipairs(cat.items) do
            local l = vgui.Create("LBDH_SM_OutilLigne", self.liste)
            l:Setup(it, self)
            l:Dock(TOP)
            l:DockMargin(0, 0, S(6), S(1))
            self.lignes[#self.lignes + 1] = l
        end
    end
    self.liste:GetVBar():SetScroll(0)
end

function COL:Choisir(item, silencieux)
    self.itemActif = item
    O.Activer(item, self.hote)
    if not silencieux then Limule.UI.Sound("click") end
end

-- À l'ouverture : montrer le panneau de l'outil déjà en main (sans relancer sa commande). Vrai si trouvé.
function COL:MontrerActif()
    if self.ongletActif ~= 1 then return true end
    local actif = O.OutilActif()
    if actif == "" then return false end
    for _, l in ipairs(self.lignes) do
        if l.item.ItemName == actif then
            local it = table.Copy(l.item)
            it.Command = nil
            O.Activer(it, self.hote)
            return true
        end
    end
    return false
end

vgui.Register("LBDH_SM_Outils", COL, "Panel")

