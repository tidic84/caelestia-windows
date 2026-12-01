# État du projet : journal des sessions

**À lire en premier à chaque session.** Ajoute une entrée en haut à la fin de
chaque session : ce qui a été fait, ce qui a été vérifié ou non, et où
reprendre.

## Où on en est (mis à jour le 2026-10-25)

- **Version** : 0.4.21 (sélecteur Bluetooth, paroles des vidéos YouTube),
  publiée le 2026-10-26 par le tag `v0.4.21`. Appairage et connexion
  Bluetooth réels encore à tester (journal du 2026-10-26). Avant : 0.4.20
  (sorties affichées, Réglages › Son), publiée le 2026-10-25. Avant : 0.4.19 (mélangeur multi-sorties), publiée le 2026-10-25. Avant :
  0.4.18 (patch du lecteur), publiée le 2026-10-24 par le tag
  `v0.4.18` (GitHub Action `release.yml`). La 0.4.17 (addon Claude, hooks
  WSL, Apex) l'a été le même jour. La 0.4.8 n'a jamais été publiée seule : elle
  est incluse dans la 0.4.9.
- **⚠️ CI indisponible (2026-10-27)** : quota des GitHub Actions épuisé.
  Les releases se font en local : build, zip, `gh release create`. Étapes
  dans `CLAUDE.md` (section Commandes). La 0.4.22 est en attente
  (changelog « à venir »).
- **Installée sur le poste** : oui, dans `%LOCALAPPDATA%\Programs\Ilot`, avec
  une tâche planifiée `Ilot` (ouverture de session). Elle a été construite depuis les
  sources par `install.ps1`.
- **Consigne de l'utilisateur** : ne corriger que l'essentiel, sans rien qui
  change l'usage. Le Rust se traite « selon l'usage », et les bugs au fur et à
  mesure. Ce qui reste à faire est dans `BACKLOG.md`.
- **Lecteur de musique (0.4.16)** : une première version, validée par
  l'utilisateur. Il reste à le tester à la main (voir « Non vérifié » dans le
  journal du 2026-10-23).
- **Réglages refaits (2026-10-29, non publiés)** : onglets groupés,
  brouillon avec Enregistrer / Annuler, thèmes prêts, aperçus. Voir le
  journal du 2026-10-29 ; à essayer à la main par l'utilisateur.
- **Prochaine étape** : vérification visuelle par l'utilisateur (coins de
  l'onglet Média, pochette ronde + spectre, réglages du fond, nouvelle section
  Réglages), puis lot Rust média (`BACKLOG.md`, « Lot suivant du lecteur »).
  Option encore en attente de son accord, hors lecteur : « Redémarrer » dans
  le clic droit de la ligne `explorer`.

## Journal

### 2026-12-01 : audit de sécurité, mails et Quick Share (branche `securite-mail-quickshare`)

- Audit des surfaces exposées (mise à jour signée, Quick Share, Akira,
  OAuth, mails, import des réglages, `open_url`, TLS, presse-papiers).
  Sains : signature des mises à jour, UKEY2 et trames plafonnées, jeton
  d'Akira, PKCE, DPAPI, TLS (sauf API locale Riot), exclusions du
  presse-papiers. Restes dans `BACKLOG.md` (section Rust, « Sécurité »).
