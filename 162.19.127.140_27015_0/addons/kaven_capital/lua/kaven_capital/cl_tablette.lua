-- oink.industries
-- lua source: addons/kaven_capital/lua/kaven_capital/cl_tablette.lua












local KC = KavenCapital
KC.Tab = KC.Tab or { file = {} }
local T = KC.Tab


local SONS = {
    clic = "garrysmod/ui_click.wav",
    onglet = "garrysmod/ui_click.wav",
    page = "garrysmod/ui_hover.wav",
    glisse = "garrysmod/ui_hover.wav",
    ouvrir = "garrysmod/ui_return.wav",
    valider = "buttons/button14.wav",
    refus = "buttons/button10.wav",
    reussite = "buttons/bell1.wav",
    echec = "buttons/button10.wav",
    achat = "ambient/levels/labs/coinslot1.wav",
    argent = "ambient/levels/labs/coinslot1.wav",
    dossier = "friends/message.wav",
    alerte = "buttons/button8.wav",
    faillite = "ambient/alarms/warningbell1.wav",
    rang = "friends/friend_online.wav",
    info = "friends/friend_join.wav",
    livraison = "items/ammocrate_close.wav",
}

function KC.Son(nom)
    local s = SONS[nom]
    if s then surface.PlaySound(s) end
end


local function js(code)
    if IsValid(T.html) and T.pret then
        T.html:RunJavascript(code)
    else
        table.insert(T.file, code)
    end
end
KC.JS = js

local function jsJSON(fonction, json)
    js("KC." .. fonction .. "(" .. json .. ")")
end


local function etatVersPage(json)
    T.etatEnAttente = json
    if T.etatPrevu then return end
    T.etatPrevu = true
    timer.Simple(0, function()
        T.etatPrevu = false
        local j = T.etatEnAttente
        T.etatEnAttente = nil
        if j then jsJSON("etat", j) end
    end)
end


local morceaux = {}
local function lireJSON(nom)
    local total = net.ReadUInt(8)
    local index = net.ReadUInt(8)
    local n = net.ReadUInt(32)
    local data = net.ReadData(n)
    if total <= 1 then return util.Decompress(data) or "{}" end
    local m = morceaux[nom]
    if index == 1 or not m then m = {} morceaux[nom] = m end
    m[index] = data
    if index < total then return nil end
    morceaux[nom] = nil
    return util.Decompress(table.concat(m)) or "{}"
end


KC.PointsClient = KC.PointsClient or { depots = {}, sites = {}, receleur = nil }

local function pointsVersJS()
    local p = { depots = {}, sites = {}, receleur = KC.PointsClient.receleur ~= nil }
    for k in pairs(KC.PointsClient.depots) do p.depots[k] = true end
    for k in pairs(KC.PointsClient.sites) do p.sites[k] = true end
    if table.IsEmpty(p.depots) then p.depots = { _ = false } end
    if table.IsEmpty(p.sites) then p.sites = { _ = false } end
    return util.TableToJSON(p)
end



