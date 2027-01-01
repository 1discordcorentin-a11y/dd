-- oink.industries
-- lua source: addons/lp_tfa_correctifs/lua/autorun/lp_tfa_correctifs.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_tfa_correctifs 1.0.0 (28/12/2026) — partagé (serveur et client)
    Petites corrections du pack d'armes « LP-TFA ARME » (Workshop) SANS le republier : les fonctions fautives sont
    remplacées dans la définition de l'arme une fois toutes les armes enregistrées. Aucun hook permanent, aucun minuteur
    répété : rien ne tourne en plus pendant le jeu.

    1. Tronçonneuse (tfa_nmrih_chainsaw) — erreur à chaque image pour son porteur :
         lua/weapons/tfa_nmrih_chainsaw/shared.lua:74: attempt to index field 'OwnerViewModel' (a nil value)
       Son Think2 lit self.OwnerViewModel sans vérifier. La base TFA ne remplit ce champ qu'au déploiement de l'arme
       (et le vide quand l'arme est donnée ou échangée) : tant qu'il est vide, l'erreur se répète.
       Correction : même fonction, mais le modèle de vue est retrouvé s'il manque, et on ne fait rien s'il n'existe pas.
---------------------------------------------------------------------------]]
if SERVER then AddCSLuaFile() end

LPTfaCorrectifs = LPTfaCorrectifs or {}
LPTfaCorrectifs.Version = "1.0.0"
LPTfaCorrectifs.Faits = LPTfaCorrectifs.Faits or {}

local function tronconneuse()
    local arme = weapons.GetStored("tfa_nmrih_chainsaw")
    if not arme or arme.LPTfaCorrige or not isfunction(arme.Think2) then return false end
    if not (TFA and TFA.GetStatus) then return false end
    local nomBase = arme.Base or "tfa_nmrimelee_base"
    arme.LPTfaCorrige = true
    arme.LPTfaThink2Origine = arme.Think2
    arme.Think2 = function(self, ...)
        local base = baseclass.Get(nomBase)
        if base and base.Think2 then base.Think2(self) end
        local vm = self.OwnerViewModel
        if not IsValid(vm) then
            local porteur = self:GetOwner()
            vm = IsValid(porteur) and porteur:IsPlayer() and porteur:GetViewModel() or nil
            if not IsValid(vm) then return end
            self.OwnerViewModel = vm
        end
        vm:SetSkin(self:GetStatus() == TFA.GetStatus("NMRIH_MELEE_MOTOR_ATTACK") and 1 or 0)
    end
    return true
end

function LPTfaCorrectifs.Appliquer()
    if tronconneuse() then LPTfaCorrectifs.Faits.tronconneuse = true end
end

-- les armes du Workshop sont enregistrées avant Initialize ; un second passage couvre un chargement tardif
hook.Add("Initialize", "LPTfaCorrectifs", function()
    LPTfaCorrectifs.Appliquer()
    timer.Simple(5, LPTfaCorrectifs.Appliquer)
end)

-- état : lp_tfa_correctifs (console serveur, ou console d'un superadmin)
concommand.Add(SERVER and "lp_tfa_correctifs" or "lp_tfa_correctifs_cl", function(ply)
    if SERVER and IsValid(ply) and not ply:IsSuperAdmin() then return end
    LPTfaCorrectifs.Appliquer()
    local t = "[lp_tfa_correctifs " .. LPTfaCorrectifs.Version .. "] tronçonneuse : " .. (LPTfaCorrectifs.Faits.tronconneuse and "corrigée" or "NON corrigée (arme absente ?)")
    if SERVER and IsValid(ply) then ply:ChatPrint(t) else print(t) end
end)

