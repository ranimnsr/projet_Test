*** Settings ***
Documentation     Données invalides, format d'URL et cohérence entre champs.
Resource          ../resources/keywords.robot
Suite Setup       Preparer La Suite
Suite Teardown    Terminer La Suite
Test Setup        Ouvrir Le Formulaire
Test Teardown     Terminer Le Test
Test Tags         fonctionnel    donnees_invalides

*** Test Cases ***
TC16 Nom Et Prenom Avec Chiffres
    [Documentation]    Les chiffres et symboles sont refusés dans le nom et le prénom.
    ${avant}=    Nombre De Messages Enregistres
    Remplir Le Formulaire    prenom=Ranim123    nom=#Nasr!
    Soumettre Le Formulaire
    L'Erreur Du Champ Doit Etre    first_name    ${ERR_PRENOM_CARACTERES}
    L'Erreur Du Champ Doit Etre    last_name    ${ERR_NOM_CARACTERES}
    Le Formulaire Ne Doit Pas Etre Envoye    ${avant}

TC17 URL Valide Ou Absente
    [Documentation]    Une URL correcte est acceptée ; le champ peut rester vide.
    [Template]    L'URL Doit Etre Acceptee
    https://www.example.com/page?id=1#titre
    http://exemple.tn:8080
    ${EMPTY}

TC18 URL Invalide
    [Documentation]    Protocole absent ou interdit, domaine incomplet.
    [Template]    L'URL Doit Etre Refusee
    www.example.com
    ftp://example.com
    https://example
    javascript:alert(1)

TC19 Emails Differents
    [Documentation]    Cohérence : la confirmation doit être identique à l'email.
    ${avant}=    Nombre De Messages Enregistres
    Remplir Le Formulaire    confirmation=autre.adresse@example.com
    Soumettre Le Formulaire
    Le Champ Ne Doit Pas Avoir D'Erreur    email
    L'Erreur Du Champ Doit Etre    confirm_email    ${ERR_CONFIRMATION_DIFF}
    Le Formulaire Ne Doit Pas Etre Envoye    ${avant}
    Capturer La Preuve    TC19_emails_differents

TC20 Correction Apres Erreur
    [Documentation]    Après correction du champ en erreur, le formulaire est accepté.
    Remplir Le Formulaire    email=ranim@    confirmation=${EMAIL_VALIDE}
    Soumettre Le Formulaire
    L'Erreur Du Champ Doit Etre    email    ${ERR_EMAIL_FORMAT}
    Input Text    ${CHAMP_EMAIL}    ${EMAIL_VALIDE}
    Soumettre Le Formulaire
    Le Message Doit Etre Enregistre

*** Keywords ***
L'URL Doit Etre Acceptee
    [Arguments]    ${url}
    Ouvrir Le Formulaire
    Remplir Le Formulaire    site=${url}
    Soumettre Le Formulaire
    Le Message Doit Etre Enregistre

L'URL Doit Etre Refusee
    [Arguments]    ${url}
    ${avant}=    Nombre De Messages Enregistres
    Ouvrir Le Formulaire
    Remplir Le Formulaire    site=${url}
    Soumettre Le Formulaire
    L'Erreur Du Champ Doit Etre    website    ${ERR_URL_FORMAT}
    Le Formulaire Ne Doit Pas Etre Envoye    ${avant}
