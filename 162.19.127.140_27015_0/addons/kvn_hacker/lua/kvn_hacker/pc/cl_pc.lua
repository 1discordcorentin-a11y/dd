-- oink.industries
-- lua source: addons/kvn_hacker/lua/kvn_hacker/pc/cl_pc.lua















KvnHacker = KvnHacker or {}
KvnHacker.PC = KvnHacker.PC or {}
local PC = KvnHacker.PC
local Ecran = PC.Ecran
local Modele = PC.Modele
local C = PC.Cotes
local MM = 1 / 25.4

local E = PC.Etat or { lin = 0, z = 0, cible = 0 }
PC.Etat = E
local VM_MODELE = "models/weapons/c_bugbait.mdl"
local ECHELLE_REF = 1.0266
local DUREE_ZOOM = 0.4





local R = PC.Reglages or {



    repos = { o = Vector(26, 8.5, -1), a = Angle(10, -14, 0) },


    prise = { pos = Vector(3.5, -1.3, 5.4), ang = Angle(90, -90, 0) },
    doigts = { { 40, 30, 18 }, { 24, 32, 18 }, { 28, 30, 16 }, { 50, 25, 10 } },




    pouce = { Angle(-39.0, 0.2, 15.9), Angle(0, 105.0, 11.9), Angle(0, -25.0, 0) },
    poignet = Angle(0, 0, 0),


    monde = { pos = Vector(3.5, -1.3, 5.4), ang = Angle(90, -90, 0) },


    mondeMode = "corps",
}
PC.Reglages = R

local prise, priseInv, priseMonde
local function matricePrise(pos, ang)
    local m = Matrix()
    m:SetTranslation(pos)
    m:SetAngles(ang)
    return m
end
local function calculerPrise()
    prise = matricePrise(R.prise.pos, R.prise.ang)
    priseInv = prise:GetInverse()
    priseMonde = matricePrise(R.monde.pos, R.monde.ang)
end
calculerPrise()

function PC.MatricePrise() return prise end
function PC.MatricePriseMonde() return priseMonde end

function PC.Regler(t)
    for k, v in pairs(t) do R[k] = v end
    calculerPrise()
    E.osManipules = nil
    E.aReposer = true
end


local function armeLocale()
    local ply = LocalPlayer()
    if not IsValid(ply) then return nil end
    local w = ply:GetActiveWeapon()

    if IsValid(w) and w:GetClass() == PC.ARME and w.GetZoom then return w end
    return nil
end

local function smootherstep(t) return t * t * t * (t * (t * 6 - 15) + 10) end

function PC.Zoom() return E.z or 0 end
function PC.Ouvert()
    local w = armeLocale()
    return w ~= nil and w:GetZoom() == true
end
function PC.Fermer()
    E.demandeFermer = RealTime()
end


local function avantFermer()
    local UI = KvnHacker.UI
    if not (UI and isfunction(UI.AvantFermer)) then return true end
    local ok, r = pcall(UI.AvantFermer)
    return not ok or r ~= false
end




local SON_OUVRIR, SON_FERMER, SON_SORTIE = "ambient/machines/keyboard7_clicks_enter.wav", "physics/plastic/plastic_box_impact_soft1.wav",
    "physics/plastic/plastic_box_impact_soft3.wav"
function PC.SurZoom(ouvre)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if ouvre then
        ply:EmitSound(SON_OUVRIR, 45, 100, 0.28, CHAN_STATIC)
        local Menus = KAVEN and KAVEN.Menus
        if Menus and isfunction(Menus.Enregistrer) then
            Menus.Enregistrer("hacker_pc", function() return PC.Ouvert() end, function() if avantFermer() then PC.Fermer() end end)
            Menus.FermerAutres("hacker_pc")
        end
    else
        ply:EmitSound(SON_FERMER, 45, 112, 0.16, CHAN_STATIC)
    end
end

function PC.Sortie()
    E.sortie = RealTime()
    local ply = LocalPlayer()
    if IsValid(ply) then ply:EmitSound(SON_SORTIE, 45, 105, 0.12, CHAN_STATIC) end
end



