*** Settings ***
Documentation     Variables communes : configuration, localisateurs, données et messages attendus.

*** Variables ***
# --- Configuration (modifiable en ligne de commande avec --variable) ---
${NAVIGATEUR}     Chrome
${HEADLESS}       False
${DELAI}          0s
${TIMEOUT}        10s
${LARGEUR}        1280
${HAUTEUR}        900
${OPTIONS_CHROME}    ${EMPTY}
${CAPTURES}       ${CURDIR}${/}..${/}screenshots
${URL_PUBLIQUE}    https://webdriveruniversity.com/Contact-Us/contactus.html
# --- Localisateurs du formulaire local ---
${FORMULAIRE}     id:contact-form
${CHAMP_PRENOM}         id:first_name
${CHAMP_NOM}            id:last_name
${CHAMP_EMAIL}          id:email
${CHAMP_CONFIRMATION}    id:confirm_email
${CHAMP_SITE}       id:website
${CHAMP_SUJET}          id:subject
${CHAMP_MESSAGE}        id:message
${ENVOYER}        id:submit-btn
${REINITIALISER}    id:reset-btn
@{CHAMPS}         first_name    last_name    email    confirm_email    website    subject    message
# --- Données valides ---
${PRENOM_VALIDE}    Ranim
${NOM_VALIDE}     Nasr
${EMAIL_VALIDE}    ranim.nasr@example.com
${SITE_VALIDE}    https://www.example.com
${SUJET_VALIDE}    Demande d'information
${MESSAGE_VALIDE}    Bonjour, ceci est un message de test automatique.
# --- Messages attendus ---
${ERR_PRENOM_VIDE}    Le prénom est obligatoire.
${ERR_PRENOM_CARACTERES}    Le prénom contient des caractères non autorisés.
${ERR_PRENOM_LONG}    Le prénom ne doit pas dépasser 50 caractères.
${ERR_NOM_VIDE}    Le nom est obligatoire.
${ERR_NOM_CARACTERES}    Le nom contient des caractères non autorisés.
${ERR_EMAIL_VIDE}    L'adresse email est obligatoire.
${ERR_EMAIL_FORMAT}    L'adresse email n'est pas valide (exemple : nom@domaine.com).
${ERR_CONFIRMATION_VIDE}    La confirmation de l'email est obligatoire.
${ERR_CONFIRMATION_DIFF}    Les deux adresses email ne correspondent pas.
${ERR_URL_FORMAT}    L'URL n'est pas valide (exemple : https://www.exemple.com).
${ERR_SUJET_VIDE}    Le sujet est obligatoire.
${ERR_MESSAGE_VIDE}    Le message est obligatoire.
${ERR_MESSAGE_LONG}    Le message ne doit pas dépasser 1000 caractères.
# --- Entrées hostiles (utilisées uniquement sur le serveur local) ---
${INJECTION_SQL}    ' OR '1'='1
${INJECTION_SQL_DROP}    '); DROP TABLE messages; --
${SCRIPT_XSS}     <script>alert('XSS')</script>
${IMAGE_XSS}      <img src=x onerror=alert('XSS')>
${HTML_SPECIAL}    <b>gras</b> & "guillemets" 'apostrophes' &lt;
# --- Seuils indicatifs de performance, en millisecondes ---
${SEUIL_CHARGEMENT}    2000
${SEUIL_INTERACTION}    2000
