# Test et validation d'un formulaire web avec Robot Framework

Projet universitaire de Ranim Nasr, module Test et Validation, 2026-2027.

Le projet teste automatiquement un formulaire de contact avec 38 cas de test : fonctionnement, formats, cohérence, sécurité de base, mesures de temps et réinitialisation.

## Deux cibles de test

| Cible | Usage | Internet |
|---|---|---|
| Formulaire local (`app/`) | Tests fonctionnels, sécurité, mesures de temps (30 tests) | Non |
| [WebDriverUniversity](https://webdriveruniversity.com/Contact-Us/contactus.html) | Tests fonctionnels complémentaires (8 tests) | Oui |

Le site public n'a ni champ Sujet, ni champ URL, ni message d'erreur par champ. Le formulaire local couvre ces besoins et permet de tester la sécurité sans viser un site tiers.

## Installation (Windows 11)

Prérequis : Python 3.12 et Google Chrome. Selenium télécharge lui-même le ChromeDriver adapté.

```powershell
cd form_validation_project
python -m pip install -r requirements.txt
```

## Exécution

Toutes les suites, en parallèle, avec un rapport fusionné dans `results/` :

```powershell
python executer_tests.py              # Chrome visible
python executer_tests.py --headless   # sans fenêtre
```

Avec la commande `robot` classique :

```powershell
robot -d results tests                                  # tout, l'un après l'autre
robot -d results tests/test_security.robot              # une seule suite
robot -d results -t "TC12*" tests                       # un seul test
robot -d results --exclude site_public tests            # sans Internet
robot -d results -v DELAI:0.3s tests                    # ralenti pour une démonstration
```

Ouvrir les résultats :

```powershell
start results\report.html
start results\log.html
```

**Un échec est attendu.** `PUB08` échoue parce que le site public accepte l'adresse invalide `ranim@example..com`. C'est une anomalie du site, pas du projet.

## Utilisation avec RIDE

1. Lancer RIDE : `ride`, ou `python -m robotide tests` pour ouvrir directement les suites.
2. Menu **File > Open Directory**, puis choisir le dossier `tests`.
3. Cliquer sur une suite dans **Test Suites** pour voir ses tests ; l'onglet **Text Edit** montre le code.
4. Ouvrir l'onglet **Run** et garder le profil `robot`.
5. Cocher les tests voulus, puis cliquer sur **Start** (ou `F8`). Sans test coché, RIDE demande une confirmation et lance tout.
6. À la fin, les boutons **Report** et **Log** ouvrent les rapports. RIDE les écrit dans un dossier temporaire ; pour les garder, ajouter `-d chemin\vers\results` dans **Arguments**.

## Voir le formulaire local

```powershell
python app/serveur.py
```

Puis ouvrir <http://127.0.0.1:8000/>. Les messages reçus sont visibles sur `/messages`. Les tests n'ont pas besoin de cette commande : ils démarrent leur propre serveur.

## Organisation

```
app/                  formulaire local : serveur Python, page HTML, validation JavaScript
libraries/            bibliothèque Robot Framework qui démarre le serveur local
resources/            keywords.robot et variables.robot
tests/                9 suites de tests
results/              output.xml, log.html, report.html
screenshots/          preuves, et captures ECHEC_* en cas d'échec
rapport/              rapport Word
video/                vidéo de démonstration
executer_tests.py     lancement parallèle et fusion des résultats
```
