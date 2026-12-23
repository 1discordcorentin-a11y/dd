-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_web_4.lua


KvnEtoile.Web = KvnEtoile.Web or {}
KvnEtoile.Web[4] = [=[
F3C4 0%,var(--or) 46%,var(--or-2) 100%);display:flex;align-items:center;justify-content:center;font-family:var(--titre);font-size:22px;color:var(--encre);opacity:0}
.et-fin-piece.et-p{left:-15px;top:-15px;width:30px;height:30px;font-size:15px}
.et-fin-piece{animation:et-fin-piece 1.3s cubic-bezier(.2,.8,.4,1) both}
@keyframes et-fin-piece{0%{opacity:0;transform:translate(0,0) scale(.3)}25%{opacity:1}100%{opacity:0;transform:translate(var(--dx,0),var(--dy,-300px)) rotate(var(--rot,0deg)) scale(1)}}


.et-police{top:268px}
.et-pol-boite{display:flex;align-items:center;gap:22px;padding:18px 22px 20px 20px;border-radius:26px;border:3px solid var(--encre);
  background:linear-gradient(180deg,#B5D4FA 0%,var(--police-clair) 38%,var(--police) 100%);color:var(--encre);
  box-shadow:inset 0 2px 0 rgba(255,255,255,.5),var(--ombre-dure),var(--ombre-douce)}
.et-pol-ico{flex:none;width:76px;height:76px;border-radius:21px;background:var(--encre);display:flex;align-items:center;justify-content:center;font-size:44px;color:var(--police-clair)}
.et-pol-titre{font-family:var(--titre);font-size:44px;line-height:1;letter-spacing:.03em;white-space:nowrap}
.et-pol-ligne{margin-top:9px;font-size:23px;font-weight:600;color:rgba(7,17,27,.86);white-space:nowrap}
.et-pol-faits{display:flex;gap:10px;margin-left:10px}
.et-pol-fait{display:flex;flex-direction:column;align-items:center;justify-content:center;min-width:104px;height:84px;padding:0 14px;border-radius:18px;background:var(--encre);color:var(--craie-2);font-size:15px;font-weight:700;letter-spacing:.06em;text-transform:uppercase}
.et-pol-fait b{font-family:var(--titre);font-weight:400;font-size:40px;line-height:1;color:var(--craie);letter-spacing:.02em;margin-bottom:5px}
.et-pol-boite .et-btn{margin-left:6px}
.et-police.et-entre .et-pol-boite{animation:et-ct-entre .5s var(--rebond) both}

.et-pol-saisie .et-pol-boite{background:var(--panneau);color:var(--craie);border-color:var(--encre);box-shadow:inset 0 2px 0 rgba(255,255,255,.12),0 0 0 3px var(--police),var(--ombre-dure),var(--ombre-douce);padding-right:34px}
.et-pol-saisie .et-pol-ico{background:rgba(91,155,232,.2);border:2px solid var(--police);color:var(--police-clair);font-size:46px}
.et-pol-saisie .et-pol-titre{font-size:64px;--trait:9px;--chute:5px}
.et-pol-saisie .et-pol-ligne{color:var(--craie)}


.et-nego{left:0;right:0;bottom:54px}
.et-au-telephone .et-sac{display:none!important}
.et-ng-boite{width:960px;margin:0 auto;padding:16px 20px 20px;pointer-events:auto;box-shadow:inset 0 2px 0 rgba(255,255,255,.12),0 0 0 3px var(--camp-fonce),var(--ombre-dure),var(--ombre-douce)}
.et-ng-tete{display:flex;align-items:center;gap:14px}
.et-ng-rond{flex:none;width:56px;height:56px;border-radius:17px;border:3px solid var(--encre);background:var(--camp-fonce);color:var(--encre);display:flex;align-items:center;justify-content:center;font-size:30px}
.et-ng-qui{display:flex;flex-direction:column;gap:5px;min-width:0}
.et-ng-qui b{font-family:var(--titre);font-weight:400;font-size:22px;letter-spacing:.07em;color:var(--camp);line-height:1;text-transform:uppercase}
.et-ng-qui small{font-size:17px;font-weight:600;color:var(--craie-2);line-height:1;white-space:nowrap}
.et-ng-etat{margin-left:auto;display:flex;align-items:center;gap:12px;font-size:17px;font-weight:700;color:var(--craie-2);white-space:nowrap}
.et-ng-etat b{font-family:var(--titre);font-weight:400;font-size:24px;color:var(--craie);letter-spacing:.04em}
.et-ng-corps{margin-top:16px}
.et-ng-accords{display:flex;gap:14px}
.et-ng-accord{position:relative;flex:1;display:flex;align-items:center;gap:14px;height:86px;padding:0 18px 0 14px;border-radius:20px;border:3px solid var(--encre);
  background:linear-gradient(180deg,#1E4E5B 0%,var(--ardoise-2) 100%);box-shadow:inset 0 2px 0 rgba(255,255,255,.12),0 6px 0 var(--encre);pointer-events:auto;cursor:pointer;text-align:left}
.et-ng-accord:hover{transform:translateY(2px)}
.et-ng-accord strong{display:block;font-family:var(--titre);font-weight:400;font-size:22px;line-height:1.1;white-space:nowrap;color:var(--craie);letter-spacing:.01em}
.et-ng-accord small{display:flex;align-items:center;gap:8px;margin-top:6px;font-size:16px;font-weight:600;color:var(--craie-2)}
.et-ng-accord.et-epuise{opacity:.42;pointer-events:none}
.et-ng-pions{display:inline-flex;gap:5px}
.et-ng-pions i{display:block;width:13px;height:13px;border-radius:50%;border:2px solid var(--camp);background:var(--camp)}
.et-ng-pions i.et-pris{background:none;opacity:.5}
.et-ng-etat .et-btn{margin-left:6px}

.et-ng-prop{display:flex;align-items:center;gap:18px}
.et-ng-prop-texte{flex:1;min-width:0}
.et-ng-prop-texte strong{display:block;font-family:var(--titre);font-weight:400;font-size:28px;line-height:1.1;color:var(--craie);letter-spacing:.01em;white-space:nowrap}
.et-ng-prop-texte small{display:block;margin-top:7px;font-size:17px;font-weight:600;color:var(--craie-2);white-space:nowrap}
.et-ng-decompte{flex:none;position:relative;width:62px;height:62px;display:flex;align-items:center;justify-content:center;font-family:var(--titre);font-size:25px;color:var(--craie)}
.et-ng-decompte svg{position:absolute;left:0;top:0;width:62px;height:62px;transform:rotate(-90deg)}
.et-ng-decompte circle{fill:none;stroke-width:6}
.et-ng-decompte .et-fond{stroke:rgba(244,247,243,.18)}
.et-ng-decompte .et-reste{stroke:var(--camp);stroke-linecap:round;stroke-dasharray:163.4;stroke-dashoffset:0}
.et-ng-seul{display:flex;align-items:center;gap:16px;font-size:22px;font-weight:600;color:var(--craie)}
.et-ng-seul .et-btn{margin-left:auto}
.et-ng-seul .et-btn+.et-btn{margin-left:0}

.et-ng-issue{display:flex;align-items:center;gap:16px}
.et-ng-issue .et-picto{flex:none;font-size:52px}
.et-ng-issue strong{display:block;font-family:var(--titre);font-weight:400;font-size:38px;line-height:1;letter-spacing:.04em}
.et-ng-issue small{display:block;margin-top:8px;font-size:20px;font-weight:600;color:var(--craie)}
.et-ng-oui{color:var(--lagon)}.et-ng-non{color:var(--alerte-clair)}

.et-nego.et-sonne .et-ng-rond{animation:et-ng-sonne .7s ease-in-out 3 both}
@keyframes et-ng-sonne{0%,100%{transform:none}20%{transform:rotate(-14deg)}40%{transform:rotate(12deg)}60%{transform:rotate(-8deg)}80%{transform:rotate(6deg)}}
.et-nego.et-entre .et-ng-boite{animation:et-monte .45s var(--rebond) both}
.et-ng-corps.et-neuf{animation:et-fondu .25s ease-out both}

.et-nego.et-ng-libre{left:auto;right:36px;bottom:150px}
.et-nego.et-ng-libre .et-ng-tete{display:none}
.et-nego.et-ng-libre .et-ng-boite{width:auto;padding:8px 10px}
.et-nego.et-ng-libre .et-ng-seul{gap:0}


.et-meche{left:0;right:0;top:300px}
.et-mc-boite{position:relative;width:340px;height:340px;margin:0 auto;display:flex;flex-direction:column;align-items:center;justify-content:center}
.et-mc-boite::before{content:"";position:absolute;left:20px;top:20px;width:300px;height:300px;border-radius:50%;background:radial-gradient(circle,rgba(7,17,27,.88) 0%,rgba(7,17,27,.74) 60%,rgba(7,17,27,0) 71%)}
.et-mc-boite svg{position:absolute;left:0;top:0;width:340px;height:340px;transform:rotate(-90deg)}
.et-mc-bord{fill:none;stroke:var(--encre);stroke-width:26}
.et-mc-fond{fill:none;stroke:rgba(244,247,243,.16);stroke-width:14}
.et-mc-reste{fill:none;stroke:var(--braise);stroke-width:14;stroke-linecap:round;stroke-dasharray:879.6;stroke-dashoffset:0}
.et-mc-nb{position:relative;font-family:var(--titre);font-size:220px;line-height:1;color:var(--braise-clair);--trait:20px;--chute:11px}
.et-mc-nb.et-bat{animation:et-mc-bat .5s var(--rebond) both}
@keyframes et-mc-bat{0%{transform:scale(1.5)}100%{transform:scale(1)}}
.et-mc-mot{position:absolute;left:0;right:0;top:100%;margin-top:6px;text-align:center;font-family:var(--titre);font-size:30px;letter-spacing:.14em;color:var(--craie);--trait:8px;--chute:4px}
.et-meche.et-entre .et-mc-boite{animation:et-pop .35s var(--rebond) both}
.et-mc-mot.et-contour::before{left:0;right:0;text-align:center}


.et-banniere{top:22px}
.et-ban-boite{display:flex;align-items:center;gap:14px;height:64px;padding:0 10px 0 10px;border-radius:21px;border:3px solid var(--encre);box-shadow:inset 0 2px 0 rgba(255,255,255,.4),0 6px 0 var(--encre);color:var(--encre)}
.et-ban-rouge .et-ban-boite{background:linear-gradient(180deg,#FFA79A 0%,var(--alerte) 100%)}
.et-ban-bleu .et-ban-boite{background:linear-gradient(180deg,#B5D4FA 0%,var(--police) 100%)}
.et-ban-or .et-ban-boite{background:linear-gradient(180deg,#FFEDB8 0%,var(--or) 55%,var(--or-2) 100%)}
.et-ban-encre .et-ban-boite{background:var(--panneau);color:var(--craie);box-shadow:inset 0 2px 0 rgba(255,255,255,.12),0 6px 0 var(--encre)}
.et-ban-ico{flex:none;width:44px;height:44px;border-radius:13px;background:var(--encre);display:flex;align-items:center;justify-content:center;font-size:26px;color:var(--craie)}
.et-ban-rouge .et-ban-ico{color:var(--alerte-clair)}.et-ban-bleu .et-ban-ico{color:var(--police-clair)}.et-ban-or .et-ban-ico{color:var(--or)}.et-ban-encre .et-ban-ico{color:var(--lagon)}
.et-ban-titre{font-family:var(--titre);font-size:26px;letter-spacing:.04em;line-height:1;white-space:nowrap;text-transform:uppercase}
.et-ban-texte{font-size:21px;font-weight:600;white-space:nowrap;opacity:.9}
.et-ban-texte:empty{display:none}
.et-ban-temps{display:inline-flex;align-items:center;justify-content:center;min-width:92px;height:44px;padding:0 14px;border-radius:13px;background:var(--encre);color:var(--craie);font-family:var(--titre);font-size:27px;letter-spacing:.04em}
.et-ban-temps:empty{display:none}
.et-ban-fin{width:6px}
.et-banniere.et-entre .et-ban-boite{animation:et-tombe-haut .45s var(--rebond) both}
.et-ban-boite.et-neuf{animation:et-bat .4s ease-out both}




.et-journal{left:auto;right:30px;top:118px;width:1060px;height:auto;flex-direction:column;align-items:center;justify-content:flex-start;transform:scale(.44);transform-origin:top right}

.et-journal>.et-btn{margin-top:-22px}
.et-journal.et-la{display:flex}
.et-jr-feuille{position:relative;width:1060px;height:630px;padding:22px 34px 24px;transform:rotate(-1.6deg);color:var(--encre);border:3px solid var(--encre);border-radius:6px;
  background:
    linear-gradient(90deg,rgba(7,17,27,0) 49.2%,rgba(7,17,27,.07) 50%,rgba(255,255,255,.3) 50.4%,rgba(7,17,27,0) 51.4%),
    repeating-linear-gradient(8deg,rgba(120,100,60,.035) 0 2px,rgba(0,0,0,0) 2px 6px),
    radial-gradient(120% 110% at 50% 40%,#FBF8F0 0%,var(--papier) 55%,#E4DBC6 100%);
  box-shadow:0 10px 0 var(--encre),0 40px 70px rgba(0,0,0,.55);pointer-events:auto}
.et-jr-tete{display:flex;align-items:center;gap:14px;height:58px}
.et-jr-tete .et-picto{font-size:46px;color:var(--encre)}
.et-jr-nom{font-family:var(--titre);font-size:52px;line-height:1;letter-spacing:.03em}
.et-jr-date{margin-left:auto;text-align:right;font-size:17px;font-weight:700;letter-spacing:.12em;text-transform:uppercase;line-height:1.5}
.et-jr-regle{height:8px;margin-top:10px;border-top:4px solid var(--encre);border-bottom:1.5px solid var(--encre)}
.et-jr-titre{margin-top:14px;font-family:var(--titre);font-size:68px;line-height:1;letter-spacing:.01em;text-transform:uppercase;white-space:nowrap}
.et-jr-chapo{margin-top:10px;font-size:25px;font-weight:600;line-height:1.25;color:rgba(7,17,27,.84)}
.et-jr-chapo b{font-family:var(--titre);font-weight:400;letter-spacing:.01em;color:var(--encre)}
.et-jr-corps{display:flex;gap:28px;margin-top:18px}
.et-jr-photo{position:relative;width:560px;height:304px;flex:none;border:3px solid var(--encre);background:#2A3038;overflow:hidden}
.et-jr-photo img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover;filter:grayscale(1) contrast(1.25) brightness(1.08)}
.et-jr-photo::after{content:"";position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(circle,rgba(7,17,27,.5) 1px,rgba(7,17,27,0) 1.5px) 0 0/5px 5px;mix-blend-mode:multiply}
.et-jr-legende{position:absolute;left:0;bottom:0;right:0;padding:7px 12px;background:rgba(247,243,234,.92);border-top:2px solid var(--encre);font-size:16px;font-weight:600;font-style:italic;z-index:1}
.et-jr-col{flex:1;min-width:0;display:flex;flex-direction:column}
.et-jr-lab{font-size:15px;font-weight:700;letter-spacing:.16em;text-transform:uppercase;padding-bottom:7px;border-bottom:2px solid var(--encre)}
.et-jr-liste{display:flex;flex-direction:column;gap:9px;margin-top:12px}
.et-jr-ligne{display:flex;align-items:center;gap:14px;font-size:22px;font-weight:700;line-height:1.1}
.et-jr-ligne>span.et-jr-qui{flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.et-jr-ligne>small{flex:none;font-size:14px;font-weight:700;letter-spacing:.08em;text-transform:uppercase;padding:3px 9px;border-radius:7px;border:2px solid var(--encre)}
.et-jr-ligne>small.et-jr-noir{background:var(--encre);color:var(--papier)}
.et-jr-ligne .et-jr-badge{flex:none;width:40px;height:40px;border-radius:11px;background:var(--encre);color:var(--papier);display:flex;align-items:center;justify-content:center;font-size:23px}
.et-jr-main{display:flex;gap:9px;margin-top:10px}
.et-jr-pied{position:absolute;left:34px;right:34px;bottom:18px;padding-top:9px;border-top:1.5px solid var(--encre);font-size:18px;font-weight:600;display:flex;justify-content:space-between}
.et-journal.et-entre .et-jr-feuille{animation:et-jr-tombe .55s var(--rebond) both}
@keyframes et-jr-tombe{0%{opacity:0;transform:rotate(14deg) scale(1.5) translateY(-60px)}100%{opacity:1;transform:rotate(-1.6deg)}}
.et-journal.et-entre .et-btn{animation:et-fondu .3s ease-out .5s both}


.et-facade{width:1024px;height:512px;background:#061016}
.et-fa-fond{position:absolute;left:0;top:0;width:100%;height:100%;
  background:radial-gradient(70% 90% at 50% 24%,#22606B 0%,#113640 46%,#07151C 100%)}
.et-fa-rais{position:absolute;left:50%;top:104px;width:1500px;height:1500px;margin:-750px 0 0 -750px;border-radius:50%;opacity:.5;
  background:repeating-conic-gradient(from 0deg,rgba(255,226,154,.34) 0deg 2.4deg,rgba(0,0,0,0) 2.4deg 11.25deg);
  -webkit-mask-image:radial-gradient(circle,#000 0%,rgba(0,0,0,.45) 30%,rgba(0,0,0,0) 62%);mask-image:radial-gradient(circle,#000 0%,rgba(0,0,0,.45) 30%,rgba(0,0,0,0) 62%)}
.et-fa-trame{position:absolute;left:0;top:0;width:100%;height:100%;background:radial-gradient(circle,rgba(4,10,14,0) 1.15px,rgba(4,10,14,.5) 1.6px) 0 0/4px 4px;pointer-events:none}
.et-fa-etat{display:none;position:absolute;left:0;top:0;width:100%;height:100%}
.et-fa-jackpot .et-fa-e-jackpot,.et-fa-direct .et-fa-e-direct,.et-fa-ferme .et-fa-e-ferme{display:block}

.et-fa-astre{position:absolute;left:50%;top:22px;width:164px;height:164px;margin-left:-82px;color:var(--or)}
.et-fa-astre .et-picto{width:100%;height:100%}
.et-fa-astre::after{content:"";position:absolute;left:50%;top:50%;width:46px;height:46px;margin:-23px 0 0 -23px;border-radius:50%;background:#FFF6D6}
.et-fa-lab{position:absolute;left:0;right:0;top:186px;text-align:center;font-family:var(--titre);font-size:47px;line-height:1;letter-spacing:.11em;color:var(--lagon);text-shadow:0 4px 0 #04202A}
.et-fa-somme{position:absolute;left:0;right:0;top:246px;text-align:center;font-family:var(--titre);font-size:164px;line-height:1.1;letter-spacing:.01em;color:var(--or);text-shadow:0 7px 0 #7C5210,0 0 44px rgba(255,209,102,.5)}
.et-fa-somme.et-monte{animation:et-bat .5s ease-out both}

.et-fa-direct .et-fa-fond{background:#0A0E12}
.et-fa-direct .et-fa-rais{display:none}
.et-fa-vue{position:absolute;left:0;top:0;width:640px;height:512px;background:#11161B 50% 50%/cover no-repeat}
.et-fa-vue::after{content:"";position:absolute;left:0;top:0;right:0;bottom:0;background:linear-gradient(180deg,rgba(0,0,0,.4) 0%,rgba(0,0,0,0) 26%,rgba(0,0,0,0) 70%,rgba(0,0,0,.55) 100%)}
.et-fa-live{position:absolute;left:22px;top:20px;z-index:1;display:flex;align-items:center;gap:12px;height:52px;padding:0 20px 0 16px;border-radius:14px;background:var(--alerte-2);font-family:var(--titre);font-size:30px;letter-spacing:.08em;color:#fff}
.et-fa-live i{display:block;width:18px;height:18px;border-radius:50%;background:#fff}
.et-fa-cam{position:absolute;left:24px;bottom:20px;z-index:1;font-size:26px;font-weight:700;letter-spacing:.06em;color:#fff;text-shadow:0 3px 0 rgba(0,0,0,.7)}
.et-fa-cote{position:absolute;right:0;top:0;width:384px;height:512px;display:flex;flex-direction:column;align-items:center;justify-content:center;
  background:linear-gradient(180deg,#F5705F 0%,#D8402F 100%);color:#fff;text-align:center;border-left:6px solid #07111B}
.et-fa-quoi{font-family:var(--titre);font-size:60px;line-height:.98;letter-spacing:.03em;text-shadow:0 5px 0 rgba(90,16,8,.75)}
.et-fa-quand{margin-top:20px;font-family:var(--titre);font-size:28px;letter-spacing:.14em;color:#FFE3DD}
.et-fa-chrono{font-family:var(--titre);font-size:142px;line-height:1;letter-spacing:.01em;text-shadow:0 8px 0 rgba(90,16,8,.75)}
.et-fa-qui{margin-top:10px;font-size:27px;font-weight:700;color:#FFE3DD}

.et-fa-ferme .et-fa-rais{opacity:.14}
.et-fa-mot{position:absolute;left:0;right:0;top:92px;text-align:center;font-family:var(--titre);font-size:210px;line-height:1;letter-spacing:.05em;color:var(--craie);text-shadow:0 9px 0 #04202A}
.et-fa-retour{position:absolute;left:0;right:0;top:340px;text-align:center;font-size:44px;font-weight:700;color:var(--lagon)}
.et-fa-retour b{font-family:var(--titre);font-weight:400;font-size:60px;color:var(--craie);letter-spacing:.03em;margin-left:14px}


.et-comico{width:1280px;height:720px;background:linear-gradient(180deg,#0E2430 0%,#081620 100%);border:6px solid #07111B}
.et-co-tete{position:absolute;left:0;top:0;width:100%;height:112px;display:flex;align-items:center;gap:20px;padding:0 26px;background:linear-gradient(180deg,#8DBBF5 0%,#5B9BE8 100%);border-bottom:5px solid #07111B;color:#07111B}
.et-co-live{display:flex;align-items:center;gap:12px;height:54px;padding:0 18px 0 14px;border-radius:14px;background:#07111B;color:#fff;font-family:var(--titre);font-size:27px;letter-spacing:.08em}
.et-co-live i{display:block;width:17px;height:17px;border-radius:50%;background:var(--alerte)}
.et-co-titre{font-family:var(--titre);font-size:46px;letter-spacing:.03em;line-height:1}
.et-co-rebours{margin-left:auto;display:flex;align-items:center;gap:16px}
.et-co-rebours span{font-family:var(--titre);font-size:25px;letter-spacing:.1em;line-height:1.1;text-align:right}
.et-co-rebours b{display:inline-flex;align-items:center;justify-content:center;min-width:206px;height:84px;padding:0 20px;border-radius:20px;background:#07111B;color:var(--craie);font-family:var(--titre);font-weight:400;font-size:66px;letter-spacing:.03em}
.et-co-grille{position:absolute;left:20px;top:132px;width:1228px;height:458px;display:flex;flex-wrap:wrap;gap:14px}
.et-co-cam{position:relative;width:607px;height:222px;border-radius:14px;border:4px solid #07111B;background:#11161B 50% 50%/cover no-repeat;overflow:hidden}
.et-co-cam::after{content:"";position:absolute;left:0;top:0;right:0;bottom:0;background:linear-gradient(180deg,rgba(0,0,0,.25) 0%,rgba(0,0,0,0) 30%,rgba(0,0,0,0) 62%,rgba(0,0,0,.6) 100%)}
.et-co-nom{position:absolute;left:14px;bottom:10px;z-index:1;font-family:var(--titre);font-size:30px;letter-spacing:.07em;color:#fff;text-shadow:0 3px 0 rgba(0,0,0,.75)}
.et-co-vus{position:absolute;right:12px;top:12px;z-index:1;display:inline-flex;align-items:center;gap:9px;height:44px;padding:0 15px 0 12px;border-radius:12px;background:var(--alerte-2);font-family:var(--titre);font-size:24px;letter-spacing:.03em;color:#fff}
.et-co-vus .et-picto{font-size:24px}
.et-co-vus.et-zero{display:none}
.et-co-cam.et-neige{background:repeating-linear-gradient(0deg,#2A3138 0 3px,#171C21 3px 5px,#3A424A 5px 6px,#101418 6px 9px)}
.et-co-cam.et-neige .et-co-vus{display:none}
.et-co-perdue{display:none;position:absolute;left:0;right:0;top:50%;margin-top:-34px;z-index:1;text-align:center;font-family:var(--titre);font-size:36px;letter-spacing:.08em;color:var(--alerte-clair);text-shadow:0 4px 0 #07111B}
.et-co-cam.et-neige .et-co-perdue{display:block}
.et-co-pied{position:absolute;left:20px;right:20px;bottom:16px;height:94px;display:flex;gap:14px}
.et-co-fait{flex:1;display:flex;align-items:center;justify-content:center;gap:16px;border-radius:18px;border:4px solid #07111B;background:#102B38;font-size:28px;font-weight:700;color:var(--craie-2);letter-spacing:.04em;text-transform:uppercase}
.et-co-fait b{font-family:var(--titre);font-weight:400;font-size:62px;color:var(--craie);line-height:1}
.et-co-fait.et-rouge b{color:var(--alerte-clair)}
.et-co-fait.et-lagon b{color:var(--lagon)}


.et-cabine{width:640px;height:320px}
.et-ca-fond{position:absolute;left:0;top:0;width:640px;height:320px}
.et-ca-aiguille{position:absolute;left:320px;top:292px;width:0;height:0;transform:rotate(-66deg);transition:transform 6s cubic-bezier(.5,0,.25,1)}
.et-ca-aiguille i{position:absolute;left:-7px;bottom:0;width:14px;height:212px;border-radius:7px 7px 3px 3px;background:linear-gradient(90deg,#FFB3A6 0%,#F06A5A 45%,#B8382A 100%);border:3px solid #07111B}
.et-ca-aiguille i::after{content:"";position:absolute;left:-3px;top:-22px;border-left:10px solid transparent;border-right:10px solid transparent;border-bottom:24px solid #07111B}
.et-ca-moyeu{position:absolute;left:286px;top:258px;width:68px;height:68px;border-radius:50%;border:4px solid #07111B;background:radial-gradient(circle at 36% 30%,#F3E0A8 0%,#C9A45C 50%,#7C5E2A 100%)}
.et-ca-lampe{position:absolute;top:226px;width:30px;height:30px;border-radius:50%;border:4px solid #07111B;background:#3A2A22}
.et-ca-lampe-g{left:36px}.et-ca-lampe-d{right:36px}
.et-ca-lampe.et-allumee{background:radial-gradient(circle at 40% 34%,#FFFFFF 0%,#7FE8DC 45%,#22C9BE 100%);box-shadow:0 0 0 5px rgba(127,232,220,.35)}


.et-jauge{width:512px;height:640px}
.et-jg-svg{position:absolute;left:0;top:128px;width:512px;height:512px}
.et-jg-plaque{position:absolute;left:66px;top:6px;width:380px;height:158px;border-radius:30px;border:5px solid var(--encre);background:rgba(7,17,27,.92);
  box-shadow:0 0 0 4px var(--braise),0 9px 0 4px var(--encre);display:flex;flex-direction:column;align-items:center;justify-content:center}
.et-jg-plaque::after{content:"";position:absolute;left:50%;bottom:-27px;margin-left:-17px;border-left:17px solid transparent;border-right:17px solid transparent;border-top:20px solid var(--braise)}
.et-jg-nb{font-family:var(--titre);font-size:100px;line-height:1;color:var(--braise-clair);letter-spacing:.01em}
.et-jg-lab{margin-top:2px;font-family:var(--titre);font-size:24px;letter-spacing:.14em;color:var(--craie)}
.et-jg-surchauffe .et-jg-plaque{box-shadow:0 0 0 4px var(--alerte),0 9px 0 4px var(--encre)}
.et-jg-surchauffe .et-jg-plaque::after{border-top-color:var(--alerte)}
.et-jg-surchauffe .et-jg-nb,.et-jg-surchauffe .et-jg-lab{color:var(--alerte-clair)}
.et-jg-perce .et-jg-plaque{box-shadow:0 0 0 4px var(--or),0 9px 0 4px var(--encre)}
.et-jg-perce .et-jg-plaque::after{border-top-color:var(--or)}
.et-jg-perce .et-jg-nb{color:var(--or);font-size:86px}
.et-jg-perce .et-jg-lab{display:none}
.et-jg-repos .et-jg-plaque{box-shadow:0 0 0 4px var(--lagon),0 9px 0 4px var(--encre)}
.et-jg-repos .et-jg-plaque::after{border-top-color:var(--lagon)}
.et-jg-repos .et-jg-nb{color:var(--craie)}


.et-plaque{width:768px;height:256px}
.et-pl-boite{position:absolute;left:10px;top:10px;width:748px;height:226px;border-radius:30px;border:5px solid #07111B;
  background:radial-gradient(110% 120% at 22% 0%,rgba(127,232,220,.24) 0%,rgba(127,232,220,0) 55%),linear-gradient(180deg,#17414D 0%,#0F2A33 100%);box-shadow:0 10px 0 #07111B}
.et-pl-boite::before{content:"";position:absolute;left:12px;top:12px;right:12px;bottom:12px;border-radius:19px;border:3px solid var(--laiton)}
.et-pl-boite::after{content:"";position:absolute;left:19px;top:19px;right:19px;bottom:19px;border-radius:14px;border:1.5px solid rgba(201,164,92,.55)}
.et-pl-astre{position:absolute;left:44px;top:42px;width:142px;height:142px}
.et-pl-astre .et-diamant{width:142px;height:142px}
.et-pl-nom{position:absolute;left:214px;top:38px;font-family:var(--titre);font-size:76px;line-height:1;letter-spacing:.04em;color:var(--craie);text-shadow:0 6px 0 #07111B}
.et-pl-valeur{position:absolute;left:214px;top:124px;font-family:var(--titre);font-size:68px;line-height:1;color:var(--or);text-shadow:0 6px 0 #07111B}
.et-pl-prise .et-pl-astre{opacity:.22}
.et-pl-prise .et-pl-valeur{font-size:48px;top:134px;color:var(--alerte-clair)}


.et-records{width:1280px;height:720px}
.et-rc-carte{position:absolute;left:14px;top:14px;width:1252px;height:680px;border-radius:38px;border:5px solid #07111B;
  background:radial-gradient(100% 60% at 50% 0%,rgba(127,232,220,.2) 0%,rgba(127,232,220,0) 60%),linear-gradient(180deg,#143843 0%,#0F2A33 50%,#0B222A 100%);box-shadow:0 12px 0 #07111B}
.et-rc-ruban{position:absolute;left:22px;right:22px;top:20px;height:104px;border-radius:26px;border:4px solid #07111B;box-shadow:inset 0 3px 0 rgba(255,255,255,.5),0 7px 0 #07111B;
  background:linear-gradient(180deg,#FFEDB8 0%,#FFD166 55%,#F2B33D 100%);display:flex;align-items:center;justify-content:center;gap:22px;color:#07111B}
.et-rc-ruban .et-picto{font-size:62px}
.et-rc-ruban span{font-family:var(--titre);font-size:54px;letter-spacing:.03em;line-height:1}
.et-rc-lignes{position:absolute;left:26px;right:26px;top:148px;bottom:22px;display:flex;flex-direction:column;gap:11px}
.et-rc-ligne{flex:1;display:flex;align-items:center;gap:22px;padding:0 28px 0 16px;border-radius:22px;border:3px solid rgba(127,232,220,.2);background:rgba(7,17,27,.42)}
.et-rc-ligne.et-premier{flex:1.32;border-color:var(--or);background:linear-gradient(90deg,rgba(255,209,102,.3),rgba(255,209,102,.06) 70%)}
.et-rc-rang{flex:none;width:66px;text-align:center;font-family:var(--titre);font-size:50px;line-height:1;color:var(--lagon)}
.et-premier .et-rc-rang{font-size:64px;color:var(--or)}
.et-rc-main{flex:none;display:flex;gap:6px;width:276px}
.et-rc-nom{flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;font-size:38px;font-weight:700;color:var(--craie)}
.et-premier .et-rc-nom{font-size:40px}
.et-rc-nom small{display:block;font-size:22px;font-weight:600;color:var(--craie-2);margin-top:2px}
.et-rc-somme{flex:none;font-family:var(--titre);font-size:52px;color:var(--or);text-shadow:0 5px 0 #07111B;letter-spacing:.01em}
.et-premier .et-rc-somme{font-size:60px}
.et-rc-vide .et-rc-nom{color:rgba(201,214,210,.45);font-weight:600}

</style>
</head>
<body>
<div id="etoile" class="et-racine"></div>
<script>









(function (racine) {
  'use strict';
  var doc = racine.document;
  var E = { ecrans: {}, vivants: {}, fige: false, version: 1 };

  
  E.action = function (nom, a, b, c) {
    if (racine.kaven && racine.kaven.action) racine.kaven.action(nom, a, b, c);
    if (E.espion) E.espion('action', nom, a, b, c);
  };
  E.son = function (id) {
    if (E.fige) return;
    if (racine.kaven && racine.kaven.son) racine.kaven.son(id);
    if (E.espion) E.espion('son', id);
  };

  
  E.h = function (balise, classe, html) {
    var el = doc.createElement(balise);
    if (classe) el.className = classe;
    if (html !== undefined && html !== null) el.innerHTML = html;
    return el;
  };
  E.sur = function (texte) {            
    return String(texte === undefined || texte === null ? '' : texte)
      .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  };
  
  E.argent = function (n, signe) {
    n = Math.round(Number(n) || 0);
    var s = String(Math.abs(n)).replace(/\B(?=(\d{3})+(?!\d))/g, ' ');
    return (signe ? (n < 0 ? '− ' : '+ ') : '') + s + ' $';
  };
  
  E.chrono = function (s) {
    s = Math.max(0, Math.ceil(Number(s) || 0));
    return Math.floor(s / 60) + ':' + (s % 60 < 10 ? '0' : '') + (s % 60);
  };
  E.duree = function (s) {              
    s = Math.max(0, Math.round(Number(s) || 0));
    return Math.floor(s / 60) + ' min ' + (s % 60 < 10 ? '0' : '') + (s % 60);
  };
  
  
  
  E.texte = function (el, t) {
    if (!el) return;
    t = String(t);
    if (el.getAttribute('data-t') === t && el.textContent === t) return;
    if (el.classList.contains('et-riche')) {
      var dedans = el.firstElementChild;
      if (!dedans) { el.textContent = ''; dedans = E.h('span', 'et-argent-riche'); el.appendChild(dedans); }
      dedans.textContent = t;
    } else {
      el.textContent = t;
    }
    el.setAttribute('data-t', t);
  };
  E.classe = function (el, nom, oui) {
    if (!el) return;
    if (oui) el.classList.add(nom); else el.classList.remove(nom);
  };
  
  E.rejouer = function (el, classe, ms) {
    if (!el || E.fige) return;
    el.classList.remove(classe);
    void el.offsetWidth;
    el.classList.add(classe);
    if (ms) setTimeout(function () { el.classList.remove(classe); }, ms);
  };
  
  E.compter = function (de, a, ms, rendre, auBout) {
    if (E.fige || !ms) { rendre(a); if (auBout) auBout(); return; }
    var debut = null;
    function pas(ts) {
      if (debut === null) debut = ts;
      var p = Math.min(1, (ts - debut) / ms), e = 1 - Math.pow(1 - p, 3);
      rendre(de + (a - de) * e);
      if (p < 1) racine.requestAnimationFrame(pas); else if (auBout) auBout();
    }
    racine.requestAnimationFrame(pas);
  };

  
  
  
  var abonnes = {}, minuteur = null;
  function tic() {
    var maintenant = Date.now(), reste = 0, cle;
    for (cle in abonnes) {
      var a = abonnes[cle];
      var s = a.pause ? a.reste : Math.max(0, a.reste - (maintenant - a.depuis) / 1000);
      var entier = Math.ceil(s);
      if (entier !== a.vu) { a.vu = entier; a.rappel(entier, s); }
      if (s > 0 && !a.pause) reste++;
    }
    if (!reste && minuteur) { clearInterval(minuteur); minuteur = null; }
  }
  E.rebours = function (cle, secondes, rappel, pause) {
    if (secondes === null || secondes === undefined) { delete abonnes[cle]; return; }
    abonnes[cle] = { reste: Number(secondes) || 0, depuis: Date.now(), rappel: rappel, vu: null, pause: !!pause || E.fige };
    tic();
    if (!minuteur && !E.fige) minuteur = setInterval(tic, 200);
  };

  
  
  
  
  
  
  
  
  var voile = null, voileMinuteur = null, voileProchain = 0;
  E.repeindre = function () {
    if (voile || voileMinuteur) return;
    voileMinuteur = setTimeout(function () {
      voileMinuteur = null;
      voileProchain = Date.now() + 250;
      voile = E.h('div', 'et-voile');
      voile.style.cssText = 'position:fixed;left:0;top:0;right:0;bottom:0;background:rgba(0,0,0,0.004);' +
        'pointer-events:none;z-index:2147483647';
      doc.body.appendChild(voile);
      racine.requestAnimationFrame(function () {
        racine.requestAnimationFrame(function () {
          if (voile && voile.parentNode) voile.parentNode.removeChild(voile);
          voile = null;
        });
      });
    }, Math.max(0, voileProchain - Date.now()));
  };
  doc.addEventListener('animationend', function () { E.repeindre(); }, true);
  doc.addEventListener('transitionend', function () { E.repeindre(); }, true);

  
  E.ecran = function (nom, def) { def.nom = nom; E.ecrans[nom] = def; };

  function vivant(nom) {
    var v = E.vivants[nom], def = E.ecrans[nom];
    if (v) return v;
    if (!def) { if (racine.console) racine.console.warn('Etoile : écran inconnu « ' + nom + ' »'); return null; }
    var el = E.h('div', 'et-ecran et-' + nom + (def.classe ? ' ' + def.classe : ''));
    el.setAttribute('data-ecran', nom);
    if (def.creer) def.creer(el);
    E.scene().appendChild(el);
    v = E.vivants[nom] = { el: el, def: def, d: null, la: false };
    return v;
  }
  E.scene = function () {
    var s = doc.getElementById('etoile');
    if (!s) { s = E.h('div', 'et-racine'); s.id = 'etoile'; doc.body.appendChild(s); }
    return s;
  };

  
  E.montrer = function (nom, donnees) {
    var v = vivant(nom);
    if (!v) return;
    clearTimeout(v.sortie);
    v.el.classList.remove('et-part');
    var avant = v.la ? v.d : null;
    v.d = donnees || {};
    v.el.classList.add('et-la');
    if (v.def.maj) v.def.maj(v.el, v.d, avant);
    if (!v.la) {
      v.la = true;
      E.rejouer(v.el, 'et-entre', v.def.entree || 900);
      if (v.def.sonEntree && !(v.d && v.d.muet)) E.son(v.def.sonEntree);
    }
  };
  
  E.maj = function (nom, donnees) {
    var v = E.vivants[nom];
    if (!v || !v.la) { E.montrer(nom, donnees); return; }
    var avant = v.d, cle;
    var d = {};
    for (cle in avant) d[cle] = avant[cle];
    for (cle in donnees) d[cle] = donnees[cle];
    v.d = d;
    if (v.def.maj) v.def.maj(v.el, d, avant);
  };
  E.cacher = function (nom) {
    var v = E.vivants[nom];
    if (!v || !v.la) return;
    v.la = false;
    if (v.def.quitter) v.def.quitter(v.el);
    if (E.fige) { v.el.classList.remove('et-la'); E.repeindre(); return; }
    v.el.classList.add('et-part');
    v.sortie = setTimeout(function () {
      v.el.classList.remove('et-la'); v.el.classList.remove('et-part');
      E.repeindre();   
    }, v.def.sortie || 320);
  };
  E.toutCacher = function () { for (var nom in E.vivants) E.cacher(nom); };
  
  
  E.figer = function (oui) {
    E.fige = oui !== false;
    var s = E.scene();
    if (E.fige) s.classList.add('et-arret'); else s.classList.remove('et-arret');
  };
  E.donnees = function (nom) { var v = E.vivants[nom]; return v ? v.d : null; };

  
  E.touche = function (t, bas) {
    for (var nom in E.vivants) {
      var v = E.vivants[nom];
      if (v.la && v.def.touche && v.def.touche(v.el, t, bas !== false, v.d) === true) return true;
    }
    return false;
  };

  
  var P = {
    pique: '<path d="M50 6C50 6 12 40 12 62c0 14 10 22 21 22 7 0 13-4 15-10-1 10-5 18-12 22h28c-7-4-11-12-12-22 2 6 8 10 15 10 11 0 21-8 21-22C88 40 50 6 50 6z"/>',
    coeur: '<path d="M50 92S8 60 8 34C8 20 18 10 30 10c9 0 16 5 20 12 4-7 11-12 20-12 12 0 22 10 22 24 0 26-42 58-42 58z"/>',
    carreau: '<path d="M50 4c10 18 24 34 38 46-14 12-28 28-38 46-10-18-24-34-38-46C26 38 40 22 50 4z"/>',
    trefle: '<circle cx="50" cy="27" r="20"/><circle cx="27" cy="58" r="20"/><circle cx="73" cy="58" r="20"/><circle cx="50" cy="50" r="13"/><path d="M50 52c0 20-4 34-12 44h24c-8-10-12-24-12-44z"/>',
    joker: '<polygon points="50.0,2.0 58.0,30.6 83.9,16.1 69.4,42.0 98.0,50.0 69.4,58.0 83.9,83.9 58.0,69.4 50.0,98.0 42.0,69.4 16.1,83.9 30.6,58.0 2.0,50.0 30.6,42.0 16.1,16.1 42.0,30.6"/>',
    de: '<rect x="10" y="10" width="80" height="80" rx="18"/><g fill="#07111B"><circle cx="32" cy="28" r="7.5"/><circle cx="68" cy="28" r="7.5"/><circle cx="32" cy="50" r="7.5"/><circle cx="68" cy="50" r="7.5"/><circle cx="32" cy="72" r="7.5"/><circle cx="68" cy="72" r="7.5"/></g>',
    etoile: '<polygon points="50.0,0.0 54.0,40.3 71.2,28.8 59.7,46.0 100.0,50.0 59.7,54.0 71.2,71.2 54.0,59.7 50.0,100.0 46.0,59.7 28.8,71.2 40.3,54.0 0.0,50.0 40.3,46.0 28.8,28.8 46.0,40.3"/>',
    coche: '<path d="M18 52l20 20 44-46" fill="none" stroke="currentColor" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/>',
    croix: '<path d="M24 24l52 52M76 24L24 76" fill="none" stroke="currentColor" stroke-width="15" stroke-linecap="round"/>',
    chevron: '<path d="M34 16l34 34-34 34" fill="none" stroke="currentColor" stroke-width="16" stroke-linecap="round" stroke-linejoin="round"/>',
    sirene: '<path d="M24 74V50a26 26 0 0152 0v24z"/><rect x="14" y="74" width="72" height="14" rx="6"/><path d="M50 6v10M16 20l8 8M84 20l-8 8" fill="none" stroke="currentColor" stroke-width="8" stroke-linecap="round"/>',
    telephone: '<path d="M26 10c-8 3-14 10-14 18 0 34 26 60 60 60 8 0 15-6 18-14l-20-12-9 9c-12-6-21-15-27-27l9-9z"/>',
    raccroche: '<path d="M10 58c0-9 5-16 13-19 17-7 37-7 54 0 8 3 13 10 13 19l-3 9-21-5-1-12c-10-3-20-3-30 0l-1 12-21 5z"/>',
    menottes: '<circle cx="28" cy="60" r="20" fill="none" stroke="currentColor" stroke-width="11"/><circle cx="72" cy="60" r="20" fill="none" stroke="currentColor" stroke-width="11"/><path d="M38 40c4-14 20-14 24 0" fill="none" stroke="currentColor" stroke-width="9" stroke-linecap="round"/>',
    mains: '<path d="M22 92V44l-8-22 9-4 10 20V10h11v34h4V6h11v38h4V12h11v36l8-12 9 6-13 28v22z"/>',
    helico: '<path d="M6 22h76" fill="none" stroke="currentColor" stroke-width="7" stroke-linecap="round"/><path d="M44 22v12" fill="none" stroke="currentColor" stroke-width="7"/><path d="M20 34h38c16 0 26 12 26 24v6H40c-12 0-20-8-20-18z"/><path d="M20 44H4l-2-16h6l6 8h8zM34 74h46M44 64v10M70 64v10" fill="none" stroke="currentColor" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>',
    sac: '<path d="M34 30c0-22 32-22 32 0" fill="none" stroke="currentColor" stroke-width="9" stroke-linecap=]=]

