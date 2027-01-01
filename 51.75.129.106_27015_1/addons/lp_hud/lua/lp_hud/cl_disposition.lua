-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_disposition.lua
-- Disposition personnelle du HUD. Les coordonnées sont des fractions de l'espace
-- disponible après mise à l'échelle, pour conserver les ancrages aux bords.
local H = LPHud
local D = {}
H.Disposition = D
local noms = {
    navigation = "Carte et infos", carte = "Minicarte seule", vie = "Vie", gilet = "Armure", faim = "Faim", soif = "Soif",
    identite = "Métier et nom", argent = "Espèces", banque = "Banque", voix = "Voix",
    gps = "GPS", zone = "Quartier", arme = "Arme et munitions",
    chat = "Discussion", selecteur = "Sélecteur d’armes",
    notifs = "Notifications", alerte = "Alertes"
}
-- Libellé et dimensions de l’aperçu quand le bandeau est inactif.
-- Un aperçu est purement local et ne déclenche aucun événement de jeu.
local extensions = {
    radioPolice = {"Radio police",300,46,"radio"},
    radioPompiers = {"Radio pompiers",300,46,"radio"},
    permis = {"Examen de conduite",650,38},
    appel = {"Appel téléphonique",330,78},
    urgences = {"Appels d’urgence",330,78,"urgences"},
    territoire = {"Prise de territoire",360,74,"mission"},
    braquage = {"Braquage de magasin",360,62,"mission"},
    convoi = {"Convoi de fonds",290,220,"milieuDroite"},
    purge = {"Chrono de la purge",300,100},
    grandprix = {"Grand Prix",536,70},
    infection = {"Infection",500,60},
    boss = {"Boss apocalypse",820,70,"mission"},
    sante = {"États de santé",160,30,"sante"},
    mairie = {"Élections",430,55},
    dictature = {"Dictature",420,55},
    staff = {"Compteurs staff",170,138,"gauche"},
    service = {"Mode staff",340,34,"basDroite"},
    props = {"Props posés",206,50,"basDroite"},
    tickets = {"Cartes des tickets",380,36,"droite"},
    ticket = {"Mon ticket",420,32},
    armurier = {"Vendeur d’armes",196,28},
    annonces = {"Annonces RP",432,94},
    afk = {"Alerte AFK",360,82,"droite"},
    redemarrage = {"Redémarrage",560,66},
    lp_presse_flash = {"Flash info",860,64},
    gradePolice = {"Grade police",180,36,"gauche"},
    gradePompiers = {"Grade pompiers",180,36,"gauche"},
    vigipirate = {"Plan Vigipirate",200,34},
    bus = {"Ligne de bus",380,78},
    course = {"Chrono de course",520,56},
    livraison = {"Livraison",500,78},
    gofast = {"Go-fast",330,135,"milieuDroite"},
    carburant = {"Carburant",210,46,"bas"},
    air = {"Réserve d’air",218,46,"bas"}
}
for id, def in pairs(extensions) do noms[id] = def[1] end

local function autorise(id)
    if id ~= "staff" and id ~= "service" and id ~= "tickets" then return true end
    local ply = LocalPlayer()
    if not (IsValid(ply) and LPMod and LPMod.EstStaff and LPMod.EstStaff(ply)) then return false end
    return id == "staff" or (LPMod.Peut and LPMod.Acces and LPMod.Peut(ply, LPMod.Acces[id]))
end
local membres = { carte=true, vie=true, gilet=true, faim=true, soif=true, gps=true, zone=true,
    identite=true, argent=true, banque=true }
