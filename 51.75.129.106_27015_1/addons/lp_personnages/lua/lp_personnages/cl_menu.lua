-- oink.industries
-- lua source: addons/lp_personnages/lua/lp_personnages/cl_menu.lua
--[[-------------------------------------------------------------------------
    lp_personnages : écran des personnages (CLIENT)
    Deux modes :
      "intro" : à la connexion, par-dessus la caméra cinématique
      "jeu"   : changement de personnage en cours de partie (menu C ou
                commande « lp_personnages »)
    Vues : chargement → sélection ↔ création ; fenêtre de suppression.
    Le client ne décide de rien : chaque action part au serveur, qui répond.
---------------------------------------------------------------------------]]
local cfg = LPPerso.Config
local Adoucir, Sortie = LPPerso.Adoucir, LPPerso.Sortie

---------------------------------------------------------------- style
local C = {
    verre      = Color(11, 20, 40, 215),
    verreClair = Color(19, 30, 54, 235),
    champ      = Color(255, 255, 255, 10),
    contour    = Color(255, 255, 255, 24),
    texte      = Color(243, 239, 227),
    texteDim   = Color(155, 164, 185),
    accent     = Color(198, 163, 94),
    sombre     = Color(11, 20, 40),
    danger     = Color(224, 122, 110),
    ok         = Color(143, 191, 154),
    photo      = Color(19, 30, 54),
}

local echelle = 1
local function S(v) return math.floor(v * echelle + 0.5) end

local function Polices()
    echelle = math.max(0.7, ScrH() / 1080)
    local function P(nom, taille, graisse) surface.CreateFont(nom, { font = "Roboto", size = S(taille), weight = graisse, extended = true }) end
    P("LP_P_Logo", 58, 300)
    P("LP_P_LogoPetit", 22, 600)
    P("LP_P_Titre", 32, 700)
    P("LP_P_Sous", 15, 500)
    P("LP_P_Texte", 16, 400)
    P("LP_P_Petit", 12, 700)
    P("LP_P_Bouton", 15, 700)
    P("LP_P_Prenom", 15, 500)
    P("LP_P_Nom", 24, 800)
    P("LP_P_Champ", 19, 500)
    P("LP_P_Fleche", 34, 300)
end
Polices()
hook.Add("OnScreenSizeChanged", "LP_Perso_Polices", Polices)

