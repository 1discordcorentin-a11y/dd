-- oink.industries
-- lua source: addons/marnal_armes/lua/autorun/tfa_tom_sounds.lua
if SERVER then AddCSLuaFile() end
local function FireSound(name, snd, volume, level, channel)
 sound.Add({name=name, sound=snd, volume=volume or 1, level=level or 100, channel=channel or CHAN_WEAPON, pitch=100})
end
local function ReloadSound(name,snd) sound.Add({name=name,sound=snd,volume=1,level=65,channel=CHAN_ITEM,pitch=100}) end



FireSound("TFA_TOM_MAXIMI_FIRE", {
	"tom/weapons/maximi/maximi-firing-auto-initial-01.wav",
	"tom/weapons/maximi/maximi-firing-auto-initial-02.wav",
	"tom/weapons/maximi/maximi-firing-auto-initial-03.wav",
	"tom/weapons/maximi/maximi-firing-auto-initial-04.wav",
	"tom/weapons/maximi/maximi-firing-auto-initial-05.wav",
	"tom/weapons/maximi/maximi-firing-auto-initial-06.wav",
	"tom/weapons/maximi/maximi-firing-auto-initial-07.wav",
	"tom/weapons/maximi/maximi-firing-auto-initial-08.wav",
	"tom/weapons/maximi/maximi-firing-auto-initial-09.wav",
	"tom/weapons/maximi/maximi-firing-auto-initial-10.wav",
	"tom/weapons/maximi/maximi-firing-auto-initial-11.wav",
	"tom/weapons/maximi/maximi-firing-auto-initial-12.wav",
	"tom/weapons/maximi/maximi-firing-auto-initial-13.wav",
	"tom/weapons/maximi/maximi-firing-auto-initial-14.wav"
}, 1, 110, CHAN_STATIC)
FireSound("TFA_TOM_MAXIMI_FIRE_SUPPRESSED", "weapons/maximi/maximi_suppressed.wav", 1, 80, CHAN_STATIC)

