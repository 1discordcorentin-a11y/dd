-- oink.industries
-- lua source: addons/!_ark_fxscan/lua/autorun/!_cl_ark_fx_scan.lua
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

if not CLIENT then return end

ARK_FxScan = ARK_FxScan or {}
local _pending = ARK_FxScan._pending or {}
ARK_FxScan._pending = nil

local registered = {}

local SCAN_INTERVAL = 0.2

function ARK_FxScan.RegisterBool(nwName, set, onAdd, onRemove)
    registered[#registered + 1] = {
        kind = "bool",
        nw = nwName,
        set = set,
        onAdd = onAdd,
        onRemove = onRemove,
    }
end

function ARK_FxScan.RegisterFloatEnd(nwName, set, onAdd, onRemove)
    registered[#registered + 1] = {
        kind = "floatEnd",
        nw = nwName,
        set = set,
        onAdd = onAdd,
        onRemove = onRemove,
    }
end

function ARK_FxScan.RegisterCustom(checker, set, onAdd, onRemove)
    registered[#registered + 1] = {
        kind = "custom",
        check = checker,
        set = set,
        onAdd = onAdd,
        onRemove = onRemove,
    }
end

function ARK_FxScan.RescanPlayer(ply)
    if not IsValid(ply) then return end
    local now = CurTime()
    for _, r in ipairs(registered) do
        local on
        if r.kind == "bool" then
            on = ply:GetNWBool(r.nw, false)
        elseif r.kind == "floatEnd" then
            on = (ply:GetNWFloat(r.nw, 0) or 0) > now
        else
            on = r.check(ply) and true or false
        end

        if on then
            if not r.set[ply] then
                r.set[ply] = true
                if r.onAdd then r.onAdd(ply) end
            end
        else
            if r.set[ply] then
                r.set[ply] = nil
                if r.onRemove then r.onRemove(ply) end
            end
        end
    end
end

for _, p in ipairs(_pending) do
    if p.kind == "bool" then
        if p.args then ARK_FxScan.RegisterBool(unpack(p.args))
        else ARK_FxScan.RegisterBool(p.nw, p.set, p.onAdd, p.onRemove) end
    elseif p.kind == "floatEnd" then
        if p.args then ARK_FxScan.RegisterFloatEnd(unpack(p.args))
        else ARK_FxScan.RegisterFloatEnd(p.nw, p.set, p.onAdd, p.onRemove) end
    elseif p.kind == "custom" then
        if p.args then ARK_FxScan.RegisterCustom(unpack(p.args))
        else ARK_FxScan.RegisterCustom(p.check, p.set, p.onAdd, p.onRemove) end
    end
end

timer.Create("ARK_FxScan_Tick", SCAN_INTERVAL, 0, function()
    if #registered == 0 then return end

    local now = CurTime()
    -- player.Iterator : meme liste, meme ordre, sans table neuve a chaque balayage (19/12/2026)
    for _, ply in player.Iterator() do
        if not IsValid(ply) then continue end

        for _, r in ipairs(registered) do
            local on
            if r.kind == "bool" then
                on = ply:GetNWBool(r.nw, false)
            elseif r.kind == "floatEnd" then
                on = (ply:GetNWFloat(r.nw, 0) or 0) > now
            else
                on = r.check(ply) and true or false
            end

            if on then
                if not r.set[ply] then
                    r.set[ply] = true
                    if r.onAdd then r.onAdd(ply) end
                end
            else
                if r.set[ply] then
                    r.set[ply] = nil
                    if r.onRemove then r.onRemove(ply) end
                end
            end
        end
    end

    for _, r in ipairs(registered) do
        for ply in pairs(r.set) do
            if not IsValid(ply) then
                r.set[ply] = nil
                if r.onRemove then r.onRemove(ply) end
            end
        end
    end
end)

