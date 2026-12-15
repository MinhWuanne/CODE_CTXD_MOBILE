local CongratulateView = class("CongratulateView")

function CongratulateView:ctor(ui)
    self.ui = ui

    self.requestID = nil
    self.blessVid = nil
    self.currIdx = nil
    self.info = nil

    self.box_rank      = wolf.UnitUIMgr:GetUINode(self.ui, "box_rank")
    self.box_reward    = wolf.UnitUIMgr:GetUINode(self.ui, "box_reward")
    self.panel_soldier = wolf.UnitUIMgr:GetUINode(self.ui, "panel_soldier")
    self.panel_tab     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
    self.panel_chat    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_chat")
    self.panel_reward  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_reward")
    self.edit          = wolf.UnitUIMgr:GetUINode(self.panel_chat, "edit")
    self.btn_confirm   = wolf.UnitUIMgr:GetUINode(self.panel_reward, "btn_confirm")
    self.img_recv      = wolf.UnitUIMgr:GetUINode(self.panel_reward, "img_recv")
    self.btn_send      = wolf.UnitUIMgr:GetUINode(self.panel_chat, "btn_send")
    self.panel_barrage = wolf.UnitUIMgr:GetUINode(self.ui, "panel_barrage")
    self.btn_left      = wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
    self.btn_right     = wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")
    self.img_shield    = wolf.UnitUIMgr:GetUINode(self.ui, "img_shield")
    self.switch        = wolf.UnitUIMgr:GetUINode(self.ui, "img_shield/switch")

    self.img_shield:Hide()
    wolf.UnitUIMgr:GetUINode(self.ui, "lbl_shield"):Hide()

    self.tabs, self.tab_items, self.page = UITab.MakeTabHor(self.panel_tab, 386, {"congratulate_rank_info_3", "congratulate_rank_info_4"}, nil, 190)
    UnLockMgr.AddTabEventLua(self.tabs, {-1, -1}, function(event)
        self:SwitchTabs(event)
    end, UnLockMgr.RT)

    self.box_rank:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
        self:SetRankBoxItem(evt)
    end)
    self.box_rank:AddEventLua(Evt.Evt_Core_UI_Box_Item_Hide, function(evt)
        self:HideBoxItem(evt)
    end)
    self.box_reward:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
        self:SetRewardBoxItem(evt)
    end)

    UIbtn.MakeBtn(self.btn_confirm, "congratulate_reward_info_2", function()
        self:RecvRewark(self.blessVid)
    end)
    UIbtn.MakeBtn(self.btn_send, "congratulate_reward_info_4", function()

        if not ProductLine.enableSendMsg then
            MessageInfo.ShowMsgError("SendMsgTips1")
            return
        end

        local content = self.edit:GetText()
        if content == "" then
            MessageInfo.ShowMsgError("congratulate_barrage_info_3")
        else
            self:SendBarrage(self.blessVid, content)
        end
    end)
    self.btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:SwitchDir("LEFT")
    end)
    self.btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:SwitchDir("RIGHT")
    end)
    -- 初始化弹幕对象
    self.shotMsg = require("src.app.common.message.ShotMessage").new(self.panel_barrage, 160, 10, 1)
    self.shotMsg:SetLoop(-1)
    self.shotMsg:SetOverlapping(false)
    --
    self.switch:AddEventLua(Evt.Evt_Core_UI_SwitchButton_0, function ()
        -- CongratulateMgr.SchieldStatus = 0
        -- self.shotMsg:ShieldDiffNation(false)
        CongratulateMgr.SetShieldStatus(self.blessVid, 0)
    end)
    self.switch:AddEventLua(Evt.Evt_Core_UI_SwitchButton_1, function ()
        -- CongratulateMgr.SchieldStatus = 1
        -- self.shotMsg:ShieldDiffNation(true)
        CongratulateMgr.SetShieldStatus(self.blessVid, 1)
    end)
    --
    self.ui:Hide()
end

function CongratulateView:Start(vid)
    self:RequestInfo(vid)
    --
    AppUser.AddPush("push@chat", "CongratulateView", function(pushData) self:PushFunc(pushData) end)
end

function CongratulateView:Over()
    self.shotMsg:StopShot()
    AppUser.RemovePush("push@chat", "CongratulateView")
    CongratulateMgr.LeaveChatChannel(self.info.channelName)
    self.shotMsg = nil
    --
    DownloadMgr.DeleteAllDownload("CongratulateView")
    DoEvent.RemoveEvent(Evt.Evt_Congratulate_Info, self.requestID)
end

function CongratulateView:RequestInfo(vid)
    local function RefreshUI(info)
        if not info then
            print("--- server error ---")
        else
            self.blessVid = vid
            self.currIdx = CongratulateMgr.congratulateListCtrl:GetIdxByID(self.blessVid)
            self.maxCnt = CongratulateMgr.congratulateListCtrl:GetListMaxCnt()
            self.info = info
            self:UpdateUI()
            self.ui:Show()
            --
            CongratulateMgr.JoinChatChannel(self.info.channelName, function()
                self:GetBarrageInfo(self.blessVid)
            end)
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_Congratulate_Info, RefreshUI, vid)
end

