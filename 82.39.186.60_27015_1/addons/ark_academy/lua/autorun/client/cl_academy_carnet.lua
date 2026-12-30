-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/client/cl_academy_carnet.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  ARK_ACADEMY — LE CARNET DE LIAISON, CÔTÉ ÉCRAN
--
--  Trois visages, décidés par le SERVEUR et jamais par le client :
--
--    · LE SIEN — on lit, on ne touche à rien, et on peut le PRÉSENTER ;
--    · CELUI QU'ON NOUS PRÉSENTE — on lit, un point c'est tout ;
--    · CELUI D'UN ÉLÈVE, ouvert depuis le bureau — on inscrit et on raye.
--
--  UNE LIGNE RAYÉE RESTE LÀ, BARRÉE, avec le nom de qui l'a rayée. Un carnet
--  dont les pages disparaissent ne prouve rien : ce qu'on veut voir, c'est
--  qu'il s'est passé quelque chose ET que quelqu'un a décidé que ça ne comptait
--  plus.
-- ============================================================================

if SERVER then return end

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.CarnetCL = ARK_ACADEMY.CarnetCL or {}

local CL = ARK_ACADEMY.CarnetCL

local UI, S, PAP

local function Charte()
    if not UI then
        UI  = ARK_UI
        S   = UI and UI.S
        PAP = ARK_ACADEMY.Papier
    end
    return UI and PAP and true or false
end

local ENCRE_VERTE = Color(48, 96, 56)

--- Les natures, et leur encre. Le libellé vient du serveur (`CN.TYPES`) ; ici
--- on ne décide que de la couleur, qui est une affaire d'écran.
local TYPES = {
    { id = "rapport",      nom = "Rapport" },
    { id = "punition",     nom = "Punition" },
    { id = "sanction",     nom = "Sanction" },
    { id = "examen",       nom = "Penalisation d'examen" },
    { id = "absence",      nom = "Absence" },
    { id = "felicitation", nom = "Felicitations" },
}

local function Encre(typ)
    if typ == "felicitation" then return ENCRE_VERTE end
    if typ == "rapport" then return PAP.ENCRE end
    return PAP.ROUGE
end

local function NomType(typ)
    for _, t in ipairs(TYPES) do if t.id == typ then return t.nom end end
    return "Rapport"
end

--- « il y a 3 h », plutôt qu'un horodatage que personne ne lit.
local function Depuis(ts)
    local d = os.time() - (tonumber(ts) or 0)
    if d < 60 then return "a l'instant" end
    if d < 3600 then return "il y a " .. math.floor(d / 60) .. " min" end
    if d < 86400 then return "il y a " .. math.floor(d / 3600) .. " h" end
    return "il y a " .. math.floor(d / 86400) .. " j"
end

-- ── Demander ────────────────────────────────────────────────────────────────

--- Ouvre un carnet. `cid` nil ou 0 = le sien.
function CL.Ouvrir(cid)
    net.Start("ARK_Academie_CarnetOuvrir")
        net.WriteUInt(cid or 0, 24)
    net.SendToServer()
end

--- Le tend à qui on regarde.
function CL.Presenter()
    net.Start("ARK_Academie_CarnetPresenter")
    net.SendToServer()
end

concommand.Add("ark_carnet", function() CL.Ouvrir(0) end)
concommand.Add("ark_carnet_presenter", CL.Presenter)

-- Le serveur a vu `!carnet` dans le chat : il nous demande de le présenter.
-- On repasse par le même chemin que le bouton, viser compris.
net.Receive("ARK_Academie_CarnetPresenter", function() CL.Presenter() end)

-- `!carnet` est attrapé CÔTÉ SERVEUR (sv_academy_carnet.lua). Le faire ici en
-- `OnPlayerChat` serait le lire trop tard : le message est déjà parti au
-- serveur et affiché à toute la salle. La règle du dépôt est constante — une
-- commande de chat s'intercepte dans `PlayerSay`, serveur.

-- ── L'écran ─────────────────────────────────────────────────────────────────

