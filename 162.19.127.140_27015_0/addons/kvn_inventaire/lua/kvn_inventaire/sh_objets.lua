-- oink.industries
-- lua source: addons/kvn_inventaire/lua/kvn_inventaire/sh_objets.lua


local I = KvnInv
local cfg = I.Config

I.CLASSE_SAC = "kvn_sac"


I.Genres = { "arme", "munition", "nourriture", "objet" }
I.CodeGenre = { arme = 1, munition = 2, nourriture = 3, objet = 4 }
I.Actions = {
    arme       = { "Équiper", "Lâcher" },
    munition   = { "Utiliser", "Poser" },
    nourriture = { "Manger", "Poser" },
    objet      = { "Poser" },
}


I.OP = { TOUT = 0, CASES = 1, MESSAGE = 2, OUVRIR = 3 }

I.ACT = { UTILISER = 1, POSER = 2, DONNER = 3, DEPLACER = 4, RANGER = 5, DETRUIRE = 6 }

I.MSG = { INFO = 0, OK = 1, ERREUR = 2 }

I.BITS_CASE = 6

function I.Capacite(ply)
    local bonus = IsValid(ply) and cfg.CasesBonus[ply:GetUserGroup()] or 0
    return math.Clamp(cfg.Cases + (tonumber(bonus) or 0), 1, 60)
end



I.COFFRE = { OUVRIR = 0, CASES = 1, FERMER = 2 }
I.ACT_COFFRE = { DEPOSER = 1, RETIRER = 2, DEPLACER = 3, FERMER = 4 }

function I.CapaciteCoffre(ply)
    local cc = cfg.Coffre or {}
    local bonus = IsValid(ply) and cc.CasesBonus and cc.CasesBonus[ply:GetUserGroup()] or 0
    return math.Clamp((cc.Cases or 15) + (tonumber(bonus) or 0), 1, 60)
end


local autorisees = {}
function I.ClasseAutorisee(classe)
    local r = autorisees[classe]
    if r ~= nil then return r end
    r = true
    local noire = GAMEMODE and GAMEMODE.Config and GAMEMODE.Config.PocketBlacklist
    if cfg.ClassesInterdites[classe] or (noire and noire[classe]) then
        r = false
    else
        for _, motif in ipairs(cfg.MotifsInterdits) do
            if string.find(classe, motif, 1, true) then r = false break end
        end
    end
    autorisees[classe] = r
    return r
end


local NOMS_ARMES = {
    weapon_pistol = "Pistolet 9 mm", weapon_357 = ".357 Magnum", weapon_smg1 = "MP7",
    weapon_shotgun = "Fusil à pompe", weapon_ar2 = "Fusil à impulsion", weapon_crossbow = "Arbalète",
    weapon_crowbar = "Pied-de-biche", weapon_frag = "Grenade", weapon_rpg = "Lance-roquettes",
    weapon_slam = "Charge explosive", weapon_stunstick = "Matraque électrique", weapon_bugbait = "Phéropode",
}

function I.NomArme(classe)
    if NOMS_ARMES[classe] then return NOMS_ARMES[classe] end
    local t = weapons.GetStored(classe)
    local nom = t and t.PrintName
    if isstring(nom) and nom ~= "" and nom ~= "Scripted Weapon" then
        if nom:sub(1, 1) == "#" then
            nom = CLIENT and language.GetPhrase(nom:sub(2)) or classe
        end
        return nom
    end
    return classe
end


local nomsF4
function I.NomEntite(ent)
    local classe = ent:GetClass()
    if not nomsF4 then
        nomsF4 = {}
        for _, e in ipairs(DarkRPEntities or {}) do
            if e.ent and e.name and not nomsF4[e.ent] then nomsF4[e.ent] = e.name end
        end
    end
    if nomsF4[classe] then return nomsF4[classe] end
    local nom = ent.PrintName
    if isstring(nom) and nom ~= "" then
        if nom:sub(1, 1) == "#" then return CLIENT and language.GetPhrase(nom:sub(2)) or classe end
        return nom
    end
    return classe
end


local function brancherDarkRP()
    local gc = GAMEMODE and GAMEMODE.Config
    if not gc or not gc.DefaultWeapons then return end
    if cfg.RemplacerPoche then
        for k = #gc.DefaultWeapons, 1, -1 do
            if gc.DefaultWeapons[k] == "pocket" then table.remove(gc.DefaultWeapons, k) end
        end
    end
    if not table.HasValue(gc.DefaultWeapons, I.CLASSE_SAC) then table.insert(gc.DefaultWeapons, I.CLASSE_SAC) end
    gc.DisallowDrop = gc.DisallowDrop or {}
    gc.DisallowDrop[I.CLASSE_SAC] = true
end

hook.Add("loadCustomDarkRPItems", "KvnInv", function() brancherDarkRP() end)
hook.Add("InitPostEntity", "KvnInv_DarkRP", function() brancherDarkRP() end)
if GAMEMODE then brancherDarkRP() end


function I.ArmeRangeable(ply, w)
    if not IsValid(w) then return false end
    local classe = w:GetClass()
    if classe == I.CLASSE_SAC or cfg.ArmesInterdites[classe] then return false end
    local gc = GAMEMODE and GAMEMODE.Config
    if gc then
        if gc.DisallowDrop and gc.DisallowDrop[classe] then return false end
        if gc.DefaultWeapons and table.HasValue(gc.DefaultWeapons, classe) then return false end
        if gc.AdminWeapons and table.HasValue(gc.AdminWeapons, classe) then return false end
    end
    local job = ply.getJobTable and ply:getJobTable()
    if job and job.weapons and table.HasValue(job.weapons, classe) then return false end
    if SERVER and hook.Call("canDropWeapon", GAMEMODE, ply, w) == false then return false end
    return true
end





I.PartDestruction = 0.10
local prixF4
function I.PrixArme(classe)
    if not prixF4 or next(prixF4) == nil then
        prixF4 = {}
        for _, e in ipairs(CustomShipments or {}) do
            local p = tonumber(e.separate and e.pricesep) or ((tonumber(e.price) or 0) / math.max(tonumber(e.amount) or 1, 1))
            if isstring(e.entity) and p > 0 and not prixF4[e.entity] then prixF4[e.entity] = p end
        end
    end
    return prixF4[classe] or 0
end
function I.Reprise(classe)
    return math.floor(I.PrixArme(classe) * I.PartDestruction)
end

