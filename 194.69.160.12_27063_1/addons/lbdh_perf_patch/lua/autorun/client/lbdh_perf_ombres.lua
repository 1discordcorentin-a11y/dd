-- oink.industries
-- lua source: addons/lbdh_perf_patch/lua/autorun/client/lbdh_perf_ombres.lua
--[[ ============================================================================
    LBDH perf — ombres des joueurs et des véhicules coupées au loin     [CLIENT]

    POURQUOI : l'ombre d'un joueur ou d'un véhicule est une seconde image de son
    modèle, redessinée quand il bouge. Nos tenues pèsent environ 35 000
    triangles, nos véhicules 60 000 à 140 000. Mesure du 30/09 sur Cavigny : les
    ombres dynamiques coupées rendent 10 à 15 % de FPS.

    Au-delà de PORTEE, l'ombre ne fait plus que quelques pixels, dans le
    brouillard : on la retire chez ce joueur seulement. Elle revient quand
    l'objet se rapproche (marge de 10 % contre le clignotement). Une ombre déjà
    coupée par le serveur n'est jamais rallumée.

    Réglage : lbdh_ombres_distance (0 = ombres partout, comme avant).
============================================================================ ]]

if SERVER then return end

local cv = CreateClientConVar("lbdh_ombres_distance", "1500", true, false,
    "Distance max des ombres des joueurs et véhicules (0 = partout)", 0, 20000)

local PERIODE = 0.1 -- s entre deux lots
local LOT     = 40  -- entités examinées par lot
local TOUR    = 1   -- s au moins entre deux recherches des entités à suivre

local file, prochain = {}, 0

local function concernee(ent)
    if ent:IsPlayer() then return true end
    local classe = ent:GetClass()
    return string.StartWith(classe, "gmod_sent_vehicle_fphysics") or string.StartWith(classe, "lvs_")
        or string.StartWith(classe, "lunasflightschool_") or string.StartWith(classe, "lfs_")
        or string.StartWith(classe, "gred_")
end

local function regler(ent, oeil, portee)
    local loin = portee > 0
        and ent:GetPos():DistToSqr(oeil) > (portee * (ent.lbdhSansOmbre and 1 or 1.1)) ^ 2

    if loin then
        -- le serveur peut renvoyer les effets de l'entité : on repose au besoin
        if not ent:IsEffectActive(EF_NOSHADOW) then
            ent.lbdhSansOmbre = true
            ent:DrawShadow(false)
            ent:DestroyShadow()
        end
    elseif ent.lbdhSansOmbre then
        ent.lbdhSansOmbre = nil
        ent:DrawShadow(true)
        ent:CreateShadow()
    end
end

timer.Create("lbdh_perf_ombres", PERIODE, 0, function()
    local moi = LocalPlayer()
    if not IsValid(moi) then return end

    if #file == 0 then
        if RealTime() < prochain then return end
        prochain = RealTime() + TOUR

        for _, ent in ents.Iterator() do
            if concernee(ent) then file[#file + 1] = ent end
        end
    end

    local oeil, portee = moi:EyePos(), cv:GetFloat()

    for _ = 1, LOT do
        local n = #file
        if n == 0 then return end

        local ent = file[n]
        file[n] = nil

        if IsValid(ent) and ent ~= moi and not ent:IsDormant() then regler(ent, oeil, portee) end
    end
end)

