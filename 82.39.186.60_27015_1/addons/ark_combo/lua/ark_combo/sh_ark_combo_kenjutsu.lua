-- oink.industries
-- lua source: addons/ark_combo/lua/ark_combo/sh_ark_combo_kenjutsu.lua
-- Variante jouable du projet utilisateur kenjutsu_test. Le JSON reste intact.
-- Trois frappes puis un seul impact de finisher : quatre clics, quatre impacts.
local combo = {practice=true, range=85, hull=12, clips={}, events={},
    -- Garde de repos Rengoku du pack monte : boucle native, 81 images a 30 Hz.
    -- Les baseguard sont des blocages, pas des attentes ; aucun pas n'est remplace.
    guardSequence="arkaia_rengoku_a_p0012_v00_c00_basenut01_1", guardDuration=80/30, recoveryBuffer=0.15,
    trailStyle="ribbon"}
local cursor = 0
local soundRoot = "ark_combo/kenjutsu/"
local hitParticles={"arkaia_hit_01","arkaia_hit_02","arkaia_hit_01","arkaia_hit_03_v3"}
ARK_COMBO.PracticeHitParticles={}
-- Même PCF monté et précaché dans les deux realms. Effets ponctuels du pack,
-- pas de particule attachée qui continuerait à émettre après le contact.
local particleFile="particles/arkaia_hit_ken.pcf"
if game and game.AddParticles and PrecacheParticleSystem and file.Exists(particleFile,"GAME") then
    game.AddParticles(particleFile)
    for _,name in ipairs(hitParticles) do
        if not ARK_COMBO.PracticeHitParticles[name] then
            PrecacheParticleSystem(name);ARK_COMBO.PracticeHitParticles[name]=true
        end
    end
end
local function Clip(suffix, raw, rate, cin, cout, cancel, blend, markers, final)
    local index = #combo.clips + 1
    local c = {seq=string.sub(suffix,1,7)=="arkaia_" and suffix
            or "toshi_arkaia_chudan_attack_"..suffix.."_attacker",
        layer=1, start=cursor, dur=raw*(cout-cin)/rate, rate=rate,
        cycleIn=cin, cycleOut=cout, cancelAt=cancel, blendIn=blend,
        blendCurve="smooth", blendOut=final and 0.22 or 0.17,
        finisher=final or false, hits={},
        lunge=final and 11 or 7, lungeDuration=final and 0.18 or 0.16}
    for n, m in ipairs(markers) do
        local last = final and n == #markers
        local at = (m[1]-raw*cin)/rate
        local hit = {at=at, swingAt=math.max(0.025,at-0.10),
            reaction=m[2], finisher=last,
            contactPause=last and 0.055 or 0.022,
            knockback=last and 22 or (final and 2 or 4),
            kbDuration=last and 0.22 or 0.12, kbSpeed=last and 145 or 55,
            impactEffect="BloodImpact", impactParticle=hitParticles[index],
            soundPitch=last and 94 or (index==2 and 103 or 100),
            swingPitch=last and 74 or (index==2 and 84 or 80),
            swingVolume=last and 0.78 or 0.65, impactVolume=last and 0.68 or 0.52,
            swingSound=soundRoot.."pack_woosh_0"..index..".wav", impactSound=soundRoot.."hit_0"..index..".wav"}
        c.hits[n]=hit
        combo.events[#combo.events+1]={kind="hit",clip=index,t=cursor+at,reaction=m[2]}
    end
    c.hitAt, c.swingAt, c.reaction = c.hits[1].at, c.hits[1].swingAt, c.hits[1].reaction
    combo.clips[index]=c
    combo.duration=cursor+c.dur
    cursor=cursor+c.dur*cancel
end

-- Les marqueurs sont ceux du projet, convertis en temps source avant retiming.
-- Les queues neutres sont rognées ; la dernière frappe garde sa récupération.
Clip("upslash",1.7,1.35,0.025,0.70,0.70,0.10,
    {{0.481012658,"m1_recu_gauche"}})
Clip("downslash",1.7,1.40,0.025,0.70,0.70,0.115,
    {{1.195-0.8334375,"m1_recu_droite"}})
-- Coup 3 : taille horizontale, arrêt avant le retour superflu de la lame.
-- Coup 4 : coupe descendante avec appui. Repères pris sur les os du vrai modèle
-- dans Source (dev/cl_sample_kenjutsu.lua), pas repris de l'ancien finisher.
Clip("arkaia_m_sd_attack_sword_06_slashinghorizontally_right",43/30,1.20,0.02,0.44,0.85,0.11,
    {{0.315,"m1_recu_gauche"}})
Clip("arkaia_m_sd_attack_sword_06_verticalslashing",49/30,1.20,0.03,0.52,1,0.12,
    {{0.485,"kenjutsu_recu_sol"}},true)

-- Séquences réellement présentes dans le pack Arkaia. Lecture bornée : même
-- si le MDL porte le flag loop, aucun cycle de chute ne se répète.
local fallDuration, riseDuration, overlap = 1/1.6, 0.6/1.5, 0.06
ARK_COMBOS.kenjutsu_recu_sol = {
    reaction=true, knockdown=true, duration=fallDuration+riseDuration-overlap,
    anchorSequence="arkaia_m_beaten_downtofloor", anchorCycle=0,
    clips={
        {seq="arkaia_m_beaten_downtofloor", layer=1, start=0,
         dur=fallDuration, rate=1.6, cycleIn=0, cycleOut=0.999,
         cancelAt=1, blendIn=0.055, blendCurve="smooth"},
        {seq="arkaia_m_getup", layer=1, start=fallDuration-overlap,
         dur=riseDuration, rate=1.5, cycleIn=0, cycleOut=0.999,
         cancelAt=1, blendIn=overlap, blendCurve="smooth"}
    }, events={}
}

ARK_COMBOS.kenjutsu_m1_fluide=combo
-- Ces séquences contiennent une course dans leurs os, non dans la collision.
-- L'engagement réel vient du mouvement serveur ; ne pas le compter deux fois.
combo.anchorSequence=combo.clips[1].seq
combo.anchorCycle=combo.clips[1].cycleIn
ARK_COMBO.PracticeComboName="kenjutsu_m1_fluide"

