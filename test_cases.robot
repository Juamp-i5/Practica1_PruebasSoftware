*** Settings ***
Library    SeleniumLibrary

*** Variables ***
${URL}              https://www.saucedemo.com/
${BROWSER}          Chrome
${USERNAME}         standard_user
${PASSWORD}         secret_sauce
${INVALID_USERNAME}    invalid_user
${INVALID_PASSWORD}    invalid_password
${LOCKED_USERNAME}     locked_out_user

*** Keywords ***
Open Chrome
    ${prefs}=    Create Dictionary
    ...    credentials_enable_service=${False}
    ...    profile.password_manager_enabled=${False}
    ${chrome_options}=    Evaluate
    ...    sys.modules['selenium.webdriver'].ChromeOptions()    sys
    Call Method    ${chrome_options}    add_experimental_option    prefs    ${prefs}
    Call Method    ${chrome_options}    add_argument    --disable-notifications
    Call Method    ${chrome_options}    add_argument    --disable-infobars
    Call Method    ${chrome_options}    add_argument    --incognito
    Create WebDriver    Chrome    options=${chrome_options}
    Go To    ${URL}

Login
    [Arguments]    ${username}    ${password}
    Input Text      id=user-name    ${username}
    Input Text      id=password    ${password}
    Click Button    id=login-button

*** Test Cases ***
TC_001_Login_Exitoso
    Open Chrome
    Login    ${USERNAME}    ${PASSWORD}
    Page Should Contain    Products
    Close Browser

TC_002_Agregar_Item_Al_Carrito
    Open Chrome
    Login    ${USERNAME}    ${PASSWORD}
    Click Button    id=add-to-cart-sauce-labs-backpack
    Element Should Contain    class=shopping_cart_badge    1
    Close Browser

TC_003_Login_Fallido
    Open Chrome
    Login    ${INVALID_USERNAME}    ${INVALID_PASSWORD}
    Page Should Contain    Epic sadface: Username and password do not match any user in this service
    Close Browser

TC_004_Login_Usuario_Bloqueado
    Open Chrome
    Login    ${LOCKED_USERNAME}    ${PASSWORD}
    Page Should Contain    Epic sadface: Sorry, this user has been locked out.
    Close Browser

TC_005_Remover_Item_Del_Carrito
    Open Chrome
    Login    ${USERNAME}    ${PASSWORD}
    Click Button    id=add-to-cart-sauce-labs-backpack
    Element Should Contain    class=shopping_cart_badge    1
    Click Button    id=remove-sauce-labs-backpack
    Page Should Not Contain Element    class=shopping_cart_badge
    Close Browser

TC_006_Navegar_Al_Carrito
    Open Chrome
    Login    ${USERNAME}    ${PASSWORD}
    Click Button    id=add-to-cart-sauce-labs-backpack
    Click Link      class=shopping_cart_link
    Page Should Contain    Your Cart
    Page Should Contain    Sauce Labs Backpack
    Close Browser

TC_007_Logout_Exitoso
    Open Chrome
    Login    ${USERNAME}    ${PASSWORD}
    Click Button    id=react-burger-menu-btn
    Wait Until Element Is Visible    id=logout_sidebar_link    2s
    Click Link      id=logout_sidebar_link
    Page Should Contain Element    id=login-button
    Close Browser

TC_008_Ordenar_Productos_Precio_Menor_A_Mayor
    Open Chrome
    Login    ${USERNAME}    ${PASSWORD}
    Select From List By Value    class=product_sort_container    lohi
    Page Should Contain Element    class=active_option
    Close Browser

TC_009_Ver_Detalles_Del_Producto
    Open Chrome
    Login    ${USERNAME}    ${PASSWORD}
    Click Element   xpath=//div[text()='Sauce Labs Backpack']
    Page Should Contain    Back to products
    Page Should Contain    Sauce Labs Backpack
    Close Browser

TC_010_Login_Campos_Vacios
    Open Chrome
    Login    ${EMPTY}    ${EMPTY}
    Page Should Contain    Epic sadface: Username is required
    Close Browser