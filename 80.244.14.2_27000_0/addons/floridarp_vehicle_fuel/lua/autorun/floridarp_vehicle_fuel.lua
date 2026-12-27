-- oink.industries
-- lua source: addons/floridarp_vehicle_fuel/lua/autorun/floridarp_vehicle_fuel.lua
-- FloridaRP Vehicle Fuel v1.2 - indépendant de Vehicle Manager / Extras.
local P = "FloridaRP_Fuel_"
local FUEL, CAP, DRY = P .. "Litres100", P .. "Capacity", P .. "Dry"
local WRECK = "FloridaRP_Extras_Wreck"
local PARENT = "FloridaRP_Extras_Parent"
local TOOL = "weapon_floridarp_fuel"
local MENU = P .. "Menu"
local REQUEST = P .. "Request"
local OFFER = P .. "Offer"
local DECISION = P .. "Decision"
local openFuelMenu

local function supported(v)
    if not IsValid(v) or not v:IsVehicle() then return false end
    local c = v:GetClass()
    return c == "prop_vehicle_jeep" or c == "prop_vehicle_jeep_old"
end

local function root(v)
    if supported(v) then return v end
    if IsValid(v) then
        local parent = v:GetNWEntity(PARENT)
        if supported(parent) then return parent end
    end
end

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString(MENU)
    util.AddNetworkString(REQUEST)
    util.AddNetworkString(OFFER)
    util.AddNetworkString(DECISION)
    local enabled = CreateConVar("floridarp_fuel_enabled", "1", FCVAR_ARCHIVE, "Activer le carburant", 0, 1)
    local capacity = CreateConVar("floridarp_fuel_capacity", "60", FCVAR_ARCHIVE, "Reservoir en litres (nouveaux vehicules)", 5, 200)
    local spawnFull = CreateConVar("floridarp_fuel_spawn_full", "1", FCVAR_ARCHIVE, "Nouveaux vehicules reservoir plein", 0, 1)
    local initial = CreateConVar("floridarp_fuel_initial", "60", FCVAR_ARCHIVE, "Litres au premier spawn", 0, 200)
    local consumption = CreateConVar("floridarp_fuel_consumption", "40", FCVAR_ARCHIVE, "Litres aux 100 km", 1, 100)
    local idle = CreateConVar("floridarp_fuel_idle", "3", FCVAR_ARCHIVE, "Litres par heure au ralenti", 0, 20)
    local price = CreateConVar("floridarp_fuel_price", "5", FCVAR_ARCHIVE, "Prix entier par litre", 1, 10000)
    local commission = CreateConVar("floridarp_fuel_commission", "30", FCVAR_ARCHIVE, "Commission pompiste en pourcentage", 0, 100)
    local states, offers, cooldown, drafts = {}, {}, {}, {}
    local serial = 0
    local refreshTool
    local toolRetry, toolError = {}, {}
    local function ticket()
        serial = (serial % 4294967295) + 1
        return serial
    end
    local function tell(p, s)
        if IsValid(p) and p:IsPlayer() then p:ChatPrint("[Florida RP - Essence] " .. s) end
    end
    local function sync(v, s)
        local amount = math.floor(s.fuel * 100 + 0.00001)
        local dry = s.fuel <= 0.00001
        if s.sentCap ~= s.cap then v:SetNWInt(CAP, s.cap); s.sentCap = s.cap end
        if s.sentFuel ~= amount then v:SetNWInt(FUEL, amount); s.sentFuel = amount end
        if s.sentDry ~= dry then v:SetNWBool(DRY, dry); s.sentDry = dry end
    end
    local function track(v)
        if not supported(v) then return end
        if type(v.IsValidVehicle) == "function" and not v:IsValidVehicle() then return end
        if states[v] then return states[v] end
        local cap = math.Clamp(capacity:GetInt(), 5, 200)
        local s = {cap = cap, fuel = spawnFull:GetBool() and cap or math.Clamp(initial:GetFloat(), 0, cap), last = CurTime()}
        states[v] = s
        sync(v, s)
        return s
    end
    local function wreck(v) return v:GetNWBool(WRECK, false) end
    local function moving(v)
        return v:GetVelocity():Length() > 25
    end
    local function stopForFuel(v, s)
        -- Jamais EnableEngine/SetMaxThrottle/SetVehicleParams.
        -- On mémorise uniquement un moteur effectivement arrêté par NOUS.
        if wreck(v) or not v:IsEngineEnabled() then return end
        if v:IsEngineStarted() then
            local ok = pcall(v.StartEngine, v, false)
            if ok then s.stoppedByFuel = true end
        end
    end
    local function resumeForFuel(v, s)
        if not s.stoppedByFuel then return end
        if wreck(v) or not v:IsEngineEnabled() then s.stoppedByFuel = nil; return end
        if not IsValid(v:GetDriver()) then return end
        if not v:IsEngineStarted() then
            local ok = pcall(v.StartEngine, v, true)
            if not ok then return end
        end
        s.stoppedByFuel = nil
    end
    local function tickCar(v, s, now)
        local dt = math.Clamp(now - s.last, 0, 3)
        s.last = now
        if not enabled:GetBool() then resumeForFuel(v, s); return end
        if wreck(v) then s.stoppedByFuel = nil; return end
        if s.fuel > 0.00001 and IsValid(v:GetDriver()) and v:IsEngineStarted() and v:IsEngineEnabled() then
            local mph = math.abs(v:GetSpeed())
            if mph ~= mph or mph == math.huge then mph = 0 end
            local kmh = math.min(mph * 1.609344, 500)
            local used = (kmh * consumption:GetFloat() / 100 + idle:GetFloat()) * dt / 3600
            s.fuel = math.max(0, s.fuel - used)
        end
        if s.fuel <= 0.00001 then
            s.fuel = 0
            stopForFuel(v, s)
            if not s.warned and IsValid(v:GetDriver()) then
                tell(v:GetDriver(), "Panne seche ! Contactez un pompiste.")
                s.warned = true
            end
        else
            s.warned = nil
            resumeForFuel(v, s)
        end
        sync(v, s)
    end

    hook.Add("PlayerEnteredVehicle", P .. "Enter", function(p, v)
        if not supported(v) then return end
        local s = track(v)
        if s then
            s.last = CurTime()
            if enabled:GetBool() then
                if s.fuel <= 0.00001 then s.warned = nil; stopForFuel(v, s)
                else resumeForFuel(v, s) end
            end
        end
    end)
    hook.Add("EntityRemoved", P .. "Removal", function(v)
        states[v] = nil
        for worker, draft in pairs(drafts) do if draft.car == v then drafts[worker] = nil end end
        -- ACD peut supprimer le véhicule en le rangeant. Aucun veto ni remplacement.
        for customer, q in pairs(offers) do
            if q.car == v then offers[customer] = nil; tell(customer, "Offre annulee : vehicule range ou retire.") end
        end
    end)
    hook.Add("PlayerDisconnected", P .. "Disconnect", function(p)
        cooldown[p] = nil
        toolRetry[p] = nil
        toolError[p] = nil
        drafts[p] = nil
        for worker, draft in pairs(drafts) do if draft.customer == p then drafts[worker] = nil end end
        offers[p] = nil
        for customer, q in pairs(offers) do if q.worker == p then offers[customer] = nil end end
    end)
    timer.Create(P .. "Update", 1, 0, function()
        local now = CurTime()
        SetGlobalBool(P .. "Enabled", enabled:GetBool())
        -- Rattrapage pour les voitures déjà en circulation au chargement du script.
        for _, p in ipairs(player.GetAll()) do
            if p:InVehicle() then track(p:GetVehicle()) end
            if refreshTool then refreshTool(p) end
        end
        for v, s in pairs(states) do
            if supported(v) then tickCar(v, s, now) else states[v] = nil end
        end
        for worker, draft in pairs(drafts) do
            if not IsValid(worker) or not IsValid(draft.customer) or not supported(draft.car) or now >= draft.expires then drafts[worker] = nil end
        end
        for customer, q in pairs(offers) do
            if not IsValid(customer) or not IsValid(q.worker) or not supported(q.car) or now >= q.expires then
                offers[customer] = nil
            end
        end
    end)
    hook.Add("StartCommand", P .. "DryGuard", function(p, cmd)
        if not enabled:GetBool() or not p:InVehicle() then return end
        local v = p:GetVehicle()
        local s = states[v]
        if s and s.fuel <= 0.00001 then
            cmd:RemoveKey(IN_FORWARD)
            cmd:RemoveKey(IN_BACK)
            cmd:RemoveKey(IN_SPEED)
            cmd:SetForwardMove(0)
        end
        -- Pas de return non-nil : les garde-fous de VM et Extras continuent.
    end)

    local function jobCommand(p)
        local job
        if type(p.getJobTable) == "function" then
            local ok, result = pcall(p.getJobTable,p)
            if ok then job=result end
        end
        if type(job)~="table" and type(RPExtraTeams)=="table" then job=RPExtraTeams[p:Team()] end
        return type(job)=="table" and string.lower(tostring(job.command or "")) or ""
    end
    local function isWorker(p)
        if not IsValid(p) or not p:IsPlayer() or not p:Alive() then return false end
        local team, command = p:Team(), jobCommand(p)
        if (TEAM_POMPISTE ~= nil and team == TEAM_POMPISTE) or command=="pompiste" then return true end
        if (TEAM_DIRECTEUR_STATION ~= nil and team == TEAM_DIRECTEUR_STATION) or command=="directeurstation" then
            local group = string.lower(p:GetUserGroup() or "")
            return group == "vip" or p:IsAdmin()
        end
        return false
    end
    refreshTool = function(p)
        if not IsValid(p) or not p:IsPlayer() then return end
        if enabled:GetBool() and isWorker(p) then
            if p:HasWeapon(TOOL) then toolError[p]=nil;toolRetry[p]=nil;return end
            if (toolRetry[p] or 0)>CurTime() then return end
            toolRetry[p]=CurTime()+5
            local issue
            if not weapons.GetStored(TOOL) then
                issue="SWEP non enregistre : verifier lua/weapons/weapon_floridarp_fuel/shared.lua"
            else
                local ok,err=pcall(p.Give,p,TOOL,true)
                if not ok then issue="Give : "..tostring(err)
                elseif not p:HasWeapon(TOOL) then issue="Give refuse : verifier les restrictions d'armes des addons / DarkRP" end
            end
            if issue and toolError[p]~=issue then
                toolError[p]=issue
                print("[FloridaRP Fuel] "..p:Nick().." : "..issue)
            end
        else
            toolRetry[p]=nil
            toolError[p]=nil
            if p:HasWeapon(TOOL) then p:StripWeapon(TOOL) end
            drafts[p]=nil
        end
    end
    local function scheduleTool(p)
        toolRetry[p]=nil
        toolError[p]=nil
        timer.Simple(0.5,function() if IsValid(p) then refreshTool(p) end end)
        timer.Simple(2,function() if IsValid(p) then refreshTool(p) end end)
    end
    hook.Add("PlayerSpawn", P .. "ToolSpawn", scheduleTool)
    hook.Add("OnPlayerChangedTeam", P .. "ToolTeam", function(p)
        drafts[p]=nil
        scheduleTool(p)
    end)
    concommand.Add("florida_essence_diagnostic",function(p)
        if not IsValid(p) or not p:IsPlayer() then return end
        if isWorker(p) then toolRetry[p]=nil;refreshTool(p) end
        tell(p,"Metier="..jobCommand(p).." | Team="..p:Team().." | autorise="..tostring(isWorker(p))..
            " | SWEP="..tostring(weapons.GetStored(TOOL)~=nil).." | inventaire="..tostring(p:HasWeapon(TOOL))..
            " | actif="..tostring(enabled:GetBool()))
        if toolError[p] then tell(p,toolError[p]) end
    end)
    hook.Add("PlayerCanPickupWeapon", P .. "ToolPickup", function(p, weapon)
        if IsValid(weapon) and weapon:GetClass() == TOOL and (not enabled:GetBool() or not isWorker(p)) then return false end
    end)
    hook.Add("canDropWeapon", P .. "ToolDrop", function(p, weapon)
        if IsValid(weapon) and weapon:GetClass() == TOOL then return false end
    end)
    local function holdingTool(p)
        local weapon = p:GetActiveWeapon()
        return IsValid(weapon) and weapon:GetClass() == TOOL
    end
    local function nearCar(p, v)
        return p:GetPos():DistToSqr(v:WorldSpaceCenter()) <= 200 * 200
    end
    local function visible(p, v, customer)
        local tr = util.TraceLine({start = p:EyePos(), endpos = v:WorldSpaceCenter(), filter = p})
        return not tr.Hit or root(tr.Entity) == v or tr.Entity == customer
    end
    local function eligible(worker, customer, v)
        if not enabled:GetBool() then return false, "Carburant desactive." end
        if not isWorker(worker) or worker:InVehicle() then return false, "Le pompiste doit etre a pied et en service." end
        if not supported(v) or not IsValid(customer) or not customer:IsPlayer() or not customer:Alive() or customer == worker
            or customer:GetVehicle() ~= v or v:GetDriver() ~= customer then
            return false, "Le client doit rester au volant."
        end
        if wreck(v) then return false, "Vehicule detruit : reparation obligatoire." end
        if moving(v) then return false, "Le vehicule doit etre a l'arret." end
        if not nearCar(worker, v) or not visible(worker, v, customer) then return false, "Approchez-vous du vehicule." end
        if type(customer.canAfford) ~= "function" or type(customer.addMoney) ~= "function" or type(worker.addMoney) ~= "function" then
            return false, "Economie DarkRP indisponible."
        end
        return true
    end
    local function throttle(p)
        if not IsValid(p) or (cooldown[p] or 0) > CurTime() then return false end
        cooldown[p] = CurTime() + 1
        return true
    end
    local function quote(worker, arg, draft)
        if not throttle(worker) then return end
        if not isWorker(worker) then tell(worker, "Reserve au pompiste ou au directeur VIP en service."); return end
        local n = tonumber(arg)
        if not n or n ~= n or n < 1 or n > 200 or n ~= math.floor(n) then tell(worker, "Usage : /essence 20 (litres entiers de 1 a 200)."); return end
        local v, customer
        if draft then
            v, customer = draft.car, draft.customer
            if not holdingTool(worker) or not supported(v) or v:GetDriver() ~= customer then tell(worker, "Offre annulee : cible modifiee."); return end
            if draft.unitPrice ~= price:GetInt() then tell(worker, "Le prix a change. Ouvrez un nouveau menu."); return end
            if n > draft.maximum then return end
        else
            v = root(worker:GetEyeTrace().Entity)
            if not supported(v) then tell(worker, "Visez une voiture avec un conducteur."); return end
            customer = v:GetDriver()
        end
        local ok, err = eligible(worker, customer, v)
        if not ok then tell(worker, err); return end
        local s = track(v)
        if not s then return end
        local free = math.floor(s.cap - s.fuel + 0.00001)
        if draft and n > free then tell(worker, "Le reservoir a change. Ouvrez un nouveau menu."); return end
        local litres = math.min(n, free)
        if litres < 1 then tell(worker, "Reservoir plein (moins d'un litre libre)."); return end
        local current = offers[customer]
        if current and current.expires > CurTime() then tell(worker, "Ce client a deja une offre en attente."); return end
        for _, existing in pairs(offers) do
            if existing.worker == worker and existing.expires > CurTime() then tell(worker, "Vous avez deja une offre en attente."); return end
        end
        local cost = litres * price:GetInt()
        local share = math.floor(cost * commission:GetInt() / 100)
        local id = ticket()
        offers[customer] = {id = id, worker = worker, car = v, litres = litres, cost = cost, share = share, expires = CurTime() + 30}
        net.Start(OFFER)
            net.WriteUInt(id, 32)
            net.WriteUInt(litres, 8)
            net.WriteUInt(cost, 32)
            net.WriteString(worker:Nick())
        net.Send(customer)
        tell(worker, "Offre envoyee : " .. litres .. " L pour $" .. cost .. " (30 secondes).")
        tell(customer, worker:Nick() .. " propose " .. litres .. " L pour $" .. cost .. ". Repondez dans la fenetre (30 s).")
    end
    local function accept(customer, id)
        local q = offers[customer]
        if id ~= nil then
            if not q or q.id ~= id then return end
        elseif not throttle(customer) then return end
        offers[customer] = nil -- Une seule transaction, même si le client répète la commande.
        if not q or q.expires <= CurTime() then tell(customer, "Aucune offre valide."); return end
        local ok, err = eligible(q.worker, customer, q.car)
        if not ok then tell(customer, err); tell(q.worker, "Offre annulee : " .. err); return end
        local s = states[q.car]
        if not s or s.cap - s.fuel + 0.00001 < q.litres then tell(customer, "Reservoir modifie, demandez une nouvelle offre."); return end
        if not customer:canAfford(q.cost) then tell(customer, "Fonds insuffisants."); tell(q.worker, "Le client ne peut pas payer."); return end
        -- Tous les montants sont fixés côté serveur. Les commandes client ne donnent aucun argent directement.
        customer:addMoney(-q.cost)
        if q.share > 0 then q.worker:addMoney(q.share) end
        s.fuel = math.min(s.cap, s.fuel + q.litres)
        sync(q.car, s)
        resumeForFuel(q.car, s)
        tell(customer, q.litres .. " L ajoutes. Paiement : $" .. q.cost .. ".")
        tell(q.worker, "Ravitaillement effectue. Commission : $" .. q.share .. ".")
    end
    local function refuse(p, id)
        local q = offers[p]
        if id ~= nil and (not q or q.id ~= id) then return end
        offers[p] = nil
        if q then tell(q.worker, "Le client a refuse l'offre."); tell(p, "Offre refusee.") end
    end
    openFuelMenu = function(worker)
        if not IsValid(worker) or not holdingTool(worker) or not throttle(worker) then return end
        if not isWorker(worker) then tell(worker, "Outil reserve au personnel de la station."); return end
        local v = root(worker:GetEyeTrace().Entity)
        if not supported(v) then tell(worker, "Visez une voiture avec un conducteur."); return end
        local customer = v:GetDriver()
        local ok, err = eligible(worker, customer, v)
        if not ok then tell(worker, err); return end
        local s = track(v)
        if not s then return end
        local maximum = math.floor(s.cap - s.fuel + 0.00001)
        if maximum < 1 then tell(worker, "Reservoir plein."); return end
        local id = ticket()
        local unitPrice = price:GetInt()
        drafts[worker] = { id = id, car = v, customer = customer, maximum = maximum, unitPrice = unitPrice, expires = CurTime() + 45 }
        net.Start(MENU)
            net.WriteUInt(id, 32)
            net.WriteUInt(maximum, 8)
            net.WriteUInt(s.cap, 8)
            net.WriteUInt(math.floor(s.fuel * 100), 16)
            net.WriteUInt(unitPrice, 16)
            net.WriteString(customer:Nick())
        net.Send(worker)
    end
    FloridaRPVehicleFuel = {OpenMenu = openFuelMenu}
    net.Receive(REQUEST, function(len, worker)
        if len ~= 40 or not IsValid(worker) then return end
        local id, litres = net.ReadUInt(32), net.ReadUInt(8)
        local draft = drafts[worker]
        if not draft or draft.id ~= id then return end
        drafts[worker] = nil -- Une demande maximum par ouverture de menu.
        if draft.expires <= CurTime() or litres < 1 or litres > draft.maximum then return end
        -- La demande provient déjà d'une ouverture limitée et autorisée.
        -- Permettre aussi une validation immédiate (< 1 seconde après ouverture).
        cooldown[worker] = nil
        quote(worker, litres, draft)
    end)
    net.Receive(DECISION, function(len, customer)
        if len ~= 33 or not IsValid(customer) then return end
        local id, yes = net.ReadUInt(32), net.ReadBool()
        if yes then accept(customer, id) else refuse(customer, id) end
    end)
    hook.Add("PlayerSay", P .. "Chat", function(p, text)
        local command, arg = string.lower(text):match("^%s*(/%S+)%s*(.-)%s*$")
        if command == "/essence" then quote(p, arg); return "" end
        if command == "/essenceoui" then accept(p); return "" end
        if command == "/essencenon" then refuse(p); return "" end
    end)
    concommand.Add("florida_essence_offre", function(p, _, args) quote(p, args[1]) end)
    concommand.Add("florida_essence_oui", function(p) accept(p) end)
    concommand.Add("florida_essence_non", function(p) if IsValid(p) then refuse(p) end end)
    concommand.Add("florida_essence_set", function(p, _, args)
        if not IsValid(p) or not p:IsSuperAdmin() then return end
        local v = p:InVehicle() and root(p:GetVehicle()) or root(p:GetEyeTrace().Entity)
        if not supported(v) or not nearCar(p, v) then tell(p, "Visez une voiture proche ou montez dedans."); return end
        local s = track(v)
        local n = tonumber(args[1])
        if not s or not n or n ~= n or n < 0 or n > s.cap then tell(p, "Indiquez un nombre de litres entre 0 et la capacite."); return end
        s.fuel = n
        sync(v, s)
        if enabled:GetBool() then
            if n == 0 then stopForFuel(v, s) else resumeForFuel(v, s) end
        end
        tell(p, "Reservoir : " .. n .. "/" .. s.cap .. " L.")
    end)
    print("[FloridaRP Fuel] v1.2 charge : SWEP distinct, plein au spawn, menus et paiement.")
    return
