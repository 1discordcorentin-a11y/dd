-- oink.industries
-- lua source: addons/lp_incendies/lua/lp_incendies/sh_interventions.lua
local I = LPInc
function I.EnIntervention(p)
    return IsValid(p) and p:Alive() and LPMod and LPMod.EnService(p)
        and LPMod.Peut(p, LPMod.Acces.service) == true
end

function I.GestionGlobale(p)
    return I.EnIntervention(p) and table.HasValue(LPMod.Config.Admins, p:GetUserGroup())
end

function I.CibleFeu(e)
    if not IsValid(e) then return end
    if e:GetClass() == "fire" or e:IsPlayer() or e.IsGlideVehicle or e:IsVehicle() then
        local parent = e:GetParent()
        if e:IsVehicle() and IsValid(parent) and parent.IsGlideVehicle then return parent end
        return e
    end
    local parent = e:GetParent()
    if IsValid(parent) and parent.IsGlideVehicle then return parent end
end

function I.Brule(e)
    if not IsValid(e) then return false end
    if e:GetClass() == "fire" then return not e.LPMort end
    return e:IsOnFire() or (e.IsGlideVehicle and e.GetIsEngineOnFire and e:GetIsEngineOnFire()) == true
end

-- Les entités fire sont non solides. Chercher la flamme la plus proche du rayon visible.
function I.ViseeFeu(p, tr, portee)
    local cible = I.CibleFeu(tr.Entity)
    if I.Brule(cible) then return cible end
    local oeil, axe = p:EyePos(), p:GetAimVector()
    local limite = math.min(portee, oeil:Distance(tr.HitPos) + 20)
    local choix, score
    for _, f in ipairs(ents.FindByClass("fire")) do
        if not f.LPMort and not (CLIENT and f:IsDormant()) then
            local pos = f:GetPos() + Vector(0,0,16)
            local dist = (pos - oeil):Dot(axe)
            if dist > 0 and dist <= limite then
                local ecart = pos:DistToSqr(oeil + axe * dist)
                -- À visée équivalente, prendre le premier foyer sur la ligne de vue.
                local poids = ecart + dist * 0.01
                if ecart <= 32*32 and (not score or poids < score) and
                    not util.TraceLine({start=oeil,endpos=pos,filter=p,mask=MASK_SHOT}).Hit then
                    choix, score = f, poids
                end
            end
        end
    end
    return choix
end

if CLIENT then
    hook.Add("LPHud_CibleAction", "LPInc.Visee", function(p,tr)
        if not I.EnIntervention(p) then return end
        local f = I.ViseeFeu(p,tr,LPHud.Config.Actions.Distance or 140)
        if IsValid(f) and f:GetClass()=="fire" then return f end
    end)
end

if not (LPHud and LPHud.Actions) then return end
local function ajouter(id, nom, ordre)
    LPHud.Actions.Ajouter("staff_feu_" .. id, {
        nom = nom, ordre = ordre, icone = "warning", staff = true,
        cible = function(e)
            local cible = I.CibleFeu(e)
            if not cible then return false end
            local typeFeu = cible:GetClass()=="fire" and "foyer" or (cible:IsPlayer() and "joueur" or "vehicule")
            return id == typeFeu or id == "zone"
        end,
        disponible = function(p,e) return I.EnIntervention(p) and I.Brule(I.CibleFeu(e)) end,
        executer = function(p,e)
            if I.EteindreVisee then I.EteindreVisee(p, id == "zone" and 300 or nil, e) end
        end
    })
end
ajouter("foyer","Éteindre le feu",81)
ajouter("joueur","Éteindre le joueur",82)
ajouter("vehicule","Éteindre le véhicule",83)
ajouter("zone","Éteindre la zone (300 u)",84)

