-- oink.industries
-- lua source: addons/floridarp_banque/lua/autorun/floridarp_banque.lua
-- Florida RP: Coffre de banque v1.0. Server autorun. Independent of Vehicle Extras.
if SERVER then AddCSLuaFile() end
local STATION=false
local CLASS="floridarp_bank_vault"
local PREFIX="floridarp_bank_"
local TITLE="Coffre de banque"
local NET=PREFIX.."Info"
local KEY=PREFIX.."Active"
local ENT={Type="anim",Base="base_anim",PrintName=TITLE,Category="Florida RP",Spawnable=false,AdminSpawnable=false}
local models = STATION and {"models/props_c17/cashregister01a.mdl","models/props_lab/reciever01b.mdl","models/props_c17/consolebox01a.mdl"}
    or {"models/props_wasteland/controlroom_storagecloset001a.mdl","models/props_c17/Lockers001a.mdl","models/props_c17/furnituredresser001a.mdl"}
local function validPlayer(p) return IsValid(p) and p:IsPlayer() end
local function fmt(n) return string.format("%d $",math.floor(n or 0)) end
if SERVER then
    util.AddNetworkString(NET)
    local duration=CreateConVar(PREFIX.."duration",STATION and "20" or "35",FCVAR_ARCHIVE,"Duree du braquage (secondes)",5,300)
    local cooldown=CreateConVar(PREFIX.."cooldown",STATION and "600" or "1200",FCVAR_ARCHIVE,"Delai entre braquages (secondes)",0,86400)
    local minPolice=CreateConVar(PREFIX.."police", "2",FCVAR_ARCHIVE,"Policiers connectes minimum",0,64)
    local reward=CreateConVar(PREFIX.."reward",STATION and "10000" or "15000",FCVAR_ARCHIVE,STATION and "Butin maximum par braquage" or "Butin du coffre",1,10000000)
    local MAX=1000000000
    local DIR=STATION and "floridarp_station_cash" or "floridarp_bank"
    local FILE=DIR.."/"..game.GetMap()..".json"
    local data={version=1,balance=0,total=0,sales=0,nextAt=0}
    local blocked=false
    local active,registered
    local useDelay=setmetatable({},{__mode="k"})
    local function finite(n) return type(n)=="number" and n==n and math.abs(n)<1e12 end
    local function number(n,lo,hi) return finite(n) and math.floor(math.Clamp(n,lo,hi)) or nil end
    local function validPlace(p)
        return type(p)=="table" and finite(p.x) and finite(p.y) and finite(p.z) and finite(p.yaw)
            and math.abs(p.x)<65536 and math.abs(p.y)<65536 and math.abs(p.z)<65536 and math.abs(p.yaw)<=360
    end
    if file.Exists(FILE,"DATA") then
        local d=util.JSONToTable(file.Read(FILE,"DATA") or "")
        if type(d)~="table" or d.version~=1 or not number(d.balance,0,MAX) or not number(d.total,0,MAX)
            or not number(d.sales,0,MAX) or not number(d.nextAt,0,9007199254) or (d.place and not validPlace(d.place)) then
            blocked=true;print("["..TITLE.."] Sauvegarde invalide ; fonctions monetaires bloquees.")
        else
            data={version=1,balance=number(d.balance,0,MAX),total=number(d.total,0,MAX),
                sales=number(d.sales,0,MAX),nextAt=number(d.nextAt,0,9007199254),place=d.place}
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
    local function employee(p)
        if not validPlayer(p) then return false end
        local command=string.lower(tostring(job(p).command or ""))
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
        if IsValid(e) then e:SetNWInt(PREFIX.."Cooldown",math.max(0,data.nextAt-os.time())) end
    end
    local function available()
        return STATION and math.min(data.balance,reward:GetInt()) or reward:GetInt()
    end
    local function stop(reason)
        local a=active;if not a then return end
        active=nil
        if IsValid(a.entity) then
            a.entity:SetNWBool(PREFIX.."Busy",false)
            a.entity:SetNWFloat(PREFIX.."Finish",0)
        end
        if validPlayer(a.ply) then
            a.ply:SetNWEntity(KEY,NULL)
            if reason then tell(a.ply,reason) end
        end
    end
    local function abort(reason)
        if not active then return end
        stop(reason or "Braquage interrompu.")
        data.nextAt=os.time()+60
        save();status(registered)
    end
    local function start(p,e)
        if blocked then tell(p,"Service indisponible : sauvegarde a verifier.");return end
        if not wallet(p) or not near(p,e) then return end
        if police(p) then tell(p,"Les forces de l'ordre ne peuvent pas braquer.");return end
        if STATION and employee(p) then tell(p,"Tu ne peux pas braquer ta propre caisse.");return end
        if active then tell(p,"Braquage deja en cours.");return end
        if os.time()<data.nextAt then tell(p,"Disponible dans "..(data.nextAt-os.time()).." s.");return end
        if countPolice()<minPolice:GetInt() then tell(p,"Il faut au moins "..minPolice:GetInt().." policiers connectes.");return end
        local prize=available()
        if prize<=0 then tell(p,"La caisse est vide.");return end
        -- Ecrire la reserve de cooldown avant toute action, y compris si le serveur s'arrete.
        local old=data.nextAt
        data.nextAt=os.time()+duration:GetInt()+60
        if not save() then data.nextAt=old;tell(p,"Sauvegarde impossible.");return end
        local now=CurTime()
        active={entity=e,ply=p,start=now,finish=now+duration:GetInt(),prize=prize,team=p:Team()}
        e:SetNWBool(PREFIX.."Busy",true)
        e:SetNWFloat(PREFIX.."Start",now)
        e:SetNWFloat(PREFIX.."Finish",active.finish)
        p:SetNWEntity(KEY,e)
        status(e)
        tell(p,"Braquage en cours. Reste devant le "..(STATION and "registre" or "coffre")..".")
        alert(STATION and "Braquage de la station-service en cours !" or "Braquage de banque en cours !")
    end
    local function finish()
        local a=active;if not a then return end
        local p=a.ply
        if not near(p,a.entity) or not wallet(p) then abort();return end
        local prize=STATION and math.min(a.prize,data.balance) or a.prize
        local oldBalance,oldTime=data.balance,data.nextAt
        if STATION then data.balance=data.balance-prize end
        data.nextAt=os.time()+cooldown:GetInt()
        -- Etat durable avant paiement, afin qu'un redemarrage ne double pas le butin.
        if not save() then
            data.balance,data.nextAt=oldBalance,oldTime
            stop("Paiement suspendu : sauvegarde impossible.");return
        end
        stop()
        local ok,err=pcall(p.addMoney,p,prize)
        if not ok then
            -- Ne pas retenter automatiquement : le wallet a pu etre modifie avant l'erreur.
            print("["..TITLE.."] Erreur paiement "..tostring(err));tell(p,"Erreur de paiement : contacte le staff.");return
        end
        status(registered)
        tell(p,"Braquage reussi ! Butin : "..fmt(prize))
        alert(STATION and "La caisse de la station-service vient d'etre braquee." or "Le coffre de la banque vient d'etre braque.")
    end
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
        if self~=registered or not near(p,self) then return end
        if (useDelay[p] or 0)>CurTime() then return end
        useDelay[p]=CurTime()+1
        if STATION and (employee(p) or (p:IsAdmin() and not p:KeyDown(IN_WALK))) then
            net.Start(NET)
            net.WriteUInt(data.balance,32)
            net.WriteUInt(data.total,32)
            net.WriteUInt(data.sales,32)
            net.Send(p)
            return
        end
        start(p,self)
    end
    function ENT:OnRemove()
        if active and active.entity==self then abort("Coffre retire : braquage annule.") end
        if registered==self then registered=nil end
    end
    function ENT:OnTakeDamage() end
    scripted_ents.Register(ENT,CLASS)
    local function spawnAt(p)
        if not validPlace(p) then return end
        local e=ents.Create(CLASS)
        if not IsValid(e) then return end
        e:SetPos(Vector(p.x,p.y,p.z))
        e:SetAngles(Angle(0,p.yaw,0))
        e:Spawn();e:Activate()
        return e
    end
    local function restore()
        if not IsValid(registered) and data.place and not blocked then
            registered=spawnAt(data.place)
        end
    end
    hook.Add("InitPostEntity",PREFIX.."Restore",restore)
    hook.Add("PostCleanupMap",PREFIX.."Cleanup",function() timer.Simple(0.5,restore) end)
    timer.Simple(2,restore)
    timer.Create(PREFIX.."Tick",0.25,0,function()
        if active then
            local a=active
            if not near(a.ply,a.entity) or a.ply:Team()~=a.team or police(a.ply)
                or (STATION and employee(a.ply)) or (type(a.ply.isArrested)=="function" and a.ply:isArrested()) then
                abort("Braquage annule : reste en vie, libre et pres du coffre.")
            elseif CurTime()>=a.finish then finish() end
        end
        if IsValid(registered) and (registered._floridaStatus or 0)<CurTime() then
            registered._floridaStatus=CurTime()+1;status(registered)
        end
    end)
    hook.Add("PlayerDisconnected",PREFIX.."Leave",function(p)
        if active and active.ply==p then abort("Braquage annule.") end
        useDelay[p]=nil
    end)
    hook.Add("PlayerDeath",PREFIX.."Death",function(p) if active and active.ply==p then abort("Braquage annule.") end end)
    -- Entite protegee du physgun, du Toolgun, des duplications et de la gravite.
    hook.Add("PhysgunPickup",PREFIX.."Physgun",function(_,e) if IsValid(e) and e:GetClass()==CLASS then return false end end)
    hook.Add("GravGunPickupAllowed",PREFIX.."Gravgun",function(_,e) if IsValid(e) and e:GetClass()==CLASS then return false end end)
    hook.Add("CanTool",PREFIX.."Tool",function(_,tr) if IsValid(tr.Entity) and tr.Entity:GetClass()==CLASS then return false end end)
    hook.Add("CanProperty",PREFIX.."Property",function(_,_,e) if IsValid(e) and e:GetClass()==CLASS then return false end end)
    local command=STATION and "florida_caisse" or "florida_banque"
    concommand.Add(command.."_placer",function(p)
        if not validPlayer(p) or not p:IsSuperAdmin() then return end
        if blocked or active then tell(p,"Placement indisponible.");return end
        local tr=p:GetEyeTrace()
        if not tr.HitWorld or tr.HitSky or tr.HitNormal.z<0.7 or p:EyePos():DistToSqr(tr.HitPos)>300*300 then
            tell(p,"Vise le sol de la map, a moins de 300 unites.");return
        end
        local place={x=tr.HitPos.x,y=tr.HitPos.y,z=tr.HitPos.z+10,yaw=p:EyeAngles().y}
        local e=spawnAt(place)
        if not IsValid(e) then tell(p,"Creation impossible.");return end
        place.z=tr.HitPos.z-e:OBBMins().z+2
        local pos=Vector(place.x,place.y,place.z)
        e:SetPos(pos)
        local mins,maxs=e:WorldSpaceAABB()
        local hull=util.TraceHull({start=pos,endpos=pos,mins=mins-pos,maxs=maxs-pos,filter={e,p,registered},mask=MASK_SOLID})
        if hull.StartSolid or hull.AllSolid then e:Remove();tell(p,"Emplacement encombre : vise un sol degage.");return end
        local old=data.place;data.place=place
        if not save() then data.place=old;e:Remove();tell(p,"Sauvegarde impossible.");return end
        if IsValid(registered) then registered:Remove() end
        registered=e
        tell(p,"Emplacement enregistre. Il reviendra automatiquement au redemarrage.")
    end)
    concommand.Add(command.."_supprimer",function(p)
        if not validPlayer(p) or not p:IsSuperAdmin() then return end
        if active or blocked then tell(p,"Suppression indisponible.");return end
        local old=data.place;data.place=nil
        if not save() then data.place=old;return end
        if IsValid(registered) then registered:Remove() end
        tell(p,"Emplacement supprime. Solde et cooldown conserves.")
    end)
    if STATION then
        -- Appel uniquement depuis la transaction Fuel validee, apres debit et commission.
        -- Pas de message reseau client ni de commande de credit.
        FloridaRPStationCash = {Credit=function(gross,share)
            if blocked or not finite(gross) or not finite(share) or gross<=0 or gross>10000000
                or share<0 or share>gross or gross~=math.floor(gross) or share~=math.floor(share) then return false end
            local oldBalance,oldTotal,oldSales=data.balance,data.total,data.sales
            data.balance=math.min(MAX,data.balance+gross-share)
            data.total=math.min(MAX,data.total+gross)
            data.sales=math.min(MAX,data.sales+1)
            if not save() then data.balance,data.total,data.sales=oldBalance,oldTotal,oldSales;return false end
            return true
        end}
    end
    print("[FloridaRP] "..TITLE.." v1.0 charge.")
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
        local w,h=330,active and 90 or 65
        local x,y=(ScrW()-w)/2,ScrH()*0.72
        draw.RoundedBox(8,x,y,w,h,Color(17,24,34,235))
        draw.SimpleText(TITLE,PREFIX.."Title",x+w/2,y+8,Color(245,248,255),TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP)
        if active then
            local start=e:GetNWFloat(PREFIX.."Start",0);local finish=e:GetNWFloat(PREFIX.."Finish",1)
            local progress=math.Clamp((CurTime()-start)/math.max(0.01,finish-start),0,1)
            draw.SimpleText("Braquage : "..math.max(0,math.ceil(finish-CurTime())).." s",PREFIX.."Body",x+w/2,y+34,accent,TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP)
            draw.RoundedBox(4,x+14,y+64,w-28,10,Color(61,72,86))
            draw.RoundedBox(4,x+14,y+64,(w-28)*progress,10,accent)
        else
            local left=e:GetNWInt(PREFIX.."Cooldown",0)
            local text=e:GetNWBool(PREFIX.."Busy") and "Braquage en cours" or (left>0 and ("Braquage indisponible : "..left.." s") or "[E] Interagir")
            if STATION then text="[E] Caisse / interaction" end
            draw.SimpleText(text,PREFIX.."Body",x+w/2,y+37,accent,TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP)
        end
    end)
    if STATION then
        local window
        net.Receive(NET,function()
            local balance,total,sales=net.ReadUInt(32),net.ReadUInt(32),net.ReadUInt(32)
            if IsValid(window) then window:Remove() end
            window=vgui.Create("DFrame")
            window:SetSize(380,200);window:Center();window:SetTitle("Florida RP - Caisse station-service");window:MakePopup()
            for _,line in ipairs({"Solde de caisse : "..fmt(balance),"Chiffre d'affaires : "..fmt(total),"Ravitaillements payes : "..sales,"Les commissions restent personnelles."}) do
                local l=vgui.Create("DLabel",window);l:Dock(TOP);l:DockMargin(12,5,12,0);l:SetTall(28);l:SetFont(PREFIX.."Body");l:SetText(line)
            end
        end)
    end
end

