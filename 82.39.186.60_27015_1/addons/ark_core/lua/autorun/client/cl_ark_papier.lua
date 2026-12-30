-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_papier.lua
-- Fenêtres communes à l'inventaire et au marché.
ARK_PAPIER = ARK_PAPIER or {}
local UI = ARK_PAPIER
UI.Encre, UI.Or, UI.Clair = Color(25, 20, 15), Color(174, 126, 48), Color(238, 231, 212)
local materiaux = {}
function UI.Image(path, x, y, w, h)
    materiaux[path] = materiaux[path] or Material(path, "smooth noclamp")
    local m = materiaux[path]
    if m:IsError() then return false end
    surface.SetMaterial(m) surface.SetDrawColor(255, 255, 255)
    surface.DrawTexturedRect(x, y, w, h)
    return true
end
function UI.S(n) return math.floor(n * math.min(ScrW() / 1920, ScrH() / 1080)) end
local function Fonts()
    surface.CreateFont("ArkPapierTitre", {font="JANSINA", size=math.max(18, UI.S(26)), extended=true, antialias=true})
    surface.CreateFont("ArkPapierTexte", {font="Poppins SemiBold", size=math.max(13, UI.S(19)), extended=true, antialias=true})
    surface.CreateFont("ArkPapierPetit", {font="Poppins SemiBold", size=math.max(11, UI.S(16)), extended=true, antialias=true})
end
Fonts()
hook.Add("OnScreenSizeChanged", "ArkPapierPolices", Fonts)
function UI.Fond(w, h)
    surface.SetDrawColor(195, 188, 169) surface.DrawRect(0, 0, w, h)
    UI.Image("ark_hdv/ark_hdv_popup.png", 0, 0, w, h)
    surface.SetDrawColor(35, 29, 22) surface.DrawOutlinedRect(UI.S(9), UI.S(9), w-UI.S(18), h-UI.S(18), 1)
