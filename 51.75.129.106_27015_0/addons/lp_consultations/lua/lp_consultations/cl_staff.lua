-- oink.industries
-- lua source: addons/lp_consultations/lua/lp_consultations/cl_staff.lua
-- Vues intégrées à la zone de contenu de lp_moderation.
return function(ui)
local F=include('lp_consultations/sh_formats.lua')
local liens=include("lp_consultations/sh_liens.lua")
local S,txt,wrap,button=ui.S,ui.texte,ui.lignes,ui.bouton
local send,alerte=ui.requete,ui.signaler
local fond,carte,bord=Color(11,20,40),Color(19,30,54),Color(34,48,77)
local ivoire,doux,orFin=Color(243,239,227),Color(155,164,185),Color(198,163,94)
local vert,bleu,rouge=Color(127,221,183),Color(148,192,255),Color(251,156,146)
local centre,droite=TEXT_ALIGN_CENTER,TEXT_ALIGN_RIGHT
local page,filtre,maxMinutes=1,"toutes",43200
local function liste(n,k)
    send("liste",{page=n or page,filtre=k or filtre})
end
local function icon(n,x,y,t,c)
    if LPHud and LPHud.Icone then LPHud.Icone(n,x,y,S(t),{c.r,c.g,c.b}) end
end
local function box(x,y,w,h,c,b,r)
    r=S(r or 12)
    if b then
        draw.RoundedBox(r,x,y,w,h,b)
        draw.RoundedBox(r-1,x+1,y+1,w-2,h-2,c)
    else draw.RoundedBox(r,x,y,w,h,c) end
end
local function panel(f,x,y,w,h,paint)
    local p=vgui.Create("DPanel",f)
    p:SetPos(x,y)
    p:SetSize(w,h)
    p.Paint=paint or function() end
    return p
end
local function cadre(titre,sous)
    local f,w,h=ui.monter()
    if not f then return end
    local m=S(26)
    f.Paint=function()
        txt(titre,"Titre",m,S(24),ivoire)
        txt(sous,"Petit",m,S(46),doux)
        draw.RoundedBox(0,m,h-S(84),w-2*m,1,bord)
    end
    return f,w,h,m,w-2*m
end
local function action(f,x,y,w,h,nom,fn,fort,ico)
    local b=button(f,x,y,w,h,nom,fn,fort)
    b.Paint=function(self,l,m)
        local actif=fort or (self.actif and self.actif())
        local hover=self:IsHovered()
        local couleur=actif and fond or (hover and ivoire or doux)
        box(0,0,l,m,actif and (hover and ivoire or orFin) or (hover and bord or carte),not actif and bord or nil,10)
        if ico then icon(ico,S(22),m/2,17,couleur) end
        txt(self.nom or nom,"Bouton",l/2+(ico and S(11) or 0),m/2,couleur,centre)
    end
    return b
