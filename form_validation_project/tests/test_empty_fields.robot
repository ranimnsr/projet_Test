*** Settings ***
Documentation     Complétude : champs obligatoires vides ou partiellement remplis.
Resource          ../resources/keywords.robot
Suite Setup       Preparer La Suite
Suite Teardown    Terminer La Suite
Test Setup        Ouvrir Le Formulaire
Test Teardown     Terminer Le Test
Test Tags         fonctionnel    champs_obligatoires

*** Test Cases ***
TC03 Soumission Du Formulaire Vide
    [Documentation]    Chaque champ obligatoire affiche son message ; le site web est facultatif.
    ${avant}=    Nombre De Messages Enregistres
    Soumettre Le Formulaire
    L'Erreur Du Champ Doit Etre    first_name    ${ERR_PRENOM_VIDE}
    L'Erreur Du Champ Doit Etre    last_name    ${ERR_NOM_VIDE}
    L'Erreur Du Champ Doit Etre    email    ${ERR_EMAIL_VIDE}
    L'Erreur Du Champ Doit Etre    confirm_email    ${ERR_CONFIRMATION_VIDE}
    L'Erreur Du Champ Doit Etre    subject    ${ERR_SUJET_VIDE}
    L'Erreur Du Champ Doit Etre    message    ${ERR_MESSAGE_VIDE}
    Le Champ Ne Doit Pas Avoir D'Erreur    website
    Le Formulaire Ne Doit Pas Etre Envoye    ${avant}
    Capturer La Preuve    TC03_champs_vides

TC04 Nom Uniquement
    [Documentation]    Seul le nom est rempli : les autres champs obligatoires sont signalés.
    ${avant}=    Nombre De Messages Enregistres
    Input Text    ${CHAMP_NOM}    ${NOM_VALIDE}
    Soumettre Le Formulaire
    L'Erreur Du Champ Doit Etre    first_name    ${ERR_PRENOM_VIDE}
    L'Erreur Du Champ Doit Etre    email    ${ERR_EMAIL_VIDE}
    L'Erreur Du Champ Doit Etre    message    ${ERR_MESSAGE_VIDE}
    Le Champ Ne Doit Pas Avoir D'Erreur    last_name
    Le Formulaire Ne Doit Pas Etre Envoye    ${avant}

TC05 Email Uniquement
    [Documentation]    Seul l'email est rempli : les autres champs obligatoires sont signalés.
    ${avant}=    Nombre De Messages Enregistres
    Input Text    ${CHAMP_EMAIL}    ${EMAIL_VALIDE}
    Soumettre Le Formulaire
    L'Erreur Du Champ Doit Etre    first_name    ${ERR_PRENOM_VIDE}
    L'Erreur Du Champ Doit Etre    last_name    ${ERR_NOM_VIDE}
    L'Erreur Du Champ Doit Etre    message    ${ERR_MESSAGE_VIDE}
    Le Champ Ne Doit Pas Avoir D'Erreur    email
    Le Formulaire Ne Doit Pas Etre Envoye    ${avant}

TC10 Message Vide
    [Documentation]    Tous les champs sont valides sauf le message : une seule erreur est affichée.
    ${avant}=    Nombre De Messages Enregistres
    Remplir Le Formulaire    message=${EMPTY}
    Soumettre Le Formulaire
    L'Erreur Du Champ Doit Etre    message    ${ERR_MESSAGE_VIDE}
    Le Champ Ne Doit Pas Avoir D'Erreur    subject
    Le Formulaire Ne Doit Pas Etre Envoye    ${avant}

TC14 Champs Avec Espaces Uniquement
    [Documentation]    Des espaces ne comptent pas comme une saisie.
    ${avant}=    Nombre De Messages Enregistres
    ${espaces}=    Set Variable    ${SPACE * 5}
    Remplir Le Formulaire    prenom=${espaces}    nom=${espaces}    sujet=${espaces}    message=${espaces}
    Soumettre Le Formulaire
    L'Erreur Du Champ Doit Etre    first_name    ${ERR_PRENOM_VIDE}
    L'Erreur Du Champ Doit Etre    last_name    ${ERR_NOM_VIDE}
    L'Erreur Du Champ Doit Etre    subject    ${ERR_SUJET_VIDE}
    L'Erreur Du Champ Doit Etre    message    ${ERR_MESSAGE_VIDE}
    Le Formulaire Ne Doit Pas Etre Envoye    ${avant}
