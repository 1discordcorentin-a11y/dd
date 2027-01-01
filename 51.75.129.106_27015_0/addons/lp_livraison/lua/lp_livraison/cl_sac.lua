-- oink.industries
-- lua source: addons/lp_livraison/lua/lp_livraison/cl_sac.lua
--[[-------------------------------------------------------------------------
    lp_livraison : sac « Liberty Eats » sur le dos des livreurs (client).
    Un ClientsideModel par livreur proche, attaché à l'os Spine2 (FollowBone) : le moteur le dessine lui-même
    avec le joueur (jamais de dessin manuel dans PostPlayerDraw : récursion et chute d'images constatées avec la tenue du préfet).
    Vérification toutes les 0,25 s seulement : création, suppression, masquage (mort, loin, dormant, vue à la 1re personne).
    Réglage : lp_livraison_sac x y z tangage lacet roulis (client, appliqué tout de suite ; ligne de config affichée).
---------------------------------------------------------------------------]]
local R = LPLivraison
local cfg = R.Config.Sac

local sacs = {}          -- [joueur] = { ent, modele (du joueur), os }
local reglage = { Pos = cfg.Pos, Ang = cfg.Ang }

local function retirer(ply)
    local s = sacs[ply]
    if s and IsValid(s.ent) then s.ent:Remove() end
    sacs[ply] = nil
end

local function attacher(ply, s)
    local os = ply:LookupBone(cfg.Os)
    if not os then s.ent:SetNoDraw(true) s.os = nil return end
    s.ent:FollowBone(ply, os)
    s.ent:SetLocalPos(reglage.Pos)
    s.ent:SetLocalAngles(reglage.Ang)
    s.modele, s.os = ply:GetModel(), os
end

local function creer(ply)
    local e = ClientsideModel(cfg.Modele, RENDERGROUP_OPAQUE)
    if not IsValid(e) then return nil end
    if cfg.Echelle and cfg.Echelle ~= 1 then e:SetModelScale(cfg.Echelle, 0) end
    local s = { ent = e }
    sacs[ply] = s
    attacher(ply, s)
    return s
end

local modeleOk, modeleT = false, 0
local function verifier()
    -- pack Workshop pas (encore) monté : nouvel essai toutes les 10 s, aucune erreur
    if not modeleOk then
        if RealTime() < modeleT then return end
        modeleT = RealTime() + 10
        modeleOk = util.IsValidModel(cfg.Modele) or file.Exists(cfg.Modele, "GAME")
        if not modeleOk then return end
    end
    local moi = LocalPlayer()
    if not IsValid(moi) then return end
    local oeil = EyePos()
    local dmax = cfg.Distance ^ 2
    for ply, _ in pairs(sacs) do
        if not IsValid(ply) or not R.EstLivreur(ply) then retirer(ply) end
    end
    for _, ply in ipairs(player.GetAll()) do
        if R.EstLivreur(ply) then
            local loin = ply:GetPos():DistToSqr(oeil) > dmax
            local s = sacs[ply]
            if not s and not loin and not ply:IsDormant() then s = creer(ply) end
            if s then
                if not IsValid(s.ent) then retirer(ply)
                else
                    if s.modele ~= ply:GetModel() then attacher(ply, s) end     -- changement de tenue : l'os peut changer
                    local cache = loin or ply:IsDormant() or not ply:Alive() or not s.os
                        or (ply == moi and not ply:ShouldDrawLocalPlayer())
                        or ply:GetNoDraw()
                    s.ent:SetNoDraw(cache)
                end
            end
        end
    end
end
timer.Create("LPLivraison.Sacs", 0.25, 0, verifier)

hook.Add("EntityRemoved", "LPLivraison.Sacs", function(e) if sacs[e] then retirer(e) end end)

concommand.Add("lp_livraison_sac", function(_, _, a)
    local n = {}
    for i = 1, 6 do n[i] = tonumber(a[i]) end
    if not n[6] then
        print(string.format("[lp_livraison] Actuel : lp_livraison_sac %.2f %.2f %.2f %.2f %.2f %.2f",
            reglage.Pos.x, reglage.Pos.y, reglage.Pos.z, reglage.Ang.p, reglage.Ang.y, reglage.Ang.r))
        print("  (x y z = décalage depuis l'os Spine2 ; tangage lacet roulis en degrés)")
        return
    end
    reglage = { Pos = Vector(n[1], n[2], n[3]), Ang = Angle(n[4], n[5], n[6]) }
    for ply, s in pairs(sacs) do if IsValid(ply) and IsValid(s.ent) then attacher(ply, s) end end
    print(string.format("[lp_livraison] À recopier dans sh_config.lua :\n        Pos = Vector(%.2f, %.2f, %.2f),\n        Ang = Angle(%.2f, %.2f, %.2f),", n[1], n[2], n[3], n[4], n[5], n[6]))
end)

-- diagnostic : lp_livraison_sac_diag (client)
concommand.Add("lp_livraison_sac_diag", function()
    local n, vis = 0, 0
    for ply, sc in pairs(sacs) do if IsValid(ply) and IsValid(sc.ent) then n = n + 1 if not sc.ent:GetNoDraw() then vis = vis + 1 end end end
    print(string.format("[lp_livraison] modèle %s : %s (fichier %s) · sacs créés %d, affichés %d · toi livreur : %s",
        cfg.Modele, util.IsValidModel(cfg.Modele) and "valide" or "INTROUVABLE", file.Exists(cfg.Modele, "GAME") and "présent" or "absent",
        n, vis, tostring(R.EstLivreur(LocalPlayer()))))
    print("  À la première personne, ton propre sac est masqué (normal). Vue à la 3e personne ou un autre livreur pour le voir.")
end)

