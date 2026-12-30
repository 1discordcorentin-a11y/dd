-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_morphologie_tenues.lua
-- Une tenue preparee conserve son chemin, ses skins et son identifiant d'objet.
-- Les anciens modeles n'ont aucun marqueur : aucune modification pour eux.
local controller = "arkaia_feminine"
local marker = "arkaia_forme_"
local layouts = {}

local function Layout(ent)
    local model = ent:GetModel()
    if not model or model == "" then return end
    local cached = layouts[model]
    if cached ~= nil then return cached or nil end

    local layout = { groups = {} }
    for id = 0, math.min(ent:GetFlexNum(), 96) - 1 do
        if ent:GetFlexName(id) == controller then
            layout.flex = id
            break
        end
    end
    for _, group in ipairs(ent:GetBodyGroups()) do
        if string.sub(group.name, 1, #marker) == marker and group.num > 1 and group.num % 2 == 0 then
            layout.groups[#layout.groups + 1] = { id = group.id, base = group.num / 2 }
        end
    end
    if layout.flex == nil and #layout.groups == 0 then
        -- Retenter si le modele n'a pas encore fini son chargement.
        if ent:GetBoneCount() > 0 then layouts[model] = false end
        return
    end
    layouts[model] = layout
    return layout
end

-- Les apercus transmettent le sexe du personnage affiche explicitement.
-- Les doubles d'un joueur peuvent transmettre directement leur proprietaire.
-- tab (facultatif, 09/12/2026) : la table de ent (GetTable), lue et ecrite a la place de ent.X ; sans tab, comme avant.
function ARK_ApplyOutfitShape(ent, sex, tab)
    if not IsValid(ent) then return false end
    local tt = tab or ent
    -- La silhouette suit le meme chemin : joueur, doubles, ragdoll et apercus qui
    -- passent leur proprietaire. Avant le test de la coupe : elle vaut aussi pour
    -- les tenues qui n'ont pas de coupe femme (sh_ark_silhouette.lua).
    if ARK_ApplySilhouette and IsValid(sex) and sex.GetNWString then
        ARK_ApplySilhouette(ent, sex:GetNWString("CharacterSilhouette", ""), tab)
    end
    local layout = Layout(ent)
    if not layout then return false end
    if IsValid(sex) and sex.GetNWString then
        sex = sex:GetNWString("CharacterSexe", "Homme")
    end
    sex = isstring(sex) and string.lower(sex) or tt.ARKOutfitSex
    local female = sex == "femme" or sex == "female" or sex == "girl"
    local male = sex == "homme" or sex == "male" or sex == "boy"
    if not female and not male then return false end
    tt.ARKOutfitSex = female and "femme" or "homme"
    local weight = female and 1 or 0
    if layout.flex ~= nil and ent:GetFlexWeight(layout.flex) ~= weight then
        ent:SetFlexWeight(layout.flex, weight)
    end
    for _, group in ipairs(layout.groups) do
        local current = ent:GetBodygroup(group.id)
        -- Conserver capuche, manches, etc. lors d'un changement de morphologie.
        local selected = current % group.base + weight * group.base
        if current ~= selected then ent:SetBodygroup(group.id, selected) end
    end
    return true
end

-- 23/11/2026 (fps) : une fois par joueur et par image. Flex et bodygroups restent poses sur l'entite ; en foule le
-- moteur relance PrePlayerDraw a chaque enfant dessine (tete, arme), 3 passages par joueur et par image.
-- Banc : 0,59 -> 0,29 ms par image a 45 joueurs.
local vuMorpho = setmetatable({}, {__mode = "k"})
-- 09/12/2026 (FPS de l'apparence) : champs du joueur lus dans sa table, sans le __index de player.lua.
-- Coupe-circuit : ark_apparence_legere 0 (sh_ark_dessin_reglages.lua).
local GetTableMorpho = FindMetaTable("Entity").GetTable
local cvMorphoLegere
local function morphoLegere()
    if not cvMorphoLegere then cvMorphoLegere = GetConVar("ark_apparence_legere") end
    return not cvMorphoLegere or cvMorphoLegere:GetBool()
end
hook.Add("PrePlayerDraw", "ARK_MorphologieTenue", function(ply)
    local image = FrameNumber()
    if vuMorpho[ply] == image then return end
    vuMorpho[ply] = image
    ARK_ApplyOutfitShape(ply, ply, morphoLegere() and GetTableMorpho(ply) or nil)
end)

hook.Add("CreateClientsideRagdoll", "ARK_MorphologieTenue", function(owner, ragdoll)
    ARK_ApplyOutfitShape(ragdoll, owner)
end)

