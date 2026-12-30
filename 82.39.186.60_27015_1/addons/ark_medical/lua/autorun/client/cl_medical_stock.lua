-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_stock.lua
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
--  ARK_MEDICAL — remettre un médicament (client)
--
--  Le comptoir ne montre plus une réserve à distance : il montre CE QUE LE
--  SOIGNANT A DANS SON SAC. Les boîtes viennent des cartons livrés à l'hôpital,
--  qu'il est allé chercher lui-même — c'est de la main à la main que ça se
--  passe, et le patient est facturé au prix du village.
--
--  Le client connaît déjà son propre inventaire : le serveur ne lui envoie que
--  le multiplicateur tarifaire de l'hôpital du patient. La case annoncée n'est
--  qu'une intention — c'est le serveur qui lit ce qu'elle contient.
-- ============================================================================

if not CLIENT then return end

ARK_MEDICAL_STOCK = ARK_MEDICAL_STOCK or {}

local matCache = {}

local function Icone(stem)
    if not stem or stem == "" then return nil end
    local m = matCache[stem]
    if not m or m:IsError() then
        m = Material("slayn/arkaia/arkaia_pharmacie/" .. stem .. ".png", "smooth mips noclamp")
        matCache[stem] = m
    end
    return (not m:IsError()) and m or nil
end

--- Les médicaments du sac du joueur local, case par case.
--- Une case = une ligne : deux piles du même produit dans deux cases restent
--- deux lignes, parce que c'est LA CASE qui part au serveur.
local function MesMedicaments()
    local out = {}
    local bag = ArkInventory and ArkInventory.ClientData
        and ArkInventory.ClientData.bag
    if not bag then return out end

    for slot, entry in pairs(bag) do
        local m = entry and entry.item and ARK_MEDICAL.Pharmacie
            and ARK_MEDICAL.Pharmacie.Par and ARK_MEDICAL.Pharmacie.Par[entry.item]
        -- le bocal d'yeux se greffe au bloc, il ne passe pas au comptoir
        if m and not m.greffe then
            out[#out + 1] = { slot = slot, m = m, qty = entry.qty or 1 }
        end
    end

    table.sort(out, function(a, b) return a.m.nom < b.m.nom end)
    return out
end

--- Ouvre (ou rafraîchit) le comptoir pour ce patient.
---
--- Une remise renvoie ce message : la fenêtre est alors REMPLIE À NOUVEAU, pas
--- recréée. La détruire recentrerait la fenêtre, perdrait le défilement et
--- rejouerait son ouverture à chaque boîte remise.
function ARK_MEDICAL_STOCK.Ouvrir(patient, data)
    local UI = ARK_UI
    if not UI then return end
    -- un rafraîchissement (après une anesthésie, un réveil) ne rouvre pas un
    -- comptoir que le soignant a fermé entre-temps
    if data.maj and not IsValid(ARK_MEDICAL_STOCK.Frame) then return end

    local cur   = data.cur or "ryos"
    local pm    = tonumber(data.pm) or 1
    local liste = MesMedicaments()

    local f = ARK_MEDICAL_STOCK.Frame
    if IsValid(f) then
        f.Body:Clear()
    else
        f = UI.Frame{
            title = "REMETTRE UN MEDICAMENT",
            sub = "Votre sac" .. ((data.vil or "") ~= ""
                and ("  ·  tarif de " .. data.vil) or ""),
            w = 720, h = 640, accent = UI.CYAN,
        }
        ARK_MEDICAL_STOCK.Frame = f
    end

    if #liste == 0 then
        UI.Empty(f.Body, "AUCUN MEDICAMENT SUR VOUS",
            "Les cartons de l'hopital se ramassent sur le quai de livraison.")
        return
    end

    local sc = UI.Scroll(f.Body)
    sc:Dock(FILL)

    -- L'ANESTHESIE SE FAIT D'ICI. Un anesthesiant sur un patient allonge
    -- s'administre (ENDORMIR) ; un stimulant reveille celui qui dort. Le
    -- serveur revérifie tout : ces boutons ne sont qu'une proposition.
    local auLit = IsValid(patient) and IsValid(patient:GetNWEntity("ArkMed_BedEnt"))
    local dort  = IsValid(patient) and patient:GetNWFloat("ArkMed_Sommeil", 0) > CurTime()

    for _, e in ipairs(liste) do
        local m = e.m
        local geste = (auLit and m.effet == "sommeil" and not dort) and 1
            or ((auLit and m.effet == "stimulant" and dort) and 2 or nil)
        -- Tout ce qui est constant se calcule ICI, une fois. Le PaintInner
        -- tourne soixante fois par seconde : il ne doit plus rien concatener
        -- ni retailler (OPTIMISATION.md §2).
        local libQte  = "x" .. e.qty
        local libPrix = math.max(1, math.Round(ARK_MEDICAL.Pharmacie.Prix(m) * pm))
            .. " " .. cur

        local r = UI.Row(sc, { h = 82, clickable = false })
        r.Mat = Icone(m.icone)
        r.Desc = m.desc or ""
        r.DescW = -1

        r.PaintInner = function(_, w, h)
            local pad = UI.S(UI.SP.md)

            if r.Mat then
                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(r.Mat)
                surface.DrawTexturedRect(pad, (h - UI.S(56)) * 0.5, UI.S(56), UI.S(56))
            end

            local tx = pad + UI.S(56) + UI.S(UI.SP.md)
            -- la coupe du descriptif ne se refait qu'au changement de largeur
            if r.DescW ~= w then
                r.DescW = w
                r.DescClip = UI.Clip(r.Desc, UI.F("Tiny"),
                    w - tx - UI.S(geste and 370 or 230))
            end

            draw.SimpleText(m.nom, UI.F("BodyB"), tx, h * 0.5 - UI.S(16),
                UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(r.DescClip, UI.F("Tiny"), tx, h * 0.5 + UI.S(12),
                UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            local nx = w - UI.S(geste and 290 or 150)
            draw.SimpleText(libQte, UI.F("Num"), nx, h * 0.5,
                UI.TEXT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            draw.SimpleText(libPrix, UI.F("Tiny"), nx,
                h * 0.5 + UI.S(20), UI.GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        local b = UI.Button(r, "REMETTRE", {
            style = geste and "ghost" or "primary",
            onClick = function()
                if not IsValid(patient) then return end
                net.Start("ARK_MED_Stock_Give")
                net.WriteEntity(patient)
                net.WriteUInt(e.slot, 16)
                net.SendToServer()
            end,
        })
        b:Dock(RIGHT)
        b:SetWide(UI.S(126))
        b:DockMargin(0, UI.S(16), UI.S(16), UI.S(16))

        if geste then
            local g = UI.Button(r, geste == 1 and "ENDORMIR" or "REVEILLER", {
                style = "primary",
                onClick = function()
                    if not IsValid(patient) then return end
                    net.Start("ARK_MED_Anes_Act")
                    net.WriteEntity(patient)
                    net.WriteUInt(e.slot, 16)
                    net.WriteUInt(geste, 2)
                    net.SendToServer()
                end,
            })
            g:Dock(RIGHT)
            g:SetWide(UI.S(130))
            g:DockMargin(0, UI.S(16), UI.S(10), UI.S(16))
        end
    end
end

net.Receive("ARK_MED_Stock_List", function()
    local patient = net.ReadEntity()
    local data = util.JSONToTable(net.ReadString() or "") or {}
    ARK_MEDICAL_STOCK.Ouvrir(patient, data)
end)

