-- oink.industries
-- lua source: addons/ark_hdv/lua/ark_hdv/cl_hdv_panel.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(0, 0, 0, 160), Color(0, 0, 0, 170), Color(0, 0, 0, 150), Color(160, 122, 26),
    Color(0, 0, 0, 140), Color(8, 12, 20, 150), Color(255, 200, 0, 80), Color(80, 85, 95) }

ArkHDV = ArkHDV or {}
ArkHDV.SubView = "marche"
ArkHDV.SelectedCategory = "all"
ArkHDV.SelectedSort = "date_desc"
ArkHDV.SearchText = ""
ArkHDV.SellPopup = nil

-- Palette 14/08/2026 : noir chaud + or, calquée sur la maquette de Slayn.
-- L'ancienne dominante bleu-nuit (8,12,20) faisait « lua » ; le fond tire
-- désormais vers le brun et l'or est moins saturé, plus doré ancien.
local COL_BG_DARK    = Color(13, 11, 8, 245)
local COL_BG_PANEL   = Color(22, 18, 12, 235)
local COL_BG_CARD    = Color(19, 16, 11, 240)
local COL_BG_CARD2   = Color(12, 10, 7, 240)      -- bas du dégradé des cartes
local COL_BG_HOVER   = Color(30, 25, 16, 250)
local COL_GOLD       = Color(212, 175, 55)         -- or ancien, moins criard
local COL_GOLD_VIF   = Color(255, 208, 74)         -- prix, accents
local COL_GOLD_DIM   = Color(212, 175, 55, 110)
local COL_GOLD_GLOW  = Color(212, 175, 55, 30)
local COL_WHITE      = Color(240, 236, 226)
local COL_WHITE_DIM  = Color(240, 236, 226, 185)
local COL_GRAY       = Color(150, 143, 128)
local COL_GRAY_DARK  = Color(64, 57, 44)
local COL_GREEN      = Color(74, 189, 104)
local COL_GREEN_BTN  = Color(24, 52, 33)           -- fond du bouton ACHETER
local COL_GREEN_BORD = Color(58, 122, 78)          -- son liseré
local COL_GREEN_DIM  = Color(74, 189, 104, 60)
local COL_RED        = Color(228, 88, 78)
local COL_SOLD       = Color(74, 189, 104, 220)
local COL_ORANGE     = Color(235, 160, 60)
local COL_BLUE       = Color(110, 170, 235)
local COL_BLUE_DIM   = Color(110, 170, 235, 60)

local mat_blur     = Material("pp/blurscreen", "noclamp smooth")
local mat_degrade  = Material("vgui/gradient-d")   -- dégradé vertical natif
local ico_user     = Material("icon16/user.png")
local ico_temps    = Material("icon16/time.png")
local ico_panier   = Material("icon16/cart.png")
local ico_loupe    = Material("icon16/magnifier.png")

