-- oink.industries
-- lua source: addons/lp_incendies/lua/lp_incendies/cl_interventions.lua
local H, I = LPHud, LPInc
if not H then return end
local S, C = H.S, H.Config.Couleurs
local canal = "LPInc.Interventions"
local page
local origines = { auto="Automatique", molotov="Molotov", joueur="Joueur", vehicule="Véhicule", staff="Staff" }

local function envoyer(op,id)
    net.Start(canal)
    net.WriteString(op)
    if id then net.WriteUInt(id,32) end
    net.SendToServer()
end

net.Receive(canal,function()
    local op = net.ReadString()
    if op=="confirmer" then
        H.Confirmer("Éteindre tous les foyers de la carte, y compris les joueurs, véhicules et props en feu ?",
            "Extinction générale","Tout éteindre",function() envoyer("tout") end)
    elseif op=="etat" then
        local pause = net.ReadUInt(16)
        local liste = net.ReadTable()
        if IsValid(page) and I.EnIntervention(LocalPlayer()) then page:Afficher(liste,pause) end
    end
end)

local function lieu(pos)
    local proche, d = nil, 2200^2
    for _,l in ipairs((H.Config.Minimap or {}).Lieux or {}) do
        if l.pos then
            local ecart = (l.pos.x-pos.x)^2+(l.pos.y-pos.y)^2
            if ecart<d then proche,d=l.nom,ecart end
        end
    end
    return (proche and ("Près de " .. proche .. "   ·   ") or "") ..
        ("%d, %d, %d"):format(pos.x,pos.y,pos.z)
end

local function construire(parent)
    -- Le panneau F6 réutilise le même parent quand on change de rubrique.
    local zone=vgui.Create("EditablePanel",parent)
    zone:SetSize(parent:GetWide(),parent:GetTall())
    page=zone
    local ply=LocalPlayer()
    local titre=LPMod.Police("IncTitre",700,16)
    local texte=LPMod.Police("IncTexte",600,13)
    local petit=LPMod.Police("IncPetit",500,11)
    local w=zone:GetWide()
    local function bouton(parent,x,y,l,label,fn,danger)
        local b=vgui.Create("DButton",parent)
        b:SetPos(x,y)
        b:SetSize(l,S(34))
        b:SetText("")
        b.Paint=function(self,bw,bh)
            local fond = danger and (self:IsHovered() and {150,55,59} or {102,42,52})
                or (self:IsHovered() and C.ActifBord or C.Actif)
            H.Boite(0,0,bw,bh,S(10),fond)
            local nom=isfunction(label) and label() or label
            H.Texte(nom,petit,bw/2,(bh-H.Hauteur(petit))/2,C.Texte,255,1)
        end
        b.DoClick=fn
        return b
    end
    local liste=vgui.Create("DScrollPanel",zone)
    liste:SetPos(S(18),S(126))
    liste:SetSize(w-S(36),zone:GetTall()-S(144))
    local pauseFin, total, nb, prochain = 0, nil, 0, 0
    local pause=bouton(zone,S(18),S(74),S(195),function()
        return pauseFin>CurTime() and "Reprendre les départs" or "Suspendre 15 min"
    end,function() envoyer(pauseFin>CurTime() and "reprise" or "pause") end)
    local tout=bouton(zone,w-S(168),S(74),S(150),"Tout éteindre",function() envoyer("demande") end,true)
    local function actualiser()
        local actif=I.EnIntervention(ply)==true
        local admin=actif and I.GestionGlobale(ply)
        liste:SetVisible(actif)
        pause:SetVisible(admin and total~=nil)
        tout:SetVisible(admin and total~=nil)
        if not actif then
            if total then liste:Clear() zone.derniere=nil end
            total=nil
            return
        end
        if RealTime()>=prochain then
            prochain=RealTime()+4
            envoyer("etat")
        end
    end
    zone.Think=actualiser
    zone.Paint=function()
        if not I.EnIntervention(ply) then
            H.Texte("Passe en service staff pour gérer les incendies.",texte,S(20),S(22),C.TexteGris)
            return
        end
        local resume=total and ("%d incendie%s   ·   %d foyer%s"):format(total,total>1 and "s" or "",nb,nb>1 and "s" or "") or "Chargement…"
        H.Texte(resume,titre,S(20),S(14),C.Texte)
        if not total then return end
        local t=math.max(0,math.ceil(pauseFin-CurTime()))
        local statut=t>0 and ("Départs automatiques suspendus   ·   %02d:%02d"):format(math.floor(t/60),t%60) or "Départs automatiques actifs"
        H.Texte(statut,petit,S(20),S(45),t>0 and C.Faim or C.Vert)
        if total==0 then H.Texte("Aucun incendie en cours.",texte,w/2,S(170),C.TexteGris,255,1) end
    end
    function zone:Afficher(lignes,secondes)
        total,nb,pauseFin=#lignes,0,CurTime()+secondes
        local signature={}
        for _,d in ipairs(lignes) do
            nb=nb+d.nb
            signature[#signature+1]=d.id..":"..d.nb..":"..tostring(d.pos)
        end
        local cle=table.concat(signature,"|")
        if self.derniere==cle then return end
        self.derniere=cle
        local scroll=liste:GetVBar():GetScroll()
        liste:Clear()
        for _,d in ipairs(lignes) do
            local ligne=liste:Add("DPanel")
            ligne:Dock(TOP)
            ligne:DockMargin(0,0,S(5),S(8))
            ligne:SetTall(S(82))
            local nom=("#%d   ·   %s   ·   %s"):format(d.id,origines[d.source] or "Autre",d.nom)
            local adresse=lieu(d.pos)
            local aller
            if LPMod.Peut(ply,"ulx goto") then
                aller=bouton(ligne,0,S(24),S(95),"Aller sur place",function() envoyer("aller",d.id) end)
            end
            local fin=bouton(ligne,0,S(24),S(90),"Éteindre",function() envoyer("depart",d.id) end,true)
            ligne.PerformLayout=function(_,lw)
                fin:SetX(lw-S(102))
                if aller then aller:SetX(lw-S(205)) end
            end
            ligne.Paint=function(_,lw,lh)
                local libre=lw-S(aller and 230 or 125)
                H.Boite(0,0,lw,lh,S(12),C.Carte)
                H.Texte(H.Couper(nom,texte,libre),texte,S(14),S(10),C.Texte)
                H.Texte(H.Couper(adresse,petit,libre),petit,S(14),S(34),C.TexteGris)
                local dist=ply:GetPos():Distance(d.pos)
                local distance=H.GPS and H.GPS.TexteDistance(dist) or math.Round(dist).." u"
                H.Texte(d.nb.." foyer"..(d.nb>1 and "s" or "").."   ·   "..distance,petit,S(14),S(55),C.Faim)
            end
        end
        liste:InvalidateLayout(true)
        liste:GetVBar():SetScroll(scroll)
    end
    actualiser()
end

local function inscrire()
    local m=LPMod and LPMod.Panneau
    if not m then return end
    m.PagesExtra=m.PagesExtra or {}
    local def={id="incendies",titre="Incendies",icone="warning",acces=LPMod.Acces.service,construire=construire}
    for i,p in ipairs(m.PagesExtra) do
        if p.id==def.id then m.PagesExtra[i]=def return end
    end
    m.PagesExtra[#m.PagesExtra+1]=def
end
hook.Add("LPMod_PreparerPages","LPInc.F6",inscrire)
hook.Add("InitPostEntity","LPInc.F6",inscrire)
timer.Simple(0,inscrire)

