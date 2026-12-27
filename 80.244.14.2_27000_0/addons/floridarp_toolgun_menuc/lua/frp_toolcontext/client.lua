-- oink.industries
-- lua source: addons/floridarp_toolgun_menuc/lua/frp_toolcontext/client.lua
local T=FRPToolContext
local ID="FRPTC.Client"
-- Filter a COPY of the tool tabs, never the underlying spawnlist data.
-- Native Q model/weapon/entity lists remain untouched.
local original,wrapper
local function copyMetadata(src,dst,skip)
    for k,v in pairs(src) do if type(k)~="number" and k~=skip then dst[k]=v end end
end
local function installFilter()
    if not spawnmenu or not isfunction(spawnmenu.GetTools) or spawnmenu.GetTools==wrapper then return end
    original=spawnmenu.GetTools
    local source=original
    wrapper=function(...)
        local tabs=source(...)
        if not T.Limited(LocalPlayer()) or not istable(tabs) then return tabs end
        local filtered={}
        for _,tab in ipairs(tabs) do
            if istable(tab) and istable(tab.Items) then
                local clean={Items={}}; copyMetadata(tab,clean,"Items")
                for _,category in ipairs(tab.Items) do
                    if istable(category) then
                        local cat={}; copyMetadata(category,cat)
                        for _,item in ipairs(category) do
                            local mode=istable(item) and isstring(item.Command) and item.Command:match("^gmod_tool%s+([%w_]+)%s*$")
                            if mode and T.ToolAllowed(mode) then cat[#cat+1]=item end
                        end
                        if #cat>0 then clean.Items[#clean.Items+1]=cat end
                    end
                end
                if #clean.Items>0 then filtered[#filtered+1]=clean end
            end
        end
        return filtered
    end
    spawnmenu.GetTools=wrapper
end
installFilter()
hook.Add("PreReloadToolsMenu",ID..".Filter",installFilter)
local last
local function rankRefresh()
    if not IsValid(LocalPlayer()) then return end
    installFilter()
    local current=T.Limited(LocalPlayer())
    if last==current then return end
    last=current
    timer.Simple(0.1,function() if IsValid(LocalPlayer()) then RunConsoleCommand("spawnmenu_reload") end end)
end
timer.Create(ID..".Rank",2,0,rankRefresh)
hook.Add("InitPostEntity",ID..".RankInit",rankRefresh)

-- Third-person, activated solely from the C widget, never in vehicles or spectate.
local third=CreateClientConVar("frptc_thirdperson","0",true,false)
local widget="FRPTC_ThirdPerson"
list.Set("DesktopWindows",widget,{
    title="Vue 3e personne",icon="icon64/playermodel.png",width=240,height=90,onewindow=true,
    init=function(_,window)
        local b=vgui.Create("DButton",window); b:Dock(FILL)
        b:SetText(third:GetBool() and "Revenir en 1re personne" or "Passer en 3e personne")
        b.DoClick=function() RunConsoleCommand("frptc_thirdperson",third:GetBool() and "0" or "1"); window:Close() end
    end
})
hook.Add("CalcView",ID..".Camera",function(p,pos,ang,fov,znear,zfar)
    if not third:GetBool() or not IsValid(p) or not p:Alive() or p:InVehicle() or GetViewEntity()~=p or p:GetObserverMode()~=OBS_MODE_NONE then return end
    local dest=pos-ang:Forward()*100+ang:Up()*8
    local tr=util.TraceHull({start=pos,endpos=dest,mins=Vector(-4,-4,-4),maxs=Vector(4,4,4),filter=p,mask=MASK_SOLID})
    if tr.StartSolid then return end
    return {origin=tr.Hit and tr.HitPos+tr.HitNormal*2 or dest,angles=ang,fov=fov,znear=znear,zfar=zfar,drawviewer=true}
end)
local hidden=setmetatable({},{__mode="k"})
local function hide(panel)
    if not IsValid(panel) then return end
    if hidden[panel]==nil then hidden[panel]=panel:IsVisible() end
    panel:SetVisible(false)
end
local function restore()
    for panel,visible in pairs(hidden) do
        if IsValid(panel) then panel:SetVisible(visible) end
        hidden[panel]=nil
    end
end
local function contextOnly()
    if not T.Limited(LocalPlayer()) then restore(); return end
    if not IsValid(g_ContextMenu) or not g_ContextMenu:IsVisible() then return end
    local desktop=g_ContextMenu.DesktopWidgets
    if IsValid(desktop) then
        for _,button in ipairs(desktop:GetChildren()) do
            if button.WidgetClass~=widget then hide(button); if IsValid(button.Window) then hide(button.Window) end end
        end
        desktop:InvalidateLayout(true)
    end
    for _,child in ipairs(g_ContextMenu:GetChildren()) do if child:GetName()=="DMenuBar" then hide(child) end end
end
hook.Add("ContextMenuShowTool",ID..".HideCtools",function() if T.Limited(LocalPlayer()) then return false end end)
hook.Add("ContextMenuOpened",ID..".OpenC",contextOnly)
hook.Add("ContextMenuClosed",ID..".CloseC",restore)
hook.Add("SpawnMenuOpened",ID..".RestoreC",restore)
timer.Create(ID..".Context",0.5,0,contextOnly)

