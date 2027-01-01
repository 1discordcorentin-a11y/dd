-- oink.industries
-- lua source: addons/lp_incendies/lua/lp_incendies/sh_lance.lua
--[[-------------------------------------------------------------------------
    lp_incendies : lance à incendie (Weapons DLC « fire_hose »), partagé
    L'arme d'origine parcourt TOUTES les entités de la carte (> 3 000 ici) à chaque jet, côté
    serveur et côté client, et n'accepte que les véhicules Source (IsVehicle) : nos engins lp_glide
    n'étaient pas reconnus. Ici : recherche dans un rayon autour du joueur, résultat gardé 1 s,
    engins lp_glide listés dans LPInc.Config.Lance.Vehicules (+ camions et bornes de l'addon).
---------------------------------------------------------------------------]]
local cfg = LPInc.Config.Lance

local function engin(e)
    if not IsValid(e) then return false end
    if e.IsGlideVehicle then return cfg.Vehicules[e:GetClass()] == true end
    if e:GetClass() == "ch_fire_hydrant" then return e.GetWater and e:GetWater() > 0 end
    if e:IsVehicle() then
        return (e.IsFireTruck and e:IsFireTruck()) or (CH_FIRE_WeaponsDLC and CH_FIRE_WeaponsDLC.Config
            and CH_FIRE_WeaponsDLC.Config.FireTruckAllowedModels[string.lower(e:GetModel() or "")]) or false
    end
    return false
end

-- engin à portée (gardé 1 s : une lance tire en continu)
function LPInc.EnginProche(ply)
    local now = CurTime()
    if ply.LPIncEnginT and ply.LPIncEnginT > now then
        if engin(ply.LPIncEngin) and ply.LPIncEngin:GetPos():DistToSqr(ply:GetPos()) <= cfg.Distance ^ 2 then return ply.LPIncEngin end
        if ply.LPIncEngin == false then return nil end
    end
    local trouve = false
    for _, e in ipairs(ents.FindInSphere(ply:GetPos(), cfg.Distance)) do
        if engin(e) and e:GetPos():DistToSqr(ply:GetPos()) <= cfg.Distance ^ 2 then trouve = e break end
    end
    ply.LPIncEngin, ply.LPIncEnginT = trouve, now + 1
    return trouve or nil
end

local function remplacer()
    local W = weapons.GetStored("fire_hose")
    if not W or W.LPIncRemplace then return W ~= nil end
    W.LPIncRemplace = true

    function W:PrimaryAttack()
        local owner = self:GetOwner()
        if not IsValid(owner) then return end
        owner.TruckClose = LPInc.EnginProche(owner)

        if not IsValid(owner.TruckClose) then
            if SERVER and not owner.CantUse then
                owner.CantUse = true
                timer.Simple(3, function() if IsValid(owner) then owner.CantUse = false end end)
                DarkRP.notify(owner, 1, 5, "Il faut être près d'un engin avec citerne (FPTL, CCF, FA, EPAN, VSR) pour utiliser la lance.")
            end
            self:SetNextPrimaryFire(CurTime() + 0.5)
            return
        end

        self:EmitSound(Sound("ambient/wind/wind_hit2.wav"))
        local len = self:SequenceDuration(self:SelectWeightedSequence(ACT_VM_PRIMARYATTACK))
        timer.Simple(len, function()
            if IsValid(owner) and IsValid(self) and owner:GetActiveWeapon() == self and owner:KeyDown(IN_ATTACK) then
                self:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
            end
        end)
        self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
        self:SetNextPrimaryFire(CurTime() + len)

        if SERVER then
            local tr = util.TraceLine({ start = owner:GetShootPos(), endpos = owner:GetShootPos() + owner:GetAimVector() * 400, filter = owner })
            if LPInc.ModeVFire and LPInc.ModeVFire() then
                -- 2.1, avec vFire : Extinguish() tuerait d'un coup tous les foyers de la sphère ; on les arrose avec les
                -- mêmes règles que pour le matériel du dev (sv_vfire.lua)
                LPInc.VF.ArroserAncien(self, owner, tr.HitPos, 150, true)
            else
                for _, v in ipairs(ents.FindInSphere(tr.HitPos, 150)) do
                    if v:GetClass() == "fire" then v:ExtinguishAttack(owner, true) end
                    if v:IsOnFire() then
                        v:Extinguish()
                        if not v:IsPlayer() then v:SetColor(color_white) end
                    end
                end
            end
            local e = owner.TruckClose
            if IsValid(e) and e:GetClass() == "ch_fire_hydrant" then e:SetWater(e:GetWater() - 0.5) end
        end
    end
    return true
end

-- Les armes sont chargées après lua/autorun : au démarrage du mode de jeu, et par minuteur au cas où ce hook ne
-- serait jamais appelé (un autre addon peut couper la chaîne : incident du 30/12). Sans effet une fois en place.
if not remplacer() then
    hook.Add("Initialize", "LPInc.Lance", function() timer.Simple(0, function() remplacer() end) end)
    for _, delai in ipairs({ 0, 1, 5, 15 }) do
        timer.Simple(delai, function() remplacer() end)
    end
end