ReloadSound("TFA_TOM_M249_ARMMOVEMENT1", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_ARMMOVEMENT2", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_BELTALIGN", "weapons/hk417/hk417_magin.wav")
ReloadSound("TFA_TOM_M249_BELTPULLOUT", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_BELTREMOVE", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_BIPODDEPLOY", "weapons/hk417/hk417_boltback.wav")
ReloadSound("TFA_TOM_M249_BIPODRETRACT", "weapons/hk417/hk417_boltrelease.wav")
ReloadSound("TFA_TOM_M249_BOLTBACK", "weapons/hk417/hk417_boltback.wav")
ReloadSound("TFA_TOM_M249_BOLTRELEASE", "weapons/hk417/hk417_boltrelease.wav")
ReloadSound("TFA_TOM_M249_BULLETJINGLE", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_M249_COVERCLOSE", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_M249_COVEROPEN", "weapons/hk417/hk417_boltback.wav")
ReloadSound("TFA_TOM_M249_DEPLOYGROUNDHIT", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_M249_EMPTY", "weapons/hk417/hk417_empty.wav")
ReloadSound("TFA_TOM_M249_FETCHMAG", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_MAGHIT", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_M249_MAGIN", "weapons/hk417/hk417_magin.wav")
ReloadSound("TFA_TOM_M249_MAGOUT", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_MAGOUTFULL", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_SHOULDER", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_M249_THROWAWAYREMAINING", "weapons/hk417/hk417_magout.wav")




FireSound("TFA_TOM_MINIMI_MK1_FIRE", {
	"tom/weapons/minimi/m249-fire-loop-1p-01.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-02.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-03.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-04.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-05.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-06.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-07.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-08.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-09.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-10.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-11.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-12.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-13.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-14.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-15.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-16.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-17.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-18.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-19.wav"
}, 1, 110, CHAN_STATIC)
FireSound("TFA_TOM_MINIMI_MK1_FIRE_SUPPRESSED", "weapons/hk417/hk417_fire_suppressed.wav", 1, 75, CHAN_STATIC)

ReloadSound("TFA_TOM_M249_ARMMOVEMENT1", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_ARMMOVEMENT2", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_BELTALIGN", "weapons/hk417/hk417_magin.wav")
ReloadSound("TFA_TOM_M249_BELTPULLOUT", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_BELTREMOVE", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_BIPODDEPLOY", "weapons/hk417/hk417_boltback.wav")
ReloadSound("TFA_TOM_M249_BIPODRETRACT", "weapons/hk417/hk417_boltrelease.wav")
ReloadSound("TFA_TOM_M249_BOLTBACK", "weapons/hk417/hk417_boltback.wav")
ReloadSound("TFA_TOM_M249_BOLTRELEASE", "weapons/hk417/hk417_boltrelease.wav")
ReloadSound("TFA_TOM_M249_BULLETJINGLE", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_M249_COVERCLOSE", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_M249_COVEROPEN", "weapons/hk417/hk417_boltback.wav")
ReloadSound("TFA_TOM_M249_DEPLOYGROUNDHIT", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_M249_EMPTY", "weapons/hk417/hk417_empty.wav")
ReloadSound("TFA_TOM_M249_FETCHMAG", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_MAGHIT", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_M249_MAGIN", "weapons/hk417/hk417_magin.wav")
ReloadSound("TFA_TOM_M249_MAGOUT", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_MAGOUTFULL", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_SHOULDER", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_M249_THROWAWAYREMAINING", "weapons/hk417/hk417_magout.wav")




FireSound("TFA_TOM_MINIMI_MK3_FIRE", {
	"tom/weapons/minimi/m249-fire-loop-1p-01.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-02.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-03.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-04.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-05.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-06.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-07.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-08.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-09.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-10.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-11.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-12.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-13.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-14.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-15.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-16.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-17.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-18.wav",
	"tom/weapons/minimi/m249-fire-loop-1p-19.wav"
}, 1, 110, CHAN_STATIC)
FireSound("TFA_TOM_MINIMI_MK3_FIRE_SUPPRESSED", "weapons/hk417/hk417_fire_suppressed.wav", 1, 75, CHAN_STATIC)

ReloadSound("TFA_TOM_M249_ARMMOVEMENT1", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_ARMMOVEMENT2", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_BELTALIGN", "weapons/hk417/hk417_magin.wav")
ReloadSound("TFA_TOM_M249_BELTPULLOUT", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_BELTREMOVE", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_BIPODDEPLOY", "weapons/hk417/hk417_boltback.wav")
ReloadSound("TFA_TOM_M249_BIPODRETRACT", "weapons/hk417/hk417_boltrelease.wav")
ReloadSound("TFA_TOM_M249_BOLTBACK", "weapons/hk417/hk417_boltback.wav")
ReloadSound("TFA_TOM_M249_BOLTRELEASE", "weapons/hk417/hk417_boltrelease.wav")
ReloadSound("TFA_TOM_M249_BULLETJINGLE", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_M249_COVERCLOSE", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_M249_COVEROPEN", "weapons/hk417/hk417_boltback.wav")
ReloadSound("TFA_TOM_M249_DEPLOYGROUNDHIT", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_M249_EMPTY", "weapons/hk417/hk417_empty.wav")
ReloadSound("TFA_TOM_M249_FETCHMAG", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_MAGHIT", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_M249_MAGIN", "weapons/hk417/hk417_magin.wav")
ReloadSound("TFA_TOM_M249_MAGOUT", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_MAGOUTFULL", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_M249_SHOULDER", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_M249_THROWAWAYREMAINING", "weapons/hk417/hk417_magout.wav")




FireSound("TFA_TOM_FN_SCARH_PR_FIRE", {
	"tom/weapons/scarh_pr/m110_fire_semi_1p_initial_01.wav",
	"tom/weapons/scarh_pr/m110_fire_semi_1p_initial_02.wav",
	"tom/weapons/scarh_pr/m110_fire_semi_1p_initial_03.wav",
	"tom/weapons/scarh_pr/m110_fire_semi_1p_initial_04.wav",
	"tom/weapons/scarh_pr/m110_fire_semi_1p_initial_05.wav",
	"tom/weapons/scarh_pr/m110_fire_semi_1p_initial_06.wav"
}, 1, 105, CHAN_STATIC)
FireSound("TFA_TOM_FN_SCARH_PR_FIRE_SUPPRESSED", "weapons/scarh_pr/scarh_pr_fire_suppressed.wav", 1, 75, CHAN_STATIC)

ReloadSound("TFA_TOM_FN_SCARH_PR_MAGRELEASE", "weapons/scarh_pr/scarh_pr_magrelease.wav")
ReloadSound("TFA_TOM_FN_SCARH_PR_MAGOUT", "weapons/scarh_pr/scarh_pr_magout.wav")
ReloadSound("TFA_TOM_FN_SCARH_PR_MAGIN", "weapons/scarh_pr/scarh_pr_magin.wav")
ReloadSound("TFA_TOM_MK18_HIT", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_FN_SCARH_PR_BOLTBACK", "weapons/scarh_pr/scarh_pr_boltback.wav")
ReloadSound("TFA_TOM_FN_SCARH_PR_BOLTRELEASE", "weapons/scarh_pr/scarh_pr_boltrelease.wav")
ReloadSound("TFA_TOM_FN_SCARH_PR_EMPTY", "weapons/scarh_pr/scarh_pr_empty.wav")
ReloadSound("TFA_TOM_FN_SCARH_PR_FIRESELECT", "weapons/scarh_pr/scarh_pr_fireselect.wav")



FireSound("TFA_TOM_FAMAS_FIRE", {
	"tom/weapons/famas/fflm-famas-f1-v4-close-01.wav",
	"tom/weapons/famas/fflm-famas-f1-v4-close-02.wav",
	"tom/weapons/famas/fflm-famas-f1-v4-close-03.wav",
	"tom/weapons/famas/fflm-famas-f1-v4-close-04.wav",
	"tom/weapons/famas/fflm-famas-f1-v4-close-05.wav",
	"tom/weapons/famas/fflm-famas-f1-v4-close-06.wav"
}, 1, 105, CHAN_STATIC)
FireSound("TFA_TOM_FAMAS_FIRE_SUPPRESSED", "weapons/famas/famas_suppressed_fp.wav", 1, 75, CHAN_STATIC)

ReloadSound("TFA_TOM_GIAT_FAMAS_BOLTBACK", "weapons/famas/famas_boltback.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_BOLTRELEASE", "weapons/famas/famas_boltrelease.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_EMPTY", "weapons/famas/famas_empty.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_FIRESELECT", "weapons/famas/famas_fireselect.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_HIT", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_MAGHITRELEASE", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_MAGIN", "weapons/famas/famas_magin.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_MAGOUT", "weapons/famas/famas_magout.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_MAGRELEASE", "weapons/famas/famas_magrelease.wav")



FireSound("TFA_TOM_FAMAS_VALORISE_FIRE", {
	"tom/weapons/famas/fflm-famas-f1_v3_close_semi_04.wav",
	"tom/weapons/famas/fflm-famas-f1_v3_close_semi_05.wav",
	"tom/weapons/famas/fflm-famas-f1_v3_close_semi_06.wav"
}, 1, 105, CHAN_STATIC)
FireSound("TFA_TOM_FAMAS_VALORISE_FIRE_SUPPRESSED", "weapons/famas/famas_suppressed_fp.wav", 1, 75, CHAN_STATIC)

ReloadSound("TFA_TOM_GIAT_FAMAS_BOLTBACK", "weapons/famas/famas_boltback.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_BOLTRELEASE", "weapons/famas/famas_boltrelease.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_EMPTY", "weapons/famas/famas_empty.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_FIRESELECT", "weapons/famas/famas_fireselect.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_HIT", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_MAGHITRELEASE", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_MAGIN", "weapons/famas/famas_magin.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_MAGOUT", "weapons/famas/famas_magout.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_MAGRELEASE", "weapons/famas/famas_magrelease.wav")



FireSound("TFA_TOM_FAMAS_FIRE", {
	"tom/weapons/famas/fflm-famas-f1-v4-close-01.wav",
	"tom/weapons/famas/fflm-famas-f1-v4-close-02.wav",
	"tom/weapons/famas/fflm-famas-f1-v4-close-03.wav",
	"tom/weapons/famas/fflm-famas-f1-v4-close-04.wav",
	"tom/weapons/famas/fflm-famas-f1-v4-close-05.wav",
	"tom/weapons/famas/fflm-famas-f1-v4-close-06.wav"
}, 1, 105, CHAN_STATIC)
FireSound("TFA_TOM_FAMAS_FIRE_SUPPRESSED", "weapons/famas/famas_suppressed_fp.wav", 1, 75, CHAN_STATIC)

ReloadSound("TFA_TOM_GIAT_FAMAS_BOLTBACK", "weapons/famas/famas_boltback.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_BOLTRELEASE", "weapons/famas/famas_boltrelease.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_EMPTY", "weapons/famas/famas_empty.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_FIRESELECT", "weapons/famas/famas_fireselect.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_HIT", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_MAGHITRELEASE", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_MAGIN", "weapons/famas/famas_magin.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_MAGOUT", "weapons/famas/famas_magout.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_MAGRELEASE", "weapons/famas/famas_magrelease.wav")



FireSound("TFA_TOM_FAMAS_VALORISE_FIRE", {
	"tom/weapons/famas/fflm-famas-f1_v3_close_semi_04.wav",
	"tom/weapons/famas/fflm-famas-f1_v3_close_semi_05.wav",
	"tom/weapons/famas/fflm-famas-f1_v3_close_semi_06.wav"
}, 1, 105, CHAN_STATIC)
FireSound("TFA_TOM_FAMAS_VALORISE_FIRE_SUPPRESSED", "weapons/famas/famas_suppressed_fp.wav", 1, 75, CHAN_STATIC)

ReloadSound("TFA_TOM_GIAT_FAMAS_BOLTBACK", "weapons/famas/famas_boltback.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_BOLTRELEASE", "weapons/famas/famas_boltrelease.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_EMPTY", "weapons/famas/famas_empty.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_FIRESELECT", "weapons/famas/famas_fireselect.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_HIT", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_MAGHITRELEASE", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_MAGIN", "weapons/famas/famas_magin.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_MAGOUT", "weapons/famas/famas_magout.wav")
ReloadSound("TFA_TOM_GIAT_FAMAS_MAGRELEASE", "weapons/famas/famas_magrelease.wav")



FireSound("TFA_TOM_FRF2_FIRE", {
	"tom/weapons/frf2/fflm_frf2_gunshots_near_01.wav",
	"tom/weapons/frf2/fflm_frf2_gunshots_near_02.wav",
	"tom/weapons/frf2/fflm_frf2_gunshots_near_03.wav",
	"tom/weapons/frf2/fflm_frf2_gunshots_near_04.wav"
}, 1, 105, CHAN_STATIC)
FireSound("TFA_TOM_FRF2_FIRE_SUPPRESSED", "weapons/hk417/hk417_fire_suppressed.wav", 1, 75, CHAN_STATIC)

ReloadSound("TFA_TOM_M40A1_BOLTBACK", "weapons/hk417/hk417_boltback.wav")
ReloadSound("TFA_TOM_M40A1_BOLTFORWARD", "weapons/hk417/hk417_boltrelease.wav")
ReloadSound("TFA_TOM_M40A1_BOLTLATCH", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_M40A1_BOLTRELEASE", "weapons/hk417/hk417_boltrelease.wav")
ReloadSound("TFA_TOM_M40A1_BULLETIN", {
	"weapons/hk417/hk417_magin.wav",
	"weapons/hk417/hk417_magin.wav",
	"weapons/hk417/hk417_magin.wav",
	"weapons/hk417/hk417_magin.wav"
})
ReloadSound("TFA_TOM_M40A1_EMPTY", "weapons/hk417/hk417_empty.wav")




FireSound("TFA_TOM_PAMAS_G1_FIRE", {
	"tom/weapons/pamas_g1/m9_fire_1p_01.wav",
	"tom/weapons/pamas_g1/m9_fire_1p_02.wav",
	"tom/weapons/pamas_g1/m9_fire_1p_03.wav",
	"tom/weapons/pamas_g1/m9_fire_1p_04.wav",
	"tom/weapons/pamas_g1/m9_fire_1p_05.wav",
	"tom/weapons/pamas_g1/m9_fire_1p_06.wav",
	"tom/weapons/pamas_g1/m9_fire_1p_07.wav"
}, 1, 105, CHAN_STATIC)
FireSound("TFA_TOM_PAMAS_G1_FIRE_SUPPRESSED", "weapons/glock17_gen5/glock17_gen5_suppressed.wav", 1, 75, CHAN_STATIC)

ReloadSound("TFA_TOM_M9_BOLTBACK", "weapons/glock17_gen5/glock17_gen5_slideback.wav")
ReloadSound("TFA_TOM_M9_BOLTRELEASE", "weapons/glock17_gen5/glock17_gen5_sliderelease.wav")
ReloadSound("TFA_TOM_M9_EMPTY", "weapons/glock17_gen5/glock17_gen5_magrelease.wav")
ReloadSound("TFA_TOM_M9_MAGHIT", "weapons/glock17_gen5/glock17_gen5_maghit.wav")
ReloadSound("TFA_TOM_M9_MAGIN", "weapons/glock17_gen5/glock17_gen5_magin.wav")
ReloadSound("TFA_TOM_M9_MAGOUT", "weapons/glock17_gen5/glock17_gen5_magout.wav")
ReloadSound("TFA_TOM_M9_MAGRELEASE", "weapons/glock17_gen5/glock17_gen5_magrelease.wav")
ReloadSound("TFA_TOM_M9_SAFETY", "weapons/glock17_gen5/glock17_gen5_magrelease.wav")




FireSound("TFA_TOM_GLOCK17_GEN5_FIRE", {
	"tom/weapons/glock17_gen5/glock_fire_close_01.wav",
	"tom/weapons/glock17_gen5/glock_fire_close_02.wav",
	"tom/weapons/glock17_gen5/glock_fire_close_03.wav",
	"tom/weapons/glock17_gen5/glock_fire_close_04.wav",
	"tom/weapons/glock17_gen5/glock_fire_close_05.wav",
	"tom/weapons/glock17_gen5/glock_fire_close_06.wav"
}, 1, 105, CHAN_STATIC)
FireSound("TFA_TOM_GLOCK17_GEN5_FIRE_SUPPRESSED", "weapons/glock17_gen5/glock17_gen5_suppressed.wav", 1, 75, CHAN_STATIC)

ReloadSound("TFA_TOM_GLOCK17_GEN5_BOLTBACK", "weapons/glock17_gen5/glock17_gen5_slideback.wav")
ReloadSound("TFA_TOM_GLOCK17_GEN5_BOLTRELEASE", "weapons/glock17_gen5/glock17_gen5_sliderelease.wav")
ReloadSound("TFA_TOM_GLOCK17_GEN5_MAGOUT", "weapons/glock17_gen5/glock17_gen5_magout.wav")
ReloadSound("TFA_TOM_GLOCK17_GEN5_MAGRELEASE", "weapons/glock17_gen5/glock17_gen5_magrelease.wav")
ReloadSound("TFA_TOM_GLOCK17_GEN5_MAGIN", "weapons/glock17_gen5/glock17_gen5_magin.wav")
ReloadSound("TFA_TOM_GLOCK17_GEN5_MAGHIT", "weapons/glock17_gen5/glock17_gen5_maghit.wav")



FireSound("TFA_TOM_HK416_FIRE", {
	"tom/weapons/hk416/fflm_hk416f_v2_close_semi_01.wav",
	"tom/weapons/hk416/fflm_hk416f_v2_close_semi_02.wav",
	"tom/weapons/hk416/fflm_hk416f_v2_close_semi_03.wav",
	"tom/weapons/hk416/fflm_hk416f_v2_close_semi_04.wav",
	"tom/weapons/hk416/fflm_hk416f_v2_close_semi_05.wav",
	"tom/weapons/hk416/fflm_hk416f_v2_close_semi_06.wav"
}, 1, 105, CHAN_STATIC)
FireSound("TFA_TOM_HK416_FIRE_SUPPRESSED", "weapons/hk417/hk417_fire_suppressed.wav", 1, 75, CHAN_STATIC)

ReloadSound("TFA_TOM_MK18_BOLTBACK", "weapons/hk417/hk417_boltback.wav")
ReloadSound("TFA_TOM_MK18_BOLTRELEASE", "weapons/hk417/hk417_boltrelease.wav")
ReloadSound("TFA_TOM_MK18_EMPTY", "weapons/hk417/hk417_empty.wav")
ReloadSound("TFA_TOM_MK18_FIRESELECT", "weapons/hk417/hk417_magrelease.wav")
ReloadSound("TFA_TOM_MK18_HIT", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_MK18_MAGIN", "weapons/hk417/hk417_magin.wav")
ReloadSound("TFA_TOM_MK18_MAGOUT", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_MK18_MAGRELEASE", "weapons/hk417/hk417_magrelease.wav")



FireSound("TFA_TOM_HK416_FIRE", {
	"tom/weapons/hk416/fflm_hk416f_v2_close_semi_01.wav",
	"tom/weapons/hk416/fflm_hk416f_v2_close_semi_02.wav",
	"tom/weapons/hk416/fflm_hk416f_v2_close_semi_03.wav",
	"tom/weapons/hk416/fflm_hk416f_v2_close_semi_04.wav",
	"tom/weapons/hk416/fflm_hk416f_v2_close_semi_05.wav",
	"tom/weapons/hk416/fflm_hk416f_v2_close_semi_06.wav"
}, 1, 105, CHAN_STATIC)
FireSound("TFA_TOM_HK416_FIRE_SUPPRESSED", "weapons/hk417/hk417_fire_suppressed.wav", 1, 75, CHAN_STATIC)

ReloadSound("TFA_TOM_MK18_BOLTBACK", "weapons/hk417/hk417_boltback.wav")
ReloadSound("TFA_TOM_MK18_BOLTRELEASE", "weapons/hk417/hk417_boltrelease.wav")
ReloadSound("TFA_TOM_MK18_EMPTY", "weapons/hk417/hk417_empty.wav")
ReloadSound("TFA_TOM_MK18_FIRESELECT", "weapons/hk417/hk417_magrelease.wav")
ReloadSound("TFA_TOM_MK18_HIT", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_MK18_MAGIN", "weapons/hk417/hk417_magin.wav")
ReloadSound("TFA_TOM_MK18_MAGOUT", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_MK18_MAGRELEASE", "weapons/hk417/hk417_magrelease.wav")




FireSound("TFA_TOM_HK417_DMR_FIRE", {
	"tom/weapons/hk417/hk417_fire_initial_01.wav",
	"tom/weapons/hk417/hk417_fire_initial_02.wav",
	"tom/weapons/hk417/hk417_fire_initial_03.wav",
	"tom/weapons/hk417/hk417_fire_initial_04.wav",
	"tom/weapons/hk417/hk417_fire_initial_05.wav",
	"tom/weapons/hk417/hk417_fire_initial_06.wav"
}, 1, 105, CHAN_STATIC)
FireSound("TFA_TOM_HK417_DMR_FIRE_SUPPRESSED", "weapons/hk417_sb/hk417_sb_fire_suppressed.wav", 1, 75, CHAN_STATIC)

ReloadSound("TFA_TOM_HK417_DMR_MAGRELEASE", "weapons/hk417/hk417_magrelease.wav")
ReloadSound("TFA_TOM_HK417_DMR_MAGOUT", "weapons/hk417/hk417_magout.wav")
ReloadSound("TFA_TOM_HK417_DMR_MAGIN", "weapons/hk417/hk417_magin.wav")
ReloadSound("TFA_TOM_HK417_DMR_MAGHIT", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_HK417_DMR_BOLTBACK", "weapons/hk417/hk417_boltback.wav")
ReloadSound("TFA_TOM_HK417_DMR_BOLTRELEASE", "weapons/hk417/hk417_boltrelease.wav")
ReloadSound("TFA_TOM_HK417_DMR_EMPTY", "weapons/hk417/hk417_empty.wav")
ReloadSound("TFA_TOM_MK18_FIRESELECT", "weapons/hk417/hk417_magrelease.wav")




FireSound("TFA_TOM_PGM_HECATE_2_FIRE", {
	"tom/weapons/pgm_hecate2/c14_body_01.wav",
	"tom/weapons/pgm_hecate2/c14_body_02.wav",
	"tom/weapons/pgm_hecate2/c14_body_03.wav",
	"tom/weapons/pgm_hecate2/c14_body_04.wav"
}, 1, 115, CHAN_STATIC)
FireSound("TFA_TOM_PGM_HECATE_2_FIRE_SUPPRESSED", "weapons/hk417/hk417_fire_suppressed.wav", 1, 75, CHAN_STATIC)

ReloadSound("TFA_TOM_M40A1_BOLTBACK", "weapons/hk417/hk417_boltback.wav")
ReloadSound("TFA_TOM_M40A1_BOLTFORWARD", "weapons/hk417/hk417_boltrelease.wav")
ReloadSound("TFA_TOM_M40A1_BOLTLATCH", "weapons/hk417/hk417_maghit.wav")
ReloadSound("TFA_TOM_M40A1_BOLTRELEASE", "weapons/hk417/hk417_boltrelease.wav")
ReloadSound("TFA_TOM_M40A1_BULLETIN", {
	"weapons/hk417/hk417_magin.wav",
	"weapons/hk417/hk417_magin.wav",
	"weapons/hk417/hk417_magin.wav",
	"weapons/hk417/hk417_magin.wav"
})
ReloadSound("TFA_TOM_M40A1_EMPTY", "weapons/hk417/hk417_empty.wav")

