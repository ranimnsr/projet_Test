"""Exécute toutes les suites, jusqu'à 4 en parallèle, puis fusionne les résultats.

    python executer_tests.py             navigateur visible
    python executer_tests.py --headless  sans fenêtre

Les mesures de performance sont lancées seules, à la fin, pour ne pas être perturbées.
Résultat : results/output.xml, results/log.html, results/report.html
"""
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

RACINE = Path(__file__).resolve().parent
RESULTATS = RACINE / "results"
PARTIELS = RESULTATS / "partiels"


def lancer(suite):
    sortie = PARTIELS / f"{suite.stem}.xml"
    sortie.unlink(missing_ok=True)
    options = ["--variable", "HEADLESS:True"] if "--headless" in sys.argv else []
    r = subprocess.run([sys.executable, "-m", "robot", "--output", str(sortie), "--log", "NONE",
                        "--report", "NONE", "--console", "none", *options, str(suite)], cwd=RACINE)
    print(f"  {suite.stem:<24} {'OK' if r.returncode == 0 else f'{r.returncode} échec(s) ou erreur'}", flush=True)
    return sortie


def main():
    PARTIELS.mkdir(parents=True, exist_ok=True)
    suites = sorted((RACINE / "tests").glob("*.robot"))
    perf = [s for s in suites if "performance" in s.stem]
    with ThreadPoolExecutor(4) as pool:
        sorties = list(pool.map(lancer, [s for s in suites if s not in perf]))
    sorties += [lancer(s) for s in perf]
    manquants = [s.stem for s in sorties if not s.exists()]
    if manquants:
        sys.exit(f"Suites sans résultat : {', '.join(manquants)}")
    return subprocess.run([sys.executable, "-m", "robot.rebot", "--name", "Validation Du Formulaire",
                           "--outputdir", str(RESULTATS), "--output", "output.xml",
                           *map(str, sorties)], cwd=RACINE).returncode


if __name__ == "__main__":
    sys.exit(main())
