-- oink.industries
-- lua source: addons/pack-chantier-lbdh/lua/lbdh_spawnmenu/cl_tuiles.lua
--[[ LBDH — Menu Q : vignettes (tuiles) et grille par sections.
     Un item = { type = "prop" | "entite" | "vehicule" | "simfphys" | "arme" | "pnj", nom, modele (props) ou
     classe, material (icône des entités), admin, cmd = { commande, arguments... } }.

     Refait le 10/11 avec LimuleLib v3 : la grille est un LimuleUIScroll, chaque section range ses tuiles dans
     un LimuleUIGrid (colonnes calculées d'après la largeur), les tuiles et les en-têtes sont dessinés par
     UI.RoundRect, UI.DrawIcon, UI.Text et UI.TextMid, couleurs lues dans UI.Colors. Le clic droit ouvre le menu
     contextuel du menu (T.Contexte), le refus d'un prop réservé passe par une notification de la lib.
     Avant : DScrollPanel, DIconLayout, DermaMenu, halo gui/center_gradient derrière l'image, titres de section
     en capitales.
     L'image d'une tuile reste celle du jeu : l'icône de modèle de GMod (SpawnIcon) en attendant la vignette
     nette rendue par cl_icones.lua, ou l'image entities/<classe>.png de l'addon. ]]--

local SM = LBDH_SpawnMenu
local T, D, I = SM.T, SM.D, SM.Icones

SM.Tuiles = SM.Tuiles or {}
local TU = SM.Tuiles

--[[ Dimensions de référence 1080p. Largeur = largeur minimale d'une tuile : la grille en met autant que la
     largeur le permet, puis les élargit pour remplir la rangée. ]]
TU.Largeur, TU.Hauteur, TU.Image, TU.Marge, TU.Espace = 118, 138, 84, 6, 10

local ICONES_TYPE = { entite = "cube", vehicule = "jeep", simfphys = "jeep", arme = "crosshair", pnj = "user" }

-- ------------------------------------------------------------------ actions

SM.Actions = SM.Actions or {}
local A = SM.Actions

local function Son(nom)
    local UI = T.UI()
    if UI then UI.Sound(nom) end
end

local function Reserve(v)
    T.Notifier("Réservé : " .. tostring(v.label or "autre poste") .. ".", true)
    Son("refused")
end

function A.Poser(item)
    if not item then return end
    if item.type == "prop" then
        local v = D.VerrouModele(item.modele)
        if v then return Reserve(v) end
        SM.Dernier = item
        RunConsoleCommand("gm_spawn", item.modele)
        D.NoterRecent(item.modele)
    elseif item.cmd then
        RunConsoleCommand(unpack(item.cmd))
    end
    Son("click")
end

function A.PoserDevant(item)
    if not item or item.type ~= "prop" then return end
    local v = D.VerrouModele(item.modele)
    if v then return Reserve(v) end
    RunConsoleCommand("lbdh_sm_poser", item.modele)
    D.NoterRecent(item.modele)
    Son("enter")
end

function A.Menu(item, tuile)
    if not item then return end
    local racine = SM.Menu and SM.Menu.Frame
    local options = {}

    local function RefaireVignette()
        I.Oublier(item.modele)
        if IsValid(tuile) and IsValid(tuile.icone) then tuile.icone:SetVisible(true) end
        Son("refresh")
    end

    if item.type == "prop" then
        options[#options + 1] = { "Poser devant moi", "plus", function() A.PoserDevant(item) end }
        local fav = D.EstFavori(item.modele)
        options[#options + 1] = { fav and "Retirer des favoris" or "Ajouter aux favoris", "star", function()
            local ajoute = D.BasculerFavori(item.modele)
            Son(ajoute and "add" or "remove")
            if SM.Menu and SM.Menu.FavorisChanges then SM.Menu.FavorisChanges() end
        end }
        options[#options + 1] = "-"
        options[#options + 1] = { "Copier le chemin", "copy", function() SetClipboardText(item.modele) Son("copy") end }
        options[#options + 1] = { "Poser avec le toolgun", "wrench", function()
            RunConsoleCommand("gmod_tool", "creator")
            RunConsoleCommand("creator_type", "4")
            RunConsoleCommand("creator_name", item.modele)
            Son("click")
        end }
        options[#options + 1] = { "Refaire la vignette", "arrows-clockwise", RefaireVignette }
    else
        if item.type == "arme" then
            options[#options + 1] = { "La poser au sol", "arrow-line-down", function()
                RunConsoleCommand("gm_spawnswep", item.classe)
                Son("click")
            end }
        end
        options[#options + 1] = { "Copier la classe", "copy", function() SetClipboardText(item.classe) Son("copy") end }
        if IsValid(tuile) and tuile:AvecModele() then
            options[#options + 1] = { "Refaire la vignette", "arrows-clockwise", RefaireVignette }
        end
    end
    T.Contexte(racine, options)
end

-- ------------------------------------------------------------------ tuile

local TUILE = {}

function TUILE:Init()
    self:SetText("")
    self:SetCursor("hand")
end

-- Vignette de modèle (rendu 128 px + icône GMod en attendant) : les props, et les entités / véhicules / armes /
-- PNJ sans image entities/<classe>.png mais dont on connaît le modèle (cl_staff).
function TUILE:AvecModele()
    local item = self.item
    return item and isstring(item.modele) and (item.type == "prop" or not item.material)
end

function TUILE:Setup(item, grille)
    self.item = item
    self.grille = grille
    self:SetTooltip(false)
    if self:AvecModele() then
        -- icône de modèle du jeu, montrée tant que la vignette nette n'est pas prête
        local ic = vgui.Create("SpawnIcon", self)
        ic:SetModel(item.modele)
        ic:SetMouseInputEnabled(false)
        ic:SetKeyboardInputEnabled(false)
        ic:SetTooltip(false)
        ic.PaintOver = function() end
        ic.DoClick = function() end
        ic.OpenMenu = function() end
        self.icone = ic
        self.verrou = item.type == "prop" and D.VerrouModele(item.modele) or nil
    elseif item.material then
        local mat = Material(item.material)
        if mat and not mat:IsError() then self.mat = mat end
    end
    self:InvalidateLayout()
end

function TUILE:PerformLayout(w, h)
    local S = Limule.UI.S
    local m = S(TU.Marge)
    local hImg = S(TU.Image)
    self.zone = { x = m, y = m, w = w - 2 * m, h = hImg }
    if IsValid(self.icone) then
        local s = math.min(self.zone.w, hImg) - S(6)
        self.icone:SetSize(s, s)
        self.icone:SetPos(math.floor(m + (self.zone.w - s) / 2), math.floor(m + (hImg - s) / 2))
    end
end

-- La tuile est-elle dans la partie visible de sa grille ? (ne rendre que ce qui se voit)
function TUILE:Visible()
    local g = self.grille
    if not IsValid(g) then return true end
    local _, y = self:LocalToScreen(0, 0)
    local _, gy = g:LocalToScreen(0, 0)
    return y + self:GetTall() >= gy and y <= gy + g:GetTall()
end

function TUILE:Paint(w, h)
    local UI = Limule.UI
    local C, S = UI.Colors, UI.S
    local item = self.item
    if not item then return true end
    local z = self.zone or { x = 0, y = 0, w = w, h = S(TU.Image) }
    local r = S(10)

    local survole = self:IsHovered()
    local hov = UI.Anim(self, "h", survole and 1 or 0, 14)
    if survole and self:AvecModele() then SM.Survol = item end
    UI.RoundRect(0, 0, w, h, r, UI.LerpColor(UI.PC(self, "bord"), hov, C.Line, C.Line2))
    UI.RoundRect(1, 1, w - 2, h - 2, r - 1, UI.LerpColor(UI.PC(self, "fond"), hov, C.Surface2, C.Surface3))
    -- plateau de l'image : un cran plus sombre que la tuile
    UI.RoundRect(z.x, z.y, z.w, z.h, S(7), C.Surface1)

    -- image : vignette nette si prête, sinon l'icône GMod (64 px) qui la remplace en attendant
    local mat
    local avecModele = self:AvecModele()
    if avecModele then
        if self:Visible() then mat = I.Get(item.modele) end
        if mat then
            if IsValid(self.icone) and self.icone:IsVisible() then self.icone:SetVisible(false) end
        elseif IsValid(self.icone) and not self.icone:IsVisible() and not I.Introuvable(item.modele) then
            self.icone:SetVisible(true)
        end
    else
        mat = self.mat
    end
    if mat then
        local s = math.min(z.w, z.h) - S(4)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mat)
        surface.DrawTexturedRect(math.floor(z.x + (z.w - s) / 2), math.floor(z.y + (z.h - s) / 2), s, s)
    elseif not avecModele or I.Introuvable(item.modele) then
        UI.DrawIcon(ICONES_TYPE[item.type] or "cube", z.x + z.w / 2, z.y + z.h / 2, 18, C.Text3)
    end

    -- nom sur deux lignes au plus (la seconde coupée par « … »)
    local police = UI.Font(13, 600)
    local largeur = w - S(14)
    local lignes = UI.Wrap(item.nom or "", police, largeur)
    local ty = z.y + z.h + S(5)
    if lignes[1] then UI.Text(UI.Ellipsis(lignes[1], police, largeur), police, S(7), ty, C.Text) end
    if lignes[2] then
        local l2 = lignes[3] and (lignes[2] .. " " .. lignes[3]) or lignes[2]
        UI.Text(UI.Ellipsis(l2, police, largeur), police, S(7), ty + S(18), C.Text)
    end

    -- survol : bandeau « Poser » or en bas de l'image
    if hov > 0.02 and not self.verrou then
        local a = math.floor(255 * hov)
        local bh = S(24)
        UI.RoundRect(z.x + S(4), z.y + z.h - bh - S(4), z.w - S(8), bh, S(6), UI.Alpha(C.Accent, a))
        UI.TextMid(item.type == "arme" and "Prendre" or "Poser", UI.Font(13, 700), z.x + z.w / 2,
            z.y + z.h - bh / 2 - S(4), UI.Alpha(C.OnAccent, a), TEXT_ALIGN_CENTER)
    end

    -- favori
    if item.type == "prop" and D.EstFavori(item.modele) then
        UI.DrawIcon("star", w - S(15), S(15), 14, C.Accent, "fill")
    end
    -- réservé à un poste
    if self.verrou then
        UI.RoundRect(z.x, z.y, z.w, z.h, S(7), UI.Alpha(C.Bg, 150))
        UI.DrawIcon("lock", z.x + z.w / 2, z.y + z.h / 2, 18, C.Warn)
    end
    if item.admin then
        UI.DrawIcon("shield", S(15), S(15), 14, C.Info, "fill")
    end
    return true
end

function TUILE:DoClick()
    A.Poser(self.item)
end

function TUILE:DoRightClick()
    A.Menu(self.item, self)
end

vgui.Register("LBDH_SM_Tuile", TUILE, "DButton")

-- ------------------------------------------------------------------ en-tête de section

local SECTION = {}

function SECTION:Init()
    self:SetTall(Limule.UI.S(30))
    self:SetMouseInputEnabled(false)
end

function SECTION:Paint(w, h)
    local UI = Limule.UI
    local C, S = UI.Colors, UI.S
    local police = UI.Font(14, 700)
    local titre = self.titre or ""
    local x = 0
    if self.icone then
        UI.DrawIcon(self.icone, S(8), h / 2, 16, C.Accent)
        x = S(24)
    end
    x = x + UI.TextMid(titre, police, x, h / 2, C.Text) + S(10)
    if self.compte then
        -- compte en petite pastille grise
        local mono = UI.Font(13, 400, { mono = true })
        local txt = tostring(self.compte)
        local pw = UI.TextW(txt, mono) + S(16)
        UI.RoundRect(x, math.floor(h / 2 - S(10)), pw, S(20), S(10), C.Surface3)
        UI.TextMid(txt, mono, x + math.floor(pw / 2), h / 2, C.Text2, TEXT_ALIGN_CENTER)
        x = x + pw + S(10)
    end
    surface.SetDrawColor(C.Line)
    surface.DrawRect(x, math.floor(h / 2), math.max(w - x, 0), 1)
end

vgui.Register("LBDH_SM_Section", SECTION, "Panel")

-- ------------------------------------------------------------------ grille

local GRILLE = {}

function GRILLE:Init()
    self.lot, self.lotPos = {}, 1
    self.message = nil
end

function GRILLE:Vider()
    self:Clear()
    self.lot, self.lotPos = {}, 1
    self.message = nil
    I.ViderFile()
    self:GetVBar():SetScroll(0)
end

function GRILLE:Message(txt)
    self.message = txt
end

function GRILLE:Section(titre, compte, icone)
    local UI = Limule.UI
    local S = UI.S
    local h = vgui.Create("LBDH_SM_Section", self)
    h.titre, h.compte, h.icone = titre, compte, icone
    h:Dock(TOP)
    h:DockMargin(0, S(6), S(10), S(8))

    -- grille de la lib : le nombre de colonnes suit la largeur, les tuiles se partagent la rangée
    local l = vgui.Create("LimuleUIGrid", self)
    l.gap = S(TU.Espace)
    l:Dock(TOP)
    l:DockMargin(0, 0, S(10), S(12))
    local ranger = l.PerformLayout
    l.PerformLayout = function(s, w, hh)
        s.cols = math.max(1, math.floor((w + s.gap) / (S(TU.Largeur) + s.gap)))
        local avant = s:GetTall()
        ranger(s, w, hh)
        -- la grille a changé de hauteur : la zone qui défile refait sa mise en page
        if s:GetTall() ~= avant then s:InvalidateParent() end
    end
    return l
end

function GRILLE:Ajouter(layout, item)
    if not IsValid(layout) then return end
    local S = Limule.UI.S
    local t = vgui.Create("LBDH_SM_Tuile", layout)
    t:SetSize(S(TU.Largeur), S(TU.Hauteur))
    t:Setup(item, self)
    layout:InvalidateLayout() -- la grille de la lib ne se range qu'à sa mise en page : on la redemande
    return t
end

-- Ajout par lots (40 par image) : 400 vignettes d'un coup figeraient le jeu.
function GRILLE:AjouterLot(layout, items)
    for _, it in ipairs(items) do
        self.lot[#self.lot + 1] = { layout, it }
    end
end

function GRILLE:EnAttente()
    return #self.lot - self.lotPos + 1
end

function GRILLE:Think()
    if self.lotPos > #self.lot then
        if #self.lot > 0 then self.lot, self.lotPos = {}, 1 end
        return
    end
    for _ = 1, 40 do
        local e = self.lot[self.lotPos]
        if not e then break end
        self.lotPos = self.lotPos + 1
        self:Ajouter(e[1], e[2])
    end
end

function GRILLE:Paint(w, h)
    if self.message and #self:GetCanvas():GetChildren() == 0 and self:EnAttente() <= 0 then
        local UI = Limule.UI
        UI.TextMid(self.message, UI.Font(14, 500), w / 2, h / 2, UI.Colors.Text3, TEXT_ALIGN_CENTER)
    end
end

vgui.Register("LBDH_SM_Grille", GRILLE, "LimuleUIScroll")

