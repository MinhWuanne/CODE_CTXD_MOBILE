local NChapterView = class("NChapterView")

function NChapterView:ctor(ui)
    self.ui = ui

    self.sectionInfoID = nil -- 请求网络数据ID

    self.chapter_type = ChapterMgr.Constant.ChapterType_Zhuxian
    self.section      = ChapterMgr.Constant.Section_NONE
    self.level        = ChapterMgr.Constant.Level_NONE
    self.maxSection   = 0

    self.stage_list   = {}
    self.timer        = nil
    self.first_init_chapter = true

    self.panel_bottom   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_bottom")
    self.img_open       = wolf.UnitUIMgr:GetUINode(self.ui, "img_open")
    self.zhuxian_page   = wolf.UnitUIMgr:GetUINode(self.ui, "zhuxian_page")
    self.elite_page     = wolf.UnitUIMgr:GetUINode(self.ui, "elite_page")
    self.btn_left       = wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
    self.btn_right      = wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")
    self.btn_tech       = wolf.UnitUIMgr:GetUINode(self.ui, "btn_tech")
    self.lbl_tech       = wolf.UnitUIMgr:GetUINode(self.btn_tech, "lbl_tech")

    self.bar            = wolf.UnitUIMgr:GetUINode(self.panel_bottom, "bar")
    self.lbl_star_num   = wolf.UnitUIMgr:GetUINode(self.panel_bottom, "lbl_num")
    self.panel_chest    = wolf.UnitUIMgr:GetUINode(self.panel_bottom, "panel_chest")
    self.panel_star     = wolf.UnitUIMgr:GetUINode(self.panel_bottom, "panel_star")
    self.panel_star_num = wolf.UnitUIMgr:GetUINode(self.panel_bottom, "panel_star_num")

    -- 左右翻页按钮
    self.btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:_OnPageLeft() end)
    self.btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:_OnPageRight() end)
    self.btn_tech:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        PageMgr.OpenMgr("TechnologyMgr")
    end)

    self.zhuxian_page:AddEventLua(Evt.Evt_Core_UI_Box_Page_Active, function(evt_data) 
        self:_OnPageScrollActiveZhuxian(evt_data)
    end)
    self.elite_page:AddEventLua(Evt.Evt_Core_UI_Box_Page_Active, function(evt_data) 
        self:_OnPageScrollActiveElite(evt_data)
    end)
    self.zhuxian_page:AddEventLua(Evt.Evt_Core_UI_Box_Page_Show, function(evt_data) 
        self:OnPageScrollShowZhuxian(evt_data)
    end)
    self.elite_page:AddEventLua(Evt.Evt_Core_UI_Box_Page_Show, function(evt_data) 
        self:OnPageScrollShowElite(evt_data)
    end)

    self.funid_tech_listener = ValueModify.AddEventListen(ValueModify.type.tech, function() self:_OnInitTechPt() end)
end

function NChapterView:Start(chapter_type, section, level)
    self.chapter_type = chapter_type or ChapterMgr.Constant.ChapterType_Zhuxian
    self.section      = section or ChapterMgr.Constant.Section_Default
    self.level        = level

    self:_OnInitChapterPage(self.chapter_type)

    self:GetChapterInfo(self.chapter_type, self.section)
end

function NChapterView:Over()
    if self.funid_tech_listener then
        ValueModify.RemoveEventListen(ValueModify.type.tech, self.funid_tech_listener)
        self.funid_tech_listener = nil
    end
    if self.timer then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
        self.timer = nil
    end
    DoEvent.RemoveEvent(Evt.Evt_Chapter_Section_Info, self.sectionInfoID)
end

function NChapterView:GetChapterInfo(chapter_type, section)
    local function RefreshUI(curSection)
        if not curSection then
            print("--- server error ---")
            if section and section ~= 0 then
                self.section = 0
                self:GetChapterInfo(chapter_type, 0)
                return
            end
        else
            if 0 == section then
                self.section = curSection
            end

            self.maxSection = ChapterMgr.ChapterSectionCtrl:GetMaxSection()
            for i = 0, self.maxSection-1 do
                local page  = self:_GetChapterPage(chapter_type)
                local snode = page:GetPageControl(i)
                if not snode then
                    snode = self:_CreateSectionNode(chapter_type, i+1)
                    page:AddPage(snode)
                end
            end
            self:RefreshSection(chapter_type, self.section)
            self:_OnInitTechPt()
            self:_GetChapterPage(chapter_type):SetCurPage(self.section-1)
            self:RefreshChestStar(chapter_type, self.section)
            self.first_init_chapter = false
        end
        self:_OnInitTechPt()
        self.ui:Show()
        GuideMgr.CheckShow()
    end
    self.sectionInfoID = DoEvent.RequestEvent(Evt.Evt_Chapter_Section_Info, RefreshUI, {type = chapter_type, section = section})
