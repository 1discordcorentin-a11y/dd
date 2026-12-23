-- oink.industries
-- lua source: addons/kvn_telephone/lua/kvn_tel/cl_telephone.lua















local T = KvnTel
local C = T.Config or {}
local OP = T.OP or {}
local E = T.Etat or { t = 0, leve = false, cache = {}, file = {} }
T.Etat = E

local ARME = "kvn_telephone"


KAVEN = KAVEN or {}
KAVEN.ColumnsWeapons = KAVEN.ColumnsWeapons or {}
KAVEN.ColumnsWeapons.kvn_telephone = { "Téléphone", "TEL", "util" }
KAVEN.ColumnsWeapons.kvn_papiers = { "Papiers", "ID", "util" }
local VM_MODELE = "models/weapons/c_bugbait.mdl"
local VM_SEQUENCE = "idle01"





local PRISE_AXES = { Vector(-1, 0, 0), Vector(0, 0, -1), Vector(0, -1, 0) }









local PRISE_POS = Vector(3.5, -1.34, -2.19)
local PRISE_ANG = Angle(-20.5, 0, 12)
local DOIGTS = { base = 41, milieu = -36, bout = -111 }

local POUCE = { Angle(5, -24.6, 4), Angle(0, 55.5, 0), Angle(0, 80.1, 0) }

local POSE_BAS = { o = Vector(3.2, -5.2, 22), a = Angle(-12, -5, 18) }
local POSE_HAUT = { o = Vector(0, -0.2, 10), a = Angle(0, 0, 0) }
local DUREE_LEVER = 0.32

local PRISE_ROT = 2.25



local PRISE_MONDE = { pos = Vector(3.9, -2.6, -1.3), rot = 25, ang = Angle(0, 0, 0) }

local function matricePrise(pos, rot, ang)
    local X, Y, Z, c = PRISE_AXES[1], PRISE_AXES[2], PRISE_AXES[3], pos
    local m = Matrix()
    m:SetUnpacked(X.x, Y.x, Z.x, c.x, X.y, Y.y, Z.y, c.y, X.z, Y.z, Z.z, c.z, 0, 0, 0, 1)
    if rot ~= 0 then m:Rotate(Angle(0, rot, 0)) end
    if ang and (ang.p ~= 0 or ang.y ~= 0 or ang.r ~= 0) then m:Rotate(ang) end
    return m
end

local prise, priseInv, priseMonde
local function calculerPrise()
    prise = matricePrise(PRISE_POS, PRISE_ROT, PRISE_ANG)
    priseInv = prise:GetInverse()
    priseMonde = matricePrise(PRISE_MONDE.pos, PRISE_MONDE.rot, PRISE_MONDE.ang)
end
calculerPrise()


local SONS = {
    clic = { "garrysmod/ui_click.wav", 45 },
    envoi = { "garrysmod/ui_hover.wav", 60 },
    recu = { "friends/message.wav", 55 },
    verrou = { "buttons/lightswitch2.wav", 40 },
    ouvrir = { "garrysmod/ui_return.wav", 45 },
}

local reglages = {
    couleur = cookie.GetString("kvn_tel_couleur", KvnTel.Modele and KvnTel.Modele.CouleurDefaut or "orange"),
    sons = cookie.GetNumber("kvn_tel_sons", 1) == 1,
    luminosite = math.Clamp(cookie.GetNumber("kvn_tel_luminosite", 1), 0.3, 1),
    fond = cookie.GetString("kvn_tel_fond", "nuit"),
    teinte = cookie.GetString("kvn_tel_teinte", "sarcelle"),
}
E.reglages = reglages

function T.Son(nom)
    if not reglages.sons then return end
    local s = SONS[nom]

    local p = LocalPlayer()
    if s and IsValid(p) then p:EmitSound(s[1], 60, 100, s[2] / 100, CHAN_STATIC) end
end


