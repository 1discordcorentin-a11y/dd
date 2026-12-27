-- oink.industries
-- lua source: addons/floridarp_warns/lua/floridarp_warns/cl_menu.lua
local REQ, RES = "FRPWarns_Request_v1", "FRPWarns_Response_v1"
local frame, browser, ready, queued
local html = include("floridarp_warns/cl_html.lua")
local function request(json)
    if type(json)~="string" or #json>1900 then return end
    net.Start(REQ); net.WriteString(json); net.SendToServer()
end
local function receive(payload)
    if not IsValid(browser) then return end
    if not ready then queued=queued or {}; queued[#queued+1]=payload; return end
    local data=util.TableToJSON(payload)
    if data then browser:QueueJavascript("window.receive("..data..");") end
end
local function open(info)
    if IsValid(frame) then frame:Remove() end
    ready=false; queued={}
    frame=vgui.Create("DFrame")
    frame:SetSize(math.min(1080,ScrW()-30),math.min(720,ScrH()-30))
    frame:Center(); frame:SetTitle(""); frame:ShowCloseButton(false)
    frame:SetDraggable(false); frame:SetSizable(false); frame:DockPadding(0,0,0,0)
    frame.Paint=function() end
    frame:MakePopup()
    browser=vgui.Create("DHTML",frame)
    browser:Dock(FILL)
    browser:SetAllowLua(false)
    browser.OnDocumentReady=function(self)
        if ready or not IsValid(frame) then return end
        self:AddFunction("warn","request",request)
        self:AddFunction("warn","close",function() if IsValid(frame) then frame:Remove() end end)
        ready=true
        receive(info)
        for _,p in ipairs(queued or {}) do receive(p) end
        queued={}
    end
    browser:SetHTML(html)
    frame.OnRemove=function() ready=false; queued={} end
end
net.Receive(RES,function()
    local payload=util.JSONToTable(net.ReadString())
    if not istable(payload) then return end
    if payload.kind=="open" then open(payload) elseif IsValid(frame) then receive(payload) end
end)

