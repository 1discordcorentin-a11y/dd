-- oink.industries
-- lua source: @aphone/apps/bank/cl_main.lua

local APP = {Order=13, name="Banque", icon="akulla/aphone/app_bank.png"}
local current
local blue, muted, gold = Color(93,173,226),Color(184,189,196),Color(240,185,11)
local cash,purple,ink=Color(133,187,101),Color(179,157,219),Color(17,17,17)
local icons = {back=Material("craphead_scripts/ch_atm/gui/arrowbtn.png","smooth")}
local fontCache={}
local function font(size)
size=math.max(11,math.floor(size+.5))
if not fontCache[size] then
local name="AphoneCH"..size
surface.CreateFont(name,{font="Roboto Condensed",size=size,weight=700,extended=true})
fontCache[size]=name
end
return fontCache[size]
end
local function number(n)
return (string.format("%.7f",n):gsub("0+$",""):gsub("%.$",""):gsub("%.",","))
end
local function owned(asset)
local wallet=LocalPlayer().CH_CryptoCurrencies_Wallet
return wallet and wallet[asset.Currency] and wallet[asset.Currency].Amount or 0
end
local function money(n) return CH_ATM.FormatMoney(math.floor(n)) end
local function balance() return CH_ATM.GetMoneyBankAccount(LocalPlayer()) or 0 end
local function icon(key,x,y,d)
local mat=type(key)=="string" and (icons[key] or CH_ATM.IconTheme.Icons[CH_ATM.GetIconTheme()][key]) or key
if not mat or mat:IsError() then return end
surface.SetDrawColor(color_white)
surface.SetMaterial(mat)
surface.DrawTexturedRect(x,y,d,d)
end
function APP:ShowCondition()
return CH_ATM ~= nil and CH_CryptoCurrencies ~= nil
end
net.Receive("aphone_bank_result",function()
local ok,message=net.ReadBool(),net.ReadString()
aphone.AddNotif(ok and "good" or "alert",message,4)
if current and IsValid(current.root) and current.pending then
current.pending=nil
if ok then current.home() end
end
end)
function APP:OnClose() current=nil end