local function versPage(type_, data)
    local code = "KT.recevoir(" .. string.format("%q", type_) .. "," .. (data ~= nil and util.TableToJSON({ data }) or "[null]") .. "[0])"
    if IsValid(E.html) and E.pret then
        E.html:RunJavascript(code)
    else
        E.file[#E.file + 1] = code
    end
end
T.VersPage = versPage



function T.VersPageSeul(type_, data)
    if not (IsValid(E.html) and E.pret) then
        local debut = "KT.recevoir(" .. string.format("%q", type_) .. ","
        for i = #E.file, 1, -1 do
            if string.sub(E.file[i], 1, #debut) == debut then table.remove(E.file, i) end
        end
    end
    versPage(type_, data)
end

local function envoyerTel(op, tbl) if T.Envoyer and op then T.Envoyer(op, tbl or {}) end end
local function envoyerFx(op, tbl) if KvnFx and KvnFx.Envoyer and op then KvnFx.Envoyer(op, tbl or {}) end end

local JOURS = { "dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi" }
local MOIS = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre" }
local function joueur()
    local p = LocalPlayer()
    local d = os.date("*t")
    local metier = team.GetName(p:Team())
    return {
        nom = p:Nick(), argent = p.getDarkRPVar and p:getDarkRPVar("money") or 0, banque = E.banque,
        metier = metier, heure = os.date("%H:%M"),
        date = JOURS[d.wday] .. " " .. d.day .. " " .. MOIS[d.month],
    }
end


E.dest = E.dest or nil
local function fixerDestination(nom, pos)
    E.dest = { nom = nom, pos = pos }
    T.Son("clic")
end
local function arreterDestination() E.dest = nil end

local function gpsVersPage()
    local p = LocalPlayer()
    local pos = p:GetPos()
    local d
    if E.dest then
        d = { nom = E.dest.nom, x = E.dest.pos.x, y = E.dest.pos.y, distance = math.floor(pos:Distance(E.dest.pos)) }
    end
    versPage("gps", { x = pos.x, y = pos.y, yaw = p:EyeAngles().y, dest = d })
end


local function gpsVersPageSeul()
    if not (IsValid(E.html) and E.pret) then
        local debut = "KT.recevoir(" .. string.format("%q", "gps") .. ","
        for i = #E.file, 1, -1 do
            if string.sub(E.file[i], 1, #debut) == debut then table.remove(E.file, i) end
        end
    end
    gpsVersPage()
end




function T.Destination(nom, pos)
    if type(pos) == "table" and not isvector(pos) then
        if not tonumber(pos.x) or not tonumber(pos.y) then return false end
        pos = Vector(tonumber(pos.x), tonumber(pos.y), tonumber(pos.z) or LocalPlayer():GetPos().z)
    end
    if not isvector(pos) then return false end
    E.dest = { nom = tostring(nom or "Destination"), pos = pos }
    gpsVersPageSeul()
    return true
end

function T.ArreterDestination()
    if not E.dest then return end
    arreterDestination()
    gpsVersPageSeul()
end





local portraitsEnCours = {}
local function portraitPrimes(d)
    local cle, modele = d.cle, d.modele
    if type(cle) ~= "string" or cle == "" or #cle > 200 or type(modele) ~= "string" or #modele > 160 then return end
    local maintenant = RealTime()
    local n = 0
    for k, t in pairs(portraitsEnCours) do
        if maintenant - t > 10 then portraitsEnCours[k] = nil else n = n + 1 end
    end
    if portraitsEnCours[cle] or n >= 12 then return end
    local faire = (KvnPolice and KvnPolice.PortraitDataURL) or (KvnPolice and KvnPolice.Rendu and KvnPolice.Rendu.PortraitDataURL)
        or (KvnMairie and KvnMairie.PortraitDataURL)
    if not faire or not string.match(modele, "^[%w_%-%./]+%.mdl$") then
        versPage("primes_portrait", { cle = cle, portrait = "" })
        return
    end
    local bg = type(d.bodygroups) == "string" and string.match(d.bodygroups, "^%w*$") and string.sub(d.bodygroups, 1, 32) or ""
    portraitsEnCours[cle] = maintenant
    local ok, err = pcall(faire, modele, math.floor(tonumber(d.skin) or 0), bg, function(url)
        portraitsEnCours[cle] = nil
        versPage("primes_portrait", { cle = cle, portrait = type(url) == "string" and url or "" })
    end, 160, 160)
    if not ok then
        portraitsEnCours[cle] = nil
        ErrorNoHalt("[Kaven Téléphone] portrait d'une cible : " .. tostring(err) .. "\n")
    end
end


local ACTIONS = {
    demande_etat = function() envoyerTel(OP.DEMANDE_ETAT) envoyerTel(OP.DEMANDE_BANQUE) end,

    msg_envoyer = function(d)
        local cle = tonumber(d.cle)
        envoyerTel(OP.MSG_ENVOYER, { a = d.a, texte = d.texte, cle = cle and math.Clamp(math.floor(cle), 0, 1e6) or nil })
        T.Son("envoi")
    end,
    contact_ajouter = function(d) envoyerTel(OP.CONTACT_AJOUTER, { numero = d.numero, nom = d.nom }) end,
    contact_supprimer = function(d) envoyerTel(OP.CONTACT_SUPPR, { numero = d.numero }) end,
    donner_numero = function() envoyerTel(OP.DONNER_NUMERO) end,
    partager_position = function(d) envoyerTel(OP.PARTAGER_POSITION, { a = d.a }) T.Son("envoi") end,
    conversation_lue = function(d) envoyerTel(OP.CONV_LUE, { numero = d.numero }) end,
    repondre_numero = function(d) envoyerTel(OP.REPONSE_NUMERO, { de = d.de, accepte = d.accepte == true }) end,
    gps_destination = function(d)
        if d.id then
            for _, l in ipairs(E.cache.etat and E.cache.etat.lieux or {}) do
                if l.id == d.id then fixerDestination(l.nom, Vector(l.x, l.y, l.z or LocalPlayer():GetPos().z)) break end
            end
        elseif tonumber(d.x) and tonumber(d.y) then
            local z = tonumber(d.z) or LocalPlayer():GetPos().z
            fixerDestination(tostring(d.nom or "Destination"), Vector(tonumber(d.x), tonumber(d.y), z))
        end
        gpsVersPage()
    end,
    gps_arreter = function() arreterDestination() gpsVersPage() end,
    pressing_demande = function() envoyerFx(KvnFx and KvnFx.OP and KvnFx.OP.PRESSING_DEMANDE) end,
    pressing_commander = function(d) envoyerFx(KvnFx and KvnFx.OP and KvnFx.OP.COMMANDER, { formule = d.formule, note = d.note, quand = d.quand }) end,
    pressing_annuler = function() envoyerFx(KvnFx and KvnFx.OP and KvnFx.OP.ANNULER) end,
    pressing_atelier = function(d) envoyerFx(KvnFx and KvnFx.OP and KvnFx.OP.ATELIER_OUVERT, { ouvert = d.ouvert == true }) end,
    pressing_accepter = function(d) envoyerFx(KvnFx and KvnFx.OP and KvnFx.OP.ACCEPTER, { id = d.id }) end,
    pressing_refuser = function(d) envoyerFx(KvnFx and KvnFx.OP and KvnFx.OP.REFUSER, { id = d.id }) end,
    pressing_tarifs = function(d) envoyerFx(KvnFx and KvnFx.OP and KvnFx.OP.TARIFS, { prix = d.prix }) end,
    reglage = function(d)
        if d.cle == "couleur" and KvnTel.Modele.Couleurs[d.valeur] then
            reglages.couleur = d.valeur
            cookie.Set("kvn_tel_couleur", d.valeur)
            envoyerTel(OP.ACTION, { nom = "couleur", donnees = { valeur = d.valeur } })
        elseif d.cle == "sons" then
            reglages.sons = d.valeur == true
            cookie.Set("kvn_tel_sons", reglages.sons and 1 or 0)
        elseif d.cle == "fond" and ({ nuit = true, aube = true, minuit = true, perso = true })[d.valeur] then
            reglages.fond = d.valeur
            cookie.Set("kvn_tel_fond", d.valeur)
        elseif d.cle == "teinte" and ({ sarcelle = true, menthe = true, corail = true, jaune = true })[d.valeur] then
            reglages.teinte = d.valeur
            cookie.Set("kvn_tel_teinte", d.valeur)
        elseif d.cle == "luminosite" and tonumber(d.valeur) then
            reglages.luminosite = math.Clamp(tonumber(d.valeur), 0.3, 1)
            cookie.Set("kvn_tel_luminosite", reglages.luminosite)
        end
    end,
    fermer = function() T.Lever(false) end,
    appli = function(d) E.appli = tostring(d.id or "") end,
    clavier = function(d) T.Clavier(d.actif == true, true) end,

    primes_portrait = function(d) portraitPrimes(d) end,
}



T.ActionsClient = T.ActionsClient or {}



local PREFIXES_TIERS = { "urssaf_", "police_", "primes_" }
local function actionTierce(nom)
    if #nom > 32 then return nil end
    for _, p in ipairs(PREFIXES_TIERS) do
        if string.sub(nom, 1, #p) == p then
            return function(d)

                if nom == "police_annuler" then E.policeAnnuleA = RealTime() end
                envoyerTel(OP.ACTION, { nom = nom, donnees = d })
            end
        end
    end
end


local function page()
    if IsValid(E.html) then return E.html end
    if not T.PageHTML then return nil end
    E.pret = false
    local h = vgui.Create("DHTML")
    h:SetPaintedManually(true)
    h:SetMouseInputEnabled(false)
    h:SetKeyboardInputEnabled(false)
    local k = math.max(0.5, ScrH() / 1080 * 0.985)
    h:SetSize(math.floor(390 * k + 0.5), math.floor(844 * k + 0.5))
    h:SetPos(0, 0)
    h:SetAllowLua(false)
    h:AddFunction("gmod", "action", function(nom, json)
        local f = ACTIONS[tostring(nom)] or T.ActionsClient[tostring(nom)] or actionTierce(tostring(nom))
        if not f then return end
        local d = type(json) == "string" and util.JSONToTable(json) or {}
        local ok, err = pcall(f, d or {})
        if not ok then ErrorNoHalt("[Kaven Téléphone] action " .. tostring(nom) .. " : " .. tostring(err) .. "\n") end
    end)
    h:AddFunction("gmod", "son", function(nom) T.Son(tostring(nom)) end)
    h.OnDocumentReady = function(self)
        E.pret = true
        self:RunJavascript("document.documentElement.style.zoom=" .. (self:GetTall() / 844))

        local Mo = KvnTel.Modele
        local rayon = math.floor(Mo.EcranRayon / Mo.EcranH * 844 + 0.5)
        self:RunJavascript("var s=document.createElement('style');s.textContent='html,body{overflow:hidden!important;background:transparent!important}#ecran,.vue.appli{border-radius:" .. rayon .. "px!important}';document.head.appendChild(s);")
        E.zoomPose = self:GetTall()
        for _, code in ipairs(E.file) do self:RunJavascript(code) end
        E.file = {}
        versPage("reglages", reglages)
        versPage("joueur", joueur())
        versPage("ouvert", E.leve == true)
        if T.CarteDataURL then versPage("ressources", { carte = T.CarteDataURL() }) end

        hook.Run("KvnTel_PagePrete")
    end
    h:SetHTML(T.PageHTML())
    E.html = h
    return h
end
T.Page = page


local function ajusterPanneau(x, y, w, h)
    local p = page()
    if not p then return end

    x, y, w, h = x + 1, y + 1, math.floor(w - 2 + 0.5), math.floor(h - 2 + 0.5)
    if math.abs(p:GetWide() - w) > 1 or math.abs(p:GetTall() - h) > 1 then
        p:SetSize(w, h)
        if E.pret then p:RunJavascript("document.documentElement.style.zoom=" .. (h / 844)) end
    end
    p:SetPos(math.floor(x + 0.5), math.floor(y + 0.5))
end








function T.Clavier(actif, dePage)
    local p = E.html
    if not IsValid(p) then return end
    if actif and E.leve then
        if not (E.clavier and p:HasFocus()) then
            p:MakePopup()
            p:SetKeyboardInputEnabled(true)
            p:RequestFocus()
        end
        E.clavier = true

        versPage("clavier", true)
    else
        E.clavier = false
        p:SetKeyboardInputEnabled(false)
        p:KillFocus()
        if E.leve then gui.EnableScreenClicker(true) end
        if actif or not dePage then versPage("clavier", false) end
    end
end


local function armeActive()
    local p = LocalPlayer()
    local a = IsValid(p) and p:GetActiveWeapon()
    if IsValid(a) and a:GetClass() == ARME then return a end
end

local function annoncerLeve(leve)
    net.Start("kvn_tel_leve") net.WriteBool(leve) net.SendToServer()
end

function T.Lever(leve)
    if leve and not armeActive() then return end
    if E.leve == leve then return end
    E.leve = leve
    E.anim = { de = E.t or 0, vers = leve and 1 or 0, debut = RealTime() }
    annoncerLeve(leve)
    versPage("ouvert", leve)
    local p = page()
    if leve then
        T.Son("ouvrir")
        E.verrouA = nil
        versPage("joueur", joueur())
        envoyerTel(OP.DEMANDE_BANQUE)
    else
        T.Clavier(false)
        if IsValid(p) then
            p:SetPaintedManually(true)
            p:SetMouseInputEnabled(false)
            p:KillFocus()
        end
        E.panneauVisible = false
        gui.EnableScreenClicker(false)
        E.verrouA = RealTime() + 30
    end
end

function T.Deploiement(arme)
    if E.enMain then return end
    E.enMain = true
    E.t, E.leve = 0, false
    E.anim = nil
    page()


    local lever = isnumber(E.leverApresSortie) and RealTime() < E.leverApresSortie
    E.leverApresSortie = nil
    if lever then
        timer.Simple(0.05, function() T.Lever(true) end)
    end
end

function T.Rangement(arme)
    if not E.enMain and not E.leve then return end


    if arme ~= nil and IsValid(arme) and arme == armeActive() then return end
    if E.leve then T.Lever(false) end
    E.enMain = false
    T.Tenir.Relacher()
    if KvnTel.Mains then KvnTel.Mains.Rangement() end
    E.verrouA = RealTime() + 30
end





hook.Remove("PlayerButtonDown", "KvnTel_Fleche")
concommand.Add("kvn_telephone", function(ply)
    if not IsValid(ply) or ply ~= LocalPlayer() then return end
    if gui.IsGameUIVisible() or IsValid(vgui.GetKeyboardFocus()) then return end
    if ply:IsTyping() or not ply:Alive() then return end
    local arme = armeActive()
    if arme then
        if E.leve then
            local avant = E.armePrecedente
            if IsValid(avant) and ply:HasWeapon(avant:GetClass()) then input.SelectWeapon(avant) else T.Lever(false) end
        else
            T.Lever(true)
        end
    elseif ply:HasWeapon(ARME) then
        E.armePrecedente = ply:GetActiveWeapon()
        E.leverApresSortie = RealTime() + 2
        input.SelectWeapon(ply:GetWeapon(ARME))
    end
end)


hook.Add("OnPauseMenuShow", "KvnTel_Echap", function()
    if E.leve then
        if E.clavier then



            T.Clavier(false)
        else
            T.Lever(false)
        end
        return false
    end
end)


local function lisse(x) return x * x * (3 - 2 * x) end

local function cible(pos, ang, t, bas, haut)
    bas, haut = bas or POSE_BAS, haut or POSE_HAUT
    local F, R, U = ang:Forward(), ang:Right(), ang:Up()
    local o = LerpVector(t, bas.o, haut.o)
    local a = LerpAngle(t, bas.a, haut.a)

    local p = LocalPlayer()
    local v = math.min(p:GetVelocity():Length2D() / 220, 1) * (1 - t)
    local ct = CurTime()
    o = o + Vector(math.cos(ct * 5.5) * 0.35, math.abs(math.sin(ct * 5.5)) * -0.45, 0) * v
    local c = pos + R * o.x + U * o.y + F * o.z
    local m = Matrix()
    m:SetUnpacked(R.x, U.x, -F.x, c.x, R.y, U.y, -F.y, c.y, R.z, U.z, -F.z, c.z, 0, 0, 0, 1)
    m:Rotate(a)
    return m
end




local voleurSignale = false
local function verifierClic()
    local p = E.html
    if not (IsValid(p) and E.panneauVisible) then return end
    local mx, my = input.GetCursorPos()
    local px, py = p:LocalToScreen(0, 0)
    if mx < px or my < py or mx >= px + p:GetWide() or my >= py + p:GetTall() then return end
    local survol = vgui.GetHoveredPanel()
    local n = survol
    while IsValid(n) do
        if n == p then return end
        n = n:GetParent()
    end
    if not voleurSignale then
        voleurSignale = true
        MsgC(Color(34, 201, 190), "[Kaven Téléphone] ", Color(230, 240, 238), "la page levée était cachée par "
            .. (IsValid(survol) and (tostring(survol.ClassName or survol:GetClassName()) .. " « " .. tostring(survol:GetName()) .. " »") or "rien (curseur hors panneau)")
            .. " : elle repasse devant.\n")
    end
    p:MakePopup()
    p:SetKeyboardInputEnabled(E.clavier == true)
    if not E.clavier then p:KillFocus() end
    p:MoveToFront()
end

local gaucheAvant, droitAvant = false, false
hook.Add("Think", "KvnTel_Anim", function()
    if not IsValid(LocalPlayer()) then return end

    local enMain = armeActive() ~= nil
    if enMain ~= (E.enMain == true) then
        if enMain then T.Deploiement() else T.Rangement() end
    end

    local w = LocalPlayer():GetActiveWeapon()
    local papiers = IsValid(w) and w:GetClass() == "kvn_papiers"
    if E.papiers and not papiers and not enMain then T.Tenir.Relacher() end
    E.papiers = papiers
    local a = E.anim
    if a then
        local k = math.Clamp((RealTime() - a.debut) / DUREE_LEVER, 0, 1)
        E.t = Lerp(lisse(k), a.de, a.vers)
        if k >= 1 then E.anim = nil E.t = a.vers end
    end
    if E.verrouA and RealTime() > E.verrouA then
        E.verrouA = nil
        versPage("verrouiller", true)
    end


    local gauche, droit = input.IsMouseDown(MOUSE_LEFT), input.IsMouseDown(MOUSE_RIGHT)
    if E.leve and E.panneauVisible then
        if droit and not droitAvant then
            T.Lever(false)
        elseif gauche and not gaucheAvant then
            verifierClic()
        end
    end
    gaucheAvant, droitAvant = gauche, droit
end)




function T.Tenir_Regler(r)
    if r.pos then PRISE_POS = r.pos end
    if r.rot then PRISE_ROT = r.rot end
    if r.ang then PRISE_ANG = r.ang end
    if r.monde then
        for k, v in pairs(r.monde) do PRISE_MONDE[k] = v end
    end
    if r.doigts then DOIGTS = r.doigts end
    if r.pouce then POUCE = r.pouce end
    if r.bas then POSE_BAS = r.bas end
    if r.haut then POSE_HAUT = r.haut end
    calculerPrise()
    if T.Tenir then T.Tenir.Relacher() end
end

function T.Tenir_Lire()
    return { pos = PRISE_POS, rot = PRISE_ROT, ang = PRISE_ANG, doigts = DOIGTS, pouce = POUCE, bas = POSE_BAS, haut = POSE_HAUT,
        monde = PRISE_MONDE }
end


T.Tenir = {}


function T.Tenir.Position(pos, ang, t, bas, haut)
    if not E.BhInv then return pos, ang end
    local vm = cible(pos, ang, t or 0, bas, haut) * priseInv * E.BhInv
    return vm:GetTranslation(), vm:GetAngles()
end


function T.Tenir.Matrice(vm)
    local b = vm:LookupBone("ValveBiped.Bip01_R_Hand")
    local h = b and vm:GetBoneMatrix(b)
    if not h then return nil end
    local v = Matrix()
    v:SetTranslation(vm:GetPos())
    v:SetAngles(vm:GetAngles())
    E.Bh = v:GetInverse() * h
    E.BhInv = E.Bh:GetInverse()
    return h * prise
end



local DIRS_MAIN = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }
function T.Tenir.DessinerMains()
    local ply = LocalPlayer()
    local h = ply:GetHands()
    if not IsValid(h) or not IsValid(h:GetParent()) then return end
    local o = ply:EyePos()
    render.SuppressEngineLighting(true)
    for i = 0, 5 do
        local l = render.ComputeLighting(o, DIRS_MAIN[i + 1])
        render.SetModelLighting(i, math.max(l.x, 0.05), math.max(l.y, 0.05), math.max(l.z, 0.05))
    end
    h:DrawModel()
    render.SuppressEngineLighting(false)
end

function T.Tenir.Relacher()
    E.Bh, E.BhInv = nil, nil
    local vm = LocalPlayer():GetViewModel()
    if not IsValid(vm) or not E.osManipules then return end
    for b in pairs(E.osManipules) do
        vm:ManipulateBoneAngles(b, Angle(0, 0, 0))
        vm:ManipulateBoneScale(b, Vector(1, 1, 1))
    end
    E.osManipules = nil
end


function T.Tenir.MatriceMonde(ply)
    local b = ply:LookupBone("ValveBiped.Bip01_R_Hand")
    local h = b and ply:GetBoneMatrix(b)
    return h and (h * priseMonde) or nil, h
end


function T.PositionVue(arme, pos, ang)
    local m = cible(pos, ang, E.t or 0)
    E.mTel = m
    if KvnTel.Mains then KvnTel.Mains.PositionVue(arme, pos, ang, m) end
    return pos, ang
end

function T.PreVue(arme, vm)
    if KvnTel.Mains then KvnTel.Mains.PreVue(arme, vm) end
end

function T.Tenir.Doigts(vm)
    if vm:GetModel() ~= VM_MODELE then return end

    if not E.osManipules then
        E.osManipules = {}
        for i = 0, vm:GetBoneCount() - 1 do
            local n = vm:GetBoneName(i)
            if not string.find(n, "^ValveBiped%.Bip01") then
                vm:ManipulateBoneScale(i, Vector(0, 0, 0))
                E.osManipules[i] = true
            end
        end
        local function os_(n) return vm:LookupBone("ValveBiped.Bip01_R_Finger" .. n) end
        for _, d in ipairs({ "1", "2", "3", "4" }) do
            for j, suffixe in ipairs({ "", "1", "2" }) do
                local b = os_(d .. suffixe)
                if b then
                    vm:ManipulateBoneAngles(b, Angle(0, j == 1 and DOIGTS.base or (j == 2 and DOIGTS.milieu or DOIGTS.bout), 0))
                    E.osManipules[b] = true
                end
            end
        end
        for j, suffixe in ipairs({ "0", "01", "02" }) do
            local b = os_(suffixe)
            if b then vm:ManipulateBoneAngles(b, POUCE[j]) E.osManipules[b] = true end
        end
    end
end


local function materielPage()
    local p = E.html
    if not IsValid(p) or not E.pret then return nil end
    local m = p:GetHTMLMaterial()
    if not m then return nil end
    local tex = m:GetTexture("$basetexture")
    local tw, th = tex and tex:Width() or p:GetWide(), tex and tex:Height() or p:GetTall()
    return m, p:GetWide() / tw, p:GetTall() / th
end

local majTexture = 0
function T.PostVue(arme, vm)
    local m = E.mTel
    if not m then return end
    local p = page()

    if IsValid(p) and not (E.leve and E.t >= 1) and RealTime() - majTexture > 1 / 15 then
        majTexture = RealTime()
        p:UpdateHTMLTexture()
    end



    if KvnTel.Mains then KvnTel.Mains.PostVue(arme, vm, m) end
    local mat, u1, v1 = materielPage()
    KvnTel.Modele.Dessiner(m, { couleur = reglages.couleur, ecran = mat, u1 = u1, v1 = v1, plancher = 0.12, reflet = 0 })


    local a, b2, c = KvnTel.Modele.CoinsEcran()
    local sa, sc = (m * a):ToScreen(), (m * c):ToScreen()
    E.rect = { sa.x, sa.y, sc.x - sa.x, sc.y - sa.y }
end


hook.Add("PostDrawHUD", "KvnTel_Panneau", function()
    local p = E.html
    if not IsValid(p) or not E.enMain then return end
    local r = E.rect
    if not r then return end
    if E.leve and (E.t or 0) >= 0.999 then
        ajusterPanneau(r[1], r[2], r[3], r[4])
        if not E.panneauVisible then
            E.panneauVisible = true
            p:SetPaintedManually(false)
            p:SetMouseInputEnabled(true)



            p:MoveToFront()



            p:MakePopup()
            p:SetKeyboardInputEnabled(E.clavier == true)


            if not E.clavier then p:KillFocus() end
            gui.EnableScreenClicker(true)
        end
    elseif E.panneauVisible then
        E.panneauVisible = false
        p:SetPaintedManually(true)
        p:SetMouseInputEnabled(false)
    end

    if (E.t or 0) > 0 then
        surface.SetDrawColor(4, 12, 16, 70 * E.t)
        surface.DrawRect(0, 0, ScrW(), ScrH())
    end


    if E.panneauVisible then
        local px, py = p:GetPos()
        hook.Run("KvnTel_SousPage", px, py, p:GetWide(), p:GetTall())
    end
end)


function T.PageLevee() return E.panneauVisible == true and E.leve == true and IsValid(E.html) end
function T.AppliActive() return E.appli end


local ecranAutres
function T.DessinerEnMain(arme) end

hook.Add("PostPlayerDraw", "KvnTel_EnMain", function(ply)
    local arme = ply:GetActiveWeapon()
    if not IsValid(arme) or arme:GetClass() ~= ARME then return end
    if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end


    local m = KvnTel.Mains and KvnTel.Mains.MatriceMonde(ply, isfunction(arme.GetLeve) and arme:GetLeve() == true)
    if not m then return end
    local couleur = ply:GetNW2String("kvn_tel_couleur", KvnTel.Modele.CouleurDefaut)
    local mat, u1, v1
    if ply == LocalPlayer() then
        mat, u1, v1 = materielPage()


        if mat then
            ecranAutres = ecranAutres or CreateMaterial("kvn_tel_page_monde", "UnlitGeneric", { ["$basetexture"] = "color/white" })
            ecranAutres:SetTexture("$basetexture", mat:GetTexture("$basetexture"))
            mat = ecranAutres
        end
    end
    KvnTel.Modele.Dessiner(m, { couleur = couleur, ecran = mat, u1 = u1, v1 = v1 })
end)


surface.CreateFont("KvnTel.Aide", { font = "Kaven Texte Moyen", size = math.max(14, math.floor(ScrH() / 1080 * 17)), weight = 400, antialias = true, extended = true })
local aideDebut
function T.AideHUD(arme)
    if E.leve then aideDebut = nil return end
    aideDebut = aideDebut or RealTime()
    local a = math.Clamp(1 - (RealTime() - aideDebut - 5) / 1.5, 0, 1)
    if a <= 0 then return end
    local txt = "Clic gauche : lever le téléphone      Clic droit : le baisser"
    draw.SimpleTextOutlined(txt, "KvnTel.Aide", ScrW() / 2, ScrH() - 74, Color(244, 247, 243, 210 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(7, 17, 21, 170 * a))
end


local matRayon = Material("sprites/light_glow02_add")
local couleurGPS = Color(29, 211, 192)
surface.CreateFont("KvnTel.GPS", { font = "Kaven Texte Fort", size = math.max(15, math.floor(ScrH() / 1080 * 18)), weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnTel.GPSPetit", { font = "Kaven Texte Moyen", size = math.max(13, math.floor(ScrH() / 1080 * 15)), weight = 400, antialias = true, extended = true })

hook.Add("PostDrawTranslucentRenderables", "KvnTel_GPS", function(prof, ciel)
    if ciel or not E.dest then return end
    local p = E.dest.pos
    local base = p - Vector(0, 0, 8)
    local haut = p + Vector(0, 0, 420)
    render.SetColorMaterial()
    render.DrawBeam(base, haut, 6, 0, 1, Color(29, 211, 192, 70))
    render.DrawBeam(base, haut, 2, 0, 1, Color(160, 255, 244, 150))
    render.SetMaterial(matRayon)
    render.DrawSprite(p + Vector(0, 0, 20), 64, 64, Color(29, 211, 192, 180))
end)

local function metres(u)
    local m = u * 0.01905
    if m >= 1000 then return (string.gsub(string.format("%.1f km", m / 1000), "%.", ",")) end
    return (math.floor(m / 5 + 0.5) * 5) .. " m"
end


hook.Add("HUDPaint", "KvnTel_GPS", function()

    if KvnCombat and KvnCombat.EnLutte and KvnCombat.EnLutte(LocalPlayer()) then return end
    if not E.dest then return end
    local ply = LocalPlayer()
    local d = ply:GetPos():Distance(E.dest.pos)
    if d < 180 then
        if T.NotifLocale then T.NotifLocale("plans", "Vous êtes arrivé", E.dest.nom) end
        E.dest = nil
        return
    end
    local k = math.max(0.8, ScrH() / 1080)
    local txt, sous = E.dest.nom, metres(d)
    surface.SetFont("KvnTel.GPS")
    local tw = surface.GetTextSize(txt)
    surface.SetFont("KvnTel.GPSPetit")
    local sw = surface.GetTextSize(sous)
    local bh = 40 * k
    local bw = 44 * k + tw + 12 * k + sw + 18 * k
    local x, y = ScrW() / 2 - bw / 2, 48 * k
    draw.RoundedBox(bh / 2, x, y, bw, bh, Color(8, 22, 27, 215))

    local dir = (E.dest.pos - ply:GetPos()):Angle().y
    local rel = math.rad(math.NormalizeAngle(dir - EyeAngles().y))
    local cx, cy, r = x + 22 * k, y + bh / 2, 9 * k
    local function pt(a, l) return { x = cx - math.sin(a) * l, y = cy - math.cos(a) * l } end
    draw.NoTexture()
    surface.SetDrawColor(couleurGPS)
    surface.DrawPoly({ pt(rel, r * 1.25), pt(rel + 2.5, r), pt(rel + math.pi, r * 0.35), pt(rel - 2.5, r) })
    draw.SimpleText(txt, "KvnTel.GPS", x + 44 * k, y + bh / 2, Color(244, 247, 243), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(sous, "KvnTel.GPSPetit", x + bw - 18 * k, y + bh / 2, Color(150, 214, 206), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end)


timer.Create("KvnTel_MiseAJour", 0.25, 0, function()
    if not E.pret then return end
    E.tic = (E.tic or 0) + 1

    if E.enMain and (E.appli == "plans" or E.appli == "primes") then gpsVersPage() end
    if E.enMain and E.tic % 40 == 0 then versPage("joueur", joueur()) end
end)


local function recevoir(op, f) if op then T.Recevoir[op] = f end end

recevoir(OP.ETAT, function(t)
    E.cache.etat = t
    if t.banque then E.banque = t.banque end
    versPage("etat", t)
end)
recevoir(OP.MSG, function(t) versPage("msg", t) end)
recevoir(OP.NOTIF, function(t)
    versPage("notif", t)
    if not (E.leve and E.t >= 1) and T.Bandeau then T.Bandeau(t.app, t.titre, t.texte) end
    T.Son("recu")
end)
recevoir(OP.PROPOSITION_NUMERO, function(t)
    versPage("proposition", t)
    if not E.leve and T.Bandeau then T.Bandeau("contacts", t.nom or "Numéro", "veut vous donner son numéro. Sortez le téléphone pour répondre.") end
    T.Son("recu")
end)
recevoir(OP.CONTACTS, function(t) versPage("contacts", t) end)
recevoir(OP.BANQUE, function(t) E.banque = t.banque versPage("joueur", joueur()) end)




local function agentPolice(a)
    if type(a) ~= "table" then return nil end
    local n = string.Trim((a.grade ~= nil and tostring(a.grade) or "") .. " " .. (a.nom ~= nil and tostring(a.nom) or ""))
    if n ~= "" then return n end
end


local function dureePolice(s)
    s = math.max(0, math.ceil(tonumber(s) or 0))
    if s < 60 then return s .. "\194\160s" end
    local r = s % 60
    return math.floor(s / 60) .. "\194\160min" .. (r > 0 and string.format("\194\160%02d", r) or "")
end

local function suiviPolice(d)
    if type(d) ~= "table" then return end
    local s = tostring(d.statut or "libre")
    local avant, agentAvant = E.policeStatut, E.policeAgent
    local agent = agentPolice(d.agent)
    E.policeStatut = s
    E.policeAgent = s == "pris" and (agent or agentAvant) or nil

    if avant ~= "attente" and avant ~= "pris" then return end
    local qui = agent or agentAvant
    local titre, texte
    if s == "pris" then
        if avant == "pris" and (agent == nil or agent == agentAvant) then return end
        titre = avant == "pris" and "Un autre agent a pris ton appel" or "Ton appel est pris"
        texte = (qui or "Un agent") .. " arrive vers toi. Reste dans le coin."
    elseif s == "attente" then
        if avant ~= "pris" then return end
        titre, texte = "L'agent a dû repartir", "Ton appel repasse aux autres policiers en service."
    elseif s == "arrive" then
        titre, texte = "L'agent est là", (qui or "L'agent") .. " est à côté de toi."
    elseif s == "clos" then
        titre, texte = "Appel clos", qui and (qui .. " a clos ton appel.") or "La police a clos ton appel."
    elseif s == "expire" then
        local r = tonumber(d.attente) or 0
        titre = "Personne n'a répondu"
        texte = "Aucun agent n'a pu prendre ton appel." .. (r > 0 and (" Tu pourras rappeler dans " .. dureePolice(r) .. ".") or " Tu peux rappeler.")
    elseif s == "annule" then
        local erreur = type(d.erreur) == "string" and d.erreur ~= "" and d.erreur or nil
        if not erreur and (E.policeAnnuleA or -1e9) > RealTime() - 10 then return end
        titre, texte = "Appel annulé", erreur or "Ton appel a été annulé."
    else
        return
    end
    if E.leve and (E.t or 0) >= 1 and E.appli == "police" then return end
    if T.NotifLocale then T.NotifLocale("police", titre, texte) end
end




local function portraitPolice(d)
    local a = d.agent
    if type(a) ~= "table" or type(a.modele) ~= "string" or a.modele == "" then return end
    if type(a.portrait) == "string" and a.portrait ~= "" then return end
    local faire = (KvnPolice and KvnPolice.PortraitDataURL) or (KvnMairie and KvnMairie.PortraitDataURL)
    if not faire then return end
    local cle = a.modele .. "|" .. tostring(a.skin or 0) .. "|" .. tostring(a.bodygroups or "")
    if E.policePortrait == cle then return end
    E.policePortrait = cle
    local nom = tostring(a.nom or "")
    local ok, err = pcall(faire, a.modele, tonumber(a.skin) or 0, type(a.bodygroups) == "string" and a.bodygroups or "", function(url)
        if type(url) == "string" and E.policePortrait == cle then versPage("police_portrait", { nom = nom, portrait = url }) end
    end, 160, 160)
    if not ok then ErrorNoHalt("[Kaven Téléphone] portrait de l'agent : " .. tostring(err) .. "\n") end
end




local TYPES_TIERS = { urssaf = true, urssaf_joueurs = true, urssaf_retour = true, police = true, primes = true }
recevoir(OP.PAGE, function(t)
    local genre = t.type
    if type(genre) ~= "string" or not TYPES_TIERS[genre] then return end
    if not (IsValid(E.html) and E.pret) then
        local debut = "KT.recevoir(" .. string.format("%q", genre) .. ","
        for i = #E.file, 1, -1 do
            if string.sub(E.file[i], 1, #debut) == debut then table.remove(E.file, i) end
        end
    end
    versPage(genre, t.donnees)
    if genre == "police" and type(t.donnees) == "table" then
        suiviPolice(t.donnees)
        portraitPolice(t.donnees)
    end
end)


hook.Add("KvnFx_Pressing", "KvnTel_Pressing", function(t) versPage("pressing", t) end)


function T.NotifLocale(app, titre, texte)
    local t = { app = app, titre = titre, texte = texte }
    versPage("notif", t)
    if not (E.leve and (E.t or 0) >= 1) and T.Bandeau then T.Bandeau(app, titre, texte) end
    T.Son("recu")
end


local function demarrer()

    (KvnAccueil and KvnAccueil.ApresArrivee or function(_, f) f() end)("téléphone", page)
    envoyerTel(OP.DEMANDE_ETAT)
    envoyerTel(OP.DEMANDE_BANQUE)
    if KvnFx and KvnFx.OP then envoyerFx(KvnFx.OP.PRESSING_DEMANDE) end
    if reglages.couleur ~= KvnTel.Modele.CouleurDefaut then envoyerTel(OP.ACTION, { nom = "couleur", donnees = { valeur = reglages.couleur } }) end
end
hook.Add("InitPostEntity", "KvnTel_Demarrer", function() timer.Simple(3, demarrer) end)
if IsValid(LocalPlayer()) and LocalPlayer().Nick then timer.Simple(1, demarrer) end


gameevent.Listen("entity_killed")
hook.Add("entity_killed", "KvnTel_Mort", function(d)
    if d.entindex_killed == LocalPlayer():EntIndex() and E.leve then T.Lever(false) end
end)



concommand.Add("kvn_tel_page", function()
    local function dire(t) MsgC(Color(34, 201, 190), "[Kaven Téléphone] ", Color(230, 240, 238), t .. "\n") end
    local p = E.html
    dire(string.format("page %s, prête %s ; en main %s, levé %s (t %.2f), affichée %s, clavier %s",
        IsValid(p) and "créée" or "ABSENTE", tostring(E.pret == true), tostring(E.enMain == true), tostring(E.leve == true),
        E.t or 0, tostring(E.panneauVisible == true), tostring(E.clavier == true)))
    if IsValid(p) then
        local x, y = p:LocalToScreen(0, 0)
        dire(string.format("panneau %d,%d %dx%d (écran %dx%d) ; souris %s, clavier %s, popup %s, visible %s",
            x, y, p:GetWide(), p:GetTall(), ScrW(), ScrH(), tostring(p:IsMouseInputEnabled()),
            tostring(p:IsKeyboardInputEnabled()), isfunction(p.IsPopup) and tostring(p:IsPopup()) or "?", tostring(p:IsVisible())))
    end
    local r = E.rect
    dire(r and string.format("écran 3D projeté %d,%d %dx%d", r[1], r[2], r[3], r[4]) or "écran 3D jamais projeté")
    local mx, my = input.GetCursorPos()
    local s = vgui.GetHoveredPanel()
    dire(string.format("curseur %d,%d sur %s", mx, my, IsValid(s) and (tostring(s.ClassName or s:GetClassName()) .. " « " .. tostring(s:GetName()) .. " »") or "rien"))
    local e = E.cache and E.cache.etat
    dire(e and string.format("état reçu : numéro %s, %d contacts, %d conversations, %d lieux", tostring(e.moi and e.moi.numero),
        #(e.contacts or {}), #(e.conversations or {}), #(e.lieux or {})) or "état du serveur JAMAIS reçu")
    dire(#E.file .. " message(s) en attente de la page")
end)

