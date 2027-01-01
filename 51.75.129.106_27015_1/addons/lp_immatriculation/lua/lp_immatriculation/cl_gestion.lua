-- oink.industries
-- lua source: addons/lp_immatriculation/lua/lp_immatriculation/cl_gestion.lua
-- Gestion propriétaire depuis G ou le portefeuille. Une seule fenêtre pour toute la démarche.
return function(ui)
local H=LPHud
local texte,icone,couper=ui.texte,ui.icone,ui.couper
local nuit,carte,trait=Color(7,16,35),Color(17,31,56),Color(39,56,85)
local blanc,second,orLP=Color(248,246,237),Color(175,190,214),Color(232,194,118)
local menthe,azur,rose=Color(119,224,184),Color(147,195,255),Color(255,156,145)
local survol,voile=Color(30,48,79),Color(11,23,45)
local police={TitreG=26,NomG=19,LibG=16,InfoG=15}
for nom,n in pairs(police) do
    local gras=nom=="InfoG" and 500 or 700
    surface.CreateFont("LPImmat"..nom,{font=H.Config.Polices[gras] or "Roboto",size=n,weight=gras,extended=true})
end
local options={
    cles={"Prêter les clés","Durée au choix · Rappel à distance","clock",azur},
    double={"Créer un double","Permanent · Reprise en personne (G)","unlock",orLP},
    conducteur={"Ajouter un conducteur","Son nom sur la carte, sans les clés.","user",menthe},
    ensemble={"Conducteur avec clés","Double permanent · Reprise en personne (G)","users",menthe},
    pret={"Prêter la carte grise","Durée au choix · Retour automatique","timer",azur},
    remise={"Confier sans échéance","Retour manuel uniquement","card",azur},
    vente={"Vendre le véhicule","Choisis le prix de vente en euros.","money",orLP},
    don={"Donner le véhicule","Transfert gratuit et définitif.","user",rose}
}
local function bouton(parent,x,y,w,h,fn)
    local b=vgui.Create("DButton",parent)
    b:SetText("") b:SetCursor("hand") b:SetPos(x,y) b:SetSize(w,h)
    b.DoClick=fn
    return b
end
local function commande(parent,x,y,w,label,fn,c)
    local b=bouton(parent,x,y,w,40,fn)
    b.Paint=function(self,bw,bh)
        draw.RoundedBox(9,0,0,bw,bh,c or (self:IsHovered() and survol or trait))
        if c and self:IsHovered() then draw.RoundedBox(9,0,0,bw,bh,Color(255,255,255,38)) end
        texte(label,"LibG",bw/2,bh/2,c and nuit or blanc,1)
    end
    return b
end

