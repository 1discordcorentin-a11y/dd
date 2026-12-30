-- oink.industries
-- lua source: addons/ark_hdv/lua/ark_hdv/cl_hdv_ecran.lua
-- Présentation du marché. Les montants et les objets restent validés par le serveur.
-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(242,198,78), Color(246,206,114) }

if not CLIENT then return end
local H = ArkHDV
local frame, stage, grid, detail, selected
local rows, offset, view = {}, 0, "marche"
local scale = 1
local function S(n) return math.floor(n * scale) end
local function UI() return ARK_PAPIER end
local function cfg(id) return ArkItemConfig and ArkItemConfig[id] end
local function price(n) return H.FormatPrice(math.floor(tonumber(n) or 0)) .. " ryos" end
local function image(name,x,y,w,h) return UI().Image("ark_hdv/ark_hdv_"..name..".png",x,y,w,h) end
local function sameCharacter(cid) return IsValid(LocalPlayer()) and LocalPlayer():GetNWInt("CharacterId",0)==cid end
local names={}
local function shortName(text)
    local key=text..":"..S(116)
    if names[key] then return names[key] end
    surface.SetFont("ArkPapierPetit")
    local result=""
    for char in string.gmatch(text,"[%z\1-\127\194-\244][\128-\191]*") do
        if surface.GetTextSize(result..char.."…")>S(116) then result=result.."…" break end
        result=result..char
    end
    names[key]=result return result
end
local pending, lastSend, minute = {}, {}, {}