- **Mails** : le `Text` en RichText chargeait les images du message
  (vérifié : requête HTTP réelle ; `file://serveur` → SMB, empreinte NTLM
  probable). `mail.rs` `safe_html` réécrit chaque balise et retire `img`,
  `link`, `meta`, `script`, `src`, `background`, `on*`, styles avec `url`,
  `@import`, `\` ou entités (sauf guillemets). Tests `mail::tests`.
- **`Txt.qml` en `PlainText` par défaut** (trouvé par la relecture) : en
  AutoText, un objet de mail, une notification, un titre de morceau ou
  d'agenda contenant `<img src=…>` chargeait aussi l'image. Tous les textes
  avec balisage avaient déjà `textFormat: Text.StyledText` (vérifié par
  recherche). Un nouveau texte balisé doit le demander.
- **Quick Share** : `inbound.rs` `mark_of_the_web` écrit
  `Zone.Identifier` (ZoneId=3) sur chaque fichier reçu : SmartScreen et
  Mode protégé d'Office.
- Vérifié : `cargo test` (39 ok), clippy (69 avertissements, autant
  qu'avant), qmllint, build complet, lancement de `qt\build\ilot.exe`
  (accueil normal, aucune erreur QML), appli installée relancée. Relu par
  un agent généraliste dans le rôle de `relecteur` (non installé) : fuzz de
  2 M d'entrées sans panique ; ses trois remarques appliquées.
- Non vérifié : affichage d'un vrai mail HTML dans l'îlot, réception d'un
  vrai fichier par Quick Share.
- Build : le cache CMake pointe vers `miniconda3\Scripts\ninja.exe`, qui
  n'existe plus. Contourné par un `.cmd` temporaire (vcvars 14.44 +
  `-DCMAKE_MAKE_PROGRAM` = Ninja de Visual Studio).
- Akira mis en pause par l'utilisateur ; la branche `akira-addon` n'est
  plus suivie.

### 2026-11-18 : raccourci « Masquer / afficher l'îlot » (Ctrl+Alt+H)

- Nouvelle action `hide` dans Réglages › Raccourcis, défaut `Ctrl+Alt+KeyH`
  (`prefs.rs` `shortcuts_get` : ajouté si la clé est absente et la
  combinaison libre ; `""` = désactivé). Rien de Windows dessus, AltGr+H ne
  tape rien en AZERTY.
- `WinCtl.userHidden` (`winctl.cpp`) : masque la fenêtre par le même chemin
  que le plein écran (`setHidden`, donc `Ilot.fullscreen`). Pas sauvegardé :
  un redémarrage le réaffiche. `Ilot.setMode("open")` remet
  `userHidden = false` (touche Windows, lanceur, Quick Share...).
- Vérifié : `qtuild.cmd`, `cargo test` (37 ok), qmllint ; relu par
  `relecteur` (3 bugs corrigés) ; installé par `install.ps1` et essayé par
  l'utilisateur : tout marche.
- CHANGELOG à compléter avec la prochaine version (Tidic publie).

### 2026-11-16 : luminosité par écran (pastilles 1 · 2 · tous)

- Maquette `docs/dev/maquettes/luminosite.html` (4 variantes) ; choix de
  l'utilisateur : **C, pastilles** dans la pilule de la page Contrôle.
- Rust (`display.rs`) : `brightness_list` (EnumDisplayMonitors, nom EDID par
  `QueryDisplayConfig`, WMI si sortie interne, sinon DDC/CI) ;
  `brightness_set` prend un `screen` facultatif (absent : comportement
  d'origine, écran de l'îlot).
- QML (`CtrlPage.qml`) : avec 2 écrans réglables ou plus, des pastilles
  choisissent la cible, retenue dans `ui.json` (`brightTarget`). « Tous »
  ajoute le même écart à chaque écran. Avec 0 ou 1 écran réglable, l'UI est
  inchangée.
- Vérifié : clippy, build complet, capture réelle (2 écrans DDC détectés),
  clic sur la pastille 2 puis sur le curseur → G2490W1G4 passe de 0 à 55,
  MSI inchangé, choix enregistré ; valeurs d'origine remises.
- Relecture (agent `relecteur`) : 4 points corrigés. `brightness_list` est
  lancée après `brightness_get`, car un écran DDC refuse deux requêtes
  rapprochées. Le curseur est recalé quand on repasse à un seul écran.
  `QueryDisplayConfig` est relancée sur `ERROR_INSUFFICIENT_BUFFER`. En mode
  « tous », l'écart est gardé même après une butée (`brightBase`).
- Build OK après ces corrections, mais **pas revérifié en vrai** : aux
  essais suivants, l'îlot de test restait fermé à la capture, même sans
  clic. L'utilisateur était actif sur le PC (vocal en cours) : à refaire
  quand le poste est libre.
- Pas testé : le mode « tous » au clic, un portable (WMI + écran externe).
- Commité et poussé sur la 0.4.30 (rebase de 17 commits), installé sur le
  poste par `install.ps1`. **Pas publié** : la clé `release.key` n'est pas
  sur ce PC (c'est Tidic qui publie). CHANGELOG à compléter avec la
  prochaine version.

### 2026-11-16 : PR n°6 (jeton Desktop du Store), release 0.4.30

- **PR n°6** (mrcouscous49-ui), `src/claude.rs` : `desktop()` cherche aussi
  `%LOCALAPPDATA%\Packages\Claude_*\LocalCache\Roaming\Claude` et
  `%LOCALAPPDATA%\Claude-Data\*` (Desktop du Store). `tokens()` renvoie tous
  les jetons valables, et `usage_fetch()` les essaie l'un après l'autre (un 429
  ou un 401 passe au suivant). `Fail::Auth` affiche la dernière valeur connue.
- Vérifié : fusion en avance rapide, `qtuild.cmd`, `cargo test`, clippy.
  Un test temporaire a trouvé le jeton de Desktop (`%APPDATA%`) et le relevé
  a répondu 200. Relu : on peut merger, avec des remarques mineures
  (`BACKLOG.md`). Le chemin `Claude-Data` n'existe pas sur ce poste : il a été
  vérifié par le collaborateur.
- 0.4.30 publiée.

### 2026-11-15 : addon « Claude » avec Claude Desktop seul

Problème : l'addon ne lisait que `~/.claude/.credentials.json` (Claude Code
en ligne de commande). Claude Desktop n'écrit pas ce fichier : il donne le
jeton à ses sessions Code directement (`CLAUDE_CODE_SDK_HAS_HOST_AUTH_REFRESH`).
Sans le CLI, l'addon affichait « pas connecté ». Sur le poste, le fichier
du CLI était expiré depuis le 2026-10-24.

- **`src/claude.rs`** : `desktop()` lit les jetons de Desktop dans
  `%APPDATA%\Claude\config.json` (`oauth:tokenCacheV2`, puis
  `oauth:tokenCache`). Ils sont chiffrés par Electron (« v10 » + nonce + AES-256-GCM),
  avec la clé `os_crypt.encrypted_key` de `Local State` (« DPAPI » + DPAPI).
  Il ne garde que les jetons du compte `lastKnownAccountUuid` qui ont le
  scope `user:profile` : les autres reçoivent 403 de `/api/oauth/usage`.
  Lecture seule, jamais de rafraîchissement. Ordre : CLI Windows → Desktop
  → CLI WSL. `token()` réécrit autour de `cli()` / `keep()`, même logique.
  Messages : « Connexion expirée : relance Claude Code ou Claude Desktop ».
- **`src/mail.rs`** : `unprotect_raw()` (DPAPI sur octets), `unprotect()`
  l'utilise.
- **`Ilot.qml`** : description de l'addon (« … ou de Claude Desktop »).
- **Vérifié** : déchiffrement et API testés sur le poste (PowerShell puis
  test Rust temporaire, retiré) : jeton Desktop trouvé, plan Pro, HTTP 200.
  `cargo clippy` (rien de nouveau), `cargo test` OK, `qt\build.cmd` OK.
  Relu par un agent `relecteur` : rien à corriger.
- **Non vérifié** : la page Claude dans l'îlot lui-même, et Desktop installé
  autrement (MSIX ici : les données sont bien dans le vrai `%APPDATA%`).
  Pas de version ni de changelog.
- **Ensuite : 429 de l'API d'utilisation** (proposé par un collaborateur).
  `usage()` respecte `Retry-After` (borné de 1 min à 1 jour). Sans cet en-tête,
  il attend 5 min, puis double à chaque 429, jusqu'à 1 h. Pendant ce délai, aucune
  demande ne part. La dernière valeur bonne est gardée dans le store
  `claude-usage-last` et rendue avec `stale: { why: busy|net, retry|msg }` ;
  une erreur de connexion reste une erreur. Relevés en arrière-plan : toutes les
  10 min. Page : « mis à jour il y a X min » et une ligne grise au lieu de
  l'erreur rouge. Vérifié : un 429 simulé (test temporaire, retiré), la
  compilation, `cargo test`, la relecture (remarques appliquées). La page
  n'a pas été vue en vrai pendant un 429.
- **Traducteur « trop de demandes »** : Google renvoie sa page anti-robots
  (429 « Sorry… ») au client de l'îlot (TLS de Windows), pas à curl. Ce
  n'est donc pas une question de nombre de demandes. On ne contourne pas ce
  filtre. Choix de l'utilisateur : DeepL (API Free), clé intégrée au build.
  - `build.rs` lit `%USERPROFILE%\.ilot\deepl.key` (hors dépôt, comme
    `release.key`) et passe la clé par `cargo:rustc-env`. Sans ce fichier,
    le traducteur reste sur Google.
  - `translate.rs` : DeepL si les deux langues sont connues (sinon Google, par exemple pour le hindi).
    Chaque moteur a sa propre attente après un 429. Sur 456 (quota) ou 403 (clé),
    DeepL est mis en pause 1 h et Google prend le relais. `engine` est ajouté
    à la réponse.
  - `Captions.qml` : avec DeepL, seulement la dernière ligne, toutes les 2 s au plus.
  - Vérifié : vrais appels DeepL (fr, en, zh ; hindi vers Google ; même langue
    sans appel), clé présente dans `ilot_core.dll` et absente des fichiers
    suivis, relu.
  - Non vérifié : les sous-titres en vrai.
- **Lancer en tant qu'administrateur** (page Apps, clic droit d'une appli ou
  d'un fichier .exe/.lnk/.bat/.cmd déposé) : `app_launch_admin`, verbe
  « runas » (invite UAC). Masqué pour les applis du Store (« ! » dans
  l'AUMID), les pages des Paramètres et les éléments `shell:`. Compilé et relu.
  Pas testé à la main : il faut répondre à l'UAC.
- Hooks : ils marchent déjà dans l'onglet Code de Desktop, qui lit
  `~/.claude/settings.json`. Le chat de Desktop n'a pas de hooks. Sur le poste,
  les hooks pointent vers `qt\build\ilot.exe` : couper puis remettre l'option
  dans l'appli installée.

### 2026-11-04 : renommer les applis (nom affiché, mots-clés)

Maquette validée par l'utilisateur (sans la pastille « modifiée ») :
`docs/dev/maquettes/renommer-apps.html`, variante « les deux ».

- **`qt/qml/RenameSheet.qml`** (nouveau) : feuille sur la page Apps, nom
  affiché (vide = nom de Windows), mots-clés en puces (Entrée ou virgule,
  Retour arrière retire le dernier, 2 lettres minimum), « Tout rétablir ».
- **`AppsPage.qml`** : « Renommer… » en tête du clic droit d'une appli et
  d'un jeu, F2 sur l'appli sélectionnée (recherche non vide). `label(a)`
  remplace `a.name` pour l'affichage et le tri. Ligne « via … » sous une
  tuile trouvée par le nom d'origine ou un mot-clé. Stockage :
  `Ilot.folders.names` { id: nom } et `Ilot.folders.keys` { id: [mots] }
  par `saveFolders()` ; rien côté Rust, rien de changé dans Windows.
- **`rank.mjs`** : `search()` prend en option `names(a)` (nom affiché puis
  autres noms, comptés 0,5 de moins) et `via`. Sans eux, même résultat
  qu'avant.
- **Vérifié** : `qt\build.cmd` OK ; qmllint sans nouvel avertissement réel ;
  `search()` testé sous Node (« outil », « screen » trouvent l'appli
  renommée, une appli sans nom ni mot-clé est classée comme avant). Relu par
  un agent de relecture (l'agent `relecteur` n'existe pas sur le poste) :
  rien de bloquant, 5 petits points corrigés.
- **Non vérifié** : rien testé dans l'îlot ouvert. Pas commité.

### 2026-11-04 : disposition du clavier (barre + îlot)

Maquette validée par l'utilisateur : `docs/dev/maquettes/clavier.html`
(variante « les deux » : la barre pour l'état et la commande, l'îlot pour
l'annonce).

- **Rust** `src/kbd.rs` (nouveau ; feature `Win32_Globalization`) :
  - `kbd_get` renvoie `{ layouts: [{ id, short, name, lang }], cur }`.
    `id` est le HKL en hexadécimal. `name` vaut AZERTY, QWERTY ou QWERTZ :
    `MapVirtualKeyExW` lit les touches physiques 0x10 et 0x15. `lang`
    vient de `LOCALE_SLOCALIZEDDISPLAYNAME`. `short` est le code de langue
    (FR, EN), ou AZ / QW quand deux dispositions ont la même langue.
  - `kbd_set(id)` envoie `WM_INPUTLANGCHANGEREQUEST` à la **dernière
    fenêtre au premier plan qui n'est pas l'îlot**, car un clic sur la barre
    met l'îlot au premier plan. Renvoie faux si Windows refuse (fenêtre
    administrateur, UIPI).
  - `watch` relit l'état toutes les 300 ms (toutes les 3 s s'il n'y a
    qu'une disposition). Il émet `kbd` à chaque changement, et l'activité
    `kbd` seulement si la disposition change **dans la même fenêtre**.
    Avec « une disposition par appli », passer d'une fenêtre à l'autre
    n'est donc pas annoncé.
- **QML** :
  - `Ilot.qml` : `kbd`, `kbdCur`, `kbdSet`, `kbdNext`, cas `kbd` des
    activités (`simpleActivity`, 1,4 s).
  - `BarContent.qml` : puce `kbdChip` entre le groupe Wi-Fi/volume et les
    notifications. Elle est visible si plus d'une disposition est
    installée. Le clic droit appelle `kbdMenu`, qui réutilise le `CtxMenu`
    des applis.

Vérifié :
- `cargo clippy` sans avertissement dans `kbd.rs`, et `qt\build.cmd`
  compile.
- Un test temporaire (retiré) lit sur le poste : `EN · QWERTY · Anglais
  (États-Unis)` et `FR · AZERTY · Français (France)`, avec FR en cours.
- Capture de `qt\build\ilot.exe` : la puce « ⌨ FR » s'affiche bien dans
  la barre. Pour la capture, `bar_autohide` était passé à false le temps
  du test, puis `settings.json` a été remis.

Non vérifié (à essayer à la main) :
- Le clic sur la puce, qui change vraiment la disposition de l'appli au
  premier plan.
- L'annonce dans l'îlot, et Win + Espace.
- Le menu du clic droit.
- Le cas d'une fenêtre administrateur.
- Pas de relecture par l'agent `relecteur`, absent du poste : relecture
  faite par l'agent principal.

### 2026-11-03 : Quick Share garde ses fichiers, « Direct » à tort

- **Quick Share** (`Watch.qml`, `onShareOpenChanged`) : les fichiers en
  attente étaient effacés à chaque fermeture de la page, même quand l'îlot
  se repliait parce qu'on allait chercher un autre fichier. Maintenant, ils
  ne sont oubliés que sur une fermeture voulue, îlot ouvert (bouton, Échap,
  choix d'un onglet). Si l'îlot se replie, on les retrouve en rouvrant
  Quick Share, ou en déposant un fichier de plus.
- **« Direct » sur YouTube** (`SeekBar.qml`) : Chromium met la durée à zéro
  (`ClearPosition`, timeline vide) quand il ne connaît pas la position (pub,
  changement de vidéo). L'îlot affichait alors « Direct ». Une durée nulle
  n'affiche plus rien. Un vrai direct dans Chrome a une durée immense, pas
  nulle. Une appli qui annonce un direct avec une durée nulle n'a donc plus
  l'étiquette.
- **Clics involontaires au survol de la pilule** (`Pill.qml`, `peekBox`) :
  pendant `Theme.dur(400)` après l'entrée en survol, une zone au-dessus du
  contenu prend le clic gauche et ouvre le panneau (`Ilot.pillClicked()`,
  comme sur la pilule repliée). Les boutons qui bougent encore (pause,
  suivant, Discord, pochette) ne reçoivent plus de clic. Un appui commencé
  pendant ce délai reste à la zone jusqu'au relâchement.

Vérifié : `qt\build.cmd` compile. Non vérifié en vrai (aucun lancement,
aucune capture). Relu dans la session, pas par `relecteur`, qui n'est pas
installé.
### 2026-11-02 / 03 : compagnon cygne (hors dépôt), plan « pilule masquée »

- **Cygne** : nouveau compagnon, fabriqué hors du dépôt dans `%USERPROFILE%\.ilot\cygne\`.
  **Tout l'état est dans `~/.ilot/cygne/LISEZMOI.md`.**
  - Cygne construit en Python dans Blender 5.2, puis peint par script.
  - Choix de l'utilisateur : style « lac vert » (n° 3), un seul cygne, ni ornements ni
    nénuphars, animations repos et battement d'ailes, de vraies ailes faites de plumes.
  - Méthode qu'il exige : agents en parallèle (repli, ailes, peinture), fusion, puis
    jugement par un agent « directeur artistique », jusqu'à ce qu'il soit satisfait.
  - Dernière version : `m4`, notée 6,5/10 au repos et 5,5/10 au battement (pas satisfait).
    Passe 4 arrêtée en cours de route.
  - Rien d'intégré à l'îlot, rien commité.
- **Pilule masquée par raccourci** (demande de l'utilisateur : « je parle de la pilule
  seulement », Ctrl+Alt+B, état mémorisé après redémarrage). Plan proposé, **en attente de
  son accord**, détaillé dans `BACKLOG.md`. Rien n'est codé.
- Changements trouvés au début de la session, non commités, et laissés tels quels :
  `CLAUDE.md`, `ETAT.md`, `src/quickshare/mod.rs`.

### 2026-11-01 : l'îlot ne démarrait plus avec le PC (0.4.25)

- Cause : `Qs::default()` (`src/quickshare/mod.rs`) faisait
  `Instant::now() - Duration::from_secs(60)`. Sous Windows, `Instant` part
  de l'allumage : lancée par la tâche planifiée ~20-30 s après le boot,
  l'appli paniquait dans `ilot_start` (extern "C") → abort 0xC0000409.
  Avec l'ancienne clé `Run` (2-3 min de retard), le bug ne se voyait pas.
- Trouvé par les minidumps `%LOCALAPPDATA%\CrashDumps\ilot.exe.*.dmp`
  (lldb + `llvm-objdump` : message et `Location` passés à l'appel de panique).
- Correctif : `checked_sub(...).unwrap_or(now)`. Compilé, `cargo test` OK,
  relu ; le message de panique n'est plus dans la DLL. **Non testé par un
  vrai redémarrage.**
- La tâche `Ilot` du poste pointait vers `qt\build\ilot.exe` (option
  réactivée depuis une build de test) : remise sur l'appli installée.

### 2026-10-30 (soir) : pack Zekrom livré avec l'appli

Demande de l'utilisateur (dépôt privé, lui et un ami) : `pets/zekrom/`
versionné, puis livré dans le build. `qtuild.cmd` copie `pets\` dans
`qtuild\pets` (donc install, release, mise à jour) ; `src/pets.rs` lit
le profil puis `pets\` à côté de `ilot.exe` (profil prioritaire à id égal).
- Vérifié : `cargo test pets` (4 ok), build, relu (agent `relecteur`), test
  réel profil masqué (pack trouvé dans `qt/build/pets/zekrom/`), installé.
- Constaté : dépôt privé ⇒ releases en 404 sans compte ; la mise à jour
  automatique ne trouve plus rien (voir `BACKLOG.md`).
- Non publié : la prochaine release (Tidic) embarquera le pack.

### 2026-10-30 : 0.4.25, lancement au démarrage par tâche planifiée

- `src/settings.rs` : « Lancer au démarrage » crée la tâche `Ilot` (schtasks
  + XML, utilisateur courant, sans admin, priorité normale, sans limite de
  durée) ; repli sur la clé `Run`. Au lancement, `migrate_autostart` remplace
  une ancienne clé `Run` par la tâche.
- `qt/src/main.cpp` : `--autostart` attend `Shell_TrayWnd` (60 s au plus)
  avant de démarrer.
- `install.ps1` : tâche par `Register-ScheduledTask` au lieu du raccourci
  Démarrage (supprimé, ainsi que la clé `Run`).
- Compilé, clippy sans nouvel avertissement. Relecture faite dans la session
  (l'agent `relecteur` n'existe pas sur le poste). Non vérifié : un vrai
  redémarrage de session.
- **0.4.25 publiée** le 2026-10-30 (avec le compagnon en sprites du
  collaborateur). Build par `vcvars64 -vcvars_ver=14.44` : voir le piège
  MSVC dans `CLAUDE.md`.
- **Archive 0.4.25 refaite** (même soir) avec `3ef3042` (pack Zekrom livré
  dans `pets\`) : zip et `.sig` remplacés, tag `v0.4.25` déplacé.

### 2026-10-30 : compagnon, retouches avant la 0.4.25

Décisions de l'utilisateur : la 0.4.25 sortira **avec** le moteur de packs ;
easter egg choisi par lui : taper le nom exact du pack (« zekrom ») dans la
recherche des Réglages le propose ; le clic débloque les packs
(`Ilot.ui.petPacksUnlocked`), ouvre Compagnon, éclat + salto. Les 5 clics
sur l'aperçu sont retirés. Compilé, relu, installé, **pas testé en vrai**.
Toujours **rien de commité** : attendre son feu vert.
- Pack (hors dépôt, `%USERPROFILE%\.ilot\pets\zekrom\`) :
  - Charge Foudre allégée (éclair 1 image sur 3, étincelles 1 sur 2) ;
  - Draco-Choc tiré en biais vers le coin haut le plus loin, longueur 45 %
    de la largeur au plus, fondu au bout, `box()` au lieu de la pleine largeur ;
  - planches du buste : hauteurs 99 à 198 pour l'aperçu des Réglages, plus
    50 à 96 pour la pilule à 225-300 % (relecture : sans elles, la pilule
    aurait pris une planche d'aperçu). Script `zekromust_variants.py`,
    source `zk_bust_full` (reproduit les planches validées au pixel près).
- Dépôt : `SettingsPage.qml`, buste du pack centré au-dessus du sol de
  l'aperçu. Il fait ~100 px au lieu de 43, la pilule est inchangée.
- Vérifié : banc hors écran (`qml.exe`, offscreen) ; Draco-Choc vers la
  droite et vers la gauche, Draco-Météore sans coupure en 520 px, aperçu
  rendu au bon endroit ; buste vu dans la pilule repliée (capture réelle) ;
  compilé, relu (agent `relecteur`), installé.
- Bug trouvé au banc : deux `const k` imbriqués dans `drawBeam` levaient
  une `TypeError` après quelques images (moteur JS de Qt). Renommés.
- **0.4.25 commitée et poussée** (`6ccbbc5` travail, `58ecd10` version) avec
  l'accord de l'utilisateur. Release **non publiée** : la clé de signature
  n'est pas sur ce poste ; Tidic doit lancer `release.ps1`.
- Pas vu en vrai : l'aperçu des Réglages dans l'appli installée (îlot masqué
  pendant les captures), les attaques sur le vrai bureau.

### 2026-10-29 : compagnon en sprites (packs), premier pack intégré

**À reprendre à la prochaine session (demande de l'utilisateur) :**
- **Ne rien commiter ni publier sur GitHub** tant que l'utilisateur n'a pas
  validé : le travail est installé chez lui mais reste en local, non commité.
- L'utilisateur considère que **l'easter egg n'est pas fait** : en reparler
  avec lui (ce qu'il veut exactement), puis le tester en vrai. La version
  actuelle (5 clics sur l'aperçu) n'est qu'une première proposition.
- Le personnage n'est « pas encore parfait » : lui demander ce qui reste à
  revoir, puis voir les restes listés dans `BACKLOG.md`.

Moteur générique dans le dépôt, personnage hors dépôt
(`%USERPROFILE%\.ilot\pets\<id>\`, contenu sous droits). Détails et format
de pack : `ARCHITECTURE.md`, section « Packs de compagnon ».
- Nouveaux : `src/pets.rs` (commande `pet_packs`, chemins canonicalisés,
  jonctions refusées, budgets de taille), `qt/qml/PetBust.qml` (buste de la
  pilule, planches pré-réduites par hauteur d'écran, affichage 1:1),
  `SpritePet.qml`, `PetFx.qml` (Canvas actif seulement pendant une attaque,
  bande utile, 60 images/s max), `PackStage.qml` (arrivée, promenade, une
  attaque toutes les 15 à 20 s, jamais deux fois la même).
- Branchés : `Watch.qml` (`cfg.pet = "pack:<id>"`, retour au blob si pack
  absent), `Pill.qml`, `SettingsPage.qml` (puce du pack), `PetWindow.qml`
  (zone de 360 px pour un pack, espèces dessinées inchangées).
- Buste choisi par l'utilisateur dans le navigateur : rendu Blender 768 px,
  réduit et accentué (netteté + contraste), 22 px repliée, 32 px au survol.
  Script : `bust_variants.py`, dans le dossier du prototype (hors dépôt).
- Bugs trouvés au test réel et corrigés : `pet_packs` appelé avant que la
  fenêtre soit connue du Rust (« fenetre inconnue », relance 10 × 500 ms) ;
  `PackStage` lisait `pj` avant son recalcul dans `onPackChanged` (attaques
  jamais chargées) ; première attaque jamais programmée si les attaques
  arrivaient après l'entrée.
- Vérifié : `cargo test` (35 ok), build, 3 relectures, test réel (promenade,
  5 attaques visibles, 3 en 58 s, ≈ 2 % CPU machine, journal vide),
  Réglages › Compagnon en vrai. Installé (0.4.24 + packs), pack choisi.
- Pas vu en vrai : le buste dans la pilule (vocal Discord), le survol. Voir
  `BACKLOG.md`.
- Ensuite, à la demande de l'utilisateur :
  - easter egg : les puces des packs sont cachées dans Réglages › Compagnon
    jusqu'à 5 clics rapides sur l'aperçu (`Ilot.ui.petPacksUnlocked`) ; un
    pack déjà choisi garde sa puce. Relu, compilé, installé, pas testé en vrai ;
  - pack (hors dépôt) : zone passée à 520 px, effets du haut en fondu (plus de
    bord coupé), aura retirée sur l'attaque à faisceau. Vérifié hors écran.
- Incident : la version de test, lancée depuis le Bash de Claude Code, a
  tenté d'installer la 0.4.24 téléchargée et a bouclé (voir le piège dans
  `CLAUDE.md`). Réglé à la main, 0.4.24 installée proprement.

### 2026-10-29 : outils Windows dans Apps

Le lanceur ne listait que `shell:AppsFolder`, où manquent le Gestionnaire
de périphériques, l'Observateur d'événements, l'Éditeur du Registre…
`apps.rs` (`scan`) ajoute maintenant, sans doublon de nom :
- le dossier « Outils Windows » (`{D20EA4E1-…}`) : Gestion de
  l'ordinateur, Planificateur, Moniteur de ressources, Regedit, PowerShell…
  Identifiants AppsFolder, lancés comme avant ;
- tous les éléments du Panneau de configuration (`{21EC2020-…}`) :
  Gestionnaire de périphériques, Son, Options d'alimentation, Programmes et
  fonctionnalités… Identifiant `shell:::{21EC…}\::{CLSID}`. `app_launch`
  l'ouvre par son verbe par défaut (`ShellExecuteExW` sur le PIDL, comme un
  double-clic). `explorer.exe <chemin>` ignorait Espaces de stockage et
  Dossiers de travail. Les 36 éléments ont été testés par ce code : tous
  s'ouvrent. Polices est écarté (dossier réel). `lusrmgr.msc` n'est listé
  que si `gpedit.msc` existe (Windows Famille) ;
- une liste fixe `TOOLS` de System32 : Gestion des disques, Connexions
  réseau, gpedit, lusrmgr, certmgr, Paramètres système avancés,
  Fonctionnalités de Windows, Restauration du système, netplwiz.
- pages des Paramètres, avec l'icône des Paramètres : Windows Update et
  Résolution des problèmes (`ms-settings:troubleshoot`). Elles sont ajoutées
  avant le Panneau de configuration, dont l'élément « Résolution des
  problèmes » n'ouvre plus rien après quelques appels : il est écarté par
  son nom.
Référence : tout le menu Win+X est présent (Terminal, Gestion des disques,
Connexions réseau, Système, Observateur…).
- Liste vérifiée par un test temporaire (453 entrées, toutes avec icône,
  test retiré).
- Ouvertures testées par `explorer.exe <id>`, comme `app_launch` : tous
  les outils de `TOOLS`, Windows Update, le Gestionnaire de périphériques et
  le Moniteur de ressources. Les `.msc` admin s'ouvrent sans invite UAC
  sur ce poste.
- Relu par un agent (rôle `relecteur`) : rien de bloquant, applis
  existantes inchangées. Seconde relecture de `app_launch` : ajout de
  `SEE_MASK_NOASYNC` (le thread s'arrête juste après l'appel), retesté.
- Test final des 36 éléments du Panneau de configuration avec la version
  `NOASYNC`, avec l'accord de l'utilisateur. 35 s'ouvrent ; Résolution des
  problèmes est remplacé (voir plus haut). Les fenêtres du test ont été
  fermées par PID. Les dialogues `rundll32` n'ont pas de fenêtre principale
  pour `Get-Process` : il faut les chercher par `EnumWindows`.
- Mémoire : 233 Mo privés au lancement, contre 222 Mo avant, sur une seule
  mesure. Les `.cpl` tiers (Java, Wacom) ne sont pas chargés.
- Compilé, installé (version finale d'`app_launch` comprise). Mémoire au
  lancement, après 25 s : 194 Mo privés, contre 222 Mo à la référence.
  Pas de hausse visible (une mesure intermédiaire donnait 233 Mo).
- **Incident** : le script de test fermait les « nouvelles » fenêtres par
  différence de titres. Il a fermé le navigateur de l'utilisateur, dont un
  onglet venait de changer de titre. Ne plus fermer de fenêtres que par PID
  du test.

### 2026-10-29 : d'où viennent les ~300 Mo (exploration, sans code)

Répartition mesurée sur le poste, détail et méthode dans
`docs/perf-memoire.md`. Au lancement : 297 Mo privés, 193 Mo au
Gestionnaire, 175 threads. Les gros postes :
- icônes des applis à 64 px : ~80 Mo (liste jumbo du shell) ;
- premier device D3D11 NVIDIA : ~50 Mo ;
- barre du second écran : ~40 Mo ;
- NVML : ~19 Mo ;
- PDH : ~7 Mo.

D3D11 reste le moteur le plus léger : OpenGL, Vulkan et D3D12 dépassent
500 Mo. Le drapeau D3D11 anti-threads n'apporte rien.
- **Rien n'est changé dans le code.** Pistes chiffrées dans `BACKLOG.md`
  (section « Mémoire ») : icônes en 48 px (−80 Mo, à décider pour la
  qualité à 150 %), NVML remplacé (−19 Mo).
- `settings.json` a été modifié le temps d'une mesure (barre coupée), puis
  remis à l'identique (hash vérifié). L'îlot installé a été relancé.
- **Ensuite, icônes à 48 px** (`apps.rs`, `icon_of`) : 297 → 222 Mo privés
  au lancement, 193 → 124 Mo au Gestionnaire. Compilé, installé, relu par
  un agent (seule l'icône d'un jeu sans jaquette, en 56 px, est agrandie
  à 100 %). Qualité validée à l'écran par l'utilisateur. Ligne ajoutée au
  changelog 0.4.24.

### 2026-10-29 : mémoire, comparaison avec Nusa

Demande : l'îlot pèse ~300 Mo chez l'utilisateur ; regarder comment Nusa
tient en ~30 Mo. Rapport complet : `docs/perf-memoire.md`.

- **Nusa** : code non publié (le dépôt ne contient que le site), installeur
  Inno Setup illisible par innoextract 1.9. D'après le site : Rust, rendu
  GPU sans moteur web, dessine seulement quand ça bouge, et l'étagère garde
  des chemins plutôt que des contenus. Copier son rendu maison voudrait
  dire réécrire tout le QML : non adapté. Le principe « références plutôt
  que contenus » s'applique, lui.
- **Corrigé** (`src/system.rs`) : l'historique du presse-papiers gardait
  les 8 dernières images en RGBA brut, soit 15 Mo par capture en 1440p et
  33 Mo en 4K (jusqu'à 265 Mo). Elles sont gardées en PNG (`rgba_png`) et
  décodées seulement dans `clip_copy`. Ratio mesuré : ×4,6 (photos) à ×29
  (interface), sans perte, ~2 ms pour 800 × 540. La miniature et le
  dédoublonnage (hash sur les octets bruts) sont inchangés.
- **Vérifié** : `cargo check` et `cargo clippy --target
  x86_64-pc-windows-gnu --lib` (conteneur Linux, MinGW), sans nouvel
  avertissement. Encodage et aller-retour PNG testés dans un petit
  programme à part, sur les captures de `docs/`. Relu par un agent de
  relecture : rien de bloquant ; appliqué : taille du tampon vérifiée avant
  l'encodage (l'encodeur panique sinon, hors `catch_unwind`), décodage par
  `PngDecoder` sans la limite de 512 Mio, dimensions lues sur l'image
  décodée.
- **Sur le poste (suite de la session, reprise par téléportation)** :
  `main` fusionné (un conflit dans `ETAT.md`), `qt\build.cmd` passe avec
  MSVC, et `install.ps1` a installé la nouvelle version. Mesure : 8 captures
  1080p font passer l'îlot de +67 Mo (ancienne version) à +22 Mo (nouvelle).
  Détail dans `perf-memoire.md`.
- **Non vérifié** : recopier une image de l'historique (Win+V, Entrée) et
  la coller. Un build de test lancé à 13 h 45 était à 449 Mo vers 14 h 50 :
  cette montée n'est pas expliquée (voir `BACKLOG.md`, « Mémoire »).
- **Changelog** : rien n'est ajouté avant la version. Ligne proposée pour
  la 0.4.24 : « **Mémoire** : les images de l'historique du
  presse-papiers sont gardées compressées. Une capture d'écran prend
  quelques centaines de Ko au lieu de 15 à 33 Mo. »
- **À reprendre** : `BACKLOG.md`, section « Mémoire » (une fenêtre Qt =
  un device D3D11, à mesurer d'abord).

### 2026-10-29 : Réglages refaits (onglets groupés, brouillon, thèmes, aperçus)

Maquettes : `docs/dev/maquettes/reglages.html` (direction A, choisie par
l'utilisateur) et `reglages-directions.html` (les 4 directions).

Fait (non commité au moment de l'écriture) :
- **Cartes noires (OLED)** : réglage `cfg.oled` (interface seule, gardé par
  `extra` côté Rust), Réglages › Îlot et pilule. En mode sombre, fond
  `#000` et cartes en tons 4/6/10/14 du neutre du schéma :
  `Theme.oled(p, s)`, appelé par `Ilot.applyTheme` et par les aperçus.
  Vérifié par l'utilisateur.
