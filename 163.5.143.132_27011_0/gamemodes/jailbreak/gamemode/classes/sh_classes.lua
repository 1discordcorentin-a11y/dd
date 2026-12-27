-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/classes/sh_classes.lua
-- Classes of both sides (user 2026-12-22 and 23). Prisoners: miner, lockpicker, bomb maker, medic, handyman, smuggler,
-- pickpocket, docker, leader. Guards (user 2026-12-26): technician, jailer, electrician, medic, riot guard, customs, response team, gunsmith.
-- Rules: one class per side, kept for each (a prisoner's class stays once escaped), no free item at spawn (it could be farmed by
-- dying) except the medkit of the medics (user 2026-12-26: never dropped nor given, its recharge goes on through death, sv_medic.lua).
-- A change takes effect at the next life. Progress counts real actions and unlocks
-- titles (TAB and above the head, hud/cl_overhead.lua), a TAB icon and badges. The double XP bought with coins does not touch it.
-- Levels 1 to 50 (user 2026-12-25), computed from the counted actions. The advantage grows from ClassPerkStart to ClassConfig, its
-- full value, at level 10 and never goes over it: a veteran is not stronger than a player who has spent a few hours in the class.
-- Server: sv_classes.lua, sv_pickpocket.lua. Menu: cl_classes.lua + cl_classes_markup.lua, opened after picking a side (F4).
-- group = rebirths needed on this side to play the class (JailBreak.Rebirth below).
JailBreak.Classes = {
    -- steps: actions needed for the title (level 5), the TAB icon (level 10), the master title (level 20) (titles = { first, master })
    -- "Artificier" and "Bricoleur" are already titles of the career quests: do not use them as titles here.
    { side = "prisoner", id = "mineur", group = 0,     name = "Mineur",     short = "Gagne plus sur les roches",  unit = "roches cassées",
      steps = { 50, 250, 1000 },    titles = { "Gueule noire", "Maître mineur" } },
    { side = "prisoner", id = "crocheteur", group = 0, name = "Crocheteur", short = "Deux portes par crochet, et plus vite", unit = "portes crochetées",
      steps = { 10, 50, 200 },      titles = { "Monte-en-l'air", "Maître serrurier" } },
    { side = "prisoner", id = "artificier", group = 1, name = "Artificier", short = "Deux bombes à l'établi avec un allié",  unit = "obstacles explosés",
      steps = { 5, 25, 100 },       titles = { "Boutefeu", "Maître artificier" } },
    { side = "prisoner", id = "medecin", group = 0,    name = "Médecin",    short = "Commence avec une trousse de soin",  unit = "PV soignés",
      steps = { 500, 2500, 10000 }, titles = { "Toubib", "Médecin-chef" } },
    { side = "prisoner", id = "bricoleur", group = 1,  name = "Bricoleur",  short = "Son premier outil dure plus", unit = "obstacles cassés",
      steps = { 10, 50, 200 },      titles = { "Système D", "Maître bricoleur" } },
    { side = "prisoner", id = "contrebandier", group = 2, name = "Contrebandier", short = "Un kit de moins par arme", unit = "armes fabriquées",
      steps = { 5, 25, 100 },       titles = { "Passeur", "Baron du trafic" } },
    { side = "prisoner", id = "pickpocket", group = 2, name = "Pickpocket", short = "Vole la carte des gardiens", unit = "cartes volées",
      steps = { 3, 8, 20 },         titles = { "Doigts de fée", "Main invisible" } },
    { side = "prisoner", id = "docker",     group = 3, name = "Docker", short = "Gagne plus par caisse livrée", unit = "caisses livrées",
      steps = { 25, 100, 400 },     titles = { "Gros bras", "Roi des quais" } },
    { side = "prisoner", id = "meneur",     group = 3, name = "Meneur", short = "Ses alliés proches courent plus vite", unit = "exploits d'alliés proches",
      steps = { 15, 75, 300 },      titles = { "Grand frère", "Chef de bande" } },

    { side = "guard", id = "technicien", group = 0,  name = "Technicien",  short = "Sa clé répare 2 obstacles", unit = "obstacles réparés",
      steps = { 10, 50, 200 },      titles = { "Dépanneur", "Chef d'atelier" } },
    { side = "guard", id = "geolier", group = 0,     name = "Geôlier",     short = "Menotte sans attendre",      unit = "détenus menottés",
      steps = { 10, 50, 200 },      titles = { "Porte-clés", "Gardien-chef" } },
    { side = "guard", id = "electricien", group = 1, name = "Électricien", short = "Tase plus souvent et plus longtemps", unit = "détenus tasés",
      steps = { 10, 50, 200 },      titles = { "Court-circuit", "Haute tension" } },
    { side = "guard", id = "secouriste", group = 0,  name = "Secouriste",  short = "Commence avec une trousse de soin", unit = "PV soignés",
      steps = { 500, 2500, 10000 }, titles = { "Infirmier", "Médecin militaire" } },
    { side = "guard", id = "antiemeute", group = 3,  name = "Anti-émeute", short = "Son casque arrête même un Deagle", unit = "tirs encaissés",
      steps = { 5, 25, 100 },       titles = { "Tête dure", "Mur de l'ordre" } },
    { side = "guard", id = "douanier", group = 2,    name = "Douanier",    short = "Payé pour chaque outil confisqué", unit = "outils confisqués",
      steps = { 15, 75, 300 },      titles = { "Rayon X", "Chef des douanes" } },
    { side = "guard", id = "intervention", group = 1, name = "Intervention", short = "Court plus vite",         unit = "détenus arrêtés",
      steps = { 10, 50, 200 },      titles = { "Premier sur place", "Chef d'assaut" } },
    { side = "guard", id = "armurier", group = 2,    name = "Armurier",    short = "Recharge ses armes plus vite", unit = "détenus armés touchés",
      steps = { 10, 50, 200 },      titles = { "Main sûre", "Maître armurier" } },
}

