-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sh_ark_nt_chargement.lua
-- ───────────────────────────────────────────────────────────────
-- Chargement du code d'origine, dans l'environnement émulé :
--   serveur : sh_skill, skill, baseskill, passif, sv_passif, 7 passifs,
--             sv_combat_methods, sv_skill_methods, puis les 5 natures ;
--   client  : sh_skill, skill, baseskill, puis les 5 natures (leurs parties
--             client : Execute de visée, NW.Subscribe, BindClassValueChange).
-- Fichiers recopiés tels quels (lua/ark_nt/nanos, lua/ark_nt/natures) ; seuls
-- correctifs, chargés après : le hook « TakeDamage » (voir plus bas) et
-- correctifs/futon_10.lua (calcul de projection d'origine invalide).
-- ───────────────────────────────────────────────────────────────

local C = ARK_NTC.Config
local UE = ARK_NTC.UE

-- méthodes de la table GM d'origine (ApplyZone, ScreenShakeZone, GetParticle)
function ARK_NTC.InstallerGM(GM, env)
    if SERVER then
        function GM:ApplyZone(pOwner, tPos, nDistance, fCheck, fCallback)
            return ARK_NTC.ApplyZone(self, pOwner, tPos, nDistance, fCheck, fCallback)
        end
        function GM:ScreenShakeZone(tPos, nRadius, tData) return ARK_NTC.ScreenShakeZone(self, tPos, nRadius, tData) end
    else
        -- repli client d'origine : tous les Shinobi
        function GM:ApplyZone(pOwner, tPos, nDistance, fCheck, fCallback)
            local d2 = nDistance ^ 2
            for _, eChar in ipairs(ARK_NTC.Classes.Shinobi.GetAll()) do
                if eChar ~= pOwner then
                    local n = eChar:GetLocation():DistanceSquared(tPos)
                    if n <= d2 and (not fCheck or fCheck(eChar)) then fCallback(eChar, n) end
                end
            end
        end
        function GM:ScreenShakeZone() end
        function GM:GetParticle(sID) return self.tParticlesIDs[sID] end
    end
end

ARK_NTC.Env = ARK_NTC.CreerEnv()
local env = ARK_NTC.Env

local N = "ark_ntc/nanos/"
ARK_NTC.ChargerFichier(N .. "sh_skill.lua", env, true)
ARK_NTC.ChargerFichier(N .. "skill.lua", env, true)
ARK_NTC.ChargerFichier(N .. "baseskill.lua", env, true)

if SERVER then
    ARK_NTC.ChargerFichier(N .. "passif.lua", env, true)
    ARK_NTC.ChargerFichier(N .. "sv_passif.lua", env, true)
    for _, p in ipairs({"katon_burn", "doton_res", "futon_speed", "raiton_stack", "raiton_stun", "raiton_cloak", "suiton_chakra_steal"}) do
        ARK_NTC.ChargerFichier(N .. "passifs/" .. p .. ".lua", env, true)
    end
    ARK_NTC.ChargerFichier(N .. "sv_combat_methods.lua", env, true)
    ARK_NTC.ChargerFichier(N .. "sv_skill_methods.lua", env, true)

    -- Correctif (écart assumé, voir rapport) : les jutsus et la brûlure Katon
    -- écoutent le hook « TakeDamage » du perso touché (annulation des prisons
    -- Doton_04 / Suiton_04, brûlure éteinte par le Suiton), mais le Damage de la
    -- reconstruction ne l'appelle pas. Il est appelé ici après chaque dégât.
    -- Le multiplicateur C.DEGATS (1 = valeurs d'origine) s'applique à l'entrée.
    local CS = env.CharacterSimple
    local damageOrigine = CS.Damage
    function CS:Damage(nDamage, pAttacker, tSetting)
        local avant = ARK_NTC.DegatCourant
        ARK_NTC.DegatCourant = {pAttacker = pAttacker}
        local ok, n = xpcall(damageOrigine, ARK_NTC.Trace, self, (tonumber(nDamage) or 0) * (C.DEGATS or 1), pAttacker, tSetting)
        ARK_NTC.DegatCourant = avant
        if not ok then
            ARK_NTC.Erreur(n)
            return 0
        end
        if ARK_NTC.NoterDegat then ARK_NTC.NoterDegat(self, n or 0, pAttacker, tSetting) end
        if C.HOOK_TAKEDAMAGE and n and n > 0 then self:CallHook("TakeDamage", pAttacker, n, tSetting) end
        return n
    end
end

for _, nature in ipairs(C.NATURES) do
    ARK_NTC.ChargerFichier("ark_ntc/natures/" .. nature .. ".lua", env, true)
end

-- Correctif de code d'origine (écart assumé, documenté dans le fichier) : Futon_10
-- (cage seule : retire)

-- liste des jutsus de nature (ordre : nature, puis numéro)
function ARK_NTC.ListeJutsus()
    local l = {}
    local BS = env.BaseSkill
    if not BS then return l end
    for sID, o in pairs(BS.GetAll()) do
        local tags = o:GetTags() or {}
        local nature
        for _, n in ipairs(C.NATURES) do
            for _, t in ipairs(tags) do if t == n:upper() then nature = n end end
        end
        -- (03/12, extrait) jutsus hors liste blanche non listés (sh_ark_nt_extrait.lua)
        if nature and ARK_NTC.JutsuAutorise and not ARK_NTC.JutsuAutorise(sID) then nature = nil end
        if nature then l[#l + 1] = {id = sID, nature = nature, rang = o:GetRank(), mudras = o:GetMudras()} end
    end
    local ordre = {}
    for i, n in ipairs(C.NATURES) do ordre[n] = i end
    table.sort(l, function(a, b)
        if a.nature ~= b.nature then return ordre[a.nature] < ordre[b.nature] end
        return a.id < b.id
    end)
    return l
end

local nb = #ARK_NTC.ListeJutsus()
ARK_NTC.Log(string.format("%s : %d jutsus de nature chargés", SERVER and "serveur" or "client", nb))

