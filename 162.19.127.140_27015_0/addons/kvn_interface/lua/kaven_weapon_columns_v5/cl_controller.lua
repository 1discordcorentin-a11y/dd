-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_weapon_columns_v5/cl_controller.lua

if SERVER then return end
KAVEN = KAVEN or {}
if KAVEN.Columns and KAVEN.Columns.Destroy then KAVEN.Columns.Destroy() end
local C = {Version = "20260923-5", OptimizationRevision = 1, Weapons = {}, ByClass = {}, Pending = false, Visible = false}
KAVEN.Columns = C
local enabled = CreateClientConVar("kaven_columns", "1", true, false, "Columns de selection Kaven", 0, 1)












C.Pause = .6
C.Duree = 1.5
local rapide = GetConVar("hud_fastswitch")
local categories = {melee=true,pistol=true,heavy=true,explo=true,util=true,tool=true}
local known = {
    weapon_fists={"Mains nues","POI","melee"}, weapon_crowbar={"Pied-de-biche","PDB","melee"},
    stunstick={"Matraque électrique","MAT","melee"}, weapon_stunstick={"Matraque électrique","MAT","melee"},
    weapon_pistol={"Pistolet 9 mm","9MM","pistol"}, weapon_357={".357 Magnum","357","pistol"},
    weapon_shotgun={"Fusil à pompe","PMP","heavy"}, tfa_m4a1={"M4A1","M4","heavy"},
    tfa_ak47={"AK-47","AK","heavy"}, weapon_smg1={"MP7","MP7","heavy"},
    weapon_ar2={"Fusil à impulsion","AR2","heavy"}, weapon_crossbow={"Arbalète","ARB","heavy"},
    weapon_frag={"Grenade","GRN","explo"}, weapon_rpg={"Lance-roquettes","RPG","explo"},
    weapon_slam={"Charge explosive","SLM","explo"},
    kaven_lockpick={"Crochet","CRO","util"}, lockpick={"Crochet","CRO","util"},
    kaven_medkit={"Kit de soin","SOI","util"}, med_kit={"Kit de soin","SOI","util"},
    kaven_cuffs={"Menottes","MEN","util"}, arrest_stick={"Menottes","MEN","util"},
    unarrest_stick={"Libération","LIB","util"}, dsr_keys={"Clés","CLE","melee"},
    keys={"Clés","CLE","melee"}, pocket={"Poche","POC","util"},
    door_ram={"Bélier","BEL","util"}, weaponchecker={"Inspection d'armes","INS","util"},
    weapon_physgun={"Physgun","PHY","tool"}, gmod_tool={"Tool Gun","TLG","tool"},
    weapon_physcannon={"Gravity Gun","GRV","tool"}, gmod_camera={"Caméra","CAM","tool"},
    weapon_keypadchecker={"Vérificateur de keypad","KPD","tool"}
}
local function activeClass()
    local p=LocalPlayer()
    local w=IsValid(p) and p:GetActiveWeapon()
    return IsValid(w) and w:GetClass() or ""
end
local function available()
    local p=LocalPlayer()
    return enabled:GetBool() and C.Ready and IsValid(C.Panel) and IsValid(p) and p:Alive()
        and (not GetConVar("cl_drawhud") or GetConVar("cl_drawhud"):GetBool())
        and not p:InVehicle() and not C.Chat and not gui.IsGameUIVisible() and not vgui.CursorVisible()
end
local function clean(value,limit)
    return tostring(value or ""):gsub("[%c]", " "):sub(1,limit or 96)