end

-- 更新章节节点
function NChapterView:RefreshSection(chapter_type, section)
    local data = ChapterMgr.ChapterSectionCtrl:GetSectionData(chapter_type, section)
    if not data then return end
    -- 从配置文件获得坐标
    self.levels_data = ChapterConfig.GetChapterStagePos(chapter_type, section)
    self.chests_data = ChapterConfig.GetChapterChestPos(chapter_type, section)
    self.routes_data = ChapterConfig.GetChapterRoutePos(chapter_type, section)

    self:_SetArrowShow(section, data.canEnterNext)

    local isFirstShow, pass_cnt = ChapterMgr.ChapterSectionCtrl:IsNewFirstStageOpen(data.type, data.section)

    local snode = self:_GetSectionNode(section-1)
    if not snode then return end
    local bg   = wolf.UnitUIMgr:GetUINode(snode, "bg")
    local name = wolf.UnitUIMgr:GetUINode(snode, "bg/name")
    local levelsNode = wolf.UnitUIMgr:GetUINode(snode, "element/levels")
    local routesNode = wolf.UnitUIMgr:GetUINode(snode, "element/routes")
    local chestsNode = wolf.UnitUIMgr:GetUINode(snode, "element/chests")
    name:SetTextStr(data.name)
    local chest_idx = 1
    for i = 1, #data.levelList do
        local levelData = data.levelList[i]
        if not levelData then return end
        self:_CreateStagesNode(levelData, i)
        -- 配置做动画
        if isFirstShow and i == pass_cnt then
            self:_CreateChapterRoutes(false, self.routes_data[i], levelData.level)
        else
            self:_CreateChapterRoutes(levelData.hasPass, self.routes_data[i], levelData.level)
        end
        if levelData.hasChest then
            self:_CreateChapterChest(levelData, self.chests_data[chest_idx], chest_idx)
            chest_idx = chest_idx + 1
        end
    end
    -- 第一次显示时播放动画
    if isFirstShow then
        local levelData = data.levelList[pass_cnt+1]
        self:SetRoutesMove(levelData, pass_cnt+1)
    end
    -- 将当前可攻打的据点重置层级
    if pass_cnt < #data.levelList then
        levelsNode:AddChild(levelsNode:GetChildByName("stage_" .. pass_cnt+1))
    end
end

function NChapterView:SetRoutesMove(levelData, idx)
    local index = 1
    local _tPos = ChapterConfig.GetChapterRoutePosByLevel(self.chapter_type, self.section, levelData.level-1)
    local pageNode = self:_GetSectionNode(self.section-1)
    local commonRoutesNode = wolf.UnitUIMgr:GetUINode(pageNode, "element/routes") -- 路径节点
    local function DelayTime()
        if index > #_tPos then
            local stageIcon = self:_GetStageNode(self.section, idx)
            assert(stageIcon, string.format("section : %d; index : %d", self.section, idx))
            stageIcon:SetStageActive(levelData.star)
            levelData.firstShow = false
            if self.timer then
                wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
                self.timer = nil
            end
            return
        end
        local rn = commonRoutesNode:GetChildByName(levelData.level-1 .. "_" .. index)
        if rn then           
            rn:SetLocalAlpha(255)
        else
            print("SetRoutesMove --------------->" .. levelData.level-1 .. ' ' .. index)
        end
        index = index + 1
    end
    self.timer = wolf.TimerMgr:GetInstance():CreateTimer(DelayTime, ChapterMgr.DelayTime, false)
end

function NChapterView:RefreshChestStar(chapter_type, section)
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
            end
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OnBtnChest)
    end

    self.lbl_star_num:SetTextStr(total_star .. '/' .. max_star)
end

----------------------------------------private------------------------------------------

function NChapterView:_OnPageLeft()
    local page = self:_GetChapterPage(self.chapter_type)
    local curPage = page:GetCurPage()
    page:SetCurPage(curPage-1, false)
end

function NChapterView:_OnPageRight()
    local page = self:_GetChapterPage(self.chapter_type)
    local curPage = page:GetCurPage()
    local chapter_data = ChapterMgr.ChapterSectionCtrl:GetSectionData(self.chapter_type, curPage+1)
    if not chapter_data or not chapter_data.canEnterNext then
        if chapter_data and chapter_data.cannotEnterNextReason then
            MessageInfo.ShowMsgError(chapter_data.cannotEnterNextReason)
        end
    else
        page:SetCurPage(curPage+1, false)
    end
