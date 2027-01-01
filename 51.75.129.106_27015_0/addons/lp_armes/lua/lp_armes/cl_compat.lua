-- oink.industries
-- lua source: addons/lp_armes/lua/lp_armes/cl_compat.lua
--[[-------------------------------------------------------------------------
    lp_armes 1.1.4 : compatibilité client
    PAYDAY Bank Robbery (cl_pdrobbery.lua, hook HUDPaint « PDR_HUDPaint ») appelle entity:DrawHUD(x, y) sur toute
    entité visée qui a une fonction DrawHUD… y compris une arme posée au sol. Les armes TFA et FA:S ont un DrawHUD
    prévu seulement pour l'arme tenue par le joueur : sans porteur, TFA plante (hud.lua:1104 « KeyDown »), FA:S aussi
    (cl_hud.lua, self.Owner). Le DrawHUD de ces armes ne s'exécute donc plus que si l'arme est tenue par le joueur local.
    Aucun fichier de TFA, FA:S ou PAYDAY n'est modifié.
---------------------------------------------------------------------------]]
local BASES = { "tfa_gun_base", "fas2_base", "fas2_base_shotgun" }

local function concernee(classe)
    for _, b in ipairs(BASES) do
        if classe == b or weapons.IsBasedOn(classe, b) then return true end
    end
    return false
end

