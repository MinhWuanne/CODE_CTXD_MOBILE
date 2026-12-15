local RanklistView = class("RanklistView",require("src.app.common.view.UIDialogNew"))

function RanklistView:ctor()
    self.super.ctor(self, DialogType.tishi)

    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/ranklist.layout", true)
    wolf.UnitUIMgr:GetInstance():HideUI(self.ui)
    local layout = wolf.UnitUIMgr:GetUINode(self.ui,"rank")
    self.box = wolf.UnitUIMgr:GetUINode(layout,"panel_content/feat_rank/clip/box")

    self.clearTimeLabel = wolf.UnitUIMgr:GetUINode(layout,"panel_content/feat_rank/title_1/bg_title/time")

    -- wolf.UnitUIMgr:GetUINode(dialog,"down/icon"):Hide()
    --liebiao_new_paihang_bg_2
    -- local bg = wolf.UnitUIMgr:GetUINode(self.top_item,"bg/img_1")
    -- bg:SetImageInfo("liebiao_new_paihang_bg2")
end

function RanklistView:Start(  )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui,"rank")
    local panel_content = wolf.UnitUIMgr:GetUINode(layout,"panel_content")
    self.super.Start(self, panel_content, true, true, nil, false, false)
    self:SetTitle("feat_rank")
end

function RanklistView:Over()
    DownloadMgr.DeleteAllDownload("UIRank")
    self.super.Over(self)
end

function RanklistView:OnHideOver(  )
    print("RoleInfoMainView:OnHideOver")
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

--[[
--   Recv  
+state [1]
+data+self+honor [0]
     |    +playerLv [99]
     |    +rewardList
     |    +rank [0]
     |    +playerName [丹徒梅仓]
     +rankList
     +clearLeftMilsec [45743091]  

]]
function RanklistView:Show( data )
    local clearLeftMilsec = data.clearLeftMilsec
    self:SetClearTime(clearLeftMilsec)

    local top_data = RanklistMgr.TransformRankData( data.self ,true )
    -- local top_info = {ui = self.top_item, data = top_data}
    -- self:ShowItem(nil,nil,top_info)
    UIRank.InitUI(self.box, 480, #data.rankList, RanklistMgr.GetDatasByIdx, "kindom_battle_rank_info_9", "kindom_battle_dialogbox_info_20", "feat_gongxun", "kindom_battle_rank_info_12", nil, nil, nil, top_data)
    -- local ranklist = data.rankList
    -- self.box:SetItemNum(#ranklist)

    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
end

function RanklistView:SetClearTime( clearLeftMilsec )
    local totalMinute = clearLeftMilsec / (1000*60)
    local minute = string.format("%d", totalMinute % 60)
    local hour = string.format("%d", totalMinute / 60)
    print("hour: " .. hour .. ", minute: " .. minute)
    self.clearTimeLabel:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("feat_rank_clear_tip"),hour,minute))
end

return RanklistView