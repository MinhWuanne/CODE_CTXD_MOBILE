local UIDialogRewardInfo = class("UIDialogRewardInfo",require "src.app.common.view.UIDialogNew")

function UIDialogRewardInfo:ctor()
    self.super.ctor(self, DialogType.tishi)
    self.datas = nil
end

function UIDialogRewardInfo:Start(datas , isHelp , title,footIcon, closeCallback)
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/ui_dialog_reward_info.layout",true)
    self.root = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/panel_root")
    self.bg = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/panel_root/img_bg")
    self.datas = datas

    if isHelp then
    	UIHelper.SetUISize(self.root,nil,307)
    	local label_tip = wolf.UnitUIMgr:GetUINode(self.root, "label_tip")
    	label_tip:Hide()
    	local panel = wolf.UnitUIMgr:GetUINode(self.root, "panel")
    	local pos = panel:GetLocalPos()
    	panel:SetLocalPos(cc.p(pos.x,pos.y - 195))
    end

    if isHelp then
    	self.datas = {clone(datas[1])}
    	self.datas[1].name = "seven_rewards_help_title"
    	local temp = {self.datas[1].tasks[1]}
    	self.datas[1].tasks = temp
    end

    
    -- footIcon = footIcon or "tanchuang_jiang"
    -- self:SetFootIcon(footIcon)
    self.page = wolf.UnitUIMgr:GetUINode(self.root, "panel/page")
    self.page:Show()

    self.panel_src_bg = wolf.UnitUIMgr:GetUINode(self.root, "panel/panel_src_bg")
    self.panel_src_bg:Hide()

    self.super.Start(self, self.root, true, true, nil, false, false, self.bg)
    self:SetTitle(title)

    GuideMgr.CheckShow()
    self.isHelp = isHelp
    self._closeCallback = closeCallback
    self:SetPageContent()
end

function UIDialogRewardInfo:SetPageContent( )
	local count = #self.datas
	self.page:ClearPage()
	local title = nil
	local num_task = 0
	local data = nil
	local task = nil

	for i=1,count do
		data = self.datas[i]
		title = data.name
		task = data.tasks
		num_task = #task
		for i=1,num_task do
			self:AddPageItem(task,i,title)
		end
	end
	local lenth = self.page:GetScrollLength()
	if lenth > 0 then
		self.panel_src_bg:Show()
	end
end

function UIDialogRewardInfo:AddPageItem( datas,idx,title )
	local data = datas[idx]
	local item = self:GetItem(data,title)
	self.page:AddPage(item)

end

