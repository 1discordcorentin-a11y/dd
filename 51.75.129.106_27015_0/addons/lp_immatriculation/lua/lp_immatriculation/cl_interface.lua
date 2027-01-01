-- oink.industries
-- lua source: addons/lp_immatriculation/lua/lp_immatriculation/cl_interface.lua
if not LPGarage then return end
local I = LPImmat
local encre, orLP = Color(11, 20, 40), Color(198, 163, 94)
local doux, clair = Color(155, 164, 185), Color(19, 30, 54)
local ivoire, bord = Color(243, 239, 227), Color(34, 48, 77)
for nom, taille in pairs({ Titre = 23, Plaque = 19, Texte = 17, Petit = 14 }) do
    surface.CreateFont("LPImmat" .. nom, { font = LPHud and LPHud.Config.Polices[700] or "Roboto", size = taille, weight = 700, extended = true })
end
local function texte(s, police, x, y, couleur, align)
    draw.SimpleText(s, "LPImmat" .. police, x, y, couleur, align or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function vise()
    local e = LocalPlayer():GetEyeTrace().Entity
    for i = 1, 4 do
        if not IsValid(e) then return end
        if e:GetNWString(I.Cle, "") ~= "" then return e end
        e = e:GetParent()
    end
end

local function requete(action,id,valeur)
    net.Start("LPImmat.Guichet")
    net.WriteString(action)
    net.WriteUInt(id or 0,32)
    net.WriteString(valeur or "")
    net.SendToServer()
end

local lecture, prochain = {}, 0
-- Même gabarit que les repères joueurs du mode staff.
local H, S = LPHud, LPHud.S
local policePlaque = H.Police("ImmatRepere",800,16)
local policeDetail = H.Police("ImmatDetail",600,13)
local fondRepere, detailRepere, alerteRepere = {11,20,40}, {221,231,244}, {255,195,102}
hook.Add("HUDPaint", "LPImmat", function()
    local p = LocalPlayer()
    if not IsValid(p) or not I.Staff(p) then return end
    local e = vise()
    if not e or e:GetPos():DistToSqr(p:GetPos()) > 1800^2 then return end
    local plaque = e:GetNWString(I.Cle, "")
    if plaque == "" then return end
    local point = e:LocalToWorld(Vector(0, 0, e:OBBMaxs().z + 10)):ToScreen()
    if not point.visible then return end
    if RealTime() >= prochain then
        prochain = RealTime()+1.5
        requete("lecture",e:EntIndex())
    end
    local fraude = lecture.id==e:EntIndex() and lecture.plaque==plaque and lecture.fin>RealTime()
    local limite = S(196)
    local id = "#" .. e:EntIndex()
    local modele = H.Couper(LPGarage.NomVehicule(e:GetClass()),policeDetail,limite-H.Largeur(id,policeDetail)-S(12))
    local largeur = math.max(H.Largeur(plaque,policePlaque),H.Largeur(modele,policeDetail)+S(12)+H.Largeur(id,policeDetail))
    local nom, alerte
    if fraude then
        nom = H.Couper(lecture.nom,policeDetail,limite-H.Largeur(plaque,policePlaque)-S(12))
        alerte = "Falsifiée · Officielle "..lecture.officielle
        largeur = math.max(largeur,H.Largeur(plaque,policePlaque)+S(12)+H.Largeur(nom,policeDetail),H.Largeur(alerte,policeDetail))
    end
    local titre, info = H.Hauteur(policePlaque), H.Hauteur(policeDetail)
    local w = largeur+S(12)
    local h = titre+(info+S(1))*(fraude and 2 or 1)+S(6)
    local x = math.Clamp(math.floor(point.x-w/2),S(3),ScrW()-w-S(3))
    local y = math.Clamp(math.floor(point.y-h-S(4)),S(3),ScrH()-h-S(3))
    H.Boite(x,y,w,h,S(5),fondRepere,fraude and 218 or 180)
    x,y = x+S(6),y+S(3)
    H.Texte(plaque,policePlaque,x,y,H.Config.Couleurs.Texte)
    if fraude then H.Texte(nom,policeDetail,x+largeur,y+(titre-info)/2,detailRepere,255,2) end
    y = y+titre+S(1)
    H.Texte(modele,policeDetail,x,y,detailRepere)
    H.Texte(id,policeDetail,x+largeur,y,detailRepere,225,2)
    if fraude then H.Texte(alerte,policeDetail,x,y+info+S(1),alerteRepere) end
end)

local function demander(action, id, valeur)
    net.Start("LPImmat")
    net.WriteString(action)
    if id then net.WriteUInt(id, 32) end
    if valeur then net.WriteString(valeur) end
    net.SendToServer()
end

local function verifierPlaque(s)
    if not I.Normaliser(s:sub(1, 24)) then return "Exemples acceptés   AB-123-CD ou SV-000001" end
end

function I.ConfirmerRestauration(e)
    if not I.PeutRestaurerPlaque(LocalPlayer()) then return end
    local numero=IsValid(e) and e:GetNWString(I.Cle,"") or ""
    if numero=="" or numero:match("^SV%-%d+$") then
        return notification.AddLegacy("Vise un véhicule personnel immatriculé à l’arrêt.",1,4)
    end
    local id=e:EntIndex()
    LPHud.Confirmer("Plaque visible · "..numero.."\nRétablir le numéro officiel et supprimer le faux document éventuel ?",
        "Dépannage","Restaurer la plaque",function()
            requete("depannage",id,numero)
        end,"Annuler")
end

function I.Rechercher()
    if LPPolice and LPPolice.EstAgent(LocalPlayer()) and not I.Staff(LocalPlayer()) then
        return LPPolice.OuvrirTablette("siv")
    end
    local e = I.Staff(LocalPlayer()) and vise()
    local ouvrirDialogue = LPHud and LPHud.DemanderTexte or Derma_StringRequest
    ouvrirDialogue("Registre des immatriculations", "Plaque complète du véhicule", e and e:GetNWString(I.Cle) or "",
        function(s) demander("chercher", nil, s:sub(1,24)) end, nil, "Rechercher", "Annuler", LPHud and LPHud.DemanderTexte and verifierPlaque or nil)
end

hook.Add("LPHud_MenuC", "LPImmat", function(items)
    local function ajouter(label, fn)
        table.insert(items, { label = label, icone = "card", fn = function()
            if LPHud.MenuC and LPHud.MenuC.Fermer then LPHud.MenuC.Fermer() end
            fn()
        end })
    end
    ajouter("Mes cartes grises", function() demander("liste") end)
    if I.PeutRestaurerPlaque(LocalPlayer()) then
        ajouter("Restaurer la plaque officielle",function() I.ConfirmerRestauration(vise()) end)
    end
    if LPPolice and LPPolice.EstAgent(LocalPlayer()) then
        ajouter("Contrôler le VIN", function() requete("inspecter") end)
    end
    if I.Acces(LocalPlayer()) then ajouter("Rechercher une plaque", I.Rechercher) end
end)

local fenetre, presentation
local vert, ambre = Color(106, 217, 168), Color(241, 194, 110)
local papier, bleu = Color(240, 243, 248), Color(35, 75, 156)
local survol, actif = Color(27, 42, 69), Color(224, 188, 118)

local function icone(nom, x, y, taille, c)
    if LPHud and LPHud.Icone then LPHud.Icone(nom, x, y, taille, { c.r, c.g, c.b }) end
end

local function couper(s, police, largeur)
    if LPHud and LPHud.Couper then return LPHud.Couper(s, "LPImmat" .. police, largeur) end
    return s
end

local function plaque(numero, x, y)
    draw.RoundedBox(5, x, y, 142, 32, bleu)
    surface.SetDrawColor(papier)
    surface.DrawRect(x + 18, y, 106, 32)
    texte("F", "Petit", x + 9, y + 16, papier, 1)
    texte("75", "Petit", x + 133, y + 16, papier, 1)
    texte(numero, #numero > 9 and "Petit" or "Plaque", x + 71, y + 16, encre, 1)
end

local function bouton(parent, largeur, nom, fn, principal)
    local b = vgui.Create("DButton", parent)
    b:SetSize(largeur, 34)
    b:SetText("")
    b:SetCursor("hand")
    b.Paint = function(self, w, h)
        local pointe = self:IsHovered() or self.Depressed
        local fond = principal and (pointe and actif or orLP) or (pointe and survol or bord)
        draw.RoundedBox(8, 0, 0, w, h, fond)
        if nom then
            texte(nom, "Petit", w / 2, h / 2, principal and encre or ivoire, 1)
        else
            surface.SetDrawColor(pointe and ivoire or doux)
            for i = 0, 1 do
                surface.DrawLine(12 + i, 12, 22 + i, 22)
                surface.DrawLine(12 + i, 22, 22 + i, 12)
            end
        end
    end
    b.DoClick = fn
    return b
end

local function cadre(titre, symbole, largeur, hauteur, rubrique, accent)
    if IsValid(fenetre) then fenetre:Remove() end
    if IsValid(presentation) then presentation:Remove() end
    local voile
    if accent then
        voile = vgui.Create("EditablePanel")
        voile:SetSize(ScrW(), ScrH())
        voile:MakePopup()
        voile.Paint = function(_, w, h)
            surface.SetDrawColor(3, 8, 20, 156)
            surface.DrawRect(0, 0, w, h)
        end
    end
    local f = vgui.Create("EditablePanel", voile)
    f:SetSize(math.min(largeur, ScrW() - 32), math.min(hauteur, ScrH() - 32))
    f:Center()
    fenetre = f
    if voile then
        f.OnRemove = function() if IsValid(voile) then voile:Remove() end end
        voile.OnKeyCodePressed = function(_, key) if key == KEY_ESCAPE then f:Remove() end end
        f:RequestFocus()
    else
        f:MakePopup()
    end
    local fermer = bouton(f, 34, nil, function() f:Remove() end)
    fermer:SetPos(f:GetWide() - 54, 23)
    fermer:SetTooltip("Fermer")
    f.OnKeyCodePressed = function(self, touche)
        if touche == KEY_ESCAPE then self:Remove() end
    end
    f.Paint = function(self, w, h)
        draw.RoundedBox(18, 0, 0, w, h, bord)
        draw.RoundedBox(17, 1, 1, w - 2, h - 2, encre)
        draw.RoundedBox(12, 21, 19, 42, 42, clair)
        icone(symbole, 42, 40, 23, accent or orLP)
        texte(rubrique or "LIBERTY PARIS   /   HÔTEL DE VILLE", "Petit", 77, 27, accent or orLP)
        texte(couper(titre,"Titre",w-144), "Titre", 77, 49, ivoire)
        surface.SetDrawColor(bord)
        surface.DrawRect(21, 78, w - 42, 1)
        if self.contenu then self.contenu(w, h) end
    end
    return f
end

local active = {}
local function touche(commande, defaut)
    local nom = input.LookupBinding(commande)
    if not nom then return defaut end
    if nom == "mouse1" then return "Clic gauche" end
    if nom == "mouse2" then return "Clic droit" end
    return string.upper(nom)
end

local invite=include("lp_immatriculation/cl_invite.lua")
local inspection,placement
local function aideVisible()
    return not IsValid(fenetre) and not IsValid(presentation) and not vgui.CursorVisible()
end

function I.AideCarte()
    if not aideVisible() or placement or (inspection and CurTime()<inspection.fin) then return end
    if IsValid(I.GuichetVise(LocalPlayer())) then return end
    local recharger=touche("+reload","R")
    if not active.plaque then
        return invite("portefeuille","wallet","Mes cartes grises",{{recharger,"Choisir une carte"}})
    end
    invite("carte","card",active.modele or "Carte grise",{
        {touche("+attack","Clic gauche"),"Montrer"},
        {touche("+attack2","Clic droit"),"Consulter"},
        {recharger,"Changer"}
    },active.plaque)
end

local gestion
local function echange(mode,id,p,prix,perso,duree)
    net.Start("LPImmat.Echange")
    net.WriteString(mode)
    net.WriteUInt(id,32)
    if p then net.WriteEntity(p) net.WriteUInt(prix or 0,32) net.WriteUInt(perso,32) end
    if mode=="pret" or mode=="cles" then net.WriteUInt(duree or I.PretParDefaut,16) end
    net.SendToServer()
end
local function reprendre(mode,id,reference,fin)
    net.Start("LPImmat.Echange")
    net.WriteString(mode)
    net.WriteUInt(id,32)
    net.WriteUInt(reference,32)
    if fin then net.WriteUInt(fin,32) end
    net.SendToServer()
end

local function vehicule(liste, v, f, compact, choix)
    local ligne = liste:Add("DPanel")
    ligne:Dock(TOP)
    if not v.carte then
        ligne:SetTall(72)
        ligne:DockMargin(0,0,0,8)
        ligne.Paint = function(_,w)
            draw.RoundedBox(10,0,0,w,72,clair)
            draw.RoundedBox(10,16,15,42,42,encre)
            icone("clock",37,36,21,ambre)
            texte(couper(v.modele,"Texte",w-236),"Texte",72,24,ivoire)
            texte("VIN  ·  "..I.VIN(v.id),"Petit",72,48,doux)
            texte("Non immatriculé","Petit",w-18,36,ambre,2)
        end
        return
    end
    local actions = {}
    local function ajouter(w, nom, fn, principal)
        actions[#actions + 1] = bouton(ligne, w, nom, fn, principal)
    end
    local suffixe = v.recue and "_recue" or v.faux and "_faux" or ""
    local function utiliser(action)
        demander(action .. suffixe, v.id)
        f:Remove()
    end
    if choix and not v.confiee then
        ajouter(82, "En main", function() utiliser("choisir") end)
        actions[#actions]:SetTooltip("Garder cette carte en main sans la présenter.")
    end
    if not v.confiee then
        ajouter(54, "Voir", function() utiliser("voir") end)
        ajouter(84, "Montrer", function() utiliser("montrer") end, true)
        actions[#actions]:SetTooltip("Présenter uniquement cette carte au joueur visé.")
    end
    if v.recue then
        ajouter(74,"Rendre",function()
            LPHud.Confirmer("Rendre la carte "..v.plaque.." à "..v.proprio.." ?","Carte confiée","Rendre",
                function() echange("rendre",v.id) end,"Annuler")
        end)
    elseif not v.faux then
        ajouter(v.confiee and 152 or 76,v.confiee and "Gérer le prêt" or "Gérer",function() gestion(v) end)
    end
    local dessous = compact
    ligne:SetTall(dessous and 114 or 72)
    ligne:DockMargin(0, 0, 0, 8)
    local modele
    ligne.PerformLayout = function(_, w, h)
        local x = w - 16
        for i = #actions, 1, -1 do
            local b = actions[i]
            x = x - b:GetWide()
            b:SetPos(x, dessous and h - 46 or 19)
            x = x - 7
        end
        local largeur = (dessous and w - 16 or x) - 181
        modele = couper(v.modele, "Texte", math.max(1, largeur))
        if modele ~= v.modele and not v.recue then ligne:SetTooltip(v.modele) end
    end

    ligne.Paint = function(self, w, h)
        draw.RoundedBox(10, 0, 0, w, h, self:IsHovered() and survol or clair)
        plaque(v.plaque, 16, 20)
        texte(modele or "", "Texte", 176, 24, ivoire)
        local couleur = (v.faux or v.confiee) and ambre or vert
        draw.RoundedBox(4, 176, 44, 8, 8, couleur)
        local etat = v.confiee and "Carte confiée" or v.recue and "Carte reçue" or v.faux and "Faux document" or "Carte délivrée"
        texte(etat, "Petit", 192, 48, couleur)
    end
    if v.recue then ligne:SetTooltip(v.modele.." · "..v.proprio..(v.fin>0 and os.date(" · Fin du prêt le %d/%m à %H:%M",v.fin) or " · Sans échéance")) end
end

local function portefeuille(lignes, choix)
    local compact = ScrW() < 740
    local hauteur, delivrees, immatricule = 0, 0, false
    for i, v in ipairs(lignes) do
        if v.carte then immatricule=true end
        if v.carte and not v.confiee then delivrees = delivrees + 1 end
        if i <= 5 then hauteur = hauteur + (compact and v.carte and 122 or 80) end
    end
    local defilement = 0
    if IsValid(fenetre) and IsValid(fenetre.liste) then
        defilement = fenetre.liste:GetVBar():GetScroll()
    end
    local f = cadre("Mes cartes grises", "wallet", 740, 154 + math.max(hauteur, 80))
    local aide = "Clique sur Gérer pour choisir un joueur proche et partager les clés ou la carte."
    if not immatricule then
        aide = "Retire ta première carte grise en mairie pour obtenir la plaque du véhicule."
    elseif choix then
        aide = "En main sélectionne la carte. Voir reste privé. Montrer la présente au joueur visé."
    end
    local total = delivrees .. " / " .. #lignes .. (delivrees == 1 and " carte disponible" or " cartes disponibles")
    local rappel = couper(aide, "Petit", f:GetWide() - 70)
    f.contenu = function(w, h)
        if #lignes == 0 then
            texte("Aucun véhicule personnel", "Texte", w / 2, h / 2 + 20, doux, 1)
            return
        end
        if w >= 570 then texte(total, "Petit", w - 70, 40, doux, 2) end
        icone("pin", 31, h - 29, 17, orLP)
        texte(rappel, "Petit", 49, h - 29, doux)
    end
    if #lignes == 0 then return end
    local liste = vgui.Create("DScrollPanel", f)
    f.liste = liste
    if LPHud and LPHud.StyliserListe then LPHud.StyliserListe(liste) end
    liste:SetPos(20, 96)
    liste:SetSize(f:GetWide() - 40, f:GetTall() - 146)
    for _, v in ipairs(lignes) do vehicule(liste, v, f, compact, choix) end
    if defilement > 0 then
        timer.Simple(0, function() if IsValid(liste) then liste:GetVBar():SetScroll(defilement) end end)
    end
end

local cfg = I.Guichet
local function cout(k)
    local n = cfg.tarifs[k]
    return n == 0 and "Gratuit" or string.Comma(n," ") .. " €"
end

local function page(titre, symbole, aide, hauteur, rubrique)
    local f = cadre(titre, symbole, 746, hauteur or 536, rubrique)
    local liste = vgui.Create("DScrollPanel", f)
    liste:SetPos(20,96)
    liste:SetSize(f:GetWide()-40, f:GetTall()-146)
    if LPHud and LPHud.StyliserListe then LPHud.StyliserListe(liste) end
    local rappel = couper(aide,"Petit",f:GetWide()-70)
    f.contenu = function(w,h)
        icone("info",31,h-28,16,orLP)
        texte(rappel,"Petit",48,h-28,doux)
    end
    return liste, f
end

local function bloc(liste,titre,details,actions,couleur)
    local ligne=liste:Add("DPanel")
    ligne:Dock(TOP)
    ligne:DockMargin(0,0,0,9)
    local h=50+#details*21
    local boutons={}
    for i,a in ipairs(actions or {}) do
        boutons[i]=bouton(ligne,a[3] or 150,a[1],a[2],i==1)
    end
    ligne:SetTall(h+(#boutons>0 and 46 or 0))
    local textes={}
    ligne.PerformLayout=function(self,w)
        local x,y=16,h-1
        for _,b in ipairs(boutons) do
            if x+b:GetWide()>w-14 and x>16 then x,y=16,y+41 end
            b:SetPos(x,y)
            x=x+b:GetWide()+8
        end
        local hauteur=y+(#boutons>0 and 48 or 1)
        if self:GetTall()~=hauteur then self:SetTall(hauteur) end
        textes[0]=couper(titre,"Texte",math.max(1,w-32))
        for i,s in ipairs(details) do textes[i]=couper(s,"Petit",math.max(1,w-32)) end
        if w>100 then
            for i=0,#details do
                if textes[i]~=(i==0 and titre or details[i]) then self:SetTooltip(titre.."\n"..table.concat(details,"\n")) break end
            end
        end
    end
    ligne.Paint=function(_,w,haut)
        draw.RoundedBox(11,0,0,w,haut,clair)
        texte(textes[0] or titre,"Texte",16,23,couleur or ivoire)
        for i,s in ipairs(textes) do texte(s,"Petit",16,22+i*21,doux) end
    end
    return ligne
end

local pages={}
local modes={
    pret={"Prêter la carte","Le prêt commence à l’acceptation. Retour automatique à la fin ou manuel avant. Aucune clé transmise."},
    remise={"Confier sans échéance","Aucun retour automatique. La personne peut rendre la carte ou tu peux la récupérer. Aucune clé transmise."},
    double={"Créer un double permanent","Sans limite de durée. Pour récupérer ce double, vise son détenteur avec G et choisis « Reprendre un double »."},
    conducteur={"Inscrire un conducteur secondaire","Le nom du conducteur figurera sur la carte grise et dans le registre de police. Les clés ne changent pas."},
    ensemble={"Inscription et double permanent","Inscription sur la carte et au registre de police. Double sans échéance, à reprendre en personne avec G."},
    cles={"Prêter les clés","Choisis la durée maximale. Rappel à distance dans Accès accordés. Le rangement ou la déconnexion met fin au prêt."},
    don={"Don définitif","Transfert gratuit de propriété. Le véhicule quitte définitivement le garage du propriétaire."},
    vente={"Vente définitive","La vente est définitive. Tu reçois le prix sur ton compte bancaire."}
}
local function montant(n) return string.Comma(n," ").." €" end
local function admissible(p)
    local moi=LocalPlayer()
    return IsValid(p) and p:IsPlayer() and not p:IsBot() and p~=moi and p:Alive() and not p:InVehicle()
        and not p:IsDormant() and not p:GetNoDraw() and p:GetPos():DistToSqr(moi:GetPos())<=160^2
end

local function nomProche(p)
    local nom=LPHud.NomVisible and LPHud.NomVisible(p) or p:Nick()
    return nom.."  ·  n°"..p:UserID()
end

gestion=include("lp_immatriculation/cl_gestion.lua")({
    cadre=cadre, plaque=plaque, texte=texte, icone=icone, couper=couper,
    echange=echange, reprendre=reprendre, admissible=admissible, nomProche=nomProche, modes=modes, montant=montant,
    retour=function() demander("liste") end,
    voirCarte=function(id) demander("voir",id) end
})

function pages.vehicule(d) gestion(d,false) end

function pages.droits(d)
    local v=IsValid(fenetre) and fenetre.vehiculeGere
    if not v or v.id~=d.id or (v.revision or 0)>=d.revision then return end
    fenetre:ActualiserGestion(d)
end

function pages.etatGestion(d)
    if IsValid(fenetre) and fenetre.vehiculeGere and fenetre.vehiculeGere.id==d.id then
        if d.token and fenetre.vehiculeGere.offre~=d.token then return end
        fenetre:ActualiserGestion(d)
    end
end

function pages.detenteurs(d)
    I.Detenteurs=d
end

function pages.reprise(d)
    local liste,f=page("Reprendre un double","unlock","Garde la personne en vue et reste à proximité. Choix valable 30 secondes.",
        math.min(540,160+130*#d.vehicules),"CLÉS  /  "..d.nom)
    for _,v in ipairs(d.vehicules) do
        local detail=v.conducteur and "Son inscription sur la carte grise sera conservée." or "Cette personne perdra l’accès aux serrures."
        bloc(liste,v.modele.."  ·  "..v.plaque,{detail},{{"Reprendre le double",function()
            reprendre("reprise",v.id,d.token)
            f:Remove()
        end,192}})
    end
end

function pages.annulee(d)
    if IsValid(fenetre) and fenetre.offre==d.token then fenetre:Remove() end
end
-- Fiches de décision : identité du véhicule, conséquences, puis actions.
local brume, azur = Color(191,204,226), Color(160,198,255)
local corail, alerte = Color(255,168,158), Color(74,34,44)
local function decision(parent,x,y,w,label,fn,style)
    local b=bouton(parent,w,label,fn)
    b:SetPos(x,y)
    b:SetTall(42)
    b.Paint=function(self,l,h)
        local pointe=self:IsHovered() and self:IsEnabled()
        local fond,c=pointe and survol or bord,ivoire
        if style=="valider" then fond,c=pointe and actif or orLP,encre end
        if style=="danger" then fond,c=pointe and corail or alerte,pointe and encre or corail end
        if not self:IsEnabled() then fond,c=bord,doux end
        draw.RoundedBox(10,0,0,l,h,fond)
        texte(couper(label,"Texte",l-16),"Texte",l/2,h/2,c,1)
    end
    return b
end

local function identite(v,w,y,detail,marge)
    marge=marge or 0
    texte(couper(v.modele,"Titre",w-202-2*marge),"Titre",20+marge,y+24,ivoire)
    texte(couper(detail,"Corps",w-202-2*marge),"Corps",20+marge,y+50,brume)
    if v.plaque and I.Normaliser(v.plaque) then
        plaque(v.plaque,w-162-marge,y+20)
    else
        texte("Sans plaque","Texte",w-20,y+36,ambre,2)
    end
end

local function separateur(w,y)
    surface.SetDrawColor(bord)
    surface.DrawRect(20,y,w-40,1)
end

local invitations={
    pret={"Prêt de carte grise","Tu peux consulter et présenter la carte, sans recevoir les clés. Retour automatique après %s, sauf restitution ou rappel anticipé.","Accepter le prêt"},
    remise={"Carte grise sans échéance","Tu peux consulter et présenter la carte, sans recevoir les clés. Tu la gardes jusqu’à ce que tu la rendes ou que son propriétaire la récupère.","Recevoir la carte"},
    double={"Double permanent des clés","Accès aux serrures sans échéance. Le propriétaire peut reprendre le double uniquement en personne.","Recevoir les clés"},
    conducteur={"Devenir conducteur secondaire","Ton nom figurera sur la carte grise et dans le registre de police. Tu ne recevras pas de clés.","Accepter l’inscription"},
    ensemble={"Inscription et clés permanentes","Ton nom figurera sur la carte grise et dans le registre de police. Double permanent, récupérable en personne.","Accepter les deux"},
    cles={"Prêt temporaire des clés","Durée maximale de %s. Le propriétaire peut rappeler les clés à distance. Le rangement ou ta déconnexion termine le prêt.","Accepter les clés"},
    don={"Don de véhicule","Tu deviens définitivement propriétaire du véhicule. Tu n’as rien à payer.","Accepter le don"},
    vente={"Achat de véhicule","Tu deviens définitivement propriétaire. La banque paie en priorité, puis tes espèces couvrent le reste.","Acheter"}
}
function pages.proposition(d)
    local offre=invitations[d.mode]
    if not offre then return end
    local prix=d.mode=="vente" and montant(d.prix)
    local largeur=math.min(620,ScrW()-32)
    local duree=(d.mode=="pret" or d.mode=="cles") and I.LibellePret(d.duree or I.PretParDefaut)
    local description=duree and string.format(offre[2],duree) or offre[2]
    local lignes=LPHud.Lignes(description,"LPImmatCorps",largeur-82)
    local bas=212+#lignes*22
    local f=cadre(duree and offre[1].." · "..duree or offre[1],"card",largeur,bas+92,"VÉHICULE   /   PROPOSITION REÇUE",azur)
    f.offre=d.token
    local debut=RealTime()
    local function repondre(oui)
        if not IsValid(f) or RealTime()-debut>=30 or (oui and RealTime()-debut<0.7) then return end
        echange(oui and "accepter" or "refuser",d.token)
        f:Remove()
    end
    local y=f:GetTall()-62
    decision(f,20,y,136,"Refuser",function() repondre(false) end)
    local accepter=decision(f,166,y,largeur-186,prix and "Acheter pour "..prix or offre[3],function() repondre(true) end,"valider")
    accepter:SetEnabled(false)
    f.Think=function(self)
        local temps=RealTime()-debut
        if temps>=30 then self:Remove() elseif temps>=0.7 and not accepter:IsEnabled() then accepter:SetEnabled(true) end
    end
    accepter:SetTooltip("Proposition de "..d.nom.." · "..d.modele)
    f.contenu=function(w,h)
        draw.RoundedBox(12,20,94,w-40,74,clair)
        identite(d,w,94,"VIN   "..d.vin,18)
        texte(couper("De "..d.nom,"Texte",w-164),"Texte",22,194,azur)
        local reste=math.max(0,30-(RealTime()-debut))
        local c=reste<=8 and corail or ambre
        icone("clock",w-82,194,16,c)
        texte(math.ceil(reste).." s","Texte",w-24,194,c,2)
        for i,s in ipairs(lignes) do texte(s,"Corps",22,202+i*22,ivoire) end
        surface.SetDrawColor(bord)
        surface.DrawRect(20,h-80,w-40,3)
        surface.SetDrawColor(c)
        surface.DrawRect(20,h-80,(w-40)*reste/30,3)
    end
end
-- Guichet municipal : une sélection, une démarche et un prix au retrait.
do
local H=LPHud
local fond=Color(15,26,48)
local orClair=Color(235,197,124)
local bleuClair=Color(150,193,255)
local rouge=Color(255,154,144)
local brume=Color(190,201,222)
local feuille=Color(242,240,229)
local gris=Color(71,86,109)
local cadreActif
for nom,taille in pairs({Modele=28,Intertitre=21,Action=18,Corps=16}) do
    surface.CreateFont("LPImmat"..nom,{font=H.Config.Polices[nom=="Corps" and 500 or 700] or "Roboto",
        size=taille,weight=nom=="Corps" and 500 or 700,extended=true})
end

local function etape(v)
    if v.confiee then return 6,"Carte confiée","user",bleuClair end
    if v.etat=="pret" then return 1,"À retirer","wallet",vert end
    if v.etat=="refus" then return 2,"Demande refusée","warning",rouge end
    if v.etat=="attente" then return 4,"En validation","clock",ambre end
    if v.type=="original" then return 3,"À immatriculer","file",bleuClair end
    return 5,"Carte valide","check",vert
end

local function demarche(v)
    local rang=etape(v)
    local initiale=v.type=="original"
    local document=initiale and "ta carte grise" or "ton duplicata"
    if rang==6 then
        return "Ta carte est confiée","Pour la récupérer, ouvre le menu C, puis Mes cartes grises et Gérer le prêt."
    elseif rang==1 then
        return initiale and "Ta carte est prête" or "Ton duplicata est prêt",
            initiale and "Retire ta carte grise pour obtenir ta plaque immédiatement." or
                "Le nouveau document remplacera ta carte actuelle. Ta plaque reste la même.",
            initiale and "Retirer ma carte et obtenir ma plaque" or "Retirer mon duplicata","retirer"
    elseif rang==4 then
        return "La mairie vérifie ta demande","Tu peux fermer ce menu. Tu seras prévenu dès que tu pourras retirer "..document..".","Actualiser","suivi"
    elseif rang==2 then
        return "Demande refusée",v.motif and v.motif~="" and v.motif or "La mairie n’a pas précisé le motif.",
            "Refaire la demande","demande"
    elseif initiale then
        return "Obtenir ta première carte grise","Fais ta demande ici. Une fois validée, retire la carte à ce guichet pour obtenir ta plaque.",
            "Demander ma carte grise","demande"
    end
    return "Ton véhicule est immatriculé","Tu n’as rien à faire. Si ta carte est perdue ou abîmée, tu peux demander un duplicata.",
        "Demander un duplicata","demande"
end

local function apercu(v,w)
    draw.RoundedBox(12,0,0,w,140,feuille)
    -- Motif imprimé sur la droite du document.
    surface.SetDrawColor(53,99,124,27)
    for i=0,10 do
        local x=w-154+i*12
        for y=8,120,8 do
            surface.DrawLine(x+math.sin(y/24+i*.1)*22,y,x+math.sin((y+8)/24+i*.1)*22,y+8)
        end
    end
    for i,c in ipairs({bleu,color_white,Color(201,68,76)}) do
        surface.SetDrawColor(c) surface.DrawRect(20+(i-1)*9,18,9,16)
    end
    texte("LIBERTY PARIS   /   VÉHICULE","Petit",57,26,gris)
    texte(couper(v.modele,"Modele",w-40),"Modele",20,59,encre)
    if v.type=="original" then
        draw.RoundedBox(6,20,88,148,32,Color(218,224,225))
        texte("Sans plaque","Corps",94,104,gris,1)
    else
        plaque(v.plaque,20,88)
    end
    texte("N° DE SÉRIE (VIN)","Petit",188,94,gris)
    texte(couper(I.VIN(v.id),"Texte",math.max(1,w-200)),"Texte",188,114,encre)
end

local function progression(v,w)
    local rang=etape(v)
    local etat=({3,1,1,2,4,4})[rang]
    local largeur=(w-48)/3
    for i,label in ipairs({"Demande","Validation","Retrait"}) do
        local x=24+(i-.5)*largeur
        local c=i<etat and vert or i==etat and (rang==2 and rouge or orClair) or doux
        if i<3 then
            surface.SetDrawColor(i<etat and vert or bord)
            surface.DrawRect(x+20,177,largeur-40,2)
        end
        draw.RoundedBox(13,x-13,165,26,26,i<=etat and c or bord)
        if i<etat then icone("check",x,178,16,encre)
        else texte(tostring(i),"Petit",x,178,i==etat and encre or brume,1) end
        texte(label,"Petit",x,207,c,1)
    end
end

local function afficher(f,v)
    local panneau=f.detail
    panneau:Clear()
    f.choix=v.id
    f.historique=nil
    f.suiviId=nil
    f.suivi=v.etat=="attente" and RealTime()+6 or nil
    local titre,description,libelle,action=demarche(v)
    local rang=etape(v)
    local w,h=panneau:GetWide(),panneau:GetTall()
    local lignes=H.Lignes(description,"LPImmatCorps",w-44,4)
    if v.historique then
        local historique=bouton(panneau,156,"Historique des refus",function()
            f.historique={vehicule=v,avant=4294967295}
            requete("historiqueRefus",v.id,"4294967295")
        end)
        historique:SetPos(w-172,10)
    end
    local prix=cout(v.type)
    local payant=cfg.tarifs[v.type]>0
    local confirmerPrix=false
    local info=v.type=="original" and "Première carte" or "Duplicata"
    if rang==1 and v.signature and v.signature~="" then info="Validation · "..v.signature end
    if rang==4 then info="Délai indicatif · "..math.ceil(cfg.delai/60).." min" end
    panneau.Paint=function(_,largeur,haut)
        draw.RoundedBox(12,0,0,largeur,haut,fond)
        apercu(v,largeur)
        progression(v,largeur)
        texte(couper(titre,"Intertitre",largeur-44),"Intertitre",22,249,rang==2 and rouge or ivoire)
        for i,s in ipairs(lignes) do texte(s,"Corps",22,276+(i-1)*20,brume) end
        if not action then return end
        surface.SetDrawColor(bord) surface.DrawRect(22,haut-128,largeur-44,1)
        texte(couper(info,"Petit",largeur-222),"Petit",22,haut-100,doux)
        texte(payant and prix.." en espèces au retrait" or "Gratuit","Corps",largeur-22,haut-100,payant and orClair or vert,2)
    end
    if not action then return end
    local b=bouton(panneau,w-44,nil, function() end)
    b:SetPos(22,h-72) b:SetTall(50)
    local function restant()
        return action=="demande" and math.max(0,math.ceil((v.disponible or 0)-RealTime())) or 0
    end
    b.Think=function(self)
        local libre=restant()==0
        if libre~=self:IsEnabled() then
            self:SetEnabled(libre)
            self:SetCursor(libre and "hand" or "no")
        end
    end
    b.Paint=function(self,bw,bh)
        local secondes=restant()
        if secondes>0 then
            draw.RoundedBox(9,0,0,bw,bh,bord)
            icone("clock",26,bh/2,18,ambre)
            texte(string.format("Nouvelle demande dans %d min %02d s",math.floor(secondes/60),secondes%60),
                "Texte",bw/2+8,bh/2,brume,1)
            return
        end
        local attente=RealTime()<(f.verrou or 0)
        local secondaire=rang==5 and not confirmerPrix or action=="suivi"
        local c=secondaire and ivoire or encre
        local hover=self:IsHovered() and not attente
        draw.RoundedBox(9,0,0,bw,bh,secondaire and (hover and survol or bord) or (hover and orClair or actif))
        local label=attente and "Un instant…" or confirmerPrix and
            (action=="retirer" and "Payer "..prix.." et retirer" or "Confirmer le duplicata") or libelle
        texte(couper(label,"Action",bw-24),"Action",bw/2,bh/2,c,1)
    end
    b.DoClick=function()
        if restant()>0 or RealTime()<(f.verrou or 0) then return end
        if payant and not confirmerPrix and action~="suivi" then
            confirmerPrix=true
            titre=action=="retirer" and "Confirmer le paiement ?" or "Confirmer le duplicata ?"
            lignes=H.Lignes("Le duplicata remplacera ta carte actuelle. "..prix.." seront prélevés en espèces au retrait.","LPImmatCorps",w-44,4)
            local non=bouton(panneau,86,"Annuler",function() afficher(f,v) end)
            non:SetPos(22,h-72) non:SetTall(50)
            b:SetPos(116,h-72) b:SetWide(w-138)
            return
        end
        f.verrou=RealTime()+1
        f.suiviId=v.id
        requete(action,v.id)
    end
end

function pages.historiqueRefus(d)
    local f=cadreActif
    local etat=IsValid(f) and f.historique
    if not etat or f.choix~=d.id or etat.avant~=d.avant then return end
    local v=etat.vehicule
    local panneau=f.detail
    f.suivi,f.suiviId=nil,nil
    f.zone:GetVBar():SetScroll(0)
    panneau:Clear()
    local w,h=panneau:GetSize()
    panneau.Paint=function(_,l,haut)
        draw.RoundedBox(12,0,0,l,haut,fond)
        texte("Historique des refus","Intertitre",20,30,ivoire)
        texte(couper(v.modele.."  ·  "..I.VIN(v.id),"Corps",l-150),"Corps",20,58,brume)
    end
    local retour=bouton(panneau,104,"Retour",function() afficher(f,v) end)
    retour:SetPos(w-124,18)
    local liste=vgui.Create("DScrollPanel",panneau)
    liste:SetPos(16,86)
    liste:SetSize(w-32,h-102)
    H.StyliserListe(liste)
    if #d.lignes==0 then bloc(liste,"Aucun refus enregistré",{}) end
    for _,r in ipairs(d.lignes) do
        local date=os.date("%d/%m/%Y à %H:%M:%S",tonumber(r.moment))
        local lignes=H.Lignes(r.motif,"LPImmatCorps",w-88)
        local ligne=liste:Add("DPanel")
        ligne:Dock(TOP)
        ligne:DockMargin(0,0,6,10)
        ligne:SetTall(54+#lignes*22)
        ligne:SetTooltip(r.motif)
        ligne.Paint=function(_,l,haut)
            draw.RoundedBox(10,0,0,l,haut,clair)
            icone("warning",24,23,16,rouge)
            texte(date,"Texte",42,23,rouge)
            for i,s in ipairs(lignes) do texte(s,"Corps",16,27+i*22,ivoire) end
        end
    end
    local function naviguer(label,avant)
        local b=bouton(liste,w-60,label,function()
            etat.avant=avant
            requete("historiqueRefus",v.id,tostring(avant))
        end)
        b:Dock(TOP)
        b:DockMargin(0,0,6,8)
    end
    if d.suite then naviguer("Voir les refus plus anciens",tonumber(d.lignes[#d.lignes].moment)) end
    if d.avant~=4294967295 then naviguer("Revenir aux derniers refus",4294967295) end
end

local function creerGuichet()
    local f=cadre("Cartes grises et plaques","card",960,626)
    cadreActif=f
    local w,h=f:GetWide(),f:GetTall()
    local compact=w<742
    local gauche=compact and w-48 or math.floor(w*.33)
    local hauteur=compact and 158 or h-110
    local l=vgui.Create("DScrollPanel",f)
    l:SetPos(24,136) l:SetSize(gauche,hauteur-38)
    H.StyliserListe(l)
    f.liste=l
    local zone=vgui.Create("DScrollPanel",f)
    zone:SetPos(compact and 24 or gauche+44,compact and 270 or 98)
    zone:SetSize(compact and w-48 or w-gauche-68,h-(compact and 292 or 120))
    H.StyliserListe(zone)
    f.zone=zone
    f.detail=zone:Add("DPanel")
    f.detail:SetSize(zone:GetWide()-(zone:GetTall()<488 and 18 or 0),math.max(488,zone:GetTall()))
    f.contenu=function()
        texte("Tes véhicules","Intertitre",24,111,ivoire)
        texte(tostring(f.nombre or 0),"Texte",gauche+10,111,orClair,2)
    end
    f.Think=function()
        if f.suivi and RealTime()>=f.suivi and RealTime()>=(f.verrou or 0) then
            f.suivi=RealTime()+6
            f.suiviId=f.choix
            requete("suivi")
        end
    end
    return f
end

local function ajouterVehicule(f,v)
    local _,etat,symbole,couleur=etape(v)
    local b=f.liste:Add("DButton")
    b:Dock(TOP) b:DockMargin(0,0,4,8) b:SetTall(70)
    b:SetText("") b:SetCursor("hand")
    b:SetTooltip(v.modele.." · "..I.VIN(v.id))
    b.Paint=function(self,w,h)
        local choisi=f.choix==v.id
        draw.RoundedBox(10,0,0,w,h,choisi and orLP or (self:IsHovered() and survol or clair))
        if choisi then draw.RoundedBox(9,1,1,w-2,h-2,Color(34,44,63)) end
        draw.RoundedBox(9,14,16,38,38,encre)
        icone(symbole,33,35,20,couleur)
        texte(couper(v.modele,"Action",w-96),"Action",65,24,ivoire)
        texte(etat,"Corps",65,47,couleur)
        if choisi then icone("right",w-19,35,16,orClair) end
    end
    b.DoClick=function()
        afficher(f,v)
        f.zone:GetVBar():SetScroll(0)
    end
    return b
end

function pages.guichet(d)
    if #d==0 then
        local l=page("Cartes grises et plaques","card","Tes véhicules personnels apparaîtront ici.",335)
        bloc(l,"Aucun véhicule à immatriculer",{"Reviens après l’achat de ton premier véhicule."})
        return
    end
    local f=IsValid(cadreActif) and cadreActif or creerGuichet()
    table.sort(d,function(a,b)
        local x,y=etape(a),etape(b)
        if x==y then return a.id<b.id end
        return x<y
    end)
    f.nombre=#d
    f.suivi=nil
    f.liste:GetCanvas():Clear()
    local choix=d[1]
    local selection
    for _,v in ipairs(d) do
        v.disponible=RealTime()+(v.attente or 0)
        local b=ajouterVehicule(f,v)
        if v.id==f.choix then choix=v selection=b end
    end
    afficher(f,choix)
    if selection then timer.Simple(0,function()
        if IsValid(selection) and IsValid(f) then f.liste:ScrollToChild(selection) end
    end) end
end
function pages.suivi(d)
    if IsValid(cadreActif) and cadreActif.suiviId==cadreActif.choix then pages.guichet(d) end
end
end
function I.Bureau() requete("bureau") end
function pages.bureau(d)
    local n=#d
    local hauteur=n==0 and 264 or n==1 and 456 or 742
    local f=cadre("Demandes de carte grise","file",720,hauteur,"MAIRIE   /   IMMATRICULATIONS",orLP)
    local w,h=f:GetSize()
    decision(f,w-156,90,136,"Actualiser",I.Bureau)
    f.contenu=function(l,haut)
        texte(n==0 and "À jour" or n.." dossier"..(n>1 and "s" or "").." en attente","Texte",22,111,n==0 and vert or ambre)
        if n==0 then
            draw.RoundedBox(12,20,146,l-40,98,clair)
            icone("check",l/2,175,24,vert)
            texte("Aucune demande à traiter","Intertitre",l/2,211,ivoire,1)
        else
            icone("info",30,haut-23,16,azur)
            texte("Propriété vérifiée par le garage. Chaque décision est enregistrée.","Petit",48,haut-23,brume)
        end
    end
    if n==0 then return end
    local liste=vgui.Create("DScrollPanel",f)
    liste:SetPos(20,146)
    liste:SetSize(w-40,h-188)
    if LPHud.StyliserListe then LPHud.StyliserListe(liste) end
    for _,v in ipairs(d) do
        local ref=tostring(v.demande).."|"
        local carte=liste:Add("DPanel")
        carte:Dock(TOP)
        carte:DockMargin(0,0,0,12)
        carte:SetTall(266)
        local typeCarte=v.type=="original" and "Première carte" or "Duplicata"
        local depot=os.date("%d/%m à %H:%M",v.demande)
        local frais=cout(v.type).." au retrait"
        local vin="VIN   "..I.VIN(v.id).."   ·   "..v.couleur
        carte:SetTooltip(v.nom.." · "..v.modele.."\n"..vin.."\n"..v.logements)
        carte.Paint=function(_,l)
            draw.RoundedBox(12,0,0,l,266,clair)
            texte(typeCarte,"Texte",20,24,azur)
            texte("Déposé le "..depot,"Petit",l-20,24,brume,2)
            separateur(l,45)
            identite(v,l,48,vin)
            separateur(l,122)
            icone("user",28,147,17,azur)
            texte(couper(v.nom,"Intertitre",l-274),"Intertitre",46,147,ivoire)
            texte("Naissance   "..(v.naissance or "—"),"Corps",l-20,147,brume,2)
            texte(couper(v.logements,"Corps",l-40),"Corps",20,175,brume)
            texte(frais,"Texte",20,227,vert)
        end
        local signer=decision(carte,0,206,176,"Signer la demande",function()
            requete("signer",v.id,ref)
        end,"valider")
        local refuser=decision(carte,0,206,118,"Refuser…",function()
            LPHud.DemanderTexte("Refuser la demande","Motif envoyé à "..v.nom,"",function(m)
                requete("refuser",v.id,ref..m)
            end,nil,"Envoyer le refus","Annuler",function(m)
                if #string.Trim(m)<3 or #m>120 then return "Motif requis, 120 octets maximum." end
            end)
        end,"danger")
        carte.PerformLayout=function(_,l)
            signer:SetPos(l-196,206)
            refuser:SetPos(l-324,206)
        end
    end
end

local function confirmer(consigne,fn)
    LPHud.Confirmer(consigne,"Confirmer l’opération","Confirmer",fn,"Annuler")
end
local function ligneAtelier(l,h)
    local p=l:Add("DPanel")
    p:Dock(TOP)
    p:DockMargin(0,0,0,10)
    p:SetTall(h)
    return p
end

function pages.atelier(d)
    local colonnes=#d>1 and ScrW()>=740 and 2 or 1
    local compact=colonnes==2 or ScrW()<600
    local hauteur=#d>colonnes and 618 or (compact and 504 or 442)
    local l=page("Le Faussaire","lock","Paiement en espèces. Le numéro officiel reste inscrit au registre.",hauteur,"LIBERTY PARIS   /   ATELIER CLANDESTIN")
    if #d==0 then
        local vide=ligneAtelier(l,212)
        vide.Paint=function(_,w,h)
            draw.RoundedBox(14,0,0,w,h,clair)
            icone("card",w/2,43,32,orLP)
            texte("Aucun véhicule disponible","Intertitre",w/2,89,ivoire,1)
            texte("Gare ton véhicule à moins de "..math.floor(cfg.rayonVehicule/52.5).." m du Faussaire.","Corps",w/2,128,brume,1)
            texte("Il doit être immatriculé et tu dois avoir sa carte grise.","Corps",w/2,154,brume,1)
        end
        return
    end
    local function fiche(parent,v)
        local carte=parent:Add("DPanel")
        local haut=compact and 98 or 86
        local hauteurCarte=haut+1
        local etat=v.fausse and "Fausse plaque" or "Plaque d’origine"
        if v.fausse and v.faux then etat="Fausse plaque + carte" end
        carte:SetTooltip(v.modele.."  ·  "..v.plaque)
        carte.Paint=function(_,w,h)
            draw.RoundedBox(14,0,0,w,h,bord)
            draw.RoundedBox(13,1,1,w-2,h-2,clair)
            draw.RoundedBoxEx(13,1,1,w-2,haut-1,survol,true,true,false,false)
            local x=compact and 16 or 176
            texte(couper(v.modele,"Intertitre",w-x-16),"Intertitre",x,compact and 24 or 27,ivoire)
            plaque(v.fausse or v.plaque,16,compact and 48 or 27)
            local y=compact and 64 or 56
            if compact and v.fausse then y=y-10 end
            texte(etat,"Petit",176,y,v.fausse and ambre or vert)
            if v.fausse then
                texte("Origine  ·  "..v.plaque,"Petit",compact and 176 or 352,compact and 75 or y,brume)
            end
        end
        carte:DockPadding(1,haut,1,1)
        local function offre(nom,k,aide)
            local ligne=carte:Add("DPanel")
            ligne:Dock(TOP)
            ligne:SetTall(compact and 120 or 84)
            hauteurCarte=hauteurCarte+ligne:GetTall()
            ligne.Paint=function(_,w,h)
                surface.SetDrawColor(bord)
                surface.DrawRect(16,0,w-32,1)
                local largeur=w-(compact and 32 or 206)
                texte(couper(nom,"Action",largeur),"Action",16,compact and 25 or 30,ivoire)
                texte(couper(aide,"Petit",largeur),"Petit",16,compact and 48 or 55,brume)
            end
            local b=bouton(ligne,158,"Choisir   ·   "..cout(k),function()
                if k=="personnalisee" then
                    LPHud.DemanderTexte("Plaque personnalisée",v.plaque.."    ·    Format AB-123-CD    ·    "..cout(k),"",function(s)
                        requete(k,v.id,s:sub(1,24))
                    end,nil,"Acheter","Annuler",I.VerifierChangement)
                else
                    local question
                    if k=="enlever" then
                        question="Remettre la plaque "..v.plaque.." pour "..cout(k).." ?"..(v.faux and " La fausse carte grise sera détruite." or "")
                    elseif k=="faux" then
                        question="Acheter une fausse carte grise pour "..v.fausse.." à "..cout(k).." ?"
                    else
                        question="Poser une plaque aléatoire sur "..v.modele.." ("..v.plaque..") pour "..cout(k).." ?"
                    end
                    confirmer(question,
                        function() requete(k,v.id) end)
                end
            end,true)
            if compact then
                b:Dock(BOTTOM)
                b:SetTall(38)
                b:DockMargin(16,0,16,15)
            else
                b:Dock(RIGHT)
                b:DockMargin(0,22,16,22)
            end
            b:SetTooltip(aide)
        end
        if v.fausse then
            if not v.faux then offre("Fausse carte grise","faux","Le document reprend le numéro "..v.fausse..".") end
            offre("Remettre la plaque d’origine","enlever",v.faux and "Le faux document sera détruit." or "La plaque "..v.plaque.." redevient visible.")
        else
            offre("Numéro aléatoire","aleatoire","Le Faussaire choisit un numéro disponible.")
            offre("Numéro personnalisé","personnalisee","Choisis un numéro libre ou copie une plaque existante.")
        end
        carte:SetTall(hauteurCarte)
        return carte
    end
    table.sort(d,function(a,b) return a.plaque<b.plaque end)
    for i=1,#d,colonnes do
        local rangee=ligneAtelier(l,1)
        local gauche=fiche(rangee,d[i])
        local droite=colonnes==2 and d[i+1] and fiche(rangee,d[i+1])
        rangee:SetTall(math.max(gauche:GetTall(),droite and droite:GetTall() or 0))
        rangee.Paint=nil
        rangee.PerformLayout=function(_,w)
            local largeur=colonnes==2 and math.floor((w-14)/2) or w
            gauche:SetWide(largeur)
            if droite then
                droite:SetPos(largeur+14,0)
                droite:SetWide(largeur)
            end
        end
    end
end

function pages.inspection(d)
    inspection=d.duree>0 and {fin=CurTime()+d.duree,duree=d.duree} or nil
end
function pages.vin(d)
    local fraude=d.fausse
    local f=cadre(fraude and "Plaque falsifiée" or "Plaque conforme",fraude and "warning" or "check",
        620,fraude and 398 or 292,"POLICE   /   CONTRÔLE DU NUMÉRO DE SÉRIE",fraude and corail or vert)
    local w,h=f:GetSize()
    local confirmation=false
    -- Même durée que l’autorisation temporaire de contrôle côté serveur.
    local fin=CurTime()+45
    local function intervenir(action)
        if CurTime()>=fin then return end
        requete(action,d.id)
        f:Remove()
    end
    local function actions()
        if IsValid(f.gauche) then f.gauche:Remove() f.droite:Remove() end
        local demi=(w-52)/2
        f.gauche=decision(f,20,h-62,demi,confirmation and "Annuler" or "Mise en fourrière…",function()
            confirmation=not confirmation
            actions()
        end)
        f.droite=decision(f,32+demi,h-62,demi,confirmation and "Envoyer en fourrière" or "Saisir la fausse plaque",function()
            intervenir(confirmation and "fourriere" or "saisir")
        end,confirmation and "danger" or "valider")
    end
    if fraude then
        actions()
        f.Think=function(self)
            if CurTime()<fin then return end
            self.gauche:Remove()
            self.droite:Remove()
            self.Think=nil
        end
    end
    local vin="VIN   "..I.VIN(d.id).."   ·   "..d.couleur
    f:SetTooltip(d.modele.." · "..d.nom.."\n"..vin)
    f.contenu=function(l)
        local function numero(x,largeur,label,num,c)
            draw.RoundedBox(12,x,94,largeur,94,clair)
            texte(label,"Texte",x+largeur/2,116,c,1)
            if num and I.Normaliser(num) then
                plaque(num,x+largeur/2-71,139)
            else
                texte("Sans plaque","Texte",x+largeur/2,155,ambre,1)
            end
        end
        if fraude then
            local demi=(l-52)/2
            numero(20,demi,"Plaque observée",fraude,corail)
            numero(32+demi,demi,"Plaque officielle",d.plaque,vert)
        else
            numero(20,l-40,"Plaque vérifiée au registre",d.plaque,vert)
        end
        texte(couper(d.modele,"Intertitre",l/2-28),"Intertitre",22,216,ivoire)
        texte(couper("Titulaire · "..d.nom,"Corps",l/2-24),"Corps",l-22,216,azur,2)
        texte(couper(vin,"Corps",l-44),"Corps",22,245,brume)
        if not fraude then return end
        separateur(l,265)
        local reste=math.ceil(fin-CurTime())
        if reste<=0 then
            texte("Contrôle expiré","Intertitre",l/2,308,ambre,1)
            texte("Contrôle à nouveau le numéro de série pour intervenir.","Corps",l/2,340,brume,1)
            return
        end
        texte(reste.." s","Texte",l-22,310,reste<=10 and corail or ambre,2)
        if confirmation then
            texte("Confirmer la mise en fourrière du véhicule vide ?","Texte",22,286,corail)
            texte("Frais selon la valeur du véhicule, jusqu’à "..montant(LPGarage.PlafondFourriere())..".","Corps",22,310,ivoire)
        else
            texte("La saisie rétablit la plaque officielle.","Texte",22,286,ivoire)
            texte("Reste à proximité et garde le véhicule en vue.","Corps",22,310,brume)
        end
    end
end
local repere
function pages.repere(d)
    repere=d.pos and d or nil
end
hook.Add("HUDPaint","LPImmat.Guichets",function()
    local p=LocalPlayer()
    if not IsValid(p) then return end
    if not placement and aideVisible() then
        local e=I.GuichetVise(p)
        if inspection and CurTime()<inspection.fin then
            local avancement=math.Clamp(1-(inspection.fin-CurTime())/inspection.duree,0,1)
            invite("vin","search","Vérification du VIN",nil,math.floor(avancement*100).." %",avancement)
        elseif IsValid(e) then
            local mairie=e:GetNWString("LPGuichet")=="mairie"
            invite(mairie and "mairie" or "faussaire","card",mairie and "Agent des immatriculations" or "Le Faussaire",
                {{touche("+use","E"),"Parler"}})
        end
    end
    if repere and repere.fin>CurTime() and I.Staff(p) then
        local pt=(repere.pos+Vector(0,0,84)):ToScreen()
        local distance=math.Round(EyePos():Distance(repere.pos+Vector(0,0,64))/52.5)
        local label=(repere.nom or "Faussaire")..(distance<2 and "" or "  ·  "..distance.." m")
        if pt.visible then texte(label,"Titre",pt.x,pt.y,ambre,1) end
    end
end)

-- Le panneau F6 réutilise sa zone et en supprime les enfants à chaque navigation.
local listeStaff
local function pageFaussaireActive(l)
    local m=LPMod and LPMod.Panneau
    return IsValid(l) and l==listeStaff and m and IsValid(m.fond)
        and m.PageActuelle()=="faussaire"
end

-- Outil de placement temporaire. Aucune entité serveur avant validation.
function I.PlacementActif()
    return placement ~= nil
end

local function tournerAuClavier(a)
    local sens=(input.IsKeyDown(KEY_LEFT) and 1 or 0)-(input.IsKeyDown(KEY_RIGHT) and 1 or 0)
    local maintenant=RealTime()
    if sens~=a.sens then
        a.sens=sens
        a.angle=(a.angle+sens)%360
        a.reprise=maintenant+0.25
    elseif sens~=0 and maintenant>=a.reprise then
        -- Un appui bref vaut 1°, puis rotation continue à 90°/s.
        local pas=math.floor((maintenant-a.reprise)*90)
        a.angle=(a.angle+sens*pas)%360
        a.reprise=a.reprise+pas/90
    end
end

local function quitterPlacement()
    if not placement then return end
    if IsValid(placement.modele) then placement.modele:Remove() end
    placement=nil
end
hook.Add("OnReloaded","LPImmat.Placement",quitterPlacement)
hook.Add("ShutDown","LPImmat.Placement",quitterPlacement)

local function placerAgent(role,lieu)
    local p=LocalPlayer()
    if not I.Staff(p) or p:InVehicle() or not p:Alive() then
        return notification.AddLegacy("Passe en service staff et descends du véhicule.",1,5)
    end
    quitterPlacement()
    local e=ClientsideModel(I.ModeleAgent(role),RENDERGROUP_OPAQUE)
    if not IsValid(e) then return notification.AddLegacy("Modèle de l’agent indisponible.",1,5) end
    e:SetNoDraw(true)
    e:SetSolid(SOLID_NONE)
    I.ReposAgent(e)
    placement={role=role,lieu=lieu,modele=e,angle=math.Round(lieu and lieu.lacet or p:EyeAngles().y+180)%360,pret=RealTime()+0.3}
    LPMod.Panneau.Fermer()
end

hook.Add("Think","LPImmat.Placement",function()
    local a=placement
    if not a then return end
    local p=LocalPlayer()
    if not IsValid(p) or not IsValid(a.modele) or not p:Alive() or p:InVehicle()
        or not I.Staff(p) or input.IsKeyDown(KEY_ESCAPE) or IsValid(LPMod.Panneau.fond) then
        return quitterPlacement()
    end
    tournerAuClavier(a)
    a.pos,a.erreur=I.EmplacementAgent(p,a.role)
    if not a.pos then return end
    a.modele:SetPos(a.pos)
    a.modele:SetAngles(Angle(0,a.angle,0))
    a.modele:FrameAdvance(FrameTime())
end)

hook.Add("CreateMove","LPImmat.Placement",function(cmd)
    if not placement then return end
    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
end)

hook.Add("PlayerBindPress","LPImmat.Placement",function(_,bind,pressed)
    local a=placement
    if not a or not pressed then return end
    if bind=="+left" or bind=="+right" then return true end
    if bind=="invnext" or bind=="invprev" then
        local sens=bind=="invnext" and 1 or -1
        local pas=(input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)) and 1 or 15
        -- Rejoindre le cran suivant même si la visée initiale est décalée.
        a.angle=(sens*(math.floor(sens*a.angle/pas)+1)*pas)%360
        return true
    elseif bind=="+attack2" then
        quitterPlacement()
        return true
    elseif bind=="+attack" then
        if a.pos and not a.erreur and RealTime()>=a.pret then
            local pos=string.format("%.0f %.0f %.0f",a.pos.x,a.pos.y,a.pos.z)
            if a.lieu then
                requete("modifier_lieu",a.angle,a.lieu.id.." "..pos)
            else
                requete(a.role=="mairie" and "accueil" or "point",a.angle,pos)
            end
            quitterPlacement()
        end
        return true
    end
end)

hook.Add("PostDrawTranslucentRenderables","LPImmat.Placement",function(depth,sky)
    local a=placement
    if depth or sky or not a or not a.pos or not IsValid(a.modele) then return end
    local c=a.erreur and Color(255,97,90) or vert
    local face=Angle(0,a.angle,0)
    local sol=a.pos+Vector(0,0,1)
    local pointe=sol+face:Forward()*38
    render.DrawWireframeBox(sol,face,Vector(-15,-15,0),Vector(15,15,1),c,false)
    render.DrawLine(sol,pointe,c,true)
    for i=-1,1,2 do render.DrawLine(pointe,pointe-face:Forward()*9+face:Right()*i*7,c,true) end
    a.modele:SetupBones()
    render.SetBlend(0.74)
    render.SetColorModulation(c.r/255,c.g/255,c.b/255)
    a.modele:DrawModel()
    render.SetColorModulation(1,1,1)
    render.SetBlend(1)
end)

hook.Add("HUDPaint","LPImmat.Placement",function()
    local a=placement
    if not a then return end
    local titre=a.role=="mairie" and "Agent des immatriculations" or a.lieu and ("Emplacement n°"..a.lieu.id) or "Nouvel emplacement du Faussaire"
    invite("placement","pin",a.erreur or titre,{
        {"←  →","1° ou rotation continue"},{"Molette","15°"},{"Maj + molette","1°"},
        {touche("+attack","Clic gauche"),"Enregistrer",true},
        {touche("+attack2","Clic droit"),"Annuler"}
    },a.angle.."°",nil,a.erreur)
end)

local function choixModeleAgent(l,role,actuel)
    local carte=l:Add("DPanel")
    carte:Dock(TOP)
    carte:DockMargin(0,0,0,9)
    carte:SetTall(248)
    carte.Paint=function(_,w,h)
        draw.RoundedBox(11,0,0,w,h,clair)
        texte(role=="mairie" and "Modèle de l’agent" or "Apparence du Faussaire","Texte",16,23,orLP)
        texte(couper("Actuel   "..(actuel or I.ModeleAgent(role)),"Petit",math.max(1,w-188)),"Petit",16,48,doux)
    end
    local vue=vgui.Create("DModelPanel",carte)
    vue:SetFOV(40)
    vue:SetCamPos(Vector(110,0,40))
    vue:SetLookAt(Vector(0,0,36))
    vue.LayoutEntity=function(self,e)
        e:SetAngles(Angle(0,18,0))
        self:RunAnimation()
    end
    local liste=vgui.Create("DComboBox",carte)
    liste:SetValue("Choisir un modèle de joueur")
    liste:SetFont("LPImmatCorps")
    liste:SetTextColor(ivoire)
    liste:SetTextInset(12,0)
    liste.Paint=function(self,w,h)
        draw.RoundedBox(8,0,0,w,h,self:IsHovered() and survol or bord)
    end
    for nom,m in pairs(player_manager.AllValidModels()) do
        if I.CheminModeleValide(m) then liste:AddChoice(nom,m) end
    end
    local champ=vgui.Create("DTextEntry",carte)
    champ:SetPlaceholderText("models/player/… .mdl")
    champ:SetFont("LPImmatCorps")
    if champ.SetTextInset then champ:SetTextInset(10,0) end
    champ:SetCursorColor(ivoire)
    champ.Paint=function(self,w,h)
        draw.RoundedBox(8,0,0,w,h,encre)
        self:DrawTextEntryText(self:GetTextColor(),bord,ivoire)
    end
    local function apercu(m)
        local valide=I.CheminModeleValide(m) and file.Exists(m,"GAME")
        vue:SetVisible(valide or false)
        champ:SetTextColor(valide and ivoire or ambre)
        if not valide then return end
        vue:SetModel(m)
        if IsValid(vue.Entity) then I.ReposAgent(vue.Entity) end
    end
    local function choisir(m)
        champ:SetText(m)
        apercu(m)
    end
    liste.OnSelect=function(_,_,_,m) choisir(m) end
    champ.OnChange=function(self)
        liste:SetValue("Choisir un modèle de joueur")
        apercu(string.Trim(self:GetValue()))
    end
    choisir(actuel or I.ModeleAgent(role))
    local appliquer=bouton(carte,108,"Appliquer",function()
        local m=string.Trim(champ:GetValue())
        if not I.CheminModeleValide(m) or not file.Exists(m,"GAME") then
            return notification.AddLegacy("Vérifie le chemin du fichier .mdl installé.",1,4)
        end
        requete(role=="mairie" and "modele_accueil" or "modele_faussaire",0,m)
    end,true)
    local defaut=bouton(carte,146,"Modèle d’origine",function()
        choisir(cfg.modeles[role])
        liste:SetValue("Choisir un modèle de joueur")
    end)
    carte.PerformLayout=function(_,w,h)
        vue:SetPos(w-156,6)
        vue:SetSize(144,h-12)
        liste:SetPos(16,76)
        liste:SetSize(math.max(1,w-188),38)
        champ:SetPos(16,126)
        champ:SetSize(math.max(1,w-188),38)
        appliquer:SetPos(16,190)
        defaut:SetPos(132,190)
    end
end

local function agentRegistre(l,d)
    l:GetCanvas():Clear()
    local pos=d.pos
    local infos={game.GetMap().."   ·   "..(pos and string.format("X %.0f   Y %.0f   Z %.0f   ·   %d°",pos.x,pos.y,pos.z,d.angle) or "Position indisponible"),
        "Vise le sol et ajuste l’orientation avec les flèches ou la molette.",
        "Clic gauche pour enregistrer, clic droit pour annuler."}
    local actions={{"Placer ou déplacer",function() placerAgent("mairie") end,160}}
    if pos then
        actions[#actions+1]={"Localiser 60 s",function()
            repere={nom="Agent des immatriculations",pos=pos,fin=CurTime()+60}
            LPMod.Panneau.Fermer()
        end,128}
    end
    actions[#actions+1]={"Position d’origine",function()
        confirmer("Rétablir la position et l’orientation initiales du guichet sur cette carte ?",function()
            requete("accueil_defaut")
        end)
    end,148}
    local distance=pos and ("    ·    "..math.Round(LocalPlayer():GetPos():Distance(pos)/52.5).." m") or ""
    bloc(l,"Point d’accueil"..distance,infos,actions,orLP)
    choixModeleAgent(l,"mairie")
end

local pageRegistre=include("lp_immatriculation/cl_registre_staff.lua")({
    pages=pages,agent=agentRegistre,cadre=cadre,bouton=bouton,texte=texte,plaque=plaque,couper=couper,icone=icone,
    fond=encre,bord=bord,clair=clair,ivoire=ivoire,doux=doux,orLP=orLP,vert=vert,ambre=ambre,survol=survol
})

local operationsFaussaire={
    aleatoire="Plaque aléatoire",personnalisee="Plaque personnalisée",faux="Fausse carte grise",
    enlever="Plaque retirée",saisie="Saisie par la police",restauration="Restauration par le staff",
    depannage="Restauration par un dépanneur"
}

local function vueFaussaire(l,d)
    local present=d.pos~=nil
    local lieu="Hors de la ville"
    if present then
        lieu="En ville"
        for _,pt in ipairs(d.points) do
            if d.pos:DistToSqr(pt.pos)<4 then lieu="Lieu n°"..pt.id break end
        end
        lieu=lieu.."    ·    "..math.Round(LocalPlayer():GetPos():Distance(d.pos)/52.5).." m de toi"
    end
    local echeance=present and d.fin or d.automatique and d.prochain
    local profil=ligneAtelier(l,212)
    local vue=vgui.Create("DModelPanel",profil)
    vue:SetSize(148,196)
    vue:SetPos(12,8)
    vue:SetFOV(33)
    vue:SetCamPos(Vector(90,0,58))
    vue:SetLookAt(Vector(0,0,49))
    vue.LayoutEntity=function(self,e)
        e:SetAngles(Angle(0,16,0))
        self:RunAnimation()
    end
    vue:SetModel(d.modele or I.ModeleAgent("faussaire"))
    if IsValid(vue.Entity) then I.ReposAgent(vue.Entity) end
    vue:SetMouseInputEnabled(false)
    local statut=present and vert or ambre
    profil.Paint=function(_,w,h)
        draw.RoundedBox(14,0,0,w,h,clair)
        draw.RoundedBox(10,12,8,148,h-16,bord)
        draw.RoundedBox(5,184,26,10,10,statut)
        texte(present and "EN VILLE" or "ABSENT","Petit",204,31,statut)
        local titre="Arrivée sur demande"
        if echeance then
            local t=math.max(0,math.ceil(echeance-CurTime()))
            titre=(present and "Départ dans " or "Arrivée prévue dans ")..string.format("%02d:%02d",math.floor(t/60),t%60)
        end
        texte(titre,w<600 and "Intertitre" or "Modele",184,70,ivoire)
        texte(present and lieu or ("Durée du passage    ·    "..math.ceil(cfg.duree/60).." min"),"Corps",184,108,brume)
        if present then
            local part=math.Clamp((d.fin-CurTime())/cfg.duree,0,1)
            draw.RoundedBox(2,184,132,w-210,4,bord)
            draw.RoundedBox(2,184,132,(w-210)*part,4,vert)
        end
    end
    if echeance then
        profil.Think=function(self)
            if CurTime()>=echeance+2 and pageFaussaireActive(l) then
                self.Think=nil
                requete("gestion")
            end
        end
    end
    local principal=bouton(profil,142,present and "Localiser 60 s" or "Faire venir",function()
        if present then requete("repere") LPMod.Panneau.Fermer() else requete("venir") end
    end,true)
    principal:SetPos(184,156)
    local second=bouton(profil,128,present and "Faire partir" or "Choisir un lieu",function()
        if present then requete("partir") else l.ouvrir(2) end
    end)
    second:SetPos(336,156)
    local function reglage(symbole,nom,detail,libelle,fn)
        local ligne=ligneAtelier(l,82)
        ligne.Paint=function(_,w,h)
            draw.RoundedBox(12,0,0,w,h,clair)
            draw.RoundedBox(10,16,19,44,44,bord)
            icone(symbole,38,41,22,orLP)
            texte(nom,"Texte",76,29,ivoire)
            texte(couper(detail,"Petit",math.max(1,w-300)),"Petit",76,54,brume)
        end
        ligne:SetTooltip(detail)
        local b=bouton(ligne,184,libelle,fn)
        b:Dock(RIGHT)
        b:DockMargin(0,23,16,23)
    end
    local n=#d.points
    reglage("pin",n==0 and "Aucun lieu dédié" or n.." lieu"..(n>1 and "x" or "").." de passage",
        n==0 and "Les lieux du vendeur d’armes sont utilisés." or "Un lieu libre est choisi à chaque arrivée.",
        n==0 and "Ajouter un lieu" or "Gérer les lieux",function()
            if n==0 then placerAgent("faussaire") else l.ouvrir(2) end
        end)
    reglage("clock",d.automatique and "Passages automatiques" or "Passages manuels",
        d.automatique and ("Toutes les "..math.ceil(cfg.intervalle/60).." min pendant "..math.ceil(cfg.duree/60).." min.") or "Seul le staff peut faire venir le Faussaire.",
        d.automatique and "Passer en manuel" or "Activer les passages auto",function()
            requete("passages_auto",d.automatique and 0 or 1)
        end)
    local chemin=d.modele or I.ModeleAgent("faussaire")
    reglage("user","Apparence",string.GetFileFromFilename(chemin):gsub("%.mdl$",""):gsub("_"," "),
        "Changer le modèle",function() l.ouvrir(5) end)
end

-- Un seul modèle 3D à la fois, chargé à la demande dans la couleur du registre.
function pages.fichePlaque(d)
    local l=listeStaff
    if not pageFaussaireActive(l) or l.onglet~=3 or l.plaqueDemandee~=d.id
        or not I.Staff(LocalPlayer()) then return end
    l.plaqueDemandee=nil
    local vin=I.VIN(d.id)
    local f=cadre(d.modele,"card",920,548,"FAUSSAIRE   /   VÉHICULE N°"..d.id,orLP)
    f.Think=function(self)
        if not pageFaussaireActive(l) or l.onglet~=3 or not I.Staff(LocalPlayer()) then self:Remove() end
    end
    local w,h=f:GetSize()
    local x=math.max(190,math.min(math.floor(w*0.47),w-358))
    local vue=LPGarage.ApercuVehicule(f)
    vue:SetPos(20,96)
    vue:SetSize(x-36,h-254)
    vue:Charger(d.classe,d.rvb)
    local pose=d.pose and ((d.operation=="personnalisee" and "Personnalisée" or "Aléatoire").."  ·  "..d.pose) or "Pose non renseignée"
    if d.prix then pose=pose.."  ·  "..string.Comma(d.prix," ").." €" end
    local champs={
        {"Propriétaire",d.nom.."  ·  #"..d.perso},
        {"SteamID64",d.sid},
        {"VIN",vin},
        {"Couleur",d.couleur},
        {"Achat",d.achat or "Non renseigné"},
        {"Situation",d.etat..(d.entite and "  ·  Entité #"..d.entite or ""),d.entite and vert or ivoire},
        {"Conducteur",d.conducteur or "—"},
        {"Fausse carte grise",d.faux and "Oui" or "Non",d.faux and ambre or ivoire}
    }
    local pas=(h-337)/#champs
    local function valeur(label,valeur,y,gauche,droite,couleur)
        texte(label,"Petit",gauche,y,doux)
        texte(couper(valeur,"Texte",droite-gauche-138),"Texte",droite,y,couleur or ivoire,2)
    end
    f.contenu=function()
        local droite=w-36
        draw.RoundedBox(12,x,96,w-x-20,h-254,clair)
        texte("Plaque affichée","Petit",x+16,114,ambre)
        texte("Plaque officielle","Petit",droite-142,114,doux)
        plaque(d.fausse,x+16,128)
        plaque(d.plaque,droite-142,128)
        for i,c in ipairs(champs) do
            valeur(c[1],c[2],171+(i-0.5)*pas,x+16,droite,c[3])
        end
        draw.RoundedBox(12,20,h-144,w-40,74,clair)
        valeur("Pose de la plaque",pose,h-121,36,droite)
        valeur("Numéro copié",d.origine or "Aucune correspondance officielle",h-92,36,droite,d.origine and ambre or doux)
    end
    local function copier(s)
        SetClipboardText(s)
        H.Notifier("Copié dans le presse-papiers.",4,2)
    end
    local actions={
        {"Copier la plaque",function() copier(d.fausse) end},
        {"Copier le VIN",function() copier(vin) end},
        {"Copier le SteamID64",function() copier(d.sid) end},
        {"Fiche du propriétaire",function()
            f:Remove()
            LPMod.Panneau.FicheSid(d.sid,d.nom)
        end}
    }
    local largeur=math.floor((w-64)/4)
    for i,a in ipairs(actions) do
        local b=bouton(f,largeur,a[1],a[2],i==4)
        b:SetPos(20+(i-1)*(largeur+8),h-54)
    end
    f:SetTooltip(d.modele.." · "..d.classe.."\n"..d.nom.." · "..vin..(d.origine and "\nNuméro officiel de "..d.origine or ""))
end

local function afficherFaussaire(l,changer)
    l.plaqueDemandee=nil
    local d=l.donnees
    local barre=l:GetVBar()
    local position=changer and 0 or barre:GetScroll()
    l:GetCanvas():Clear()
    timer.Simple(0,function()
        if pageFaussaireActive(l) and IsValid(barre) then barre:SetScroll(position) end
    end)
    if l.onglet==1 then
        vueFaussaire(l,d)
    elseif l.onglet==5 then
        local retour=ligneAtelier(l,36)
        retour:SetPaintBackground(false)
        bouton(retour,148,"Retour au PNJ",function() l.ouvrir(1) end):Dock(LEFT)
        choixModeleAgent(l,"faussaire",d.modele)
    elseif l.onglet==2 then
        bloc(l,"Lieux de passage",{
            #d.points==0 and "Sans lieu dédié, le Faussaire utilise les emplacements du vendeur d’armes."
                or "À chaque arrivée, un lieu libre est choisi au hasard. Tu peux aussi choisir un lieu ci-dessous.",
            "Pour ajouter un lieu, vise le sol dans l’aperçu, tourne avec les flèches et valide avec le clic gauche."
        },{{"Ajouter un lieu",function() placerAgent("faussaire") end}})
        for _,pt in ipairs(d.points) do
            local nom="Lieu n°"..pt.id
            local ici=d.pos and d.pos:DistToSqr(pt.pos)<4
            local actions={}
            if not ici then
                actions[1]={d.pos and "Déplacer ici" or "Faire venir ici",function() requete("installer",pt.id) end}
            end
            actions[#actions+1]={"Localiser 60 s",function()
                repere={nom=nom,pos=pt.pos,fin=CurTime()+60}
                LPMod.Panneau.Fermer()
            end,138}
            actions[#actions+1]={"Modifier",function() placerAgent("faussaire",pt) end,108}
            actions[#actions+1]={"Supprimer",function()
                confirmer("Supprimer le lieu n°"..pt.id.." des prochains passages ?",function() requete("supprimer",pt.id) end)
            end,116}
            local distance=math.Round(LocalPlayer():GetPos():Distance(pt.pos)/52.5)
            bloc(l,nom.."    ·    "..distance.." m"..(ici and "    ·    Faussaire sur place" or ""),{},actions,ici and vert or ivoire)
        end
    elseif l.onglet==3 then
        if #d.vehicules==0 then return bloc(l,"Aucune fausse plaque en circulation",{}) end
        local filtre=ligneAtelier(l,46)
        filtre.Paint=function(_,w,h)
            draw.RoundedBox(10,0,0,w,h,clair)
            icone("search",24,23,19,orLP)
        end
        local champ=vgui.Create("DTextEntry",filtre)
        champ:Dock(FILL)
        champ:DockMargin(46,4,14,4)
        champ:SetFont("LPImmatCorps")
        champ:SetDrawBackground(false)
        champ:SetTextColor(ivoire)
        champ:SetCursorColor(ivoire)
        champ:SetPlaceholderText("Plaque, véhicule, propriétaire, couleur ou VIN")
        local lignes={}
        local function cle(t) return (t:lower():gsub("[%s%-]","")) end
        for _,v in ipairs(d.vehicules) do
            local ligne=ligneAtelier(l,112)
            local vin=I.VIN(v.id)
            local proprio=v.nom.."  ·  #"..v.perso
            local document=v.faux and "Fausse carte grise" or "Sans faux document"
            lignes[ligne]=cle(table.concat({v.fausse,v.plaque,proprio,vin,v.modele,v.couleur,v.etat,document},"|"))
            ligne:SetTooltip(v.modele.."  ·  "..v.couleur.."\n"..proprio.."  ·  "..vin.."\n"..v.etat.."  ·  "..document)
            ligne.Paint=function(_,w,h)
                draw.RoundedBox(11,0,0,w,h,clair)
                plaque(v.fausse,16,24)
                texte("Officielle   "..v.plaque,"Petit",87,79,brume,1)
                local large=w>=810
                local libre=w-(large and 580 or 370)
                texte(couper(v.modele,"Texte",libre),"Texte",178,26,ivoire)
                texte(couper(proprio,"Petit",libre),"Petit",178,55,brume)
                texte(couper(v.couleur.."  ·  "..v.etat,"Petit",libre),"Petit",178,83,v.etat=="En circulation" and vert or doux)
                if large then
                    texte(vin,"Petit",w-202,39,brume,2)
                    texte(document,"Petit",w-202,73,v.faux and ambre or doux,2)
                end
            end
            local voir=bouton(ligne,164,"Voir le véhicule",function()
                l.plaqueDemandee=v.id
                requete("fichePlaque",v.id,v.fausse)
            end,true)
            local retablir=bouton(ligne,164,"Rétablir l’originale",function()
                confirmer("Remplacer "..v.fausse.." par "..v.plaque.." sur "..v.modele.." ("..v.nom..") et supprimer le faux document ?",function() requete("restaurer",v.id,v.fausse) end)
            end)
            ligne.PerformLayout=function(_,w)
                voir:SetPos(w-180,17)
                retablir:SetPos(w-180,61)
            end
        end
        local vide=bloc(l,"Aucun résultat",{"Essaie une partie du numéro, du modèle ou du nom."})
        vide:SetVisible(false)
        champ.OnChange=function(self)
            l.filtrePlaques=self:GetValue()
            local recherche=cle(l.filtrePlaques)
            local trouve=false
            for ligne,contenu in pairs(lignes) do
                local visible=contenu:find(recherche,1,true)~=nil
                ligne:SetVisible(visible)
                trouve=trouve or visible
            end
            vide:SetVisible(not trouve)
            l:GetCanvas():InvalidateLayout(true)
        end
        if l.filtrePlaques and l.filtrePlaques~="" then
            champ:SetText(l.filtrePlaques)
            champ:OnChange()
        end
    else
        if #d.log==0 then return bloc(l,"Aucune opération du Faussaire",{}) end
        for _,r in ipairs(d.log) do
            local prix=(tonumber(r.montant) or 0)>0 and (string.Comma(tonumber(r.montant)," ").." €") or "—"
            local ligne=ligneAtelier(l,62)
            ligne:SetTooltip("Véhicule n°"..r.vehicule.."    ·    SteamID64   "..r.acteur)
            ligne.Paint=function(_,w,h)
                draw.RoundedBox(10,0,0,w,h,clair)
                texte(r.dateop,"Petit",16,31,brume)
                texte(couper(operationsFaussaire[r.operation] or r.operation,"Texte",w-338),"Texte",132,31,ivoire)
                texte(r.plaque or "—","Texte",w-176,31,ambre)
                texte(prix,"Texte",w-16,31,ivoire,2)
            end
        end
    end
end

function pages.gestion(d)
    local l=listeStaff
    if not pageFaussaireActive(l) then return end
    l.charge=true
    if d.automatique==nil or not d.modele or (d.vehicules[1] and not d.vehicules[1].modele) then
        l:GetCanvas():Clear()
        bloc(l,"Version serveur incompatible",{"Recharge la même version de lp_immatriculation sur le serveur et le client."})
        return
    end
    l.donnees=d
    afficherFaussaire(l,false)
end

local function integrerStaff()
    local m=LPMod and LPMod.Panneau
    if not m or not LPArm then return end
    m.PagesExtra=m.PagesExtra or {}
    local def={id="faussaire",titre="Faussaire",icone="card",acces=LPArm.ACCES_STAFF,construire=function(zone)
        local bandeau=vgui.Create("DPanel",zone)
        bandeau:Dock(TOP)
        bandeau:DockMargin(24,18,24,12)
        bandeau:SetTall(34)
        bandeau:SetPaintBackground(false)
        local onglets={}
        local l=vgui.Create("DScrollPanel",zone)
        listeStaff=l
        l.onglet=1
        l:Dock(FILL)
        l:DockMargin(24,0,24,16)
        if LPHud.StyliserListe then LPHud.StyliserListe(l) end
        l.ouvrir=function(i)
            if not l.donnees or l.onglet==i then return end
            l.onglet=i
            afficherFaussaire(l,true)
        end
        for i,nom in ipairs({"PNJ","Emplacements","Plaques","Historique"}) do
            local b=bouton(bandeau,110,nom,function() l.ouvrir(i) end)
            b:Dock(LEFT)
            b:DockMargin(0,0,6,0)
            b.Paint=function(self,w,h)
                local actif=l.onglet==i or i==1 and l.onglet==5
                draw.RoundedBox(8,0,0,w,h,actif and orLP or self:IsHovered() and survol or bord)
                texte(nom,"Petit",w/2,h/2,actif and encre or ivoire,1)
            end
            onglets[i]=b
        end
        bandeau.OnSizeChanged=function(_,w)
            local largeur=math.Clamp(math.floor((w-106)/4)-6,72,145)
            for _,b in ipairs(onglets) do b:SetWide(largeur) end
        end
        bouton(bandeau,104,"Actualiser",function() requete("gestion") end):Dock(RIGHT)
        bloc(l,"Chargement du Faussaire…",{})
        timer.Simple(4,function()
            if not pageFaussaireActive(l) or l.charge then return end
            l:GetCanvas():Clear()
            bloc(l,"Données indisponibles",{"Vérifie que tu es en service, puis clique sur Actualiser."})
        end)
        requete("gestion")
    end}
    local function inscrire(page)
        for i,autre in ipairs(m.PagesExtra) do
            if autre.id==page.id then m.PagesExtra[i]=page return end
        end
        m.PagesExtra[#m.PagesExtra+1]=page
    end
    inscrire({id="immatriculations",titre="Immatriculations",icone="card",acces=LPArm.ACCES_STAFF,construire=pageRegistre})
    inscrire(def)
end
hook.Add("InitPostEntity","LPImmat.Staff",integrerStaff)
timer.Simple(0,integrerStaff)

-- Document en lecture seule, sans curseur, comme les autres papiers du personnage.
local function document(d, personnel)
    if personnel and IsValid(fenetre) then fenetre:Remove() end
    if IsValid(presentation) then presentation:Remove() end
    local f = vgui.Create("DPanel")
    presentation = f
    f:SetMouseInputEnabled(false)
    f:SetKeyboardInputEnabled(false)
    local largeur, hauteur, peindre = I.Certificat(d, personnel)
    local x = math.floor((ScrW()-largeur)/2)
    local y = math.floor(ScrH()-hauteur-math.min(104,(ScrH()-hauteur)/2))
    local debut = RealTime()
    f:SetSize(largeur, hauteur)
    f:SetPos(x, y+40)
    f:SetAlpha(0)
    f.Think = function(self)
        local age = RealTime()-debut
        if age >= 8 then self:Remove() return end
        local t = math.Clamp(math.min(age,8-age)/0.28,0,1)
        local e = 1-(1-t)^3
        self:SetAlpha(255*e)
        self:SetPos(x, y+40*(1-e))
    end
    f.Paint = peindre
end

net.Receive("LPImmat", function()
    local genre, d = net.ReadString(), net.ReadTable()
    if genre == "lecture" then lecture=d lecture.fin=RealTime()+2 return end
    if pages[genre] then return pages[genre](d) end
    if genre == "active" then active = d return end
    if genre == "choix" then return portefeuille(d, true) end
    if genre == "liste" then return portefeuille(d) end
    if genre == "carte" or genre == "presentee" then return document(d, genre == "carte") end
    if genre ~= "registre" then return end
    local suivi = I.Staff(LocalPlayer())
    if suivi then I.Surveillee, I.Expiration = d.plaque, CurTime() + I.DureeRecherche end
    local lignes = { {"Titulaire", d.titulaire}, {"Modèle", d.modele}, {"Dossier", d.document} }
    for i,nom in ipairs(d.conducteurs or {}) do lignes[#lignes+1]={"Conducteur "..i,nom} end
    if d.vin then lignes[#lignes+1]={"VIN",d.vin} end
    if d.fraude then lignes[#lignes+1]={"Falsification",d.fraude} end
    if d.etat then lignes[#lignes + 1] = {"Situation", d.etat} end
    if d.staff then lignes[#lignes + 1] = {"Staff", d.staff} end
    local bas = 66
    local pas = math.min(38, math.floor((ScrH()-32-162-bas)/#lignes))
    local f = cadre("Registre des immatriculations", "search", 560, 162 + #lignes * pas + bas)
    local details = {}
    for _, l in ipairs(lignes) do
        local original = tostring(l[2] or "—")
        l[2] = couper(original, "Texte", f:GetWide() - 180)
        if original ~= l[2] then details[#details + 1] = original end
    end
    if #details > 0 then f:SetTooltip(table.concat(details, "\n")) end
    f.contenu = function(w, h)
        draw.RoundedBox(12, 20, 96, w - 40, h - 96 - bas, clair)
        plaque(d.plaque, 36, 112)
        surface.SetDrawColor(ambre)
        surface.DrawOutlinedRect(w-232,113,196,30,1)
        texte("Registre staff","Petit",w-134,128,ambre,1)
        for i, l in ipairs(lignes) do
            local y = 154 + (i - 1) * pas
            surface.SetDrawColor(bord)
            surface.DrawRect(36, y, w - 72, 1)
            texte(l[1], "Petit", 36, y + pas / 2, doux)
            texte(l[2], "Texte", w - 36, y + pas / 2, ivoire, 2)
        end
        if suivi then
            texte("Plaque surlignée à vue pendant 5 minutes.", "Petit", 22, h - 33, orLP)
        end
    end
end)

