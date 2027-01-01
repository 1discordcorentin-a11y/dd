-- oink.industries
-- lua source: addons/lp_suivi/lua/lp_suivi/cl_f6.lua
-- Extension du menu F6. Chargement après les autoruns LP.
local zone, M, H, S, C, P, L
local numero, mot, ouverts, dernier = 0, "", true, 0
local function requete(op,sid,id,motif)
    if not IsValid(zone) then return end
    local delai=math.max(0,dernier+0.22-RealTime())
    timer.Create("LPSuivi.Demande",delai,1,function()
        if not IsValid(zone) then return end
        dernier=RealTime()
        net.Start("LPSuivi.F6")
        net.WriteUInt(op,3)
        if op==0 then
            net.WriteUInt(numero,12) net.WriteBool(ouverts) net.WriteString(LPCore.Couper(mot,64))
        else
            net.WriteString(sid) net.WriteUInt(id or 0,32) net.WriteString(LPCore.Couper(motif or "",120))
        end
        net.SendToServer()
    end)
end
local function liste() requete(0) end
local function couleur(n)
    if n>=80 then return C.Rouge end
    if n>=60 then return {255,149,85} end
    if n>=40 then return {238,194,81} end
    if n>=20 then return {133,185,255} end
    return {116,211,169}
end
local function texte(t,font,x,y,c,w)
    H.Texte(H.Couper(t,font,math.max(w,1)),font,x,y,c)
end
local function bouton(parent,x,y,w,t,fn,accent)
    local b=M.Bouton(parent)
    b:SetPos(x,y) b:SetSize(w,S(34))
    b.Paint=function(self,bw,bh)
        H.Boite(0,0,bw,bh,S(8),self:IsHovered() and C.Survol or (accent and C.Actif or C.Champ))
        H.Texte(H.Couper(t,P.Bouton,bw-S(8)),P.Bouton,bw/2,(bh-L.Bouton)/2,C.Texte,255,1)
    end
    b.DoClick=fn
    return b
end
local function defiler(x,y,w,h)
    local sc=vgui.Create("DScrollPanel",zone)
    sc:SetPos(x,y) sc:SetSize(w,h) M.Defilement(sc)
    return sc
end
local function tableau(r,w,h)
    local x=S(20)
    local largeur=w-2*x
    local recherche=M.ChampTexte(zone,largeur-S(329),S(34),"Nom RP ou SteamID64",function(v)
        mot=v numero=0
    end)
    recherche:SetPos(x,S(14)) recherche.saisie:SetValue(mot)
    recherche.saisie.OnEnter=liste
    bouton(zone,w-x-S(320),S(14),S(102),"Rechercher",liste,true)
    bouton(zone,w-x-S(211),S(14),S(115),ouverts and "À traiter" or "Tous",function()
        ouverts=not ouverts numero=0 liste()
    end,ouverts)
    bouton(zone,w-x-S(89),S(14),S(89),"Actualiser",liste)
    local sc=defiler(x,S(120),largeur,h-S(183))
    local critiques,eleves,surveilles=0,0,0
    for _,d in ipairs(r.rows) do
        local n=tonumber(d.score)
        if n>=80 then critiques=critiques+1 elseif n>=40 then eleves=eleves+1 elseif n>=20 then surveilles=surveilles+1 end
    end
    local ww=largeur-S(12)
    local cols={S(12),ww*0.11,ww*0.39,ww*0.58,ww*0.70}
    zone.Paint=function()
        H.Texte(string.format("Sur cette page     %d critiques      %d à risque      %d à surveiller",critiques,eleves,surveilles),P.Nom,x,S(58),C.Texte)
        for k,t in ipairs({"Score","Joueur","Métier","Ouverts","Dernier fait"}) do
            H.Texte(t,P.Section,x+cols[k],S(91),C.TexteGris)
        end
        if #r.rows==0 then H.Texte("Aucun dossier pour ce filtre.",P.Nom,x,S(120),C.TexteDoux) end
        H.Texte("Page "..(numero+1).."   ·   Un signalement demande vérification.",P.Petit,x,h-S(39),C.TexteGris)
    end
    for j,d in ipairs(r.rows) do
        local b=M.Bouton(sc)
        b:SetPos(0,(j-1)*S(63)) b:SetSize(ww,S(57))
        local n=tonumber(d.score)
        b.Paint=function(self,bw,bh)
            H.Boite(0,0,bw,bh,S(9),self:IsHovered() and C.Survol or C.Carte)
            H.Texte(tostring(n),P.Titre,cols[1],(bh-L.Titre)/2,couleur(n))
            texte(d.nom,P.Nom,cols[2],S(7),C.Texte,cols[3]-cols[2]-S(8))
            texte(d.sid,P.Petit,cols[2],S(30),C.TexteDoux,cols[3]-cols[2]-S(8))
            texte(d.metier,P.Texte,cols[3],(bh-L.Texte)/2,C.TexteGris,cols[4]-cols[3]-S(6))
            H.Texte(tostring(d.ouverts),P.Nom,cols[4],(bh-L.Nom)/2,C.Texte)
            texte(d.dernier or "",P.Texte,cols[5],S(8),C.Texte,bw-cols[5]-S(6))
            texte(M.DateCourte(tonumber(d.maj)),P.Petit,cols[5],S(30),C.TexteGris,bw-cols[5])
        end
        M.LierLigneJoueur(b,d.sid,d.nom)
        b.DoClick=function() requete(1,d.sid) end
    end
    if numero>0 then bouton(zone,w-x-S(208),h-S(50),S(103),"Précédente",function() numero=numero-1 liste() end) end
    if r.suite then bouton(zone,w-x-S(98),h-S(50),S(98),"Suivante",function() numero=numero+1 liste() end) end
