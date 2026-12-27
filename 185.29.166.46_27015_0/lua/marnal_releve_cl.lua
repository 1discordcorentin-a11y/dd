-- oink.industries
-- lua source: lua/marnal_releve_cl.lua
-- Cote joueur : une moyenne toutes les 3 secondes, un envoi par minute environ.
-- Le travail fait a chaque image se limite a une horloge et quelques additions.
local R = MarnalReleve

local FENETRE = 3          -- secondes par mesure
local GEL = 0.25           -- au-dela, l'image est notee comme un gel
local SACCADE = 0.05       -- image d'au moins 50 ms...
local SACCADE_RATIO = 2.5  -- ...et 2,5 fois plus longue que la moyenne en cours
local ARRIVEE = 60         -- secondes apres l'arrivee, signalees a part (chargements)
local PROCHE = 2500 * 2500
local ENVOIS_PAR_ERREUR = 3
local ERREURS_DISTINCTES = 20
local ERREURS_CHARGEMENT = 5 -- erreurs differentes gardees avant que le joueur existe

local SysTime = SysTime
local floor, min, max, Clamp = math.floor, math.min, math.max, math.Clamp

local fenetres, gels, erreurs, vues = {}, {}, {}, {}
local nbErreurs = 0
local entete = false
local dernier                     -- heure de l'image precedente
local debut, images, somme, pire, saccades = 0, 0, 0, 0, 0
local milieu                      -- vue prise a mi-fenetre
local arrivee = SysTime()
local sansFocus = arrivee           -- derniere image avec le jeu en arriere-plan
local prochainEnvoi = arrivee + math.Rand(45, 75)

local function raz(t)
    debut, images, somme, pire, saccades, milieu = t, 0, 0, 0, 0, nil
end

-- Camera reelle : en vehicule ou sur une camera, elle est loin du corps du joueur.
local function vue(t)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local pos, ang = MainEyePos(), MainEyeAngles()
    local drapeaux = 0
    if ply.InVehicle and ply:InVehicle() then drapeaux = drapeaux + 1 end
    if ply:GetFOV() < 60 then drapeaux = drapeaux + 2 end
    if pos:DistToSqr(ply:EyePos()) > 22500 then drapeaux = drapeaux + 4 end
    if vgui.CursorVisible() then drapeaux = drapeaux + 8 end
    if t - arrivee < ARRIVEE then drapeaux = drapeaux + 16 end
    if not ply:Alive() then drapeaux = drapeaux + 32 end
    return { x = floor(pos.x), y = floor(pos.y), z = floor(pos.z), p = ang.p, l = ang.y, d = drapeaux, t = t }
end

local function compterProches(v)
    local ici, moi, joueurs, vehicules = Vector(v.x, v.y, v.z), LocalPlayer(), 0, 0
    for _, ply in player.Iterator() do
        if ply ~= moi and not ply:IsDormant() and ply:GetPos():DistToSqr(ici) < PROCHE then joueurs = joueurs + 1 end
    end
    if LVS and LVS.GetVehicles then
        local comptes = {} -- la liste de LVS peut contenir deux fois le meme vehicule
        for _, veh in pairs(LVS:GetVehicles()) do
            if IsValid(veh) and not comptes[veh] and not veh:IsDormant() and veh:GetPos():DistToSqr(ici) < PROCHE then
                comptes[veh] = true
                vehicules = vehicules + 1
            end
        end
    end
    return joueurs, vehicules
end