function CongratulateView:UpdateUI()
    self:UpdateHeroInfo()
    self:UpdateReward()
    self.tabs:InitTab(0)
    --
    self.img_shield:SetVisible(self.info.barrageSwitch~=nil)
    if nil ~= self.info.barrageSwitch then        
        self.switch:SetStatus(self.info.barrageSwitch==false and 0 or 1)
    end
    wolf.UnitUIMgr:GetUINode(self.panel_chat, "lbl_tip"):SetTextStr(string.format(Utils.GetString("congratulate_barrage_info_1"), self.info.gainNum))
    wolf.UnitUIMgr:GetUINode(self.ui, "lbl_shield"):SetVisible(self.info.barrageSwitch~=nil)
    self.btn_left:SetUIState(self.currIdx > 1)
    self.btn_right:SetUIState(self.currIdx < self.maxCnt)
end

function CongratulateView:UpdateHeroInfo()
    local lbl_name   = wolf.UnitUIMgr:GetUINode(self.panel_soldier, "lbl_name")
    local img_hero   = wolf.UnitUIMgr:GetUINode(self.panel_soldier, "img_hero")
    local rich_title = wolf.UnitUIMgr:GetUINode(self.panel_soldier, "rich_title")
    local rich_talk  = wolf.UnitUIMgr:GetUINode(self.panel_soldier, "talk/rich_talk")
    --
    local blessedPlayerInfo = self.info.blessedPlayerInfo
    lbl_name:SetTextStr(blessedPlayerInfo.heroName)
    Utils.SetHeroFrameAction(img_hero, blessedPlayerInfo.heroPic)
    rich_title:SetTextStr(string.format(Utils.GetString("congratulate_soldier_info_1"), blessedPlayerInfo.name, blessedPlayerInfo.heroName))
    rich_title:GetRichText():GetCustomElementAt(0):SetNode(Utils.GetNationAlias(nil, self.info.blessedPlayerInfo.forceId, alias))
    rich_title:GetRichText():Format()
    rich_talk:SetTextStr(string.format(Utils.GetString("congratulate_soldier_info_2"), blessedPlayerInfo.heroName))
end

function CongratulateView:UpdateReward()
    local rich_double = wolf.UnitUIMgr:GetUINode(self.panel_reward, "rich_double")
    local lbl_double  = wolf.UnitUIMgr:GetUINode(self.panel_reward, "lbl_double")
    local lbl_num     = wolf.UnitUIMgr:GetUINode(self.panel_reward, "icon_reward/lbl_num")
    local icon_reward = wolf.UnitUIMgr:GetUINode(self.panel_reward, "icon_reward/icon_reward")
    local lbl_rank    = wolf.UnitUIMgr:GetUINode(self.panel_reward, "lbl_rank")
    --
    rich_double:SetTextStr(string.format(Utils.GetString("congratulate_reward_info_3"), Utils.GetString(Utils.GetAreaName2(self.info.blessedPlayerInfo.forceId))))
    lbl_double:SetVisible(self.info.blessedPlayerInfo.forceId == PlayerData.force)
    lbl_rank:SetTextStr(string.format(Utils.GetString("world_task_tjxr_ranking"), self.info.myRank))
    if self.info.blessedPlayerInfo.forceId == PlayerData.force then
        local reward = clone(self.info.myRankReward)
        reward.num = reward.num*2
        lbl_num:SetTextStr(reward.num)
        lbl_num:SetTextTemplate("new_green2")
        UIicon.SetItem(icon_reward, UIicon.BagItemInfo(reward))
    else
        lbl_num:SetTextTemplate("new_number")
        lbl_num:SetTextStr(self.info.myRankReward.num)
        UIicon.SetItem(icon_reward, UIicon.BagItemInfo(self.info.myRankReward))
    end
    --
    if CongratulateMgr.congratulateListCtrl:GetRewardStatusByID(self.blessVid) then
        self.img_recv:Show()
        self.btn_confirm:Hide()
    else
        self.img_recv:Hide()
        self.btn_confirm:Show()
    end
end

