-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_web_3.lua


KvnEtoile.Web = KvnEtoile.Web or {}
KvnEtoile.Web[3] = [=[
14);height:var(--h);flex:none;vertical-align:top;font-style:normal}
.et-carte-face,.et-carte-dos{position:absolute;left:0;top:0;width:100%;height:100%;border-radius:calc(var(--h) * .075);border:3px solid var(--encre);
  overflow:hidden;box-shadow:0 calc(var(--h) * .034) 0 var(--encre)}
.et-carte-face{background:
  radial-gradient(70% 52% at 50% 50%,var(--cm-clair) 0%,rgba(255,255,255,0) 72%),
  linear-gradient(155deg,#FFFFFF 0%,var(--papier) 46%,#E2D9C4 100%)}
.et-carte-face::before{content:"";position:absolute;left:5.5%;top:4%;right:5.5%;bottom:4%;border-radius:calc(var(--h) * .048);border:2px solid var(--cm);opacity:.45}
.et-carte-coin{position:absolute;left:8%;top:5%;display:flex;flex-direction:column;align-items:center;color:var(--cm);line-height:1}
.et-carte-coin b{font-family:var(--titre);font-weight:400;font-size:calc(var(--h) * .14);line-height:1}
.et-carte-coin .et-picto{font-size:calc(var(--h) * .095);margin-top:calc(var(--h) * .012)}
.et-carte-coin.et-bas{left:auto;top:auto;right:8%;bottom:5%;transform:rotate(180deg)}
.et-carte-art{position:absolute;left:18%;top:16%;width:64%;height:68%;display:flex;align-items:center;justify-content:center}
.et-masque{display:block;width:100%;height:100%}
img.et-masque{object-fit:contain}

.et-carte-dos{background:var(--eventail) 50% 50% / calc(var(--h) * .2) calc(var(--h) * .2) #0A1A21;display:flex;align-items:center;justify-content:center}
.et-carte-dos::before{content:"";position:absolute;left:6%;top:4.5%;right:6%;bottom:4.5%;border-radius:calc(var(--h) * .045);border:2px solid var(--laiton);opacity:.85}
.et-carte-dos::after{content:"";position:absolute;left:50%;top:50%;width:calc(var(--h) * .46);height:calc(var(--h) * .46);margin:calc(var(--h) * -.23) 0 0 calc(var(--h) * -.23);border-radius:50%;background:#0A1A21;border:2px solid var(--laiton)}
.et-carte-dos .et-picto{position:relative;z-index:1;font-size:calc(var(--h) * .34);color:var(--or)}


.et-mini .et-carte-face,.et-mini .et-carte-dos{border-width:2px;border-radius:calc(var(--h) * .12);box-shadow:0 3px 0 var(--encre)}
.et-mini .et-carte-face::before{display:none}
.et-carte-rang{position:absolute;left:0;right:0;top:7%;text-align:center;font-family:var(--titre);font-weight:400;font-size:calc(var(--h) * .46);line-height:1;color:var(--cm)}
.et-carte-signe{position:absolute;left:50%;bottom:9%;font-size:calc(var(--h) * .32);margin-left:calc(var(--h) * -.16);color:var(--cm)}


.et-toi .et-carte-face{box-shadow:0 0 0 4px var(--lagon),0 calc(var(--h) * .034 + 4px) 0 4px var(--encre)}
.et-mini.et-toi .et-carte-face{box-shadow:0 0 0 3px var(--lagon),0 6px 0 var(--encre)}

.et-tombe .et-carte-face,.et-arrete .et-carte-face,.et-rendu .et-carte-face{filter:grayscale(1) brightness(.6)}
.et-carte.et-tombe{transform:rotate(7deg)}
.et-carte-badge{position:absolute;right:calc(var(--h) * -.1);bottom:calc(var(--h) * -.08);width:calc(var(--h) * .38);height:calc(var(--h) * .38);min-width:20px;min-height:20px;
  border-radius:50%;border:2px solid var(--encre);display:flex;align-items:center;justify-content:center;font-size:calc(var(--h) * .22);z-index:2}
.et-b-tombe{background:var(--alerte);color:var(--encre)}
.et-b-arrete{background:var(--police-clair);color:var(--encre)}
.et-b-rendu{background:var(--craie);color:var(--encre)}
.et-b-abord{background:var(--lagon);color:var(--encre)}
.et-b-etoile{right:auto;bottom:auto;left:calc(var(--h) * -.12);top:calc(var(--h) * -.1);background:var(--encre);color:var(--or)}
.et-carte-chef{position:absolute;left:50%;top:calc(var(--h) * -.06);transform:translateX(-50%);height:24px;padding:0 9px;border-radius:8px;display:inline-flex;align-items:center;
  background:var(--or);border:2px solid var(--encre);font-family:var(--titre);font-size:12px;letter-spacing:.08em;color:var(--encre);z-index:2;text-transform:uppercase}
.et-carte-touche{position:absolute;left:50%;bottom:calc(var(--h) * -.09);margin-left:-20px;z-index:2}


@keyframes et-tombe-haut{from{opacity:0;transform:translateY(-46px)}to{opacity:1;transform:none}}
@keyframes et-monte{from{opacity:0;transform:translateY(34px)}to{opacity:1;transform:none}}
@keyframes et-claque{0%{opacity:0;transform:scale(1.9)}55%{opacity:1;transform:scale(.95)}100%{opacity:1;transform:scale(1)}}
@keyframes et-pop{0%{transform:scale(.5);opacity:0}60%{transform:scale(1.14);opacity:1}100%{transform:scale(1);opacity:1}}
@keyframes et-bat{0%{transform:scale(1)}30%{transform:scale(1.09)}100%{transform:scale(1)}}
@keyframes et-fondu{from{opacity:0}to{opacity:1}}
@keyframes et-part{to{opacity:0;transform:translateY(-18px)}}
@keyframes et-reflet{from{transform:translateX(-140%) skewX(-18deg)}to{transform:translateX(340%) skewX(-18deg)}}
.et-ecran.et-part{animation:et-part .3s ease-in both}


.et-chiffre{top:20px}
.et-chiffre-col{display:flex;flex-direction:column;align-items:center}
.et-chiffre-lab{font-family:var(--titre);font-size:27px;line-height:1;letter-spacing:.15em;color:var(--camp);--trait:7px;--chute:3px;margin-bottom:2px}
.et-chiffre-nb{position:relative;display:flex;align-items:flex-start;font-family:var(--titre);font-size:128px;line-height:.98;color:var(--craie);--trait:15px;--chute:9px}
.et-chiffre-nb .et-c{display:block;width:.66em;text-align:center}
.et-chiffre-nb .et-c.et-contour::before{left:0;right:0;text-align:center}
.et-chiffre-nb .et-c-deux{width:.36em}

.et-urgent .et-chiffre-nb,.et-urgent .et-chiffre-lab{color:var(--alerte-clair)}
.et-chiffre-nb.et-bat{animation:et-bat .38s ease-out both}

.et-chiffre-mot{display:none;font-family:var(--titre);font-size:64px;line-height:1;letter-spacing:.03em;color:var(--camp);--trait:10px;--chute:6px;margin-top:4px}
.et-mot .et-chiffre-mot{display:inline-block}
.et-mot .et-chiffre-nb,.et-mot .et-chiffre-lab{display:none}
.et-mot.et-claque .et-chiffre-mot{animation:et-claque .5s var(--rebond) both}
.et-sans-chiffre .et-chiffre-nb,.et-sans-chiffre .et-chiffre-lab{display:none}

.et-change .et-chiffre-lab{animation:et-tombe-haut .4s var(--rebond) both}
.et-change .et-chiffre-nb{animation:et-claque .5s var(--rebond) both}

.et-chiffre-bonus{position:absolute;left:100%;top:34px;margin-left:18px;font-size:54px;line-height:1;color:var(--lagon);--trait:9px;--chute:5px;opacity:0}
.et-arret .et-bonus-la .et-chiffre-bonus{opacity:1}
.et-bonus-la .et-chiffre-bonus{animation:et-bonus 1.9s ease-in-out both}
@keyframes et-bonus{0%{opacity:0;transform:translate(70px,60px) scale(.6)}18%{opacity:1;transform:translate(0,0) scale(1.1)}26%{transform:scale(1)}74%{opacity:1;transform:translate(0,0) scale(1)}100%{opacity:0;transform:translate(-150px,6px) scale(.45)}}


.et-objectif{position:relative;display:flex;align-items:center;gap:12px;height:50px;padding:0 22px 0 14px;margin-top:12px;border-radius:17px;
  background:rgba(7,17,27,.88);border:2px solid var(--camp);box-shadow:0 5px 0 rgba(3,8,13,.75);font-size:24px;font-weight:600;color:var(--craie);white-space:nowrap}
.et-sans-chiffre .et-objectif{margin-top:0}
.et-obj-fleche{display:flex;font-size:20px;color:var(--camp)}
.et-obj-dist{font-family:var(--titre);font-weight:400;font-size:22px;color:var(--camp);letter-spacing:.02em;margin-left:4px}
.et-obj-dist:empty{display:none}
.et-objectif.et-vide{display:none}

.et-obj-coche{display:none;font-size:22px;color:var(--encre)}
.et-objectif.et-fait{background:var(--turquoise);border-color:var(--encre);color:var(--encre);animation:et-bat .4s ease-out both}
.et-objectif.et-fait .et-obj-fleche,.et-objectif.et-fait .et-obj-dist{display:none}
.et-objectif.et-fait .et-obj-coche{display:flex}
.et-objectif.et-nouveau{animation:et-tombe-haut .42s var(--rebond) both}
.et-chiffre.et-entre .et-chiffre-col{animation:et-tombe-haut .5s var(--rebond) both}



.et-equipe{left:36px;top:296px}
.et-eq-rang{display:flex;align-items:flex-start;gap:12px}
.et-eq-place{display:flex;flex-direction:column;align-items:center;gap:9px;width:58px}
.et-eq-nom{max-width:74px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;font-size:14px;font-weight:700;line-height:1;color:var(--craie);
  text-shadow:0 2px 0 var(--encre),1px 1px 0 var(--encre),-1px 1px 0 var(--encre),1px -1px 0 var(--encre),-1px -1px 0 var(--encre)}
.et-eq-place.et-toi .et-eq-nom{color:var(--lagon)}
.et-eq-place.et-hors .et-eq-nom{color:rgba(201,214,210,.6)}
.et-eq-place.et-secoue{animation:et-eq-secoue .45s ease-in-out both}
@keyframes et-eq-secoue{0%{transform:none}20%{transform:translateX(-6px) rotate(-5deg)}45%{transform:translateX(6px) rotate(5deg)}70%{transform:translateX(-3px)}100%{transform:none}}
.et-equipe.et-entre .et-eq-place{animation:et-pop .4s var(--rebond) both}
.et-equipe.et-entre .et-eq-place:nth-child(2){animation-delay:.06s}
.et-equipe.et-entre .et-eq-place:nth-child(3){animation-delay:.12s}
.et-equipe.et-entre .et-eq-place:nth-child(4){animation-delay:.18s}
.et-equipe.et-entre .et-eq-place:nth-child(5){animation-delay:.24s}
.et-equipe.et-entre .et-eq-place:nth-child(6){animation-delay:.3s}


.et-sac{bottom:26px}
.et-sac-boite{position:relative;display:flex;align-items:center;gap:20px;height:128px;padding:0 30px 0 16px;border-radius:30px;
  background:linear-gradient(180deg,rgba(7,17,27,.5) 0%,rgba(7,17,27,.9) 100%);border:2px solid rgba(255,209,102,.5);box-shadow:0 6px 0 rgba(3,8,13,.75)}
.et-sac-image{position:relative;width:168px;height:124px;flex:none;margin-top:-22px}
.et-sac-image::before{content:"";position:absolute;left:-10px;top:10px;width:188px;height:130px;border-radius:50%;background:radial-gradient(closest-side,rgba(255,209,102,.34),rgba(255,209,102,0))}
.et-sac-dessin{position:absolute;left:0;bottom:0;width:168px;height:124px;transform-origin:50% 100%}
.et-sac-t1{transform:scale(.74)}
.et-sac-t2{transform:scale(.88)}
.et-sac-t3{transform:scale(1)}
.et-sac-col{display:flex;flex-direction:column;align-items:flex-start;gap:8px}
.et-sac-montant{font-size:50px;line-height:1;--trait:8px;--chute:4px}
.et-sac-pieces{display:flex;gap:7px}
.et-sac-pieces i{display:block;width:26px;height:13px;border-radius:5px;border:2px solid var(--encre);background:rgba(244,247,243,.16);box-shadow:0 2px 0 var(--encre)}
.et-sac-pieces i.et-pleine{background:linear-gradient(180deg,#FFEDB8,var(--or) 55%,var(--or-2))}
.et-sac-pieces i.et-vient{animation:et-pop .4s var(--rebond) both}

.et-sac-pieces.et-serre{gap:4px}
.et-sac-pieces.et-serre i{width:13px}

.et-sac-gain{position:absolute;left:16px;bottom:140px;width:168px;text-align:center;font-size:34px;line-height:1;--trait:7px;--chute:4px;opacity:0;white-space:nowrap}
.et-sac-gain.et-contour::before{left:0;right:0;text-align:center}
.et-gagne .et-sac-gain{animation:et-sac-gain .85s ease-in both}
.et-arret .et-gagne .et-sac-gain{opacity:1}
@keyframes et-sac-gain{0%{opacity:0;transform:translateY(-70px) scale(1.25)}22%{opacity:1;transform:translateY(-24px) scale(1)}70%{opacity:1;transform:translateY(-10px)}100%{opacity:0;transform:translateY(46px) scale(.5)}}
.et-gagne .et-sac-image{animation:et-sac-gonfle .5s var(--rebond) .55s both}
@keyframes et-sac-gonfle{0%{transform:none}40%{transform:scale(1.16,.9)}100%{transform:none}}

.et-sac-mot{display:none;height:28px;padding:0 12px;border-radius:9px;background:var(--or);border:2px solid var(--encre);font-family:var(--titre);font-size:15px;letter-spacing:.08em;color:var(--encre);align-items:center;text-transform:uppercase}
.et-plein-sac .et-sac-mot{display:inline-flex}
.et-plein-sac .et-sac-pieces{display:none}

.et-sac-etoile{display:none;position:absolute;left:-74px;top:-34px;width:150px;height:150px}
.et-sac-etoile .et-diamant{width:150px;height:150px}
.et-porte-etoile .et-sac-etoile{display:block}
.et-porte-etoile .et-sac-boite{border-color:var(--lagon);margin-left:70px}
.et-porte-etoile.et-entre-etoile .et-sac-etoile{animation:et-claque .55s var(--rebond) both}
.et-sac-mains{display:none;align-items:center;gap:8px;font-size:18px;font-weight:700;color:var(--lagon)}
.et-porte-etoile .et-sac-mains{display:flex}
.et-porte-etoile .et-sac-pieces{display:none}
.et-sac.et-entre .et-sac-boite{animation:et-monte .45s var(--rebond) both}


.et-invite{left:0;right:0;top:590px}
.et-invite-boite{display:flex;flex-direction:column;align-items:center;gap:14px;width:520px;margin:0 auto}
.et-anneau{position:relative;width:124px;height:124px;border-radius:50%;background:radial-gradient(circle,rgba(7,17,27,.9) 0%,rgba(7,17,27,.78) 62%,rgba(7,17,27,0) 72%);display:flex;align-items:center;justify-content:center}
.et-anneau>svg{position:absolute;left:0;top:0;width:124px;height:124px;transform:rotate(-90deg)}
.et-an-bord{fill:none;stroke:var(--encre);stroke-width:19}
.et-an-fond{fill:none;stroke:rgba(244,247,243,.2);stroke-width:11}
.et-an-plein{fill:none;stroke:var(--teinte,var(--lagon));stroke-width:11;stroke-linecap:round;stroke-dasharray:314.16;stroke-dashoffset:314.16;transition:stroke-dashoffset .18s ease-out}
.et-anneau .et-touche{position:relative;width:52px;height:52px;font-size:26px;border-radius:14px}
.et-tenu .et-anneau .et-touche{transform:translateY(3px);box-shadow:0 1px 0 var(--encre)}
.et-invite-texte{display:flex;flex-direction:column;align-items:center;gap:6px}
.et-invite-quoi{display:inline-flex;align-items:center;height:50px;padding:0 22px;border-radius:17px;background:rgba(7,17,27,.9);border:2px solid var(--teinte,var(--lagon));box-shadow:0 5px 0 rgba(3,8,13,.75);
  font-family:var(--titre);font-size:25px;letter-spacing:.02em;color:var(--craie);white-space:nowrap}
.et-invite-plus{font-size:18px;font-weight:600;color:var(--craie);white-space:nowrap;
  text-shadow:0 2px 0 var(--encre),1px 1px 0 var(--encre),-1px 1px 0 var(--encre),1px -1px 0 var(--encre),-1px -1px 0 var(--encre)}
.et-invite-plus:empty{display:none}

.et-invite.et-t-or{--teinte:var(--or)}
.et-invite.et-t-braise{--teinte:var(--braise)}
.et-invite.et-t-bleu{--teinte:var(--police-clair)}
.et-invite.et-t-blanc{--teinte:var(--craie)}
.et-invite.et-t-rouge{--teinte:var(--alerte-clair)}

.et-an-eclat{position:absolute;left:0;top:0;width:124px;height:124px;border-radius:50%;border:8px solid var(--teinte,var(--lagon));opacity:0}
.et-fait .et-an-eclat{animation:et-an-eclat .5s ease-out both}
@keyframes et-an-eclat{0%{opacity:.9;transform:scale(.9)}100%{opacity:0;transform:scale(1.7)}}
.et-an-coche{display:none;position:relative;font-size:54px;color:var(--teinte,var(--lagon))}
.et-fait .et-an-coche{display:block;animation:et-pop .35s var(--rebond) both}
.et-fait .et-anneau .et-touche{display:none}

.et-invite.et-simple .et-anneau>svg,.et-invite.et-simple .et-an-eclat{display:none}
.et-invite.et-simple .et-anneau{width:84px;height:84px}
.et-invite.et-entre .et-invite-boite{animation:et-pop .3s var(--rebond) both}


.et-radio{left:36px;top:150px;width:470px}
.et-radio-boite{display:flex;align-items:flex-start;gap:14px;padding:13px 18px 15px 13px;border-radius:22px;border:var(--contour);
  background:linear-gradient(180deg,rgba(20,56,67,.96),rgba(15,42,51,.96));box-shadow:inset 0 2px 0 rgba(255,255,255,.1),0 6px 0 var(--encre)}
.et-radio-rond{position:relative;flex:none;width:54px;height:54px;border-radius:16px;border:3px solid var(--encre);background:var(--encre);box-shadow:0 0 0 3px var(--lagon);display:flex;align-items:center;justify-content:center;font-size:30px;color:var(--lagon);overflow:hidden}
.et-radio-rond img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover}
.et-radio-col{display:flex;flex-direction:column;gap:5px;min-width:0;flex:1}
.et-radio-qui{display:flex;align-items:center;gap:12px;font-family:var(--titre);font-size:17px;letter-spacing:.08em;color:var(--lagon);line-height:1;text-transform:uppercase}
.et-radio-qui small{font-family:var(--texte);font-size:14px;font-weight:700;letter-spacing:.04em;color:var(--craie-2);text-transform:none}
.et-radio-dit{font-size:22px;line-height:1.24;font-weight:500;color:var(--craie)}
.et-radio-dit .et-a-dire{color:rgba(244,247,243,.36)}
.et-radio.et-entre .et-radio-boite{animation:et-radio-vient .4s var(--rebond) both}
@keyframes et-radio-vient{from{opacity:0;transform:translateX(-60px)}to{opacity:1;transform:none}}


.et-scene{left:0;top:0;width:100%;height:100%}
.et-bande{position:absolute;left:0;width:100%;background:var(--encre);display:none}
.et-bande-haut{top:0;height:96px;border-bottom:2px solid var(--camp)}
.et-bande-bas{bottom:0;height:110px;border-top:2px solid var(--camp)}
.et-bandes .et-bande{display:block}
.et-bandes-entre .et-bande-haut{animation:et-bande-haut .55s var(--glisse) both}
.et-bandes-entre .et-bande-bas{animation:et-bande-bas .55s var(--glisse) both}
@keyframes et-bande-haut{from{transform:translateY(-100%)}to{transform:none}}
@keyframes et-bande-bas{from{transform:translateY(100%)}to{transform:none}}

.et-bord{position:absolute;left:0;top:0;width:100%;height:100%;opacity:0}
.et-bord-rouge .et-bord{box-shadow:inset 0 0 240px rgba(240,74,58,.85);opacity:.5}
.et-bord-bleu .et-bord{box-shadow:inset 0 0 240px rgba(91,155,232,.85);opacity:.5}
.et-bord-or .et-bord{box-shadow:inset 0 0 260px rgba(255,209,102,.8);opacity:.55}
.et-bord-blanc .et-bord{box-shadow:inset 0 0 220px rgba(244,247,243,.8);opacity:.45}
.et-bord-bat .et-bord{animation:et-bord-bat 1.4s ease-out both}
@keyframes et-bord-bat{0%{opacity:0}18%{opacity:1}48%{opacity:.35}68%{opacity:1}100%{opacity:.5}}

.et-eclair{position:absolute;left:0;top:0;width:100%;height:100%;opacity:0}
.et-eclair-blanc{background:radial-gradient(circle at 50% 52%,rgba(255,255,255,.9) 0%,rgba(255,255,255,0) 66%)}
.et-eclair-or{background:radial-gradient(circle at 50% 52%,rgba(255,237,184,.95) 0%,rgba(255,209,102,.35) 40%,rgba(255,209,102,0) 72%)}
.et-eclair-rouge{background:radial-gradient(circle at 50% 50%,rgba(255,120,100,.75) 0%,rgba(240,74,58,0) 70%)}
.et-eclair-joue{animation:et-eclair .9s ease-out both}
@keyframes et-eclair{0%{opacity:0}9%{opacity:1}100%{opacity:0}}
.et-arret .et-eclair-fixe{opacity:.6}


.et-paupiere{position:absolute;left:-4%;width:108%;height:56%;background:var(--encre);display:none}
.et-paupiere-haut{top:-56%;border-radius:0 0 50% 50%}
.et-paupiere-bas{bottom:-56%;border-radius:50% 50% 0 0}
.et-masque-pose .et-paupiere{display:block}
.et-masque-pose .et-paupiere-haut{animation:et-paupiere-haut .7s ease-in-out both}
.et-masque-pose .et-paupiere-bas{animation:et-paupiere-bas .7s ease-in-out both}
@keyframes et-paupiere-haut{0%{transform:none}45%{transform:translateY(96%)}60%{transform:translateY(96%)}100%{transform:none}}
@keyframes et-paupiere-bas{0%{transform:none}45%{transform:translateY(-96%)}60%{transform:translateY(-96%)}100%{transform:none}}


.et-lieu{position:absolute;left:48px;top:32px;display:none;align-items:center;gap:12px;font-size:20px;font-weight:600;color:var(--craie-2);letter-spacing:.02em}
.et-lieu i{display:block;width:12px;height:12px;border-radius:50%;background:var(--camp);box-shadow:0 0 0 4px var(--camp-ombre)}
.et-bandes .et-lieu{display:flex}
.et-lieu:empty{display:none}


.et-cerveau{left:0;top:0;width:100%;height:100%;align-items:center;justify-content:center}
.et-cerveau.et-la{display:flex}
.et-cv-panneau{width:1200px;height:636px;display:flex;pointer-events:auto}
.et-cv-gauche{position:relative;width:308px;flex:none;padding:26px 0 26px 26px;display:flex;flex-direction:column;gap:14px}
.et-cv-portrait{position:relative;width:282px;height:334px;flex:none;border-radius:22px;border:3px solid var(--encre);overflow:hidden;
  background:radial-gradient(90% 70% at 50% 28%,#2B6B78 0%,#143843 46%,#0B1F27 100%);box-shadow:0 0 0 4px var(--lagon),0 6px 0 4px var(--encre)}
.et-cv-portrait img{position:absolute;left:50%;bottom:-4px;width:296px;margin-left:-148px;display:block}
.et-cv-portrait::after{content:"";position:absolute;left:0;top:0;right:0;bottom:0;background:linear-gradient(180deg,rgba(127,232,220,.16) 0%,rgba(7,17,27,0) 34%,rgba(7,17,27,.72) 100%)}
.et-cv-nom{position:absolute;left:16px;bottom:12px;z-index:1;display:flex;align-items:center;gap:12px;font-family:var(--titre);font-size:25px;letter-spacing:.06em;color:var(--lagon);line-height:1;text-shadow:0 3px 0 var(--encre)}
.et-cv-dit{position:relative;flex:none;padding:16px 18px;border-radius:6px 20px 20px 20px;background:rgba(7,17,27,.62);border:2px solid rgba(127,232,220,.3);font-size:22px;line-height:1.3;font-weight:500;color:var(--craie);margin-top:4px}
.et-cv-dit .et-a-dire{color:rgba(244,247,243,.36)}

.et-cv-droite{flex:1;min-width:0;padding:26px 30px 26px 32px;display:flex;flex-direction:column}
.et-cv-tete{display:flex;align-items:center;gap:16px;height:52px;padding-right:58px}
.et-cv-titre{font-family:var(--titre);font-size:40px;line-height:1;letter-spacing:.02em;color:var(--craie);text-shadow:0 4px 0 var(--encre)}
.et-cv-compte{display:inline-flex;align-items:center;height:40px;padding:0 14px;border-radius:13px;background:var(--encre);font-family:var(--titre);font-size:23px;color:var(--lagon);letter-spacing:.04em}
.et-cv-compte.et-saute{animation:et-pop .4s var(--rebond) both}
.et-cv-delai{margin-left:auto;display:inline-flex;align-items:center;gap:8px;font-size:17px;font-weight:600;color:var(--craie-2)}
.et-cv-delai b{font-family:var(--titre);font-weight:400;font-size:19px;color:var(--craie);letter-spacing:.03em}
.et-cv-delai .et-picto{font-size:19px;color:var(--lagon)}
.et-cv-droite .et-filet{margin:16px 0 0}


.et-cv-cartes{display:flex;align-items:flex-start;padding:50px 40px 0 4px;flex:1}
.et-cv-place{position:relative;width:131px;flex:none;display:flex;flex-direction:column;align-items:flex-start;gap:32px;pointer-events:auto;cursor:pointer}
.et-cv-place .et-carte{transform:translateY(var(--bas,0px)) rotate(var(--penche,0deg));transition:transform .16s var(--rebond)}
.et-cv-place:nth-child(1){--penche:-5deg;--bas:12px}.et-cv-place:nth-child(2){--penche:-3deg;--bas:5px}.et-cv-place:nth-child(3){--penche:-1deg;--bas:0px}
.et-cv-place:nth-child(4){--penche:1deg;--bas:0px}.et-cv-place:nth-child(5){--penche:3deg;--bas:5px}.et-cv-place:nth-child(6){--penche:5deg;--bas:12px}
.et-cv-place.et-libre:hover .et-carte{transform:translateY(calc(var(--bas,0px) - 10px)) rotate(var(--penche,0deg))}
.et-cv-place.et-moi .et-carte{transform:translateY(-24px) rotate(var(--penche,0deg))}

.et-cv-place .et-carte-touche{left:62px;right:auto;bottom:auto;top:-20px;margin-left:0}

.et-cv-place:not(:last-child) .et-carte-art{left:7%;width:66%}
.et-cv-qui{display:flex;flex-direction:column;align-items:center;gap:5px;width:168px;min-height:48px}
.et-cv-qui b{max-width:126px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;font-size:18px;font-weight:700;color:var(--craie);line-height:1.1}
.et-cv-qui small{font-size:14px;font-weight:600;color:var(--craie-2);line-height:1.1;white-space:nowrap}
.et-cv-place.et-moi .et-cv-qui b{color:var(--lagon)}
.et-cv-place.et-libre .et-cv-qui b{color:var(--craie-2)}
.et-cv-place.et-libre .et-cv-qui small{color:rgba(201,214,210,.62)}
.et-cv-place.et-libre .et-carte-face{filter:saturate(.5) brightness(.8)}
.et-cv-place.et-vient .et-carte{animation:et-cv-pose .45s var(--rebond) both}
@keyframes et-cv-pose{0%{transform:translateY(-90px) rotate(-12deg);opacity:0}100%{opacity:1}}


.et-cv-bas{display:flex;align-items:flex-end;gap:18px;padding-top:6px}
.et-cv-coffre{display:flex;flex-direction:column;gap:6px}
.et-cv-coffre .et-argent{font-size:58px;line-height:1.05;--trait:8px;--chute:5px}
.et-cv-actions{margin-left:auto;display:flex;align-items:center;gap:14px}
.et-cv-attente{display:inline-flex;align-items:center;gap:10px;height:52px;padding:0 18px;border-radius:16px;background:rgba(7,17,27,.6);border:2px solid rgba(127,232,220,.3);font-size:19px;font-weight:600;color:var(--craie-2)}
.et-cv-refus{display:none;align-items:center;gap:12px;margin-top:14px;padding:12px 18px;border-radius:16px;background:rgba(240,106,90,.16);border:2px solid var(--alerte);font-size:20px;font-weight:600;color:#FFD2CB}
.et-cv-refus .et-picto{font-size:24px;color:var(--alerte-clair)}
.et-cv-refuse .et-cv-refus{display:flex}
.et-cv-refuse .et-cv-refus.et-secoue{animation:et-eq-secoue .45s ease-in-out both}

.et-cerveau.et-entre .et-cv-panneau{animation:et-cv-entre .45s var(--rebond) both}
@keyframes et-cv-entre{from{opacity:0;transform:translateY(40px) scale(.96)}to{opacity:1;transform:none}}
.et-cerveau.et-entre .et-cv-place{animation:et-monte .4s var(--rebond) both}
.et-cerveau.et-entre .et-cv-place:nth-child(2){animation-delay:.05s}.et-cerveau.et-entre .et-cv-place:nth-child(3){animation-delay:.1s}
.et-cerveau.et-entre .et-cv-place:nth-child(4){animation-delay:.15s}.et-cerveau.et-entre .et-cv-place:nth-child(5){animation-delay:.2s}
.et-cerveau.et-entre .et-cv-place:nth-child(6){animation-delay:.25s}


.et-fige{left:0;top:0;width:100%;height:100%;overflow:hidden}

.et-fg-trame{position:absolute;left:0;top:0;width:100%;height:100%;
  background:radial-gradient(circle,rgba(7,17,27,.34) 1.3px,rgba(7,17,27,0) 1.8px) 0 0/7px 7px,linear-gradient(90deg,rgba(7,17,27,.62) 0%,rgba(7,17,27,.2) 46%,rgba(7,17,27,0) 70%)}

.et-fg-rayons{position:absolute;right:-240px;top:50%;width:1500px;height:1500px;margin-top:-750px;border-radius:50%;opacity:.5;
  background:repeating-conic-gradient(from 4deg,var(--cm-clair) 0deg 5deg,rgba(0,0,0,0) 5deg 15deg);
  -webkit-mask-image:radial-gradient(circle,rgba(0,0,0,0) 18%,#000 30%,rgba(0,0,0,0) 68%);mask-image:radial-gradient(circle,rgba(0,0,0,0) 18%,#000 30%,rgba(0,0,0,0) 68%)}

.et-fg-bande{position:absolute;left:-40px;top:50%;width:1380px;height:268px;margin-top:22px;transform:rotate(-4deg);transform-origin:0 50%}
.et-fg-bande i{position:absolute;left:0;top:0;width:100%;height:100%;background:var(--encre);clip-path:polygon(0 0,100% 0,95% 100%,0 100%);-webkit-clip-path:polygon(0 0,100% 0,95% 100%,0 100%)}
.et-fg-bande i+i{left:0;top:9px;height:250px;width:99.2%;background:linear-gradient(180deg,var(--cm-clair) 0%,var(--cm) 100%)}
.et-fg-bande i+i+i{top:20px;height:6px;background:rgba(255,255,255,.4)}
.et-fg-texte{position:absolute;left:112px;top:50%;margin-top:-6px;transform:rotate(-4deg);transform-origin:0 50%}
.et-fg-nom{display:block;font-family:var(--titre);font-size:128px;line-height:1;white-space:nowrap;letter-spacing:.01em;color:var(--craie);--trait:18px;--chute:10px;text-transform:uppercase}
.et-fg-sous{display:flex;align-items:center;gap:14px;margin-top:22px}
.et-fg-carte-nom{display:inline-flex;align-items:center;gap:12px;height:56px;padding:0 22px 0 16px;border-radius:17px;background:var(--encre);font-family:var(--titre);font-size:30px;letter-spacing:.06em;color:var(--craie);text-transform:uppercase}
.et-fg-carte-nom .et-picto{font-size:28px;color:var(--cm-clair)}
.et-fg-gang{display:inline-flex;align-items:center;height:56px;padding:0 20px;border-radius:17px;background:rgba(244,247,243,.92);border:3px solid var(--encre);font-size:27px;font-weight:700;color:var(--encre)}
.et-fg-gang:empty{display:none}
.et-fg-la-carte{position:absolute;left:950px;top:50%;margin-top:-330px;transform:rotate(9deg)}

.et-fg-suite{position:absolute;right:56px;top:38px;display:flex;gap:9px}
.et-fg-suite i{display:block;width:26px;height:10px;border-radius:5px;background:rgba(244,247,243,.28)}
.et-fg-suite i.et-vu{background:var(--craie)}

.et-fige.et-entre .et-fg-bande{animation:et-fg-bande .28s var(--glisse) both}
@keyframes et-fg-bande{from{transform:rotate(-4deg) translateX(-110%)}to{transform:rotate(-4deg)}}
.et-fige.et-entre .et-fg-nom{animation:et-claque .32s var(--rebond) .1s both}
.et-fige.et-entre .et-fg-sous{animation:et-monte .3s var(--rebond) .2s both}
.et-fige.et-entre .et-fg-la-carte{animation:et-fg-carte .36s var(--rebond) .16s both}
@keyframes et-fg-carte{0%{opacity:0;transform:rotate(-22deg) scale(1.7)}100%{opacity:1;transform:rotate(9deg)}}
.et-fige.et-entre .et-fg-rayons{animation:et-fg-rayons .6s ease-out both}
@keyframes et-fg-rayons{from{opacity:0;transform:rotate(-20deg) scale(.7)}to{opacity:.5;transform:none}}


.et-fg-titre{display:none;position:absolute;left:0;top:0;width:100%;height:100%;flex-direction:column;align-items:center;justify-content:center}
.et-fg-mode-titre .et-fg-titre{display:flex}
.et-fg-mode-titre .et-fg-bande,.et-fg-mode-titre .et-fg-texte,.et-fg-mode-titre .et-fg-la-carte,.et-fg-mode-titre .et-fg-suite,.et-fg-mode-titre .et-fg-rayons{display:none}
.et-fg-mode-titre .et-fg-trame{background:radial-gradient(60% 56% at 50% 46%,rgba(7,17,27,.74) 0%,rgba(7,17,27,.34) 62%,rgba(7,17,27,0) 100%)}

.et-fg-ciel{position:absolute;left:0;top:96px;width:100%;height:874px;overflow:hidden}
.et-fg-astre{position:absolute;left:50%;top:50%;width:1240px;height:1240px;margin:-686px 0 0 -620px;color:var(--or);opacity:.3}
.et-fg-astre .et-picto{width:100%;height:100%}
.et-fg-t1{position:relative;font-family:var(--titre);font-size:104px;line-height:1;letter-spacing:.06em;color:var(--craie);--trait:16px;--chute:9px}
.et-fg-t2{position:relative;font-family:var(--titre);font-size:206px;line-height:1.04;letter-spacing:.02em;color:var(--or);--trait:24px;--chute:14px;margin-top:-4px}
.et-fg-main{position:relative;display:flex;justify-content:center;margin-top:26px;height:210px}
.et-fg-main .et-carte{margin:0 -16px;transform-origin:50% 150%}
.et-fg-mode-titre.et-entre .et-fg-t1{animation:et-tombe-haut .4s var(--rebond) both}
.et-fg-mode-titre.et-entre .et-fg-t2{animation:et-claque .5s var(--rebond) .18s both}
.et-fg-mode-titre.et-entre .et-fg-astre{animation:et-fg-astre .9s ease-out .1s both}
@keyframes et-fg-astre{from{opacity:0;transform:rotate(-40deg) scale(.4)}to{opacity:.3;transform:none}}
.et-fg-mode-titre.et-entre .et-fg-main .et-carte{animation:et-fg-donne .4s var(--rebond) both}
.et-fg-mode-titre.et-entre .et-fg-main .et-carte:nth-child(1){animation-delay:.5s}.et-fg-mode-titre.et-entre .et-fg-main .et-carte:nth-child(2){animation-delay:.56s}
.et-fg-mode-titre.et-entre .et-fg-main .et-carte:nth-child(3){animation-delay:.62s}.et-fg-mode-titre.et-entre .et-fg-main .et-carte:nth-child(4){animation-delay:.68s}
.et-fg-mode-titre.et-entre .et-fg-main .et-carte:nth-child(5){animation-delay:.74s}.et-fg-mode-titre.et-entre .et-fg-main .et-carte:nth-child(6){animation-delay:.8s}
@keyframes et-fg-donne{from{opacity:0;margin-top:120px}to{opacity:1;margin-top:0}}


.et-carton{top:250px}
.et-ct-boite{position:relative;display:flex;align-items:center;gap:14px;padding:13px 25px 14px 14px;border-radius:18px;border:3px solid var(--encre);
  box-shadow:inset 0 2px 0 rgba(255,255,255,.4),var(--ombre-dure),var(--ombre-douce);color:var(--encre)}
.et-ct-rouge .et-ct-boite{background:linear-gradient(180deg,#FFA79A 0%,var(--alerte) 100%)}
.et-ct-lagon .et-ct-boite{background:linear-gradient(180deg,#B6F6EC 0%,var(--turquoise) 100%)}
.et-ct-or .et-ct-boite{background:linear-gradient(180deg,#FFEDB8 0%,var(--or) 50%,var(--or-2) 100%)}
.et-ct-bleu .et-ct-boite{background:linear-gradient(180deg,#B5D4FA 0%,var(--police) 100%)}
.et-ct-blanc .et-ct-boite{background:linear-gradient(180deg,#FFFFFF 0%,#D5E0DA 100%)}
.et-ct-encre .et-ct-boite{background:var(--panneau);color:var(--craie);box-shadow:inset 0 2px 0 rgba(255,255,255,.12),var(--ombre-dure),var(--ombre-douce)}
.et-ct-ico{flex:none;width:50px;height:50px;border-radius:14px;background:var(--encre);display:flex;align-items:center;justify-content:center;font-size:29px;color:var(--craie)}
.et-ct-or .et-ct-ico{color:var(--or)}.et-ct-lagon .et-ct-ico{color:var(--lagon)}.et-ct-rouge .et-ct-ico{color:var(--alerte-clair)}.et-ct-bleu .et-ct-ico{color:var(--police-clair)}
.et-ct-ico .et-diamant{width:43px;height:43px}
.et-ct-titre{font-family:var(--titre);font-size:30px;line-height:1;letter-spacing:.03em;text-transform:uppercase;white-space:nowrap}
.et-ct-ligne{margin-top:6px;font-size:16px;font-weight:600;line-height:1.2;white-space:nowrap;opacity:.9}
.et-ct-ligne:empty{display:none}
.et-carton.et-entre .et-ct-boite{animation:et-ct-entre .5s var(--rebond) both}
@keyframes et-ct-entre{from{opacity:0;transform:translateY(-46px) scale(1.08)}to{opacity:1;transform:none}}


.et-coffre{left:0;top:0;width:100%;height:100%}
.et-cf-verrous{position:absolute;left:0;right:0;top:148px;display:flex;justify-content:center;gap:14px}
.et-cf-verrous i{position:relative;display:block;width:46px;height:46px;border-radius:50%;border:3px solid var(--encre);
  background:radial-gradient(circle at 36% 30%,#8FA0AE 0%,#4A5A68 55%,#1F2A34 100%);box-shadow:0 5px 0 var(--encre)}
.et-cf-verrous i::after{content:"";position:absolute;left:50%;top:50%;width:16px;height:16px;margin:-8px 0 0 -8px;border-radius:50%;background:var(--encre)}
.et-cf-verrous i.et-saute{background:radial-gradient(circle at 36% 30%,#FFF6D6 0%,var(--or) 50%,var(--or-2) 100%)}
.et-cf-verrous i.et-saute::after{background:#FFF6D6;box-shadow:0 0 0 4px rgba(255,209,102,.45)}
.et-cf-verrous i.et-vient{animation:et-cf-choc .34s var(--rebond) both}
@keyframes et-cf-choc{0%{transform:scale(1.9)}100%{transform:scale(1)}}

.et-cf-montant{display:none;position:absolute;left:0;right:0;top:50%;margin-top:-170px;flex-direction:column;align-items:center}
.et-cf-ouvert .et-cf-montant{display:flex}
.et-cf-astre{position:absolute;left:50%;top:50%;width:1100px;height:1100px;margin:-520px 0 0 -550px;border-radius:50%;opacity:.55;
  background:repeating-conic-gradient(from 0deg,rgba(255,237,184,.5) 0deg 3deg,rgba(0,0,0,0) 3deg 11.25deg);
  -webkit-mask-image:radial-gradient(circle,#000 0%,rgba(0,0,0,.5) 26%,rgba(0,0,0,0) 62%);mask-image:radial-gradient(circle,#000 0%,rgba(0,0,0,.5) 26%,rgba(0,0,0,0) 62%)}
.et-cf-lab{position:relative;font-family:var(--titre);font-size:40px;letter-spacing:.16em;color:var(--craie);--trait:9px;--chute:5px}
.et-cf-somme{position:relative;font-size:176px;line-height:1.08;--trait:22px;--chute:13px;margin-top:6px}
.et-cf-ouvert.et-claque .et-cf-lab{animation:et-tombe-haut .4s var(--rebond) both}
.et-cf-ouvert.et-claque .et-cf-somme{animation:et-claque .55s var(--rebond) .12s both}
.et-cf-ouvert.et-claque .et-cf-astre{animation:et-cf-astre 1s ease-out both}
@keyframes et-cf-astre{from{opacity:0;transform:scale(.3) rotate(-30deg)}to{opacity:.55;transform:none}}


.et-vol{left:0;right:0;bottom:150px}
.et-vol-col{display:flex;flex-direction:column;align-items:center;width:100%}
.et-vol-lab{font-family:var(--titre);font-size:34px;letter-spacing:.18em;color:var(--craie);--trait:8px;--chute:4px}
.et-vol-somme{font-size:150px;line-height:1.06;--trait:20px;--chute:12px}
.et-vol-parts{display:none;align-items:flex-start;justify-content:center;gap:34px;margin-top:22px}
.et-vol-partage .et-vol-parts{display:flex}
.et-vol-partage .et-vol-somme{font-size:92px;--trait:14px;--chute:8px}
.et-vol-partage .et-vol-lab{font-size:26px}
.et-vol-part{display:flex;flex-direction:column;align-items:center;gap:12px}
.et-vol-part>b{font-size:20px;font-weight:700;color:var(--craie);text-shadow:0 2px 0 var(--encre),1px 1px 0 var(--encre),-1px 1px 0 var(--encre),1px -1px 0 var(--encre),-1px -1px 0 var(--encre)}
.et-vol-part.et-toi>b{color:var(--lagon)}
.et-vol-part .et-argent{font-size:38px;line-height:1;--trait:8px;--chute:4px}
.et-vol.et-entre .et-vol-col{animation:et-monte .5s var(--rebond) both}
.et-vol-partage.et-part-joue .et-vol-part{animation:et-pop .45s var(--rebond) both}
.et-vol-partage.et-part-joue .et-vol-part:nth-child(2){animation-delay:.12s}
.et-vol-partage.et-part-joue .et-vol-part:nth-child(3){animation-delay:.24s}
.et-vol-partage.et-part-joue .et-vol-part:nth-child(4){animation-delay:.36s}
.et-vol-partage.et-part-joue .et-vol-part:nth-child(5){animation-delay:.48s}
.et-vol-partage.et-part-joue .et-vol-part:nth-child(6){animation-delay:.6s}


.et-fin{left:0;top:0;width:100%;height:100%;align-items:center;justify-content:center}
.et-fin.et-la{display:flex}

.et-fin-carte{width:980px;text-align:center;pointer-events:auto;zoom:.78}
.et-fin-sobre .et-fin-carte{width:760px}
.et-fin-bandeau{height:74px;margin:-3px -3px 0;border-radius:var(--r-panneau) var(--r-panneau) 0 0;border:3px solid var(--encre);display:flex;align-items:center;justify-content:center;gap:16px;
  font-family:var(--titre);font-size:30px;letter-spacing:.1em;text-transform:uppercase;color:var(--encre);box-shadow:inset 0 2px 0 rgba(255,255,255,.45)}
.et-fin-bandeau .et-picto{font-size:30px}
.et-fin-or .et-fin-bandeau{background:linear-gradient(180deg,#FFEDB8 0%,var(--or) 55%,var(--or-2) 100%)}
.et-fin-bleu .et-fin-bandeau{background:linear-gradient(180deg,#B5D4FA 0%,var(--police-clair) 45%,var(--police) 100%)}
.et-fin-sobre .et-fin-bandeau{background:rgba(7,17,27,.55);color:var(--craie);box-shadow:none;border-color:var(--encre)}
.et-fin-corps{position:relative;padding:20px 40px 28px}
.et-fin-gros{position:relative;font-size:118px;line-height:1.06;--trait:16px;--chute:9px}
.et-fin-gros:empty{display:none}
.et-fin-tampon{position:absolute;right:-30px;top:-24px;z-index:3;background:var(--ardoise-2);box-shadow:0 5px 0 var(--encre);display:inline-flex;flex-direction:column;align-items:center;padding:9px 16px;border:4px solid #FF7A66;border-radius:14px;color:#FF7A66;
  font-family:var(--titre);line-height:1;transform:rotate(8deg);text-transform:uppercase}
.et-fin-tampon b{font-weight:400;font-size:32px;letter-spacing:.04em}
.et-fin-tampon small{font-family:var(--texte);font-weight:700;font-size:13px;letter-spacing:.14em;margin-top:5px}
.et-fin-titre{font-family:var(--titre);font-size:60px;line-height:1.05;color:var(--craie);text-shadow:0 5px 0 var(--encre);letter-spacing:.02em}
.et-fin-titre:empty{display:none}
.et-fin-ligne{margin-top:8px;font-size:25px;font-weight:600;color:var(--craie)}
.et-fin-ligne:empty{display:none}
.et-fin-detail{display:inline-flex;margin:16px auto 0;border-radius:18px;background:var(--encre);padding:6px 8px}
.et-fin-detail:empty{display:none}
.et-fin-detail div{padding:10px 26px;font-size:18px;font-weight:600;color:var(--craie-2);border-right:2px solid rgba(201,214,210,.14);white-space:nowrap}
.et-fin-detail div:last-child{border-right:none}
.et-fin-detail b{display:block;font-family:var(--titre);font-weight:400;font-size:28px;color:var(--craie);margin-top:3px;letter-spacing:.02em}
.et-fin-detail .et-d-or b{color:var(--or)}
.et-fin-equipe{display:flex;justify-content:center;gap:22px;margin-top:20px}
.et-fin-equipe:empty{display:none}
.et-fin-membre{display:flex;flex-direction:column;align-items:center;gap:10px;width:92px}
.et-fin-membre>b{max-width:100px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;font-size:16px;font-weight:700;color:var(--craie)}
.et-fin-membre.et-hors>b{color:rgba(201,214,210,.55)}
.et-fin-noms{display:flex;flex-wrap:wrap;justify-content:center;gap:10px;margin-top:20px}
.et-fin-noms:empty{display:none}
.et-fin-noms span{display:inline-flex;align-items:center;gap:9px;height:42px;padding:0 16px 0 12px;border-radius:13px;background:rgba(91,155,232,.18);border:2px solid var(--police);font-size:19px;font-weight:700;color:var(--craie)}
.et-fin-noms .et-picto{font-size:20px;color:var(--police-clair)}
.et-fin-avis{display:inline-flex;align-items:center;gap:12px;margin-top:18px;padding:11px 20px 11px 14px;border-radius:16px;font-size:20px;font-weight:600;text-align:left}
.et-fin-avis:empty{display:none}
.et-fin-avis .et-picto{font-size:26px;flex:none}
.et-avis-rouge{background:rgba(240,106,90,.16);border:2px solid var(--alerte);color:#FFD2CB}
.et-avis-rouge .et-picto{color:var(--alerte-clair)}
.et-avis-lagon{background:rgba(127,232,220,.12);border:2px solid rgba(127,232,220,.5);color:var(--craie)}
.et-avis-lagon .et-picto{color:var(--lagon)}
.et-avis-bleu{background:rgba(91,155,232,.16);border:2px solid var(--police);color:var(--craie)}
.et-avis-bleu .et-picto{color:var(--police-clair)}
.et-fin-actions{display:flex;justify-content:center;gap:16px;margin-top:22px}

.et-fin.et-entre .et-fin-carte{animation:et-cv-entre .5s var(--rebond) both}
.et-fin-tampon.et-pose{animation:et-fin-tampon .5s var(--rebond) both}
@keyframes et-fin-tampon{0%{opacity:0;transform:rotate(8deg) scale(2.3)}60%{opacity:1;transform:rotate(10deg) scale(.95)}100%{transform:rotate(8deg) scale(1)}}

.et-fin-pieces{position:absolute;left:50%;top:110px;width:0;height:0}
.et-fin-piece{position:absolute;left:-22px;top:-22px;width:44px;height:44px;border-radius:50%;border:3px solid var(--encre);box-shadow:0 4px 0 rgba(0,0,0,.4);
  background:radial-gradient(circle at 35% 30%,#FF]=]

