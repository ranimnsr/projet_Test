*** Settings ***
Documentation     Validation du format de l'adresse email.
Resource          ../resources/keywords.robot
Suite Setup       Preparer La Suite
Suite Teardown    Terminer La Suite
Test Setup        Ouvrir Le Formulaire
Test Teardown     Terminer Le Test
Test Tags         fonctionnel    email

*** Test Cases ***
TC06 Adresse Email Valide
    [Documentation]    Plusieurs formats corrects sont acceptés.
    [Template]    L'Email Doit Etre Accepte
    ranim.nasr@example.com
    prenom+etiquette@sous.domaine.org
    a_1-b%c@mon-site.tn

TC07 Adresse Email Invalide
    [Documentation]    Plusieurs formats incorrects sont refusés.
    [Template]    L'Email Doit Etre Refuse
    ranim nasr@example.com
    ranim@@example.com
    ranim@example..com
    @example.com

TC08 Email Sans Arobase
    [Documentation]    L'absence de @ est signalée.
    L'Email Doit Etre Refuse    ranim.nasrexample.com
    Capturer La Preuve    TC08_email_sans_arobase

TC09 Email Sans Domaine Valide
    [Documentation]    Domaine absent, sans extension ou incomplet.
    [Template]    L'Email Doit Etre Refuse
    ranim@
    ranim@example
    ranim@example.
    ranim@.com

*** Keywords ***
L'Email Doit Etre Accepte
    [Arguments]    ${adresse}
    Ouvrir Le Formulaire
    Remplir Le Formulaire    email=${adresse}
    Soumettre Le Formulaire
    Le Message Doit Etre Enregistre
    Element Text Should Be    id:recap-email    ${adresse}

L'Email Doit Etre Refuse
    [Arguments]    ${adresse}
    ${avant}=    Nombre De Messages Enregistres
    Ouvrir Le Formulaire
    Remplir Le Formulaire    email=${adresse}
    Soumettre Le Formulaire
    L'Erreur Du Champ Doit Etre    email    ${ERR_EMAIL_FORMAT}
    Le Formulaire Ne Doit Pas Etre Envoye    ${avant}