end

-- 副本副本章节地图
function NChapterView:_CreateSectionNode(chapter_type, section)
    local snode = wolf.UnitUIMgr:CreateUITemplate("fb_section")
    return snode
end

-- 创建章节据点
function NChapterView:_CreateStagesNode(levelData, idx)
    local snode = self:_GetSectionNode(self.section-1)
    if not snode then return end
    local levelsNode = wolf.UnitUIMgr:GetUINode(snode, "element/levels")
    local stageNode = levelsNode:GetChildByName("stage_" .. idx)
    local pass_cnt = ChapterMgr.ChapterSectionCtrl:GetPassStageNum(self.chapter_type, self.section)
    if not stageNode then
        local function OnBtnLevel()
            if not levelData.hasPass and idx > pass_cnt + 1 then
                MessageInfo.ShowMsgError("chapter_stage_not_open")
            else            
                if levelData.star >= 3 then
                    local msg_data = Common.DialogBox_Str2("chapter_star_full_continue")
                    PageMgr.OpenView("src.app.common.view.UIDialogBox", 
                        Common.Pack("message_box_title", msg_data, nil, nil, function()
                            PageMgr.CloseView()
                            Utils.Delay(function()
                                ChapterMgr.ShowStageInfoView(self.chapter_type, self.section, levelData.level)
                            end, 0.25)
                        end))
                else
                    if ChapterMgr.Constant.ChapterType_Zhuxian == self.chapter_type then
                        ChapterMgr.ShowLevelView(self.chapter_type, self.section, levelData.level)
                    else
                        ChapterMgr.ShowStageInfoView(self.chapter_type, self.section, levelData.level)
                    end
                end
            end
            ChapterMgr.last_data = levelData
            ChapterMgr.last_data.chapter_type = chapter_type
        end
        local stageIcon = require("src.app.chapter.view.ChapterStageIcon").new(self.chapter_type, self.section, OnBtnLevel)
        stageIcon:SetItem(levelData, idx, self.levels_data[idx][2])
        levelsNode:AddChild(stageIcon:GetStageNode())
        stageIcon:GetStageNode():SetLocalPos(self.levels_data[idx][1])
        stageIcon:GetStageNode():SetNodeName("stage_" .. idx)
        self.stage_list[self.section.."_"..idx] = stageIcon
    end
end

function NChapterView:_CreateChapterRoutes(hasPass, _tRoute_pos, level)
    local snode = self:_GetSectionNode(self.section-1)
    if not snode then return end
    local routesNode = wolf.UnitUIMgr:GetUINode(snode, "element/routes")
    if not _tRoute_pos then return end
    for k, pos in ipairs(_tRoute_pos) do
        local pt = routesNode:GetChildByName(level .. "_" .. k)
        if not pt then
            pt = wolf.UnitUIMgr:CreateUITemplate("chapter_route_pt")
            if hasPass then
                pt:SetLocalAlpha(255)
            else
                pt:SetLocalAlpha(128)
            end
            pt:SetLocalPos(pos)
            routesNode:AddChild(pt)
            pt:SetNodeName(level .. "_" .. k)
        end
    end
end

function NChapterView:_CreateChapterChest(levelData, chest_pos, idx)
    local snode = self:_GetSectionNode(self.section-1)
    if not snode then return end
    local chestsNode = wolf.UnitUIMgr:GetUINode(snode, "element/chests")
    local fb_chest = chestsNode:GetChildByName(self.section .. "_" .. idx)
    if not fb_chest then
        fb_chest = wolf.UnitUIMgr:CreateUITemplate("fb_chest")
        fb_chest:SetLocalPos(chest_pos)
        chestsNode:AddChild(fb_chest)
        fb_chest:SetNodeName(self.section .. "_" .. idx)
        local chestPic = wolf.UnitUIMgr:GetUINode(fb_chest, "chest")
        if levelData.hasGetChest then 
            chestPic:SetIndex(0)
        else
            chestPic:SetIndex(1)
            if levelData.hasPass then
                chestPic:Hide()
                chestPic:PlayShow()
                local function OnShowOver()
                    chestPic:Hide()
                    chestPic:PlayShow()
                end
                chestPic:AddEventLua(Evt.Evt_Core_UI_Show_Over, OnShowOver)
            end
        end
        local chestBtn = wolf.UnitUIMgr:GetUINode(fb_chest, "btn")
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
            ChapterMgr.GetChest(self.chapter_type, self.section, levelData, list, Callback)
        end
        chestBtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OnBtnChest)
    end
