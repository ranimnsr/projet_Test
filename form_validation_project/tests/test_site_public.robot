*** Settings ***
Documentation     Tests fonctionnels sur le site d'entraînement WebDriverUniversity (connexion Internet requise).
...               Aucune entrée hostile n'est envoyée à ce site tiers.
Suite Setup       Ouvrir Le Navigateur
Suite Teardown    Close All Browsers
Test Setup        Ouvrir Le Formulaire Public
Test Teardown     Terminer Le Test
Test Tags         site_public
Resource          ../resources/keywords.robot

*** Variables ***
${ERR_PUBLIC_VIDE}    Error: all fields are required
${ERR_PUBLIC_EMAIL}    Error: Invalid email address
${SUCCES_PUBLIC}    Thank You for your Message!

*** Test Cases ***
PUB01 Presence Des Champs
    [Documentation]    Prénom, nom, email, commentaires, RESET et SUBMIT sont visibles.
    Title Should Be    WebDriver | Contact Us
    FOR    ${nom}    IN    first_name    last_name    email    message
        Element Should Be Visible    name:${nom}
    END
    Element Should Be Visible    css:input[type="reset"]
    Element Should Be Visible    css:input[type="submit"]
    Capturer La Preuve    PUB01_site_public

PUB02 Formulaire Vide
    [Documentation]    Les deux erreurs sont affichées.
    Envoyer Le Formulaire Public    ${EMPTY}    ${EMPTY}    ${EMPTY}    ${EMPTY}
    Page Should Contain    ${ERR_PUBLIC_VIDE}
    Page Should Contain    ${ERR_PUBLIC_EMAIL}

PUB03 Message Vide
    [Documentation]    Seule l'erreur de champ obligatoire est affichée.
    Envoyer Le Formulaire Public    Ranim    Nasr    ${EMAIL_VALIDE}    ${EMPTY}
    Page Should Contain    ${ERR_PUBLIC_VIDE}
    Page Should Not Contain    ${ERR_PUBLIC_EMAIL}

PUB04 Email Sans Arobase
    [Documentation]    Seule l'erreur d'email est affichée.
    Envoyer Le Formulaire Public    Ranim    Nasr    ranim.example.com    Bonjour
    Page Should Contain    ${ERR_PUBLIC_EMAIL}
    Page Should Not Contain    ${ERR_PUBLIC_VIDE}
    Capturer La Preuve    PUB04_email_invalide

PUB05 Espaces Uniquement
    [Documentation]    Des espaces ne comptent pas comme une saisie.
    Envoyer Le Formulaire Public    ${SPACE * 3}    ${SPACE * 3}    ${EMAIL_VALIDE}    ${SPACE * 3}
    Page Should Contain    ${ERR_PUBLIC_VIDE}

PUB06 Soumission Reussie
    [Documentation]    Le message de remerciement est affiché.
    Envoyer Le Formulaire Public    Ranim    Nasr    ${EMAIL_VALIDE}    Bonjour
    Element Text Should Be    css:#contact_reply h1    ${SUCCES_PUBLIC}

PUB07 Reinitialisation
    [Documentation]    Le bouton RESET vide les quatre champs.
    Remplir Le Formulaire Public    Ranim    Nasr    ${EMAIL_VALIDE}    Bonjour
    Click Element    css:input[type="reset"]
    FOR    ${nom}    IN    first_name    last_name    email    message
        ${valeur}=    Get Value    name:${nom}
        Should Be Empty    ${valeur}
    END

PUB08 Domaine Avec Deux Points Consecutifs
    [Documentation]    Un domaine comme example..com est invalide (étiquette vide) et devrait être refusé.
    Envoyer Le Formulaire Public    Ranim    Nasr    ranim@example..com    Bonjour
    Page Should Contain    ${ERR_PUBLIC_EMAIL}

*** Keywords ***
Ouvrir Le Formulaire Public
    Go To    ${URL_PUBLIQUE}
    Wait Until Element Is Visible    css:input[type="submit"]    20s

Remplir Le Formulaire Public
    [Arguments]    ${prenom}    ${nom}    ${email}    ${message}
    Input Text    name:first_name    ${prenom}
    Input Text    name:last_name    ${nom}
    Input Text    name:email    ${email}
    Input Text    name:message    ${message}

Envoyer Le Formulaire Public
    [Arguments]    ${prenom}    ${nom}    ${email}    ${message}
    Remplir Le Formulaire Public    ${prenom}    ${nom}    ${email}    ${message}
    Click Element    css:input[type="submit"]
    Wait Until Page Does Not Contain Element    id:contact_form
