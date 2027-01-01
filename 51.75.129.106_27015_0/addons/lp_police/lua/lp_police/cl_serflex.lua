-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_serflex.lua
--[[-------------------------------------------------------------------------
    lp_police : serflex à l'écran (client) — v1.5
    - personne attachée : bandeau « Tu es attaché », jauge pour se débattre (touche saut),
      compte à rebours avant de pouvoir se débattre, « bâillonné »
    - celui qui attache / qui coupe : anneau de progression au centre
    - celui qui traîne : bandeau avec les touches
    Les bras dans le dos sont ceux des menottes (cl_menottes.lua) ; aucun modèle n'est dessiné aux poignets.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPolice.UI
local C, S = U.C, U.S
local CS = LPPolice.Config.Serflex

local function bandeau(texte, sous, couleur, y, a, jauge)
    local P = U.P
    local w = math.max(H.Largeur(texte, P.Gras), sous and H.Largeur(sous, P.Petit) or 0, jauge and S(260) or 0) + S(58)
    local h = (sous and S(54) or S(40)) + (jauge and S(14) or 0)
    local x = (ScrW() - w) / 2
    H.BoiteBord(x, y, w, h, S(20), C.Fond, C.Bord, a)
    H.Rond(x + S(22), y + S(26), S(5), couleur, a)
    H.Texte(texte, P.Gras, x + S(38), y + S(9), C.Texte, a)
    if sous then H.Texte(sous, P.Petit, x + S(38), y + S(9) + U.LH.Gras + S(2), C.Gris, a) end
    if jauge then
        local jx, jy, jw = x + S(38), y + h - S(18), w - S(58)
        H.Boite(jx, jy, jw, S(6), S(3), C.Champ, a)
        H.Boite(jx, jy, jw * math.Clamp(jauge, 0, 1), S(6), S(3), C.Ambre, a)
    end
end

local function anneau(p, texte, icone, couleur)
    local cx, cy = ScrW() / 2, ScrH() / 2 + S(70)
    H.Rond(cx, cy, S(30), C.Fond, 235)
    U.Anneau(cx, cy, S(26), S(4), 1, C.Bord, 255)
    U.Anneau(cx, cy, S(26), S(4), math.Clamp(p, 0, 1), couleur, 255)
    H.Icone(icone, cx, cy, S(18), C.Texte)
    H.Texte(texte, U.P.Gras, cx, cy + S(40), C.Texte, 255, 1)
end

local fondu = 0
hook.Add("HUDPaint", "LPPolice.Serflex", function()
    local moi = LocalPlayer()
    if not IsValid(moi) then return end
    local t = CurTime()

    -- progression : attacher, se faire attacher, couper
    local fin = moi:GetNW2Float("LP_SerflexPose", 0)
    if fin > t then anneau(1 - (fin - t) / CS.Duree, "Tu attaches…", "lock", C.Ambre) end
    fin = moi:GetNW2Float("LP_SerflexSubit", 0)
    if fin > t then anneau(1 - (fin - t) / CS.Duree, "On t'attache !", "lock", C.Rouge) end
    fin = moi:GetNW2Float("LP_SerflexCoupe", 0)
    if fin > t then anneau(1 - (fin - t) / CS.Couper, "Tu détaches…", "cross", C.Vert) end

    -- personne attachée
    local attache = moi:GetNW2Bool("LP_Serflex", false)
    fondu = U.Approche(fondu, attache and 1 or 0, 8)
    if fondu < 0.01 then return end
    local a = 255 * fondu
    local y = ScrH() - S(186) + (1 - fondu) * S(20)
    local D = CS.Debattre
    local attente = D.Delai - (t - moi:GetNW2Float("LP_SerflexDepuis", t))
    local traine = moi:GetNW2Entity("LPPol_Escorte")
    local titre = "Tu es attaché" .. (moi:GetNW2Bool("LP_Baillon", false) and " et bâillonné" or "")
    local sous
    local jauge
    if IsValid(traine) then
        sous = "Traîné par " .. H.NomVisible(traine) .. " : impossible de te débattre"
    elseif attente > 0 then
        sous = "Tu pourras te débattre dans " .. math.ceil(attente) .. " s"
    else
        local touche = input.LookupBinding("+jump") or "ESPACE"
        sous = "Appuie plusieurs fois sur " .. string.upper(touche) .. " pour te débattre"
        jauge = moi:GetNW2Float("LP_SerflexEffort", 0) / 100
    end
    bandeau(titre, sous, C.Ambre, y, a, jauge)
end)

-- celui qui traîne une personne attachée aux serflex (objet serflex en main ou pas)
hook.Add("HUDPaint", "LPPolice.SerflexTraine", function()
    local moi = LocalPlayer()
    if not IsValid(moi) or LPPolice.EstMenotte(moi) then return end
    local e = LPPolice.Escorte and LPPolice.Escorte(moi)
    if not IsValid(e) or not LPPolice.EstSerflex(e) then return end
    bandeau("Tu traînes " .. H.NomVisible(e), "E sur elle : lâcher · clic droit sur un véhicule : l'y mettre · R : bâillon",
        C.Ambre, ScrH() - S(186), 255)
end)

-- 1.14.13 : aide au viseur pour les joueurs SANS serflex en main : « E : détacher (5 s) » (E géré par sv_serflex.lua).
-- Visée recalculée 10 fois par seconde.
local visee, prochaineVisee = nil, 0
hook.Add("HUDPaint", "LPPolice.SerflexAideG", function()
    local moi = LocalPlayer()
    if not IsValid(moi) or not LPPolice.MainsLibres(moi) or moi:GetNW2Float("LP_SerflexCoupe", 0) > 0 then return end
    if IsValid(LPPolice.Escorte(moi)) then return end
    local w = moi:GetActiveWeapon()
    if IsValid(w) and w:GetClass() == CS.Objet then return end          -- l'objet serflex a ses propres aides
    local t = CurTime()
    if t >= prochaineVisee then
        prochaineVisee = t + 0.1
        local yeux = moi:EyePos()
        local tr = util.TraceLine({ start = yeux, endpos = yeux + moi:GetAimVector() * 110, filter = moi, mask = MASK_SHOT })
        visee = (IsValid(tr.Entity) and LPPolice.EstSerflex(tr.Entity)) and tr.Entity or nil
    end
    if not IsValid(visee) or not LPPolice.EstSerflex(visee) then return end
    local touche = string.upper(input.LookupBinding("+use") or "E")
    H.Texte(touche .. " : détacher (" .. CS.Couper .. " s)", U.P.Petit, ScrW() / 2 + S(24), ScrH() / 2 + S(6), C.Texte, 230)
end)

---------------------------------------------------------------- modèles : serflex aux poignets, bâillon sur la bouche
local cache = {}
-- (les modèles sont précachés par le serveur, sh_serflex.lua ; s'ils manquent, on réessaie toutes les 5 s)
local reessai = {}
local function modele(chemin)
    local e = cache[chemin]
    if IsValid(e) then return e end
    if (reessai[chemin] or 0) > RealTime() then return end
    if not util.IsValidModel(chemin) then reessai[chemin] = RealTime() + 5 return end
    e = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
    if not IsValid(e) then return end
    e:SetNoDraw(true)
    cache[chemin] = e
    return e
end

local function dessiner(e, pos, ang, echelle)
    e:SetModelScale(echelle or 1, 0)
    e:SetPos(pos)
    e:SetAngles(ang)
    e:SetupBones()
    e:DrawModel()
end

local DISTANCE = 1500 * 1500
hook.Add("PostPlayerDraw", "LPPolice.SerflexModeles", function(ply)
    if not ply:Alive() then return end
    local serflex, baillon = ply:GetNW2Bool("LP_Serflex", false), ply:GetNW2Bool("LP_Baillon", false)
    if not serflex and not baillon then return end
    if EyePos():DistToSqr(ply:GetPos()) > DISTANCE then return end
    -- serflex entre les poignets (même repère que les menottes : milieu des deux mains)
    if serflex and LPPolice.ReperePoignets then
        local r = CS.Poignets
        local e = modele(CS.Modele)
        if e then
            local pos, ang = LPPolice.ReperePoignets(ply, { ancre = 1, pos = { r.Pos.x, r.Pos.y, r.Pos.z }, ang = { r.Ang.p, r.Ang.y, r.Ang.r } })
            if pos then dessiner(e, pos, ang, r.Echelle) end
        end
    end
    -- bâillon : posé sur la bouche. Repère = attache « mouth » du modèle de personnage (à défaut « eyes »,
    -- un peu plus bas) : elle suit la tête et regarde devant le visage. Le devant de la bande (tampon)
    -- arrive sur la bouche, le centre de la bande au milieu de la tête.
    if baillon then
        local e = modele(CS.ModeleBaillon)
        local r = CS.Baillon
        local pos, ang
        local id = ply:LookupAttachment("mouth")
        local att = id and id > 0 and ply:GetAttachment(id)
        if att then
            pos, ang = att.Pos, att.Ang
        else
            id = ply:LookupAttachment("eyes")
            att = id and id > 0 and ply:GetAttachment(id)
            if att then pos, ang = att.Pos - att.Ang:Up() * 2.6, att.Ang end
        end
        if e and pos then
            local ech = r.Echelle or 1
            -- centre de la bande = bouche - (demi-longueur de la bande × échelle) vers l'arrière, + réglage
            local centre = pos - ang:Forward() * ((CS.BaillonDemiLongueur or 4.05) * ech - 0.25)
            local p, a = LocalToWorld(r.Pos, r.Ang, centre, ang)
            dessiner(e, p, a, ech)
        end
    end
end)
hook.Add("ShutDown", "LPPolice.SerflexModeles", function() for _, e in pairs(cache) do if IsValid(e) then e:Remove() end end end)

-- essai des placements en jeu (ne change que ton affichage) ; recopier la ligne affichée dans sh_config.lua
-- lp_police_modele_reglage <serflex_main|serflex_vue|serflex_poignets|baillon|herse_main|herse_vue|belier_main|belier_vue> x y z pitch yaw roll [échelle]
local CLES = { serflex_main = { "Serflex", "EnMain" }, serflex_vue = { "Serflex", "Vue" }, serflex_poignets = { "Serflex", "Poignets" },
               baillon = { "Serflex", "Baillon" }, herse_main = { "Herse", "EnMain" }, herse_vue = { "Herse", "Vue" },
               belier_main = { "Belier", "EnMain" }, belier_vue = { "Belier", "Vue" } }
concommand.Add("lp_police_modele_reglage", function(_, _, args)
    local cle = CLES[args[1] or ""]
    if not cle then return print("Usage : lp_police_modele_reglage <serflex_main|serflex_vue|serflex_poignets|baillon|herse_main|herse_vue|belier_main|belier_vue> x y z pitch yaw roll [échelle]") end
    local r = LPPolice.Config[cle[1]][cle[2]]
    local n = {}
    for i = 2, 8 do n[i - 1] = tonumber(args[i]) end
    if n[1] and n[2] and n[3] and n[4] and n[5] and n[6] then
        r.Pos = Vector(n[1], n[2], n[3])
        r.Ang = Angle(n[4], n[5], n[6])
        r.Echelle = math.Clamp(n[7] or r.Echelle or 1, 0.1, 3)
    end
    print(string.format("%s = { Pos = Vector(%g, %g, %g), Ang = Angle(%g, %g, %g), Echelle = %g },",
        cle[2], r.Pos.x, r.Pos.y, r.Pos.z, r.Ang.p, r.Ang.y, r.Ang.r, r.Echelle or 1))
end)

