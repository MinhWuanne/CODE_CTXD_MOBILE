local ChapterView = class("ChapterView")

function ChapterView:ctor(ui)
	self.ui = ui
	self.chapter_type = ChapterMgr.Constant.ChapterType_Zhuxian
	self.section	  = ChapterMgr.Constant.Section_NONE
	self.level		  = nil

    self.first_zhuxian_page = true
    self.first_elite_page = true

    self.timer = nil
    self.sectionInfoID = nil

    self.first_init_chapter = true -- 用于控制翻页音效（第一次进入时不播放）

	self.panel_bottom 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_bottom")
	self.zhuxian_page	= wolf.UnitUIMgr:GetUINode(self.ui, "zhuxian_page")
	self.elite_page 	= wolf.UnitUIMgr:GetUINode(self.ui, "elite_page")
	self.btn_left 		= wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
	self.btn_right 		= wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")
    self.panel_token    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_token")
    self.img_open       = wolf.UnitUIMgr:GetUINode(self.ui, "img_open")

	self.bar			= wolf.UnitUIMgr:GetUINode(self.panel_bottom, "bar")
	self.lbl_star_num   = wolf.UnitUIMgr:GetUINode(self.panel_bottom, "lbl_num")
	self.panel_chest 	= wolf.UnitUIMgr:GetUINode(self.panel_bottom, "panel_chest")
	self.panel_star 	= wolf.UnitUIMgr:GetUINode(self.panel_bottom, "panel_star")
	self.panel_star_num = wolf.UnitUIMgr:GetUINode(self.panel_bottom, "panel_star_num")
    self.btn_add_token  = wolf.UnitUIMgr:GetUINode(self.panel_token, "btn_add")

	self.btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:_OnPageLeft() end)
	self.btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:_OnPageRight() end)
    self.btn_add_token:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:_OnTokenAdded() end)

    self.zhuxian_page:AddEventLua(Evt.Evt_Core_UI_Box_Page_Active, function(evt_data) 
        self:OnPageScrollActiveZhuxian(evt_data)
    end)
    self.zhuxian_page:AddEventLua(Evt.Evt_Core_UI_Box_Page_Show, function(evt_data) 
        if self.first_zhuxian_page then return end
        self:OnPageScrollShowZhuxian(evt_data)
    end)
    self.elite_page:AddEventLua(Evt.Evt_Core_UI_Box_Page_Active, function(evt_data) 
        self:OnPageScrollActiveElite(evt_data)
    end)
    self.elite_page:AddEventLua(Evt.Evt_Core_UI_Box_Page_Show, function(evt_data) 
        if self.first_elite_page then return end
        self:OnPageScrollShowElite(evt_data)
    end)
end

function ChapterView:Start(chapter_type, section, level)
	self.chapter_type, self.section, self.level = chapter_type, section, level
    self.chapter_type = self.chapter_type or ChapterMgr.Constant.ChapterType_Zhuxian
    self.section = self.section or ChapterMgr.Constant.Section_Default

	self:_OnInitChapterPage(chapter_type)
    self:_OnInitToken(chapter_type)

    self:GetChapterSectionInfo(chapter_type, self.section)
end

function ChapterView:Over()
    if self.timer then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
        self.timer = nil
    end
    DoEvent.RemoveEvent(Evt.Evt_Chapter_Section_Info, self.sectionInfoID)
end

function ChapterView:_OnPageLeft()	
    local _CommonPage = self:_GetChapterPage(self.chapter_type)
    local curPage = _CommonPage:GetCurPage()
    _CommonPage:SetCurPage(curPage-1, false)
end

function ChapterView:_OnPageRight()
    local _CommonPage = self:_GetChapterPage(self.chapter_type)
    local curPage = _CommonPage:GetCurPage()
    local chapter_data = ChapterMgr.ChapterSectionCtrl:GetSectionData(self.chapter_type, curPage+1)
    if not chapter_data.canEnterNext then
        MessageInfo.ShowMsgError(chapter_data.cannotEnterNextReason)
    else
        _CommonPage:SetCurPage(curPage+1, false)
    end
end

function ChapterView:_GetChapterPage(chapter_type)
    if chapter_type == ChapterMgr.Constant.ChapterType_Elite then
        return self.elite_page
    else
    	return self.zhuxian_page
    end
end

