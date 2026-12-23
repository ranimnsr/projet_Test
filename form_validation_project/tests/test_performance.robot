*** Settings ***
Documentation     Mesures indicatives vues du navigateur ; ce n'est pas un benchmark du serveur.
Resource          ../resources/keywords.robot
Suite Setup       Preparer La Suite
Suite Teardown    Terminer La Suite
Test Setup        Ouvrir Le Formulaire
Test Teardown     Terminer Le Test
Test Tags         performance

*** Test Cases ***
PERF01 Temps De Chargement De La Page
    [Documentation]    Durée fournie par l'API Navigation Timing du navigateur (médiane de 5 chargements).
    @{mesures}=    Create List
    FOR    ${i}    IN RANGE    5
        Ouvrir Le Formulaire
        Wait For Condition    return performance.getEntriesByType('navigation')[0].loadEventEnd > 0
        ${duree}=    Execute Javascript    return performance.getEntriesByType('navigation')[0].duration
        Append To List    ${mesures}    ${duree}
    END
    Verifier La Mediane    Chargement de la page    ${mesures}    ${SEUIL_CHARGEMENT}

PERF02 Temps D'Affichage Des Erreurs
    [Documentation]    Durée du traitement JavaScript entre le clic et l'affichage des erreurs (médiane de 5).
    @{mesures}=    Create List
    FOR    ${i}    IN RANGE    5
        Ouvrir Le Formulaire
        ${duree}=    Execute Javascript    const t = performance.now(); document.getElementById('submit-btn').click(); document.getElementById('error-email').getBoundingClientRect(); return performance.now() - t;
        L'Erreur Du Champ Doit Etre    email    ${ERR_EMAIL_VIDE}
        Append To List    ${mesures}    ${duree}
    END
    Verifier La Mediane    Affichage des erreurs    ${mesures}    ${SEUIL_INTERACTION}

PERF03 Temps De Soumission
    [Documentation]    Navigation déclenchée par l'envoi, jusqu'à la page de confirmation (médiane de 5).
    @{mesures}=    Create List
    FOR    ${i}    IN RANGE    5
        Ouvrir Le Formulaire
        Remplir Le Formulaire
        Soumettre Le Formulaire
        Le Message Doit Etre Enregistre
        Wait For Condition    return performance.getEntriesByType('navigation')[0].loadEventEnd > 0
        ${duree}=    Execute Javascript    return performance.getEntriesByType('navigation')[0].duration
        Append To List    ${mesures}    ${duree}
    END
    Verifier La Mediane    Soumission du formulaire    ${mesures}    ${SEUIL_INTERACTION}

*** Keywords ***
Verifier La Mediane
    [Arguments]    ${libelle}    ${mesures}    ${seuil}
    ${mediane}=    Evaluate    round(statistics.median($mesures), 1)    modules=statistics
    Log    ${libelle} : médiane ${mediane} ms, mesures ${mesures}
    Set Test Message    ${libelle} : médiane ${mediane} ms (seuil indicatif ${seuil} ms)
    Should Be True    ${mediane} < ${seuil}