- **Gel au clic sur Réglages** : mesuré par journal temporaire. `load()`
  remplaçait `Ilot.cfg` à chaque ouverture (≈ 85 ms) : il ne le fait plus
  que si une valeur diffère (1 ms). Création de la page : 75 ms, désormais
  par onglet (Loader par onglet, à la première ouverture). Essayé puis
  retiré : `Loader.asynchronous` sur la page (0,5 s de panneau vide).
- **Onglets groupés** (13) : Personnaliser (Thème, Îlot et pilule, Lecteur,
  Compagnon), Comportement (Alertes, Barre et écran, Jeu et absence, Son),
  Système (Clavier, Météo et agenda, Accessibilité, Addons, Mises à jour).
  Recherche d'un réglage en haut de la liste (`searchIndex`). Les anciens
  noms `general`, `look`, `pill` mènent à `updates`, `theme`, `island` ;
  un nom inconnu mène à Thème.
- **Brouillon** (comme Discord) : `page.set()` remplace `Ilot.setCfg` dans
  les onglets ; `cfg` = `Ilot.cfg` + `draft`. Barre en bas : nombre de
  modifications (clic : liste par onglet), Annuler, Enregistrer (Ctrl+S).
  Point orange sur les onglets modifiés. `Ilot.settingsDirty` : `showTab`
  refuse de quitter Réglages, la barre tremble et rougit
  (`settingsLeaveBlocked`). Restent immédiats : sorties audio, ville,
  agendas, addons, applis du plein écran, raccourcis, écran, démarrage,
  boutons d'action. Touche Windows : l'invite admin s'ouvre à
  l'enregistrement.
