-- oink.industries
-- lua source: addons/lp_inventaire/lua/lp_inventaire/sh_inventaire.lua
--[[-------------------------------------------------------------------------
    lp_inventaire : règles communes (partagé)
---------------------------------------------------------------------------]]
local cfg = LPInv.Config

LPInv.MAX_CASES = 6
-- actions du joueur (réseau : UInt4)
LPInv.OP = { DEPLACER = 1, DIVISER = 2, POSER = 3, UTILISER = 4, SAC_PRENDRE = 5, SAC_FERMER = 6,
             SORTIR = 7, RANGER = 8, DETRUIRE = 9 }

function LPInv.EstVIP(ply) return IsValid(ply) and ply:GetNW2Bool("LP_VIP", false) end

-- nombre de cases utilisables (les cases VIP d'un ancien VIP restent visibles mais verrouillées)
function LPInv.Ouvertes(ply)
    return math.min(LPInv.MAX_CASES, LPInv.EstVIP(ply) and cfg.CasesVIP or cfg.Cases)
end

-- deux objets peuvent-ils s'empiler ?
function LPInv.Empilables(a, b)
    if not a or not b or a.o ~= b.o or a.o == "arme" then return false end
    local d = LPInv.Def(a)
    return d ~= nil and d.pile > 1
end

-- est-ce une arme ou un objet illégal ?
function LPInv.EstArme(objet) local d = LPInv.Def(objet) return d ~= nil and d.arme == true end
function LPInv.EstIllegal(objet) local d = LPInv.Def(objet) return d ~= nil and d.illegal == true end

function LPInv.NomObjet(objet)
    local d = LPInv.Def(objet)
    return d and d.nom or "?"
end

---------------------------------------------------------------- ce qui se range dans le sac (partagé : le client affiche « Sur toi »)
local function armeDeMetier(ply, classe)
    for _, c in ipairs(GAMEMODE and GAMEMODE.Config and GAMEMODE.Config.DefaultWeapons or {}) do if c == classe then return true end end
    local job = ply.getJobTable and ply:getJobTable()
    for _, c in ipairs(job and job.weapons or {}) do if c == classe then return true end end
    -- autres armes « du métier » déclarées par un addon (ex. armes de service de lp_police)
    if hook.Run("LPInv_ArmeDeMetier", ply, classe) == true then return true end
    return false
end
LPInv.ArmeDeMetier = armeDeMetier

-- mains entravées : menotté / serflex (lp_police) ou mains en l'air / attaché au sol (lp_reddition)
function LPInv.Entrave(ply)
    if LPPolice and LPPolice.EstMenotte and LPPolice.EstMenotte(ply) then return true end
    if LPReddition and LPReddition.Entrave and LPReddition.Entrave(ply) then return true end
    return false
end

local cacheBase = {}
local function armeRangeable(classe)
    if cfg.ToutesLesArmes then return true end
    local v = cacheBase[classe]
    if v ~= nil then return v end
    v = cfg.ArmesRangeables[classe] == true
    if not v then
        for _, b in ipairs(cfg.BasesArmes) do
            if weapons.IsBasedOn(classe, b) then v = true break end
        end
    end
    cacheBase[classe] = v
    return v
end

-- outil du staff (Config.ArmesStaff + GM.Config.AdminWeapons de DarkRP) : ne se range jamais (1.4.1)
function LPInv.ArmeStaff(classe)
    if not isstring(classe) then return false end
    if cfg.ArmesStaff and cfg.ArmesStaff[classe] then return true end
    for _, c in ipairs(GAMEMODE and GAMEMODE.Config and GAMEMODE.Config.AdminWeapons or {}) do if c == classe then return true end end
    return false
end

-- → "arme", un id d'objet (serflex…), ou nil (ne se range pas : équipement, outil du staff, arme du métier…)
function LPInv.ClasseRangeable(ply, classe)
    if not isstring(classe) or cfg.Equipement[classe] or LPInv.ArmeStaff(classe) then return nil end
    local id = LPInv.ParSwep[classe]
    if id then return id end
    if armeDeMetier(ply, classe) then return nil end
    if armeRangeable(classe) then return "arme" end
    return nil
end

-- 1.7.0 : liste blanche (Config.ListeBlanche). → true si la classe (arme, objet ou entité) peut entrer dans le sac
function LPInv.ClasseAutorisee(classe)
    local lb = cfg.ListeBlanche
    if not lb or not lb.Active then return true end
    return isstring(classe) and lb.Classes[classe] == true
end

-- 1.8.1 : classe admise directement dans un coffre de véhicule (Config.CoffreVehicule.EntitesEnPlus)
function LPInv.EntiteCoffreVehicule(classe)
    local cv = cfg.CoffreVehicule
    return isstring(classe) and cv and cv.EntitesEnPlus and cv.EntitesEnPlus[classe] == true or false
end

-- un objet du sac peut-il aller dans un coffre de véhicule ? (armes et entités : liste blanche ; objets du sac : leur SWEP)
function LPInv.ObjetAutorise(it)
    if not istable(it) then return false end
    if it.o == "entite" and LPInv.EntiteCoffreVehicule(it.c) then return true end   -- 1.8.1
    if it.o == "arme" or it.o == "entite" then return LPInv.ClasseAutorisee(it.c) end
    local def = LPInv.Objets and LPInv.Objets[it.o]
    if def and def.swep then return LPInv.ClasseAutorisee(def.swep) end
    return true                         -- gilets pare-balles et autres objets propres au sac
end

-- ce qui peut aller dans le sac depuis les mains : → id (ou nil), service (true = arme du métier / dotation)
-- (ClasseRangeable garde son sens « arme ordinaire » : mort, reddition, fouille s'en servent)
function LPInv.RangeableSac(ply, classe)
    if not LPInv.ClasseAutorisee(classe) then return nil, false end
    local id = LPInv.ClasseRangeable(ply, classe)
    if id then return id, false end
    if cfg.ArmesDeService and isstring(classe) and not cfg.Equipement[classe] and not LPInv.ArmeStaff(classe) and armeDeMetier(ply, classe) then
        return "arme", true
    end
    return nil, false
end

function LPInv.EstService(it) return it ~= nil and it.o == "arme" and istable(it.d) and it.d.s == 1 end

