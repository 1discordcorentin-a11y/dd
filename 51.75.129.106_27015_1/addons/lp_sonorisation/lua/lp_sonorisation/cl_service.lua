-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/cl_service.lua
local S=LP_Sono
local enabled=CreateClientConVar("lp_sono_displays","1",true,false,"Écrans physiques de proximité",0,1)
local mint,red,amber,ice=Color(83,233,193),Color(255,87,92),Color(255,186,78),Color(207,227,252)
local function issue(e)
    local k=e.LPKind
    if k=="supply" then
        if e:GetTripped() then return "Surcharge générale" end
        if e:GetTripA() or e:GetTripB() then return "Départ coupé "..(e:GetTripA() and "A " or "")..(e:GetTripB() and "B" or "") end
        if e:GetReserve()==0 then return "Réservoir vide" end
        if not e:GetRunning() then return "Groupe arrêté" end
    elseif k=="fog" then
        local d=e:GetDesk()
        return S.FogBlock(e,d) or (IsValid(d) and e:GetAddress()==0 and "Adresse DMX manquante" or nil)
    elseif not S.On(e) then return IsValid(e:GetSupply()) and "Vérifier le départ du groupe" or "Alimentation absente"
    elseif k=="desk" then
        if e:GetBlackout() then return "Noir total" end
        if e.LPProduct~="dmx" and e:GetMaster()==0 then return "Master à zéro" end
    elseif k~="rig" then
        if not IsValid(e:GetDesk()) then return "Signal débranché" end
        if not S.On(e:GetDesk()) then return "Régie hors tension" end
        if e:GetMuted() or e:GetTrim()==0 then return "Sortie coupée" end
        if S.IsLight(e) and e:GetAddress()==0 then return "Adresse manquante" end
        if S.IsAudio(e) then
            local d,i=e:GetDesk(),e:GetSoundZone()
            if d["GetZoneMute"..i](d)==1 or d["GetZoneLevel"..i](d)==0 then return "Zone coupée" end
        end
    end
