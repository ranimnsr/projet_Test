"""Serveur local du formulaire de contact (bibliothèque standard uniquement).

Lancement manuel :  python app/serveur.py   puis  http://127.0.0.1:8000/
Le serveur n'écoute que sur 127.0.0.1 : il n'est pas visible depuis le réseau.
"""
import html
import re
import sqlite3
import sys
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs

STATIC = Path(__file__).parent / "static"
FICHIERS = {
    "/": ("index.html", "text/html"),
    "/static/style.css": ("style.css", "text/css"),
    "/static/validation.js": ("validation.js", "text/javascript"),
}
CHAMPS = ("first_name", "last_name", "email", "confirm_email", "website", "subject", "message")
STOCKES = tuple(c for c in CHAMPS if c != "confirm_email")
TAILLE_MAX = 200_000

NOM = re.compile(r"[^\W\d_]+(?:[ '’-][^\W\d_]+)*")
EMAIL = re.compile(r"[A-Za-z0-9._%+-]+@(?:[A-Za-z0-9-]+\.)+[A-Za-z]{2,}")
URL_WEB = re.compile(r"https?://(?:[A-Za-z0-9-]+\.)+[A-Za-z]{2,}(?::[0-9]+)?(?:[/?#]\S*)?")


def valider(v):
    """Retourne un dictionnaire {champ: message d'erreur}, vide si tout est valide."""
    e = {}
    for champ, article, limite in (("first_name", "Le prénom", 50), ("last_name", "Le nom", 50),
                                   ("subject", "Le sujet", 100), ("message", "Le message", 1000)):
        if not v[champ]:
            e[champ] = f"{article} est obligatoire."
        elif len(v[champ]) > limite:
            e[champ] = f"{article} ne doit pas dépasser {limite} caractères."
        elif champ.endswith("_name") and not NOM.fullmatch(v[champ]):
            e[champ] = f"{article} contient des caractères non autorisés."
    if not v["email"]:
        e["email"] = "L'adresse email est obligatoire."
    elif not EMAIL.fullmatch(v["email"]):
        e["email"] = "L'adresse email n'est pas valide (exemple : nom@domaine.com)."
    if not v["confirm_email"]:
        e["confirm_email"] = "La confirmation de l'email est obligatoire."
    elif v["confirm_email"] != v["email"]:
        e["confirm_email"] = "Les deux adresses email ne correspondent pas."
    if v["website"] and not URL_WEB.fullmatch(v["website"]):
        e["website"] = "L'URL n'est pas valide (exemple : https://www.exemple.com)."
    return e


def page(titre, corps):
    return (f'<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8"><title>{titre}</title>'
            f'<link rel="stylesheet" href="/static/style.css"></head><body><main>{corps}'
            '<p><a class="bouton" id="retour" href="/">Retour au formulaire</a></p></main></body></html>')


class Base:
    """Messages stockés dans une base SQLite en mémoire, effacée à l'arrêt."""

    def __init__(self):
        self.verrou = threading.Lock()
        self.cx = sqlite3.connect(":memory:", check_same_thread=False)
        self.cx.execute("CREATE TABLE messages (id INTEGER PRIMARY KEY, first_name TEXT, last_name TEXT,"
                        " email TEXT, website TEXT, subject TEXT, message TEXT)")

    def ajouter(self, v):
        # Requête paramétrée : les saisies ne sont jamais concaténées au SQL.
        with self.verrou, self.cx:
            return self.cx.execute(
                "INSERT INTO messages (first_name, last_name, email, website, subject, message)"
                " VALUES (?, ?, ?, ?, ?, ?)", [v[c] for c in STOCKES]).lastrowid

    def lister(self):
        with self.verrou:
            return self.cx.execute("SELECT * FROM messages ORDER BY id").fetchall()


class Gestionnaire(BaseHTTPRequestHandler):
    def repondre(self, code, contenu, mime="text/html"):
        corps = contenu if isinstance(contenu, bytes) else contenu.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", f"{mime}; charset=utf-8")
        self.send_header("Content-Length", str(len(corps)))
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        self.wfile.write(corps)

    def do_GET(self):
        if self.path in FICHIERS:
            nom, mime = FICHIERS[self.path]
            self.repondre(200, (STATIC / nom).read_bytes(), mime)
        elif self.path == "/messages":
            lignes = "".join("<tr>" + "".join(f"<td>{html.escape(str(c))}</td>" for c in ligne) + "</tr>"
                             for ligne in self.server.base.lister())
            entetes = "".join(f"<th>{c}</th>" for c in ("id",) + STOCKES)
            self.repondre(200, page("Messages enregistrés", "<h1>Messages enregistrés</h1>"
                                    f'<table id="messages"><thead><tr>{entetes}</tr></thead>'
                                    f"<tbody>{lignes}</tbody></table>"))
        else:
            self.repondre(404, page("Introuvable", "<h1>Page introuvable</h1>"))

    def do_POST(self):
        taille = int(self.headers.get("Content-Length") or 0)
        if self.path != "/contact" or taille > TAILLE_MAX:
            self.close_connection = True
            self.repondre(413 if taille > TAILLE_MAX else 404, page("Erreur", "<h1>Requête refusée</h1>"))
            return
        recu = parse_qs(self.rfile.read(taille).decode("utf-8", "replace"), keep_blank_values=True)
        # Les navigateurs envoient CRLF : on compte un saut de ligne comme un caractère.
        v = {c: recu.get(c, [""])[0].replace("\r\n", "\n").strip() for c in CHAMPS}
        erreurs = valider(v)
        if erreurs:
            liste = "".join(f'<li data-champ="{c}">{html.escape(m)}</li>' for c, m in erreurs.items())
            self.repondre(422, page("Données refusées", "<h1>Données refusées</h1>"
                                    f'<div id="erreur-serveur"><ul>{liste}</ul></div>'))
            return
        numero = self.server.base.ajouter(v)
        recap = "".join(f'<dt>{c}</dt><dd id="recap-{c}">{html.escape(v[c])}</dd>' for c in STOCKES)
        self.repondre(200, page("Message envoyé", "<h1>Message envoyé</h1>"
                                f'<p id="confirmation">Merci {html.escape(v["first_name"])}, votre message '
                                f'n° {numero} a bien été enregistré.</p><dl>{recap}</dl>'))

    def log_message(self, *args):
        pass


class Serveur(ThreadingHTTPServer):
    daemon_threads = True

    def handle_error(self, request, client_address):
        # Fermer Chrome coupe ses connexions en attente : ce n'est pas une erreur du serveur.
        if not isinstance(sys.exc_info()[1], ConnectionError):
            super().handle_error(request, client_address)


def creer_serveur(port=0):
    """Crée le serveur ; port=0 laisse le système choisir un port libre."""
    serveur = Serveur(("127.0.0.1", port), Gestionnaire)
    serveur.base = Base()
    return serveur


if __name__ == "__main__":
    s = creer_serveur(int(sys.argv[1]) if len(sys.argv) > 1 else 8000)
    print(f"Formulaire disponible sur http://127.0.0.1:{s.server_port}/  (Ctrl+C pour arrêter)")
    try:
        s.serve_forever()
    except KeyboardInterrupt:
        pass
