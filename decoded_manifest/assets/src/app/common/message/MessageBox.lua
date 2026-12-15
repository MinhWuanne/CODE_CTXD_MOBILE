
MessageBox = MessageBox or {}

function MessageBox.Init()
    print('MessageBox.Init')
end

function MessageBox.Free()
    print('MessageBox.Free')
end

function MessageBox.ShowMsg(msg_data, btn, func,close_func)
    print("ShowMsg: " .. msg_data)
    --
    if not btn or "" == btn then
        btn = "san_slg_common_ok"
    end
    --
    PageMgr.OpenView(
        "src.app.common.view.UIDialogBox", 
        Common.Pack("message_box_title", Common.DialogBox_Str(msg_data), nil, btn, func,nil,close_func))
end
