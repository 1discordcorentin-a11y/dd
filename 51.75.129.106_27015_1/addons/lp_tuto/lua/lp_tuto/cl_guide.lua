-- oink.industries
-- lua source: addons/lp_tuto/lua/lp_tuto/cl_guide.lua
local T = LPTuto
-- Guide et tutoriel partagent la même taille compacte, sans double réduction.
local function S(n)
    local echelle = math.min(ScrH()/950, ScrW()/1190, 1.65)
    return math.floor(n * math.min(echelle, math.max(0.76, echelle*0.85)) + 0.5)
end
T.S = S
local function polices()
    for _, n in ipairs({15, 17, 19, 22, 30, 36}) do
        surface.CreateFont("LPGuide" .. n, {
            font = "Roboto", size = math.max(12, S(n)), weight = n == 19 and 500 or 800,
            extended = true, antialias = true
        })
        surface.CreateFont("LPTuto" .. n, {
            font = "Roboto", size = math.max(11, S(n)), weight = n == 19 and 500 or 800,
            extended = true, antialias = true
        })
    end
end
polices()
hook.Add("OnScreenSizeChanged", "LPTuto", polices)

T.fond, T.texte, T.doux = Color(11,20,40,250), Color(243,239,227), Color(155,164,185)
T.orClair, T.bleu = Color(198,163,94), Color(53,100,196)
function T.Ligne(s, taille, x, y, c, max)
    local f = type(taille) == "string" and taille or "LPTuto" .. taille
    if max then
        surface.SetFont(f)
        if surface.GetTextSize(s) > max then
            while #s > 0 and surface.GetTextSize(s .. "…") > max do
                s = string.gsub(s, "[%z\1-\127\194-\244][\128-\191]*$", "")
            end
            s = s .. "…"
        end
    end
    draw.SimpleText(s, f, x, y, c or T.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
function T.TouchePostures()
    return LPPoses and LPPoses.NomTouche and LPPoses.NomTouche() or "K"
end

function T.Touches()
    local function bind(cmd, def)
        return string.upper(input.LookupBinding(cmd) or def)
    end
    local voix = LPVoix.CodeTouche and input.GetKeyName(LPVoix.CodeTouche())
    return bind("gm_showspare2","F4"), bind("+menu_context","C"),
        string.upper(input.GetKeyName(LPHud.Config.Actions.Touche) or "G"),
        string.upper(voix or "M"), LPTel.NomTouche(), bind("+voicerecord","X")
end

-- Une rubrique tient sur une page. Les mots-clés complètent les textes affichés.
local rubriques = {"Premiers pas", "Téléphone", "Vie en ville", "Aide et règles"}
local function sujets()
    local f,c,g,m,tel,micro = T.Touches()
    local tab = string.upper(input.LookupBinding("+showscores") or "TAB")
    local ouvrir = "Sors ton téléphone avec la touche "..tel.."."
    return {
        {1,"money","Gagner de l’argent","Ta première livraison",f,"travail salaire job livreur",
            "Appuie sur "..f.." et ouvre « Métiers ».",
            "Choisis « Livreur » et confirme ton choix.",
            "Ouvre Liberty Eats sur ton téléphone et accepte une commande."},
        {1,"job","Changer de métier","Choisir un métier",f,"emploi job travailler",
            "Appuie sur "..f.." et ouvre « Métiers ».",
            "Lis les conditions sur la fiche du métier.",
            "Si le métier est disponible, confirme ton choix."},
        {1,"pin","Trouver mon chemin","Utiliser le GPS",tel,"itinéraire carte trajet destination",
            ouvrir,"Ouvre l’application GPS.","Choisis un lieu pour afficher le trajet."},
        {1,"hand","Interagir avec un joueur","Utiliser le menu d’action",g,"porte carte identité objet",
            "Approche-toi et vise la personne.",
            "Maintiens "..g.." et place la souris sur l’action souhaitée.",
            "Relâche "..g.." pour la lancer. Essaie aussi sur une porte ou un objet."},
        {1,"mic","Parler aux autres","Utiliser le micro",micro,"voix vocal son portée",
            "Maintiens "..micro.." pour parler.",
            "Appuie sur "..m.." pour changer la portée de ta voix.",
            "Choisis entre chuchoter (5 m), parler (12 m) et crier (20 m)."},
        {2,"card","Donner mon numéro","Partager mon numéro",tel,"contacts téléphone",
            "Place-toi face à la personne.",
            "Appuie sur "..tel.." et ouvre « Contacts ».",
            "Choisis « Donner mon numéro à la personne en face »."},
        {2,"chat","Envoyer un SMS","Écrire un message",tel,"texto téléphone",
            ouvrir,"Dans « Messages », touche le crayon.",
            "Choisis un contact ou saisis un numéro, puis écris et envoie ton SMS."},
        {2,"user","Ajouter un contact","Enregistrer un numéro",tel,"répertoire téléphone",
            ouvrir,"Dans « Contacts », choisis « Ajouter un contact ».",
            "Renseigne le nom et le numéro, puis enregistre."},
        {2,"siren","Appeler les secours","Demander de l’aide en jeu",tel,"urgence police pompier panne blessé dépanneur",
            "Appuie sur "..tel.." et ouvre « Urgences ».",
            "Choisis la police (17), les pompiers (18) ou le dépannage (16).",
            "Décris la situation et envoie ta demande."},
        {2,"users","Créer une organisation","Créer mon groupe",tel,"gang équipe téléphone",
            ouvrir,"Ouvre « Organisation » et choisis « Créer ».",
            "Vérifie les conditions et remplis les champs demandés."},
        {3,"wallet","Retirer de l’argent","Utiliser un distributeur",nil,"banque atm espèces liquide",
            "Approche-toi d’un distributeur de billets et utilise-le.",
            "Choisis le retrait, saisis le montant et confirme."},
        {3,"file","Passer mon permis","À l’auto-école",nil,"conduite voiture code route examen",
            "Rends-toi à l’auto-école.",
            "Passe le code de la route sur un ordinateur.",
            "Une fois le code obtenu, passe l’épreuve pratique."},
        {3,"bag","Acheter une voiture","Chez le concessionnaire",nil,"véhicule auto garage",
            "Rends-toi chez le concessionnaire.",
            "Sélectionne le véhicule qui t’intéresse.",
            "Vérifie son prix avant de confirmer l’achat."},
        {3,"lock","Louer un logement","Trouver un toit",nil,"maison appartement loyer propriété",
            "Repère le panneau de location près de la porte.",
            "Choisis la durée et vérifie le prix avant de confirmer.",
            "Attention, la location prend fin à ta déconnexion."},
        {3,"shirt","Changer de vêtements","Modifier ma tenue",c,"habits apparence",
            "Maintiens "..c.." pour ouvrir le menu rapide.",
            "Clique sur « Changer de vêtements »."},
        {3,"user","Prendre une posture","Choisir une posture",T.TouchePostures(),"poses emotes animations bras croisés assis",
            "Appuie sur "..T.TouchePostures().." ou clique sur « Postures » dans le menu "..c..".",
            "Choisis une posture, par exemple « Bras croisés ».",
            "Bouge pour arrêter la posture."},
        {4,"admin","Signaler un problème","Contacter un admin",c,"ticket modérateur bug aide staff conflit",
            "Maintiens "..c.." et clique sur « Appeler un admin ».",
            "Décris le problème et envoie ton ticket.",
            "Pour une urgence en jeu, utilise plutôt « Urgences » sur ton téléphone."},
        {4,"notes","Lire le règlement","Les règles du serveur",f,"rp roleplay",
            "Appuie sur "..f.." pour ouvrir le menu principal.",
            "Clique sur l’onglet « Règlement »."},
        {4,"box","Trouver mon équipement","Le matériel de mon métier",f,"entités acheter objets",
            "Appuie sur "..f.." et ouvre « Entités ».",
            "Les objets disponibles dépendent de ton métier.",
            "Vérifie le prix avant de faire un achat."},
        {4,"users","Voir les joueurs","Les joueurs connectés",tab,"liste scoreboard",
            "Maintiens "..tab.." pour voir la liste des joueurs.",
            "Clique sur un joueur pour consulter sa fiche."}
    }
end

local accents = {["à"]="a",["â"]="a",["é"]="e",["è"]="e",["ê"]="e",["ë"]="e",
        ["î"]="i",["ï"]="i",["ô"]="o",["ù"]="u",["û"]="u",["ç"]="c",["É"]="e",["À"]="a"}
local function normaliser(s)
    return s:gsub("Â","a"):gsub("È","e")
        :gsub("[\194-\244][\128-\191]*",function(ch) return accents[ch] or " " end):lower():gsub("[^%w]+"," ")
end

-- Couper aux espaces explicites pour conserver les caractères UTF-8.
local function lignesEtape(texte)
    local lignes,ligne = {}, ""
    for mot in texte:gmatch("[^ ]+") do
        local suite = ligne == "" and mot or (ligne.." "..mot)
        if ligne ~= "" and LPHud.Largeur(suite,"LPGuide19") > S(382) then
            lignes[#lignes+1],ligne = ligne,mot
        else
            ligne = suite
        end
    end
    lignes[#lignes+1] = ligne
    return lignes
end

local function guide()
    if T.etape then
        if T.etape == 6 then T.GuideTrouve() end
        return
    end
    if IsValid(T.guide) then T.guide:Remove() end
    local H = LPHud
    H.MenuC.Fermer()
    local p = vgui.Create("EditablePanel")
    T.guide = p
    p:SetSize(S(884),S(590))
    p:SetPos(math.floor((ScrW()-p:GetWide())/2),math.floor((ScrH()-p:GetTall())/2))
    p:MakePopup()
    p:SetAlpha(0)
    p:AlphaTo(255,0.14)
    local tous = sujets()
    for _,q in ipairs(tous) do
        q.index = normaliser(rubriques[q[1]].." "..q[3].." "..q[4].." "..(q[5] or "").." "..table.concat(q," ",6))
        q.lignes = {}
        for j=7,#q do
            q.lignes[#q.lignes+1] = lignesEtape(q[j])
        end
    end
    local section,page,selection = 1,1,1
    local liste,filtre = {},false
    local fond,champ,actif = Color(11,20,40,253),Color(19,30,54),Color(38,55,83)
    local trait,gris = Color(34,48,77),Color(155,164,185)
    local orIcone,clair = {198,163,94},{182,201,229}
    local function centre(txt,taille,x,y,couleur)
        draw.SimpleText(txt,"LPGuide"..taille,x,y,couleur,1,1)
    end
    local function bouton(x,y,w,h,paint,action)
        local b = vgui.Create("DButton",p)
        b:SetPos(S(x),S(y))
        b:SetSize(S(w),S(h))
        b:SetText("")
        b.Paint = paint
        b.DoClick = action
        return b
    end
    local function fermer() if IsValid(p) then p:Remove() end end
    local recherche = vgui.Create("DTextEntry",p)
    recherche:SetPos(S(488),S(34))
    recherche:SetSize(S(272),S(36))
    recherche:SetFont("LPGuide17")
    recherche:SetDrawLanguageID(false)
    recherche:SetUpdateOnType(true)
    local curseur = Color(66,102,159)
    recherche.Paint = function(self)
        self:DrawTextEntryText(T.texte,curseur,T.texte)
    end
    local mettreAJour
    local function filtrer(texte)
        liste,page,selection = {},1,1
        local mots = normaliser(texte)
        filtre = mots:find("%w") ~= nil
        for _,q in ipairs(tous) do
            local ok = filtre or q[1]==section
            for mot in mots:gmatch("%w+") do
                if not q.index:find(mot,1,true) then ok=false break end
            end
            if ok then liste[#liste+1]=q end
        end
        mettreAJour()
    end
    recherche.OnValueChange = function(_,v) filtrer(v) end
    local function effacer()
        recherche:SetText("")
        filtrer("")
    end
    local function echap(_,code)
        if code ~= KEY_ESCAPE then return end
        if filtre then effacer() else fermer() end
        return true
    end
    p.OnKeyCodePressed = echap
    recherche.OnKeyCodeTyped = echap
    bouton(810,30,44,44,function(self,w,h)
        draw.RoundedBox(S(12),0,0,w,h,self:IsHovered() and actif or champ)
        H.Icone("cross",w/2,h/2,S(18),clair)
    end,fermer)
    local vider = bouton(760,34,36,36,function(self,w,h)
        H.Icone("cross",w/2,h/2,S(14),self:IsHovered() and orIcone or clair)
    end,effacer)
    local controles = {}
    local onglets = {{30,156,"star"},{202,132,"chat"},{350,142,"pin"},{508,148,"info"}}
    for i,nom in ipairs(rubriques) do
        local place = onglets[i]
        bouton(place[1],99,place[2],49,function(self,w,h)
            local choisi = not filtre and i==section
            H.Icone(place[3],S(15),S(21),S(16),choisi and orIcone or clair)
            T.Ligne(nom,"LPGuide17",S(32),S(21),choisi and T.orClair or (self:IsHovered() and T.texte or gris))
            if choisi then draw.RoundedBox(S(2),0,h-S(3),w,S(3),T.orClair) end
        end,function() section=i effacer() end)
    end
    for i=1,5 do
        local function indice() return (page-1)*5+i end
        local b = bouton(30,174+(i-1)*61,326,54,function(self,w,h)
            local q = liste[indice()]
            if not q then return end
            local choisi = selection==indice()
            if choisi or self:IsHovered() then
                draw.RoundedBox(S(11),0,0,w,h,choisi and actif or champ)
            end
            H.Icone(q[2],S(26),h/2,S(18),choisi and orIcone or clair)
            T.Ligne(q[3],"LPGuide17",S(50),h/2,choisi and T.texte or T.doux,w-S(82))
            if choisi then H.Icone("right",w-S(20),h/2,S(16),orIcone) end
        end,function() if liste[indice()] then selection=indice() end end)
        controles[b] = function() return liste[indice()]~=nil end
    end
    for i,delta in ipairs({-1,1}) do
        local function possible() return page+delta>=1 and (page+delta-1)*5<#liste end
        local b = bouton(i==1 and 115 or 229,481,36,36,function(self,w,h)
            H.Icone(delta<0 and "left" or "right",w/2,h/2,S(16),self:IsHovered() and orIcone or clair)
        end,function()
            if possible() then page=page+delta selection=(page-1)*5+1 mettreAJour() end
        end)
        controles[b] = possible
    end
    mettreAJour = function()
        vider:SetVisible(recherche:GetValue()~="")
        for b,visible in pairs(controles) do b:SetVisible(visible()) end
    end
    filtrer("")
    bouton(30,530,220,48,function(self,_,h)
        H.Icone("back",S(11),h/2,S(16),self:IsHovered() and orIcone or clair)
        T.Ligne("Rejouer le tutoriel","LPGuide17",S(30),h/2,self:IsHovered() and T.orClair or T.doux)
    end,function() fermer() RunConsoleCommand("lp_tuto") end)
    p.Paint = function(_,w,h)
        draw.RoundedBox(S(20),0,0,w,h,fond)
        T.Ligne("LIBERTY PARIS   /   GUIDE","LPGuide15",S(32),S(34),T.orClair)
        T.Ligne("Comment faire ?","LPGuide30",S(32),S(70),T.texte)
        draw.RoundedBox(S(12),S(448),S(30),S(348),S(44),recherche:HasFocus() and actif or champ)
        H.Icone("search",S(470),S(52),S(17),clair)
        if recherche:GetValue()=="" and not recherche:HasFocus() then
            T.Ligne("Rechercher un sujet…","LPGuide17",S(490),S(52),gris)
        end
        draw.RoundedBox(0,S(30),S(147),S(824),1,trait)
        draw.RoundedBox(0,S(30),S(524),S(824),1,trait)
        draw.SimpleText(filtre and "Échap pour effacer" or "Échap pour fermer","LPGuide15",w-S(32),S(554),gris,2,1)
        if filtre then
            draw.SimpleText(#liste==1 and "1 résultat" or (#liste.." résultats"),"LPGuide15",w-S(32),S(120),gris,2,1)
        end
        local q = liste[selection]
        if not q then
            H.Icone("search",w/2,S(273),S(32),clair)
            centre("Aucun sujet trouvé",22,w/2,S(326),T.texte)
            centre("Essaie « GPS », « permis » ou « métier ».",19,w/2,S(364),gris)
            return
        end
        if #liste>5 then centre(page.." / "..math.ceil(#liste/5),15,S(190),S(499),gris) end
        draw.RoundedBox(S(16),S(378),S(174),S(476),S(326),champ)
        T.Ligne(q[4],"LPGuide22",S(404),S(211),T.texte,S(424))
        local nombre = 0
        for _,bloc in ipairs(q.lignes) do nombre=nombre+#bloc end
        local espace = math.min(S(17),math.floor((S(158)-(nombre-1)*S(23))/math.max(1,#q.lignes-1)))
        local y=S(264)
        for i,lignes in ipairs(q.lignes) do
            draw.RoundedBox(S(13),S(404),y-S(13),S(26),S(26),actif)
            centre(tostring(i),15,S(417),y,T.orClair)
            for _,texte in ipairs(lignes) do
                T.Ligne(texte,"LPGuide19",S(446),y,T.texte)
                y=y+S(23)
            end
            y=y+espace
        end
        if q[5] then
            draw.RoundedBox(0,S(404),S(437),S(424),1,trait)
            T.Ligne("Touche à utiliser","LPGuide17",S(404),S(468),gris)
            local largeur=math.min(S(190),math.max(S(52),H.Largeur(q[5],"LPGuide17")+S(26)))
            draw.RoundedBox(S(8),S(828)-largeur,S(452),largeur,S(32),actif)
            centre(q[5],17,S(828)-largeur/2,S(468),T.orClair)
        end
    end
end
hook.Add("LPHud_MenuC","LPTuto",function(items)
    items[#items+1] = { label = "Comment faire ?", icone = "info", tuto = true, fn = guide }
end)

