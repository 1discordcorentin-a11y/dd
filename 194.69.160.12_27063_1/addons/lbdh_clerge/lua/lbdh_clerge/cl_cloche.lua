-- oink.industries
-- lua source: addons/lbdh_clerge/lua/lbdh_clerge/cl_cloche.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · cloche (client) : coups joués en 3D, menu de sonnerie
    ---------------------------------------------------------------------------
    Menu refait le 10/11 avec LimuleLib v3 : fenêtre de K.Fenetre (cl_theme.lua),
    une ligne par sonnerie (icône Phosphor, nom, description) dessinée par les
    primitives de la lib, casse normale. Avant : DFrame, DButton peints à la
    main, DLabel, noms en capitales.
    Même disposition : les quatre sonneries l'une sous l'autre (le tocsin en
    rouge), et dessous la ligne qui dit si la cloche vibre encore.
-----------------------------------------------------------------------------]]

local L = LBDH_Clerge
local K = L.UI

-- Une nouvelle sonnerie d'une cloche annule les coups encore prévus de la
-- précédente (génération par cloche).
local generations = {}

net.Receive("lbdh_clerge_cloche", function()
    local ent = net.ReadEntity()
    local motif = net.ReadString()
    if not IsValid(ent) or not L.MotifsCloche[motif] then return end

    local id = ent:EntIndex()
    generations[id] = (generations[id] or 0) + 1
    local gen = generations[id]

    for _, coup in ipairs(L.CoupsCloche(motif, L.Sons.Reels())) do
        timer.Simple(coup.t, function()
            if generations[id] ~= gen or not IsValid(ent) then return end
            local hauteur = coup.p * (1 + (math.random() - 0.5) * 0.01)
            L.Sons.Jouer(coup.e or "cloche", ent:GetPos(), coup.v, hauteur, 900)
        end)
    end
end)

--[[---------------------------------------------------------------------------
    MENU
-----------------------------------------------------------------------------]]

local ICONES = { angelus = "bell-simple-ringing", messe = "bell-ringing", glas = "bell", tocsin = "siren" }

local function ouvrir(ent, reste)
    local UI = K.v3()
    if not UI then return K.SansLib() end

    local S = UI.S
    local finRepos = CurTime() + reste
    local ligneH, ecart = 60, 8

    local fr = K.Fenetre(UI, {
        cle = "Cloche", w = 460, h = 80 + #L.OrdreMotifs * (ligneH + ecart) + 26 + 20,
        icone = "bell-ringing", titre = "Sonner la cloche", aide = K.Paroisse(),
        refaire = function()
            if IsValid(ent) then ouvrir(ent, math.max(0, finRepos - CurTime())) end
        end,
        penser = function(s)
            if not IsValid(ent) then s.Fermer() end
        end,
        -- sous les sonneries : la cloche vibre encore, ou l'invitation à choisir
        peindre = function(s, Co)
            local r = finRepos - CurTime()
            local cx, cy = s.bx + s.W / 2, s.by + s.H - s.pad - S(11)
            if r > 0 then
                UI.TextMid("La cloche vibre encore : " .. math.ceil(r) .. " s", UI.Font(13, 500), cx, cy, Co.Bad, TEXT_ALIGN_CENTER)
            else
                UI.TextMid("Choisissez une sonnerie.", UI.Font(13, 500), cx, cy, Co.Text3, TEXT_ALIGN_CENTER)
            end
        end,
    })

    local liste = vgui.Create("Panel", fr)
    liste:SetPos(fr.bx + fr.pad, fr.hautY)
    liste:SetSize(fr.W - 2 * fr.pad, #L.OrdreMotifs * S(ligneH + ecart))

    for _, id in ipairs(L.OrdreMotifs) do
        local m = L.MotifsCloche[id]
        K.LigneChoix(UI, liste, {
            titre = m.nom, detail = m.aide, icone = ICONES[id] or "bell", rouge = id == "tocsin", haut = ligneH,
            clic = function()
                if not IsValid(ent) then return end
                net.Start("lbdh_clerge_cloche_sonner")
                    net.WriteEntity(ent)
                    net.WriteString(id)
                net.SendToServer()
                fr.Fermer()
            end,
        })
    end
end

net.Receive("lbdh_clerge_cloche_menu", function()
    local ent = net.ReadEntity()
    local reste = net.ReadFloat()
    if not IsValid(ent) then return end
    ouvrir(ent, reste)
end)