local function poseLocale(z, dist)
    local t = math.rad(Modele.OUVERTURE)
    local st, ct = math.sin(t), math.cos(t)

    local rz = Matrix()
    rz:SetUnpacked(0, st, ct, 0,
        -1, 0, 0, 0,
        0, -ct, st, 0,
        0, 0, 0, 1)
    local c = E.centreDalle
    local repos = R.repos

    local aspect = ScrW() / ScrH()
    local kx = math.Clamp(aspect / (16 / 9), 0.78, 1.1)


    local kf = E.kFov or 1
    local o = LerpVector(z, Vector(repos.o.x * kf, -repos.o.y * kx * kf, repos.o.z * kf), Vector(dist, 0, 0))
    local a = LerpAngle(z, repos.a, angle_zero)

    local vie = E.vie
    if vie then
        o = o + vie.o * (1 - z)
        a = a + vie.a * (1 - z)
    end

    if E.sortieK and E.sortieK < 1 then
        local k = 1 - smootherstep(E.sortieK)
        o = o + Vector(-2, 0, -7) * k
        a = a + Angle(25, 0, 0) * k
    end
    local m = Matrix()
    m:SetTranslation(o)
    m:SetAngles(a)
    local tc = Matrix()
    tc:SetTranslation(-c)
    return m * rz * tc
end


function PC.PositionVue(arme, pos, ang)
    if not E.BhInv or not E.centreDalle then return pos, ang end
    local cam_ = Matrix()
    cam_:SetTranslation(pos)
    cam_:SetAngles(ang)
    local vm = cam_ * poseLocale(E.z, E.distZoom or 13) * priseInv * E.BhInv
    return vm:GetTranslation(), vm:GetAngles()
end




