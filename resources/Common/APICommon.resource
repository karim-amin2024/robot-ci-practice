*** Settings ***
Library    Process


*** Keywords ***
Start the API Server for hosting the app
    ${handle}=    Start Process    uvicorn app.main:app --port 8000    shell=True
    Set Suite Variable    ${SERVER_HANDLE}    ${handle}
    # Give Uvicorn a couple of seconds to initialize before tests start
    Sleep    2s

Stop the API Server that hosts the app
    ${pid}=    Get Process Id    ${SERVER_HANDLE}
    ${is_windows}=    Evaluate    sys.platform.startswith('win')    modules=sys
    IF    ${is_windows}
        Run Process    taskkill    /F    /T    /PID    ${pid}
    ELSE
        Run Process    kill    -9    ${pid}
    END