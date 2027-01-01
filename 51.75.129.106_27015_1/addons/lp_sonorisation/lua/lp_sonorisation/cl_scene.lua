-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/cl_scene.lua
-- Scènes modulaires : cartes, implantation, montage pièce par pièce et options.
-- Le guide propose et dessine. Toute pose est revérifiée par le serveur.
local S=LP_Sono
local U=S.UI
local ink,panel,rail=U.bg,U.panel,U.rail
local mint,ice,muted,amber,red=U.primary,U.white,U.soft,U.gold,U.danger
if S.ClearSceneGhosts then S.ClearSceneGhosts() end
if IsValid(S.SceneWindow) then S.SceneWindow:Remove() end
S.Mount=nil
local choice={plan=nil,variant="legere",skin=nil,power=false,mode=nil}
local scenePresets={
    {name="Essentiel",variant="legere",power=false,tip="Équipement allégé et finition prévue pour cette scène."},
    {name="Complet",variant="complete",power=false,tip="Tous les appareils prévus pour cette scène."},
    {name="Autonome",variant="legere",power=true,tip="Équipement allégé avec ses groupes électrogènes."}
}
local function scenePower(variant,requested)
    return variant~="structure" and (requested or S.Stage.requirePower)
end
local function applyScenePreset(plan,preset)
    choice.plan,choice.variant,choice.skin,choice.power=plan,preset.variant,plan.skin,preset.power
end
local resume={}
local window
local mount        -- montage suivi par ce joueur : phase « sol » puis « pose »

local function text(t,x,y,c,font,align) draw.SimpleText(t,font or "LP.Button",x,y,c or ice,align) end
local function button(f,x,y,w,h,t,fn,active,off)
    local b=vgui.Create("DButton",f)
    b.lpCaption=t
    b:SetPos(x,y) b:SetSize(w,h) b:SetText("")
    b.Paint=function(self,width,height)
        U.button(self,width,height,t,active and active())
    end
    b.DoClick=fn
    if off then b:SetEnabled(false) end
    return b
end
local pictures={}
local function picture(name)
    if pictures[name]==nil then
        local m=Material("lp_sonorisation/scenes/"..name..".png","smooth mips")
        pictures[name]=m and not m:IsError() and m or false
    end
    return pictures[name]
end
local function image(name,x,y,w,h)
    draw.RoundedBox(4,x,y,w,h,rail)
    local m=picture(name)
    if m then
        local iw=math.min(w,h*16/9)     -- les aperçus sont en 16:9, jamais étirés
        local th=iw*9/16
        surface.SetDrawColor(255,255,255) surface.SetMaterial(m) surface.DrawTexturedRect(x+(w-iw)/2,y+(h-th)/2,iw,th)
    else text("Aperçu indisponible",x+w/2,y+h/2-7,muted,nil,1) end
end
S.SceneUI={text=text,button=button,image=image}
local function send(op,...)
    local a={...}
    for i=1,#a do a[i]=tostring(a[i]) end
    RunConsoleCommand("lp_sono_site",op,unpack(a))
end
local closedAt=0
local function shut()
    if IsValid(window) then window:Remove() closedAt=RealTime() end
    window,S.SceneWindow=nil,nil
end
local function frame(w,h,title,sub)
    if IsValid(window) then window:Remove() end
    local f=vgui.Create("DFrame")
    window,S.SceneWindow=f,f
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
    button(f,w-48,11,34,30,"×",shut)
    return f,w,h
end
local function euros(n) return string.Comma and string.Comma(n," ") or tostring(n) end
local function kw(n) return (string.format("%.1f kW",n/1000):gsub("%.",",")) end
local function notify(t,bad) notification.AddLegacy(t,bad and NOTIFY_ERROR or NOTIFY_GENERIC,4) end
local menu,detail,options
local listAt=0

-- Les trois parcours de montage partagent les mêmes outils et le même stock.
function S.SetupHome()
    if mount or S.DiffActive then return S.SceneMenu() end
    S.SimpleGuide=nil
    choice.plan=nil
    local f,w,h=frame(938,500,"Préparer un événement","Choisissez votre montage")
    window.lpHome=true
    local function route(x,y,bw,bh,pic,title,hint,fn)
        local b=button(f,x,y,bw,bh,title,fn)
        local img=pic and bh-75
        local zoom=1
        local name=U.fit(title,"LP.Lead",bw-36)
        local sub=U.fit(hint,"LP.Note",bw-24)
        b.Paint=function(self,a,c)
            U.tile(self,a,c,false)
            if pic then
                zoom=Lerp(math.min(1,FrameTime()*10),zoom,self:IsHovered() and 1.055 or 1)
                U.cover(pic,6,6,a-12,img,zoom)
            end
            text(name,13,c-56,ice,"LP.Lead")
            text(sub,13,c-29,muted,"LP.Note")
            text("›",a-19,c-59,self:IsHovered() and mint or muted,"LP.Title",1)
        end
    end
    local cw=math.floor((w-52)/3)
    local ch=h-238
    route(16,69,cw,ch,"mix","Montage rapide","Un kit à poser étape par étape",function()
        shut() S.SimpleGuide=true S.OpenGuide()
    end)
    route(26+cw,69,cw,ch,"sound","Installer le son","Kits d’enceintes et de caissons",function() shut() S.DiffMenu() end)
    route(36+cw*2,69,cw,ch,"stage","Monter une scène","Du podium au festival",menu)
    local half=math.floor((w-42)/2)
    route(16,h-157,half,71,nil,"Ajouter du matériel","Choisir un appareil dans le catalogue",function() shut() S.OpenCatalog() end)
    route(26+half,h-157,half,71,nil,"Gérer le matériel","Entretien, stock et diagnostic",function() shut() S.OpenServices() end)
    button(f,w-202,h-70,186,49,"Tout ranger…",function() send("packall") end)
    local resumeWidth=math.floor((w-228)*.58)
    button(f,26+resumeWidth,h-70,w-238-resumeWidth,49,"Ingénieur lumière",function()
        shut() S.OpenLightProgram()
    end)
    local resumeButton=button(f,16,h-70,resumeWidth,49,"Reprendre",function()
        if #resume==1 then send("join",resume[1].id) shut() else menu() end
    end)
    resumeButton.Think=function(self) self:SetEnabled(resume[1]~=nil) end
    resumeButton.Paint=function(self,a,b)
        local r=resume[1]
        local plan=r and S.ScenePlanById[r.plan]
        local t=not plan and "Aucun montage à reprendre" or #resume>1 and "Mes scènes ("..#resume..")" or
            ((r.done==r.total and "Gérer " or "Reprendre ")..plan.title)
        U.button(self,a,b,t,plan~=nil)
    end
    if listAt<RealTime() then listAt=RealTime()+2 send("list") end
