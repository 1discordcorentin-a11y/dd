-- oink.industries
-- lua source: addons/closetter/lua/ldt_closetter/client/panels/closet_ui/new_preset_panels/cl_popup_panel.lua
--[[----------------------------------------------------------------------------
    LBDH : petite fenêtre « Nom de la tenue » de l'armoire, dans le style de l'armoire
    (Montserrat, fond sombre arrondi, bouton doré). Même API qu'avant : SetCallback(fn(nom)).
------------------------------------------------------------------------------]]
if not LDT_Closetter.Arm then include("ldt_closetter/client/cl_style.lua") end
local A = LDT_Closetter.Arm
local S, C = A.S, A.C

local PANEL = {}

function PANEL:Init()
    self:SetDraggable(false)
    self:SetTitle("")
    self:DockPadding(S(28), S(24), S(28), S(24))
    self:ShowCloseButton(false)
    self:SetSize(S(520), S(248))
    self.ouverture = SysTime()
end

function PANEL:SetCallback(callback)
    self.callback = callback

    self.titre = self:Add("DPanel")
    self.titre:Dock(TOP)
    -- 07/11 : S(44) coupait le bas du sous-titre (jambages, guillemets) depuis les polices v3, plus grandes
    self.titre:SetTall(S(58))
    self.titre.Paint = function(_, w, h)
        A.Texte("Nom de la tenue", "LBDHArm_Titre", 0, 0, C.texte)
        A.Texte("Tel qu'il apparaîtra dans « Mes tenues ».", "LBDHArm_Petit", 0, S(34), C.dim)
    end

    self.champ = self:Add("DPanel")
    self.champ:Dock(TOP)
    self.champ:DockMargin(0, S(14), 0, 0)
    self.champ:SetTall(S(46))
    self.champ.Paint = function(me, w, h) A.Arrondi(me, 0, 0, w, h, S(8), C.panel2) end
    self.saisie = self.champ:Add("DTextEntry")
    self.saisie:Dock(FILL)
    self.saisie:DockMargin(S(14), S(6), S(14), S(6))
    self.saisie:SetPlaceholderText("Tenue d'hiver, Parade, Terrain…")
    self.saisie:SetPaintBackground(false)
    self.saisie:SetFont("LBDHArm_Txt")
    self.saisie:SetTextColor(C.texte)
    self.saisie:SetPlaceholderColor(C.mute)
    self.saisie:SetCursorColor(C.or_)
    -- 24 lettres au plus, comptées en caractères (07/11 : en octets, une lettre accentuée comptait double et pouvait
    -- être coupée en deux : octet orphelin affiché en carré dans « Mes tenues »)
    self.saisie.OnTextChanged = function(me)
        local t = me:GetText()
        local n = utf8.len(t)
        if not n then
            -- suite d'octets invalide : on retire la fin jusqu'à retrouver un texte valide
            for _ = 1, 4 do
                t = string.sub(t, 1, -2)
                n = utf8.len(t)
                if n then break end
            end
            me:SetText(t)
            me:SetCaretPos(n or 0)
        end
        if n and n > 24 then
            me:SetText(string.sub(t, 1, utf8.offset(t, 25) - 1))
            me:SetCaretPos(24)
        end
    end
    self.saisie.OnEnter = function() self:Valider() end
    self.saisie:RequestFocus()

    self.boutons = self:Add("DPanel")
    self.boutons:Dock(BOTTOM)
    self.boutons:SetTall(S(46))
    self.boutons.Paint = nil
    self.annuler = self.boutons:Add("LDT_Closetter_Bouton")
    self.annuler:SetDonnees(nil, "Annuler", false, function() self:Fermer() end)
    self.valider = self.boutons:Add("LDT_Closetter_Bouton")
    self.valider:SetDonnees(A.G.save, "Enregistrer", true, function() self:Valider() end)
    self.boutons.PerformLayout = function(me, w, h)
        local bw = (w - S(10)) / 2
        self.annuler:SetPos(0, 0) self.annuler:SetSize(math.floor(bw), h)
        self.valider:SetPos(math.floor(bw + S(10)), 0) self.valider:SetSize(math.floor(bw), h)
    end
end

function PANEL:Fermer()
    if IsValid(LDT_Closetter.closetMainPanel) then LDT_Closetter.closetMainPanel:SetMouseInputEnabled(true) end
    self:Close()
end

function PANEL:Valider()
    local nom = string.Trim(self.saisie:GetValue() or "")
    if nom == "" then return end
    if self.callback then self.callback(nom) end
    self:Fermer()
end

-- Échap : géré par le cadre de l'armoire (cl_main_panel, Think), qui cache aussi le menu du jeu

function PANEL:Paint(w, h)
    Derma_DrawBackgroundBlur(self, self.ouverture)
    A.Arrondi(self, 0, 0, w, h, S(14), C.boite)
end

vgui.Register("LDT_Closetter_Popup_New_Preset", PANEL, "DFrame")

