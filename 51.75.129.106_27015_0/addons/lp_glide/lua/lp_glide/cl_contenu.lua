-- oink.industries
-- lua source: addons/lp_glide/lua/lp_glide/cl_contenu.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : inventaire du contenu des véhicules lp_glide (CLIENT, lecture seule)
    But : savoir, AVANT de retirer Photon (ou tout autre addon), quels fichiers
    nos véhicules Glide utilisent et quel addon installé les fournit.

    « lp_glide_contenu »  → console + data/lp_glide_contenu.txt (sur ton PC)
    Pour chaque fichier : les addons qui le contiennent. Signale :
      [PHOTON SEUL]  fourni uniquement par Photon : à extraire dans un pack LP avant de retirer Photon
      [ABSENT]       introuvable (déjà manquant aujourd'hui)
    Parcourt : modèles des véhicules et des accessoires (+ leurs matériaux et textures),
    pièces séparées, triflash DIR, sons de sirène, matériaux de livrée.
---------------------------------------------------------------------------]]
local CLES_TEXTURE = { "$basetexture", "$basetexture2", "$bumpmap", "$normalmap", "$envmapmask", "$detail",
                       "$phongexponenttexture", "$selfillummask", "$lightwarptexture", "$blendmodulatetexture" }

local function EstPhoton(addon)
    return tostring(addon.wsid) == "339648087" or string.find(string.lower(addon.title or ""), "photon", 1, true) ~= nil
end

local function Textures(vmt, ajouter)
    local txt = file.Read(vmt, "GAME")
    if not txt then return end
    local kv = util.KeyValuesToTable(txt) or {}
    for _, cle in ipairs(CLES_TEXTURE) do
        local v = kv[cle] or kv[string.sub(cle, 2)]
        if isstring(v) and v ~= "" then
            ajouter("materials/" .. string.gsub(string.lower(v), "%.vtf$", "") .. ".vtf", vmt)
        end
    end
end

concommand.Add("lp_glide_contenu", function()
    local fichiers, ordre = {}, {}
    local function ajouter(chemin, origine)
        chemin = string.lower(string.gsub(chemin, "\\", "/"))
        if not fichiers[chemin] then
            fichiers[chemin] = origine
            ordre[#ordre + 1] = chemin
        end
    end
    local function materiau(m, origine)
        if not isstring(m) or m == "" or string.sub(m, 1, 1) == "!" then return end
        local vmt = "materials/" .. string.lower(m) .. ".vmt"
        ajouter(vmt, origine)
        Textures(vmt, ajouter)
    end
    local function modele(mdl, origine)
        if not isstring(mdl) or mdl == "" then return end
        mdl = string.lower(mdl)
        if fichiers[mdl] then return end
        ajouter(mdl, origine)
        -- matériaux du modèle (et leurs textures)
        local e = ClientsideModel(mdl, RENDERGROUP_OTHER)
        if IsValid(e) then
            for _, m in ipairs(e:GetMaterials() or {}) do materiau(m, mdl) end
            e:Remove()
        end
    end
    local function son(s, origine)
        if not isstring(s) or s == "" then return end
        s = string.gsub(s, "^[%)%^%#%*%<%>%@%!%?%$]+", "")
        ajouter("sound/" .. s, origine)
    end

    for classe, def in pairs(scripted_ents.GetList()) do
        if string.sub(classe, 1, 6) == "lp_gl_" then
            local ENT = scripted_ents.Get(classe) -- avec l'héritage (modèle de base)
            if ENT then
                modele(ENT.ChassisModel, classe)
                for _, p in ipairs(ENT.LPProps or {}) do
                    modele(p.model, classe)
                    for _, m in pairs(p.submaterials or {}) do materiau(m, classe) end
                end
                for k, m in pairs(ENT.LPSubMaterials or {}) do if isnumber(k) then materiau(m, classe) end end
                materiau(ENT.LPSmartSkin, classe)
                materiau(ENT.LPMaterial, classe)
                son(ENT.SirenLoopSound, classe)
                son(ENT.SirenLoopAltSound, classe)
                if ENT.LPDir and LPDir then
                    local geo = LPDir.MODELES[string.lower(ENT.ChassisModel or "")]
                    if geo and geo.triflash then modele(geo.triflash.model, classe .. " (triflash)") end
                end
            end
        end
    end
    table.sort(ordre)

    -- Quel addon fournit chaque fichier
    local addons = {}
    for _, a in ipairs(engine.GetAddons()) do
        if a.mounted then addons[#addons + 1] = a end
    end
    local out = { "Inventaire du contenu lp_glide — " .. os.date("%d/%m/%Y %H:%M") .. " — " .. #ordre .. " fichiers, " .. #addons .. " addons montés", "" }
    local nPhoton, nAbsent = 0, 0
    for _, f in ipairs(ordre) do
        local fournis, photon, autres = {}, false, false
        for _, a in ipairs(addons) do
            if file.Exists(f, a.title) then
                fournis[#fournis + 1] = (a.title or "?") .. " [" .. tostring(a.wsid) .. "]"
                if EstPhoton(a) then photon = true else autres = true end
            end
        end
        local etat
        if #fournis == 0 then
            if file.Exists(f, "GAME") then
                etat = "[jeu / addon local]"
            else
                etat = "[ABSENT]"
                nAbsent = nAbsent + 1
            end
        elseif photon and not autres then
            etat = "[PHOTON SEUL]"
            nPhoton = nPhoton + 1
        else
            etat = "[ok]"
        end
        out[#out + 1] = string.format("%-16s %s  <- %s   (utilisé par %s)", etat, f,
            #fournis > 0 and table.concat(fournis, ", ") or "-", fichiers[f])
    end
    table.insert(out, 2, string.format("Résumé : %d fichier(s) fournis UNIQUEMENT par Photon, %d absent(s).", nPhoton, nAbsent))
    file.Write("lp_glide_contenu.txt", table.concat(out, "\n"))
    for _, l in ipairs(out) do
        if not string.StartWith(l, "[ok]") then print("[LP] " .. l) end
    end
    chat.AddText(Color(120, 200, 255), "[LP Glide] ", color_white,
        string.format("%d fichiers vérifiés : %d fournis seulement par Photon, %d absents. Détail : data/lp_glide_contenu.txt", #ordre, nPhoton, nAbsent))
end)

