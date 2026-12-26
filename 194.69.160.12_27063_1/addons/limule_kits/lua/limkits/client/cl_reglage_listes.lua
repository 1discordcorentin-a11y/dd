-- oink.industries
-- lua source: addons/limule_kits/lua/limkits/client/cl_reglage_listes.lua
--[[ limule_kits : éditeur à cocher des kits par poste (demande du 11/11). CLIENT.

     Dans limule_menu > Armurerie > Configuration > Kits, les champs « Armes de base par job » (JobBase), « Armes
     autorisées par job » (JobAllowed) et « Armes communes » (CommonAllowed) sont des champs libres de la lib (noms
     tapés à la main). Comme l'ancien éditeur de l'ancienne lib, cette fenêtre offre une vraie liste à cocher : à
     gauche les postes DarkRP (RPExtraTeams, par catégorie), à droite les armes du catalogue (champ Weapons), avec le
     niveau requis pour les armes autorisées.
     Ouverture : le bouton « Ouvrir la liste à cocher » de la même page (champ custom « Listes » déclaré dans
     sh_serverconfig.lua), ou la commande console limkits_listes.

     Enregistrement : dans la MÊME config que le menu (data/limule/config/limkits.json), par l'API publique de la lib
     (Limule.Config.Open / Limule.Config.Save, config/cl_config.lua). Le serveur (config/sv_config.lua) vérifie la
     permission limkits.config avant de lire quoi que ce soit, borne le message (64 Ko, 2 envois par seconde), passe
     les valeurs par les mêmes contrôles que la page (types, bornes, et les validate de sh_serverconfig.lua : poste
     inconnu de DarkRP, arme absente du catalogue), garde l'historique, détecte un conflit avec un autre admin et
     envoie les nouvelles valeurs aux joueurs. Pas de message réseau de plus : un message à soi aurait dû refaire
     tout cela à la main. La vérification à la saisie est rejouée ici avant l'envoi (message en bas de la fenêtre).

     Fenêtre : EditablePanel plein écran (voile, boîte centrée en UI.RoundRect), composants LimuleUI* seulement,
     couleurs lues dans UI.Colors au dessin, tailles en UI.S, polices UI.Font 13, 14 et 20, icônes 14, 16 et 18.
     Échap (OnPauseMenuShow, retiré à la fermeture) ou la croix ferment ; avec des changements non enregistrés, la
     première demande prévient, la deuxième ferme. La fenêtre se déclare comme fenêtre de la lib (UI.Dialog, comme
     la recherche du menu, ui/menu/cl_find.lua) : ouverte au-dessus de limule_menu, Échap la ferme elle et non le
     menu, quel que soit l'ordre des hooks. Elle n'ouvre donc ni UI.Confirm ni UI.Prompt (qui la remplaceraient). ]]

LimKits = LimKits or {}
LimKits.Listes = LimKits.Listes or {}
local Ed = LimKits.Listes

local CFG = "limkits"
local PERM = "limkits.config" -- permission de la config (défaut de Limule.Config.Register : « <id>.config »)
local CLES = { "JobBase", "JobAllowed", "CommonAllowed" }
local HOOK_ECHAP = "LimKits.Listes"
local ATTENTE_MAX = 8 -- secondes sans réponse du serveur

local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIEntry", "LimuleUINumber", "LimuleUIScroll" }
local function UIv3()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Veil and UI.S and UI.Font and UI.DrawIcon
        and UI.RoundRect and UI.Rect and UI.Dot and UI.Pill and UI.Text and UI.TextMid and UI.TextMidFit and UI.TextW
        and UI.Mix and UI.Alpha and UI.Anim and UI.Sound) then
        return nil
    end
    if not (L.Config and L.Config.Open and L.Config.Save and L.Table and L.Table.DeepEqual and L.Notify) then return nil end
    for _, nom in ipairs(COMPOSANTS) do
        if not vgui.GetControlTable(nom) then return nil end
    end
    return UI
end
Ed.UIv3 = UIv3

-- Texte français → anglais (lbdh_langue) pour ce que la lib replie ou dessine elle-même (notifications, texte
-- d'attente d'un champ) ; le reste est traduit au dessin.
local function Tr(texte)
    local Lg = LBDH_Langue
    if Lg and Lg.T then return Lg.T(texte) end
    return texte
end

local function Plur(n, un, plusieurs)
    return string.format(n == 1 and un or plusieurs, n)
end

local function Fold(s)
    local Str = Limule and Limule.String
    if Str and Str.Fold then return (Str.Fold(Str.Lower and Str.Lower(s) or string.lower(s))) end
    return string.lower(s)
end

-- Nom du poste sans le symbole de tête (✠, ✪ : Manrope ne les a pas). Même remède que l'armurerie.
local function NomPoste(job)
    local V = LimKits.V3
    if V and V.JobLabel then return V.JobLabel(Tr(job)) end
    return tostring(job)
end

local ONGLETS = {
    { cle = "JobBase", label = "Armes de base", icon = "package",
      aide = "Fournies d'office avec le kit du poste." },
    { cle = "JobAllowed", label = "Armes autorisées", icon = "crosshair",
      aide = "Au choix du poste à l'armurerie, avec le niveau requis (0 : aucun)." },
    { cle = "CommonAllowed", label = "Armes communes", icon = "users-three",
      aide = "Au choix de tous les postes, en plus des leurs." },
}

-- « Cochées » d'abord : ce que le poste a déjà se voit sans chercher (une arme décochée reste à sa place
-- jusqu'au prochain changement de poste, d'onglet ou de recherche).
local GROUPES = {
    { id = "cochees", titre = "Cochées" },
    { id = "primary", titre = "Armes principales" },
    { id = "secondary", titre = "Armes secondaires" },
    { id = "equipment", titre = "Équipements" },
    { id = "hors", titre = "Hors catalogue" },
    { id = "installees", titre = "Autres armes installées" },
}

