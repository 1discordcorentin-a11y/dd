-- oink.industries
-- lua source: addons/lp_consultations/lua/lp_consultations/cl_communaute.lua
return function(send)
local parent
local tabs={{"disponibles","À découvrir"},{"participations","Mes réponses"},{"bilans","Décisions et bilans"},{"idees","Mes idées"}}
local function demander(vue,page) send("communaute",{vue=vue,page=page or 1}) end
hook.Add("LPConsultations_F4","LP.Consultations",function(p)
    parent=p
    demander("disponibles")
    return true
end)
return function(d)
    if not IsValid(parent) then return end
    local H=LPHud
    local S=H.S
    local orFin,texte,gris,fond=Color(198,163,94),Color(243,239,227),Color(155,164,185),Color(19,30,54)
    local f=H.Police("ConsF4",600,16)
    local titre=H.Police("ConsF4Titre",800,23)
    parent:Clear()
    parent.Paint=function() end
    local w,h=parent:GetWide(),parent:GetTall()
    local function bouton(p,x,y,l,nom,actif,fn)
        local b=vgui.Create("DButton",p)
        b:SetPos(x,y)
        b:SetSize(l,S(42))
        b:SetText("")
        b.Paint=function(self,a,m)
            draw.RoundedBox(S(10),0,0,a,m,actif and orFin or self:IsHovered() and Color(34,48,77) or fond)
            draw.SimpleText(nom,f,a/2,m/2,actif and fond or texte,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        end
        b.DoClick=fn
    end
    for i,t in ipairs(tabs) do
        bouton(parent,(i-1)*math.floor(w/4),0,math.floor(w/4)-S(6),t[2],d.vue==t[1],function() demander(t[1]) end)
    end
    local sc=vgui.Create("DScrollPanel",parent)
    if LPHud and LPHud.StyliserListe then LPHud.StyliserListe(sc) end
    sc:SetPos(0,S(58))
    sc:SetSize(w,h-S(119))
    local y=0
    local function bloc(n)
        local p=vgui.Create("DPanel",sc)
        p:SetPos(0,y)
        p:SetSize(w-S(24),n)
        p.Paint=function(_,a,b) draw.RoundedBox(S(12),0,0,a,b,fond) end
        y=y+n+S(12)
        return p
    end
    if d.vue=="idees" and d.page==1 then
        local p=bloc(S(158))
        local e=vgui.Create("DTextEntry",p)
        e:SetPos(S(16),S(18))
        e:SetSize(w-S(264),S(122))
        e:SetFont(f)
        e:SetMultiline(true)
        e:SetDrawBackground(false)
        e:SetTextColor(texte)
        e:SetCursorColor(orFin)
        e:SetPlaceholderText("Une idée pour améliorer la ville ? 500 caractères maximum. Ton compte sera visible du staff.")
        bouton(p,w-S(232),S(58),S(183),"Envoyer mon idée",true,function()
            local v=string.Trim(e:GetValue())
            if v=="" or (utf8.len(v) or 501)>500 then return H.Notifier("Écris entre 1 et 500 caractères.",1) end
            send("proposer",{texte=v})
        end)
    end
    if #d.lignes==0 then
        local vide=bloc(S(84))
        vide.Paint=function() draw.SimpleText("Rien à afficher sur cette page.",f,S(18),S(28),gris) end
    end
    for _,v in ipairs(d.lignes) do
        local lignes={}
        local function ajouter(str,font,col,pas)
            if not str or str=="" then return end
            for _,ligne in ipairs(H.Lignes(str,font,w-S(300),100)) do
                lignes[#lignes+1]={ligne,font,col,pas}
            end
        end
        ajouter(v.titre,titre,texte,32)
        ajouter(v.texte,f,texte,24)
        ajouter(v.statut or (d.vue=="idees" and "Nouvelle"),f,orFin,24)
        ajouter(v.decision,f,orFin,24)
        ajouter(v.retour,f,gris,24)
        local haut=S(38)
        for _,l in ipairs(lignes) do haut=haut+S(l[4]) end
        local p=bloc(math.max(S(84),haut))
        local paint=p.Paint
        p.Paint=function(self,a,b)
            paint(self,a,b)
            local pos=S(16)
            for _,l in ipairs(lignes) do draw.SimpleText(l[1],l[2],S(20),pos,l[3]) pos=pos+S(l[4]) end
        end
        if d.vue=="disponibles" or v.publie then
            bouton(p,w-S(232),(p:GetTall()-S(42))/2,S(183),v.publie and "Voir le bilan" or "Participer",true,function()
                send("consulter",{id=v.id,bilan=v.publie})
            end)
        end
    end
    if d.page>1 then bouton(parent,0,h-S(46),S(160),"Précédente",false,function() demander(d.vue,d.page-1) end) end
    if d.suite then bouton(parent,w-S(166),h-S(46),S(160),"Suivante",false,function() demander(d.vue,d.page+1) end) end
end
end

