-- oink.industries
-- lua source: addons/lp_tuto/lua/lp_tuto/cl_tuto.lua
local T = LPTuto
local S, ligne = T.S, T.Ligne
local canal = "LPTuto.Etape"
local panneau, phase, debut, prenom, attente, choix, voixAvant, musique
local rejouer, afficher, passer, boutonsF4
local reperes = {}
local dejaVu = 0
local confirmerAffichage = false
local function fermer()
    if IsValid(panneau) then panneau:Remove() end
    panneau = nil
end
local function etiquette(x,y,w,h)
    local k = 0.5+0.5*math.sin(RealTime()*4)
    local pad=math.max(2,S(4))
    -- Coins visibles sur fond clair comme sur fond sombre, sans masquer le libellé.
    for _,sens in ipairs({-1,1}) do
        for _,vertical in ipairs({-1,1}) do
            local x0=x+(sens<0 and -pad or w+pad)
            local y0=y+(vertical<0 and -pad or h+pad)
            local a=math.min(S(16),math.floor(w/3))
            local b=math.min(S(13),math.floor(h/3))
            local ep=math.max(2,S(3))
            for contour=1,0,-1 do
                if contour==1 then surface.SetDrawColor(7,15,27,210)
                else surface.SetDrawColor(198,163,94,205+50*k) end
                surface.DrawRect(x0-(sens>0 and a or 0)-contour,y0-(vertical>0 and ep or 0)-contour,a+2*contour,ep+2*contour)
                surface.DrawRect(x0-(sens>0 and ep or 0)-contour,y0-(vertical>0 and b or 0)-contour,ep+2*contour,b+2*contour)
            end
        end
    end
end
local function surligner(b)
    if not IsValid(b) then return end
    local x,y = b:LocalToScreen(0,0)
    etiquette(x,y,b:GetWide(),b:GetTall())
end
local function confirmerRendu()
    if confirmerAffichage and not rejouer and T.etape then
        confirmerAffichage = false
        net.Start(canal)
        net.WriteUInt(0,4)
        net.SendToServer()
    end
end
local function sousEtape(n)
    if attente then return end
    phase, debut = n, RealTime()
    surface.PlaySound("buttons/lightswitch2.wav")
    afficher()
end

-- Le contenu donne sa hauteur à chaque panneau. Les blocs utilisent des pixels
-- mis à l'échelle, y compris pour le retour à la ligne et les zones cliquables.
local nuit,tuile,trait = Color(11,20,40,253),Color(19,30,54),Color(34,48,77)
local orFin,blanc,gris = {198,163,94},{243,239,227},{155,164,185}
local jade,menthe = {102,229,187},Color(105,231,188)
local orLogo,survol = Color(198,163,94),Color(243,239,227)
local encre = {11,20,40}
local chapitres = {
    {"pin","LIBERTY PARIS"},{"job","MÉTIERS"},{"hand","INTERACTIONS"},
    {"mic","VOIX"},{"chat","TÉLÉPHONE"},{"info","AIDE"},
    {"eye","INTERFACE"},{"star","LIBERTY PARIS"}
}
local function centre(txt,n,x,y,c)
    draw.SimpleText(txt,"LPTuto"..n,x,y,c or T.texte,1,1)
end
local function icone(nom,x,y,n,c)
    LPHud.Icone(nom,x,y,S(n),c or blanc)
end
local function mesurer(t,n)
    surface.SetFont("LPTuto"..n)
    return surface.GetTextSize(t)
