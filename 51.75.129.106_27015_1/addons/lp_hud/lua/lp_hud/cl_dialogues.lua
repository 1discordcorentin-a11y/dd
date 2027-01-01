-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_dialogues.lua
-- Fenêtres Liberty Paris. Les addons autonomes gardent leur repli Derma.
local H = LPHud
local C, S = H.Config.Couleurs, H.S
local titre = H.Police("DialogueTitre", 800, 22)
local corps = H.Police("DialogueCorps", 500, 16)
local action = H.Police("DialogueAction", 700, 16)
local texte = Color(unpack(C.Ivoire))
local curseur = Color(unpack(C.Or))
local selection = Color(49, 67, 97)
local danger = { 160, 37, 52 }
local erreur = { 255, 145, 151 }

-- Utilisable aussi par les listes qui dessinent leur propre fond.
function H.Poignee(self, w, h)
    local largeur = math.min(w, math.max(3, S(5)))
    H.Boite((w - largeur) / 2, 0, largeur, h, largeur / 2,
        (self:IsHovered() or self.Depressed) and C.Or or C.TexteMarine, 220)
end

function H.StyliserListe(liste)
    local barre = liste:GetVBar()
    barre:SetWide(math.max(8, S(10)))
    barre:SetHideButtons(true)
    barre.Paint = function() end
    barre.btnGrip.Paint = H.Poignee
end

local function dialogue(nom, consigne, valeur, oui, non, confirmer, annuler, verifier)
    local largeur = math.min(S(480), ScrW() - S(32))
    local marge, ecart, bh = S(22), S(10), S(42)
    local utile = largeur - 2 * marge
    local entete = H.Lignes(nom, titre, utile, 3)
    local lignes = H.Lignes(consigne, corps, utile, 12)
    local interligne = H.Hauteur(corps) + S(4)
    local y = marge + #entete * H.Hauteur(titre) + S(10)
    local champY = y + #lignes * interligne + S(12)
    local bas = champY + (valeur ~= nil and bh + S(16) or 0) + (verifier and interligne or 0)
    local f = vgui.Create("EditablePanel")
    f:SetSize(largeur, bas + bh + marge)
    f:Center()
    f:MakePopup()
    if table.concat(entete, " ") ~= nom or table.concat(lignes, " ") ~= consigne then
        f:SetTooltip(nom .. "\n" .. consigne)
    end
    local saisie, message, fini
    f.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(16), C.Marine, C.Bord)
        for i, ligne in ipairs(entete) do
            H.Texte(ligne, titre, marge, marge + (i - 1) * H.Hauteur(titre), C.Ivoire)
        end
        for i, ligne in ipairs(lignes) do
            H.Texte(ligne, corps, marge, y + (i - 1) * interligne, C.TexteMarine)
        end
        if message then H.Texte(message, corps, marge, champY + bh + S(6), erreur) end
    end
    local function terminer(accepte)
        if fini or not IsValid(f) then return end
        local v = saisie and saisie:GetValue()
        if accepte and verifier then
            message = verifier(v)
            if message then saisie:RequestFocus() return end
        end
        fini = true
        f:Remove()
        if accepte then
            if saisie then oui(v) else oui() end
        elseif non then non() end
    end
    if valeur ~= nil then
        saisie = vgui.Create("DTextEntry", f)
        saisie:SetPos(marge, champY)
        saisie:SetSize(utile, bh)
        saisie:SetFont(corps)
        saisie:SetDrawLanguageID(false)
        saisie:SetText(valeur)
        saisie:SetUpdateOnType(true)
        saisie.OnValueChange = function() message = nil end
        saisie.Paint = function(self, w, h)
            H.BoiteBord(0, 0, w, h, S(9), C.Carte, message and erreur or (self:HasFocus() and C.Or or C.Bord))
            self:DrawTextEntryText(texte, selection, curseur)
        end
        saisie.OnEnter = function() terminer(true) end
        saisie:RequestFocus()
        saisie:SelectAllText(true)
    end
    local bw = math.floor((utile - ecart) / 2)
    local function bouton(label, principal)
        local b = vgui.Create("DButton", f)
        b:SetPos(marge + (principal and bw + ecart or 0), bas)
        b:SetSize(bw, bh)
        b:SetText("")
        local destructif = principal and (label == "Supprimer" or label == "Retirer" or label == "Rétablir" or label == "Bannir")
        local clair = principal and not destructif
        b.Paint = function(self, w, h)
            local survol = self:IsHovered() or self:HasFocus()
            local fond = destructif and danger or (clair and (survol and C.Ivoire or C.Or) or C.Carte)
            H.BoiteBord(0, 0, w, h, S(9), fond, survol and C.Ivoire or (principal and fond or C.Bord))
            H.Texte(label, action, w / 2, (h - H.Hauteur(action)) / 2, clair and C.Marine or C.Ivoire, 255, 1)
        end
        b.DoClick = function() terminer(principal) end
    end
    bouton(annuler or "Annuler", false)
    bouton(confirmer or "Valider", true)
    f.OnKeyCodePressed = function(_, code)
        if code == KEY_ESCAPE then terminer(false) end
    end
    f.Think = function()
        if gui.IsGameUIVisible() then gui.HideGameUI() terminer(false) end
    end
    return f
end

function H.DemanderTexte(nom, consigne, valeur, oui, non, confirmer, annuler, verifier)
    return dialogue(nom, consigne, valeur or "", oui, non, confirmer, annuler, verifier)
end

function H.Confirmer(consigne, nom, confirmer, oui, annuler, non)
    return dialogue(nom, consigne, nil, oui, non, confirmer, annuler)
end

