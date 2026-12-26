-- oink.industries
-- lua source: addons/pack-chantier-lbdh/lua/lbdh_spawnmenu/cl_arbre.lua
--[[ LBDH — Menu Q : colonne de gauche, recherche + arbre des catégories.
     Un nœud = { id, nom, compte, enfants = { nœuds } | nil, icone (Phosphor) | nil, verrou, ouvert, donnees }.

     Refait le 10/11 avec LimuleLib v3 : le champ est celui de la lib (UI.SearchField, un LimuleUIEntry avec sa
     loupe), la liste un LimuleUIScroll, la carte et les lignes sont dessinées par UI.RoundRect, UI.DrawIcon et
     UI.TextMid / UI.TextMidFit (un nom coupé montre son texte complet en bulle), couleurs lues dans UI.Colors.
     Ces panneaux ne sont créés que par la fenêtre du menu, qui ne s'ouvre qu'avec la lib (cl_menu.lua). ]]--

local SM = LBDH_SpawnMenu
local T = SM.T

-- ------------------------------------------------------------------ ligne

local LIGNE = {}

function LIGNE:Init()
    self:SetText("")
    self:SetCursor("hand")
end

function LIGNE:Setup(noeud, arbre, profondeur)
    local S = Limule.UI.S
    self.noeud = noeud
    self.arbre = arbre
    self.profondeur = profondeur or 0
    self:SetTall(S(self.profondeur > 0 and 32 or 36))
    self:SetTooltip(false)
end

function LIGNE:Paint(w, h)
    local UI = Limule.UI
    local C, S = UI.Colors, UI.S
    local n = self.noeud
    local sel = self.arbre.sel == n
    local hov = UI.Anim(self, "h", self:IsHovered() and 1 or 0, 18)
    local retrait = S(10) + self.profondeur * S(20)
    local ouvert = self.profondeur == 0 and n.ouvert and not sel

    -- entrée choisie = pastille or pleine, texte sombre dessus (comme un bouton principal de la lib)
    if sel then
        UI.RoundRect(0, 0, w, h, S(8), C.Accent)
    elseif hov > 0 then
        UI.RoundRect(0, 0, w, h, S(8), UI.Alpha(C.Surface3, 255 * hov))
    end

    local x = retrait
    if n.enfants and #n.enfants > 0 then
        UI.DrawIcon(n.ouvert and "caret-down" or "caret-right", x + S(7), h / 2, 14,
            sel and C.OnAccent or (ouvert and C.Accent or C.Text3))
    end
    x = x + S(22)
    if n.icone then
        UI.DrawIcon(n.icone, x + S(8), h / 2, 16, sel and C.OnAccent or (ouvert and C.Accent or C.Text2))
        x = x + S(24)
    end

    local col = sel and C.OnAccent or (n.verrou and C.Text3 or (self.profondeur > 0 and C.Text2 or C.Text))
    if ouvert then col = C.Text end
    local police
    if self.profondeur > 0 then
        police = UI.Font(13, sel and 700 or 500)
    else
        police = UI.Font(14, sel and 700 or 600)
    end

    local droite = w - S(10)
    if n.compte then
        local mono = UI.Font(13, 400, { mono = true })
        local txt = tostring(n.compte)
        UI.TextMid(txt, mono, droite, h / 2, sel and C.OnAccent or C.Text3, TEXT_ALIGN_RIGHT)
        droite = droite - UI.TextW(txt, mono) - S(8)
    end
    if n.verrou then
        UI.DrawIcon("lock", droite - S(7), h / 2, 14, sel and C.OnAccent or C.Warn)
        droite = droite - S(18)
    end
    UI.TextMidFit(self, n.nom or "", police, x, h / 2, droite - x - S(4), col)
    return true
end

function LIGNE:DoClick()
    local UI = Limule.UI
    local S = UI.S
    local n = self.noeud
    local mx = self:CursorPos()
    local retrait = S(10) + self.profondeur * S(20)
    local aEnfants = n.enfants and #n.enfants > 0
    -- Clic sur le chevron, ou sur une entrée déjà choisie : on plie / déplie seulement.
    if aEnfants and (mx < retrait + S(22) or self.arbre.sel == n) then
        n.ouvert = not n.ouvert
        UI.Sound(n.ouvert and "expand" or "collapse")
        self.arbre:Rafraichir()
        return
    end
    if aEnfants then n.ouvert = true end
    self.arbre:Selectionner(n)
