-- oink.industries
-- lua source: addons/lp_hud/lua/autorun/client/lp_studio_ui.lua
-- Composants communs aux outils de développement Bots et Tournage.
-- Résolution du thème à l'ouverture, après le chargement des autoruns.
local U = {}
LPStudioUI = U
local scale, H, C = 1
local function S(n) return math.Round(n * scale) end
U.S = S

function U.Theme()
    H = LPHud
    C = H.Config.Couleurs
    local nextScale = math.min(ScrW()/1360, math.max(.74, ScrH()/1080 * H.Config.Echelle))
    if U.colors and scale == nextScale then return U.colors end
    scale = nextScale
    local palette = {}
    for key, rgb in pairs(C) do
        if istable(rgb) and isnumber(rgb[1]) then palette[key] = Color(unpack(rgb)) end
    end
    U.colors = palette
    for name, spec in pairs({Title={800,24}, Head={700,18}, Body={600,15}, Small={600,14}, Tag={800,13}, Button={700,15}}) do
        surface.CreateFont("Studio."..name, {font=H.Config.Polices[spec[1]] or "Roboto",
            size=S(spec[2]), weight=spec[1], extended=true, antialias=true})
    end
    return palette
end

function U.Scroll(p)
    local bar = p:GetVBar()
    bar:SetWide(S(10))
    bar:SetHideButtons(true)
    bar.Paint = function() end
    bar.btnGrip.Paint = function(self,w,h)
        H.Boite(S(3),0,w-S(5),h,S(3),self:IsHovered() and C.Or or C.ActifBord)
    end
end

function U.Menu(menu)
    U.Scroll(menu)
    menu.Paint = function(_,w,h) H.BoiteBord(0,0,w,h,S(8),C.Carte,C.ActifBord) end
    for _,opt in ipairs(menu:GetCanvas():GetChildren()) do
        opt:SetFont("Studio.Body")
        opt:SetTextInset(S(12),0)
        opt:SetTextColor(U.colors.Texte)
        opt.PerformLayout=function(self)
            local width=self:GetContentSize()
            self:SetSize(math.max(self:GetParent():GetWide(),width+S(32)),S(34))
        end
        opt.Paint = function(self,w,h)
            if self:IsHovered() then H.Boite(2,1,w-4,h-2,S(7),C.Actif) end
        end
    end
    menu:InvalidateLayout(true)
end

function U.Combo(e)
    e:SetTextInset(S(12),0)
    e:SetFont("Studio.Body")
    e:SetTextColor(U.colors.Texte)
    e.Paint = function(self,w,h)
        H.BoiteBord(0,0,w,h,S(9),C.Survol,self:IsMenuOpen() and C.Or or self:IsHovered() and C.ActifBord or C.Bord)
    end
    e.DropButton.Paint = function(_,w,h) H.Icone("chevronbas",w/2,h/2,S(13),C.Or) end
    e.OnMenuOpened = function(_,menu)
        U.Menu(menu)
        local x,y = menu:GetPos()
        menu:SetPos(math.max(0,math.min(x,ScrW()-menu:GetWide())),math.max(0,math.min(y,ScrH()-menu:GetTall())))
    end
end

function U.Entry(e,hint)
    e:SetFont("Studio.Body")
    e:SetDrawLanguageID(false)
    if e.SetTextInset then e:SetTextInset(S(10),0) end
    e.Paint = function(self,w,h)
        H.BoiteBord(0,0,w,h,S(9),C.Champ,self:HasFocus() and C.Or or C.Bord)
        if self:GetValue()=="" and not self:HasFocus() then
            draw.SimpleText(hint or "", "Studio.Body",S(12),h/2,U.colors.TexteGris,0,1)
        end
        self:DrawTextEntryText(U.colors.Texte,U.colors.ActifBord,U.colors.Texte)
    end
end

function U.Button(b,text,style)
    b:SetText("")
    b.Paint = function(self,w,h)
        local hot = self:IsHovered()
        local bg,fg = hot and C.ActifBord or C.Actif, U.colors.Texte
        if style=="primary" then bg,fg=hot and C.Ivoire or C.Or,U.colors.Marine
        elseif style=="danger" then bg,fg=hot and {155,44,59} or {72,34,52},hot and U.colors.Texte or Color(255,154,163)
        elseif style=="rec" then bg=hot and {196,57,72} or {165,42,59} end
        H.Boite(0,0,w,h,h/2,bg)
        if style=="rec" then H.Boite(S(15),h/2-S(5),S(10),S(10),S(5),C.Ivoire) end
        draw.SimpleText(text,"Studio.Button",w/2+(style=="rec" and S(6) or 0),h/2,fg,1,1)
    end
end

