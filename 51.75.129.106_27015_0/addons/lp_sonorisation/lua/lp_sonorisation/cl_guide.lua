-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/cl_guide.lua
local S=LP_Sono
local U=S.UI
local ink,panel,rail=U.bg,U.panel,U.rail
local mint,ice,muted,amber,red=U.primary,U.white,U.soft,U.gold,U.danger
local plans={
    {"Petit événement","Régie et deux enceintes","desk","speaker","speaker"},
    {"Soirée DJ","Ajoute un caisson et deux projecteurs","desk","speaker","speaker","sub","wash","wash"},
    {"Animation avec micro","Régie, deux enceintes et micro sans fil","desk","speaker","speaker","voxhf"}
}
local line,plan,power="club",1,S.Stage.requirePower
if S.CloseGuide then S.CloseGuide() end
local guide,window,pending
local function parts()
    local rows={}
    if power then rows[1]=S.Products.supply end
    for i=3,#plans[plan] do
        local k=plans[plan][i]
        rows[#rows+1]=S.Brands[line][k] or S.Products[k]
    end
    return rows
end
local function step(g)
    if g.extra then
        local i=#g.placed+1
        local item=g.rows[i]
        local d=g.targetDesk
        local hint=IsValid(d) and "Liaison régie #"..d:EntIndex() or "Branchement manuel"
        if item.kind=="rig" then hint="Visez le bord pour aligner les modules." end
        if g.mode=="rent" or g.mode=="buy" then
            local cost=S.Price(item)*(g.mode=="buy" and S.Stage.buyFactor or 1)
            hint=(g.mode=="buy" and "Acheter" or "Louer").." • "..cost.." € par appareil"
        end
        return i,"Ajouter • "..item.ref,hint,nil,item
    end
    local d=g.desk
    local gen=g.supply
    local counts={}
    for i,item in ipairs(g.rows) do
        local k=item.kind
        counts[k]=(counts[k] or 0)+1
        local e=g.placed[i]
        if not IsValid(e) then
            local where="Placez-vous côté public et visez un sol plat."
            if k=="speaker" or k=="wash" then
                where=(counts[k]==1 and "À gauche" or "À droite").." de la régie, flèche vers le public."
            elseif k=="mic" then where="Posez le récepteur à côté de la régie."
            elseif k=="sub" then where="Entre les deux enceintes, devant la régie."
            elseif k=="supply" then where="Posez le groupe près de la future régie." end
            return i,"Poser • "..item.ref,where,nil,item
        end
        if k=="supply" then
            if e:GetReserve()==0 then return i,"Remplir le groupe","Visez-le puis choisissez Remplir dans Matériel de scène.",e end
            if e:GetTripped() or e:GetTripA() or e:GetTripB() then return i,"Surcharge","Allégez la charge, puis Alt + E sur le groupe.",e end
            if not e:GetRunning() then return i,"Démarrer le groupe","Alt + E sur le groupe électrogène.",e end
        else
            if IsValid(gen) and IsValid(e:GetSupply()) and e:GetSupply()~=gen then
                return i,"Autre groupe branché","R + E sur cet appareil pour libérer son alimentation.",e
            end
            if IsValid(gen) and not IsValid(e:GetSupply()) then
                return i,"Alimenter • "..item.ref,"E sur le groupe #"..gen:EntIndex().." puis R + E sur cet appareil.",e
            end
            if not S.On(e) then return i,"Vérifier le courant","Vérifiez le groupe et le branchement avec R + E.",e end
            if k~="desk" then
                if e:GetDesk()~=d then
                    if IsValid(e:GetDesk()) then return i,"Autre régie connectée","Maj + E sur cet appareil pour le débrancher.",e end
                    if S.LastDesk~=d then return i,"Sélectionner la régie","E sur la régie DJ, puis fermez son interface.",d end
                    return i,"Brancher • "..item.ref,"E sur cet appareil pour le relier à la régie #"..d:EntIndex()..".",e
                end
                if e:GetMuted() then return i,"Réactiver • "..item.ref,"Alt + E sur cet appareil.",e end
                if e:GetTrim()==0 then return i,"Niveau à zéro","Régie → Appareils → augmentez le niveau de #"..e:EntIndex()..".",d end
                if S.IsAudio(e) then
                    local z=e:GetSoundZone()
                    if d["GetZoneMute"..z](d)==1 or d["GetZoneLevel"..z](d)==0 then
                        return i,"Zone coupée","Régie → Zones → réactivez la zone "..z..".",d
                    end
                elseif S.IsLight(e) and (d:GetBlackout() or d:GetPower()==0) then
                    return i,"Lumières éteintes","Régie → quittez le noir total et montez l’intensité.",d
                end
            end
        end
    end
    local n=#g.rows
    if d:GetMaster()==0 then return n,"Volume général à zéro","E sur la régie → Mix DJ → montez doucement le volume.",d end
    local hint=plan==3 and "E sur le récepteur, clic gauche puis touche vocale." or "E sur la régie → Mix DJ → Paris 120 sur A → Lancer."
    return n,"Montage terminé",hint,plan==3 and g.placed[n] or d,nil,true
end
local function existing(g)
    if not g.item or g.extra then return end
    local e=LocalPlayer():GetEyeTrace().Entity
    if not IsValid(e) or e.LPProduct~=g.item.id or EyePos():DistToSqr(e:WorldSpaceCenter())>240^2 then return end
    for _,other in pairs(g.placed) do if other==e then return end end
    if e.GetDesk and IsValid(e:GetDesk()) and e:GetDesk()~=g.desk then return end
    return e
end
local function update()
    if not guide then return end
    local g=guide
    g.i,g.title,g.hint,g.target,g.item,g.done=step(g)
    if g.lastIndex~=g.i or g.lastItem~=g.item then
        g.fixed,g.turn,g.lastIndex,g.lastItem=nil,nil,g.i,g.item
    end
    g.existing=nil
    if not g.fixed then g.existing=existing(g) end
    g.snap,g.yaw=nil,nil
    g.hook=not g.fixed and g.extra and g.item and S.SceneHook(LocalPlayer(),g.item,LocalPlayer():GetEyeTrace()) or nil
    if g.existing then g.err=nil
    elseif g.hook then g.err,g.snap,g.yaw,g.hint=nil,g.hook.pos,g.hook.ang.y,"Accrocher au point "..g.hook.name:gsub("_"," ")
    elseif g.item then
        local tr=S.GuideTrace(LocalPlayer(),g.fixed,g.turn)
        g.err,g.snap,g.yaw=S.GuideSpot(LocalPlayer(),tr,g.item)
        if g.fixed and not tr.Hit then g.err="Point masqué, sans appui ou à plus de 200 u." end
    else g.err=nil end
end

local function text(t,x,y,c,font)
    draw.SimpleText(t,font or "LP.Button",x,y,c or ice)
end
local function button(f,x,y,w,h,t,fn,active)
    local b=vgui.Create("DButton",f)
    b.lpCaption=t
    b:SetPos(x,y) b:SetSize(w,h) b:SetText("")
    b.Paint=function(self,width,height)
        U.button(self,width,height,t,active and active())
    end
    b.DoClick=fn
    return b
end
local open
local function place(mode)
    update()
    if not guide or not guide.item or guide.existing or pending then return end
    if guide.err then notification.AddLegacy(guide.err,NOTIFY_ERROR,3) return end
    local id=guide.item.id
    pending={i=guide.i,id=id,untilAt=RealTime()+2}
    local args={id,mode,IsValid(guide.targetDesk) and tostring(guide.targetDesk:EntIndex()) or "0"}
    if not guide.hook and guide.turn then
        args[4]=tostring(guide.turn)
        local pos=guide.fixed
        if pos then args[5],args[6],args[7]=tostring(pos.x),tostring(pos.y),tostring(pos.z) end
    end
    RunConsoleCommand(guide.hook and "lp_sono_hook" or "lp_sono_setup",unpack(args))
    if IsValid(window) then window:Close() end
end
local function attach(e,i)
    local g=guide
    g.placed[i]=e
    if g.extra then
        pending=nil
        if e.LPKind=="desk" then S.LastDesk=e end
        if i==#g.rows then
            local msg=S.Product(e).ref.." • "..i.." posé(s)"
            if e.LPKind=="supply" then msg=msg.." • Alt + E pour démarrer"
            elseif e.LPKind=="desk" then msg=msg.." • E pour ouvrir"
            elseif e.LPKind~="rig" then
                msg=msg..(IsValid(g.targetDesk) and " • Vérifiez la liaison dans Appareils" or " • E sur la régie puis sur l’appareil")
            end
            notification.AddLegacy(msg,NOTIFY_GENERIC,5)
            guide=g.parent
        end
        update()
        return
    end
    if e.LPKind=="desk" then g.desk=e if pending then S.LastDesk=e end end
    if e.LPKind=="supply" then g.supply=e end
    pending=nil
    update()
end
local function begin()
    guide={rows=parts(),placed={}}
    pending=nil
    update()
    window:Close()
end
local categories={
    {"Son",speaker=true,sub=true,filters={
        {"Enceintes","speaker"}, {"Caissons","sub"}, {"Retours de scène","monitor"}, {"Lignes suspendues","array"}
    }},
    {"Micros",mic=true,filters={{"Sur pied","mic"}, {"Sans fil","wireless"}}},
    {"Régies",desk=true,filters={{"Régies DJ","desk"}, {"Consoles DMX","dmx"}}},
    {"Lumières",head=true,wash=true,bar=true,filters={
        {"Lyres","head"}, {"Projecteurs PAR","wash"}, {"Barres LED","bar"}
    }},
    {"Effets",laser=true,strobe=true,fog=true,confetti=true,flame=true,sparks=true,filters={
        {"Lasers","laser"}, {"Stroboscopes","strobe"}, {"Machines à fumée","fog"},
        {"Confettis","confetti"}, {"Flammes","flame"}, {"Étincelles","sparks"}
    }},
    {"Scène",rig=true,ledwall=true,supply=true,filters={
        {"Plateaux et accès","deck"}, {"Points d’accroche","support"},
        {"Décor et accessoires","accessory"}, {"Vidéo","ledwall"}, {"Alimentation","supply"}
    }}
}
local category,chosen,quantity,linked=1,nil,1,true
local activeFilters={}
local productFilters={retour="monitor",voxhf="wireless",dmx="dmx"}
local sceneAccessories={xs_claustra=true,s_arche=true,m_cabine=true,l_fond=true,xl_toile=true,
    l_bache=true,xxl_voute=true,xxl_regie=true,case=true,passage_cable=true}
local sceneSupports={tower=true,xl_tour=true,embase=true}
local attachmentTypes={pont=true,pa=true,ecran=true,mic=true}
local function sceneCategory(item)
    local id=item.id
    if sceneAccessories[id] then return "accessory" end
    if sceneSupports[id] or S.SceneJoints[id] then return "support" end
    for _,point in ipairs(item.module and item.module.a or {}) do
        if attachmentTypes[point[4]] then return "support" end
    end
    return "deck"
end
local function itemFilter(item)
    if item.kind=="rig" then return sceneCategory(item) end
    if item.kind=="speaker" and item.module and item.module.leve then return "array" end
    return productFilters[item.id] or item.kind
end
local catalog
local function services(returnTo)
    if IsValid(window) then window:Remove() end
    local f=vgui.Create("DFrame")
    window=f
    f.lpCatalog=true
    f:SetSize(568,math.min(510,ScrH()-12)) f:Center() f:SetTitle("") f:ShowCloseButton(false) f:MakePopup()
    local p=LocalPlayer()
    local target=p:GetEyeTrace().Entity
    local valid=IsValid(target) and target.LPDevice
    local desc=valid and S.Product(target).ref.."  #"..target:EntIndex() or "Visez un appareil pour afficher ses actions."
    f.Paint=function(_,w,h)
        U.shell(w,h)
        U.header("Gérer le matériel","",w,154)
        draw.RoundedBox(8,14,66,w-28,176,panel)
        text("Appareil visé",20,74,muted,"LP.Note")
        text(desc,20,97,ice)
        if IsValid(target) and target.LPKind=="fog" then
            local state,warning=S.FogStatus(target,CurTime())
            text(state.."  •  Liquide "..target:GetReserve().." %",20,221,warning and amber or mint)
        end
        text("Stock et entretien",20,252,muted)
    end
    button(f,512,12,36,30,"×",function() f:Close() end)
    button(f,400,12,100,30,"Retour",function()
        if type(returnTo)=="function" then f:Close() returnTo() else open() end
    end)
    local function run(cmd,arg)
        f:Close()
        if arg then RunConsoleCommand(cmd,arg) else RunConsoleCommand(cmd) end
    end
    local function action(x,y,label,cmd,enabled)
        button(f,x,y,258,37,label,function()
            if not enabled or not IsValid(target) or p:GetEyeTrace().Entity~=target then
                notification.AddLegacy("Visez un appareil compatible puis rouvrez le porte-bloc.",NOTIFY_ERROR,3)
                return
            end
            if cmd=="lp_sono_return" then
                S.UI.confirm("Ranger ou restituer "..desc.." et retirer ses liaisons ?","Gestion du matériel","Confirmer",function()
                    if IsValid(f) and IsValid(target) and p:GetEyeTrace().Entity==target then run(cmd) end
                end,"Annuler")
            else run(cmd) end
        end):SetEnabled(enabled==true)
    end
    action(20,128,"Remplir le réservoir","lp_sono_refill",valid and (target.LPKind=="fog" or target.LPKind=="supply"))
    action(290,128,"Changer de départ A / B","lp_sono_branch",valid and IsValid(target:GetSupply()))
    local packable={wash=true,strobe=true,laser=true,head=true}
    if valid and target.LPKind=="fog" then
        action(20,175,"Essai de fumée • 2 s","lp_sono_fog_test",not IsValid(target:GetDesk()))
    else
        action(20,175,"Ranger dans le flight case","lp_sono_pack",valid and packable[target.LPKind] and S.Tech(p))
    end
    action(290,175,"Ranger ou restituer","lp_sono_return",valid and S.Tech(p))
    button(f,20,278,258,37,"Vérifier l’installation",function() run("lp_sono_check") end)
    button(f,290,278,258,37,"Repères des câbles",function()
        run("lp_sono_cables_color",GetConVar("lp_sono_cables_color"):GetBool() and "0" or "1")
    end)
    button(f,20,324,258,37,"Stock personnel",function() run("lp_sono_stock") end):SetEnabled(S.Tech(p))
    button(f,290,324,258,37,"Stock entreprise",function() run("lp_sono_stock","societe") end):SetEnabled(S.Tech(p))
    button(f,20,372,168,34,"Sortir du flight case",function() run("lp_sono_unpack") end):SetEnabled(S.Tech(p))
    button(f,200,372,168,34,"Charger le véhicule",function() run("lp_sono_truck","load") end):SetEnabled(S.Tech(p))
    button(f,380,372,168,34,"Décharger le véhicule",function() run("lp_sono_truck","unload") end):SetEnabled(S.Tech(p))
    button(f,20,f:GetTall()-46,528,38,"Ajouter du matériel",function()
        catalog(function() services(returnTo) end)
    end,function() return true end)
end
local function extras(item,mode,target)
    if pending then return end
    local rows={}
    for i=1,quantity do rows[i]=item end
    local parent=guide
    if guide and guide.extra then parent=guide.parent end
    guide={extra=true,parent=parent,rows=rows,placed={},mode=mode,targetDesk=target}
    window:Close()
    update()
end
catalog=function(returnTo)
    if pending then return end
    if IsValid(window) then window:Remove() end
    local f=vgui.Create("DFrame")
    window=f
    f.lpCatalog=true
    local w,h=math.min(838,ScrW()-16),math.min(605,ScrH()-16)
    f:SetSize(w,h) f:Center() f:SetTitle("") f:ShowCloseButton(false) f:MakePopup()
    local group=categories[category]
    local filters=group.filters
    local active=activeFilters[category] or "all"
    local p=LocalPlayer()
    local items={}
    for _,item in pairs(S.Products) do
        if group[item.kind] and S.GuideSizes[item.id] and not S.SceneSuspended[item.id] and S.SceneProductAllowed(p,item)
            and (active=="all" or itemFilter(item)==active) then
            items[#items+1]=item
        end
    end
    table.sort(items,function(a,b)
        if a.kind~=b.kind then return a.kind<b.kind end
        return a.ref<b.ref
    end)
    local item=items[1]
    for _,entry in ipairs(items) do if entry==chosen then item=entry break end end
    chosen=item
    local d,selectItem
    local results=#items
    local details={}
    local half=math.floor(w*.48)
    local x=half+14
    local width=w-x-16
    local contentTop=137
    local previewHeight=math.max(1,h-225-contentTop)
    f.Paint=function(_,a,b)
        U.shell(a,b)
        U.header("Ajouter du matériel",results..(results==1 and " modèle" or " modèles"),a,166)
        if not item then
            text("Aucun modèle trouvé",20,contentTop+49,muted)
            return
        end
        draw.RoundedBox(8,x,contentTop,width,previewHeight,panel)
        text(U.fit(item.ref,"LP.Lead",width-8),x+4,h-218,ice,"LP.Lead")
        text(U.fit(item.style.."  ·  "..item.rating,"LP.Button",width-8),x+4,h-194,muted)
        text("Quantité",x+4,h-166,ice)
        text("× "..quantity,x+134,h-166,mint)
        text("Location "..S.Price(item)*quantity.." €    /    Achat "..S.Price(item)*S.Stage.buyFactor*quantity.." €",x+4,h-92,muted)
        if not S.Tech(p) and not S.Staff(p,"spawn") then text("Pose réservée aux techniciens et admins.",x+4,h-49,amber) end
    end
    button(f,w-159,11,101,32,"Retour",function()
        if type(returnTo)=="function" then f:Close() returnTo() else open() end
    end)
    button(f,w-50,11,34,32,"×",function() f:Close() end)
    for i,group in ipairs(categories) do
        local n=i
        local stride=(w-28)/#categories
        button(f,16+(i-1)*stride,53,stride-5,36,group[1],function()
            if category~=n then category=n chosen=nil quantity=1 catalog(returnTo) end
        end,function() return category==n end)
    end
    local filterStride=(w-28)/(#filters+1)
    local function filterButton(index,label,key)
        button(f,16+index*filterStride,100,filterStride-5,26,label,function()
            if active~=key then activeFilters[category]=key chosen=nil quantity=1 catalog(returnTo) end
        end,function() return active==key end)
    end
    filterButton(0,"Tout","all")
    for i,filter in ipairs(filters) do
        filterButton(i,filter[1],filter[2])
    end
    button(f,16,h-48,half-22,34,"Vérifier l’installation",function()
        f:Close() RunConsoleCommand("lp_sono_check")
    end)
    local search=vgui.Create("DTextEntry",f)
    search:SetPos(16,contentTop) search:SetSize(half-21,34)
    search:SetPlaceholderText("Rechercher un modèle ou une marque")
    U.input(search)
    local list=vgui.Create("DScrollPanel",f)
    U.scroll(list)
    list:SetPos(16,contentTop+42) list:SetSize(half-16,math.max(1,h-99-contentTop))
    local rows={}
    for _,entry in ipairs(items) do
        local row=entry
        local b=button(list,0,0,1,51,row.ref,function() selectItem(row) end)
        rows[#rows+1]={item=row,button=b,query=U.searchKey(row.ref.." "..row.style)}
        b:Dock(TOP) b:DockMargin(0,0,5,5)
        b.Paint=function(self,bw,bh)
            local on=item==row
            draw.RoundedBox(6,0,0,bw,bh,on and rail or self:IsHovered() and rail or panel)
            if on then draw.RoundedBox(2,0,4,4,bh-8,mint) end
            text(U.fit(row.ref,"LP.Button",bw-80),13,7,on and mint or ice)
            text(U.fit(row.style,"LP.Note",bw-24),13,27,muted,"LP.Note")
            draw.SimpleText(S.Price(row).." €","LP.Tag",bw-12,9,muted,TEXT_ALIGN_RIGHT)
        end
    end
    local model=vgui.Create("DModelPanel",f)
    details[#details+1]=model
    model:SetPos(x,contentTop) model:SetSize(width,previewHeight)
    model.LayoutEntity=function() end
    -- Conserver le panneau et sa barre de défilement pendant la sélection.
    selectItem=function(row)
        if item~=row then quantity=1 end
        item,chosen=row,row
        for _,control in ipairs(details) do control:SetVisible(row~=nil) end
        if not row then return end
        d=guide and guide.desk or S.LastDesk
        if not IsValid(d) then d=S.LastDesk end
        if item.kind=="desk" or item.kind=="rig" or item.kind=="supply" then d=nil end
        if IsValid(d) and d.LPProduct=="dmx" and not S.IsLight({LPKind=item.kind}) then d=nil end
        model:SetModel(item.model)
        local ent=model:GetEntity()
        if IsValid(ent) then
            local lo,hi=ent:GetRenderBounds()
            local center=(lo+hi)*.5
            model:SetFOV(35)
            model:SetLookAt(center)
            model:SetCamPos(center+Vector(1,-.66,.47):GetNormalized()*(hi-lo):Length()*math.max(1.95,1.88*width/previewHeight))
            model:SetAmbientLight(Color(155,162,183))
        end
    end
    details[#details+1]=button(f,x+85,h-175,32,31,"−",function() quantity=math.max(1,quantity-1) end)
    details[#details+1]=button(f,x+181,h-175,32,31,"+",function() quantity=math.min(12,quantity+1) end)
    local liaison=button(f,x,h-137,width,32,"",function()
        if IsValid(d) then linked=not linked end
    end)
    liaison.Paint=function(self,bw,bh)
        local label=IsValid(d) and (linked and "Relier à "..S.Product(d).ref.." #"..d:EntIndex() or "Poser sans liaison") or "À brancher après la pose"
        U.button(self,bw,bh,label,IsValid(d) and linked)
    end
    details[#details+1]=liaison
    liaison.Think=function(self) self:SetEnabled(IsValid(d)) end
    local function add(label,mode,left,top,bw)
        details[#details+1]=button(f,left,top,bw,30,label,function()
            extras(item,mode,linked and IsValid(d) and d or nil)
        end,function() return mode=="admin" or mode=="stock" end)
    end
    local bw=math.floor((width-6)/2)
    if S.Tech(p) then
        local sources={
            {"Mon stock","stock"},
            {"Stock entreprise","firm"}
        }
        if S.Staff(p,"spawn") then table.insert(sources,1,{"Pose admin","admin"}) end
        local sourceW=(width-6*(#sources-1))/#sources
        for i,source in ipairs(sources) do add(source[1],source[2],x+(i-1)*(sourceW+6),h-70,sourceW) end
        add("Louer","rent",x,h-36,bw)
        add("Acheter","buy",x+bw+6,h-36,bw)
    elseif S.Staff(p,"spawn") then
        add("Poser","admin",x,h-70,width)
    end
    search.OnChange=function(self)
        local query=U.searchKey(string.Trim(self:GetValue()))
        local first,keep
        results=0
        for _,row in ipairs(rows) do
            local match=row.query:find(query,1,true)~=nil
            row.button:SetVisible(match)
            if match then
                first=first or row.item
                keep=keep or row.item==item
                results=results+1
            end
        end
        list:InvalidateLayout(true)
        list:GetVBar():SetScroll(0)
        if not keep then selectItem(first) end
    end
    selectItem(item)
end
open=function()
    if S.SetupHome and not guide and not S.SimpleGuide then
        if IsValid(window) then window:Remove() end
        return S.SetupHome()
    end
    if IsValid(window) then window:Remove() end
    local p=LocalPlayer()
    local f=vgui.Create("DFrame")
    window=f
    f:SetSize(568,450) f:Center() f:SetTitle("") f:ShowCloseButton(false) f:MakePopup()
    f.Paint=function(_,w,h)
        U.shell(w,h)
        U.logo(18,10)
        text(guide and "Montage en cours" or "Montage rapide",64,11,ice,"LP.Title")
    end
    button(f,512,12,36,30,"×",function() f:Close() end)
    if S.DiffMenu and not guide then button(f,350,12,80,30,"Kits audio",function() f:Close() S.SimpleGuide=nil S.DiffMenu() end) end
    if S.SceneMenu and not guide then button(f,436,12,70,30,"Accueil",function() f:Close() S.SimpleGuide=nil S.SetupHome() end) end
    button(f,20,395,334,40,"Ajouter du matériel",catalog)
    button(f,362,395,186,40,"Gérer le matériel",services)
    if guide and guide.extra then
        local g=guide
        local item=g.item
        f.PaintOver=function()
            text("POSE LIBRE    •    "..g.i.." / "..#g.rows,20,66,mint)
            text(item.ref,20,99,ice,"LP.Title")
            text(g.hint,20,147,ice)
            text("Les appareils déjà posés seront conservés.",20,184,muted)
        end
        button(f,20,238,528,42,"Reprendre la pose",function() f:Close() end,function() return true end)
        button(f,20,298,528,42,"Annuler les poses restantes",function() guide=g.parent open() end)
        return
    end
    if not guide then
        for i,row in ipairs(plans) do
            local n=i
            button(f,20,52+(n-1)*44,528,38,row[1].."    •    "..row[2],function() plan=n open() end,function() return plan==n end)
        end
        for i,k in ipairs(S.Lines) do
            local key=k
            button(f,20+(i-1)*178,192,172,36,S.Brands[key].name.."  /  "..S.Brands[key].style,function() line=key open() end,function() return line==key end)
        end
        button(f,20,238,528,32,power and "Groupe électrogène inclus"..(S.Stage.requirePower and " • obligatoire" or " • changer") or "Alimentation secteur • passer sur groupe",function()
            if not S.Stage.requirePower then power=not power open() end
        end)
        local rows,total=parts(),0
        for _,item in ipairs(rows) do total=total+S.Price(item) end
        f.PaintOver=function()
            text(#rows.." appareils  ·  Location "..total.." €",20,284,ice)
            text((S.Staff(p,"spawn") or S.Tech(p)) and "Paiement à la pose de chaque appareil." or "Pose par un technicien ou un administrateur.",20,308,muted)
        end
        button(f,20,342,528,40,"Commencer le montage",begin,function() return true end)
        return
    end
    update()
    local g=guide
    local i,item=g.i,g.item
    f.PaintOver=function()
        text(plans[plan][1].."    /    "..S.Brands[line].name,20,58,muted)
        text(g.title,20,89,ice,"LP.Title")
        text(g.hint,20,128,ice)
        text(g.existing and "Matériel compatible • aucun achat" or g.err or (g.item and "Emplacement libre • pose à l’endroit visé" or "Fermez le guide pour agir sur le matériel."),20,151,g.err and amber or mint)
        for j,r in ipairs(g.rows) do
            local w=530/#g.rows
            draw.RoundedBox(3,20+(j-1)*w,185,w-5,6,(j<g.i or g.done) and mint or j==g.i and amber or rail)
            text(r.kind=="desk" and "Régie" or r.kind=="mic" and "Micro" or r.kind=="speaker" and "Enceinte" or r.kind=="wash" and "LED" or r.kind=="supply" and "Groupe" or "Caisson",20+(j-1)*w,199,muted)
        end
    end
    if g.existing then
        local e=g.existing
        button(f,20,237,528,43,"Utiliser "..item.ref.." #"..e:EntIndex().." déjà en place",function()
            if not pending and existing(g)==e then attach(e,i) f:Close() end
        end,function() return true end)
    elseif item and (S.Staff(p,"spawn") or S.Tech(p)) then
        if S.Staff(p,"spawn") then button(f,20,231,528,38,"POSER • ADMIN",function() place("admin") end,function() return true end) end
        if S.Tech(p) then
            button(f,20,277,260,38,"Sortir du stock personnel",function() place("stock") end)
            button(f,288,277,260,38,"Louer • "..S.Price(item).." €",function()
                S.UI.confirm("Louer "..item.ref.." pour "..S.Price(item).." € ?\nLa location prend fin à la déconnexion, sans remboursement.","Location de matériel","Confirmer",function()
                    if guide==g and g.i==i and g.item==item and IsValid(f) then place("rent") end
                end,"Annuler")
            end)
        end
    elseif item then
        button(f,20,237,528,43,"Demandez la pose à un technicien • voir le diagnostic",function() f:Close() RunConsoleCommand("lp_sono_check") end)
    else
        button(f,20,237,528,43,g.done and "TERMINER LE GUIDE" or "RETOUR AU MONTAGE",function()
            f:Close() if g.done then guide=nil end
        end,function() return true end)
    end
    button(f,20,342,260,38,"Diagnostic",function() f:Close() RunConsoleCommand("lp_sono_check") end)
    button(f,288,342,260,38,"Quitter • conserver le matériel",function() guide=nil pending=nil open() end)
end
function S.GuideActive() return guide~=nil or IsValid(window) end
S.OpenGuide,S.OpenCatalog,S.OpenServices=open,catalog,services
net.Receive("lp_sono_guide",function()
    local id=net.ReadUInt(16)
    if id==0 then
        if not S.ToolEquipped(LocalPlayer()) or pending or IsValid(window) or IsValid(S.Frame)
            or S.RouteDraft or gui.IsGameUIVisible() or vgui.CursorVisible() or vgui.GetKeyboardFocus() then return end
        S.SimpleGuide=nil
        open()
        return
    end
    local name=net.ReadString()
    if pending and pending.id==name then pending.entity=id pending.untilAt=RealTime()+5 end
end)
local ghost,ghostItem
local function clearGhost()
    if IsValid(ghost) then ghost:Remove() end
    ghost,ghostItem=nil,nil
end
function S.CloseGuide()
    clearGhost()
    if IsValid(window) then window:Remove() end
end
hook.Add("ShutDown","LPSono.Guide",clearGhost)
local function previewModel(item)
    if ghostItem==item then return end
    clearGhost()
    ghostItem=item
    if not item then return end
    local path=item.kind=="desk" and item.model:gsub("desk%.mdl$","desk_stand.mdl") or item.model
    if not util.IsValidModel(path) and not file.Exists(path,"GAME") then return end
    ghost=ClientsideModel(path,RENDERGROUP_OPAQUE)
    if IsValid(ghost) then ghost:SetNoDraw(true) end
end
-- Intercepter les actions de jeu avant la prédiction du physgun.
-- Un appui maintenu ne doit ni répéter la pose ni tirer après un changement d'étape.
local function commit(g)
    if guide~=g or pending then return end
    if not g.item then return end
    if g.existing then attach(g.existing,g.i) return end
    if g.err then notification.AddLegacy(g.err,NOTIFY_ERROR,2) return end
    if g.extra then
        if g.mode=="rent" or g.mode=="buy" then
            local i,item=g.i,g.item
            local cost=S.Price(item)*(g.mode=="buy" and S.Stage.buyFactor or 1)
            local pos=LocalPlayer():GetEyeTrace().HitPos
            local q=S.UI.confirm((g.mode=="buy" and "Acheter " or "Louer ")..item.ref.." pour "..cost.." € ?"..(g.mode=="rent" and "\nLa location prend fin à la déconnexion, sans remboursement." or ""),"Confirmer la pose", "Confirmer",function()
                if guide~=g or g.i~=i or pending then return end
                if not g.fixed and pos:DistToSqr(LocalPlayer():GetEyeTrace().HitPos)>16 then
                    notification.AddLegacy("Visée modifiée, recommencez la pose.",NOTIFY_ERROR,3) return
                end
                place(g.mode)
            end,"Annuler")
            window=q
        else place(g.mode) end
    elseif S.Staff(LocalPlayer(),"spawn") then place("admin") else open() end
end
local function adjust(g)
    local tr=LocalPlayer():GetEyeTrace()
    if not g.item or g.hook or g.existing or (not g.fixed and (not tr.Hit or tr.HitSky or tr.HitNormal.z<.95 or EyePos():DistToSqr(tr.HitPos)>200^2)) then return open() end
    g.fixed=g.fixed or tr.HitPos
    g.turn=(g.yaw or g.turn or LocalPlayer():EyeAngles().y+((g.item.kind=="desk" or g.item.id=="projector") and 0 or 180))%360
    update()
    local function close()
        if IsValid(window) then window:Remove() end
        window=nil
    end
    window=U.adjustPlacement(button,g.item.ref,g,update,close,function() commit(g) end,open,function() guide=g.parent end)
end
local reloadHeld=false
local leftHeld,rightHeld,blockLeft,blockRight=false,false,false,false
hook.Add("CreateMove","LPSono.GuideClicks",function(cmd)
    if not guide and not blockLeft and not blockRight then
        leftHeld,rightHeld=false,false
        return
    end
    if not S.ToolEquipped(LocalPlayer()) then
        leftHeld,rightHeld,blockLeft,blockRight=false,false,false,false
        return
    end
    local left,right=cmd:KeyDown(IN_ATTACK),cmd:KeyDown(IN_ATTACK2)
    if not left then blockLeft=false end
    if not right then blockRight=false end
    local g=guide
    local active=g and not g.done and not IsValid(window) and not IsValid(S.Frame)
        and not S.RouteDraft and not gui.IsGameUIVisible() and not vgui.CursorVisible()
        and not vgui.GetKeyboardFocus() and LocalPlayer():Alive() and not LocalPlayer():InVehicle()
    local rotate=active and g.item and not pending and not g.existing and not g.hook and cmd:KeyDown(IN_RELOAD) and not cmd:KeyDown(IN_USE)
    if rotate then
        cmd:RemoveKey(IN_RELOAD)
        if not reloadHeld then
            local yaw=g.turn or LocalPlayer():EyeAngles().y+((g.item.kind=="desk" or g.item.id=="projector") and 0 or 180)
            g.turn=(math.floor(yaw/15+.5)*15+(cmd:KeyDown(IN_SPEED) and 90 or 15))%360
            update()
        end
    end
    reloadHeld=rotate
    local options=active and right and not rightHeld
    local primary=active and g.item and left and not leftHeld and not right
    leftHeld,rightHeld=left,right
    if active and g.item and left then blockLeft=true end
    if active and right then blockRight=true end
    if blockLeft then cmd:RemoveKey(IN_ATTACK) end
    if blockRight then cmd:RemoveKey(IN_ATTACK2) end
    if not options and not primary then return end
    if pending then return end
    update()
    if options then adjust(g) return end
    commit(g)
end)
local nextTick=0
hook.Add("Think","LPSono.Guide",function()
    if (guide or ghostItem or IsValid(window)) and not S.ToolEquipped(LocalPlayer()) then
        if ghostItem or IsValid(window) then S.CloseGuide() end
        return
    end
    if not guide then
        if ghostItem then clearGhost() end
        return
    end
    if RealTime()<nextTick then return end
    nextTick=RealTime()+.15
    local previous=guide
    local prev,oldItem,oldTarget,done=guide.i,guide.item,guide.existing,guide.done
    if pending then
        local e=pending.entity and Entity(pending.entity)
        if IsValid(e) and e.LPProduct==pending.id then attach(e,pending.i)
        elseif RealTime()>pending.untilAt then pending=nil end
    end
    update()
    previewModel(guide and guide.item)
    if not guide or previous~=guide or (IsValid(window) and window.lpCatalog) then return end
    if IsValid(window) and (guide.i~=prev or oldItem~=guide.item or oldTarget~=guide.existing or done~=guide.done) then open() end
end)
hook.Add("HUDPaint","LPSono.Guide",function()
    local g=guide
    if not g or not S.ToolEquipped(LocalPlayer()) or IsValid(window) or IsValid(S.Frame) or S.RouteDraft then return end
    local x=math.floor(ScrW()/2)-221
    draw.RoundedBox(8,x,24,442,90,ink)
    local keys=g.done and "Clic droit • Matériel et options" or (g.item and not g.hook and not g.existing and ((g.fixed and "Fixé" or "Viseur").." • R tourner • Clic droit ajuster") or "Clic droit • Options")
    text("MONTAGE    "..g.i.." / "..#g.rows.."       •       "..keys,x+14,34,mint)
    text(g.title,x+14,55,ice,"DermaDefaultBold")
    text(pending and "Vérification de la pose…" or g.existing and "Clic gauche • Utiliser cet appareil déjà posé" or g.err or (g.item and "Clic gauche • Poser   /   " or "")..g.hint,x+14,76,g.err and amber or ice)
    local w=414/#g.rows
    for i=1,#g.rows do draw.RoundedBox(2,x+14+(i-1)*w,100,w-3,4,(i<g.i or g.done) and mint or i==g.i and amber or rail) end
    if IsValid(g.target) and g.target:GetPos():DistToSqr(EyePos())<1200^2 then
        local pt=(g.target:WorldSpaceCenter()+Vector(0,0,26)):ToScreen()
        if pt.visible then draw.SimpleTextOutlined("▼  #"..g.target:EntIndex(),"DermaDefaultBold",pt.x,pt.y,mint,1,1,1,ink) end
    end
end)

-- Enveloppe indicative. Le serveur vérifie à nouveau la surface avant la pose.
hook.Add("PostDrawTranslucentRenderables","LPSono.Guide",function(depth,sky)
    local g=guide
    if depth or sky or (IsValid(window) and not window.lpAdjust) or not g or not S.ToolEquipped(LocalPlayer()) or not g.item or g.existing or S.RouteDraft or IsValid(S.Frame) then return end
    local p=LocalPlayer()
    local tr=p:GetEyeTrace()
    if not g.fixed and (not tr.Hit or tr.HitSky or (EyePos():DistToSqr(tr.HitPos)>200^2 and not g.hook)) then return end
    local size=S.GuideSizes[g.item.id]
    local a=g.hook and g.hook.ang or Angle(0,g.yaw or g.turn or p:EyeAngles().y+((g.item.kind=="desk" or g.item.id=="projector") and 0 or 180),0)
    local color=g.err and amber or mint
    local origin=(g.snap or g.fixed or tr.HitPos)+Vector(0,0,1)
    if ghostItem==g.item and IsValid(ghost) then
        ghost:SetPos(g.snap or g.fixed or tr.HitPos)
        ghost:SetAngles(a)
        ghost:SetupBones()
        local blend=render.GetBlend()
        render.SetBlend(.72)
        ghost:DrawModel()
        render.SetBlend(blend)
    end
    render.DrawWireframeBox(origin,a,Vector(-size[2],-size[1],0),Vector(size[2],size[1],size[3]),color,false)
    if not g.hook then
        local front,side=a:Forward(),a:Right()
        local start=origin+front*size[2]+Vector(0,0,6)
        local tip=start+front*20
        render.DrawLine(start,tip,color,true)
        render.DrawLine(tip,tip-front*6+side*5,color,true)
        render.DrawLine(tip,tip-front*6-side*5,color,true)
    end
end)

