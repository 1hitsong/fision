sub init()
    m.optionTitle = m.top.findNode("optionTitle")
end sub

sub onItemContentChanged()
    m.optionTitle.text = m.top.itemContent.TITLE
end sub

sub onItemHasFocusChanged()
    if m.top.itemHasFocus
        textColor = "#8ae0fc"
    else
        textColor = "#ffffff"
    end if

    m.optionTitle.color = textColor
end sub
