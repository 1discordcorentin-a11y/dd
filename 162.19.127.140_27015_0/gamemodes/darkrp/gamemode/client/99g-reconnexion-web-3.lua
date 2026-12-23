-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/99g-reconnexion-web-3.lua

KAVEN.RecoWeb = KAVEN.RecoWeb or {}
KAVEN.RecoWeb[3] = [==[
U3Ljc5LDI3Ny4yOSA4ODQuNDQsMzE0Ljg5IDgyNy42NCw0MzQuMTYiLz48L2NsaXBQYXRoPg0KPHJhZGlhbEdyYWRpZW50IGlkPSJyIiBjeD0iMC41IiBjeT0iMC41IiByPSIwLjUiPg0KPHN0b3Agb2Zmc2V0PSIwIiBzdG9wLWNvbG9yPSIjZmZmIiBzdG9wLW9wYWNpdHk9IjAuMzQiLz48c3RvcCBvZmZzZXQ9IjAuNjIiIHN0b3AtY29sb3I9IiNmZmYiIHN0b3Atb3BhY2l0eT0iMC4yMiIvPjxzdG9wIG9mZnNldD0iMSIgc3RvcC1jb2xvcj0iI2ZmZiIgc3RvcC1vcGFjaXR5PSIwIi8+DQo8L3JhZGlhbEdyYWRpZW50Pg0KPC9kZWZzPg0KPHBvbHlnb24gcG9pbnRzPSI5NTcuODAsNTYwLjIzIDgzMS43OSw2NDAuNzcgODcxLjU0LDc4NC45NSA3MjIuMTQsNzkxLjY5IDY4NC40OCw5MzYuNDIgNTUxLjczLDg2Ny41NiA0NDYuNzQsOTc0LjA4IDM2Ni4yMCw4NDguMDYgMjIyLjAzLDg4Ny44MiAyMTUuMjksNzM4LjQyIDcwLjU1LDcwMC43NiAxMzkuNDEsNTY4LjAwIDMyLjkwLDQ2My4wMiAxNTguOTEsMzgyLjQ4IDExOS4xNiwyMzguMzAgMjY4LjU2LDIzMS41NiAzMDYuMjIsODYuODMgNDM4Ljk3LDE1NS42OSA1NDMuOTYsNDkuMTcgNjI0LjUwLDE3NS4xOSA3NjguNjcsMTM1LjQzIDc3NS40MSwyODQuODMgOTIwLjE1LDMyMi40OSA4NTEuMjksNDU1LjI1IiBmaWxsPSIjMDgxQTFGIiBmaWxsLW9wYWNpdHk9IjAuOTIiLz4NCjxwb2x5Z29uIHBvaW50cz0iOTYyLjQ1LDUzNC42NiA4MzYuNDQsNjE1LjIwIDg3Ni4xOSw3NTkuMzcgNzI2Ljc5LDc2Ni4xMSA2ODkuMTMsOTEwLjg1IDU1Ni4zOCw4NDEuOTkgNDUxLjM5LDk0OC41MCAzNzAuODUsODIyLjQ5IDIyNi42OCw4NjIuMjQgMjE5Ljk0LDcxMi44NCA3NS4yMCw2NzUuMTggMTQ0LjA2LDU0Mi40MyAzNy41NSw0MzcuNDQgMTYzLjU2LDM1Ni45MCAxMjMuODEsMjEyLjczIDI3My4yMSwyMDUuOTkgMzEwLjg3LDYxLjI1IDQ0My42MiwxMzAuMTEgNTQ4LjYxLDIzLjYwIDYyOS4xNSwxNDkuNjEgNzczLjMyLDEwOS44NiA3ODAuMDYsMjU5LjI2IDkyNC44MCwyOTYuOTIgODU1Ljk0LDQyOS42NyIgZmlsbD0iIzBGMkEzMCIvPg0KPHBvbHlnb24gcG9pbnRzPSI5MTguNTIsNTMwLjA0IDgwOS42OSw2MDQuOTMgODQwLjQ1LDczMy40MCA3MDguNzYsNzQzLjg0IDY3MS4xNiw4NzAuNDkgNTUxLjg5LDgxMy42OSA0NTYuMDEsOTA0LjU3IDM4MS4xMiw3OTUuNzQgMjUyLjY1LDgyNi41MCAyNDIuMjEsNjk0LjgxIDExNS41Niw2NTcuMjEgMTcyLjM2LDUzNy45NCA4MS40OCw0NDIuMDYgMTkwLjMxLDM2Ny4xNyAxNTkuNTUsMjM4LjcwIDI5MS4yNCwyMjguMjYgMzI4Ljg0LDEwMS42MSA0NDguMTEsMTU4LjQxIDU0My45OSw2Ny41MyA2MTguODgsMTc2LjM2IDc0Ny4zNSwxNDUuNjAgNzU3Ljc5LDI3Ny4yOSA4ODQuNDQsMzE0Ljg5IDgyNy42NCw0MzQuMTYiIGZpbGw9InVybCgjZykiLz4NCjxnIGNsaXAtcGF0aD0idXJsKCNjKSI+PGVsbGlwc2UgY3g9IjM2OS44MCIgY3k9IjIxMS43MCIgcng9IjM3Mi4wMCIgcnk9IjI3OS4wMCIgZmlsbD0idXJsKCNyKSIvPjwvZz4NCjxwb2x5Z29uIHBvaW50cz0iNzc1LjU3LDQ0Mi40MCA3MTAuNDIsNTA4LjE3IDc2MC40Nyw1ODYuMDMgNjcxLjE3LDYxMC40MSA2NzUuNTgsNzAyLjg3IDU4Ni4wNiw2NzkuMzMgNTQzLjY1LDc2MS42MiA0NzcuODgsNjk2LjQ3IDQwMC4wMiw3NDYuNTIgMzc1LjY0LDY1Ny4yMiAyODMuMTgsNjYxLjYzIDMwNi43Miw1NzIuMTEgMjI0LjQzLDUyOS43MCAyODkuNTgsNDYzLjkzIDIzOS41MywzODYuMDcgMzI4LjgzLDM2MS42OSAzMjQuNDIsMjY5LjIzIDQxMy45NCwyOTIuNzcgNDU2LjM1LDIxMC40OCA1MjIuMTIsMjc1LjYzIDU5OS45OCwyMjUuNTggNjI0LjM2LDMxNC44OCA3MTYuODIsMzEwLjQ3IDY5My4yOCwzOTkuOTkiIGZpbGw9IiNCMkY0RUIiLz4NCjxnIHRyYW5zZm9ybT0icm90YXRlKC04IDQ4MS40MCA1MDAuMDApIj4NCjxwYXRoIHRyYW5zZm9ybT0idHJhbnNsYXRlKDI2Ni41MiA3MzAuNTUpIiBkPSJNMjQuMTggLTE4LjczOTVWLTM4OS4yOThRMjQuMTggLTQwNS4wMTUwMDAwMDAwMDAwNCA1OC4zMzQyNSAtNDE3LjEwNVE5Mi40ODg1IC00MjkuMTk1MDAwMDAwMDAwMDUgMTM3LjIyMTUwMDAwMDAwMDAyIC00MjkuMTk1MDAwMDAwMDAwMDVRMTc0LjA5NiAtNDI5LjE5NTAwMDAwMDAwMDA1IDE4NC45NzcgLTQxNC42ODdRMTkyLjgzNTUwMDAwMDAwMDAyIC00MDQuNDEwNSAxOTIuODM1NTAwMDAwMDAwMDIgLTM5NS45NDc1MDAwMDAwMDAwNVYtMjk2LjIwNTAwMDAwMDAwMDA0SDE5Ny42NzE1UTE5Ny42NzE1IC0yOTkuMjI3NSAyMTUuODA2NSAtMzQ2LjM3ODUwMDAwMDAwMDAzUTI1MC4yNjMgLTQzNS4yNCAyNjUuOTggLTQzNS4yNFEyOTUuNjAwNSAtNDM1LjI0IDM0OS40MDEgLTQxNy43MDk1MDAwMDAwMDAwNVEzNzUuMzk0NTAwMDAwMDAwMDUgLTQwOS4yNDY1IDM5NC4xMzQgLTM5My4yMjcyNVE0MTIuODczNTAwMDAwMDAwMDQgLTM3Ny4yMDggNDEyLjg3MzUwMDAwMDAwMDA0IC0zNTcuODY0MDAwMDAwMDAwMDNRNDEyLjg3MzUwMDAwMDAwMDA0IC0zNDUuNzc0IDM4OC4zOTEyNSAtMzExLjAxNTI1MDAwMDAwMDA0UTM2My45MDkwMDAwMDAwMDAwNSAtMjc2LjI1NjUgMzE0LjM0MDAwMDAwMDAwMDAzIC0yMTguMjI0NVEzMjUuODI1NTAwMDAwMDAwMDMgLTIwNi4xMzQ1IDM0My4zNTYgLTE4Ny4zOTVRMzYwLjg4NjUgLTE2OC42NTU1MDAwMDAwMDAwMiAzOTAuMjA0NzUgLTEzMS40Nzg3NTAwMDAwMDAwMlE0MTkuNTIzIC05NC4zMDIgNDE5LjUyMyAtNzguNTg1MDAwMDAwMDAwMDFRNDE5LjUyMyAtNjIuODY4IDM5MS4xMTE1MDAwMDAwMDAwNCAtNDIuMDEyNzUwMDAwMDAwMDA0UTM2Mi43MDAwMDAwMDAwMDAwNSAtMjEuMTU3NTAwMDAwMDAwMDAyIDMzMC42NjE1MDAwMDAwMDAwNSAtOC4xNjA3NVEyOTguNjIzIDQuODM2IDI4Mi45MDYgNC44MzZRMjcyLjYyOTUgNC44MzYgMjU0Ljc5Njc1MDAwMDAwMDAzIC0yNi4yOTU3NVEyMzYuOTY0MDAwMDAwMDAwMDMgLTU3LjQyNzUgMjExLjU3NTAwMDAwMDAwMDAyIC0xMTkuNjkxTDE5Mi44MzU1MDAwMDAwMDAwMiAtOTcuMzI0NVYtMTguNzM5NVExOTIuODM1NTAwMDAwMDAwMDIgLTEwLjg4MSAxNTUuNjU4NzUwMDAwMDAwMDMgLTYuMDQ1UTExOC40ODIwMDAwMDAwMDAwMSAtMS4yMDkgODEuNjA3NTAwMDAwMDAwMDIgLTEuMjA5UTQ0LjczMzAwMDAwMDAwMDAwNCAtMS4yMDkgMzQuNDU2NTAwMDAwMDAwMDA1IC01LjQ0MDVRMjQuMTggLTkuNjcyIDI0LjE4IC0xOC43Mzk1WiIgZmlsbD0iIzBGMkEzMCIgc3Ryb2tlPSIjMEYyQTMwIiBzdHJva2Utd2lkdGg9Ijg1LjU2IiBzdHJva2UtbGluZWpvaW49InJvdW5kIi8+DQo8cGF0aCB0cmFuc2Zvcm09InRyYW5zbGF0ZSgyNTIuNTcgNzAwLjMyKSIgZD0iTTI0LjE4IC0xOC43Mzk1Vi0zODkuMjk4UTI0LjE4IC00MDUuMDE1MDAwMDAwMDAwMDQgNTguMzM0MjUgLTQxNy4xMDVROTIuNDg4NSAtNDI5LjE5NTAwMDAwMDAwMDA1IDEzNy4yMjE1MDAwMDAwMDAwMiAtNDI5LjE5NTAwMDAwMDAwMDA1UTE3NC4wOTYgLTQyOS4xOTUwMDAwMDAwMDAwNSAxODQuOTc3IC00MTQuNjg3UTE5Mi44MzU1MDAwMDAwMDAwMiAtNDA0LjQxMDUgMTkyLjgzNTUwMDAwMDAwMDAyIC0zOTUuOTQ3NTAwMDAwMDAwMDVWLTI5Ni4yMDUwMDAwMDAwMDAwNEgxOTcuNjcxNVExOTcuNjcxNSAtMjk5LjIyNzUgMjE1LjgwNjUgLTM0Ni4zNzg1MDAwMDAwMDAwM1EyNTAuMjYzIC00MzUuMjQgMjY1Ljk4IC00MzUuMjRRMjk1LjYwMDUgLTQzNS4yNCAzNDkuNDAxIC00MTcuNzA5NTAwMDAwMDAwMDVRMzc1LjM5NDUwMDAwMDAwMDA1IC00MDkuMjQ2NSAzOTQuMTM0IC0zOTMuMjI3MjVRNDEyLjg3MzUwMDAwMDAwMDA0IC0zNzcuMjA4IDQxMi44NzM1MDAwMDAwMDAwNCAtMzU3Ljg2NDAwMDAwMDAwMDAzUTQxMi44NzM1MDAwMDAwMDAwNCAtMzQ1Ljc3NCAzODguMzkxMjUgLTMxMS4wMTUyNTAwMDAwMDAwNFEzNjMuOTA5MDAwMDAwMDAwMDUgLTI3Ni4yNTY1IDMxNC4zNDAwMDAwMDAwMDAwMyAtMjE4LjIyNDVRMzI1LjgyNTUwMDAwMDAwMDAzIC0yMDYuMTM0NSAzNDMuMzU2IC0xODcuMzk1UTM2MC44ODY1IC0xNjguNjU1NTAwMDAwMDAwMDIgMzkwLjIwNDc1IC0xMzEuNDc4NzUwMDAwMDAwMDJRNDE5LjUyMyAtOTQuMzAyIDQxOS41MjMgLTc4LjU4NTAwMDAwMDAwMDAxUTQxOS41MjMgLTYyLjg2OCAzOTEuMTExNTAwMDAwMDAwMDQgLTQyLjAxMjc1MDAwMDAwMDAwNFEzNjIuNzAwMDAwMDAwMDAwMDUgLTIxLjE1NzUwMDAwMDAwMDAwMiAzMzAuNjYxNTAwMDAwMDAwMDUgLTguMTYwNzVRMjk4LjYyMyA0LjgzNiAyODIuOTA2IDQuODM2UTI3Mi42Mjk1IDQuODM2IDI1NC43OTY3NTAwMDAwMDAwMyAtMjYuMjk1NzVRMjM2Ljk2NDAwMDAwMDAwMDAzIC01Ny40Mjc1IDIxMS41NzUwMDAwMDAwMDAwMiAtMTE5LjY5MUwxOTIuODM1NTAwMDAwMDAwMDIgLTk3LjMyNDVWLTE4LjczOTVRMTkyLjgzNTUwMDAwMDAwMDAyIC0xMC44ODEgMTU1LjY1ODc1MDAwMDAwMDAzIC02LjA0NVExMTguNDgyMDAwMDAwMDAwMDEgLTEuMjA5IDgxLjYwNzUwMDAwMDAwMDAyIC0xLjIwOVE0NC43MzMwMDAwMDAwMDAwMDQgLTEuMjA5IDM0LjQ1NjUwMDAwMDAwMDAwNSAtNS40NDA1UTI0LjE4IC05LjY3MiAyNC4xOCAtMTguNzM5NVoiIGZpbGw9IiNGNEY3RjMiIHN0cm9rZT0iIzBGMkEzMCIgc3Ryb2tlLXdpZHRoPSI4NS41NiIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIgcGFpbnQtb3JkZXI9InN0cm9rZSIvPg0KPC9nPg0KPHBvbHlnb24gcG9pbnRzPSI4NDIuMzIsMzAwLjQzIDc4Ni40MSwzMjAuMTIgNzcxLjU2LDM3Ny41MSA3MTguMTAsMzUxLjg5IDY2Ny4wMiwzODEuOTcgNjQ3LjMzLDMyNi4wNiA1ODkuOTQsMzExLjIxIDYxNS41NiwyNTcuNzUgNTg1LjQ4LDIwNi42NyA2NDEuMzksMTg2Ljk4IDY1Ni4yNCwxMjkuNTkgNzA5LjcwLDE1NS4yMSA3NjAuNzgsMTI1LjEzIDc4MC40NywxODEuMDQgODM3Ljg2LDE5NS44OSA4MTIuMjQsMjQ5LjM1IiBmaWxsPSIjMEYyQTMwIi8+DQo8cG9seWdvbiBwb2ludHM9IjgxNi42NCwyOTEuMDUgNzcxLjkxLDMwNi44MCA3NjAuMDMsMzUyLjcxIDcxNy4yNiwzMzIuMjIgNjc2LjQwLDM1Ni4yOSA2NjAuNjUsMzExLjU2IDYxNC43NCwyOTkuNjggNjM1LjIzLDI1Ni45MSA2MTEuMTYsMjE2LjA1IDY1NS44OSwyMDAuMzAgNjY3Ljc3LDE1NC4zOSA3MTAuNTQsMTc0Ljg4IDc1MS40MCwxNTAuODEgNzY3LjE1LDE5NS41NCA4MTMuMDYsMjA3LjQyIDc5Mi41NywyNTAuMTkiIGZpbGw9IiNGRkQxNjYiLz4NCjwvc3ZnPg0K">
    <div class="textes">
      <div class="phrase"><span>Redémarrage du serveur dans</span><b id="bandeau-compte">1:00</b></div>
      <span class="sous">Ne quitte pas : tu seras reconnecté tout seul.</span>
    </div>
  </div>
  <div class="piste"><div id="bandeau-barre"></div></div>
</div>
<script>


(function () {
  'use strict';
  var $ = function (id) { return document.getElementById(id); };

  
  var MODES = {
    recherche:   { titre: 'Connexion perdue', ligne: 'On regarde ce qui se passe…', libelle: 'Recherche du serveur' },
    redemarrage: { titre: 'Redémarrage du serveur', ligne: 'Ne quitte pas, on te reconnecte tout seul.', libelle: 'Le serveur redémarre' },
    plantage:    { titre: 'Le serveur a planté', ligne: 'Il redémarre tout seul. Ne quitte pas, on te reconnecte dès qu\'il est prêt.', libelle: 'En attente du serveur' },
    connexion:   { titre: 'Ta connexion est coupée', ligne: 'Vérifie ta box ou ton Wi-Fi. On te reconnecte dès qu\'elle revient.', libelle: 'En attente de ta connexion' },
    retour:      { titre: 'Le serveur est de retour', ligne: '', libelle: 'Reconnexion' },
    perso:       { titre: 'On te reconnecte', ligne: '', libelle: 'Reconnexion' },
    long:        { titre: 'Le serveur met du temps', ligne: 'On continue d\'essayer tout seul. Les nouvelles sont sur le Discord : <a>discord.gg/kavenrp</a>', libelle: 'Toujours en attente' }
  };

  var mode = null, vu = false, t0 = 0, attendu = 90, compteFin = 0, horloge = null;
  var bandeauFin = 0, bandeauDuree = 60, bandeauHorloge = null;

  function mmss(s) {
    s = Math.max(0, Math.floor(s));
    return Math.floor(s / 60) + ':' + ('0' + (s % 60)).slice(-2);
  }

  
  
  var pousse = 0;
  function barre(ecoule) {
    var p;
    if (mode === 'retour' || mode === 'perso') {
      var reste = Math.max(0, (compteFin - Date.now()) / 1000);
      p = 0.93 + 0.07 * (1 - Math.min(1, reste / 6));
    } else if (mode === 'long') {
      p = 0.92;
    } else {
      p = 0.92 * (1 - Math.exp(-ecoule / attendu));
    }
    pousse = Math.max(pousse, p);
    $('remplissage').style.width = (pousse * 100).toFixed(2) + '%';
  }

  function ligneRetour() {
    var reste = Math.ceil((compteFin - Date.now()) / 1000);
    if (reste <= 0) return 'Reconnexion…';
    return 'Reconnexion dans <b>' + reste + '</b> seconde' + (reste > 1 ? 's' : '') + '.';
  }

  function tic() {
    var ecoule = (Date.now() - t0) / 1000;
    $('chrono').textContent = mmss(ecoule);
    if (mode === 'retour' || mode === 'perso') $('ligne').innerHTML = ligneRetour();
    barre(ecoule);
  }

  function ecran(o) {
    o = o || {};
    var m = MODES[o.mode] ? o.mode : 'recherche';
    var plein = $('plein');
    if (typeof o.ecoule === 'number') t0 = Date.now() - o.ecoule * 1000;
    if (typeof o.attendu === 'number' && o.attendu > 0) attendu = o.attendu;
    if (typeof o.compte === 'number') compteFin = Date.now() + o.compte * 1000;
    if (m !== mode) {
      mode = m;
      var d = MODES[m];
      $('titre').textContent = d.titre;
      $('ligne').innerHTML = (m === 'retour' || m === 'perso') ? ligneRetour() : d.ligne;
      $('libelle').textContent = d.libelle;
      plein.className = (m === 'connexion' ? 'connexion' : ((m === 'retour' || m === 'perso') ? 'retour' : '')) + (vu ? ' vu' : '');
      $('boutons').className = m === 'long' ? '' : 'cache';
      $('b-quitter').className = m === 'long' || m === 'retour' || m === 'perso' ? 'discret coin cache' : 'discret coin';
    }
    if (!horloge) horloge = setInterval(tic, 1000);
    tic();
    
    if (!vu) {
      vu = true;
      requestAnimationFrame(function () { requestAnimationFrame(function () { plein.className += ' vu'; }); });
    }
  }

  function bandeau(o) {
    o = o || {};
    var b = $('bandeau');
    
    if (o.rem) document.documentElement.style.fontSize = o.rem + 'px';
    bandeauDuree = o.duree || bandeauDuree;
    bandeauFin = Date.now() + (o.dans || 0) * 1000;
    function maj() {
      var reste = Math.max(0, (bandeauFin - Date.now()) / 1000);
      $('bandeau-compte').textContent = mmss(Math.ceil(reste));
      $('bandeau-barre').style.width = (100 * (1 - Math.min(1, reste / bandeauDuree))).toFixed(2) + '%';
    }
    b.className = '';
    maj();
    if (!bandeauHorloge) bandeauHorloge = setInterval(maj, 1000);
    requestAnimationFrame(function () { requestAnimationFrame(function () { b.className = 'vu'; }); });
  }

  function cacher() {
    if (horloge) { clearInterval(horloge); horloge = null; }
    if (bandeauHorloge) { clearInterval(bandeauHorloge); bandeauHorloge = null; }
    $('plein').className = 'cache';
    $('bandeau').className = 'cache';
    mode = null; vu = false; pousse = 0;
  }

  function appeler(nom) {
    if (window.kaven && typeof window.kaven[nom] === 'function') window.kaven[nom]();
  }
  $('b-quitter').onclick = function () { appeler('quitter'); };
  $('b-quitter-long').onclick = function () { appeler('quitter'); };
  $('b-reessayer').onclick = function () { appeler('reessayer'); };

  window.KavenReco = { ecran: ecran, bandeau: bandeau, cacher: cacher };
})();


</script>
</body>
</html>
]==]

