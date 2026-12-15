--部队秀管理
SArmyMgr = SArmyMgr or {}
SArmyMgr.__name = "SArmyMgr"

--四支部队
function SArmyMgr.Init()

end

function SArmyMgr.Free()
	SArmyMgr.FreeNode()
end

function SArmyMgr.Start()
	SArmyMgr.armylist1 = {}
	SArmyMgr.armylist2 = {}
end

function SArmyMgr.ShowXiangYangArmies()
	local index = 0
	for i,v in ipairs(ShowCfg.armylist1) do
	local sarmy = SArmyModel.new(v)
		sarmy:SetPostion(v.pos)
		table.insert(SArmyMgr.armylist1,sarmy)
		sarmy:DoMoveAction(v.time,v.to,1)
		Utils.Delay(function ()
			index = index + 1
			for i=1,5 do
				SCityMgr.PlayFightFire(i)
			end
			if index == 4 then
				SMapMgr.ShowTeach(1)
			end
		end,v.time-0.3)
	end
end

function SArmyMgr.ShowGYLArmies()
	local limit = 0
	SArmyMgr.timer = wolf.TimerMgr:GetInstance():CreateTimer(function() 
		if limit <= ShowCfg.armylist2.limit then
			SSpriteMgr.TestPush() 
			limit = limit + 1
		else
			wolf.TimerMgr:GetInstance():RemoveTimer(SArmyMgr.timer)
			SArmyMgr.timer = nil
			SMapMgr.ShowTeach(4)
		end
	end, 0.2, false)
end

function SArmyMgr.Over()
	SArmyMgr.FreeNode()
end

function SArmyMgr.FreeNode()
	if SArmyMgr.armylist1 then
		for k,v in pairs(SArmyMgr.armylist1) do
			v:Free()
		end
		SArmyMgr.armylist1 = nil
	end
	if SArmyMgr.armylist2 then
		for k,v in pairs(SArmyMgr.armylist2) do
			v:Free()
		end
		SArmyMgr.armylist2 = nil
	end

	if SArmyMgr.timer then
		wolf.TimerMgr:GetInstance():RemoveTimer(SArmyMgr.timer)
		SArmyMgr.timer = nil
	end
end



