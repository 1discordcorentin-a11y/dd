-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_eb15c05596d1.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/client/cl_dealer_menu.lua",[=[
--[[
    Menu joueur du concessionnaire en DHTML (façon Gran Turismo 7).

    - Remplace RCD.MainMenu (seul point d'entrée : net RCD:Main:Client uInt 2, cl_dealer.lua).
    - Protocole net d'origine conservé (uInt 1 achat, 2 sortir, 3 essai, 4 ranger, 5 customisation,
      6 tout ranger, 7 assurance + RCD:BuyWithCoins). Serveur non touché.
    - Fusible : RCD.UseHTMLMenu = false (sh_gt_config.lua) => ancien menu VGUI d'origine.
    - Photos = <img> (options image1/2/3 saisies en admin). Un seul modèle 3D : l'atelier,
      DModelPanel enfant du DHTML, positionné par le JS (gmod.SetStage).
    - Le panel racine est assigné à la globale RCDMainFrame : les handlers d'origine
      (spawn/essai = uInt 5/7) le ferment comme avant, et cl_notify laisse ce menu dessiner
      ses propres notifications (RCD.DrawNotification dans PaintOver).
]]

RCD.HTMLMenu = RCD.HTMLMenu or {}
local M = RCD.HTMLMenu

local tSounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav",
}

local function Num(x, default)
    return tonumber(x) or (default or 0)
end

-- Helpers partagés (sh_gt_config.lua) : valeurs tolérantes + prix Suncoins (exclusif ou converti)
local Truthy, NumLoose = RCD.GTTruthy, RCD.GTNumLoose

local function CleanURL(s)
    s = tostring(s or "")
    if not s:find("^https?://") then return "" end
    local out = s:gsub("[%s\"'<>]", "")
    return out
end

local function VehiclesTable()
    return RCD.ClientTable["vehiclesTable"] or {}
end

local function BoughtTable()
    RCD.ClientTable["vehiclesBought"] = RCD.ClientTable["vehiclesBought"] or {}
    return RCD.ClientTable["vehiclesBought"]
end

