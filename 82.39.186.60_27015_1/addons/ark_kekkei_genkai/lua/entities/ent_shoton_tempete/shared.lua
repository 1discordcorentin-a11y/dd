-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_shoton_tempete/shared.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- SHŌTON : TEMPÊTE DE CRISTAL, le vortex. Ce fichier : ce que serveur et clients lisent pareil (rayon, debut, fin,
-- force d'aspiration) et l'ASPIRATION, faite dans le deplacement de la victime (SetupMove) : sa vitesse vers le
-- centre est completee jusqu'a la vitesse voulue, jamais ajoutee a chaque tic (un SetVelocity par tic s'additionne et
-- lance la cible a des milliers d'unites). Le client la predit pour lui-meme, avec les memes valeurs : pas d'a-coup.
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Shōton : Tempête de Cristal"
ENT.Author = "Arkaia"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

-- hauteur au-dessus et au-dessous du centre dans laquelle on est « dans » le vortex
ENT.HAUTEUR = 160
-- la duree pendant laquelle l'explosion reste visible apres la fin
ENT.APRES = 1.6

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Rayon")
    self:NetworkVar("Float", 1, "Debut")
    self:NetworkVar("Float", 2, "Fin")
    self:NetworkVar("Float", 3, "Aspiration")
    self:NetworkVar("Entity", 0, "Lanceur")
end

-- les vortex ouverts, pour l'aspiration (un SetupMove par joueur et par tic ne doit pas chercher les entites)
ARK_SHOTON_TEMPETES = ARK_SHOTON_TEMPETES or {}
local VORTEX = ARK_SHOTON_TEMPETES

function ENT:Actif(now)
    return now >= self:GetDebut() and now < self:GetFin()
end

-- dans le cylindre du vortex ?
function ENT:Contient(pos, marge)
    local c = self:GetPos()
    local dx, dy = pos.x - c.x, pos.y - c.y
    local r = self:GetRayon() + (marge or 0)
    return dx * dx + dy * dy <= r * r and math.abs(pos.z - c.z) <= self.HAUTEUR
end

-- qui l'aspiration peut tirer : vivant, ni le lanceur, ni en noclip / vehicule, ni immunise aux poussees
local function Aspirable(ply, e)
    if not ply:Alive() or ply == e:GetLanceur() then return false end
    if ply:GetMoveType() == MOVETYPE_NOCLIP or ply:InVehicle() then return false end
    if ARK_IsKnockbackImmune and ARK_IsKnockbackImmune(ply) then return false end
    return true
end

local ACCEL = 2600
hook.Add("SetupMove", "ArkShotonTempete_Aspiration", function(ply, mv)
    if next(VORTEX) == nil then return end
    if CLIENT and ply ~= LocalPlayer() then return end
    local now = CurTime()
    for e in pairs(VORTEX) do
        if not IsValid(e) then
            VORTEX[e] = nil
        elseif e:Actif(now) and Aspirable(ply, e) then
            local p, c = mv:GetOrigin(), e:GetPos()
            local dx, dy = c.x - p.x, c.y - p.y
            local d = math.sqrt(dx * dx + dy * dy)
            local R = e:GetRayon()
            if d > 20 and d <= R and math.abs(p.z - c.z) <= e.HAUTEUR then
                -- forte au bord, douce pres du centre (pas d'oscillation autour du coeur)
                local voulu = e:GetAspiration() * math.Clamp(d / (R * 0.5), 0.2, 1)
                dx, dy = dx / d, dy / d
                local v = mv:GetVelocity()
                local radial = v.x * dx + v.y * dy
                if radial < voulu then
                    local ajout = math.min(voulu - radial, ACCEL * FrameTime())
                    v.x, v.y = v.x + dx * ajout, v.y + dy * ajout
                    mv:SetVelocity(v)
                end
            end
        end
    end
end)