end
local function dossier(r,w,h)
    local i,sid=r.incident,r.sid
    local p=player.GetBySteamID64(sid)
    M.LienJoueur(zone,S(125),S(20),w-S(327),L.Nom,sid,r.nom)
    local pad=S(18)
    local gauche=math.floor(w*0.32)
    local x=gauche+pad
    local largeur=w-x-pad
    bouton(zone,pad,S(13),S(93),"Retour",liste)
    bouton(zone,w-pad-S(100),S(13),S(100),"Actualiser",function() requete(1,sid) end)
    zone.Paint=function()
        texte(r.nom.."   ·   "..sid.."   ·   "..(IsValid(p) and "En ligne" or "Hors ligne"),P.Nom,S(125),S(20),C.Texte,w-S(327))
        H.Texte(r.score.."/100",P.Nom,w-S(191),S(20),couleur(r.score))
        H.Texte("Signalements ("..#r.liste..")",P.Section,pad,S(64),C.TexteGris)
        texte("Détail du "..os.date("%d/%m/%Y à %H:%M:%S",i.date),P.Section,x,S(64),C.TexteGris,largeur)
    end
    local sc=defiler(pad,S(93),gauche-pad,h-S(110))
    local sel=0
    for n=#r.liste,1,-1 do
        local e=r.liste[n]
        local b=M.Bouton(sc)
        local y=(#r.liste-n)*S(66)
        if e.id==i.id then sel=y end
        b:SetPos(0,y) b:SetSize(gauche-pad-S(12),S(60))
        b.Paint=function(self,bw,bh)
            H.Boite(0,0,bw,bh,S(8),i.id==e.id and C.Actif or (self:IsHovered() and C.Survol or C.Carte))
            texte(e.titre,P.Nom,S(10),S(9),C.Texte,bw-S(20))
            texte(M.DateCourte(e.date).."  ·  "..(e.etat or "À traiter"),P.Petit,S(10),S(32),C.TexteGris,bw-S(20))
        end
        b.DoClick=function() requete(1,sid,e.id) end
    end
    timer.Simple(0,function() if IsValid(sc) then sc:GetVBar():SetScroll(math.max(0,sel-S(80))) end end)
    local actions={}
    local function action(t,fn) actions[#actions+1]={t,fn} end
    action("Logs",function() M.LogsDuJoueur(sid,r.nom) end)
    if LPMod.Peut(LocalPlayer(),LPMod.Acces.casier) then
        action("Casier",function() LPMod.Casier.vue={sid=sid,nom=r.nom} M.Page("casiers") end)
    end
    if IsValid(p) then
        action("Fiche / sanctions",function() if IsValid(p) then M.OuvrirSur(p) end end)
        for _,id in ipairs({"spectate","goto","freeze","unfreeze"}) do
            local def=LPMod.ActionsParId[id]
            if p~=LocalPlayer() and def and LPMod.Peut(LocalPlayer(),def.acces) and LPMod.PeutCibler(LocalPlayer(),p,def.acces) then
                action(def.nom,function() if IsValid(p) then M.Executer(def,p,"Suivi #"..i.id) end end)
            end
        end
    end
    local nb=math.max(2,math.floor(largeur/S(143)))
    local lignes=math.ceil(#actions/nb)
    local y=h-pad-S(41)*lignes
    for k,a in ipairs(actions) do
        bouton(zone,x+((k-1)%nb)*largeur/nb,y+math.floor((k-1)/nb)*S(41),largeur/nb-S(5),a[1],a[2])
    end
    if r.responsable and sid~=LocalPlayer():SteamID64() then
        y=y-S(47)
        local function verifier(op,titre)
            local ouvrirDialogue = LPHud and LPHud.DemanderTexte or Derma_StringRequest
            ouvrirDialogue(titre,r.nom.." · Motif obligatoire (3 caractères minimum)","",function(m)
                if #string.Trim(m)<3 then H.Notifier("Précise le motif.",1) return end
                requete(op,sid,op==4 and r.liste[#r.liste].id or i.id,m)
            end,nil,"Enregistrer","Annuler", LPHud and LPHud.DemanderTexte and function(m)
                if #string.Trim(m) < 3 then return "Précise le motif avant d’enregistrer." end
            end or nil)
        end
        for k,t in ipairs({"Confirmer","Faux positif","Score à zéro"}) do
            local op,lib=k+1,t
            if k==3 or not i.etat then
                bouton(zone,x+(k-1)*largeur/3,y,largeur/3-S(5),lib,function() verifier(op,lib) end,true)
            end
        end
    end
    local detail=defiler(x,S(93),largeur,y-S(103))
    local pos=0
    local function ligne(t,font,c)
        local l=vgui.Create("DLabel",detail)
        l:SetPos(0,pos) l:SetWide(largeur-S(16))
        l:SetFont(font) l:SetTextColor(Color(c[1],c[2],c[3])) l:SetWrap(true)
        l:SetText(t) l:SetAutoStretchVertical(true) l:SizeToContentsY()
        pos=pos+l:GetTall()+S(7)
    end
    ligne(i.titre,P.Titre,C.Texte)
    ligne(i.nom.."  ·  "..i.metier.."  ·  "..(i.etat or "À examiner").."  ·  "..i.solde.." pt(s) actifs",P.Nom,C.TexteGris)
    ligne(i.detail,P.Texte,C.Texte)
    if r.debut then ligne("Premier personnage le "..os.date("%d/%m/%Y",r.debut),P.Petit,C.TexteGris) end
    if IsValid(p) then ligne("Temps de jeu · "..H.Duree(H.TempsJeu(p)),P.Petit,C.TexteGris) end
    if r.tickets then ligne("Tickets récents du compte · "..r.tickets,P.Petit,C.TexteGris) end
    if i.etat then ligne(i.par.." · "..M.DateCourte(i.traite).." · "..i.motif,P.Petit,C.TexteGris) end
    pos=pos+S(9)
    ligne("Chronologie avant le signalement",P.Section,C.TexteDoux)
    if #i.trace==0 then ligne("Aucun autre événement enregistré.",P.Petit,C.TexteGris) end
    for _,v in ipairs(i.trace) do ligne(v,P.Log,C.Texte) end
end
net.Receive("LPSuivi.F6",function()
    local n=net.ReadUInt(16)
    if not IsValid(zone) then return end
    local data=util.Decompress(net.ReadData(n),200000)
    local r=data and util.JSONToTable(data,false,true)
    if not r then return end
    zone:Clear() zone.Paint=nil
    if r.erreur then
        bouton(zone,S(20),S(18),S(120),"Recharger",liste)
        zone.Paint=function() H.Texte(r.erreur,P.Nom,S(20),S(72),C.Texte) end
    elseif r.rows then tableau(r,zone:GetSize()) else dossier(r,zone:GetSize()) end
end)
local function installer()
    if not (LPMod and LPMod.Panneau and LPHud) then return end
    M,H=LPMod.Panneau,LPHud
    S,C,P,L=H.S,H.Config.Couleurs,M.P,M.L
    M.PagesExtra=M.PagesExtra or {}
    for k,pe in ipairs(M.PagesExtra) do if pe.id=="suivi" then table.remove(M.PagesExtra,k) break end end
    M.PagesExtra[#M.PagesExtra+1]={id="suivi",titre="Suivi",icone="eye",acces=LPMod.Acces.logs,
        construire=function(parent)
            zone=vgui.Create("DPanel",parent)
            zone:SetSize(parent:GetSize())
            zone.Paint=function() H.Texte("Chargement des dossiers…",P.Nom,S(20),S(22),C.TexteGris) end
            liste()
        end}
end
timer.Simple(0,installer)
hook.Add("InitPostEntity","LPSuivi.F6",installer)

