-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_d1a58c12bac9.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_options.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Client : options du joueur (convars) + suivi de la periode

    Chaque joueur peut couper ce qu'il veut (PC modeste, gout...) : !saison dans le chat
    ou "saisons_menu" en console. Le hook "SunsetSaisons.Etat" (actif, periode) previent les
    autres fichiers quand le decor s'allume, s'eteint ou change de saison.
    bActif = une saison est active ; bAutomne / bHiver = laquelle.
]]--

local C = SunsetSaisons.Config

SunsetSaisons.CV = {
    textures   = CreateClientConVar("saisons_textures", "1", true, false, "Végétation et sols de saison (0/1)", 0, 1),
    filtre     = CreateClientConVar("saisons_filtre", "1", true, false, "Filtre de couleur de saison (0/1)", 0, 1),
    brouillard = CreateClientConVar("saisons_brouillard", "1", true, false, "Brume de saison (0/1)", 0, 1),
    feuilles   = CreateClientConVar("saisons_qualite", "2", true, false, "Particules (feuilles, neige) : 0 aucune, 1 réduit, 2 complet", 0, 2),
    sons       = CreateClientConVar("saisons_sons", "1", true, false, "Volume de l'ambiance de saison (0 à 1)", 0, 1),
    decors     = CreateClientConVar("saisons_decors", "1", true, false, "Décorations de saison (0/1)", 0, 1),
}

-- ---------------------------------------------------------------------------
-- Suivi de la periode publiee par le serveur
-- ---------------------------------------------------------------------------
SunsetSaisons.bActif = false
SunsetSaisons.bAutomne = false
SunsetSaisons.bHiver = false
SunsetSaisons.sPeriode = ""
local sSaisonVue

local function Verifier()
    local sSaison = SunsetSaisons:Saison()
    if sSaison ~= sSaisonVue then
        sSaisonVue = sSaison
        SunsetSaisons.bActif = sSaison ~= nil
        SunsetSaisons.bAutomne = sSaison == "automne"
        SunsetSaisons.bHiver = sSaison == "hiver"
        hook.Run("SunsetSaisons.Etat", SunsetSaisons.bActif, SunsetSaisons:Periode())
    end
    -- passage automne <-> halloween, hiver <-> noel (le decor reste actif mais change)
    local sPeriode = SunsetSaisons:Periode()
    if sPeriode ~= SunsetSaisons.sPeriode then
        local sAvant = SunsetSaisons.sPeriode
        SunsetSaisons.sPeriode = sPeriode
        hook.Run("SunsetSaisons.Periode", sPeriode, sAvant)
    end
end

hook.Add("InitPostEntity", "SunsetSaisons:Etat", function()
    timer.Simple(2, Verifier)
    timer.Create("SunsetSaisons:Etat", 1, 0, Verifier)
end)

-- ---------------------------------------------------------------------------
-- Menu
-- ---------------------------------------------------------------------------
local colFond, colTitre, colTexte, colAccent = Color(24, 20, 18, 245), Color(236, 132, 40), Color(235, 228, 218), Color(236, 132, 40)

function SunsetSaisons:OuvrirMenu()
    if IsValid(self.pMenu) then self.pMenu:Remove() end
    local pFrame = vgui.Create("DFrame")
    self.pMenu = pFrame
    pFrame:SetSize(380, 330)
    pFrame:Center()
    pFrame:SetTitle("")
    pFrame:MakePopup()
    pFrame.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, colFond)
        draw.RoundedBoxEx(8, 0, 0, w, 34, Color(60, 34, 18, 255), true, true, false, false)
        draw.SimpleText("Saisons  ·  options", "DermaLarge", 14, 17, colTitre, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local pList = vgui.Create("DPanel", pFrame)
    pList:Dock(FILL)
    pList:DockMargin(8, 14, 8, 8)
    pList.Paint = nil

    local function Case(sTexte, cv)
        local p = vgui.Create("DCheckBoxLabel", pList)
        p:Dock(TOP)
        p:DockMargin(4, 4, 4, 4)
        p:SetText(sTexte)
        p:SetTextColor(colTexte)
        p:SetConVar(cv:GetName())
        p:SetValue(cv:GetBool())
    end
    Case("Arbres, herbe et sols de saison", SunsetSaisons.CV.textures)
    Case("Filtre de couleur", SunsetSaisons.CV.filtre)
    Case("Brume", SunsetSaisons.CV.brouillard)
    Case("Décorations", SunsetSaisons.CV.decors)

    local pLab = vgui.Create("DLabel", pList)
    pLab:Dock(TOP)
    pLab:DockMargin(4, 10, 4, 0)
    pLab:SetText("Feuilles et neige")
    pLab:SetTextColor(colTexte)
    local pCombo = vgui.Create("DComboBox", pList)
    pCombo:Dock(TOP)
    pCombo:DockMargin(4, 4, 4, 4)
    local tChoix = { [0] = "Aucune", [1] = "Réduit (PC modeste)", [2] = "Complet" }
    for i = 0, 2 do pCombo:AddChoice(tChoix[i], i, SunsetSaisons.CV.feuilles:GetInt() == i) end
    pCombo.OnSelect = function(_, _, _, iVal) RunConsoleCommand("saisons_qualite", tostring(iVal)) end

    local pSlider = vgui.Create("DNumSlider", pList)
    pSlider:Dock(TOP)
    pSlider:DockMargin(4, 8, 4, 4)
    pSlider:SetText("Volume de l'ambiance")
    pSlider:SetMinMax(0, 1)
    pSlider:SetDecimals(2)
    pSlider:SetConVar("saisons_sons")
    pSlider.Label:SetTextColor(colTexte)

    local pInfo = vgui.Create("DLabel", pList)
    pInfo:Dock(BOTTOM)
    pInfo:SetTall(20)
    local sPeriode = SunsetSaisons:Periode()
    pInfo:SetText(sPeriode == "" and "Aucune saison en cours." or ("Période : " .. sPeriode))
    pInfo:SetTextColor(colAccent)
end

concommand.Add("saisons_menu", function() SunsetSaisons:OuvrirMenu() end)

net.Receive("SunsetSaisons:Menu", function() SunsetSaisons:OuvrirMenu() end)
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_repas.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Client : plat du marche de Noel tenu en main (vue a la premiere personne)

    Le plat achete a un vendeur (sv_repas.lua) est dessine en 3D en bas a droite de la vue, comme
    tenu dans la main droite : il se balance a la marche et se baisse quand une arme est sortie.
    Clic gauche (mains vides, cles, poche ou poings) : une bouchee. Le plat monte vers la bouche,
    tremble, perd des miettes, et "Miam !" a la derniere bouchee. Les joueurs autour voient le geste
    de la main de celui qui mange.
]]--

local MA = SunsetSaisons.Config.Noel.Marche
local R_PLAT, R_BOUCHEE = 1, 2

surface.CreateFont("SunsetSaisons.RepasNom", { font = "Roboto", size = 20, weight = 800, extended = true })
surface.CreateFont("SunsetSaisons.RepasAide", { font = "Roboto", size = 16, weight = 600, extended = true })
surface.CreateFont("SunsetSaisons.RepasMiam", { font = "Roboto", size = 44, weight = 900, extended = true })

-- armes avec lesquelles le clic gauche sert a manger (sinon il garde son effet normal)
local MAINS = { keys = true, pocket = true, weapon_fists = true, weapon_hands = true, hands = true, weapon_empty_hands = true }

local tPlat           -- { stand, bouchees, total }
local eModele, sModele
local fBouchee = 0    -- CurTime de la derniere bouchee (animation)
local fFin = 0        -- CurTime de la fin du plat (animation "Miam !")
local tMiettes = {}
local fEnvoi = 0

local function Stand() return tPlat and MA.Stands[tPlat.stand] end

local function PeutManger()
    local p = LocalPlayer()
    if not IsValid(p) or not p:Alive() then return false end
    local w = p:GetActiveWeapon()
    return not IsValid(w) or MAINS[w:GetClass()] == true
end

local function Modele(sChemin)
    if sModele ~= sChemin or not IsValid(eModele) then
        if IsValid(eModele) then eModele:Remove() end
        eModele = ClientsideModel(sChemin, RENDERGROUP_OPAQUE)
        sModele = sChemin
        if IsValid(eModele) then
            eModele:SetNoDraw(true)
            local mn, mx = eModele:GetRenderBounds()       -- taille d'origine, avant mise a l'echelle
            eModele.Centre = (mn + mx) * 0.5
            eModele.Rayon = math.max((mx - mn):Length() * 0.5, 1)
        end
    end
    return eModele
end

net.Receive("SunsetSaisons:Repas", function()
    local iType = net.ReadUInt(2)
    if iType == R_PLAT then
        local iStand, iBouchees = net.ReadUInt(5), net.ReadUInt(4)
        if iStand == 0 or iBouchees == 0 then
            if tPlat and tPlat.bouchees > 0 and iBouchees == 0 and fBouchee > CurTime() - 1.5 then
                fFin = CurTime()            -- derniere bouchee : on garde le plat le temps du "Miam !"
                tPlat.bouchees = 0
            else
                tPlat = nil
            end
            return
        end
        if not tPlat or tPlat.stand ~= iStand or iBouchees > tPlat.bouchees then
            tPlat = { stand = iStand, bouchees = iBouchees, total = math.max(iBouchees, MA.Bouchees), t = CurTime() }
            fFin = 0
        else
            tPlat.bouchees = iBouchees
        end
    elseif iType == R_BOUCHEE then
        local p = net.ReadEntity()
        if IsValid(p) and p:IsPlayer() then
            p:AnimRestartGesture(GESTURE_SLOT_CUSTOM, ACT_GMOD_GESTURE_ITEM_GIVE, true)
        end
    end
end)

local function Croquer()
    if not tPlat or tPlat.bouchees <= 0 then return end
    if fEnvoi > CurTime() then return end
    fEnvoi = CurTime() + MA.DelaiBouchee
    fBouchee = CurTime()
    for i = 1, 9 do
        tMiettes[#tMiettes + 1] = { t = CurTime(), x = math.Rand(-0.35, 0.35), vx = math.Rand(-60, 60), vy = math.Rand(-140, -40),
            r = math.Rand(2, 4.5), c = math.random(170, 230) }
    end
    net.Start("SunsetSaisons:Repas")
    net.SendToServer()
end

hook.Add("PlayerBindPress", "SunsetSaisons:Repas", function(_, sBind, bPresse)
    if not bPresse or not tPlat or tPlat.bouchees <= 0 then return end
    if not string.find(sBind, "+attack", 1, true) or string.find(sBind, "+attack2", 1, true) then return end
    if vgui.CursorVisible() or not PeutManger() then return end
    Croquer()
    return true
end)

-- ---------------------------------------------------------------------------
-- Dessin : le plat en 3D dans la main droite
-- ---------------------------------------------------------------------------
local COUL_PLEIN = Color(255, 215, 110)
local COUL_VIDE = Color(255, 255, 255, 60)
local COUL_AIDE = Color(200, 235, 255)
local COUL_GRIS = Color(210, 210, 210)
local COUL_OMBRE = Color(0, 0, 0, 200)

local FOV = 62                              -- champ de vision propre au plat, comme un viewmodel
local TAILLE = 3.2                          -- rayon du plat a l'ecran, en unites
local POS_MAIN = Vector(24, -9, -5.5)       -- devant, a droite, en dessous des yeux
local POS_BOUCHE = Vector(17, -2, -2.5)     -- ou va le plat pendant une bouchee
local ANG_MAIN = Angle(-22, -20, 0)         -- le dessus du plat penche vers le joueur

local fBaisse = 1                           -- 0 = en main, 1 = baisse (arme sortie)

hook.Add("HUDPaint", "SunsetSaisons:Repas", function()
    local tS = Stand()
    if not tS or not tS.modele then fBaisse = 1 return end
    local now = CurTime()
    if fFin > 0 and now - fFin > 1.4 then tPlat = nil fFin = 0 return end
    local p = LocalPlayer()
    if not IsValid(p) then return end

    local bMange = PeutManger()
    fBaisse = math.Approach(fBaisse, bMange and 0 or 1, math.min(FrameTime(), 0.1) * 4)
    local bPremiere = not p:ShouldDrawLocalPlayer() and GetViewEntity() == p

    local fApparition = math.ease.OutCubic(math.Clamp((now - (tPlat.t or 0)) / 0.4, 0, 1))
    local fA = math.Clamp((now - fBouchee) / 0.55, 0, 1)
    local fBouge = (fA < 1) and math.sin(fA * math.pi) or 0
    local fTremble = fBouge * math.sin(now * 55)
    local fFinA = fFin > 0 and math.Clamp((now - fFin) / 0.6, 0, 1) or 0

    -- position dans la vue : balancement a la marche, respiration, sortie, bouchee
    local fVit = math.Clamp(p:GetVelocity():Length2D() / 200, 0, 1)
    local fPas = now * 9
    local vLocal = Vector(POS_MAIN)
    vLocal.y = vLocal.y + math.sin(fPas) * 0.35 * fVit
    vLocal.z = vLocal.z - math.abs(math.cos(fPas)) * 0.4 * fVit + math.sin(now * 1.6) * 0.12
    vLocal.z = vLocal.z - (1 - fApparition) * 10 - math.ease.InOutSine(fBaisse) * 10
    vLocal = LerpVector(fBouge, vLocal, POS_BOUCHE)
    local aLocal = Angle(ANG_MAIN.p - fBouge * 18 + fTremble * 3, ANG_MAIN.y + fTremble * 4, ANG_MAIN.r + fTremble * 2)

    local xEcran, yEcran = ScrW() * 0.73, ScrH() * 0.75
    local e = Modele(tS.modele)
    if bPremiere and fBaisse < 1 and IsValid(e) then
        local vEye, aEye = EyePos(), EyeAngles()
        local vPos, aAng = LocalToWorld(vLocal, aLocal, vEye, aEye)
        local fEchelle = TAILLE / e.Rayon * (1 - fFinA * 0.9)
        local vDecal = e.Centre * fEchelle      -- on tient le plat par son centre
        vDecal:Rotate(aAng)
        e:SetPos(vPos - vDecal)
        e:SetAngles(aAng)
        e:SetModelScale(fEchelle, 0)
        e:SetupBones()

        -- eclairage d'apres la lumiere ambiante, sans jamais etre tout noir la nuit
        local cL = render.GetLightColor(vEye)
        local fL = math.Clamp((cL.x + cL.y + cL.z) / 3 * 1.6, 0.35, 1)

        render.ClearDepth()                     -- le plat passe devant les murs, comme une arme
        cam.Start3D(vEye, aEye, FOV, 0, 0, ScrW(), ScrH(), 1, 500)
            render.SuppressEngineLighting(true)
            render.SetLightingOrigin(vPos)
            render.ResetModelLighting(fL * 0.55, fL * 0.53, fL * 0.52)
            render.SetModelLighting(BOX_TOP, fL, fL * 0.96, fL * 0.9)
            e:DrawModel()
            render.SuppressEngineLighting(false)
            local tEcran = vPos:ToScreen()
            xEcran, yEcran = tEcran.x, tEcran.y
        cam.End3D()
    end

    -- miettes
    for i = #tMiettes, 1, -1 do
        local m = tMiettes[i]
        local dt = now - m.t
        if dt > 0.8 then
            table.remove(tMiettes, i)
        elseif bPremiere then
            local px = xEcran + m.x * 160 + m.vx * dt
            local py = yEcran - 10 + m.vy * dt + 420 * dt * dt
            surface.SetDrawColor(m.c, m.c * 0.8, m.c * 0.45, 255 * (1 - dt / 0.8))
            surface.DrawRect(px, py, m.r, m.r)
        end
    end

    if fFin > 0 then
        local fM = math.ease.OutBack(math.Clamp((now - fFin) / 0.4, 0, 1))
        local col = Color(255, 220, 120, 255 * (1 - math.Clamp((now - fFin - 0.9) / 0.5, 0, 1)))
        local m = Matrix()
        m:Translate(Vector(xEcran, math.min(yEcran, ScrH() - 120), 0))
        m:Scale(Vector(fM, fM, 1))
        m:Rotate(Angle(0, math.sin(now * 8) * 6, 0))
        cam.PushModelMatrix(m)
            draw.SimpleTextOutlined("Miam !", "SunsetSaisons.RepasMiam", 0, 0, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2,
                Color(60, 20, 10, col.a))
        cam.PopModelMatrix()
        return
    end

    -- petite aide sous le plat : bouchees restantes et touche
    local xA, yA = ScrW() * 0.73, ScrH() - 44
    local n = tPlat.total or MA.Bouchees
    local fLarg = 18
    local x0 = xA - (n * fLarg + (n - 1) * 6) / 2
    for i = 1, n do
        draw.RoundedBox(5, x0 + (i - 1) * (fLarg + 6) - 1, yA - 25, fLarg + 2, 12, COUL_OMBRE)
        draw.RoundedBox(5, x0 + (i - 1) * (fLarg + 6), yA - 24, fLarg, 10, i <= tPlat.bouchees and COUL_PLEIN or COUL_VIDE)
    end
    if bMange then
        draw.SimpleTextOutlined("Clic gauche : manger", "SunsetSaisons.RepasAide", xA, yA, COUL_AIDE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COUL_OMBRE)
    else
        draw.SimpleTextOutlined("Range ton arme pour manger", "SunsetSaisons.RepasAide", xA, yA, COUL_GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COUL_OMBRE)
    end
end)
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_sapin.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Client : decoration du grand sapin de la carte (periode noel)

    Le sapin est un prop statique de la carte (Carte().sapin : centre, profil du feuillage mesure
    dans la BSP, hauteur de l'etoile). Rien n'est cree cote serveur, tout est dessine ici :
      - trois guirlandes lumineuses en spirale qui retombent un peu entre deux branches
        (blanc chaud, multicolore, doree), deux blocs (IMesh) qui scintillent en alternance ;
      - une soixantaine de boules brillantes (rouge, or, bleu, argent), plus petites vers la cime ;
      - une grande etoile doree en relief qui tourne a la cime, avec halo, rayons et lumiere.
    Rien au-dela de DISTANCE, et tout est retire hors periode ou avec saisons_decors 0.
]]--

local DISTANCE = 5000           -- guirlandes et boules
local DISTANCE_ETOILE = 9000    -- l'etoile se voit de loin

local MAT_CABLE = Material("sunseteasy_saisons/neige/cable")
local MAT_GLOW = Material("sprites/light_glow02_add")
local function MateriauHalo(sNom)
    return CreateMaterial(sNom, "UnlitGeneric", {
        ["$basetexture"] = "sunseteasy_saisons/neige/halo",
        ["$additive"] = "1",
        ["$vertexcolor"] = "1",
        ["$vertexalpha"] = "1",
        ["$nocull"] = "1",
    })
end
local tHalos = { MateriauHalo("sunseteasy_saisons_sapin_a"), MateriauHalo("sunseteasy_saisons_sapin_b") }
local MAT_ETOILE = CreateMaterial("sunseteasy_saisons_etoile", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white",
    ["$vertexcolor"] = "1",
    ["$nocull"] = "1",
})

local MODELE_BOULE = "models/hunter/misc/sphere025x025.mdl"
local COULEURS_BOULES = {
    { 0.80, 0.06, 0.08 },   -- rouge
    { 0.92, 0.66, 0.14 },   -- or
    { 0.14, 0.30, 0.85 },   -- bleu
    { 0.80, 0.80, 0.86 },   -- argent
}
local GUIRLANDES = {
    { phase = 0, couleurs = { { 255, 214, 140 } } },                                              -- blanc chaud
    { phase = 2.094, couleurs = { { 255, 40, 40 }, { 40, 255, 70 }, { 60, 110, 255 }, { 255, 190, 40 } } },  -- multicolore
    { phase = 4.189, couleurs = { { 255, 180, 50 }, { 255, 150, 30 } } },                          -- doree
}

local tSapin                -- Carte().sapin
local mCable, tMeshes       -- guirlandes
local tBoules               -- { pos, echelle, couleur }
local mEtoile
local eBoule
local bActif = false

