*** Settings ***
Documentation     Tests de sécurité de base, exécutés uniquement sur le serveur local.
Resource          ../resources/keywords.robot
Suite Setup       Preparer La Suite
Suite Teardown    Terminer La Suite
Test Setup        Ouvrir Le Formulaire
Test Teardown     Terminer Le Test
Test Tags         securite

*** Test Cases ***
SEC01 Injection SQL Dans Le Message
    [Documentation]    La saisie est stockée comme du texte ; la table et les autres lignes restent intactes.
    ${avant}=    Nombre De Messages Enregistres
    Remplir Le Formulaire    sujet=${INJECTION_SQL}    message=${INJECTION_SQL_DROP}
    Soumettre Le Formulaire
    Le Message Doit Etre Enregistre
    Element Text Should Be    id:recap-subject    ${INJECTION_SQL}
    Element Text Should Be    id:recap-message    ${INJECTION_SQL_DROP}
    ${apres}=    Nombre De Messages Enregistres
    Should Be Equal As Integers    ${apres}    ${avant + 1}

SEC02 Injection SQL Dans Le Prenom
    [Documentation]    Le contrôle des caractères refuse la saisie avant tout envoi.
    ${avant}=    Nombre De Messages Enregistres
    Remplir Le Formulaire    prenom=${INJECTION_SQL}
    Soumettre Le Formulaire
    L'Erreur Du Champ Doit Etre    first_name    ${ERR_PRENOM_CARACTERES}
    Le Formulaire Ne Doit Pas Etre Envoye    ${avant}

SEC03 XSS Dans Le Sujet Et Le Message
    [Documentation]    Le script est affiché comme du texte et ne s'exécute pas, y compris dans la liste.
    Remplir Le Formulaire    sujet=${SCRIPT_XSS}    message=${IMAGE_XSS}
    Soumettre Le Formulaire
    Alert Should Not Be Present    timeout=1s
    Le Message Doit Etre Enregistre
    Element Text Should Be    id:recap-subject    ${SCRIPT_XSS}
    Element Text Should Be    id:recap-message    ${IMAGE_XSS}
    Page Should Not Contain Element    css:dd script
    Page Should Not Contain Element    css:dd img
    Capturer La Preuve    SEC03_xss_neutralise
    Go To    ${URL_LOCALE}/messages
    Alert Should Not Be Present    timeout=1s
    Table Should Contain    id:messages    ${SCRIPT_XSS}
    Page Should Not Contain Element    css:#messages script
    Page Should Not Contain Element    css:#messages img

SEC04 Caracteres HTML Speciaux
    [Documentation]    Les balises et entités HTML ne sont pas interprétées.
    Remplir Le Formulaire    message=${HTML_SPECIAL}
    Soumettre Le Formulaire
    Le Message Doit Etre Enregistre
    Element Text Should Be    id:recap-message    ${HTML_SPECIAL}
    Page Should Not Contain Element    css:dd b

SEC05 Donnees Tres Longues
    [Documentation]    1000 caractères sont acceptés ; 1001 et 5000 sont refusés, comme un prénom de 51.
    ${avant}=    Nombre De Messages Enregistres
    ${long}=    Evaluate    'A' * 5000
    ${limite_depassee}=    Evaluate    'A' * 1001
    ${limite}=    Evaluate    'A' * 1000
    ${prenom_long}=    Evaluate    'A' * 51
    Remplir Le Formulaire    prenom=${prenom_long}    message=${EMPTY}
    Coller Un Texte    ${CHAMP_MESSAGE}    ${long}
    Soumettre Le Formulaire
    L'Erreur Du Champ Doit Etre    first_name    ${ERR_PRENOM_LONG}
    L'Erreur Du Champ Doit Etre    message    ${ERR_MESSAGE_LONG}
    Input Text    ${CHAMP_PRENOM}    ${PRENOM_VALIDE}
    Coller Un Texte    ${CHAMP_MESSAGE}    ${limite_depassee}
    Soumettre Le Formulaire
    L'Erreur Du Champ Doit Etre    message    ${ERR_MESSAGE_LONG}
    Le Formulaire Ne Doit Pas Etre Envoye    ${avant}
    Coller Un Texte    ${CHAMP_MESSAGE}    ${limite}
    Soumettre Le Formulaire
    Le Message Doit Etre Enregistre

SEC06 Validation Cote Serveur Sans Navigateur
    [Documentation]    Un envoi direct qui contourne le JavaScript est refusé par le serveur (HTTP 422).
    ${avant}=    Nombre De Messages Enregistres
    ${code}    ${page}=    Envoyer Directement Au Serveur    first_name=${SCRIPT_XSS}    last_name=    email=ranim@    confirm_email=x    subject=Test    message=Test
    Should Be Equal As Integers    ${code}    422
    Should Contain    ${page}    data-champ="first_name"
    Should Contain    ${page}    data-champ="last_name"
    Should Contain    ${page}    data-champ="email"
    Should Contain    ${page}    data-champ="confirm_email"
    Should Not Contain    ${page}    ${SCRIPT_XSS}
    ${apres}=    Nombre De Messages Enregistres
    Should Be Equal As Integers    ${apres}    ${avant}
