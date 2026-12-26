-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/shared/sh_weapons.lua
--[[ LimuleLib v2 — abstraction des bases d'armes.
     Le HUD (et n'importe quel addon) ne doit jamais parler TFA, MW ou ARC9 en
     dur : on demande ici un descripteur normalise (chargeur, reserve, mode de
     tir, arme secondaire...) et chaque base d'armes est branchee via un
     adaptateur. Ajouter une base = enregistrer un adaptateur, rien d'autre.

     Utilisation cote consommateur :
         local info = LimuleLib.Weapons.GetInfo(wep, ply)
         if info and info.hasClip then ... info.clip, info.maxClip, info.reserve

     Utilisation cote integration :
         LimuleLib.Weapons.RegisterBase("arc9", { Priority = 10, Detect = ..., GetFireMode = ... })

     Ce fichier ne connait le nom d'aucune API tierce. Les adaptateurs vivent
     dans le module limulelib/modules/weaponbases/ (un sh_<base>.lua par base) ;
     seul le fallback moteur reste ici, parce qu'il doit exister meme si le
     module est absent ou desactive.
]]

LimuleLib = LimuleLib or {}
LimuleLib.Weapons = LimuleLib.Weapons or {}

local Weapons = LimuleLib.Weapons
local dbg = LimuleLib.Debugger and LimuleLib.Debugger("weapons") or function() end

Weapons.Bases = Weapons.Bases or {}       -- id -> adaptateur
Weapons.AttachmentFilters = Weapons.AttachmentFilters or {} -- id -> fonction

local sorted = nil   -- adaptateurs tries par priorite decroissante
local cache = {}     -- classe d'arme -> adaptateur

-- === Registre ==============================================================

--[[ Enregistre une base d'armes.
     def.Detect(wep)  : obligatoire, renvoie true si l'arme releve de cette base.
     def.Priority     : plus grand = teste en premier (defaut 10 ; le fallback
                        moteur est a 0).
     Methodes optionnelles, toutes appelees en (def, wep, ply) et complementees
     par le fallback moteur si absentes :
        GetClip, GetMaxClip, GetReserve, GetFireMode, GetSecondary,
        IsJammed, IsBusy, IsSecondaryActive, IsBipodDeployed, IsBipodAvailable,
        IsSafe, GetHeat, GetHints
]]
function Weapons.RegisterBase(id, def)
    if not id or not istable(def) then return end
    if not isfunction(def.Detect) then
        dbg("adaptateur '", tostring(id), "' sans Detect, ignore")
        return
    end

    def.ID = id
    def.Priority = def.Priority or 10

    Weapons.Bases[id] = def
    sorted = nil
    cache = {}
end

local function getSorted()
    if sorted then return sorted end

    sorted = {}
    for _, def in pairs(Weapons.Bases) do
        sorted[#sorted + 1] = def
    end
    table.sort(sorted, function(a, b) return a.Priority > b.Priority end)

    return sorted
end

-- Adaptateur correspondant a une arme (resultat mis en cache par classe).
function Weapons.Get(wep)
    if not IsValid(wep) then return nil end

    local class = wep:GetClass()
    local hit = cache[class]
    if hit ~= nil then return hit or nil end -- false = miss deja constate

    for _, def in ipairs(getSorted()) do
        local ok, match = pcall(def.Detect, wep)
        if ok and match then
            cache[class] = def
            return def
        end
    end

    cache[class] = false
    return nil
end

-- Identifiant de la base d'une arme ("engine", "tfa", "arc9"...), nil si aucune.
function Weapons.GetID(wep)
    local def = Weapons.Get(wep)
    return def and def.ID or nil
end

-- Test direct : LimuleLib.Weapons.IsBase(wep, "arc9")
function Weapons.IsBase(wep, id)
    return Weapons.GetID(wep) == id
end

-- === Descripteur normalise =================================================

local info = {} -- table reutilisee : valide jusqu'au prochain appel de GetInfo

local function call(def, name, wep, ply)
    local fn = def[name]
    if not fn then return nil end

    local ok, a, b, c = pcall(fn, def, wep, ply)
    if not ok then
        dbg(def.ID, ".", name, " a plante : ", tostring(a))
        return nil
    end

    return a, b, c
end

--[[ Descripteur normalise de l'arme active. Champs :
        base            id de l'adaptateur
        printName       nom affichable
        hasClip         true si l'arme a un chargeur a afficher
        clip/maxClip    munitions dans le chargeur / taille du chargeur
        reserve         munitions en reserve
        secondary       { clip, maxClip, reserve } ou nil (lance-grenades, akimbo...)
        secondaryActive true si l'arme secondaire est celle en main
        fireMode        libelle du mode de tir ("" si non gere)
        jammed          arme enrayee
        busy            action en cours (rechargement, changement d'arme...)
        bipod           bipied deploye (false si la base ne gere pas)
        bipodAvailable  bipied deployable ici et maintenant
        safe            arme en surete (false si la base ne gere pas)
        heat            surchauffe 0-1, ou nil si l'arme n'en a pas
        heatLocked      surchauffe atteinte : l'arme refuse de tirer
        hints           aides contextuelles, ou nil :
                        { { binds = {"+reload"}, action = "...", alert = bool } }
                        On renvoie les BINDS, pas des noms de touches : traduire
                        une touche est une affaire d'UI (LimuleLib.UI.GetInputName),
                        et le descripteur doit rester utilisable hors HUD.
     `out` optionnel : table a remplir, sinon une table interne reutilisee. ]]
function Weapons.GetInfo(wep, ply, out)
    if not IsValid(wep) then return nil end

    local def = Weapons.Get(wep)
    if not def then return nil end

    ply = ply or wep:GetOwner()

    local t = out or info
    t.base = def.ID
    t.printName = wep:GetPrintName()

    local clip = call(def, "GetClip", wep, ply)
    local maxClip = call(def, "GetMaxClip", wep, ply)
    local reserve = call(def, "GetReserve", wep, ply)

    t.clip = clip or 0
    t.maxClip = maxClip or -1
    t.reserve = reserve or 0
    t.hasClip = t.maxClip > -1

    local sClip, sMax, sReserve = call(def, "GetSecondary", wep, ply)
    if sMax and sMax > 0 then
        t.secondary = t.secondary or {}
        t.secondary.clip = sClip or 0
        t.secondary.maxClip = sMax
        t.secondary.reserve = sReserve or 0
    else
        t.secondary = nil
    end

    t.secondaryActive = call(def, "IsSecondaryActive", wep, ply) == true
    t.fireMode = call(def, "GetFireMode", wep, ply) or ""
    t.jammed = call(def, "IsJammed", wep, ply) == true
    t.busy = call(def, "IsBusy", wep, ply) == true
    t.bipod = call(def, "IsBipodDeployed", wep, ply) == true
    t.bipodAvailable = call(def, "IsBipodAvailable", wep, ply) == true
    t.safe = call(def, "IsSafe", wep, ply) == true

    -- nil (et pas 0) quand l'arme n'a pas de surchauffe : le HUD peut ainsi
    -- distinguer "pas de jauge a afficher" de "jauge a zero".
    local heat, heatLocked = call(def, "GetHeat", wep, ply)
    t.heat = isnumber(heat) and heat or nil
    t.heatLocked = heatLocked == true

    local hints = call(def, "GetHints", wep, ply)
    t.hints = (istable(hints) and #hints > 0) and hints or nil

    return t
end

-- === Filtres d'attachements ================================================
-- Point d'accroche generique : le contenu de jeu (liste blanche d'epoque,
-- restrictions par job...) s'enregistre ici, la lib ne decide de rien.

function Weapons.RegisterAttachmentFilter(id, fn)
    if not id or not isfunction(fn) then return end
    Weapons.AttachmentFilters[id] = fn
end

function Weapons.RemoveAttachmentFilter(id)
    Weapons.AttachmentFilters[id] = nil
end

-- true si tous les filtres acceptent l'attachement (aucun filtre = autorise).
function Weapons.IsAttachmentAllowed(wep, attachment, ply)
    for id, fn in pairs(Weapons.AttachmentFilters) do
        local ok, allowed = pcall(fn, wep, attachment, ply)
        if not ok then
            dbg("filtre d'attachement '", tostring(id), "' a plante : ", tostring(allowed))
        elseif allowed == false then
            return false
        end
    end

    return true
end

-- === Adaptateur : moteur (fallback) ========================================
-- Reste dans le coeur : c'est le chemin de degradation quand aucune base tierce
-- ne reconnait l'arme, ou quand le module weaponbases est absent.

Weapons.RegisterBase("engine", {
    Priority = 0,

    Detect = function() return true end,

    GetClip = function(_, wep)
        local maxClip = wep:GetMaxClip1()
        if maxClip <= 0 then
            -- Armes sans chargeur (grenades, lance-roquettes) : on affiche le
            -- stock de munitions a la place du chargeur.
            local ammoType = wep:GetPrimaryAmmoType()
            local owner = wep:GetOwner()
            if ammoType ~= -1 and IsValid(owner) then
                return owner:GetAmmoCount(ammoType)
            end
        end

        return wep:Clip1()
    end,

    GetMaxClip = function(_, wep)
        return wep:GetMaxClip1()
    end,

    GetReserve = function(_, wep, ply)
        local ammoType = wep:GetPrimaryAmmoType()
        if ammoType == -1 or not IsValid(ply) then return 0 end
        if wep:GetMaxClip1() <= 0 then return 0 end -- deja affiche comme chargeur

        return ply:GetAmmoCount(ammoType)
    end,
})

