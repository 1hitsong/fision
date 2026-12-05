sub init()
    m.top.functionName = "getLoginToken"
end sub

sub getLoginToken()
    json = postJson(m.top.serverURL + "/Users/AuthenticateByName?format=json", FormatJson({
        "Username": m.top.username,
        "Pw": m.top.password
    }))

    if not isValid(json)
        json = {}
    end if

    PostMessage("loginTokenChange", json)
end sub
