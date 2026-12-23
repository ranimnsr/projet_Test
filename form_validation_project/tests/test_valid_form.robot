*** Settings ***
Documentation     Saisie valide et soumission réussie.
Resource          ../resources/keywords.robot
Suite Setup       Preparer La Suite
Suite Teardown    Terminer La Suite
Test Setup        Ouvrir Le Formulaire
Test Teardown     Terminer Le Test
Test Tags         fonctionnel

*** Test Cases ***
TC11 Donnees Valides Dans Tous Les Champs
    [Documentation]    Les valeurs saisies sont conservées et aucune erreur n'est affichée.
    Remplir Le Formulaire
    Textfield Value Should Be    ${CHAMP_PRENOM}    ${PRENOM_VALIDE}
    Textfield Value Should Be    ${CHAMP_NOM}    ${NOM_VALIDE}
    Textfield Value Should Be    ${CHAMP_EMAIL}    ${EMAIL_VALIDE}
    Textfield Value Should Be    ${CHAMP_CONFIRMATION}    ${EMAIL_VALIDE}
    Textfield Value Should Be    ${CHAMP_SITE}    ${SITE_VALIDE}
    Textfield Value Should Be    ${CHAMP_SUJET}    ${SUJET_VALIDE}
    Textarea Value Should Be    ${CHAMP_MESSAGE}    ${MESSAGE_VALIDE}
    Aucun Champ Ne Doit Avoir D'Erreur
    Capturer La Preuve    TC11_donnees_valides

TC12 Soumission Reussie
    [Documentation]    Confirmation affichée, données exactes et une ligne ajoutée en base.
    ${avant}=    Nombre De Messages Enregistres
    Remplir Le Formulaire
    Soumettre Le Formulaire
    Le Message Doit Etre Enregistre
    Element Text Should Be    id:recap-first_name    ${PRENOM_VALIDE}
    Element Text Should Be    id:recap-last_name    ${NOM_VALIDE}
    Element Text Should Be    id:recap-email    ${EMAIL_VALIDE}
    Element Text Should Be    id:recap-website    ${SITE_VALIDE}
    Element Text Should Be    id:recap-subject    ${SUJET_VALIDE}
    Element Text Should Be    id:recap-message    ${MESSAGE_VALIDE}
    ${apres}=    Nombre De Messages Enregistres
    Should Be Equal As Integers    ${apres}    ${avant + 1}
    Capturer La Preuve    TC12_soumission_reussie

TC13 Caracteres Speciaux
    [Documentation]    Accents, apostrophe, tiret, symboles et arabe sont restitués à l'identique.
    ${texte}=    Set Variable    Été à 100 % : ça coûte 25 € & plus (réf. #42) ; مرحبا !
    Remplir Le Formulaire    prenom=Zoé-Ève    nom=O'Nasr    message=${texte}
    Soumettre Le Formulaire
    Le Message Doit Etre Enregistre    prenom=Zoé-Ève
    Element Text Should Be    id:recap-last_name    O'Nasr
    Element Text Should Be    id:recap-message    ${texte}