- **Thèmes prêts** (13, en cartes) : Ardoise, Brume, OLED, Minuit, Aurore,
  Néon, Coucher de soleil, Forêt, Glace, Papier, Bonbon, Rétro, Monochrome.
  Ils règlent aussi l'horloge et les animations ; `cfg.preset` garde le
  dernier choisi (« Thème perso, d'après X » et « Revenir à X »).
- **Repères du brouillon** : point orange sur chaque réglage modifié
  (propriété `key` de `SubTitle`, `SetRow`, `Chips`), liste « avant →
  après » au clic sur le nombre (clic : va à l'onglet), vignette « Ton îlot »
  (état enregistré) sur l'aperçu. Recherche : « avant : ancien onglet » et
  les anciens noms d'onglets (Général, Apparence, Pilule, Raccourcis)
  trouvent leurs réglages (remplace le tableau « Où est passé… »).
- **Aperçus animés** : `SettingsPreview.qml`, en haut des onglets Thème,
  Îlot et pilule (ouverture en boucle à la vitesse choisie), Lecteur et
  Alertes. Ils suivent le brouillon (palette calculée sans toucher au
  thème). Le compagnon de l'onglet Compagnon suit aussi le brouillon.

Vérifié : build, qmllint (pas de nouvel avertissement hors ceux déjà
présents), captures de chaque onglet par `ILOT_QT_SHOT` avec un code de
test temporaire (onglet, brouillon, tentative de sortie) retiré ensuite.
`settings.json` et `ui.json` comparés à leur sauvegarde : inchangés.

Relu par un agent relecteur à chaque étape. Corrigé après relecture :
interrupteur jamais enregistré coupé puis rallumé (restait « modifié »),
aperçu en couleur auto / pochette et en mode auto / horaire (suivait la
config enregistrée : `Ilot.darkFor(c)` partagé), clic sur le thème déjà en
place. À faire confirmer par l'utilisateur : tant qu'un brouillon existe,
les raccourcis d'onglets, Win+V et le dépôt de fichiers rouvrent Réglages
(barre qui tremble) au lieu de leur onglet, même îlot refermé.

Testé par code temporaire (arguments de ligne de commande, retiré
ensuite ; pas de clics simulés, antivirus) : Enregistrer écrit dans
`settings.json` exactement les clés du brouillon, Annuler n'écrit rien, le
thème OLED appliqué puis enregistré écrit ses 5 clés, recherche « pilule »,
liste avant → après, tentative de sortie. `settings.json` et `ui.json`
remis depuis leur sauvegarde après chaque test.

Non vérifié : clics de souris réels et Ctrl+S (même fonction `save()` que
le bouton), l'invite admin de la touche Windows à l'enregistrement (UAC),
l'aperçu Lecteur avec chaque forme de bouton.
### 2026-10-28 : nouveau compagnon en sprites (prototype hors dépôt)

Aucun fichier du dépôt n'a changé, sauf ce journal et `BACKLOG.md`.

Fait :
- Un modèle 3D de jeu a été rendu dans Blender en style chibi toon :
  aplats et contour Freestyle.
- Les planches de sprites sont prêtes : marche, repos, poses d'attaque, et
  un buste pour la pilule. Les ancres exportées par image donnent la gueule,
  la turbine et les yeux.
- Moteur d'effets en canvas : éclairs, orbes, faisceaux, particules.
- 5 attaques fidèles aux jeux. Validées par l'utilisateur dans le navigateur.
- Tout est rangé hors du dépôt, dans `%USERPROFILE%\.ilot\<prototype>\`
  (`LISEZMOI.md`), car le contenu est sous droits.
- Skill `animer-personnage` pour les prochains personnages.

Prochaine étape : l'intégration dans l'îlot, selon le plan approuvé
(voir `BACKLOG.md`, en tête de la partie Qt).

### 2026-10-26 au 28 : session bugs visuels (0.4.23 à venir)

Méthode :
- 5 relecteurs ont fait une analyse statique par zone, avec de petits tests
  `qmltestrunner` isolés pour une douzaine de mécanismes. Ils ont relevé
  33 bugs.
- L'utilisateur les a triés sur une page avant / après interactive :
  https://claude.ai/artifact/933obEfGm1cT7Kpa9ZTQyz
- Diff des correctifs : https://claude.ai/artifact/JJjwXZ5PGMPWDoscxk676B

Fait (22 fichiers de `qt/qml`) :
- **Clics et survol** :
  - fond qui garde les clics dans `CtxMenu`, la vue du jour (`HomePage`)
    et Playlists (`MediaPage`) ;
  - curseur flèche sur `Btn` et `M3Slider` désactivés ;
  - survol gardé sur le bouton enfant (`ClipsPage`, `TaskPreview`) ;
  - fond de survol dans le menu des Réglages, les pastilles, les notes de
    version et `keyBtn` ;
  - Précédent / Suivant grisés inertes (`HomePage`) ;
  - infobulle bornée à l'écran (`TipWindow`).
- **Soundboard** : `menu()` modifie l'objet de `sb.list`, plus la copie
  `modelData`.
- **Wi-Fi** : liste mise en attente pendant la saisie d'un mot de passe
  (`wifiAsking`, `wifiPending`).
- **Aperçu des fenêtres** :
  - raccroché à la `BarTask` recréée (`Component.onCompleted`, dépendance
    à `anchorItem.x`) ;
  - bord droit borné à `sideMax`, sans réduire la largeur.
- **Rendu** :
  - voiles et progression aux coins arrondis (`CtrlPage`, `SoundsPage`) ;
  - `alwaysRunToEnd` sur les `RotationAnimator` (`CtrlPage`, `PcCard`).
    Le pivot a été mesuré : il est centré ;
  - cadre de sélection des jeux au-dessus de la jaquette ;
  - `scale` sur `dragMa.pressed` (Launcher) ;
  - `Scroller` : position et glisser sur la course restante.
- **Mélangeur** : anneau de focus seulement au clavier (`kbd`), et
  `tone()` (`Qt.darker` 2,2) en thème clair.
- **Thème clair** : texte des cases chaudes de Tâches, et légende d'Usage
  Claude redessinée sur `Theme.inkChanged`.
- **Panneau et pilule** :
  - glissement des pages avec un départ explicite (`Panel.qml`, animation
    `slide`) ;
  - pilule en survol jamais plus étroite que repliée (`Ilot.sizeFor`) ;
  - anneaux de Quick Share masqués à l'arrêt.
- **Assistant** : puces de prompts supprimées, à la demande de l'utilisateur.
- **Abandonné** : la coche « copié » (A22). Depuis la 0.4.22, un clic copie
  et ferme l'îlot.

Vérifié :
- `qt\build.cmd` passe, après la mise à niveau sur `origin/main` (0.4.22).
  Un seul conflit, dans `ClipsPage`, résolu.
- Relecture par `relecteur`. Ses 4 remarques ont été corrigées : largeur de
  l'aperçu, clics d'un processus protégé renvoyés à la ligne, liste Wi-Fi
  périmée, saut d'une page encore visible.
- `qt\build\ilot.exe` a été lancé sur 11 onglets (home, media, ctrl, apps,
  tasks, clips, cusage, walls, pc, mail, settings). `ILOT_QT_LOG` reste vide
  (aucun avertissement QML), et les captures sont correctes.

Non vérifié :
- Aucun survol ni clic réel sur les correctifs : il faut les essayer à la
  souris.
- Les 4 retouches faites après la relecture n'ont pas été relues une
  seconde fois.
- Soundboard et Assistant n'ont pas été ouverts en vrai : leurs addons sont
  désactivés sur le poste.

Suite (2026-10-28) :
- Captures réelles avant / après (7 paires) : https://claude.ai/artifact/T6hQsyFuBhf7pSGj35FRmd
- Chevron des tuiles de Contrôles : le survol épouse la forme de la tuile
  (coins arrondis à droite). Validé à l'écran par l'utilisateur.
- Quick Share : `parse_endpoint_info` garde un appareil visible sans nom
  (17 octets, cas de rquickshare #431), qui prend son nom d'hôte mDNS.
  Test unitaire `quickshare::inbound::tests::endpoint_info` (passe).
  Relu par `relecteur`. Pas testé avec un vrai téléphone.
- Publier : les mises à jour sont signées avec la clé de Tidic, absente de
  ce poste. Seul Tidic peut publier la 0.4.23.

À reprendre : voir `BACKLOG.md`, en tête de la partie Qt (plan des
animations, Quick Share avec iPhone, saut des Réglages à confirmer).

### 2026-10-27 : Win+V, historique au clavier

`ClipsPage.qml`, vue Historique : ↑/↓ choisissent un élément (contour
`Theme.primary`, défilement suivi), Entrée le valide. Valider, au clavier
ou au clic, copie l'élément (`clip_copy`) puis referme l'îlot
(`Ilot.close()`, le focus revient à l'appli d'avant). La page prend le
focus quand l'historique s'affiche (`shown`, et `tabShown` si l'îlot était
déjà ouvert dessus). Échap et F24 remontent toujours jusqu'à la racine de
`Main.qml`. Compilé, relu. Pas de collage automatique : on colle avec Ctrl+V.

### 2026-10-27 : Réglages › Apparence réorganisés

- **Maquette** `docs/dev/maquettes/apparence.html` (actuel avec repères des
  défauts / proposé), validée par l'utilisateur.
- **`SettingsPage.qml`**, section `look` : la grande carte devient huit
  cartes (Couleurs, Îlot, Changer de fond automatiquement remontée,
  Lecteur de musique, Bouton lecture, Barre de progression, Lecteur dans la
  pilule, Onglet Média). Intertitres renommés : « Couleur d'accent »,
  « Style de la palette » (la grille des variantes n'avait pas de titre),
  « Clair ou sombre » (ex « Thème »), « Forme du bouton », « Couleur du
  bouton », « Forme de la pochette », « Type de fond » ; « Fond de l'îlot »
  passe en intertitre. Glisser et molette rejoignent la carte de la pilule,
  la disposition passe en tête de la carte Onglet Média (sous-groupes
  Pochette et Fond en couleur primaire). Aucun réglage ni comportement
  changé.
- **Vérifié** : compilation, captures `ILOT_QT_SHOT` de toute la section
  (TEMP-TEST retirés, settings.json et ui.json inchangés). Relu par un agent
  de relecture (l'agent `relecteur` n'existe pas sur le poste).

### 2026-10-27 : pilule de dépôt des fichiers, page de conversion

- **Pilule de dépôt** (`FileDrop.qml`, nouveau) : des fichiers glissés sur
  l'îlot le mettent en mode peek, agrandi à 480 × 84 (`Ilot.sizeFor`,
  `Watch.dropOpen`). La pilule ne montre qu'une rangée de zones, sans
  panneau ni onglets : Convertir, Réduire (images), Zip, Discord,
  Quick Share, Applis. Lâcher lance l'action, puis le résultat tient sur
  une ligne (Afficher, Ouvrir, Discord, Fermer). « Applis », survolée
  350 ms, ouvre le panneau sur les applis. Ressortir sans lâcher replie
  l'îlot. `Pill.qml` s'efface pendant ce temps.
- **Page de conversion** (`Convert.qml`, nouveau, posée dans `Panel.qml`
  comme Quick Share, `Watch.convertOpen` / `openConvert`). Façon
  Convertio : une ligne par fichier, un format au choix (catégories Image,
  Audio, Vidéo à gauche, formats à droite), « Tout convertir en », puis
  Convertir. Les fichiers sont traités un par un. Un dépôt sur la page
  ajoute des fichiers.
- **Rust** : `files::file_convert` et `ffmpeg_ok`. Les formats sont dans
  une liste fermée. Les images passent par le crate image (conversion en
  RGBA pour webp, bmp et gif ; pas de fichier vide en cas d'échec). Le
  reste passe par ffmpeg, trouvé dans le PATH (`-n`, `-vn` pour une sortie
  audio, pas de fenêtre).
- Essais abandonnés à la demande de l'utilisateur : des zones dans la page
  Applis, puis une page de zones dans le panneau ouvert. `AppsPage.qml`
  est inchangé.
- Vérifié : `qt\build.cmd`, `cargo clippy` (rien de nouveau), journal Qt
  sans erreur, installé. Commandes ffmpeg testées à la main (mp4 vers
  mp3, webm, gif ; mp3 vers opus). Captures de la page de conversion et
  de la liste des formats, prises avec un TEMP-TEST retiré ensuite. Trois
  relectures par un agent, dont les bugs ont été corrigés : pilule
  bloquée, marge sans zone de dépôt, dépôt sur la conversion intercepté
  par l'îlot, fichier vide ou fichier d'un autre supprimé.
- **Non vérifié** : un vrai glisser depuis l'Explorateur, une vraie
  conversion depuis l'appli, l'écriture WebP. Rien n'est commité.
- **Reprendre** : retour du test de l'utilisateur, une ligne dans
  `CHANGELOG.md` (section « à venir »), puis le commit.

### 2026-10-27 : audit, mises à jour signées, réglages, Échap (0.4.22)

Vérification d'un audit externe (8 points). Retenus et corrigés : 2, 3, 5,
et 8 en partie. Écartés : 4 (`lock().unwrap()` ne panique qu'après un
mutex empoisonné), 6 (déjà connu : l'état de la barre est rétabli au
lancement suivant), 7 (`SetWindowRgn` à chaque image déjà retiré ; seul
l'acrylique refait sa forme). Point 1 : le plein écran compile sous
Windows, mais il n'est toujours pas testé en vrai.

- **Mises à jour signées** (`src/update.rs`) : une archive n'est installée
  que si `ilot-<ver>-win64.zip.sig` est valide (ECDSA P-256, `p256` déjà
  présent, sur sha256(zip + `\nilot <ver>`)). Clé publique `SIGN_KEY`. La clé
  privée a été créée dans `%USERPROFILE%\.ilot\release.key` (sans mot de
  passe) : **à sauvegarder**. Le SHA passé au script d'installation est
  maintenant celui des octets vérifiés. `Pending.signed` : un
  `pending.json` d'avant est ignoré.
- **`examples/sign.rs`** : `keygen`, `pub`, `sign`. **`release.ps1`** :
  les 5 étapes de publication, plus la signature et des vérifications
  (changelog daté, arbre propre, commit poussé, clé = `SIGN_KEY`). Notes
  sans BOM. `release.yml` : déclenchement au tag retiré (la CI ne signe pas).
- **`setCfg`** (`Ilot.qml`) : un seul `settings_set` à la fois. Les
  changements faits pendant l'envoi partent ensuite ensemble. À la
  fermeture, l'envoi en cours et l'attente sont renvoyés de façon
  synchrone.
- **Échap après un changement d'onglet** (`Main.qml`) : le focus qui tombe
  sur `contentItem` revient à `root`.
- Vérifié : `qt\build.cmd`, `cargo test --lib update` (aller-retour de
  signature, clé valide), relance de `qt\build\ilot.exe` avec un journal Qt
  vide. Relu par un agent : pas de bug bloquant ; deux remarques appliquées
  (patch en cours renvoyé à la fermeture, BOM des notes).
- **Non vérifié** : une vraie mise à jour signée de bout en bout (il faut
  une release 0.4.23 publiée par `release.ps1`, installée par une 0.4.22).
  Échap et les réglages rapides n'ont pas été testés à la main. Les îlots
  en 0.4.21 ne vérifient pas encore la signature : la 0.4.22 doit être
  publiée avec `release.ps1` pour que la suite soit protégée.

### 2026-10-27 : comparaison avec Nusa, paroles dans la pilule

- **Nusa** (rama2555.github.io/nusa, notch Windows en Rust) : nos courbes
  sont presque les mêmes (même ressort). L'écart d'« effet wow » vient de la
  fluidité, de l'ordre d'apparition et de micro-animations. Maquette
  avant / après : `docs/dev/maquettes/animations.html`. Pistes : contenu
  du panneau décalé à 170 ms, zone cliquable posée une fois par animation
  (BACKLOG « Animations d'ouverture »), compagnon à la fréquence de l'écran,
  ombre portée, jauges d'activité, dépôt de fichier.
- **Maquette implémentée** (validée par l'utilisateur), sauf l'ombre et la
  chute du fichier :
  - `Panel.qml` : opacité 170 ms d'attente + 260 ms à l'ouverture,
    120 ms à la fermeture ; échelle et translation 140 ms d'attente,
    300 ms à la fermeture. `Pill.qml` : la pilule revient après 150 ms.
  - `Main.qml` `updateHit` : pendant une animation, la zone de l'îlot
    couvre max(dessinée, cible × 1,1, précédente) (`hitBox`), donc plus
    de `SetWindowRgn` à chaque image. Taille exacte au repos.
    `setBackdrop` reste appelé à chaque image en mode acrylique (le flou
    doit suivre la forme).
  - `Ilot.qml` : horloge d'ambiance en `FrameAnimation` (`ambFrames`)
    quand `ambSmooth` (promenade du compagnon, ou îlot ouvert avec aurore
    ou contour rgb / pulse), Timer de 40 ms sinon. `ambDelta` = durée du
    dernier pas, utilisé par `Aurora.qml`.
  - `Pill.qml` actBox : à l'arrivée d'une activité, l'icône rebondit
    (`iconK`) ; la barre OSD se remplit avec dépassement et le nombre
    compte (`fillK`, animation `intro`).
  - `AppsPage.qml` : cadre de dépôt en fondu, échelle 1,015 et étiquette
    (« Ranger dans *dossier* » / « Relâcher pour choisir une action »).
  - Pas faits : l'ombre (le masque de la fenêtre coupe tout ce qui sort
    de l'îlot, voir BACKLOG) ; la chute du fichier dans la grille (le
    dépôt ouvre un menu ou range dans un dossier, pas de tuile).
  - Vérifié : compilé, journal vide, capture de l'îlot ouvert (Média)
    normale. Relu : rien de bloquant ; appliqué : `ambSmooth` restreint à
    ce qui se voit, étiquette de dépôt gardée pendant le fondu. Non
    vérifié à la main : ouverture et fermeture, volume, dépôt de fichier.
- **Paroles dans la pilule** (Réglages › Lecteur › Pilule repliée, clé
  `player_mini_lyrics`, désactivée par défaut) : la ligne chantée suit le
  disque, la pilule s'élargit à chaque ligne (320 px max). L'état des
  paroles (`ly`, `lyOn`, `loadLyrics`, `parseLrc`) est passé de
  `MediaPage.qml` à `Ilot.qml`, partagé entre l'onglet Média et la pilule.
  Repliée, la position est relue à l'heure de la ligne suivante (timer à un
  coup dans `Pill.qml`), pas en sondage. La ligne prend la couleur de la
  pochette (`playerPal.primary`, éclaircie en thème clair avec l'îlot noir)
  avec un halo dégradé de la même couleur (20 %) qui suit le dépliage.
  Texte dans le style des paroles de l'onglet Média, selon
  `player_layout` : colonne = blanc gras + lueur `MultiEffect` de la
  couleur du lecteur ; côté à côte = couleur du lecteur en demi-gras. Une
  pastille claire a été essayée à la place du halo, puis retirée à la
  demande de l'utilisateur.
  Tant qu'une ligne s'affiche, la pilule ne garde que le disque et la ligne
  (`mini.lyOnly`, largeur `lyPillW + 110` dans `sizeFor`). L'heure, les
  icônes, le compagnon et le voyant caméra/micro sont masqués ; le voyant
  pourrait être gardé, à décider par l'utilisateur.
- Vérifié : compilé, journal Qt vide au lancement. Relu par un agent : rien
  de bloquant. Deux remarques appliquées (index hors limites, sondage de
  250 ms remplacé par le réveil sur la ligne suivante).
- **Icônes affichées en texte** (absentes du sous-ensemble de police,
  vérifié avec fontTools) : `pause_circle` (Réglages › Apparence, « Bouton
  lecture ») → `play_arrow` ; `check_circle` (pastille Valorant « Prêt »,
  `Watch.qml`) → `check` ; `pause_circle` et `hourglass_empty` (statuts
  dans `TasksPage.qml:600`) → `pause`, `hourglass_top`. Les autres
  icônes du QML sont toutes dans la police.
- Non vérifié : le rendu avec une vraie chanson synchronisée, et l'onglet
  Média après le déplacement (paroles, nouvel essai après erreur). À tester
  par l'utilisateur. Rien n'est commité.
### 2026-10-27 : pas de focus devant une appli en plein écran (0.4.22)

- **Demande** : que l'îlot ne puisse pas prendre le focus quand une appli
  est en plein écran, ou en plein écran fenêtré.
- **`winctl.cpp`** :
  - tant que `covered` est vrai, le style `WS_EX_NOACTIVATE` est posé sur
    la fenêtre (`noActivate`, remis à chaque relevé de 500 ms) : un clic ne
    l'active pas ;
  - `grabFocus` ne fait rien si la fenêtre qui couvrait l'écran
    (`m_coverFg`) est encore au premier plan. Tous les chemins de focus
    passent par lui : le signal QML `grabFocus` et `@focus` côté Rust.
  - Le plein écran fenêtré est déjà compté quand la fenêtre sans bordure
    couvre l'écran sans être « agrandie ». Une fenêtre agrandie ne compte
    que si elle est choisie en « Personnalisé ».
- **`Ilot.qml`** : devant une appli en plein écran, l'îlot ouvert se replie
  quand la souris le quitte, même épinglé. S'il a été ouvert par un
  raccourci sans la souris dessus, il se replie au bout de 3 s.
- **Relecture** (agent général) : rien de bloquant. Les deux remarques ont
  été appliquées : le repli après 3 s, et `m_coverFg` (un relevé qui date
  de 500 ms après un Alt+Tab ne bloque plus le focus).
- **Vérifié** : la même chose que ci-dessous (syntaxe clang et qmllint).
  **Non compilé avec `qt\build.cmd`, non testé en vrai.**

### 2026-10-27 : réglage « Îlot en plein écran » (0.4.22, à venir)

- **Demande** : un réglage pour l'îlot en jeu, avec quatre modes : normal
  (masqué en plein écran), toujours affiché, masquer auto, et personnalisé
  (choisir les applis devant lesquelles il se masque).
- **C++, `qt/src/winctl.*`** : nouvelles propriétés `fsMode`, `fsApps`,
  `covered` et `fsExe`. `fullscreen` veut maintenant dire « la fenêtre se
  masque », selon le mode. `covered`, c'est le plein écran brut (en
  « custom », c'est aussi une appli choisie et agrandie). Le mode « auto »
  utilise `pollPeek` (50 ms) : la souris sur les 2 px du haut, dans le tiers
  central de l'écran, rappelle l'îlot. Il reste tant que la souris est sur le
  masque de la fenêtre (+24 px), puis se masque 0,6 s après son départ.
  L'exe au premier plan est lu une fois par pid (`exeOf`). Le calcul du
  plein écran est le même qu'avant.
- **QML** :
  - `Main.qml` lie `fsMode` (`cfg.fs_hide`) et `fsApps` (`cfg.fs_apps`).
  - `Ilot.qml` : `covered`, `fsApps`, `fsSkip` et `sawFullscreen`
    (`cfg.fs_seen`, 8 au plus, sans les fenêtres système).
  - `barVisible`, `topBand`, les notifications, le mode absent,
    l'installation auto et le compagnon suivent `covered` : ils sont masqués
    en plein écran, même si l'îlot reste affiché.
  - `SettingsPage.qml` : bloc « Îlot en plein écran » dans Jeu et absence,
    composant `FsAppRow`, fenêtres ouvertes lues avec `bar_windows`, champ
    pour taper un `.exe`.
- **Rust** : rien. La touche Windows reste rendue à Windows en plein écran
  (`fullscreen_foreground`), quel que soit le mode.
- **Vérifié** (session cloud sous Linux, pas de Windows) :
  `clang++ -fsyntax-only` avec cible mingw et en-têtes Qt 6.4 de
  `winctl.cpp` ; syntaxe QML avec `qmllint` de PySide6, sans les modules du
  projet.
- **Relecture** : un agent général (pas de `relecteur`). Rien de bloquant.
  Cinq points faibles corrigés : `covered` pour une fenêtre agrandie en
  « custom », fenêtres système exclues de `fs_seen`, borne basse en y dans
  `pollPeek` (écran placé au-dessus), setters différés
  (`QTimer::singleShot`) et `Qt.callLater` pour `sawFullscreen`, chargement
  des fenêtres ouvertes à la création de la liste.
- **Non vérifié** : **rien n'est compilé avec `qt\build.cmd`**, et rien n'a
  été testé en vrai. À faire sur le poste : compiler, puis tester les
  quatre modes avec un jeu en plein écran et une vidéo F11, et « Masquer
  auto » avec deux écrans.

### 2026-10-27 : Apps, Launcher et Jeux inversés, dossiers, commandes

- **Demande** : les launchers étaient dans « Jeux » et les jeux dans
  « Launcher ». Pouvoir supprimer les dossiers. Plus de commandes « > ».
- **Inversion** (`Ilot.qml` `seedGames`, `AppsPage.qml`) : la puce des jeux
  détectés s'appelle « Jeux ». Le dossier « Jeux » devient « Launcher ».
  Migration `folders.layout` 1 → 2 : dans l'ancien dossier, seuls les
  launchers restent (`launcherHints`). Le reste passe dans `folders.games`.
  Un jeu passe avant un launcher (`gameHints` : Minecraft, Valorant, Lunar
  Client, Genshin…). Nouvelle installation : dossier « Launcher » + jeux dans
  `folders.games`.
- **Dossiers** : `folderMenu` agissait sur le `modelData` du Repeater, qui
  est une copie. Supprimer et renommer étaient donc perdus. Le dossier est
  désormais retrouvé par id.
- **Commandes** : volume N %, muet, lecture/pause, pistes, « Ouvrir » +
  onglets activés, Corbeille, Téléchargements, dossier des fonds,
  gestionnaire des tâches de Windows, actualiser les applis et les jeux,
  mise à jour.
- Vérifié : compilé, la migration a tourné sur le `folders.json` du poste
  (sauvegarde prise avant). Relu par un agent : pas de bug, deux remarques
  appliquées (libellé du mode jeu, ancien `seeded:false` avec « Jeux »).
- Non vérifié : la suppression et le renommage d'un dossier au clic, et les
  nouvelles commandes, à tester par l'utilisateur. Rien n'est commité.

### 2026-10-26 : sélecteur Bluetooth (Contrôles)

- **Demande** : sélecteur Bluetooth avec appairage, et appareils déjà
  appairés dans l'onglet Contrôles.
- **Rust, nouveau `src/bt.rs`** : `bt_list` (appairés, classique + BLE, avec
  état connecté et icône d'après la classe / l'apparence, puis appareils
  trouvés), `bt_scan(on)` (DeviceWatcher sur les non-appairés ; arrêt seul
  après 20 s sans `bt_list` ; relancé si Windows l'a interrompu),
  `bt_pair` (appairage personnalisé : ConfirmOnly accepté, code envoyé à
  l'interface par l'événement `bt_pin`, réponse par `bt_pair_answer` ; un
  seul à la fois), `bt_unpair`, `bt_connect` (casques et enceintes :
  `IKsControl` `KSPROPSETID_BtAudio` ONESHOT_RECONNECT / DISCONNECT sur les
  pilotes retrouvés depuis les sorties audio, comme ToothTray).
  `Cargo.toml` : `windows-collections`, feature
  `Win32_Media_KernelStreaming`. `--check-all` affiche `bt:` (6 s de
  recherche).
- **QML, `CtrlPage.qml`** : chevron sur la tuile Bluetooth → feuille
  « Bluetooth » (Appareils appairés / À proximité), composants `BtHead` et
  `BtRow`. L'état des actions est gardé dans la page par identifiant
  (`btOps`) : le sondage (2 s) recrée les lignes quand la liste change, et
  ne la remplace pas pendant la saisie d'un code.
- **Vérifié** : clippy propre ; `--check-all` liste les 3 appareils
  appairés du poste (manette Xbox, Stadia, casque « Zen Air Plus » reconnu
  audio) ; essai temporaire (retiré) : 2 pilotes KS trouvés pour le casque ;
  capture de la feuille (`ILOT_QT_SHOT`) correcte. Installé.
- **Relecture** : un agent général (pas de `relecteur` sur le poste). Il a
  trouvé la recréation des lignes toutes les 2 s (état perdu, saisie du code
  impossible), la recherche non relancée après coupure de la radio, deux
  appairages simultanés, et le nom vide qui visait toutes les sorties :
  tout est corrigé.
- **Non vérifié** : appairage réel d'un nouvel appareil (avec code),
  connexion / déconnexion réelle du casque, oubli. À tester par
  l'utilisateur. Limites dans `BACKLOG.md`.
- **Publié** en 0.4.21 (tag `v0.4.21`), à la demande de l'utilisateur.

### 2026-10-26 : paroles des vidéos YouTube

- **Constat.** Une vidéo YouTube lue dans le navigateur donne pour titre
  « Artiste - Titre (Clip officiel) » et pour artiste la chaîne
  (« ArtisteVEVO », « Artiste - Topic », un label), sans album.
  `clean_title` coupait au « - » : la recherche portait sur « Artiste ».
- **`src/lyrics.rs`.** Nouvelle fonction `youtube()` : sans album, si le
  titre est « gauche - droite » et que la gauche ressemble à la chaîne, ou
  que la chaîne a un suffixe YouTube (`VEVO`, ` - Topic`, `Official`), ou
  que le titre a une mention vidéo entre parenthèses (official, clip,
  lyrics, audio, video…), on cherche (gauche, droite nettoyée de
  `ft.`/`feat.`/`|`/guillemets). Sans « - » : (chaîne sans suffixe, titre
  nettoyé). Sinon rien ne change. Recherche LRCLIB + NetEase sortie dans
  `lookup()`. Le cache reste indexé par l'artiste et le titre d'origine.
  Test `youtube_titles` (sans réseau).
- **Vérifié.** `cargo test --lib lyrics` OK, clippy sans avertissement dans
  `lyrics.rs`, le Rust compile dans `qt\build.cmd`.
- **Build.** Premier essai : lien de `ilot.exe` en échec (LNK1104, l'appli
  tournait).
- **Retour utilisateur : ne marchait pas.** Titre réel reçu de Chrome :
  `【Ado】Raven Sky` (artiste « Ado », sans album, 252 s). Ajout de
  `strip_jp()` : retire les `【…】` et prend le contenu de `「…」` comme
  titre ; `video_tag` lit aussi `【…】`. Essai réseau (test temporaire,
  retiré) : `lookup("Ado", "Raven Sky")` renvoie les paroles synchronisées.
  **Piège** : les deux builds précédents étaient en échec silencieux (lien
  de `ilot.exe` raté, code de sortie perdu par `powershell -Command`), donc
  `qt\build\ilot_core.dll` restait l'ancienne (la copie de la DLL est une
  étape après le lien). Lire `%errorlevel%` dans le `cmd /c` et la date de
  `qt\build\ilot_core.dll`. Rebuild vérifié puis `install.ps1` : version
  installée et lancée depuis `%LOCALAPPDATA%\Programs\Ilot`. Pour lire les métadonnées envoyées par le
  navigateur : script PowerShell WinRT (`GlobalSystemMediaTransportControlsSessionManager`).
- **Second morceau** : `Leina 「誓い」 Music Video` (clip de 191,8 s, morceau
  NetEase de 176,7 s). NetEase rejetait au-delà de 8 s d'écart. Pour une
  vidéo, si rien d'horodaté n'est trouvé, nouvel essai NetEase sans la
  durée. Essai réseau OK, installé (DLL du 26/10 12:54 dans
  `Programs\Ilot`). Limite : l'intro d'un clip peut décaler les paroles
  horodatées.
- **Validé par l'utilisateur** : paroles de 「誓い」 trouvées (cache du
  26/10 14:22). Section « À venir » dans `CHANGELOG.md`, poussé sans
  release ni changement de version (demande de l'utilisateur).
- **Non vérifié.** Pas de relecture par l'agent `relecteur`
  (absent du poste).

### 2026-10-25 : 0.4.20 (sorties affichées, Réglages › Son)

- **Demande** : pour les amis qui ont Voicemeeter, VB-Cable, Sonar…, choisir
  les sorties montrées par l'îlot.
- **Maquette validée** : `docs/dev/maquettes/sorties.html` (le style de
  Contrôle et de Réglages y est recopié du QML).
- **Choix de conception**, issus de 3 agents (UX, utilisateur de Voicemeeter,
  avocat du diable) :
  - liste noire, sans aucun masquage automatique (chez un utilisateur de
    Voicemeeter, la sortie virtuelle est celle qu'il utilise) ;
  - la sortie par défaut est toujours visible ;
  - avant le premier choix, le tri automatique est inchangé, et le premier
    choix part de son état ;
  - on peut renommer une sortie.
- **QML seul** :
  - nouvel onglet Son dans `SettingsPage` (composant `OutRow`) ;
  - filtrage dans `Mixer.rebuild` et dans `CtrlPage` : feuille, icône tune,
    ligne « N sorties masquées », encart du premier lancement ;
  - outils communs dans `Ilot.qml`.
- **Correctif lié** : le nom court du mélangeur abîmait « Speakers
  (Realtek(R) Audio) » en « Speakers Audio) ». Le nommage est maintenant
  commun au mélangeur et aux Réglages (`Ilot.outInfo`).
- **Colonne d'onglets de Réglages** : 12 onglets ne tenaient plus à la taille
  normale. Les boutons passent à 36 px et l'espacement à 2 px.
- **Relectures** : 6 séries, chaque fois par 2 agents `relecteur` neufs
  (13 relecteurs en tout). Les dernières se sont appuyées sur des bancs
  `qmltestrunner` qui reproduisent la vraie hiérarchie : focus, Échap,
  clics, `loadOuts`. Les défauts trouvés ont été corrigés au fur et à
  mesure : Échap entre deux renommages, focus rendu à la racine de la
  fenêtre, chargement initial vide, envoi à la fermeture, débordement de la
  colonne d'onglets, clics dans les marges. La dernière série (2 relecteurs)
  a tout validé.
- **Vérifié** :
  - compilation, et qmllint sans avertissement nouveau (hors singletons non
    résolus) ;
  - expressions régulières testées sous node ;
  - capture réelle de Contrôle en tri automatique, identique à avant.
- **Vérifié dans l'appli réelle** (poste à 9 sorties Sonar, réglages
  sauvegardés puis restaurés) :
  - **Captures** : Contrôle (mélangeur), Réglages › Son et feuille
    « Sortie audio », chacune en tri automatique puis avec un choix fait
    (sorties masquées, sortie absente, noms choisis).
  - **Vrais clics et vraies touches** (SendInput et SendKeys sur l'îlot
    ouvert), puis lecture de `settings.json` :
    - le premier interrupteur part du tri automatique ;
    - Entrée valide un nom, Échap l'annule et l'îlot reste ouvert ;
    - passer d'une ligne à l'autre enregistre la première ;
    - un clic dans le vide de la carte valide ;
    - Échap après les renommages referme l'îlot ;
    - quitter 62 ms après un clic enregistre quand même le choix (envoi à
      la fermeture).
  - **Défaut trouvé par ces tests, et corrigé** : le texte du tri
    automatique faisait remonter les lignes de 52 px au premier choix. Il
    est maintenant sous les listes.

### 2026-10-25 : 0.4.19 (mélangeur multi-sorties)

- Maquette validée : `docs/dev/maquettes/melangeur.html` (version « A
  pratique » : pastilles de sorties + liste groupée), avec filtre multiple,
  sans préréglages ni compteur d'applis. Différences dans l'appli : niveau
  dans le coin des pastilles, mode « essentiel » ci-dessous.
- Mode « essentiel » (demandé après la 1re capture réelle : 9 sorties, trop) :
  avec Sonar, seulement Game / Chat / Media / Aux ; sinon la sortie par
  défaut ; plus toujours la sortie par défaut et toute sortie où joue une
  vraie appli (hors « Sons système »). Bouton « +N » = tout montrer.
  `audiodg.exe` est ignoré ; « Sons système » seulement sur la sortie par
  défaut. Logique dans `Mixer.qml`, `rebuild()`.
- Publiée : tag `v0.4.19` poussé le 2026-10-25 (CI lancée, fin non suivie).
- **Retours de l'utilisateur attendus** sur le mélangeur (il a des choses à
  redire) : repartir de là.
- Rust (`src/audio.rs`) : `mixer_all`, `mixer_set` avec `device` optionnel,
  `device_volume_set`, `app_route` / `app_route_get` (fabrique WinRT
  `Windows.Media.Internal.AudioPolicyConfig`, vtable reprise d'EarTrumpet),
  `hide_stale` (masque la session inactive restée sur l'ancienne sortie),
  cache nom + icône par exe. Feature `Win32_System_WinRT`. Tests `#[ignore]`
  `route_reel` et `route_chrome` (lancent leur propre processus et restaurent
  la préférence).
- QML : nouveau `Mixer.qml` dans la carte audio de `CtrlPage`. Profils de
  volume retirés de l'interface, de `Watch` (plus appliqués au lancement d'un
  jeu) et de `SettingsPage`. Police : `drag_indicator` et `star` ajoutées
  (310 ligatures, axes FILL 0 / GRAD 0 / opsz 24 / wght 400).
- `shell.cpp` : `ILOT_QT_SHOT_TAB=<onglet>` ouvre l'îlot avant la capture
  `ILOT_QT_SHOT` (tests).

Vérifié : `cargo clippy`, `cargo test` (28 + 3 ignorés), tests réels de
routage (Sonar respecte le routage ; Chrome bascule à chaud, le lecteur WinMM
de PowerShell seulement après relance), `qt\build.cmd`, capture réelle de
l'onglet Contrôles avec les 9 sorties du poste, relectures `relecteur`.
Non vérifié : glisser, filtre et sélecteur à la vraie souris dans l'appli
(validés seulement hors appli par `qml.exe` et dans les maquettes).

### 2026-10-24 : 0.4.18 (patch lecteur)

- Maquette `docs/dev/maquettes/lecteur-reglages.html` validée.
- Correctif des coins de l'onglet Média.
- Nouveaux réglages du lecteur. Clés : `player_btn` (none), `player_btn_color`,
  `player_btn_ink`, `player_btn_spin` / `player_btn_morph` / `player_btn_pop` /
  `player_btn_glow`, `player_bar_size` / `player_bar_amp`, `player_art` (disc),
  `player_spectrum` (null = suit la pochette), `media_blur` / `media_drift` /
  `media_dim`, `player_mini_ring` / `player_mini_spin`.
- `Theme.lift` et boucle `overIsland` corrigés (voir `BACKLOG.md`, « Fait »).
- `Ilot.spectrumOn` coupe la capture audio.
- Numéro : prévu en 0.4.17, mais une autre session avait publié la 0.4.17
  (addon Claude) entre-temps ; rebasé et publié en 0.4.18.
- Vérifié : build + install OK, qmllint sans nouveau type d'avertissement,
  journal Qt vide au démarrage, 2 relectures (aucun bloquant).
- Non vérifié à l'écran : rendu des coins, pochette ronde + spectre, réglages
  du fond, nouvelle section Réglages.

### 2026-10-24 : addon « Claude », utilisation de l'abonnement

- **Demande.** Afficher l'utilisation de Claude, à la semaine et « au jour ».
  Claude ne publie pas de limite journalière : on montre la **session de
  5 h** et la **semaine** (plus Opus / Sonnet s'ils existent), comme `/usage`
  dans Claude Code.
- **Source.** `GET https://api.anthropic.com/api/oauth/usage` (en-tête
  `anthropic-beta: oauth-2025-04-20`) avec le jeton OAuth de Claude Code
  (`~/.claude/.credentials.json`, Windows puis WSL démarrés ; le jeton
  valable le plus longtemps). On ne le rafraîchit **jamais** : le jeton de
  rafraîchissement changerait et Claude Code serait déconnecté. Expiré :
  message « relance Claude Code ». Réponse gardée 1 min (10 s si Actualiser).
- **Fichiers.** `src/claude.rs` (`usage`, commande `cc_usage` dans
  `lib.rs`), nouveau `qt/qml/ClaudeUsagePage.qml`, entrée `cusage` du
  catalogue dans `Ilot.qml`. Relevé à l'ouverture puis toutes les 2 min,
  seulement quand la page se voit : rien en arrière-plan.
- **Projection.** Rythme moyen depuis le début de la fenêtre (5 h ou 7 j,
  déduit de `resets_at`) : « ≈ 68 % à la remise à zéro » ou « limite
  atteinte vers 16:10 », et partie claire de la barre jusqu'au niveau prévu.
  Rien d'affiché avant 5 % de la fenêtre écoulée (trop peu de recul).
- **Graphique façon Agent Burn** (Melvynx, `agent-burn.melvynx.dev`) :
  nouveau `qt/qml/UsageChart.qml` (Canvas). Utilisation sur toute la fenêtre
  (choix Session / Semaine), relevés en trait plein, prévision en tirets
  jusqu'à la remise à zéro (ou jusqu'à 100 %), rythme régulier en pointillés,
  point « maintenant ». Phrase d'état au-dessus (« De la marge… », « Rythme
  serré », « Limite atteinte vers… »). Contrairement à Agent Burn, l'axe
  montre l'utilisé (comme les cartes), pas le restant.
