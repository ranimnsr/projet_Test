"""Bibliothèque Robot Framework : pilote le serveur local du formulaire."""
import sys
import threading
from pathlib import Path
from urllib.error import HTTPError
from urllib.parse import urlencode
from urllib.request import Request, urlopen

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "app"))
from serveur import creer_serveur  # noqa: E402


class FormulaireLocal:
    ROBOT_LIBRARY_SCOPE = "GLOBAL"

    def __init__(self):
        self._serveur = None

    def demarrer_formulaire_local(self):
        """Démarre le serveur sur un port libre et retourne son adresse."""
        if self._serveur is None:
            self._serveur = creer_serveur()
            threading.Thread(target=self._serveur.serve_forever, daemon=True).start()
        return f"http://127.0.0.1:{self._serveur.server_port}"

    def arreter_formulaire_local(self):
        """Arrête le serveur local ; sans effet s'il n'est pas démarré."""
        if self._serveur is not None:
            self._serveur.shutdown()
            self._serveur.server_close()
            self._serveur = None

    def nombre_de_messages_enregistres(self):
        """Retourne le nombre de lignes réellement présentes en base."""
        return len(self._serveur.base.lister())

    def envoyer_directement_au_serveur(self, **champs):
        """Envoie un POST sans navigateur (contourne le JavaScript). Retourne code HTTP et page."""
        url = f"http://127.0.0.1:{self._serveur.server_port}/contact"
        try:
            with urlopen(Request(url, urlencode(champs).encode()), timeout=10) as r:
                return r.status, r.read().decode("utf-8")
        except HTTPError as e:
            return e.code, e.read().decode("utf-8")
