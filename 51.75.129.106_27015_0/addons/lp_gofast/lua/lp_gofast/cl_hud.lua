-- oink.industries
-- lua source: addons/lp_gofast/lua/lp_gofast/cl_hud.lua
--[[-------------------------------------------------------------------------
    lp_gofast : affichage (client) — v3
    - équipe : encadré (étape, blocs chargés, chrono, alertes), compte à rebours « immobile » en rouge,
      repères de la palette, des blocs au sol et du véhicule, touche « poser le bloc » (X : lp_gofast_touche)
    - tout le monde : un bloc porté est dessiné dans les mains du porteur (1re et 3e personne)
    - staff : lp_gofast_points affiche les points posés (60 s)
---------------------------------------------------------------------------]]
local G = LPGoFast
local H = LPHud
if not H then return end
local S = H.S
local C, P, L = G.C, G.P, G.L
local cfg = G.Config

local E = { p = G.AUCUNE }       -- état reçu du serveur
G.EtatClient = E

net.Receive("LPGoFast.Etat", function()
    local n = net.ReadUInt(16)
    local s = util.Decompress(net.ReadData(n) or "")
    local d = s and util.JSONToTable(s) or { p = G.AUCUNE }
    for k in pairs(E) do E[k] = nil end
    for k, v in pairs(d) do E[k] = v end
    if E.ch then E.chV = Vector(E.ch[1], E.ch[2], E.ch[3]) end
    if E.lv then E.lvV = Vector(E.lv[1], E.lv[2], E.lv[3]) end   -- 3.1.0 : l'acheteur
    if E.vp then E.vpV = Vector(E.vp[1], E.vp[2], E.vp[3]) end
    E.solV = {}
    for _, p in ipairs(E.sol or {}) do E.solV[#E.solV + 1] = Vector(p[1], p[2], p[3]) end
    E.recu = CurTime()
end)

---------------------------------------------------------------- poser le bloc (touche)
local touche = CreateClientConVar("lp_gofast_touche", tostring(KEY_X), true, false, "Touche pour poser le bloc du go-fast (code KEY_*)")
hook.Add("PlayerButtonDown", "LPGoFast.Lacher", function(ply, bouton)
    if not IsFirstTimePredicted() or ply ~= LocalPlayer() then return end
    if bouton ~= touche:GetInt() or not G.PorteBloc(ply) then return end
    if vgui.GetKeyboardFocus() or gui.IsGameUIVisible() then return end
    net.Start("LPGoFast.Lacher")
    net.SendToServer()
end)

---------------------------------------------------------------- le bloc dans les mains (visible par tous)
local blocModele
local function modeleBloc()
    if IsValid(blocModele) then return blocModele end
    blocModele = ClientsideModel(G.Modele(cfg.ModeleBloc, cfg.ModeleBlocSecours), RENDERGROUP_OPAQUE)
    if IsValid(blocModele) then blocModele:SetNoDraw(true) blocModele:DrawShadow(false) end
    return blocModele
end
local function dessinerBloc(pos, ang)
    local m = modeleBloc()
    if not IsValid(m) then return end
    -- centré sur le point donné
    local c = (m:OBBMins() + m:OBBMaxs()) * 0.5
    m:SetPos(pos - ang:Forward() * c.x - ang:Right() * -c.y - ang:Up() * c.z)
    m:SetAngles(ang)
    m:SetupBones()
    m:DrawModel()
end

-- 3e personne : entre les deux mains, devant la poitrine
hook.Add("PostPlayerDraw", "LPGoFast.Bloc", function(ply)
    if not G.PorteBloc(ply) or not ply:Alive() or ply:InVehicle() then return end
    if EyePos():DistToSqr(ply:GetPos()) > 2500 ^ 2 then return end
    local md, mg = ply:LookupBone("ValveBiped.Bip01_R_Hand"), ply:LookupBone("ValveBiped.Bip01_L_Hand")
    local a = Angle(0, ply:EyeAngles().y, 0)
    local pos
    if md and mg then
        local pd, pg = ply:GetBonePosition(md), ply:GetBonePosition(mg)
        if pd and pg then pos = (pd + pg) * 0.5 end
    end
    pos = pos or (ply:GetPos() + a:Forward() * 14 + Vector(0, 0, 40))
    -- pas plus loin que 20 u du torse (selon l'arme tenue, les mains peuvent être écartées)
    local torse = ply:GetPos() + Vector(0, 0, 42) + a:Forward() * 12
    if pos:DistToSqr(torse) > 20 ^ 2 then pos = torse end
    dessinerBloc(pos, a)
end)

-- 1re personne : devant soi, en bas de l'écran
hook.Add("PostDrawTranslucentRenderables", "LPGoFast.Bloc", function(_, ciel)
    if ciel then return end
    local moi = LocalPlayer()
    if not IsValid(moi) or not G.PorteBloc(moi) or moi:InVehicle() or moi:ShouldDrawLocalPlayer() then return end
    local a = EyeAngles()
    local plat = Angle(0, a.y, 0)
    dessinerBloc(EyePos() + a:Forward() * 20 - a:Up() * 11 + a:Right() * 3, plat)
end)

---------------------------------------------------------------- repère à l'écran (bord d'écran si hors champ)
local function repere(pos, texte, couleur)
    local ep = EyePos()
    local d = ep:Distance(pos)
    local sc = pos:ToScreen()
    local w, h = ScrW(), ScrH()
    local marge = S(40)
    local x, y = sc.x, sc.y
    local dedans = sc.visible and x > marge and x < w - marge and y > marge and y < h - marge
    if not dedans then
        local dir = (pos - ep)
        local a = EyeAngles()
        local fx, fy = dir:Dot(a:Right()), -dir:Dot(a:Up())
        local l = math.sqrt(fx * fx + fy * fy)
        if l < 0.01 then fx, fy, l = 0, 1, 1 end
        fx, fy = fx / l, fy / l
        local k = math.min((w / 2 - marge) / math.max(math.abs(fx), 0.001), (h / 2 - marge) / math.max(math.abs(fy), 0.001))
        x, y = w / 2 + fx * k, h / 2 + fy * k
    end
    H.Rond(x, y, S(15), C.Marine, 230)
    H.Rond(x, y, S(12), couleur, 255)
    H.Icone("pin", x, y, S(13), C.Marine, 255)
    local m = d * 0.019
    local lib = texte .. " · " .. (m >= 1000 and string.format("%.1f km", m / 1000) or string.format("%d m", m))
    H.Texte(lib, P.Petit, x, y + S(18), C.Ivoire, 255, 1)
end

---------------------------------------------------------------- encadré de l'équipe
local fondu = 0
local function ligne(x, y, w, icone, texte, couleur)
    H.Icone(icone, x + S(9), y + L.Petit / 2, S(12), couleur, 255)
    H.Texte(H.Couper(texte, P.Petit, w - S(24)), P.Petit, x + S(22), y, couleur, 255)
end

hook.Add("HUDPaint", "LPGoFast", function()
    local moi = LocalPlayer()
    if not IsValid(moi) then return end
    fondu = H.Lisser(fondu, E.p ~= G.AUCUNE and 1 or 0, 8)
    if fondu < 0.02 then return end
    local a = 255 * fondu
    local t = CurTime()
    local w = S(330)
    local x, y = ScrW() - w - S(24), ScrH() * 0.30
    local veh = (E.ve or 0) > 0 and Entity(E.ve) or nil
    local dedans = IsValid(veh) and IsValid(moi:GetVehicle()) and moi:GetVehicle():GetParent() == veh
    local jePorte = G.PorteBloc(moi)
    local etape, sous
    if E.p == G.RECUPERATION then
        etape = "Chargement"
        if jePorte then sous = (E.nb or 0) > 0 and "Mets ce bloc dans la voiture déjà chargée (E sur la voiture)." or "Mets ce bloc dans une voiture (E sur la voiture) : toute la marchandise ira dedans."
        elseif (E.rs or 0) > 0 then sous = "E sur la palette pour prendre un bloc. Le chrono démarre quand la voiture chargée s'en va."
        else sous = "Tout est pris : la voiture chargée doit partir." end
    elseif E.p == G.DETENTION then
        etape = "Roule"
        sous = dedans and ("La marchandise est avec toi. Ne t'arrête jamais plus de " .. (E.imax or 30) .. " s.")
            or "La voiture chargée doit rouler sans arrêt. Couvre-la."
    elseif E.p == G.LIVRAISON then
        -- 3.1.0 : livraison à l'acheteur
        etape = "Livraison"
        local vp = IsValid(veh) and veh:GetPos() or E.vpV
        local pres = vp and E.lvV and vp:DistToSqr(E.lvV) <= (E.lrr or 600) ^ 2
        if jePorte then sous = "Remets ce bloc à l'acheteur (E sur lui)."
        elseif (E.nb or 0) > 0 and pres then sous = "Sors les blocs du coffre (E sur la voiture, arrêtée) et remets-les à l'acheteur."
        elseif (E.nb or 0) > 0 then sous = "Amène la voiture jusqu'à l'acheteur. Plus de limite d'arrêt."
        else sous = "Remets les derniers blocs à l'acheteur." end
    else
        etape, sous = "", ""
    end
    local lignesSous = H.Lignes(sous, P.Petit, w - S(32), 3)
    local alertes = {}
    local immobile = 0
    if E.p == G.LIVRAISON then
        alertes[#alertes + 1] = { "check", "Remis à l'acheteur : " .. (E.lr or 0) .. " bloc" .. ((E.lr or 0) > 1 and "s" or ""), C.Vert }
        if E.tr and E.tr > 0 then alertes[#alertes + 1] = { "target", "Traceur : la police te localise toutes les " .. E.tr .. " s", C.Doux } end
    end
    if E.p == G.DETENTION then
        immobile = math.max(0, t - (E.mv or t))
        if E.tr and E.tr > 0 then alertes[#alertes + 1] = { "target", "Traceur : la police te localise toutes les " .. E.tr .. " s", C.Doux } end
        if E.r == 1 then alertes[#alertes + 1] = { "siren", "Police prévenue (appel anonyme)", C.Or } end
        if E.k == 1 then alertes[#alertes + 1] = { "camera", "Flashé par une caméra", C.Or } end
        if E.s == 1 then alertes[#alertes + 1] = { "eye", "Repéré : la police te suit", C.Rouge } end
    end
    if jePorte then
        alertes[#alertes + 1] = { "bag", "Poser le bloc : " .. string.upper(input.GetKeyName(touche:GetInt()) or "X"), C.Doux }
    end
    local alerteImmo = E.p == G.DETENTION and E.ia == 1     -- décidé par le serveur (il voit le vrai mouvement)
    local h = S(18) + L.Gras + S(4) + L.Chiffre + S(10) + #lignesSous * (L.Petit + S(2)) + S(10) + #alertes * (L.Petit + S(6))
        + (alerteImmo and (L.Gras + S(14)) or 0) + S(12)
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("gofast", x, y, w, h, 1, 0) end
    H.BoiteBord(x, y, w, h, S(14), C.Marine, alerteImmo and C.Rouge or C.Bord, 235 * fondu)
    H.Texte("GO-FAST · " .. string.upper(etape), P.Gras, x + S(16), y + S(14), C.Or, a)
    -- blocs chargés / total, et gain correspondant
    local tot = E.tot or cfg.Blocs
    -- 3.1.0 : pendant la livraison, le gain compte les blocs remis + ceux qui restent à remettre
    local nbGain = E.p == G.LIVRAISON and ((E.lr or 0) + (E.nb or 0)) or (E.nb or 0)
    local gainEq = math.floor(LPGoFast.GainPour(E.eq or 1) * nbGain / tot)   -- 3.0.3 : selon la taille de l'équipe
    local txtBlocs = nbGain .. "/" .. tot .. " blocs · " .. (H.Argent and H.Argent(gainEq) or (gainEq .. " €"))
    H.Texte(txtBlocs, P.Petit, x + w - S(16), y + S(16), C.Doux, a, 2)
    local reste = math.max(0, (E.f or t) - t)
    local yy = y + S(14) + L.Gras + S(4)
    H.Texte(string.format("%d:%02d", math.floor(reste / 60), math.floor(reste % 60)), P.Chiffre, x + S(16), yy, reste < 60 and E.p == G.RECUPERATION and C.Rouge or C.Ivoire, a)
    if E.p == G.DETENTION and E.dur then
        -- progression des 8 minutes
        local k = math.Clamp(1 - reste / E.dur, 0, 1)
        local bx, bw = x + S(110), w - S(126)
        H.Boite(bx, yy + L.Chiffre / 2 - S(3), bw, S(6), S(3), C.Carte, a)
        H.Boite(bx, yy + L.Chiffre / 2 - S(3), math.max(S(6), bw * k), S(6), S(3), C.Vert, a)
    end
    yy = yy + L.Chiffre + S(8)
    for _, l in ipairs(lignesSous) do H.Texte(l, P.Petit, x + S(16), yy, C.Doux, a) yy = yy + L.Petit + S(2) end
    yy = yy + S(8)
    for _, al in ipairs(alertes) do ligne(x + S(12), yy, w - S(24), al[1], al[2], al[3]) yy = yy + L.Petit + S(6) end
    if alerteImmo then
        local r = math.max(0, (E.imax or 30) - immobile)
        local clign = (math.floor(t * 4) % 2 == 0) and 255 or 170
        H.Texte(string.format("IMMOBILE · BOUGE ! %d s", math.ceil(r)), P.Gras, x + S(16), yy + S(4), C.Rouge, clign * fondu)
    end
    if disposition then disposition.Fin() end

    -- repères
    if E.p == G.RECUPERATION then
        if E.chV and (E.rs or 0) > 0 then repere(E.chV + Vector(0, 0, 40), "Marchandise (" .. E.rs .. ")", C.Or) end
        for _, p in ipairs(E.solV or {}) do repere(p + Vector(0, 0, 15), "Bloc au sol", C.Rouge) end
    end
    if E.p == G.LIVRAISON and E.lvV then repere(E.lvV + Vector(0, 0, 80), "Acheteur", C.Or) end   -- 3.1.0
    if not dedans and (E.nb or 0) > 0 then
        local vp = IsValid(veh) and veh:GetPos() or E.vpV
        if vp then repere(vp + Vector(0, 0, 70), "Voiture chargée", C.Vert) end
    end
end)

---------------------------------------------------------------- staff : voir les points posés
local points, pointsFin = {}, 0
local COUL = { contact = { 198, 163, 94 }, chargement = { 92, 184, 120 }, livraison = { 91, 141, 239 }, camera = { 217, 71, 77 } }
net.Receive("LPGoFast.Points", function()
    points = net.ReadTable() or {}
    pointsFin = CurTime() + 60
end)
hook.Add("HUDPaint", "LPGoFast.Points", function()
    if CurTime() > pointsFin then return end
    for _, p in ipairs(points) do
        local sc = Vector(p.x, p.y, p.z + 30):ToScreen()
        if sc.visible then
            local c = COUL[p.t] or C.Ivoire
            H.Rond(sc.x, sc.y, S(6), c, 255)
            H.Texte(p.t .. (p.n ~= "" and (" · " .. p.n) or ""), P.Petit, sc.x, sc.y + S(8), c, 255, 1)
        end
    end
end)

