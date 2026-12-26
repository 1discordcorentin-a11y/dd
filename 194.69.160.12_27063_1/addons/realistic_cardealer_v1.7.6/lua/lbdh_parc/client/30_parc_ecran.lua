-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/lbdh_parc/client/30_parc_ecran.lua
--[[ LBDH : parc automobile, la colonne de gauche (liste, boutons d'action), les pilules de mode et la boîte de droite (fiche, équipement, peinture), sortis de cl_parc.lua le 11/11 ]]

local P = RCD.Parc
local S = P.S
local I = P.I -- (partagé)
local A = Limule.GetAddon("lbdh_parc") -- messages réseau de la lib (shared/20_reseau.lua)
local E -- (partagé)
I.Lier("E", function(v) E = v end)
local Reconstruire -- (partagé)
I.Lier("Reconstruire", function(v) Reconstruire = v end)
local POINTS, Courant, Sorti, Peignable, Garage = I.POINTS, I.Courant, I.Sorti, I.Peignable, I.Garage -- (partagé)
local PiecesDe, SeulementArme, PeintureSimple, APeindre = I.PiecesDe, I.SeulementArme, I.PeintureSimple, I.APeindre -- (partagé)
local ValeurPiece, ChoisirPiece = I.ValeurPiece, I.ChoisirPiece -- (partagé)
local LogoEdit, ChargerFormeLogo, Vignette = I.LogoEdit, I.ChargerFormeLogo, I.Vignette -- (partagé)
local EnvoyerChoix, EnvoyerNom, PeindreLogo, Plein, BasculerPrevenir = I.EnvoyerChoix, I.EnvoyerNom, I.PeindreLogo, I.Plein, I.BasculerPrevenir -- (partagé)
local Choisir, ActionPrincipale = I.Choisir, I.ActionPrincipale -- (partagé)

-- Bouton de la lib (LimuleUIButton) posé en (x, y, w, h). Le libellé ne change pas sa largeur.
local function BoutonLib(parent, x, y, w, h, libelle, icone, variante, clic)
    local b = vgui.Create("LimuleUIButton", parent)
    b:SetVariant(variante or "secondary")
    if icone then b:SetIcon(P.Ph(icone)) end
    b:SetLabel(libelle or "")
    b:SetPos(x, y)
    b:SetSize(w, h)
    b.DoClick = clic
    return b
end
-- Change le libellé et l'icône d'un bouton posé sans toucher à sa taille
local function Relibeller(b, libelle, icone)
    local w = b:GetWide()
    if icone ~= nil then b.icon = icone ~= false and P.Ph(icone) or nil end
    b:SetLabel(libelle)
    b:SetWide(w)
end

-- État du bouton principal : libellé, icône, éteint (autre poste, plafond)
local function EtatPrincipal(x)
    local sorti = Sorti(x)
    local plein = not sorti and Plein(x)
    local txt, ico = sorti and "Rentrer le véhicule" or "Sortir le véhicule", sorti and "garage" or "cle"
    if plein then
        local pl = E.plafonds[x.id]
        txt, ico = "Plafond atteint · " .. (pl.en_jeu or 0) .. " / " .. pl.max .. " en jeu", "cadenas"
    end
    if not x.acces then txt, ico = x.raison or "Indisponible", "cadenas" end
    return txt, ico, (not x.acces) or plein
end

-- Bas gauche : le bouton doré (+ « Me prévenir » au plafond) + rentrer les véhicules autour
local function Actions(f)
    local UI = Limule.UI
    if IsValid(E.actions) then E.actions:Remove() end
    local H = f:GetTall()
    local e = Courant()
    local prevenir = e and e.acces and not Sorti(e) and Plein(e)
    local haut = S(50) + (prevenir and S(10) + S(42) or 0) + S(12) + S(34)
    local p = vgui.Create("Panel", f)
    E.actions = p
    p:SetPos(S(60), H - S(64) - haut)
    p:SetSize(S(350), haut)
    -- la liste s'arrête au-dessus du bloc : « Me prévenir » l'agrandit vers le haut
    if IsValid(E.liste_p) then
        local lp = E.liste_p
        local bas = math.min(H - S(176), p:GetY() - S(16))
        lp:SetTall(math.max(S(120), bas - lp:GetY()))
    end
    if not e then return end
    local principal = BoutonLib(p, 0, 0, S(350), S(50), "", nil, "primary", ActionPrincipale)
    principal.noClickSound = true -- ActionPrincipale joue le son du geste
    principal.Think = function(s)
        local base = vgui.GetControlTable("LimuleUIButton").Think
        if base then base(s) end
        local x = Courant()
        if not x then return end
        local txt, ico, eteint = EtatPrincipal(x)
        local busy = E.sortie ~= nil
        local cle = txt .. "|" .. ico .. "|" .. tostring(eteint) .. "|" .. tostring(busy)
        if s.cle == cle then return end
        s.cle = cle
        local C = UI.Colors
        if eteint then s:SetColors(C.Surface2, C.Surface2, C.Text2) else s.colors = nil end
        Relibeller(s, UI.Ellipsis(txt, s:LabelFont(), s:GetWide() - S(60)), ico)
        local w = s:GetWide()
        s:SetBusy(busy, "Sortie du véhicule…")
        s:SetWide(w)
    end
    local y = S(50) + S(12)
    if prevenir then
        local b = BoutonLib(p, 0, S(60), S(350), S(42), "Me prévenir quand une place se libère", "info", "secondary", function() BasculerPrevenir(e) end)
        b.noClickSound = true
        b.Think = function(s)
            local on = P.Prevenus[e.id] == true
            if s.on == on then return end
            s.on = on
            local C = UI.Colors
            if on then s:SetColors(C.Surface3, C.Hover, C.Accent) else s.colors = nil end
            Relibeller(s, on and "Tu seras prévenu" or "Me prévenir quand une place se libère", on and "coche" or "info")
        end
        y = S(60) + S(42) + S(12)
    end
    local autour = BoutonLib(p, 0, y, S(350), S(34), "Rentrer les véhicules autour de moi", "retour", "secondary", function()
        P.Son("retour")
        A.Net.SendToServer("rentrer_autour", {})
    end)
    autour.noClickSound = true
end

-- Liste de gauche, par groupe ; les véhicules des autres postes en gris à la fin
local function Liste(f)
    local UI = Limule.UI
    if IsValid(E.liste_p) then E.liste_p:Remove() end
    local H = f:GetTall()
    local sc = vgui.Create("LimuleUIScroll", f)
    E.liste_p = sc
    E.lignes = {}
    local haut = S(212) -- sous le bandeau doré
    sc:SetPos(S(60), haut)
    sc:SetSize(S(358), H - haut - S(176))
    local dernier
    local nb = {}
    for _, e in ipairs(E.liste) do local g = e.acces and e.groupe or "Autres postes" nb[g] = (nb[g] or 0) + 1 end
    local function Section(titre)
        local t = sc:Add("Panel")
        t:Dock(TOP)
        t:DockMargin(0, dernier and S(14) or 0, S(8), S(8))
        t:SetTall(S(28))
        t:SetMouseInputEnabled(false)
        t.Paint = function(_, w, h)
            -- titre du groupe et son nombre, sur une pilule opaque (lisible sur le décor)
            local C = UI.Colors
            local f13 = UI.Font(13, 600)
            local n = tostring(nb[titre] or "")
            local tw = UI.TextW(titre, f13)
            local pw = math.max(UI.TextW(n, f13) + S(14), S(24))
            local total = S(12) + tw + S(8) + pw + S(3)
            P.Cadre(0, 0, total, h, math.floor(h / 2), C.Surface1, C.Line)
            UI.TextMid(titre, f13, S(12), h / 2, C.Text2)
            UI.Pill(S(12) + tw + S(8), S(3), pw, h - S(6), C.Surface3)
            UI.TextMid(n, f13, S(12) + tw + S(8) + pw / 2, h / 2, C.Text2, TEXT_ALIGN_CENTER)
        end
        dernier = t
    end
    local groupe
    for _, e in ipairs(E.liste) do
        local g = e.acces and e.groupe or "Autres postes"
        if g ~= groupe then Section(g) groupe = g end
        local l = sc:Add("DButton")
        l:Dock(TOP)
        l:DockMargin(0, 0, S(8), S(8))
        l:SetTall(S(66))
        l:SetText("")
        l.DoClick = function() Choisir(e.id) end
        E.lignes[e.id] = l
        l.Paint = function(s, w, h)
            local C = UI.Colors
            local sel = e.id == E.sel
            local survol = s:IsHovered()
            -- cadre de la lib : bord Line, Line2 au survol, or (2 px) pour le véhicule choisi
            if sel then
                P.Cadre(0, 0, w, h, S(10), C.Accent)
                UI.RoundRect(S(2), S(2), w - S(4), h - S(4), S(10) - S(2), UI.Mix(C.Surface1, C.Accent, 0.16))
            else
                P.Cadre(0, 0, w, h, S(10), survol and UI.Mix(C.Surface1, C.Text, 0.05) or C.Surface1, survol and C.Line2 or C.Line)
            end
            local t = S(64)
            if e.icone then
                -- image du véhicule (contenu) ; un véhicule d'un autre poste est seulement voilé
                render.PushFilterMin(TEXFILTER.ANISOTROPIC)
                render.PushFilterMag(TEXFILTER.LINEAR)
                surface.SetMaterial(e.icone)
                if e.acces then surface.SetDrawColor(255, 255, 255) else surface.SetDrawColor(210, 210, 210, 150) end
                surface.DrawTexturedRect(S(18), (h - t) / 2, t, t)
                render.PopFilterMag()
                render.PopFilterMin()
            else
                P.Icone("cle", S(50), h / 2, 18, C.Line2)
            end
            local tx, droite = S(100), S(14)
            if e.acces and Sorti(e) then
                local f13 = UI.Font(13, 600)
                local tw = UI.TextW("Sorti", f13)
                UI.TextMid("Sorti", f13, w - S(14), h / 2, C.Accent, TEXT_ALIGN_RIGHT)
                P.Disque(w - S(14) - tw - S(10), h / 2, S(4), C.Accent)
                droite = S(14) + tw + S(22)
            elseif not e.acces then
                P.Icone("cadenas", w - S(24), h / 2, 14, C.Text3)
                droite = S(40)
            elseif APeindre(e) then
                P.Icone("pinceau", w - S(24), h / 2, 14, C.Text3)
                droite = S(40)
            end
            local lw = w - tx - droite
            local f14, f13 = UI.Font(14, 600), UI.Font(13, 500)
            UI.TextMid(UI.Ellipsis(e.nom, f14, lw), f14, tx, h / 2 - S(10), e.acces and C.Text or C.Text2)
            local sous = e.acces and ((e.fiche and e.fiche.sous) or e.groupe) or e.raison
            UI.TextMid(UI.Ellipsis(sous or "", f13, lw), f13, tx, h / 2 + S(11), C.Text2)
            return true
        end
        dernier = l
    end
end

-- Onglets du haut : Équipement (ou Armement) · Peinture · Fiche technique
local ONGLETS = { { "equipement", "Équipement", "outil" }, { "peinture", "Peinture", "pinceau" }, { "fiche", "Fiche technique", "info" } }
local function Pilules(f)
    local UI = Limule.UI
    if IsValid(E.pilules) then E.pilules:Remove() end
    local W = f:GetWide()
    local p = vgui.Create("Panel", f)
    E.pilules = p
    local fb = UI.Font(13, 600)
    local larg, total = {}, 0
    for i, it in ipairs(ONGLETS) do
        -- « Armement » pour un avion : place prise sur le plus long des deux noms
        larg[i] = math.max(UI.TextW(it[2], fb), it[1] == "equipement" and UI.TextW("Armement", fb) or 0) + S(16) + S(8) + S(36)
        total = total + larg[i] + (i > 1 and S(8) or 0)
    end
    p:SetSize(total, S(38))
    p:SetPos(math.Round((W - total) / 2), S(30))
    local x = 0
    for i, it in ipairs(ONGLETS) do
        local b = BoutonLib(p, x, 0, larg[i], S(38), it[2], it[3], "secondary", function()
            local e = Courant()
            if it[1] == "peinture" and not (e and APeindre(e)) then
                P.Son("clic")
                P.Notifier("Pas de peinture pour ce véhicule.", 4)
                return
            end
            if it[1] == "equipement" and not (e and PiecesDe(e)) then
                P.Son("clic")
                P.Notifier("Rien à changer sur ce véhicule.", 4)
                return
            end
            if E.mode == it[1] then return end
            E.mode = it[1]
            -- véhicule du !camo : ouvert sur son point « Peinture » ; un avion n'a pas de points
            local camo = it[1] == "peinture" and Peignable(e)
            E.pt = camo and 1 or nil
            E.cotes = {}
            P.Son(it[1] ~= "fiche" and "ouvrir" or "page")
            if camo then LBDH_Blindes.DemanderGarage(e.vid) end
            Reconstruire()
        end)
        b.noClickSound = true
        -- onglet actif en or, onglet sans objet pour ce véhicule en gris (il reste cliquable : il dit pourquoi)
        b.Think = function(s)
            local base = vgui.GetControlTable("LimuleUIButton").Think
            if base then base(s) end
            local e = Courant()
            local actif = E.mode == it[1]
            local permis = (it[1] == "fiche") or (it[1] == "peinture" and e and APeindre(e)) or (it[1] == "equipement" and e and PiecesDe(e) ~= nil)
            local arme = it[1] == "equipement" and e and SeulementArme(e) or false
            local cle = tostring(actif) .. tostring(permis) .. tostring(arme)
            if s.cle == cle then return end
            s.cle = cle
            local C = UI.Colors
            if actif then
                s:SetColors(UI.Mix(C.Surface2, C.Accent, 0.22), UI.Mix(C.Surface2, C.Accent, 0.30), C.Accent)
            elseif permis then
                s:SetColors(C.Surface2, C.Hover, C.Text2)
            else
                s:SetColors(C.Surface2, C.Surface2, C.Text3)
            end
            Relibeller(s, arme and "Armement" or it[2], arme and "viseur" or it[3])
        end
        x = x + larg[i] + S(8)
    end
end

--------------------------------------------------------------------------------
-- Boîte de droite : fiche, équipement, ou la boîte du point de peinture ouvert
--------------------------------------------------------------------------------
local ICO_FICHE = { ["Équipage"] = "equipage", ["Vitesse"] = "vitesse", ["Moteur"] = "moteur", ["Armement"] = "viseur", ["Blindage"] = "blindage" }
local ORDRE_FICHE = { "Équipage", "Vitesse", "Moteur", "Armement", "Blindage" }

-- En-tête : icône dans un rond, titre, sous-titre (texte ou fonction), croix pour refermer le point
local function EnTete(p, y, ico, titre, sous, fermer)
    local UI = Limule.UI
    local t = vgui.Create("Panel", p)
    t.noSeparator = true
    t:SetPos(S(18), y)
    t:SetSize(p:GetWide() - S(36), S(50))
    t.Paint = function(s, w, h)
        local C = UI.Colors
        local r = S(18)
        P.Disque(r, h / 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
        P.Icone(ico, r, h / 2, 18, C.Accent)
        local tx = r * 2 + S(12)
        local place = w - tx - (fermer and S(36) or 0)
        local f20, f13 = UI.Font(20, 700), UI.Font(13, 500)
        UI.TextMid(UI.Ellipsis(titre, f20, place), f20, tx, h / 2 - S(10), C.Text)
        UI.TextMid(UI.Ellipsis(isfunction(sous) and sous() or sous or "", f13, place), f13, tx, h / 2 + S(13), C.Text2)
    end
    if fermer then
        local x = vgui.Create("LimuleUIIconButton", t)
        x:SetIcon("x", 16)
        x:SetSize(S(30), S(30))
        x:SetPos(t:GetWide() - S(30), S(4))
        x.noClickSound = true
        x.DoClick = function() E.pt = nil E.essai = nil P.Son("fermer") Reconstruire() end
    end
    return y + S(50) + S(14)
end

local function RareteDe(vid, c)
    local parId = LBDH_Caisses and LBDH_Caisses.ObjetParId
    local o = parId and parId[LBDH_Blindes.IdObjet(vid, c.id)]
    return o and o.rarete or c.rarete
end

-- Tuile d'une peinture / d'un habillage (vignette rendue du char)
local function Tuile(parent, e, it, choisi, clic)
    local UI = Limule.UI
    local t = vgui.Create("DButton", parent)
    t:SetTall(S(150))
    t:SetText("")
    t.DoClick = clic
    t.Paint = function(s, w, h)
        local C = UI.Colors
        local sel = choisi()
        local survol = s:IsHovered()
        P.Cadre(0, 0, w, h, S(10), C.Surface2, survol and C.Line2 or C.Line)
        local hi = h - S(36)
        if it.vide then
            P.Icone("interdit", w / 2, hi / 2, 18, C.Line2)
        else
            local m = Vignette(e.vid, it.camo, it.hab)
            if m then
                render.PushFilterMin(TEXFILTER.LINEAR)
                render.PushFilterMag(TEXFILTER.LINEAR)
                -- pas encore gagné : vignette voilée (pleine au survol, pour bien la voir)
                local a = it.verrou and not survol and not sel and 150 or 255
                surface.SetDrawColor(255, 255, 255, a)
                surface.SetMaterial(m)
                surface.DrawTexturedRect(S(6), S(6), w - S(12), hi - S(8))
                render.PopFilterMag()
                render.PopFilterMin()
            end
            if it.verrou then
                P.Disque(S(20), S(20), S(12), C.Bg)
                P.Icone("cadenas", S(20), S(20), 14, C.Accent)
            end
        end
        -- bas de la tuile : nom (or si choisi), rentré d'un pixel pour garder le bord
        local m = sel and 0 or 1
        UI.RoundRectEx(m, hi, w - m * 2, S(36) - m, S(10) - m, sel and C.Accent or C.Surface3, false, false, true, true)
        local f13 = UI.Font(13, 600)
        UI.TextMid(UI.Ellipsis(it.nom_court or it.nom, f13, w - S(16)), f13, w / 2, hi + S(18), sel and C.OnAccent or C.Text, TEXT_ALIGN_CENTER)
        if sel then
            P.Disque(S(20), S(20), S(12), C.Accent)
            P.Icone("coche", S(20), S(20), 14, C.OnAccent)
        end
        if it.puce then
            local tw = UI.TextW(it.puce, f13)
            local pw = tw + (it.rcol and S(26) or S(16))
            UI.Pill(w - S(8) - pw, S(8), pw, S(24), C.Bg)
            if it.rcol then P.Disque(w - S(8) - pw + S(11), S(20), S(4), it.rcol) end
            UI.TextMid(it.puce, f13, w - S(8) - S(8), S(20), C.Text, TEXT_ALIGN_RIGHT)
        end
        return true
    end
    return t
end

-- Tuiles sur deux colonnes (LimuleUIGrid) dans une zone qui défile (LimuleUIScroll)
local function ListeTuiles(p, y, e, items, choisi, clic)
    local sc = vgui.Create("LimuleUIScroll", p)
    sc.noSeparator = true
    sc:SetPos(S(18), y)
    local rangs = math.ceil(#items / 2)
    local hmax = ScrH() - S(110) - y - S(200)
    local h = math.max(S(150), math.min(rangs * S(160) - S(10), hmax))
    sc:SetSize(p:GetWide() - S(28), h)
    local grille = vgui.Create("LimuleUIGrid", sc)
    grille:SetColumns(2)
    grille.gap = S(10)
    grille:Dock(TOP)
    grille:DockMargin(0, 0, S(10), 0)
    for _, it in ipairs(items) do
        Tuile(grille, e, it, function() return choisi(it) end, function() clic(it) end)
    end
    return y + h
end

-- Bouton pleine largeur de la boîte : principal (or) ou secondaire
local function BoutonBoite(p, y, txt, ico, principal, clic, son)
    local b = BoutonLib(p, S(18), y, p:GetWide() - S(36), S(42), txt, ico, principal and "primary" or "secondary", clic)
    b.noSeparator = true
    if son == false then b.noClickSound = true end
    return y + S(42) + S(10), b
end

local function Astuce(p, y, txt)
    local UI = Limule.UI
    return P.Paragraphe(p, S(20), y, p:GetWide() - S(40), txt, UI.Colors.Text2) + S(8)
end

local POINTS_FERMER = true
local function BoitePeinture(p, e, y)
    local UI = Limule.UI
    local B = LBDH_Blindes
    local g = Garage(e)
    local pt = POINTS[E.pt]
    E.boiteAttente = g == nil
    if not g then
        return EnTete(p, y, pt.ico, pt.nom, "Chargement…", POINTS_FERMER)
    end
    -- le serveur renvoie un nouveau tableau après chaque choix : toujours relire le dernier
    local function G() return Garage(e) or g end
    -- possédés, puis ceux des caisses (29/10, sa demande : « il faut que ça affiche aussi les peintures des
    -- caisses ») : vignette, rareté et cadenas ; un clic les essaie sur le véhicule, sans les donner
    local function Possedes(hab)
        local poss = {}
        for _, id in ipairs(hab and g.habs or g.ids) do poss[id] = true end
        local items, verrous = {}, {}
        for _, c in ipairs(B.Camos[e.vid] or {}) do
            if (c.habillage == true) == hab and B.Materiaux[e.vid .. ":" .. c.id] then
                local r = RareteDe(e.vid, c)
                local rr = B.Raretes and B.Raretes[r]
                local it = { id = c.id, nom = c.nom, puce = rr and rr.nom or nil, rcol = rr and rr.couleur or nil,
                    rang = (LBDH_Caisses and LBDH_Caisses.RangRarete and LBDH_Caisses.RangRarete[r]) or 99 }
                if poss[c.id] then
                    items[#items + 1] = it
                else
                    it.verrou = true
                    verrous[#verrous + 1] = it
                end
            end
        end
        local function Ordre(a, b) if a.rang ~= b.rang then return a.rang < b.rang end return a.nom < b.nom end
        table.sort(items, Ordre)
        table.sort(verrous, Ordre)
        return items, verrous
    end
    local function Essayer(it, champ)
        P.Son("clic")
        E.essai = { id = e.id, [champ] = it.id }
        P.Notifier("« " .. it.nom .. " » : aperçu seulement. À gagner dans la Caisse du parc blindé (!caisses).", 5)
    end
    if E.pt == 1 then
        local function NomDe(id)
            if id == "" then return "Peinture d'origine" end
            local n = B.NomUsine(e.vid, id)
            if n then return n end
            local c = B.Camo(e.vid, id)
            return c and c.nom or id
        end
        y = EnTete(p, y, pt.ico, pt.nom, function() return NomDe(G().camo or "") end, POINTS_FERMER)
        local items = { { id = "", nom = "Peinture d'origine" } }
        local poss, verrous = Possedes(false)
        for _, it in ipairs(poss) do items[#items + 1] = it end
        for _, u in ipairs((B.Usine or {})[e.vid] or {}) do items[#items + 1] = { id = B.IdUsine(u[1]), nom = u[2], puce = "Usine" } end
        for _, it in ipairs(verrous) do items[#items + 1] = it end
        for _, it in ipairs(items) do it.camo, it.hab = it.id, "" end
        y = ListeTuiles(p, y, e, items, function(it)
            if E.essai and E.essai.id == e.id and E.essai.camo then return E.essai.camo == it.id end
            return not it.verrou and (G().camo or "") == it.id
        end, function(it)
            if it.verrou then Essayer(it, "camo") return end
            E.essai = nil
            G().camo = it.id
            P.Son("piece")
            EnvoyerChoix(e)
        end)
        if #verrous > 0 then y = Astuce(p, y + S(10), "Le cadenas : à gagner dans la Caisse du parc blindé (!caisses). Clique pour l'essayer sur le véhicule.") end
    elseif E.pt == 2 then
        y = EnTete(p, y, pt.ico, pt.nom, function()
            local c = (G().hab or "") ~= "" and B.Camo(e.vid, G().hab)
            return c and c.nom or "Aucun"
        end, POINTS_FERMER)
        local items = { { id = "", nom = "Aucun", vide = true } }
        local poss, verrous = Possedes(true)
        for _, it in ipairs(poss) do items[#items + 1] = it end
        for _, it in ipairs(verrous) do items[#items + 1] = it end
        for _, it in ipairs(items) do it.camo, it.hab = g.camo or "", it.id end
        y = ListeTuiles(p, y, e, items, function(it)
            if E.essai and E.essai.id == e.id and E.essai.hab then return E.essai.hab == it.id end
            return not it.verrou and (G().hab or "") == it.id
        end, function(it)
            if it.verrou then Essayer(it, "hab") return end
            E.essai = nil
            G().hab = it.id
            P.Son("piece")
            EnvoyerChoix(e)
        end)
        y = Astuce(p, y + S(10), "L'habillage se pose par-dessus la peinture." .. (#verrous > 0 and " Le cadenas : à gagner dans la Caisse du parc blindé (!caisses), clique pour l'essayer." or ""))
    elseif E.pt == 3 then
        y = EnTete(p, y, pt.ico, pt.nom, function() local n = G().nom or "" return n ~= "" and ("« " .. n .. " »") or "Aucun" end, POINTS_FERMER)
        local champ = vgui.Create("LimuleUIEntry", p)
        champ.noSeparator = true
        champ:SetPos(S(18), y)
        champ:SetSize(p:GetWide() - S(36), S(42))
        champ:SetPlaceholder(P.Tr("Nom du char"))
        champ:SetValue(g.nom or "")
        champ.entry.LBDH_LangueBrut = true -- texte du joueur : jamais traduit
        champ.entry.AllowInput = function(s)
            local n = utf8.len(s:GetValue() or "")
            return n ~= nil and n >= (B.NomMax or 16)
        end
        y = y + S(42) + S(12)
        local function Peindre()
            local nom = string.Trim(champ:GetValue() or "")
            local propre, raison = B.NettoyerNom(nom)
            if not propre then
                P.Son("clic")
                champ:SetError(true)
                P.Notifier(raison or "Nom invalide.", 5)
                return
            end
            champ:SetError(false)
            G().nom = propre
            P.Son("enregistrer")
            EnvoyerNom(e, propre)
        end
        champ.noEnterSound = true
        champ.OnEnter = Peindre
        champ.OnChange = function(s) if s.error then s:SetError(false) end end
        y = BoutonBoite(p, y, "Peindre le nom", "pinceau", true, Peindre, false)
        y = BoutonBoite(p, y, "Effacer", "corbeille", false, function()
            G().nom = ""
            champ:SetValue("")
            P.Son("retour")
            EnvoyerNom(e, "")
        end, false)
        y = Astuce(p, y, "Écriture du camp, usée par la campagne, sur les deux flancs. Visible sur l'aperçu dès qu'il est peint.")
    else
        -- le logo se pose ici, sur le véhicule de l'aperçu (10/11)
        local le = LogoEdit(e)
        local survole
        y = EnTete(p, y, pt.ico, pt.nom, function()
            if le.msg then return le.msg end
            if survole then return survole end
            local d = le.insigne and B.LogoParId and B.LogoParId[le.insigne]
            return d and d.nom or "Aucun"
        end, POINTS_FERMER)
        -- insignes du camp du véhicule, « Aucun » en premier ; le nom de l'insigne survolé s'écrit sous le titre
        local choix = { { nom = "Aucun" } }
        local camp = B.Vehicules[e.vid] and B.Vehicules[e.vid].camp
        for _, lg in ipairs(B.Logos or {}) do
            if lg.camp == camp then choix[#choix + 1] = lg end
        end
        local parLigne, ecart = 5, S(8)
        local largeur = p:GetWide() - S(36)
        local cote = math.floor((largeur - ecart * (parLigne - 1)) / parLigne)
        local grille = vgui.Create("LimuleUIGrid", p)
        grille.noSeparator = true
        grille:SetColumns(parLigne)
        grille.gap = ecart
        grille:SetPos(S(18), y)
        grille:SetWide(largeur)
        for _, lg in ipairs(choix) do
            local icone = lg.id and Material("models/lbdh_blindes/logos/" .. lg.id) or nil
            local b = vgui.Create("DButton", grille)
            b:SetSize(cote, cote)
            b:SetText("")
            b.OnCursorEntered = function() survole = lg.nom end
            b.OnCursorExited = function() if survole == lg.nom then survole = nil end end
            b.Paint = function(s, w, h)
                local C = UI.Colors
                local sel = le.insigne == lg.id
                if sel then
                    UI.RoundRect(0, 0, w, h, S(10), C.Accent)
                    UI.RoundRect(S(2), S(2), w - S(4), h - S(4), S(8), C.Surface3)
                else
                    P.Cadre(0, 0, w, h, S(10), s:IsHovered() and C.Hover or C.Surface3)
                end
                if icone then
                    surface.SetMaterial(icone)
                    surface.SetDrawColor(255, 255, 255, 255)
                    surface.DrawTexturedRect(S(7), S(7), w - S(14), h - S(14))
                else
                    P.Icone("interdit", w / 2, h / 2, 18, C.Text2)
                end
                return true
            end
            b.DoClick = function()
                P.Son("piece")
                le.insigne = lg.id
                le.msg = nil
                if not lg.id then
                    le.sans = true
                elseif le.logo then
                    le.sans = nil
                    le.logo.l.id = lg.id -- même forme, autre insigne
                else
                    le.sans = nil
                    -- la forme du véhicule se charge dès le choix : le premier clic sur lui pose directement
                    ChargerFormeLogo(e, function() end)
                end
            end
        end
        grille:InvalidateLayout(true)
        y = y + math.ceil(#choix / parLigne) * (cote + ecart) + S(4)
        -- taille et rotation : curseurs de la lib (Maj + molette et Ctrl + molette sur le véhicule les suivent)
        local function Reglage(yy, libelle, lire, ecrire, mini, maxi, fmt)
            local t = vgui.Create("Panel", p)
            t.noSeparator = true
            t:SetPos(S(18), yy)
            t:SetSize(p:GetWide() - S(36), S(42))
            t.Paint = function(_, w, h)
                local C = UI.Colors
                P.Cadre(0, 0, w, h, S(10), C.Surface2)
                UI.TextMid(libelle, UI.Font(13, 600), S(14), h / 2, C.Text)
            end
            local sl = vgui.Create("LimuleUISlider", t)
            sl:SetPos(S(100), S(4))
            sl:SetSize(t:GetWide() - S(114), S(34))
            sl:SetMinMax(mini, maxi)
            sl:SetDecimals(0)
            sl:SetFormat(fmt)
            sl:SetValue(lire())
            sl.OnChange = function(_, v)
                ecrire(v)
                le.reprojeter = RealTime() + 0.2
            end
            local penser = sl.Think
            sl.Think = function(s)
                penser(s)
                if not s.dragging and s:GetValue() ~= lire() then s:SetValue(lire()) end
            end
            return yy + S(42) + S(8)
        end
        local T = B.LogoTaille
        y = Reglage(y, "Taille", function() return le.taille end, function(v)
            le.taille = math.Clamp(math.Round(v / 2) * 2, T.min, T.max)
        end, T.min, T.max, function(v) return v .. " po" end)
        y = Reglage(y, "Rotation", function() return le.rot end, function(v)
            le.rot = math.Clamp(math.Round(v / 15) * 15, -180, 165)
        end, -180, 165, function(v) return v .. "°" end)
        y = BoutonBoite(p, y + S(2), "Peindre le logo", "pinceau", true, function()
            if PeindreLogo(e) then
                P.Son("enregistrer")
                if not le.insigne then G().logo = nil end
            else
                P.Son("clic")
            end
        end, false)
        y = Astuce(p, y, "Choisis un insigne, puis clique sur le véhicule à l'endroit où le peindre : le logo épouse la tôle. Clic droit maintenu pour tourner le véhicule. « Aucun » puis « Peindre le logo » le retire.")
    end
    return y
end

-- Une rangée : une pièce (ou la peinture d'un avion) et ses choix en boutons de la lib (aperçu tout de suite, gardé
-- par le serveur)
local function Rangee(p, e, pc, y, titre)
    local UI = Limule.UI
    local fb = UI.Font(13, 600)
    -- boutons sur plusieurs lignes si besoin (10 chargements du Ju 87)
    local rw = p:GetWide() - S(36)
    local places, lx, ly = {}, S(12), S(42)
    for i, c in ipairs(pc.choix) do
        local tw = UI.TextW(c.nom, fb) + S(28)
        if lx > S(12) and lx + tw > rw - S(12) then lx, ly = S(12), ly + S(38) end
        places[i] = { lx, ly, tw }
        lx = lx + tw + S(6)
    end
    local rh = ly + S(32) + S(12)
    local r = vgui.Create("Panel", p)
    r.noSeparator = true
    r:SetPos(S(18), y)
    r:SetSize(rw, rh)
    r.Paint = function(_, w, h)
        local C = UI.Colors
        P.Cadre(0, 0, w, h, S(10), C.Surface2)
        P.Icone(pc.ico, S(22), S(22), 14, C.Accent)
        UI.TextMid(titre or pc.nom, fb, S(40), S(22), C.Text)
    end
    for i, c in ipairs(pc.choix) do
        local px, py, tw = places[i][1], places[i][2], places[i][3]
        local b = BoutonLib(r, px, py, tw, S(32), c.nom, nil, "secondary", function()
            if not e.acces then P.Son("clic") P.Notifier(e.raison or "Indisponible pour ton poste", 4) return end
            ChoisirPiece(e, pc, c.v)
        end)
        b.noClickSound = true -- ChoisirPiece joue le son de la pièce
        b.Think = function(s)
            local base = vgui.GetControlTable("LimuleUIButton").Think
            if base then base(s) end
            local v = ValeurPiece(e, pc) == c.v and "primary" or "secondary"
            if s.variant ~= v then s:SetVariant(v) end
        end
    end
    return y + rh + S(8)
end

-- Équipement : une rangée par pièce
local function BoiteEquipement(p, e, y)
    local UI = Limule.UI
    local pieces = PiecesDe(e) or {}
    if SeulementArme(e) then
        y = EnTete(p, y, "viseur", "Armement", #pieces[1].choix .. " chargements au choix", false)
    else
        y = EnTete(p, y, "outil", "Équipement", string.format(#pieces > 1 and "%d pièces au choix" or "%d pièce au choix", #pieces), false)
    end
    for _, pc in ipairs(pieces) do y = Rangee(p, e, pc, y) end
    if SeulementArme(e) then
        y = Astuce(p, y + S(4), "Retenu pour cet avion et chargé à chaque sortie. Un avion déjà en l'air garde son chargement.")
    else
        y = Astuce(p, y + S(4), "Retenu pour ce véhicule et posé à chaque sortie ; déjà dehors, il change tout de suite. Clique aussi les points sur le véhicule.")
    end
    return y
end

-- Peinture d'un véhicule hors !camo (les avions, 24/12) : ses peintures en boutons, comme un choix d'équipement
local function BoitePeintureSimple(p, e, y)
    local pt = PeintureSimple(e)
    y = EnTete(p, y, pt.ico, pt.nom, function()
        local v = ValeurPiece(e, pt)
        for _, c in ipairs(pt.choix) do if c.v == v then return c.nom end end
        return ""
    end, false)
    y = Rangee(p, e, pt, y, "Au choix")
    return Astuce(p, y + S(4), "Retenue pour ce véhicule et posée à chaque sortie ; déjà dehors, il change tout de suite.")
end

local function BoiteFiche(p, e, y)
    local UI = Limule.UI
    y = EnTete(p, y, e.vid and "blindage" or "cle", e.nom, ((e.fiche and e.fiche.sous) or e.groupe) .. (e.camp and (" · " .. e.camp) or ""), false)
    local lignes = {}
    for _, k in ipairs(ORDRE_FICHE) do if e.fiche and e.fiche[k] then lignes[#lignes + 1] = k end end
    local l = vgui.Create("Panel", p)
    l.noSeparator = true
    l:SetPos(S(18), y)
    l:SetSize(p:GetWide() - S(36), math.max(1, #lignes) * S(46))
    l.Paint = function(_, w)
        local C = UI.Colors
        local f14, f14g = UI.Font(14, 500), UI.Font(14, 600)
        if #lignes == 0 then
            UI.TextMid("Pas de fiche pour ce véhicule.", f14, 0, S(23), C.Text2)
            return
        end
        for i, k in ipairs(lignes) do
            local yy = (i - 1) * S(46)
            P.Icone(ICO_FICHE[k], S(8), yy + S(23), 16, C.Accent)
            UI.TextMid(k, f14, S(28), yy + S(23), C.Text2)
            UI.TextMid(UI.Ellipsis(e.fiche[k], f14g, w - S(140)), f14g, w, yy + S(23), C.Text, TEXT_ALIGN_RIGHT)
            if i < #lignes then UI.Rect(0, yy + S(46) - 1, w, 1, C.Line) end
        end
    end
    y = y + l:GetTall() + S(6)
    local pl = E.plafonds[e.id]
    if pl and (pl.max or pl.raison) then
        local b = vgui.Create("Panel", p)
        b.noSeparator = true
        b:SetPos(S(18), y + S(8))
        b:SetSize(p:GetWide() - S(36), S(44))
        b.Paint = function(_, w, h)
            local C = UI.Colors
            local q = E.plafonds[e.id] or pl
            P.Cadre(0, 0, w, h, S(10), C.Surface2)
            if q.max then
                local plein = (q.en_jeu or 0) >= q.max
                UI.TextMid("En jeu dans le camp", UI.Font(14, 500), S(16), h / 2, C.Text2)
                UI.TextMid((q.en_jeu or 0) .. " / " .. q.max, UI.Font(14, 600), w - S(16), h / 2, plein and C.Bad or C.Accent, TEXT_ALIGN_RIGHT)
            else
                local f13 = UI.Font(13, 500)
                UI.TextMid(UI.Ellipsis(q.raison or "", f13, w - S(32)), f13, S(16), h / 2, C.Bad)
            end
        end
        y = y + S(8) + S(44) + S(6)
    end
    if not e.acces then
        local b = vgui.Create("Panel", p)
        b.noSeparator = true
        b:SetPos(S(18), y + S(8))
        b:SetSize(p:GetWide() - S(36), S(46))
        b.Paint = function(_, w, h)
            local C = UI.Colors
            local f13 = UI.Font(13, 600)
            P.Cadre(0, 0, w, h, S(10), UI.Mix(C.Surface1, C.Bad, 0.12))
            P.Icone("cadenas", S(22), h / 2, 14, C.Bad)
            UI.TextMid(UI.Ellipsis(e.raison or "", f13, w - S(56)), f13, S(42), h / 2, C.Bad)
        end
        y = y + S(8) + S(46) + S(6)
    end
    return y
end

local function Boite(f)
    if IsValid(E.boite) then E.boite:Remove() end
    local e = Courant()
    if not e then return end
    local peinture = E.mode == "peinture" and Peignable(e)
    -- fiche écrite sur le véhicule : pas de boîte (place au véhicule), sauf plafond ou poste manquant
    if E.mode == "fiche" and #e.etiquettes >= 3 then return end
    local W = f:GetWide()
    -- boîte bordée de la lib (LimuleUISurface : fond Surface1, bord Line, hauteur de son contenu)
    local p = vgui.Create("LimuleUISurface", f)
    E.boite = p
    p:SetPos(W - S(470), S(110))
    p:SetWide(S(410))
    p:DockPadding(0, 0, 0, S(12))
    local y = S(18)
    if peinture then
        if E.pt then
            y = BoitePeinture(p, e, y)
        else
            y = EnTete(p, y, "pinceau", "Peinture", function()
                local g = Garage(e)
                local id = g and g.camo or ""
                if id == "" then return "Peinture d'origine" end
                local c = LBDH_Blindes.Camo(e.vid, id)
                return LBDH_Blindes.NomUsine(e.vid, id) or (c and c.nom) or id
            end, false)
            y = Astuce(p, y, "Choisis un point sur le char : peinture, habillage, nom peint ou logo. Tout est retenu pour ce véhicule et posé à sa sortie.")
        end
    elseif E.mode == "peinture" and PeintureSimple(e) then
        y = BoitePeintureSimple(p, e, y)
    elseif E.mode == "equipement" and PiecesDe(e) then
        y = BoiteEquipement(p, e, y)
    else
        y = BoiteFiche(p, e, y)
    end
    p:SetTall(y + S(12))
    p:SetAlpha(0)
    p:AlphaTo(255, 0.2, 0)
end

Reconstruire = function()
    if not E or not IsValid(E.frame) then return end
    Actions(E.frame)
    Boite(E.frame)
end
I.Poser("Reconstruire", Reconstruire)


-- Partagé avec les fichiers suivants du parc
I.BoutonLib, I.Liste, I.Pilules = BoutonLib, Liste, Pilules

