local BoundlessDungeonRank = class("BoundlessDungeonRank",require("src.app.common.view.UIDialogNew"))

function BoundlessDungeonRank:ctor(root)
    self.root = root
    self.box = wolf.UnitUIMgr:GetUINode(self.root,"rank")
    self.super.ctor(self,DialogType.tishi)
end

function BoundlessDungeonRank:Start()
    self.super.Start(self, self.root, "boundless_dungeon_rank_title", nil, nil, false, nil)
    PlayerRankMgr.ShowRankInOtherMgr(5,self)
end

function BoundlessDungeonRank:Over()
    --
    self.super.Over(self)
    self.root:Hide()
    PlayerRankMgr.RemoveDelegateAndOverMgr( )
end

function BoundlessDungeonRank:Show( data )
    -- local clearLeftMilsec = data.clearLeftMilsec
    -- self:SetClearTime(clearLeftMilsec)
    local top_data = data.self
    self:SetRankNum(#data,top_data)
end

function BoundlessDungeonRank:SetRankNum( num, top_data, scroll )
    local titles = {"world_kfgz_pt_rank_1","emperor_rank_col2", "title_guojia" ,"boundless_dungeon_rank_chapter_title"}

    UIRank.InitUI(self.box, 450, num, PlayerRankMgr.GetDatasByIdx, titles[1], titles[2], titles[3], titles[4], nil, PlayerRankMgr.CheckDatas, nil, top_data)
    if scroll then
        local box = wolf.UnitUIMgr:GetUINode(self.box,"rank")
        box:SetCurScroll(scroll)
    end
end

function BoundlessDungeonRank:SetChangeNum( num )

end

return BoundlessDungeonRank