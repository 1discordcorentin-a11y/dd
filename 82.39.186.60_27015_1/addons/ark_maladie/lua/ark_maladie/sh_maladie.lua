-- oink.industries
-- lua source: addons/ark_maladie/lua/ark_maladie/sh_maladie.lua
-- ───────────────────────────────────────────────────────────────
-- Ce que le serveur et le client doivent calculer pareil : les numeros
-- d'effets et de variantes, la vague en cours, la zone, le sprint limite.
-- ───────────────────────────────────────────────────────────────

ARK_MALADIE = ARK_MALADIE or {}
local T = ARK_MALADIE
local Cfg = T.Config

-- COUPE-CIRCUIT DE SESSION : jamais archive, il se releve au redemarrage.
T.CV_ACTIF = CreateConVar("ark_maladie_actif", "1", FCVAR_REPLICATED,
    "Maladie : 0 coupe gaz, contamination et symptomes, sans guerir personne.")

function T.Actif()
    return T.CV_ACTIF:GetBool()
end

-- LE RESEAU NE PORTE QU'UN NUMERO. L'ordre ne peut pas dependre du parcours
-- d'une table Lua : on trie, comme le catalogue ARK_FX.
local function Numeroter(source)
    local noms = {}
    for nom in pairs(source) do noms[#noms + 1] = nom end
    table.sort(noms)
    local parNom = {}
    for i = 1, #noms do parNom[noms[i]] = i end
    return noms, parNom
end

T.SymptomeNoms, T.SymptomeNumero = Numeroter(Cfg.catalogue)
T.VarianteNoms, T.VarianteNumero = Numeroter(Cfg.variantes)
T.BITS_SYMPTOME = 6

util.PrecacheSound(Cfg.bonbonne.son_boucle)
util.PrecacheSound(Cfg.bonbonne.son_pose)
for _, def in pairs(Cfg.catalogue) do
    for _, son in ipairs(def.voisins or {}) do util.PrecacheSound(son) end
    if def.son_local then util.PrecacheSound(def.son_local) end
end

--- Vague en cours d'une bonbonne : son numero, 0 entre deux vagues, nil apres
--- la derniere. La derniere reponse est la seule a retirer la bonbonne.
function T.VagueA(ecoule)
    local d = Cfg.diffusion
    if ecoule >= d.duree_totale then return nil end
    local t = 0
    for i, v in ipairs(d.vagues) do
        if ecoule < t + v.duree then return i end
        t = t + v.duree
        if i < #d.vagues then
            if ecoule < t + d.intervalle then return 0 end
            t = t + d.intervalle
        end
    end
    return nil
end

--- Cylindre vertical, en scalaires : aucune allocation, aucun test de ligne de
--- vue. Le gaz traverse les murs (decision validee), une maison ne protege pas.
function T.DansCylindre(px, py, pz, cx, cy, cz, rayon, demiHauteur)
    local dz = pz - cz
    if dz > demiHauteur or dz < -demiHauteur then return false end
    local dx, dy = px - cx, py - cy
    return dx * dx + dy * dy <= rayon * rayon
end

-- ── Sprint limite ──────────────────────────────────────────────────────────
--
--  Par le mouvement predit, comme le KO (sh_hp.lua) : retirer la touche AVANT le
--  mouvement. Le hook n'existe que pendant un essoufflement, et le serveur comme
--  le client le posent et le retirent chacun de leur cote. Aucune lecture reseau.

local limites = {}

local function FiltrerSprint(ply, cmd)
    local fin = limites[ply]
    if not fin then return end
    if fin <= CurTime() then
        limites[ply] = nil
        if not next(limites) then hook.Remove("StartCommand", "ArkMaladie_Sprint") end
        return
    end
    cmd:RemoveKey(IN_SPEED)
end

--- Empeche le sprint jusqu'a `fin` ; `nil` lache tout de suite.
function T.LimiterSprint(ply, fin)
    limites[ply] = fin
    if fin then
        hook.Add("StartCommand", "ArkMaladie_Sprint", FiltrerSprint)
    elseif not next(limites) then
        hook.Remove("StartCommand", "ArkMaladie_Sprint")
    end
end

