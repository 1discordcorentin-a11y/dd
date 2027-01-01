-- oink.industries
-- lua source: addons/lp_illegal/lua/lp_illegal/cl_deal.lua
--[[-------------------------------------------------------------------------
    lp_illegal : deal de rue — client (1.6.0, 05/11/2026 ; échange en 1re personne refait en 1.7.2)
    - zone du four au sol (pour le dealer seulement) ;
    - bulle au-dessus de son client : demande, prix, touches ;
    - échange : geste « donner » du dealer (et du client, côté serveur), sachet puis billets dans la main, son ;
    - téléphone en main : état du four et stock ; menus « téléphone » (stock, conditionner) et « fournisseur ».
    Rien ici ne décide : chaque bouton envoie une demande, le serveur revérifie tout.
---------------------------------------------------------------------------]]
local K = LPIllegal.Config.Deal
local DL = LPIllegal.Deal
local H = LPHud
if not H then return end
local C = H.Config.Couleurs
local S = H.S
local AMBRE = C.Faim                                   -- couleur lp_hud : table { r, g, b } (fonctions H.*)
local AMBRE_C = Color(AMBRE[1] or 224, AMBRE[2] or 162, AMBRE[3] or 74)   -- même couleur pour render / draw
local OP = { WEED = 1, METH = 2, ACHETER = 3, LOCALISER = 4 }

local P, L = {}, {}
local function polices()
    P.Titre = H.Police("DealTitre", 800, 16)
    P.Gras  = H.Police("DealGras", 700, 13)
    P.Texte = H.Police("DealTexte", 500, 12)
    P.Petit = H.Police("DealPetit", 600, 11)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPIllegal.Deal", polices)
surface.CreateFont("LPDeal.Bulle", { font = "LP Manrope SemiBold", size = 30, weight = 600, extended = true })
surface.CreateFont("LPDeal.BulleGras", { font = "LP Manrope Bold", size = 34, weight = 700, extended = true })

