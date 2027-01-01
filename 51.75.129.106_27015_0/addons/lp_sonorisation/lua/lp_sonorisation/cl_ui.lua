-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/cl_ui.lua
-- Identité visuelle commune aux consoles et au porte-bloc.
local U={}
LP_Sono.UI=U
U.bg=Color(12,17,26)
U.panel=Color(24,33,46)
U.rail=Color(37,49,66)
U.border=Color(65,82,104)
U.primary=Color(108,235,201)
U.white=Color(242,247,255)
U.soft=Color(171,191,214)
U.blue=Color(112,192,255)
U.gold=Color(255,191,107)
U.danger=Color(255,140,146)
U.stop=Color(93,39,53)
U.action=Color(31,77,91)
U.focus=Color(27,65,68)
U.hover=Color(255,255,255,15)
U.down=Color(0,0,0,34)
if surface and surface.CreateFont then
    for name,p in pairs({Title={26,760},Lead={20,700},Body={16,500},Button={16,680},Note={15,500},Tag={14,700}}) do
        surface.CreateFont("LP."..name,{font="Segoe UI",size=p[1],weight=p[2],extended=true,antialias=true})
    end
end
local function size(t,font)
    surface.SetFont(font)
    return surface.GetTextSize(t)
end
local accents={
    ["à"]="a",["â"]="a",["ä"]="a",["À"]="a",["Â"]="a",["Ä"]="a",
    ["ç"]="c",["Ç"]="c",["é"]="e",["è"]="e",["ê"]="e",["ë"]="e",
    ["É"]="e",["È"]="e",["Ê"]="e",["Ë"]="e",["î"]="i",["ï"]="i",["Î"]="i",["Ï"]="i",
    ["ô"]="o",["ö"]="o",["Ô"]="o",["Ö"]="o",["œ"]="oe",["Œ"]="oe",
    ["ù"]="u",["û"]="u",["ü"]="u",["Ù"]="u",["Û"]="u",["Ü"]="u"
}
function U.searchKey(value)
    local folded=value:gsub("[\194-\244][\128-\191]*",accents)
    return (folded:gsub("[A-Z]",string.lower))
