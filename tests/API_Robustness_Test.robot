*** Settings ***
Library            Collections
Resource           ../resources/API.resource
Resource           ../resources/Common/APICommon.resource

*** Variables ***
# a list that holds all generated tokens from the api server
${E_OK}=                          200
*** Test Cases ***
Start Hosting Server
    [Tags]    start_server    001
    [Documentation]     used to explicity start hosting the app from the CI workflow
    Start the API Server for hosting the app

Terminate the Hosting server
    [Tags]    stop_server    002
    [Documentation]     used to explicity stop hosting the app from the CI workflow
    Stop the API Server that hosts the app

Verify Hosting server Health Robustness
    [Tags]    Robustness_health_test    003
    [Documentation]     dedicated test case for server robustness test
    FOR    ${iter_count}    IN RANGE    ${5}
        Run Keyword And Continue On Failure    Check the Server Health    expected_status=${E_OK}
    END 