function ChapterView:_OnInitCommonArrow(section, canEnterNext)
    self.btn_left:SetVisible(section~=1)
    -- self.btn_right:SetVisible(canEnterNext==true)
end

function ChapterView:_OnInitChapterPage(chapter_type)
	self.zhuxian_page:SetVisible(chapter_type == ChapterMgr.Constant.ChapterType_Zhuxian)
	self.elite_page:SetVisible(chapter_type == ChapterMgr.Constant.ChapterType_Elite)
end

-- 购买令牌
function ChapterView:_OnTokenAdded()
    ChapterMgr.BuyVitalityCostInfo(function(num) self:_SetTokenNum(num) end)
end

-- 初始化挑战令牌
function ChapterView:_OnInitToken(chapter_type)
    self.panel_token:SetVisible(ChapterMgr.Constant.ChapterType_Zhuxian ~= chapter_type)
    if ChapterMgr.Constant.ChapterType_Elite == chapter_type then
        ChapterMgr.GetPlayerVitalityInfo(function(num) self:_SetTokenNum(num) end)
    end
end

function ChapterView:_SetTokenNum(num)
    wolf.UnitUIMgr:GetUINode(self.panel_token, "lbl_num"):SetTextStr(num or 0)
end

-- 获取副本章节地图
function ChapterView:_InitChapterNodeByData(section_info)
	local nodeChapter = wolf.UnitUIMgr:CreateUITemplate("fb_section")
	-- self:_RefreshChapterNodeByData(nodeChapter, section_info)
	return nodeChapter
end

function ChapterView:_SetAttStageAction(chapter_type, section, index, levelData, nodePhoto, callback)
    local pass_cnt = ChapterMgr.ChapterSectionCtrl:GetPassStageNum(chapter_type, section) -- 已通过的关卡数量
    local nodeRoot = wolf.UnitUIMgr:GetUINode(nodePhoto, "root")
    local nodeDialog = self.fb_dialog-- wolf.UnitUIMgr:GetUINode(nodeRoot, "fb_dialog")
    local img_action = wolf.UnitUIMgr:GetUINode(nodeRoot, "img_action")
    if index == pass_cnt + 1 then
        local function LevelActive()
            nodePhoto:UIActive()
            -- photo 加个上下摆动
            DoAction.RunAction(nodeRoot, DoActionConfig.treasure_icon_move)
            -- dialog
            nodeDialog:Hide()
            nodeDialog:PlayShow()
            local function OnHideOver()
                nodeDialog:PlayShow()
            end
            local function OnShowOver()
                nodeDialog:PlayHide()
            end
            nodeDialog:AddEventLua(Evt.Evt_Core_UI_Show_Over, OnShowOver)
            nodeDialog:AddEventLua(Evt.Evt_Core_UI_Hide_Over, OnHideOver)
        end
        if levelData.firstShow == true then
            nodePhoto:UIForbid()
            nodeDialog:Hide()
            local index = 1
            local _tPos = ChapterConfig.GetChapterRoutePosByLevel(chapter_type, section, levelData.level-1)
            local pageNode = self:_GetChapterPage(chapter_type):GetCurPageControl()
            local commonRoutesNode = wolf.UnitUIMgr:GetUINode(pageNode, "element/routes") -- 路径节点
            local function DelayTime()
                if index > #_tPos then
                    local function OnShowOver()
                        LevelActive()
                        if callback then
                            callback()
                        end
                    end
                    UIHelper.RunImageAction(img_action, OnShowOver)
                    levelData.firstShow = false
                    if self.timer then
                        wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
                        self.timer = nil
                    end
                    return
                end
                local rn = commonRoutesNode:GetChildByName(levelData.level-1 .. "_" .. index)                
                rn:SetLocalAlpha(255)
                -- rn:SetImageInfo("fuben_lujing_1")
                index = index + 1
            end
            -- DelayTime()
            self.timer = wolf.TimerMgr:GetInstance():CreateTimer(DelayTime, ChapterMgr.DelayTime, false)
        else
            LevelActive()
            if callback then
                callback()
            end
        end
    else
        nodePhoto:UIForbid()
        -- nodeDialog:Hide()
        if callback then
            callback()
        end
    end    
end