JailBreak.ClassById = {}
JailBreak.ClassSides = { prisoner = {}, guard = {} } -- side -> its classes, in the order of the menu: fewest rebirths first
for _, c in ipairs(JailBreak.Classes) do
    JailBreak.ClassById[c.id] = c
    local list, at = JailBreak.ClassSides[c.side], 1
    while list[at] and list[at].group <= c.group do at = at + 1 end -- same group: order of the list above
    table.insert(list, at, c)
end

-- Rebirth (user 2026-12-26). Counted apart for the prisoners and for the guards. One class of the present group, whichever he likes,
-- at level 10 with its quests done: that class goes back to level 1, the next group opens and he gets a star (TAB).
-- Titles, coins and badges stay, and are never paid twice (best counts, sv_classes.lua).
-- Everything off, every class free, nothing lost: jb_rebirth 0 in the server console (or server.cfg).
JailBreak.Rebirth = {
    max = 3,     -- the group opened by the last one is not played for another rebirth
    level = 10,  -- class level needed
}
local cvRebirth = CreateConVar("jb_rebirth", "1", { FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY }, "1 = rebirths et classes à débloquer, 0 = toutes les classes libres")
function JailBreak:RebirthOn() return cvRebirth:GetBool() end

-- Quests of the classes, for the rebirth. event = the names of sh_quests_config.lua, "time" = seconds really played with the class
-- (alive or not, not AFK). They count while the class is played, with ClassLevels.minPlayers players.
-- About 2 h, 4 h and 7 h of play for the groups 0, 1 and 2: "time" is the floor, the rest is done meanwhile.
local function Q(event, target, name) return { event = event, target = target, name = name } end
local T0, T1, T2 = 90 * 60, 180 * 60, 330 * 60
local PLAY = "Minutes jouées avec la classe"
JailBreak.ClassQuests = {
    mineur        = { Q("gold", 5, "Trouver des lingots d'or"),     Q("escape", 2, "T'évader"), Q("time", T0, PLAY) },
    crocheteur    = { Q("break", 10, "Casser des obstacles"),       Q("escape", 2, "T'évader"), Q("time", T0, PLAY) },
    medecin       = { Q("craft", 5, "Fabriquer à l'établi"),        Q("escape", 2, "T'évader"), Q("time", T0, PLAY) },
    artificier    = { Q("bomb_duo", 5, "Poser une bombe à deux"),   Q("escape", 5, "T'évader"), Q("time", T1, PLAY) },
    bricoleur     = { Q("craft", 20, "Fabriquer à l'établi"),       Q("escape", 5, "T'évader"), Q("time", T1, PLAY) },
    contrebandier = { Q("spend", 40000, "Dépenser des $"),          Q("escape", 9, "T'évader"), Q("time", T2, PLAY) },
    pickpocket    = { Q("lockpick", 40, "Crocheter des portes"),    Q("escape", 9, "T'évader"), Q("time", T2, PLAY) },
    technicien    = { Q("taser", 15, "Taser des détenus"),          Q("guard_round", 2, "Finir un round en gardien"), Q("time", T0, PLAY) },
    geolier       = { Q("seize", 20, "Confisquer des outils"),      Q("guard_round", 2, "Finir un round en gardien"), Q("time", T0, PLAY) },
    secouriste    = { Q("taser", 15, "Taser des détenus"),          Q("guard_round", 2, "Finir un round en gardien"), Q("time", T0, PLAY) },
    electricien   = { Q("disarm", 30, "Menotter des détenus"),      Q("guard_round", 4, "Finir un round en gardien"), Q("time", T1, PLAY) },
    intervention  = { Q("catch", 8, "Rattraper des évadés"),        Q("guard_round", 4, "Finir un round en gardien"), Q("time", T1, PLAY) },
    douanier      = { Q("taser", 60, "Taser des détenus"),          Q("guard_round", 7, "Finir un round en gardien"), Q("time", T2, PLAY) },
    armurier      = { Q("catch", 15, "Rattraper des évadés"),       Q("guard_round", 7, "Finir un round en gardien"), Q("time", T2, PLAY) },
}

