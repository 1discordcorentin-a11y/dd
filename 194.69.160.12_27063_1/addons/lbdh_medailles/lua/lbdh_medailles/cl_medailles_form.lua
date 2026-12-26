-- oink.industries
-- lua source: addons/lbdh_medailles/lua/lbdh_medailles/cl_medailles_form.lua
--[[
    LBDH - Medailles : FORMULAIRE « Nouvelle médaille » (direction). CLIENT.
    Ouvert par le bouton « Nouvelle médaille » du menu !medailles (cl_medailles_menu.lua). Trois etapes : le
    libelle, le PNG a cliquer dans la liste des fichiers REELLEMENT montes sur ce client, la categorie.
    L'ordre part au serveur (LBDH_Medailles.RequestAdd), qui verifie le droit et revalide tout.

    Refait le 10/11 avec les composants de LimuleLib v3 seulement, comme le menu : LimuleUIEntry (libelle,
    recherche), LimuleUIScroll (liste des PNG), LimuleUIButton (categories, annuler, creer), LimuleUIIconButton
    (croix), dessin par UI.RoundRect / UI.DrawIcon / UI.TextMid, polices UI.Font(13, 14, 20), couleurs lues
    dans UI.Colors au dessin. Avant : DFrame, DTextEntry, DLabel, DButton peints a la main, polices Arial.

    Sorti de cl_medailles_menu.lua pour garder des fichiers de taille raisonnable.
]]

local M = LBDH_Medailles
local Tr = M.Tr
local CROCHET = "LBDH_MedaillesFormulaire"

-- "us_medals/croix_de_fer.png" -> "Croix De Fer" : pre-remplit le libelle.
local function PrettyName(png)
    local s = string.match(png or "", "([^/]+)%.png$") or ""
    s = string.gsub(s, "[_%-]+", " ")
    s = string.gsub(s, "(%a)([%w]*)", function(a, b) return string.upper(a) .. b end)
    return string.Trim(s)
end