--[[ ---------- stats (même logique que l'ancien ReloadInformations, avec cache par classe) ---------- ]]
M.StatsCache = M.StatsCache or {}

local function ResolveVehiclePath(class)
    local vehcPath = (RCD.VehiclesList or {})[class] or {}

    if istable(vehcPath["KeyValues"]) and isstring(vehcPath["KeyValues"]["vehiclescript"]) and file.Exists(vehcPath["KeyValues"]["vehiclescript"], "GAME") then
        local keyValues = file.Read(vehcPath["KeyValues"]["vehiclescript"], "GAME") or ""

        local realExplode = {}
        for _, line in ipairs(string.Explode("\n", keyValues) or {}) do
            local str = line:Trim()
            if str:StartWith('"') or str:StartWith("{") or str:StartWith("}") then
                realExplode[#realExplode + 1] = line:TrimRight()
            end
        end

        vehcPath = util.KeyValuesToTable(table.concat(realExplode, "\n")) or vehcPath
    end

    return vehcPath
end

local function GetStats(v)
    local class = v.class
    if M.StatsCache[class] then return M.StatsCache[class] end

    local addon = (v.options or {})["addon"] or "default"
    local vehcPath = ResolveVehiclePath(class)
    local toKmh = RCD.GetSetting("unitChoose", "string") ~= "mph"

    local out = {}
    for _, s in ipairs(RCD.SettingsSlider[addon] or {}) do
        local ok, val = pcall(s.func, vehcPath)
        local value, max = Num(ok and val or 0), s.max or 100

        -- "maxspeed" des scripts de véhicule Source est en mph
        if s.name == "maxSpeed" and toKmh then
            value, max = value * 1.609344, max * 1.609344
        end

        out[#out + 1] = {
            key = s.name,
            label = RCD.GetSentence(s.name),
            value = math.Round(value),
            max = math.Round(max),
        }
    end

    M.StatsCache[class] = out
    return out
end

--[[ ---------- accès (rang / métier) ---------- ]]
local function AccessInfo(id, v)
    local ply = LocalPlayer()
    if ply:RCDCanAccessVehicle(id) == true then return true, "" end

    local group = RCD.GetVehicleGroupInfo(v.groupId) or {}
    local rankAccess, jobAccess = group["rankAccess"] or {}, group["jobAccess"] or {}

    local parts = {}
    if not rankAccess["*"] and not rankAccess[ply:GetUserGroup()] then
        local t = {}
        for k in pairs(rankAccess) do t[#t + 1] = tostring(k) end
        table.sort(t)
        parts[#parts + 1] = "Rang : " .. (#t > 0 and table.concat(t, ", ") or "?")
    end
    if not jobAccess["*"] and not jobAccess[team.GetName(ply:Team())] then
        local t = {}
        for k in pairs(jobAccess) do t[#t + 1] = tostring(k) end
        table.sort(t)
        parts[#parts + 1] = "Métier : " .. (#t > 0 and table.concat(t, ", ") or "?")
    end

    return false, (#parts > 0 and table.concat(parts, " · ") or "Accès restreint")
end

--[[ ---------- assurance (même calcul que l'ancien reloadInsuranceButton) ---------- ]]
local function InsurancePrice(v)
    local o = v.options or {}

    local pct = RCD.GetSetting("insurancePourcentPrice", "number")
    if Num(o["pourcentInsuranceVehicle"]) ~= 0 then
        pct = Num(o["pourcentInsuranceVehicle"])
    end

    local price = Num(v.price) * pct / 100
    return math.Clamp(price, 0, RCD.GetSetting("maxInsurancePrice", "number"))
end

local function GetCoins()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply.GetSunCoins then return nil end

    local ok, val = pcall(ply.GetSunCoins, ply)
    if not ok then return nil end

    return tonumber(val)
end

--[[ ---------- customisation -> JSON ---------- ]]
local function ColorOut(c)
    if not istable(c) then return nil end
    return { r = math.Round(Num(c.r, 255)), g = math.Round(Num(c.g, 255)), b = math.Round(Num(c.b, 255)) }
end

local function CustomOut(c)
    c = istable(c) and c or {}

    local bg = {}
    for k, v in pairs(c["vehicleBodygroups"] or {}) do
        bg[tostring(k)] = math.Round(Num(v))
    end

    return {
        color = ColorOut(c["vehicleColor"]),
        neon = ColorOut(c["vehicleUnderglow"]),
        skin = math.Round(Num(c["vehicleSkin"])),
        nitro = math.Round(Num(c["vehicleNitro"])),
        bodygroups = bg,
    }
end

--[[ ---------- payload ---------- ]]
local function BuildVehicle(id, v)
    local o = v.options or {}
    local access, reason = AccessInfo(id, v)
    local coinsPrice, exclusive = RCD.GTCoinsPrice(v)
    local coins = (coinsPrice and exclusive) and coinsPrice or nil
    local coinsAlt = (coinsPrice and not exclusive) and coinsPrice or nil

    return {
        id = id,
        name = tostring(v.name or ""),
        class = tostring(v.class or ""),
        groupId = v.groupId,
        price = Num(v.price),
        coins = coins,
        coinsAlt = coinsAlt,
        access = access,
        accessReason = reason,
        cantBuy = o["cantBuyVehicle"] == true,
        canTest = o["canTestVehicle"] == true,
        insurance = InsurancePrice(v),
        brand = tostring(o["brand"] or ""),
        country = tostring(o["country"] or ""),
        year = tostring(o["year"] or ""),
        category = tostring(o["category"] or ""),
        drivetrain = tostring(o["drivetrain"] or ""),
        aspiration = tostring(o["aspiration"] or ""),
        images = { CleanURL(o["image1"]), CleanURL(o["image2"]), CleanURL(o["image3"]) },
        stats = GetStats(v),
        custom = {
            color = o["canChangeColor"] == true,
            neon = o["canChangeUngerglow"] == true,
            skin = o["canChangeSkin"] == true,
            body = o["canChangeBodygroup"] == true,
            nitro = o["canBuyNitro"] == true,
            priceColor = Num(o["priceColor"]),
            priceNeon = Num(o["priceUnderglow"]),
            priceSkin = Num(o["priceSkin"]),
            priceBody = Num(o["priceBodygroup"]),
            priceNitro = Num(o["priceNitro"]),
        },
    }
end

function M.BuildState()
    local ply = LocalPlayer()
    local vehicles = VehiclesTable()

    local owned = {}
    for id, b in pairs(BoughtTable()) do
        if vehicles[id] then
            local c = istable(b) and b["customization"] or {}
            owned[tostring(id)] = {
                insured = c["hasInsurance"] == true,
                spawned = ply:RCDIsVehicleSpawned(id) == true,
                custom = CustomOut(c),
            }
        end
    end

    return {
        money = Num(ply:RCDGetMoney()),
        coins = GetCoins(),
        spawned = table.Count(RCD.ClientTable["vehicleSpawned"] or {}),
        owned = owned,
    }
end

function M.BuildPayload(npc)
    local ply = LocalPlayer()

    local groups, vehicles = {}, {}
    for id, v in pairs(VehiclesTable()) do
        vehicles[#vehicles + 1] = BuildVehicle(id, v)
        groups[tostring(v.groupId)] = RCD.VehicleGroupGetName(v.groupId) or ("Groupe " .. tostring(v.groupId))
    end
    table.sort(vehicles, function(a, b) return a.id < b.id end)

    local maxTable = RCD.GetSetting("maxPlayerVehicles", "table") or {}
    local maxOut = tonumber(maxTable[ply:GetUserGroup()]) or 1
    -- SUNSET 18/12/2026 : VIP à part du grade SAM, même calcul que le serveur (sv_dealer.lua)
    local vipOut = SunsetVIP and tonumber(maxTable[SunsetVIP.Grade(ply) or ""])
    if vipOut and vipOut > maxOut then maxOut = vipOut end

    local currency = RCD.GetSetting("currency", "string")
    local moneyFmt = (currency == "€") and { prefix = "", suffix = " €" } or { prefix = currency, suffix = "" }

    local unit = RCD.GetSetting("unitChoose", "string")

    return {
        logo = (SF4 and SF4.Config and tostring(SF4.Config.LogoImgur or "")) or "",
        npc = (IsValid(npc) and RCD.GetNWVariables("rcd_npc_name", npc)) or "Concessionnaire",
        money = moneyFmt,
        unit = (unit == "mph") and "mph" or "km/h",
        player = {
            name = ply:Nick(),
            job = team.GetName(ply:Team()),
            maxOut = maxOut,
        },
        flags = {
            shop = RCD.GetNWVariables("rcd_npc_disable_shop", npc) ~= true,
            garage = RCD.GetNWVariables("rcd_npc_disable_garage", npc) ~= true,
            insurance = RCD.GetSetting("insuranceModuleActivated", "boolean"),
            testTime = RCD.GetSetting("testTime", "number"),
        },
        rate = tonumber(RCD.GTCoinsRate) or 0,
        store = M.GetStoreURL() ~= nil,
        groups = groups,
        countries = RCD.GTCountries or {},
        vehicles = vehicles,
        state = M.BuildState(),
    }
end

function M.GetStoreURL()
    local url = RCD.GTCoinsStoreURL
    if not isstring(url) or url == "" then
        url = ashop and ashop.Config and ashop.Config.StoreLink or nil
    end
    if not isstring(url) or not url:find("^https?://") then return nil end
    return url
end

--[[ ---------- Lua -> JS (chunké pour la limite de QueueJavascript) ---------- ]]
local function PushJS(sFn, tbl)
    local vHTML = M.vHTML
    if not IsValid(vHTML) then return end

    local sJson = util.TableToJSON(tbl) or "{}"

    vHTML:QueueJavascript("window.__rcdbuf='';")
    for i = 1, #sJson, 4096 do
        local sPart = sJson:sub(i, i + 4095):gsub("\\", "\\\\"):gsub("'", "\\'")
        vHTML:QueueJavascript("window.__rcdbuf+='" .. sPart .. "';")
    end
    vHTML:QueueJavascript("window." .. sFn .. " && " .. sFn .. "(JSON.parse(window.__rcdbuf));")
end

function M.PushState()
    if not IsValid(M.vHTML) then return end
    PushJS("RCD_State", M.BuildState())
end

--[[ ---------- atelier : modèle 3D ---------- ]]
local function RemoveWheels(ent)
    if not IsValid(ent) then return end
    for _, w in ipairs(ent["wheels"] or {}) do
        if IsValid(w) then w:Remove() end
    end
    ent["wheels"] = nil
end

local function DraftToCustom(draft)
    draft = istable(draft) and draft or {}

    local bg = {}
    for k, val in pairs(istable(draft.bodygroups) and draft.bodygroups or {}) do
        local id = tonumber(k)
        if id then bg[id] = math.Round(Num(val)) end
    end

    local color, neon
    if istable(draft.color) then
        color = Color(math.Round(Num(draft.color.r, 255)), math.Round(Num(draft.color.g, 255)), math.Round(Num(draft.color.b, 255)))
    end
    if istable(draft.neon) then
        neon = Color(math.Round(Num(draft.neon.r, 255)), math.Round(Num(draft.neon.g, 255)), math.Round(Num(draft.neon.b, 255)))
    end

    return {
        ["vehicleColor"] = color,
        ["vehicleUnderglow"] = neon,
        ["vehicleSkin"] = math.Clamp(math.Round(Num(draft.skin)), 0, 255),
        ["vehicleNitro"] = math.Clamp(math.Round(Num(draft.nitro)), 0, 3),
        ["vehicleBodygroups"] = bg,
    }
end

function M.ComputePrice(id, draft)
    local v = VehiclesTable()[id]
    if not istable(v) then return 0 end

    local old = (BoughtTable()[id] or {})["customization"] or {}
    local ok, price = pcall(RCD.GetPriceCustomization, v.options or {}, old, DraftToCustom(draft))

    return ok and Num(price) or 0
end

function M.PushAtelierInfo(p, id)
    if not IsValid(p) or not IsValid(p.Entity) then return end
    local ent = p.Entity

    local bgs = {}
    for _, bg in ipairs(ent:GetBodyGroups() or {}) do
        if bg.num > 1 and bg.name ~= "" then
            bgs[#bgs + 1] = { id = bg.id, name = bg.name, num = bg.num }
        end
    end

    PushJS("RCD_AtelierInfo", { id = id, skins = ent:SkinCount() or 1, bodygroups = bgs })
end

function M.ApplyDraft(draft)
    M.lastDraft = draft

    local p = M.vStage
    if not IsValid(p) or not IsValid(p.Entity) then return end

    local ent = p.Entity
    local v = VehiclesTable()[p.rcdId]
    if not istable(v) then return end
    local o = v.options or {}

    draft = istable(draft) and draft or {}

    if istable(draft.color) then
        p.rcdColor = Color(Num(draft.color.r, 255), Num(draft.color.g, 255), Num(draft.color.b, 255))
    elseif istable(o["defaultColor"]) then
        p.rcdColor = Color(Num(o["defaultColor"].r, 255), Num(o["defaultColor"].g, 255), Num(o["defaultColor"].b, 255))
    else
        p.rcdColor = nil
    end

    ent:SetSkin(math.Clamp(math.Round(Num(draft.skin, Num(o["skin"]))), 0, 255))

    -- bodygroups : défaut du véhicule puis choix du joueur
    local defaults = istable(o["defaultBodygroups"]) and o["defaultBodygroups"] or {}
    for _, bg in ipairs(ent:GetBodyGroups() or {}) do
        local def = defaults[bg.id] or defaults[tostring(bg.id)] or 0
        ent:SetBodygroup(bg.id, math.Round(Num(def)))
    end
    for k, val in pairs(istable(draft.bodygroups) and draft.bodygroups or {}) do
        local id = tonumber(k)
        if id then ent:SetBodygroup(id, math.Round(Num(val))) end
    end

    PushJS("RCD_CustomPrice", { price = M.ComputePrice(p.rcdId, draft) })
end

function M.LoadStage(p, id)
    local v = VehiclesTable()[id]
    if not istable(v) then return end
    local o = v.options or {}

    local model = ((RCD.VehiclesList or {})[v.class] or {})["Model"] or ""
    if model == "" then return end

    RemoveWheels(p.Entity)

    -- util.IsValidModel est faux tant que le modèle n'est pas précaché : ne jamais filtrer avec
    util.PrecacheModel(model)
    p:SetModel(model)
    p.rcdId = id
    p.rcdColor = nil

    local ent = p.Entity
    if not IsValid(ent) then return end

    local scale = Num(o["scale"], 1)
    ent:SetModelScale(scale > 0 and scale or 1)
    ent:SetAngles(isangle(o["angle"]) and o["angle"] or Angle(0, 0, 0))

    if o["addon"] == "simfphys" then
        RCD.GenerateWheels(ent, v.class)
    end

    p:FitCamera()
    M.ApplyDraft(M.lastDraft)
    M.PushAtelierInfo(p, id)
end

function M.EnsureStage()
    if IsValid(M.vStage) then return M.vStage end
    if not IsValid(M.vHTML) then return end

    local p = vgui.Create("DModelPanel", M.vHTML)
    p:SetFOV(40)
    p:SetVisible(false)
    p.rcdColor = nil

    function p:LayoutEntity() end

    -- Cadrage : centre des bounds, recul = demi-diagonale / tan(FOV/2) (le FOV des panels 3D
    -- GMod se comporte en horizontal, convention Source), légère plongée, vue 3/4 avant.
    function p:FitCamera()
        local ent = self.Entity
        if not IsValid(ent) then return end

        local mn, mx = ent:GetRenderBounds()
        local scale = ent:GetModelScale() or 1
        local center = ent:LocalToWorld((mn + mx) * 0.5)
        local size = (mx - mn) * scale
        local radius = math.max(size:Length() * 0.5, 10)

        local dist = radius / math.tan(math.rad(self:GetFOV() * 0.5)) * 1.12
        local lookAt = center - Vector(0, 0, size.z * 0.08)

        self:SetCamPos(center + Angle(-14, 35, 0):Forward() * dist)
        self:SetLookAt(lookAt)
    end

    function p:DrawModel()
        local ent = self.Entity
        if not IsValid(ent) then return end

        local c = self.rcdColor
        if c then render.SetColorModulation(c.r / 255, c.g / 255, c.b / 255) end
        ent:DrawModel()
        render.SetColorModulation(1, 1, 1)

        for _, w in ipairs(ent["wheels"] or {}) do
            if IsValid(w) then w:DrawModel() end
        end
    end

    -- rotation à la souris (cliquer-glisser)
    function p:Think()
        local ent = self.Entity
        if not IsValid(ent) then return end

        if self:IsHovered() and input.IsMouseDown(MOUSE_LEFT) then
            local x = gui.MouseX()
            if self.rcdDragX then
                local ang = ent:GetAngles()
                ent:SetAngles(Angle(ang.p, ang.y + (x - self.rcdDragX) * 0.4, ang.r))
                self:FitCamera()
            end
            self.rcdDragX = x
        else
            self.rcdDragX = nil
        end
    end

    -- SUNSET PERF 22/12/2026 : l'OnRemove d'origine (supprime le modele 3D) etait remplace : un modele restait par ouverture
    local fAncienOnRemove = p.OnRemove
    function p:OnRemove()
        RemoveWheels(self.Entity)
        if fAncienOnRemove then fAncienOnRemove(self) end
    end

    M.vStage = p
    return p
end

function M.SetStage(rect)
    if not istable(rect) then
        if IsValid(M.vStage) then M.vStage:SetVisible(false) end
        return
    end

    local id = RCD.ClientTable["vehicleId"]
    if not isnumber(id) or not VehiclesTable()[id] then return end

    local p = M.EnsureStage()
    if not IsValid(p) then return end

    p:SetPos(math.Round(Num(rect.x)), math.Round(Num(rect.y)))
    p:SetSize(math.max(1, math.Round(Num(rect.w))), math.max(1, math.Round(Num(rect.h))))
    p:SetVisible(true)

    if p.rcdId ~= id or not IsValid(p.Entity) then
        M.LoadStage(p, id)
    else
        p:FitCamera()
    end
end

function M.SendCustom(id, draft)
    local c = DraftToCustom(draft)
    local hasColor, hasNeon = istable(c["vehicleColor"]), istable(c["vehicleUnderglow"])

    net.Start("RCD:Main:Client")
        net.WriteUInt(5, 4)
        net.WriteUInt(id, 32)
        net.WriteUInt(c["vehicleSkin"] or 0, 8)
        net.WriteUInt(c["vehicleNitro"] or 0, 2)
        net.WriteBool(hasColor)
        net.WriteColor(hasColor and c["vehicleColor"] or RCD.Colors["white"])
        net.WriteBool(hasNeon)
        net.WriteColor(hasNeon and c["vehicleUnderglow"] or RCD.Colors["white"])
        net.WriteUInt(table.Count(c["vehicleBodygroups"]), 8)
        for k, v in pairs(c["vehicleBodygroups"]) do
            net.WriteUInt(math.Clamp(k, 0, 255), 8)
            net.WriteUInt(math.Clamp(v, 0, 255), 8)
        end
    net.SendToServer()
end

--[[ ---------- ouverture / fermeture ---------- ]]
local function SendMain(uInt, id)
    net.Start("RCD:Main:Client")
        net.WriteUInt(uInt, 4)
        if id then net.WriteUInt(id, 32) end
    net.SendToServer()
end

local function ValidId(id)
    id = tonumber(id)
    if not id or not VehiclesTable()[id] then return nil end
    return id
end

function M.Close()
    local vFrame = M.vFrame
    if not IsValid(vFrame) or vFrame.bClosing then return end
    vFrame.bClosing = true

    if IsValid(M.vStage) then M.vStage:SetVisible(false) end
    if IsValid(M.vHTML) then M.vHTML:QueueJavascript("window.RCD_Close && RCD_Close();") end

    timer.Simple(0.2, function()
        if IsValid(vFrame) then vFrame:Remove() end
    end)
end

function M.Open(npc)
    if IsValid(RCDMainFrame) then RCDMainFrame:Remove() end
    if IsValid(M.vFrame) then M.vFrame:Remove() end

    M.HookNet()

    RCD.ClientTable["customize"] = false
    RCD.ClientTable["npcUsed"] = npc
    RCD.ClientTable["vehicleSpawned"] = RCD.ClientTable["vehicleSpawned"] or {}
    RCD.VehiclesList = RCD.VehiclesList or RCD.GetAllVehicles() or {}

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    function vFrame:Paint() end
    function vFrame:PaintOver()
        RCD.DrawNotification()
    end
    function vFrame:OnKeyCodePressed(iKey)
        if iKey == KEY_ESCAPE then M.Close() end
    end
    function vFrame:OnRemove()
        if IsValid(M.vStage) then M.vStage:Remove() end
        M.vStage, M.vFrame, M.vHTML, M.lastDraft = nil, nil, nil, nil
        RCD.ClientTable["customize"] = false
    end
    -- rafraîchit argent / Suncoins / véhicules sortis dès qu'ils changent
    function vFrame:Think()
        if (self.nextPoll or 0) > CurTime() then return end
        self.nextPoll = CurTime() + 0.5

        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local sig = tostring(ply:RCDGetMoney()) .. "|" .. tostring(GetCoins()) .. "|" .. tostring(table.Count(RCD.ClientTable["vehicleSpawned"] or {}))
        if sig ~= self.lastSig then
            self.lastSig = sig
            M.PushState()
        end
    end

    RCDMainFrame = vFrame
    M.vFrame = vFrame

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    vFrame.vHTML = vHTML
    M.vHTML = vHTML

    -- Bridge JS -> Lua (tout est guardé : les appels peuvent arriver après fermeture)
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
    end)
    vHTML:AddFunction("gmod", "Close", function() M.Close() end)
    vHTML:AddFunction("gmod", "BuySuncoins", function()
        local url = M.GetStoreURL()
        if url then gui.OpenURL(url) end
    end)
    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        if tSounds[sKey] then surface.PlaySound(tSounds[sKey]) end
    end)
    vHTML:AddFunction("gmod", "Select", function(id)
        id = ValidId(id)
        if not id then return end
        RCD.ClientTable["vehicleId"] = id
        RCD.ClientTable["vehicleSelected"] = VehiclesTable()[id]
    end)
    vHTML:AddFunction("gmod", "Buy", function(id)
        id = ValidId(id)
        if not id or BoughtTable()[id] then return end
        net.Start("RCD:Main:Client")
            net.WriteUInt(1, 4)
            net.WriteBool(false)
            net.WriteUInt(id, 32)
        net.SendToServer()
    end)
    vHTML:AddFunction("gmod", "BuyCoins", function(id)
        id = ValidId(id)
        if not id or BoughtTable()[id] then return end
        net.Start("RCD:BuyWithCoins")
            net.WriteUInt(id, 32)
        net.SendToServer()
    end)
    vHTML:AddFunction("gmod", "Spawn", function(id)
        id = ValidId(id)
        if id then SendMain(2, id) end
    end)
    vHTML:AddFunction("gmod", "Test", function(id)
        id = ValidId(id)
        if id then SendMain(3, id) end
    end)
    vHTML:AddFunction("gmod", "Return", function(id)
        id = ValidId(id)
        if id then SendMain(4, id) end
    end)
    vHTML:AddFunction("gmod", "ReturnAll", function()
        SendMain(6)
    end)
    vHTML:AddFunction("gmod", "Insure", function(id)
        id = ValidId(id)
        if id then SendMain(7, id) end
    end)
    vHTML:AddFunction("gmod", "SetStage", function(sJson)
        local rect = (isstring(sJson) and sJson ~= "") and util.JSONToTable(sJson) or nil
        M.SetStage(rect)
    end)
    vHTML:AddFunction("gmod", "Custom", function(sJson)
        M.ApplyDraft(isstring(sJson) and util.JSONToTable(sJson) or {})
    end)
    vHTML:AddFunction("gmod", "ApplyCustom", function(sJson)
        local id = ValidId(RCD.ClientTable["vehicleId"])
        if not id or not BoughtTable()[id] then return end
        M.SendCustom(id, isstring(sJson) and util.JSONToTable(sJson) or {})
    end)

    local sJson = util.TableToJSON(M.BuildPayload(npc)) or "{}"
    sJson = sJson:gsub("</", "<\\/")

    local sHtml = RCD.DealerHTML:gsub("__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)

    -- MakePopup sur le DHTML lui-même : nécessaire pour que la frappe clavier atteigne le CEF
    vHTML:MakePopup()
end

--[[ ---------- branchements sur le code d'origine ---------- ]]

-- Après chaque message RCD:Main:Client traité par cl_dealer.lua (achat, sync customisation,
-- assurance, véhicules sortis...), on renvoie l'état au HTML. Le handler d'origine n'est
-- pas modifié : on l'enveloppe.
function M.HookNet()
    local cur = net.Receivers and net.Receivers["rcd:main:client"]
    if not cur or cur == M.NetWrapper then return end

    M.NetOrig = cur
    M.NetWrapper = function(len, ply)
        M.NetOrig(len, ply)
        if IsValid(M.vFrame) then M.PushState() end
    end
    net.Receive("RCD:Main:Client", M.NetWrapper)
end
M.HookNet()

hook.Add("DarkRPVarChanged", "RCD:HTMLMenu:Money", function(ply, var)
    if ply ~= LocalPlayer() or var ~= "money" then return end
    if IsValid(M.vFrame) then M.PushState() end
end)

-- Override du point d'entrée. RCD.UseHTMLMenu = false => menu VGUI d'origine.
M.OrigMainMenu = M.OrigMainMenu or RCD.MainMenu
function RCD.MainMenu(customize, noAnim, npc)
    -- Client 32 bits : le DHTML plein écran épuise la mémoire -> menu d'origine
    if not RCD.UseHTMLMenu or (SunsetUI and SunsetUI.UseLua()) then
        local r = M.OrigMainMenu(customize, noAnim, npc)
        -- Avertissement "menu 32 bits" (kit SunsetUI)
        if SunsetUI and SunsetUI.UseLua() and SunsetUI.Notice32 and IsValid(RCDMainFrame) then SunsetUI.Notice32(RCDMainFrame) end
        return r
    end

    M.Open(npc or RCD.ClientTable["npcUsed"])
end

--[[ Aide admin : liste en console les véhicules sans photo / avec des infos N/C (commande rcd_gt_missing) ]]
concommand.Add("rcd_gt_missing", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not RCD.AdminRank[ply:GetUserGroup()] then return end

    local list = RCD.AdvancedConfiguration["vehiclesList"] or {}
    local count = 0

    print("[Sunset Auto] Véhicules incomplets :")
    for id, v in SortedPairs(list) do
        local o = istable(v.options) and v.options or {}
        local missing = {}

        if CleanURL(o["image1"]) == "" then missing[#missing + 1] = "photo principale" end
        if CleanURL(o["image2"]) == "" then missing[#missing + 1] = "photo arrière" end
        if CleanURL(o["image3"]) == "" then missing[#missing + 1] = "photo de côté" end
        for _, key in ipairs({ "brand", "country", "year", "category", "drivetrain", "aspiration" }) do
            if tostring(o[key] or "") == "" then missing[#missing + 1] = key end
        end

        if #missing > 0 then
            count = count + 1
            print(("  #%s %s -> %s"):format(tostring(id), tostring(v.name), table.concat(missing, ", ")))
        end
    end
    print(("[Sunset Auto] %d véhicule(s) à compléter."):format(count))
end)

--[[ Diagnostic : affiche en console les options brutes liées aux Suncoins de chaque véhicule (rcd_gt_debug) ]]
concommand.Add("rcd_gt_debug", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not RCD.AdminRank[ply:GetUserGroup()] then return end

    print("[Sunset Auto] Diagnostic Suncoins :")
    for id, v in SortedPairs(RCD.AdvancedConfiguration["vehiclesList"] or {}) do
        local o = istable(v.options) and v.options or {}
        local price = NumLoose(o["coinsPrice"])
        print(("  #%s %s | prix=%s | coinsEnabled=%s (%s) | coinsPrice=%s (%s) | => Suncoins:%s"):format(
            tostring(id), tostring(v.name), tostring(v.price),
            tostring(o["coinsEnabled"]), type(o["coinsEnabled"]),
            tostring(o["coinsPrice"]), type(o["coinsPrice"]),
            (Truthy(o["coinsEnabled"]) and price > 0) and tostring(price) or ("non (conversion : " .. tostring((RCD.GTCoinsPrice(v)) or "-") .. ")")))
    end
end)
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/client/cl_fonts.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

RCD.ScrW, RCD.ScrH = ScrW(), ScrH()

function RCD.LoadFonts()
	surface.CreateFont("RCD:Font:01", {
		font = "Georama Black",
		extended = false,
		size = RCD.ScrH*0.07,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:02", {
		font = "Georama Light",
		extended = false,
		size = RCD.ScrH*0.07,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		italic = true,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:03", {
		font = "Georama Light",
		extended = false,
		size = RCD.ScrH*0.035,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		italic = true,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:04", {
		font = "Georama Black",
		extended = false,
		size = RCD.ScrH*0.022,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:05", {
		font = "Georama",
		extended = false,
		size = RCD.ScrH*0.049,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:06", {
		font = "Georama Medium",
		extended = false,
		size = RCD.ScrH*0.02,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646

	surface.CreateFont("RCD:Font:07", {
		font = "Georama Medium",
		extended = false,
		size = RCD.ScrH*0.018,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:08", {
		font = "Georama Medium",
		extended = false,
		size = RCD.ScrH*0.015,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:09", {
		font = "Georama",
		extended = false,
		size = RCD.ScrH*0.025,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
		italic = false
	})

	surface.CreateFont("RCD:Font:10", {
		font = "Georama Black",
		extended = false,
		size = RCD.ScrH*0.04,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:11", {
		font = "Georama Light",
		extended = false,
		size = RCD.ScrH*0.025,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		italic = true,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:12", {
		font = "Georama",
		extended = false,
		size = RCD.ScrH*0.026,
		italic = false,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:13", {
		font = "Georama Light",
		extended = false,
		size = RCD.ScrH*0.026,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:17", {
		font = "Georama Light",
		extended = false,
		size = RCD.ScrH*0.02,
		italic = false,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:18", {
		font = "Georama Medium",
		extended = false,
		size = RCD.ScrH*0.026,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:19", {
		font = "Georama Medium",
		extended = false,
		size = 165,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c672389c86b1912275f46066ae2f6658af865cf4cfd22393cd9e4f56bbd9b8fd

	surface.CreateFont("RCD:Font:21", {
		font = "Georama Bold",
		extended = false,
		size = RCD.ScrH*0.018,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:22", {
		font = "Georama Bold",
		extended = false,
		size = RCD.ScrH*0.12,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:23", {
		font = "Georama Light",
		extended = false,
		size = RCD.ScrH*0.03,
		italic = true,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	surface.CreateFont("RCD:Font:24", {
		font = "Georama Bold",
		extended = false,
		size = RCD.ScrH*0.025,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:25", {
		font = "Georama Bold",
		extended = false,
		size = RCD.ScrH*0.049,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:26", {
		font = "Georama Bold",
		extended = false,
		size = RCD.ScrH*0.028,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:27", {
		font = "Scriptina",
		extended = false,
		size = RCD.ScrH*0.08,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:28", {
		font = "Georama Bold",
		extended = false,
		size = RCD.ScrH*0.02,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	surface.CreateFont("RCD:Font:29", {
		font = "Georama Light",
		extended = false,
		size = RCD.ScrH*0.028,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("RCD:Font:30", {
		font = "Georama",
		extended = false,
		size = RCD.ScrH*0.02,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
		italic = false
	})
	
	surface.CreateFont("RCD:Font:31", {
		font = "Georama",
		extended = false,
		size = RCD.ScrH*0.035,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f35ce2e7e52ac1f514ef42555b4662aeee05dfdbb3225ab43d7c10e841d36c43

	surface.CreateFont("RCD3D:Font:01", {
		font = "Georama Black",
		extended = false,
		size = 200,
		weight = 1000,
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})
	
	surface.CreateFont("RCD3D:Font:02", {
		font = "Georama Light",
		extended = false,
		size = 200,
		weight = 1000,
		blursize = 0,
		scanlines = 0,
		italic = true,
		antialias = true,
	})	

	surface.CreateFont("RCD3D:Font:03", {
		font = "Georama Medium",
		extended = false,
		size = 100,
		weight = 0,
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})
	
	surface.CreateFont("RCD3D:Font:04", {
		font = "Georama Medium",
		extended = false,
		size = 100,
		italic = false,
		weight = 500,
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})
	
	surface.CreateFont("RCD3D:Font:05", {
		font = "Georama Light",
		extended = false,
		size = 70,
		italic = false,
		weight = 1000,
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})
	
	surface.CreateFont("RCD3D:Font:06", {
		font = "Georama Light",
		extended = false,
		size = 50,
		italic = false,
		weight = 1000,
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})
end
RCD.LoadFonts()
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/client/cl_functions.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

-- [[ Thanks to GNLIB for the DrawCircle and DrawElipse function ( https://github.com/Nogitsu/GNLib/ ) ]]
function RCD.DrawComplexCircle(x, y, radius, angle_start, angle_end, color)
	local poly = {}
	angle_start = angle_start or 0
	angle_end = angle_end or 360
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
	
	poly[1] = { x = x, y = y }
	for i = math.min( angle_start, angle_end ), math.max( angle_start, angle_end ) do
		local a = math.rad( i )
		if angle_start < 0 then
			poly[#poly + 1] = { x = x + math.cos( a ) * radius, y = y + math.sin( a ) * radius }
		else
			poly[#poly + 1] = { x = x - math.cos( a ) * radius, y = y - math.sin( a ) * radius }
		end
	end
	poly[#poly + 1] = { x = x, y = y }

	draw.NoTexture()
	surface.SetDrawColor( color or color_white )
	surface.DrawPoly( poly )

	return poly
end

-- SUNSET PERF 22/12/2026 : une table de points gardee par nombre de cotes (33 tables creees a chaque appel,
-- ~90 cercles par image dans le menu de la vitrine). DrawPoly la lit tout de suite. Memes points.
local tCerclesSimples = {}

function RCD.DrawSimpleCircle(x, y, radius, seg)
	local c = tCerclesSimples[seg]
	if not c then
		c = { poly = { { u = 0.5, v = 0.5 } }, sin = {}, cos = {} }
		-- le dernier point (angle 0) sert quand seg n'est pas entier
		for i = 0, math.floor(seg) + 1 do
			local a = i <= seg and math.rad((i / seg) * -360) or math.rad(0)
			local n = #c.poly + 1
			c.sin[n], c.cos[n] = math.sin(a), math.cos(a)
			c.poly[n] = { u = math.sin(a) / 2 + 0.5, v = math.cos(a) / 2 + 0.5 }
		end
		tCerclesSimples[seg] = c
	end

	local poly, tSin, tCos = c.poly, c.sin, c.cos
	poly[1].x, poly[1].y = x, y
	for n = 2, #poly do
		local p = poly[n]
		p.x, p.y = x + tSin[n] * radius, y + tCos[n] * radius
	end

	surface.DrawPoly(poly)
end

RCD.PrecachedCircles = RCD.PrecachedCircles or {} 

function RCD.GetCircle(x, y, radius, angle_start)
    local poly = {}

    local i = 0
    while i < 360 do
        i = i + 15
        local posx = x + math.cos(math.rad(i))*radius
        local posy = y + math.sin(math.rad(i))*radius

        poly[#poly+1] = {x=posx, y=posy}
    end

    return poly
end

function RCD.PrecacheCircle(x, y, radius, angle_start, angle_end)
    RCD.PrecachedCircles[x] = RCD.PrecachedCircles[x] or {}
    RCD.PrecachedCircles[x][y] = RCD.PrecachedCircles[x][y] or {}
    RCD.PrecachedCircles[x][y][radius] = RCD.PrecachedCircles[x][y][radius] or {}
    RCD.PrecachedCircles[x][y][radius][angle_start] = RCD.PrecachedCircles[x][y][radius][angle_start] or {}
    RCD.PrecachedCircles[x][y][radius][angle_start][angle_end] = RCD.PrecachedCircles[x][y][radius][angle_start][angle_end] or RCD.GetCircle(x, y, radius, angle_start, angle_end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646
    
    return RCD.PrecachedCircles[x][y][radius][angle_start][angle_end]
end

function RCD.DrawCircle(x, y, radius, angle_start, angle_end, color)
    
    local poly = RCD.PrecacheCircle(x, y, radius, angle_start, angle_end)

    draw.NoTexture()
    surface.SetDrawColor(color or color_white)
    surface.DrawPoly(poly)

    return poly
end

-- [[ Thanks to GNLIB for the DrawCircle and DrawElipse function ( https://github.com/Nogitsu/GNLib/ ) ]]
function RCD.DrawElipse(x, y, w, h, color, hide_left, hide_right)
	surface.SetDrawColor(color or color_white)

	if hide_left then surface.DrawRect( x, y, h / 2, h ) else RCD.DrawCircle( x + h / 2, y + h / 2, h / 2, 90, -90, color ) end
	if hide_right then surface.DrawRect( x + w - h / 2, y, h / 2, h ) else RCD.DrawCircle( x + w - h / 2, y + h / 2, h / 2, -90, 90, color ) end

	surface.DrawRect( x + h / 2, y, w - h + 2, h )
end

--[[ Lerp a color to an other color ]]
function RCD.LerpColor(frameTime, color, colorTo)
	return Color(Lerp(frameTime, color.r, colorTo.r), Lerp(frameTime, color.g, colorTo.g), Lerp(frameTime, color.b, colorTo.b), Lerp(frameTime, color.a, colorTo.a))
end

--[[ Draw a blur on a specific panel ]]
function RCD.DrawBlur(panel, amount)
    local x, y = panel:LocalToScreen(0, 0)

    surface.SetDrawColor(RCD.Colors["white"])
    surface.SetMaterial(RCD.Materials["blur"])

    for i=1, 3 do
        RCD.Materials["blur"]:SetFloat("$blur", (i/3) * (amount or 6))
        RCD.Materials["blur"]:Recompute()

        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(x*-1, y*-1, RCD.ScrW, RCD.ScrH)
    end
end

--[[ Change the origin point of a rotated texture ]]
function RCD.DrawTexturedRectRotatedPoint( x, y, w, h, rot, x0, y0 )
	local c = math.cos(math.rad(rot))
	local s = math.sin(math.rad(rot))
	
	local newx = y0 * s - x0 * c
	local newy = y0 * c + x0 * s
	
	surface.DrawTexturedRectRotated(x + newx, y + newy, w, h, rot)
end

--[[ Stencil function ]]
function RCD.MaskStencil(maskFunc, renderFunc, bool)
    render.ClearStencil()
    render.SetStencilEnable(true)
  
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
  
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(bool and STENCILOPERATION_REPLACE or STENCILOPERATION_KEEP)
    render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)
  
	maskFunc()
  
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(bool and STENCILOPERATION_REPLACE or STENCILOPERATION_KEEP)
    render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render.SetStencilReferenceValue(bool and 0 or 1)
  
    renderFunc(self, w, h)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2adf29fddf4d2b7a5e0cb5b4bc7814dc9325cc2f08ad5b20ef4e533567ffec9e
  
    render.SetStencilEnable(false)
    render.ClearStencil()
end

--[[ Function used to create fonts ]]
local FontTable = {}
function RCD.CreateFonts(size, fontType, fontWeight, italicOption)
	local fontSize = math.Round(size, 0)
	local fontName = "rcd_generate"..fontSize

    if FontTable[fontName] then 
        return fontName
    end

    surface.CreateFont(fontName, {
        font = (fontType or "Georama Black"), 
        size = fontSize, 
        weight = (fontWeight or 0),
        antialias = true,
        italic = italicOption,
    })
    FontTable[fontName] = true

    return fontName
end 

--[[ Function to created rounded rect ]]
function RCD.DrawRoundedRect(radius, x, y, w, h, color)
    surface.SetDrawColor(color or color_white)

    surface.DrawRect(x + radius, y, w - radius * 2, h)
    surface.DrawRect(x, y + radius, radius, h - radius * 2)
    surface.DrawRect(x + w - radius, y + radius, radius, h - radius * 2)

    RCD.DrawCircle(x + radius, y + radius, radius, -180, -90, color)
    RCD.DrawCircle(x + w - radius, y + radius, radius, -90, 0, color)
    RCD.DrawCircle(x + radius, y + h - radius, radius, -270, -180, color)
    RCD.DrawCircle(x + w - radius, y + h - radius, radius, 270, 180, color)
end

--[[ Function to created texture rect ]]
function RCD.RoundedTextureRect(radius, x, y, w, h, mat, color, rotation)
    RCD.MaskStencil(function()
        RCD.DrawRoundedRect(radius, x, y, w, h, color)
    end, function()
        surface.SetMaterial(mat)
        surface.DrawTexturedRect(x, y, w, h)
    end)
end
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/client/cl_job.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

RCD.CarDealerJob = RCD.CarDealerJob or {}

local signed
function RCD.Invoice(vehiclesTable, invoicePrinted, paper)
    if not istable(vehiclesTable) then return end
    if IsValid(invoiceFrame) then invoiceFrame:Remove() end
    
    signed = false

    local osDate = os.date("%d/%m/%Y")
    
    local price, vehicleSelected = 0, {}
    
    if invoicePrinted then
        RCD.CarDealerJob["invoice"] = vehiclesTable["vehicleParams"] or {}
        vehicleSelected = RCD.AdvancedConfiguration["vehiclesList"][vehiclesTable["vehicleId"]] or {}
    else
        RCD.CarDealerJob["invoice"] = {}
    end

    vehiclesTable["vehicleParams"] = vehiclesTable["vehicleParams"] or {}

    local lerpColor = 0
    invoiceFrame = vgui.Create("DFrame")
    invoiceFrame:SetTitle("")
    invoiceFrame:SetSize(RCD.ScrW*0.373, RCD.ScrH*0.93)
    invoiceFrame:SetPos(RCD.ScrW*0.5-RCD.ScrW*0.373/2, RCD.ScrH*1.2)
    invoiceFrame:MakePopup()
    invoiceFrame:SetDraggable(false)
    invoiceFrame:ShowCloseButton(false)
    invoiceFrame:MoveTo(RCD.ScrW*0.5-RCD.ScrW*0.373/2, RCD.ScrH*0.5-RCD.ScrH*0.93/2, 0.5, 0, -1, function() end)
    invoiceFrame.Paint = function(self,w,h)
        vehicleSelected["options"] = vehicleSelected["options"] or {}

        price = 0
        price = price+(vehicleSelected["price"] or 0)*((vehicleSelected["options"]["cardealerJobDiscount"] or 0)/100)+(RCD.CarDealerJob["invoice"]["vehicleCommission"] or 0)

        surface.SetDrawColor(RCD.Colors["white"])
        surface.SetMaterial(RCD.Materials["invoice"])
        surface.DrawTexturedRect(0, 0, w, h)
        
        draw.DrawText(RCD.GetSentence("carDealer"), "RCD:Font:25", w*0.165, h*0.035, RCD.Colors["purple84"], TEXT_ALIGN_LEFT)
        draw.DrawText(RCD.GetSentence("sellVehicle"), "RCD:Font:23", w*0.165, h*0.075, RCD.Colors["purple84"], TEXT_ALIGN_LEFT)
        
        draw.DrawText(osDate, "RCD:Font:24", w*0.9, h*0.045, RCD.Colors["purple84"], TEXT_ALIGN_RIGHT)
        
        draw.DrawText(RCD.GetSentence("invoice"), "RCD:Font:22", w*0.12, h*0.13, RCD.Colors["purple84"], TEXT_ALIGN_LEFT)
        draw.DrawText(RCD.GetSentence("seller"):format(RCD.LocalPlayer:Name()), "RCD:Font:23", w*0.12, h*0.23, RCD.Colors["purple84"], TEXT_ALIGN_LEFT)
        
        if RCD.CarDealerJob["invoice"]["vehicleSkin"] && RCD.CarDealerJob["invoice"]["vehicleSkin"] != 0 then
            price = price+(vehicleSelected["options"]["priceSkin"] or 0)
            draw.DrawText(RCD.formatMoney(vehicleSelected["options"]["priceSkin"]), "RCD:Font:29", w*0.52, h*0.35, RCD.Colors["black"], TEXT_ALIGN_LEFT)
        else
            draw.DrawText(RCD.formatMoney(0), "RCD:Font:29", w*0.52, h*0.35, RCD.Colors["black"], TEXT_ALIGN_LEFT)
        end
        
        if RCD.CarDealerJob["invoice"]["vehicleColor"] && RCD.CarDealerJob["invoice"]["vehicleColor"] != RCD.ColorPaletteColors[40] then
            price = price+(vehicleSelected["options"]["priceColor"] or 0)
            draw.DrawText(RCD.formatMoney(vehicleSelected["options"]["priceColor"]), "RCD:Font:29", w*0.52, h*0.39, RCD.Colors["black"], TEXT_ALIGN_LEFT)
        else
            draw.DrawText(RCD.formatMoney(0), "RCD:Font:29", w*0.52, h*0.39, RCD.Colors["black"], TEXT_ALIGN_LEFT)
        end

        if RCD.CarDealerJob["invoice"]["vehicleUnderglow"] && RCD.CarDealerJob["invoice"]["vehicleUnderglow"] != RCD.ColorPaletteColors[40] then
            price = price+(vehicleSelected["options"]["priceUnderglow"] or 0)
            draw.DrawText(RCD.formatMoney(vehicleSelected["options"]["priceUnderglow"]), "RCD:Font:29", w*0.52, h*0.43, RCD.Colors["black"], TEXT_ALIGN_LEFT)
        else
            draw.DrawText(RCD.formatMoney(0), "RCD:Font:29", w*0.52, h*0.43, RCD.Colors["black"], TEXT_ALIGN_LEFT)
        end

        draw.DrawText(RCD.formatMoney(price), "RCD:Font:29", w*0.75, h*0.46, RCD.Colors["black"], TEXT_ALIGN_LEFT)
        
        draw.DrawText(RCD.GetSentence("invoiceCarName"), "RCD:Font:26", w*0.16, h*0.315, RCD.Colors["black"], TEXT_ALIGN_CENTER)
        draw.DrawText(RCD.GetSentence("invoiceOptions"), "RCD:Font:26", w*0.39, h*0.315, RCD.Colors["black"], TEXT_ALIGN_CENTER)
        draw.DrawText(RCD.GetSentence("invoiceOptionPrice"), "RCD:Font:26", w*0.615, h*0.315, RCD.Colors["black"], TEXT_ALIGN_CENTER)
        draw.DrawText(RCD.GetSentence("invoiceTotalPrice"), "RCD:Font:26", w*0.84, h*0.315, RCD.Colors["black"], TEXT_ALIGN_CENTER)

        draw.DrawText(RCD.GetSentence("sellerSignature"), "RCD:Font:26", w*0.22, h*0.78, RCD.Colors["black"], TEXT_ALIGN_CENTER)
        draw.DrawText(RCD.GetSentence("buyerSignature"), "RCD:Font:26", w*0.78, h*0.78, RCD.Colors["black"], TEXT_ALIGN_CENTER)
        
        draw.DrawText((vehiclesTable["vehicleParams"]["carDealer"] or RCD.LocalPlayer:Name()), "RCD:Font:27", w*0.21, h*0.8, RCD.Colors["black"], TEXT_ALIGN_CENTER)
        
        lerpColor = Lerp(FrameTime()*5, lerpColor, signed and 255 or 0)
        draw.DrawText(RCD.LocalPlayer:Name(), "RCD:Font:27", w*0.775, h*0.8, ColorAlpha(RCD.Colors["black"], lerpColor), TEXT_ALIGN_CENTER)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2adf29fddf4d2b7a5e0cb5b4bc7814dc9325cc2f08ad5b20ef4e533567ffec9e
        
        draw.RoundedBox(0, w*0.05, h*0.92, w*0.6, h*0.04, RCD.Colors["grey187"])
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f35ce2e7e52ac1f514ef42555b4662aeee05dfdbb3225ab43d7c10e841d36c43
        
        draw.DrawText("Commission : "..RCD.formatMoney(RCD.CarDealerJob["invoice"]["vehicleCommission"]), "RCD:Font:29", w*0.08, h*0.9235, RCD.Colors["black"], TEXT_ALIGN_LEFT)
    end

    local dScrollPanel = vgui.Create("DScrollPanel", invoiceFrame)
    dScrollPanel:SetSize(RCD.ScrW*0.08, RCD.ScrH*0.4)
    dScrollPanel:SetPos(RCD.ScrW*0.105, RCD.ScrH*0.325)
    dScrollPanel:DockMargin(5, 5, 5, 5)
    dScrollPanel:GetVBar():SetWide(0)

    local chooseSkin = vgui.Create("RCD:DComboBox", dScrollPanel)
    chooseSkin:Dock(TOP)
    chooseSkin:DockMargin(5, 0, 5, 5)
    chooseSkin:SetSize(invoiceFrame:GetWide()*0.18, invoiceFrame:GetTall()*0.034)
    chooseSkin:SetSortItems(false)
    chooseSkin:SetFont("RCD:Font:28")
    chooseSkin:SetTextColor(RCD.Colors["white"])
    chooseSkin:SetText(RCD.GetSentence("chooseSkin"))
    chooseSkin.Paint = function(self,w,h)
        draw.RoundedBox(4, 0, 0, w, invoiceFrame:GetTall()*0.033, RCD.Colors["purple84"])
    end
    chooseSkin.OnSelect = function(self, index, text, data)
        RCD.CarDealerJob["invoice"]["vehicleSkin"] = data
    end
    chooseSkin.DropButton.Paint = function(self,w,h) end

    local chooseColor = vgui.Create("RCD:Accordion", dScrollPanel)
    chooseColor:Dock(TOP)
    chooseColor:DockMargin(5, 0, 5, 5)
    chooseColor:SetSize(invoiceFrame:GetWide()*0.18, invoiceFrame:GetTall()*0.2)
    chooseColor:SetButtonTall(invoiceFrame:GetTall()*0.034)
    chooseColor:SetInteract(false)
    chooseColor:Deploy(0, true, true)

    chooseColor.Paint = function(self,w,h)
        draw.RoundedBox(4, 0, 0, w, invoiceFrame:GetTall()*0.033, RCD.Colors["purple84"])

        RCD.DrawCircle(w*0.87, RCD.ScrH*0.015, RCD.ScrH*0.008, 0, 360, (RCD.CarDealerJob["invoice"]["vehicleColor"] or RCD.Colors["white"]))
        draw.DrawText(RCD.GetSentence("colors"), "RCD:Font:28", w*0.08, invoiceFrame:GetTall()*0.006, RCD.Colors["white"], TEXT_ALIGN_LEFT)

        self:DrawTextEntryText(RCD.Colors["white100"], RCD.Colors["white100"], RCD.Colors["white100"])
    end

    local DPanel = vgui.Create("DPanel", chooseColor)
    DPanel:Dock(FILL)
    DPanel:DockPadding(0, RCD.ScrH*0.035, 0, 0)
    DPanel.Paint = function(self,w,h) 
        draw.RoundedBox(4, 0, 0, w, h, RCD.Colors["purple51"])
    end

    local layout = vgui.Create("DIconLayout", DPanel)
    layout:Dock(FILL)
    layout:InvalidateParent(true)
    layout:SetSpaceX(RCD.ScrW*0.0024)
    layout:SetSpaceY(RCD.ScrH*0.004)
    layout:DockMargin(5, 3, 0, 3)
    layout.Items = {}

    local cols = 10
    local rows = math.ceil(#RCD.ColorPaletteColors/cols)

    for i, v in ipairs(RCD.ColorPaletteColors) do        
        local item = vgui.Create("DButton", layout)
        item:SetSize(RCD.ScrH*0.015, RCD.ScrH*0.015)
        item:SetText("")
        function item:DoClick()
            RCD.CarDealerJob["invoice"]["vehicleColor"] = v
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f35ce2e7e52ac1f514ef42555b4662aeee05dfdbb3225ab43d7c10e841d36c43

        function item:Paint(w, h)
            RCD.DrawCircle(w/2, h/2, h*0.5, 0, 360, v)
        end
        layout.Items[#layout.Items+1] = item
    end
    
    local chooseUnderglow = vgui.Create("RCD:Accordion", dScrollPanel)
    chooseUnderglow:Dock(TOP)
    chooseUnderglow:DockMargin(5, 0, 5, 5)
    chooseUnderglow:SetSize(invoiceFrame:GetWide()*0.18, invoiceFrame:GetTall()*0.2)
    chooseUnderglow:SetButtonTall(invoiceFrame:GetTall()*0.034)
    chooseUnderglow:SetInteract(false)
    chooseUnderglow:Deploy(0, true, true)
    
    chooseUnderglow.Paint = function(self,w,h)
        draw.RoundedBox(4, 0, 0, w, invoiceFrame:GetTall()*0.033, RCD.Colors["purple84"])
        RCD.DrawCircle(w*0.87, RCD.ScrH*0.015, RCD.ScrH*0.008, 0, 360, (RCD.CarDealerJob["invoice"]["vehicleUnderglow"] or RCD.Colors["white"]))
        
        draw.DrawText(RCD.GetSentence("underglow"), "RCD:Font:28", w*0.08, invoiceFrame:GetTall()*0.006, RCD.Colors["white"], TEXT_ALIGN_LEFT)
    end
    
    local DPanel = vgui.Create("DPanel", chooseUnderglow)
    DPanel:Dock(FILL)
    DPanel:DockPadding(0, RCD.ScrH*0.035, 0, 0)
    DPanel.Paint = function(self,w,h) 
        draw.RoundedBox(4, 0, 0, w, h, RCD.Colors["purple51"])
    end
    
    local layout = vgui.Create("DIconLayout", DPanel)
    layout:Dock(FILL)
    layout:InvalidateParent(true)
    layout:SetSpaceX(RCD.ScrW*0.0024)
    layout:SetSpaceY(RCD.ScrH*0.004)
    layout:DockMargin(5, 3, 0, 3)
    layout.Items = {}

    local cols = 10
    local rows = math.ceil(#RCD.ColorPaletteColors/cols)
    
    for i, v in ipairs(RCD.ColorPaletteColors) do
        if i > 40 then continue end

        local item = vgui.Create("DButton", layout)
        item:SetSize(RCD.ScrH*0.015, RCD.ScrH*0.015)
        item:SetText("")
        function item:DoClick()
            RCD.CarDealerJob["invoice"]["vehicleUnderglow"] = v
        end
        
        function item:Paint(w, h)
            RCD.DrawCircle(w/2, h/2, h*0.5, 0, 360, v)
        end
        layout.Items[#layout.Items+1] = item
    end
    
    local choiceCar = vgui.Create("DComboBox", invoiceFrame)
    choiceCar:SetPos(invoiceFrame:GetWide()*0.078, invoiceFrame:GetTall()*0.35)
    choiceCar:SetSize(invoiceFrame:GetWide()*0.18, invoiceFrame:GetTall()*0.033)
    choiceCar:SetText(RCD.GetSentence("chooseVehicle"))
    choiceCar:SetFont("RCD:Font:28")
    choiceCar:SetTextColor(RCD.Colors["white"])
    if not invoicePrinted then
        for k,v in pairs(vehiclesTable) do
            choiceCar:AddChoice(v.name, k)
        end
    else
        chooseSkin:SetText(RCD.GetSentence("skin").." "..(RCD.CarDealerJob["invoice"]["vehicleSkin"]+1))
        choiceCar:SetText(vehicleSelected["name"])
    end
    choiceCar.DropButton.Paint = function(self,w,h) end
        
    choiceCar.OnSelect = function(self, index, text, data)
        vehicleSelected = vehiclesTable[data]
        
        RCD.CarDealerJob["invoice"] = {
            ["vehicleId"] = vehicleSelected["id"],
            ["vehicleCommission"] = (vehicleSelected["vehicleCommission"] or 0),
            ["vehicleColor"] = RCD.ColorPaletteColors[40],
            ["vehicleUnderglow"] = RCD.ColorPaletteColors[40],
            ["vehicleSkin"] = 0,
        }
        
        chooseSkin:Clear()
        chooseSkin:SetText(RCD.GetSentence("skin").." 1")
        
        for i=0, NumModelSkins(RCD.VehiclesList[vehicleSelected["class"]]["Model"])-1 do
            chooseSkin:AddChoice(RCD.GetSentence("skin").." "..(i+1), i)
        end
        
        chooseUnderglow:Deploy(0, true)
        chooseColor:Deploy(0, true)
        
        chooseUnderglow:SetInteract(true)
        chooseColor:SetInteract(true)
    end
    choiceCar.Paint = function(self,w,h)
        draw.RoundedBox(4,0, 0, w, h, RCD.Colors["purple84"])
        self:DrawTextEntryText(RCD.Colors["white100"], RCD.Colors["white100"], RCD.Colors["white100"])
    end
    
    local acceptLerp = 0
    local acceptButton = vgui.Create("DButton", invoiceFrame)
    acceptButton:SetSize(invoiceFrame:GetWide()*0.15, invoiceFrame:GetTall()*0.04)
    acceptButton:SetPos(invoiceFrame:GetWide()*0.655, invoiceFrame:GetTall()*0.92)
    acceptButton:SetText(RCD.GetSentence((invoicePrinted and "sign" or "print")))
    acceptButton:SetFont("RCD:Font:28")
    acceptButton:SetTextColor(RCD.Colors["white"])
    acceptButton.Paint = function(self,w,h)
        acceptLerp = Lerp(FrameTime()*5, acceptLerp, (self:IsHovered() and 230 or 255))
        draw.RoundedBox(0, 0, 0, w, h, ColorAlpha(RCD.Colors["purple84"], acceptLerp))
    end
    acceptButton.DoClick = function()
        if not istable(RCD.CarDealerJob["invoice"]) or not isnumber(RCD.CarDealerJob["invoice"]["vehicleId"]) then RCD.Notification(5, RCD.GetSentence("selectVehicle")) return end

        if not invoicePrinted then
            net.Start("RCD:Main:Job")
                net.WriteUInt(1, 4)
                net.WriteUInt(RCD.CarDealerJob["invoice"]["vehicleId"], 32)
                net.WriteUInt(RCD.CarDealerJob["invoice"]["vehicleCommission"], 32)
                net.WriteColor(RCD.CarDealerJob["invoice"]["vehicleColor"])
                net.WriteUInt(RCD.CarDealerJob["invoice"]["vehicleSkin"], 5)
                net.WriteColor(RCD.CarDealerJob["invoice"]["vehicleUnderglow"])
            net.SendToServer()
        else
            net.Start("RCD:Main:Job")
                net.WriteUInt(4, 4)
                net.WriteEntity(paper)
            net.SendToServer()
        end
    end

    local closeLerp = 0
    local close = vgui.Create("DButton", invoiceFrame)
    close:SetSize(invoiceFrame:GetWide()*0.15, invoiceFrame:GetTall()*0.04)
    close:SetPos(invoiceFrame:GetWide()*0.81, invoiceFrame:GetTall()*0.92)
    close:SetText(RCD.GetSentence("close"))
    close:SetFont("RCD:Font:28")
    close:SetTextColor(RCD.Colors["white"])
    close.Paint = function(self,w,h)
        closeLerp = Lerp(FrameTime()*5, closeLerp, (self:IsHovered() and 230 or 255))
        draw.RoundedBox(0, 0, 0, w, h,ColorAlpha(RCD.Colors["purple84"], closeLerp))
    end
    close.DoClick = function()
        invoiceFrame:MoveTo(RCD.ScrW*0.5-RCD.ScrW*0.373/2, RCD.ScrH*1.2, 0.5, 0, -1, function()
            if not IsValid(invoiceFrame) then return end
            
            invoiceFrame:Remove()
        end)
    end
end

local function rcdReturnView(pos, angles, fov)
    local view = {}
    view.origin = pos
    view.angles = angles
    view.fov = fov
    view.drawviewer = true
    return view
end

function RCD.ShowCaseMenu(ent)
    RCD.CarDealerJob["calcPos"], RCD.CarDealerJob["calcAng"] = RCD.Constants["vectorOrigin"], RCD.Constants["angleOrigin"]
	local startTime = CurTime()

    RCD.LocalPlayer:SetNoDraw(true)

    if not istable(ent.vehicleInfo) or not ent.vehicleInfo["class"] then
        for k,v in pairs(RCD.AdvancedConfiguration["vehiclesList"]) do
            local options = v["options"] or {}
            if not options["canSellWithJob"] then continue end
            
            RCD.loadMenuInformation(ent, k, v.class, v.price)
            RCD.OpenShowcaseMenu(ent, k, v.class)
            break
        end
    else
        RCD.OpenShowcaseMenu(ent, ent.vehicleInfo["vehicleId"], ent.vehicleInfo["class"])
    end

    hook.Add("CalcView", "RCD:Showcase:CalcView", function(ply, pos, angles, fov)
        if not IsValid(ent) then return end -- SUNSET 22/12/2026 : vitrine supprimee menu ouvert = une erreur par image
        local entAng = ent:GetAngles()
        local rcdPos = ent:GetPos()+entAng:Up()*50+entAng:Right()*-15
        local curTime = CurTime()

        local rcdAngleModify = ent:GetAngles()
        rcdAngleModify:RotateAroundAxis(entAng:Up(), -90)
        rcdAngleModify:RotateAroundAxis(entAng:Forward(), 31)

        RCD.CarDealerJob["calcPos"] = LerpVector(math.Clamp(curTime-startTime, 0, 1), RCD.LocalPlayer:EyePos(), rcdPos)
        RCD.CarDealerJob["calcAng"] = LerpAngle(math.Clamp(curTime-startTime, 0, 1), RCD.LocalPlayer:GetAngles(), rcdAngleModify)
        local FOV = 99.4

        return rcdReturnView(RCD.CarDealerJob["calcPos"], RCD.CarDealerJob["calcAng"], FOV)
    end)

    local dFrame = vgui.Create("DFrame")
    dFrame:SetSize(5, 5)
    dFrame:MakePopup()
    dFrame:ShowCloseButton(false)
    dFrame:SetTitle("")
    dFrame.OnRemove = function()
        hook.Remove("CalcView", "RCD:Showcase:CalcView")
        RCD.LocalPlayer:SetNoDraw(false)

        if IsValid(RCD.tempFrame) then
            RCD.tempFrame:Remove()
        end
    end
    dFrame.Paint = function()
        if input.IsKeyDown(KEY_ESCAPE) then
            dFrame:Remove()

            RCD.CarDealerJob["calcPos"] = nil
            RCD.CarDealerJob["calcAng"] = nil

            RCD.loadMenuInformation(ent)        
        end
    end
end

net.Receive("RCD:Main:Job", function()
    local uInt = net.ReadUInt(4)

    if uInt == 1 then
        local bytesAmount = net.ReadUInt(32)
        local unCompressTable = util.Decompress(net.ReadData(bytesAmount)) or ""
        local vehiclesTable = util.JSONToTable(unCompressTable)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2adf29fddf4d2b7a5e0cb5b4bc7814dc9325cc2f08ad5b20ef4e533567ffec9e

        RCD.Invoice(vehiclesTable, false)
    elseif uInt == 2 then
        local ent = net.ReadEntity()
        if not IsValid(ent) then return end

        RCD.ShowCaseMenu(ent)
    elseif uInt == 3 then
        local showcase = net.ReadEntity()
        if not IsValid(showcase) then return end

        local hasVehicle = net.ReadBool()

        showcase.vehicle = hasVehicle

        local hookTable = hook.GetTable()["CalcView"]
        if hookTable && hookTable["RCD:Showcase:CalcView"] then
            RCD.OpenShowcaseMenu(showcase)
        end
        
    elseif uInt == 4 then
        local paper = net.ReadEntity()
        if not IsValid(paper) then return end

        local vehicleId = net.ReadUInt(32)
        local vehicleCommission = net.ReadUInt(32)
        local vehicleColor = net.ReadColor()
        local vehicleUnderglow = net.ReadColor()
        local vehicleSkin = net.ReadUInt(8)
        local carDealer = net.ReadString()
        local seller = net.WriteEntity()

        local invoiceTable = {
            ["seller"] = seller,
            ["vehicleId"] = vehicleId,
            ["carDealer"] = carDealer,
            ["vehicleParams"] = {
                ["vehicleColor"] = vehicleColor,
                ["vehicleUnderglow"] = vehicleUnderglow,
                ["vehicleSkin"] = vehicleSkin,
                ["vehicleId"] = vehicleId,
                ["vehicleCommission"] = vehicleCommission,
            },
        }

        RCD.Invoice(invoiceTable, true, paper)
    elseif uInt == 5 then
        local bool = net.ReadBool()
        
        if bool then
            signed = true
            surface.PlaySound("rcd_sounds/signatorsound.wav")
        end

        timer.Simple((bool and 1 or 0), function()
            if not IsValid(invoiceFrame) then return end

            invoiceFrame:MoveTo(RCD.ScrW*0.5-RCD.ScrW*0.373/2, RCD.ScrH*1.2, 0.5, 0, -1, function()
                if not IsValid(invoiceFrame) then return end
                
                invoiceFrame:Remove()
            end)
        end)
    end
end)
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/client/cl_notify.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

RCD.Notify = RCD.Notify or {}

function RCD.Notification(time, msg)
    if RCD.GetSetting("activateNotification", "boolean") then
        RCD.Notify[#RCD.Notify + 1] = {
            ["Message"] = msg,
            ["Time"] = CurTime() + (time or 5),
            ["Material"] = RCD.Materials["notify_bell"], 
        }
    else
        notification.AddLegacy(msg, NOTIFY_GENERIC, time)
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function RCD.DrawNotification()
    if RCD.Notify and #RCD.Notify > 0 then 
        for k,v in ipairs(RCD.Notify) do 
            surface.SetFont("RCD:Font:13")
            local SizeText = surface.GetTextSize(v.Message)

            if not isnumber(v.RLerp) then v.RLerp = -SizeText end 
            if not isnumber(v.RLerpY) then v.RLerpY = (RCD.ScrH*0.055*k)-RCD.ScrH*0.038 end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

            if v.Time > CurTime() then
                v.RLerp = Lerp(FrameTime()*3, v.RLerp, RCD.ScrW*0.02)
            else
                v.RLerp = Lerp(FrameTime()*3, v.RLerp, (-RCD.ScrW*0.25 - SizeText))
                if v.RLerp < (-RCD.ScrW*0.15 - SizeText) then 
                    RCD.Notify[k] = nil 
                    RCD.Notify = table.ClearKeys(RCD.Notify) 
                end
            end 
            
            v.RLerpY = Lerp(FrameTime()*8, v.RLerpY, (RCD.ScrH*0.055*k)-RCD.ScrH*0.038)
 
            local posy = v.RLerpY
            local incline = RCD.ScrH*0.055

            local leftPart = {
                {x = v.RLerp, y = posy},
                {x = v.RLerp + incline + SizeText + RCD.ScrH*0.043, y = posy},
                {x = v.RLerp + RCD.ScrH*0.043 + SizeText + RCD.ScrH*0.043, y = posy + RCD.ScrH*0.043},
                {x = v.RLerp, y = posy + RCD.ScrH*0.043},
            }
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c672389c86b1912275f46066ae2f6658af865cf4cfd22393cd9e4f56bbd9b8fd
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646
            
            surface.SetDrawColor(RCD.Colors["black18220"])
            draw.NoTexture()
            surface.DrawPoly(leftPart)

            local rightPart = {
                {x = v.RLerp, y = posy},
                {x = v.RLerp + incline, y = posy},
                {x = v.RLerp + RCD.ScrH*0.043, y = posy + RCD.ScrH*0.043},
                {x = v.RLerp, y = posy + RCD.ScrH*0.043},
            }
            
            surface.SetDrawColor(RCD.Colors["purple"])
            draw.NoTexture()
            surface.DrawPoly(rightPart)

            surface.SetDrawColor(RCD.Colors["white"])
            surface.SetMaterial(v.Material)
            surface.DrawTexturedRect(v.RLerp + RCD.ScrW*0.006, v.RLerpY + RCD.ScrH*0.007, RCD.ScrH*0.027, RCD.ScrH*0.027)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2adf29fddf4d2b7a5e0cb5b4bc7814dc9325cc2f08ad5b20ef4e533567ffec9e

            draw.SimpleText(v.Message, "RCD:Font:13", v.RLerp + RCD.ScrW*0.037, v.RLerpY + RCD.ScrH*0.041/2, RCD.Colors["white"], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end 
    end
end

hook.Add("DrawOverlay", "RCD:DrawOverlay:Notify", function()
    if IsValid(RCDMainFrame) then return end

    RCD.DrawNotification()
end)

net.Receive("RCD:Notification", function()
    local time = net.ReadUInt(3)
    local msg = net.ReadString()
    
    if RCD.GetSetting("activateNotification", "boolean") then
        RCD.Notification(time, msg)
    else
        notification.AddLegacy(msg, NOTIFY_GENERIC, time)
    end
end)
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/client/cl_reseller.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local carouselId, selectedVehicle, sellVehicle
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c672389c86b1912275f46066ae2f6658af865cf4cfd22393cd9e4f56bbd9b8fd

local function getAllVehiclesAround()
    local entities, vehiclesId = {}, {}
    
    -- SUNSET PERF 22/12/2026 : position du joueur et reglage lus une fois, liste d'entites en cache
    local vJoueur, fDistance = RCD.LocalPlayer:GetPos(), RCD.GetSetting("distanceToSell", "number")
    for k, v in ents.Iterator() do
        if not IsValid(v) then continue end
        if v:GetPos():DistToSqr(vJoueur) > fDistance then continue end

        local vehicleId = tonumber(RCD.GetNWVariables("RCDVehicleId", v))
        if not isnumber(vehicleId) then continue end

        local vehicleTable = RCD.GetVehicleInfo(vehicleId)
        local options = vehicleTable["options"] or {}

        if options["cantResellVehicle"] then continue end

        entities[#entities + 1] = v
        vehiclesId[vehicleId] = true
    end

    RCD.ClientTable = RCD.ClientTable or {}
    RCD.ClientTable["vehiclesTable"] = RCD.ClientTable["vehiclesTable"] or {}

    for k,v in pairs(RCD.AdvancedConfiguration["vehiclesList"]) do
        if not vehiclesId[v.id] then continue end
        
        RCD.ClientTable["vehiclesTable"][k] = v
    end

    return entities
end

local function reloadPrice(vehiclesTable, sellVehicle)
    if not IsValid(sellVehicle) then return end
    
    local vehicleId = RCD.GetNWVariables("RCDVehicleId", vehiclesTable[carouselId])
    local vehicleTable = RCD.GetVehicleInfo(vehicleId)
    local options = vehicleTable["options"] or {}

    local resellPourcentPrice = RCD.GetSetting("resellPourcentPrice", "number")

    if options["pourcentPriceSellVehicle"] && options["pourcentPriceSellVehicle"] != 0 then
        resellPourcentPrice = options["pourcentPriceSellVehicle"] 
    end

    local price = tonumber((vehicleTable["price"] or 0))*resellPourcentPrice/100

    local maxResellPrice = RCD.GetSetting("maxResellPrice", "number")
    price = math.Clamp(price, 0, maxResellPrice)
    
    sellVehicle:SetText(RCD.GetSentence("resellerSell"):format(RCD.formatMoney(price)))
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646

-- SUNSET PERF 24/09/2026 : les ClientsideModel du carrousel n'etaient jamais supprimes (fuite a chaque
-- ouverture du menu et a chaque rechargement de la liste). On les retire (roues simfphys comprises).
local function removeResellerModels(vehicleModel)
    for _, cm in pairs(vehicleModel.Vehicles or {}) do
        if not IsValid(cm) then continue end

        for _, wheel in ipairs(cm["wheels"] or {}) do
            if IsValid(wheel) then wheel:Remove() end
        end

        cm:Remove()
    end

    vehicleModel.Vehicles = {}
end

local function reloadVehicles(vehicleModel)
    removeResellerModels(vehicleModel) -- SUNSET PERF 24/09/2026 : purge des modeles precedents
    local vehiclesTable = getAllVehiclesAround()

    vehicleModel.Vehicles = {}
    for k,v in pairs(vehiclesTable) do
        vehicleModel.Vehicles[k] = ClientsideModel(v:GetModel(), RENDER_GROUP_OPAQUE)
            
        if not IsValid(vehicleModel.Vehicles[k]) then continue end
        vehicleModel.Vehicles[k]:SetNoDraw(true)
        vehicleModel.Vehicles[k]:SetPos(Vector(0, 500*k-500, 0))
        vehicleModel.Vehicles[k]:AddEffects(EF_BONEMERGE)
        vehicleModel.Vehicles[k]:SetSkin(v:GetSkin())
        vehicleModel.Vehicles[k].model = v:GetModel()
        vehicleModel.Vehicles[k].RCDColor = v:GetColor()
        vehicleModel.Vehicles[k].RCDId = k
        for bodyKey, _ in pairs(v:GetBodyGroups()) do
            vehicleModel.Vehicles[k]:SetBodygroup(bodyKey, v:GetBodygroup(bodyKey))
        end

        vehicleModel.PaintOver = function()
            if not IsValid(v) then
                carouselId = 1
                reloadVehicles(vehicleModel)
                reloadPrice(vehiclesTable, sellVehicle)
                if IsValid(resellerMenu) then resellerMenu.rcdProchainTest = 0 end -- plus rien a vendre : fermeture tout de suite
            end
        end

        if k == 1 then
            vehicleModel:SetFocusEntity(vehicleModel.Vehicles[k])

            selectedVehicle = v
        end

        local vehicleId = RCD.GetNWVariables("RCDVehicleId", v)
        local vehicleTable = RCD.GetVehicleInfo(vehicleId)

        local options = vehicleTable["options"] or {}

        if isangle(options["angle"]) then
            vehicleModel.Vehicles[k]:SetAngles(options["angle"] + RCD.Constants["angleParams"])
        end
        
        if options["addon"] == "simfphys" then
            RCD.GenerateWheels(vehicleModel.Vehicles[k], options["class"])
        end
    end
end

function RCD.ResellerMenu()
    if IsValid(resellerMenu) then resellerMenu:Remove() end
    
    local vehiclesTable = getAllVehiclesAround()
    carouselId, selectedVehicle = 1, vehiclesTable[1]

    if not IsValid(selectedVehicle) then 
        RCD.Notification(5, RCD.GetSentence("noVehicleAround"))
        return 
    end

    resellerMenu = vgui.Create("DFrame")
    resellerMenu:SetSize(RCD.ScrW*0.503, RCD.ScrH*0.603)
    resellerMenu:MakePopup()
    resellerMenu:SetTitle("")
    resellerMenu:SetDraggable(false)
    resellerMenu:ShowCloseButton(false)
    resellerMenu:Center()
    
    local vehicleModel = vgui.Create("RCD:DModel", resellerMenu)
    vehicleModel:SetModel(selectedVehicle:GetModel())
    vehicleModel:Dock(FILL)
    vehicleModel:DockMargin(RCD.ScrH*0.01, RCD.ScrH*0.01, RCD.ScrH*0.01, RCD.ScrH*-0.06)
    vehicleModel:SetFOV(50)
    vehicleModel:CanRotateCamera(true)
    vehicleModel.forceRotate = true

    -- SUNSET PERF 24/09/2026 : suppression des modeles du carrousel a la fermeture du menu
    local fcOldOnRemove = vehicleModel.OnRemove
    function vehicleModel:OnRemove()
        removeResellerModels(self)
        if fcOldOnRemove then fcOldOnRemove(self) end
    end

    local leftArrow = vgui.Create("DButton", resellerMenu)
    leftArrow:SetSize(RCD.ScrW*0.021, RCD.ScrH*0.037)
    leftArrow:SetPos(RCD.ScrW*0.05, RCD.ScrH*0.3)
    leftArrow:SetText("")
    leftArrow.Paint = function(self,w,h)
        surface.SetDrawColor(RCD.Colors["white100"])
        surface.SetMaterial(RCD.Materials["left_vehicle"])
        surface.DrawTexturedRect(0, 0, w, h)
    end
    leftArrow.DoClick = function()
        local vehiclesTable = getAllVehiclesAround()

        carouselId = math.Clamp(carouselId - 1, 1, #vehiclesTable)
        selectedVehicle = vehiclesTable[carouselId]

        reloadPrice(vehiclesTable, sellVehicle)

        vehicleModel:SetFocusEntity(vehicleModel.Vehicles[carouselId])
    end
    
    local rightArrow = vgui.Create("DButton", resellerMenu)
    rightArrow:SetSize(RCD.ScrW*0.021, RCD.ScrH*0.037)
    rightArrow:SetPos(RCD.ScrW*0.45, RCD.ScrH*0.3)
    rightArrow:SetText("")
    rightArrow.Paint = function(self,w,h)
        surface.SetDrawColor(RCD.Colors["white100"])
        surface.SetMaterial(RCD.Materials["right_vehicle"])
        surface.DrawTexturedRect(0, 0, w, h)  
    end
    rightArrow.DoClick = function()
        local vehiclesTable = getAllVehiclesAround()

        carouselId = math.Clamp(carouselId + 1, 1, #vehiclesTable)
        selectedVehicle = vehiclesTable[carouselId]

        reloadPrice(vehiclesTable, sellVehicle)

        vehicleModel:SetFocusEntity(vehicleModel.Vehicles[carouselId])
    end

    reloadVehicles(vehicleModel)

    resellerMenu.Paint = function(self,w,h)
        RCD.DrawBlur(self, 10) 
        
        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["blackpurple"])
        draw.RoundedBox(0, w/2-RCD.ScrW*0.49/2, h*0.02, RCD.ScrW*0.49, RCD.ScrH*0.062, RCD.Colors["white20"])
        
        draw.DrawText(RCD.GetSentence("resellerTitle"), "RCD:Font:10", w*0.025, h*0.02, RCD.Colors["white"], TEXT_ALIGN_LEFT)
        draw.DrawText(RCD.GetSentence("resellerDesc"), "RCD:Font:11", w*0.025, h*0.07, RCD.Colors["white100"], TEXT_ALIGN_LEFT)

        -- SUNSET PERF 22/12/2026 : 4 fois/s au lieu de chaque image (parcourt toutes les entites)
        if (self.rcdProchainTest or 0) > RealTime() then return end
        self.rcdProchainTest = RealTime() + 0.25

        local vehiclesTable = getAllVehiclesAround()
        if #vehiclesTable <= 0 then
            resellerMenu:Remove()
        end
    end

    local lerpVehicle = 1
    function vehicleModel:DrawModel()
        local curparent = self
        local leftx, topy = self:LocalToScreen(0, 0)
        local rightx, bottomy = self:LocalToScreen(self:GetWide(), self:GetTall())
        while (curparent:GetParent() != nil) do
            curparent = curparent:GetParent()
    
            local x1, y1 = curparent:LocalToScreen(0, 0)
            local x2, y2 = curparent:LocalToScreen(curparent:GetWide(), curparent:GetTall())
    
            leftx = math.max(leftx, x1)
            topy = math.max(topy, y1)
            rightx = math.min(rightx, x2)
            bottomy = math.min(bottomy, y2)
            previous = curparent
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646
    
        render.SetScissorRect(leftx, topy, rightx, bottomy, true)
        
        for k,v in pairs(self.Vehicles or {}) do
            local color = v.RCDColor or color_white

            render.SetColorModulation(color.r/255, color.g/255, color.b/255)
            v:DrawModel()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

            if istable(v.wheels) then
                for k, wheel in ipairs(v.wheels) do
                    wheel:DrawModel()  
                end
            end       
        end
        
        local mn, mx = self.Entity:GetRenderBounds()
        local size = 0
        size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
        size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
        size = math.max(size, math.abs(mn.z) + math.abs(mx.z))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

        lerpVehicle = Lerp(FrameTime()*3, lerpVehicle, carouselId)
        
        vehicleModel:SetCamPos(Vector(200+size, 500*lerpVehicle-500, 110))
        vehicleModel:SetLookAt(Vector(0, 500*lerpVehicle-500, 0) + self.RCDLerpVector)

        render.SetScissorRect(0, 0, 0, 0, false)
    end
    
    sellVehicle = vgui.Create("RCD:SlideButton", resellerMenu)
    sellVehicle:SetSize(resellerMenu:GetWide()*0.972, RCD.ScrH*0.041)
    sellVehicle:SetPos(RCD.ScrW*0.008, RCD.ScrH*0.55)
    sellVehicle:SetText(RCD.GetSentence("resellerSell"):format(RCD.formatMoney(0)))
    sellVehicle:SetFont("RCD:Font:12")
    sellVehicle:SetTextColor(RCD.Colors["white"])
    sellVehicle:InclineButton(0)
    sellVehicle.MinMaxLerp = {50, 200}
    sellVehicle:SetIconMaterial(nil)
    sellVehicle:SetButtonColor(RCD.Colors["purple"])
    sellVehicle.DoClick = function()
        if not IsValid(selectedVehicle) then return end

        net.Start("RCD:Insurance")
            net.WriteUInt(1, 5)
            net.WriteEntity(selectedVehicle)
        net.SendToServer()
    end
    reloadPrice(vehiclesTable, sellVehicle)
    
    local closeLerp = 50
    local close = vgui.Create("DButton", resellerMenu)
    close:SetSize(RCD.ScrH*0.026, RCD.ScrH*0.026)
    close:SetPos(resellerMenu:GetWide()*0.945, RCD.ScrH*0.03)
    close:SetText("")
    close.Paint = function(self,w,h)
        closeLerp = Lerp(FrameTime()*5, closeLerp, (close:IsHovered() and 50 or 100))
        
        surface.SetDrawColor(ColorAlpha(RCD.Colors["white100"], closeLerp))
        surface.SetMaterial(RCD.Materials["icon_close"])
        surface.DrawTexturedRect(0, 0, w, h)
    end
    close.DoClick = function()
        resellerMenu:Remove()
    end
end

net.Receive("RCD:Insurance", function()
    local uInt = net.ReadUInt(4)

    if uInt == 1 then
        RCD.ResellerMenu()
    end
end)
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/client/cl_speedometers.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.7.6 (stable)
*/

local lerpEngine, lerpBelt, redEngine, lerpEngineRed = 0, 0, false, 0
local lerpColorNitro = table.Copy(RCD.Colors["purple"])

-- SUNSET PERF 22/12/2026 : RCD.DrawCircle garde un cercle par rayon exact ; pendant l'animation, chaque image en
-- ajoutait un jamais libere. Rayon arrondi au demi-pixel (la valeur exacte une fois l'animation finie).
local function rayonAnime(fRayon, fCible)
    if math.abs(fRayon - fCible) < 0.25 then return fCible end
    return math.Round(fRayon * 2) / 2
end

-- SUNSET PERF 22/12/2026 : arcs fixes du cadran gardes (une table par degre et par image avant), vides si le cadran
-- change de place ou de taille.
local tArcs, fArcX, fArcY, fArcTaille = {}
local function arcFixe(x, y, radius, angle_start, angle_end, color)
    if x != fArcX or y != fArcY or radius != fArcTaille then
        tArcs, fArcX, fArcY, fArcTaille = {}, x, y, radius
    end

    local tFin = tArcs[angle_start]
    if not tFin then
        tFin = {}
        tArcs[angle_start] = tFin
    end

    local poly = tFin[angle_end]
    if not poly then
        tFin[angle_end] = RCD.DrawComplexCircle(x, y, radius, angle_start, angle_end, color)
        return
    end

    draw.NoTexture()
    surface.SetDrawColor(color)
    surface.DrawPoly(poly)
end

hook.Add("HUDPaint", "RCD:HUDPaint:Speedometers", function()
    if not IsValid(RCD.LocalPlayer) then return end
    if not RCD.GetSetting("speedometerActivate", "boolean") then return end
    
    local plyVehc = RCD.LocalPlayer:GetVehicle()
    if not IsValid(plyVehc) then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
    
    local vehc = RCD.GetVehicle(plyVehc)
    if not IsValid(vehc) then return end

    if istable(simfphys) && isfunction(RCD.LocalPlayer.IsDrivingSimfphys) && RCD.LocalPlayer:IsDrivingSimfphys() && RCD.DefaultSettings["activateSimfphysSpeedometer"] then return end

    local unitChoose = RCD.GetSetting("unitChoose", "string")
    local speed = RCD.GetSpeedVehicle(vehc, unitChoose)
    local partSpeed = speed*0.01

    local speedoCount = RCD.GetSetting("speedometerCount", "number")
    local speedoSpace = RCD.GetSetting("speedometerSpace", "number")
    local speedoSize = RCD.GetSetting("speedometerSize", "number")

    local posx, posy = RCD.ScrW*RCD.GetSetting("speedometerPosX", "number"), RCD.ScrH*RCD.GetSetting("speedometerPosY", "number")
    local size = RCD.ScrH*0.0009*speedoSize

    -- SUNSET PERF 24/09/2026 : doublon avec sunseteasy_speedometer (compteur DHTML affiche dans les memes voitures).
    -- Quand celui-ci est a l'ecran, on ne dessine plus le cadran RCD (stencils + ~400 polygones/frame) ;
    -- les voyants moteur/ceinture plus bas restent affiches. Si le joueur masque le compteur Sunset
    -- (sunseteasy_speedo 0) ou s'il est absent, le cadran RCD revient comme avant.
    if not (SunsetSpeedo and SunsetSpeedo.Showing) then
    RCD.MaskStencil(function()
        RCD.DrawCircle(posx, posy, size*0.73, 0, 180, RCD.Colors["white"])
        for i=1, speedoCount do
            
            local radius = 180/speedoCount
            local space = i*radius

            arcFixe(posx, posy, size, space, space + speedoSpace, RCD.Colors["white"])
        end
    end, function()
        arcFixe(posx, posy, size, 1, 180, RCD.Colors["white120"])
    end, true)
    
    local nitro = RCD.GetNWVariables("RCDNitro", vehc)

    RCD.MaskStencil(function()
        RCD.DrawCircle(posx, posy, size*0.73, 0, 180, RCD.Colors["white"])
        for i=1, speedoCount do
            
            local radius = 180/speedoCount
            local space = i*radius
            
            arcFixe(posx, posy, size, space, space + speedoSpace, RCD.Colors["white"])
        end
    end, function()
        lerpColorNitro = RCD.LerpColor(FrameTime()*2, lerpColorNitro, (nitro and RCD.Colors["speedoRed"] or RCD.Colors["purple"]))

        RCD.DrawComplexCircle(posx, posy, size, 0, math.Clamp(180*partSpeed, 0, 180), lerpColorNitro)
    end, true)
    
    surface.SetDrawColor(RCD.Colors["white"])
    surface.SetMaterial(RCD.Materials["needle"])

    RCD.DrawTexturedRectRotatedPoint(posx, posy, RCD.ScrW*0.08, size*1.1, 90-math.Clamp(180*partSpeed, 0, 180), 0, -(size*1.1)/2)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 62b7440abd9cee197e0e6087b748ef8266a27118b45c36c949a7b37a23938c4f
    
    surface.SetDrawColor(RCD.Colors["white220"])
	surface.SetMaterial(RCD.Materials["gradient"])
	surface.DrawTexturedRect(posx-RCD.ScrH*0.3, posy-RCD.ScrH*0.45, RCD.ScrH*0.6, RCD.ScrH*0.6)

    local speedRound = math.Round(speed)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 62b7440abd9cee197e0e6087b748ef8266a27118b45c36c949a7b37a23938c4f

    surface.SetFont(RCD.CreateFonts(RCD.ScrH*0.005*(size*0.09), "Georama Light", 0, true))
    local fontSizeX, fontSizeY = surface.GetTextSize(unitChoose)

    
    draw.SimpleText(speedRound, RCD.CreateFonts(RCD.ScrH*0.005*(size*0.16), "Georama Black", 1000), posx, posy*0.975 - fontSizeY, RCD.Colors["white"], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText(unitChoose, RCD.CreateFonts(RCD.ScrH*0.005*(size*0.075), "Georama Light", 0, true), posx, posy*0.99, RCD.Colors["white120"], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end -- SUNSET PERF 24/09/2026 : fin du cadran RCD (cf. plus haut)

    local vehicleId = RCD.GetNWVariables("RCDVehicleId", vehc)
    local beltActivate = RCD.GetSetting("beltActivate", "boolean") && not RCD.GetVehicleParams(vehicleId, "disableBeltVehicle")

    --[[ Engine Module ]]
    if RCD.GetSetting("engineActivate", "boolean") && isfunction(vehc.GetDriver) && (vehc:GetDriver() == RCD.LocalPlayer) && not RCD.GetVehicleParams(vehicleId, "disableEngineVehicle") then
        local engineOn = hook.Run("RCD:CanChangeEngine", vehc)

        local posEngineX = (posx - size) - (beltActivate and RCD.ScrW*0.0001 or RCD.ScrW*0.0002)*size
        local sizeEngine = RCD.ScrW*0.00011*size
        local posEngineY = posy - (sizeEngine*(beltActivate and 3.5 or 1))
        
        local engineStatut = RCD.GetNWVariables("RCDEngine", vehc) && (engineOn != false)

        lerpEngine = Lerp(FrameTime()*5, lerpEngine, (engineStatut and sizeEngine or 0))
        
        RCD.DrawCircle(posEngineX, posEngineY, sizeEngine, 0, 360, RCD.Colors["white80248"])
        RCD.DrawCircle(posEngineX, posEngineY, rayonAnime(lerpEngine, engineStatut and sizeEngine or 0), 0, 361, RCD.Colors["purple"])

        lerpEngineRed = Lerp(FrameTime()*5, lerpEngineRed, (redEngine and sizeEngine or 0))

        RCD.DrawCircle(posEngineX, posEngineY, rayonAnime(lerpEngineRed, redEngine and sizeEngine or 0), 0, 361, RCD.Colors["speedoRed"])
        
        local iconSize = sizeEngine*0.9

        draw.SimpleText(string.upper(input.GetKeyName(RCD.GetSetting("engineKey", "number"))), RCD.CreateFonts(RCD.ScrH*0.005*(size*0.05), "Georama Bold", 1000), posEngineX-(iconSize*1.5), posEngineY-(sizeEngine*0.4), RCD.Colors["white120"], TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)

        surface.SetDrawColor(RCD.Colors["white"])
        surface.SetMaterial(RCD.Materials["engine"])
        surface.DrawTexturedRect(posEngineX-iconSize/2, posEngineY-iconSize/2, iconSize, iconSize)
    end
    
    --[[ Belt Module ]]
    if beltActivate then
        local posBeltX = (posx - size) - RCD.ScrW*0.0002*size
        local sizeBelt = RCD.ScrW*0.00011*size
        local posBeltY = posy - sizeBelt

        local securityBelt = RCD.GetNWVariables("RCDSecurityBelt", RCD.LocalPlayer)

        lerpBelt = Lerp(FrameTime()*5, lerpBelt, (securityBelt and sizeBelt or 0))

        RCD.DrawCircle(posBeltX, posBeltY, sizeBelt, 0, 360, RCD.Colors["white80248"])
        RCD.DrawCircle(posBeltX, posBeltY, rayonAnime(lerpBelt, securityBelt and sizeBelt or 0), 0, 361, RCD.Colors["purple"])
        
        local iconSize = sizeBelt*0.9
        draw.SimpleText(string.upper(input.GetKeyName(RCD.GetSetting("beltKey", "number"))), RCD.CreateFonts(RCD.ScrH*0.005*(size*0.05), "Georama Bold", 1000), posBeltX-(iconSize*1.5), posBeltY-(sizeBelt*0.4), RCD.Colors["white120"], TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        
        surface.SetDrawColor(RCD.Colors["white"])
        surface.SetMaterial(RCD.Materials["belt"])
        surface.DrawTexturedRect((posBeltX-iconSize/2), posBeltY-iconSize/2, iconSize, iconSize)
    end
end)

hook.Add("RCD:CanChangeEngine", "RCD:CanChangeEngine:Compatibilities", function(vehc)
    if not IsValid(vehc) then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    if vehc:WaterLevel() >= 2 then 
        local vehicleId = RCD.GetNWVariables("RCDVehicleId", vehc)
        local vehicleTable = RCD.GetVehicleInfo(vehicleId) or {}

        local options = vehicleTable["options"] or {}
        if options["isBoat"] then return end

        return false
    end

    local health, fuel = 100, 100
    if not vehc.IsSimfphyscar then
        if SVMOD && SVMOD:GetAddonState() && isfunction(vehc.SV_GetHealth) && isfunction(vehc.SV_GetFuel) then
            health = vehc:SV_GetHealth()
            fuel = vehc:SV_GetFuel()
        elseif VC && isfunction(vehc.VC_getHealth) && isfunction(vehc.VC_fuelGet) then
            health = vehc:VC_getHealth(true)        
            fuel = vehc:VC_fuelGet(true)
        end
    elseif vehc.IsSimfphyscar && isfunction(vehc.GetCurHealth) && isfunction(vehc.GetFuel) then
        health = vehc:GetCurHealth()
        fuel = vehc:GetFuel()
    end
    
    if fuel <= 0 then return false end
    if health <= 0 then return false end
end)

hook.Add("KeyPress", "RCD:KeyPress:CheckEngine", function(ply, key)
    if not IsValid(RCD.LocalPlayer) then return end

    local plyVehc = RCD.LocalPlayer:GetVehicle()
    if not IsValid(plyVehc) then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 84e90a8c49a6cc20013a6c91ac1f0df888213cf58c0015b4f8a5edb4ba00fca8

    local vehc = RCD.GetVehicle(plyVehc)
    if not IsValid(vehc) then return end

    local engineOn = hook.Run("RCD:CanChangeEngine", vehc)
    local engineStatut = RCD.GetNWVariables("RCDEngine", vehc) && (engineOn != false)

    if key == IN_FORWARD && not redEngine && not engineStatut && not RCD.GetVehicleParams(vehicleId, "disableEngineVehicle") then
        redEngine = true

        timer.Simple(0.7, function()
            redEngine = false
        end)
    end
end)
]=])