local function ouvrir(v,cible)
    local f=ui.cadre("Gérer le véhicule","card",862,616)
    f.vehiculeGere=v
    local w,h=f:GetWide(),f:GetTall()
    local onglet=1
    local contenu,actualiser
    local cles,conducteurs=0,0
    local accueil,destinataires,recap,acces
    local function compter()
        cles,conducteurs=0,0
        for _,a in ipairs(v.partages or {}) do
            if a.cle then cles=cles+1 end
            if a.conducteur then conducteurs=conducteurs+1 end
        end
    end
    compter()
    if cible==nil and not v.depuisVehicule then cible=LocalPlayer():GetEyeTraceNoCursor().Entity end
    local preselection=ui.admissible(cible) and cible or nil
    local initial=preselection and preselection:GetNW2Int("LP_PersoID",0)
    f.Paint=function(_,largeur,haut)
        draw.RoundedBox(18,0,0,largeur,haut,trait)
        draw.RoundedBox(17,1,1,largeur-2,haut-2,nuit)
        ui.plaque(v.plaque,24,26)
        texte("MON VÉHICULE   /   "..(v.sorti and "EN CIRCULATION" or "AU GARAGE"),"Petit",186,26,orLP)
        texte(couper(v.modele,"TitreG",largeur-(largeur>=700 and 430 or 335)),"TitreG",186,52,blanc)
        surface.SetDrawColor(trait)
        surface.DrawRect(24,132,largeur-48,1)
        surface.DrawRect(24,haut-51,largeur-48,1)
        icone("info",33,haut-26,16,orLP)
        local aide=onglet==3 and "Une cession retire tous les accès et change le propriétaire." or
            "Tu restes propriétaire. Tu gardes le contrôle du garage."
        texte(couper(aide,"InfoG",largeur-82),"InfoG",52,haut-26,second)
    end
    if w>=700 then
        commande(f,w-238,21,166,"Mes cartes grises",ui.retour)
    else
        commande(f,w-136,21,68,"Cartes",ui.retour)
    end
    local function page()
        if IsValid(contenu) then contenu:Remove() end
        actualiser=nil
        contenu=vgui.Create("DScrollPanel",f)
        contenu:SetPos(24,148) contenu:SetSize(w-48,h-211)
        H.StyliserListe(contenu)
        local p=contenu:Add("DPanel")
        p.Paint=function() end
        p:SetSize(w-48,h-211)
        local function hauteur(n)
            p:SetTall(n)
            if n>h-211 then p:SetWide(w-48-contenu:GetVBar():GetWide()-6) end
            return p:GetWide()
        end
        return p,hauteur
    end
    local function titre(p,x,y,t,s)
        local a=couper(t,"NomG",p:GetWide()-x-8)
        local b=couper(s,"InfoG",p:GetWide()-x-8)
        p.Paint=function()
            texte(a,"NomG",x,y,blanc)
            texte(b,"InfoG",x,y+24,second)
        end
    end
    local function vide(p,y,symbole,t,s)
        local a=p:Add("DPanel")
        a:SetPos(0,y) a:SetSize(p:GetWide(),176)
        a.Paint=function(_,bw)
            draw.RoundedBox(12,0,0,bw,176,carte)
            draw.RoundedBox(24,bw/2-24,24,48,48,trait)
            icone(symbole,bw/2,48,24,orLP)
            texte(t,"NomG",bw/2,98,blanc,1)
            texte(couper(s,"InfoG",bw-32),"InfoG",bw/2,129,second,1)
        end
    end
    local function retour(p,fn)
        local b=bouton(p,0,2,44,44,fn)
        b:SetTooltip("Retour")
        b.Paint=function(self)
            draw.RoundedBox(10,0,0,44,44,self:IsHovered() and survol or carte)
            icone("left",22,22,20,blanc)
        end
    end

    local function obstacle(mode,j)
        if v.offre then return "Offre en cours · voir Accès accordés." end
        if mode=="cles" and not v.sorti then return "Sors le véhicule pour prêter les clés." end
        if mode=="pret" or mode=="remise" or mode=="don" or mode=="vente" then
            if v.confiee then return "Récupère la carte dans Accès accordés." end
            if v.fausse then return "Retire la fausse plaque." end
        end
        local cle=mode=="double" or mode=="ensemble"
        local inscription=mode=="conducteur" or mode=="ensemble"
        if cle and cles>=8 then return "Les 8 doubles sont attribués." end
        if inscription and conducteurs>=4 then return "Les 4 places sont prises." end
        if not j then return end
        local id=j:GetNW2Int("LP_PersoID",0)
        for _,a in ipairs(v.partages or {}) do
            if a.id==id then
                if a.cle and (cle or mode=="cles") then return "Possède déjà un double" end
                if a.conducteur and inscription then return "Déjà inscrit sur la carte" end
            end
        end
    end

    local function retirerConducteur(a)
        local detail="Son nom ne figurera plus sur la carte grise."
        if a.cle then detail=detail.." Son double restera actif." end
        local revision=v.revision or 0
        H.Confirmer(a.nom.." · "..v.plaque.."\n"..detail,"Retirer de la carte","Retirer",function()
            if not IsValid(f) or revision~=(v.revision or 0) then return end
            net.Start("LPImmat.Echange")
            net.WriteString("retirer_conducteur")
            net.WriteUInt(v.id,32) net.WriteUInt(a.id,32) net.WriteUInt(revision,32)
            net.SendToServer()
        end,"Annuler")
    end

    acces=function()
        local lignes={}
        local function ligne(nom,detail,actions)
            lignes[#lignes+1]={nom,detail,actions}
        end
        if v.offre then
            ligne("Offre en attente","L’autre joueur dispose de 30 secondes.",{{"Annuler l’offre",function() ui.echange("annuler",v.offre) end}})
        end
        if v.confiee then
            local limite=(v.finPret or 0)>0
            ligne(limite and "Carte grise prêtée" or "Carte grise confiée",limite and os.date("Retour automatique le %d/%m à %H:%M",v.finPret) or "Sans échéance · Retour manuel",{{"Récupérer",function() ui.echange("rappeler",v.id) end}})
        end
        for _,pret in ipairs(v.emprunteurs or {}) do
            ligne(pret.nom,"Clés prêtées · Fin le "..os.date("%d/%m à %H:%M",pret.fin),{{"Reprendre les clés",function()
                ui.reprendre("reprendre",v.id,pret.id,pret.fin)
            end}})
        end
        for _,a in ipairs(v.partages or {}) do
            local droits={}
            if a.conducteur then droits[1]={"Retirer de la carte",function() retirerConducteur(a) end} end
            local detail=a.cle and "Double permanent · Vise ce joueur avec G pour le reprendre" or "Conducteur secondaire"
            if a.conducteur and a.cle then detail="Conducteur avec double · Reprise en personne (G)" end
            ligne(a.nom.."   ·   #"..a.id,detail,droits)
        end
        local p,dimension=page()
        local compact=w<735
        local pas=compact and 118 or 84
        local voir=v.carte and not v.confiee
        local dessous=voir and w<610
        local debut=dessous and 116 or 66
        local largeur=dimension(debut+math.max(180,#lignes*pas))
        titre(p,0,13,"Accès accordés",cles.." / 8 doubles permanents     ·     "..conducteurs.." / 4 conducteurs secondaires")
        if voir then
            commande(p,dessous and 0 or largeur-176,dessous and 60 or 6,176,"Voir la carte grise",function()
                ui.voirCarte(v.id)
            end):SetTooltip(v.modele.." · "..v.plaque)
        end
        if #lignes==0 then return vide(p,debut,"lock","Tu es le seul à avoir les clés","Utilise Partager pour donner accès à un autre joueur.") end
        for i,r in ipairs(lignes) do
            local b=p:Add("DPanel")
            b:SetPos(0,debut+(i-1)*pas) b:SetSize(largeur,pas-8)
            local limite=largeur-(compact and 42 or 52+164*#r[3])
            local nom=couper(r[1],"NomG",limite)
            b:SetTooltip(r[1])
            b.Paint=function(_,bw,bh)
                draw.RoundedBox(10,0,0,bw,bh,carte)
                texte(nom,"NomG",18,compact and 19 or 26,blanc)
                texte(couper(r[2],"InfoG",limite),"InfoG",18,compact and 42 or 50,second)
            end
            for k,action in ipairs(r[3]) do
                commande(b,largeur-10-164*(#r[3]-k+1),compact and 60 or 18,156,action[1],action[2])
            end
        end
    end
    recap=function(mode,j)
        if not ui.admissible(j) or obstacle(mode,j) then return destinataires(mode) end
        local perso,uid=j:GetNW2Int("LP_PersoID",0),j:UserID()
        local p,dimension=page()
        local largeur=dimension(374)
        local vente=mode=="vente"
        local cession=vente or mode=="don"
        local couleur=cession and rose or orLP
        retour(p,function() destinataires(mode) end)
        titre(p,58,12,"Vérifie avant d’envoyer","Le joueur pourra accepter ou refuser pendant 30 secondes.")
        local nom=ui.nomProche(j)
        local description=ui.modes[mode][2]
        if mode=="remise" or mode=="pret" then description=description.." La carte indique ton adresse RP." end
        local lignes=H.Lignes(description,"LPImmatLibG",largeur-48,4)
        local details=p:Add("DPanel")
        details:SetPos(0,66) details:SetSize(largeur,183)
        details.Paint=function(_,bw,bh)
            draw.RoundedBox(12,0,0,bw,bh,carte)
            icone(options[mode][3],35,39,24,couleur)
            texte(options[mode][1],"NomG",62,27,couleur)
            texte(couper("Pour "..nom,"LibG",bw-88),"LibG",62,54,blanc)
            surface.SetDrawColor(trait) surface.DrawRect(22,79,bw-44,1)
            for i,s in ipairs(lignes) do texte(s,"LibG",24,102+21*(i-1),second) end
        end
        local champ,duree
        if mode=="pret" or mode=="cles" then
            duree=LPImmat.PretParDefaut
            local choix=LPImmat.DureesPret
            local pas=math.floor((largeur+8)/#choix)
            for i,minutes in ipairs(choix) do
                local option=bouton(p,(i-1)*pas,262,pas-8,44,function() duree=minutes end)
                option.Paint=function(self,bw,bh)
                    local actif=duree==minutes
                    draw.RoundedBox(9,0,0,bw,bh,actif and orLP or self:IsHovered() and survol or trait)
                    texte(LPImmat.LibellePret(minutes),"LibG",bw/2,bh/2,actif and nuit or blanc,1)
                end
            end
        elseif vente then
            champ=vgui.Create("DTextEntry",p)
            champ:SetPos(0,262) champ:SetSize(largeur,44)
            champ:SetFont("LPImmatLibG")
            champ:SetPlaceholderText("Prix de vente en euros · de 1 à 10 000 000")
            champ:SetNumeric(true)
            champ:RequestFocus()
        end
        local function valide()
            return ui.admissible(j) and j:UserID()==uid and j:GetNW2Int("LP_PersoID",0)==perso
        end
        local function prix()
            if not champ then return 0 end
            local s=champ:GetText()
            if s:match("^%d+$") and #s<=8 and tonumber(s)>=1 and tonumber(s)<=10000000 then return tonumber(s) end
        end
        local function envoyer()
            if not valide() then return destinataires(mode) end
            local n=prix()
            if not n then return end
            local function confirmer()
                if not IsValid(f) or not IsValid(p) then return end
                if not valide() then return destinataires(mode) end
                ui.echange(mode,v.id,j,n,perso,duree)
                f:Remove()
            end
            if not cession then return confirmer() end
            H.Confirmer(v.modele.." · "..v.plaque.." → "..nom.."\n"..(vente and ui.montant(n) or "Don gratuit")
                .." · Si le joueur accepte, tu perds le véhicule et tous ses accès sont supprimés.",
                "Cession définitive","Envoyer l’offre",confirmer,"Annuler")
        end
        local b=bouton(p,0,(vente or duree) and 320 or 270,largeur,48,envoyer)
        b.Paint=function(self,bw,bh)
            local n=prix()
            local label=vente and (n and "Proposer la vente pour "..ui.montant(n) or "Saisis un prix entier de 1 à 10 000 000 €")
                or duree and "Proposer un prêt de "..LPImmat.LibellePret(duree)
                or mode=="remise" and "Confier sans échéance"
                or mode=="don" and "Proposer le don gratuit" or "Envoyer la proposition"
            draw.RoundedBox(10,0,0,bw,bh,n and couleur or trait)
            if n and self:IsHovered() then draw.RoundedBox(10,0,0,bw,bh,Color(255,255,255,40)) end
            texte(couper(label,"LibG",bw-18),"LibG",bw/2,bh/2,n and nuit or second,1)
        end
        actualiser=function() if not valide() then destinataires(mode) end end
    end

    destinataires=function(mode)
        local signature
        local function rafraichir()
            local joueurs,ids={},{}
            local pos=LocalPlayer():GetPos()
            for _,j in ipairs(player.GetHumans()) do
                if ui.admissible(j) then
                    joueurs[#joueurs+1]=j
                    ids[#ids+1]=j:UserID().."/"..j:GetNW2Int("LP_PersoID",0)
                end
            end
            local etat=table.concat(ids,",")
            if etat==signature then return end
            signature=etat
            table.sort(joueurs,function(a,b) return a:GetPos():DistToSqr(pos)<b:GetPos():DistToSqr(pos) end)
            local p,dimension=page()
            local largeur=dimension(66+math.max(180,#joueurs*72))
            retour(p,accueil)
            titre(p,58,12,options[mode][1],"Choisis le destinataire parmi les joueurs proches.")
            if #joueurs==0 then
                vide(p,66,"users","Aucun joueur à proximité","Rapprochez-vous à pied. La liste s’actualise automatiquement.")
            end
            for i,j in ipairs(joueurs) do
                local refuse=obstacle(mode,j)
                local nom=ui.nomProche(j)
                local uid=j:UserID()
                local b=bouton(p,0,66+(i-1)*72,largeur,64,function()
                    if not refuse and ui.admissible(j) and j:UserID()==uid then recap(mode,j) end
                end)
                b:SetTooltip(nom)
                if refuse then b:SetCursor("arrow") end
                b.Paint=function(self,bw,bh)
                    draw.RoundedBox(10,0,0,bw,bh,self:IsHovered() and not refuse and survol or carte)
                    icone("user",30,32,21,refuse and second or orLP)
                    texte(couper(nom,"NomG",bw-100),"NomG",56,21,blanc)
                    texte(refuse or "Choisir ce joueur","InfoG",56,44,refuse and rose or second)
                    if not refuse then icone("right",bw-25,32,18,orLP) end
                end
            end
            actualiser=rafraichir
        end
        rafraichir()
    end

    accueil=function()
        if onglet==2 then return acces() end
        local cession=onglet==3
        local p,dimension=page()
        if cession and (v.sorti or v.confiee or v.fausse or v.fourriere) then
            dimension(260)
            titre(p,0,13,"Changer de propriétaire","Le nouveau titulaire recevra sa propre carte grise.")
            return vide(p,66,"lock","Cession indisponible",v.sorti and "Range le véhicule puis ouvre C → Mes cartes grises → Gérer."
                or v.confiee and "Récupère la carte grise dans Accès accordés." or v.fausse and "Retire la fausse plaque." or "Récupère le véhicule en fourrière.")
        end
        local choix=cession and {"vente","don"} or {"cles","double","conducteur","ensemble","pret","remise"}
        local colonnes=w>=752 and 2 or 1
        local largeur=dimension(66+math.ceil(#choix/colonnes)*109)
        local tw=math.floor((largeur-12*(colonnes-1))/colonnes)
        titre(p,0,13,cession and "Changer de propriétaire" or "Que veux-tu partager ?",
            cession and "Vide le coffre avant la cession. La plaque reste identique." or "Choisis une action, puis le joueur qui en bénéficiera.")
        for i,mode in ipairs(choix) do
            local option=options[mode]
            local bloque=obstacle(mode)
            local teinte=bloque and second or option[4]
            local lines=H.Lignes(bloque or option[2],"LPImmatInfoG",tw-102,2)
            if bloque and (mode=="pret" or mode=="remise") then
                lines={couper(option[2],"InfoG",tw-102),couper(bloque,"InfoG",tw-102)}
            end
            local x,y=(i-1)%colonnes*(tw+12),66+math.floor((i-1)/colonnes)*109
            local b=bouton(p,x,y,tw,98,function()
                if bloque then return end
                if ui.admissible(preselection) and preselection:GetNW2Int("LP_PersoID",0)==initial and not obstacle(mode,preselection) then
                    return recap(mode,preselection)
                end
                destinataires(mode)
            end)
            if bloque then b:SetCursor("arrow") b:SetTooltip(bloque) end
            b.Paint=function(self,bw,bh)
                local hover=not bloque and self:IsHovered()
                draw.RoundedBox(12,0,0,bw,bh,hover and teinte or trait)
                draw.RoundedBox(11,1,1,bw-2,bh-2,bloque and voile or hover and survol or carte)
                draw.RoundedBox(11,15,28,42,42,Color(teinte.r,teinte.g,teinte.b,24))
                icone(option[3],36,49,22,teinte)
                texte(couper(option[1],"NomG",bw-102),"NomG",70,31,bloque and second or blanc)
                for k,s in ipairs(lines) do texte(s,"InfoG",70,56+(k-1)*18,second) end
                icone(bloque and "lock" or "right",bw-21,49,16,hover and teinte or second)
            end
        end
    end

    local tw=math.floor((w-48)/3)
    for i,nom in ipairs({"Partager","Accès accordés","Vendre ou donner"}) do
        local b=bouton(f,24+tw*(i-1),82,tw,51,function() onglet=i accueil() end)
        b.Paint=function(self,bw,bh)
            local actif=onglet==i
            if actif or self:IsHovered() then draw.RoundedBox(9,0,0,bw,bh-4,actif and carte or voile) end
            if actif then draw.RoundedBox(1,0,bh-3,bw,3,orLP) end
            texte(nom,"LibG",bw/2,24,actif and orLP or blanc,1)
        end
    end
    function f:ActualiserGestion(d)
        for k,val in pairs(d) do v[k]=val end
        compter()
        onglet=2
        accueil()
    end
    local prochain=0
    f.Think=function()
        for i=#(v.emprunteurs or {}),1,-1 do
            if v.emprunteurs[i].fin<=os.time() then
                table.remove(v.emprunteurs,i)
                if onglet==2 then accueil() end
            end
        end
        if v.confiee and (v.finPret or 0)>0 and v.finPret<=os.time() then
            v.confiee=false
            accueil()
        end
        if actualiser and RealTime()>=prochain then
            prochain=RealTime()+0.6
            actualiser()
        end
    end
    if v.offre then onglet=2 end
    accueil()
end
return ouvrir
end