-- Rebirths of a player on a side, his present one by default. 0 when the system is off.
function JailBreak:Rebirths(ply, side)
    side = side or self:ClassSide(ply)
    return side and self:RebirthOn() and ply:GetNW2Int("jb_reb_" .. side, 0) or 0
end

-- progress = { event -> done } of this class
function JailBreak:ClassQuestsDone(id, progress)
    for _, q in ipairs(self.ClassQuests[id] or {}) do
        if (progress and progress[q.event] or 0) < q.target then return false end
    end
    return true
end

-- Can this class be used for the next rebirth?
function JailBreak:RebirthReady(id, count, progress, rebirths)
    local c = self.ClassById[id]
    return c ~= nil and self:RebirthOn() and rebirths < self.Rebirth.max and c.group == rebirths
        and self:ClassLevel(id, count) >= self.Rebirth.level and self:ClassQuestsDone(id, progress)
end

JailBreak.ClassLevels = {
    max = 50,
    minPlayers = 2,                     -- humans connected, and a round running: no farming alone
    full = 10,                          -- level where the advantage reaches its full value
    steps = { 5, 10, 20 },              -- levels of the three steps of a class
    last = 6,                           -- level max = this many times the actions of the master title
    curve = 1.35,                       -- over 1: inside a step, each level is longer than the one before
    coins = { [30] = 200, [40] = 400 }, -- paid once, when the level is reached
}

-- Advantage at level 1 { value, decimals kept, jump }. jump = it stays at this value, then takes the full one at level 10.
-- Not listed (rocks, doors per lockpick, second bomb, one tool use, one kit) = full from level 1.
JailBreak.ClassPerkStart = {
    lockpickTime = { 3.4, 1 }, bombPlantTime = { 3.4, 1 }, healOther = { 30, 0 },
    pickpocketChance = { 0.05, 2 }, repairTime = { 3.4, 1 }, taserRecharge = { 3.4, 1 },
    repairObstacles = { 2, 0, true }, cuffStreak = { 2, 0, true }, stunTime = { 1.7, 1 }, healGuard = { 30, 0 },
    customsPay = { 200, 0 }, reloadSpeed = { 0.01, 2 }, crateBonus = { 0.10, 2 }, leadRun = { 0.03, 2 },
}

