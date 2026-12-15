
UIInfoTip = UIInfoTip or {}
UIInfoTip.view = nil
UIInfoTip.showInfo = {}
--

local tip_data = {
    tip     = "",   -- tip类型("item"/"shop")
    type    = 0,    -- 类型
    id      = 0,    -- id
    name    = "",   -- 名字
    pic     = "",   -- 资源名
    num     = 0,    -- 数量
    quality = 0,    -- 品质
    intro   = "",   -- 简要说明
    introEx = "",   -- 详细说明
    pos     = cc.p(0,0) -- icon世界坐标
}
local function _TipData()
    return clone(tip_data)
end

local function fill( target,sign_texts,text_item )
    local texts = ""
    local pos_s,pos_e = string.find(target,sign_texts)
    local pos_f = 0
    while pos_s do
        texts = texts..string.sub(target,pos_f,pos_s - 1)
        texts = texts..text_item
        pos_f = pos_e + 1
        pos_s,pos_e = string.find(target,sign_texts,pos_f)
    end
    texts = texts..string.sub(target,pos_f)
    return texts
end

-- item tip
function UIInfoTip.ShowItemTip(data)
    UIInfoTip.ShowInfoViewEx(data)
end

function UIInfoTip.HideItemTip()
    UIInfoTip.HideUIInfoTipView()
end


