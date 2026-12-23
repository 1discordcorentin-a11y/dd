-- oink.industries
-- lua source: addons/kvn_faussaire/lua/kvn_fx/cl_presse.lua








local F = KvnFx
local OP = F.OP
local C = F.Config
local P = F.Presse or {}
F.Presse = P

local SONS = {
    clic = "garrysmod/ui_click.wav", frappe = "buttons/lightswitch2.wav",
    erreur = "buttons/button10.wav", imprimer = "buttons/button14.wav",
}

local function js(type_, data)
    local code = "KP.recevoir(" .. string.format("%q", type_) .. "," .. util.TableToJSON({ data }) .. "[0])"
    if IsValid(P.html) and P.pret then P.html:RunJavascript(code) else P.file[#P.file + 1] = code end
end


local rtFond, matFond, matJeu
local function photographierFond()
    local w, h = math.ceil(ScrW() / 4), math.ceil(ScrH() / 4)
    rtFond = rtFond or GetRenderTargetEx("kvn_fx_fond_" .. w .. "x" .. h, w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 12, 0, IMAGE_FORMAT_RGB888)
    matFond = matFond or CreateMaterial("kvn_fx_fond_mat", "UnlitGeneric", { ["$basetexture"] = rtFond:GetName() })
    matJeu = matJeu or CreateMaterial("kvn_fx_jeu", "UnlitGeneric", { ["$basetexture"] = "_rt_FullFrameFB" })
    render.UpdateScreenEffectTexture()
    render.PushRenderTarget(rtFond)
        cam.Start2D()
            surface.SetMaterial(matJeu)
            surface.SetDrawColor(255, 255, 255)
            surface.DrawTexturedRect(0, 0, w, h)
        cam.End2D()
    render.PopRenderTarget()
    render.BlurRenderTarget(rtFond, 4, 4, 2)
    P.fondPret = true
end

hook.Add("RenderScreenspaceEffects", "KvnFx_PresseFond", function()
    if P.photo then P.photo = false photographierFond() end
end)

hook.Add("RenderScene", "KvnFx_PresseFond", function()
    if P.ouvert and P.fondPret and P.opaque then
        render.Clear(0, 0, 0, 255, true, true)
        return true
    end
end)


local function tenues()
    local t = {}
    for _, x in ipairs(C.Tenues or {}) do t[#t + 1] = { id = x.id, nom = x.nom, genre = x.genre } end
    return t
end

local function etatPage(etat)
    local e = table.Copy(etat or {})
    e.maintenant = CurTime()
    e.tenues = tenues()
    e.formules = {}
    for i, f in ipairs(C.Formules) do e.formules[i] = { gamme = f.gamme, nom = f.nom, duree = f.duree, impression = f.impression, film = f.film, tenue = f.tenue } end
    local pr = F.DernierPressing
    e.tarifs = pr and pr.atelier and pr.atelier.tarifs or C.TarifsDefaut
    return e
end


local function vignettes()
    for _, t in ipairs(C.Tenues or {}) do
        F.Portrait(t.modele, function(d)
            if d and P.ouvert then js("photo", { cle = "vignette:" .. t.id, dataURL = d }) end
        end, 160, 200)
    end
end


local ACTIONS = {
    pret = function() end,
    choisir_client = function(d)
        P.fiche = nil
        F.Envoyer(OP.PRESSE_CLIENT, { ent = P.ent, commande = tonumber(d.commande), client = tonumber(d.client) })
    end,
    apercu_tenue = function(d)
        local modele
        if d.tenue and F.TenueParId and F.TenueParId[d.tenue] then modele = F.TenueParId[d.tenue].modele
        elseif P.fiche then modele = P.fiche.modele end
        F.Portrait(modele, function(photo)
            if photo then js("photo", { cle = d.tenue and ("tenue:" .. d.tenue) or "client", dataURL = photo }) end
        end)
    end,
    imprimer = function(d)
        d.ent = P.ent
        F.Envoyer(OP.PRESSE_IMPRIMER, d)
        surface.PlaySound(SONS.imprimer)
    end,
    fermer = function() F.FermerPresse() end,
}


local function creer()
    local fen = vgui.Create("EditablePanel")
    fen:SetPos(0, 0)
    fen:SetSize(ScrW(), ScrH())
    fen.Paint = function(self, w, h)
        local a = math.Clamp((SysTime() - (P.ouvertA or 0)) / 0.18, 0, 1)
        P.opaque = a >= 1
        if P.fondPret then
            surface.SetMaterial(matFond)
            surface.SetDrawColor(255, 255, 255, 255 * a)
            surface.DrawTexturedRect(0, 0, w, h)
        end
        surface.SetDrawColor(6, 9, 11, 200 * a)
        surface.DrawRect(0, 0, w, h)
    end
    local z = math.min(ScrW() / 1440, ScrH() / 900)
    local hw, hh = math.floor(1440 * z), math.floor(900 * z)
    local html = vgui.Create("DHTML", fen)
    html:SetSize(hw, hh)
    html:SetPos(math.floor((ScrW() - hw) / 2), math.floor((ScrH() - hh) / 2))
    html:SetAllowLua(false)
    html:AddFunction("gmod", "action", function(nom, json)
        local f = ACTIONS[tostring(nom)]
        if not f then return end
        local d = type(json) == "string" and util.JSONToTable(json) or {}
        local ok, err = pcall(f, d or {})
        if not ok then ErrorNoHalt("[Kaven Faussaire] presse " .. tostring(nom) .. " : " .. tostring(err) .. "\n") end
    end)
    html:AddFunction("gmod", "son", function(nom) local s = SONS[tostring(nom)] if s then surface.PlaySound(s) end end)
    html.OnDocumentReady = function(self)
        self:RunJavascript("document.documentElement.style.zoom=" .. z)
        P.pret = true
        for _, code in ipairs(P.file) do self:RunJavascript(code) end
        P.file = {}
    end
    P.pret = false
    P.file = {}
    html:SetHTML(F.PageHTML and F.PageHTML() or "<body style='background:#0e1113;color:#fff'>Page absente</body>")
    fen:MakePopup()
    fen:SetKeyboardInputEnabled(true)
    fen.OnKeyCodePressed = function(_, k) if k == KEY_ESCAPE then F.FermerPresse() end end
    P.fen, P.html = fen, html
end

function F.FermerPresse()
    if not P.ouvert then return end
    P.ouvert = false
    P.opaque = false
    if IsValid(P.fen) then P.fen:Remove() end
    P.fen, P.html = nil, nil
    if P.ent then F.Envoyer(OP.PRESSE_FERMER, { ent = P.ent }) end
end

hook.Add("OnPauseMenuShow", "KvnFx_Presse", function()
    if P.ouvert then
        F.FermerPresse()
        return false
    end
end)

F.Recevoir[OP.PRESSE_OUVRIR] = function(t)
    P.ent = t.ent
    P.dernierEtat = t.etat
    if not P.ouvert then
        P.ouvert = true
        P.ouvertA = SysTime()
        P.photo = true
        creer()
        timer.Simple(0.5, vignettes)
    end
    js("etat", etatPage(t.etat))
end

F.Recevoir[OP.PRESSE_ETAT] = function(t)
    if not P.ouvert then return end
    P.dernierEtat = t
    if t.fiche then
        P.fiche = t.fiche

        if not t.fiche.sexe and t.fiche.modele then t.fiche.sexe = string.find(string.lower(t.fiche.modele), "female") and "F" or "M" end
        F.Portrait(t.fiche.modele, function(photo)
            if photo then js("photo", { cle = "client", dataURL = photo }) end
        end)
    end
    js("etat", etatPage(t))
end


timer.Create("KvnFx_PresseDistance", 0.5, 0, function()
    if not P.ouvert then return end
    local e = Entity(tonumber(P.ent) or 0)
    if not IsValid(e) or not LocalPlayer():Alive() or LocalPlayer():GetPos():Distance(e:GetPos()) > (C.DistancePresse or 150) + 30 then
        F.FermerPresse()
    end
end)

