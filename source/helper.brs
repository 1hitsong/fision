function isValid(input)
    return input <> invalid
end function

function isEmpty(input)
    return input.count() = 0
end function

function isAllValid(input)
    for each item in input
        if not isValid(item) then return false
    end for
    return true
end function

function isChainValid(root, propertyPath)
    rootPath = root
    properties = propertyPath.Split(".")

    if not isValid(rootPath) then return false

    ' Root path is valid, and no properties were passed. Return state of root
    if isEmpty(properties) then return true
    if properties[0] = "" then return true

    rootPath = rootPath.LookupCI(properties[0])

    if not isValid(rootPath) then return false

    properties.shift()

    if not isEmpty(properties)
        nextPath = properties.join(".")
        return isChainValid(rootPath, nextPath)
    end if

    return true
end function

function isStringEqual(input1, input2)
    if not isAllValid([input1, input2]) then return false
    if type(input1) <> "roString" and type(input1) <> "String" then return false
    if type(input2) <> "roString" and type(input2) <> "String" then return false

    return LCase(input1) = LCase(input2)
end function

function requestGet(url)
    req = createObject("roUrlTransfer")
    req.setUrl(url)
    req.AddHeader("Authorization", getAuthorizationHeader())

    if isStringEqual(m.global.ServerURL.left(6), "https:")
        req.setCertificatesFile("common:/certs/ca-bundle.crt")
    end if

    requestData = req.GetToString()
    if not isValid(requestData) then return invalid
    if isStringEqual(requestData, "") then return invalid

    try
        jsonData = ParseJson(requestData)
    catch e
        jsonData = invalid
    end try

    return jsonData
end function

function postJson(url, data)
    req = createObject("roUrlTransfer")
    req.setUrl(url)
    req.AddHeader("Authorization", getAuthorizationHeader())
    req.setMessagePort(CreateObject("roMessagePort"))
    req.AddHeader("Content-Type", "application/json")
    req.AsyncPostFromString(data)

    resp = wait(30000, req.GetMessagePort())
    if not isStringEqual(type(resp), "roUrlEvent") then return invalid

    requestData = resp.getString()
    if not isValid(requestData) then return invalid
    if isStringEqual(requestData, "") then return invalid

    try
        jsonData = ParseJson(requestData)
    catch e
        jsonData = invalid
    end try

    return jsonData
end function

function getAuthorizationHeader()
    deviceInfo = CreateObject("roDeviceInfo")
    appInfo = CreateObject("roAppInfo")

    headerDetails = [
        "MediaBrowser Client=""Fision Roku Screensaver""",
        "Device=""" + deviceInfo.getModelDisplayName() + " (" + deviceInfo.GetModel() + ")""",
        "DeviceId=""" + deviceInfo.getChannelClientID() + """",
        "Version=""" + appInfo.GetVersion() + """"
    ]

    return headerDetails.join(", ")
end function

sub AddMessageHandler(messageID, handler)
    threadQueue = CreateObject("roRenderThreadQueue")
    threadQueue.AddMessageHandler(messageID, handler)
end sub

sub PostMessage(messageID, data)
    threadQueue = CreateObject("roRenderThreadQueue")
    threadQueue.PostMessage(messageID, data)
end sub