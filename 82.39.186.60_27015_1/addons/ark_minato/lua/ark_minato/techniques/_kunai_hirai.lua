-- oink.industries
-- lua source: addons/ark_minato/lua/ark_minato/techniques/_kunai_hirai.lua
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

local E = ARK_MINATO
local K = E.KUNAI_HIRAI or {}
E.KUNAI_HIRAI = K
K.modele = "models/slayn/arkaia/arkaia_hirai/minato/kunai_hiraishin.mdl"
K.modele_commun = "models/slayn/arkaia/arkaia_hirai/commun/kunai_wkni.mdl"

K.ECHELLE_DONNEES = 1.397
K.echelle_vol = 0.46
K.echelle_main = 0.46

function K.Recul(enfonce) return (13.9 - (enfonce or 0) / K.ECHELLE_DONNEES) * K.echelle_vol end
K.enfonce_corps = 5
K.recul = 13.961 * 0.436651
K.pcf = "particles/arkaia_minato_hirai_trainees.pcf"
K.trainees = {
    kunai = "arkaia_minato_hirai_trainee_kunai", csk = "arkaia_minato_hirai_trainee_csk", saisie = "arkaia_minato_hirai_trainee_saisie",
    cmb01 = "arkaia_minato_hirai_trainee_cmb01", cmb03 = "arkaia_minato_hirai_trainee_cmb03", cmb20 = "arkaia_minato_hirai_trainee_cmb20",
}
K.vie = { kunai = 5 / 30, csk = 10 / 30, saisie = 5 / 30, cmb01 = 17 / 30, cmb03 = 24 / 30, cmb20 = 22 / 30 }
game.AddParticles(K.pcf)
for _, s in pairs(K.trainees) do ARK_AA.PrecacheSysteme(s) end
util.PrecacheModel(K.modele)
util.PrecacheModel(K.modele_commun)

if CLIENT then

    function K.Dessiner(ent)
        local a = ent:GetAngles()
        local r = Angle(a.p, a.y, a.r)
        r:RotateAroundAxis(r:Right(), -90)
        local s = ent:GetModelScale() or 1
        ent:SetRenderOrigin(ent:GetPos() - a:Forward() * (K.recul * s / K.ECHELLE_DONNEES))
        ent:SetRenderAngles(r)
        ent:SetupBones()
        ent:DrawModel()
        ent:SetRenderOrigin()
        ent:SetRenderAngles()
    end
    return
end

function E.KunaiHirai(ctx, o)
    o = o or {}
    o.modele = o.modele or K.modele
    if o.echelle == nil then o.echelle = K.echelle_vol end
    local k = E.Kunai(o)
    if not IsValid(k) then return k end
    if o.trainee ~= false and ctx then
        local cle = o.trainee or "kunai"
        k.ArkTrainee = ctx:Fx(K.trainees[cle], { ent = k, libre = true, cp1 = 1 })
    end
    return k
end

function E.TraineeCoup(ctx, cle, ent)
    return ctx:Fx(K.trainees[cle], { ent = ent or ctx.ply, duree = (K.vie[cle] or 1) + 0.2, libre = true, cp1 = 1 })
end

