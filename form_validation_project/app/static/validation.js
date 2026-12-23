// Validation côté navigateur : retour immédiat à l'utilisateur.
// Les mêmes règles sont revérifiées par le serveur (voir app/serveur.py).
(function () {
  "use strict";
  const form = document.getElementById("contact-form");
  const NOM = /^[\p{L}]+(?:[ '’-][\p{L}]+)*$/u;
  const EMAIL = /^[A-Za-z0-9._%+-]+@(?:[A-Za-z0-9-]+\.)+[A-Za-z]{2,}$/;
  const URL_WEB = /^https?:\/\/(?:[A-Za-z0-9-]+\.)+[A-Za-z]{2,}(?::\d+)?(?:[\/?#]\S*)?$/;
  const CHAMPS = ["first_name", "last_name", "email", "confirm_email", "website", "subject", "message"];

  function verifier(v) {
    const e = {};
    if (!v.first_name) e.first_name = "Le prénom est obligatoire.";
    else if (v.first_name.length > 50) e.first_name = "Le prénom ne doit pas dépasser 50 caractères.";
    else if (!NOM.test(v.first_name)) e.first_name = "Le prénom contient des caractères non autorisés.";

    if (!v.last_name) e.last_name = "Le nom est obligatoire.";
    else if (v.last_name.length > 50) e.last_name = "Le nom ne doit pas dépasser 50 caractères.";
    else if (!NOM.test(v.last_name)) e.last_name = "Le nom contient des caractères non autorisés.";

    if (!v.email) e.email = "L'adresse email est obligatoire.";
    else if (!EMAIL.test(v.email)) e.email = "L'adresse email n'est pas valide (exemple : nom@domaine.com).";

    if (!v.confirm_email) e.confirm_email = "La confirmation de l'email est obligatoire.";
    else if (v.confirm_email !== v.email) e.confirm_email = "Les deux adresses email ne correspondent pas.";

    if (v.website && !URL_WEB.test(v.website)) e.website = "L'URL n'est pas valide (exemple : https://www.exemple.com).";

    if (!v.subject) e.subject = "Le sujet est obligatoire.";
    else if (v.subject.length > 100) e.subject = "Le sujet ne doit pas dépasser 100 caractères.";

    if (!v.message) e.message = "Le message est obligatoire.";
    else if (v.message.length > 1000) e.message = "Le message ne doit pas dépasser 1000 caractères.";
    return e;
  }

  function afficher(erreurs) {
    for (const nom of CHAMPS) {
      document.getElementById("error-" + nom).textContent = erreurs[nom] || "";
      form.elements[nom].classList.toggle("invalide", Boolean(erreurs[nom]));
    }
  }

  form.addEventListener("submit", function (evt) {
    const valeurs = {};
    for (const nom of CHAMPS) valeurs[nom] = form.elements[nom].value.trim();
    const erreurs = verifier(valeurs);
    afficher(erreurs);
    if (Object.keys(erreurs).length) evt.preventDefault();
  });
  form.addEventListener("reset", function () { afficher({}); });
})();
