-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/cl_diffusion.lua
-- Diffusion modulaire : cartes, montage pas à pas, levage depuis le sol, côté opposé et réglages.
-- Le guide propose et dessine. Chaque étape est revérifiée par le serveur.
local S=LP_Sono
local ui=S.SceneUI
local text,button,image=ui.text,ui.button,ui.image
local U=S.UI
local ink,panel,rail=U.bg,U.panel,U.rail
local mint,ice,muted,amber,red=U.primary,U.white,U.soft,U.gold,U.danger
if IsValid(S.DiffWindow) then S.DiffWindow:Remove() end
if S.ClearDiffGhosts then S.ClearDiffGhosts() end
local window
local d            -- montage en cours : phase sol, mat, hauteur, tete, lien, test, point, oppose, deplacer
local choice={cfg=nil,k=nil,n=3,p=2,mode=nil,kit=true}
local stock,stockAt={},0
S.DiffActive=nil
local function send(op,...)
    local a={...}
    for i=1,#a do a[i]=tostring(a[i]) end
    RunConsoleCommand("lp_sono_diff",op,unpack(a))
end
local function notify(t,bad) notification.AddLegacy(t,bad and NOTIFY_ERROR or NOTIFY_GENERIC,4) end
local closedAt=0
local function shut()
    if IsValid(window) then window:Remove() closedAt=RealTime() end
    window,S.DiffWindow=nil,nil
end
local function frame(w,h,title,sub)
    if IsValid(window) then window:Remove() end
    local f=vgui.Create("DFrame")
    window,S.DiffWindow=f,f
    w=math.min(w,ScrW()-16)
    local height=math.min(h,ScrH()-16)
    f:SetSize(w,height) f:Center() f:SetTitle("") f:ShowCloseButton(false) f:MakePopup()
    if h>height then
        f.Paint=function(_,a,b) U.shell(a,b) end
        local scroll=vgui.Create("DScrollPanel",f)
        scroll:SetPos(0,0) scroll:SetSize(w,height)
        U.scroll(scroll)
        f=vgui.Create("DPanel",scroll)
        w=w-12
        f:SetSize(w,h)
    end
    f.Paint=function(_,a,b)
        U.shell(a,b)
        U.header(title,sub,a,155)
        if f.Body then f.Body(a,b) end
    end
    button(f,w-48,11,34,30,"X",shut)
    return f,w,h
