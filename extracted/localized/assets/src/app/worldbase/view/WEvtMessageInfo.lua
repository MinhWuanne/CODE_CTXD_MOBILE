WEvtMessageInfo = WEvtMessageInfo or {}
WEvtMessageInfo.messages = {}

local width = 780
local jump_duration = 0.4 --跳出时间
local show_duration = 2.8 --跳出结束时候的停留显示时间
local fly_duration = 1 --奖励资源飞行时间时间
local interval_duration = 0 -- 间隔时间
local duration = 0.25 -- 每次轮询的总时间

local function CheckMessage( )
    if WEvtMessageInfo.messages[1] and PageMgr.IsInWorldMgr() then
        local message = WEvtMessageInfo.messages[1]
        WEvtMessageInfo.Show(message)
        table.remove(WEvtMessageInfo.messages,1)
    end
end



local function AddMessage( message )
    WEvtMessageInfo.messages = WEvtMessageInfo.messages or {}
    message:Hide()
    WEvtMessageInfo.messages[#WEvtMessageInfo.messages + 1] = message

    CheckMessage(message)
end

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

local function GetRwardItem( data )
    local config = GetConfig( data.key )
    local item = wolf.UnitUIMgr:CreateUITemplate("w_evt_reward_item", true)
    local img_item = wolf.UnitUIMgr:GetUINode(item, "img_item")
    img_item:SetImageInfo(config.name)

    local rich_reward = wolf.UnitUIMgr:GetUINode(item, "rich_reward")
    local rich_str = Utils.GenerateHtmlStr(
        {config.title,"new_common2_24",24},
        {"+"..data.num,"new_ts2",24}
        )
    rich_reward:SetTextStr(rich_str)

    local pos = rich_reward:GetLocalPos()
    local width = pos.x + rich_reward:GetRichText():GetContentSize().x

    UIHelper.SetUISize(item, width, nil)

    return item
end

--布局
local function Layout( info_layout )
    -- body
end

-- local function compose( ... )
--     -- body
-- end

--[[
类型：
事件进度,
结算
]]
function WEvtMessageInfo.ClearAllMessage( )
    if WEvtMessageInfo.timer then
        for i=1,#WEvtMessageInfo.timer do
            if WEvtMessageInfo.timer[i] then
                WEvtMessageInfo.timer[i]:TimerOver()
            end
        end
        WEvtMessageInfo.timer = nil
    end
    WEvtMessageInfo.messages = {}
end

function WEvtMessageInfo.AddResultMessage( datas )
    
    -- datas = {}
    -- datas.title = "连续攻城任务结束！"
    -- datas.des = "任务期间您英勇奋战"
    -- datas.resluts = {title = "成功占城 : ",num = 10,addStr = "座"}
    -- datas.rating = "神级"
    -- datas.rewards = {{key = "honor",num = 225553}}

    local root = display.newModule()
    root:SetFileInfo("Data/Art/UI_new/scene_emperor_city.module")
    root:SetModule("huangcheng_guanwei_up")

    local intervalY = 30
    local height = intervalY

    local title = UIHelper.CreateText( datas.title,"new_special1",50 )
    root:AddChild(title)

    height = height + 50 + intervalY / 5

    local evt_des = UIHelper.CreateText( datas.des,"new_common2",20 )
    root:AddChild(evt_des)

    height = height + evt_des:GetContentSize().y + intervalY

    local texts = Utils.GenerateHtmlStr(
        {datas.resluts.title,"new_touxiang_caozuo2",24},
        {datas.resluts.num..wolf.TranslateMgr:GetInstance():GetText(datas.resluts.addStr),"new_touxiang_tishi",24}
        )
    local evt_value_title = UIHelper.CreateRichText(texts, width)
    root:AddChild(evt_value_title)

    local rating_title = UIHelper.CreateText( "world_evt_result_rating_tip","new_touxiang_caozuo2",24 )
    root:AddChild(rating_title)

    local rating = wolf.UnitUIMgr:CreateUITemplate("w_evt_rating_item", true)
    local label_rating = wolf.UnitUIMgr:GetUINode(rating, "panel_text/label_rating")
    label_rating:SetTextStr(datas.rating)
    root:AddChild(rating)
    local config = GetConfig(datas.rewards[1].key)
    local title_name = wolf.TranslateMgr:GetInstance():GetText(config.title)
    texts = Utils.GenerateHtmlStr(
        {string.format(wolf.TranslateMgr:GetInstance():GetText("world_evt_result_rewards_tip"),title_name),"new_touxiang_caozuo2",24},
        {tostring(datas.rewards[1].num),"new_touxiang_tishi",24}
        )
    local reward_tip = UIHelper.CreateRichText(texts, width)
    root:AddChild(reward_tip)
    local reward_width = reward_tip:GetSize().x
    height = height + rating_title:GetContentSize().y + intervalY * 1.5 + reward_tip:GetContentSize().y
    local intervalX = 20
    --设置root大小
    root:SetContentSize(cc.p(width,height))
    root.height = height
    root:SetAnchorPoint(cc.p(0, 0))
    root:SetLocalPos(cc.p(- width/2, -200 - height))

    --开始布局 从下到上
    reward_tip:SetLocalPos(cc.p(width / 2 - 50 - reward_width ,intervalY))

    local pos = reward_tip:GetLocalPos()

    pos.y = pos.y + reward_tip:GetSize().y + intervalY / 2
    evt_value_title:SetLocalPos(cc.p(pos.x ,pos.y))

    rating_title:SetLocalPos(cc.p(width / 2 + rating_title:GetContentSize().x / 2,pos.y + evt_value_title:GetContentSize().y / 2))
    rating:SetLocalPos(cc.p(rating_title:GetLocalPos().x + rating_title:GetContentSize().x / 2 + 5, rating_title:GetLocalPos().y - rating:GetSize().y / 2))

    pos.y = pos.y + evt_value_title:GetSize().y + intervalY + evt_des:GetContentSize().y / 2

    evt_des:SetLocalPos(cc.p(width / 2,pos.y))

    pos.y = pos.y + evt_des:GetContentSize().y / 2 + intervalY / 5 + title:GetContentSize().y / 2

    title:SetLocalPos(cc.p(width / 2 ,pos.y))

    MessageInfo.message_info_blue_image_layout:AddChild(root)

    AddMessage(root)
end

function WEvtMessageInfo.AddSectionMessage( datas )
    -- datas = {}
    -- datas.title = "连下七城！"
    -- datas.name = "势如破竹"
    -- datas.name = Utils.GenerateHtmlStr(
    --     {datas.name,"new_purple2",24}
    --     )
    -- datas.rewards = {{key = "honor",num = 25},{key = "time",num = 60}}

    local root = display.newModule()
    root:SetFileInfo("Data/Art/UI_new/scene_emperor_city.module")
    root:SetModule("huangcheng_guanwei_up")

    local intervalY = 20
    local height = intervalY

    local title = display.newText()
    local text_data = title:GetTextData()
    text_data:SetFontTemplate("new_special1")
    text_data:SetFontSize(60)
    text_data:SetText(datas.title)
    title:SetText(text_data)
    root:AddChild(title)

    height = height + 60 + intervalY

    local designation = UIHelper.CreateRichText(datas.name, width)
    root:AddChild(designation)

    height = height + designation:GetSize().y + intervalY

    local rewards_tip = display.newText()
    local text_data = rewards_tip:GetTextData()
    text_data:SetFontTemplate("new_common2_24")
    text_data:SetText(wolf.TranslateMgr:GetInstance():GetText("emperor_rule_current_officialLevel_2"))
    rewards_tip:SetText(text_data)
    root:AddChild(rewards_tip)
    local reward_width = rewards_tip:GetContentSize().x
    height = height + 24 + intervalY

    local reward = nil
    local reward_items = {}
    root.rewards = {} 
    for i=1,#datas.rewards do
        reward = datas.rewards[i]
        reward_items[i] = GetRwardItem(reward)
        root.rewards[i] = {reward.key, wolf.UnitUIMgr:GetUINode(reward_items[i], "rich_reward")} 
        root:AddChild(reward_items[i])
    end

    local intervalX = 20
    reward_width = reward_width + intervalX * (#reward_items - 0.5)
    --设置root大小
    root:SetContentSize(cc.p(width,height))
    root:SetAnchorPoint(cc.p(0, 0))
    root:SetLocalPos(cc.p(- width/2, -200 - height))
    root.height = height
    --开始布局 从下到上
    rewards_tip:SetLocalPos(cc.p(width / 2 - reward_width/ 2 - 100,intervalY + rewards_tip:GetContentSize().y / 2))

    local pos = rewards_tip:GetLocalPos()
    pos.x = rewards_tip:GetLocalPos().x + rewards_tip:GetContentSize().x / 2 + intervalX / 2
    pos.y = pos.y - reward_items[1]:GetSize().y / 2
    for i=1,#reward_items do
        reward_items[i]:SetLocalPos(pos)
        pos.x = pos.x + reward_items[i]:GetSize().x + intervalX
    end

    pos.y = pos.y + reward_items[1]:GetSize().y + intervalY
    designation:SetLocalPos(cc.p(width / 2 - designation:GetSize().x / 2,pos.y))

    pos.y = pos.y + designation:GetSize().y + intervalY + title:GetContentSize().y / 2 

    title:SetLocalPos(cc.p(width / 2 ,pos.y))

    MessageInfo.message_info_blue_image_layout:AddChild(root)

    AddMessage(root)
end

function WEvtMessageInfo.Show( message )
    
    if not message then
        return 
    end
    local anc = message:GetAnchorPoint()
    message.height = message.height + 2
    if anc.x ~= 0.5 then

        local pos = message:GetLocalPos()
        message:SetAnchorPoint(cc.p(0.5,0.5))
        message:SetLocalPos(cc.p(pos.x + width / 2,pos.y + message.height / 2))

        local changeAnchorPointToCenter = nil
        changeAnchorPointToCenter = function ( ui,size,p_size )
            local _size = size
            if not size then
                local pos = ui:GetLocalPos()
                pos.x = pos.x - p_size.x / 2
                pos.y = pos.y - p_size.y / 2
                if ui.GetSize then
                   size = ui:GetSize()
                else
                   size = ui:GetContentSize()
                end
                ui:SetLocalPos(cc.p(pos))
            end

            local count = ui:GetChildNum()
            local child = nil

            if _size then
                for i=1,count do
                    child = ui:GetChildAt(i - 1)
                    changeAnchorPointToCenter(child,nil,size)
                end
            end
        end 
        changeAnchorPointToCenter(message,cc.p(width,message.height))
        
    end

    WEvtMessageInfo.PlayShow(message)
end

--动画

function WEvtMessageInfo.PlayShow( message )
    local effects_attack = WEvtMessageInfo.GetEffectsTemplate()
    local img_shine = wolf.UnitUIMgr:GetUINode(effects_attack, "img_shine")
    local img_particle = wolf.UnitUIMgr:GetUINode(effects_attack, "plist")
    local offset = width
    img_particle:Show()
    UIHelper.RunImageDB(img_shine,function ( ... )
        effects_attack:Hide()
        end)
    local function PlayEffects( ... )
        img_particle:Show()
        UIHelper.RunImageDB(img_shine,function ( ... )
        effects_attack:Hide()
        end)
    end
    MainUI.DelayCal(PlayEffects,0.1)

    effects_attack:SetLocalPos(cc.p(width / 2, -message.height / 2))
    message:AddChild(effects_attack)
    local pos = message:GetLocalPos()
    message:SetLocalPos(cc.p(message:GetLocalPos().x + offset, message:GetLocalPos().y))
    message:SetLocalScale(cc.p(0,0))
    message:Show()
    local function ChcekNext( )
        message:RemoveAllAction()
        message:LeaveParent()
        message:UnActive()
        message = nil
        CheckMessage()
    end

    local callback = function ( ... )
        WEvtMessageInfo.timer = WEvtMessageInfo.timer or {}
        local idx = #WEvtMessageInfo.timer + 1
        WEvtMessageInfo.timer[idx] = Utils.Delay(function ( ... )
            pos.x = pos.x - offset
            WEvtMessageInfo.timer[idx] = nil
            MainUI.MoveTo(message,pos,jump_duration / 2,ChcekNext,0.5)
        end,show_duration)
    end
    MainUI.MoveTo(message,pos,jump_duration / 2,callback,1.0)
end
--and PageMgr.IsInWorldMgr()
function WEvtMessageInfo.GetEffectsTemplate( )
    local effects_attack = wolf.UnitUIMgr:CreateUITemplate("effects_attack")
    local img_shine = wolf.UnitUIMgr:GetUINode(effects_attack, "img_shine")
    local size = img_shine:GetSize()
    size.x = size.x * img_shine:GetLocalScale().x
    size.y = size.y * img_shine:GetLocalScale().y
    UIHelper.SetUISize(label_des_1,size.x,size.y)

    img_shine:SetLocalPos(cc.p(0,0))
    local img_particle = wolf.UnitUIMgr:GetUINode(effects_attack, "plist")
    img_particle:SetLocalPos(cc.p(size.x / 2 - img_particle:GetSize().x * img_particle:GetLocalScale().x / 2,size.y / 2 - img_particle:GetSize().y * img_particle:GetLocalScale().y / 2))

    return effects_attack
end
