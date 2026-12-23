-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/cl_ordi_web_5.lua


KvnEntreprises = KvnEntreprises or {}
KvnEntreprises.OrdiWeb = KvnEntreprises.OrdiWeb or {}
KvnEntreprises.OrdiWeb.n = 5
KvnEntreprises.OrdiWeb.empreinte = "a3494ce609d3"
KvnEntreprises.OrdiWeb[5] = [==[span>Niveau ' + lvS + '</span></div><div class="barre"><i style="width:' + Math.round(part * 100) + '%"></i></div>' +
        '<div class="petit">' + (lvS - n) + ' niveau' + (lvS - n > 1 ? 'x' : '') + ' encore : il remplace le tien tout seul, au même endroit.</div></div>'
      : '<div class="bu-suivant"><span class="tuile-ic grand or">' + ic('couronne') + '</span><div><div class="titre-p">' + esc(court2(noms[pal - 1] || 'Bureau')) + '</div><div class="texte">Tu as le dernier modèle de bureau de ton domaine.</div></div></div>') +
    '<div class="bu-aide">' +
      '<div class="bu-a"><span class="touche">E</span><span>Sur ton bureau : tu t\'assois et l\'ordi s\'allume.</span></div>' +
      '<div class="bu-a"><span class="touche">F4</span><span>' + ((X().tablette || {}).a ? 'Ta tablette ouvre ce même ordi partout : prends-la en main et clique.'
        : 'La tablette (Entités, Entreprise' + ((X().tablette || {}).prix ? ', ' + fmt((X().tablette || {}).prix) + ' $' : '') + ') ouvre ce même ordi partout.') + '</span></div>' +
    '</div></div>';
  return { titre: 'Mon entreprise', corps: gauche + droite };
}


function montantRevente() {
  var e = E(), a = X().achat || {};
  var part = a.kristaux ? 0 : Math.floor(nb(a.prix) * nb((C().revente || {}).part));
  var caisse = Math.max(0, Math.floor(nb(e.caisse)));
  return { total: part + caisse, part: part, caisse: caisse };
}
function revente() {
  var e = E(), x = X(), a = x.achat || {}, n = niveau(), emp = e.employes || [], m = montantRevente();
  var mat = 0; ['A', 'B', 'C'].forEach(function (l) { mat += nb((e.materiel || {})[l]); });
  var bloque = nb(a.revente_dans) > 0, envoi = !!S.attente.revendre, p = nb(e.prestige);
  var perd = [], garde = [];
  if (mat > 0 || e.chantier) perd.push('Ton matériel' + (mat ? ' (' + pluriel(mat, 'palier') + (e.chantier ? ' et le chantier en cours' : '') + ')' : ' (le chantier en cours)'));
  if (emp.length > 1) perd.push('Ton équipe : ' + emp.slice(1).map(function (q) { return q.nom; }).slice(0, 3).join(', ') + (emp.length > 4 ? '…' : ''));
  if (nb(e.stock) > 0) perd.push('Ton stock (' + fmt(e.stock) + ' unités)');
  if (n > 1) garde.push('Ton niveau ' + n + ' et ton expérience : ta prochaine entreprise, quelle qu\'elle soit, démarre au niveau ' + n);
  if (a.kristaux) garde.push('Ta licence : racheter ' + (Dom().nom || 'cette entreprise') + ' sera gratuit');
  if (p > 0) garde.push('Ton prestige ' + romain(p));
  garde.push('Tes achats en Kristaux : nom, logo, flocages, tenues');
  if (nb((e.serie || {}).jours) > 0) garde.push('Ta série de ' + pluriel(nb(e.serie.jours), 'jour'));
   
  var detail = a.kristaux ? 'Payée en Kristaux : la banque ne la rachète pas.' + (m.caisse > 0 ? '<br>Ta caisse, <b>' + argent(m.caisse) + '</b>, est encaissée d\'office.' : '<br>Ta caisse est vide.')
     
    : nb(a.prix) > 0 ? 'la moitié des <b>' + argent(a.prix) + '</b> de l\'achat' + (m.caisse > 0 ? '<br>et ta caisse, <b>' + argent(m.caisse) + '</b>, encaissée d\'office' : '')
    : 'Reçue sans rien payer : rien à te rendre.' + (m.caisse > 0 ? '<br>Ta caisse, <b>' + argent(m.caisse) + '</b>, est encaissée d\'office.' : '');
  var liste = function (l, cls, icone) { return l.map(function (t) { return '<div class="l ' + cls + '">' + ic(icone) + '<span>' + esc(t) + '</span></div>'; }).join(''); };
  return '<div class="voile-modal" data-act="sous" data-a=""></div><div class="panneau modal">' +
    '<div class="tt"><div class="t">Revendre ton entreprise ?</div><div class="s">Tu pourras en racheter une plus tard, à la Chambre de commerce.</div></div>' +
    '<div class="rend"><div class="k">Tu reçois sur toi</div><div class="v">' + argent(m.total) + '</div><div class="d">' + detail + '</div></div>' +
    '<div class="deux-col"><div><div class="h perd">Tu perds</div>' + liste(perd, 'perd-l', 'moins') + '</div>' +
      '<div><div class="h garde">Tu gardes</div>' + liste(garde, 'garde-l', 'coche') + '</div></div>' +
    '<div class="confirmer"><div class="k">' + (bloque ? ic('horloge') + ' Une entreprise ne se revend pas dans les 24 h après son achat : encore <b>' + duree(a.revente_dans) + '</b>.'
      : envoi ? 'La banque prépare le virement…' : 'Maintiens le bouton rouge <b>2 secondes</b> pour revendre.') + '</div></div>' +
    '<div class="pied"><button class="btn second" data-act="sous" data-a="">Garder mon entreprise</button>' +
      '<button class="btn danger maintenir" id="btn-revendre" data-montant="' + m.total + '"' + (bloque || envoi ? ' disabled' : '') + '><span class="remplir"></span>' +
      ic('revente') + '<span>' + (bloque ? 'Revente possible dans ' + duree(a.revente_dans) : envoi ? 'Revente…' : 'Revendre pour ' + argent(m.total)) + '</span></button></div></div>';
}