function CongratulateView:SwitchTabs(event)
    local index = event:GetData_int()
    self.box_rank:SetVisible(0==index)
    self.box_reward:SetVisible(1==index)
    if 0 == index then
        self.box_rank:SetItemNum(20)--#self.info.rankInfo)
    else
        self.box_reward:SetItemNum(#self.info.rankReward)
    end
end

function CongratulateView:SetRankBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local lbl_nation = wolf.UnitUIMgr:GetUINode(ui, "lbl_nation")
    local lbl_player = wolf.UnitUIMgr:GetUINode(ui, "lbl_player")
    local lbl_rank   = wolf.UnitUIMgr:GetUINode(ui, "lbl_rank")
    local img_rank   = wolf.UnitUIMgr:GetUINode(ui, "img_rank")
    local img_nation = wolf.UnitUIMgr:GetUINode(ui, "img_nation")
    local lbl_name   = wolf.UnitUIMgr:GetUINode(ui, "player/lbl_name")
    local icon       = wolf.UnitUIMgr:GetUINode(ui, "player/icon")

    local data = self.info.rankInfo[index]
    if not data then
        lbl_nation:SetVisible(true)
        lbl_player:SetVisible(true)
        img_nation:SetVisible(false)
        icon:SetVisible(false)
        lbl_rank:SetVisible(index > 3)
        img_rank:SetVisible(index <= 3)
        if index > 3 then
            lbl_rank:SetTextStr(index)
        else
            img_rank:SetImageInfo("icon_paihang_"..index)
        end
        lbl_name:SetTextStr("")
    else
        lbl_nation:SetVisible(false)
        lbl_player:SetVisible(false)
        img_nation:SetVisible(true)
        icon:SetVisible(true)
        lbl_name:SetTextStr(data.name)
        Utils.GetNationAlias(img_nation, data.forceId, alias)
        lbl_rank:SetVisible(data.rank > 3)
        img_rank:SetVisible(data.rank <= 3)
        if data.rank > 3 then
            lbl_rank:SetTextStr(data.rank)
        else
            img_rank:SetImageInfo("icon_paihang_"..data.rank)
        end
        UIicon.SetItem(icon, UIicon.HeroChapterAvatar(data))
        DownloadMgr.AddDownloadPic("CongratulateView", data.pic, icon, index)
    end
end

function CongratulateView:HideBoxItem(event)
    local index = event:GetData_int() + 1
    DownloadMgr.DeleteDownloadPic("CongratulateView", index)
end

function CongratulateView:SetRewardBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local reward = wolf.UnitUIMgr:GetUINode(ui, "reward")
    local lbl_rank   = wolf.UnitUIMgr:GetUINode(ui, "lbl_rank")
    local img_rank   = wolf.UnitUIMgr:GetUINode(ui, "img_rank")

    local data = self.info.rankReward[index]
    UIicon.SetItem(reward, UIicon.ItemDataWithTips(data.reward))
    lbl_rank:SetVisible(data.rank > 3)
    img_rank:SetVisible(data.rank <= 3)
    if data.rank > 3 then        
        local preRank = self.info.rankReward[index-1].rank
        if data.rank - preRank > 1 then
            lbl_rank:SetTextStr(preRank+1 .. "-" .. data.rank)
        else
            lbl_rank:SetTextStr(data.rank)
        end
    else
        img_rank:SetImageInfo("icon_paihang_"..data.rank)
    end
end

function CongratulateView:SwitchDir(dir)
    local idx = self.currIdx
    if "LEFT" == dir then
        if idx > 1 then
            idx = idx - 1
        end
    elseif "RIGHT" == dir then
        if idx < self.maxCnt then
            idx = idx + 1
        end
    end
    if self.currIdx ~= idx then
        self.currIdx = idx
        CongratulateMgr.LeaveChatChannel(self.info.channelName)
        local info = CongratulateMgr.congratulateListCtrl:GetInfoByIdx(self.currIdx)
        if info.isDoBless then
            self:RequestInfo(info.vid)
        else
            CongratulateMgr.DoBless(info.vid, function()
                self:RequestInfo(info.vid)
            end)
        end
    end
end

function CongratulateView:RecvRewark(vid)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local reward = clone(self.info.myRankReward)
            if self.info.blessedPlayerInfo.forceId == PlayerData.force then
                reward.num = reward.num*2
            end
            Utils.ShowRewards({reward})
            CongratulateMgr.congratulateListCtrl:SetRewardStatusByID(vid)
            self:UpdateReward()
        else
        end
    end
    Network.Send_A("bless@receiveReward", {blessVid = vid}, Recv)
end

function CongratulateView:SendBarrage(vid, content)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.edit:SetText("")
        else
        end
    end
    Network.Send_A("bless@sendBarrage ", {blessVid = vid, content = content}, Recv)
end

function CongratulateView:GetBarrageInfo(vid)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.shotMsg:StopShot()
            local tMsg = self:FormatShotDatas(recv_data.data.messages)
            self.shotMsg:SetShotDatas(tMsg)
            -- self.shotMsg:ShieldDiffNation(CongratulateMgr.SchieldStatus==1)
            self.shotMsg:StartShot()
        else
        end
    end
    Network.Send_A("bless@getBarrageInfo", {blessVid = vid}, Recv)
end

function CongratulateView:PushFunc(pushData)
    if pushData.data.chatType == ChatChannelType.NATIONTASKSHOT then
        local data = {}
        data.name = pushData.data.from.name
        data.content = pushData.data.content
        data.forceId = pushData.data.from.forceId
        self.shotMsg:AddShotData(data)
        -- self.shotMsg:ShieldDiffNation(CongratulateMgr.SchieldStatus==1)
    end
end

function CongratulateView:FormatShotDatas(messages)
    local tMsg = {}
    if messages then
        for i=1, #messages do
            local message = messages[i]
            local data = {}
            data.name = message.from.name
            data.content = message.content
            data.forceId = message.from.forceId
            tMsg[#tMsg + 1] = data
        end
    end
    return tMsg
end

return CongratulateView