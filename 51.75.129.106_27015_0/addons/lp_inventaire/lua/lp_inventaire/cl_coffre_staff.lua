-- oink.industries
-- lua source: addons/lp_inventaire/lua/lp_inventaire/cl_coffre_staff.lua
-- Banque d'armes F6. Les boutons ne transmettent qu'une référence de ligne et une quantité.
local H,M=LPHud,LPMod and LPMod.Panneau
if not H or not M then return end
local S,C,P,L=H.S,H.Config.Couleurs,M.P,M.L
local canal="LPInv.CoffresStaff"
local ticket,attente=0,nil
local function requete(op,ecrire,fn)
    ticket=(ticket+1)%65536
    local id=ticket
    attente=fn
    net.Start(canal)
        net.WriteUInt(id,16)
        net.WriteUInt(op,2)
        ecrire()
    net.SendToServer()
    timer.Simple(12,function()
        if id==ticket and attente then
            attente=nil
            fn({erreur="Le serveur ne répond pas. Actualise avant de réessayer."})
        end
    end)
end
net.Receive(canal,function()
    local id=net.ReadUInt(16)
    if id~=ticket or not attente then return end
    local fn=attente
    attente=nil
    local taille=net.ReadUInt(16)
    local raw=util.Decompress(net.ReadData(taille),250000)
    fn(raw and util.JSONToTable(raw,false,true) or {erreur="Réponse illisible."})
end)

local function cadre(parent,x,y,w,h)
    local p=vgui.Create("EditablePanel",parent)
    p:SetPos(x,y) p:SetSize(w,h)
    return p
end
local function texte(s,font,x,cy,w,c,a)
    H.Texte(H.Couper(s,font,w),font,x,cy-H.Hauteur(font)/2,c,255,a)
end
local function bouton(parent,x,y,w,label,fn,icone,principal)
    local b=M.Bouton(parent)
    b:SetPos(x,y) b:SetSize(w,S(36))
    b.Paint=function(self,pw,ph)
        local actif=not self.inactif
        local survol=actif and self:IsHovered()
        local fond=principal and actif and C.Or or (survol and C.ActifBord or C.Champ)
        local c=principal and actif and C.Marine or (actif and C.Texte or C.TexteDoux)
        H.Boite(0,0,pw,ph,S(10),fond,actif and 255 or 140)
        local s=isfunction(label) and label() or label
        local i=icone and S(22) or 0
        local tw=math.min(H.Largeur(s,P.Bouton),pw-i-S(10))
        if icone then H.Icone(icone,(pw-tw-i)/2+S(7),ph/2,S(14),c) end
        texte(s,P.Bouton,(pw+i)/2,ph/2,pw-i-S(8),c,1)
    end
    b.DoClick=function(self) if not self.inactif then fn() end end
    return b
end
local function liste(parent,x,y,w,h)
    local sc=vgui.Create("DScrollPanel",parent)
    sc:SetPos(x,y) sc:SetSize(w,h)
    M.Defilement(sc)
    return sc
end
local function places(n)
    return n==0 and "Vide" or n.." emplacement"..(n>1 and "s" or "")
end
local function message(p,s)
    local b=cadre(p,0,0,p:GetWide(),p:GetTall())
    b.Paint=function(_,w,h) texte(s,P.Nom,w/2,h/2,w-S(20),C.TexteGris,1) end
end
local function preparer(it,index)
    it.index=index
    it.nom=it.lib or LPInv.NomObjet(it)
    local lieu=it.lieu=="main" and "Équipé" or ("Case "..it.k)
    local detail=it.serie and ("N° "..it.serie) or it.kev and (it.kev.." de kevlar")
    it.detail=lieu..(detail and "   ·   "..detail or "")
    it.illegal=LPInv.EstIllegal(it)
end

