-- oink.industries
-- lua source: addons/lp_armes/lua/lp_armes/sh_armes.lua
--[[-------------------------------------------------------------------------
    lp_armes : application des dégâts (client + serveur)
    On modifie la table enregistrée de chaque arme (weapons.GetStored), jamais les fichiers des packs :
    les armes créées ensuite prennent ces valeurs. Les armes déjà en jeu sont mises à jour aussi.
    Appliqué à Initialize + 5 s (1.0.6 : un addon du serveur bloque parfois InitPostEntity), à InitPostEntity si
    elle arrive, et après un rechargement Lua.
    Les valeurs d'origine sont gardées en mémoire : réappliquer ne cumule jamais.
---------------------------------------------------------------------------]]
local A = LPArmes
A.Origine = A.Origine or {}          -- [classe] = { degats = n, attaques = { {table, cle, valeur}… } }

local function arrondi(x) return math.max(1, math.floor(x + 0.5)) end

-- 1.1.0 : valeur de la table → dégâts, plombs (nil = inchangé)
-- 1.1.15 : arme FA:S laissée aux dégâts de son pack (classes fas2_* et nos dérivées lp_fas_*)
function A.FASOrigine(classe)
    return A.DegatsOrigineFAS and isstring(classe) and (classe:sub(1, 5) == "fas2_" or classe:sub(1, 7) == "lp_fas_") or false
end

function A.Valeur(classe)
    if A.FASOrigine(classe) then return nil, nil end          -- la boutique (lp_armurier) lit alors SWEP.Damage / Shots
    local v = A.Degats[classe]
    if istable(v) then return tonumber(v[1]), tonumber(v.plombs) end
    return tonumber(v), nil
end