-- 获取对话框（单例）
function ChapterView:_GetChapterDialog(chapter_type, dialogue, isLeft, parent)
    if not self.fb_dialog then
        self.fb_dialog = wolf.UnitUIMgr:CreateUITemplate("fb_dialog")
    end
    wolf.UnitUIMgr:GetUINode(self.fb_dialog, "dialog"):SetTextStr(dialogue or "")
    wolf.UnitUIMgr:GetUINode(self.fb_dialog, "right"):SetVisible(isLeft)
    wolf.UnitUIMgr:GetUINode(self.fb_dialog, "left"):SetVisible(not isLeft)
    if isLeft then
        if ChapterMgr.Constant.ChapterType_Zhuxian == chapter_type then
            self.fb_dialog:SetLocalPos(cc.p(-213, 21))
        else
            self.fb_dialog:SetLocalPos(cc.p(-208, 64))
        end
    else
        if ChapterMgr.Constant.ChapterType_Zhuxian == chapter_type then
            self.fb_dialog:SetLocalPos(cc.p(75, 21))
        else
            self.fb_dialog:SetLocalPos(cc.p(200, 64))
        end
    end
    parent:AddChild(self.fb_dialog)

    return self.fb_dialog
end

-- 初始化主线副本据点
function ChapterView:_InitChapterZhuxianStage(chapter_type, section, index, levelData, isLeft)
    local nodePhoto  = wolf.UnitUIMgr:CreateUITemplate("panel_chapter_stage")
    local nodeRoot   = wolf.UnitUIMgr:GetUINode(nodePhoto, "root")
    local img_pt     = wolf.UnitUIMgr:GetUINode(nodePhoto, "img_pt")
    local hero_icon  = wolf.UnitUIMgr:GetUINode(nodeRoot, "hero_icon")
    local panel_top  = wolf.UnitUIMgr:GetUINode(nodeRoot, "panel_top")
    local panel_star = wolf.UnitUIMgr:GetUINode(panel_top, "panel_star")
    local img_jt	 = wolf.UnitUIMgr:GetUINode(panel_top, "img_jt")
    local name_bg    = wolf.UnitUIMgr:GetUINode(panel_top, "img_name_bg")
    -- local fb_dialog  = wolf.UnitUIMgr:GetUINode(nodeRoot, "fb_dialog")
    -- local lbl_dialog = wolf.UnitUIMgr:GetUINode(fb_dialog, "dialog")

    -- 通关数
    local pass_cnt = ChapterMgr.ChapterSectionCtrl:GetPassStageNum(chapter_type, section)

    wolf.UnitUIMgr:GetUINode(name_bg, "lbl_name"):SetTextStr(levelData.name)
	if levelData.hasPass then
		img_jt:SetImageInfo("fuben_zhuxian_wujiang_jiantou1")
        img_pt:SetImageInfo("fuben_lujing_wujiang_1")
        -- fb_dialog:Hide()
        Utils.ShowStarEx(panel_star, levelData.star or 0, false)
	else
		img_jt:SetImageInfo("fuben_zhuxian_wujiang_jiantou2")
        img_pt:SetImageInfo("fuben_lujing_wujiang_2")
        -- 对当前可以攻打的据点播动作
        if index == pass_cnt + 1 then
            self:_GetChapterDialog(chapter_type, levelData.dialogue, isLeft, nodeRoot)
        end
        self:_SetAttStageAction(chapter_type, section, index, levelData, nodePhoto, function()
            Utils.ShowStarEx(panel_star, levelData.star, false)
        end)
	end

    -- Utils.ShowStarEx(panel_star, levelData.star, false)

	local btn_top = UIicon.GetNodeUserInBtnTopEx(hero_icon, false)
	if panel_top then
	    local icon_frame = wolf.UnitUIMgr:GetUINode(nodeRoot, "panel_top/img_frame")
	    local catelog = levelData.catelog
	    icon_frame:SetVisible(1~=catelog)
	    if 2 == catelog then
	    	icon_frame:SetImageInfo("fuben_zhuxian_wujiang_yin")
		elseif 3 == catelog then
	    	icon_frame:SetImageInfo("fuben_zhuxian_wujiang_jin")
		end
		btn_top:AddChild(panel_top)
		panel_top:SetNodeName("stage_top")
	end

    -- 给按钮添加事件
    local function OnBtnLevel()
        if not levelData.hasPass and index > pass_cnt + 1 then
            MessageInfo.ShowMsgError("chapter_stage_not_open")
        else            
            if levelData.star >= 3 then
                local msg_data = Common.DialogBox_Str2("chapter_star_full_continue")
                PageMgr.OpenView("src.app.common.view.UIDialogBox", 
                    Common.Pack("message_box_title", msg_data, nil, nil, function()
                        PageMgr.CloseView()
                        Utils.Delay(function() ChapterMgr.ShowLevelView(chapter_type, section, levelData.level) end, 0.25)
                    end))
            else
                ChapterMgr.ShowLevelView(chapter_type, section, levelData.level)
            end
        end
        print(levelData)
        ChapterMgr.last_data = levelData
        ChapterMgr.last_data.chapter_type = chapter_type
    end
	UIicon.SetItem(hero_icon, UIicon.HeroChapterAvatar(levelData), OnBtnLevel)
	return nodePhoto
