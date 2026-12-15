local BoundlessDungeonInfo = class("BoundlessDungeonInfo")

function BoundlessDungeonInfo:ctor()
    self.root = wolf.UnitUIMgr:GetUINode(BoundlessDungeonMgr.ui_layout, "Layout_info/root")
    self.root:Show()

    self.btn = wolf.UnitUIMgr:GetUINode(self.root, "frame/info/btn_challenge")
    self.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function(event)
        if self.info == nil then
            BoundlessDungeonMgr.ShowView(BoundlessDungeonViewType.View_Battle, self.chapter, self.level)
        else
            --进入战斗准备页面
            local battleArrayData = {}
            battleArrayData.battleType = BattleConstants.BattleType.BoundlessDungeonOther
            battleArrayData.type       = self.info.type
            battleArrayData.section    = self.chapter
            battleArrayData.level      = self.info.level
            battleArrayData.levelName  = self.info.name

            PageMgr.OpenMgr("BattleUIMgr", Common.Pack(battleArrayData, nil))
        end
    end)
end

function BoundlessDungeonInfo:Start(chapter, level, info)
    self.chapter = chapter
    self.level = level
    self.info = info

    if info == nil then
        BoundlessDungeonMgr.SendGetInfo(chapter, level, function()
            self:_Display()
            --
            GuideMgr.CheckShow()
        end)
    else
        self:_DisplayEx()
        --
        GuideMgr.CheckShow()
    end
end

function BoundlessDungeonInfo:Over()
    self.root:Hide()

    UICreature.Release("BoundlessDungeonInfo")
end

function BoundlessDungeonInfo:_Display()
    UITitle.SetTitleUIBack(function ( ... )
        BoundlessDungeonMgr.ShowView(BoundlessDungeonViewType.View_Level, self.chapter, self.level)
    end)

    -- 半身像
    local image_hero = wolf.UnitUIMgr:GetUINode(self.root, "panel_hero")
    local champId = HeroConfig.GetHeroInfoByPic(BoundlessDungeonMgr.DataInfo.pic)
    UICreature.Set("BoundlessDungeonInfo", image_hero, nil, champId, nil, true, nil, true)

    --奖励
    for idx = 1, 4 do
        local node_reward = wolf.UnitUIMgr:GetUINode(self.root, "frame/info/rewards/reward" .. tostring(idx))
        local info = BoundlessDungeonMgr.DataInfo.levelReward[idx]
        if info ~= nil then
            local data = UIicon.CreateItemData()
            data.id    = info.itemId
            data.type  = info.type
            data.name  = info.name
            data.num   = info.num
            data.pic   = info.pic or ""
            data.quality = info.quality or 0
            data.usename = true
            data.tip     = true
            UIicon.SetItem(node_reward, data, nil)
        else
            node_reward:Hide()
        end
    end

    --信息
    local label_des = wolf.UnitUIMgr:GetUINode(self.root, "frame/info/lbl_unlock")
    label_des:SetTextStr(BoundlessDungeonMgr.DataInfo.passLimit)

    --首过玩家
    local panel_player = wolf.UnitUIMgr:GetUINode(self.root, "panel_name")
    if BoundlessDungeonMgr.DataInfo.firstPassName ~= nil then
        panel_player:Show()
        wolf.UnitUIMgr:GetUINode(self.root, "panel_name/Label_name"):SetTextStr(BoundlessDungeonMgr.DataInfo.firstPassName)
    else
        panel_player:Hide()
    end

    --通关条件
    wolf.UnitUIMgr:GetUINode(self.root, "frame/info_ex"):Hide()
end

function BoundlessDungeonInfo:_DisplayEx()
    UITitle.SetTitleUIBack(function ( ... )
        BoundlessDungeonMgr.ShowView(BoundlessDungeonViewType.View_Level, self.chapter, self.level)
    end)

    -- 半身像
    local image_hero = wolf.UnitUIMgr:GetUINode(self.root, "panel_hero")
    local champId = HeroConfig.GetHeroInfoByPic(self.info.pic)
    UICreature.Set("BoundlessDungeonInfo", image_hero, nil, champId, nil, true, nil, true)

    --奖励
    for idx = 1, 4 do
        local node_reward = wolf.UnitUIMgr:GetUINode(self.root, "frame/info/rewards/reward" .. tostring(idx))
        local info = self.info.starRewards[1][idx]
        if info ~= nil then
            local data = UIicon.CreateItemData()
            data.id    = info.itemId
            data.type  = info.type
            data.name  = info.name
            data.num   = info.num
            data.pic   = info.pic or ""
            data.quality = info.quality or 0
            data.usename = true
            data.tip     = true
            UIicon.SetItem(node_reward, data, nil)
        else
            node_reward:Hide()
        end
    end

    --信息
    local label_des = wolf.UnitUIMgr:GetUINode(self.root, "frame/info/lbl_unlock")
    local intro = Utils.GetString("boundless_dungeon_info_other") .. Utils.GetString(self.info.name)
    label_des:SetTextStr(intro)

    --首过玩家
    wolf.UnitUIMgr:GetUINode(self.root, "panel_name"):Hide()

    --通关条件
    wolf.UnitUIMgr:GetUINode(self.root, "frame/info_ex"):Show()
    local panel_star = wolf.UnitUIMgr:GetUINode(self.root, "frame/info_ex/target")
    for idx = 0, 2 do
        if idx < self.info.star then
            wolf.UnitUIMgr:GetUINode(panel_star, "target" .. idx .. "/txt"):SetTextTemplate("new_ts2")
            wolf.UnitUIMgr:GetUINode(panel_star, "target" .. idx .. "/star"):SetImageInfo("common_xing1")
        else
            wolf.UnitUIMgr:GetUINode(panel_star, "target" .. idx .. "/txt"):SetTextTemplate("new_common2_24")
            wolf.UnitUIMgr:GetUINode(panel_star, "target" .. idx .. "/star"):SetImageInfo("common_xing2")
        end
    end
end

return BoundlessDungeonInfo