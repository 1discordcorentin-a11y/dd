-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/lbdh_parc/client/90_outils_staff.lua
--[[ LBDH : parc automobile, outils de diagnostic du staff (lbdh_parc_diag, lbdh_parc_maillage), sortis de cl_parc.lua le 11/11 ]]

local P = RCD.Parc
local I = P.I -- (partagé)
local BasVisible, ViderModeles, ModeleDe, M = I.BasVisible, I.ViderModeles, I.ModeleDe, I.M -- (partagé)

--------------------------------------------------------------------------------
-- Diagnostic du staff : « lbdh_parc_diag » écrit data/lbdh_parc_diag.json (pour chaque véhicule du catalogue :
-- bas visible / boîte de rendu, roues posées, chenilles séparées, icône trouvée). Sert à régler l'aperçu.
--------------------------------------------------------------------------------
concommand.Add("lbdh_parc_diag", function()
    local sortie = {}
    RCD.VehiclesList = RCD.VehiclesList or RCD.GetAllVehicles()
    for id, v in pairs(RCD.ClientTable["vehiclesTable"] or {}) do
        local infos = istable(RCD.VehiclesList) and RCD.VehiclesList[v.class] or {}
        local modele = isstring(infos.Model) and infos.Model or ""
        local r = { id = id, nom = v.name, classe = v.class, modele = modele, vid = P.VidDe and P.VidDe(modele) or nil }
        if modele ~= "" then
            local icone
            local propre = isstring(infos.Icon) and string.gsub(string.gsub(infos.Icon, "^materials/", ""), "%.png$", "") .. ".png" or nil
            for _, chemin in ipairs({ propre or "", "entities/" .. v.class .. ".png", "vgui/entities/" .. v.class .. ".png",
                "spawnicons/" .. string.gsub(modele, "%.mdl$", "") .. ".png" }) do
                if not icone and chemin ~= "" and file.Exists("materials/" .. chemin, "GAME") then icone = chemin end
            end
            r.icone = icone or "aucune"
            local e = { id = "diag" .. id, modele = modele, v = v, infos = infos, classe = v.class }
            local m = ModeleDe(e)
            if m and IsValid(m.ent) then
                local mn = m.ent:GetRenderBounds()
                r.boite_bas = math.Round(mn.z, 1)
                r.bas_visible = BasVisible(modele) and math.Round(BasVisible(modele), 1) or "?"
                r.sol = math.Round(m.sol, 1)
                local n = 0
                for _, w in pairs(m.ent.wheels or {}) do if IsValid(w) then n = n + 1 r.roue = w:GetModel() end end
                r.roues = n
                r.pistes = m.ent.pistes and #m.ent.pistes or 0
            else
                r.erreur = "modele introuvable"
            end
            local mb = istable(infos.Members) and infos.Members or {}
            r.custom_wheels = mb.CustomWheels and true or false
            r.essieu_milieu = isvector(mb.CustomWheelPosML)
            local g = gred and istable(gred.simfphys) and gred.simfphys[v.class]
            r.gred = istable(g)
            r.gred_tracks = istable(g) and istable(g.Tracks) and (g.Tracks.SeparateTracks and "separees" or "texture") or nil
        end
        sortie[#sortie + 1] = r
    end
    ViderModeles()
    file.Write("lbdh_parc_diag.json", util.TableToJSON(sortie, true))
    print("[LBDH parc] diagnostic : " .. #sortie .. " vehicules -> data/lbdh_parc_diag.json")
end)


-- « lbdh_parc_maillage <modèle> » : bas de chaque maillage (lié et posé par les os du dernier aperçu !camo)
concommand.Add("lbdh_parc_maillage", function(_, _, args)
    local modele = args[1] or ""
    local vid = P.VidDe and P.VidDe(modele)
    local a = vid and LBDH_Blindes and LBDH_Blindes.Apercus and LBDH_Blindes.Apercus[vid]
    local mats = a and a.matrices
    local ok, maillages, liaison = pcall(util.GetModelMeshes, modele, 0, 0)
    local sortie = { modele = modele, vid = vid, matrices = mats and table.Count(mats) or 0, maillages = {} }
    if ok and istable(maillages) then
        for i, m in ipairs(maillages) do
            local zl, zr, n, os = nil, nil, 0, {}
            for _, v in ipairs(m.verticies or m.triangles or {}) do
                n = n + 1
                local w = v.weights and v.weights[1]
                local b = w and w.bone or 0
                os[b] = true
                local M = mats and mats[b] and istable(liaison) and liaison[b] and liaison[b].matrix
                local pr = M and (mats[b] * liaison[b].matrix) * v.pos or v.pos
                if not zl or v.pos.z < zl then zl = v.pos.z end
                if not zr or pr.z < zr then zr = pr.z end
            end
            local ol = {}
            for b in pairs(os) do ol[#ol + 1] = b end
            sortie.maillages[i] = { materiau = m.material, sommets = n, bas_lie = zl and math.Round(zl, 1), bas_rendu = zr and math.Round(zr, 1), os = table.concat(ol, ",") }
        end
    end
    file.Write("lbdh_parc_maillage.json", util.TableToJSON(sortie, true))
end)