- **Historique.** `claude::record` garde les relevés dans
  `%LOCALAPPDATA%\Ilot\claude-usage.json` (fenêtre en cours seulement ; un
  point par changement ou toutes les 15 min). `claude::watch` relève toutes
  les 5 min tant que l'addon `cusage` est activé. Le jeton WSL n'est cherché
  que si celui de Windows ne sert pas (évite `wsl.exe` toutes les 5 min).
  `iso_ms` convertit `resets_at` (test `date_iso`).
- **Pièges.** Police d'icônes en sous-ensemble (`data_usage` absente, noté
  dans `CLAUDE.md`). Une propriété `data` sur un `Item` masque ses enfants
  (onglet vide) : renommée `usage`.
- **Vérifié.** Point d'accès testé avec `curl` (session 47 %, semaine 40 %).
  Build complet OK, clippy sans avertissement dans `claude.rs`, pas d'erreur
  QML au démarrage.

### 2026-10-24 : Apex, plus de minuteur ni de fausse « Partie trouvée »

- **Constat (utilisateur).** Dans Apex, un minuteur apparaissait sans
  recherche lancée, et parfois « Partie trouvée » sans recherche. Cause :
  hors Valorant, l'îlot ne sait pas si on est en file. Il prenait « autre
  fenêtre au premier plan » pour « en attente » (minuteur), et une lecture
  disque > 25 Mo/s pendant 2 s pour « carte en chargement » ; Apex lit autant
  dans le lobby.
