sub init()
    m.top.setFocus(true)

    m.serverURLOption = m.top.findNode("serverURLOption")
    m.serverUsernameOption = m.top.findNode("serverUsernameOption")
    m.serverPasswordOption = m.top.findNode("serverPasswordOption")
    m.buttons = [m.serverURLOption, m.serverUsernameOption, m.serverPasswordOption]
    m.activeOption = 0
    m.activeBackground = m.top.findNode("activeBackground")

    m.GetLoginTokenTask = CreateObject("roSGNode", "GetLoginToken")
    AddMessageHandler("loginTokenChange", "loginTokenChangeHandler")

    m.section = CreateObject("roRegistrySection", "fision")
    m.serverURLValue = m.section.Read("serverURL")
    m.usernameValue = m.section.Read("username")
    m.token = m.section.Read("token")

    m.header = m.top.findNode("header")
    m.header.font.size = 50

    m.optionValue = m.top.findNode("optionValue")

    updateHeader()
    updateLabel()
end sub

sub loginTokenChangeHandler(loginData, _)
    if not isChainValid(loginData, "AccessToken")
        showErrorDialog()
        return
    end if

    m.token = loginData.AccessToken
    m.section.Write("token", loginData.AccessToken)
    m.section.Write("userId", loginData.User.Id)
    m.section.Flush()
end sub

sub showErrorDialog()
    dialog = createObject("roSGNode", "StandardMessageDialog")
    dialog.observeField("buttonSelected", "dismissDialog")
    dialog.title = "Error"
    dialog.message = ["Login Failed. Check your settings and try again."]
    dialog.buttons = [tr("OK")]

    m.top.getscene().dialog = dialog
end sub

sub dismissDialog(msg = invalid)
    m.top.getscene().dialog.close = true
end sub

sub saveValue(newValue as string)
    if m.buttons[m.activeOption].isSameNode(m.serverURLOption)
        ' Prepend http:// if the user didn't include it
        if not isStringEqual(newValue.left(4), "http")
            newValue = "http://" + newValue
        end if

        ' Strip trailing forward slash
        if isStringEqual(newValue.right(1), "/")
            newValue = newValue.left(newValue.len() - 1)
        end if

        m.serverURLValue = newValue
        m.section.Write("serverURL", newValue)
    else if m.buttons[m.activeOption].isSameNode(m.serverUsernameOption)
        m.usernameValue = newValue
        m.section.Write("username", newValue)
    else if m.buttons[m.activeOption].isSameNode(m.serverPasswordOption)
        ' Login with new credentials and save access token
        m.GetLoginTokenTask.serverURL = m.serverURLValue
        m.GetLoginTokenTask.username = m.usernameValue
        m.GetLoginTokenTask.password = newValue
        m.GetLoginTokenTask.control = "RUN"
    end if

    m.section.Flush()
    updateLabel()
end sub

sub updateHeader()
    m.header.text = m.buttons[m.activeOption].text
end sub

function getActiveOptionValue() as string
    if m.buttons[m.activeOption].isSameNode(m.serverURLOption)
        return m.serverURLValue
    end if

    if m.buttons[m.activeOption].isSameNode(m.serverUsernameOption)
        return m.usernameValue
    end if

    return ""
end function

sub updateLabel()
    m.optionValue.text = getActiveOptionValue()
end sub

sub removeHighlight()
    m.buttons[m.activeOption].color = "#ffffff"
end sub

sub addHighlight()
    m.buttons[m.activeOption].color = "#8ae0fc"
    m.activeBackground.translation = [0, 202 * m.activeOption]
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false

    if isStringEqual(key, "OK")
        ShowKeyboard("Enter Value", getActiveOptionValue())
        return true
    end if

    if isStringEqual(key, "DOWN")
        if m.activeOption = m.buttons.count() - 1
            return false
        end if

        removeHighlight()
        m.activeOption++
        addHighlight()
        updateHeader()
        updateLabel()

        return true
    end if

    if isStringEqual(key, "UP")
        if m.activeOption = 0
            return false
        end if

        removeHighlight()
        m.activeOption--
        addHighlight()
        updateHeader()
        updateLabel()

        return true
    end if

    return false
end function

sub onDialogButton()
    d = m.dialog
    button_text = d.buttons[d.buttonSelected]

    if isStringEqual(button_text, tr("OK"))
        saveValue(d.text)
    end if

    m.dialog.close = true
end sub

sub ShowKeyboard(titleText as string, placeholderText as string)
    dialog = createObject("roSGNode", "StandardKeyboardDialog")
    dialog.title = titleText
    dialog.buttons = [tr("OK"), tr("Cancel")]
    dialog.text = placeholderText

    m.top.getscene().dialog = dialog
    m.dialog = dialog

    dialog.observeField("buttonSelected", "onDialogButton")
end sub