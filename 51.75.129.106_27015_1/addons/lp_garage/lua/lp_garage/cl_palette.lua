-- oink.industries
-- lua source: addons/lp_garage/lua/lp_garage/cl_palette.lua
-- Éditeur de la concession. Le modèle 3D reste visible et manipulable.
local H,U=LPHud,LPGarage.UI
local S,C,P,L=H.S,U.C,U.P,U.L
local blanc=Material("vgui/gradient-l")
local noir=Material("vgui/gradient-d")
local spectre={}
for i=0,89 do spectre[i]=HSVToColor(i*4,1,1) end

local function zone(parent,x,y,w,h,dessiner,changer)
    local p=vgui.Create("DPanel",parent)
    p:SetPos(x,y)
    p:SetSize(w,h)
    p:SetCursor("crosshair")
    p.Paint=dessiner
    function p:OnCursorMoved(px,py)
        if self.glisse then changer(math.Clamp(px/(w-1),0,1),math.Clamp(py/(h-1),0,1)) end
    end
    function p:OnMousePressed(code)
        if code~=MOUSE_LEFT then return end
        self.glisse=true
        self:MouseCapture(true)
        self:OnCursorMoved(self:CursorPos())
    end
    function p:OnMouseReleased()
        self.glisse=false
        self:MouseCapture(false)
    end
end

