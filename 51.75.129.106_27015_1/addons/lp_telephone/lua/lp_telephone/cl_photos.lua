-- oink.industries
-- lua source: addons/lp_telephone/lua/lp_telephone/cl_photos.lua
local UI = LPTel.UI
local U, C, F = UI.U, UI.C, UI.F
local OP, P = LPTel.OP, LPTel.Photos
local E = UI.Ecrans
local rose = { 231, 82, 153 }
local turquoise = { 96, 233, 203 }
local vus, expirations = {}, {}

-- Les JPEG sont téléchargés lorsque leur carte apparaît à l'écran.
local repertoire = "lp_telephone/photos_cache"
file.CreateDir("lp_telephone")
file.CreateDir(repertoire)
for _, nom in ipairs(file.Find(repertoire .. "/*.jpg", "DATA")) do
    file.Delete(repertoire .. "/" .. nom)
end
local cache, ordre = {}, {}
local prochainImage = 0

local function viderImage(id)
    if not cache[id] then return end
    file.Delete(cache[id].chemin)
    cache[id] = nil
end

local function etatVide(p)
    if next(p.cartes) then return "" end
    if p.suite > 0 then return "Tu peux consulter les photos plus anciennes." end
    if p.mode == 1 and p.avant == 0 then return "Aucune publication dans tes abonnements." end
    return p.avant == 0 and "Aucune photo publiée." or "Aucune photo sur cette page."
end

local function retirerPhoto(id)
    viderImage(id)
    table.RemoveByValue(ordre, id)
    vus[id], expirations[id] = nil, nil
    local p = UI.Courant()
    if not IsValid(p) then return end
    if p.nom == "photos_commentaires" and p.params.id == id then
        p:PublicationRetiree()
        return
    end
    if p.nom == "photos_stories" then
        if IsValid(p.confirmation) and p.confirmation.photoId == id then p.confirmation:Remove() end
        p:RetirerStory(id)
        return
    end
    if p.nom ~= "photos" then return end
    for i = #(p.stories or {}), 1, -1 do
        if p.stories[i].id == id then table.remove(p.stories, i) end
    end
    if p.charge then p.charge.retirees[id] = true end
    if IsValid(p.confirmation) and p.confirmation.photoId == id then p.confirmation:Remove() end
    if p.bande and p.afficherStories then p.afficherStories() end
    local carte = p.cartes[id]
    if not IsValid(carte) then return end
    local liste = p.liste
    local barre = liste:GetVBar()
    local scroll = barre:GetScroll()
    if carte:GetY() < scroll then
        scroll = math.max(carte:GetY(), scroll - carte:GetTall() - U(12))
    end
    p.cartes[id] = nil
    table.RemoveByValue(liste.elems, carte)
    carte:Remove()
    liste:InvalidateLayout(true)
    barre:SetScroll(scroll)
    p.statut = etatVide(p)
    if p.actionVide then p.actionVide:SetVisible(not next(p.cartes) and p.avant == 0) end
end

net.Receive("LPTel.PhotoRetiree", function() retirerPhoto(net.ReadUInt(32)) end)
timer.Create("LPTel.PhotosExpirationClient", 15, 0, function()
    local maintenant = os.time()
    for id, expire in pairs(expirations) do if expire <= maintenant then retirerPhoto(id) end end
end)

