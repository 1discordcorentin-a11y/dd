-- oink.industries
-- lua source: addons/lp_inventaire/lua/lp_inventaire/cl_gilets.lua
--[[-------------------------------------------------------------------------
    lp_inventaire : gilet visible sur le personnage (client) — v1.3
    Modèle de l'addon « Gilet Par Balles » (Workshop 2928648793), placé sur l'os Spine2 avec le décalage
    de l'addon (validé en jeu). Couleur par type : 3 matériaux créés ici à partir de la texture de
    l'addon ($color2 : gris / noir / vert olive), appliqués au moment du dessin (MaterialOverride).
    - Porté : dessiné dans PostPlayerDraw (rien en 1re personne, rien si le joueur est invisible ou hors
      de vue), seulement si le joueur PORTE un gilet (pas « dès qu'il a de l'armure ») et n'est pas en
      uniforme (police, RAID, pompiers).
    - Au sol (lp_gilet_*, « kevlar vest », gilet posé depuis le sac) : même modèle, même couleur.
    - Le dessin automatique de l'addon (hook « manual_model_draw_example ») est retiré.
    Coût : un seul modèle client partagé, repositionné pour chaque joueur dessiné ; aucun calcul hors dessin.
---------------------------------------------------------------------------]]
local gc = LPInv.Config.Gilets

---------------------------------------------------------------- matériaux colorés
local MATS = {}
for i, t in ipairs(LPInv.Gilets) do
    MATS[i] = CreateMaterial("LPGilet_" .. t.id, "VertexLitGeneric", {
        ["$basetexture"] = gc.Texture,
        ["$bumpmap"] = gc.Relief,
        ["$color2"] = string.format("[%.3f %.3f %.3f]", t.teinte[1], t.teinte[2], t.teinte[3]),
    })
end

---------------------------------------------------------------- modèle partagé
local cs
local function modele()
    if IsValid(cs) then return cs end
    if not util.IsValidModel(gc.Modele) then return nil end
    cs = ClientsideModel(gc.Modele, RENDERGROUP_OPAQUE)
    if not IsValid(cs) then cs = nil return nil end
    cs:SetNoDraw(true)
    return cs
end

---------------------------------------------------------------- gilet porté
local dessin = false     -- garde-fou : jamais de dessin imbriqué
hook.Add("PostPlayerDraw", "LPInv.Gilets", function(ply)
    if dessin then return end
    local t = LPInv.GiletPorte(ply)
    if not t or not ply:Alive() or not LPInv.GiletVisible(ply) then return end
    local idOs = ply:LookupBone(gc.Os)
    local mat = idOs and ply:GetBoneMatrix(idOs)
    if not mat then return end
    local m = modele()
    if not m then return end
    local pos, ang = LocalToWorld(gc.Decalage, gc.Angle, mat:GetTranslation(), mat:GetAngles())
    dessin = true
    m:SetPos(pos)
    m:SetAngles(ang)
    m:SetupBones()
    render.MaterialOverride(MATS[t.n])
    m:DrawModel()
    render.MaterialOverride(nil)
    dessin = false
end)

---------------------------------------------------------------- gilet au sol
function LPInv.DessinerGiletSol(ent, i)
    local mat = MATS[i]
    if mat then render.MaterialOverride(mat) end
    ent:DrawModel()
    if mat then render.MaterialOverride(nil) end
end

---------------------------------------------------------------- l'addon d'origine
local function reprendre()
    -- son dessin automatique (sur tout joueur qui a de l'armure, sans couleur) : remplacé par le nôtre
    hook.Remove("PostPlayerDraw", "manual_model_draw_example")
    for classe, i in pairs(LPInv.GiletParEntite) do
        if string.sub(classe, 1, 9) ~= "lp_gilet_" then
            local st = scripted_ents.GetStored(classe)
            if st and st.t then
                st.t.PrintName = LPInv.Gilets[i].nom
                st.t.Category = "Liberty Paris"
                st.t.Draw = function(self) LPInv.DessinerGiletSol(self, i) end
            end
        end
    end
end
hook.Add("InitPostEntity", "LPInv.Gilets", reprendre)
if IsValid(LocalPlayer()) then reprendre() end   -- rechargement à chaud

