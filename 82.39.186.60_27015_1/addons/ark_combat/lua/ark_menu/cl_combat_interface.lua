-- oink.industries
-- lua source: addons/ark_combat/lua/ark_menu/cl_combat_interface.lua
-- Interface combat : geometrie de la livraison, donnees du serveur existant.
if SERVER then return end
local C, D, S = ARK_COMBAT, ARK_COMBAT.MenuData, ARK_COMBAT.SlotEdits
if C.Interface and C.Interface.Close then C.Interface.Close(true) end
local U = {page="jutsu", scroll=0, learnedOnly=false, rows={}, selected=nil, level=1, nbLignes=0}
C.Interface = U
local design = include("ark_menu/cl_combat_design.lua")
local Describe=include("ark_menu/cl_combat_description.lua")
local frame, detail, search, scale, ox, oy, fontsScale
local materials, queue, queued = {}, {}, {}
local GRID_COLUMNS, GRID_SIZE, GRID_STEP, ROW_HEIGHT = 7, 84, 96, 148
-- Les deux slots medicaux (13, 14), en colonne dans la marge droite libre du
-- fond, sous la barre de defilement des techniques.
local MED = ARK_SLOTS_MEDICAUX
local MED_X, MED_TAILLE, MED_Y = 1165, 56, { 478, 552 }
-- Seconde barre (slots 7-12), coupee par defaut : ark_barre2 (sh_combat_barre2.lua).
-- Coupee, le deck montre toujours la barre 1 et le bouton « Changer de deck » disparait.
local BARRE2 = ARK_BARRE2
local function DeckOffset()
    return (BARRE2.Active() and ((C.ActiveBar or 1)-1) or 0)*6
end
local COL_MED = Color(185, 238, 222, 255)   -- teinte des slots medicaux, alpha pose au dessin
local toucheVue, toucheTexte = {}, {}       -- libelle de touche, refait au changement seulement
local hoverAmounts={}
local function Hover(kind,id) return hoverAmounts[kind..":"..tostring(id or "")] or 0 end
local function HoverRect(x,y,w,h,amount)
    local grow=amount*.08
    return x-w*grow/2,y-h*grow/2-amount*3,w*(1+grow),h*(1+grow)
end
local white, muted, gold, ink = Color(255,255,255), Color(170,170,170), Color(255,195,0), Color(30,27,23)
-- FAVORIS GERES DANS LE MENU MEME (07/12/2026, Slayn : « Rajoute plutôt des plus, etc., des moins directement
-- dans le design »). Teintes reutilisees (alpha pose au dessin) : rien n'est alloue a l'image.
local COL_CREME, COL_PASTILLE, COL_BOUTON = Color(244,238,220,255), Color(30,27,23,235), Color(120,116,106,255)
-- (les ronds et carres du menu sont noirs translucides cernes de blanc : la teinte ne colore que le cerne)
local COL_PLUS_FOND, COL_DANGER = Color(255,255,255,70), Color(230,72,52,255)
local COL_POP_FOND, COL_POP_BORD = Color(18,17,15,248), Color(207,199,178,255)
-- Entete d'une ligne de favoris (relatif a la rangee) : boutons de 26, nom cliquable a gauche.
local FAVB = { y = 18, t = 26, haut = 1000, bas = 1032, suppr = 1072 }
local FAV_NOUVELLE = { x = 930, y = 109, w = 180, h = 31 }
local CHOIX_TITRE, CHOIX_H, CHOIX_W = 24, 24, 214
local TXT_LIGNE_VIDE = "Ligne vide : cliquez sur + pour y ajouter des techniques."
local function FavLimite(cle, defaut)
    local l = ARK_COMBAT.MenuData and ARK_COMBAT.MenuData.FavLimits
    return l and l[cle] or defaut
