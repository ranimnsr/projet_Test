*** Settings ***
Documentation     Ouverture de la page et présence des champs.
Resource          ../resources/keywords.robot
Suite Setup       Preparer La Suite
Suite Teardown    Terminer La Suite
Test Setup        Ouvrir Le Formulaire
Test Teardown     Terminer Le Test
Test Tags         fonctionnel

*** Test Cases ***
TC01 Ouverture De La Page Du Formulaire
    [Documentation]    La page s'ouvre avec le bon titre et le formulaire est visible.
    Title Should Be    Formulaire de contact
    Element Should Be Visible    ${FORMULAIRE}
    Capturer La Preuve    TC01_formulaire_vierge

TC02 Presence De Tous Les Champs
    [Documentation]    Les sept champs et les deux boutons sont visibles et actifs.
    FOR    ${champ}    IN    @{CHAMPS}
        Element Should Be Visible    id:${champ}
        Element Should Be Enabled    id:${champ}
        Page Should Contain Element    css:label[for="${champ}"]
    END
    Element Should Be Enabled    ${ENVOYER}
    Element Should Be Enabled    ${REINITIALISER}
