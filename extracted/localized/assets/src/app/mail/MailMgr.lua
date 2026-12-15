--
MailMgr = tableEx("MailMgr",MailMgr)

--
MailMgr.SHOW_TAB = {SYSMAIL = 0, PRIVYMAIL = 1, CHARGEMAIL = 2}
MailMgr.CHAT_TARGET = {MAIL_CHAT_SELF = 1, MAIL_CHAT_OTHER = 2, MAIL_CHAT_ALL = 3}
MailMgr.MAIL_CHAT_SELF  = 1 -- 玩家对目标说
MailMgr.MAIL_CHAT_OTHER = 2 -- 目标对玩家说
MailMgr.MAIL_CHAT_ALL   = 3 -- 全国

function MailMgr.Init()
    MailMgr.hasUnreadPrivateMail = false
end

function MailMgr.Free()
    MailMgr.hasUnreadPrivateMail = false
end

function MailMgr.Alloc()
    MailMgr.layout_main = nil

    MailMgr.ui_mail = nil
    MailMgr.ui_mail_info = nil
    MailMgr.ui_privy_chat = nil

    MailMgr.mailView = nil
    MailMgr.privyChat = nil

    MailMgr.unreadMailCount = nil

    MailMgr.mailWriteCtrl = nil
    MailMgr.sysMailCtrl = nil
    MailMgr.privyMailCtrl = nil
    MailMgr.chargeMailCtrl = nil
    MailMgr.mailInfoCtrl = nil
end

function MailMgr.Start(mail_type)
    MailMgr.Alloc()

    MailMgr.layout_main = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/mail.layout", true)
    
    MailMgr.ui_mail         = wolf.UnitUIMgr:GetUINode(MailMgr.layout_main, "Layout_mail/root")
    MailMgr.ui_mail_info    = wolf.UnitUIMgr:GetUINode(MailMgr.layout_main, "Layout_mail_info/root")
    MailMgr.ui_privy_chat   = wolf.UnitUIMgr:GetUINode(MailMgr.layout_main, "Layout_privy_chat/root")

    MailMgr.ui_mail:Hide()
    MailMgr.ui_mail_info:Hide()
    MailMgr.ui_privy_chat:Hide()
    
    MailMgr.sysMailCtrl = (require "src.app.mail.ctrl.MailSysCtrl").new()
    MailMgr.sysMailCtrl:Start()
    MailMgr.privyMailCtrl = (require "src.app.mail.ctrl.MailPrivyCtrl").new()
    MailMgr.privyMailCtrl:Start()
    MailMgr.chargeMailCtrl = (require "src.app.mail.ctrl.MailChargeCtrl").new()
    MailMgr.chargeMailCtrl:Start()

    MailMgr.mailInfoCtrl = (require "src.app.mail.ctrl.MailContentCtrl").new()
    MailMgr.mailInfoCtrl:Start()

    MailMgr.ShowMailView(mail_type)
    
    local function RecvMailChange(data)
        local unreadMailCount = ValueModify.GetValue(ValueModify.type.unreadMailCount)
        local curunreadCnt, _ = MailMgr.sysMailCtrl:GetSysMailCnt()
        if curunreadCnt >= unreadMailCount then return end
        MailMgr.sysMailCtrl:ResetMailList()
        local function Callback(mail_type)
            if nil == mail_type then
                print("--- server error ---")
            else
                if MailMgr.mailView:GetCurMailType() == MailMgr.SHOW_TAB.SYSMAIL then
                    MailMgr.mailView:UpdateUI(MailMgr.SHOW_TAB.SYSMAIL)
                end
            end
        end
        DoEvent.RequestEvent(Evt.Evt_SysMails_List, Callback)   
    end
    MailMgr.unreadMailCount = ValueModify.AddEventListen(ValueModify.type.unreadMailCount, RecvMailChange)
end

function MailMgr.Over()
    MailMgr.is_ready = false

    --
    if MailMgr.mailView then
        MailMgr.mailView:Over()
    end
    if MailMgr.privyChat then
        MailMgr.privyChat:Over()
    end
    if MailMgr.mailInfo then
        MailMgr.mailInfo:Over()
    end
    if MailMgr.sysMailCtrl then
        MailMgr.sysMailCtrl:Over()
        MailMgr.privyMailCtrl:Over()
        MailMgr.chargeMailCtrl:Over()
        MailMgr.mailInfoCtrl:Over()
    end

    --
    if MailMgr.layout_main then
        wolf.UnitUIMgr:GetInstance():RemoveUI(MailMgr.layout_main)
    end
    --
    ValueModify.RemoveEventListen(ValueModify.type.unreadMailCount, MailMgr.unreadMailCount)

    MailMgr.Alloc()
end

function MailMgr.OverUI()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/mail.layout")
end

function MailMgr.ShowMailView(mail_type)
    MailMgr.mailView = (require "src.app.mail.view.MailView").new(MailMgr.ui_mail)
    MailMgr.mailView:Start(mail_type)

    UITitle.SetTitle("MailMgr", "mail.layout", 2, "title_youjian")
end

function MailMgr.ShowMailContent(mail_vid)
    PageMgr.OpenView("src.app.mail.view.MailInfo", Common.Pack(mail_vid), Common.Pack(MailMgr.ui_mail_info))