-- Texte espacé lettre par lettre (logo)
local function TexteEspace(texte, police, x, y, espace, couleur, centre)
    surface.SetFont(police)
    local largeurs, total = {}, 0
    for _, c in utf8.codes(texte) do
        local ch = utf8.char(c)
        local w = surface.GetTextSize(ch)
        largeurs[#largeurs + 1] = { ch, w }
        total = total + w + espace
    end
    total = total - espace
    local px = centre and (x - total / 2) or x
    surface.SetTextColor(couleur)
    for _, l in ipairs(largeurs) do
        surface.SetTextPos(px, y)
        surface.DrawText(l[1])
        px = px + l[2] + espace
    end
    return total
end

local function Sablier(cx, cy, r, couleur)
    local t = RealTime() * 4
    for i = 0, 7 do
        local a = t + i * math.pi / 4
        surface.SetDrawColor(couleur.r, couleur.g, couleur.b, 40 + i * 26)
        local s = S(3) + i * 0.3
        surface.DrawRect(cx + math.cos(a) * r - s / 2, cy + math.sin(a) * r - s / 2, s, s)
    end
end

local function Son(s) surface.PlaySound(s or "garrysmod/ui_click.wav") end

---------------------------------------------------------------- composants
-- Bouton : style "plein", "contour", "lien" ou "danger"
local function Bouton(parent, texte, style, fn)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.texte, b.style, b.survol = texte, style or "plein", 0
    b.Paint = function(self, w, h)
        local actif = self:IsEnabled()
        self.survol = Lerp(FrameTime() * 12, self.survol, (actif and self:IsHovered()) and 1 or 0)
        local s = self.survol
        local st = self.style
        if st == "plein" then
            local c = actif and C.accent or C.texteDim
            draw.RoundedBox(h / 2, 0, 0, w, h, Color(c.r + 20 * s, c.g + 20 * s, c.b + 20 * s))
            draw.SimpleText(self.texte, "LP_P_Bouton", w / 2, h / 2, C.sombre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif st == "danger" then
            draw.RoundedBox(h / 2, 0, 0, w, h, Color(C.danger.r, C.danger.g, C.danger.b, 200 + 55 * s))
            draw.SimpleText(self.texte, "LP_P_Bouton", w / 2, h / 2, C.sombre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif st == "contour" then
            draw.RoundedBox(h / 2, 0, 0, w, h, Color(255, 255, 255, 40 + 40 * s))
            draw.RoundedBox(h / 2, 1, 1, w - 2, h - 2, Color(11, 20, 40, 235))
            draw.SimpleText(self.texte, "LP_P_Bouton", w / 2, h / 2, actif and C.texte or C.texteDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else -- lien
            local c = actif and Color(243, 239, 227, 120 + 135 * s) or C.texteDim
            draw.SimpleText(self.texte, "LP_P_Sous", w / 2, h / 2, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    b.DoClick = function(self)
        if not self:IsEnabled() then return end
        local E = LPPerso.Ecran
        if IsValid(E) and E.attente then return end
        Son()
        fn(self)
    end
    b.OnCursorEntered = function(self) if self:IsEnabled() then Son("garrysmod/ui_hover.wav") end end
    return b
end

-- Champ de saisie ; max = nombre de caractères ; chiffres = true pour la date.
-- Renvoie le cadre (position, taille, état d'erreur) ; la saisie est cadre.e
local function Champ(parent, indice, max, chiffres)
    local cadre = vgui.Create("DPanel", parent)
    cadre.focus = 0
    local e = vgui.Create("DTextEntry", cadre)
    cadre.e = e
    e:Dock(FILL)
    e:DockMargin(S(14), 0, S(8), 0)
    e:SetFont("LP_P_Champ")
    e:SetPlaceholderText(indice)
    e:SetPlaceholderColor(C.texteDim)
    e:SetUpdateOnType(true)
    e:SetDrawLanguageID(false)
    e.AllowInput = function(self, ch)
        if chiffres and not string.match(ch, "^%d$") then return true end
        if (utf8.len(self:GetValue()) or 0) >= max then return true end
    end
    e.Paint = function(self) self:DrawTextEntryText(C.texte, C.photo, C.accent) end
    cadre.Paint = function(self, w, h)
        self.focus = Lerp(FrameTime() * 12, self.focus, e:HasFocus() and 1 or 0)
        draw.RoundedBox(S(10), 0, 0, w, h, C.champ)
        local c = self.erreur and C.danger or C.accent
        surface.SetDrawColor(c.r, c.g, c.b, 60 + 195 * math.max(self.focus, self.erreur and 1 or 0))
        local lw = (w - S(20)) * (0.25 + 0.75 * self.focus)
        surface.DrawRect(w / 2 - lw / 2, h - 2, lw, 2)
    end
    cadre.OnMousePressed = function() e:RequestFocus() end
    return cadre
end

-- Photo (DModelPanel) : buste du modèle, sans rotation
local function Photo(parent, modele, skin, groupes)
    local p = vgui.Create("DModelPanel", parent)
    p:SetModel(modele)
    p:SetFOV(26)
    p:SetMouseInputEnabled(false)
    p:SetAmbientLight(Color(80, 80, 95))
    p:SetDirectionalLight(BOX_FRONT, Color(255, 240, 220))
    p:SetDirectionalLight(BOX_TOP, Color(120, 130, 160))
    local ent = p:GetEntity()
    if IsValid(ent) then
        ent:SetSkin(skin or 0)
        for paire in string.gmatch(groupes or "", "[^;]+") do
            local id, val = string.match(paire, "^(%d+)=(%d+)$")
            if id then ent:SetBodygroup(tonumber(id), tonumber(val)) end
        end
        local seq = ent:LookupSequence("idle_all_01")
        if seq and seq > 0 then ent:ResetSequence(seq) end
        ent:SetCycle(0)
        ent:SetupBones()
        local tete = Vector(0, 0, 64)
        local os_ = ent:LookupBone("ValveBiped.Bip01_Head1")
        if os_ then
            local pos = ent:GetBonePosition(os_)
            if pos and pos ~= ent:GetPos() then tete = pos end
        end
        local cible = tete - Vector(0, 0, 9)
        p:SetLookAt(cible)
        p:SetCamPos(cible + Vector(78, 18, 4))
    end
    p.LayoutEntity = function(self) self:RunAnimation() end
    return p
end

---------------------------------------------------------------- état
LPPerso.Donnees = LPPerso.Donnees -- dernière liste reçue du serveur

local function Personnage(id)
    for _, p in ipairs(LPPerso.Donnees and LPPerso.Donnees.liste or {}) do
        if p.id == id then return p end
    end
end

local function DateFr(iso)
    local a, m, j = string.match(iso or "", "^(%d+)%-(%d+)%-(%d+)")
    return a and (j .. "/" .. m .. "/" .. a) or ""
end

local function Age(iso)
    local a, m, j = string.match(iso or "", "^(%d+)%-(%d+)%-(%d+)")
    if not a then return 0 end
    local now = os.date("*t")
    local age = now.year - tonumber(a)
    if now.month < tonumber(m) or (now.month == tonumber(m) and now.day < tonumber(j)) then age = age - 1 end
    return age
end

---------------------------------------------------------------- écran principal
local Vues = {}

function LPPerso.Ouvrir(mode)
    if IsValid(LPPerso.Ecran) then LPPerso.Ecran:Remove() end
    local E = vgui.Create("EditablePanel")
    LPPerso.Ecran = E
    E:SetSize(ScrW(), ScrH())
    E:MakePopup()
    E.mode = mode
    E.ouvert = RealTime()
    E.ouvertSys = SysTime()
    E.delaiContenu = mode == "intro" and 1.5 or 0
    E.modeles = {}

    E.contenu = vgui.Create("EditablePanel", E)
    E.contenu:SetSize(ScrW(), ScrH())
    E.contenu:SetAlpha(0)

    function E:Afficher(vue, ...)
        self.vue = vue
        self.contenu:Clear()
        self.modeles = {}
        self.vueDebut = RealTime()
        Vues[vue](self, self.contenu, ...)
    end

    function E:Erreur(texte, positif)
        self.message = { texte = texte, debut = RealTime(), positif = positif }
    end

    function E:Attendre(oui)
        self.attente = oui
        if not oui then self.persoChoisi = nil end
        self.attenteDepuis = oui and RealTime() or nil
    end

    function E:Fermer()
        if self.mode == "jeu" then self:Remove() end
    end

    E.Think = function(self)
        local t = RealTime() - self.ouvert
        local a = Sortie((t - self.delaiContenu) / 0.6)
        self.contenu:SetAlpha(255 * a)
        for _, m in ipairs(self.modeles) do
            if IsValid(m) then m:SetAlpha(255 * a * (m.facteurAlpha or 1)) end
        end
        -- Sécurité : pas de réponse du serveur → on rend la main
        if self.attenteDepuis and RealTime() - self.attenteDepuis > 12 then
            local choix = self.persoChoisi
            self:Attendre(false)
            self:Erreur("Le serveur ne répond pas, réessaie.")
            -- Vérifier le personnage actif sans relancer la sélection.
            if choix then
                self.choixAVerifier = choix
                net.Start("LP_Perso_Pret")
                net.SendToServer()
            end
        end
    end

    E.Paint = function(self, w, h)
        local t = RealTime() - self.ouvert
        if self.mode == "jeu" then
            Derma_DrawBackgroundBlur(self, self.ouvertSys)
            surface.SetDrawColor(8, 12, 20, 200)
            surface.DrawRect(0, 0, w, h)
        else
            -- bandes cinéma et vignette sur la caméra d'intro
            local bande = S(70) * Sortie(t / 1.4)
            surface.SetDrawColor(0, 0, 0, 255)
            surface.DrawRect(0, 0, w, bande)
            surface.DrawRect(0, h - bande, w, bande)
            surface.SetDrawColor(6, 10, 18, 75 + 65 * Sortie((t - self.delaiContenu + 0.4) / 0.8))
            surface.DrawRect(0, 0, w, h)
        end

        -- Logo : grand au centre, puis il glisse en haut à gauche
        local p = self.mode == "intro" and Adoucir((t - 1.0) / 0.65) or 1
        local apparition = 0.75 + 0.25 * Sortie(t / 0.45)
        if p < 1 then
            local espace = S(18) + S(10) * (1 - apparition)
            local cy = h * 0.45 - S(40) * p
            local alpha = 255 * apparition * (1 - p)
            TexteEspace(cfg.Titre, "LP_P_Logo", w / 2, cy, espace, ColorAlpha(C.texte, alpha), true)
            local lw = S(260) * Sortie(t / 0.55)
            surface.SetDrawColor(C.accent.r, C.accent.g, C.accent.b, alpha)
            surface.DrawRect(w / 2 - lw / 2, cy + S(82), lw, 1)
            draw.SimpleText(string.upper(cfg.SousTitre), "LP_P_Sous", w / 2, cy + S(96), ColorAlpha(C.accent, alpha * Sortie(t / 0.5)), TEXT_ALIGN_CENTER)
        end
        if p > 0 then
            TexteEspace(cfg.Titre, "LP_P_LogoPetit", S(48), S(42) + (self.mode == "intro" and S(40) or 0), S(6), ColorAlpha(C.texte, 255 * p), false)
            surface.SetDrawColor(C.accent.r, C.accent.g, C.accent.b, 255 * p)
            surface.DrawRect(S(48), S(76) + (self.mode == "intro" and S(40) or 0), S(36), 2)
        end
    end

    E.PaintOver = function(self, w, h)
        if self.persoChoisi then
            draw.SimpleText("Chargement du personnage…", "LP_P_Texte", w / 2, h - S(36),
                C.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return
        end
        -- message d'erreur / d'information en haut
        local m = self.message
        if not m then return end
        local e = RealTime() - m.debut
        if e > 5 then self.message = nil return end
        local a = math.min(Sortie(e / 0.3), 1 - Adoucir((e - 4.4) / 0.6))
        surface.SetFont("LP_P_Texte")
        local tw = surface.GetTextSize(m.texte)
        local bw, bh = tw + S(48), S(44)
        local x, y = w / 2 - bw / 2, S(118) + S(10) * (1 - a)
        local c = m.positif and C.ok or C.danger
        draw.RoundedBox(bh / 2, x, y, bw, bh, Color(19, 30, 54, 240 * a))
        draw.RoundedBox(bh / 2, x, y, S(6), bh, Color(c.r, c.g, c.b, 255 * a))
        draw.SimpleText(m.texte, "LP_P_Texte", w / 2, y + bh / 2, ColorAlpha(C.texte, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    E.OnRemove = function() if LPPerso.Ecran == E then LPPerso.Ecran = nil end end

    if mode == "intro" then
        LPPerso.DemarrerIntro()
        LPPerso.Fondu(0, 0, nil, 0) -- aucun voile sur le menu de connexion
    end

    local d = LPPerso.Donnees
    if not d then E:Afficher("chargement")
    elseif #d.liste == 0 then E:Afficher("creation")
    else E:Afficher("selection") end
    return E
end

-- En-tête de vue : titre + sous-titre centrés
local function EnTete(P, titre, sous)
    local h = vgui.Create("DPanel", P)
    h:SetSize(ScrW(), S(90))
    h:SetPos(0, S(130))
    h:SetMouseInputEnabled(false)
    h.Paint = function(_, w)
        draw.SimpleText(titre, "LP_P_Titre", w / 2, 0, C.texte, TEXT_ALIGN_CENTER)
        if sous then draw.SimpleText(sous, "LP_P_Sous", w / 2, S(46), C.texteDim, TEXT_ALIGN_CENTER) end
    end
end

---------------------------------------------------------------- vue : chargement
Vues.chargement = function(E, P)
    local z = vgui.Create("DPanel", P)
    z:SetSize(ScrW(), ScrH())
    z:SetMouseInputEnabled(false)
    local reessayer
    z.Paint = function(_, w, h)
        local e = RealTime() - E.vueDebut
        if e > 20 then
            draw.SimpleText("La base de données ne répond pas.", "LP_P_Texte", w / 2, h * 0.62, C.texte, TEXT_ALIGN_CENTER)
            draw.SimpleText("Réessaie dans un instant, ou préviens le staff si cela continue.", "LP_P_Sous", w / 2, h * 0.62 + S(28), C.texteDim, TEXT_ALIGN_CENTER)
            if not IsValid(reessayer) then
                reessayer = Bouton(P, "Réessayer", "contour", function()
                    net.Start("LP_Perso_Pret") net.SendToServer()
                    E.vueDebut = RealTime()
                    reessayer:Remove()
                end)
                reessayer:SetSize(S(180), S(44))
                reessayer:SetPos(w / 2 - S(90), h * 0.62 + S(70))
            end
        else
            Sablier(w / 2, h * 0.62, S(14), C.accent)
            draw.SimpleText("Préparation de ton dossier…", "LP_P_Sous", w / 2, h * 0.62 + S(30), C.texteDim, TEXT_ALIGN_CENTER)
        end
    end
end

---------------------------------------------------------------- vue : sélection
-- Échantillonnage temporaire, sans écriture sur disque pendant la transition.
local jalon
local function MesurerArrivee()
    local debut = SysTime()
    local dernier, etape = debut, "clic"
    local traces, pic, derniereImage = {}, 0, debut
    local id = "LP_Perso_MesureArrivee"
    local phases = { "PreRender", "PreDrawOpaqueRenderables", "PostDrawOpaqueRenderables",
        "PreDrawHUD", "PostDrawHUD", "PostRender" }
    jalon = function(nom, noter)
        local t = SysTime()
        local dt = t - dernier
        if #traces < 40 and (noter or dt >= 0.1) then
            traces[#traces + 1] = string.format("+%.0f ms | %s -> %s : %.0f ms", (t - debut) * 1000, etape, nom, dt * 1000)
        end
        dernier, etape = t, nom
    end
    for _, phase in ipairs(phases) do
        local nom = phase
        hook.Add(nom, id, function() jalon(nom) end)
    end
    hook.Add("Think", id, function()
        local t = SysTime()
        pic = math.max(pic, t - derniereImage)
        derniereImage = t
        jalon("Think")
        if t - debut < 15 then return end
        hook.Remove("Think", id)
        for _, nom in ipairs(phases) do hook.Remove(nom, id) end
        jalon = nil
        local bilan = string.format("[LP Perso] Pause client maximale : %.0f ms", pic * 1000)
        traces[#traces + 1] = bilan
        file.Write("lp_arrivee.txt", table.concat(traces, "\n"))
        if pic >= 0.25 then print(bilan .. " (data/lp_arrivee.txt)") end
    end)
end

local function Jouer(id)
    local E = LPPerso.Ecran
    if not IsValid(E) or E.attente then return end
    E:Attendre(true)
    E.persoChoisi, E.choixAVerifier, E.message = id, nil, nil
    MesurerArrivee()
    -- Le menu reste visible et la requête ne dépend pas du rendu de DrawOverlay.
    net.Start("LP_Perso_Choisir")
        net.WriteUInt(id, 32)
    net.SendToServer()
end

local function CartePerso(E, P, perso, x, y, w, h, verrouille)
    local d = LPPerso.Donnees
    local enCours = d.actif == perso.id
    local c = vgui.Create("DPanel", P)
    c:SetPos(x, y)
    c:SetSize(w, h)
    c.survol = 0
    c.Paint = function(self, cw, ch)
        self.survol = Lerp(FrameTime() * 10, self.survol, (self:IsHovered() or self:IsChildHovered()) and 1 or 0)
        local bord = enCours and C.accent or Color(255, 255, 255, 24 + 60 * self.survol)
        draw.RoundedBox(S(18), 0, 0, cw, ch, bord)
        draw.RoundedBox(S(18), 1, 1, cw - 2, ch - 2, C.verre)
        draw.RoundedBox(S(14), S(10), S(10), cw - S(20), S(210), C.photo)

        local ty = S(232)
        draw.SimpleText(perso.prenom, "LP_P_Prenom", S(20), ty, C.texteDim)
        draw.SimpleText(LPRP and LPRP.Majuscules and LPRP.Majuscules(perso.nom) or string.upper(perso.nom), "LP_P_Nom", S(20), ty + S(18), C.texte)
        local ne = perso.sexe == "F" and "Née le " or "Né le "
        draw.SimpleText(ne .. DateFr(perso.naissance) .. " · " .. Age(perso.naissance) .. " ans", "LP_P_Sous", S(20), ty + S(54), C.texteDim)
        draw.SimpleText("à " .. perso.lieu, "LP_P_Sous", S(20), ty + S(74), C.texteDim)
        local argent = enCours and IsValid(LocalPlayer()) and LocalPlayer().getDarkRPVar and LocalPlayer():getDarkRPVar("money") or perso.argent
        draw.SimpleText(LPCore.Argent(argent), "LP_P_Bouton", S(20), ty + S(100), C.accent)

        if enCours then
            draw.RoundedBox(S(10), S(20), S(20), S(78), S(22), C.accent)
            draw.SimpleText("EN JEU", "LP_P_Petit", S(59), S(31), C.sombre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        if verrouille then
            draw.RoundedBox(S(18), 0, 0, cw, ch, Color(11, 20, 40, 170))
            draw.SimpleText("Emplacement VIP", "LP_P_Bouton", cw / 2, S(120), C.accent, TEXT_ALIGN_CENTER)
        end
    end

    local photo = Photo(c, perso.modele, perso.skin, perso.bodygroups)
    photo:SetPos(S(10), S(10))
    photo:SetSize(w - S(20), S(210))
    E.modeles[#E.modeles + 1] = photo

    local b = Bouton(c, enCours and "En cours" or "Jouer", "plein", function() Jouer(perso.id) end)
    b:SetSize(w - S(40), S(42))
    b:SetPos(S(20), h - S(62))
    if enCours or verrouille then b:SetEnabled(false) end

    if not enCours then
        local sup = Bouton(P, "Supprimer", "lien", function() E:Afficher("suppression", perso) end)
        sup:SetSize(w, S(28))
        sup:SetPos(x, y + h + S(10))
    end
    return c
end

local function CarteVide(E, P, x, y, w, h, verrouille)
    local c = vgui.Create("DButton", P)
    c:SetText("")
    c:SetPos(x, y)
    c:SetSize(w, h)
    c.survol = 0
    c.Paint = function(self, cw, ch)
        self.survol = Lerp(FrameTime() * 10, self.survol, (not verrouille and self:IsHovered()) and 1 or 0)
        local s = self.survol
        draw.RoundedBox(S(18), 0, 0, cw, ch, Color(255, 255, 255, 18 + 40 * s))
        draw.RoundedBox(S(18), 1, 1, cw - 2, ch - 2, Color(19, 30, 54, 220 + 30 * s))
        local cx, cy = cw / 2, ch * 0.42
        if verrouille then
            draw.SimpleText("Emplacement VIP", "LP_P_Bouton", cx, cy, C.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Disponible avec le VIP", "LP_P_Sous", cx, cy + S(26), C.texteDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            local r = S(28) + S(3) * s
            draw.RoundedBox(r, cx - r, cy - r, r * 2, r * 2, Color(C.accent.r, C.accent.g, C.accent.b, 40 + 80 * s))
            surface.SetDrawColor(C.texte)
            surface.DrawRect(cx - S(10), cy - 1, S(20), 2)
            surface.DrawRect(cx - 1, cy - S(10), 2, S(20))
            draw.SimpleText("Nouveau personnage", "LP_P_Bouton", cx, cy + S(52), C.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    c.DoClick = function()
        if verrouille or E.attente then return end
        Son()
        E:Afficher("creation")
    end
    return c
end

Vues.selection = function(E, P)
    local d = LPPerso.Donnees
    local parEmplacement = {}
    for _, p in ipairs(d.liste) do parEmplacement[p.emplacement] = p end

    EnTete(P, E.mode == "intro" and "Choisis ton personnage" or "Changer de personnage",
        d.vip and "Emplacements VIP débloqués" or (cfg.Emplacements .. " emplacements · " .. cfg.EmplacementsVIP .. " avec le VIP"))

    local n = cfg.EmplacementsVIP
    local w, h, ecart = S(270), S(420), S(24)
    local total = n * w + (n - 1) * ecart
    local x0, y = ScrW() / 2 - total / 2, ScrH() / 2 - h / 2 + S(40)
    for i = 1, n do
        local x = x0 + (i - 1) * (w + ecart)
        local perso = parEmplacement[i]
        local verrouille = i > d.max and not perso     -- 11/12 : personnage existant toujours jouable, seule la création est VIP
        local carte = perso and CartePerso(E, P, perso, x, y, w, h, verrouille) or CarteVide(E, P, x, y, w, h, verrouille)
        -- apparition décalée des cartes
        local depart = math.max(RealTime(), E.ouvert + E.delaiContenu) + i * 0.07
        carte:SetPos(x, y + S(30))
        carte.Think = function(self)
            local t = Sortie((RealTime() - depart) / 0.5)
            self:SetPos(x, y + S(30) * (1 - t))
        end
    end

    -- pied de page
    if E.mode == "jeu" then
        local fermer = Bouton(P, "Fermer", "contour", function() E:Remove() end)
        fermer:SetSize(S(160), S(44))
        fermer:SetPos(ScrW() / 2 - S(80), ScrH() - S(110))
        local info = vgui.Create("DPanel", P)
        info:SetSize(ScrW(), S(24))
        info:SetPos(0, ScrH() - S(150))
    info:SetMouseInputEnabled(false)
        info.Paint = function(_, iw)
            local reste = math.max(0, d.delai - (RealTime() - d.recu))
            local texte = reste > 0 and ("Changement possible dans " .. math.ceil(reste / 60) .. " min")
                or "Changer de personnage te fait réapparaître en Citoyen."
            draw.SimpleText(texte, "LP_P_Sous", iw / 2, 0, C.texteDim, TEXT_ALIGN_CENTER)
        end
    else
        local quitter = Bouton(P, "Quitter le serveur", "lien", function() RunConsoleCommand("disconnect") end)
        quitter:SetSize(S(200), S(30))
        quitter:SetPos(S(36), ScrH() - S(110))
    end
end

---------------------------------------------------------------- vue : création
Vues.creation = function(E, P)
    local d = LPPerso.Donnees
    local W, H = ScrW(), ScrH()
    local etat = { sexe = "H", index = 1, style = 1, skin = 0, groupes = {} }
    -- plage d'index du style choisi (cfg.Styles, construit dans sh_config.lua)
    local function Plage()
        local st = cfg.Styles and cfg.Styles[etat.sexe] and cfg.Styles[etat.sexe][etat.style]
        if st then return st.debut, st.fin, st.nom end
        return 1, #cfg.Modeles[etat.sexe], nil
    end

    -- Aperçu 3D du modèle (glisser pour tourner)
    local apercu = vgui.Create("DModelPanel", P)
    apercu:SetSize(W * 0.42, H - S(340))
    apercu:SetPos(W * 0.08, S(170))
    apercu:SetFOV(30)
    -- recul suffisant pour voir le modèle en entier (tête et pieds), même les grands modèles
    apercu:SetCamPos(Vector(165, 0, 44))
    apercu:SetLookAt(Vector(0, 0, 37))
    apercu:SetAmbientLight(Color(70, 70, 85))
    apercu:SetDirectionalLight(BOX_FRONT, Color(255, 238, 215))
    apercu:SetDirectionalLight(BOX_TOP, Color(140, 150, 180))
    apercu:SetDirectionalLight(BOX_LEFT, Color(60, 70, 100))
    apercu:SetCursor("sizewe")
    apercu.lacet = 25
    apercu.LayoutEntity = function(self, ent)
        if self.glisse then
            local mx = gui.MouseX()
            self.lacet = self.lacet + (mx - (self.dernierX or mx)) * 0.6
            self.dernierX = mx
        else
            self.lacet = self.lacet + FrameTime() * 10
        end
        ent:SetAngles(Angle(0, self.lacet, 0))
        self:RunAnimation()
    end
    apercu.OnMousePressed = function(self, code)
        if code == MOUSE_LEFT then self.glisse = true self.dernierX = gui.MouseX() self:MouseCapture(true) end
    end
    apercu.OnMouseReleased = function(self)
        self.glisse = false
        self:MouseCapture(false)
    end
    local paintApercu = apercu.Paint
    apercu.Paint = function(self, w, h)
        -- halo au sol
        local a = self:GetAlpha() / 255
        for i = 3, 1, -1 do
            local rw, rh = S(150) * i * 0.6, S(26) * i * 0.6
            draw.RoundedBox(rh / 2, w / 2 - rw / 2, h - S(70) - rh / 2, rw, rh, Color(C.accent.r, C.accent.g, C.accent.b, 14 * a))
        end
        paintApercu(self, w, h)
    end
    E.modeles[#E.modeles + 1] = apercu

    local function AppliquerModele()
        local liste = cfg.Modeles[etat.sexe]
        local debut, fin = Plage()
        etat.index = math.Clamp(etat.index, debut, fin)
        apercu:SetModel(liste[etat.index])
        etat.skin, etat.groupes = 0, {}
        if IsValid(etat.editeur) then etat.editeur:Reconstruire(false) end
        local ent = apercu:GetEntity()
        if IsValid(ent) then
            -- pose d'attente : séquence standard des playermodels, sinon l'activité d'attente
            local seq = ent:LookupSequence("idle_all_01")
            if not seq or seq < 0 then seq = ent:SelectWeightedSequence(ACT_HL2MP_IDLE) end
            if seq and seq >= 0 then ent:ResetSequence(seq) end
        end
    end
    AppliquerModele()

    -- Flèches et compteur sous l'aperçu
    local bas = apercu.y + apercu:GetTall() + S(10)
    local cx = apercu.x + apercu:GetWide() / 2
    local function Fleche(texte, dx, sens)
        local b = vgui.Create("DButton", P)
        b:SetText("")
        b:SetSize(S(52), S(52))
        b:SetPos(cx + dx - S(26), bas)
        b.survol = 0
        b.Paint = function(self, w, h)
            self.survol = Lerp(FrameTime() * 12, self.survol, self:IsHovered() and 1 or 0)
            draw.RoundedBox(h / 2, 0, 0, w, h, Color(255, 255, 255, 18 + 40 * self.survol))
            draw.SimpleText(texte, "LP_P_Fleche", w / 2, h / 2 - S(3), C.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            Son("garrysmod/ui_hover.wav")
            local debut, fin = Plage()
            local n = fin - debut + 1
            etat.index = debut + (etat.index - debut + sens) % n
            AppliquerModele()
        end
    end
    Fleche("<", -S(110), -1)
    Fleche(">", S(110), 1)
    local compteur = vgui.Create("DPanel", P)
    compteur:SetSize(S(160), S(52))
    compteur:SetPos(cx - S(80), bas)
    compteur:SetMouseInputEnabled(false)
    compteur.Paint = function(_, w, h)
        local debut, fin = Plage()
        draw.SimpleText("Apparence " .. (etat.index - debut + 1) .. " / " .. (fin - debut + 1), "LP_P_Sous", w / 2, h / 2, C.texteDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- Styles (puces sous les flèches) : reconstruits quand le sexe change
    local puces = {}
    local function ConstruireStyles()
        for _, b in ipairs(puces) do if IsValid(b) then b:Remove() end end
        puces = {}
        local styles = cfg.Styles and cfg.Styles[etat.sexe] or {}
        if #styles < 2 then return end
        surface.SetFont("LP_P_Petit")
        local largeurs, total = {}, 0
        for i, st in ipairs(styles) do
            largeurs[i] = surface.GetTextSize(st.nom) + S(32)
            total = total + largeurs[i] + (i > 1 and S(8) or 0)
        end
        local x = cx - total / 2
        for i, st in ipairs(styles) do
            local b = vgui.Create("DButton", P)
            b:SetText("")
            b:SetSize(largeurs[i], S(34))
            b:SetPos(x, bas + S(62))
            b.Paint = function(self, w, h)
                local choisi = etat.style == i
                draw.RoundedBox(h / 2, 0, 0, w, h, choisi and C.accent or Color(255, 255, 255, self:IsHovered() and 30 or 12))
                draw.SimpleText(st.nom, "LP_P_Petit", w / 2, h / 2, choisi and C.sombre or C.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                if etat.style == i then return end
                Son("garrysmod/ui_hover.wav")
                etat.style = i
                etat.index = st.debut
                AppliquerModele()
            end
            puces[#puces + 1] = b
            x = x + largeurs[i] + S(8)
        end
    end
    ConstruireStyles()

    -- Formulaire
    local fw, fh = S(500), (LPTenues and LPTenues.Editeur) and S(740) or S(680)
    local F = vgui.Create("DPanel", P)
    F:SetSize(fw, fh)
    F:SetPos(W * 0.56, H / 2 - fh / 2 + S(30))
    local erreur
    local m = S(36)
    local y = S(34)

    local resume = ""
    F.Paint = function(_, w, h)
        draw.RoundedBox(S(22), 0, 0, w, h, C.contour)
        draw.RoundedBox(S(22), 1, 1, w - 2, h - 2, C.verre)
        draw.SimpleText("Nouveau personnage", "LP_P_Titre", m, S(28), C.texte)
        draw.SimpleText("Ton identité est définitive : choisis-la avec soin.", "LP_P_Sous", m, S(70), C.texteDim)
        for _, l in ipairs(F.libelles) do
            draw.SimpleText(l[1], "LP_P_Petit", m, l[2], C.accent)
        end
        if resume ~= "" then draw.SimpleText(resume, "LP_P_Texte", m, h - S(124), C.texte) end
        if erreur then draw.SimpleText(erreur, "LP_P_Sous", m, h - S(98), C.danger) end
    end
    F.libelles = {}
    local function Libelle(texte, ly)
        local maj = LPRP and LPRP.Majuscules and LPRP.Majuscules(texte) or string.upper(texte)
        F.libelles[#F.libelles + 1] = { maj, ly }
    end

    -- Sexe
    y = S(112)
    Libelle("Sexe", y)
    local boutonsSexe = {}
    for i, s in ipairs({ { "H", "Homme" }, { "F", "Femme" } }) do
        local b = vgui.Create("DButton", F)
        b:SetText("")
        b:SetSize((fw - m * 2 - S(10)) / 2, S(42))
        b:SetPos(m + (i - 1) * ((fw - m * 2 - S(10)) / 2 + S(10)), y + S(20))
        b.Paint = function(self, w, h)
            local choisi = etat.sexe == s[1]
            draw.RoundedBox(h / 2, 0, 0, w, h, choisi and C.accent or Color(255, 255, 255, self:IsHovered() and 30 or 12))
            draw.SimpleText(s[2], "LP_P_Bouton", w / 2, h / 2, choisi and C.sombre or C.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            if etat.sexe == s[1] then return end
            Son()
            etat.sexe, etat.index, etat.style = s[1], 1, 1
            AppliquerModele()
            ConstruireStyles()
        end
        boutonsSexe[i] = b
    end

    -- Champs
    local hc = S(48)
    y = y + S(84)
    Libelle("Prénom", y)
    local prenom = Champ(F, "ex. Lucas", cfg.PrenomMax)
    prenom:SetPos(m, y + S(20)) prenom:SetSize(fw - m * 2, hc)

    y = y + S(84)
    Libelle("Nom", y)
    local nom = Champ(F, "ex. Martin", cfg.NomMax)
    nom:SetPos(m, y + S(20)) nom:SetSize(fw - m * 2, hc)

    y = y + S(84)
    Libelle("Date de naissance", y)
    local jour = Champ(F, "JJ", 2, true)
    local mois = Champ(F, "MM", 2, true)
    local annee = Champ(F, "AAAA", 4, true)
    local lj = S(80)
    jour:SetPos(m, y + S(20)) jour:SetSize(lj, hc)
    mois:SetPos(m + lj + S(10), y + S(20)) mois:SetSize(lj, hc)
    annee:SetPos(m + (lj + S(10)) * 2, y + S(20)) annee:SetSize(S(110), hc)

    y = y + S(84)
    Libelle("Lieu de naissance", y)
    local lieu = Champ(F, "ex. Lyon", cfg.LieuMax)
    lieu:SetPos(m, y + S(20)) lieu:SetSize(fw - m * 2, hc)

    -- Ordre de tabulation et passage automatique dans la date
    local ordre = { prenom.e, nom.e, jour.e, mois.e, annee.e, lieu.e }
    for i, e in ipairs(ordre) do
        e.OnEnter = function() if ordre[i + 1] then ordre[i + 1]:RequestFocus() end end
        local base = e.OnKeyCodeTyped
        e.OnKeyCodeTyped = function(self, code)
            if code == KEY_TAB then
                local suivant = ordre[i + 1] or ordre[1]
                suivant:RequestFocus()
                return true
            end
            return base(self, code)
        end
    end
    jour.e.OnValueChange = function(_, v) if #v == 2 then mois.e:RequestFocus() end end
    mois.e.OnValueChange = function(_, v) if #v == 2 then annee.e:RequestFocus() end end
    annee.e.OnValueChange = function(_, v) if #v == 4 then lieu.e:RequestFocus() end end

    -- Tenue (lp_tenues) : bouton qui ouvre un panneau par-dessus le formulaire
    if LPTenues and LPTenues.Editeur then
        y = y + S(84)
        Libelle("Tenue", y)
        local bt = Bouton(F, "Personnaliser la tenue", "contour", function()
            if IsValid(etat.panneauTenue) then etat.panneauTenue:SetVisible(true) etat.panneauTenue:MoveToFront() end
        end)
        bt:SetPos(m, y + S(20)) bt:SetSize(fw - m * 2, hc)
        local pt = vgui.Create("DPanel", P)
        pt:SetSize(fw, fh)
        pt:SetPos(F:GetPos())
        pt:SetVisible(false)
        pt.Paint = function(_, w, h)
            draw.RoundedBox(S(22), 0, 0, w, h, C.contour)
            draw.RoundedBox(S(22), 1, 1, w - 2, h - 2, C.verreClair)
            draw.SimpleText("Tenue", "LP_P_Titre", m, S(28), C.texte)
            draw.SimpleText("Choisis chaque élément ; l'aperçu se met à jour.", "LP_P_Sous", m, S(70), C.texteDim)
        end
        etat.panneauTenue = pt
        etat.editeur = LPTenues.Editeur(pt, {
            entite = function() return apercu:GetEntity() end,
            skin = etat.skin, groupes = etat.groupes, S = S,
            style = { police = "LP_P_Prenom", policePetite = "LP_P_Sous", texte = C.texte, texteDim = C.texteDim,
                carte = C.champ, carteSurvol = Color(255, 255, 255, 22), accent = C.accent, accentTexte = C.sombre },
            surChange = function(sk, g) etat.skin, etat.groupes = sk, g end,
        })
        etat.editeur:SetPos(m, S(110))
        etat.editeur:SetSize(fw - m * 2 + S(8), fh - S(110) - S(100))
        local fini = Bouton(pt, "Terminé", "plein", function() pt:SetVisible(false) end)
        fini:SetSize(fw - m * 2, S(48))
        fini:SetPos(m, fh - S(80))
        etat.editeur:Reconstruire(false)
    end

    local function Donnees()
        return {
            prenom = prenom.e:GetValue(), nom = nom.e:GetValue(), lieu = lieu.e:GetValue(),
            sexe = etat.sexe, modele = etat.index,
            jour = tonumber(jour.e:GetValue()) or 0, mois = tonumber(mois.e:GetValue()) or 0, annee = tonumber(annee.e:GetValue()) or 0,
        }
    end

    -- Vérification en direct (le serveur refera tout)
    F.Think = function()
        local t = Donnees()
        local p, _ = LPPerso.Normaliser(t.prenom, "prenom")
        local n, _ = LPPerso.Normaliser(t.nom, "nom")
        local l, _ = LPPerso.Normaliser(t.lieu, "lieu")
        local dateOk = #annee.e:GetValue() == 4 and LPPerso.ValiderDate(t.jour, t.mois, t.annee)
        prenom.erreur = t.prenom ~= "" and not p and not prenom.e:HasFocus()
        nom.erreur = t.nom ~= "" and not n and not nom.e:HasFocus()
        lieu.erreur = t.lieu ~= "" and not l and not lieu.e:HasFocus()
        annee.erreur = #annee.e:GetValue() == 4 and not dateOk
        if p and n then
            resume = p .. " " .. (LPRP and LPRP.Majuscules and LPRP.Majuscules(n) or string.upper(n))
            if dateOk then resume = resume .. " · " .. Age(dateOk) .. " ans" end
            if l then resume = resume .. " · " .. l end
        else
            resume = ""
        end
    end

    local valider = Bouton(F, "Créer mon personnage", "plein", function()
        local id, err = LPPerso.ValiderIdentite(Donnees())
        if not id then erreur = err return end
        erreur = nil
        local t = Donnees()
        E:Attendre(true)
        net.Start("LP_Perso_Creer")
            net.WriteString(t.prenom)
            net.WriteString(t.nom)
            net.WriteBool(t.sexe == "F")
            net.WriteUInt(math.Clamp(t.jour, 0, 31), 5)
            net.WriteUInt(math.Clamp(t.mois, 0, 15), 4)
            net.WriteUInt(math.Clamp(t.annee, 0, 4095), 12)
            net.WriteString(t.lieu)
            net.WriteUInt(t.modele, 10)
            net.WriteUInt(math.Clamp(etat.skin or 0, 0, 63), 6)
            net.WriteString(LPTenues and LPTenues.Encoder and LPTenues.Encoder(etat.groupes) or "")
        net.SendToServer()
    end)
    valider:SetSize(fw - m * 2, S(48))
    valider:SetPos(m, fh - S(80))
    E.erreurCreation = function(texte) erreur = texte end

    -- Retour à la sélection (s'il y a déjà des personnages, ou en jeu)
    if #d.liste > 0 or E.mode == "jeu" then
        local retour = Bouton(P, "Retour", "lien", function() E:Afficher("selection") end)
        retour:SetSize(S(140), S(30))
        retour:SetPos(S(36), ScrH() - S(110))
    end

    prenom.e:RequestFocus()
end

---------------------------------------------------------------- vue : suppression
Vues.suppression = function(E, P, perso)
    local nomComplet = perso.prenom .. " " .. perso.nom
    local bw, bh = S(560), S(330)
    local B = vgui.Create("DPanel", P)
    B:SetSize(bw, bh)
    B:SetPos(ScrW() / 2 - bw / 2, ScrH() / 2 - bh / 2)
    local m = S(36)
    local erreur
    B.Paint = function(_, w, h)
        draw.RoundedBox(S(22), 0, 0, w, h, Color(C.danger.r, C.danger.g, C.danger.b, 120))
        draw.RoundedBox(S(22), 1, 1, w - 2, h - 2, C.verreClair)
        draw.SimpleText("Supprimer " .. nomComplet .. " ?", "LP_P_Titre", m, S(28), C.texte)
        draw.SimpleText("Son nom et son emplacement seront libérés, avec son argent.", "LP_P_Sous", m, S(76), C.texteDim)
        draw.SimpleText("Tape « " .. nomComplet .. " » pour confirmer.", "LP_P_Sous", m, S(98), C.texteDim)
        if erreur then draw.SimpleText(erreur, "LP_P_Sous", m, S(196), C.danger) end
    end
    local saisie = Champ(B, nomComplet, 40)
    saisie:SetPos(m, S(130))
    saisie:SetSize(bw - m * 2, S(48))
    saisie.e:RequestFocus()

    local annuler = Bouton(B, "Annuler", "contour", function() E:Afficher("selection") end)
    annuler:SetSize((bw - m * 2 - S(12)) / 2, S(46))
    annuler:SetPos(m, bh - S(82))
    local supprimer = Bouton(B, "Supprimer", "danger", function()
        E:Attendre(true)
        net.Start("LP_Perso_Supprimer")
            net.WriteUInt(perso.id, 32)
            net.WriteString(saisie.e:GetValue())
        net.SendToServer()
    end)
    supprimer:SetSize((bw - m * 2 - S(12)) / 2, S(46))
    supprimer:SetPos(m + (bw - m * 2 - S(12)) / 2 + S(12), bh - S(82))
    B.Think = function() supprimer:SetEnabled(saisie.e:GetValue() ~= "") end
    E.erreurSuppression = function(texte) erreur = texte end
end

---------------------------------------------------------------- arrivée en jeu
local function Arrivee(perso)
    local E = LPPerso.Ecran
    local intro = IsValid(E) and E.mode == "intro"
    if IsValid(E) then E:Remove() end
    LPPerso.ArreterIntro()
    LPPerso.EffetArrivee()
    if jalon then jalon("menu fermé", true) end
    LPPerso.Fondu(0, 0, nil, 0)
    if perso then
        local nom = perso.prenom .. " " .. perso.nom
        if intro then
            LPPerso.Titre(cfg.Bienvenue, nom, 4)
        else
            LPPerso.Titre(nom, "Nouveau personnage", 3)
        end
    end
end

---------------------------------------------------------------- réseau
net.Receive("LP_Perso_Liste", function()
    local d = { liste = {}, recu = RealTime() }
    d.max = net.ReadUInt(3)
    d.vip = net.ReadBool()
    d.actif = net.ReadUInt(32)
    d.delai = net.ReadUInt(16)
    for _ = 1, net.ReadUInt(3) do
        local p = {}
        p.id = net.ReadUInt(32)
        p.emplacement = net.ReadUInt(3)
        p.prenom = net.ReadString()
        p.nom = net.ReadString()
        p.sexe = net.ReadString()
        p.naissance = net.ReadString()
        p.lieu = net.ReadString()
        p.modele = net.ReadString()
        p.skin = net.ReadUInt(8)
        p.bodygroups = net.ReadString()
        p.argent = net.ReadDouble()
        p.joue_le = net.ReadUInt(32)
        d.liste[#d.liste + 1] = p
    end
    LPPerso.Donnees = d
    if jalon then jalon("liste reçue", true) end

    local E = LPPerso.Ecran
    if IsValid(E) then
        -- On ne coupe pas le joueur en pleine saisie ou pendant un choix
        if E.attente then return end
        if E.choixAVerifier then
            local choix = E.choixAVerifier
            E.choixAVerifier = nil
            if d.actif == choix then return Arrivee(Personnage(choix)) end
        end
        if E.vue == "chargement" then
            E:Afficher(#d.liste == 0 and "creation" or "selection")
        elseif E.vue == "selection" then
            E:Afficher("selection")
        end
    elseif d.actif == 0 then
        LPPerso.Ouvrir("intro")
    end
end)

net.Receive("LP_Perso_Resultat", function()
    local action = net.ReadUInt(3)
    local ok = net.ReadBool()
    local message = net.ReadString()
    local id = net.ReadUInt(32)
    local E = LPPerso.Ecran

    if action == 2 then -- choisir
        if jalon then jalon(ok and "choix confirmé" or "choix refusé", true) end
        if ok then
            if IsValid(E) or LPPerso.Intro.actif then Arrivee(Personnage(id)) end
            return
        end
        if IsValid(E) then E:Attendre(false) E:Erreur(message) end
        return
    end
    if not IsValid(E) then
        if message ~= "" then notification.AddLegacy(message, ok and NOTIFY_GENERIC or NOTIFY_ERROR, 5) end
        return
    end
    E:Attendre(false)

    if action == 1 then -- créer
        if ok then
            if (LPPerso.Donnees and LPPerso.Donnees.actif or 0) == 0 then
                Jouer(id) -- première arrivée : on entre directement en ville
            else
                E:Afficher("selection")
                E:Erreur("Personnage créé.", true)
            end
        elseif E.erreurCreation and E.vue == "creation" then
            E.erreurCreation(message)
        else
            E:Erreur(message)
        end
    elseif action == 3 then -- supprimer
        if ok then
            E:Afficher("selection")
            E:Erreur("Personnage supprimé.", true)
        elseif E.erreurSuppression and E.vue == "suppression" then
            E.erreurSuppression(message)
        else
            E:Erreur(message)
        end
    else
        if E.vue == "creation" and E.erreurCreation then E.erreurCreation(message) else E:Erreur(message) end
    end
end)

---------------------------------------------------------------- ouverture
local function Pret()
    net.Start("LP_Perso_Pret")
    net.SendToServer()
end

hook.Add("InitPostEntity", "LP_Perso_Intro", function()
    LPPerso.Ouvrir("intro")
    Pret()

    -- Entrée « Changer de personnage » dans le menu C du HUD premium
    local cm = PremiumHUD and PremiumHUD.Config and PremiumHUD.Config.CMenu
    if cm and cm.Items then
        local present = false
        for _, it in ipairs(cm.Items) do if it.command == "lp_personnages" then present = true end end
        if not present then
            table.insert(cm.Items, 3, { label = "Changer de personnage", icon = "user", color = { 198, 163, 94 }, action = "command", command = "lp_personnages" })
        end
    end
end)

-- Entrée « Changer de personnage » dans le menu C de lp_hud (avant « Changer de vêtements »)
hook.Add("LPHud_MenuC", "LP_Perso_MenuC", function(items)
    local item = { label = "Changer de personnage", icone = "users", fn = function()
        if LPHud and LPHud.MenuC and LPHud.MenuC.Fermer then LPHud.MenuC.Fermer() end
        RunConsoleCommand("lp_personnages")
    end }
    local pos = #items + 1
    for i, it in ipairs(items) do if it.label == "Changer de vêtements" then pos = i break end end
    table.insert(items, pos, item)
end)

-- Rechargement du fichier en cours de partie
if IsValid(LocalPlayer()) then Pret() end

concommand.Add("lp_personnages", function()
    local d = LPPerso.Donnees
    if not d or d.actif == 0 then return end -- l'écran d'arrivée est déjà là
    if IsValid(LPPerso.Ecran) then return end
    LPPerso.Ouvrir("jeu")
end)

-- Échap ferme l'écran de changement de personnage au lieu d'ouvrir le menu du jeu
hook.Add("OnPauseMenuShow", "LP_Perso_Menu", function()
    local E = LPPerso.Ecran
    if IsValid(E) and E.mode == "jeu" then
        if E.vue == "selection" then E:Remove() else E:Afficher("selection") end
        return false
    end
end)

-- Diagnostic : animations des modèles de la liste, testées sur ce PC (modèles clients)
-- Console du jeu : lp_perso_test_anim  →  garrysmod/data/lp_test_animations_client.txt
concommand.Add("lp_perso_test_anim", function()
    local REQUISES = { "idle_all_01", "walk_all", "run_all_01", "cidle_all" }
    local temoins = { "models/player/Group01/male_01.mdl", "models/player/Group01/female_01.mdl" }
    local lignes = { "Test client des animations : " .. os.date("%d/%m/%Y %H:%M"), "" }
    local total, casses = 0, 0
    local function tester(m)
        -- util.IsValidModel n'est pas fiable côté client (faux tant que le modèle n'est pas chargé) :
        -- on charge directement le modèle ; un modèle absent devient models/error.mdl
        local ent = ClientsideModel(m, RENDERGROUP_OTHER)
        if not IsValid(ent) then return false, "impossible de charger" end
        if string.lower(ent:GetModel() or "") ~= string.lower(m) or #(ent:GetSequenceList() or {}) == 0 then
            ent:Remove()
            return false, "INTROUVABLE ou vide (non téléchargé ?)"
        end
        local manque = {}
        for _, s in ipairs(REQUISES) do if (ent:LookupSequence(s) or -1) < 0 then manque[#manque + 1] = s end end
        local n = #(ent:GetSequenceList() or {})
        ent:Remove()
        if #manque > 0 then return false, n .. " séquences ; manque : " .. table.concat(manque, ", ") end
        return true, n .. " séquences"
    end
    local moi = LocalPlayer()
    if IsValid(moi) then
        local seq = moi:GetSequence()
        lignes[#lignes + 1] = "==== Mon personnage : " .. tostring(moi:GetModel())
        lignes[#lignes + 1] = "   séquence jouée : " .. tostring(moi:GetSequenceName(seq)) .. " (" .. tostring(seq) .. ")"
        lignes[#lignes + 1] = "   séquences du modèle : " .. #(moi:GetSequenceList() or {})
        lignes[#lignes + 1] = ""
    end
    lignes[#lignes + 1] = "==== Témoins (modèles HL2, doivent être OK)"
    for _, m in ipairs(temoins) do
        local ok, info = tester(m)
        lignes[#lignes + 1] = "   " .. (ok and "OK     " or "CASSÉ  ") .. m .. "  (" .. info .. ")"
    end
    lignes[#lignes + 1] = ""
    for _, sexe in ipairs({ "H", "F" }) do
        for _, st in ipairs(cfg.ModelesParStyle and cfg.ModelesParStyle[sexe] or {}) do
            local ok, ko = 0, {}
            for _, m in ipairs(st.modeles) do
                total = total + 1
                local bon, info = tester(m)
                if bon then ok = ok + 1 else ko[#ko + 1] = "   CASSÉ  " .. m .. "  (" .. info .. ")" end
            end
            casses = casses + #ko
            lignes[#lignes + 1] = string.format("==== %s / %s : %d OK, %d problème(s)", sexe, st.nom, ok, #ko)
            for _, l in ipairs(ko) do lignes[#lignes + 1] = l end
            lignes[#lignes + 1] = ""
        end
    end
    file.Write("lp_test_animations_client.txt", table.concat(lignes, "\n"))
    print(string.format("[lp_personnages] %d modèles testés, %d problème(s) → garrysmod/data/lp_test_animations_client.txt", total, casses))
end)

-- Diagnostic : pose du joueur local (os manipulés, paramètres de pose, hooks d'animation)
-- Console du jeu : lp_perso_diag_pose  →  garrysmod/data/lp_diag_pose.txt
concommand.Add("lp_perso_diag_pose", function()
    local p = LocalPlayer()
    if not IsValid(p) then return end
    local l = { "Diagnostic de pose : " .. os.date("%d/%m/%Y %H:%M"), "" }
    local w = p:GetActiveWeapon()
    l[#l + 1] = "Modèle : " .. tostring(p:GetModel())
    l[#l + 1] = "Arme : " .. (IsValid(w) and (w:GetClass() .. " (holdtype " .. tostring(w.GetHoldType and w:GetHoldType() or "?") .. ")") or "aucune")
    l[#l + 1] = "Séquence : " .. tostring(p:GetSequenceName(p:GetSequence())) .. " · activité " .. tostring(p:GetSequenceActivityName(p:GetSequence()))
    l[#l + 1] = "Angles des yeux : " .. tostring(p:EyeAngles()) .. " · angles du corps : " .. tostring(p:GetAngles())
    l[#l + 1] = "Échelle du modèle : " .. tostring(p:GetModelScale()) .. " · en véhicule : " .. tostring(p:InVehicle())
    l[#l + 1] = ""
    l[#l + 1] = "==== Os manipulés (valeurs non nulles)"
    local n = 0
    for i = 0, p:GetBoneCount() - 1 do
        local a, pos, s = p:GetManipulateBoneAngles(i), p:GetManipulateBonePosition(i), p:GetManipulateBoneScale(i)
        if a ~= Angle(0, 0, 0) or pos ~= Vector(0, 0, 0) or s ~= Vector(1, 1, 1) then
            l[#l + 1] = string.format("   %s : angles %s · position %s · échelle %s", p:GetBoneName(i), tostring(a), tostring(pos), tostring(s))
            n = n + 1
        end
    end
    if n == 0 then l[#l + 1] = "   aucun" end
    l[#l + 1] = ""
    l[#l + 1] = "==== Paramètres de pose"
    for i = 0, p:GetNumPoseParameters() - 1 do
        local nom = p:GetPoseParameterName(i)
        local mn, mx = p:GetPoseParameterRange(i)
        l[#l + 1] = string.format("   %s = %.2f  (plage %s à %s)", nom, p:GetPoseParameter(nom) * ((mx or 1) - (mn or 0)) + (mn or 0), tostring(mn), tostring(mx))
    end
    l[#l + 1] = ""
    l[#l + 1] = "==== Hooks d'animation installés (nom → fichier)"
    for _, ev in ipairs({ "CalcMainActivity", "TranslateActivity", "UpdateAnimation", "DoAnimationEvent", "PrePlayerDraw",
        "PostPlayerDraw", "CalcView", "ShouldDrawLocalPlayer", "PlayerTick", "Move", "SetupMove", "CreateMove", "BuildBonePositions" }) do
        for nom, fn in pairs(hook.GetTable()[ev] or {}) do
            local info = debug.getinfo(fn, "S")
            l[#l + 1] = string.format("   %s · %s → %s:%s", ev, tostring(nom), info and info.short_src or "?", info and info.linedefined or "?")
        end
    end
    if p.BuildBonePositions then l[#l + 1] = "   BuildBonePositions défini sur le joueur" end
    local cb = p.GetCallbacks and p:GetCallbacks("BuildBonePositions") or {}
    for id in pairs(cb) do l[#l + 1] = "   callback BuildBonePositions n°" .. tostring(id) end
    file.Write("lp_diag_pose.txt", table.concat(l, "\n"))
    print("[lp_personnages] diagnostic écrit dans garrysmod/data/lp_diag_pose.txt")
end)