end
concommand.Add("lp_sono_check",function()
    local f=vgui.Create("DFrame")
    f:SetSize(math.min(760,ScrW()-30),math.min(490,ScrH()-30))
    local U=S.UI
    local issues,total=0,0
    f:Center() f:SetTitle("") f:ShowCloseButton(false) f:MakePopup()
    f:DockPadding(16,72,16,54)
    f.Paint=function(_,w,h)
        U.shell(w,h)
        local state=total==0 and "Aucun appareil détecté" or issues==0 and total.." appareil(s) prêt(s)" or
            issues.." à vérifier · "..total.." détectés"
        U.header("Vérifier l’installation",state,w)
    end
    local function action(x,y,width,t,fn)
        local b=vgui.Create("DButton",f)
        b:SetPos(x,y) b:SetSize(width,32) b:SetText("")
        b.Paint=function(self,w,h) U.button(self,w,h,t,false) end
        b.DoClick=fn
    end
    action(f:GetWide()-50,14,34,"×",function() f:Close() end)
    action(f:GetWide()-150,f:GetTall()-43,134,"Revérifier",function() f:Close() RunConsoleCommand("lp_sono_check") end)
    local list=vgui.Create("DListView",f)
    list:Dock(FILL) list:SetMultiSelect(false)
    list:AddColumn("N°"):SetFixedWidth(46)
    list:AddColumn("Matériel") list:AddColumn("Régie"):SetFixedWidth(62)
    list:AddColumn("Alimentation") list:AddColumn("État")
    list:SetDataHeight(30)
    list:SetHeaderHeight(28)
    list.Paint=function(_,w,h) draw.RoundedBox(7,0,0,w,h,U.panel) end
    for _,col in ipairs(list.Columns) do
        col.Header:SetFont("LP.Tag")
        col.Header:SetTextColor(U.white)
        col.Header.Paint=function(_,w,h) draw.RoundedBox(0,0,0,w,h,U.rail) end
    end
    local rows={}
    for e in pairs(S.Known) do
        if IsValid(e) and e.LPDevice and e.LPKind~="rig" then
            rows[#rows+1]={e=e,error=issue(e)}
        end
    end
    table.sort(rows,function(a,b)
        if (not a.error)~=(not b.error) then return b.error==nil end
        return a.e:EntIndex()<b.e:EntIndex()
    end)
    for _,r in ipairs(rows) do
        local e=r.e
        local g,d=e:GetSupply(),S.RouteTarget(e,1)
        local feed=IsValid(g) and "#"..g:EntIndex()..(e:GetBranchB() and " B" or " A") or e:GetWired() and "Débranché" or "Secteur"
        if e.LPKind=="supply" then feed=e:GetLoadWatts().." W"
        elseif e.LPKind=="mic" and e.LPProduct~="voxhf" then feed="Passif" end
        total=total+1
        if r.error then issues=issues+1 end
        local state=r.error or (e.LPKind=="fog" and S.FogStatus(e,CurTime())) or "Prêt"
        local line=list:AddLine(e:EntIndex(),S.Product(e).ref,IsValid(d) and d:EntIndex() or "—",feed,state)
        for i,cell in ipairs(line.Columns) do
            cell:SetFont("LP.Note")
            cell:SetTextColor(i==5 and (r.error and U.gold or U.primary) or U.white)
        end
        line.Paint=function(self,w,h)
            if self:IsHovered() or self:IsLineSelected() then draw.RoundedBox(4,0,0,w,h,U.rail) end
            draw.RoundedBox(1,0,5,3,h-10,r.error and U.gold or U.primary)
        end
    end
    U.scroll(list)
end)
local function bar(x,y,w,v,color)
    surface.SetDrawColor(42,53,71,255) surface.DrawRect(x,y,w,8)
    surface.SetDrawColor(color) surface.DrawRect(x,y,w*math.Clamp(v,0,1),8)
end
function S.DrawStatus(e)
    if not enabled:GetBool() or e.LPKind=="rig" or EyePos():DistToSqr(e:GetPos())>240^2 then return end
    local k=e.LPKind
    local top=e:OBBMaxs()
    if k~="desk" and k~="supply" then
        if k=="mic" then
            render.SetColorMaterial()
            render.DrawSphere(e:LocalToWorld(e.LPProduct=="voxhf" and Vector(3.75,-5,1) or Vector(1,0,59.9)),.19,6,4,IsValid(e:GetAnnouncer()) and red or ice)
        elseif S.IsAudio(e) then
            local bus=S.Audio[e:GetDesk()]
            local level=bus and bus.bass or 0
            render.SetColorMaterial()
            render.DrawSphere(e:LocalToWorld(Vector(top.x,top.y*.72,top.z*.12)),.26,6,4,
                not S.On(e) and red or (e:GetMuted() or not bus) and amber or level>.85 and red or mint)
        end
        return
    end
    local dmx=e.LPProduct=="dmx"
    local a=e:GetAngles()
    a:RotateAroundAxis(a:Up(),-90)
    local pos,scale,tilt=S.Display(e)
    a:RotateAroundAxis(a:Forward(),tilt)
    cam.Start3D2D(e:LocalToWorld(pos),a,scale)
    surface.SetDrawColor(10,17,28,253) surface.DrawRect(-158,-46,316,92)
    local status=issue(e)
    draw.SimpleText(S.Product(e).ref,"DermaDefaultBold",-145,-36,ice)
    draw.SimpleText(status or "EN SERVICE","DermaDefaultBold",145,-36,status and amber or mint,TEXT_ALIGN_RIGHT)
    if k=="supply" then
        draw.SimpleText(e:GetLoadWatts().." W    /    "..S.Stage.capacity.." W       CARBURANT "..e:GetReserve().."%","DermaDefaultBold",-145,-11,ice)
        bar(-145,16,290,e:GetLoadWatts()/S.Stage.capacity,e:GetTripped() and red or mint)
    elseif S.On(e) then
        local op,val,bank
        if LocalPlayer():GetEyeTrace().Entity==e then op,val,bank=S.Touch(LocalPlayer(),e) end
        local beat,bpm=S.ShowBeat(e,CurTime())
        local phase=beat%4
        draw.SimpleText(bank and "GROUPE "..bank or op and (e:GetBlackout() and "E • RÉTABLIR" or "E • NOIR") or math.Round(bpm).." BPM    /    "..e:GetScene(),"DermaDefaultBold",-145,-11,ice)
        draw.SimpleText((dmx and "DMX " or "A / B ")..(val or (dmx and e:GetPower() or e:GetCross())).."%","DermaDefaultBold",145,-11,ice,TEXT_ALIGN_RIGHT)
        for i=0,3 do bar(-145+i*37,16,32,math.floor(phase)==i and 1 or .1,mint) end
        bar(15,16,130,(val or (dmx and e:GetPower() or e:GetCross()))/100,val and mint or amber)
    end
    cam.End3D2D()
end