-- What gets better with the class level: the level up message says so (sv_classes.lua)
JailBreak.ClassGrows = {
    crocheteur = { "lockpickTime" }, artificier = { "bombPlantTime" }, medecin = { "healOther" }, pickpocket = { "pickpocketChance" },
    technicien = { "repairTime", "repairObstacles" }, geolier = { "cuffStreak" }, electricien = { "taserRecharge", "stunTime" },
    secouriste = { "healGuard" }, douanier = { "customsPay" }, intervention = { "runBonus" }, armurier = { "reloadSpeed" },
    antiemeute = { "riotBullets" }, docker = { "crateBonus" }, meneur = { "leadRun" },
}

-- Full values, reached at level 10
JailBreak.ClassConfig = {
    minerRock = 150,        -- $ of a whole rock, at every level (user 2026-12-26), spread over its hits. The gold ingot is not in it
    lockpickDoors = 2,      -- doors opened before the lockpick breaks (1 for everybody else)
    bombAllyRange = 200,    -- units: a teammate this close when he crafts a bomb = a second bomb
    lockpickTime = 2.5,     -- s, instead of EscapeConfig.lockpickTime
    bombPlantTime = 2.5,    -- s, planting alone, instead of EscapeConfig.bombPlantTime (with a helper: unchanged)
    healOther = 50,         -- HP of a dose given to somebody else, prisoner medic
    healGuard = 60,         -- the same, guard medic
    healRange = 100,        -- units: how close a medic must be to the player he heals
    medkitWait = 45,        -- s between two uses of the medkit given to the medics (weapon_jb_medkit)
    handymanUses = 1,       -- obstacles added to the first crowbar, cutter or hammer of each life
    smugglerKits = 1,       -- weapon kits saved on each weapon made at a bench (at least one is always asked)
    pickpocketTime = 3,     -- s holding E in the back of a guard
    pickpocketChance = 0.1, -- chance to find a keycard at the end
    pickpocketWait = 300,   -- s before the same guard can be searched again by the same player, found or not
    pickpocketRange = 70,   -- units, to see the hint
    pickpocketSlack = 40,   -- units added once he has started: the guard walks
    pickpocketAim = 35,     -- degrees: how far beside the guard he can look. An exact aim fails on a walking guard (server and client do not see him at the same place)
    pickpocketGrace = 0.8,  -- s: the guard can look back or step away this long without ending the search
    pickpocketBack = 0.5,   -- how much "in the back": 1 = right behind, 0.5 = up to 60 degrees off, 0 = beside him
    repairTime = 2.5,       -- s, instead of EscapeConfig.repairTime
    repairObstacles = 3,    -- obstacles repaired before the repair tool breaks (EscapeConfig.repairObstacles for everybody else)
    cuffStreak = 3,         -- prisoners a jailer cuffs at once, one after the other...
    cuffRecharge = 10,      -- ...then s after the last one before he can again. Meanwhile he cuffs like the others
    cuffStreakGap = 0.5,    -- s between two of them
    taserRecharge = 2.5,    -- s, instead of PoliceConfig.taserRecharge (PoliceConfig.stunImmunity still prevents a stun lock)
    stunTime = 2.5,         -- s, instead of PoliceConfig.stunTime
    customsPay = 500,       -- $ per confiscated tool. The same prisoner pays once per 3 minutes
    reloadSpeed = 0.5,      -- 0.5 = firearms reload 50 % faster: 3 s become 2 s
    runBonus = { { 1, 0.05 }, { 5, 0.10 }, { 12, 0.15 } },  -- { class level, running speed added }
    riotBullets = { { 1, 2 }, { 10, 3 } },                  -- { class level, head bullets his helmet stops, heavy weapons too }. A normal helmet stops 1
    riotDamage = 25,        -- damage of a stopped bullet, on the Kevlar first
    crateBonus = 0.25,      -- docker: money added to each crate, the sealed ones too
    leadRun = 0.06,         -- leader: running speed added to his allies (240 -> 254: never faster than a guard, 255)
    leadRange = 400,        -- units: how close to him (about 8 m). Several leaders do not add up, the best one counts
}

