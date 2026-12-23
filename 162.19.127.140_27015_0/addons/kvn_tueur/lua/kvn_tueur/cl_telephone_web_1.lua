-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_telephone_web_1.lua



KvnTueur = KvnTueur or {}
KvnTueur.TelWeb = [==[
// KAVEN. Appli « Contrats » du téléphone (kvn_tueur, 05/12/2026) : tout joueur commande un contrat au tueur à gages.
// Injectée par cl_telephone.lua dans la page du téléphone, à chaque page prête (KvnTel_PagePrete). Elle s'appuie sur
// les outils de la page (APPLIS, DESSINS, vue, aller, RECEPTION, RANGEE, tuile, action, h, Feuille, Appui) ; tout est
// sous try/catch : si la page change, l'appli manque, rien d'autre ne casse. Réinjectée, elle se remplace.
// Passe 3 (05/12/2026), « Néon de nuit » : la commande en 3 étapes (le secondaire replié dans « Options »), un code
// couleur à sens unique (rouge : la cible et l'urgence ; or : l'argent ; menthe : fait ou bon ; glacier : messages et
// rendez-vous), des lueurs légères sur deux éléments au plus par écran, et des récompenses courtes (contrat scellé,
// accepté, exécuté, mise rendue). Noms en Instrument Serif, chiffres en Geist léger, aucun gras.
// Passe 4 (06/12/2026), finitions sans rien ajouter : la liste en tableau des départs, la fiche calée sur son
// portrait, des choix en relief clair, une alerte qui se lit comme un message, des fêtes à la mesure de l'enjeu avec
// leur son, des écrans qui glissent au lieu de couper, et les gris lisibles (4,5:1 au moins pour tout ce qui informe).
(function () {
'use strict';
try {
if (typeof APPLIS === 'undefined' || typeof DESSINS === 'undefined' || typeof vue !== 'function' || typeof RECEPTION === 'undefined' ||
	typeof RANGEE === 'undefined' || typeof ACTIONS === 'undefined' || typeof ECRAN === 'undefined') return;

const KC_NBSP = ' ';
const KC_IMAGE = /^data:image\/(jpeg|png|webp);base64,[A-Za-z0-9+\/=]+$/;
const KC_COULEUR = /^#[0-9a-fA-F]{6}$/;
const KC_URGENT = 900;               // s : sous ce reste, le délai passe au rouge
const KC_CIBLES_MAX = 60;            // lignes de cibles à la fois (la recherche trouve les autres)
// = PORTRAITS_EN_VOL de cl_telephone.lua : au-delà, le Lua refuse sans répondre ; la page n'en demande jamais plus
// et relance le suivant à chaque réponse (06/12/2026 : 12 photos puis des silhouettes pendant des minutes)
const KC_PORTRAITS_EN_VOL = 12;
const KC_TEXTES = { description: 600, raison: 300, infos: 600, message: 140, chat: 240 };
const KC_DANS = [5, 10, 15, 30, 60, 120];
// le serveur refuse « Sans témoin » avec « En public » (sv_contrats.lua, client.commander) : cocher l'une grise
// l'autre au lieu d'échouer au moment de sceller (06/12/2026)
const KC_EXCLUES = { discret: 'public', public: 'discret' };

//-------------------------------------------------------------------------------------------------- styles
// Grille : marges de 24 px, échelle d'espacements 4 / 8 / 12 / 16 / 24 / 32, rayons 4 (photos), 12 (champs), pilule.
// Mouvement (06/12/2026) : quatre durées (appui, bascule, entrée d'un écran ou d'une feuille, fête), une courbe de
// sortie, une de glissement ; le rebond reste aux récompenses (sceau, coche, étoiles). Gris : --kt2 pour tout texte qui
// informe (7,8:1 sur le fond), --kt3 (ivoire à 50 %) pour le non essentiel de 15 px et plus, --kt4 pour les champs
// vides et ce qui est inactif. Rouge (06/12/2026, même valeur que la tablette) : --rouge pour les traits, les points et
// les grands chiffres ; --rouge-texte, plus clair, pour le texte rouge de 12 à 16 px (6,5:1 sur le fond au lieu de 5,5:1).
const KC_CSS = `
#v-contrats, .kc-f { --kc-appui: 120ms; --kc-ui: 180ms; --kc-pose: 240ms; --kc-sort: 160ms; --kc-fete: 700ms;
	--kc-c-sortie: cubic-bezier(.23, 1, .32, 1); --kc-c-glisse: cubic-bezier(.32, .72, 0, 1); --kc-c-rebond: cubic-bezier(.34, 1.56, .64, 1); }
#v-contrats { --k0: #0C0B0B; --k1: #161412; --k2: #211E1C; --kl: rgba(242, 238, 232, .08); --kl2: rgba(242, 238, 232, .16);
	--kt: #F2EEE8; --kt2: #A8A29A; --kt3: rgba(242, 238, 232, .5); --kt4: #6F6A64;
	--rouge: #FF3358; --rouge-texte: #FF5A75; --or: #FFC14D; --menthe: #3CF2B0; --glacier: #6FD3FF;
	--serif: 'Instrument Serif', Georgia, serif; --grot: 'Geist', system-ui, sans-serif;
	background: var(--k0); color: var(--kt); font-family: var(--grot); font-weight: 400; }
#v-contrats button { font-family: var(--grot); color: inherit; }
#v-contrats input, #v-contrats textarea { user-select: text; caret-color: var(--kt); }
#v-contrats textarea { font-family: var(--grot); }
#v-contrats input::placeholder, #v-contrats textarea::placeholder { color: var(--kt4); opacity: 1; }
.kc-tnum { font-feature-settings: 'tnum'; }
/* zones qui défilent : le fondu du bas reste ; celui du haut ne vient qu'une fois la zone défilée (classe kc-haut),
   sinon il délavait le bord du premier objet de chaque écran. 2 px de marge en haut (la zone remontée d'autant) : le
   filet d'un cadre posé tout en haut n'est plus rogné */
.kc-defile { position: absolute; left: 0; right: 0; bottom: 104px; padding: 2px 24px 24px;
	-webkit-mask-image: linear-gradient(to bottom, #000 calc(100% - 24px), transparent 100%); }
.kc-defile.kc-haut { -webkit-mask-image: linear-gradient(to bottom, transparent 0, #000 18px, #000 calc(100% - 24px), transparent 100%); }
/* l'écran a la taille du téléphone : il glisse d'un bloc quand on change d'écran */
.kc-ecran { position: absolute; top: 0; left: 0; width: 390px; height: 844px; }
.kc-entre-av { animation: kc-entre-av var(--kc-pose) var(--kc-c-glisse); }
.kc-entre-ar { animation: kc-entre-ar var(--kc-pose) var(--kc-c-glisse); }
@keyframes kc-entre-av { from { opacity: 0; transform: translateX(16px); } }
@keyframes kc-entre-ar { from { opacity: 0; transform: translateX(-16px); } }

/* en-têtes */
.kc-tete { position: absolute; top: 60px; left: 24px; right: 24px; }
.kc-grand { margin: 0; font-family: var(--serif); font-weight: 400; font-size: 40px; line-height: 44px; letter-spacing: -.3px; }
.kc-meta { margin: 4px 0 0; font-size: 13.5px; line-height: 18px; color: var(--kt2); font-feature-settings: 'tnum'; }
.kc-meta b { font-weight: 400; color: var(--menthe); }
.kc-retour { position: absolute; top: 58px; left: 14px; height: 36px; padding: 0 10px; z-index: 2; display: flex; align-items: center; gap: 6px;
	border: 0; background: none; font-size: 15.5px; color: var(--kt2); }
.kc-retour svg { display: block; }
.kc-retour:active { opacity: .55; }
.kc-progres { position: absolute; top: 75px; right: 24px; display: flex; gap: 4px; }
.kc-progres i { display: block; width: 24px; height: 2px; border-radius: 1px; background: var(--kl2); }
.kc-progres i.fait { background: var(--kt2); }
.kc-progres i.ici { background: var(--rouge); box-shadow: 0 0 8px rgba(255, 51, 88, .55); }
.kc-h1 { position: absolute; top: 100px; left: 24px; right: 24px; margin: 0; font-family: var(--serif); font-weight: 400; font-size: 36px; line-height: 40px; letter-spacing: -.3px; }
.kc-corps { top: 150px; }
.kc-liste-corps { top: 130px; }

/* photos de filature */
.kc-ph { position: relative; display: block; flex-shrink: 0; overflow: hidden; border-radius: 4px; background: #1C1A18; width: 52px; height: 65px; }
.kc-ph img { display: block; width: 100%; height: 100%; object-fit: cover; object-position: 50% 18%; filter: grayscale(.45) sepia(.12) contrast(.9) brightness(.86); }
.kc-ph img.kc-arrive { position: absolute; top: 0; left: 0; animation: kc-fondu var(--kc-ui) ease-out; }
.kc-ph::before { content: ''; position: absolute; top: 0; left: 0; right: 0; bottom: 0; z-index: 1;
	background: radial-gradient(ellipse at 50% 38%, rgba(12, 11, 11, 0) 52%, rgba(12, 11, 11, .4) 100%); }
.kc-ph::after { content: ''; position: absolute; top: 0; left: 0; right: 0; bottom: 0; z-index: 2; background-image: var(--kc-grain); background-size: 96px 96px;
	mix-blend-mode: overlay; opacity: .28; }
.kc-ph .kc-repli { position: absolute; top: 0; left: 0; width: 100%; height: 100%; display: block; }
.kc-ph.eteinte img { filter: grayscale(1) contrast(.8) brightness(.66); }
.kc-ph.p40 { width: 40px; height: 50px; }
.kc-ph.p72 { width: 72px; height: 90px; }
.kc-ph.p112 { width: 112px; height: 140px; }
.kc-ph.cible { box-shadow: 0 0 0 1px rgba(255, 51, 88, .75); }

/* puces d'état : une couleur, un sens ; un trait d'un pixel sans fond, comme sur la tablette */
.kc-pe { display: inline-flex; align-items: center; gap: 6px; min-width: 0; max-width: 100%; height: 24px; padding: 0 10px; border-radius: 12px;
	font-size: 13px; font-weight: 500; white-space: nowrap; font-feature-settings: 'tnum'; color: var(--kt2); box-shadow: inset 0 0 0 1px rgba(242, 238, 232, .18); }
.kc-pe span { min-width: 0; overflow: hidden; text-overflow: ellipsis; }
.kc-pe.rouge { color: var(--rouge-texte); box-shadow: inset 0 0 0 1px rgba(255, 51, 88, .5); }
.kc-pe.rouge i { background: var(--rouge); }
.kc-pe.or { color: var(--or); box-shadow: inset 0 0 0 1px rgba(255, 193, 77, .34); }
.kc-pe.menthe { color: var(--menthe); box-shadow: inset 0 0 0 1px rgba(60, 242, 176, .45); }
.kc-pe.glacier { color: var(--glacier); box-shadow: inset 0 0 0 1px rgba(111, 211, 255, .42); }
.kc-pe.rond { width: 24px; flex-shrink: 0; padding: 0; justify-content: center; }
.kc-pe svg { display: block; flex-shrink: 0; }
.kc-pe i { flex-shrink: 0; width: 5px; height: 5px; border-radius: 3px; background: currentColor; }
.kc-puces-etat { display: flex; gap: 6px; min-width: 0; overflow: hidden; }

/* la liste : une rangée par contrat, comme un tableau des départs ; la photo sur deux rangs, le nom et le montant sur
   la même ligne de base, l'état et le temps dessous */
.kc-section { margin: 24px 0 4px; font-size: 13px; font-weight: 500; color: var(--kt2); }
.kc-section:first-child { margin-top: 8px; }
.kc-ligne { position: relative; display: block; width: 100%; padding: 16px 0; border: 0; background: none; text-align: left; cursor: pointer; }
.kc-ligne + .kc-ligne { box-shadow: 0 -1px 0 var(--kl); }
.kc-ligne:active { opacity: .7; }
.kc-ligne-g { display: grid; grid-template-columns: 52px minmax(0, 1fr) auto; grid-template-rows: auto auto; column-gap: 16px; row-gap: 8px; align-items: baseline; }
.kc-ligne-g > .kc-ph { grid-column: 1; grid-row: 1 / 3; align-self: center; }
.kc-ligne-g > .kc-nom { grid-column: 2; grid-row: 1; }
.kc-ligne-g > .kc-mise-l { grid-column: 3; grid-row: 1; justify-self: end; }
.kc-ligne-g > .kc-puces-etat { grid-column: 2; grid-row: 2; align-self: center; }
.kc-ligne-g > .kc-fin { grid-column: 3; grid-row: 2; align-self: center; justify-self: end; }
.kc-nom { font-family: var(--serif); font-size: 24px; line-height: 26px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-mise-l { font-size: 20px; font-weight: 300; line-height: 24px; color: var(--or); white-space: nowrap; font-feature-settings: 'tnum'; letter-spacing: -.3px; }
.kc-reste { font-size: 12.5px; line-height: 16px; color: var(--kt2); white-space: nowrap; font-feature-settings: 'tnum'; }
.kc-reste.vif { color: var(--kt); }
.kc-fin .kc-etoiles { display: flex; }
.kc-ligne.fini .kc-nom { color: var(--kt2); }
.kc-ligne.fini .kc-mise-l { color: var(--kt3); }
/* les terminés passent en retrait ; à 60 %, leurs puces gardent 4,5:1 au moins (or 4,85:1, menthe 5,3:1) */
.kc-ligne.fini .kc-pe, .kc-ligne.fini .kc-etoiles { opacity: .6; }
.kc-urgent { color: var(--rouge-texte) !important; }

/* vide */
.kc-vide { position: absolute; top: 172px; left: 24px; right: 24px; }
.kc-vide-titre { font-family: var(--serif); font-size: 32px; line-height: 36px; }
.kc-vide-texte { margin-top: 8px; font-size: 15px; line-height: 22px; color: var(--kt2); }
.kc-pas { margin: 24px 0 0; padding: 0; list-style: none; counter-reset: pas; }
.kc-pas li { display: flex; align-items: baseline; gap: 16px; padding: 12px 0; box-shadow: 0 -1px 0 var(--kl); font-size: 15px; line-height: 21px; counter-increment: pas; }
.kc-pas li::before { content: counter(pas); width: 12px; flex-shrink: 0; font-family: var(--serif); font-size: 22px; color: var(--kt3); }

/* boutons : un néon pour l'action principale, des filets pour le reste */
.kc-bouton { position: absolute; left: 24px; right: 24px; bottom: 36px; height: 52px; border-radius: 26px; border: 0; display: flex; align-items: center; justify-content: center; gap: 10px;
	background: rgba(255, 51, 88, .1); color: var(--kt) !important; font-size: 16px; font-weight: 500; letter-spacing: -.1px;
	box-shadow: inset 0 0 0 1.5px var(--rouge), 0 0 18px rgba(255, 51, 88, .32), inset 0 0 14px rgba(255, 51, 88, .14);
	transition: opacity var(--kc-ui) var(--kc-c-sortie), transform var(--kc-ui) var(--kc-c-sortie), box-shadow var(--kc-ui) var(--kc-c-sortie), background var(--kc-ui) var(--kc-c-sortie); }
.kc-bouton svg { display: block; }
.kc-bouton:active { transform: scale(.98); background: rgba(255, 51, 88, .18); box-shadow: inset 0 0 0 1.5px var(--rouge), 0 0 26px rgba(255, 51, 88, .45), inset 0 0 18px rgba(255, 51, 88, .2); transition-duration: 80ms; }
.kc-bouton.ivoire { background: var(--kt); color: #0C0B0B !important; box-shadow: none; }
.kc-bouton[disabled] { background: var(--k2); color: var(--kt4) !important; box-shadow: none; transform: none; cursor: default; }
.kc-btns { display: flex; gap: 12px; margin-top: 16px; }
.kc-btns > * { flex: 1; }
.kc-btn { height: 44px; padding: 0 16px; border: 0; border-radius: 22px; background: none; color: var(--kt) !important; font-size: 15px; font-weight: 500;
	white-space: nowrap; box-shadow: inset 0 0 0 1px var(--kl2); transition: opacity var(--kc-appui) var(--kc-c-sortie), transform var(--kc-appui) var(--kc-c-sortie); }
.kc-btn.or { color: var(--or) !important; background: rgba(255, 193, 77, .08); box-shadow: inset 0 0 0 1.5px var(--or), 0 0 14px rgba(255, 193, 77, .26); }
.kc-btn.glacier { color: var(--glacier) !important; background: rgba(111, 211, 255, .08); box-shadow: inset 0 0 0 1.5px var(--glacier), 0 0 14px rgba(111, 211, 255, .26); }
.kc-btn.menthe { color: var(--menthe) !important; background: rgba(60, 242, 176, .07); box-shadow: inset 0 0 0 1.5px var(--menthe), 0 0 14px rgba(60, 242, 176, .24); }
.kc-btn.rouge { color: var(--rouge-texte) !important; box-shadow: inset 0 0 0 1px rgba(255, 51, 88, .55); }
.kc-btn.texte { box-shadow: none; color: var(--kt2) !important; height: 40px; padding: 0; }
.kc-btn:active { transform: scale(.97); opacity: .8; transition-duration: 80ms; }
.kc-btn[disabled] { opacity: .35; transform: none; cursor: default; }

/* alerte : un message posé au-dessus de l'écran, pas un second bouton ; un point dit sa nature (rouge : erreur,
   glacier : information) */
.kc-alerte { position: absolute; left: 24px; right: 24px; bottom: 104px; z-index: 3; padding: 12px 16px 12px 34px; border-radius: 12px; background: var(--k2);
	box-shadow: 0 1px 2px rgba(0, 0, 0, .3), 0 8px 16px rgba(0, 0, 0, .26), 0 24px 56px rgba(0, 0, 0, .3), inset 0 1px 0 rgba(242, 238, 232, .08);
	color: var(--kt); font-size: 15px; line-height: 20px; opacity: 0; transform: translateY(8px); pointer-events: none;
	transition: opacity var(--kc-sort) var(--kc-c-sortie), transform var(--kc-sort) var(--kc-c-sortie); }
.kc-alerte::before { content: ''; position: absolute; left: 16px; top: 19px; width: 6px; height: 6px; border-radius: 3px; background: var(--rouge); }
.kc-alerte.douce::before { background: var(--glacier); }
.kc-alerte.visible { opacity: 1; transform: none; transition-duration: var(--kc-pose); transition-timing-function: var(--kc-c-glisse); }
.kc-fil .kc-alerte { bottom: 96px; }

/* champs */
.kc-champ-bloc { padding: 16px 0 12px; box-shadow: 0 1px 0 var(--kl); transition: box-shadow var(--kc-ui) var(--kc-c-sortie); }
.kc-champ-bloc:focus-within { box-shadow: 0 1px 0 var(--kt2); }
.kc-lab { display: flex; align-items: baseline; justify-content: space-between; gap: 12px; font-size: 13px; font-weight: 500; color: var(--kt2); }
.kc-lab label { color: var(--kt2); }
.kc-compte { font-size: 12px; font-weight: 400; color: var(--kt2); font-feature-settings: 'tnum'; white-space: nowrap; }
.kc-compte.bord { color: var(--rouge-texte); }
.kc-zone { display: block; width: 100%; margin: 8px 0 0; padding: 0; border: 0; background: none; resize: none; color: var(--kt);
	font-size: 16px; line-height: 22px; height: 66px; overflow-y: auto; }
.kc-zone.basse { height: 44px; }
.kc-zone:focus, .kc-champ:focus, .kc-mise:focus, .kc-bonus input:focus, .kc-cherche input:focus { outline: none; }
.kc-champ { display: block; width: 100%; height: 28px; margin: 8px 0 0; padding: 0; border: 0; background: none; color: var(--kt); font-size: 16px; }
.kc-champ.serif { font-family: var(--serif); font-style: italic; font-size: 20px; height: 30px; }
/* le texte écrit par les joueurs garde ses caractères : la Geist change « -> », « <- » et « <-> » en flèches. La
   serif n'a pas ces flèches et garde ses ligatures fi, fl */
.kc-zone, .kc-champ, .kc-cherche input, .kc-dd, .kc-extrait, .kc-bulle, .kc-apercu, .kc-saisie input { font-variant-ligatures: no-common-ligatures; }
.kc-champ.serif, .kc-dd.mot { font-variant-ligatures: normal; }
.kc-cherche { display: flex; align-items: center; gap: 12px; height: 48px; padding: 0 16px; border-radius: 12px; background: var(--k1); box-shadow: inset 0 0 0 1px var(--kl); }
.kc-cherche:focus-within { box-shadow: inset 0 0 0 1px var(--kl2); }
.kc-cherche svg { flex-shrink: 0; }
.kc-cherche input { flex: 1; min-width: 0; height: 48px; padding: 0; border: 0; background: none; color: var(--kt); font-size: 16px; }
.kc-compte-cibles { margin: 16px 0 4px; font-size: 13px; color: var(--kt2); font-feature-settings: 'tnum'; }
.kc-cible { display: flex; align-items: center; gap: 16px; width: 100%; padding: 12px 0; border: 0; background: none; text-align: left; }
.kc-cible + .kc-cible { box-shadow: 0 -1px 0 var(--kl); }
.kc-cible:active { opacity: .65; }
.kc-cible-texte { display: flex; flex-direction: column; min-width: 0; flex: 1; }
.kc-cible-nom { font-family: var(--serif); font-size: 22px; line-height: 25px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-metier { display: flex; align-items: center; gap: 8px; margin-top: 2px; font-size: 13px; line-height: 17px; color: var(--kt2); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-metier i { width: 6px; height: 6px; border-radius: 3px; flex-shrink: 0; }
.kc-chevron { flex-shrink: 0; }
.kc-rien { padding: 32px 0; font-size: 15px; line-height: 21px; color: var(--kt2); }
.kc-rien b { display: block; margin-bottom: 4px; font-family: var(--serif); font-weight: 400; font-size: 24px; line-height: 28px; color: var(--kt); }

/* la mise, en or */
.kc-mise-ligne { display: flex; align-items: baseline; gap: 8px; margin-top: 4px; }
.kc-mise { width: 40px; min-width: 30px; max-width: 270px; height: 60px; padding: 0; border: 0; background: none; color: var(--or); caret-color: var(--or) !important;
	font-size: 50px; font-weight: 300; letter-spacing: -1.4px; font-feature-settings: 'tnum'; }
.kc-mise::placeholder { color: rgba(255, 193, 77, .35) !important; }
.kc-miroir { position: absolute; top: 0; left: 0; visibility: hidden; white-space: pre; pointer-events: none; font-family: var(--grot); font-size: 50px; font-weight: 300;
	letter-spacing: -1.4px; font-feature-settings: 'tnum'; }
.kc-devise { flex: 1; font-size: 28px; font-weight: 300; color: rgba(255, 193, 77, .6); }
.kc-effacer { width: 32px; height: 32px; flex-shrink: 0; align-self: center; padding: 0; border: 0; border-radius: 16px; background: none; box-shadow: inset 0 0 0 1px var(--kl2);
	display: flex; align-items: center; justify-content: center; }
.kc-effacer[hidden] { display: none; }
.kc-puces { display: flex; flex-wrap: wrap; gap: 8px; margin-top: 12px; }
.kc-puce { height: 32px; padding: 0 12px; border: 0; border-radius: 16px; background: none; box-shadow: inset 0 0 0 1px var(--kl2); color: var(--kt) !important;
	font-size: 13.5px; font-feature-settings: 'tnum';
	transition: background-color var(--kc-ui) var(--kc-c-sortie), color var(--kc-ui) var(--kc-c-sortie), box-shadow var(--kc-ui) var(--kc-c-sortie), transform var(--kc-appui) var(--kc-c-sortie); }
.kc-puce:active { transform: scale(.95); transition-duration: 80ms; }
.kc-puce.or { color: var(--or) !important; box-shadow: inset 0 0 0 1px rgba(255, 193, 77, .32); }
.kc-segments { display: flex; margin-top: 8px; box-shadow: inset 0 0 0 1px var(--kl2); border-radius: 12px; padding: 4px; }
.kc-segments button { flex: 1; height: 36px; border: 0; border-radius: 8px; background: none; color: var(--kt2) !important; font-size: 15px; font-feature-settings: 'tnum';
	transition: background-color var(--kc-ui) var(--kc-c-sortie), color var(--kc-ui) var(--kc-c-sortie), box-shadow var(--kc-ui) var(--kc-c-sortie); }
/* un choix se marque en relief clair, pas en aplat : l'ivoire plein reste à « Continuer », l'action */
.kc-segments button.actif, .kc-puce.actif { background: rgba(242, 238, 232, .14); color: var(--kt) !important; box-shadow: inset 0 0 0 1px rgba(242, 238, 232, .2); font-weight: 500; }
.kc-bloc-titre { margin: 24px 0 0; display: flex; align-items: baseline; justify-content: space-between; font-size: 13px; font-weight: 500; color: var(--kt2); }

/* les options repliées ; elles s'ouvrent et les conditions basculent sur place */
.kc-options { display: flex; align-items: center; gap: 12px; width: 100%; margin-top: 24px; padding: 16px 0; border: 0; background: none; text-align: left;
	box-shadow: 0 -1px 0 var(--kl), 0 1px 0 var(--kl); }
.kc-options .kc-col { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.kc-options-titre { font-size: 15.5px; font-weight: 500; }
.kc-options-resume { font-size: 13px; color: var(--kt2); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-options-resume.mis { color: var(--glacier); }
.kc-options svg { flex-shrink: 0; transition: transform var(--kc-ui) var(--kc-c-sortie); }
.kc-options.ouvert svg { transform: rotate(90deg); }
.kc-options-bloc.entre, .kc-bonus.entre { animation: kc-ouvre var(--kc-ui) var(--kc-c-sortie); }
@keyframes kc-ouvre { from { opacity: 0; transform: translateY(-4px); } }
.kc-cond { display: flex; align-items: center; gap: 16px; padding: 12px 0; box-shadow: 0 -1px 0 var(--kl); }
.kc-cond.off { opacity: .38; }
.kc-cond-texte { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.kc-cond-nom { font-size: 15px; font-weight: 500; line-height: 20px; }
.kc-cond-aide { font-size: 13px; line-height: 17px; color: var(--kt2); }
.kc-cond-aide:empty { display: none; }
.kc-inter { position: relative; width: 44px; height: 26px; flex-shrink: 0; padding: 0; border: 0; border-radius: 13px; background: none; box-shadow: inset 0 0 0 1px var(--kl2);
	transition: background var(--kc-ui) var(--kc-c-sortie), box-shadow var(--kc-ui) var(--kc-c-sortie); }
.kc-inter[disabled] { cursor: default; }
.kc-inter span { position: absolute; top: 4px; left: 4px; width: 18px; height: 18px; border-radius: 9px; background: var(--kt2);
	transition: transform var(--kc-ui) var(--kc-c-sortie), background var(--kc-ui) var(--kc-c-sortie); }
.kc-inter.on { background: rgba(242, 238, 232, .14); box-shadow: inset 0 0 0 1px var(--kt); }
.kc-inter.on span { transform: translateX(18px); background: var(--kt); }
.kc-bonus { display: flex; align-items: baseline; gap: 8px; margin: -4px 0 12px; padding: 0 0 8px; box-shadow: 0 1px 0 rgba(255, 193, 77, .25); }
.kc-bonus + .kc-cond { box-shadow: none; }
.kc-bonus label { font-size: 13px; font-weight: 500; color: var(--kt2); }
.kc-bonus input { flex: 1; min-width: 0; height: 32px; padding: 0; border: 0; background: none; color: var(--or); caret-color: var(--or) !important; text-align: right; font-size: 22px; font-weight: 300; font-feature-settings: 'tnum'; }
.kc-bonus input::placeholder { color: rgba(255, 193, 77, .3) !important; }
.kc-bonus em { font-style: normal; font-size: 16px; font-weight: 300; color: rgba(255, 193, 77, .6); }
.kc-choix { display: flex; align-items: center; gap: 16px; width: 100%; padding: 12px 0; border: 0; background: none; text-align: left; }
.kc-choix + .kc-choix { box-shadow: 0 -1px 0 var(--kl); }
.kc-radio { width: 20px; height: 20px; flex-shrink: 0; border-radius: 10px; box-shadow: inset 0 0 0 1px var(--kt4); position: relative; }
.kc-choix.actif .kc-radio { box-shadow: inset 0 0 0 1px var(--kt); }
.kc-choix.actif .kc-radio::after { content: ''; position: absolute; top: 5px; left: 5px; width: 10px; height: 10px; border-radius: 5px; background: var(--kt); }
.kc-choix-texte { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.kc-choix-nom { font-family: var(--serif); font-size: 22px; line-height: 25px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-choix-nom.grot { font-family: var(--grot); font-size: 15px; font-weight: 500; line-height: 20px; }
.kc-choix-sous { display: flex; align-items: center; gap: 4px; margin-top: 2px; font-size: 13px; line-height: 17px; color: var(--kt2); white-space: nowrap; font-feature-settings: 'tnum'; }
.kc-libre { font-size: 12.5px; color: var(--menthe); white-space: nowrap; }
.kc-libre.non { color: var(--kt2); }

/* la fiche qu'on scelle */
.kc-feuillet { position: relative; padding: 24px 20px 20px; border-radius: 12px; background: #171513; box-shadow: inset 0 0 0 1px var(--kl), 0 18px 40px rgba(0, 0, 0, .35); overflow: hidden; }
.kc-feuillet-haut { display: flex; gap: 16px; align-items: flex-start; }
.kc-feuillet-id { min-width: 0; display: flex; flex-direction: column; padding-top: 2px; }
.kc-feuillet-nom { font-family: var(--serif); font-size: 30px; line-height: 32px; overflow-wrap: anywhere; }
.kc-feuillet-id .kc-metier { margin-top: 4px; }
.kc-feuillet-meta { margin-top: 12px; font-size: 13px; line-height: 19px; color: var(--kt2); font-feature-settings: 'tnum'; }
.kc-extrait { margin-top: 16px; font-size: 14px; line-height: 21px; color: var(--kt2); overflow-wrap: anywhere; white-space: pre-line;
	display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }
.kc-lr { display: flex; align-items: baseline; justify-content: space-between; gap: 12px; padding: 8px 0; box-shadow: 0 -1px 0 var(--kl); font-size: 14.5px; color: var(--kt2); }
.kc-lr b { font-weight: 400; color: var(--kt); white-space: nowrap; font-feature-settings: 'tnum'; }
.kc-lr b.or { color: var(--or); }
.kc-lr span { min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.kc-lignes { margin-top: 16px; }
.kc-total { padding-top: 16px; box-shadow: 0 -1px 0 var(--kl2); }
.kc-total-lab { font-size: 13px; font-weight: 500; color: var(--kt2); }
.kc-total-val { margin-top: 4px; font-size: 48px; font-weight: 300; line-height: 52px; letter-spacing: -1.4px; white-space: nowrap; font-feature-settings: 'tnum'; color: var(--or); }
/* 13 caractères et plus (06/12/2026) : à 38 px, le plus long total qu'on peut sceller (« 29 999 999 997 $ », 16
   caractères) tient dans les 302 px du feuillet ; même hauteur de ligne, rien ne bouge dessous */
.kc-total-val.long { font-size: 38px; letter-spacing: -1.1px; }
.kc-poche { margin-top: 4px; font-size: 13px; line-height: 18px; color: var(--kt2); font-feature-settings: 'tnum'; }
.kc-poche.manque { color: var(--rouge-texte); }
.kc-texte.kc-note { margin-top: 16px; font-size: 13px; }
/* le sceau : sa lueur est un anneau peint une fois et allumé en fondu quand le trait est tracé (un flou sur un dessin
   qui s'anime se recalcule à chaque image) */
.kc-sceau { position: absolute; right: 14px; bottom: 62px; width: 92px; height: 92px; overflow: visible; opacity: 0; transform: scale(1.5) rotate(-14deg); z-index: 3; pointer-events: none; }
.kc-sceau .lueur { opacity: 0; }
.kc-feuillet.scelle .kc-sceau { animation: kc-sceau .5s cubic-bezier(.2, .9, .25, 1.05) forwards; }
.kc-feuillet.scelle .kc-sceau .lueur { animation: kc-allume .4s ease-out .5s forwards; }
.kc-feuillet.scelle { animation: kc-tampon .5s ease-out .28s; }
.kc-sceau circle.trace { stroke-dasharray: 252; stroke-dashoffset: 252; }
.kc-feuillet.scelle .kc-sceau circle.trace { animation: kc-trace .55s ease-out .18s forwards; }
@keyframes kc-sceau { to { opacity: 1; transform: scale(1) rotate(-14deg); } }
@keyframes kc-tampon { 0% { transform: none; } 30% { transform: scale(.985); } 100% { transform: none; } }
@keyframes kc-trace { to { stroke-dashoffset: 0; } }
@keyframes kc-allume { to { opacity: 1; } }

/* la fiche d'un contrat */
.kc-fiche-corps { top: 94px; bottom: 0; padding-bottom: 48px; -webkit-mask-image: linear-gradient(to bottom, #000 calc(100% - 36px), transparent 100%); }
.kc-fiche-corps.kc-haut { -webkit-mask-image: linear-gradient(to bottom, transparent 0, #000 18px, #000 calc(100% - 36px), transparent 100%); }
/* le héros sur deux lignes de force : le nom en haut du portrait, la puce d'état sur son bord bas, la ligne du tueur
   sur celle de la légende */
.kc-heros { display: flex; gap: 16px; align-items: flex-start; padding-top: 8px; }
.kc-heros-texte { flex: 1; min-width: 0; align-self: stretch; display: flex; flex-direction: column; justify-content: space-between; gap: 12px; }
.kc-heros-nom { margin-top: -5px; font-family: var(--serif); font-size: 34px; line-height: 36px; letter-spacing: -.3px; overflow-wrap: anywhere; }
.kc-heros-bas { display: flex; flex-direction: column; gap: 8px; min-width: 0; }
.kc-heros-sous { min-height: 18px; font-size: 13px; line-height: 18px; color: var(--kt2); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-heros-sous .kc-etoile { vertical-align: -1px; }
.kc-legende { max-width: 112px; margin-top: 8px; font-size: 13px; line-height: 18px; color: var(--kt2); font-feature-settings: 'tnum'; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-bloc { margin-top: 24px; padding-top: 16px; box-shadow: 0 -1px 0 var(--kl); }
.kc-bloc-lab { font-size: 13px; font-weight: 500; color: var(--kt2); }
.kc-chrono { margin-top: 4px; font-size: 52px; font-weight: 300; line-height: 56px; letter-spacing: -1.5px; font-feature-settings: 'tnum'; white-space: nowrap; }
.kc-chrono.kc-urgent { color: var(--rouge) !important; text-shadow: 0 0 18px rgba(255, 51, 88, .4); }
.kc-somme-g { margin-top: 4px; font-size: 46px; font-weight: 300; line-height: 50px; letter-spacing: -1.3px; font-feature-settings: 'tnum'; white-space: nowrap; color: var(--or); }
.kc-texte { margin-top: 8px; font-size: 14.5px; line-height: 21px; color: var(--kt2); }
.kc-texte b { font-weight: 500; color: var(--kt); }
.kc-texte b.or { color: var(--or); }
.kc-lieu-g { margin-top: 4px; font-family: var(--serif); font-size: 28px; line-height: 30px; overflow-wrap: anywhere; }
.kc-etoiles { display: inline-flex; gap: 4px; vertical-align: -2px; }
.kc-etoiles svg, .kc-etoile { display: inline-block; }
/* rendez-vous et messages : deux rangées d'un même groupe, un seul filet entre elles */
.kc-ligne-msg { display: flex; align-items: center; gap: 12px; width: 100%; margin-top: 24px; padding: 16px 0; border: 0; background: none; box-shadow: 0 -1px 0 var(--kl), 0 1px 0 var(--kl); text-align: left; }
.kc-ligne-msg + .kc-ligne-msg { margin-top: 0; box-shadow: 0 1px 0 var(--kl); }
.kc-ligne-msg:active { opacity: .65; }
.kc-col { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.kc-col-titre { font-size: 15px; font-weight: 500; }
.kc-apercu { font-size: 14px; line-height: 19px; color: var(--kt2); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-dl { margin-top: 24px; }
.kc-dl .kc-lr:first-child { box-shadow: none; }
.kc-dt { margin-top: 16px; font-size: 13px; font-weight: 500; color: var(--kt2); }
.kc-dd { margin-top: 4px; font-size: 15px; line-height: 22px; color: var(--kt); overflow-wrap: anywhere; white-space: pre-line; }
.kc-dd.mot { font-family: var(--serif); font-style: italic; font-size: 20px; line-height: 26px; }
.kc-tenue { font-size: 12.5px; margin-right: 8px; }
.kc-tenue.oui { color: var(--menthe); }
.kc-tenue.non { color: var(--kt2); }
/* l'annulation : toujours en dernier, en rouge, sans cadre */
.kc-btn.kc-annuler-bas { display: block; width: 100%; height: 44px; margin-top: 24px; box-shadow: none; color: var(--rouge-texte) !important; }

/* le fil */
.kc-fil-haut { position: absolute; top: 54px; left: 0; right: 0; height: 64px; padding: 0 112px; display: flex; flex-direction: column; align-items: center; justify-content: center; box-shadow: 0 1px 0 var(--kl); }
.kc-fil-nom { max-width: 100%; font-family: var(--serif); font-size: 24px; line-height: 26px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-fil-sous { max-width: 100%; margin-top: 2px; font-size: 12px; color: var(--kt2); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-fil .kc-retour { top: 68px; }
.kc-bulles { position: absolute; top: 119px; left: 0; right: 0; bottom: 92px; padding: 12px 16px; display: flex; flex-direction: column; gap: 8px; -webkit-mask-image: none; }
.kc-bulles.kc-haut { -webkit-mask-image: linear-gradient(to bottom, transparent 0, #000 16px, #000 100%); }
.kc-bulles > :first-child { margin-top: auto; }
.kc-jour { align-self: center; margin: 8px 0 4px; font-size: 11.5px; color: var(--kt2); font-feature-settings: 'tnum'; }
.kc-bulle { max-width: 78%; padding: 8px 14px; border-radius: 18px; font-size: 15.5px; line-height: 22px; overflow-wrap: anywhere; white-space: pre-line; }
.kc-bulle.lui { align-self: flex-start; background: var(--k2); border-bottom-left-radius: 4px; }
.kc-bulle.moi { align-self: flex-end; background: rgba(111, 211, 255, .16); color: #E6F6FF; border-bottom-right-radius: 4px; }
.kc-bulle.attente { opacity: .55; }
.kc-sys { align-self: center; max-width: 86%; margin: 4px 0; text-align: center; font-size: 12.5px; line-height: 17px; color: var(--kt2); }
.kc-carte-rdv { align-self: stretch; margin: 8px 0; padding: 16px; border-radius: 12px; box-shadow: inset 0 0 0 1px rgba(111, 211, 255, .28); }
.kc-carte-rdv .kc-btns { margin-top: 12px; }
.kc-carte-rdv .kc-btn { height: 40px; font-size: 14px; }
.kc-saisie { position: absolute; left: 16px; right: 16px; bottom: 34px; height: 46px; display: flex; align-items: center; gap: 8px; padding: 0 6px 0 18px;
	border-radius: 23px; background: var(--k1); box-shadow: inset 0 0 0 1px var(--kl); }
.kc-saisie:focus-within { box-shadow: inset 0 0 0 1px rgba(111, 211, 255, .45); }
.kc-saisie input { flex: 1; min-width: 0; height: 46px; padding: 0; border: 0; background: none; color: var(--kt); font-size: 16px; }
.kc-saisie input:focus { outline: none; }
.kc-envoyer { width: 34px; height: 34px; flex-shrink: 0; padding: 0; border: 0; border-radius: 17px; background: var(--glacier); color: #06202C !important; display: flex;
	align-items: center; justify-content: center; transition: opacity var(--kc-ui) var(--kc-c-sortie); }
.kc-envoyer[disabled] { background: var(--k2); color: var(--kt4) !important; cursor: default; }
.kc-ferme { position: absolute; left: 24px; right: 24px; bottom: 40px; text-align: center; font-size: 13.5px; line-height: 19px; color: var(--kt2); }

/* les récompenses : à la mesure de l'enjeu, courtes, une fois, jamais en boucle ; un voile plein (rien de l'écran
   d'en dessous ne transparaît), un reflet fixe de la teinte, une sortie en fondu */
.kc-fete { position: absolute; top: 0; left: 0; width: 390px; height: 844px; z-index: 6; display: none; flex-direction: column; align-items: center; justify-content: center;
	padding: 0 32px; text-align: center; background: radial-gradient(240px 200px at 50% 44%, rgba(60, 242, 176, .06), rgba(60, 242, 176, 0) 70%), #0C0B0B; }
.kc-fete.rendu { background: radial-gradient(240px 200px at 50% 54%, rgba(255, 193, 77, .05), rgba(255, 193, 77, 0) 70%), #0C0B0B; }
.kc-fete.visible { display: flex; animation: kc-fondu var(--kc-pose) var(--kc-c-sortie); }
.kc-fete.sort { animation: kc-sort 320ms var(--kc-c-sortie) forwards; }
.kc-fete-anneau { position: relative; width: 132px; height: 132px; }
.kc-fete-anneau::before { content: ''; position: absolute; top: -14px; left: -14px; right: -14px; bottom: -14px; border-radius: 50%; opacity: 0;
	background: radial-gradient(closest-side, rgba(60, 242, 176, 0) 56%, rgba(60, 242, 176, .18) 71%, rgba(60, 242, 176, 0) 88%);
	animation: kc-allume .6s var(--kc-c-sortie) .2s forwards; }
.kc-fete-anneau svg { position: absolute; top: 0; left: 0; overflow: visible; }
.kc-fete-anneau .trace { stroke-dasharray: 360; stroke-dashoffset: 360; animation: kc-trace .6s cubic-bezier(.3, .7, .2, 1) .08s forwards; }
.kc-fete-anneau .eclat { transform-origin: 66px 66px; opacity: 0; animation: kc-eclat var(--kc-fete) ease-out .5s; }
.kc-fete-anneau .dedans { opacity: 0; transform-origin: 66px 66px; animation: kc-pop .32s cubic-bezier(.2, .9, .3, 1.2) .42s forwards; }
.kc-fete-titre { margin-top: 24px; font-family: var(--serif); font-size: 34px; line-height: 38px; opacity: 0; animation: kc-monte .4s var(--kc-c-sortie) .3s forwards; }
.kc-fete-sous { margin-top: 8px; font-size: 15px; line-height: 21px; color: var(--kt2); opacity: 0; animation: kc-monte .4s var(--kc-c-sortie) .4s forwards; }
/* le montant : sa largeur finale réservée (.fin, invisible), le compte calé à droite par-dessus : rien ne danse */
.kc-fete-somme { position: relative; margin-top: 16px; font-size: 46px; font-weight: 300; line-height: 52px; letter-spacing: -1.3px; font-feature-settings: 'tnum';
	color: var(--or); white-space: nowrap; opacity: 0; animation: kc-monte .4s var(--kc-c-sortie) .5s forwards; }
.kc-fete-somme .fin { visibility: hidden; }
.kc-fete-somme .compte { position: absolute; top: 0; right: 0; white-space: nowrap; }
.kc-fete-somme .compte.pose { animation: kc-pose 180ms var(--kc-c-sortie); text-shadow: 0 0 2px rgba(255, 193, 77, .3), 0 0 18px rgba(255, 193, 77, .14); }
.kc-fete.rendu .kc-fete-titre { margin-top: 0; animation-delay: .1s; }
.kc-fete.rendu .kc-fete-sous { animation-delay: .2s; }
.kc-fete.rendu .kc-fete-somme { animation-delay: .3s; }
.kc-fete-etoiles { display: flex; gap: 10px; margin-top: 16px; }
.kc-fete-etoiles svg { opacity: 0; animation: kc-tombe 320ms var(--kc-c-rebond) forwards; }
.kc-fete-pied { position: absolute; bottom: 48px; left: 0; right: 0; font-size: 13px; color: var(--kt2); opacity: 0; animation: kc-apparait 240ms ease-out 1.2s forwards; }
@keyframes kc-fondu { from { opacity: 0; } }
@keyframes kc-apparait { to { opacity: 1; } }
@keyframes kc-sort { to { opacity: 0; } }
@keyframes kc-monte { from { opacity: 0; transform: translateY(8px); } to { opacity: 1; transform: none; } }
@keyframes kc-pop { from { opacity: 0; transform: scale(.3); } to { opacity: 1; transform: scale(1); } }
@keyframes kc-eclat { 0% { opacity: .9; transform: scale(.9); } 100% { opacity: 0; transform: scale(1.45); } }
@keyframes kc-tombe { from { opacity: 0; transform: translateY(-12px) scale(1.25); } to { opacity: 1; transform: none; } }
@keyframes kc-pose { from { transform: scale(1.035); } }

/* feuilles */
#feuille-carte.kc-sombre { background: #171513; box-shadow: 0 -12px 40px rgba(0, 0, 0, .55), inset 0 0 0 1px rgba(242, 238, 232, .07); color: #F2EEE8; }
#feuille-carte.kc-sombre::before { background: rgba(242, 238, 232, .2); }
.kc-f { display: flex; flex-direction: column; gap: 16px; font-family: 'Geist', system-ui, sans-serif; }
.kc-f-titre { font-family: 'Instrument Serif', Georgia, serif; font-size: 30px; line-height: 33px; }
.kc-f-texte { font-size: 14.5px; line-height: 21px; color: #A8A29A; }
/* les lieux : le texte sur le bord du titre, le surlignage déborde de 12 px de chaque côté, arrondi comme les champs ;
   les filets restent dans la colonne */
.kc-f-lieux { max-height: 240px; margin: 0 -12px; padding: 0 0 8px; -webkit-mask-image: linear-gradient(to bottom, #000 calc(100% - 24px), transparent 100%); }
.kc-lieu { position: relative; display: flex; align-items: center; gap: 12px; width: 100%; height: 48px; padding: 0 12px; border: 0; border-radius: 12px; background: none; color: #F2EEE8; text-align: left; }
.kc-lieu + .kc-lieu::before { content: ''; position: absolute; top: 0; left: 12px; right: 12px; height: 1px; background: rgba(242, 238, 232, .08); }
.kc-lieu.actif { background: rgba(111, 211, 255, .08); }
.kc-lieu.actif::before, .kc-lieu.actif + .kc-lieu::before { display: none; }
.kc-lieu-rond { width: 8px; height: 8px; border-radius: 4px; flex-shrink: 0; }
.kc-lieu-nom { flex: 1; min-width: 0; font-size: 15.5px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-lieu-dist { font-size: 13px; color: #A8A29A; white-space: nowrap; font-feature-settings: 'tnum'; }
.kc-lieu .kc-coche { opacity: 0; }
.kc-lieu.actif .kc-coche { opacity: 1; }
.kc-f-sous { font-size: 13px; font-weight: 500; color: #A8A29A; }
.kc-f .kc-puces { margin-top: -8px; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); }
.kc-f .kc-puce { color: #F2EEE8 !important; box-shadow: inset 0 0 0 1px rgba(242, 238, 232, .16); }
.kc-f .kc-puce.actif { background: rgba(242, 238, 232, .14); color: #F2EEE8 !important; box-shadow: inset 0 0 0 1px rgba(242, 238, 232, .2); font-weight: 500; }
.kc-f .kc-btns { margin-top: 0; }
.kc-f .kc-btn { height: 48px; border-radius: 24px; font-size: 15.5px; color: #F2EEE8 !important; box-shadow: inset 0 0 0 1px rgba(242, 238, 232, .16); }
.kc-f .kc-btn.glacier { color: #6FD3FF !important; background: rgba(111, 211, 255, .08); box-shadow: inset 0 0 0 1.5px #6FD3FF, 0 0 14px rgba(111, 211, 255, .26); }
.kc-f .kc-btn.rouge { color: #FF5A75 !important; background: rgba(255, 51, 88, .08); box-shadow: inset 0 0 0 1.5px #FF3358, 0 0 14px rgba(255, 51, 88, .26); }
.kc-f .kc-btn[disabled] { opacity: .35; box-shadow: inset 0 0 0 1px rgba(242, 238, 232, .16); }
`;

//-------------------------------------------------------------------------------------------------- petits outils
function kcCle(o) {
	if (!o || typeof o.modele !== 'string' || !o.modele) return '';
	return o.modele.toLowerCase() + '|' + Math.max(0, Math.floor(Number(o.skin) || 0)) + '|' + (typeof o.bg === 'string' ? o.bg : '');
}
// « 2 h 37 », « 8 min 12 s »
function kcDuree(s) {
	s = Math.max(0, Math.floor(s));
	if (s < 60) return s + KC_NBSP + 's';
	const hh = Math.floor(s / 3600), mm = Math.floor((s % 3600) / 60);
	if (hh <= 0) return mm + KC_NBSP + 'min' + (mm < 10 ? ' ' + (s % 60) + KC_NBSP + 's' : '');
	return hh + KC_NBSP + 'h' + (mm ? ' ' + pad(mm) : '');
}
// « 2:37:12 », « 37:12 » : le délai en direct
function kcChrono(s) {
	s = Math.max(0, Math.floor(s));
	const hh = Math.floor(s / 3600), mm = Math.floor((s % 3600) / 60), ss = s % 60;
	return (hh ? hh + ':' + pad(mm) : String(mm)) + ':' + pad(ss);
}
function kcChiffres(v) { return String(v == null ? '' : v).replace(/\D/g, '').replace(/^0+(?=\d)/, '').slice(0, 10); }
function kcEspaces(d) { return d ? d.replace(/\B(?=(\d{3})+(?!\d))/g, KC_NBSP) : ''; }
// les montants gardent leurs espaces insécables (le séparateur de milliers de la page peut être une espace simple)
function kcArgent(n) { return kcEspaces(String(Math.abs(Math.round(Number(n) || 0)))) + KC_NBSP + '$'; }
function kcInsecable(t) { return String(t).replace(/(\d) (?=\S)/g, '$1' + KC_NBSP); }
// la couleur du métier, en simple point : trop sombre sur le fond noir, elle est éclaircie
function kcLisible(hex) {
	if (!KC_COULEUR.test(String(hex || ''))) return '#8A847D';
	let r = parseInt(hex.substr(1, 2), 16), g = parseInt(hex.substr(3, 2), 16), b = parseInt(hex.substr(5, 2), 16);
	const lum = () => {
		const f = v => { v /= 255; return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4); };
		return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b);
	};
	for (let i = 0; i < 8 && lum() < 0.16; i++) { r += (255 - r) * 0.2; g += (255 - g) * 0.2; b += (255 - b) * 0.2; }
	return 'rgb(' + Math.round(r) + ',' + Math.round(g) + ',' + Math.round(b) + ')';
}
const KC_ETOILE = 'M8 1.9l1.8 3.8 4.1.5-3 2.9.8 4.1L8 11.1l-3.7 2.1.8-4.1-3-2.9 4.1-.5z';
// les étoiles comme sur la tablette et le moment natif (06/12/2026) : pleines en ivoire, vides en ivoire à 22 %, sans
// contour (un trait d'une unité sur 10 px sortait flou) ; la menthe reste rare
function kcEtoile(pleine) { return '<path d="' + KC_ETOILE + '" fill="' + (pleine ? '#F2EEE8' : 'rgba(242,238,232,.22)') + '"/>'; }
function kcEtoiles(n, t) {
	n = Math.max(0, Math.min(5, Math.round(Number(n) || 0)));
	let s = '<span class="kc-etoiles" aria-label="' + n + ' étoile' + (n > 1 ? 's' : '') + ' sur 5">';
	for (let i = 0; i < 5; i++) s += '<svg width="' + t + '" height="' + t + '" viewBox="0 0 16 16" aria-hidden="true">' + kcEtoile(i < n) + '</svg>';
	return s + '</span>';
}
function kcUneEtoile(t) { return '<svg class="kc-etoile" width="' + t + '" height="' + t + '" viewBox="0 0 16 16" aria-hidden="true"><path d="' + KC_ETOILE + '" fill="#A8A29A"/></svg>'; }
function kcVirgule(x) { return String(Math.round((Number(x) || 0) * 10) / 10).replace('.', ','); }
// le texte d'une puce peut se couper en « … » quand la place manque ; le point et la pastille ronde, jamais
function kcPuce(texte, couleur, point) { return '<span class="kc-pe ' + (couleur || '') + '">' + (point ? '<i></i>' : '') + '<span>' + texte + '</span></span>'; }
// Les sons des moments (06/12/2026) : le téléphone ne connaît que clic, envoi, reçu, verrou et ouvrir, sans hauteur ;
// ceux-ci passent par l'hôte Lua (action contrats_son, cl_telephone.lua), comme sur la tablette et le moment natif.
// Téléphone levé seulement (une fête peut se jouer téléphone en poche) et si ses sons sont allumés.
function kcSon(nom, hauteur) {
	if (!E.ouvert || !(E.reglages && E.reglages.sons)) return;
	action('contrats_son', { nom: nom, hauteur: hauteur || 100 });
}
const KC_ICO = {
	chevronG: '<svg width="10" height="17" viewBox="0 0 12 20" aria-hidden="true"><path d="M10 2 2 10l8 8" stroke="currentColor" stroke-width="1.8" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>',
	chevronD: '<svg class="kc-chevron" width="7" height="12" viewBox="0 0 7 11" aria-hidden="true"><path d="m1.5 1.5 4 4-4 4" stroke="#6F6A64" stroke-width="1.4" fill="none" stroke-linecap="round"/></svg>',
	loupe: '<svg width="16" height="16" viewBox="0 0 12 12" aria-hidden="true"><circle cx="5.2" cy="5.2" r="3.8" stroke="#6F6A64" stroke-width="1.2" fill="none"/><path d="m8 8 2.6 2.6" stroke="#6F6A64" stroke-width="1.2" stroke-linecap="round"/></svg>',
	croix: '<svg width="10" height="10" viewBox="0 0 14 14" aria-hidden="true"><path d="m3.5 3.5 7 7m0-7-7 7" stroke="#A8A29A" stroke-width="1.5" stroke-linecap="round"/></svg>',
	coche: '<svg class="kc-coche" width="16" height="16" viewBox="0 0 16 16" aria-hidden="true"><path d="m3.5 8.4 3 3 6-6.6" stroke="#6FD3FF" stroke-width="1.5" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>',
	bulle: '<svg width="12" height="12" viewBox="0 0 22 22" aria-hidden="true"><path d="M11 3.5c-4.7 0-8.5 3-8.5 6.8 0 2.2 1.3 4.1 3.3 5.4l-.8 3 3.4-1.7c.8.2 1.7.3 2.6.3 4.7 0 8.5-3 8.5-6.9S15.7 3.5 11 3.5z" fill="currentColor"/></svg>',
	repere: '<svg width="12" height="12" viewBox="0 0 16 16" aria-hidden="true"><path d="M8 1.5c-2.8 0-4.8 2.1-4.8 4.7C3.2 9.6 8 14.5 8 14.5s4.8-4.9 4.8-8.3c0-2.6-2-4.7-4.8-4.7z" fill="currentColor"/><circle cx="8" cy="6.2" r="1.7" fill="#0C0B0B"/></svg>',
	plus: '<svg width="14" height="14" viewBox="0 0 14 14" aria-hidden="true"><path d="M7 1.5v11M1.5 7h11" stroke="#FF3358" stroke-width="1.6" stroke-linecap="round"/></svg>',
	envoyer: '<svg width="14" height="14" viewBox="0 0 14 14" aria-hidden="true"><path d="M7 12V2m0 0L2.8 6.2M7 2l4.2 4.2" stroke="currentColor" stroke-width="1.8" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>'
};
// le grain des photos : une tuile de bruit faite une fois, à l'injection (rien ne tourne ensuite)
function kcGrain() {
	try {
		const c = document.createElement('canvas');
		c.width = c.height = 96;
		const x = c.getContext('2d');
		const im = x.createImageData(96, 96);
		for (let i = 0; i < im.data.length; i += 4) {
			const v = 128 + (Math.random() - 0.5) * 90;
			im.data[i] = im.data[i + 1] = im.data[i + 2] = v;
			im.data[i + 3] = 255;
		}
		x.putImageData(im, 0, 0);
		return 'url(' + c.toDataURL('image/png') + ')';
	} catch (e) { return 'none'; }
}
// le portrait de repli, tant que la photo n'est pas arrivée : une silhouette dans l'ombre, ton sur ton
const KC_REPLI = '<svg class="kc-repli" viewBox="0 0 80 100" preserveAspectRatio="xMidYMid slice" aria-hidden="true">' +
	'<defs><radialGradient id="kc-repli-f" cx=".5" cy=".3" r=".8"><stop offset="0" stop-color="#2A2623"/><stop offset="1" stop-color="#141211"/></radialGradient>' +
	'<linearGradient id="kc-repli-s" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#3A3531"/><stop offset="1" stop-color="#211E1C"/></linearGradient></defs>' +
	'<rect width="80" height="100" fill="url(#kc-repli-f)"/>' +
	'<path d="M40 22c-8.6 0-14 6.6-14 15.4 0 7 3.4 13.6 8.4 16.4v4.6C19 61.6 9 69.4 7 100h66c-2-30.6-12-38.4-27.4-41.6v-4.6c5-2.8 8.4-9.4 8.4-16.4C54 28.6 48.6 22 40 22z" fill="url(#kc-repli-s)" opacity=".85"/></svg>';
// le sceau posé sur la fiche à l'envoi ; sa lueur est un anneau dégradé peint une fois (06/12/2026 : un drop-shadow
// sur un dessin qui grossit et tourne se recalculait à chaque image)
const KC_SCEAU = '<svg class="kc-sceau" viewBox="0 0 92 92" aria-hidden="true">' +
	'<defs><radialGradient id="kc-sceau-l"><stop offset=".64" stop-color="#FF3358" stop-opacity="0"/><stop offset=".8" stop-color="#FF3358" stop-opacity=".26"/>' +
	'<stop offset="1" stop-color="#FF3358" stop-opacity="0"/></radialGradient></defs>' +
	'<circle class="lueur" cx="46" cy="46" r="50" fill="url(#kc-sceau-l)"/>' +
	'<circle class="trace" cx="46" cy="46" r="40" fill="rgba(255,51,88,.08)" stroke="#FF3358" stroke-width="1.6"/>' +
	'<circle cx="46" cy="46" r="33" fill="none" stroke="#FF3358" stroke-width=".8" opacity=".6"/>' +
	'<text x="46" y="51" text-anchor="middle" font-family="Instrument Serif, Georgia, serif" font-style="italic" font-size="17" fill="#FF3358">Scellé</text></svg>';

//-------------------------------------------------------------------------------------------------- l'appli
const KC = {
	appli: true,
	theme: 'sombre',
	d: null,                 // ETAT_CLIENT (sh_reseau.lua)
	decalage: 0,             // os.time() du serveur moins l'horloge de la page (s)
	ecran: 'liste',          // liste | nouveau | fiche | fil
	etape: 1,                // nouveau : 1 la cible, 2 le contrat, 3 confirmer
	options: false,          // « Options » ouvertes à l'étape 2
	id: null,                // le contrat de la fiche et du fil
	b: null,                 // le brouillon du nouveau contrat
	portraits: {},           // clé -> data URL ('' : pas de portrait, repli)
	demandes: {},            // clé -> Date.now() de la demande au Lua
	attentes: {},            // numéro de requête -> rappel
	req: 0,
	rendu: '',
	minuteur: 0,
	demandeA: 0,
	alerteMinuteur: 0,
	envoi: false,            // une commande part : le bouton attend
	attendreId: null,        // contrat tout juste commandé : la fiche s'ouvre dès qu'il arrive
	locaux: {},              // id -> messages envoyés pas encore revenus du serveur
	etats: null,             // id -> état au dernier passage (pour fêter ce qui vient de changer)
	fetes: [],               // récompenses à montrer à la prochaine ouverture de l'appli
	feteMinuteur: 0,
	feteMinuteurs: [],       // sons et compte de la fête en cours (annulés si elle se ferme avant)
	annulesIci: {},          // id -> annulation demandée de ce téléphone (pas de fête : la feuille l'a déjà dit)
	sens: 0,                 // le prochain rendu vient d'une navigation : 1 en avant, -1 en arrière (glissement)
	ecranRendu: '',          // l'écran du dernier rendu (d'une étape à l'autre, seuls le titre et le contenu glissent)

	maint() { return Date.now() / 1000 + this.decalage; },
	regles() {
		const r = this.d && this.d.regles && typeof this.d.regles === 'object' ? this.d.regles : {};
		const t = r.textes && typeof r.textes === 'object' ? r.textes : {};
		const textes = {};
		Object.keys(KC_TEXTES).forEach(k => { textes[k] = Math.max(1, Math.floor(Number(t[k]) || KC_TEXTES[k])); });
		const delais = liste(r.delais).map(Number).filter(x => x > 0);
		return {
			miseMin: Math.max(1, Math.floor(Number(r.miseMin) || 10000)),
			delais: delais.length ? delais : [1, 3, 24],
			conditions: liste(r.conditions).filter(c => c && typeof c.id === 'string'),
			conditionsMax: Math.max(0, Math.floor(Number(r.conditionsMax) || 2)),
			textes: textes
		};
	},
	contrats() { return this.d ? liste(this.d.contrats).filter(c => c && typeof c === 'object' && c.id != null) : []; },
	contrat(id) {
		if (id == null) return null;
		const l = this.contrats();
		for (let i = 0; i < l.length; i++) if (Number(l[i].id) === Number(id)) return l[i];
		return null;
	},
	cibles() { return this.d ? liste(this.d.cibles).filter(c => c && c.id != null && c.nom) : []; },
	tueurs() { return this.d ? liste(this.d.tueurs).filter(t => t && typeof t.code === 'string' && t.code) : []; },
	argent() { return Math.floor(Number(this.d && this.d.argent) || 0); },
	enCours(c) { return c.etat === 'ouvert' || c.etat === 'offre' || c.etat === 'accepte'; },
	// l'échéance vient du serveur (06/12/2026) : la limite d'exécution d'un contrat accepté, l'heure où un contrat
	// ouvert ou en offre est rendu. La page ne la recalcule plus depuis la création : un contrat rendu repart de son
	// retour à « ouvert », et il s'affichait expiré alors qu'il restait ouvert
	fin(c) { return typeof c.fin === 'number' && c.fin > 0 ? c.fin : null; },
	urgent(c) { const f = this.fin(c); return !!(c.etat === 'accepte' && f && f - this.maint() < KC_URGENT); },
	total(c) { return (Number(c.mise) || 0) + (Number(c.bonus) || 0); },
	rdvDeLui(c) { const r = c && c.rdv; return !!(r && r.statut === 'propose' && r.de === 'lui'); },
	aVoir(c) { return (Number(c.nonLus) || 0) + (c.etat === 'offre' && c.offre ? 1 : 0) + (this.rdvDeLui(c) ? 1 : 0); },
	badge() {
		let n = 0;
		// seulement les contrats en cours : un contrat clos n'est plus en mémoire du serveur, « lu » n'y arrive pas,
		// et sa dernière ligne (expiré, annulé) laissait un « 1 » sur l'icône pour toujours (06/12/2026)
		this.contrats().forEach(c => { if (this.enCours(c)) n += this.aVoir(c); });
		return n > 99 ? '99+' : n;
	},
	// les puces d'un contrat : l'état d'abord ; dans la liste, ce qui attend un regard (pastille glacier). La fiche n'a
	// que l'état (06/12/2026) : son montant, ses messages et son rendez-vous sont juste dessous
	puces(c, fiche) {
		const t = c.tueur && c.tueur.code ? h(c.tueur.code) : '';
		const p = [];
		if (c.etat === 'offre') p.push(kcPuce(fiche ? 'Offre' : 'Offre ' + kcArgent(c.offre && c.offre.montant), 'or', true));
		else if (c.etat === 'ouvert') p.push(kcPuce(c.reserve && t ? 'Pour ' + t : 'En attente', ''));
		else if (c.etat === 'accepte') p.push(this.urgent(c) ? kcPuce('Urgent', 'rouge', true) : kcPuce('Accepté', 'menthe', true));
		else if (c.etat === 'execute') p.push(kcPuce('Exécuté', 'menthe'));
		// expiré (même après une acceptation) ou annulé, la mise et les bonus reviennent toujours au client
		// (KvnTueur.Clore) : l'or dit l'argent rendu
		else if (c.etat === 'expire') p.push(kcPuce('Expiré, remboursé', 'or'));
		else if (c.etat === 'annule') p.push(kcPuce('Annulé, remboursé', 'or'));
		else p.push(kcPuce('Terminé', ''));
		if (!fiche && this.enCours(c)) {
			// dans la liste, la place manque : une pastille glacier avec son seul pictogramme
			if (this.rdvDeLui(c)) p.push('<span class="kc-pe glacier rond" aria-label="Rendez-vous à voir">' + KC_ICO.repere + '</span>');
			else if (Number(c.nonLus) > 0) p.push('<span class="kc-pe glacier rond" aria-label="Messages non lus">' + KC_ICO.bulle + '</span>');
		}
		return p.join('');
	},

	//---------------------------------------------------------------------------------------------- serveur
	demande(nom, args, rappel) {
		const req = this.req = (this.req % 60000) + 1;
		const a = { f: rappel || null };
		this.attentes[req] = a;
		a.minuteur = setTimeout(() => {
			if (this.attentes[req] !== a) return;
			delete this.attentes[req];
			if (a.f) a.f(false, 'Le serveur ne répond pas. Réessaie.');
		}, 25000);
		action('contrats_' + nom, Object.assign({}, args || {}, { req: req }));
	},
	reponse(r) {
		const req = Number(r && r.req);
		const a = this.attentes[req];
		if (!a) return;
		delete this.attentes[req];
		clearTimeout(a.minuteur);
		if (a.f) a.f(r.ok === true, r.ok === true ? (r.donnees || {}) : String(r.message || 'Impossible pour l\'instant.'));
	},
	demander(force) {
		if (!force && Date.now() - this.demandeA < 1500) return;
		this.demandeA = Date.now();
		this.demande('etat', {}, (ok, r) => { if (!ok && vueActive === 'contrats' && !this.d) this.alerte(r); });
	},
	recevoir(d) {
		d = d && typeof d === 'object' ? d : {};
		let heure = Number(d.heure);
		if (!(heure > 0)) {
			const c = liste(d.contrats).filter(x => x && Number(x.heure) > 0)[0];
			heure = c ? Number(c.heure) : 0;
		}
		if (heure > 0) this.decalage = heure - Date.now() / 1000;
		const badgeAvant = this.d ? this.badge() : 0;
		this.d = d;
		this.noterChangements();
		// un message envoyé d'ici et revenu du serveur n'est plus « en attente »
		Object.keys(this.locaux).forEach(id => {
			const c = this.contrat(id);
			const l = this.locaux[id];
			if (!c || !l.length) { delete this.locaux[id]; return; }
			const textes = liste(c.messages).filter(m => m && m.de === 'moi').map(m => String(m.texte || ''));
			this.locaux[id] = l.filter(m => textes.indexOf(m.texte) < 0 && Date.now() - m.envoye < 20000);
		});
		if (this.attendreId != null && this.contrat(this.attendreId) && !this.envoi) {
			this.id = Number(this.attendreId);
			this.attendreId = null;
			this.ecran = 'fiche';
			this.b = null;
			this.rendu = '';
			this.sens = 1;
		}
		if (this.badge() !== badgeAvant) { try { Accueil.rendreIcones(); } catch (e) { /* accueil absent */ } }
		// une fête attend que le téléphone soit levé (06/12/2026 : jouée téléphone en poche, elle était perdue)
		if (vueActive === 'contrats') { this.afficher(); if (E.ouvert) this.feter(); }
	},

	//---------------------------------------------------------------------------------------------- récompenses
	// Ce qui vient de changer depuis la dernière donnée : accepté, exécuté, mise rendue. Le premier état reçu ne
	// fête rien (les contrats d'avant la connexion).
	noterChangements() {
		const neufs = {};
		this.contrats().forEach(c => { neufs[c.id] = c.etat; });
		if (this.etats) {
			this.contrats().forEach(c => {
				const avant = this.etats[c.id];
				if (!avant || avant === c.etat) return;
				const vivant = avant === 'ouvert' || avant === 'offre' || avant === 'accepte';
				const ici = this.annulesIci[String(c.id)];
				if (c.etat !== 'ouvert' && c.etat !== 'offre') delete this.annulesIci[String(c.id)];
				if (c.etat === 'accepte' && (avant === 'ouvert' || avant === 'offre')) this.fetes.push({ genre: 'accepte', id: c.id });
				else if (c.etat === 'execute' && vivant) this.fetes.push({ genre: 'execute', id: c.id });
				// expiré, même accepté : la mise revient toujours (KvnTueur.Clore). Annulé de ce téléphone, rien à fêter :
				// la feuille vient de dire que l'argent revient et la fiche le redit
				else if (c.etat === 'expire' && vivant) this.fetes.push({ genre: 'rendu', id: c.id });
				else if (c.etat === 'annule' && vivant && !ici) this.fetes.push({ genre: 'rendu', id: c.id });
			});
			if (this.fetes.length > 3) this.fetes = this.fetes.slice(-3);
		}
		this.etats = neufs;
	},
	// Une fête à la mesure de l'enjeu (06/12/2026) : exécuté a toute la suite (anneau, éclat, étoiles qui tombent, plus
	// d'une seconde posée à la fin) ; accepté, l'anneau et la coche ; mise rendue, le seul montant. Le voile est plein
	// (rien de l'écran d'en dessous ne transparaît), la lueur de l'anneau est peinte une fois, et la fête sort en fondu.
	// Chaque temps a son son, jamais à l'ouverture : la notification du téléphone sonne à cet instant.
	feter() {
		const zone = $('#kc-fete', this.el);
		if (!zone || zone.classList.contains('visible') || !this.fetes.length) return;
		const f = this.fetes.shift();
		const c = this.contrat(f.id);
		if (!c) return this.feter();
		const cible = h(c.cible && c.cible.nom || 'la cible');
		const qui = c.tueur && c.tueur.code ? h(c.tueur.code) : 'Le tueur';
		const anneau = eclat => '<div class="kc-fete-anneau"><svg width="132" height="132" viewBox="0 0 132 132" aria-hidden="true">' +
			(eclat ? '<circle class="eclat" cx="66" cy="66" r="56" fill="none" stroke="#3CF2B0" stroke-width="1"/>' : '') +
			'<circle cx="66" cy="66" r="57" fill="rgba(60,242,176,.06)" stroke="rgba(60,242,176,.18)" stroke-width="1"/>' +
			'<circle class="trace" cx="66" cy="66" r="57" fill="none" stroke="#3CF2B0" stroke-width="2" stroke-linecap="round" transform="rotate(-90 66 66)"/>' +
			'<path class="dedans" d="M46 67l14 14 27-30" stroke="#3CF2B0" stroke-width="2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></div>';
		const sons = [];          // [ms, nom, hauteur]
		let html, duree = 2400;
		if (f.genre === 'accepte') {
			// le délai d'un contrat voyage en secondes (3600, 10800 ou 86400) ; seul le brouillon de la commande compte en
			// heures (06/12/2026 : « Il a 10800 h. »)
			html = anneau(false) + '<div class="kc-fete-titre">Contrat accepté</div><div class="kc-fete-sous">' + qui + ' prend ' + cible + '. Il a ' +
				(Number(c.delai) > 0 ? kcDuree(Number(c.delai)) : '?') + '.</div>';
			sons.push([480, 'accepte', 135]);
		} else if (f.genre === 'execute') {
			const n = Math.max(0, Math.min(5, Math.round(Number(c.resultat && c.resultat.etoiles) || 0)));
			html = anneau(true) + '<div class="kc-fete-titre">Contrat exécuté</div><div class="kc-fete-sous">' + cible + ' ne parlera plus.</div><div class="kc-fete-etoiles">';
			// les cinq tombent une à une, 120 ms d'écart ; chaque étoile pleine sonne quand elle se pose, un peu plus aigu
			for (let i = 0; i < 5; i++) {
				html += '<svg width="26" height="26" viewBox="0 0 16 16" aria-hidden="true" style="animation-delay:' + (0.75 + i * 0.12).toFixed(2) + 's">' + kcEtoile(i < n) + '</svg>';
				if (i < n) sons.push([870 + i * 120, 'etoile', 112 + (i + 1) * 9]);
			}
			html += '</div>';
			if (!n) sons.push([480, 'accepte', 135]);
			duree = 2700;
		} else {
			const total = this.total(c);
			html = '<div class="kc-fete-titre">Mise rendue</div><div class="kc-fete-sous">Le contrat sur ' + cible + ' est clos.</div>' +
				'<div class="kc-fete-somme"><span class="fin">+' + kcArgent(total) + '</span><span class="compte">+0' + KC_NBSP + '$</span></div>';
			sons.push([300, 'piece', 100]);
		}
		zone.className = 'kc-fete visible' + (f.genre === 'rendu' ? ' rendu' : '');
		zone.innerHTML = html + '<div class="kc-fete-pied">Touche pour continuer</div>';
		sons.forEach(s => this.feteMinuteurs.push(setTimeout(() => kcSon(s[1], s[2]), s[0])));
		if (f.genre === 'rendu') this.compter($('.compte', zone), this.total(c), 300);
		clearTimeout(this.feteMinuteur);
		this.feteMinuteur = setTimeout(() => this.fermerFete(), duree);
	},
	// Le montant rendu ne danse pas (06/12/2026) : sa largeur finale est réservée, le compte monte en 1 s sur une courbe
	// qui ralentit fort, à la dizaine en route et exact à la fin ; puis un petit « posé », la lueur et le son de la fin.
	// Une minuterie de secours pose la somme si les images ne viennent pas (page cachée).
	compter(el, total, retard) {
		if (!el) return;
		const duree = 1000, fin = '+' + kcArgent(total);
		let debut = 0, fait = false;
		const vivant = () => el.isConnected && !el.closest('.sort');
		const poser = () => {
			if (fait || !vivant()) return;
			fait = true;
			el.textContent = fin;
			el.classList.add('pose');
			kcSon('compte', 135);
		};
		const pas = t => {
			if (fait || !vivant()) return;
			if (!debut) debut = t;
			const x = (t - debut) / duree;
			if (x >= 1) return poser();
			el.textContent = '+' + kcArgent(Math.min(total, Math.round(total * (1 - Math.pow(2, -10 * x)) / 10) * 10));
			requestAnimationFrame(pas);
		};
		this.feteMinuteurs.push(setTimeout(() => {
			requestAnimationFrame(pas);
			this.feteMinuteurs.push(setTimeout(poser, duree + 60));
		}, retard || 0));
	},
	// immediat : sortie de l'appli, la fête disparaît sans fondu et la suivante attend la prochaine ouverture
	fermerFete(immediat) {
		clearTimeout(this.feteMinuteur);
		this.feteMinuteurs.forEach(t => clearTimeout(t));
		this.feteMinuteurs = [];
		const zone = $('#kc-fete', this.el);
		if (!zone || !zone.classList.contains('visible')) return;
		if (immediat) return this.finirFete(true);
		if (zone.classList.contains('sort')) return;
		zone.classList.add('sort');
		// la fin du fondu arrive par animationend (rendre) ; filet si l'événement ne vient pas (vue cachée)
		this.feteMinuteur = setTimeout(() => this.finirFete(), 360);
	},
	finirFete(sansSuite) {
		clearTimeout(this.feteMinuteur);
		const zone = $('#kc-fete', this.el);
		if (zone) { zone.className = 'kc-fete'; zone.innerHTML = ''; }
		if (!sansSuite && this.fetes.length && vueActive === 'contrats' && E.ouvert) this.feter();
	},

	//---------------------------------------------------------------------------------------------- portraits
	photo(o, classe, eteinte) {
		const cle = kcCle(o);
		const url = cle ? this.portraits[cle] : '';
		return '<span class="kc-ph ' + (classe || '') + (eteinte ? ' eteinte' : '') + '"' + (cle ? ' data-kc-cle="' + h(cle) + '" data-kc-m="' + h(o.modele) + '" data-kc-s="' +
			h(Math.floor(Number(o.skin) || 0)) + '" data-kc-b="' + h(typeof o.bg === 'string' ? o.bg : '') + '"' : '') + '>' +
			(url ? '<img src="' + url + '" alt="">' : KC_REPLI) + '</span>';
	},
	// Au plus KC_PORTRAITS_EN_VOL demandes en cours (moins de 15 s, plus long que les 10 s du Lua : la page ne voit
	// jamais libre une place que le Lua croit prise), dans l'ordre de l'écran ; chaque réponse relance la suivante
	demanderPortraits() {
		const t = Date.now();
		let vol = 0;
		Object.keys(this.demandes).forEach(k => { if (t - this.demandes[k] < 15000) vol++; else delete this.demandes[k]; });
		$$('[data-kc-cle]', this.el).forEach(el => {
			const cle = el.dataset.kcCle;
			if (!cle || vol >= KC_PORTRAITS_EN_VOL || this.portraits[cle] != null || this.demandes[cle]) return;
			this.demandes[cle] = t;
			vol++;
			action('contrats_portrait', { cle: cle, modele: el.dataset.kcM, skin: Number(el.dataset.kcS) || 0, bg: el.dataset.kcB || '' });
		});
		const cles = Object.keys(this.portraits);
		if (cles.length > 220) cles.slice(0, cles.length - 160).forEach(k => { delete this.portraits[k]; });
	},
	recevoirPortrait(d) {
		const cle = String(d && d.cle || '');
		if (!cle) return;
		const url = String(d && d.url || '').replace(/\s+/g, '');
		this.portraits[cle] = KC_IMAGE.test(url) ? url : '';
		delete this.demandes[cle];
		if (vueActive !== 'contrats') return;
		// la photo arrive en fondu par-dessus la silhouette ; seule l'image qui arrive s'anime (un rendu complet repose
		// les photos déjà là sans fondu)
		const img = this.portraits[cle];
		if (img) $$('[data-kc-cle]', this.el).forEach(el => { if (el.dataset.kcCle === cle && !$('img', el)) el.insertAdjacentHTML('beforeend', '<img class="kc-arrive" src="' + img + '" alt="">'); });
		// une place s'est libérée, photo ou non : le visage suivant part tout de suite
		this.demanderPortraits();
	},

	//---------------------------------------------------------------------------------------------- cycle de la vue
	entrer() {
		this.demander(true);
		this.rendu = '';
		this.sens = 0;
		this.afficher();
		clearInterval(this.minuteur);
		this.minuteur = setInterval(() => this.tic(), 1000);
		setTimeout(() => { if (vueActive === 'contrats' && E.ouvert) this.feter(); }, 600);
	},
	sortir() {
		clearInterval(this.minuteur);
		this.minuteur = 0;
		if (this.ecran === 'fil') this.ecran = 'fiche';
		this.fermerFete(true);
	},
	tic() {
		if (vueActive !== 'contrats') { clearInterval(this.minuteur); this.minuteur = 0; return; }
		if (E.ouvert && Date.now() - this.demandeA > 60000) this.demander();
		this.majTemps();
	},
	cle() {
		if (!this.d) return 'attente';
		if (this.ecran === 'nouveau') return 'nouveau|' + this.etape + '|' + this.options;
		if (this.ecran === 'fiche' || this.ecran === 'fil') {
			const c = this.contrat(this.id);
			if (!c) return 'perdu';
			const copie = Object.assign({}, c);
			delete copie.heure;
			if (this.ecran === 'fil') return 'fil|' + c.id;
			return 'fiche|' + JSON.stringify(copie) + '|' + liste(E.lieux).length;
		}
		return 'liste|' + this.tueurs().length + '|' + this.contrats().map(c => [c.id, c.etat, c.cible && c.cible.nom, kcCle(c.cible), c.mise, c.bonus,
			c.nonLus, c.offre && c.offre.montant, c.tueur && c.tueur.code, c.fin, c.rdv && c.rdv.statut, c.resultat && c.resultat.etoiles].join('~')).join('/');
	},
	afficher() {
		if (Appui.retenir('contrats', () => this.afficher())) return;
		// renvois forcés par les données : l'écran change sans glisser
		if ((this.ecran === 'fiche' || this.ecran === 'fil') && this.d && !this.contrat(this.id)) { this.ecran = 'liste'; this.id = null; this.sens = 0; }
		if (this.ecran === 'nouveau' && !this.b) { this.ecran = 'liste'; this.sens = 0; }
		const cle = this.cle();
		if (cle !== this.rendu) this.rendre(cle);
		else this.majPartielle();
		this.majTemps();
		this.demanderPortraits();
	},
	rendre(cle) {
		let html;
		if (this.ecran === 'nouveau') html = this.htmlNouveau();
		else if (this.ecran === 'fiche') html = this.htmlFiche(this.contrat(this.id));
		else if (this.ecran === 'fil') html = this.htmlFil(this.contrat(this.id));
		else html = this.htmlListe();
		// l'écran se refait dans sa racine ; la couche des récompenses reste par-dessus
		let racine = $('#kc-racine', this.el);
		if (!racine) {
			this.el.innerHTML = '<div id="kc-racine"></div><div id="kc-fete" class="kc-fete" data-a="kc-fete-fermer"></div>';
			racine = $('#kc-racine', this.el);
			// 06/12/2026 : l'appui sur un bouton ne prend plus le focus du champ (même parade que l'envoi de Messages,
			// 05/10/2026). Sinon la page rend le clavier au jeu entre l'appui et le relâchement, et le clic se perd :
			// Envoyer, « +10 000 », « × », « Continuer » juste après une saisie, la cible juste après une recherche.
			// Le clavier revient au jeu après le clic, quand l'écran se refait (la page surveille ses champs).
			racine.addEventListener('mousedown', e => { if (e.target && e.target.closest && e.target.closest('button')) e.preventDefault(); });
			const zone = $('#kc-fete', this.el);
			zone.addEventListener('animationend', e => { if (e.target === zone && e.animationName === 'kc-sort') this.finirFete(); });
		}
		const f = $('.kc-defile', racine);
		const haut = f && this.rendu.split('|')[0] === cle.split('|')[0] ? f.scrollTop : 0;
		const sens = this.sens, etape = sens && this.ecran === 'nouveau' && this.ecranRendu === 'nouveau';
		this.sens = 0;
		racine.className = 'kc-ecran' + (this.ecran === 'fil' ? ' kc-fil' : '');
		racine.innerHTML = html + '<div class="kc-alerte" id="kc-alerte"></div>';
		const g = $('.kc-defile', racine);
		if (g && haut) g.scrollTop = haut;
		// le fondu du haut d'une zone ne vient qu'une fois défilée : au repos, le premier objet garde ses quatre bords
		$$('.kc-defile', racine).forEach(z => {
			const maj = () => z.classList.toggle('kc-haut', z.scrollTop > 2);
			z.addEventListener('scroll', maj, { passive: true });
			maj();
		});
		// d'un écran à l'autre, le nouveau entre en glissant de 16 px (240 ms) au lieu de couper ; d'une étape à
		// l'autre, seuls le titre et le contenu glissent : Retour, la barre d'étapes et le bouton restent en place.
		// Jamais à l'ouverture de l'appli ni sur un rafraîchissement des données (06/12/2026)
		if (sens) {
			const classe = sens > 0 ? 'kc-entre-av' : 'kc-entre-ar';
			if (etape) $$('.kc-h1, .kc-defile', racine).forEach(x => x.classList.add(classe));
			else { void racine.offsetWidth; racine.classList.add(classe); }
		}
		this.ecranRendu = this.ecran;
		this.rendu = cle;
		this.brancher();
	},
	// les données changent sous un écran à champs : seules les parties sans champ sont refaites
	majPartielle() {
		if (this.ecran === 'nouveau') {
			// pendant l'envoi puis le sceau (1,2 s), la poussée « client » arrive avec l'argent déjà débité : refaire la
			// fiche réécrivait « Envoi… » sur « Contrat scellé » et affichait « Il te manque » en rouge (06/12/2026)
			if (this.envoi) return;
			if (this.etape === 1) this.majCibles();
			else if (this.etape === 2) { this.majTueurs(); this.majMise(); this.majBouton(); }
			else if (this.etape === 3) this.majRecap();
		} else if (this.ecran === 'fil') {
			this.majBulles();
		}
	},
	majTemps() {
		const t = this.maint();
		$$('[data-kc-reste]', this.el).forEach(el => {
			const c = this.contrat(el.dataset.kcReste);
			const fin = c ? this.fin(c) : null;
			const reste = fin ? fin - t : 0;
			const x = fin ? (el.dataset.kcForme === 'chrono' ? kcChrono(reste) : kcDuree(reste)) : '';
			if (el.textContent !== x) el.textContent = x;
			el.classList.toggle('kc-urgent', !!(c && c.etat === 'accepte' && fin && reste < KC_URGENT));
		});
		$$('[data-kc-dans]', this.el).forEach(el => {
			const s = Number(el.dataset.kcDans) - t;
			const x = s > 60 ? 'dans ' + kcDuree(s) : (s > -300 ? 'maintenant' : 'passé');
			if (el.textContent !== x) el.textContent = x;
		});
	},
	alerte(texte, douce) {
		const a = $('#kc-alerte', this.el);
		if (!a) return;
		a.textContent = String(texte || 'Impossible pour l\'instant.');
		a.classList.toggle('douce', !!douce);
		// une alerte toute neuve (écran refait juste avant) part bien de son état caché : sa montée se voit
		void a.offsetWidth;
		a.classList.add('visible');
		// le son d'erreur de la tablette (06/12/2026 : « erreur » n'existe pas dans le téléphone, l'erreur était muette)
		if (!douce) kcSon('erreur', 100);
		clearTimeout(this.alerteMinuteur);
		this.alerteMinuteur = setTimeout(() => a.classList.remove('visible'), douce ? 2600 : 5200);
	},

	//---------------------------------------------------------------------------------------------- 1. mes contrats
	htmlListe() {
		const cs = this.contrats();
		const nt = this.tueurs().length;
		const encours = cs.filter(c => this.enCours(c));
		const finis = cs.filter(c => !this.enCours(c));
		let meta = '';
		if (this.d) meta = nt ? '<b>' + nt + ' tueur' + (nt > 1 ? 's' : '') + '</b> en service' : 'Aucun tueur en service';
		let html = '<header class="kc-tete"><h1 class="kc-grand">Contrats</h1><p class="kc-meta">' + meta + '</p></header>';
		if (!this.d) {
			html += '<div class="kc-vide"><div class="kc-vide-texte">Ouverture…</div></div>';
		} else if (!cs.length) {
			html += '<div class="kc-vide"><div class="kc-vide-titre">Aucun contrat</div>' +
				'<div class="kc-vide-texte">Un tueur en service le reçoit sur sa tablette.</div>' +
				'<ol class="kc-pas"><li>Choisis la cible</li><li>Décris-la, fixe ta mise</li><li>Scelle le contrat</li></ol></div>';
		} else {
			html += '<div class="kc-defile kc-liste-corps defile">';
			if (encours.length) html += '<div class="kc-section">En cours</div>' + encours.map(c => this.htmlLigne(c)).join('');
			if (finis.length) html += '<div class="kc-section">Terminés</div>' + finis.map(c => this.htmlLigne(c)).join('');
			html += '</div>';
		}
		return html + '<button class="kc-bouton" data-a="kc-nouveau"' + (this.d ? '' : ' disabled') + '>' + KC_ICO.plus + 'Nouveau contrat</button>';
	},
	// une rangée en grille (06/12/2026) : la photo sur deux rangs, le nom et le montant sur la même ligne de base,
	// l'état et le temps dessous. Le délai pour exécuter (accepté) en ivoire, l'expiration d'un contrat pas encore pris
	// en gris, l'urgence en rouge : la clarté dit de quelle horloge il s'agit
	htmlLigne(c) {
		const cible = c.cible || {};
		const fini = !this.enCours(c);
		let fin = '';
		if (c.etat === 'ouvert' || c.etat === 'offre' || c.etat === 'accepte') fin = '<span class="kc-reste kc-fin' + (c.etat === 'accepte' ? ' vif' : '') + '" data-kc-reste="' + h(c.id) + '"></span>';
		else if (c.etat === 'execute' && c.resultat) fin = '<span class="kc-fin">' + kcEtoiles(c.resultat.etoiles, 13) + '</span>';
		else if (typeof c.fin === 'number') fin = '<span class="kc-reste kc-fin">' + h(heureListe(c.fin - this.decalage)) + '</span>';
		return '<button class="kc-ligne' + (fini ? ' fini' : '') + '" data-a="kc-ouvrir" data-v="' + h(c.id) + '"><span class="kc-ligne-g">' + this.photo(cible, '', fini) +
			'<span class="kc-nom">' + h(cible.nom || 'Cible') + '</span><span class="kc-mise-l">' + kcArgent(this.total(c)) + '</span>' +
			'<span class="kc-puces-etat">' + this.puces(c) + '</span>' + fin + '</span></button>';
	},

	//---------------------------------------------------------------------------------------------- 2. nouveau contrat
	nouveau() {
		son('clic');
		const r = this.regles();
		this.b = {
			cible: null, recherche: '', description: '', raison: '', infos: '', message: '',
			mise: '', delai: r.delais.indexOf(3) >= 0 ? 3 : r.delais[0], conditions: {}, ordre: [], anonyme: false, tueur: ''
		};
		this.etape = 1;
		this.options = false;
		this.ecran = 'nouveau';
		this.rendu = '';
		this.sens = 1;
		this.afficher();
	},
	htmlNouveau() {
		const titres = ['', 'La cible', 'Le contrat', 'Confirmer'];
		let prog = '';
		for (let i = 1; i <= 3; i++) prog += '<i class="' + (i < this.etape ? 'fait' : (i === this.etape ? 'ici' : '')) + '"></i>';
		let html = '<button class="kc-retour" data-a="kc-etape-retour">' + KC_ICO.chevronG + (this.etape === 1 ? 'Contrats' : 'Retour') + '</button>' +
			'<div class="kc-progres" aria-label="Étape ' + this.etape + ' sur 3">' + prog + '</div><h1 class="kc-h1">' + titres[this.etape] + '</h1>';
		if (this.etape === 1) html += this.htmlCibles();
		else if (this.etape === 2) html += this.htmlContrat();
		else html += this.htmlRecap();
		return html;
	},
	boutonEtape() {
		if (this.etape === 3) {
			const manque = this.totalBrouillon() > this.argent();
			return '<button class="kc-bouton" id="kc-suivant" data-a="kc-commander"' + (manque || this.envoi ? ' disabled' : '') + '>' +
				(this.envoi ? 'Envoi…' : 'Sceller le contrat') + '</button>';
		}
		return '<button class="kc-bouton ivoire" id="kc-suivant" data-a="kc-suivant"' + (this.etapeValide() ? '' : ' disabled') + '>Continuer</button>';
	},
	etapeValide() {
		const b = this.b, r = this.regles();
		if (!b) return false;
		if (this.etape === 1) return !!b.cible;
		if (this.etape === 2) {
			if (!b.description.trim() || (Number(b.mise) || 0) < r.miseMin) return false;
			return b.ordre.every(id => (Number(b.conditions[id]) || 0) > 0);
		}
		return true;
	},
	majBouton() {
		const s = $('#kc-suivant', this.el);
		if (!s) return;
		if (this.etape === 3) {
			s.disabled = this.envoi || this.totalBrouillon() > this.argent();
			s.textContent = this.envoi ? 'Envoi…' : 'Sceller le contrat';
		} else s.disabled = !this.etapeValide();
	},
	metier(c) {
		return '<span class="kc-metier"><i style="background:' + kcLisible(c.couleur) + '"></i>' + h(c.metier || 'Citoyen') + '</span>';
	},
	// étape 1 : la cible
	htmlCibles() {
		return '<div class="kc-defile kc-corps defile" style="bottom:0;padding-bottom:40px"><label class="kc-cherche">' + KC_ICO.loupe +
			'<input id="kc-cherche" type="text" placeholder="Nom ou métier" autocomplete="off" spellcheck="false" maxlength="40"></label>' +
			'<div id="kc-cibles"></div></div>';
	},
	majCibles() {
		const zone = $('#kc-cibles', this.el);
		if (!zone) return;
		const b = this.b;
		const q = b.recherche.trim().toLowerCase();
		const toutes = this.cibles();
		// la cible choisie suit sa mise à jour (métier changé) ; partie de la ville, elle reste choisie jusqu'à l'envoi
		if (b.cible) {
			const neuve = toutes.filter(c => Number(c.id) === Number(b.cible.id))[0];
			if (neuve) b.cible = neuve;
		}
		const l = toutes.filter(c => !q || (String(c.nom) + ' ' + String(c.metier || '')).toLowerCase().indexOf(q) >= 0)
			.sort((x, y) => String(x.nom).localeCompare(String(y.nom), 'fr'));
		let html = '';
		if (!toutes.length) {
			html = '<div class="kc-rien"><b>Personne à viser</b>Nouveaux venus, staff en service et absents sont protégés.</div>';
		} else if (!l.length) {
			html = '<div class="kc-rien">Personne pour « ' + h(b.recherche.trim()) + ' ».</div>';
		} else {
			html = '<div class="kc-compte-cibles">' + (q ? l.length + ' sur ' + toutes.length : toutes.length + ' en ville') +
				(l.length > KC_CIBLES_MAX ? ', affine la recherche' : '') + '</div>' +
				l.slice(0, KC_CIBLES_MAX).map(c => '<button class="kc-cible" data-a="kc-cible" data-v="' + h(c.id) + '">' + this.photo(c, 'p40') +
					'<span class="kc-cible-texte"><span class="kc-cible-nom">' + h(c.nom) + '</span>' + this.metier(c) + '</span>' + KC_ICO.chevronD + '</button>').join('');
		}
		if (zone.innerHTML !== html) zone.innerHTML = html;
		this.demanderPortraits();
	},
	// étape 2 : le contrat (description, mise, délai) ; le reste dans « Options »
	htmlContrat() {
		const b = this.b, r = this.regles(), t = r.textes;
		let html = '<div class="kc-defile kc-corps defile">' +
			'<div class="kc-cible" style="padding-top:0">' + this.photo(b.cible, 'p40 cible') + '<span class="kc-cible-texte"><span class="kc-cible-nom">' + h(b.cible.nom) + '</span>' +
			this.metier(b.cible) + '</span></div>' +
			this.champ('description', 'Description', 'Son allure, où la trouver.', '', t.description) +
			'<div class="kc-champ-bloc" style="padding-top:16px"><div class="kc-lab"><label for="kc-mise">Mise</label><span class="kc-compte">min. ' + kcArgent(r.miseMin) + '</span></div>' +
			'<div class="kc-mise-ligne"><input class="kc-mise" id="kc-mise" type="text" inputmode="numeric" maxlength="13" autocomplete="off" spellcheck="false" placeholder="0">' +
			'<span class="kc-devise">$</span><span class="kc-miroir" id="kc-miroir"></span><button class="kc-effacer" id="kc-effacer" data-a="kc-plus" data-v="0" aria-label="Effacer la mise">' + KC_ICO.croix + '</button></div>' +
			'<div class="kc-puces">' + [10000, 50000, 100000].map(v => '<button class="kc-puce or" data-a="kc-plus" data-v="' + v + '">+' + kcEspaces(String(v)) + '</button>').join('') + '</div>' +
			'<div class="kc-lab" style="margin-top:12px"><span class="kc-compte" id="kc-mise-aide"></span></div></div>' +
			'<div class="kc-bloc-titre"><span>Délai</span><span class="kc-compte">dès qu\'il accepte</span></div><div class="kc-segments">' +
			r.delais.map(d => '<button class="' + (Number(b.delai) === d ? 'actif' : '') + '" data-a="kc-delai" data-v="' + d + '">' + d + KC_NBSP + 'h</button>').join('') + '</div>' +
			'<button class="kc-options' + (this.options ? ' ouvert' : '') + '" data-a="kc-options"><span class="kc-col"><span class="kc-options-titre">Options</span>' +
			'<span class="kc-options-resume' + (this.resumeOptions() ? ' mis' : '') + '">' + h(this.resumeOptions() || 'Raison, conditions, tueur, anonymat') + '</span></span>' + KC_ICO.chevronD + '</button>';
		if (this.options) html += '<div class="kc-options-bloc" id="kc-options-bloc">' + this.htmlOptions() + '</div>';
		return html + '</div>' + this.boutonEtape();
	},
	champ(id, label, place, classe, max) {
		const ligne = classe === 'ligne serif';
		return '<div class="kc-champ-bloc"><div class="kc-lab"><label for="kc-' + id + '">' + label + '</label><span class="kc-compte" id="kc-n-' + id + '"></span></div>' +
			(ligne
				? '<input class="kc-champ serif" id="kc-' + id + '" data-kc-champ="' + id + '" type="text" maxlength="' + max + '" autocomplete="off" spellcheck="false" placeholder="' + h(place) + '">'
				: '<textarea class="kc-zone ' + classe + '" id="kc-' + id + '" data-kc-champ="' + id + '" maxlength="' + max + '" spellcheck="false" placeholder="' + h(place) + '"></textarea>') + '</div>';
	},
	resumeOptions() {
		const b = this.b;
		if (!b) return '';
		const l = [];
		if (b.raison.trim() || b.infos.trim()) l.push('dossier détaillé');
		if (b.message.trim()) l.push('message');
		if (b.ordre.length) l.push(b.ordre.length + ' condition' + (b.ordre.length > 1 ? 's' : ''));
		if (b.tueur) l.push(b.tueur);
		if (b.anonyme) l.push('anonyme');
		return l.join(', ');
	},
	// une condition grisée parce que son contraire est coché (KC_EXCLUES) : son aide dit pourquoi
	exclue(id) {
		const b = this.b, x = KC_EXCLUES[id];
		return !!(b && x && b.ordre.indexOf(id) < 0 && b.ordre.indexOf(x) >= 0);
	},
	aideCondition(c) {
		if (this.exclue(c.id)) {
			const x = KC_EXCLUES[c.id], autre = this.regles().conditions.filter(y => y.id === x)[0];
			return 'Pas avec «' + KC_NBSP + String(autre && autre.nom || x) + KC_NBSP + '».';
		}
		return c.aide ? kcInsecable(String(c.aide)) : '';
	},
	htmlBonus(id) {
		return '<div class="kc-bonus"><label for="kc-bonus-' + h(id) + '">Bonus</label><input id="kc-bonus-' + h(id) + '" data-kc-bonus="' + h(id) +
			'" type="text" inputmode="numeric" maxlength="13" autocomplete="off" spellcheck="false" placeholder="25' + KC_NBSP + '000"><em>$</em></div>';
	},
	htmlOptions() {
		const b = this.b, r = this.regles(), t = r.textes;
		const pleines = b.ordre.length >= r.conditionsMax;
		let html = this.champ('raison', 'Raison', 'Pourquoi elle doit disparaître.', 'basse', t.raison) +
			this.champ('infos', 'Infos précises', 'Lieux, voiture, horaires, gardes…', 'basse', t.infos) +
			this.champ('message', 'Message à la cible', 'Lu sur la carte de visite.', 'ligne serif', t.message);
		if (r.conditions.length && r.conditionsMax > 0) {
			html += '<div class="kc-bloc-titre" style="margin-bottom:8px"><span>Conditions avec bonus</span><span class="kc-compte" id="kc-cond-nb">' + b.ordre.length + ' sur ' + r.conditionsMax + '</span></div>' +
				r.conditions.map(c => {
					const on = b.ordre.indexOf(c.id) >= 0;
					const off = !on && (pleines || this.exclue(c.id));
					return '<div class="kc-cond' + (off ? ' off' : '') + '"><div class="kc-cond-texte"><span class="kc-cond-nom">' + h(c.nom || c.id) + '</span>' +
						'<span class="kc-cond-aide">' + h(this.aideCondition(c)) + '</span></div>' +
						'<button class="kc-inter' + (on ? ' on' : '') + '" data-a="kc-condition" data-v="' + h(c.id) + '"' + (off ? ' disabled' : '') +
						' aria-label="' + h(c.nom || c.id) + '"><span></span></button></div>' + (on ? this.htmlBonus(c.id) : '');
				}).join('');
		}
		html += '<div class="kc-bloc-titre" style="margin-bottom:4px"><span>Tueur</span></div><div id="kc-tueurs"></div>' +
			'<div class="kc-cond" style="margin-top:8px"><div class="kc-cond-texte"><span class="kc-cond-nom">Rester anonyme</span><span class="kc-cond-aide">Le tueur ne verra pas ton nom.</span></div>' +
			'<button class="kc-inter' + (b.anonyme ? ' on' : '') + '" data-a="kc-anonyme" aria-label="Rester anonyme"><span></span></button></div>';
		return html;
	},
	// la case de la mise a la largeur du nombre : le « $ » le suit
	largeurMise() {
		const m = $('#kc-mise', this.el);
		if (!m) return;
		const r = $('#kc-miroir', this.el);
		if (r) {
			r.textContent = m.value || m.placeholder || '0';
			m.style.width = Math.ceil(r.offsetWidth + 4) + 'px';
		}
		const e = $('#kc-effacer', this.el);
		if (e) e.hidden = !m.value;
	},
	majMise() {
		this.largeurMise();
		const a = $('#kc-mise-aide', this.el);
		if (!a || !this.b) return;
		const r = this.regles();
		const m = Number(this.b.mise) || 0;
		const rouge = (m > 0 && m < r.miseMin) || m > this.argent();
		let t;
		if (m > 0 && m < r.miseMin) t = 'Encore ' + kcArgent(r.miseMin - m) + ' pour le minimum';
		else if (m > this.argent()) t = 'Tu n\'as que ' + kcArgent(this.argent()) + ' en poche';
		else t = 'En poche' + KC_NBSP + ': ' + kcArgent(this.argent()) + '. Sans plafond.';
		if (a.textContent !== t) a.textContent = t;
		a.classList.toggle('bord', rouge);
	},
	majTueurs() {
		const zone = $('#kc-tueurs', this.el);
		if (!zone || !this.b) return;
		const b = this.b;
		const ts = this.tueurs().sort((x, y) => (y.libre === true) - (x.libre === true) || (Number(y.reussis) || 0) - (Number(x.reussis) || 0));
		if (b.tueur && !ts.some(t => t.code === b.tueur)) b.tueur = '';
		let html = '<button class="kc-choix' + (b.tueur ? '' : ' actif') + '" data-a="kc-tueur" data-v=""><span class="kc-radio"></span>' +
			'<span class="kc-choix-texte"><span class="kc-choix-nom grot">Tous les tueurs en service</span><span class="kc-choix-sous">' +
			(ts.length ? 'Le premier qui accepte' : 'Personne en service, il attend 2' + KC_NBSP + 'h') + '</span></span></button>';
		html += ts.map(t => {
			const et = Number(t.etoiles) || 0;
			return '<button class="kc-choix' + (b.tueur === t.code ? ' actif' : '') + '" data-a="kc-tueur" data-v="' + h(t.code) + '"><span class="kc-radio"></span>' +
				'<span class="kc-choix-texte"><span class="kc-choix-nom">' + h(t.code) + '</span><span class="kc-choix-sous">' + h(t.grade || 'Inconnu') +
				(et > 0 ? ' · ' + kcUneEtoile(11) + ' ' + kcVirgule(et) : '') + '</span></span>' +
				'<span class="kc-libre' + (t.libre === false ? ' non' : '') + '">' + (t.libre === false ? 'occupé' : 'libre') + '</span></button>';
		}).join('');
		if (zone.innerHTML !== html) zone.innerHTML = html;
	},
	// étape 3 : la fiche à sceller
	totalBrouillon() {
		const b = this.b;
		if (!b) return 0;
		return (Number(b.mise) || 0) + b.ordre.reduce((s, id) => s + (Number(b.conditions[id]) || 0), 0);
	},
	htmlRecap() {
		const b = this.b, r = this.regles();
		const noms = {};
		r.conditions.forEach(c => { noms[c.id] = c.nom || c.id; });
		const meta = [h(b.delai) + KC_NBSP + 'h pour l\'exécuter', b.tueur ? 'pour ' + h(b.tueur) : 'tous les tueurs'];
		if (b.anonyme) meta.push('anonyme');
		// au-delà de 12 caractères (100 000 000 $), le total passe dans la taille .long : sinon le feuillet le coupe
		const total = kcArgent(this.totalBrouillon());
		return '<div class="kc-defile kc-corps defile"><div class="kc-feuillet" id="kc-feuillet">' + KC_SCEAU +
			'<div class="kc-feuillet-haut">' + this.photo(b.cible, 'p72 cible') + '<div class="kc-feuillet-id"><span class="kc-feuillet-nom">' + h(b.cible.nom) + '</span>' +
			this.metier(b.cible) + '<span class="kc-feuillet-meta">' + meta.join('<br>') + '</span></div></div>' +
			'<div class="kc-extrait">' + h(b.description.trim()) + '</div>' +
			(b.ordre.length ? '<div class="kc-lignes"><div class="kc-lr"><span>Mise</span><b class="or">' + kcArgent(b.mise) + '</b></div>' +
				b.ordre.map(id => '<div class="kc-lr"><span>Bonus, ' + h(String(noms[id] || id).toLowerCase()) + '</span><b class="or">' + kcArgent(b.conditions[id]) + '</b></div>').join('') + '</div>' : '') +
			'<div class="kc-total" style="margin-top:16px"><div class="kc-total-lab">Débité à l\'envoi</div><div class="kc-total-val' + (total.length > 12 ? ' long' : '') + '">' + total + '</div>' +
			'<div class="kc-poche" id="kc-poche"></div></div></div>' +
			'<div class="kc-texte kc-note">Rendu si personne ne l\'accepte en 2' + KC_NBSP + 'h<br>ou si le délai passe.</div>' +
			'</div>' + this.boutonEtape();
	},
	majRecap() {
		const p = $('#kc-poche', this.el);
		if (p) {
			const reste = this.argent() - this.totalBrouillon();
			const t = reste < 0 ? 'Il te manque ' + kcArgent(-reste) + '.' : 'Il te restera ' + kcArgent(reste) + '.';
			if (p.textContent !== t) p.textContent = t;
			p.classList.toggle('manque', reste < 0);
		}
		this.majBouton();
	},
	// les champs gardent leur texte dans le brouillon : l'écran peut être refait sans rien perdre
	brancher() {
		if (this.ecran === 'nouveau' && this.b) {
			const b = this.b;
			if (this.etape === 1) {
				const q = $('#kc-cherche', this.el);
				if (q) {
					q.value = b.recherche;
					q.addEventListener('input', () => { b.recherche = q.value; this.majCibles(); });
					q.addEventListener('keydown', e => { if (e.key === 'Enter') { e.preventDefault(); q.blur(); } });
				}
				this.majCibles();
			} else if (this.etape === 2) {
				this.brancherChamps(this.el);
				const m = $('#kc-mise', this.el);
				if (m) {
					m.value = kcEspaces(b.mise);
					m.addEventListener('input', () => {
						b.mise = kcChiffres(m.value);
						m.value = kcEspaces(b.mise);
						m.setSelectionRange(m.value.length, m.value.length);
						this.majMise();
						this.majBouton();
					});
					m.addEventListener('keydown', e => { if (e.key === 'Enter') { e.preventDefault(); m.blur(); } });
				}
				this.majMise();
				this.majTueurs();
			} else if (this.etape === 3) {
				this.majRecap();
			}
			this.majBouton();
		} else if (this.ecran === 'fil') {
			const z = $('#kc-texte', this.el), env = $('#kc-envoyer', this.el);
			if (z) {
				z.maxLength = this.regles().textes.chat;
				const maj = () => { if (env) env.disabled = !z.value.trim(); };
				z.addEventListener('input', maj);
				z.addEventListener('keydown', e => { if (e.key === 'Enter') { e.preventDefault(); this.envoyerMessage(); } });
				maj();
			}
			this.majBulles();
		}
	},
	// les champs de texte et les bonus d'une zone : l'étape entière, ou le bloc des options ouvert sur place
	brancherChamps(zone) {
		const b = this.b, t = this.regles().textes;
		$$('[data-kc-champ]', zone).forEach(z => {
			const k = z.dataset.kcChamp;
			const max = t[k] || 600;
			z.value = b[k] || '';
			const compte = () => {
				const n = z.value.length, c = $('#kc-n-' + k, this.el);
				if (c) { c.textContent = n >= max * 0.7 ? n + ' / ' + max : ''; c.classList.toggle('bord', n >= max * 0.9); }
			};
			z.addEventListener('input', () => {
				if (z.value.length > max) z.value = z.value.slice(0, max);
				if (k === 'message' && /[\r\n]/.test(z.value)) z.value = z.value.replace(/[\r\n]+/g, ' ');
				b[k] = z.value;
				compte();
				this.majBouton();
				this.majResume();
			});
			if (z.tagName === 'INPUT') z.addEventListener('keydown', e => { if (e.key === 'Enter') { e.preventDefault(); z.blur(); } });
			compte();
		});
		$$('[data-kc-bonus]', zone).forEach(z => this.brancherBonus(z));
	},
	brancherBonus(z) {
		const b = this.b, id = z.dataset.kcBonus;
		z.value = kcEspaces(b.conditions[id] || '');
		z.addEventListener('input', () => {
			b.conditions[id] = kcChiffres(z.value);
			z.value = kcEspaces(b.conditions[id]);
			z.setSelectionRange(z.value.length, z.value.length);
			this.majBouton();
		});
		z.addEventListener('keydown', e => { if (e.key === 'Enter') { e.preventDefault(); z.blur(); } });
	},
	majResume() {
		const res = $('.kc-options-resume', this.el);
		if (!res) return;
		const x = this.resumeOptions(), t = x || 'Raison, conditions, tueur, anonymat';
		if (res.textContent !== t) res.textContent = t;
		res.classList.toggle('mis', !!x);
	},
	// Options et conditions changent sur place (06/12/2026) : refaire l'étape faisait naître l'interrupteur déjà
	// basculé (sa glissière ne jouait jamais) et sautait le chevron. Seuls le bloc des options et la rangée du bonus
	// entrent ou sortent ; le reste se met à jour sans être refait.
	basculerOptions(bouton) {
		this.options = !this.options;
		bouton.classList.toggle('ouvert', this.options);
		const bloc = $('#kc-options-bloc', this.el);
		if (this.options && !bloc) {
			bouton.insertAdjacentHTML('afterend', '<div class="kc-options-bloc entre" id="kc-options-bloc">' + this.htmlOptions() + '</div>');
			const neuf = $('#kc-options-bloc', this.el);
			if (neuf) this.brancherChamps(neuf);
			this.majTueurs();
		} else if (!this.options && bloc) bloc.parentNode.removeChild(bloc);
		this.rendu = this.cle();
	},
	basculerCondition(id) {
		const inter = $$('[data-a="kc-condition"]', this.el).filter(x => x.dataset.v === id)[0];
		const ligne = inter && inter.closest('.kc-cond');
		if (!ligne) return this.refaireEtape();
		const on = this.b.ordre.indexOf(id) >= 0;
		const apres = ligne.nextElementSibling;
		const bonus = apres && apres.classList.contains('kc-bonus') ? apres : null;
		if (on && !bonus) {
			ligne.insertAdjacentHTML('afterend', this.htmlBonus(id));
			const neuf = ligne.nextElementSibling;
			neuf.classList.add('entre');
			const z = $('[data-kc-bonus]', neuf);
			if (z) { this.brancherBonus(z); setTimeout(() => viser(z), 60); }
		} else if (!on && bonus) bonus.parentNode.removeChild(bonus);
		this.majConditions();
		this.majResume();
		this.majBouton();
	},
	// l'état de chaque interrupteur : basculé, grisé (au maximum, ou son contraire coché), son aide, et « x sur 2 »
	majConditions() {
		const b = this.b, r = this.regles();
		if (!b) return;
		const pleines = b.ordre.length >= r.conditionsMax;
		$$('[data-a="kc-condition"]', this.el).forEach(inter => {
			const id = inter.dataset.v;
			const c = r.conditions.filter(x => x.id === id)[0];
			const on = b.ordre.indexOf(id) >= 0;
			const off = !on && (pleines || this.exclue(id));
			inter.classList.toggle('on', on);
			inter.disabled = off;
			const ligne = inter.closest('.kc-cond');
			if (!ligne) return;
			ligne.classList.toggle('off', off);
			const aide = $('.kc-cond-aide', ligne), t = c ? this.aideCondition(c) : '';
			if (aide && aide.textContent !== t) aide.textContent = t;
		});
		const nb = $('#kc-cond-nb', this.el);
		if (nb) nb.textContent = b.ordre.length + ' sur ' + r.conditionsMax;
	},
	// refait l'étape en gardant la position du défilement (filet, si l'écran n'a pas la forme attendue)
	refaireEtape() {
		const f = $('.kc-defile', this.el);
		const haut = f ? f.scrollTop : 0;
		this.rendu = '';
		this.afficher();
		const g = $('.kc-defile', this.el);
		if (g) { g.scrollTop = haut; g.classList.toggle('kc-haut', g.scrollTop > 2); }
	},
	suivant() {
		if (!this.etapeValide()) return;
		son('clic');
		this.etape = Math.min(3, this.etape + 1);
		this.rendu = '';
		this.sens = 1;
		this.afficher();
	},
	precedent() {
		son('clic');
		if (this.etape <= 1) { this.ecran = 'liste'; this.b = null; }
		else this.etape--;
		this.rendu = '';
		this.sens = -1;
		this.afficher();
	},
	commander() {
		const b = this.b;
		if (!b || !b.cible || this.envoi) return;
		if (this.totalBrouillon() > this.argent()) return;
		son('clic');
		this.envoi = true;
		this.majBouton();
		const args = {
			cible: Number(b.cible.id), description: b.description.trim(), raison: b.raison.trim(), infos: b.infos.trim(), message: b.message.trim(),
			mise: Number(b.mise) || 0, delai: Number(b.delai) || 3, anonyme: !!b.anonyme,
			conditions: b.ordre.map(id => ({ id: id, bonus: Number(b.conditions[id]) || 0 }))
		};
		if (b.tueur) args.tueur = b.tueur;
		this.demande('commander', args, (ok, r) => {
			if (!ok) {
				this.envoi = false;
				// le brouillon reste ; ce qu'une poussée a changé pendant l'envoi (l'argent relu après le refus)
				// s'affiche maintenant
				if (vueActive === 'contrats' && this.ecran === 'nouveau') { this.majPartielle(); this.alerte(r); }
				return;
			}
			const al = $('#kc-alerte', this.el);
			if (al) al.classList.remove('visible');
			// la fiche se scelle, puis on passe au contrat (sceau d'une demi-seconde, jamais en boucle) ; le son part
			// quand le sceau touche la fiche (sa courbe y arrive à 0,28 s)
			const f = $('#kc-feuillet', this.el);
			if (f) {
				f.classList.add('scelle');
				setTimeout(() => { if (vueActive === 'contrats' && f.isConnected) kcSon('sceau', 120); }, 280);
			}
			const bt = $('#kc-suivant', this.el);
			if (bt) bt.textContent = 'Contrat scellé';
			const id = r && r.id != null ? Number(r.id) : null;
			this.attendreId = id;
			setTimeout(() => {
				this.envoi = false;
				if (id != null && this.contrat(id)) { this.id = id; this.ecran = 'fiche'; this.attendreId = null; this.sens = 1; }
				else if (id == null) { this.ecran = 'liste'; this.attendreId = null; this.sens = -1; }
				this.b = null;
				if (this.ecran === 'nouveau') { this.ecran = 'liste'; this.sens = -1; }
				this.rendu = '';
				this.demander(true);
				if (vueActive === 'contrats') this.afficher();
			}, 1200);
		});
	},

	//---------------------------------------------------------------------------------------------- 3. la fiche
	ouvrir(id) {
		const c = this.contrat(id);
		if (!c) return;
		son('clic');
		this.id = Number(c.id);
		this.ecran = 'fiche';
		this.rendu = '';
		this.sens = 1;
		this.afficher();
	},
	versListe() {
		son('clic');
		this.ecran = 'liste';
		this.id = null;
		this.rendu = '';
		this.sens = -1;
		this.afficher();
	},
	htmlFiche(c) {
		const cible = c.cible || {};
		const t = c.tueur || null;
		const lg = String(cible.nom || '').length;
		const taille = lg > 26 ? ' style="font-size:25px;line-height:28px"' : (lg > 16 ? ' style="font-size:29px;line-height:31px"' : '');
		const legende = 'N°' + KC_NBSP + h(c.id) + (typeof c.cree === 'number' ? ' · ' + h(heureListe(c.cree - this.decalage)) : '');
		let sous = '';
		if (t && t.code) sous = h(t.code) + (t.grade ? ', ' + h(String(t.grade).toLowerCase()) : '') + (Number(t.etoiles) > 0 ? ' · ' + kcUneEtoile(11) + ' ' + kcVirgule(t.etoiles) : '');
		// le héros (06/12/2026) : le nom en haut du portrait, la seule puce d'état sur son bord bas, la ligne du tueur sur
		// celle de la légende (la place reste gardée sans tueur, pour que la puce ne bouge pas)
		let html = '<button class="kc-retour" data-a="kc-liste">' + KC_ICO.chevronG + 'Contrats</button>' +
			'<div class="kc-defile kc-fiche-corps defile"><div class="kc-heros"><div>' + this.photo(cible, 'p112' + (this.enCours(c) ? ' cible' : ''), !this.enCours(c)) +
			'<div class="kc-legende">' + legende + '</div></div><div class="kc-heros-texte"><div class="kc-heros-nom"' + taille + '>' + h(cible.nom || 'Cible') + '</div>' +
			'<div class="kc-heros-bas"><div class="kc-puces-etat">' + this.puces(c, true) + '</div><div class="kc-heros-sous">' + sous + '</div></div></div></div>' + this.htmlStatut(c);
		if (this.enCours(c) && (c.tueur || c.rdv)) html += this.htmlRdv(c);
		html += this.htmlMessages(c) + this.htmlDossierFiche(c);
		// l'annulation, toujours à la même place : en dernier, en rouge, sans cadre. Seuls un contrat ouvert et une offre
		// en attente s'annulent (le serveur refuse les autres)
		if (c.etat === 'ouvert' || c.etat === 'offre') html += '<button class="kc-btn kc-annuler-bas" data-a="kc-annuler">Annuler le contrat</button>';
		return html + '</div>';
	},
	htmlStatut(c) {
		const t = c.tueur || null;
		const qui = t && t.code ? h(t.code) : 'Le tueur';
		let html = '<div class="kc-bloc">';
		if (c.etat === 'ouvert') {
			html += '<div class="kc-bloc-lab">Expire dans</div><div class="kc-chrono" data-kc-reste="' + h(c.id) + '" data-kc-forme="chrono"></div>' +
				'<div class="kc-texte">Annulé avant, <b class="or">' + kcArgent(this.total(c)) + '</b> te reviennent.</div>';
		} else if (c.etat === 'offre' && c.offre) {
			const ecart = (Number(c.offre.montant) || 0) - (Number(c.mise) || 0);
			const manque = ecart > 0 && ecart > this.argent();
			html += '<div class="kc-bloc-lab">' + qui + ' demande</div><div class="kc-somme-g">' + kcArgent(c.offre.montant) + '</div>' +
				'<div class="kc-texte">' + (ecart > 0 ? 'Tu paies <b class="or">+' + kcArgent(ecart) + '</b>.' : (ecart < 0 ? 'On te rend <b class="or">' + kcArgent(-ecart) + '</b>.' : 'Même prix.')) +
				(manque ? ' Il te manque ' + kcArgent(ecart - this.argent()) + '.' : '') + '</div>' +
				'<div class="kc-btns"><button class="kc-btn" data-a="kc-offre" data-v="0">Refuser</button>' +
				'<button class="kc-btn or" data-a="kc-offre" data-v="1"' + (manque ? ' disabled' : '') + '>Accepter</button></div>';
		} else if (c.etat === 'accepte') {
			const fin = this.fin(c);
			html += '<div class="kc-bloc-lab">Temps restant</div><div class="kc-chrono" data-kc-reste="' + h(c.id) + '" data-kc-forme="chrono"></div>' +
				'<div class="kc-texte">' + (fin ? 'Jusqu\'à ' + h(hm(fin - this.decalage)) + '. ' : '') + 'Payé à la mort de la cible.</div>';
		} else if (c.etat === 'execute') {
			const r = c.resultat || {};
			html += '<div class="kc-bloc-lab">Note du contrat</div><div style="margin-top:12px">' + kcEtoiles(r.etoiles, 20) + '</div>' +
				'<div class="kc-texte">' + (typeof r.t === 'number' ? h(heureListe(r.t - this.decalage)) + ', ' + h(hm(r.t - this.decalage)) : '') +
				(Number(r.distance) > 0 ? ' · tir à ' + Math.round(Number(r.distance)) + KC_NBSP + 'm' : '') + '</div>';
		} else if (c.etat === 'expire') {
			// accepté ou non, la mise et les bonus sont rendus (KvnTueur.Clore) : le montant se dit dans les deux cas
			html += '<div class="kc-bloc-lab">Expiré</div><div class="kc-texte">' + (c.accepte ? 'Délai passé sans exécution.' : 'Personne ne l\'a pris.') +
				' <b class="or">' + kcArgent(this.total(c)) + '</b> rendus.</div>';
		} else if (c.etat === 'annule') {
			html += '<div class="kc-bloc-lab">Annulé</div><div class="kc-texte"><b class="or">' + kcArgent(this.total(c)) + '</b> rendus.</div>';
		} else {
			html += '<div class="kc-bloc-lab">Terminé</div>';
		}
		return html + '</div>';
	},
	htmlRdv(c) {
		const r = c.rdv;
		const actif = this.enCours(c) && c.tueur;
		// pas encore de rendez-vous : une rangée comme Messages, l'autre porte vers un sous-écran (06/12/2026) ; les
		// paires de boutons restent aux décisions
		if (!r) {
			return actif ? '<button class="kc-ligne-msg" data-a="kc-rdv-feuille"><span class="kc-col"><span class="kc-col-titre">Rendez-vous</span>' +
				'<span class="kc-apercu">Proposer un lieu</span></span>' + KC_ICO.chevronD + '</button>' : '';
		}
		let html = '<div class="kc-bloc"><div class="kc-bloc-lab">' +
			(r.statut === 'propose' ? (r.de === 'lui' ? 'Il propose un rendez-vous' : 'Tu proposes') : (r.statut === 'accepte' ? 'Rendez-vous convenu' : 'Rendez-vous refusé')) + '</div>';
		const quand = typeof r.heure === 'number' ? h(hm(r.heure - this.decalage)) + ', <span data-kc-dans="' + r.heure + '"></span>' : '';
		html += '<div class="kc-lieu-g">' + h(r.nom || 'Lieu') + '</div><div class="kc-texte kc-tnum" style="margin-top:4px">' + quand + '</div>';
		if (r.statut === 'propose' && r.de === 'lui') {
			html += actif ? '<div class="kc-btns"><button class="kc-btn" data-a="kc-rdv-rep" data-v="0">Refuser</button><button class="kc-btn glacier" data-a="kc-rdv-rep" data-v="1">Accepter</button></div>' : '';
		} else if (r.statut === 'propose') {
			html += actif ? '<div class="kc-btns"><button class="kc-btn" data-a="kc-rdv-feuille">Changer</button><button class="kc-btn" data-a="kc-rdv-aller">Y aller</button></div>' : '';
		} else if (r.statut === 'accepte') {
			html += actif ? '<div class="kc-btns"><button class="kc-btn" data-a="kc-rdv-feuille">Changer</button><button class="kc-btn glacier" data-a="kc-rdv-aller">Y aller</button></div>' : '';
		} else {
			html += actif ? '<div class="kc-btns"><button class="kc-btn" data-a="kc-rdv-feuille">Autre lieu</button></div>' : '';
		}
		return html + '</div>';
	},
	htmlMessages(c) {
		const msgs = liste(c.messages).filter(m => m && (m.texte || m.rdv));
		const nl = Number(c.nonLus) || 0;
		if (!msgs.length && (!c.tueur || !this.enCours(c))) return '';
		const m = msgs[msgs.length - 1];
		const apercu = m ? (m.de === 'moi' ? 'Toi' + KC_NBSP + ': ' : '') + (m.rdv && !m.texte ? 'Rendez-vous, ' + (m.rdv.nom || '') : String(m.texte || '')) : 'Écris au tueur.';
		return '<button class="kc-ligne-msg" data-a="kc-fil"><span class="kc-col"><span class="kc-col-titre">Messages</span>' +
			'<span class="kc-apercu">' + h(apercu) + '</span></span>' + (nl ? kcPuce(String(nl), 'glacier') : '') + KC_ICO.chevronD + '</button>';
	},
	htmlDossierFiche(c) {
		const noms = {};
		this.regles().conditions.forEach(x => { noms[x.id] = x.nom || x.id; });
		const conds = liste(c.conditions).filter(x => x && x.id);
		let html = '<div class="kc-dl"><div class="kc-lr"><span>Mise</span><b class="or">' + kcArgent(c.mise) + '</b></div>' +
			conds.map(x => {
				const res = x.tenue === true ? '<span class="kc-tenue oui">tenue</span>' : (x.tenue === false ? '<span class="kc-tenue non">manquée</span>' : '');
				return '<div class="kc-lr"><span>Bonus, ' + h(String(noms[x.id] || x.id).toLowerCase()) + '</span><b class="or">' + res + kcArgent(x.bonus) + '</b></div>';
			}).join('') +
			// en secondes, comme dans la fête « Contrat accepté »
			'<div class="kc-lr"><span>Délai</span><b>' + (Number(c.delai) > 0 ? kcDuree(Number(c.delai)) : '?') + '</b></div>' +
			(c.anonyme ? '<div class="kc-lr"><span>Ton nom</span><b>caché</b></div>' : '');
		const bloc = (titre, texte, mot) => texte ? '<div class="kc-dt">' + titre + '</div><div class="kc-dd' + (mot ? ' mot' : '') + '">' + h(texte) + '</div>' : '';
		html += bloc('Description', c.description) + bloc('Raison', c.raison) + bloc('Infos précises', c.infos) + bloc('Message à la cible', c.message, true);
		return html + '</div>';
	},
	repondreOffre(accepter) {
		const c = this.contrat(this.id);
		if (!c || c.etat !== 'offre') return;
		son('clic');
		$$('[data-a="kc-offre"]', this.el).forEach(x => { x.disabled = true; });
		this.demande('offre', { id: Number(c.id), accepter: !!accepter }, (ok, r) => {
			if (!ok) { this.rendu = ''; if (vueActive === 'contrats') { this.afficher(); this.alerte(r); } }
		});
	},
	annuler() {
		const c = this.contrat(this.id);
		if (!c) return;
		son('clic');
		Feuille.ouvrir('<div class="kc-f"><span class="kc-f-titre">Annuler le contrat' + KC_NBSP + '?</span>' +
			'<span class="kc-f-texte">' + kcArgent(this.total(c)) + ' reviennent dans ta poche.</span>' +
			'<div class="kc-btns"><button class="kc-btn" data-a="feuille-fermer">Garder</button><button class="kc-btn rouge" data-a="kc-annuler-oui">Annuler</button></div></div>');
		this.sombre();
	},
	annulerOui() {
		const c = this.contrat(this.id);
		Feuille.fermer();
		if (!c) return;
		// annulé d'ici : pas de fête « Mise rendue » (la feuille vient de le dire) ; le drapeau tombe si le serveur refuse
		const id = String(c.id);
		this.annulesIci[id] = true;
		this.demande('annuler', { id: Number(c.id) }, (ok, r) => {
			if (ok) return;
			delete this.annulesIci[id];
			if (vueActive === 'contrats') this.alerte(r);
		});
	},
	sombre() { const f = $('#feuille-carte'); if (f) f.classList.add('kc-sombre'); },

	//---------------------------------------------------------------------------------------------- rendez-vous
	rdvFeuille() {
		const c = this.contrat(this.id);
		if (!c) return;
		son('clic');
		this.choixRdv = { lieu: null, dans: 15 };
		this.rendreRdvFeuille();
	},
	rendreRdvFeuille() {
		const ch = this.choixRdv;
		const lieux = liste(E.lieux).filter(l => l && typeof l.x === 'number' && typeof l.y === 'number' && l.nom)
			.map(l => ({ l: l, d: distanceA(l.x, l.y) }))
			.sort((a, b) => (a.d == null ? 1e12 : a.d) - (b.d == null ? 1e12 : b.d));
		const html = '<div class="kc-f"><span class="kc-f-titre">Un rendez-vous</span>' +
			(lieux.length ? '<div class="kc-f-lieux defile">' + lieux.map(o => {
				const st = styleCategorie(o.l.categorie);
				return '<button class="kc-lieu' + (ch.lieu === String(o.l.id) ? ' actif' : '') + '" data-a="kc-rdv-lieu" data-v="' + h(o.l.id) + '">' +
					'<span class="kc-lieu-rond" style="background:' + st.couleur + '"></span><span class="kc-lieu-nom">' + h(o.l.nom) + '</span>' +
					'<span class="kc-lieu-dist">' + (o.d != null ? metres(o.d) : '') + '</span>' + KC_ICO.coche + '</button>';
			}).join('') + '</div>' : '<span class="kc-f-texte">Aucun lieu connu ici.</span>') +
			'<span class="kc-f-sous">Dans</span><div class="kc-puces">' +
			KC_DANS.map(m => '<button class="kc-puce' + (ch.dans === m ? ' actif' : '') + '" data-a="kc-rdv-dans" data-v="' + m + '">' +
				(m >= 60 ? (m / 60) + KC_NBSP + 'h' : m + KC_NBSP + 'min') + '</button>').join('') +
			'</div><div class="kc-btns"><button class="kc-btn" data-a="feuille-fermer">Fermer</button><button class="kc-btn glacier" data-a="kc-rdv-proposer"' +
			(ch.lieu ? '' : ' disabled') + '>Proposer</button></div></div>';
		const carte = $('#feuille-carte');
		const f = carte && $('.kc-f-lieux', carte);
		const haut = f ? f.scrollTop : 0;
		if (Feuille.ouverte && carte && $('.kc-f', carte)) carte.innerHTML = html;
		else Feuille.ouvrir(html);
		this.sombre();
		const g = carte && $('.kc-f-lieux', carte);
		if (g && haut) g.scrollTop = haut;
		// le lieu choisi reste à la vue
		const sel = g && $('.kc-lieu.actif', g);
		const y = sel ? sel.offsetTop - g.offsetTop : 0;
		if (sel && (y < g.scrollTop || y + sel.offsetHeight > g.scrollTop + g.clientHeight - 20)) g.scrollTop = y - 60;
	},
	rdvProposer() {
		const c = this.contrat(this.id), ch = this.choixRdv;
		if (!c || !ch || !ch.lieu) return;
		const l = liste(E.lieux).filter(x => x && String(x.id) === ch.lieu)[0];
		if (!l) return;
		son('clic');
		Feuille.fermer();
		this.demande('rdv', { id: Number(c.id), nom: String(l.nom), x: l.x, y: l.y, z: typeof l.z === 'number' ? l.z : 0, dans: ch.dans }, (ok, r) => {
			if (!ok && vueActive === 'contrats') this.alerte(r);
		});
	},
	rdvRepondre(accepter) {
		const c = this.contrat(this.id);
		if (!c || !this.rdvDeLui(c)) return;
		son('clic');
		$$('[data-a="kc-rdv-rep"]', this.el).forEach(x => { x.disabled = true; });
		this.demande('rdv_rep', { id: Number(c.id), accepter: !!accepter }, (ok, r) => {
			if (!ok) { this.rendu = ''; if (vueActive === 'contrats') { this.afficher(); this.alerte(r); } }
		});
	},
	rdvAller() {
		const c = this.contrat(this.id);
		const r = c && c.rdv;
		if (!r || typeof r.x !== 'number' || typeof r.y !== 'number') return;
		const nom = 'Rendez-vous · ' + String(r.nom || 'lieu');
		action('gps_destination', { x: r.x, y: r.y, z: typeof r.z === 'number' && r.z !== 0 ? r.z : undefined, nom: nom });
		E.gps = E.gps || {};
		E.gps.dest = { nom: nom, x: r.x, y: r.y };
		try { Ile.maj(); } catch (e) { /* île absente */ }
		this.alerte('Le GPS t\'y emmène.', true);
	},

	//---------------------------------------------------------------------------------------------- 4. le fil de messages
	ouvrirFil() {
		const c = this.contrat(this.id);
		if (!c) return;
		son('clic');
		this.ecran = 'fil';
		this.rendu = '';
		this.sens = 1;
		this.afficher();
		this.marquerLu(c);
	},
	marquerLu(c) {
		if (!(Number(c.nonLus) > 0)) return;
		c.nonLus = 0;
		this.demande('lu', { id: Number(c.id) }, null);
		try { Accueil.rendreIcones(); } catch (e) { /* accueil absent */ }
	},
	htmlFil(c) {
		const t = c.tueur || {};
		const ouvert = this.enCours(c) && !!c.tueur;
		return '<button class="kc-retour" data-a="kc-fil-retour">' + KC_ICO.chevronG + 'Contrat</button>' +
			'<div class="kc-fil-haut"><span class="kc-fil-nom">' + h(t.code || 'Le tueur') + '</span><span class="kc-fil-sous">' +
			h(c.cible && c.cible.nom ? 'contrat sur ' + c.cible.nom : (t.grade || '')) + '</span></div>' +
			'<div class="kc-bulles kc-defile defile" id="kc-bulles"></div>' +
			(ouvert ? '<label class="kc-saisie"><input id="kc-texte" type="text" placeholder="Message au tueur" autocomplete="off" spellcheck="false">' +
				'<button class="kc-envoyer" id="kc-envoyer" data-a="kc-envoyer" aria-label="Envoyer" disabled>' + KC_ICO.envoyer + '</button></label>'
				: '<div class="kc-ferme">' + (c.tueur ? 'Contrat clos.' : 'Personne n\'a encore pris le contrat.') + '</div>');
	},
	majBulles() {
		const zone = $('#kc-bulles', this.el);
		const c = this.contrat(this.id);
		if (!zone || !c) return;
		const msgs = liste(c.messages).filter(m => m && (m.texte || m.rdv)).concat((this.locaux[c.id] || []).map(m => ({ de: 'moi', t: m.t, texte: m.texte, attente: true })));
		let html = '', jour = '';
		msgs.forEach(m => {
			const t = typeof m.t === 'number' ? m.t - this.decalage : 0;
			if (t) {
				const j = jourRelatif(t);
				if (j !== jour) { jour = j; html += '<div class="kc-jour">' + h(j) + ', ' + h(hm(t)) + '</div>'; }
			}
			if (m.de === 'systeme') { html += '<div class="kc-sys">' + h(m.texte) + '</div>'; return; }
			if (m.rdv) {
				const r = m.rdv;
				const courant = c.rdv && c.rdv.heure === r.heure && c.rdv.nom === r.nom ? c.rdv : r;
				const statut = courant.statut === 'accepte' ? kcPuce('Convenu', 'menthe', true) : (courant.statut === 'refuse' ? kcPuce('Refusé', '') : kcPuce('Rendez-vous', 'glacier', true));
				html += '<div class="kc-carte-rdv">' + statut + '<div class="kc-lieu-g" style="margin-top:8px;font-size:24px;line-height:27px">' + h(r.nom || 'Lieu') + '</div>' +
					(typeof r.heure === 'number' ? '<div class="kc-texte kc-tnum" style="margin-top:4px">' + h(hm(r.heure - this.decalage)) + ', <span data-kc-dans="' + r.heure + '"></span></div>' : '') +
					(courant === c.rdv && this.rdvDeLui(c) && this.enCours(c) ? '<div class="kc-btns"><button class="kc-btn" data-a="kc-rdv-rep" data-v="0">Refuser</button>' +
						'<button class="kc-btn glacier" data-a="kc-rdv-rep" data-v="1">Accepter</button></div>' : '') + '</div>';
				if (!m.texte) return;
			}
			html += '<div class="kc-bulle ' + (m.de === 'moi' ? 'moi' : 'lui') + (m.attente ? ' attente' : '') + '">' + h(m.texte) + '</div>';
		});
		if (!msgs.length) html = '<div class="kc-sys">' + (c.tueur ? 'Aucun message.' : 'Personne n\'a encore pris le contrat.') + '</div>';
		if (zone.innerHTML !== html) {
			const enBas = zone.scrollHeight - zone.scrollTop - zone.clientHeight < 40 || !zone.dataset.vu;
			zone.innerHTML = html;
			zone.dataset.vu = '1';
			if (enBas) zone.scrollTop = zone.scrollHeight;
			zone.classList.toggle('kc-haut', zone.scrollTop > 2);
			this.majTemps();
		}
		if (vueActive === 'contrats' && Number(c.nonLus) > 0) this.marquerLu(c);
	},
	envoyerMessage() {
		const c = this.contrat(this.id);
		const z = $('#kc-texte', this.el);
		if (!c || !z) return;
		const texte = z.value.replace(/\s+/g, ' ').trim().slice(0, this.regles().textes.chat);
		if (!texte) return;
		z.value = '';
		const env = $('#kc-envoyer', this.el);
		if (env) env.disabled = true;
		son('envoi');
		const l = this.locaux[c.id] = this.locaux[c.id] || [];
		const m = { texte: texte, t: this.maint(), envoye: Date.now() };
		l.push(m);
		this.majBulles();
		this.demande('message', { id: Number(c.id), texte: texte }, (ok, r) => {
			if (ok) return;
			const i = l.indexOf(m);
			if (i >= 0) l.splice(i, 1);
			if (vueActive === 'contrats' && this.ecran === 'fil') {
				this.majBulles();
				const z2 = $('#kc-texte', this.el);
				if (z2 && !z2.value) { z2.value = texte; if (env) env.disabled = false; }
				this.alerte(r);
			}
		});
	}
};

//-------------------------------------------------------------------------------------------------- branchement dans la page
let st = document.getElementById('kc-style');
if (!st) { st = document.createElement('style'); st.id = 'kc-style'; document.head.appendChild(st); }
st.textContent = KC_CSS;

const defs = document.querySelector('svg.definitions defs');
if (defs && !document.getElementById('g-kc')) {
	const ns = 'http://www.w3.org/2000/svg';
	const g = document.createElementNS(ns, 'linearGradient');
	g.setAttribute('id', 'g-kc'); g.setAttribute('x1', '0'); g.setAttribute('y1', '0'); g.setAttribute('x2', '0'); g.setAttribute('y2', '1');
	[['0', '#33302D'], ['1', '#0E0D0C']].forEach(p => {
		const s = document.createElementNS(ns, 'stop');
		s.setAttribute('offset', p[0]); s.setAttribute('stop-color', p[1]);
		g.appendChild(s);
	});
	defs.appendChild(g);
}

let sec = document.getElementById('v-contrats');
if (!sec) {
	sec = document.createElement('section');
	sec.id = 'v-contrats';
	sec.className = 'vue appli';
	ECRAN.insertBefore(sec, document.getElementById('appel') || null);
}
sec.innerHTML = '';
if (!sec.style.getPropertyValue('--kc-grain')) sec.style.setProperty('--kc-grain', kcGrain());

APPLIS.contrats = { nom: 'Contrats', fond: 'g-kc', mots: 'contrat contrats tueur gages mission commande dossier' };
// L'icône : un dossier ivoire sur le graphite des applis sombres, une photo de planque glissée dedans et l'élastique
// rouge qui le ferme. Même trait d'encre et même ombre portée que les autres icônes de Kaven OS ; pas de crâne, pas de
// viseur (Primes a déjà le viseur).
DESSINS.contrats =
	'<g transform="rotate(-5 32 34)">' +
	'<path d="M8 17.5c0-2 1.6-3.5 3.5-3.5h11.8l3.6 4.2h25.6c1.9 0 3.5 1.6 3.5 3.5v29.3c0 1.9-1.6 3.5-3.5 3.5h-41c-1.9 0-3.5-1.6-3.5-3.5z" fill="' + ENCRE + '" opacity=".4" transform="translate(0 3.2)"/>' +
	'<path d="M8 17.5c0-2 1.6-3.5 3.5-3.5h11.8l3.6 4.2h25.6c1.9 0 3.5 1.6 3.5 3.5v29.3c0 1.9-1.6 3.5-3.5 3.5h-41c-1.9 0-3.5-1.6-3.5-3.5z" fill="#BDB3A4" stroke="' + ENCRE + '" stroke-width="2.6" stroke-linejoin="round"/>' +
	'<g transform="translate(4 -3) rotate(-7 27 25)"><rect x="16" y="11.5" width="21" height="25" rx="1.6" fill="#2B2825" stroke="' + ENCRE + '" stroke-width="2.2"/>' +
	'<path d="M26.5 16c-2.7 0-4.4 2.1-4.4 4.8 0 2.2 1.1 4.1 2.6 5v1.5c-3.9.9-6 2.9-6.6 5.7h16.8c-.6-2.8-2.7-4.8-6.6-5.7v-1.5c1.5-.9 2.6-2.8 2.6-5 0-2.7-1.7-4.8-4.4-4.8z" fill="#958C82"/></g>' +
	'<path d="M7 27.5h50l-2.8 24.3c-.2 1.7-1.7 3-3.5 3H13.3c-1.8 0-3.3-1.3-3.5-3z" fill="#EFE9DE" stroke="' + ENCRE + '" stroke-width="2.6" stroke-linejoin="round"/>' +
	'<path d="M14 35.5h17M14 40.5h11" stroke="' + ENCRE + '" stroke-width="2.4" stroke-linecap="round" opacity=".3"/>' +
	'<rect x="41.5" y="16.5" width="5.2" height="38.6" rx="1.4" fill="#FF3358" stroke="' + ENCRE + '" stroke-width="2.1"/></g>';

const ancien = VUES.contrats;
if (ancien && ancien.minuteur) clearInterval(ancien.minuteur);
vue('contrats', KC);
window.KvnContrats = KC;
if (ancien && ancien.d) { KC.d = ancien.d; KC.decalage = ancien.decalage; KC.portraits = ancien.portraits || {}; KC.etats = ancien.etats || null; }

// l'accueil : dans la rangée des applis pour tous, avec ce qui attend une réponse
for (let i = RANGEE.length - 1; i >= 0; i--) if (RANGEE[i] && RANGEE[i].id === 'contrats') RANGEE.splice(i, 1);
RANGEE.push({ id: 'contrats', badge: () => { const k = window.KvnContrats; return k ? k.badge() : 0; } });

ACTIONS['kc-nouveau'] = () => KC.nouveau();
ACTIONS['kc-etape-retour'] = () => KC.precedent();
ACTIONS['kc-suivant'] = () => KC.suivant();
ACTIONS['kc-cible'] = el => {
	const c = KC.cibles().filter(x => String(x.id) === el.dataset.v)[0];
	if (!c || !KC.b) return;
	KC.b.cible = c;
	KC.suivant();
};
ACTIONS['kc-plus'] = el => {
	if (!KC.b) return;
	son('clic');
	const v = Number(el.dataset.v) || 0;
	KC.b.mise = v ? kcChiffres((Number(KC.b.mise) || 0) + v) : '';
	const m = $('#kc-mise', KC.el);
	if (m) m.value = kcEspaces(KC.b.mise);
	KC.majMise();
	KC.majBouton();
};
ACTIONS['kc-delai'] = el => {
	if (!KC.b) return;
	son('clic');
	KC.b.delai = Number(el.dataset.v) || 3;
	$$('.kc-segments button', KC.el).forEach(x => x.classList.toggle('actif', x === el));
};
ACTIONS['kc-options'] = el => { if (!KC.b) return; son('clic'); KC.basculerOptions(el); };
ACTIONS['kc-condition'] = el => {
	const b = KC.b;
	if (!b) return;
	son('clic');
	const id = el.dataset.v, i = b.ordre.indexOf(id), contre = KC_EXCLUES[id];
	if (i >= 0) b.ordre.splice(i, 1);
	// la même garde que le serveur : au plus conditionsMax, et jamais « Sans témoin » avec « En public » (même si
	// l'écran n'a pas encore grisé l'interrupteur)
	else if (b.ordre.length < KC.regles().conditionsMax && !(contre && b.ordre.indexOf(contre) >= 0)) b.ordre.push(id);
	KC.basculerCondition(id);
};
ACTIONS['kc-tueur'] = el => {
	if (!KC.b) return;
	son('clic');
	KC.b.tueur = el.dataset.v || '';
	KC.majTueurs();
	KC.majResume();
};
ACTIONS['kc-anonyme'] = el => {
	if (!KC.b) return;
	son('clic');
	KC.b.anonyme = !KC.b.anonyme;
	el.classList.toggle('on', KC.b.anonyme);
	KC.majResume();
};
ACTIONS['kc-commander'] = () => KC.commander();
ACTIONS['kc-ouvrir'] = el => KC.ouvrir(el.dataset.v);
ACTIONS['kc-liste'] = () => KC.versListe();
ACTIONS['kc-offre'] = el => KC.repondreOffre(el.dataset.v === '1');
ACTIONS['kc-annuler'] = () => KC.annuler();
ACTIONS['kc-annuler-oui'] = () => KC.annulerOui();
ACTIONS['kc-rdv-feuille'] = () => KC.rdvFeuille();
ACTIONS['kc-rdv-lieu'] = el => { if (!KC.choixRdv) return; son('clic'); KC.choixRdv.lieu = el.dataset.v; KC.rendreRdvFeuille(); };
ACTIONS['kc-rdv-dans'] = el => { if (!KC.choixRdv) return; son('clic'); KC.choixRdv.dans = Number(el.dataset.v) || 15; KC.rendreRdvFeuille(); };
ACTIONS['kc-rdv-proposer'] = () => KC.rdvProposer();
ACTIONS['kc-rdv-rep'] = el => KC.rdvRepondre(el.dataset.v === '1');
ACTIONS['kc-rdv-aller'] = () => KC.rdvAller();
ACTIONS['kc-fil'] = () => KC.ouvrirFil();
ACTIONS['kc-fil-retour'] = () => { son('clic'); KC.ecran = 'fiche'; KC.rendu = ''; KC.sens = -1; KC.afficher(); };
ACTIONS['kc-envoyer'] = () => KC.envoyerMessage();
ACTIONS['kc-fete-fermer'] = () => KC.fermerFete();

RECEPTION.contrats = d => { const k = window.KvnContrats; if (k) k.recevoir(d); };
RECEPTION.contrats_reponse = d => { const k = window.KvnContrats; if (k) k.reponse(d); };
RECEPTION.contrats_portrait = d => { const k = window.KvnContrats; if (k) k.recevoirPortrait(d); };
// le téléphone levé avec l'appli ouverte : l'état est redemandé, et la fête qui attendait se joue (une seule
// enveloppe, même réinjectée)
if (!RECEPTION.ouvert.kcEnveloppe) {
	const ouvert = RECEPTION.ouvert;
	RECEPTION.ouvert = d => {
		ouvert(d);
		const k = window.KvnContrats;
		if (d && k && vueActive === 'contrats') { k.demander(); setTimeout(() => { if (E.ouvert && vueActive === 'contrats') k.feter(); }, 600); }
	};
	RECEPTION.ouvert.kcEnveloppe = true;
}
// la recherche de l'accueil connaît l'appli
if (typeof Recherche !== 'undefined' && Recherche.rendre && !Recherche.rendre.kcEnveloppe) {
	const rendre = Recherche.rendre;
	Recherche.rendre = function () {
		rendre.call(this);
		try {
			const q = $('#rech-saisie').value.trim().toLowerCase();
			const a = APPLIS.contrats;
			if (!a || (q && (a.nom + ' ' + a.mots).toLowerCase().indexOf(q) < 0)) return;
			const bouton = '<button class="rech-appli icone" data-a="ouvrir" data-v="contrats">' + tuile('contrats', 60) + '<span>' + a.nom + '</span></button>';
			const zone = $('.rech-applis', $('#rech-resultats'));
			if (zone) zone.insertAdjacentHTML('beforeend', bouton);
			else {
				const vide = $('.rech-vide', $('#rech-resultats'));
				if (vide) vide.parentNode.removeChild(vide);
				$('#rech-resultats').insertAdjacentHTML('afterbegin', '<div class="rech-titre">Applis</div><div class="rech-applis">' + bouton + '</div>');
			}
			if (q) this.resultats.push({ a: 'ouvrir', v: 'contrats' });
		} catch (e) { /* recherche changée : l'appli reste dans l'accueil */ }
	};
	Recherche.rendre.kcEnveloppe = true;
}

try { Accueil.rendreIcones(); } catch (e) { /* accueil absent */ }
if (vueActive === 'contrats') { KC.rendu = ''; KC.entrer(); }
// la pastille de l'accueil dès la page prête, sans attendre qu'on ouvre l'appli
KC.demander(true);
} catch (e) {
	if (window.console) console.error('Contrats', e);
}
})();
]==]