-- ---------------------------------------------------------------------------
-- Construction
-- ---------------------------------------------------------------------------
-- rayon du feuillage a la hauteur z (profil = { z1, r1, z2, r2, ... }, interpolation lineaire)
local function Rayon(z)
    local p = tSapin.profil
    if z <= p[1] then return p[2] end
    for i = 3, #p - 1, 2 do
        if z <= p[i] then
            local f = (z - p[i - 2]) / (p[i] - p[i - 2])
            return Lerp(f, p[i - 1], p[i + 1])
        end
    end
    return p[#p]
end

local function Quad(v1, v2, v3, v4, r, g, b)
    mesh.Position(v1) mesh.TexCoord(0, 0, 0) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
    mesh.Position(v2) mesh.TexCoord(0, 1, 0) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
    mesh.Position(v3) mesh.TexCoord(0, 1, 1) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
    mesh.Position(v4) mesh.TexCoord(0, 0, 1) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
end

-- points d'une guirlande : spirale collee au feuillage, qui retombe entre deux accroches
local Z_BAS, Z_HAUT, TOURS = 165, 860, 5.5
local PAS_CABLE, PAS_AMPOULE, ACCROCHE, FLECHE = 10, 26, 64, 7

local function Spirale(fPhase)
    local vC = tSapin.centre
    local function Point(t)
        local z = Z_BAS + t * (Z_HAUT - Z_BAS)
        local a = fPhase + t * TOURS * 2 * math.pi
        local r = Rayon(z) * 0.97
        return vC.x + math.cos(a) * r, vC.y + math.sin(a) * r, vC.z + z
    end
    local tCable, tAmpoules = {}, {}
    local ax, ay, az = Point(0)
    local fLong, fCable, fAmpoule = 0, 0, PAS_AMPOULE * 0.5
    local function Ajouter(v, fL)
        local fAcc = (fL % ACCROCHE) / ACCROCHE
        return v - Vector(0, 0, FLECHE * math.sin(fAcc * math.pi))
    end
    tCable[1] = Ajouter(Vector(ax, ay, az), 0)
    local n = 6000
    -- SUNSET PERF 22/12/2026 : calcul en nombres, un Vector seulement pour les points gardes (avant : 18 000 d'un coup)
    for i = 1, n do
        local x, y, z = Point(i / n)
        local dx, dy, dz = x - ax, y - ay, z - az
        fLong = fLong + math.sqrt(dx * dx + dy * dy + dz * dz)
        ax, ay, az = x, y, z
        if fLong - fCable >= PAS_CABLE or i == n then
            fCable = fLong
            tCable[#tCable + 1] = Ajouter(Vector(x, y, z), fLong)
        end
        if fLong >= fAmpoule then
            fAmpoule = fAmpoule + PAS_AMPOULE
            tAmpoules[#tAmpoules + 1] = Ajouter(Vector(x, y, z), fLong) - Vector(0, 0, 2.5)
        end
    end
    return tCable, tAmpoules
end

local vEpais = Vector(0, 0, 0.7)

local function ConstruireGuirlandes()
    local tCables, tLots = {}, { {}, {} }
    local nCable, iRang = 0, 0
    for _, g in ipairs(GUIRLANDES) do
        local tC, tA = Spirale(g.phase)
        tCables[#tCables + 1] = tC
        nCable = nCable + #tC - 1
        for i, v in ipairs(tA) do
            iRang = iRang + 1
            local t = tLots[iRang % 2 + 1]
            t[#t + 1] = { v, g.couleurs[i % #g.couleurs + 1] }
        end
    end
    mCable = Mesh(MAT_CABLE)
    mesh.Begin(mCable, MATERIAL_QUADS, nCable)
    for _, tC in ipairs(tCables) do
        for i = 1, #tC - 1 do
            local a, b = tC[i], tC[i + 1]
            Quad(a - vEpais, b - vEpais, b + vEpais, a + vEpais, 255, 255, 255)
        end
    end
    mesh.End()

    tMeshes = {}
    local r = 6
    local vX, vY, vZ = Vector(r, 0, 0), Vector(0, r, 0), Vector(0, 0, r)
    for i = 1, 2 do
        local m = Mesh(tHalos[i])
        mesh.Begin(m, MATERIAL_QUADS, #tLots[i] * 3)
        for _, a in ipairs(tLots[i]) do
            local v, c = a[1], a[2]
            Quad(v - vX - vZ, v + vX - vZ, v + vX + vZ, v - vX + vZ, c[1], c[2], c[3])
            Quad(v - vY - vZ, v + vY - vZ, v + vY + vZ, v - vY + vZ, c[1], c[2], c[3])
            Quad(v - vX - vY, v + vX - vY, v + vX + vY, v - vX + vY, c[1], c[2], c[3])
        end
        mesh.End()
        tMeshes[i] = m
    end
end

-- boules : toujours les memes places (tirage fixe), plus nombreuses en bas comme sur un vrai sapin
local function ConstruireBoules()
    tBoules = {}
    local iGraine = 20261201
    local function Hasard()
        iGraine = (iGraine * 1103515245 + 12345) % 2147483648
        return iGraine / 2147483648
    end
    local vC = tSapin.centre
    local N, Z0, Z1 = 64, 175, 820
    local fOr = math.pi * (3 - math.sqrt(5))     -- angle d'or : boules bien reparties autour
    for i = 1, N do
        local u = (i - 0.5) / N
        local z = Z0 + (1 - math.sqrt(1 - u)) * (Z1 - Z0) + (Hasard() - 0.5) * 20
        local a = i * fOr + (Hasard() - 0.5) * 0.4
        local r = Rayon(z) * (0.86 + Hasard() * 0.06)
        local fH = (z - Z0) / (Z1 - Z0)
        local fEchelle = Lerp(fH, 2.3, 1.4) * (0.9 + Hasard() * 0.2)
        local mEchelle = Matrix()        -- matrice d'echelle prete : rien a allouer au dessin
        mEchelle:Scale(Vector(fEchelle, fEchelle, fEchelle))
        tBoules[i] = {
            pos = Vector(vC.x + math.cos(a) * r, vC.y + math.sin(a) * r, vC.z + z),
            echelle = fEchelle,
            matrice = mEchelle,
            couleur = COULEURS_BOULES[(i + math.floor(Hasard() * 2)) % #COULEURS_BOULES + 1],
        }
    end
end

-- etoile en relief : dix pointes alternees dans le plan (y, z), deux sommets devant et derriere
local function ConstruireEtoile()
    local R, r, P = 56, 22, 14
    local tBord = {}
    for k = 0, 9 do
        local a = math.pi / 2 + k * math.pi / 5
        local f = (k % 2 == 0) and R or r
        tBord[k] = Vector(0, math.cos(a) * f, math.sin(a) * f)
    end
    local vLum = Vector(0.55, 0.35, 0.75):GetNormalized()
    mEtoile = Mesh(MAT_ETOILE)
    mesh.Begin(mEtoile, MATERIAL_TRIANGLES, 20)
    for _, fCote in ipairs({ 1, -1 }) do
        local vSommet = Vector(P * fCote, 0, 0)
        for k = 0, 9 do
            local a, b = tBord[k], tBord[(k + 1) % 10]
            if fCote < 0 then a, b = b, a end
            local vN = (a - vSommet):Cross(b - vSommet):GetNormalized()
            local fL = 0.55 + 0.45 * math.max(0, vN:Dot(vLum))
            local cr, cg, cb = 255 * fL, 200 * fL, 60 * fL
            for _, v in ipairs({ vSommet, a, b }) do
                mesh.Position(v) mesh.TexCoord(0, 0.5, 0.5) mesh.Color(cr, cg, cb, 255) mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
end

local function Construire()
    ConstruireGuirlandes()
    ConstruireBoules()
    ConstruireEtoile()
end

local function Vider()
    if mCable then mCable:Destroy() mCable = nil end
    if tMeshes then
        for _, m in ipairs(tMeshes) do m:Destroy() end
        tMeshes = nil
    end
    if mEtoile then mEtoile:Destroy() mEtoile = nil end
    if IsValid(eBoule) then eBoule:Remove() end
    eBoule, tBoules = nil, nil
end

-- ---------------------------------------------------------------------------
-- Dessin
-- ---------------------------------------------------------------------------
-- positions fixes calculees une fois (le sapin ne bouge pas) : pas de Vector neuf a chaque image
local vPosEtoile, vPosLueur
local function PosEtoile()
    if not vPosEtoile then vPosEtoile = tSapin.centre + Vector(0, 0, tSapin.etoile) end
    return vPosEtoile
end

local function Pret()
    if not mEtoile then Construire() end
    return true
end

local mEtoileRot = Matrix()
local aEtoileRot = Angle()
local vVers, vEtincelle = Vector(), Vector()

-- SUNSET PERF 21/12/2026 : le sapin (64 boules, guirlandes, etoile) etait redessine meme dos a lui. Tout tient dans une
-- boule de 700 u autour de son milieu : si elle est entierement derriere la camera, ou nettement hors du champ (plus de 78
-- degres sur le cote a plus de 2 800 u), rien n'est dessine. La lumiere de l'etoile, elle, reste (Lumieres).
local vMilieu
local function HorsChamp(vEye)
    if not vMilieu then vMilieu = tSapin.centre + Vector(0, 0, 570) end
    vVers:Set(vMilieu)
    vVers:Sub(vEye)
    local fDevant = vVers:Dot(EyeVector())
    if fDevant < -700 then return true end
    local fLoin = vVers:Length()
    return fLoin > 2800 and fDevant < fLoin * 0.2
end

local function DessinerOpaque(bDepth, bSky)
    if bDepth or bSky or not tSapin then return end
    local vEye = EyePos()
    local fDist = vEye:Distance(tSapin.centre)
    if fDist > DISTANCE_ETOILE then return end
    Pret()
    if HorsChamp(vEye) then return end

    -- etoile qui tourne doucement a la cime
    local m = mEtoileRot
    m:Identity()
    m:Translate(PosEtoile())
    aEtoileRot:SetUnpacked(0, CurTime() * 20 % 360, 0)
    m:Rotate(aEtoileRot)
    cam.PushModelMatrix(m)
        render.SetMaterial(MAT_ETOILE)
        mEtoile:Draw()
    cam.PopModelMatrix()

    if fDist > DISTANCE then return end
    if not IsValid(eBoule) then
        eBoule = ClientsideModel(MODELE_BOULE, RENDERGROUP_OPAQUE)
        if not IsValid(eBoule) then return end
        eBoule:SetNoDraw(true)
        eBoule:SetMaterial("models/shiny")
    end
    render.SuppressEngineLighting(true)
    render.ResetModelLighting(0.32, 0.3, 0.3)
    render.SetModelLighting(BOX_TOP, 1, 0.95, 0.85)
    render.SetModelLighting(BOX_FRONT, 0.7, 0.65, 0.6)
    for _, b in ipairs(tBoules) do
        local c = b.couleur
        render.SetColorModulation(c[1], c[2], c[3])
        eBoule:EnableMatrix("RenderMultiply", b.matrice)
        eBoule:SetPos(b.pos)
        eBoule:SetupBones()
        eBoule:DrawModel()
    end
    render.SetColorModulation(1, 1, 1)
    render.SuppressEngineLighting(false)
end

local COUL_HALO = Color(255, 200, 80)
local COUL_COEUR = Color(255, 250, 225)
local COUL_RAYON = Color(255, 215, 120)

local function DessinerTranslucide(bDepth, bSky)
    if bDepth or bSky or not tSapin or not mEtoile then return end
    local vEye = EyePos()
    local fDist = vEye:Distance(tSapin.centre)
    if fDist > DISTANCE_ETOILE or HorsChamp(vEye) then return end
    local now = CurTime()

    -- guirlandes : les deux blocs s'allument en alternance, en douceur
    if fDist < DISTANCE then
        local f = 0.5 + 0.5 * math.sin(now * 2.4)
        tHalos[1]:SetFloat("$alpha", 0.35 + 0.65 * f)
        tHalos[2]:SetFloat("$alpha", 1 - 0.65 * f)
        render.SetMaterial(MAT_CABLE)
        mCable:Draw()
        render.SetMaterial(tHalos[1])
        tMeshes[1]:Draw()
        render.SetMaterial(tHalos[2])
        tMeshes[2]:Draw()
    end

    -- etoile : halo qui respire, coeur blanc, rayons qui tournent
    local vE = PosEtoile()
    local fPouls = 0.85 + 0.15 * math.sin(now * 3)
    render.SetMaterial(MAT_GLOW)
    render.DrawSprite(vE, 280 * fPouls, 280 * fPouls, COUL_HALO)
    render.DrawSprite(vE, 120, 120, COUL_COEUR)
    vVers:Set(vEye)
    vVers:Sub(vE)
    vVers:Normalize()
    for k = 0, 7 do
        local fLong = (k % 2 == 0) and 430 or 260
        render.DrawQuadEasy(vE, vVers, 26, fLong * fPouls, COUL_RAYON, k * 45 + now * 10)
    end
    -- petites etincelles autour de l'etoile
    for k = 1, 6 do
        local a = now * 0.7 + k * 1.047
        local f = math.max(0, math.sin(now * 4 + k * 2.1))
        if f > 0.05 then
            vEtincelle:SetUnpacked(vE.x + math.cos(a) * 70, vE.y + math.sin(a) * 70, vE.z + math.sin(a * 1.7) * 40)
            render.DrawSprite(vEtincelle, 34 * f, 34 * f, COUL_COEUR)
        end
    end
end

-- lumiere doree de l'etoile, et une lueur chaude des guirlandes sur le bas du sapin
local function Lumieres()
    if not tSapin then return end
    local vEye = EyePos()
    if vEye:DistToSqr(tSapin.centre) > 3500 * 3500 then return end
    local d = DynamicLight(31337)
    if d then
        d.pos = PosEtoile()
        d.r, d.g, d.b = 255, 190, 80
        d.brightness = 2 + 0.4 * math.sin(CurTime() * 3)
        d.decay = 1000
        d.size = 650
        d.dietime = CurTime() + 1
    end
    local d2 = DynamicLight(31338)
    if d2 then
        if not vPosLueur then vPosLueur = tSapin.centre + Vector(0, 0, 320) end
        d2.pos = vPosLueur
        d2.r, d2.g, d2.b = 255, 170, 90
        d2.brightness = 0.6
        d2.decay = 1000
        d2.size = 480
        d2.dietime = CurTime() + 1
    end
end

local function Reconstruire()
    Vider()
    vPosEtoile, vPosLueur, vMilieu = nil, nil, nil
    local tCarte = SunsetSaisons:Carte()
    tSapin = tCarte and tCarte.sapin
    local bOk = tSapin ~= nil and SunsetSaisons:Periode() == "noel" and SunsetSaisons.CV.decors:GetBool()
    if not bOk then
        tSapin = nil
        if bActif then
            hook.Remove("PostDrawOpaqueRenderables", "SunsetSaisons:Sapin")
            hook.Remove("PostDrawTranslucentRenderables", "SunsetSaisons:Sapin")
            hook.Remove("Think", "SunsetSaisons:Sapin")
            bActif = false
        end
        return
    end
    hook.Add("PostDrawOpaqueRenderables", "SunsetSaisons:Sapin", DessinerOpaque)
    hook.Add("PostDrawTranslucentRenderables", "SunsetSaisons:Sapin", DessinerTranslucide)
    hook.Add("Think", "SunsetSaisons:Sapin", Lumieres)
    bActif = true
end

hook.Add("SunsetSaisons.Periode", "SunsetSaisons:Sapin", Reconstruire)
cvars.AddChangeCallback("saisons_decors", function() Reconstruire() end, "SunsetSaisons:Sapin")
-- periode deja connue a l'arrivee du joueur (le hook de changement ne repasse pas forcement)
hook.Add("InitPostEntity", "SunsetSaisons:Sapin", function() timer.Simple(2, Reconstruire) end)
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_sol.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Client : tapis de feuilles au pied des arbres

    Pour chaque arbre a feuilles caduques, des feuilles (atlas de 16 feuilles dessinees) sont
    posees au sol, denses pres du tronc et de plus en plus rares vers le bord du houppier.
    Chaque feuille est posee par un trace vers le bas (elle suit trottoirs, pelouses, marches,
    toits d'abribus, et flotte sur l'eau). Tirage deterministe : tout le monde voit les memes.

    Les feuilles d'une meme zone (Config.Sol.Cellule) sont regroupees dans des IMesh d'au plus
    MAX_QUADS feuilles : construits en tache de fond (budget par image) quand la zone entre
    dans le rayon d'affichage, detruits quand elle en sort.
]]--

local C = SunsetSaisons.Config
local S = C.Sol
local MAT = Material("sunseteasy_automn/feuilles/sol")
-- Un IMesh s'ecrit d'un bloc dans une seule image (pas de pause possible entre mesh.Begin
-- et mesh.End) : on le garde petit. Sur rp_rockford_v2b une zone a au plus ~2200 feuilles.
local MAX_QUADS = 500                  -- par IMesh (4 sommets par feuille)
-- Les traces + render.GetLightColor coutent selon l'endroit : en plus du nombre de feuilles
-- par image (Config.Sol.FeuillesParImage), la construction rend la main apres ce temps.
-- Mesure en jeu le 26/10/2026 : pics de 52-59 ms a chaque capture avant ces limites.
local TEMPS_PAR_IMAGE = 0.002          -- secondes
local MASK = bit.bor(MASK_SOLID_BRUSHONLY, CONTENTS_WATER)
local UP = Vector(0, 0, 1)

-- SUNSET PERF 29/10/2026 : lua refresh : on reprend les zones (et leurs IMesh deja construits), la file et la
-- construction en cours de la version deja chargee (upvalues de son Think). Avant, le tapis disparaissait
-- et se reconstruisait, et les anciens IMesh n'etaient jamais detruits.
local tAncien = {}
do
    local tThink = hook.GetTable().Think
    local fn = tThink and tThink["SunsetSaisons:Sol"]
    for _ = 1, 2 do
        if not isfunction(fn) then break end
        local fMesure
        for i = 1, 255 do
            local sNom, v = debug.getupvalue(fn, i)
            if sNom == nil then break end
            tAncien[sNom] = v
            if sNom == "fn" and isfunction(v) then fMesure = v end
        end
        if tAncien.tCellules ~= nil then break end
        tAncien, fn = {}, fMesure   -- enveloppe du profileur : on regarde la fonction mesuree
    end
end

local tCellules = istable(tAncien.tCellules) and tAncien.tCellules or {}   -- [cle] = { arbres = {idx}, meshes = {}, etat = 0/1/2, visible }
local bPrepare = next(tCellules) ~= nil
local tFile = istable(tAncien.tFile) and tAncien.tFile or {}               -- cles a construire
local coTravail = type(tAncien.coTravail) == "thread" and tAncien.coTravail or nil   -- coroutine de construction en cours

-- generateur pseudo-aleatoire (Park-Miller) : meme tirage chez tout le monde
local function Rng(iSeed)
    local s = iSeed % 2147483647
    if s <= 0 then s = s + 2147483646 end
    return function()
        s = (s * 16807) % 2147483647
        return s / 2147483647
    end
end

local function Preparer()
    if bPrepare then return end
    bPrepare = true
    for idx, tA in ipairs(SunsetSaisons:Arbres()) do
        local k = math.floor(tA.pos.x / S.Cellule) * 1000 + math.floor(tA.pos.y / S.Cellule)
        tCellules[k] = tCellules[k] or { arbres = {}, meshes = {}, etat = 0,
            centre = Vector((math.floor(tA.pos.x / S.Cellule) + 0.5) * S.Cellule, (math.floor(tA.pos.y / S.Cellule) + 0.5) * S.Cellule, tA.pos.z) }
        table.insert(tCellules[k].arbres, idx)
    end
end

local function Detruire(tCell)
    for _, m in ipairs(tCell.meshes) do
        if m and m.Destroy then m:Destroy() end
    end
    tCell.meshes = {}
    tCell.etat = 0
end

local function DetruireTout()
    for _, tCell in pairs(tCellules) do Detruire(tCell) end
    tFile = {}
    coTravail = nil
end

-- ---------------------------------------------------------------------------
-- Construction d'une zone (dans une coroutine)
-- ---------------------------------------------------------------------------
-- SUNSET PERF 29/10/2026 : capture du 28/10 : Think SunsetSaisons:Sol 44 Ko/s, tout en construction de zones
-- (~1 Ko par feuille tentee : table de resultat de trace + table de feuille). Les feuilles sont rangees a plat, 13 nombres par
-- feuille, dans un tableau garde d'une zone a l'autre (une seule construction a la fois) : plus de
-- table par feuille. Et la trace ecrit son resultat dans une table reutilisee (champ output).
local QS = 13
local tQuads = {}

local function Construire(tCell)
    local nQuads = 0
    local fDensite = S.Densite[SunsetSaisons.CV.feuilles:GetInt()] or 0
    -- vecteurs reutilises : la trace et GetLightColor ne gardent pas ceux qu'on leur passe
    local vStart, vFin, vLum = Vector(), Vector(), Vector()
    local tRes = {}
    local tTrace = { mask = MASK, start = vStart, endpos = vFin, output = tRes }
    local iBudget = S.FeuillesParImage
    local iFait, fFin = 0, SysTime() + TEMPS_PAR_IMAGE
    for _, idx in ipairs(tCell.arbres) do
        local tA = SunsetSaisons:Arbres()[idx]
        local tT = SunsetSaisons:TypeArbre(tA.type)
        if tT and tT.sol then
            local R, N = tT.sol[1], math.floor(tT.sol[2] * fDensite)
            local rnd = Rng(idx * 7919 + 17)
            local ox, oy, oz = tA.pos.x, tA.pos.y, tA.pos.z
            for _ = 1, N do
                local u, v = rnd(), rnd()
                local r = R * u ^ 0.8
                local th = v * 6.2831853
                local x, y = ox + r * math.cos(th), oy + r * math.sin(th)
                local s = 4.2 + rnd() * 3.4
                local fYaw = rnd() * 6.2831853
                local iCase = math.floor(rnd() * 16)
                local fTeinte = 0.72 + rnd() * 0.28
                local fTilt = (rnd() - 0.5) * 0.8
                vStart:SetUnpacked(x, y, oz + 150)
                vFin:SetUnpacked(x, y, oz - 250)
                local tr = util.TraceLine(tTrace) or tRes   -- resultat ecrit dans tRes (output)
                if tr.Hit and not tr.StartSolid and tr.HitNormal.z > 0.6 and math.abs(tr.HitPos.z - oz) < 140 then
                    local z = tr.HitPos.z + 0.35
                    vLum:SetUnpacked(x, y, z + 6)
                    local col = render.GetLightColor(vLum)
                    local k = 255 * fTeinte * S.Luminosite
                    local nrm = tr.HitNormal
                    local b = nQuads * QS
                    nQuads = nQuads + 1
                    tQuads[b + 1], tQuads[b + 2], tQuads[b + 3], tQuads[b + 4] = x, y, z, s
                    tQuads[b + 5], tQuads[b + 6], tQuads[b + 7] = fYaw, iCase, fTilt
                    tQuads[b + 8] = math.min(255, math.floor((col.x ^ 0.4545) * k))
                    tQuads[b + 9] = math.min(255, math.floor((col.y ^ 0.4545) * k))
                    tQuads[b + 10] = math.min(255, math.floor((col.z ^ 0.4545) * k))
                    tQuads[b + 11], tQuads[b + 12], tQuads[b + 13] = nrm.x, nrm.y, nrm.z   -- relus 4 fois par feuille a l'ecriture
                end
                iFait = iFait + 1
                if iFait >= iBudget or SysTime() > fFin then
                    coroutine.yield()
                    iFait, fFin = 0, SysTime() + TEMPS_PAR_IMAGE
                end
            end
        end
    end

    -- ecriture des IMesh (plusieurs si la zone est tres boisee), chacun sur sa propre image
    -- et sans aucune allocation par feuille : tables et vecteur reutilises
    coroutine.yield()
    local tMeshes = {}
    local px, py, tu, tv, dz = {}, {}, {}, {}, {}
    local vPos = Vector()
    local i = 1
    while i <= nQuads do
        local n = math.min(MAX_QUADS, nQuads - i + 1)
        local m = Mesh()
        mesh.Begin(m, MATERIAL_QUADS, n)
        for j = i, i + n - 1 do
            local q = (j - 1) * QS
            local x, y, z, s, fYaw, iCase = tQuads[q + 1], tQuads[q + 2], tQuads[q + 3], tQuads[q + 4] * 0.5, tQuads[q + 5], tQuads[q + 6]
            local c, sn = math.cos(fYaw) * s, math.sin(fYaw) * s
            local nx, ny, nz = tQuads[q + 11], tQuads[q + 12], tQuads[q + 13]
            -- penche legerement la feuille (pas toutes parfaitement a plat)
            local fTilt = tQuads[q + 7]
            local dzA, dzB = fTilt * s * 0.35, -fTilt * s * 0.35
            local u0, v0 = (iCase % 4) * 0.25, math.floor(iCase / 4) * 0.25
            local u1, v1 = u0 + 0.25, v0 + 0.25
            local r, g, b = tQuads[q + 8], tQuads[q + 9], tQuads[q + 10]
            -- sommets : (-s,-s) (s,-s) (s,s) (-s,s) tournes de fYaw, projetes sur le plan du sol
            px[1], px[2], px[3], px[4] = -c + sn, c + sn, c - sn, -c - sn
            py[1], py[2], py[3], py[4] = -sn - c, sn - c, sn + c, -sn + c
            tu[1], tu[2], tu[3], tu[4] = u0, u1, u1, u0
            tv[1], tv[2], tv[3], tv[4] = v1, v1, v0, v0
            dz[1], dz[2], dz[3], dz[4] = dzA, dzA, dzB, dzB
            for k = 1, 4 do
                local vx, vy = x + px[k], y + py[k]
                -- suit la pente : z = z0 - (n.x*dx + n.y*dy)/n.z
                local vz = z - (nx * px[k] + ny * py[k]) / nz + dz[k]
                vPos:SetUnpacked(vx, vy, vz)   -- mesh.Position copie le vecteur
                mesh.Position(vPos)
                mesh.Normal(UP)
                mesh.TexCoord(0, tu[k], tv[k])
                mesh.Color(r, g, b, 255)
                mesh.AdvanceVertex()
            end
        end
        mesh.End()
        tMeshes[#tMeshes + 1] = m
        i = i + n
        coroutine.yield()
    end
    return tMeshes
end

-- ---------------------------------------------------------------------------
-- Gestion des zones (toutes les 0,5 s) et construction (chaque image)
-- ---------------------------------------------------------------------------
local fProchain = isnumber(tAncien.fProchain) and tAncien.fProchain or 0

hook.Add("Think", "SunsetSaisons:Sol", function()
    if not SunsetSaisons.bAutomne or SunsetSaisons.CV.feuilles:GetInt() == 0 then return end
    local t = CurTime()
    if t > fProchain then
        fProchain = t + 0.5
        Preparer()
        local vEye = EyePos()
        local r2 = (S.Rayon + S.Cellule * 0.75) ^ 2
        local r2Garde = (S.Rayon + S.Cellule * 1.5) ^ 2
        for k, tCell in pairs(tCellules) do
            local dx, dy = tCell.centre.x - vEye.x, tCell.centre.y - vEye.y
            local d2 = dx * dx + dy * dy
            tCell.visible = d2 < r2
            if tCell.visible and tCell.etat == 0 then
                tCell.etat = 1
                tFile[#tFile + 1] = k
            elseif d2 > r2Garde and tCell.etat == 2 then
                Detruire(tCell)
            end
        end
    end

    -- construction en cours
    if not coTravail and #tFile > 0 then
        -- la zone la plus proche d'abord
        local vEye, iBest, fBest = EyePos(), 1, math.huge
        for i, kk in ipairs(tFile) do
            local c = tCellules[kk] and tCellules[kk].centre
            local d = c and ((c.x - vEye.x) ^ 2 + (c.y - vEye.y) ^ 2) or math.huge
            if d < fBest then iBest, fBest = i, d end
        end
        local k = table.remove(tFile, iBest)
        local tCell = tCellules[k]
        if tCell and tCell.etat == 1 then
            coTravail = coroutine.create(function()
                local tMeshes = Construire(tCell)
                tCell.meshes = tMeshes
                tCell.etat = 2
            end)
        end
    end
    if coTravail then
        local bOk, sErr = coroutine.resume(coTravail)
        if not bOk then
            ErrorNoHalt("[Automne] tapis de feuilles : " .. tostring(sErr) .. "\n")
            coTravail = nil
        elseif coroutine.status(coTravail) == "dead" then
            coTravail = nil
        end
    end
end)

hook.Add("PostDrawOpaqueRenderables", "SunsetSaisons:Sol", function(bDepth, bSky, bSky3D)
    if bDepth or bSky or bSky3D then return end
    if not SunsetSaisons.bAutomne then return end
    render.SetMaterial(MAT)
    for _, tCell in pairs(tCellules) do
        if tCell.etat == 2 and tCell.visible then
            for _, m in ipairs(tCell.meshes) do m:Draw() end
        end
    end
end)

hook.Add("SunsetSaisons.Etat", "SunsetSaisons:Sol", function()
    if not SunsetSaisons.bAutomne then DetruireTout() end
end)

-- changer la qualite reconstruit tout (densite differente)
cvars.AddChangeCallback("saisons_qualite", function() DetruireTout() end, "SunsetSaisons:Sol")
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_sons.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Client : ambiance sonore

    - Corbeaux (HL2) de temps en temps, depuis un arbre proche, si on est dehors.
    Plus aucun son de vent (boucle et rafales retirees : trop presentes a la longue).
    Volume reglable par le joueur (saisons_sons, 0 a 1).
]]--

local C = SunsetSaisons.Config
local SN = C.Sons

local fProchainCorbeau = 0
local tProches = {}

local function VolumeJoueur()
    return math.Clamp(SunsetSaisons.CV.sons:GetFloat(), 0, 1) * SN.Volume
end

timer.Create("SunsetSaisons:Sons", 1, 0, function()
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) then return end
    local t = CurTime()
    if fProchainCorbeau == 0 then
        fProchainCorbeau = t + math.Rand(SN.CorbeauDelai[1], SN.CorbeauDelai[2])
        return
    end
    local fJoueur = VolumeJoueur()
    if not SunsetSaisons.bAutomne or fJoueur <= 0 or t < fProchainCorbeau or not SunsetSaisons:Dehors() then return end
    local _, n = SunsetSaisons:ArbresProches(EyePos(), 1400, tProches)
    if n == 0 then return end
    fProchainCorbeau = t + math.Rand(SN.CorbeauDelai[1], SN.CorbeauDelai[2])
    local tA = SunsetSaisons:Arbres()[tProches[math.random(n)]]
    local tT = tA and SunsetSaisons:TypeArbre(tA.type)
    if tT then
        sound.Play(SN.Corbeaux[math.random(#SN.Corbeaux)], tA.pos + Vector(0, 0, tT.houppier[2] * 0.85),
            80, math.random(92, 106), 0.45 * fJoueur / SN.Volume)
    end
end)
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_textures.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Client : textures de saison de la carte (vegetation d'automne, neige)

    On ne touche pas a la carte : pour chaque materiau liste dans cartes/<carte>*.lua, la texture
    ($basetexture / $basetexture2) est remplacee en memoire par sa version de saison fournie par
    l'addon, puis remise a l'identique hors periode ou si le joueur coupe l'option.
    Une texture pas encore telechargee n'est jamais appliquee (pas de damier violet).
]]--

local tOriginaux = {}     -- [nom du materiau] = { [cle] = ITexture d'origine }
local bApplique = false
local CLES = { "$basetexture", "$basetexture2" }

local function Normaliser(s)
    return string.lower(string.gsub(s or "", "\\", "/"))
end

-- Tables de la saison en cours : la carte elle-meme pour l'automne, .hiver pour l'hiver
local function Source()
    local tCarte = SunsetSaisons:Carte()
    if not tCarte then return nil end
    if SunsetSaisons.bHiver then return tCarte.hiver end
    return tCarte
end

local function Appliquer()
    local tCarte = Source()
    if not tCarte or not tCarte.textures or not tCarte.materiaux then return end
    local iCount = 0
    for _, sNom in ipairs(tCarte.materiaux) do
        local mat = Material(sNom)
        if mat and not mat:IsError() then
            for _, sCle in ipairs(CLES) do
                local tex = mat:GetTexture(sCle)
                if tex and not tex:IsError() then
                    local sCible = tCarte.textures[Normaliser(tex:GetName())]
                    if sCible and file.Exists("materials/" .. sCible .. ".vtf", "GAME") then
                        tOriginaux[sNom] = tOriginaux[sNom] or {}
                        if not tOriginaux[sNom][sCle] then tOriginaux[sNom][sCle] = tex end
                        mat:SetTexture(sCle, sCible)
                        iCount = iCount + 1
                    end
                end
            end
        end
    end
    bApplique = true
    if SunsetSaisons.Config.Debug then SunsetSaisons:Log("%d texture(s) de saison appliquee(s)", iCount) end
end

local function Restaurer()
    for sNom, tCles in pairs(tOriginaux) do
        local mat = Material(sNom)
        if mat and not mat:IsError() then
            for sCle, tex in pairs(tCles) do
                mat:SetTexture(sCle, tex)
            end
        end
    end
    tOriginaux = {}
    bApplique = false
end

local sAppliquee

local function MettreAJour()
    local bVoulu = SunsetSaisons.bActif and SunsetSaisons.CV.textures:GetBool()
    local sSaison = SunsetSaisons:Saison()
    if bApplique and sAppliquee ~= sSaison then Restaurer() end
    if bVoulu then
        Appliquer()   -- sans risque si deja applique : les textures de saison ne sont pas dans la table
        sAppliquee = sSaison
    elseif bApplique then
        Restaurer()
    end
end

hook.Add("SunsetSaisons.Etat", "SunsetSaisons:Textures", MettreAJour)
cvars.AddChangeCallback("saisons_textures", function() MettreAJour() end, "SunsetSaisons:Textures")

-- les fichiers telecharges en cours de partie : on retente une fois un peu plus tard
hook.Add("InitPostEntity", "SunsetSaisons:Textures", function()
    timer.Simple(15, MettreAJour)
end)
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_toile.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Client : screamer des toiles d'araignee (periode Halloween)

    Appuyer sur E en visant une toile d'araignee (a portee de main) fait sauter une araignee sur
    l'ecran pendant une demi-seconde, avec un cri. Tout est local : les autres joueurs ne voient
    rien, aucun reseau. Anti-spam : une fois toutes les 3 secondes.
]]--

local MAT = Material("sunseteasy_automn/halloween/araignee_screamer")
local MODELE = "models/sunseteasy_automn/toile_araignee.mdl"
local DUREE = 0.55        -- secondes
local PORTEE = 110        -- distance de la main
local DEMI = 23           -- demi-cote de la toile a l'echelle 1 (carre de 46 u centre sur l'origine)
local fDebut, fProchain, fGraine = 0, 0, 0

local function Toiles()
    local t = {}
    for _, ent in pairs(SunsetSaisons:ModelesClients() or {}) do
        if IsValid(ent) and ent.AutomnProp == "toile_araignee" then t[#t + 1] = ent end
    end
    -- toile posee "solide" avec l'outil : entite serveur
    for _, ent in ipairs(ents.FindByClass("sunseteasy_saisons_prop")) do
        if ent:GetModel() == MODELE then t[#t + 1] = ent end
    end
    return t
end

-- toile visee : le regard coupe le plan de la toile a l'interieur du carre
local function ToileVisee(pLocal)
    local vEye, vDir = pLocal:EyePos(), pLocal:GetAimVector()
    local best, fBest
    for _, ent in ipairs(Toiles()) do
        local vC = ent:GetPos()
        if vC:DistToSqr(vEye) < (PORTEE + 40) ^ 2 then
            local vN = ent:GetForward()
            local fDen = vDir:Dot(vN)
            if math.abs(fDen) > 0.08 then
                local fT = (vC - vEye):Dot(vN) / fDen
                if fT > 0 and fT < PORTEE and (not fBest or fT < fBest) then
                    local vLoc = vEye + vDir * fT - vC
                    local fDemi = DEMI * ent:GetModelScale()
                    if math.abs(vLoc:Dot(ent:GetRight())) < fDemi and math.abs(vLoc:Dot(ent:GetUp())) < fDemi then
                        best, fBest = ent, fT
                    end
                end
            end
        end
    end
    if not best then return end
    -- pas de mur entre le joueur et la toile
    local tr = util.TraceLine({ start = vEye, endpos = vEye + vDir * fBest, filter = { pLocal, best }, mask = MASK_SOLID })
    if tr.Hit and tr.Fraction < 0.97 then return end
    return best
end

function SunsetSaisons:Screamer()
    local pLocal = LocalPlayer()
    fDebut = RealTime()
    fGraine = math.random() * 100
    pLocal:EmitSound("sunseteasy_automn/screamer.wav", 0, 100, 1, CHAN_STATIC)
    pLocal:EmitSound("npc/headcrab_poison/ph_scream" .. math.random(1, 3) .. ".wav", 0, math.random(108, 122), 0.9, CHAN_AUTO)
    util.ScreenShake(pLocal:GetPos(), 6, 30, 0.45, 64)
end

hook.Add("KeyPress", "SunsetSaisons:Toile", function(pPlayer, iKey)
    if iKey ~= IN_USE or pPlayer ~= LocalPlayer() or not IsFirstTimePredicted() then return end
    if not SunsetSaisons.bActif or SunsetSaisons:Periode() ~= "halloween" then return end
    if not pPlayer:Alive() or pPlayer:InVehicle() or RealTime() < fProchain then return end
    if not ToileVisee(pPlayer) then return end
    fProchain = RealTime() + 3
    SunsetSaisons:Screamer()
end)

-- l'araignee saute sur l'ecran, s'y accroche en gigotant, puis s'efface
hook.Add("DrawOverlay", "SunsetSaisons:Screamer", function()
    if fDebut == 0 then return end
    local k = (RealTime() - fDebut) / DUREE
    if k >= 1 or k < 0 then return end
    local W, H = ScrW(), ScrH()
    local fTaille, fAlpha = 1.3, 255
    if k < 0.14 then
        local e = k / 0.14
        fTaille = Lerp(1 - (1 - e) ^ 3, 0.12, 1.3)
    elseif k < 0.78 then
        fTaille = 1.3 + (k - 0.14) * 0.25
    else
        local e = (k - 0.78) / 0.22
        fTaille = 1.46 + e * 0.5
        fAlpha = 255 * (1 - e)
    end
    surface.SetDrawColor(0, 0, 0, 150 * (1 - k))
    surface.DrawRect(0, 0, W, H)
    local fS = math.min(W, H) * fTaille
    local t = RealTime() * 60 + fGraine
    local fAmp = 1 - k * 0.5
    surface.SetMaterial(MAT)
    surface.SetDrawColor(255, 255, 255, fAlpha)
    surface.DrawTexturedRectRotated(W / 2 + math.sin(t * 1.3) * 10 * fAmp, H * 0.47 + math.cos(t * 1.7) * 8 * fAmp, fS, fS,
        math.sin(t * 0.9) * 4)
end)
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_tombes.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Client : noms graves sur les tombes nominatives (objet "tombe_nom", periode halloween)

    Un seul modele de pierre tombale (4e face, vierge avec un filet grave) : le texte
    ("R.I.P.", le nom, une epitaphe, l'annee) est dessine en 3D2D sur la face, avec un effet de
    gravure et la luminosite de l'endroit. Noms et epitaphes : Config.Tombes (sh_config.lua),
    attribues dans l'ordre par sh_props.lua (SunsetSaisons:NomsTombes), identiques pour tous.
]]--

local C = SunsetSaisons.Config
local LARGEUR = 225        -- largeur utile de la face, en pixels 3D2D (echelle 0,1)

surface.CreateFont("SunsetSaisons:TombeRIP", { font = "Roboto", size = 58, weight = 900, extended = true })
surface.CreateFont("SunsetSaisons:TombeNom", { font = "Roboto", size = 36, weight = 800, extended = true })
surface.CreateFont("SunsetSaisons:TombeNomP", { font = "Roboto", size = 27, weight = 800, extended = true })
surface.CreateFont("SunsetSaisons:TombeEpi", { font = "Roboto", size = 21, weight = 600, italic = true, extended = true })

local colClair, colFonce = Color(0, 0, 0), Color(0, 0, 0)

local function Grave(sTexte, sFont, y, fLum)
    colClair.r, colClair.g, colClair.b, colClair.a = 200 * fLum, 198 * fLum, 190 * fLum, 110
    colFonce.r, colFonce.g, colFonce.b, colFonce.a = 36 * fLum, 34 * fLum, 32 * fLum, 235
    draw.SimpleText(sTexte, sFont, 0, y + 2, colClair, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(sTexte, sFont, 0, y, colFonce, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- coupe un texte trop large en deux lignes, a l'espace le plus proche du milieu
local function Couper(sTexte)
    local iMilieu, iBest = #sTexte / 2, nil
    for i = 1, #sTexte do
        if string.sub(sTexte, i, i) == " " and (not iBest or math.abs(i - iMilieu) < math.abs(iBest - iMilieu)) then iBest = i end
    end
    if not iBest then return sTexte end
    return string.sub(sTexte, 1, iBest - 1), string.sub(sTexte, iBest + 1)
end

-- SUNSET PERF 28/10/2026 : 67 Ko/s a la capture du 28/10. Les largeurs de texte (polices fixes)
-- et la geometrie des tombes qui ne bougent pas (modeles clients) sont gardees au lieu d'etre
-- recalculees a chaque image (une dizaine de Vector/Angle par tombe). Rendu identique.
local tLargeurs = {}       -- [police][texte] = largeur
-- [modele client] = { position, avant, angle 3D2D, origine 3D2D, point de lumiere } (cles faibles)
local tTombeFixe = setmetatable({}, { __mode = "k" })

local function Largeur(sTexte, sFont)
    local t = tLargeurs[sFont]
    if not t then t = {} tLargeurs[sFont] = t end
    local w = t[sTexte]
    if not w then
        surface.SetFont(sFont)
        w = (surface.GetTextSize(sTexte))
        t[sTexte] = w
    end
    return w
end

local function Ecrire(ent, sNom, sEpi, g)
    local ang, pos, vLum
    if g and g[3] then       -- modele client fixe : geometrie deja calculee
        ang, pos, vLum = g[3], g[4], g[5]
    else
        ang = ent:GetAngles()
        ang:RotateAroundAxis(ang:Up(), 90)
        ang:RotateAroundAxis(ang:Forward(), 90)
        pos = ent:LocalToWorld(Vector(3.06, 0, 39))
        vLum = ent:LocalToWorld(Vector(10, 0, 25))
        if g then g[3], g[4], g[5] = ang, pos, vLum end
    end
    local l = render.GetLightColor(vLum)
    local fLum = math.Clamp(((l.x + l.y + l.z) / 3) ^ 0.45, 0.35, 1)
    cam.Start3D2D(pos, ang, 0.1)
        Grave("R.I.P.", "SunsetSaisons:TombeRIP", 42, fLum)
        if Largeur(sNom, "SunsetSaisons:TombeNom") <= LARGEUR then
            Grave(sNom, "SunsetSaisons:TombeNom", 112, fLum)
        elseif Largeur(sNom, "SunsetSaisons:TombeNomP") <= LARGEUR then
            Grave(sNom, "SunsetSaisons:TombeNomP", 112, fLum)
        else
            local a, b = Couper(sNom)
            Grave(a, "SunsetSaisons:TombeNomP", 98, fLum)
            if b then Grave(b, "SunsetSaisons:TombeNomP", 126, fLum) end
        end
        local yAnnee = 205
        if sEpi and sEpi ~= "" then
            if Largeur(sEpi, "SunsetSaisons:TombeEpi") <= LARGEUR then
                Grave(sEpi, "SunsetSaisons:TombeEpi", 162, fLum)
            else
                local a, b = Couper(sEpi)
                Grave(a, "SunsetSaisons:TombeEpi", 156, fLum)
                if b then Grave(b, "SunsetSaisons:TombeEpi", 178, fLum) end
                yAnnee = 212
            end
        end
        Grave(C.Tombes.Annee or "", "SunsetSaisons:TombeEpi", yAnnee, fLum)
    cam.End3D2D()
end

-- tombes serveur (solides) : liste rafraichie chaque seconde
local tServeur = {}
timer.Create("SunsetSaisons:Tombes", 1, 0, function()
    tServeur = {}
    if not (SunsetSaisons.bActif and SunsetSaisons:Periode() == "halloween") then return end
    for _, ent in ipairs(ents.FindByClass("sunseteasy_saisons_prop")) do
        if IsValid(ent) and ent.GetNom and ent:GetNom() ~= "" then tServeur[#tServeur + 1] = ent end
    end
end)

local vVersOeil = Vector(0, 0, 0)

-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 : 497 Ko/s de dechets. Pour chaque tombe SERVEUR
-- visible, chaque image refaisait GetForward, GetAngles + 2 rotations (Up, Forward), 2 Vector et 2
-- LocalToWorld (~10 Vector/Angle). Ces tombes peuvent etre deplacees : leur geometrie est gardee avec
-- la position et l'angle qui l'ont donnee, et refaite des que l'une ou l'autre change (comparaison
-- exacte). Restent GetPos (distance), GetAngles (controle) et la lumiere. Rendu identique.
local tGeoServeur = setmetatable({}, { __mode = "k" }) -- [tombe serveur] = { [2]=avant, [3]=ang, [4]=pos, [5]=lumiere, x, y, z, p, ya, r }

local function GeoServeur(ent, v)
    local a = ent:GetAngles()
    local g = tGeoServeur[ent]
    if g and g.x == v.x and g.y == v.y and g.z == v.z and g.p == a.p and g.ya == a.y and g.r == a.r then return g end
    g = g or {}
    g.x, g.y, g.z, g.p, g.ya, g.r = v.x, v.y, v.z, a.p, a.y, a.r
    g[2] = ent:GetForward()
    a:RotateAroundAxis(a:Up(), 90)          -- memes operations que Ecrire, sur ce meme angle
    a:RotateAroundAxis(a:Forward(), 90)
    g[3] = a
    g[4] = ent:LocalToWorld(Vector(3.06, 0, 39))
    g[5] = ent:LocalToWorld(Vector(10, 0, 25))
    tGeoServeur[ent] = g
    return g
end

-- g : cache du modele client fixe (tTombeFixe), nil pour une tombe serveur (peut etre deplacee).
-- Renvoie aussi la geometrie a passer a Ecrire (celle du cache, ou celle de la tombe serveur).
local function Visible(ent, vEye, d2Max, g)
    local v
    if g then
        v = g[1]
        if not v then v = ent:GetPos() g[1] = v end
    else
        v = ent:GetPos()
    end
    if v:DistToSqr(vEye) > d2Max then return false end
    if not g then g = GeoServeur(ent, v) end
    local vAvant = g[2]
    if not vAvant then
        vAvant = ent:GetForward()
        g[2] = vAvant
    end
    vVersOeil:Set(vEye)
    vVersOeil:Sub(v)
    return vVersOeil:Dot(vAvant) > 0, g   -- seulement de face
end

hook.Add("PostDrawOpaqueRenderables", "SunsetSaisons:Tombes", function(bDepth, bSky)
    if bDepth or bSky or not (SunsetSaisons.bActif and SunsetSaisons:Periode() == "halloween") then return end
    local vEye = EyePos()
    local d2 = C.Tombes.Distance * C.Tombes.Distance
    for _, ent in ipairs(tServeur) do
        if IsValid(ent) then
            local bVu, gGeo = Visible(ent, vEye, d2)
            if bVu then Ecrire(ent, ent:GetNom(), ent:GetEpitaphe(), gGeo) end
        end
    end
    for _, ent in pairs(SunsetSaisons:ModelesClients()) do
        if IsValid(ent) then
            -- nom et epitaphe poses a la creation du modele : lus une fois (false = pas une tombe)
            local g = tTombeFixe[ent]
            if g == nil then
                g = ent.AutomnNom and { nom = ent.AutomnNom, epi = ent.AutomnEpi } or false
                tTombeFixe[ent] = g
            end
            if g and Visible(ent, vEye, d2, g) then Ecrire(ent, g.nom, g.epi, g) end
        end
    end
end)
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/sh_config.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Configuration (partagee client / serveur)

    Distances en unites Source (1 unite ~ 1,9 cm).
]]--

SunsetSaisons = SunsetSaisons or {}
SunsetAutomn = SunsetSaisons   -- ancien nom, encore lu par sunseteasy_purge (sv_points.lua)
SunsetSaisons.Cartes = SunsetSaisons.Cartes or {}
local C = {}
SunsetSaisons.Config = C

-- ---------------------------------------------------------------------------
-- Periodes (jour-mois, heure francaise : voir Saisons:Maintenant, le serveur est a l'heure UTC)
-- saison = decor de base ; en cas de chevauchement c'est la derniere de la liste qui donne son
-- nom (halloween l'emporte sur automne, noel sur hiver, entre leurs dates).
-- Forcer une periode : console serveur "sunseteasy_saison_periode auto|off|<id>"
-- ---------------------------------------------------------------------------
C.Periodes = {
    { id = "automne",   saison = "automne", debut = "22-09", fin = "03-11" },
    { id = "halloween", saison = "automne", debut = "15-10", fin = "02-11" },   -- par-dessus l'automne
    { id = "hiver",     saison = "hiver",   debut = "01-12", fin = "15-01" },
    { id = "noel",      saison = "hiver",   debut = "01-12", fin = "15-01" },   -- tout l'hiver : Noel dure jusqu'au 15 janvier
}

-- Qui peut poser / retirer les decorations (outil) et forcer la periode.
-- Les superadmins (et les rangs qui en heritent) ont toujours le droit.
C.RangsEdition = {
    superadmin = true,
    fondateur = true,
}

-- Contenu (textures, modeles, sons) : telechargement integre / FastDL.
-- Si le contenu est mis sur le workshop : SendResources = false et WorkshopID = "123..."
C.SendResources = true
C.WorkshopID = nil

C.Debug = false

-- ---------------------------------------------------------------------------
-- Ambiance (valeurs par defaut ; une carte peut les remplacer dans son fichier cartes/*.lua)
-- ---------------------------------------------------------------------------
C.Brouillard = { debut = 400, fin = 9000, densite = 0.5, couleur = { 196, 176, 150 } }
C.Ciel = { teinte = Vector(1.30, 1.14, 0.92) }
C.Fondu = 0.35            -- vitesse d'apparition / disparition des effets (fraction par seconde)

-- Filtre de couleur (tres leger : plus chaud, un peu moins sature)
C.Filtre = {
    ["$pp_colour_addr"] = 0.012, ["$pp_colour_addg"] = 0.004, ["$pp_colour_addb"] = -0.006,
    ["$pp_colour_brightness"] = -0.01, ["$pp_colour_contrast"] = 1.04, ["$pp_colour_colour"] = 0.9,
    ["$pp_colour_mulr"] = 0.05, ["$pp_colour_mulg"] = 0.015, ["$pp_colour_mulb"] = 0,
}

-- ---------------------------------------------------------------------------
-- Feuilles qui tombent (particules, cote client)
-- ---------------------------------------------------------------------------
C.Feuilles = {
    Rayon = 1800,                         -- arbres qui lachent des feuilles autour du joueur
    -- SUNSET PERF 24/09/2026 : qualite 2 plafonnee a 120 (etait 220) : chaque feuille fait une trace
    -- de collision et un calcul d'eclairage par image
    MaxParticules = { [1] = 90, [2] = 120 },   -- selon la qualite choisie par le joueur (1 ou 2)
    Taille = { 2.4, 3.8 },
    Chute = { 20, 36 },                   -- vitesse de chute (u/s)
    DureeVie = { 16, 26 },
    AuSol = 4,                            -- secondes posees au sol avant de disparaitre
}

-- Tapis de feuilles au pied des arbres (maillages construits une fois par zone)
C.Sol = {
    Rayon = 2800,             -- distance d'affichage
    Cellule = 1024,           -- taille des zones construites / detruites d'un bloc
    Densite = { [1] = 0.5, [2] = 1.0 },
    Luminosite = 1.0,         -- correction de l'eclairage des feuilles au sol
    FeuillesParImage = 350,   -- budget de construction par image
}

-- Vent (identique pour tous les joueurs : calcule depuis CurTime)
C.Vent = {
    Direction = 40,           -- degres
    Vitesse = 26,             -- u/s
    Rafale = { Periode = 24, Chance = 0.45, Duree = 7, Force = 2.2 },
}

-- ---------------------------------------------------------------------------
-- Sons
-- ---------------------------------------------------------------------------
-- (plus de son de vent : ni boucle dans les feuilles, ni rafales, ni vent qui gemit a Halloween)
C.Sons = {
    Volume = 0.55,
    Corbeaux = { "npc/crow/idle1.wav", "npc/crow/idle2.wav", "npc/crow/idle3.wav", "npc/crow/idle4.wav",
                 "npc/crow/crow2.wav", "npc/crow/crow3.wav" },
    CorbeauDelai = { 35, 90 },
    Pas = { "sunseteasy_automn/feuilles_pas1.wav", "sunseteasy_automn/feuilles_pas2.wav",
            "sunseteasy_automn/feuilles_pas3.wav" },
}

-- ---------------------------------------------------------------------------
-- Halloween (periode "halloween" : s'ajoute a l'automne)
-- ---------------------------------------------------------------------------
C.Halloween = {
    Brouillard = { debut = 120, fin = 3800, densite = 0.8, couleur = { 86, 66, 84 } },   -- mauve, comme l'horizon du ciel
    Ciel = {
        teinte = Vector(0.62, 0.42, 0.62),             -- ciel violet si le skybox Halloween n'est pas installe
        -- Skybox Halloween (nuit violette + lune orange) : addon workshop 3059363501, toujours propose
        -- aux joueurs (resource.AddWorkshop) pour pouvoir forcer Halloween a tout moment.
        -- Il remplace le ciel de la carte pendant Halloween seulement (textures echangees cote client).
        skybox = "sky_harvest_night_01",
        workshop = "3059363501",
        couleur = Vector(1, 1, 1),                      -- $color du ciel pendant Halloween (luminosite)
    },
    Filtre = {
        ["$pp_colour_addr"] = 0.01, ["$pp_colour_addg"] = -0.005, ["$pp_colour_addb"] = 0.02,
        ["$pp_colour_brightness"] = -0.07, ["$pp_colour_contrast"] = 1.15, ["$pp_colour_colour"] = 0.72,
        ["$pp_colour_mulr"] = 0.06, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0.04,
    },
    Sculptees = 0.7,                                    -- part des citrouilles d'automne sculptees pendant Halloween
    ChauvesSouris = { [1] = 5, [2] = 11 },              -- selon la qualite des feuilles choisie par le joueur
    SonDelai = { 25, 60 },                              -- hibou, loup, craquements
    ClocheDelai = { 360, 540 },                         -- glas lointain
}

-- ---------------------------------------------------------------------------
-- Hiver (decor, neige, tempete) : du 1er decembre au 15 janvier
-- ---------------------------------------------------------------------------
C.Hiver = {
    Brouillard = { debut = 500, fin = 7300, densite = 0.55, couleur = { 205, 214, 226 } },
    Ciel = { teinte = Vector(0.86, 0.92, 1.02) },
    Filtre = {
        ["$pp_colour_addr"] = -0.004, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0.012,
        ["$pp_colour_brightness"] = 0.005, ["$pp_colour_contrast"] = 1.03, ["$pp_colour_colour"] = 0.86,
        ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0.02,
    },
    CouronneHauteur = 150,    -- hauteur des couronnes posees aux lampadaires du centre-ville
    LumiereHauteur = 262,     -- decors lumineux des mats (Noel), au-dessus des couronnes
    PoteauHauteur = 165,      -- decors lumineux des poteaux des grands carrefours

    -- Neige : blocs de flocons prepares une fois (IMesh), qui suivent la camera : aucun calcul
    -- par flocon, le cout par image ne depend pas du nombre de flocons. [qualite] = nombre.
    Neige = {
        Pres = { Bloc = 1400, Hauteur = 1200, Flocons = { [1] = 700, [2] = 1600 }, Taille = { 1.5, 3 }, Chute = 85 },
        Loin = { Bloc = 3000, Hauteur = 1800, Flocons = { [1] = 350, [2] = 800 }, Taille = { 3.5, 6 }, Chute = 115 },
        Atlas = 4,            -- flocons.vtf : grille de 4 x 4 flocons
        AlphaTempete = 1.0,
        Alpha = 0.85,
    },

    Pas = {
        Distance = 1100,      -- pas entendus autour de la camera
    },
    Sons = {
        Pas = { "sunseteasy_saisons/pas_neige1_v2.wav", "sunseteasy_saisons/pas_neige2_v2.wav", "sunseteasy_saisons/pas_neige3_v2.wav" },
        Volume = 0.5,
    },

    -- Tempete de neige : evenement court, de temps en temps
    Tempete = {
        Actif = true,
        Brouillard = { debut = 60, fin = 1500, densite = 0.92, couleur = { 224, 230, 238 } },
        Duree = 300,                  -- secondes
        Delai = { 5400, 12600 },      -- entre deux tempetes (1 h 30 a 3 h 30)
        Vent = 4.5,                   -- multiplie la vitesse du vent
    },

    -- Boules de neige (arme donnee a tout le monde pendant l'hiver, sans degats)
    Boule = {
        Max = 10,             -- boules portees
        Delai = 0.7,          -- entre deux lancers
        Vitesse = 1500,
        Ramasse = 0.6,        -- secondes pour ramasser une boule (clic droit, sur la neige)
    },

    -- Bonhomme de neige des joueurs : pousser une boule geante sur la neige la fait grossir
    Bonhomme = {
        MaxBoules = 8,        -- boules geantes en meme temps sur le serveur
        MaxBonhommes = 6,
        Depart = 0.5,         -- echelle de depart
        Grande = 1.8,         -- taille mini de la boule du bas
        Moyenne = 1.2,        -- taille mini des boules du dessus
        Max = 2.4,
        Croissance = 0.0011,  -- echelle gagnee par unite roulee
        DureeBoule = 300,     -- une boule qui n'avance plus fond apres 5 min
        DureeMaxBoule = 1200, -- et toute boule non empilee fond au bout de 20 min
        DureeBonhomme = 1800, -- un bonhomme fini reste 30 min
        Pousse = 90,          -- rayon d'action d'un joueur qui pousse
    },
}

-- ---------------------------------------------------------------------------
-- Noel : du 1er decembre au 15 janvier 23 h 59, heure francaise (toute la saison d'hiver)
-- ---------------------------------------------------------------------------
C.Noel = {
    -- Calendrier de l'Avent (1er au 24 decembre, !avent) : une case par jour, le jour meme
    Avent = {
        Actif = true,
        Argent = { 10000, 10000, 15000, 10000, 15000, 20000, 10000, 15000, 10000, 20000, 15000, 20000,
                   10000, 15000, 20000, 15000, 20000, 25000, 15000, 20000, 25000, 20000, 30000, 50000 },
        Suncoins = { [6] = 5, [12] = 5, [18] = 10, [24] = 100 },   -- cases avec des Suncoins en plus
    },

    -- Traineau du Pere Noel : passe en plein centre-ville et lache des cadeaux. Le ciel de la carte
    -- s'arrete a z = 1792 au-dessus du centre : plus haut, rien ne s'affiche.
    Traineau = {
        Actif = true,
        Delai = 1800,         -- un passage toutes les 30 min
        Vitesse = 550,        -- u/s
        Echelle = 1.5,
        Cadeaux = 20,         -- cadeaux qui tombent du traineau a chaque passage
        Duree = 300,          -- un cadeau non ramasse disparait apres 5 min
        Argent = { 2000, 5000 },
        Routes = {
            { Vector(-9500, -4500, 520), Vector(2700, -4500, 520) },      -- l'avenue, entre les immeubles
            { Vector(-1000, -6560, 460), Vector(-10300, -6560, 460) },    -- devant la mairie et la patinoire
            { Vector(-2500, -8000, 560), Vector(-2500, 300, 560) },       -- nord-sud, entre parking et hopital
        },
        Modele = "models/sunseteasy_saisons/traineau.mdl",
        Son = "sunseteasy_saisons/grelots_v2.wav",
    },

    -- Feux d'artifice (heure francaise) : { mois, jour, heure, minute, avis = 5 min avant }
    Feux = {
        Actif = true,
        Seances = {
            { 12, 31, 21, 0, avis = { 12, 31, 20, 55 } },
            { 12, 31, 22, 0, avis = { 12, 31, 21, 55 } },
            { 12, 31, 23, 0, avis = { 12, 31, 22, 55 } },
            { 1, 1, 0, 0, avis = { 12, 31, 23, 55 }, finale = true },
        },
        Duree = 150,          -- secondes par seance (la finale : +50 %)
        Etincelles = { [1] = 40, [2] = 80 },
        -- chacun voit le pas de tir le plus proche. Rien au-dessus du ciel de la carte (1792 au centre,
        -- 2816 au nord) : au-dela les particules ne s'affichent pas
        Sites = {
            { pos = Vector(-3400, -5800, 760), haut = { 400, 720 } },
            { pos = Vector(-1000, 5200, 1100), haut = { 500, 1200 } },
            { pos = Vector(8700, 3300, 1650), haut = { 400, 800 } },
        },
        Annonce = 12,         -- secondes entre l'annonce et la premiere fusee (la nuit tombe)
        AvisDelai = 300,      -- l'avis tombe 5 min avant (compte a rebours a l'ecran)
        ChanceForme = 0.22,   -- part des explosions qui dessinent une forme (cl_feux_formes.lua)
        TailleForme = 3.4,    -- unites par point de forme
        -- BONNE ANNEE 2027 geant, a la fin de la finale (forme "bonne_annee")
        BonneAnnee = { Taille = 9, Duree = 16, Depart = 0.94, Particule = 44 },
    },

    -- Crepuscule pendant les feux d'artifice : fondu sur Fondu secondes, tout est calcule cote client
    Crepuscule = {
        Fondu = 8,
        Ciel = Vector(0.14, 0.13, 0.27),
        Brouillard = { debut = 300, fin = 6500, densite = 0.65, couleur = { 34, 38, 66 } },
        Filtre = {
            ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0.02,
            ["$pp_colour_brightness"] = -0.02, ["$pp_colour_contrast"] = 0.62, ["$pp_colour_colour"] = 0.8,
            ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0.06,
        },
    },

    -- Marche de Noel : carillon doux autour de ce point, chocolat chaud au stand
    Marche = {
        Pos = Vector(-6000, -5660, 8),
        RayonSon = 1100,
        Volume = 0.6,
        Son = "sunseteasy_saisons/carillon.wav",
        Stand = { pos = Vector(-6000, -5930, 8), ang = Angle(0, 90, 0) },
        Prix = 100,           -- argent DarkRP
        Soin = 15,            -- points de vie rendus par chocolat
        Delai = 60,           -- secondes entre deux chocolats pour un joueur
        -- Chalets du marche (les "chalet_marche" a moins de RayonStands de Pos, dans l'ordre de la carte) : un stand
        -- chacun, avec un vendeur derriere le comptoir. Les plats s'achetent avec E, s'affichent en bas a droite de
        -- l'ecran et se mangent au clic gauche (Bouchees fois, Soin reparti sur les bouchees).
        RayonStands = 900,
        Bouchees = 3,
        DelaiBouchee = 1.2,
        Stands = {
            { id = "fondue", nom = "La Fondue Savoyarde", plat = "Fondue au fromage", modele = "models/sunseteasy_saisons/plat_fondue.mdl",
              prix = 150, soin = 30, vendeur = "models/player/group01/male_07.mdl" },
            { id = "raclette", nom = "Chez Raclette", plat = "Raclette et pommes de terre", modele = "models/sunseteasy_saisons/plat_raclette.mdl",
              prix = 150, soin = 30, vendeur = "models/player/group01/female_02.mdl" },
            { id = "meule", nom = "Pates dans la Meule", plat = "Pates dans la meule", modele = "models/sunseteasy_saisons/plat_meule.mdl",
              prix = 200, soin = 35, vendeur = "models/player/group01/male_02.mdl" },
            { id = "tartiflette", nom = "La Tartiflette", plat = "Tartiflette gratinee", modele = "models/sunseteasy_saisons/plat_tartiflette.mdl",
              prix = 150, soin = 30, vendeur = "models/player/group01/female_04.mdl" },
            { id = "crepes", nom = "Crepes & Gaufres", plat = "Crepe au chocolat", modele = "models/sunseteasy_saisons/plat_crepes.mdl",
              prix = 80, soin = 15, vendeur = "models/player/group01/female_01.mdl" },
            { id = "marrons", nom = "Marrons Chauds", plat = "Cornet de marrons chauds", modele = "models/sunseteasy_saisons/plat_marrons.mdl",
              prix = 60, soin = 10, vendeur = "models/player/group01/male_09.mdl" },
            -- stands rigolos : rien a acheter, E fait parler le vendeur
            { id = "pulls", nom = "Les Pulls Moches de Mamie", modele = "models/sunseteasy_saisons/stand_pulls.mdl", sousTitre = "Essayage gratuit !",
              vendeur = "models/player/group01/female_06.mdl", repliques = {
                "Celui-la a un renne qui clignote, il est fait pour toi.",
                "Tricote main ! Enfin... tricote pied, Mamie avait les mains prises.",
                "Taille unique : trop grand pour tout le monde.",
                "Garanti 100 % gratte-gratte.",
                "Le vert caca d'oie, c'est la couleur de l'annee, crois-moi.",
              } },
            { id = "lettres", nom = "Bureau des Lettres au Pere Noel", modele = "models/sunseteasy_saisons/stand_lettres.mdl", sousTitre = "Depose ta lettre ici",
              vendeur = "models/player/group01/male_03.mdl", repliques = {
                "Lettre bien recue ! Le Pere Noel la lira entre deux cheminees.",
                "Une Lamborghini ? Je note... mais t'as ete sage cette annee ?",
                "Ta lettre part par traineau express, livraison le 25 au matin.",
                "Desole, les poneys sont en rupture de stock depuis 1987.",
                "Le Pere Noel a vu ton casier judiciaire. On va voir ce qu'on peut faire.",
              } },
        },
    },

    Bonnet = {
        Modele = "models/sunseteasy_saisons/bonnet.mdl",
        Haut = 3.2, Arriere = 3.4, Echelle = 1,    -- repere de l'attachement "eyes"
    },
}

-- Patinoire (toute la saison d'hiver), grand parking au sud de la rue de la mairie. Les cotes de la glace viennent du modele
-- (build_patinoire.py). Personne n'y entre sans passer par la borne : mur invisible cote code.
C.Patinoire = {
    Actif = true,
    Pos = Vector(-5085, -7525, 0),
    Ang = Angle(0, 180, 0),   -- arche et borne cote rue (nord)
    Modele = "models/sunseteasy_saisons/patinoire_v2.mdl",
    DemiX = 320, DemiY = 380, Rayon = 110,   -- glace : rectangle a coins arrondis
    Glace = 5,                -- hauteur du dessus de la glace
    Bande = 26,               -- un joueur a pied reste a cette distance de la glace
    MurHauteur = 700,         -- au-dessus, plus de mur invisible
    Borne = { modele = "models/sunseteasy_saisons/borne_patinoire.mdl", pos = Vector(-5085, -7109, 0), ang = Angle(0, 90, 0) },
    Entree = Vector(-5085, -7185, 5),
    Sortie = Vector(-5205, -7085, 2),
    Max = 24,                 -- patineurs en meme temps
    DureeMax = 900,           -- secondes sur la glace, ensuite on est raccompagne dehors
    Accel = 340,              -- u/s2
    VitesseMax = 260,
    VitesseSprint = 340,
    Glisse = 0.42,            -- ralentissement naturel par seconde
    Frein = 3.5,              -- ralentissement en s'accroupissant
    Rebond = 0.45,            -- vitesse gardee contre les bandes
    Patin = {
        Modele = "models/sunseteasy_saisons/patin.mdl",
        -- repere de l'os du pied (lu dans m_anm.mdl) : la lame vers le bas, la pointe vers l'avant
        Pos = Vector(-2.2, -3.3, 0),
        AngG = Angle(10.4, -33.5, 89.8), AngD = Angle(-9.5, -33.4, 89.8),
    },
    Son = "sunseteasy_saisons/patin_glisse.wav",
}

-- Grande roue (toute la saison d'hiver), parking de l'hopital. Rien de solide ne bouge : la rotation est
-- une formule du temps, calculee a l'identique par le serveur et les clients (aucun reseau).
C.Roue = {
    Actif = true,
    Pos = Vector(-1700, -5760, 0),
    Yaw = 180,                -- +X du modele (cote plateforme) vers l'ouest, la rue
    Axe = 470,                -- hauteur de l'axe
    Rayon = 380,              -- jante : pivots des nacelles
    Nacelles = 16,
    Tour = 160,               -- secondes par tour
    Distance = 9000,          -- rien n'est dessine au-dela
    ModeleBase = "models/sunseteasy_saisons/grande_roue_base.mdl",
    ModeleRotor = "models/sunseteasy_saisons/grande_roue_rotor.mdl",
    ModeleNacelle = "models/sunseteasy_saisons/grande_roue_nacelle.mdl",
    Skins = 4,
    Portee = 260,             -- on monte en visant une nacelle a moins de cette distance
    RayonNacelle = 50,
    CentreNacelle = 42,       -- centre de la nacelle sous son pivot
    Sieges = {                -- par rapport au pivot, repere de la roue
        Vector(24, 16, -58), Vector(24, -16, -58), Vector(-24, 16, -58), Vector(-24, -16, -58),
    },
    Sortie = Vector(-1830, -5760, 22),
}

-- Course de luge (toute la saison d'hiver), sur le flanc de la montagne des Hauteurs : descente libre, 10
-- portes de slalom. Une porte ratee coute Penalite secondes. Le sol est suivi par une trace (relief de la carte).
C.Luge = {
    Actif = true,
    Stand = {
        Borne = { modele = "models/sunseteasy_saisons/borne_luge.mdl", x = 6679, y = -2700, yaw = 90 },
        Chalet = { modele = "models/sunseteasy_saisons/chalet_marche.mdl", x = 6530, y = -2760, yaw = 90 },
    },
    Modele = "models/sunseteasy_saisons/luge.mdl",
    Porte = "models/sunseteasy_saisons/porte_luge.mdl",
    Arche = "models/sunseteasy_saisons/arche_luge.mdl",
    Depart = Vector(6720, -2880, 1520),
    Arrivee = Vector(9400, -5950, 600),
    Retour = Vector(6740, -2690, 1525),
    Portes = {                -- x, y dans l'ordre de la descente ; hauteur lue au sol
        { 7122, -3021 }, { 7099, -3533 }, { 7533, -3646 }, { 7556, -4117 }, { 8088, -4144 },
        { 8091, -4634 }, { 8520, -4751 }, { 8516, -5246 }, { 9047, -5275 }, { 9076, -5741 },
    },
    Largeur = 130,            -- demi-largeur d'une porte
    Couloir = 700,            -- on ne s'ecarte pas plus de l'axe de la piste
    Compte = 3,               -- secondes de compte a rebours
    Penalite = 2,             -- secondes par porte ratee
    Max = 12,
    DureeMax = 120,
    Gravite = 520,            -- poussee de la pente
    Glisse = 0.3,             -- ralentissement naturel par seconde
    Frein = 2.2,              -- touche arriere
    Poussee = 260,            -- touche avant, a l'arret seulement
    VitessePoussee = 160,
    Virage = 95,              -- degres par seconde
    VitesseMax = 620,
    Siege = 16,               -- origine du joueur au-dessus du sol
    Camera = {                -- vue de 3e personne, automatique sur la luge
        Distance = 130,
        Hauteur = 25,
        Inclinaison = 16,     -- degres vers le bas quand la luge avance
        Suivi = 5,            -- vitesse a laquelle la vue se recale derriere la luge
    },
    Classement = 5,           -- lignes affichees par !luge
}

-- Coin photo de Noel : lettres geantes dos au trottoir dans l'angle sud-est du parking de la mairie, tournees
-- vers le parking ; Pere Noel a droite de la grande roue
C.Photo = {
    Actif = true,
    Lettres = { modele = "models/sunseteasy_saisons/lettres_noel.mdl", pos = Vector(-2935, -6441, 0), ang = Angle(0, 90, 0) },
    PereNoel = {
        modele = "models/sunseteasy_saisons/pere_noel.mdl",
        pos = Vector(-1820, -6140, 0), ang = Angle(0, 170, 0),
        Genoux = Vector(27, 13, 44), GenouxYaw = 20,   -- place du joueur, repere du modele
        Sortie = Vector(130, 0, 2),
        Duree = 9,            -- secondes sur les genoux
        Delai = 5,            -- avant de pouvoir y retourner
        Sons = { "sunseteasy_saisons/hoho_v2.wav", "sunseteasy_saisons/joyeux_noel_v2.wav" },
    },
}

-- Guirlandes lumineuses (periode noel) : posees a l'outil + entre les lampadaires du centre-ville
C.Guirlandes = {
    Distance = 3500,          -- rien n'est dessine au-dela
    Zone = 1536,              -- taille des blocs prepares
    Pas = 36,                 -- ecart entre deux ampoules
    Fleche = 42,              -- creux du fil au milieu
    TailleAmpoule = 3.2,
    HauteurLampadaire = 150,
    EcartLampadaires = { 400, 1500 },
    LongueurMax = 2000,       -- longueur maxi d'une guirlande posee a l'outil
    Couleurs = { { 255, 60, 60 }, { 70, 230, 110 }, { 255, 215, 80 }, { 90, 150, 255 } },
}

-- Spawn : un seul modele pose en permaprop, le serveur lui donne celui de la saison en cours
-- (memes coordonnees et meme collision pour les trois).
C.Spawn = {
    Base = "models/props/sunset/spawn7",   -- reconnait spawn7.mdl et ses variantes
    Defaut = "models/props/sunset/spawn7.mdl",
    automne = "models/props/sunset/spawn7_automne_v3.mdl",
    hiver = "models/sunseteasy_saisons/spawn7_hiver.mdl",
}

-- Tombes nominatives (objet "tombe_nom") : un seul modele, le nom est ecrit en jeu.
-- Chaque tombe prend le nom suivant de la liste, dans l'ordre (tout le monde voit les memes),
-- sauf si un nom a ete tape dans l'outil au moment de la pose. Liste a modifier librement.
C.Tombes = {
    Noms = {
        "Maxime MkProd", "Abdel Pomme", "Thomas Provart", "Mathilde", "Melrose Prince", "Steve Fenrys",
        "Antoine Sky", "Frank Suze", "Antoine Manhart", "Bruno", "Czar", "Derek Hale", "Jean Chaine",
        "Lucas Leroy", "Seigneur Moretti", "Zeno Fenrys",
    },
    -- petite ligne sous le nom (tiree au hasard, fixe par tombe) ; vider la liste pour n'avoir que le nom
    Epitaphes = {
        "Repose en paix",
        "Parti trop tôt",
        "Toujours dans nos cœurs",
        "Victime d'un freekill",
        "Mort d'un freekill",
        "Mort en no fear",
        "AFK pour l'éternité",
        "Déco en pleine prise d'otage",
        "Parti sans payer ses impôts",
        "A voulu négocier avec la police",
        "A joué au héros pendant un braquage",
        "Braquage raté",
        "N'a jamais remboursé la mafia",
        "Carjacking qui a mal tourné",
        "Tombé en panne d'essence",
        "Il avait oublié son permis",
    },
    Annee = "2026",
    Distance = 900,           -- distance d'affichage du texte
}

-- Chasse aux cadeaux (periode noel uniquement) : meme fonctionnement que les citrouilles, en argent.
-- Objectif : trouves tous les cadeaux, le joueur s'arrete la et gagne le bonnet de Noel.
C.ChasseNoel = {
    Actif = true,
    Classe = "sunseteasy_cadeau_chasse",
    Nom = "cadeau", Pluriel = "cadeaux", Tag = "Noël", Commandes = { "!cadeaux", "/cadeaux", "!cadeau" },
    Nombre = 50,
    Suncoins = 0,
    MaxSuncoins = 0,
    Argent = 5000,
    Objectif = 100,           -- cadeaux a trouver pour avoir le bonnet (500 000 au total)
    MaxParJour = 0,
    Reapparition = { 300, 300 },
    MemeEndroit = 1800,
    EcartMin = 900,
    LoinDuTrouveur = 1500,
    Annonce = 900,
    Delai = 1.5,
}

-- Chasse aux citrouilles (periode halloween uniquement)
C.Chasse = {
    Actif = true,
    Classe = "sunseteasy_citrouille_chasse",
    Nom = "citrouille", Pluriel = "citrouilles", Tag = "Halloween", Commandes = { "!citrouilles", "/citrouilles", "!citrouille" },
    Nombre = 50,              -- citrouilles cachees en meme temps sur la carte (parmi ~830 cachettes)
    Suncoins = 1,             -- par citrouille (credit atomique dans sbuy_coins)
    MaxSuncoins = 500,        -- plafond par joueur pour tout Halloween (remis a zero chaque annee)
    Argent = 0,               -- argent DarkRP en plus par citrouille (0 = aucun)
    MaxParJour = 0,           -- limite de citrouilles par joueur et par jour (0 = pas de limite)
    Reapparition = { 300, 300 },     -- une citrouille trouvee reapparait ailleurs 5 min plus tard
    MemeEndroit = 1800,       -- une cachette ou une citrouille vient d'etre trouvee reste vide 30 min
    EcartMin = 900,           -- distance mini entre deux citrouilles cachees (~17 m)
    LoinDuTrouveur = 1500,    -- la suivante n'apparait pas a cote de celui qui vient de trouver
    Annonce = 900,            -- rappel dans le chat toutes les 15 min
    Delai = 1.5,              -- anti-spam de la touche E
}

-- ---------------------------------------------------------------------------
-- Decorations
-- ---------------------------------------------------------------------------
C.Deco = {
    -- SUNSET PERF 24/09/2026 : 2500 (etait 5000) : chaque decoration est un modele client dessine a part
    Rayon = 2500,             -- distance d'affichage des decorations non solides (cote client)
    Auto = true,              -- gerbes de mais aux lampadaires / citrouilles pres des bancs du centre-ville
    Fichier = "sunseteasy_automn/deco_%s.json",   -- %s = nom de la carte (dossier data/)
}
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/sh_loisirs.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Loisirs d'hiver (partage) : patinoire, grande roue, genoux du Pere Noel

    Un joueur "en loisir" a un mode (NW2Int Saisons.Loisir, recu avec sa position : sinon le client
    continue un instant l'ancien deplacement et sa vue saute a la sortie) : son deplacement est
    calcule ici, a l'identique sur le serveur et sur son client, sans physique ni entite qui bouge.
      - patinoire : glisse sur la glace, enferme par les bandes (rectangle a coins arrondis) ;
      - grande roue : colle au siege de sa nacelle, dont la place est une formule du temps ;
      - genoux : assis sur le Pere Noel, le temps de la photo ;
      - luge : glisse sur le relief de la carte (une trace par tick), portes comptees par le serveur.
    Mur invisible de la patinoire : un joueur a pied est repousse hors de la glace. Pas d'entite,
    donc rien n'arrete les balles ni les voitures (les bandes du modele s'en chargent).
]]--

local C = SunsetSaisons.Config
local P, R, PN, L = C.Patinoire, C.Roue, C.Photo.PereNoel, C.Luge

SunsetSaisons.LoisirPatine, SunsetSaisons.LoisirRoue, SunsetSaisons.LoisirGenoux, SunsetSaisons.LoisirLuge = 1, 2, 3, 4
local PATINE, ROUE, GENOUX, LUGE = 1, 2, 3, 4
local VUE_ASSIS = Vector(0, 0, 32)
SunsetSaisons.ArmeLoisir = "sunseteasy_mains_loisir"

function SunsetSaisons:ModeLoisir(pPlayer)
    return pPlayer:GetNW2Int("Saisons.Loisir", 0)
end

-- Distance signee au bord de la glace (negative dessus) et normale vers l'exterieur
function SunsetSaisons:BordPatinoire(x, y)
    local px, py = x - P.Pos.x, y - P.Pos.y
    local qx, qy = math.abs(px) - (P.DemiX - P.Rayon), math.abs(py) - (P.DemiY - P.Rayon)
    local sx, sy = px < 0 and -1 or 1, py < 0 and -1 or 1
    if qx > 0 and qy > 0 then
        local f = math.sqrt(qx * qx + qy * qy)
        return f - P.Rayon, sx * qx / f, sy * qy / f
    end
    if qx > qy then return qx - P.Rayon, sx, 0 end
    return qy - P.Rayon, 0, sy
end

-- ---------------------------------------------------------------------------
-- Grande roue : tout se deduit de CurTime
-- ---------------------------------------------------------------------------
local STEP = 360 / R.Nacelles
local vAxe, aYaw
local function Recalculer()
    vAxe = R.Pos + Vector(0, 0, R.Axe)
    aYaw = Angle(0, R.Yaw, 0)
end
Recalculer()
hook.Add("SunsetSaisons.Placements", "SunsetSaisons:LoisirsSh", Recalculer)   -- roue deplacee a l'outil

function SunsetSaisons:AngleRoue(t)
    return (t % R.Tour) / R.Tour * 360
end

-- Angle de la nacelle i (0 a Nacelles - 1) : 0 = en haut, 180 = en bas
function SunsetSaisons:AngleNacelle(i, t)
    return (self:AngleRoue(t) + i * STEP) % 360
end

function SunsetSaisons:PivotNacelle(i, t)
    return vAxe + Angle(0, R.Yaw, self:AngleNacelle(i, t)):Up() * R.Rayon
end

-- Nacelle visee par le joueur (a portee de bras), nil sinon
function SunsetSaisons:NacelleVisee(pPlayer)
    local vEye = pPlayer:EyePos()
    if vEye:DistToSqr(vAxe) > (R.Rayon + 500) ^ 2 then return end
    local vDir, t, iBest, fBest = pPlayer:GetAimVector(), CurTime(), nil, R.Portee
    for i = 0, R.Nacelles - 1 do
        local vD = self:PivotNacelle(i, t) - vEye
        vD.z = vD.z - R.CentreNacelle
        local fDevant = vD:Dot(vDir)
        if fDevant > 0 and fDevant < fBest and vD:LengthSqr() - fDevant * fDevant < R.RayonNacelle * R.RayonNacelle then
            iBest, fBest = i, fDevant
        end
    end
    return iBest
end

function SunsetSaisons:SiegeRoue(i, iSiege, t)
    local v = R.Sieges[iSiege]
    if not v then return vAxe end
    local vL = Vector(v.x, v.y, v.z)
    vL:Rotate(aYaw)
    return self:PivotNacelle(i, t) + vL
end

-- ---------------------------------------------------------------------------
-- Deplacements
-- ---------------------------------------------------------------------------
local function Patiner(pPlayer, mv)
    local o, v = mv:GetOrigin(), mv:GetVelocity()
    local fBord = SunsetSaisons:BordPatinoire(o.x, o.y)
    if fBord > 200 then return end     -- teleporte par le staff : le serveur le sort du mode
    local dt = FrameTime()
    v.z = 0
    local f, s = mv:GetForwardSpeed(), mv:GetSideSpeed()
    if f ~= 0 or s ~= 0 then
        local a = Angle(0, mv:GetMoveAngles().y, 0)
        local vD = a:Forward() * f + a:Right() * s
        vD:Normalize()
        v:Add(vD * P.Accel * dt)
    end
    v:Mul(math.max(0, 1 - (mv:KeyDown(IN_DUCK) and P.Frein or P.Glisse) * dt))
    local fMax = mv:KeyDown(IN_SPEED) and P.VitesseSprint or P.VitesseMax
    local fV = v:Length()
    if fV > fMax then v:Mul(fMax / fV) end
    o:Add(v * dt)
    o.z = P.Pos.z + P.Glace
    -- bandes : 16 u de marge pour le corps, on rebondit un peu
    local d, nx, ny = SunsetSaisons:BordPatinoire(o.x, o.y)
    if d > -16 then
        o.x = o.x - nx * (d + 16)
        o.y = o.y - ny * (d + 16)
        local fN = v.x * nx + v.y * ny
        if fN > 0 then
            local k = fN * (1 + P.Rebond)
            v.x = v.x - nx * k
            v.y = v.y - ny * k
        end
    end
    mv:SetVelocity(v)
    mv:SetOrigin(o)
    return true
end

local function Attendu(pPlayer, iMode)
    if iMode == ROUE then
        return SunsetSaisons:SiegeRoue(pPlayer:GetNW2Int("Saisons.LoisirA", 0), pPlayer:GetNW2Int("Saisons.LoisirB", 1), CurTime())
    end
    local eNoel = pPlayer:GetNW2Entity("Saisons.LoisirE")
    if IsValid(eNoel) then return eNoel:LocalToWorld(PN.Genoux) end
end

-- Axe de la piste : ligne brisee depart -> portes -> arrivee quand le trace a ete dessine a l'outil
-- (Config.Luge.Axe), sinon la droite depart -> arrivee. Abscisse le long de la descente, ecart lateral.
local tSeg, fLugeLong = {}, 0

function SunsetSaisons:ConstruireAxeLuge()
    local tP = L.Axe or { L.Depart, L.Arrivee }
    tSeg, fLugeLong = {}, 0
    for i = 1, #tP - 1 do
        local a, b = tP[i], tP[i + 1]
        local u = Vector(b.x - a.x, b.y - a.y, 0)
        local f = u:Length()
        if f > 1 then
            u:Mul(1 / f)
            tSeg[#tSeg + 1] = { x = a.x, y = a.y, u = u, v = Vector(-u.y, u.x, 0), long = f, s0 = fLugeLong }
            fLugeLong = fLugeLong + f
        end
    end
    if #tSeg == 0 then        -- trace sans longueur : on garde quelque chose d'utilisable
        tSeg[1] = { x = L.Depart.x, y = L.Depart.y, u = Vector(1, 0, 0), v = Vector(0, 1, 0), long = 1, s0 = 0 }
        fLugeLong = 1
    end
end
SunsetSaisons:ConstruireAxeLuge()

-- abscisse, ecart lateral, puis sens de la descente et cote, sur le troncon le plus proche
function SunsetSaisons:AxeLuge(x, y)
    local gB, sB, lB, dB
    local n = #tSeg
    for i = 1, n do
        local g = tSeg[i]
        local dx, dy = x - g.x, y - g.y
        local s, l = dx * g.u.x + dy * g.u.y, dx * g.v.x + dy * g.v.y
        local c = s
        if i > 1 and c < 0 then c = 0 end           -- avant le depart / apres l'arrivee : on prolonge
        if i < n and c > g.long then c = g.long end
        local d = (s - c) * (s - c) + l * l
        if not dB or d < dB then gB, sB, lB, dB = g, g.s0 + c, l, d end
    end
    return sB, lB, gB.u, gB.v
end

function SunsetSaisons:LongueurLuge()
    return fLugeLong
end

local function Glisser(pPlayer, mv)
    pPlayer.bLoisirAssis = true
    pPlayer:SetCurrentViewOffset(VUE_ASSIS)
    local o, v = mv:GetOrigin(), mv:GetVelocity()
    local dt = FrameTime()
    v.z = 0
    local tr = util.TraceLine({ start = o + Vector(0, 0, 80), endpos = o - Vector(0, 0, 300), mask = MASK_SOLID_BRUSHONLY })
    local vN = tr.Hit and tr.HitNormal or vector_up
    if CurTime() >= pPlayer:GetNW2Float("Saisons.LoisirT", 0) then
        v.x = v.x + vN.x * L.Gravite * dt
        v.y = v.y + vN.y * L.Gravite * dt
        -- gauche / droite : la luge tourne, sans rien ajouter a sa vitesse
        local s = mv:GetSideSpeed()
        if s ~= 0 then
            local a = math.rad((s > 0 and -1 or 1) * L.Virage * dt)
            local c, n = math.cos(a), math.sin(a)
            v.x, v.y = v.x * c - v.y * n, v.x * n + v.y * c
        end
        local f = mv:GetForwardSpeed()
        local fV = v:Length()
        if f < 0 then
            v:Mul(math.max(0, 1 - L.Frein * dt))
        elseif f > 0 and fV < L.VitessePoussee then
            local a = Angle(0, mv:GetMoveAngles().y, 0):Forward()
            v:Add(a * L.Poussee * dt)
        end
        v:Mul(math.max(0, 1 - L.Glisse * dt))
        fV = v:Length()
        if fV > L.VitesseMax then v:Mul(L.VitesseMax / fV) end
    else
        v:Mul(0)
    end
    o.x, o.y = o.x + v.x * dt, o.y + v.y * dt
    -- bords du couloir : on est renvoye vers l'axe
    local fS, fL, vLugeU, vLugeV = SunsetSaisons:AxeLuge(o.x, o.y)
    if math.abs(fL) > L.Couloir then
        local fSens = fL > 0 and 1 or -1
        o.x = o.x - vLugeV.x * (fL - fSens * L.Couloir)
        o.y = o.y - vLugeV.y * (fL - fSens * L.Couloir)
        local fN = (v.x * vLugeV.x + v.y * vLugeV.y) * fSens
        if fN > 0 then
            v.x = v.x - vLugeV.x * fSens * fN * 1.4
            v.y = v.y - vLugeV.y * fSens * fN * 1.4
        end
    end
    if fS < -150 then
        o.x = o.x + vLugeU.x * (-150 - fS)
        o.y = o.y + vLugeU.y * (-150 - fS)
    end
    if tr.Hit then
        local dx, dy = o.x - tr.HitPos.x, o.y - tr.HitPos.y
        o.z = tr.HitPos.z - (vN.x * dx + vN.y * dy) / math.max(vN.z, 0.3) + L.Siege
    end
    mv:SetVelocity(v)
    mv:SetOrigin(o)
    if SERVER then SunsetSaisons:ControleLuge(pPlayer, fS, fL) end
    return true
end

-- Grande roue : les 4 sieges d'une nacelle sont a une largeur de joueur l'un de l'autre. Les joueurs
-- voisins se touchent, le serveur les ecarte, Move les remet au siege : la vue tremble. On les rend
-- traversables le temps du tour, et on remet leur collision une fois descendus et sans personne collee.
-- Meme chose pour l'ombre physique du joueur : en bas, elle frotte la barriere du socle, la physique la
-- repousse et ramene le joueur avec elle, Move le remet au siege : le personnage gigote.
local function OmbrePhysique(pPlayer, bCollision)
    local oPhys = pPlayer:GetPhysicsObject()
    if IsValid(oPhys) and oPhys:IsCollisionEnabled() ~= bCollision then oPhys:EnableCollisions(bCollision) end
end

local function TraverserRoue(pPlayer)
    OmbrePhysique(pPlayer, false)     -- a chaque tick : le moteur peut recreer l'ombre (modele change...)
    if pPlayer.iLoisirCollision then return end
    pPlayer.iLoisirCollision = pPlayer:GetCollisionGroup()
    pPlayer:SetCollisionGroup(COLLISION_GROUP_WEAPON)
end

local function RemettreCollision(pPlayer)
    local t = CurTime()
    if (pPlayer.fLoisirCollision or 0) > t then return end
    pPlayer.fLoisirCollision = t + 0.25
    if pPlayer:Alive() then
        local v = pPlayer:GetPos()
        for _, p in player.Iterator() do
            if p ~= pPlayer and p:Alive() and p:GetPos():DistToSqr(v) < 1600 then return end
        end
    end
    if pPlayer:GetCollisionGroup() == COLLISION_GROUP_WEAPON then pPlayer:SetCollisionGroup(pPlayer.iLoisirCollision) end
    OmbrePhysique(pPlayer, true)
    pPlayer.iLoisirCollision = nil
end

hook.Add("Move", "SunsetSaisons:Loisir", function(pPlayer, mv)
    local iMode = pPlayer:GetNW2Int("Saisons.Loisir", 0)
    if iMode == 0 then
        -- SUNSET PERF 22/12/2026 : lecture directe dans la table du joueur (chaque joueur, chaque tick)
        local tP = pPlayer:GetTable()
        if tP.bLoisirAssis then    -- la vue reprend sa hauteur
            pPlayer.bLoisirAssis = nil
            pPlayer:SetCurrentViewOffset(pPlayer:GetViewOffset())
        end
        if SERVER and tP.iLoisirCollision then RemettreCollision(pPlayer) end
        return
    end
    if iMode == PATINE then return Patiner(pPlayer, mv) end
    if iMode == LUGE then return Glisser(pPlayer, mv) end
    if SERVER and iMode == ROUE then TraverserRoue(pPlayer) end
    local v = Attendu(pPlayer, iMode)
    if not v then return end
    -- le mouvement du moteur ne tourne plus : c'est a nous de baisser la vue
    pPlayer.bLoisirAssis = true
    pPlayer:SetCurrentViewOffset(VUE_ASSIS)
    if SERVER and mv:GetOrigin():DistToSqr(v) > 160000 and (pPlayer.LoisirDepuis or 0) < CurTime() then
        pPlayer.LoisirFin = 0     -- deplace par le staff : le serveur le sort du mode
        return
    end
    mv:SetOrigin(v)
    mv:SetVelocity(vector_origin)
    return true
end)

-- Mur invisible : a pied, on ne franchit pas les bandes, meme en sautant depuis un toit de voiture
local fProchain, bPatinoire = 0, false
-- SUNSET PERF 21/12/2026 : [joueur] = jusqu'a quand on sait qu'il est loin de la glace (plus de 1 000 u : une demi-seconde de
-- repit). Avant : la position de chaque joueur a pied, a chaque commande, meme a l'autre bout de la carte.
local tLoin = setmetatable({}, { __mode = "k" })

hook.Add("FinishMove", "SunsetSaisons:Mur", function(pPlayer, mv)
    local t = CurTime()
    if t > fProchain then
        fProchain = t + 1
        bPatinoire = P.Actif and SunsetSaisons:Saison() == "hiver"
    end
    if not bPatinoire or (tLoin[pPlayer] or 0) > t or pPlayer:GetMoveType() ~= MOVETYPE_WALK then return end
    local o = mv:GetOrigin()
    if o.z > P.MurHauteur or pPlayer:GetNW2Int("Saisons.Loisir", 0) ~= 0 then return end
    local d, nx, ny = SunsetSaisons:BordPatinoire(o.x, o.y)
    if d >= P.Bande then
        if d > P.Bande + 1000 then tLoin[pPlayer] = t + 0.5 end
        return
    end
    o.x = o.x + nx * (P.Bande - d)
    o.y = o.y + ny * (P.Bande - d)
    mv:SetOrigin(o)
    local v = mv:GetVelocity()
    local fN = v.x * nx + v.y * ny
    if fN < 0 then
        v.x = v.x - nx * fN
        v.y = v.y - ny * fN
        mv:SetVelocity(v)
    end
end)

-- ---------------------------------------------------------------------------
-- Animation et armes
-- ---------------------------------------------------------------------------
-- SUNSET PERF 21/12/2026 : pour l'animation et le dessin seulement, un joueur sans loisir (presque tout le monde) n'est
-- reverifie que 4 fois par seconde (avant : a chaque image et pour chaque joueur, trois fois).
local tSansLoisir = setmetatable({}, { __mode = "k" })
function SunsetSaisons:LoisirVu(pPlayer)
    local fNow = RealTime()
    if (tSansLoisir[pPlayer] or 0) > fNow then return 0 end
    local iMode = pPlayer:GetNW2Int("Saisons.Loisir", 0)
    if iMode == 0 then tSansLoisir[pPlayer] = fNow + 0.25 end
    return iMode
end

hook.Add("CalcMainActivity", "SunsetSaisons:Loisir", function(pPlayer, vVel)
    local iMode = SunsetSaisons:LoisirVu(pPlayer)
    if iMode == 0 then return end
    if iMode == PATINE then
        return vVel:Length2DSqr() > 900 and ACT_MP_WALK or ACT_MP_STAND_IDLE, -1
    end
    return ACT_MP_STAND_IDLE, pPlayer:LookupSequence("sit")
end)

hook.Add("PlayerSwitchWeapon", "SunsetSaisons:Loisir", function(pPlayer, _, wNew)
    if pPlayer:GetNW2Int("Saisons.Loisir", 0) == 0 then return end
    if IsValid(wNew) and wNew:GetClass() == SunsetSaisons.ArmeLoisir then return end
    return true
end)

hook.Add("PlayerFootstep", "SunsetSaisons:Loisir", function(pPlayer)
    if pPlayer:GetNW2Int("Saisons.Loisir", 0) ~= 0 then return true end
end)
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/sh_periode.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Periode active (partage)

    Le serveur calcule la periode et la publie dans une GlobalString ; les clients la lisent.
]]--

local C = SunsetSaisons.Config

local function Parse(sDate)
    local j, m = string.match(sDate or "", "^(%d+)%-(%d+)$")
    if not j then return nil end
    return tonumber(m) * 100 + tonumber(j)
end

-- Periode correspondant a une date (table os.date("*t")), nil hors periode
function SunsetSaisons:PeriodeDate(tDate)
    local iNow = tDate.month * 100 + tDate.day
    local sBest
    for _, tP in ipairs(C.Periodes) do
        local iDebut, iFin = Parse(tP.debut), Parse(tP.fin)
        if iDebut and iFin then
            local bDedans
            if iDebut <= iFin then
                bDedans = iNow >= iDebut and iNow <= iFin
            else   -- a cheval sur le nouvel an
                bDedans = iNow >= iDebut or iNow <= iFin
            end
            if bDedans then sBest = tP.id end
        end
    end
    return sBest
end

-- Date et heure francaises (table comme os.date("*t")), quel que soit le fuseau du serveur :
-- heure d'ete du dernier dimanche de mars au dernier dimanche d'octobre, a 1 h UTC.
local function DernierDimanche(iAnnee, iMois)
    local d = os.date("!*t", os.time({ year = iAnnee, month = iMois, day = 31, hour = 12 }))
    return 31 - (d.wday - 1)
end

function SunsetSaisons:Maintenant()
    local t = os.time()
    local u = os.date("!*t", t)
    local iCode = u.month * 10000 + u.day * 100 + u.hour
    local iEte = 30000 + DernierDimanche(u.year, 3) * 100 + 1
    local iHiver = 100000 + DernierDimanche(u.year, 10) * 100 + 1
    return os.date("!*t", t + ((iCode >= iEte and iCode < iHiver) and 7200 or 3600))
end

function SunsetSaisons:PeriodeValide(sId)
    for _, tP in ipairs(C.Periodes) do
        if tP.id == sId then return true end
    end
    return false
end

-- "" hors periode
function SunsetSaisons:Periode()
    return GetGlobalString("SunsetSaisons.Periode", "")
end

function SunsetSaisons:Actif()
    return self:Periode() ~= ""
end

-- Saison du decor : "automne", "hiver" ou nil hors periode
function SunsetSaisons:Saison()
    local sId = self:Periode()
    if sId == "" then return nil end
    for _, tP in ipairs(C.Periodes) do
        if tP.id == sId then return tP.saison end
    end
end

-- Sol enneige ? (resultat d'une trace vers le sol) Herbe, terre, sable et trottoirs.
-- Marche aussi cote serveur, ou les textures de saison n'existent pas : on lit le type du sol.
local tSols = { [MAT_GRASS] = true, [MAT_DIRT] = true, [MAT_SAND] = true, [MAT_SNOW] = true, [MAT_FOLIAGE] = true }

function SunsetSaisons:SurNeige(tr)
    if tr.HitNormal.z < 0.7 then return false end
    if tSols[tr.MatType] then return true end
    local s = string.lower(tr.HitTexture or "")
    return string.find(s, "sidewalk", 1, true) ~= nil or string.find(s, "pavement", 1, true) ~= nil
end

-- Herbe, terre ou neige, sans les trottoirs : le sol ou l'on fabrique une boule avec la touche E.
-- En plus (10/12/2026) :
--  * dehors seulement : le ciel doit etre au-dessus du point vise (pas de boule dans un batiment,
--    meme sur un sol dont le type est mal regle dans la carte) ;
--  * rien sur le trajet du regard : E sur une caisse, un meuble, un PNJ... sert a l'objet, meme
--    quand il n'a pas de collision (modele manquant) et que la trace file jusqu'au sol derriere.
local vCiel = Vector(0, 0, 4000)
local vBoiteMin, vBoiteMax = Vector(-8, -8, -8), Vector(8, 8, 8)
local tIgnores = { gmod_hands = true, predicted_viewmodel = true, viewmodel = true }

function SunsetSaisons:SurHerbe(tr)
    if tr.HitNormal.z < 0.7 or tSols[tr.MatType] ~= true then return false end

    local vSol = tr.HitPos + tr.HitNormal * 4
    local trCiel = util.TraceLine({ start = vSol, endpos = vSol + vCiel, mask = MASK_SOLID_BRUSHONLY })
    if trCiel.Hit and not trCiel.HitSky then return false end

    for _, e in ipairs(ents.FindAlongRay(tr.StartPos, tr.HitPos, vBoiteMin, vBoiteMax)) do
        if IsValid(e) and not e:IsPlayer() and not e:IsWeapon() and not tIgnores[e:GetClass()] then
            local sMdl = e:GetModel()
            if sMdl and string.sub(sMdl, -4) == ".mdl" then return false end
        end
    end

    return true
end

function SunsetSaisons:Carte()
    return self.Cartes[game.GetMap()]
end

function SunsetSaisons:PeutEditer(pPlayer)
    if not IsValid(pPlayer) then return true end   -- console serveur
    if pPlayer:IsSuperAdmin() then return true end
    return C.RangsEdition[string.lower(pPlayer:GetUserGroup() or "")] == true
end

function SunsetSaisons:Log(sFmt, ...)
    MsgC(Color(230, 140, 40), "[Automne] ", color_white, string.format(sFmt, ...) .. "\n")
end
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/sh_placements.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Placement des installations (partage)

    Les installations d'hiver et de Noel (lettres du coin photo, Pere Noel, stand de chocolat,
    patinoire, grande roue, chalet et borne de la luge) se deplacent en jeu avec l'outil
    "Installations de saison" (staff : Config.RangsEdition). Le serveur enregistre les places pour
    la carte (data/sunseteasy_automn/placements_<carte>.json) et les envoie a tout le monde.
    Ici, elles sont ecrites dans la config, que les autres fichiers relisent, avec les points qui
    suivent l'objet (entree / sortie de la patinoire, centre du carillon...), puis le hook
    "SunsetSaisons.Placements" (id de l'objet, nil = tous) fait reposer les installations.
]]--

local C = SunsetSaisons.Config
local P, R, PH, L, MA = C.Patinoire, C.Roue, C.Photo, C.Luge, C.Noel.Marche

local function Copie(v) return Vector(v.x, v.y, v.z) end

-- Point vOrig accroche a un objet passe de (vA0, fY0) a (vA, fY)
local function Suivre(vOrig, vA0, fY0, vA, fY)
    local v = vOrig - vA0
    v:Rotate(Angle(0, fY - fY0, 0))
    return vA + v
end

-- Places d'origine (config), gardees au lua refresh tant que la config est la meme
local O = SunsetSaisons._tPlacementsOrig
if not O or O.cfg ~= C then
    O = {
        cfg = C,
        lettres = { Copie(PH.Lettres.pos), PH.Lettres.ang.y },
        perenoel = { Copie(PH.PereNoel.pos), PH.PereNoel.ang.y },
        chocolat = { Copie(MA.Stand.pos), MA.Stand.ang.y, Copie(MA.Pos) },
        patinoire = { Copie(P.Pos), P.Ang.y, Copie(P.Borne.pos), P.Borne.ang.y, Copie(P.Entree), Copie(P.Sortie), P.DemiX, P.DemiY },
        roue = { Copie(R.Pos), R.Yaw, Copie(R.Sortie) },
        chalet = { Vector(L.Stand.Chalet.x, L.Stand.Chalet.y, 0), L.Stand.Chalet.yaw },
        borneluge = { Vector(L.Stand.Borne.x, L.Stand.Borne.y, 0), L.Stand.Borne.yaw, Copie(L.Retour) },
    }
    SunsetSaisons._tPlacementsOrig = O
end
-- traces d'origine : routes du traineau, depart / portes / arrivee de la luge
local T = C.Noel.Traineau
if not O.traineau then
    O.traineau = {}
    for i, tR in ipairs(T.Routes) do
        O.traineau[i] = {}
        for j, v in ipairs(tR) do O.traineau[i][j] = Copie(v) end
    end
end
if not O.luge then O.luge = { Copie(L.Depart), Copie(L.Arrivee), table.Copy(L.Portes) } end

-- Traces dessines a l'outil : t.traineau = { route = { {x, y, z}, ... }, ... }, t.luge = { {x, y, z}, ... }
SunsetSaisons.TRACE_ROUTES, SunsetSaisons.TRACE_POINTS = 15, 40

local function Points(t)
    local r = {}
    if not istable(t) then return r end
    for _, p in ipairs(t) do
        if istable(p) and tonumber(p[1]) and tonumber(p[2]) and tonumber(p[3]) then
            r[#r + 1] = Vector(tonumber(p[1]), tonumber(p[2]), tonumber(p[3]))
        end
    end
    return r
end

local function AppliquerTraces(t)
    local tRoutes = {}
    if istable(t.traineau) then
        for _, tR in ipairs(t.traineau) do
            local r = Points(tR)
            if #r >= 2 then tRoutes[#tRoutes + 1] = r end
        end
    end
    if #tRoutes == 0 then
        for i, tR in ipairs(O.traineau) do
            tRoutes[i] = {}
            for j, v in ipairs(tR) do tRoutes[i][j] = Copie(v) end
        end
    end
    T.Routes = tRoutes

    local r = Points(t.luge)
    if #r >= 2 then
        L.Depart, L.Arrivee = Copie(r[1]), Copie(r[#r])
        L.Portes = {}
        for i = 2, #r - 1 do L.Portes[#L.Portes + 1] = { r[i].x, r[i].y } end
        L.Axe = r
    else
        L.Depart, L.Arrivee, L.Portes = Copie(O.luge[1]), Copie(O.luge[2]), table.Copy(O.luge[3])
        L.Axe = nil
    end
    -- au premier chargement sh_loisirs n'est pas encore lu : il construit l'axe lui-meme
    if SunsetSaisons.ConstruireAxeLuge then SunsetSaisons:ConstruireAxeLuge() end
end

-- Objets deplacables. lire() : place actuelle ; ecrire(v, a, o, bDefaut) ; sol : hauteur lue sur le
-- relief par le serveur (luge) ; pas : lacet par crans (la patinoire reste alignee sur les axes,
-- ses bandes sont un rectangle droit) ; fantome : modeles { modele, decalage local, lacet local }
local tObjets = {
    { id = "lettres", nom = "Lettres « Noël » (coin photo)",
      lire = function() return PH.Lettres.pos, PH.Lettres.ang.y end,
      ecrire = function(v, a) PH.Lettres.pos, PH.Lettres.ang = v, Angle(0, a, 0) end,
      fantome = function() return { { PH.Lettres.modele } } end },
    { id = "perenoel", nom = "Père Noël (coin photo)",
      lire = function() return PH.PereNoel.pos, PH.PereNoel.ang.y end,
      ecrire = function(v, a) PH.PereNoel.pos, PH.PereNoel.ang = v, Angle(0, a, 0) end,
      fantome = function() return { { PH.PereNoel.modele } } end },
    { id = "chocolat", nom = "Stand de chocolat chaud",
      lire = function() return MA.Stand.pos, MA.Stand.ang.y end,
      ecrire = function(v, a, o)
          MA.Stand.pos, MA.Stand.ang = v, Angle(0, a, 0)
          MA.Pos = Suivre(o[3], o[1], o[2], v, a)          -- centre du carillon
      end,
      fantome = function() return { { "models/sunseteasy_saisons/stand_chocolat.mdl" } } end },
    { id = "patinoire", nom = "Patinoire (et sa borne)", pas = 90,
      lire = function() return P.Pos, P.Ang.y end,
      ecrire = function(v, a, o)
          P.Pos, P.Ang = v, Angle(0, a, 0)
          P.Borne.pos = Suivre(o[3], o[1], o[2], v, a)
          P.Borne.ang = Angle(0, o[4] + a - o[2], 0)
          P.Entree = Suivre(o[5], o[1], o[2], v, a)
          P.Sortie = Suivre(o[6], o[1], o[2], v, a)
          local bTourne = math.Round((a - o[2]) / 90) % 2 == 1
          P.DemiX, P.DemiY = bTourne and o[8] or o[7], bTourne and o[7] or o[8]
      end,
      fantome = function()
          local o = O.patinoire
          local vB = o[3] - o[1]
          vB:Rotate(Angle(0, -o[2], 0))
          return { { P.Modele }, { P.Borne.modele, vB, o[4] - o[2] } }
      end },
    { id = "roue", nom = "Grande roue",
      lire = function() return R.Pos, R.Yaw end,
      ecrire = function(v, a, o)
          R.Pos, R.Yaw = v, a
          R.Sortie = Suivre(o[3], o[1], o[2], v, a)
      end,
      fantome = function() return { { R.ModeleBase }, { R.ModeleRotor, Vector(0, 0, R.Axe) } } end },
    { id = "chalet", nom = "Chalet de la luge", sol = true,
      lire = function() return Vector(L.Stand.Chalet.x, L.Stand.Chalet.y, 0), L.Stand.Chalet.yaw end,
      ecrire = function(v, a) L.Stand.Chalet.x, L.Stand.Chalet.y, L.Stand.Chalet.yaw = v.x, v.y, a end,
      fantome = function() return { { L.Stand.Chalet.modele } } end },
    { id = "borneluge", nom = "Borne de la luge", sol = true,
      lire = function() return Vector(L.Stand.Borne.x, L.Stand.Borne.y, 0), L.Stand.Borne.yaw end,
      ecrire = function(v, a, o, bDefaut)
          L.Stand.Borne.x, L.Stand.Borne.y, L.Stand.Borne.yaw = v.x, v.y, a
          if bDefaut then
              L.Retour = Copie(o[3])
          else
              L.Retour = Suivre(o[3], o[1], o[2], v, a)       -- retour au pied de la borne
              L.Retour.z = v.z + 8
          end
      end,
      fantome = function() return { { L.Stand.Borne.modele } } end },
}
local tParId = {}
for i, t in ipairs(tObjets) do tParId[t.id] = t end
SunsetSaisons.PlacementsListe = tObjets
SunsetSaisons.tPlacements = SunsetSaisons.tPlacements or {}

function SunsetSaisons:ObjetPlacement(sId) return tParId[sId] end

-- Lacet ramene aux crans de l'objet
function SunsetSaisons:LacetPlacement(sId, a)
    local t = tParId[sId]
    if t and t.pas then a = math.Round(a / t.pas) * t.pas end
    return math.NormalizeAngle(a)
end

-- t = { [id] = { x, y, z, a } } : les objets absents reviennent a leur place d'origine
function SunsetSaisons:AppliquerPlacements(t, sId)
    self.tPlacements = t
    for _, d in ipairs(tObjets) do
        local o, p = O[d.id], t[d.id]
        if istable(p) and tonumber(p[4]) then
            d.ecrire(Vector(p[1], p[2], p[3]), self:LacetPlacement(d.id, p[4]), o, false)
        else
            d.ecrire(Copie(o[1]), o[2], o, true)
        end
    end
    AppliquerTraces(t)
    hook.Run("SunsetSaisons.Placements", sId)
end

if SERVER then
    util.AddNetworkString("SunsetSaisons:Placements")
    util.AddNetworkString("SunsetSaisons:PlacementsPret")
    util.AddNetworkString("SunsetSaisons:PlacementsReinit")

    local function Fichier()
        return "sunseteasy_automn/placements_" .. game.GetMap() .. ".json"
    end

    local function Envoyer(pCible)
        net.Start("SunsetSaisons:Placements")
        net.WriteString(util.TableToJSON(SunsetSaisons.tPlacements))
        if pCible then net.Send(pCible) else net.Broadcast() end
    end

    local function Changer(t, sId)
        file.CreateDir("sunseteasy_automn")
        file.Write(Fichier(), util.TableToJSON(t))
        SunsetSaisons:AppliquerPlacements(t, sId)
        Envoyer()
    end

    function SunsetSaisons:Placer(sId, v, a)
        if not tParId[sId] then return false end
        local t = table.Copy(self.tPlacements)
        t[sId] = { math.Round(v.x, 1), math.Round(v.y, 1), math.Round(v.z, 1), math.Round(self:LacetPlacement(sId, a), 1) }
        Changer(t, sId)
        self:Log("placement : %s en %d %d %d, lacet %d", sId, math.Round(v.x), math.Round(v.y), math.Round(v.z), math.Round(a))
        return true
    end

    -- sId vide : tout revient a la config
    function SunsetSaisons:ReinitPlacement(sId)
        local t = {}
        if sId ~= "" then
            t = table.Copy(self.tPlacements)
            t[sId] = nil
        else      -- les traces ont leurs propres boutons
            t.traineau, t.luge = self.tPlacements.traineau, self.tPlacements.luge
        end
        Changer(t, sId ~= "" and sId or nil)
    end

    -- Traces : sTrace = "traineau" (iRoute = numero de route, #routes + 1 = nouvelle) ou "luge"
    local function Liste(t, sTrace, iRoute)
        if sTrace == "luge" then
            t.luge = istable(t.luge) and t.luge or {}
            return t.luge
        end
        t.traineau = istable(t.traineau) and t.traineau or {}
        iRoute = math.Clamp(math.floor(tonumber(iRoute) or 1), 1, math.min(#t.traineau + 1, SunsetSaisons.TRACE_ROUTES))
        t.traineau[iRoute] = istable(t.traineau[iRoute]) and t.traineau[iRoute] or {}
        return t.traineau[iRoute], iRoute
    end

    function SunsetSaisons:AjouterPoint(sTrace, iRoute, v)
        if sTrace ~= "traineau" and sTrace ~= "luge" then return false end
        local t = table.Copy(self.tPlacements)
        local l, i = Liste(t, sTrace, iRoute)
        if #l >= SunsetSaisons.TRACE_POINTS then return false, "Maximum " .. SunsetSaisons.TRACE_POINTS .. " points." end
        l[#l + 1] = { math.Round(v.x, 1), math.Round(v.y, 1), math.Round(v.z, 1) }
        Changer(t, sTrace)
        return true, #l, i
    end

    function SunsetSaisons:RetirerPoint(sTrace, iRoute)
        if sTrace ~= "traineau" and sTrace ~= "luge" then return false end
        local t = table.Copy(self.tPlacements)
        local l, i = Liste(t, sTrace, iRoute)
        if #l == 0 then return false end
        l[#l] = nil
        if sTrace == "traineau" and #l == 0 then table.remove(t.traineau, i) end
        Changer(t, sTrace)
        return true, #l
    end

    util.AddNetworkString("SunsetSaisons:Trace")
    net.Receive("SunsetSaisons:Trace", function(_, pPlayer)
        if not SunsetSaisons:PeutEditer(pPlayer) then return end
        local sAction, sTrace, iRoute = net.ReadString(), net.ReadString(), net.ReadUInt(5)
        if sTrace ~= "traineau" and sTrace ~= "luge" then return end
        local t = table.Copy(SunsetSaisons.tPlacements)
        local sMsg
        if sAction == "reinit" then
            t[sTrace] = nil
            sMsg = sTrace == "luge" and "Course de luge : retour au tracé d'origine." or "Traîneau : retour aux routes d'origine."
        elseif sAction == "vider" and sTrace == "luge" then
            t.luge = {}
            sMsg = "Tracé de la luge effacé : clique au départ, puis sur chaque porte, puis à l'arrivée. Tant qu'il y a moins de 2 points, la course garde le tracé d'origine."
        elseif sAction == "supprimer" and sTrace == "traineau" and istable(t.traineau) and t.traineau[iRoute] then
            table.remove(t.traineau, iRoute)
            sMsg = "Route " .. iRoute .. " du traîneau supprimée."
        else
            return
        end
        Changer(t, sTrace)
        SunsetSaisons:Log("trace : %s %s (%s)", sAction, sTrace, pPlayer:Nick())
        pPlayer:ChatPrint(sMsg)
    end)

    net.Receive("SunsetSaisons:PlacementsReinit", function(_, pPlayer)
        if not SunsetSaisons:PeutEditer(pPlayer) then return end
        local sId = net.ReadString()
        if sId ~= "" and not tParId[sId] then return end
        SunsetSaisons:ReinitPlacement(sId)
        pPlayer:ChatPrint(sId == "" and "Toutes les installations sont revenues à leur place d'origine." or
            (tParId[sId].nom .. " : revenu(e) à sa place d'origine."))
    end)

    local tPret = {}
    net.Receive("SunsetSaisons:PlacementsPret", function(_, pPlayer)
        if tPret[pPlayer] then return end
        tPret[pPlayer] = true
        Envoyer(pPlayer)
    end)
    hook.Add("PlayerDisconnected", "SunsetSaisons:Placements", function(pPlayer) tPret[pPlayer] = nil end)

    -- au chargement, avant les loisirs qui lisent la config
    local s = file.Read(Fichier(), "DATA")
    local t = s and util.JSONToTable(s)
    SunsetSaisons:AppliquerPlacements(istable(t) and t or {})
else
    net.Receive("SunsetSaisons:Placements", function()
        local t = util.JSONToTable(net.ReadString())
        if istable(t) then SunsetSaisons:AppliquerPlacements(t) end
    end)

    hook.Add("InitPostEntity", "SunsetSaisons:Placements", function()
        timer.Simple(3, function()
            net.Start("SunsetSaisons:PlacementsPret")
            net.SendToServer()
        end)
    end)
end
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/sh_props.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Catalogue du pack de props (modeles faits maison, signes Sunset EasyRP) et kits de l'outil

    solide = true : entite serveur (on ne passe pas au travers) ;
    solide = false : modele client (aucun cout reseau, affiche selon la distance).
]]--

local PATH = "models/sunseteasy_automn/"

SunsetSaisons.Props = {
    citrouille     = { nom = "Citrouille",         modele = PATH .. "citrouille_v2.mdl",  skins = 4, solide = false, echelle = { 0.6, 1.8 } },
    botte_paille   = { nom = "Botte de paille",    modele = PATH .. "botte_paille.mdl",   skins = 1, solide = true,  echelle = { 1, 1 } },
    tas_feuilles   = { nom = "Tas de feuilles",    modele = PATH .. "tas_feuilles.mdl",   skins = 1, solide = false, echelle = { 0.5, 1.4 }, bruisse = 32 },
    bottes_mais    = { nom = "Gerbe de maïs",      modele = PATH .. "bottes_mais.mdl",    skins = 1, solide = false, echelle = { 0.8, 1.2 } },
    cagette_pommes = { nom = "Cagette de pommes",  modele = PATH .. "cagette_pommes.mdl", skins = 1, solide = true,  echelle = { 1, 1 } },
    chrysantheme   = { nom = "Chrysanthèmes",      modele = PATH .. "chrysantheme.mdl",   skins = 3, solide = false, echelle = { 0.8, 1.4 } },
    epouvantail    = { nom = "Épouvantail",        modele = PATH .. "epouvantail.mdl",    skins = 1, solide = true,  echelle = { 1, 1 } },
    rateau         = { nom = "Râteau",             modele = PATH .. "rateau_v2.mdl",      skins = 1, solide = false, echelle = { 1, 1 } },
}

-- Pack Halloween (halloween = true : visible seulement pendant la periode halloween)
-- lueur : halo dessine cote client ; flotte : hauteur de vol (fantome) ; mur : se pose sur une paroi
local tHalloween = {
    citrouille_sculptee = { nom = "Citrouille sculptée",  modele = PATH .. "citrouille_halloween_v2.mdl", skins = 3, solide = false, echelle = { 0.6, 1.8 }, lueur = "citrouille" },
    pierre_tombale      = { nom = "Pierre tombale",       modele = PATH .. "pierre_tombale.mdl",       skins = 3, solide = true,  echelle = { 1, 1 } },
    tombe_nom           = { nom = "Tombe avec un nom",    modele = PATH .. "pierre_tombale.mdl",       skins = 1, solide = true,  echelle = { 1, 1 }, nomme = true, skinfixe = 3 },
    croix_tombale       = { nom = "Croix de tombe",       modele = PATH .. "croix_tombale_v2.mdl",     skins = 1, solide = true,  echelle = { 1, 1 } },
    squelette_terre     = { nom = "Squelette qui sort de terre", modele = PATH .. "squelette_terre_v2.mdl", skins = 1, solide = false, echelle = { 0.8, 1.3 } },
    chaudron            = { nom = "Chaudron de sorcière", modele = PATH .. "chaudron_v2.mdl",          skins = 1, solide = true,  echelle = { 1, 1 }, lueur = "chaudron" },
    lanterne            = { nom = "Lanterne",             modele = PATH .. "lanterne_v2.mdl",          skins = 1, solide = false, echelle = { 0.8, 1.6 }, lueur = "lanterne" },
    fantome             = { nom = "Fantôme",              modele = PATH .. "fantome.mdl",              skins = 1, solide = false, echelle = { 0.8, 1.4 }, lueur = "fantome", flotte = 20 },
    toile_araignee      = { nom = "Toile d'araignée",     modele = PATH .. "toile_araignee.mdl",       skins = 1, solide = false, echelle = { 0.6, 1.6 }, mur = true },
}
for sId, t in pairs(tHalloween) do
    t.halloween = true
    SunsetSaisons.Props[sId] = t
end

SunsetSaisons.OrdreProps = { "citrouille", "botte_paille", "tas_feuilles", "bottes_mais", "cagette_pommes",
                            "chrysantheme", "epouvantail", "rateau" }
SunsetSaisons.OrdrePropsHalloween = { "citrouille_sculptee", "tombe_nom", "pierre_tombale", "croix_tombale", "squelette_terre",
                                     "chaudron", "lanterne", "fantome", "toile_araignee" }

-- Pack d'hiver (saison = "hiver") ; noel = true : seulement pendant la periode noel
local PATH_H = "models/sunseteasy_saisons/"
local tHiver = {
    sapin          = { nom = "Sapin",            modele = PATH_H .. "sapin_v2.mdl",       skins = 2, solide = true,  echelle = { 1, 1 } },
    bonhomme_deco  = { nom = "Bonhomme de neige", modele = PATH_H .. "bonhomme_neige.mdl", skins = 1, solide = true, echelle = { 1, 1 } },
    sapin_geant    = { nom = "Sapin géant",      modele = PATH_H .. "sapin_geant.mdl",   skins = 1, solide = true,  echelle = { 1, 1 }, noel = true },
    cadeau_deco    = { nom = "Cadeau",           modele = PATH_H .. "cadeau.mdl",        skins = 4, solide = false, echelle = { 0.7, 1.6 }, noel = true },
    couronne       = { nom = "Couronne",         modele = PATH_H .. "couronne.mdl",      skins = 1, solide = false, echelle = { 0.7, 1.4 }, mur = true, noel = true },
    sucre_orge     = { nom = "Sucre d'orge",     modele = PATH_H .. "sucre_orge_v2.mdl",  skins = 1, solide = false, echelle = { 0.7, 2 }, noel = true },
    lumiere_etoile = { nom = "Décor lumineux : étoile", modele = PATH_H .. "lumiere_etoile.mdl", skins = 1, solide = false, echelle = { 0.7, 1.4 }, mur = true, noel = true },
    lumiere_flocon = { nom = "Décor lumineux : flocon", modele = PATH_H .. "lumiere_flocon.mdl", skins = 1, solide = false, echelle = { 0.7, 1.4 }, mur = true, noel = true },
    lumiere_boule  = { nom = "Décor lumineux : boule",  modele = PATH_H .. "lumiere_boule.mdl",  skins = 1, solide = false, echelle = { 0.7, 1.4 }, mur = true, noel = true },
    lumiere_sucre  = { nom = "Décor lumineux : sucre d'orge", modele = PATH_H .. "lumiere_sucre.mdl", skins = 1, solide = false, echelle = { 0.7, 1.4 }, mur = true, noel = true },
    lumiere_comete = { nom = "Décor lumineux : comète", modele = PATH_H .. "lumiere_comete.mdl", skins = 1, solide = false, echelle = { 0.7, 1.4 }, mur = true, noel = true },
    chalet         = { nom = "Chalet de marché", modele = PATH_H .. "chalet_marche.mdl", skins = 3, solide = true,  echelle = { 1, 1 }, noel = true },
}
for sId, t in pairs(tHiver) do
    t.saison = "hiver"
    SunsetSaisons.Props[sId] = t
end
SunsetSaisons.OrdrePropsHiver = { "sapin", "bonhomme_deco", "sapin_geant", "chalet", "cadeau_deco", "couronne", "sucre_orge",
    "lumiere_etoile", "lumiere_flocon", "lumiere_boule", "lumiere_sucre", "lumiere_comete" }

-- modele -> identifiant (pour reconnaitre les entites serveur cote client)
SunsetSaisons.PropParModele = {}
for sId, t in pairs(SunsetSaisons.Props) do
    if not t.nomme then SunsetSaisons.PropParModele[t.modele] = sId end
end

-- Tombes nominatives : nom et epitaphe de chaque tombe d'une liste de decorations (dans l'ordre
-- de la liste, identique cote serveur et cote client). Renvoie [id] = { nom, epitaphe }.
function SunsetSaisons:NomsTombes(tListe, sCleId)
    local T = self.Config.Tombes
    local tOut, iRang = {}, 0
    for _, e in ipairs(tListe) do
        if e.p == "tombe_nom" then
            iRang = iRang + 1
            local id = e[sCleId or "i"]
            local sNom = (isstring(e.t) and e.t ~= "") and e.t or (#T.Noms > 0 and T.Noms[(iRang - 1) % #T.Noms + 1] or "")
            local sEpi = ""
            if #T.Epitaphes > 0 then
                local x = math.sin((id or iRang) * 3.7137 + 11.3) * 43758.5453
                sEpi = T.Epitaphes[math.floor((x - math.floor(x)) * #T.Epitaphes) + 1]
            end
            tOut[id] = { sNom, sEpi }
        end
    end
    return tOut
end

-- Un objet n'est visible que pendant sa saison (automne par defaut) ; un objet Halloween ou Noel,
-- seulement pendant cette periode
function SunsetSaisons:PropVisible(sProp)
    local t = self.Props[sProp]
    if t == nil or (t.saison or "automne") ~= self:Saison() then return false end
    if t.halloween then return self:Periode() == "halloween" end
    if t.noel then return self:Periode() == "noel" end
    return true
end

-- Pendant Halloween, une partie des citrouilles d'automne devient des citrouilles sculptees
-- (tirage fixe par decoration : tout le monde voit les memes)
function SunsetSaisons:Sculptee(iGraine)
    local x = math.sin(iGraine * 12.9898 + 78.233) * 43758.5453
    return (x - math.floor(x)) < self.Config.Halloween.Sculptees
end

-- Modele, skin et objet effectifs d'une decoration (tient compte de la periode)
function SunsetSaisons:ModeleDeco(sProp, iGraine, iSkin)
    local t = self.Props[sProp]
    if sProp == "citrouille" and self:Periode() == "halloween" and self:Sculptee(iGraine or 0) then
        return self.Props.citrouille_sculptee.modele, (iSkin or 0) % 3, "citrouille_sculptee"
    end
    return t.modele, t.skinfixe or iSkin or 0, sProp
end

-- Kits : { objet, dx, dy, lacet, echelle, skin, empile }
-- dx / dy relatifs au point vise (dx = vers le joueur), empile = hauteur au-dessus du sol
SunsetSaisons.Kits = {
    { id = "recolte", nom = "Coin récolte", items = {
        { "botte_paille", 0, -12, 0 }, { "botte_paille", 0, 12, 0 }, { "botte_paille", 0, 0, 90, 1, 0, 18 },
        { "citrouille", 0, 4, 20, 1, 0, 36 }, { "citrouille", 45, -30, 10, 1.3, 0 }, { "citrouille", 55, 12, 70, 0.9, 1 },
        { "citrouille", 38, 44, 130, 0.8, 2 }, { "bottes_mais", -38, -48, 0 }, { "bottes_mais", -32, 52, 60 },
        { "cagette_pommes", 34, -66, -20 },
    } },
    { id = "epouvantail", nom = "Épouvantail et citrouilles", items = {
        { "epouvantail", 0, 0, 0 }, { "citrouille", 40, -26, 30, 1.2, 0 }, { "citrouille", 36, 30, 100, 0.9, 1 },
        { "citrouille", 62, 4, 200, 0.7, 2 }, { "botte_paille", -12, -52, 80 },
    } },
    { id = "citrouilles", nom = "Tas de citrouilles", items = {
        { "citrouille", 0, 0, 0, 1.5, 0 }, { "citrouille", 26, 15, 60, 1.0, 1 }, { "citrouille", 22, -19, 120, 0.8, 2 },
        { "citrouille", -17, 24, 200, 0.9, 0 }, { "citrouille", -22, -15, 280, 0.7, 3 },
    } },
    { id = "perron", nom = "Perron fleuri", items = {
        { "chrysantheme", 0, -30, 0, 1.1, 0 }, { "chrysantheme", 0, 30, 60, 1.1, 1 },
        { "citrouille", 24, -50, 20, 1.1, 0 }, { "citrouille", 24, 50, 160, 1.0, 2 },
    } },
    { id = "feuilles", nom = "Tas de feuilles et râteau", items = {
        { "tas_feuilles", 0, 0, 0, 1, 0 }, { "rateau", 22, 46, 200 },
    } },
    -- Halloween
    { id = "cimetiere", nom = "Petit cimetière", halloween = true, items = {
        { "tombe_nom", 0, -70, 0 }, { "tombe_nom", -6, 0, 6 }, { "tombe_nom", 0, 70, -5 },
        { "croix_tombale", -90, -35, 8 }, { "squelette_terre", -80, 55, -25 }, { "lanterne", 30, -110, 20 },
        { "lanterne", 30, 110, -20 }, { "fantome", -40, 0, 0 },
    } },
    { id = "sorciere", nom = "Coin de la sorcière", halloween = true, items = {
        { "chaudron", 0, 0, 0 }, { "citrouille_sculptee", 34, -30, -40, 1.1, 0 }, { "citrouille_sculptee", 36, 28, 40, 1.0, 1 },
        { "citrouille_sculptee", -30, 36, 130, 0.8, 2 }, { "lanterne", 10, -52, 0 }, { "lanterne", 10, 52, 0 },
    } },
    { id = "sculptees", nom = "Tas de citrouilles sculptées", halloween = true, items = {
        { "citrouille_sculptee", 0, 0, 0, 1.4, 0 }, { "citrouille_sculptee", 24, 16, 30, 1.0, 1 },
        { "citrouille_sculptee", 20, -20, -30, 0.85, 2 }, { "citrouille", -18, 22, 200, 0.9, 0 }, { "citrouille", -22, -16, 280, 0.7, 3 },
    } },
}

for _, t in ipairs({
    { id = "noel_cadeaux", nom = "Pied de sapin", saison = "hiver", items = {
        { "sapin", 0, 0, 0, 1, 1 }, { "cadeau_deco", 42, -24, 20, 1.2, 0 }, { "cadeau_deco", 48, 18, 70, 1, 1 },
        { "cadeau_deco", 30, 42, 130, 0.8, 2 }, { "cadeau_deco", -34, -40, 200, 1.1, 3 },
    } },
    { id = "noel_entree", nom = "Entrée de Noël", saison = "hiver", items = {
        { "sucre_orge", 0, -60, 0 }, { "sucre_orge", 0, 60, 0 }, { "sapin", -10, -110, 0, 1, 1 }, { "sapin", -10, 110, 0, 1, 1 },
    } },
}) do
    SunsetSaisons.Kits[#SunsetSaisons.Kits + 1] = t
end

function SunsetSaisons:Kit(sId)
    for _, tKit in ipairs(self.Kits) do
        if tKit.id == sId then return tKit end
    end
end
]=])
A("addons/sunseteasy_slogs/lua/","slogs/cl_combat.lua",[=[
--[[
    Sunset Logs - scène 3D rejouable d'un combat (client)

    La scène est rejouée dans la vraie map : une vue (render.RenderView) dans un panel, des modèles
    de joueurs posés côté client (personne d'autre ne les voit), animés d'après les positions
    enregistrées 4 fois par seconde, depuis CFG.Avant secondes avant le premier dégât.
    Pendant le rendu, les VRAIS joueurs (et leurs armes, leurs corps) sont cachés : on ne voit que
    le combat enregistré. On y voit :
      - chaque joueur à sa place, son arme, accroupi / en véhicule / mort, avec son nom au-dessus ;
      - chaque tir (trait de la couleur du tireur, l'impact est retrouvé ici contre la map) ;
      - chaque dégât (trait rouge, impact, « -34 tête » au-dessus de la victime) ;
      - chaque mort : le corps reste couché en rouge, le tir mortel reste tracé en rouge ;
      - la trace des déplacements, les témoins (joueurs proches, en gris).

    Deux interfaces s'en servent :
      - le panneau DHTML (cl_menu_html.lua) : le HTML dessine les commandes, ce fichier la vue 3D ;
      - le panneau Lua des clients 32 bits (Z.Ouvrir, plus bas).
]]

SLogs = SLogs or {}
local S = SLogs
local U = S.UI
local C = U.C
S.Scene = S.Scene or {}
local Z = S.Scene

local E_PAS, T_PAS, P_PAS = 16, 7, 8
local floor, max, min, band = math.floor, math.max, math.min, bit.band
local PALETTE = {
    Color(255, 93, 108), Color(90, 165, 255), Color(255, 196, 70), Color(110, 225, 140), Color(196, 130, 255),
    Color(255, 140, 200), Color(90, 220, 220), Color(255, 150, 80), Color(200, 220, 120), Color(230, 230, 240),
}
Z.PALETTE = PALETTE

-- ==========================================================================
-- Réception (morceaux compressés)
-- ==========================================================================
local tMorceaux = {}
net.Receive("SLogs.CombatData", function()
    local id = net.ReadUInt(32)
    local i, n = net.ReadUInt(8), net.ReadUInt(8)
    local s = net.ReadData(net.ReadUInt(32))
    local t = tMorceaux[id]
    if not t then t = { n = n, parts = {}, recu = 0 } tMorceaux[id] = t end
    if not t.parts[i] then t.parts[i] = s t.recu = t.recu + 1 end
    if t.recu < t.n then return end
    tMorceaux[id] = nil
    local sJson = util.Decompress(table.concat(t.parts))
    local d = sJson and util.JSONToTable(sJson)
    if Z.Recu then Z.Recu(id, d) end
end)

-- ==========================================================================
-- Préparation des données
-- ==========================================================================
local function Preparer(d)
    local sc = { j = d.j or {}, a = d.a or {}, w = d.w or {}, map = d.map, t0 = d.t0 or os.time(), duree = d.duree or 0,
        avant = d.avant or 0 }
    sc.p, sc.e, sc.s = {}, {}, {}
    local tMin, tMax = 0, 0
    for i = 1, #sc.j do
        local flat = (d.p or {})[i] or {}
        local L = {}
        for k = 1, #flat - P_PAS + 1, P_PAS do
            L[#L + 1] = { t = flat[k] / 10, x = flat[k + 1], y = flat[k + 2], z = flat[k + 3], yaw = flat[k + 4],
                pit = flat[k + 5], f = flat[k + 6], a = flat[k + 7] }
        end
        table.sort(L, function(a, b) return a.t < b.t end)
        sc.p[i] = L
        if L[1] then tMin = min(tMin, L[1].t) end
        if L[#L] then tMax = max(tMax, L[#L].t) end
        local j = sc.j[i]
        j.couleur = PALETTE[(i - 1) % #PALETTE + 1]
        j.iMort = (tonumber(j.mort) or -1) >= 0 and j.mort / 10 or nil
        j.iDeco = (tonumber(j.deco) or -1) >= 0 and j.deco / 10 or nil
        j.donne, j.recu, j.coups, j.tete, j.tues, j.armes, j.tirs, j.touche = 0, 0, 0, 0, 0, {}, 0, 0
    end
    local E = d.e or {}
    for k = 1, #E - E_PAS + 1, E_PAS do
        sc.e[#sc.e + 1] = {
            t = E[k] / 10, a = E[k + 1], v = E[k + 2], dmg = E[k + 3], zone = E[k + 4], arme = E[k + 5], hp = E[k + 6],
            ar = E[k + 7], src = Vector(E[k + 8], E[k + 9], E[k + 10]), hit = Vector(E[k + 11], E[k + 12], E[k + 13]),
            tue = E[k + 14] == 1, dist = E[k + 15],
        }
    end
    table.sort(sc.e, function(a, b) return a.t < b.t end)
    for _, e in ipairs(sc.e) do
        tMax = max(tMax, e.t)
        local ja, jv = sc.j[e.a], sc.j[e.v]
        if jv then
            jv.recu = jv.recu + e.dmg
            jv.touche = jv.touche + 1
            -- mort notée par le dégât même si la fiche du joueur ne l'a pas
            if e.tue and not jv.iMort then jv.iMort = e.t end
        end
        if ja and e.a ~= e.v then
            ja.donne = ja.donne + e.dmg
            ja.coups = ja.coups + 1
            if e.zone == 1 then ja.tete = ja.tete + 1 end
            if e.tue then ja.tues = ja.tues + 1 end
            ja.armes[e.arme] = (ja.armes[e.arme] or 0) + e.dmg
        end
    end
    local T = d.s or {}
    for k = 1, #T - T_PAS + 1, T_PAS do
        local s = { t = T[k] / 10, a = T[k + 1], src = Vector(T[k + 2], T[k + 3], T[k + 4]), ang = Angle(T[k + 5], T[k + 6], 0) }
        sc.s[#sc.s + 1] = s
        tMin = min(tMin, s.t)
        tMax = max(tMax, s.t)
        if sc.j[s.a] then sc.j[s.a].tirs = sc.j[s.a].tirs + 1 end
    end
    table.sort(sc.s, function(a, b) return a.t < b.t end)
    for _, j in ipairs(sc.j) do
        local iBest, fBest = nil, -1
        for ai, dd in pairs(j.armes) do if dd > fBest then iBest, fBest = ai, dd end end
        j.sArme = iBest and sc.a[iBest] and sc.a[iBest].n or nil
    end
    sc.tMin, sc.tMax = tMin, max(tMax + 0.5, tMin + 1)
    -- le combat est enregistré jusqu'à CombatFin secondes après le dernier coup : la frise s'arrête
    -- 4 s après le dernier tir, dégât, mort ou départ
    local tFin
    for _, e in ipairs(sc.e) do tFin = max(tFin or e.t, e.t) end
    for _, s in ipairs(sc.s) do tFin = max(tFin or s.t, s.t) end
    for _, j in ipairs(sc.j) do
        if j.iMort then tFin = max(tFin or j.iMort, j.iMort) end
        if j.iDeco then tFin = max(tFin or j.iDeco, j.iDeco) end
    end
    if tFin then sc.tMax = math.Clamp(tFin + 4, sc.tMin + 1, sc.tMax) end
    return sc
end

-- état interpolé d'un joueur à l'instant t
local function Etat(L, t)
    local n = #L
    if n == 0 then return nil end
    local a, b, f
    if t <= L[1].t then a, b, f = L[1], L[1], 0
    elseif t >= L[n].t then a, b, f = L[n], L[n], 0
    else
        local lo, hi = 1, n
        while hi - lo > 1 do
            local mid = floor((lo + hi) / 2)
            if L[mid].t <= t then lo = mid else hi = mid end
        end
        a, b = L[lo], L[hi]
        local dt = b.t - a.t
        if dt > 0.3 then
            -- rien n'est noté quand le joueur ne bouge pas : il a démarré juste avant b
            local tDep = b.t - 0.25
            f = t <= tDep and 0 or (t - tDep) / 0.25
        else
            f = dt > 0 and (t - a.t) / dt or 0
        end
    end
    local o = {
        pos = Vector(Lerp(f, a.x, b.x), Lerp(f, a.y, b.y), Lerp(f, a.z, b.z)),
        yaw = a.yaw + math.AngleDifference(b.yaw, a.yaw) * f,
        pit = Lerp(f, a.pit, b.pit),
    }
    local cur = f < 0.5 and a or b
    o.f, o.arme = cur.f, cur.a
    local dt = b.t - a.t
    local dist = math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
    o.vitesse = (a ~= b and f > 0 and f < 1) and dist / min(dt, 0.25) or 0
    if o.vitesse > 0 then
        local v = Vector(b.x - a.x, b.y - a.y, 0)
        v:Normalize()
        local fa = Angle(0, o.yaw, 0)
        o.mx, o.my = v:Dot(fa:Forward()), v:Dot(fa:Right())
    end
    return o
end

-- ==========================================================================
-- Modèles côté client
-- ==========================================================================
Z.ents = Z.ents or {}
local function Modele(sMdl)
    if not isstring(sMdl) or sMdl == "" then sMdl = "models/player/kleiner.mdl" end
    local e = ClientsideModel(sMdl, RENDERGROUP_OPAQUE)
    if not IsValid(e) then return nil end
    e:SetNoDraw(true)
    Z.ents[#Z.ents + 1] = e
    return e
end

local function Nettoyer()
    for _, e in ipairs(Z.ents) do if IsValid(e) then e:Remove() end end
    Z.ents = {}
    hook.Remove("PostDrawOpaqueRenderables", "SLogs.Scene")
    hook.Remove("PostDrawTranslucentRenderables", "SLogs.Scene")
    timer.Remove("SLogs.SceneDelai")
    if IsValid(Z.vue) then Z.vue:Remove() end
    Z.vue = nil
    Z.sc = nil
    Z.iAttendu = nil
end

-- Ferme tout (scène, vue 3D, page Lua)
function Z.Fermer()
    Nettoyer()
    if IsValid(Z.page) then Z.page:Remove() end
    Z.page = nil
end

local tSuffixe = {
    pistol = "PISTOL", smg = "SMG1", ar2 = "AR2", shotgun = "SHOTGUN", rpg = "RPG", physgun = "PHYSGUN",
    crossbow = "CROSSBOW", melee = "MELEE", slam = "SLAM", normal = false, fist = "FIST", melee2 = "MELEE2",
    passive = "PASSIVE", knife = "KNIFE", duel = "DUEL", camera = "CAMERA", magic = "MAGIC", revolver = "REVOLVER",
    grenade = "GRENADE",
}
local function Sequence(ent, sHt, sMode)
    ent.tSeq = ent.tSeq or {}
    local k = (sHt or "normal") .. sMode
    if ent.tSeq[k] then return ent.tSeq[k] end
    local suf = tSuffixe[sHt or "normal"]
    if suf == nil then suf = "AR2" end
    local act = _G["ACT_HL2MP_" .. sMode .. (suf and ("_" .. suf) or "")]
    local seq = act and ent:SelectWeightedSequence(act) or -1
    if not seq or seq < 0 then
        local act2 = _G["ACT_HL2MP_" .. sMode]
        seq = act2 and ent:SelectWeightedSequence(act2) or -1
    end
    if not seq or seq < 0 then seq = ent:LookupSequence("idle_all_01") end
    if not seq or seq < 0 then seq = 0 end
    ent.tSeq[k] = seq
    return seq
end

local function Poser(J, st, t, sc)
    local ent = J.ent
    if not IsValid(ent) then return end
    -- mort d'après la piste (un joueur qui réapparaît pendant le combat redevient vivant à son spawn)
    local iMort = J.info.iMort
    local bMort = band(st.f, 2) ~= 0 or (iMort ~= nil and t >= iMort and t < iMort + 0.3)
    local bAcc, bVeh = band(st.f, 1) ~= 0, band(st.f, 4) ~= 0
    J.bMort = bMort
    if bMort then
        ent:SetPos(st.pos + Vector(0, 0, 6))
        ent:SetAngles(Angle(0, st.yaw, 90))
    else
        ent:SetPos(st.pos)
        ent:SetAngles(Angle(0, st.yaw, 0))
    end
    local tA = sc.a[st.arme]
    local sHt = tA and tA.h or "normal"
    local sMode
    if bVeh then sMode = "SIT"
    elseif bAcc then sMode = st.vitesse > 10 and "WALK_CROUCH" or "IDLE_CROUCH"
    elseif st.vitesse > 160 then sMode = "RUN"
    elseif st.vitesse > 10 then sMode = "WALK"
    else sMode = "IDLE" end
    local seq = Sequence(ent, sHt, sMode)
    if ent.iSeq ~= seq then ent:ResetSequence(seq) ent.iSeq = seq end
    ent:SetCycle((t * (st.vitesse > 10 and 1.1 or 0.25)) % 1)
    ent:SetPoseParameter("move_x", st.mx or 0)
    ent:SetPoseParameter("move_y", st.my or 0)
    ent:SetPoseParameter("aim_pitch", st.pit)
    ent:SetPoseParameter("head_pitch", st.pit)
    ent:SetPoseParameter("aim_yaw", 0)
    ent:InvalidateBoneCache()
    -- arme en main
    if J.iArme ~= st.arme then
        J.iArme = st.arme
        if IsValid(J.wep) then J.wep:SetNoDraw(true) end
        J.wep = nil
        if tA and tA.m and not bMort then
            J.tWep = J.tWep or {}
            local w = J.tWep[st.arme]
            if not IsValid(w) then
                w = Modele(tA.m)
                if IsValid(w) then
                    w:SetParent(ent)
                    w:AddEffects(EF_BONEMERGE)
                    J.tWep[st.arme] = w
                end
            end
            J.wep = w
        end
    end
end

-- ==========================================================================
-- Les vrais joueurs sont cachés pendant le rendu de la scène
-- ==========================================================================
local tCaches = {}
local tCorps, fCorps = {}, 0
local function Cacher(e)
    if IsValid(e) and not e:GetNoDraw() then
        e:SetNoDraw(true)
        tCaches[#tCaches + 1] = e
    end
end
local function CacherVrais()
    for _, p in ipairs(player.GetAll()) do
        Cacher(p)
        Cacher(p:GetActiveWeapon())
        Cacher(p:GetRagdollEntity())
    end
    -- corps du MedicMod (prop_ragdoll serveur), relus toutes les 2 s
    if RealTime() > fCorps then
        fCorps = RealTime() + 2
        tCorps = {}
        for _, e in ipairs(ents.FindByClass("prop_ragdoll")) do
            if e:GetNWBool("SMedicMod:Ragdoll", false) then tCorps[#tCorps + 1] = e end
        end
    end
    for _, e in ipairs(tCorps) do Cacher(e) end
end
local function MontrerVrais()
    for i = 1, #tCaches do
        local e = tCaches[i]
        if IsValid(e) then e:SetNoDraw(false) end
        tCaches[i] = nil
    end
end

-- ==========================================================================
-- Dessin dans la vue 3D
-- ==========================================================================
local mLueur = Material("sprites/light_glow02_add")
local mTrait = Material("trails/laser")

local function Billboard()
    local a = Angle(Z.cam.ang.p, Z.cam.ang.y, 0)
    a:RotateAroundAxis(a:Up(), -90)
    a:RotateAroundAxis(a:Forward(), 90)
    return a
end

-- unités du monde par pixel à cette distance (vue de hauteur Z.hVue)
local function Echelle(pos)
    local d = Z.cam.pos:Distance(pos)
    local fTan = math.tan(math.rad(Z.cam.fov / 2)) * 0.75
    return max(0.01, d * 2 * fTan / max(Z.hVue or 600, 100))
end

local function Texte3D(pos, tLignes)
    local sc = Echelle(pos)
    cam.Start3D2D(pos, Billboard(), sc)
    local y = 0
    for i = #tLignes, 1, -1 do
        local l = tLignes[i]
        local f = l[2]
        local _, h = U.Taille(l[1], f)
        y = y - h
        draw.SimpleTextOutlined(l[1], f, 0, y, l[3], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 200))
        y = y - 2
    end
    cam.End3D2D()
end

local function DessinerModeles()
    local sc = Z.sc
    if not sc then return end
    for _, W in ipairs(Z.temoins or {}) do
        if IsValid(W.ent) and Z.bTemoins then
            render.SetBlend(0.35)
            render.SetColorModulation(0.7, 0.7, 0.75)
            W.ent:DrawModel()
            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)
        end
    end
    for _, J in ipairs(Z.joueurs or {}) do
        if J.bVisible and IsValid(J.ent) then
            if Z.bRayons then cam.IgnoreZ(true) end
            if J.bMort then render.SetColorModulation(1, 0.3, 0.3) end
            J.ent:SetupBones()
            J.ent:DrawModel()
            if IsValid(J.wep) and not J.bMort then J.wep:DrawModel() end
            render.SetColorModulation(1, 1, 1)
            if Z.bRayons then cam.IgnoreZ(false) end
        end
    end
end

local function Cercle(pos, r, c)
    local prev
    for i = 0, 24 do
        local a = i / 24 * math.pi * 2
        local p = pos + Vector(math.cos(a) * r, math.sin(a) * r, 2)
        if prev then render.DrawLine(prev, p, c, false) end
        prev = p
    end
end

local function Impact(s)
    if s.hit then return s.hit end
    local dir = s.ang:Forward()
    local tr = util.TraceLine({ start = s.src, endpos = s.src + dir * 6000, mask = MASK_SOLID_BRUSHONLY })
    s.hit = tr.HitPos
    return s.hit
end

local function DessinerEffets()
    local sc = Z.sc
    if not sc then return end
    local t = Z.t
    -- traces de déplacement (5 dernières secondes)
    if Z.bTraces then
        for i, J in ipairs(Z.joueurs) do
            local L = sc.p[i]
            local c = U.A(J.info.couleur, 150)
            local prev
            for _, e in ipairs(L) do
                if e.t > t then break end
                if e.t >= t - 5 then
                    local p = Vector(e.x, e.y, e.z + 3)
                    if prev then render.DrawLine(prev, p, c, false) end
                    prev = p
                end
            end
            if prev and J.st then render.DrawLine(prev, J.st.pos + Vector(0, 0, 3), c, false) end
        end
    end
    -- cercle sous chaque joueur + direction du regard
    for i, J in ipairs(Z.joueurs) do
        if J.bVisible and J.st then
            local c = J.bMort and C.Rouge or J.info.couleur
            Cercle(J.st.pos, (Z.iSuivi == i) and 26 or 18, (Z.iSuivi == i) and C.Blanc or c)
            if not J.bMort then
                local oeil = J.st.pos + Vector(0, 0, band(J.st.f, 1) ~= 0 and 28 or 64)
                render.DrawLine(oeil, oeil + Angle(J.st.pit, J.st.yaw, 0):Forward() * 60, c, false)
            end
        end
    end
    -- tirs (0,5 s)
    render.SetMaterial(mTrait)
    for _, s in ipairs(sc.s) do
        if s.t > t then break end
        local age = t - s.t
        if age <= 0.5 then
            local J = Z.joueurs[s.a]
            local c = J and J.info.couleur or C.Blanc
            render.DrawBeam(s.src, Impact(s), 2.5, 0, 1, U.A(c, 255 * (1 - age / 0.5)))
        end
    end
    -- dégâts (1,2 s) ; le tir mortel reste tracé en rouge jusqu'à la fin
    for _, e in ipairs(sc.e) do
        if e.t > t then break end
        local age = t - e.t
        local bTrait = e.a > 0 and e.src.x ~= 0
        if age <= 1.2 then
            local a = 1 - age / 1.2
            if bTrait then
                render.SetMaterial(mTrait)
                render.DrawBeam(e.src, e.hit, 4, 0, 1, Color(255, 60, 60, 255 * a))
            end
            render.SetMaterial(mLueur)
            render.DrawSprite(e.hit, 24 * a + 6, 24 * a + 6, Color(255, 40, 40, 255 * a))
        end
        if e.tue and bTrait then
            render.SetMaterial(mTrait)
            render.DrawBeam(e.src, e.hit, 3, 0, 1, Color(255, 40, 40, 210))
        end
    end
    -- étiquettes
    cam.IgnoreZ(true)
    for _, J in ipairs(Z.joueurs) do
        if J.bVisible and J.st then
            local hp = J.hp
            local tL = {
                { J.info.n, U.F("Bold", 0.62), J.bMort and C.Rouge or J.info.couleur },
                { (J.bMort and "MORT · " or "") .. (J.info.job or "") .. ((hp and not J.bMort) and (" · " .. hp .. " PV") or ""),
                    U.F("Medium", 0.52), J.bMort and C.Rouge or C.Txt2 },
            }
            Texte3D(J.st.pos + Vector(0, 0, J.bMort and 30 or 80), tL)
        end
    end
    for _, e in ipairs(sc.e) do
        if e.t > t then break end
        local age = t - e.t
        if age <= 1.4 then
            local J = Z.joueurs[e.v]
            if J and J.st then
                local z = S.Zones[e.zone]
                local s = "-" .. e.dmg .. (z and (" " .. z) or "") .. (e.tue and "  MORTEL" or "")
                local a = 255 * (1 - age / 1.4)
                Texte3D(J.st.pos + Vector(0, 0, 96 + age * 30), { { s, U.F("Bold", 0.72), Color(255, 80, 80, a) } })
            end
        end
    end
    if Z.bTemoins then
        for _, W in ipairs(Z.temoins or {}) do
            Texte3D(W.pos + Vector(0, 0, 80), { { W.info.n .. " (témoin)", U.F("SemiBold", 0.52), C.Gris } })
        end
    end
    cam.IgnoreZ(false)
end

-- ==========================================================================
-- Mise à jour de la scène à l'instant Z.t
-- ==========================================================================
local function MajScene()
    local sc = Z.sc
    if not sc then return end
    local t = Z.t
    local vSomme, nVis = Vector(0, 0, 0), 0
    for i, J in ipairs(Z.joueurs) do
        local st = Etat(sc.p[i], t)
        J.st = st
        J.bVisible = st ~= nil and not (J.info.iDeco and t >= J.info.iDeco)
        if J.bVisible then
            Poser(J, st, t, sc)
            vSomme = vSomme + st.pos
            nVis = nVis + 1
        end
        J.hp = nil
    end
    -- vie : la dernière valeur connue après un dégât
    for _, e in ipairs(sc.e) do
        if e.t > t then break end
        local J = Z.joueurs[e.v]
        if J then J.hp = e.hp end
    end
    if nVis > 0 then
        local vCentre = vSomme / nVis
        Z.centre = Z.centre and LerpVector(math.Clamp(FrameTime() * 4, 0, 1), Z.centre, vCentre) or vCentre
    end
end

local function Camera()
    local cam = Z.cam
    if cam.mode == "vue" and Z.iSuivi and Z.joueurs[Z.iSuivi] and Z.joueurs[Z.iSuivi].st then
        local st = Z.joueurs[Z.iSuivi].st
        cam.pos = st.pos + Vector(0, 0, band(st.f, 1) ~= 0 and 28 or 64)
        cam.ang = Angle(st.pit, st.yaw, 0)
        return
    end
    local vCible
    if cam.mode == "suivre" and Z.iSuivi and Z.joueurs[Z.iSuivi] and Z.joueurs[Z.iSuivi].st then
        vCible = Z.joueurs[Z.iSuivi].st.pos + Vector(0, 0, 40)
    else
        vCible = (Z.centre or Vector(0, 0, 0)) + Vector(0, 0, 40)
    end
    vCible = vCible + cam.decal
    cam.ang = Angle(cam.pitch, cam.yaw, 0)
    local pos = vCible - cam.ang:Forward() * cam.dist
    if cam.bMurs then
        local tr = util.TraceLine({ start = vCible, endpos = pos, mask = MASK_SOLID_BRUSHONLY })
        if tr.Hit then pos = tr.HitPos + tr.HitNormal * 10 end
    end
    cam.pos = pos
    cam.vCible = vCible
end

-- Caméra de départ : de côté par rapport aux deux premiers adversaires, au moment du premier dégât
function Z.Recadrer()
    if not Z.sc then return end
    local tPos = {}
    for i, J in ipairs(Z.joueurs) do
        local st = Etat(Z.sc.p[i], math.max(Z.t, 0))
        if st then tPos[#tPos + 1] = st.pos end
    end
    local fEcart = 0
    for a = 1, #tPos do for b = a + 1, #tPos do fEcart = max(fEcart, tPos[a]:Distance(tPos[b])) end end
    Z.cam.mode, Z.iSuivi = "orbite", nil
    Z.cam.decal = Vector(0, 0, 0)
    Z.cam.pitch = 32
    Z.cam.dist = math.Clamp(fEcart * 1.1 + 260, 260, 2600)
    if tPos[1] and tPos[2] then Z.cam.yaw = (tPos[2] - tPos[1]):Angle().y + 90 end
    Z.centre = nil
end

-- ==========================================================================
-- Commandes (partagées par les deux interfaces)
-- ==========================================================================
function Z.Avancer(dt)
    if not Z.sc or not Z.bLecture then return end
    Z.t = Z.t + dt * Z.vitesse
    if Z.t >= Z.sc.tMax then Z.t = Z.sc.tMax Z.bLecture = false end
end

function Z.Lire(b)
    if not Z.sc then return end
    if b == nil then b = not Z.bLecture end
    if b and Z.t >= Z.sc.tMax then Z.t = Z.sc.tMin end
    Z.bLecture = b
end

function Z.Aller(t)
    if not Z.sc then return end
    Z.t = math.Clamp(tonumber(t) or 0, Z.sc.tMin, Z.sc.tMax)
end

-- Clic sur un joueur : le suivre ; second clic : se mettre à sa place ; i = 0 : caméra libre
function Z.Suivre(i)
    if not Z.sc then return end
    i = tonumber(i) or 0
    if i <= 0 or not Z.joueurs[i] then
        Z.cam.mode, Z.iSuivi = "orbite", nil
        Z.cam.decal = Vector(0, 0, 0)
        return
    end
    if Z.iSuivi == i and Z.cam.mode == "suivre" then
        Z.cam.mode = "vue"
    else
        Z.iSuivi = i
        Z.cam.mode = "suivre"
        Z.cam.decal = Vector(0, 0, 0)
    end
end

function Z.ModeTexte()
    if Z.cam.mode == "vue" and Z.iSuivi and Z.joueurs[Z.iSuivi] then return "Vue de " .. Z.joueurs[Z.iSuivi].info.n end
    if Z.cam.mode == "suivre" and Z.iSuivi and Z.joueurs[Z.iSuivi] then return "Suit " .. Z.joueurs[Z.iSuivi].info.n end
    return "Caméra libre"
end

-- ==========================================================================
-- Chargement d'une scène
-- ==========================================================================
function Z.EnAttente() return Z.iAttendu ~= nil and Z.sc == nil end

-- Demande la scène iRef ; fnPret(sc) quand elle est prête, fnErreur(message) sinon
function Z.Demander(iRef, fnPret, fnErreur)
    Nettoyer()
    Z.iAttendu = iRef
    Z.fnPret, Z.fnErreur = fnPret, fnErreur
    timer.Create("SLogs.SceneDelai", 10, 1, function()
        if Z.EnAttente() then Z.Erreur("La scène n'est pas arrivée (base occupée ou scène effacée).") end
    end)
    net.Start("SLogs.Combat")
    net.WriteUInt(iRef, 32)
    net.SendToServer()
end

function Z.Erreur(s)
    Z.iAttendu = nil
    timer.Remove("SLogs.SceneDelai")
    if Z.fnErreur then Z.fnErreur(s) end
end

function Z.Recu(id, d)
    if id ~= Z.iAttendu then return end
    timer.Remove("SLogs.SceneDelai")
    if not istable(d) then Z.Erreur("Scène illisible.") return end
    local ok, sc = pcall(Preparer, d)
    if not ok then Z.Erreur("Scène illisible : " .. tostring(sc)) return end
    Z.Charger(sc)
    if Z.fnPret then Z.fnPret(sc, id) end
end

function Z.Charger(sc)
    Z.sc = sc
    Z.t = sc.tMin
    Z.bLecture = true
    Z.vitesse = 1
    Z.bRayons, Z.bTemoins, Z.bTraces = true, true, true
    Z.iSuivi = nil
    Z.centre = nil
    Z.cam = { mode = "orbite", yaw = 45, pitch = 32, dist = 500, decal = Vector(0, 0, 0), fov = 75, bMurs = true,
        pos = Vector(0, 0, 0), ang = Angle(0, 0, 0) }

    Z.joueurs = {}
    for i, j in ipairs(sc.j) do
        local ent = Modele(j.mdl)
        if IsValid(ent) then
            ent:SetSkin(tonumber(j.sk) or 0)
            local pc = j.pc or { 255, 255, 255 }
            local v = Vector((pc[1] or 255) / 255, (pc[2] or 255) / 255, (pc[3] or 255) / 255)
            ent.GetPlayerColor = function() return v end
        end
        Z.joueurs[i] = { ent = ent, info = j, cPale = U.A(j.couleur, 120) }
    end
    Z.temoins = {}
    for _, w in ipairs(sc.w) do
        local ent = Modele(w.mdl)
        local pos = Vector(w.x or 0, w.y or 0, w.z or 0)
        if IsValid(ent) then
            ent:SetPos(pos)
            ent:SetAngles(Angle(0, w.yaw or 0, 0))
            ent:ResetSequence(Sequence(ent, "normal", "IDLE"))
        end
        Z.temoins[#Z.temoins + 1] = { ent = ent, pos = pos, info = w }
    end
    hook.Add("PostDrawOpaqueRenderables", "SLogs.Scene", function(bDepth, bSky)
        if Z.bRendu and not bDepth and not bSky then DessinerModeles() end
    end)
    hook.Add("PostDrawTranslucentRenderables", "SLogs.Scene", function(bDepth, bSky)
        if Z.bRendu and not bDepth and not bSky then DessinerEffets() end
    end)
    MajScene()
    Z.Recadrer()
end

-- Résumé de la scène pour le panneau HTML (le JS dessine cartes, frise et déroulé)
function Z.Resume(sc)
    local r = { t0 = sc.t0, duree = sc.duree, map = sc.map, mapIci = game.GetMap(), tMin = sc.tMin, tMax = sc.tMax,
        avant = sc.avant, j = {}, e = {}, s = {}, w = {} }
    for i, j in ipairs(sc.j) do
        local c = j.couleur
        r.j[i] = { n = j.n or "?", job = j.job or "", s = j.s or "0", jc = j.jc or { 200, 200, 200 }, c = { c.r, c.g, c.b },
            mort = j.iMort or -1, deco = j.iDeco or -1, donne = j.donne, recu = j.recu, coups = j.coups, tete = j.tete,
            tues = j.tues, tirs = j.tirs, touche = j.touche, arme = j.sArme or "" }
    end
    for i, e in ipairs(sc.e) do
        local tA = sc.a[e.arme]
        r.e[i] = { e.t, e.a, e.v, e.dmg, S.Zones[e.zone] or "", tA and tA.n or "?", e.hp, e.ar,
            math.Round(e.dist * 0.01905), e.tue and 1 or 0 }
    end
    for i, s in ipairs(sc.s) do r.s[i] = { s.t, s.a } end
    for i, w in ipairs(sc.w) do r.w[i] = { n = w.n or "?", job = w.job or "", s = w.s or "0" } end
    return r
end

-- ==========================================================================
-- La vue 3D (un panel ; l'appelant le place)
-- ==========================================================================
function Z.CreerVue(parent, fnClic)
    if IsValid(Z.vue) then Z.vue:Remove() end
    local vue = vgui.Create("DPanel", parent)
    Z.vue = vue
    vue.Paint = function(s, w, h)
        if not Z.sc then return end
        Z.hVue = h
        MajScene()
        Camera()
        local x, y = s:LocalToScreen(0, 0)
        Z.bRendu = true
        CacherVrais()
        local ok, err = pcall(render.RenderView, {
            origin = Z.cam.pos, angles = Z.cam.ang, x = x, y = y, w = w, h = h, fov = Z.cam.fov,
            drawviewmodel = false, drawhud = false, dopostprocess = false, drawmonitors = false, bloomtone = false, znear = 3,
        })
        MontrerVrais()
        Z.bRendu = false
        if not ok then U.Texte("Vue 3D impossible : " .. tostring(err), U.F("SemiBold", 0.6), w / 2, h / 2, C.Rouge, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
        -- en haut : mode de la caméra et moment du replay
        local sMode = Z.ModeTexte()
        local f = U.F("Bold", 0.56)
        local xb = U.R(0.4)
        U.Boite(U.R(0.3), xb, U.R(0.4), U.Taille(sMode, f) + U.R(1), U.R(1.15), Color(0, 0, 0, 160))
        U.Texte(sMode, f, xb + U.R(0.5), U.R(0.975), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local sMoment, cMoment
        if Z.t < 0 then
            sMoment, cMoment = string.format("Avant le combat  ·  %.1f s avant le 1er dégât", -Z.t), C.Or
        else
            sMoment, cMoment = string.format("Combat  ·  %.1f s", Z.t), C.Rouge
        end
        local xm = xb + U.Taille(sMode, f) + U.R(1.4)
        U.Boite(U.R(0.3), xm, U.R(0.4), U.Taille(sMoment, f) + U.R(1), U.R(1.15), Color(0, 0, 0, 160))
        U.Texte(sMoment, f, xm + U.R(0.5), U.R(0.975), cMoment, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        -- en bas : comment c'est filmé + souris
        local fa = U.F("Medium", 0.5)
        U.Texte("Rejoué d'après les positions enregistrées (4 par seconde). Les joueurs présents maintenant sont cachés.",
            fa, U.R(0.6), h - U.R(1.5), U.A(C.Txt, 170), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        U.Texte("Clic gauche : tourner · clic droit : décaler · molette : zoom", fa, U.R(0.6), h - U.R(0.5), U.A(C.Txt, 170), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        surface.SetDrawColor(C.Trait2)
        surface.DrawOutlinedRect(0, 0, w, h)
    end
    vue.OnMousePressed = function(s, k)
        if not Z.sc then return end
        if Z.cam.mode == "vue" then Z.cam.mode = Z.iSuivi and "suivre" or "orbite" end
        s.iBouton = k
        s.mx, s.my = gui.MousePos()
        s:MouseCapture(true)
    end
    vue.OnMouseReleased = function(s)
        s.iBouton = nil
        s:MouseCapture(false)
        if fnClic then fnClic() end
    end
    vue.OnMouseWheeled = function(s, d)
        if not Z.sc then return end
        Z.cam.dist = math.Clamp(Z.cam.dist * (d > 0 and 0.88 or 1.14), 60, 5000)
    end
    vue.Think = function(s)
        if not s.iBouton then return end
        if not input.IsMouseDown(s.iBouton) then
            s.iBouton = nil
            s:MouseCapture(false)
            if fnClic then fnClic() end
            return
        end
        local mx, my = gui.MousePos()
        local dx, dy = mx - s.mx, my - s.my
        s.mx, s.my = mx, my
        if s.iBouton == MOUSE_LEFT then
            Z.cam.yaw = Z.cam.yaw - dx * 0.35
            Z.cam.pitch = math.Clamp(Z.cam.pitch + dy * 0.35, -80, 89)
        elseif s.iBouton == MOUSE_RIGHT then
            local a = Angle(0, Z.cam.yaw, 0)
            local k = Z.cam.dist / 600
            Z.cam.decal = Z.cam.decal - a:Right() * dx * k + Vector(0, 0, dy * k)
        end
    end
    return vue
end

-- ==========================================================================
-- La page du panneau Lua (clients 32 bits)
-- ==========================================================================
local function Libelle(parent, fnPaint, h)
    local p = parent:Add("Panel")
    p:Dock(TOP)
    p:SetTall(h)
    p.Paint = fnPaint
    return p
end

function Z.Ouvrir(zone, iRef, l, fnRetour)
    Z.Fermer()
    local W, H = zone:GetWide(), zone:GetTall()
    local page = zone:Add("Panel")
    page:SetSize(W, H)
    Z.page = page
    Z.fnRetour = fnRetour
    page.OnRemove = function() Nettoyer() end
    page.Paint = function(s, w, h)
        if not Z.sc then
            U.Texte(Z.sErreur or "Chargement de la scène…", U.F("SemiBold", 0.72), w / 2, h / 2, Z.sErreur and C.Rouge or C.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    page.Think = function() Z.Avancer(FrameTime()) end
    Z.sErreur = nil
    local bRetour = U.Bouton(page, "‹ Retour aux logs", function() Z.Retour() end, "contour")
    bRetour:SetPos(U.R(0.8), U.R(0.7))
    bRetour:SetSize(U.R(6.4), U.R(1.6))
    Z.Demander(iRef, function(sc)
        if IsValid(page) then Z.PageLua(page, sc) end
    end, function(s)
        Z.sErreur = s
    end)
end

function Z.Retour()
    Z.Fermer()
    if Z.fnRetour then Z.fnRetour() end
end

function Z.PageLua(page, sc)
    local W, H = page:GetWide(), page:GetTall()
    local pad = U.R(0.8)
    local wDroite = U.R(17)
    local yHaut = U.R(3)
    local hBas = U.R(3.6)

    -- titre
    local nTouches, nTirs = #sc.e, #sc.s
    local sTitre = "Combat du " .. os.date("%d/%m à %H:%M:%S", sc.t0) .. "  ·  " .. sc.duree .. " s  ·  " .. #sc.j .. " joueurs  ·  "
        .. nTirs .. " tirs  ·  " .. nTouches .. " dégâts"
    local titre = page:Add("Panel")
    titre:SetPos(U.R(7.6), U.R(0.7))
    titre:SetSize(W - U.R(7.6) - pad, U.R(1.6))
    titre.Paint = function(s, w, h)
        U.Texte(sTitre, U.F("Bold", 0.68), 0, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if sc.map and sc.map ~= game.GetMap() then
            U.Texte("enregistré sur " .. sc.map, U.F("SemiBold", 0.56), w, h / 2, C.Rouge, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    -- vue 3D
    local wVue, hVue = W - wDroite - pad * 3, H - yHaut - hBas - pad
    local vue = Z.CreerVue(page)
    vue:SetPos(pad, yHaut)
    vue:SetSize(wVue, hVue)

    -- barre du bas : commandes + frise
    local bas = page:Add("Panel")
    bas:SetPos(pad, yHaut + hVue + U.R(0.4))
    bas:SetSize(wVue, hBas - U.R(0.4))
    local bLire = U.Bouton(bas, "", function() Z.Lire() end, "plein")
    bLire:SetPos(0, 0)
    bLire:SetSize(U.R(3.4), U.R(1.45))
    bLire.Paint = function(s, w, h)
        U.Boite(U.R(0.35), 0, 0, w, h, s:IsHovered() and C.Acc2 or C.Acc1)
        U.Texte(Z.bLecture and "❚❚ Pause" or "▶ Lire", U.F("Bold", 0.58), w / 2, h / 2, C.Fond0, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    local x = U.R(3.7)
    for _, v in ipairs({ 0.25, 0.5, 1, 2, 4 }) do
        local b = U.Bouton(bas, tostring(v) .. "×", function() Z.vitesse = v end, "contour")
        b:SetPos(x, 0)
        b:SetSize(U.R(2.1), U.R(1.45))
        b.Think = function(s) s.bActif = Z.vitesse == v end
        x = x + U.R(2.25)
    end
    local function Bascule(sNom, fnGet, fnSet)
        local b = U.Bouton(bas, sNom, function() fnSet(not fnGet()) end, "contour")
        b:SetSize(b:Largeur(), U.R(1.45))
        b.Think = function(s) s.bActif = fnGet() end
        return b
    end
    local tBasc = {
        Bascule("À travers les murs", function() return Z.bRayons end, function(v) Z.bRayons = v end),
        Bascule("Témoins", function() return Z.bTemoins end, function(v) Z.bTemoins = v end),
        Bascule("Traces", function() return Z.bTraces end, function(v) Z.bTraces = v end),
        U.Bouton(bas, "Recadrer", function() Z.Recadrer() end, "contour"),
    }
    tBasc[4]:SetSize(tBasc[4]:Largeur(), U.R(1.45))
    local xd = wVue
    for i = #tBasc, 1, -1 do
        xd = xd - tBasc[i]:GetWide()
        tBasc[i]:SetPos(xd, 0)
        xd = xd - U.R(0.3)
    end

    local frise = bas:Add("DPanel")
    frise:SetPos(0, U.R(1.75))
    frise:SetSize(wVue, bas:GetTall() - U.R(1.75))
    local function TempsDe(px, w) return sc.tMin + math.Clamp(px / w, 0, 1) * (sc.tMax - sc.tMin) end
    local function XDe(t, w) return (t - sc.tMin) / (sc.tMax - sc.tMin) * w end
    frise.Paint = function(s, w, h)
        local yb, hb = h * 0.42, U.R(0.32)
        U.Boite(hb / 2, 0, yb, w, hb, C.Carte2)
        -- avant le premier dégât : en doré
        local x0 = XDe(0, w)
        if x0 > 0 then U.Boite(hb / 2, 0, yb, x0, hb, U.A(C.Or, 45)) end
        U.Boite(hb / 2, 0, yb, XDe(Z.t, w), hb, U.A(C.Acc1, 200))
        surface.SetDrawColor(C.Gris)
        surface.DrawRect(x0, yb - U.R(0.3), 1, hb + U.R(0.6))
        for _, sh in ipairs(sc.s) do
            local J = Z.joueurs[sh.a]
            surface.SetDrawColor(J and J.cPale or C.Gris2)
            surface.DrawRect(XDe(sh.t, w), yb - U.R(0.2), 1, U.R(0.2))
        end
        for _, e in ipairs(sc.e) do
            local xe = XDe(e.t, w)
            local J = Z.joueurs[e.a]
            surface.SetDrawColor(J and J.info.couleur or C.Rouge)
            surface.DrawRect(xe, yb + hb, 2, U.R(0.35))
            if e.tue then
                U.Texte("☠", U.F("Bold", 0.6), xe, yb + hb + U.R(0.35), C.Rouge, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            end
        end
        for _, J in ipairs(Z.joueurs) do
            if J.info.iDeco then
                U.Texte("déco", U.F("Bold", 0.48), XDe(J.info.iDeco, w), yb - U.R(0.3), C.Rouge, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
            end
        end
        local xc = XDe(Z.t, w)
        U.Rond(xc, yb + hb / 2, U.R(0.32), C.Txt)
        local sT = string.format("%.1f s", Z.t) .. " / " .. string.format("%.1f s", sc.tMax)
        U.Texte(sT, U.F("SemiBold", 0.54), w, 0, C.Txt2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        if sc.tMin < 0 then U.Texte("avant le 1er dégât", U.F("Medium", 0.48), 0, 0, C.Or, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
    end
    frise.OnMousePressed = function(s)
        s.bTire = true
        s:MouseCapture(true)
    end
    frise.OnMouseReleased = function(s)
        s.bTire = false
        s:MouseCapture(false)
    end
    frise.Think = function(s)
        if s.bTire then
            if not input.IsMouseDown(MOUSE_LEFT) then s.bTire = false s:MouseCapture(false) return end
            local mx = s:CursorPos()
            Z.Aller(TempsDe(mx, s:GetWide()))
        end
    end

    -- colonne de droite : joueurs, témoins, déroulé
    local droite = page:Add("DScrollPanel")
    droite:SetPos(W - wDroite - pad, yHaut)
    droite:SetSize(wDroite, H - yHaut - pad)
    U.Defilement(droite)

    Libelle(droite, function(s, w, h) U.Texte("JOUEURS", U.F("Bold", 0.52), 0, h / 2, C.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end, U.R(1.1))
    for i, J in ipairs(Z.joueurs) do
        local j = J.info
        local carte = droite:Add("DButton")
        carte:SetText("")
        carte:Dock(TOP)
        carte:DockMargin(0, 0, U.R(0.3), U.R(0.35))
        carte:SetTall(U.R(4.6))
        local av = carte:Add("AvatarImage")
        av:SetPos(U.R(0.55), U.R(0.5))
        av:SetSize(U.R(1.7), U.R(1.7))
        av:SetSteamID(j.s, 64)
        av:SetMouseInputEnabled(false)
        local jc = j.jc and Color(j.jc[1] or 255, j.jc[2] or 255, j.jc[3] or 255) or C.Txt2
        carte.DoClick = function() U.Son() Z.Suivre(i) end
        carte.DoRightClick = function() U.MenuJoueur(j.s, j.n, S.Menu and S.Menu.TousLogs) end
        carte.Paint = function(s, w, h)
            local bSel = Z.iSuivi == i
            U.Cadre(U.R(0.4), 0, 0, w, h, s:IsHovered() and C.Survol or C.Carte, bSel and j.couleur or C.Trait)
            U.Boite(0, 0, U.R(0.4), U.R(0.16), h - U.R(0.8), j.couleur)
            local xt = U.R(2.6)
            U.Texte(U.Coupe(j.n or "?", U.F("Bold", 0.64), w - xt - U.R(4.5)), U.F("Bold", 0.64), xt, U.R(0.45), C.Txt)
            U.Texte(U.Coupe(j.job or "", U.F("SemiBold", 0.54), w - xt - U.R(0.5)), U.F("SemiBold", 0.54), xt, U.R(1.4), jc)
            local sEtat, cEtat = "en vie à la fin", C.Vert
            if j.iMort then
                if Z.t >= j.iMort then sEtat, cEtat = string.format("mort à %.1f s", j.iMort), C.Rouge
                else sEtat, cEtat = string.format("meurt à %.1f s", j.iMort), C.Or end
            end
            if j.iDeco then sEtat, cEtat = string.format("déconnecté à %.1f s", j.iDeco), C.Rouge end
            U.Texte(sEtat, U.F("SemiBold", 0.52), w - U.R(0.5), U.R(0.5), cEtat, TEXT_ALIGN_RIGHT)
            local l1 = j.donne .. " dégâts infligés · " .. j.recu .. " reçus (" .. j.touche .. " touche" .. (j.touche > 1 and "s" or "") .. ")"
            local l2 = j.coups .. " touches" .. (j.tete > 0 and (" (" .. j.tete .. " tête)") or "") .. " · " .. j.tirs .. " tirs"
                .. (j.sArme and (" · " .. j.sArme) or "")
            U.Texte(U.Coupe(l1, U.F("Medium", 0.52), w - U.R(1.2)), U.F("Medium", 0.52), U.R(0.6), U.R(2.55), C.Txt2)
            U.Texte(U.Coupe(l2, U.F("Medium", 0.52), w - U.R(1.2)), U.F("Medium", 0.52), U.R(0.6), U.R(3.35), C.Gris)
        end
    end
    if #Z.temoins > 0 then
        Libelle(droite, function(s, w, h) U.Texte("TÉMOINS (JOUEURS PROCHES)", U.F("Bold", 0.52), 0, h / 2, C.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end, U.R(1.3))
        for _, Wt in ipairs(Z.temoins) do
            local w0 = Wt.info
            local b = droite:Add("DButton")
            b:SetText("")
            b:Dock(TOP)
            b:DockMargin(0, 0, U.R(0.3), U.R(0.1))
            b:SetTall(U.R(1.25))
            b.DoRightClick = function() U.MenuJoueur(w0.s, w0.n, S.Menu and S.Menu.TousLogs) end
            b.DoClick = b.DoRightClick
            b.Paint = function(s, w, h)
                if s:IsHovered() then U.Boite(U.R(0.3), 0, 0, w, h, C.Survol) end
                U.Texte(U.Coupe((w0.n or "?") .. "  ·  " .. (w0.job or ""), U.F("Medium", 0.54), w - U.R(0.8)), U.F("Medium", 0.54), U.R(0.4), h / 2, C.Txt2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    end
    Libelle(droite, function(s, w, h) U.Texte("DÉROULÉ (CLIQUE POUR Y ALLER)", U.F("Bold", 0.52), 0, h / 2, C.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end, U.R(1.3))
    for _, e in ipairs(sc.e) do
        local ja, jv = sc.j[e.a], sc.j[e.v]
        local tA = sc.a[e.arme]
        local sArme = tA and tA.n or "?"
        local z = S.Zones[e.zone]
        local b = droite:Add("DButton")
        b:SetText("")
        b:Dock(TOP)
        b:DockMargin(0, 0, U.R(0.3), 1)
        b:SetTall(U.R(1.95))
        b.DoClick = function() U.Son() Z.Aller(e.t - 1.5) Z.Lire(true) end
        b.Paint = function(s, w, h)
            local bProche = math.abs(Z.t - e.t) < 0.6
            if e.tue then U.Boite(U.R(0.3), 0, 0, w, h, U.A(C.Rouge, bProche and 70 or 30))
            elseif bProche then U.Boite(U.R(0.3), 0, 0, w, h, C.Survol)
            elseif s:IsHovered() then U.Boite(U.R(0.3), 0, 0, w, h, C.Ligne) end
            U.Texte(string.format("%.1f s", e.t), U.F("Medium", 0.5), U.R(0.4), U.R(0.25), C.Gris)
            local x = U.R(2.6)
            local f = U.F("Bold", 0.54)
            if ja and e.a ~= e.v then
                U.Texte(U.Coupe(ja.n, f, U.R(5.5)), f, x, U.R(0.22), ja.couleur)
                x = x + min(U.Taille(ja.n, f), U.R(5.5)) + U.R(0.25)
                U.Texte("→", f, x, U.R(0.22), C.Gris)
                x = x + U.R(0.8)
            end
            if jv then U.Texte(U.Coupe(jv.n, f, w - x - U.R(2.6)), f, x, U.R(0.22), jv.couleur) end
            U.Texte("-" .. e.dmg, U.F("Bold", 0.56), w - U.R(0.4), U.R(0.2), C.Rouge, TEXT_ALIGN_RIGHT)
            local sBas = sArme .. (z and (" · " .. z) or "") .. (e.dist > 0 and (" · " .. math.Round(e.dist * 0.01905) .. " m") or "")
                .. (e.tue and "  ☠ TUÉ" or (" · reste " .. e.hp .. " PV" .. ((e.ar or 0) > 0 and (", " .. e.ar .. " armure") or "")))
            U.Texte(U.Coupe(sBas, U.F("Medium", 0.5), w - U.R(3)), U.F("Medium", 0.5), U.R(2.6), U.R(1.05), e.tue and C.Rouge or C.Gris)
        end
    end
end

-- pour les tests hors jeu
Z._Preparer, Z._Etat = Preparer, Etat

-- Lua refresh : on retire une scène restée ouverte
if not IsValid(Z.page) then Nettoyer() end
]=])