- **Choix de l'utilisateur.** Minuteur retiré hors du jeu (Valorant garde son
  vrai temps de file). Détection : clignotement de la fenêtre seulement.
- **`src/activity.rs`.** `MatchWatch` ne garde que `HSHELL_FLASH` ; retrait de
  `read_bytes`, `LOAD_RATE` et des imports devenus inutiles.
- **`Watch.qml`.** La pilule et l'aperçu n'affichent plus « En attente
  depuis » ; le minuteur QML ne passe plus à 1 s hors du jeu.
- **Vérifié.** Build complet, `cargo test` 27/27, clippy sans nouvel
  avertissement, aucune erreur QML au démarrage. **Pas testé en jeu** : reste
  à voir si Apex fait clignoter sa fenêtre quand la partie est trouvée (sinon,
  plus d'alerte pour Apex).

### 2026-10-24 : hooks Claude Code aussi pour Claude lancé dans WSL

- **Constat.** `ilot.exe --claude` marche déjà depuis WSL : l'interop lance
  l'exe Windows, le JSON passe par stdin, l'événement arrive dans l'îlot
  (≈ 70 ms). Il manquait seulement les hooks dans le `~/.claude/settings.json`
  **côté Linux**, que Claude Code dans WSL lit à la place de celui de Windows.
- **`src/claude.rs`.** Le bouton « Installer » / « Retirer » traite aussi les
  distributions WSL (`wsl.exe --list --quiet`, sans `docker-desktop*`) : pour
  chaque `\\wsl.localhost\<distro>\home\*\.claude` (et `/root`) existant,
  mêmes hooks avec la commande `'/mnt/c/.../ilot.exe' --claude`. L'état ne
  regarde que les distributions déjà démarrées (`--running`), pour ne pas
  réveiller WSL en ouvrant les réglages. Libellé : « (Windows et WSL) ».
- **Vérifié.** `cargo test` : nouveau test `chemin_wsl`. Clippy sans
  avertissement dans `claude.rs`. Build complet OK. Détection testée : seul
  `Ubuntu/home/tidic/.claude` est trouvé, état « pas installé » tant que WSL
  n'a pas les hooks.

### 2026-10-23 (suite) : variantes choisies dans l'atelier, intégrées

Page de variantes `docs/dev/maquettes/atelier.html`, aux dimensions réelles
de l'îlot. Choix de l'utilisateur :
- pilule repliée B ;
- pilule survolée A ;
- widget de l'accueil C ;
- onglet Média A ;
- molette C.

- **Pilule repliée** (`Pill.qml`) :
  - plus d'égaliseur `Eq` (fichier gardé, il ne sert plus) ;
  - disque de 18 dans un anneau de progression de 24, dessiné avec un Shape
    de deux `PathAngleArc` ;
  - Timer de 2 s, actif seulement en replié pendant la lecture ;
  - largeur avec média : 183 (avant 200).
- **Molette** : option `cfg.player_wheel`, désactivée par défaut, dans
  Réglages > Lecteur. Pendant la lecture, la molette règle le volume de l'appli
  qui joue (`app_volume_get` / `app_volume_set`, pas de 4 %), sinon le volume
  général.
- **Accueil** (`HomePage.qml`) : la carte musique est refaite d'après la
  maquette. Fond pochette floutée, pochette 198, titre qui défile, PlayBtn,
  précédent / suivant, SeekBar. L'ancien disque, ses 48 bras et `VizBars` sont
  retirés (`VizBars.qml` gardé, il ne sert plus).
- **Onglet Média** : tailles alignées sur la variante A, à 708×459 (pochette
  156, colonne 340, boutons 44 / 58 / 44 dans `MediaControls` big), lueur sur
  la ligne de paroles active.
- **`Ilot.updateViz`** : la capture du son ne tourne plus que si quelqu'un la
  lit (compagnon, fond « aurore », onglet Média).

Vérifié :
- compilé et installé ;
- journal Qt vide au lancement ;
- relu par l'agent `relecteur`, remarques appliquées.

Non vérifié : le rendu à l'écran, aucun survol ni ouverture n'a été fait en
automatique. Publié en 0.4.16.

### 2026-10-23 : refonte du lecteur de musique (style Swiftify)

Plan : `docs/dev/PLAN-MEDIA.md`. Maquette validée par l'utilisateur :
`docs/dev/maquettes/media.html` (à ouvrir dans un navigateur). Swiftify, c'est
https://github.com/swiftify-org/swiftify, un lecteur Spotify en Qt/QML + Rust,
sans licence : on reprend les valeurs, pas le code.

- **Survol de la pilule** (`Pill.qml`, 460×76 dans `Ilot.sizeFor`) : pochette,
  titre, artiste, barre de progression cliquable, précédent / lecture /
  suivant. Rien de tout ça n'ouvre le panneau. Le clic ailleurs l'ouvre comme
  avant.
- **Nouveaux composants** :
  - `SeekBar.qml` : barre ondulée (`shaders/wave.frag`), qui s'épaissit au
    survol, avec poignée et bulle de temps. Le seek part au relâchement, et
    pas de seek si la piste a changé pendant le glisser.
  - `PlayBtn.qml` : bouton « cookie » festonné (`shaders/cookie.frag`), qui
    tourne en lecture. Blanc avec une lueur colorée dans l'onglet Média.
- **Onglet Média** (`MediaPage.qml`) :
  - disposition en colonne, paroles à droite, ou côte à côte, paroles en
    bandeau ;
  - pochette festonnée (`shaders/scallop.frag`) entourée d'un anneau de
    spectre (`shaders/ring.frag`) ;
  - halo flou ; pochette réduite et assombrie en pause ;
  - titre qui défile ;
  - fond pochette floutée qui dérive lentement ;
  - pastilles « Paroles » / « Playlists » ; plus de `VizBars` dans la page.
- **Accueil** : la carte musique gagne la barre de progression et la couleur
  du lecteur.
- **`Ilot.qml`** :
  - `seekDrag` / `setSeekDrag` : l'îlot ne se replie pas pendant un glisser,
    et se replie au relâchement hors de l'îlot ;
  - `seek()` relit `media_get` (tout de suite si refus, 1,5 s après sinon) ;
  - `playerPal` : couleur du lecteur ;
  - `artColor()` tourne aussi quand le lecteur suit la pochette.
- **Réglages > Apparence > Lecteur de musique**, en `cfg.player_*` : couleur
  (pochette, thème ou pastille), barre ondulée ou plate, bouton festonné ou
  rond, bouton de l'onglet Média blanc ou en couleur, pochette, disposition,
  glisser la pochette pour changer de titre (désactivé par défaut).
- **Rust `media.rs`** :
  - `media_action` renvoie le booléen de l'appli ;
  - `MediaInfo` gagne `can_seek`, `can_next` et `can_prev`, qui valent vrai
    si la lecture échoue.
- `M3Slider` gagne `accent` et `trackColor` (valeurs par défaut inchangées).

Vérifié :
- `qtuild.cmd`, `install.ps1` (installée et relancée), `cargo clippy` (pas
  de nouvel avertissement), `cargo test` (26 ok).
- Pas d'erreur de qmllint sur les fichiers touchés.
- Journal Qt sans erreur au lancement.
- Capture réelle de la pilule survolée : pochette, barre, 3 boutons, Discord.
- Maquette testée dans Chromium (Playwright) : glisser hors de l'îlot,
  boutons sans ouverture, resynchro, direct.
- Deux relectures par l'agent `relecteur`, remarques appliquées.

Non vérifié (à tester à la main) :
- glisser la barre puis relâcher hors de l'îlot dans la vraie appli ;
- seek dans Spotify et dans un navigateur ;
- onglet Média ouvert, paroles, pochette festonnée et anneau ;
- thème clair, tailles de pilule S et L ;
- CPU en survol et onglet ouvert (l'ondulation et la dérive du fond tournent
  tant qu'ils sont visibles).

Non commité.

### 2026-10-20 : « Fin de tâche » dans le menu clic droit de la barre

- `BarContent.qml` : entrée « Fin de tâche », sans confirmation comme la
  barre des tâches Windows. Message « Fin de tâche refusée » s'il y a un refus.
- `src/bar.rs` `task_end(ids)` : tue le processus de chaque fenêtre (pid
  dédoublonné). Pour une UWP (ApplicationFrameHost), il vise le pid d'une
  fenêtre enfant ; une UWP réduite compte comme refusée. Le nom est lu sur le
  handle qui sert à terminer. Sont refusés : l'îlot, `explorer` et
  `tasks::PROTECTED` (devenu `pub(crate)`). `exe_of` est découpé en
  `exe_of_pid` / `image_name`.
- Piège : `qt/fonts/MaterialSymbolsRounded.ttf` est un sous-ensemble
  (303 icônes). `dangerous` et `block` n'y sont pas : il faut vérifier les
  ligatures (fontTools, table GSUB) avant d'utiliser une nouvelle icône.
- Compilé, relu par un agent. Pas testé à la souris.

### 2026-10-20 : onglet Tâches regroupé comme Windows

Reprise du plan de la session du 19 (non commitée) : commit, puis rebase sur
`origin/main`. Deux autres sessions avaient publié les versions 0.4.12 à
0.4.14 entre-temps. Le seul conflit était dans `ETAT.md`. Travail fait par
4 agents en parallèle, puis un intégrateur.

- **ETW abandonné** (choix de l'utilisateur). Le groupe « Utilisateurs du
  journal de performances » (S-1-5-32-559) est actif sur le compte, mais
  sans admin les fournisseurs Kernel-Disk, Kernel-Network, Kernel-File et
  Kernel-Process répondent « Accès refusé ». Seul TCPIP passe. Disque et
  réseau par ligne restent donc comme avant.
- **`src/procgroup.rs`** (algorithme pur, 13 tests). Règles vérifiées par
  captures du Gestionnaire prises au même moment :
  - une app comprend le processus à fenêtre, ses descendants du **même exe**
    et son `conhost`. EpicWebHelper sous EpicGamesLauncher, et claude sous
    pwsh, ont leur propre ligne ;
  - appli du Store : tout le paquet (`ident_of` → `pkg:<famille>`).
    « Spotify Launcher » regroupe Spotify, le launcher et crashpad ;
  - arrière-plan : une ligne par arbre de même exe (`tree:<pid>:<ms>`),
    **sans** fusion par nom. Deux EpicWebHelper frères font deux lignes,
    comme chez Windows ;
  - un svchost par ligne (`svc:`), un csrss par ligne (`one:`).
- **`src/svc.rs`** : `services_by_pid()` (EnumServicesStatusExW, cache 5 s,
  ≈ 31 ms par relecture). Lignes « Hôte de service : X » ou « X +N », et
  services listés quand on déplie la ligne.
- **`tasks.rs`** :
  - statuts : Suspendu (threads lus dans `SystemProcessInformation`), Ne
    répond pas (`IsHungAppWindow`, sur la CoreWindow pour le Store), Mode
    efficacité (PowerThrottling, cache 5 s) ;
  - ligne « Interruptions système » ;
  - fenêtres du Store attribuées à la vraie appli ;
  - chemin illisible retenté toutes les 10 s, caches bornés à 512 ;
  - `task_kill(key, members)` revérifie l'heure de création sur le handle
    (`born_at`) avant `TerminateProcess`.
- **QML** :
  - le groupe est identifié par `key` ;
  - fin de tâche par `members`, refusée pour `svc:` et `sys:` ;
  - icône, chemin et bouclier propres à chaque sous-ligne ;
  - icône de statut avec info-bulle.
- **Vérifié** :
  - `cargo test` 26/26, clippy propre dans les fichiers touchés, qmllint
    sans nouvelle catégorie ;
  - `install.ps1` OK, journal Qt vide au démarrage ;
  - relu deux fois par `relecteur` : 3 corrections appliquées, le reste est
    dans le BACKLOG ;
  - les 10 premières lignes (triées par mémoire) sont identiques au
    Gestionnaire, dans le même ordre et à 0,7 Mo près : Zen 19, Spotify,
    Discord 6, EpicWebHelper, DWM, Everything, Claude Code, Defender,
    EpicGamesLauncher, Explorateur.
- **Coût** : `tasks_get` passe de 15 à 21-22 ms (la liste des services
  revient toutes les 5 s), seulement quand l'onglet est ouvert.
- **Incident** : la première version d'un test de l'intégrateur
  (`principal_seulement…`) pouvait tuer des `cmd.exe` du poste en
  arrière-plan. Le test a tourné 2 fois avant d'être corrigé. Il ne vise
  plus que ses propres pid.
- **Piège** : depuis le Bash de Claude Code, un heredoc Python qui contient
  des `\\` ou `\n` dans des chaînes Rust les abîme. Il faut passer par Edit
  ou par un script `.py` écrit avec Write.
- **Non vérifié** :
  - l'onglet affiché dans l'îlot (le clic simulé n'ouvre pas l'îlot) ;
  - le tri inversé, le menu clic droit, la fin de tâche à l'écran ;
  - « Ne répond pas » sur une vraie appli bloquée.

### 2026-10-20 : barre, aperçu qui se fermait, menu clic droit des applis

Retour d'usage : l'aperçu des fenêtres se fermait quand on descendait vite
de l'icône vers lui. Demande : un menu clic droit sur les applis de la barre.

- **Cause** : un même mouvement rapide fait entrer dans l'aperçu avant de
  quitter `tasksHover`. L'entrée arrête `hideTimer`, la sortie le relance, et
  l'aperçu se ferme sous la souris.
- `TaskPreview.qml` : `hideTimer` ne ferme plus si l'aperçu est survolé.
  `Ilot.previewOpen` et `hideBarLater` sont gérés par `BarContent` (aperçu
  ou menu ouvert).
- `BarContent.qml` : clic droit sur une appli. Un `CtxMenu` sous la barre,
  dans les zones cliquables, propose :
  - « Nouvelle fenêtre » : `app_launch` si l'AUMID est dans `Ilot.apps`,
    sinon la nouvelle commande `task_new` (lance l'exe) ;
  - « Fermer la/les fenêtre(s) ».

  Le menu se ferme 800 ms après que la souris a quitté le menu et les applis,
  ou quand l'appli n'a plus de fenêtre. Il garde la barre affichée en
  masquage auto.
- `src/bar.rs` `task_new(path)` + `lib.rs`.
- Compilé, qmllint sans nouvel avertissement, relu par un agent. Pas testé à
  la souris. Défaut connu, déjà présent pour l'aperçu : près de l'îlot, le
  menu peut passer sous lui.

### 2026-10-20 : alerte « partie trouvée » au lancement d'un jeu, son

Retour d'usage : l'assistant de jeu sonnait aussi au lancement du jeu, et
le carillon (bips `Beep`) ne plaisait pas.

- **Cause** : pendant le launcher et le chargement, la fenêtre du jeu n'est
  pas encore au premier plan. Le joueur est donc vu « hors du jeu ».
  `MatchWatch` prenait alors la lecture disque du chargement initial (ou un
  clignotement de fenêtre) pour une partie trouvée.
- `src/activity.rs` : `seen` retient l'id du jeu déjà vu au premier plan.
  La veille « partie trouvée » ne s'arme qu'après ça. `seen` est remis à zéro
  quand plus aucun jeu ne tourne.
- `Watch.qml` : partie trouvée et rappel Valorant jouent `Backend.bubble()`,
  le son de l'assistant Claude. `Backend::chime` est supprimé.
- Compilé (`build.cmd`), relu par un agent. Pas testé en jeu.
- Limites relevées à la relecture :
  - un jeu relancé en moins de 3 s garde `seen` ;
  - si `playing()` retient un processus sans fenêtre du dossier du jeu,
    l'alerte ne part jamais. Avant, ce cas donnait de fausses alertes.

### 2026-10-19 : gestionnaire des tâches, chiffres alignés sur Windows

Audit par deux agents (chiffres mesurés contre les compteurs Windows, et QML),
puis correctifs, relus par `relecteur`.

- **Ce qui était déjà juste** (mesuré) : mémoire = « Working Set - Private »
  pour les 259 processus, CPU brut, E/S, réseau total, GPU (max des moteurs).
- **CPU** (`src/tasks.rs`) : le coefficient turbo passe de « % Processor
  Performance » (moyenne qui compte les cœurs au repos) à
  Utility / Processor Time. Les lignes étaient 5 à 25 % sous l'en-tête ; la
  somme des lignes rejoint maintenant l'en-tête, à 0,6–1,6 % près, ce qui
  correspond aux interruptions et aux DPC.
- **Disque** : les compteurs d'E/S comptent aussi les tubes et le cache
  (exemple : zen.exe à 33 Mo/s pour un disque à 1 Mo/s). Ils sont ramenés au
  débit physique (`PhysicalDisk(_Total)\Disk Bytes/sec`). La somme est
  juste ; la répartition reste approximative (voir BACKLOG).
- **`MIN_GAP` 500 ms** entre deux relevés (clic sur un groupe, fin de tâche
  juste après le minuteur) : il remplace l'amorce de 300 ms et le `.max(0.2)`
  qui sous-évaluait les taux.
- **QML** (`TasksPage.qml`) : chevron à gauche de l'icône (il la recouvrait) ;
  tri sur les valeurs affichées (les lignes à « 0 % » ne s'échangent plus) ;
  second clic sur une colonne pour inverser le tri ; pas de réordonnancement
  pendant une confirmation ou avec le menu ouvert ; `tasks_stop` à la
  destruction de la page ; nettoyage d'`opened` ; message après 3 échecs ;
  mémoire toujours en Mo avec une décimale (« 1 523,5 Mo », espace
  insécable U+00A0 car Rubik n'a pas U+202F) ; plus de « 1000 k » ; cellule
  réseau par ligne non colorée ; colonnes mémoire et disque élargies.
- **Vérifié** : `cargo test` 6/6, clippy sans avertissement dans `tasks.rs`,
  `install.ps1` OK, journal QML vide au démarrage, `qmllint` sans nouvelle
  catégorie, `fmtMem` testé dans `qml.exe`. Sonde du relecteur (6 relevés
  sous charge) : CPU des lignes ≈ en-tête, disque = débit physique à
  ±0,02 Mo/s, aucune valeur aberrante.
- **Comparaison à l'écran** (captures simultanées des deux gestionnaires,
  îlot piloté par clics simulés) :
  - mémoire identique au dixième de Mo (Zen 1 172,6, Discord 445,8,
    Explorateur 178,6, Defender, ilot) ;
  - CPU total 12 % contre 11 %, Zen 4,5 % contre 4,0 % : l'îlot relève
    toutes les 2 s, Windows toutes les secondes ;
  - GPU total 36 % contre 36 %, disque 0 % contre 0 % ;
  - écarts de regroupement seulement : Everything et son service forment
    une seule ligne, RustDesk aussi, alors que Windows les sépare.
- **Trouvé à l'écran et corrigé** :
  - « 256 pro… » était coupé dans l'en-tête : le compte va maintenant à côté
    de « Programme » ;
  - Claude Code n'avait pas d'icône. Son updater renomme l'exe qui tourne
    (`claude.exe.old.<n>.<pid>`), et `QueryFullProcessImageNameW` renvoie ce
    nom sans `.exe`. On reprend alors le chemin NT d'origine, s'il finit par
    `.exe` et existe.
- **Rafraîchissement chaque seconde**, comme Windows (avant : 2 s). Coût
  mesuré sur 20 s, onglet ouvert : 12 % d'un cœur à 2 s, 19,7 % à 1 s
  (1,0 → 1,6 % du total, 12 cœurs). Rien quand l'onglet est fermé.
- **CPU : mauvais compteur, partout.** Retour de l'utilisateur : tout
  colle sauf le CPU. Une sonde horodatée (`% Processor Utility`, `Time`,
  `Performance`, `GetSystemTimes`, sysinfo) a été croisée avec des captures
  du Gestionnaire prises à la même heure. Résultat : le Gestionnaire (onglet
  Processus) suit **`% Processor Time`**, pas `Utility`, qui est ~12-25 %
  plus haut à cause du turbo (exemple : 18 % au Gestionnaire, Time 18-23,
  Utility 25-35). Corrigé :
  - `system.rs` (accueil, barre, îlot en jeu), `activity.rs` (bilan de
    session de jeu) et l'en-tête de `tasks.rs` lisent
    `\Processor Information(_Total)\% Processor Time` ;
  - lignes de `tasks.rs` : temps CPU brut / (durée × cœurs), sans le
    facteur turbo ;
  - premier relevé après l'amorce sur 1 s (`FIRST_GAP`) : sur 500 ms, il
    tombait sur le pic d'ouverture de l'îlot (jusqu'à 45 % affichés).
  - Vérifié : 12 paires de captures prises au même instant par un seul
    processus PowerShell (îlot 8-12 %, moyenne 9,7 ; Gestionnaire 8-13 %,
    moyenne 10,7), et accueil 15 % contre 16 %.
  - Piège de mesure : lancer un PowerShell par capture crée des pics de
    20-30 % de CPU qui faussent la comparaison. Il faut capturer depuis un
    seul processus qui tourne en boucle. Autre piège : quand le Gestionnaire
    (lancé en admin) a le focus, Windows bloque les clics simulés
    (`mouse_event`). Il faut d'abord activer une autre fenêtre
    (`WScript.Shell.AppActivate`).
- **Non vérifié** : tri inversé, menu clic droit et fin de tâche à l'écran.

### 2026-10-19 : survol et infobulles du panneau (après 0.4.12)

Retour d'usage : aucune infobulle (boutons de session, onglets…), y compris
après 0.4.12. Diagnostic par `console.log` temporaires et `ILOT_QT_LOG`. La
fenêtre d'infobulle s'affichait bien (test forcé au démarrage), mais les
boutons du panneau ne recevaient jamais le survol. **Cause** : `hoverZone`
(`Main.qml`), un `Item` en z 1000 qui couvre tout l'îlot, panneau ouvert
compris, portait un `HoverHandler`. Il prenait le survol à tous les boutons
du panneau : pas d'info-bulle, pas de surbrillance. Un bouton survolé avant
que la zone grandisse ne voyait jamais la souris partir, d'où les
infobulles bloquées.

- `Main.qml` : le survol de l'îlot est détecté par un `HoverHandler` sur
  `root` (ancêtre de tout, il ne bloque personne) et un test du point dans
  `hoverZone`. `hoverZone` ne garde que sa géométrie (`updateHit`).
- `TipWindow.qml` : placée à chaque `Ilot.tipChanged`, puis `raise()`.
- `Ilot.qml` (`setMode`) : `tip = null` à chaque changement d'état.
- **Vérifié par l'utilisateur** : survol et infobulles dans le panneau, la
  pilule grandit toujours au survol. Le simulateur de souris en PowerShell
  est bloqué par l'antivirus : ne pas réessayer (mémoire).

### 2026-10-18 : optimisations (pistes 7, 11, 13 à 16 de `perf-pistes.md`)

- **Visualiseur de l'onglet Média** : un seul `ShaderEffect`
  (`qt/shaders/vizbars.frag`) remplace les 48 `Rectangle`, qui refaisaient
  chacun leur `Gradient` en JS à chaque trame. Les 24 niveaux passent en 6
  `vector4d`. Le dégradé est interpolé en prémultiplié, comme avant. Les
  barres de l'accueil (24, couleur unie) ne changent pas. Les **3 bandes
  repliées ne sont pas faites** (voir `BACKLOG.md`). Le 15 trames/s replié
  existait déjà.
- **Verr. Maj** : quand le crochet clavier de `winkey` tourne, il réveille le
  relevé (`events::CAPS`) au relâchement de Verr. Maj et à l'appui sur Maj.
  Le relevé relit alors l'état à 20, 150 et 400 ms, avec un relevé de
  sécurité toutes les 2 s. Sans crochet, on garde le sondage à 120 ms. La
  luminosité, le registre, le presse-papiers et Steam étaient **déjà** passés
  en événements. Le tube Discord en vocal (60 ms) reste à faire
  (`BACKLOG.md`).
- **Pages déchargées** (`Panel.qml`) : après 5 min de panneau fermé, les
  pages autres qu'Accueil, Média, Applications, Presse-papiers et Assistant
  sont déchargées, sauf l'onglet en cours, puis `gc()` est appelé. Ajout
  d'`Api.unlisten`, utilisé par Réglages et Soundboard. Mail et Contrôles
  remettent `Ilot.overlay` à zéro quand ils sont détruits.
- **Images** : `IlotImages::requestImage` décode avec
  `QImageReader::setScaledSize`. La qualité JPEG reste par défaut, sans la
  réduction DCT rapide, qui demande une qualité inférieure à 50.
- **Couleur du thème** : la commande `theme_source` (`src/theme.rs`,
  crate `material-colors` 0.4.2, car la 0.5 demande rustc 1.97) remplace
  `Backend::imagePixels`, le `WorkerScript` et `quant.mjs` (supprimé).
  L'algorithme est le même : QuantizerCelebi à 128 couleurs puis Score, sur
  l'image réduite à 128 px (fond) ou 64 px (pochette).
- **`opt-level = 3`** : la DLL passe de 9,0 à 12,2 Mo.
- **Propriétés QML typées : non fait.** Le singleton `Ilot` porte le nom du
  module, donc les outils ne voient pas ses membres (`BACKLOG.md`).
- **Vérifié** : `cargo test` 6/6, clippy sans nouvel avertissement (56,
  comme avant), Rust, C++, QML et shader compilés. Relu par un agent
  généraliste, ses remarques sont appliquées : dégradé prémultiplié, bord
  du shader en `fwidth`, Maj et relevés multiples pour Verr. Maj, overlay de
  Mail et de Contrôles. Compilé, lancé sur l'onglet Média sans erreur
  QML ni shader au journal, installé et publié en 0.4.12. **À
  regarder à l'usage** : le rendu du visualiseur de l'onglet Média, la
  couleur du thème après un changement de fond (elle doit être identique),
  et Verr. Maj.

### 2026-10-18 : infobulles

- Ajout de `tip:` sur les boutons-icônes qui n'en avaient pas : flèches du
  calendrier, retour et fermeture des panneaux, contrôles média (îlot et
  pastille), minuteur (Pause, Reprendre ou Démarrer), volume de l'accueil,
  chevron des tuiles de contrôle, connexion Wi-Fi. Les pastilles de couleur
  des réglages n'en ont pas.
- Barre : le survol d'une icône de la zone de notification n'envoie plus
  `WM_MOUSEMOVE` à l'appli (`Tray.click(..., "hover")`). Certaines applis
  ouvraient leur propre infobulle, qui ne se fermait jamais. Notre infobulle
  affiche déjà `modelData.tip`. La branche `"hover"` de `Tray::click` n'est
  plus appelée.
- **Vérifié** : qmllint ne signale rien de nouveau, relu par un agent
  généraliste (`relecteur` indisponible), sa remarque sur le minuteur est
  appliquée. Compilé et publié avec la 0.4.12.

### 2026-10-18 : 0.4.11, processus « principal »

Retour d'usage : terminer une sous-ligne a fermé tout le programme (c'était
sans doute le processus principal, dont les autres dépendent). Une autre
sous-ligne a fait planter un seul onglet (processus de rendu, comportement
normal). Ajouts : `Proc.ppid`, `Sub.main`. Est principal une racine du
groupe qui a au moins un enfant dans ce groupe, avec un parent né avant
l'enfant (contre les PID réutilisés). Des instances indépendantes, comme
plusieurs notepad, ne sont pas marquées. Dans le QML, ça donne « PID x ·
principal », la confirmation « Tout fermer ? » et une infobulle
d'avertissement. Nouveau test avec cmd → cmd → ping. Tests 6/6, clippy
propre, relu par `relecteur` (sa remarque sur les instances indépendantes
est appliquée). Compilé et installé.

### 2026-10-18 : 0.4.11, nom de Spotify

`apps::file_description` coupe maintenant au premier `\0`. Pour Spotify
(paquet Store), `VerQueryValueW` annonce une longueur qui va plus loin que
le zéro final, d'où « Spotify\b8…FileV ». Vérifié par un test temporaire sur
le vrai `Spotify.exe`, qui renvoie « Spotify » (test retiré ensuite : il
dépend du poste). Compilé et installé.

### 2026-10-18 : 0.4.11, groupes développés dans le gestionnaire des tâches

- **Rust** (`src/tasks.rs`). `tasks_get` prend `expanded` (noms des groupes
  ouverts). Seuls ces groupes reçoivent `procs`, une liste de `Sub` : pid,
  `created` (heure de création en ms, exacte en JS), titre de la fenêtre
  (`GetWindowTextW`, sans message envoyé aux autres processus), CPU,
  mémoire, disque, GPU et connexions. `pids_with_window` renvoie maintenant
  pid → HWND. `task_kill` prend `pid` et `created` en option. Un seul
  processus est alors terminé, et seulement s'il porte toujours ce nom et
  cette heure de création (contre la réutilisation des PID).
- **`src/host.rs`** : `State::of`, réservé aux tests (`#[cfg(test)]`).
- **QML** (`TasksPage.qml`). Un clic sur un groupe de plusieurs processus
  le développe ou le replie (chevron à gauche du nom). Les sous-lignes ont
  la clé `nom/pid`, font 32 px, sont en retrait et sans icône. Chacune a sa
  fin de tâche (bouton, et « Fin du processus » au clic droit). `opened`
  garde les groupes ouverts, même quand l'onglet est fermé. `again` relance
  un rafraîchissement demandé pendant qu'un autre est en cours. Le bouton
  s'arme sur `key` au lieu de `name`, et il est désarmé quand on replie le
  groupe.
- **Vérifié.** `cargo test` : 5/5, dont un nouveau test qui lance deux
  `ping`. Il vérifie que le groupe ouvert est seul à recevoir son détail,
  qu'un PID avec un autre nom ou une autre heure de création est refusé, et
  qu'on termine un seul des deux `ping`. `cargo clippy` : aucun nouvel
  avertissement. `qt\build.cmd` et `install.ps1` OK, aucune erreur QML au
  démarrage. Mémoire privée : 227 Mo, sans changement. Relu par
  `relecteur` : deux remarques appliquées (heure de création, désarmement).
  **Pas manipulé à la main** : le clic sur un groupe, l'affichage des
  sous-lignes et la fin d'un seul processus dans l'interface restent à
  confirmer.

### 2026-10-18 : 0.4.11, gestionnaire des tâches retravaillé

Audit par deux agents `relecteur` (Rust et QML), puis réécriture de
`src/tasks.rs` et `qt/qml/TasksPage.qml`, relue par un troisième.

- **Chiffres.** `NtQuerySystemInformation(SystemProcessInformation)`, un seul
  appel par tick, remplace sysinfo pour les processus (sysinfo ne sert plus
  qu'à `Networks`). Raison : sysinfo ouvre chaque processus, et 142 sur 279
  refusaient sans admin (svchost, postgres…), d'où 0 % de CPU et une mémoire
  surévaluée. La struct `SpInfo` est maison (256 octets, vérifiés par un
  assert). Le chemin de l'exe vient de `QueryFullProcessImageNameW`, sinon de
  la classe 88 (`SystemProcessIdInformation`) + `QueryDosDeviceW`. Il est mis
  en cache par pid + heure de création.
- **Amorce.** Au premier relevé, ou après plus de 6 s sans appel, un relevé
  d'amorce est suivi d'une pause de 300 ms. Sinon, débits et CPU seraient des
  moyennes depuis le démarrage.
- **`tasks_stop`.** Nouvelle commande, appelée quand l'onglet se cache : elle
  libère PDH, `Networks`, le tampon et les caches par pid.
- **`task_kill`.** Passe par `TerminateProcess` (plus de `taskkill.exe` par
  processus) et renvoie `{killed, denied}`.
- **QML.** `ListModel` synchronisé sur place (`sync()`, clé = nom en
  minuscules), au lieu d'un tableau remplacé toutes les 2 s. Ce remplacement
  ramenait la liste en haut et recréait ~1 500 objets. Ajouts : menu clic
  droit (`CtxMenu`) avec Fin de tâche, Ouvrir l'emplacement et Rechercher en
  ligne ; tri en cliquant les en-têtes de colonnes ; virgule décimale.
- **Vérifié.** `cargo clippy` sans nouvel avertissement. `cargo test` : 4/4,
  dont un nouveau test qui relève svchost avec des valeurs non nulles et
  compare le chemin NT converti à `exe_path`. Build complet et `install.ps1`
  OK, aucune erreur QML au démarrage dans `ILOT_QT_LOG`. **L'onglet n'a pas
  été manipulé à la main par Claude** : défilement, clic droit et fin de tâche
  restent à confirmer à l'usage.

### 2026-10-18 : 0.4.10, Claude Code dans l'îlot + plantages de Tidic, publiée

**Fonctionnement.** Les hooks Claude Code (`UserPromptSubmit`, `Stop`,
`SessionEnd`, `Notification idle_prompt`) lancent `ilot.exe --claude`. Ce
processus est traité en tête de `main.cpp`, avant le mutex : il lit le JSON du
hook sur stdin et l'envoie par `WM_COPYDATA` (`'ILCC'`) à la fenêtre
`IlotTray`. `shell.cpp` le relaie en événement `claude`, qui arrive dans
`Watch.qml` (`onClaude`).

**Fichiers.**
- Nouveaux : `src/claude.rs`, `qt/qml/ClaudeMark.qml`,
  `qt/shaders/claude.frag`.
- Modifiés : `main.cpp`, `shell.cpp/.h`, `backend.cpp/.h` (`bubble`,
  `foreground`), `Watch.qml`, `Pill.qml`, `Ilot.qml`, `SettingsPage.qml`.
- `serde_json` passe en `preserve_order`.

**Vérifié.**
- Le build passe, `cargo test` aussi (2 tests).
- Le passage par stdin fonctionne : animation et minuteur affichés puis
  effacés, vus sur des captures d'écran.
- Une seule instance tourne, et `--claude` met environ 80 ms.
- Relecture par l'agent `relecteur`. Ses points ont été corrigés : hook
  `idle_prompt`, ordre des clés gardé, filtre de messages retiré, id de
  session validé, largeur pendant le fondu, BOM, sauvegarde unique.

**Ensuite, avec l'utilisateur.**
- Le son jouait trop rarement : la condition « terminal plus au premier
  plan » est retirée. Ajout d'un bouton « Tester ».
- L'animation a été atténuée (halos × 0,4, couleurs plus sourdes).
- Ajout d'un journal des hooks dans `%TEMP%\ilot-claude.log`.
- Vérifié avec `claude -p` : UserPromptSubmit, puis Stop, puis SessionEnd
  arrivent ; l'animation s'affiche puis s'efface. Hooks installés par le
  bouton : les clés de `settings.json` sont intactes. L'utilisateur a validé.

**Fusionné** : le commit fdf06a6 de Tidic (plantages, voir l'entrée plus
bas), mis avant le nôtre. Release `v0.4.10`.

**Non vérifié** : la consommation au repos sans session (la mesure stricte
reste à faire).

### 2026-10-18 : maquette de l'animation Claude Code

- Tâche de Tyz dans le tableau de suivi de l'équipe (Google Sheets).
- Plusieurs variantes essayées en maquette web. Retenu : **L4**. Ce sont
  4 nœuds orange en orbite qui fusionnent en étoile Claude, en boucle de 5 s.
  À la fin, un son court, puis l'animation et le minuteur s'effacent.
- Ajouté : `docs/design/claude-code/README.md` (spécification, minutage,
  couleurs, pistes de portage QML et hooks) et `maquette.html` (référence).
- Vérifié : le script de la maquette passe `node --check`. Le rendu visuel a
  été validé par l'utilisateur sur la maquette en ligne. **Rien n'est codé
  dans l'appli.**
- Prochaine étape : planifier l'implémentation (hooks, tube nommé dans
  `main.cpp`, `ShaderEffect` dans la pilule) et choisir le son.

### 2026-10-18 : plantages de l'îlot (dumps du 16 et du 17)

Neuf plantages en deux jours, retrouvés dans `%LOCALAPPDATA%\CrashDumps`
(`ilot.exe.<pid>.dmp`) et lus avec `cdbX64.exe` (WinDbg). Il y avait deux
causes :
- **Pointeur nul dans `Tray::setEnabled`** (6 dumps, `[rcx+0x58]`, qui
  correspond à `m_thread.joinable()`). L'appel venait de `Shell` à la
  fermeture ou au « Recharger » : un événement `settings` en attente arrivait
  pendant que les membres de `Shell` (le moteur QML) étaient détruits, alors
  que `Tray::instance()` était déjà nul. Correction : `~Shell` se désabonne
  d'abord de `Backend`, de `qGuiApp` et des écrans, et les deux appels à
  `Tray::instance()` sont protégés.
- **Bug de Qt dans `QDxgiVSyncService`** (2 dumps, thread de rendu,
  `_purecall` ou corruption du tas). Il survient quand l'écran ou le GPU
  change (veille, rebranchement). Correction : `QT_D3D_NO_VBLANK_THREAD=1`
  dans `main.cpp`, sauf si la variable est déjà définie.

Vérifié : ça compile avec `qt\build.cmd`, et l'îlot se relance.
Non vérifié : aucune fermeture, aucun « Recharger », aucune mise en veille
de l'écran n'a été testée. Pas de relecture par l'agent `relecteur`, qui
n'est pas installé sur ce poste. Pour vérifier, surveiller les nouveaux
`.dmp` dans `CrashDumps`.

### 2026-10-17 : publication de la 0.4.9

- Passage de `Cargo.toml` et `Cargo.lock` en 0.4.9, plus une section dans
  `CHANGELOG.md`.
- Tag `v0.4.9` poussé, ce qui lance la GitHub Action qui publie
  `ilot-0.4.9-win64.zip`.
- Pour publier une version : changer la version dans `Cargo.toml`, ajouter
  une section `## x.y.z — date` dans `CHANGELOG.md`, commiter, puis
  `git tag vx.y.z && git push origin main vx.y.z`.

### 2026-10-17 : revue complète, installation, documentation

Fait :
- **Revue complète** par des agents (Rust, Qt/QML, build). Résultats dans
  `BACKLOG.md`.
- **Poste** : installation de Qt 6.9.3 msvc2022_64 (aqtinstall, `C:\Qt`), de
  Ninja et de LLVM/clangd. Voir `OUTILS.md`.
- **Plugins Claude Code** installés : `qt-development-skills` et `clangd-lsp`.
- **Correctifs essentiels** (commit « Correctifs essentiels et documentation
  de développement ») :
  1. `src/system.rs` : les copies marquées privées ne vont plus dans
     l'historique du presse-papiers. Formats concernés :
     `ExcludeClipboardContentFromMonitorProcessing`, `Clipboard Viewer Ignore`,
     et `CanIncludeInClipboardHistory` quand il vaut 0.
  2. `qt/src/backend.cpp` : `~Backend()` remet `s_instance` à nul et attend le
     pool de threads. Cela évite qu'un objet détruit soit utilisé à la
     fermeture ou au redémarrage.
  3. `qt/src/backend.cpp` `IlotImages` : quand seul `sourceSize.width` est
     donné, l'image est réduite comme pour un carré de ce côté. Avant, elle
     restait en pleine résolution. Le petit côté reste assez grand pour le
     mode cover, donc l'image n'est pas plus floue qu'avant.
  4. `qt/CMakeLists.txt` : `CMAKE_EXPORT_COMPILE_COMMANDS` est activé, pour
     clangd.

Vérifié :
- `qt\build.cmd` et `install.ps1` compilent sans erreur.
- `ilot.exe` tourne et répond.
- Au lancement : 4,7 % d'un cœur et 228 Mo (mémoire privée), mesurés sur 30 s
  pendant la première minute. Ce n'est pas une mesure de repos stricte : les
  animations ne se mettent en pause qu'après 1 min sans clavier ni souris.
- Les correctifs ont été relus par l'agent `relecteur`, et ses deux remarques
  (images en cover, valeur de `CanIncludeInClipboardHistory`) ont été
  appliquées.

Non vérifié :
- L'exclusion des mots de passe, à tester en copiant depuis KeePass ou
  Bitwarden.
- La netteté des pochettes 16:9 à l'écran.
- La consommation au repos réel. Pour la mesurer, utiliser la méthode de
  `docs/perf-ilot.md`.