end
-- Lettres natives : nettes a la resolution du menu, sans texture a telecharger.
local rankColors={E=Color(185,187,178),D=Color(49,186,105),C=Color(25,181,226),B=Color(166,83,221),A=Color(244,185,37),S=Color(229,49,55),SS=Color(195,27,55),SSS=Color(207,35,133),["SSS+"]=Color(230,48,152),X=Color(189,202,212),WL=Color(236,216,168)}
local rankStyles={}
local rankOutline,rankShadow=Color(255,249,230),Color(12,10,15,235)
local outlineOffsets={{-1,-1},{0,-1},{1,-1},{-1,0},{1,0},{-1,1},{0,1},{1,1}}
local function DrawRank(key,x,y)
    local data=U.catalogue and U.catalogue[key]
    local rank=data and string.upper(tostring(data.rank or ""))
    local style=rankStyles[rank]
    if not style then return end -- Ne pas inventer de rang pour une technique sans rang.
    local px,py=ox+x*scale,oy+y*scale
    local edge=math.max(1,math.Round(scale))
    local function Letter(dx,dy,color)
        draw.SimpleText(rank,style.font,px+dx,py+dy,color,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
    end
    Letter(edge*2,edge*3,rankShadow)
    for _,offset in ipairs(outlineOffsets) do Letter(offset[1]*edge,offset[2]*edge,rankOutline) end
    -- Le decalage des faces laisse un reflet en haut et une tranche sombre en bas.
    Letter(0,edge,style.dark)
    Letter(0,-edge*.5,style.light)
    Letter(0,0,style.color)
end
local levelPositions={{171.9,650.6},{193.2,649.1},{214.1,647.8},{235.4,647.1},{256.3,646.2}}
local smoothedImages={ark_jutsu_mainslot=true,ark_jutsu_secondslot=true,ark_jutsu_fav_hover=true,ark_jutsu_fav_unhover=true,ark_jutsu_fondjaune=true}
for _,tab in ipairs(design.tabs) do smoothedImages[tab.mat]=true end
for _,page in pairs(design.pages) do
    for _,category in ipairs(page) do if category.lab then smoothedImages[category.lab]=true end end
end
local function Mat(path,mips,native)
    local flags=native and "" or (mips and "smooth mips" or "smooth")
    local key=path.."|"..flags
    if materials[key] then return materials[key] end
    if not queued[key] then queued[key]=true; queue[#queue+1]={path=path,flags=flags,key=key} end
end
-- Jamais une boucle sur tout l'arbre. Menu ferme : une texture par image, en fond. Menu ouvert : autant qu'en
-- tiennent 3 ms par image (06/12/2026, ouverture directe) : la grille se garnit d'un coup au lieu d'icone en icone.
local BUDGET_TEXTURES=0.003
hook.Add("Think", "ArkCombat_TexturesProgressives", function()
    if #queue == 0 then return end
    local fin=(IsValid(frame) and frame:IsVisible()) and SysTime()+BUDGET_TEXTURES or 0
    repeat
        local entry=table.remove(queue,1)
        materials[entry.key]=Material(entry.path,entry.flags)
    until #queue==0 or SysTime()>=fin
end)
local function Image(name,x,y,w,h,col)
    local mat=Mat("ark_jutsu/"..name..".png",smoothedImages[name])
    if not mat then return end
    if mat:IsError() then
        -- Le menu reste utilisable pendant la mise a jour du Workshop.
        local px,py,pw,ph=ox+x*scale,oy+y*scale,w*scale,h*scale
        if name=="ark_jutsu_background" or name=="ark_jutsu_text" then
            surface.SetDrawColor(name=="ark_jutsu_text" and Color(207,199,178) or Color(12,12,12,245))
            surface.DrawRect(px,py,pw,ph)
        elseif name:find("slot",1,true) or name=="ark_jutsu_jutsumain" then
            surface.SetDrawColor(180,176,160); surface.DrawOutlinedRect(px,py,pw,ph,1)
        elseif name=="ark_jutsu_exit" then
            draw.SimpleText("×","ArkCombatNewTitle",px,py,white)
        elseif name=="ark_jutsu_fondjaune" then
            surface.SetDrawColor(115,85,15); surface.DrawRect(px,py,pw,ph)
        elseif not name:find("scroll",1,true) and not name:find("lvl",1,true) and name~="ark_jutsu_coche" then
            local label=name:gsub("ark_jutsu_unhover_unhover_",""):gsub("ark_jutsu_cate_sub_",""):gsub("ark_jutsu_cate_",""):gsub("ark_jutsu_","")
            if name:find("fav_",1,true) then label="☆" end
            draw.SimpleText(label,"ArkCombatNewSmall",px,py,col or white)
        end
        return
    end
    surface.SetMaterial(mat); surface.SetDrawColor(col or white)
    surface.DrawTexturedRect(ox+x*scale,oy+y*scale,w*scale,h*scale)
end
local function Text(t,font,x,y,col,align)
    draw.SimpleText(t,font,ox+x*scale,oy+y*scale,col or white,align or TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
end
local function Icon(key,x,y,size,col)
    local d=U.catalogue and U.catalogue[key]
    if not d then return end
    local path=d.icon
    if key=="sub_sharingan" and ARK_SharinganSlotIcon then path=ARK_SharinganSlotIcon(LocalPlayer()) or path end
    if not isstring(path) or path=="" then return end
    path=ARK_JutsuIconPath(path)
    -- Les VMT utilisent les resolutions preparees dans les VTF.
    local mat=Mat(path,nil,true)
    if mat and not mat:IsError() then
        surface.SetMaterial(mat); surface.SetDrawColor(col or white)
        surface.DrawTexturedRect(ox+x*scale,oy+y*scale,size*scale,size*scale)
    else Text("…","ArkCombatNewSmall",x+size/2,y+size/2,muted,TEXT_ALIGN_CENTER) end
end
local function Sound(name)
    local p=LocalPlayer()
    local path="ark_jutsu/ark_jutsu_"..name..".wav"
    if sound and sound.Play and IsValid(p) then
        sound.Play(path,p:GetPos(),0,100,name=="hover_button" and 0.10 or 0.28)
    elseif IsValid(p) then p:EmitSound(path,0,100,0.28,CHAN_AUTO) end
end
local function Normal(s)
    s=string.lower(tostring(s or "")):gsub("é","e"):gsub("è","e"):gsub("î","i")
    return s:gsub("[^%w]","")
end
local function Group(d)
    if d.isClassJutsu then
        local class=Normal(d.className)
        return "classe",class=="defenseur" and "cuirasse" or class
    end
    if d.isKG then return "kg",Normal(d.kgName or d.category) end
    if d.isClanJutsu then return "clan",Normal(d.clanName) end
    if d.isBukijutsu then return "art","bukijutsu" end
    if d.isKenjutsu then return "art",d.category=="Kenjutsu Expert" and "kenjutsuka" or "kenjutsu" end
    if d.isTaijutsu then return "art",d.expert and "taijutsuka" or "taijutsu" end
    if d.isSubJutsu then
        local g=Normal(d.category)
        if g=="invocations" then g="invocation" elseif g=="transformations" then g="transformation" end
        return "sub",g
    end
    return "jutsu",Normal(d.nature)
end
-- RECHERCHE DU PERSONNAGE D'EQUILIBRAGE (27/11/2026, demande de Toshi). Il voit TOUTES
-- les techniques : la liste des sub-jutsus ne se parcourt plus a l'oeil. La barre n'existe
-- que pour lui ; un joueur normal garde le menu tel quel (la recherche pour tous a ete
-- retiree le 10/09). Sans accents ni casse, sur le nom affiche et sur la cle (sub_xxx),
-- dans tous les onglets a la fois. La requete se decoupe une fois par frappe, le nom de
-- chaque technique une fois tout court : rien de tout ca ne tourne a l'image.
local SANS_ACCENT={}
for base,lettres in pairs({a="àáâãäåāÀÁÂÃÄÅĀ",c="çÇ",e="èéêëēÈÉÊËĒ",i="ìíîïīÌÍÎÏĪ",n="ñÑ",
    o="òóôõöōøÒÓÔÕÖŌØ",u="ùúûüūÙÚÛÜŪ",y="ýÿÝ",oe="œŒ",ae="æÆ"}) do
    for ch in lettres:gmatch("[\194-\244][\128-\191]*") do SANS_ACCENT[ch]=base end
end
local function Normaliser(s)
    s=tostring(s or ""):gsub("[\195-\197][\128-\191]",SANS_ACCENT)
    return (string.lower(s):gsub("[^%w]+"," "))
end
local requeteVue, requeteMots = false, {}
local textesRecherche = {}   -- cle -> {nom, texte normalise}, refait si le nom change
local function Correspond(key,d,mots)
    local nom=d.name or key
    local c=textesRecherche[key]
    if not c or c.nom~=nom then
        c={nom=nom,texte=" "..Normaliser(nom).." "..Normaliser(key).." "}; textesRecherche[key]=c
    end
    for i=1,#mots do if not string.find(c.texte,mots[i],1,true) then return false end end
    return true
end
-- ark_equilibreur se charge apres ark_combat : lu a l'appel (NWBool Ark_PersoEquilibrage).
local function EquilibrageActif()
    local eq=ARK_EQUILIBRAGE_CL
    return eq and eq.Actif and eq.Actif() and true or false
end
--- La barre ne garde le clavier que le temps de la saisie (CLAUDE.md §26, piege 2).
local function RendreClavier()
    if IsValid(search) and search:HasFocus() then search:KillFocus() end
    if IsValid(frame) then frame:SetKeyboardInputEnabled(false) end
end
local effacer   -- croix d'effacement, posee sur le bout droit de la barre
local function PlacerRecherche()
    if not IsValid(search) or not scale then return end
    -- a droite : « + NOUVELLE LIGNE » (onglet Favoris) ou le bandeau d'ajout et « TERMINÉ »
    local w,h=(U.ajoutLigne and 330 or U.page=="fav" and 480 or 660)*scale,27*scale
    -- la croix a sa propre place au bout de la barre : le champ ne la recouvre pas (un champ qui prend le focus
    -- passe devant ses voisins, et le clic sur la croix tombait sur lui)
    search:SetPos(ox+438*scale,oy+111*scale)
    search:SetSize(w-h,h)
    search:SetFont("ArkCombatNewSmall")
    if IsValid(effacer) then effacer:SetPos(ox+438*scale+w-h,oy+111*scale); effacer:SetSize(h,h) end
end
local COL_RECHERCHE=Color(28,27,25,240)
local PLACEHOLDER="Rechercher une technique…"
-- SAISIE BORNEE (02/12/2026, Slayn : « qu'elle soit securisee »). Le texte ne quitte jamais le client : il ne sert
-- qu'a filtrer la grille, en texte simple (Correspond : string.find(..., 1, true)), jamais comme motif Lua ni dans
-- une commande. 64 octets au plus, sans couper un caractere accentue en deux (collage compris).
local RECHERCHE_MAX=64
local function Borner(v)
    v=tostring(v or "")
    if #v<=RECHERCHE_MAX then return v end
    v=string.sub(v,1,RECHERCHE_MAX)
    while #v>0 and not utf8.len(v) do v=string.sub(v,1,-2) end
    return v
end
--- Vide la recherche (croix, Echap) ; la grille revient a l'onglet courant.
local function EffacerRecherche()
    if IsValid(search) then search:SetText("") end
    if (U.query or "")~="" then U.query=""; U.dirty=true; U.scroll=0 end
end
local function CreerRecherche()
    search=vgui.Create("DTextEntry",frame)
    search:SetPlaceholderText(PLACEHOLDER)
    search:SetUpdateOnType(true)
    search:SetDrawLanguageID(false)
    -- le champ prend le clavier quand on clique dedans (la fenetre, elle, le laisse au jeu)
    search:SetKeyboardInputEnabled(true)
    search:SetText(Borner(U.query))
    search.Paint=function(self,w,h)
        surface.SetDrawColor(COL_RECHERCHE); surface.DrawRect(0,0,w,h)
        self:DrawTextEntryText(white,gold,white)
        if self:GetValue()=="" and not self:HasFocus() then
            draw.SimpleText(PLACEHOLDER,"ArkCombatNewSmall",6,h/2,muted,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
        end
    end
    -- vrai = caractere refuse : la barre est pleine
    search.AllowInput=function(self) return #self:GetValue()>=RECHERCHE_MAX end
    search.OnValueChange=function(self,value)
        local v=Borner(value)
        if v~=value then self:SetText(v); self:SetCaretPos(utf8.len(v) or 0) end
        U.query=v; U.dirty=true; U.scroll=0
    end
    search.OnGetFocus=function() if IsValid(frame) then frame:SetKeyboardInputEnabled(true) end end
    search.OnLoseFocus=function() if IsValid(frame) then frame:SetKeyboardInputEnabled(false) end end
    search.OnEnter=function() RendreClavier() end
    -- Echap recu par le champ lui-meme : meme effet que celui du menu Echap (efface, rend le clavier)
    local base=vgui.GetControlTable("DTextEntry")
    search.OnKeyCodeTyped=function(self,code)
        if code==KEY_ESCAPE then EffacerRecherche(); RendreClavier(); U.echapRecherche=true; return true end
        if base and base.OnKeyCodeTyped then return base.OnKeyCodeTyped(self,code) end
    end
    effacer=vgui.Create("DButton",frame)
    effacer:SetText("")
    effacer:SetTooltip("Effacer la recherche")
    effacer.Paint=function(self,w,h)
        surface.SetDrawColor(COL_RECHERCHE); surface.DrawRect(0,0,w,h)   -- suite du fond de la barre
        if not IsValid(search) or search:GetValue()=="" then return end
        draw.SimpleText("×","ArkCombatNewTitle",w/2,h/2,self:IsHovered() and gold or muted,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    effacer.DoClick=function() EffacerRecherche(); RendreClavier() end
end
--- Pose ou retire la barre selon le mode ; sortir du mode vide la requete.
local function SyncRecherche()
    if not IsValid(frame) then return end
    local actif=EquilibrageActif()
    if actif and not IsValid(search) then CreerRecherche(); PlacerRecherche()
    elseif not actif and IsValid(search) then
        RendreClavier(); search:Remove(); search=nil
        if IsValid(effacer) then effacer:Remove() end
        effacer=nil
        U.query=""; U.scroll=0
    end
end
local ranks={E=1,D=2,C=3,B=4,A=5,S=6,SS=7}
-- CE QU'ON POSSEDE RESTE VISIBLE. `hidden` et `admin_only` retirent une technique
-- du CATALOGUE (ce qu'on n'a pas encore), jamais de l'inventaire de son porteur :
-- les techniques de rang X se recoivent du staff ou d'un parchemin, et leurs
-- porteurs ne les trouvaient nulle part pour les poser dans la barre, alors que
-- le serveur les accepte (IsValidJutsuForPlayer ne lit que ce qui est appris).
-- Deux exceptions, qui gardent la regle d'avant (admins seulement) :
--  - les six Mangekyou (hidden + no_scroll + admin_only ensemble) ne sont plus
--    que des handlers pilotes par la pupille ; une ancienne ligne en base ne
--    doit pas les rendre equipables a part ;
--  - les outils de la categorie Staff : leur handler refuse tout non-admin
--    (sub_shting.lua), un porteur qui a perdu son rang n'y trouverait qu'un
--    bouton mort.
-- `dev` (natures V2 en mode dev) : hors du catalogue de qui ne l'a pas ; les
-- personnages d'equilibrage et la liste blanche l'ont, donc la voient.
local function Visible(d,learned,isAdmin)
    if not learned then return not d.hidden and not d.dev and (not d.admin_only or isAdmin) end
    if d.hidden and d.no_scroll and d.admin_only then return isAdmin end
    if d.category=="Staff" then return isAdmin end
    return true
end
function U.Rebuild()
    SyncRecherche(); PlacerRecherche()
    U.catalogue=D.Catalogue(); U.learned=D.Learned()
    if U.query~=requeteVue then
        requeteVue=U.query; requeteMots={}
        -- un mot de une ou deux lettres ne cherche qu'en debut de mot (« de » partout sinon)
        for mot in Normaliser(U.query):gmatch("%S+") do requeteMots[#requeteMots+1]=#mot<3 and " "..mot or mot end
    end
    -- texte non vide : tous les onglets, groupes sous leur libelle (onglet par onglet)
    local recherche=requeteMots[1]~=nil
    local favorites, lines=D.Favorites()
    U.nbLignes=#(lines or {})
    local groups, order, extras={},{},{}
    if recherche then
        for _,tab in ipairs(design.tabs) do
            for _,g in ipairs(design.pages[tab.key] or {}) do groups[tab.key.."/"..g.key]={label=g,items={}} end
        end
    else
        for _,g in ipairs(design.pages[U.page] or {}) do groups[g.key]={label=g,items={}}; order[#order+1]=g.key end
    end
    -- Onglet Favoris : une ligne de favoris = un groupe, TOUJOURS affiche, meme vide (une ligne tout juste creee
    -- n'avait aucune rangee : elle restait invisible, 07/12/2026). Ses techniques dans l'ordre du joueur.
    local pageFav=not recherche and U.page=="fav"
    if pageFav then
        for i,line in ipairs(lines or {}) do
            groups[tostring(i)]={label={key=tostring(i),name=line.name,ligne=i},items={},ligne=i,vide=#line.keys==0}
            order[#order+1]=tostring(i)
        end
    end
    local ply=LocalPlayer()
    local isAdmin=IsValid(ply) and ply:IsAdmin()
    -- UNE TECHNIQUE EQUIPEE QUITTE LA GRILLE (20 octobre 2026, demande joueur) :
    -- elle est dans la barre, la grille ne montre que ce qu'il reste a poser.
    -- La retirer de la barre la fait revenir (U.equipesVus, dans Think).
    local equipe={}
    for i=1,MED.MAX do local k=C.EquippedJutsus[i]; if k then equipe[k]=true end end
    U.equipesVus=C.EquippedJutsus
    if pageFav then
        local vu={}
        for i,line in ipairs(lines or {}) do
            local items=groups[tostring(i)].items
            for _,key in ipairs(line.keys) do
                local d=U.catalogue[key]
                local learned=d and (tonumber(U.learned[key]) or 0)>0
                if d and not vu[key] and not equipe[key] and (not U.learnedOnly or learned) and Visible(d,learned,isAdmin) then
                    vu[key]=true; items[#items+1]=key
                end
            end
        end
    end
    for key,d in pairs(pageFav and {} or U.catalogue) do
        local learned=(tonumber(U.learned[key]) or 0)>0
        local page,g=Group(d)
        if recherche then
            if g and not equipe[key] and (not U.learnedOnly or learned) and Visible(d,learned,isAdmin)
                and Correspond(key,d,requeteMots) then
                local id=page.."/"..g
                if not groups[id] then
                    groups[id]={label={key=g,name=d.category or g},items={}}
                    extras[page]=extras[page] or {}; table.insert(extras[page],id)
                end
                table.insert(groups[id].items,key)
            end
        else
            if page==U.page and g and not equipe[key] and (not U.learnedOnly or learned) and Visible(d,learned,isAdmin) then
                if not groups[g] then groups[g]={label={key=g,name=d.category or g},items={}}; order[#order+1]=g end
                table.insert(groups[g].items,key)
            end
        end
    end
    if recherche then
        -- ordre des onglets, puis celui de la maquette ; les groupes hors maquette a la suite
        local function Suite(page)
            local ex=extras[page]; if not ex then return end
            extras[page]=nil; table.sort(ex)
            for _,id in ipairs(ex) do order[#order+1]=id end
        end
        for _,tab in ipairs(design.tabs) do
            for _,g in ipairs(design.pages[tab.key] or {}) do order[#order+1]=tab.key.."/"..g.key end
            Suite(tab.key)
        end
        local restes={}; for page in pairs(extras) do restes[#restes+1]=page end
        table.sort(restes); for _,page in ipairs(restes) do Suite(page) end
    end
    U.rows={}
    for _,g in ipairs(order) do
        local group=groups[g]
        if group.ligne then
            -- ligne de favoris : ses techniques, puis une case « + » (ajouter des techniques a cette ligne)
            local n=#group.items
            for start=1,n+1,GRID_COLUMNS do
                local row={label=start==1 and group.label or nil,items={},ligne=group.ligne}
                for i=start,math.min(start+GRID_COLUMNS-1,n) do row.items[#row.items+1]=group.items[i] end
                if n+1<start+GRID_COLUMNS then row.plus=n+2-start end
                if start==1 and group.vide then row.vide=true end
                U.rows[#U.rows+1]=row
            end
        else
            table.sort(group.items,function(a,b)
                local da,db=U.catalogue[a],U.catalogue[b]
                local ra,rb=ranks[string.upper(da.rank or "")] or 99,ranks[string.upper(db.rank or "")] or 99
                if ra~=rb then return ra<rb end
                return (da.name or a)<(db.name or b)
            end)
            -- Ne dessiner que les categories contenant des techniques visibles.
            for start=1,#group.items,GRID_COLUMNS do
                local row={label=start==1 and group.label or nil,items={}}
                for i=start,math.min(start+GRID_COLUMNS-1,#group.items) do row.items[#row.items+1]=group.items[i] end
                U.rows[#U.rows+1]=row
            end
        end
    end
    U.maxScroll=math.max(0,#U.rows*ROW_HEIGHT-448)
    -- ligne tout juste creee : amenee en haut de la grille, son nom s'ouvre a la saisie (Think)
    if U.voirLigne then
        for r,row in ipairs(U.rows) do
            if row.label and row.ligne==U.voirLigne then U.scroll=(r-1)*ROW_HEIGHT break end
        end
        U.voirLigne=nil
    end
    U.scroll=math.Clamp(U.scroll,0,U.maxScroll)
    U.dirty=false
    local visible=false
    for _,row in ipairs(U.rows) do
        for _,key in ipairs(row.items) do if key==U.selected then visible=true end end
    end
    -- La technique qu'on vient d'equiper reste choisie : elle a quitte la
    -- grille, pas la fiche.
    if U.autoSelect or not (visible or (U.selected and equipe[U.selected])) then
        U.autoSelect=nil
        U.Select(U.rows[1] and U.rows[1].items[1] or nil)
    end
end
local legacyStatNames={damage="Dégâts",chakra="Chakra",chakra_cost="Chakra",cooldown="Recharge",range="Portée",duration="Durée",heal="Soin",radius="Rayon",cast_time="Incantation"}
local statNames=D.StatLabels or legacyStatNames
-- Mesures faites a la selection, pas a chaque image. Espacement Figma : 14 % de 20 px.
local function GlyphLine(text,font,spacing)
    surface.SetFont(font)
    local line={width=0}
    for ch in text:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        local w=surface.GetTextSize(ch)
        line[#line+1]={text=ch,x=line.width}
        line.width=line.width+w+spacing
    end
    line.width=math.max(0,line.width-spacing)
    return line
end
-- Coupe en lignes de la largeur de la fiche. Chaque mot est mesure une fois : la largeur d'une ligne candidate
-- est celle de la ligne en cours + espacement + espace + espacement + le mot (meme somme que GlyphLine, lettre
-- a lettre). L'ancienne version remesurait toute la ligne a chaque mot, a chaque ouverture et a chaque pose.
local function DescriptionLines(text)
    local font,spacing,maxW="ArkCombatNewDescription",.5*scale,283.3*scale
    surface.SetFont(font)
    local espace=surface.GetTextSize(" ")
    local lines={}
    for paragraph in (text.."\n"):gmatch("(.-)\n") do
        local current,largeur="",0
        for word in paragraph:gmatch("%S+") do
            local lw=GlyphLine(word,font,spacing).width
            if current=="" then current,largeur=word,lw
            else
                local w=largeur+spacing+espace+spacing+lw
                if w>maxW then
                    lines[#lines+1]=GlyphLine(current,font,spacing); current,largeur=word,lw
                else current,largeur=current.." "..word,w end
            end
        end
        lines[#lines+1]=GlyphLine(current,font,spacing)
    end
    return lines
end
local function RotatedText(x,y,angle,paint,fit)
    local px,py=ox+x*scale,oy+y*scale
    local matrix=Matrix()
    -- Garder les coordonnees de dessin dans le panneau : VGUI coupe les glyphes
    -- negatifs avant leur translation, meme si la matrice les remet a l'ecran.
    matrix:Translate(Vector(px,py,0)); matrix:Rotate(Angle(0,angle,0))
    if fit then matrix:Scale(Vector(fit,fit,1)) end
    matrix:Translate(Vector(-px,-py,0))
    cam.PushModelMatrix(matrix,true)
    local ok,err=xpcall(function() paint(px,py) end,debug.traceback)
    cam.PopModelMatrix()
    if not ok then error(err) end
end
function U.Select(key,level)
    U.selected=key
    local d=U.catalogue and U.catalogue[key]
    if not IsValid(detail) then return end
    if not d then U.selected=nil; U.ficheVue=nil; detail:Clear(); detail:SetVisible(false); return end
    U.level=math.Clamp(level or tonumber(U.learned[key]) or 1,1,math.max(1,tonumber(d.max_level) or #(d.levels or {})))
    -- MEME FICHE, RIEN A REFAIRE (06/12/2026, ouverture directe). Une pose dans la barre reconstruit la grille
    -- et rappelait cette fonction : description recoupee, panneaux de stats recrees, a chaque pose. La fiche ne
    -- se refait plus que si la technique, son niveau, son apprentissage, l'echelle ou les donnees changent
    -- (U.versionFiche : a chaque ouverture et a chaque synchro des techniques).
    local fiche=key.."|"..U.level.."|"..tostring(U.learned[key]).."|"..scale.."|"..(U.versionFiche or 0)
    if fiche==U.ficheVue then detail:SetVisible(U.showStats==true) return end
    U.ficheVue=fiche
    detail:Clear()
    local data=D.Level(key,U.level,(d.levels or {})[U.level] or {}) or {}
    local name=d.name or key
    if key=="sub_sharingan" and ARK_SharinganDisplayName then name=ARK_SharinganDisplayName(LocalPlayer()) or name end
    local function Label(text,font,col)
        local l=vgui.Create("DLabel",detail); l:Dock(TOP); l:DockMargin(0,0,0,6*scale)
        l:SetFont(font); l:SetTextColor(col); l:SetWrap(true); l:SetAutoStretchVertical(true); l:SetText(text)
    end
    U.cardTitle=string.upper(name)
    surface.SetFont("ArkCombatNewCardTitle")
    U.titleWidth=surface.GetTextSize(U.cardTitle)
    -- report-bug #4 (Kanban absent), 22/12 : le format recoit la technique (vitesse des Portes en u/s, pas en %).
    local formatStat=D.FormatStat and function(k,v) return D.FormatStat(k,v,key) end
    local _,stats,description=Describe(d,data,D.StatLabels,formatStat)
    local compact=table.concat(stats, " · ")
    U.descriptionLines=DescriptionLines(description..(#stats>0 and " "..compact or ""))
    -- Six lignes lisibles : privilegier les chiffres utiles plutot que reduire la police.
    if #U.descriptionLines>6 and #stats>0 then
        U.descriptionLines=DescriptionLines(compact)
        while #U.descriptionLines>6 and #stats>1 do
            table.remove(stats)
            U.descriptionLines=DescriptionLines(table.concat(stats," · "))
        end
    end
    if #U.descriptionLines>6 then
        U.descriptionLines=DescriptionLines(d.name or "Technique de jutsu.")
    end
    U.descriptionScroll=0
    U.descriptionMaxScroll=0
    detail:SetVisible(U.showStats==true)
    Label((d.rank and "Rang "..d.rank.."   •   " or "")..((tonumber(U.learned[key]) or 0)>0 and "Appris" or "Non appris"),"ArkCombatNewSmall",Color(115,77,20))
    local stats={}; for k,v in pairs(data) do stats[k]=v end
    for k,v in pairs(data.buffs or {}) do stats[k]=v end
    local keys={}; for k,v in pairs(stats) do if statNames[k] and type(v)=="number" then keys[#keys+1]=k end end
    table.sort(keys)
    for _,k in ipairs(keys) do Label(statNames[k].." : "..(formatStat and formatStat(k,stats[k]) or tostring(stats[k])),"ArkCombatNewSmall",ink) end
    if d.prereq_grade then Label("Grade requis : "..tostring(d.prereq_grade),"ArkCombatNewSmall",ink) end
    if type(d.prereq_jutsu)=="table" then
        for required,lvl in pairs(d.prereq_jutsu) do
            local other=U.catalogue[required]
            Label("Requis : "..(other and other.name or tostring(required)).." • "..tostring(lvl),"ArkCombatNewSmall",ink)
        end
    end
    if LocalPlayer():IsSuperAdmin() then
        local b=vgui.Create("DButton",detail); b:Dock(TOP); b:SetTall(28*scale)
        b:SetFont("ArkCombatNewSmall"); b:SetText("Administration : apprendre niveau "..U.level)
        b:SetTextColor(white); b.Paint=function(_,w,h) surface.SetDrawColor(ink); surface.DrawRect(0,0,w,h) end
        local chosenLevel=U.level
        b.DoClick=function(self)
            self:SetEnabled(false)
            net.Start("ArkCombat_SuperAdminLearnJutsu"); net.WriteString(key); net.WriteUInt(chosenLevel,8); net.SendToServer()
        end
    end
end
local function Point()
    local x,y=gui.MousePos(); return (x-ox)/scale,(y-oy)/scale
end
local function Inside(x,y,a,b,w,h) return x>=a and x<a+w and y>=b and y<b+h end
local function Hit(x,y)
    -- liste « Ajouter à la ligne » ouverte : elle passe devant tout le reste
    local c=U.choix
    if c and Inside(x,y,c.x,c.y,c.w,c.h) then
        local i=math.floor((y-c.y-CHOIX_TITRE)/CHOIX_H)+1
        if y<c.y+CHOIX_TITRE or i<1 then return "choix_fond" end
        if i<=c.n then return "choix",i end
        if c.nouvelle and i==c.n+1 then return "choix_nouvelle" end
        return "choix_fond"
    end
    local tx=30
    for _,tab in ipairs(design.tabs) do
        local h=26.36*tab.hf; local w=h*tab.nw/tab.nh
        if Inside(x,y,tx,26,w,39) then return "tab",tab.key end
        tx=tx+w+40.56
    end
    if Inside(x,y,FAV_NOUVELLE.x,FAV_NOUVELLE.y,FAV_NOUVELLE.w,FAV_NOUVELLE.h) then
        if U.ajoutLigne then return "favtermine" end
        if U.page=="fav" and U.nbLignes<FavLimite("lignes",12) then return "favnouvelle" end
    end
    -- croix de fermeture : zone de clic large (68 de cote, centree sur le dessin), pour fermer d'un geste en combat
    if Inside(x,y,1160,103,68,68) then return "close" end
    if Inside(x,y,217,148,215,30) then return "filter" end
    if BARRE2.Active() and Inside(x,y,1115,637,103,88) then return "bar" end
    if Inside(x,y,1129,208,26,374) then return "scroll" end
    for i=1,6 do
        if Inside(x,y,439+(i-1)*113,645,85,85) then return "deck",i+DeckOffset() end
    end
    if MED.Visible() then
        for k=1,2 do
            if Inside(x,y,MED_X,MED_Y[k],MED_TAILLE,MED_TAILLE) then return "deck",MED.PREMIER+k-1 end
        end
    end
    if Inside(x,y,421.9,154.6,701,448.3) then
        local ry=y-154.6+U.scroll
        local row=U.rows[math.floor(ry/ROW_HEIGHT)+1]
        local sy=ry%ROW_HEIGHT
        local col=math.floor((x-440.96)/GRID_STEP)+1
        -- entete d'une ligne de favoris : monter, descendre, supprimer, et le nom (renommer)
        if row and row.label and row.ligne and sy>=6.4 and sy<55.4 then
            local i=row.ligne
            if sy>=FAVB.y and sy<FAVB.y+FAVB.t then
                if i>1 and Inside(x,sy,FAVB.haut,FAVB.y,FAVB.t,FAVB.t) then return "favligne_haut",i end
                if i<U.nbLignes and Inside(x,sy,FAVB.bas,FAVB.y,FAVB.t,FAVB.t) then return "favligne_bas",i end
                if (U.nbLignes>1 or not row.vide) and Inside(x,sy,FAVB.suppr,FAVB.y,FAVB.t,FAVB.t) then return "favligne_suppr",i end
            end
            if x>=436 and x<980 and sy>=10 and sy<52 then return "favligne_nom",i end
        end
        if row and sy>=55.4 and sy<55.4+GRID_SIZE and col>=1 and col<=GRID_COLUMNS and (x-440.96)%GRID_STEP<GRID_SIZE then
            local key=row.items[col]
            if key then
                -- pastille du coin : « + » ajoute aux favoris, l'etoile (« − » au survol) les retire
                if (x-440.96)%GRID_STEP>=GRID_SIZE-24 and sy<55.4+24 then return "favorite",key end
                return "item",key
            end
            if row.plus==col then return "favligne_plus",row.ligne end
        end
    end
    if Inside(x,y,125,645,180,38) then return "level", x<215 and -1 or 1 end
end
-- Pourquoi ce slot refuse cette technique (nil s'il l'accepte).
local function Refus(slot,key)
    if not key or MED.Accepte(slot,key) then return nil end
    return MED.EstSlot(slot) and "Slot médical : techniques médicales seulement."
        or "Technique médicale : posez-la dans un slot médical."
end
local function QuickEquip(key)
    if MED.EstTechnique(key) then
        -- sa place par defaut d'abord, puis l'autre slot medical
        local voulu=MED.PREMIER+(MED.Rang(key) or 1)-1
        local autre=voulu==MED.PREMIER and MED.DERNIER or MED.PREMIER
        for _,i in ipairs({voulu,autre}) do if not C.EquippedJutsus[i] then return S.Put(i,key) end end
        U.notice="Glissez la technique sur le slot médical à remplacer."
        return
    end
    local offset=DeckOffset()
    for i=1,6 do if not C.EquippedJutsus[offset+i] then return S.Put(offset+i,key) end end
    U.notice="Glissez la technique sur le slot à remplacer."
end
-- Touches des slots (ark_keybindings), par position : 1-6 = touches de la barre, 13-14 = slots medicaux.
local SLOT_ACTIONS={"combat_slot_1","combat_slot_2","combat_slot_3","combat_slot_4","combat_slot_5","combat_slot_6",
    [13]="combat_slot_medical_1",[14]="combat_slot_medical_2"}
local SLOT_DEFAUT={"1","2","3","4","5","6",[13]="7",[14]="8"}
local POSITIONS_TOUCHES={1,2,3,4,5,6,13,14}
-- Libelle de la touche d'un slot, telle que le joueur l'a reglee.
local function ToucheLibelle(pos)
    local nom=Ark_PlayerKeybinds and Ark_PlayerKeybinds[SLOT_ACTIONS[pos]]
    if toucheVue[pos]~=nom or not toucheTexte[pos] then
        toucheVue[pos]=nom
        toucheTexte[pos]=(isstring(nom) and nom~="") and string.upper(nom) or SLOT_DEFAUT[pos]
    end
    return toucheTexte[pos]
end
-- Code clavier de la touche d'un slot ; refait quand le joueur la change. false = aucune touche.
-- ark_keybindings se charge apres ark_combat : lu a l'appel, rien n'est garde tant qu'il manque.
local codeVu,codeTouche,touchesBas={},{},{}
local function CodeTouche(pos)
    local nom=Ark_PlayerKeybinds and Ark_PlayerKeybinds[SLOT_ACTIONS[pos]] or false
    if codeTouche[pos]==nil or codeVu[pos]~=nom then
        if not Ark_GetKeyCodeForAction then return nil end
        codeVu[pos]=nom
        codeTouche[pos]=Ark_GetKeyCodeForAction(SLOT_ACTIONS[pos]) or false
    end
    return codeTouche[pos] or nil
end
local INDICE_TOUCHE="Appuyez sur la touche d'un slot pour y poser la technique survolée."
--- SURVOL + TOUCHE D'UN SLOT (06/12/2026, Slayn : une seule barre, on change de technique en plein combat ;
--- « si on appuie sur la touche ... ça remplace notre ancien jutsu par le nouveau »). Technique de la grille
--- survolee : posee dans ce slot, a la place de l'ancienne. Slot du deck survole : echange avec ce slot.
local function PoserParTouche(kind,id,slot)
    local key,from
    if kind=="item" then key=id
    elseif kind=="deck" then key=C.EquippedJutsus[id]; from=id end
    if not key or from==slot then return end
    if (tonumber(U.learned and U.learned[key]) or 0)<=0 then U.notice="Technique non apprise." return end
    -- un echange renvoie aussi la technique du slot vise vers le slot de depart
    local refus=Refus(slot,key) or (from and Refus(from,C.EquippedJutsus[slot]))
    if refus then U.notice=refus return end
    if S.Put(slot,key,from) then U.notice=nil; Sound("select_confirm") end
end
--- Menu ouvert, ARK_MENU coupe les touches de slot du jeu (cl_keybinds.lua) : la fenetre les lit donc
--- elle-meme. Le clavier reste au jeu (SetKeyboardInputEnabled(false)), input.IsButtonDown suffit.
--- Front montant seulement ; une touche tenue a l'ouverture doit d'abord etre relachee (U.Open).
local function TouchesDeSlot(kind,id)
    local occupe=(IsValid(search) and search:HasFocus()) or IsValid(U.dialog) or U.drag ~= nil
        or U.renomme ~= nil or U.choix ~= nil
        or gui.IsGameUIVisible() or gui.IsConsoleVisible() or LocalPlayer():IsTyping()
    for _,pos in ipairs(POSITIONS_TOUCHES) do
        local code=CodeTouche(pos)
        -- clic gauche et droit servent au menu : jamais une touche de slot ici
        local bas=(code and code~=MOUSE_LEFT and code~=MOUSE_RIGHT and input.IsButtonDown(code)) and true or false
        local avant=touchesBas[pos]
        touchesBas[pos]=bas
        if bas and not avant and not occupe and (pos<=6 or MED.Visible()) then
            PoserParTouche(kind,id,pos<=6 and pos+DeckOffset() or pos)
        end
    end
end
-- FAVORIS GERES DANS LA GRILLE (07/12/2026). Slayn : « on est censé pouvoir créer des lignes de favoris… ça ne
-- fonctionne pas… Rajoute plutôt des plus, etc., des moins directement dans le design ». L'ancienne sous-fenetre
-- « Mes lignes de favoris » avait deux defauts : une ligne creee vide n'avait aucune rangee dans la grille (donc
-- invisible), et son champ de nom, sous un DPanel avec le clavier laisse au jeu, ne recevait jamais une lettre.
-- Tout se fait maintenant a meme le menu :
--  - pastille « + » au coin de chaque technique : ajoute aux favoris (plusieurs lignes : on choisit la ligne) ;
--    favori = etoile, qui devient « − » au survol pour la retirer ; clic droit : choisir ou changer de ligne ;
--  - onglet Favoris : chaque ligne a son entete (nom cliquable = renommer, ▲ ▼ = ordre, − = supprimer, deux clics
--    si elle n'est pas vide) et finit par une case « + » (ajout depuis les autres onglets, « TERMINÉ » pour
--    revenir) ; « + NOUVELLE LIGNE » en haut ; glisser une technique sur une autre la range devant elle.
-- Meme sauvegarde qu'avant (ark_combat_favorites_<perso>.txt, format 2, cl_combat_menu.lua) : rien n'est perdu.
local renommer   -- champ du nom de ligne : enfant direct de la fenetre, seul moyen d'avoir le clavier
local function Avis(t) U.notice=nil; U.avis=t; U.avisFin=RealTime()+4 end
local function NomLigne(i)
    local _,lines=D.Favorites(); local l=lines and lines[i]
    return l and l.name or "Favoris"
end
local function NbCaracteres(s)
    local n=0
    for _ in tostring(s or ""):gmatch("[%z\1-\127\194-\244][\128-\191]*") do n=n+1 end
    return n
end
--- Ligne et rang de `key` dans les favoris (nil s'il n'en est pas).
local function PositionFavori(key)
    local _,lines=D.Favorites()
    for i,line in ipairs(lines or {}) do
        for p,k in ipairs(line.keys) do if k==key then return i,p end end
    end
end
local function RangeeEntete(i)
    for r,row in ipairs(U.rows) do if row.label and row.ligne==i then return r end end
end
local function PlacerRenommer()
    if not IsValid(renommer) or not U.renomme then return end
    local r=RangeeEntete(U.renomme)
    if not r then return end
    local y=154.6+(r-1)*ROW_HEIGHT-U.scroll
    renommer:SetPos(ox+434*scale,oy+(y+16)*scale); renommer:SetSize(340*scale,30*scale)
end
local function FermerRenommer(valider)
    local i=U.renomme; U.renomme=nil
    if not IsValid(renommer) then return end
    local v=renommer:GetValue()
    renommer:SetVisible(false)
    if renommer:HasFocus() then renommer:KillFocus() end
    if IsValid(frame) then frame:SetKeyboardInputEnabled(false) end
    if valider and i then D.RenameLine(i,v); U.dirty=true end
end
local function CreerRenommer()
    renommer=vgui.Create("DTextEntry",frame)
    renommer:SetUpdateOnType(false); renommer:SetDrawLanguageID(false)
    renommer:SetKeyboardInputEnabled(true); renommer:SetZPos(50)
    renommer.Paint=function(self,w,h)
        surface.SetDrawColor(COL_RECHERCHE); surface.DrawRect(0,0,w,h)
        surface.SetDrawColor(gold); surface.DrawOutlinedRect(0,0,w,h,1)
        self:DrawTextEntryText(white,gold,white)
    end
    -- vrai = caractere refuse : le nom est complet (la sauvegarde le borne aussi)
    renommer.AllowInput=function(self) return NbCaracteres(self:GetValue())>=FavLimite("nom",24) end
    renommer.OnEnter=function() FermerRenommer(true) end
    renommer.OnGetFocus=function() if IsValid(frame) then frame:SetKeyboardInputEnabled(true) end end
    renommer.OnLoseFocus=function() if U.renomme then FermerRenommer(true) end end
    local base=vgui.GetControlTable("DTextEntry")
    renommer.OnKeyCodeTyped=function(self,code)
        if code==KEY_ESCAPE then FermerRenommer(false); U.echapRecherche=true; return true end
        if base and base.OnKeyCodeTyped then return base.OnKeyCodeTyped(self,code) end
    end
end
local function OuvrirRenommer(i)
    if not IsValid(frame) then return end
    local _,lines=D.Favorites()
    -- ligne absente de la grille (recherche du personnage d'equilibrage en cours) : rien a placer
    if not (lines and lines[i]) or not RangeeEntete(i) then return end
    if U.renomme then FermerRenommer(true) end
    if not IsValid(renommer) then CreerRenommer() end
    U.renomme=i
    renommer:SetFont("ArkCombatNewTitle"); renommer:SetText(lines[i].name)
    renommer:SetVisible(true); PlacerRenommer()
    frame:SetKeyboardInputEnabled(true)
    renommer:RequestFocus()
    if renommer.SelectAll then renommer:SelectAll() end
end
local function AjouterA(key,i)
    local _,lines=D.Favorites(); local line=lines and lines[i]
    if not line then return end
    local avant=PositionFavori(key)
    if avant==i then return end
    if #line.keys>=FavLimite("parLigne",60) then Avis("La ligne « "..line.name.." » est pleine.") return end
    D.AddFavorite(key,i); U.dirty=true; Sound("select_confirm")
    Avis((avant and "Déplacée vers « " or "Ajoutée à « ")..line.name.." ».")
end
--- Liste « Ajouter à la ligne » sous la pastille de `key` (coordonnees de la maquette).
local function OuvrirChoix(key)
    local favorites,lines=D.Favorites(); local n=#(lines or {})
    for r,row in ipairs(U.rows) do
        for c,k in ipairs(row.items) do
            if k==key then
                local nouvelle=n<FavLimite("lignes",12)
                local h=CHOIX_TITRE+CHOIX_H*(n+(nouvelle and 1 or 0))+4
                local bx=440.96+(c-1)*GRID_STEP+GRID_SIZE-10
                local by=154.6+(r-1)*ROW_HEIGHT-U.scroll+55.4+8
                local y=by+16
                if y+h>760 then y=math.max(40,by-16-h) end
                U.choix={key=key,n=n,nouvelle=nouvelle,w=CHOIX_W,h=h,y=y,
                    x=math.Clamp(bx-CHOIX_W+14,425,1118-CHOIX_W),
                    titre=favorites[key] and "Déplacer vers la ligne :" or "Ajouter à la ligne :"}
                Sound("page_switch")
                return
            end
        end
    end
end
--- Pastille du coin d'une technique : « + » ajoute, etoile (« − » au survol) retire ; clic droit : choisir la ligne.
local function BadgeFavori(key,right)
    local favorites,lines=D.Favorites()
    if right then OuvrirChoix(key) return end
    if favorites[key] then
        local nom=NomLigne((PositionFavori(key)))
        if D.RemoveFavorite then D.RemoveFavorite(key) else D.ToggleFavorite(key) end
        U.dirty=true; Sound("page_switch"); Avis("Retirée de « "..nom.." ».")
    elseif U.ajoutLigne and lines[U.ajoutLigne] then AjouterA(key,U.ajoutLigne)
    elseif #lines<=1 then AjouterA(key,1)
    else OuvrirChoix(key) end
end
local function NouvelleLigne()
    local i=D.NewLine()
    if not i then Avis(FavLimite("lignes",12).." lignes au plus.") return end
    U.dirty=true; U.voirLigne=i; Sound("select_confirm")
    return i
end
--- « − » d'une ligne : tout de suite si elle est vide, sinon un second clic dans les 3 s.
local function SupprimerLigne(i)
    local _,lines=D.Favorites(); local line=lines and lines[i]
    if not line then return end
    local c=U.confirmSuppr
    if #line.keys>0 and not (c and c.ligne==i and RealTime()<c.fin) then
        U.confirmSuppr={ligne=i,fin=RealTime()+3}; Sound("page_switch")
        Avis("Cliquez encore sur − pour supprimer « "..line.name.." » ("..#line.keys.." technique"
            ..(#line.keys>1 and "s" or "")..").")
        return
    end
    U.confirmSuppr=nil
    if U.renomme then FermerRenommer(false) end
    D.DeleteLine(i); U.dirty=true; Sound("select_confirm"); Avis("Ligne « "..line.name.." » supprimée.")
end
--- Case « + » d'une ligne : ajout depuis les autres onglets, bandeau en haut et « TERMINÉ » pour revenir.
local function ModeAjout(i)
    U.ajoutLigne=i; U.banniere="Ajout à « "..NomLigne(i).." »"
    U.aideAjout="Cliquez sur le + d'une technique pour l'ajouter à « "..NomLigne(i).." », puis sur TERMINÉ."
    U.page="jutsu"; U.scroll=0; U.dirty=true; U.autoSelect=true; Sound("tab_switch_jutsu")
end
local function FinAjout(page)
    U.ajoutLigne=nil; U.banniere=nil; U.aideAjout=nil
    U.page=page or "fav"; U.scroll=0; U.dirty=true; U.autoSelect=true; Sound("tab_switch_jutsu")
end
--- Aide du bas pour ce qui est survole ; refaite quand la cible change, pas a l'image.
local function IndiceFavori(kind,id)
    if kind=="favorite" then
        if D.Favorites()[id] then return "Retirer des favoris (clic droit : changer de ligne)." end
        if U.ajoutLigne then return U.aideAjout end
        return "Ajouter aux favoris (clic droit : choisir la ligne)."
    elseif kind=="favligne_nom" then return "Cliquez sur le nom pour renommer la ligne."
    elseif kind=="favligne_haut" then return "Monter la ligne."
    elseif kind=="favligne_bas" then return "Descendre la ligne."
    elseif kind=="favligne_suppr" then return "Supprimer la ligne."
    elseif kind=="favligne_plus" then return "Ajouter des techniques à cette ligne."
    elseif kind=="favnouvelle" then return "Créer une ligne de favoris."
    elseif kind=="favtermine" then return "Revenir aux favoris."
    elseif kind=="choix" or kind=="choix_nouvelle" then return U.choix and U.choix.titre
    elseif kind=="item" and U.page=="fav" then
        return "Glissez-la sur une autre pour la ranger devant, ou touche d'un slot pour l'équiper."
    end
end
-- CLIC SUR UN SLOT VIDE (06/12/2026, Slayn : barre vide, « on clique, ça ajoute une technique aléatoirement »
-- puis « ça déplace une technique »). Le slot vide posait U.selected, que le menu remplit SEUL : premiere
-- technique de la grille a l'ouverture, technique tout juste posee ensuite (d'ou le deplacement). Il ne pose
-- plus que la technique que le joueur vient de cliquer dans la grille (clic precedent, rien entre les deux),
-- et jamais une technique deja dans la barre : celle-la se deplace en la glissant.
local function DansLaBarre(key)
    for _,k in pairs(C.EquippedJutsus) do if k==key then return true end end
    return false
end
local function Act(kind,id,right)
    local arme=U.arme; U.arme=nil
    -- tout autre clic referme la liste des lignes et annule une suppression en attente
    local choix=U.choix; U.choix=nil
    if kind~="favligne_suppr" then U.confirmSuppr=nil end
    if kind=="close" then U.Close()
    elseif kind=="tab" then
        if id=="fav" and U.ajoutLigne then FinAjout() return end
        U.page=id; U.scroll=0; U.dirty=true; U.autoSelect=true; Sound("tab_switch_jutsu")
    elseif kind=="filter" then U.learnedOnly=not U.learnedOnly; U.dirty=true
    elseif kind=="bar" then C.SwitchBar()
    elseif kind=="favorite" then BadgeFavori(id,right)
    elseif kind=="choix_fond" then U.choix=choix
    elseif kind=="choix" then if choix and not right then AjouterA(choix.key,id) end
    elseif kind=="choix_nouvelle" then
        if choix and not right then local i=NouvelleLigne(); if i then AjouterA(choix.key,i) end end
    elseif right and kind and kind:sub(1,3)=="fav" then return   -- le reste des favoris : clic gauche seulement
    elseif kind=="favnouvelle" then local i=NouvelleLigne(); if i then U.renommerApres=i end
    elseif kind=="favtermine" then FinAjout()
    elseif kind=="favligne_nom" then OuvrirRenommer(id)
    elseif kind=="favligne_haut" or kind=="favligne_bas" then
        D.MoveLine(id,kind=="favligne_haut" and -1 or 1); U.dirty=true; Sound("page_switch")
    elseif kind=="favligne_suppr" then SupprimerLigne(id)
    elseif kind=="favligne_plus" then ModeAjout(id)
    elseif kind=="level" and U.selected then U.Select(U.selected,U.level+id)
        -- personnage d'equilibrage : les fleches choisissent le niveau LANCE (le serveur borne)
        if ARK_EQUILIBRAGE_CL and ARK_EQUILIBRAGE_CL.Actif() then ARK_EQUILIBRAGE_CL.ChoisirNiveau(U.selected,U.level)
        -- natures V2, liste blanche (mode dev) : de meme, pour les techniques V2 seulement
        elseif ARK_NV2 and ARK_NV2.ChoisirNiveau then ARK_NV2.ChoisirNiveau(U.selected,U.level) end
    elseif kind=="item" then
        U.showStats=false; U.Select(id)
        if right then if QuickEquip(id) then Sound("select_confirm") end
        else U.arme=id; Sound("page_switch") end
    elseif kind=="deck" then
        local key=C.EquippedJutsus[id]
        if right then
            if key and S.Put(id,nil) then Sound("select_confirm") end
        elseif key then U.Select(key); Sound("page_switch")
        elseif arme and arme==U.selected and not DansLaBarre(arme) then
            if Refus(id,arme) then U.notice=Refus(id,arme)
            elseif S.Put(id,arme) then Sound("select_confirm") end
        end
    end
end
-- RECHARGES LISIBLES (20 octobre 2026, report : « on voit pas les cd des jutsus
-- dans le menu »). Le deck ecrivait le temps en blanc a meme l'icone, illisible
-- sur une icone claire, et la grille n'en montrait aucun. Meme lecture que la
-- barre de combat (cl_combat_hud.lua) : icone grisee, voile qui se retire dans
-- le sens des aiguilles d'une montre, temps au dixieme avec son ombre. Rien
-- n'est alloue : chaines en cache, couleurs et decoupe de la grille reutilisees.
local COL_ICONE_CD, COL_CD_OMBRE, COL_NON_APPRIS = Color(150,150,150), Color(0,0,0,230), Color(95,95,95)
local DECOUPE_GRILLE = {0,0,0,0}
--- Temps restant, fin et cle de la recharge de `key` ; nil si prete.
local function Recharge(key)
    local fin,cle
    if C.FinRecharge then fin,cle=C.FinRecharge(key,key) else fin,cle=C.Cooldowns[key],key end
    local reste=(fin or 0)-CurTime()
    if reste<=0 then return nil end
    return reste,fin,cle
end
--- Voile et temps sur une icone deja dessinee (coordonnees de la maquette).
--- `decoupe` : rectangle a retablir apres (la grille defile sous le sien).
local function VoileRecharge(x,y,size,reste,fin,cle,font,decoupe)
    local px,py,ps=ox+x*scale,oy+y*scale,size*scale
    if C.DrawCooldownSweep and C.CooldownFrac then
        local x1,y1,x2,y2=px,py,px+ps,py+ps
        if decoupe then
            x1,y1=math.max(x1,decoupe[1]),math.max(y1,decoupe[2])
            x2,y2=math.min(x2,decoupe[3]),math.min(y2,decoupe[4])
        end
        if x2>x1 and y2>y1 then
            render.SetScissorRect(x1,y1,x2,y2,true)
            C.DrawCooldownSweep(px+ps/2,py+ps/2,ps*.75,C.CooldownFrac(cle,fin,CurTime()))
        end
        if decoupe then render.SetScissorRect(decoupe[1],decoupe[2],decoupe[3],decoupe[4],true)
        else render.SetScissorRect(0,0,0,0,false) end
    end
    local txt=C.CooldownText and C.CooldownText(reste) or math.ceil(reste)
    local o=math.max(1,math.Round(2*scale))
    draw.SimpleText(txt,font,px+ps/2+o,py+ps/2+o,COL_CD_OMBRE,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    draw.SimpleText(txt,font,px+ps/2,py+ps/2,white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
end
--- Signe « + » ou « − » trace au rectangle (aucune police a deviner) ; centre et longueur en coordonnees maquette.
local function Signe(cx,cy,long,epais,plus,col)
    local px,py=ox+cx*scale,oy+cy*scale
    local l=math.max(3,math.Round(long*scale)); local e=math.max(1,math.Round(epais*scale))
    surface.SetDrawColor(col)
    surface.DrawRect(px-l/2,py-e/2,l,e)
    if plus then surface.DrawRect(px-e/2,py-l/2,e,l) end
end
--- Petit bouton carre de l'entete d'une ligne (case a cocher du menu : cerne et signe dores au survol).
local function BoutonCarre(kind,id,x,y,glyphe,danger)
    local a=Hover(kind,id)
    local bx,by,bw,bh=HoverRect(x,y,FAVB.t,FAVB.t,a)
    Image("ark_jutsu_coche",bx,by,bw,bh,danger and COL_DANGER or (a>0.01 and gold or COL_BOUTON))
    local col=(a>0.01 and not danger) and gold or white
    if glyphe=="-" then Signe(bx+bw/2,by+bh/2,12,2.5,false,col)
    else Text(glyphe,"ArkCombatNewSmall",bx+bw/2,by+bh/2,col,TEXT_ALIGN_CENTER) end
end
--- Bouton du haut, sur le coup de pinceau jaune des onglets actifs.
local function BoutonJaune(kind,texte)
    local b=FAV_NOUVELLE
    local bx,by,bw,bh=HoverRect(b.x,b.y,b.w,b.h,Hover(kind))
    Image("ark_jutsu_fondjaune",bx,by,bw,bh)
    Text(texte,"ArkCombatNewCheck",b.x+b.w/2,b.y+b.h/2,ink,TEXT_ALIGN_CENTER)
end
--- Entete d'une ligne de favoris : nom (souligne au survol, clic = renommer), ▲ ▼, − (deux clics si non vide).
local function EnteteLigne(row,y)
    local i=row.ligne
    if U.renomme~=i then
        local a=Hover("favligne_nom",i)
        Text(row.label.name or "","ArkCombatNewTitle",438,y+31,a>0.01 and gold or white)
        if a>0.01 then
            surface.SetFont("ArkCombatNewTitle")
            local w=surface.GetTextSize(row.label.name or "")
            surface.SetDrawColor(gold)
            surface.DrawRect(ox+438*scale,oy+(y+46)*scale,w,math.max(1,math.Round(2*scale)))
        end
    end
    local yb=y+FAVB.y
    if i>1 then BoutonCarre("favligne_haut",i,FAVB.haut,yb,"▲") end
    if i<U.nbLignes then BoutonCarre("favligne_bas",i,FAVB.bas,yb,"▼") end
    if U.nbLignes>1 or not row.vide then
        local c=U.confirmSuppr
        local confirme=c and c.ligne==i or false
        if confirme then Text("Supprimer ?","ArkCombatNewCheck",FAVB.haut-10,yb+FAVB.t/2,gold,TEXT_ALIGN_RIGHT) end
        BoutonCarre("favligne_suppr",i,FAVB.suppr,yb,"-",confirme)
    end
end
--- Case « + » au bout d'une ligne de favoris.
local function CasePlus(row,y)
    local x=440.96+(row.plus-1)*GRID_STEP; local sy=y+55.4
    local a=Hover("favligne_plus",row.ligne)
    local bx,by,size=HoverRect(x,sy,GRID_SIZE,GRID_SIZE,a)
    COL_PLUS_FOND.a=60+a*70
    Image("ark_jutsu_mainslot",bx,by,size,size,COL_PLUS_FOND)
    COL_CREME.a=170+a*85
    Signe(bx+size/2,by+size/2,26,4,true,a>0.01 and gold or COL_CREME)
    if row.vide then Text(TXT_LIGNE_VIDE,"ArkCombatNewSmall",x+GRID_STEP+4,sy+GRID_SIZE/2,muted) end
end
--- Pastille du coin d'une technique : « + » (pas en favori) ; etoile (favori), « − » rouge au survol.
--- Rond noir du menu, cerne teinte : or au survol du « + », rouge au survol du « − ».
local function Pastille(key,bx,by,size,amount,favori)
    local hb=Hover("favorite",key)
    if favori and hb<0.3 then Image("ark_jutsu_fav_hover",bx+size-16,by,17.8,16.7) return end
    local cx,cy=bx+size-9,by+8
    Image("ark_jutsu_mainslot",cx-10,cy-10,20,20,hb>0.01 and (favori and COL_DANGER or gold) or COL_PASTILLE)
    local col
    if hb>0.01 then col=favori and COL_DANGER or gold
    elseif U.ajoutLigne then col=gold
    else COL_CREME.a=150+amount*105; col=COL_CREME end
    Signe(cx,cy,10,2,not favori,col)
end
--- Liste « Ajouter à la ligne » (ouverte par la pastille), dessinee par-dessus tout.
local function PeindreChoix()
    local c=U.choix
    if not c then return end
    local _,lines=D.Favorites()
    local px,py,pw,ph=ox+c.x*scale,oy+c.y*scale,c.w*scale,c.h*scale
    surface.SetDrawColor(COL_POP_FOND); surface.DrawRect(px,py,pw,ph)
    surface.SetDrawColor(COL_POP_BORD); surface.DrawOutlinedRect(px,py,pw,ph,math.max(1,math.Round(scale)))
    Text(c.titre,"ArkCombatNewSmall",c.x+10,c.y+CHOIX_TITRE/2+1,muted)
    local actuelle=PositionFavori(c.key)
    for i=1,c.n+(c.nouvelle and 1 or 0) do
        local ey=c.y+CHOIX_TITRE+(i-1)*CHOIX_H
        local nouvelle=i>c.n
        local a=nouvelle and Hover("choix_nouvelle") or Hover("choix",i)
        if a>0.01 then Image("ark_jutsu_fondjaune",c.x+4,ey+1,c.w-8,CHOIX_H-2) end
        COL_CREME.a=255
        local col=a>0.01 and ink or (i==actuelle and gold or (nouvelle and COL_CREME or white))
        Text(nouvelle and "+ Nouvelle ligne" or (lines[i] and lines[i].name or ""),"ArkCombatNewSmall",c.x+14,ey+CHOIX_H/2,col)
    end
end
local function Paint()
    Image("ark_jutsu_background",0,0,1241,773)
    local tx=30
    for _,tab in ipairs(design.tabs) do
        local h=26.36*tab.hf; local w=h*tab.nw/tab.nh
        if U.page==tab.key then Image("ark_jutsu_fondjaune",tx-w*.06,29,w*1.12,34) end
        local bx,by,bw,bh=HoverRect(tx,33+(26.36-h)/2,w,h,Hover("tab",tab.key))
        Image(tab.mat,bx,by,bw,bh,U.page==tab.key and white or muted)
        tx=tx+w+40.56
    end
    Image("ark_jutsu_jutsutxt",49.64,129.8,162.5,65)
    Image("ark_jutsu_coche",221,154,16.7,16.7,white)
    if U.learnedOnly then
        surface.SetDrawColor(white); surface.DrawRect(ox+224*scale,oy+157*scale,10.7*scale,10.7*scale)
    end
    Text("Masquer les non-appris","ArkCombatNewCheck",243,162.35,Color(244,246,251,230))
    local ex,ey,ew,eh=HoverRect(1180.5,123.5,26,26,Hover("close"))
    Image("ark_jutsu_exit",ex,ey,ew,eh)
    if U.ajoutLigne then
        Text(U.banniere or "","ArkCombatNewSmall",FAV_NOUVELLE.x-12,124.5,gold,TEXT_ALIGN_RIGHT)
        BoutonJaune("favtermine","TERMINÉ")
    elseif U.page=="fav" and U.nbLignes<FavLimite("lignes",12) then BoutonJaune("favnouvelle","+ NOUVELLE LIGNE") end
    Image("ark_jutsu_text",34,223.7,354,503.3)
    Image("ark_jutsu_jutsumain",113,249,181,181)
    if U.selected then Icon(U.selected,120,256,167) end
    if U.selected then
        local fit=math.min(1,283.3*scale/math.max(1,U.titleWidth or 1))
        RotatedText(213.8,452,-1.58,function(px,py)
            draw.SimpleText(U.cardTitle or "","ArkCombatNewCardTitle",px,py,ink,TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP)
        end,fit)
        if not U.showStats then
            render.SetScissorRect(ox+68*scale,oy+498*scale,ox+369*scale,oy+643*scale,true)
            RotatedText(218.65,501,-1.76,function(px,py)
                for i,line in ipairs(U.descriptionLines or {}) do
                    local y=((i-1)*22-(U.descriptionScroll or 0))*scale
                    if y>=-22*scale and y<140*scale then
                        for _,glyph in ipairs(line) do
                            draw.SimpleText(glyph.text,"ArkCombatNewDescription",px+glyph.x-line.width/2,py+y,glyph.text:match("[%d%%]") and Color(155,49,16) or ink,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
                        end
                    end
                end
            end)
            render.SetScissorRect(0,0,0,0,false)
            if (U.descriptionMaxScroll or 0)>0 then Text("↕","ArkCombatNewSmall",361,622,ink) end
        end
        Image("ark_jutsu_lvlback",179.3,645,96.6,23.1)
        for i=1,math.min(U.level,5) do
            local pos=levelPositions[i]; Image("ark_jutsu_lvl",pos[1],pos[2],17.7,17.7)
        end
        Text("‹","ArkCombatNewTitle",150,665,ink,TEXT_ALIGN_CENTER)
        Text("›","ArkCombatNewTitle",290,665,ink,TEXT_ALIGN_CENTER)
        Text("Niveau "..U.level,"ArkCombatNewTitle",223,677,gold,TEXT_ALIGN_CENTER)
    else
        Text("Choisissez une technique","ArkCombatNewSmall",215,668,ink,TEXT_ALIGN_CENTER)
    end
    local favorites=D.Favorites()
    local first=math.max(1,math.floor(U.scroll/ROW_HEIGHT)+1)
    local last=math.min(#U.rows,math.ceil((U.scroll+448.3)/ROW_HEIGHT))
    DECOUPE_GRILLE[1],DECOUPE_GRILLE[2]=ox+421.9*scale,oy+154.6*scale
    DECOUPE_GRILLE[3],DECOUPE_GRILLE[4]=ox+1123*scale,oy+602.9*scale
    render.SetScissorRect(DECOUPE_GRILLE[1],DECOUPE_GRILLE[2],DECOUPE_GRILLE[3],DECOUPE_GRILLE[4],true)
    for r=first,last do
        local row=U.rows[r]; local y=154.6+(r-1)*ROW_HEIGHT-U.scroll
        if row.label then
            local g=row.label
            if g.lab then Image(g.lab,437.7,y+6.4,g.w,g.h or 51)
            elseif row.ligne then EnteteLigne(row,y)
            else Text(g.name or g.key,"ArkCombatNewTitle",438,y+29) end
        end
        for i=1,GRID_COLUMNS do
            local x=440.96+(i-1)*GRID_STEP; local sy=y+55.4; local key=row.items[i]
            -- ligne de favoris : ses techniques et sa case « + », sans ronds vides derriere
            if row.plus==i then CasePlus(row,y)
            elseif key or not row.ligne then
                local amount=key and math.max(Hover("item",key),Hover("favorite",key),U.selected==key and 0.65 or 0) or 0
                local bx,by,size=HoverRect(x,sy,GRID_SIZE,GRID_SIZE,amount)
                Image("ark_jutsu_mainslot",bx,by,size,size,key and U.selected==key and gold or Color(255,255,255,100+amount*65))
                if key then
                    local learned=(tonumber(U.learned[key]) or 0)>0
                    local reste,fin,cle
                    if learned then reste,fin,cle=Recharge(key) end
                    Icon(key,bx+6,by+6,size-12,learned and (reste and COL_ICONE_CD or white) or COL_NON_APPRIS)
                    if reste then VoileRecharge(bx+6,by+6,size-12,reste,fin,cle,"ArkCombatNewTitle",DECOUPE_GRILLE) end
                    if U.selected==key then
                        surface.SetDrawColor(gold)
                        surface.DrawRect(ox+(bx+size*.25)*scale,oy+(by+size+2)*scale,size*.5*scale,2*scale)
                    end
                    Pastille(key,bx,by,size,amount,favorites[key])
                    DrawRank(key,bx+1,by-3)
                end
            end
        end
    end
    render.SetScissorRect(0,0,0,0,false)
    if search and #U.rows==0 and requeteMots[1] then
        Text("Aucune technique ne correspond.","ArkCombatNewTitle",772,300,muted,TEXT_ALIGN_CENTER)
    end
    if U.scroll<(U.maxScroll or 0)-1 then
        local gradient=Mat("vgui/gradient-u")
        if gradient then
            surface.SetMaterial(gradient); surface.SetDrawColor(0,0,0,230)
            surface.DrawTexturedRectRotated(ox+772.45*scale,oy+540.18*scale,701.1*scale,125.52*scale,180)
        end
    end
    Image("ark_jutsu_scrollback",1136.2,208.8,13.4,374.2)
    Image("ark_jutsu_scrolltop",1137.4,208.8+306.2*(U.maxScroll>0 and U.scroll/U.maxScroll or 0),11,68)
    for i=1,6 do
        local x=439+(i-1)*113; local slot=i+DeckOffset()
        local selected=C.EquippedJutsus[slot] and C.EquippedJutsus[slot]==U.selected
        local amount=math.max(Hover("deck",slot),selected and 0.65 or 0)
        local bx,by,size=HoverRect(x,645,85,85,amount)
        Image("ark_jutsu_secondslot",bx,by,size,size,selected and gold or Color(255,255,255,148+amount*70))
        -- une barre : la touche du joueur (celle qui pose la technique survolee) ; deux barres : le numero du slot
        Text(BARRE2.Active() and tostring(slot) or ToucheLibelle(i),"ArkCombatNewDeckNum",x+42.5,641,white,TEXT_ALIGN_CENTER)
        local key=C.EquippedJutsus[slot]
        if key then
            local reste,fin,cle=Recharge(key)
            Icon(key,bx+10,by+10,size-20,reste and COL_ICONE_CD or nil)
            if reste then VoileRecharge(bx+10,by+10,size-20,reste,fin,cle,"ArkCombatNewTitle") end
        end
    end
    if MED.Visible() then
        Text("MÉDICAL","ArkCombatNewSmall",MED_X+MED_TAILLE/2,MED_Y[1]-26,gold,TEXT_ALIGN_CENTER)
        for k=1,2 do
            local slot=MED.PREMIER+k-1
            local key=C.EquippedJutsus[slot]
            local selected=key and key==U.selected
            local amount=math.max(Hover("deck",slot),selected and 0.65 or 0)
            local bx,by,size=HoverRect(MED_X,MED_Y[k],MED_TAILLE,MED_TAILLE,amount)
            COL_MED.a=148+amount*70
            Image("ark_jutsu_secondslot",bx,by,size,size,selected and gold or COL_MED)
            Text(ToucheLibelle(MED.PREMIER+k-1),"ArkCombatNewCheck",MED_X+MED_TAILLE/2,MED_Y[k]-7,white,TEXT_ALIGN_CENTER)
            if key then
                local reste,fin,cle=Recharge(key)
                Icon(key,bx+7,by+7,size-14,reste and COL_ICONE_CD or nil)
                if reste then VoileRecharge(bx+7,by+7,size-14,reste,fin,cle,"ArkCombatNewCheck") end
            end
        end
    end
    -- « Changer de deck » : seulement quand la seconde barre est allumee.
    if BARRE2.Active() then
        for _,row in ipairs(U.deckLabels or {}) do
            for _,glyph in ipairs(row.line) do
                draw.SimpleText(glyph.text,row.font,ox+(1120*scale)+glyph.x,oy+(row.y-Hover("bar")*2)*scale,row.col,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
            end
        end
        -- Deux fleches opposees, comme sous le libelle dans la maquette.
        surface.SetDrawColor(white)
        for offset=0,1 do
            local function Line(x1,y1,x2,y2)
                surface.DrawLine(ox+x1*scale,oy+(y1+offset)*scale,ox+x2*scale,oy+(y2+offset)*scale)
            end
            Line(1136,697,1173,697); Line(1173,697,1163,690); Line(1173,697,1163,704)
            Line(1170,710,1133,710); Line(1133,710,1143,703); Line(1133,710,1143,717)
        end
    end
    if U.notice then Text(U.notice,"ArkCombatNewSmall",439,752,muted)
    elseif U.avis and RealTime()<(U.avisFin or 0) then Text(U.avis,"ArkCombatNewSmall",439,752,gold)
    elseif U.indiceFav then Text(U.indiceFav,"ArkCombatNewSmall",439,752,muted)
    elseif U.indiceTouche then Text(INDICE_TOUCHE,"ArkCombatNewSmall",439,752,muted)
    elseif U.ajoutLigne then Text(U.aideAjout or "","ArkCombatNewSmall",439,752,gold) end
    if U.drag and U.drag.moved then local x,y=Point(); Icon(U.drag.key,x-28,y-28,56) end
    PeindreChoix()
end
function U.Close(remove)
    if not IsValid(frame) then return end
    local wasVisible=frame:IsVisible()
    if input.IsKeyDown(KEY_ESCAPE) and ARK_MENU then ARK_MENU.EscapeConsumedUntil=RealTime()+0.25 end
    frame:MouseCapture(false); U.drag=nil; U.scrolling=nil; U.arme=nil
    if U.renomme then FermerRenommer(true) end
    U.choix=nil; U.confirmSuppr=nil; U.renommerApres=nil; U.ajoutLigne=nil; U.banniere=nil; U.aideAjout=nil
    if IsValid(search) and search:HasFocus() then search:KillFocus() end
    if IsValid(U.dialog) then U.dialog:Remove() end
    frame:SetVisible(false); frame:SetMouseInputEnabled(false); frame:SetKeyboardInputEnabled(false)
    if ARK_MENU and ARK_MENU.Current==frame then ARK_MENU.Current=nil end
    gui.EnableScreenClicker(false)
    if wasVisible then net.Start("ArkCombat_CloseMenu") net.SendToServer() end
    if remove then frame:Remove(); frame=nil; search=nil; effacer=nil; renommer=nil elseif wasVisible then Sound("menu_close") end
end
function U.ReceiveSlots(slots) S.Receive(slots) end
function U.IsOpen() return IsValid(frame) and frame:IsVisible() end
--- Echelle, polices et libelles a la taille de l'ecran. CreateFont est lent (une vingtaine de polices) : fait
--- une fois en fond apres le chargement (plus bas), l'ouverture ne le refait qu'au changement de resolution.
local function PreparerPolices()
    local pw=math.min(ScrW()*.6432,ScrH()*.7122*(1241/773))
    scale=pw/1241; ox=(ScrW()-pw)/2; oy=(ScrH()-773*scale)/2
    if fontsScale~=scale then
        fontsScale=scale
        for _,v in ipairs({{"Check","JANSINA",18},{"DeckNum","JANSINA",24},{"Changer","JANSINA",24},{"ChangerSub","JANSINA",14},{"Title","JANSINA",25},{"CardTitle","JANSINA",36},{"Description","JANSINA",20},{"Body","Tahoma",16},{"Small","Tahoma",13}}) do
            surface.CreateFont("ArkCombatNew"..v[1],{font=v[2],size=math.max(9,math.Round(v[3]*scale)),weight=400,extended=true,antialias=true})
        end
        for rank,color in pairs(rankColors) do
            local font="ArkCombatNewRank"..rank
            local size=#rank>=4 and 20 or (#rank==3 and 23 or (#rank==2 and 26 or 30))
            surface.CreateFont(font,{font="JANSINA",size=math.max(9,math.Round(size*scale)),weight=800,italic=true,extended=true,antialias=true})
            rankStyles[rank]={font=font,color=color,
                light=Color(math.min(255,color.r+85),math.min(255,color.g+85),math.min(255,color.b+85)),
                dark=Color(math.floor(color.r*.48),math.floor(color.g*.48),math.floor(color.b*.48))}
        end
    end
    if U.deckLabelsScale~=scale then
        U.deckLabelsScale=scale
        U.deckLabels={
            {line=GlyphLine("CHANGER","ArkCombatNewChanger",-1.2*scale),font="ArkCombatNewChanger",y=649,col=white},
            {line=GlyphLine("DE DECK","ArkCombatNewChangerSub",5.46*scale),font="ArkCombatNewChangerSub",y=675,col=Color(255,255,255,161)}
        }
    end
end
function U.Open()
    if IsValid(frame) and frame:IsVisible() then return end
    if not ARK_CLIENT_CONTEXT or not ARK_CLIENT_CONTEXT.AllowUI() then return end
    if ARK_MENU and ARK_MENU.Locked and ARK_MENU:IsAnyOpen() then return end
    PreparerPolices()
    -- donnees fraiches a chaque ouverture : la fiche est refaite une fois (voir U.Select)
    U.versionFiche=(U.versionFiche or 0)+1
    if not IsValid(frame) then
        -- EditablePanel, pas DPanel (02/12/2026, « on ne peut meme pas cliquer dedans ») : sous un simple Panel, un
        -- champ texte n'obtient jamais le focus clavier. Meme racine que l'inventaire, dont la recherche marche.
        frame=vgui.Create("EditablePanel"); frame.ArkMenuAction="combat_menu"; frame.Close=function() U.Close() end
        frame.NoOpenFade=true; frame.NoCloseFade=true
        frame.Paint=function()
            local ok,err=xpcall(Paint,debug.traceback)
            render.SetScissorRect(0,0,0,0,false)
            if not ok and not U.paintError then U.paintError=true; ErrorNoHalt("[ARK Combat] "..err.."\n") end
        end
        frame.OnMousePressed=function(self,button)
            if search then RendreClavier() end   -- clic hors de la barre : le clavier revient au jeu
            if U.renomme then FermerRenommer(true) end   -- clic hors du nom : le nom tape est garde
            local x,y=Point(); local kind,id=Hit(x,y)
            if button==MOUSE_RIGHT then Act(kind,id,true) return end
            if button~=MOUSE_LEFT then return end
            if kind=="scroll" then U.scrolling=true; self:MouseCapture(true) return end
            local key=kind=="item" and id or kind=="deck" and C.EquippedJutsus[id]
            if key then U.drag={key=key,from=kind=="deck" and id or nil,x=x,y=y,kind=kind,id=id}; self:MouseCapture(true)
            else Act(kind,id) end
        end
        frame.OnMouseReleased=function(self,button)
            if button~=MOUSE_LEFT then return end
            self:MouseCapture(false); U.scrolling=nil
            local drag=U.drag; U.drag=nil
            if not drag then return end
            local x,y=Point(); local kind,id=Hit(x,y)
            if drag.moved then
                U.arme=nil
                local changed
                -- un echange renvoie aussi la technique du slot vise vers le slot de depart
                local refus=kind=="deck" and (Refus(id,drag.key) or (drag.from and Refus(drag.from,C.EquippedJutsus[id])))
                if refus then U.notice=refus
                elseif kind=="deck" then changed=S.Put(id,drag.key,drag.from)
                elseif drag.from then changed=S.Put(drag.from,nil)
                elseif U.page=="fav" and drag.kind=="item" and D.InsertFavorite then
                    -- onglet Favoris : posee sur une autre, elle se range devant ; sur un « + », au bout de sa ligne
                    if (kind=="item" or kind=="favorite") and id~=drag.key then
                        local li,pos=PositionFavori(id)
                        if li then D.InsertFavorite(drag.key,li,pos); U.dirty=true; changed=true end
                    elseif kind=="favligne_plus" then D.InsertFavorite(drag.key,id); U.dirty=true; changed=true end
                end
                if changed then Sound("select_confirm") end
            else Act(drag.kind,drag.id) end
        end
        frame.OnMouseWheeled=function(_,delta)
            U.choix=nil
            if U.renomme then FermerRenommer(true) end
            local x,y=Point()
            if U.selected and not U.showStats and Inside(x,y,68,498,301,145) then
                U.descriptionScroll=math.Clamp((U.descriptionScroll or 0)-delta*24,0,U.descriptionMaxScroll or 0); return true
            end
            if Inside(x,y,421,154,750,449) then U.scroll=math.Clamp(U.scroll-delta*48,0,U.maxScroll or 0) return true end
        end
        frame.Think=function(self)
            -- Toute ecriture de la barre remplace la table (cl_combat_slots.lua) :
            -- comparer la reference suffit, sans rien allouer.
            if C.EquippedJutsus~=U.equipesVus then U.dirty=true end
            if U.dirty then U.Rebuild(); if U.selected then U.Select(U.selected,U.level) end end
            -- ligne creee par « + NOUVELLE LIGNE » : son nom s'ouvre a la saisie, une fois la grille refaite
            if U.renommerApres then local i=U.renommerApres; U.renommerApres=nil; OuvrirRenommer(i) end
            if U.renomme then PlacerRenommer() end
            if U.confirmSuppr and RealTime()>U.confirmSuppr.fin then U.confirmSuppr=nil end
            local x,y=Point()
            if U.drag and (math.abs(x-U.drag.x)>5 or math.abs(y-U.drag.y)>5) then U.drag.moved=true end
            if U.scrolling then U.scroll=math.Clamp((y-208.8-34)/306.2,0,1)*(U.maxScroll or 0) end
            local kind,id=Hit(x,y); self:SetCursor(kind and "hand" or "arrow")
            local now=RealTime()
            local dt=math.Clamp(now-(U.hoverTime or now),0,.05); U.hoverTime=now
            local target=kind and not IsValid(U.dialog) and not U.drag and kind..":"..tostring(id or "") or nil
            if target then hoverAmounts[target]=hoverAmounts[target] or 0 end
            if target~=U.hoverTarget and target and now>=(U.nextHoverSound or 0) then
                Sound("hover_button"); U.nextHoverSound=now+0.12
            end
            U.hoverTarget=target
            -- survol d'une technique + touche d'un slot : elle y prend place
            TouchesDeSlot(kind,id)
            U.indiceTouche=not U.drag and (kind=="item" or (kind=="deck" and C.EquippedJutsus[id]~=nil))
            U.indiceFav=not U.drag and kind and IndiceFavori(kind,id) or nil
            local blend=1-math.exp(-22*dt)
            for k,value in pairs(hoverAmounts) do
                value=value+((k==target and 1 or 0)-value)*blend
                if k~=target and value<.005 then hoverAmounts[k]=nil else hoverAmounts[k]=value end
            end
            -- Echap pendant la saisie efface la recherche et rend le clavier sans fermer ; le suivant ferme.
            if input.IsKeyDown(KEY_ESCAPE) then
                if IsValid(search) and search:HasFocus() then
                    EffacerRecherche(); RendreClavier(); U.echapRecherche=true; gui.HideGameUI()
                    if ARK_MENU then ARK_MENU.EscapeConsumedUntil=RealTime()+0.25 end
                elseif U.renomme or U.choix then
                    -- Echap pendant un renommage ou avec la liste des lignes ouverte : on l'annule, sans fermer
                    if U.renomme then FermerRenommer(false) end
                    U.choix=nil; U.echapRecherche=true; gui.HideGameUI()
                    if ARK_MENU then ARK_MENU.EscapeConsumedUntil=RealTime()+0.25 end
                elseif not U.echapRecherche then U.Close(); gui.HideGameUI() end
            elseif U.echapRecherche then U.echapRecherche=nil end
            local cid=LocalPlayer():GetNWInt("CharacterId",0)
            if cid~=U.character then U.Close(); U.selected=nil; U.dirty=true end
        end
        detail=vgui.Create("DScrollPanel",frame)
        detail:GetVBar():SetWide(4); detail.Paint=function() end
    end
    U.paintError=nil
    frame:SetSize(ScrW(),ScrH()); frame:SetPos(0,0)
    detail:SetPos(ox+77*scale,oy+547*scale); detail:SetSize(283.3*scale,96*scale)
    detail:SetVisible(U.selected~=nil and U.showStats==true)
    local character=LocalPlayer():GetNWInt("CharacterId",0)
    if U.character~=character then
        U.selected=nil; U.query=""; U.scroll=0; detail:Clear()
        if IsValid(search) then search:SetText("") end
    end
    U.character=character
    SyncRecherche(); PlacerRecherche()
    D.LoadFavorites(); U.dirty=true; U.autoSelect=true; U.maxScroll=U.maxScroll or 0; U.notice=nil
    -- touche de slot tenue a l'ouverture : rien tant qu'elle n'est pas relachee
    for _,pos in ipairs(POSITIONS_TOUCHES) do touchesBas[pos]=true end
    U.indiceTouche=nil
    frame:SetVisible(true); frame:MakePopup(); frame:SetKeyboardInputEnabled(false)
    frame:SetMouseInputEnabled(true)
    if ARK_MENU and not ARK_MENU:Set(frame) then U.Close() return end
    gui.EnableScreenClicker(false)
    -- ouvert sans attendre le serveur : il est prevenu apres coup, et referme s'il refuse (sv_combat_menu.lua)
    net.Start("ArkCombat_OpenMenu") net.SendToServer()
    -- Le panneau existe avant de construire le catalogue ; les icones des techniques apprises sont chargees en
    -- fond des la synchro (PrechaufferIcones), les autres au fil de l'affichage.
    D.RequestSync()
    if not S.Ready() and (U.nextRequest or 0)<RealTime() then
        U.nextRequest=RealTime()+5; net.Start("ArkCombat_RequestSlots"); net.SendToServer()
    end
    Sound("menu_open")
end
--- Icones des techniques apprises et posees mises en file des la synchro : chargees en fond (une par image),
--- elles sont pretes quand le menu s'ouvre. Seulement ce qu'on possede, jamais tout l'arbre.
local function PrechaufferIcones()
    if not ARK_JutsuIconPath then return end
    local cat=D.Catalogue(); local appris=D.Learned()
    if not istable(cat) then return end
    local function Une(key)
        local d=cat[key]; local p=d and d.icon
        if isstring(p) and p~="" then Mat(ARK_JutsuIconPath(p),nil,true) end
    end
    for key,niv in pairs(appris or {}) do if (tonumber(niv) or 0)>0 then Une(key) end end
    for i=1,MED.MAX do local k=C.EquippedJutsus and C.EquippedJutsus[i]; if k then Une(k) end end
end
hook.Add("Ark_JutsusUpdated","ArkCombat_InterfaceActualiser",function()
    U.dirty=true; U.versionFiche=(U.versionFiche or 0)+1
    PrechaufferIcones()
end)
-- Polices pretes avant la premiere ouverture (CreateFont est lent) : une fois, en fond, apres le chargement.
hook.Add("InitPostEntity","ArkCombat_InterfacePolices",function()
    timer.Simple(3,function() if not U.IsOpen() then PreparerPolices() end end)
end)
-- Le menu Echap du serveur ferme le panneau courant : pendant la saisie, il ne prend que le clavier.
hook.Add("ARK_EscapeCapture","ArkCombat_RechercheEchap",function()
    if IsValid(search) and search:HasFocus() then EffacerRecherche(); RendreClavier(); U.echapRecherche=true; return true end
    if U.renomme or U.choix then
        if U.renomme then FermerRenommer(false) end
        U.choix=nil; U.echapRecherche=true; return true
    end
end)
hook.Add("ArkCombat_SaveFailed","ArkCombat_InterfaceErreur",function() U.notice="Enregistrement non confirmé. Barre restaurée, réessayez après synchronisation." end)
hook.Add("OnScreenSizeChanged","ArkCombat_InterfaceResolution",function() U.Close(true) end)
concommand.Add("ark_jutsu",function() if IsValid(frame) and frame:IsVisible() then U.Close() else C.OpenMenu() end end)
-- Les touches et ordres serveur existants appellent toujours ARK_COMBAT.OpenMenu.
for _,name in ipairs({"background","text","jutsumain","mainslot","secondslot","exit","jutsutxt","coche","scrollback","scrolltop","fondjaune","fav_hover","fav_unhover"}) do
    local asset="ark_jutsu_"..name; Mat("ark_jutsu/"..asset..".png",smoothedImages[asset])
end
for _,tab in ipairs(design.tabs) do Mat("ark_jutsu/"..tab.mat..".png",true) end

Mat("vgui/gradient-u")

