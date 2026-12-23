*** Settings ***
Documentation     Keywords réutilisables pour piloter le formulaire local.
Library           SeleniumLibrary    timeout=10s    run_on_failure=Nothing
Library           String
Library           Collections
Library           ../libraries/FormulaireLocal.py
Resource          variables.robot

*** Keywords ***
Ouvrir Le Navigateur
    [Documentation]    Ouvre Chrome ; OPTIONS_CHROME accepte des options séparées par des points-virgules.
    ${options}=    Evaluate    selenium.webdriver.ChromeOptions()    modules=selenium.webdriver
    Call Method    ${options}    add_argument    --window-size\=${LARGEUR},${HAUTEUR}
    Call Method    ${options}    add_argument    --lang\=fr-FR
    Call Method    ${options}    add_argument    --disable-search-engine-choice-screen
    IF    '${HEADLESS}'.lower() == 'true'
        Call Method    ${options}    add_argument    --headless\=new
    END
    @{supplementaires}=    Split String    ${OPTIONS_CHROME}    ;
    FOR    ${option}    IN    @{supplementaires}
        IF    $option    Call Method    ${options}    add_argument    ${option}
    END
    Open Browser    about:blank    ${NAVIGATEUR}    options=${options}
    Set Selenium Timeout    ${TIMEOUT}
    Set Selenium Speed    ${DELAI}

Preparer La Suite
    [Documentation]    Démarre le serveur local puis le navigateur.
    ${url}=    Demarrer Formulaire Local
    Set Suite Variable    ${URL_LOCALE}    ${url}
    Ouvrir Le Navigateur

Terminer La Suite
    Close All Browsers
    Arreter Formulaire Local

Ouvrir Le Formulaire
    [Documentation]    Recharge un formulaire vierge : chaque test est indépendant.
    Go To    ${URL_LOCALE}/
    Wait Until Element Is Visible    ${ENVOYER}

Terminer Le Test
    [Documentation]    Enregistre une capture d'écran uniquement si le test a échoué.
    Run Keyword If Test Failed    Run Keyword And Ignore Error    Capture Page Screenshot    ${CAPTURES}${/}ECHEC_${TEST NAME}.png

Capturer La Preuve
    [Arguments]    ${nom}
    Capture Page Screenshot    ${CAPTURES}${/}${nom}.png

Remplir Le Formulaire
    [Documentation]    Remplit tous les champs ; chaque valeur peut être remplacée par argument nommé.
    [Arguments]    ${prenom}=${PRENOM_VALIDE}    ${nom}=${NOM_VALIDE}    ${email}=${EMAIL_VALIDE}    ${confirmation}=${email}    ${site}=${SITE_VALIDE}    ${sujet}=${SUJET_VALIDE}    ${message}=${MESSAGE_VALIDE}
    Input Text    ${CHAMP_PRENOM}    ${prenom}
    Input Text    ${CHAMP_NOM}    ${nom}
    Input Text    ${CHAMP_EMAIL}    ${email}
    Input Text    ${CHAMP_CONFIRMATION}    ${confirmation}
    Input Text    ${CHAMP_SITE}    ${site}
    Input Text    ${CHAMP_SUJET}    ${sujet}
    Input Text    ${CHAMP_MESSAGE}    ${message}

Coller Un Texte
    [Documentation]    Place un texte long d'un seul coup, comme un collage (plus rapide que la frappe).
    [Arguments]    ${localisateur}    ${texte}
    ${element}=    Get WebElement    ${localisateur}
    Execute Javascript    arguments[0].value = arguments[1];    ARGUMENTS    ${element}    ${texte}
    ${valeur}=    Get Value    ${localisateur}
    Should Be Equal    ${valeur}    ${texte}

Soumettre Le Formulaire
    Click Button    ${ENVOYER}

L'Erreur Du Champ Doit Etre
    [Arguments]    ${champ}    ${message}
    Wait Until Element Is Visible    id:error-${champ}
    Element Text Should Be    id:error-${champ}    ${message}

Le Champ Ne Doit Pas Avoir D'Erreur
    [Arguments]    ${champ}
    ${texte}=    Get Text    id:error-${champ}
    Should Be Empty    ${texte}    msg=Erreur inattendue sur le champ ${champ} : ${texte}

Aucun Champ Ne Doit Avoir D'Erreur
    FOR    ${champ}    IN    @{CHAMPS}
        Le Champ Ne Doit Pas Avoir D'Erreur    ${champ}
    END

Le Formulaire Ne Doit Pas Etre Envoye
    [Documentation]    La page reste sur le formulaire et rien n'est enregistré en base.
    [Arguments]    ${nombre_avant}
    Element Should Be Visible    ${FORMULAIRE}
    Page Should Not Contain Element    id:confirmation
    ${nombre_apres}=    Nombre De Messages Enregistres
    Should Be Equal As Integers    ${nombre_apres}    ${nombre_avant}

Le Message Doit Etre Enregistre
    [Arguments]    ${prenom}=${PRENOM_VALIDE}
    Wait Until Element Is Visible    id:confirmation
    Element Should Contain    id:confirmation    Merci ${prenom}, votre message
    Element Should Contain    id:confirmation    a bien été enregistré.

Tous Les Champs Doivent Etre Vides
    FOR    ${champ}    IN    @{CHAMPS}
        ${valeur}=    Get Value    id:${champ}
        Should Be Empty    ${valeur}    msg=Le champ ${champ} contient encore : ${valeur}
    END
