-- oink.industries
-- lua source: addons/floridarp_caisse_station/lua/autorun/floridarp_caisse_station.lua
-- Florida RP: Caisses indépendantes v1.1. Server autorun. Independent of Vehicle Extras.
if SERVER then AddCSLuaFile() end
local STATION=true
local CLASS="floridarp_station_register"
local PREFIX="floridarp_station_"
local TITLE="Caisse enregistreuse"
-- Les identifiants sont dynamiques ; seule la capacité technique de GMod limite les entités.
local NET=PREFIX.."Info"
local NET_BILL=PREFIX.."Bill"
local NET_OFFER=PREFIX.."Offer"
local NET_RESPONSE=PREFIX.."Response"
local KEY=PREFIX.."Active"
local ENT={Type="anim",Base="base_anim",PrintName=TITLE,Category="Florida RP",Spawnable=false,AdminSpawnable=false}
local models = STATION and {"models/props_c17/cashregister01a.mdl","models/props_lab/reciever01b.mdl","models/props_c17/consolebox01a.mdl"}
    or {"models/props_wasteland/controlroom_storagecloset001a.mdl","models/props_c17/Lockers001a.mdl","models/props_c17/furnituredresser001a.mdl"}
local function validPlayer(p) return IsValid(p) and p:IsPlayer() end
local function fmt(n) return string.format("%d $",math.floor(n or 0)) end
if SERVER then
    util.AddNetworkString(NET)
    util.AddNetworkString(NET_BILL)
    util.AddNetworkString(NET_OFFER)
    util.AddNetworkString(NET_RESPONSE)
    local duration=CreateConVar(PREFIX.."duration",STATION and "20" or "35",FCVAR_ARCHIVE,"Duree du braquage (secondes)",5,300)
    local cooldown=CreateConVar(PREFIX.."cooldown",STATION and "600" or "1200",FCVAR_ARCHIVE,"Delai entre braquages (secondes)",0,86400)
    local minPolice=CreateConVar(PREFIX.."police", "2",FCVAR_ARCHIVE,"Policiers connectes minimum",0,64)
    local reward=CreateConVar(PREFIX.."reward",STATION and "10000" or "15000",FCVAR_ARCHIVE,STATION and "Butin maximum par braquage" or "Butin du coffre",1,10000000)
    local MAX=1000000000
    local DIR=STATION and "floridarp_station_cash" or "floridarp_bank"
    local FILE=DIR.."/"..game.GetMap()..".json"
    local function fresh(balance) return {balance=balance or 0,total=0,sales=0,nextAt=0} end
    local data={version=2,accounts={[1]=fresh()},places={},defaultBalance=0}
    local blocked=false
    local active={}
    local function anyActive() return next(active)~=nil end
    local registered={}
    local useDelay=setmetatable({},{__mode="k"})
    local invoiceDelay=setmetatable({},{__mode="k"})
    local pending=setmetatable({},{__mode="k"})
    local sequence=0
    local function finite(n) return type(n)=="number" and n==n and math.abs(n)<1e12 end
    local function number(n,lo,hi) return finite(n) and math.floor(math.Clamp(n,lo,hi)) or nil end
    local function slotArg(raw)
        local n=tonumber(raw)
        if n and n>=1 and n<=2147483647 and n==math.floor(n) then return n end
    end
    local function validPlace(p)
        return type(p)=="table" and finite(p.x) and finite(p.y) and finite(p.z) and finite(p.yaw)
            and math.abs(p.x)<65536 and math.abs(p.y)<65536 and math.abs(p.z)<65536 and math.abs(p.yaw)<=360
    end
    local function parseAccount(d)
        if type(d)~="table" then return end
        local balance,total,sales,nextAt=number(d.balance,0,MAX),number(d.total,0,MAX),number(d.sales,0,MAX),number(d.nextAt,0,9007199254)
        if not balance or not total or not sales or not nextAt then return end
        return {balance=balance,total=total,sales=sales,nextAt=nextAt}
    end
    if file.Exists(FILE,"DATA") then
        local d=util.JSONToTable(file.Read(FILE,"DATA") or "")
        local valid=type(d)=="table" and (d.version==1 or d.version==2)
        if valid and d.version==1 then
            local old=parseAccount(d)
            if not old or (d.place and not validPlace(d.place)) then valid=false
            else
                data.accounts[1]=old
                data.places["1"]=d.place
            end
        elseif valid then
            if type(d.accounts)~="table" or type(d.places)~="table" then valid=false
            else
                local seed=number(d.defaultBalance or 0,0,MAX)
                if seed==nil then valid=false else data.defaultBalance=seed end
                for raw,account in pairs(d.accounts) do
                    local i=slotArg(raw)
                    local acc=parseAccount(account)
                    if not i or not acc then valid=false;break end
                    data.accounts[i]=acc
                end
                for raw,loc in pairs(d.places) do
                    local i=slotArg(raw)
                    if not i or not data.accounts[i] or not validPlace(loc) then valid=false;break end
                    data.places[tostring(i)]=loc
                end
            end
        end
        if not valid then
            blocked=true;print("["..TITLE.."] Sauvegarde invalide ; fonctions monetaires bloquees.")
        end
    end
    local function save()
        if blocked then return false end
        file.CreateDir(DIR)
        local out=util.TableToJSON(data,true)
        if not out then return false end
        local old=file.Read(FILE,"DATA")
        if old then file.Write(FILE..".bak.txt",old) end
        file.Write(FILE,out)
        if file.Read(FILE,"DATA")~=out then
            if old then file.Write(FILE,old) end
            blocked=true;print("["..TITLE.."] Echec sauvegarde ; fonctions monetaires bloquees.")
            return false
        end
        return true
    end
    local function tell(p,msg)
        if not validPlayer(p) then print("["..TITLE.."] "..msg);return end
        p:ChatPrint("[Florida RP - "..TITLE.."] "..msg)
    end
    local function job(p)
        if type(p.getJobTable)=="function" then
            local ok,j=pcall(p.getJobTable,p);if ok and type(j)=="table" then return j end
        end
        return type(RPExtraTeams)=="table" and RPExtraTeams[p:Team()] or {}
    end
    local function police(p)
        if not validPlayer(p) then return false end
        if type(p.isCP)=="function" then
            local ok,b=pcall(p.isCP,p);if ok and b then return true end
        end
        if GAMEMODE and type(GAMEMODE.CivilProtection)=="table" and GAMEMODE.CivilProtection[p:Team()] then return true end
        local j=job(p)
        local category=string.lower(tostring(j.category or "")):gsub("’","'")
        return category=="forces de l'ordre" or category=="forces de l ordre" or category=="police"
    end
    -- Même fonctionnement pour toutes les caisses. Les employés des commerces
    -- connus et le staff peuvent facturer et consulter ; ils ne peuvent pas braquer.
    local function employee(p,id)
        if not validPlayer(p) then return false end
        local j=job(p)
        local command=string.lower(tostring(j.command or ""))
        local name=string.lower(tostring(j.name or ""))
        local text=command.." "..name
        for _,marker in ipairs({"mcdo","mcdonald","macdonald","employepolyvalent","employe_polyvalent","employé polyvalent","employe polyvalent","epicier","epicerie","épicier","épicerie"}) do
            if text:find(marker,1,true) then return true end
        end
        return (TEAM_POMPISTE~=nil and p:Team()==TEAM_POMPISTE) or command=="pompiste"
            or (TEAM_DIRECTEUR_STATION~=nil and p:Team()==TEAM_DIRECTEUR_STATION)
            or command=="directeurstation"
    end
    local function countPolice()
        local n=0
        for _,p in ipairs(player.GetAll()) do if police(p) then n=n+1 end end
        return n
    end
    local function alert(msg)
        for _,p in ipairs(player.GetAll()) do
            if police(p) then
                if DarkRP and type(DarkRP.notify)=="function" then DarkRP.notify(p,1,8,"ALERTE : "..msg)
                else tell(p,"ALERTE : "..msg) end
            end
        end
    end
    local function wallet(p)
        return validPlayer(p) and type(p.addMoney)=="function"
    end
    local function near(p,e)
        if not validPlayer(p) or not IsValid(e) or not p:Alive() or p:InVehicle() then return false end
        if p:EyePos():DistToSqr(e:WorldSpaceCenter())>160*160 then return false end
        local tr=util.TraceLine({start=p:EyePos(),endpos=e:WorldSpaceCenter(),filter=p})
        return not tr.Hit or tr.Entity==e
    end
    local function status(e)
        if not IsValid(e) then return end
        local acc=data.accounts[e.FloridaRegisterID]
        if acc then e:SetNWInt(PREFIX.."Cooldown",math.max(0,acc.nextAt-os.time())) end
    end
    local function statusAll()
        for _,e in pairs(registered) do status(e) end
    end
    local function stop(id,reason)
        local a=active[id];if not a then return end
        active[id]=nil
        if IsValid(a.entity) then
            a.entity:SetNWBool(PREFIX.."Busy",false)
            a.entity:SetNWFloat(PREFIX.."Finish",0)
        end
        if validPlayer(a.ply) then
            a.ply:SetNWEntity(KEY,NULL)
            if reason then tell(a.ply,reason) end
        end
        status(registered[id])
    end
    local function abort(id,reason)
        if not active[id] then return end
        stop(id,reason or "Braquage interrompu.")
        data.accounts[id].nextAt=os.time()+60
        save();status(registered[id])
    end
    local function start(p,e)
        if blocked then tell(p,"Service indisponible : sauvegarde a verifier.");return end
        local id=e.FloridaRegisterID
        local acc=data.accounts[id]
        if not acc or registered[id]~=e or not wallet(p) or not near(p,e) then return end
        if police(p) then tell(p,"Les forces de l'ordre ne peuvent pas braquer.");return end
        if employee(p,id) then tell(p,"Tu ne peux pas braquer ta propre caisse.");return end
        if active[id] then tell(p,"Braquage deja en cours sur cette caisse.");return end
        for _,a in pairs(active) do if a.ply==p then tell(p,"Tu braques deja une caisse.");return end end
        if os.time()<acc.nextAt then tell(p,"Disponible dans "..(acc.nextAt-os.time()).." s.");return end
        if countPolice()<minPolice:GetInt() then tell(p,"Il faut au moins "..minPolice:GetInt().." policiers connectes.");return end
        local prize=math.min(acc.balance,reward:GetInt())
        if prize<=0 then tell(p,"La caisse est vide.");return end
        local old=acc.nextAt
        acc.nextAt=os.time()+duration:GetInt()+60
        if not save() then acc.nextAt=old;tell(p,"Sauvegarde impossible.");return end
        local now=CurTime()
        active[id]={entity=e,ply=p,start=now,finish=now+duration:GetInt(),prize=prize,team=p:Team()}
        e:SetNWBool(PREFIX.."Busy",true)
        e:SetNWFloat(PREFIX.."Start",now)
        e:SetNWFloat(PREFIX.."Finish",active[id].finish)
        p:SetNWEntity(KEY,e)
        status(e)
        tell(p,"Braquage en cours. Reste devant la caisse n°"..id..".")
        alert("Braquage de la caisse n°"..id.." en cours !")
    end
    local function finish(id)
        local a=active[id];if not a then return end
        local p=a.ply
        if not near(p,a.entity) or not wallet(p) then abort(id);return end
        local acc=data.accounts[id]
        local prize=math.min(a.prize,acc.balance)
        local oldBalance,oldTime=acc.balance,acc.nextAt
        acc.balance=acc.balance-prize
        acc.nextAt=os.time()+cooldown:GetInt()
        -- Sauvegarde durable avant paiement. Seule cette caisse est débitée.
        if not save() then
            acc.balance,acc.nextAt=oldBalance,oldTime
            stop(id,"Paiement suspendu : sauvegarde impossible.");return
        end
        stop(id)
        local ok,err=pcall(p.addMoney,p,prize)
        if not ok then
            print("["..TITLE.."] Erreur paiement "..tostring(err));tell(p,"Erreur de paiement : contacte le staff.");return
        end
        status(registered[id])
        tell(p,"Braquage reussi ! Butin : "..fmt(prize))
        alert("La caisse n°"..id.." vient d'etre braquee.")
    end
    local function canBill(p,e)
        if not validPlayer(p) or not IsValid(e) then return false end
        local id=e.FloridaRegisterID
        return id and registered[id]==e and not police(p) and near(p,e) and (employee(p,id) or p:IsAdmin())
    end
    local function openOffer(customer,o)
        if not validPlayer(customer) then return end
        net.Start(NET_OFFER)
        net.WriteUInt(o.token,32)
        net.WriteUInt(o.id,32)
        net.WriteUInt(o.amount,32)
        net.WriteString(IsValid(o.worker) and o.worker:Nick() or "Employe")
        net.Send(customer)
    end
    local function createInvoice(worker,e,customer,amount)
        if blocked or not canBill(worker,e) or not wallet(customer) or worker==customer
            or not near(customer,e) or type(customer.canAfford)~="function" then
            tell(worker,"Client ou caisse indisponible.");return
        end
        local id=e.FloridaRegisterID
        if active[id] then tell(worker,"La caisse est en cours de braquage.");return end
        if not finite(amount) or amount<1 or amount>10000000 or amount~=math.floor(amount) then
            tell(worker,"Prix invalide (1 a 10 000 000 $).");return
        end
        if pending[customer] and CurTime()<pending[customer].expires then
            tell(worker,"Ce client a deja une facture en attente.");return
        end
        if data.accounts[id].balance+amount>MAX then tell(worker,"La caisse est pleine.");return end
        sequence=sequence%4294967294+1
        local offer={token=sequence,worker=worker,entity=e,id=id,amount=amount,expires=CurTime()+30}
        pending[customer]=offer
        openOffer(customer,offer)
        tell(worker,"Facture de "..fmt(amount).." envoyee a "..customer:Nick()..".")
    end
    local function respondInvoice(customer,token,accept)
        local o=pending[customer]
        if not o or o.token~=token then return end
        -- Consommer la facture avant tout débit : un clic répété ne paie jamais deux fois.
        pending[customer]=nil
        if not accept then tell(customer,"Facture refusee.");tell(o.worker,"Facture refusee par le client.");return end
        if blocked or CurTime()>o.expires or active[o.id] or not canBill(o.worker,o.entity)
            or not wallet(customer) or not near(customer,o.entity) or registered[o.id]~=o.entity
            or type(customer.canAfford)~="function" then
            tell(customer,"Facture expiree ou caisse indisponible.");tell(o.worker,"Facture annulee.");return
        end
        local acc=data.accounts[o.id]
        if not acc or acc.balance+o.amount>MAX or not customer:canAfford(o.amount) then
            tell(customer,"Fonds insuffisants ou caisse pleine.");tell(o.worker,"Paiement refuse.");return
        end
        local paid,err=pcall(customer.addMoney,customer,-o.amount)
        if not paid then
            print("[FloridaRP Caisse] Erreur debit facture : "..tostring(err));tell(customer,"Erreur de paiement ; contacte le staff.");return
        end
        local oldBalance,oldTotal,oldSales=acc.balance,acc.total,acc.sales
        acc.balance=acc.balance+o.amount
        acc.total=math.min(MAX,acc.total+o.amount)
        acc.sales=math.min(MAX,acc.sales+1)
        if not save() then
            acc.balance,acc.total,acc.sales=oldBalance,oldTotal,oldSales
            local refunded,refundError=pcall(customer.addMoney,customer,o.amount)
            if not refunded then print("[FloridaRP Caisse] Erreur remboursement : "..tostring(refundError)) end
            tell(customer,refunded and "Paiement annule et rembourse." or "Paiement suspendu ; contacte le staff.")
            tell(o.worker,"Paiement annule : sauvegarde impossible.");return
        end
        tell(customer,"Paiement accepte : "..fmt(o.amount)..".")
        tell(o.worker,"Paiement recu : "..fmt(o.amount)..". Remets le produit au client en RP.")
    end
    net.Receive(NET_BILL,function(_,worker)
        if not validPlayer(worker) or (invoiceDelay[worker] or 0)>CurTime() then return end
        invoiceDelay[worker]=CurTime()+1
        local e=net.ReadEntity()
        local customer=net.ReadEntity()
        local amount=net.ReadUInt(32)
        createInvoice(worker,e,customer,amount)
    end)
    net.Receive(NET_RESPONSE,function(_,customer)
        local token=net.ReadUInt(32)
        local accept=net.ReadBool()
        respondInvoice(customer,token,accept)
    end)
    function ENT:Initialize()
        local chosen
        for _,m in ipairs(models) do if util.IsValidModel(m) then chosen=m;break end end
        self:SetModel(chosen or "models/props_c17/oildrum001.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        self.DoNotDuplicate=true
        local phys=self:GetPhysicsObject()
        if IsValid(phys) then phys:EnableMotion(false) end
        status(self)
    end
    function ENT:Use(p)
        if registered[self.FloridaRegisterID]~=self or not near(p,self) then return end
        if (useDelay[p] or 0)>CurTime() then return end
        useDelay[p]=CurTime()+1
        local id=self.FloridaRegisterID
        local acc=data.accounts[id]
        -- ALT + E est le braquage sur toutes les caisses.
        if p:KeyDown(IN_WALK) then start(p,self);return end
        if canBill(p,self) or (p:IsAdmin() and not p:KeyDown(IN_WALK)) then
            net.Start(NET)
            net.WriteUInt(acc.balance,32)
            net.WriteUInt(acc.total,32)
            net.WriteUInt(acc.sales,32)
            net.WriteUInt(id,32)
            net.WriteEntity(self)
            net.WriteBool(canBill(p,self))
            net.Send(p)
            return
        end
        local o=pending[p]
        if o and o.id==id and o.entity==self and CurTime()<o.expires then openOffer(p,o)
        else tell(p,"Demande a un employe de te presenter une facture. ALT + E : braquer.") end
    end
    function ENT:OnRemove()
        local id=self.FloridaRegisterID
        if id and active[id] and active[id].entity==self then abort(id,"Caisse retiree : braquage annule.") end
        if id and registered[id]==self then registered[id]=nil end
    end
    function ENT:OnTakeDamage() end
    scripted_ents.Register(ENT,CLASS)
    local function spawnAt(p,id)
        if not validPlace(p) then return end
        local e=ents.Create(CLASS)
        if not IsValid(e) then return end
        e.FloridaRegisterID=id
        e:SetNWInt(PREFIX.."RegisterID",id)
        e:SetPos(Vector(p.x,p.y,p.z))
        e:SetAngles(Angle(0,p.yaw,0))
        e:Spawn();e:Activate()
        return e
    end
    local function restore()
        if blocked then return end
        for key,place in pairs(data.places) do
            local i=tonumber(key)
            if not IsValid(registered[i]) then registered[i]=spawnAt(place,i) end
        end
        statusAll()
    end
    hook.Add("InitPostEntity",PREFIX.."Restore",restore)
    hook.Add("PostCleanupMap",PREFIX.."Cleanup",function() timer.Simple(0.5,restore) end)
    timer.Simple(2,restore)
    timer.Create(PREFIX.."Tick",0.25,0,function()
        for i,a in pairs(active) do
            if a then
                if not near(a.ply,a.entity) or a.ply:Team()~=a.team or police(a.ply)
                    or employee(a.ply,i) or (type(a.ply.isArrested)=="function" and a.ply:isArrested()) then
                    abort(i,"Braquage annule : reste en vie, libre et pres de la caisse.")
                elseif CurTime()>=a.finish then finish(i) end
            end
        end
        for customer,o in pairs(pending) do
            if not IsValid(customer) or not IsValid(o.worker) or not IsValid(o.entity) or CurTime()>o.expires then
                pending[customer]=nil
            end
        end
        for _,e in pairs(registered) do
            if IsValid(e) and (e._floridaStatus or 0)<CurTime() then
                e._floridaStatus=CurTime()+1;status(e)
            end
        end
    end)
    local function cancelPlayer(p)
        for i,a in pairs(active) do if a.ply==p then abort(i,"Braquage annule.") end end
        pending[p]=nil
        for customer,o in pairs(pending) do
            if o.worker==p then pending[customer]=nil end
        end
    end
    hook.Add("PlayerDisconnected",PREFIX.."Leave",function(p)
        cancelPlayer(p);useDelay[p]=nil
    end)
    hook.Add("PlayerDeath",PREFIX.."Death",cancelPlayer)
    -- Entite protegee du physgun, du Toolgun, des duplications et de la gravite.
    hook.Add("PhysgunPickup",PREFIX.."Physgun",function(_,e) if IsValid(e) and e:GetClass()==CLASS then return false end end)
    hook.Add("GravGunPickupAllowed",PREFIX.."Gravgun",function(_,e) if IsValid(e) and e:GetClass()==CLASS then return false end end)
    hook.Add("CanTool",PREFIX.."Tool",function(_,tr) if IsValid(tr.Entity) and tr.Entity:GetClass()==CLASS then return false end end)
    hook.Add("CanProperty",PREFIX.."Property",function(_,_,e) if IsValid(e) and e:GetClass()==CLASS then return false end end)
    concommand.Add("florida_caisse_placer",function(p,_,args)
        if not validPlayer(p) or not p:IsSuperAdmin() then return end
        if blocked or anyActive() then tell(p,"Placement indisponible.");return end
        local id=slotArg(args[1])
        if args[1] and not id then tell(p,"Usage : florida_caisse_placer [numero positif].");return end
        if not id then
            id=1
            while data.places[tostring(id)] do id=id+1 end
            if not slotArg(id) then tell(p,"Aucun identifiant disponible.");return end
        end
        local tr=p:GetEyeTrace()
        if not tr.HitWorld or tr.HitSky or tr.HitNormal.z<0.7 or p:EyePos():DistToSqr(tr.HitPos)>300*300 then
            tell(p,"Vise le sol de la map, a moins de 300 unites.");return
        end
        local place={x=tr.HitPos.x,y=tr.HitPos.y,z=tr.HitPos.z+10,yaw=p:EyeAngles().y}
        local oldAccount=data.accounts[id]
        if not oldAccount then data.accounts[id]=fresh(data.defaultBalance) end
        local e=spawnAt(place,id)
        if not IsValid(e) then data.accounts[id]=oldAccount;tell(p,"Creation impossible.");return end
        place.z=tr.HitPos.z-e:OBBMins().z+2
        local pos=Vector(place.x,place.y,place.z)
        e:SetPos(pos)
        local mins,maxs=e:WorldSpaceAABB()
        local oldEntity=registered[id]
        local filter={e,p}
        if IsValid(oldEntity) then filter[#filter+1]=oldEntity end
        local hull=util.TraceHull({start=pos,endpos=pos,mins=mins-pos,maxs=maxs-pos,filter=filter,mask=MASK_SOLID})
        if hull.StartSolid or hull.AllSolid then e:Remove();data.accounts[id]=oldAccount;tell(p,"Emplacement encombre : vise un sol degage.");return end
        local k=tostring(id)
        local old=data.places[k];data.places[k]=place
        if not save() then data.places[k]=old;data.accounts[id]=oldAccount;e:Remove();tell(p,"Sauvegarde impossible.");return end
        if IsValid(oldEntity) then oldEntity:Remove() end
        registered[id]=e
        statusAll()
        tell(p,"Caisse n°"..id.." enregistree. Solde propre conserve.")
    end)
    concommand.Add("florida_caisse_supprimer",function(p,_,args)
        if not validPlayer(p) or not p:IsSuperAdmin() then return end
        if anyActive() or blocked then tell(p,"Suppression indisponible.");return end
        local id=slotArg(args[1])
        if not args[1] then
            local tr=p:GetEyeTrace()
            local e=tr and tr.Entity
            if IsValid(e) and e:GetClass()==CLASS and registered[e.FloridaRegisterID]==e then id=e.FloridaRegisterID end
        end
        if not id then tell(p,"Usage : florida_caisse_supprimer [numero] (ou viser la caisse).");return end
        local k=tostring(id)
        if not data.places[k] then tell(p,"Cette caisse n'est pas placee.");return end
        local old=data.places[k];data.places[k]=nil
        if not save() then data.places[k]=old;tell(p,"Sauvegarde impossible.");return end
        if IsValid(registered[id]) then registered[id]:Remove() end
        registered[id]=nil
        tell(p,"Caisse n°"..id.." supprimee. Solde et cooldown conserves.")
    end)
    concommand.Add("florida_caisse_liste",function(p)
        if not validPlayer(p) or not p:IsSuperAdmin() then return end
        local ids={}
        for i in pairs(data.accounts) do ids[#ids+1]=i end
        table.sort(ids)
        tell(p,"Solde initial des nouvelles caisses : "..fmt(data.defaultBalance))
        for _,i in ipairs(ids) do
            local loc=data.places[tostring(i)]
            tell(p,"Caisse n°"..i..": "..(loc and (IsValid(registered[i]) and "placee" or "sauvegardee") or "non placee").." | solde "..fmt(data.accounts[i].balance))
        end
    end)
    -- Un montant seul initialise les soldes existants et le solde de départ
    -- des futures caisses ; ID + montant règle uniquement une caisse.
    concommand.Add("florida_caisse_solde",function(p,_,args)
        if not validPlayer(p) or not p:IsSuperAdmin() then return end
        if not args[1] then tell(p,"Usage : florida_caisse_solde 50000 (toutes) ou florida_caisse_solde 2 50000.");return end
        local id=args[2] and slotArg(args[1]) or nil
        local n=tonumber(args[2] or args[1])
        if (args[2] and not id) or not finite(n) or n<0 or n>MAX or n~=math.floor(n) then
            tell(p,"Usage : florida_caisse_solde 50000 (toutes) ou florida_caisse_solde 2 50000.");return
        end
        if blocked or (id and active[id]) or (not id and anyActive()) then tell(p,"Reglage indisponible pendant un braquage.");return end
        local old,oldDefault={},data.defaultBalance
        local newAccount=false
        if id and not data.accounts[id] then data.accounts[id]=fresh(data.defaultBalance);newAccount=true end
        for i,acc in pairs(data.accounts) do
            if not id or i==id then old[i]=acc.balance;acc.balance=n end
        end
        if not id then data.defaultBalance=n end
        if not save() then
            for i,v in pairs(old) do data.accounts[i].balance=v end
            if newAccount then data.accounts[id]=nil end
            data.defaultBalance=oldDefault
            tell(p,"Sauvegarde impossible.");return
        end
        tell(p,id and ("Solde caisse n°"..id.." : "..fmt(n)) or ("Chaque caisse dispose de "..fmt(n).."."))
    end)
    if STATION then
        -- Appel uniquement depuis la transaction Fuel validee, apres debit et commission.
        -- Pas de message reseau client ni de commande de credit.
        FloridaRPStationCash = {Credit=function(gross,share)
            if blocked or not finite(gross) or not finite(share) or gross<=0 or gross>10000000
                or share<0 or share>gross or gross~=math.floor(gross) or share~=math.floor(share) then return false end
            -- La caisse 1 est celle de la station-service. Les ventes Fuel
            -- n'ajoutent jamais d'argent aux autres commerces.
            local acc=data.accounts[1]
            local oldBalance,oldTotal,oldSales=acc.balance,acc.total,acc.sales
            acc.balance=math.min(MAX,acc.balance+gross-share)
            acc.total=math.min(MAX,acc.total+gross)
            acc.sales=math.min(MAX,acc.sales+1)
            if not save() then acc.balance,acc.total,acc.sales=oldBalance,oldTotal,oldSales;return false end
            return true
        end}
    end
    print("[FloridaRP] "..TITLE.." v1.1 charge : caisses illimitees, soldes independants et factures RP.")
else
    function ENT:Draw() self:DrawModel() end
    scripted_ents.Register(ENT,CLASS)
    surface.CreateFont(PREFIX.."Title",{font="Roboto",size=21,weight=700,extended=true})
    surface.CreateFont(PREFIX.."Body",{font="Roboto",size=17,weight=500,extended=true})
    local accent=Color(235,166,63)
    hook.Add("HUDPaint",PREFIX.."HUD",function()
        local p=LocalPlayer();if not IsValid(p) then return end
        local e=p:GetNWEntity(KEY)
        local active=IsValid(e) and e:GetNWBool(PREFIX.."Busy")
        if not active then
            local tr=p:GetEyeTrace();e=tr.Entity
            if not IsValid(e) or e:GetClass()~=CLASS or p:EyePos():DistToSqr(e:WorldSpaceCenter())>200*200 then return end
        end
        local w,h=365,active and 90 or 86
        local x,y=(ScrW()-w)/2,ScrH()*0.72
        draw.RoundedBox(8,x,y,w,h,Color(17,24,34,235))
        draw.SimpleText("Caisse n°"..e:GetNWInt(PREFIX.."RegisterID",1),PREFIX.."Title",x+w/2,y+8,Color(245,248,255),TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP)
        if active then
            local start=e:GetNWFloat(PREFIX.."Start",0);local finish=e:GetNWFloat(PREFIX.."Finish",1)
            local progress=math.Clamp((CurTime()-start)/math.max(0.01,finish-start),0,1)
            draw.SimpleText("Braquage : "..math.max(0,math.ceil(finish-CurTime())).." s",PREFIX.."Body",x+w/2,y+34,accent,TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP)
            draw.RoundedBox(4,x+14,y+64,w-28,10,Color(61,72,86))
            draw.RoundedBox(4,x+14,y+64,(w-28)*progress,10,accent)
        else
            local left=e:GetNWInt(PREFIX.."Cooldown",0)
            local text=e:GetNWBool(PREFIX.."Busy") and "Braquage en cours" or (left>0 and ("Braquage indisponible : "..left.." s") or "[ALT + E] Braquer")
            draw.SimpleText("[E] Acheter / consulter",PREFIX.."Body",x+w/2,y+34,accent,TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP)
            draw.SimpleText(text,PREFIX.."Body",x+w/2,y+57,Color(225,229,235),TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP)
        end
    end)
    local window,offerWindow
    net.Receive(NET,function()
        local balance,total,sales=net.ReadUInt(32),net.ReadUInt(32),net.ReadUInt(32)
        local id=net.ReadUInt(32)
        local register=net.ReadEntity()
        local allowed=net.ReadBool()
        if IsValid(window) then window:Remove() end
        window=vgui.Create("DFrame")
        window:SetSize(410,allowed and 315 or 175);window:Center();window:SetTitle("Florida RP - Caisse n°"..id);window:MakePopup()
        for _,line in ipairs({"Solde de cette caisse : "..fmt(balance),"Chiffre d'affaires : "..fmt(total),"Ventes comptabilisees : "..sales}) do
            local l=vgui.Create("DLabel",window);l:Dock(TOP);l:DockMargin(12,5,12,0);l:SetTall(28);l:SetFont(PREFIX.."Body");l:SetText(line)
        end
        if not allowed then return end
        local label=vgui.Create("DLabel",window);label:Dock(TOP);label:DockMargin(12,8,12,0);label:SetTall(22);label:SetText("Client a facturer :")
        local combo=vgui.Create("DComboBox",window);combo:Dock(TOP);combo:DockMargin(12,2,12,0);combo:SetTall(30);combo:SetValue("Choisir un joueur a proximite")
        local target
        if IsValid(register) then
            for _,p in ipairs(player.GetAll()) do
                if p~=LocalPlayer() and p:Alive() and p:GetPos():DistToSqr(register:GetPos())<=200^2 then
                    combo:AddChoice(p:Nick(),p)
                end
            end
        end
        combo.OnSelect=function(_,_,_,p) target=p end
        local amount=vgui.Create("DTextEntry",window);amount:Dock(TOP);amount:DockMargin(12,8,12,0);amount:SetTall(34);amount:SetNumeric(true);amount:SetPlaceholderText("Prix en dollars")
        local btn=vgui.Create("DButton",window);btn:Dock(TOP);btn:DockMargin(12,8,12,0);btn:SetTall(38);btn:SetText("Envoyer la facture")
        btn.DoClick=function()
            local price=tonumber(amount:GetValue())
            if not IsValid(register) or not IsValid(target) or not price or price<1 or price>10000000 or price~=math.floor(price) then
                Derma_Message("Choisis un client et saisis un prix entier valide.","Facture","OK");return
            end
            net.Start(NET_BILL);net.WriteEntity(register);net.WriteEntity(target);net.WriteUInt(price,32);net.SendToServer()
            if IsValid(window) then window:Close() end
        end
    end)
    net.Receive(NET_OFFER,function()
        local token,id,amount=net.ReadUInt(32),net.ReadUInt(32),net.ReadUInt(32)
        local worker=net.ReadString()
        if IsValid(offerWindow) then offerWindow:Remove() end
        local function answer(yes)
            net.Start(NET_RESPONSE);net.WriteUInt(token,32);net.WriteBool(yes);net.SendToServer()
        end
        offerWindow=Derma_Query(worker.." te demande "..fmt(amount).." pour un achat. Facture valable 30 secondes.",
            "Caisse n°"..id,"Payer",function() answer(true) end,"Refuser",function() answer(false) end)
    end)
end