end

function ChapterView:_InitChapterEliteStage(chapter_type, section, index, levelData, isLeft)
    local nodePhoto  = wolf.UnitUIMgr:CreateUITemplate("panel_elite_stage")
    local nodeRoot   = wolf.UnitUIMgr:GetUINode(nodePhoto, "root")
    local img_pt     = wolf.UnitUIMgr:GetUINode(nodePhoto, "img_pt")
    -- local fb_dialog  = wolf.UnitUIMgr:GetUINode(nodeRoot, "fb_dialog")
    -- local lbl_dialog = wolf.UnitUIMgr:GetUINode(fb_dialog, "dialog")
    local btn        = wolf.UnitUIMgr:GetUINode(nodeRoot, "btn")
    local panel_star = wolf.UnitUIMgr:GetUINode(btn, "panel_star")
    local lbl_name   = wolf.UnitUIMgr:GetUINode(btn, "img_name_bg/lbl_name")
    local img_hero   = wolf.UnitUIMgr:GetUINode(btn, "clip/img_hero")
    local img_frame  = wolf.UnitUIMgr:GetUINode(btn, "img_frame")
    local img_jt     = wolf.UnitUIMgr:GetUINode(btn, "img_jt")

    local pass_cnt = ChapterMgr.ChapterSectionCtrl:GetPassStageNum(chapter_type, section)

    img_hero:SetImageInfo(levelData.pic)

    lbl_name:SetTextStr(levelData.name)
    if levelData.hasPass then
        img_jt:SetImageInfo("fuben_zhuxian_wujiang_jiantou1")
        img_pt:SetImageInfo("fuben_lujing_wujiang_1")
        -- fb_dialog:Hide()
        Utils.ShowStarEx(panel_star, levelData.star or 0, false)
    else
        img_jt:SetImageInfo("fuben_zhuxian_wujiang_jiantou2")
        img_pt:SetImageInfo("fuben_lujing_wujiang_2")
        -- 对当前可以攻打的据点播动作        
        if index == pass_cnt + 1 then
            self:_GetChapterDialog(chapter_type, levelData.dialogue, isLeft, nodeRoot)
        end
        self:_SetAttStageAction(chapter_type, section, index, levelData, nodePhoto, function()
            Utils.ShowStarEx(panel_star, levelData.star or 0, false)
        end)
    end

    -- Utils.ShowStarEx(panel_star, levelData.star or 0, false)

    -- 给按钮添加事件
    local function OnBtnLevel()
        if not levelData.hasPass and index > pass_cnt + 1 then
            MessageInfo.ShowMsgError("chapter_stage_not_open")
        else
            ChapterMgr.ShowLevelView(chapter_type, section, levelData.level, function(num)
                self:_SetTokenNum(num)
            end)
        end
        print(levelData)
        ChapterMgr.last_data = levelData
        ChapterMgr.last_data.chapter_type = chapter_type
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OnBtnLevel)
    return nodePhoto
end

function ChapterView:_InitChapterStage(chapter_type, section, index, levelData, stage_data, parent)
    local nodeLevel = display.newNode()
    parent:AddChild(nodeLevel)
    nodeLevel:SetNodeName("stage" .. index)
    nodeLevel:SetLocalPos(stage_data[1])

    local nodePhoto = nil
    if ChapterMgr.Constant.ChapterType_Zhuxian == chapter_type then
        nodePhoto = self:_InitChapterZhuxianStage(chapter_type, section, index, levelData, stage_data[2])
    else
        nodePhoto = self:_InitChapterEliteStage(chapter_type, section, index, levelData, stage_data[2])
    end
    nodeLevel:AddChild(nodePhoto)
    nodePhoto:SetNodeName("stageNode")