function LPGarage.Palette(parent,x,y,w,h,initial,apercu,fin)
    local p=vgui.Create("DPanel",parent)
    p:SetPos(x,y)
    p:SetSize(w,h)
    p:SetZPos(100)
    parent:SetKeyboardInputEnabled(true)
    local marge=S(14)
    local largeur=w-2*marge
    local champs,maj,erreur={},false,nil
    local teinte,sat,val=0,0,1
    local choix,appliquer
    local function definir(r,g,b,source)
        if source~="palette" then
            local angle,s,v=ColorToHSV(Color(r,g,b))
            if s>0 then teinte=angle end
            sat,val=s,v
        end
        local hex=string.format("#%02X%02X%02X",r,g,b)
        choix={hex,r,g,b}
        maj=true
        for i,e in ipairs(champs) do
            if i~=source then e:SetText(i==4 and hex or tostring(choix[i+1])) end
        end
        maj=false
        erreur=nil
        appliquer:SetEnabled(true)
        apercu(choix)
    end
    local function depuisPalette()
        local c=HSVToColor(teinte%360,sat,val)
        definir(math.Round(c.r),math.Round(c.g),math.Round(c.b),"palette")
    end
    local function modifier(i,texte)
        if maj then return end
        if i==4 then
            local hex=string.Trim(texte):gsub("^#","")
            if #hex==6 and hex:match("^%x+$") then
                return definir(tonumber(hex:sub(1,2),16),tonumber(hex:sub(3,4),16),tonumber(hex:sub(5),16),i)
            end
            erreur="Utilise 6 chiffres ou lettres A à F."
        else
            local rgb={}
            for j=1,3 do
                local s=champs[j]:GetValue()
                if not s:match("^%d%d?%d?$") or tonumber(s)>255 then
                    erreur="Entre un nombre de 0 à 255."
                    appliquer:SetEnabled(false)
                    return
                end
                rgb[j]=tonumber(s)
            end
            return definir(rgb[1],rgb[2],rgb[3],i)
        end
        appliquer:SetEnabled(false)
    end
    function p:Paint()
        H.Boite(0,0,w,h,S(14),C.Carte)
        H.Texte("Teinte sur mesure",P.Titre,marge,S(13),C.Ivoire)
        H.Texte("Glisse pour choisir ta couleur",P.Sous,marge,S(42),C.Gris)
        H.BoiteBord(w-marge-S(30),S(14),S(30),S(30),S(9),{choix[2],choix[3],choix[4]},C.Gris)
        H.Texte("Code hexadécimal",P.Gras,marge,S(339),C.Ivoire)
        H.Texte(erreur or "Rouge, vert et bleu de 0 à 255",P.Petit,marge,S(411),erreur and C.Rouge or C.Gris)
    end
    zone(p,marge,S(70),largeur,S(146),function(_,bw,bh)
        surface.SetDrawColor(HSVToColor(teinte%360,1,1))
        surface.DrawRect(0,0,bw,bh)
        surface.SetDrawColor(255,255,255)
        surface.SetMaterial(blanc)
        surface.DrawTexturedRect(0,0,bw,bh)
        surface.SetDrawColor(0,0,0)
        surface.SetMaterial(noir)
        surface.DrawTexturedRect(0,0,bw,bh)
        local cx,cy=sat*(bw-1),(1-val)*(bh-1)
        H.Rond(cx,cy,S(8),C.Marine)
        H.Rond(cx,cy,S(7),C.Ivoire)
        H.Rond(cx,cy,S(5),{choix[2],choix[3],choix[4]})
    end,function(u,v) sat,val=u,1-v depuisPalette() end)
    zone(p,marge,S(226),largeur,S(24),function(_,bw,bh)
        for i=0,89 do
            surface.SetDrawColor(spectre[i])
            surface.DrawRect(math.floor(i*bw/90),S(4),math.ceil(bw/90),bh-S(8))
        end
        local cx=math.Clamp(teinte/360*bw,S(4),bw-S(4))
        H.BoiteBord(cx-S(4),0,S(8),bh,S(4),C.Ivoire,C.Marine)
    end,function(u)
        teinte=u*360
        if sat==0 or val==0 then sat,val=1,1 end
        depuisPalette()
    end)
    local pas=math.floor((largeur+S(7))/3)
    for i,nom in ipairs({"Rouge","Vert","Bleu","Hex"}) do
        local hex=i==4
        local bx=marge+(hex and 0 or (i-1)*pas)
        local e=vgui.Create("DTextEntry",p)
        champs[i]=e
        e:SetPos(bx,hex and S(363) or S(282))
        e:SetSize(hex and largeur-S(42) or pas-S(7),S(36))
        e:SetFont(P.Gras)
        e:SetDrawBackground(false)
        e:SetUpdateOnType(true)
        e:SetDrawLanguageID(false)
        if not hex then
            local label=vgui.Create("DLabel",p)
            label:SetPos(bx,S(258))
            label:SetSize(pas,S(20))
            label:SetFont(P.Sous)
            label:SetTextColor(Color(unpack(C.Ivoire)))
            label:SetText(nom)
        end
        e.Paint=function(self,bw,bh)
            H.BoiteBord(0,0,bw,bh,S(8),C.Marine,self:HasFocus() and C.Or or C.Bord)
            self:DrawTextEntryText(Color(243,239,227),Color(54,80,121),Color(230,194,120))
        end
        e.OnValueChange=function(_,texte) modifier(i,texte) end
        e.OnGetFocus=function(self) self:SelectAllText(true) end
    end
    local copie=U.Bouton(p,"",false,function()
        SetClipboardText(choix[1])
        H.Notifier("Couleur copiée "..choix[1],4,2)
    end)
    copie:SetPos(w-marge-S(36),S(363))
    copie:SetSize(S(36),S(36))
    copie:SetTooltip("Copier le code hexadécimal")
    copie.Paint=function(self,bw,bh)
        H.Boite(0,0,bw,bh,S(8),self:IsHovered() and C.Bord or C.Marine)
        H.Icone("copy",bw/2,bh/2,S(16),C.Ivoire)
    end
    local function fermer(valider)
        parent:SetKeyboardInputEnabled(false)
        p:Remove()
        fin(valider and choix or nil)
    end
    local annuler=U.Bouton(p,"Annuler",false,function() fermer(false) end)
    appliquer=U.Bouton(p,"Appliquer",true,function() if not erreur then fermer(true) end end)
    local bw=math.floor((largeur-S(8))/2)
    annuler:SetPos(marge,h-marge-S(42))
    appliquer:SetPos(w-marge-bw,h-marge-S(42))
    annuler:SetSize(bw,S(42))
    appliquer:SetSize(bw,S(42))
    definir(initial[2],initial[3],initial[4])
end

