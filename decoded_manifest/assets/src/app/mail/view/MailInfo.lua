local MailInfo = class("MailInfo")

function MailInfo:ctor(ui)
    self.ui = ui
    self.model = nil
    self.mail_vid = nil
    self.mail_data = {}

    self.mailInfoID = nil

    self.btn_recv       = wolf.UnitUIMgr:GetUINode(self.ui, "btn_recv")
    self.from_name      = wolf.UnitUIMgr:GetUINode(self.ui, "from_name")
    self.box_attach     = wolf.UnitUIMgr:GetUINode(self.ui, "box_attach")
    self.mail_content   = wolf.UnitUIMgr:GetUINode(self.ui, "mail_content")
    self.label_time     = wolf.UnitUIMgr:GetUINode(self.ui, "label_time")
    local btn_close = wolf.UnitUIMgr:GetUINode(self.ui, "btn_close")
    local function CloseMailInfo()
        PageMgr.CloseView()
    end
    btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, CloseMailInfo)
    UIbtn.MakeBtn(self.btn_recv, "mission_panel_bt_get", function()
        MailMgr.RecvMailAttach(self.mail_vid)
    end)

    self.box_attach:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:UpdateAttachmentList(evt) end)
end

function MailInfo:Start(mail_vid)
    if not self.ui or self.ui:IsVisible() then return end
    self.mail_vid = mail_vid

    local function RefreshUI(mail_data)
        if nil == mail_data then
            print("--- server error ---")
            PageMgr.CloseView()
        else
            self.mail_data = mail_data
            self:UpdateUI()
            self.ui:Show()
            self.modal = Utils.AddModal(self.ui, 200)
        end
    end
    self.mailInfoID = DoEvent.RequestEvent(Evt.Evt_Mail_Info, RefreshUI, mail_vid)
end

function MailInfo:Over()
    if not self.ui then return end
    self.ui:Hide()
    Utils.RemoveModal(self.modal, true)
    self.ui = nil
    self.modal = nil
    self.mail_vid = nil
    self.mail_data = {}
    DoEvent.RemoveEvent(Evt.Evt_Mail_Info, self.mailInfoID)
end

function MailInfo:UpdateUI()
    if self.mail_data.isRead then
        UIbtn.MakeBtn(self.btn_recv, "mission_reward_bt_info_1")
        UIbtn.ForbidBtn(self.btn_recv)
    else
        UIbtn.MakeBtn(self.btn_recv, "mission_panel_bt_get")
        UIbtn.ActiveBtn(self.btn_recv)
    end
    self.from_name:SetTextStr(self.mail_data.fromName)
    local time_str = Utils.TimeToGMT(tonumber(self.mail_data.expireTime)/1000)
    local texts = string.format(wolf.TranslateMgr:GetInstance():GetText("mail_expire_time"), os.date("%y-%m-%d   %H:%M", time_str))
    self.label_time:SetTextStr(texts)
    self:UpdateMailContent(self.mail_data.content)
    self.attch_list = MailMgr.mailInfoCtrl:GetMailAttachment(self.mail_vid)
    self.btn_recv:SetVisible(0 ~= #self.attch_list)
    self.box_attach:SetItemNum(#self.attch_list)
end

function MailInfo:UpdateAttachmentList(evt)
    local item = evt:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()

    local data = self.attch_list[index+1]
    if not data then return end
    if 9 == data.type then
        data.type = 9
        data.itemId = data.itemId
        data.name = data.name
        data.pic = data.heroInfo.pic
        data.quality = data.heroInfo.aptitude
        data.num = data.num
    end
    local item_data = UIicon.FogRwdData2ItemData(data)
    if not item_data.pic or #item_data.pic < 2 then
        item_data.pic = UIicon.GetPic( item_data.name )
    end
    UIicon.SetItem(ui, item_data)
end

function MailInfo:UpdateMailContent(content)
    local richtext = UIHelper.CreateRichText(Utils.GenerateHtmlStr({content, "new_ts2", 24}), 749)
    self.mail_content:ClearPage()
    self.mail_content:AddPage(richtext)
end

-- 发送请求领取附件
function MailInfo:RecvMailAttach()
    local mail_id = self.mail_data.vid
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            PageMgr.CloseView()
            self:Over()
            Utils.ShowRewards(recv_data.data.itemList)
            self:SetAttachStatus(true, true)
        end
    end
	Network.Send_A("mail@gainAttachment", {vid = mail_id}, Recv)
end

return MailInfo
