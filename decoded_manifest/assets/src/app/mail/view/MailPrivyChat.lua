local MailPrivyChat = class("MailPrivyChat")

function MailPrivyChat:ctor(ui)
    self.ui = ui
    self.modal = nil

    self.owner_info = nil
    self.other_info = nil
    self.mail_list  = nil
    self.sendmail   = nil

    self.sensitiveLib = {
        "mail_chat_sensitive_1",
        "mail_chat_sensitive_2",
        "mail_chat_sensitive_3",
        "mail_chat_sensitive_4",
        "mail_chat_sensitive_5",
        "mail_chat_sensitive_6",
    }

    self.page_msg = wolf.UnitUIMgr:GetUINode(ui, "page_msg")
    self.edit_input = wolf.UnitUIMgr:GetUINode(ui, "edit_input")
    self.lbl_title = wolf.UnitUIMgr:GetUINode(ui, "lbl_title")
    local btn_close = wolf.UnitUIMgr:GetUINode(ui, "btn_close")
    local btn_send = wolf.UnitUIMgr:GetUINode(ui, "btn_send")
    local btn_shield = wolf.UnitUIMgr:GetUINode(ui, "btn_shield")

    local function CloseWindow()
        PageMgr.CloseView()
    end
    btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, CloseWindow)

    local function ClickBtnSend()

        if ProductLine.UseMainland and not ProductLine.enableSendMsg then
            MessageInfo.ShowMsgError("SendMsgTips1")
            return
        end

        local str = self.edit_input:GetText()
        if not self:CanSend(str) then
            return
        end

        self:SendMessage(str)
        self.edit_input:SetText("")
    end
    UIbtn.MakeBtn(btn_send, "chat_send", ClickBtnSend)

    local function ShieldPlayer()
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                MessageInfo.ShowMsgNormal("mail_get_privy_shield_success")
            end
        end
        Network.Send_A("player@addBlackList", {playerId_black = self.other_info.playerId}, Recv)
    end
    UIbtn.MakeBtn(btn_shield, "chat_shield", ShieldPlayer)
end

function MailPrivyChat:CanSend(str)
    str = str or ""

    local can = true
    if "" == str then
        MessageInfo.ShowMsgError(string.format(wolf.TranslateMgr:GetInstance():GetText("mail_chat_content")))
        can = false
    elseif #(Utils.DisposeUtf8String(str)) >= 200 then
        MessageInfo.ShowMsgError(string.format(wolf.TranslateMgr:GetInstance():GetText("mail_word_upper")))
        can = false
    end

    return can
end

function MailPrivyChat:Start(targetId)
    if not self.ui or self.ui:IsVisible() then return end

    local function RefreshUI(owner, other, list)
        self.owner_info = owner
        self.other_info = other
        self.mail_list = list
        self:UpdateUI()
        self.ui:Show()
        self.modal = Utils.AddModal(self.ui, 200)
    end
    MailMgr.GetPrivyMailContent(targetId, RefreshUI)
end

function MailPrivyChat:Over()
    if not self.ui or not self.ui:IsVisible() then return end

    if self.sendmail then
        Network.Remove_B(self.sendmail)
        self.sendmail = nil
    end
    DownloadMgr.DeleteAllDownload("MailPrivyChat")
    self.ui:Hide()
    Utils.RemoveModal(self.modal, true)
    self.modal = nil
    self.ui = nil
end

function MailPrivyChat:SendMessage(info)
    local name = self.other_info.playerName
    local msg = {targetName = name, content = info}

    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- 发送成功
            -- 测试用 要等待服务器返回后数据更新
            local time = os.date("%y-%m-%d %H:%M", os.time())
            local data = {mailMode = 1, content = recv_data.data.content, mailTime = os.time()}
            self:AppendMessage(data)
        else
            local err_data = recv_data.data
            MessageInfo.ShowMsgError("" .. err_data.msg)
        end
    end
    local function Timeout()
        MessageInfo.ShowMsgError(string.format(wolf.TranslateMgr:GetInstance():GetText("mail_privy_send_fail")))
    end
    self.sendmail = Network.Send_B("sendPrivateMailByName", msg, Recv, Timeout)
