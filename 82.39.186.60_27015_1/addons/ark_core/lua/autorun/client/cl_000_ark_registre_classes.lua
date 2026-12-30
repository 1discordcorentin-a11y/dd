-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_000_ark_registre_classes.lua
-- ───────────────────────────────────────────────────────────────
-- REGISTRE DES CLASSES (21/11/2026, FPS du convoi et des guerres)
--
-- `ents.FindByClass` cote client PARCOURT TOUTES LES ENTITES (~4 000 chez un
-- joueur au convoi : sprites, props, cordes, portes...) et compare leur classe,
-- a chaque appel, quel que soit le nombre de resultats. 22 hooks par image en
-- font (jauges, auras, prisons, kunais, plateaux...), d'autres a 5-10 Hz : un
-- parcours complet a chaque fois, chez tout le monde, technique en cours ou pas.
--
-- Ici, le client tient un registre classe -> entites, mis a jour par la
-- creation et la suppression de chaque entite (deux evenements par vie
-- d'entite, au lieu d'un parcours par appel). `ents.FindByClass` lit le
-- registre : MEME resultat (memes entites, dormantes comprises, triees par
-- index comme le moteur), table neuve a chaque appel comme avant. Un joker
-- en fin de nom (« ark_node_* ») passe par les noms de classes connus ; tout
-- autre motif repart vers la fonction du moteur.
--
-- Coupe-circuit client : ark_registre_classes 0 (fonction du moteur, sans
-- redemarrage). Controle : ark_registre_classes_verifier compare le registre
-- au moteur pour chaque classe presente.
-- ───────────────────────────────────────────────────────────────

if SERVER then return end

local moteur = ARK_FindByClass_Moteur or ents.FindByClass
ARK_FindByClass_Moteur = moteur

local lower, sub, find, match = string.lower, string.sub, string.find, string.match
local IsValid = IsValid
local parClasse = {}                                   -- classe (minuscules) -> { [ent] = true }
local nClasse = {}                                     -- classe -> nombre d'entites enregistrees
local classeDe = setmetatable({}, { __mode = "k" })     -- ent -> classe enregistree
-- au-dela, le parcours du moteur (en C) est plus rapide que de remplir une table Lua (mesure : prop_dynamic,
-- 650 entites, 0,23 ms moteur contre 0,67 ms registre trie) ; le gain est sur les classes rares
local GROSSE_CLASSE = 128

local function Ajouter(ent)
    if not IsValid(ent) then return end
    local c = ent:GetClass()
    if not c then return end
    c = lower(c)
    local ancienne = classeDe[ent]
    if ancienne == c then return end
    if ancienne and parClasse[ancienne] and parClasse[ancienne][ent] then
        parClasse[ancienne][ent] = nil
        nClasse[ancienne] = nClasse[ancienne] - 1
    end
    local s = parClasse[c]
    if not s then s = {} parClasse[c] = s nClasse[c] = 0 end
    s[ent] = true
    nClasse[c] = nClasse[c] + 1
    classeDe[ent] = c
end

local function Retirer(ent)
    local c = classeDe[ent]
    if c and parClasse[c] and parClasse[c][ent] then
        parClasse[c][ent] = nil
        nClasse[c] = nClasse[c] - 1
    end
    classeDe[ent] = nil
end

hook.Add("OnEntityCreated", "ARK_RegistreClasses", Ajouter)
hook.Add("NetworkEntityCreated", "ARK_RegistreClasses", Ajouter)
hook.Add("EntityRemoved", "ARK_RegistreClasses", Retirer)
-- ensemencement au chargement et a InitPostEntity. Pas de filet periodique : un parcours complet toutes
-- les N s referait le pic qu'on retire.
local function Semer()
    for _, e in ipairs(ents.GetAll()) do Ajouter(e) end
end
Semer()
hook.Add("InitPostEntity", "ARK_RegistreClasses", Semer)

local cvActif = CreateClientConVar("ark_registre_classes", "1", false, false,
    "Registre des classes pour ents.FindByClass (0 = parcours du moteur)", 0, 1)
-- actif = choix du client ET coupe-circuit du serveur (sh_ark_registre_classes.lua), relu chaque seconde : le
-- rappel de changement n'est pas garanti cote client pour une convar repliquee
local function Lire()
    local sv = GetConVar("ark_registre_classes_serveur")
    return cvActif:GetBool() and (sv == nil or sv:GetBool())
end
local actif = Lire()
timer.Create("ARK_RegistreClasses_Reglage", 1, 0, function()
    local v = Lire()
    if v == actif then return end
    actif = v
    if actif then Semer() end
end)

local function ParIndex(a, b) return a:EntIndex() < b:EntIndex() end

local function Remplir(t, s, c)
    for e in pairs(s) do
        if IsValid(e) then t[#t + 1] = e
        else s[e] = nil nClasse[c] = nClasse[c] - 1 end
    end
end

function ents.FindByClass(classe)
    if not actif or not isstring(classe) then return moteur(classe) end
    local c = lower(classe)
    -- classes internes du client (« class C_BaseFlex »...) : modeles clients crees sans evenement fiable ;
    -- worldspawn (le monde n'est pas « valide » pour IsValid)
    if sub(c, 1, 6) == "class " or c == "worldspawn" then return moteur(classe) end
    local t = {}
    if find(c, "*", 1, true) then
        local pre = match(c, "^([^%*]*)%*$")
        if not pre then return moteur(classe) end
        local n, total = #pre, 0
        for k in pairs(parClasse) do
            if sub(k, 1, n) == pre then total = total + nClasse[k] end
        end
        if total > GROSSE_CLASSE then return moteur(classe) end
        for k, s in pairs(parClasse) do
            if sub(k, 1, n) == pre then Remplir(t, s, k) end
        end
    else
        local s = parClasse[c]
        if s then
            if nClasse[c] > GROSSE_CLASSE then return moteur(classe) end
            Remplir(t, s, c)
        end
    end
    -- meme ordre que le moteur (index) pour les petites listes ; au-dela, le tri couterait plus que le gain
    if #t > 1 and #t <= 32 then table.sort(t, ParIndex) end
    return t
end

concommand.Add("ark_registre_classes_verifier", function()
    local vues, ecarts = {}, 0
    for _, e in ipairs(ents.GetAll()) do vues[lower(e:GetClass() or "")] = true end
    for c in pairs(vues) do
        local a, b = #moteur(c), #ents.FindByClass(c)
        if a ~= b then
            ecarts = ecarts + 1
            print(string.format("[Registre] ECART %s : moteur %d, registre %d", c, a, b))
        end
    end
    local n = 0
    for _ in pairs(vues) do n = n + 1 end
    print(string.format("[Registre] %d classes comparees, %d ecart(s)", n, ecarts))
end)

