*** Settings ***
Documentation     Réinitialisation du formulaire.
Resource          ../resources/keywords.robot
Suite Setup       Preparer La Suite
Suite Teardown    Terminer La Suite
Test Setup        Ouvrir Le Formulaire
Test Teardown     Terminer Le Test
Test Tags         fonctionnel    reinitialisation

*** Test Cases ***
TC15 Reinitialisation Du Formulaire
    [Documentation]    Le bouton Réinitialiser vide tous les champs sans rien envoyer.
    ${avant}=    Nombre De Messages Enregistres
    Remplir Le Formulaire
    Click Button    ${REINITIALISER}
    Tous Les Champs Doivent Etre Vides
    Le Formulaire Ne Doit Pas Etre Envoye    ${avant}
    Capturer La Preuve    TC15_formulaire_reinitialise

TC21 Reinitialisation Des Messages D'Erreur
    [Documentation]    Le bouton Réinitialiser efface aussi les messages d'erreur.
    Soumettre Le Formulaire
    L'Erreur Du Champ Doit Etre    first_name    ${ERR_PRENOM_VIDE}
    Click Button    ${REINITIALISER}
    Aucun Champ Ne Doit Avoir D'Erreur
