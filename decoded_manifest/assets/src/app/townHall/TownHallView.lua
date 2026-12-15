local TownHallView = class("TownHallView")

function TownHallView:ctor()
    self.ui = TownHallMgr.ui_root
    self.get_task = wolf.UnitUIMgr:GetUINode(self.ui, "layout_get_task")
    self.view_title = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_title")
    self.panel_task = wolf.UnitUIMgr:GetUINode(self.get_task, "panel_task")
    self.get_task:Hide()

    --领取任务
    local exchange = wolf.UnitUIMgr:GetUINode(self.get_task, "panel_feat/ui_btn_yellow")
    local function ExchangeShop()
        local args = {StoreMgr.GetAllStoreType().chamberStore, TownHallMgr.GetList}
        PageMgr.OpenMgr("StoreMgr", Common.Pack(args))
    end
    UIbtn.MakeBtn(exchange, "town_hall_info_8", ExchangeShop)
    
    --临时数据
    self.text_show_timer = nil
    self.text_hide_timer = nil
end

function TownHallView:Start()

end

function TownHallView:Over()
    self.get_task = nil
    self:RemoveTimer()
end

function TownHallView:RemoveTimer()
    if nil ~= self.text_show_timer then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.text_show_timer)
        self.text_show_timer = nil
    end
    if nil ~= self.text_hide_timer then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.text_hide_timer)
        self.text_hide_timer = nil
    end
end

--领取任务
function TownHallView:IsShowGetTaskUI()
    if nil == self.get_task then return end

    return self.panel_task:IsVisible()
end

function TownHallView:HideGetTask()
    self.panel_task:Hide()
end

function TownHallView:RefreshGetTask(taskInfo)
    if nil == self.get_task then return end

    self.get_task:Show()
    self.panel_task:Show()

    --人物图片
    local nation = ValueModify.GetValue(ValueModify.type.nation)
    -- local role_img = wolf.UnitUIMgr:GetUINode(self.get_task, "panel_role/img_role")
    -- if SanNation.WEI == nation then
    --     role_img:SetImage("Data/Art/UI_new/bg_tmp/banshenxiang" .. ".png")
    -- elseif SanNation.SHU == nation then
    --     role_img:SetImage("Data/Art/UI_new/bg_tmp/banshenxiang" .. ".png")
    -- elseif SanNation.WU == nation then
    --     role_img:SetImage("Data/Art/UI_new/bg_tmp/banshenxiang" .. ".png")
    -- else
    --     role_img:SetImage("Data/Art/UI_new/bg_tmp/banshenxiang" .. ".png")
    -- end

    --人物文字
    local role_text = wolf.UnitUIMgr:GetUINode(self.get_task, "panel_text/img_1/info")
    role_text:SetTextStr("town_hall_speak_" .. nation .. "_" .. math.random(1, 3))
    local text_pic = wolf.UnitUIMgr:GetUINode(self.get_task, "panel_text/img_1")
    text_pic:Hide()
    self:RemoveTimer()
    local function ShowAnimOver()
        local function DelayTime()
            if nil ~= self.hero_info then
                text_pic:PlayHide()
            end
            self.text_show_timer = nil
        end
        if nil == self.text_show_timer then
            self.text_show_timer = wolf.TimerMgr:GetInstance():CreateTimer(DelayTime, 10, true)
        end
    end
    local function HideAnimOver()
        local function DelayTime()
            local text_index = math.random(1, 3)
            role_text:SetTextStr("town_hall_speak_" .. nation .. "_" .. text_index)
            text_pic:PlayShow()
            self.text_hide_timer = nil
        end
        if nil == self.text_hide_timer then
            self.text_hide_timer = wolf.TimerMgr:GetInstance():CreateTimer(DelayTime, 0.5, true)
        end
    end
    text_pic:AddEventLua(Evt.Evt_Core_UI_Show_Over, ShowAnimOver)
    text_pic:AddEventLua(Evt.Evt_Core_UI_Hide_Over, HideAnimOver)
    text_pic:PlayShow()

    --刷新
    local text_info = string.format("<FONT template=new_common_24>%s %s    </FONT><FONT template=new_common_24>%s %s</FONT>", Utils.GetString("town_hall_info_3"), tostring(taskInfo.taskNum), Utils.GetString("town_hall_info_4"), tostring(taskInfo.freshNum))
    local label_info = wolf.UnitUIMgr:GetUINode(self.view_title, "panel_info/info_times")
    label_info:SetTextStr(text_info)

    local featNum = wolf.UnitUIMgr:GetUINode(self.get_task, "panel_feat/num")
    featNum:SetTextStr(taskInfo.feat)

    local haveNew = wolf.UnitUIMgr:GetUINode(self.get_task, "panel_feat/new")
    if true == RedPointMgr.GetStoreState(RedPointType.YSTShangDian) or
        true == RedPointMgr.GetStoreState(RedPointType.YSTOneShangDian) then
        haveNew:Show()
    else
        haveNew:Hide()
    end

    local gradeNum = wolf.UnitUIMgr:GetUINode(self.get_task, "panel_grade/num")
    local expNum = wolf.UnitUIMgr:GetUINode(self.get_task, "panel_grade/exp")
    local expPb = wolf.UnitUIMgr:GetUINode(self.get_task, "panel_grade/pb")
    gradeNum:SetTextStr(taskInfo.ngaLv)
    expNum:SetTextStr(taskInfo.exp .. "/" .. taskInfo.expCeil)
    expPb:SetMaxNum(taskInfo.expCeil)
    expPb:SetCurNum(taskInfo.exp)

    local maxTaskItem = 3
    for index = 1, maxTaskItem do
        local ui = wolf.UnitUIMgr:GetUINode(self.get_task, "panel_task/town_hall_task_item_" .. index)
        self:RefreshGetTaskItem(ui, index, taskInfo, true)
    end

    local rule = wolf.UnitUIMgr:GetUINode(self.view_title, "panel_info/rule")
    local function ShowRule()
        PageMgr.OpenView("src.app.townHall.views.TownHallRule", Common.Pack(taskInfo), Common.Pack(nil), false)
    end
    rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ShowRule)
