local hornor_config_info = {name = "common_icon_gongxun", title = "item_access_FeatMgr"}
local time_config_info = {name = "common_icon_time", title = "san_slg_time"}

local function GetConfig( key )
    local config = nil
    if key == "honor" then
        config = hornor_config_info
    elseif key == "time" then
        config = time_config_info
    end
    return config
end

local function GetRwardItem( data,item )
    local config = GetConfig( data.key )
    local img_item = wolf.UnitUIMgr:GetUINode(item, "img_item")
    img_item:SetImageInfo(config.name)

    local rich_reward = wolf.UnitUIMgr:GetUINode(item, "rich_reward")
    local rich_str = Utils.GenerateHtmlStr(
        {config.title,"new_common2_24",24},
        {"+"..data.num,"new_ts2",24}
        )
    rich_reward:SetTextStr(rich_str)

end


local WEvtDialog = class("WEvtDialog")

local types = {ACCECPT = 1 , INFO = 2}

function WEvtDialog:ctor( type,data,confirm,cancel )
    
    if type == types.ACCECPT then
        self:initAccecptView(data,confirm,cancel)
    elseif type == types.INFO then
        self:initInfoView(data)
    end

end

function WEvtDialog:Start(  )
    -- body
end

function WEvtDialog:Over(  )
    if self.timer then
        self.timer:TimerOver()
        self.timer = nil
    end
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end


function WEvtDialog:initAccecptView( data,_confirm,_cancel )
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/world_evt_accecpt.layout", true)
    self.layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local label_title = wolf.UnitUIMgr:GetUINode(self.layout, "panel_content/label_title")
    label_title:SetTextStr(data.title)

    local label_des = wolf.UnitUIMgr:GetUINode(self.layout, "panel_content/label_des")
    label_des:SetTextStr(data.des)

    local time = wolf.UnitUIMgr:GetUINode(self.layout, "panel_content/time")
    local totalMilsec = 1 * 24 * 3600 * 1000
    time:Show()
    time:SetProgressTime(totalMilsec/1000)
    time:SetMaxNum(totalMilsec)
    time:SetCurNum(data.leftTime, true)
    time:SetCurNum(0, false)
    time:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, function ( ... )
        PageMgr.CloseView()
    end)

    local cancel = wolf.UnitUIMgr:GetUINode(self.layout, "panel_content/cancel")
    UIbtn.MakeBtn(cancel, "san_slg_common_cancel", function ( ... )
        PageMgr.CloseView()
        if _cancel then
            _cancel()
        end
    end)
    local confirm = wolf.UnitUIMgr:GetUINode(self.layout, "panel_content/confirm")
    UIbtn.MakeBtn(confirm, "town_hall_info_9", function ( ... )
        PageMgr.CloseView()
        if _confirm then
            _confirm()
        end
    end)

    local btn = wolf.UnitUIMgr:GetUINode(self.layout, "panel_content/btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        -- body
    end)

    btn = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_Btn/btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.CloseView()
    end)

end

function WEvtDialog:initInfoView( data )
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/world_evt_des_view.layout", true)
    self.layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local label_title = wolf.UnitUIMgr:GetUINode(self.layout, "panel_content/label_title")
    label_title:SetTextStr(data.title)

    local label_des = wolf.UnitUIMgr:GetUINode(self.layout, "panel_content/label_des")
    label_des:SetTextStr(data.des)

    local btn_close = wolf.UnitUIMgr:GetUINode(self.layout, "panel_content/btn_close")
    btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.CloseView()
    end)

    local label_time = wolf.UnitUIMgr:GetUINode(self.layout, "panel_content/label_time")
    self.timer = Utils.SetTextTimerUI( label_time,data.leftTime,function ( ... )
        PageMgr.CloseView()
    end,{hours = true},"%02d : %02d : %02d" )

    local label_value = wolf.UnitUIMgr:GetUINode(self.layout, "panel_content/label_value")
    label_value:SetTextStr(Utils.GetNumTexts( data.process )..wolf.TranslateMgr:GetInstance():GetText("world_event_attack_result_str"))

    local panel_reward = wolf.UnitUIMgr:GetUINode(self.layout, "panel_content/panel_reward")
    local img_item_bg = nil
    for i=1,3 do
        img_item_bg = wolf.UnitUIMgr:GetUINode(panel_reward, "img_item"..i.."_bg")
        if i > #data.rewards then
            img_item_bg:Hide()
        else
            GetRwardItem( data.rewards[i],img_item_bg )
            img_item_bg:Show()
        end
    end

    local isfinish = false
    local function OnClickSearch()
        if isfinish then return end
        isfinish = true
        WCityMgr.SearchEnemyCity(function ()
            isfinish = false
            GuideMgr.CheckShow()
        end)
    end

    local btn_search = wolf.UnitUIMgr:GetUINode(self.layout, "panel_content/btn_search")
    btn_search:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,OnClickSearch)
end

return WEvtDialog