var reventeMinuteur = null;
function lierRevente(r) {
  var b = r.querySelector('#btn-revendre');
  clearTimeout(reventeMinuteur); reventeMinuteur = null;
  if (!b || b.disabled) return;
  function lacher() { clearTimeout(reventeMinuteur); reventeMinuteur = null; b.classList.remove('tient'); }
  b.addEventListener('mousedown', function (ev) {
    if (ev.button !== 0 || b.disabled) return;
    b.classList.add('tient');
    var montant = b.getAttribute('data-montant');
    reventeMinuteur = setTimeout(function () {
      reventeMinuteur = null;
       
      demander('revendre', { nom: String(montant) });
      rendre();
    }, 2000);
  });
  b.addEventListener('mouseup', lacher);
  b.addEventListener('mouseleave', lacher);
}




var PHOTO_DOMAINE = { logistique: 'log_quai_cargo', btp: 'gc_chantier', immo: 'immo_lascaris', boite: 'club_piste', hotel: 'hotel_entree', auto: 'auto_concession' };
 
var MINI_DOMAINE = { logistique: 'log_hangar5', btp: 'gc_chantier', immo: 'immo_lascaris', boite: 'club_piste', hotel: 'hotel_entree', auto: 'auto_concession' };


function objet(id, cls) {
  var src = S.photos[id];
  if (src === undefined && !S.demandees[id]) { S.demandees[id] = true; photosADemander.push(id); }
  return '<img class="' + cls + (src ? '' : ' vide') + '" data-objet="' + esc(id) + '" alt=""' + (src ? ' src="' + esc(src) + '"' : '') + '>';
}
function poserObjets(id) {
  var l = document.querySelectorAll('[data-objet="' + id + '"]'), src = S.photos[id];
  for (var i = 0; i < l.length; i++) {
    if (src) { l[i].src = src; l[i].classList.remove('vide'); } else l[i].classList.add('vide');
  }
}
 
