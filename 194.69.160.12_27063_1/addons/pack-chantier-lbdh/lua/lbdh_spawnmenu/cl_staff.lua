-- oink.industries
-- lua source: addons/pack-chantier-lbdh/lua/lbdh_spawnmenu/cl_staff.lua
--[[ LBDH — Menu Q : contenu des onglets Addons, Entités, Véhicules, Armes, PNJ (listes GMod / simfphys),
     sous forme de nœuds pour l'arbre, chacun portant ses items pour la grille. ]]--

local SM = LBDH_SpawnMenu
local D = SM.D

SM.Staff = SM.Staff or {}
local ST = SM.Staff

local function TrierNoms(t)
    table.sort(t, function(a, b) return string.lower(a.nom) < string.lower(b.nom) end)
    return t
end

-- Regroupe des items par catégorie -> nœuds triés.
local function Noeuds(prefixe, items, icone)
    local parCat = {}
    for _, it in ipairs(items) do
        local c = it.categorie
        if not isstring(c) or c == "" then c = "Autres" end
        parCat[c] = parCat[c] or {}
        table.insert(parCat[c], it)
    end
    local noeuds = {}
    for nom, liste in pairs(parCat) do
        TrierNoms(liste)
        noeuds[#noeuds + 1] = { id = prefixe .. nom, nom = nom, compte = #liste, icone = icone, donnees = { items = liste } }
    end
    return TrierNoms(noeuds)
end

--[[ Icône d'un item : l'image entities/<classe>.png si elle est montée (sinon la tuile montrait un cube gris),
     sinon nil et la tuile rend une vignette du MODÈLE (SM.Icones, 128 px), comme pour les props. ]]
local function Icone(classe, override)
    if isstring(override) and override ~= "" then
        local p = override
        if not string.StartsWith(p, "materials/") then p = "materials/" .. p end
        if file.Exists(p, "GAME") then return override end
    end
    local p = "entities/" .. classe .. ".png"
    if file.Exists("materials/" .. p, "GAME") then return p end
    return nil
end

--[[ Modèle d'une entité pour sa vignette : la table SM.Config.ModelesEntites (entités qui ne posent leur modèle
     qu'à l'Initialize), puis ENT.Model, ENT.MDL (avions LFS), ENT.WorldModel. nil : icône générique. ]]
local function ModeleEntite(classe, t)
    local m = SM.Config.ModelesEntites and SM.Config.ModelesEntites[classe]
    if not m and istable(t) then m = t.Model or t.MDL or t.WorldModel end
    if isstring(m) and string.EndsWith(string.lower(m), ".mdl") then return m end
    return nil
end
ST.ModeleEntite = ModeleEntite

-- ------------------------------------------------------------------ entités

function ST.Entites()
    local items = {}
    for _, ent in pairs(list.Get("SpawnableEntities") or {}) do
        if istable(ent) and ent.ClassName then
            local st = scripted_ents.GetStored(ent.ClassName)
            items[#items + 1] = {
                type = "entite", classe = ent.ClassName, nom = ent.PrintName or ent.ClassName,
                categorie = ent.Category, admin = ent.AdminOnly == true, material = Icone(ent.ClassName, ent.IconOverride),
                modele = ModeleEntite(ent.ClassName, st and st.t or ent),
                cmd = { "gm_spawnsent", ent.ClassName },
            }
        end
    end
    return Noeuds("ent:", items, "cube")
end

-- ------------------------------------------------------------------ véhicules

function ST.Vehicules()
    local items = {}
    for cle, v in pairs(list.Get("Vehicles") or {}) do
        if istable(v) then
            items[#items + 1] = {
                type = "vehicule", classe = cle, nom = v.Name or cle, categorie = v.Category,
                admin = v.AdminOnly == true, material = Icone(cle, v.IconOverride), modele = ModeleEntite(cle, v),
                cmd = { "gm_spawnvehicle", cle },
            }
        end
    end
    for cle, v in pairs(list.Get("simfphys_vehicles") or {}) do
        if istable(v) then
            items[#items + 1] = {
                type = "simfphys", classe = cle, nom = v.Name or cle, categorie = v.Category or "simfphys",
                admin = v.AdminOnly == true, material = Icone(cle, v.IconOverride), modele = ModeleEntite(cle, v),
                cmd = { "simfphys_spawnvehicle", cle },
            }
        end
    end
    return Noeuds("veh:", items, "jeep")
end

-- ------------------------------------------------------------------ armes

function ST.Armes()
    local items = {}
    for _, w in pairs(list.Get("Weapon") or {}) do
        if istable(w) and w.ClassName and (w.Spawnable or w.AdminSpawnable or w.AdminOnly) then
            items[#items + 1] = {
                type = "arme", classe = w.ClassName, nom = w.PrintName or w.ClassName, categorie = w.Category,
                admin = w.AdminOnly == true or (w.AdminSpawnable == true and not w.Spawnable), material = Icone(w.ClassName, w.IconOverride),
                modele = ModeleEntite(w.ClassName, w),
                cmd = { "gm_giveswep", w.ClassName }, -- clic = dans l'inventaire (07/11), pas au sol
            }
        end
    end
    return Noeuds("arm:", items, "crosshair")
end

-- ------------------------------------------------------------------ PNJ

function ST.PNJ()
    local items = {}
    for cle, n in pairs(list.Get("NPC") or {}) do
        if istable(n) then
            items[#items + 1] = {
                type = "pnj", classe = cle, nom = n.Name or cle, categorie = n.Category,
                admin = n.AdminOnly == true, material = Icone(cle, n.IconOverride), modele = ModeleEntite(cle, n),
                cmd = { "gmod_spawnnpc", cle },
            }
        end
    end
    return Noeuds("pnj:", items, "user")
end

-- ------------------------------------------------------------------ addons (modèles de chaque addon monté)

local function ModelesAddon(dossier, titre, out)
    local fichiers, dossiers = file.Find(dossier .. "*", titre)
    if not fichiers then return end
    table.sort(fichiers, function(a, b) return string.lower(a) < string.lower(b) end)
    for _, f in ipairs(fichiers) do
        if string.EndsWith(f, ".mdl") then out[#out + 1] = dossier .. f end
    end
    table.sort(dossiers, function(a, b) return string.lower(a) < string.lower(b) end)
    for _, d in ipairs(dossiers) do
        ModelesAddon(dossier .. d .. "/", titre, out)
    end
end

function ST.Addons()
    local noeuds = {}
    for _, addon in SortedPairsByMemberValue(engine.GetAddons(), "title") do
        if addon.downloaded and addon.mounted and (addon.models or 0) > 0 then
            local titre = addon.title
            noeuds[#noeuds + 1] = {
                id = "addon:" .. titre, nom = titre, compte = addon.models, icone = "package",
                donnees = {
                    charger = function()
                        local mdls = {}
                        ModelesAddon("models/", titre, mdls)
                        local items = {}
                        for _, m in ipairs(mdls) do
                            items[#items + 1] = { type = "prop", modele = m, nom = D.Nom(m) }
                        end
                        return items
                    end,
                },
            }
        end
    end
    return noeuds
end