-- Scan RECURSIF : les PNG sont ranges par pack ("us_medals/", "all_medals/"...).
-- Renvoie des chemins relatifs a materials/lbdh_medailles/.
local function ScanPngs(rel, out, depth)
    out, depth = out or {}, depth or 0
    local base = "materials/" .. M.Config.MatFolder
    local dir = (rel == "") and base or (base .. "/" .. rel)

    local files, dirs = file.Find(dir .. "/*", "GAME")
    for _, fn in ipairs(files or {}) do
        if string.match(string.lower(fn), "%.png$") then
            out[#out + 1] = (rel == "") and fn or (rel .. "/" .. fn)
        end
    end
    if depth < 3 then   -- garde-fou : pas de descente infinie
        for _, d in ipairs(dirs or {}) do
            ScanPngs((rel == "") and d or (rel .. "/" .. d), out, depth + 1)
        end
    end
    return out
end

-- surCreation(id, cat) : appele quand l'ordre de creation est parti (le menu l'ecrit dans sa ligne d'etat).
function LBDH_Medailles.OuvrirFormulaire(surCreation)
    if IsValid(M.Formulaire) then M.Formulaire:Remove() end
    M.Formulaire = nil

    local UI = M.UIv3()
    if not UI then return end

    local S = UI.S
    local pad = S(20)
    local W, H = S(580), S(600)
    local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)
    local cx, cw = bx + pad, W - 2 * pad

    -- hauteurs (dans la boite) des trois etapes, de l'etat et des boutons
    local y1, y2, y3 = S(78), S(152), S(432)
    local listeY, listeH = y2 + S(64), S(208)
    local etatY = S(516)
    local boutonH = S(38)

    local fr = vgui.Create("EditablePanel")
    M.Formulaire = fr
    fr:SetPos(0, 0)
    fr:SetSize(ScrW(), ScrH())
    fr:MakePopup()
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.16, 0)

    -- sansSon : la creation vient de jouer le sien
    local function Fermer(sansSon)
        if not IsValid(fr) or fr.ferme then return end
        fr.ferme = true
        if sansSon ~= true then UI.Sound("close") end
        fr:AlphaTo(0, 0.12, 0, function() if IsValid(fr) then fr:Remove() end end)
    end
    fr.Fermer = Fermer

    fr.OnRemove = function()
        if M.Formulaire ~= nil and M.Formulaire ~= fr then return end -- un formulaire plus recent a pris la place
        M.Formulaire = nil
        hook.Remove("OnPauseMenuShow", CROCHET)
    end

    -- Echap : le formulaire se ferme, le menu derriere reste ouvert.
    hook.Add("OnPauseMenuShow", CROCHET, function()
        local f = M.Formulaire
        if not (IsValid(f) and f.Fermer) then return end
        f.Fermer()
        return false
    end)

    -- Message du bouton « Créer » : efface des que l'admin corrige quelque chose, sinon une vieille erreur
    -- resterait affichee alors que tout est bon.
    local status = { txt = "" }
    local sel = { png = nil, cat = M.Config.OtherCategory.id }
    local labelEntry

    local usedBy = {}
    for _, m in ipairs(M.Catalog) do
        usedBy[string.lower(m.png or "")] = m.label
    end

    -- Etat courant du formulaire : ce qui bloquerait la creation, dit en clair.
    local function Validate()
        local label = string.Trim(labelEntry:GetValue() or "")
        local png   = sel.png
        if not png then return nil, nil, "Clique un PNG dans la liste (étape 2)." end
        if label == "" then return nil, nil, "Renseigne le libellé affiché (étape 1)." end
        if not M.IsSafePng(png) then
            -- la raison est traduite ici : accolee au nom du fichier, la version anglaise ne la reconnaitrait pas
            return nil, nil, png .. " : " .. Tr(M.PngProblem(png))
        end
        local id = M.IdFromPng(png)
        if id == "" then return nil, nil, "Nom de fichier inutilisable : " .. png end
        if M.ById[id] then
            return nil, nil, string.format("Déjà utilisé par la médaille « %s ».", M.ById[id].label)
        end
        return id, png, nil
    end

    fr.Paint = function(s, w, h)
        local C = UI.Colors
        local f13 = UI.Font(13, 500)
        surface.SetDrawColor(UI.Alpha(C.Veil, 110))
        surface.DrawRect(0, 0, w, h)

        UI.RoundRect(bx, by, W, H, S(12), C.Line)
        UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, C.Surface1)

        -- en-tete : icone dans un rond, titre, aide
        local r = S(18)
        UI.RoundRect(bx + pad, by + pad, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
        UI.DrawIcon("plus", bx + pad + r, by + pad + r, 18, C.Accent)
        local tx = bx + pad + r * 2 + S(12)
        UI.TextMid("Nouvelle médaille", UI.Font(20, 700), tx, by + pad + S(8), C.Text)
        UI.TextMid("Le PNG doit déjà être livré dans le pack de contenu", f13, tx, by + pad + S(29), C.Text2)

        UI.TextMid("1. Libellé affiché dans le jeu", f13, cx, by + y1 + S(9), C.Text2)
        UI.TextMid("2. Clique le PNG (materials/lbdh_medailles/, sous-dossiers compris)", f13, cx, by + y2 + S(9), C.Text2)
        UI.TextMid("3. Catégorie", f13, cx, by + y3 + S(9), C.Text2)

        -- cadre de la liste des fichiers
        UI.RoundRect(cx, by + listeY, cw, listeH, S(10), C.Line)
        UI.RoundRect(cx + 1, by + listeY + 1, cw - 2, listeH - 2, S(10) - 1, C.Surface2)

        -- etat permanent : jamais d'echec muet
        local txt, col, icone = status.txt, C.Bad, "x-circle"
        if txt == "" then
            local id, _, err = Validate()
            if err then
                txt, col, icone = err, C.Text3, "info"
            else
                txt, col, icone = string.format("Prêt : identifiant « %s »", id), C.Ok, "check-circle"
            end
        end
        UI.DrawIcon(icone, cx + S(7), by + etatY, 14, col)
        UI.TextMidFit(s, txt, f13, cx + S(22), by + etatY, cw - S(22), col)
    end
    -- un clic sur le voile ne fait rien : le formulaire se ferme par sa croix, « Annuler » ou Echap

    local croix = vgui.Create("LimuleUIIconButton", fr)
    croix:SetIcon("x", 16)
    croix:SetPos(bx + W - pad - croix:GetWide(), by + pad + S(4))
    croix.DoClick = function() Fermer() end

    ---------------------------------------------------------------------------
    -- 1. Libelle
    ---------------------------------------------------------------------------
    local touche = false -- l'admin a ecrit lui-meme : on ne pre-remplit plus
    labelEntry = vgui.Create("LimuleUIEntry", fr)
    labelEntry:SetPos(cx, by + y1 + S(22))
    labelEntry:SetSize(cw, S(38))
    labelEntry:SetPlaceholder(Tr("Médaille du Mérite"))
    labelEntry.entry.LBDH_LangueBrut = true -- texte de l'admin : jamais traduit
    labelEntry.OnChange = function()
        touche = true
        status.txt = ""
    end

    ---------------------------------------------------------------------------
    -- 2. Fichier PNG
    ---------------------------------------------------------------------------
    -- On liste les PNG REELLEMENT montes cote client (workshop + FastDL) plutot que de faire taper le nom de
    -- fichier a l'aveugle : une faute de frappe faisait echouer la creation.
    local attenteRecherche = Tr("Rechercher un fichier…")
    local search
    if UI.SearchField then
        search = UI.SearchField(fr, attenteRecherche)
        search.entry:DockMargin(S(32), 0, S(8), 0)
    else
        search = vgui.Create("LimuleUIEntry", fr)
        search:SetPlaceholder(attenteRecherche)
    end
    search:SetPos(cx, by + y2 + S(22))
    search:SetSize(cw, S(34))
    search.entry.LBDH_LangueBrut = true
    search.noEnterSound = true

    local list = vgui.Create("LimuleUIScroll", fr)
    list:SetPos(cx + S(6), by + listeY + S(6))
    list:SetSize(cw - S(12), listeH - S(12))

    local found = ScanPngs("")
    table.sort(found)

    local function Ligne(png)
        local taken = usedBy[string.lower(png)]
        -- Un PNG peut etre present sur CE client mais impossible a publier (espace / accent dans le chemin) :
        -- on le montre quand meme, avec la raison, sinon l'admin cherche pourquoi son fichier « n'apparait pas ».
        local bad = (not M.IsSafePng(png)) and M.PngProblem(png) or nil
        local upper = (not bad) and M.HasUpper(png)
        local note, noteCol
        if bad then
            note, noteCol = bad, "Bad"
        elseif taken then
            note, noteCol = "Déjà pris : " .. taken, "Text3"
        elseif upper then
            note, noteCol = "Majuscules : passées en minuscules dans le pack", "Warn"
        end
        local mat = Material(M.Config.MatFolder .. "/" .. png, "smooth mips")
        local image = mat and not mat:IsError()

        local row = list:Add("DButton")
        row:SetText("")
        row:Dock(TOP)
        row:DockMargin(0, 0, 0, S(2))
        row:SetTall(S(44))
        row.Paint = function(s, w, h)
            local C = UI.Colors
            local on = (sel.png == png)
            local hov = UI.Anim(s, "h", (s:IsHovered() and not on) and 1 or 0, 20)
            if on then
                UI.RoundRect(0, 0, w, h, S(6), UI.Mix(C.Surface2, C.Accent, 0.16))
            elseif hov > 0 then
                UI.RoundRect(0, 0, w, h, S(6), UI.Alpha(C.Surface3, 255 * hov))
            end
            if image then
                M.DessinerMat(mat, S(8) + S(31), h / 2, S(62), S(34), (taken or bad) and 90 or 255)
            else
                UI.DrawIcon("file-image", S(8) + S(31), h / 2, 18, C.Text3)
            end

            local nameCol = C.Text
            if bad then nameCol = C.Bad
            elseif taken then nameCol = C.Text3
            elseif on then nameCol = C.AccentText end
            local f13 = UI.Font(13, 500)
            local large = w - S(80) - S(10)
            UI.TextMidFit(s, png, f13, S(80), note and (h / 2 - S(9)) or h / 2, large, nameCol)
            if note then
                UI.TextMidFit(s, note, f13, S(80), h / 2 + S(9), large, C[noteCol])
            end
            return true
        end
        row.DoClick = function()
            if bad then
                status.txt = png .. " : " .. Tr(bad)
                UI.Sound("error")
                return
            end
            sel.png = png
            sel.cat = M.CategoryOf({ png = png })   -- deduite du dossier
            status.txt = ""
            -- Pre-remplit le libelle tant que l'admin n'a rien ecrit lui-meme.
            if not touche then labelEntry:SetValue(PrettyName(png)) end
            UI.Sound("pick")
        end
    end

    local function RebuildList()
        local filter = string.lower(string.Trim(search:GetValue() or ""))
        list:Clear()
        list:GetVBar():SetScroll(0)

        local shown = 0
        for _, png in ipairs(found) do
            if filter == "" or string.find(string.lower(png), filter, 1, true) then
                shown = shown + 1
                Ligne(png)
            end
        end

        if shown == 0 then
            local empty = list:Add("Panel")
            empty:Dock(TOP)
            empty:SetTall(S(64))
            empty.Paint = function(_, _, h)
                local C = UI.Colors
                local f13 = UI.Font(13, 500)
                if #found > 0 then
                    UI.TextMid("Aucun fichier ne correspond à la recherche.", f13, S(10), h / 2 - S(10), C.Text2)
                    UI.TextMid(string.format("%d PNG détectés au total.", #found), f13, S(10), h / 2 + S(10), C.Text3)
                else
                    UI.TextMid("Aucun PNG trouvé dans materials/lbdh_medailles/.", f13, S(10), h / 2 - S(10), C.Bad)
                    UI.TextMid("Le pack de contenu n'est pas monté sur ton client : redémarre GMod.", f13,
                        S(10), h / 2 + S(10), C.Text3)
                end
            end
        end
    end
    search.OnChange = function() RebuildList() end
    RebuildList()

    ---------------------------------------------------------------------------
    -- 3. Categorie (onglet dans lequel la medaille apparaitra). Pre-selectionnee d'apres le sous-dossier
    --    du PNG, modifiable pour les PNG a la racine.
    ---------------------------------------------------------------------------
    local cats = {}
    for _, c in ipairs(M.Config.Categories) do cats[#cats + 1] = c end
    cats[#cats + 1] = M.Config.OtherCategory
    local px = cx
    for _, c in ipairs(cats) do
        local b = M.Pastille(UI, fr, c.label, nil,
            function() return sel.cat == c.id end,
            function()
                sel.cat = c.id
                status.txt = ""
            end)
        b:SetPos(px, by + y3 + S(22))
        px = px + b:GetWide() + S(8)
    end

    ---------------------------------------------------------------------------
    -- Boutons
    ---------------------------------------------------------------------------
    local ecart = S(12)
    local bw = math.floor((cw - ecart) / 2)
    local annuler = vgui.Create("LimuleUIButton", fr)
    annuler:SetVariant("secondary")
    annuler:SetLabel("Annuler")
    annuler:SetPos(cx, by + H - pad - boutonH)
    annuler:SetSize(bw, boutonH)
    annuler.DoClick = function() Fermer() end

    local create = vgui.Create("LimuleUIButton", fr)
    create:SetVariant("primary")
    create:SetIcon("check")
    create:SetLabel("Créer la médaille")
    create:SetPos(cx + bw + ecart, by + H - pad - boutonH)
    create:SetSize(bw, boutonH)
    create.noClickSound = true
    create.DoClick = function()
        local id, png, err = Validate()
        if err then
            status.txt = err
            UI.Sound("error")
            return
        end
        UI.Sound("success")
        M.RequestAdd(id, string.Trim(labelEntry:GetValue()), png, sel.cat)
        if surCreation then surCreation(id, sel.cat) end
        Fermer(true)
    end

    fr.champLibelle, fr.champRecherche = labelEntry, search
    UI.Sound("open")
    return fr
end

-- L'echelle de l'interface ou la langue (lbdh_langue) change : le formulaire se ferme (le menu derriere se
-- refait, il suffit de le rouvrir).
local function Retirer()
    if IsValid(LBDH_Medailles.Formulaire) then LBDH_Medailles.Formulaire:Remove() end
end
hook.Add("Limule.UI.ScaleChanged", CROCHET, Retirer)
hook.Add("LBDH_LangueChangee", CROCHET, Retirer)