end

function ChapterView:_InitChapterChest(chapter_type, section, levelData, chest_pos, parent)
    if levelData.hasChest == true then
        local chestNode = wolf.UnitUIMgr:CreateUITemplate("fb_chest")
        chestNode:SetLocalPos(chest_pos)
        parent:AddChild(chestNode)
        local chestPic = wolf.UnitUIMgr:GetUINode(chestNode, "chest")
        if levelData.hasGetChest == true then 
            chestPic:SetIndex(0)
        else
            chestPic:SetIndex(1)
            if levelData.hasPass == true then
                chestPic:Hide()
                chestPic:PlayShow()
                local function OnShowOver()
                    chestPic:Hide()
                    chestPic:PlayShow()
                end
                chestPic:AddEventLua(Evt.Evt_Core_UI_Show_Over, OnShowOver)
            end
        end
        local chestBtn = wolf.UnitUIMgr:GetUINode(chestNode, "btn")
        local function OnBtnChest()
            local str = string.format(wolf.TranslateMgr:GetInstance():GetText("chapter_chest_pass_get"), levelData.name)
            local list = {}
            for _, v in pairs(levelData.chestRewardList) do
                table.insert(list, UIicon.SacrificeRwdData(v))
            end
            local function Callback()
                chestPic:SetIndex(0)
                chestPic:RemoveEventLua(Evt.Evt_Core_UI_Show_Over)
            end
            ChapterMgr.GetChest(chapter_type, section, levelData, list, Callback)
        end
        chestBtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OnBtnChest)
    end
end

function ChapterView:_InitChapterRoute(hasPass, parent, _tRoute_pos, level)
    if not _tRoute_pos then return end
    for k, pos in ipairs(_tRoute_pos) do
        local pt = wolf.UnitUIMgr:CreateUITemplate("chapter_route_pt")
        if hasPass then
            pt:SetLocalAlpha(255)
            -- pt:SetImageInfo("fuben_lujing_1")
        else
            pt:SetLocalAlpha(128)
            -- pt:SetImageInfo("fuben_lujing_2")
        end
        pt:SetLocalPos(pos)
        parent:AddChild(pt)
        pt:SetNodeName(level .. "_" .. k)
    end
end

function ChapterView:_RefreshChapterNodeByData(nodeChapter, data)
    local commonSectionbg   = wolf.UnitUIMgr:GetUINode(nodeChapter, "bg")
    local commonSectionName = wolf.UnitUIMgr:GetUINode(nodeChapter, "bg/name")
    commonSectionName:SetTextStr(data.name)
    local commonLevelsNode = wolf.UnitUIMgr:GetUINode(nodeChapter, "element/levels")
    local commonChestsNode = wolf.UnitUIMgr:GetUINode(nodeChapter, "element/chests")
    local commonRoutesNode = wolf.UnitUIMgr:GetUINode(nodeChapter, "element/routes")
    -- commonLevelsNode:ClearChild()
    -- commonChestsNode:ClearChild()
    -- commonRoutesNode:ClearChild()

    local bg = ChapterConfig.GetChapterMap(data.type, data.section)
    commonSectionbg:SetImageFileInfo("Data/Art/UI_new/bg_fuben.module")
    commonSectionbg:SetImageInfo("bg_fuben_1")

    -- 从配置文件获得坐标
    local levels_data = ChapterConfig.GetChapterStagePos(data.type, data.section)
    local chests_data = ChapterConfig.GetChapterChestPos(data.type, data.section)
    local routes_data  = ChapterConfig.GetChapterRoutePos(data.type, data.section)

    local index = 1 -- 标示宝箱
    local hasFirstShow, pass_cnt = ChapterMgr.ChapterSectionCtrl:IsNewFirstStageOpen(data.type, data.section)
    for i = 1, #data.levelList do        
        -- photo
        local levelData = data.levelList[i]
        -- 配置做动画
        if hasFirstShow and i == pass_cnt then
            self:_InitChapterRoute(false, commonRoutesNode, routes_data[i], levelData.level)
        else
            self:_InitChapterRoute(levelData.hasPass, commonRoutesNode, routes_data[i], levelData.level)
        end

        self:_InitChapterStage(data.type, data.section, i, levelData, levels_data[i], commonLevelsNode)
        -- chest
        if levelData.hasChest then
            self:_InitChapterChest(data.type, data.section, levelData, chests_data[index], commonChestsNode)
            index = index + 1
        end

        if levelData.firstShow and pass_cnt == 0 and data.section ~= 1 then
            UIHelper.RunImageAction(self.img_open)
        end
    end
    -- 将当前可攻打的据点重置层级
    if pass_cnt < #data.levelList then
        commonLevelsNode:AddChild(commonLevelsNode:GetChildByName("stage" .. pass_cnt+1))
    end