local bloc
local reglages, cadres = {}, {}
local editeur, selection, fichier
local function charger()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    fichier = "lp_hud/disposition_" .. (ply:SteamID64() or "local") .. ".json"
    local data = util.JSONToTable(file.Read(fichier, "DATA") or "{}")
    reglages = {}
    if not istable(data) then return end
    for id in pairs(noms) do
        local v = data[id]
        if istable(v) then
            local r = { taille = math.Clamp(tonumber(v.taille) or 100, 50, 200) }
            if isnumber(v.x) and isnumber(v.y) then
                r.x, r.y = math.Clamp(v.x, 0, 1), math.Clamp(v.y, 0, 1)
            end
            if membres[id] and isnumber(v.u) and isnumber(v.v) then
                r.u, r.v = v.u, v.v
            end
            if id == "chat" then
                if isnumber(v.largeur) then r.largeur = v.largeur end
                if isnumber(v.hauteur) then r.hauteur = v.hauteur end
            end
            reglages[id] = r
        end
    end
end
hook.Add("InitPostEntity", "LPHud.Disposition", charger)
if IsValid(LocalPlayer()) then charger() end

function D.Taille(id)
    return (reglages[id] and reglages[id].taille or 100)/100
end

function D.Deplace(id)
    return reglages[id] and reglages[id].x ~= nil
end

function D.Edition(id) return IsValid(editeur) and (not id or selection == id) end

-- Unités de référence indépendantes du zoom du texte et de la résolution.
function D.DimensionsChat(w, h)
    local r = reglages.chat
    if not r then return w, h end
    local k = r.taille / 100
    local e = H.S(1000) / 1000
    if r.largeur then w = math.Clamp(math.Round(r.largeur * e), H.S(200), math.floor(ScrW()/k)) end
    if r.hauteur then h = math.Clamp(math.Round(r.hauteur * e), H.S(60), math.floor(ScrH()/k)) end
    return w, h, r.hauteur ~= nil
end

-- Une seule transformation pour le texte, les formes et le masque de la carte.
-- ax, ay précisent le point fixe quand seule la taille est personnalisée.
local matrice = Matrix()
local function position(r, x, y, w, h, ax, ay)
    local k = math.min((r and r.taille or 100) / 100, ScrW() / w, ScrH() / h)
    local dx, dy = ScrW() - w*k, ScrH() - h*k
    local px = r and r.x and r.x*dx or x + (ax or 0)*w*(1-k)
    local py = r and r.y and r.y*dy or y + (ay or 1)*h*(1-k)
    px, py = math.Clamp(math.Round(px), 0, dx), math.Clamp(math.Round(py), 0, dy)
    return px, py, k
end

-- Reprendre le rectangle de l'éditeur en pixels pour les contrôles VGUI.
function D.CadreChat(x, bas, w, h)
    w, h = D.DimensionsChat(w, h)
    local r = reglages.chat
    local px, py, k = position(r, x, bas-h, w, h)
    return px, py, math.Round(w*k), math.Round(h*k), r and (r.hauteur ~= nil or r.taille ~= 100)
end

-- Les panneaux VGUI positionnent leurs vrais boutons aux coordonnées finales.
function D.PositionPanneau(id, x, y, w, h)
    local r = reglages[id]
    if r and r.x then
        x,y = math.Round(r.x*math.max(0,ScrW()-w)), math.Round(r.y*math.max(0,ScrH()-h))
    end
    if D.Edition() then
        cadres[id] = {x=x, y=y, w=w, h=h, k=D.Taille(id), frame=FrameNumber()}
    end
    return x,y
end

-- Le cadre réserve les deux lignes du GPS même hors trajet. Il reste stable
-- quand la destination change. Les enfants utilisent une seule matrice chacun.
function D.BlocMinicarte(x, y, w, h, largeurCarte)
    if not reglages.navigation and not D.Edition() then
        local personnalise = false
        for id in pairs(membres) do
            if reglages[id] and reglages[id].u then personnalise = true break end
        end
        if not personnalise then return end
    end
    local px, py, k = position(reglages.navigation, x, y, w, h)
    bloc = { x=px, y=py, w=w*k, h=h*k, k=k, origineX=x, origineY=y, frame=FrameNumber() }
    -- Garder les décalages enregistrés avant l’ajout de la colonne d’identité.
    bloc.reference = (largeurCarte or w)*k
    if D.Edition() then cadres.navigation = bloc end
end

function D.FinBlocMinicarte()
    bloc = nil
end

