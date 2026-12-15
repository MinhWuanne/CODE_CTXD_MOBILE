local MailWriteView = class("MailWriteView")

function MailWriteView:ctor()
    self.layout_main = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/mail_privy.layout")

    self.ui = wolf.UnitUIMgr:GetUINode(self.layout_main, "Layout_write_mail/root")
    self.ui:Hide()

    self.modal = nil
    self.isSendToAll = false
    self.playerExist = false

    self.ntID = nil
    self.perID = nil
    self.searchID = nil
      
    self.addressee = wolf.UnitUIMgr:GetUINode(self.ui, "edit_name")
    self.msg = wolf.UnitUIMgr:GetUINode(self.ui, "edit_input")
    self.img_all = wolf.UnitUIMgr:GetUINode(self.ui, "img_btnbg")

    local function GetAddress()
        local str = self.addressee:GetText()
        self:IsPalyerExist(str)
        self.isSendToAll = false
    end
    self.addressee:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End, GetAddress)                       
    --
    self.btn_all = wolf.UnitUIMgr:GetUINode(self.ui, "btn_all")
    self.btn_send = wolf.UnitUIMgr:GetUINode(self.ui, "btn_send")
    local btn_close = wolf.UnitUIMgr:GetUINode(self.ui, "btn_close")

    local function SendMsgToAll()
        local function Callback(canSend)
            if canSend then
                self.addressee:SetText("mail_all_player")
                self.isSendToAll = true
            end
        end
        MailMgr.CanSendToAll(Callback)
    end
    UIbtn.MakeBtn(self.btn_all, "mail_all", SendMsgToAll)

    local function SendMsg()

        if ProductLine.UseMainland and not ProductLine.enableSendMsg then
            MessageInfo.ShowMsgError("SendMsgTips1")
            return
        end
        
        local name = self.addressee:GetText()
        local info = self.msg:GetText()
        local canSend = self:IsFormatCorrect(name, info)
        if not canSend then
            return
        end
        if self.isSendToAll then
            self:SendToAllPlayer(info)
        else
            self:SendToSinglePlayer(name, info)
        end
    end
    UIbtn.MakeBtn(self.btn_send, "chat_send", SendMsg)

    local function CloseWindow()
        PageMgr.CloseView()
    end
    btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, CloseWindow)
end

function MailWriteView:Start(name, isSendToAll)
    if not self.ui or self.ui:IsVisible() then return end
    self.isSendToAll = isSendToAll
    if self.isSendToAll then name = "mail_all_player" end
    self:Init(name)
    self.ui:Show()
    self.modal = Utils.AddModal(self.ui, 200)
end

function MailWriteView:Over()
    if self.ui then
        self.ui:Hide()
        self.isSendToAll = false
        self.playerExist = false
        self.addressee:SetText("")
        self.msg:SetText("")
        self.ui = nil
    end
    --
    if self.ntID then
        Network.Remove_B(self.ntID)
        self.ntID = nil
    end
    if self.perID then
        Network.Remove_B(self.perID)
        self.perID = nil
    end
    if self.searchID then
        Network.Remove_B(self.searchID)
        self.searchID = nil
    end
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout_main)
    Utils.RemoveModal(self.modal, true)
    self.layout_main = nil
    self.modal = nil
end

function MailWriteView:Init(name)
    if name and "" ~= name then
        self.addressee:SetText(name)
        -- 当传入玩家名称时，则玩家存在
        self.playerExist = true
    end
end

-- 待定
function MailWriteView:CanToAllPlayer()
    local lv = ValueModify.GetValue(ValueModify.type.player_lv)

    MailMgr.CanSendToAll(callback)
    
    return false
end

function MailWriteView:SendToAllPlayer(info)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- 发送成功
            PageMgr.CloseView()
            self.isSendToAll = false
            MessageInfo.ShowMsgError("mail_privy_send_success")
        else
            local err_data = recv_data.data
            MessageInfo.ShowMsgError("" .. err_data.msg)
        end
    end
    local function Timeout()
        MessageInfo.ShowMsgError("mail_privy_send_fail")
    end
    self.ntID = Network.Send_B("sendPrivateMailByNation", {content = info}, Recv, Timeout)
end

function MailWriteView:SendToSinglePlayer(name, info)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- 发送成功
            PageMgr.CloseView()
            self.isSendToAll = false
            MessageInfo.ShowMsgError("mail_privy_send_success")
        else
            local err_data = recv_data.data
            MessageInfo.ShowMsgError("" .. err_data.msg)
        end
    end
    local function Timeout()
        MessageInfo.ShowMsgError("mail_privy_send_fail")
    end
    local msg = {targetName = name, content = info}
    self.perID = Network.Send_B("sendPrivateMailByName", msg, Recv, Timeout)
end

function MailWriteView:IsPalyerExist(name)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if 0 == recv_data.data.playerId then
            self.playerExist = false
            MessageInfo.ShowMsgError("mail_player_not_found")
        else
            self.playerExist = true
        end
    end
    local function Timeout()
    end

    self.searchID = Network.Send_B("searchPlayer", {playerName = name}, Recv, Timeout)
end

function MailWriteView:IsFormatCorrect(name, info)
    name = name or ""
    info = info or ""

    if "" == name then
        MessageInfo.ShowMsgError("mail_first_name")
        return 
    elseif not self.playerExist and not self.isSendToAll then
        MessageInfo.ShowMsgError("mail_player_not_found")
        return
    elseif "" == info then        
        MessageInfo.ShowMsgError("mail_input_content")
        return 
    end

    return true
end

return MailWriteView
