-- oink.industries
-- lua source: addons/lp_tueur_serie/lua/lp_tueur_serie/sh_adaptation.lua
-- lp_tueur_serie — réglage de « dex » : langue, durées, prix, métier. SERVEUR + CLIENT.
-- « dex » range sa configuration dans les tables globales DEX_CONFIG et DEX_LANG (lua/autorun/sh_dex_config.lua).
-- On écrit dedans après son chargement ; aucun de ses fichiers n'est touché.

local S = LPSerie
local cfg = S.Config

function S.Log(fmt, ...)
    print("[lp_tueur_serie] " .. string.format(fmt, ...))
end
local log = S.Log

---------------------------------------------------------------- métier
local idMetier, prochainEssai = nil, 0

-- Numéro d'équipe du métier (cherché par son nom dans RPExtraTeams, gardé une fois trouvé).
function S.IdMetier()
    if idMetier then return idMetier end
    local t = SysTime()
    if t < prochainEssai then return nil end
    prochainEssai = t + 5
    for i, job in pairs(RPExtraTeams or {}) do
        if istable(job) and job.name == cfg.Metier then idMetier = job.team or i break end
    end
    return idMetier
end

function S.EstTueur(ply)
    if not (IsValid(ply) and ply:IsPlayer()) then return false end
    local id = S.IdMetier()
    return id ~= nil and ply:Team() == id
end

---------------------------------------------------------------- configuration de « dex »
-- Objet de la boutique -> clé du texte qui lui sert de nom (les noms sont figés en anglais au chargement de « dex »).
local NOMS_OBJETS = {
    dex_box = "box_print_name", dex_bed = "table_print_name",
    dex_syringe = "syringe_printname", dex_butcher_knife = "knife_printname",
}

-- Renvoie false si « dex » n'est pas chargé.
function S.Appliquer()
    local d, l = DEX_CONFIG, DEX_LANG
    if not (istable(d) and istable(l)) then return false end

    if istable(l[cfg.Langue]) then
        d.Language = cfg.Langue
        for cle, texte in pairs(cfg.Textes or {}) do l[cfg.Langue][cle] = texte end
    end

    d.RagdollTimeMin = math.min(cfg.SedationMin, cfg.SedationMax)
    d.RagdollTimeMax = math.max(cfg.SedationMin, cfg.SedationMax)
    d.TimeToGetUp    = cfg.Table
    d.TimeBag        = cfg.Sac
    d.OnlyJob        = true                 -- la boutique refuse tout autre métier
    d.BoxSwep        = cfg.MainsVides
    d.AllowedChatCommands = cfg.ChatAutorise
    if not cfg.SanteMentale.Actif then
        d.SanitySystemEnabled = false
        d.SanityEnableEffects = false
    end

    -- « dex » compare l'équipe du joueur à TEAM_SERIALKILLER, le métier de son propre module (coupé ici).
    d.IsSerialKiller = S.EstTueur

    for _, objet in ipairs(d.ItemsToBuy or {}) do
        local classe = objet.entidade
        local prix = cfg.Prix[classe]
        if isnumber(prix) then objet.price = math.Clamp(math.floor(prix), 0, 65000) end
        if NOMS_OBJETS[classe] and isfunction(l.Get) then objet.name = l.Get(NOMS_OBJETS[classe]) end
    end
    return true
end

-- Noms affichés des armes et des entités : « dex » les lit au moment où chaque fichier se charge.
local ARMES = {
    dex_syringe       = { PrintName = "syringe_printname", Purpose = "syringe_instructions" },
    dex_butcher_knife = { PrintName = "knife_printname", Instructions = "knife_instructions" },
    dex_phone         = { PrintName = "placer_print_name", Instructions = "placer_instructions" },
    dex_w_bag         = { PrintName = "bag_print_name", Purpose = "bag_instructions" },
    dex_w_glass       = { PrintName = "glass_printname" },
}
local ENTITES = {
    dex_bag = "bag_print_name", dex_box = "box_print_name", dex_bed = "table_print_name",
    dex_memorial = "memorial", dex_glass = "glass_printname",
}

function S.Noms()
    if not (istable(DEX_LANG) and isfunction(DEX_LANG.Get)) then return end
    for classe, champs in pairs(ARMES) do
        local arme = weapons.GetStored(classe)
        if arme then
            for champ, cle in pairs(champs) do arme[champ] = DEX_LANG.Get(cle) end
        end
    end
    for classe, cle in pairs(ENTITES) do
        local e = scripted_ents.GetStored(classe)
        if e and e.t then e.t.PrintName = DEX_LANG.Get(cle) end
    end
end

---------------------------------------------------------------- chargement
-- 1) Avant que DarkRP charge ses modules : on coupe le module de « dex » qui crée le métier « Serial Killer ».
--    DarkRP appelle ce hook juste avant de lire la liste des modules désactivés. Ne rien renvoyer ici :
--    une valeur renvoyée empêcherait DarkRP de charger ses modules et jobs.lua.
hook.Add("DarkRPFinishedLoading", "LPSerie.Avant", function()
    local gm = GM or GAMEMODE
    if cfg.ModuleMetierDex and istable(gm) and istable(gm.Config) then
        gm.Config.DisabledCustomModules = gm.Config.DisabledCustomModules or {}
        gm.Config.DisabledCustomModules[cfg.ModuleMetierDex] = true
    end
    S.Appliquer()
    if SERVER and S.InstallerTot then S.InstallerTot() end
end)

-- 2) Une fois les métiers créés : contrôle.
hook.Add("postLoadCustomDarkRPItems", "LPSerie.Apres", function()
    S.Appliquer()
    idMetier, prochainEssai = nil, 0

    local id = rawget(_G, "TEAM_SERIALKILLER")
    local metierDex = id and RPExtraTeams and RPExtraTeams[id]
    if istable(metierDex) and metierDex.name ~= cfg.Metier then
        -- Le module n'a pas pu être coupé : son métier est rendu inaccessible, et on le dit.
        S.MetierDexCharge = true
        metierDex.customCheck = function() return false end
        metierDex.CustomCheckFailMsg = "Métier remplacé par « " .. cfg.Metier .. " »."
        if SERVER then
            log("ATTENTION : le métier « %s » de dex est encore chargé (il est bloqué). Ajoute dans darkrp_config/settings.lua :",
                tostring(metierDex.name))
            log("    GM.Config.DisabledCustomModules[\"%s\"] = true", tostring(cfg.ModuleMetierDex))
        end
    end
    if SERVER and istable(DEX_CONFIG) and not S.IdMetier() then
        log("ATTENTION : métier « %s » introuvable. Colle le bloc fourni dans jobs.lua (le nom doit être exact).", cfg.Metier)
    end
end)

-- 3) Serveur démarré : armes et entités de « dex » enregistrées.
function S.Demarrer()
    if not S.Appliquer() then
        if SERVER then log("addon « dex » introuvable : rien n'est adapté.") end
        return
    end
    S.Noms()
    if SERVER and S.Installer then S.Installer() end
end

hook.Add("Initialize", "LPSerie.Init", function()
    timer.Simple(0, S.Demarrer)
    -- « dex » remplit sa liste d'équipes dans une minuterie de son côté : on repasse après elle.
    timer.Simple(3, function()
        if not istable(DEX_CONFIG) then return end
        DEX_CONFIG.AllowedSerialKillerTeams = { S.IdMetier() }
        S.Appliquer()
    end)
end)

-- Rechargement du fichier serveur en marche (serveur de dev).
if GAMEMODE then timer.Simple(0, S.Demarrer) end