-- coups de mêlée (Primary.Attacks / Secondary.Attacks : { dmg = … }) : liste des emplacements à réduire
local function attaques(t, sortie)
    for _, cote in ipairs({ "Primary", "Secondary", "Primary_TFA", "Secondary_TFA" }) do
        local s = t[cote]
        if istable(s) and istable(s.Attacks) then
            for _, att in pairs(s.Attacks) do
                if istable(att) and isnumber(att.dmg) then sortie[#sortie + 1] = { att, "dmg", att.dmg } end
            end
        end
    end
    return sortie
end

-- la classe a-t-elle ses propres tables (sinon on copie celles héritées, pour ne pas toucher à la base)
local function preparer(stocke, effectif)
    for _, cote in ipairs({ "Primary", "Secondary" }) do
        if istable(effectif[cote]) and not istable(stocke[cote]) then stocke[cote] = table.Copy(effectif[cote]) end
        if istable(stocke[cote]) and istable(effectif[cote]) and istable(effectif[cote].Attacks) and not istable(stocke[cote].Attacks) then
            stocke[cote].Attacks = table.Copy(effectif[cote].Attacks)
        end
    end
end

-- arme déjà en jeu (rechargement Lua) : les armes créées ensuite lisent directement la table modifiée
local function majInstance(w, degats, plombs)
    if not IsValid(w) then return end
    if w.IsFAS2Weapon then                                       -- 1.1.0 : FA:S lit SWEP.Damage / SWEP.Shots
        w.Damage, w.Damage_Orig = degats, degats
        if plombs then w.Shots = plombs end
        return
    end
    if istable(w.Primary) then w.Primary.Damage = degats end
    if istable(w.Primary_TFA) then w.Primary_TFA.Damage = degats end
    if w.ClearStatCache then pcall(w.ClearStatCache, w) end     -- TFA : valeurs mémorisées par l'arme
end

function A.Appliquer()
    if A.FAS then A.FAS.Appliquer() A.FAS.ConvertirMetiers() end   -- 1.1.0 : réglages FA:S, armes des métiers
    local ok, absentes = 0, {}
    for classe in pairs(A.Degats) do
        local degats, plombs = A.Valeur(classe)
        local stocke = weapons.GetStored(classe)
        local effectif = A.FASOrigine(classe) and true or weapons.Get(classe)
        if A.FASOrigine(classe) then
            -- 1.1.15 : rien n'est écrit, l'arme garde les dégâts et plombs de son pack
        elseif not degats or not stocke or not effectif or not istable(effectif.Primary) then
            absentes[#absentes + 1] = classe
        elseif effectif.IsFAS2Weapon then
            -- FA:S : dégâts dans SWEP.Damage (copiés dans Damage_Orig par chaque arme créée), plombs dans SWEP.Shots
            if not A.Origine[classe] then A.Origine[classe] = { degats = tonumber(effectif.Damage) or degats, attaques = {} } end
            stocke.Damage = degats
            if plombs then stocke.Shots = plombs end
            for _, w in ipairs(ents.FindByClass(classe)) do majInstance(w, degats, plombs) end
            ok = ok + 1
        else
            local o = A.Origine[classe]
            if not o then
                preparer(stocke, effectif)
                o = { degats = tonumber(effectif.Primary.Damage) or degats, attaques = attaques(stocke, {}) }
                A.Origine[classe] = o
            end
            local facteur = (o.degats and o.degats > 0) and degats / o.degats or 1
            stocke.Primary.Damage = degats
            if istable(stocke.Primary_TFA) then stocke.Primary_TFA.Damage = degats end
            for _, a in ipairs(o.attaques) do a[1][a[2]] = arrondi(a[3] * facteur) end
            for _, w in ipairs(ents.FindByClass(classe)) do majInstance(w, degats) end
            ok = ok + 1
        end
    end
    for classe, nom in pairs(A.Noms or {}) do
        local stocke = weapons.GetStored(classe)
        if stocke then
            stocke.PrintName = nom
            for _, w in ipairs(ents.FindByClass(classe)) do w.PrintName = nom end
        end
    end
    A.Applique = true
    return ok, absentes
end

local function appliquerAnnonce(quand)
    local ok, absentes = A.Appliquer()
    print(string.format("[lp_armes] dégâts appliqués à %d armes (%s)%s", ok, quand,
        #absentes > 0 and (" ; absentes : " .. table.concat(absentes, ", ")) or ""))
end
-- 1.0.6 : InitPostEntity seule ne suffisait pas (bloquée par un autre addon → dégâts jamais appliqués,
-- valeurs d'origine partout, y compris dans la boutique du vendeur d'armes). Réappliquer ne cumule jamais.
hook.Add("Initialize", "LPArmes", function()
    timer.Simple(5, function() appliquerAnnonce("démarrage") end)
end)
hook.Add("InitPostEntity", "LPArmes", function() appliquerAnnonce("InitPostEntity") end)
-- rechargement Lua (développement) : les armes sont déjà enregistrées
if A.Applique then A.Appliquer() end
hook.Add("OnReloaded", "LPArmes", function() A.Appliquer() end)

---------------------------------------------------------------- vérification (console serveur ou superadmin)
if SERVER then
    concommand.Add("lp_armes_verifier", function(ply)
        if IsValid(ply) and not ply:IsSuperAdmin() then return end
        local function dire(t) if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, t) else print(t) end end
        local classes = table.GetKeys(A.Degats)
        table.sort(classes)
        local mauvais = 0
        dire("[lp_armes] classe | voulu | réel (arme neuve) | origine | attaques de mêlée")
        for _, c in ipairs(classes) do
            local t = weapons.Get(c)
            if not t then
                dire(string.format("  %-34s ABSENTE (pack non installé ?)", c))
            else
                local voulu, plombs = A.Valeur(c)
                local reel = t.IsFAS2Weapon and t.Damage or (t.Primary and t.Primary.Damage)
                local o = A.Origine[c]
                local atts = {}
                for _, a in ipairs(attaques(t, {})) do atts[#atts + 1] = tostring(a[3]) end
                if t.IsFAS2Weapon then atts[#atts + 1] = "plombs " .. tostring(t.Shots or 1) end
                local bon = reel == voulu and (not plombs or plombs == t.Shots)
                if A.FASOrigine(c) then voulu, bon = "pack", true end   -- 1.1.15 : dégâts d'origine du pack FA:S
                if not bon then mauvais = mauvais + 1 end
                dire(string.format("  %-34s %4s | %4s | %4s | %s%s", c, tostring(voulu), tostring(reel), o and tostring(o.degats) or "?",
                    table.concat(atts, " "), bon and "" or "   <-- DIFFÉRENT"))
            end
        end
        dire(string.format("[lp_armes] %d armes, %d différentes", #classes, mauvais))
    end)
end

---------------------------------------------------------------- test en jeu : afficher chaque dégât infligé (superadmin)
-- lp_armes_debug : active / désactive pour soi ; chaque tir sur un joueur ou un bot affiche
-- « arme · partie touchée · dégâts · PV et armure restants » dans ta console et en haut à gauche.
if SERVER then
    local PARTIES = { [0] = "corps", [1] = "tête", [2] = "torse", [3] = "ventre", [4] = "bras G", [5] = "bras D",
                      [6] = "jambe G", [7] = "jambe D", [10] = "équipement" }
    local suivis = {}
    concommand.Add("lp_armes_debug", function(ply)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        suivis[ply] = not suivis[ply] or nil
        ply:ChatPrint("[lp_armes] affichage des dégâts : " .. (suivis[ply] and "activé" or "désactivé"))
    end)
    hook.Add("PostEntityTakeDamage", "LPArmes.Debug", function(cible, dmg, pris)
        if not next(suivis) or not pris or not IsValid(cible) or not cible:IsPlayer() then return end
        local att = dmg:GetAttacker()
        if not IsValid(att) or not att:IsPlayer() or not suivis[att] then return end
        local w = att:GetActiveWeapon()
        local texte = string.format("[lp_armes] %s · %s · %.1f dégâts · reste %d PV / %d armure",
            IsValid(w) and w:GetClass() or "?", PARTIES[cible:LastHitGroup()] or tostring(cible:LastHitGroup()),
            dmg:GetDamage(), math.max(0, cible:Health()), cible:Armor())
        att:PrintMessage(HUD_PRINTCONSOLE, texte)
        att:PrintMessage(HUD_PRINTNOTIFY, texte)
    end)
    hook.Add("PlayerDisconnected", "LPArmes.Debug", function(ply) suivis[ply] = nil end)
end

