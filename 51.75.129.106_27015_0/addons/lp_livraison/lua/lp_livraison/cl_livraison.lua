-- oink.industries
-- lua source: addons/lp_livraison/lua/lp_livraison/cl_livraison.lua
--[[-------------------------------------------------------------------------
    lp_livraison : affichage de la commande en cours (client). Ne décide de rien : tout vient du serveur.
    - Bandeau en haut : étape (à récupérer / à livrer), lieu, temps restant, paie prévue, distance.
    - Colonne de lumière sur la cible + repère au bord de l'écran ; invite « E » à portée.
    - Résultat 6 s à la fin (paie, bonus, pourboire) ou raison de l'annulation.
    NB : se charge avant lp_hud : LPHud est lu à l'affichage, jamais au chargement du fichier.
---------------------------------------------------------------------------]]
local R = LPLivraison
local cfg = R.Config

R.Ma = nil              -- commande : { etape, resto, restoPos, adresse, adressePos, debut, limite, expire, paie }
R.Session = R.Session or { n = 0, gains = 0, restos = 0, adresses = 0, heure = 0, pause = 0 }
R.Resultat = nil        -- { res, paie, bonus, pourboire, texte, t }

local P, LH = {}, {}
local policesFaites = false
local function polices()
    local H = LPHud
    if not H then return false end
    P.Marque = H.Police("LPLivMarque", 900, 11)
    P.Titre  = H.Police("LPLivTitre", 800, 17)
    P.Texte  = H.Police("LPLivTexte", 600, 13)
    P.Chrono = H.Police("LPLivChrono", 800, 22)
    P.Grand  = H.Police("LPLivGrand", 900, 30)
    P.Touche = H.Police("LPLivTouche", 900, 15)
    for k, v in pairs(P) do LH[k] = H.Hauteur(v) end
    policesFaites = true
    return true
end
hook.Add("LPHud_Echelle", "LPLivraison.Polices", function() if policesFaites then polices() end end)

local NUIT, IVOIRE, GRIS, OR, ROUGE, VERT, AMBRE = { 11, 20, 40 }, { 243, 239, 227 }, { 155, 164, 185 }, { 232, 176, 52 }, { 235, 70, 60 }, { 90, 220, 120 }, { 255, 150, 40 }
local function largeur(t, police) surface.SetFont(police) return (surface.GetTextSize(t)) end
local function son(s) if s then surface.PlaySound(s) end end
local function argent(n) return LPCore and LPCore.Argent and LPCore.Argent(n) or (n .. " €") end
R.ArgentTexte = argent
function R.Duree(s)
    s = math.max(0, math.floor(s or 0))
    return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

---------------------------------------------------------------- réseau
-- l'écran n'est reconstruit que si sa structure change (les chiffres sont lus en direct au dessin)
local signature
local function rafraichirAppli()
    local s = R.Session
    local sig = string.format("%d/%d/%d/%d/%d/%s/%s", R.Ma and R.Ma.etape or 0, s.n, s.restos, s.adresses, s.heure,
        R.Offre and tostring(R.Offre.expire) or "-", tostring(s.dispo))
    if sig == signature then return end
    signature = sig
    local UI = LPTel and LPTel.UI
    if not UI or not UI.Ouvert() then return end
    local c = UI.Courant()
    if IsValid(c) and c.nom == "livraison" then UI.Rafraichir() end
end

net.Receive("LPLivraison.Etat", function()
    local avant = R.Ma
    if net.ReadBool() then
        local c = { etape = net.ReadUInt(2), resto = net.ReadString(), restoPos = net.ReadVector(),
                    adresse = net.ReadString(), adressePos = net.ReadVector(),
                    debut = net.ReadFloat(), limite = net.ReadFloat(), expire = net.ReadFloat(), paie = net.ReadUInt(16) }
        if not avant then son(cfg.Sons.Prise) R.Resultat = nil
        elseif avant.etape == 1 and c.etape == 2 then son(cfg.Sons.Recup) end
        R.Ma = c
    else
        R.Ma = nil
    end
    local s = R.Session
    s.n, s.gains, s.restos, s.adresses, s.heure = net.ReadUInt(8), net.ReadUInt(32), net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(6)
    s.pause = net.ReadFloat()
    local offreAvant = R.Offre
    if net.ReadBool() then
        R.Offre = { resto = net.ReadString(), restoPos = net.ReadVector(), adresse = net.ReadString(), adressePos = net.ReadVector(),
                    paie = net.ReadUInt(16), expire = net.ReadFloat() }
        if not offreAvant or offreAvant.expire ~= R.Offre.expire then
            R.Offre.recue = RealTime()
            local UI = LPTel and LPTel.UI
            if UI and UI.Ouvert() then
                UI.Bandeau("Liberty Eats : nouvelle commande · " .. R.Offre.resto)
                if UI.Vibrer then UI.Vibrer(0.4) end
            end
        else
            R.Offre.recue = offreAvant.recue
        end
    else
        R.Offre = nil
    end
    s.dispo = net.ReadBool()
    rafraichirAppli()
end)

