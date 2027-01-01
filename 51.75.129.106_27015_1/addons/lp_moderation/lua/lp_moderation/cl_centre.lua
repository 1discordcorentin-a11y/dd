-- oink.industries
-- lua source: addons/lp_moderation/lua/lp_moderation/cl_centre.lua
local H,M,T,F,A=LPHud,LPMod.Panneau,LPMod.Tickets,LPMod.Centre,LPMod.Acces
if not H or not M or not T then return end
local S,C,P,L=H.S,H.Config.Couleurs,M.P,M.L
local function peut(a) return LPMod.Peut(LocalPlayer(),a) end
local function moi() return LocalPlayer():SteamID64() end
local function info(msg) H.Notifier(msg,4,4) end
local function saisie(titre,label,fn,val)
    H.DemanderTexte(titre,label,val or "",function(t) fn(string.Trim(t)) end,nil,"Valider","Annuler")
end
local index,attente=0,{}
local function envoyer(op,d,fn)
    index=(index+1)%65536
    local id=index
    attente[id]=fn
    net.Start("LPMod.Centre") net.WriteString(op) net.WriteUInt(id,16) net.WriteString(util.TableToJSON(d)) net.SendToServer()
    timer.Simple(15,function()
        if attente[id] then attente[id]=nil fn({erreur="Le serveur ne répond pas."}) end
    end)
end
net.Receive("LPMod.Centre",function()
    local op,id,n=net.ReadString(),net.ReadUInt(16),net.ReadUInt(16)
    local f=attente[id]
    attente[id]=nil
    if not f then return end
    local raw=util.Decompress(net.ReadData(n),300000)
    f(raw and util.JSONToTable(raw,false,true) or {erreur="Réponse illisible."})
end)
local function modifier(op,d,fn)
    envoyer(op,d,function(r)
        if r.erreur then return H.Notifier(r.erreur,1,5) end
        info("Enregistré.")
        if fn then fn() end
    end)
end
local function duree(n)
    if not tonumber(n) then return "—" end
    n=tonumber(n)
    if n<60 then return n.." s" end
    if n<3600 then return math.floor(n/60).." min "..math.floor(n%60).." s" end
    return string.format("%d h %02d",math.floor(n/3600),math.floor(n/60)%60)
end
local function ouvrir(id) return function() M.Page(id) end end
local function page(id,titre,icone,droit,fn)
    M.PagesExtra=M.PagesExtra or {}
    for i,v in ipairs(M.PagesExtra) do if v.id==id then table.remove(M.PagesExtra,i) break end end
    table.insert(M.PagesExtra,{id=id,titre=titre,icone=icone,acces=droit,construire=fn})
end

