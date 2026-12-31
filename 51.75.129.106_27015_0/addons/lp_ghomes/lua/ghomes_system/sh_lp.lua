-- oink.industries
-- lua source: addons/lp_ghomes/lua/ghomes_system/sh_lp.lua
--[[-------------------------------------------------------------------------
    lp_ghomes : adaptations Liberty Paris communes (client + serveur)
    - Clé de propriété = PERSONNAGE (décision du 03/11) : « SteamID#idPersonnage ». Le serveur la publie dans la
      variable réseau « LPGh_Cle » du joueur dès qu'un personnage est chargé (lp_personnages) ; sans lp_personnages,
      la clé est le SteamID (comportement d'origine).
    - Portes d'un logement : variable réseau « LPGh_Maison » (n° du logement) → les clés et le menu G (lp_hud)
      savent côté joueur qui a le droit de verrouiller / déverrouiller.
---------------------------------------------------------------------------]]
LPGhomes = LPGhomes or {}

-- clé du joueur (nil tant qu'aucun personnage n'est chargé)
function ghomes.cle(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return nil end
    if SERVER then
        if LPPerso then
            local p = ply.LPPerso
            if not p or not p.id then return nil end
            return ply:SteamID() .. "#" .. tostring(p.id)
        end
        return ply:SteamID()
    end
    local k = ply:GetNW2String("LPGh_Cle", "")
    return k ~= "" and k or nil
end

-- le joueur a-t-il accès à ce logement (locataire ou colocataire) ?
function ghomes.aAcces(ply, id)
    local h = ghomes.list[id]
    if not h or not IsValid(ply) then return false end
    if h.owner == ply then return true end
    local k = ghomes.cle(ply)
    return k ~= nil and table.HasValue(h.friends or {}, k)
end

-- n° du logement d'une porte (0 = porte ordinaire)
function ghomes.maisonDePorte(ent)
    if not IsValid(ent) then return 0 end
    return ent:GetNW2Int("LPGh_Maison", 0)
end

if CLIENT then
    -- côté joueur : DarkRP appelle ces hooks pour ply:canKeysLock / canKeysUnlock (menu G de lp_hud, clés)
    local function peut(ply, ent)
        local id = ghomes.maisonDePorte(ent)
        if id == 0 then return end
        return ghomes.aAcces(ply, id)
    end
    hook.Add("canKeysLock", "LPGhomes.Cles", peut)
    hook.Add("canKeysUnlock", "LPGhomes.Cles", peut)

    -- personnage chargé / changé : on reconstruit les panneaux (droits de colocataire)
    hook.Add("InitPostEntity", "LPGhomes.Cle", function()
        local lp = LocalPlayer()
        if not IsValid(lp) or not lp.SetNW2VarProxy then return end
        lp:SetNW2VarProxy("LPGh_Cle", function()
            timer.Simple(0, function()
                for id, h in ipairs(ghomes.list or {}) do
                    -- même nettoyage que client/network.lua avant de recréer les panneaux
                    for _, v in pairs(h.panels or {}) do
                        if IsValid(v) then
                            if vgui.Reset3D2DDermaLapin then vgui.Reset3D2DDermaLapin(v) end
                            v:Remove()
                        end
                    end
                    h.panels = {}
                    hook.Run("UpdatedHouseList", id)
                end
            end)
        end)
    end)
end

