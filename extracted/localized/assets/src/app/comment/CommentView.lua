
local CommentView = class("CommentView")
local path = "Data/Art/Layout/comment_invate.layout"

function CommentView:ctor()
    self.url = nil
    if not ProductLine.UseMainland then
        if ConstantConfig.buildChannel == "211" then
            self.url = "https://play.google.com/store/apps/details?id=com.efun.krqq.google"
        elseif ConstantConfig.buildChannel == "212" then
            self.url = "https://itunes.apple.com/kr/app/id1273958987"
        elseif ConstantConfig.buildChannel == "213" then
            self.url = "http://onesto.re/0000718991"
        elseif ConstantConfig.buildChannel == "214" then
            self.url = "https://play.google.com/store/apps/details?id=com.efun.krqq.google3"
        elseif ConstantConfig.buildChannel == "311" then
            self.url = "https://play.google.com/store/apps/details?id=com.sixwaves.threekingsjp"
        elseif ConstantConfig.buildChannel == "312" then
            self.url = "https://itunes.apple.com/jp/app/id1274927746"
        elseif ConstantConfig.buildChannel == "511" then
            self.url = "https://play.google.com/store/apps/details?id=com.efun.qq.id"
        elseif ConstantConfig.buildChannel == "512" then--ios
            self.url = "https://itunes.apple.com/id/app/id1331395673"
        elseif ConstantConfig.buildChannel == "611" then
            self.url = "https://play.google.com/store/apps/details?id=com.efun.qq.sm"
        elseif ConstantConfig.buildChannel == "612" then--ios
            self.url = "https://itunes.apple.com/sg/app/id1333447541"
        end
    end
end

function CommentView:Over()
    self:_FreeNode()
end