-- Les callbacks restent attachés à leur vue et disparaissent à la navigation.
local function vue(zone)
    zone:Clear()
    local sc=vgui.Create("DScrollPanel",zone)
    sc:SetPos(S(22),S(14)) sc:SetSize(zone:GetWide()-S(36),zone:GetTall()-S(24))
    M.Defilement(sc)
    local w,y=sc:GetWide()-S(20),0
    local v={w=w,sc=sc}
    function v.bloc(h,fn)
        local b=M.Bouton(sc)
        b:SetPos(0,y) b:SetSize(w,h)
        b.Paint=function() end
        if fn then b.DoClick=fn else b:SetCursor("arrow") end
        y=y+h+S(6)
        return b
    end
    function v.titre(label)
        local b=v.bloc(S(32))
        b.Paint=function() H.Texte(H.Couper(label,P.Section,w),P.Section,0,S(8),C.TexteGris) end
    end
    function v.ligne(label,detail,fn,coul)
        local b=v.bloc(detail and S(56) or S(38),fn)
        b.Paint=function(self,pw,ph)
            H.Boite(0,0,pw,ph,S(10),fn and self:IsHovered() and C.Actif or C.Carte)
            H.Texte(H.Couper(label,P.Nom,pw-S(54)),P.Nom,S(14),detail and S(9) or (ph-L.Nom)/2,coul or C.Texte)
            if detail then H.Texte(H.Couper(detail,P.Petit,pw-S(54)),P.Petit,S(14),ph-S(9)-L.Petit,C.TexteGris) end
            if fn then H.Icone("right",pw-S(20),ph/2,S(14),C.TexteDoux) end
        end
        return b
    end
    function v.texte(txt)
        for _,s in ipairs(string.Explode("\n",txt or "")) do
            for _,li in ipairs(H.Lignes(s,P.Texte,w-S(24),100)) do
                local b=v.bloc(L.Texte+S(4))
                b.Paint=function() H.Texte(li,P.Texte,S(10),S(2),C.Texte) end
            end
        end
    end
    function v.actions(l)
        local x=0
        for _,a in ipairs(l) do
            local b=T.PetitBouton(sc,a[1],nil,a[3],a[2])
            if x+b:GetWide()>w then x=0 y=y+S(38) end
            b:SetPos(x,y) x=x+b:GetWide()+S(6)
        end
        if x>0 then y=y+S(44) end
    end
    function v.cartes(l)
        local n=math.min(w>S(740) and 4 or 3,#l)
        if n==0 then return end
        local largeur=math.floor((w+S(8))/n)-S(8)
        for i,a in ipairs(l) do
            local b=M.Bouton(sc)
            b:SetSize(largeur,S(80)) b:SetPos(((i-1)%n)*(largeur+S(8)),y)
            if a[3] then b.DoClick=a[3] else b:SetCursor("arrow") end
            b.Paint=function(self,pw,ph)
                H.Boite(0,0,pw,ph,S(12),a[3] and self:IsHovered() and C.Actif or C.Carte)
                H.Texte(H.Couper(a[1],P.Petit,pw-S(26)),P.Petit,S(13),S(12),C.TexteGris)
                H.Texte(H.Couper(tostring(a[2] or 0),P.Grand,pw-S(26)),P.Grand,S(13),S(36),a[4] or C.Texte)
            end
            if i%n==0 or i==#l then y=y+S(88) end
        end
    end
    function v.pages(d,l,go)
        local a={}
        local n=d.page or 0
        if n>0 then a[#a+1]={"Précédent",function() d.page=n-1 go() end} end
        if #l>20 then a[#a+1]={"Suivant",function() d.page=n+1 go() end} end
        v.actions(a)
    end
    return v
end
local function charger(zone,op,d,afficher)
    local v=vue(zone)
    v.titre("Chargement…")
    local function relire()
        if IsValid(v.sc) then charger(zone,op,d,afficher) end
    end
    envoyer(op,d,function(t)
        if not IsValid(v.sc) then return end
        v=vue(zone)
        if t.erreur then v.titre(t.erreur) v.actions({{"Réessayer",relire}}) return end
        afficher(v,t,relire,t.lignes or {})
    end)
end
local function liste(v,l,fn)
    if #l==0 then v.titre("Aucun résultat.") end
    for i=1,math.min(#l,20) do fn(l[i]) end
end
local function logs(v,l)
    liste(v,l,function(r)
        r.t=tonumber(r.t)
        r.acteur=r.acteur or ""
        local tx=S(138)
        local mise,n=M.MiseEnPage(M.SegmentsLog(r),v.w-tx-S(12),6)
        local b=v.bloc(math.max(S(48),n*(L.Log+S(3))+S(16)))
        local id=tostring(r.id)
        local typ=LPMod.Config.Types[r.type] or {r.type,C.TexteGris}
        b.Paint=function(self,w,h)
            local x=S(12)
            H.Boite(0,0,w,h,S(8),C.Carte)
            H.Texte(os.date("%d/%m %H:%M:%S",r.t),P.Petit,x,S(8),C.TexteGris)
            H.Texte(typ[1],P.Badge,x,S(10)+L.Petit,typ[2])
            M.DessinerLog(mise,tx,(h-n*(L.Log+S(3)))/2)
        end
        M.LierLog(b,mise,tx,(b:GetTall()-n*(L.Log+S(3)))/2,r,typ[1])
        local clic=b.OnMousePressed
        b.OnMousePressed=function(self,touche)
            if touche~=MOUSE_LEFT then return clic(self,touche) end
            local contenu=os.date("%d/%m/%Y %H:%M:%S",r.t).." · "..r.acteur.." "..r.texte
            if r.asid and r.asid~="" then contenu=contenu.."  ·  Auteur "..r.asid end
            if r.csid and r.csid~="" then contenu=contenu.."  ·  Cible "..(r.cible or "").." "..r.csid end
            H.Confirmer(contenu,typ[1].." · #"..id,"Copier",function()
                SetClipboardText(contenu) info("Événement copié.")
            end,"Fermer")
        end
    end)
end
page("accueil","Accueil","admin",A.panel,function(zone)
    local function afficher(v,t,reload)
        local a={{"Joueurs connectés",t.connectes.." / "..t.max,ouvrir("joueurs")},{"En service",t.service,ouvrir(peut(F.equipe) and "equipe" or "joueurs"),C.Vert}}
        if t.attente then
            a[#a+1]={"Tickets en attente",t.attente,ouvrir("tickets"),C.Faim}
            a[#a+1]={"Prise en charge · 7 j",duree(t.delai),ouvrir("archives")}
        end
        if t.remboursements then a[#a+1]={"Remboursements",t.remboursements,ouvrir("remboursements")} end
        if t.suivi then a[#a+1]={"Dossiers ouverts",t.suivi,ouvrir("suivi")} end
        if t.alertes then a[#a+1]={"Alertes à examiner",t.alertes,ouvrir("alertes"),C.Rouge} end
        v.cartes(a)
        v.actions({{"Actualiser",reload},{"Rechercher",M.Rechercher}})
        if t.logs then v.titre("Activité récente   ·   "..os.date("%H:%M:%S")) logs(v,t.logs) end
        local function actualiser()
            if not IsValid(v.sc) then return end
            if v.sc:GetVBar():GetScroll()>0 then timer.Simple(5,actualiser) return end
            envoyer("accueil",{},function(r)
                if not IsValid(v.sc) then return end
                if r.erreur or v.sc:GetVBar():GetScroll()>0 then timer.Simple(10,actualiser) return end
                local nv=vue(zone)
                afficher(nv,r,function() if IsValid(nv.sc) then M.Page("accueil") end end)
            end)
        end
        timer.Simple(15,actualiser)
    end
    charger(zone,"accueil",{},afficher)
end)
local enquete,archive,membre={},{},{}
function M.Enquete(sid,nom,id,evenement)
    enquete={sid=sid,nom=nom,id=id,evenement=evenement}
    M.Page("enquetes")
end
local function filtrer(d,go)
    saisie("Recherche","Laisser vide pour tout afficher",function(q) d.texte=q d.page=0 go() end,d.texte)
end
page("enquetes","Enquêtes","eye",A.logs,function(zone)
    local d=enquete
    charger(zone,"enquete",d,function(v,t,reload,l)
        if d.evenement then v.titre("Alerte · de 30 min avant à 10 min après") end
        v.titre(d.id and ("Ticket #"..d.id.." · depuis 15 min avant son ouverture") or (d.nom or "Tous les joueurs").."   ·   du plus récent au plus ancien")
        v.actions({{"Filtrer",function() filtrer(d,reload) end},{"Actualiser",reload},{"Tous les joueurs",function() M.Enquete() end}})
        v.pages(d,l,reload)
        logs(v,l)
    end)
end)
local function profil(sid)
    membre={sid=sid,jours=7}
    M.Page("equipe")
end
local champs={{"Recrutement","recrutement"},{"Note privée","note"},{"Avertissement","avertissement"},{"Objectif hebdomadaire","objectif"},
    {"Période de test","test"},{"Parrain","parrain"},{"Évaluation mensuelle","evaluation"},{"Disponibilités","disponibilite"}}
page("equipe","Équipe","users",F.equipe,function(zone)
    local d=membre
    charger(zone,"equipe",d,function(v,t,reload,l)
        if not d.sid then
            v.actions({{"Rechercher",function() filtrer(d,reload) end},{"Actualiser",reload}})
            v.pages(d,l,reload)
            liste(v,l,function(r)
                local j=player.GetBySteamID64(r.sid)
                v.ligne(r.nom.." · "..r.grade,r.sid.."   ·   "..(LPMod.EnService(j) and "En service" or IsValid(j) and "En ligne" or "Hors ligne"),function() profil(r.sid) end)
            end)
            return
        end
        local r=t.membre
        local a={{"Équipe",function() membre={} M.Page("equipe") end},{"Fiche joueur",function() M.FicheSid(d.sid,r.nom) end},
            {"Ajouter au suivi",function()
                local menu=M.Menu("Ajouter au suivi", "notes")
                for _,c in ipairs(champs) do
                    if c[2]~="disponibilite" then menu:AddOption(c[1],function()
                        saisie(c[1],c[2]=="recrutement" and "AAAA-MM-JJ" or r.nom,function(s)
                            modifier("publier",{sid=d.sid,type=c[2],texte=s},reload)
                        end)
                    end) end
                end
                menu:Open()
            end}}
        for _,j in ipairs({7,30,90}) do a[#a+1]={j.." j",function() d.jours=j reload() end,j==d.jours and C.Bouton or nil} end
        v.actions(a)
        v.ligne(r.nom.."   ·   "..(r.grade or "—"),r.recrutement and ("Recrutement le "..r.recrutement.." · "..r.ancien.." jours") or "Recrutement non renseigné")
        local valeurs={}
        for _,s in ipairs(t.sessions) do local i=tonumber(s.jour) valeurs[i]=(valeurs[i] or 0)+tonumber(s.duree) end
        local function somme(j)
            local n=0
            for i=0,j-1 do n=n+(valeurs[i] or 0) end
            return duree(n)
        end
        v.cartes({{"Aujourd’hui",somme(1)},{"7 jours",somme(7)},{"30 jours",somme(30)},{"Tickets clos · "..d.jours.." j",t.stats.fermes or 0},
            {"Délai moyen",duree(t.stats.delai)},{"Satisfaction",(t.stats.note or "—").." / 5"}})
        v.titre("Temps de service par jour · "..d.jours.." jours · survole une barre pour le détail")
        local b=v.bloc(S(116))
        local pic=1
        for i=0,d.jours-1 do pic=math.max(pic,valeurs[i] or 0) end
        b.Paint=function(self,w,h)
            local pas=w/d.jours
            local x=self:CursorPos()
            for i=0,d.jours-1 do
                local gauche=(d.jours-1-i)*pas
                local haut=math.max(2,(h-S(28))*(valeurs[i] or 0)/pic)
                local actif=self:IsHovered() and x>=gauche and x<gauche+pas
                H.Rect(gauche,h-haut,math.max(1,pas-S(3)),haut,actif and C.Vert or C.Armure)
                if actif then H.Texte(os.date("%d/%m",os.time()-i*86400).." · "..duree(valeurs[i] or 0),P.Petit,0,0,C.Texte) end
            end
        end
        v.titre("Historique confidentiel")
        v.pages(d,l,reload)
        liste(v,l,function(e) v.titre(e.cree.." · "..e.genre.." · "..e.nom) v.texte(e.contenu) end)
    end)
end)

-- Contrôle des actions : liste et dossier partagent la sélection, pas le défilement.
do
local commandes={
    noclip="Noclip",bring="Joueur ramené",["goto"]="Déplacement vers un joueur",
    teleport="Téléportation",addmoney="Ajout d’argent",ban="Bannissement",kick="Expulsion",
    freeze="Joueur gelé",unfreeze="Joueur dégelé",spectate="Observation",strip="Retrait des armes",
    slay="Élimination",["return"]="Retour à la position précédente"
}
local function resumer(r)
    local n=#r.faits
    local premier=r.faits[1] or {}
    local titre=r.titre
    if titre=="Action hors service" then
        if n>1 then return n.." actions hors service en 5 min","Consulte les logs pour vérifier le contexte des interventions." end
        local action=premier.action or (premier.texte or ""):match("^ulx [%w_]+") or (premier.texte or ""):match("^(.-) → ")
        return (action or "Action").." hors service","Vérifie si une intervention justifiait cette action."
    elseif titre=="Téléportations rapprochées" then
        return n.." téléportations en une minute","Vérifie les destinations et les tickets associés."
    elseif titre=="Bannissements rapprochés" then
        return n.." bannissements en deux minutes","Vérifie le motif de chaque sanction."
    elseif titre=="Remboursements répétés" then
        return n.." opérations de remboursement en 30 min","Ces remboursements ou demandes concernent le même joueur. Vérifie les doublons."
    elseif titre=="Attribution à soi-même" then
        local montant=(premier.texte or ""):match(" · ([%d%.]+) €$")
        return montant and ("Auto-attribution de "..montant.." €") or titre,"Vérifie pourquoi ce membre s’est attribué de l’argent."
    elseif titre=="Noclip prolongé" then
        local secondes=(premier.texte or ""):match("^(%d+) s")
        return secondes and ("Noclip pendant "..duree(secondes)) or titre,"Vérifie la durée de l’intervention dans les logs."
    end
    return titre,"Consulte les logs pour vérifier le contexte."
end
local function preparer(r)
    local lignes=string.Explode("\n",r.contenu or "")
    local niveau,titre=lignes[1]:match("^(.-) · (.+)$")
    r.titre=titre or "Activité du staff"
    r.niveau=niveau or "Information"
    r.couleur=({Critique=C.Rouge,Attention=C.Faim})[niveau] or C.Armure
    r.ouverte=r.etat=="ouverte" or r.etat=="attente"
    r.personnelle=r.sujet==moi() or r.auteur==moi()
    r.date=tostring(r.cree):gsub("^(%d%d%d%d)%-(%d%d)%-(%d%d) ","%3/%2/%1 à ")
    r.faits={}
    for i=titre and 2 or 1,#lignes do
        local heure,texte=lignes[i]:match("^(%d%d:%d%d:%d%d) · (.+)$")
        texte=texte or lignes[i]
        local cmd=texte:match("^ulx ([%w_]+)")
        local action=commandes[cmd]
        if texte~="" then
            r.faits[#r.faits+1]={heure=heure,texte=texte,action=action}
        end
    end
    r.resume,r.conseil=resumer(r)
end

local function cadre(parent,x,y,w,h)
    local p=vgui.Create("EditablePanel",parent)
    p:SetPos(x,y) p:SetSize(w,h)
    return p
end
local function etiquette(parent,x,y,w,h,label,police,couleur,align)
    local p=cadre(parent,x,y,w,h)
    p:SetMouseInputEnabled(false)
    p.Paint=function(_,pw,ph)
        H.Texte(H.Couper(label,police,pw),police,align and pw/2 or 0,(ph-H.Hauteur(police))/2,couleur,255,align)
    end
end

local function dossier(parent,r,actualiser,retour)
    parent:Clear()
    local w,h=parent:GetWide(),parent:GetTall()
    parent.Paint=function(_,pw,ph) H.BoiteBord(0,0,pw,ph,S(14),C.Carte,C.F4Ligne) end
    local haut=retour and S(48) or 0
    if retour then T.PetitBouton(parent,"Liste des alertes","left",nil,retour):SetPos(S(12),S(10)) end
    local zone=cadre(parent,0,haut,w,h-haut-S(62))
    local v=vue(zone)
    local function ligne(txt,police,coul,avant)
        if avant then v.bloc(S(avant)) end
        for _,s in ipairs(H.Lignes(txt,police,v.w)) do
            local b=v.bloc(H.Hauteur(police))
            b.Paint=function() H.Texte(s,police,0,0,coul) end
        end
    end
    local entete=v.bloc(S(26))
    entete.Paint=function(_,pw,ph)
        local tw=H.Largeur(r.niveau,P.Section)+S(24)
        H.Boite(0,0,tw,ph,S(8),r.couleur,32)
        H.Texte(r.niveau,P.Section,tw/2,(ph-L.Section)/2,r.couleur,255,1)
        H.Texte(H.Couper("#"..r.id.."   ·   "..r.date,P.Petit,pw-tw-S(8)),P.Petit,pw,(ph-L.Petit)/2,C.TexteGris,255,2)
    end
    ligne(r.resume,P.Titre,C.Texte,3)
    local membre=v.bloc(S(60),function() M.FicheSid(r.sujet,r.nom) end)
    membre:SetTooltip(r.nom.." · "..r.sujet)
    membre.Paint=function(self,pw,ph)
        H.Boite(0,0,pw,ph,S(10),self:IsHovered() and C.Actif or C.Bord)
        H.Icone("user",S(24),ph/2,S(20),C.Or)
        H.Texte(H.Couper(r.nom,P.Nom,pw-S(84)),P.Nom,S(46),S(12),C.Texte)
        H.Texte(r.sujet,P.Petit,S(46),S(33),C.TexteGris)
        H.Icone("right",pw-S(20),ph/2,S(15),C.TexteGris)
    end
    if not r.ouverte then
        ligne("CLASSÉE PAR "..r.responsable,P.Section,C.Vert,4)
        ligne(r.decision,P.Texte,C.Texte)
    elseif r.personnelle then
        ligne("Cette alerte te concerne. Un autre responsable doit la vérifier.",P.Nom,C.Faim,4)
    else
        ligne(r.conseil,P.Nom,C.Texte,4)
    end
    local actions={{"Fiche du staff",function() M.FicheSid(r.sujet,r.nom) end}}
    if peut(A.logs) then
        table.insert(actions,1,{"Voir les logs",function() M.Enquete(r.sujet,r.nom,nil,r.moment) end,C.Actif})
    end
    v.actions(actions)
    ligne(#r.faits==1 and "ACTION ENREGISTRÉE" or "ACTIONS ENREGISTRÉES   ·   "..#r.faits,P.Section,C.TexteGris,4)
    for _,fait in ipairs(r.faits) do
        local marge=fait.heure and S(78) or S(12)
        local lignes=H.Lignes(fait.texte,P.Log,v.w-marge-S(12))
        local titre=fait.action and L.Nom+S(4) or 0
        local pas=L.Log+S(3)
        local b=v.bloc(S(20)+titre+math.max(1,#lignes)*pas)
        b.Paint=function(_,pw,ph)
            H.Boite(0,0,pw,ph,S(9),C.Champ)
            if fait.heure then H.Texte(fait.heure,P.Petit,S(11),S(11),C.TexteGris) end
            if fait.action then H.Texte(fait.action,P.Nom,marge,S(10),C.Texte) end
            for i,s in ipairs(lignes) do
                H.Texte(s,P.Log,marge,S(10)+titre+(i-1)*pas,fait.action and C.TexteGris or C.Texte)
            end
        end
    end
    local pied=cadre(parent,S(18),h-S(60),w-S(36),S(60))
    pied.Paint=function(_,pw) H.Rect(0,0,pw,1,C.F4Ligne) end
    if r.ouverte and not r.personnelle and peut(F.equipe) and peut(A.logs_staff) then
        local b=T.PetitBouton(pied,"Classer avec un motif","check",C.Or,function()
            saisie("Classer l’alerte #"..r.id,"Qu’as-tu vérifié et pourquoi classes-tu cette alerte ?",function(s)
                if #s<3 then return info("Précise le motif de la décision.") end
                modifier("decision",{id=r.id,type="alerte",accord=true,texte=s},actualiser)
            end)
        end)
        b:SetPos(pied:GetWide()-b:GetWide(),S(14))
        if pied:GetWide()-b:GetWide()>S(100) then
            etiquette(pied,0,0,pied:GetWide()-b:GetWide()-S(8),S(60),"À traiter",P.Nom,C.Or)
        end
    else
        local msg=r.ouverte and "Lecture seule" or "Alerte classée"
        etiquette(pied,0,0,pied:GetWide(),S(60),msg,P.Texte,r.ouverte and C.TexteGris or C.Vert,1)
    end
end

page("alertes","Contrôle des actions","warning",F.equipe,function(zone)
    zone:Clear()
    local racine=cadre(zone,S(22),S(16),zone:GetWide()-S(44),zone:GetTall()-S(30))
    local w,h=racine:GetWide(),racine:GetTall()
    local compact=w<S(760)
    local deuxLignes=w<S(940)
    local haut=deuxLignes and S(94) or S(54)
    local corps=cadre(racine,0,haut,w,h-haut)
    local filtre,recherche,num="traitables","",0
    local compte,selection,version={},nil,0
    local chargerAlertes
    local function dessiner(t)
        corps:Clear()
        local lignes=t.lignes or {}
        local largeur=compact and w or math.min(S(420),math.floor(w*0.41))
        local hauteur=corps:GetTall()
        local liste=cadre(corps,0,0,largeur,hauteur)
        local detail=cadre(corps,compact and 0 or largeur+S(12),0,compact and w or w-largeur-S(12),hauteur)
        local function retour()
            liste:SetVisible(true) detail:SetVisible(false)
        end
        local function choisir(r)
            selection=r.id
            if compact then liste:SetVisible(false) detail:SetVisible(true) end
            dossier(detail,r,chargerAlertes,compact and retour or nil)
        end
        if compact then retour() end
        local sc=vgui.Create("DScrollPanel",liste)
        sc:SetSize(largeur,hauteur-S(50))
        M.Defilement(sc)
        local focus
        for i,r in ipairs(lignes) do
            preparer(r)
            local b=M.Bouton(sc)
            b:SetSize(largeur-S(14),S(87))
            b:SetPos(0,(i-1)*S(94))
            b.DoClick=function() choisir(r) end
            local date=r.date:sub(1,5).."  "..(r.date:match("(%d%d:%d%d):%d%d$") or "")
            b:SetTooltip(r.nom.." · "..r.resume.." · "..r.date)
            b.Paint=function(self,pw,ph)
                local actif=r.id==selection
                local fond=actif and C.Actif or (self:IsHovered() and C.Bord or C.Carte)
                H.BoiteBord(0,0,pw,ph,S(11),fond,actif and C.Or or fond)
                local couleur=r.ouverte and r.couleur or C.Vert
                H.Boite(S(10),S(14),S(3),ph-S(28),S(1),couleur)
                local x=S(24)
                H.Texte(H.Couper(r.nom,P.Nom,pw-x-H.Largeur(date,P.Petit)-S(22)),P.Nom,x,S(19)-L.Nom/2,C.Texte)
                H.Texte(date,P.Petit,pw-S(14),S(19)-L.Petit/2,C.TexteGris,255,2)
                H.Texte(H.Couper(r.resume,P.Nom,pw-x-S(14)),P.Nom,x,S(43)-L.Nom/2,C.Texte)
                local statut=not r.ouverte and "Classée" or r.personnelle and "Me concerne" or r.niveau
                H.Texte(statut,P.Petit,x,S(67)-L.Petit/2,couleur)
                H.Texte("#"..r.id,P.Petit,pw-S(14),S(67)-L.Petit/2,C.TexteGris,255,2)
            end
            if r.id==selection then focus=i end
        end
        if not compact then choisir(lignes[focus or 1]) end
        if focus and focus>1 then
            timer.Simple(0,function()
                if IsValid(sc) then sc:GetVBar():SetScroll((focus-1)*S(94)) end
            end)
        end
        local function feuille(delta)
            selection=nil num=num+delta chargerAlertes()
        end
        local y=hauteur-S(36)
        local pages=math.ceil(t.nombre/20)
        if pages<=1 then sc:SetTall(hauteur) return end
        etiquette(liste,0,y,largeur-S(14),S(32),(num+1).." / "..pages,P.Texte,C.TexteGris,1)
        if num>0 then T.PetitBouton(liste,"Précédent",nil,nil,function() feuille(-1) end):SetPos(0,y) end
        if num+1<pages then
            local b=T.PetitBouton(liste,"Suivant",nil,nil,function() feuille(1) end)
            b:SetPos(largeur-S(14)-b:GetWide(),y)
        end
    end
    local function etat(titre,texte)
        corps:Clear()
        local cy=corps:GetTall()/2
        etiquette(corps,0,cy-S(35),w,S(30),titre,P.Titre,C.Texte,1)
        etiquette(corps,0,cy,w,S(30),texte or "",P.Texte,C.TexteGris,1)
    end
    chargerAlertes=function(delai)
        if not IsValid(racine) then return end
        version=version+1
        local demande=version
        etat("Chargement…")
        timer.Simple(tonumber(delai) or 0.2,function()
            if not IsValid(racine) or demande~=version then return end
            envoyer("alertes",{type=filtre,texte=recherche,page=num},function(t)
                if not IsValid(racine) or demande~=version then return end
                if t.erreur then return etat(t.erreur,"Utilise Actualiser pour réessayer.") end
                if t.traitables==nil then return etat("Serveur à mettre à jour","Recharge lp_moderation pour activer les nouveaux filtres.") end
                compte={traitables=t.traitables,personnelles=t.ouvertes-t.traitables,classees=t.total-t.ouvertes,toutes=t.total}
                num=t.page
                if not t.lignes or #t.lignes==0 then
                    if recherche~="" then
                        return etat("Aucun résultat dans cette vue",t.total>0 and "Ouvre Toutes pour voir les autres résultats." or "Essaie un nom, une commande ou un numéro d’alerte.")
                    end
                    if filtre=="traitables" then
                        etat("Aucune alerte à traiter",compte.personnelles>0 and "Un autre responsable doit examiner les alertes qui te concernent." or "Tout est à jour.")
                        if compte.personnelles>0 then
                            local b=T.PetitBouton(corps,"Voir mes alertes","eye",C.Actif,function()
                                filtre,num,selection="personnelles",0,nil
                                chargerAlertes()
                            end)
                            b:SetPos((w-b:GetWide())/2,corps:GetTall()/2+S(44))
                        end
                        return
                    end
                    if filtre=="personnelles" then return etat("Aucune alerte ouverte à ton sujet") end
                    return etat("Aucune alerte dans cette vue")
                end
                dessiner(t)
            end)
        end)
    end
    local x=0
    for i,tab in ipairs({{"traitables","À traiter"},{"personnelles","Me concernent"},{"classees","Classées"},{"toutes","Toutes"}}) do
        local cle,label=tab[1],tab[2]
        local b=M.Bouton(racine)
        b:SetPos(x,0) b:SetSize(math.min(S(i==2 and 156 or 121),math.floor((w-S(18))/4)),S(36))
        b.Paint=function(self,pw,ph)
            local actif=filtre==cle
            H.Boite(0,0,pw,ph,S(10),actif and C.Actif or self:IsHovered() and C.Champ or C.Carte)
            local txt=label..(compte[cle] and "   "..compte[cle] or "")
            if actif then H.Rect(S(14),ph-S(2),pw-S(28),S(2),C.Or) end
            H.Texte(H.Couper(txt,P.Bouton,pw-S(12)),P.Bouton,pw/2,(ph-L.Bouton)/2,actif and C.Texte or C.TexteGris,255,1)
        end
        b.DoClick=function()
            if filtre==cle then return end
            filtre,num,selection=cle,0,nil
            chargerAlertes()
        end
        x=x+b:GetWide()+S(6)
    end
    local y=deuxLignes and S(44) or 0
    local actualiser=T.PetitBouton(racine,"Actualiser",nil,nil,function() chargerAlertes() end)
    actualiser:SetPos(w-actualiser:GetWide(),y+S(2))
    local debut=deuxLignes and 0 or math.max(x+S(8),w-S(455))
    local champ=M.ChampTexte(racine,w-debut-actualiser:GetWide()-S(10),S(36),"Nom, commande ou #alerte",function(q)
        recherche,num,selection=string.Trim(q),0,nil
        chargerAlertes(0.35)
    end)
    champ:SetPos(debut,y)
    chargerAlertes(0)
end)
end
page("plaintes","Plaintes","file",F.plaintes,function(zone)
    local d={}
    charger(zone,"plaintes",d,function(v,t,reload,l)
        v.actions({{"Actualiser",reload}})
        v.pages(d,l,reload)
        liste(v,l,function(r)
            local ouvert=r.etat=="ouverte" or r.etat=="attente"
            local statut=({ouverte="À examiner",attente="En attente",classee="Classée",acceptee="Acceptée",refusee="Refusée"})[r.etat]
            v.ligne("#"..r.id.."   ·   "..r.genre.."   ·   "..r.nom..(statut and "   ·   "..statut or ""),
                r.cree.." · Staff visé : "..r.sujet,nil,ouvert and C.Faim or C.Texte)
            v.texte(r.contenu)
            if r.decision~="" then v.texte("Décision de "..r.responsable.." · "..r.decision) end
            local actions={}
            actions[#actions+1]={"Fiche du staff",function() M.FicheSid(r.sujet,r.sujet) end}
            if peut(A.logs) then actions[#actions+1]={"Examiner les logs",function() M.Enquete(r.sujet,r.sujet) end} end
            if ouvert and peut(F.equipe) and r.sujet~=moi() and r.auteur~=moi() then
                actions[#actions+1]={"Conclure l’examen",function()
                    saisie("Conclure l’examen","Motif de la décision",function(s)
                        modifier("decision",{id=r.id,type=r.genre,accord=true,texte=s},reload)
                    end)
                end}
            end
            v.actions(actions)
        end)
    end)
end)

local function plainte()
    local menu=M.Menu("Signaler un membre du staff", "admin")
    local function deposer(sid)
        saisie("Plainte confidentielle","Indique date, heure, faits et preuves (600 caractères maximum).",function(s)
            if #s<12 or #s>600 then return info("Entre 12 et 600 caractères.") end
            modifier("plainte",{sid=sid,texte=s})
        end)
    end
    for _,p in ipairs(player.GetHumans()) do
        if LPMod.EstStaff(p) and p~=LocalPlayer() then
            local sid=p:SteamID64()
            menu:AddOption(p:Nick(),function() deposer(sid) end,"user")
        end
    end
    menu:AddOption("Saisir le SteamID64 du staff",function()
        saisie("Plainte confidentielle","SteamID64",function(s)
            if #s~=17 or not s:match("^7656119%d+$") then return info("Identifiant invalide.") end
            deposer(s)
        end)
    end)
    menu:Open()
end
M.Plainte=plainte
concommand.Add("lp_plainte",plainte)
net.Receive("LPMod.PlainteOuvrir",plainte)

local function voirTicket(id)
    archive={id=tonumber(id)}
    M.Page("archives")
end
function M.OptionsTicket(t)
    local menu=M.Menu("Ticket #" .. t.id, "chat")
    local priorite=menu:AddSubMenu("Priorité","star")
    for i,nom in ipairs(F.priorites) do priorite:AddOption(nom,function() T.Action(t.id,11,tostring(i)) end) end
    local transfert=menu:AddSubMenu("Transférer à…","users")
    for _,j in ipairs(player.GetHumans()) do
        if j~=LocalPlayer() and j~=t.joueur and LPMod.EstStaff(j) then
            local sid=j:SteamID64()
            transfert:AddOption(j:Nick(),function() T.Action(t.id,12,sid) end)
        end
    end
    menu:AddOption("Demander un supérieur",function() T.Action(t.id,13,"") end)
    if peut(A.stats) then
        local fusion=menu:AddSubMenu("Regrouper avec…","box")
        for id,autre in pairs(T.liste) do
            if id~=t.id then fusion:AddOption("#"..id.." · "..autre.joueurNom,function()
                H.Confirmer("Fermer #"..t.id.." et rattacher son historique au dossier #"..id.." ?","Regrouper les incidents","Regrouper",function()
                    T.Action(t.id,15,tostring(id))
                end,"Annuler")
            end) end
        end
    end
    local reponses=menu:AddSubMenu("Réponses rapides","chat")
    for i,defaut in ipairs({"Bonjour, je prends en charge ton ticket.","Peux-tu préciser l’heure des faits et les joueurs concernés ?","Je consulte les logs, merci de patienter."}) do
        local cle="lp_reponse_"..i
        local texte=cookie.GetString(cle,defaut)
        reponses:AddOption(H.Couper(texte,P.Petit,S(300)),function()
            saisie("Réponse rapide","Vérifie le message avant de l’envoyer",function(s)
                if s=="" then return end
                net.Start("LPMod.TicketMessage") net.WriteUInt(t.id,32) net.WriteString(s) net.SendToServer()
            end,texte)
        end)
        reponses:AddOption("Modifier le modèle "..i,function()
            saisie("Réponses rapides","Modèle personnel",function(s) cookie.Set(cle,s~="" and s or defaut) end,texte)
        end)
    end
    menu:AddOption("Conversation intégrale",function() voirTicket(t.id) end,"chat")
    if peut(A.logs) then menu:AddOption("Logs de l’incident",function() M.Enquete(t.joueurSid,t.joueurNom,t.id) end,"clock") end
    menu:Open()
end
page("archives","Historique des tickets","chat",A.tickets,function(zone)
    local d=archive
    charger(zone,"archives",d,function(v,t,reload,l)
        if not d.id then
            v.actions({{"Rechercher",function() filtrer(d,reload) end},{"Actualiser",reload}})
            v.pages(d,l,reload)
            liste(v,l,function(r)
                v.ligne("#"..r.id.." · "..r.joueur_nom.." · "..r.categorie,r.cree_le.." · "..r.statut.." · "..(r.staff_nom or "Non attribué"),function() voirTicket(r.id) end)
            end)
            return
        end
        local r=t.ticket
        local a={{"Historique",function() archive={} M.Page("archives") end}}
        if not r then v.actions(a) return v.titre("Ticket introuvable.") end
        if peut(A.logs) then a[#a+1]={"Logs de l’incident",function() M.Enquete(r.joueur_sid,r.joueur_nom,d.id) end} end
        if r.statut=="ferme" and peut(A.stats) then
            a[#a+1]={"Rouvrir",function()
                H.Confirmer("Rouvrir le ticket #"..d.id.." ?","Réouverture","Rouvrir",function() T.Action(d.id,14) end,"Annuler")
            end}
        elseif r.statut~="ferme" then
            a[#a+1]={"Traiter",function() T.choisi=d.id M.Page("tickets") end}
        end
        for _,lie in ipairs(t.lies or {}) do a[#a+1]={"Ticket lié #"..lie.numero,function() voirTicket(lie.numero) end} end
        v.actions(a)
        v.ligne("#"..d.id.." · "..r.joueur_nom.." · "..r.categorie,r.cree_le.." · "..r.statut,function() M.FicheSid(r.joueur_sid,r.joueur_nom) end)
        if r.resultat then v.texte(r.resultat) end
        v.pages(d,l,reload)
        liste(v,l,function(m) v.titre(m.date.." · "..m.auteur_nom) v.texte(m.texte) end)
    end)
end)

page("vehiculesCentre","Véhicules","file",A.logs,function(zone)
    local d={}
    charger(zone,"vehicules",d,function(v,t,reload,l)
        v.actions({{"Plaque ou propriétaire",function() filtrer(d,reload) end},{"Actualiser",reload}})
        v.pages(d,l,reload)
        liste(v,l,function(r)
            v.ligne((r.plaque or "Sans plaque").." · "..r.classe,r.nom.." · "..r.sid,function() M.FicheSid(r.sid,r.nom) end)
        end)
    end)
end)
page("metiersCentre","Métiers","job",A.panel,function(zone)
    local v=vue(zone)
    local equipes={}
    -- Filtrer avant le regroupement pour que les effectifs correspondent aux fiches.
    for _,p in ipairs(M.JoueursVisibles()) do
        local job=p.getDarkRPVar and p:getDarkRPVar("job") or team.GetName(p:Team()) or "Sans métier"
        equipes[job]=equipes[job] or {}
        table.insert(equipes[job],p)
    end
    v.actions({{"Actualiser",ouvrir("metiersCentre")}})
    for job,joueurs in SortedPairs(equipes) do
        v.titre(job.." · "..#joueurs)
        for _,p in ipairs(joueurs) do
            local nom,sid=p:Nick(),p:SteamID64()
            local b=v.ligne(nom,sid,function() M.FicheSid(sid,nom) end)
            M.LierLigneJoueur(b,sid,nom)
        end
    end
end)
page("evenementsCentre","Événements","timer",A.logs,function(zone)
    local d={type="evenement"}
    charger(zone,"enquete",d,function(v,t,reload,l)
        v.actions({{"Rechercher",function() filtrer(d,reload) end},{"Actualiser",reload}})
        v.pages(d,l,reload)
        logs(v,l)
    end)
end)
do
local recherche=""
function M.Rechercher() M.Page("recherche") end

local function resultat(v,g,r)
    local n=tonumber(r.numero) or 0
    local nom=r.nom or r.sid
    local titre,detail=nom,r.sid
    local action=function() M.FicheSid(r.sid,nom) end
    if g=="Tickets" then
        titre="Ticket #"..n.."   ·   "..nom
        detail=(r.categorie or "").."   ·   "..(r.statut or "").."   ·   Voir la conversation"
        action=function() voirTicket(n) end
    elseif g=="Casiers" then
        titre=(r.type=="note" and "Note #" or "Sanction #")..n.."   ·   "..nom.."   ·   "..r.type..(tonumber(r.retire)==1 and " (retirée)" or "")
        detail=r.motif~="" and r.motif or "Ouvrir le casier"
        action=function() LPMod.Casier.vue={sid=r.sid,nom=nom} M.Page("casiers") end
    elseif g=="Équipe" then
        detail=(r.grade or "Staff").."   ·   Voir le profil staff"
        action=function() profil(r.sid) end
    elseif g=="Véhicules" then
        titre=r.plaque.."   ·   "..(LPGarage and LPGarage.NomVehicule and LPGarage.NomVehicule(r.classe) or r.classe)
        detail="Titulaire   ·   "..nom.."   ·   "..r.sid
    elseif g=="Téléphones" then
        titre=r.numero.."   ·   "..nom
        detail="Fiche du titulaire   ·   "..r.sid
    else
        if n>0 then titre=nom.."   ·   #"..(n+(LPConn and LPConn.Config.Decalage or 1000)) end
        detail="Fiche joueur   ·   "..r.sid
    end
    v.ligne(titre,detail,action,g=="En ligne" and C.Vert or nil)
end

page("recherche","Recherche globale","search",A.panel,function(zone)
    local w=zone:GetWide()
    local corps=vgui.Create("DPanel",zone)
    corps:SetPaintBackground(false)
    corps:SetPos(0,S(64))
    corps:SetSize(w,zone:GetTall()-S(64))
    local champ,version,prochaine=nil,0,0
    local chercher
    local function afficher(t,filtre)
        local v=vue(corps)
        if t.erreur then
            v.titre(t.erreur)
            v.actions({{"Réessayer",function() chercher(0) end}})
            return
        end
        if #t.echecs>0 then
            v.titre("Sources indisponibles   ·   "..table.concat(t.echecs,", "))
            v.actions({{"Réessayer",function() chercher(0) end}})
        end
        if #t.groupes==0 then
            v.titre("Aucun résultat dans les sources consultées.")
            v.texte("Essaie un nom plus court, le SteamID complet ou le numéro sans le symbole #.")
            return
        end
        if #t.groupes>1 then
            local boutons={{"Tout",function() afficher(t) end,not filtre and C.Bouton or nil}}
            for _,g in ipairs(t.groupes) do
                local nom=g.nom
                boutons[#boutons+1]={nom.."  "..#g.lignes..(g.plus and "+" or ""),function() afficher(t,nom) end,filtre==nom and C.Bouton or nil}
            end
            v.actions(boutons)
        end
        for _,g in ipairs(t.groupes) do
            if not filtre or filtre==g.nom then
                v.titre(g.nom..(g.plus and "   ·   10 premiers résultats, précise la recherche" or "   ·   "..#g.lignes))
                for _,r in ipairs(g.lignes) do resultat(v,g.nom,r) end
            end
        end
    end
    chercher=function(delai)
        version=version+1
        local demande=version
        local q=string.Trim(champ.saisie:GetValue())
        recherche=q
        local v=vue(corps)
        if q=="" then
            v.titre("Que veux-tu retrouver ?")
            v.ligne("Un joueur en ligne ou hors ligne","Nom RP, pseudo Steam en ligne, SteamID ou #personnage   ·   Exemple  #1315",ouvrir("joueurs"))
            if peut(A.tickets) then v.ligne("Une conversation de ticket","Numéro du ticket ou nom du joueur   ·   Exemple  #42",function() archive={} M.Page("archives") end) end
            if peut(A.casier) then v.ligne("Une sanction","Numéro, joueur ou mot du motif   ·   Exemple  freekill",ouvrir("casiers")) end
            if peut(A.logs) then v.ligne("Le titulaire d’une plaque ou d’un téléphone","Plaque officielle, de service ou numéro complet   ·   AB-123-CD, SV-42, 06 12 34 56 78") end
            if peut(F.equipe) then v.ligne("Un membre du staff","Nom ou SteamID   ·   Accéder à son profil",function() membre={} M.Page("equipe") end) end
            return
        end
        if #q>96 then return v.titre("Recherche trop longue. Précise le nom ou le numéro.") end
        if #q<2 and not q:match("^%d$") then return v.titre("Entre au moins deux caractères ou un numéro.") end
        v.titre("Recherche en cours…")
        local function actif() return IsValid(corps) and demande==version end
        timer.Simple(math.max(delai,prochaine-RealTime()),function()
            if not actif() then return end
            prochaine=RealTime()+0.3
            envoyer("recherche",{texte=q},function(t) if actif() then afficher(t) end end)
        end)
    end
    local effacer=T.PetitBouton(zone,"Effacer",nil,nil,function()
        champ.saisie:SetText("")
        chercher(0)
        champ.saisie:RequestFocus()
    end)
    effacer:SetPos(w-S(22)-effacer:GetWide(),S(22))
    champ=M.ChampTexte(zone,w-S(56)-effacer:GetWide(),S(44),"Nom, SteamID, numéro…",function() if champ then chercher(0.4) end end)
    champ:SetPos(S(22),S(16))
    champ.saisie:SetText(recherche)
    champ.saisie.OnEnter=function() chercher(0) end
    champ.saisie:RequestFocus()
    champ.saisie:SelectAllText(true)
    chercher(0)
end)
end
local function sanction(n) return n==-2 and "Rappel" or n==-1 and "Avertissement" or LPMod.DureeTexte(n) end
function M.Bareme(sid,nom)
    envoyer("bareme",{sid=sid},function(t)
        if not t.nb then return info(t.erreur or "Casier indisponible.") end
        local menu=M.Menu("Barème · " .. nom, "file")
        for infraction,regle in pairs(F.bareme) do
            local nb=t.nb[infraction] or 0
            local recommande=regle[math.min(3,nb+1)]
            local sub=menu:AddSubMenu(infraction.." · "..nb.." antécédent(s) · "..sanction(recommande))
            sub:AddOption("Conseil indicatif · "..sanction(recommande),nil,"info")
            local function proposer(n)
                local p=player.GetBySteamID64(sid)
                if n>0 and (not IsValid(p) or not peut("ulx ban")) then return end
                if n==-1 and not peut(A.avertir) then return end
                if n==-2 and (not IsValid(p) or not peut(A.avertir)) then return end
                sub:AddOption((n==recommande and "Conseil · " or "Dérogation · ")..sanction(n),function()
                    saisie(nom.." · "..infraction,"Motif et justification de la décision",function(s)
                        if #s<3 or #s>90 then return info("Motif obligatoire, 3 à 90 caractères.") end
                        local motif=infraction.." · "..s
                        if n==-1 then
                            net.Start("LPMod.CasierAjouter") net.WriteString(sid) net.WriteString(nom) net.WriteUInt(1,2) net.WriteString(motif) net.SendToServer()
                        elseif n==-2 then modifier("rappel",{sid=sid,texte=motif})
                        else
                            H.Confirmer(motif,"Bannir "..nom.." pour "..sanction(n).." ?","Bannir",function()
                                if IsValid(p) and p:SteamID64()==sid then M.Executer(LPMod.ActionsParId.ban,p,motif,n) end
                            end,"Annuler")
                        end
                    end)
                end)
            end
            proposer(recommande)
            if peut(F.equipe) then
                local vus={[recommande]=true}
                for _,n in ipairs({-2,-1,720,1440,4320}) do if not vus[n] then proposer(n) end end
            end
        end
        menu:Open()
    end)
end
do
local function libelle(s,police,x,y,w,c,align)
    H.Texte(H.Couper(tostring(s),P[police],w),P[police],x,y-L[police]/2,c,255,align)
end

local function indicateurs(v,t)
    local ecart=t.total==t.avant and "Volume stable sur 7 jours" or t.ecart.." en une semaine"
    local taux=t.total>0 and (math.floor(100*t.fermes/t.total+0.5).." %") or "—"
    local cartes={
        {"Tickets créés",t.total,ecart,"chat",C.Armure},
        {"Tickets clôturés",taux,t.fermes.." sur "..t.total.." créés","check",C.Vert},
        {"Satisfaction",t.note,t.notes>0 and t.notes.." avis sur ces tickets" or "Aucun avis reçu","star",C.Or},
        {"Temps de service",t.service,"Cumul de l’équipe","clock",C.Soif}
    }
    local cols=v.w>=S(840) and 4 or 2
    local pas=(v.w+S(12))/cols
    for debut=1,#cartes,cols do
        local ligne=v.bloc(S(116))
        ligne.Paint=function()
            for i=0,cols-1 do
                local d=cartes[debut+i]
                local x,w=pas*i,pas-S(12)
                H.Boite(x,0,w,S(110),S(13),C.Carte)
                H.Boite(x+w-S(45),S(12),S(31),S(31),S(10),d[5],32)
                H.Icone(d[4],x+w-S(29.5),S(27.5),S(15),d[5])
                libelle(d[1],"Nom",x+S(16),S(27),w-S(64),C.TexteGris)
                libelle(d[2],"Grand",x+S(16),S(58),w-S(32),C.Texte)
                libelle(d[3],"Texte",x+S(16),S(87),w-S(32),C.TexteGris)
            end
        end
    end
end

local function graphique(v,t,w,h,maximum)
    local b=v.bloc(h)
    b:SetWide(w)
    b.Paint=function(self,pw,ph)
        H.Boite(0,0,pw,ph,S(14),C.Carte)
        libelle("Tickets créés par jour","Nom",S(18),S(25),pw-S(36),C.Texte)
        local precedent=C.TexteGris
        local function legende(x,c,s)
            H.Rond(x+S(4),S(53),S(4),c)
            libelle(s,"Petit",x+S(16),S(53),pw/2-S(33),C.TexteGris)
        end
        legende(S(18),C.Armure,"7 derniers jours  ·  "..t.total)
        legende(pw/2,precedent,"7 jours précédents  ·  "..t.avant)
        local marge,bas=S(18),ph-S(74)
        local pas=(pw-2*marge)/7
        local largeur=math.min(S(22),math.floor(pas*0.28))
        local mx,my=self:CursorPos()
        local index=math.floor((mx-marge)/pas)+1
        local survol=self:IsHovered() and my>=S(70) and my<=bas+S(26) and t.jours[index]
        local function trace(cx,n,c)
            local hauteur=(bas-S(100))*n/maximum
            if n>0 then H.Boite(cx-largeur/2,bas-math.max(2,hauteur),largeur,math.max(2,hauteur),S(4),c) end
        end
        for i,j in ipairs(t.jours) do
            local x=marge+(i-0.5)*pas
            if survol==j then H.Boite(x-pas/2,S(72),pas,bas-S(46),S(9),C.Actif,145) end
            trace(x-largeur/2-S(2),j.avant,precedent)
            trace(x+largeur/2+S(2),j.n,C.Armure)
            local sommet=bas-(bas-S(100))*math.max(j.n,j.avant)/maximum
            libelle(j.n,"Nom",x+largeur/2+S(2),sommet-S(14),pas*0.65,C.Texte,1)
            libelle(j.date,"Petit",x,bas+S(17),pas-S(2),C.TexteGris,1)
        end
        H.Rect(marge,bas,pw-2*marge,1,C.F4Ligne)
        H.Rect(marge,ph-S(40),pw-2*marge,1,C.F4Ligne)
        local aide="Chaque journée commence à "..t.heure..". Survole une date pour comparer."
        if survol then
            aide="Dès le "..survol.date.." à "..t.heure.."   ·   "..survol.n.." tickets contre "..survol.avant.." une semaine plus tôt"
        end
        libelle(aide,"Texte",marge,ph-S(20),pw-2*marge,survol and C.Texte or C.TexteGris)
    end
    return b
end

local function suivi(parent,x,w,h,t)
    local nom="Suivi de l’équipe"
    local fond=vgui.Create("EditablePanel",parent)
    fond:SetPos(x,0) fond:SetSize(w,h)
    fond.Paint=function(_,pw,ph)
        H.Boite(0,0,pw,ph,S(14),C.Carte)
        libelle(nom,"Nom",S(18),S(26),pw-S(36),C.Texte)
    end
    local liens={
        {"Tickets encore ouverts","Toutes périodes confondues",t.attente,"chat",t.attente>0 and C.Faim or C.Vert,
            peut(A.tickets) and function() archive={} M.Page("archives") end},
        {"Alertes à examiner","Sur "..t.incidents.." créées en 7 jours",t.examiner,"warning",t.examiner>0 and C.Faim or C.Vert,
            peut(F.equipe) and peut(A.logs_staff) and ouvrir("alertes")}
    }
    local pas=(h-S(58))/#liens
    for i,d in ipairs(liens) do
        local b=M.Bouton(fond)
        b:SetPos(S(9),S(48)+(i-1)*pas)
        b:SetSize(w-S(18),pas)
        if d[6] then b.DoClick=d[6] else b:SetCursor("arrow") end
        b.Paint=function(self,pw,ph)
            if d[6] and self:IsHovered() then H.Boite(0,0,pw,ph,S(10),C.Survol) end
            if i>1 then H.Rect(S(9),0,pw-S(18),1,C.F4Ligne) end
            H.Icone(d[4],S(20),ph/2,S(16),d[5])
            libelle(d[1],"Nom",S(40),ph/2-S(11),pw-S(115),C.Texte)
            libelle(d[2],"Petit",S(40),ph/2+S(11),pw-S(88),C.TexteGris)
            libelle(d[3],"Titre",pw-S(30),ph/2-S(6),S(52),d[5],2)
            if d[6] then H.Icone("right",pw-S(13),ph/2,S(12),C.TexteGris) end
        end
    end
end

page("rapports","Rapport hebdomadaire","timer",F.direction,function(zone)
    charger(zone,"rapports",{},function(v,t,reload)
        local petit=v.w<S(670)
        local entete=v.bloc(S(petit and 100 or 60))
        entete.Paint=function(_,pw)
            libelle("Les 7 derniers jours","Titre",0,S(14),pw,C.Texte)
            libelle(t.periode,"Texte",0,S(39),pw,C.TexteGris)
        end
        local copier=T.PetitBouton(entete,"Copier le rapport","copy",C.Or,function()
            SetClipboardText(t.texte) info("Rapport copié.")
        end)
        local maj=T.PetitBouton(entete,"Actualiser",nil,nil,reload)
        local x=petit and 0 or v.w-copier:GetWide()-maj:GetWide()-S(8)
        local y=S(petit and 58 or 9)
        maj:SetPos(x,y)
        copier:SetPos(x+maj:GetWide()+S(8),y)
        indicateurs(v,t)
        local max=1
        for _,j in ipairs(t.jours) do max=math.max(max,j.n,j.avant) end
        local large=v.w>=S(840)
        local droite=large and math.max(S(324),math.floor(v.w*0.34)) or v.w
        local hauteur=S(314)
        local graph=graphique(v,t,large and v.w-droite-S(12) or v.w,hauteur,max)
        if large then
            local support=vgui.Create("EditablePanel",v.sc)
            local _,gy=graph:GetPos()
            support:SetPos(v.w-droite,gy) support:SetSize(droite,hauteur)
            suivi(support,0,droite,hauteur,t)
        else
            suivi(v.bloc(S(254)),0,droite,S(254),t)
        end
        local note=v.bloc(S(34))
        note.Paint=function(_,pw,ph)
            libelle("Le temps de service compte uniquement les sessions commencées et terminées sur la période.","Petit",0,ph/2,pw,C.TexteGris)
        end
        local bas=v.bloc(S(56))
        bas.Paint=function(_,pw,ph)
            H.Boite(0,0,pw,ph,S(11),C.Carte)
            H.Rond(S(20),ph/2,S(4),t.actif and C.Vert or C.TexteGris)
            libelle("Envoi Discord","Section",S(34),ph/2,S(124),C.Texte)
            local texte=t.actif and "Chaque dimanche à 20 h, heure de Paris" or "Désactivé · Aucun canal de direction configuré"
            libelle(texte,"Texte",pw-S(16),ph/2,pw-S(164),C.TexteGris,2)
        end
    end)
end)
end
page("direction","Direction","admin",F.direction,function(zone)
    local d={}
    charger(zone,"direction",d,function(v,t,reload,l)
        v.actions({{"Permissions ULib",function() RunConsoleCommand("xgui","show","groups") end},{"Rapport",ouvrir("rapports")}})
        v.titre("Configuration des alertes")
        local seuils=t.seuils or F.seuils
        local seuilActions={}
        for _,k in ipairs({{"service","Hors service / 5 min"},{"teleportations","Téléportations / min"},{"bans","Bans / 2 min"},{"remboursements","Remboursements / 30 min"},{"noclip","Noclip (secondes)"}}) do
            seuilActions[#seuilActions+1]={k[2].." · "..seuils[k[1]],function()
                saisie("Modifier un seuil",k[2],function(val)
                    modifier("seuil",{type=k[1],texte=val},reload)
                end,tostring(seuils[k[1]]))
            end}
        end
        v.actions(seuilActions)
        v.titre("Historique administratif")
        v.pages(d,l,reload)
        liste(v,l,function(r) v.ligne(r.cree.." · "..r.nom.." · "..r.genre,r.sujet) end)
    end)
end)