end
function C.Describe(w)
    local cls=w:GetClass()

    local custom=KAVEN.ColumnsWeapons and KAVEN.ColumnsWeapons[cls]
    local def=custom or known[cls]
    local name=clean(w:GetPrintName())
    if name:sub(1,1)=="#" then name=language.GetPhrase(name:sub(2)) end
    if name=="" or name=="Scripted Weapon" then name=cls:gsub("^weapon_", ""):gsub("_", " ") end
    local hold=w:GetHoldType()
    local cat="util"
    if hold=="pistol" or hold=="revolver" or hold=="duel" then cat="pistol"
    elseif hold=="ar2" or hold=="smg" or hold=="shotgun" or hold=="crossbow" then cat="heavy"
    elseif hold=="grenade" or hold=="rpg" or hold=="slam" then cat="explo"
    elseif hold=="melee" or hold=="melee2" or hold=="fist" or hold=="knife" then cat="melee"
    elseif hold=="physgun" or hold=="camera" then cat="tool" end
    if def then name=def.name or def[1] or name cat=def.cat or def[3] or cat end
    if not categories[cat] then cat="util" end
    local code=def and (def.code or def[2])
    if not code then
        local words={}
        for word in name:gmatch("[%w]+") do words[#words+1]=word end
        code=#words>1 and table.concat(words, ""):sub(1,3) or (words[1] or cls):sub(1,3)
        if #words>1 then code="" for i=1,math.min(3,#words) do code=code..words[i]:sub(1,1) end end
        code=string.upper(code)
    end
    return {cls=cls,name=clean(name),code=clean(code,8),cat=cat,slot=w:GetSlot()+1,
        order=w:GetSlotPos()}
end
function C.Scan()
    local p=LocalPlayer()
    if not IsValid(p) then return end
    local list,map={},{}
    for inventoryIndex,w in ipairs(p:GetWeapons()) do
        if IsValid(w) and w:GetOwner()==p then
            local data=C.Describe(w)
            data.inventoryIndex=inventoryIndex
            list[#list+1]=data map[data.cls]=w
        end
    end
    table.sort(list,function(a,b)
        if a.slot~=b.slot then return a.slot<b.slot end
        if a.order~=b.order then return a.order<b.order end

        return a.inventoryIndex<b.inventoryIndex
    end)
    C.Weapons,C.ByClass=list,map
    C.NextScan=RealTime()+.25
    if not map[C.Selected or ""] then
        if C.Pending then C.Cancel(true) end
        C.Selected=map[activeClass()] and activeClass() or (list[1] and list[1].cls)
    end
end
function C.Payload()
    local p=LocalPlayer()
    local list={}
    for _,data in ipairs(C.Weapons) do
        local w=C.ByClass[data.cls]
        if IsValid(w) and w:GetOwner()==p then
            local item=table.Copy(data)
            item.order=nil
            item.inventoryIndex=nil
            local ammo=w:GetPrimaryAmmoType()
            local clip=w:Clip1()
            if ammo and ammo>=0 then item.res=math.max(0,p:GetAmmoCount(ammo)) end

            if item.res and w.GetInfiniteAmmo and w:GetInfiniteAmmo() then item.res="∞" end
            if clip>=0 and (ammo and ammo>=0 or w:GetMaxClip1()>0) then
                item.clip=clip item.max=math.max(1,w:GetMaxClip1()) item.res=item.res or 0
            elseif ammo and ammo>=0 then item.count=item.res end
            list[#list+1]=item
        end
    end
    return {weapons=list,selected=C.Selected}
end
local function js(code)
    if IsValid(C.Panel) then C.Panel:QueueJavascript("if(window.KavenColumns){"..code.."}") end
end
function C.Push(force)
    if not C.Ready then return end
    local payload=util.TableToJSON(C.Payload())
    if force or payload~=C.LastPayload then js("KavenColumns.receive("..payload..");") C.LastPayload=payload end
end
function C.Resize()
    if not IsValid(C.Panel) then return end
    C.ScreenW,C.ScreenH=ScrW(),ScrH()
    C.Scale=math.min(ScrW()/1920,ScrH()/1080)
    local rows={0,0,0,0,0,0}


    for _,w in ipairs(C.Weapons) do if rows[w.slot] then rows[w.slot]=rows[w.slot]+1 end end
    local maxRows=math.max(unpack(rows))
    local width=math.min(ScrW(),math.ceil(1000*C.Scale))
    local height=math.min(ScrH(),math.ceil((108+math.max(1,maxRows)*34)*C.Scale))
    C.Panel:SetSize(width,height)
    C.Panel:SetPos(math.floor((ScrW()-width)/2),0)
    if C.BrowserReady and C.LastScale~=C.Scale then js("KavenColumns.resize("..C.Scale..");") C.LastScale=C.Scale end
end
function C.Destroy()
    for event,id in pairs({PlayerBindPress="Input",CreateMove="Confirm",HUDShouldDraw="Native",StartChat="Chat",FinishChat="Chat",Think="State",InitPostEntity="Init",PostRenderVGUI="Warmup"}) do
        hook.Remove(event,"KavenColumns."..id)
    end
    timer.Remove("KavenColumns.Prepare")
    if IsValid(C.Panel) then C.Panel:Remove() end
    C.Ready=false C.Panel=nil
end
function C.Prepare()
    if IsValid(C.Panel) or C.Failed then return end
    if not KAVEN.ColumnsWeb or #KAVEN.ColumnsWeb==0 then return end
    C.Scan()
    local html=vgui.Create("DHTML")
    C.Panel=html C.Ready=false C.Warming=true C.WarmPaints=0 C.WarmDeadline=RealTime()+30
    html:SetMouseInputEnabled(false) html:SetKeyboardInputEnabled(false)
    html:SetAllowLua(false) html:SetZPos(-40) html:SetPaintedManually(true)
    C.Resize()
    function html:OnDocumentReady()
        C.DocumentReady=true
        self:AddFunction("kavencolumns","ready",function(version)
            if KAVEN.Columns~=C or version~=C.Version or not IsValid(html) then return end
            C.BrowserReady=true C.Resize()
            js("KavenColumns.receive("..util.TableToJSON(C.Payload())..");KavenColumns.setVisible(true);requestAnimationFrame(function(){requestAnimationFrame(function(){kavencolumns.presentable();});});")
        end)
        self:AddFunction("kavencolumns","presentable",function() C.Presentable=true end)
        self:QueueJavascript("window.KavenColumns && KavenColumns.ready();")
    end
    function html:ConsoleMessage(message)
        C.LastConsole=tostring(message)
        if tostring(message):find("Error",1,true) then ErrorNoHalt("[Kaven Columns] "..tostring(message).."\n") end
    end

    html:SetHTML(KAVEN.PolicesWeb and KAVEN.PolicesWeb.Page and KAVEN.PolicesWeb.Page(KAVEN.ColumnsWeb) or table.concat(KAVEN.ColumnsWeb))
    hook.Add("PostRenderVGUI","KavenColumns.Warmup",function()
        if not IsValid(html) then hook.Remove("PostRenderVGUI","KavenColumns.Warmup") return end
        if not system.HasFocus() then C.WarmDeadline=RealTime()+30 end
        if RealTime()>C.WarmDeadline then C.Destroy() C.Failed=true return end
        html:Think() html:UpdateHTMLTexture()
        local target=GetRenderTargetEx("kaven_columns_warm_v1",1,1,RT_SIZE_FULL_FRAME_BUFFER,MATERIAL_RT_DEPTH_SEPARATE,256,0,IMAGE_FORMAT_BGRA8888)
        render.PushRenderTarget(target,0,0,ScrW(),ScrH()) render.Clear(0,0,0,0,true,true)
        cam.Start2D() local ok,err=pcall(html.PaintManual,html) cam.End2D() render.PopRenderTarget()
        if not ok then C.Destroy() C.Failed=true ErrorNoHalt(tostring(err).."\n") return end
        if C.Presentable and html:GetHTMLMaterial() then
            C.WarmPaints=C.WarmPaints+1
            if C.WarmPaints>=3 then
                C.Warming=false C.Ready=true
                js("KavenColumns.setVisible(false);")
                html:SetVisible(false) html:SetPaintedManually(false)
                hook.Remove("PostRenderVGUI","KavenColumns.Warmup")
            end
        end
    end)
end
function C.Choose(cls)
    if not available() then return false end
    local w=C.ByClass[cls]
    if not IsValid(w) or w:GetOwner()~=LocalPlayer() then return false end
    if not C.Pending then C.Armed=not LocalPlayer():KeyDown(IN_ATTACK) end
    C.Selected=cls C.Pending=true C.Visible=true C.HideAt=nil C.Expires=RealTime()+C.Duree

    local vite=rapide and rapide:GetBool()
    C.AutoAt=vite and RealTime() or nil
    C.Panel:SetVisible(true)
    C.Resize() C.Push(true) js("KavenColumns.setVisible(true);KavenColumns.aide(0);")
    return true
end
function C.Step(direction)
    if not available() then return false end
    C.Scan()
    local list=C.Weapons
    if #list==0 then return false end

    local current=C.Pending and C.Selected or (IsValid(C.Queued) and C.Queued:GetClass()) or activeClass()
    local index=1
    for i,w in ipairs(list) do if w.cls==current then index=i break end end
    return C.Choose(list[(index-1+direction)%#list+1].cls)
end
function C.Slot(slot)
    if not available() then return false end
    C.Scan()
    local group={}
    for _,w in ipairs(C.Weapons) do if w.slot==slot then group[#group+1]=w.cls end end
    if #group==0 then return true end
    local index=0
    if C.Pending then for i,cls in ipairs(group) do if cls==C.Selected then index=i break end end end
    return C.Choose(group[index%#group+1])
end
function C.Cancel(immediate)
    C.Pending=false C.Visible=false C.Expires=nil C.AutoAt=nil C.AideAt=nil
    js("KavenColumns.setVisible(false);")
    C.HideAt=RealTime()+(immediate and 0 or .07)
    if immediate and IsValid(C.Panel) then C.Panel:SetVisible(false) end
end
function C.Confirm()
    if not C.Pending or not available() then return false end
    local w=C.ByClass[C.Selected]
    if not IsValid(w) or w:GetOwner()~=LocalPlayer() then C.Cancel(true) return false end
    C.Pending=false C.AutoAt=nil C.AideAt=nil C.Queued=w C.QueueUntil=RealTime()+.75 C.BlockAttack=true
    input.SelectWeapon(w)
    C.Expires=RealTime()+.04
    return true
end
function C.HandleCommand(cmd)
    local attack=cmd:KeyDown(IN_ATTACK)
    local secondary=cmd:KeyDown(IN_ATTACK2)
    if C.BlockAttack then cmd:RemoveKey(IN_ATTACK) if not attack then C.BlockAttack=false end end
    if C.BlockSecondary then cmd:RemoveKey(IN_ATTACK2) if not secondary then C.BlockSecondary=false end end
    if C.Pending then
        if not available() then C.Cancel(true)
        elseif secondary then C.Cancel() C.BlockSecondary=true cmd:RemoveKey(IN_ATTACK2)
        elseif attack then
            cmd:RemoveKey(IN_ATTACK)
            if C.Armed or (C.AutoAt and RealTime()>=C.AutoAt) then C.Confirm() end
        else
            C.Armed=true
            if C.AutoAt and RealTime()>=C.AutoAt then C.Confirm() end
        end
    end
    if IsValid(C.Queued) then
        if not available() or C.Queued:GetOwner()~=LocalPlayer() or RealTime()>C.QueueUntil then C.Queued=nil
        elseif LocalPlayer():GetActiveWeapon()==C.Queued then C.Queued=nil
        else cmd:SelectWeapon(C.Queued) end
    end
end



local function physgunTient(p)
    local w=p:GetActiveWeapon()
    return IsValid(w) and w:GetClass()=="weapon_physgun" and p:KeyDown(IN_ATTACK)
end

local function armeVeutMolette(p)
    local w=p:GetActiveWeapon()
    return IsValid(w) and isfunction(w.VeutMolette) and w:VeutMolette()==true
end
hook.Add("PlayerBindPress","KavenColumns.Input",function(p,bind,pressed)
    if not pressed or not available() then return end
    bind=string.Trim(string.lower(input.TranslateAlias(bind) or bind)) if bind=="lastinv" then local w=p:GetPreviousWeapon() if IsValid(w) and w:GetOwner()==p and w~=p:GetActiveWeapon() then C.Cancel(true) input.SelectWeapon(w) end return true end
    if (bind=="invnext" or bind=="invprev") and (physgunTient(p) or armeVeutMolette(p)) then return end
    if bind=="invnext" then if C.Step(1) then return true end
    elseif bind=="invprev" then if C.Step(-1) then return true end
    else
        local slot=tonumber(bind:match("^slot([1-6])$")) if slot and KAVEN.ChiffresPris and KAVEN.ChiffresPris() then return end
        if slot and C.Slot(slot) then return true end
    end
end)
hook.Add("CreateMove","KavenColumns.Confirm",C.HandleCommand)
hook.Add("HUDShouldDraw","KavenColumns.Native",function(name)
    if name=="CHudWeaponSelection" and C.Ready and IsValid(C.Panel) and enabled:GetBool() then return false end
end)
hook.Add("StartChat","KavenColumns.Chat",function() C.Chat=true C.Cancel(true) end)
hook.Add("FinishChat","KavenColumns.Chat",function() C.Chat=false end)
hook.Add("Think","KavenColumns.State",function()
    if not IsValid(LocalPlayer()) then return end
    local now=RealTime()


    if C.Visible and now>=(C.NextScan or 0) then C.Scan() end
    if C.Ready and IsValid(C.Panel) then
        if C.ScreenW~=ScrW() or C.ScreenH~=ScrH() then C.Resize() end
        if C.Visible then
            if not available() then C.Cancel(true)
            elseif C.Expires and now>=C.Expires then C.Cancel()
            elseif now>=(C.NextUpdate or 0) then C.Resize() C.Push() C.NextUpdate=now+.1 end
        end
        if C.HideAt and now>=C.HideAt then C.Panel:SetVisible(false) C.HideAt=nil end
    end
end)

hook.Add("InitPostEntity","KavenColumns.Init",function() timer.Simple(1,function() (KvnAccueil and KvnAccueil.ApresArrivee or function(_, f) f() end)("colonnes",C.Prepare) end) end)
timer.Create("KavenColumns.Prepare",1,1,function() if IsValid(LocalPlayer()) then (KvnAccueil and KvnAccueil.ApresArrivee or function(_, f) f() end)("colonnes",C.Prepare) end end)

concommand.Add("kaven_columns_version",function() MsgN("[Kaven Columns] "..C.Version.." ready="..tostring(C.Ready)) end)




function KAVEN.ChiffresPris()
    for _,f in pairs(KAVEN.TouchesChiffres or {}) do
        if isfunction(f) then local ok,v=pcall(f) if ok and v==true then return true end end
    end
    return false
end