local rtFond, matFond, matEcranJeu
local function preparerFond()
    local w, h = math.ceil(ScrW() / 4), math.ceil(ScrH() / 4)
    local nom = "kcap_fond_" .. w .. "x" .. h
    rtFond = GetRenderTargetEx(nom, w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 12, 0, IMAGE_FORMAT_RGB888)
    matFond = CreateMaterial(nom .. "_mat", "UnlitGeneric", { ["$basetexture"] = rtFond:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
    matEcranJeu = matEcranJeu or CreateMaterial("kcap_ecran_jeu", "UnlitGeneric", { ["$basetexture"] = "_rt_FullFrameFB" })
end

local function photographierFond()
    if not rtFond then preparerFond() end
    render.UpdateScreenEffectTexture()
    render.PushRenderTarget(rtFond)
        cam.Start2D()
            surface.SetMaterial(matEcranJeu)
            surface.SetDrawColor(255, 255, 255)
            surface.DrawTexturedRect(0, 0, rtFond:Width(), rtFond:Height())
        cam.End2D()
    render.PopRenderTarget()
    render.BlurRenderTarget(rtFond, 3, 3, 2)
    T.fondPret = true
end


hook.Add("RenderScreenspaceEffects", "KavenCapital_Fond", function()
    if T.photoDemandee then
        T.photoDemandee = false
        photographierFond()
    end
end)


hook.Add("RenderScene", "KavenCapital_Fond", function()
    if T.ouvert and T.fondPret and T.opaque then
        render.Clear(0, 0, 0, 255, true, true)
        return true
    end
end)


local function envoyer(nom, donnees, req)
    net.Start("kcap_action")
    net.WriteString(nom)
    net.WriteString(donnees or "{}")
    net.WriteUInt(req or 0, 16)
    net.SendToServer()
end
KC.Envoyer = envoyer



local function envoyerRessources(html)
    local paquet, taille = {}, 0
    local function vider()
        if #paquet == 0 then return end
        html:RunJavascript("KC.images({" .. table.concat(paquet, ",") .. "})")
        paquet, taille = {}, 0
    end
    for _, img in ipairs(KC.Ressources and KC.Ressources() or {}) do
        paquet[#paquet + 1] = string.format("%q:%q", img[1], img[2])
        taille = taille + #img[2]
        if taille > 400000 then vider() end
    end
    vider()
end

local function creer()
    if IsValid(T.cadre) then return end
    T.pret = false
    local c = vgui.Create("EditablePanel")
    c:SetPos(0, 0)
    c:SetSize(ScrW(), ScrH())
    c:SetVisible(false)
    c.Paint = function(self, w, h)
        local a = 1
        if T.ouvertA then a = math.Clamp((SysTime() - T.ouvertA) / 0.16, 0, 1) end
        if T.fermetureA then a = 1 - math.Clamp((SysTime() - T.fermetureA) / 0.14, 0, 1) end
        T.opaque = T.ouvert and a >= 1
        if T.fondPret then
            surface.SetMaterial(matFond)
            surface.SetDrawColor(255, 255, 255, 255 * a)
            surface.DrawTexturedRect(0, 0, w, h)
        end
        surface.SetDrawColor(3, 10, 13, 170 * a)
        surface.DrawRect(0, 0, w, h)
    end
    c.Think = function(self)
        if T.fermetureA and SysTime() - T.fermetureA > 0.14 then
            T.fermetureA = nil
            self:SetVisible(false)
        end
    end

    local html = vgui.Create("DHTML", c)
    html:Dock(FILL)
    html:SetAllowLua(false)
    html:AddFunction("gmod", "action", function(nom, donnees, req)
        if type(nom) ~= "string" then return end
        envoyer(nom, type(donnees) == "string" and donnees or "{}", tonumber(req) or 0)
    end)
    html:AddFunction("gmod", "son", function(nom) KC.Son(tostring(nom)) end)
    html:AddFunction("gmod", "fermer", function() KC.FermerTablette() end)
    html:AddFunction("gmod", "pret", function()
        T.pret = true
        envoyerRessources(html)
        html:RunJavascript("KC.catalogue(" .. util.TableToJSON(KC.CatalogueVue()) .. ")")
        html:RunJavascript("KC.points(" .. pointsVersJS() .. ")")
        for _, code in ipairs(T.file) do html:RunJavascript(code) end
        T.file = {}
        html:RunJavascript("KC.visible(" .. (T.ouvert and "true" or "false") .. ")")
    end)
    html:AddFunction("gmod", "renommer", function(id, nom)
        Derma_StringRequest("Enseigne", "Le nom de ton établissement (3 à 24 caractères) :", tostring(nom or ""),
            function(txt) envoyer("renommer", util.TableToJSON({ affaire = tonumber(id), nom = txt }), 0) end,
            nil, "Valider", "Annuler")
    end)
    html:SetHTML(KC.HTML())
    T.cadre, T.html = c, html
end
KC.PreparerTablette = creer

function KC.OuvrirTablette(ecran)
    creer()
    if T.ouvert then
        if ecran then js("KC.ouvrir('" .. string.JavascriptSafe(ecran) .. "')") end
        return
    end
    T.ouvert = true
    T.fermetureA = nil
    T.fondPret = false
    T.opaque = false
    T.photoDemandee = true
    T.ouvertA = SysTime()
    T.cadre:SetVisible(true)
    T.cadre:MakePopup()
    T.cadre:SetKeyboardInputEnabled(true)
    T.html:RequestFocus()
    js("KC.visible(true)")
    if ecran then js("KC.ouvrir('" .. string.JavascriptSafe(ecran) .. "')") end
    envoyer("etat")
    KC.Son("ouvrir")
end

function KC.FermerTablette()
    if not T.ouvert then return end
    T.ouvert = false
    T.opaque = false
    T.ouvertA = nil
    T.fermetureA = SysTime()
    if IsValid(T.cadre) then
        T.cadre:SetMouseInputEnabled(false)
        T.cadre:SetKeyboardInputEnabled(false)
    end
    js("KC.visible(false)")
    envoyer("fermer")
    KC.Son("page")
    timer.Simple(0.2, function()
        if IsValid(T.cadre) and not T.ouvert then
            T.cadre:SetVisible(false)
            T.cadre:SetMouseInputEnabled(true)
        end
    end)
end

function KC.TabletteOuverte()
    return T.ouvert == true
end

local function detruire()
    if IsValid(T.cadre) then T.cadre:Remove() end
    T.cadre, T.html, T.pret, T.ouvert, T.opaque = nil, nil, false, false, false
    T.file = {}
end



timer.Create("KavenCapital_Preparation", 2, 0, function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not KC.EstEntrepreneur then return end
    if KC.EstEntrepreneur(ply) then
        T.horsMetier = 0
        if not IsValid(T.cadre) and KC.HTML then creer() end
    elseif IsValid(T.cadre) and not T.ouvert then
        T.horsMetier = (T.horsMetier or 0) + 2
        if T.horsMetier >= 300 then detruire() end
    end
end)


hook.Add("OnPauseMenuShow", "KavenCapital_Echap", function()
    if T.ouvert then
        js("KC.echap()")
        return false
    end
end)


hook.Add("OnScreenSizeChanged", "KavenCapital_Tablette", function()
    local ouvert = T.ouvert
    detruire()
    rtFond = nil
    if ouvert then KC.OuvrirTablette() end
end)


hook.Add("Think", "KavenCapital_TabletteMort", function()
    if T.ouvert and IsValid(LocalPlayer()) and not LocalPlayer():Alive() then KC.FermerTablette() end
end)
gameevent.Listen("player_hurt")
hook.Add("player_hurt", "KavenCapital_TabletteCoup", function(d)
    if T.ouvert and IsValid(LocalPlayer()) and d.userid == LocalPlayer():UserID() then
        KC.FermerTablette()
        if KC.Toast then KC.Toast({ titre = "Tu te fais attaquer", texte = "La tablette est rangée.", genre = "mauvais", son = "alerte", duree = 4 }) end
    end
end)


net.Receive("kcap_etat", function()
    local json = lireJSON("etat")
    if json then etatVersPage(json) end
end)

net.Receive("kcap_reponse", function()
    local req = net.ReadUInt(16)
    local ok = net.ReadBool()
    local msg = net.ReadString()
    js(string.format("KC.reponse(%d,%s,\"%s\")", req, ok and "true" or "false", string.JavascriptSafe(msg)))
end)

net.Receive("kcap_notif", function()
    local json = lireJSON("notif")
    if not json then return end
    local n = util.JSONToTable(json) or {}
    if T.ouvert then
        jsJSON("notif", json)
        if n.son then KC.Son(n.son) end
    elseif KC.Toast then
        KC.Toast(n)
    end
end)

net.Receive("kcap_resultat", function()
    local json = lireJSON("resultat")
    if not json then return end
    if T.ouvert then
        jsJSON("resultat", json)
    elseif KC.Toast then
        local r = util.JSONToTable(json) or {}
        KC.Toast({ titre = r.titre or "Dossier tranché", texte = (r.choixTxt or "") .. (r.reussi == false and " : raté." or ""), genre = r.reussi == false and "mauvais" or "info", son = "info" })
    end
end)

net.Receive("kcap_points", function()
    local P = { depots = {}, sites = {}, receleur = nil }
    for _ = 1, net.ReadUInt(8) do local k = net.ReadString() P.depots[k] = net.ReadVector() end
    for _ = 1, net.ReadUInt(8) do local k = net.ReadString() P.sites[k] = net.ReadVector() end
    if net.ReadBool() then P.receleur = net.ReadVector() end
    KC.PointsClient = P
    if T.pret then js("KC.points(" .. pointsVersJS() .. ")") end
end)

net.Receive("kcap_ouvrir", function()
    local ecran = net.ReadString()
    KC.OuvrirTablette(ecran ~= "" and ecran or nil)
end)


local STATUTS = { [0] = "tourne", [1] = "stockbas", [2] = "rupture", [3] = "ferme", [4] = "dette", [5] = "pause" }
net.Receive("kcap_resume", function()
    local r = { benefH = net.ReadUInt(32), caisses = net.ReadUInt(32), dossiers = net.ReadUInt(4), affaires = {} }
    local rang = net.ReadUInt(3)
    local rangs = KC.Config and KC.Config.Rangs
    r.rang = rangs and rangs[rang] and rangs[rang].nom or ""
    for i = 1, net.ReadUInt(3) do
        local a = { type = net.ReadString(), nom = net.ReadString() }
        a.statut = STATUTS[net.ReadUInt(3)] or "tourne"
        a.stock = net.ReadUInt(8) / 255
        a.benefH = net.ReadUInt(32)
        r.affaires[i] = a
    end
    r.recu = CurTime()
    KC.Resume = r
end)

concommand.Add("kaven_tablette", function() KC.OuvrirTablette() end)