end
local function zone(parent,x,y,w,h)
    local sc=vgui.Create("DScrollPanel",parent)
    sc:SetPos(x,y)
    sc:SetSize(w,h)
    local bar=sc:GetVBar()
    bar:SetWide(S(6))
    bar:SetHideButtons(true)
    bar.Paint=function() end
    bar.btnGrip.Paint=function(self,l,m) box(0,0,l,m,self:IsHovered() and orFin or doux,nil,3) end
    local pos=0
    local largeur=w-S(14)
    local function bloc(hauteur,espace)
        local p=panel(sc,0,pos,largeur,hauteur)
        pos=pos+hauteur+S(espace or 10)
        return p
    end
    local function para(v,font,c)
        local a=wrap(v,font or "Texte",largeur-S(3))
        local pas=S(font=="Section" and 22 or 18)
        local p=bloc(#a*pas)
        p.Paint=function()
            for j,str in ipairs(a) do txt(str,font or "Texte",0,(j-0.5)*pas,c or ivoire) end
        end
    end
    return bloc,para,largeur,sc
end
local function champ(f,x,y,w,h,invite,v,limite,multi)
    local p=panel(f,x,y,w,h)
    local e=vgui.Create("DTextEntry",p)
    local marge=S(13)
    e:SetPos(marge,S(6))
    e:SetSize(w-2*marge,h-S(12)-(multi and S(22) or 0))
    e:SetFont(ui.police("Texte"))
    e:SetDrawLanguageID(false)
    e:SetMultiline(multi or false)
    e:SetDrawBackground(false)
    e:SetTextColor(ivoire)
    e:SetCursorColor(orFin)
    e:SetHighlightColor(bord)
    e:SetUpdateOnType(true)
    e:SetText(v or "")
    p.Paint=function(_,l,m)
        local n=utf8.len(e:GetValue()) or 0
        local c=n>limite and rouge or (e:HasFocus() and orFin or bord)
        box(0,0,l,m,fond,c,9)
        if n==0 and not e:HasFocus() then txt(invite,"Petit",marge,multi and S(20) or m/2,doux) end
        if multi then txt(n.." / "..limite,"Legende",l-marge,m-S(15),n>limite and rouge or doux,droite) end
    end
    p.OnMousePressed=function() e:RequestFocus() end
    return e
end
local function date(t) return os.date("%d/%m/%Y à %H:%M",tonumber(t)) end
local function pluriel(n,nom) return n.." "..nom..(tonumber(n)>1 and "s" or "") end
local function propre(str) return string.Trim((str:gsub("[\r\n\t ]+"," "))) end
local function longueur(str) return utf8.len(str) or 99999 end

local editer,apercu,formats
local function accueil(d)
    page,filtre,maxMinutes=d.page,d.filtre,d.maxMinutes
    local f,w,h,m,l=cadre("Parole aux joueurs","Lance une consultation ou retrouve les réponses de la communauté.")
    if not f then return end
    action(f,w-m-S(120),S(16),S(120),S(34),"Actualiser",function() liste() end,false,"timer")
    local demi=math.floor((l-S(16))/2)
    local function carteCreation(x,genre,titre,description,ico,accent,teinte)
        local b=button(f,x,S(68),demi,S(72),"",function()
            if genre=="formats" then formats() else send("idees",{id=0}) end
        end)
        b.Paint=function(self,a,bh)
            local sur=self:IsHovered()
            box(0,0,a,bh,teinte,sur and accent or bord,15)
            box(S(14),S(19),S(34),S(34),Color(accent.r,accent.g,accent.b,25),nil,12)
            icon(ico,S(31),S(36),17,accent)
            txt(titre,"Section",S(61),S(25),ivoire)
            txt(description,"Petit",S(61),S(47),doux)
            icon("plus",a-S(24),S(36),16,accent)
        end
    end
    carteCreation(m,"formats","Créer une consultation","10 formats, modèles et brouillon.","notes",orFin,Color(37,36,39))
    carteCreation(w-m-demi,"idees","Boîte à idées du F4","Trier, attribuer et répondre aux joueurs.","chat",bleu,Color(20,35,58))
    local x=m
    for _,v in ipairs({{"toutes","Toutes"},{"actives","En cours"},{"prevues","Prévues"},{"pauses","En pause"},{"privees","Clôturées"},{"publiees","Publiées"},{"archives","Archives"}}) do
        local k,nom=v[1],v[2]
        local b=button(f,x,S(154),S(108),S(28),"",function() liste(1,k) end)
        b.Paint=function(self,a,bh)
            local actif=filtre==k
            box(0,0,a,bh,actif and ivoire or (self:IsHovered() and bord or carte),nil,14)
            txt(nom.."   "..(d.compte[k] or 0),"Bouton",a/2,bh/2,actif and fond or ivoire,centre)
        end
        x=x+S(114)
    end
    if #d.lignes==0 then
        panel(f,m,S(196),l,h-S(305),function(_,a,bh)
            box(0,0,a,bh,Color(19,30,54),bord,15)
            local cy=bh/2
            box(a/2-S(27),cy-S(67),S(54),S(54),carte,bord,18)
            icon("chat",a/2,cy-S(40),25,orFin)
            local vide=d.compte.toutes==0
            txt(vide and "Ta première consultation" or "Aucune consultation dans cette catégorie","Section",a/2,cy+S(16),ivoire,centre)
            txt(vide and "Choisis un format ci-dessus. Tu pourras le relire avant l’envoi." or "Sélectionne un autre filtre pour consulter les résultats.","Petit",a/2,cy+S(51),doux,centre)
        end)
    else
        local bloc,_,largeur=zone(f,m,S(196),l+S(14),h-S(296))
        for _,r in ipairs(d.lignes) do
            local id=tonumber(r.id)
            local question=r.genre=="question"
            local actif=tonumber(r.fin)>d.maintenant
            local public=tonumber(r.publication)>d.seuil
            local statut=tonumber(r.archive)==1 and "Archivée" or (tonumber(r.pause) or 0)>0 and "En pause" or actif and tonumber(r.debut)>d.maintenant and "Prévue" or actif and "En cours" or (public and "Publiée" or "Privée")
            local couleur=actif and vert or (public and bleu or doux)
            local a=wrap(r.titre,"Fort",largeur-S(190))
            local p=bloc(S(32+#a*18),6)
            local b=button(p,0,0,largeur,p:GetTall(),"",function() send("detail",{id=id}) end)
            b.Paint=function(self,bw,bh)
                box(0,0,bw,bh,self:IsHovered() and bord or carte,nil,11)
                icon(question and "notes" or "chat",S(23),bh/2,16,question and orFin or bleu)
                for j,str in ipairs(a) do txt(str,"Fort",S(44),S(7+18*(j-0.5)),ivoire) end
                txt("#"..id.."    ·    "..pluriel(r.n,"réponse").."    ·    Fin le "..date(r.fin),"Petit",S(44),bh-S(15),doux)
                box(bw-S(128),bh/2-S(11),S(88),S(22),fond,nil,11)
                txt(statut,"Petit",bw-S(84),bh/2,couleur,centre)
                icon("right",bw-S(20),bh/2,14,doux)
            end
        end
    end
    panel(f,m,h-S(67),S(550),S(42),function(_,a,bh)
        icon("lock",S(12),bh/2,17,doux)
        txt("Les résultats restent privés jusqu’à leur publication.","Petit",S(33),bh/2,doux)
    end)
    if page>1 then action(f,w-m-S(310),h-S(67),S(145),S(44),"Précédente",function() liste(page-1) end) end
    if page<d.pages then action(f,w-m-S(150),h-S(67),S(150),S(44),"Suivante",function() liste(page+1) end) end
end
local function disposition(titre,sous)
    local f,w,h,m,l=cadre(titre,sous)
    if not f then return end
    local droiteW=math.floor(l*0.365)
    local gauche=l-droiteW-S(18)
    local hauteur=h-S(172)
    local function fondCarte(_,a,b) box(0,0,a,b,carte,bord,14) end
    local left=panel(f,m,S(68),gauche,hauteur,fondCarte)
    local right=panel(f,w-m-droiteW,S(68),droiteW,hauteur,fondCarte)
    return f,w,h,m,left,right,gauche,droiteW,hauteur
end

local function colonnes(titre,sous)
    local f,w,h,m,left,right,l,r,haut=disposition(titre,sous)
    if not f then return end
    local function colonne(parent,largeur)
        local bloc,para,a,sc=zone(parent,S(18),S(18),largeur-S(22),haut-S(36))
        local c={bloc=bloc,para=para,w=a,sc=sc}
        function c.bouton(label,fn,actif)
            local p=bloc(S(38),7)
            local b=action(p,0,0,a,p:GetTall(),label,fn)
            b.actif=actif
            return b
        end
        function c.champ(label,invite,t,k,max,n)
            if label then para(label,"Fort") end
            local p=bloc(S(n or 42))
            local e=champ(p,0,0,a,p:GetTall(),invite,t[k] or "",max,n~=nil)
            e.OnValueChange=function(_,v) t[k]=v end
            return e
        end
        function c.cycle(label,t,k,items)
            local b=c.bouton("",function() t[k]=(t[k] or 1)%#items+1 end)
            b.Think=function(self) self.nom=label..items[t[k] or 1].."  ›" end
        end
        function c.toggle(label,t,k)
            local b=c.bouton("",function() t[k]=not t[k] end,function() return t[k] end)
            b.Think=function(self) self.nom=label.."   ·   "..(t[k] and "Oui" or "Non") end
        end
        return c
    end
    local function pied(x,largeur,label,fn,actif)
        return action(f,x<0 and w-m+S(x) or m+S(x),h-S(66),S(largeur),S(44),label,fn,actif)
    end
    return colonne(left,l),colonne(right,r),pied,f
end
-- Même échelle en préparation et en vérification, sans numéro de ligne.
local function echelleNote(col,choix)
    local p=col.bloc(S(54))
    p.Paint=function(_,w,h)
        local ecart=S(6)
        local pas=(w+ecart)/#choix
        for i,v in ipairs(choix) do
            local x=math.floor((i-1)*pas)
            local largeur=math.floor(i*pas)-x-ecart
            box(x,0,largeur,h,carte,bord,10)
            txt(v,"Fort",x+largeur/2,h/2,ivoire,centre)
        end
    end
end

local function nouveau(d)
    d.genre=d.format=="suggestion" and "suggestion" or "question"
    d.choix=table.Copy(F.fixes[d.format] or d.choix or {"",""})
    d.minutes=d.minutes or "60"
    if not d.questions or #d.questions==0 then d.questions={"",""} end
    d.illustrations=d.illustrations or {}
    -- Les anciens brouillons contiennent des champs vides préremplis.
    for _,k in ipairs({"photos","sources"}) do
        local valeurs={}
        for _,v in ipairs(d[k] or {}) do
            if string.Trim(v)~="" then valeurs[#valeurs+1]=v end
        end
        d[k]=valeurs
    end
    d.maximum=d.maximum or "2"
    d.cible=d.cible or 1
    return d
end

formats=function()
    local a,b,pied=colonnes("Créer une consultation","1 / 4     Choisis un format ou pars d’un modèle.")
    if not a then return end
    for _,v in ipairs(F.types) do
        local p=a.bloc(S(58),8)
        local btn=button(p,0,0,a.w,p:GetTall(),"",function() editer(nouveau({format=v[1]})) end)
        btn.Paint=function(self,w,h)
            box(0,0,w,h,self:IsHovered() and bord or fond)
            icon(v[4],S(26),h/2,18,orFin)
            txt(v[2],"Fort",S(50),S(19),ivoire)
            txt(v[3],"Petit",S(50),S(39),doux)
            icon("right",w-S(22),h/2,15,doux)
        end
    end
    b.para("Modèles prêts à adapter","Section",orFin)
    for i,nom in ipairs({"Avis sur une mise à jour","Premiers pas en ville","Prochains événements","Boîte à idées"}) do
        b.bouton(nom,function() editer(nouveau(table.Copy(F.modeles[i]))) end)
    end
    b.para("Un brouillon par membre du staff. Le dernier formulaire modifié est sauvegardé automatiquement.","Petit",doux)
    b.bouton("Reprendre mon brouillon",function() send("reprendreBrouillon") end)
    pied(0,140,"Retour",function() liste() end)
end

local function auto(f,d,pied)
    local prochain=SysTime()+6
    local dernier=nil
    f.Think=function()
        if SysTime()<prochain then return end
        prochain=SysTime()+6
        local v=util.TableToJSON(d)
        if v~=dernier then send("brouillon",{formulaire=d}) dernier=v end
    end
    pied(160,206,"Enregistrer le brouillon",function() send("brouillon",{formulaire=d,manuel=true}) end)
end

local diffusion
editer=function(d,scroll,scrollDroite,ajout)
    local a,b,pied,f=colonnes(F.type(d.format)[2],"2 / 4     Prépare ce que les joueurs verront.")
    if not a then return end
    auto(f,d,pied)
    a.champ("Sujet","Que souhaites-tu demander ?",d,"titre",180,86)
    a.champ("Description facultative","Contexte et précisions…",d,"commentaire",1200,110)
    local function refaire(cible)
        editer(d,a.sc:GetVBar():GetScroll(),b.sc:GetVBar():GetScroll(),cible)
    end
    local function lignes(t,max,len,nom)
        for i=1,#t do
            local p=a.bloc(S(42),6)
            local e=champ(p,0,0,a.w-S(142),S(42),nom.." "..i,t[i],len)
            e.OnValueChange=function(_,v) t[i]=v end
            local function bouger(j)
                if j<1 or j>#t then return end
                t[i],t[j]=t[j],t[i]
                local img=d.illustrations
                if t==d.choix and d.format=="image" then img[i],img[j]=img[j],img[i] end
                refaire()
            end
            action(p,a.w-S(136),0,S(40),S(42),"↑",function() bouger(i-1) end)
            action(p,a.w-S(90),0,S(40),S(42),"↓",function() bouger(i+1) end)
            action(p,a.w-S(44),0,S(44),S(42),"×",function()
                if #t<=2 then return alerte("Garde au moins deux lignes.") end
                table.remove(t,i)
                if t==d.choix and d.format=="image" then table.remove(d.illustrations,i) end
                refaire()
            end)
            if t==d.choix and d.format=="image" then
                d.illustrations[i]=d.illustrations[i] or {}
                local img=d.illustrations[i]
                a.champ(nil,"Photo obligatoire · https://…",img,"photo",1024)
                a.champ(nil,"Description facultative",img,"description",180)
                a.champ(nil,"Source facultative · https://…",img,"source",1024)
            end
        end
        if #t<max then a.bouton("+ "..nom,function()
            t[#t+1]=""
            refaire()
        end) end
    end
    if d.format=="serie" then
        a.para("Questions · 2 à 6","Fort",orFin)
        lignes(d.questions,6,180,"Question")
    end
    if d.genre=="question" then
        if d.format=="note" then echelleNote(a,d.choix)
        elseif F.fixes[d.format] then a.para(table.concat(d.choix,"   /   "),"Fort",orFin)
        else
            a.para("Choix"..(d.format=="serie" and " communs aux questions" or "").." · 2 à 8 · 80 caractères","Fort",orFin)
            lignes(d.choix,8,80,"Choix")
        end
        if d.format=="multiple" then b.champ("Nombre maximal de réponses","2",d,"maximum",1) end
        b.toggle("Autoriser le vote blanc",d,"voteBlanc")
        b.toggle("Proposer « Sans avis »",d,"sansAvis")
        b.toggle("Commentaire du joueur",d,"avis")
        if not F.fixes[d.format] then b.toggle("Ordre aléatoire",d,"aleatoire") end
    else a.para("Les joueurs pourront aussi choisir « Je n’ai pas de suggestion ».","Petit",doux) end
    local ligneAjoutee,champAjoute
    local function sectionLiens(k,titre,nom,label)
        local valeurs=d[k]
        b.para(titre.." ("..#valeurs..")","Section",orFin)
        for i,v in ipairs(valeurs) do
            local p=b.bloc(S(42),6)
            local e=champ(p,0,0,b.w-S(50),S(42),nom.." "..i.." · https://…",v,liens.max)
            e.OnValueChange=function(_,texte) valeurs[i]=texte end
            local moins=action(p,b.w-S(42),0,S(42),S(42),"−",function()
                table.remove(valeurs,i)
                refaire()
            end)
            moins:SetTooltip("Retirer "..nom:lower().." "..i)
            if ajout==k and i==#valeurs then ligneAjoutee,champAjoute=p,e end
        end
        b.bouton("+ Ajouter "..label,function()
            valeurs[#valeurs+1]=""
            refaire(k)
        end)
    end
    sectionLiens("photos","Photos · liens directs","Photo","une photo")
    sectionLiens("sources","Sources","Source","une source")
    if scroll then a.sc:InvalidateLayout(true) a.sc:GetVBar():SetScroll(scroll) end
    if scrollDroite then b.sc:InvalidateLayout(true) b.sc:GetVBar():SetScroll(scrollDroite) end
    if ligneAjoutee then
        b.sc:ScrollToChild(ligneAjoutee)
        champAjoute:RequestFocus()
    end
    pied(0,140,"Formats",formats)
    pied(-200,200,"Diffusion  →",function()
        d.titre=propre(d.titre or "")
        if d.titre=="" or longueur(d.titre)>180 then return alerte("Vérifie le sujet (180 caractères maximum).") end
        if not liens.description(d.commentaire or "") then return alerte("Vérifie la description.") end
        if d.genre=="question" then
            local vus={}
            for i,v in ipairs(d.choix) do
                local val=propre(v)
                local cle=val:lower()
                if val=="" or longueur(val)>80 or vus[cle] or (d.voteBlanc and cle=="vote blanc") or (d.sansAvis and cle=="sans avis") then return alerte("Choix "..i.." vide, trop long ou en double.") end
                vus[cle]=true
                if d.format=="image" then
                    local img=d.illustrations[i]
                    if not liens.domaine(img.photo) or (img.source and img.source~="" and not liens.domaine(img.source)) then return alerte("Vérifie les liens du choix "..i) end
                end
            end
            if d.format=="serie" then
                for i,v in ipairs(d.questions) do if propre(v)=="" or longueur(v)>180 then return alerte("Vérifie la question "..i) end end
            end
            if d.format=="multiple" then
                local max=tonumber(d.maximum)
                if not max or max%1~=0 or max<1 or max>#d.choix then return alerte("Limite de réponses invalide.") end
            end
        end
        local listes={}
        for _,k in ipairs({"photos","sources"}) do
            local valeurs={}
            for _,v in ipairs(d[k]) do if string.Trim(v)~="" then valeurs[#valeurs+1]=string.Trim(v) end end
            if not liens.verifier(valeurs) then return alerte("Vérifie les "..k.." (liens HTTPS distincts).") end
            listes[k]=valeurs
        end
        d.photos,d.sources=listes.photos,listes.sources
        diffusion(d)
    end,true)
end

local function horodatage(v)
    if not v or v=="" then return end
    local j,m,a,h,min=v:match("^(%d%d)/(%d%d)/(%d%d%d%d) (%d%d):(%d%d)$")
    if not j or tonumber(a)<2020 or tonumber(a)>2099 then return false end
    local t=os.time({day=tonumber(j),month=tonumber(m),year=tonumber(a),hour=tonumber(h),min=tonumber(min),sec=0})
    return t and os.date("%d/%m/%Y %H:%M",t)==v and t or false
end

diffusion=function(d)
    local a,b,pied,f=colonnes("Diffusion","3 / 4     Les dates utilisent l’heure locale de ton ordinateur.")
    if not a then return end
    auto(f,d,pied)
    a.champ("Début · vide pour démarrer maintenant","JJ/MM/AAAA HH:MM",d,"dateDebut",16)
    a.champ("Durée en minutes","60",d,"minutes",5)
    local p=a.bloc(S(36))
    for i,v in ipairs({15,60,360,1440}) do
        local l=math.floor(a.w/4)
        action(p,(i-1)*l,0,l-S(5),S(36),({"15 min","1 h","6 h","24 h"})[i],function()
            d.minutes=tostring(v) d.dateFin="" diffusion(d)
        end)
    end
    a.champ("Fin précise · facultative, remplace la durée","JJ/MM/AAAA HH:MM",d,"dateFin",16)
    a.cycle("Public · ",d,"cible",F.cibles)
    a.champ("Pour métier, organisation ou whitelist","Commande du métier, nom ou ID, clé de liste",d,"critere",80)
    b.toggle("Participation facultative",d,"facultatif")
    b.toggle("Réponses nominatives",d,"nominatif")
    b.para("Par défaut, le staff ne voit pas l’identité des participants. Le compte reste enregistré pour éviter les doublons.","Petit",doux)
    b.toggle("Envoi forcé immédiat",d,"forcer")
    b.para("Sans envoi forcé, aucun joueur déjà en ville n’est interrompu. Un lancement programmé reste à la connexion.","Petit",doux)
    b.toggle("Publier à la clôture",d,"automatique")
    b.para("Seuls les chiffres et le contexte seront publiés. Laisse désactivé pour relire les résultats et ajouter une décision avant publication.","Petit",doux)
    pied(0,140,"Contenu",function() editer(d) end)
    pied(-200,200,"Prévisualiser  →",function()
        local debut,fin=horodatage(d.dateDebut),horodatage(d.dateFin)
        if debut==false or fin==false or (debut and debut<=os.time()) then return alerte("Vérifie les dates. Format JJ/MM/AAAA HH:MM.") end
        if d.forcer and debut then return alerte("L’envoi forcé nécessite un départ immédiat.") end
        local n=fin and math.ceil((fin-(debut or os.time()))/60) or tonumber(d.minutes)
        if not n or n%1~=0 or n<1 or n>maxMinutes then return alerte("Durée attendue de 1 à "..maxMinutes.." minutes.") end
        if d.cible>=7 and propre(d.critere or "")=="" then return alerte("Précise le public visé.") end
        d.debut,d.fin,d.minutes=debut,fin,tostring(n)
        apercu(d)
    end,true)
end

apercu=function(d)
    local a,b,pied=colonnes("Vérification","4 / 4     Teste l’écran joueur avant de confirmer.")
    if not a then return end
    a.para(F.type(d.format)[2],"Petit",orFin)
    a.para(d.titre,"Section")
    ui.contexte(d,a.bloc,a.para,a.w)
    if d.genre=="question" then
        if d.format=="note" then
            echelleNote(a,d.choix)
        else
            for i,v in ipairs(d.choix) do
                a.para(F.fixes[d.format] and v or (i.."   "..v),"Fort")
            end
        end
        if d.voteBlanc then a.para("Vote blanc","Petit",orFin) end
        if d.sansAvis then a.para("Sans avis","Petit",orFin) end
    end
    b.para(F.cibles[d.cible]..(d.cible>=7 and " · "..d.critere or ""),"Section")
    b.para(d.debut and "Début le "..date(d.debut) or "Début immédiat","Texte",doux)
    b.para("Fin le "..date(d.fin or ((d.debut or os.time())+tonumber(d.minutes)*60)),"Texte",doux)
    b.para(d.facultatif and "Participation facultative" or "Réponse obligatoire","Fort")
    b.para(d.automatique and "Publication automatique à la clôture" or "Résultats privés","Fort",orFin)
    b.para(d.nominatif and "Réponses nominatives" or "Identité masquée","Fort")
    b.para(d.forcer and "Attention, interrompt les scènes RP." or "À la connexion uniquement", "Fort",d.forcer and rouge or vert)
    b.bouton("Tester comme un joueur",function()
        local test=table.Copy(d)
        test.regles=table.Copy(d)
        test.regles.maximum=d.format=="multiple" and tonumber(d.maximum) or nil
        ui.test(test,function() apercu(d) end)
    end)
    pied(0,140,"Modifier",function() diffusion(d) end)
    local limite=0
    pied(-270,270,d.forcer and "Lancer et interrompre le jeu" or "Lancer la consultation",function(self)
        if d.forcer and SysTime()>=limite then limite=SysTime()+5 self.nom="Confirmer l’envoi forcé" return end
        if self.envoye and SysTime()-self.envoye<4 then return end
        self.envoye=SysTime()
        local data=table.Copy(d)
        data.minutes=tonumber(data.minutes)
        data.maximum=tonumber(data.maximum)
        send("creer",data)
    end,true)
end
local function historique(d)
    local comparaison=d.action=="comparaison"
    local a,b,pied=colonnes(comparaison and "Comparaison" or "Historique",comparaison and "Consultation sélectionnée et 19 autres consultations récentes." or "Les 50 dernières opérations enregistrées.")
    if not a then return end
    for _,v in ipairs(d.lignes) do
        if comparaison then
            local total,contacts=tonumber(v.total),tonumber(v.contacts)
            a.para("#"..v.id.."  ·  "..v.titre,"Fort",orFin)
            a.para(total.." réponses   /   "..contacts.." sollicités   ·   "..(contacts>=total and contacts>0 and math.floor(100*total/contacts).." %" or "Taux indisponible"),"Texte",doux)
        else
            a.para(v.evenement,"Fort",orFin)
            a.para(date(v.instant).."   ·   "..v.acteur,"Texte",doux)
        end
    end
    if #d.lignes==0 then a.para("Aucune opération enregistrée.") end
    b.para(comparaison and "Le taux utilise les affichages confirmés par le jeu. Les anciens votes peuvent précéder le suivi." or "Les identifiants sont ceux des membres du staff.","Texte",doux)
    pied(0,160,"Retour",function() send("detail",{id=d.id}) end)
end

local function idees(d)
    local a,b,pied=colonnes("Suivi des idées",d.id==0 and "Boîte à idées permanente du F4" or "Suggestions de la consultation #"..d.id)
    if not a then return end
    local param={id=d.id,recherche=d.recherche,filtre=d.filtre}
    local function charger(page)
        param.page=page
        send("idees",param)
    end
    local recherche=a.champ(nil,"Rechercher un mot, un groupe ou un responsable…",param,"recherche",80)
    recherche.OnEnter=function() charger(1) end
    local p=a.bloc(S(36))
    local labels={"Tous les statuts"}
    for _,v in ipairs(F.statuts) do labels[#labels+1]=v end
    local filtre=F.index(labels,d.filtre) or 1
    action(p,0,0,a.w-S(148),S(36),labels[filtre],function(self)
        filtre=filtre%#labels+1
        self.nom=labels[filtre]
        param.filtre=filtre==1 and "" or labels[filtre]
    end)
    action(p,a.w-S(140),0,S(140),S(36),"Rechercher",function() charger(1) end,true)
    local couleurs={bleu,orFin,vert,Color(188,151,248),Color(171,240,153),rouge,doux}
    for _,v in ipairs(d.lignes) do
        local statut=v.statut or F.statuts[1]
        a.para((tonumber(v.favori)==1 and "★  " or "").."#"..v.identifiant.." · "..statut.."   "..(v.groupe or ""),"Fort",couleurs[F.index(F.statuts,statut) or 1])
        a.para(v.texte,"Texte")
        a.bouton("Traiter cette idée",function()
            local l,r,bas=colonnes("Idée #"..v.identifiant,"Suivi interne")
            if not l then return end
            local t={id=d.id,ref=tonumber(v.identifiant),page=d.page,note=v.note or "",responsable=v.responsable or "",
                groupe=v.groupe or "",favori=tonumber(v.favori)==1,retour=v.retour or "",index=F.index(F.statuts,statut) or 1}
            l.para(v.texte,"Fort")
            l.para(v.steam and ("Compte · "..v.steam) or "Identité masquée","Petit",orFin)
            l.champ("Note interne","Visible uniquement par la direction",t,"note",500,110)
            if d.nominatif then l.champ("Réponse personnelle dans le F4","Visible par ce joueur",t,"retour",500,120) end
            r.cycle("Statut · ",t,"index",F.statuts)
            r.toggle("Favori",t,"favori")
            r.champ("Responsable","Nom ou pseudo",t,"responsable",80)
            r.champ("Regrouper sous","Ex. Garage · prix",t,"groupe",80)
            bas(0,150,"Retour",function() charger(d.page) end)
            bas(-180,180,"Enregistrer",function()
                t.statut=F.statuts[t.index]
                t.recherche,t.filtre=d.recherche,d.filtre
                send("noter",t)
            end,true)
        end)
    end
    if #d.lignes==0 then a.para("Aucune idée à afficher.","Petit",doux) end
    b.para("Organisation","Section",orFin)
    b.para("Les favoris passent en premier. Donne le même nom de groupe aux idées similaires puis recherche ce nom pour les retrouver ensemble.","Texte",doux)
    b.para("Le joueur voit son statut et sa réponse personnelle dans le F4. Les notes et le nom du responsable restent internes.","Texte",doux)
    pied(0,145,"Retour",function() if d.id==0 then liste() else send("detail",{id=d.id}) end end)
    if d.page>1 then pied(-320,150,"Précédente",function() charger(d.page-1) end) end
    if d.suite then pied(-160,160,"Suivante",function() charger(d.page+1) end) end
end

local actuel
local function tableau(d,bloc,a)
    local p=bloc(S(112))
    local prochain=SysTime()+15
    p.Think=function()
        if actuel==d and d.ouvert and SysTime()>=prochain then
            prochain=SysTime()+15
            send("stats",{id=d.id})
        end
    end
    p.Paint=function(_,w,h)
        local s=d.stats or d
        local n=s.contacts or 0
        local fiable=n>=s.total and n>0
        local chiffres={n,s.total,fiable and n-s.total or "–",fiable and math.floor(100*s.total/n+0.5).." %" or "–"}
        for i,v in ipairs({"Sollicités","Réponses","En attente","Participation"}) do
            local x=(i-1)*w/4
            box(x,0,w/4-S(5),S(52),fond)
            txt(v,"Petit",x+S(9),S(15),doux)
            txt(chiffres[i],"Section",x+S(9),S(35),orFin)
        end
        local tab=s.courbe or {}
        local max=1
        for _,v in ipairs(tab) do max=math.max(max,tonumber(v.n)) end
        txt("Réponses par jour · UTC","Petit",0,S(70),doux)
        txt(s.moyenne and ("Délai moyen · "..math.floor(s.moyenne).." s") or "Délai indisponible","Petit",0,S(94),doux)
        if #tab>0 then
            local pas=(a-S(199))/(tonumber(tab[1].jour)-tonumber(tab[#tab].jour)+1)
            for _,v in ipairs(tab) do
                local b=S(43)*tonumber(v.n)/max
                local x=a-(tonumber(tab[1].jour)-tonumber(v.jour)+1)*pas
                box(x,h-b,math.max(1,pas-2),b,vert,nil,2)
            end
        end
    end
end

local brouillon
local function detail(d)
    local statut=d.ouvert and "En cours" or (d.publie and "Publiée" or "Clôturée")
    local f,w,h,m,left,right,l,r,haut=disposition("Bilan de la consultation","N° "..d.id.."    /    "..statut.."    /    Fin le "..date(d.fin))
    if not f then return end
    local resume
    local function demander(nom,num)
        if nom=="detail" and IsValid(resume) then
            brouillon={id=d.id,texte=resume:GetValue()}
        end
        send(nom,{id=d.id,page=num or d.page})
    end
    local pad=S(20)
    local bloc,para,a=zone(left,pad,pad,l-pad*2+S(12),haut-pad*2)
    actuel=d
    tableau(d,bloc,a)
    ui.bilan(d,bloc,para,a)
    local messages=d.commentaires or d.textes
    if messages then
        local total=d.nbCommentaires or (d.total-d.sans)
        para(d.commentaires and "Commentaires privés · "..total or "Idées reçues · réservées au staff","Fort",orFin)
        if #messages==0 then para(d.commentaires and "Aucun commentaire pour le moment." or "Aucune idée transmise pour le moment.","Petit",doux) end
        for _,v in ipairs(messages) do
            if v.steam then para("Compte · "..v.steam,"Petit",orFin) end
            if d.commentaires then
                local n=tonumber(v.numero)
                para(n==0 and "Vote blanc" or n==255 and "Sans avis" or "Premier choix · "..(d.choix[n] or ""),"Petit",doux)
            end
            local lignes=wrap(v.texte~="" and v.texte or "Sans commentaire","Texte",a-S(38))
            local p=bloc(S(29+#lignes*25))
            p.Paint=function(_,bw,bh)
                box(0,0,bw,bh,fond)
                for j,str in ipairs(lignes) do txt(str,"Texte",S(17),S(14+(j-0.5)*25),ivoire) end
            end
        end
        if total>8 then
            local p=bloc(S(43))
            if d.page>1 then action(p,0,0,S(180),S(42),"Page précédente",function() demander("detail",d.page-1) end) end
            if d.page*8<total then action(p,a-S(178),0,S(178),S(42),"Page suivante",function() demander("detail",d.page+1) end) end
        end
    end
    local ligne,info,largeur=zone(right,pad,pad,r-2*pad+S(12),haut-S(118))
    local function outil(label,fn)
        local p=ligne(S(37),6)
        return action(p,0,0,largeur,p:GetTall(),label,fn)
    end
    local pause=tonumber(d.etat.pause or 0)>0
    local archive=tonumber(d.etat.archive)==1
    local prevu=d.ouvert and d.debut>d.maintenant
    local decision=1
    if d.genre=="suggestion" then outil("Traiter les idées",function() demander("idees") end) end
    if d.ouvert then
        info(pause and "Collecte suspendue" or prevu and "Début le "..date(d.debut) or "Collecte en cours","Section",vert)
        info("Par défaut, la demande apparaît à la connexion jusqu’à la clôture.","Texte",doux)
        info(tonumber(d.etat.automatique)==1 and "Publication automatique à la clôture" or "Résultats privés","Fort",orFin)
        info("Clôturer maintenant arrête les réponses pour tous les joueurs.","Petit",doux)
    elseif d.publie then
        info("Bilan publié","Section",vert)
        info("Diffusion jusqu’au "..date(d.finPublication)..".","Texte",doux)
        info("Le bilan apparaît une fois à la connexion et reste consultable dans le F4 jusqu’au retrait ou à l’archivage.","Petit",doux)
    else
        info("Publication","Section")
        outil(F.decisions[decision].."  ›",function(self)
            decision=decision%#F.decisions+1
            self.nom=F.decisions[decision].."  ›"
        end)
        info("Bilan affiché une seule fois à la prochaine connexion, pendant "..pluriel(d.jours,"jour")..". Les joueurs déjà en jeu ne seront pas interrompus.","Petit",doux)
        info("Synthèse publique"..(d.genre=="question" and " · facultative" or " · requise"),"Petit",orFin)
        local p=ligne(S(146))
        local valeur=brouillon and brouillon.id==d.id and brouillon.texte or d.resume
        resume=champ(p,0,0,largeur,S(146),"Ce que nous retenons…",valeur,500,true)
        if d.textes then info("Les idées individuelles restent privées.","Petit",doux) end
    end
    if (d.ouvert or d.publie) and not archive and not pause and not prevu then
        info("Envoi immédiat","Fort",orFin)
        info(d.ouvert and ("Interrompt les scènes RP du public ciblé. "..(d.regles.facultatif and "Réponse facultative." or "Réponse obligatoire."))
            or "Interrompt les scènes RP de tous les joueurs qui n’ont pas encore vu ce bilan.","Petit",rouge)
        local p=ligne(S(42))
        local limite=0
        local b=action(p,0,0,largeur,S(42),"Envoyer maintenant",function(self)
            if SysTime()>=limite then
                limite=SysTime()+5
                self.nom="Confirmer l’envoi à tous"
                return
            end
            limite,self.nom=0,nil
            demander(d.ouvert and "forcer" or "forcer_bilan")
        end)
        b.Think=function(self) if SysTime()>=limite then self.nom=nil end end
    end
    info("Gestion","Section",orFin)
    info("Public · "..F.cibles[d.regles.cible or 1]..(d.regles.critere and " · "..d.regles.critere or ""),"Petit",doux)
    if d.etat.auteur and d.etat.auteur~="" then info("Création · "..d.etat.auteur,"Petit",doux) end
    if d.ouvert then
        if not prevu then outil(pause and "Reprendre" or "Mettre en pause",function() demander(pause and "reprendre" or "pause") end) end
        if not pause then
            local p=ligne(S(42))
            local duree=champ(p,0,0,largeur-S(158),S(42),"Minutes","60",5)
            duree:SetNumeric(true)
            action(p,largeur-S(150),0,S(150),S(42),"Prolonger (min)",function()
                send("prolonger",{id=d.id,minutes=tonumber(duree:GetValue())})
            end)
        end
    else
        outil(archive and "Restaurer" or "Archiver",function() demander(archive and "restaurer" or "archiver") end)
    end
    outil("Dupliquer",function()
        local t=table.Copy(d.regles or {})
        t.format=t.format or (d.genre=="suggestion" and "suggestion" or "unique")
        t.titre,t.choix,t.voteBlanc=d.titre,table.Copy(d.choix),d.voteBlanc
        t.photos,t.sources,t.commentaire=table.Copy(d.photos or {}),table.Copy(d.sources or {}),d.commentaire
        t.maximum=tostring(t.maximum or 2)
        t.forcer,t.automatique=false,false
        editer(nouveau(t))
    end)
    outil("Historique",function() demander("historique") end)
    outil("Comparer les participations",function() demander("comparaison") end)
    outil("Exporter les résultats en CSV",function() demander("csv") end)
    brouillon=nil
    local nom=d.ouvert and "Clôturer maintenant" or (d.publie and "Rendre privé" or "Publier le bilan")
    local confirmation
    action(right,pad,haut-S(68),r-pad*2,S(48),nom,function(b)
        local v=resume and propre(resume:GetValue()) or ""
        if resume and ((d.textes and v=="") or longueur(v)>500) then return alerte("Vérifie la synthèse publique avant de publier.") end
        if confirmation~=v..decision then
            confirmation=v..decision
            b.nom=d.ouvert and "Confirmer la clôture" or (d.publie and "Confirmer le retrait" or "Confirmer la publication")
            return
        end
        confirmation=nil
        b.nom=nil
        if resume then send("publier",{id=d.id,resume=v,decision=decision})
        else demander(d.ouvert and "clore" or "prive") end
    end,true)
    action(f,m,h-S(66),S(155),S(46),"Retour",function() liste() end,false,"back")
    action(f,w-m-S(354),h-S(66),S(160),S(46),"Actualiser",function() demander("detail") end,false,"timer")
    action(f,w-m-S(180),h-S(66),S(180),S(46),"Exporter en JSON",function() demander("export") end)
end

return {liste=liste,gestion=function(d)
    if d.action=="stats" then
        if actuel and actuel.id==d.id then actuel.stats=d end
        return
    end
    actuel=nil
    if d.action=="liste" then brouillon=nil accueil(d)
    elseif d.action=="draft" then editer(nouveau(d.formulaire))
    elseif d.action=="idees" then idees(d)
    elseif d.action=="comparaison" or d.action=="historique" then historique(d)
    else detail(d) end
end}
end