function UIDialogRewardInfo:GetItem( data,title )
	local item = wolf.UnitUIMgr:CreateUITemplate("seven_tip")
	local size = item:GetSize()
	size.y = 0
	local label_title = wolf.UnitUIMgr:GetUINode(item, "label_title")
	label_title:Show()
	wolf.UnitUIMgr:GetUINode(item, "label_title_help"):Hide()
	label_title:SetTextStr(title)
	if self.page:GetPageNum() ~= 0 then
		size.y = size.y + 40
	end
	size.y = size.y + label_title:GetSize().y
	local img_name = "qiri_huawen2"
	local temp_name = "common_item_90"
	if self.isHelp then
		img_name = "qiri_huawen"
		temp_name = "common_item_120"
		label_title:Hide()
		label_title = wolf.UnitUIMgr:GetUINode(item, "label_title_help")
		label_title:Show()
		local rewardsNum = data.rewardNum or 0
		if rewardsNum == 0 then
			rewardsNum = #data.rewardList
		end
		local label_des_1 = wolf.UnitUIMgr:GetUINode(item, "label_des_1")
		local reward_tip = string.format(wolf.TranslateMgr:GetInstance():GetText("seven_seven_day_reward_tip_1"),
        wolf.TranslateMgr:GetInstance():GetText("battle_begin_fog_level_"..#data.rewardList),
        wolf.TranslateMgr:GetInstance():GetText("battle_begin_fog_level_"..rewardsNum))

		label_des_1:SetTextStr(reward_tip)
		size.y = size.y + label_des_1:GetSize().y

		local rewards = nil
		if #data.rewardList >= 4 then
			rewards = data.rewardList
		else
			rewards = {}
			rewards[1] = data.rewardList[1]

			if data.rewardList[2] then
				rewards[2] = data.rewardList[2]
			else
				rewards[2] = data.rewardList[1]
			end

			if data.rewardList[3] then
				rewards[3] = data.rewardList[3]
			else
				rewards[3] = data.rewardList[1]
			end

			if data.rewardList[4] then
				rewards[4] = data.rewardList[4]
			else
				rewards[4] = data.rewardList[1]
			end
		end

		reward_tip = string.format(wolf.TranslateMgr:GetInstance():GetText("seven_seven_day_reward_tip_2"),
        rewards[1].name,
        rewards[2].name,
        rewards[3].name,
        rewards[4].name)

		local label_des_2 = wolf.UnitUIMgr:GetUINode(item, "label_des_2")
		label_des_2:SetTextStr(reward_tip)
		size.y = size.y + label_des_2:GetSize().y
	end

	local rewards = data.rewardList
	local row = math.ceil(#rewards / 4)
	local interval = cc.p(0,10)
	local node_item = wolf.UnitUIMgr:CreateUITemplate(temp_name)--
	local height_panel = row * (node_item:GetSize().y * 1.45 ) + interval.y * (row - 1)
	size.y = size.y + height_panel

	local nodes = {}
	local panel = wolf.UnitUIMgr:GetUINode(item, "panel_items")
	UIHelper.SetUISize(panel,nil,height_panel)
	UIHelper.SetUISize(item,nil,size.y)
	panel:SetLocalPos(cc.p(0,15))

	local img_top_line = wolf.UnitUIMgr:GetUINode(item, "img_top_line")
	local offset = 10
	local start_y = size.y - 10
	if self.page:GetPageNum() == 0 then
		img_top_line:Hide()
		offset = 0
		start_y = size.y + 10
		panel:SetLocalPos(cc.p(0,0))
	end
	img_top_line:SetLocalPos(cc.p(img_top_line:GetLocalPos().x, start_y - img_top_line:GetSize().y))

	label_title:SetLocalPos(cc.p(size.x / 2 - label_title:GetSize().x / 2, img_top_line:GetLocalPos().y - offset  - label_title:GetSize().y))

	if self.isHelp then
		label_title:SetLocalPos(cc.p(size.x / 2 - label_title:GetSize().x / 2, size.y - offset - label_title:GetSize().y))
		img_top_line:SetLocalPos(cc.p(img_top_line:GetLocalPos().x, label_title:GetLocalPos().y - 10 - img_top_line:GetSize().y))
		img_top_line:Show()
		local label_des_1 = wolf.UnitUIMgr:GetUINode(item, "label_des_1")
		local pos = label_des_1:GetLocalPos()
		label_des_1:SetLocalPos(cc.p(pos.x, img_top_line:GetLocalPos().y - 10 - label_des_1:GetSize().y))
		local label_des_2 = wolf.UnitUIMgr:GetUINode(item, "label_des_2")
		pos = label_des_2:GetLocalPos()
		label_des_2:SetLocalPos(cc.p(pos.x, label_des_1:GetLocalPos().y - 8 - label_des_2:GetSize().y))
		size.x = size.x + 40
		panel:SetLocalPos(cc.p(0,-40))
	end

	local img_line_left = wolf.UnitUIMgr:GetUINode(item, "img_line_left")
	img_line_left:SetImageInfo(img_name)
	img_line_left:SetLocalPos(cc.p(img_line_left:GetLocalPos().x, label_title:GetLocalPos().y + label_title:GetSize().y / 2 - img_line_left:GetSize().y / 2))

	local img_line_right = wolf.UnitUIMgr:GetUINode(item, "img_line_right")
	img_line_right:SetImageInfo(img_name)
	img_line_right:SetLocalPos(cc.p(img_line_right:GetLocalPos().x, label_title:GetLocalPos().y + label_title:GetSize().y / 2 - img_line_right:GetSize().y / 2))

	for i=1,#rewards do
		local node_item = wolf.UnitUIMgr:CreateUITemplate(temp_name)
		local temp = UIicon.EquipmentReplicaData(rewards[i])
		
		if self.isHelp then
			temp.num =  rewards[i].num
		end
		temp.usename = true
		temp.intro = rewards[i].intro
		if rewards[i].heroInfo then
            temp.pic = rewards[i].heroInfo.pic
            local hero_datas = Config.GetDataWithId("hero", "champ_id")
            temp.quality = tonumber(hero_datas[tostring(rewards[i].heroInfo.champId)].aptitude)
        end

		UIicon.SetItem(node_item, temp)
		nodes[#nodes + 1] = node_item
		panel:AddChild(node_item)
	end 

	self:LayoutNodes(nodes,interval,cc.p(size.x,height_panel))
	
	return item
end

--模板的大小少算了name的大小，所以要偏移
function UIDialogRewardInfo:LayoutNodes( nodes, interval, totalSize )
	local node_count = #nodes
	local node_size = nodes[1]:GetSize()
	node_size.y = node_size.y + 10

	local node = nil
	local offset = {x=80,y=0}

	if self.isHelp then
		offset.x = 30
	end

	totalSize.x = totalSize.x - offset.x * 2
	interval.x = (totalSize.x - node_size.x * 4) / 5
	-- if #nodes > 4 then
	-- 	offset = 30
	-- end
	local pos = cc.p(offset.x + interval.x,totalSize.y - offset.y - node_size.y)
	if self.isHelp then
		pos.x = pos.x - 20
	end
	for i=1,node_count do
		node = nodes[node_count - i + 1]
		node:SetLocalPos(pos)
		pos.x = pos.x + node_size.x + interval.x

		if i % 4 == 0 then
			pos.y = pos.y - 30 - interval.y - node_size.y 
			pos.x = offset.x + interval.x
		end
	end
end

function UIDialogRewardInfo:Over()
    if self.isPlaying then
        self:_StopAnim()
    end
    self.super.Over(self)
end

function UIDialogRewardInfo:OnHideOver()
    self.super.OnHideOver(self)
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)

    if self._closeCallback then
    	return self._closeCallback(self.selects)
    end

end

function UIDialogRewardInfo:_StartAnim(rewardNum)
    local function PlayBeforeBox(callback)
        if callback then callback() end
    end

    local function PlayBox(callback)
        self.timerPlayRewardItem = wolf.TimerMgr:GetInstance():CreateTimer(function()
            self._PlayOneRewards()
        end, 0.3, false)
    end

    local function PlayAfterBox(callback)
    end

    PlayBeforeBox(PlayBox(PlayAfterBox(function()
        self.isPlaying = false
    end)))

    self.isPlaying = true
end

function UIDialogRewardInfo:_StopAnim()
    if self.timerPlayRewardItem then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timerPlayRewardItem)
        self.timerPlayRewardItem = nil
    end

    self.isPlaying = false
end

function UIDialogRewardInfo:_PlayOneRewards()
end

--获取确认以电脑的按钮
function UIDialogRewardInfo:GetConfirmBtn()
    return wolf.UnitUIMgr:GetUINode(self.root, "Btn_ok/btn")
end


return UIDialogRewardInfo