end
local function kw(n) return string.format("%.1f kW",n/1000) end
local function modes()
    local p,list=LocalPlayer(),{}
    if S.Staff(p,"spawn") then list[1]={"admin","Admin"} end
    if S.Tech(p) then for _,m in ipairs({{"rent","Louer"},{"stock","Mon stock"},{"firm","Stock entreprise"},{"buy","Acheter"}}) do list[#list+1]=m end end
    return list
end
local function devices() return ents.FindByClass("lp_sono_*") end
-- Éléments de cette configuration déjà posés et libres.
local function available(cfg,k)
    local id=cfg.base or (cfg.type=="pile" and cfg.items[k])
    if not id then return 0 end
    local n=0
    for _,e in ipairs(devices()) do
        if e.LPProduct==id and S.Access(LocalPlayer(),e) and e:GetNWString("lp_hook_mat","")=="" and e:GetNWString("lp_hook_dessus","")==""
            and e:GetNWInt("lp_diff_base",0)==0 and e:GetPos():DistToSqr(LocalPlayer():EyePos())<900^2 then n=n+1 end
    end
    return n
end
local function points(n)
    local c=0
    for _,t in ipairs(devices()) do
        local module=S.SceneModules[t.LPProduct]
        if module and module.a and t:GetPos():DistToSqr(LocalPlayer():EyePos())<1600^2 then
            for _,a in ipairs(module.a) do
                if (S.DiffCapacity[a[4]] or 0)>=n and (a[4]=="pa" or a[3][3]==180) and t:GetNWString("lp_hook_"..a[1],"")=="" then c=c+1 end
            end
        end
    end
    return c
end
local function extent(cfg,k,n,p)
    local x0,y0,x1,y1,z1=1e9,1e9,-1e9,-1e9,0
    local function add(lo,hi,x,y,z) x0,y0,x1,y1,z1=math.min(x0,lo[1]+x),math.min(y0,lo[2]+y),math.max(x1,hi[1]+x),math.max(y1,hi[2]+y),math.max(z1,hi[3]+z) end
    local function piece(id,x,y,z)
        if S.DiffProducts[id] then local m=S.DiffModels[S.DiffName(id,{h=2,p=p,s=1})] add(m.lo,m.hi,x,y,z)
        else local g=S.GuideSizes[id] add({-g[2],-g[1]},{g[2],g[1],g[3]},x,y,z) end
    end
    for _,r in ipairs(S.DiffLayout(cfg,k,n)) do piece(r[1],r[2],r[3],r[4]) end
    if cfg.base then local m=S.DiffMast[cfg.base] piece(cfg.items[k],m[1],m[2],m[3]) end
    return math.ceil(y1-y0),math.ceil(x1-x0),math.ceil(z1)
end

-- ------------------------------------------------------- Aperçu latéral
local shapes={}
local function profileOf(id,p)
    local name=S.DiffName(id,{p=p})
    if shapes[name] then return shapes[name] end
    local m,list=S.DiffModels[name],{}
    for i,b in ipairs(m.boites) do
        local a=math.rad(b[3])
        local c,s=math.cos(a),math.sin(a)
        local function at(x,z) return {b[1]+x*c+z*s,b[2]-x*s+z*c} end
        list[i]={at(-19,-1),at(2.2,0),at(2.2,-15.4),at(-19,-14),aim={c,-s},mid=at(2.2,-7.7)}
    end
    shapes[name]={list=list,m=m}
    return shapes[name]
end
-- Profil de la grappe, public à droite, avec l'axe de chaque boîte.
local function side(id,p,x,y,w,h)
    draw.RoundedBox(6,x,y,w,h,panel)
    local shape=profileOf(id,p)
    local m=shape.m
    local k=math.min((h-34)/(m.leve+4),(w*.5)/60)
    local ox,oz=x+w*.34,y+14+m.leve*k
    local function px(q) return ox+q[1]*k,oz-q[2]*k end
    surface.SetDrawColor(46,58,81) surface.DrawRect(ox-w*.18,y+8,w*.36,4)
    surface.SetDrawColor(178,193,218)
    for _,e in ipairs({-10,10}) do
        local a,b=px({0,m.leve}) local c,f=px({e,m.leve-13})
        surface.DrawLine(a,b,c,f)
    end
    for i,b in ipairs(shape.list) do
        local ax,ay=px(b.mid)
        local len=w*.52
        surface.SetDrawColor(82,237,203,i==1 and 230 or i==#shape.list and 230 or 90)
        surface.DrawLine(ax,ay,ax+b.aim[1]*len,ay-b.aim[2]*len)
        local poly={}
        for j=1,4 do local u,v=px(b[j]) poly[j]={x=u,y=v} end
        draw.NoTexture()
        surface.SetDrawColor(241,246,255) surface.DrawPoly(poly)
    end
    local t=m.arc
    text("Fond de salle "..math.Round(t[1]).."°     Premiers rangs "..math.Round(t[2]).."°",x+10,y+h-18,muted,"DermaDefault")
end

-- ------------------------------------------------------------- Cartes
local menu,detail,options,settings
local function lookedAt()
    local e=LocalPlayer():GetEyeTrace().Entity
    if IsValid(e) and e.LPDevice then
        if S.DiffProducts[e.LPProduct] then return e end
        if e.LPKind=="sub" then
            for _,o in ipairs(devices()) do if S.DiffProducts[o.LPProduct] and S.DiffRoot(o)==e then return o end end
        end
    end
    local best,found=.02
    for _,o in ipairs(devices()) do      -- grappe hors de portée de main : visée approchée
        if S.DiffProducts[o.LPProduct] then
            local dir=S.SoundOrigin(o)-LocalPlayer():EyePos()
            local off=1-dir:GetNormalized():Dot(LocalPlayer():GetAimVector())
            if dir:Length()<S.SceneReach and off<best then best,found=off,o end
        end
    end
    return found
end
local kitFamily
local kitTabs={"Tous","Sur caisson","Sur trépied","Au sol","Suspendue"}
menu=function()
    if stockAt<RealTime() then send("stock") stockAt=RealTime()+3 end
    local target=lookedAt()
    local kits={}
    for _,config in ipairs(S.DiffConfigs) do
        if not kitFamily or config.family==kitFamily then kits[#kits+1]=config end
    end
    local columns=ScrW()>=852 and 4 or ScrW()>=635 and 3 or 2
    local ch=186
    local f,w,h=frame(1000,156+math.ceil(#kits/columns)*ch,"Kits audio","Choisir un kit et l’adapter à l’espace")
    button(f,w-150,11,94,30,"Accueil",function() shut() S.SetupHome() end)
    local tabWidth=(w-32-6*(#kitTabs-1))/#kitTabs
    for i,name in ipairs(kitTabs) do
        local family=i>1 and name or nil
        button(f,16+(i-1)*(tabWidth+6),62,tabWidth,29,name,function()
            if kitFamily~=family then kitFamily=family menu() end
        end,function() return kitFamily==family end)
    end
    local cw=math.floor((w-32-10*(columns-1))/columns)
    local ih=ch-74
    for i,row in ipairs(kits) do
        local c=row
        local id=c.items[c.default]
        local cost=S.DiffCost(S.DiffItems(c,c.default,3),"rent")
        local here=c.type=="suspendu" and points(S.DiffProducts[id].n) or available(c,c.default)
        local blocked=c.type=="suspendu" and here==0
        local x,y=16+((i-1)%columns)*(cw+10),100+math.floor((i-1)/columns)*ch
        local b=vgui.Create("DButton",f)
        b.lpCaption=c.title
        b:SetPos(x,y) b:SetSize(cw,ch-8) b:SetText("")
        b:SetTooltip(blocked and "Installez un pont ou une tour avec un point d’accroche compatible." or c.use)
        b.Paint=function(self,a,q)
            U.tile(self,a,q,false)
            image("diff_"..c.id,5,5,a-10,ih-6)
            text(U.fit(c.title,"LP.Button",a-18),9,ih+1,blocked and muted or ice)
            text("Louer · "..cost.." €",9,ih+21,mint,"LP.Note")
            local mine=0
            for _,item in ipairs(S.DiffItems(c,c.default,3)) do mine=mine+math.min(1,stock[item] or 0) end
            local status=blocked and "Accroche nécessaire" or c.type=="suspendu" and here.." accroche(s) compatible(s)" or
                here>0 and here.." caisson(s) sur place" or mine>0 and "Disponible en stock" or c.family
            text(U.fit(status,"LP.Note",a-18),9,ih+40,blocked and amber or muted,"LP.Note")
        end
        b.DoClick=function()
            if blocked then return notify("Montez d'abord un pont ou une tour avec point d'accroche, puis rapprochez-vous.",true) end
            choice.cfg,choice.k,choice.p=c,c.default,c.id=="longue" and 3 or 2
            detail()
        end
    end
    local bw=(w-48)/3
    button(f,16,h-46,bw,34,target and "Régler • "..S.Product(target).ref or "Visez une installation pour la régler",function() settings(target) end,function() return target~=nil end,not target)
    button(f,24+bw,h-46,bw,34,"Scènes",function() shut() S.SceneMenu() end)
    button(f,32+2*bw,h-46,bw,34,"Ajouter du matériel",function() shut() S.OpenCatalog(menu) end)
end
S.DiffMenu=function() if d then options() else menu() end end
local function start(phase)
    d={phase=phase,cfg=choice.cfg,k=choice.k,n=choice.n,p=choice.p,mode=choice.mode,kit=choice.kit,off=choice.cfg.id=="rappel" and 60 or 0,
        yaw=math.floor((LocalPlayer():EyeAngles().y+180)/15+.5)*15%360}
    S.DiffActive=d
    shut()
end
detail=function()
    local c=choice.cfg
    local list=modes()
    local ok
    for _,m in ipairs(list) do if m[1]==choice.mode then ok=true end end
    if not ok then choice.mode=list[1] and list[1][1] end
    local hung=c.type=="suspendu"
    local id=c.items[choice.k]
    if hung and choice.p==3 and S.DiffProducts[id].n<4 then choice.p=2 end
    local W,D,H=extent(c,choice.k,choice.n,choice.p)
    local items=S.DiffItems(c,choice.k,choice.n)
    local cost,load=S.DiffCost(items,choice.mode)
    local double=c.type~="ligne" and c.type~="pile"
    local sides=choice.kit and double and 2 or 1
    local f,w,h=frame(820,560,c.title,c.use)
    local lw=math.floor(w*.52)
    local x=lw+30
    local rw=w-x-16
    f.Body=function()
        if hung then side(id,choice.p,16,66,lw,h-132) else image("diff_"..c.id,16,66,lw,math.min(lw*9/16,h-140)) end
        text("Dimensions",x,68,muted,"LP.Note")
        text(W.." × "..D.." × "..H.." u",x+rw,68,ice,"LP.Note",TEXT_ALIGN_RIGHT)
        text("Consommation",x,86,muted,"LP.Note")
        text(kw(load*sides),x+rw,86,ice,"LP.Note",TEXT_ALIGN_RIGHT)
        text("Appareils",x,104,muted,"LP.Note")
        text(tostring(#items*sides),x+rw,104,ice,"LP.Note",TEXT_ALIGN_RIGHT)
        text(hung and "Nombre de boîtes" or c.type=="ligne" and "Nombre de caissons" or "Modèle",x,128,mint)
        if hung then text("Courbure de la grappe",x,194,muted) end
        if double then text("Disposition",x,264,muted) end
        text("Achat, location ou stock",x,328,muted)
        local summary=#list==0 and "Pose par un technicien ou un administrateur" or
            cost==0 and "Aucun paiement à la pose" or "Total "..cost*sides.." € · Paiement à la pose"
        text(U.fit(summary,"LP.Note",rw),x,h-84,#list==0 and amber or ice,"LP.Note")
    end
    if c.type=="ligne" then
        for i,n in ipairs({2,3,4}) do button(f,x+(i-1)*(rw+6)/3,150,(rw-12)/3,28,tostring(n),function() choice.n=n detail() end,function() return choice.n==n end) end
        for i,item in ipairs(c.items) do button(f,x+(i-1)*(rw+6)/2,196,(rw-6)/2,28,S.Products[item].ref,function() choice.k=i detail() end,function() return choice.k==i end) end
    else
        local n=#c.items
        for i,item in ipairs(c.items) do
            button(f,x+(i-1)*(rw+6)/n,150,(rw+6)/n-6,28,hung and tostring(S.DiffProducts[item].n) or n>1 and S.DiffProducts[item] and S.DiffProducts[item].n.." tête(s)" or S.Products[item].ref,function() choice.k=i detail() end,function() return choice.k==i end)
        end
    end
    if hung then
        for i,v in ipairs(S.DiffProfiles) do
            button(f,x+(i-1)*(rw+6)/3,214,(rw-12)/3,28,v[2],function() choice.p=i detail() end,function() return choice.p==i end,i==3 and S.DiffProducts[id].n<4)
        end
    end
    if double then
        button(f,x,286,(rw-6)/2,28,"Kit gauche + droite",function() choice.kit=true detail() end,function() return choice.kit end)
        button(f,x+(rw+6)/2,286,(rw-6)/2,28,"Un seul côté",function() choice.kit=false detail() end,function() return not choice.kit end)
    end
    for i,m in ipairs(list) do
        local key=m[1]
        button(f,x+((i-1)%3)*(rw+6)/3,350+math.floor((i-1)/3)*33,(rw-12)/3,29,m[2],function() choice.mode=key detail() end,function() return choice.mode==key end)
    end
    button(f,16,h-50,130,36,"Retour",menu)
    button(f,x,h-56,rw,42,hung and "Choisir l’accroche" or "Choisir l’emplacement",function() start(hung and "point" or "sol") end,function() return #list>0 end,#list==0)
end

-- ----------------------------------------------------------- Montage
local steps={mat={"sol","mat","hauteur","tete","lien","test"},trepied={"sol","hauteur","tete","lien","test"},chassis={"sol","mat","lien","test"},
    sol={"sol","lien","test"},pile={"sol","lien","test"},ligne={"sol","lien","test"},suspendu={"point","lien","test"}}
local titles={sol="Poser la base",mat="Fixer le mât dans l'embase",hauteur="Régler la hauteur",tete="Emboîter la platine et les têtes",lien="Brancher signal, courant et câbles",
    test="Tester la diffusion",point="Fixer le cadre et lever la grappe",oppose="Ajouter le côté opposé",deplacer="Déplacer l'ensemble"}
local function ent(i) local e=Entity(i or 0) return IsValid(e) and e.LPDevice and e or nil end
local function stop() d=nil S.DiffActive=nil if S.ClearDiffGhosts then S.ClearDiffGhosts() end end
local function price(items)
    local c=S.DiffCost(items,d.mode)
    return c>0 and c.." €" or d.mode=="admin" and "libre" or "stock"
end
-- Écart proposé : symétrique par rapport à la régie, sinon 240 u.
local function opposite()
    local e=ent(d.e)
    local root=S.DiffRoot(e)
    local desk=e:GetDesk()
    if not IsValid(desk) then desk=S.LastDesk end
    if IsValid(desk) and desk:GetPos():DistToSqr(root:GetPos())<1200^2 then
        local y=root:WorldToLocal(desk:GetPos()).y
        if math.abs(y)>=30 then return math.Round(2*y) end
    end
    return 240
end
local function tick()
    if not d then return end
    d.err,d.hint,d.ghosts,d.reuse,d.target=nil,nil,{},nil,nil
    local p=LocalPlayer()
    local c=d.cfg
    d.title=titles[d.phase]
    if d.phase=="sol" or d.phase=="deplacer" then
        if d.fixed then d.yaw=d.turn end
    else d.fixed,d.turn=nil,nil end
    -- La réponse du serveur peut précéder l'arrivée de l'entité chez le client.
    if ((d.e and not ent(d.e)) or (d.phase=="mat" and not ent(d.b))) and (d.sync or 0)>RealTime() then d.err="Synchronisation de la pièce…" return end
    if d.e and not ent(d.e) then if IsValid(window) and window.lpAdjust then shut() end stop() notify("Montage interrompu : la pièce a été retirée.",true) return end
    if d.phase=="sol" then
        local tr=d.fixed and {Hit=true,HitPos=d.fixed} or p:GetEyeTrace()
        local base=c.base or (c.type=="pile" and c.items[d.k])
        local e=tr.Entity
        if base and IsValid(e) and e.LPDevice and e.LPKind=="sub" and LocalPlayer():EyePos():DistToSqr(e:GetPos())<300^2 then
            d.target=e
            if not S.Access(p,e) then d.err="Ce caisson appartient à un autre technicien."
            elseif c.type=="pile" then
                if e.LPProduct~=base then d.err="Empilez deux caissons identiques : visez un "..S.Products[base].ref.."."
                elseif e:GetNWString("lp_hook_mat","")~="" or e:GetNWString("lp_hook_dessus","")~="" or e:GetNWInt("lp_diff_base",0)>0 then d.err="Ce caisson est déjà utilisé."
                else d.reuse=e d.hint="Clic gauche • Empiler sur ce caisson ("..price({base})..")" end
            else
                d.err=S.DiffMount(e,c.items[d.k])
                if not d.err then d.reuse=e d.hint="Clic gauche • Utiliser ce caisson déjà posé, sans débit" end
            end
            return
        end
        if not tr.Hit or tr.HitSky or LocalPlayer():EyePos():DistToSqr(tr.HitPos)>300^2 then d.err="Visez le sol ou un plateau à moins de 300 unités." return end
        local rows=S.DiffLayout(c,d.k,d.n)
        local spots
        d.pos=tr.HitPos
        d.err,spots=S.DiffGround(rows,d.pos,d.yaw,{p},{h=1,s=0,p=2})
        if not spots then
            spots={}
            for i,r in ipairs(rows) do spots[i]={id=r[1],pos=S.ScenePos({pos=d.pos,yaw=d.yaw},r[2],r[3],r[4]),yaw=d.yaw} end
        end
        for i,s in ipairs(spots) do d.ghosts[i]={id=s.id,pos=s.pos,yaw=s.yaw,st={h=1,s=c.type=="trepied" and 0 or 1,p=2}} end
        if c.base then      -- silhouette de la colonne finie
            local m=S.DiffMast[c.base]
            d.ghosts[2]={id=c.items[d.k],pos=S.ScenePos({pos=spots[1].pos,yaw=d.yaw},m[1],m[2],m[3]),yaw=d.yaw,st={h=2,s=1,p=2},soft=true}
        end
        local items={}
        for i,r in ipairs(rows) do items[i]=r[1] end
        d.hint="Clic gauche • Poser ("..price(items)..")     R • tourner"
    elseif d.phase=="mat" then
        local b=ent(d.b)
        if not b then stop() notify("Montage interrompu : le caisson a été retiré.",true) return end
        local id=c.items[d.k]
        d.target=b
        local pos,yaw=S.DiffMastSpot(b)
        d.err=S.DiffMount(b,id) or S.DiffRoom(id,{h=1,s=0,p=2},pos,yaw,{b,p})
        d.ghosts[1]={id=id,pos=pos,yaw=yaw,st={h=1,s=c.type=="chassis" and 1 or 0,p=2}}
        d.hint="Clic gauche • "..(c.type=="chassis" and "Poser le châssis et la grappe" or "Emboîter le mât").." ("..price({id})..")"
    elseif d.phase=="hauteur" then
        local st=S.DiffState(ent(d.e))
        d.hint="R • monter d'un cran     Maj + R • descendre     Clic gauche • Goupiller au cran "..st.h.." / 4"
    elseif d.phase=="tete" then
        local e=ent(d.e)
        local st=S.DiffState(e)
        local ignore={e,p}
        ignore[3]=S.DiffSupport(e)
        d.err=S.DiffHeight(e.LPProduct,{s=1,p=2},e:GetPos(),e:GetAngles().y,ignore,st.h)
        d.ghosts[1]={id=e.LPProduct,pos=e:GetPos(),yaw=e:GetAngles().y,st={h=st.h,s=1,p=2},soft=true}
        d.hint="Clic gauche • Verrouiller les têtes     R • changer de cran"
    elseif d.phase=="lien" then
        d.hint="Clic gauche • Raccorder à la régie, au groupe et ranger les câbles     Clic droit • passer"
        d.target=ent(d.e)
    elseif d.phase=="test" then
        d.target=ent(d.e)
        d.hint=d.tested and "Clic gauche • Terminer     R • refaire le test" or "Clic gauche • Test à niveau réduit, gauche puis droite"
    elseif d.phase=="point" then
        local id=c.items[d.k]
        local t,a=S.DiffAim(p,devices())
        d.point=nil
        if not t then d.err="Visez depuis le sol un point d'accroche du pont, repère orange." return end
        if not S.Access(p,t) then d.err="Cette structure appartient à un autre technicien." return end
        local err,pos,yaw,free=S.DiffLift(t,a,id,d.p,d.off)
        d.err=err
        if not pos then pos,yaw=S.DiffHookSpot(t,a,S.DiffModels[S.DiffName(id,{p=d.p})].leve,d.off) end
        d.point={t,a[1]}
        d.ghosts[1]={id=id,pos=pos,yaw=yaw,st={p=d.p,s=1}}
        d.hint="Clic gauche • Valider le levage ("..price({id})..")     "..math.floor(free or 0).." u libres dessous     R • courbure"
    elseif d.phase=="oppose" then
        local e=ent(d.e)
        d.ghosts={}
        if S.DiffPair(e) then stop() return end
        if S.DiffProducts[e.LPProduct].type=="grappe" then
            local b,name=S.DiffSupport(e)
            local a=b and S.DiffMirrorPoint(b,name)
            if not a then d.err="Aucun point symétrique sur cette structure. Levez le second côté à la main." return end
            local off=-((e:GetAngles().y-b:GetAngles().y+180)%360-180)
            local err,pos,yaw=S.DiffLift(b,a,e.LPProduct,S.DiffState(e).p,off)
            d.err=err
            if not pos then pos,yaw=S.DiffHookSpot(b,a,S.DiffInfo(e).leve,off) end
            d.items={e.LPProduct}
            d.ghosts[1]={id=e.LPProduct,pos=pos,yaw=yaw,st=S.DiffState(e)}
        else
            d.gap=d.gap or opposite()
            local root=S.DiffRoot(e)
            local yaw=root:GetAngles().y
            local err,spots=S.DiffGround({{root.LPProduct,0,0,0}},root:LocalToWorld(Vector(0,d.gap,0)),yaw,{p},S.DiffState(e))
            d.err=err
            local base=spots and spots[1].pos or root:LocalToWorld(Vector(0,d.gap,0))
            d.items={}
            for _,o in ipairs(devices()) do
                if o==root or (S.DiffSupport(o) and S.DiffRoot(o)==root) then
                    local l=root:WorldToLocal(o:GetPos())
                    d.items[#d.items+1]=o.LPProduct
                    d.ghosts[#d.ghosts+1]={id=o.LPProduct,pos=S.ScenePos({pos=base,yaw=yaw},l.x,l.y,l.z),yaw=2*yaw-o:GetAngles().y,st=S.DiffState(o)}
                end
            end
        end
        d.hint="Clic gauche • Confirmer ("..price(d.items)..")"..(d.gap and "     R • écarter     Maj + R • rapprocher     "..math.abs(d.gap).." u" or "")
    elseif d.phase=="deplacer" then
        local root=S.DiffRoot(ent(d.e))
        local tr=d.fixed and {Hit=true,HitPos=d.fixed} or p:GetEyeTrace()
        if not tr.Hit or LocalPlayer():EyePos():DistToSqr(tr.HitPos)>300^2 then d.err="Visez le sol à moins de 300 unités." return end
        local parts={root,p}
        for _,o in ipairs(devices()) do if o~=root and S.DiffSupport(o) and S.DiffRoot(o)==root then parts[#parts+1]=o end end
        local err,spots=S.DiffGround({{root.LPProduct,0,0,0}},tr.HitPos,d.yaw,parts,S.DiffState(root) or {})
        d.err,d.pos=err,tr.HitPos
        local at=spots and spots[1].pos or tr.HitPos
        for _,o in ipairs(parts) do
            if o~=p then
                local l=root:WorldToLocal(o:GetPos())
                d.ghosts[#d.ghosts+1]={id=o.LPProduct,pos=S.ScenePos({pos=at,yaw=d.yaw},l.x,l.y,l.z),yaw=d.yaw+o:GetAngles().y-root:GetAngles().y,st=S.DiffState(o)}
            end
        end
        d.hint="Clic gauche • Déplacer toute la colonne     R • tourner"
    end
end
local function follow()
    local list=steps[d.cfg.type]
    for i,s in ipairs(list) do
        if s==d.phase then d.phase=list[i+1] break end
    end
    if not d.phase then stop() return end
    tick()
end
local function finish()
    if d.kit and d.cfg.type~="pile" and d.cfg.type~="ligne" and not S.DiffPair(ent(d.e)) then d.phase="oppose" d.gap=nil tick() return end
    notify("Diffusion prête. Clic droit puis Diffusion pour la régler ou la démonter.")
    stop()
end
net.Receive("lp_sono_diff",function()
    local op,data=net.ReadString(),util.JSONToTable(net.ReadString()) or {}
    if op=="stock" then stock=data if IsValid(window) and not d and not choice.cfg then menu() end return end
    if op=="demonter" then if IsValid(window) then shut() end return end
    if not d then return end
    if IsValid(window) and window.lpAdjust then shut() end
    d.wait=nil
    d.sync=RealTime()+4
    if op=="base" then
        if d.cfg.base then d.b=data.e else d.e=data.e end
        d.phase="sol" follow()
    elseif op=="mat" then d.e=data.e d.phase="mat" follow()
    elseif op=="tete" and d.phase=="tete" then follow()
    elseif op=="lever" then d.e=data.e d.phase="point" follow()
    elseif op=="relier" and d.phase=="lien" then follow()
    elseif op=="test" then d.tested=true tick()
    elseif op=="oppose" then
        if d.phase=="oppose" then d.phase,d.kit,d.tested="test",false,nil tick() end
    elseif op=="deplacer" then stop() end
end)
local function primary()
    if d.err then return notify(d.err,true) end
    if d.wait and d.wait>RealTime() then return end
    local function go(...) d.wait=RealTime()+1.2 send(...) end
    local desk=IsValid(S.LastDesk) and S.LastDesk:EntIndex() or 0
    local function confirm(items,title,fn)
        local cost=S.DiffCost(items,d.mode)
        if cost==0 then return fn() end
        local mine=d
        window=S.UI.confirm(title.." pour "..cost.." € ?"..(d.mode=="rent" and "\nLa location prend fin à la déconnexion, sans remboursement." or ""),"Confirmer la pose","Confirmer",function() window=nil if d==mine then fn() end end,"Annuler",function() window=nil end)
    end
    if d.phase=="sol" then
        if d.reuse then
            local e=d.reuse
            if d.cfg.type=="pile" then return confirm({e.LPProduct},"Second caisson",function() go("pile",e:EntIndex(),d.mode) end) end
            d.b=e:EntIndex()
            return follow()
        end
        local items={}
        for i,r in ipairs(S.DiffLayout(d.cfg,d.k,d.n)) do items[i]=r[1] end
        local pos,yaw=d.pos,d.yaw
        confirm(items,"Poser "..S.Products[items[1]].ref..(#items>1 and " × "..#items or ""),function() go("base",d.cfg.id,d.k,d.n,d.mode,pos.x,pos.y,pos.z,yaw) end)
    elseif d.phase=="mat" then local id=d.cfg.items[d.k] confirm({id},S.Products[id].ref,function() go("mat",d.b,id,d.mode) end)
    elseif d.phase=="hauteur" then follow()
    elseif d.phase=="tete" then go("tete",d.e)
    elseif d.phase=="lien" then go("relier",d.e,desk)
    elseif d.phase=="test" then if d.tested then finish() else go("test",d.e) end
    elseif d.phase=="point" and d.point then
        local id,pt,p,off=d.cfg.items[d.k],d.point,d.p,d.off
        confirm({id},"Lever "..S.Products[id].ref,function() go("lever",id,p,d.mode,pt[1]:EntIndex(),pt[2],off) end)
    elseif d.phase=="oppose" then
        local gap=d.gap or 0
        confirm(d.items,"Ajouter le côté opposé",function() go("oppose",d.e,gap,d.mode) end)
    elseif d.phase=="deplacer" then go("deplacer",d.e,d.pos.x,d.pos.y,d.pos.z,d.yaw) end
end
local function reload(fast)
    if d.e and not ent(d.e) then return end
    if d.phase=="sol" or d.phase=="deplacer" then d.yaw=(d.yaw+(fast and 90 or 15))%360 d.turn=d.yaw
    elseif d.phase=="hauteur" or d.phase=="tete" then send("cran",d.e,S.DiffState(ent(d.e)).h+(fast and -1 or 1))
    elseif d.phase=="point" then d.p=d.p%(S.DiffProducts[d.cfg.items[d.k]].n<4 and 2 or 3)+1
    elseif d.phase=="test" and d.tested then send("test",d.e)
    elseif d.phase=="oppose" and d.gap then
        local s=d.gap>=0 and 1 or -1
        d.gap=s*math.Clamp(math.abs(d.gap)+(fast and -15 or 15),60,1500)
    end
    tick()
end

-- ----------------------------------------------------------- Options
options=function(advanced)
    if not d then return menu() end
    tick()
    if not d then return menu() end
    if d.wait and d.wait>RealTime() then return end
    if not advanced and (d.phase=="sol" or d.phase=="deplacer") and not d.target and #d.ghosts>0 then
        d.fixed,d.turn=d.pos,d.yaw%360
        window=U.adjustPlacement(button,d.cfg.title,d,tick,shut,primary,function() options(true) end,stop)
        S.DiffWindow=window
        return
    end
    local hung=d.phase=="point"
    local f,w,h=frame(520,hung and 520 or 330,d.cfg.title,d.title)
    f.Body=function()
        if not d then return end
        text(d.err or d.hint or "",20,66,d.err and amber or ice,"DermaDefault")
        if hung then side(d.cfg.items[d.k],d.p,16,236,w-32,h-300) end
    end
    button(f,16,92,w-32,38,"Continuer",shut,function() return true end)
    local half=(w-40)/2
    if hung then
        local items=d.cfg.items
        for i,id in ipairs(items) do button(f,16+(i-1)*(w-26)/#items,138,(w-26)/#items-6,30,S.DiffProducts[id].n.." boîte(s)",function() d.k=i if d.p==3 and S.DiffProducts[id].n<4 then d.p=2 end options() end,function() return d and d.k==i end) end
        for i,v in ipairs(S.DiffProfiles) do button(f,16+(i-1)*(w-26)/3,172,(w-26)/3-6,28,v[2],function() d.p=i options() end,function() return d and d.p==i end,i==3 and S.DiffProducts[items[d.k]].n<4) end
        button(f,16,204,half,28,"Tourner − 15°",function() d.off=math.Clamp(d.off-15,-90,90) options() end)
        button(f,24+half,204,half,28,"Tourner + 15°   ("..d.off.."°)",function() d.off=math.Clamp(d.off+15,-90,90) options() end)
    elseif d.phase=="oppose" and d.gap then
        button(f,16,140,half,34,"Changer de côté",function() d.gap=-d.gap options() end)
        button(f,24+half,140,half,34,"Écart "..math.abs(d.gap).." u • + 30",function() d.gap=(d.gap>0 and 1 or -1)*math.min(1500,math.abs(d.gap)+30) options() end)
    elseif (d.phase=="hauteur" or d.phase=="tete") and ent(d.e) then
        for i=1,4 do button(f,16+(i-1)*(w-26)/4,140,(w-26)/4-6,34,"Cran "..i,function() send("cran",d.e,i) end,function() return d and ent(d.e) and S.DiffState(ent(d.e)).h==i end) end
    elseif d.phase=="lien" or d.phase=="test" then
        button(f,16,140,w-32,34,d.phase=="lien" and "Passer le branchement" or "Terminer sans test",function() if d.phase=="lien" then follow() else finish() end shut() end)
    elseif d.phase=="sol" or d.phase=="deplacer" then
        for i,r in ipairs({-90,-15,15,90}) do button(f,16+(i-1)*(w-26)/4,140,(w-26)/4-6,34,(r>0 and "+ " or "− ")..math.abs(r).."°",function() d.yaw=(d.yaw+r)%360 d.turn=d.yaw tick() end) end
    end
    button(f,16,h-48,half,34,"Changer de configuration",function() stop() choice.cfg=nil menu() end)
    button(f,24+half,h-48,half,34,"Quitter • pièces conservées",function() stop() shut() end)
end
-- Réglages d'une installation posée : commande commune de la paire ou côté seul.
local both=true
settings=function(e)
    if not IsValid(e) then return menu() end
    local i=e:EntIndex()
    local item=S.DiffProducts[e.LPProduct]
    local other=S.DiffPair(e)
    local f,w,h=frame(560,470,S.Product(e).ref,other and "Paire • "..(both and "commande commune" or "ce côté seulement") or "Côté seul")
    local who=function() return other and both and "paire" or "seul" end
    local half=(w-40)/2
    local st=S.DiffState(e)
    local mast=item.type=="mat" or item.type=="trepied"
    local sub
    for _,o in ipairs(devices()) do if o.LPKind=="sub" and (o==S.DiffRoot(e) or S.DiffRoot(o)==S.DiffRoot(e)) then sub=sub or o end end
    if other then
        button(f,16,66,half,30,"Les deux côtés",function() both=true settings(e) end,function() return both end)
        button(f,24+half,66,half,30,"Ce côté seulement",function() both=false settings(e) end,function() return not both end)
    else
        button(f,16,66,w-32,30,"Ajouter le côté opposé…",function()
            if not next(modes()) then return end
            for _,c in ipairs(S.DiffConfigs) do for k,id in ipairs(c.items) do if id==e.LPProduct and (not d or not choice.cfg) then choice.cfg,choice.k=c,k end end end
            choice.mode=choice.mode or modes()[1][1]
            start("oppose") d.e=i d.kit=false tick()
        end,nil,#modes()==0 or item.type=="rang" and false)
    end
    f.Body=function()
        if not IsValid(e) then return end
        local now=S.DiffState(e)
        text("NIVEAU DES TÊTES   "..e:GetTrim().." %"..(other and "     autre côté "..other:GetTrim().." %" or ""),16,106,muted)
        text(sub and "CAISSON   "..sub:GetTrim().." %" or "CAISSON   aucun sur cette colonne",16,162,muted)
        text(mast and "HAUTEUR   cran "..now.h.." / 4" or item.type=="grappe" and "COURBURE   "..S.DiffProfiles[now.p][2] or "HAUTEUR   fixe",16,218,muted)
        text(item.type=="grappe" and "ORIENTATION" or "INCLINAISON   "..now.t.."°     ORIENTATION",16,274,muted)
    end
    local function row(y,list) for n,b in ipairs(list) do button(f,16+(n-1)*(w-26)/#list,y,(w-26)/#list-6,30,b[1],b[2],b[3],b[4]) end end
    local function level(kind,source)
        return function(v) return function() send("niveau",i,math.Clamp(source():GetTrim()+v,0,100),kind,who()) end end
    end
    local a,b=level("tete",function() return e end),level("caisson",function() return sub or e end)
    row(124,{{"− 10",a(-10)},{"− 2",a(-2)},{"+ 2",a(2)},{"+ 10",a(10)},{"Couper / rétablir",function() send("couper",i,who()) end}})
    row(180,{{"− 10",b(-10),nil,not sub},{"− 2",b(-2),nil,not sub},{"+ 2",b(2),nil,not sub},{"+ 10",b(10),nil,not sub}})
    if item.type=="grappe" then
        local list={}
        for n,v in ipairs(S.DiffProfiles) do list[n]={v[2],function() send("profil",i,n) end,function() return IsValid(e) and S.DiffState(e).p==n end,n==3 and item.n<4} end
        row(236,list)
        row(292,{{"Tourner − 15°",function() send("tour",i,-15) end},{"Tourner + 15°",function() send("tour",i,15) end}})
    else
        row(236,{{"Descendre",function() send("cran",i,S.DiffState(e).h-1,who()) end,nil,not mast},{"Monter",function() send("cran",i,S.DiffState(e).h+1,who()) end,nil,not mast}})
        local fixed=item.type=="chassis"
        row(292,{{"Vers le haut",function() send("angle",i,math.max(-10,S.DiffState(e).t-5),who()) end,nil,fixed},{"Vers le bas",function() send("angle",i,math.min(15,S.DiffState(e).t+5),who()) end,nil,fixed},
            {"Tourner − 5°",function() send("tour",i,-5) end},{"Tourner + 5°",function() send("tour",i,5) end}})
    end
    row(336,{{"Test gauche puis droite",function() send("test",i) end},{"Rebrancher",function() send("relier",i,IsValid(S.LastDesk) and S.LastDesk:EntIndex() or 0) end},
        {"Déplacer",function() for _,c in ipairs(S.DiffConfigs) do for k,id in ipairs(c.items) do if id==e.LPProduct then choice.cfg,choice.k=c,k end end end start("deplacer") d.e=i d.yaw=S.DiffRoot(e):GetAngles().y tick() end,nil,item.type=="grappe"}})
    button(f,16,h-88,w-32,32,other and both and "Démonter les deux côtés…" or "Démonter ce côté…",function()
        shut()
        window=S.UI.confirm("Démonter dans l'ordre inverse : têtes, mât, puis caisson posé avec le kit ?\nUne location n'est pas remboursée.","Démontage","Démonter",function() window=nil send("demonter",i,who()) end,"Annuler",function() window=nil end)
    end)
    button(f,16,h-48,w-32,34,"Retour",function() choice.cfg=nil menu() end)
end
S.DiffSettings=settings
-- Le porte-bloc rouvre les options du montage en cours.
local sceneMenu=S.SceneMenu
function S.SceneMenu()
    if RealTime()-closedAt<.15 then return end
    if IsValid(window) then return shut() end
    if d then return options() end
    choice.cfg=nil
    return sceneMenu()
end

-- ---------------------------------------------------- Clics et dessin
local function free()
    return not IsValid(window) and not IsValid(S.Frame) and not IsValid(S.SceneWindow) and not S.RouteDraft and not gui.IsGameUIVisible() and not vgui.CursorVisible()
        and not vgui.GetKeyboardFocus() and LocalPlayer():Alive() and not LocalPlayer():InVehicle() and not S.GuideActive()
end
local held,block={},{}
hook.Add("CreateMove","LPSono.DiffClicks",function(cmd)
    if not d and not next(block) then return end
    if not S.ToolEquipped(LocalPlayer()) then
        if next(held) or next(block) then held,block={},{} end
        return
    end
    local active=d and free()
    for _,key in ipairs({IN_ATTACK,IN_ATTACK2,IN_RELOAD}) do
        local down=cmd:KeyDown(key)
        local pressed=down and not held[key]
        held[key]=down
        if not down then block[key]=nil end
        local wiring=key==IN_RELOAD and cmd:KeyDown(IN_USE)      -- R + E garde le branchement manuel
        if active and down and not wiring then block[key]=true end
        if active and pressed and not wiring then
            if key==IN_ATTACK then tick() if d then primary() end
            elseif key==IN_ATTACK2 then options()
            else reload(cmd:KeyDown(IN_SPEED)) end
        end
        if block[key] then cmd:RemoveKey(key) end
        active=d and active
    end
end)
local ghosts={}
local nextTick=0
hook.Add("Think","LPSono.Diff",function()
    if (d or IsValid(window)) and not S.ToolEquipped(LocalPlayer()) then
        if IsValid(window) then shut() end
        if next(ghosts) then S.ClearDiffGhosts() end
        return
    end
    if not d or (IsValid(window) and not window.lpAdjust) or RealTime()<nextTick then return end
    nextTick=RealTime()+.1
    tick()
end)
hook.Add("HUDPaint","LPSono.Diff",function()
    if not d or not S.ToolEquipped(LocalPlayer()) or IsValid(window) or IsValid(S.Frame) or S.RouteDraft or S.GuideActive() then return end
    local w=620
    local x=math.floor(ScrW()/2-w/2)
    draw.RoundedBox(8,x,24,w,92,ink)
    local list=steps[d.cfg.type]
    local n=#list
    for i,s in ipairs(list) do if s==d.phase then n=i end end
    text(d.cfg.title..(d.phase=="oppose" and "     CÔTÉ OPPOSÉ" or "     "..n.." / "..#list),x+14,33,mint)
    text((d.phase=="sol" or d.phase=="deplacer") and not d.target and ((d.fixed and "Fixé" or "Viseur").." • "..math.floor(d.yaw+.5).."° • Clic droit pour ajuster") or "Clic droit • options",x+w-14,33,muted,"DermaDefault",2)
    text(d.title or "",x+14,54,ice)
    text(d.err or d.hint or "",x+14,75,d.err and red or ice,"DermaDefault")
    draw.RoundedBox(2,x+14,102,w-28,4,rail)
    draw.RoundedBox(2,x+14,102,(w-28)*(n-1)/#list,4,d.err and red or mint)
    if d.phase=="point" and d.point then side(d.cfg.items[d.k],d.p,ScrW()-250,130,230,300) end
    if IsValid(d.target) then
        local pt=d.target:WorldSpaceCenter():ToScreen()
        if pt.visible then draw.SimpleTextOutlined("▼  "..S.Product(d.target).ref,"DermaDefaultBold",pt.x,pt.y-20,d.err and red or mint,1,1,1,ink) end
    end
end)
function S.ClearDiffGhosts()
    for _,g in pairs(ghosts) do if IsValid(g) then g:Remove() end end
    ghosts={}
end
hook.Add("ShutDown","LPSono.Diff",S.ClearDiffGhosts)
-- Un modèle client par pièce affichée, dont le chemin change avec le cran ou la courbure.
local function ghost(i,path)
    local g=ghosts[i]
    if IsValid(g) then
        if g.lpPath~=path then g:SetModel(path) g.lpPath=path end
        return g
    end
    if not util.IsValidModel(path) and not file.Exists(path,"GAME") then return end
    g=ClientsideModel(path,RENDERGROUP_OPAQUE)
    if not IsValid(g) then return end
    g.LPSceneGhost,g.lpPath=true,path
    g:SetNoDraw(true)
    ghosts[i]=g
    return g
end
hook.Add("PostDrawTranslucentRenderables","LPSono.Diff",function(depth,sky)
    if depth or sky or not d or not S.ToolEquipped(LocalPlayer()) or IsValid(S.Frame) or S.RouteDraft then return end
    local r,g,b=render.GetColorModulation()
    local blend=render.GetBlend()
    for i,o in ipairs(d.ghosts or {}) do
        local m=ghost(i,S.DiffProducts[o.id] and S.DiffPath(o.id,o.st) or S.Products[o.id].model)
        if m then
            local c=d.err and red or mint
            m:SetPos(o.pos) m:SetAngles(Angle(0,o.yaw,0)) m:SetupBones()
            render.SetBlend(o.soft and .45 or .76)
            render.SetColorModulation(.45+c.r/460,.45+c.g/460,.45+c.b/460)
            m:DrawModel()
            if not o.soft and m.GetModelBounds then
                local lo,hi=m:GetModelBounds()
                render.DrawWireframeBox(o.pos,Angle(0,o.yaw,0),lo,hi,c,false)
            end
        end
    end
    render.SetColorModulation(r,g,b) render.SetBlend(blend)
    if IsValid(d.reuse) then render.DrawWireframeBox(d.reuse:GetPos(),d.reuse:GetAngles(),d.reuse:OBBMins(),d.reuse:OBBMaxs(),mint,true) end
    local first=d.ghosts and d.ghosts[1]
    if first then      -- direction du son
        local a=Angle(0,first.yaw,0):Forward()
        local from=first.pos+a*14+Vector(0,0,8)
        local tip=from+a*60
        local side=Angle(0,first.yaw,0):Right()*7
        local col=d.err and red or mint
        render.DrawLine(from,tip,col,true)
        render.DrawLine(tip,tip-a*10+side,col,true)
        render.DrawLine(tip,tip-a*10-side,col,true)
    end
end)
-- Inclinaison de la platine : os du modèle, réglé une seule fois par changement. Appelé par le dessin commun.
function S.DrawTilt(e)
    if not S.DiffProducts[e.LPProduct] then return end
    local path,t=e:GetModel(),e:GetNWInt("lp_diff_t",0)
    if e.lpDiffPath~=path then e.lpDiffPath,e.lpParts,e.lpDiffTilt,e.lpDiffBone=path,nil,nil,e:LookupBone("platine") or -1 end
    if e.lpDiffTilt==t or e.lpDiffBone<0 then return end
    e:ManipulateBoneAngles(e.lpDiffBone,Angle(t,0,0))
    e.lpDiffTilt=t
end