function CommentView:Start(tp)
    self.mylyt  = wolf.UnitUIMgr:GetInstance():GetUI(path)
    self.uiview = wolf.UnitUIMgr:GetUINode(self.mylyt, "rootview") 

    --公共
    self.pnlcomm = wolf.UnitUIMgr:GetUINode(self.uiview, "common") 
    --邀请
    self.pnlivt = wolf.UnitUIMgr:GetUINode(self.uiview, "invate") 
    --奖励
    self.pnlrwd  = wolf.UnitUIMgr:GetUINode(self.uiview, "rwd") 
    --吐槽
    self.pnlchat = wolf.UnitUIMgr:GetUINode(self.uiview, "chat") 

    self.pnlchat:Hide()
    self.pnlivt:SetVisible(tp == 1)
    self.pnlrwd:SetVisible(tp == 2)

    local function ShowChat()
        self.pnlchat:Show()
        self.pnlivt:Hide()

        --关闭吐槽
        wolf.UnitUIMgr:GetUINode(self.pnlchat, "btnclose"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
            self.pnlchat:Hide()
            self.pnlivt:Show()
        end)

        --发送吐槽
        wolf.UnitUIMgr:GetUINode(self.pnlchat, "Btn_send/btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
            local function Recv(evt_data)
                local recv_data = Network.RecvEvt(evt_data)
                if UserDefine.MsgRecvOK == recv_data.state then
                    MessageInfo.ShowMsgNormal(Utils.GetString("comment_msg_11"))
                else
                    print("evaluation@complain response data error")
                end
                self.pnlchat:Hide()
                self.pnlivt:Show()
            end
            local editbox = wolf.UnitUIMgr:GetUINode(self.pnlchat, "editbox/EditBox_input")
            local content = editbox:GetText()
            if string.utf8len(content) > 100 then
                MessageInfo.ShowMsgNormal(Utils.GetString("comment_msg_13"))
                return
            end
            Network.Send_B("evaluation@complain", {content = content}, Recv)
        end)
    end

    --以后再说
    wolf.UnitUIMgr:GetUINode(self.pnlivt, "btn1"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                print("CMT:delay:"..Tab2String(recv_data))
            else
                print("evaluation@delay response data error")
            end
            PageMgr.CloseView()
        end
        Network.Send_B("evaluation@delay", {}, Recv)
    end)

    --去吐槽
    wolf.UnitUIMgr:GetUINode(self.pnlivt, "btn2"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,ShowChat)
    if ProductLine.useEfun or ProductLine.efunRPIN or ProductLine.efunXM then
        wolf.UnitUIMgr:GetUINode(self.pnlivt, "btn2"):Hide()
    end
    
    --去评价
    wolf.UnitUIMgr:GetUINode(self.pnlivt, "btn3"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
        if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform or self.url then
            local function Recv(evt_data)
                local recv_data = Network.RecvEvt(evt_data)
                if UserDefine.MsgRecvOK == recv_data.state then
                    print("CMT:evaluated:"..Tab2String(recv_data))
                    MessageInfo.ShowMsgNormal(Utils.GetString("comment_msg_12"))
                else
                    print("evaluation@delay response data error")
                end
                PageMgr.CloseView()
            end
            self:_DoJumpToAppStoreComment()
            Network.Send_B("evaluation@evaluated", {}, Recv)
        else
            MessageInfo.ShowMsgNormal(Utils.GetString("comment_msg_14"))
        end
    end)

    --去领奖
    wolf.UnitUIMgr:GetUINode(self.pnlrwd, "btn1"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            PageMgr.CloseView()
            if UserDefine.MsgRecvOK == recv_data.state then
                print("CMT:getReward:"..Tab2String(recv_data))
                Utils.ShowRewards(recv_data.data.reward)
                MissionViewMgr.CheckCommentRed()
            else
                print("evaluation@getReward response data error")
            end
        end
        Network.Send_B("evaluation@getReward", {}, Recv)
    end)
      
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            print("CMT:getRewardInfo:"..Tab2String(recv_data))
            if tp == 1 then
                local invaterwd = wolf.UnitUIMgr:GetUINode(self.pnlivt, "ivrwd/common_item_90/item/common_item")
                UIicon.SetItem(invaterwd,UIicon.CommentRwd(recv_data.data.reward[1]))
            end
            if tp == 2 then
                local invaterwd = wolf.UnitUIMgr:GetUINode(self.pnlrwd, "ivrwd/common_item_90/item/common_item")
                UIicon.SetItem(invaterwd,UIicon.CommentRwd(recv_data.data.reward[1]))
            end
        end
    end
    Network.Send_B("evaluation@getRewardInfo", {}, Recv)
end

function CommentView:_FreeNode()
    if self.mylyt ~= nil then
        wolf.UnitUIMgr:GetInstance():RemoveUI(self.mylyt)
    end
end

function CommentView:_DoJumpToAppStoreComment()
    if self.url then
        Utils.JumpToBrowser(self.url)
        return
    end
    local appId = nil
    local channelId = SdkMgr.CallGetChannelId()
    local xmlpath = wolf.Utility:GetUserSaveDirectory() .. "app_id.xml"

    local code = wolf.Downloader:ReadUrlToFile("http://qqsgmgr.bianfeng.com/frontVersion/"..ConstantConfig.buildChannel.."/app_id.xml", xmlpath)
    if 0 == code then
        local xmlParser = require("src.wolf.utility.xmlParser").new()
        local nodeRemote = xmlParser:loadFile(xmlpath)
        local sizeRemote = nodeRemote.versions:numChildren()

        for i=1, sizeRemote do
            local temNodeRemote = nil
            if 1 == sizeRemote then
                temNodeRemote = nodeRemote.versions.channel
            else
                temNodeRemote = nodeRemote.versions.channel[i]
            end
            if channelId == temNodeRemote["@ID"] then
                appId = temNodeRemote["@url"]
                break
            end
        end
    end

    if appId == nil then return end
    Utils.JumpToBrowser("http://itunes.apple.com/WebObjects/MZStore.woa/wa/viewContentsUserReviews?id="..appId.."&pageNumber=0&sortOrdering=2&type=Purple+Software&mt=8")
end

return CommentView