end

-- ------------------------------------------------------------- Cartes
local cataloguePage=1
local pages={"Classiques","Cérémonies et rencontres","Concerts et spectacles"}
menu=function()
    if not next(resume) or listAt<RealTime() then send("list") listAt=RealTime()+2 end
    local ply=LocalPlayer()
    local admin=S.Staff(ply,"spawn")
    local plans={}
    for i,p in ipairs(S.StagePlans) do
        if S.ScenePlanAllowed(ply,p) and (not admin or math.ceil(i/6)==cataloguePage) then plans[#plans+1]=p end
    end
    local top=admin and 102 or 66
    local lines=math.max(1,math.ceil(#plans/3))
    local f,w,h=frame(988,top+lines*250+96,"Choisir une scène",
        admin and "Modèles personnalisables · Prix en version Essentiel" or "Petites soirées et clubs · Prix en version Essentiel")
    button(f,w-150,11,94,30,"Accueil",S.SetupHome)
    local cw=math.floor((w-52)/3)
    if admin then
        for index,name in ipairs(pages) do
            local page=index
            button(f,16+(page-1)*(cw+10),62,cw,32,name,function()
                if cataloguePage~=page then cataloguePage=page menu() end
            end,function() return cataloguePage==page end)
        end
    end
    local ih=math.floor(math.min(cw*9/16,180))
    if #plans==0 then
        f.Body=function() text("Aucune scène disponible",16,top+24,muted) end
    end
    for i,p in ipairs(plans) do
        local recommended=scenePresets[1]
        local rows=S.SceneRows(p,recommended.variant,scenePower(recommended.variant,recommended.power))
        local x,y=16+((i-1)%3)*(cw+10),top+math.floor((i-1)/3)*(ih+70)
        local b=vgui.Create("DButton",f)
        b.lpCaption=p.title
        b:SetPos(x,y) b:SetSize(cw,ih+62) b:SetText("")
        b.Paint=function(self,a,c)
            U.tile(self,a,c,false)
            image(p.id,5,5,a-10,ih-5)
            text(U.fit(p.title,"LP.Lead",a-22),11,ih+1,ice,"LP.Lead")
            text(U.fit(p.width.." × "..p.depth.." u  ·  "..#rows.rows.." pièces","LP.Note",a-20),10,ih+25,muted,"LP.Note")
            text("Louer · "..euros(rows.price).." €",10,ih+42,mint,"LP.Note")
        end
        b.DoClick=function() applyScenePreset(p,recommended) detail() end
    end
    local y=h-86
    local list={}
    for _,r in ipairs(resume) do list[#list+1]=r end
    if mount then
        button(f,16,y,w-32,34,"Reprendre • "..mount.plan.title,function() if mount.phase=="pose" then options() else shut() end end,function() return true end)
    elseif list[1] then
        local bw=(w-32-(math.min(#list,3)-1)*8)/math.min(#list,3)
        for i=1,math.min(#list,3) do
            local r=list[i]
            button(f,16+(i-1)*(bw+8),y,bw,34,"Reprendre "..S.ScenePlanById[r.plan].title.."   "..r.done.." / "..r.total,function() send("join",r.id) shut() end,function() return true end)
        end
    end
    local bw=(w-56)/4
    button(f,40+3*bw,h-44,bw,34,"Kits audio",function() shut() S.DiffMenu() end)
    button(f,16,h-44,bw,34,"Montage rapide",function() shut() S.SimpleGuide=true S.OpenGuide() end)
    button(f,24+bw,h-44,bw,34,"Ajouter du matériel",function() shut() S.OpenCatalog(menu) end)
    button(f,32+2*bw,h-44,bw,34,"Gérer le matériel",function() shut() S.OpenServices(menu) end)
end
local function modes()
    local p=LocalPlayer()
    local list={}
    if S.Staff(p,"spawn") then list[#list+1]={"admin","Admin"} end
    if S.Tech(p) then for _,m in ipairs({{"rent","Louer"},{"stock","Mon stock"},{"firm","Stock entreprise"},{"buy","Acheter"}}) do list[#list+1]=m end end
    return list
end
detail=function()
    local p=choice.plan
    if not S.ScenePlanAllowed(LocalPlayer(),p) then return menu() end
    local power=scenePower(choice.variant,choice.power)
    local rows=S.SceneRows(p,choice.variant,power)
    local f,w,h=frame(930,640,p.title,p.use)
    local list=modes()
    local ok
    for _,m in ipairs(list) do if m[1]==choice.mode then ok=true end end
    if not ok then choice.mode=list[1] and list[1][1] end
    local lw=math.floor(w*.56)
    local ih=math.floor(math.min(lw*9/16,h*.42))
    local effects,seen={},{}
    for _,row in ipairs(rows.rows) do
        local kind=S.Products[row.id].kind
        if S.StageFX[kind] and not seen[kind] then
            seen[kind]=true
            effects[#effects+1]=S.LightTracks[S.LightTrackByKind[kind]].name
        end
    end
    local effectsText=#effects>0 and U.fit("Effets inclus · "..table.concat(effects,", "),"LP.Note",lw-12)
    local ph=h-ih-(effectsText and 175 or 150)
    local cost=rows.price*(choice.mode=="buy" and S.Stage.buyFactor or 1)
    local free=choice.mode=="admin" or choice.mode=="stock" or choice.mode=="firm"
    local x=lw+30
    local rw=w-x-16
    local measures={
        {"Plateau",p.width.." × "..p.depth.." × "..p.deck.." u"},
        {"Emprise au sol",math.ceil(p.hi[2]-p.lo[2]).." × "..math.ceil(p.hi[1]-p.lo[1]).." u"},
        {"Hauteur libre",math.ceil(p.hi[3]).." u"},
        {"Matériel",rows.structure.." pièces + "..rows.gear.." appareils"},
        {"Alimentation",kw(rows.watts)..(#rows.loads>0 and " · "..#rows.loads.." groupe(s)" or " · secteur")}
    }
    for _,measure in ipairs(measures) do measure[2]=U.fit(measure[2],"LP.Note",rw-101) end
    f.Body=function()
        image(p.id,16,66,lw,ih)
        image(p.id.."_plan",16,74+ih,lw,ph)
        if effectsText then text(effectsText,22,h-96,mint,"LP.Note") end
        text(p.base and "Vue de dessus • public en bas" or "Vue de dessus • public à droite",22,h-72,muted,"LP.Note")
        for i,measure in ipairs(measures) do
            local y=66+(i-1)*18
            text(measure[1],x,y,muted,"LP.Note")
            text(measure[2],x+rw,y,ice,"LP.Note",TEXT_ALIGN_RIGHT)
        end
        text("Modèle de départ",x,160,mint)
        text("Équipement",x,212,muted) text("Habillage",x,329,muted) text("Achat, location ou stock",x,420,muted)
        local over=#rows.rows>S.Stage.limit and choice.mode~="admin"
        local summary=over and "Montage à plusieurs · Limite de "..S.Stage.limit.." pièces" or
            free and "Aucun paiement à la pose" or "Total "..euros(cost).." € · Paiement à la pose"
        text(U.fit(summary,"LP.Note",rw),x,h-82,over and amber or ice,"LP.Note")
    end
    local buttonW=(rw-12)/3
    for i,preset in ipairs(scenePresets) do
        local profile=preset
        button(f,x+(i-1)*(buttonW+6),180,buttonW,28,profile.name,function()
            applyScenePreset(p,profile)
            detail()
        end,function()
            return choice.variant==profile.variant and choice.skin==p.skin and choice.power==profile.power
        end):SetTooltip(profile.tip)
    end
    for i,v in ipairs(S.SceneVariants) do
        local id=v[1]
        button(f,x,232+(i-1)*31,rw,27,v[2].."   •   "..#S.SceneRows(p,id,scenePower(id,choice.power)).rows.." pièces",function() choice.variant=id detail() end,function() return choice.variant==id end)
    end
    for i,n in ipairs(S.SceneSkins) do
        local skin=i-1
        button(f,x+(i-1)*(buttonW+6),350,buttonW,28,n,function() choice.skin=skin detail() end,function() return choice.skin==skin end)
    end
    button(f,x,384,rw,28,power and "Groupes électrogènes inclus" or "Alimentation sur secteur",function() choice.power=not choice.power detail() end,
        function() return power end,S.Stage.requirePower or choice.variant=="structure")
    for i,m in ipairs(list) do
        local id=m[1]
        button(f,x+((i-1)%3)*(buttonW+6),442+math.floor((i-1)/3)*33,buttonW,29,m[2],function() choice.mode=id detail() end,function() return choice.mode==id end)
    end
    if #list==0 then f.PaintOver=function() text("Montage réservé aux techniciens et aux administrateurs.",x,444,amber) end end
    button(f,16,h-50,130,36,"Retour",menu)
    button(f,x,h-56,rw,42,"Choisir l’emplacement",function()
        mount={phase="sol",plan=p,variant=choice.variant,skin=choice.skin,power=power,mode=choice.mode,cost=free and 0 or cost,
            yaw=math.floor((LocalPlayer():EyeAngles().y+180)/15+.5)*15%360}
        S.Mount=mount
        shut()
    end,function() return #list>0 end,#list==0)
end

-- --------------------------------------------------------- Suivi du site
local function placed()
    local t={}
    for key,index in pairs(mount.rows or {}) do
        local e=Entity(index)
        if IsValid(e) and e.LPDevice then t[key]=e end
    end
    return t
end
local function pendingLink(set,has)
    local desk=has.regie
    for _,row in ipairs(set.rows) do
        local e=has[row.key]
        if e and row.gear and e.LPKind~="supply" then
            if IsValid(desk) and e~=desk and e:GetDesk()~=desk then return row,e end
            local g=has[set.circuit[row.key] or ""]
            if IsValid(g) and e:GetSupply()~=g then return row,e end
        end
    end
end
local function advance()
    if not mount or mount.phase~="pose" then return end
    local set=S.SceneRows(mount.plan,mount.variant,mount.power)
    local has=placed()
    mount.set,mount.has=set,has
    local n=0
    for _ in pairs(has) do n=n+1 end
    mount.done,mount.total=n,#set.rows
    mount.err,mount.warn,mount.row,mount.task,mount.reuse=nil,nil,nil,nil,nil
    if mount.strike then mount.title,mount.hint="Démontage en cours","Clic droit • Options pour suspendre." return end
    if not S.ScenePlanAllowed(LocalPlayer(),mount.plan) then
        mount.title,mount.hint="Montage réservé aux administrateurs","Ouvrez les options pour démonter la scène."
        return
    end
    local want=mount.pick and set.byKey[mount.pick]
    if not want or has[mount.pick] or S.SceneMissing(mount,want,has) then want=nil mount.pick=nil end
    local row=want or S.SceneNext(mount,set,has,mount.skip)
    if row then
        local item=S.Products[row.id]
        mount.row=row
        mount.title=S.SceneSteps[row.step].."  •  "..item.ref
        local pick=mount.hooks and mount.hooks[row.key]
        mount.spot,mount.ang=S.SceneSpot(mount,row,pick)
        local filter=S.SceneFilter()
        local aimed=LocalPlayer():GetEyeTrace().Entity
        if IsValid(aimed) and aimed.LPProduct==row.id and aimed:GetNWInt("lp_scene_site",0)==0 and LocalPlayer():EyePos():DistToSqr(aimed:WorldSpaceCenter())<300^2 then
            mount.reuse=aimed
            mount.hint="Clic gauche • Réutiliser cet appareil déjà présent, sans débit"
            return
        end
        mount.err,mount.warn=S.ScenePiece(mount,row,filter,nil,pick)
        local credit=mount.credit and mount.credit[row.id] or 0
        local cost=S.Price(item)*(mount.mode=="buy" and S.Stage.buyFactor or 1)
        local price=(mount.mode=="rent" or mount.mode=="buy") and (credit>0 and "déjà payé" or cost.." €") or S.SceneModes[mount.mode]
        mount.hint=mount.err or (mount.warn and mount.warn.."   " or "").."Clic gauche • Poser ("..price..")"
        return
    end
    local link,e=pendingLink(set,has)
    if link then
        mount.task={"link",link.key}
        mount.target=e
        mount.title="Raccordement  •  "..S.Products[link.id].ref
        mount.hint="Clic gauche • Relier signal"..(set.circuit[link.key] and ", courant" or "").." et câble, ou E sur la régie puis sur l'appareil"
        return
    end
    for _,r in ipairs(set.rows) do
        local g=has[r.key]
        if g and g.LPKind=="supply" and not g:GetRunning() then
            mount.task={"start"}
            mount.target=g
            mount.title="Alimentation  •  Démarrer les groupes"
            mount.hint="Clic gauche • Démarrer, ou Alt + E sur chaque groupe"
            return
        end
    end
    mount.complete=true
    local desk=has.regie
    mount.title="Contrôle final  •  Scène prête"
    mount.hint="Clic gauche • Terminer le guide"
    if IsValid(desk) then
        if desk:GetBlackout() then mount.hint="Noir total actif sur la régie. Clic gauche pour terminer."
        elseif desk:GetMaster()==0 then mount.hint="Volume général à zéro. Clic gauche pour terminer."
        elseif not S.On(desk) then mount.hint="Régie sans courant. Vérifiez le groupe électrogène." end
    end
end
local function finish(keep)
    if mount and mount.id and not keep then send("leave",mount.id) end
    mount=nil
    S.Mount=nil
    S.ClearSceneGhosts()
end
local function packSummary(t)
    local f,w,h=frame(530,380,"Fin de l’événement","Tout votre matériel déployé sur cette carte sera retiré.")
    window.lpPacking=true
    local rows={{"Retour au stock personnel",t.stock},{"Retour au parc de l’entreprise",t.firm},
        {"Locations restituées sans remboursement",t.rent},{"Éléments en pose libre",t.free},{"Appareils dans les caisses",t.cargo}}
    f.Body=function()
        draw.RoundedBox(9,16,70,w-32,185,panel)
        text("Matériel installé",32,81,ice,"LP.Lead")
        text(tostring(t.count),w-32,81,mint,"LP.Lead",2)
        for i,row in ipairs(rows) do
            local y=86+i*27
            text(row[1],32,y,row[2]>0 and ice or muted)
            text(tostring(row[2]),w-32,y,row[2]>0 and mint or muted,nil,2)
        end
        text("La musique et les effets s’arrêteront.",18,269,amber)
        text("Les câbles et les structures seront également retirés.",18,291,muted)
    end
    local half=math.floor((w-42)/2)
    button(f,16,h-55,half,39,"Annuler",S.SetupHome)
    button(f,26+half,h-55,half,39,"Confirmer le rangement",function(self)
        self:SetEnabled(false)
        send("packall",t.id)
    end)
end
net.Receive("lp_sono_site",function()
    local kind,data=net.ReadString(),net.ReadString()
    if kind=="packPreview" then
        if IsValid(window) and window.lpHome and S.ToolEquipped(LocalPlayer()) then packSummary(util.JSONToTable(data)) end
    elseif kind=="packError" then
        if IsValid(window) and window.lpPacking then S.SetupHome() end
        notify(data,true)
    elseif kind=="packed" then
        resume={} listAt=0
        if IsValid(window) and window.lpPacking then shut() end
        notify("Rangement terminé • "..data.." élément(s) retiré(s).")
    elseif kind=="list" then
        resume=util.JSONToTable(data) or {}
        if IsValid(window) and not window.lpHome and not window.lpPacking and #resume>0 and not mount and not choice.plan then menu() end
    elseif kind=="end" then
        if mount and tostring(mount.id)==data then
            mount=nil S.Mount=nil S.ClearSceneGhosts()
            if IsValid(window) then shut() end
        end
    elseif kind=="state" then
        local t=util.JSONToTable(data)
        local plan=t and S.ScenePlanById[t.plan]
        if not plan then return end
        local old=mount and mount.id==t.id and mount or {}
        local hooks=old.hooks or {}
        mount={phase="pose",id=t.id,plan=plan,variant=t.variant,power=t.power,skin=t.skin,jupe=t.jupe,mode=t.mode,credit=t.credit or {},
            pos=Vector(t.x,t.y,t.z),yaw=t.yaw,rows=t.rows or {},hooks=hooks,pick=old.pick,strike=t.strike,last=t.last,skip={}}
        for key,c in pairs(t.choice or {}) do hooks[key]=c end
        for _,key in ipairs(t.skip or {}) do mount.skip[key]=true end
        S.Mount=mount
        choice.plan=nil
        advance()
        if IsValid(window) then options() end
    end
end)

local function putRow()
    local row=mount.row
    local pick=mount.hooks and mount.hooks[row.key]
    if pick then send("put",mount.id,row.key,pick[1],pick[2]) else send("put",mount.id,row.key) end
end
-- Un seul contrôle en cours. Un déplacement remplace le travail précédent.
local function probe(m,spot,budget,quick)
    local site={plan=m.plan,yaw=m.yaw,pos=Vector(spot.x,spot.y,spot.z)}
    local filter=S.SceneFilter()
    local z,err,spread,point,row=S.SceneGround(site,m.rows,filter,budget)
    local result={status={},spot=spot,z=z}
    if err or spread>S.SceneSlope.red or math.abs(z-spot.z)>48 then
        result.err=err or "Sol irrégulier • choisissez une zone plus plane."
        result.point=point
        if row then result.status[row.key]=3 end
        return result
    end
    site.pos.z=z
    if spread>S.SceneSlope.green then result.warn="Terrain à caler • "..math.floor(spread+.5).." u d’écart" end
    for _,piece in ipairs(m.rows) do
        local reason,warn,hit=S.ScenePiece(site,piece,filter,budget)
        result.status[piece.key]=reason and 3 or warn and 2 or 1
        if reason and not result.err then
            result.err=S.Products[piece.id].ref.." • "..reason
            result.point=hit or S.SceneSpot(site,piece)
            if quick then break end
        end
    end
    return result
end
local function checkSpot(m,pos,search,delay)
    local prior=m.point
    m.rows=m.rows or S.SceneRows(m.plan,m.variant,m.power).rows
    m.spot,m.tested,m.status=pos,m.yaw,{}
    m.ready,m.err,m.warn,m.point,m.z,m.found=nil,nil,nil,nil,nil,nil
    m.searching=search
    m.wait=RealTime()+(delay or 0)
    m.job=coroutine.create(function()
        local n=0
        local function budget()
            n=n+1
            if n>=96 then n=0 coroutine.yield() end
        end
        local result=probe(m,pos,budget,search)
        if not search or not result.err then return result end
        local hit=result.point or prior
        local angle=hit and math.atan2(pos.y-hit.y,pos.x-hit.x) or math.rad(m.yaw)
        local step=math.Clamp(m.plan.width/8,32,96)
        for radius=1,3 do
            for _,dir in ipairs({0,1,-1,2,-2,3,-3,4}) do
                local a=angle+dir*math.pi/4
                local target=pos+Vector(math.floor(math.cos(a)*radius*step+.5),math.floor(math.sin(a)*radius*step+.5),0)
                if LocalPlayer():EyePos():DistToSqr(target)<2490^2 then
                    local alt=probe(m,target,budget,true)
                    if not alt.err then alt.found=true return alt end
                end
            end
        end
        result.err="Aucune place libre autour. Déplacez la scène ou tournez-la."
        return result
    end)
end
local function ground()
    local m=mount
    if m.locked then return end
    if not m.fixed and not IsValid(window) then
        local p=LocalPlayer()
        local tr=util.TraceLine({start=p:EyePos(),endpos=p:EyePos()+p:GetAimVector()*2400,filter=function(e) return e~=p and not e.LPSceneGhost end,mask=MASK_SOLID})
        if not tr.Hit or tr.HitSky or tr.HitNormal.z<.8 then
            m.spot,m.job,m.ready,m.point,m.searching=nil,nil,nil,nil,nil
            m.err="Visez un sol plat à moins de 2 400 unités."
            return
        end
        if not m.spot or m.spot:DistToSqr(tr.HitPos)>4^2 or m.tested~=m.yaw then
            checkSpot(m,tr.HitPos,false,.075)
        end
    end
    if not m.spot then return end
    if m.tested~=m.yaw then checkSpot(m,m.spot) end
    if m.job and m.wait<=RealTime() then
        local ok,r=coroutine.resume(m.job)
        if not ok then
            m.job,m.searching,m.err=nil,nil,"Contrôle impossible."
            ErrorNoHalt("[LP Sono] "..tostring(r).."\n")
        elseif coroutine.status(m.job)=="dead" then
            m.job,m.searching=nil,nil
            m.status,m.err,m.z,m.spot=r.status,r.err,r.z,r.spot
            m.point,m.warn,m.ready,m.found=r.point,r.warn,not r.err,r.found
            m.recheck=RealTime()+1.5
        end
    elseif not m.job and m.recheck and RealTime()>m.recheck then
        -- Recontrôler uniquement après un blocage mobile.
        if m.err and m.err:find("joueur",1,true) then checkSpot(m,m.spot) end
        m.recheck=nil
    end
end

local function primary()
    if mount.phase=="sol" then
        if not S.ScenePlanAllowed(LocalPlayer(),mount.plan) then return notify("Montage réservé aux administrateurs.",true) end
        if not mount.spot then return notify("Visez le sol pour placer la scène.",true) end
        mount.fixed=true
        if mount.searching then return end
        if mount.err then return checkSpot(mount,mount.spot,true) end
        if not mount.ready then return end
        if LocalPlayer():EyePos():DistToSqr(mount.spot)>2500^2 then return notify("Rapprochez-vous de la scène.",true) end
        local m=mount
        local function go()
            if mount~=m or m.phase~="sol" then return end
            send("begin",m.plan.id,m.variant,m.mode,m.skin,m.power and 1 or 0,m.yaw,m.spot.x,m.spot.y,m.spot.z)
        end
        if m.cost>0 then
            m.locked=true
            window=S.UI.confirm((m.mode=="buy" and "Acheter" or "Louer").." "..m.plan.title.." pour "..euros(m.cost).." € au total ?\nChaque pièce est débitée à sa pose. Rien n'est débité maintenant."..(m.mode=="rent" and "\nLa location prend fin à la déconnexion, sans remboursement." or ""),"Confirmer le montage",
                "Confirmer",function() m.locked=nil window=nil go() end,"Annuler",function() m.locked=nil window=nil end)
        else go() end
        return
    end
    if mount.strike then return end
    if mount.reuse then return send("adopt",mount.id,mount.row.key) end
    if mount.row then
        if mount.err then return notify(mount.err,true) end
        return putRow()
    end
    if mount.task then return send(mount.task[1],mount.id,mount.task[2]) end
    if mount.complete then notify(mount.plan.title.." terminée. Clic droit avec le porte-bloc pour la modifier ou la démonter.") finish() end
end

-- --------------------------------------------------- Options du chantier
local function rotate(n) if mount and mount.phase=="sol" then mount.yaw=(mount.yaw+n)%360 mount.ready=nil end end
local function hookList()
    local row=mount.row
    local f,w,h=frame(520,460,"POINT D'ACCROCHE",S.Products[row.id].ref)
    local list=vgui.Create("DScrollPanel",f)
    list:SetPos(16,68) list:SetSize(w-32,h-124)
    local current=mount.hooks[row.key] or row.at
    for _,c in ipairs(S.SceneChoices(mount,mount.set,row,mount.has,mount.hooks)) do
        local at=c
        local b=button(list,0,0,1,34,S.Products[mount.plan.byKey[c[1]].id].ref.."   •   "..c[2]:gsub("_"," "),function() mount.hooks[row.key]=at advance() options() end,
            function() return current[1]==at[1] and current[2]==at[2] end)
        b:Dock(TOP) b:DockMargin(0,0,5,5)
    end
    button(f,16,h-48,w-32,34,"Retour",function() options() end)
end
local function pieceList()
    local f,w,h=frame(560,560,"PIÈCES DE LA SCÈNE",mount.done.." / "..mount.total.." montées")
    local list=vgui.Create("DScrollPanel",f)
    list:SetPos(16,68) list:SetSize(w-32,h-124)
    for _,r in ipairs(mount.set.rows) do
        local row=r
        local done=mount.has[r.key]
        local missing=not done and S.SceneMissing(mount,r,mount.has)
        local b=button(list,0,0,1,30,(done and "✓  " or "")..S.SceneSteps[r.step].."  •  "..S.Products[r.id].ref..(missing and "   (après "..missing..")" or mount.skip[r.key] and "   (ignoré)" or ""),
            function() if mount.skip[row.key] then send("skip",mount.id,row.key) end mount.pick=row.key advance() shut() end,function() return mount.row==row end,done or missing)
        b:Dock(TOP) b:DockMargin(0,0,5,4)
    end
    button(f,16,h-48,w-32,34,"Retour",function() options() end)
end
local function strike()
    local n,other=0,0
    for _,e in pairs(mount.has) do if S.Access(LocalPlayer(),e) or S.Staff(LocalPlayer(),"spawn") or e.lpRenter==nil then n=n+1 else other=other+1 end end
    mount.preview=true
    shut()
    window=S.UI.confirm("Démonter "..n.." pièces de "..mount.plan.title.." dans l'ordre inverse ?\nElles sont entourées en rouge. Le matériel indépendant n'est jamais retiré et bloque le démontage."..(mount.mode=="rent" and "\nLa location n'est pas remboursée." or ""),
        "Démontage","Démonter",function() window=nil if mount then mount.preview=nil send("strike",mount.id) end end,"Annuler",function() window=nil if mount then mount.preview=nil end end)
end
options=function()
    if not mount then return menu() end
    if mount.phase=="sol" then
        local m=mount
        m.fixed=m.spot~=nil
        local f,w,h=frame(354,486,"Ajuster la scène",m.plan.title)
        if f==window then f:SetPos(12,math.max(6,(ScrH()-h)/2)) end
        m.step=m.step or 32
        f.Body=function()
            text("Déplacer selon la vue",16,74,mint)
            text("Pas de "..m.step.." u",w-16,74,muted,"LP.Note",2)
            text("Orientation",16,218,mint)
            text(m.yaw.."°",w-16,218,ice,"LP.Button",2)
            local state=m.searching and "Recherche en cours…" or m.err or (m.ready and "Emplacement disponible" or "Vérification…")
            text(U.fit(state,"LP.Note",w-32),16,338,m.err and red or m.ready and mint or amber,"LP.Note")
        end
        local function shift(forward,right)
            if not m.spot then return end
            local a=Angle(0,LocalPlayer():EyeAngles().y,0)
            local pos=m.spot+(a:Forward()*forward+a:Right()*right)*m.step
            if LocalPlayer():EyePos():DistToSqr(pos)>2490^2 then return notify("Rapprochez-vous du lieu de pose.",true) end
            checkSpot(m,pos)
        end
        for _,cmd in ipairs({{"Avancer",1,0,126,97},{"Gauche",0,-1,16,134},{"Droite",0,1,236,134},{"Reculer",-1,0,126,171}}) do
            local c=cmd
            button(f,c[4],c[5],102,33,c[1],function() shift(c[2],c[3]) end,nil,not m.spot)
        end
        button(f,126,134,102,33,"Pas fin",function() m.step=m.step==32 and 4 or 32 end,function() return m.step==4 end)
        for i,r in ipairs({{"−90°",-90},{"−15°",-15},{"+15°",15},{"+90°",90}}) do
            local n=r[2]
            button(f,16+(i-1)*82,242,76,34,r[1],function() rotate(n) end)
        end
        button(f,16,289,w-32,38,"Trouver une place à proximité",function()
            if m.spot and not m.searching then checkSpot(m,m.spot,true) end
        end,nil,not m.spot)
        local validate=button(f,16,364,w-32,38,"Valider cet emplacement",function()
            if m.ready then shut() primary() end
        end,function() return m.ready end)
        validate.Think=function(self) self:SetEnabled(m.ready==true) end
        button(f,16,409,158,30,"Suivre le viseur",function() m.fixed=nil m.spot=nil m.job=nil m.ready=nil shut() end)
        button(f,180,409,158,30,"Voir en jeu",shut)
        button(f,16,446,158,28,"Changer de scène",function() local p=mount.plan finish(true) choice.plan=p detail() end)
        button(f,180,446,158,28,"Quitter",function() finish(true) shut() end)
        return
    end
    advance()
    local allowed=S.ScenePlanAllowed(LocalPlayer(),mount.plan)
    local f,w,h=frame(620,482,mount.plan.title,S.SceneModes[mount.mode].."   •   "..mount.done.." / "..mount.total.." pièces")
    f.Body=function(a)
        if not mount then return end
        draw.RoundedBox(8,16,66,a-32,62,panel)
        text(mount.title or "",28,74,ice)
        text(mount.hint or "",28,98,mount.err and amber or mint,"LP.Note")
        if allowed and not mount.strike then
            text("HABILLAGE",16,262,muted) text("ÉQUIPEMENT",16,326,muted)
        end
    end
    local half=(w-40)/2
    local id=mount.id
    if mount.strike then
        button(f,16,140,w-32,40,"Suspendre le démontage",function() send("strike",id) end,function() return true end)
        return
    end
    if not allowed then
        button(f,16,140,w-32,40,"Voir la scène",shut)
        button(f,16,h-52,half,36,"Démonter la scène…",strike)
        button(f,24+half,h-52,half,36,"Pause • conserver la scène",function() finish() shut() end)
        return
    end
    button(f,16,140,w-32,40,"Continuer le montage",shut,function() return true end)
    button(f,16,186,half,32,"Annuler la dernière pose",function() send("undo",id) end,nil,not mount.last)
    button(f,24+half,186,half,32,"Choisir une autre pièce",pieceList)
    button(f,16,223,half,32,"Changer le point d'accroche",hookList,nil,not (mount.row and mount.row.at))
    button(f,24+half,223,half,32,"Ignorer cet équipement",function() send("skip",id,mount.row.key) end,nil,not (mount.row and mount.row.gear))
    local q=(w-32-18)/4
    for i,n in ipairs(S.SceneSkins) do button(f,16+(i-1)*(q+6),282,q,32,n,function() send("look",id,i-1) end,function() return mount and mount.skin==i-1 end) end
    button(f,16+3*(q+6),282,q,32,mount.jupe and "Retirer jupes" or "Remettre jupes",function() send("look",id,"jupe") end)
    local t=(w-32-12)/3
    for i,v in ipairs(S.SceneVariants) do button(f,16+(i-1)*(t+6),346,t,32,v[2],function() send("variant",id,v[1]) end,function() return mount and mount.variant==v[1] end) end
    if mount.mode=="admin" and S.Staff(LocalPlayer(),"spawn") then button(f,16,386,half,34,"Tout monter • Admin",function() send("all",id) shut() end)
    else button(f,16,386,half,34,"Ajouter du matériel",function() shut() S.OpenCatalog(options) end) end
    button(f,24+half,386,half,34,"Relier tout le matériel posé",function() send("link",id,"all") end)
    button(f,16,h-52,half,36,"Démonter la scène…",strike)
    button(f,24+half,h-52,half,36,"Pause • conserver la scène",function() finish() shut() end)
end
function S.SceneMenu()
    if RealTime()-closedAt<.15 then return end
    if IsValid(window) then return shut() end
    if mount then options() else choice.plan=nil menu() end
end

-- ------------------------------------------------------------- Fantômes
local ghosts={}
function S.ClearSceneGhosts()
    for _,g in pairs(ghosts) do if IsValid(g) then g:Remove() end end
    ghosts={}
end
hook.Add("ShutDown","LPSono.Scene",S.ClearSceneGhosts)
-- Un seul modèle client par référence, redessiné à chaque position.
local function ghost(id)
    local g=ghosts[id]
    if IsValid(g) then return g end
    local item=S.Products[id]
    local path=item.kind=="desk" and id~="dmx" and item.model:gsub("desk%.mdl$","desk_stand.mdl") or item.model
    if not util.IsValidModel(path) and not file.Exists(path,"GAME") then return end
    g=ClientsideModel(path,RENDERGROUP_OPAQUE)
    if not IsValid(g) then return end
    g.LPSceneGhost=true
    g:SetNoDraw(true)
    ghosts[id]=g
    return g
end
local function paint(row,pos,ang,c,blend)
    local g=ghost(row.id)
    if not g then return end
    g:SetSkin(mount.skin or 0)
    g:SetPos(pos) g:SetAngles(ang) g:SetupBones()
    render.SetBlend(blend)
    render.SetColorModulation(c.r/255,c.g/255,c.b/255)
    g:DrawModel()
end

local held={}
local function free()
    return not IsValid(window) and not IsValid(S.Frame) and not S.RouteDraft and not gui.IsGameUIVisible() and not vgui.CursorVisible()
        and not vgui.GetKeyboardFocus() and LocalPlayer():Alive() and not LocalPlayer():InVehicle() and not S.GuideActive() and not S.DiffActive and not IsValid(S.DiffWindow)
end
local block={}
hook.Add("CreateMove","LPSono.SceneClicks",function(cmd)
    if not mount and not next(block) then return end
    if not S.ToolEquipped(LocalPlayer()) then
        if next(held) or next(block) then held,block={},{} end
        return
    end
    local active=mount and free()
    for _,key in ipairs({IN_ATTACK,IN_ATTACK2,IN_RELOAD}) do
        local down=cmd:KeyDown(key)
        local pressed=down and not held[key]
        local released=not down and held[key]
        held[key]=down
        if not down then block[key]=nil end
        if active and key~=IN_RELOAD and down then block[key]=true end
        if active and pressed and key==IN_ATTACK2 then options()
        elseif active and pressed and key==IN_ATTACK then primary()
        elseif key==IN_RELOAD then
            if mount and mount.phase=="sol" and active then
                if pressed then rotate(cmd:KeyDown(IN_SPEED) and 90 or 15) end
                if down then block[key]=true end
            elseif pressed then if mount then mount.reloadAt=RealTime() end
            elseif down and mount and cmd:KeyDown(IN_USE) then mount.reloadAt=nil      -- R + E : branchement électrique
            elseif released and active and mount.reloadAt and RealTime()-mount.reloadAt<.5 and mount.last then send("undo",mount.id) end
        end
        if block[key] then cmd:RemoveKey(key) end
        active=mount and active
    end
end)
local nextTick=0
hook.Add("Think","LPSono.Scene",function()
    if (mount or IsValid(window)) and not S.ToolEquipped(LocalPlayer()) then
        if IsValid(window) then shut() end
        if mount then mount.locked=nil mount.preview=nil mount.reloadAt=nil end
        if next(ghosts) then S.ClearSceneGhosts() end
        return
    end
    if not mount then return end
    if mount.phase=="sol" then
        ground()
    elseif RealTime()>nextTick then
        nextTick=RealTime()+.35
        advance()
    end
end)
hook.Add("HUDPaint","LPSono.Scene",function()
    if mount and mount.phase=="sol" and mount.spot and S.ToolEquipped(LocalPlayer()) then
        local site={pos=mount.spot,yaw=mount.yaw}
        local pt=S.ScenePos(site,mount.plan.depth/2+34,0,16):ToScreen()
        if pt.visible then draw.SimpleTextOutlined("PUBLIC","LP.Button",pt.x,pt.y,mint,1,1,2,ink) end
        if mount.point then
            local at=(mount.point+Vector(0,0,88)):ToScreen()
            if at.visible then
                draw.RoundedBox(6,at.x-57,at.y-27,114,26,ink)
                text("Obstacle ici",at.x,at.y-24,red,"LP.Button",1)
            end
        end
    end
    if not mount or not S.ToolEquipped(LocalPlayer()) or IsValid(window) or IsValid(S.Frame) or S.RouteDraft or S.GuideActive() or S.DiffActive then return end
    local w=math.min(560,ScrW()-16)
    local x=math.floor(ScrW()/2-w/2)
    draw.RoundedBox(8,x,24,w,92,ink)
    if mount.phase=="sol" then
        local m=mount
        text(m.plan.title,x+14,33,mint)
        text((m.fixed and "Position fixe" or "Suivi du viseur").."   /   "..m.yaw.."°",x+w-14,33,muted,"LP.Note",2)
        local state=m.searching and "Recherche d’une place libre…" or m.err or m.warn or (m.ready and (m.found and "Place libre trouvée • vérifiez la position" or "Emplacement disponible") or "Vérification du sol et des obstacles…")
        text(U.fit(state,"LP.Button",w-28),x+14,54,m.err and red or m.warn and amber or ice)
        local action=m.ready and "Valider" or m.searching and "Recherche en cours" or m.err and m.spot and "Chercher une place" or "Fixer la position"
        text("Clic gauche • "..action.."     Clic droit • Ajuster     R • Tourner",x+14,75,muted)
        draw.RoundedBox(2,x+14,102,w-28,4,m.err and red or m.ready and mint or amber)
        return
    end
    text(mount.plan.title.."     "..(mount.done or 0).." / "..(mount.total or 0),x+14,33,mint)
    text("Clic droit • options     R • annuler la dernière pose",x+w-14,33,muted,"LP.Note",2)
    text(mount.title or "",x+14,54,ice)
    text(mount.hint or "",x+14,75,mount.err and red or mount.warn and amber or ice,"LP.Note")
    draw.RoundedBox(2,x+14,102,w-28,4,rail)
    draw.RoundedBox(2,x+14,102,(w-28)*(mount.done or 0)/math.max(1,mount.total or 1),4,mint)
    if mount.task and IsValid(mount.target) then
        local pt=mount.target:WorldSpaceCenter():ToScreen()
        if pt.visible then draw.SimpleTextOutlined("▼  "..S.Product(mount.target).ref,"DermaDefaultBold",pt.x,pt.y-20,mint,1,1,1,ink) end
    end
end)
local function footprint(site)
    local color=mount.err and red or mount.ready and mint or amber
    local offset=(mount.spot.z-site.pos.z)+3
    for _,row in ipairs(mount.rows or {}) do
        if row.f then
            local c=mount.status[row.key]==3 and red or mount.ready and mint or muted
            local x,y,X,Y=math.huge,math.huge,-math.huge,-math.huge
            for _,b in ipairs(row.b) do
                x,y,X,Y=math.min(x,b[1]),math.min(y,b[2]),math.max(X,b[4]),math.max(Y,b[5])
            end
            if x<X then
                local a,b=S.ScenePos(site,x,y,offset),S.ScenePos(site,X,y,offset)
                local d,e=S.ScenePos(site,X,Y,offset),S.ScenePos(site,x,Y,offset)
                render.DrawLine(a,b,c,true) render.DrawLine(b,d,c,true)
                render.DrawLine(d,e,c,true) render.DrawLine(e,a,c,true)
            end
        end
    end
    local x,y=site.plan.depth/2,site.plan.width/2
    for i=-1,1,2 do
        for j=-1,1,2 do
            local p=S.ScenePos(site,i*x,j*y,offset)
            render.DrawLine(p,S.ScenePos(site,i*(x-26),j*y,offset),color,true)
            render.DrawLine(p,S.ScenePos(site,i*x,j*(y-26),offset),color,true)
        end
    end
    if mount.point then
        local p=mount.point
        render.DrawWireframeBox(p,Angle(0,0,0),Vector(-11,-11,-6),Vector(11,11,30),red,true)
        render.DrawLine(p,p+Vector(0,0,88),red,true)
    end
end
local function arrow(site,c)
    local plan=site.plan
    local x=plan.bothSides and 480 or plan.hi[1]
    local a,b=S.ScenePos(site,x+20,0,3),S.ScenePos(site,x+110,0,3)
    local l,r=S.ScenePos(site,x+80,-22,3),S.ScenePos(site,x+80,22,3)
    render.DrawLine(a,b,c) render.DrawLine(b,l,c) render.DrawLine(b,r,c)
end
hook.Add("PostDrawTranslucentRenderables","LPSono.Scene",function(depth,sky)
    if depth or sky or not mount or not S.ToolEquipped(LocalPlayer()) or IsValid(S.Frame) or S.RouteDraft then return end
    local r,g,b=render.GetColorModulation()
    local blend=render.GetBlend()
    if mount.phase=="sol" and mount.spot then
        local site={plan=mount.plan,yaw=mount.yaw,pos=Vector(mount.spot.x,mount.spot.y,mount.z or mount.spot.z)}
        for _,row in ipairs(mount.rows or {}) do
            local st=mount.status and mount.status[row.key]
            local pos,ang=S.SceneSpot(site,row)
            paint(row,pos,ang,st==3 and red or st==2 and amber or st==1 and mint or muted,.42)
        end
        render.SetColorModulation(r,g,b) render.SetBlend(blend)
        footprint(site)
        arrow(site,mount.err and red or mint)
    elseif mount.phase=="pose" then
        if mount.row and mount.spot and not mount.reuse then paint(mount.row,mount.spot,mount.ang,mount.err and red or mount.warn and amber or mint,.55) end
        render.SetColorModulation(r,g,b) render.SetBlend(blend)
        if mount.reuse and IsValid(mount.reuse) then render.DrawWireframeBox(mount.reuse:GetPos(),mount.reuse:GetAngles(),mount.reuse:OBBMins(),mount.reuse:OBBMaxs(),mint,true) end
        if mount.preview then
            for _,e in pairs(mount.has or {}) do if IsValid(e) then render.DrawWireframeBox(e:GetPos(),e:GetAngles(),e:OBBMins(),e:OBBMaxs(),red,true) end end
        end
    end
end)

-- ---------------------------------------- Rendu des modules et des écrans
for id in pairs(S.SceneModules) do
    local class=scripted_ents.GetStored and scripted_ents.GetStored("lp_sono_"..id)
    if class and class.t then
        class.t.Draw=function(self) if EyePos():DistToSqr(self:GetPos())<9000^2 then self:DrawModel() end end
    end
end
local wall=S.DrawWall
local palette={}
-- Écrans de grand format : au plus 24 bandes par image, quelle que soit la surface.
function S.DrawWall(e)
    local size=S.Product(e).wall
    if not size then return wall(e) end
    if not S.EffectsEnabled() or not S.MotionEnabled() or e:GetMuted() or not S.On(e) or e:GetTrim()==0 then return end
    local d=e:GetDesk()
    if not IsValid(d) or not S.On(d) or d:GetBlackout() or d:GetPower()==0 then return end
    local eye=EyePos()-e:GetPos()
    local far=eye:LengthSqr()
    if eye:Dot(e:GetForward())<=0 or far>4000^2 then return end
    local clock=S.Clock(d)
    local beat=S.ShowBeat(d,CurTime())
    local gain=e:GetTrim()*d:GetPower()/10000
    local audio=S.Audio[clock]
    local reactive=d:GetReactive() and d:GetScene()~="Fixe"
    local hue=e:GetTint()<0 and d:GetHue() or e:GetTint()
    local bands=far>1600^2 and 12 or 24
    local fixed=d:GetScene()=="Fixe"
    local a=e:GetAngles()
    a:RotateAroundAxis(a:Up(),90)
    a:RotateAroundAxis(a:Forward(),90)
    local w,h=size.w*5-6,size.h*5-6
    local step=w/bands
    cam.Start3D2D(e:LocalToWorld(Vector(2.32,0,size.h/2)),a,.2)
    for i=0,bands-1 do
        local t=i/bands*size.w/80
        local bar=fixed and h or reactive and h*S.WallBand(audio,i,bands) or h*(.53+.3*math.sin(4*t+beat*1.57)+.15*math.cos(9*t-beat*3.14))
        local key=math.floor((hue+45*t+.5)/3)*3%360
        local c=palette[key]
        if not c then c=HSVToColor(key,.82,1) palette[key]=c end
        surface.SetDrawColor(c.r*gain,c.g*gain,c.b*gain,255)
        surface.DrawRect(-w/2+i*step,h/2-bar,step-1,bar)
    end
    cam.End3D2D()
end

