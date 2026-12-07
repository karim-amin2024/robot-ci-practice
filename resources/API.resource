*** Settings ***
Library               RequestsLibrary
Library               String
Library               ./CustomLib/AuthLib.py
*** Variables ***
${application_endpoint_url}         http://127.0.0.1:8000 
${E_OK}                             200      
*** Keywords ***
Create New unique User Name
    [Documentation]     Creates a new unique user name to avoid collision in the DataBase
    [Arguments]         ${Prefix}=Bot
    ${New_User_Name}=    Generate Test User    prefix=${Prefix}
    RETURN        ${New_User_Name}

Create New unique Password
    [Documentation]     Creates a new unique password
    [Arguments]         ${Length}=${10}
    ${New_Generated_Password}=    Generate Test Password    length=${Length}
    RETURN        ${New_Generated_Password}

Connect to the Server endpoint
    Create Session  url= ${application_endpoint_url}  alias= "Testing session"

Check the Server Health
    [Documentation]     Checks the Server Health
    [Arguments]         ${expected_status}    ${Timeout}=10
    ${response}=  Get         url=${application_endpoint_url}/health        expected_status=${expected_status}    timeout=${Timeout}
    Should Be Equal           ${response.json()}[status]    ok

Login to the server
    [Documentation]  This keyword login into the api server with pass credintial based on the use case, then assert on the expected status code finally returns the new token 
    [Arguments]     ${username}     ${password}      ${expected_status}    ${response_failure_details}=${None}
    ${body}=         Create Dictionary    username=${username}    password=${password}
    ${response}=     POST                 url=${application_endpoint_url}/login         json=${body}        expected_status=${expected_status}
    IF     ${response.status_code} == 200
        RETURN     ${response.json()}[token]
    ELSE
        Should Be Equal           ${response.json()}[detail]        ${response_failure_details}
    END

Login to the server with missing credintials
    [Documentation]  This keyword login injects the missing credintials issue based on the input missing flags
    [Arguments]    ${username}     ${password}    ${expected_status}    ${Missing_username_flag}=False    ${Missing_password_flag}=False     
    IF         ${Missing_username_flag} == True
        ${body}=         Create Dictionary    password=${password}
    ELSE IF     ${Missing_password_flag} == True
        ${body}=         Create Dictionary    username=${username} 
    ELSE 
        ${body}=         Create Dictionary    username=${username}    password=${password}
    END
    ${response}=     POST                 url=${application_endpoint_url}/login         json=${body}        expected_status=${expected_status}
    Should Be Equal     ${response.json()}[detail][0][msg]    Field required
    IF         ${Missing_username_flag} == True
        Should Be Equal     ${response.json()}[detail][0][loc][1]    username
    ELSE IF     ${Missing_password_flag} == True
        Should Be Equal     ${response.json()}[detail][0][loc][1]    password
    END
     
Register New User to the Server Data base
    [Documentation]  This keyword is for creating a new user credintials and add it to the data base
    [Arguments]    ${username}     ${password}    ${expected_status}     ${Missing_username_flag}=False
    IF     ${Missing_username_flag}==False
        ${body}=        Create Dictionary    username=${username}    password=${password}
    ELSE 
        ${body}=        Create Dictionary    password=${password}
    END
    ${response}=    POST                url=${application_endpoint_url}/register        json=${body}        expected_status=${expected_status}
    # Assert on the return username which was created and stored in the server
    IF    ${Missing_username_flag}==False
        Should Be Equal     ${response.json()}[username]       ${username}  
    END

Get Items
    [Documentation]  This keyword is for retreiving the items from the data base until the limit input parameter value using the generated tokens when there was successful login
    [Arguments]   ${Token}    ${limits}=${None}    ${expected_status}=200
    ${Token}=    Strip String    ${Token}
    ${auth}=    Evaluate    "Bearer " + str($Token)
    ${header}=    Create Dictionary    Authorization=${auth}
    ${params}=     Create Dictionary
    IF     ${limits} is not None
        Set To Dictionary    ${params}    limit=${limits}
    END
    ${response}=    GET    url=${application_endpoint_url}/items    headers=${header}    params=${params}    expected_status=${expected_status}
    RETURN    ${response.json()}