-- Icône et couleur (nom dans UI.Colors) du message du bas, selon son genre.
local GENRES = {
    repos = { "info", "Text3" }, modif = { "pencil-simple", "Text2" }, envoi = { "paper-plane-tilt", "Text2" },
    ok = { "check-circle", "Ok" }, warn = { "warning", "Warn" }, bad = { "x-circle", "Bad" },
}

-- === Données ======================================================================

local function Egal(a, b) return Limule.Table.DeepEqual(a, b) end

-- Liste à cocher en cours : st.base = valeurs reçues du serveur, st.work = valeurs cochées.
local function Selection(st, cle, job)
    if cle == "CommonAllowed" then return st.work.CommonAllowed end
    return job and st.work[cle][job]
end

local function Contient(liste, class)
    for _, c in ipairs(liste or {}) do if c == class then return true end end
    return false
end

local function EstCoche(st, cle, job, class)
    local t = Selection(st, cle, job)
    if not t then return false end
    if cle == "JobAllowed" then return t[class] ~= nil end
    return Contient(t, class)
end

local function Nombre(st, cle, job)
    local t = Selection(st, cle, job)
    if not t then return 0 end
    return cle == "JobAllowed" and table.Count(t) or #t
end

-- Un poste qui n'était pas enregistré et qu'on vide retourne à « absent » (pas d'entrée vide ajoutée au fichier).
local function Nettoyer(st, cle, job)
    if cle == "CommonAllowed" or not job then return end
    local t = st.work[cle][job]
    if t and next(t) == nil and st.base[cle][job] == nil then st.work[cle][job] = nil end
end

local function Basculer(st, cle, job, class)
    if cle == "CommonAllowed" then
        local t = st.work.CommonAllowed
        for i, c in ipairs(t) do
            if c == class then table.remove(t, i) return false end
        end
        t[#t + 1] = class
        return true
    end
    if not job then return false end
    local t = st.work[cle][job]
    if not t then t = {} st.work[cle][job] = t end
    local coche
    if cle == "JobAllowed" then
        if t[class] ~= nil then
            t[class] = nil
            coche = false
        else
            local avant = st.base.JobAllowed[job]
            t[class] = (avant and avant[class]) or 0
            coche = true
        end
    else
        coche = true
        for i, c in ipairs(t) do
            if c == class then table.remove(t, i) coche = false break end
        end
        if coche then t[#t + 1] = class end
    end
    Nettoyer(st, cle, job)
    return coche
end

local function PosteModifie(st, cle, job)
    if cle == "CommonAllowed" then return not Egal(st.work.CommonAllowed, st.base.CommonAllowed) end
    return not Egal(st.work[cle][job], st.base[cle][job])
end

local function Modifie(st, cle) return not Egal(st.work[cle], st.base[cle]) end

-- Nombre de changements à enregistrer : un par poste modifié et par onglet, un pour les armes communes.
local function Changements(st)
    if not st.charge then return 0 end
    local n = 0
    for _, cle in ipairs({ "JobBase", "JobAllowed" }) do
        local vus = {}
        for job in pairs(st.work[cle]) do vus[job] = true end
        for job in pairs(st.base[cle]) do vus[job] = true end
        for job in pairs(vus) do
            if PosteModifie(st, cle, job) then n = n + 1 end
        end
    end
    if Modifie(st, "CommonAllowed") then n = n + 1 end
    return n
end

-- Catalogue reçu (champ Weapons) : classe -> { name, category, weight }.
local function Catalogue(st)
    if st.cat then return st.cat end
    local cat = {}
    local liste = st.valeurs and st.valeurs.Weapons
    if istable(liste) then
        for _, e in ipairs(liste) do
            if istable(e) and isstring(e.class) and e.class ~= "" then
                cat[e.class] = { name = (isstring(e.name) and e.name ~= "") and e.name or e.class,
                                 category = e.category or "equipment", weight = tonumber(e.weight) or 0 }
            end
        end
    else
        for class, d in pairs(LimKits.Config and LimKits.Config.WeaponDatabase or {}) do
            cat[class] = { name = d.name or class, category = d.category or "equipment", weight = tonumber(d.weight) or 0 }
        end
    end
    st.cat = cat
    return cat
end

-- Nom lisible d'une arme hors catalogue (nom de l'armurerie, sinon celui de l'arme installée, sinon sa classe).
local function NomHors(class)
    local V = LimKits.V3
    if V and V.Info then
        local ok, info = pcall(V.Info, class)
        if ok and istable(info) and isstring(info.name) then return info.name end
    end
    return class
end

-- Postes affichés à gauche : ceux de DarkRP par catégorie (ordre du serveur), puis ceux des réglages que DarkRP ne
-- connaît plus (« Hors DarkRP » : on peut encore les vider).
local function Postes(st)
    local groupes, vus, index = {}, {}, {}
    if istable(RPExtraTeams) then
        for _, job in ipairs(RPExtraTeams) do
            if istable(job) and isstring(job.name) and job.name ~= "" and not vus[job.name] then
                vus[job.name] = true
                local nomCat = isstring(job.category) and job.category ~= "" and job.category or "Autres postes"
                local g = index[nomCat]
                if not g then g = { titre = nomCat, postes = {} } index[nomCat] = g groupes[#groupes + 1] = g end
                g.postes[#g.postes + 1] = job.name
            end
        end
    end
    local hors = {}
    for _, cle in ipairs({ "JobBase", "JobAllowed" }) do
        for job in pairs(st.base[cle]) do
            if not vus[job] then vus[job] = true hors[#hors + 1] = job end
        end
    end
    table.sort(hors)
    if #hors > 0 then groupes[#groupes + 1] = { titre = "Hors DarkRP", postes = hors, hors = true } end
    return groupes
end

-- Armes affichées à droite, par groupe, filtrées par la recherche.
local function Armes(st, cle, job, filtre)
    local cat = Catalogue(st)
    local par = { cochees = {}, primary = {}, secondary = {}, equipment = {}, hors = {}, installees = {} }
    local pris = {}
    local function ok(nom, class) return filtre == "" or string.find(Fold(nom .. " " .. class), filtre, 1, true) end
    local function groupe(class, g) return EstCoche(st, cle, job, class) and par.cochees or g end

    for class, d in pairs(cat) do
        local g = groupe(class, par[d.category] or par.equipment)
        if ok(d.name, class) then g[#g + 1] = { class = class, name = d.name, weight = d.weight } end
        pris[class] = true
    end

    -- Hors catalogue : ce que le poste a déjà (à retirer, ou arme de base comme les outils et la radio) ; pour les
    -- armes de base, aussi ce que les autres postes ont déjà (raccourci vers les outils courants).
    local function ajouterHors(class)
        if pris[class] or not isstring(class) then return end
        pris[class] = true
        local nom = NomHors(class)
        local g = groupe(class, par.hors)
        if ok(nom, class) then g[#g + 1] = { class = class, name = nom, weight = 0 } end
    end
    local sel = Selection(st, cle, job)
    if sel then
        if cle == "JobAllowed" then for class in pairs(sel) do ajouterHors(class) end
        else for _, class in ipairs(sel) do ajouterHors(class) end end
    end
    if cle == "JobBase" then
        for _, l in pairs(st.work.JobBase) do
            for _, class in ipairs(l) do ajouterHors(class) end
        end
    end

    -- Armes de base, en cherchant : les armes installées sur le serveur (le serveur accepte toute arme installée).
    if cle == "JobBase" and #filtre >= 2 and weapons.GetList then
        for _, w in ipairs(weapons.GetList() or {}) do
            local class = istable(w) and w.ClassName
            if isstring(class) and not pris[class] and #par.installees < 40 then
                local nom = isstring(w.PrintName) and w.PrintName ~= "" and w.PrintName or class
                if ok(nom, class) then
                    pris[class] = true
                    par.installees[#par.installees + 1] = { class = class, name = nom, weight = 0 }
                end
            end
        end
    end

    local out = {}
    for _, g in ipairs(GROUPES) do
        local items = par[g.id]
        if #items > 0 then
            table.sort(items, function(a, b) return string.lower(a.name) < string.lower(b.name) end)
            out[#out + 1] = { titre = g.titre, items = items }
        end
    end
    return out
end

-- Vérification à la saisie : les validate de sh_serverconfig.lua (ceux que le serveur rejoue), avant l'envoi.
local function Verifier(st)
    local def = Limule.Config.List and Limule.Config.List[CFG]
    if not def or not def.byKey then return nil end
    local prospective = table.Copy(st.valeurs or {})
    for _, cle in ipairs(CLES) do prospective[cle] = st.work[cle] end
    for _, cle in ipairs(CLES) do
        local f = def.byKey[cle]
        if f and isfunction(f.validate) and Modifie(st, cle) then
            local ok, res = pcall(f.validate, st.work[cle], prospective)
            if ok and res ~= nil and res ~= true then
                if Limule.IsError and Limule.IsError(res) then res = res:Message() end
                return tostring(res)
            end
        end
    end
    return nil
end

-- === Fenêtre ======================================================================

local function Echap()
    local fr = Ed.Frame
    if not IsValid(fr) then
        hook.Remove("OnPauseMenuShow", HOOK_ECHAP)
        return
    end
    fr:Close()
    return false
end

--[[ Ouvre l'éditeur. editeur : l'éditeur de config de la lib d'où vient le clic (rechargé après l'enregistrement),
     ou nil. st : état gardé (échelle changée), sinon chargé depuis le serveur. ]]
function Ed.Ouvrir(editeur, st)
    local UI = UIv3()
    if not UI then
        chat.AddText(Color(210, 160, 50), "[Armurerie] ", color_white, "La liste à cocher des kits demande LimuleLib v3.")
        return
    end
    if IsValid(Ed.Frame) then
        st = st or Ed.Frame.st
        editeur = editeur or (Ed.Frame.st and Ed.Frame.st.editeur)
        Ed.Frame:Remove()
    end
    st = st or { onglet = "JobBase", charge = false }
    if IsValid(editeur) then st.editeur = editeur end
    st.statut = st.statut or { genre = "repos", texte = "Chargement des réglages…" }

    local S = UI.S
    local pad, ecart = S(20), S(12)
    local W = math.min(S(1240), ScrW() - S(40))
    local H = math.min(S(780), ScrH() - S(40))
    local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)

    local ongletY = by + S(76)
    local hautY = ongletY + S(34) + S(16)
    local basY = by + H - S(74)
    local carteH = basY - S(14) - hautY
    local gaucheW = math.min(S(400), math.floor((W - 2 * pad - ecart) * 0.36))
    local droiteW = W - 2 * pad - ecart - gaucheW
    local gx = bx + pad
    local dx = gx + gaucheW + ecart
    local listeY = hautY + S(86)
    local listeH = carteH - S(86) - S(12)
    local armesY = hautY + S(118) -- sous le titre, la recherche et les titres de colonnes
    local armesH = carteH - S(118) - S(12)
    local lw = droiteW - S(24)
    local colClasse = math.floor(lw * 0.42)
    local niveauW = S(128)
    local boutonY = by + H - pad - S(34)

    local fr = vgui.Create("EditablePanel")
    fr.st = st
    Ed.Frame = fr
    fr:SetPos(0, 0)
    fr:SetSize(ScrW(), ScrH())
    fr:MakePopup()
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.16, 0)
    -- Fenêtre de la lib en cours (voir l'en-tête) : Échap au-dessus du menu, une seule fenêtre à la fois.
    if IsValid(UI.Dialog) and UI.Dialog ~= fr then UI.Dialog:Remove() end
    UI.Dialog = fr
    hook.Add("OnPauseMenuShow", HOOK_ECHAP, Echap)

    local onglets, postesListe, armesListe, recherchePoste, rechercheArme = {}, nil, nil, nil, nil
    local enregistrer, annuler, recharger, retablir, decocher
    local filtrePoste, filtreArme = "", ""
    local visiblesPostes, visiblesArmes = 0, 0
    local RemplirPostes, RemplirArmes, MajBoutons

    local function Statut(genre, texte)
        st.statut = { genre = genre, texte = texte }
    end

    -- Message du bas quand rien d'autre n'est à dire : le nombre de changements.
    local function StatutRepos()
        if not st.charge then return end
        local n = Changements(st)
        if n == 0 then
            Statut("repos", "Aucun changement. Coche ou décoche, puis enregistre.")
        else
            Statut("modif", Plur(n, "%d changement à enregistrer", "%d changements à enregistrer"))
        end
    end

    function fr:Close()
        if self.closing then return end
        if st.charge and not st.attente and Changements(st) > 0 and not st.confirmeFermer then
            st.confirmeFermer = true
            Statut("warn", "Changements non enregistrés : ferme encore pour les abandonner.")
            UI.Sound("warn")
            return
        end
        self.closing = true
        UI.Sound("close")
        self:SetMouseInputEnabled(false)
        self:SetKeyboardInputEnabled(false)
        self:AlphaTo(0, 0.12, 0, function() if IsValid(self) then self:Remove() end end)
    end

    function fr:OnRemove()
        timer.Remove("LimKits.Listes.Attente")
        if UI.Dialog == self then UI.Dialog = nil end
        if Ed.Frame == self then
            Ed.Frame = nil
            hook.Remove("OnPauseMenuShow", HOOK_ECHAP)
        end
    end

    local function Carte(C, x, y, w, h)
        UI.RoundRect(x, y, w, h, S(10), C.Line)
        UI.RoundRect(x + 1, y + 1, w - 2, h - 2, S(10) - 1, C.Surface2)
    end

    local function OngletDef()
        for _, o in ipairs(ONGLETS) do if o.cle == st.onglet then return o end end
        return ONGLETS[1]
    end

    fr.Paint = function(_, w, h)
        local C = UI.Colors
        local f13, f14 = UI.Font(13, 500), UI.Font(14, 700)
        surface.SetDrawColor(UI.Alpha(C.Veil, 110))
        surface.DrawRect(0, 0, w, h)
        UI.RoundRect(bx, by, W, H, S(12), C.Line)
        UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, C.Surface1)

        -- en-tête : icône dans un rond, titre, aide
        local r = S(18)
        UI.RoundRect(bx + pad, by + pad, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
        UI.DrawIcon("list-checks", bx + pad + r, by + pad + r, 18, C.Accent)
        local tx = bx + pad + r * 2 + S(12)
        UI.TextMid("Postes et armes des kits", UI.Font(20, 700), tx, by + pad + S(8), C.Text)
        UI.TextMid("Coche les armes de chaque poste DarkRP, puis enregistre.", f13, tx, by + pad + S(29), C.Text2)

        -- aide de l'onglet, à droite des onglets
        local dernier = onglets[#onglets]
        if IsValid(dernier) then
            local ax = dernier:GetX() + dernier:GetWide() + S(16)
            UI.TextMidFit(fr, OngletDef().aide, f13, ax, ongletY + S(17), bx + W - pad - ax, C.Text3)
        end

        -- carte de gauche : postes
        Carte(C, gx, hautY, gaucheW, carteH)
        local cy = hautY + S(21)
        UI.TextMid("Postes DarkRP", f14, gx + S(14), cy, C.Text)
        if st.onglet == "CommonAllowed" then
            local mx, my = gx + gaucheW / 2, hautY + carteH / 2
            UI.DrawIcon("users-three", mx, my - S(22), 18, C.Text3)
            UI.TextMid("Les armes communes valent pour tous les postes.", f13, mx, my + S(4), C.Text3, TEXT_ALIGN_CENTER)
        else
            UI.TextMid(tostring(visiblesPostes), f13, gx + gaucheW - S(14), cy, C.Text3, TEXT_ALIGN_RIGHT)
            if st.charge and visiblesPostes == 0 then
                UI.TextMid(filtrePoste ~= "" and "Aucun poste ne correspond." or "Aucun poste DarkRP sur ce serveur.", f13,
                    gx + gaucheW / 2, listeY + S(40), C.Text3, TEXT_ALIGN_CENTER)
            end
        end

        -- carte de droite : poste choisi, compteur, titres des colonnes
        Carte(C, dx, hautY, droiteW, carteH)
        local titre
        if st.onglet == "CommonAllowed" then titre = "Tous les postes"
        elseif st.poste then titre = NomPoste(st.poste)
        else titre = "Choisis un poste à gauche" end
        local n = st.charge and Nombre(st, st.onglet, st.poste) or 0
        local compte = Plur(n, "%d arme cochée", "%d armes cochées")
        local cw = UI.TextW(compte, f13)
        UI.TextMidFit(fr, titre, f14, dx + S(14), cy, droiteW - S(42) - cw, C.Text)
        UI.TextMid(compte, f13, dx + droiteW - S(14), cy, n > 0 and C.Accent or C.Text3, TEXT_ALIGN_RIGHT)

        -- titres des colonnes, calés sur la largeur réelle des lignes (la barre de défilement en prend un peu)
        local lx = dx + S(12)
        local ty = hautY + S(104)
        local rw = IsValid(armesListe) and armesListe:GetCanvas():GetWide() or 0
        if rw <= 0 then rw = lw end
        UI.TextMid("Arme", f13, lx + S(40), ty, C.Text3)
        UI.TextMid("Classe", f13, lx + colClasse, ty, C.Text3)
        if st.onglet == "JobAllowed" then
            UI.TextMid("Niveau requis", f13, lx + rw - S(8) - niveauW, ty, C.Text3)
            UI.TextMid("Poids", f13, lx + rw - S(8) - niveauW - S(16), ty, C.Text3, TEXT_ALIGN_RIGHT)
        else
            UI.TextMid("Poids", f13, lx + rw - S(14), ty, C.Text3, TEXT_ALIGN_RIGHT)
        end
        surface.SetDrawColor(C.Line)
        surface.DrawRect(lx, armesY - S(4), lw, 1)
        if st.charge and visiblesArmes == 0 and (st.poste or st.onglet == "CommonAllowed") then
            UI.TextMid(filtreArme ~= "" and "Aucune arme ne correspond." or "Le catalogue d'armes est vide.", f13,
                dx + droiteW / 2, armesY + S(40), C.Text3, TEXT_ALIGN_CENTER)
        end

        -- bas : trait, message
        surface.SetDrawColor(C.Line)
        surface.DrawRect(bx + 1, basY, W - 2, 1)
        local g = GENRES[st.statut.genre] or GENRES.repos
        local col = C[g[2]] or C.Text3
        local sy = boutonY + S(17)
        UI.DrawIcon(g[1], bx + pad + S(8), sy, 16, col)
        local limite = IsValid(annuler) and annuler:IsVisible() and annuler:GetX() or (IsValid(enregistrer) and enregistrer:GetX() or bx + W - pad)
        if IsValid(recharger) and recharger:IsVisible() then limite = math.min(limite, recharger:GetX()) end
        UI.TextMidFit(fr, st.statut.texte, f13, bx + pad + S(26), sy, limite - (bx + pad + S(26)) - S(16), col)
    end
    -- un clic sur le voile ne fait rien : la fenêtre se ferme par sa croix ou par Échap

    local croix = vgui.Create("LimuleUIIconButton", fr)
    croix:SetIcon("x", 16)
    croix:SetPos(bx + W - pad - croix:GetWide(), by + pad + S(4))
    croix.DoClick = function() fr:Close() end

    -- === Onglets =====================================================================

    local function MajOnglets()
        for _, b in ipairs(onglets) do
            if IsValid(b) then b:SetVariant(b.cle == st.onglet and "primary" or "secondary") end
        end
    end

    local ox = bx + pad
    for _, o in ipairs(ONGLETS) do
        local b = vgui.Create("LimuleUIButton", fr)
        b.cle = o.cle
        b:SetIcon(o.icon)
        b:SetLabel(o.label)
        b:SetPos(ox, ongletY)
        b.noClickSound = true
        b.DoClick = function()
            if st.onglet == o.cle then return end
            st.onglet = o.cle
            UI.Sound("tab")
            MajOnglets()
            RemplirPostes()
            RemplirArmes()
        end
        onglets[#onglets + 1] = b
        ox = ox + b:GetWide() + S(8)
    end
    MajOnglets()

    -- === Carte de gauche : postes ======================================================

    local function Champ(placeholder, x, y, w)
        local c
        if UI.SearchField then
            c = UI.SearchField(fr, Tr(placeholder))
            c.entry:DockMargin(S(32), 0, S(8), 0)
        else
            c = vgui.Create("LimuleUIEntry", fr)
            c:SetPlaceholder(Tr(placeholder))
        end
        c:SetPos(x, y)
        c:SetSize(w, S(34))
        c.noEnterSound = true
        return c
    end

    recherchePoste = Champ("Rechercher un poste", gx + S(12), hautY + S(40), gaucheW - S(24))
    postesListe = vgui.Create("LimuleUIScroll", fr)
    postesListe:SetPos(gx + S(12), listeY)
    postesListe:SetSize(gaucheW - S(24), listeH)

    local function Entete(parent, titre, compte)
        local p = vgui.Create("Panel", parent)
        p:Dock(TOP)
        p:SetTall(S(30))
        p:DockMargin(0, S(4), 0, 0)
        p.Paint = function(_, w, h)
            local C = UI.Colors
            local f = UI.Font(13, 700)
            local tw = UI.TextMidFit(p, titre, f, S(10), h / 2, w - S(60), C.Text3)
            if compte then UI.TextMid(tostring(compte), UI.Font(13, 500), S(10) + tw + S(8), h / 2, C.Text3) end
        end
        return p
    end

    local function LignePoste(job, hors)
        local nom = NomPoste(job)
        local b = vgui.Create("DButton", postesListe)
        b:SetText("")
        b:Dock(TOP)
        b:SetTall(S(32))
        b.Paint = function(s, w, h)
            local C = UI.Colors
            local choisi = st.poste == job
            local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 20)
            if choisi then
                UI.RoundRect(0, 0, w, h, S(6), UI.Mix(C.Surface2, C.Accent, 0.16))
                UI.RoundRect(0, S(7), S(3), h - S(14), 1, C.Accent)
            elseif hov > 0 then
                UI.RoundRect(0, 0, w, h, S(6), UI.Alpha(C.Surface3, 255 * hov))
            end
            local x = S(12)
            if PosteModifie(st, st.onglet, job) then
                UI.Dot(x + S(3), h / 2, S(6), C.Accent)
                x = x + S(14)
            end
            local n = Nombre(st, st.onglet, job)
            local txt = tostring(n)
            local f = UI.Font(13, 600)
            local pw = math.max(UI.TextW(txt, f) + S(14), S(26))
            local px = w - S(8) - pw
            if n > 0 then
                UI.Pill(px, math.Round(h / 2 - S(10)), pw, S(20), UI.Mix(C.Surface2, C.Accent, 0.18))
                UI.TextMid(txt, f, px + pw / 2, h / 2, C.Accent, TEXT_ALIGN_CENTER)
            else
                UI.TextMid("–", f, px + pw / 2, h / 2, C.Text3, TEXT_ALIGN_CENTER)
            end
            if hors then
                UI.DrawIcon("warning", px - S(14), h / 2, 14, C.Warn)
                px = px - S(24)
            end
            UI.TextMidFit(s, nom, UI.Font(13, 500), x, h / 2, px - x - S(8), (choisi or n > 0) and C.Text or C.Text2)
            return true
        end
        b.DoClick = function()
            if st.poste == job then return end
            st.poste = job
            UI.Sound("click")
            RemplirArmes()
        end
    end

    RemplirPostes = function()
        postesListe:Clear()
        postesListe:GetVBar():SetScroll(0)
        visiblesPostes = 0
        local commun = st.onglet == "CommonAllowed"
        postesListe:SetVisible(not commun)
        recherchePoste:SetVisible(not commun)
        if commun or not st.charge then return end
        local f = Fold(string.Trim(filtrePoste))
        for _, g in ipairs(Postes(st)) do
            local gardes = {}
            for _, job in ipairs(g.postes) do
                if f == "" or string.find(Fold(NomPoste(job) .. " " .. job), f, 1, true) then gardes[#gardes + 1] = job end
            end
            if #gardes > 0 then
                Entete(postesListe, g.titre, #gardes)
                for _, job in ipairs(gardes) do LignePoste(job, g.hors) end
                visiblesPostes = visiblesPostes + #gardes
            end
        end
    end
    recherchePoste.OnChange = function(_, v) filtrePoste = v or "" RemplirPostes() end

    -- === Carte de droite : armes ==========================================================

    rechercheArme = Champ("Rechercher une arme (nom ou classe)", dx + S(12), hautY + S(40), math.min(S(360), lw - S(260)))

    decocher = vgui.Create("LimuleUIButton", fr)
    decocher:SetVariant("ghost")
    decocher:SetLabel("Tout décocher")
    decocher.DoClick = function()
        local cle, job = st.onglet, st.poste
        if cle == "CommonAllowed" then st.work.CommonAllowed = {}
        elseif job and st.work[cle][job] then
            st.work[cle][job] = {}
            Nettoyer(st, cle, job)
        end
        st.confirmeFermer = nil
        StatutRepos()
        RemplirArmes()
    end

    retablir = vgui.Create("LimuleUIButton", fr)
    retablir:SetVariant("secondary")
    retablir:SetIcon("arrow-counter-clockwise")
    retablir:SetLabel("Rétablir")
    retablir.noClickSound = true
    retablir.DoClick = function()
        local cle, job = st.onglet, st.poste
        if cle == "CommonAllowed" then st.work.CommonAllowed = table.Copy(st.base.CommonAllowed)
        elseif job then st.work[cle][job] = st.base[cle][job] and table.Copy(st.base[cle][job]) or nil end
        UI.Sound("discard")
        StatutRepos()
        RemplirArmes()
    end
    retablir:SetPos(dx + droiteW - S(12) - retablir:GetWide(), hautY + S(40))
    decocher:SetPos(retablir:GetX() - S(8) - decocher:GetWide(), hautY + S(40))

    armesListe = vgui.Create("LimuleUIScroll", fr)
    armesListe:SetPos(dx + S(12), armesY)
    armesListe:SetSize(lw, armesH)

    -- Case à cocher dessinée avec les primitives de la lib.
    local function Case(x, cy, coche, hov)
        local C = UI.Colors
        local s = S(18)
        local y = math.Round(cy - s / 2)
        if coche then
            UI.RoundRect(x, y, s, s, S(4), C.Accent)
            UI.DrawIcon("check", x + s / 2, y + s / 2, 14, C.OnAccent or C.Text, "bold")
        else
            UI.RoundRect(x, y, s, s, S(4), hov > 0.5 and C.Text3 or C.Line2 or C.Line)
            UI.RoundRect(x + 1, y + 1, s - 2, s - 2, S(4) - 1, C.Surface1)
        end
    end

    local function LigneArme(item)
        local class = item.class
        local b = vgui.Create("DButton", armesListe)
        b:SetText("")
        b:Dock(TOP)
        b:SetTall(S(36))

        local niveau
        if st.onglet == "JobAllowed" then
            niveau = vgui.Create("LimuleUINumber", b)
            niveau:SetMinMax(0, 999)
            niveau:SetStep(5)
            niveau:SetSize(niveauW, S(28))
            niveau.OnChange = function(_, v)
                local t = st.poste and st.work.JobAllowed[st.poste]
                if t and t[class] ~= nil then
                    t[class] = math.Clamp(math.Round(tonumber(v) or 0), 0, 999)
                    st.confirmeFermer = nil
                    StatutRepos()
                    MajBoutons()
                end
            end
            b.PerformLayout = function(_, w, h) niveau:SetPos(w - S(8) - niveauW, math.floor((h - niveau:GetTall()) / 2)) end
        end

        local function MajNiveau()
            if not niveau then return end
            local t = st.poste and st.work.JobAllowed[st.poste]
            local v = t and t[class]
            niveau:SetVisible(v ~= nil)
            if v ~= nil then niveau:SetValue(v) end
        end
        MajNiveau()

        b.Paint = function(s, w, h)
            local C = UI.Colors
            local coche = EstCoche(st, st.onglet, st.poste, class)
            local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 20)
            if coche then
                UI.RoundRect(0, 0, w, h, S(6), UI.Mix(C.Surface2, C.Accent, 0.10))
            elseif hov > 0 then
                UI.RoundRect(0, 0, w, h, S(6), UI.Alpha(C.Surface3, 255 * hov))
            end
            Case(S(12), h / 2, coche, hov)
            UI.TextMidFit(s, item.name, UI.Font(13, coche and 600 or 500), S(40), h / 2, colClasse - S(52),
                coche and C.Text or C.Text2)
            local droite = niveau and (w - S(8) - niveauW - S(16)) or (w - S(14))
            local poids = (item.weight or 0) > 0 and string.format("%d kg", item.weight) or "–"
            UI.TextMid(poids, UI.Font(13, 500), droite, h / 2, C.Text3, TEXT_ALIGN_RIGHT)
            UI.TextMidFit(s, class, UI.Font(13, 400, { mono = true }), colClasse, h / 2,
                droite - colClasse - S(56), coche and C.Accent or C.Text3)
            return true
        end
        b.DoClick = function()
            if not (st.poste or st.onglet == "CommonAllowed") then return end
            local coche = Basculer(st, st.onglet, st.poste, class)
            UI.Sound(coche and "toggle_on" or "toggle_off")
            st.confirmeFermer = nil
            MajNiveau()
            StatutRepos()
            MajBoutons()
        end
    end

    RemplirArmes = function()
        armesListe:Clear()
        armesListe:GetVBar():SetScroll(0)
        visiblesArmes = 0
        if not st.charge then return end
        if st.onglet ~= "CommonAllowed" and not st.poste then return end
        local f = Fold(string.Trim(filtreArme))
        for _, g in ipairs(Armes(st, st.onglet, st.poste, f)) do
            Entete(armesListe, g.titre, #g.items)
            for _, item in ipairs(g.items) do LigneArme(item) end
            visiblesArmes = visiblesArmes + #g.items
        end
        MajBoutons()
    end
    rechercheArme.OnChange = function(_, v) filtreArme = v or "" RemplirArmes() end

    -- === Bas : boutons et envoi ============================================================

    enregistrer = vgui.Create("LimuleUIButton", fr)
    enregistrer:SetVariant("primary")
    enregistrer:SetIcon("check")
    enregistrer:SetLabel("Enregistrer")
    enregistrer:SetBusy(false, "Enregistrement…")
    local enrW = math.max(enregistrer:GetWide(), S(150))
    enregistrer:SetSize(enrW, S(34))
    enregistrer:SetPos(bx + W - pad - enrW, boutonY)

    annuler = vgui.Create("LimuleUIButton", fr)
    annuler:SetVariant("ghost")
    annuler:SetLabel("Annuler les changements")
    annuler.noClickSound = true
    annuler:SetPos(enregistrer:GetX() - S(8) - annuler:GetWide(), boutonY)

    recharger = vgui.Create("LimuleUIButton", fr)
    recharger:SetVariant("secondary")
    recharger:SetIcon("arrows-clockwise")
    recharger:SetLabel("Recharger")
    recharger:SetPos(annuler:GetX() - S(8) - recharger:GetWide(), boutonY)

    MajBoutons = function()
        if not IsValid(fr) then return end
        local n = Changements(st)
        enregistrer:SetEnabled(st.charge and n > 0 and not st.attente)
        annuler:SetEnabled(st.charge and n > 0 and not st.attente)
        recharger:SetVisible(st.conflit == true)
        local seul = st.onglet ~= "CommonAllowed" and not st.poste
        retablir:SetEnabled(st.charge and not seul and PosteModifie(st, st.onglet, st.poste))
        decocher:SetEnabled(st.charge and not seul and Nombre(st, st.onglet, st.poste) > 0)
    end

    local function Attendre(oui)
        st.attente = oui
        if not IsValid(enregistrer) then return end
        enregistrer:SetBusy(oui, "Enregistrement…")
        enregistrer:SetSize(enrW, S(34))
        MajBoutons()
    end

    -- Recharge l'éditeur de la lib d'où vient le clic, pour qu'il montre les valeurs enregistrées ici. S'il a des
    -- changements à lui en cours, il les garde et affiche son bandeau « modifié par ».
    local function PrevenirEditeur(rev)
        local e = st.editeur
        if not (IsValid(e) and e.id == CFG) then return end
        if isfunction(e.ChangeCount) and e:ChangeCount() == 0 and isfunction(e.Load) then
            e:Load(CFG, true)
        elseif isfunction(e.OnRemoteChange) then
            local ply = LocalPlayer()
            e:OnRemoteChange(CFG, rev, IsValid(ply) and ply:Nick() or nil)
        end
    end

    local function Charger()
        st.charge, st.conflit, st.cat, st.confirmeFermer = false, nil, nil, nil
        Statut("repos", "Chargement des réglages…")
        RemplirPostes()
        RemplirArmes()
        MajBoutons()
        local jeton = {}
        st.jeton = jeton
        Limule.Config.Open(CFG, function(values)
            if st.jeton ~= jeton then return end
            st.valeurs = istable(values) and values or {}
            st.base, st.work = {}, {}
            for _, cle in ipairs(CLES) do
                local v = st.valeurs[cle]
                if not istable(v) then v = {} end
                st.base[cle] = table.Copy(v)
                st.work[cle] = table.Copy(v)
            end
            st.cat = nil
            st.charge = true
            -- Poste de départ : celui du joueur s'il est réglable, sinon le premier de la liste.
            if not st.poste then
                local ply = LocalPlayer()
                local mien = IsValid(ply) and team.GetName(ply:Team()) or nil
                for _, g in ipairs(Postes(st)) do
                    st.poste = st.poste or g.postes[1]
                    if mien and table.HasValue(g.postes, mien) then st.poste = mien break end
                end
            end
            if not IsValid(fr) then return end
            StatutRepos()
            RemplirPostes()
            RemplirArmes()
            MajBoutons()
        end, function()
            if st.jeton ~= jeton then return end
            Limule.Notify.Show(Tr("Tu n'as pas la permission de modifier les kits."), Limule.NOTIFY.ERROR, 5)
            if IsValid(fr) then
                st.charge = false
                fr.closing = nil
                fr:Remove()
            end
        end)
        timer.Simple(ATTENTE_MAX, function()
            if st.jeton == jeton and not st.charge and IsValid(fr) then
                Statut("bad", "Pas de réponse du serveur.")
                recharger:SetVisible(true)
            end
        end)
    end

    recharger.DoClick = function() Charger() end

    annuler.DoClick = function()
        if not st.charge then return end
        for _, cle in ipairs(CLES) do st.work[cle] = table.Copy(st.base[cle]) end
        st.confirmeFermer = nil
        UI.Sound("discard")
        StatutRepos()
        RemplirArmes()
    end

    enregistrer.DoClick = function()
        if st.attente or not st.charge then return end
        local erreur = Verifier(st)
        if erreur then
            Statut("bad", erreur)
            UI.Sound("error")
            return
        end
        local changes, vus, force = {}, {}, {}
        for _, cle in ipairs(CLES) do
            if Modifie(st, cle) then
                changes[cle] = table.Copy(st.work[cle])
                vus[cle] = st.base[cle]
                if st.conflit then force[#force + 1] = cle end
            end
        end
        if next(changes) == nil then return end
        Statut("envoi", "Enregistrement…")
        Attendre(true)
        timer.Create("LimKits.Listes.Attente", ATTENTE_MAX, 1, function()
            if not IsValid(fr) or not st.attente then return end
            Statut("bad", "Pas de réponse du serveur.")
            UI.Sound("error")
            Attendre(false)
        end)
        Limule.Config.Save(CFG, changes, vus, force, function(ok, res)
            timer.Remove("LimKits.Listes.Attente")
            res = istable(res) and res or {}
            if not IsValid(fr) then return end
            Attendre(false)
            if ok then
                for cle, v in pairs(changes) do st.base[cle] = table.Copy(v) end
                -- Le serveur a pu nettoyer une valeur (espaces, bornes) : les cases suivent ce qu'il a gardé.
                for _, cle in ipairs(CLES) do
                    local v = Limule.Config.Get(CFG, cle)
                    if istable(v) and changes[cle] then st.base[cle] = table.Copy(v) st.work[cle] = table.Copy(v) end
                end
                st.conflit, st.confirmeFermer = nil, nil
                Statut("ok", "Postes et armes enregistrés.")
                UI.Sound("success")
                Limule.Notify.Show(Tr("Postes et armes des kits enregistrés."), Limule.NOTIFY.SUCCESS, 4)
                PrevenirEditeur(res.rev)
                RemplirArmes()
                return
            end
            if istable(res.conflicts) and next(res.conflicts) ~= nil then
                st.conflit = true
                Statut("warn", "Un autre admin a changé ces réglages : recharge, ou enregistre encore pour garder les tiens.")
                UI.Sound("warn")
            else
                local msg
                for _, m in pairs(res.errors or {}) do msg = msg or tostring(m) end
                Statut("bad", msg or "Refusé par le serveur.")
                UI.Sound("error")
            end
            MajBoutons()
        end)
    end

    -- L'état a changé hors des clics (aperçu, rechargement) : message, listes et boutons refaits.
    fr.Rafraichir = function()
        st.confirmeFermer = nil
        StatutRepos()
        RemplirPostes()
        RemplirArmes()
        MajBoutons()
    end
    fr.enregistrer, fr.rechercheArme = enregistrer, rechercheArme

    UI.Sound("open")
    if st.charge then
        RemplirPostes()
        RemplirArmes()
        MajBoutons()
    else
        Charger()
    end
    return fr
end

--[[ Bouton de la page de réglages (champ custom « Listes » de sh_serverconfig.lua). row : la ligne de l'éditeur de
     la lib (row.editor = l'éditeur). Sans la lib complète : rien (la lib écrit alors « Réglé ailleurs par l'addon »). ]]
function LimKits.BoutonListes(row)
    if not UIv3() then return nil end
    local b = vgui.Create("LimuleUIButton", row)
    b:SetVariant("secondary")
    b:SetIcon("list-checks")
    b:SetLabel("Ouvrir la liste à cocher")
    b.DoClick = function() Ed.Ouvrir(IsValid(row) and row.editor or nil) end
    return b
end

-- Console : limkits_listes. La permission est demandée ici par égard (le serveur la revérifie à l'ouverture et à
-- chaque enregistrement).
concommand.Add("limkits_listes", function()
    local L = Limule
    local ply = LocalPlayer()
    if L and L.Perm and L.Perm.Has and IsValid(ply) and UIv3() and not L.Perm.Has(ply, PERM) then
        L.Notify.Show(Tr("Tu n'as pas la permission de modifier les kits."), L.NOTIFY.ERROR, 5)
        return
    end
    Ed.Ouvrir()
end)

-- L'échelle de l'interface change : la fenêtre se refait à la bonne taille, les cases cochées sont gardées.
hook.Add("Limule.UI.ScaleChanged", "LimKits.Listes", function()
    if not IsValid(Ed.Frame) then return end
    timer.Simple(0, function()
        if IsValid(Ed.Frame) then Ed.Ouvrir(nil, Ed.Frame.st) end
    end)
end)