end

vgui.Register("LBDH_SM_Ligne", LIGNE, "DButton")

-- ------------------------------------------------------------------ arbre

local ARBRE = {}

function ARBRE:Init()
    local UI = Limule.UI
    local S = UI.S

    self.entete = vgui.Create("Panel", self)
    self.entete:Dock(TOP)
    self.entete:SetTall(S(34))
    self.entete:DockMargin(S(10), S(10), S(10), S(8))
    self.entete.Paint = function(_, w, h)
        local C = UI.Colors
        local cy = h / 2 - S(3)
        UI.DrawIcon("squares-four", S(8) + S(9), cy, 18, C.Accent)
        UI.TextMid("Catégories", UI.Font(14, 700), S(8) + S(27), cy, C.Text)
        UI.TextMid(tostring(#(self.noeuds or {})), UI.Font(13, 400, { mono = true }), w - S(6), cy, C.Text3, TEXT_ALIGN_RIGHT)
        surface.SetDrawColor(C.Line)
        surface.DrawRect(0, h - 1, w, 1)
    end

    -- le texte d'attente est dessiné par le moteur : la version anglaise ne le voit pas passer, on le traduit ici
    local attente = T.Tr("Chercher…")
    local champ
    if UI.SearchField then
        champ = UI.SearchField(self, attente)
        champ.entry:DockMargin(S(32), 0, S(8), 0) -- pas de compteur à droite : toute la largeur au texte
    else
        champ = vgui.Create("LimuleUIEntry", self)
        champ:SetPlaceholder(attente)
    end
    champ:Dock(TOP)
    champ:SetTall(S(36))
    champ:DockMargin(S(10), 0, S(10), S(10))
    champ.noEnterSound = true
    -- la recherche ne part qu'une fois la frappe finie (le même identifiant repousse le précédent)
    champ.OnChange = function(_, v)
        timer.Create("lbdh_sm_recherche", 0.25, 1, function()
            if IsValid(self) and self.OnRecherche then self.OnRecherche(string.Trim(tostring(v or ""))) end
        end)
    end
    champ.OnEnter = function(_, v)
        timer.Remove("lbdh_sm_recherche")
        if self.OnRecherche then self.OnRecherche(string.Trim(tostring(v or ""))) end
    end
    self.champ = champ

    self.liste = vgui.Create("LimuleUIScroll", self)
    self.liste:Dock(FILL)
    self.liste:DockMargin(S(10), 0, S(4), S(10))
    self.noeuds = {}
end

-- La colonne est une carte posée sur le fond (07/11 : « différencier les colonnes »).
function ARBRE:Paint(w, h)
    local UI = Limule.UI
    local C, S = UI.Colors, UI.S
    UI.RoundRect(0, 0, w, h, S(12), C.Line)
    UI.RoundRect(1, 1, w - 2, h - 2, S(12) - 1, C.Surface1)
end

function ARBRE:ViderRecherche()
    timer.Remove("lbdh_sm_recherche")
    if IsValid(self.champ) then self.champ:SetValue("") end
end

function ARBRE:Construire(noeuds, selection)
    self.noeuds = noeuds or {}
    self.sel = selection
    self:Rafraichir()
end

function ARBRE:Rafraichir()
    local UI = Limule.UI
    local S = UI.S
    self.liste:Clear()
    local function ajouter(n, prof)
        local l = vgui.Create("LBDH_SM_Ligne", self.liste)
        l:Setup(n, self, prof)
        l:Dock(TOP)
        l:DockMargin(0, 0, S(6), S(2))
        if n.ouvert and n.enfants then
            for _, e in ipairs(n.enfants) do ajouter(e, prof + 1) end
        end
    end
    for _, n in ipairs(self.noeuds) do
        ajouter(n, 0)
        if n.separateur then
            local sep = vgui.Create("Panel", self.liste)
            sep:SetTall(S(9))
            sep:Dock(TOP)
            sep:SetMouseInputEnabled(false)
            sep.Paint = function(_, w, h)
                surface.SetDrawColor(UI.Colors.Line)
                surface.DrawRect(S(8), math.floor(h / 2), w - S(22), 1)
            end
        end
    end
end

function ARBRE:Selectionner(n, silencieux)
    self.sel = n
    if not silencieux then Limule.UI.Sound("page") end
    if self.OnSelection then self.OnSelection(n) end
end

vgui.Register("LBDH_SM_Arbre", ARBRE, "Panel")