function UIInfoTip.ShowInfoViewEx(data)
    --数据
    local pos = data.pos
    local showType = data.tip
    local hasNum =  0
    local buyFunc = nil
    local name = data.name
    local have = math.max(0,hasNum)
    local info = data.intro
    local extInfo = data.introAdditional
    local item_info = nil
    info            = nil
    if data.type and not info or string.len(info) < 2 then
        local tips = Config.GetData("tips")
        local item = nil
        for i=1,#tips do
            item = tips[i]

            if tonumber(item.type) == 200 and tonumber(item.type) == tonumber(data.type) and tonumber(item.pic) == tonumber(data.id) then
                break
            elseif tonumber(item.type) == tonumber(data.type) and tonumber(item.item_id) == tonumber(data.id) then

                break
            end
            -- item = nil
        end
        info = item.first_intro
        extInfo = item.second_intro
        item_info = item
    end

    if string.len(name) < 2 then
        name = item_info.name
    end
    extInfo = extInfo or " "
    info = wolf.TranslateMgr:GetInstance():GetText(info)
    extInfo = wolf.TranslateMgr:GetInstance():GetText(extInfo)

    print(data)
    if data.skill_type and data.skill_type == 7 and data.skill_level then
        name = string.format(wolf.TranslateMgr:GetInstance():GetText("player_info_name_lv"),name,data.skill_level)
    end

    local isChip = data.sign == 1
    local price = data.price
    local buyNum = data.num
    local quality = 1
    if data.quality then
        quality = data.quality
    end

    --UI(icon)
    local view = UIInfoTip.view
    if not view then
        UIInfoTip.CreateUIInfoTipView()
        view = UIInfoTip.view
    end
    local pos_view = pos
    pos_view.y = pos_view.y + 90
    local width = 530
    local height = 0
    local temp = {x=width,y=0}
    local desSize = {x= width - 30,y=0}
    UIInfoTip.HideUIInfoTipView()
    local layout = wolf.UnitUIMgr:GetUINode(view, "Layout_tips_view")
    local panel_info_view = wolf.UnitUIMgr:GetUINode(layout, "panel_info_view")

    temp.y = temp.y + 20
    local item = wolf.UnitUIMgr:GetUINode(panel_info_view, "item")
    UIicon.SetItem(item, UIicon.TipData2ItemData(data))
    temp.y = temp.y + item:GetSize().y + 20
    local label_item_name = wolf.UnitUIMgr:GetUINode(panel_info_view, "label_item_name")
    label_item_name:SetTextStr(name)
    Utils.UpdateFontColorByQuality(label_item_name,quality,"new_")

    local rich_item_have = wolf.UnitUIMgr:GetUINode(panel_info_view, "rich_item_have")
    local richStr = nil
    local skill_value = 0
    if not data.skill_type then
        richStr = Utils.GenerateHtmlStr(
                {"item_access_stock_1", "new_ts1", 24},
                {tostring(have), "new_common", 24}
                )

        if hasNum <= 0 then
            UIInfoTip.showInfo.itemId = data.itemId or data.id
            UIInfoTip.showInfo.type = data.type

            local function recv( evt_data )
                local id = data.itemId or data.id
                local type = data.type
                if not UIInfoTip.showInfo.itemId or id ~= UIInfoTip.showInfo.itemId or UIInfoTip.showInfo.type ~= type then
                    return
                end                
                local recv_data = Network.RecvEvt(evt_data)
                if UserDefine.MsgRecvOK == recv_data.state then
                    local recv_data = recv_data.data
                    richStr = Utils.GenerateHtmlStr(
                        {"item_access_stock_1", "new_common", 24},
                        {"  "..tostring(recv_data.hasNum), "new_common", 24}
                    )
                    rich_item_have:SetTextStr(richStr)
                end
            end
            if UIInfoTip.showInfo.type ~= 55 and UIInfoTip.showInfo.type ~= SanItemType.TYPE_SUIT then
                Network.Send_A("item@getItemInfo",UIInfoTip.showInfo,recv)
            end
        end
    else

        -- --武将技
        -- if data.skill_type == 1 then

        -- --触发技
        -- elseif data.skill_type == 2 then

        --武将技能
        -- elseif data.skill_type == 5 then

        -- end

        richStr = Utils.GenerateHtmlStr(
                {"san_slg_skill"..data.skill_type, "new_common", 22}
                )
        skill_value = 99999
    end
    rich_item_have:SetTextStr(richStr)
    -- print(extInfo)
    if UIInfoTip.showInfo.type == SanItemType.TYPE_SUIT then
        rich_item_have:SetTextStr(Utils.GenerateHtmlStr({"", "new_common", 22}))
    end

    --UI(描述)
    local intervalY = 30
    desSize.y = desSize.y + intervalY
    local is_rich = info:find("</FONT")
    if not is_rich then
        info = wolf.TranslateMgr:GetInstance():GetText(info)
        local infos = string.split(info,"\\n")
        local temp = ""
        for i=1,#infos - 1 do
            temp = temp .. Utils.GenerateHtmlStr(
            {infos[i], "new_common", 24},
            {"\n", "new_common", 24}
            )
        end
        temp = temp .. Utils.GenerateHtmlStr(
            {infos[#infos], "new_common", 24}
            )
        info = temp
    end
    local img_des_bg = wolf.UnitUIMgr:GetUINode(panel_info_view, "img_des_bg")
    local rich_other = wolf.UnitUIMgr:GetUINode(img_des_bg, "rich_other")
    rich_other:Hide()
    local row = 0
    local text_size = nil
    local interval = 20
    local label_des_1 = wolf.UnitUIMgr:GetUINode(img_des_bg, "label_des_1")
    label_des_1:SetTextStr(info)
    text_size = UIHelper.CalcSizeRichText(info, width)
    print(text_size)
    print(desSize.x - interval)
    row = math.ceil(text_size.x / (desSize.x - interval))
    text_size.y = row * text_size.y
    UIHelper.SetUISize(label_des_1,desSize.x - interval,text_size.y)
    desSize.y = desSize.y + text_size.y + intervalY 

    local img_split = wolf.UnitUIMgr:GetUINode(img_des_bg, "img_split")
    UIHelper.SetUISize(img_split,desSize.x - interval / 2)
    desSize.y = desSize.y + img_split:GetSize().y + intervalY

    local label_des_2 = wolf.UnitUIMgr:GetUINode(img_des_bg, "label_des_2")
    -- print(extInfo)
    local is_rich = extInfo:find("</FONT")
    if not is_rich then
        extInfo = wolf.TranslateMgr:GetInstance():GetText(extInfo)
        local infos = string.split(extInfo,"\\n")
        local temp = ""
        for i=1,#infos - 1 do
            temp = temp .. Utils.GenerateHtmlStr(
            {infos[i], "new_common", 24},
            {"\n", "new_common", 24}
            )
        end
        temp = temp .. Utils.GenerateHtmlStr(
            {infos[#infos], "new_common", 24}
            )
        extInfo = temp
    end

    local placeholder = clone(extInfo)

    if skill_value > 0 and data.skill_type ~=7 then
        placeholder = fill(placeholder,"%%s",tostring(skill_value))
        local function recv( evt_data )
            local id = data.id
            if not UIInfoTip.showInfo.itemId or id ~= UIInfoTip.showInfo.itemId then
                return
            end

            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                local recv_data = recv_data.data
                UIInfoTip.SetSkillInfo(label_des_2,extInfo,recv_data)
            end
        end
        local net_info = {skillId = data.id,champId = data.champ_id}
        UIInfoTip.showInfo.itemId = data.id
        Network.Send_A("hero@getSkillTips",net_info,recv)
    end
    label_des_2:SetTextStr(placeholder)
    text_size = UIHelper.CalcSizeRichText(placeholder, width)
    row = math.ceil(text_size.x / (desSize.x - interval))
    text_size.y = row * text_size.y
    UIHelper.SetUISize(label_des_2,desSize.x - interval,text_size.y)
    desSize.y = desSize.y + text_size.y + intervalY
    UIHelper.SetUISize(img_des_bg,temp.x - 5,desSize.y)

    temp.y = temp.y + desSize.y
    UIHelper.SetUISize(panel_info_view,temp.x,temp.y)

    local btn_mask = wolf.UnitUIMgr:GetUINode(layout, "btn_mask")
    btn_mask:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,UIInfoTip.HideItemTip)
    btn_mask:Show()

    local img_quality_bg = wolf.UnitUIMgr:GetUINode(panel_info_view, "img_quality_bg")
    img_quality_bg:SetImageInfo("t_wenzi_bg2_" .. Utils.GetQuality(math.min(quality,5)))
    UIHelper.SetUISize(img_quality_bg,temp.x - 5,temp.y -5)

    local img_quality_top_bg = wolf.UnitUIMgr:GetUINode(panel_info_view, "img_quality_top_bg")
    img_quality_top_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(math.min(quality,5)))
    UIHelper.SetUISize(img_quality_top_bg,temp.x - 5,100)
    img_quality_top_bg:SetLocalPos(cc.p(0,temp.y - 105))

    local img_bg = wolf.UnitUIMgr:GetUINode(panel_info_view, "img_bg")
    UIHelper.SetUISize(img_bg,temp.x + 9,temp.y + 8)
    --商店的显示
    local btn_close = wolf.UnitUIMgr:GetUINode(panel_info_view, "btn_close")
    btn_close:Hide()

    local btn_buy = wolf.UnitUIMgr:GetUINode(img_des_bg, "btn_buy")
    btn_buy:Hide()

    --布局
    UIInfoTip.Layout(showType,temp,desSize)

    UIInfoTip.SetViewPos(pos)

    wolf.UnitUIMgr:GetInstance():ShowUI(view)
    wolf.UnitUIMgr:GetInstance():ToTop(view)
end

function UIInfoTip.Layout( type,size,desSize )
    local offset = cc.p(-6,-5)
    local panel_info_view = wolf.UnitUIMgr:GetUINode(UIInfoTip.view, "Layout_tips_view/panel_info_view")
    local img_bg = wolf.UnitUIMgr:GetUINode(panel_info_view, "img_bg")
    img_bg:SetLocalPos(cc.p(0,0))
    local img_quality_bg = wolf.UnitUIMgr:GetUINode(panel_info_view, "img_quality_bg")
    img_bg:SetLocalPos(cc.p(offset.x,offset.y))
    local item = wolf.UnitUIMgr:GetUINode(panel_info_view, "item")
    item:SetLocalPos(cc.p(offset.x + 25,offset.y + size.y - 15 - item:GetSize().y))

    local label_item_name = wolf.UnitUIMgr:GetUINode(panel_info_view, "label_item_name")
    label_item_name:SetLocalPos(cc.p(item:GetLocalPos().x + item:GetSize().x + 5, item:GetLocalPos().y + item:GetSize().y - label_item_name:GetSize().y ))

    local rich_item_have = wolf.UnitUIMgr:GetUINode(panel_info_view, "rich_item_have")
    rich_item_have:SetLocalPos(cc.p(item:GetLocalPos().x + item:GetSize().x + 5, item:GetLocalPos().y))

    local intervalY = 30
    local interval = 30
    
    local img_des_bg = wolf.UnitUIMgr:GetUINode(panel_info_view, "img_des_bg")
    img_des_bg:SetLocalPos(cc.p(offset.x + 5,offset.y + 5))

    local label_des_1 = wolf.UnitUIMgr:GetUINode(img_des_bg, "label_des_1")
    label_des_1:SetLocalPos(cc.p(interval/2,desSize.y - intervalY - label_des_1:GetSize().y))

    local img_split = wolf.UnitUIMgr:GetUINode(img_des_bg, "img_split")
    img_split:SetLocalPos(cc.p(size.x - 3 - img_split:GetSize().x,label_des_1:GetLocalPos().y - intervalY - img_split:GetSize().y))

    local label_des_2 = wolf.UnitUIMgr:GetUINode(img_des_bg, "label_des_2")
    label_des_2:SetLocalPos(cc.p(interval/2,img_split:GetLocalPos().y - intervalY - label_des_2:GetSize().y))
end

function UIInfoTip.SetViewPos( pos )
    local panel_info_view = wolf.UnitUIMgr:GetUINode(UIInfoTip.view, "Layout_tips_view/panel_info_view")
    local temp = panel_info_view:GetSize()
    local pos_view = cc.p(wolf.SystemData:GetScreenW() / 2 - temp.x * panel_info_view:GetWorldScale().x / 2, wolf.SystemData:GetScreenH() / 2 - temp.y * panel_info_view:GetWorldScale().y / 2)
    -- pos_view = UIInfoTip.CheckPos( pos_view )
    panel_info_view:SetWorldPos(pos_view)

    local label = wolf.UnitUIMgr:GetUINode(UIInfoTip.view, "Layout_tips_view/label")
    label:SetWorldPos(cc.p(label:GetWorldPos().x,wolf.SystemData:GetScreenH() / 2 - temp.y * panel_info_view:GetWorldScale().y / 2 - 20 - label:GetSize().y))
end

function UIInfoTip.CheckPos( pos )
    local panel_info_view = wolf.UnitUIMgr:GetUINode(UIInfoTip.view, "Layout_tips_view/panel_info_view")
    local temp = panel_info_view:GetSize()

    pos.x = math.min(pos.x,wolf.SystemData:GetScreenW() - temp.x * panel_info_view:GetWorldScale().x)
    pos.x = math.max(pos.x,0)

    --右
    if pos.x < 0 then
        pos.x = pos.x + 120
    end
    --上
    if pos.y > wolf.SystemData:GetScreenH() - temp.y * panel_info_view:GetWorldScale().y then
        pos.y = pos.y - 120 - temp.y
    end

    pos.y = math.max(pos.y,0)
    return pos
end

-- 数据转换
function UIInfoTip.ItemData2TipData(item_data, ui)
    local data      = _TipData()
    data.champ_id   = item_data.champ_id or 0
    data.tip        = "item"
    data.skill_type = item_data.skill_type
    data.type       = item_data.type
    data.id         = item_data.id
    data.name       = item_data.name
    data.pic        = item_data.pic
    data.num        = item_data.num
    data.quality    = item_data.quality
    data.level      = item_data.skill_level or 1
    data.intro      = ""
    data.introEx    = ""
    data.pos        = ui:GetWorldPos()
    data.intro      = item_data.intro
    data.introAdditional = item_data.intro
    data.skill_level= item_data.skill_lv
    return data
end

--



function UIInfoTip.SetSkillInfo( label,intro,infos )
    local param  = infos.param
    local damage = infos.damage

    intro = fill(intro,"%%s%%",tostring(damage).."%")
    intro = fill(intro,"%%s",tostring(param))
    label:SetTextStr(intro)
end

function UIInfoTip.CreateUIInfoTipView( )
    UIInfoTip.view = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/tips.layout",true)
end

function UIInfoTip.DestroyUIInfoTipView( )
    if UIInfoTip.view then
        UIInfoTip.HideUIInfoTipView()
    end
    UIInfoTip.view = nil
end

function UIInfoTip.RegisterItemInfo( item_node,size,showType,data,buyFunc )
    if not item_node then
        return false
    end 
    local Panel_info_touch = wolf.UnitUIMgr:GetUINode(item_node,"Panel_info_touch")

    if not Panel_info_touch then
        Panel_info_touch = wolf.UnitUIMgr:CreateUITemplate("Panel_info_touch") 
        item_node:AddChild(Panel_info_touch)
        Panel_info_touch:SetLocalPos(cc.p(0,0))
    end


    local btn = wolf.UnitUIMgr:GetUINode(Panel_info_touch, "btn")
    UIHelper.SetUISize(btn,size,size)

    local evt = nil

    if showType == "click" then
        evt = Evt.Evt_Core_UI_PushButton_Click
    else
        evt = Evt.Evt_Core_UI_PushButton_Press
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Release, function ()
            UIInfoTip.HideUIInfoTipView()
        end)
    end

    btn:AddEventLua(evt, function ()
        -- UIInfoTip.ShowTestUI( item_node, showType)
        item_node:GetWorldPos()
        UIInfoTip.GetItemNum( item_node,data ,showType,buyFunc )
    end)
    btn:Show()

    return true
end

function UIInfoTip.UnRegisterItemInfo( item_node )
    local Panel_info_touch = wolf.UnitUIMgr:GetUINode(item_node,"Panel_info_touch")
    if Panel_info_touch then
        Panel_info_touch:LeaveParent()
        Panel_info_touch:UnActive()
    end
end

function UIInfoTip.GetItemNum(ui,data ,showType,buyFunc )
    UIInfoTip.showInfo.itemId = data.itemId or 0
    UIInfoTip.showInfo.type = data.type

    local function recv( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local recv_data = recv_data.data
            UIInfoTip.ShowInfoView(ui:GetWorldPos(),data,showType,buyFunc,recv_data.hasNum)
        end
    end
    Network.Send_A("item@getItemInfo",UIInfoTip.showInfo,recv)
end

function UIInfoTip.ShowInfoView( pos,data ,showType,buyFunc,hasNum )

    --buyFunc = nil 详情, ！= nil 为商店
    if data.type == UIicon.TYPE_TOKEN then
        UITokenTip.BuyToken(data,buyFunc)
        return
    end

    if not UIInfoTip.showInfo.itemId or data.itemId ~= UIInfoTip.showInfo.itemId or UIInfoTip.showInfo.type ~= data.type then
        return
    end

    if not pos then
        showType = data.tip
        hasNum = data.hasNum
    end

    local view = UIInfoTip.view
    if not view then
        UIInfoTip.CreateUIInfoTipView()
        view = UIInfoTip.view
    end
    local pos_view = pos
    pos_view.y = pos_view.y + 90
    local width = 380
    local height = 0
    local temp = {x=width,y=0}
    local desSize = {x=340,y=0}
    UIInfoTip.HideUIInfoTipView()
    local layout = wolf.UnitUIMgr:GetUINode(view, "Layout_tips_view")
    local panel_info_view = wolf.UnitUIMgr:GetUINode(layout, "panel_info_view")
    --开始解析数据
    local name = data.name
    local have = math.max(0,hasNum)
    local info = data.intro
    local extInfo = data.introAdditional
    if data.type and not info or string.len(info) < 2 then
        local tips = Config.GetData("tips")
        local item = nil

        for i=1,#tips do
            item = tips[i]
            if tonumber(item.type) == tonumber(data.type) and tonumber(item.item_id) == tonumber(data.itemId) then
                break
            end
            item = nil
        end

        info = item.first_intro
        extInfo = item.second_intro
    end
    local isChip = data.type == SanItemType.TYPE_CHIP
    local price = data.buyInfo.num
    if not price then
        price = data.buyInfo[1].num
    end
    local buyNum = data.num
    local quality = 3
    if data.quality then
        quality = data.quality
    end
    data.quality = quality
    extInfo = extInfo or " "
    local img_bg = wolf.UnitUIMgr:GetUINode(panel_info_view, "img_bg")
    --对icon进行修改
    local icon = wolf.UnitUIMgr:GetUINode(panel_info_view, "item")
    UIicon.SetItem(icon, UIicon.TipData2ItemData(data))

    temp.y = temp.y + 105 --上20下10
    --icon的名字
    local label_item_name = wolf.UnitUIMgr:GetUINode(panel_info_view, "label_item_name")
    label_item_name:SetTextTemplate("new_" .. Utils.GetQuality(quality))
    label_item_name:SetTextStr(name)

    local rich_item_have = wolf.UnitUIMgr:GetUINode(panel_info_view, "rich_item_have")
    local richStr = Utils.GenerateHtmlStr(
                {"item_access_stock_1", "new_ts1", 22},
                {tostring(have), "new_common", 22}
                )
    rich_item_have:SetTextStr(richStr)

    local img_quality_bg = wolf.UnitUIMgr:GetUINode(panel_info_view, "img_quality_bg")
    img_quality_bg:SetImageInfo("t_wenzi_bg2_" .. Utils.GetQuality(quality))
    

    if hasNum < 0 then
        UIInfoTip.showInfo.itemId = data.itemId or data.id
        UIInfoTip.showInfo.itemId = UIInfoTip.showInfo.itemId or 0
        UIInfoTip.showInfo.type = data.type

        local function recv( evt_data )
            local id = data.itemId or data.id
            local type = data.type
            if not UIInfoTip.showInfo.itemId or id ~= UIInfoTip.showInfo.itemId or UIInfoTip.showInfo.type ~= type then
                return
            end
            UIInfoTip.showInfo.itemId = UIInfoTip.showInfo or 0
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                local recv_data = recv_data.data
                recv_data.hasNum = 1
                richStr = Utils.GenerateHtmlStr(
                    {"item_access_stock_1", "new_ts1", 24},
                    {tostring(recv_data.hasNum), "new_common", 24}
                )
                rich_item_have:SetTextStr(richStr)
            end
        end
        Network.Send_A("item@getItemInfo",UIInfoTip.showInfo,recv)
    end

    --info
    local interval = 23
    local infoHeight = 0
    local is_rich = info:find("</FONT")
    if not is_rich then
        info = Utils.GenerateHtmlStr(
            {info, "new_common", 24}
            )
    end
    local img_des_bg = wolf.UnitUIMgr:GetUINode(panel_info_view, "img_des_bg")
    local label_des_1 = wolf.UnitUIMgr:GetUINode(img_des_bg, "label_des_1")
    label_des_1:SetTextStr(info)
    UIHelper.SetUISize(label_des_1,desSize.x - 20,0)
    local size = label_des_1:GetSize()
    local content_size = UIHelper.CalcSizeRichText(info, desSize.x - 20)
    UIHelper.SetUISize(label_des_1,nil,content_size.y)

    infoHeight = interval + label_des_1:GetSize().y + interval

    local img_split = wolf.UnitUIMgr:GetUINode(img_des_bg, "img_split")
    UIHelper.SetUISize(img_split,desSize.x)
    infoHeight = infoHeight + img_split:GetSize().y + interval

    local is_rich = extInfo:find("</FONT")
    if not is_rich then
        extInfo = Utils.GenerateHtmlStr(
            {extInfo, "new_common2_24", 24}
            )
    end

    local label_des_2 = wolf.UnitUIMgr:GetUINode(img_des_bg, "label_des_2")
    local row_num = nil
    extInfo,row_num = Utils.GetStrToolInstance().richTextAdapter(extInfo,cc.p(desSize.x - 20,24),cc.p(1,9999))
    content_size = cc.p(desSize.x - 20,row_num * 24)
    UIHelper.SetUISize(label_des_2,desSize.x - 20,content_size.y)
    
    
    label_des_2:SetTextStr(extInfo)
            
    infoHeight = infoHeight + label_des_2:GetSize().y + interval
    local btn_buy = wolf.UnitUIMgr:GetUINode(img_des_bg, "btn_buy")
    local rich_other = wolf.UnitUIMgr:GetUINode(img_des_bg, "rich_other")
    local btn_close = wolf.UnitUIMgr:GetUINode(panel_info_view, "btn_close")
    local disY = img_split:GetSize().y
    local minHeight = 0
    local x = 30
    print("data.buyInfo")
    print(data)
    if showType == "click" then
        if data.buyInfo.other_costs then
            richStr = Utils.GenerateHtmlStr(
                {tostring(data.buyInfo.other_costs.num), "new_zhanli", 24},
                {"         ", "new_common", 24}
                )
            
            local pic = data.buyInfo.other_costs.pic or UIicon.GetIcon(data.buyInfo.other_costs.type)
            local file = nil
            local scale = UIicon.GetScale(data.buyInfo.other_costs.type, 40)
            if data.buyInfo.other_costs.type == 1 and data.buyInfo.other_costs.itemId == 0 then
                file = "Data/Art/UI_new/icon_item.plist"
                pic = "icon_yuanbao"
                scale = 0.6
            else
                file = UIicon.GetFile(data.buyInfo.other_costs.type)
            end

            local icon1 = string.format(
            '<FRAME "file"=%s "scale"=%f>%s</FRAME>', 
            file, scale, pic)

            local pic = data.buyInfo.pic or UIicon.GetIcon(data.buyInfo.type)
            local file = nil
            local scale = UIicon.GetScale(data.buyInfo.type, 40)
            if data.buyInfo.type == 1 and data.buyInfo.itemId == 0 then
                file = "Data/Art/UI_new/icon_item.plist"
                pic = "icon_yuanbao"
                scale = 0.6
            else
                file = UIicon.GetFile(data.buyInfo.type)
            end
            local icon2 = string.format(
            '<FRAME "file"=%s "scale"=%f>%s</FRAME>', 
            file, scale, pic)
            richStr = icon1..richStr..icon2
            richStr = richStr..Utils.GenerateHtmlStr(
                {tostring(price), "new_zhanli", 24}
            )

        else
            richStr = Utils.GenerateHtmlStr(
                {"capital_building_upgrade_buy_res", "new_common", 24},
                {tostring(buyNum), "new_zhanli", 24},
                {"store_buy_tip_1", "new_common", 24}
                )
            local buyInfo = data.buyInfo
            if not buyInfo.type then
                buyInfo = data.buyInfo[1]
            end
            if buyInfo.not_show_title then
                richStr = ""
            end

            

            local pic = buyInfo.pic or UIicon.GetIcon(buyInfo.type)
            local file = nil
            local scale = UIicon.GetScale(buyInfo.type, 40)
            

            if buyInfo.type == 1 and buyInfo.itemId == 0 then
                file = "Data/Art/UI_new/icon_item.plist"
                pic = "icon_yuanbao"
                scale = 0.6
            else
                file = UIicon.GetFile(buyInfo.type)
            end
            buyInfo = data.buyInfo[2]

            if buyInfo then
                local _other = { pic = buyInfo.pic or UIicon.GetIcon(buyInfo.type),scale = UIicon.GetScale(buyInfo.type, 40)}
                if buyInfo.type == 1 and buyInfo.itemId == 0 then
                    _other.file = "Data/Art/UI_new/icon_item.plist"
                    _other.pic = "icon_yuanbao"
                    _other.scale = 0.6
                else
                    _other.file = UIicon.GetFile(buyInfo.type)
                end

                local icon = string.format(
                '<FRAME "file"=%s "scale"=%f>%s</FRAME>', 
                file, scale, pic)
                richStr = richStr..icon
                richStr = richStr..Utils.GenerateHtmlStr(
                    {tostring(price), "new_zhanli", 24}
                )

                icon = string.format(
                '<FRAME "file"=%s "scale"=%f>%s</FRAME>', 
                _other.file, _other.scale, _other.pic)

                richStr = richStr..icon
                richStr = richStr..Utils.GenerateHtmlStr(
                    {tostring(buyInfo.num), "new_zhanli", 24}
                )
            else
                buyInfo = data.buyInfo[1] or data.buyInfo
                if buyInfo.type == 1 and buyInfo.itemId == 0 then
                    file = "Data/Art/UI_new/icon_item.plist"
                    pic = "icon_yuanbao"
                    scale = 0.6
                else
                    file = UIicon.GetFile(buyInfo.type)
                end

                local icon = string.format(
                '<FRAME "file"=%s "scale"=%f>%s</FRAME>', 
                file, scale, pic)
                richStr = richStr..icon
                richStr = richStr..Utils.GenerateHtmlStr(
                    {tostring(price), "new_zhanli", 24}
                )

            end

            
        end

        rich_other:SetTextStr(richStr)
        UIbtn.MakeBtn(btn_buy, "san_slg_common_buy", function ( ... )
            buyFunc()
            UIInfoTip.HideUIInfoTipView()
        end)
        
        btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Release,function ( )
            UIInfoTip.HideUIInfoTipView()
        end)
        infoHeight = infoHeight + 10 + rich_other:GetSize().y + 10 + btn_buy:GetSize().y + 10
        btn_buy:SetLocalPos(cc.p((desSize.x + 20) / 2 - btn_buy:GetSize().x / 2,10))
        rich_other:SetLocalPos(cc.p((desSize.x + 20) / 2 - rich_other:GetSize().x / 2 ,btn_buy:GetLocalPos().y + btn_buy:GetSize().y + 10))
        
        btn_close:SetLocalPos(cc.p(temp.x - 12 - btn_close:GetSize().x,temp.y - 12 + infoHeight - btn_close:GetSize().y))
        img_split:SetLocalPos(cc.p(10,rich_other:GetLocalPos().y + rich_other:GetSize().y + 5 ))

        rich_other:Show()
        btn_buy:Show()
        btn_close:Show()

        pos_view.x = wolf.SystemData:GetScreenW() / 2 - temp.x / 2
        pos_view.y = wolf.SystemData:GetScreenH() / 2 - (temp.y + infoHeight) / 2
        disY = 0
        x = 20
    else
        btn_buy:Hide()
        btn_close:Hide()
        rich_other:Hide()
    end
    UIHelper.SetUISize(img_des_bg,desSize.x + 30,infoHeight + 12)
    temp.y = temp.y + infoHeight

    --大小确定
    UIHelper.SetUISize(panel_info_view,temp.x - 10,temp.y - 10)
    UIHelper.SetUISize(img_bg,temp.x,temp.y)
    UIHelper.SetUISize(img_quality_bg,temp.x -10,temp.y - 10)

    --开始布局位置
    local pos = cc.p(8,temp.y - 17 - icon:GetSize().y)
    icon:SetLocalPos(pos)
    label_item_name:SetLocalPos(cc.p(25 + icon:GetSize().x,temp.y - 20 - label_item_name:GetSize().y))
    rich_item_have:SetLocalPos(cc.p(25 + icon:GetSize().x,pos.y))
    img_bg:SetLocalPos(cc.p(-5,-5))

    img_des_bg:SetLocalPos(cc.p(0,0))
    label_des_1:SetLocalPos(cc.p(x,infoHeight - interval - label_des_1:GetSize().y))
    label_des_2:SetLocalPos(cc.p(x,label_des_1:GetLocalPos().y - interval - disY - interval - label_des_2:GetSize().y))

    img_quality_bg:SetLocalPos(cc.p(0,temp.y - 10 - img_quality_bg:GetSize().y))

    if disY == img_split:GetSize().y then
        img_split:SetLocalPos(cc.p(10,label_des_1:GetLocalPos().y - interval - img_split:GetSize().y))
    end

    -- pos_view.x = math.min(pos_view.x,wolf.SystemData:GetScreenW() - temp.x)
    -- pos_view.y = math.min(pos_view.y,wolf.SystemData:GetScreenH() - temp.y)
    UIInfoTip.SetViewPos( pos )
    -- panel_info_view:SetWorldPos(pos_view)

    wolf.UnitUIMgr:GetInstance():ShowUI(view)
    wolf.UnitUIMgr:GetInstance():ToTop(view)

    local btn_mask = wolf.UnitUIMgr:GetUINode(layout, "btn_mask")
    btn_mask:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,UIInfoTip.HideItemTip)
    btn_mask:Show()

    local img_quality_top_bg = wolf.UnitUIMgr:GetUINode(panel_info_view, "img_quality_top_bg")
    img_quality_top_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(quality))
    UIHelper.SetUISize(img_quality_top_bg,temp.x - 5,100)
    img_quality_top_bg:SetLocalPos(cc.p(0,temp.y - 105))

    local label = wolf.UnitUIMgr:GetUINode(view, "Layout_tips_view/label")
    label:Show()
end

function UIInfoTip.HideUIInfoTipView( )
    if UIInfoTip.view then
        wolf.UnitUIMgr:GetInstance():HideUI(UIInfoTip.view)
    end
    UIInfoTip.showInfo = {}
end
