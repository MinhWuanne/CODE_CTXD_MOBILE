RaceLampMgr = RaceLampMgr or {}

RaceLampMgr.info_list = {}
RaceLampMgr.isRun = false
RaceLampMgr.distance = 0   -- 移动的距离
RaceLampMgr.speed = 60     -- 每秒钟移动距离

function RaceLampMgr.Init()
    print('RaceLampMgr.Init')
    --
    RaceLampMgr.ROOT = display.newNode()
    display.getRootTop():AddChild(RaceLampMgr.ROOT)
    --
    RaceLampMgr.race_lamp = wolf.UnitUIMgr:CreateUITemplate("race_lamp_layout")
    RaceLampMgr.ROOT:AddChild(RaceLampMgr.race_lamp)
    RaceLampMgr.race_lamp:Hide()
end

function RaceLampMgr.Free()
    print('RaceLampMgr.Free')
    --
    RaceLampMgr.ROOT = nil
end

local function ContentAction(node, delay, t_Pos, callback)
	local move = wolf.DoMoveBy:Create(delay, t_Pos)
	local callfunc = wolf.DoCallFunc:Create(callback)
	local action = node:RunAction(wolf.DoSequence:Create(move, callfunc))

	local function RunOver()
		RaceLampMgr.isRun = false
		RaceLampMgr.ShowRaceLamp()
	end
	action:AddEventLua(Evt.Evt_Core_DoAction_Over, RunOver)
	return action
end

function RaceLampMgr.AddRaceLampInfo(data)
	table.insert(RaceLampMgr.info_list, data)
	RaceLampMgr.ShowRaceLamp()
end

function RaceLampMgr.ShowRaceLamp()
	if RaceLampMgr.isRun then return end
	local data = table.remove(RaceLampMgr.info_list, 1)
	if not data or not data.content or "" == data.content then return end
	local content = data.content or ""
	RaceLampMgr.isRun = true

	local clip     = wolf.UnitUIMgr:GetUINode(RaceLampMgr.race_lamp, "info_root/clip")
	local lbl_info = wolf.UnitUIMgr:GetUINode(RaceLampMgr.race_lamp, "info_root/clip/lbl_info")
	lbl_info:SetTextStr(content)
	local c_size = lbl_info:GetContentSize()
	UIHelper.SetUISize(lbl_info, c_size.x)

	local s_posX = clip:GetSize().x
	local t_posX = -c_size.x-clip:GetSize().x
	RaceLampMgr.distance = math.abs(t_posX-s_posX)
	local delay = RaceLampMgr.distance/RaceLampMgr.speed
	lbl_info:SetLocalPos(cc.p(s_posX, 0))
	--
	RaceLampMgr.race_lamp:Show()
	ContentAction(lbl_info, delay, cc.p(t_posX, 0), function() RaceLampMgr.race_lamp:Hide() end)
end