end

function ChapterView:GetChapterStageNode(idx)
    local _commonPage = self:_GetChapterPage(self.chapter_type)
    local nodeChapter = _commonPage:GetPageControl(self.section-1)
    local commonLevelsNode = wolf.UnitUIMgr:GetUINode(nodeChapter, "element/levels")
    local stageP = commonLevelsNode:GetChildByName("stage" .. idx)
    local stage = stageP:GetChildByName("stageNode")
    local btn = nil
    if ChapterMgr.Constant.ChapterType_Zhuxian == self.chapter_type then
        btn = wolf.UnitUIMgr:GetUINode(stage, "root/hero_icon/item/common_hero/btn")
    else
        btn = wolf.UnitUIMgr:GetUINode(stage, "root/btn")
    end
    return btn
end

function ChapterView:GetChapterSectionInfo(chapter_type, section)
    local function RefreshUI(cur_section)
        if not cur_section then
            PageMgr.SetMgrStartArags(ChapterMgr.__cname, Common.Pack(ChapterMgr.Constant.ChapterType_Zhuxian, section, self.level))
            return
        end
        local section_info = ChapterMgr.ChapterSectionCtrl:GetSectionData(chapter_type, cur_section)
        if section == 0 then
            self.section = cur_section
            section = cur_section
        end

        self:_OnInitChapterPage(chapter_type)
        
        local first_init = false
        if chapter_type == ChapterMgr.Constant.ChapterType_Elite then
            first_init = self.first_elite_page
        elseif chapter_type == ChapterMgr.Constant.ChapterType_Zhuxian then
            first_init = self.first_zhuxian_page
        end

        local _commonPage = self:_GetChapterPage(chapter_type)
        if first_init then
            for i = 1, cur_section do
                _commonPage:AddPage(1334)
            end
            _commonPage:SetCurPage(section-1)
            if chapter_type == ChapterMgr.Constant.ChapterType_Elite then
                self.first_elite_page = false
            elseif chapter_type == ChapterMgr.Constant.ChapterType_Zhuxian then
                self.first_zhuxian_page = false
            end
            self:MakePage(chapter_type, section)
            self:MakePage(chapter_type, section-1)
            self:MakePage(chapter_type, section+1)
            self.first_init_chapter = false
            GuideMgr.CheckShow()
        else
            self:MakePage(chapter_type, section)
            self:MakePage(chapter_type, section-1)
            self:MakePage(chapter_type, section+1)
        end

        self.ui:Show()
    end
    self.sectionInfoID = DoEvent.RequestEvent(Evt.Evt_Chapter_Section_Info, RefreshUI, {type = chapter_type, section = section})
end

function ChapterView:MakePage(chapter_type, section, isRefresh)
    local index = ChapterMgr.ChapterSectionCtrl:FindChapter(chapter_type, section)
    if 0 ~= ChapterMgr.ChapterSectionCtrl:FindChapter(chapter_type, section) then
        local _commonPage = self:_GetChapterPage(chapter_type)
        local section_info = ChapterMgr.ChapterSectionCtrl:GetSectionData(chapter_type, section)
        local pageNode = _commonPage:GetPageControl(section-1)
        if not pageNode then
            if section > self.section then
                _commonPage:AddPage(1334)                
            end
            local chapterNode = self:_InitChapterNodeByData(section_info)
            _commonPage:SetPage(section-1, chapterNode)
            self:_RefreshChapterNodeByData(chapterNode, section_info)
        else
            if isRefresh then
                self:_RefreshChapterNodeByData(pageNode, section_info)
            end
        end
    end
end

