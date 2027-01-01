-- oink.industries
-- lua source: addons/lp_consultations/lua/lp_consultations/cl_menu.lua
local F=include("lp_consultations/sh_formats.lua")
local liens=include("lp_consultations/sh_liens.lua")
local canal="LP.Consultations"
local cadre, courant, pageStaff, attente, toast, finToast
local marine,carte,bord=Color(11,20,40),Color(19,30,54),Color(34,48,77)
local orFin,blanc,gris,vert=Color(198,163,94),Color(243,239,227),Color(155,164,185),Color(124,218,175)
local logo=Material("lp_hud/embleme.png","smooth mips")
local echelle,policesStaff,echelleJoueur
local stylesF6={Titre="Nom",Section="Nom",Fort="LogGras",Texte="Log",Petit="Petit",Legende="Badge",Bouton="Bouton"}
local function police(nom)
    return policesStaff and policesStaff[stylesF6[nom]] or "LPCo"..nom
end
local function S(n) return math.floor(n*echelle+0.5) end
local function style(parent)
    -- Le panneau F6 fournit déjà ses polices à l’échelle du HUD.
    policesStaff=parent and LPMod.Panneau.P
    if policesStaff then
        echelle=math.min(LPHud.S(1000)/1000,parent:GetWide()/1050,parent:GetTall()/680)
        return
    end
    local s=math.min(1,ScrW()/720,ScrH()/700)
    echelle=s
    if s==echelleJoueur then return end
    echelleJoueur=s
    local fonts=LPHud and LPHud.Config and LPHud.Config.Polices
    for _,v in ipairs({{"Titre",31,800},{"Texte",19,500},{"Fort",19,700},{"Petit",16,700},{"Section",23,800},{"Legende",15,600}}) do
        surface.CreateFont("LPCo"..v[1],{font=fonts and fonts[v[3]] or "Roboto",size=S(v[2]),weight=v[3],extended=true})
    end