-- Polices des interfaces Arkaïa : Chinese Rocks pour les titres (celle des
-- HUD), Poppins SemiBold pour le corps (celle de tous les menus). Les deux
-- sont livrées par le contenu workshop — pas de dépendance à une police
-- système du joueur.
local function CreerPolicesHDV()
    local e = math.max(0.7, ScrH() / 1080)
    surface.CreateFont("ArkHDV_Titre",      { font = "Chinese Rocks Rg", size = math.floor(34 * e), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkHDV_TitrePetit", { font = "Chinese Rocks Rg", size = math.floor(27 * e), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkHDV_Nom",        { font = "Chinese Rocks Rg", size = math.floor(25 * e), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkHDV_Bouton",     { font = "Chinese Rocks Rg", size = math.floor(22 * e), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkHDV_Corps",      { font = "Poppins SemiBold", size = math.floor(19 * e), weight = 600, antialias = true, extended = true })
    surface.CreateFont("ArkHDV_Prix",       { font = "Poppins SemiBold", size = math.floor(21 * e), weight = 600, antialias = true, extended = true })
    surface.CreateFont("ArkHDV_Petit",      { font = "Poppins SemiBold", size = math.floor(17 * e), weight = 600, antialias = true, extended = true })
    surface.CreateFont("ArkHDV_Mini",       { font = "Poppins SemiBold", size = math.floor(16 * e), weight = 600, antialias = true, extended = true })
end
CreerPolicesHDV()
hook.Add("OnScreenSizeChanged", "ArkHDV_Polices", CreerPolicesHDV)

-- Tier affiché sur les cartes, déduit de la rareté (T1 commun → T4 légendaire).
local RARETE_TIER = { commun = "T1", rare = "T2", epique = "T3", legendaire = "T4" }

local function CalcPos(x, y)
    return x * (ScrW() / 1920), y * (ScrH() / 1080)
end

local function CalcSize(w, h)
    return w * (ScrW() / 1920), h * (ScrH() / 1080)
end

local function Scale(v)
    return v * (ScrH() / 1080)
end

local function DrawBlurRect(x, y, w, h, amount)
    surface.SetMaterial(mat_blur)
    surface.SetDrawColor(255, 255, 255, 255)
    for i = 0.33, 1, 0.33 do
        mat_blur:SetFloat("$blur", (amount or 6) * i)
        mat_blur:Recompute()
        if render then render.UpdateScreenEffectTexture() end
        surface.DrawTexturedRect(x - (ScrW() / 2), y - (ScrH() / 2), ScrW(), ScrH())
    end
end

-- Halo : des CONTOURS empiles autour de la zone.
--
-- surface.DrawRect REMPLIT. L'ancienne version posait donc un aplat colore sur
-- toute la surface a chaque passe au lieu de dessiner un pourtour — le meme
-- defaut qui rendait l'infobulle illisible, ici en plus discret parce que
-- l'alpha est faible.
local function DrawGlow(x, y, w, h, col, radius)
    local r = radius or 2
    for i = r, 1, -1 do
        local a = (col.a or 60) * (1 - (i / (r + 1)))
        surface.SetDrawColor(col.r, col.g, col.b, a)
        surface.DrawOutlinedRect(x - i, y - i, w + i * 2, h + i * 2, 1)
    end
end

local function LerpColor(t, a, b)
    return Color(
        Lerp(t, a.r, b.r),
        Lerp(t, a.g, b.g),
        Lerp(t, a.b, b.b),
        Lerp(t, a.a or 255, b.a or 255)
    )
end

function ArkHDV.RefreshCurrentView()
    if not IsValid(ArkInventory.frame) then return end
    if ArkInventory.CurrentView ~= "hdv" then return end
    ArkHDV._isNetRefresh = true
    ArkInventory.RefreshUI()
end

function ArkHDV.DrawHDVPanel(parent)
    if not IsValid(parent) then return end

    -- Nouvelle FENÊTRE d'inventaire = session neuve : filtres, recherche et
    -- catégorie repartent à zéro. Sans ça, rouvrir le menu retombait sur le
    -- marché filtré de la veille — « où sont passées les annonces ? ».
    -- Le tri, lui, est une préférence : il reste.
    if ArkInventory.frame ~= ArkHDV._fenetre then
        ArkHDV._fenetre = ArkInventory.frame
        ArkHDV.Filtres = { raretes = {}, slot = "", prixMin = 0, prixMax = 0 }
        ArkHDV.SearchText = ""
        ArkHDV.SelectedCategory = "all"
        ArkHDV.ClientData.CurrentPage = 1
        ArkHDV.ClientData.Epuise = false
        ArkHDV.ClientData.VuesID = {}
    end

    if ArkHDV.Config.FAVORITES_ENABLED and not ArkHDV._favsLoaded then
        ArkHDV._favsLoaded = true
        ArkHDV.RequestFavorites()
    end

    if not ArkHDV._isNetRefresh then
        if ArkHDV.SubView == "marche" then
            ArkHDV.ClientData.CurrentPage = ArkHDV.ClientData.CurrentPage or 1
            ArkHDV.RequestListings()
        elseif ArkHDV.SubView == "mes_ventes" then
            ArkHDV.RequestMyListings()
        elseif ArkHDV.SubView == "historique" then
            ArkHDV.ClientData.HistoryPage = ArkHDV.ClientData.HistoryPage or 1
            ArkHDV.RequestHistory()
        end
    end
    ArkHDV._isNetRefresh = false

    local tabX, tabY = CalcPos(149, 235)
    local tabW, tabH = CalcSize(160, 40)
    local tabGap = Scale(6)

    local tabs = {
        { id = "marche",      label = "MARCHÉ" },
        { id = "mes_ventes",  label = "MES VENTES" },
        { id = "vendre",      label = "VENDRE" },
        { id = "historique",  label = "HISTORIQUE" },
    }

    for i, tab in ipairs(tabs) do
        local btn = vgui.Create("DButton", parent)
        local bx = tabX + (i - 1) * (tabW + tabGap)
        btn:SetPos(bx, tabY)
        btn:SetSize(tabW, tabH)
        btn:SetText("")
        btn:SetZPos(10)

        btn.lerp = 0

        -- Onglets « texte + soulignement » : l'ancien pavé doré plein faisait
        -- bouton de formulaire ; ici seul l'or du trait et du texte signale
        -- l'onglet actif, comme sur la maquette.
        btn.Paint = function(self, w, h)
            local isCurrent = (ArkHDV.SubView == tab.id)
            local ft = FrameTime() * 10
            self.lerp = Lerp(ft, self.lerp, (isCurrent and 1) or (self:IsHovered() and 0.45) or 0)

            local textCol = LerpColor(self.lerp, COL_GRAY, COL_GOLD_VIF)
            draw.SimpleText(tab.label, "ArkHDV_TitrePetit", w / 2, h / 2 - Scale(2),
                textCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            if self.lerp > 0.05 then
                surface.SetFont("ArkHDV_TitrePetit")
                local tw = surface.GetTextSize(tab.label)
                local lw = (tw + Scale(18)) * self.lerp
                surface.SetDrawColor(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, 220 * self.lerp)
                surface.DrawRect(w / 2 - lw / 2, h - Scale(3), lw, Scale(2))
            end
        end

        btn.DoClick = function()
            surface.PlaySound("ark_sound/ark_click.wav")
            ArkHDV.SubView = tab.id

            -- PAS d'appel réseau ici : RefreshUI reconstruit la vue, et
            -- DrawHDVPanel fait déjà l'unique demande (le drapeau _isNetRefresh
            -- est faux sur ce chemin). Demander ici AUSSI doublait la requête —
            -- la seconde était avalée par l'anti-spam, ce qui brûlait la fenêtre
            -- de 0,5 s : un clic de filtre juste après l'arrivée sur l'onglet
            -- partait dans le vide.
            if tab.id == "marche" then
                ArkHDV.ClientData.CurrentPage = 1
            elseif tab.id == "historique" then
                ArkHDV.ClientData.HistoryPage = 1
            end

            ArkInventory.RefreshUI()
        end
    end

    if ArkHDV.SubView == "marche" then
        ArkHDV.DrawMarketView(parent)
    elseif ArkHDV.SubView == "mes_ventes" then
        ArkHDV.DrawMyListingsView(parent)
    elseif ArkHDV.SubView == "vendre" then
        ArkHDV.DrawSellView(parent)
    elseif ArkHDV.SubView == "historique" then
        ArkHDV.DrawHistoryView(parent)
    end
end

function ArkHDV.DrawMarketView(parent)
    -- Filet pour la fenêtre de hot-load : si ce fichier arrive chez un client
    -- avant cl_hdv_net.lua (qui définit normalement la table), la sidebar ne
    -- doit pas planter sur un index nil.
    ArkHDV.Filtres = ArkHDV.Filtres or { raretes = {}, slot = "", prixMin = 0, prixMax = 0 }

    -- Relance le marché avec les filtres courants, liste remise à zéro.
    --
    -- Le compteur de génération invalide les réponses EN VOL : sans lui, une
    -- page 3 de l'ancien filtre arrivée après la page 1 du nouveau verrait ses
    -- annonces ajoutées à la liste filtrée — mélange silencieux, pages sautées
    -- et drapeau de fin de liste corrompu.
    local function AppliquerFiltres()
        ArkHDV._gen = (ArkHDV._gen or 0) + 1
        ArkHDV.ClientData.Epuise = false
        ArkHDV.ClientData.VuesID = {}
        ArkHDV.RequestListings(1)
    end

    -- ── Sidebar FILTRES ────────────────────────────────────────────────────
    --
    -- Qualité (rareté), type d'objet et fourchette de prix. Les trois partent
    -- AU SERVEUR : filtrer côté client ne toucherait que les annonces déjà
    -- chargées par le défilement, pas les 300 du marché.
    local sbX, sbY = CalcPos(149, 290)
    local sbW, sbH = CalcSize(250, 613)
    local marge = Scale(14)

    local sidebar = vgui.Create("DPanel", parent)
    sidebar:SetPos(sbX, sbY)
    sidebar:SetSize(sbW, sbH)
    sidebar:SetZPos(10)
    sidebar.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, COL_BG_PANEL)
        surface.SetDrawColor(COL_GOLD_DIM)
        surface.DrawOutlinedRect(0, 0, w, h, 1)

        draw.SimpleText("FILTRES", "ArkHDV_TitrePetit", marge, Scale(12), COL_GOLD_VIF, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        surface.SetDrawColor(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, 60)
        surface.DrawRect(marge, Scale(40), w - marge * 2, 1)

        draw.SimpleText("QUALITÉ", "ArkHDV_Petit", marge, Scale(54), COL_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("TYPE D'OBJET", "ArkHDV_Petit", marge, Scale(244), COL_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("PRIX", "ArkHDV_Petit", marge, Scale(336), COL_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    -- Cases qualité, T4 en tête comme sur la maquette.
    local QUALITES = {
        { id = "legendaire", label = "T4 (Légendaire)" },
        { id = "epique",     label = "T3 (Épique)" },
        { id = "rare",       label = "T2 (Rare)" },
        { id = "commun",     label = "T1 (Commune)" },
    }
    for i, q in ipairs(QUALITES) do
        local col = ArkHDV.RarityColors[q.id] or COL_GRAY
        local row = vgui.Create("DButton", sidebar)
        row:SetPos(marge, Scale(78 + (i - 1) * 38))
        row:SetSize(sbW - marge * 2, Scale(34))
        row:SetText("")
        row.lerp = 0
        row.Paint = function(self, w, h)
            self.lerp = Lerp(FrameTime() * 10, self.lerp, self:IsHovered() and 1 or 0)
            local coche = ArkHDV.Filtres.raretes[q.id] == true

            local case = Scale(18)
            local cy = (h - case) / 2
            draw.RoundedBox(3, 0, cy, case, case, _CP[1])
            surface.SetDrawColor(coche and COL_GOLD.r or COL_GRAY_DARK.r,
                coche and COL_GOLD.g or COL_GRAY_DARK.g,
                coche and COL_GOLD.b or COL_GRAY_DARK.b, 255)
            surface.DrawOutlinedRect(0, cy, case, case, 1)
            if coche then
                draw.SimpleText("✔", "ArkHDV_Petit", case / 2, cy + case / 2 - Scale(1),
                    COL_GOLD_VIF, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            local tx = case + Scale(8)
            draw.SimpleText(q.label, "ArkHDV_Corps", tx, h / 2,
                coche and COL_WHITE or LerpColor(self.lerp, COL_GRAY, COL_WHITE_DIM),
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            draw.SimpleText("◆", "ArkHDV_Corps", w - Scale(4), h / 2, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        row.DoClick = function()
            surface.PlaySound("ark_sound/ark_click.wav")
            ArkHDV.Filtres.raretes[q.id] = not ArkHDV.Filtres.raretes[q.id] or nil
            AppliquerFiltres()
        end
    end

    -- Type d'objet : emplacement d'équipement, résolu serveur contre la config.
    local TYPES = {
        { id = "",          label = "Tous les types" },
        { id = "collier",   label = "Colliers" },
        { id = "bague",     label = "Bagues" },
        { id = "haut",      label = "Hauts" },
        { id = "bas",       label = "Bas" },
        { id = "bottes",    label = "Bottes" },
        { id = "gants",     label = "Gants" },
        { id = "sac_a_dos", label = "Sacs à dos" },
        { id = "vetement",  label = "Vêtements" },
        { id = "masque",    label = "Masques" },
        { id = "arme",      label = "Armes" },
    }
    local typeCombo = vgui.Create("DComboBox", sidebar)
    typeCombo:SetPos(marge, Scale(266))
    typeCombo:SetSize(sbW - marge * 2, Scale(36))
    typeCombo:SetFont("ArkHDV_Corps")
    typeCombo:SetTextColor(COL_WHITE)
    typeCombo:SetSortItems(false)
    for _, t in ipairs(TYPES) do
        typeCombo:AddChoice(t.label, t.id, t.id == (ArkHDV.Filtres.slot or ""))
    end
    typeCombo.Paint = function(self, w, h)
        draw.RoundedBox(5, 0, 0, w, h, _CP[1])
        surface.SetDrawColor(COL_GRAY_DARK)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end
    typeCombo.OnSelect = function(self, _, _, data)
        ArkHDV.Filtres.slot = data or ""
        AppliquerFiltres()
    end

    -- Fourchette de prix. Débit modéré : on n'interroge le serveur que 0,8 s
    -- après la dernière frappe, pas à chaque chiffre tapé.
    local function ChampPrix(x, indicatif, cle)
        local e = vgui.Create("DTextEntry", sidebar)
        e:SetPos(x, Scale(358))
        e:SetSize((sbW - marge * 2 - Scale(10)) / 2, Scale(34))
        e:SetFont("ArkHDV_Corps")
        e:SetNumeric(true)
        e:SetPaintBackground(false)
        e:SetCursorColor(COL_GOLD)
        local v = tonumber(ArkHDV.Filtres[cle]) or 0
        e:SetText(v > 0 and tostring(v) or "")
        e.focusLerp = 0
        e.Paint = function(self, w, h)
            self.focusLerp = Lerp(FrameTime() * 10, self.focusLerp, self:IsEditing() and 1 or 0)
            draw.RoundedBox(5, 0, 0, w, h, _CP[1])
            surface.SetDrawColor(LerpColor(self.focusLerp, COL_GRAY_DARK, COL_GOLD))
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            if self:GetText() == "" and not self:IsEditing() then
                draw.SimpleText(indicatif, "ArkHDV_Petit", w / 2, h / 2, COL_GRAY, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            self:DrawTextEntryText(COL_WHITE, COL_GOLD, COL_WHITE)
        end
        e._der = 0
        e.OnChange = function(self)
            ArkHDV.Filtres[cle] = tonumber(self:GetValue()) or 0
            self._der = CurTime()
            -- La génération est capturée AUSSI : si un autre filtre est appliqué
            -- pendant le débounce, la valeur du prix est déjà partie avec lui —
            -- redemander à l'identique brûlerait la fenêtre d'anti-spam.
            local t, g = self._der, ArkHDV._gen or 0
            timer.Simple(0.8, function()
                if IsValid(self) and self._der == t and (ArkHDV._gen or 0) == g then
                    AppliquerFiltres()
                end
            end)
        end
        return e
    end
    ChampPrix(marge, "Min.", "prixMin")
    ChampPrix(marge + (sbW - marge * 2 - Scale(10)) / 2 + Scale(10), "Max.", "prixMax")

    local reset = vgui.Create("DButton", sidebar)
    reset:SetPos(marge, sbH - Scale(48))
    reset:SetSize(sbW - marge * 2, Scale(34))
    reset:SetText("")
    reset.lerp = 0
    reset.Paint = function(self, w, h)
        self.lerp = Lerp(FrameTime() * 10, self.lerp, self:IsHovered() and 1 or 0)
        draw.RoundedBox(5, 0, 0, w, h, Color(0, 0, 0, Lerp(self.lerp, 120, 200)))
        surface.SetDrawColor(LerpColor(self.lerp, COL_GRAY_DARK, COL_GOLD))
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText("↺  RÉINITIALISER LES FILTRES", "ArkHDV_Petit", w / 2, h / 2,
            LerpColor(self.lerp, COL_GRAY, COL_GOLD_VIF), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    reset.DoClick = function()
        surface.PlaySound("ark_sound/ark_click.wav")
        ArkHDV.Filtres = { raretes = {}, slot = "", prixMin = 0, prixMax = 0 }
        ArkHDV.SearchText = ""
        ArkHDV.SelectedCategory = "all"
        AppliquerFiltres()
        -- Ici on reconstruit VRAIMENT : la sidebar elle-même doit revenir vierge.
        ArkHDV.RefreshCurrentView()
    end

    -- ── Barre de contrôle, à droite de la sidebar ──────────────────────────
    local ctrlX = sbX + sbW + Scale(12)
    local ctrlY = select(2, CalcPos(0, 290))
    local ctrlW = CalcSize(1600, 0) - sbW - Scale(12)
    local ctrlH = select(2, CalcSize(0, 42))

    local ctrlPanel = vgui.Create("DPanel", parent)
    ctrlPanel:SetPos(ctrlX, ctrlY)
    ctrlPanel:SetSize(ctrlW, ctrlH)
    ctrlPanel:SetZPos(10)
    ctrlPanel.Paint = function() end

    local searchW = CalcSize(210, 0)
    local searchBar = vgui.Create("DTextEntry", ctrlPanel)
    searchBar:SetPos(0, 0)
    searchBar:SetSize(searchW, ctrlH)
    searchBar:SetFont("ArkHDV_Corps")
    searchBar:SetTextColor(COL_WHITE)
    searchBar:SetCursorColor(COL_GOLD)
    searchBar:SetPaintBackground(false)
    searchBar:SetText(ArkHDV.SearchText or "")

    searchBar.focusLerp = 0
    searchBar.Paint = function(self, w, h)
        local ft = FrameTime() * 10
        self.focusLerp = Lerp(ft, self.focusLerp, self:IsEditing() and 1 or 0)

        draw.RoundedBox(6, 0, 0, w, h, _CP[2])
        surface.SetDrawColor(LerpColor(self.focusLerp, COL_GRAY_DARK, COL_GOLD))
        surface.DrawOutlinedRect(0, 0, w, h, 1)

        surface.SetDrawColor(255, 255, 255, 130)
        surface.SetMaterial(ico_loupe)
        surface.DrawTexturedRect(w - Scale(26), h / 2 - Scale(8), Scale(16), Scale(16))

        if self:GetText() == "" and not self:IsEditing() then
            draw.SimpleText("Rechercher un objet...", "ArkHDV_Corps", Scale(12), h / 2, COL_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        self:DrawTextEntryText(COL_WHITE, COL_GOLD, COL_WHITE)
    end

    searchBar._lastChange = 0
    searchBar.OnChange = function(self)
        ArkHDV.SearchText = self:GetValue()
        self._lastChange = CurTime()
        local t, g = self._lastChange, ArkHDV._gen or 0
        timer.Simple(0.5, function()
            if IsValid(self) and self._lastChange == t and (ArkHDV._gen or 0) == g then
                AppliquerFiltres()
            end
        end)
    end

    local catX = searchW + Scale(12)
    local catBtnW = CalcSize(112, 0)

    for _, cat in ipairs(ArkHDV.Categories) do
        local btn = vgui.Create("DButton", ctrlPanel)
        btn:SetPos(catX, 0)
        btn:SetSize(catBtnW, ctrlH)
        btn:SetText("")
        btn.lerp = 0

        -- Pastilles bordées : l'or plein est réservé à la catégorie ACTIVE.
        btn.Paint = function(self, w, h)
            local isSel = (ArkHDV.SelectedCategory == cat.id)
            local ft = FrameTime() * 10
            self.lerp = Lerp(ft, self.lerp, (isSel and 1) or (self:IsHovered() and 0.35) or 0)

            if isSel then
                draw.RoundedBox(5, 0, 0, w, h, COL_GOLD)
            else
                draw.RoundedBox(5, 0, 0, w, h, Color(0, 0, 0, 120 + 60 * self.lerp))
                surface.SetDrawColor(LerpColor(self.lerp, COL_GRAY_DARK, COL_GOLD_DIM))
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end

            local textCol = isSel and Color(20, 16, 8) or LerpColor(self.lerp, COL_GRAY, COL_WHITE)
            draw.SimpleText(string.upper(cat.label), "ArkHDV_Petit", w / 2, h / 2, textCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        btn.DoClick = function()
            surface.PlaySound("ark_sound/ark_click.wav")
            ArkHDV.SelectedCategory = cat.id
            AppliquerFiltres()
        end

        catX = catX + catBtnW + Scale(4)
    end

    local sortX = catX + Scale(12)
    local sortW = CalcSize(168, 0)

    local sortCombo = vgui.Create("DComboBox", ctrlPanel)
    sortCombo:SetPos(sortX, 0)
    sortCombo:SetSize(sortW, ctrlH)
    sortCombo:SetFont("ArkHDV_Corps")
    sortCombo:SetTextColor(COL_WHITE)
    sortCombo:SetSortItems(false)
    sortCombo:SetValue("Tri...")

    for _, mode in ipairs(ArkHDV.SortModes) do
        sortCombo:AddChoice(mode.label, mode.id)
        if mode.id == ArkHDV.SelectedSort then
            sortCombo:SetValue(mode.label)
        end
    end

    sortCombo.Paint = function(self, w, h)
        draw.RoundedBox(5, 0, 0, w, h, _CP[2])
        surface.SetDrawColor(COL_GRAY_DARK)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end

    sortCombo.OnSelect = function(self, index, value, data)
        ArkHDV.SelectedSort = data
        AppliquerFiltres()
    end

    local refreshX = sortX + sortW + Scale(8)
    local refreshBtn = vgui.Create("DButton", ctrlPanel)
    refreshBtn:SetPos(refreshX, 0)
    refreshBtn:SetSize(ctrlH, ctrlH)
    refreshBtn:SetText("")
    refreshBtn.lerp = 0
    refreshBtn.Paint = function(self, w, h)
        self.lerp = Lerp(FrameTime() * 10, self.lerp, self:IsHovered() and 1 or 0)
        draw.RoundedBox(5, 0, 0, w, h, Color(0, 0, 0, 120 + 80 * self.lerp))
        surface.SetDrawColor(LerpColor(self.lerp, COL_GRAY_DARK, COL_GOLD))
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        local iconCol = LerpColor(self.lerp, COL_GRAY, COL_GOLD_VIF)
        draw.SimpleText("↻", "ArkHDV_TitrePetit", w / 2, h / 2, iconCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    refreshBtn.DoClick = function()
        surface.PlaySound("ark_sound/ark_click.wav")
        AppliquerFiltres()
    end

    -- Compteur de progression du chargement, a droite de la barre.
    --
    -- Il remplace la pagination : plus de pages a cliquer, on descend et la
    -- suite arrive. Sans ce repere, rien ne distinguerait « tout est charge »
    -- de « il en reste, continue ».
    local compteur = vgui.Create("DLabel", ctrlPanel)
    -- Position en base ScrW comme le reste de la barre : en Scale (base ScrH),
    -- le compteur remontait sous le bouton refresh sur les écrans 16:10 et 4:3.
    compteur:SetPos(ctrlW - CalcSize(150, 0), 0)
    compteur:SetSize(CalcSize(144, 0), ctrlH)
    compteur:SetFont("ArkHDV_Petit")
    compteur:SetContentAlignment(6)
    compteur.Think = function(self)
        local charge = #(ArkHDV.ClientData.Listings or {})
        local total  = ArkHDV.ClientData.TotalCount or 0
        if total == 0 then
            -- Marché vide : « 0 / 0 — descends pour la suite » au-dessus de
            -- « Aucune annonce trouvée » serait un mensonge.
            self:SetText("")
        elseif ArkHDV._chargement then
            self:SetTextColor(COL_GOLD)
            self:SetText("chargement…")
        elseif charge >= total then
            self:SetTextColor(COL_GRAY)
            self:SetText(total .. " annonces")
        else
            self:SetTextColor(COL_WHITE_DIM)
            self:SetText(charge .. " / " .. total .. "  ▼")
        end
    end

    local gridX = ctrlX
    local gridY = select(2, CalcPos(0, 348))
    local gridW = ctrlW
    local gridH = select(2, CalcSize(0, 555))

    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:SetPos(gridX, gridY)
    scroll:SetSize(gridW, gridH)
    scroll:SetZPos(5)

    local vbar = scroll:GetVBar()
    vbar:SetWide(Scale(5))
    function vbar:Paint(w, h) draw.RoundedBox(3, 0, 0, w, h, _CP[3]) end
    function vbar.btnUp:Paint() end
    function vbar.btnDown:Paint() end
    function vbar.btnGrip:Paint(w, h) draw.RoundedBox(3, 0, 0, w, h, COL_GOLD_DIM) end

    -- 4 colonnes de cartes larges : la maquette respire, l'ancien damier de
    -- 5 colonnes tassait tout.
    local cols = 4
    local cardW = math.floor(gridW / cols) - Scale(8)
    local cardH = Scale(178)

    -- La grille est reconstructible SANS toucher au reste de la vue : changer
    -- un filtre remplace les cartes mais laisse vivre la sidebar — et donc le
    -- champ de prix dans lequel le joueur est en train de taper.
    local function RemplirGrille(listings)
        if IsValid(ArkHDV._grille) then ArkHDV._grille:Remove() end
        if IsValid(ArkHDV._vide) then ArkHDV._vide:Remove() end

        local grid = vgui.Create("DGrid", scroll)
        grid:SetCols(cols)
        grid:SetColWide(cardW + Scale(8))
        grid:SetRowHeight(cardH + Scale(8))
        ArkHDV._grille = grid

        if #listings == 0 then
            local emptyPanel = vgui.Create("DPanel", scroll)
            emptyPanel:SetSize(gridW, Scale(250))
            emptyPanel:SetPos(0, gridH / 2 - Scale(125))
            emptyPanel.fadeIn = 0
            emptyPanel.Paint = function(self, w, h)
                self.fadeIn = Lerp(FrameTime() * 4, self.fadeIn, 1)
                local a = 255 * self.fadeIn
                draw.SimpleText("Aucune annonce trouvée", "ArkHDV_TitrePetit",
                    w / 2, h / 2 - Scale(15), Color(COL_GRAY.r, COL_GRAY.g, COL_GRAY.b, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText("Modifiez vos filtres ou revenez plus tard", "ArkHDV_Corps",
                    w / 2, h / 2 + Scale(15), Color(COL_GRAY.r, COL_GRAY.g, COL_GRAY.b, a * 0.6), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            ArkHDV._vide = emptyPanel
        else
            for _, listing in ipairs(listings) do
                local card = ArkHDV.CreateListingCard(grid, cardW, cardH, listing, false)
                grid:AddItem(card)
            end
        end

        grid:InvalidateLayout(true)
        scroll:InvalidateLayout(true)
    end

    RemplirGrille(ArkHDV.ClientData.Listings or {})

    -- ── Defilement infini ──────────────────────────────────────────────────
    ArkHDV._defil    = scroll
    ArkHDV._carteW   = cardW
    ArkHDV._carteH   = cardH

    function ArkHDV.AjouterCartes(nouvelles)
        if not IsValid(ArkHDV._grille) then return end
        for _, listing in ipairs(nouvelles or {}) do
            local card = ArkHDV.CreateListingCard(ArkHDV._grille,
                ArkHDV._carteW, ArkHDV._carteH, listing, false)
            ArkHDV._grille:AddItem(card)
        end
        ArkHDV._grille:InvalidateLayout(true)
        if IsValid(ArkHDV._defil) then ArkHDV._defil:InvalidateLayout(true) end
    end

    -- Remplacement complet (page 1 reçue après un changement de filtre).
    -- Rend faux si la vue n'est plus là — l'appelant retombe alors sur la
    -- reconstruction totale.
    function ArkHDV.RemplacerCartes(listings)
        if ArkHDV.SubView ~= "marche" then return false end
        if not IsValid(scroll) then return false end
        RemplirGrille(listings or {})
        scroll:GetVBar():SetScroll(0)
        return true
    end

    -- Declenchement une demi-hauteur avant le bas : la page suivante a le temps
    -- d'arriver pendant que le joueur finit de lire la precedente, il ne voit
    -- jamais de vide.
    scroll.Think = function(self)
        if ArkHDV.SubView ~= "marche" then return end
        if ArkHDV._chargement then return end
        if ArkHDV.ClientData.Epuise then return end

        local charge = #(ArkHDV.ClientData.Listings or {})
        local total  = ArkHDV.ClientData.TotalCount or 0
        if charge == 0 or charge >= total then return end

        local barre = self:GetVBar()
        if not IsValid(barre) or not barre.Enabled then return end
        if barre.CanvasSize <= 0 then return end

        if barre:GetScroll() + self:GetTall() * 1.5 < barre.CanvasSize then return end

        -- On avance a partir de la DERNIERE page recue, pas d'un calcul base sur
        -- le nombre d'annonces affichees : le dedoublonnage peut en retirer, et
        -- le compte resterait alors bloque sur la meme page indefiniment.
        ArkHDV.RequestListings((ArkHDV.ClientData.CurrentPage or 1) + 1)
    end
end

function ArkHDV.CreateListingCard(parent, w, h, listing, isMyListing)
    local card = vgui.Create("DButton", parent)
    card:SetSize(w, h)
    card:SetText("")

    local cfg = ArkItemConfig and ArkItemConfig[listing.item_id]
    local itemName = cfg and cfg.name or listing.item_id
    local rarity = cfg and cfg.rarity or "commun"
    local rarityCol = ArkHDV.RarityColors[rarity] or COL_GRAY
    local tier = RARETE_TIER[rarity] or "T1"

    -- Le tier vit dans la pastille du coin : le répéter dans le nom serait
    -- redondant, et sa place libérée évite de tronquer les noms longs.
    local displayName = string.upper((string.gsub(itemName, "%s+T[1-4]$", "")))

    card.hoverLerp = 0

    card.Paint = function(self, cw, ch)
        local ft = FrameTime() * 10
        self.hoverLerp = Lerp(ft, self.hoverLerp, self:IsHovered() and 1 or 0)

        -- Fond en dégradé vertical : la teinte de rareté n'apparaît que dans le
        -- liseré, la pastille et le nom — jamais en aplat sur le contenu.
        draw.RoundedBox(8, 0, 0, cw, ch, COL_BG_CARD2)
        surface.SetDrawColor(COL_BG_CARD.r + 10, COL_BG_CARD.g + 8, COL_BG_CARD.b + 5,
            Lerp(self.hoverLerp, 200, 255))
        surface.SetMaterial(mat_degrade)
        surface.DrawTexturedRect(1, 1, cw - 2, math.floor(ch * 0.6))

        if self.hoverLerp > 0.05 then
            DrawGlow(0, 0, cw, ch, Color(rarityCol.r, rarityCol.g, rarityCol.b, 45 * self.hoverLerp), 4)
        end

        local borderA = Lerp(self.hoverLerp, 90, 220)
        surface.SetDrawColor(rarityCol.r, rarityCol.g, rarityCol.b, borderA)
        surface.DrawOutlinedRect(0, 0, cw, ch, 1)

        -- Pastille de tier, coin haut droit.
        local chipW, chipH = Scale(38), Scale(22)
        draw.RoundedBoxEx(6, cw - chipW, 0, chipW, chipH,
            Color(rarityCol.r * 0.55, rarityCol.g * 0.55, rarityCol.b * 0.55, 235),
            false, true, true, false)
        draw.SimpleText(tier, "ArkHDV_Petit", cw - chipW / 2, chipH / 2 - Scale(1),
            COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- Cadre de l'icône.
        local iconSize = Scale(56)
        local iconX, iconY = Scale(12), Scale(14)
        draw.RoundedBox(6, iconX - Scale(2), iconY - Scale(2), iconSize + Scale(4), iconSize + Scale(4), _CP[2])
        surface.SetDrawColor(rarityCol.r, rarityCol.g, rarityCol.b, 70)
        surface.DrawOutlinedRect(iconX - Scale(2), iconY - Scale(2), iconSize + Scale(4), iconSize + Scale(4), 1)

        local textX = iconX + iconSize + Scale(12)
        -- L'étoile favori vit entre le nom et la pastille de tier : la largeur
        -- utile du nom doit la compter, sinon un nom long passe dessous.
        local reserve = chipW + Scale(8)
        if not isMyListing and ArkHDV.Config.FAVORITES_ENABLED then
            reserve = Scale(78)
        end
        local textMaxW = cw - textX - reserve

        -- Nom, tronqué au mot près sur la largeur disponible.
        local nom = displayName
        surface.SetFont("ArkHDV_Nom")
        if surface.GetTextSize(nom) > textMaxW then
            while surface.GetTextSize(nom .. "...") > textMaxW and #nom > 3 do
                nom = string.sub(nom, 1, #nom - 1)
            end
            nom = nom .. "..."
        end
        draw.SimpleText(nom, "ArkHDV_Nom", textX, Scale(12), rarityCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        -- Prix : pièce d'or dessinée + montant.
        local py = Scale(44)
        local r = Scale(8)
        draw.RoundedBox(r, textX, py + Scale(2), r * 2, r * 2, COL_GOLD_VIF)
        draw.RoundedBox(r - Scale(2), textX + Scale(2), py + Scale(4), r * 2 - Scale(4), r * 2 - Scale(4), _CP[4])
        local prixTxt = ArkHDV.FormatPrice(listing.price) .. " ryos"
        draw.SimpleText(prixTxt, "ArkHDV_Prix", textX + r * 2 + Scale(6), py + r,
            COL_GOLD_VIF, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        -- Écart au marché, à droite du prix.
        if not isMyListing and ArkHDV.Config.MARKET_STATS_ENABLED then
            local stats = ArkHDV.ClientData.Stats[listing.item_id]
            if stats and stats.avg_price > 0 then
                local unitPrice = listing.price / math.max(1, listing.amount)
                local diffPct = math.floor(((unitPrice - stats.avg_price) / stats.avg_price) * 100)
                local indicator, indicatorCol
                if diffPct <= -10 then
                    indicator, indicatorCol = "▼" .. math.abs(diffPct) .. "%", COL_GREEN
                elseif diffPct >= 10 then
                    indicator, indicatorCol = "▲" .. diffPct .. "%", COL_RED
                else
                    indicator, indicatorCol = "≈ moy.", COL_GRAY
                end
                surface.SetFont("ArkHDV_Prix")
                local pw = surface.GetTextSize(prixTxt)
                draw.SimpleText(indicator, "ArkHDV_Mini", textX + r * 2 + Scale(6) + pw + Scale(8), py + r,
                    indicatorCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end

        if listing.amount > 1 then
            draw.SimpleText("x" .. listing.amount, "ArkHDV_Petit", iconX + iconSize - Scale(2),
                iconY + iconSize - Scale(2), COL_WHITE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        end

        -- Deux lignes de métadonnées avec leurs icônes : vendeur, ancienneté.
        if not isMyListing then
            surface.SetDrawColor(255, 255, 255, 130)
            surface.SetMaterial(ico_user)
            surface.DrawTexturedRect(textX, Scale(78), Scale(16), Scale(16))
            draw.SimpleText(listing.char_name or "???", "ArkHDV_Petit", textX + Scale(22), Scale(78) + Scale(8),
                COL_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            if listing.created_at and listing.created_at > 0 then
                surface.SetDrawColor(255, 255, 255, 130)
                surface.SetMaterial(ico_temps)
                surface.DrawTexturedRect(textX, Scale(104), Scale(16), Scale(16))
                local age = ArkHDV.FormatTimeAgo(listing.created_at)
                draw.SimpleText(age == "A l'instant" and age or ("Il y a " .. age), "ArkHDV_Petit",
                    textX + Scale(22), Scale(104) + Scale(8), COL_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            if ArkHDV.Config.FAVORITES_ENABLED then
                local isFav = ArkHDV.ClientData.Favorites[listing.item_id] ~= nil
                local starA = isFav and 255 or Lerp(self.hoverLerp, 0, 140)
                if starA > 1 then
                    local starCol = isFav and Color(COL_GOLD_VIF.r, COL_GOLD_VIF.g, COL_GOLD_VIF.b, starA)
                        or Color(180, 175, 160, starA)
                    draw.SimpleText(isFav and "★" or "☆", "ArkHDV_TitrePetit",
                        cw - chipW - Scale(10), Scale(2), starCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
                end
            end
        end

        if isMyListing then
            local statut, statutCol
            if listing.expired then
                statut, statutCol = "EXPIRÉ", COL_ORANGE
            elseif listing.is_sold and not listing.collected then
                statut, statutCol = "VENDU", COL_SOLD
            elseif listing.cancelled then
                statut, statutCol = "ANNULÉ", COL_RED
            else
                local remaining = (listing.expires_at or 0) > 0 and (listing.expires_at - os.time()) or 0
                local timeStr = remaining > 0 and ArkHDV.FormatTimeRemaining(remaining) or ""
                statut = timeStr ~= "" and ("En vente — " .. timeStr) or "En vente"
                statutCol = COL_GRAY
            end
            surface.SetDrawColor(255, 255, 255, 130)
            surface.SetMaterial(ico_temps)
            surface.DrawTexturedRect(textX, Scale(78), Scale(16), Scale(16))
            draw.SimpleText(statut, "ArkHDV_Petit", textX + Scale(22), Scale(78) + Scale(8),
                statutCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local iconSize = Scale(56)
    local iconX, iconY = Scale(12), Scale(14)
    local iconRendered = false

    local iconStem = (cfg and cfg.icon and cfg.icon ~= "") and cfg.icon
        or ((ArkItem_GetIconStem and ArkItem_GetIconStem(listing.item_id)) or ("ark_entities/" .. listing.item_id))
    local matKey = iconStem .. ".vmt"
    local iconMat = Material(matKey, "smooth noclamp")
    if iconMat:IsError() then
        matKey = iconStem .. ".png"
        iconMat = Material(matKey, "smooth noclamp")
    end

    if not iconMat:IsError() then
        local icon = vgui.Create("DImage", card)
        icon:SetPos(iconX, iconY)
        icon:SetSize(iconSize, iconSize)
        icon:SetMaterial(iconMat)
        icon:SetMouseInputEnabled(false)
        icon:SetZPos(1)
        iconRendered = true
    end

    if not iconRendered and cfg and cfg.model then
        local mdl = vgui.Create("DModelPanel", card)
        mdl:SetPos(iconX, iconY)
        mdl:SetSize(iconSize, iconSize)
        mdl:SetModel(cfg.model)
        mdl:SetFOV(45)
        mdl:SetMouseInputEnabled(false)
        mdl._BoundsReady = false

        function mdl:LayoutEntity(ent)
            if not IsValid(ent) then return end
            if not self._BoundsReady then
                local mn, mx = ent:GetRenderBounds()
                local size = mx - mn
                local maxDim = math.max(size.x, size.y, size.z)
                if maxDim > 1 then
                    local center = (mn + mx) / 2
                    self:SetCamPos(center + Vector(maxDim, maxDim, maxDim * 0.5))
                    self:SetLookAt(center)
                    self._BoundsReady = true
                end
            end
            ent:SetAngles(Angle(0, RealTime() * 20 % 360, 0))
        end
    end

    if not isMyListing and ArkHDV.Config.FAVORITES_ENABLED then
        local favBtn = vgui.Create("DButton", card)
        -- Décalé du bord droit : la pastille de tier occupe le coin.
        favBtn:SetPos(w - Scale(72), Scale(2))
        favBtn:SetSize(Scale(26), Scale(26))
        favBtn:SetText("")
        favBtn:SetZPos(20)
        favBtn.Paint = function() end
        favBtn.DoClick = function()
            surface.PlaySound("ark_sound/ark_click.wav")
            ArkHDV.SendToggleFavorite(listing.item_id)
        end
    end

    local actionH = Scale(32)
    local actionY = h - actionH - Scale(8)
    local actionPad = Scale(10)

    if isMyListing then
        if listing.is_sold and not listing.collected then
            ArkHDV.CreateActionButton(card, actionPad, actionY, w - actionPad * 2, actionH,
                "Récupérer " .. ArkHDV.FormatPrice(listing.price) .. " ryos", COL_GREEN, function()
                    ArkHDV.SendCollectMoney(listing.id)
                end, ico_panier)
        elseif not listing.is_sold and not listing.cancelled and not listing.expired then
            ArkHDV.CreateActionButton(card, actionPad, actionY, w - actionPad * 2, actionH,
                "Annuler", COL_RED, function()
                    ArkHDV.ShowConfirmPopup("Annuler cette annonce ?\nLa taxe ne sera pas remboursee.", function()
                        ArkHDV.SendCancelListing(listing.id)
                    end)
                end)
        end
    else
        local ply = LocalPlayer()
        local isOwn = (listing.char_id == (ply.ark_char_id or -1))

        if isOwn then
            local lbl = vgui.Create("DPanel", card)
            lbl:SetPos(actionPad, actionY)
            lbl:SetSize(w - actionPad * 2, actionH)
            lbl.Paint = function(self, bw, bh)
                draw.RoundedBox(5, 0, 0, bw, bh, _CP[5])
                surface.SetDrawColor(COL_GRAY_DARK)
                surface.DrawOutlinedRect(0, 0, bw, bh, 1)
                draw.SimpleText("VOTRE ANNONCE", "ArkHDV_Bouton", bw / 2, bh / 2, COL_GRAY, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        else

            local isVetement = cfg and cfg.equipable == "vetement" and cfg.model and ArkHDV.Config.PREVIEW_ENABLED

            if isVetement then

                local halfW = math.floor((w - actionPad * 2 - Scale(6)) / 2)

                ArkHDV.CreateActionButton(card, actionPad, actionY, halfW, actionH,
                    "Tester", COL_GOLD, function()
                        ArkHDV.SendPreviewItem(listing.item_id)
                        if ArkInventory and ArkInventory.CloseMenu then
                            ArkInventory.CloseMenu()
                        end
                    end)

                ArkHDV.CreateActionButton(card, actionPad + halfW + Scale(6), actionY, halfW, actionH,
                    "Acheter", COL_GREEN, function()
                        ArkHDV.ShowConfirmPopup("Acheter " .. itemName .. " pour " .. ArkHDV.FormatPrice(listing.price) .. " ryos ?", function()
                            ArkHDV.SendBuyItem(listing.id)
                        end)
                    end, ico_panier)
            else
                ArkHDV.CreateActionButton(card, actionPad, actionY, w - actionPad * 2, actionH,
                    "Acheter", COL_GREEN, function()
                        ArkHDV.ShowConfirmPopup("Acheter " .. itemName .. " pour " .. ArkHDV.FormatPrice(listing.price) .. " ryos ?", function()
                            ArkHDV.SendBuyItem(listing.id)
                        end)
                    end, ico_panier)
            end
        end
    end

    if ArkHDV.Config.TOOLTIP_ENABLED then
        card.OnCursorEntered = function(self)
            local x, y = self:LocalToScreen(self:GetWide(), 0)
            -- L'annonce est passee a l'infobulle : elle y ajoute le prix demande,
            -- l'ecart avec la valeur de reference, le vendeur et l'expiration.
            ArkHDV.ShowTooltip(self, listing.item_id, x, y, listing)
            if ArkHDV.Config.MARKET_STATS_ENABLED and not ArkHDV.ClientData.Stats[listing.item_id] then
                ArkHDV.RequestStats(listing.item_id)
            end
        end
        card.OnCursorExited = function(self)
            ArkHDV.HideTooltip(self)
        end
    end

    return card
end

-- Bouton d'action des cartes : fond sombre teinté + liseré, texte clair en
-- Chinese Rocks. L'ancien pavé de couleur pleine jurait avec le reste ; ici la
-- couleur ne sature qu'au survol.
function ArkHDV.CreateActionButton(parent, x, y, w, h, text, col, onClick, icone)
    local btn = vgui.Create("DButton", parent)
    btn:SetPos(x, y)
    btn:SetSize(w, h)
    btn:SetText("")
    btn.lerp = 0

    local label = string.upper(text)

    btn.Paint = function(self, bw, bh)
        self.lerp = Lerp(FrameTime() * 10, self.lerp, self:IsHovered() and 1 or 0)

        local t = self.lerp
        draw.RoundedBox(5, 0, 0, bw, bh,
            Color(Lerp(t, col.r * 0.14, col.r * 0.30),
                  Lerp(t, col.g * 0.14, col.g * 0.30),
                  Lerp(t, col.b * 0.14, col.b * 0.30), 240))
        surface.SetDrawColor(col.r, col.g, col.b, Lerp(t, 120, 255))
        surface.DrawOutlinedRect(0, 0, bw, bh, 1)

        local texteCol = Color(
            math.min(255, col.r + 90), math.min(255, col.g + 90), math.min(255, col.b + 90),
            Lerp(t, 220, 255))

        surface.SetFont("ArkHDV_Bouton")
        local tw = surface.GetTextSize(label)
        local total = tw + (icone and Scale(22) or 0)
        local tx = bw / 2 - total / 2

        if icone then
            surface.SetDrawColor(255, 255, 255, Lerp(t, 170, 255))
            surface.SetMaterial(icone)
            surface.DrawTexturedRect(tx, bh / 2 - Scale(8), Scale(16), Scale(16))
            tx = tx + Scale(22)
        end
        draw.SimpleText(label, "ArkHDV_Bouton", tx, bh / 2, texteCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    btn.DoClick = function()
        surface.PlaySound("ark_sound/ark_click.wav")
        if onClick then onClick() end
    end

    return btn
end

function ArkHDV.DrawMyListingsView(parent)
    local gridX, gridY = CalcPos(149, 300)
    local gridW, gridH = CalcSize(1600, 610)

    local hasUncollected = false
    local uncollectedTotal = 0
    for _, listing in ipairs(ArkHDV.ClientData.MyListings or {}) do
        if listing.is_sold and not listing.collected then
            hasUncollected = true
            uncollectedTotal = uncollectedTotal + listing.price
        end
    end

    if hasUncollected and ArkHDV.Config.COLLECT_ALL_ENABLED then
        local caBtnW = CalcSize(340, 0)
        local caBtn = vgui.Create("DButton", parent)
        caBtn:SetPos(gridX + gridW - caBtnW, gridY - Scale(48))
        caBtn:SetSize(caBtnW, Scale(40))
        caBtn:SetText("")
        caBtn:SetZPos(10)
        caBtn.lerp = 0
        caBtn.pulse = 0

        caBtn.Paint = function(self, w, h)
            local ft = FrameTime()
            self.lerp = Lerp(ft * 10, self.lerp, self:IsHovered() and 1 or 0)
            self.pulse = self.pulse + ft * 2
            local pulseA = 10 + math.sin(self.pulse) * 8

            local bgCol = LerpColor(self.lerp, Color(COL_GREEN.r, COL_GREEN.g, COL_GREEN.b, 180), Color(COL_GREEN.r, COL_GREEN.g, COL_GREEN.b, 240))
            draw.RoundedBox(8, 0, 0, w, h, bgCol)

            DrawGlow(0, 0, w, h, Color(COL_GREEN.r, COL_GREEN.g, COL_GREEN.b, pulseA), 4)

            draw.SimpleText("Collecter Tout — " .. ArkHDV.FormatPrice(uncollectedTotal) .. " ryos",
                "ArkInventory_Trebuchet18", w / 2, h / 2, COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        caBtn.DoClick = function()
            surface.PlaySound("ark_sound/ark_click.wav")
            ArkHDV.ShowConfirmPopup("Collecter tous les ryos en attente ?\nTotal : " .. ArkHDV.FormatPrice(uncollectedTotal) .. " ryos", function()
                ArkHDV.SendCollectAll()
            end)
        end
    end

    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:SetPos(gridX, gridY)
    scroll:SetSize(gridW, gridH)
    scroll:SetZPos(5)

    local vbar = scroll:GetVBar()
    vbar:SetWide(Scale(5))
    function vbar:Paint(w, h) draw.RoundedBox(3, 0, 0, w, h, _CP[6]) end
    function vbar.btnUp:Paint() end
    function vbar.btnDown:Paint() end
    function vbar.btnGrip:Paint(w, h) draw.RoundedBox(3, 0, 0, w, h, _CP[7]) end

    local listings = ArkHDV.ClientData.MyListings or {}

    if #listings == 0 then
        local emptyPanel = vgui.Create("DPanel", scroll)
        emptyPanel:SetSize(gridW, Scale(250))
        emptyPanel:SetPos(0, gridH / 2 - Scale(125))
        emptyPanel.fadeIn = 0
        emptyPanel.Paint = function(self, w, h)
            self.fadeIn = Lerp(FrameTime() * 4, self.fadeIn, 1)
            local a = 255 * self.fadeIn
            draw.SimpleText("Aucune annonce en cours", "ArkInventory_Trebuchet24",
                w / 2, h / 2 - Scale(15), Color(140, 145, 155, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Allez dans l'onglet Vendre pour mettre des items en vente", "ArkInventory_Trebuchet18",
                w / 2, h / 2 + Scale(15), Color(90, 95, 105, a * 0.7), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    else
        -- Mêmes proportions que le marché : 4 colonnes, cartes hautes.
        local cols = 4
        local cardW = math.floor(gridW / cols) - Scale(8)
        local cardH = Scale(178)

        local grid = vgui.Create("DGrid", scroll)
        grid:SetCols(cols)
        grid:SetColWide(cardW + Scale(8))
        grid:SetRowHeight(cardH + Scale(8))

        for _, listing in ipairs(listings) do
            local card = ArkHDV.CreateListingCard(grid, cardW, cardH, listing, true)
            grid:AddItem(card)
        end
    end
end

function ArkHDV.DrawSellView(parent)
    local gridX, gridY = CalcPos(149, 300)
    local gridW, gridH = CalcSize(1600, 610)

    local infoLabel = vgui.Create("DLabel", parent)
    infoLabel:SetPos(gridX, gridY - Scale(25))
    infoLabel:SetFont("ArkInventory_Trebuchet18")
    infoLabel:SetTextColor(COL_GOLD)
    infoLabel:SetText("Cliquez sur un item de votre sac pour le mettre en vente")
    infoLabel:SizeToContents()
    infoLabel:SetZPos(10)

    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:SetPos(gridX, gridY)
    scroll:SetSize(gridW, gridH)
    scroll:SetZPos(5)

    local vbar = scroll:GetVBar()
    vbar:SetWide(Scale(5))
    function vbar:Paint(w, h) draw.RoundedBox(3, 0, 0, w, h, _CP[6]) end
    function vbar.btnUp:Paint() end
    function vbar.btnDown:Paint() end
    function vbar.btnGrip:Paint(w, h) draw.RoundedBox(3, 0, 0, w, h, _CP[7]) end

    local inv = ArkInventory.GetClientInventory and ArkInventory.GetClientInventory() or {}
    local bag = inv.bag or {}

    local cols = 5
    local slotW = math.floor(gridW / cols) - Scale(8)
    local _, slotH = CalcSize(0, 125)

    local grid = vgui.Create("DGrid", scroll)
    grid:SetCols(cols)
    grid:SetColWide(slotW + Scale(8))
    grid:SetRowHeight(slotH + Scale(8))

    local sortedSlots = {}
    for slotID, data in pairs(bag) do
        if data and data.item then
            table.insert(sortedSlots, { slot = slotID, item = data.item, qty = data.qty or 1 })
        end
    end
    table.sort(sortedSlots, function(a, b) return a.slot < b.slot end)

    local hasItems = false
    for _, slotInfo in ipairs(sortedSlots) do
        local cfg = ArkItemConfig and ArkItemConfig[slotInfo.item]
        if not cfg then continue end
        -- ArkInventory.IsBoutiqueItem est definie dans un fichier `sv_` : nil ici.
        -- Les objets de boutique s'affichaient donc dans la liste de mise en
        -- vente, alors que sv_hdv_core.lua:92 les refuse a l'envoi.
        -- EstLieLocal : l'objet verrouille, ou l'exemplaire achete en boutique et
        -- lie a ce personnage sans copie libre a cote — le serveur refuse les deux.
        local isBoutique = ArkInventoryUtils and ArkInventoryUtils.EstLieLocal
            and ArkInventoryUtils.EstLieLocal(slotInfo.item, 1)
        if isBoutique then continue end

        hasItems = true
        local itemName = cfg.name or slotInfo.item
        local rarity = cfg.rarity or "commun"
        local rarityCol = ArkHDV.RarityColors[rarity] or COL_GRAY

        local card = vgui.Create("DButton", grid)
        card:SetSize(slotW, slotH)
        card:SetText("")
        card.hoverLerp = 0

        card.Paint = function(self, w, h)
            local ft = FrameTime() * 10
            self.hoverLerp = Lerp(ft, self.hoverLerp, self:IsHovered() and 1 or 0)

            local bgCol = LerpColor(self.hoverLerp, COL_BG_CARD, COL_BG_HOVER)
            draw.RoundedBox(8, 0, 0, w, h, bgCol)

            if self.hoverLerp > 0.05 then
                DrawGlow(0, 0, w, h, Color(rarityCol.r, rarityCol.g, rarityCol.b, 20 * self.hoverLerp), 3)
            end

            local borderA = Lerp(self.hoverLerp, 50, 180)
            surface.SetDrawColor(rarityCol.r, rarityCol.g, rarityCol.b, borderA)
            surface.DrawOutlinedRect(0, 0, w, h, 1)

            surface.SetDrawColor(rarityCol.r, rarityCol.g, rarityCol.b, Lerp(self.hoverLerp, 100, 200))
            surface.DrawRect(0, 0, w, Scale(2))

            -- Le nom est tronque a la place qui reste une fois la quantite posee
            -- a droite : un nom long passait dessous. Memorise, la boucle de
            -- decoupe n'a rien a faire dans un Paint.
            local qte = "x" .. slotInfo.qty
            if self._nomSrc ~= itemName or self._nomLarg ~= w then
                self._nomSrc, self._nomLarg = itemName, w
                surface.SetFont("ArkInventory_Trebuchet18")
                local dispo = w - Scale(16) - surface.GetTextSize(qte) - Scale(10)
                local coupe = itemName
                while #coupe > 1 and surface.GetTextSize(coupe) > dispo do
                    coupe = string.sub(coupe, 1, #coupe - 1)
                end
                self._nomClip = (coupe == itemName) and itemName or (coupe .. "...")
            end

            draw.SimpleText(self._nomClip or itemName, "ArkInventory_Trebuchet18", Scale(8), Scale(10), rarityCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(qte, "ArkInventory_Trebuchet18", w - Scale(8), Scale(10), COL_WHITE_DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

            if cfg.price then
                draw.SimpleText("Valeur: " .. ArkHDV.FormatPrice(cfg.price), "ArkInventory_Trebuchet18", Scale(8), Scale(32), COL_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end

            local cat = ArkHDV.GetItemCategory(slotInfo.item)
            draw.SimpleText(cat, "ArkInventory_Trebuchet18", Scale(8), Scale(52), _CP[8], TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            if self.hoverLerp > 0.05 then
                local textA = 255 * self.hoverLerp
                draw.SimpleText("Cliquez pour vendre", "ArkInventory_Trebuchet18", w / 2, h - Scale(18), Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, textA), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        local sellIconSize = Scale(42)
        local sellIconX = slotW - sellIconSize - Scale(8)
        local sellIconY = Scale(38)
        local sellIconRendered = false

        local sellCfg = ArkItemConfig and ArkItemConfig[slotInfo.item]
        local sellStem = (sellCfg and sellCfg.icon and sellCfg.icon ~= "") and sellCfg.icon
            or ((ArkItem_GetIconStem and ArkItem_GetIconStem(slotInfo.item)) or ("ark_entities/" .. slotInfo.item))
        local sellMatKey = sellStem .. ".vmt"
        local sellIconMat = Material(sellMatKey, "smooth noclamp")
        if sellIconMat:IsError() then
            sellMatKey = sellStem .. ".png"
            sellIconMat = Material(sellMatKey, "smooth noclamp")
        end

        if not sellIconMat:IsError() then
            local icon = vgui.Create("DImage", card)
            icon:SetPos(sellIconX, sellIconY)
            icon:SetSize(sellIconSize, sellIconSize)
            icon:SetMaterial(sellIconMat)
            icon:SetMouseInputEnabled(false)
            icon:SetZPos(1)
            sellIconRendered = true
        end

        if not sellIconRendered and cfg.model then
            local mdl = vgui.Create("DModelPanel", card)
            mdl:SetPos(sellIconX, sellIconY)
            mdl:SetSize(sellIconSize, sellIconSize)
            mdl:SetModel(cfg.model)
            mdl:SetFOV(45)
            mdl:SetMouseInputEnabled(false)
            -- Un modele invalide rend une entite NULL : sans cette garde, une
            -- seule erreur avortait TOUT DrawSellView et l'onglet restait vide.
            if IsValid(mdl.Entity) then
                local mn, mx = mdl.Entity:GetRenderBounds()
                local center = (mn + mx) / 2
                local size = mx - mn
                local maxDim = math.max(size.x, size.y, size.z)
                mdl:SetCamPos(center + Vector(maxDim, maxDim, maxDim * 0.5))
                mdl:SetLookAt(center)
            end
        end

        card.DoClick = function()
            surface.PlaySound("ark_sound/ark_click.wav")
            ArkHDV.ShowSellPopup(slotInfo.slot, slotInfo.item, slotInfo.qty)
        end

        if ArkHDV.Config.TOOLTIP_ENABLED then
            card.OnCursorEntered = function(self)
                local cx, cy = self:LocalToScreen(self:GetWide(), 0)
                ArkHDV.ShowTooltip(self, slotInfo.item, cx, cy)
            end
            card.OnCursorExited = function()
                ArkHDV.HideTooltip()
            end
        end

        grid:AddItem(card)
    end

    if not hasItems then
        local emptyPanel = vgui.Create("DPanel", scroll)
        emptyPanel:SetSize(gridW, Scale(250))
        emptyPanel:SetPos(0, gridH / 2 - Scale(125))
        emptyPanel.fadeIn = 0
        emptyPanel.Paint = function(self, w, h)
            self.fadeIn = Lerp(FrameTime() * 4, self.fadeIn, 1)
            local a = 255 * self.fadeIn
            draw.SimpleText("Aucun item vendable", "ArkInventory_Trebuchet24",
                w / 2, h / 2 - Scale(15), Color(140, 145, 155, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Les items boutique ne peuvent pas etre vendus", "ArkInventory_Trebuchet18",
                w / 2, h / 2 + Scale(15), Color(90, 95, 105, a * 0.7), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end

-- ----------------------------------------------------------------------------
-- Mise en vente et confirmation : bâties sur ARK_UI (charte serveur).
-- Voir CLAUDE.md §26 — plus aucune fenêtre maison ici.
-- ----------------------------------------------------------------------------

function ArkHDV.ShowSellPopup(slotID, itemID, maxQty)
    local UI = ARK_UI
    if not UI then return end
    if IsValid(ArkHDV.SellPopup) then ArkHDV.SellPopup:Remove() end

    local S = UI.S
    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    local itemName = cfg and cfg.name or itemID
    local rarity = cfg and cfg.rarity or "commun"
    local rarityCol = ArkHDV.RarityColors[rarity] or UI.MUTED

    local f = UI.Frame{
        title = "METTRE EN VENTE",
        sub = itemName,
        w = 560, h = 470, accent = UI.GOLD,
    }
    ArkHDV.SellPopup = f

    local qty, price = 1, tonumber(cfg and cfg.price) or ArkHDV.Config.MIN_PRICE

    -- ── quantité
    local qtyCard = UI.Card(f.Body, { h = 82, accent = rarityCol })
    qtyCard:Dock(TOP)
    qtyCard:DockMargin(0, 0, 0, S(UI.SP.sm))
    qtyCard.PaintInner = function(_, w, h)
        draw.SimpleText("QUANTITE", UI.F("Tiny"), S(UI.SP.lg), S(UI.SP.md),
            UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("sur " .. maxQty .. " disponible(s)", UI.F("Small"),
            S(UI.SP.lg), h - S(UI.SP.md), UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end

    local plus = UI.Button(qtyCard, "+", { style = "ghost", h = 44 })
    plus:Dock(RIGHT)
    plus:SetWide(S(52))
    plus:DockMargin(0, S(19), S(UI.SP.lg), S(19))

    local qtyVal = vgui.Create("DPanel", qtyCard)
    qtyVal:Dock(RIGHT)
    qtyVal:SetWide(S(90))
    qtyVal.Paint = function(_, w, h)
        draw.SimpleText(tostring(qty), UI.F("Num"), w * 0.5, h * 0.5,
            UI.TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local minus = UI.Button(qtyCard, "−", { style = "ghost", h = 44 })
    minus:Dock(RIGHT)
    minus:SetWide(S(52))
    minus:DockMargin(0, S(19), 0, S(19))

    plus.DoClick = function() qty = math.min(maxQty, qty + 1) end
    minus.DoClick = function() qty = math.max(1, qty - 1) end

    -- ── prix
    local priceCard = UI.Card(f.Body, { h = 92, accent = UI.GOLD })
    priceCard:Dock(TOP)
    priceCard:DockMargin(0, 0, 0, S(UI.SP.sm))
    priceCard.PaintInner = function(_, w, h)
        draw.SimpleText("PRIX TOTAL DEMANDE", UI.F("Tiny"), S(UI.SP.lg), S(UI.SP.md),
            UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local unit = vgui.Create("DPanel", priceCard)
    unit:Dock(RIGHT)
    unit:SetWide(S(70))
    unit.Paint = function(_, w, h)
        draw.SimpleText("ryos", UI.F("Body"), 0, h * 0.5 + S(8),
            UI.GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local entry = UI.Input(priceCard, tostring(price), { numeric = true, host = f, h = 46 })
    entry:Dock(RIGHT)
    entry:SetWide(S(220))
    entry:DockMargin(0, S(30), 0, S(16))
    entry:SetValue(tostring(price))
    entry:SetUpdateOnType(true)
    entry.OnValueChange = function(_, v) price = tonumber(v) or 0 end

    -- ── ce que ça rapporte vraiment
    local infoCard = UI.Card(f.Body, { h = 96 })
    infoCard:Dock(TOP)
    infoCard:DockMargin(0, 0, 0, S(UI.SP.sm))
    infoCard.PaintInner = function(_, w, h)
        local tax = math.floor((price or 0) * ArkHDV.Config.TAX_RATE)
        draw.SimpleText(string.format("Taxe de l'hotel (%d%%)",
                math.floor(ArkHDV.Config.TAX_RATE * 100)), UI.F("Small"),
            S(UI.SP.lg), S(20), UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("− " .. ArkHDV.FormatPrice(tax) .. " ryos", UI.F("Body"),
            w - S(UI.SP.lg), S(18), UI.DANGER, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        UI.Sep(S(UI.SP.lg), S(52), w - S(UI.SP.lg) * 2)
        draw.SimpleText("Vous recevrez", UI.F("Small"), S(UI.SP.lg), S(64),
            UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(ArkHDV.FormatPrice(math.max(0, (price or 0) - tax)) .. " ryos",
            UI.F("Body"), w - S(UI.SP.lg), S(62), UI.SUCCESS,
            TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end

    -- ── repères de marché + expiration
    local hint = vgui.Create("DPanel", f.Body)
    hint:Dock(TOP)
    hint:SetTall(S(56))
    hint.Paint = function(_, w, h)
        local txt = "Pas de donnees de vente recentes"
        local col = UI.DIM
        if ArkHDV.Config.MARKET_STATS_ENABLED then
            local st = ArkHDV.ClientData.Stats[itemID]
            if st and st.avg_price > 0 then
                txt = string.format("Moyenne %s ryos  ·  mini %s  ·  %d ventes (7j)",
                    ArkHDV.FormatPrice(st.avg_price), ArkHDV.FormatPrice(st.min_price),
                    st.total_sales)
                col = UI.INFO
            end
        end
        draw.SimpleText(txt, UI.F("Small"), 0, S(6), col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        if ArkHDV.Config.EXPIRATION_ENABLED then
            draw.SimpleText("Expire dans " ..
                ArkHDV.FormatTimeRemaining(ArkHDV.Config.EXPIRATION_DURATION),
                UI.F("Small"), 0, S(30), UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end
    if ArkHDV.Config.MARKET_STATS_ENABLED then ArkHDV.RequestStats(itemID) end

    -- ── validation
    local bar = vgui.Create("EditablePanel", f.Body)
    bar:Dock(BOTTOM)
    bar:SetTall(S(50))
    bar.Accent = UI.GOLD

    local cancel = UI.Button(bar, "ANNULER", { style = "ghost", h = 50,
        onClick = function() f:Remove() end })
    cancel:Dock(LEFT)
    cancel:SetWide(S(200))

    local confirm = UI.Button(bar, "METTRE EN VENTE", { style = "primary", h = 50 })
    confirm:Dock(FILL)
    confirm:DockMargin(S(UI.SP.sm), 0, 0, 0)
    confirm.DoClick = function()
        local p = math.floor(tonumber(price) or 0)
        if p < ArkHDV.Config.MIN_PRICE then
            UI.Alert{ title = "Prix trop bas",
                text = "Le minimum est de " .. ArkHDV.Config.MIN_PRICE .. " ryos.",
                accent = UI.DANGER }
            return
        end
        if p > ArkHDV.Config.MAX_PRICE then
            UI.Alert{ title = "Prix trop eleve",
                text = "Le maximum est de " .. ArkHDV.FormatPrice(ArkHDV.Config.MAX_PRICE) .. " ryos.",
                accent = UI.DANGER }
            return
        end
        if qty < 1 or qty > maxQty then return end
        surface.PlaySound("ark_sound/ark_click.wav")
        ArkHDV.SendListItem(slotID, p, qty)
        f:Remove()
    end
end

function ArkHDV.ShowConfirmPopup(message, onConfirm)
    local UI = ARK_UI
    if not UI then return end
    if IsValid(ArkHDV.ConfirmPopup) then ArkHDV.ConfirmPopup:Remove() end
    ArkHDV.ConfirmPopup = UI.Confirm{
        title = "Confirmation",
        text = message,
        confirm = "CONFIRMER",
        onConfirm = function()
            surface.PlaySound("ark_sound/ark_click.wav")
            if onConfirm then onConfirm() end
        end,
    }
end