function D.Debut(id, x, y, w, h, ax, ay)
    local r = reglages[id]
    local parent = membres[id] and bloc
    if not parent and not r and not D.Edition() then return x, y, 1 end
    local px, py, k = x, y, 1
    if r or not parent then px, py, k = position(r, x, y, w, h, ax, ay) end
    if parent then
        -- Les anciennes positions absolues restent valables à l'échelle initiale.
        local u = r and r.u or (px - parent.origineX)*parent.k/parent.reference
        local v = r and r.v or (py - parent.origineY)*parent.k/parent.h
        k = math.min(k*parent.k, ScrW()/w, ScrH()/h)
        px = math.Clamp(parent.x + u*parent.reference, 0, ScrW()-w*k)
        py = math.Clamp(parent.y + v*parent.h, 0, ScrH()-h*k)
    end
    if D.Edition() then
        cadres[id] = { x = px, y = py, w = w*k, h = h*k, k = k, frame = FrameNumber(), parent = parent }
    end
    if px ~= x or py ~= y or k ~= 1 then
        matrice:Identity()
        matrice:Scale(Vector(k, k, 1))
        matrice:SetTranslation(Vector(px - x*k, py - y*k, 0))
        cam.PushModelMatrix(matrice, true)
        D.transforme = true
    end
    return px, py, k
end

function D.Fin()
    if D.transforme then cam.PopModelMatrix() D.transforme = false end
end

local colonnes = {
    { "navigation", "carte", "gps", "zone", "vie", "gilet", "faim", "soif", "props" },
    { "identite", "argent", "banque", "voix", "chat", "notifs", "alerte", "arme", "selecteur" }
}
local pages = {
    colonnes,
    {
        {"staff","service","tickets","ticket","gradePolice","radioPolice","gradePompiers","radioPompiers","urgences"},
        {"armurier","annonces","appel","afk","redemarrage","lp_presse_flash","vigipirate","mairie","dictature"}
    },
    {
        {"bus","permis","course","grandprix","livraison","convoi","carburant","air","sante"},
        {"gofast","territoire","braquage","purge","infection","boss"}
    }
}
local pageParId = {}
for page, groupes in ipairs(pages) do
    for _, ids in ipairs(groupes) do
        for _, id in ipairs(ids) do pageParId[id] = page end
    end
end
local style = {
    fond = Color(11,20,40), bord = Color(34,48,77), champ = Color(27,41,66),
    survol = Color(38,55,83), selection = Color(34,48,77), blanc = Color(243,239,227),
    gris = Color(155,164,185), orLogo = Color(198,163,94), orClair = Color(243,239,227)
}
local iconeOr, iconeSombre = {198,163,94}, {11,20,40}
local policesMenu = {}
local function styleMenu()
    local e = math.min(ScrW()/540, ScrH()/380, math.max(0.9,H.S(1000)/1000))
    local function U(v) return math.Round(v*e) end
    local function police(taille, poids)
        local nom = "LPHud.Editeur." .. U(taille) .. "." .. poids
        if not policesMenu[nom] then
            surface.CreateFont(nom, { font=H.Config.Polices[poids] or "Roboto", size=U(taille),
                weight=poids, extended=true, antialias=true })
            policesMenu[nom] = true
        end
        return nom
    end
    return U, { titre=police(20,700), aide=police(14,500), bouton=police(15,600), valeur=police(17,700) }
end