function U.Window(f,title,caption,entries,current,selectTab,summary)
    local p=U.Theme()
    local side,top=S(236),S(76)
    f:SetSize(math.min(S(1320),ScrW()-S(36)),math.min(S(820),ScrH()-S(36)))
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:SetDraggable(false)
    f:DockPadding(0,0,0,0)
    f:MakePopup()
    f:SetAlpha(0)
    f:AlphaTo(255,.14,0)
    local shade=vgui.Create("DPanel")
    shade:SetSize(ScrW(),ScrH())
    shade:SetMouseInputEnabled(false)
    shade.Paint=function(_,w,h) surface.SetDrawColor(6,7,9,170) surface.DrawRect(0,0,w,h) end
    f.OnRemove=function() if IsValid(shade) then shade:Remove() end end
    f.Paint=function(_,w,h)
        H.BoiteBord(0,0,w,h,S(16),C.F4Fond,C.F4Bord)
        H.Rect(side,0,1,h,C.F4Ligne)
        H.Rect(side,top,w-side,1,C.F4Ligne)
        local lw=H.Texte("LIBERTY","Studio.Tag",S(24),S(24),C.Texte)
        H.Texte("PARIS","Studio.Tag",S(29)+lw,S(24),C.TexteGris)
        draw.SimpleText(current(),"Studio.Title",side+S(24),top/2,p.Texte,0,1)
        draw.SimpleText(summary(),"Studio.Small",w-S(84),top/2,p.TexteGris,2,1)
    end
    local close=vgui.Create("DButton",f)
    close:SetText("")
    close:SetSize(S(36),S(36))
    close:SetPos(f:GetWide()-S(58),S(20))
    -- Le panneau de contenu transparent couvre aussi l'en-tête.
    close:SetZPos(10)
    close.Paint=function(self,w,h)
        H.Boite(0,0,w,h,h/2,self:IsHovered() and C.Actif or C.Champ)
        H.Icone("cross",w/2,h/2,S(16),C.Texte)
    end
    close.DoClick=function() f:Close() end
    local nav=vgui.Create("DPanel",f)
    nav:Dock(LEFT)
    nav:SetWide(side)
    nav:DockPadding(S(14),S(146),S(14),S(18))
    nav.Paint=function(_,w)
        H.Boite(S(14),S(60),w-S(28),S(64),S(12),C.Carte)
        draw.SimpleText(title,"Studio.Head",S(27),S(72),p.Texte)
        draw.SimpleText(caption(),"Studio.Small",S(27),S(96),p.TexteGris)
    end
    for _,item in ipairs(entries) do
        local b=vgui.Create("DButton",nav)
        b:Dock(TOP)
        b:SetTall(S(46))
        b:DockMargin(0,0,0,S(5))
        b:SetText("")
        b.Paint=function(self,w,h)
            local active=current()==item[1]
            if active or self:IsHovered() then H.Boite(0,0,w,h,S(10),active and C.Actif or C.Survol) end
            H.Icone(item[2],S(23),h/2,S(17),active and C.Or or C.TexteGris)
            draw.SimpleText(item[1],"Studio.Button",S(44),h/2,active and p.Texte or p.TexteGris,0,1)
        end
        b.DoClick=function() selectTab(item) end
    end
    local body=vgui.Create("DPanel",f)
    body:Dock(FILL)
    body:DockPadding(S(22),top+S(20),S(22),S(20))
    body.Paint=function() end
    return nav,body
end

-- Les anciennes installations du HUD ne fournissent pas encore les dialogues.
local function dialog(title,message,value,accept,callback,cancel)
    local f=vgui.Create("DFrame")
    f:SetSize(S(504),S(value and 210 or 168))
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:SetDraggable(false)
    f:MakePopup()
    f:DoModal()
    f.Paint=function(_,w,h)
        H.BoiteBord(0,0,w,h,S(14),C.F4Fond,C.ActifBord)
        draw.SimpleText(title,"Studio.Head",S(22),S(18),U.colors.Texte)
        draw.SimpleText(H.Couper(message,"Studio.Body",w-S(44)),"Studio.Body",S(22),S(58),U.colors.TexteGris)
    end
    local entry
    local function submit()
        local result=entry and entry:GetValue()
        f:Close()
        callback(result)
    end
    if value then
        entry=vgui.Create("DTextEntry",f)
        entry:SetPos(S(22),S(88))
        entry:SetSize(S(460),S(38))
        U.Entry(entry)
        entry:SetValue(value)
        entry:RequestFocus()
        entry:SelectAllText(true)
        entry.OnEnter=submit
    end
    for i,txt in ipairs({cancel or "Annuler",accept}) do
        local b=vgui.Create("DButton",f)
        b:SetPos(S(22+(i-1)*235),f:GetTall()-S(60))
        b:SetSize(S(225),S(38))
        U.Button(b,txt,i==2 and (value and "primary" or "danger"))
        b.DoClick=i==2 and submit or function() f:Close() end
    end
end
function U.Request(title,message,value,callback)
    if H.DemanderTexte then return H.DemanderTexte(title,message,value,callback) end
    dialog(title,message,value,"Valider",callback)
end
function U.Confirm(message,title,accept,callback,cancel)
    if H.Confirmer then return H.Confirmer(message,title,accept,callback,cancel) end
    dialog(title,message,nil,accept,callback,cancel)
end