end

function MailMgr.ShowPrivyMailContent(targetId)
    PageMgr.OpenView("src.app.mail.view.MailPrivyChat", Common.Pack(targetId), Common.Pack(MailMgr.ui_privy_chat))
end


-- 领取附件
function MailMgr.RecvMailAttach(mail_vid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            MailMgr.sysMailCtrl:SetMailReadFlag(mail_vid)
            MailMgr.mailInfoCtrl:SetMailReadFlag(mail_vid)
            MailMgr.mailView:UpdateUI(MailMgr.SHOW_TAB.SYSMAIL)

            PageMgr.CloseView()

            local rewards = {}
            for _, info in pairs(recv_data.data.itemList) do
                table.insert(rewards, info)
            end
            Utils.ShowRewards(rewards)

            if callback then
                callback()
            end
        end
    end
    Network.Send_A("mail@gainAttachment", {vid = mail_vid}, Recv)
end

function MailMgr.GetAllAttachment(callback)
    local function GetContent(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            MailMgr.sysMailCtrl:SetAllMailReadFlag()
            MailMgr.mailInfoCtrl:SetAllMailReadFlag()
            MailMgr.mailView:UpdateUI(MailMgr.SHOW_TAB.SYSMAIL)

            local rewards = recv_data.data.itemList or {}
            if #rewards ~= 0 then
                Utils.ShowRewards(rewards)
            end

            if callback then
                callback()
            end
        end
    end
    Network.Send_A("mail@getAllMailAttachment", {}, GetContent)    
end

----------------------------私信列表 ----------------------------

function MailMgr.GetPrivyMailList(callfunc)
    local function Recv(evt_data)
        local mail_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == mail_data.state then
            local curPrivyMailCount = mail_data.data.mailNum -- 当前私信数量
            local privyMailList = mail_data.data.targetList

            local unReadCount = 0
            for _, v in pairs(privyMailList) do
                if not v.hasRead then
                    unReadCount = unReadCount + 1
                end
            end
                     
            table.sort(privyMailList, function(a, b) return not a.hasRead and b.hasRead end)

            MailMgr.privy_mail_list = privyMailList
            MailMgr.MAIL_COUNT_PRIVY = curPrivyMailCount
            MailMgr.UNREAD_COUNT_PRIVY = unReadCount

            if callfunc then
                callfunc(MailMgr.MAIL_PRIVY_TAB)
            end
        end
    end
    local function Timeout()
        MessageInfo.ShowMsgError(string.format(wolf.TranslateMgr:GetInstance():GetText("mail_get_privy_fail")))
    end
    Network.Send_B("getRecentPrivateMail", {}, Recv, Timeout)
end

-- 请求私信内容
function MailMgr.GetPrivyMailContent(id, callback)
    local function GetContent(evt_data)
        local mail_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == mail_data.state then
            local owner_info = mail_data.data.self
            local other_info = mail_data.data.target
            local mail_info_list = mail_data.data.mailList

            local function Select_sort(t)
                 for i=1, #t - 1 do
                      local min = i
                      for j=i+1, #t do
                           if t[j].mailTime < t[min].mailTime  then
                                min = j
                           end
                      end
                      if min ~= i then
                           t[min], t[i] = t[i], t[min]
                      end
                 end
            end
            Select_sort(mail_info_list)

            if callback then
                callback(owner_info, other_info, mail_info_list)
            end
        end
    end
    Network.Send_A("getPrivateMail", {targetId = id}, GetContent)
end

function MailMgr.CanSendToAll(callback)
    local function Recv(evt)
        local evt_data = Network.RecvEvt(evt)
        local canSend = false
        if UserDefine.MsgRecvOK == evt_data.state then
            canSend = true
            if callback then
                callback(canSend)
            end
        end
    end
    Network.Send_A("mail@canSendAllMail", {}, Recv)
end

function MailMgr.RecvPrivateMailChange(data)
    if PageMgr.IsViewOpened("MailPrivyChat") then
        local page = PageMgr.GetCurPage()
        page:AppendMessage(data)
    elseif PageMgr.IsMgrOpened("MailMgr") then
        MailMgr.privyMailCtrl:ResetMailList()
        local function Callback(mail_type)
            if nil == mail_type then
                print("--- server error ---")
            else
                if MailMgr.mailView:GetCurMailType() == MailMgr.SHOW_TAB.PRIVYMAIL then
                    MailMgr.mailView:UpdateUI(MailMgr.SHOW_TAB.PRIVYMAIL)
                else
                    MailMgr.mailView:SetTabRp()
                end
            end
        end
        DoEvent.RequestEvent(Evt.Evt_PriyMails_List, Callback)
    end
end

function MailMgr.RecvPrivyUnReadChange(data)
    MailMgr.hasUnreadPrivateMail = data.hasUnreadPrivateMail
    if PageMgr.IsMgrOpened("MailMgr") then
        if MailMgr.mailView then
            MailMgr.mailView:SetRpVisibleByIdx(MailMgr.SHOW_TAB.PRIVYMAIL, data.hasUnreadPrivateMail)
        end
    end
    ChatWidgetMini.RefreshMailUnRead()
end
