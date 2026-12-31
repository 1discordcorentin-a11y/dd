-- oink.industries
-- lua source: addons/lp_reconnexion/lua/lp_reconnexion/cl_affichage.lua
-- Écran Liberty Paris. La fenêtre gère uniquement la souris.
local marine, nuit = Color(11,20,40), Color(4,11,26)
local orFin, ivoire = Color(198,163,94), Color(243,239,227)
local doux, trait = Color(155,164,185), Color(34,48,77)
local halo, repere = Color(53,92,155,6), Color(86,105,137)
local fenetre, toit = Color(220,177,106,82), Color(15,30,54)
local marque = Material("lp_hud/texte.png", "smooth mips")
local tour = Material("lp_hud/embleme.png", "smooth mips")
local echelle
local function px(n) return math.floor(n * echelle + 0.5) end
local function police(n, taille, poids)
    local fontes = LPHud and LPHud.Config and LPHud.Config.Polices
    surface.CreateFont("LPRC." .. n, {
        font = fontes and fontes[poids] or "Roboto",
        size = px(taille), weight = poids, extended = true, antialias = true
    })
end

local function rect(x,y,w,h,c)
    surface.SetDrawColor(c)
    surface.DrawRect(x,y,w,h)
end
local function texte(str, font, x,y,c,align)
    draw.SimpleText(str, "LPRC." .. font, x,y,c,align or TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
end
local function image(mat,x,y,w,h)
    surface.SetMaterial(mat)
    surface.SetDrawColor(255,255,255,255)
    surface.DrawTexturedRect(x,y,w,h)
end

-- Repères fixes du cadran, calculés une seule fois.
local points = {}
for i=0,119 do
    local angle = math.pi*i/60
    points[i] = {math.sin(angle),-math.cos(angle)}
end

-- Animation en temps réel, indépendante du réseau et de la fréquence d'images.
local function progression(dt,duree)
    local u = math.Clamp(dt/duree,0,1)
    return u*u*(3-2*u)
end

local function decor(w,h,cx,cy,t,avance,dt)
    local ouverture = progression(dt,0.55)
    rect(0,0,w,h,marine)
    for i=16,1,-1 do
        local r = px(272+i*19)
        draw.RoundedBox(r,cx-r,cy-r,r*2,r*2,halo)
    end
    for i=1,80 do
        local x,y = (i*7919%997)*w/997,(i*211%401)*h/401
        local a = 72+48*math.sin(t*0.8+i)
        surface.SetDrawColor(224,195,142,math.floor(a))
        surface.DrawRect(math.floor(x),math.floor(y),2,2)
    end
    for _,r in ipairs({222,266}) do
        surface.DrawCircle(cx,cy,px(r),55,75,105,255)
    end
    for i=0,math.floor(120*progression(dt-0.04,0.64))-1 do
        local p = points[i]
        local d = i%5==0 and 230 or 240
        surface.SetDrawColor(i<avance*120 and orFin or repere)
        surface.DrawLine(cx+px(d*p[1]),cy+px(d*p[2]),cx+px(248*p[1]),cy+px(248*p[2]))
    end
    local a = avance*math.pi*2
    local x,y = cx+px(266*math.sin(a)), cy-px(266*math.cos(a))
    draw.RoundedBox(px(12),x-px(12),y-px(12),px(24),px(24),Color(198,163,94,38))
    draw.RoundedBox(px(5),x-px(5),y-px(5),px(10),px(10),orFin)
    if tour:IsError() then
        texte("LP","Titre",cx,cy,ivoire,TEXT_ALIGN_CENTER)
    else
        local zoom = 0.9+0.1*ouverture
        image(tour,cx-px(97*zoom),cy-px(159*zoom),px(194*zoom),px(328*zoom))
    end

    -- Toits, cheminées et fenêtres au premier plan.
    local sol = h-px(104)
    for rang=1,2 do
        local largeur = px(56+rang*19)
        local c = rang==1 and toit or nuit
        for i=0,math.ceil(w/largeur) do
            local gauche = i*largeur
            local haut = sol-px(12+(i*37+rang*13)%49+(2-rang)*38)
            rect(gauche,haut,largeur,sol-haut,c)
            rect(gauche+px(5),haut-px(9),largeur-px(10),px(10),c)
            rect(gauche+px(12),haut-px(19),px(6),px(11),c)
            for k=1,4 do
                if (i*3+k*7+rang)%5<2 then
                    rect(gauche+math.floor(k*largeur/5),haut+px(6),px(4),px(7),fenetre)
                end
            end
        end
    end
    rect(0,sol,w,h-sol,nuit)
end

local function adapter()
    local w,h = ScrW(),ScrH()
    local s = math.min(w/1440,h/900)
    if s ~= echelle then
        echelle = s
        police("Petit",16,700)
        police("Titre",76,800)
        police("Corps",22,500)
        police("Temps",55,800)
        police("Action",19,700)
    end
    return w,h
end

local vert = Color(124,218,175)
local function dessiner(etat,t,dt,sortie)
    local w,h = adapter()
    local reste = math.max(0,math.ceil(etat.fin-t))
    local temps = string.format("%02d:%02d", math.floor(reste/60), reste%60)
    if etat.preavis or etat.annule then
        local x,y = math.floor(w/2)-px(300),px(24)
        draw.RoundedBox(px(14),x,y,px(600),px(58),marine)
        texte(etat.preavis and "Redémarrage du serveur" or "Connexion perdue · Reconnexion annulée","Action",x+px(22),y+px(29),ivoire)
        texte(etat.preavis and temps or "LIBERTY PARIS","Petit",x+px(578),y+px(29),orFin,TEXT_ALIGN_RIGHT)
        return
    end

    local avance = math.Clamp((t-etat.debut)/math.max(0.01,etat.fin-etat.debut),0,1)
    if sortie then avance = avance + (1-avance)*progression(sortie,0.36) end
    local x,y = math.floor(w*0.085),math.floor(h*0.47)-px(33)
    local droite = w-x
    decor(w,h,math.floor(w*0.735),y+px(33),t,avance,dt)
    local haut = px(67)
    if marque:IsError() then
        texte("LIBERTY PARIS","Action",x,haut,ivoire)
    else
        image(marque,x,haut-px(13),px(220),px(26))
    end
    rect(x,px(117),math.floor((droite-x)*progression(dt,0.56)),1,trait)
    local statut = etat.final and "REDÉMARRAGE PLANIFIÉ" or "CONNEXION PERDUE"
    if etat.arretPanel then statut = "ARRÊT DU SERVEUR" end
    if etat.test then statut = "SIMULATION" end
    if sortie then statut = "EN LIGNE" end
    texte(statut,"Petit",droite,haut,orFin,TEXT_ALIGN_RIGHT)
    if sortie then
        local confirmation = progression(sortie,0.18)
        local dy = px(16*(1-confirmation))
        rect(x,y-px(205),px(52),px(3),orFin)
        if etat.reboot and confirmation < 1 then
            texte("Le serveur","Titre",x,y-px(136),Color(243,239,227,math.floor(255*(1-confirmation))))
        end
        texte("Connexion","Titre",x,y-px(136),etat.reboot and Color(243,239,227,math.floor(255*confirmation)) or ivoire)
        if confirmation < 1 then
            texte(etat.reboot and "redémarre" or "interrompue","Titre",x,y-px(56)-px(22*confirmation),
                Color(198,163,94,math.floor(255*(1-confirmation))))
        end
        texte("rétablie","Titre",x,y-px(56)+dy,Color(124,218,175,math.floor(255*confirmation)))
        rect(x,y+px(203),px(520),px(4),trait)
        rect(x,y+px(203),px(520*avance),px(4),vert)
        return
    end
    local reboot = etat.final or etat.reboot
    local manuel = etat.bloque or (etat.tentative and t-etat.tentative>3)
    rect(x,y-px(205),px(52*progression(dt,0.38)),px(3),orFin)
    local levee = px(21*(1-progression(dt,0.43)))
    local suite = px(21*(1-progression(dt-0.05,0.43)))
    texte(reboot and "Le serveur" or "Connexion","Titre",x,y-px(136)+levee,ivoire)
    texte(etat.arretPanel and "s’arrête" or reboot and "redémarre" or "interrompue","Titre",x,y-px(56)+suite,orFin)
    local ligne1, ligne2 = "Le serveur ne répond plus.", "Si la connexion revient, ta partie reprend aussitôt."
    if etat.final then
        ligne1 = "Tu vas être déconnecté dans quelques secondes."
        ligne2 = "Pour revenir, tape « retry » dans la console après 1 min 30."
        if etat.arretPanel then ligne2 = "Tu pourras revenir dès que le serveur sera en ligne." end
        if etat.test then ligne1 = "Aperçu du décompte avant la déconnexion." end
    elseif etat.reboot then
        ligne1 = "Un redémarrage était prévu à cette heure."
    end
    local decalage = px(13*(1-progression(dt-0.09,0.4)))
    texte(ligne1,"Corps",x,y+px(28)+decalage,doux)
    texte(ligne2,"Corps",x,y+px(61)+decalage,doux)
    local label = etat.final and "Avant la déconnexion" or "Avant la reconnexion"
    if etat.test then label = "Fin de la simulation" end
    if etat.tentative then
        texte(etat.bloque and "Tape « retry » dans la console pour te reconnecter." or manuel and "Tu peux relancer la tentative." or "Reconnexion en cours…","Action",x,y+px(153),ivoire)
    else
        texte(temps,"Temps",x,y+px(150),ivoire)
        texte(label,"Action",x+px(188),y+px(155),doux)
    end
    local largeur = 520*progression(dt-0.08,0.42)
    rect(x,y+px(203),px(largeur),px(4),trait)
    rect(x,y+px(203),px(largeur*avance),px(4),orFin)
    local bas = h-px(52)
    if not etat.test and etat.final then
        local motif = etat.motif or ""
        if motif == "" then motif = "Liberty Paris RôlePlay" end
        surface.SetFont("LPRC.Action")
        if surface.GetTextSize(motif)>w*0.62 then motif = "Redémarrage du serveur" end
        texte(motif,"Action",x,bas,doux)
    end
    texte("PARIS  /  FRANCE","Petit",droite,bas,orFin,TEXT_ALIGN_RIGHT)
end

local function ouvrir(tenter,annuler)
    local f = vgui.Create("EditablePanel")
    f:SetPos(0,0)
    f:MakePopup()
    f:SetKeyboardInputEnabled(false)
    f.Paint = function(self)
        if self.etat then dessiner(self.etat,SysTime(),self.dt or 0,self.sortie) end
    end

    local function bouton(nom,action,principal)
        local b = vgui.Create("DButton",f)
        b:SetText("")
        b:SetCursor("hand")
        b.nom = nom
        b.DoClick = function()
            if IsValid(f) and not f.sortie and f:IsVisible() and f.etat then action(f.etat) end
        end
        b.Paint = function(self,w,h)
            local survol = self:IsHovered() and self:IsEnabled()
            local fond = principal and (survol and ivoire or orFin) or (survol and trait or marine)
            local couleur = principal and marine or ivoire
            draw.RoundedBox(px(11),0,0,w,h,survol and orFin or trait)
            draw.RoundedBox(px(10),1,1,w-2,h-2,fond)
            local y = math.floor(h/2) + (self:IsDown() and 1 or 0)
            if principal then
                texte(self.nom,"Action",w/2,y,couleur,TEXT_ALIGN_CENTER)
            else
                texte(self.nom,"Action",px(16),y,couleur)
                local x,r = w-px(17),px(9)
                surface.SetDrawColor(orFin)
                surface.DrawLine(x-r,y+px(4),x,y-px(5))
                surface.DrawLine(x-r,y-px(5),x,y-px(5))
                surface.DrawLine(x,y-px(5),x,y+px(4))
            end
        end
        return b
    end
    local retry = bouton("Se reconnecter",tenter,true)
    local liens = LPHud and LPHud.Config and LPHud.Config.F4 or {}
    local function lien(nom,url)
        return bouton(nom,function() gui.OpenURL(url) end)
    end
    local site = lien("Site web","https://libertyparis-rp.fr/")
    local boutique = lien("Boutique",liens.BoutiqueURL or "https://boutique.libertyparis-rp.fr/")
    local discord = lien("Discord",liens.DiscordURL or "https://discord.gg/84r3jhpkEY")
    local stop = vgui.Create("DButton",f)
    stop:SetText("")
    stop:SetCursor("hand")
    stop.DoClick = function() if f.etat and not f.sortie then annuler(f.etat) end end
    stop.Paint = function(self,w,h)
        local c = self:IsHovered() and orFin or doux
        draw.RoundedBox(px(7),0,h/2-px(16),px(110),px(32),trait)
        texte(LPHud and LPHud.NomAnnuler or "F6","Petit",px(55),h/2,ivoire,TEXT_ALIGN_CENTER)
        texte(f.etat.test and "Fermer la simulation" or "Annuler la reconnexion automatique","Action",px(125),h/2,c)
    end
    -- Rendre les commandes au joueur avant la première image du fondu.
    function f:sortir(dt)
        if not self.sortie then
            self.alphaInitial = self:GetAlpha()
            self:MouseCapture(false)
            self:SetMouseInputEnabled(false)
            self:SetKeyboardInputEnabled(false)
            for _,b in ipairs({retry,site,boutique,discord,stop}) do
                b:MouseCapture(false)
                b:SetMouseInputEnabled(false)
                b:SetEnabled(false)
                b:SetVisible(false)
            end
        end
        self.sortie = dt
        local alpha = math.floor(self.alphaInitial*(1-progression(dt,0.52)))
        self:SetAlpha(alpha)
        return alpha > 0
    end
    function f:disposer()
        local w,h = adapter()
        local etat = self.etat
        -- Commencer à la première image visible, même si la console était ouverte.
        if self:IsVisible() and (not self.dt or self.dt < 0.7) then
            local t = SysTime()
            self.apparition = self.apparition or t
            self.dt = t - self.apparition
            self:SetAlpha(math.max(1,math.floor(255*progression(self.dt,0.38))))
            -- Les zones cliquables restent en place pendant le fondu.
            for i,b in ipairs({retry,site,boutique,discord}) do
                b:SetAlpha(math.floor(255*(0.35+0.65*progression(self.dt-i*0.04,0.36))))
            end
        end
        local attente = etat.tentative and SysTime()-etat.tentative < 3 or false
        if self.largeur == w and self.hauteur == h and self.final == etat.final
            and self.attente == attente and self.test == etat.test and self.bloque == etat.bloque then return end
        self.largeur,self.hauteur,self.final,self.attente,self.test,self.bloque = w,h,etat.final,attente,etat.test,etat.bloque
        self:SetSize(w,h)
        local x,y = math.floor(w*0.085),math.floor(h*0.47)+px(203)
        local function placer(b,l)
            b:SetPos(x,y)
            b:SetSize(px(l),px(52))
            x = x+px(l+10)
        end
        retry:SetVisible(not etat.final)
        if not etat.final then
            retry.nom = etat.bloque and "Console requise" or attente and "En cours…" or "Se reconnecter"
            retry:SetEnabled(not attente and not etat.bloque)
            placer(retry,188)
        end
        placer(site,133)
        placer(boutique,141)
        placer(discord,128)
        stop:SetVisible(etat.test or not etat.final)
        stop:SetPos(math.floor(w*0.085),h-px(76))
        stop:SetSize(px(490),px(48))
    end
    return f
end

-- La confirmation se dessine au-dessus du jeu, sans panneau interactif.
local dureeRetour = 2.6
local function reprise(dt)
    if dt < 0.24 or dt >= dureeRetour then return end
    local w = adapter()
    local entree = progression(dt-0.24,0.36)
    local sortie = progression(dt-2.16,0.44)
    local a = entree*(1-sortie)
    local function teinte(r,g,b,alpha)
        return Color(r,g,b,math.floor(alpha*a))
    end
    local x = math.floor(w/2)-px(163)
    local y = px(31-28*(1-entree)-42*sortie)
    local r = px(16)
    draw.RoundedBox(r,x,y+px(5),px(326),px(66),teinte(1,6,16,85))
    draw.RoundedBox(r,x,y,px(326),px(66),teinte(68,94,117,255))
    draw.RoundedBox(r-1,x+1,y+1,px(326)-2,px(66)-2,teinte(9,20,40,255))
    local cx,cy = x+px(38),y+px(33)
    local halo = progression(dt-0.46,0.68)
    local rayon = px(17+halo*13)
    draw.RoundedBox(rayon,cx-rayon,cy-rayon,rayon*2,rayon*2,teinte(124,218,175,65*(1-halo)))
    local couleur = teinte(124,218,175,255)
    surface.DrawCircle(cx,cy,px(16),124,218,175,math.floor(255*a))
    surface.SetDrawColor(couleur)
    -- Tracer les deux segments de la coche dans le sens du geste.
    local function segment(x1,y1,x2,y2,fraction)
        if fraction <= 0 then return end
        for i=0,math.max(1,px(2)-1) do
            surface.DrawLine(cx+px(x1),cy+px(y1)+i,
                cx+px(x1+(x2-x1)*fraction),cy+px(y1+(y2-y1)*fraction)+i)
        end
    end
    segment(-8,-1,-2,5,progression(dt-0.43,0.12))
    segment(-2,5,8,-6,progression(dt-0.55,0.19))
    texte("Connexion rétablie","Action",x+px(68),cy,teinte(245,241,231,255))
    -- Les trois barres du signal s'allument successivement.
    for i=1,3 do
        local hauteur = px((3+4*i)*progression(dt-0.48-i*0.09,0.21))
        if hauteur > 0 then
            rect(x+px(273+i*7),cy+px(8)-hauteur,px(4),hauteur,teinte(225,189,119,255))
        end
    end
end

return {ouvrir=ouvrir, dessiner=dessiner, reprise=reprise, dureeRetour=dureeRetour}