end

-- 获取指定章节node
function NChapterView:_GetSectionNode(pidx)
    local page = self:_GetChapterPage(self.chapter_type)
    pidx = pidx or page:GetCurPage()
    if pidx < 0 or page:GetPageNum() < pidx+1 then return end
    return page:GetPageControl(pidx)
end

-- 获取page
function NChapterView:_GetChapterPage(chapter_type)
    if chapter_type == ChapterMgr.Constant.ChapterType_Elite then
        return self.elite_page
    else
        return self.zhuxian_page
    end
end

-- 获取据点node
function NChapterView:_GetStageNode(section, idx)
    return self.stage_list[section .. "_" .. idx]
end

-- 设置显示page
function NChapterView:_OnInitChapterPage(chapter_type)
    self.zhuxian_page:SetVisible(chapter_type == ChapterMgr.Constant.ChapterType_Zhuxian)
    self.elite_page:SetVisible(chapter_type == ChapterMgr.Constant.ChapterType_Elite)
end

function NChapterView:_OnInitTechPt()
    self.btn_tech:SetVisible(self.chapter_type == ChapterMgr.Constant.ChapterType_Elite)
    if self.chapter_type == ChapterMgr.Constant.ChapterType_Elite then
        self.lbl_tech:SetTextStr(ValueModify.GetValue(ValueModify.type.tech))
    end
end

-- 设置page方向按钮
function NChapterView:_SetArrowShow(section, canEnterNext)
    self.btn_left:SetVisible(section~=1)
    -- self.btn_right:SetVisible(canEnterNext==true)
end

function NChapterView:_OnPageScrollActiveZhuxian(evt_data)
    local _type = ChapterMgr.Constant.ChapterType_Zhuxian
    local page = evt_data:GetData_int()
    --
    local first_data = ChapterMgr.ChapterSectionCtrl:GetStageInfo(_type, self.section, 1)
    local first_open = first_data and first_data.firstShow
    if page == 0 and first_open and self.first_init_chapter then
        AudioMgr.PlaySound(AudioMgr.UISound.New_Section_Open)
    end
    --
    if self.first_init_chapter then return end
    self.section = page + 1
    self:GetChapterInfo(_type, self.section)
    if not self.first_init_chapter then
        AudioMgr.PlaySound(AudioMgr.UISound.Scroll)
        if self.section > 1 then
            PageMgr.SetMgrStartArags("ChapterMgr",Common.Pack(_type, self.section))
        else
            local index = ChapterMgr.ChapterSectionCtrl:FindChapter(_type, page+1)
            if 0 ~= index then
                local data = ChapterMgr.ChapterSectionCtrl:GetSectionData(_type, page+1)
                if data then
                    PageMgr.SetMgrStartArags("ChapterMgr",Common.Pack(_type, data.section))
                end
            end
        end
    end
end

function NChapterView:_OnPageScrollActiveElite(evt_data)
    local _type = ChapterMgr.Constant.ChapterType_Elite
    local page = evt_data:GetData_int()
    --
    local first_data = ChapterMgr.ChapterSectionCtrl:GetStageInfo(_type, self.section, 1)
    local first_open = first_data and first_data.firstShow
    if page == 0 and first_open and self.first_init_chapter then
        AudioMgr.PlaySound(AudioMgr.UISound.New_Section_Open)
    end
    --
    if self.first_init_chapter then return end
    self.section = page + 1
    self:GetChapterInfo(_type, self.section)
    if not self.first_init_chapter then
        AudioMgr.PlaySound(AudioMgr.UISound.Scroll)
        if self.section > 1 then
            PageMgr.SetMgrStartArags("ChapterMgr",Common.Pack(_type, self.section))
        else
            local index = ChapterMgr.ChapterSectionCtrl:FindChapter(_type, page+1)
            if 0 ~= index then
                local data = ChapterMgr.ChapterSectionCtrl:GetSectionData(_type, page+1)
                if data then
                    PageMgr.SetMgrStartArags("ChapterMgr",Common.Pack(_type, data.section))
                end
            end
        end
    end
end

function NChapterView:OnPageScrollShowZhuxian(evt_data)
    local page = evt_data:GetData_int()
end

function NChapterView:OnPageScrollShowElite(evt_data)
    local page = evt_data:GetData_int()
end

function NChapterView:GetChapterStageNode(idx)
    return self:_GetStageNode(1, idx):GetStageBtn()
end

return NChapterView