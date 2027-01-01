-- oink.industries
-- lua source: addons/lp_immatriculation/lua/lp_immatriculation/cl_certificat.lua
-- Certificat fictif du serveur. Planche papier 620 × 800, sans ressource externe.
local I = LPImmat
local encre, bleu, rouge = Color(34,40,44), Color(35,60,101), Color(153,54,68)
local brun, vert, violet = Color(135,78,43), Color(35,91,78), Color(90,63,109)
local blanc, gris = Color(255,255,248), Color(67,78,78)
local genres = {citadine="Citadine",berline="Berline",suv="SUV",sport="Sportive",utilitaire="Utilitaire",moto="Deux-roues"}
local marques = {"Range Rover","Mercedes-AMG","Mercedes","BMW","Renault","Citroën","Volkswagen",
    "Peugeot","Dacia","DS","Toyota","Cadillac","Nissan","Audi","Lamborghini","Irisbus","Yamaha","Ford"}
local function decouper(nom)
    for _,m in ipairs(marques) do
        if nom:sub(1,#m+1):lower()==m:lower().." " then return m,nom:sub(#m+2) end
    end
    return "—",nom
end

local accents = {["à"]="À",["â"]="Â",["ç"]="Ç",["é"]="É",["è"]="È",["ê"]="Ê",["ë"]="Ë",
    ["î"]="Î",["ï"]="Ï",["ô"]="Ô",["ù"]="Ù",["û"]="Û",["ü"]="Ü",["œ"]="Œ"}
local function majuscules(s)
    return (s:upper():gsub("[\194-\223][\128-\191]",accents))
end
local function debut(s,n)
    if n==0 then return "" end
    return s:sub(1,(utf8.offset(s,n+1) or (#s+1))-1)
end

local polices = {}
local function police(n,face,gras)
    local id = "LPImmatPapier"..face..n.."x"..gras
    if not polices[id] then
        surface.CreateFont(id,{font=face,size=n,weight=gras,extended=true,antialias=true})
        polices[id]=true
    end
    return id
end

-- Mesurer et disposer le texte une fois, même pour les noms et adresses longs.
function I.Certificat(d, personnel)
    local echelle = math.min(1.12,(ScrW()-32)/620,(ScrH()-54)/800)
    local function px(n) return math.floor(n*echelle+0.5) end
    local W,H = px(620),px(800)
    local function fonte(n,face,gras) return police(math.max(10,px(n)),face or "Roboto",gras or 600) end
    local micro,legende,code = fonte(12),fonte(13),fonte(14,"Roboto",800)
    local machine,grand = fonte(18,"Consolas",700),fonte(24,"Consolas",700)
    local petit,titre = fonte(15,"Consolas",700),fonte(21,"Roboto",800)
    local imprime = {}
    local function t(x,y,largeur,policeTexte,valeur,couleur,align)
        local texte = tostring(valeur or "—"):gsub("[%c]"," ")
        local limite=px(largeur)
        surface.SetFont(policeTexte)
        if surface.GetTextSize(texte)>limite then
            local bas,haut=0,utf8.len(texte) or 0
            while bas<haut do
                local n=math.ceil((bas+haut)/2)
                if surface.GetTextSize(debut(texte,n).."…")<=limite then bas=n else haut=n-1 end
            end
            texte=debut(texte,bas).."…"
        end
        imprime[#imprime+1]={texte,policeTexte,px(x),px(y),couleur or encre,align or 0}
    end
    local marque,modele=decouper(d.modele or "—")
    local genre=d.modele=="BMX" and "Cycle" or (genres[d.categorie] or "—")
    local nom = majuscules(d.nom or d.titulaire or "—")
    local date=d.date or "—"
    local copie=(d.numero or 0)>1
    local adresse=d.adresse or "—"
    if adresse=="Aucun bail au nom du titulaire" then adresse="Aucun domicile déclaré" end
    local function champ(x,y,w,ref,valeur,c,policeValeur)
        t(x,y,34,code,ref,c)
        t(x+37,y,w-37,policeValeur or machine,valeur)
    end
    local clefs={
        {96,"A","Immatriculation",bleu},{132,"C.1","Nom du titulaire",brun},
        {186,"C.4a","Propriétaire",brun},{218,"C.3","Domicile",brun},
        {289,"D.1","Marque",bleu},{321,"D.3","Modèle",bleu},
        {353,"E","N° de série (VIN)",bleu},{385,"J.3","Carrosserie RP",violet},
        {417,"R","Couleur",vert},{449,"I","Date de délivrance",rouge},
        {481,"Z.1","Mention spéciale",rouge}
    }
    t(19,29,127,code,"LIBERTY PARIS",bleu)
    t(19,49,126,micro,"HÔTEL DE VILLE",gris)
    t(372,28,390,titre,"CERTIFICAT D’IMMATRICULATION",bleu,1)
    t(372,51,400,micro,"RÉPUBLIQUE FRANÇAISE    /    LIBERTY PARIS RP",gris,1)
    for _,v in ipairs(clefs) do
        t(18,v[1],28,code,v[2],v[4])
        t(49,v[1],105,legende,v[3],v[4])
    end
    champ(180,96,214,"A",d.plaque,bleu,grand)
    t(591,96,191,machine,d.document,gris,2)
    champ(180,132,390,"C.1",nom,brun)
    t(217,157,353,machine,d.prenom or "")
    champ(180,186,388,"C.4a","EST LE PROPRIÉTAIRE DU VÉHICULE",brun,petit)
    champ(180,218,360,"C.3",adresse,brun)
    t(217,243,336,petit,"LIBERTY PARIS",gris)
    champ(180,289,370,"D.1",majuscules(marque),bleu)
    champ(180,321,370,"D.3",majuscules(modele),bleu)
    champ(180,353,370,"E",d.vin,bleu)
    champ(180,385,370,"J.3",majuscules(genre),violet)
    champ(180,417,370,"R",majuscules(d.couleur or "—"),vert)
    champ(180,449,370,"I",date,rouge)
    champ(180,481,370,"Z.1",d.cession and "CHANGEMENT DE TITULAIRE" or copie and "DUPLICATA" or "USAGE PRIVÉ",rouge,petit)
    t(18,524,132,micro,"SERVICE DES TITRES",gris)
    t(18,542,130,micro,"AUTOMOBILES",gris)
    t(18,571,130,petit,"LIBERTY PARIS",bleu)
    t(180,532,167,fonte(22,"Roboto",800),"SPÉCIMEN RP",gris)
    t(180,557,188,micro,"Sans valeur administrative",gris)
    t(474,520,228,micro,"Délivré par la mairie",gris,1)
    t(474,551,230,fonte(19,"Segoe Script",500),d.signature,bleu,1)
    t(18,624,128,code,"COUPON",bleu)
    t(18,644,128,code,"DÉTACHABLE",bleu)
    t(18,686,128,micro,"Document de jeu",gris)
    t(18,705,128,micro,"Liberty Paris RP",gris)
    local conducteurs=d.conducteurs or {}
    t(180,618,305,code,"CONDUCTEURS SECONDAIRES ("..#conducteurs..")",bleu)
    if #conducteurs>0 then
        for i,identite in ipairs(conducteurs) do
            t(180,626+i*24,306,petit,i.."  "..identite)
        end
    else
        t(180,642,306,petit,"Aucun conducteur secondaire inscrit",gris)
        t(180,668,167,grand,d.plaque)
        t(357,668,126,machine,date)
        t(180,691,294,petit,d.vin)
        t(180,711,300,petit,d.modele)
        t(180,731,300,petit,majuscules(d.titulaire or "—"))
    end
    t(545,662,94,fonte(36,"Consolas",700),"LP",bleu,1)
    t(545,690,90,micro,"PARIS RP",bleu,1)
    t(18,765,579,machine,"LP<RPG<<"..d.plaque.."<<<<"..d.document.."<<<<<",encre)
    t(18,786,582,petit,"SPECIMEN<<LIBERTY<PARIS<<"..d.vin.."<<<<<",gris)
    local note = personnel and (d.empruntee and "Carte confiée" or d.copie and "Ta carte grise · Faux document" or "Ta carte grise") or "Carte grise présentée"
    t(596,764,182,micro,note,bleu,2)

    local function rect(x,y,w,h,c)
        surface.SetDrawColor(c)
        surface.DrawRect(px(x),px(y),math.max(1,px(x+w)-px(x)),math.max(1,px(y+h)-px(y)))
    end
    local function ligne(x,y,x2,y2,c)
        surface.SetDrawColor(c)
        surface.DrawLine(px(x),px(y),px(x2),px(y2))
    end
    local ombre, pli = Color(69,72,54,42),Color(255,255,255,155)
    local bordure,leger=Color(96,110,103,135),Color(125,113,83,56)
    local bandes={}
    for i=0,111 do
        local u=i/111
        local ocre=math.sin(u*math.pi)^2
        bandes[i+1]=Color(220+34*ocre,232-4*ocre,225-42*ocre)
    end
    local barres={}
    for i=0,76 do
        local b=(i*i+17*i+9)%11
        barres[i+1]=1+(b+i*7)%4
    end
    -- Motif de papier en arrière-plan, calculé une fois à l'ouverture.
    local courbes={}
    for i=0,11 do
        local points={}
        for j=0,24 do
            local u=j/24
            points[j+1]={px(165+442*u),px(115+i*42+math.sin(5*u+i*0.42)*23)}
        end
        courbes[i+1]=points
    end
    local lavis=Color(255,255,255,54)
    local filigrane=Color(255,255,255,77)
    local ivoire,timbre=Color(238,240,233),Color(154,183,187,120)
    return W,H,function()
        rect(0,0,620,800,blanc)
        for i,col in ipairs(bandes) do rect(162+(i-1)*4,70,4,674,col) end
        rect(162,70,448,196,lavis)
        surface.SetDrawColor(filigrane)
        for _,points in ipairs(courbes) do
            for j=2,#points do
                local a,b=points[j-1],points[j]
                surface.DrawLine(a[1],a[2],b[1],b[2])
            end
        end
        -- Tour Eiffel stylisée, centrée sur la colonne technique.
        for _,sens in ipairs({-1,1}) do
            for i=0,3 do
                local function trait(x,y,u,v)
                    ligne(452+sens*(x+i),y,452+sens*(u+i),v,filigrane)
                end
                trait(1,282,9,355)
                trait(9,355,25,427)
                trait(25,427,55,487)
                trait(10,355,18,390)
                trait(18,390,14,404)
                trait(14,404,26,427)
                trait(26,427,15,437)
                trait(15,437,39,487)
                trait(0,460,18,465)
                trait(18,465,35,482)
            end
        end
        rect(448,290,11,5,pli)
        rect(436,354,33,5,pli)
        rect(417,425,71,6,pli)
        rect(10,69,600,1,bordure)
        rect(10,70,145,674,ivoire)
        rect(18,62,40,3,bleu) rect(99,62,40,3,rouge)
        for _,v in ipairs(clefs) do
            rect(10,v[1]-16,3,31,v[4])
            rect(14,v[1]+15,139,1,leger)
            if v[1]>=289 then rect(172,v[1]+15,380,1,leger) end
        end
        rect(162,70,1,674,bordure)
        rect(172,113,388,1,brun)
        rect(172,114,1,146,brun)
        rect(172,259,388,1,brun)
        rect(172,260,388,1,pli)
        for _,y in ipairs({268,502}) do
            rect(9,y,602,2,ombre) rect(9,y+2,602,2,pli)
        end
        for i,h in ipairs(barres) do rect(574,124+i*4.8,20,h,encre) end
        for i=0,74 do rect(10+i*8,592,4,1,gris) end
        rect(10,744,600,1,bordure)
        rect(498,626,94,90,timbre)
        for i=0,10 do
            ligne(498,626+i*8,588-i*8,716,pli)
            ligne(500+i*8,626,592,714-i*8,pli)
        end
        surface.SetDrawColor(bleu)
        surface.DrawOutlinedRect(px(503),px(631),px(84),px(80),1)
        for _,v in ipairs(imprime) do draw.SimpleText(v[1],v[2],v[3],v[4],v[5],v[6],TEXT_ALIGN_CENTER) end
    end
end