local function poserOs(vm)
    local os_ = {}
    for i = 0, vm:GetBoneCount() - 1 do
        if not string.find(vm:GetBoneName(i), "^ValveBiped%.Bip01") then os_[#os_ + 1] = { i, nil } end
    end
    for d = 1, 4 do
        for j, suffixe in ipairs({ "", "1", "2" }) do
            local b = vm:LookupBone("ValveBiped.Bip01_R_Finger" .. d .. suffixe)
            if b then os_[#os_ + 1] = { b, Angle(0, R.doigts[d][j], 0) } end
        end
    end
    for j, suffixe in ipairs({ "0", "01", "02" }) do
        local b = vm:LookupBone("ValveBiped.Bip01_R_Finger" .. suffixe)
        if b then os_[#os_ + 1] = { b, R.pouce[j] } end
    end

    local b = vm:LookupBone("ValveBiped.Bip01_R_Hand")
    if b then os_[#os_ + 1] = { b, R.poignet or angle_zero } end
    return os_
end

local ZERO = Vector(0, 0, 0)
function PC.PreVue(arme, vm)
    if vm:GetModel() ~= VM_MODELE then return end


    local z = E.z or 0
    if z > 0 then
        cam.Start2D()
            surface.SetDrawColor(0, 4, 2, 120 * z)
            surface.DrawRect(0, 0, ScrW(), ScrH())
        cam.End2D()
    end

    E.osManipules = E.osManipules or poserOs(vm)
    local premier = E.osManipules[1]
    if premier and premier[2] == nil and vm:GetManipulateBoneScale(premier[1]) == ZERO and not E.aReposer then return end
    E.aReposer = nil
    for _, o in ipairs(E.osManipules) do
        if o[2] then vm:ManipulateBoneAngles(o[1], o[2]) else vm:ManipulateBoneScale(o[1], ZERO) end
    end
end


local UN = Vector(1, 1, 1)
local function relacher()
    E.Bh, E.BhInv = nil, nil
    local ply = LocalPlayer()
    local vm = IsValid(ply) and ply:GetViewModel()
    local w = IsValid(ply) and ply:GetActiveWeapon()
    local memeBras = IsValid(w) and w.ViewModel == VM_MODELE
    if IsValid(vm) and E.osManipules and not memeBras then
        for _, o in ipairs(E.osManipules) do
            if o[2] then vm:ManipulateBoneAngles(o[1], angle_zero) else vm:ManipulateBoneScale(o[1], UN) end
        end
    end
    E.osManipules = nil
end

local DIRS = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }
local function dessinerMains()
    local ply = LocalPlayer()
    local h = ply:GetHands()
    if not IsValid(h) or not IsValid(h:GetParent()) then return end
    local o = ply:EyePos()
    render.SuppressEngineLighting(true)
    for i = 0, 5 do
        local l = render.ComputeLighting(o, DIRS[i + 1])
        render.SetModelLighting(i, math.max(l.x, 0.05), math.max(l.y, 0.05), math.max(l.z, 0.05))
    end
    h:DrawModel()
    render.SuppressEngineLighting(false)
end


local function projeter(m, coins)
    local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
    for i = 1, 4 do
        local s = (m * coins[i]):ToScreen()
        if s.x < x0 then x0 = s.x end
        if s.x > x1 then x1 = s.x end
        if s.y < y0 then y0 = s.y end
        if s.y > y1 then y1 = s.y end
    end
    return x0, y0, x1, y1
end

function PC.PostVue(arme, vm)
    local b = vm:LookupBone("ValveBiped.Bip01_R_Hand")
    local h = b and vm:GetBoneMatrix(b)
    if not h then return end
    local v = Matrix()
    v:SetTranslation(vm:GetPos())
    v:SetAngles(vm:GetAngles())
    E.Bh = v:GetInverse() * h
    E.BhInv = E.Bh:GetInverse()

    if not Modele.Pret() then Modele.Preparer() return end
    local m = h * prise

    if not E.coinsDalle then
        local a, _, c = Modele.CoinsDalle()
        E.centreDalle = (a + c) / 2
        E.coinsDalle = { Modele.CoinsDalle() }
        E.hautDalle = C.DALLE_H * MM
    end

    local eye, ang = EyePos(), EyeAngles()
    local f, up = ang:Forward(), ang:Up()
    local p1 = (eye + f * 10):ToScreen()
    local p2 = (eye + f * 10 + up):ToScreen()
    local echelle = math.abs(p1.y - p2.y) * 10
    if echelle > 1 then
        local _, _, _, hf = PC.RectFinal()
        E.distZoom = E.hautDalle * echelle / hf
        E.kFov = math.Clamp(echelle / ScrH() / ECHELLE_REF, 0.6, 1.5)
    end

    local z = E.z
    local ecran
    if z > 0 then
        ecran = Ecran.Materiel("zoom")
        if z < 1 or E.cible < 1 then Ecran.peindreZoom = true end
    else
        ecran = Ecran.Materiel("repos")
    end
    Ecran.vuMoi = RealTime()
    Ecran.zoom = z
    Ecran.alphaInterface = math.Clamp((z - 0.12) / 0.7, 0, 1)

    local ouverture = Modele.OUVERTURE
    if E.sortieK and E.sortieK < 1 then ouverture = ouverture - 40 * (1 - smootherstep(E.sortieK)) end
    Modele.Dessiner(m, { ecran = ecran, lumiere = Modele.NiveauLumiere(eye, 0.12), lueur = 1, ouverture = ouverture,
        voyant = 0.55 + 0.45 * math.sin(RealTime() * 1.6) })
    dessinerMains()


    if z >= 1 and E.cible >= 1 then
        E.rect = { PC.RectFinal() }
    else
        local x0, y0, x1, y1 = projeter(m, E.coinsDalle)
        E.rect = { math.floor(x0), math.floor(y0), math.ceil(x1 - x0), math.ceil(y1 - y0) }

        if z <= 0 and (not E.sortieK or E.sortieK >= 1) then Ecran.hRepos = E.rect[4] end
    end
    E.rectA = RealTime()
end

function PC.Rect()
    if not armeLocale() then return nil end


    if (E.z or 0) >= 1 and (E.cible or 0) >= 1 then return PC.RectFinal() end
    local r = E.rect
    if not r or RealTime() - (E.rectA or 0) > 0.2 then return nil end
    return r[1], r[2], r[3], r[4]
end


local derniersAngles
hook.Add("Think", "KvnHackerPC_Anim", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local arme = armeLocale()
    local enMain = arme ~= nil
    if enMain ~= (E.enMain == true) then
        E.enMain = enMain
        if enMain then
            E.sortie = E.sortie or RealTime()
            E.lin, E.z = 0, 0
        else
            relacher()
            E.lin, E.z, E.cible = 0, 0, 0
            E.sortie = nil
        end
    end
    if not enMain then return end
    local dt = RealFrameTime()

    E.cible = arme:GetZoom() and 1 or 0
    if E.lin < E.cible then E.lin = math.min(E.cible, E.lin + dt / DUREE_ZOOM)
    elseif E.lin > E.cible then E.lin = math.max(E.cible, E.lin - dt / DUREE_ZOOM) end
    E.z = smootherstep(E.lin)

    if E.sortie then
        E.sortieK = math.Clamp((RealTime() - E.sortie) / 0.38, 0, 1)
        if E.sortieK >= 1 then E.sortie = nil end
    else
        E.sortieK = 1
    end

    local t = RealTime()
    local vel = ply:GetVelocity():Length2D()
    local sol = ply:IsOnGround()
    local marche = sol and math.Clamp(vel / math.max(ply:GetWalkSpeed(), 1), 0, 1.4) or 0
    local course = (sol and ply:KeyDown(IN_SPEED) and vel > ply:GetWalkSpeed() * 1.15) and 1 or 0
    E.course = Lerp(math.min(dt * 7, 1), E.course or 0, course)
    E.accroupi = Lerp(math.min(dt * 8, 1), E.accroupi or 0, ply:Crouching() and 1 or 0)
    local ang = EyeAngles()
    derniersAngles = derniersAngles or ang
    local dy = math.AngleDifference(ang.y, derniersAngles.y)
    local dp = math.AngleDifference(ang.p, derniersAngles.p)
    derniersAngles = ang
    E.retard = E.retard or Angle()

    local k = math.min(dt * 9, 1)
    E.retard.y = Lerp(k, E.retard.y, math.Clamp(-dy * 0.9, -4, 4))
    E.retard.p = Lerp(k, E.retard.p, math.Clamp(-dp * 0.9, -4, 4))
    local resp = math.sin(t * 1.7)
    local pas = math.sin(t * 8.4) * marche * (1 - E.course)
    E.vie = E.vie or { o = Vector(), a = Angle() }
    E.vie.o = Vector(0, -math.abs(pas) * 0.06 + E.retard.y * 0.05, resp * 0.05 - math.abs(pas) * 0.16)
        + Vector(-1.2, 1.5, -3.6) * E.course + Vector(0, 0, -0.35) * E.accroupi
    E.vie.a = Angle(resp * 0.25 + E.retard.p + 22 * E.course, E.retard.y, pas * 0.6 - 8 * E.course + 2 * E.accroupi)


    if E.demandeFermer and (RealTime() - E.demandeFermer > 1 or not arme:GetZoom()) then E.demandeFermer = nil end

    local droit = input.IsMouseDown(MOUSE_RIGHT)
    if droit and not E.droitAvant and arme:GetZoom() and vgui.CursorVisible() and avantFermer() then PC.Fermer() end
    E.droitAvant = droit
end)


timer.Create("KvnHackerPC_Preparer", 2, 0, function()
    local ply = LocalPlayer()
    if IsValid(ply) and ply:HasWeapon(PC.ARME) then Modele.Preparer() end
    if Modele.Pret() then timer.Remove("KvnHackerPC_Preparer") end
end)


hook.Add("CreateMove", "KvnHackerPC", function(cmd)
    local arme = armeLocale()
    if not arme then return end
    local presse = cmd:KeyDown(IN_ATTACK2)
    if arme:GetZoom() then
        if E.demandeFermer then

            if CurTime() >= arme:GetNextSecondaryFire() then cmd:SetButtons(bit.bor(cmd:GetButtons(), IN_ATTACK2)) end
            return
        end

        if presse and not E.attaque2Avant then E.refus = not avantFermer() end
        if not presse then E.refus = false end
        if E.refus then cmd:SetButtons(bit.band(cmd:GetButtons(), bit.bnot(IN_ATTACK2))) end
    end
    E.attaque2Avant = presse
end)


hook.Add("OnPauseMenuShow", "KvnHackerPC_Echap", function()
    if PC.Ouvert() then
        if avantFermer() then PC.Fermer() end
        return false
    end
end)


hook.Add("PostDrawHUD", "KvnHackerPC_Interface", function()
    if not E.enMain or (E.z or 0) < 1 or E.cible < 1 then return end
    local x, y, w, h = PC.RectFinal()
    if not Ecran.PeindreInterface(x, y, w, h, 1) then Ecran.PeindreTerminal(x, y, w, h, 1) end
end)




local MASQUES = { KavenHUD = true, KavenLevelForge = true }
hook.Add("HUDShouldDraw", "KvnHackerPC_Zoom", function(nom)
    if MASQUES[nom] and E.enMain and (E.z or 0) > 0.35 then return false end
end)






function PC.MatriceMonde(ply, h)
    if R.mondeMode ~= "corps" then return h * priseMonde end
    local m = Matrix()
    m:SetTranslation(h:GetTranslation())
    local a = R.mondeAssiette or Angle(0, -90, 0)
    m:SetAngles(Angle(a.p, ply:GetRenderAngles().y + a.y, a.r))
    local t = Matrix()
    t:SetTranslation(-(R.mondePoignet or Vector(5.4, -3.5, -1.3)))
    return m * t
end

local VOIR_LOIN, VOIR_ECRAN, VOIR_LUEUR = 1500 * 1500, 350 * 350, 700 * 700

local matLueur = Material("sprites/light_glow02_add")
local couleurLueur = Color(70, 224, 138, 0)
hook.Add("PostPlayerDraw", "KvnHackerPC_EnMain", function(ply)
    local w = ply:GetActiveWeapon()
    if not IsValid(w) or w:GetClass() ~= PC.ARME then return end
    if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
    local b = ply:LookupBone("ValveBiped.Bip01_R_Hand")
    local h = b and ply:GetBoneMatrix(b)
    if not h then return end
    local d2 = h:GetTranslation():DistToSqr(EyePos())
    if d2 > VOIR_LOIN then return end
    local m = PC.MatriceMonde(ply, h)
    local ecran
    if d2 < VOIR_ECRAN then
        ecran = Ecran.Materiel("autres")
        Ecran.vuAutres = RealTime()
    else
        ecran = Ecran.Materiel("fixe")
    end

    Modele.Dessiner(m, { ecran = ecran, posLumiere = h:GetTranslation(), leger = ply ~= LocalPlayer(),
        lueur = d2 < VOIR_ECRAN and 1 or 0, voyant = 0.55 + 0.45 * math.sin(RealTime() * 1.6 + ply:EntIndex()) })
    if d2 < VOIR_LUEUR then
        if not E.centreDalle then
            local a, _, c = Modele.CoinsDalle()
            E.centreDalle = (a + c) / 2
        end
        local mc = m * Modele.MatriceCapot(Modele.OUVERTURE)
        local centre = m * E.centreDalle
        couleurLueur.a = 26 * (1 - math.sqrt(d2) / 700)
        render.SetMaterial(matLueur)
        render.DrawSprite(centre + mc:GetUp() * 2.5, 16, 12, couleurLueur)
    end
end)




local AIDE = { { "Clic gauche", "ouvrir l'écran" }, { "Clic droit", "refermer" } }
local aideDebut
function PC.AideHUD()
    if (E.z or 0) > 0 then aideDebut = nil return end
    aideDebut = aideDebut or RealTime()
    local t = RealTime() - aideDebut
    local a = math.Clamp(t / 0.3, 0, 1) * math.Clamp(1 - (t - 5) / 1, 0, 1)
    if a <= 0 then return end
    local T = KvnHacker.Theme
    local k = ScrH() / 1080
    if not (T and T.Boite and T.Texte) then
        draw.SimpleText("Clic gauche : ouvrir l'écran      Clic droit : refermer", "DermaDefaultBold", ScrW() / 2, ScrH() - 90 * k,
            Color(240, 246, 244, 220 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end
    local tc, tt = 15 * k, 17 * k
    local padC, gap, sep = 9 * k, 9 * k, 22 * k
    local largeur = 0
    for i, l in ipairs(AIDE) do
        largeur = largeur + T.Largeur(l[1], "moyen", tc) + padC * 2 + gap + T.Largeur(l[2], "texte", tt) + (i < #AIDE and sep or 0)
    end
    local h = 40 * k
    local w = largeur + 28 * k
    local x, y = math.Round(ScrW() / 2 - w / 2), math.Round(ScrH() - 112 * k)
    local A = T.A
    T.A = a
    T.Ombre(x, y, w, h, h / 2, 90, 1)
    T.Boite("plein", x, y, w, h, h / 2, T.Fond, 228)
    T.Boite("filet", x, y, w, h, h / 2, T.Blanc, 26)
    local cx = x + 14 * k
    for i, l in ipairs(AIDE) do
        local wc = T.Largeur(l[1], "moyen", tc) + padC * 2
        local hc = 24 * k
        local yc = y + (h - hc) / 2
        T.Boite("plein", cx, yc, wc, hc, 6 * k, T.Blanc, 22)
        T.Texte(l[1], "moyen", tc, cx + padC, yc + (hc - tc * 1.18) / 2, T.Blanc, 235, 0)
        cx = cx + wc + gap
        cx = cx + T.Texte(l[2], "texte", tt, cx, y + (h - tt * 1.18) / 2, T.Blanc, 172, 0)
        if i < #AIDE then
            T.Rond(cx + sep / 2, y + h / 2, 1.6 * k, T.Blanc, 110)
            cx = cx + sep
        end
    end
    T.A = A
end