function heuresCourt(h) {
  h = nb(h);
  if (h < 1) return Math.max(1, Math.round(h * 60)) + ' min';
  return Math.round(h) + ' h';
}
function prixChambre(d) { return d.kristaux ? kr(d.kristaux) : argent(d.argent); }
 
function etatDomaine(d, ch) {
  if (ch.possede === d.id) return ['moi', 'Ton entreprise'];
  if (d.licence) return ['licence', 'Ta licence : rachat gratuit'];
  if (d.local_type === 'instance') return ['libre', 'Un lieu privé pour chacun'];
  if (d.local_type === 'ville') return ['libre', 'Ton bureau fixe en ville'];
  if (d.local_type === 'exclusif') {
    if (!nb(d.total)) return ['libre', 'Un local à toi'];
    return nb(d.libres) > 0 ? ['libre', pluriel(nb(d.libres), 'local libre', 'locaux libres') + ' sur ' + nb(d.total)] : ['plein', 'Complet : file d\'attente'];
  }
  return ['partage', 'Lieu partagé' + (nb(d.patrons) ? ' · ' + pluriel(nb(d.patrons), 'patron') : '')];
}
 
function achatPossible(d, ch) {
  if (ch.possede) return { ok: false, raison: ch.possede === d.id ? 'C\'est déjà ton entreprise' : 'Tu as déjà une entreprise : une par joueur' };
  if (nb(ch.heures) < nb(ch.heures_min)) return { ok: false, raison: 'Encore ' + heuresCourt(nb(ch.heures_min) - nb(ch.heures)) + ' de jeu sur le serveur' };
  if (nb(ch.rachat_dans) > 0) return { ok: false, raison: 'Rachat possible dans ' + duree(ch.rachat_dans) };
  if (d.licence) return { ok: true };
  if (d.kristaux && ch.kristaux != null && nb(ch.kristaux) < nb(d.kristaux)) return { ok: false, manque: nb(d.kristaux) - nb(ch.kristaux), kr: true };
  if (!d.kristaux && ch.portefeuille != null && nb(ch.portefeuille) < nb(d.argent)) return { ok: false, manque: nb(d.argent) - nb(ch.portefeuille) };
  return { ok: true };
}
function domaineChoisi() {
  var l = (S.chambre || {}).domaines || [];
  for (var i = 0; i < l.length; i++) if (l[i].id === S.choixDomaine) return l[i];
  return l[0] || null;
}

