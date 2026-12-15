local ChapterStageIcon = class("ChapterStageIcon")

function ChapterStageIcon:ctor(chapter_type, section, func)
    self.chapter_type = chapter_type
    self.section      = section
    self.func         = func
    self.nodeStage    = nil
    self.fb_dialog    = nil
    self.nodeRoot     = nil
    self.img_action   = nil
    self.panel_star   = nil
    self.index        = -1

    self.pass_cnt = ChapterMgr.ChapterSectionCtrl:GetPassStageNum(self.chapter_type, self.section)

    if ChapterMgr.Constant.ChapterType_Zhuxian == self.chapter_type then
        self.nodeStage  = wolf.UnitUIMgr:CreateUITemplate("panel_chapter_stage")
        self.nodeRoot   = wolf.UnitUIMgr:GetUINode(self.nodeStage, "root")
        self.img_action = wolf.UnitUIMgr:GetUINode(self.nodeRoot, "img_action")
        self.panel_star = wolf.UnitUIMgr:GetUINode(self.nodeRoot, "panel_top/panel_star")
        self.btn        = wolf.UnitUIMgr:GetUINode(self.nodeRoot, "hero_icon/item/common_hero/btn")
    else
        self.nodeStage  = wolf.UnitUIMgr:CreateUITemplate("panel_elite_stage")
        self.nodeRoot   = wolf.UnitUIMgr:GetUINode(self.nodeStage, "root")
        self.img_action = wolf.UnitUIMgr:GetUINode(self.nodeRoot, "img_action")
        self.panel_star = wolf.UnitUIMgr:GetUINode(self.nodeRoot, "btn/panel_star")
        self.btn        = wolf.UnitUIMgr:GetUINode(self.nodeRoot, "btn")
    end
end

function ChapterStageIcon:SetItem(levelData, idx, isLeft)
    if ChapterMgr.Constant.ChapterType_Zhuxian == self.chapter_type then
        self:_InitChapterZhuxianStage(levelData, idx, isLeft)
    else
        self:_InitChapterEliteStage(levelData, idx, isLeft)
    end
end

function ChapterStageIcon:SetStageActive(star)
    local function OnShowOver()
        -- 对话框显示/消失
        self:_DialogAction()
        -- 据点变亮并且上下浮动
        self.nodeStage:UIActive()
        DoAction.RunAction(self.nodeRoot, DoActionConfig.treasure_icon_move)
        Utils.ShowStarEx(self.panel_star, star or 0, false)
    end
    UIHelper.RunImageAction(self.img_action, OnShowOver)
end

--
function ChapterStageIcon:GetStageNode()
    return self.nodeStage
end

function ChapterStageIcon:GetStageBtn()
    return self.btn
end

---------------------private---------------------

-- 初始化主线副本据点
function ChapterStageIcon:_InitChapterZhuxianStage(levelData, idx, isLeft)
    local nodeRoot   = wolf.UnitUIMgr:GetUINode(self.nodeStage, "root")
    local img_pt     = wolf.UnitUIMgr:GetUINode(self.nodeStage, "img_pt")
    local hero_icon  = wolf.UnitUIMgr:GetUINode(nodeRoot, "hero_icon")
    local panel_top  = wolf.UnitUIMgr:GetUINode(nodeRoot, "panel_top")
    local panel_star = wolf.UnitUIMgr:GetUINode(panel_top, "panel_star")
    local img_jt     = wolf.UnitUIMgr:GetUINode(panel_top, "img_jt")
    local name_bg    = wolf.UnitUIMgr:GetUINode(panel_top, "img_name_bg")

    wolf.UnitUIMgr:GetUINode(name_bg, "lbl_name"):SetTextStr(levelData.name)
    if levelData.hasPass then
        img_jt:SetImageInfo("fuben_zhuxian_wujiang_jiantou1")
        img_pt:SetImageInfo("fuben_lujing_wujiang_1")
        Utils.ShowStarEx(panel_star, levelData.star or 0, false)
    else
        img_jt:SetImageInfo("fuben_zhuxian_wujiang_jiantou2")
        img_pt:SetImageInfo("fuben_lujing_wujiang_2")
        -- 对当前可以攻打的据点播动作
        if idx == self.pass_cnt + 1 then
            self:_GetChapterDialog(levelData.dialogue, isLeft, nodeRoot)
        end
        self:_SetStageStatus(levelData, idx)
        Utils.ShowStarEx(panel_star, levelData.star or 0, false)
    end

    local btn_top = UIicon.GetNodeUserInBtnTopEx(hero_icon, false)
    if panel_top and not btn_top:GetChildByName("stage_top") then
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
        if self.func and type(self.func) == "function" then
            self.func()
        end
    end
    UIicon.SetItem(hero_icon, UIicon.HeroChapterAvatar(levelData), OnBtnLevel)
end