local function colonne(parent,x,y,w,h,titre,icone,items,compteur,v)
    local fond=cadre(parent,x,y,w,h)
    fond.Paint=function(_,pw,ph)
        H.BoiteBord(0,0,pw,ph,S(14),C.Carte,C.F4Ligne)
        H.Icone(icone,S(24),S(26),S(17),C.Or)
        texte(titre,P.Nom,S(42),S(26),pw-S(146),C.Texte)
        texte(compteur,P.Petit,pw-S(16),S(26),S(104),C.TexteGris,2)
        H.Rect(S(14),S(51),pw-S(28),1,C.F4Ligne)
    end
    local sc=liste(fond,S(10),S(61),w-S(18),h-S(70))
    if #items==0 then
        message(fond,icone=="lock" and "Ce coffre est vide." or "Aucun objet à déposer.")
    end
    for i,it in ipairs(items) do
        local b=M.Bouton(sc)
        b:SetPos(0,(i-1)*S(78)) b:SetSize(sc:GetWide()-S(12),S(71))
        if not v.gestion or it.service then b:SetCursor("arrow") end
        b.Paint=function(self,pw,ph)
            local choix=v.choix==it
            local survol=self:IsHovered() and v.gestion and not it.service
            local couleur=(choix or survol) and C.Actif or C.Champ
            H.BoiteBord(0,0,pw,ph,S(10),couleur,choix and C.Or or couleur)
            H.Boite(S(9),S(9),S(53),S(53),S(9),C.Carte)
            local def=LPInv.Def(it)
            if not (LPInv.Apercu3D and LPInv.Apercu3D(it,S(11),S(11),S(49),S(49),255,self)) then
                LPInv.Icone(def and def.icone or "boite",S(35),ph/2,S(20),def and def.couleur or C.TexteGris,255)
            end
            local tx=S(74)
            local q=it.n>1 and "×"..it.n or ""
            local badge=it.service and "Service" or it.illegal and "Illégal" or ""
            local large=pw-tx-S(14)
            texte(it.nom,P.Nom,tx,S(24),large-H.Largeur(q,P.Nom)-S(6),C.Texte)
            texte(q,P.Nom,pw-S(14),S(24),large,C.Or,2)
            texte(it.detail,P.Petit,tx,S(47),large-H.Largeur(badge,P.Petit)-S(6),C.TexteGris)
            texte(badge,P.Petit,pw-S(14),S(47),large,it.service and C.TexteGris or C.Faim,2)
        end
        b.DoClick=function()
            if v.gestion and not it.service and not v.occupe then v.selection(it) end
        end
    end
    return fond,sc
end