local function clore()
    local v = milieu
    if not v or images < 5 or #fenetres >= R.MAX_FENETRES then return end
    v.moy, v.pire, v.sac = somme / images, pire, saccades
    v.ping = LocalPlayer():Ping()
    local arme = LocalPlayer():GetActiveWeapon()
    v.arme = IsValid(arme) and not LocalPlayer():InVehicle() and arme:GetClass() or nil
    v.joueurs, v.vehicules = compterProches(v)
    fenetres[#fenetres + 1] = v
end

local function ecrireVue(v, t)
    net.WriteInt(Clamp(v.x, -32768, 32767), 16)
    net.WriteInt(Clamp(v.y, -32768, 32767), 16)
    net.WriteInt(Clamp(v.z, -32768, 32767), 16)
    net.WriteInt(Clamp(floor(v.p), -90, 90), 8)
    net.WriteUInt(floor((v.l % 360) / 2), 8)
    net.WriteUInt(v.d, 6)
    net.WriteUInt(Clamp(floor(t - v.t), 0, 255), 8)
end

local function reglage(nom)
    local cv = GetConVar(nom)
    return cv and cv:GetInt() or -1
end

local function envoyer(t)
    local aEnvoyer = {}
    for _, e in pairs(erreurs) do
        if e.nb > 0 and e.envois < ENVOIS_PAR_ERREUR and #aEnvoyer < R.MAX_ERREURS then aEnvoyer[#aEnvoyer + 1] = e end
    end
    if #fenetres == 0 and #gels == 0 and #aEnvoyer == 0 then return end

    net.Start("marnal_releve")
    net.WriteUInt(R.VERSION, 4)
    net.WriteBool(not entete)
    if not entete then
        entete = true
        net.WriteUInt(min(ScrW(), 16383), 14)
        net.WriteUInt(min(ScrH(), 16383), 14)
        net.WriteInt(Clamp(reglage("fps_max"), -1, 32767), 16)
        net.WriteInt(Clamp(reglage("mat_vsync"), -1, 7), 4)
        net.WriteInt(Clamp(reglage("mat_queue_mode"), -2, 7), 4)
        net.WriteInt(Clamp(reglage("gmod_mcore_test"), -1, 7), 4)
        net.WriteInt(Clamp(reglage("mat_picmip"), -8, 7), 4)
        net.WriteInt(Clamp(reglage("r_shadows"), -1, 7), 4)
        net.WriteInt(Clamp(reglage("mat_antialias"), -1, 31), 6)
        net.WriteBool(jit.arch == "x64")
    end
    -- Chaque nom d'arme part une seule fois par envoi, les mesures n'en portent que le numero.
    local armes, numeros = {}, {}
    for _, v in ipairs(fenetres) do
        if v.arme and not numeros[v.arme] and #armes < R.MAX_ARMES then
            armes[#armes + 1] = v.arme
            numeros[v.arme] = #armes
        end
    end
    net.WriteUInt(#armes, 4)
    for _, nom in ipairs(armes) do net.WriteString(string.sub(nom, 1, 64)) end

    net.WriteUInt(#fenetres, 5)
    for _, v in ipairs(fenetres) do
        ecrireVue(v, t)
        net.WriteUInt(Clamp(floor(v.moy * 10000 + 0.5), 0, 65535), 16) -- dixiemes de ms
        net.WriteUInt(Clamp(floor(v.pire * 1000 + 0.5), 0, 1023), 10)
        net.WriteUInt(min(v.sac, 63), 6)
        net.WriteUInt(Clamp(v.ping, 0, 2047), 11)
        net.WriteUInt(min(v.joueurs, 63), 6)
        net.WriteUInt(min(v.vehicules, 31), 5)
        net.WriteUInt(v.arme and (numeros[v.arme] or 15) or 0, 4)
    end
    net.WriteUInt(#gels, 4)
    for _, v in ipairs(gels) do
        ecrireVue(v, t)
        net.WriteUInt(min(floor(v.duree * 1000), 65535), 16)
    end
    net.WriteUInt(#aEnvoyer, 3)
    for _, e in ipairs(aEnvoyer) do
        ecrireVue(e.vue, t)
        net.WriteUInt(min(e.nb, 65535), 16)
        net.WriteString(e.texte)
        e.nb, e.envois = 0, e.envois + 1
    end
    net.SendToServer()
    fenetres, gels = {}, {}
end

hook.Add("Think", "Marnal.Releve", function()
    local t = SysTime()
    local avant = dernier
    dernier = t
    if not avant then raz(t) return end

    local dt = t - avant
    if not system.HasFocus() then sansFocus = t end
    if dt < GEL then
        images = images + 1
        somme = somme + dt
        if dt > pire then pire = dt end
        if dt > SACCADE and images > 5 and dt > SACCADE_RATIO * somme / images then saccades = saccades + 1 end
    elseif images > 0 and #gels < R.MAX_GELS and R.Actif:GetBool() and avant - sansFocus > 2 and not gui.IsGameUIVisible() then
        -- Un retour d'Alt-Tab fige l'image : ce n'est pas un gel de la carte.
        local v = vue(t)
        if v then
            v.duree = dt
            gels[#gels + 1] = v
        end
    end

    if not milieu then
        if t - debut < FENETRE / 2 then return end
        -- Jeu en arriere-plan ou menu Echap : le moteur ralentit de lui-meme, on ne mesure pas.
        if not R.Actif:GetBool() or not system.HasFocus() or gui.IsGameUIVisible() then raz(t) return end
        milieu = vue(t)
        if not milieu then raz(t) end
        return
    end
    if t - debut < FENETRE then return end

    if system.HasFocus() and not gui.IsGameUIVisible() then clore() end
    raz(t)
    if t >= prochainEnvoi then
        prochainEnvoi = t + math.Rand(45, 75)
        envoyer(t)
    end
end)

-- Le serveur ne l'envoie qu'a un superadmin qui a tape marnal_releve_temoin : une erreur volontaire chez lui seul.
net.Receive("marnal_releve", function()
    timer.Simple(0, function() error("TEMOIN RELEVE : erreur volontaire", 0) end)
end)

-- Ne renvoie rien : les autres suivis d'erreurs continuent de fonctionner.
hook.Add("OnLuaError", "Marnal.Releve", function(texte, _, pile)
    if not R.Actif:GetBool() then return end
    texte = tostring(texte)
    if string.find(texte, "marnal_releve_", 1, true) then return end -- jamais en boucle sur soi-meme
    local e = vues[texte]
    if e then e.nb = e.nb + 1 return end
    if nbErreurs >= ERREURS_DISTINCTES then return end
    -- Pendant le chargement le joueur n'existe pas encore : l'erreur est gardee, sans position, marquee « arrivee ».
    local v = vue(SysTime())
    if not v then
        if nbErreurs >= ERREURS_CHARGEMENT then return end
        v = { x = 0, y = 0, z = 0, p = 0, l = 0, d = 16, t = SysTime() }
    end
    nbErreurs = nbErreurs + 1

    local complet = texte
    if istable(pile) then
        for i = 1, min(#pile, 4) do
            local p = pile[i]
            complet = complet .. " < " .. tostring(p.File) .. ":" .. tostring(p.Line)
        end
    end
    e = { nb = 1, envois = 0, vue = v, texte = string.sub(complet, 1, R.TAILLE_ERREUR) }
    vues[texte] = e
    erreurs[#erreurs + 1] = e
end)