function ChapterView:RefreshChestStar(chapter_type, section)
    local total_star, max_star = ChapterMgr.ChapterSectionCtrl:GetSectionStarCount(chapter_type, section)
    local starReward = ChapterMgr.ChapterSectionCtrl:GetStarReward(chapter_type, section)
    
    self.bar:SetPercentage(total_star/max_star, true)

    local step = max_star / 3
    local num = math.floor(total_star/step)
    for i = 1, 3 do
        self.panel_star_num:GetChildByName(i):SetTextStr(step*i)
        local child = self.panel_chest:GetChildByName(i)
        local chest = wolf.UnitUIMgr:GetUINode(child, "chest")
        local btn = wolf.UnitUIMgr:GetUINode(child, "btn")
        chest:SetIndex(1)
        chest:BreakPlay()
        chest:RemoveEventLua(Evt.Evt_Core_UI_Show_Over)
        if i <= num then
            if starReward[i].claimed then
                chest:SetIndex(0)
            else
                chest:Hide()
                chest:PlayShow()
                local function OnShowOver()
                    chest:Hide()
                    chest:PlayShow()
                end
                chest:AddEventLua(Evt.Evt_Core_UI_Show_Over, OnShowOver)
            end
        end

        local function OnBtnChest()
            local str = string.format(Utils.GetString("chapter_chest_star_get"), i*step)
            local list = {}
            for _, v in pairs(starReward[i].reward) do
                table.insert(list, UIicon.SacrificeRwdData(v))
            end
            if i*step > total_star then
                PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(list, RewardsState.unavailable, "mission_reward_chest", str, DialogSign.none))
            else
                if starReward[i].claimed then
                    PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(list, RewardsState.received, "mission_reward_chest", str, DialogSign.none))
                else
                    local function GetStarChest()
                        local function Recv(evt_data)
                            local recv_data = Network.RecvEvt(evt_data)
                            if UserDefine.MsgRecvOK == recv_data.state then
                                Utils.ShowRewards(starReward[i].reward)
                                starReward[i].claimed = true
                                chest:SetIndex(0)
                                chest:RemoveEventLua(Evt.Evt_Core_UI_Show_Over)
                            end
                        end
                        Network.Send_A("getPlayerDungeonsChest", {type =chapter_type, section = section, star = i*step}, Recv)
                    end
                    GetStarChest()
                    -- PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(list, RewardsState.available, "mission_reward_chest", str, DialogSign.none, GetStarChest))
                end
            end
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OnBtnChest)
    end

    self.lbl_star_num:SetTextStr(total_star .. '/' .. max_star)
end

function ChapterView:OnPageScrollActiveZhuxian(evt_data)
    local _type = ChapterMgr.Constant.ChapterType_Zhuxian
    local page = evt_data:GetData_int()
    -- 刷新当前页面的arrow
    local index = ChapterMgr.ChapterSectionCtrl:FindChapter(_type, page + 1)
    if index ~= 0 then
        local data = ChapterMgr.ChapterSectionCtrl:GetSectionData(_type, page + 1)
        self:_OnInitCommonArrow(data.section, data.canEnterNext)
        self:RefreshChestStar(_type, data.section)
    end
    if not self.first_init_chapter then
        AudioMgr.PlaySound(AudioMgr.UISound.Scroll)
        PageMgr.SetMgrStartArags("ChapterMgr",Common.Pack(_type, page+1))
    end
end

function ChapterView:OnPageScrollActiveElite(evt_data)
    local _type = ChapterMgr.Constant.ChapterType_Elite
    local page = evt_data:GetData_int()
    -- 刷新当前页面的arrow
    local index =  ChapterMgr.ChapterSectionCtrl:FindChapter(_type, page + 1)
    if index ~= 0 then
        local data = ChapterMgr.ChapterSectionCtrl:GetSectionData(_type, page + 1)
        self:_OnInitCommonArrow(data.section, data.canEnterNext)
        self:RefreshChestStar(_type, data.section)
    end
    if not self.first_init_chapter then
        AudioMgr.PlaySound(AudioMgr.UISound.Scroll)
        PageMgr.SetMgrStartArags("ChapterMgr",Common.Pack(_type, page+1))
    end
end

function ChapterView:OnPageScrollShowZhuxian(evt_data)
    local page = evt_data:GetData_int()
    -- section = page +1, remember this 
    self:GetChapterSectionInfo(ChapterMgr.Constant.ChapterType_Zhuxian, page+1)
end

function ChapterView:OnPageScrollShowElite(evt_data)
    local page = evt_data:GetData_int()
    -- section = page +1, remember this 
    self:GetChapterSectionInfo(ChapterMgr.Constant.ChapterType_Elite, page+1)
end

return ChapterView