net.Receive("LPLivraison.Fin", function()
    local f = { res = net.ReadUInt(2), paie = net.ReadUInt(32), bonus = net.ReadUInt(16), pourboire = net.ReadUInt(16), texte = net.ReadString(), t = RealTime() }
    R.Resultat = f
    son((f.res == 1 or f.res == 2) and cfg.Sons.Livre or cfg.Sons.Echec)
end)

net.Receive("LPLivraison.Reponse", function()
    local ok, texte = net.ReadBool(), net.ReadString()
    local UI = LPTel and LPTel.UI
    if UI and UI.Ouvert() then UI.Bandeau(texte, not ok and "erreur" or nil)
    elseif LPTel and LPTel.Info then LPTel.Info(texte, ok and 0 or 1)
    elseif LPHud and LPHud.Notifier then LPHud.Notifier(texte, ok and 0 or 1, 5)
    else chat.AddText(texte) end
end)

function R.Action(op)
    net.Start("LPLivraison.Action") net.WriteUInt(op, 3) net.SendToServer()
end

-- cible actuelle : position, nom, couleur, rayon
function R.Cible()
    local c = R.Ma
    if not c then return nil end
    if c.etape == 1 then return c.restoPos, c.resto, cfg.Couleurs.Resto, cfg.Rayon.Resto end
    return c.adressePos, c.adresse, cfg.Couleurs.Adresse, cfg.Rayon.Adresse
end

