local LoginScene = class("LoginScene", cc.load("mvc").ViewBase)

--------------------------------------------------------------------------

function LoginScene:DEBUG_MODE_CC()
    local ui_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/test.layout", true)
    local btn = wolf.UnitUIMgr:GetUINode(ui_root, "btn1/btn1")
    local function Btn()
        --
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Btn)
end

--------------------------------------------------------------------------

function LoginScene:onCreate()
end

function LoginScene:onEnter()
    if 3 == DEBUG_MODE_CC then
        self:DEBUG_MODE_CC()
        --
        ChatMgr.SetVoiceEnabled(false)
    else
        Network.WaitA(false)
        Network.DisConnect()
        Network.ClearMsg()
        Network.OutRelogin()
        DownloadMgr.Over()
        DownloadMgr.Start()
        --
        ChatMgr.SetVoiceEnabled(true)
        --
        PageMgr.OpenMainMgr("LoginMgr")
    end
end

function LoginScene:onExit()
    if 3 == DEBUG_MODE_CC then
        self:DEBUG_MODE_CC()
    else
        PageMgr.CloseMainMgr("LoginMgr")
    end
end

return LoginScene