end

function TownHallView:RefreshGetTaskItem(ui, index, taskInfo, no_action)
    local taskItem = taskInfo.tasks[index]
    TownHallMgr.view_ctrl:RefreshTaskItem(ui, taskItem, no_action)
    TownHallMgr.view_ctrl:RefreshTaskItemReward(ui, taskItem)
    
    --state
    if 0 == taskItem.state then --未完成
        wolf.UnitUIMgr:GetUINode(ui, "bt"):SetIndex(1)
        local function Refresh()
            if 0 == taskInfo.freshNum then
                MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("town_hall_info_14_2"))
            else
                local function RefreshTask()
                    TownHallMgr.RefreshTask(taskItem.ngaId, function ( args )
                        self:RefreshGetTaskItem(ui, index, args)
                    end)
                end
                if TownHallMgr.TaskQuality.Purple == taskItem.quality or TownHallMgr.TaskQuality.Orange == taskItem.quality then
                    self:ShowConfirm(taskItem.quality, RefreshTask)
                else
                    RefreshTask()
                end
            end
        end
        local function Accept()
            local function Callback()
                TownHallMgr.RefreshTaskInfo(taskItem)
                self:HideGetTask()
            end
            TownHallMgr.GetHeroList(taskItem.ngaId, Callback)
        end
        local function CanotAccept()
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("town_hall_info_14"))
        end
        local acceptBt = wolf.UnitUIMgr:GetUINode(ui, "bt/bt/ui_btn_yellow")
        local refreshBt = wolf.UnitUIMgr:GetUINode(ui, "bt/bt/ui_btn_blue")
        UIbtn.MakeBtn(refreshBt, "town_hall_info_13", Refresh)
        if 0 == taskInfo.taskNum then
            UIbtn.MakeBtn(acceptBt, "town_hall_info_12", CanotAccept)
        else
            UIbtn.MakeBtn(acceptBt, "town_hall_info_12", Accept)
        end
    elseif 1 == taskItem.state then --进行中
        wolf.UnitUIMgr:GetUINode(ui, "bt"):SetIndex(2)
        local cd = wolf.UnitUIMgr:GetUINode(ui, "bt/cd/cd")
        --只初始化一次
        if cd:GetMaxNum() ~= math.abs(taskItem.leftTime) then
            cd:SetProgressTime(math.abs(taskItem.leftTime) / 1000)
            cd:SetMaxNum(math.abs(taskItem.leftTime))
            cd:SetCurNum(0, false)
            TownHallMgr.view_ctrl:SetCdItem(taskItem.ngaId, cd)
        end
        --跳字
        local bt = wolf.UnitUIMgr:GetUINode(ui, "bt/cd/bt")
        local function BtPress()
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("town_hall_info_19"))
        end
        bt:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, BtPress)
    elseif 2 == taskItem.state then --已完成
        wolf.UnitUIMgr:GetUINode(ui, "bt"):SetIndex(0)
        local function GetReward()
            TownHallMgr.GetTaskReward(taskItem.ngaId)
        end
        UIbtn.MakeBtn(wolf.UnitUIMgr:GetUINode(ui, "bt/bt_0/ui_btn_yellow"), "town_hall_info_11", GetReward)
    end
end

--弹出框确认信息
function TownHallView:ShowConfirm(quality, callback)
    local read_text = ""
    if TownHallMgr.TaskQuality.Purple == quality then
        read_text = "town_hall_confirm_1"
    elseif TownHallMgr.TaskQuality.Orange == quality then
        read_text = "town_hall_confirm_2"
    end
    local msg_data = Common.DialogBox_Str(read_text)
    PageMgr.OpenView("src.app.common.view.UIDialogBox", 
        Common.Pack("", msg_data, nil, "town_hall_confirm_3", callback), 
        Common.Pack(nil), 
        false)
end

return TownHallView