local function ouvrir()
    if D.Edition() or H.Config.Capsule.Style ~= "minimap" then return end
    if not fichier then charger() end
    if not fichier then return end
    if H.MenuC then H.MenuC.Fermer() end
    local original = table.Copy(reglages)
    local p = vgui.Create("EditablePanel")
    editeur, selection, cadres = p, H.MinimapAffichee and not H.MinimapAffichee() and "vie" or "navigation", {}
    p:SetSize(ScrW(), ScrH())
    p:MakePopup()
    p:RequestFocus()
    local U, F = styleMenu()
    local barre = vgui.Create("DFrame", p)
    barre:SetSize(U(530), U(204))
    barre:SetPos(math.floor((ScrW()-barre:GetWide())/2), math.floor(ScrH()*0.22))
    barre:SetTitle("")
    barre:ShowCloseButton(false)
    barre:SetScreenLock(true)
    local function choisir(id)
        selection = id
    end
    local function taille() return reglages[selection] and reglages[selection].taille or 100 end
    local function regler(delta)
        local r = reglages[selection] or {}
        r.taille = math.Clamp(taille() + delta, 50, 200)
        local c = cadres.navigation
        if selection == "navigation" and c then
            -- Le bloc grandit vers le haut et la droite, y compris après déplacement.
            local k = r.taille / (100*c.k)
            local w, h = c.w*k, c.h*k
            r.x = math.Clamp(c.x/math.max(1,ScrW()-w),0,1)
            r.y = math.Clamp((c.y+c.h-h)/math.max(1,ScrH()-h),0,1)
        end
        reglages[selection] = r
    end
    local function texte(t, police, x, y, couleur, alignement)
        draw.SimpleText(t, police, U(x), U(y), couleur, alignement or 0, TEXT_ALIGN_CENTER)
    end
    local function fond(w, h)
        draw.RoundedBox(U(14), 0, 0, w, h, style.bord)
        draw.RoundedBox(U(14), 1, 1, w-2, h-2, style.fond)
    end
    local function bouton(parent, x, y, w, h, titre, action, typeBouton)
        local b = vgui.Create("DButton", parent)
        b:SetPos(U(x), U(y))
        b:SetSize(U(w), U(h))
        b:SetText("")
        b:SetCursor("hand")
        b.Paint = function(self, bw, bh)
            local survol = self:IsHovered()
            local principal = typeBouton == "valider"
            local discret = typeBouton == "lien"
            local couleur = principal and (survol and style.orClair or style.orLogo)
                or survol and style.survol or not discret and style.champ
            if couleur then draw.RoundedBox(U(8), 0, 0, bw, bh, couleur) end
            if typeBouton == "pas" then
                local cx, cy = math.floor(bw/2), math.floor(bh/2)
                surface.SetDrawColor(style.blanc)
                surface.DrawRect(cx-U(6),cy-1,U(12),2)
                if titre == "+" then surface.DrawRect(cx-1,cy-U(6),2,U(12)) end
            else
                local encre = principal and style.fond or discret and not survol and style.gris or style.blanc
                if principal then H.Icone("check",U(20),bh/2,U(17),iconeSombre) end
                texte(titre, F.bouton, w/2 + (principal and 10 or 0), h/2, encre, 1)
            end
        end
        b.DoClick = action
        return b
    end
    local liste
    local function ouvrirListe(page)
        if IsValid(liste) then return end
        page = page or pageParId[selection] or 1
        liste = vgui.Create("EditablePanel", p)
        liste:SetSize(ScrW(),ScrH())
        liste:MoveToFront()
        liste:RequestFocus()
        local function fermer()
            liste:Remove()
            liste = nil
            p:RequestFocus()
        end
        liste.OnMousePressed = fermer
        liste.OnKeyCodePressed = function(_, key) if key == KEY_ESCAPE then fermer() end end
        local menu = vgui.Create("DPanel", liste)
        local x,y = barre:GetPos()
        menu:SetSize(U(530),U(364))
        menu:SetPos(x,math.Clamp(y,0,ScrH()-U(364)))
        menu.Paint = function(_, w, h)
            fond(w,h)
            surface.SetDrawColor(style.bord)
            surface.DrawRect(U(264),U(48),1,h-U(60))
        end
        local function onglet(numero, titre)
            local actif = numero == page
            local b = bouton(menu,12+(numero-1)*154,9,150,32,titre,function()
                if actif then return end
                fermer()
                ouvrirListe(numero)
            end)
            b.Paint = function(self,w,h)
                if actif or self:IsHovered() then
                    draw.RoundedBox(U(7),0,0,w,h,actif and style.selection or style.survol)
                end
                texte(titre,F.valeur,75,16,actif and style.orLogo or style.blanc,1)
            end
        end
        onglet(1,"HUD principal")
        onglet(2,"Services et infos")
        onglet(3,"Activités")
        bouton(menu,478,9,38,32,"×",fermer,"lien"):SetTooltip("Fermer la liste")
        for col, ids in ipairs(pages[page]) do
            local visibles = {}
            for _, id in ipairs(ids) do
                if autorise(id) then visibles[#visibles+1] = id end
            end
            for i, id in ipairs(visibles) do
                local actif = id == selection
                local bx = col == 1 and 12 or 274
                local b = bouton(menu,bx,48+(i-1)*34,244,32,noms[id],function()
                    fermer()
                    choisir(id)
                end)
                b.Paint = function(self,w,h)
                    if actif or self:IsHovered() then
                        draw.RoundedBox(U(7),0,0,w,h,actif and style.selection or style.survol)
                    end
                    texte(noms[id],F.bouton,12,16,actif and style.orLogo or style.blanc)
                    if actif then H.Icone("check",w-U(18),h/2,U(16),iconeOr) end
                end
            end
        end
    end
    local choix = bouton(barre,18,92,218,38,"",function() ouvrirListe() end)
    choix.Paint = function(self,w,h)
        draw.RoundedBox(U(8),0,0,w,h,self:IsHovered() and style.survol or style.champ)
        texte(noms[selection],F.bouton,12,19,style.blanc)
        H.Icone("chevronbas",w-U(18),h/2,U(16),iconeOr)
    end
    choix:SetTooltip("Choisir un élément du HUD")
    bouton(barre,250,92,38,38,"−",function() regler(-5) end,"pas"):SetTooltip("Réduire de 5 %")
    bouton(barre,362,92,38,38,"+",function() regler(5) end,"pas"):SetTooltip("Agrandir de 5 %")
    bouton(barre,410,92,102,38,"Réinitialiser",function()
        reglages[selection] = nil
        if selection == "navigation" then
            for id in pairs(membres) do reglages[id] = nil end
        end
    end,"lien"):SetTooltip("Rétablir la taille et la position de la sélection")
    bouton(barre,8,152,146,36,"Tout réinitialiser",function() reglages = {} end,"lien")
        :SetTooltip("Rétablir tout le HUD. Annuler permet de revenir en arrière.")
    bouton(barre,262,152,100,36,"Annuler",function() p:Remove() end)
    bouton(barre,372,152,140,36,"Enregistrer",function()
        file.CreateDir("lp_hud")
        local contenu = util.TableToJSON(reglages)
        file.Write(fichier, contenu)
        if file.Read(fichier, "DATA") ~= contenu then
            notification.AddLegacy("Impossible d’enregistrer le HUD.", 1, 4)
            return
        end
        original = reglages
        p:Remove()
    end,"valider")
    local prise, guideX, guideY
    barre.Paint = function(_,w,h)
        fond(w,h)
        H.Icone("settings",U(28),U(24),U(20),iconeOr)
        texte("Personnaliser le HUD",F.titre,46,24,style.blanc)
        surface.SetDrawColor(style.gris)
        for i=0,2 do
            for j=0,1 do surface.DrawRect(U(495+i*6),U(19+j*6),U(3),U(3)) end
        end
        local c = cadres[selection]
        local aide = "Glisse un élément pour le déplacer. La molette ajuste sa taille."
        if prise then
            aide = "Alignement automatique • Maintiens Maj pour placer librement."
        elseif not c then
            aide = "Élément masqué en jeu. Choisis-en un autre dans la liste."
        elseif c.apercu then
            aide = "Aperçu de placement. Glisse le cadre et ajuste sa taille à la molette."
        elseif selection == "navigation" then
            aide = "Glisse le bloc pour tout déplacer. La molette ajuste sa taille."
        elseif selection == "chat" then
            aide = ("Tire les bords ou les coins du chat.    %d × %d px"):format(math.Round(c.w),math.Round(c.h))
        end
        texte(aide,F.aide,18,51,style.gris)
        texte("Élément",F.bouton,18,78,style.gris)
        texte("Taille",F.bouton,250,78,style.gris)
        texte(taille() .. " %",F.valeur,325,111,style.blanc,1)
        surface.SetDrawColor(style.bord)
        surface.DrawRect(U(18),U(141),w-U(36),1)
    end
    -- Chaque axe est indépendant. Pour une poignée, seul le bord tiré est mobile.
    local function aligner(pos, longueur, axe, dimension, ecran, minimum, maximum, poignee)
        local seuil = U(7)
        local meilleur, repere = seuil + 1, nil
        local function tester(cible, decalage, autre)
            local origine = cible - decalage
            local distance = math.abs(origine - pos)
            if distance <= seuil and distance < meilleur and origine >= minimum and origine <= maximum then
                meilleur = distance
                repere = { position = origine, ligne = cible, autre = autre }
            end
        end
        -- Priorité au centre de l’écran, même si un autre cadre est tout proche.
        tester(ecran/2, longueur/2)
        if not repere then
            tester(0, 0)
            tester(ecran, longueur)
            for id, autre in pairs(cadres) do
                -- Les enfants suivent le bloc et le vocal peut suivre le solde.
                local suit = id == "voix" and (selection == "navigation" or selection == "argent")
                    and not (reglages.voix and reglages.voix.x)
                if id ~= selection and not suit and not autre.parent and FrameNumber()-autre.frame <= 1 then
                    local debut, fin = autre[axe], autre[axe]+autre[dimension]
                    tester(debut, 0, autre)
                    tester(fin, longueur, autre)
                    if not poignee then
                        tester((debut+fin)/2, longueur/2, autre)
                        tester(debut, longueur, autre)
                        tester(fin, 0, autre)
                    end
                end
            end
        end
        return repere and repere.position or pos, repere
    end

    local function tracer(guide, vertical, c)
        if not guide then return end
        local axe, dimension = vertical and "y" or "x", vertical and "h" or "w"
        local autre = guide.autre
        local debut, fin = 0, vertical and ScrH() or ScrW()
        if autre then
            debut = math.min(c[axe], autre[axe]) - U(10)
            fin = math.max(c[axe]+c[dimension], autre[axe]+autre[dimension]) + U(10)
        end
        local ligne = math.Round(guide.ligne)
        local x,y = vertical and ligne or debut, vertical and debut or ligne
        local w,h = vertical and 1 or fin-debut, vertical and fin-debut or 1
        surface.SetDrawColor(5,12,25,155)
        surface.DrawRect(x-1,y-1,w+2,h+2)
        surface.SetDrawColor(autre and style.blanc or style.orLogo)
        surface.DrawRect(x,y,w,h)
    end

    local function placer(c, x, y)
        local r = reglages[selection] or { taille = taille() }
        if c.parent then
            local g = c.parent
            r.u = (math.Clamp(x,0,ScrW()-c.w) - g.x)/g.reference
            r.v = (math.Clamp(y,0,ScrH()-c.h) - g.y)/g.h
            r.x, r.y = nil, nil
        else
            r.x = math.Clamp(x/math.max(1,ScrW()-c.w),0,1)
            r.y = math.Clamp(y/math.max(1,ScrH()-c.h),0,1)
        end
        reglages[selection] = r
    end
    local function bord(mx, my)
        local c = cadres.chat
        if selection ~= "chat" or not c then return end
        local x, y = mx-c.x, my-c.y
        if x < -7 or x > c.w+7 or y < -7 or y > c.h+7 then return end
        local a = x <= 7 and -1 or x >= c.w-7 and 1 or 0
        local b = y <= 7 and -1 or y >= c.h-7 and 1 or 0
        if a == 0 and b == 0 then return end
        local curseur = a == 0 and "sizens" or b == 0 and "sizewe" or a == b and "sizenwse" or "sizenesw"
        return curseur, a, b
    end
    -- Conserver le bord opposé à la poignée, même après plusieurs images.
    local function redimensionner(x, y, libre)
        local c, a, b = prise.c, prise.a, prise.b
        local r = reglages.chat or { taille = 100 }
        local w, h = c.w, c.h
        local e = H.S(1000) / 1000
        local function etirer(sens, axe, dimension, delta, minimum, ecran)
            local origine, longueur = c[axe], c[dimension]
            local fixe = sens < 0 and origine+longueur or origine
            local mobile = fixe + sens*longueur + delta
            local limite = sens < 0 and fixe or ecran-fixe
            local guide
            if not libre then
                local debut = sens < 0 and 0 or fixe+minimum*c.k
                local fin = sens < 0 and fixe-minimum*c.k or ecran
                mobile, guide = aligner(mobile, 0, axe, dimension, ecran, debut, fin, true)
            end
            local taille = math.Clamp(math.Round(sens*(mobile-fixe)/c.k), minimum, math.floor(limite/c.k))
            return taille*c.k, taille/e, guide
        end
        if a ~= 0 then w, r.largeur, guideX = etirer(a,"x","w",x-prise.mx,H.S(200),ScrW()) end
        if b ~= 0 then h, r.hauteur, guideY = etirer(b,"y","h",y-prise.my,H.S(60),ScrH()) end
        reglages.chat = r
        placer({w=w, h=h}, a < 0 and c.x+c.w-w or c.x, b < 0 and c.y+c.h-h or c.y)
    end
    local function contient(c,mx,my)
        return c and mx >= c.x-3 and mx <= c.x+c.w+3 and my >= c.y-5 and my <= c.y+c.h+5
    end
    local function cible(mx,my)
        -- Le vocal est indépendant du bloc carte, même quand celui-ci est présélectionné.
        if contient(cadres.voix,mx,my) then return "voix" end
        local meilleur, aire
        for id, c in pairs(cadres) do
            if contient(c,mx,my) then
                if id == selection then return id end
                local cibleId = c.parent and "navigation" or id
                if not aire or c.w*c.h < aire then meilleur, aire = cibleId, c.w*c.h end
            end
        end
        return meilleur
    end
    local function apercuAddon()
        local def, c = extensions[selection], cadres[selection]
        if not def or not autorise(selection) then return end
        if c and not c.apercu and FrameNumber()-c.frame <= 1 then return end
        local S = H.S
        local w,h,coin = S(def[2]),S(def[3]),def[4]
        local x,y,ax,ay = (ScrW()-w)/2,S(14),0.5,0
        if coin == "gauche" then x,y,ax = S(28),S(24),0
        elseif coin == "droite" then x,y,ax = ScrW()-S(28)-w,S(24),1
        elseif coin == "basDroite" then x,y,ax,ay = ScrW()-S(28)-w,ScrH()-S(28)-h,1,1
        elseif coin == "milieuDroite" then x,y,ax = ScrW()-S(24)-w,ScrH()*0.30,1
        elseif coin == "radio" then x,y,ax = ScrW()-S(18)-w,ScrH()*0.56,1
        elseif coin == "urgences" then x,y,ax = ScrW()-S(18)-w,S(110),1
        elseif coin == "mission" then y = S(110)
        elseif coin == "sante" then x,y,ax = S(24),ScrH()*0.42,0
        elseif coin == "bas" then y,ay = ScrH()-S(122)-h,1 end
        local px,py,k = position(reglages[selection],x,y,w,h,ax,ay)
        w,h = w*k,h*k
        cadres[selection] = {x=px,y=py,w=w,h=h,k=k,frame=FrameNumber(),apercu=true}
        draw.RoundedBox(math.min(U(10),h/2),px,py,w,h,style.fond)
        local label = H.Couper(def[1],F.aide,math.max(1,w-U(8)))
        draw.SimpleText(label,F.aide,px+w/2,py+h/2,style.blanc,1,1)
    end
    p.Paint = function()
        apercuAddon()
        for id,c in pairs(cadres) do
            if (c.apercu and id ~= selection) or FrameNumber() - c.frame > 1 then cadres[id] = nil
            elseif not c.parent or id == selection then
                local actif = id == selection
                surface.SetDrawColor(actif and Color(198,163,94) or Color(255,255,255,130))
                surface.DrawOutlinedRect(c.x-2,c.y-2,c.w+4,c.h+4,actif and 2 or 1)
            end
        end
        if prise and cadres[selection] then
            tracer(guideX,true,cadres[selection])
            tracer(guideY,false,cadres[selection])
        end
        local id = cible(gui.MousePos())
        local c = cadres.chat
        if c and selection == "chat" then
            surface.SetDrawColor(198,163,94,255)
            for i = 0, 2 do
                for j = 0, 2 do
                    if i ~= 1 or j ~= 1 then
                        surface.DrawRect(c.x + i*c.w/2 - 4, c.y + j*c.h/2 - 4, 9, 9)
                    end
                end
            end
        end
        p:SetCursor((prise and prise.curseur) or bord(gui.MousePos()) or (id and "sizeall" or "arrow"))
        if id and not prise then
            local x,y = gui.MousePos()
            draw.SimpleTextOutlined(noms[id],"DermaDefaultBold",math.Clamp(x,80,ScrW()-80),math.max(10,y-18),color_white,1,1,1,color_black)
        end
    end
    p.OnMousePressed = function(_, touche)
        local x,y = gui.MousePos()
        local curseur, a, b = bord(x,y)
        local id = curseur and "chat" or cible(x,y)
        if not id or touche ~= MOUSE_LEFT then return end
        choisir(id)
        p:RequestFocus()
        if curseur then
            prise = { curseur = curseur, c = cadres.chat, a = a, b = b, mx = x, my = y }
        else
            prise = { x = x-cadres[id].x, y = y-cadres[id].y }
        end
        p:MouseCapture(true)
    end
    p.OnCursorMoved = function(_, x,y)
        local c = cadres[selection]
        if not prise or not c then return end
        guideX, guideY = nil, nil
        local libre = input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)
        if prise.c then redimensionner(x,y,libre) return end
        x,y = x-prise.x, y-prise.y
        if not libre then
            x,guideX = aligner(x,c.w,"x","w",ScrW(),0,ScrW()-c.w)
            y,guideY = aligner(y,c.h,"y","h",ScrH(),0,ScrH()-c.h)
        end
        placer(c,x,y)
    end
    p.OnMouseReleased = function()
        prise, guideX, guideY = nil, nil, nil
        p:MouseCapture(false)
    end
    p.OnMouseWheeled = function(_, delta)
        if prise then return true end
        choisir(cible(gui.MousePos()) or selection)
        regler(delta * 5)
        return true
    end
    p.OnKeyCodePressed = function(_, key)
        if key == KEY_ESCAPE then p:Remove() return end
        if prise and (key == KEY_LSHIFT or key == KEY_RSHIFT) then p:OnCursorMoved(gui.MousePos()) return end
        local c = cadres[selection]
        if not c or prise then return end
        local dx = key == KEY_LEFT and -1 or key == KEY_RIGHT and 1 or 0
        local dy = key == KEY_UP and -1 or key == KEY_DOWN and 1 or 0
        if dx ~= 0 or dy ~= 0 then placer(c, c.x + dx, c.y + dy) end
    end
    p.OnKeyCodeReleased = function(_, key)
        if prise and (key == KEY_LSHIFT or key == KEY_RSHIFT) then p:OnCursorMoved(gui.MousePos()) end
    end
    p.OnRemove = function()
        reglages, cadres, editeur = original, {}, nil
        hook.Run("LPHud_DispositionFermee")
    end
    hook.Run("LPHud_DispositionOuverte")
end

hook.Add("OnScreenSizeChanged", "LPHud.Disposition", function()
    if D.Edition() then editeur:Remove() end
end)
hook.Add("LPHud_MenuC", "LPHud.Disposition", function(items)
    if H.Config.Capsule.Style == "minimap" then
        items[#items+1] = { label = "Personnaliser le HUD", icone = "settings", fn = ouvrir }
    end
end)
concommand.Add("lp_hud_editer", ouvrir)

