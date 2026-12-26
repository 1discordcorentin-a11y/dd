-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/lbdh_parc/client/44_gestion_ecran.lua
--[[ LBDH : gestion du parc (outil du staff), la colonne de droite (catalogue, postes, véhicule, réglages du parc) et le cadre de l'outil (RCD.ParcGestion), sortis de cl_parc_gestion.lua le 11/11 ]]

local P = RCD.Parc
local S = P.S
local I = P.IG -- (partagé)
local G -- (partagé)
I.Lier("G", function(v) G = v end)
local Rendre -- (partagé)
I.Lier("Rendre", function(v) Rendre = v end)
local A = Limule.GetAddon("lbdh_parc") -- messages réseau de la lib (shared/20_reseau.lua)
local Couper = RCD.LBDH_Couper
local Envoyer, Toast, Par, Parc, Veh = I.Envoyer, I.Toast, I.Par, I.Parc, I.Veh -- (partagé)
local Modele, Postes, EnvoyerParc, EnvoyerGroupe, Catalogue, FinPose = I.Modele, I.Postes, I.EnvoyerParc, I.EnvoyerGroupe, I.Catalogue, I.FinPose -- (partagé)
local Titre, BoutonLib, Rouge, Demander, Colonne, Liste = I.Titre, I.BoutonLib, I.Rouge, I.Demander, I.Colonne, I.Liste -- (partagé)
local Mort, Colonne1, Centre = I.Mort, I.Colonne1, I.Centre -- (partagé)

-- Pièces de la boîte de droite
local function Champ(p, y, valeur, mono)
    local e = vgui.Create("LimuleUIEntry", p)
    e:SetPos(S(18), y)
    e:SetSize(p:GetWide() - S(36), S(40))
    if mono then e:SetMono(true) end
    e:SetValue(valeur or "")
    e.entry.LBDH_LangueBrut = true -- nom ou chemin tapé par le staff : jamais traduit
    return e, y + S(40) + S(10)
end
local function Etiquette(p, y, t)
    local UI = Limule.UI
    local l = vgui.Create("Panel", p)
    l:SetPos(S(20), y)
    l:SetSize(p:GetWide() - S(40), S(22))
    l:SetMouseInputEnabled(false)
    l.Paint = function(_, w, h) UI.TextMid(UI.Ellipsis(t, UI.Font(13, 500), w), UI.Font(13, 500), 0, h / 2, UI.Colors.Text2) end
    return y + S(24)
end
local function BoutonBoite(p, y, txt, ico, style, clic)
    local b = BoutonLib(p, S(18), y, p:GetWide() - S(36), S(42), txt, ico, style == "or" and "primary" or "secondary", clic)
    if style == "rouge" then Rouge(b) end
    return y + S(42) + S(10), b
end
-- valeur et deux flèches (LimuleUIIconButton) : peinture par défaut
local function Ligne(p, y, valeur, moins, plus)
    local UI = Limule.UI
    local l = vgui.Create("Panel", p)
    l:SetPos(S(18), y)
    l:SetSize(p:GetWide() - S(36), S(42))
    l.Paint = function(_, w, h)
        local C = UI.Colors
        P.Cadre(0, 0, w, h, S(10), C.Surface2, C.Line)
        local f14 = UI.Font(14, 600)
        UI.TextMid(UI.Ellipsis(valeur(), f14, w - S(110)), f14, S(14), h / 2, C.Accent)
    end
    for i, fct in ipairs({ moins, plus }) do
        local b = vgui.Create("LimuleUIIconButton", l)
        b:SetIcon(i == 1 and "caret-left" or "caret-right", 16, "bold")
        b:SetSize(S(34), S(34))
        b:SetPos(l:GetWide() - (i == 1 and S(80) or S(40)), S(4))
        b.DoClick = function() fct() end
    end
    return y + S(42) + S(10)
end

-- Droite : ajouter un véhicule (recherche, catégories, liste)
local function DroiteCatalogue(p, g)
    local UI = Limule.UI
    Titre(p, S(18), S(22), "Ajouter un véhicule")
    if not g then
        local l = vgui.Create("Panel", p)
        l:SetPos(S(18), S(46)) l:SetSize(p:GetWide() - S(36), S(30))
        l.Paint = function(_, w, h) UI.TextMid("Crée d'abord la liste du parc (au milieu).", UI.Font(14, 500), 0, h / 2, UI.Colors.Text2) end
        return
    end
    local rech = vgui.Create("LimuleUIEntry", p)
    rech:SetPos(S(18), S(46))
    rech:SetSize(p:GetWide() - S(36), S(38))
    rech:SetPlaceholder(P.Tr("Rechercher (nom ou classe)…"))
    rech:SetValue(G.recherche or "")
    rech.entry.LBDH_LangueBrut = true
    local cats = { "Tous", "Chars", "Simfphys", "LVS", "Avions", "Autres" }
    local x, y = S(18), S(94)
    local boutons = {}
    for _, c in ipairs(cats) do
        local b = BoutonLib(p, x, y, nil, S(30), c, nil, "secondary", function() G.cat = c G.remplir() end)
        if x + b:GetWide() > p:GetWide() - S(18) then
            x, y = S(18), y + S(36)
            b:SetPos(x, y)
        end
        b.Think = function(s)
            local base = vgui.GetControlTable("LimuleUIButton").Think
            if base then base(s) end
            local v = (G and G.cat or "Tous") == c and "primary" or "secondary"
            if s.variant ~= v then s:SetVariant(v) end
        end
        boutons[#boutons + 1] = b
        x = x + b:GetWide() + S(6)
    end
    y = y + S(30) + S(12)
    local sc = vgui.Create("LimuleUIScroll", p)
    sc:SetPos(S(18), y)
    sc:SetSize(p:GetWide() - S(28), p:GetTall() - y - S(14))
    function G.remplir()
        sc:Clear()
        local q = string.lower(string.Trim(rech:GetValue() or ""))
        local n = 0
        for _, it in ipairs(Catalogue()) do
            if (G.cat or "Tous") ~= "Tous" and it.cat ~= G.cat then continue end
            if q ~= "" and not string.find(string.lower(it.nom), q, 1, true) and not string.find(string.lower(it.classe), q, 1, true) then continue end
            n = n + 1
            if n > 240 then break end
            local b = sc:Add("DButton")
            b:Dock(TOP)
            b:DockMargin(0, 0, S(10), S(6))
            b:SetTall(S(70))
            b:SetText("")
            local function Dedans()
                for _, v in ipairs(G.d.vehicules) do if v.groupe == g.id and v.classe == it.classe then return true end end
                return false
            end
            b.DoClick = function()
                if Dedans() then P.Son("clic") Toast("Déjà dans ce parc") return end
                P.Son("piece")
                Envoyer("vehicule_ajouter", { groupe = g.id, classe = Couper(it.classe, 96), nom = Couper(it.nom, 192) })
                Toast(it.nom .. " ajouté au parc")
            end
            b.Paint = function(s, w, h)
                local C = UI.Colors
                P.Cadre(0, 0, w, h, S(10), s:IsHovered() and C.Hover or C.Surface2, s:IsHovered() and C.Line2 or C.Line)
                if it.icone then
                    render.PushFilterMin(TEXFILTER.ANISOTROPIC)
                    render.PushFilterMag(TEXFILTER.LINEAR)
                    surface.SetDrawColor(255, 255, 255)
                    surface.SetMaterial(it.icone)
                    surface.DrawTexturedRect(S(6), (h - S(60)) / 2, S(60), S(60))
                    render.PopFilterMag()
                    render.PopFilterMin()
                end
                local f14, f13 = UI.Font(14, 600), UI.Font(13, 500)
                UI.TextMid(UI.Ellipsis(it.nom, f14, w - S(120)), f14, S(76), h / 2 - S(11), C.Text)
                UI.TextMid(UI.Ellipsis(it.classe, f13, w - S(120)), f13, S(76), h / 2 + S(12), C.Text3)
                if Dedans() then
                    P.Disque(w - S(24), h / 2, S(11), C.Accent)
                    P.Icone("coche", w - S(24), h / 2, 14, C.OnAccent)
                else
                    P.Icone("plus", w - S(24), h / 2, 18, s:IsHovered() and C.AccentHover or C.Accent)
                end
                return true
            end
        end
    end
    rech.OnChange = function(_, v) G.recherche = v G.remplir() end
    G.remplir()
end

-- Droite : ajouter des postes (par arme ; un clic coche ou décoche, la flèche ouvre l'arme)
local function DroitePostes(p, g)
    local UI = Limule.UI
    Titre(p, S(18), S(22), "Ajouter un poste")
    if not g then return end
    local postes = {}
    for _, x in ipairs(g.postes) do postes[x] = true end
    local tous = g.tous
    local fams, ordre = {}, {}
    for _, j in ipairs(Postes()) do
        local f = P.Famille(j)
        if not fams[f.nom] then fams[f.nom] = {} end
        table.insert(fams[f.nom], j)
    end
    for _, f in ipairs(P.Familles) do if fams[f.nom] then ordre[#ordre + 1] = f.nom end end
    local function Compte(nom)
        local n = 0
        for _, j in ipairs(fams[nom]) do if postes[j] then n = n + 1 end end
        return n
    end
    local function Sauver()
        local l = {}
        for k in pairs(postes) do l[#l + 1] = k end
        table.sort(l)
        EnvoyerGroupe(g, g.nom, tous or #l == 0, l)
    end
    local sc = vgui.Create("LimuleUIScroll", p)
    sc:SetPos(S(18), S(46))
    sc:SetSize(p:GetWide() - S(28), p:GetTall() - S(46) - S(70))
    local zone = sc:Add("Panel")
    zone:Dock(TOP)
    local W = p:GetWide() - S(46)
    local fP = UI.Font(13, 500)
    local hp = S(30) -- hauteur d'une pilule
    local pos, blocs = {}, {}
    local cx, cy = 0, 0
    local function Placer(q, tw, retrait)
        tw = math.min(tw, W - (retrait or 0))
        if cx + tw > W then cx, cy = retrait or 0, cy + hp + S(6) end
        q.x, q.y, q.w = cx, cy, tw
        pos[#pos + 1] = q
        cx = cx + tw + S(6)
    end
    Placer({ t = "tous", l = "Tous les postes" }, UI.TextW("Tous les postes", fP) + S(26))
    for _, nom in ipairs(ordre) do
        local l = nom .. "  " .. #fams[nom]
        Placer({ t = "fam", f = nom, l = l }, UI.TextW(l, fP) + S(26) + S(20))
        if G.famOuverte == nom then
            local y0 = cy + hp + S(6)
            cx, cy = S(10), y0
            for _, j in ipairs(fams[nom]) do
                local n = P.NomPoste(j)
                Placer({ t = "job", j = j, l = n }, UI.TextW(n, fP) + S(24), S(10))
            end
            blocs[#blocs + 1] = { y0 - S(4), cy + hp + S(4) }
            cx, cy = 0, cy + hp + S(12)
        end
    end
    zone:SetTall(cy + hp)
    local function Etat(q)
        if q.t == "tous" then return tous end
        if tous then return false end
        if q.t == "job" then return postes[q.j] == true end
        local n = Compte(q.f)
        return n == #fams[q.f] and true or (n > 0 and "partiel" or false)
    end
    zone:SetCursor("hand")
    zone.Paint = function(s)
        local C = UI.Colors
        local mx, my = s:ScreenToLocal(gui.MouseX(), gui.MouseY())
        for _, bl in ipairs(blocs) do UI.RoundRect(0, bl[1], W, bl[2] - bl[1], S(10), C.Surface2) end
        for _, q in ipairs(pos) do
            local on = Etat(q)
            local survol = s:IsHovered() and mx >= q.x and mx <= q.x + q.w and my >= q.y and my <= q.y + hp
            local fond = on == true and UI.Mix(C.Surface2, C.Accent, 0.22) or (on == "partiel" and UI.Mix(C.Surface2, C.Accent, 0.10) or (survol and C.Hover or C.Surface3))
            UI.Pill(q.x, q.y, q.w, hp, fond)
            local tc = on and C.Accent or C.Text2
            if q.t == "fam" then
                UI.TextMid(UI.Ellipsis(q.l, fP, q.w - S(36)), fP, q.x + S(13), q.y + hp / 2, tc)
                P.Icone(G.famOuverte == q.f and "chevron_g" or "chevron_d", q.x + q.w - S(16), q.y + hp / 2, 14, tc)
            else
                UI.TextMid(UI.Ellipsis(q.l, fP, q.w - S(16)), fP, q.x + q.w / 2, q.y + hp / 2, tc, TEXT_ALIGN_CENTER)
            end
        end
    end
    zone.OnMousePressed = function(s)
        local mx, my = s:ScreenToLocal(gui.MouseX(), gui.MouseY())
        for _, q in ipairs(pos) do
            if mx >= q.x and mx <= q.x + q.w and my >= q.y and my <= q.y + hp then
                if q.t == "fam" and mx >= q.x + q.w - S(28) then
                    G.famOuverte = G.famOuverte ~= q.f and q.f or nil
                    P.Son(G.famOuverte and "ouvrir" or "fermer")
                    Rendre()
                    return
                end
                if q.t == "tous" then
                    tous, postes = true, {}
                elseif q.t == "fam" then
                    if tous then tous, postes = false, {} end
                    local plein = Compte(q.f) == #fams[q.f]
                    for _, j in ipairs(fams[q.f]) do postes[j] = (not plein) or nil end
                else
                    if tous then tous, postes = false, {} end
                    postes[q.j] = not postes[q.j] or nil
                end
                if not tous and table.IsEmpty(postes) then tous = true end
                P.Son("piece")
                Sauver()
                return
            end
        end
    end
    BoutonBoite(p, p:GetTall() - S(60), "Terminé", "coche", nil, function() G.droite = "catalogue" Rendre() end)
end

-- Types d'escouade par camp, dans l'ordre des régiments puis du menu des escouades (ww2_squads)
local function TypesParCamp()
    local W = WW2Squads
    local camps = { { id = "GER", nom = "Axe", types = {} }, { id = "US", nom = "Alliés", types = {} } }
    if not (W and istable(W.SquadTypes)) then return camps end
    local regs = {}
    for r in pairs(W.SquadTypes) do regs[#regs + 1] = r end
    local R = istable(W.Regiments) and W.Regiments or {}
    table.sort(regs, function(a, b) return ((R[a] or {}).ordre or 99) < ((R[b] or {}).ordre or 99) end)
    local vus = {}
    for _, r in ipairs(regs) do
        local fac = (R[r] or {}).faction
        for _, c in ipairs(camps) do
            if c.id == fac then
                for _, t in ipairs(W.SquadTypes[r] or {}) do
                    if isstring(t.id) and not vus[t.id] then vus[t.id] = true c.types[#c.types + 1] = { id = t.id, l = t.label or t.id } end
                end
            end
        end
    end
    return camps
end

-- Bloc « Escouades » : un clic coche ou décoche un type ; rend la nouvelle hauteur
local function Escouades(p, y, esc)
    local UI = Limule.UI
    local fP = UI.Font(13, 500)
    local hp = S(30)
    local W = p:GetWide() - S(36)
    local pos = {}
    local cy = 0
    for _, c in ipairs(TypesParCamp()) do
        if #c.types == 0 then continue end
        pos[#pos + 1] = { t = "camp", l = c.nom, x = 0, y = cy }
        cy = cy + S(22)
        local cx = 0
        for _, t in ipairs(c.types) do
            local tw = math.min(UI.TextW(P.Tr(t.l), fP) + S(26), W)
            if cx > 0 and cx + tw > W then cx, cy = 0, cy + hp + S(6) end
            pos[#pos + 1] = { t = "type", id = t.id, l = P.Tr(t.l), x = cx, y = cy, w = tw }
            cx = cx + tw + S(6)
        end
        cy = cy + hp + S(12)
    end
    local zone = vgui.Create("Panel", p)
    zone:SetPos(S(18), y)
    zone:SetSize(W, math.max(cy, S(24)))
    zone:SetCursor("hand")
    zone.Paint = function(s)
        local C = UI.Colors
        if #pos == 0 then UI.TextMid("Addon des escouades absent.", fP, 0, S(12), C.Text2) return end
        local mx, my = s:ScreenToLocal(gui.MouseX(), gui.MouseY())
        for _, q in ipairs(pos) do
            if q.t == "camp" then
                UI.TextMid(q.l, UI.Font(13, 600), 0, q.y + S(10), C.Text3)
            else
                local on = esc[q.id] == true
                local survol = s:IsHovered() and mx >= q.x and mx <= q.x + q.w and my >= q.y and my <= q.y + hp
                UI.Pill(q.x, q.y, q.w, hp, on and UI.Mix(C.Surface2, C.Accent, 0.22) or (survol and C.Hover or C.Surface3))
                UI.TextMid(UI.Ellipsis(q.l, fP, q.w - S(16)), fP, q.x + q.w / 2, q.y + hp / 2, on and C.Accent or C.Text2, TEXT_ALIGN_CENTER)
            end
        end
    end
    zone.OnMousePressed = function(s)
        local mx, my = s:ScreenToLocal(gui.MouseX(), gui.MouseY())
        for _, q in ipairs(pos) do
            if q.t == "type" and mx >= q.x and mx <= q.x + q.w and my >= q.y and my <= q.y + hp then
                esc[q.id] = not esc[q.id] or nil
                P.Son("piece")
                return
            end
        end
    end
    return y + zone:GetTall() + S(4)
end

-- Droite : un véhicule du parc
local function DroiteVehicule(p, g)
    local v = Veh()
    Titre(p, S(18), S(22), "Véhicule du parc")
    local y = S(48)
    y = Etiquette(p, y, "Nom affiché aux joueurs")
    local champ
    champ, y = Champ(p, y, v.nom)
    local skin = v.skin or 0
    local info = util.GetModelInfo(Modele(v.classe))
    local nbSkins = math.max(1, info and tonumber(info.SkinCount) or 1)
    y = Etiquette(p, y, "Peinture par défaut")
    y = Ligne(p, y, function() return skin == 0 and "D'origine" or ("Peinture " .. skin) end,
        function() skin = (skin - 1) % nbSkins end, function() skin = (skin + 1) % nbSkins end)
    -- escouades qui le sortent à la place du poste (11/11) ; aucune : la liste des postes du parc s'applique
    local esc = {}
    for _, t in ipairs(v.escouades or {}) do esc[t] = true end
    y = Etiquette(p, y, "Réservé aux escouades")
    y = Escouades(p, y, esc)
    local aide = vgui.Create("Panel", p)
    aide:SetPos(S(20), y)
    aide:SetSize(p:GetWide() - S(40), S(42))
    aide:SetMouseInputEnabled(false)
    aide.Paint = function(_, w)
        local UI = Limule.UI
        local f13 = UI.Font(13, 500)
        local l1 = next(esc) and "Leurs membres le sortent, sans regarder le poste." or "Aucune : les postes du parc s'appliquent."
        UI.TextMid(UI.Ellipsis(P.Tr(l1), f13, w), f13, 0, S(10), UI.Colors.Text3)
        if next(esc) then UI.TextMid(UI.Ellipsis(P.Tr("Un seul à la fois par escouade."), f13, w), f13, 0, S(30), UI.Colors.Text3) end
    end
    y = y + S(46)
    if Mort(v.classe) then y = Etiquette(p, y + S(4), "Classe absente du serveur : personne ne peut la sortir.") end
    y = y + S(6)
    local b
    y, b = BoutonBoite(p, y, "Enregistrer", "coche", "or", function()
        P.Son("enregistrer")
        local l = {}
        for t in pairs(esc) do if #l < 24 then l[#l + 1] = Couper(t, 32) end end
        table.sort(l)
        Envoyer("vehicule_modifier", { id = v.id, nom = Couper(champ:GetValue() or v.nom, 192), groupe = v.groupe,
            skin = math.floor(math.Clamp(tonumber(skin) or 0, 0, 255)), escouades = l })
        Toast("Véhicule enregistré")
    end)
    b.noClickSound = true
    BoutonBoite(p, y, "Retirer du parc", "corbeille", "rouge", function()
        Demander({
            kind = "danger", guard = false,
            title = "Retirer ce véhicule du parc ?",
            text = "Les joueurs ne pourront plus le sortir.",
            confirm = "Retirer", cancel = "Annuler",
            onConfirm = function()
                if not G then return end
                G.droite, G.veh = "catalogue", nil
                P.Son("retour")
                Envoyer("vehicule_retirer", { id = v.id })
            end,
        })
    end)
end

-- Droite : renommer le parc, son modèle de PNJ, le supprimer
local function DroiteParc(p, g)
    local pc = Parc()
    Titre(p, S(18), S(22), "Réglages du parc")
    local y = S(48)
    y = Etiquette(p, y, "Nom du parc")
    local nom, modele
    nom, y = Champ(p, y, pc.nom)
    y = Etiquette(p, y, "Modèle du PNJ")
    modele, y = Champ(p, y, pc.modele, true)
    y = y + S(6)
    local b
    y, b = BoutonBoite(p, y, "Enregistrer", "coche", "or", function()
        P.Son("enregistrer")
        local n = string.Trim(nom:GetValue() or "")
        if n == "" then n = pc.nom end
        EnvoyerParc(pc, n, modele:GetValue(), pc.groupes)
        -- la liste du parc porte le même nom (elle reste en coulisse)
        if g and g.nom ~= n then EnvoyerGroupe(g, n, g.tous, g.postes) end
        G.droite = "catalogue"
        Toast("Parc enregistré")
    end)
    b.noClickSound = true
    nom.OnEnter = function() b:DoClick() end
    BoutonBoite(p, y, "Supprimer ce parc", "corbeille", "rouge", function() I.SupprimerParc(pc) end)
end

-- Supprimer un parc (bouton de la barre d'outils du parc et réglages du parc), après confirmation
function I.SupprimerParc(pc)
    if not pc then return end
    Demander({
        kind = "danger",
        title = "Supprimer ce parc ?",
        text = "Le PNJ et ses plateformes sont retirés de la carte. Les véhicules déjà sortis restent en jeu.",
        confirm = "Supprimer", cancel = "Annuler",
        onConfirm = function()
            if not G then return end
            P.Son("retour")
            G.droite, G.veh = "catalogue", nil
            Envoyer("parc_supprimer", { id = pc.id })
            Toast("Parc supprimé")
        end,
    })
end

local function Droite(f)
    local W, H = f:GetWide(), f:GetTall()
    local p = Colonne(f, W - S(470), S(118), S(410), H - S(118) - S(40))
    if not Parc() then return end
    local g = Liste()
    local mode = G.droite or "catalogue"
    if mode == "veh" and not Veh() then mode = "catalogue" end
    if mode == "veh" then DroiteVehicule(p, g)
    elseif mode == "postes" then DroitePostes(p, g)
    elseif mode == "parc" then DroiteParc(p, g)
    else DroiteCatalogue(p, g) end
end

--------------------------------------------------------------------------------
-- L'outil
--------------------------------------------------------------------------------
local function Fermer()
    local f = G and G.frame
    if not IsValid(f) or f.ferme then return end
    f.ferme = true
    P.Son("fermer")
    f:AlphaTo(0, 0.12, 0, function() if IsValid(f) then f:Remove() end end)
end

Rendre = function()
    if not G or not IsValid(G.frame) then return end
    -- un panneau intérieur, vidé et refait à chaque réponse du serveur
    if IsValid(G.corps) then G.corps:Remove() end
    local f = vgui.Create("Panel", G.frame)
    G.corps = f
    f:SetPos(0, 0)
    f:SetSize(G.frame:GetWide(), G.frame:GetTall())
    Colonne1(f)
    Centre(f)
    Droite(f)
    P.BoutonFermer(f, f:GetWide() - S(82), S(30), S(42), Fermer)
end
I.Poser("Rendre", Rendre)

function RCD.ParcGestion(d)
    local UI = P.UI()
    if not UI then P.SansLib() return end
    if G and IsValid(G.frame) and not G.frame.ferme then
        local avant = {}
        for _, p in ipairs(G.d.parcs) do avant[p.id] = true end
        G.d = d
        -- nouveau parc : on le choisit
        if G.nouveau then
            for _, p in ipairs(d.parcs) do if not avant[p.id] then G.parc, G.droite, G.nouveau = p.id, "catalogue", nil end end
        end
        if d.choisi and Par(d.parcs, d.choisi) then G.parc, G.droite, G.veh = d.choisi, "catalogue", nil end
        if not Parc() then G.parc = d.parcs[1] and d.parcs[1].id or nil end
        if G.droite == "veh" and not Veh() then G.droite, G.veh = "catalogue", nil end
        if G.pose then return end
        Rendre()
        return
    end
    I.Poser("catalogue", nil)
    G = { d = d, droite = "catalogue" }
    I.Poser("G", G)
    G.parc = (d.choisi and Par(d.parcs, d.choisi)) and d.choisi or (d.parcs[1] and d.parcs[1].id or nil)
    local f = vgui.Create("EditablePanel")
    G.frame = f
    f:SetSize(ScrW(), ScrH())
    f:SetPos(0, 0)
    f:MakePopup()
    f:SetAlpha(0)
    f:AlphaTo(255, 0.16, 0)
    P.Son("ouvrir")
    f.Paint = function(_, w, h)
        local C = UI.Colors
        -- voile du thème, à l'opacité des autres menus LBDH ; les trois colonnes sont des cadres pleins
        surface.SetDrawColor(UI.Alpha(C.Veil, 110))
        surface.DrawRect(0, 0, w, h)
    end
    f.PaintOver = function()
        local C = UI.Colors
        UI.TextMid("Gestion du parc", UI.Font(24, 700), S(60), S(52), C.Text)
        UI.TextMid("Outil du staff  ·  " .. (G and G.d.carte or game.GetMap()), UI.Font(14, 500), S(60), S(86), C.Text2)
    end
    f.OnRemove = function(s)
        -- Remove() est différé : une ancienne fenêtre ne doit pas effacer l'état de la nouvelle (cf. cl_parc)
        if G and G.frame ~= s then return end
        hook.Remove("OnPauseMenuShow", "LBDH_Parc_Gestion")
        if G and G.pose then FinPose(false) end
        G = nil
        I.Poser("G", nil)
    end
    -- Échap : revient au catalogue à droite, puis ferme l'outil ; le menu du jeu ne s'ouvre pas. Pendant une
    -- pose (outil caché) ou devant une question de la lib, Échap n'est pas pris ici.
    hook.Add("OnPauseMenuShow", "LBDH_Parc_Gestion", function()
        if not (G and IsValid(G.frame) and G.frame == f) or not f:IsVisible() or f.ferme then return end
        if IsValid(UI.Dialog) then return end
        -- limule_menu ouvert par-dessus (réglages du concessionnaire) : son Échap le ferme, lui d'abord
        if IsValid(UI.Menu) and not UI.Menu.closing then return end
        if G.droite ~= "catalogue" then
            G.droite, G.veh = "catalogue", nil
            P.Son("fermer")
            Rendre()
        else
            Fermer()
        end
        return false
    end)
    Rendre()
end

-- Pour l'aperçu sans GMod et le diagnostic : l'état de l'outil ouvert, l'écran de droite choisi
function P.GestionEtat() return G end
function P.GestionDroite(mode, veh, famille, categorie)
    if not (G and IsValid(G.frame)) then return end
    G.droite, G.veh = mode, veh
    if famille then G.famOuverte = famille end
    if categorie then G.cat = categorie end
    Rendre()
end

-- L'échelle ou le thème de la lib changent : l'outil ouvert se refait
local function Refaire()
    if not (G and IsValid(G.frame)) or G.pose then return end
    timer.Simple(0, function() if G and IsValid(G.frame) then Rendre() end end)
end
hook.Add("Limule.UI.ScaleChanged", "LBDH_Parc_Gestion", Refaire)
hook.Add("Limule.UI.ThemeChanged", "LBDH_Parc_Gestion", Refaire)
hook.Add("Limule.LanguageChanged", "LBDH_Parc_Gestion", Refaire)


-- État complet envoyé par le serveur (message sans schéma : JSON compressé, lu à la main)
A.Net.Receive("gestion_etat", function()
    local n = net.ReadUInt(16)
    local d = util.JSONToTable(util.Decompress(net.ReadData(n)) or "")
    if not istable(d) then return end
    d.parcs, d.groupes, d.vehicules = d.parcs or {}, d.groupes or {}, d.vehicules or {}
    for _, p in ipairs(d.parcs) do p.groupes, p.plateformes = p.groupes or {}, p.plateformes or {} end
    for _, g in ipairs(d.groupes) do g.postes = g.postes or {} end
    RCD.ParcGestion(d)
end)