PAGES.chambre = function () {
  var ch = S.chambre;
  var fermer = '<button class="cc-fermer" data-act="fermer"><span class="touche">Échap</span><span>pour fermer</span></button>';
  if (!ch) return { plein: true, voile: 'mairie', corps: '<div class="cc entre"><div class="cc-attente"><span class="disque"></span><span>La Chambre de commerce ouvre son registre…</span></div></div>' };
  var l = ch.domaines || [], sel = domaineChoisi();
  if (!sel) return { plein: true, voile: 'mairie', corps: '<div class="cc entre"><div class="cc-attente"><span>Aucune entreprise à vendre pour le moment.</span></div>' + fermer + '</div>' };
  
  l.forEach(function (d) { objet('vitrine_fond_' + d.id, ''); objet('vitrine_' + d.id + '_vehicule', ''); objet('vitrine_' + d.id + '_tenue', ''); objet('embleme_' + d.id, ''); });

   
  var bourse = '';
  if (ch.portefeuille != null) bourse += '<div class="cc-bourse"><span class="k">Ton portefeuille</span><span class="v">' + fmt(ch.portefeuille) + ' $</span></div>';
  if (ch.kristaux != null) bourse += '<div class="cc-bourse krist"><span class="k">Tes Kristaux</span><span class="v">' + kr(ch.kristaux) + '</span></div>';
  var tete = '<div class="cc-tete"><div class="cc-nom"><h1>Chambre de commerce</h1><p>Six entreprises en vente à Rockford. Une par joueur, et elle rapporte même quand tu fais autre chose.</p></div>' +
    bourse + fermer + '</div>';

   
  var liste = '<div class="cc-liste">' + l.map(function (d) {
    var et = etatDomaine(d, ch);
    return '<button class="cc-l' + (d === sel ? ' sel' : '') + (d.kristaux ? ' krist' : '') + '" data-act="choix" data-a="' + esc(d.id) + '">' +
      photo(MINI_DOMAINE[d.id] || '', 120, 84, '', 'cc-mini') +
      '<span class="q"><span class="t">' + esc(d.nom) + '</span><span class="px">' + prixChambre(d) + '</span>' +
      '<span class="e ' + et[0] + '">' + esc(et[1]) + '</span></span>' + ic('chevron', 'cc-chev') + '</button>';
  }).join('') + '</div>';

   
   
  var so = sel.sommet || {}, nv = so.rang_niveau, nt = so.vehicule_niveau || so.tenue_niveau;
  var sommet = '';
  if (so.tenue || so.vehicule) {
    var apres = nt && nt !== nv ? ' · niveau ' + nt : '';
    sommet = '<div class="cc-sommet">' + (nv ? '<span class="k">Au niveau ' + nv + (so.rang ? ', tu es ' + esc(so.rang) : '') + '</span>' : '') +
      (so.tenue ? '<span class="v">' + ic('tenue') + 'Tenue ' + esc(so.tenue) + apres + '</span>' : '') + (so.vehicule ? '<span class="v">' + ic('vehicule') + esc(so.vehicule) + apres + '</span>' : '') + '</div>';
  }
  

  var scene = '<div class="cc-scene">' + photo(PHOTO_DOMAINE[sel.id] || '', 1064, 420, '', 'cc-lieu') + objet('vitrine_fond_' + sel.id, 'cc-fond') +
    '<div class="cc-voile"></div><div class="cc-sol"></div>' +
    objet('vitrine_' + sel.id + '_vehicule', 'cc-vehicule') + objet('vitrine_' + sel.id + '_tenue', 'cc-tenue') +
    '<div class="cc-titre"><h2>' + esc(sel.nom) + '</h2><div class="lieu">' + esc(sel.lieu || '') + '</div><div class="quoi">' + esc(sel.quoi || '') + '</div>' +
    (sel.kristaux ? '<div class="cc-licence">' + IC.kristal() + '<span>Payée une fois en Kristaux, à toi pour toujours</span></div>' : '') + '</div>' +
    sommet + '</div>';

   
  var route = sel.route || [], N = nb(sel.niveaux) || 50, L = 820;
  var noeuds = route.map(function (r, i) {
    var x = Math.round((nb(r.niveau) - 1) / (N - 1) * L);
    var quand = i === 0 ? 'dès l\'achat' : 'environ ' + heuresCourt(r.heures);
    return '<div class="cc-n' + (i === 0 ? ' premier' : '') + '" style="left:' + x + 'px"><b class="rev">' + court(r.revenu) + '<small>/h</small></b><i class="pt"></i>' +
      '<span class="r">' + esc(r.nom) + '</span><span class="h">niv. ' + nb(r.niveau) + ' · ' + quand + '</span></div>';
  }).join('');
  var routeH = '<div class="cc-route"><div class="cc-piste"><i class="cc-ligne"></i>' + noeuds +
    '<div class="cc-n fin" style="left:' + L + 'px"><b class="rev">' + court(sel.revenu_max) + '<small>/h</small></b><i class="pt"></i></div></div>' +
    '<div class="cc-trophee">' + objet('vitrine_bureau', 'cc-bureau') + '<span class="r">' + esc(so.bureau || 'Bureau du sommet') + '</span>' +
    '<span class="h">niv. ' + N + ' · environ ' + heuresCourt(sel.heures_max) + '</span></div></div>';

   
  var r = sel.repere || {};
  var gain = '<div class="cc-c cc-gain"><div class="k">Ce qu\'elle te rapporte quand tu travailles</div>' +
    '<div class="v">' + court(r.actif_min).replace(' k$', ' k') + ' à ' + court(r.actif_max) + '<small>/h</small></div>' +
    '<div class="s">Quand tu fais autre chose, ton équipe<br>rapporte ' + court(r.inactif_min).replace(' k$', ' k') + ' à ' + court(r.inactif_max) + '/h.</div></div>';
  var statut;
  var n1 = (sel.podium || [])[0];
  var premier = n1 ? 'N°1 cette semaine : <b>' + esc(n1.nom) + '</b>, ' + court(n1.valeur) : 'La première place du classement est libre cette semaine.';
  if (sel.local_type === 'instance') {
    statut = '<div class="cc-c cc-statut"><div class="k">Ton lieu privé</div><div class="v">' +
      (nb(sel.portes) ? pluriel(nb(sel.portes), 'porte') + '<small> pour y entrer</small>' : 'Chacun le sien') + '</div>' +
      '<div class="s">E sur n\'importe quelle porte : tu y es seul, avec tes invités. ' + premier + '</div></div>';
  } else if (sel.local_type === 'exclusif' && nb(sel.total)) {
    var pips = '';
    for (var p = 0; p < Math.min(12, nb(sel.total)); p++) pips += '<i' + (p < nb(sel.total) - nb(sel.libres) ? ' class="pris"' : '') + '></i>';
    statut = '<div class="cc-c cc-statut"><div class="k">Ses locaux en ville</div><div class="v' + (nb(sel.libres) ? '' : ' plein') + '">' +
      (nb(sel.libres) ? pluriel(nb(sel.libres), 'libre') + '<small> sur ' + nb(sel.total) + '</small>' : 'Complet') + '<span class="pips' + (nb(sel.total) > 6 ? ' serre' : '') + '">' + pips + '</span></div>' +
      '<div class="s">' + (nb(sel.libres) ? premier : 'Achète quand même : tu passes en file d\'attente pour le prochain local.') + '</div></div>';
  } else {
    statut = '<div class="cc-c cc-statut"><div class="k">' + (sel.local_type === 'ville' ? 'Ton bureau t\'attend en ville' : (sel.local_type === 'exclusif' ? 'Un local à toi' : 'Lieu partagé, tes clients à toi')) + '</div>' +
      '<div class="v">' + (nb(sel.patrons) ? pluriel(nb(sel.patrons), 'patron') + '<small> en ville</small>' : 'Aucun patron') + '</div><div class="s">' + premier + '</div></div>';
  }
  var pos = achatPossible(sel, ch), bouton, sous;
  var libBouton = (sel.licence ? 'Reprendre ' : 'Acheter ') + esc(sel.nom);
  if (pos.ok) {
    bouton = S.achatEnCours === sel.id ? '<button class="btn ' + (sel.kristaux && !sel.licence ? 'kristaux plein' : 'argent') + ' cc-acheter attend" disabled><span class="disque"></span>Signature en cours…</button>'
      : '<button class="btn ' + (sel.kristaux && !sel.licence ? 'kristaux plein' : 'argent') + ' cc-acheter" data-act="acheter" data-a="' + esc(sel.id) + '">' + libBouton + '</button>';
    if (sel.licence) sous = 'Gratuit : tu as déjà la licence.';
    else if (sel.kristaux) sous = ch.kristaux != null ? 'Il te restera ' + fmt(nb(ch.kristaux) - nb(sel.kristaux)) + ' Kristaux.' : 'Payée en Kristaux, une seule fois.';
    else sous = ch.portefeuille != null ? 'Il te restera ' + fmt(nb(ch.portefeuille) - nb(sel.argent)) + ' $.' : 'Payée de ton portefeuille.';
    if (sel.niveaux_prets) sous += ' Tes ' + pluriel(sel.niveaux_prets, 'niveau prêt', 'niveaux prêts') + ' t\'attendent.';
  } else {
    bouton = '<button class="btn argent cc-acheter off" disabled>' + libBouton + '</button>';
    sous = pos.manque ? 'Il te manque <b>' + (pos.kr ? fmt(pos.manque) + ' Kristaux' : fmt(pos.manque) + ' $') + '</b> pour celle-ci.' : '<span class="corail">' + esc(pos.raison) + '.</span>';
  }
  var achat = '<div class="cc-c cc-achat"><div class="cc-prix' + (sel.kristaux && !sel.licence ? ' krist' : '') + '">' +
    (sel.licence ? '<span class="nb">Gratuit</span>' : sel.kristaux ? IC.kristal() + '<span class="nb">' + fmt(sel.kristaux) + '</span><small>Kristaux</small>' : '<span class="nb">' + fmt(sel.argent) + ' $</span>') + '</div>' +
    bouton + '<div class="s">' + sous + '</div></div>';

  var vitrine = '<div class="cc-vitrine' + (sel.kristaux ? ' krist' : '') + (S.changeDom ? ' change' : '') + '" data-dom="' + esc(sel.id) + '">' + scene + routeH + '<div class="cc-bas">' + gain + statut + achat + '</div></div>';
  S.changeDom = false;
  return { plein: true, voile: 'mairie', corps: '<div class="cc entre' + (S.bravo ? ' fini' : '') + '">' + tete + liste + vitrine + bravo() + '</div>' };
};

 
function confirmerAchat(id) {
  var ch = S.chambre || {}, d = null, l = ch.domaines || [];
  for (var i = 0; i < l.length; i++) if (l[i].id === id) d = l[i];
  if (!d) return;
  var krist = d.kristaux && !d.licence;
  var prix = d.licence ? 'Gratuit' : krist ? fmt(d.kristaux) + ' Kristaux' : fmt(d.argent) + ' $';
  var lignes = [['Prix', d.licence ? 'gratuit, tu as la licence' : prix]];
  if (!d.licence && krist && ch.kristaux != null) lignes.push(['Il te restera', fmt(nb(ch.kristaux) - nb(d.kristaux)) + ' Kristaux']);
  if (!d.licence && !krist && ch.portefeuille != null) lignes.push(['Il te restera', fmt(nb(ch.portefeuille) - nb(d.argent)) + ' $']);
  lignes.push(['Offert', 'stock plein et un chef d\'équipe']);
  if (krist) lignes.push(['Licence', 'à toi pour toujours : si tu revends, le rachat est gratuit']);
  var html = '<div class="panneau dlg cc-acte"><div class="cc-acte-h">' + objet('embleme_' + d.id, 'cc-emb') +
    '<div><div class="t">' + (d.licence ? 'Reprendre ' : 'Acheter ') + esc(d.nom) + ' ?</div><div class="d">' + esc(d.lieu || '') + '</div></div></div>' +
    '<div class="cc-acte-l">' + lignes.map(function (x) { return '<div><span class="k">' + x[0] + '</span><span class="v">' + esc(x[1]) + '</span></div>'; }).join('') + '</div>' +
    '<div class="pied"><button class="btn second" data-act="dlg-non">Annuler</button><button class="btn ' + (krist ? 'kristaux plein' : 'argent') + '" data-act="dlg-ok">' +
    (d.licence ? 'Reprendre mon entreprise' : 'Acheter pour ' + esc(prix)) + '</button></div></div>';
  dialogue({ html: html, siOk: function () { S.achatEnCours = id; demander('acheter', { domaine: id }); rendre(); } });
}



function bravo() {
  var b = S.bravo;
  if (!b) return '';
  var l = (S.chambre || {}).domaines || [], d = {};
  for (var i = 0; i < l.length; i++) if (l[i].id === b.id) d = l[i];
  var nom = S.etat && !S.etat.aucune && S.etat.nom ? S.etat.nom : '';
  var neuf = b.neuf; b.neuf = false;
  return '<div class="cc-bravo' + (neuf ? ' neuf' : '') + '"><div class="cc-bravo-l"></div>' + objet('embleme_' + b.id, 'cc-bravo-emb') +
    '<div class="t">Bienvenue, patron.</div><div class="n">' + (nom ? esc(nom) + ' est à toi.' : esc(d.nom || 'Ton entreprise') + ' est à toi.') + '</div>' +
    '<div class="s">Stock plein et chef d\'équipe offerts. Ton bureau t\'attend ' + esc(d.bureau || 'dans ton lieu') + ' : suis le repère.</div></div>';
}

</script>
</body>
</html>
]==]

