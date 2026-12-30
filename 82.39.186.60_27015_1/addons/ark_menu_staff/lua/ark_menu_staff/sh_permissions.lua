-- oink.industries
-- lua source: addons/ark_menu_staff/lua/ark_menu_staff/sh_permissions.lua
-- ============================================================================
--  MENU STAFF ARKAIA — qui peut quoi (partagé)
--
--  Avec SAM (serveur Arkaia) : chaque action a une permission SAM, déclarée ici
--  dans la catégorie « Menu staff » et donnée par défaut au rang indiqué dans
--  MS.Config.PermissionsSAM. On règle ensuite les rangs dans SAM comme d'habitude.
--  Sans SAM (banc local) : niveaux de secours de sh_config (MS.Config.Rangs).
--
--  Le client se sert de MS.Peut pour cadenasser les entrées ; le SERVEUR refait
--  toujours le contrôle à la réception (sv_reseau.lua).
-- ============================================================================

ARK_MS = ARK_MS or {}
local MS = ARK_MS

local function AvecSAM() return sam ~= nil and sam.permissions ~= nil end
MS.AvecSAM = AvecSAM

-- niveau de secours d'un joueur (sans SAM)
function MS.Niveau(ply)
    if not IsValid(ply) then return 0 end
    local n = MS.Config.Rangs[ply:GetUserGroup()]
    if n then return n end
    if ply:IsSuperAdmin() then return 100 elseif ply:IsAdmin() then return 50 end
    return 0
end

--- Le joueur a-t-il la permission `perm` ?
function MS.Peut(ply, perm)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if not perm then return true end
    if AvecSAM() and ply.HasPermission then return ply:HasPermission(perm) == true end
    local rang = MS.Config.PermissionsSAM[perm]
    local requis = MS.Config.Rangs[rang or "superadmin"] or 100
    return MS.Niveau(ply) >= requis
end

--- Ouvre le menu ? Sur Arkaia : le staff au sens d'ark_staff (rangs de sam_ranks + liste blanche),
--- serveur ARK_STAFF_SV.IsStaff, client ARK_STAFF.IsStaffOrWhitelisted. Sinon permission ark_menustaff.
function MS.EstStaff(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if SERVER and ARK_STAFF_SV and ARK_STAFF_SV.IsStaff then return ARK_STAFF_SV.IsStaff(ply) == true end
    if CLIENT and ARK_STAFF and ARK_STAFF.IsStaffOrWhitelisted then return ARK_STAFF.IsStaffOrWhitelisted(ply) == true end
    return MS.Peut(ply, "ark_menustaff")
end

--- `admin` peut-il agir sur `cible` (immunité des rangs) ?
function MS.PeutCibler(admin, cible)
    if not IsValid(admin) or not IsValid(cible) then return false end
    if admin == cible or cible:IsBot() then return true end
    if AvecSAM() and admin.CanTarget then return admin:CanTarget(cible) == true end
    return MS.Niveau(admin) >= MS.Niveau(cible)
end

--- Rang minimum par défaut d'une permission (affiché sous une entrée verrouillée)
function MS.RangRequis(perm)
    return MS.Config.NomsRangs[MS.Config.PermissionsSAM[perm] or "superadmin"] or "Direction"
end

-- Déclaration des permissions dans SAM (catégorie « Menu staff »)
local function DeclarerSAM()
    if not AvecSAM() then return end
    for perm in pairs(MS.Config.PermissionsNouvelles) do
        local rang = MS.Config.PermissionsSAM[perm] or "superadmin"
        if not sam.permissions.exists(perm) then
            sam.permissions.add(perm, "Menu staff", rang)
        end
    end
end
DeclarerSAM()
hook.Add("InitPostEntity", "ArkMS_Permissions", DeclarerSAM)