end
local function texte(v,f,x,y,c,a)
    draw.SimpleText(v,police(f),x,y,c,a or TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
end
local function requete(action,d)
    d=d or {}
    d.action=action
    local json=util.TableToJSON(d)
    if #json>((action=="creer" or action=="brouillon") and 49150 or 4094) then
        notification.AddLegacy("Le texte est trop long.",1,4)
        return
    end
    net.Start(canal)
    net.WriteString(json)
    net.SendToServer()
end
local function fermer()
    if IsValid(cadre) then
        cadre:SetVisible(false)
        cadre:Remove()
    end
    cadre=nil
end
local function signaler(v)
    toast,finToast=v,SysTime()+4
    if not IsValid(cadre) then notification.AddLegacy(v,0,4) end
end
local function bouton(parent,x,y,w,h,nom,action,fort)
    local b=vgui.Create("DButton",parent)
    b:SetText("")
    b:SetPos(x,y)
    b:SetSize(w,h)
    b:SetCursor("hand")
    b.DoClick=function(self) if self:IsEnabled() then action(self) end end
    b.Paint=function(self,l,m)
        local actif=fort or (self.actif and self.actif())
        local survol=self:IsHovered()
        local couleur=actif and (survol and blanc or orFin) or (survol and bord or carte)
        draw.RoundedBox(S(10),0,0,l,m,couleur)
        texte(self.nom or nom,"Fort",l/2,m/2,actif and marine or blanc,TEXT_ALIGN_CENTER)
    end
    return b
end

-- Mesure par caractère UTF-8 pour accepter aussi les longs mots sans espaces.
local function lignes(str,styleTexte,largeur)
    surface.SetFont(police(styleTexte))
    local resultat,ligne={},""
    for mot in str:gmatch("[^ \r\n\t]+") do
        local suite=ligne=="" and mot or ligne.." "..mot
        if surface.GetTextSize(suite)>largeur and ligne~="" then
            resultat[#resultat+1]=ligne
            ligne=mot
        else ligne=suite end
        if surface.GetTextSize(ligne)>largeur then
            local morceau=""
            for _,code in utf8.codes(ligne) do
                local c=utf8.char(code)
                if surface.GetTextSize(morceau..c)>largeur then
                    resultat[#resultat+1]=morceau
                    morceau=""
                end
                morceau=morceau..c
            end
            ligne=morceau
        end
    end
    resultat[#resultat+1]=ligne
    return resultat
end

local function zoneStaff()
    local m=LPMod and LPMod.Panneau
    local a=LPMod and LPMod.Acces
    if m and a and a.consultations and IsValid(m.fond) and IsValid(m.zone)
        and m.PageActuelle()=="consultations" and LPMod.Peut(LocalPlayer(),a.panel)
        and LPMod.Peut(LocalPlayer(),a.consultations) then return m.zone end
end

local function fenetre(titre,statut)
    fermer()
    style()
    toast=nil
    local f=vgui.Create("EditablePanel")
    cadre=f
    f:SetSize(ScrW(),ScrH())
    f:MakePopup()
    local w,h=S(680),math.min(S(760),ScrH()-S(36))
    local x,y,haut=math.floor((ScrW()-w)/2),math.floor((ScrH()-h)/2),S(76)
    f:SetAlpha(0)
    f:AlphaTo(255,0.2,0)
    f.Paint=function(_,l,m)
        draw.RoundedBox(0,0,0,l,m,Color(2,7,18,217))
        draw.RoundedBox(S(23),x-1,y-1,w+2,h+2,bord)
        draw.RoundedBox(S(22),x,y,w,h,marine)
        if not logo:IsError() then
            surface.SetMaterial(logo)
            surface.SetDrawColor(255,255,255,255)
            surface.DrawTexturedRect(x+S(32),y+S(12),S(22),S(38))
        end
        texte("LIBERTY PARIS   /   "..titre,"Petit",x+S(68),y+S(32),orFin)
        draw.RoundedBox(0,x+S(32),y+S(60),w-S(64),1,bord)
        if statut then texte(statut(),"Petit",x+w-S(32),y+S(32),gris,TEXT_ALIGN_RIGHT) end
    end
    local sc=vgui.Create("DScrollPanel",f)
    sc:SetPos(x+S(32),y+haut)
    sc:SetSize(w-S(64),h-haut-S(98))
    local bar=sc:GetVBar()
    bar:SetWide(S(7))
    bar:SetHideButtons(true)
    bar.Paint=function() end
    bar.btnGrip.Paint=function(self,l,m) draw.RoundedBox(3,0,0,l,m,self:IsHovered() and orFin or gris) end
    local largeur=w-S(82)
    local pos=0
    local function bloc(hauteur,espace)
        local p=vgui.Create("DPanel",sc)
        p:SetPos(0,pos)
        p:SetSize(largeur,hauteur)
        p.Paint=function() end
        pos=pos+hauteur+S(espace or 10)
        return p
    end
    local function paragraphe(v,font,col)
        font=font or "Texte"
        local a=lignes(v,font,largeur-S(4))
        local pas=font=="Titre" and S(39) or S(26)
        local p=bloc(#a*pas)
        p.Paint=function()
            for i,ligne in ipairs(a) do texte(ligne,font,0,(i-0.5)*pas,col or blanc) end
        end
    end
    local function champ(aide,hauteur,valeur)
        local p=bloc(S(hauteur))
        p.Paint=function(_,l,m) draw.RoundedBox(S(10),0,0,l,m,carte) end
        local e=vgui.Create("DTextEntry",p)
        e:SetPos(S(12),S(5))
        e:SetSize(largeur-S(24),S(hauteur-10))
        e:SetDrawLanguageID(false)
        e:SetMultiline(hauteur>55)
        e:SetFont("LPCoTexte")
        e:SetDrawBackground(false)
        e:SetTextColor(blanc)
        e:SetCursorColor(orFin)
        e:SetHighlightColor(bord)
        e:SetPlaceholderText(aide)
        e:SetText(valeur or "")
        return e
    end
    local function pied(g,l,v,action,fort)
        -- La hauteur suit le contenu jusqu’au seuil de défilement.
        h=math.min(h,haut+pos+S(84))
        y=math.floor((ScrH()-h)/2)
        sc:SetPos(x+S(32),y+haut)
        sc:SetTall(h-haut-S(84))
        local unite=(w-S(64))/730
        return bouton(f,x+S(32)+math.floor(g*unite),y+h-S(66),math.floor(l*unite),S(44),v,action,fort)
    end
    f.PaintOver=function()
        if toast and SysTime()<finToast then
            draw.RoundedBox(S(10),x+S(20),y+h-S(143),w-S(40),S(46),orFin)
            texte(toast,"Petit",x+w/2,y+h-S(120),marine,TEXT_ALIGN_CENTER)
        end
    end
    return bloc,paragraphe,champ,pied,largeur
end

-- Le navigateur ne reçoit qu'une balise image, jamais le contenu HTML d'une source.
local function chargerPhoto(voile,url,x,y,w,h)
    if not liens.domaine(url) then return end
    local image=vgui.Create("DHTML",voile)
    image:SetPos(x,y)
    image:SetSize(w,h)
    image:SetAllowLua(false)
    image:SetMouseInputEnabled(false)
    image:SetKeyboardInputEnabled(false)
    local src=url:gsub("&","&amp;")
    image:SetHTML([[<!doctype html><meta charset="utf-8"><meta name="referrer" content="no-referrer">
        <meta http-equiv="Content-Security-Policy" content="default-src 'none'; img-src https:; style-src 'unsafe-inline'">
        <style>body{margin:0;background:#070f21;color:#f5f1e7;text-align:center;font:16px sans-serif}
        img{width:100%;height:100vh;object-fit:contain;display:block}</style>
        <img alt="Photo indisponible. Essaie le lien dans le navigateur." src="]]..src..[[">]])
end

local function afficherPhoto(url)
    if not IsValid(cadre) or not liens.domaine(url) then return end
    local w,h=cadre:GetWide(),cadre:GetTall()
    local voile=vgui.Create("DPanel",cadre)
    voile:SetSize(w,h)
    voile:SetZPos(1000)
    voile:SetMouseInputEnabled(true)
    voile.Paint=function(_,l,m)
        draw.RoundedBox(0,0,0,l,m,marine)
        texte("Photo  ·  "..liens.domaine(url),"Fort",S(24),S(30),blanc)
    end
    chargerPhoto(voile,url,S(24),S(60),w-S(48),h-S(144))
    bouton(voile,S(24),h-S(66),S(252),S(42),"Ouvrir dans le navigateur",function() gui.OpenURL(url) end)
    bouton(voile,w-S(176),h-S(66),S(152),S(42),"Fermer",function() voile:Remove() end,true)
end

local function contexte(d,bloc,para,w)
    if d.commentaire and d.commentaire~="" then
        para("Description","Petit",orFin)
        for ligne in d.commentaire:gmatch("[^\r\n]+") do para(ligne,"Texte",blanc) end
    end
    for _,k in ipairs({"photos","sources"}) do
        for i,url in ipairs(d[k] or {}) do
            local domaine=liens.domaine(url)
            if domaine then
                local photo=k=="photos"
                local titre=(photo and "Voir la photo " or "Source ")..i.."   ·   "..domaine
                local a=lignes(titre,"Petit",w-S(44))
                local p=bloc(S(18+22*#a),6)
                local b=bouton(p,0,0,w,p:GetTall(),"",function()
                    if photo then afficherPhoto(url) else gui.OpenURL(url) end
                end)
                b:SetTooltip(url)
                b.Paint=function(self,l,h)
                    draw.RoundedBox(S(9),0,0,l,h,self:IsHovered() and bord or carte)
                    for j,v in ipairs(a) do texte(v,"Petit",S(12),S(9+22*(j-0.5)),orFin) end
                    texte("›","Fort",l-S(14),h/2,blanc,TEXT_ALIGN_RIGHT)
                end
            end
        end
    end
end

local function repondre(d,test)
    local o=d.regles or {}
    local mode=o.format or d.genre
    local serie=mode=="serie"
    local multiple=mode=="multiple" or mode=="rang"
    local etape=1
    local selection,ordre={},{}
    for i=1,#d.choix do ordre[i]=i end
    if o.aleatoire then
        for i=#ordre,2,-1 do
            local j=math.random(i)
            ordre[i],ordre[j]=ordre[j],ordre[i]
        end
    end
    local special,commentaire,sans,photosActives
    local function rendre()
        local nb=serie and #o.questions or 1
        local bloc,para,champ,pied,w=fenetre(test and "APERÇU" or "VOTRE AVIS",function()
            if serie then return etape.." / "..nb end
            return o.facultatif and "Facultatif" or "Une réponse par compte"
        end)
        para(d.titre,"Section")
        if etape==1 then contexte(d,bloc,para,w) end
        local saisie
        if d.genre=="suggestion" then
            para("Propose une idée ou indique que tu n’en as pas.","Texte",gris)
            saisie=champ("Ton idée en quelques phrases…",130)
            local p=bloc(S(44))
            local b=bouton(p,0,0,w,p:GetTall(),"Je n’ai pas de suggestion",function()
                sans=not sans
                saisie:SetEnabled(not sans)
                saisie:SetAlpha(sans and 75 or 255)
            end)
            b.actif=function() return sans end
        else
            if serie then
                local barre=bloc(S(4))
                barre.Paint=function(_,l,h)
                    draw.RoundedBox(2,0,0,l,h,bord)
                    draw.RoundedBox(2,0,0,l*etape/nb,h,orFin)
                end
                para(o.questions[etape],"Fort",orFin)
            end
            para(mode=="rang" and "Classe tout par ordre de préférence. Reclique pour retirer." or
                mode=="multiple" and ("Choisis jusqu’à "..o.maximum.." réponses.") or
                mode=="etoiles" and "Combien d’étoiles donnes-tu ?" or
                mode=="note" and "Donne une note sur 10." or "Choisis une réponse.","Texte",gris)
            local function choisir(i)
                special=nil
                if multiple then
                    local index=F.index(selection,i)
                    if index then table.remove(selection,index)
                    elseif #selection<(o.maximum or #d.choix) then selection[#selection+1]=i
                    else signaler("Retire un choix pour en sélectionner un autre.") end
                else selection[etape]=i end
            end
            if mode=="image" then
                local p=bloc(S(40))
                bouton(p,0,0,w,p:GetTall(),photosActives and "Masquer les photos" or "Afficher les photos · contenu externe",function()
                    photosActives=not photosActives
                    rendre()
                end)
            end
            local court=mode=="etoiles" or mode=="note" or mode=="avis" or mode=="oui"
            local rangee=court and bloc(S(mode=="avis" and 76 or 54))
            local largeur=math.floor((w-S(6)*(#ordre-1))/math.max(1,#ordre))
            for j,i in ipairs(ordre) do
                local v=d.choix[i]
                local a=lignes(v,"Fort",w-S(88))
                local photo=mode=="image" and o.illustrations[i]
                local espace=photo and photosActives and S(136) or 0
                local p=rangee or bloc(S(18+26*#a)+espace,6)
                if espace>0 then chargerPhoto(p,photo.photo,0,0,w,espace-S(4)) end
                local b=bouton(p,court and (j-1)*(largeur+S(6)) or 0,espace,court and largeur or w,p:GetTall()-espace,"",function() choisir(i) end)
                b.Paint=function(self,l,h)
                    local rang=multiple and F.index(selection,i)
                    local actif=not special and (rang or (not multiple and selection[etape]==i))
                    local c=actif and marine or blanc
                    draw.RoundedBox(S(10),0,0,l,h,actif and orFin or (self:IsHovered() and bord or carte))
                    if court then
                        if mode=="avis" then
                            local cx,cy=l/2,S(24)
                            draw.RoundedBox(S(16),cx-S(16),cy-S(16),S(32),S(32),actif and marine or orFin)
                            local couleur=actif and orFin or marine
                            for _,x in ipairs({-5,5}) do draw.RoundedBox(2,cx+S(x-1),cy-S(6),S(3),S(3),couleur) end
                            surface.SetDrawColor(couleur)
                            for x=-7,6 do
                                local function y(t) return cy+S(5+(i-3)*(1-t*t/49)*2) end
                                surface.DrawLine(cx+S(x),y(x),cx+S(x+1),y(x+1))
                            end
                            texte(v,"Petit",l/2,h-S(17),c,TEXT_ALIGN_CENTER)
                        elseif mode=="etoiles" then
                            if LPHud and LPHud.Icone then LPHud.Icone("star",l/2-S(12),h/2,S(18),{c.r,c.g,c.b}) end
                            texte(i,"Fort",l/2+S(10),h/2,c,TEXT_ALIGN_CENTER)
                        else texte(v,"Fort",l/2,h/2,c,TEXT_ALIGN_CENTER) end
                    else
                        draw.RoundedBox(S(14),S(13),h/2-S(14),S(28),S(28),actif and marine or bord)
                        texte(mode=="rang" and (rang or "–") or j,"Petit",S(27),h/2,actif and orFin or blanc,TEXT_ALIGN_CENTER)
                        for k,str in ipairs(a) do texte(str,"Fort",S(55),S(9+26*(k-0.5)),c) end
                    end
                end
                if mode=="image" then
                    local image=o.illustrations[i]
                    if image.description and image.description~="" then para(image.description,"Petit",gris) end
                    contexte({photos={image.photo},sources={image.source}},bloc,para,w)
                end
            end
            local function alternative(n,label)
                local p=bloc(S(40),6)
                local b=bouton(p,0,0,w,p:GetTall(),label,function()
                    special=n
                    selection={}
                end)
                b.actif=function() return special==n end
            end
            if d.voteBlanc then alternative(0,"Voter blanc") end
            if o.sansAvis then alternative(255,"Sans avis") end
            if o.avis and etape==nb then
                saisie=champ("Commentaire facultatif · réservé au staff",82,commentaire)
                saisie:SetUpdateOnType(true)
                saisie.OnValueChange=function(_,v) commentaire=v end
            end
        end
        if saisie then
            local compteur=bloc(S(20))
            compteur.Paint=function(_,l,h)
                local n=utf8.len(saisie:GetValue()) or 0
                local limite=d.genre=="suggestion" and 500 or 300
                texte(n.." / "..limite,"Petit",l,h/2,n>limite and orFin or gris,TEXT_ALIGN_RIGHT)
            end
        end
        para(o.nominatif and "Ton compte est visible par le staff." or "Ton identité est masquée dans le bilan.","Petit",gris)
        local function fermerTest()
            fermer()
            test()
        end
        local x=0
        if test or o.facultatif then
            pied(0,160,test and "Retour" or "Passer",function()
                if test then fermerTest() else requete("passer",{id=d.id}) end
            end)
            x=170
        end
        if etape>1 then
            pied(x,155,"Précédent",function()
                if saisie then commentaire=saisie:GetValue() end
                special=nil
                etape=etape-1
                rendre()
            end)
            x=x+165
        end
        local valider=pied(x,730-x,"Valider ma réponse",function()
            local v=saisie and string.Trim(saisie:GetValue()) or ""
            if d.genre=="suggestion" then
                if not sans and (v=="" or (utf8.len(v) or 501)>500) then return signaler("Écris ton idée ou choisis de ne rien proposer.") end
            elseif not special then
                if not selection[etape] then return signaler("Choisis une réponse.") end
                if mode=="rang" and #selection~=#d.choix then return signaler("Classe toutes les propositions.") end
                if etape<nb then etape=etape+1 rendre() return end
            end
            if o.avis and (utf8.len(v) or 301)>300 then return signaler("Ton commentaire dépasse 300 caractères.") end
            if test then fermerTest() signaler("Test terminé. Aucune réponse enregistrée.") return end
            if attente and SysTime()<attente then return end
            attente=SysTime()+0.5
            requete("vote",{id=d.id,numero=special or selection[1],selection=selection,
                texte=d.genre=="suggestion" and not sans and v or "",commentaire=o.avis and v or nil,sans=sans})
        end,true)
        valider.Think=function(self)
            self.nom=etape<nb and not special and "Suivant" or test and "Terminer le test" or "Valider ma réponse"
        end
        if not test and etape==1 then
            local f=cadre
            local paint=f.PaintOver
            f.PaintOver=function(self)
                if self:GetAlpha()>200 and not gui.IsGameUIVisible() and courant==d then
                    requete("affiche",{id=d.id})
                    self.PaintOver=paint
                end
                paint(self)
            end
        end
    end
    rendre()
end

local function bilan(d,bloc,para,w)
    para(d.titre,"Section")
    contexte(d,bloc,para,w)
    if d.decision and d.decision~="" then para(d.decision,"Fort",vert) end
    if d.resume and d.resume~="" then para(d.resume,"Texte") end
    local total=bloc(S(24))
    total.Paint=function(_,l,h)
        local n=(d.stats or d).total
        texte(n..(n>1 and " réponses" or " réponse"),"Petit",0,h/2,orFin)
    end
    local o=d.regles or {}
    if o.format=="rang" then para("Points par rang · le premier reçoit "..#d.choix.." points, le dernier un point.","Petit",gris) end
    local debut=SysTime()
    local function barre(label,valeur,accent,points)
        local a=lignes(label,"Texte",w-S(155))
        local p=bloc(S(28+24*#a),6)
        p.Paint=function(_,l,h)
            local resultat=d.stats or d
            local n=valeur(resultat)
            local ratio=n/math.max(1,resultat.total*(points or 1))
            draw.RoundedBox(S(10),0,0,l,h,carte)
            for j,str in ipairs(a) do texte(str,"Texte",S(14),S(8+(j-0.5)*24),blanc) end
            texte((string.format("%d   ·   %.1f %%",n,ratio*100):gsub("%.",",")),"Petit",l-S(14),S(20),accent,TEXT_ALIGN_RIGHT)
            draw.RoundedBox(3,S(14),h-S(11),l-S(28),S(4),bord)
            if n>0 then draw.RoundedBox(3,S(14),h-S(11),(l-S(28))*ratio*math.min(1,(SysTime()-debut)*3),S(4),accent) end
        end
    end
    if d.genre=="suggestion" then
        barre("Avec une idée",function(r) return r.total-r.sans end,vert)
        barre("Sans suggestion",function(r) return r.sans end,gris)
        return
    end
    for i,comptes in ipairs(d.groupes or {d.comptes}) do
        if o.format=="serie" then para(o.questions[i],"Fort") end
        local function groupe(resultat) return resultat.groupes and resultat.groupes[i] or resultat.comptes end
        local tete=bloc(S(20))
        tete.Paint=function(_,l,h)
            local max,nom=0,nil
            for j,n in ipairs(groupe(d.stats or d)) do
                if n>max then max,nom=n,d.choix[j] elseif n==max then nom=nil end
            end
            local label=nom and "En tête · "..nom or (max>0 and "Égalité en tête" or "Aucun choix exprimé")
            if LPHud and LPHud.Couper then label=LPHud.Couper(label,police("Petit"),l) end
            texte(label,"Petit",0,h/2,vert)
        end
        for j,v in ipairs(d.choix) do
            barre(v,function(r) return groupe(r)[j] end,orFin,o.format=="rang" and #d.choix or 1)
        end
    end
    if d.voteBlanc then barre("Vote blanc",function(r) return r.blancs or 0 end,gris) end
    if o.sansAvis then barre("Sans avis",function(r) return r.neutres or 0 end,gris) end
end

local function public(d)
    local bloc,para,_,pied,w=fenetre("RÉSULTATS")
    bilan(d,bloc,para,w)
    if d.action=="lecture" then
        pied(0,730,"Fermer",function() courant=nil fermer() end,true)
        return
    end
    pied(0,730,"Continuer",function() requete("suivant",{id=d.id}) end,true)
    local f=cadre
    local messages=f.PaintOver
    f.PaintOver=function(self)
        if self:GetAlpha()>200 and not gui.IsGameUIVisible() and courant==d then
            requete("vu",{id=d.id})
            self.PaintOver=messages
        end
    end
end

local communaute=include("lp_consultations/cl_communaute.lua")(requete)
local staff=include("lp_consultations/cl_staff.lua")({
    test=repondre,S=S,police=police,texte=texte,lignes=lignes,bouton=bouton,requete=requete,signaler=signaler,bilan=bilan,contexte=contexte,
    monter=function()
        local zone=zoneStaff()
        if not zone or courant then return end
        local ouverture=not pageStaff or not IsValid(cadre)
        fermer()
        style(zone)
        toast=nil
        local f=vgui.Create("EditablePanel",zone)
        cadre,pageStaff=f,true
        local w,h=zone:GetWide(),zone:GetTall()
        f:SetSize(w,h)
        if ouverture then
            f:SetAlpha(0)
            f:AlphaTo(255,0.14,0)
        end
        f.PaintOver=function()
            if toast and SysTime()<finToast then
                draw.RoundedBox(S(10),S(28),h-S(136),w-S(56),S(47),orFin)
                texte(toast,"Petit",w/2,h-S(113),marine,TEXT_ALIGN_CENTER)
            end
        end
        return f,w,h
    end
})

local function afficher()
    if courant then
        if courant.action=="repondre" then repondre(courant) else public(courant) end
    else
        fermer()
        if zoneStaff() then staff.liste() end
    end
end

net.Receive(canal,function()
    local d=util.JSONToTable(net.ReadString())
    if not d then return end
    if d.action=="erreur" or d.action=="confirmation" then signaler(d.message) return end
    if d.action=="communaute" then communaute(d) return end
    if d.action=="lecture" and courant then return end
    if d.action=="liste" or d.action=="detail" or d.action=="idees" or d.action=="draft"
        or d.action=="historique" or d.action=="stats" or d.action=="comparaison" then
        if not courant and zoneStaff() then staff.gestion(d) end
        return
    end
    if d.action=="fermer" then
        if not courant then return end
        courant=nil
    else
        courant=d
        d.expire=SysTime()+(d.restant or 0)
    end
    attente=nil
    afficher()
end)

hook.Add("InitPostEntity",canal,function() requete("pret") end)
hook.Add("OnReloaded",canal,function() requete("pret") end)
hook.Add("Think",canal,function()
    if pageStaff and not zoneStaff() then
        pageStaff=nil
        if not courant then fermer() end
    end
    if courant and not IsValid(cadre) then afficher() end
    if not courant or not IsValid(cadre) then return end
    local masquer=(LPReconnexionVisible and LPReconnexionVisible()) or LPPerso and IsValid(LPPerso.Ecran) or (LPReboot and LPReboot.Finale and LPReboot.Finale()~=nil)
    if cadre:IsVisible()==(masquer==true) then cadre:SetVisible(not masquer) end
end)

-- lp_consultations peut être chargé avant lp_moderation.
local function inscrire()
    local m=LPMod and LPMod.Panneau
    local a=LPMod and LPMod.Acces
    if not m or not a or not a.consultations then return end
    m.PagesExtra=m.PagesExtra or {}
    local page={id="consultations",titre="Consultations",icone="chat",acces=a.consultations}
    page.construire=function()
        if not courant and zoneStaff() then staff.liste(1,"toutes") end
    end
    for i,ancienne in ipairs(m.PagesExtra) do
        if ancienne.id==page.id then m.PagesExtra[i]=page return end
    end
    table.insert(m.PagesExtra,page)
end
hook.Add("InitPostEntity",canal..".F6",inscrire)
hook.Add("OnReloaded",canal..".F6",inscrire)
inscrire()