end
function UI.Button(parent, label, x, y, w, h, callback)
    local b = vgui.Create("DButton", parent)
    b:SetPos(x,y) b:SetSize(w,h) b:SetText("")
    b.Paint = function(self, bw, bh)
        surface.SetDrawColor(self:IsHovered() and Color(65,48,34) or UI.Encre)
        surface.DrawRect(0,0,bw,bh)
        surface.SetDrawColor(UI.Or) surface.DrawRect(0,0,bw,1)
        draw.SimpleText(type(label)=="function" and label() or label,"ArkPapierTitre",bw/2,bh/2,UI.Clair,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    b.DoClick = function() if callback then callback() end end
    return b
end
function UI.Frame(title, width, height)
    if IsValid(UI.Active) then UI.Active:Remove() end
    local root = vgui.Create("EditablePanel")
    root:SetSize(ScrW(),ScrH()) root:MakePopup() root:SetZPos(32760)
    root.Paint = function(_,w,h) surface.SetDrawColor(0,0,0,155) surface.DrawRect(0,0,w,h) end
    local body = vgui.Create("EditablePanel",root)
    body:SetSize(math.min(ScrW()-24,UI.S(width)), math.min(ScrH()-24,UI.S(height))) body:Center()
    body.Paint = function(_,w,h)
        UI.Fond(w,h)
        draw.SimpleText(title,"ArkPapierTitre",UI.S(28),UI.S(25),UI.Encre)
    end
    root.Body = body
    UI.Button(body,"×",body:GetWide()-UI.S(54),UI.S(18),UI.S(30),UI.S(30),function() root:Remove() end)
    root.OnKeyCodePressed = function(_,code) if code==KEY_ESCAPE then root:Remove() end end
    root.OnRemove = function() if UI.Active==root then UI.Active=nil end end
    UI.Active=root
    return root,body
end
hook.Add("ARK_EscapeCapture","ArkPapierFermer",function()
    if IsValid(UI.Active) then UI.Active:Remove() return true end
end)
function UI.Label(parent,text,x,y,w,h)
    local l=vgui.Create("DLabel",parent) l:SetPos(x,y) l:SetSize(w,h)
    l:SetFont("ArkPapierTexte") l:SetTextColor(UI.Encre) l:SetText(text) l:SetWrap(true)
    return l
end
function UI.Input(parent,value,x,y,w,h)
    local e=vgui.Create("DTextEntry",parent) e:SetPos(x,y) e:SetSize(w,h)
    e:SetFont("ArkPapierTexte") e:SetValue(tostring(value or "")) e:SetUpdateOnType(true)
    e.Paint=function(self,ew,eh)
        surface.SetDrawColor(30,25,20,225) surface.DrawRect(0,0,ew,eh)
        surface.SetDrawColor(UI.Or) surface.DrawOutlinedRect(0,0,ew,eh,1)
        self:DrawTextEntryText(UI.Clair,UI.Or,UI.Clair)
    end
    return e
end
function UI.Prompt(opts)
    local root,b=UI.Frame(opts.title or "Quantité",520,290)
    UI.Label(b,opts.text or "",UI.S(28),UI.S(66),b:GetWide()-UI.S(56),UI.S(60))
    local input=UI.Input(b,opts.value or "",UI.S(28),UI.S(137),b:GetWide()-UI.S(56),UI.S(42))
    if opts.numeric then input:SetNumeric(true) end
    local errorLabel=UI.Label(b,"",UI.S(28),UI.S(182),b:GetWide()-UI.S(56),UI.S(26))
    errorLabel:SetFont("ArkPapierPetit") errorLabel:SetTextColor(Color(133,35,23))
    local function submit()
        local value=input:GetValue()
        if opts.numeric then
            local number=tonumber(value)
            if not number or number~=number or number==math.huge or number<1 or number~=math.floor(number) then
                errorLabel:SetText("Entre un nombre entier positif.") return
            end
        end
        if opts.validate then
            local err=opts.validate(value)
            if err then errorLabel:SetText(err) return end
        end
        root:Remove() if opts.onConfirm then opts.onConfirm(value) end
    end
    UI.Button(b,"Annuler",UI.S(28),b:GetTall()-UI.S(72),UI.S(180),UI.S(40),function() root:Remove() end)
    UI.Button(b,opts.confirm or "Valider",UI.S(222),b:GetTall()-UI.S(72),b:GetWide()-UI.S(250),UI.S(40),submit)
    input.OnEnter=submit input:RequestFocus()
    return root
end
function UI.Confirm(opts)
    local root,b=UI.Frame(opts.title or "Confirmation",540,260)
    UI.Label(b,opts.text or "",UI.S(28),UI.S(68),b:GetWide()-UI.S(56),UI.S(100))
    UI.Button(b,"Annuler",UI.S(28),b:GetTall()-UI.S(70),UI.S(200),UI.S(40),function() root:Remove() end)
    UI.Button(b,opts.confirm or "Confirmer",UI.S(244),b:GetTall()-UI.S(70),b:GetWide()-UI.S(272),UI.S(40),function()
        root:Remove() if opts.onConfirm then opts.onConfirm() end
    end)
    return root
end
-- Même contrat AddOption que les extensions de l'inventaire, sans menu Derma.
function UI.Menu()
    local menu={options={}}
    function menu:AddOption(label,callback)
        local option={label=label,callback=callback}
        function option:SetIcon() end
        function option:SetEnabled(enabled) self.disabled=not enabled end
        self.options[#self.options+1]=option
        return option
    end
    function menu:AddSpacer() end
    function menu:Open()
        local root,b=UI.Frame("Actions de l'objet",460,math.min(760,90+#self.options*48))
        local scroll=vgui.Create("DScrollPanel",b)
        scroll:SetPos(UI.S(28),UI.S(68)) scroll:SetSize(b:GetWide()-UI.S(56),b:GetTall()-UI.S(96))
        for i,o in ipairs(self.options) do
            local button=UI.Button(scroll,o.label,0,UI.S((i-1)*48),scroll:GetWide()-UI.S(16),UI.S(40),function()
                if o.disabled then return end
                root:Remove() if o.callback then o.callback() end
            end)
            button:SetEnabled(not o.disabled)
        end
    end
    return menu
end