net.Receive("LPTel.PhotoImage", function()
    local id, taille = net.ReadUInt(32), net.ReadUInt(16)
    if taille == 0 or taille > P.Octets or cache[id] then return end
    local p = UI.Courant()
    if not IsValid(p) or not p.cartes or not IsValid(p.cartes[id]) then return end
    local data = net.ReadData(taille)
    if not data or #data ~= taille then return end
    local chemin = repertoire .. "/" .. id .. "_" .. util.CRC(data) .. ".jpg"
    file.Write(chemin, data)
    local materiau = Material("../data/" .. chemin, "smooth")
    if materiau:IsError() then file.Delete(chemin) return end
    cache[id] = { materiau = materiau, chemin = chemin }
    ordre[#ordre + 1] = id
    if #ordre > P.Conservation then
        viderImage(table.remove(ordre, 1))
    end
end)

local function texteCentre(p, y, texte)
    local ligne = vgui.Create("DPanel", p)
    ligne:SetPos(0, y)
    ligne:SetSize(p:GetWide(), U(30))
    ligne:SetMouseInputEnabled(false)
    ligne.Paint = function(_, w, h)
        UI.TexteV(isfunction(texte) and texte() or texte, F.Petit, w / 2, h / 2, C.Gris, 255, 1)
    end
    return ligne
end

local function dessinerPhoto(mat, w, h)
    surface.SetMaterial(mat)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(0, 0, w, h)
end

local function requete(p, op, ecrire, rappel)
    if p.requete then return end
    local ticket = {}
    p.requete = ticket
    local function finir(ok, message, data)
        if not IsValid(p) or p.requete ~= ticket then return end
        p.requete = nil
        if UI.Courant() ~= p then return end
        rappel(ok, message ~= "" and message or "Réessaie dans un instant.", data or {})
    end
    LPTel.Action(op, ecrire, finir)
    timer.Simple(16, function() finir(false, "Le serveur ne répond pas. Réessaie.") end)
end

local function panneau(p, x, y, w, h)
    local v = vgui.Create("DPanel", p)
    v:SetPos(x, y)
    v:SetSize(w, h)
    return v
end

local function bouton(p, titre, style, x, y, w, h, clic, icone)
    local b = UI.Bouton(p, titre, style, clic, icone)
    b:SetPos(x, y)
    b:SetSize(w, h)
    return b
end

local function appareilPropre()
    local tel = LPTel.Actuel()
    if tel and tel.proprio then return true end
    LPTel.Info("Utilise ton propre téléphone pour participer.", 1)
end

local function ouvrirProfil(id)
    local p = UI.Courant()
    if IsValid(p) and p.nom == "photos" and p.profil and p.profil.perso == id then return end
    UI.Aller("photos", { profil = id })
end

local function imagePhoto(p, parent, photo)
    local image = vgui.Create("DPanel", parent)
    image.Paint = function(self, w, h)
        local entree = cache[photo.id]
        if entree then
            dessinerPhoto(entree.materiau, w, h)
        else
            UI.Boite(0, 0, w, h, 0, C.Fond2)
            UI.Ico("image", w / 2, h / 2 - U(12), 26, C.Gris)
            UI.TexteV(self.erreur or "Chargement de la photo…", F.Petit, w / 2, h / 2 + U(19), C.Gris, 255, 1)
        end
    end
    image.Think = function(self)
        local t = RealTime()
        if UI.Courant() ~= p or not UI.Ouvert() or cache[photo.id] or self.erreur or t < prochainImage or t < (self.prochain or 0) then return end
        if p.liste then
            local _, y = self:LocalToScreen(0, 0)
            local _, haut = p.liste:LocalToScreen(0, 0)
            if y >= haut + p.liste:GetTall() or y + self:GetTall() <= haut then return end
        end
        if (self.essais or 0) >= 3 then self.erreur = "Photo indisponible" return end
        self.essais = (self.essais or 0) + 1
        prochainImage, self.prochain = t + 0.9, t + 4
        LPTel.Action(OP.PHOTO_IMAGE, function() net.WriteUInt(photo.id, 32) end, function(ok, message, d)
            if d.retiree then retirerPhoto(photo.id) return end
            if IsValid(self) and not ok and message ~= "" then self.erreur = "Photo indisponible" end
        end)
    end
    return image
end

local function confirmerSuppression(p, id)
    if IsValid(p.confirmation) then return end
    local fond = vgui.Create("DPanel", p)
    p.confirmation = fond
    fond.photoId = id
    fond:Dock(FILL)
    fond:SetZPos(100)
    fond:SetMouseInputEnabled(true)
    fond.Paint = function(_, w, h) UI.Boite(0, 0, w, h, 0, C.Noir, 170) end

    local carte = vgui.Create("DPanel", fond)
    carte:SetPos(U(16), p:GetTall() - U(244))
    carte:SetSize(p:GetWide() - U(32), U(194))
    local story = p.nom == "photos_stories"
    carte.Paint = function(_, w, h)
        UI.Boite(0, 0, w, h, U(18), C.CarteClaire)
        UI.TexteV(story and "Supprimer cette story ?" or "Supprimer cette photo ?", F.Moyen, U(16), U(30), C.Texte)
        local texte = fond.erreur or "Elle ne sera plus visible par les autres joueurs."
        for i, ligne in ipairs(UI.Lignes(texte, F.Texte, w - U(32), 3)) do
            UI.TexteV(ligne, F.Texte, U(16), U(45 + i * 21), fond.erreur and C.Rouge or C.Gris)
        end
    end
    local annuler = UI.Bouton(carte, "Annuler", "neutre", function() fond:Remove() end)
    local supprimer = UI.Bouton(carte, function()
        return fond.demande and "Suppression…" or "Supprimer"
    end, "danger", function(self)
        local demande = {}
        fond.erreur, fond.demande = nil, demande
        self.actif, annuler.actif = false, false
        local function reessayer(message)
            if not IsValid(fond) or fond.demande ~= demande then return end
            fond.erreur, fond.demande = message, nil
            self.actif, annuler.actif = true, true
        end
        LPTel.Action(OP.PHOTO_SUPPRIMER, function() net.WriteUInt(id, 32) end, function(ok, message)
            if ok then
                retirerPhoto(id)
                if UI.Courant() == p and UI.Ouvert() then LPTel.Info(story and "Story supprimée." or "Publication supprimée.") end
            else
                reessayer(message ~= "" and message or "Réessaie dans un instant.")
            end
        end)
        timer.Simple(16, function() reessayer("Suppression non confirmée. Réessaie.") end)
    end)
    local largeur = (carte:GetWide() - U(44)) / 2
    annuler:SetPos(U(16), U(134))
    supprimer:SetPos(U(28) + largeur, U(134))
    annuler:SetSize(largeur, U(44))
    supprimer:SetSize(largeur, U(44))
end

local function cartePhoto(p, photo)
    local liste = p.liste
    local largeur = liste:GetWide() - U(40)
    local lignes = photo.legende ~= "" and UI.Lignes(photo.legende, F.Texte, largeur, 8) or {}
    local hauteurImage = math.floor((liste:GetWide() - U(8)) * P.Hauteur / P.Largeur)
    local carte = vgui.Create("DPanel")
    carte:Dock(TOP)
    carte:DockMargin(0, 0, U(8), U(12))
    carte:SetTall(U(120) + hauteurImage + #lignes * U(20))
    carte.Paint = function(_, w, h)
        UI.Boite(0, 0, w, h, U(16), C.Carte)
        UI.Avatar(U(29), U(29), U(32), photo.auteur)
        UI.TexteV(UI.Couper(photo.auteur, F.Nom, w - U(68)), F.Nom, U(55), U(20), C.Texte)
        local detail = photo.pseudo and ("@" .. photo.pseudo .. "  ·  ") or ""
        UI.TexteV(detail .. os.date("%d/%m %H:%M", photo.date), F.Petit, U(55), U(39), C.Gris)
        for i, ligne in ipairs(lignes) do
            UI.TexteV(ligne, F.Texte, U(14), U(50 + i * 20) + hauteurImage, C.Texte)
        end
    end
    liste:AddItem(carte)
    p.cartes[photo.id] = carte

    if photo.perso then
        local auteur = vgui.Create("DButton", carte)
        auteur:SetText("")
        auteur:SetPos(0, 0)
        auteur:SetSize(liste:GetWide() - U(14), U(54))
        auteur.Paint = function() end
        auteur.DoClick = function() ouvrirProfil(photo.perso) end
        auteur:SetTooltip("Voir le profil")
    end
    local image = imagePhoto(p, carte, photo)
    image:Dock(TOP)
    image:DockMargin(0, U(56), 0, 0)
    image:SetTall(hauteurImage)
    local appar = LPTel.Actuel()
    local aimer = UI.Bouton(carte, function()
        return (photo.aime and "♥ " or "♡ ") .. photo.total
    end, "neutre", function(self)
        self.actif = false
        LPTel.Action(OP.PHOTO_AIMER, function()
            net.WriteUInt(photo.id, 32)
            net.WriteBool(not photo.aime)
        end, function(ok, message, d)
            if d.retiree then retirerPhoto(photo.id) return end
            if not IsValid(self) then return end
            self.actif = true
            if ok then photo.aime, photo.total = d.aime, d.total
            elseif d.creer and UI.Courant() == p then UI.Aller("photos_compte")
            elseif message ~= "" then LPTel.Info(message, 1) end
        end)
        timer.Simple(16, function() if IsValid(self) then self.actif = true end end)
    end)
    aimer:SetSize(U(78), U(36))
    aimer:SetPos(U(12), carte:GetTall() - U(48))
    aimer.actif = appar and appar.proprio or false
    aimer:SetTooltip("J’aime")
    local commentaires = bouton(carte, tostring(photo.commentaires or 0), "neutre", U(98), carte:GetTall() - U(48), U(70), U(36), function()
        UI.Aller("photos_commentaires", { id = photo.id })
    end, "message")
    commentaires:SetTooltip("Voir les commentaires")

    if photo.supprimer and ((appar and appar.proprio) or LocalPlayer():IsAdmin()) then
        local retirer = UI.Bouton(carte, "Supprimer", "danger", function() confirmerSuppression(p, photo.id) end, "trash")
        retirer:SetSize(U(134), U(36))
        carte.PerformLayout = function(_, w, h) retirer:SetPos(w - U(146), h - U(48)) end
    end
end

local function nouveau(p)
    if not appareilPropre() then return end
    if p.aCompte == false or (p.profil and p.profil.creer) then return UI.Aller("photos_compte") end
    UI.Aller("photos_nouveau")
end

local function afficherStories(p)
    local bande = p.bande
    for _, enfant in ipairs(bande:GetChildren()) do enfant:Remove() end
    local groupes, auteurs, ordreStories = {}, {}, {}
    for _, story in ipairs(p.stories) do
        if not auteurs[story.perso] then
            auteurs[story.perso] = { story = story, liste = {} }
            groupes[#groupes + 1] = auteurs[story.perso]
        end
        table.insert(auteurs[story.perso].liste, 1, story)
    end
    for _, groupe in ipairs(groupes) do
        groupe.index = #ordreStories + 1
        for _, story in ipairs(groupe.liste) do ordreStories[#ordreStories + 1] = story end
    end
    local pas = bande:GetWide() / 5
    local function puce(rang, nom, story, clic)
        local b = vgui.Create("DButton", bande)
        b:SetText("")
        b:SetPos((rang - 1) * pas, 0)
        b:SetSize(pas, U(86))
        b.DoClick = clic
        b.Paint = function(self, w)
            local couleur = story and (vus[story.id] and C.Ligne or turquoise) or C.CarteClaire
            UI.Boite(w / 2 - U(27), U(9), U(54), U(54), U(27), couleur)
            if story then
                UI.Avatar(w / 2, U(36), U(46), story.auteur, tostring(story.perso))
            else
                UI.IcoGras("plus", w / 2, U(36), 23, C.Texte)
            end
            UI.TexteV(UI.Couper(nom, F.PetitG, w - U(6)), F.PetitG, w / 2, U(76), C.Texte, 255, 1)
        end
    end
    puce(1, "Ta story", nil, function()
        if not appareilPropre() then return end
        if p.aCompte == false then return UI.Aller("photos_compte") end
        UI.Aller("photos_appareil", { story = true })
    end)
    for i = 1, math.min(4, #groupes) do
        local entree = groupes[i]
        puce(i + 1, entree.story.pseudo and ("@" .. entree.story.pseudo) or entree.story.auteur, entree.story, function()
            UI.Aller("photos_stories", { liste = ordreStories, index = entree.index })
        end)
    end
end

local function construireProfil(p, y)
    local w = p:GetWide()
    local bloc = panneau(p, U(15), y, w - U(30), U(214))
    bloc.Paint = function(_, bw, bh)
        UI.Boite(0, 0, bw, bh, U(17), C.Carte)
        UI.DegradeArrondi(0, 0, bw, U(86), U(17), { 29, 66, 92 }, { 46, 36, 82 })
        local profil = p.profil
        if not profil then return end
        UI.Avatar(U(47), U(51), U(53), profil.nom or "Profil", tostring(profil.perso))
        UI.TexteV(UI.Couper(profil.nom or "Ton profil", F.Nom, bw - U(112)), F.Nom, U(88), U(40), C.Texte)
        UI.TexteV(profil.pseudo and ("@" .. profil.pseudo) or (profil.ancien and "Anciennes publications" or "Crée ton compte RP"), F.Petit, U(88), U(63), turquoise)
        if profil.bio and profil.bio ~= "" then
            for i, ligne in ipairs(UI.Lignes(profil.bio, F.Petit, bw - U(32), 3)) do
                UI.TexteV(ligne, F.Petit, U(16), U(83 + i * 15), C.Texte)
            end
        end
        if profil.publications then
            local valeurs = { profil.publications, profil.abonnes, profil.suivis }
            local noms = { "Publications", "Abonnés", "Abonnements" }
            for i, valeur in ipairs(valeurs) do
                local x = bw * (i - 0.5) / 3
                UI.TexteV(tostring(valeur), F.Moyen, x, U(132), C.Texte, 255, 1)
                UI.TexteV(noms[i], F.Petit, x, U(152), C.Gris, 255, 1)
            end
        end
    end
    local action = bouton(bloc, function()
        local profil = p.profil
        if not profil then return "" end
        if profil.creer then return "Créer mon profil" end
        if profil.moi then return "Modifier le profil" end
        return profil.suivi and "Se désabonner" or "S’abonner"
    end, "neutre", U(12), U(169), bloc:GetWide() - U(24), U(35), function()
        local profil = p.profil
        if not profil or not appareilPropre() then return end
        if profil.moi then return UI.Aller("photos_compte", { profil = profil }) end
        requete(p, OP.PHOTO_SUIVRE, function() net.WriteUInt(profil.perso, 32) net.WriteBool(not profil.suivi) end, function(ok, message, d)
            if ok then p.profil = d
            elseif d.creer then UI.Aller("photos_compte")
            else LPTel.Info(message, 1) end
        end)
    end)
    action:SetVisible(false)
    p.chargerProfil = function()
        requete(p, OP.PHOTO_PROFIL, function() net.WriteUInt(p.params.profil, 32) end, function(ok, message, profil)
            if not ok then
                p.statut = message
                return
            end
            p.profil = profil
            action:SetVisible(not profil.ancien)
            if profil.creer then p.statut = "" return end
            E.photos.Charger(p, 0)
        end)
    end
end

E.photos = {
    Construire = function(p)
        local w, h = p:GetWide(), p:GetTall()
        local estProfil = p.params.profil ~= nil
        local y = UI.Entete(p, estProfil and "Photos" or "Accueil", estProfil and "Profil" or "Liberty Photos", {
            { icone = "refresh", nom = "Actualiser", fond = C.Gris, fn = function()
                if p.chargerProfil then p.chargerProfil() else E.photos.Charger(p, 0, {}) end
            end },
            { icone = "plus", nom = "Créer une publication", fond = turquoise, fn = function() nouveau(p) end },
        })
        p.mode = estProfil and 2 or (p.params.mode or 0)
        p.avant, p.suite, p.pages = 0, 0, {}
        p.cartes, p.stories = {}, {}
        p.statut = estProfil and "Chargement du profil…" or "Chargement du fil…"
        local hautListe
        if estProfil then
            construireProfil(p, y + U(2))
            hautListe = y + U(232)
        else
            bouton(p, "Pour tous", p.mode == 0 and "primaire" or "neutre", U(15), y + U(2), (w - U(40)) / 2, U(36),
                function() if p.mode ~= 0 then UI.Remplacer("photos", { mode = 0 }) end end)
            bouton(p, "Abonnements", p.mode == 1 and "primaire" or "neutre", w / 2 + U(5), y + U(2), (w - U(40)) / 2, U(36),
                function() if p.mode ~= 1 then UI.Remplacer("photos", { mode = 1 }) end end)
            p.bande = panneau(p, U(14), y + U(48), w - U(28), U(86))
            p.bande.Paint = function(_, bw, bh) UI.Boite(0, 0, bw, bh, U(16), C.Carte) end
            p.afficherStories = function() afficherStories(p) end
            afficherStories(p)
            hautListe = y + U(149)
        end
        p.liste = UI.Defiler(p, U(14), hautListe, w - U(22), h - hautListe - U(119))
        texteCentre(p, hautListe + U(45), function() return p.statut end)
        if not estProfil then
            p.actionVide = bouton(p, function() return p.aCompte == false and "Créer mon profil" or (p.mode == 1 and "Découvrir des profils" or "Publier une photo") end,
                "neutre", U(60), hautListe + U(84), w - U(120), U(42), function()
                    if p.aCompte ~= false and p.mode == 1 then UI.Aller("photos_explorer") else nouveau(p) end
                end)
            p.actionVide:SetVisible(false)
        end

        p.precedente = UI.Bouton(p, "Plus récentes", "neutre", function()
            local pages = table.Copy(p.pages)
            E.photos.Charger(p, table.remove(pages) or 0, pages)
        end)
        p.suivante = UI.Bouton(p, "Plus anciennes", "neutre", function()
            local pages = table.Copy(p.pages)
            pages[#pages + 1] = p.avant
            E.photos.Charger(p, p.suite, pages)
        end)
        local largeur = (w - U(40)) / 2
        p.precedente:SetPos(U(14), h - U(115))
        p.suivante:SetPos(w - largeur - U(14), h - U(115))
        p.precedente:SetSize(largeur, U(40))
        p.suivante:SetSize(largeur, U(40))
        p.precedente:SetVisible(false)
        p.suivante:SetVisible(false)
        local bas, largeurNav = h - U(63), (w - U(40)) / 3
        bouton(p, "Fil", "neutre", U(12), bas, largeurNav, U(38), function()
            if estProfil then UI.Remplacer("photos") else E.photos.Charger(p, 0, {}) end
        end, "image")
        bouton(p, "Explorer", "neutre", U(20) + largeurNav, bas, largeurNav, U(38), function() UI.Aller("photos_explorer") end, "search")
        bouton(p, "Profil", "neutre", U(28) + largeurNav * 2, bas, largeurNav, U(38), function() UI.Aller("photos", { profil = 0 }) end, "user")
    end,
    Pret = function(p)
        if p.chargerProfil then p.chargerProfil() else E.photos.Charger(p, 0) end
    end,
    Charger = function(p, avant, pages)
        if not UI.Ouvert() or UI.Courant() ~= p or p.charge then return end
        local demande = { retirees = {} }
        p.charge = demande
        LPTel.Action(OP.PHOTOS, function()
            net.WriteUInt(avant, 32)
            net.WriteUInt(p.mode, 2)
            net.WriteUInt(p.profil and p.profil.perso or 0, 32)
        end, function(ok, message, d)
            if not IsValid(p) or p.charge ~= demande then return end
            p.charge = nil
            -- 31/12 : réponse « réussie » mais sans liste lisible (données vides ou illisibles, voir lireJSON dans cl_base.lua) :
            -- traitée comme un échec affiché, au lieu de l'erreur « ipairs (table expected, got nil) ».
            if ok and not istable(d.photos) then ok, message = false, "" end
            if not ok then
                if #p.liste.elems == 0 then p.statut = "Fil indisponible. Actualise pour réessayer." end
                if message ~= "" then LPTel.Info(message, 1) end
                return
            end
            p.avant, p.suite, p.pages = avant, d.suite, pages or p.pages
            p.aCompte = d.compte
            if p.bande and avant == 0 then
                p.stories = {}
                for _, story in ipairs(d.stories or {}) do
                    if not demande.retirees[story.id] then
                        p.stories[#p.stories + 1] = story
                        expirations[story.id] = story.expire
                    end
                end
                afficherStories(p)
            end
            p.liste:Clear()
            p.cartes = {}
            p.liste:GetVBar():SetScroll(0)
            for _, photo in ipairs(d.photos) do
                if not demande.retirees[photo.id] then cartePhoto(p, photo) end
            end
            p.statut = etatVide(p)
            if p.actionVide then p.actionVide:SetVisible(not next(p.cartes) and avant == 0) end
            p.precedente:SetVisible(#p.pages > 0)
            p.suivante:SetVisible(p.suite > 0)
        end)
        timer.Simple(16, function()
            if not IsValid(p) or p.charge ~= demande then return end
            p.charge = nil
            if #p.liste.elems == 0 then p.statut = "Fil indisponible. Actualise pour réessayer." end
        end)
    end,
}

E.photos_explorer = {
    Construire = function(p)
        local y = UI.Entete(p, "Photos", "Explorer")
        local w = p:GetWide()
        local recherche = UI.Champ(p, "Pseudo ou nom RP", 40, function() p:Rechercher() end)
        recherche:SetPos(U(16), y + U(8))
        recherche:SetSize(w - U(88), U(46))
        bouton(p, "", "neutre", w - U(62), y + U(8), U(46), U(46), function() p:Rechercher() end, "search")
        local liste = UI.Defiler(p, U(16), y + U(68), w - U(32), p:GetTall() - y - U(104))
        texteCentre(p, y + U(103), function() return p.statut or "" end)
        p.Rechercher = function()
            local texte = recherche:GetValue()
            requete(p, OP.PHOTO_RECHERCHE, function() net.WriteString(texte) end, function(ok, message, d)
                if not ok then LPTel.Info(message, 1) return end
                if not istable(d.profils) then p.statut = "Recherche indisponible. Réessaie." return end   -- 31/12 : réponse illisible
                liste:Clear()
                p.statut = #d.profils == 0 and "Aucun profil trouvé." or ""
                for _, profil in ipairs(d.profils) do
                    UI.LigneG(liste, U(62), function(_, lw, lh)
                        UI.Avatar(U(29), lh / 2, U(36), profil.nom, profil.pseudo)
                        UI.TexteV(UI.Couper(profil.nom, F.Nom, lw - U(100)), F.Nom, U(58), U(22), C.Texte)
                        UI.TexteV("@" .. profil.pseudo, F.PetitG, U(58), U(42), turquoise)
                        UI.Chevron(lw - U(18), lh / 2)
                    end, function() ouvrirProfil(tonumber(profil.perso)) end)
                end
            end)
        end
    end,
    Pret = function(p) p:Rechercher() end,
}

E.photos_compte = {
    Construire = function(p, params)
        local profil = params.profil or {}
        local y = UI.Entete(p, "Retour", profil.pseudo and "Modifier le profil" or "Créer ton profil")
        local w = p:GetWide()
        local carte = panneau(p, U(16), y + U(14), w - U(32), U(114))
        carte.Paint = function(_, bw, bh)
            UI.DegradeArrondi(0, 0, bw, bh, U(17), { 29, 66, 92 }, { 46, 36, 82 })
            local tel = LPTel.Actuel() or {}
            local nom = profil.nom or tel.proprioNom or "Ton personnage"
            UI.Avatar(U(44), bh / 2, U(48), nom, tel.numero)
            UI.TexteV(UI.Couper(nom, F.Nom, bw - U(104)), F.Nom, U(83), U(43), C.Texte)
            UI.TexteV("Compte lié à ton personnage", F.Petit, U(83), U(68), C.Texte)
        end
        local pseudo = UI.Champ(p, "Identifiant public", P.Pseudo)
        pseudo:SetPos(U(16), y + U(150))
        pseudo:SetSize(w - U(32), U(48))
        pseudo:SetText(profil.pseudo or "")
        local bio = UI.Champ(p, "Bio (facultative)", P.Bio)
        bio:SetPos(U(16), y + U(211))
        bio:SetSize(w - U(32), U(48))
        bio:SetText(profil.bio or "")
        texteCentre(p, y + U(275), "Identifiant unique de 3 à 20 caractères")
        bouton(p, function() return p.requete and "Enregistrement…" or (profil.pseudo and "Enregistrer" or "Créer mon profil") end,
            "primaire", U(16), y + U(324), w - U(32), U(48), function()
                if not appareilPropre() then return end
                requete(p, OP.PHOTO_PROFIL_SAUVER, function()
                    net.WriteString(pseudo:GetValue())
                    net.WriteString(bio:GetValue())
                end, function(ok, message)
                    if not ok then return LPTel.Info(message, 1) end
                    if profil.pseudo then UI.Retour() else UI.Remplacer("photos") end
                end)
            end)
    end,
}

E.photos_nouveau = {
    Construire = function(p)
        local y = UI.Entete(p, "Photos", "Nouveau")
        local w = p:GetWide()
        local choix = {
            { "Publication", "Ajoute une photo au fil et à ton profil.", "image" },
            { "Story", "Partage une photo visible pendant 24 h.", "camera" },
        }
        for i, option in ipairs(choix) do
            local story = i == 2
            local b = vgui.Create("DButton", p)
            b:SetText("")
            b:SetPos(U(16), y + U(16 + (i - 1) * 112))
            b:SetSize(w - U(32), U(98))
            b.Paint = function(self, bw, bh)
                UI.Boite(0, 0, bw, bh, U(17), self:IsHovered() and C.CarteClaire or C.Carte)
                UI.Brillant(U(14), U(26), U(46), U(46), U(10), story and rose or { 35, 155, 151 })
                UI.IcoGras(option[3], U(37), U(49), 22, C.Blanc)
                UI.TexteV(option[1], F.Moyen, U(76), U(38), C.Texte)
                UI.TexteV(UI.Couper(option[2], F.Petit, bw - U(93)), F.Petit, U(76), U(62), C.Gris)
            end
            b.DoClick = function() UI.Aller("photos_appareil", { story = story }) end
        end
    end,
}

E.photos_commentaires = {
    Construire = function(p, params)
        local y = UI.Entete(p, "Photo", "Commentaires", {
            { icone = "refresh", nom = "Actualiser", fn = function() p:Charger() end },
        })
        local w, h = p:GetWide(), p:GetTall()
        local liste = UI.Defiler(p, U(16), y + U(10), w - U(32), h - y - U(119))
        texteCentre(p, y + U(45), function() return p.statut or "Chargement…" end)
        local saisir = UI.Champ(p, "Écrire un commentaire", P.Commentaire, function() p:Envoyer() end)
        saisir:SetPos(U(16), h - U(90))
        saisir:SetSize(w - U(88), U(46))
        saisir:SetVisible(false)
        local envoyer = bouton(p, "", "primaire", w - U(62), h - U(90), U(46), U(46), function() p:Envoyer() end, "send")
        envoyer:SetVisible(false)
        p.PublicationRetiree = function()
            p.requete = nil
            p.statut = "Cette publication a été retirée."
            liste:Clear()
            saisir:Hide()
            envoyer:Hide()
            if IsValid(p.boutonCompte) then p.boutonCompte:Remove() end
        end
        local function reponse(ok, message, d)
            if d.retiree then return p:PublicationRetiree() end
            if not ok then LPTel.Info(message, 1) end
        end
        p.Charger = function()
            requete(p, OP.PHOTO_COMMENTAIRES, function() net.WriteUInt(params.id, 32) end, function(ok, message, d)
                if not ok then p.statut = message return reponse(ok, message, d) end
                if not istable(d.commentaires) then p.statut = "Commentaires indisponibles. Réessaie." return end   -- 31/12 : réponse illisible
                liste:Clear()
                p.statut = #d.commentaires == 0 and "Aucun commentaire." or ""
                envoyer:SetVisible(d.compte)
                saisir:SetVisible(d.compte)
                if not d.compte and not IsValid(p.boutonCompte) then
                    p.boutonCompte = bouton(p, "Créer mon profil", "neutre", U(64), h - U(90), w - U(128), U(46), function()
                        if appareilPropre() then UI.Aller("photos_compte") end
                    end)
                end
                for _, commentaire in ipairs(d.commentaires) do
                    local lignes = UI.Lignes(commentaire.texte, F.Texte, w - U(75), 8)
                    local ligne = UI.LigneG(liste, U(54 + #lignes * 19), function(_, lw)
                        UI.TexteV(UI.Couper("@" .. commentaire.pseudo, F.Nom, lw - U(100)), F.Nom, U(14), U(23), turquoise)
                        for i, l in ipairs(lignes) do UI.TexteV(l, F.Texte, U(14), U(30 + i * 19), C.Texte) end
                    end, function() ouvrirProfil(commentaire.perso) end)
                    if commentaire.supprimer then
                        local retirer = UI.Rond(ligne, "trash", C.Rouge, function()
                            requete(p, OP.PHOTO_COMMENTAIRE_SUPPRIMER, function()
                                net.WriteUInt(params.id, 32)
                                net.WriteUInt(commentaire.id, 32)
                            end, function(bon, info, donnees)
                                if bon then p:Charger() else reponse(bon, info, donnees) end
                            end)
                        end, "Supprimer le commentaire", 32, nil, "teinte")
                        ligne.PerformLayout = function(_, lw) retirer:SetPos(lw - U(42), U(7)) end
                    end
                end
            end)
        end
        p.Envoyer = function()
            if not appareilPropre() then return end
            local texte = LPTel.Nettoyer(saisir:GetValue(), P.Commentaire)
            if texte == "" then return end
            requete(p, OP.PHOTO_COMMENTER, function() net.WriteUInt(params.id, 32) net.WriteString(texte) end, function(ok, message, d)
                if not ok then return reponse(ok, message, d) end
                saisir:SetText("")
                saisir:KillFocus()
                p:Charger()
            end)
        end
    end,
    Pret = function(p) p:Charger() end,
}

E.photos_stories = {
    Construire = function(p, params)
        local y = UI.Entete(p, "Photos", nil)
        local w, h = p:GetWide(), p:GetTall()
        local stories, index = table.Copy(params.liste), params.index or 1
        p.cartes = {}
        local corps = panneau(p, U(12), y + U(6), w - U(24), h - y - U(120))
        local image, debut
        local function afficher()
            for _, enfant in ipairs(corps:GetChildren()) do enfant:Remove() end
            p.cartes, image, debut = {}, nil, nil
            local s = stories[index]
            if not s then return end
            local largeur = corps:GetWide()
            image = imagePhoto(p, corps, s)
            image:SetPos(0, U(83))
            image:SetSize(largeur, largeur)
            p.cartes[s.id] = image
            bouton(corps, "Profil", "neutre", largeur - U(77), U(28), U(69), U(36), function() ouvrirProfil(s.perso) end)
            if s.supprimer then
                bouton(corps, "Supprimer", "danger", U(14), corps:GetTall() - U(44), U(116), U(34), function() confirmerSuppression(p, s.id) end)
            end
        end
        corps.Paint = function(_, bw, bh)
            UI.Boite(0, 0, bw, bh, U(16), C.Carte)
            local s = stories[index]
            if not s then return UI.TexteV("Cette story n’est plus disponible.", F.Texte, bw / 2, bh / 2, C.Texte, 255, 1) end
            local largeur = (bw - U(20) - (#stories - 1) * U(3)) / #stories
            for i = 1, #stories do
                local x = U(10) + (i - 1) * (largeur + U(3))
                UI.Boite(x, U(10), largeur, U(3), U(2), C.CarteClaire)
                local taux = i < index and 1 or (i == index and debut and math.Clamp((RealTime() - debut) / 8, 0, 1) or 0)
                if taux > 0 then UI.Boite(x, U(10), largeur * taux, U(3), U(2), turquoise) end
            end
            UI.Avatar(U(33), U(48), U(36), s.auteur, tostring(s.perso))
            UI.TexteV(UI.Couper(s.auteur, F.Nom, bw - U(142)), F.Nom, U(58), U(39), C.Texte)
            UI.TexteV(s.pseudo and ("@" .. s.pseudo) or "", F.Petit, U(58), U(58), C.Gris)
            for i, ligne in ipairs(UI.Lignes(s.legende, F.Texte, bw - U(28), 4)) do
                UI.TexteV(ligne, F.Texte, U(14), bw + U(77 + i * 19), C.Texte)
            end
        end
        local function avancer()
            if index >= #stories then return UI.Retour() end
            index = index + 1
            afficher()
        end
        bouton(p, "Précédente", "neutre", U(14), h - U(91), (w - U(40)) / 2, U(44), function()
            if index > 1 then index = index - 1 afficher() end
        end)
        bouton(p, "Suivante", "neutre", w / 2 + U(6), h - U(91), (w - U(40)) / 2, U(44), avancer)
        p.RetirerStory = function(_, id)
            for i = #stories, 1, -1 do
                if stories[i].id == id then
                    table.remove(stories, i)
                    if i < index or index > #stories then index = math.max(index - 1, 1) end
                    afficher()
                    return
                end
            end
        end
        p.AvancerStory = function()
            local s = stories[index]
            if not s or UI.Courant() ~= p or not UI.Ouvert() or IsValid(p.confirmation) then return end
            if s.expire <= os.time() then retirerPhoto(s.id) return end
            if not debut and IsValid(image) and cache[s.id] then
                vus[s.id], debut = true, RealTime()
            end
            if debut and RealTime() - debut >= 8 then avancer() end
        end
        afficher()
    end,
    Think = function(p) p:AvancerStory() end,
}

local cible, viseur
hook.Add("PostRender", "LPTel.Photos", function()
    local p, lp = UI.Courant(), LocalPlayer()
    if not UI.Ouvert() or not IsValid(p) or p.nom ~= "photos_appareil" or p.jpeg or not IsValid(lp) then return end
    local t = RealTime()
    if not p.declencher and t < (p.prochainRendu or 0) then return end
    p.prochainRendu = t + 0.08
    cible = cible or GetRenderTargetEx("lp_tel_photo_rt", P.Largeur, P.Hauteur, RT_SIZE_LITERAL,
        MATERIAL_RT_DEPTH_SEPARATE, 0, 0, IMAGE_FORMAT_RGB888)
    viseur = viseur or CreateMaterial("lp_tel_photo_viseur", "UnlitGeneric", { ["$basetexture"] = cible:GetName() })
    local regard = lp:EyeAngles()
    local photo
    render.PushRenderTarget(cible)
    render.Clear(0, 0, 0, 255, true, true)
    render.RenderView({
        origin = lp:EyePos(), angles = Angle(math.Clamp(regard.p + p.tangage, -89, 89), regard.y + p.lacet, 0),
        x = 0, y = 0, w = P.Largeur, h = P.Hauteur, aspectratio = P.Largeur / P.Hauteur,
        fov = 70, drawviewmodel = false, drawhud = false,
    })
    if p.declencher then
        for qualite = 85, 10, -15 do
            photo = render.Capture({ format = "jpeg", x = 0, y = 0, w = P.Largeur, h = P.Hauteur, quality = qualite, alpha = false })
            if photo and #photo > 0 and #photo <= P.Octets then break end
            photo = nil
        end
    end
    render.PopRenderTarget()
    p.viseurPret = true
    if not p.declencher then return end
    p.declencher = false
    if photo then
        p.jpeg = photo
        LPTel.Son("Toucher")
        p.Actualiser()
    else
        LPTel.Info("La photo n’a pas pu être prise.", 1)
    end
end)

E.photos_appareil = {
    Construire = function(p, params)
        local y = UI.Entete(p, "Photos", params.story and "Nouvelle story" or "Nouvelle photo")
        local largeur = p:GetWide() - U(32)
        local hauteur = math.floor(largeur * P.Hauteur / P.Largeur)
        p.tangage, p.lacet = 0, 0
        local cibleUI = vgui.Create("DPanel", p)
        cibleUI:SetPos(U(16), y + U(14))
        cibleUI:SetSize(largeur, hauteur)
        cibleUI.Paint = function(_, w, h)
            if p.viseurPret then dessinerPhoto(viseur, w, h) end
        end
        cibleUI.OnMousePressed = function(self, bouton)
            if bouton ~= MOUSE_LEFT or p.jpeg then return end
            self.mx, self.my = gui.MousePos()
            self:MouseCapture(true)
        end
        cibleUI.OnMouseReleased = function(self, bouton)
            if bouton ~= MOUSE_LEFT then return end
            self.mx = nil
            self:MouseCapture(false)
        end
        cibleUI.Think = function(self)
            if not self.mx then return end
            local mx, my = gui.MousePos()
            p.lacet = math.Clamp(p.lacet + (self.mx - mx) / UI.Facteur() * 0.18, -80, 80)
            p.tangage = math.Clamp(p.tangage + (my - self.my) / UI.Facteur() * 0.18, -60, 60)
            self.mx, self.my = mx, my
        end
        local bas = y + U(14) + hauteur
        local aide = texteCentre(p, bas + U(8), "Fais glisser l’image pour cadrer.")
        local champ = UI.Champ(p, "Ajouter une légende (facultatif)", P.Legende)
        champ:SetPos(U(16), bas + U(18))
        champ:SetSize(largeur, U(46))

        local reprendre = UI.Bouton(p, "Reprendre", "neutre", function()
            p.jpeg = nil
            p.Actualiser()
        end, "camera")
        reprendre:SetPos(U(16), bas + U(76))
        reprendre:SetSize(U(142), U(46))
        local publier = UI.Bouton(p, function() return p.envoi and "Publication…" or "Publier" end, "primaire", function()
            local tel = LPTel.Actuel()
            if p.envoi or not p.jpeg or not tel or tel.id ~= p.telId then return end
            local legende = LPTel.Nettoyer(champ:GetValue(), P.Legende)
            local jpeg = p.jpeg
            p.envoi = RealTime()
            local envoi = p.envoi
            p.Actualiser()
            LPTel.Action(OP.PHOTO_PUBLIER, function()
                net.WriteUInt(p.telId, 32)
                net.WriteUInt(#legende, 8)
                if #legende > 0 then net.WriteData(legende, #legende) end
                net.WriteUInt(#jpeg, 16)
                net.WriteData(jpeg, #jpeg)
                net.WriteBool(params.story == true)
            end, function(ok, message, d)
                if not IsValid(p) or p.envoi ~= envoi then return end
                p.envoi = nil
                p.Actualiser()
                if ok then
                    if UI.Ouvert() and UI.Courant() == p then UI.Remplacer("photos") end
                    LPTel.Info(params.story and "Story publiée pour 24 h." or "Photo publiée.")
                else
                    if d.creer and UI.Courant() == p then UI.Aller("photos_compte")
                    else LPTel.Info(message ~= "" and message or "Réessaie dans un instant.", 1) end
                end
            end)
            timer.Simple(18, function()
                if not IsValid(p) or p.envoi ~= envoi then return end
                p.envoi = nil
                p.Actualiser()
                LPTel.Info("Publication non confirmée. Vérifie le fil.", 1)
            end)
        end, "send")
        publier:SetPos(U(168), bas + U(76))
        publier:SetSize(largeur - U(152), U(46))
        local capturer = UI.Bouton(p, "Prendre la photo", "primaire", function() p.declencher = true end, "camera")
        capturer:SetPos(U(16), bas + U(47))
        capturer:SetSize(largeur, U(48))
        p.Actualiser = function()
            local apercu = p.jpeg ~= nil
            aide:SetVisible(not apercu)
            capturer:SetVisible(not apercu)
            champ:SetVisible(apercu)
            reprendre:SetVisible(apercu)
            reprendre.actif = not p.envoi
            publier:SetVisible(apercu)
            publier.actif = not p.envoi
        end
        p.Actualiser()
    end,
}

LPTel.AjouterAppli("photos", { nom = "Photos", ecran = "photos", icone = "camera", fond = rose })