---------------------------------------------------------------- étiquette de repli pour le PNJ (si lp_inventaire est absent)
function R.Etiquette(ent, titre, sous)
    local H = LPHud
    if not H or (not policesFaites and not polices()) then return end
    local pos = ent:GetPos() + Vector(0, 0, 80)
    local ang = Angle(0, EyeAngles().y - 90, 90)
    cam.Start3D2D(pos, ang, 0.1)
        local w = math.max(largeur(titre, P.Titre), 240) + 60
        H.Boite(-w / 2, 0, w, LH.Titre + LH.Texte + 26, 12, NUIT, 225)
        H.Texte(titre, P.Titre, 0, 8, OR, 255, TEXT_ALIGN_CENTER)
        H.Texte(sous, P.Texte, 0, 12 + LH.Titre, GRIS, 255, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

---------------------------------------------------------------- monde : colonne de lumière sur la cible
local faisceau = Material("trails/laser")
local lueur = Material("sprites/light_glow02_add")
hook.Add("PostDrawTranslucentRenderables", "LPLivraison.Cible", function(_, ciel)
    if ciel or not R.Ma then return end
    local pos, _, c = R.Cible()
    local largeur = 46 + 8 * math.sin(RealTime() * 4)
    render.SetMaterial(faisceau)
    render.DrawBeam(pos, pos + Vector(0, 0, 600), largeur, 0, 1, Color(c[1], c[2], c[3], 200))
    render.SetMaterial(lueur)
    render.DrawSprite(pos + Vector(0, 0, 20), largeur * 3, largeur * 3, Color(c[1], c[2], c[3], 200))
end)

---------------------------------------------------------------- écran
local function carteResultat(H, S, W, Hh)
    local f = R.Resultat
    local age = RealTime() - f.t
    if age > 6 then R.Resultat = nil return end
    local e = math.Clamp(age / 0.3, 0, 1) * math.Clamp((6 - age) / 0.4, 0, 1)
    local w, h = S(400), S(132)
    local x, y = W / 2 - w / 2, Hh * 0.24
    H.Boite(x, y, w, h, S(16), NUIT, 238 * e)
    H.Boite(x + S(16), y + S(4), w - 2 * S(16), S(4), S(2), OR, 255 * e)
    H.Texte("LIBERTY EATS", P.Marque, W / 2, y + S(14), OR, 255 * e, TEXT_ALIGN_CENTER)
    if f.res == 1 or f.res == 2 then
        local total = f.paie + f.bonus + f.pourboire
        H.Texte("+ " .. argent(total), P.Grand, W / 2, y + S(14) + LH.Marque + S(6), f.res == 1 and VERT or AMBRE, 255 * e, TEXT_ALIGN_CENTER)
        local det = "Course " .. argent(f.paie)
        if f.bonus > 0 then det = det .. " · bonus express " .. argent(f.bonus) end
        if f.pourboire > 0 then det = det .. " · pourboire " .. argent(f.pourboire) end
        H.Texte(det, P.Texte, W / 2, y + h - S(46), IVOIRE, 255 * e, TEXT_ALIGN_CENTER)
        H.Texte(f.texte, P.Texte, W / 2, y + h - S(26), GRIS, 255 * e, TEXT_ALIGN_CENTER)
    else
        H.Texte(f.res == 3 and "COMMANDE EXPIRÉE" or "COMMANDE ANNULÉE", P.Titre, W / 2, y + S(14) + LH.Marque + S(12), ROUGE, 255 * e, TEXT_ALIGN_CENTER)
        H.Texte(f.texte, P.Texte, W / 2, y + h - S(36), GRIS, 255 * e, TEXT_ALIGN_CENTER)
    end
end

-- offre reçue (sans commande en cours) : rappel discret en haut de l'écran, la réponse se fait dans l'appli
local function carteOffre(H, S, W)
    local o = R.Offre
    local reste = o.expire - CurTime()
    if reste <= 0 then return end
    local telOuvert = LPTel and LPTel.UI and LPTel.UI.Ouvert()
    local bw, bh = S(500), S(78)
    local bx, by = W / 2 - bw / 2, H.HautY and H.HautY("livraison", bh, 50) or S(18)   -- file commune (lp_hud 2.3.11)
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("livraison", bx, by, bw, bh, 0.5, 0) end
    local pulse = 0.5 + 0.5 * math.sin(RealTime() * 5)
    H.Boite(bx, by, bw, bh, S(14), NUIT, 232)
    H.Boite(bx + S(14), by + S(19), S(38), S(38), S(10), OR, 180 + 75 * pulse)
    H.Texte("LE", P.Touche, bx + S(33), by + S(38) - LH.Touche / 2, NUIT, 255, TEXT_ALIGN_CENTER)
    local tx = bx + S(62)
    H.Texte("LIBERTY EATS · NOUVELLE COMMANDE", P.Marque, tx, by + S(12), OR, 255)
    H.Texte(H.Couper and H.Couper(o.resto .. " → " .. o.adresse, P.Titre, S(300)) or (o.resto .. " → " .. o.adresse), P.Titre, tx, by + S(12) + LH.Marque + S(3), IVOIRE, 255)
    local aide = telOuvert and "Réponds dans l'appli Liberty Eats" or ("Sors ton téléphone (" .. (LPTel and LPTel.NomTouche and LPTel.NomTouche() or "flèche haut") .. ") · appli Liberty Eats")
    H.Texte(aide, P.Texte, tx, by + S(15) + LH.Marque + LH.Titre + S(2), GRIS, 255)
    H.Texte("≈ " .. argent(o.paie), P.Chrono, bx + bw - S(18), by + S(14), VERT, 255, TEXT_ALIGN_RIGHT)
    H.Texte(math.ceil(reste) .. " s", P.Texte, bx + bw - S(18), by + S(18) + LH.Chrono, reste < 8 and ROUGE or GRIS, 255, TEXT_ALIGN_RIGHT)
    local frac = math.Clamp(reste / (R.Config.Offres.Duree), 0, 1)
    H.Boite(bx + S(14), by + bh - S(5), bw - S(28), S(3), S(1.5), { 34, 48, 77 }, 255)
    H.Boite(bx + S(14), by + bh - S(5), (bw - S(28)) * frac, S(3), S(1.5), OR, 255)
    if disposition then disposition.Fin() end
end

hook.Add("HUDPaint", "LPLivraison.HUD", function()
    if not R.Ma and not R.Resultat and not R.Offre then return end
    local H = LPHud
    if not H or (not policesFaites and not polices()) then return end
    local S = H.S
    local W, Hh = ScrW(), ScrH()
    if R.Resultat then carteResultat(H, S, W, Hh) end
    local c = R.Ma
    if not c then
        if R.Offre and not R.Resultat then carteOffre(H, S, W) end
        return
    end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local pos, nom, col, rayon = R.Cible()
    local maintenant = CurTime()
    local reste = c.limite - maintenant
    local retard = reste < 0

    -- bandeau du haut
    local bw, bh = S(500), S(78)
    local bx, by = W / 2 - bw / 2, H.HautY and H.HautY("livraison", bh, 50) or S(18)   -- file commune (lp_hud 2.3.11)
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("livraison", bx, by, bw, bh, 0.5, 0) end
    H.Boite(bx, by, bw, bh, S(14), NUIT, 230)
    H.Boite(bx + S(14), by + S(19), S(38), S(38), S(10), OR, 255)
    H.Texte("LE", P.Touche, bx + S(33), by + S(38) - LH.Touche / 2, NUIT, 255, TEXT_ALIGN_CENTER)
    local tx = bx + S(62)
    H.Texte(c.etape == 1 and "LIBERTY EATS · À RÉCUPÉRER" or "LIBERTY EATS · À LIVRER", P.Marque, tx, by + S(12), c.etape == 1 and OR or VERT, 255)
    H.Texte(H.Couper and H.Couper(nom, P.Titre, S(240)) or nom, P.Titre, tx, by + S(12) + LH.Marque + S(3), IVOIRE, 255)
    local m = R.Metres(lp:GetPos():Distance(pos))
    H.Texte(m .. " m" .. (c.etape == 2 and (" · de " .. c.resto) or ""), P.Texte, tx, by + S(15) + LH.Marque + LH.Titre + S(2), GRIS, 255)
    -- temps et paie (à droite)
    local tCol = retard and ROUGE or (reste < 30 and AMBRE or IVOIRE)
    H.Texte(retard and ("+" .. R.Duree(-reste)) or R.Duree(reste), P.Chrono, bx + bw - S(18), by + S(14), tCol, 255, TEXT_ALIGN_RIGHT)
    H.Texte(retard and "en retard · paie ÷ 2" or ("≈ " .. argent(c.paie)), P.Texte, bx + bw - S(18), by + S(18) + LH.Chrono, retard and ROUGE or GRIS, 255, TEXT_ALIGN_RIGHT)
    -- barre du temps restant
    local total = math.max(c.limite - c.debut, 1)
    local frac = retard and math.Clamp((c.expire - maintenant) / math.max(c.expire - c.limite, 1), 0, 1) or math.Clamp(reste / total, 0, 1)
    H.Boite(bx + S(14), by + bh - S(5), bw - S(28), S(3), S(1.5), { 34, 48, 77 }, 255)
    H.Boite(bx + S(14), by + bh - S(5), (bw - S(28)) * frac, S(3), S(1.5), retard and ROUGE or col, 255)
    if disposition then disposition.Fin() end

    -- repère de la cible (au bord de l'écran si elle est hors champ)
    local sc = (pos + Vector(0, 0, 90)):ToScreen()
    local x, y = sc.x, sc.y
    if not sc.visible then x, y = W - x, Hh - y end
    local bord = S(50)
    x, y = math.Clamp(x, W * 0.12, W * 0.88), math.Clamp(y, Hh * 0.2, Hh - S(150))
    H.Rond(x, y, S(15), col, 230)
    H.Texte(c.etape == 1 and "R" or "L", P.Touche, x, y - LH.Touche / 2, NUIT, 255, TEXT_ALIGN_CENTER)
    H.Texte(m .. " m", P.Texte, x, y + S(19), IVOIRE, 255, TEXT_ALIGN_CENTER)

    -- invite à portée (le serveur revérifie tout)
    if lp:GetPos():DistToSqr(pos) < (rayon + 40) ^ 2 then
        local texte, touche = nil, true
        if c.etape == 1 then texte = "Parle au restaurant pour récupérer la commande"
        elseif lp:InVehicle() then texte, touche = "Descends du véhicule pour livrer", false
        else texte = "Livrer la commande" end
        local w = S(64) + largeur(texte, P.Titre)
        local ix, iy = W / 2 - w / 2, Hh * 0.78   -- 1.2.3 : sous le forçage du coffre de la mairie (0,72)
        H.Boite(ix, iy, w, S(44), S(12), NUIT, 225)
        if touche then
            H.Boite(ix + S(10), iy + S(8), S(28), S(28), S(7), OR, 255)
            H.Texte("E", P.Touche, ix + S(24), iy + S(22) - LH.Touche / 2, NUIT, 255, TEXT_ALIGN_CENTER)
        end
        H.Texte(texte, P.Titre, ix + (touche and S(48) or S(18)), iy + S(22) - LH.Titre / 2, IVOIRE, 255)
    end
end)