-- "prisoner" (escaped included), "guard", or nil for the other teams
function JailBreak:ClassSide(ply)
    local t = ply:Team()
    if t == TEAM_PRISONER or t == TEAM_ESCAPED then return "prisoner" end
    if t == TEAM_GUARD then return "guard" end
end

-- Active class id of a player, "" when he has none on his side
function JailBreak:GetClass(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return "" end
    local c = self.ClassById[ply:GetNW2String("jb_class", "")]
    return c and c.side == self:ClassSide(ply) and c.id or ""
end

function JailBreak:HasClass(ply, id)
    return self:GetClass(ply) == id
end

-- Does a class picked now wait for the next life? (user 2026-12-27) No for the first class of the side, for the first pick after
-- joining or changing side (jb_class_free), and during ClassPickTime seconds after any spawn. Later it waits, or he could
-- swap classes in the middle of a fight. late = seconds the server still accepts (the click travels)
JailBreak.ClassPickTime = 30
function JailBreak:ClassPickWaits(ply, late)
    return ply:Alive() and self:GetClass(ply) ~= "" and not ply:GetNW2Bool("jb_class_free")
        and CurTime() > ply:GetNW2Float("jb_class_until", 0) + (late or 0)
end

-- Steps reached with n actions: 0 to 3
function JailBreak:ClassTier(id, n)
    local c, tier = self.ClassById[id], 0
    if not c then return 0 end
    for i, need in ipairs(c.steps) do if n >= need then tier = i end end
    return tier
end

-- Actions needed for each level of each class: class id -> { 0, n2, n3... }
JailBreak.ClassNeeds = {}
do
    local L = JailBreak.ClassLevels
    for _, c in ipairs(JailBreak.Classes) do
        local needs, level, count = { 0 }, 1, 0
        for i = 1, #L.steps + 1 do
            local toLevel = L.steps[i] or L.max
            local toCount = c.steps[i] or c.steps[#c.steps] * L.last
            for n = level + 1, toLevel do
                needs[n] = math.ceil(count + (toCount - count) * ((n - level) / (toLevel - level)) ^ L.curve)
            end
            level, count = toLevel, toCount
        end
        JailBreak.ClassNeeds[c.id] = needs
    end
end

-- Level reached with n actions: 1 to 50, 0 for no class
function JailBreak:ClassLevel(id, n)
    local needs, level = self.ClassNeeds[id], 0
    if not needs then return 0 end
    for i, need in ipairs(needs) do if n >= need then level = i end end
    return level
end

-- Value of an advantage (key of ClassConfig) at a class level
function JailBreak:ClassPerkAt(key, level)
    local full, start = self.ClassConfig[key], self.ClassPerkStart[key]
    if istable(full) then -- { level, value } steps
        local value = 0
        for _, s in ipairs(full) do if level >= s[1] then value = s[2] end end
        return value
    end
    if not start then return full end
    if start[3] then return level >= self.ClassLevels.full and full or start[1] end
    local k = math.Clamp((level - 1) / (self.ClassLevels.full - 1), 0, 1)
    return math.Round(start[1] + (full - start[1]) * k, start[2])
end

-- The same for a player, with the class he plays (NW2Int jb_class_level, sv_classes.lua)
function JailBreak:ClassPerk(ply, key)
    return self:ClassPerkAt(key, ply:GetNW2Int("jb_class_level", 1))
end

-- Does the advantage of a class get better between these two levels?
function JailBreak:ClassImproves(id, from, to)
    for _, key in ipairs(self.ClassGrows[id] or {}) do
        if self:ClassPerkAt(key, from) ~= self:ClassPerkAt(key, to) then return true end
    end
    return false
end

-- Rebirths a class asks for, nil when he can play it
function JailBreak:ClassLocked(ply, id)
    local c = self.ClassById[id]
    return c and self:RebirthOn() and c.group > self:Rebirths(ply, c.side) and c.group or nil
end

-- Title the others see (name plate, TAB): text, gold. nil = none. Decided by the server (sv_titles.lua).
function JailBreak:TitleOf(ply)
    local text, side = ply:GetNW2String("jb_title", ""), self:ClassSide(ply)
    if text == "" or not side then return nil end
    local only = ply:GetNW2String("jb_title_side", "") -- a class title belongs to one side
    if only ~= "" and only ~= side then return nil end
    return text, ply:GetNW2Bool("jb_title_gold", false)
end

-- Durations used by the weapons (both sides) and by the HUD bars
function JailBreak:LockpickTime(ply)
    return self:HasClass(ply, "crocheteur") and self:ClassPerk(ply, "lockpickTime") or self.EscapeConfig.lockpickTime
end

-- Doors a lockpick opens in the hands of this player before it breaks
function JailBreak:LockpickDoors(ply)
    return self:HasClass(ply, "crocheteur") and self.ClassConfig.lockpickDoors or 1
end

function JailBreak:BombPlantTime(ply)
    return self:HasClass(ply, "artificier") and self:ClassPerk(ply, "bombPlantTime") or self.EscapeConfig.bombPlantTime
end

function JailBreak:RepairTime(ply)
    return self:HasClass(ply, "technicien") and self:ClassPerk(ply, "repairTime") or self.EscapeConfig.repairTime
end

-- Obstacles a repair tool rebuilds in the hands of this player before it breaks
function JailBreak:RepairObstacles(ply)
    return self:HasClass(ply, "technicien") and self:ClassPerk(ply, "repairObstacles") or self.EscapeConfig.repairObstacles
end

function JailBreak:CuffTime(ply) return self.PoliceConfig.cuffTime end

-- Prisoners this player can cuff at once in a row, 0 without the jailer class (weapon_jb_handcuffs)
function JailBreak:CuffStreak(ply)
    return self:HasClass(ply, "geolier") and self:ClassPerk(ply, "cuffStreak") or 0
end

-- Seconds a player tased by "by" cannot move
function JailBreak:StunTime(by)
    return IsValid(by) and self:HasClass(by, "electricien") and self:ClassPerk(by, "stunTime") or self.PoliceConfig.stunTime
end

-- HP a medic gives to somebody else (medkit, painkillers)
function JailBreak:MedicHeal(ply)
    return self:ClassPerk(ply, self:HasClass(ply, "secouriste") and "healGuard" or "healOther")
end

-- Head bullets the helmet of a riot guard stops, 0 for the others: a normal helmet (gameplay/sv_helmet.lua)
function JailBreak:RiotBullets(ply)
    return self:HasClass(ply, "antiemeute") and self:ClassPerk(ply, "riotBullets") or 0
end

-- Multiplies the running speed (gameplay/sh_movement.lua). teamid: ply:Team() is still the old one while he changes team
function JailBreak:ClassRunMul(ply, teamid)
    if teamid == TEAM_PRISONER or teamid == TEAM_ESCAPED then return 1 + (ply.JBLead or 0) end -- a leader beside him (sv_rebirth.lua)
    if teamid ~= TEAM_GUARD or ply:GetNW2String("jb_class", "") ~= "intervention" then return 1 end
    return 1 + self:ClassPerk(ply, "runBonus")
end

-- Docker: multiplies the money of a crate (warehouse/sh_warehouse.lua)
function JailBreak:ClassCrateMul(ply)
    return IsValid(ply) and self:HasClass(ply, "docker") and 1 + self:ClassPerk(ply, "crateBonus") or 1
end

-- Gunsmith: ArcCW asks this hook each time it needs the reload time of a weapon, server and client (GetBuff_Mult in its base)
JailBreak.AddHook("M_Hook_Mult_ReloadTime", function(self, wep, data)
    local owner = IsValid(wep) and wep:GetOwner()
    if not istable(data) or not data.mult or not IsValid(owner) or not owner:IsPlayer() or not self:HasClass(owner, "armurier") then return end
    data.mult = data.mult / (1 + self:ClassPerk(owner, "reloadSpeed"))
end, "Classes_Reload")

function JailBreak:TaserRecharge(ply)
    return self:HasClass(ply, "electricien") and self:ClassPerk(ply, "taserRecharge") or self.PoliceConfig.taserRecharge
end

function JailBreak:IsMedic(ply)
    local id = self:GetClass(ply)
    return id == "medecin" or id == "secouriste"
end

-- Player a medic could heal: aimed at, close, same side, hurt
function JailBreak:MedicTarget(ply)
    if not self:IsMedic(ply) or not ply:Alive() then return nil end
    local start = ply:GetShootPos()
    local t = { start = start, endpos = start + ply:GetAimVector() * self.ClassConfig.healRange, filter = ply, mask = MASK_SHOT }
    local target = util.TraceLine(t).Entity
    if not IsValid(target) or not target:IsPlayer() then -- a walking player is easy to miss: wider
        t.mins, t.maxs, t.mask = Vector(-10, -10, -10), Vector(10, 10, 10), MASK_SHOT_HULL
        target = util.TraceHull(t).Entity
    end
    if not IsValid(target) or not target:IsPlayer() or not target:Alive() or self:ClassSide(target) ~= self:ClassSide(ply) then return nil end
    if self.OnDuty and self:OnDuty(target) then return nil end
    if target:Health() >= target:GetMaxHealth() then return nil end
    return target
end

-- Is ply close behind this guard? slack = units added once he has started
function JailBreak:InBackOf(ply, guard, slack)
    local d = ply:GetPos() - guard:GetPos()
    if math.abs(d.z) > 40 or d:Length2D() > self.ClassConfig.pickpocketRange + (slack or 0) then return false end
    local yaw = math.rad(guard:EyeAngles().y)
    local len = d:Length2D()
    if len < 24 then -- players walk through each other: inside him, "behind" means looking the same way
        return math.cos(yaw - math.rad(ply:EyeAngles().y)) >= self.ClassConfig.pickpocketBack
    end
    return -(math.cos(yaw) * d.x + math.sin(yaw) * d.y) / len >= self.ClassConfig.pickpocketBack
end

-- Closest guard in front of the player, within reach, seen from any side
function JailBreak:GuardInFront(ply, slack)
    local cfg, eye, look = self.ClassConfig, ply:EyePos(), ply:EyeAngles().y
    local best, bestDist
    for _, guard in ipairs(team.GetPlayers(TEAM_GUARD)) do
        local d = guard:GetPos() - ply:GetPos()
        local len = d:Length2D()
        if guard ~= ply and guard:Alive() and math.abs(d.z) <= 40 and len <= cfg.pickpocketRange + (slack or 0) and len < (bestDist or math.huge)
            and (len < 24 or math.abs(math.AngleDifference(d:Angle().y, look)) <= cfg.pickpocketAim)
            and not (self.OnDuty and self:OnDuty(guard))
            and not util.TraceLine({ start = eye, endpos = guard:WorldSpaceCenter(), filter = { ply, guard }, mask = MASK_SOLID_BRUSHONLY }).Hit then
            best, bestDist = guard, len
        end
    end
    return best
end

-- Guard a pickpocket could search: in front of him, close, from behind. nil when he already has a keycard.
function JailBreak:PickpocketTarget(ply, slack)
    if not self:HasClass(ply, "pickpocket") or not ply:Alive() or ply:HasWeapon("weapon_jb_keycard") then return nil end
    if CurTime() < ply:GetNW2Float("jb_stunned_until", 0) or ply:GetNW2Bool("jb_crate") then return nil end -- crate: hands full
    local guard = self:GuardInFront(ply, slack)
    return guard and self:InBackOf(ply, guard, slack) and guard or nil
end

