-- oink.industries
-- lua source: addons/kaven_tickets/lua/kaven_tickets/client.lua
local T=KavenTickets
T.Rows=T.Rows or {}



T.Hidden=T.Hidden or {}
local HIDDEN_FILE="kaven_tickets_masques.json"
do
    local raw=file.Read(HIDDEN_FILE,"DATA")
    local saved=raw and util.JSONToTable(raw)
    if istable(saved) then for id,sig in pairs(saved) do T.Hidden[tonumber(id) or id]=sig end end
end
local function signature(r) return util.CRC(r.message or "") end
local function saveHidden()
    local out={} for id,sig in pairs(T.Hidden) do out[tostring(id)]=sig end
    file.Write(HIDDEN_FILE,util.TableToJSON(out))
end
local function visible(r) return T.Hidden[r.id]~=signature(r) end
local function visibleRows()
    local out={} for _,r in ipairs(T.Rows) do if visible(r) then out[#out+1]=r end end
    return out
end
if IsValid(T.Panel) then T.Panel:Remove() end


local bg,card,teal,gold,ink,white,muted = Color(7,23,30,150),Color(16,47,58,120),Color(34,201,190),Color(255,209,102),Color(5,30,36),Color(240,247,243),Color(156,184,185)
local red = Color(240,106,90)
local oldEscape=(hook.GetTable().OnPauseMenuShow or {})["KavenTickets.Escape"]
if oldEscape then oldEscape() end
hook.Remove("PlayerButtonDown","KavenTickets.Key")
hook.Remove("OnPauseMenuShow","KavenTickets.Escape")
local function action(id,name)
    net.Start("kaven_tickets_action") net.WriteUInt(id,32) net.WriteString(name) net.SendToServer()
end

local fontScale
local function fonts(s)
    if fontScale==s then return end
    fontScale=s
    surface.CreateFont("KavenTicketTitle",{font="Kaven Titre",size=math.floor(15*s),weight=400,antialias=true,extended=true})
    surface.CreateFont("KavenTicketText",{font="Kaven Texte Moyen",size=math.floor(12*s),weight=400,antialias=true,extended=true})
    surface.CreateFont("KavenTicketSmall",{font="Kaven Texte Moyen",size=math.floor(12*s),weight=400,antialias=true,extended=true})
end
local function label(parent,text,font,color,x,y,w,h)
    local l=parent:Add("DLabel") l:SetText(text) l:SetFont(font) l:SetTextColor(color)
    l:SetPos(x,y) l:SetSize(w,h) return l
end
local function button(parent,text,x,y,w,h,color,callback,enabled)
    local b=parent:Add("DButton") b:SetText("") b:SetPos(x,y) b:SetSize(w,h)
    b:SetEnabled(enabled~=false)
    b.Paint=function(self,bw,bh)
        local c=self:IsEnabled() and color or Color(29,58,67,210)
        draw.RoundedBox(6,0,0,bw,bh,c)
        if self:IsHovered() and self:IsEnabled() then draw.RoundedBox(6,0,0,bw,bh,Color(255,255,255,22)) end
        draw.SimpleText(text,"KavenTicketSmall",bw/2,bh/2,self:IsEnabled() and ink or muted,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    b.DoClick=callback return b
end
local function croix(parent,x,y,taille,couleur,bulle,clic)
    local b=parent:Add("DButton") b:SetText("") b:SetPos(x,y) b:SetSize(taille,taille)
    b:SetTooltip(bulle)
    b.Paint=function(self,bw,bh)
        draw.RoundedBox(5,0,0,bw,bh,self:IsHovered() and Color(couleur.r,couleur.g,couleur.b,70) or Color(255,255,255,18))
        draw.SimpleText("x","KavenTicketSmall",bw/2,bh/2-1,couleur,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    b.DoClick=clic return b
end

local function tabOuvert()
    if KAVEN and KAVEN.Tab and KAVEN.Tab.Visible then return true end
    return FAdmin~=nil and FAdmin.ScoreBoard~=nil and FAdmin.ScoreBoard.Visible==true
end
function T.Rebuild()
    if IsValid(T.Panel) then T.Panel:Remove() end
    local rows=visibleRows()
    local me=LocalPlayer()
    if not T.IsStaff(me) or #rows==0 then return end
    local s=math.Clamp(ScrH()/1080,0.82,1.1)
    fonts(s)
    local fondateur=T.IsFounder and T.IsFounder(me)
    local w=math.floor(272*s) local top=math.floor(150*s) local haut=116*s
    local p=vgui.Create("DPanel") T.Panel=p



    local bas=ScrH()-130*s
    local cx,cy=chat.GetChatBoxPos()
    local cw=select(1,chat.GetChatBoxSize())
    if cx and cy and cw and cx<20*s+w and cx+cw>20*s and cy>top then bas=math.min(bas,cy-10*s) end


    local entete=T.Moi and math.floor(22*s) or 0
    p:SetPos(20*s,top) p:SetSize(w,math.min(math.max(bas-top-entete,haut),#rows*(haut+5*s))+entete)
    p:SetMouseInputEnabled(true) p:SetKeyboardInputEnabled(false)
    p.Paint=function() end
    p.Think=function(self)
        local cache=tabOuvert()
        if cache~=self.kvnCache then
            self.kvnCache=cache
            self:SetAlpha(cache and 0 or 255)
            self:SetMouseInputEnabled(not cache)
        end
    end
    if entete>0 then
        local m=T.Moi
        local texte="Ta semaine : "..m.tickets.." ticket"..(m.tickets>1 and "s" or "")
        if m.notes>0 then texte=texte.." · "..(string.gsub(string.format("%.1f",m.moyenne),"%.",",")).."/5 ("..m.notes.." note"..(m.notes>1 and "s" or "")..")" end
        local e=p:Add("DPanel") e:Dock(TOP) e:SetTall(entete-3*s) e:DockMargin(0,0,0,3*s)
        e:SetTooltip("Remise à zéro chaque vendredi soir à minuit. Le détail : !staff")
        e.Paint=function(_,ew,eh)
            draw.RoundedBox(6,0,0,ew,eh,bg)
            draw.SimpleText(texte,"KavenTicketSmall",8*s,eh/2,gold,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
        end
    end
    local scroll=p:Add("DScrollPanel") scroll:Dock(FILL)
    local bar=scroll:GetVBar() bar:SetWide(3*s) bar:SetHideButtons(true)
    bar.Paint=function() end
    bar.btnGrip.Paint=function(_,bw,bh) draw.RoundedBox(2,0,0,bw,bh,teal) end
    local bx,bw=190*s,74*s
    for _,r in ipairs(rows) do
        local mine=r.owner==me:SteamID64()
        local claimed=r.owner and r.owner~=""
        local c=scroll:Add("DPanel") c:Dock(TOP) c:SetTall(haut) c:DockMargin(0,0,0,5*s)
        c.Paint=function(_,cw,ch)
            draw.RoundedBox(10,0,0,cw,ch,bg)
            draw.RoundedBox(8,2,2,cw-4,ch-4,card)
            draw.RoundedBox(2,8*s,9*s,3*s,16*s,mine and teal or gold)
        end
        label(c,r.name,"KavenTicketTitle",white,16*s,6*s,(fondateur and 120 or 140)*s,20*s):SetTooltip(r.name)

        croix(c,166*s,7*s,17*s,muted,mine and "Relâcher et masquer ce ticket chez toi" or "Masquer ce ticket chez toi (les autres staffs le gardent)",function()
            if mine then action(r.id,"release") end
            T.Hidden[r.id]=signature(r)
            saveHidden() T.Rebuild()
        end)

        if fondateur then
            croix(c,146*s,7*s,17*s,red,"Retirer ce ticket pour tout le monde (fondateurs)",function() action(r.id,"remove") end)
        end
        local state=claimed and (mine and "Ton ticket" or (r.ownername or "Staff")) or "En attente"
        label(c,"#"..r.id.." · "..state,"KavenTicketSmall",mine and teal or gold,12*s,27*s,172*s,15*s):SetTooltip(state)
        local msg=label(c,(r.online and "" or "[Déconnecté] ")..r.message,"KavenTicketText",white,12*s,45*s,172*s,64*s)
        msg:SetWrap(true) msg:SetContentAlignment(7) msg:SetTooltip(r.message)
        local names={{"Goto","go"},{"Bring","bring"},{r.frozen and "Unfreeze" or "Freeze",r.frozen and "unfreeze" or "freeze"},{"Return","back"},{"Spectate","watch"},{not claimed and "Claim" or mine and "Close" or "Claimed",mine and "close" or "claim"}}
        for i,a in ipairs(names) do
            local cmd=a[2]

            local enabled=i==6 and (not claimed or mine) or (i<6 and r.online)
            local color=i==6 and (mine and teal or gold) or Color(133,190,190,235)
            button(c,a[1],bx,(8+(i-1)*17)*s,bw,15*s,color,function() action(r.id,cmd) end,enabled)
        end
    end
end
net.Receive("kaven_tickets_state",function()
    local size=net.ReadUInt(16)
    if size>60000 then return end
    local raw=util.Decompress(net.ReadData(size),200000)
    local rows=raw and util.JSONToTable(raw)
    if not istable(rows) then return end
    local known={} for _,r in ipairs(T.Rows) do known[r.id]=true end
    local fresh=false for _,r in ipairs(rows) do if not known[r.id] then fresh=true break end end

    local open,changed={},false for _,r in ipairs(rows) do open[r.id]=true end
    for id in pairs(T.Hidden) do if not open[id] then T.Hidden[id]=nil changed=true end end
    if changed then saveHidden() end
    T.Rows=rows T.Rebuild()
    if fresh and T.IsStaff(LocalPlayer()) then surface.PlaySound("buttons/button15.wav") end
end)

net.Receive("kaven_tickets_moi",function()
    T.Moi={tickets=net.ReadUInt(16),notes=net.ReadUInt(16),moyenne=net.ReadFloat()}
    if IsValid(T.Panel) then T.Rebuild() end
end)

concommand.Add("kaven_tickets",function()
    if not T.IsStaff(LocalPlayer()) then return end
    T.Hidden={} saveHidden()
    T.Rebuild() action(0,"sync")
end)
hook.Add("OnScreenSizeChanged","KavenTickets.Size",function() T.Rebuild() end)
hook.Add("InitPostEntity","KavenTickets.Ready",function() timer.Simple(3,function() if T.IsStaff(LocalPlayer()) then action(0,"sync") end end) end)
timer.Create("KavenTickets.Access",2,0,function()
    if not T.IsStaff(LocalPlayer()) and IsValid(T.Panel) then T.Rows={} T.Rebuild() end
end)
T.Rebuild()