function ChapterStageIcon:_InitChapterEliteStage(levelData, idx, isLeft)
    local nodeRoot   = wolf.UnitUIMgr:GetUINode(self.nodeStage, "root")
    local img_pt     = wolf.UnitUIMgr:GetUINode(self.nodeStage, "img_pt")
    local btn        = wolf.UnitUIMgr:GetUINode(nodeRoot, "btn")
    local panel_star = wolf.UnitUIMgr:GetUINode(btn, "panel_star")
    local icon_frame = wolf.UnitUIMgr:GetUINode(btn, "img_frame")
    local img_jt     = wolf.UnitUIMgr:GetUINode(btn, "img_jt")

    wolf.UnitUIMgr:GetUINode(btn, "clip/img_hero"):SetImageInfo(levelData.pic)
    wolf.UnitUIMgr:GetUINode(btn, "img_name_bg/lbl_name"):SetTextStr(levelData.name)
    local unlockTech = levelData.unlockTech
    if unlockTech and (unlockTech.type == 2 or unlockTech.type == 3 or unlockTech.type == 4) then
        icon_frame:SetImageInfo("fuben_jingying_wujiang_jin_boss")
    else
        icon_frame:SetImageInfo("fuben_jingying_wujiang_jin")
    end
    img_pt:SetImageInfo(self:_GetStageRoutePt(unlockTech, levelData.hasPass))
    if levelData.hasPass then
        img_jt:SetImageInfo("fuben_zhuxian_wujiang_jiantou1")
        Utils.ShowStarEx(panel_star, levelData.star or 0, false)
    else
        img_jt:SetImageInfo("fuben_zhuxian_wujiang_jiantou2")
        -- 对当前可以攻打的据点播动作        
        if idx == self.pass_cnt + 1 then
            self:_GetChapterDialog(levelData.dialogue, isLeft, nodeRoot)
        end
        self:_SetStageStatus(levelData, idx)
        Utils.ShowStarEx(panel_star, levelData.star or 0, false)
    end
    self:_InitStageTechChest(unlockTech, levelData.hasPass)

    -- 给按钮添加事件
    local function OnBtnLevel()
        if self.func and type(self.func) == "function" then
            self.func()
        end
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OnBtnLevel)
end

-- 副本据点解锁大科技按钮
function ChapterStageIcon:_InitStageTechChest(tech_info, hasPass)
    local panel_tech = wolf.UnitUIMgr:GetUINode(self.nodeStage, "panel_tech")
    if tech_info then
        if tech_info.type == 2 or tech_info.type == 3 or tech_info.type == 4 then
            panel_tech:Show()
            local lbl_tech_name = wolf.UnitUIMgr:GetUINode(panel_tech, "lbl_tech_name")
            local btn_tech      = wolf.UnitUIMgr:GetUINode(panel_tech, "btn_tech")
            local img_chest     = wolf.UnitUIMgr:GetUINode(btn_tech, "img_chest")
            if tech_info.type == 2 then
                img_chest:SetImageInfo("fuben_baoxiang")
            else
                img_chest:SetImageInfo("fuben_keji")
            end
            lbl_tech_name:SetTextStr(tech_info.name)
            panel_tech:UIActive()
            btn_tech:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
                PageMgr.OpenMgr("TechnologyMgr", Common.Pack(tech_info.id))
            end)
        else
            panel_tech:Hide()
        end 
    else
        panel_tech:Hide()
    end
end


-- 获取对话框（单例）
function ChapterStageIcon:_GetChapterDialog(dialogue, isLeft, parent)
    if not self.fb_dialog then
        self.fb_dialog = wolf.UnitUIMgr:CreateUITemplate("fb_dialog")
    end
    wolf.UnitUIMgr:GetUINode(self.fb_dialog, "dialog"):SetTextStr(dialogue or "")
    wolf.UnitUIMgr:GetUINode(self.fb_dialog, "right"):SetVisible(isLeft)
    wolf.UnitUIMgr:GetUINode(self.fb_dialog, "left"):SetVisible(not isLeft)
    if isLeft then
        if ChapterMgr.Constant.ChapterType_Zhuxian == self.chapter_type then
            self.fb_dialog:SetLocalPos(cc.p(-213, 21))
        else
            self.fb_dialog:SetLocalPos(cc.p(-208, 64))
        end
    else
        if ChapterMgr.Constant.ChapterType_Zhuxian == self.chapter_type then
            self.fb_dialog:SetLocalPos(cc.p(75, 21))
        else
            self.fb_dialog:SetLocalPos(cc.p(200, 64))
        end
    end
    parent:AddChild(self.fb_dialog)

    return self.fb_dialog
end


-- 未通关时 当前可/不可攻打据点状态
function ChapterStageIcon:_SetStageStatus(levelData, index)
    local nodeRoot = wolf.UnitUIMgr:GetUINode(self.nodeStage, "root")
    local img_action = wolf.UnitUIMgr:GetUINode(nodeRoot, "img_action")
    if index == self.pass_cnt + 1 then -- 当前可攻打
        if levelData.firstShow then -- 当前第一次显示
            self.nodeStage:UIForbid()
            self.fb_dialog:Hide()
        else
            self.nodeStage:UIActive()
            DoAction.RunAction(nodeRoot, DoActionConfig.treasure_icon_move)
            self:_DialogAction()
        end
    else
        self.nodeStage:UIForbid()
    end
end

function ChapterStageIcon:_DialogAction()
    if self.fb_dialog then
        self.fb_dialog:Hide()
        self.fb_dialog:PlayShow()
        local function OnHideOver()
            self.fb_dialog:PlayShow()
        end
        local function OnShowOver()
            self.fb_dialog:PlayHide()
        end
        self.fb_dialog:AddEventLua(Evt.Evt_Core_UI_Show_Over, OnShowOver)
        self.fb_dialog:AddEventLua(Evt.Evt_Core_UI_Hide_Over, OnHideOver)
    end
end

-- 获取据点路径图片
function ChapterStageIcon:_GetStageRoutePt(tech_info, hasPass)
    if not tech_info then
        if hasPass then
            return "fuben_lujing_wujiang_1"
        else
            return "fuben_lujing_wujiang_2"
        end
    else
        if hasPass then
            return "fuben_lujing_keji3"
        else
            return "fuben_lujing_keji4"
        end        
    end
end


return ChapterStageIcon