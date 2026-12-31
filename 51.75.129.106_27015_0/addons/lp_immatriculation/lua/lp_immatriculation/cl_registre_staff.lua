-- oink.industries
-- lua source: addons/lp_immatriculation/lua/lp_immatriculation/cl_registre_staff.lua
-- F6 · Immatriculations. La page conserve la recherche quand on consulte l'agent.
return function(ui)
    local I,H=LPImmat,LPHud
    local texte,bouton,couper=ui.texte,ui.bouton,ui.couper
    local fond,bord,clair,ivoire,doux,orLP=ui.fond,ui.bord,ui.clair,ui.ivoire,ui.doux,ui.orLP
    local vert,ambre=ui.vert,ui.ambre
    local courant,numero,prochaine=nil,0,0
    local filtres={"Tous","Personnels","Service","Falsifiés","Sans plaque","Fourrière"}

    local function actif(p)
        return IsValid(p) and not p.bloque and p==courant and IsValid(LPMod.Panneau.fond)
            and LPMod.Panneau.PageActuelle()=="immatriculations" and I.Staff(LocalPlayer())
    end

    local function afficherNumero(v,x,y)
        local numero=v.fausse or v.plaque
        if numero then ui.plaque(numero,x,y) return end
        draw.RoundedBox(6,x,y,142,32,bord)
        texte("Sans plaque","Petit",x+71,y+16,doux,1)
    end

    local function fiche(p,v)
        if not actif(p) then return end
        local vin=not v.service and I.VIN(v.id)
        local ref=(v.service and "SV-" or "VP-")..v.id
        local f=ui.cadre(v.modele,"card",914,506,"REGISTRE   /   "..ref,orLP)
        f.Think=function(self) if not actif(p) then self:Remove() end end
        local w,h=f:GetSize()
        local x=math.floor(w*0.46)
        local vue=LPGarage.ApercuVehicule(f)
        vue:SetPos(20,96)
        vue:SetSize(x-36,h-172)
        vue:Charger(v.classe,v.rvb)
        local lignes={
            {v.service and "Affectation" or "Propriétaire",v.nom.."  ·  #"..v.perso},
            {"SteamID64",v.sid},
            {vin and "VIN" or "Service",vin or v.service},
            {"Couleur",v.couleur},
            {"Situation",v.etat..(v.entite and "  ·  Entité #"..v.entite or ""),v.entite and vert},
            {"Conducteur",v.conducteur or "—"},
            {"Carte grise",v.document},
        }
        if not v.service then
            lignes[#lignes+1]={"Achat",v.achat or "Non renseigné"}
            if v.fausse then lignes[#lignes+1]={"Faux document",v.faux and "Oui" or "Non",ambre} end
        end
        local pas=(h-250)/#lignes
        f.contenu=function()
            draw.RoundedBox(12,x,96,w-x-20,h-172,clair)
            texte(v.fausse and "Plaque affichée" or v.service and "Plaque de service" or v.interne and "Numéro du garage" or "Plaque officielle",
                "Petit",x+14,115,v.fausse and ambre or doux)
            afficherNumero(v,x+14,130)
            if v.fausse then
                texte("Officielle","Petit",w-36,115,doux,2)
                texte(v.plaque or "—","Texte",w-36,146,ivoire,2)
            else
                texte(ref,"Petit",w-36,146,doux,2)
            end
            for i,l in ipairs(lignes) do
                local y=169+(i-0.5)*pas
                texte(l[1],"Petit",x+14,y,doux)
                texte(couper(l[2],"Texte",w-x-164),"Texte",w-36,y,l[3] or ivoire,2)
            end
        end
        local actions={}
        local function copie(label,valeur)
            if not valeur then return end
            actions[#actions+1]={label,function()
                SetClipboardText(valeur)
                H.Notifier(valeur.." copié.",4,2)
            end}
        end
        copie(v.interne and "Copier le numéro" or "Copier la plaque",v.fausse or v.plaque)
        if v.fausse then copie("Copier l’officielle",v.plaque) end
        copie("Copier le VIN",vin)
        copie("SteamID64",v.sid)
        actions[#actions+1]={"Fiche joueur",function()
            f:Remove()
            LPMod.Panneau.FicheSid(v.sid,v.nom)
        end}
        local bw=math.floor((w-40-8*(#actions-1))/#actions)
        for i,a in ipairs(actions) do
            bouton(f,bw,a[1],a[2],i==#actions):SetPos(20+(i-1)*(bw+8),h-56)
        end
        f:SetTooltip(v.modele.."  ·  "..v.classe.."\n"..v.nom.."  ·  "..v.sid)
    end

    local function ligne(p,v)
        local b=p.liste:Add("DButton")
        b:Dock(TOP)
        b:DockMargin(0,0,0,6)
        b:SetTall(76)
        b:SetText("")
        b:SetCursor("hand")
        local identite=v.service and "Service · "..v.service or I.VIN(v.id)
        local detail=v.fausse and ("Officielle  "..(v.plaque or "—")) or v.service and "Service" or v.interne and "N° garage" or "Personnel"
        b:SetTooltip(v.modele.."  ·  "..v.couleur.."  ·  "..identite.."\n"..v.nom.."  ·  #"..v.perso.."  ·  "..v.sid.."\n"..v.etat.."  ·  "..v.document)
        b.Paint=function(self,w,h)
            draw.RoundedBox(10,0,0,w,h,self:IsHovered() and ui.survol or clair)
            afficherNumero(v,14,12)
            texte(detail,"Petit",85,58,v.fausse and ambre or doux,1)
            local large=w>=735
            local fin=w-(large and 186 or 44)
            local milieu=174+math.floor((fin-174)*0.54)
            local teinte=v.rvb
            if teinte then
                draw.RoundedBox(6,174,18,12,12,Color(teinte[1],teinte[2],teinte[3]))
            end
            local x=teinte and 193 or 174
            texte(couper(v.modele,"Texte",math.max(1,milieu-x-10)),"Texte",x,24,ivoire)
            texte(couper(identite,"Petit",math.max(1,milieu-184)),"Petit",174,51,doux)
            texte(couper(v.nom,"Texte",math.max(1,fin-milieu-6)),"Texte",milieu,24,ivoire)
            local couleur=v.entite and vert or v.etat=="En fourrière" and ambre or doux
            texte(couper("#"..v.perso.."  ·  "..(large and v.sid or v.etat),"Petit",math.max(1,fin-milieu-6)),
                "Petit",milieu,51,large and doux or couleur)
            if large then
                texte(v.etat,"Petit",w-45,24,couleur,2)
                texte(v.fausse and "Fausse plaque" or "Voir la fiche","Petit",w-45,51,v.fausse and ambre or doux,2)
            end
            ui.icone("arrow",w-22,h/2,16,self:IsHovered() and orLP or doux)
        end
        b.DoClick=function() fiche(p,v) end
    end

    local function demander(p,page,delai)
        numero=(numero+1)%16777216
        p.numero,p.page,p.attente=numero,page,true
        p.info="Chargement du registre…"
        p.liste:GetCanvas():Clear()
        p.liste:GetVBar():SetScroll(0)
        local n=numero
        timer.Simple(math.max(delai or 0,prochaine-RealTime()),function()
            if not actif(p) or p.numero~=n then return end
            local q=string.Trim(p.champ:GetValue())
            if #q>96 then
                p.info,p.attente="Recherche trop longue. Précise le numéro ou le nom.",false
                return
            end
            prochaine=RealTime()+0.32
            net.Start("LPImmat.RegistreStaff")
            net.WriteUInt(n,24)
            net.WriteUInt(p.filtre,3)
            net.WriteUInt(page,24)
            net.WriteString(q)
            net.SendToServer()
            timer.Simple(6,function()
                if actif(p) and p.numero==n and p.attente then
                    p.info,p.attente="Pas de réponse. Clique sur Actualiser.",false
                end
            end)
        end)
    end

    function ui.pages.registreStaff(d)
        local p=courant
        if not actif(p) or p.numero~=d.numero then return end
        p.attente=false
        if d.erreur then p.info=d.erreur return end
        p.donnees,p.page=d,d.page
        p.info=#d.vehicules==0 and "Aucun véhicule trouvé. Modifie la recherche ou le filtre." or nil
        for _,v in ipairs(d.vehicules) do ligne(p,v) end
        p.liste:GetCanvas():InvalidateLayout(true)
        if p.agent then ui.agent(p.accueil,d) end
    end

    return function(zone)
        local p=vgui.Create("DPanel",zone)
        courant=p
        p:Dock(FILL)
        p:DockMargin(24,18,24,16)
        p:SetPaintBackground(false)
        p.filtre=1
        local barre=vgui.Create("DPanel",p)
        barre:Dock(TOP)
        barre:SetTall(36)
        barre:DockMargin(0,0,0,14)
        barre:SetPaintBackground(false)
        local liste=vgui.Create("DPanel",p)
        liste:Dock(FILL)
        liste:SetPaintBackground(false)
        p.accueil=vgui.Create("DScrollPanel",p)
        p.accueil:Dock(FILL)
        p.accueil:SetVisible(false)
        H.StyliserListe(p.accueil)
        for i,nom in ipairs({"Registre","Agent d’accueil"}) do
            local agent=i==2
            local b=bouton(barre,140,nom,function()
                if agent==p.agent then return end
                p.agent=agent
                liste:SetVisible(not agent)
                p.accueil:SetVisible(agent)
                p:InvalidateLayout(true)
                if agent then ui.agent(p.accueil,p.donnees or {}) end
            end)
            b:Dock(LEFT)
            b:DockMargin(0,0,6,0)
            b.Paint=function(self,w,h)
                local choisi=p.agent==agent
                draw.RoundedBox(8,0,0,w,h,choisi and orLP or self:IsHovered() and ui.survol or bord)
                texte(nom,"Petit",w/2,h/2,choisi and fond or ivoire,1)
            end
        end
        p.agent=false
        bouton(barre,106,"Actualiser",function() demander(p,p.page) end):Dock(RIGHT)
        local filtresUI=vgui.Create("DPanel",liste)
        filtresUI:Dock(TOP)
        filtresUI:SetTall(66)
        filtresUI:SetPaintBackground(false)
        local cartes={}
        for i,nom in ipairs(filtres) do
            local b=bouton(filtresUI,80,nom,function()
                if p.filtre~=i then p.filtre=i demander(p,0) end
            end)
            cartes[i]=b
            b.Paint=function(self,w,h)
                local choisi=p.filtre==i
                local couleur=choisi and orLP or ivoire
                draw.RoundedBox(10,0,0,w,h,choisi and bord or self:IsHovered() and ui.survol or clair)
                texte(p.donnees and tostring(p.donnees.totaux[i]) or "…","Titre",w/2,20,couleur,1)
                texte(nom,"Petit",w/2,46,choisi and ivoire or doux,1)
                if choisi then draw.RoundedBox(1,12,h-3,w-24,3,orLP) end
            end
        end
        filtresUI.PerformLayout=function(self,w)
            local n=w<610 and 3 or 6
            local largeur=math.floor((w-(n-1)*8)/n)
            local haut=n==3 and 136 or 66
            if self:GetTall()~=haut then self:SetTall(haut) end
            for i,b in ipairs(cartes) do
                b:SetPos((i-1)%n*(largeur+8),math.floor((i-1)/n)*70)
                b:SetSize(largeur,66)
            end
        end
        local recherche=vgui.Create("DPanel",liste)
        recherche:Dock(TOP)
        recherche:DockMargin(0,12,0,12)
        recherche:SetTall(44)
        recherche.Paint=function(_,w,h)
            draw.RoundedBox(10,0,0,w,h,clair)
            ui.icone("search",23,22,18,orLP)
        end
        local champ=vgui.Create("DTextEntry",recherche)
        p.champ=champ
        champ:Dock(FILL)
        champ:DockMargin(44,4,44,4)
        champ:SetFont("LPImmatCorps")
        champ:SetDrawBackground(false)
        champ:SetTextColor(ivoire)
        champ:SetCursorColor(ivoire)
        champ:SetPlaceholderText("Plaque, modèle, nom RP, #personnage, SteamID64 ou VIN")
        champ:SetUpdateOnType(true)
        champ.OnChange=function() demander(p,0,0.35) end
        champ.OnEnter=function() demander(p,0) end
        local effacer=bouton(recherche,34,nil,function()
            champ:SetText("")
            champ:RequestFocus()
            demander(p,0)
        end)
        recherche.PerformLayout=function(_,w) effacer:SetPos(w-39,5) end
        local bas=vgui.Create("DPanel",liste)
        bas:Dock(BOTTOM)
        bas:DockMargin(0,10,0,0)
        bas:SetTall(34)
        bas.Paint=function(_,w,h)
            if not p.donnees or p.attente then return end
            local n=p.donnees.totaux[p.filtre]
            texte("Page "..(p.page+1).." / "..p.donnees.pages.."    ·    "..n.." véhicule"..(n==1 and "" or "s"),"Petit",w/2,h/2,doux,1)
        end
        local function navigation(nom,sens,cote)
            local b=bouton(bas,104,nom,function()
                local cible=p.page+sens
                if not p.attente and p.donnees and cible>=0 and cible<p.donnees.pages then demander(p,cible) end
            end)
            b:Dock(cote)
            b.Think=function(self)
                local ok=p.donnees and not p.attente and p.page+sens>=0 and p.page+sens<p.donnees.pages
                self:SetEnabled(not not ok)
                self:SetAlpha(ok and 255 or 85)
            end
        end
        navigation("Précédente",-1,LEFT)
        navigation("Suivante",1,RIGHT)
        p.liste=vgui.Create("DScrollPanel",liste)
        p.liste:Dock(FILL)
        H.StyliserListe(p.liste)
        p.liste.Paint=function(_,w,h)
            if p.info then texte(couper(p.info,"Corps",w-20),"Corps",w/2,math.min(60,h/2),doux,1) end
        end
        p.Think=function(self)
            if not I.Staff(LocalPlayer()) and not self.bloque then
                self.bloque=true
                self.donnees=nil
                barre:Remove()
                liste:Remove()
                self.accueil:Remove()
                self.Paint=function(_,w,h) texte("Passe en service puis rouvre Immatriculations.","Corps",w/2,h/2,doux,1) end
            end
        end
        demander(p,0)
    end
end

