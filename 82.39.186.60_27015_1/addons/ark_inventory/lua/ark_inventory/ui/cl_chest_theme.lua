-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/ui/cl_chest_theme.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

ArkChestUI = ArkChestUI or {}
local UI = ArkChestUI

-- 08/12 (chargement du jeu) : ces images (2,9 Mpx) etaient decodees par chaque joueur au chargement. Chacune l'est
-- maintenant a son premier dessin, quand un coffre s'ouvre. Une cle inconnue rend toujours nil.
local CHEMINS_MATERIALS = {
    background = "ark_inventory/coffre/ark_inventaire.png",
    search     = "ark_inventory/coffre/ark_hdvrecherche.png",
    button     = "ark_inventory/coffre/ark_triage.png",
    wide       = "ark_inventory/coffre/ark_acheter_btn.png",
    gold       = "ark_inventory/coffre/fondjaune.png",
    slot       = "ark_inventory/coffre/slot_inv.png",
    selected   = "ark_inventory/coffre/slot_select.png",
    exit       = "ark_inventory/coffre/ark_exit.png",
    money      = "ark_inventory/coffre/ark_inv_ryos.png",
    scrollBack = "ark_inventory/coffre/scroll_back.png",
    scrollTop  = "ark_inventory/coffre/scroll_top.png",
    popup      = "ark_inventory/coffre/popup.png",
}
UI.Materials = UI.Materials or setmetatable({}, { __index = function(t, k)
    local c = CHEMINS_MATERIALS[k]
    if not c then return nil end
    local m = Material(c, "smooth mips noclamp")
    rawset(t, k, m)
    return m
end })

UI.Colors = UI.Colors or {
    text   = Color(240, 237, 227),
    muted  = Color(151, 156, 158),
    dim    = Color(105, 111, 115),
    gold   = Color(224, 184, 105),
    dark   = Color(8, 11, 13, 248),
    input  = Color(17, 20, 22, 235),
    border = Color(124, 106, 74),
    danger = Color(226, 116, 104),

    -- Encre sombre pour ce qui se pose SUR l'or.
    --
    --  Le libelle des boutons dores heritait de `text` : du blanc casse sur du
    --  jaune plein, 1,98 pour 1. La limite lisible est a 4,5. Cette encre est
    --  celle du fond du coffre, et remonte le rapport a 7,7.
    ink = Color(19, 24, 33),

    -- L'or de SELECTION, a l'alpha de la maison.
    --
    --  Le fond de selection etait l'or plein : du texte clair dessus tombait a
    --  1,58 pour 1, illisible — et le champ s'ouvre TOUJOURS tout selectionne.
    --  A 120 d'alpha il se compose en (113,97,60) et le texte remonte a 5,1.
    --  C'est deja la convention a deux endroits du depot : la barre de
    --  recherche de ce meme coffre, et `UI.Input` d'ARK_UI.
    gold_sel = Color(224, 184, 105, 120),
}

local SOUND = {
    open     = "arkaia/coffre/fantasy_ui_oriental_inventory_window_open_stereo.wav",
    close    = "arkaia/coffre/fantasy_ui_oriental_skill_window_close_stereo.wav",
    click    = "arkaia/coffre/fantasy_ui_oriental_select_wood_light_01_mono.wav",
    transfer = "arkaia/coffre/fantasy_ui_oriental_inventory_toggle_01_mono.wav",
    confirm  = "arkaia/coffre/fantasy_ui_oriental_toggle_01a_mono.wav",
    error    = "arkaia/coffre/fantasy_ui_oriental_item_error_01_mono.wav",
    coins    = "arkaia/coffre/wav_coins_classic_01.wav",
}

local lastSound = 0
function UI.Play(kind)
    local path = SOUND[kind]
    if not path or RealTime() < lastSound + 0.06 then return end
    lastSound = RealTime()
    surface.PlaySound(path)
end

function UI.Scale(v)
    return math.max(1, math.floor(v * math.min(ScrW() / 1920, ScrH() / 1080)))
end