function APP:Open(main,w,h)
if w>h and aphone.Horizontal then
timer.Simple(0,function() if IsValid(main) and aphone.Running_App==APP then aphone.RequestAnim(1) end end)
return
end
local atm,cc,ply=CH_ATM,CH_CryptoCurrencies,LocalPlayer()
local c=atm.Colors
local state={root=main}
current=state
main.Paint=function(_,x,y) draw.RoundedBox(0,0,0,x,y,c.LightGray) end
main:Phone_DrawTop(w,h)
local scale=math.min(w/400,h/855)
local function px(n) return math.floor(n*scale+.5) end
local top=math.max(px(45),math.ceil(aphone.GUI.ScaledSize(42)))
local bottom=math.max(px(38),math.ceil(aphone.GUI.ScaledSize(30)))
local function text(s,size,x,y,tint,align,limit)
s=tostring(s)
local f=font(size*scale)
if limit then
surface.SetFont(f)
while surface.GetTextSize(s)>limit and size>13 do
size=size-1
f=font(size*scale)
surface.SetFont(f)
end
if surface.GetTextSize(s)>limit then
local len=utf8.len(s) or 0
while len>0 and surface.GetTextSize(s.."…")>limit do
len=len-1
s=len==0 and "" or utf8.sub(s,1,len)
end
s=s.."…"
end
end
draw.SimpleText(s,f,x,y,tint or color_white,align or 1,1)
end
local function block(parent,x,y,bw,bh,paint,click)
local p=vgui.Create(click and "DButton" or "DPanel",parent)
p:aphone_RemoveCursor()
p:SetPos(x,y)
p:SetSize(bw,bh)
if click then
p:SetText("")
p.DoClick=function()
if current~=state or state.pending then return end
surface.PlaySound("UI/buttonclick.wav")
click()
end
else p:SetMouseInputEnabled(false) end
p.Paint=paint
return p
end
local body
local home,bank,crypto,settings,history,transfer,people,market,form,upgrade
local function page(title,previous,portal)
if IsValid(body) then body:Remove() end
state.input=nil
body=vgui.Create("DPanel",main)
body:aphone_RemoveCursor()
body:SetPos(0,top)
body:SetSize(w,h-top-bottom)
local H=body:GetTall()
body.Paint=function(_,bw,bh)
draw.RoundedBox(0,0,0,bw,px(62),c.DarkGray)
text(title,27,bw/2,px(31),color_white,1,bw-px(96))
if state.pending then text("Opération en cours…",19,bw/2,bh-px(22),blue) end
end
if previous and not portal then
block(body,0,0,px(52),px(62),function(p,bw,bh)
icon("back",px(16),(bh-px(23))/2,px(23))
end,previous)
end
if previous and portal then
block(body,0,H-px(60),px(60),px(60),function() icon("back",px(16),px(18),px(26)) end,previous)
end
if title~="Réglages" then
block(body,w-px(54),portal and H-px(60) or 0,px(54),px(62),function(p,bw,bh)
icon("mat_settings",px(11),(bh-px(29))/2,px(29))
end,function() settings(previous or home) end)
end
end
local function pill(s,x,y,tint)
local f=font(px(18))
surface.SetFont(f)
local bw=surface.GetTextSize(s)+px(17)
draw.RoundedBox(px(5),x,y-px(13),bw,px(26),tint)
draw.SimpleText(s,f,x+bw/2,y,ink,1,1)
return bw
end
local function arrow(x,y)
draw.NoTexture()
surface.SetDrawColor(color_white)
surface.DrawRect(x,y-px(1),px(13),px(2))
surface.DrawPoly({{x=x+px(11),y=y-px(6)},{x=x+px(19),y=y},{x=x+px(11),y=y+px(6)}})
end
local function header(extra)
block(body,0,px(62),w,px(extra and 135 or 96),function(_,bw,bh)
draw.RoundedBox(0,0,0,bw,bh,c.DarkGray)
local function item(y,label,value,tint)
pill(label,px(22),px(y),tint)
text(value,24,bw-px(22),px(y),tint,2,bw-px(130))
end
item(19,"Liquide",money(atm.GetMoney(ply) or 0),cash)
item(59,"Banque",money(balance()),blue)
if extra then item(99,"Crypto",extra(),gold) end
end)
end
local function menu(y,key,label,click,tag)
block(body,px(17),px(y),w-px(34),px(105),function(p,bw,bh)
local hover=tag and Color(42,42,42) or c.GMSBlue
draw.RoundedBox(px(8),0,0,bw,bh,p:IsHovered() and hover or c.DarkGray)
icon(key,px(18),bh/2-px(28),px(56))
text(label,tag and 28 or 26,px(91),tag and bh*.33 or bh*.5,color_white,0,bw-px(104))
if tag then
draw.RoundedBox(px(4),0,0,px(7),bh,purple)
if tag=="don" then
local x=px(91)+pill("Banque",px(91),bh*.72,blue)+px(6)
arrow(x,bh*.72)
pill("Faction",x+px(25),bh*.72,purple)
else pill("vers un joueur",px(91),bh*.72,purple) end
end
end,click)
end
local function row(y,key,label,detail,click,stripe,height)
return block(body,px(19),px(y),w-px(38),px(height or 91),function(p,bw,bh)
draw.RoundedBox(px(8),0,0,bw,bh,p:IsHovered() and c.GMSBlue or c.DarkGray)
if stripe then draw.RoundedBox(px(3),0,0,px(6),bh,stripe) end
local x=key and px(84) or px(19)
if key then icon(key,px(19),(bh-px(48))/2,px(48)) end
text(label,25,x,detail and bh*.36 or bh/2,nil,0,bw-x-px(12))
if detail then text(isfunction(detail) and detail() or detail,19,x,bh*.7,p:IsHovered() and color_white or muted,0,bw-x-px(12)) end
end,click)
end
local function heading(label,value,tint)
block(body,0,px(84),w,px(122),function(_,bw,bh)
text(label,21,bw/2,bh*.21,muted)
text(value(),37,bw/2,bh*.63,tint,1,bw-px(26))
end)
end
local function action(y,label,fn,col,x,width)
block(body,x or px(19),px(y),width or w-px(38),px(62),function(p,bw,bh)
draw.RoundedBox(px(7),0,0,bw,bh,p:IsHovered() and c.GMSBlue or col or c.DarkGray)
text(isfunction(label) and label() or label,22,bw/2,bh/2,col==purple and ink or nil,1,bw-px(10))
end,fn)
end
local function send(act,n,target,qty,price)
if state.pending then return end
net.Start("aphone_bank")
net.WriteUInt(act,4)
net.WriteUInt(n,32)
if act==3 then net.WriteEntity(target)
elseif act==7 then net.WriteUInt(target,32)
elseif act==8 or act==9 then net.WriteDouble(qty) net.WriteDouble(price) end
net.SendToServer()
if act==5 then return end
local ticket={}
state.pending=ticket
timer.Simple(12,function()
if current==state and IsValid(main) and state.pending==ticket then
state.pending=nil
aphone.AddNotif("alert","Vérifiez votre solde avant de recommencer.",5)
home()
end
end)
end
home=function()
page("Bienvenue, "..ply:Nick(),nil,true)
local function tile(y,key,label,callback)
block(body,px(41),px(y),w-px(82),px(274),function(p,bw,bh)
local d=px(p:IsHovered() and 190 or 177)
icon(key,(bw-d)/2,(bh-px(66)-d)/2,d)
draw.RoundedBox(px(8),0,bh-px(60),bw,px(60),p:IsHovered() and c.GMSBlue or c.DarkGray)
text(label,27,bw/2,bh-px(30))
end,callback)
end
tile(84,"mat_bank","Compte bancaire",bank)
tile(395,"mat_crypto_bank","Crypto-monnaies",crypto)
end
state.home=home
bank=function()
page("Compte n° "..(ply.CH_ATM_AccountNumber or "—"),home,true)
header()
menu(210,"mat_send_money","Virement",transfer,"transfer")
menu(361,"mat_bank","Don à la faction",function() form(4,bank) end,"don")
menu(512,"mat_bank_history","Historique",function() history(1) end)
end
local function worth()
local value=0
for _,asset in ipairs(cc.CryptosCL or {}) do value=value+owned(asset)*asset.Price end
return money(value)
end
crypto=function()
page("Compte n° "..(ply.CH_ATM_AccountNumber or "—"),home,true)
header(worth)
menu(236,"mat_cryptos","Rechercher Crypto-monnaies",function() market(8,1) end)
menu(384,"mat_portfolio","Portefeuille",function() market(9,1) end)
menu(532,"mat_send_crypto","Envoyer Crypto",function() market(10,1) end)
end
settings=function(prev)
page("Réglages",prev)
for i,name in ipairs({"Blanc","Dégradé","Couleur"}) do
row(95+(i-1)*100,atm.IconTheme.Icons[i].mat_bank,name,atm.GetIconTheme()==i and "Thème actif" or "Icônes de l’ATM",function()
RunConsoleCommand("ch_atm_theme_setting",tostring(i))
timer.Simple(.1,function() if current==state and IsValid(main) then settings(prev) end end)
end)
end
action(423,"Curseur classique",function() RunConsoleCommand("ch_atm_cursor_setting","1") end)
action(506,"Curseur main",function() RunConsoleCommand("ch_atm_cursor_setting","2") end)
row(607,"mat_upgrade_account","Mon compte","Niveau et plafond",upgrade)
end
upgrade=function()
page("Mon compte",bank)
local level=ply.CH_ATM_BankAccountLevel or 1
local nextLevel=atm.Config.AccountLevels[level+1]
heading("Compte n° "..(ply.CH_ATM_AccountNumber or "—"),function() return "Niveau "..level end,blue)
row(235,"mat_bank","Plafond",money(atm.GetAccountMaxMoney(ply)))
row(352,"mat_history","Intérêts",tostring(ply.CH_ATM_InterestRate or atm.Config.AccountLevels[level].InterestRate or 0).." %")
if nextLevel then
row(470,"mat_upgrade_account","Niveau "..(level+1),"Plafond "..money(nextLevel.MaxMoney))
action(603,"Améliorer pour "..money(nextLevel.UpgradePrice),function() send(6,level) end,c.GMSBlue)
end
end
local function list(items,index,refresh,render,empty,offset)
local count=math.max(1,math.ceil(#items/5))
index=math.min(count,index)
if #items==0 then
action(274,empty,function() refresh(1) end)
end
for k=1,5 do
local item=items[5*(index-1)+k]
if item then render(item,(offset or 87)+(k-1)*(offset and 89 or 106)) end
end
if index>1 then action(635,"Précédent",function() refresh(index-1) end,nil,px(18),px(165)) end
if index<count then action(635,"Suivant",function() refresh(index+1) end,nil,w-px(183),px(165)) end
end
history=function(i)
page("Historique",bank)
header()
list(ply.CH_ATM_Transactions or {},i,history,function(t,y)
local incoming=t.Action=="crypto_in" or (atm.ParadoxIncoming or {})[t.Action]
local label=({crypto_in="Vente crypto",crypto_out="Achat crypto"})[t.Action] or (atm.ParadoxActionLabels or {})[t.Action] or t.Action
block(body,px(16),px(y),w-px(32),px(80),function(_,bw,bh)
draw.RoundedBox(px(8),0,0,bw,bh,c.DarkGray)
local transferTag=t.Action:find("transfer") or t.Action=="faction"
local tint=transferTag and purple or t.Action=="withdraw" and cash or blue
local tag=transferTag and (t.Action=="faction" and "Faction" or "Virement") or "Banque"
if t.Action=="deposit" or t.Action=="withdraw" then
local dep=t.Action=="deposit"
local x=px(16)+pill(dep and "Liquide" or "Banque",px(16),px(24),dep and cash or blue)+px(4)
arrow(x,px(24))
pill(dep and "Banque" or "Liquide",x+px(23),px(24),dep and blue or cash)
else pill(tag,px(16),px(24),tint) end
text((incoming and "+ " or "− ")..money(t.Amount),21,bw-px(13),px(24),tint,2,bw-px(199))
text(label.." · "..t.TimeStamp,18,px(16),px(58),muted,0,bw-px(32))
end)
end,"Aucune opération",179)
end
transfer=function()
page("Virement",bank)
heading("Solde disponible",function() return money(balance()) end,blue)
row(253,"mat_transfer_online","Joueur en ligne","Même faction",function() people(3,nil,1,transfer) end)
row(382,"mat_transfer_offline","Numéro de compte","Même hors ligne",function() form(0,transfer) end)
end
people=function(mode,index,i,prev)
page("Bénéficiaire",prev)
local targets={}
for _,p in ipairs(player.GetAll()) do
if atm.ParadoxCanReceive(p) then targets[#targets+1]=p end
end
local function refresh(n) people(mode,index,n,prev) end
list(targets,i,refresh,function(p,y)
local name=atm.ParadoxName(p)
row(y,"mat_transfer_online",name,nil,function() form(mode,function() refresh(i) end,p,index,name) end)
end,"Aucun bénéficiaire en ligne")
end
market=function(mode,i)
page(({[8]="Cours des cryptos",[9]="Mon portefeuille",[10]="Envoyer"})[mode],crypto)
local indices={}
for j,asset in ipairs(cc.CryptosCL or {}) do
if mode==8 or owned(asset)>0 then indices[#indices+1]=j end
end
local function refresh(n) market(mode,n) end
header(worth)
if #indices==0 then
block(body,0,px(236),w,px(253),function(_,bw,bh)
icon("mat_no_cryptos",bw/2-px(80),px(12),px(160))
text("Aucune crypto dans votre portefeuille",20,bw/2,bh-px(29),muted,1,bw-px(24))
end)
action(524,"Rechercher Crypto-monnaies",function() market(8,1) end)
return
end
for k=1,4 do
local j=indices[(i-1)*4+k]
if j then
local y=220+(k-1)*104
local function prev() refresh(i) end
local function open()
if mode==10 then people(mode,j,1,prev) else form(mode,prev,nil,j) end
end
local x=px(13)
local bw=w-2*x
block(body,x,px(y),bw,px(94),function(p,width,bh)
local a=cc.CryptosCL[j]
if not a then return end
local split=width-px(86)
draw.RoundedBox(px(8),0,0,width,bh,mode~=8 and p:IsHovered() and c.GMSBlue or c.DarkGray)
icon(a.Icon or "mat_cryptos",px(7),bh/2-px(28),px(56))
surface.SetDrawColor(255,255,255,22)
surface.DrawRect(px(69),px(9),1,bh-px(18))
surface.DrawRect(px(77),bh/2,width-px(171),1)
text(a.Name,22,px(79),bh*.25,nil,0,split-px(85)-(mode==8 and (tonumber(a.Change) or 0)~=0 and px(64) or 0))
if mode==8 then
surface.DrawRect(split,px(9),1,bh-px(18))
text(atm.MRP_PriceLabel(a),18,px(79),bh*.72,nil,0,split-px(86))
local change=tonumber(a.Change) or 0
if change~=0 then
text(string.format("%+.2f%%",change),15,split-px(5),bh*.25,change>0 and c.GreenHovered or c.Red,2,px(62))
end
else
text(number(owned(a)).." "..a.Currency,18,px(79),bh*.74,nil,0,split-px(114))
text("Valeur",18,width-px(11),bh*.25,muted,2)
text(money(owned(a)*a.Price),20,width-px(11),bh*.74,gold,2,px(115))
end
end,mode~=8 and open or nil)
if mode==8 then
local function side(dy,label,col,which)
block(body,w-x-px(79),px(y+dy),px(72),px(34),function(p,ww,hh)
draw.RoundedBox(px(6),0,0,ww,hh,p:IsHovered() and (which==8 and c.GreenHovered or c.RedHovered) or col)
text(label,18,ww/2,hh/2)
end,function() form(which,prev,nil,j) end)
end
side(9,"Acheter",c.Green,8)
if owned(cc.CryptosCL[j])>0 then side(51,"Vendre",c.Red,9) end
end
end
end
if i>1 then action(650,"Précédent",function() refresh(i-1) end,nil,px(16),px(162)) end
if i*4<#indices then action(650,"Suivant",function() refresh(i+1) end,nil,w-px(178),px(162)) end
end
local function chart(index)
local range=1
local function selectRange(n)
range=n
local item=atm.MRP_History[index..":"..n]
if item and CurTime()-item.received<600 and #item.values>0 then return end
if util.NetworkStringToID("CH_CryptoCurrencies_Net_PriceHistory")==0 then return end
net.Start("CH_CryptoCurrencies_Net_PriceHistory")
net.WriteUInt(1,7)
net.WriteUInt(index,6)
net.WriteUInt(n,2)
net.SendToServer()
end
selectRange(1)
local graph=block(body,px(19),px(150),w-px(38),px(149),function(panel,bw,bh)
draw.RoundedBox(px(8),0,0,bw,bh,c.DarkGray)
local data=atm.MRP_History[index..":"..range]
local prices=data and data.values
if not prices or #prices<2 then
text(data and "Historique indisponible" or "Chargement…",19,bw/2,bh/2,muted)
return
end
local lo,hi=math.huge,-math.huge
for _,v in ipairs(prices) do lo=math.min(lo,v) hi=math.max(hi,v) end
local tint=prices[#prices]>=prices[1] and c.GreenHovered or c.Red
local delta=(prices[#prices]/math.max(prices[1],1e-12)-1)*100
text("Cours réel",17,px(9),px(16),nil,0)
text(string.format("%+.2f %%",delta),16,px(89),px(16),tint,0,px(85))
local left,right=px(10),bw-px(68)
local function axis(t)
if not t then return "" end
return os.date(range==1 and "%H:%M" or "%d/%m",t)
end
for k=0,2 do
local y=px(36)+(bh-px(61))*k/2
surface.SetDrawColor(255,255,255,18)
surface.DrawRect(left,y,right-left,1)
text(number(math.Round(hi-(hi-lo)*k/2,hi<10 and 4 or hi>1000 and 0 or 2)),14,right+px(5),y,muted,0,bw-right-px(8))
end
local times=data.times or {}
text(axis(times[1]),14,left,bh-px(12),muted,0)
text(axis(times[#prices]),14,right,bh-px(12),muted,2)
local lx,ly
draw.NoTexture()
for i,v in ipairs(prices) do
local x=left+(right-left)*(i-1)/(#prices-1)
local y=px(36)+(bh-px(61))*(hi-v)/math.max(hi-lo,1e-12)
if lx then
surface.SetDrawColor(tint.r,tint.g,tint.b,40)
surface.DrawPoly({{x=lx,y=ly},{x=x,y=y},{x=x,y=bh-px(25)},{x=lx,y=bh-px(25)}})
surface.SetDrawColor(tint)
surface.DrawLine(lx,ly,x,y)
surface.DrawLine(lx,ly+1,x,y+1)
end
lx,ly=x,y
end
draw.RoundedBox(4,lx-3,ly-3,7,7,tint)
local mx,my=panel:CursorPos()
if panel:IsHovered() and mx>=left and mx<=right and my>=px(32) and my<=bh-px(25) then
local i=math.Clamp(math.Round((mx-left)/(right-left)*(#prices-1))+1,1,#prices)
local y=px(36)+(bh-px(61))*(hi-prices[i])/math.max(hi-lo,1e-12)
surface.SetDrawColor(color_white)
surface.DrawLine(mx,px(34),mx,bh-px(25))
draw.RoundedBox(4,mx-4,y-4,8,8,color_white)
draw.RoundedBox(3,left,px(3),bw-px(191),px(28),c.DarkGray)
text(axis(times[i]).."  "..number(prices[i]),16,left,px(16),tint,0,bw-px(195))
end

end)
graph:SetMouseInputEnabled(true)
for k,name in ipairs({"24 h","7 j","30 j"}) do
local width=px(55)
block(body,w-px(26)-(4-k)*width,px(154),width-2,px(26),function(p,bw,bh)
draw.RoundedBox(px(5),0,0,bw,bh,(k==range or p:IsHovered()) and c.GMSBlue or Color(50,50,50))
text(name,16,bw/2,bh/2)
end,function() selectRange(k) end)
end
end
local titles={[0]="Numéro de compte",[3]="Virement",[4]="Don à la faction",[7]="Virement",[8]="Acheter",[9]="Vendre",[10]="Envoyer"}
form=function(mode,prev,target,index,name)
local asset=index and cc.CryptosCL[index]
local trade=mode==8 or mode==9
local decimal=mode==9 or mode==10
local title=titles[mode]
if asset then title=title.." · "..asset.Name end
page(title,prev)
local digits=""
local price=asset and asset.Price
local function amount() return tonumber(digits) or 0 end
local function qty()
if mode==8 then return price>0 and math.floor(amount()/price*1e7)/1e7 or 0 end
return amount()
end
if trade then
block(body,0,px(62),w,px(84),function(_,bw,bh)
icon(asset.Icon or "mat_cryptos",px(22),px(12),px(58))
text("Prix actuel, 1 unité",17,px(96),px(23),muted,0)
text(atm.MRP_PriceLabel(asset),25,px(96),px(53),color_white,0,bw-px(112))
end)
chart(index)
block(body,px(19),px(307),w-px(38),px(74),function(_,bw,bh)
draw.RoundedBox(px(8),0,0,bw,bh,c.DarkGray)
text("Mon portefeuille",17,px(11),px(19),muted,0)
text(number(owned(asset)).." "..asset.Currency,19,bw-px(11),px(19),nil,2,bw-px(142))
pill("Banque",px(11),px(52),blue)
text(money(balance()),22,bw-px(11),px(52),blue,2,bw-px(102))
end)
else
header()
block(body,px(17),px(193),w-px(34),px(118),function(_,bw,bh)
local function card(x,label,val,col)
local cw=(bw-px(37))/2
draw.RoundedBox(px(8),x,0,cw,bh,c.DarkGray)
draw.RoundedBox(px(3),x,0,px(6),bh,col)
text(label,20,x+px(14),bh*.29,col,0,cw-px(19))
text(val,23,x+px(14),bh*.68,nil,0,cw-px(20))
end
card(0,asset and "Crypto" or "Banque",asset and number(owned(asset)).." "..asset.Currency or money(balance()),asset and gold or blue)
arrow(bw/2-px(10),bh/2)
card((bw+px(37))/2,mode==4 and "Faction" or "Destinataire",name or (mode==4 and "Budget" or "Compte n°"),purple)
end)
end
local unit=asset and asset.Currency
local function entry(x,y,bw,label,value,col,bankTag)
text(label,19,x,y+px(15),nil,0,bw-(bankTag and px(78) or 0))
if bankTag then pill("Banque",x+bw-px(74),y+px(15),blue) end
draw.RoundedBox(px(7),x,y+px(34),bw,px(57),color_white)
if col then draw.RoundedBox(px(3),x,y+px(34),px(7),px(57),col) end
text(value,24,x+px(13),y+px(62),ink,0,bw-px(20))
end
block(body,px(19),px(trade and 391 or 363),w-px(38),px(174),function(_,bw,bh)
local show=digits=="" and "0" or digits:gsub("%.",",")
if mode~=0 and not decimal then show=money(amount()) end
local sub=""
if trade then
local buying=mode==8
local half=(bw-px(30))/2
entry(0,0,half,buying and "Payer avec" or "Vous vendez",show..(buying and "" or " "..unit),buying and blue or nil,buying)
entry(bw-half,0,half,buying and "Vous recevez" or "Recevoir sur",buying and number(qty()).." "..unit or money(math.floor(qty()*price)),not buying and blue or nil,not buying)
if cc.Materials and cc.Materials.ArrowExchangeIcon then
icon(cc.Materials.ArrowExchangeIcon,bw/2-px(12),px(50),px(24))
else arrow(bw/2-px(10),px(61)) end
local after=balance()+(buying and -math.ceil(qty()*price) or math.floor(qty()*price))
sub="Après opération  "..money(after).." en banque"
if after<0 then sub="Solde insuffisant" elseif not buying and qty()>owned(asset) then sub="Quantité insuffisante" end
else
entry(0,0,bw,mode==0 and "Compte bénéficiaire" or mode==4 and "Montant du don" or decimal and "Quantité à envoyer" or "Montant du virement",show..(decimal and " "..unit or ""),asset and gold or blue)
sub=mode==0 and "Virement dans votre faction" or asset and "Valeur  "..money(math.floor(price*qty())) or "Après opération  "..money(balance()-amount()).." en banque"
end
text(sub,19,bw/2,px(118),blue,1,bw)
end)
if trade then
for k,share in ipairs({.1,.25,.5,.75,1}) do
local width=(w-px(38))/5
block(body,px(19)+(k-1)*width,px(531),width-2,px(44),function(p,bw,bh)
draw.RoundedBox(px(6),0,0,bw,bh,p:IsHovered() and c.GMSBlue or c.DarkGray)
text(share*100 .." %",18,bw/2,bh/2)
end,function()
digits=mode==8 and tostring(math.floor(math.min(balance(),2147483647)*share)) or number(math.floor(owned(asset)*share*1e7)/1e7):gsub(",",".")
end)
end
end
local function confirm()
if state.pending or current~=state then return end
local n=amount()
local function warn(s) aphone.AddNotif("alert",s,3) end
if n<=0 or (not decimal and n>2147483647) then return warn("Saisie invalide.") end
if mode==0 then return form(7,function() form(0,prev) end,n,nil,"Compte n° "..n) end
if (mode==3 or mode==10) and (not IsValid(target) or not atm.ParadoxCanReceive(target)) then return warn("Bénéficiaire indisponible.") end
if mode==8 or mode==9 then
if price~=cc.CryptosCL[index].Price then
warn("Cours modifié. Vérifiez le nouveau prix.")
return form(mode,prev,target,index,name)
end
if price<=0 or qty()<=0 then return warn("Montant trop faible.") end
return send(mode,index,nil,qty(),price)
end
if mode==10 then
if n>owned(asset) then return warn("Quantité insuffisante.") end
net.Start("CH_CryptoCurrencies_Net_SendCrypto")
net.WriteUInt(index,6)
net.WriteDouble(n)
net.WriteEntity(target)
net.SendToServer()
return crypto()
end
send(mode,n,target)
end
action(610,({[0]="Continuer",[3]="Effectuer le virement",[4]="Donner à la faction",[7]="Effectuer le virement",[8]="Acheter",[9]="Vendre",[10]="Envoyer"})[mode],confirm,mode==8 and c.Green or mode==9 and c.Red or purple)
block(body,0,px(683),w,px(38),function(_,bw,bh)
text("Pavé numérique   ·   Entrée pour valider",18,bw/2,bh/2,muted,1,bw-px(24))
end)
state.input=function(key)
if key=="ENTER" then confirm()
elseif key=="BACK" then digits=digits:sub(1,-2)
elseif key=="CLEAR" then digits=""
elseif key=="." then
if decimal and not digits:find("%.") then digits=(digits=="" and "0" or digits).."." end
elseif #digits<(decimal and 16 or 10) and not digits:find("%.%d%d%d%d%d%d%d$") then
digits=(digits=="0" and "" or digits)..key
end
end
end
local map={[KEY_BACKSPACE]="BACK",[KEY_DELETE]="CLEAR",[KEY_ENTER]="ENTER",[KEY_PAD_ENTER]="ENTER",
[KEY_PERIOD]=".",[KEY_PAD_DECIMAL]=".",[KEY_COMMA]="."}
for i=0,9 do map[KEY_PAD_0+i]=tostring(i) map[KEY_0+i]=tostring(i) end
local held={}


function main:Think()
if current~=state or aphone.Running_App~=APP then return end
local ready=state.input and IsValid(body) and body:IsVisible() and not state.pending and self:IsVisible() and system.HasFocus()
and not gui.IsGameUIVisible() and not gui.IsConsoleVisible() and not ply:IsTyping()
and not (IsValid(vgui.GetKeyboardFocus()) and vgui.GetKeyboardFocus():GetClassName()=="TextEntry") and not IsValid(ply.CH_ATM_IsActivelyUsingATM)
for code,key in pairs(map) do
local down=input.IsKeyDown(code)
if ready and down and held[code]==false then
state.input(key)
ready=false
end
held[code]=down
end
end
home()
send(5,0)
main:aphone_RemoveCursor()
end

aphone.RegisterApp(APP)