-- Aucun renvoi automatique d'un achat ou d'un encaissement après un délai.
function H.Action(action, callback)
    local now=SysTime()
    local gap=action=="collect_all" and 3.2 or 2.2
    local limit=action=="collect_all" and 5 or 10
    if action=="preview" then gap=(H.Config.PREVIEW_DURATION or 20)+0.5 limit=6 end
    local recent={}
    for _,t in ipairs(minute[action] or {}) do if now-t<61 then recent[#recent+1]=t end end
    minute[action]=recent
    if pending[action] or now-(lastSend[action] or -100)<gap or #recent>=limit then
        H.Notice="Patiente un instant avant cette action." return false
    end
    lastSend[action]=now recent[#recent+1]=now pending[action]=now
    callback()
    return true
end
function H.Notifier(ok,message,action)
    pending[action]=nil
    H.Notice=message
    if ok and action~="favorite" and action~="alert" then selected=nil end
    if H.RefreshCurrentView then H.RefreshCurrentView() end
end

function H.PeutVendre(id)
    local c=cfg(id)
    if not c or c.scroll or c.no_hdv or c.no_sell then return false end
    -- L'objet verrouille, ou l'exemplaire lie a ce personnage (achat boutique).
    if ArkInventoryUtils and ArkInventoryUtils.EstLieLocal and ArkInventoryUtils.EstLieLocal(id, 1) then return false end
    return true
end

function H.ShowSellPopup(slot,id)
    local c=cfg(id)
    local cid=LocalPlayer():GetNWInt("CharacterId",0)
    local function current()
        if not sameCharacter(cid) or not H.PeutVendre(id) then return end
        local inv=ArkInventory and ArkInventory.ClientData
        local pile=inv and inv.bag and inv.bag[slot]
        if pile and pile.item==id then return pile end
    end
    local pile=current() if not pile then return end
    local root,b=UI().Frame("Mettre en vente",590,450)
    H.SellPopup=root
    local s=UI().S
    UI().Label(b,c.name or id,s(28),s(65),b:GetWide()-s(56),s(52))
    UI().Label(b,"Quantité",s(28),s(125),s(190),s(30))
    UI().Label(b,"Prix total du lot",s(265),s(125),s(265),s(30))
    local qty=UI().Input(b,1,s(28),s(160),s(190),s(42)) qty:SetNumeric(true)
    local total=UI().Input(b,math.max(H.Config.MIN_PRICE,tonumber(c.price) or 0),s(265),s(160),s(265),s(42)) total:SetNumeric(true)
    local information=UI().Label(b,"",s(28),s(222),b:GetWide()-s(56),s(110))
    local errorText
    information.Think=function(self)
        local p=tonumber(total:GetValue()) or 0
        local tax=math.floor(math.max(0,math.min(p,H.Config.MAX_PRICE))*H.Config.TAX_RATE)
        local available=current()
        self:SetText(errorText or ("Disponible : "..(available and available.qty or 0).."\nTaxe à la mise en vente : "..price(tax).."\nAprès la vente : "..price(p)..". Taxe non remboursable."))
    end
    UI().Button(b,"Annuler",s(28),b:GetTall()-s(74),s(220),s(42),function() root:Remove() end)
    UI().Button(b,"Mettre en vente",s(265),b:GetTall()-s(74),s(265),s(42),function()
        local currentPile=current()
        local n,p=tonumber(qty:GetValue()),tonumber(total:GetValue())
        if not currentPile then errorText="L'objet a changé de case ou de personnage." return end
        if not n or n~=math.floor(n) or n<1 or n>math.min(9999,currentPile.qty or 1) then errorText="Vérifie la quantité disponible." return end
        if not p or p~=math.floor(p) or p<H.Config.MIN_PRICE or p>H.Config.MAX_PRICE then errorText="Le prix doit être compris entre "..price(H.Config.MIN_PRICE).." et "..price(H.Config.MAX_PRICE).."." return end
        if math.floor(p*H.Config.TAX_RATE)>LocalPlayer():GetNWInt("CharacterMoney",0) then errorText="Tu n'as pas assez de ryos pour la taxe." return end
        if H.Action("list",function() H.SendListItem(slot,p,n,id) end) then root:Remove() end
    end)
end
function H.ShowConfirmPopup(message,callback)
    local cid=LocalPlayer():GetNWInt("CharacterId",0)
    H.ConfirmPopup=UI().Confirm{title="Hôtel des ventes",text=message,onConfirm=function()
        if sameCharacter(cid) then callback() end
    end}
end

local function request()
    H.Notice=nil selected=nil offset=0
    if IsValid(detail) then detail:Clear() end
    H.Attente=view~="vendre" and {view=view,at=SysTime()} or nil
    if view=="marche" then H._gen=(H._gen or 0)+1 H.RequestListings(1)
    elseif view=="mes_ventes" then H.RequestMyListings()
    elseif view=="historique" then H.RequestHistory() end
end
function H.Recu(kind)
    if H.Attente and H.Attente.view==kind then H.Attente=nil end
end
local function itemIcon(c,id,x,y,w,h)
    if ARK_INV and ARK_INV.DessinerVignette then
        ARK_INV.DessinerVignette(c,id,x,y,w,h,color_white)
    else draw.SimpleText("…","ArkPapierTitre",x+w/2,y+h/2,color_white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER) end
end
local function cardState(l)
    if l.cancelled then return "Récupérée" end
    if l.is_sold then return l.collected and "Payée" or "Ryos à récupérer" end
    if l.expired then return "Expirée · à récupérer" end
    return "En vente"
end
local function setDetail(l)
    selected=l
    if not IsValid(detail) then return end
    detail:Clear()
    if not l then return end
    local c=cfg(l.item_id) or {}
    local ink=UI().Encre
    local title=UI().Label(detail,c.name or l.item_id,S(30),S(298),S(345),S(72))
    title:SetFont("ArkPapierTitre")
    local info=price(l.price) .. "  ·  x" .. (l.amount or 1)
    if view=="vendre" then info="x"..l.amount.." dans le sac"
    elseif view=="mes_ventes" then info=info.."\n"..cardState(l)
    elseif view=="historique" then info=info.."\n"..(l.type=="achat" and "Acheté" or "Vendu").." le "..H.FormatDate(l.sold_timestamp or 0) end
    UI().Label(detail,info,S(30),S(378),S(345),S(65))
    local scroll=vgui.Create("DScrollPanel",detail)
    scroll:SetPos(S(30),S(450)) scroll:SetSize(S(345),S(135))
    local desc=UI().Label(scroll,c.description or "",0,0,S(324),S(120))
    desc:SetAutoStretchVertical(true)
    local rarity=c.rarity or "commun"
    local rc=H.RarityColors[rarity] or ink
    local rarityLabel=UI().Label(detail,rarity,S(30),S(348),S(345),S(28)) rarityLabel:SetTextColor(rc)
    local function button(label,y,fn) return UI().Button(detail,label,S(30),S(y),S(345),S(43),fn) end
    if view=="marche" then
        local own=l.char_id~=0 and l.char_id==LocalPlayer():GetNWInt("CharacterId",0)
        if not own then button("Acheter le lot",610,function()
            H.ShowConfirmPopup("Acheter "..(c.name or l.item_id).." x"..l.amount.." pour "..price(l.price).." ?",function()
                H.Action("buy",function() H.SendBuyItem(l.id) end)
            end)
        end) end
        button("Options de l'annonce",663,function()
            local menu=UI().Menu()
            if c.equipable=="vetement" and c.model and H.Config.PREVIEW_ENABLED then
                menu:AddOption("Essayer la tenue",function() H.Action("preview",function() H.SendPreviewItem(l.item_id) H.Close() end) end)
            end
            menu:AddOption(H.ClientData.Favorites[l.item_id]~=nil and "Retirer des favoris" or "Ajouter aux favoris",function()
                H.Action("favorite",function() H.SendToggleFavorite(l.item_id) end)
            end)
            if H.ClientData.Favorites[l.item_id]~=nil then
                menu:AddOption("Définir une alerte de prix",function()
                    UI().Prompt{title="Alerte de prix",text="Prévenir quand un lot est proposé sous ce prix (ryos).",numeric=true,onConfirm=function(value)
                        local n=tonumber(value)
                        if n and n>=1 and n<=H.Config.MAX_PRICE then H.Action("alert",function() H.SendSetAlert(l.item_id,math.floor(n)) end) end
                    end}
                end)
            end
            menu:Open()
        end)
    elseif view=="vendre" then
        button("Mettre en vente",610,function() H.ShowSellPopup(l.slot,l.item_id) end)
    elseif view=="mes_ventes" then
        if l.is_sold and not l.collected and not l.cancelled then
            button("Récupérer les ryos",610,function() H.Action("collect",function() H.SendCollectMoney(l.id) end) end)
        elseif not l.is_sold and not l.cancelled then
            button(l.expired and "Récupérer l'objet" or "Retirer la vente",610,function()
                H.ShowConfirmPopup("Récupérer ce lot ? La taxe de mise en vente reste acquise à l'hôtel.",function()
                    H.Action("cancel",function() H.SendCancelListing(l.id) end)
                end)
            end)
        end
    end
end

function H.RefreshCurrentView()
    if not IsValid(frame) then return end
    if view=="marche" then rows=H.ClientData.Listings or {}
    elseif view=="mes_ventes" then rows=H.ClientData.MyListings or {}
    elseif view=="historique" then rows=H.ClientData.History or {}
    else
        rows={}
        local bag=ArkInventory and ArkInventory.ClientData and ArkInventory.ClientData.bag or {}
        local slots={} for slot in pairs(bag) do slots[#slots+1]=slot end table.sort(slots)
        for _,slot in ipairs(slots) do
            local pile=bag[slot]
            if pile and H.PeutVendre(pile.item) then rows[#rows+1]={slot=slot,item_id=pile.item,amount=pile.qty or 1,price=0} end
        end
    end
    if selected then
        local found
        for _,l in ipairs(rows) do if l.id and l.id==selected.id or l.slot and l.slot==selected.slot and l.item_id==selected.item_id then found=l break end end
        setDetail(found)
    else setDetail(nil) end
end
H.RemplacerCartes=function() H.RefreshCurrentView() return IsValid(frame) end
H.AjouterCartes=H.RefreshCurrentView

function H.Close()
    if IsValid(frame) then frame:Remove() end
end
function H.Open()
    if IsValid(frame) then return end
    if not UI() then return end
    if ARK_MENU and ARK_MENU.Locked and IsValid(ARK_MENU.Current) then return end
    if ARK_INV and ARK_INV.Fermer then ARK_INV.Fermer() end
    if ArkInventory and IsValid(ArkInventory.frame) then ArkInventory.CloseMenu() end
    scale=math.min(ScrW()/1920,ScrH()/1080)
    frame=vgui.Create("EditablePanel") H.Frame=frame
    frame:SetSize(ScrW(),ScrH()) frame:MakePopup()
    frame.NoOpenFade=true frame.NoCloseFade=true
    if ARK_MENU then ARK_MENU:Set(frame) end
    frame.Paint=function(_,w,h) surface.SetDrawColor(0,0,0) surface.DrawRect(0,0,w,h) end
    stage=vgui.Create("EditablePanel",frame) stage:SetSize(S(1920),S(1080)) stage:Center()
    stage.Paint=function(_,w,h)
        image("bg",0,0,w,h)
        draw.SimpleText(price(LocalPlayer():GetNWInt("CharacterMoney",0)),"ArkPapierTitre",S(1260),S(105),_CP[1],TEXT_ALIGN_RIGHT)
        local status=H.Notice or (#rows.." objets affichés")
        if H.Attente then status=SysTime()-H.Attente.at>8 and "Pas de réponse du marché. Utilise Actualiser." or "Chargement du marché…" end
        draw.SimpleText(status,"ArkPapierPetit",S(100),S(993),color_white)
    end
    local cid=LocalPlayer():GetNWInt("CharacterId",0)
    frame.OnRemove=function()
        if IsValid(UI().Active) then UI().Active:Remove() end
        H.Frame=nil frame=nil stage=nil grid=nil detail=nil selected=nil
        timer.Remove("ArkHDV_Recherche")
        if ARK_MENU and ARK_MENU.Current and not IsValid(ARK_MENU.Current) then ARK_MENU.Current=nil end
    end
    frame.OnKeyCodePressed=function(_,code) if code==KEY_ESCAPE then H.Close() end end
    local opened=FrameNumber()
    frame.Think=function()
        if not sameCharacter(cid) then H.Close() return end
        if FrameNumber()<=opened+1 then return end
        if ARK_INV and ARK_INV.ChargerVignette then ARK_INV.ChargerVignette() end
        for action,t in pairs(pending) do
            if SysTime()-t>12 then pending[action]=nil H.Notice="Réponse en attente. Actualise les ventes avant de réessayer." end
        end
    end
    UI().Button(stage,"×",S(1790),S(55),S(44),S(40),H.Close)
    UI().Button(stage,"Inventaire",S(1510),S(65),S(225),S(40),function() H.Close() if ARK_INV then ARK_INV.Ouvrir() end end)
    local tabs={{"marche","Marché"},{"mes_ventes","Mes ventes"},{"vendre","Vendre"},{"historique","Historique"}}
    for i,t in ipairs(tabs) do
        local b=UI().Button(stage,t[2],S(420+(i-1)*202),S(60),S(188),S(43),function()
            view=t[1] request() H.RefreshCurrentView()
        end)
        local paint=b.Paint
        b.Paint=function(self,w,h) paint(self,w,h) if view==t[1] then surface.SetDrawColor(237,191,85) surface.DrawRect(0,h-3,w,3) end end
    end
    local search=UI().Input(stage,H.SearchText or "",S(700),S(178),S(414),S(42))
    search:SetPlaceholderText("Rechercher sur le marché")
    search.Think=function(self) self:SetVisible(view=="marche") end
    search.OnValueChange=function(_,text)
        H.SearchText=string.sub(text,1,64)
        timer.Create("ArkHDV_Recherche",0.65,1,function() if IsValid(frame) and view=="marche" then request() end end)
    end
    local category=UI().Button(stage,function()
        for _,c in ipairs(H.Categories) do if c.id==(H.SelectedCategory or "all") then return c.label end end
        return "Catégorie"
    end,S(100),S(178),S(245),S(42),function()
        local m=UI().Menu()
        for _,c in ipairs(H.Categories) do m:AddOption(c.label,function() view="marche" H.SelectedCategory=c.id request() end) end
        m:Open()
    end)
    category.Think=search.Think
    local rarityButton=UI().Button(stage,"Rareté",S(362),S(178),S(140),S(42),function()
        local m=UI().Menu()
        for _,r in ipairs({"Toutes","commun","rare","epique","legendaire"}) do
            m:AddOption(r,function() H.Filtres.raretes=r=="Toutes" and {} or {[r]=true} view="marche" request() end)
        end
        m:Open()
    end)
    rarityButton.Think=search.Think
    local sorting=UI().Button(stage,"Trier",S(520),S(178),S(158),S(42),function()
        local m=UI().Menu()
        for _,mode in ipairs(H.SortModes) do m:AddOption(mode.label,function() H.SelectedSort=mode.id view="marche" request() end) end
        m:Open()
    end)
    sorting.Think=search.Think
    UI().Button(stage,"Actualiser",S(1134),S(178),S(276),S(42),function() request() H.RefreshCurrentView() end)
    grid=vgui.Create("DPanel",stage) grid:SetPos(S(98),S(249)) grid:SetSize(S(1310),S(715))
    local pitchX,pitchY=S(263),S(185)
    grid.Paint=function(_,w,h)
        local count=math.max(20,math.ceil((#rows+5)/5)*5)
        offset=math.Clamp(offset,0,math.max(0,math.ceil(count/5)*pitchY-h))
        local first=math.floor(offset/pitchY)
        for row=first,math.min(math.ceil(count/5)-1,first+math.ceil(h/pitchY)) do
            for col=0,4 do
                local index=row*5+col+1
                local l=rows[index] local c=l and cfg(l.item_id)
                local x,y=col*pitchX,row*pitchY-offset
                local rarity=c and c.rarity or "commun"
                local names={commun="commun",rare="rare",epique="epique",legendaire="leg"}
                image(l and ("slot_"..(names[rarity] or "commun")) or "slot",x,y,S(256),S(160))
                if l then
                    surface.SetDrawColor(0,0,0,100) surface.DrawRect(x+S(12),y+S(12),S(232),S(136))
                    itemIcon(c,l.item_id,x+S(16),y+S(14),S(110),S(108))
                    local name=c and c.name or l.item_id
                    draw.SimpleText(shortName(name),"ArkPapierPetit",x+S(131),y+S(22),color_white)
                    draw.SimpleText("x"..l.amount,"ArkPapierPetit",x+S(131),y+S(55),color_white)
                    if H.ClientData.Favorites[l.item_id]~=nil then draw.SimpleText("★","ArkPapierPetit",x+S(220),y+S(85),_CP[2]) end
                    surface.SetDrawColor(19,16,11,225) surface.DrawRect(x+S(12),y+S(123),S(232),S(28))
                    draw.SimpleText(view=="vendre" and "Mettre en vente" or price(l.price),"ArkPapierTitre",x+S(128),y+S(124),_CP[2],TEXT_ALIGN_CENTER)
                    if selected==l then surface.SetDrawColor(246,206,114) surface.DrawOutlinedRect(x+2,y+2,S(252),S(156),2) end
                end
            end
        end
    end
    grid.OnMousePressed=function(_,code)
        if code~=MOUSE_LEFT and code~=MOUSE_RIGHT then return end
        local x,y=grid:CursorPos()
        if x%pitchX>S(256) or (y+offset)%pitchY>S(160) then return end
        local index=math.floor((y+offset)/pitchY)*5+math.floor(x/pitchX)+1
        setDetail(rows[index])
    end
    grid.OnMouseWheeled=function(_,delta)
        offset=math.max(0,offset-delta*S(86))
        if view=="marche" and not H.ClientData.Epuise and offset+grid:GetTall()>=math.ceil(#rows/5)*pitchY-S(185) then
            H.RequestListings((H.ClientData.CurrentPage or 1)+1)
        end
        return true
    end
    local scrollbar=vgui.Create("DPanel",stage)
    scrollbar:SetPos(S(1420),S(249)) scrollbar:SetSize(S(12),S(715))
    local function maxOffset() return math.max(0,math.ceil(math.max(20,#rows+5)/5)*pitchY-S(715)) end
    scrollbar.Paint=function(_,w,h)
        image("sb_back",0,0,w,h)
        local total=h+maxOffset()
        local thumb=math.max(S(32),h*h/total)
        image("sb_top",0,(h-thumb)*offset/math.max(1,maxOffset()),w,thumb)
    end
    scrollbar.OnMousePressed=function(self,code) if code==MOUSE_LEFT then self.dragging=true self:MouseCapture(true) end end
    scrollbar.OnMouseReleased=function(self) self.dragging=false self:MouseCapture(false) end
    scrollbar.Think=function(self)
        if not self.dragging then return end
        local _,y=self:CursorPos()
        offset=math.Clamp(y/self:GetTall(),0,1)*maxOffset()
        if view=="marche" and #rows>0 and not H.ClientData.Epuise and offset>=maxOffset()-S(185) then
            H.RequestListings((H.ClientData.CurrentPage or 1)+1)
        end
    end
    detail=vgui.Create("DPanel",stage) detail:SetPos(S(1458),S(222)) detail:SetSize(S(406),S(748))
    detail.Paint=function(_,w,h)
        image("cadre",0,0,w,h)
        if selected then
            image("cercle",S(73),S(24),S(260),S(260))
            itemIcon(cfg(selected.item_id),selected.item_id,S(96),S(52),S(216),S(216))
        else draw.SimpleText("Choisis un objet","ArkPapierTitre",w/2,S(345),UI().Encre,TEXT_ALIGN_CENTER) end
    end
    local previous=UI().Button(stage,"Page précédente",S(520),S(1020),S(240),S(36),function()
        if view=="historique" then H.ClientData.HistoryPage=math.max(1,H.ClientData.HistoryPage-1) H.RequestHistory() end
    end)
    local nextPage=UI().Button(stage,"Page suivante",S(785),S(1020),S(240),S(36),function()
        if view=="historique" and H.ClientData.HistoryPage*H.Config.HISTORY_PER_PAGE<H.ClientData.HistoryTotal then H.ClientData.HistoryPage=H.ClientData.HistoryPage+1 H.RequestHistory() end
    end)
    previous.Think=function(self) self:SetVisible(view=="historique") end
    nextPage.Think=previous.Think
    previous:SetVisible(view=="historique") nextPage:SetVisible(view=="historique")
    local collect=UI().Button(stage,"Tout encaisser",S(1080),S(1020),S(330),S(36),function()
        H.Action("collect_all",H.SendCollectAll)
    end)
    collect.Think=function(self) self:SetVisible(view=="mes_ventes") end
    collect:SetVisible(view=="mes_ventes")
    H.RefreshCurrentView()
    timer.Simple(0,function() if IsValid(frame) then request() H.RequestFavorites() end end)
end
function H.Toggle()
    if UI() and IsValid(UI().Active) then return end
    if IsValid(frame) then H.Close() else H.Open() end
end
-- Les changements d'onglet ne doivent pas consommer le quota des messages.
for name,gap in pairs({RequestMyListings=3.2,RequestHistory=3.2,RequestFavorites=3.2,RequestStats=2.2}) do
    local original=H[name]
    local nextAt=0
    H[name]=function(...)
        local args={...}
        local timerName="ArkHDV_Lecture_"..name
        local function send()
            nextAt=SysTime()+gap
            original(unpack(args))
        end
        if SysTime()<nextAt then timer.Create(timerName,nextAt-SysTime(),1,send)
        else timer.Remove(timerName) send() end
    end
end
concommand.Add("ark_hdv",H.Toggle)
hook.Add("ARK_EscapeCapture","ArkHDVEchap",function()
    if IsValid(frame) then
        if UI() and IsValid(UI().Active) then UI().Active:Remove() else H.Close() end
        return true
    end
end)
hook.Add("OnScreenSizeChanged","ArkHDVEchelle",function() if IsValid(frame) then H.Close() H.Open() end end)

