-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/client/cl_academy_cahier.lua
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

-- ============================================================================
--  ARK_ACADEMY — le cahier, côté client
--
--  Un écran, une page à la fois : le titre en haut, la feuille au milieu, la
--  navigation et la jauge d'encre en bas. Le texte est envoyé PAR PAGE, avec un
--  délai anti-spam aligné sur celui du serveur — on sauvegarde en quittant la
--  page, en fermant, et sur le bouton, jamais à la frappe.
--
--  Le clavier suit la règle de la charte : la fenêtre le rend au jeu, seul le
--  champ le prend le temps de la saisie (OnGetFocus/OnLoseFocus vers la frame).
-- ============================================================================

if SERVER then return end

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.CahierCL = ARK_ACADEMY.CahierCL or {}

local CL = ARK_ACADEMY.CahierCL
local CA = ARK_ACADEMY.CahierLib

-- ark_academy se charge avant ark_ui : capture au premier usage.
local UI, S, PAP
local function Charte()
    if not UI then
        UI  = ARK_UI
        S   = UI and UI.S
        PAP = ARK_ACADEMY.Papier
    end
    return UI and PAP and true or false
end

-- Le niveau d'encre, tenu à jour par le serveur.
CL.Encre, CL.EncreMax = 0, 1

net.Receive("ARK_Academie_CahierEncre", function()
    CL.Encre    = net.ReadUInt(16)
    CL.EncreMax = math.max(1, net.ReadUInt(16))
end)

-- ── Les fiches (répliquées) ─────────────────────────────────────────────────

net.Receive("ARK_Academie_CahierFiches", function()
    local n = net.ReadUInt(17)
    local lot = util.JSONToTable(util.Decompress(net.ReadData(n)) or "") or {}
    for _, f in ipairs(lot) do
        if isstring(f.i) then
            CA.Inscrire(f.i, { titre = f.t or "", auteur = f.a or "?" })
        end
    end
end)

-- ── La file des pages sales ─────────────────────────────────────────────────
--
--  RIEN N'EST « SAUVÉ » TANT QUE LE SERVEUR NE L'A PAS DIT. La première version
--  marquait la page propre à l'envoi : un refus (anti-flood, encre) la perdait
--  définitivement, sans un mot. Ici chaque page modifiée entre dans une file,
--  la file réémet toutes les deux secondes tant que l'accusé n'est pas revenu,
--  et elle SURVIT à la fenêtre — fermer le cahier n'abandonne pas l'encre en
--  vol.
CL.Sales = CL.Sales or {}     -- [page] = texte à faire accepter
CL.Item  = CL.Item or nil     -- le cahier auquel la file appartient

local function PousserFile()
    if not CL.Item then return end

    local page = next(CL.Sales)
    if not page then
        timer.Remove("ARK_Academie_CahierRetry")
        return
    end

    net.Start("ARK_Academie_CahierEcrire")
    net.WriteString(CL.Item)
    net.WriteUInt(page, 8)
    net.WriteString(CL.Sales[page])
    net.SendToServer()

    -- tant que la file n'est pas vide, on repousse — l'accusé la vide
    timer.Create("ARK_Academie_CahierRetry", 2, 1, PousserFile)
end

function CL.Salir(page, texte)
    CL.Sales[page] = texte
    PousserFile()
end

net.Receive("ARK_Academie_CahierEcrit", function()
    local page = net.ReadUInt(8)
    local ok   = net.ReadBool()

    if ok then
        CL.Sales[page] = nil
        if next(CL.Sales) then PousserFile() end
        return
    end

    -- Refus : la page reste dans la file, le retry la représentera. Si c'est
    -- l'encre qui manque, le serveur a déjà notifié — recharger un encrier
    -- suffira, la page partira au tour suivant.
end)

-- ── Demander l'ouverture (depuis le sac) ────────────────────────────────────

function CL.Ouvrir(slotID)
    net.Start("ARK_Academie_CahierOuvrir")
    net.WriteUInt(slotID, 16)
    net.SendToServer()
end

--- Ouvre SON carnet sans savoir dans quelle case il est : le serveur cherche,
--- nous renvoie le numero, et on repasse par le chemin normal. Deux allers-
--- retours, mais aucune ligne de logique du cahier recopiee.
function CL.OuvrirSien()
    net.Start("ARK_Academie_CahierSien")
    net.SendToServer()
end

net.Receive("ARK_Academie_CahierSien", function()
    local slot = net.ReadUInt(16)
    if slot > 0 then CL.Ouvrir(slot) end
end)

concommand.Add("ark_academie_carnet", CL.OuvrirSien)

-- ── L'écran ─────────────────────────────────────────────────────────────────