end

local hud = CreateClientConVar("floridarp_fuel_hud", "1", true, false, "Jauge d'essence", 0, 1)
surface.CreateFont(P .. "Font", {font = "Roboto", size = 17, weight = 600, extended = true})
hook.Add("HUDPaint", P .. "HUD", function()
    local p = LocalPlayer()
    if not GetGlobalBool(P .. "Enabled", true) or not hud:GetBool() or not IsValid(p) or not p:InVehicle() then return end
    local v = root(p:GetVehicle())
    if not supported(v) then return end
    local capacity = v:GetNWInt(CAP, 0)
    if capacity <= 0 then return end
    local fuel = math.Clamp(v:GetNWInt(FUEL, 0) / 100, 0, capacity)
    local ratio = fuel / capacity
    local w, h = 208, 46
    -- Extras occupe les 46 px juste au-dessus.
    local x, y = ScrW() - w - 22, math.floor(ScrH() * 0.22) + 54
    draw.RoundedBox(7, x, y, w, h, Color(17, 24, 34, 220))
    local label = v:GetNWBool(DRY, false) and "Panne sèche" or string.format("Essence : %.1f / %d L", fuel, capacity)
    draw.SimpleText(label, P .. "Font", x + 10, y + 6, Color(245,248,255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.RoundedBox(3, x + 10, y + 32, w - 20, 6, Color(65,75,87))
    draw.RoundedBox(3, x + 10, y + 32, (w - 20) * ratio, 6, Color(230 - 130 * ratio, 65 + 125 * ratio, 75))
end)

-- Interface client. Aucune valeur financière venant du client n'est utilisée.
local workerFrame, customerFrame
local BG = Color(19, 26, 36, 250)
local FG = Color(245, 248, 255)
local MUTED = Color(174, 186, 200)
local ACCENT = Color(32, 132, 98)
local function panel(title, height)
    local f = vgui.Create("DFrame")
    f:SetSize(math.min(410, ScrW() - 24), height)
    f:Center()
    f:SetTitle(title)
    f:SetDraggable(true)
    f:SetDeleteOnClose(true)
    f:MakePopup()
    f.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, BG)
        draw.RoundedBoxEx(10, 0, 0, w, 28, Color(38, 49, 64), true, true, false, false)
    end
    return f
end
local function label(parent, text, height, color, font)
    local l = vgui.Create("DLabel", parent)
    l:Dock(TOP)
    l:DockMargin(12, 4, 12, 0)
    l:SetTall(height)
    l:SetFont(font or (P .. "Font"))
    l:SetTextColor(color or FG)
    l:SetText(text)
    l:SetWrap(true)
    return l
end
local function action(parent, title, tint)
    local b = vgui.Create("DButton", parent)
    b:SetText(title)
    b:SetFont(P .. "Font")
    b:SetTextColor(FG)
    b:SetTall(40)
    b.Paint = function(self, w, h)
        local c = tint
        if self:IsHovered() then c = Color(math.min(255, tint.r + 15), math.min(255, tint.g + 15), math.min(255, tint.b + 15)) end
        draw.RoundedBox(6, 0, 0, w, h, c)
    end
    return b
end
net.Receive(MENU, function()
    local id = net.ReadUInt(32)
    local maximum = net.ReadUInt(8)
    local cap = net.ReadUInt(8)
    local amount = net.ReadUInt(16) / 100
    local unit = net.ReadUInt(16)
    local name = net.ReadString()
    if maximum < 1 or cap < 1 or unit < 1 then return end
    if IsValid(workerFrame) then workerFrame:Remove() end
    local frame = panel("Florida RP | Station-service", 270)
    workerFrame = frame
    label(frame, "Client : " .. name, 32, MUTED)
    label(frame, string.format("Réservoir : %.1f / %d L", amount, cap), 24)
    label(frame, "Prix par litre : " .. unit .. " $", 24, MUTED)
    local quantity = math.min(20, maximum)
    local total
    if maximum > 1 then
        local slider = vgui.Create("DNumSlider", frame)
        slider:Dock(TOP)
        slider:DockMargin(12, 8, 12, 0)
        slider:SetTall(40)
        slider:SetText("Litres")
        if IsValid(slider.Label) then slider.Label:SetTextColor(FG) end
        slider:SetMinMax(1, maximum)
        slider:SetDecimals(0)
        slider:SetValue(quantity)
        slider.OnValueChanged = function(_, value)
            quantity = math.Clamp(math.Round(value), 1, maximum)
            if IsValid(total) then total:SetText("Total : " .. quantity * unit .. " $ · " .. quantity .. " L") end
        end
    else
        label(frame, "Quantité : 1 L (réservoir presque plein)", 48)
    end
    total = label(frame, "Total : " .. quantity * unit .. " $ · " .. quantity .. " L", 26)
    local send = action(frame, "Envoyer la facture", ACCENT)
    send:Dock(BOTTOM)
    send:DockMargin(12, 8, 12, 10)
    send.DoClick = function()
        if frame.sent then return end
        frame.sent = true
        net.Start(REQUEST)
            net.WriteUInt(id, 32)
            net.WriteUInt(quantity, 8)
        net.SendToServer()
        frame:Close()
    end
    local endAt = RealTime() + 45
    frame.Think = function(self) if RealTime() >= endAt then self:Close() end end
end)
net.Receive(OFFER, function()
    local id = net.ReadUInt(32)
    local litres = net.ReadUInt(8)
    local cost = net.ReadUInt(32)
    local name = net.ReadString()
    if IsValid(customerFrame) then customerFrame:Remove() end
    local frame = panel("Florida RP | Facture carburant", 228)
    customerFrame = frame
    frame:SetKeyboardInputEnabled(false)
    label(frame, "Pompiste : " .. name, 34, MUTED)
    label(frame, "Carburant proposé : " .. litres .. " L", 25)
    label(frame, "Montant à payer : " .. cost .. " $", 29)
    local remaining = label(frame, "Offre valable 30 secondes", 26, MUTED)
    local function respond(yes)
        if frame.answered then return end
        frame.answered = true
        net.Start(DECISION)
            net.WriteUInt(id, 32)
            net.WriteBool(yes)
        net.SendToServer()
        frame:Close()
    end
    local buttons = vgui.Create("DPanel", frame)
    buttons:Dock(BOTTOM)
    buttons:DockMargin(12, 0, 12, 10)
    buttons:SetTall(40)
    buttons.Paint = function() end
    local yes = action(buttons, "Accepter", ACCENT)
    yes:Dock(LEFT)
    yes:SetWide(math.floor((frame:GetWide() - 32) / 2))
    yes.DoClick = function() respond(true) end
    local no = action(buttons, "Refuser", Color(127, 51, 57))
    no:Dock(FILL)
    no:DockMargin(8, 0, 0, 0)
    no.DoClick = function() respond(false) end
    frame.OnClose = function()
        if not frame.answered then
            frame.answered = true
            net.Start(DECISION)
                net.WriteUInt(id, 32)
                net.WriteBool(false)
            net.SendToServer()
        end
    end
    local endAt = RealTime() + 30
    frame.Think = function(self)
        local seconds = math.max(0, math.ceil(endAt - RealTime()))
        remaining:SetText("Offre valable encore " .. seconds .. " s")
        if seconds <= 0 then self:Close() end
    end
end)

