-- oink.industries
-- lua source: addons/ark_boutique/lua/ark_boutique/cl_boutique_design.lua
-- Présentation de la boutique. Les achats et tirages gardent leurs receivers métier.
if SERVER then return end
ArkBoutique = ArkBoutique or {}
local B = ArkBoutique
B.Design = B.Design or {}
local D = B.Design
-- JETONS DU THEME. La boutique et ses rerolls ont leur propre charte, tiree des
-- images livrees (pinceau rouge, jaune #FFC300, police JANSINA) : ni jeton
-- ARK_UI ni RNDX dans ces ecrans, sinon on voit deux interfaces empilees. La
-- discipline d'ARK_UI s'applique quand meme : ces jetons et aucun autre, zero
-- allocation par image, polices a l'echelle de la mise en page (k).
local white, gold = Color(255,255,255), Color(255,195,0)
local ink = Color(20,20,20)            -- texte pose sur le jaune
local rouge = Color(255,60,60)         -- perte definitive, manque de gemmes
local terne = Color(255,255,255,120)   -- texte inactif
local gemBleu = Color(100,232,248)     -- teinte de la gemme bleue livree
local labelKG = Color(255,205,125)     -- etiquettes de KG sans image
D.C = {BLANC=white,JAUNE=gold,ENCRE=ink,ROUGE=rouge,TERNE=terne,BLEU=gemBleu,LABEL_KG=labelKG}
local mats = D.materialCache or {}
D.materialCache = mats
local queue,queued,head = {},{},1
local warmNext
local function enqueue(name)
    if mats[name] or queued[name] then return end
    queue[#queue+1]=name;queued[name]=true
    if warmNext then hook.Add("Think","ArkBoutique_PreloadTextures",warmNext) end
end
function D.Material(name)
    if not mats[name] then mats[name] = Material("ark_boutique/ark_bq_" .. name .. ".png", "smooth noclamp") end
    return mats[name]
end
function D.Image(name,x,y,w,h,alpha)
    if not mats[name] then enqueue(name) return end
    surface.SetMaterial(mats[name])
    surface.SetDrawColor(255,255,255,alpha or 255)
    surface.DrawTexturedRect(x,y,w,h)
end
-- Une fois presentes, les images ne disparaissent plus : un seul test disque,
-- au lieu d'un par icone et par image (GetIcon passe par ici dans la roue).
-- 18/12 : le « non » aussi est retenu, 5 s. Sans le contenu (Workshop refusé ou raté),
-- le test disque partait à chaque image (préchargement) et à chaque icône de la roue,
-- toute la session. Avec le contenu, le premier test répond oui comme avant.
local pret,prochainTest=false,0
function D.Ready()
    if not pret and RealTime()>=prochainTest then
        pret=file.Exists("materials/ark_boutique/ark_bq_bg_accueil.png","GAME")
        if not pret then prochainTest=RealTime()+5 end
    end
    return pret
end
-- Une seule texture par frame, en dehors des Paint : le premier clic ne décode
-- plus tous les grands PNG d'un coup. Le cache survit à la fermeture du menu.
-- 18/12 : seul l'accueil est préchargé à l'entrée en jeu. Le reste (écrans de reroll,
-- ~116 Mio de textures) attend la première ouverture de la boutique : un joueur qui ne
-- l'ouvre jamais ne le paie plus. Mêmes fichiers, mêmes réglages, même ordre.
for _,name in ipairs({"bg_accueil","card_reroll","card_cosmetique","card_promo","gem","btn_credits","exit","tab_hl","case"}) do enqueue(name) end
local RESTE={"sel_kekkei","sel_pupille","bg_kekkei","band_kekkei","btn_lancer_k","btn_auto_k","case_none","retour","info",
    "bg_pupille","band_pupille","btn_lancer_p","btn_auto_p","slot_code","slot_cadeau","confirm"}
for _,name in ipairs({"bakuton","deiton","hyoton","inkuton","jikuton","komyoton","koton","meiton","mokuton","ranton","sakin","shakuton","shoton","sokuton","taiton","yoton"}) do RESTE[#RESTE+1]="kg_"..name RESTE[#RESTE+1]="lbl_"..name end
local resteEnFile=false
function D.PrechargerReste()
    if resteEnFile then return end
    resteEnFile=true
    for _,name in ipairs(RESTE) do enqueue(name) end
end
-- Un écran de reroll qui s'ouvre avant la fin du préchargement charge tout de suite
-- ce qui manque : il ne s'affiche jamais à moitié.
function D.ChargerReste()
    if not D.Ready() then return end
    D.PrechargerReste()
    for _,name in ipairs(RESTE) do if not mats[name] then D.Material(name) end end
end
function D.WarmNext()
    local name=queue[head]
    if not name then
        hook.Remove("Think","ArkBoutique_PreloadTextures")
        return
    end
    if not IsValid(LocalPlayer()) or not D.Ready() then return end
    head=head+1
    D.Material(name)
    if not queue[head] then hook.Remove("Think","ArkBoutique_PreloadTextures") end
end
warmNext = D.WarmNext
hook.Add("Think","ArkBoutique_PreloadTextures",D.WarmNext)
-- Cadre pinceau en neuf tranches : les coins gardent leur taille, les bords ne
-- s'etirent que dans leur longueur. Etirer le PNG entier (comme band_kekkei sur
-- les cartes de l'accueil) amincissait les bords verticaux, epaississait ceux
-- du haut et changeait le retrait du cadre d'une carte a l'autre.
-- Decoupe de chaque cadre : taille du PNG (sw, sh), bas utile (y1 : sans
-- l'ombre portee, sinon le cadre ne remplit pas sa case), marges du cadre en
-- pixels source (l, t, r, b) et zone du centre (c, par defaut l'interieur).
local NEUF={
    slot={sw=414,sh=74,y1=58,l=16,t=10,r=16,b=8},
    case={sw=344,sh=357,l=40,t=40,r=40,b=40},
    confirm={sw=1149,sh=571,l=48,t=48,r=48,b=48},
    card_promo={sw=1384,sh=867,l=56,t=56,r=56,b=56,c={700,300,1330,810}},
}
NEUF.slot_code=NEUF.slot NEUF.slot_cadeau=NEUF.slot
-- s : echelle des marges (pixels source -> ecran). Rend false tant que l'image
-- n'est pas chargee : l'appelant dessine un repli.
function D.Nine(name,x,y,w,h,s,alpha)
    local mat=mats[name]
    if not mat then enqueue(name) return false end
    local n=NEUF[name]
    local sw,sh,y1=n.sw,n.sh,n.y1 or n.sh
    local l,t,r,b=math.min(n.l*s,w/2),math.min(n.t*s,h/2),math.min(n.r*s,w/2),math.min(n.b*s,h/2)
    surface.SetMaterial(mat)
    surface.SetDrawColor(255,255,255,alpha or 255)
    local u1,u2,v1,v2,v3=n.l/sw,1-n.r/sw,n.t/sh,(y1-n.b)/sh,y1/sh
    -- Bords arrondis au pixel entier : GMod tronque les rectangles, des bords
    -- fractionnaires (k, 0.2*k...) laisseraient un trait vide entre deux tranches.
    local Rd=math.Round
    local xa,xb,xc,xd=Rd(x),Rd(x+l),Rd(x+w-r),Rd(x+w)
    local ya,yb,yc,yd=Rd(y),Rd(y+t),Rd(y+h-b),Rd(y+h)
    local c=n.c
    local R=surface.DrawTexturedRectUV
    R(xa,ya,xb-xa,yb-ya,0,0,u1,v1) R(xb,ya,xc-xb,yb-ya,u1,0,u2,v1) R(xc,ya,xd-xc,yb-ya,u2,0,1,v1)
    R(xa,yb,xb-xa,yc-yb,0,v1,u1,v2)
    if c then R(xb,yb,xc-xb,yc-yb,c[1]/sw,c[2]/sh,c[3]/sw,c[4]/sh) else R(xb,yb,xc-xb,yc-yb,u1,v1,u2,v2) end
    R(xc,yb,xd-xc,yc-yb,u2,v1,1,v2)
    R(xa,yc,xb-xa,yd-yc,0,v2,u1,v3) R(xb,yc,xc-xb,yd-yc,u1,v2,u2,v3) R(xc,yc,xd-xc,yd-yc,u2,v2,1,v3)
    return true
end
-- Fond plein ecran en « cover » : recadre, jamais etire hors du 16:9.
function D.Couvrir(name,x,y,w,h,sw,sh)
    local mat=mats[name]
    if not mat then enqueue(name) return end
    local s=math.max(w/sw,h/sh)
    local u=(1-w/(sw*s))/2
    local v=(1-h/(sh*s))/2
    surface.SetMaterial(mat)
    surface.SetDrawColor(255,255,255,255)
    surface.DrawTexturedRectUV(x,y,w,h,u,v,1-u,1-v)
end
function D.HoverImage(p,name,w,h)
    p.arkHover=Lerp(math.min(1,FrameTime()*14),p.arkHover or 0,p:IsHovered() and 1 or 0)
    local inset=math.min(w,h)*0.025*(1-p.arkHover)
    D.Image(name,inset,inset,w-2*inset,h-2*inset,225+30*p.arkHover)
end
local function soundUI(name)
    surface.PlaySound("ark_bq/ark_bq_" .. name .. ".wav")
end
D.Son = soundUI
-- Entrees : 0 -> 1 en OutCubic, sur l'horloge locale (RealTime).
local function easeOut(t) t=math.Clamp(t,0,1) return 1-(1-t)^3 end
-- Etiquette pinceau d'un KG (lbl_<kg>.png, couleur et kanji du KG), hauteur h,
-- calee a gauche en x. Rend false si le KG n'en a pas : l'appelant ecrit le nom.
local sansEtiquette,clesEtiquette={},{}
local function cleKG(nom) return nom=="Kuton" and "koton" or string.lower(nom or "") end
function D.Etiquette(nom,x,y,h,alpha)
    if not nom or nom=="" then return false end
    -- Cle faite une fois par nom : aucune chaine refaite a chaque image.
    local key=clesEtiquette[nom]
    if not key then key="lbl_"..cleKG(nom) clesEtiquette[nom]=key end
    if sansEtiquette[key] then return false end
    local mat=mats[key]
    if not mat then
        -- Un seul test disque par KG, jamais un par image.
        if sansEtiquette[key]==nil then
            sansEtiquette[key]=not file.Exists("materials/ark_boutique/ark_bq_"..key..".png","GAME")
            if sansEtiquette[key] then return false end
        end
        enqueue(key)
        return false
    end
    if mat:IsError() then sansEtiquette[key]=true return false end
    local w=h*mat:Width()/math.max(1,mat:Height())
    surface.SetMaterial(mat)
    surface.SetDrawColor(255,255,255,alpha or 255)
    surface.DrawTexturedRect(x,y,w,h)
    return true
end
-- LA GEMME, dessinee : les facettes de gem.png, reprises en polygones pour
-- avoir la meme gemme en bleu et en jaune (seule la bleue a ete livree).
-- Coordonnees dans la case 512 du PNG, triangles deja en sens horaire.
local GEMME_TRI={
    {256,4,408,215,197,264,1},{256,4,197,264,88,160,1},{256,4,378,112,408,215,2},
    {88,160,197,264,137,400,3},{197,264,308,443,137,400,4},{197,264,408,215,308,443,5},
    {408,215,392,333,308,443,6},
}
-- Teintes par facette, relevees sur gem.png ; le jaune suit la meme lumiere.
local GEMME_TEINTE={
    bleu={{113,252,255},{65,157,170},{94,217,232},{98,226,241},{102,235,251},{61,144,157}},
    jaune={{255,228,96},{178,128,0},{242,188,12},{250,198,24},{255,210,44},{160,112,0}},
}
-- cache : table gardee par l'appelant ; les sommets n'y sont recalcules que si
-- la position ou la taille changent (aucune table creee par image).
function D.Gemme(cache,devise,x,y,s,alpha)
    if cache.x~=x or cache.y~=y or cache.s~=s then
        cache.x,cache.y,cache.s=x,y,s
        for i,t in ipairs(GEMME_TRI) do
            local p=cache[i] or {{},{},{}}
            cache[i]=p
            for j=1,3 do p[j].x=x+t[j*2-1]*s/512 p[j].y=y+t[j*2]*s/512 end
        end
    end
    local teinte=GEMME_TEINTE[devise=="jaune" and "jaune" or "bleu"]
    draw.NoTexture()
    for i,t in ipairs(GEMME_TRI) do
        local c=teinte[t[7]]
        surface.SetDrawColor(c[1],c[2],c[3],alpha or 255)
        surface.DrawPoly(cache[i])
    end
end
local fontScale
-- Deux soldes distincts, au theme : tuile sombre a bord pinceau (case.png),
-- gemme dessinee, libelle a la couleur de sa devise.
function D.SkinBalances(panel,k)
    panel:SetSize(452*k,54*k)
    panel:SetTooltip("Votre solde de gemmes bleues et de gemmes jaunes")
    local lastBlue,lastYellow,blueText,yellowText
    local gemmes={{},{}}
    panel.Paint=function(_,w,h)
        local b=B.GetGems()
        local y=B.GetGemsJaunes and B.GetGemsJaunes() or 0
        if b~=lastBlue then lastBlue=b blueText=string.Comma(b) end
        if y~=lastYellow then lastYellow=y yellowText=string.Comma(y) end
        for i=1,2 do
            local x=(i-1)*232*k
            if not D.Nine("case",x,0,220*k,h,0.2*k) then
                surface.SetDrawColor(17,12,12,235) surface.DrawRect(x,0,220*k,h)
            end
            D.Gemme(gemmes[i],i==1 and "bleu" or "jaune",x+8*k,9*k,36*k)
            draw.SimpleText(i==1 and "BLEUES" or "JAUNES","ArkShopSmall",x+50*k,3*k,i==1 and gemBleu or gold,0,0)
            draw.SimpleText(i==1 and blueText or yellowText,"ArkShopText",x+50*k,25*k,white,0,0)
        end
    end
end
local function fonts(k)
    if fontScale==k then return end
    fontScale=k
    for key,size in pairs({Display=64,Title=42,Text=25,Small=19,Price=23}) do
        surface.CreateFont("ArkShop"..key,{font="JANSINA",size=math.max(12,math.Round(size*k)),weight=400,extended=true,antialias=true})
    end
end
-- L'echelle de la toile (1920x1080 centree) ; cree les polices a cette echelle.
function D.Polices()
    local k=math.min(ScrW()/1920,ScrH()/1080)
    fonts(k)
    return k
end
-- Coupe un texte a une largeur, avec des points de suspension. A appeler quand
-- le texte change, jamais dans un Paint. Trois points et non « … » : JANSINA
-- n'a pas ce caractere, il s'afficherait en carre vide.
function D.Couper(txt,font,maxW)
    txt=tostring(txt or "")
    surface.SetFont(font)
    if surface.GetTextSize(txt)<=maxW then return txt end
    local n=#txt
    while n>1 do
        n=n-1
        -- pas de coupe au milieu d'un caractere accentue
        while n>1 and bit.band(string.byte(txt,n+1) or 0,0xC0)==0x80 do n=n-1 end
        local court=string.sub(txt,1,n).."..."
        if surface.GetTextSize(court)<=maxW then return court end
    end
    return "..."
end
-- Couleur de travail pour les fondus : mutee puis consommee aussitot par
-- draw/surface, jamais gardee. Aucune Color() creee dans un Paint.
local scratch=Color(0,0,0)
local function A(col,a)
    scratch.r,scratch.g,scratch.b,scratch.a=col.r,col.g,col.b,math.Clamp(a,0,255)
    return scratch
end
D.Alpha=A
-- La roue conserve son état, ses nonces et ses callbacks d'origine.
-- ligne, ligneCol : la phrase sous la roue (cible, gemmes, ce qui sera perdu),
-- composee par l'ecran quand ses sources changent. Sans elle, le prix dans les
-- deux devises, comme avant. current : texte du bas, pour les anciens appelants.
function D.RerollPaint(pnl,theme,reel,offset,step,size,icon,price,current,ligne,ligneCol)
    local k=math.min(ScrW()/1920,ScrH()/1080)
    fonts(k)
    D.Image("bg_"..theme,0,0,pnl:GetWide(),pnl:GetTall())
    D.Image("band_"..theme,157.5*k,419*k,1587*k,(theme=="pupille" and 414.5 or 361)*k)
    local sx,sy=pnl:LocalToScreen(263*k,537*k)
    render.SetScissorRect(sx,sy,sx+1375*k,sy+168*k,true)
    local first=math.max(1,math.floor((offset-700*k)/step))
    for i=first,math.min(#reel,first+12) do
        local x=960*k-offset+(i-1)*step-size/2
        if x+size>263*k and x<1638*k then
            local mat=icon(reel[i])
            surface.SetDrawColor(white)
            if mat and mat==mats.case_none then
                -- « none perdu » porte deja son cadre : pas de case autour.
                surface.SetMaterial(mat) surface.DrawTexturedRect(x,537*k,size,168*k)
            else
                D.Image("case",x,537*k,size,168*k)
                surface.SetMaterial(mat) surface.SetDrawColor(white)
                surface.DrawTexturedRect(x+8*k,545*k,size-16*k,152*k)
            end
        end
    end
    render.SetScissorRect(0,0,0,0,false)
    surface.SetDrawColor(gold) surface.DrawOutlinedRect((960-81.5)*k,537*k,163*k,168*k,2)
    if ligne then
        draw.SimpleText(ligne,"ArkShopText",960*k,750*k,ligneCol or white,1,1)
    else
        draw.SimpleText(ARK_GEMS and ARK_GEMS.Libelle(price) or (tostring(price).." gemmes"),"ArkShopText",960*k,750*k,white,1,1)
    end
    if current then draw.SimpleText(current,"ArkShopSmall",960*k,950*k,white,1,1) end
end
-- GRILLE DES ROUES (unites 1920x1080, multipliees par k sur la toile centree).
-- Sous la bande : deux liens (Mes KG a gauche, Taux de drop a droite), puis la
-- cible a gauche, LANCER au centre et le paiement a droite, alignes sur les
-- bords du cadre de la bande (197 et 1705) ; dessous, les actions secondaires.
D.GEO={
    lien={y=800,h=42},
    gauche={x=197,y=866,w=580,h=106},
    droite={x=1125,y=866,w=580,h=106},
    lancer={x=848.5,y=899,w=223,h=74},
    bas={y=994,h=52,w=223,gap=20},
    -- Fond des pupilles : cristaux en bas a gauche (jusqu'a x=205) et masques
    -- en bas a droite (des x=1690), peints dans l'image. Les deux blocs se
    -- resserrent pour ne pas les recouvrir.
    gaucheP={x=250,y=866,w=530,h=106},
    droiteP={x=1140,y=866,w=530,h=106},
}
-- Lien discret : texte puis pastille « i » (Taux de drop, Mes KG). La
-- pastille suit le texte, mesure une fois par libelle, jamais par image.
function D.Lien(parent,x,y,w,h,label,onClick)
    local b=vgui.Create("DButton",parent)
    b:SetText("") b:SetPos(x,y) b:SetSize(w,h)
    local vu,ix
    b.Paint=function(self,bw,bh)
        self.arkHover=Lerp(math.min(1,FrameTime()*14),self.arkHover or 0,self:IsHovered() and 1 or 0)
        local txt=isfunction(label) and label() or label
        if txt~=vu then
            vu=txt
            surface.SetFont("ArkShopSmall")
            ix=math.min(bw-bh,surface.GetTextSize(txt)+bh*0.5)
        end
        draw.SimpleText(txt,"ArkShopSmall",0,bh/2,self:IsHovered() and gold or white,0,1)
        D.Image("info",ix,0,bh,bh,200+55*self.arkHover)
    end
    b.OnCursorEntered=function() soundUI("hover") end
    b.DoClick=function() soundUI("tab") onClick() end
    return b
end
-- Bouton pinceau a sa proportion. style : "lancer" (rouge, texte blanc :
-- action principale ou perte definitive), "achat" (jaune, encre), "second"
-- (contour rouge, texte blanc). o.actif() : grise a 110 et refuse le clic.
-- label : texte, ou fonction qui rend un texte deja compose (jamais construit
-- dans le Paint).
function D.Bouton(parent,x,y,w,h,label,style,onClick,o)
    o=o or {}
    local suffixe=o.theme=="pupille" and "p" or "k"
    local img=style=="achat" and "btn_credits" or style=="lancer" and "btn_lancer_"..suffixe or "btn_auto_"..suffixe
    local font=style=="second" and "ArkShopSmall" or "ArkShopText"
    local b=vgui.Create("DButton",parent)
    b:SetPos(x,y) b:SetSize(w,h) b:SetText("")
    b.Paint=function(self,bw,bh)
        local ok=not o.actif or o.actif()
        if not mats[img] then
            -- Sans les images (ecran de repli) : un cadre a la couleur du style,
            -- pour que le bouton se voie.
            surface.SetDrawColor(A(style=="achat" and gold or rouge,ok and 255 or 110))
            surface.DrawOutlinedRect(0,0,bw,bh,2)
        elseif ok then D.HoverImage(self,img,bw,bh) else D.Image(img,0,0,bw,bh,110) end
        local txt=label
        if isfunction(label) then txt=label() or "" end
        draw.SimpleText(txt,font,bw/2,bh/2,style=="achat" and ink or (ok and white or terne),1,1)
    end
    b.OnCursorEntered=function() if not o.actif or o.actif() then soundUI("hover") end end
    b.DoClick=function()
        if o.actif and not o.actif() then soundUI("error") return end
        soundUI("tab")
        onClick()
    end
    return b
end
-- CASE DE CHOIX : cadre pinceau rouge (slot_cadeau), jaune une fois choisie
-- (slot_code). o.choisi() ; o.dispo() (grisee et refusee sinon) ; o.verrou()
-- (pendant un tirage : rien ne bouge) ; o.onClick() ;
-- o.contenu(case,w,h,choisi,dispo,t) avec t = fondu d'entree (0..1) ;
-- o.delai : apparition decalee, en secondes.
function D.Choix(parent,x,y,w,h,o)
    local b=vgui.Create("DButton",parent)
    b:SetPos(x,y) b:SetSize(w,h) b:SetText("")
    local ne=RealTime()+(o.delai or 0)
    local function libre() return (not o.dispo or o.dispo()) and not (o.verrou and o.verrou()) end
    b.Paint=function(self,bw,bh)
        local t=easeOut((RealTime()-ne)/0.22)
        if t<=0 then return end
        local sel=o.choisi and o.choisi() or false
        local ok=not o.dispo or o.dispo()
        local fige=o.verrou and o.verrou()
        self.arkHover=Lerp(math.min(1,FrameTime()*14),self.arkHover or 0,(ok and not fige and self:IsHovered()) and 1 or 0)
        local a=not ok and 90 or sel and 255 or fige and 130 or 170+85*self.arkHover
        if not D.Nine(sel and "slot_code" or "slot_cadeau",0,0,bw,bh,bh/58,a*t) then
            surface.SetDrawColor(A(sel and gold or rouge,a*t))
            surface.DrawOutlinedRect(0,0,bw,bh,2)
        end
        if o.contenu then o.contenu(self,bw,bh,sel,ok,t) end
    end
    b.OnCursorEntered=function() if libre() then soundUI("hover") end end
    b.DoClick=function()
        if not libre() then soundUI("error") return end
        soundUI("tab")
        if o.onClick then o.onClick() end
    end
    return b
end
-- RANGEE DE CHOIX sous un titre (personnage cible, palette, devise). Les cases
-- se partagent la largeur, apparaissent decalees de 60 ms et se reconstruisent
-- quand o.version() change (liste recue du serveur). o.items() : la liste ;
-- o.choisi(it), o.dispo(it), o.onClick(it), o.verrou() ;
-- o.contenu(it,case,w,h,choisi,dispo,t) ; o.note() : texte a droite du titre,
-- deja compose ; o.largeurMax : une case seule ne s'etale pas sur toute la
-- rangee.
function D.Rangee(parent,x,y,w,h,titre,o)
    local k=D.Polices()
    local r=vgui.Create("EditablePanel",parent)
    r:SetPos(x,y) r:SetSize(w,h)
    local th,gap=26*k,6*k
    r.Paint=function(_,rw)
        draw.SimpleText(titre,"ArkShopSmall",0,th/2,gold,0,1)
        local note=o.note and o.note()
        if note then draw.SimpleText(note,"ArkShopSmall",rw,th/2,terne,2,1) end
    end
    local cases={}
    local function Construire()
        for _,c in ipairs(cases) do if IsValid(c) then c:Remove() end end
        cases={}
        local items=o.items() or {}
        local n=math.max(1,#items)
        local ecart=10*k
        local cw=math.min((w-(n-1)*ecart)/n,o.largeurMax or w)
        for i,it in ipairs(items) do
            cases[i]=D.Choix(r,(i-1)*(cw+ecart),th+gap,cw,h-th-gap,{
                delai=(i-1)*0.06,
                choisi=function() return o.choisi(it) end,
                dispo=o.dispo and function() return o.dispo(it) end,
                verrou=o.verrou,
                onClick=function() o.onClick(it) end,
                contenu=function(c,cw2,ch,sel,ok,t) o.contenu(it,c,cw2,ch,sel,ok,t) end,
            })
        end
    end
    r.Think=function(self)
        local v=o.version and o.version() or 0
        if v~=self.arkV then self.arkV=v Construire() end
    end
    r.Reconstruire=function() r.arkV=nil end
    return r
end
-- LE CHOIX DES GEMMES, a l'ecran et avant LANCER : une case par devise avec son
-- prix, grisee si le solde ne suffit pas. Le dernier choix est garde dans un
-- cookie (confort de ce joueur, rien d'autre) ; le serveur relit la devise et
-- recalcule le prix de son cote : ce choix n'est qu'une demande.
-- Rien n'est choisi a la place du joueur : sans clic, aucune devise, et
-- l'ecran refuse de lancer. Le dernier choix garde ne vaut que tant qu'il est
-- payable : sinon rien n'est choisi, jamais de bascule vers l'autre devise.
-- Un clic fait ici reste le sien, meme quand un tirage entame le solde (la
-- case le dit, grisee).
-- o.prix() : prix de base (en bleues) ; o.verrou() : vrai pendant un tirage.
-- sel.Devise() : "bleu", "jaune", ou nil tant que rien n'est choisi.
local DEVISES={"bleu","jaune"}
function D.SelecteurDevise(parent,x,y,w,h,o)
    local ply=LocalPlayer()
    local clic   -- devise cliquee sur cet ecran, nil sans clic
    local memo   -- dernier choix garde : nil pas encore lu, false aucun
    local function Devise()
        if clic then return clic end
        if memo==nil then
            local lu,m=pcall(cookie.GetString,"ark_bq_devise","")
            memo=lu and ARK_GEMS.DeviseValide(m) or false
        end
        if memo and ARK_GEMS.PeutPayer(ply,o.prix(),memo) then return memo end
        return nil
    end
    local textes={bleu={},jaune={}}
    local r=D.Rangee(parent,x,y,w,h,"PAIEMENT",{
        note=function() if not Devise() then return "à choisir" end end,
        items=function() return DEVISES end,
        choisi=function(d) return d==Devise() end,
        dispo=function(d) return ARK_GEMS.PeutPayer(ply,o.prix(),d) end,
        verrou=o.verrou,
        onClick=function(d) clic=d pcall(cookie.Set,"ark_bq_devise",d) end,
        contenu=function(d,c,cw,ch,sel,ok,t)
            -- Textes refaits seulement quand le prix ou le solde bouge.
            local prix=ARK_GEMS.Prix(o.prix(),d)
            local solde=ARK_GEMS.Solde(ply,d)
            local T=textes[d]
            if T.prix~=prix or T.solde~=solde then
                T.prix,T.solde=prix,solde
                T.txt=string.Comma(prix).." "..(d=="jaune" and "jaunes" or "bleues")
                T.manque=solde<prix and ("il en manque "..string.Comma(prix-solde)) or nil
            end
            c.arkGem=c.arkGem or {}
            local s=ch*0.62
            D.Gemme(c.arkGem,d,ch*0.3,(ch-s)/2,s,255*t*(ok and 1 or 0.45))
            local tx=ch*0.3+s+(cw-ch*0.3-s)/2
            if T.manque then
                draw.SimpleText(T.txt,"ArkShopText",tx,ch*0.36,A(terne,120*t),1,1)
                draw.SimpleText(T.manque,"ArkShopSmall",tx,ch*0.72,A(rouge,255*t),1,1)
            else
                draw.SimpleText(T.txt,"ArkShopText",tx,ch/2,A(white,(sel and 255 or 200)*t),1,1)
            end
        end,
    })
    r.Devise=Devise
    return r
end
-- FENETRE AU THEME : voile, cadre confirm.png en neuf tranches, titre JANSINA,
-- croix. Tout ce qui s'ouvre par-dessus la boutique et ses rerolls passe par
-- ici, a la place d'UI.Dialog, de Derma_Query ou d'un DFrame RNDX.
-- o.w, o.h : taille en unites 1920 ; o.titre ; o.dessin(w,h) : texte fixe de
-- la carte ; o.fermable (defaut vrai : croix et clic sur le voile) ;
-- o.onAnnuler() : appele si la fenetre se ferme sans carte.Valider().
-- Le contenu se pose sur la carte, en unites deja multipliees par k.
function D.Popup(parent,o)
    local k=D.Polices()
    local pw,ph=parent:GetWide(),parent:GetTall()
    local overlay=vgui.Create("DPanel",parent)
    overlay:SetPos(0,0) overlay:SetSize(pw,ph)
    local cw,ch=o.w*k,o.h*k
    local card=vgui.Create("EditablePanel",overlay)
    card:SetSize(cw,ch) card:SetPos((pw-cw)/2,(ph-ch)/2) card:SetAlpha(0)
    local ne,fini=RealTime(),false
    local function Sortir(valide)
        if fini then return end
        fini=true
        if IsValid(overlay) then overlay:Remove() end
        if not valide and o.onAnnuler then o.onAnnuler() end
    end
    card.Fermer=function() Sortir(false) end
    card.Valider=function() Sortir(true) end
    -- Fermee par son parent (retour, fin de la boutique) : c'est une annulation.
    overlay.OnRemove=function() if not fini then fini=true if o.onAnnuler then o.onAnnuler() end end end
    overlay.Paint=function(_,w,h)
        surface.SetDrawColor(0,0,0,185*easeOut((RealTime()-ne)/0.2))
        surface.DrawRect(0,0,w,h)
    end
    -- Entree : fondu et glissement de 10 px (a l'echelle) en OutCubic.
    overlay.Think=function(self)
        if card.arkPose then return end
        local t=easeOut((RealTime()-ne)/0.2)
        card:SetAlpha(255*t)
        card:SetPos((self:GetWide()-cw)/2,(self:GetTall()-ch)/2+(1-t)*10*k)
        if t>=1 then card.arkPose=true end
    end
    overlay.PerformLayout=function(self)
        if card.arkPose then card:SetPos((self:GetWide()-cw)/2,(self:GetTall()-ch)/2) end
    end
    overlay.OnMousePressed=function(_,code) if code==MOUSE_LEFT and o.fermable~=false then Sortir(false) end end
    card.OnMousePressed=function() end
    card.Paint=function(_,w,h)
        if not D.Nine("confirm",0,0,w,h,0.5*k) then
            surface.SetDrawColor(24,18,19,250) surface.DrawRect(0,0,w,h)
            surface.SetDrawColor(rouge) surface.DrawOutlinedRect(0,0,w,h,2)
        end
        if o.titre then draw.SimpleText(o.titre,"ArkShopTitle",w/2,52*k,white,1,1) end
        if o.dessin then o.dessin(w,h) end
    end
    if o.fermable~=false then
        local close=vgui.Create("DButton",card)
        close:SetText("") close:SetSize(32*k,32*k) close:SetPos(cw-60*k,28*k)
        close.Paint=function(self,w,h)
            if mats.exit then D.HoverImage(self,"exit",w,h) else draw.SimpleText("X","ArkShopText",w/2,h/2,white,1,1) end
        end
        close.OnCursorEntered=function() soundUI("hover") end
        close.DoClick=function() soundUI("tab") Sortir(false) end
    end
    soundUI("popup")
    return card,overlay
end
function D.SkinReroll(pnl,theme,launch,back,gems,plus,rolling,etat)
    if not D.Ready() then return end
    D.ChargerReste()
    local k=math.min(ScrW()/1920,ScrH()/1080)
    fonts(k)
    pnl:SetSize(1920*k,1080*k) pnl:Center() pnl:SetAlpha(255)
    local L=D.GEO.lancer
    launch:SetPos(L.x*k,L.y*k) launch:SetSize(L.w*k,L.h*k)
    local img="btn_lancer_"..(theme=="pupille" and "p" or "k")
    launch.Paint=function(self,w,h)
        local roule=rolling()
        -- etat() : faux quand le tirage ne peut pas partir (gemmes, cible) ;
        -- la raison est ecrite sous la roue.
        if roule or not etat or etat() then
            D.HoverImage(self,img,w,h)
            draw.SimpleText(roule and "PASSER" or "LANCER","ArkShopText",w/2,h/2,white,1,1)
        else
            D.Image(img,0,0,w,h,110)
            draw.SimpleText("LANCER","ArkShopText",w/2,h/2,terne,1,1)
        end
    end
    back:SetPos(1624*k,184*k) back:SetSize(110*k,32*k)
    back.Paint=function(self,w,h) D.HoverImage(self,"retour",w,h) end
    gems:SetPos(91*k,52*k)
    D.SkinBalances(gems,k)
    -- Meme bouton, meme taille et meme police que sur l'accueil.
    plus:SetPos(91*k,114*k) plus:SetSize(240*k,41*k)
    plus.Paint=function(self,w,h)
        D.HoverImage(self,"btn_credits",w,h)
        draw.SimpleText("Acheter des gemmes","ArkShopText",w/2,h/2,ink,1,1)
    end
    local exit=vgui.Create("DButton",pnl) exit:SetText("") exit:SetPos(1855*k,37*k) exit:SetSize(28*k,28*k)
    exit.Paint=function(_,w,h) D.Image("exit",0,0,w,h) end
    exit.DoClick=function() if IsValid(B.Frame) then B.Frame:Close() else pnl:Remove() end end
    if theme=="kekkei" then
        D.Lien(pnl,1510*k,D.GEO.lien.y*k,195*k,D.GEO.lien.h*k,"Taux de drop",function() D.OpenDropRates(pnl) end)
    end
end
function D.OpenDropRates(pnl)
    if IsValid(pnl.arkDropPopup) then pnl.arkDropPopup:Remove() return end
    local k=D.Polices()
    local lines,total={},0
    for name,data in pairs(ARK_REROLL.Config.Rates or {}) do
        local rate=tonumber(data.rate) or 0
        lines[#lines+1]={name=name,rate=rate,text=string.format("%.4f %%",rate)};total=total+rate
    end
    table.sort(lines,function(a,b) return a.rate>b.rate end)
    local remaining="Sans gain · "..string.format("%.4f %%",math.max(0,100-total))
    -- Bonus des rerolls en cours (textes composes par cl_reroll_kg.lua a la
    -- reception de l'etat du serveur) : les taux ci-dessous sont ceux de base,
    -- la fenetre le dit et donne la chance avec le bonus, rarete par rarete.
    local suivi=ARK_REROLL and ARK_REROLL.SuiviEtat or nil
    if suivi and os.time()>=(suivi.fin or 0) then suivi=nil end
    -- La taille est posee avant tout layout : la carte est centree des sa
    -- creation, son origine n'est jamais negative.
    local card,overlay=D.Popup(pnl,{w=860,h=820,titre="TAUX DE DROP",dessin=function(w,h)
        draw.SimpleText(suivi and suivi.txtTauxTitre or "Kekkei Genkai · probabilités par tirage","ArkShopSmall",w/2,102*k,gold,1,1)
        if suivi then
            draw.SimpleText(suivi.txtTaux1,"ArkShopSmall",w/2,672*k,gold,1,1)
            draw.SimpleText(suivi.txtTaux2,"ArkShopSmall",w/2,698*k,terne,1,1)
            draw.SimpleText(suivi.txtTaux3,"ArkShopSmall",w/2,724*k,white,1,1)
        end
        draw.SimpleText(#lines>0 and remaining or "Chargement des taux...","ArkShopText",w/2,h-60*k,white,1,1)
    end})
    pnl.arkDropPopup=overlay
    local scroll=vgui.Create("DScrollPanel",card);scroll:SetPos(30*k,145*k);scroll:SetSize(800*k,(suivi and 500 or 560)*k)
    local bar=scroll:GetVBar();bar:SetWide(5*k);bar.Paint=function() end;bar.btnUp.Paint=function() end;bar.btnDown.Paint=function() end
    bar.btnGrip.Paint=function(_,w,h) surface.SetDrawColor(gold);surface.DrawRect(0,0,w,h) end
    local grid=vgui.Create("DIconLayout",scroll);grid:Dock(TOP);grid:SetSpaceX(14*k);grid:SetSpaceY(10*k)
    for _,line in ipairs(lines) do
        local row=grid:Add("DPanel");row:SetSize(380*k,58*k)
        row.Paint=function(_,w,h)
            if not D.Nine("case",0,0,w,h,0.2*k) then
                surface.SetDrawColor(21,21,21,255);surface.DrawRect(0,0,w,h)
            end
            if not D.Etiquette(line.name,10*k,h*0.1,h*0.8) then
                draw.SimpleText(line.name,"ArkShopText",14*k,h/2,white,0,1)
            end
            draw.SimpleText(line.text,"ArkShopSmall",w-14*k,h/2,gold,2,1)
        end
    end
end
local function wrap(text,font,width)
    surface.SetFont(font)
    local lines,line={},""
    for word in tostring(text or ""):gmatch("%S+") do
        local nextLine=line=="" and word or line.." "..word
        if line~="" and surface.GetTextSize(nextLine)>width then lines[#lines+1]=line line=word else line=nextLine end
    end
    lines[#lines+1]=line
    return table.concat(lines,"\n")
end
-- Les achats arrivent seuls dans l'inventaire de chaque personnage
-- (sv_boutique_auto.lua) : « Récupérer » ne reste que pour un objet absent.
-- Relu au plus une fois par seconde : l'etat du sac se recopie a chaque lecture.
local dansSac={id=nil,t=0,v=false}
local function DansInventaire(id)
    if dansSac.id==id and CurTime()<dansSac.t then return dansSac.v end
    local vue=ARK_INV and ARK_INV.Etat and ARK_INV.Etat.Vue and ARK_INV.Etat.Vue()
    local v=false
    if vue then
        if vue.main==id then v=true end
        for _,s in pairs(vue.bag or {}) do if s and s.item==id then v=true break end end
        for _,e in pairs(vue.equipment or {}) do if e==id then v=true break end end
    end
    dansSac.id,dansSac.t,dansSac.v=id,CurTime()+1,v
    return v
end

local function button(parent,x,y,w,h,label,fn,image)
    local b=vgui.Create("DButton",parent)
    b:SetPos(x,y) b:SetSize(w,h) b:SetText("") b.amount=0
    b.Paint=function(self,bw,bh)
        self.amount=Lerp(math.min(1,FrameTime()*15),self.amount,self:IsHovered() and 1 or 0)
        if image then D.HoverImage(self,image,bw,bh)
        else
            local active=isfunction(self.arkShopIsActive) and self.arkShopIsActive(self) or false
            if self.amount>0.01 or active then
                D.Image("tab_hl",0,0,bw,bh,active and 255 or 120*self.amount)
            end
        end
        -- Encre sur tout aplat jaune : bouton pinceau, ou onglet actif (tab_hl plein).
        local onYellow=image=="btn_credits" or (not image and isfunction(self.arkShopIsActive) and self.arkShopIsActive(self))
        if label then draw.SimpleText(isfunction(label) and label() or label,"ArkShopText",bw/2,bh/2,onYellow and ink or white,1,1) end
    end
    b.OnCursorEntered=function() soundUI("hover") end
    b.DoClick=function() soundUI("tab") fn() end
    return b
end

function D.Catalog(category)
    if D.catalogRevision~=B.CatalogRevision or not D.catalogCache then
        D.catalogRevision=B.CatalogRevision;D.catalogCache={}
    end
    if D.catalogCache[category] then return D.catalogCache[category] end
    local result={}
    for id,cfg in pairs(ArkItemConfig or {}) do
        local owned=B.Unlocks and B.Unlocks[id]==true
        local kind=cfg.equipable
        local accessory=kind=="animal" or kind=="chapeau" or kind=="sac_a_dos" or kind=="accessoire"
        local katana=ARK_IsKatanaCosmetic and ARK_IsKatanaCosmetic(id)
        local match=category=="owned" and owned or kind==category
            or category=="accessoire" and (kind=="chapeau" or kind=="sac_a_dos" or kind=="accessoire")
        if match and (cfg.boutique or accessory or katana or owned) and (not cfg.webCollection or owned)
            and (not cfg._skinVariant or owned) and (owned or (tonumber(cfg.price) or 0)>0) then
            result[#result+1]={id=id,cfg=cfg}
        end
    end
    table.sort(result,function(a,b) return (a.cfg.name or a.id)<(b.cfg.name or b.id) end)
    D.catalogCache[category]=result
    return result
end

function D.Collection(category)
    local rows=D.Catalog("owned")
    if not category or category=="all" then return rows end
    local filtered={}
    for _,row in ipairs(rows) do
        local kind=row.cfg.equipable
        if kind==category or (category=="accessoire" and (kind=="chapeau" or kind=="sac_a_dos"))
            or (category=="effet" and row.cfg.effetCosmetique) then filtered[#filtered+1]=row end
    end
    return filtered
end

function D.Open(start)
    if ARK_CLIENT_CONTEXT and not ARK_CLIENT_CONTEXT.AllowUI() then return end
    if GetGlobalBool("ArkaiaDB_Maintenance",false) then return end
    if IsValid(B.Frame) then B.Frame:Close() return end
    D.PrechargerReste()
    local f=vgui.Create("EditablePanel")
    B.Frame=f
    f.ArkMenuAction="toggle_boutique"
    f:SetSize(ScrW(),ScrH()) f:MakePopup()
    local k=math.min(ScrW()/1920,ScrH()/1080)
    fonts(k)
    local canvas=vgui.Create("EditablePanel",f)
    canvas:SetSize(1920*k,1080*k) canvas:Center()
    canvas.Paint=function() end
    local content,view,selected
    local revision=B.CatalogRevision
    local category=start=="katana" and "arme" or "all"
    local navigate,buildCatalog
    f.Close=function(self) self:Remove() end
    f.OnRemove=function()
        B.CachedGems=nil
        if B.Frame==f then B.Frame=nil end
        soundUI("close")
    end
    if ARK_MENU and not ARK_MENU:Set(f) then f:Remove() return end
    f.Paint=function(_,w,h)
        surface.SetDrawColor(15,10,12,255);surface.DrawRect(0,0,w,h)
        -- Recadre, jamais etire : en 21:9 ou en 5:4 le fond garde ses proportions.
        D.Couvrir("bg_accueil",0,0,w,h,3840,2160)
    end
    local function at(x) return x*k end
    button(canvas,at(1855),at(37),at(28),at(28),nil,function() f:Close() end,"exit")
    local balance=vgui.Create("DPanel",canvas) balance:SetPos(at(91),at(52))
    D.SkinBalances(balance,k)
    button(canvas,at(91),at(114),at(240),at(41),"Acheter des gemmes",function()
        gui.OpenURL("https://arkaia-community.com/#gemmes")
    end,"btn_credits")
    local cosmeticsDisabled=true -- Suspension temporaire de l'acces au catalogue.
    local tabs={{"Accueil","home"},{"Reroll","reroll"},{"Boutique web","web"},{"Ma collection","owned"}}
    for i,t in ipairs(tabs) do
        local tab=button(canvas,at(620+(i-1)*245),at(61),at(220),at(43),t[1],function() navigate(t[2]) end)
        tab.arkShopIsActive=function() return view==t[2] end
        
    end
    buildCatalog=function()
        if cosmeticsDisabled and view~="owned" then return end
        local previous=selected and selected.id
        if IsValid(content) then content:Remove() end
        content=vgui.Create("EditablePanel",canvas) content:SetPos(at(70),at(170)) content:SetSize(at(1780),at(830))
        content.Paint=function() end
        -- « Effets » : catalyseurs de lame et empreintes de pas (ark_catalyseurs).
        local cats={{"Tout","all"},{"Tenues","vetement"},{"Masques","masque"},{"Katanas","arme"},{"Animaux","animal"},{"Accessoires","accessoire"},{"Effets","effet"}}
        for i,c in ipairs(cats) do
            local tab=button(content,at((i-1)*205),0,at(195),at(42),c[1],function()
                category=c[2] navigate("owned")
            end)
            tab.arkShopIsActive=function() return category==c[2] end

        end
        local scroll=vgui.Create("DScrollPanel",content) scroll:SetPos(0,at(70)) scroll:SetSize(at(1230),at(740))
        local bar=scroll:GetVBar() bar:SetWide(at(6)) bar.btnUp.Paint=function() end bar.btnDown.Paint=function() end
        bar.Paint=function() end bar.btnGrip.Paint=function(_,w,h) surface.SetDrawColor(white) surface.DrawRect(0,0,w,h) end
        local grid=vgui.Create("DIconLayout",scroll) grid:Dock(TOP) grid:SetSpaceX(at(16)) grid:SetSpaceY(at(18))
        local rows=D.Collection(category)
        selected=rows[1]
        for _,row in ipairs(rows) do if row.id==previous then selected=row break end end
        for _,row in ipairs(rows) do
            local tile=grid:Add("DButton") tile:SetSize(at(224),at(248)) tile:SetText("") tile.amount=0
            tile:SetTooltip(row.cfg.name or row.id)
            local title=wrap(row.cfg.name or row.id,"ArkShopSmall",at(202))
            tile.Paint=function(self,w,h)
                self.amount=Lerp(math.min(1,FrameTime()*15),self.amount,self:IsHovered() and 1 or 0)
                surface.SetDrawColor(20,65,100,160) surface.DrawRect(0,0,w,h)
                D.Image("case",0,0,w,h)
                if ARK_INV and ARK_INV.DessinerVignette then ARK_INV.DessinerVignette(row.cfg,row.id,at(8),at(8)-at(3)*self.amount,w-at(16),h-at(78)) end
                if selected==row then surface.SetDrawColor(gold) surface.DrawOutlinedRect(0,0,w,h,2) end
                draw.DrawText(title,"ArkShopSmall",w/2,h-at(66),white,1)
                draw.SimpleText(B.Unlocks[row.id] and "Possédé" or tostring(row.cfg.price).." gemmes","ArkShopSmall",w/2,h-at(16),white,1,1)
            end
            tile.DoClick=function() selected=row soundUI("tab") end
            tile.OnCursorEntered=function() soundUI("hover") end
        end
        local detail=vgui.Create("DPanel",content) detail:SetPos(at(1280),at(80)) detail:SetSize(at(490),at(610))
        local preview=vgui.Create("DModelPanel",detail)
        preview:SetPos(0,0);preview:SetSize(at(490),at(420));preview:SetFOV(35)
        preview:SetMouseInputEnabled(false)
        -- Catalyseurs et empreintes n'ont pas de modèle : l'effet est joué en direct (ark_catalyseurs).
        local apercuEffet=vgui.GetControlTable("ArkCatalyseurApercu") and vgui.Create("ArkCatalyseurApercu",detail) or nil
        if IsValid(apercuEffet) then apercuEffet:SetPos(0,0) apercuEffet:SetSize(at(490),at(420)) apercuEffet:SetVisible(false) end
        local previewID,previewTitle,previewSkin,previewStatus,nextFrameAt,attempts
        preview.LayoutEntity=function(_,ent)
            if not IsValid(ent) then return end
            ent:FrameAdvance(FrameTime())
        end
        detail.Think=function()
            if not selected then preview:SetVisible(false) if IsValid(apercuEffet) then apercuEffet:SetVisible(false) end return end
            if previewID~=selected.id then
                previewID=selected.id
                previewTitle=wrap(selected.cfg.name or selected.id,"ArkShopTitle",at(470))
                previewSkin="Variante achetée · Skin "..tostring((tonumber(selected.cfg.skin) or 0)+1)
                previewStatus="Chargement de l’aperçu…"
                attempts=0;nextFrameAt=CurTime()+0.1
                local mdl=selected.cfg.model
                preview:SetVisible(false)
                local effet=selected.cfg.effetCosmetique
                if IsValid(apercuEffet) then apercuEffet:SetVisible(effet~=nil) end
                if effet then
                    previewSkin=effet=="lame" and "Catalyseur de lame" or (effet=="aura" and "Aura de recharge de chakra" or "Empreintes de pas")
                    if IsValid(apercuEffet) then apercuEffet:SetEffet(selected.id) previewStatus=nil
                    else previewStatus="Aperçu indisponible." end
                    nextFrameAt=nil
                    return
                end
                -- file.Exists et non util.IsValidModel : cote client, il repond faux pour un modele que le serveur n'a pas precache
                if not mdl or mdl=="" or not file.Exists(mdl,"GAME") then
                    previewStatus="Modèle indisponible.\nVérifiez vos contenus Workshop."
                    nextFrameAt=nil
                else
                    preview:SetModel(mdl)
                end
            end
            if not nextFrameAt or CurTime()<nextFrameAt then return end
            attempts=attempts+1
            local ent=preview:GetEntity()
            if IsValid(ent) then
                ent:SetSkin(tonumber(selected.cfg.skin) or 0)
                ent:SetAngles(Angle(0,0,0));ent:SetPos(Vector(0,0,0))
                if ent.SetIK then ent:SetIK(false) end
                local seq=ent:LookupSequence("idle")
                if not seq or seq<0 then seq=ent:LookupSequence("idle_all_01") end
                if seq and seq>=0 then ent:ResetSequence(seq) end
                ent:SetupBones()
                local mn,mx=ent:GetRenderBounds()
                local radius=(mx-mn):Length()/2
                if radius>0 then
                    local center=(mn+mx)/2
                    local distance=radius/math.sin(math.rad(35/2))*1.15
                    preview:SetLookAt(center)
                    preview:SetCamPos(center+Vector(1,0.35,0.12):GetNormalized()*distance)
                    preview:SetVisible(true);previewStatus=nil;nextFrameAt=nil
                    return
                end
            end
            nextFrameAt=attempts<10 and CurTime()+0.2 or nil
            if not nextFrameAt then previewStatus="Aperçu indisponible.\nRouvrez la collection pour réessayer." end
        end
        detail.Paint=function(_,w,h)
            if not selected then draw.DrawText("Aucun article disponible.","ArkShopText",w/2,at(120),white,1) return end
            if previewStatus then draw.DrawText(previewStatus,"ArkShopSmall",w/2,at(170),white,1) end
            draw.DrawText(previewTitle or "","ArkShopTitle",w/2,at(435),white,1)
            draw.SimpleText(previewSkin or "","ArkShopSmall",w/2,at(545),gold,1,1)
        end
        button(content,at(1310),at(730),at(430),at(64),function()
            if not selected then return "Indisponible" end
            if B.Unlocks[selected.id] then
                if ARK_IsKatanaCosmetic(selected.id) then return LocalPlayer():GetNWString("Ark_KatanaSkinID","")==selected.id and "Déséquiper" or "Équiper" end
                if DansInventaire(selected.id) then return "Dans l'inventaire" end
                return "Récupérer"
            end
            if selected.cfg.equipable ~= "animal" then return "Voir sur la boutique web" end
            return "Acheter · "..tostring(selected.cfg.price).." gemmes"
        end,function()
            if not selected or CurTime()<(f.nextBuy or 0) then return end
            local id,cfg=selected.id,selected.cfg
            if not B.Unlocks[id] and cfg.equipable ~= "animal" then gui.OpenURL("https://arkaia-community.com/") return end
            local function send(name,withID,devise)
                if not IsValid(f) then return end
                f.nextBuy=CurTime()+5
                net.Start(name) if withID then net.WriteString(id) end
                -- Un achat porte la devise choisie par le joueur.
                if devise then ARK_GEMS.EcrireDevise(devise) end
                net.SendToServer()
            end
            if B.Unlocks[id] then
                if ARK_IsKatanaCosmetic(id) then
                    local remove=LocalPlayer():GetNWString("Ark_KatanaSkinID","")==id
                    send(remove and "ARK_Katana_UnequipSkin" or "ARK_Katana_EquipSkin",not remove)
                elseif not DansInventaire(id) then send("ArkBoutique_ClaimItem",true) end
            else
                ARK_GEMS.Demander{titre="Confirmer l'achat",texte=cfg.name or id,prix=tonumber(cfg.price) or 0,
                    onChoix=function(devise) send("ArkBoutique_BuyClothing",true,devise) end}
            end
        end,"btn_credits")
    end
    navigate=function(nextView)
        if nextView=="promo" then gui.OpenURL("https://arkaia-community.com/#gemmes") return end
        if nextView=="web" or nextView=="cosmetics" then gui.OpenURL("https://arkaia-community.com/#catalogue") return end
        if IsValid(content) then content:Remove() end
        view=nextView
        if view=="cosmetics" or view=="owned" then buildCatalog() return end
        content=vgui.Create("EditablePanel",canvas) content:SetPos(0,at(155)) content:SetSize(at(1920),at(900)) content.Paint=function() end
        if view=="home" then
            -- UNE grille pour les quatre cartes : memes bords (84 et 1854), meme
            -- gouttiere, deux rangs de meme hauteur. Les anciens rectangles venaient
            -- de la maquette a quatre images : colonne de droite decalee (1162 puis
            -- 925), bords droits differents (1854 / 1844), rangs qui se touchaient
            -- (166+434 = 600 contre 597). Les bords pinceau des images le cachaient ;
            -- peintes a plat, les deux cartes texte le montraient.
            -- L'illustration garde sa proportion (son cadre est dans le PNG), la
            -- carte texte prend le reste du rang. Aucune promotion inventee : le
            -- texte de card_promo n'est pas repris, seulement son cadre et son fond.
            local X0,X1,Y0,Y1,G=84,1854,166,1034,10
            local rowH=(Y1-Y0-G)/2
            local rangs={
                {"card_reroll",2145/867,"reroll","promo","Gemmes et VIP","Les offres sont disponibles sur notre boutique web.","Ouvrir le site","gem"},
                {"card_cosmetique",1691/839,"cosmetics","owned","Ma collection","Vos achats arrivent seuls dans vos cosmétiques.","Voir mes achats"},
            }
            for r,g in ipairs(rangs) do
                local y=Y0+(r-1)*(rowH+G)
                local aw=math.floor(rowH*g[2]+0.5)
                button(content,at(X0),at(y-155),at(aw),at(rowH),nil,function() navigate(g[3]) end,g[1])
                local tx=X0+aw+G
                local card=button(content,at(tx),at(y-155),at(X1-tx),at(rowH),nil,function() navigate(g[4]) end)
                local title,subtitle,action,icon=g[5],g[6],g[7],g[8]
                local bw,bh,m=at(240),at(240*81/385),at(44)
                card.Paint=function(self,w,h)
                    -- Meme retrait au repos et meme survol que les illustrations
                    -- (D.HoverImage) : les quatre cadres restent alignes.
                    self.arkHover=Lerp(math.min(1,FrameTime()*14),self.arkHover or 0,self:IsHovered() and 1 or 0)
                    local i=math.min(w,h)*0.025*(1-self.arkHover)
                    local cw,ch=w-2*i,h-2*i
                    D.Nine("card_promo",i,i,cw,ch,at(0.5),225+30*self.arkHover)
                    if icon then D.Image(icon,i+cw-at(235),i+ch/2-at(95),at(210),at(210)) end
                    draw.SimpleText(title,"ArkShopDisplay",i+m,i+at(70),white,0,0)
                    draw.SimpleText(subtitle,"ArkShopSmall",i+m,i+at(175),white,0,0)
                    local by=i+ch-bh-at(60)
                    D.Image("btn_credits",i+m,by,bw,bh)
                    draw.SimpleText(action,"ArkShopText",i+m+bw/2,by+bh/2,ink,1,1)
                end
            end
        elseif view=="reroll" then
            for _,n in ipairs({"sel_kekkei","sel_pupille"}) do if not mats[n] then D.Material(n) end end
            for i,t in ipairs({{"kekkei",ARK_REROLL},{"pupille",ARK_REROLL_PUPILS}}) do
                button(content,at(i==1 and 278 or 956),at(100),at(613),at(690),nil,function()
                    if t[2] and t[2].OpenUI then t[2].OpenUI(f) end
                end,"sel_"..t[1])
            end
        else
            content.Paint=function(_,w) draw.SimpleText("Les coffres ne sont pas encore disponibles.","ArkShopTitle",w/2,at(350),white,1,1) end
        end
    end
    f.Think=function()
        if revision~=B.CatalogRevision then
            revision=B.CatalogRevision
            if view=="cosmetics" or view=="owned" then buildCatalog() end
        end
        if ARK_INV and ARK_INV.ChargerVignette and (view=="cosmetics" or view=="owned") then ARK_INV.ChargerVignette() end
        if f:GetWide()~=ScrW() or f:GetTall()~=ScrH() then f:Close() D.Open(start) end
    end
    navigate(start=="katana" and "owned" or "home")
    net.Start("ArkShop_RequestBoutiqueSync") net.SendToServer()
    soundUI("open")
end

concommand.Add("ark_boutique",function() if D.Ready() then D.Open() else RunConsoleCommand("ark_boutique_open") end end)