end
function U.fit(t,font,w)
    if not surface.GetTextSize or size(t,font)<=w then return t end
    local lo,hi=0,utf8.len(t) or 0
    local function prefix(n)
        if n==0 then return "" end
        return t:sub(1,(utf8.offset(t,n+1) or #t+1)-1)
    end
    while lo<hi do
        local m=math.ceil((lo+hi)/2)
        if size(prefix(m).."…",font)<=w then lo=m else hi=m-1 end
    end
    return prefix(lo).."…"
end
function U.shell(w,h)
    draw.RoundedBox(14,0,0,w,h,U.border)
    draw.RoundedBox(13,1,1,w-2,h-2,U.bg)
end
function U.logo(x,y)
    draw.RoundedBox(9,x,y,34,34,U.primary)
    for i,v in ipairs({10,19,14,7}) do draw.RoundedBox(2,x+3+i*5,y+17-v/2,3,v,U.bg) end
end
function U.header(title,sub,w,reserved)
    U.logo(17,15)
    draw.SimpleText(U.fit(title,"LP.Title",math.max(1,w-64-(reserved or 55))),"LP.Title",63,8,U.white)
    draw.SimpleText(U.fit(sub,"LP.Note",math.max(1,w-76)),"LP.Note",64,36,U.soft)
end
function U.tile(self,w,h,on)
    local hover=self:IsHovered()
    draw.RoundedBox(9,0,0,w,h,on and U.primary or hover and U.blue or U.rail)
    draw.RoundedBox(8,1,1,w-2,h-2,on and U.focus or hover and U.rail or U.panel)
end
function U.button(self,w,h,t,on)
    local off=not self:IsEnabled()
    local danger=t=="Confirmer le rangement" or t=="Tout ranger…" or t:find("Démonter",1,true) or t:find("Supprimer",1,true)
    local bg=off and U.panel or on and U.primary or danger and U.stop or U.rail
    draw.RoundedBox(7,0,0,w,h,bg)
    if not off and self:IsHovered() then draw.RoundedBox(7,0,0,w,h,self:IsDown() and U.down or U.hover) end
    local font=h<30 and "LP.Tag" or "LP.Button"
    if self.lpButtonText~=t or self.lpWidth~=w or self.lpHeight~=h then
        self.lpButtonText,self.lpWidth,self.lpHeight=t,w,h
        if surface.GetTextSize and size(t,font)>w-10 then font="LP.Tag" end
        self.lpFont=font
        self.lpFit=U.fit(t,font,w-8)
        if self.lpFit~=t and self:GetTooltip()==nil then self:SetTooltip(t) end
    end
    draw.SimpleText(self.lpFit,self.lpFont,w/2,h/2,off and U.soft or on and U.bg or danger and U.danger or U.white,1,1)
end

function U.input(p,combo)
    local function fill(self,w,h)
        local focused=not combo and self:HasFocus()
        draw.RoundedBox(6,0,0,w,h,focused and U.primary or self:IsHovered() and U.border or U.rail)
        draw.RoundedBox(5,1,1,w-2,h-2,U.bg)
    end
    p:SetFont("LP.Note")
    p:SetTextColor(U.white)
    if combo then
        p.Paint=fill
        if IsValid(p.DropButton) then
            p.DropButton.Paint=function(_,w,h)
                surface.SetDrawColor(U.primary)
                surface.DrawLine(w/2-3,h/2-2,w/2,h/2+1)
                surface.DrawLine(w/2,h/2+1,w/2+3,h/2-2)
            end
        end
    else
        p:SetCursorColor(U.primary)
        p.Paint=function(self,w,h)
            fill(self,w,h)
            if self:GetValue()=="" and not self:HasFocus() then
                draw.SimpleText(U.fit(self:GetPlaceholderText() or "","LP.Note",w-12),"LP.Note",6,h/2,U.soft,0,1)
            end
            self:DrawTextEntryText(U.white,U.action,U.primary)
        end
    end
end

local artwork={}
local fallback={mix="xs",sound="diff_paire_double",stage="xxl"}
local shade=Material("vgui/gradient-l")
function U.cover(name,x,y,w,h,zoom)
    if not artwork[name] then
        local m=Material("lp_sonorisation/ui/"..name..".png","smooth mips")
        if m:IsError() then m=Material("lp_sonorisation/scenes/"..fallback[name]..".png","smooth mips") end
        artwork[name]=m
    end
    local m=artwork[name]
    if not surface.DrawTexturedRectUV or m:IsError() then return end
    local ratio=w/h*.6
    local u,v=math.min(1,ratio)*.5/zoom,math.min(1,1/ratio)*.5/zoom
    surface.SetDrawColor(255,255,255)
    surface.SetMaterial(m)
    surface.DrawTexturedRectUV(x,y,w,h,.5-u,.5-v,.5+u,.5+v)
end
function U.banner(name,x,y,w,h)
    U.cover(name,x,y,w,h,1)
    surface.SetMaterial(shade)
    surface.SetDrawColor(U.panel)
    surface.DrawTexturedRect(x,y,w,h)
    surface.DrawTexturedRect(x,y,w*.64,h)
end
function U.scroll(p)
    if not p.GetVBar then return end
    local bar=p:GetVBar()
    if not IsValid(bar) or not IsValid(bar.btnGrip) then return end
    bar:SetWide(10)
    bar.Paint=function() end
    bar.btnUp.Paint=bar.Paint
    bar.btnDown.Paint=bar.Paint
    bar.btnGrip.Paint=function(self,w,h)
        draw.RoundedBox(3,2,0,w-4,h,self:IsHovered() and U.primary or U.border)
    end
end
-- Menus contextuels des câbles et du stock. Conserver les actions Derma.
function U.menu()
    local menu=DermaMenu()
    local add=menu.AddOption
    menu.Paint=function(_,w,h) draw.RoundedBox(4,0,0,w,h,U.panel) end
    menu.AddOption=function(self,...)
        local b=add(self,...)
        b:SetFont("LP.Button")
        b:SetTextColor(U.white)
        b.Paint=function(item,w,h)
            if item:IsHovered() then
                draw.RoundedBox(4,0,0,w,h,U.focus)
                draw.RoundedBox(0,0,2,3,h-4,U.primary)
            end
        end
        return b
    end
    return menu
end
-- Conserver la gestion native du focus et les callbacks d'annulation.
local function dialog(f,yes)
    if not IsValid(f) or not f.GetChildren then return f end
    f.Paint=function(_,w,h) U.shell(w,h) end
    local function skin(parent)
        for _,child in ipairs(parent:GetChildren()) do
            local kind=child:GetName()
            if kind=="DLabel" then child:SetTextColor(U.white)
            elseif kind=="DTextEntry" then U.input(child)
            elseif kind=="DButton" and child:GetText()~="" then
                local positive=child:GetText()==yes
                child:SetTextColor(positive and U.bg or U.white)
                child.Paint=function(self,w,h)
                    draw.RoundedBox(5,0,0,w,h,positive and U.primary or U.rail)
                    if self:IsHovered() then draw.RoundedBox(5,0,0,w,h,U.hover) end
                end
            end
            skin(child)
        end
    end
    skin(f)
    return f
end
function U.confirm(message,title,yes,accept,no,cancel)
    return dialog(Derma_Query(message,title,yes,accept,no,cancel),yes)
end
function U.prompt(title,message,default,accept)
    return dialog(Derma_StringRequest(title,message,default,accept,nil,"Valider","Annuler"),"Valider")
end

-- Réglage des appareils et des colonnes. Une recherche teste un seul point par image.
function U.adjustPlacement(button,title,state,refresh,close,validate,more,cancel)
    local f=vgui.Create("DFrame")
    f.lpAdjust=true
    f:SetSize(354,486) f:SetPos(12,math.max(6,(ScrH()-486)/2))
    f:SetTitle("") f:ShowCloseButton(false) f:MakePopup()
    local step=12
    local search
    local origin=state.fixed
    local angle=state.turn
    local function change(pos,yaw)
        search=nil
        state.fixed,state.turn=pos,yaw%360
        refresh()
    end
    f.Paint=function(_,w,h)
        U.shell(w,h)
        U.header("Ajuster la position",U.fit(title,"LP.Button",280),w)
        draw.SimpleText("Déplacer selon la vue","LP.Button",16,74,U.primary)
        draw.SimpleText("Pas de "..step.." u","LP.Note",w-16,74,U.soft,2)
        draw.SimpleText("Orientation","LP.Button",16,218,U.primary)
        draw.SimpleText(math.floor(state.turn+.5)%360 .."°","LP.Button",w-16,218,U.white,2)
        local status=search and "Recherche en cours…" or state.err or "Emplacement disponible"
        draw.SimpleText(U.fit(status,"LP.Note",322),"LP.Note",16,338,state.err and U.danger or U.primary)
    end
    button(f,306,11,34,30,"X",close)
    for _,v in ipairs({{"Avancer",1,0,126,97},{"Gauche",0,-1,16,134},{"Droite",0,1,236,134},{"Reculer",-1,0,126,171}}) do
        local c=v
        button(f,c[4],c[5],102,33,c[1],function()
            local a=Angle(0,LocalPlayer():EyeAngles().y,0)
            change(state.fixed+(a:Forward()*c[2]+a:Right()*c[3])*step,state.turn)
        end)
    end
    button(f,126,134,102,33,"Pas fin",function() step=step==12 and 1 or 12 end,function() return step==1 end)
    for i,r in ipairs({-90,-15,15,90}) do
        local n=r
        button(f,16+(i-1)*82,242,76,34,(n>0 and "+" or "−")..math.abs(n).."°",function()
            change(state.fixed,state.turn+n)
        end)
    end
    button(f,16,289,210,38,"Trouver une place à proximité",function()
        if not search then search={pos=state.fixed,i=0} end
    end)
    button(f,234,289,104,38,"Réinitialiser",function() change(origin,angle) end)
    local ok=button(f,16,364,322,38,"Valider cet emplacement",function()
        if search then return end
        refresh()
        if IsValid(f) and not state.err then close() validate() end
    end,function() return not search and not state.err end)
    local think=f.Think
    f.Think=function(self)
        if think then think(self) end
        if not IsValid(self) then return end
        if search then
            local q=search
            state.fixed=q.pos+Angle(0,q.i*45,0):Forward()*(12+math.floor(q.i/8)*20)
            refresh()
            if not IsValid(self) then return end
            q.i=q.i+1
            if not state.err then search=nil
            elseif q.i>=24 then
                change(q.pos,state.turn)
                notification.AddLegacy("Aucune place trouvée. Position initiale conservée.",NOTIFY_ERROR,3)
            end
        end
        ok:SetEnabled(not search and not state.err)
    end
    button(f,16,409,158,30,"Suivre le viseur",function() state.fixed=nil close() refresh() end)
    button(f,180,409,158,30,"Voir en jeu",close)
    button(f,16,446,158,28,"Autres options",function() close() more() end)
    button(f,180,446,158,28,"Quitter la pose",function() close() cancel() end)
    return f
end

