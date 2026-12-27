-- oink.industries
-- lua source: addons/floridarp_weapon_inventory/lua/autorun/floridarp_weapon_inventory.lua
-- Florida RP — Inventaire d'armes V1.1. Original, indépendant de Pocket et des HUD.
-- Les restrictions et les transactions sont validées exclusivement côté serveur.
local PREFIX = "FloridaRP_WeaponInventory_"
local REQUEST, UPDATE = PREFIX .. "Request", PREFIX .. "Update"
local LIMIT = 5
local ITEM = "weapon_floridarp_inventory"

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString(REQUEST)
    util.AddNetworkString(UPDATE)
    -- CONFIGURATION : armes supplémentaires autorisées et exclusions permanentes.
    -- Les armes M9K et les SWEP vendus via CustomShipments de DarkRP sont autorisés.
    -- Si un addon VIP donne une arme en permanence hors du chargement initial,
    -- ajouter sa classe à NeverStore pour éviter de pouvoir la dupliquer.
    local ExtraAllowed = { }
    local NeverStore = {
        [ITEM]=true, -- le menu inventaire ne peut jamais être rangé ni dupliqué.

        ["gmod_tool"]=true, ["weapon_physgun"]=true, ["weapon_physcannon"]=true,
        ["weapon_crowbar"]=true, ["weapon_fists"]=true, ["fists"]=true,
        ["keys"]=true, ["pocket"]=true, ["weapon_pocket"]=true,
        ["weapon_keypadchecker"]=true, ["weaponchecker"]=true,
        ["arrest_stick"]=true, ["unarrest_stick"]=true, ["stunstick"]=true,
        ["door_ram"]=true, ["weapon_floridarp_fuel"]=true,
        ["weapon_rpt_handcuff"]=true, ["weapon_rpt_stungun"]=true,
        ["weapon_rpt_finebook"]=true, ["weapon_rpt_wrench"]=true,
        ["handcuff"]=true, ["stungun"]=true, ["finebook"]=true,
        ["weapon_medkit"]=true, ["med_kit"]=true, ["weapon_medkit2"]=true,
        ["aradio"]=true, ["idcard"]=true, ["pass_police_nationale"]=true
    }
    local TABLE = "floridarp_weapon_inventory_v1"
    local COMBAT_DELAY, SPAWN_DELAY = 10, 4
    local rate, readyAt, combatAt, busy = {}, {}, {}, {}
    local function db(query)
        local r = sql.Query(query)
        if r == false then
            ErrorNoHalt("[FloridaRP Inventaire] Erreur SQLite : " .. tostring(sql.LastError()) .. "\n")
            return nil, false
        end
        return r, true
    end
    local _, dbReady = db("CREATE TABLE IF NOT EXISTS "..TABLE.." (id INTEGER PRIMARY KEY AUTOINCREMENT, owner TEXT NOT NULL, class TEXT NOT NULL, clip1 INTEGER NOT NULL, clip2 INTEGER NOT NULL, created INTEGER NOT NULL)")
    if dbReady then local _, ok = db("CREATE INDEX IF NOT EXISTS frp_weapon_inv_owner_v1 ON "..TABLE.." (owner)"); dbReady = ok end
    local function quote(s) return sql.SQLStr(tostring(s)) end
    local function ownerID(p)
        if not IsValid(p) or not p:IsPlayer() or p:IsBot() then return end
        local sid = p:SteamID64()
        if type(sid)=="string" and #sid==17 and sid:match("^%d+$") and sid~="00000000000000000" then return sid end
    end
    local function validClass(s)
        return type(s)=="string" and #s>0 and #s<=96 and s:match("^[a-zA-Z0-9_]+$")~=nil
    end
    local function inList(list, class)
        if type(list)~="table" then return false end
        if list[class]==true then return true end
        for _, name in pairs(list) do if name==class then return true end end
        return false
    end
    local function jobWeapon(p,class)
        local job=type(p.getJobTable)=="function" and p:getJobTable() or (RPExtraTeams and RPExtraTeams[p:Team()])
        local cfg=GAMEMODE and GAMEMODE.Config or {}
        return (job and inList(job.weapons,class)) or inList(cfg.DefaultWeapons,class) or inList(cfg.AdminWeapons,class)
    end
    local function canStoreClass(class)
        if not validClass(class) or NeverStore[class] then return false end
        if not weapons.GetStored(class) then return false end
        if ExtraAllowed[class] or class:match("^m9k_") then return true end
        for _, shipment in pairs(CustomShipments or {}) do
            if type(shipment)=="table" and shipment.entity==class then return true end
            if type(shipment)=="table" and shipment.ent==class then return true end
        end
        return false
    end
    local function weaponName(class)
        local w=weapons.GetStored(class)
        local name=w and w.PrintName or class
        return type(name)=="string" and name:sub(1,100) or class
    end
    local function markLoadout(p)
        if not IsValid(p) then return end
        for _,w in ipairs(p:GetWeapons()) do if IsValid(w) then w.FloridaInventoryLoadout=true end end
    end
    local function spawnGuard(p)
        readyAt[p]=CurTime()+SPAWN_DELAY
        -- Les armes fournies par le spawn / métier / VIP au chargement sont exclues.
        for _, delay in ipairs({0,0.5,2}) do timer.Simple(delay,function() if IsValid(p) then markLoadout(p) end end) end
    end
    local grantGeneration = {}
    local function grantInventory(p)
        if not IsValid(p) or not p:IsPlayer() or not p:Alive() then return end
        if p:HasWeapon(ITEM) then return end
        if not weapons.GetStored(ITEM) then return end
        local previous = p:GetActiveWeapon()
        local w = p:Give(ITEM, true)
        if IsValid(w) then
            w.FloridaInventoryLoadout = true
            -- Conserver l'arme active, sans ouvrir de force le menu.
            if IsValid(previous) and p:HasWeapon(previous:GetClass()) and p:GetActiveWeapon() == w then
                p:SelectWeapon(previous:GetClass())
            end
        end
    end
    local function equipAfterLoadout(p)
        if not IsValid(p) then return end
        grantGeneration[p] = (grantGeneration[p] or 0) + 1
        local generation = grantGeneration[p]
        -- Les jobs DarkRP / addons VIP peuvent remplacer le loadout après PlayerSpawn.
        for _, delay in ipairs({0, 0.5, 2, 4}) do
            timer.Simple(delay, function()
                if IsValid(p) and grantGeneration[p] == generation then grantInventory(p) end
            end)
        end
    end
    hook.Add("PlayerSpawn",PREFIX.."Spawn",function(p)
        spawnGuard(p)
        equipAfterLoadout(p)
    end)
    hook.Add("OnPlayerChangedTeam",PREFIX.."Team",function(p)
        spawnGuard(p)
        equipAfterLoadout(p)
    end)
    hook.Add("PlayerLoadout",PREFIX.."GiveItem",function(p)
        -- Ne pas retourner true : laisser DarkRP donner toutes les autres armes.
        equipAfterLoadout(p)
    end)
    hook.Add("canDropWeapon",PREFIX.."NoDrop",function(p,w)
        if IsValid(w) and w:GetClass() == ITEM then return false,"Tu ne peux pas jeter ton inventaire." end
    end)
    hook.Add("PlayerDroppedWeapon",PREFIX.."NoDroppedItem",function(_,w)
        if IsValid(w) and w:GetClass() == ITEM then w:Remove() end
    end)
    -- Si le script est rechargé alors que des joueurs sont déjà présents.
    timer.Simple(3,function()
        for _, p in ipairs(player.GetAll()) do equipAfterLoadout(p) end
    end)
    hook.Add("WeaponEquip",PREFIX.."Loadout",function(w,p)
        if not IsValid(w) or not IsValid(p) or not p:IsPlayer() then return end
        if jobWeapon(p,w:GetClass()) or (readyAt[p] or 0)>CurTime() then w.FloridaInventoryLoadout=true end
    end)
    hook.Add("EntityTakeDamage",PREFIX.."CombatDamage",function(ent,dmg)
        if IsValid(ent) and ent:IsPlayer() and dmg:GetDamage()>0 then combatAt[ent]=CurTime()+COMBAT_DELAY end
    end)
    hook.Add("EntityFireBullets",PREFIX.."CombatFire",function(ent)
        if IsValid(ent) and ent:IsPlayer() then combatAt[ent]=CurTime()+COMBAT_DELAY end
    end)
    hook.Add("PlayerDisconnected",PREFIX.."Cleanup",function(p)
        rate[p]=nil;readyAt[p]=nil;combatAt[p]=nil;busy[p]=nil;grantGeneration[p]=nil
    end)
    local function canAct(p)
        if not dbReady then return false,"Stockage indisponible : contacte le staff." end
        if not ownerID(p) then return false,"Identité Steam non disponible." end
        if not p:Alive() then return false,"Tu dois être en vie." end
        if p:InVehicle() then return false,"Descends du véhicule." end
        if type(p.isArrested)=="function" and p:isArrested() then return false,"Impossible pendant une arrestation." end
        if (type(p.IsHandcuffed)=="function" and p:IsHandcuffed()) or p:GetNWBool("Handcuffed",false) or p:GetNWBool("handcuffed",false) then return false,"Impossible avec des menottes." end
        if (readyAt[p] or 0)>CurTime() then return false,"Attends quelques secondes après ton apparition." end
        if (combatAt[p] or 0)>CurTime() then return false,"Attends "..math.ceil(combatAt[p]-CurTime()).." s après un combat." end
        return true
    end
    local function eligible(p,w)
        if not IsValid(w) or w:GetOwner()~=p then return false,"Arme absente" end
        local class=w:GetClass()
        if jobWeapon(p,class) or w.FloridaInventoryLoadout then return false,"Arme de métier / chargement" end
        if not canStoreClass(class) then return false,"Arme non autorisée" end
        return true,"Stockable"
    end
    local function clip(n)
        n=tonumber(n) or -1
        return math.Clamp(math.floor(n),-1,1024)
    end
    local function rows(sid)
        local r,ok=db("SELECT id,class,clip1,clip2,created FROM "..TABLE.." WHERE owner="..quote(sid).." ORDER BY id ASC LIMIT 100")
        if not ok then return nil end
        return r or {}
    end
    local function getRow(sid,id)
        local r,ok=db("SELECT id,class,clip1,clip2,created FROM "..TABLE.." WHERE owner="..quote(sid).." AND id="..id.." LIMIT 1")
        return r and r[1],ok
    end
    local function insert(sid,class,c1,c2,created,id)
        local fields="owner,class,clip1,clip2,created"
        local vals=quote(sid)..","..quote(class)..","..clip(c1)..","..clip(c2)..","..math.floor(tonumber(created) or os.time())
        if id then fields="id,"..fields;vals=math.floor(id)..","..vals end
        local _,ok=db("INSERT INTO "..TABLE.." ("..fields..") VALUES ("..vals..")")
        return ok
    end
    local function removeRow(sid,id)
        local _,ok=db("DELETE FROM "..TABLE.." WHERE owner="..quote(sid).." AND id="..id)
        if not ok then return false end
        local changed,check=db("SELECT changes() AS n")
        return check and changed and tonumber(changed[1].n)==1
    end
    local function ammoSnapshot(p)
        local result={}
        for typ,num in pairs(p:GetAmmo() or {}) do result[typ]=num end
        return result
    end
    local function restoreAmmo(p,before)
        for typ,num in pairs(p:GetAmmo() or {}) do
            if before[typ]==nil then p:SetAmmo(0,typ) elseif num~=before[typ] then p:SetAmmo(before[typ],typ) end
        end
        for typ,num in pairs(before) do if p:GetAmmoCount(typ)~=num then p:SetAmmo(num,typ) end end
    end
    local function giveWeapon(p,class,c1,c2)
        if p:HasWeapon(class) then return false end
        local ammo=ammoSnapshot(p)
        local ok,err=pcall(p.Give,p,class,true) -- aucune munition gratuite de réserve
        restoreAmmo(p,ammo)
        local w=p:GetWeapon(class)
        if not IsValid(w) or w:GetOwner()~=p then
            if not ok then ErrorNoHalt("[FloridaRP Inventaire] Give : "..tostring(err).."\n") end
            return false
        end
        if c1>=0 then
            local max=type(w.GetMaxClip1)=="function" and tonumber(w:GetMaxClip1()) or -1
            w:SetClip1(max>0 and math.min(c1,max) or c1)
        end
        if c2>=0 then
            local max=type(w.GetMaxClip2)=="function" and tonumber(w:GetMaxClip2()) or -1
            w:SetClip2(max>0 and math.min(c2,max) or c2)
        end
        return true
    end
    local function log(p,operation,class)
        print("[FloridaRP Inventaire] "..tostring(ownerID(p)).." "..operation.." "..class)
    end
    local function deposit(p,class)
        local ok,msg=canAct(p);if not ok then return false,msg end
        if not validClass(class) then return false,"Arme invalide." end
        local sid=ownerID(p);local w=p:GetWeapon(class)
        ok,msg=eligible(p,w);if not ok then return false,msg end
        local list=rows(sid);if not list then return false,"Lecture impossible." end
        if #list>=LIMIT then return false,"Inventaire plein (5 armes)." end
        local c1,c2=clip(w:Clip1()),clip(w:Clip2())
        local ammo=ammoSnapshot(p)
        -- Retirer l'arme physique avant l'écriture : une seule copie au maximum.
        local stripped,err=pcall(p.StripWeapon,p,class)
        if p:HasWeapon(class) then return false,"Impossible de retirer l'arme." end
        if not stripped then ErrorNoHalt("[FloridaRP Inventaire] Strip : "..tostring(err).."\n") end
        restoreAmmo(p,ammo)
        if not insert(sid,class,c1,c2,os.time()) then
            if not giveWeapon(p,class,c1,c2) then
                ErrorNoHalt("[FloridaRP Inventaire] RESTAURATION MANUELLE NECESSAIRE "..sid.." "..class.."\n")
                return false,"Erreur de stockage : contacte immédiatement le staff."
            end
            return false,"Échec de sauvegarde : arme rendue."
        end
        log(p,"a rangé",class)
        return true,"Arme rangée et sauvegardée."
    end
    local function withdraw(p,id)
        local ok,msg=canAct(p);if not ok then return false,msg end
        if type(id)~="number" or id<1 or id>4294967295 or id~=math.floor(id) then return false,"Emplacement invalide." end
        local sid=ownerID(p);local item,readOK=getRow(sid,id)
        if not readOK or not item then return false,"Arme introuvable." end
        local class=item.class
        if not validClass(class) or not weapons.GetStored(class) then return false,"Addon de cette arme absent. Elle reste sauvegardée." end
        if NeverStore[class] or jobWeapon(p,class) then return false,"Arme non récupérable avec ton métier actuel." end
        if p:HasWeapon(class) then return false,"Tu possèdes déjà cette arme sur toi." end
        -- Consommer d'abord l'entrée DB, puis rendre l'arme. Si Give échoue,
        -- restaurer la ligne d'origine, plutôt que donner un deuxième exemplaire.
        if not removeRow(sid,id) then return false,"Échec de sauvegarde." end
        if not giveWeapon(p,class,clip(item.clip1),clip(item.clip2)) then
            if not insert(sid,class,item.clip1,item.clip2,item.created,id) then
                ErrorNoHalt("[FloridaRP Inventaire] RESTAURATION MANUELLE NECESSAIRE "..sid.." "..class.." id="..id.."\n")
                return false,"Erreur de stockage : contacte immédiatement le staff."
            end
            return false,"Impossible d'équiper l'arme. Elle reste sauvegardée."
        end
        log(p,"a récupéré",class)
        return true,"Arme récupérée."
    end
    local function send(p,open,msg,ok)
        local sid=ownerID(p)
        local stored={}
        if sid and dbReady then stored=rows(sid) elseif not dbReady then stored=nil end
        if not stored then stored={};msg="Lecture du stockage impossible.";ok=false end
        local held={}
        for _,w in ipairs(p:GetWeapons()) do
            if IsValid(w) and #held<80 then
                local class=w:GetClass()
                if validClass(class) and class ~= ITEM then
                    local allowed,why=eligible(p,w)
                    held[#held+1]={class=class,name=weaponName(class),clip=clip(w:Clip1()),allowed=allowed,status=why}
                end
            end
        end
        local data={}
        for _,r in ipairs(stored) do
            data[#data+1]={id=tonumber(r.id),class=r.class,name=weaponName(r.class),clip=clip(r.clip1)}
        end
        net.Start(UPDATE)
        net.WriteBool(open==true);net.WriteBool(ok~=false);net.WriteString(msg or "")
        net.WriteUInt(LIMIT,8);net.WriteTable(held);net.WriteTable(data);net.Send(p)
    end
    -- Point d'entrée unique pour le SWEP, les commandes chat et F7.
    local function openInventory(p)
        if not ownerID(p) or (rate[p] or 0)>CurTime() then return false end
        rate[p]=CurTime()+0.35
        send(p,true)
        return true
    end
    FloridaRPWeaponInventory = FloridaRPWeaponInventory or {}
    FloridaRPWeaponInventory.OpenFromItem = function(p, item)
        if not IsValid(p) or not IsValid(item) or not p:Alive() then return false end
        if item:GetClass() ~= ITEM or item:GetOwner() ~= p or p:GetActiveWeapon() ~= item then return false end
        return openInventory(p)
    end
    net.Receive(REQUEST,function(_,p)
        if not ownerID(p) or busy[p] or (rate[p] or 0)>CurTime() then return end
        local action=net.ReadUInt(2)
        if action==0 then openInventory(p);return end
        rate[p]=CurTime()+0.35
        local arg
        if action==1 then arg=net.ReadString() elseif action==2 then arg=net.ReadUInt(32) else return end
        busy[p]=true
        local call,ok,msg=pcall(action==1 and deposit or withdraw,p,arg)
        busy[p]=nil
        if not call then ErrorNoHalt("[FloridaRP Inventaire] "..tostring(ok).."\n");ok=false;msg="Erreur : contacte le staff." end
        send(p,false,msg,ok)
    end)
    hook.Add("PlayerSay",PREFIX.."Chat",function(p,text)
        text=string.lower(string.Trim(text))
        if text~="!inventaire" and text~="/inventaire" and text~="!armes" then return end
        openInventory(p);return ""
    end)
    print("[FloridaRP Inventaire] V1.1 "..(dbReady and "chargée : 5 emplacements persistants + objet Inventaire" or "indisponible : erreur SQLite"))
    return
end

-- Interface cliente : aucune écriture directe ni commande d'attribution.
local frame, heldList, storedList, countLabel, statusLabel, depositButton, withdrawButton
local f7=CreateClientConVar("floridarp_inventory_f7","1",true,false,"Ouvrir l'inventaire avec F7",0,1)
local function ask(action,value)
    net.Start(REQUEST);net.WriteUInt(action,2)
    if action==1 then net.WriteString(value) elseif action==2 then net.WriteUInt(value,32) end
    net.SendToServer()
end
concommand.Add("florida_inventaire",function() ask(0) end)
hook.Add("PlayerButtonDown",PREFIX.."Key",function(p,key)
    if p~=LocalPlayer() or key~=KEY_F7 or not f7:GetBool() or not IsFirstTimePredicted() or gui.IsGameUIVisible() then return end
    if IsValid(frame) then frame:Close() else ask(0) end
end)
surface.CreateFont(PREFIX.."Title",{font="Roboto",size=25,weight=750,extended=true})
surface.CreateFont(PREFIX.."Body",{font="Roboto",size=16,weight=500,extended=true})
local function makeUI()
    if IsValid(frame) then frame:Remove() end
    frame=vgui.Create("DFrame")
    frame:SetSize(math.min(850,ScrW()-30),math.min(490,ScrH()-30));frame:Center();frame:SetTitle("");frame:SetDeleteOnClose(true);frame:MakePopup()
    frame.Paint=function(self,w,h)
        draw.RoundedBox(10,0,0,w,h,Color(15,24,35))
        draw.RoundedBoxEx(10,0,0,w,64,Color(28,53,70),true,true,false,false)
        draw.SimpleText("Florida RP  /  Inventaire",PREFIX.."Title",18,24,Color(233,247,250),TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
        draw.SimpleText("Armes personnelles",PREFIX.."Body",19,48,Color(146,190,199),TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
    end
    local body=vgui.Create("DPanel",frame);body:Dock(FILL);body:DockMargin(12,40,12,10);body.Paint=function() end
    countLabel=vgui.Create("DLabel",body);countLabel:Dock(TOP);countLabel:SetTall(26);countLabel:SetFont(PREFIX.."Body");countLabel:SetTextColor(Color(92,220,183))
    statusLabel=vgui.Create("DLabel",body);statusLabel:Dock(BOTTOM);statusLabel:SetTall(32);statusLabel:SetFont(PREFIX.."Body");statusLabel:SetTextColor(Color(190,220,230));statusLabel:SetWrap(true)
    local columns=vgui.Create("DPanel",body);columns:Dock(FILL);columns.Paint=function() end
    local function pane(title,left)
        local panel=vgui.Create("DPanel",columns);panel:Dock(left and LEFT or FILL);panel:DockMargin(left and 0 or 8,3,0,3)
        if left then panel:SetWide(math.floor((frame:GetWide()-36)*0.54)) end
        panel.Paint=function(self,w,h) draw.RoundedBox(6,0,0,w,h,Color(28,40,52)) end
        local l=vgui.Create("DLabel",panel);l:Dock(TOP);l:DockMargin(8,4,8,2);l:SetTall(27);l:SetFont(PREFIX.."Body");l:SetTextColor(Color(235,240,246));l:SetText(title)
        local b=vgui.Create("DButton",panel);b:Dock(BOTTOM);b:DockMargin(8,6,8,8);b:SetTall(36);b:SetFont(PREFIX.."Body");b:SetTextColor(Color(240,250,250))
        b.Paint=function(self,w,h) draw.RoundedBox(5,0,0,w,h,not self:IsEnabled() and Color(65,76,88) or self:IsHovered() and Color(44,150,136) or Color(29,109,105)) end
        local list=vgui.Create("DListView",panel);list:Dock(FILL);list:DockMargin(8,0,8,0);list:SetMultiSelect(false)
        list:AddColumn("Arme");local mag=list:AddColumn("Chargeur");mag:SetFixedWidth(64)
        if left then local kind=list:AddColumn("Statut");kind:SetFixedWidth(142) end
        return list,b
    end
    heldList,depositButton=pane("Sur toi",true);storedList,withdrawButton=pane("Inventaire sauvegardé",false)
    depositButton:SetText("Ranger l'arme sélectionnée");withdrawButton:SetText("Récupérer l'arme sélectionnée")
    depositButton:SetEnabled(false);withdrawButton:SetEnabled(false)
    heldList.OnRowSelected=function(_,_,line) depositButton:SetEnabled(line.FloridaAllowed==true) end
    storedList.OnRowSelected=function(_,_,line) withdrawButton:SetEnabled(line.FloridaID~=nil) end
    depositButton.DoClick=function()
        local idx=heldList:GetSelectedLine();local line=idx and heldList:GetLine(idx)
        if IsValid(line) and line.FloridaAllowed then depositButton:SetEnabled(false);ask(1,line.FloridaClass) end
    end
    withdrawButton.DoClick=function()
        local idx=storedList:GetSelectedLine();local line=idx and storedList:GetLine(idx)
        if IsValid(line) and line.FloridaID then withdrawButton:SetEnabled(false);ask(2,line.FloridaID) end
    end
end
net.Receive(UPDATE,function()
    local open,ok,msg=net.ReadBool(),net.ReadBool(),net.ReadString()
    local limit,held,stored=net.ReadUInt(8),net.ReadTable(),net.ReadTable()
    if open and not IsValid(frame) then makeUI() end
    if not IsValid(frame) then if msg~="" then chat.AddText(Color(92,220,183),"[Inventaire] ",color_white,msg) end return end
    heldList:Clear();storedList:Clear();depositButton:SetEnabled(false);withdrawButton:SetEnabled(false)
    for _,w in ipairs(held or {}) do
        local line=heldList:AddLine(w.name,w.clip<0 and "—" or w.clip,w.status)
        line.FloridaClass=w.class;line.FloridaAllowed=w.allowed
    end
    for _,w in ipairs(stored or {}) do
        local line=storedList:AddLine(w.name,w.clip<0 and "—" or w.clip);line.FloridaID=w.id
    end
    countLabel:SetText(tostring(#(stored or {})).." / "..tostring(limit).." emplacements utilisés")
    statusLabel:SetTextColor(ok and Color(145,218,191) or Color(255,154,139))
    statusLabel:SetText(msg~="" and msg or "Seules les armes rangées sont conservées après une mort ou une déconnexion.")
end)

