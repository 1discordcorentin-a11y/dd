-- oink.industries
-- lua source: addons/lp_pompiers/lua/lp_pompiers/cl_carriere.lua
--[[-------------------------------------------------------------------------
    lp_pompiers : annonces de carrière (client)
    Promotion, rétrogradation, mise à pied, réintégration, spécialité médecin : carte animée au centre
    haut de l'écran (insigne, grade, auteur), quelques secondes, avec un son (Config.Carriere.Sons).
    Aperçu : lp_pompiers_test_carriere 1-5
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPompiers.UI
local C, S = U.C, U.S
local cfg = LPPompiers.Config
local K = LPPompiers.CARRIERE

local TITRES = {
    [K.PROMOTION] = { "PROMOTION", C.Accent, "promotion" },
    [K.RETROGRADATION] = { "RÉTROGRADATION", C.Gris, "retrogradation" },
    [K.MISEAPIED] = { "MISE À PIED", { 200, 52, 60 }, "miseapied" },
    [K.REINTEGRATION] = { "RÉINTÉGRATION", C.Vert, "reintegration" },
    [K.BRANCHE] = { "AFFECTATION", C.Ambre, "branche" },
}

local annonce
local function afficher(typ, branche, n, par, jusqu)
    local d = LPPompiers.GradeDef(branche, n)
    local t = TITRES[typ] or TITRES[K.PROMOTION]
    local sous
    if typ == K.MISEAPIED then sous = "Jusqu'au " .. os.date("%d/%m à %H:%M", jusqu) .. (par ~= "" and (" · par " .. par) or "")
    elseif typ == K.REINTEGRATION then sous = "Tu peux reprendre ton service" .. (par ~= "" and (" · " .. par) or "")
    else sous = par ~= "" and ("Par " .. par) or "" end
    annonce = { t0 = RealTime(), titre = t[1], couleur = t[2], branche = branche, n = n, nom = d and d.nom or "", sous = sous }
    for i, son in ipairs(cfg.Carriere.Sons[t[3]] or {}) do
        timer.Simple((i - 1) * 0.35, function() surface.PlaySound(son) end)
    end
    U.EclatGrade = RealTime() + 0.4
end
LPPompiers.AnnonceCarriere = afficher

net.Receive("LPPompiers.Carriere", function()
    local typ, branche, n, par, jusqu = net.ReadUInt(3), net.ReadString(), net.ReadUInt(8), net.ReadString(), net.ReadUInt(32)
    afficher(typ, branche, n, par, jusqu)
end)

hook.Add("HUDPaint", "LPPompiers.Carriere", function()
    if not annonce then return end
    local t = RealTime() - annonce.t0
    local duree = cfg.Carriere.Duree
    if t > duree then annonce = nil return end
    local entree = U.Rebond(t / 0.5)
    local sortie = t > duree - 0.4 and U.Sortie((duree - t) / 0.4) or 1
    local a = 255 * math.Clamp(math.min(t / 0.25, 1) * sortie, 0, 1)
    local P, LH = U.P, U.LH
    local w, h = S(460), S(132)
    local x = (ScrW() - w) / 2
    local y = S(70) - (1 - entree) * S(30)
    H.BoiteBord(x, y, w, h, S(22), C.Fond, C.Bord, a * 0.96)
    H.Boite(x + S(22), y + S(4), w - 2 * S(22), S(4), S(2), annonce.couleur, a)
    local ins = S(84)
    local m = U.Insigne(annonce.branche, annonce.n)
    local ix, iy = x + S(24), y + (h - ins) / 2
    if m then
        H.Masque(ix, iy, ins, ins, S(16))
        U.Image(m, ix, iy, ins, ins, a)
        H.FinMasque()
    else
        H.Boite(ix, iy, ins, ins, S(16), C.Carte, a)
    end
    -- reflet qui balaie l'insigne à l'entrée
    local balaie = math.Clamp((t - 0.3) / 0.6, 0, 1)
    if balaie > 0 and balaie < 1 then H.Boite(ix + ins * balaie - S(6), iy, S(12), ins, S(6), C.Blanc, 50 * (1 - balaie) * a / 255) end
    local tx = ix + ins + S(22)
    H.Texte(annonce.titre, P.Sur, tx, y + S(28), annonce.couleur, a)
    H.Texte(H.Couper(annonce.nom, P.Titre, w - (tx - x) - S(20)), P.Titre, tx, y + S(30) + LH.Sur, C.Texte, a)
    if annonce.sous ~= "" then H.Texte(H.Couper(annonce.sous, P.Petit, w - (tx - x) - S(20)), P.Petit, tx, y + S(36) + LH.Sur + LH.Titre, C.Gris, a) end
end)

concommand.Add("lp_pompiers_test_carriere", function(_, _, args)
    local typ = math.Clamp(tonumber(args[1]) or 1, 1, 5)
    afficher(typ, "sp", 9, "Test", os.time() + 3600)
end)