net.Receive("ARK_Academie_CarnetOuvrir", function()
    local cid   = net.ReadUInt(24)
    local nom   = net.ReadString()
    local sien  = net.ReadBool()
    local ecrit = net.ReadBool()
    local lignes = util.JSONToTable(net.ReadString() or "") or {}

    if not Charte() then return end
    if IsValid(CL.Frame) then CL.Frame:Remove() end

    local f = PAP.Fenetre{
        title = "CARNET DE LIAISON",
        sub   = nom .. (sien and "   ·   le votre" or ""),
        w = 820, h = 700, accent = PAP.ROUGE,
    }
    if not IsValid(f) then return end
    CL.Frame = f

    -- ── ce qu'on peut en faire ─────────────────────────────────────────────
    if sien then
        -- LE PRÉSENTER, c'est le geste. On ne le donne qu'au propriétaire.
        local barre = PAP.Bouton(f.Body, "PRESENTER A LA PERSONNE QUE JE REGARDE",
            { style = "primary", h = 52 })
        barre:Dock(BOTTOM)
        barre:DockMargin(0, S(UI.SP.sm), 0, 0)
        barre.DoClick = function()
            PAP.Son("page")
            CL.Presenter()
        end
    elseif ecrit then
        local carte = PAP.Fiche(f.Body, { h = 132, accent = PAP.ROUGE })
        carte:Dock(BOTTOM)
        carte:DockMargin(0, S(UI.SP.sm), 0, 0)
        carte.PaintInner = function(_, w, h)
            PAP.Texte("INSCRIRE AU CARNET", PAP.F("Label"), S(UI.SP.lg), S(12),
                PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        local l2 = vgui.Create("EditablePanel", carte)
        l2:SetTall(S(38))
        l2:Dock(BOTTOM)
        l2:DockMargin(S(UI.SP.lg), 0, S(UI.SP.lg), S(14))

        local l1 = vgui.Create("EditablePanel", carte)
        l1:SetTall(S(38))
        l1:Dock(BOTTOM)
        l1:DockMargin(S(UI.SP.lg), 0, S(UI.SP.lg), S(8))

        local typ = "rapport"

        local inscrire = PAP.Bouton(l2, "INSCRIRE", { style = "danger", h = 38 })
        inscrire:Dock(RIGHT)
        inscrire:SetWide(S(170))

        local detail = PAP.Champ(l2, "Detail (facultatif)", { host = f, h = 38 })
        detail:Dock(FILL)
        detail:DockMargin(0, 0, S(UI.SP.sm), 0)

        local cand = {}
        for _, t in ipairs(TYPES) do cand[#cand + 1] = { nom = t.nom, cid = t.id } end

        local sel = PAP.Selecteur(l1, cand, "Rapport")
        if IsValid(sel) then
            sel:Dock(RIGHT)
            sel:SetWide(S(260))
            sel:DockMargin(S(UI.SP.sm), 0, 0, 0)
            sel.OnSelect = function(_, _, _, id) typ = id end
        end

        local motif = PAP.Champ(l1, "Motif (ex : retard repete, triche a l'examen)",
            { host = f, h = 38 })
        motif:Dock(FILL)

        inscrire.DoClick = function()
            local m = string.Trim(motif:GetValue() or "")
            if m == "" then PAP.Son("rature") return end

            PAP.SonEx("cachet", 96, 0.7)
            net.Start("ARK_Academie_CarnetEcrire")
                net.WriteUInt(cid, 24)
                net.WriteString(typ)
                net.WriteString(m)
                net.WriteString(detail:GetValue() or "")
            net.SendToServer()

            motif:SetValue("")
            detail:SetValue("")
        end
    end

    -- ── les pages ──────────────────────────────────────────────────────────
    local liste = PAP.Defilement(f.Body)
    liste:Dock(FILL)

    if #lignes == 0 then
        PAP.Vide(liste, "Carnet vierge",
            sien and "Rien ne vous est reproche." or "Aucune inscription.")
        return
    end

    for _, l in ipairs(lignes) do
        local raye = l.raye ~= ""
        local col  = raye and PAP.ENCRE_MORTE or Encre(l.type)
        local hauteur = 66 + (l.detail ~= "" and 26 or 0)

        local r = PAP.Ligne(liste, { h = hauteur, accent = raye and nil or col })
        r:Dock(TOP)
        r:DockMargin(0, 0, 0, S(UI.SP.xs))

        -- Rayer : l'auteur, ou le directeur. Le serveur revérifie, l'écran ne
        -- fait que ne pas proposer un bouton qui serait refusé.
        if ecrit and not raye then
            local b = PAP.Bouton(r, "RAYER", { style = "ghost", h = 30 })
            b:Dock(RIGHT)
            b:SetWide(S(110))
            b:DockMargin(S(UI.SP.sm), S(18), S(UI.SP.md), S(18))
            b.DoClick = function()
                PAP.Confirmer{
                    title = "Rayer cette ligne",
                    text  = "Elle restera visible, barree, avec votre nom.",
                    confirm = "RAYER", danger = true,
                    onConfirm = function()
                        PAP.SonEx("rature", 88, 0.7)
                        net.Start("ARK_Academie_CarnetRayer")
                            net.WriteUInt(l.id, 32)
                            net.WriteUInt(cid, 24)
                        net.SendToServer()
                    end,
                }
            end
        end

        r.PaintInner = function(self, w, h)
            if self.W ~= w then
                self.W = w
                self.Motif  = PAP.Clip(l.motif, PAP.F("MainB"), w - S(280))
                self.Detail = l.detail ~= ""
                    and PAP.Clip(l.detail, PAP.F("Petit"), w - S(280)) or nil
            end

            PAP.Texte(string.upper(NomType(l.type)), PAP.F("Label"), S(UI.SP.lg), S(10),
                col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            PAP.Texte(self.Motif, PAP.F("MainB"), S(UI.SP.lg), S(26),
                raye and PAP.ENCRE_MORTE or PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            if self.Detail then
                PAP.Texte(self.Detail, PAP.F("Petit"), S(UI.SP.lg), S(58),
                    PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end

            -- LA RATURE EST UN TRAIT SUR LA LIGNE. On la voit barrée, pas
            -- absente : c'est la différence entre corriger et cacher.
            if raye then
                surface.SetDrawColor(PAP.C(PAP.ROUGE, 150))
                surface.DrawRect(S(UI.SP.lg), S(38), w - S(280), math.max(1, S(2)))
                PAP.Texte("rayee par " .. l.raye, PAP.F("Label"),
                    w - S(UI.SP.lg), h - S(14), PAP.ROUGE,
                    TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
            end

            PAP.Texte(l.auteur .. "  ·  " .. Depuis(l.ts), PAP.F("Label"),
                w - S(UI.SP.lg), S(12), PAP.ENCRE_PALE,
                TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end
    end
end)