end

function MailPrivyChat:UpdateUI()
    self.lbl_title:SetTextStr(string.format(Utils.GetString("mail_chat_with"), self.other_info.playerName))
    self:UpdateMailList()
end

function MailPrivyChat:UpdateMailList()
    self.page_msg:ClearPage()
    for _, v in ipairs(self.mail_list) do
        self:AppendMessage(v)
    end
end

function MailPrivyChat:CreateChatItem(data)
    local node = nil
    local mode = data.mailMode
    if mode == MailMgr.MAIL_CHAT_SELF then
        node = wolf.UnitUIMgr:CreateUITemplate("mail_chat_mine")
    else
        node = wolf.UnitUIMgr:CreateUITemplate("mail_chat_others")
    end
end

function MailPrivyChat:AppendMessage(data)
    if not self.ui or not self.ui:IsVisible() then return end

    local node = nil
    local node_height = 0
    local mode = data.mailMode -- 私信模式
    if MailMgr.MAIL_CHAT_SELF == mode then
        node = wolf.UnitUIMgr:CreateUITemplate("panel_mail_chat_mine")
        local avatar = wolf.UnitUIMgr:GetUINode(node, "common_hero_72")
        UIicon.SetItem(avatar, UIicon.MailPrivAvatar(self.owner_info))
        DownloadMgr.AddDownloadPic("MailPrivyChat", self.owner_info.playerPic, avatar, 0)
        local str = Utils.GenerateHtmlStr({data.content, "new_xuanshang", 20})
        local rich_text = UIHelper.CreateRichText(str, 650)
        local rich_text_size = rich_text:GetSize()
        if rich_text_size.y > 90 then
            UIHelper.SetUISize(node, nil, rich_text_size.y+10)
            avatar:SetLocalDeltaPos(cc.p(0, rich_text_size.y-90))
            rich_text:SetLocalPos(cc.p(95, 10))
        else
            rich_text:SetLocalPos(cc.p(85+10, (90-rich_text_size.y)/2))
        end
        rich_text:SetLocalPos(cc.p(790-72-rich_text_size.x-30, (90-rich_text_size.y)/2))
        node:AddChild(rich_text)
    else
        node = wolf.UnitUIMgr:CreateUITemplate("panel_mail_chat_other")
        local avatar = wolf.UnitUIMgr:GetUINode(node, "common_hero_72")
        UIicon.SetItem(avatar, UIicon.MailPrivAvatar(self.other_info))
        DownloadMgr.AddDownloadPic("MailPrivyChat", self.other_info.playerPic, avatar, 1)
        local str = Utils.GenerateHtmlStr({data.content, "new_xuanshang", 20})
        local rich_text = UIHelper.CreateRichText(str, 650)
        local rich_text_size = rich_text:GetSize()
        if rich_text_size.y > 90 then
            UIHelper.SetUISize(node, nil, rich_text_size.y+10)
            avatar:SetLocalDeltaPos(cc.p(0, rich_text_size.y-90))
            rich_text:SetLocalPos(cc.p(95, 10))
        else
            rich_text:SetLocalPos(cc.p(85+10, (90-rich_text_size.y)/2))
        end
        node:AddChild(rich_text)
    end

    self.page_msg:AddPage(node)
    self.page_msg:SetCurScroll(self.page_msg:GetScrollLength())
    --
    self:JudgeSensitiveWord(data.content)
end

function MailPrivyChat:JudgeSensitiveWord(content)
    local bRet = false
    for _, word in ipairs(self.sensitiveLib) do
        local str = Utils.GetString(word)
        if nil ~= string.find(content, str) then
            bRet = true
            break
        end
    end
    if bRet then
        local rich_text = wolf.UnitUIMgr:CreateUITemplate("panel_mail_chat_warn", true)
        self.page_msg:AddPage(rich_text)
        self.page_msg:SetCurScroll(self.page_msg:GetScrollLength())
    end
end

return MailPrivyChat
