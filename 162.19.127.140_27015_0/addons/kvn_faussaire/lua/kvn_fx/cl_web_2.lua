-- oink.industries
-- lua source: addons/kvn_faussaire/lua/kvn_fx/cl_web_2.lua

KvnFx = KvnFx or {} KvnFx.Web = KvnFx.Web or {} KvnFx.Web[2] = [==[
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) format('woff2'); }

html, body { margin: 0; padding: 0; background: #0E1113; overflow: hidden; }
body {
	font-family: 'Geist', system-ui, sans-serif; color: #E6EAEC;
	-webkit-font-smoothing: antialiased; -webkit-user-select: none; user-select: none;
}
button { font-family: 'Geist', sans-serif; cursor: pointer; padding: 0; outline: none; }
button:disabled { cursor: default; }
input { font-family: 'Geist', sans-serif; -webkit-user-select: text; user-select: text; }
input:focus { outline: none; border-color: #F2B544 !important; }
.cache { display: none !important; }

.defile { overflow-y: auto; }
.defile::-webkit-scrollbar { width: 8px; }
.defile::-webkit-scrollbar-track { background: transparent; }
.defile::-webkit-scrollbar-thumb { background: #2B3439; border-radius: 4px; border: 2px solid #111518; }

#presse {
	width: 1440px; height: 900px; position: relative; overflow: hidden;
	background: #0E1113; display: flex; flex-direction: column;
}



#barre {
	height: 60px; flex-shrink: 0; display: flex; align-items: center; gap: 18px; padding: 0 20px;
	border-bottom: 1px solid #20262A; background: #111518; box-sizing: border-box;
}
.marque { display: flex; align-items: center; gap: 10px; width: 280px; flex-shrink: 0; }
.marque-logo { width: 30px; height: 30px; border-radius: 8px; background: #F2B544; display: flex; align-items: center; justify-content: center; }
.marque-nom { font-family: 'Geist Mono', monospace; font-size: 13px; font-weight: 600; letter-spacing: 2px; }
.marque-lieu { font-size: 11.5px; color: #8A949B; }

#etapes { flex-grow: 1; display: flex; justify-content: center; gap: 6px; }
.etape {
	height: 36px; padding: 0 14px; border-radius: 10px; border: 1px solid #2B3439; background: transparent;
	color: #8A949B; font-size: 13.5px; font-weight: 600; display: flex; align-items: center; gap: 8px;
	transition: background-color .15s, border-color .15s, color .15s;
}
.etape .pastille {
	width: 20px; height: 20px; border-radius: 10px; background: #252C31; color: #E6EAEC;
	font-family: 'Geist Mono', monospace; font-size: 11px; display: flex; align-items: center; justify-content: center;
}
.etape:hover:not(:disabled) { border-color: #37424A; color: #C9D0D4; }
.etape.faite { color: #E6EAEC; }
.etape.faite .pastille { background: #2EBE78; }
.etape.ici, .etape.ici:hover:not(:disabled) { border-color: #F2B544; background: rgba(242,181,68,0.12); color: #E6EAEC; }
.etape.ici .pastille { background: #F2B544; color: #1A1405; }
.etape:disabled { color: #4E575E; border-color: #20262A; }
.etape:disabled .pastille { background: #1B2125; color: #4E575E; }

.reserves { display: flex; align-items: center; gap: 18px; font-size: 12.5px; }
.jauge { display: flex; flex-direction: column; gap: 4px; width: 130px; }
.jauge.film { width: 110px; }
.jauge-ligne { display: flex; justify-content: space-between; }
.jauge-nom { color: #8A949B; }
.jauge-val { font-family: 'Geist Mono', monospace; }
.jauge-fond { height: 4px; border-radius: 2px; background: #252C31; }
.jauge-plein { height: 4px; border-radius: 2px; background: #E6EAEC; width: 0; transition: width .3s; }
.jauge.film .jauge-plein { background: linear-gradient(90deg,#8FE7DD,#F4B9E8,#FFE39A); }
.jauge.vide .jauge-val { color: #FF8A73; }
.bouton-icone {
	width: 36px; height: 36px; border-radius: 10px; border: 1px solid #2B3439; background: transparent;
	display: flex; align-items: center; justify-content: center;
}
.bouton-icone:hover { background: #1A2024; border-color: #37424A; }



#corps { flex-grow: 1; display: flex; min-height: 0; }


#clients {
	width: 300px; flex-shrink: 0; border-right: 1px solid #20262A; background: #111518; box-sizing: border-box;
	padding: 18px 16px; display: flex; flex-direction: column; gap: 10px; min-height: 0;
}
.clients-tete { display: flex; justify-content: space-between; align-items: baseline; }
.clients-titre { font-size: 15px; font-weight: 650; }
#clients-compte { font-size: 12px; color: #8A949B; }
#clients-liste { display: flex; flex-direction: column; gap: 10px; flex-shrink: 1; min-height: 0; margin: 0 -4px; padding: 0 4px; }
.client {
	padding: 12px; border-radius: 14px; background: #151A1D; border: 1px solid #22292D; text-align: left;
	color: #E6EAEC; display: block; width: 100%; box-sizing: border-box; flex-shrink: 0;
	transition: background-color .15s, border-color .15s;
}
.client:hover { background: #182024; border-color: #2E373D; }
.client.choisi, .client.choisi:hover { background: #1A2024; border-color: #F2B544; }
.client-ligne { display: flex; gap: 10px; align-items: center; }
.avatar {
	width: 36px; height: 36px; border-radius: 18px; flex-shrink: 0; display: flex; align-items: center; justify-content: center;
	font-size: 13px; font-weight: 700; color: #FFFFFF;
}
.client-infos { flex-grow: 1; min-width: 0; }
.client-nom { font-size: 14.5px; font-weight: 650; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.client-formule { font-size: 12.5px; color: #A7B0B6; }
.badge { padding: 3px 8px; border-radius: 8px; background: #22292D; color: #A7B0B6; font-size: 11.5px; font-weight: 650; white-space: nowrap; }
.badge.proche { background: rgba(46,190,120,0.14); color: #6BE0A4; }
.badge.ambre { background: rgba(242,181,68,0.14); color: #F2B544; }
.client-note { margin-top: 8px; font-size: 12.5px; font-style: italic; color: #A7B0B6; line-height: 1.4; }
.clients-vide { padding: 14px; border-radius: 14px; border: 1px solid #1D2327; font-size: 12.5px; color: #8A949B; line-height: 1.45; }

.bouton-pointille {
	height: 42px; flex-shrink: 0; border-radius: 12px; border: 1px dashed #37424A; background: transparent; color: #C9D0D4;
	font-size: 13.5px; font-weight: 600;
}
.bouton-pointille:hover, .bouton-pointille.ouvert { border-color: #56636C; color: #E6EAEC; background: rgba(255,255,255,0.02); }
#sur-place {
	border-radius: 14px; background: #151A1D; border: 1px solid #22292D; padding: 6px; display: flex; flex-direction: column; gap: 2px;
	flex-shrink: 0; max-height: 236px; overflow-y: auto;
}
.sur-place-titre { font-size: 11.5px; color: #8A949B; padding: 6px 8px 4px; }
.joueur {
	display: flex; align-items: center; gap: 10px; padding: 7px 8px; border-radius: 10px; border: none; background: transparent;
	color: #E6EAEC; text-align: left; width: 100%;
}
.joueur:hover { background: #1C2327; }
.joueur .avatar { width: 28px; height: 28px; font-size: 11px; }
.joueur-nom { flex-grow: 1; font-size: 13.5px; font-weight: 600; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.joueur-choisir { font-size: 12px; color: #F2B544; font-weight: 600; }
.sur-place-vide { font-size: 12.5px; color: #8A949B; padding: 8px 8px 10px; line-height: 1.45; }

#tarif {
	margin-top: auto; padding: 14px; border-radius: 14px; background: #151A1D; border: 1px solid #22292D; font-size: 13px;
	display: flex; flex-direction: column; gap: 8px; flex-shrink: 0;
}
.tarif-ligne { display: flex; justify-content: space-between; }
.tarif-ligne span:first-child { color: #8A949B; }
.tarif-ligne span:last-child { font-weight: 650; }
.tarif-titre { font-size: 11px; font-weight: 600; letter-spacing: 0.5px; color: #8A949B; }
.formules { display: grid; grid-template-columns: auto auto auto; justify-content: space-between; gap: 2px; padding: 3px; border-radius: 10px; background: #0E1113; border: 1px solid #2B3439; margin-bottom: 4px; }
.formules button { height: 30px; border: none; border-radius: 7px; background: transparent; color: #A7B0B6; font-size: 11.5px; font-weight: 600; white-space: nowrap; padding: 0 4px; }
.formules button:hover { color: #E6EAEC; }
.formules button.actif { background: #2B3439; color: #E6EAEC; }



#etabli {
	flex-grow: 1; position: relative; background-color: #15201D;
	background-image: repeating-linear-gradient(0deg, rgba(255,255,255,0.045) 0px, rgba(255,255,255,0.045) 1px, transparent 1px, transparent 24px), repeating-linear-gradient(90deg, rgba(255,255,255,0.045) 0px, rgba(255,255,255,0.045) 1px, transparent 1px, transparent 24px);
	display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 26px; overflow: hidden;
}
.etabli-mesure {
	position: absolute; top: 14px; left: 16px; font-family: 'Geist Mono', monospace; font-size: 11px; letter-spacing: 1.2px;
	color: rgba(230,234,236,0.4);
}
#support { position: relative; width: 620px; height: 391px; }
.repere { position: absolute; width: 14px; height: 14px; border: 0 solid rgba(255,255,255,0.35); transition: border-color .2s; }
.repere.hg { left: -22px; top: -22px; border-left-width: 1px; border-top-width: 1px; }
.repere.hd { right: -22px; top: -22px; border-right-width: 1px; border-top-width: 1px; }
.repere.bg { left: -22px; bottom: -22px; border-left-width: 1px; border-bottom-width: 1px; }
.repere.bd { right: -22px; bottom: -22px; border-right-width: 1px; border-bottom-width: 1px; }
#support.decoupe .repere { border-color: #F2B544; }

#porte-carte { position: relative; width: 620px; height: 391px; border-radius: 22px; box-shadow: 0 30px 60px rgba(0,0,0,0.5), 0 4px 10px rgba(0,0,0,0.3); }
#impression-calques { position: absolute; left: 0; top: 0; right: 0; bottom: 0; border-radius: 22px; overflow: hidden; pointer-events: none; display: none; }
#support.imprime #impression-calques { display: block; }
.impr-feuille { position: absolute; left: 0; right: 0; bottom: 0; top: 100%; background: #EEF0EE; }
.impr-feuille::after {
	content: ''; position: absolute; left: 0; right: 0; top: 0; height: 100%;
	background: linear-gradient(180deg, rgba(0,0,0,0.05), rgba(0,0,0,0) 18px);
}
.impr-tete {
	position: absolute; left: -10px; right: -10px; height: 2px; top: 0; background: rgba(242,181,68,0.9);
	box-shadow: 0 0 12px 3px rgba(242,181,68,0.45); opacity: 0;
}
.impr-reflet {
	position: absolute; top: -20%; bottom: -20%; width: 45%; left: 0; opacity: 0;
	background: linear-gradient(100deg, rgba(255,255,255,0) 0%, rgba(255,255,255,0.08) 35%, rgba(255,255,255,0.55) 50%, rgba(255,255,255,0.08) 65%, rgba(255,255,255,0) 100%);
	transform: translateX(-120%) skewX(-12deg);
}

#etabli-vide { display: none; text-align: center; max-width: 440px; min-height: 40px; }
#etabli.sans-client #etabli-vide { display: block; }
#etabli.sans-client #faces { display: none; }
.vide-titre { font-size: 14px; font-weight: 650; color: #C9D0D4; }
.vide-texte { margin-top: 4px; font-size: 13px; color: #8A949B; line-height: 1.45; }

#faces { display: flex; gap: 4px; padding: 3px; border-radius: 11px; background: rgba(0,0,0,0.35); border: 1px solid rgba(255,255,255,0.08); }
#faces button { height: 32px; padding: 0 16px; border-radius: 8px; border: none; background: transparent; color: #E6EAEC; font-size: 13px; font-weight: 600; }
#faces button.actif { background: rgba(255,255,255,0.14); }
#faces button:disabled { color: #6A747B; }

#bac {
	position: absolute; left: 50%; top: 50%; transform: translate(-50%, -50%); text-align: center; display: none;
	flex-direction: column; align-items: center; gap: 14px;
}
#etabli.fini #bac { display: flex; }
#etabli.fini #support, #etabli.fini #faces { visibility: hidden; }
.bac-titre { font-size: 22px; font-weight: 650; }
.bac-texte { font-size: 13.5px; color: #A7B0B6; line-height: 1.5; max-width: 380px; margin-top: -6px; }

#toast {
	position: absolute; top: 14px; left: 50%; transform: translate(-50%, -8px); opacity: 0; pointer-events: none;
	padding: 9px 14px 9px 12px; border-radius: 10px; background: #1A2024; border: 1px solid #2E373D; font-size: 13px;
	display: flex; align-items: center; gap: 9px; box-shadow: 0 10px 30px rgba(0,0,0,0.4); white-space: nowrap;
	transition: opacity .18s, transform .18s; z-index: 5;
}
#toast::before { content: ''; width: 7px; height: 7px; border-radius: 4px; background: #F2B544; flex-shrink: 0; }
#toast.erreur::before { background: #FF7A6B; }
#toast.visible { opacity: 1; transform: translate(-50%, 0); }



#panneau {
	width: 400px; flex-shrink: 0; border-left: 1px solid #20262A; background: #111518; box-sizing: border-box;
	padding: 22px 24px; display: flex; flex-direction: column; min-height: 0;
}
#panneau-contenu { flex-grow: 1; display: flex; flex-direction: column; min-height: 0; }
.p-titre { font-size: 20px; font-weight: 650; }
.p-texte { font-size: 13px; color: #8A949B; margin-top: 4px; line-height: 1.45; }
#panneau-actions { margin-top: 16px; display: flex; gap: 8px; flex-shrink: 0; }
.bouton-second {
	height: 48px; padding: 0 18px; border-radius: 12px; border: 1px solid #2B3439; background: transparent; color: #E6EAEC;
	font-size: 14.5px; font-weight: 600;
}
.bouton-second:hover:not(:disabled) { background: #161B1E; border-color: #37424A; }
.bouton-second:disabled { color: #4E575E; border-color: #20262A; }
.bouton-principal {
	flex-grow: 1; height: 48px; border-radius: 12px; border: none; background: #F2B544; color: #1A1405;
	font-size: 15px; font-weight: 650; transition: background-color .15s;
}
.bouton-principal:hover:not(:disabled) { background: #F5C15E; }
.bouton-principal:disabled { background: #2A2F33; color: #737C83; }


.champs { margin-top: 20px; display: flex; flex-direction: column; gap: 14px; }
.champ { display: flex; flex-direction: column; gap: 6px; font-size: 12px; font-weight: 600; letter-spacing: 0.5px; color: #A7B0B6; position: relative; }
.champ input {
	height: 42px; border-radius: 10px; border: 1px solid #2B3439; background: #0E1113; color: #E6EAEC; padding: 0 12px;
	font-size: 15px; font-weight: 500; letter-spacing: 0; box-sizing: border-box; width: 100%;
}
.champ input.mono { font-family: 'Geist Mono', monospace; font-weight: 400; }
.champ input::placeholder { color: #3F484E; }
.champ.faux input { border-color: #C9594B; }
.champ-erreur { font-size: 11.5px; font-weight: 500; letter-spacing: 0; color: #FF8A73; margin-top: -1px; }
.deux { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px; }
.lieu-taille { display: grid; grid-template-columns: minmax(0, 1.55fr) minmax(0, 1fr); gap: 12px; }
.bascule {
	display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 4px; padding: 3px; height: 42px; box-sizing: border-box;
	border-radius: 10px; background: #0E1113; border: 1px solid #2B3439;
}
.bascule button { border: none; border-radius: 7px; background: transparent; color: #8A949B; font-weight: 600; font-size: 14px; }
.bascule button:hover { color: #E6EAEC; }
.bascule button.actif { background: #2B3439; color: #E6EAEC; }
.bouton-outil {
	height: 42px; border-radius: 10px; border: 1px solid #2B3439; background: #161B1E; color: #E6EAEC;
	font-size: 14px; font-weight: 600; display: flex; align-items: center; justify-content: center; gap: 8px; width: 100%;
}
.bouton-outil:hover:not(:disabled) { background: #1B2125; border-color: #37424A; }
.bouton-outil:disabled { color: #4E575E; }
.indice { font-size: 12px; color: #8A949B; margin-top: -6px; line-height: 1.4; }
.indice b { color: #C9D0D4; font-weight: 600; }


.photo-boite {
	margin-top: 16px; height: 190px; flex-shrink: 0; border-radius: 14px; background: radial-gradient(circle at 50% 35%, #2A3238, #14191C);
	border: 1px solid #22292D; position: relative; display: flex; align-items: flex-end; justify-content: center; overflow: hidden;
}
.photo-boite img { position: absolute; left: 0; top: 0; width: 100%; height: 100%; object-fit: contain; object-position: center bottom; }
.photo-legende {
	position: absolute; bottom: 10px; right: 10px; font-size: 11.5px; font-weight: 600; color: #C9D0D4; padding: 4px 9px;
	border-radius: 7px; background: rgba(14,17,19,0.78); border: 1px solid rgba(255,255,255,0.06);
}
.photo-attente { position: absolute; left: 0; top: 0; right: 0; bottom: 0; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 12px; }
.photo-attente .attente-texte { font-size: 12.5px; color: #A7B0B6; }
.obturateur { width: 34px; height: 34px; position: relative; }
.obturateur::before, .obturateur::after {
	content: ''; position: absolute; left: 0; top: 0; right: 0; bottom: 0; border-radius: 50%; border: 1.5px solid rgba(242,181,68,0.25);
}
.obturateur::after { border-color: transparent; border-top-color: #F2B544; animation: tourner 0.9s linear infinite; }
@keyframes tourner { to { transform: rotate(360deg); } }
.photo-balayage {
	position: absolute; left: 0; right: 0; top: 0; bottom: 0;
	background: linear-gradient(100deg, rgba(255,255,255,0) 30%, rgba(255,255,255,0.05) 50%, rgba(255,255,255,0) 70%);
	background-size: 200% 100%; animation: balayer 1.6s ease-in-out infinite;
}
@keyframes balayer { from { background-position: 150% 0; } to { background-position: -50% 0; } }
.reessayer { height: 30px; padding: 0 12px; border-radius: 8px; border: 1px solid #37424A; background: transparent; color: #E6EAEC; font-size: 12.5px; font-weight: 600; }

.note-formule {
	margin-top: 12px; padding: 10px 12px; border-radius: 10px; background: rgba(242,181,68,0.07); border: 1px solid rgba(242,181,68,0.22);
	font-size: 12.5px; color: #D8C7A0; line-height: 1.45; flex-shrink: 0;
}
.tenues-tete { margin-top: 14px; display: flex; align-items: center; justify-content: space-between; flex-shrink: 0; }
.tenues-tete .bascule { width: 170px; height: 34px; }
.tenues-tete .bascule button { font-size: 12.5px; }
.tenues-compte { font-size: 12px; color: #8A949B; }
.grille-tenues {
	margin: 10px -6px 0 0; padding-right: 6px; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 8px;
	align-content: start; flex: 1 1 auto; min-height: 0;
}
.tenue {
	height: 96px; border-radius: 12px; border: 1.5px solid #22292D; background: #161B1E; color: #E6EAEC; position: relative; overflow: hidden;
	display: flex; flex-direction: column; align-items: center; justify-content: flex-end; gap: 4px; padding: 6px 4px 8px; box-sizing: border-box;
}
.tenue:hover:not(:disabled) { border-color: #37424A; }
.tenue.choisie, .tenue.choisie:hover:not(:disabled) { border-color: #F2B544; }
.tenue:disabled { opacity: 0.35; }
.tenue img { position: absolute; left: 0; top: 0; width: 100%; height: 100%; object-fit: cover; object-position: center 20%; }
.tenue.avec-vignette::after { content: ''; position: absolute; left: 0; right: 0; bottom: 0; height: 46px; background: linear-gradient(180deg, rgba(22,27,30,0), rgba(22,27,30,0.94)); }
.tenue-nom { font-size: 11.5px; font-weight: 600; line-height: 1.15; text-align: center; position: relative; z-index: 1; }
.tenue svg { position: relative; z-index: 1; }


.pave {
	margin-top: 18px; height: 170px; border-radius: 14px; background: #F4F1EA; position: relative; cursor: crosshair; flex-shrink: 0; overflow: hidden;
	box-shadow: inset 0 1px 3px rgba(0,0,0,0.12);
}
.pave-ligne { position: absolute; left: 20px; right: 20px; bottom: 44px; border-bottom: 1px dashed #B9B2A4; }
.pave-croix { position: absolute; left: 20px; bottom: 50px; font-size: 13px; color: #B9B2A4; font-weight: 600; }
.pave-guide {
	position: absolute; left: 0; right: 0; top: 30px; text-align: center; font-family: 'Mrs Saint Delafield', cursive; font-size: 64px;
	color: rgba(27,42,85,0.1); transform: rotate(-4deg); white-space: nowrap; pointer-events: none; transition: opacity .2s;
}
.pave.signe .pave-guide { opacity: 0; }
.pave-aide { position: absolute; left: 20px; right: 20px; bottom: 16px; font-size: 11.5px; color: #9A937F; text-align: center; pointer-events: none; }
.pave-svg { position: absolute; left: 0; top: 0; }
.pave-encre { fill: #1B2A55; }
.boutons-deux { margin-top: 10px; display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 8px; }
.boutons-deux button {
	height: 40px; border-radius: 10px; border: 1px solid #2B3439; background: transparent; color: #E6EAEC; font-size: 13.5px; font-weight: 600;
}
.boutons-deux button + button { background: #161B1E; }
.boutons-deux button:hover:not(:disabled) { border-color: #37424A; background: #1B2125; }
.boutons-deux button:disabled { color: #4E575E; }
.etat-signature { margin-top: 14px; font-size: 12.5px; color: #8A949B; line-height: 1.45; }
.etat-signature.ok { color: #6BE0A4; }


.recap { margin-top: 18px; border-radius: 14px; background: #151A1D; border: 1px solid #22292D; font-size: 13.5px; flex-shrink: 0; }
.recap-ligne { display: flex; justify-content: space-between; gap: 14px; padding: 12px 14px; border-bottom: 1px solid #1F2529; }
.recap-ligne:last-child { border-bottom: none; }
.recap-ligne span:first-child { color: #8A949B; flex-shrink: 0; }
.recap-ligne span:last-child { font-weight: 650; text-align: right; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.recap-ligne .manque { color: #FF8A73; }
.alerte {
	margin-top: 12px; padding: 10px 12px; border-radius: 10px; background: rgba(255,122,107,0.08); border: 1px solid rgba(255,122,107,0.28);
	font-size: 12.5px; color: #F2B3A8; line-height: 1.45;
}
.alerte ul { margin: 4px 0 0; padding-left: 16px; }
.progression { margin-top: 18px; }
.progression-tete { display: flex; justify-content: space-between; font-size: 13px; }
.progression-tete span:first-child { font-weight: 600; }
.progression-tete span:last-child { font-family: 'Geist Mono', monospace; color: #A7B0B6; }
.progression-fond { margin-top: 8px; height: 6px; border-radius: 3px; background: #252C31; }
.progression-plein { height: 6px; border-radius: 3px; background: #F2B544; width: 0; }
.phases { margin-top: 10px; display: flex; gap: 14px; font-size: 12px; color: #8A949B; }
.phases .faite { color: #6BE0A4; }
.phases .ici { color: #F2B544; }
.fin-texte { margin-top: 18px; padding: 12px 14px; border-radius: 12px; background: rgba(46,190,120,0.08); border: 1px solid rgba(46,190,120,0.28); font-size: 13px; color: #A9E8C7; line-height: 1.45; }


.p-vide { margin-top: 18px; display: flex; flex-direction: column; gap: 10px; }
.p-vide-etape { display: flex; gap: 12px; align-items: flex-start; padding: 12px 14px; border-radius: 12px; background: #151A1D; border: 1px solid #1F2529; }
.p-vide-etape .pastille {
	width: 20px; height: 20px; border-radius: 10px; background: #252C31; color: #A7B0B6; flex-shrink: 0;
	font-family: 'Geist Mono', monospace; font-size: 11px; display: flex; align-items: center; justify-content: center;
}
.p-vide-etape b { display: block; font-size: 13.5px; font-weight: 600; color: #C9D0D4; }
.p-vide-etape span { display: block; font-size: 12.5px; color: #8A949B; margin-top: 2px; line-height: 1.4; }



.carte {
	width: 620px; height: 391px; position: relative; overflow: hidden; border-radius: 22px; color: #13213D;
	font-family: 'Geist', system-ui, sans-serif; box-shadow: inset 0 0 0 1px rgba(20,40,80,0.12); background: #E6ECF3;
	-webkit-user-select: none; user-select: none;
}
.carte .c-fond { position: absolute; left: 0; top: 0; right: 0; bottom: 0; background: linear-gradient(115deg,#E3ECF6 0%,#F4E4EE 46%,#E1EAF4 100%); }
.carte.g-retouche .c-fond { background: linear-gradient(115deg,#ECEFF0 0%,#F1EAE6 55%,#E9ECEE 100%); }
.carte .c-trame { position: absolute; left: 0; top: 0; }
.carte .c-recto, .carte .c-verso { position: absolute; left: 0; top: 0; right: 0; bottom: 0; }
.carte .c-verso { display: none; }
.carte.verso .c-recto { display: none; }
.carte.verso .c-verso { display: block; }

.c-etiq { font-size: 8.5px; font-weight: 600; letter-spacing: 0.7px; color: #5A6F94; white-space: nowrap; }
.c-val { font-size: 15px; font-weight: 600; white-space: nowrap; overflow: hidden; text-overflow: clip; min-height: 19px; line-height: 19px; }
.c-mono { font-family: 'Geist Mono', monospace; }

.c-entete { position: absolute; top: 20px; left: 22px; right: 22px; display: flex; align-items: center; gap: 12px; }
.c-titres { flex-grow: 1; }
.c-titre { font-size: 15px; font-weight: 800; letter-spacing: 1.4px; color: #1F3B6E; }
.carte.g-retouche .c-titre { text-shadow: 1.2px 0.6px 0 rgba(0,170,200,0.45); }
.c-soustitre { font-size: 9.5px; font-weight: 600; letter-spacing: 0.9px; color: #3B5687; margin-top: 2px; }
.c-soustitre i { font-weight: 500; }
.c-pays {
	width: 40px; height: 26px; border-radius: 5px; border: 1.5px solid #1F3B6E; box-sizing: border-box; display: flex; align-items: center; justify-content: center;
	font-size: 12px; font-weight: 800; letter-spacing: 0.6px; color: #1F3B6E;
}

.c-photo { position: absolute; top: 76px; left: 22px; width: 150px; height: 192px; border-radius: 8px; overflow: hidden; background: #D9E1EA; }
.c-photo-vide { position: absolute; left: 0; top: 0; }
.c-photo-img { position: absolute; left: 0; top: 0; width: 100%; height: 100%; object-fit: cover; object-position: center 30%; display: none; filter: saturate(0.9) contrast(1.02); }
.carte.avec-photo .c-photo-img { display: block; }
.carte.avec-photo .c-photo-vide { display: none; }
.carte.g-retouche .c-photo-img { filter: saturate(0.8) contrast(0.96) blur(0.25px); }
.c-photo-trame {
	position: absolute; left: 0; top: 0; right: 0; bottom: 0; pointer-events: none;
	background: repeating-linear-gradient(28deg, rgba(60,90,150,0.07) 0px, rgba(60,90,150,0.07) 1px, transparent 1px, transparent 5px);
	box-shadow: inset 0 0 0 1px rgba(31,59,110,0.18);
	border-radius: 8px;
}
.carte.g-retouche .c-photo-trame { background: none; }

.c-champs { position: absolute; top: 76px; left: 196px; right: 22px; display: flex; flex-direction: column; gap: 9px; }
.c-champs .c-nom { font-size: 20px; font-weight: 700; letter-spacing: 0.6px; min-height: 25px; line-height: 25px; }
.c-champs .c-prenoms { font-size: 16px; min-height: 20px; line-height: 20px; }
.c-grille3 { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 10px; }
.c-grille2 { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 10px; }

.c-signature { position: absolute; top: 280px; left: 22px; width: 190px; }
.c-sig { display: block; margin-top: 4px; transform: rotate(-2deg); transform-origin: left center; opacity: 0.94; }

.c-fantome { position: absolute; left: 424px; top: 272px; width: 58px; height: 74px; opacity: 0.3; filter: grayscale(1) contrast(0.8); display: none; overflow: hidden; }
.c-fantome img { width: 100%; height: 100%; object-fit: cover; object-position: center 30%; display: none; }
.carte.avec-photo .c-fantome img { display: block; }
.carte.avec-photo .c-fantome-vide { display: none; }
.carte.g-surmesure .c-fantome, .carte.g-grandemaison .c-fantome { display: block; }
.carte.avec-photo .c-fantome {
	opacity: 0.4; mix-blend-mode: multiply; filter: grayscale(1) contrast(1.1) brightness(1.15);
	-webkit-mask-image: radial-gradient(ellipse 50% 50% at 50% 45%, #000 55%, transparent 100%);
}
.carte.vierge .c-fantome { display: none; }

.c-holo {
	position: absolute; left: 500px; top: 250px; width: 92px; height: 92px; border-radius: 46px; display: none;
	background: conic-gradient(from var(--holo, 20deg), rgba(120,230,220,0.55), rgba(250,190,240,0.55), rgba(255,236,150,0.55), rgba(150,190,255,0.55), rgba(120,230,220,0.55));
	mix-blend-mode: multiply; align-items: center; justify-content: center;
}
.carte.g-grandemaison .c-holo { display: flex; }

.c-micro { position: absolute; left: 22px; right: 22px; bottom: 12px; font-size: 5.5px; letter-spacing: 0.6px; color: rgba(31,59,110,0.5); white-space: nowrap; overflow: hidden; }

.c-verso-champs { position: absolute; top: 24px; left: 26px; right: 26px; display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 14px 24px; }
.c-verso-champs .c-large { grid-column: 1 / 3; }
.c-mrz {
	position: absolute; left: 0; right: 0; bottom: 0; height: 128px; background: rgba(255,255,255,0.78); display: flex; flex-direction: column;
	justify-content: center; padding: 0 26px; font-family: 'Geist Mono', monospace; font-size: 18.5px; font-weight: 500; letter-spacing: 3.2px;
	color: #111A2C; line-height: 1.5; white-space: pre;
}
.c-mrz div { min-height: 27.75px; }


.c-grain {
	position: absolute; left: 0; top: 0; right: 0; bottom: 0; pointer-events: none; opacity: 0.5; mix-blend-mode: multiply;
	background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='220' height='220'%3E%3Cfilter id='g'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='2' stitchTiles='stitch'/%3E%3CfeColorMatrix values='0 0 0 0 0.55 0 0 0 0 0.6 0 0 0 0 0.7 0 0 0 0.09 0'/%3E%3C/filter%3E%3Crect width='220' height='220' filter='url(%23g)'/%3E%3C/svg%3E");
}
.c-lustre {
	position: absolute; left: 0; top: 0; right: 0; bottom: 0; pointer-events: none; border-radius: 22px;
	background: linear-gradient(122deg, rgba(255,255,255,0) 0%, rgba(255,255,255,0.16) 22%, rgba(255,255,255,0) 40%, rgba(255,255,255,0) 72%, rgba(255,255,255,0.07) 86%, rgba(255,255,255,0) 100%);
	box-shadow: inset 0 1px 0 rgba(255,255,255,0.6), inset 0 -1px 0 rgba(20,40,80,0.08);
}
.carte.g-retouche .c-lustre { opacity: 0.55; }

.carte.vierge .c-sig, .carte.vierge .c-holo svg { visibility: hidden; }


html.mode-carte, html.mode-carte body { background: transparent; width: 1240px; height: 782px; }
html.mode-carte .carte { zoom: 2; }

</style>
</head>
<body>
<div id="presse">
	<header id="barre">
		<div class="marque">
			<div class="marque-logo">
				<svg width="18" height="18" viewBox="0 0 18 18" aria-hidden="true"><path d="M4 7h10v6H4z" stroke="#1A1405" stroke-width="1.6" fill="none"/><path d="M6 7V3h6v4M6 13v2.5h6V13" stroke="#1A1405" stroke-width="1.6" fill="none"/></svg>
			</div>
			<div>
				<div class="marque-nom">PRESSE PS-9</div>
				<div class="marque-lieu">Pressing Delorme · arrière-boutique</div>
			</div>
		</div>
		<nav id="etapes"></nav>
		<div class="reserves">
			<div class="jauge" id="jauge-papier">
				<div class="jauge-ligne"><span class="jauge-nom">Papier sécurisé</span><span class="jauge-val">0/10</span></div>
				<div class="jauge-fond"><div class="jauge-plein"></div></div>
			</div>
			<div class="jauge film" id="jauge-film">
				<div class="jauge-ligne"><span class="jauge-nom">Film holo</span><span class="jauge-val">0/5</span></div>
				<div class="jauge-fond"><div class="jauge-plein"></div></div>
			</div>
			<button id="fermer" class="bouton-icone" aria-label="Fermer la presse" title="Fermer (Échap)">
				<svg width="14" height="14" viewBox="0 0 14 14" aria-hidden="true"><path d="m3 3 8 8M11 3l-8 8" stroke="#C9D0D4" stroke-width="1.8" stroke-linecap="round"/></svg>
			</button>
		</div>
	</header>

	<div id="corps">
		<aside id="clients">
			<div class="clients-tete"><span class="clients-titre">Clients</span><span id="clients-compte"></span></div>
			<div id="clients-liste" class="defile"></div>
			<button id="bouton-sur-place" class="bouton-pointille">+ Client sur place</button>
			<div id="sur-place" class="cache"></div>
			<div id="tarif"></div>
		</aside>

		<main id="etabli">
			<div class="etabli-mesure">85,6 × 54 MM · ÉCHELLE 1:1 ÉCRAN</div>
			<div id="toast"></div>
			<div id="support">
				<div class="repere hg"></div><div class="repere hd"></div><div class="repere bg"></div><div class="repere bd"></div>
				<div id="porte-carte">
					<div id="impression-calques">
						<div class="impr-feuille"></div>
						<div class="impr-tete"></div>
						<div class="impr-reflet"></div>
					</div>
				</div>
			</div>
			<div id="etabli-vide">
				<div class="vide-titre">Carte vierge</div>
				<div class="vide-texte">Choisis une réservation à gauche, ou un client qui attend près de la presse.</div>
			</div>
			<div id="faces">
				<button data-face="recto">Recto</button>
				<button data-face="verso">Verso</button>
			</div>
			<div id="bac">
				<svg width="46" height="34" viewBox="0 0 46 34" aria-hidden="true"><rect x="1.5" y="1.5" width="43" height="31" rx="4" fill="none" stroke="#F2B544" stroke-width="1.6"/><path d="M2.5 4 23 19.5 43.5 4" fill="none" stroke="#F2B544" stroke-width="1.6" stroke-linejoin="round"/></svg>
				<div class="bac-titre">L'enveloppe est dans le bac.</div>
				<div class="bac-texte"></div>
			</div>
		</main>

		<aside id="panneau">
			<div id="panneau-contenu"></div>
			<div id="panneau-actions">
				<button id="retour" class="bouton-second">Retour</button>
				<button id="suivant" class="bouton-principal"></button>
			</div>
		</aside>
	</div>
</div>
<script>


window.Presse = window.Presse || {};
(function (P) {
	'use strict';

	
	P.action = function (nom, donnees) {
		try {
			if (window.gmod && typeof window.gmod.action === 'function') window.gmod.action(nom, JSON.stringify(donnees || {}));
		} catch (e) {   }
	};

	var dernierSon = {};
	P.son = function (nom) {
		var t = Date.now();
		if (dernierSon[nom] && t - dernierSon[nom] < 45) return;
		dernierSon[nom] = t;
		try {
			if (window.gmod && typeof window.gmod.son === 'function') window.gmod.son(nom);
		} catch (e) {   }
	};

	
	P.el = function (balise, attributs, enfants) {
		var id = null;
		var diese = balise.indexOf('#');
		if (diese >= 0) {
			id = balise.slice(diese + 1).split('.')[0];
			balise = balise.slice(0, diese) + balise.slice(diese + 1 + id.length);
		}
		var morceaux = balise.split('.');
		var noeud = document.createElement(morceaux[0] || 'div');
		if (id) noeud.id = id;
		if (morceaux.length > 1) noeud.className = morceaux.slice(1).join(' ');
		if (attributs) {
			Object.keys(attributs).forEach(function (cle) {
				var v = attributs[cle];
				if (v === undefined || v === null || v === false) return;
				if (cle === 'texte') noeud.textContent = v;
				else if (cle === 'html') noeud.innerHTML = v;
				else if (cle === 'style' && typeof v === 'object') Object.keys(v).forEach(function (k) { noeud.style[k] = v[k]; });
				else if (cle.slice(0, 2) === 'on' && typeof v === 'function') noeud.addEventListener(cle.slice(2), v);
				else noeud.setAttribute(cle, v === true ? '' : v);
			});
		}
		if (enfants) P.ajouter(noeud, enfants);
		return noeud;
	};
	P.ajouter = function (parent, enfants) {
		(Array.isArray(enfants) ? enfants : [enfants]).forEach(function (e) {
			if (e === null || e === undefined || e === false) return;
			parent.appendChild(typeof e === 'string' || typeof e === 'number' ? document.createTextNode(String(e)) : e);
		});
		return parent;
	};
	P.vider = function (noeud) { while (noeud.firstChild) noeud.removeChild(noeud.firstChild); return noeud; };
	P.$ = function (sel, racine) { return (racine || document).querySelector(sel); };

	P.echapper = function (s) {
		return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
			return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
		});
	};

	
	P.argent = function (n) {
		n = Math.round(Number(n) || 0);
		var s = String(Math.abs(n)).replace(/\B(?=(\d{3})+(?!\d))/g, ' ');
		return (n < 0 ? '-' : '') + s + ' $';
	};

	P.dureeTexte = function (minutes) {
		minutes = Math.round(minutes || 0);
		if (minutes >= 60 && minutes % 60 === 0) return (minutes / 60) + ' h';
		if (minutes > 60) return Math.floor(minutes / 60) + ' h ' + (minutes % 60);
		return minutes + ' min';
	};

	
	P.hacher = function (s) {
		s = String(s);
		var h = 2166136261;
		for (var i = 0; i < s.length; i++) {
			h ^= s.charCodeAt(i);
			h = Math.imul(h, 16777619);
		}
		return h >>> 0;
	};
	P.hasard = function (graine) {
		var a = graine >>> 0;
		var f = function () {
			a = (a + 0x6D2B79F5) >>> 0;
			var t = a;
			t = Math.imul(t ^ (t >>> 15), t | 1);
			t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
			return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
		};
		f.entre = function (a1, b1) { return a1 + f() * (b1 - a1); };
		f.entier = function (a1, b1) { return Math.floor(a1 + f() * (b1 - a1 + 1)); };
		f.choix = function (liste) { return liste[Math.floor(f() * liste.length)]; };
		return f;
	};

	P.sansAccents = function (s) {
		return String(s || '').normalize('NFD').replace(/[̀-ͯ]/g, '');
	};

	P.initiales = function (nom) {
		var mots = String(nom || '').trim().split(/\s+/).filter(Boolean);
		if (!mots.length) return '?';
		var a = mots[0].charAt(0);
		var b = mots.length > 1 ? mots[mots.length - 1].charAt(0) : mots[0].charAt(1);
		return (a + (b || '')).toUpperCase();
	};

	
	P.prenomDe = function (nom) { return String(nom || '').trim().split(/\s+/)[0] || ''; };

	P.FORMULES = {
		1: { n: 1, cle: 'retouche', nom: 'Retouche', couverture: 20, impression: 20 },
		2: { n: 2, cle: 'surmesure', nom: 'Sur-mesure', couverture: 40, impression: 30 },
		3: { n: 3, cle: 'grandemaison', nom: 'Grande maison', couverture: 60, impression: 45 }
	};
	P.formuleDeGamme = function (gamme) {
		for (var k = 1; k <= 3; k++) if (P.FORMULES[k].cle === gamme) return k;
		return 0;
	};

	
	P.metres = function (unites) { return unites * 0.01905; };

	
	P.lireDate = function (texte) {
		var m = /^(\d{2}) (\d{2}) (\d{4})$/.exec(String(texte || ''));
		if (!m) return null;
		var j = +m[1], mo = +m[2], a = +m[3];
		var d = new Date(a, mo - 1, j);
		if (d.getFullYear() !== a || d.getMonth() !== mo - 1 || d.getDate() !== j) return null;
		return d;
	};
	P.ecrireDate = function (d) {
		var z = function (n) { return (n < 10 ? '0' : '') + n; };
		return z(d.getDate()) + ' ' + z(d.getMonth() + 1) + ' ' + d.getFullYear();
	};
})(window.Presse);

</script>
<script>


window.Presse = window.Presse || {};
Presse.GLYPHES = {"a":[150,"M108-60Q104-60 104-62Q104-64 108-68Q124-81 124-92Q124-99 112-100Q90-100 58-68Q27-36 27-20Q27-14 33-14Q40-14 50-22Q60-28 86-52Q92-58 97-58Q104-58 104-52Q104-50 102-48Q101-46 97-42Q93-37 90-33Q81-20 81-16Q81-6 89-6Q100-6 128-25Q158-44 182-64L206-83Q209-86 212-86Q215-86 215-82L215-81Q176-48 134-20Q91 8 78 8Q62 8 62-8Q62-12 63-16Q64-20 64-21Q64-22 64-23Q62-23 44-10Q26 4 13 4Q0 4 0-10Q0-24 19-48Q38-72 69-91Q100-110 130-110Q138-110 142-107Q147-104 147-96Q147-89 132-74Q118-60 108-60Z"],"b":[116,"M170-81L182-81Q135-39 90-33Q78-17 64-6Q49 6 39 6Q27 6 27-8Q27-22 40-48Q18-68 18-92Q18-104 26-112Q36-120 52-120Q68-120 78-116Q128-192 191-276L212-304Q218-310 222-310Q230-310 231-302L231-299Q231-298 228-294Q130-165 91-108Q104-94 104-77Q104-60 96-42Q130-46 170-81ZM32-90Q32-76 46-61Q56-78 74-107Q66-111 58-111Q32-111 32-90ZM58-52Q70-44 82-42Q91-58 91-72Q91-86 84-96Q67-72 58-52ZM56-16Q64-16 76-32Q64-32 52-39Q50-30 50-26Q50-16 56-16Z"],"c":[122,"M177-83Q181-86 184-86Q186-86 186-82L186-81Q147-46 105-20Q63 7 35 7Q13 7 13-19Q13-46 45-76Q76-108 114-108Q124-106 127-104Q130-102 130-97Q130-92 121-81Q112-69 104-69Q96-70 96-75Q96-77 100-82Q108-89 108-92Q108-96 103-96Q86-96 59-67Q32-39 32-20Q32-6 51-6Q69-6 90-20Q127-42 164-73Z"],"d":[138,"M92-72L108-96Q106-96 105-96Q84-96 50-64Q16-32 16-20Q16-16 20-16Q32-16 58-37Q84-58 92-72ZM204-81Q100 3 78 3Q69 3 69-7Q69-17 76-40Q76-41 76-41Q18 6-1 6Q-14 6-14-3Q-14-24 31-64Q76-105 104-105Q107-105 111-100Q122-117 240-284Q252-300 260-300Q268-300 268-295Q268-282 182-177Q150-137 123-94Q96-50 96-28Q96-18 102-18Q108-18 125-30Q159-54 184-75L194-83Q198-86 200-86Q204-86 204-82Z"],"e":[129,"M184-83Q188-86 191-86Q194-86 194-82L194-81Q142-38 108-16Q73 5 45 5Q22 5 22-17Q22-50 56-84Q88-118 111-118Q124-118 124-104Q121-76 44-30L44-25Q44-8 62-8Q79-8 99-20Q138-43 172-72ZM98-102Q87-102 70-84Q52-66 46-42Q70-56 87-73Q104-89 104-96Q104-102 98-102Z"],"f":[132,"M36 0L46-14Q32-40 0-40Q-11-40-18-36Q-26-32-26-25Q-26-17-12-8Q2 2 14 2Q27 2 36 0ZM54 18Q54 14 53 8Q-70 183-70 200Q-70 204-64 204Q-42 204-14 173Q14 142 34 98Q54 54 54 18ZM196-81Q120-17 71 1Q72 8 72 16Q72 44 57 81Q41 118 18 149Q-5 180-32 201Q-60 222-81 222Q-96 222-96 211Q-96 188 28 12Q20 13 17 13Q-8 13-24 2Q-38-8-38-21Q-38-34-26-41Q-14-48 4-48Q36-48 56-28L170-183Q170-184 168-184Q124-138 92-106Q59-75 48-66L37-58L34-66Q72-96 105-130Q138-162 151-180L164-198Q199-241 207-250Q220-264 226-264Q234-264 234-255Q234-248 204-205Q174-162 158-139Q106-66 94-50L67-12L68-8Q106-22 150-54L187-83Q191-86 194-86Q196-86 196-82Z"],"g":[148,"M204-83Q208-86 211-86Q214-86 214-82L214-81Q166-41 138-23L38 42L7 86Q-65 184-65 192Q-73 209-80 209Q-90 209-90 196Q-90 184-78 163Q-66 142-54 129L-6 79Q0 70 18 44Q37 18 43 10L64-22L66-24Q66-25 64-25Q35 0 16 0Q-4 0-4-12Q-4-23 11-42Q26-60 47-78Q68-95 94-108Q120-120 140-120Q160-120 160-106Q160-96 141-82Q122-68 118-68Q114-68 114-70Q114-74 118-76Q134-88 134-99Q134-110 126-110Q104-110 64-72Q25-35 25-20Q25-15 32-15Q40-15 57-27Q74-38 84-50L97-66Q100-70 104-70Q108-70 110-68Q114-65 114-62L53 22L127-25Q160-45 193-73Z"],"h":[162,"M218-84Q222-86 224-86Q228-86 228-83L228-82Q188-48 150-22Q112 6 97 6Q82 6 82-6Q82-18 102-50Q120-80 120-83Q120-85 118-85Q112-85 79-56Q46-28 20-3Q11 6 7 6Q4 6 4 0Q4-6 10-14L184-280Q190-288 199-288Q208-288 208-282Q208-279 206-275Q203-271 172-227Q141-184 136-176Q132-168 93-110Q54-52 52-48Q50-45 50-43Q50-41 51-41Q53-41 54-42Q70-58 97-79Q125-100 136-100Q140-100 142-97Q146-94 146-88Q146-82 126-54Q106-26 106-18Q106-10 112-10Q117-10 138-24Q176-49 207-74Z"],"i":[94,"M110-151Q114-151 117-148Q120-145 120-140Q120-134 112-126Q105-117 100-117Q94-117 92-120Q89-124 89-128Q89-132 97-142Q105-151 110-151ZM151-84Q155-86 157-86Q160-86 160-83L160-82Q162-82 133-60Q104-38 71-16Q38 6 30 6Q16 6 16-6Q16-20 40-60Q66-100 77-100Q86-100 86-94Q86-88 62-58Q40-30 40-17Q40-10 45-10Q50-10 71-24Q108-49 140-74Z"],"j":[93,"M-41 56Q-36 58-32 60Q-28 54-24 50Q-35 54-40 54Q-40 55-41 56ZM110-151Q114-151 117-148Q120-145 120-140Q120-134 112-126Q105-117 100-117Q94-117 92-120Q89-124 89-128Q89-132 97-142Q105-151 110-151ZM-27 98Q-27 90-28 84Q-107 191-107 201Q-107 206-103 206Q-93 206-75 188Q-56 171-42 145Q-27 118-27 98ZM-38 70Q-50 57-72 57Q-78 56-78 52Q-78 48-72 48Q-71 48-56 49Q-43 49-18 40L66-76Q67-78 67-79Q67-81 66-81Q64-81 62-80L36-58L34-66L60-87Q78-105 85-105Q88-105 90-103Q92-100 92-96Q92-82 14 26Q34 15 42 4Q44 1 48 1Q50 1 50 4Q50 21 4 40L-19 72Q-10 82-10 103Q-10 124-30 153Q-51 183-76 202Q-102 222-116 222Q-131 222-131 209Q-131 200-38 70Z"],"k":[159,"M168-140Q168-145 161-145Q155-145 136-132Q118-118 103-105L88-92Q88-91 92-91Q96-91 98-83Q100-76 104-76Q116-76 142-102Q168-128 168-140ZM215-83Q218-86 222-86Q224-86 224-82L224-81Q185-46 146-21Q116 1 98 1Q80 1 72-12Q65-26 65-41Q65-56 68-61Q71-66 71-68Q71-69 68-69Q64-69 37-34Q10 0 8 0Q4 0 2-2Q-1-4-1-6Q-1-10 6-21Q14-32 54-88Q94-144 95-147Q96-150 96-151Q96-152 95-152Q93-152 92-151Q91-150 77-141Q46-120 34-120Q22-120 22-129Q22-137 27-143Q32-149 38-149Q42-149 44-142Q46-136 50-136Q54-136 61-139Q68-142 74-148Q81-152 90-160Q98-167 104-172Q120-187 124-190Q134-206 196-282Q204-292 211-292Q218-292 218-288Q218-284 216-281Q213-278 178-233Q143-188 108-140Q72-93 72-90Q72-87 74-87Q82-95 94-107Q106-118 134-138Q162-158 179-158Q196-158 196-149Q196-132 158-100Q119-68 104-68L94-70Q90-70 87-62Q84-54 84-44Q84-14 107-14Q119-14 134-23Q166-42 202-73Z"],"l":[121,"M176-83Q180-86 183-86Q186-86 186-82L186-81Q134-38 107-21Q72 6 48 6Q27 6 27-20Q27-53 70-119Q114-184 168-237Q222-290 249-290Q262-290 262-278Q262-251 196-188Q130-124 66-80Q48-44 48-26Q48-8 61-8Q74-8 95-22Q130-44 164-72ZM236-274Q216-274 162-213Q108-152 74-92Q131-133 186-192Q241-252 241-269Q241-274 236-274Z"],"m":[228,"M58-87L58-92Q58-95 68-95Q74-95 74-88Q74-80 57-54Q40-28 40-28Q40-26 42-26Q44-26 88-62Q132-96 141-96Q150-96 150-90Q150-84 145-76Q140-68 124-48Q108-28 107-26Q106-25 106-23Q106-21 109-21Q112-21 158-55Q204-89 211-89Q218-89 218-84Q218-74 196-48Q174-24 174-17Q174-10 179-10Q184-10 205-24Q242-49 274-74L285-84Q289-86 292-86Q294-86 294-83L294-82Q189 6 164 6Q150 6 150-6Q150-16 164-35Q178-54 178-56Q178-58 177-58Q176-58 136-30Q96-1 89-1Q86-1 83-4Q80-6 80-10Q80-18 102-46Q124-73 124-76Q124-78 120-78Q117-78 50-23L24-3Q18 2 15 2Q12 2 8 1Q6-1 6-4Q6-8 14-22Q23-35 37-54Q58-84 58-87Z"],"n":[193,"M259-82Q154 6 128 6Q114 6 114-6Q114-18 125-34Q136-50 146-63Q157-76 157-78Q157-81 156-81Q109-50 100-43Q92-36 72-20Q52-4 46 0Q40 4 33 4Q26 4 26-2Q26-9 54-46Q81-83 81-88Q81-88 79-88Q78-88 36-58L34-66Q70-94 82-102Q94-110 102-110Q110-110 110-102Q110-98 82-62Q54-26 54-23Q54-20 55-20Q57-20 112-61Q168-101 180-101Q183-101 186-98Q190-96 190-93Q190-87 163-53Q136-20 136-15Q136-10 143-10Q149-10 170-24Q207-48 238-74L250-84Q253-86 256-86Q259-86 259-83Z"],"o":[116,"M94-43Q122-43 162-74L170-72Q121-31 86-31Q82-31 80-32Q66-15 50-5Q34 6 22 6Q3 6 3-16Q3-37 38-72Q32-87 32-103Q32-119 44-129Q56-139 71-139Q86-139 96-129Q107-119 107-100Q107-72 88-44Q90-43 94-43ZM78-48Q94-74 94-92Q94-110 85-119Q76-128 68-128Q50-128 50-110Q50-92 58-74Q66-56 78-48ZM24-18Q24-8 36-8Q50-8 70-35Q56-42 46-60Q24-36 24-18Z"],"p":[168,"M234-82Q128 6 104 6Q89 6 89-5Q89-17 116-49Q144-82 144-90Q143-92 142-92Q128-92 97-70Q-104 212-132 212Q-137 212-141 208Q-144 204-144 196Q-144 162-76 81Q-8 0 63-56L107-120L107-120Q107-122 105-122Q95-104 51-69L36-58L34-66Q72-96 105-130Q138-162 151-180L164-198Q172-207 180-207Q188-207 188-202Q188-200 187-198Q186-197 176-182Q166-168 146-139Q126-111 108-86Q137-102 152-102Q166-102 166-96Q166-76 126-35Q113-21 113-17Q113-12 120-12Q128-12 146-25Q182-50 214-74L224-84Q228-86 231-86Q234-86 234-83ZM-125 195Q-110 195 46-31Q-20 25-74 91Q-128 158-128 192Q-128 195-125 195Z"],"q":[154,"M210-83Q213-86 216-86Q219-86 219-82L219-81Q174-44 136-18Q97 8 70 8Q67 8 67 14Q67 42 40 91Q14 140-21 179Q-56 217-75 217Q-80 217-85 213Q-90 208-90 203Q-90 194-35 118Q20 42 64-16Q64-18 64-19Q64-20 62-20Q38 1 16 1Q2 1 2-10Q2-26 24-53Q46-80 81-102Q116-124 146-124Q161-124 161-113Q161-102 146-87Q131-72 120-72Q118-72 118-75Q118-78 125-82Q132-85 138-92Q144-100 144-106Q144-113 134-113Q110-113 69-76Q29-39 29-22Q29-15 39-15Q50-15 88-48Q98-58 101-59Q104-60 110-60Q114-60 114-54Q114-49 96-28Q78-8 78-6Q78-4 80-4Q90-4 102-9Q116-14 124-19L132-24Q160-42 198-74ZM-64 194Q-64 198-62 198Q-54 198-35 180Q-16 162 3 136Q22 111 37 81Q52 52 52 32Q52 30 51 30Q44 30-10 106Q-64 183-64 194Z"],"r":[110,"M166-83Q170-86 173-86Q176-86 176-82L176-81Q138-51 102-25Q66 2 48 2Q36 2 36-12Q36-26 48-39Q60-52 72-62Q84-72 84-76Q84-79 80-83Q76-88 74-89Q65-80 36-58L34-66Q66-90 71-99L71-104Q71-116 74-120Q76-125 86-133Q95-141 98-141Q102-141 105-138Q108-136 108-134Q108-131 106-128Q104-124 102-122Q100-120 98-117Q94-114 94-112Q93-111 92-108Q92-105 89-103Q86-101 86-98Q86-95 90-85Q94-74 94-70Q94-65 76-47Q58-30 58-18Q58-12 63-12Q70-12 89-25L95-29Q128-52 156-74Z"],"s":[100,"M155-83Q159-86 162-86Q164-86 164-82L164-81Q126-48 83-20Q40 8 29 8Q18 8 10 4Q2 0 2-6Q2-11 5-15Q8-18 10-18Q13-18 19-11Q24-3 30-3Q42-3 48-28Q54-52 54-61Q54-70 53-70Q52-70 51-70L36-58L34-66Q66-90 71-99Q74-107 80-107Q83-107 83-104Q83-102 80-94Q76-86 70-56Q64-28 64-23Q64-18 67-18Q102-40 141-72Z"],"t":[94,"M326-212L254-216Q210-216 166-212L169-202Q169-196 136-160Q104-124 72-81Q39-38 39-18Q39-10 45-10Q50-10 71-24Q109-49 140-74L152-84Q155-86 158-86Q160-86 160-83L160-82Q162-82 133-60Q104-38 72-16Q39 6 30 6Q16 6 16-6Q16-26 37-59Q58-92 84-122Q109-152 132-178Q154-205 156-211Q102-206 72-199L62-197Q58-196 58-190Q58-186 51-186Q44-186 34-190Q24-193 24-199Q24-205 34-207Q108-220 138-223Q170-226 180-226Q190-227 212-228Q234-228 241-228Q264-229 294-229Q324-229 330-226Q337-224 337-217Q337-212 326-212Z"],"u":[144,"M66-6Q66-14 73-26Q80-38 81-40Q82-42 80-42Q78-42 76-39Q73-36 45-18Q18 0 7 0Q0 0 0-9Q0-18 28-56Q56-93 68-93Q70-93 72-91Q74-88 74-87Q74-86 49-56Q23-27 23-18Q23-16 25-16Q34-16 66-42Q98-68 111-82Q124-96 132-96Q139-96 139-89Q139-85 136-81Q133-77 125-67Q116-56 110-48Q90-22 90-16Q90-10 95-10Q100-10 121-24Q159-49 190-74L202-84Q205-86 208-86Q210-86 210-83L210-82Q212-82 183-60Q154-38 122-16Q89 6 80 6Q66 6 66-6Z"],"v":[128,"M144-80L136-83Q126-83 32-2Q24 6 19 6Q15 6 13 4Q10 0 10-3Q10-7 28-37Q44-68 44-70Q44-72 42-72Q36-68 32-68Q28-68 28-71Q28-73 30-75Q52-92 60-92Q68-92 68-82Q68-72 56-51Q43-30 43-26Q43-23 45-23Q46-23 49-25Q52-27 76-48Q157-112 164-112Q165-112 165-112Q168-112 171-110Q174-108 174-104Q174-100 162-90Q151-80 144-80Z"],"w":[187,"M176-66L174-82Q174-86 176-89Q178-92 182-92Q186-92 189-85Q192-78 192-72Q192-46 164-19Q136 8 106 8Q99 8 95 4Q91 0 91-7Q91-14 98-27Q104-40 104-43Q104-46 103-46Q102-46 100-45Q50-3 27-3Q13-3 13-15Q13-34 41-68Q70-102 82-102Q89-102 89-100Q89-97 80-88Q70-79 52-56Q33-32 33-22Q33-16 43-16Q53-16 87-43Q121-70 142-92Q150-100 156-100Q162-100 162-97Q162-93 159-90Q157-86 144-71Q112-32 112-9Q112-3 116-3Q134-3 156-23Q176-42 176-66Z"],"x":[127,"M3 0Q0 0 0-3Q0-5 4-10Q18-25 51-50Q58-80 58-84Q58-87 54-90Q51-92 51-93Q51-94 54-98Q68-107 73-107Q80-107 80-99Q80-95 72-67Q134-112 144-112Q148-112 150-109Q152-106 152-104Q152-104 128-90Q104-76 69-52Q66-36 66-26Q66-10 74-10Q80-10 116-32Q146-52 174-75L184-83Q187-86 190-86Q192-86 192-82L192-81Q90 3 67 3Q47 3 47-22Q47-26 48-36Q27-20 11-4Q5 0 3 0Z"],"y":[168,"M33 57L40 48Q48 39 50 36Q35 42 26 45Q18 47 18 48ZM36 87Q36 82 34 76Q-40 168-40 186Q-40 188-38 188Q-30 188-12 172Q6 155 20 130Q36 106 36 87ZM-4 48Q-3 44-2 44Q-2 44 2 43Q4 43 20 39Q36 34 58 25Q122-56 126-64Q130-71 130-72Q130-74 128-74Q126-74 124-70Q122-70 110-59Q98-48 86-38Q74-28 59-20Q44-11 32-11Q22-11 22-19Q22-38 47-70Q72-102 80-102Q88-102 88-98Q88-96 66-67Q43-38 43-32Q43-24 48-24Q56-24 99-61Q142-98 152-98Q155-98 158-94Q160-92 160-88Q160-77 88 10Q156-27 214-74L225-84Q229-86 232-86Q234-86 234-84L234-82Q236-82 207-60Q178-38 154-20Q129-4 78 22L42 66Q50 76 50 90Q50 112 30 141Q10 169-14 188Q-38 206-54 206Q-58 206-62 203Q-66 200-66 194Q-66 188-60 177Q-54 166-43 150Q-32 135-22 123Q-12 110 4 92Q20 74 27 64Q18 56 7 54Q-4 52-4 48Z"],"z":[118,"M-73 196Q-61 196-33 168Q-5 140 20 100Q46 60 50 33Q-2 66-40 109Q-78 151-78 188Q-78 196-73 196ZM104 3Q88 9 66 23L66 26Q66 56 35 100Q4 146-32 177Q-68 209-86 209Q-98 209-98 194Q-98 174-84 149Q-70 124-47 101Q-2 54 50 22Q48-4 17-6Q10-6 10-11Q10-12 16-17Q24-21 39-30Q54-40 78-60Q100-80 100-91Q100-96 96-96Q84-96 52-70L36-58L34-66Q40-70 48-76Q92-113 114-113Q128-113 128-98Q128-69 37-18Q33-16 33-14Q33-12 34-12Q59-6 64 13Q76 6 89 0Q102-6 106-6Q110-6 110-3Q110 0 104 3Z"],"A":[400,"M66-137Q66-124 112-113Q138-107 175-103Q128-144 83-144Q66-144 66-137ZM264-4Q275-4 316-86Q260-85 247-85Q233-85 208-86Q238-50 256-10Q259-4 264-4ZM421-342Q404-342 377-307Q350-272 304-207Q259-142 220-100Q255-99 281-99Q308-99 324-100Q359-170 393-248Q426-326 426-338Q426-342 421-342ZM350-101L454-108Q458-108 458-104Q458-100 452-96Q445-92 426-90Q406-88 343-87Q292 12 271 12Q257 12 251 0Q229-44 200-78L185-64Q111 5 12 5Q-12 5-31 1Q-50-2-50-9Q-50-14-44-14Q-41-14-36-12Q-21-6 20-6Q95-6 162-64Q186-86 186-87Q139-90 107-100Q50-116 50-138Q50-145 58-150Q66-155 80-155Q140-155 193-102Q198-102 200-101Q244-149 308-237Q330-268 353-296Q400-355 430-355Q450-355 450-338Q450-326 417-248Q385-170 350-101Z"],"B":[388,"M294-197Q294-197 316-198Q352-198 369-185Q386-172 386-148Q386-124 364-91Q342-58 307-32L336-32Q353-32 360-34Q367-35 368-35Q375-35 375-28Q375-20 365-20Q326-20 291-20Q235 15 181 15Q156 15 140 6Q126-4 126-14Q126-24 134-29Q142-34 157-34Q216-34 288-32Q318-56 336-89Q354-121 354-147Q354-188 310-188Q292-188 273-183Q254-178 251-175Q247-173 246-173Q243-173 243-177Q243-182 256-188Q313-215 368-261Q422-306 422-326Q422-335 408-335Q351-334 252-250Q232-198 186-123Q140-48 90 11Q40 70 16 70Q0 70 0 55Q0 20 68-72Q135-162 220-239Q235-276 235-292Q235-309 227-319Q219-328 204-333Q179-340 152-340Q124-340 110-338Q96-337 75-333Q54-330 41-320Q28-311 28-297Q28-282 42-275Q56-267 76-264Q96-261 116-258Q136-254 150-244Q164-234 164-215Q164-210 162-210Q160-210 159-212Q158-213 154-218Q150-224 141-228Q132-231 114-234Q96-238 80-241Q64-245 47-251Q30-257 20-268Q10-279 10-294Q10-308 23-320Q36-332 56-338Q98-350 144-350Q262-350 262-288Q262-283 259-272Q360-354 423-354Q451-354 451-336Q451-312 400-267Q348-222 294-197ZM28 56Q42 56 106-37Q169-130 207-210Q132-138 74-61Q16 16 16 44Q16 56 28 56ZM272-21L182-23Q144-23 144-12Q144-5 156 1Q170 6 186 6Q231 6 272-21Z"],"C":[214,"M34-182Q61-182 92-190Q152-258 218-305Q285-352 331-352Q354-352 354-340Q354-324 319-296Q284-266 228-236Q172-206 118-188Q78-140 52-96Q28-52 28-24Q28 16 78 16Q107 16 142-2Q176-20 198-38Q204-41 207-41Q211-41 211-37Q211-34 209-32Q186-16 167-4Q149 6 120 17Q90 28 63 28Q0 28 0-20Q0-79 81-177Q57-171 35-170Q29-170 29-176Q29-182 34-182ZM316-338Q286-338 234-298Q182-259 130-202Q177-218 224-245Q272-272 300-296Q328-320 328-330Q328-338 316-338Z"],"D":[394,"M259-8Q272-8 298-32Q322-55 352-94Q337-91 324-91Q292-91 276-106Q260-122 260-149Q260-177 279-215Q297-253 324-286Q352-319 387-342Q422-364 454-364Q488-364 488-328Q488-292 459-234Q430-174 388-116Q418-128 452-150Q486-172 496-177Q507-182 512-182Q518-182 521-180Q524-177 524-174Q524-166 508-164Q492-160 447-134Q402-108 376-100Q340-52 306-23Q273 6 252 6Q223 6 223-35Q223-46 226-68Q228-90 228-96Q228-136 204-136Q196-136 186-132Q158-90 140-66Q122-42 98-13Q52 42 15 42Q0 42 0 30Q0 8 55-47Q110-101 162-131Q194-179 212-206Q230-232 258-270Q286-306 308-330Q342-363 366-363Q375-363 375-358Q375-354 372-352Q365-348 361-346Q321-320 275-260Q246-220 196-146Q205-149 214-149Q224-149 231-145Q238-141 241-134Q246-121 246-104L240-36Q240-8 259-8ZM349-108Q356-108 364-109Q407-168 438-230Q470-291 470-322Q470-354 444-354Q412-354 374-321Q336-288 311-243Q286-198 286-162Q286-108 349-108ZM30 28Q48 28 77-8Q106-44 154-117Q110-91 66-45Q22 2 22 20Q22 28 30 28Z"],"E":[336,"M86-222Q86-210 112-210Q138-210 196-219Q254-227 271-227Q298-227 298-212Q298-188 208-148Q171-132 134-114Q96-96 70-73Q44-50 44-28Q44-8 86-8Q110-8 158-16Q206-23 240-23Q302-23 302 11Q302 15 297 15Q294 15 286 10Q260-3 228-3Q212-2 152 5Q92 12 76 12Q16 12 16-20Q16-43 42-68Q68-92 106-112Q143-132 180-149Q218-166 244-180Q270-194 270-202Q270-206 261-206Q145-190 94-190Q52-190 52-209Q52-230 102-265Q153-300 226-326Q104-328 20-337Q16-338 16-343Q16-350 26-350Q30-350 66-347Q169-339 206-339Q243-339 265-340Q352-368 414-368Q436-368 436-359Q436-328 255-326Q188-303 136-271Q86-238 86-222Z"],"F":[204,"M32-21L28-12Q28-10 29-10Q54-10 88-52Q116-86 157-146Q143-144 111-144Q80-144 68-146Q58-148 57-154Q57-158 58-158Q60-159 94-159Q128-159 168-160Q245-274 294-320Q210-306 114-306Q78-306 30-308Q26-308 26-305Q26-304 26-300Q26-296 20-296Q13-296 2-302Q-8-310-8-317Q-8-331 10-331Q96-325 173-325Q250-325 310-334Q370-384 426-384Q448-384 448-376Q448-362 388-342Q357-332 316-324Q280-290 234-223Q218-202 192-162L266-168Q277-168 277-156Q277-152 268-148Q258-144 248-138Q239-132 239-123Q239-115 234-115Q211-115 211-124Q211-134 224-146Q224-148 220-148L190-147L182-146Q118-48 82-14Q48 18 20 18Q2 18 2 4Q2-6 10-16Q18-26 25-26Q32-26 32-21ZM409-370Q372-370 332-338Q388-348 406-360Q413-365 413-368Q413-370 409-370Z"],"G":[226,"M32-42Q48-30 80-30Q94-30 112-32Q130-52 183-128Q236-204 264-231Q266-232 266-235Q266-238 264-238L231-218Q198-198 150-178Q102-158 66-158Q10-158 10-192Q10-212 30-241Q0-242 0-254Q0-257 2-260Q4-262 6-262Q8-262 17-259Q26-256 40-255Q74-298 126-332Q179-366 218-366Q241-366 241-354Q241-340 210-315Q179-290 133-268Q86-246 50-242Q38-223 38-208Q38-177 92-177Q123-177 178-201Q233-226 289-268Q366-329 377-340Q380-345 383-345Q386-345 389-342Q392-340 392-337Q392-334 388-332Q348-300 308-256Q268-213 243-181Q219-148 186-102Q152-56 139-38Q172-46 201-59Q230-72 236-78Q242-78 242-73Q242-66 205-50Q169-34 128-24Q79 37 42 37Q26 37 19 21Q12 6 12-13Q12-31 15-42Q18-54 23-54Q27-54 28-52Q30-50 31-47Q32-44 32-42ZM194-348Q168-348 126-320Q85-291 60-256Q104-264 157-294Q209-325 209-341Q209-348 194-348ZM51 12Q70 12 99-17Q80-14 59-14Q38-14 28-24Q24-24 24-16Q24-8 25-3Q26 2 33 8Q39 12 51 12Z"],"H":[327,"M508-366Q508-344 466-308Q424-273 348-222Q302-160 269-102Q237-46 237-24Q237-2 250-2Q258-2 274-11Q290-20 301-30L312-40Q315-43 318-43Q320-43 320-41Q320-28 288-9Q256 10 240 10Q210 10 210-14Q210-38 234-85Q258-132 296-187Q213-134 172-106Q119-34 66 20Q14 73-7 73Q-18 73-18 64Q-18 36 24-4Q67-44 143-98Q190-164 222-225Q254-285 254-312Q254-344 222-351Q198-357 171-357Q144-357 128-356Q112-354 94-350Q74-346 63-336Q51-326 51-313Q51-298 78-288Q106-280 139-270Q173-262 182-248Q186-244 188-232Q188-228 186-228Q184-228 182-232Q177-242 153-251Q128-259 102-264Q76-268 55-279Q34-290 34-306Q34-322 44-334Q54-346 69-352Q83-358 105-361Q138-366 182-366Q226-366 251-351Q276-336 276-310Q276-255 187-128Q211-144 255-172Q299-201 312-210Q363-280 415-327Q466-374 498-374Q508-374 508-366ZM-1 62Q13 62 49 22Q86-17 128-76Q-4 17-4 57Q-4 62-1 62ZM486-363Q472-363 440-330Q406-298 366-246Q490-330 490-360Q490-363 486-363Z"],"I":[168,"M288-324Q262-298 176-170Q247-182 264-182Q280-182 298-176Q316-170 316-162Q316-158 314-156Q311-154 308-154Q306-154 282-162Q260-168 238-168Q217-168 170-160Q78-26 49 0Q34 14 24 14Q16 14 16 2Q16-4 20-14Q23-24 29-24Q31-24 32-19Q32-15 33-15Q43-15 70-51Q98-86 145-156Q88-144 58-144Q0-144 0-175Q0-205 51-252Q102-298 175-334Q248-370 302-370Q341-370 341-349Q341-333 322-314Q302-294 290-294Q288-294 288-298Q288-302 290-303Q300-308 309-319Q318-330 318-340Q318-358 281-358Q244-358 182-326Q120-294 75-253Q30-212 30-185Q30-158 82-158Q102-158 152-166Q206-242 230-274Q274-331 290-331Q292-331 292-330Z"],"J":[282,"M140-79Q164-62 208-62L210-62Q238-114 264-158Q188-112 140-79ZM436-316Q436-332 412-336Q369-285 316-202Q375-238 405-264Q436-290 436-316ZM130-88Q178-122 276-178Q336-282 384-336Q332-332 282-310Q231-287 196-256Q162-224 140-189Q119-154 119-128Q119-103 130-88ZM205-52L194-52Q150-52 124-67Q-4 28-4 118Q-4 174 34 174Q53 174 72 156Q83 145 92 136Q100 126 113 106Q126 87 134 74Q142 60 158 34Q172 8 180-6Q188-21 205-52ZM448-316Q447-287 410-256Q374-224 303-181Q264-118 232-63Q281-70 314-98Q316-100 319-100Q322-100 322-97Q322-94 310-86Q300-78 276-68Q253-58 228-54Q148 81 118 119Q78 170 53 184Q38 192 24 192Q2 192-10 173Q-22 154-22 130Q-22 25 112-76Q93-93 93-123Q93-154 116-191Q140-228 178-261Q217-294 274-318Q332-341 392-344Q416-369 434-382Q440-386 449-386Q458-386 458-381Q458-378 451-374Q444-368 440-366L420-344Q432-342 440-334Q448-326 448-316Z"],"K":[348,"M304-249Q304-246 303-240Q318-252 347-280Q377-308 397-326Q418-344 442-364Q493-405 522-405Q528-405 528-400Q528-390 520-383Q511-375 500-373Q490-370 472-361Q454-351 431-334Q408-316 390-301Q371-286 342-262Q314-238 300-228Q297-213 271-132Q246-52 246-30Q246-2 272-2Q288-2 302-8Q316-14 325-20Q333-26 334-26Q336-26 336-24Q336-12 307 0Q278 12 262 12Q227 12 227-24Q227-58 246-116Q252-136 264-168Q275-201 278-209Q238-178 224-178Q209-178 209-190Q209-207 240-236Q272-264 293-264Q304-264 304-249ZM40-16Q62-32 104-86Q145-140 181-206Q217-271 217-304Q216-328 200-340Q186-350 127-350Q68-350 33-338Q-2-326-2-308Q-2-296 15-288Q32-281 50-278Q57-276 72-275Q88-274 100-272Q112-270 125-266Q153-258 153-234L151-231Q142-242 135-245Q128-248 125-249Q122-250 114-251Q107-252 104-253Q93-254 75-256Q-17-268-17-302Q-17-320 1-332Q18-344 46-350Q94-360 140-360Q195-360 216-346Q224-341 231-330Q237-318 237-303Q237-274 189-193Q141-112 86-44Q32 24 14 24Q6 24 6 16Q6 12 8 8Q10 4 13-4Q16-11 18-13Q19-16 21-19Q24-22 26-23Q29-24 33-24Q37-24 38-20Q39-16 40-16ZM228-191Q244-191 281-221Q284-232 284-238Q284-248 276-248Q264-248 244-227Q223-206 223-196Q223-191 228-191Z"],"L":[404,"M0 26Q0 2 44-38Q89-78 136-86Q146-98 167-126Q188-155 202-172Q244-228 270-256Q168-230 62-230Q40-230 40-236Q40-240 46-244Q52-248 57-248Q84-244 108-244Q189-244 284-272Q374-371 436-371Q462-371 462-359Q462-342 416-314Q370-286 298-264Q272-234 223-168Q174-102 162-87Q208-85 242-56Q256-44 269-33Q301-6 337-6Q354-6 374-16Q394-27 397-27Q400-27 400-24Q400-16 374-5Q349 6 324 6Q299 6 279-2Q259-10 246-22Q232-34 220-46Q190-76 156-78Q112-22 78 9Q44 40 17 40Q0 40 0 26ZM20 26Q38 26 64 0Q91-26 129-76Q90-68 51-33Q12 2 12 20Q12 26 20 26ZM428-362Q383-362 312-282Q368-300 406-322Q444-344 444-355Q444-362 428-362Z"],"M":[397,"M27 8Q17 8 17-2Q17-29 78-104Q138-180 204-234Q228-285 228-313Q228-346 195-346Q164-346 121-315Q78-284 48-245Q19-206 19-184Q19-168 38-168Q64-168 95-195Q126-222 142-248Q148-256 151-256Q154-256 154-253Q154-250 152-247Q136-222 98-188Q62-156 31-156Q0-156 0-178Q0-198 22-228Q42-260 73-288Q103-317 141-338Q178-358 208-358Q246-358 246-320Q246-296 228-253Q278-290 308-290Q326-290 326-270Q326-252 292-197Q259-142 226-98L192-54Q192-52 192-52Q212-66 259-110Q307-154 347-186Q388-218 407-218Q418-218 418-206Q418-194 388-154Q358-114 328-72Q298-30 298-14Q298 2 312 2Q328 2 352-14Q378-30 388-40Q398-49 400-49Q402-49 402-47Q402-41 386-26Q369-12 344 1Q318 14 300 14Q276 14 276-6Q276-26 293-54Q310-82 330-107Q387-175 394-197Q394-202 388-202Q376-202 314-148Q252-94 224-66Q194-38 184-28Q174-18 169-12Q164-6 158-2Q148 8 144 8Q144 8 143 8Q138 6 138 0Q138-12 170-52Q227-122 267-185Q306-248 306-269Q306-277 296-277Q272-277 220-233Q182-155 116-74Q50 8 27 8ZM38-5Q51-5 104-73Q156-142 192-209Q135-156 84-93Q32-29 32-10Q32-5 38-5Z"],"N":[296,"M135-190Q132-190 130-192Q128-196 128-196Q122-190 112-182Q102-174 78-160Q52-146 33-146Q0-146 0-170Q0-198 35-240Q70-284 121-317Q172-351 212-351Q236-351 248-337Q260-323 260-301Q260-278 241-237Q319-295 350-295Q356-295 360-292Q364-288 364-282Q364-272 323-218Q282-163 241-104Q200-44 200-22Q200-8 216-8Q239-8 282-50Q288-57 293-57Q296-57 296-53Q296-48 280-34Q264-20 240-6Q216 7 199 7Q176 7 176-13Q176-32 200-74Q225-115 255-154Q334-256 334-274Q334-276 331-276Q302-276 234-222Q196-147 129-66Q63 16 40 16Q28 16 28 6Q28-27 84-91Q140-156 212-214Q240-270 240-300Q240-338 200-338Q168-338 125-308Q81-278 50-240Q19-201 19-178Q19-160 44-160Q61-160 92-180Q124-200 128-208Q150-246 153-250Q164-267 170-267Q172-267 173-264Q174-260 172-257Q171-254 168-249Q165-244 162-240Q160-236 156-230Q152-224 148-220Q145-216 143-212Q140-206 140-198Q140-190 135-190ZM46 4Q60 4 114-63Q168-130 204-197Q140-143 92-85Q44-27 44 0Q44 4 46 4Z"],"O":[264,"M298-324Q324-312 324-276Q324-227 282-158Q241-90 183-43Q204-44 227-53Q250-62 264-70Q278-79 279-79Q281-79 281-75Q281-65 243-50Q205-34 176-34L172-34Q115 8 66 8Q32 8 16-11Q0-29 0-66Q0-102 25-156Q49-211 86-259Q124-308 173-341Q222-375 268-375Q286-375 295-367Q304-359 304-346Q304-334 298-324ZM223-249L224-246Q224-240 220-240Q214-240 214-253Q214-267 223-278Q233-290 252-302Q270-314 276-319Q268-321 263-321Q220-321 180-289Q141-256 118-211Q96-166 96-128Q96-48 170-43Q224-86 263-156Q302-227 302-275Q302-300 290-312Q280-302 263-290Q245-278 234-268Q223-258 223-249ZM81-5Q118-5 160-35Q115-38 93-62Q71-86 71-120Q71-154 88-191Q104-228 131-258Q158-289 195-310Q232-330 270-330Q277-330 284-328Q290-338 290-348Q290-358 282-362Q274-366 264-366Q224-366 179-334Q134-302 102-256Q68-210 47-158Q26-106 26-72Q26-5 81-5Z"],"P":[195,"M0 26Q0-1 69-88Q138-176 221-250Q232-278 232-294Q232-361 118-361Q82-361 56-348Q39-340 39-328Q39-316 57-303Q74-290 96-280Q118-270 135-254Q153-238 153-220Q153-210 151-205Q149-200 148-200Q145-200 144-207Q144-235 102-258Q84-267 66-276Q24-298 24-324Q24-336 35-346Q46-355 63-360Q96-369 118-369Q142-369 162-366Q182-362 205-354Q227-346 241-329Q256-312 256-290Q256-286 254-278Q359-364 420-364Q444-364 444-343Q444-319 416-280Q388-241 348-210Q308-180 278-180Q244-180 241-215Q241-223 246-223Q250-223 253-216Q256-208 265-199Q274-190 284-190Q308-190 340-222Q372-252 393-288Q415-323 415-338Q415-350 404-350Q353-350 249-258Q232-211 185-140Q138-70 86-16Q36 36 12 36Q0 36 0 26ZM22 22Q46 22 110-62Q173-146 210-222Q136-152 78-78Q20-4 20 20Q20 22 22 22Z"],"Q":[438,"M356-368Q419-368 419-327Q419-286 362-215Q304-144 222-74Q240-67 267-50Q293-34 317-22Q341-10 366-10Q392-10 428-29Q432-32 435-32Q438-32 438-29Q438-27 432-22Q420-14 394-6Q368 4 345 4Q322 4 296-7Q272-18 245-36Q218-54 205-60Q145-10 94 20Q44 51 18 51Q0 51 0 38Q0 22 27-7Q54-35 98-58Q142-82 181-82Q194-82 210-78Q285-142 337-207Q390-272 390-312Q390-354 334-354Q296-354 252-336Q208-318 175-292Q141-266 118-239Q96-211 96-192Q96-170 129-170Q163-170 201-196Q240-222 260-252Q282-286 294-286Q300-286 300-279Q300-265 270-236Q240-208 196-184Q153-160 122-160Q79-160 79-188Q79-210 104-241Q128-272 166-300Q204-328 256-348Q308-368 356-368ZM19 26Q19 35 35 35Q51 35 96 7Q140-20 193-64Q179-69 166-69Q140-69 104-50Q68-32 43-9Q19 14 19 26Z"],"R":[394,"M239-214Q239-218 231-218Q206-168 159-107Q112-46 70-5Q28 36 14 36Q0 36 0 24Q0-4 69-89Q138-174 224-247Q233-272 233-291Q233-310 222-324Q212-338 194-344Q162-356 126-356Q44-356 43-328Q43-318 56-310Q68-302 86-296Q104-290 123-283Q141-276 154-262Q166-248 166-233Q166-218 162-218Q157-218 157-224Q157-242 136-256Q115-269 90-276Q65-284 44-296Q23-308 23-321Q23-335 34-344Q44-352 60-357Q92-365 118-365Q144-365 165-362Q186-358 207-350Q228-342 240-326Q252-310 252-288Q252-280 250-268Q369-362 440-362Q467-362 467-342Q467-319 435-279Q404-240 361-208Q318-178 291-178Q274-178 261-184Q260-185 259-185Q258-185 258-170Q258-154 258-139Q259-124 262-98Q266-72 272-54Q279-36 292-22Q305-8 322-8Q338-8 374-24Q379-26 383-26Q386-26 386-24Q386-20 379-16Q336 6 312 6Q288 6 272-11Q256-28 250-58Q244-87 242-114Q240-142 240-172Q240-204 239-214ZM244-250Q240-238 236-228L252-228Q254-228 254-223Q255-218 256-212Q256-206 259-201Q262-197 271-192Q280-187 291-187Q314-187 350-218Q386-250 413-287Q440-324 440-341Q440-350 430-350Q368-350 244-250ZM22 20Q33 20 70-18Q108-56 152-116Q195-176 216-226Q138-158 78-86Q19-13 19 17Q19 20 22 20Z"],"S":[396,"M162-50Q150-66 132-94Q0-107 0-149Q0-158 10-164Q20-170 40-170Q90-170 139-107Q189-102 252-102L258-102Q322-140 377-180Q400-220 416-247Q432-274 456-303Q502-362 554-362Q568-362 568-350Q568-321 520-274Q472-227 392-173Q368-127 356-106Q426-112 457-123L458-123Q460-123 460-120Q460-118 457-112Q420-101 349-94Q322-48 297-22Q272 4 246 4Q205 4 168-42Q97-6 42 13Q34 16 25 16Q15 16 15 8Q15 4 19 1Q23-2 30-2Q70-2 162-50ZM258-90Q220-68 183-49Q216-8 244-8Q264-8 285-30Q305-52 330-93Q299-90 258-90ZM540-350Q506-350 470-304Q442-265 407-201Q470-248 508-286Q546-324 546-345Q546-350 540-350ZM24-151Q24-122 120-110Q82-162 42-162Q24-162 24-151ZM177-56Q208-73 236-90L234-90Q191-90 150-92Q170-66 177-56ZM364-154Q336-136 280-102Q318-103 336-104Q346-121 364-154Z"],"T":[198,"M134-297L23-302Q22-302 18-300Q15-296 12-296Q10-296 9-297Q-20-308-20-322Q-20-330-12-330Q-7-330 53-322Q112-314 182-314Q250-314 314-322Q382-380 448-380Q476-380 476-368Q476-334 322-311Q270-260 198-144Q171-102 144-62Q86 24 49 24Q36 24 36 13Q36 1 46-14Q55-30 60-30Q61-30 61-30Q68-30 68-22L66-12Q66-10 68-10Q94-10 158-118Q183-162 222-217Q262-272 299-308Q212-297 134-297ZM436-371Q388-371 336-325Q374-330 400-338Q427-346 438-354Q449-360 449-366Q449-371 436-371Z"],"U":[324,"M144-220L137-222Q136-222 126-214Q116-206 103-196Q90-187 72-179Q53-170 37-170Q0-170 0-197Q0-217 22-247Q44-278 76-305Q108-332 150-352Q192-372 229-372Q278-372 278-338Q278-312 249-265Q220-217 184-174Q90-58 90-32Q90-18 108-18Q146-18 219-76Q237-121 275-175Q314-228 352-266Q391-302 410-302Q420-302 420-294Q420-270 364-205Q309-140 242-83Q229-52 229-34Q229-3 264-3Q276-3 294-12Q312-22 316-26Q320-30 322-30Q324-30 324-28Q324-18 297-5Q271 8 244 8Q207 8 207-28Q207-42 213-60Q135 0 92 0Q80 0 72-8Q64-16 64-29Q64-42 84-72Q104-102 132-138Q160-173 188-210Q256-298 256-334Q256-360 217-360Q187-360 151-342Q116-324 88-300Q60-275 41-248Q22-222 22-204Q22-184 49-184Q70-184 92-197Q114-211 129-229Q144-247 153-261Q162-276 164-280Q165-286 174-286Q176-286 178-284Q180-282 180-279Q180-276 166-253Q152-230 150-225Q148-220 144-220ZM396-286Q382-286 332-225Q282-162 252-104Q308-156 353-210Q398-264 398-283Q398-286 396-286Z"],"V":[192,"M38 7Q38-40 164-154Q218-256 218-300Q218-325 201-337Q184-349 166-351Q139-354 119-354Q98-354 84-353Q68-352 48-348Q28-344 15-335Q2-326 2-312Q2-298 18-291Q34-284 57-281Q80-278 102-274Q124-270 140-259Q156-248 156-228Q156-224 153-224L150-226Q138-250 80-259Q58-262 36-266Q-16-276-16-308Q-16-324-3-335Q9-346 30-352Q70-362 122-362Q186-362 216-348Q228-342 236-330Q244-318 244-302Q244-266 208-192Q282-254 350-302Q420-349 436-349Q440-349 442-345Q445-341 445-336Q445-332 438-328Q416-314 408-305Q399-296 396-296Q392-296 391-299Q390-302 388-302Q374-302 316-262Q258-222 197-170Q159-99 114-40Q70 18 50 18Q46 18 42 15Q38 12 38 7ZM56 2Q64 2 92-37Q120-76 150-130Q54-39 54 1Q54 2 56 2Z"],"W":[344,"M227 4Q221 4 221-2Q221-18 274-126Q326-234 326-252Q326-258 319-258Q298-258 224-193Q190-116 130-41Q70 34 40 34Q29 34 29 22Q38-15 84-70Q132-125 194-180Q220-239 220-272Q220-360 98-360Q65-360 40-354Q-6-344-10-320Q-10-292 45-280Q68-275 91-270Q114-264 130-252Q146-241 146-223Q146-219 143-212Q140-206 136-206Q132-206 132-210Q132-214 134-217Q136-220 136-222Q136-236 77-251Q52-257 27-265Q2-272-15-286Q-32-300-32-316Q-32-333-16-344Q0-354 25-360Q72-369 109-369Q171-369 208-344Q245-319 245-270Q245-248 230-210Q311-274 334-274Q340-274 345-269Q350-264 350-257Q350-250 340-224Q330-198 297-126Q263-54 263-52Q263-52 264-50Q268-50 274-60Q322-127 420-216Q516-306 588-336Q602-342 610-342Q617-342 617-337Q617-332 610-328Q604-324 588-314Q572-303 568-298Q562-294 560-294Q558-294 558-297Q558-300 556-300Q554-300 550-298Q490-270 396-180Q298-84 257-25Q242-4 236 0Q230 4 227 4ZM53 16Q72 16 112-38Q152-92 184-156Q128-102 89-54Q50-6 50 13Q50 16 53 16Z"],"X":[358,"M230-370Q283-370 283-312Q283-277 254-186Q345-258 423-314Q502-370 514-370Q516-370 520-367Q524-364 524-360Q524-357 503-337Q483-318 478-318Q477-318 476-319Q474-321 473-321Q460-321 394-274Q328-226 246-160Q218-72 218-40Q218 0 254 0Q274 0 294-10Q314-22 340-48L346-53Q348-53 348-47Q348-42 334-27Q320-13 295-1Q271 12 250 12Q194 12 194-44Q194-76 212-132Q102-41 62 4Q55 12 52 12Q50 13 46 13Q43 13 43 10Q43-13 221-158Q235-195 248-237Q260-278 262-292Q264-305 264-316Q264-360 224-360Q188-360 151-340Q113-321 86-294Q59-267 42-238Q24-210 24-190Q24-168 48-168Q84-168 124-204Q165-240 186-274Q188-276 191-276Q198-276 198-270Q198-269 186-253Q160-218 159-209Q158-206 156-206Q152-206 150-211Q150-212 150-212Q143-206 126-194Q110-182 97-174Q62-154 38-154Q0-154 0-183Q0-205 22-237Q43-269 75-298Q108-328 150-349Q192-370 230-370Z"],"Y":[354,"M358-76Q362-76 362-70Q362-54 274 3Q186 60 128 88L116 104Q151 118 151 148Q151 178 121 218Q91 257 56 283Q21 310 1 310Q-18 310-18 291Q-18 262 86 110Q84 109 81 109Q50 114 50 114Q41 114 41 108Q41 103 54 102Q72 98 103 84Q134 40 184-28Q122 14 96 14Q86 14 80 8Q75 2 75-14Q75-31 95-62Q115-92 144-126Q172-159 201-193Q230-228 250-261Q270-295 270-318Q270-348 228-348Q194-348 146-324Q99-300 63-261Q27-223 27-188Q27-165 54-165Q74-165 96-176Q118-188 135-203Q170-235 178-252Q183-260 188-260Q194-260 194-256Q194-246 170-221Q146-196 109-174Q72-152 48-152Q24-152 16-163Q8-174 8-190Q8-218 44-258Q80-298 134-328Q188-358 234-358Q290-358 290-308Q290-284 271-250Q252-217 224-184Q196-152 168-120Q102-44 102-10Q102 0 116 0Q138 0 198-46Q276-148 339-217Q401-285 421-285Q435-285 435-274Q435-252 377-191Q319-130 246-72Q190 1 144 65Q202 36 262-4Q321-42 350-72Q354-76 358-76ZM108 116Q4 265 4 286Q4 295 10 295Q24 295 53 271Q82 246 107 211Q132 176 132 150Q132 126 108 116ZM412-270Q398-270 274-110Q331-160 374-207Q416-254 416-266Q416-270 412-270Z"],"Z":[490,"M361-210L362-219Q362-234 346-242Q329-250 304-253Q279-255 250-258Q222-262 196-265Q172-269 155-281Q138-292 138-312Q138-343 179-360Q220-376 277-376Q334-376 384-364Q434-353 470-329Q504-304 504-274Q504-244 462-203Q388-130 232-46Q240-42 270-30Q334-6 352-6Q379-6 394-7Q408-8 429-17Q450-25 470-42Q473-44 477-44Q482-44 482-40Q482-37 474-30Q468-24 454-16Q440-9 422-2Q380 13 333 13Q306 13 260-8Q215-30 206-32Q140 1 88 22Q34 44 18 44Q0 44 0 36Q0 26 18 10Q35-6 60-21Q86-36 119-48Q152-59 173-59Q194-59 214-52Q280-92 337-132Q393-172 434-215Q476-258 476-284Q476-310 446-330Q417-348 375-358Q332-367 283-367Q233-367 196-353Q160-338 160-312Q160-300 176-292Q192-284 216-282Q240-279 269-276Q298-272 322-268Q346-264 362-254Q378-244 378-230Q378-204 365-204Q361-204 361-210ZM156-41Q124-41 92-27Q61-13 44 3Q27 19 27 28Q27 32 32 32Q46 32 90 13Q132-6 188-38Q170-41 156-41Z"]};

</script>
<script>


window.Presse = window.Presse || {};
(function (P) {
	'use strict';

	var ORIGINES = {
		fr: {
			nom: 'française', poids: 30, secondPrenom: 0.5, lieuxFrance: 0,
			noms: ['Martin', 'Bernard', 'Dubois', 'Durand', 'Lefebvre', 'Moreau', 'Laurent', 'Simon', 'Michel', 'Garnier',
				'Faure', 'Rousseau', 'Blanc', 'Guérin', 'Muller', 'Henry', 'Roussel', 'Perrin', 'Morin', 'Mathieu',
				'Clément', 'Gauthier', 'Dumont', 'Fontaine', 'Chevalier', 'Robin', 'Masson', 'Marchal', 'Lambert', 'Bonnet',
				'Girard', 'Mercier', 'Dupuis', 'Lemaire', 'Brunet', 'Carpentier', 'Leclerc', 'Vidal', 'Caron', 'Picard',
				'Renard', 'Aubert', 'Barbier', 'Hubert', 'Colin', 'Arnaud', 'Lacroix', 'Joly', 'Gaillard', 'Royer',
				'Charpentier', 'Le Gall', 'Tessier', 'Besnard', 'Pruvost', 'Vasseur', 'Leroux', 'Bouvier', 'Maillard', 'Poirier'],
			M: ['Julien', 'Antoine', 'Thomas', 'Nicolas', 'Maxime', 'Alexandre', 'Romain', 'Guillaume', 'Mathieu', 'Sébastien',
				'Olivier', 'Vincent', 'Jérôme', 'Benoît', 'Damien', 'Florian', 'Kévin', 'Anthony', 'Cédric', 'Yannick',
				'Loïc', 'Hugo', 'Lucas', 'Théo', 'Quentin', 'Adrien', 'Rémi', 'Franck', 'Pascal', 'Thierry',
				'Stéphane', 'Arnaud', 'Baptiste', 'Grégory', 'Fabien', 'Mickaël', 'Jonathan', 'Valentin'],
			M2: ['Pierre', 'Jean', 'Louis', 'Paul', 'Michel', 'André', 'Philippe', 'Henri', 'Emmanuel', 'François', 'Joseph', 'Marc'],
			F: ['Claire', 'Julie', 'Camille', 'Émilie', 'Céline', 'Aurélie', 'Sandrine', 'Nathalie', 'Stéphanie', 'Laura',
				'Manon', 'Pauline', 'Marion', 'Sarah', 'Élodie', 'Audrey', 'Mélanie', 'Chloé', 'Léa', 'Anaïs',
				'Justine', 'Charlotte', 'Valérie', 'Isabelle', 'Sophie', 'Virginie', 'Delphine', 'Caroline', 'Margaux', 'Lucie',
				'Morgane', 'Laetitia', 'Coralie', 'Amandine'],
			F2: ['Marie', 'Anne', 'Louise', 'Jeanne', 'Catherine', 'Hélène', 'Françoise', 'Élise', 'Madeleine', 'Cécile'],
			lieux: ['Lyon', 'Marseille', 'Lille', 'Nantes', 'Toulouse', 'Bordeaux', 'Rennes', 'Strasbourg', 'Montpellier', 'Nice',
				'Grenoble', 'Dijon', 'Reims', 'Le Havre', 'Saint-Étienne', 'Clermont-Ferrand', 'Tours', 'Metz', 'Amiens', 'Brest',
				'Limoges', 'Perpignan', 'Besançon', 'Orléans', 'Rouen', 'Caen', 'Nancy', 'Avignon', 'Pau', 'La Rochelle',
				'Rockford', 'Rockford', 'Rockford', 'Kaven', 'Kaven']
		},
		it: {
			nom: 'italienne', poids: 16, secondPrenom: 0.45, lieuxFrance: 0.15,
			noms: ['Moretti', 'Ferrante', 'Rinaldi', 'Russo', 'Esposito', 'Romano', 'Colombo', 'Ricci', 'Marino', 'Greco',
				'Bruno', 'Gallo', 'Conti', 'De Luca', 'Mancini', 'Costa', 'Giordano', 'Rizzo', 'Lombardi', 'Barbieri',
				'Fontana', 'Santoro', 'Mariani', 'Caruso', 'Ferrara', 'Galli', 'Martini', 'Leone', 'Longo', 'Gentile',
				'Vitale', 'Serra', 'Coppola', 'De Angelis', 'Parisi', 'Bianchi', 'Villa', 'Cattaneo', 'Sartori', 'Orlando'],
			M: ['Luca', 'Andrea', 'Marco', 'Matteo', 'Alessandro', 'Lorenzo', 'Davide', 'Simone', 'Federico', 'Riccardo',
				'Giuseppe', 'Francesco', 'Antonio', 'Stefano', 'Paolo', 'Giovanni', 'Fabio', 'Massimo', 'Emanuele', 'Salvatore',
				'Vincenzo', 'Daniele', 'Enrico', 'Pietro', 'Tommaso', 'Carlo'],
			F: ['Giulia', 'Sofia', 'Francesca', 'Chiara', 'Martina', 'Sara', 'Valentina', 'Alessia', 'Elena', 'Federica',
				'Silvia', 'Paola', 'Elisa', 'Roberta', 'Serena', 'Ilaria', 'Beatrice', 'Alice', 'Giorgia', 'Nina',
				'Marta', 'Claudia', 'Rosa', 'Angela'],
			lieux: ['Naples', 'Palerme', 'Turin', 'Milan', 'Rome', 'Gênes', 'Bologne', 'Florence', 'Bari', 'Catane',
				'Vérone', 'Messine', 'Salerne', 'Padoue', 'Tarente', 'Cagliari', 'Trieste', 'Brescia', 'Pescara', 'Syracuse']
		},
		pt: {
			nom: 'portugaise', poids: 13, secondPrenom: 0.55, lieuxFrance: 0.2,
			noms: ['Silva', 'Santos', 'Ferreira', 'Pereira', 'Oliveira', 'Costa', 'Rodrigues', 'Martins', 'Sousa', 'Fernandes',
				'Gonçalves', 'Gomes', 'Lopes', 'Marques', 'Alves', 'Almeida', 'Ribeiro', 'Pinto', 'Carvalho', 'Teixeira',
				'Moreira', 'Correia', 'Mendes', 'Nunes', 'Soares', 'Vieira', 'Monteiro', 'Cardoso', 'Rocha', 'Neves',
				'Coelho', 'Cunha', 'Pires', 'Ramos', 'Reis', 'Simões', 'Antunes', 'Matos', 'Fonseca', 'Machado',
				'Araújo', 'Barbosa', 'Tavares', 'Dias', 'Azevedo'],
			M: ['João', 'Pedro', 'Tiago', 'Rui', 'Nuno', 'Ricardo', 'Miguel', 'Paulo', 'Bruno', 'Hugo',
				'Luís', 'Carlos', 'José', 'Fernando', 'Sérgio', 'Diogo', 'Rafael', 'Gonçalo', 'Filipe', 'André',
				'Vítor', 'Manuel', 'Jorge', 'Daniel', 'Fábio'],
			F: ['Ana', 'Maria', 'Joana', 'Sofia', 'Inês', 'Catarina', 'Beatriz', 'Mariana', 'Rita', 'Sara',
				'Carla', 'Sandra', 'Patrícia', 'Cláudia', 'Filipa', 'Marta', 'Raquel', 'Teresa', 'Diana', 'Vanessa',
				'Cristina', 'Liliana', 'Susana', 'Leonor'],
			lieux: ['Lisbonne', 'Porto', 'Braga', 'Coimbra', 'Faro', 'Setúbal', 'Aveiro', 'Viseu', 'Guimarães', 'Funchal',
				'Évora', 'Leiria', 'Viana do Castelo', 'Bragance', 'Chaves']
		},
		es: {
			nom: 'espagnole', poids: 13, secondPrenom: 0.4, lieuxFrance: 0.15,
			noms: ['García', 'Martínez', 'López', 'Sánchez', 'González', 'Rodríguez', 'Fernández', 'Pérez', 'Gómez', 'Jiménez',
				'Ruiz', 'Hernández', 'Díaz', 'Moreno', 'Muñoz', 'Álvarez', 'Romero', 'Alonso', 'Gutiérrez', 'Navarro',
				'Torres', 'Domínguez', 'Vázquez', 'Ramos', 'Gil', 'Ramírez', 'Serrano', 'Blanco', 'Molina', 'Morales',
				'Suárez', 'Ortega', 'Delgado', 'Castro', 'Ortiz', 'Rubio', 'Marín', 'Sanz', 'Iglesias', 'Medina',
				'Garrido', 'Cortés', 'Castillo', 'Lozano', 'Guerrero', 'Cano', 'Prieto', 'Méndez'],
			M: ['Javier', 'Alejandro', 'Pablo', 'Sergio', 'Daniel', 'Carlos', 'Adrián', 'Álvaro', 'Diego', 'Manuel',
				'Antonio', 'Francisco', 'Jorge', 'Raúl', 'Rubén', 'Iván', 'Óscar', 'Alberto', 'Fernando', 'Miguel',
				'Víctor', 'Enrique', 'Jaime', 'Ignacio', 'Rafael'],
			F: ['Lucía', 'María', 'Carmen', 'Laura', 'Paula', 'Marta', 'Andrea', 'Elena', 'Cristina', 'Sara',
				'Raquel', 'Beatriz', 'Nuria', 'Alba', 'Irene', 'Rocío', 'Pilar', 'Silvia', 'Patricia', 'Natalia',
				'Claudia', 'Inés', 'Julia', 'Lorena', 'Marina'],
			lieux: ['Madrid', 'Barcelone', 'Valence', 'Séville', 'Saragosse', 'Malaga', 'Murcie', 'Bilbao', 'Alicante', 'Cordoue',
				'Valladolid', 'Grenade', 'Oviedo', 'Saint-Sébastien', 'Santander', 'Cadix', 'Salamanque', 'Almería', 'Tarragone', 'Pampelune']
		},
		ma: {
			nom: 'maghrébine', poids: 14, secondPrenom: 0.2, lieuxFrance: 0.35,
			noms: ['Benali', 'Haddad', 'Mansouri', 'Belkacem', 'Bouzid', 'Amrani', 'Cherif', 'Benamar', 'Brahimi', 'Saïdi',
				'Meziane', 'Ziani', 'Hamidi', 'Bensaïd', 'Khelifi', 'Rahmani', 'Toumi', 'Ouali', 'Bouaziz', 'Laaroussi',
				'El Idrissi', 'Benjelloun', 'Alaoui', 'Tazi', 'Bennani', 'Chraïbi', 'Berrada', 'El Amrani', 'Ben Salah', 'Trabelsi',
				'Jaziri', 'Gharbi', 'Mejri', 'Ayari', 'Hammami', 'Sassi', 'Bouchareb', 'Djebbar', 'Kaci', 'Aït Ahmed',
				'Boudiaf', 'Larbi', 'Messaoudi', 'Slimani', 'Taleb'],
			M: ['Karim', 'Mehdi', 'Yacine', 'Sofiane', 'Nabil', 'Samir', 'Rachid', 'Mourad', 'Bilal', 'Amine',
				'Walid', 'Hicham', 'Khalid', 'Youssef', 'Omar', 'Ilyes', 'Farid', 'Reda', 'Anis', 'Nassim',
				'Riad', 'Tarik', 'Hamza', 'Zakaria', 'Adel', 'Malik'],
			F: ['Nadia', 'Samira', 'Leïla', 'Yasmina', 'Sonia', 'Amina', 'Fatima', 'Karima', 'Nora', 'Myriam',
				'Inès', 'Lina', 'Salma', 'Rania', 'Imane', 'Houda', 'Farah', 'Meriem', 'Kenza', 'Djamila',
				'Soraya', 'Nawel', 'Assia', 'Hanane', 'Sabrina'],
			lieux: ['Alger', 'Oran', 'Constantine', 'Annaba', 'Tlemcen', 'Sétif', 'Béjaïa', 'Tizi Ouzou', 'Casablanca', 'Rabat',
				'Fès', 'Marrakech', 'Tanger', 'Oujda', 'Agadir', 'Meknès', 'Tunis', 'Sfax', 'Sousse', 'Bizerte', 'Gabès', 'Kairouan']
		},
		est: {
			nom: "d'Europe de l'Est", poids: 14, secondPrenom: 0.15, lieuxFrance: 0.1,
			
			pays: [
				{
					noms: [['Kowalski', 'Kowalska'], 'Nowak', ['Wisniewski', 'Wisniewska'], 'Wojcik', ['Kaminski', 'Kaminska'],
						['Lewandowski', 'Lewandowska'], ['Zielinski', 'Zielinska'], ['Szymanski', 'Szymanska'], 'Wozniak',
						['Dabrowski', 'Dabrowska'], ['Kozlowski', 'Kozlowska'], 'Mazur', ['Jankowski', 'Jankowska'], 'Krawczyk', 'Kaczmarek'],
					M: ['Piotr', 'Krzysztof', 'Tomasz', 'Pawel', 'Michal', 'Marcin', 'Lukasz', 'Jakub', 'Adam', 'Marek', 'Kamil', 'Bartosz', 'Grzegorz'],
					F: ['Anna', 'Katarzyna', 'Agnieszka', 'Magdalena', 'Joanna', 'Monika', 'Ewa', 'Aleksandra', 'Natalia', 'Karolina', 'Zofia', 'Marta'],
					lieux: ['Varsovie', 'Cracovie', 'Lodz', 'Wroclaw', 'Poznan', 'Gdansk', 'Szczecin', 'Lublin', 'Katowice', 'Bialystok']
				},
				{
					noms: ['Popescu', 'Ionescu', 'Popa', 'Dumitru', 'Stan', 'Stoica', 'Gheorghe', 'Matei', 'Ciobanu', 'Rusu',
						'Constantin', 'Munteanu', 'Lungu', 'Dinu', 'Florea'],
					M: ['Andrei', 'Alexandru', 'Mihai', 'Ionut', 'Florin', 'Bogdan', 'Cristian', 'Adrian', 'Vlad', 'Razvan', 'Gabriel', 'Marius'],
					F: ['Elena', 'Ioana', 'Andreea', 'Maria', 'Alina', 'Mihaela', 'Cristina', 'Roxana', 'Bianca', 'Diana', 'Irina', 'Oana'],
					lieux: ['Bucarest', 'Cluj-Napoca', 'Timisoara', 'Iasi', 'Constanta', 'Brasov', 'Craiova', 'Galati', 'Oradea', 'Sibiu']
				},
				{
					noms: [['Ivanov', 'Ivanova'], ['Petrov', 'Petrova'], ['Smirnov', 'Smirnova'], ['Volkov', 'Volkova'], ['Sokolov', 'Sokolova'],
						['Kouznetsov', 'Kouznetsova'], ['Popov', 'Popova'], ['Morozov', 'Morozova'], ['Orlov', 'Orlova'], ['Lebedev', 'Lebedeva'],
						'Kovalenko', 'Chevtchenko', 'Bondarenko', 'Tkatchenko', 'Melnyk'],
					M: ['Dmitri', 'Sergueï', 'Alexeï', 'Ivan', 'Nikolaï', 'Pavel', 'Mikhaïl', 'Andreï', 'Vladimir', 'Oleg', 'Igor', 'Artem', 'Denis', 'Maxim', 'Anton'],
					F: ['Anastasia', 'Ekaterina', 'Olga', 'Natalia', 'Irina', 'Svetlana', 'Tatiana', 'Daria', 'Ksenia', 'Elena', 'Ioulia', 'Marina', 'Oksana'],
					lieux: ['Moscou', 'Saint-Pétersbourg', 'Kiev', 'Kharkiv', 'Odessa', 'Minsk', 'Novossibirsk', 'Kazan', 'Lviv', 'Dnipro']
				},
				{
					noms: ['Jovanovic', 'Petrovic', 'Nikolic', 'Markovic', 'Horvat', 'Kovacevic', 'Babic', 'Maric', 'Novak', 'Pavlovic', 'Ilic', 'Stojanovic'],
					M: ['Marko', 'Stefan', 'Nikola', 'Luka', 'Milan', 'Dragan', 'Goran', 'Ivan', 'Petar', 'Dusan', 'Zoran'],
					F: ['Ana', 'Milica', 'Jelena', 'Ivana', 'Marija', 'Tamara', 'Dragana', 'Katarina', 'Mila', 'Vesna'],
					lieux: ['Belgrade', 'Zagreb', 'Novi Sad', 'Split', 'Sarajevo', 'Nis', 'Rijeka', 'Kragujevac', 'Mostar', 'Zadar']
				}
			]
		}
	};

	
	var VILLES_FRANCE = ['Marseille', 'Lyon', 'Paris', 'Lille', 'Roubaix', 'Saint-Denis', 'Toulouse', 'Nice', 'Grenoble', 'Bordeaux', 'Rockford'];

	
	var INDICES = [
		['it', /itali/i], ['pt', /portug|br[ée]sil/i], ['es', /espagn|hispan|latin/i],
		['ma', /magh|arab|alg[ée]ri|maroc|tunis|kabyl|berb/i],
		['est', /russ|polon|roum|serb|croat|ukrain|slave|de l.est|bulgar|tch[eè]qu/i],
		['fr', /fran[çc]ais|bien de chez nous/i]
	];

	P.origineDeNote = function (note) {
		note = String(note || '');
		for (var i = 0; i < INDICES.length; i++) if (INDICES[i][1].test(note)) return INDICES[i][0];
		return null;
	};
	P.nomOrigine = function (cle) { return ORIGINES[cle] ? ORIGINES[cle].nom : ''; };

	function tirerOrigine(alea) {
		var cles = Object.keys(ORIGINES);
		var total = cles.reduce(function (s, k) { return s + ORIGINES[k].poids; }, 0);
		var x = alea() * total;
		for (var i = 0; i < cles.length; i++) {
			x -= ORIGINES[cles[i]].poids;
			if (x <= 0) return cles[i];
		}
		return 'fr';
	}

	
	function tirerTaille(alea, sexe) {
		var moyenne = sexe === 'F' ? 1.65 : 1.77;
		var ecart = sexe === 'F' ? 0.065 : 0.07;
		var g = (alea() + alea() + alea() - 1.5) * 2;
		var t = Math.min(1.95, Math.max(1.58, moyenne + g * ecart));
		return t.toFixed(2).replace('.', ',') + ' m';
	}

	function tirerNaissance(alea) {
		var debut = new Date(1970, 0, 1).getTime();
		var fin = new Date(2004, 11, 31).getTime();
		return P.ecrireDate(new Date(debut + alea() * (fin - debut)));
	}

	
	P.proposerIdentite = function (sexe, originePreferee, graine) {
		var alea = P.hasard(graine === undefined ? (Date.now() ^ (Math.random() * 1e9)) : graine);
		sexe = sexe === 'F' ? 'F' : 'M';
		var cle = originePreferee && ORIGINES[originePreferee] && alea() < 0.85 ? originePreferee : tirerOrigine(alea);
		var o = ORIGINES[cle];
		var source = o.pays ? alea.choix(o.pays) : o;

		var nom = alea.choix(source.noms);
		if (Array.isArray(nom)) nom = sexe === 'F' ? nom[1] : nom[0];

		var prenom = alea.choix(source[sexe]);
		var prenoms = prenom;
		if (alea() < o.secondPrenom) {
			var reserve = source[sexe + '2'] || source[sexe];
			var second = alea.choix(reserve);
			for (var essai = 0; essai < 5 && second === prenom; essai++) second = alea.choix(reserve);
			if (second !== prenom) prenoms += ', ' + second;
		}

		var lieu = alea() < o.lieuxFrance ? alea.choix(VILLES_FRANCE) : alea.choix(source.lieux);

		return {
			nom: nom, prenoms: prenoms, sexe: sexe,
			naissance: tirerNaissance(alea), lieu: lieu, taille: tirerTaille(alea, sexe),
			origine: cle
		};
	};
})(window.Presse);

</script>
<script>


window.Presse = window.Presse || {};
(function (P) {
	'use strict';

	var L = 620, H = 391;
	var ETOILE_EXT = 'M20 2l4.3 9.6L34 7.6l-4 9.9L39 20l-9 2.9 4 9.5-9.7-4.1L20 38l-4.3-9.7L6 32.4l4-9.5L1 20l9-2.5-4-9.9 9.7 4z';
	var ETOILE_INT = 'M20 9.5l2.6 5.9 6-2.5-2.5 6 5.9 2.6-5.9 2.5 2.5 6-6-2.5L20 33.4l-2.6-5.9-6 2.5 2.5-6L8 21.5l5.9-2.6-2.5-6 6 2.5z';
	var RUES = ['rue du Canal', 'rue des Tanneurs', 'avenue Foch', 'rue de la Gare', 'boulevard Carnot', 'rue Victor-Hugo',
		'impasse des Lilas', 'rue Pasteur', 'quai des Brumes', 'rue des Écoles', 'allée des Tilleuls', 'rue Jean-Jaurès',
		'rue du Marché', 'avenue de la République', 'rue des Forges', 'place du Théâtre'];

	var tramesEnCache = {};

	
	function trame(gamme) {
		if (tramesEnCache[gamme]) return tramesEnCache[gamme];
		var fin = gamme !== 'retouche';
		var n = fin ? 22 : 10;
		var s = '';
		for (var k = 0; k < n; k++) {
			var d = '';
			var y0 = 8 + k * (H / n);
			for (var x = -10; x <= 630; x += 5) {
				var y = y0 + 9 * Math.sin(x / 41 + k * 0.62) + 4 * Math.sin(x / 13.5 + k * 1.7);
				d += (x === -10 ? 'M' : 'L') + x + ' ' + y.toFixed(1);
			}
			s += '<path d="' + d + '" stroke="' + (k % 2 ? 'rgba(180,110,160,0.20)' : 'rgba(80,120,185,0.20)') +
				'" stroke-width="' + (fin ? 0.7 : 1.1) + '" fill="none"/>';
		}
		s += '<circle cx="520" cy="250" r="118" stroke="rgba(170,110,150,0.16)" stroke-width="0.8" fill="none"/>' +
			'<circle cx="520" cy="250" r="96" stroke="rgba(90,130,190,0.16)" stroke-width="0.8" fill="none"/>' +
			'<circle cx="520" cy="250" r="74" stroke="rgba(170,110,150,0.14)" stroke-width="0.8" fill="none"/>';
		tramesEnCache[gamme] = s;
		return s;
	}

	var SILHOUETTE = '<svg width="150" height="192" viewBox="0 0 150 192" aria-hidden="true">' +
		'<defs><linearGradient id="kpPv" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#E4EAF0"/><stop offset="1" stop-color="#C5D0DB"/></linearGradient>' +
		'<radialGradient id="kpPt" cx="0.45" cy="0.4" r="0.7"><stop offset="0" stop-color="#8F8A86"/><stop offset="1" stop-color="#57524F"/></radialGradient></defs>' +
		'<rect width="150" height="192" fill="url(#kpPv)"/>' +
		'<path d="M8 192c2-30 18-44 42-50l25 16 25-16c24 6 40 20 42 50z" fill="#2B2F36"/>' +
		'<path d="M58 142l17 22 17-22-4-12H62z" fill="#E8E6E2"/><path d="M71 150h8l3 42H68z" fill="#3A4150"/>' +
		'<path d="M60 112c0 14 6 26 15 30 9-4 15-16 15-30z" fill="#6E6863"/>' +
		'<ellipse cx="75" cy="84" rx="30" ry="37" fill="url(#kpPt)"/>' +
		'<path d="M45 76c0-26 14-38 31-38 18 0 30 12 30 34-6-9-14-14-30-14-15 0-24 7-31 18z" fill="#2A2522"/>' +
		'<ellipse cx="45" cy="88" rx="4" ry="8" fill="#6E6863"/><ellipse cx="105" cy="88" rx="4" ry="8" fill="#6E6863"/></svg>';
	var SILHOUETTE_VIDE = '<svg width="150" height="192" viewBox="0 0 150 192" aria-hidden="true">' +
		'<path d="M8 192c2-30 18-44 42-50l25 16 25-16c24 6 40 20 42 50z" fill="rgba(31,59,110,0.08)"/>' +
		'<ellipse cx="75" cy="84" rx="30" ry="37" fill="rgba(31,59,110,0.08)"/></svg>';
	var FANTOME = '<svg width="58" height="74" viewBox="0 0 150 192" aria-hidden="true">' +
		'<path d="M8 192c2-30 18-44 42-50l25 16 25-16c24 6 40 20 42 50z" fill="#1F3B6E"/>' +
		'<path d="M60 112c0 14 6 26 15 30 9-4 15-16 15-30z" fill="#1F3B6E"/><ellipse cx="75" cy="84" rx="30" ry="37" fill="#1F3B6E"/></svg>';

	function champ(etiquette, classeValeur, extra) {
		return '<div class="c-champ' + (extra ? ' ' + extra : '') + '"><div class="c-etiq">' + etiquette + '</div><div class="c-val ' + classeValeur + '"></div></div>';
	}

	var GABARIT =
		'<div class="c-fond"></div>' +
		'<svg class="c-trame" width="620" height="391" viewBox="0 0 620 391" aria-hidden="true"></svg>' +
		'<div class="c-recto">' +
			'<div class="c-entete">' +
				'<svg width="34" height="34" viewBox="0 0 40 40" aria-hidden="true"><path d="' + ETOILE_EXT + '" fill="#C9A13B"/><path d="' + ETOILE_INT + '" fill="#1F3B6E"/></svg>' +
				'<div class="c-titres"><div class="c-titre">RÉPUBLIQUE DE KAVEN</div>' +
				'<div class="c-soustitre">CARTE NATIONALE D\'IDENTITÉ <i>/ IDENTITY CARD</i></div></div>' +
				'<div class="c-pays">KAV</div>' +
			'</div>' +
			'<div class="c-photo"><div class="c-photo-vide"></div><img class="c-photo-img" alt=""><div class="c-photo-trame"></div></div>' +
			'<div class="c-champs">' +
				champ('NOM / <i>Surname</i>', 'c-nom') +
				champ('PRÉNOMS / <i>Given names</i>', 'c-prenoms') +
				'<div class="c-grille3">' + champ('SEXE', 'c-sexe') + champ('NATIONALITÉ', 'c-nat') + champ('DATE DE NAISS.', 'c-naissance c-mono') + '</div>' +
				champ('LIEU DE NAISSANCE', 'c-lieu') +
				'<div class="c-grille2">' + champ('N° DU DOCUMENT', 'c-numero c-mono') + champ('DATE D\'EXPIR.', 'c-expir c-mono') + '</div>' +
			'</div>' +
			'<div class="c-signature"><div class="c-etiq">SIGNATURE DU TITULAIRE</div>' +
				'<svg class="c-sig" width="190" height="63" viewBox="0 0 600 200" preserveAspectRatio="xMinYMid meet" aria-hidden="true"><path fill="#1B2A55"/></svg></div>' +
			'<div class="c-fantome"><img alt=""><div class="c-fantome-vide">' + FANTOME + '</div></div>' +
			'<div class="c-holo"><svg width="58" height="58" viewBox="0 0 40 40" aria-hidden="true"><path d="' + ETOILE_EXT + '" fill="none" stroke="rgba(255,255,255,0.9)" stroke-width="1.2"/></svg></div>' +
			'<div class="c-micro">' + new Array(9).join('RÉPUBLIQUE DE KAVEN · ') + 'RÉPUBLIQUE DE KAVEN</div>' +
		'</div>' +
		'<div class="c-verso">' +
			'<div class="c-verso-champs">' +
				champ('ADRESSE', 'c-adresse', 'c-large') +
				champ('TAILLE', 'c-taille') + champ('DÉLIVRÉE LE', 'c-delivree c-mono') +
				champ('AUTORITÉ', 'c-autorite', 'c-large') +
			'</div>' +
			'<div class="c-mrz"><div class="c-mrz1"></div><div class="c-mrz2"></div><div class="c-mrz3"></div></div>' +
		'</div>' +
		'<div class="c-grain"></div>' +
		'<div class="c-lustre"></div>';

	
	function cle(s) {
		var poids = [7, 3, 1], t = 0;
		for (var i = 0; i < s.length; i++) {
			var c = s.charAt(i), v = 0;
			if (c >= '0' && c <= '9') v = c.charCodeAt(0) - 48;
			else if (c >= 'A' && c <= 'Z') v = c.charCodeAt(0) - 55;
			t += v * poids[i % 3];
		}
		return String(t % 10);
	}
	function completer(s, l) { return (s + new Array(l + 1).join('<')).slice(0, l); }
	function mrzTexte(s) {
		return P.sansAccents(s).toUpperCase().replace(/[’'\-]/g, ' ').replace(/[^A-Z ,]/g, '').trim();
	}
	function dateMrz(texte) {
		var p = String(texte || '').split(' ');
		if (p.length !== 3 || p[2].length !== 4) return '<<<<<<';
		return p[2].slice(2) + p[1] + p[0];
	}

	P.mrz = function (d) {
		var numero = d.numero || '<<<<<<<<<';
		var ddn = dateMrz(d.naissance);
		var dexp = dateMrz(d.expiration);
		var l1 = completer('IDKAV' + numero + cle(numero), 30);
		var corps = ddn + cle(ddn) + (d.sexe || '<') + dexp + cle(dexp) + 'KAV';
		var l2 = completer(corps, 29) + cle(numero + cle(numero) + ddn + cle(ddn) + dexp + cle(dexp));
		var noms = mrzTexte(d.nom).replace(/ +/g, '<');
		var prenoms = mrzTexte(d.prenoms).replace(/ *, */g, '<').replace(/ +/g, '<');
		var l3 = completer(noms + '<<' + prenoms, 30);
		return [l1, l2, l3];
	};

	
	
	P.numeroCarte = function (id) {
		var alea = P.hasard(P.hacher([id.nom, id.prenoms, id.naissance, id.sexe].join('|').toUpperCase()));
		var jeu = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
		var s = 'KV';
		for (var i = 0; i < 7; i++) s += jeu.charAt(Math.floor(alea() * jeu.length));
		return s;
	};

	P.adresseCarte = function (id) {
		var alea = P.hasard(P.hacher('adresse|' + id.nom + '|' + id.prenoms));
		return alea.entier(2, 48) + ' ' + alea.choix(RUES) + ', Rockford';
	};

	
	
	function dates(d) {
		var deliv = P.lireDate(d.delivree);
		if (!deliv && d.fin > 1e9) deliv = new Date((d.fin - (d.duree || 0)) * 1000);
		if (!deliv && d.maintenant > 1e9) deliv = new Date(d.maintenant * 1000);
		if (!deliv) deliv = new Date();
		var exp = new Date(deliv.getFullYear() + 10, deliv.getMonth(), deliv.getDate() - 1);
		return { delivree: P.ecrireDate(deliv), expiration: P.ecrireDate(exp) };
	}

	P.carte = {
		L: L, H: H,
		
		creer: function () {
			var el = document.createElement('div');
			el.className = 'carte';
			el.innerHTML = GABARIT;
			var q = function (s) { return el.querySelector(s); };
			var refs = {
				trame: q('.c-trame'), nom: q('.c-nom'), prenoms: q('.c-prenoms'), sexe: q('.c-sexe'), nat: q('.c-nat'),
				naissance: q('.c-naissance'), lieu: q('.c-lieu'), numero: q('.c-numero'), expir: q('.c-expir'),
				sig: q('.c-sig path'), photoImg: q('.c-photo-img'), photoVide: q('.c-photo-vide'),
				fantomeImg: q('.c-fantome img'), adresse: q('.c-adresse'), taille: q('.c-taille'), delivree: q('.c-delivree'),
				autorite: q('.c-autorite'), mrz1: q('.c-mrz1'), mrz2: q('.c-mrz2'), mrz3: q('.c-mrz3')
			};
			var avant = {};
			function texte(cleRef, valeur) {
				if (avant[cleRef] === valeur) return;
				avant[cleRef] = valeur;
				refs[cleRef].textContent = valeur;
			}

			function maj(d) {
				d = d || {};
				var gamme = d.gamme === 'retouche' || d.gamme === 'surmesure' ? d.gamme : 'grandemaison';
				var vierge = !!d.vierge;
				if (avant.gamme !== gamme) {
					avant.gamme = gamme;
					el.classList.remove('g-retouche', 'g-surmesure', 'g-grandemaison');
					el.classList.add('g-' + gamme);
					refs.trame.innerHTML = trame(gamme);
				}
				el.classList.toggle('verso', d.face === 'verso');
				el.classList.toggle('vierge', vierge);

				var dt = dates(d);
				texte('nom', vierge ? '' : String(d.nom || '').toUpperCase());
				texte('prenoms', vierge ? '' : d.prenoms || '');
				texte('sexe', vierge ? '' : d.sexe || '');
				texte('nat', vierge ? '' : 'KAV');
				texte('naissance', vierge ? '' : d.naissance || '');
				texte('lieu', vierge ? '' : String(d.lieu || '').toUpperCase());
				texte('numero', vierge ? '' : d.numero || '');
				texte('expir', vierge ? '' : dt.expiration);
				texte('adresse', vierge ? '' : d.adresse || (d.nom ? P.adresseCarte(d) : ''));
				texte('taille', vierge ? '' : d.taille || '');
				texte('delivree', vierge ? '' : dt.delivree);
				texte('autorite', vierge ? '' : 'Préfecture de Kaven');

				var lignes = vierge ? ['', '', ''] : P.mrz({
					numero: d.numero, naissance: d.naissance, expiration: dt.expiration, sexe: d.sexe, nom: d.nom, prenoms: d.prenoms
				});
				texte('mrz1', lignes[0]);
				texte('mrz2', lignes[1]);
				texte('mrz3', lignes[2]);

				var sig = vierge ? '' : d.signature || '';
				if (avant.sig !== sig) {
					avant.sig = sig;
					if (sig) refs.sig.setAttribute('d', sig); else refs.sig.removeAttribute('d');
				}

				var photo = vierge ? '' : d.photo || '';
				if (avant.photo !== photo || avant.vierge !== vierge) {
					avant.photo = photo;
					avant.vierge = vierge;
					if (photo) {
						refs.photoImg.src = photo;
						refs.fantomeImg.src = photo;
					} else {
						refs.photoImg.removeAttribute('src');
						refs.fantomeImg.removeAttribute('src');
					}
					el.classList.toggle('avec-photo', !!photo);
					refs.photoVide.innerHTML = vierge ? SILHOUETTE_VIDE : SILHOUETTE;
				}
			}

			return { el: el, maj: maj, photoImg: refs.photoImg };
		}
	};
})(window.Presse);

</script>
<script>


window.Presse = window.Presse || {};
(function (P) {
	'use strict';

	var LARGEUR = 600, HAUTEUR = 200, LIMITE = 6000;

	 

	
	function echantillonner(pts, espacement) {
		if (pts.length < 3) return pts.slice();
		var sortie = [pts[0]];
		for (var i = 0; i < pts.length - 1; i++) {
			var p0 = pts[i - 1] || pts[i], p1 = pts[i], p2 = pts[i + 1], p3 = pts[i + 2] || pts[i + 1];
			var longueur = Math.hypot(p2.x - p1.x, p2.y - p1.y);
			var n = Math.max(1, Math.ceil(longueur / espacement));
			for (var k = 1; k <= n; k++) {
				var t = k / n, t2 = t * t, t3 = t2 * t;
				var f = function (a, b, c, d) {
					return 0.5 * (2 * b + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (-a + 3 * b - 3 * c + d) * t3);
				};
				sortie.push({ x: f(p0.x, p1.x, p2.x, p3.x), y: f(p0.y, p1.y, p2.y, p3.y), w: p1.w + (p2.w - p1.w) * t });
			}
		}
		return sortie;
	}

	
	function couperAuxRebroussements(pts) {
		var morceaux = [], courant = [pts[0]];
		for (var i = 1; i < pts.length - 1; i++) {
			courant.push(pts[i]);
			var ax = pts[i].x - pts[i - 1].x, ay = pts[i].y - pts[i - 1].y;
			var bx = pts[i + 1].x - pts[i].x, by = pts[i + 1].y - pts[i].y;
			var la = Math.hypot(ax, ay), lb = Math.hypot(bx, by);
			if (la > 0.01 && lb > 0.01 && (ax * bx + ay * by) / (la * lb) < -0.2) {
				morceaux.push(courant);
				courant = [pts[i]];
			}
		}
		courant.push(pts[pts.length - 1]);
		morceaux.push(courant);
		return morceaux;
	}

	function disque(p, r) {
		var poly = [], n = Math.max(8, Math.round(r * 2));
		for (var k = 0; k < n; k++) {
			var a = k / n * Math.PI * 2;
			poly.push([p.x + Math.cos(a) * r, p.y + Math.sin(a) * r]);
		}
		return poly;
	}

	
	function ruban(pts) {
		var n = pts.length;
		if (n < 2) return [disque(pts[0], pts[0].w / 2)];
		var gauche = [], droite = [], nx = 0, ny = -1, tx = 1, ty = 0, angles = [];
		for (var i = 0; i < n; i++) {
			var a = pts[Math.max(0, i - 1)], b = pts[Math.min(n - 1, i + 1)];
			var dx = b.x - a.x, dy = b.y - a.y, l = Math.hypot(dx, dy);
			if (l > 1e-6) { tx = dx / l; ty = dy / l; nx = ty; ny = -tx; }
			var r = Math.max(0.3, pts[i].w / 2);
			gauche.push([pts[i].x + nx * r, pts[i].y + ny * r]);
			droite.push([pts[i].x - nx * r, pts[i].y - ny * r]);
			angles.push(Math.atan2(ny, nx));
		}
		var poly = gauche.slice();
		var arc = function (p, r, depart) {
			var pas = Math.max(3, Math.min(10, Math.round(r * 1.5)));
			for (var k = 1; k < pas; k++) {
				var ang = depart + Math.PI * k / pas;
				poly.push([p.x + Math.cos(ang) * r, p.y + Math.sin(ang) * r]);
			}
		};
		arc(pts[n - 1], Math.max(0.3, pts[n - 1].w / 2), angles[n - 1]);
		for (var j = n - 1; j >= 0; j--) poly.push(droite[j]);
		arc(pts[0], Math.max(0.3, pts[0].w / 2), angles[0] + Math.PI);
		return [poly];
	}

	function contoursDuTrait(pts) {
		if (!pts.length) return [];
		var polys = [];
		couperAuxRebroussements(pts).forEach(function (m) { polys = polys.concat(ruban(m)); });
		return polys;
	}

	
	function simplifier(poly, tol) {
		if (poly.length < 5 || tol <= 0) return poly;
		var garder = new Uint8Array(poly.length);
		garder[0] = garder[poly.length - 1] = 1;
		var pile = [[0, poly.length - 1]];
		while (pile.length) {
			var s = pile.pop(), a = s[0], b = s[1];
			var ax = poly[a][0], ay = poly[a][1], bx = poly[b][0], by = poly[b][1];
			var dx = bx - ax, dy = by - ay, l2 = dx * dx + dy * dy, max = -1, idx = -1;
			for (var i = a + 1; i < b; i++) {
				var px = poly[i][0] - ax, py = poly[i][1] - ay, d;
				if (l2 < 1e-9) d = px * px + py * py;
				else {
					var t = Math.max(0, Math.min(1, (px * dx + py * dy) / l2));
					var ex = px - t * dx, ey = py - t * dy;
					d = ex * ex + ey * ey;
				}
				if (d > max) { max = d; idx = i; }
			}
			if (max > tol * tol && idx > 0) {
				garder[idx] = 1;
				pile.push([a, idx], [idx, b]);
			}
		}
		return poly.filter(function (_, i) { return garder[i]; });
	}

	function boite(polys) {
		var b = { x0: Infinity, y0: Infinity, x1: -Infinity, y1: -Infinity };
		polys.forEach(function (poly) {
			poly.forEach(function (p) {
				if (p[0] < b.x0) b.x0 = p[0];
				if (p[0] > b.x1) b.x1 = p[0];
				if (p[1] < b.y0) b.y0 = p[1];
				if (p[1] > b.y1) b.y1 = p[1];
			});
		});
		return b;
	}

	
	function normaliser(polys, echelleMax) {
		var b = boite(polys);
		var l = Math.max(1, b.x1 - b.x0), h = Math.max(1, b.y1 - b.y0);
		var e = Math.min((LARGEUR - 16) / l, (HAUTEUR - 16) / h, echelleMax || Infinity);
		var ox = (LARGEUR - l * e) / 2 - b.x0 * e, oy = (HAUTEUR - h * e) / 2 - b.y0 * e;
		return polys.map(function (poly) {
			return poly.map(function (p) { return [p[0] * e + ox, p[1] * e + oy]; });
		});
	}

	function ecrire(polys, tol) {
		var morceaux = [];
		polys.forEach(function (poly) {
			var s = simplifier(poly, tol), texte = '', px = null, py = null, n = 0;
			s.forEach(function (p) {
				var x = Math.max(0, Math.min(LARGEUR, Math.round(p[0])));
				var y = Math.max(0, Math.min(HAUTEUR, Math.round(p[1])));
				if (x === px && y === py) return;
				texte += (n ? ' ' : 'M') + x + ' ' + y;
				px = x; py = y; n++;
			});
			if (n >= 3) morceaux.push(texte + 'Z');
		});
		return morceaux.join('');
	}

	
	function versChemin(polys) {
		var tolerances = [0.3, 0.5, 0.75, 1.05, 1.4, 1.9, 2.6, 3.5];
		for (var i = 0; i < tolerances.length; i++) {
			var s = ecrire(polys, tolerances[i]);
			if (s.length <= LIMITE) return s;
		}
		var tries = polys.slice().sort(function (a, b) { return b.length - a.length; });
		while (tries.length > 1) {
			tries.pop();
			var t = ecrire(tries, 3.5);
			if (t.length <= LIMITE) return t;
		}
		return ecrire(tries, 6);
	}

	 

	var lettresLues = {};
	function lettre(c) {
		if (lettresLues[c] !== undefined) return lettresLues[c];
		var g = P.GLYPHES && P.GLYPHES[c];
		if (!g) { lettresLues[c] = null; return null; }
		var jetons = g[1].match(/[MLQZ]|-?\d+/g) || [];
		var contours = [], courant = null, i = 0, x = 0, y = 0;
		while (i < jetons.length) {
			var j = jetons[i++];
			if (j === 'M') { x = +jetons[i++]; y = +jetons[i++]; courant = [[x, y]]; contours.push(courant); }
			else if (j === 'L') { x = +jetons[i++]; y = +jetons[i++]; courant.push([x, y]); }
			else if (j === 'Q') {
				var cx = +jetons[i++], cy = +jetons[i++], ex = +jetons[i++], ey = +jetons[i++];
				for (var k = 1; k <= 5; k++) {
					var t = k / 5, u = 1 - t;
					courant.push([u * u * x + 2 * u * t * cx + t * t * ex, u * u * y + 2 * u * t * cy + t * t * ey]);
				}
				x = ex; y = ey;
			}
		}
		var sortieX = -Infinity, sortieY = 0;
		contours.forEach(function (c2) {
			c2.forEach(function (p) { if (p[0] > sortieX) { sortieX = p[0]; sortieY = p[1]; } });
		});
		lettresLues[c] = { avance: g[0], contours: contours, sortieX: sortieX, sortieY: sortieY };
		return lettresLues[c];
	}

	function lettreTransformee(c, x0, y0, echelle, pente) {
		var g = lettre(c);
		if (!g) return null;
		return {
			avance: g.avance * echelle,
			sortie: [x0 + g.sortieX * echelle - g.sortieY * echelle * pente, y0 + g.sortieY * echelle],
			contours: g.contours.map(function (c2) {
				return c2.map(function (p) { return [x0 + (p[0] - p[1] * pente) * echelle, y0 + p[1] * echelle]; });
			})
		};
	}

	 

	var MONTANTES = 'bdfhklt', DESCENDANTES = 'gjpqyz';

	
	function griffonnage(texte, depart, alea, xh) {
		var pts = [{ x: depart[0], y: depart[1] }];
		var x = depart[0] + xh * 0.2;
		var n = texte.length;
		var arcades = alea() < 0.5;
		for (var i = 0; i < n; i++) {
			var c = texte.charAt(i);
			var usure = 1 - 0.5 * (i / Math.max(1, n - 1));
			var av = xh * alea.entre(0.62, 0.8) * (1 + 0.35 * (i / n));
			var haut = xh * usure * alea.entre(0.85, 1.15);
			if (MONTANTES.indexOf(c) >= 0 && usure > 0.55) {
				var hh = xh * alea.entre(1.7, 2.3) * usure;
				pts.push({ x: x + av * 0.75, y: -hh * 0.6 });
				pts.push({ x: x + av * 0.7, y: -hh });
				pts.push({ x: x + av * 0.3, y: -hh * 0.85 });
				pts.push({ x: x + av * 0.45, y: 0 });
			} else if (DESCENDANTES.indexOf(c) >= 0 && usure > 0.55) {
				var dd = xh * alea.entre(1.2, 1.7) * usure;
				pts.push({ x: x + av * 0.35, y: -haut });
				pts.push({ x: x + av * 0.45, y: dd * 0.8 });
				pts.push({ x: x + av * 0.2, y: dd });
				pts.push({ x: x + av * 0.05, y: dd * 0.55 });
				pts.push({ x: x + av * 0.65, y: -haut * 0.3 });
			} else if (arcades) {
				pts.push({ x: x + av * 0.3, y: -haut });
				pts.push({ x: x + av * 0.62, y: -haut * 0.15 });
			} else {
				pts.push({ x: x + av * 0.35, y: -haut * 0.1 });
				pts.push({ x: x + av * 0.7, y: -haut });
			}
			x += av;
		}
		pts.push({ x: x + xh * 0.6, y: -xh * 0.2 });
		return pts;
	}

	
	function encrer(passages, wMin, wMax, alea) {
		passages.forEach(function (p, i) {
			var q = passages[i + 1] || passages[i - 1] || p;
			var d = Math.hypot(q.x - p.x, q.y - p.y);
			p.w = wMax - (wMax - wMin) * Math.min(1, d / (wMax * 12)) + alea.entre(-0.15, 0.15) * wMin;
		});
		var pts = echantillonner(passages, 2.2);
		var n = pts.length;
		for (var i = 0; i < n; i++) {
			var bout = Math.min(i, n - 1 - i) / Math.max(1, Math.min(14, n / 6));
			if (bout < 1) pts[i].w *= 0.35 + 0.65 * bout;
		}
		return pts;
	}

	function paraphe(style, b, fin, alea, xh) {
		var W = b.x1 - b.x0;
		if (style === 'souligne') return [
			{ x: fin[0], y: fin[1] },
			{ x: fin[0] + xh * 0.5, y: xh * 0.9 },
			{ x: b.x0 + W * 0.55, y: xh * alea.entre(1.3, 1.6) },
			{ x: b.x0 + W * 0.12, y: xh * alea.entre(1.4, 1.8) },
			{ x: b.x0 - xh * 0.4, y: xh * 1.2 }
		];
		if (style === 'barre') return [
			{ x: b.x0 - xh * 0.3, y: -xh * alea.entre(1.4, 1.9) },
			{ x: b.x0 + W * 0.35, y: -xh * alea.entre(2.1, 2.5) },
			{ x: b.x0 + W * 0.8, y: -xh * alea.entre(1.9, 2.3) },
			{ x: b.x1 + xh * 0.4, y: -xh * 1.4 }
		];
		return [
			{ x: fin[0], y: fin[1] },
			{ x: fin[0] + xh * 0.8, y: -xh * 0.9 },
			{ x: fin[0] + xh * 1.2, y: -xh * 2.1 },
			{ x: fin[0] + xh * 0.55, y: -xh * 1.8 },
			{ x: fin[0] + xh * 0.9, y: xh * 0.9 },
			{ x: fin[0] + xh * 2.4, y: xh * 0.35 }
		];
	}

	P.signatureAuto = function (prenoms, nom, graine) {
		var alea = P.hasard(graine >>> 0);
		var ini = P.sansAccents(String(prenoms || '').trim().charAt(0)).toUpperCase();
		var famille = P.sansAccents(String(nom || '')).replace(/[^A-Za-z]/g, '');
		if (!famille) famille = 'Kaven';
		var cap = famille.charAt(0).toUpperCase(), reste = famille.slice(1).toLowerCase();

		var pente = alea.entre(0.02, 0.12);
		var xh = alea.entre(88, 110);
		var polys = [], x = 0, sortie = [0, -40];
		var styles = ['initiales', 'initiales', 'nom', 'nom', 'paraphe'];
		var style = alea.choix(styles);

		function poser(c, echelle, serrage, decalY) {
			var g = lettreTransformee(c, x, decalY || 0, echelle, pente);
			if (!g) return;
			polys = polys.concat(g.contours);
			sortie = g.sortie;
			x += g.avance * serrage;
		}

		if (style !== 'nom' && ini) poser(ini, alea.entre(1, 1.18), alea.entre(0.62, 0.78), alea.entre(-6, 6));
		poser(cap, alea.entre(1.05, 1.25), alea.entre(0.72, 0.86), alea.entre(-4, 4));
		var enClair = style === 'paraphe' ? 0 : Math.min(reste.length, alea.entier(1, style === 'nom' ? 4 : 3));
		for (var i = 0; i < enClair; i++) poser(reste.charAt(i), 1, 1, 0);

		var suite = reste.slice(enClair);
		if (suite.length > 9) suite = suite.slice(0, 9);
		var traits = [];
		if (suite.length) {
			
			var dep = [Math.max(sortie[0], x * 0.98), Math.max(-xh * 0.8, Math.min(sortie[1], -xh * 0.2))];
			traits.push(encrer(griffonnage(suite, dep, alea, xh), 6, 14, alea));
		}
		var fin = traits.length ? [traits[0][traits[0].length - 1].x, traits[0][traits[0].length - 1].y] : sortie;
		var choixParaphe = alea();
		var b = boite(polys.concat(traits.map(function (t) { return t.map(function (p) { return [p.x, p.y]; }); })));
		if (style === 'paraphe' || choixParaphe < 0.75) {
			var genre = style === 'paraphe' ? alea.choix(['souligne', 'boucle']) : alea.choix(['souligne', 'souligne', 'barre', 'boucle']);
			traits.push(encrer(paraphe(genre, b, fin, alea, xh), 4.5, 12, alea));
		}
		traits.forEach(function (t) { polys = polys.concat(contoursDuTrait(t)); });

		
		var rot = -alea.entre(0.03, 0.09), cr = Math.cos(rot), sr = Math.sin(rot);
		polys = polys.map(function (poly) {
			return poly.map(function (p) { return [p[0] * cr - p[1] * sr, p[0] * sr + p[1] * cr]; });
		});
		return versChemin(normaliser(polys));
	};

	 

	
	P.Pave = function (conteneur, auChangement) {
		var NS = 'http://www.w3.org/2000/svg';
		var svg = document.createElementNS(NS, 'svg');
		svg.setAttribute('class', 'pave-svg');
		var cheminTraits = document.createElementNS(NS, 'path');
		cheminTraits.setAttribute('class', 'pave-encre');
		var groupeAuto = document.createElementNS(NS, 'svg');
		groupeAuto.setAttribute('viewBox', '0 0 600 200');
		groupeAuto.setAttribute('preserveAspectRatio', 'xMidYMid meet');
		var cheminAuto = document.createElementNS(NS, 'path');
		cheminAuto.setAttribute('class', 'pave-encre');
		groupeAuto.appendChild(cheminAuto);
		svg.appendChild(groupeAuto);
		svg.appendChild(cheminTraits);
		conteneur.appendChild(svg);

		var traits = [], enCours = null, dernier = null, auto = '', dTraitsFinis = '';
		var W = 0, Hp = 0;

		function dimensions() {
			W = conteneur.offsetWidth; Hp = conteneur.offsetHeight;
			svg.setAttribute('viewBox', '0 0 ' + W + ' ' + Hp);
			svg.setAttribute('width', W);
			svg.setAttribute('height', Hp);
			
			groupeAuto.setAttribute('x', 16);
			groupeAuto.setAttribute('y', 8);
			groupeAuto.setAttribute('width', Math.max(0, W - 32));
			groupeAuto.setAttribute('height', Math.max(0, Hp - 46));
		}

		function dPolys(polys) {
			return polys.map(function (poly) {
				return 'M' + poly.map(function (p) { return p[0].toFixed(1) + ' ' + p[1].toFixed(1); }).join(' ') + 'Z';
			}).join('');
		}
		function dTrait(t) { return dPolys(contoursDuTrait(echantillonner(t, 1.4))); }
		function redessiner() {
			cheminTraits.setAttribute('d', dTraitsFinis + (enCours && enCours.length ? dTrait(enCours) : ''));
			cheminAuto.setAttribute('d', auto || 'M0 0');
			conteneur.classList.toggle('signe', !!(traits.length || auto || (enCours && enCours.length)));
		}

		function position(e) {
			var r = conteneur.getBoundingClientRect();
			var echelle = r.width / (conteneur.offsetWidth || r.width || 1);
			return { x: (e.clientX - r.left) / echelle, y: (e.clientY - r.top) / echelle, t: performance.now() };
		}

		function ajouterPoint(p) {
			if (!dernier) {
				dernier = { x: p.x, y: p.y, t: p.t, w: 1.6, v: 0 };
				enCours.push({ x: p.x, y: p.y, w: 1.2 });
				return;
			}
			
			var x = dernier.x + (p.x - dernier.x) * 0.55, y = dernier.y + (p.y - dernier.y) * 0.55;
			var d = Math.hypot(x - dernier.x, y - dernier.y);
			if (d < 1.2) return;
			var dt = Math.max(1, p.t - dernier.t);
			var v = dernier.v + (d / dt - dernier.v) * 0.35;
			var cible = 3.9 - 2.6 * Math.min(1, v / 1.6);
			var w = dernier.w + (cible - dernier.w) * 0.3;
			if (enCours.length < 6) w = Math.min(w, 1.2 + enCours.length * 0.45);
			dernier = { x: x, y: y, t: p.t, w: w, v: v };
			enCours.push({ x: x, y: y, w: w });
		}

		function terminer() {
			if (!enCours) return;
			var t = enCours;
			enCours = null;
			dernier = null;
			if (t.length) {
				var n = t.length;
				for (var i = Math.max(0, n - 5); i < n; i++) t[i].w *= 0.55 + 0.45 * (n - 1 - i) / 5;
				traits.push(t);
				dTraitsFinis += dTrait(t);
			}
			redessiner();
			auChangement(exporter());
		}

		function bouger(e) {
			if (!enCours) return;
			ajouterPoint(position(e));
			redessiner();
		}
		function relacher() {
			document.removeEventListener('mousemove', bouger);
			document.removeEventListener('mouseup', relacher);
			terminer();
		}
		conteneur.addEventListener('mousedown', function (e) {
			if (e.button !== 0) return;
			e.preventDefault();
			dimensions();
			if (auto) { auto = ''; }
			enCours = [];
			ajouterPoint(position(e));
			redessiner();
			document.addEventListener('mousemove', bouger);
			document.addEventListener('mouseup', relacher);
		});

		function exporter() {
			if (auto) return auto;
			if (!traits.length) return '';
			var polys = [];
			traits.forEach(function (t) { polys = polys.concat(contoursDuTrait(echantillonner(t, 1.8))); });
			return versChemin(normaliser(polys, 2.2));
		}

		dimensions();
		redessiner();

		return {
			effacer: function () {
				traits = []; auto = ''; dTraitsFinis = '';
				redessiner();
				auChangement('');
			},
			automatique: function (prenoms, nom, graine) {
				traits = []; dTraitsFinis = '';
				auto = P.signatureAuto(prenoms, nom, graine);
				dimensions();
				redessiner();
				auChangement(auto);
			},
			
			sauver: function () { return { traits: traits.slice(), auto: auto }; },
			charger: function (s) {
				traits = s && s.traits ? s.traits.slice() : [];
				auto = s && s.auto || '';
				dimensions();
				dTraitsFinis = traits.map(dTrait).join('');
				redessiner();
			},
			redimensionner: function () {
				dimensions();
				redessiner();
			}
		};
	};

	P.signatureOutils = { contoursDuTrait: contoursDuTrait, versChemin: versChemin, normaliser: normaliser, echantillonner: echantillonner };
})(window.Presse);

</script>
<script>


window.Presse = window.Presse || {};
(function (P) {
	'use strict';

	var el = P.el, $ = P.$;
	var NOMS_ETAPES = ['', 'Identité', 'Tenue et photo', 'Signature', 'Impression'];
	var PHASES = [['Impression', 0, 0.45], ['Plastification', 0.45, 0.72], ['Découpe', 0.72, 0.86], ['Mise sous pli', 0.86, 1]];
	var TEINTES = [['#F4A58A', '#D1664B'], ['#F2C46B', '#C28A23'], ['#8FD9CB', '#2E8F80'], ['#B7A4F0', '#6E52C4'], ['#92B9F0', '#3D6BBE'], ['#A9D98F', '#4F913A'], ['#F0A0BD', '#B8467A']];

	
	var serveur = {
		ent: 0, papier: 0, film: 0, commandes: [], sur_place: [], impression: null, tenues: [],
		tarifs: [8000, 22000, 45000], client: null, gamme: null
	};
	var ui = {
		etape: 1, face: 'recto', selection: null, surPlace: false, filtre: 'M',
		envoi: null, fini: null, recu: false
	};
	var brouillons = {};
	var photos = {};
	var attentePortrait = null;
	var decalageHorloge = 0;
	var impressionLocale = null;
	var carte = null, pave = null, panneauConstruit = '';

	 

	function tarifs() {
		var t = serveur.tarifs;
		if (Array.isArray(t) && t.length >= 3) return t;
		if (t && typeof t === 'object') return [t.p1 || t[1] || 8000, t.p2 || t[2] || 22000, t.p3 || t[3] || 45000];
		return [8000, 22000, 45000];
	}

	function brouillon() {
		if (!ui.selection) return null;
		var cle = ui.selection.cle;
		if (!brouillons[cle]) {
			brouillons[cle] = {
				identite: { nom: '', prenoms: '', sexe: ui.selection.sexe === 'F' ? 'F' : 'M', naissance: '', lieu: '', taille: '' },
				tenue: null, signature: '', pave: null, erreurs: {}, formule: 1, graine: (Math.random() * 1e9) >>> 0, tirages: 0
			};
		}
		return brouillons[cle];
	}

	function formule() {
		var s = ui.selection;
		if (!s) return 0;
		if (s.formule) return s.formule;
		return brouillon().formule || 1;
	}
	function gamme() {
		var f = formule();
		if (f) return P.FORMULES[f].cle;
		return serveur.gamme || 'grandemaison';
	}
	function prix() {
		var s = ui.selection;
		if (!s) return 0;
		if (s.prix) return s.prix;
		return tarifs()[formule() - 1] || 0;
	}
	function tenueParId(id) {
		for (var i = 0; i < serveur.tenues.length; i++) if (String(serveur.tenues[i].id) === String(id)) return serveur.tenues[i];
		return null;
	}
	function nomTenue(id) {
		if (id === null || id === undefined) return 'Sa tenue actuelle';
		var t = tenueParId(id);
		return t ? t.nom : 'Tenue ' + id;
	}
	function genreTenue(t) {
		var g = String(t.genre || '').toLowerCase();
		if (g === 'f' || g.indexOf('fem') === 0) return 'F';
		if (g === 'm' || g === 'h' || g.indexOf('hom') === 0 || g.indexOf('mas') === 0) return 'M';
		return '';
	}

	function tailleNormale(texte) {
		var chiffres = String(texte || '').replace(/[^\d]/g, '');
		if (chiffres.length === 3) return chiffres.charAt(0) + ',' + chiffres.slice(1) + ' m';
		if (chiffres.length === 2) return chiffres.charAt(0) + ',' + chiffres.charAt(1) + '0 m';
		return String(texte || '').trim();
	}
	function tailleMetres(texte) {
		var m = /^(\d),(\d{2}) m$/.exec(tailleNormale(texte));
		return m ? +m[1] + +m[2] / 100 : NaN;
	}

	function cleTenue(id) { return id === null || id === undefined ? 'garder' : String(id); }
	
	var dernierPortrait = '';
	function portraitActuel() {
		var b = brouillon();
		if (!b) return '';
		var p = photos['portrait:' + cleTenue(b.tenue)];
		if (p) dernierPortrait = p;
		return p || dernierPortrait;
	}

	function identitePropre() {
		var id = brouillon().identite;
		return {
			nom: id.nom.trim().replace(/\s+/g, ' '),
			prenoms: id.prenoms.trim().replace(/\s*,\s*/g, ', ').replace(/\s+/g, ' '),
			sexe: id.sexe, naissance: id.naissance.trim(), lieu: id.lieu.trim().replace(/\s+/g, ' '),
			taille: tailleNormale(id.taille)
		};
	}

	function donneesCarte() {
		var b = brouillon();
		if (!b) return { gamme: serveur.gamme || 'grandemaison', face: 'recto', vierge: true };
		var id = identitePropre();
		return {
			gamme: gamme(), face: ui.face, nom: id.nom, prenoms: id.prenoms, sexe: id.sexe, naissance: id.naissance,
			lieu: id.lieu, taille: id.taille, numero: id.nom || id.prenoms ? P.numeroCarte(id) : '',
			signature: b.signature, photo: portraitActuel()
		};
	}

	function heureServeur() { return Date.now() / 1000 + decalageHorloge; }

	 

	var LETTRES = /^[A-Za-zÀ-ÖØ-öø-ÿŒœ' \-]+$/;
	function valider() {
		var id = identitePropre(), e = {};
		if (!id.nom) e.nom = 'Indique un nom.';
		else if (!LETTRES.test(id.nom)) e.nom = 'Lettres, espaces, tirets et apostrophes seulement.';
		else if (id.nom.length > 24) e.nom = 'Trop long pour la carte (24 caractères au plus).';
		if (!id.prenoms) e.prenoms = 'Indique au moins un prénom.';
		else if (!LETTRES.test(id.prenoms.replace(/,/g, ''))) e.prenoms = 'Lettres, virgules et tirets seulement.';
		else if (id.prenoms.length > 32) e.prenoms = 'Trop long pour la carte (32 caractères au plus).';
		if (!id.naissance) e.naissance ]==]