net.Receive("ARK_Academie_CahierOuvrir", function()
    local n = net.ReadUInt(17)
    local blob = net.ReadData(n)
    local d = util.JSONToTable(util.Decompress(blob) or "") or nil
    if not d or not Charte() then return end

    if IsValid(CL.Frame) then CL.Frame:Remove() end

    -- Un autre cahier s'ouvre : la file de l'ancien n'a plus d'objet.
    if CL.Item ~= d.item then
        CL.Sales = {}
        timer.Remove("ARK_Academie_CahierRetry")
    end
    CL.Item = d.item

    local pages = {}
    -- Les clés d'un JSON sont des chaînes : on les ramène à des nombres, sinon
    -- aucune page ne se retrouve.
    for k, v in pairs(d.pages or {}) do
        local i = tonumber(k)
        if i then pages[i] = tostring(v) end
    end

    local page = 1
    local carMax = d.carMax or 1400

    local f = PAP.Fenetre{
        title = "CAHIER",
        sub = (d.titre ~= "" and d.titre or "Sans titre") .. "   ·   " .. (d.auteur or "?"),
        w = 780, h = 860, accent = PAP.BLEU,
    }
    CL.Frame = f

    -- ── le titre ────────────────────────────────────────────────────────────
    local entete = PAP.Fiche(f.Body, { h = 66, accent = PAP.BLEU })
    entete:Dock(TOP)
    entete:DockMargin(0, 0, 0, S(UI.SP.sm))

    local renommer = PAP.Bouton(entete, "RENOMMER", { style = "ghost", h = 38 })
    renommer:Dock(RIGHT)
    renommer:SetWide(S(150))
    renommer:DockMargin(S(UI.SP.sm), S(14), S(34), S(14))

    local titre = PAP.Champ(entete, "Titre du cahier", { host = f })
    titre:Dock(FILL)
    titre:DockMargin(S(34), S(14), 0, S(14))
    titre:SetValue(d.titre or "")

    renommer.DoClick = function()
        net.Start("ARK_Academie_CahierTitre")
        net.WriteString(d.item)
        net.WriteString(string.sub(titre:GetValue() or "", 1, d.titreMax or 48))
        net.SendToServer()
    end

    -- ── la barre du bas : navigation + encre (créée AVANT la feuille : l'ordre
    -- de création décide du docking, un FILL posé d'abord ne laisse rien) ─────
    local pied = vgui.Create("EditablePanel", f.Body)
    pied:Dock(BOTTOM)
    pied:SetTall(S(56))

    -- ── la feuille ──────────────────────────────────────────────────────────
    -- ON ECRIT SUR LES LIGNES, PAS AU-DESSUS. Le pas de la reglure est la
    -- HAUTEUR REELLE de la police, mesuree une fois : c'est l'interligne que le
    -- champ multiligne emploie. Un pas choisi au juge ferait deriver le texte
    -- d'une ligne toutes les dix, et le cahier aurait l'air faux sans qu'on
    -- puisse dire pourquoi.
    surface.SetFont(PAP.F("Manuscrit"))
    local _, PAS = surface.GetTextSize("A")
    local MARGE_G, HAUT = S(56), S(18)

    local feuille = PAP.Fiche(f.Body, { h = 90, corne = false })
    feuille:Dock(FILL)
    feuille:DockMargin(0, 0, 0, S(UI.SP.sm))

    local champ = vgui.Create("DTextEntry", feuille)
    champ:Dock(FILL)
    champ:DockMargin(MARGE_G + S(6), HAUT, S(24), S(34))
    champ:SetMultiline(true)
    champ:SetFont(PAP.F("Manuscrit"))
    champ:SetUpdateOnType(true)
    champ:SetDrawLanguageID(false)
    champ:SetVerticalScrollbarEnabled(true)
    champ:SetTextColor(PAP.ENCRE)
    champ:SetCursorColor(PAP.ENCRE)
    -- transparent : la reglure de la feuille doit rester visible dessous
    champ.Paint = function(self)
        self:DrawTextEntryText(PAP.ENCRE, PAP.C(PAP.ROUGE, 90), PAP.ENCRE_FORT)
    end

    -- la règle du clavier, recopiée d'UI.Input : un DTextEntry brut n'en hérite pas
    champ.OnGetFocus  = function() f:SetKeyboardInputEnabled(true) end
    champ.OnLoseFocus = function() f:SetKeyboardInputEnabled(false) end

    -- clamp dur au quota de la page (pattern des missives), et la plume qui
    -- gratte : le seul retour qui dise qu'on ecrit vraiment sur du papier
    champ.OnChange = function(self)
        local t = self:GetValue() or ""
        if #t > carMax then
            self:SetValue(string.sub(t, 1, carMax))
            self:SetCaretPos(carMax)
            PAP.Son("rature")
            return
        end
        if #t ~= self.ArkDernier then
            self.ArkDernier = #t
            PAP.Son("plume")
        end
    end

    -- compteur + rappel d'encre, peints par la carte (aucune allocation : les
    -- chaînes sont mémorisées par valeur)
    feuille.PaintInner = function(_, w, h)
        PAP.Reglure(0, HAUT - PAS, w - S(18), h - HAUT - S(20), MARGE_G, PAS, PAS)

        local t = champ:GetValue() or ""
        local cle = #t .. "/" .. carMax
        if feuille._cpt ~= cle then feuille._cpt = cle end
        draw.SimpleText(feuille._cpt, UI.F("Tiny"), w - S(24), h - S(10),
            #t >= carMax and PAP.ROUGE or PAP.ENCRE_MORTE,
            TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    end

    -- ── la logique de page ──────────────────────────────────────────────────
    local function Sauver()
        local t = string.sub(champ:GetValue() or "", 1, carMax)
        if t == (pages[page] or "") then return end

        -- Le cache local sert à l'AFFICHAGE (retour sur la page) ; la vérité
        -- de sauvegarde, c'est la file : la page y reste tant que le serveur
        -- n'a pas dit oui, et la file survit à la fenêtre.
        pages[page] = t
        CL.Salir(page, t)
    end

    local function Aller(p)
        Sauver()
        local avant = page
        page = math.Clamp(p, 1, d.pagesMax or 24)
        champ:SetValue(pages[page] or "")
        if page ~= avant then PAP.Son("page") end
    end

    -- ── remplir le pied ─────────────────────────────────────────────────────
    local suivante = PAP.Bouton(pied, "PAGE SUIVANTE", { style = "primary", h = 48 })
    suivante:Dock(RIGHT)
    suivante:SetWide(S(190))
    suivante:DockMargin(S(UI.SP.xs), 0, 0, 0)
    suivante.DoClick = function() Aller(page + 1) end

    local precedente = PAP.Bouton(pied, "PRECEDENTE", { style = "ghost", h = 48 })
    precedente:Dock(RIGHT)
    precedente:SetWide(S(160))
    precedente:DockMargin(S(UI.SP.xs), 0, 0, 0)
    precedente.DoClick = function() Aller(page - 1) end

    local etat = vgui.Create("DPanel", pied)
    etat:Dock(FILL)
    etat.Paint = function(_, w, h)
        PAP.Texte("PAGE  " .. page .. " / " .. (d.pagesMax or 24), UI.F("Num"),
            0, h * 0.5 - S(12), PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        -- la jauge d'encre : elle dit ce qui reste AVANT d'écrire une page
        local frac = math.Clamp(CL.Encre / CL.EncreMax, 0, 1)
        local bx, bw, bh = S(200), w - S(210), S(10)
        if bw > S(60) then
            PAP.Texte("ENCRE  " .. CL.Encre, UI.F("Tiny"), bx, h * 0.5 - S(16),
                PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            surface.SetDrawColor(PAP.C(PAP.OMBRE, 30))
            surface.DrawRect(bx, h * 0.5 - S(8), bw, bh)
            surface.SetDrawColor(frac < 0.15 and PAP.ROUGE or PAP.ENCRE)
            surface.DrawRect(bx, h * 0.5 - S(8), math.floor(bw * frac), bh)
            surface.SetDrawColor(PAP.C(PAP.ENCRE, 110))
            surface.DrawOutlinedRect(bx, h * 0.5 - S(8), bw, bh, 1)
        end
    end

    champ:SetValue(pages[page] or "")

    -- Fermer, c'est sauvegarder — par TOUTES les portes. `OnRemove` couvre la
    -- croix (Close → Remove), ECHAP (le Think de la charte appelle Close) ET le
    -- Remove() direct quand une autre ouverture remplace la fenêtre : un
    -- override de Close seul ratait ce dernier chemin.
    f.OnRemove = function()
        if IsValid(champ) then Sauver() end
    end
end)

-- ── Le sac : « Ouvrir le cahier » ───────────────────────────────────────────
--
--  Branché par hook plutôt qu'en modifiant `cl_slot_bag.lua` : l'inventaire n'a
--  pas de point d'extension pour les menus, mais il relit `ArkItemConfig` — la
--  clé `cahier`/`cahier_vierge` y est, et ce fichier fournit l'action.
hook.Add("ARK_InventorySlotMenu", "AcademieCahierMenu", function(menu, slotID, itemID)
    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    if not cfg then return end

    if cfg.cahier then
        menu:AddOption("Ouvrir le cahier", function() CL.Ouvrir(slotID) end)
            :SetIcon("icon16/book_open.png")
    elseif cfg.cahier_vierge then
        menu:AddOption("Ouvrir le cahier (premiere fois)", function() CL.Ouvrir(slotID) end)
            :SetIcon("icon16/book.png")
    end
end)

