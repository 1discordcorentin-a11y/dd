-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/client/30_weapon.lua
--[[ Arme que tient le personnage de la fiche (LimuleUIScene:SetWeapon). Dans l'ordre :
       1. le réglage « Arme du personnage » du poste, s'il y en a un : une classe, ou « aucune » pour le laisser au repos ;
       2. l'arme principale la moins chère que le poste a à l'armurerie sans niveau requis (limule_kits : kit de base
          et JobAllowedWeapons au niveau 0) ; c'est l'arme standard du poste (Kar98k, Springfield, MP40, Garand…) ;
       3. sinon l'arme secondaire la moins chère au même niveau (médecins allemands : Luger P08) ;
       4. sinon une arme principale, puis secondaire, donnée par le job DarkRP ;
       5. sinon pas d'arme : le personnage reste au repos.
     Une arme qui n'est pas installée chez le joueur est ignorée (la règle passe à la suivante). Les outils (pelle,
     outil d'emplacement, jumelles…) ne sont jamais mis en main : seules les armes principales et secondaires comptent.
     Posture : arme baissée, en sécurité. ARC9 a sa propre posture de sécurité ; les autres armes prennent la posture
     GMod « passive » (deux mains, arme basse devant soi) ou « normal » pour un pistolet (bras le long du corps). ]]--

local F4 = LBDH.F4

local function installed(class)
    return isstring(class) and class ~= "" and weapons.GetStored(class) ~= nil
end

-- Principale, secondaire, ou nil (outil, équipement, inconnu). Le catalogue de limule_kits fait foi ; une arme qu'il
-- ne connaît pas est classée par son emplacement GMod (1 = pistolets, 2 et 3 = armes longues).
local function categoryOf(C, class)
    local data = C and C.WeaponDatabase and C.WeaponDatabase[class]
    if data then
        local cat = F4.KitWeaponCategory(C, class)
        return cat ~= "equipment" and cat or nil
    end

    local stored = weapons.GetStored(class)
    local slot = stored and tonumber(stored.Slot)
    if slot == 1 then return "secondary" end
    if slot == 2 or slot == 3 then return "primary" end
    return nil
end

F4.WeaponCategoryOf = categoryOf

local function costOf(C, class)
    local data = C and C.WeaponDatabase and C.WeaponDatabase[class]
    return tonumber(data and data.cost) or math.huge
end

-- La moins chère d'une catégorie (à prix égal, l'ordre alphabétique décide : même choix chez tous les joueurs).
local function cheapest(C, classes, wanted)
    local best, bestCost
    for _, class in ipairs(classes) do
        if categoryOf(C, class) == wanted then
            local cost = costOf(C, class)
            if not best or cost < bestCost or (cost == bestCost and class < best) then
                best, bestCost = class, cost
            end
        end
    end
    return best
end

-- Armes du poste sans niveau requis à l'armurerie, installées chez le joueur.
local function freeWeapons(C, job)
    local base, allowed = F4.KitJobWeapons(C, job.name)
    local list, seen = {}, {}

    local function add(class)
        if not seen[class] and installed(class) and not (F4.Config.KitHidden or {})[class] then
            seen[class] = true
            list[#list + 1] = class
        end
    end

    for class in pairs(base) do add(class) end
    for class, level in pairs(allowed) do
        if (tonumber(level) or 0) <= 0 then add(class) end
    end
    return list
end

--[[ Arme du personnage pour un job : classe (ou nil = au repos), et d'où vient le choix :
     "reglage", "armurerie", "job" ou nil. ]]--
function F4.CharacterWeapon(job)
    if not istable(job) then return nil end

    local set = F4.ConfiguredWeapon(job.name)
    if set == false then return nil, "reglage" end
    if isstring(set) and installed(set) then return set, "reglage" end

    local C = F4.KitConfig()
    if C then
        local free = freeWeapons(C, job)
        local pick = cheapest(C, free, "primary") or cheapest(C, free, "secondary")
        if pick then return pick, "armurerie" end
    end

    for _, wanted in ipairs({ "primary", "secondary" }) do
        for _, class in ipairs(istable(job.weapons) and job.weapons or {}) do
            if installed(class) and categoryOf(C, class) == wanted then return class, "job" end
        end
    end

    return nil
end

-- Options de LimuleUIScene:SetWeapon pour tenir l'arme baissée, en sécurité.
function F4.CharacterWeaponOpts(class)
    local swep = isstring(class) and weapons.Get(class)
    if not swep then return {} end
    -- ARC9 : sa pose de sécurité, et sa première prise en main (animation « ready ») à chaque arme montrée, avec
    -- ses sons à faible volume si les sons du menu sont activés. Coupée avec les transitions.
    if swep.ARC9 then
        return { safe = true, intro = F4.AnimTime(1) > 0, introSounds = F4.Config.Sounds and 0.35 or 0 }
    end

    local hold = string.lower(tostring(swep.HoldType or ""))
    local oneHand = hold == "pistol" or hold == "revolver" or hold == "normal" or hold == "duel"
        or categoryOf(F4.KitConfig(), class) == "secondary"
    return { holdtype = oneHand and "normal" or "passive" }
end

-- Diagnostic : l'arme retenue pour chaque poste connu, et pourquoi.
concommand.Add("lbdh_f4_weapons", function()
    local rows = {}
    for teamID, job in pairs(F4.GetJobs()) do
        if istable(job) and job.name and (job.regiment or job.side) and not job.f4Hidden then
            local class, why = F4.CharacterWeapon(job)
            rows[#rows + 1] = { teamID = teamID, name = F4.CleanJobName(job.name), class = class or "-", why = why or "aucune arme" }
        end
    end
    table.sort(rows, function(a, b) return a.teamID < b.teamID end)
    for _, r in ipairs(rows) do
        print(string.format("  %3d  %-44s %-26s %s", r.teamID, r.name, r.class, r.why))
    end
    F4.Log("%d poste(s) listés.", #rows)
end)