end
local function decouper(t,n,l)
    local lignes,partie = {},""
    for mot in t:gmatch("[^ ]+") do
        local suite = partie=="" and mot or partie.." "..mot
        if partie~="" and mesurer(suite,n)>l then
            lignes[#lignes+1],partie=partie,mot
        else partie=suite end
    end
    lignes[#lignes+1]=partie
    return lignes
end
local function clic(parent,x,y,w,h,fn,paint)
    local b=vgui.Create("DButton",parent)
    b:SetText("")
    b:SetPos(x,y)
    b:SetSize(w,h)
    b.Paint=paint
    b.DoClick=function()
        if not attente and IsValid(parent) then fn() end
    end
    return b
end

local function boutonsPassage(parent,x,y,w)
    local h, marge = S(34), S(8)
    local demi = math.floor((w-marge)/2)
    local function bouton(label,position,largeur,tout)
        local b = clic(parent,position,y,largeur,h,function() passer(tout) end,function(self,bw,bh)
            draw.RoundedBox(S(9),0,0,bw,bh,self:IsHovered() and trait or tuile)
            centre(attente and "Un instant…" or label,15,bw/2,bh/2,T.texte)
        end)
        b:SetZPos(100)
        return b
    end
    if T.etape < 8 then
        bouton("Passer cette étape",x,demi,false)
        return bouton("Passer le tutoriel",x+demi+marge,w-demi-marge,true)
    end
    return bouton("Passer le tutoriel",x,w,true)
end

local function vue(largeur)
    fermer()
    local p=vgui.Create("EditablePanel")
    panneau=p
    local n=T.etape
    local chapitre=chapitres[n]
    local w,pad=S(largeur or 512),S(26)
    local l=w-2*pad
    local blocs={}
    local v={p=p,w=w,l=l,pad=pad,y=S(64)}
    function v:largeurMini(contenu)
        w=math.max(w,contenu+2*pad)
        l=w-2*pad
        self.w,self.l=w,l
    end
    function v:bloc(h,paint,espace)
        local y=self.y+S(espace or 0)
        blocs[#blocs+1]={y,paint}
        self.y=y+h
        return y
    end
    function v:texte(t,taille,c,espace)
        local lignes=decouper(t,taille,l)
        local pas=S(taille+6)
        self:bloc(#lignes*pas,function(y)
            for i,txt in ipairs(lignes) do
                ligne(txt,taille,pad,y+(i-0.5)*pas,c or T.texte,l)
            end
        end,espace)
    end
    function v:titre(t) self:texte(t,30,T.texte,2) end
    function v:detail(t) self:texte(t,19,T.doux,7) end
    function v:note(t,ok)
        local lignes=decouper(t,17,l-S(34))
        self:bloc(#lignes*S(22),function(y)
            icone(ok and "check" or "info",pad+S(9),y+S(11),17,ok and jade or gris)
            for i,txt in ipairs(lignes) do
                ligne(txt,17,pad+S(29),y+S(11)+(i-1)*S(22),ok and menthe or T.doux)
            end
        end,15)
    end
    function v:action(label,fn,secondaire)
        local h=S(48)
        local y=self:bloc(h,nil,secondaire and 9 or 22)
        return clic(p,pad,y,l,h,fn,function(b,bw,bh)
            local teinte=secondaire and (b:IsHovered() and trait or tuile) or (b:IsHovered() and survol or orLogo)
            draw.RoundedBox(S(11),0,0,bw,bh,teinte)
            centre(attente and "Un instant…" or label,17,bw/2,bh/2,secondaire and T.texte or nuit)
            if not attente then icone("arrow",bw-S(24),bh/2,17,secondaire and blanc or encre) end
        end)
    end
    function v:lien(label,fn)
        local h=S(35)
        local y=self:bloc(h,nil,10)
        clic(p,pad,y,l,h,fn,function(b,bw,bh)
            centre(label,17,bw/2,bh/2,b:IsHovered() and T.orClair or T.doux)
        end)
    end
    function v:liste(items)
        local rh=S(46)
        self:bloc(rh*#items,function(y)
            draw.RoundedBox(S(12),pad,y,l,rh*#items,tuile)
            for i,it in ipairs(items) do
                local cy=y+(i-0.5)*rh
                if i>1 then draw.RoundedBox(0,pad+S(15),cy-rh/2,l-S(30),1,trait) end
                icone(it[1],pad+S(24),cy,17,orFin)
                ligne(it[2],17,pad+S(44),cy,T.texte,S(148))
                ligne(it[3],19,pad+S(200),cy,T.doux,l-S(210))
            end
        end,17)
    end
    function v:touche(touche,geste,texte,code)
        local largeurTouche=math.min(S(168),math.max(S(58),mesurer(touche,22)+S(26)))
        local tx=pad+largeurTouche+S(34)
        local phrases=decouper(texte,19,w-pad-tx-S(9))
        local h=S(64)+#phrases*S(22)
        self:bloc(h,function(y)
            draw.RoundedBox(S(13),pad,y,l,h,tuile)
            local x=pad+S(16)
            local haut=y+h/2-S(23)
            local appui=code and code>0 and input.IsKeyDown(code) and S(3) or 0
            draw.RoundedBox(S(10),x,haut+S(4),largeurTouche,S(44),Color(158,111,53))
            draw.RoundedBox(S(10),x,haut+appui,largeurTouche,S(44),T.orClair)
            centre(touche,22,x+largeurTouche/2,haut+appui+S(22),nuit)
            ligne(geste,15,tx,y+S(26),T.orClair)
            for i,txt in ipairs(phrases) do ligne(txt,19,tx,y+S(30+i*22),T.texte) end
        end,16)
    end
    function v:montrer(gauche)
        boutonsPassage(p,pad,self:bloc(S(34),nil,14),l)
        local h=self.y+S(24)
        p:SetSize(w,h)
        p:SetPos(math.floor(gauche or (ScrW()-w)/2),math.floor((ScrH()-h)/2))
        p:MakePopup()
        p:SetKeyboardInputEnabled(false)
        p:SetAlpha(0)
        p:AlphaTo(255,0.14)
        p.Paint=function()
            draw.RoundedBox(S(20),0,0,w,h,nuit)
            icone(chapitre[1],pad+S(9),S(32),17,orFin)
            ligne(chapitre[2],15,pad+S(27),S(32),T.orClair)
            local fin=w-pad
            local x=fin-S(112)
            draw.SimpleText(n.." / 8","LPTuto15",x-S(14),S(32),T.doux,2,1)
            for i=0,7 do
                draw.RoundedBox(S(2),x+S(i*14),S(30),S(11),S(4),i<n and T.orClair or trait)
            end
            draw.RoundedBox(0,pad,S(55),l,1,trait)
            for _,bloc in ipairs(blocs) do if bloc[2] then bloc[2](bloc[1]) end end
            confirmerRendu()
        end
        return p
    end
    return v
end

-- Les touches sont des consignes clavier, les boutons portent un libellé et une flèche.
local function aFaire(titre,touche,texte,aide,code,maintenir)
    local v=vue(472)
    v:titre(titre)
    v:touche(touche,maintenir and "MAINTIENS" or "APPUIE UNE FOIS",texte,code)
    if RealTime()-debut>=6 then v:note(aide) end
    local p=v:montrer()
    if RealTime()-debut<6 then
        p.Think=function()
            if panneau==p and phase==0 and RealTime()-debut>=6 then
                p.Think=nil
                afficher()
            end
        end
    end
end

local function rencontre(g)
    local v=vue(536)
    local bas,ouvert,erreur=false,false,false
    local portrait
    local actions=LPHud.Actions
    local menu=actions.CreerMenu(v.p,"Personne",{actions.liste.carte},nil,function()
        if not ouvert then return end
        ouvert=false
        surface.PlaySound("garrysmod/ui_click.wav")
        sousEtape(1)
    end)
    v:largeurMini(S(178)+menu:GetWide())
    v:titre("Présente-toi à Camille")
    menu:SetVisible(false)
    local hauteur=math.max(S(198),S(88)+menu:GetTall())
    local y=v:bloc(hauteur,function(y)
        local x=v.pad
        local dessus=portrait:IsHovered()
        draw.RoundedBox(S(15),x,y,S(156),S(198),dessus and Color(43,69,105) or tuile)
        centre("Camille",17,x+S(78),y+S(178),dessus and T.orClair or T.texte)
        local tx=x+S(178)
        if ouvert then
            ligne("2 / 2",15,tx,y+S(4),T.orClair)
            ligne("Relâche "..g.." sur la carte",19,tx,y+S(25))
            ligne("ou clique dessus.",19,tx,y+S(48))
        else
            ligne("1 / 2",15,tx,y+S(18),T.orClair)
            ligne("Place ta souris sur Camille.",19,tx,y+S(54))
            ligne("Maintiens ensuite "..g..".",19,tx,y+S(81))
            local msg=erreur and "Réessaie sur Camille." or (dessus and "Maintiens "..g.." maintenant" or "Vise son portrait")
            draw.RoundedBox(S(10),tx,y+S(117),S(304),S(52),tuile)
            centre(msg,17,tx+S(152),y+S(143),T.orClair)
        end
    end,15)
    portrait=vgui.Create("DModelPanel",v.p)
    portrait:SetPos(v.pad,y)
    portrait:SetSize(S(156),S(159))
    portrait:SetMouseInputEnabled(true)
    portrait:SetModel("models/Humans/Group01/Female_02.mdl")
    portrait:SetCamPos(Vector(45,0,60))
    portrait:SetLookAt(Vector(0,0,59))
    portrait:SetFOV(33)
    portrait.LayoutEntity=function(self,ent)
        ent:SetAngles(Angle(0,0,0))
        self:RunAnimation()
    end
    menu:SetPos(v.pad+S(178),y+S(80))
    local p=v:montrer()
    p.Think=function()
        local appui=input.IsKeyDown(LPHud.Config.Actions.Touche)
        if appui and not bas then
            ouvert=portrait:IsHovered()
            erreur=not ouvert
            if ouvert then
                menu:SetVisible(true)
                surface.PlaySound("garrysmod/ui_hover.wav")
            end
        end
        if not appui and bas and ouvert then
            if menu:ValiderSurvol() then return end
            menu:SetVisible(false)
            ouvert,erreur=false,true
        end
        bas=appui
    end
end

-- Les écrans d'exercice sont locaux : aucune opération réelle sur le téléphone.
local function application(e,i,ui)
    local U,F,C=ui.U,ui.F,ui.C
    local w,h=e:GetWide(),e:GetTall()
    local nom=({"GPS","Contacts","Messages"})[i]
    local function texte(txt,font,y,c)
        ui.TexteV(txt,font,w/2,U(y),c or C.Blanc,255,1)
    end
    local function option(y,txt,suite,secondaire)
        clic(e,U(24),U(y),w-U(48),U(58),function() sousEtape(suite) end,function(self,l,haut)
            ui.Boite(0,0,l,haut,U(17),secondaire and (self:IsHovered() and {38,55,83} or {34,48,77}) or (self:IsHovered() and blanc or orFin))
            ui.TexteV(txt,F.Nom,l/2,haut/2,secondaire and blanc or encre,255,1)
        end)
    end
    e.Paint=function(self)
        LPHud.Masque(0,0,w,h,U(54))
        ui.Boite(0,0,w,h,0,encre)
        ui.DessinerStatut(w)
        ui.Boite(w/2-U(60),U(11),U(120),U(34),U(17),C.Noir)
        texte(nom,F.Titre,106)
        texte("EXERCICE",F.PetitG,151,{198,163,94})
        if i==1 then
            ui.IconeApp(w/2-U(36),U(230),U(72),ui.Ecrans.APPS.gps,255)
            texte("Où veux-tu aller ?",F.Moyen,350)
        else
            ui.Avatar(w/2,U(262),U(94),"Camille","0600000000")
            texte("Camille",F.Montant,343)
            if i==2 then
                texte("Nouveau contact",F.Texte,385,C.Gris)
            else
                ui.Boite(U(22),U(414),U(296),U(57),U(18),{40,54,76})
                ui.TexteV("Tu as trouvé ton chemin ?",F.Texte,U(40),U(442),C.Texte)
            end
        end
        ui.Boite(w/2-U(67),h-U(12),U(134),U(5),U(3),C.Blanc,220)
    end
    e.PaintOver=function() LPHud.FinMasque() end
    if i==1 then
        option(415,"Restaurant   ·   180 m",2)
        option(488,"Dépôt de bus   ·   420 m",2,true)
    elseif i==2 then option(462,"Ajouter aux contacts",3)
    else option(514,"Envoyer « Oui, merci ! »",7) end
end

local function telephone()
    local ui=LPTel.UI
    local U=ui.U
    local detail=phase>3
    local i=detail and phase-3 or phase
    local cible=({"gps","contacts","messages"})[i]
    local titres={"Ouvre le GPS","Ouvre tes contacts","Ouvre tes messages",
        "Choisis une destination","Ajoute Camille","Réponds à Camille"}
    local descriptions={
        "Clique sur l’icône GPS entourée en doré.",
        "Clique sur Contacts en bas du téléphone.",
        "Clique sur Messages en bas du téléphone.",
        "Clique sur le lieu de ton choix pour essayer le guidage.",
        "Clique sur « Ajouter aux contacts » pour enregistrer son numéro.",
        "Choisis ta réponse pour envoyer ton premier SMS."
    }
    local v=vue(430)
    v:titre(titres[phase])
    v:detail(descriptions[phase])
    v:bloc(S(62),function(y)
        local d=v.l/3
        for j,label in ipairs({"GPS","Contacts","SMS"}) do
            local x=v.pad+(j-0.5)*d
            local cy=y+S(14)
            if j<3 then draw.RoundedBox(0,x+S(19),cy,d-S(38),S(2),j<i and Color(60,145,131) or trait) end
            draw.RoundedBox(S(14),x-S(14),cy-S(14),S(28),S(28),j==i and T.orClair or tuile)
            if j<i then icone("check",x,cy,16,jade)
            else centre(tostring(j),15,x,cy,j==i and nuit or T.doux) end
            centre(label,15,x,y+S(46),j==i and T.orClair or T.doux)
        end
    end,24)
    v:note(i==2 and not detail and "Ton numéro se lit sous les deux widgets." or "Exercice privé, sans envoi réel.")
    local depart=math.floor((ScrW()-v.w-S(42)-U(414))/2)
    local p=v:montrer(depart)
    local cadre = vgui.Create("EditablePanel")
    local marge, largeur, hauteur = U(26), U(414), U(868)
    cadre:SetSize(largeur+2*marge,hauteur+2*marge)
    local gauche = depart+v.w+S(42)
    cadre:SetPos(math.floor(gauche-marge),math.floor((ScrH()-cadre:GetTall())/2))
    cadre:MakePopup()
    cadre:SetKeyboardInputEnabled(false)
    p.OnRemove = function() if IsValid(cadre) then cadre:Remove() end end
    cadre.Paint = function() ui.DessinerCoque(marge,largeur,hauteur) end

    local e = vgui.Create("EditablePanel",cadre)
    e:SetPos(marge+U(12),marge+U(12))
    e:SetSize(U(390),U(844))
    e.t0 = RealTime()-1.5
    -- Le menu peut s'ouvrir avant la réception de LPTel.Etat.
    -- Ne jamais présenter le numéro d'un téléphone emprunté comme le sien.
    local function actualiserNumero()
        local tel = LPTel.Actuel()
        local numero = tel and tel.proprio and LPTel.Normaliser(tel.numero)
        if not numero then
            for _,autre in ipairs(LPTel.Etat and LPTel.Etat.tels or {}) do
                numero = autre.proprio and LPTel.Normaliser(autre.numero)
                if numero then break end
            end
        end
        e.entrainement = {proprio=true, numero=numero or "0600000000", exemple=not numero}

    end
    actualiserNumero()
    hook.Add("LPTel_Etat",e,actualiserNumero)
    if detail then
        application(e,i,ui)
        return
    end
    ui.Ecrans.accueil.Construire(e)
    e.OnMousePressed, e.OnMouseReleased = function() end, function() end
    local zone
    for _,z in ipairs(e.zones) do
        if z.ecran == cible and z.app then zone = z break end
    end
    if not zone then
        -- Une grille personnalisée peut masquer une application.
        sousEtape(i+3)
        return
    end
    local x,y,d = zone.x,zone.y,zone.w
    local b = vgui.Create("DButton",e)
    b:SetText("")
    b:SetPos(x-U(6),y-U(6))
    b:SetSize(d+U(12),d+U(12))
    b.Paint = function() end
    b.DoClick = function() sousEtape(i+3) end
    local orClair, nuit = {198,163,94}, {12,20,36}
    local accueil = e.PaintOver
    e.Paint = function(_,w,h)
        LPHud.Masque(0,0,w,h,U(54))
        ui.FondDessin(0,0,0,w,h,255)
    end
    e.PaintOver = function(self,w,h)
        accueil(self,w,h)
        ui.DessinerStatut(w)
        -- Îlot inerte pour ne pas afficher les appels ou notifications réels.
        ui.Boite(w/2-U(60),U(11),U(120),U(34),U(17),ui.C.Noir)
        ui.Boite(w/2-U(67),h-U(10),U(134),U(5),U(3),ui.C.Blanc,220)
        local intensite = b:IsHovered() and 1 or 0.5+0.5*math.sin(RealTime()*4)
        local r = d*0.235
        for i=8,3,-1 do
            local pad = U(i)
            local alpha = i==6 and 255 or (14+intensite*16)
            ui.Boite(x-pad,y-pad,d+pad*2,d+pad*2,r+pad,orClair,alpha)
        end
        local pad = U(3)
        ui.Boite(x-pad,y-pad,d+pad*2,d+pad*2,r+pad,nuit)
        ui.IconeApp(x,y,d,zone.app,255,true)
        if not zone.grille then
            local cx,cy = x+d/2, y-U(31)
            local l = ui.Larg(zone.app.nom,ui.F.Nom)+U(30)
            ui.Boite(cx-l/2,cy-U(16),l,U(32),U(16),nuit,242)
            ui.TexteV(zone.app.nom,ui.F.Nom,cx,cy,orClair,255,1)
        end
        LPHud.FinMasque()
    end
end

-- Petite vue de Paris dessinée avec les primitives du HUD et le logo du serveur.
local function panorama(v,fin)
    v:bloc(S(112),function(y)
        local x,w=v.pad,v.l
        draw.RoundedBox(S(13),x,y,w,S(112),Color(26,45,79))
        local tour=x+w-S(69)
        for i=4,1,-1 do
            local r=S(13+i*5)
            draw.RoundedBox(r,tour-r,y+S(39)-r,2*r,2*r,Color(255,199,112,13))
        end
        for i=1,14 do
            local xx=tour-S(120)+S((i*29+i*i)%175)
            local yy=y+S(9+(i*13+i*i*3)%46)
            draw.RoundedBox(1,xx,yy,2,2,Color(253,226,183,135))
        end
        for i=1,6 do
            local xx=tour-S(118)+S((i-1)*29)
            local haut=S(({22,33,18,24,35,26})[i])
            draw.RoundedBox(S(2),xx,y+S(101)-haut,S(27),haut,Color(14,29,53))
            for j=0,2 do
                draw.RoundedBox(0,xx+S(4+j*8),y+S(107)-haut,S(3),S(5),Color(255,213,147,135))
            end
        end
        if LPHud.F4.DessinerLogo then
            LPHud.F4.DessinerLogo(v.p,tour-S(27),y+S(10),S(91),255,RealTime()-debut,1,false)
        end
        ligne(fin and "TUTORIEL TERMINÉ" or "TES PREMIERS PAS",15,x+S(20),y+S(34),fin and menthe or T.orClair)
        ligne(fin and "Paris t’attend !" or "Bienvenue à Paris !",30,x+S(20),y+S(71),T.texte,w-S(212))
    end,6)
end

local infos={
    {"vie","Santé","heart","Si tu es blessé, ouvre Urgences sur ton téléphone et appelle les pompiers."},
    {"faim","Faim","hunger","Si ta jauge baisse, achète à manger ou va au restaurant."},
    {"soif","Soif","meteo","Cette jauge apparaît quand un barman travaille. Achète une boisson pour la remplir."},
    {"argent","Argent","wallet","Cette somme correspond à tes espèces. Pour voir ton compte, ouvre Banque sur ton téléphone."},
    {"metier","Métier","job","Tu vois ici ton métier actuel."},
    {"voix","Voix","mic","Les barres indiquent jusqu’où on t’entend."}
}
hook.Add("LPHud_Indicateur","LPTuto",function(id,x,y,w,h)
    reperes[id]={x,y,w,h,FrameNumber()}
end)
local function fin(metier)
    if attente then return end
    choix=metier
    passer()
end

local function conclusion()
    local v=vue()
    if phase==0 then
        panorama(v,true)
        v:detail("En ville, appuie sur "..T.TouchePostures().." pour choisir une posture. Retrouve tes touches dans le menu "..select(2,T.Touches()).." ou avec !raccourci.")
        v:action("Entrer dans Paris",function() fin() end)
        local demi=math.floor(v.l/2)
        local y=v:bloc(S(36),function(y)
            draw.RoundedBox(0,v.pad+demi,y+S(9),1,S(18),trait)
        end,10)
        for i,label in ipairs({"Découvrir les métiers","Mes raccourcis"}) do
            clic(v.p,v.pad+(i-1)*demi,y,demi,S(36),function()
                if i==2 and LPHud.OuvrirRaccourcis then
                    v.p:SetVisible(false)
                    LPHud.OuvrirRaccourcis(function()
                        if IsValid(v.p) then v.p:SetVisible(true) end
                    end)
                else sousEtape(i) end
            end,function(self,w,h)
                centre(label,17,w/2,h/2,self:IsHovered() and T.orClair or T.doux)
            end)
        end
    elseif phase==1 then
        v:titre("Quel métier t’intéresse ?")
        v:detail("Choisis une fiche à lire en arrivant en ville. Tu pourras ensuite postuler si tu veux.")
        for i,job in ipairs({{"Livreur","Livre les commandes de Liberty Eats.","bag"},
            {"Chauffeur de bus","Transporte des passagers en ville.","pin"}}) do
            local y=v:bloc(S(72),nil,i==1 and 18 or 9)
            clic(v.p,v.pad,y,v.l,S(72),function() fin(job[1]) end,function(b,w,h)
                draw.RoundedBox(S(12),0,0,w,h,b:IsHovered() and trait or tuile)
                icone(job[3],S(26),h/2,20,orFin)
                ligne(job[1],19,S(52),S(23))
                ligne(job[2],17,S(52),S(49),T.doux)
                icone("right",w-S(24),h/2,16)
            end)
        end
        v:lien("Retour",function() sousEtape(0) end)
    else
        local f,c,g,m,tel,micro=T.Touches()
        v:titre("Tes raccourcis")
        local liste={{f,"Choisir un métier"},{g,"Maintenir pour interagir"},{micro,"Maintenir pour parler"},
            {m,"Changer la portée de la voix"},{tel,"Ouvrir le téléphone"},
            {c,"Maintenir pour le menu rapide"},{string.upper(input.LookupBinding("+showscores") or "TAB"),"Voir les joueurs connectés"},
            {T.TouchePostures(),"Choisir une posture"},{"!tuto","Rejouer depuis le chat"}}
        v:bloc(S(44*#liste),function(y)
            for i,r in ipairs(liste) do
                local cy=y+S(22+44*(i-1))
                draw.RoundedBox(S(8),v.pad,cy-S(17),S(138),S(34),tuile)
                centre(r[1],17,v.pad+S(69),cy,T.orClair)
                ligne(r[2],19,v.pad+S(157),cy,T.texte)
            end
        end,12)
        v:lien("Retour",function() sousEtape(0) end)
    end
    v:montrer()
end

local function portee(v)
    local mode=LPVoix.Mode()
    local modes=LPVoix.Config.Modes
    v:bloc(S(74),function(y)
        local dx=(v.l+S(8))/3
        for i,nom in ipairs({"Chuchoter","Parler","Crier"}) do
            local x=v.pad+(i-1)*dx
            local cx=x+(dx-S(8))/2
            draw.RoundedBox(S(11),x,y,dx-S(8),S(74),i==mode and Color(25,70,69) or tuile)
            centre(nom,17,cx,y+S(21),i==mode and menthe or T.doux)
            centre(modes[i].metres.." m",22,cx,y+S(49))
        end
    end,16)
end

local function indicateur(f,m)
    dejaVu=math.max(dejaVu,phase+1)
    local v=vue(486)
    local item=infos[phase+1]
    v:bloc(S(46),function(y)
        for i,info in ipairs(infos) do
            local x=v.pad+(i-1)*(v.l-S(44))/(#infos-1)
            local actif=i==phase+1
            draw.RoundedBox(S(12),x,y,S(44),S(44),actif and T.orClair or tuile)
            icone(info[3],x+S(22),y+S(22),20,actif and {15,23,42} or gris)
        end
    end,7)
    v:texte(item[2],30,T.texte,15)
    local detail=item[4]
    if phase==4 then detail=detail.." Appuie sur "..f.." pour en changer." end
    if phase==5 then detail=detail.." Appuie sur "..m.." pour changer la portée." end
    v:detail(detail)
    local suivant=infos[phase+2]
    v:action(suivant and ("Suite  ·  "..suivant[2]) or "Terminer la visite",function()
        if suivant then sousEtape(phase+1) else passer() end
    end)
    for i=1,dejaVu do
        local x=v.pad+(i-1)*(v.l-S(44))/(#infos-1)
        clic(v.p,x,S(71),S(44),S(44),function() sousEtape(i-1) end,function() end)
    end
    v:montrer()
end

afficher=function()
    local f,c,g,m,tel,micro=T.Touches()
    local n=T.etape
    if n==8 then return conclusion() end
    if n==7 then return indicateur(f,m) end
    if n==2 and phase~=1 then
        return aFaire("Ouvre le menu principal",f,"Tu y trouveras les métiers.","Cherche "..f.." sur ton clavier.",input.GetKeyCode(f) or KEY_F4)
    elseif n==3 and phase==0 then return rencontre(g)
    elseif n==4 and phase==0 then
        return aFaire("Change la portée de ta voix",m,"Essaie sans parler au micro.","La portée change à chaque appui.",LPVoix.CodeTouche and LPVoix.CodeTouche() or KEY_M)
    elseif n==5 then
        if phase==0 then
            return aFaire("Sors ton téléphone",tel,"Ouvre l’écran d’accueil.","Utilise la même touche pour le ranger.",LPTel.CodeTouche())
        elseif phase<7 then return telephone() end
    elseif n==6 and phase==0 then
        return aFaire("Ouvre le guide",c,"Maintiens "..c.." et clique sur « Comment faire ? ».","Garde "..c.." enfoncée pendant le clic.",input.GetKeyCode(c) or KEY_C,true)
    end

    local v=vue()
    if n==1 then
        panorama(v,false)
        local salutation=prenom~="" and (prenom..", ici tu incarnes un personnage.") or "Ici, tu incarnes un personnage."
        v:texte(salutation,19,T.texte,16)
        v:detail("Parle et agis comme lui. Choisis ton métier, rencontre tes voisins et respecte les règles.")
        v:note("Environ 2 minutes pour apprendre les bases.")
        v:action("Commencer la visite",passer)
    elseif n==2 then
        v:titre("Ta première fiche métier")
        v:note("Tu as lu la fiche. Ton métier reste le même.",true)
        v:detail("Avant de postuler, vérifie si une formation est requise.")
        v:liste({{"box",f.."   ›   Entités","Matériel du métier"},
            {"file",f.."   ›   Règlement","Règles du serveur"}})
        v:action("Rencontrer Camille",passer)
    elseif n==3 then
        v:titre("« Enchantée ! »")
        v:note("Camille a vu ta carte d’identité.",true)
        v:detail("En ville, vise une personne, une porte ou un objet. Maintiens "..g.." et clique sur une action, ou relâche la touche dessus.")
        v:action("Régler la portée de ma voix",passer)
    elseif n==4 then
        v:titre("Qui peut t’entendre ?")
        portee(v)
        v:detail("Maintiens "..micro.." pour parler. Appuie sur "..m.." pour changer la portée.")
        v:note("La portée sera rétablie après cet exercice.")
        v:action("Découvrir le téléphone",passer)
    elseif n==5 then
        v:titre("Message d’essai envoyé")
        v:note("Aucun SMS réel n’a été envoyé.",true)
        v:liste({{"siren","Urgences","Police, secours, dépannage"},
            {"wallet","Banque","Consulter ton solde"},
            {"bell","Annonces","Lire ou publier une annonce"}})
        v:detail("Utilise la touche "..tel.." pour sortir ou ranger ton téléphone.")
        v:action("Trouver de l’aide",passer)
    elseif n==6 then
        v:titre("À qui demander de l’aide ?")
        v:liste({{"info","Une question","Guide « Comment faire ? »"},
            {"admin","Un bug","Menu "..c.." › Appeler un admin"},
            {"siren","Un accident","Téléphone › Urgences"}})
        v:action("Comprendre mon écran",passer)
    end
    v:montrer()
end


local function changer(n)
    local ancien = T.etape
    dejaVu = 0
    fermer()
    if ancien == 4 then
        local retour = rejouer and voixAvant or LPVoix.Config.Defaut
        if rejouer then LPVoix.Demander(retour,true) end
        RunConsoleCommand("lp_voix_prefere",tostring(retour))
    end
    if ancien == 1 and musique then musique:FadeOut(0.65) musique = nil end
    if IsValid(LPHud.FenetreRaccourcis) then LPHud.FenetreRaccourcis:Remove() end
    if IsValid(T.guide) then T.guide:Remove() end
    LPHud.F4.Fermer()
    LPHud.MenuC.Fermer()
    if LPTel.UI.Ouvert() then LPTel.UI.Fermer() end
    debut, phase, attente = RealTime(), 0, nil
    T.etape = n > 0 and n <= 8 and n or nil
    if ancien then surface.PlaySound("buttons/button14.wav") end
    if T.etape then
        if n == 4 then voixAvant = LPVoix.Mode() end
        if n == 1 and not rejouer then
            musique = CreateSound(LocalPlayer(),"music/hl2_song26_trainstation1.mp3")
            if musique then musique:PlayEx(0.12,100) end
        end
        afficher()
    else
        local metier = choix
        choix, rejouer = nil,nil
        if metier then
            LPHud.F4.metierGuide = metier
            LPHud.F4.Ouvrir("jobs")
        end
    end
end
passer = function(tout)
    if not T.etape or attente then return end
    if tout ~= nil then choix = nil end
    if rejouer then return changer(tout and 0 or T.etape+1) end
    attente = RealTime()
    net.Start(canal)
    net.WriteUInt(T.etape,4)
    if tout ~= nil then net.WriteBool(tout) end
    net.SendToServer()
end

net.Receive(canal,function()
    local n = net.ReadUInt(4)
    prenom = net.ReadString()
    if n == 15 then
        if rejouer then choix = nil changer(0)
        elseif not T.etape and LocalPlayer():Alive() then rejouer = true changer(1) end
        return
    end
    confirmerAffichage = n > 0 and n <= 8
    if n == T.etape and not rejouer then
        attente = nil
        if n == 4 then phase = 0 end
        if n == 4 or not IsValid(panneau) then afficher() end
        return
    end
    rejouer = false
    changer(n)
end)
concommand.Add("lp_tuto",function()
    if T.etape then
        if rejouer then choix = nil changer(0) end
        return
    end
    if not LocalPlayer():Alive() or IsValid(LPPerso.Ecran) then return end
    prenom, rejouer = "",true
    changer(1)
end)

hook.Add("LPHud_FicheMetier","LPTuto",function()
    if T.etape ~= 2 or phase ~= 0 then return end
    phase,debut=-1,RealTime()
    local f4=LPHud.F4
    if IsValid(f4.fond) then
        local w,h=S(300),S(44)
        clic(f4.fond,(ScrW()-w)/2,ScrH()-h-S(6),w,h,function()
            f4.Fermer()
        end,function(b,bw,bh)
            draw.RoundedBox(S(10),0,0,bw,bh,b:IsHovered() and survol or orLogo)
            centre("Continuer le tutoriel",17,bw/2,bh/2,nuit)
            icone("arrow",bw-S(23),bh/2,17,encre)
        end)
    end
end)
hook.Add("LPVoix_Touche","LPTuto",function()
    if T.etape == 4 and not attente then sousEtape(1) end
end)
function T.GuideTrouve()
    if T.etape ~= 6 then return end
    LPHud.MenuC.Fermer()
    sousEtape(1)
end

local function touche(cmd, def)
    local code = input.GetKeyCode(string.upper(input.LookupBinding(cmd) or ""))
    return input.IsKeyDown(code and code>0 and code or def)
end
hook.Add("Think","LPTuto",function()
    local n = T.etape
    if not n then return end
    if attente and RealTime()-attente>3 then attente = nil end
    if gui.IsGameUIVisible() or gui.IsConsoleVisible() or LocalPlayer():IsTyping() then return end
    local f4 = LPHud.F4
    if rejouer and (not LocalPlayer():Alive() or IsValid(LPPerso.Ecran)) then
        choix = nil
        changer(0)
        return
    end
    if n == 2 then
        if f4.EstOuvert() and not IsValid(boutonsF4) then
            local w=S(388)
            boutonsF4=boutonsPassage(f4.fond,math.floor((ScrW()-w)/2),S(4),w)
        end
        if phase == -1 and not f4.EstOuvert() then
            f4.Fermer()
            sousEtape(1)
        elseif phase == 1 and f4.EstOuvert() then f4.Fermer()
        elseif phase == 0 then
            panneau:SetVisible(not f4.EstOuvert())
            if not f4.EstOuvert() and touche("gm_showspare2",KEY_F4) and RealTime()-debut>0.3 then
                f4.Ouvrir()
            end
        end
    elseif n == 5 and phase == 0 and input.IsKeyDown(LPTel.CodeTouche()) then
        sousEtape(1)
    elseif n == 6 and phase == 0 then
        local mc = LPHud.MenuC
        if touche("+menu_context",KEY_C) then mc.Ouvrir()
        elseif not input.LookupBinding("+menu_context") then mc.Fermer() end
    end
end)

hook.Add("StartCommand","LPTuto",function(_,cmd)
    if T.etape and not rejouer then cmd:ClearMovement() cmd:ClearButtons() end
end)
hook.Add("HUDPaint","LPTuto",function()
    if not T.etape then return end
    if T.etape ~= 7 then
        surface.SetDrawColor(6,12,24,125)
        surface.DrawRect(0,0,ScrW(),ScrH())
    end
end)
hook.Add("DrawOverlay","LPTuto",function()
    if not T.etape or gui.IsGameUIVisible() then return end
    local f4, mc = LPHud.F4, LPHud.MenuC
    if T.etape == 2 and f4.EstOuvert() then
        local jobs = f4.pageActive == "jobs"
        if phase == -1 then return end
        if not jobs then
            surligner(f4.ongletMetiers)
        elseif phase == 0 and IsValid(f4.premiereFiche) then
            local _,y = f4.premiereFiche:LocalToScreen(0,0)
            if y > ScrH()*0.22 then surligner(f4.premiereFiche) end
        end
        local txt = jobs and "Clique sur un métier pour lire sa fiche." or "Clique sur Métiers en haut du menu."
        draw.RoundedBox(S(12),ScrW()/2-S(260),ScrH()-S(57),S(520),S(47),T.fond)
        draw.SimpleText(txt,"LPTuto19",ScrW()/2,ScrH()-S(34),T.orClair,1,1)
    elseif T.etape == 6 and mc.EstOuvert() then
        surligner(mc.boutonGuide)
    elseif T.etape == 7 then
        local id = infos[phase+1][1]
        local r = reperes[id]
        if r and FrameNumber()-r[5] < 3 then etiquette(r[1],r[2],r[3],r[4]) end
    end
    if rejouer then draw.SimpleText("Relecture    /    Tape !tuto pour quitter","LPTuto15",ScrW()/2,S(20),T.texte,1,1) end
end)
hook.Add("PostDrawTranslucentRenderables","LPTuto",function(depth,sky)
    if T.etape ~= 4 or depth or sky then return end
    local origine = LocalPlayer():GetPos()+Vector(0,0,3)
    local rayon = LPVoix.Distance(LPVoix.Mode())
    local precedent = origine+Vector(rayon,0,0)
    for i=1,96 do
        local a = i*math.pi/48
        local point = origine+Vector(math.cos(a)*rayon,math.sin(a)*rayon,0)
        render.DrawLine(precedent,point,T.orClair,true)
        precedent = point
    end
end)
hook.Add("OnScreenSizeChanged","LPTuto.Recalcul",function()
    timer.Simple(0,function()
        if T.etape and phase ~= -1 then afficher() end
    end)
end)



