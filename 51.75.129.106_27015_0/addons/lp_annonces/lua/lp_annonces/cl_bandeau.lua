-- oink.industries
-- lua source: addons/lp_annonces/lua/lp_annonces/cl_bandeau.lua
local A = LPAnnonces
local file = {}
local demonstration
local titre, nom, detail

local function duree(s)
    if s < 60 then return s .. " s" end
    local reste = s % 60
    return math.floor(s / 60) .. " min" .. (reste > 0 and (" " .. reste .. " s") or "")
end

local function recevoir(typeAvis, id, motif, secondes, apercu)
    local style = A.Types[typeAvis]
    if not style then return end
    local cfg = apercu or A.Config[typeAvis]
    local cible = Player(id)
    local personne = "Personne inconnue"
    if IsValid(cible) then
        personne = LPConn and LPConn.Nom and LPConn.Nom(cible) or cible:Nick()
    end
    if LPConn and LPConn.Anonymiser then motif = LPConn.Anonymiser(motif) end
    local peine = secondes > 0 and duree(secondes) or ""
    if not apercu then hook.Run("LPAnnonces_Recue", typeAvis, id, personne, motif, secondes) end
    local vars = { nom = personne, motif = motif, duree = peine, secondes = secondes > 0 and tostring(secondes) or "" }
    local function formater(s)
        return string.Trim((s:gsub("{(%w+)}", vars)))
    end
    local entete, message, complement = formater(cfg.titre), formater(cfg.message), formater(cfg.detail)
    if entete == "" then entete = style.titre end
    if not cfg.badge then peine = "" end
    local sansHUD = not LPHud or not LPHud.HautY
    if sansHUD or (cfg.console and not apercu) then
        local texte = entete .. " · " .. message
        if peine ~= "" then texte = texte .. " · " .. peine end
        if complement ~= "" then texte = texte .. " — " .. complement end
        if cfg.console and not apercu then print("[LP] " .. texte) end
        if sansHUD then notification.AddLegacy(texte, 0, cfg.duree) return end
    end

    local carte = {
        id = id, style = style, personne = message, motif = complement, peine = peine,
        arrivee = RealTime(), duree = cfg.duree, entete = entete, cfg = cfg,
    }
    if apercu then
        demonstration = carte
        return
    end
    demonstration = nil
    for i = #file, 1, -1 do
        local avis = file[i]
        if avis.id == id and (avis.style.famille == style.famille
            or (typeAvis == "arrestation" and avis.style.famille == "avis")) then
            table.remove(file, i)
        end
    end
    if #file >= 5 then table.remove(file, 2) end
    file[#file + 1] = carte
end

net.Receive("LPAnnonces.Avis", function()
    recevoir(net.ReadString(), net.ReadUInt(32), net.ReadString(), net.ReadUInt(32))
end)

hook.Add("LPHud_Echelle", "LPAnnonces", function()
    if demonstration then demonstration.largeur = nil end
    for _, avis in ipairs(file) do avis.largeur = nil end
end)

hook.Add("HUDPaint", "LPAnnonces", function()
    local avis = demonstration or file[1]
    if not avis then return end
    local H = LPHud
    local S, C = H.S, H.Config.Couleurs
    local maintenant = RealTime()
    if not avis.debut and maintenant - avis.arrivee > 45 then
        if demonstration then demonstration = nil else table.remove(file, 1) end
        return
    end
    avis.debut = avis.debut or maintenant
    local t = maintenant - avis.debut
    if t >= avis.duree then
        if demonstration then demonstration = nil else table.remove(file, 1) end
        H.HautY("annonces", 0, 25)
        return
    end
    if not titre then
        titre = H.Police("AvisTitre", 800, 14)
        nom = H.Police("AvisNom", 800, 20)
        detail = H.Police("AvisMotif", 600, 15)
    end
    local w = math.min(S(432), ScrW() - S(32))
    if avis.largeur ~= w then
        avis.largeur = w
        avis.badge = avis.peine ~= "" and H.Largeur(avis.peine, titre) + S(22) or 0
        avis.titre = H.Couper(avis.entete, titre, w - S(86) - avis.badge)
        avis.nom = H.Couper(avis.personne, nom, w - S(86) - avis.badge)
        avis.lignes = H.Lignes(avis.motif, detail, w - S(84), 2)
    end
    local h = S(74 + #avis.lignes * 20)
    local f = math.Clamp(math.min(t / 0.18, (avis.duree - t) / 0.28), 0, 1)
    local x = math.floor((ScrW() - w) / 2)
    local y = H.HautY("annonces", h, 25) - S(10 * (1 - f))
    local couleur = C[avis.cfg.couleur]
    local a = math.floor(255 * f)
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("annonces", x, y, w, h, 0.5, 0) end
    H.BoiteBord(x, y, w, h, S(16), C.Fond, C.Bord, a)
    H.Rond(x + S(33), y + S(35), S(20), couleur, 38 * f)
    H.Icone(avis.cfg.icone, x + S(33), y + S(35), S(22), couleur, a)
    local gauche = x + S(66)
    H.Texte(avis.titre, titre, gauche, y + S(12), couleur, a)
    H.Texte(avis.nom, nom, gauche, y + S(31), C.Texte, a)
    if avis.badge > 0 then
        local bx = x + w - S(16) - avis.badge
        H.Boite(bx, y + S(23), avis.badge, S(26), S(10), couleur, 38 * f)
        H.Texte(avis.peine, titre, bx + avis.badge / 2, y + S(36) - H.Hauteur(titre) / 2, C.Texte, a, 1)
    end
    for i, ligne in ipairs(avis.lignes) do
        H.Texte(ligne, detail, gauche, y + S(37 + 20 * i), C.TexteGris, a)
    end
    H.Boite(gauche, y + h - S(8), (w - S(84)) * (1 - t / avis.duree), S(2), S(1), couleur, a)
    if disposition then disposition.Fin() end
end)

-- Aperçu purement local, sans changement d'état DarkRP.
function A.Apercu(typeAvis, cfg)
    if not A.Types[typeAvis] then return end
    local motif = (typeAvis == "recherche" or typeAvis == "mandat") and "Vol de véhicule avec délit de fuite" or ""
    recevoir(typeAvis, LocalPlayer():UserID(), motif, typeAvis == "arrestation" and 240 or 0, cfg or A.Config[typeAvis])
end
concommand.Add("lp_annonces_test", function(_, _, args)
    A.Apercu(args[1] or "arrestation")
end)