---------------------------------------------------------------- mes clients (liste rafraîchie 2 fois par seconde)
local mesClients = {}
timer.Create("LPIllegal.DealClients", 0.5, 0, function()
    mesClients = {}
    local moi = LocalPlayer()
    if not IsValid(moi) or not moi:GetNW2Bool("LPDeal", false) then return end
    for _, e in ipairs(ents.FindByClass("lp_deal_client")) do
        if e:GetNW2Entity("LPDealVendeur") == moi then mesClients[#mesClients + 1] = e end
    end
end)

---------------------------------------------------------------- zone au sol et bulle
local cercle, centre, rayon = {}, nil, nil
local couleurZone = Color(AMBRE_C.r, AMBRE_C.g, AMBRE_C.b, 120)
hook.Add("PostDrawTranslucentRenderables", "LPIllegal.Deal", function(profondeur, ciel)
    if profondeur or ciel then return end
    local moi = LocalPlayer()
    if not IsValid(moi) or not moi:GetNW2Bool("LPDeal", false) then return end
    -- cercle de la zone (36 segments)
    local c = moi:GetNW2Vector("LPDealPos", moi:GetPos()) + Vector(0, 0, 3)
    if not centre or centre ~= c or rayon ~= K.Rayon then
        centre, rayon = c, K.Rayon
        for i = 1, 36 do
            local a = i / 36 * math.pi * 2
            cercle[i] = c + Vector(math.cos(a) * rayon, math.sin(a) * rayon, 0)
        end
        cercle[37] = cercle[1]
    end
    for i = 1, 36 do render.DrawLine(cercle[i], cercle[i + 1], couleurZone, true) end
    -- bulle au-dessus du client qui attend
    for _, e in ipairs(mesClients) do
        if IsValid(e) and e:GetNW2Int("LPDealEtat", 0) == DL.ETAT.ATTENDRE then
            local texte = e:GetNW2String("LPDealTexte", "")
            if texte ~= "" then
                local pos = e:GetPos() + Vector(0, 0, 84)
                local ang = Angle(0, EyeAngles().y - 90, 90)
                cam.Start3D2D(pos, ang, 0.07)
                    surface.SetFont("LPDeal.Bulle")
                    local tw = surface.GetTextSize(texte)
                    local prix = "≈ " .. string.Comma(e:GetNW2Int("LPDealPrix", 0)) .. " €"
                    local touches = "E : vendre  ·  R (téléphone en main) : refuser"
                    local w = math.max(tw, 520) + 60
                    local hh = 150
                    draw.RoundedBox(24, -w / 2, -hh, w, hh, Color(11, 20, 40, 230))
                    draw.SimpleText(texte, "LPDeal.Bulle", 0, -hh + 16, color_white, TEXT_ALIGN_CENTER)
                    draw.SimpleText(prix, "LPDeal.BulleGras", 0, -hh + 58, AMBRE_C, TEXT_ALIGN_CENTER)
                    draw.SimpleText(touches, "LPDeal.Bulle", 0, -hh + 104, Color(170, 170, 170), TEXT_ALIGN_CENTER)
                cam.End3D2D()
            end
        end
    end
end)

---------------------------------------------------------------- échange vu par les autres (3e personne) : objets construits
-- 1.7.2 : plus de modèles d'addons (le sachet zgo2 / zmlab2 restait invisible) ; sachet puis billets dessinés dans la main droite
local accessoires = {}
local function main(ent)
    if not IsValid(ent) then return end
    local b = ent:LookupBone("ValveBiped.Bip01_R_Hand")
    if not b then return end
    local m = ent:GetBoneMatrix(b)
    if not m then return end
    return m:GetTranslation(), m:GetAngles()
end

local function poser(quoi, ent, duree, delai)
    if not IsValid(ent) then return end
    local debut = CurTime() + (delai or 0)
    accessoires[#accessoires + 1] = { quoi = quoi, ent = ent, debut = debut, fin = debut + duree }
end

-- 1.10.0 : on ne saute que le passage du ciel 3D (par prudence : dans le hook des objets opaques, le drapeau « ciel » est
-- vrai à chaque appel sur cette carte ; ici, le cercle du four dessiné avec le même test s'affiche bien, donc rien de prouvé).
hook.Add("PostDrawTranslucentRenderables", "LPIllegal.DealAccessoires", function(profondeur, ciel, ciel3d)
    if profondeur or ciel3d or #accessoires == 0 or not DL.DessinerObjet then return end
    local moi = LocalPlayer()
    for i = #accessoires, 1, -1 do
        local a = accessoires[i]
        if CurTime() > a.fin or not IsValid(a.ent) then
            table.remove(accessoires, i)
        elseif CurTime() >= (a.debut or 0) and (a.ent ~= moi or moi:ShouldDrawLocalPlayer()) then      -- en 1re personne, c'est la main de la vue qui le montre
            local p, ang = main(a.ent)
            if p then
                DL.DessinerObjet(a.quoi, p + ang:Forward() * 3.2 + ang:Right() * 1.2, ang, 0.85, 1)
            end
        end
    end
end)

---------------------------------------------------------------- 1re personne (1.7.3) : geste calculé + sachet / billets
-- Leçon de la vidéo 1.7.2 : AVANCER le bras (translation) fait apparaître le bout de la manche (le modèle de bras est coupé à
-- l'épaule) → le geste est fait de ROTATIONS autour de l'œil (lacet / tangage), avec de très petites translations.
-- Progression de l'échange (0 → 1) pendant l'échange réel (NW2 « LPDealFin ») ou l'aperçu (lp_deal_vue_test), sinon nil.
function DL.Progression()
    local moi = LocalPlayer()
    if not IsValid(moi) then return end
    local fin = math.max(moi:GetNW2Float("LPDealFin", 0), DL.ApercuFin or 0)
    if fin <= CurTime() then return end
    return math.Clamp(1 - (fin - CurTime()) / K.Echange, 0, 1)
end

-- interpolation très douce (vitesse et accélération nulles à chaque clé) : pas d'à-coup entre deux poses
local function lisse(x) return x * x * x * (x * (x * 6 - 15) + 10) end

-- clés : { moment, avant, droite, haut, tangage, lacet, roulis }
local function brut(f)
    local cles = K.Vue.Cles
    for i = 1, #cles - 1 do
        local a, b = cles[i], cles[i + 1]
        if f <= b[1] then
            local t = (b[1] > a[1]) and lisse(math.Clamp((f - a[1]) / (b[1] - a[1]), 0, 1)) or 1
            return Lerp(t, a[2], b[2]), Lerp(t, a[3], b[3]), Lerp(t, a[4], b[4]), Lerp(t, a[5], b[5]), Lerp(t, a[6], b[6]), Lerp(t, a[7], b[7])
        end
    end
    local d = cles[#cles]
    return d[2], d[3], d[4], d[5], d[6], d[7]
end
-- + respiration discrète (la main n'est jamais figée) ; renvoie avant, droite, haut, tangage, lacet, roulis
function DL.Mouvement(f)
    local av, dr, ha, ta, la, ro = brut(f)
    local s = math.sin(CurTime() * 1.7)
    return av, dr, ha + s * 0.06, ta + s * 0.3, la + math.sin(CurTime() * 1.1) * 0.2, ro
end

-- même rotation pour le bras (arme) et pour l'objet : ils bougent ensemble
function DL.TournerVue(ang, ta, la, ro)
    ang:RotateAroundAxis(ang:Up(), la)          -- + : vers la gauche (le client est au centre)
    ang:RotateAroundAxis(ang:Right(), ta)       -- + : vers le haut
    ang:RotateAroundAxis(ang:Forward(), ro)
    return ang
end

local debug = CreateClientConVar("lp_deal_vue_debug", "0", false, false, "Deal de rue : diagnostic de l'objet tenu en 1re personne")
local diag = { appels = 0 }

-- point d'accroche : entre le pouce et l'index (pince) ; sinon la main ; sinon les mains du joueur ; sinon un point fixe
local OS_POUCE, OS_INDEX, OS_MAIN = "ValveBiped.Bip01_R_Finger02", "ValveBiped.Bip01_R_Finger11", "ValveBiped.Bip01_R_Hand"
local function position(ent, nom)
    local b = ent:LookupBone(nom)
    local m = b and ent:GetBoneMatrix(b)
    return m and m:GetTranslation()
end
local function ancre(vm, f)
    for _, ent in ipairs({ vm, LocalPlayer():GetHands() }) do
        if IsValid(ent) then
            local p, i = position(ent, OS_POUCE), position(ent, OS_INDEX)
            if p and i then return (p + i) * 0.5, "pince pouce / index" end
            local m = position(ent, OS_MAIN)
            if m then return m, "main (doigts introuvables)" end
        end
    end
    local va = EyeAngles()
    return EyePos() + va:Forward() * 16 + va:Right() * 6 + va:Up() * -6, "point fixe (os introuvables)"
end

-- e : effets du moment { glisse (vers le client), echelle, tangage, lacet, roulis }
local function dessinerObjet(vm, quoi, r, f, e)
    diag.appels = diag.appels + 1
    local base, source = ancre(vm, f)
    diag.os, diag.modele = source, quoi
    local _, _, _, ta, la, ro = DL.Mouvement(f)
    local ang = DL.TournerVue(EyeAngles(), ta, la, ro)          -- l'objet suit l'orientation du bras
    local pos = base + ang:Forward() * (r.pos[1] + (e.glisse or 0)) + ang:Right() * r.pos[2] + ang:Up() * r.pos[3]
    ang:RotateAroundAxis(ang:Right(), r.ang[1] + (e.tangage or 0))
    ang:RotateAroundAxis(ang:Up(), r.ang[2] + (e.lacet or 0))
    ang:RotateAroundAxis(ang:Forward(), r.ang[3] + (e.roulis or 0))
    if debug:GetBool() then
        render.SetColorMaterial()
        render.DrawSphere(base, 0.3, 8, 8, Color(255, 40, 40))
    end
    local lc = render.GetLightColor(EyePos())             -- lumière du lieu : le sachet ne « brille » pas la nuit
    local lumiere = 0.5 + math.min(1, (lc.x + lc.y + lc.z) / 3 * 2.2) * 0.6
    if DL.DessinerObjet then DL.DessinerObjet(quoi, pos, ang, (r.taille or 1) * (e.echelle or 1), lumiere) end
end

-- 1.10.0 — caméra pendant l'échange : le regard descend un peu vers la main et la vue se resserre au moment où le pochon
-- change de main, puis tout revient. Le hook n'existe que pendant l'échange. Config.Deal.Vue.Camera (0 = désactivé).
function DL.CameraEchange()
    local cam_ = K.Vue.Camera
    if not cam_ or ((cam_.tangage or 0) == 0 and (cam_.fov or 0) == 0) then return end
    hook.Add("CalcView", "LPIllegal.DealCamera", function(ply, origine, angles, fov)
        local f = DL.Progression()
        if not f then hook.Remove("CalcView", "LPIllegal.DealCamera") return end
        if ply:ShouldDrawLocalPlayer() then return end
        -- cloche : monte de 0,12 à 0,45, tient jusqu'à 0,70, redescend jusqu'à 0,92
        local k = lisse(math.Clamp((f - 0.12) / 0.33, 0, 1)) * (1 - lisse(math.Clamp((f - 0.70) / 0.22, 0, 1)))
        local a = Angle(angles.p + (cam_.tangage or 0) * k, angles.y, angles.r)
        return { origin = origine, angles = a, fov = fov - (cam_.fov or 0) * k }
    end)
end

-- balancement : l'objet « traîne » derrière la main quand elle tourne (vitesse entre deux instants), limité à quelques degrés
local function balancement(f)
    local _, _, _, t1, l1 = brut(math.max(0, f - 0.02))
    local _, _, _, t2, l2 = brut(math.min(1, f + 0.02))
    return math.Clamp((t1 - t2) * 0.5, -7, 7), math.Clamp((l1 - l2) * 0.4, -6, 6)
end

-- sons discrets de l'échange (une fois chacun, joués localement)
local sonsJoues = {}
local function son(cle, chemin, f, moment)
    if f < moment or sonsJoues[cle] then return end
    sonsJoues[cle] = true
    LocalPlayer():EmitSound(chemin, 45, math.random(105, 120), 0.45)
end

DL.ApercuMeth = false
local tPrec = 0
hook.Add("PostDrawViewModel", "LPIllegal.DealMain", function(vm, ply, wep)
    if not IsValid(wep) or wep:GetClass() ~= "lp_deal_telephone" then return end
    render.SetBlend(1)                                    -- la grenade cachée : on rétablit pour la suite (mains, objet)
    local f = DL.Progression()
    if not f then sonsJoues = {} return end
    if f < tPrec then sonsJoues = {} end                  -- nouvel échange
    tPrec = f
    local V = K.Vue
    local tg, ro = balancement(f)
    if f < V.lache then
        local apercu = (DL.ApercuFin or 0) > CurTime()
        local meth = apercu and DL.ApercuMeth or DL.EchangeMeth
        local pochon
        if apercu then pochon = DL.ApercuPochon else pochon = DL.EchangePochon end
        -- le client le prend : il quitte la pince en glissant vers lui (≈ 0,15 s)
        local pris = lisse(math.Clamp((f - (V.lache - 0.05)) / 0.05, 0, 1))
        -- 1.9.0 : pochon fait à la main → son vrai modèle 3D (lp_dealer) ; sinon l'ancien sachet construit par le script
        dessinerObjet(vm, pochon and ("pochon:" .. pochon) or (meth and "meth" or "weed"), pochon and V.pochon or V.sachet, f,
            { glisse = pris * 5, echelle = 1 - pris * 0.5, tangage = tg, roulis = ro })
        son("sort", "npc/combine_soldier/gear" .. math.random(1, 6) .. ".wav", f, 0.02)                 -- la main sort le pochon de la poche
        son("sachet", "physics/plastic/plastic_box_impact_soft" .. math.random(1, 4) .. ".wav", f, V.lache - 0.05)
    elseif f >= V.momentBillets and f < V.rangeBillets then
        -- les billets arrivent dans la pince, puis un petit « claquement » quand le dealer les vérifie
        local arrive = lisse(math.Clamp((f - V.momentBillets) / 0.06, 0, 1))
        local verifie = (f > 0.7 and f < 0.8) and math.sin((f - 0.7) / 0.1 * math.pi) * 6 or 0
        dessinerObjet(vm, "billets", V.billets, f,
            { glisse = (1 - arrive) * 5, echelle = 0.6 + arrive * 0.4, tangage = tg + verifie, roulis = ro })
        son("billets", "physics/cardboard/cardboard_box_impact_soft" .. math.random(1, 3) .. ".wav", f, V.momentBillets + 0.03)
        son("range", "npc/combine_soldier/gear" .. math.random(1, 6) .. ".wav", f, V.rangeBillets - 0.08)   -- les billets partent dans la poche
    end
end)
hook.Add("PreDrawPlayerHands", "LPIllegal.DealMains", function(_, _, _, wep)
    if IsValid(wep) and wep:GetClass() == "lp_deal_telephone" then render.SetBlend(1) end
end)

-- diagnostic à l'écran (lp_deal_vue_debug 1)
hook.Add("HUDPaint", "LPIllegal.DealDiag", function()
    if not debug:GetBool() then return end
    local f = DL.Progression()
    local l = {
        "[Deal] progression : " .. (f and string.format("%.2f", f) or "—"),
        "[Deal] dessin appelé : " .. diag.appels .. " fois",
        "[Deal] accroche : " .. tostring(diag.os or "?"),
        "[Deal] objet : " .. tostring(diag.modele or "?"),
        "[Deal] (point rouge = accroche ; lp_deal_vue_reglage pour décaler l'objet)",
    }
    for i, t in ipairs(l) do draw.SimpleTextOutlined(t, "DermaDefaultBold", 20, ScrH() * 0.4 + i * 16, color_white, 0, 0, 1, color_black) end
end)

-- aperçu sans client : téléphone en main, « lp_deal_vue_test » ou « lp_deal_vue_test meth »
concommand.Add("lp_deal_vue_test", function(_, _, args)
    local w = LocalPlayer():GetActiveWeapon()
    if not IsValid(w) or w:GetClass() ~= "lp_deal_telephone" then return print("[Deal] sors le téléphone jetable d'abord") end
    -- lp_deal_vue_test pochon <weed|meth|cocaine|resine> : aperçu avec le vrai modèle d'un pochon (1.9.0)
    if args[1] == "pochon" then DL.ApercuPochon = args[2] or "weed" elseif args[1] ~= "encore" then DL.ApercuPochon = nil end
    if args[1] ~= "encore" then DL.ApercuMeth = args[1] == "meth" end
    DL.ApercuFin = CurTime() + K.Echange
    DL.CameraEchange()
end)

-- réglage en jeu : lp_deal_vue_reglage <sachet|billets> avant droite haut pitch yaw roll taille
concommand.Add("lp_deal_vue_reglage", function(_, _, a)
    local r = K.Vue[a[1] or ""]
    if not istable(r) or not r.pos then return print("[Deal] lp_deal_vue_reglage <sachet|pochon|billets> avant droite haut pitch yaw roll taille") end
    local n = function(i, d) return tonumber(a[i]) or d end
    r.pos = { n(2, r.pos[1]), n(3, r.pos[2]), n(4, r.pos[3]) }
    r.ang = { n(5, r.ang[1]), n(6, r.ang[2]), n(7, r.ang[3]) }
    r.taille = n(8, r.taille)
    print(string.format("[Deal] %s = { pos = { %g, %g, %g }, ang = { %g, %g, %g }, taille = %g }", a[1], r.pos[1], r.pos[2], r.pos[3], r.ang[1], r.ang[2], r.ang[3], r.taille))
    RunConsoleCommand("lp_deal_vue_test", "encore")      -- rejoue le dernier aperçu (même objet)
end)

net.Receive("LPIllegal.DealGeste", function()
    local dealer, client, meth = net.ReadEntity(), net.ReadEntity(), net.ReadBool()
    local idx = net.ReadUInt(3)
    if not IsValid(dealer) then return end
    if dealer == LocalPlayer() then
        DL.EchangeMeth = meth
        local p = idx > 0 and LPDealer and LPDealer.Config and LPDealer.Config.Produits[idx]
        DL.EchangePochon = p and p.id or nil
    end
    local duree = K.Echange
    local V = K.Vue
    dealer:AnimRestartGesture(GESTURE_SLOT_CUSTOM, ACT_GMOD_GESTURE_ITEM_GIVE, true)
    -- 1.10.0 : les objets passent vraiment d'une main à l'autre, avec le vrai modèle du pochon (lp_dealer) pour tout le monde.
    --   le client sort ses billets et les tient ; le dealer tend le pochon ; le client le prend et le garde ; les billets
    --   passent dans la main du dealer, qui les range.
    local p = idx > 0 and LPDealer and LPDealer.Config and LPDealer.Config.Produits[idx]
    local sachet = p and ("pochon:" .. p.id) or (meth and "meth" or "weed")
    poser(sachet, dealer, duree * V.lache)
    poser("billets", client, duree * (V.lache - 0.18), duree * 0.18)
    poser(sachet, client, duree * (1 - V.lache) + 1.5, duree * V.lache)             -- il repart avec (encore 1,5 s après l'échange)
    poser("billets", dealer, duree * (V.rangeBillets - V.momentBillets), duree * V.momentBillets)
    timer.Simple(duree * V.momentBillets, function()
        if IsValid(dealer) then dealer:EmitSound("physics/cardboard/cardboard_box_impact_soft" .. math.random(1, 3) .. ".wav", 55, 140) end
    end)
    if dealer == LocalPlayer() then DL.CameraEchange() end
end)

---------------------------------------------------------------- barre d'échange et téléphone en main
hook.Add("HUDPaint", "LPIllegal.DealEchange", function()
    local moi = LocalPlayer()
    if not IsValid(moi) then return end
    local fin = moi:GetNW2Float("LPDealFin", 0)
    if fin <= CurTime() then return end
    local f = 1 - (fin - CurTime()) / K.Echange
    local w, h = S(260), S(10)
    local x, y = (ScrW() - w) / 2, ScrH() * 0.62
    H.Texte("Échange…", P.Gras, ScrW() / 2, y - L.Gras - S(6), C.Texte, 255, 1)
    H.Boite(x, y, w, h, h / 2, C.Champ)
    H.Boite(x, y, math.max(h, w * f), h, h / 2, AMBRE)
end)

function DL.DessinerTelephone()
    local moi = LocalPlayer()
    local ouvert = moi:GetNW2Bool("LPDeal", false)
    local w, pad = S(300), S(14)
    local nouveau = LPDealer ~= nil and LPDealer.Config ~= nil and K.Pochons and K.Pochons.Actif
    local lignes = {
        { ouvert and "Four ouvert" or "Four fermé", ouvert and AMBRE or C.TexteGris, "Gras" },
        { "Pochons : " .. moi:GetNW2Int("LPDealPochons", 0), C.Texte, "Texte" },
        { "Ancien stock · weed " .. string.Comma(moi:GetNW2Int("LPDeal_weed", 0)) .. " g · meth " .. string.Comma(moi:GetNW2Int("LPDeal_meth", 0)) .. " g", C.TexteGris, "Petit" },
        { "Clic gauche : " .. (ouvert and "fermer" or "ouvrir ici") .. "   ·   Clic droit : stock", C.TexteGris, "Petit" },
    }
    if nouveau then table.remove(lignes, 3) end            -- 1.9.2 : plus d'ancien stock
    local h = pad * 2
    for _, l in ipairs(lignes) do h = h + L[l[3]] + S(4) end
    local x, y = ScrW() - w - S(24), ScrH() - h - S(140)
    H.BoiteBord(x, y, w, h, S(12), C.F4Fond, C.F4Bord)
    local yy = y + pad
    for _, l in ipairs(lignes) do
        H.Texte(l[1], P[l[3]], x + pad, yy, l[2])
        yy = yy + L[l[3]] + S(4)
    end
end

---------------------------------------------------------------- fenêtres
local fond
local function fermerFenetre() if IsValid(fond) then fond:Remove() end end

local function fenetre(titre, sous, hauteur)
    fermerFenetre()
    local W = math.min(S(460), ScrW() - S(40))
    fond = vgui.Create("EditablePanel")
    fond:SetSize(ScrW(), ScrH())
    fond:MakePopup()
    fond.Paint = function(_, w, h) surface.SetDrawColor(6, 7, 9, 150) surface.DrawRect(0, 0, w, h) end
    fond.OnMousePressed = fermerFenetre
    fond.OnKeyCodePressed = function(_, k) if k == KEY_ESCAPE then fermerFenetre() end end
    local cadre = vgui.Create("EditablePanel", fond)
    cadre:SetSize(W, hauteur)
    cadre:Center()
    cadre.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(16), C.F4Fond, C.F4Bord)
        H.Texte(titre, P.Titre, S(20), S(18), C.Texte)
        H.Texte(H.Couper(sous, P.Petit, w - S(40)), P.Petit, S(20), S(18) + L.Titre + S(4), C.TexteDoux)
    end
    return cadre, W
end

local function ligne(cadre, y, titre, sous, bouton, actif, fn)
    local W = cadre:GetWide()
    local p = vgui.Create("EditablePanel", cadre)
    p:SetPos(S(20), y)
    p:SetSize(W - S(40), S(58))
    p.Paint = function(_, w, h)
        H.Boite(0, 0, w, h, S(12), C.Carte)
        H.Texte(H.Couper(titre, P.Gras, w - S(170)), P.Gras, S(14), S(10), C.Texte)
        H.Texte(H.Couper(sous, P.Petit, w - S(170)), P.Petit, S(14), S(10) + L.Gras + S(3), C.TexteGris)
    end
    local b = vgui.Create("DButton", p)
    b:SetText("")
    b:SetSize(S(140), S(34))
    b:SetPos(p:GetWide() - S(152), S(12))
    b.Paint = function(self, bw, bh)
        local c = not actif and C.Champ or (self:IsHovered() and C.ActifBord or C.Actif)
        H.Boite(0, 0, bw, bh, bh / 2, c)
        H.Texte(bouton, P.Gras, bw / 2, (bh - L.Gras) / 2, actif and C.Texte or C.TexteGris, 255, 1)
    end
    b.DoClick = function() if actif then fn() end end
    return y + S(66)
end

-- 1.9.2 : avec lp_dealer (d.mode == "pochons"), le téléphone ne montre plus que les pochons : l'ancien stock en grammes et
-- « Conditionner » ont disparu (les pochons se font sur la table de conditionnement).
local function menuTelephonePochons(d)
    local hauteur = S(18) + L.Titre + S(4) + L.Petit + S(18) + 3 * S(66) + S(14)
    local cadre = fenetre("Téléphone jetable", d.ouvert and "Four ouvert" or "Four fermé · clic gauche pour l'ouvrir là où tu es", hauteur)
    local y = S(18) + L.Titre + S(4) + L.Petit + S(18)
    y = ligne(cadre, y, "Pochons à vendre", d.pochons or "Aucun pochon : achète un colis au fournisseur et prépare-le sur ta table",
        (d.ventes or 0) .. " / " .. (d.plafond or 0) .. " ventes", false, function() end)
    y = ligne(cadre, y, "Fournisseur", "Il vend les colis à préparer. Le repère reste affiché jusqu'à ton arrivée.",
        "Localiser", true, function()
            fermerFenetre()
            net.Start("LPIllegal.DealAction") net.WriteUInt(OP.LOCALISER, 3) net.SendToServer()
        end)
    ligne(cadre, y, "Risques", "Témoin à chaque vente (plus tu restes, plus ça chauffe) · clients louches · fouille de police",
        "Guide", true, function() fermerFenetre() if LPIllegal.OuvrirGuide then LPIllegal.OuvrirGuide("dealer") end end)
end

local function menuTelephone(d)
    if d.mode == "pochons" then return menuTelephonePochons(d) end
    local hauteur = S(18) + L.Titre + S(4) + L.Petit + S(18) + 4 * S(66) + S(14)
    local cadre = fenetre("Téléphone jetable", d.ouvert and "Four ouvert" or "Four fermé · clic gauche pour l'ouvrir là où tu es", hauteur)
    local y = S(18) + L.Titre + S(4) + L.Petit + S(18)
    local st, mx = d.stock or {}, d.max or {}
    y = ligne(cadre, y, "Stock de rue", (d.pochons and ("Pochons : " .. d.pochons .. "  ·  ") or "Aucun pochon  ·  ") .. string.format("ancien stock : weed %s g, meth %s g", string.Comma(st.weed or 0),
        string.Comma(st.meth or 0)), (d.ventes or 0) .. " / " .. (d.plafond or 0) .. " ventes", false, function() end)
    local bloque = (d.attente or 0) > 0
    local raison = bloque and ("Ex-producteur : encore " .. math.ceil(d.attente / 60) .. " min") or nil
    y = ligne(cadre, y, "Conditionner la weed", raison or ((d.sac.n or 0) .. " bocal(aux) dans ton sac à dos (weed) · " .. string.Comma(d.sac.g or 0) .. " g"),
        "Mettre en sachets", not bloque and (d.sac.g or 0) > 0, function()
            net.Start("LPIllegal.DealAction") net.WriteUInt(OP.WEED, 3) net.SendToServer()
        end)
    y = ligne(cadre, y, "Conditionner la meth", raison or ((d.caisses.n or 0) .. " caisse(s) à moins de 2 m · " .. string.Comma(d.caisses.g or 0) .. " g"),
        "Mettre en sachets", not bloque and (d.caisses.g or 0) > 0, function()
            net.Start("LPIllegal.DealAction") net.WriteUInt(OP.METH, 3) net.SendToServer()
        end)
    ligne(cadre, y, "Risques", "Témoin à chaque vente (plus tu restes, plus ça chauffe) · clients louches · stock perdu à la mort",
        "Guide", true, function() fermerFenetre() if LPIllegal.OuvrirGuide then LPIllegal.OuvrirGuide("dealer") end end)
end

---------------------------------------------------------------- repère du fournisseur (1.11.0)
-- Un losange ambre à l'écran, collé au bord quand le PNJ est hors du champ, avec la distance. Le hook n'existe que tant
-- que le repère est affiché ; il s'efface à l'arrivée, à la fin de la durée, ou si on quitte le métier.
function DL.PoserRepere(d)
    local pos = Vector(tonumber(d.x) or 0, tonumber(d.y) or 0, (tonumber(d.z) or 0) + 78)
    local fin = CurTime() + math.Clamp(tonumber(d.duree) or 300, 10, 1800)
    surface.PlaySound("buttons/blip1.wav")
    hook.Add("HUDPaint", "LPIllegal.DealRepere", function()
        local moi = LocalPlayer()
        local dist = IsValid(moi) and moi:GetPos():Distance(pos) or 0
        if not IsValid(moi) or CurTime() > fin or not DL.EstDealer(moi) or dist < (K.Repere.Arrivee or 200) then
            hook.Remove("HUDPaint", "LPIllegal.DealRepere")
            return
        end
        local e = pos:ToScreen()
        local marge = S(70)
        local x, y = e.x, e.y
        if not e.visible then x, y = ScrW() - x, ScrH() - marge end           -- derrière soi : renvoyé en bas, du bon côté
        x, y = math.Clamp(x, marge, ScrW() - marge), math.Clamp(y, marge, ScrH() - marge)
        local r = S(9) + math.sin(CurTime() * 4) * S(1.5)
        draw.NoTexture()
        surface.SetDrawColor(AMBRE_C.r, AMBRE_C.g, AMBRE_C.b, 235)      -- 1.11.1 : AMBRE est une liste { r, g, b } sans noms (erreur en jeu)
        surface.DrawPoly({ { x = x, y = y - r }, { x = x + r, y = y }, { x = x, y = y + r }, { x = x - r, y = y } })
        H.Texte("Fournisseur · " .. math.floor(dist / 52.5) .. " m", P.Petit, x, y + r + S(4), C.Texte, 255, 1)
    end)
end

local function menuFournisseur(d)
    local lots = d.lots or {}
    local hauteur = S(18) + L.Titre + S(4) + L.Petit + S(18) + #lots * S(66) + S(14)
    local sous = (d.attente or 0) > 0 and ("« Doucement. Reviens dans " .. d.attente .. " s. »") or "« T'as l'argent ? Je te fais un lot. »"
    local cadre = fenetre("Fournisseur", sous, hauteur)
    local y = S(18) + L.Titre + S(4) + L.Petit + S(18)
    for i, l in ipairs(lots) do
        y = ligne(cadre, y, l.titre or (l.nom .. " · " .. string.Comma(l.lot) .. " g"),
            l.plein and (l.raison or "Ton sac à dos (weed) est plein") or (l.ou or ""),
            string.Comma(l.prix) .. " €", not l.plein and (d.attente or 0) <= 0, function()
                net.Start("LPIllegal.DealAction")
                    net.WriteUInt(OP.ACHETER, 3)
                    net.WriteUInt(i, 3)
                    net.WriteEntity(Entity(d.ent or 0))
                net.SendToServer()
            end)
    end
end

net.Receive("LPIllegal.DealMenu", function()
    local quoi = net.ReadString()
    local d = net.ReadTable()
    if quoi == "telephone" then menuTelephone(d) elseif quoi == "fournisseur" then menuFournisseur(d)
    elseif quoi == "repere" then DL.PoserRepere(d) end
end)

