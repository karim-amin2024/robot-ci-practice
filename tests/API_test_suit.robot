*** Settings ***
Library            Collections
Resource           ../resources/API.resource
Resource           ../resources/Common/APICommon.resource


# Global test setup and teardown runs only once 
Suite Setup       Start the API Server for hosting the app
Suite Teardown    Stop the API Server that hosts the app

*** Variables ***
# a list that holds all generated tokens from the api server
@{TOKENS}
@{VALID_GENERATED_USER_PASSWORDS}    
${Default_Valid_username}=        alice
${Default_Valid_password}=        secret
${E_OK}=                          200 
${User_Register_E_OK}=            201
${Invalid_userOrPass_E_NOK}=      401
${Invalid_userOrPass_detail}=     Invalid credentials
${Missing_userOrPass_E_NOK}=      422
${DEFAULT_ITEMS_LIST_LENGTH}=     ${10}
${LIMIT_BASE}=                    ${19}
${MAX_ITEMS_LENGHT}=              ${20}
*** Test Cases ***
Verify the Server Health while running
    [Tags]    full    smoke    001    Health_Check
    [Documentation]    
    Connect to the Server endpoint
    Check the Server Health    expected_status=${E_OK}

Verify Login with the Default valid credintials
    [Tags]    full    smoke    002
    [Documentation]
    ${Token}=    Login to the server     username=${Default_Valid_username}     password=${Default_Valid_password}    expected_status=${E_OK}
    # Store the generated token after the successful login attempt
    Append To List    ${TOKENS}        ${Token}

Verify Login with invalid credintials
    [Tags]    full    003
    [Documentation]
    # generate a new user and password and use them for the login without Registeration
    ${Invalid_username}=    Create New unique User Name
    ${Invalid_password}=    Create New unique Password
    Login to the server     username=${Invalid_username}     password=${Invalid_password}    expected_status=${Invalid_userOrPass_E_NOK}     response_failure_details=${Invalid_userOrPass_detail}

Verify Login with Missing credintials
    [Tags]    full    004
    [Documentation]
    # test the missing user name usecase
    Login to the server with missing credintials     username=${Default_Valid_username}     password=${Default_Valid_password}    expected_status=${Missing_userOrPass_E_NOK}   Missing_username_flag=True
    Login to the server with missing credintials     username=${Default_Valid_username}     password=${Default_Valid_password}    expected_status=${Missing_userOrPass_E_NOK}   Missing_password_flag=True

Verify The Registeration of a new user with valid credintials
    [Tags]    full    smoke    005
    [Documentation]

    ${new_valid_username}=    Create New unique User Name
    ${new_valid_password}=    Create New unique Password
    # Register a new user to the server data base
    Register New User to the Server Data base        username=${new_valid_username}     password=${new_valid_password}    expected_status=${User_Register_E_OK}
    # Login with the newly created user to verify the server functionality
    ${Token}=    Login to the server     username=${new_valid_username}     password=${new_valid_password}    expected_status=${E_OK}
    # Store the generated token after the successful login attempt
    Append To List    ${TOKENS}        ${Token}

Verify The Registeration of a new user with missing credintials
    [Tags]    full    006
    [Documentation]
    ${new_valid_username}=    Create New unique User Name
    ${new_valid_password}=    Create New unique Password
    # Register a new user to the server data base
    Register New User to the Server Data base        username=${new_valid_username}     password=${new_valid_password}    expected_status=${Missing_userOrPass_E_NOK}    Missing_username_flag=True

Verify Items with all Valid generated token with default length
    [Tags]    full    smoke    007
    [Documentation]
    
    # login successfully and generates a token
    ${Token}=    Login to the server     username=${Default_Valid_username}     password=${Default_Valid_password}    expected_status=${E_OK}
    # Store the generated token after the successful login attempt
    Append To List    ${TOKENS}        ${Token}
    FOR    ${token}    IN    @{TOKENS}
        ${Received_Items}=    Get Items     Token=${token}    expected_status=${E_OK}
    END
    # Verify that the default list length would be 10
    ${Items_length}=    Get Length    ${Received_Items}
    Should Be Equal     ${Items_length}    ${DEFAULT_ITEMS_LIST_LENGTH}    

Verify Items List Reterived with Limits
    [Tags]    full    smoke    008
    [Documentation]
    # init the loop counter
    ${limit_offset}=    Set Variable    ${0}
    # login successfully and generates a token
    ${Token}=    Login to the server     username=${Default_Valid_username}     password=${Default_Valid_password}    expected_status=${E_OK}
    # Store the generated token after the successful login attempt
    Append To List    ${TOKENS}        ${Token}
    FOR    ${token}    IN    @{TOKENS}
        ${input_limits}=    Evaluate    ${LIMIT_BASE}+${limit_offset}
        ${Received_Items}=    Get Items    limits=${input_limits}     Token=${token}    expected_status=${E_OK}
        # Verify that the list length would be limit_base + limit_offset
        ${Items_length}=    Get Length    ${Received_Items}
        IF    ${input_limits} > ${MAX_ITEMS_LENGHT}
            Should Be Equal     ${Items_length}    ${MAX_ITEMS_LENGHT}
        ELSE
            Should Be Equal     ${Items_length}    ${input_limits}
        END
        # increment the limit offset by one
        ${limit_offset}=    Evaluate    ${limit_offset}+1
    END
     

Verify That The Items List wouldn't be Retreived using Invalid Token
    [Tags]    full    009
    [Documentation]
    ${INVALID_TOKEN}=      Create New unique Password  
    ${Response}=    Get Items     Token=${INVALID_TOKEN}    expected_status=${Invalid_userOrPass_E_NOK}
    Should Be Equal    ${Response}[detail]        Unauthorized    