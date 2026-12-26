-- oink.industries
-- lua source: addons/lbdh_capture/lua/lbdh_capture/cl_etat.lua
--[[ LBDH Capture - client : état reçu du serveur, détection de la zone où
     l'on se trouve, distribution des événements (HUD, sons, décor). ]]

LBDH_Capture = LBDH_Capture or {}
local C = LBDH_Capture

C.Zones = C.Zones or {}       -- [id] = zone (cle, nom, pos, formes, trous, secteur, owner, state, progress, raider, contested, disabled, nAl, nAx, flagIndex, posteYaw)
C.ZoneCourante = C.ZoneCourante or nil -- id de la zone où je suis
C.Ecouteurs = C.Ecouteurs or {}       -- [nom] = function(evt) : HUD, sons, postes

C.EVT = { DEBUT = 1, ANNULE = 2, CONTESTE = 3, FIN_CONTESTE = 4, CAPTURE = 5, SECTEUR = 6, ACTIVE = 7, DESACTIVE = 8,
          ENTREE = 20, SORTIE = 21, PROGRESSION = 22, GAIN = 23, SNAPSHOT = 24 }

function C.Ecouter(nom, fn)
    C.Ecouteurs[nom] = fn
end

local function Diffuser(evt)
    for nom, fn in pairs(C.Ecouteurs) do
        local ok, err = pcall(fn, evt)
        if not ok then ErrorNoHalt("[LBDH Capture] écouteur " .. nom .. " : " .. tostring(err) .. "\n") end
    end
end
C.Diffuser = Diffuser

function C.ProprietairesZones()
    local owners = {}
    for _, z in pairs(C.Zones) do owners[z.nomN] = z.owner or false end
    return owners
end

function C.MaFaction()
    return C.FactionDe(LocalPlayer())
end

local function LireDelta(z)
    z.owner     = C.FactionCode(net.ReadUInt(2))
    z.state     = net.ReadUInt(3)
    z.progress  = net.ReadUInt(7)
    z.raider    = C.FactionCode(net.ReadUInt(2))
    z.contested = net.ReadBool()
    z.disabled  = net.ReadBool()
    z.nAl       = net.ReadUInt(6)
    z.nAx       = net.ReadUInt(6)
    z.recu      = RealTime()
end

-- Réglages de la map envoyés en tête du snapshot (titre, ordre, bases, secteurs).
local function LireConfigMap()
    if not net.ReadBool() then return nil end
    local cfg = { titre = net.ReadString(), ordre = net.ReadBool(), bases = {}, secteurs = {} }
    if cfg.titre == "" then cfg.titre = nil end
    cfg.depart = C.FactionCode(net.ReadUInt(2)) or "Axe"
    for _, camp in ipairs({ "Alliés", "Axe" }) do
        if net.ReadBool() then cfg.bases[camp] = net.ReadVector() end
    end
    for i = 1, net.ReadUInt(5) do cfg.secteurs[i] = { nom = net.ReadString() } end
    return cfg
end

net.Receive("lbdh_capture_snapshot", function()
    C.ConfigMap = LireConfigMap()
    C.OrdreCoupe = net.ReadBool()
    local n = net.ReadUInt(8)
    local nouveaux = {}
    for i = 1, n do
        local id = net.ReadUInt(8)
        local z = C.Zones[id] or { id = id }
        z.cle = net.ReadString()
        z.nom = net.ReadString()
        z.pos = net.ReadVector()
        z.formes = C.Formes.Lire()
        z.trous = C.Formes.Lire()
        C.Formes.Preparer(z)
        local s = net.ReadUInt(5)
        z.secteur = s > 0 and s or nil
        local fi = net.ReadUInt(13)
        z.flagIndex = fi > 0 and fi or nil
        local yaw = net.ReadUInt(9)
        z.posteYaw = yaw < 511 and yaw or nil
        if z.posteYaw then
            z.posteCentre = net.ReadVector()
            local v = net.ReadUInt(2)
            z.posteVariante = v == 2 and "ligne" or (v == 1 and "leger" or "complet")
        else
            z.posteCentre, z.posteVariante = nil, nil
        end
        z.nomN = z.cle ~= "" and z.cle or C.Normaliser(z.nom)
        LireDelta(z)
        z.progressAff = z.progressAff or z.progress
        nouveaux[id] = z
    end
    C.Zones = nouveaux
    Diffuser({ type = C.EVT.SNAPSHOT })
end)

net.Receive("lbdh_capture_zone", function()
    local id = net.ReadUInt(8)
    local z = C.Zones[id]
    if not z then
        -- Zone inconnue : on lit quand même le message, puis on redemande tout.
        z = { id = id }
        LireDelta(z)
        net.Start("lbdh_capture_ready") net.SendToServer()
        return
    end
    local avant = { owner = z.owner, state = z.state, progress = z.progress, contested = z.contested }
    LireDelta(z)
    if avant.state ~= z.state or avant.owner ~= z.owner or avant.contested ~= z.contested then
        Diffuser({ type = "changement", zone = z, avant = avant })
    end
    if C.ZoneCourante == id then
        -- Paliers de progression pour les tics.
        local q0, q1 = math.floor(avant.progress / 25), math.floor(z.progress / 25)
        if q1 ~= q0 and z.progress > 0 and z.progress < 100 and (z.state == 3 or z.state == 4) then
            Diffuser({ type = C.EVT.PROGRESSION, zone = z })
        end
    end
end)

net.Receive("lbdh_capture_event", function()
    local typ = net.ReadUInt(4)
    local id = net.ReadUInt(8)
    local faction = C.FactionCode(net.ReadUInt(2))
    local z = C.Zones[id]
    local evt = { type = typ, zone = z, faction = faction }
    if typ == C.EVT.CAPTURE then
        evt.ancien = C.FactionCode(net.ReadUInt(2))
        evt.duree = net.ReadUInt(12)
        evt.participants = net.ReadUInt(6)
        evt.contestes = net.ReadUInt(4)
        if z then z.owner = faction end
    elseif typ == C.EVT.SECTEUR then
        evt.secteur = net.ReadUInt(5)
    end
    if not z then return end
    Diffuser(evt)
end)

-- Prêt : à l'entrée en jeu et après un rechargement à chaud de ce fichier.
local function Pret()
    if not IsValid(LocalPlayer()) then return end
    net.Start("lbdh_capture_ready") net.SendToServer()
end
hook.Add("InitPostEntity", "lbdh_capture_pret", function() timer.Simple(2, Pret) end)
timer.Simple(1, Pret)

--[[ Où suis-je ? Même test que le serveur (boîte du joueur contre les
     morceaux de la zone, pieds hors des trous), 5 fois par seconde. ]]
function C.ZoneContient(z, pos)
    return C.Formes.JoueurDans(z, pos)
end

local prochain = 0
hook.Add("Think", "lbdh_capture_position", function()
    local now = RealTime()
    if now < prochain then return end
    prochain = now + 0.2
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then
        if C.ZoneCourante then
            local z = C.Zones[C.ZoneCourante]
            C.ZoneCourante = nil
            if z then Diffuser({ type = C.EVT.SORTIE, zone = z }) end
        end
        return
    end
    -- Pieds du joueur ; dans un véhicule, on ne compte pas (comme le serveur).
    local pos = ply:GetPos()
    local trouve
    if not ply:InVehicle() then
        for id, z in pairs(C.Zones) do
            if C.ZoneContient(z, pos) then trouve = id break end
        end
    end
    if trouve ~= C.ZoneCourante then
        local ancienne = C.ZoneCourante and C.Zones[C.ZoneCourante]
        C.ZoneCourante = trouve
        if ancienne then Diffuser({ type = C.EVT.SORTIE, zone = ancienne }) end
        if trouve then Diffuser({ type = C.EVT.ENTREE, zone = C.Zones[trouve] }) end
    end
end)

-- Progression lissée : la valeur réseau saute par paliers, l'affichage suit
-- en douceur (et lit le drapeau mg_ctf quand il est visible, plus précis).
function C.ProgressionAffichee(z)
    local cible = z.progress
    if z.flagIndex then
        local flag = Entity(z.flagIndex)
        if IsValid(flag) and flag.GetProgress then cible = math.Clamp(flag:GetProgress(), 0, 100) end
    end
    z.progressAff = z.progressAff or cible
    local dt = FrameTime()
    z.progressAff = z.progressAff + (cible - z.progressAff) * math.min(1, dt * 6)
    return z.progressAff
end

function C.Distance(z)
    local ply = LocalPlayer()
    if not IsValid(ply) then return 0 end
    return ply:EyePos():Distance(z.pos) / (C.Config.HUD.UnitesParMetre or 52.49)
end