local function page(zone)
    zone:Clear()
    local racine=cadre(zone,S(22),S(16),zone:GetWide()-S(44),zone:GetTall()-S(30))
    local w,h=racine:GetSize()
    local recherche,position="",0
    local annuaire,ouvrir,afficher
    local function erreur(s,fn)
        racine:Clear()
        message(racine,s)
        bouton(racine,0,0,S(126),"Réessayer",fn)
        bouton(racine,S(136),0,S(126),"Tous les coffres",annuaire)
    end
    annuaire=function()
        racine:Clear()
        local barre=cadre(racine,0,0,w,S(44))
        local corps=cadre(racine,0,S(50),w,h-S(88))
        local pied=cadre(racine,0,h-S(30),w,S(30))
        local sc,moi,version
        version=0
        local function charger(delai)
            version=version+1
            local demande=version
            timer.Simple(delai,function()
                if not IsValid(corps) or demande~=version then return end
                corps:Clear()
                message(corps,"Chargement des coffres…")
                requete(0,function() net.WriteString(recherche) end,function(t)
                    if not IsValid(corps) or demande~=version then return end
                    corps:Clear()
                    if t.erreur then return message(corps,t.erreur) end
                    moi=t.moi
                    pied.Paint=function(_,pw,ph)
                        local mode=t.gestion and "Transferts autorisés" or "Consultation seule"
                        texte(mode.."   ·   Accès et transferts enregistrés",P.Petit,0,ph/2,pw-S(140),C.TexteGris)
                        texte("40 résultats maximum",P.Petit,pw,ph/2,S(140),C.TexteGris,2)
                    end
                    if #t.liste==0 then return message(corps,recherche=="" and "Aucun coffre rempli. Recherche un personnage pour faire un dépôt." or "Aucun personnage trouvé.") end
                    sc=liste(corps,0,0,w,corps:GetTall())
                    for i,r in ipairs(t.liste) do
                        local b=M.Bouton(sc)
                        b:SetSize(w-S(14),S(70)) b:SetPos(0,(i-1)*S(78))
                        b.Paint=function(self,pw,ph)
                            local survol=self:IsHovered()
                            H.Boite(0,0,pw,ph,S(11),survol and C.Actif or C.Carte)
                            H.Boite(S(12),S(13),S(44),S(44),S(12),C.Champ)
                            H.Icone("lock",S(34),ph/2,S(18),r.n>0 and C.Or or C.TexteGris)
                            local large=pw-S(240)
                            texte(r.nom..(r.pid==moi and "   ·   Moi" or ""),P.Nom,S(70),S(23),large,C.Texte)
                            local statut=r.actif and "En ligne" or r.connecte~="" and "Autre personnage actif" or "Hors ligne"
                            texte(statut.."   ·   "..r.sid,P.Petit,S(70),S(46),large,r.actif and C.Vert or C.TexteGris)
                            texte(places(r.n),P.Texte,pw-S(44),r.n>0 and S(23) or ph/2,S(130),C.Texte,2)
                            if r.n>0 then
                                local nombre=r.armes or 0
                                texte(nombre.." arme"..(nombre>1 and "s" or ""),P.Petit,pw-S(44),S(46),S(130),C.TexteGris,2)
                            end
                            H.Icone("right",pw-S(21),ph/2,S(14),C.TexteGris)
                        end
                        b.DoClick=function() position=sc:GetVBar():GetScroll() ouvrir(r.pid) end
                        local profil=M.Bouton(b)
                        profil:SetPos(S(12),S(13)) profil:SetSize(S(44),S(44))
                        profil.Paint=function() end
                        M.LierLigneJoueur(profil,r.sid,r.nom)
                        profil.DoClick=b.DoClick
                        b.DoRightClick=profil.DoRightClick
                    end
                    local vue=sc
                    timer.Simple(0,function() if IsValid(vue) then vue:GetVBar():SetScroll(position) end end)
                end)
            end)
        end
        local champ=M.ChampTexte(barre,w-S(264),S(36),"Nom ou SteamID64, même si le coffre est vide",function(q)
            recherche=string.Trim(q) position=0 charger(0.42)
        end)
        if recherche~="" then champ.saisie:SetValue(recherche) end
        bouton(barre,w-S(252),0,S(106),"Actualiser",function() charger(0.32) end)
        bouton(barre,w-S(136),0,S(136),"Mon coffre",function()
            if moi then ouvrir(moi) else H.Notifier("Chargement de ton personnage…",0,2) end
        end,"lock",true)
        charger(0.32)
    end
    ouvrir=function(pid,onglet)
        racine:Clear()
        message(racine,"Ouverture du coffre…")
        requete(1,function() net.WriteUInt(pid,32) end,function(t)
            if not IsValid(racine) then return end
            if t.erreur then return erreur(t.erreur,function() ouvrir(pid) end) end
            afficher(t,onglet)
        end)
    end
    afficher=function(v,onglet,scroll)
        racine:Clear()
        local haut=cadre(racine,0,0,w,S(60))
        local function retour() if not v.occupe then annuaire() end end
        local function actualiser() if not v.occupe then ouvrir(v.pid,onglet) end end
        bouton(haut,0,S(5),S(110),"Coffres",retour,"left")
        bouton(haut,w-S(106),S(5),S(106),"Actualiser",actualiser)
        haut.Paint=function()
            texte(v.nom,P.Nom,S(126),S(14),w-S(250),C.Texte)
            texte(v.sid.."   ·   Personnage #"..v.pid,P.Petit,S(126),S(35),w-S(250),C.TexteGris)
        end
        local coffre,sac,nb={},{},0
        for index,it in ipairs(v.items) do
            preparer(it,index)
            if it.lieu=="coffre" then coffre[#coffre+1]=it
            else
                sac[#sac+1]=it
                if it.lieu=="sac" then nb=nb+1 end
            end
        end
        local compact=v.gestion and w<S(745)
        local y=compact and S(108) or S(60)
        local hauteur=h-y-(v.gestion and S(116) or S(40))
        local largeur=(compact or not v.gestion) and w or math.floor((w-S(14))/2)
        local a,ga=colonne(racine,0,y,largeur,hauteur,"Coffre du joueur","lock",coffre,#coffre.." / "..v.capacite.." cases",v)
        if not v.gestion then
            local bas=cadre(racine,0,h-S(34),w,S(34))
            bas.Paint=function() texte("Consultation seule   ·   Accès enregistré",P.Texte,0,S(17),w,C.TexteGris) end
            return
        end
        local b,gb=colonne(racine,w-largeur,y,largeur,hauteur,"Sur toi","bag",sac,"Sac   "..nb.." / "..v.sac,v)
        if scroll then
            timer.Simple(0,function()
                if IsValid(ga) then ga:GetVBar():SetScroll(scroll[1]) gb:GetVBar():SetScroll(scroll[2]) end
            end)
        end
        if compact then
            local function voir(n)
                if v.occupe then return end
                onglet=n a:SetVisible(n==1) b:SetVisible(n==2)
                v.choix=nil
                if v.selection then v.selection(nil) end
            end
            bouton(racine,0,S(58),w/2-S(5),"Coffre",function() voir(1) end,"lock")
            bouton(racine,w/2+S(5),S(58),w/2-S(5),"Sur toi",function() voir(2) end,"bag")
            voir(onglet or 1)
        end
        local pied=cadre(racine,0,h-S(102),w,S(102))
        local n=1
        local function valider()
            if v.occupe or not v.choix then return end
            v.occupe=true
            local pos={ga:GetVBar():GetScroll(),gb:GetVBar():GetScroll()}
            requete(2,function()
                net.WriteUInt(v.version,32)
                net.WriteUInt(v.choix.index,16)
                net.WriteUInt(n,32)
            end,function(t)
                if not IsValid(pied) then return end
                if t.erreur then
                    v.occupe=false
                    v.selection(nil)
                    v.message,v.refus=t.erreur,true
                    return
                end
                afficher(t,onglet,pos)
            end)
        end
        pied.Paint=function(_,pw,ph)
            H.Boite(0,0,pw,ph,S(12),C.Carte)
            local it=v.choix
            if v.occupe then return texte("Transfert en cours…",P.Nom,pw/2,ph/2,pw-S(30),C.Texte,1) end
            if not it then
                texte(v.message or "Sélectionne un objet",P.Nom,pw/2,S(36),pw-S(30),v.refus and C.Faim or v.message and C.Vert or C.Texte,1)
                texte("Choisis un objet du coffre pour le reprendre, ou un objet sur toi pour le déposer.",P.Texte,pw/2,S(66),pw-S(30),C.TexteGris,1)
                return
            end
            local trajet=it.lieu=="coffre" and (v.nom.."   →   Ton sac") or ("Toi   →   Coffre de "..v.nom)
            texte(trajet,P.Texte,S(16),S(22),pw-S(32),C.TexteGris)
            local pile=it.n>1 and it.lieu~="main"
            texte(it.nom.."  ×"..n,P.Nom,S(16),S(64),pw-S(pile and 402 or 222),C.Texte)
        end
        v.selection=function(it)
            if v.occupe then return end
            pied:Clear()
            v.choix=it
            if not it then return end
            n=it.lieu=="main" and it.n or 1
            if it.n>1 and it.lieu~="main" then
                local x=w-S(370)
                bouton(pied,x,S(46),S(38),"−",function() n=math.max(1,n-1) end)
                bouton(pied,x+S(44),S(46),S(38),"+",function() n=math.min(it.n,n+1) end)
                bouton(pied,x+S(88),S(46),S(76),"Tout",function() n=it.n end)
            end
            bouton(pied,w-S(190),S(46),S(174),it.lieu=="coffre" and "Reprendre sur moi" or "Déposer au coffre",function()
                pied:Clear()
                valider()
            end,it.lieu=="coffre" and "bag" or "lock",true)
        end
    end
    annuaire()
end

M.PagesExtra=M.PagesExtra or {}
local def={id="coffres",titre="Banque d'armes",icone="lock",acces=LPInv.ACCES_COFFRES or "lp_mod_coffres",construire=page}
for i,p in ipairs(M.PagesExtra) do if p.id==def.id then M.PagesExtra[i]=def return end end
M.PagesExtra[#M.PagesExtra+1]=def