local function envelopper(t)
    if not istable(t) or not isfunction(t.DrawHUD) or t.LPArmesDrawHUD then return end
    local origine = t.DrawHUD
    t.DrawHUD = function(self, ...)
        local o = self.GetOwner and self:GetOwner()
        local moi = LocalPlayer()
        -- arme au sol, ou tenue par un autre joueur que soi (ou que celui qu'on observe) : rien à dessiner
        if not IsValid(o) or (o ~= moi and not (IsValid(moi) and moi:GetObserverTarget() == o)) then return end
        return origine(self, ...)
    end
    t.LPArmesDrawHUD = origine
end

local function appliquer()
    local n = 0
    for _, w in ipairs(weapons.GetList()) do
        local c = w.ClassName
        if isstring(c) and concernee(c) then
            local s = weapons.GetStored(c)
            if s and rawget(s, "DrawHUD") then envelopper(s) n = n + 1 end
        end
    end
    -- armes déjà créées (rechargement Lua)
    for _, e in ipairs(ents.GetAll()) do
        if IsValid(e) and e:IsWeapon() and concernee(e:GetClass()) and not e.LPArmesDrawHUD then envelopper(e:GetTable()) end
    end
    return n
end

hook.Add("Initialize", "LPArmes.Compat", function() appliquer() end)
hook.Add("OnReloaded", "LPArmes.Compat", function() appliquer() end)
if LPArmes.CompatFaite then appliquer() end
LPArmes.CompatFaite = true

---------------------------------------------------------------- 1.1.5 : réglage de l'arme dans la main
-- Pour corriger une arme FA:S mal placée (vue des autres / 3e personne), seulement sur son propre écran :
--   lp_armes_main                          affiche le réglage de l'arme en main
--   lp_armes_main <droite> <avant> <haut> [tangage lacet roulis]   essaie un réglage tout de suite
-- La ligne à recopier dans LPArmes.FAS.Main (sh_fas.lua) s'affiche dans la console. Aucun effet sur le serveur.
local function vec(t, i, defaut) local v = tonumber(t[i]) return v or defaut end
concommand.Add("lp_armes_main", function(_, _, args)
    local moi = LocalPlayer()
    local w = IsValid(moi) and moi:GetActiveWeapon()
    if not IsValid(w) or not w.IsFAS2Weapon then print("[lp_armes] prends une arme FA:S en main") return end
    local p, a = w.WMPos or Vector(), w.WMAng or Vector()
    if args[1] then
        p = Vector(vec(args, 1, p.x), vec(args, 2, p.y), vec(args, 3, p.z))
        a = Vector(vec(args, 4, a.x), vec(args, 5, a.y), vec(args, 6, a.z))
        local s = weapons.GetStored(w:GetClass())
        if s then s.WMPos, s.WMAng = p, a end
        for _, e in ipairs(ents.FindByClass(w:GetClass())) do e.WMPos, e.WMAng = p, a end
    end
    print(string.format('[lp_armes] %s = { pos = Vector(%g, %g, %g), ang = Vector(%g, %g, %g) },',
        w:GetClass(), p.x, p.y, p.z, a.x, a.y, a.z))
end)

---------------------------------------------------------------- 1.1.7 / 1.1.8 : éclair au canon FA:S en 3e personne
-- Effet fas2_ef_muzzleflash du pack de base FA:S (lua/effects/fas2_ef_muzzleflash/init.lua:23) : passe la TABLE
-- d'attache (position / angle) en 4e argument de ParticleEffect, qui attend une entité depuis les versions récentes
-- de Garry's Mod → erreur Lua à chaque tir quand le tireur se voit en 3e personne (et branche « sans modèle monde »
-- qui ne lisait jamais l'attache). Même effet, réenregistré sous le même nom : particules accrochées au modèle monde
-- de l'arme (ou sans parent), même lumière. Le fichier du pack n'est pas modifié.
local function creerEffet()
    local EFFECT = { LPArmes = true }
    function EFFECT:Init(ef)
        local CT = CurTime()
        self.DieTime = CT + 0.01
        local ent = ef:GetEntity()
        if not IsValid(ent) then return end
        local ply = ent.Owner
        if not IsValid(ply) or not ply:ShouldDrawLocalPlayer() then return end
        local w = ent.W_Wep
        local source = IsValid(w) and w or ent
        local idx = source:LookupAttachment("muzzle")
        local att = source:GetAttachment(idx and idx > 0 and idx or 1)
        if not att then return end
        local parent = IsValid(w) and w or nil
        local dt = ent.dt
        if dt and dt.Suppressed then
            ParticleEffect("muzzleflash_suppressed", att.Pos, att.Ang, parent)
            return
        end
        if isstring(ent.MuzzleEffect) then ParticleEffect(ent.MuzzleEffect, att.Pos, att.Ang, parent) end
        local dl = DynamicLight(self:EntIndex())
        if dl then
            dl.Pos = att.Pos
            dl.r, dl.g, dl.b = 255, 170, 0
            dl.Brightness = 1
            dl.Size = 32
            dl.Decay = 128
            dl.DieTime = CT + 0.1
        end
    end
    function EFFECT:Think() return false end
    function EFFECT:Render() end
    return EFFECT
end

-- 1.1.8 : la 1.1.7 réenregistrait l'effet à Initialize, mais le jeu charge lua/effects APRÈS (erreur toujours là).
-- Désormais effects.Register est enveloppé dès le chargement de lp_armes (autorun, avant lua/effects) : quand le
-- pack FA:S enregistre « fas2_ef_muzzleflash », c'est notre version qui est gardée. Réenregistrement aussi à
-- InitPostEntity + 2 s (secours) et au rechargement Lua. Ligne de contrôle dans la console du joueur.
local NOM = "fas2_ef_muzzleflash"
if not LPArmes.RegisterOrigine then
    LPArmes.RegisterOrigine = effects.Register
    effects.Register = function(t, nom, ...)
        if isstring(nom) and string.lower(nom) == NOM and not (istable(t) and t.LPArmes) then
            t = creerEffet()
            if not LPArmes.MuzzleAnnonce then
                LPArmes.MuzzleAnnonce = true
                print("[lp_armes] effet " .. NOM .. " du pack FA:S remplacé par la version corrigée")
            end
        end
        return LPArmes.RegisterOrigine(t, nom, ...)
    end
end
local function enregistrer() LPArmes.RegisterOrigine(creerEffet(), NOM) end
hook.Add("InitPostEntity", "LPArmes.FASMuzzle", function() timer.Simple(2, enregistrer) end)
hook.Add("Initialize", "LPArmes.FASMuzzle", function() timer.Simple(5, enregistrer) end)
if LPArmes.MuzzleFait then enregistrer() end   -- rechargement Lua
LPArmes.MuzzleFait = true

---------------------------------------------------------------- personnalisation FA:S (1.1.9, touche V depuis 1.1.14)
-- La touche C reste au menu C de lp_hud (NoAttachmentMenu côté client). V ouvre / ferme le mode personnalisation de
-- FA:S ; ensuite touches 1 à 9 = changer l'accessoire de l'emplacement, E = caractéristiques.
local function armeFAS()
    local moi = LocalPlayer()
    local w = IsValid(moi) and moi:GetActiveWeapon()
    if IsValid(w) and w.IsFAS2Weapon and istable(w.Attachments) and next(w.Attachments) ~= nil then return w end
end

local dernierBasculement = 0
local function basculer()
    local w = armeFAS()
    if not w or CurTime() - dernierBasculement < 0.4 then return end
    dernierBasculement = CurTime()
    if LPHud and LPHud.MenuC and LPHud.MenuC.Fermer then LPHud.MenuC.Fermer() end
    RunConsoleCommand("fas2_togglegunpimper")
    if not (w.dt and FAS_STAT_CUSTOMIZE and w.dt.Status == FAS_STAT_CUSTOMIZE) then
        chat.AddText(Color(120, 170, 255), "[Armes] ", Color(235, 235, 235),
            "Personnalisation : touches 1 à 9 pour changer d'accessoire, E pour les caractéristiques, "..LPArmes.NomAccessoires.." pour terminer.")
    end
end
concommand.Add("lp_armes_accessoires", basculer)

-- 1.1.14 (10/12, demande) : touche V au lieu du menu C (entrée « Accessoires de l'arme » retirée du menu C).
-- V est normalement liée à « noclip » : avec une arme FA:S réglable en main, V ouvre / ferme la personnalisation et le
-- noclip n'est pas lancé. Exception : déjà en noclip (le staff peut toujours en sortir avec V). Si V n'est liée à
-- rien, la touche marche quand même (PlayerButtonDown). Commande liable ailleurs : lp_armes_accessoires.
LPArmes.ToucheAccessoires, LPArmes.NomAccessoires = KEY_V, "V"
local function accessoiresActifs()
    return LPArmes.FAS and LPArmes.FAS.Accessoires and LPArmes.FAS.Accessoires.Actifs
end
hook.Add("PlayerBindPress", "LPArmes.AccessoiresV", function(ply, bind, presse)
    if LPArmes.ToucheAccessoires ~= KEY_V then return end
    if not presse or not isstring(bind) or not string.find(bind, "noclip", 1, true) then return end
    if not accessoiresActifs() or not armeFAS() or ply:GetMoveType() == MOVETYPE_NOCLIP then return end
    basculer()
    return true
end)
hook.Add("PlayerButtonDown", "LPArmes.AccessoiresV", function(ply, bouton)
    if bouton ~= LPArmes.ToucheAccessoires or ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
    local lien = input.LookupKeyBinding(KEY_V)
    if bouton == KEY_V and isstring(lien) and lien ~= "" then return end           -- V liée : PlayerBindPress s'en charge (ou autre usage)
    if vgui.GetKeyboardFocus() or gui.IsGameUIVisible() or (IsValid(vgui.GetHoveredPanel()) and vgui.CursorVisible()) then return end
    if accessoiresActifs() and armeFAS() then basculer() end
end)

-- 1.1.13 : en personnalisation, les touches 1 à 6 doivent aller à FA:S (changer l'accessoire de l'emplacement).
-- Le sélecteur d'armes de lp_hud prend aussi slot1 à slot6 et répond « true » : selon l'ordre des hooks, il passait
-- avant FA:S et les touches ouvraient le sélecteur au lieu de changer l'accessoire. On l'enveloppe : en mode
-- personnalisation, il laisse passer les touches de case ; le reste du temps, rien ne change.
local function enPersonnalisation()
    local w = armeFAS()
    return w ~= nil and w.dt ~= nil and FAS_STAT_CUSTOMIZE ~= nil and w.dt.Status == FAS_STAT_CUSTOMIZE
end
local function protegerSelecteur()
    local t = hook.GetTable().PlayerBindPress
    local f = t and t["LPHud.Selecteur"]
    if not isfunction(f) or f == LPArmes.SelecteurEnveloppe then return end
    local origine = f
    local env = function(ply, bind, presse)
        if isstring(bind) and string.match(bind, "^slot%d$") and enPersonnalisation() then return end
        local r = origine(ply, bind, presse)
        if r ~= nil then return r end
    end
    LPArmes.SelecteurEnveloppe = env
    hook.Add("PlayerBindPress", "LPHud.Selecteur", env)
end
hook.Add("Initialize", "LPArmes.SelecteurFAS", function() timer.Simple(1, protegerSelecteur) end)
timer.Simple(10, protegerSelecteur)

-- 1.1.12 : application sûre des accessoires FA:S côté client
-- FA:S applique FAS2_ATTACH à l'arme active du client sans vérifier l'emplacement : si l'arme vient d'être donnée
-- (changement de métier, apparition) le client tient encore une autre arme FA:S → wep.Attachments[g] = nil → erreur.
-- On attend (5 s au plus pour le message ciblé) que la bonne arme soit en main et possède l'emplacement, puis on appelle le code de FA:S.
local origineAttach, installer
local function faux(g, att)
    return { ReadShort = function() return g end, ReadString = function() return att end, Reset = function() end }
end
local function appliquer(g, att, idx, essais)
    local moi = LocalPlayer()
    local w = IsValid(moi) and moi:GetActiveWeapon()
    local pret = installer() and IsValid(w) and w.IsFAS2Weapon and istable(w.Attachments)
        and istable(w.Attachments[g]) and (not idx or w:EntIndex() == idx)
        and istable(FAS2_Attachments) and istable(FAS2_Attachments[att])
    if not pret then
        if essais > 0 then timer.Simple(0.1, function() appliquer(g, att, idx, essais - 1) end) end
        return
    end
    local t = w.Attachments[g]
    if not istable(t.last) then t.last = {} end
    local ok, err = pcall(origineAttach, faux(g, att))
    if not ok then ErrorNoHalt("[lp_armes] accessoire FA:S " .. tostring(att) .. " : " .. tostring(err) .. "\n") end
end

net.Receive("LPArmes.FAS.Monter", function()
    local idx, g, att = net.ReadUInt(16), net.ReadUInt(8), net.ReadString()
    appliquer(g, att, idx, 50)
end)

function installer()
    if origineAttach then return true end
    local tab = usermessage.GetTable and usermessage.GetTable()
    local h = tab and tab.FAS2_ATTACH
    if not (istable(h) and isfunction(h.Function)) then return false end
    if h.LPArmes then origineAttach = h.LPOrigine return origineAttach ~= nil end
    origineAttach = h.Function
    h.LPOrigine = origineAttach
    h.Function = function(um)                -- messages de FA:S lui-même (menu de personnalisation)
        local g, att = um:ReadShort(), um:ReadString()
        appliquer(g, att, nil, 10)
    end
    h.LPArmes = true
    return true
end
hook.Add("Initialize", "LPArmes.FASAttach", function() timer.Simple(2, installer) end)
timer.Simple(8, installer)

--[[ 1.2.1 (19/12) : rechargement des fusils à pompe FA:S
     Erreur remontée : « fas2_base_shotgun/shared.lua:291: attempt to call method 'RestartGesture' (a nil value) »
     à chaque rechargement. Le code partagé de FA:S appelle Entity:RestartGesture, qui n'existe que côté SERVEUR
     (wiki Facepunch : realm Server). Côté client, on ajoute une version qui joue le même geste sur le joueur avec
     Player:AnimRestartGesture (fonction client prévue pour ça) ; sur une autre entité, elle ne fait rien.
     Le fichier de FA:S n'est pas modifié. ]]
do
    local ENT = FindMetaTable("Entity")
    if ENT and not ENT.RestartGesture then
        function ENT:RestartGesture(act, addIfMissing, autokill)
            if self.AnimRestartGesture and isnumber(act) then
                self:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, act, autokill ~= false)
            end
        end
        LPArmes.RestartGestureClient = true
    end
end

-- FA:S 2, cl_model.lua:412 : le premier sprint (MoveType 1) peut
-- utiliser tan avant la première animation de marche.
local corriges = setmetatable({}, { __mode = "k" })
local function initialiserTan(f)
    if not (debug and debug.getupvalue and debug.setupvalue) then return false end
    for i = 1, 255 do
        local nom, val = debug.getupvalue(f, i)
        if not nom then break end
        if nom == "tan" then
            if val == nil then debug.setupvalue(f, i, 0) end
            return isnumber(select(2, debug.getupvalue(f, i)))
        end
    end
    return false
end

-- FA:S capture « local math = math » au chargement de cl_model.lua.
-- Même sans noms de variables, la table reste identifiable par son identité.
local function isolerSprint(f)
    if not (debug and debug.getupvalue and debug.setupvalue) then return false end
    for i = 1, 255 do
        local nom, val = debug.getupvalue(f, i)
        if not nom then break end
        if val == math then
            local limite = math.Clamp
            local prive = setmetatable({}, { __index = math })
            function prive.Clamp(v, bas, haut)
                if v == nil and bas == -0.4 and haut == 0.1 then return 0 end
                return limite(v, bas, haut)
            end
            debug.setupvalue(f, i, prive)
            return select(2, debug.getupvalue(f, i)) == prive
        end
    end
    return false
end

-- Certains clients ne permettent pas de modifier les variables capturées.
-- Filtrer alors sur la fonction exacte et les deux bornes du sprint.
local function secoursSprint(f)
    if not (debug and debug.getinfo) then return false end
    local cibles = LPArmes.SprintsFAS
    if not cibles then
        cibles = setmetatable({}, { __mode = "k" })
        LPArmes.SprintsFAS = cibles
        local limite = math.Clamp
        function math.Clamp(v, bas, haut)
            if v == nil and bas == -0.4 and haut == 0.1 then
                local appel = debug.getinfo(2, "f")
                if appel and cibles[appel.func] then return 0 end
            end
            return limite(v, bas, haut)
        end
    end
    cibles[f] = true
    return true
end

local function corrigerTanFAS(arme)
    local base = arme or weapons.GetStored("fas2_base")
    local f = base and base.PostDrawViewModel
    if not isfunction(f) then return false end
    if corriges[f] ~= nil then return corriges[f] end
    local ok, fait = pcall(initialiserTan, f)
    if not ok or not fait then ok, fait = pcall(isolerSprint, f) end
    if not ok or not fait then ok, fait = pcall(secoursSprint, f) end
    corriges[f] = ok and fait == true
    if not corriges[f] then
        ErrorNoHalt("[lp_armes] Impossible de corriger le sprint FA:S sur ce client.\n")
    end
    return corriges[f]
end
LPArmes.CorrigerTanFAS = corrigerTanFAS
hook.Add("InitPostEntity", "LPArmes.FASTan", function() corrigerTanFAS() end)
hook.Add("OnReloaded", "LPArmes.FASTan", function() corrigerTanFAS() end)
hook.Add("PlayerSwitchWeapon", "LPArmes.FASTan", function(ply, _, nouvelle)
    if ply == LocalPlayer() and IsValid(nouvelle) and nouvelle.IsFAS2Weapon then corrigerTanFAS(nouvelle) end
end)
-- Couvre aussi une arme déjà équipée et les classes qui ont leur propre copie.
hook.Add("PreDrawViewModel", "LPArmes.FASTan", function(_, _, arme)
    if IsValid(arme) and arme.IsFAS2Weapon and isfunction(arme.PostDrawViewModel)
        and corriges[arme.PostDrawViewModel] == nil then corrigerTanFAS(arme) end
end)
corrigerTanFAS()
