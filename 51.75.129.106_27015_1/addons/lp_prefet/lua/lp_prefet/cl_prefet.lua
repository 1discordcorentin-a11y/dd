-- oink.industries
-- lua source: addons/lp_prefet/lua/lp_prefet/cl_prefet.lua
--[[-------------------------------------------------------------------------
    lp_prefet : casquette et épaulettes (client).
    Deux modèles clientside « bonemerge » par préfet : le moteur les dessine lui-même avec le joueur.
    Aucun dessin manuel (1.0.2) : dessiner une pièce bonemerge depuis PostPlayerDraw redessine le joueur, donc boucle.
    Un passage toutes les 0,25 s crée / retire les pièces et les cache pour sa propre vue à la première personne.
---------------------------------------------------------------------------]]
local P = LPPrefet
local cfg = P.Config

local pieces = {}       -- [ply] = { entités }
local manquant = false

local function retirer(ply)
    local l = pieces[ply]
    if not l then return end
    for _, e in ipairs(l) do if IsValid(e) then e:Remove() end end
    pieces[ply] = nil
end

local function creer(ply)
    local l = {}
    for _, chemin in ipairs(cfg.Ancien.Pieces) do
        if util.IsValidModel(chemin) then
            local e = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
            if IsValid(e) then
                e:SetParent(ply)
                e:AddEffects(EF_BONEMERGE)
                l[#l + 1] = e
            end
        elseif not manquant then
            manquant = true
            print("[lp_prefet] Modèle absent : " .. chemin .. " (contenu « Liberty Paris - Tenue de préfet » non installé ?)")
        end
    end
    pieces[ply] = l
    return l
end

local function porte(ply)
    -- pièces en bonemerge : ancienne tenue seulement (le nouveau modèle a sa casquette et ses pattes d'épaule)
    return ply:GetNW2Bool("LPPrefet", false) and ply:Alive() and not ply:IsDormant() and string.lower(ply:GetModel() or "") == cfg.Ancien.Modele
end

timer.Create("LPPrefet.Pieces", 0.25, 0, function()
    local moi = LocalPlayer()
    for _, ply in ipairs(player.GetAll()) do
        if porte(ply) then
            local l = pieces[ply] or creer(ply)
            local cache = ply:GetNoDraw() or (ply == moi and not ply:ShouldDrawLocalPlayer())
            for i = 1, #l do
                local e = l[i]
                if not IsValid(e) then retirer(ply) break end
                if e:GetParent() ~= ply then e:SetParent(ply) e:AddEffects(EF_BONEMERGE) end
                if e:GetNoDraw() ~= cache then e:SetNoDraw(cache) end
            end
        elseif pieces[ply] then
            retirer(ply)
        end
    end
    for ply in pairs(pieces) do
        if not IsValid(ply) then retirer(ply) end
    end
end)


-- 1.1.0 : menu C « Tenue de préfet » pour ceux qui ont le droit lp_prefet_tenue (le serveur revérifie)
hook.Add("LPHud_MenuC", "LPPrefet.Tenue", function(items)
    local moi = LocalPlayer()
    if not IsValid(moi) then return end
    if moi:GetNW2Bool("LPPrefet", false) and string.lower(moi:GetModel() or "") == cfg.Modele then
        items[#items + 1] = {
            label = "Casquette", icone = "shirt",
            fn = function() RunConsoleCommand("lp_prefet_casquette") end,
            interrupteur = function() return not moi:GetNW2Bool("LPPrefet_SansCasquette", false) end,
        }
    end
    if not LPPrefet.PeutPorter(moi) then return end
    items[#items + 1] = {
        label = "Tenue de préfet", icone = "shirt",
        fn = function() RunConsoleCommand("lp_prefet") end,
        interrupteur = function() return moi:GetNW2Bool("LPPrefet", false) end,
    }
end)