function UI.CreateFonts()
    local s = math.min(ScrW() / 1920, ScrH() / 1080)
    local function Size(n) return math.max(8, math.floor(n * s)) end
    surface.CreateFont("ArkChest_Title",  { font = "JANSINA", size = Size(38), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkChest_Button", { font = "JANSINA", size = Size(22), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkChest_Text",   { font = "JANSINA", size = Size(19), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkChest_Small",  { font = "JANSINA", size = Size(15), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkChest_Qty",    { font = "JANSINA", size = Size(16), weight = 600, antialias = true, extended = true })
    surface.CreateFont("ArkChest_Modal",  { font = "JANSINA", size = Size(31), weight = 500, antialias = true, extended = true })
end
UI.CreateFonts()
hook.Add("OnScreenSizeChanged", "ArkChestUI.Fonts", UI.CreateFonts)

local function DrawMaterial(mat, x, y, w, h, alpha)
    surface.SetDrawColor(255, 255, 255, alpha or 255)
    surface.SetMaterial(mat)
    surface.DrawTexturedRect(x, y, w, h)
end
UI.DrawMaterial = DrawMaterial

function UI.StyleButton(btn, label, kind)
    btn:SetText("")
    btn._arkLabel = label
    btn._arkKind = kind or "button"
    btn._arkHover = 0
    btn.Paint = function(self, w, h)
        self._arkHover = Lerp(math.min(FrameTime() * 15, 1), self._arkHover, self:IsHovered() and 1 or 0)
        local mat = UI.Materials[self._arkKind] or UI.Materials.button
        DrawMaterial(mat, 0, 0, w, h, 210 + 45 * self._arkHover)
        local col = self:IsEnabled() and UI.Colors.text or UI.Colors.dim
        -- LE KIND « gold » N'ETAIT JAMAIS TESTE. Son libelle restait clair sur
        -- le jaune plein de `fondjaune.png` : 1,98 pour 1. Ca touche
        -- « Confirmer », « Tout deposer », « Tout retirer », « Detruire ».
        if     self._arkKind == "wide" then col = UI.Colors.gold
        elseif self._arkKind == "gold" then col = UI.Colors.ink end
        draw.SimpleText(self._arkLabel, "ArkChest_Button", w / 2, h / 2 + UI.Scale(1), col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    btn.OnCursorEntered = function() UI.Play("click") end
end

function UI.StyleScroll(scroll)
    local bar = scroll:GetVBar()
    bar:SetWide(UI.Scale(15))
    bar.Paint = function(_, w, h)
        DrawMaterial(UI.Materials.scrollBack, w * 0.38, 0, math.max(2, w * 0.24), h, 210)
    end
    bar.btnUp.Paint = function() end
    bar.btnDown.Paint = function() end
    bar.btnGrip.Paint = function(_, w, h)
        DrawMaterial(UI.Materials.scrollTop, w * 0.24, 0, w * 0.52, h, 245)
    end
end

local function CloseDialog(play)
    if not IsValid(UI.Dialog) then return end
    UI.Dialog:Remove()
    UI.Dialog = nil
    if play then UI.Play("close") end
end
UI.CloseDialog = CloseDialog

local function BuildDialog(title, message)
    CloseDialog(false)

    -- LE VOILE SE POSE SUR LA FENETRE LA PLUS HAUTE.
    --
    --  Il n'est plus un popup (voir juste en dessous), donc il ne passe plus
    --  devant les AUTRES popups : seulement devant ses freres. Or le bouton
    --  GERER ouvre `ArkChests._V2Frame` (cl_chest_menu.lua:697), une fenetre a
    --  part posee par-dessus le coffre, et c'est de son contenu que part le
    --  « Restaurer une sauvegarde » (cl_chest_v2_management.lua:967). Accroche
    --  au coffre, ce dialogue-la se dessinerait SOUS elle : boite invisible,
    --  boutons injoignables.
    local owner = (IsValid(ArkChests and ArkChests._V2Frame) and ArkChests._V2Frame)
               or (IsValid(ArkChests and ArkChests.Frame)    and ArkChests.Frame)
               or nil

    -- LE VOILE N'EST PLUS UN POPUP. C'EST TOUT LE CORRECTIF.
    --
    --  `MakePopup` donne le clavier AU PANNEAU SUR LEQUEL ON L'APPELLE. Le
    --  renvoi de ce clavier au sous-panneau courant est ecrit dans
    --  `EditablePanel` ; `DPanel` derive de `Panel` (lua/vgui/dpanel.lua,
    --  derniere ligne) et n'a pas ce relais. Le voile confisquait donc la
    --  frappe sans jamais la rendre au `DTextEntry` : champ pre-rempli,
    --  surligne — le surlignage se peint sans focus — et sourd.
    --
    --  Simple enfant, la demande de focus du champ remonte jusqu'a la `DFrame`
    --  du coffre, seul `EditablePanel` popup de la branche : exactement la
    --  position des deux barres de recherche (cl_chest_menu.lua:229), ou la
    --  saisie a toujours marche. `SetZPos(1000)` suffit a le poser devant ses
    --  freres (`bg` = 0, `contentPnl` = 1), et un panneau nait avec l'entree
    --  souris active — c'est pourquoi le code doit EXPLICITEMENT la couper
    --  ailleurs (`bg:SetMouseInputEnabled(false)`). Les clics restent bloques.
    --
    --  Sans hote — la gestion appelee depuis le menu staff — il faut bien un
    --  popup : ce sera un `EditablePanel`, la forme de `UI.Dialog` d'ARK_UI
    --  (cl_ark_ui.lua:726), pas un `DPanel` qui retomberait dans le meme trou.
    --
    --  LE CORRECTIF PRECEDENT (682da8722) A DIFFERE LE FOCUS D'UNE IMAGE. Ce
    --  n'etait pas la variable : `cl_vault_pin.lua:357` differe du meme tick et
    --  fonctionne depuis toujours, parce que son popup, lui, est une `DFrame`.
    local overlay = vgui.Create(owner and "DPanel" or "EditablePanel", owner)
    UI.Dialog = overlay
    overlay:SetPos(0, 0)
    overlay:SetSize(owner and owner:GetSize() or ScrW(), owner and owner:GetTall() or ScrH())
    overlay:SetZPos(1000)
    if not owner then overlay:MakePopup() end
    overlay.Paint = function(_, w, h)
        surface.SetDrawColor(0, 0, 0, 190)
        surface.DrawRect(0, 0, w, h)
    end

    local box = vgui.Create("DPanel", overlay)
    box:SetSize(UI.Scale(580), UI.Scale(330))
    box:Center()
    box.Paint = function(_, w, h)
        DrawMaterial(UI.Materials.popup, 0, 0, w, h, 255)
        surface.SetDrawColor(UI.Colors.dark)
        surface.DrawRect(UI.Scale(8), UI.Scale(8), w - UI.Scale(16), h - UI.Scale(16))
        surface.SetDrawColor(UI.Colors.gold)
        surface.DrawRect(UI.Scale(38), 0, UI.Scale(64), UI.Scale(3))
        draw.SimpleText(title, "ArkChest_Modal", UI.Scale(38), UI.Scale(42), UI.Colors.text)
        draw.DrawText(message, "ArkChest_Text", UI.Scale(38), UI.Scale(91), UI.Colors.muted, TEXT_ALIGN_LEFT)
    end

    local close = vgui.Create("DButton", box)
    close:SetText("")
    close:SetSize(UI.Scale(36), UI.Scale(36))
    close:SetPos(box:GetWide() - UI.Scale(52), UI.Scale(20))
    close.Paint = function(_, w, h) DrawMaterial(UI.Materials.exit, 0, 0, w, h, 225) end
    close.DoClick = function() CloseDialog(true) end

    UI.Play("open")
    return overlay, box
end

function UI.Confirm(title, message, acceptLabel, callback)
    local _, box = BuildDialog(title, message)

    local cancel = vgui.Create("DButton", box)
    cancel:SetSize(UI.Scale(190), UI.Scale(46))
    cancel:SetPos(UI.Scale(38), box:GetTall() - UI.Scale(72))
    UI.StyleButton(cancel, "Annuler", "button")
    cancel.DoClick = function() CloseDialog(true) end

    local accept = vgui.Create("DButton", box)
    accept:SetSize(UI.Scale(270), UI.Scale(46))
    accept:SetPos(box:GetWide() - UI.Scale(308), box:GetTall() - UI.Scale(72))
    UI.StyleButton(accept, acceptLabel or "Confirmer", "gold")
    accept.DoClick = function()
        CloseDialog(false)
        UI.Play("confirm")
        if callback then callback() end
    end
end

function UI.Prompt(title, message, defaultValue, callback, numericMax)
    local _, box = BuildDialog(title, message)

    local entry = vgui.Create("DTextEntry", box)
    entry:SetPos(UI.Scale(38), UI.Scale(166))
    entry:SetSize(box:GetWide() - UI.Scale(76), UI.Scale(48))
    entry:SetFont("ArkChest_Text")
    entry:SetText(tostring(defaultValue or ""))
    entry:SetTextColor(UI.Colors.text)
    entry:SetCursorColor(UI.Colors.gold)
    entry:SetPaintBackground(false)
    entry.Paint = function(self, w, h)
        surface.SetDrawColor(UI.Colors.input)
        surface.DrawRect(0, 0, w, h)
        -- Le lisere est le TEMOIN DU FOCUS : `IsEditing()` vaut
        -- « self == vgui.GetKeyboardFocus() ». Or a l'ouverture = le champ
        -- ecoute le clavier. Terne = il ne l'ecoute pas.
        surface.SetDrawColor(self:IsEditing() and UI.Colors.gold or UI.Colors.border)
        -- A l'echelle : un trait de 1 pixel physique disparait en 1440p et au-dela.
        surface.DrawOutlinedRect(0, 0, w, h, UI.Scale(1))
        self:DrawTextEntryText(UI.Colors.text, UI.Colors.gold_sel, UI.Colors.text)
    end
    -- LE FOCUS SE DEMANDE AU TICK SUIVANT.
    --
    --  CE N'EST PAS CE QUI REPARAIT LA SAISIE — c'est le voile, plus haut, qui
    --  a cesse d'etre un popup. On le garde quand meme : la boite est encore
    --  en train de se construire au moment ou l'on arrive ici, et demander le
    --  focus une image plus tard coute zero. Trois ecrans du depot font pareil
    --  (`cl_vault_pin.lua:357`, `cl_ark_ui.lua:898`, `_ark_sam_ui.lua:146`).
    --
    --  Cinq popups dependent de cette fonction : les ryos dans les deux sens,
    --  la quantite a transferer par glisser et par clic droit, jeter un objet,
    --  renommer le coffre.
    timer.Simple(0, function()
        if not IsValid(entry) then return end
        entry:RequestFocus()
        entry:SelectAllText(true)   -- selectionner APRES avoir le focus
    end)
    if numericMax then entry:SetNumeric(true) end

    local cancel = vgui.Create("DButton", box)
    cancel:SetSize(UI.Scale(190), UI.Scale(46))
    cancel:SetPos(UI.Scale(38), box:GetTall() - UI.Scale(72))
    UI.StyleButton(cancel, "Annuler", "button")
    cancel.DoClick = function() CloseDialog(true) end

    local accept = vgui.Create("DButton", box)
    accept:SetSize(UI.Scale(270), UI.Scale(46))
    accept:SetPos(box:GetWide() - UI.Scale(308), box:GetTall() - UI.Scale(72))
    UI.StyleButton(accept, "Confirmer", "gold")

    local function Submit()
        local value = string.Trim(entry:GetValue() or "")
        if value == "" then UI.Play("error") return end
        if numericMax then
            local amount = math.floor(tonumber(value) or 0)
            if amount < 1 then UI.Play("error") return end
            value = math.min(amount, numericMax)
        end
        CloseDialog(false)
        UI.Play(numericMax and "coins" or "confirm")
        if callback then callback(value) end
    end
    accept.DoClick = Submit
    entry.OnEnter = Submit
end

