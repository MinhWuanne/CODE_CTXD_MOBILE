ActivityMgr = tableEx("ActivityMgr",ActivityMgr)

function ActivityMgr.Init()
	ActivityMgr.operationQueue = {}
	ActivityMgr.jump_type = nil
    ActivityMgr.cur_type = nil
    ActivityMgr.cur_control = nil
    --
    ActivityMgr.JEWEL_STORE_IGNORE = false
end

function ActivityMgr.Free()
    ActivityMgr.operationQueue = nil
    ActivityMgr.jump_type = nil
    ActivityMgr.cur_type = nil
    ActivityMgr.cur_control = nil
    --
    ActivityMgr.JEWEL_STORE_IGNORE = false
end

function ActivityMgr.Start(typeId, activityTitle)
	Utils.SetLogTagEnable("Activity",false)
    
    ActivityMgr.dataMgr = require("src.app.activity.data.ActivityData").new()
    
    ActivityMgr.constant = require "src.app.activity.data.ActivityConstant"

    ActivityMgr.topCtrl = require("src.app.activity.control.ActivityTopCtrl").new()
    ActivityMgr.topCtrl:Start()
    if activityTitle then
    	ActivityMgr.LoadActivitiesByTitle(activityTitle)
    else
    	ActivityMgr.LoadActivities(typeId)
    end
    
end

function ActivityMgr.Over()
    if ActivityMgr.cur_control then
		ActivityMgr.cur_control:Over()
	end
    if ActivityMgr.view then
	   	ActivityMgr.view:Destory()
	end
	if ActivityMgr.topCtrl then
		ActivityMgr.topCtrl:Over()
		ActivityMgr.topCtrl = nil
	end

	if ActivityMgr.dataMgr then
		ActivityMgr.CheckPseudoRed()
	end

	ActivityMgr.view = nil
    ActivityMgr.dataMgr = nil
    ActivityMgr.cur_control =  nil
    ActivityMgr.defaultType = nil
    ActivityMgr.cur_type = nil
end

function ActivityMgr.CheckShow(typeId)
	local datas = ActivityMgr.dataMgr:GetDatas()

	ActivityMgr.view = require("src.app.activity.view.ActivityView").new()
	UITitle.SetTitle("ActivityMgr","activty.layout",0,"title_activity")
	ActivityMgr.GetAllActivities(typeId)
end

function ActivityMgr.LoadActivities(typeId,isRefresh)
	ActivityMgr.operationQueue[#ActivityMgr.operationQueue + 1] = function() ActivityMgr.CheckShow(typeId,isRefresh) end
	ActivityMgr.dataMgr:LoadActivies()
end

function ActivityMgr.GetAllActivities(typeId,isRefresh)
	local datas = ActivityMgr.dataMgr:GetDatas()
	if datas then
		ActivityMgr.view:SetActivitiesItem(typeId, datas)
		TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueInActivity)
		if isRefresh then
			local idx = ActivityMgr.view:GetIdxByTypeId(typeId)
			print("GetAllActivities")
			ActivityMgr.ChangeActivity(idx)
		end
	else
		MessageInfo.ShowMsgError("activity_unopen_tip")
	end
end

function ActivityMgr.CheckShowByTitle(activityTitle)
	local datas = ActivityMgr.dataMgr:GetDatas()
	print("CheckShowByTitle")
	print(datas)
	local idx = nil
	local typeId = nil
	for i=1,#datas do
		local title = datas[i].activityTitle
		if title == activityTitle then
			typeId = datas[i].typeId
			break
		end
	end
	ActivityMgr.view = require("src.app.activity.view.ActivityView").new()
	UITitle.SetTitle("ActivityMgr","activty.layout",0,"title_activity")
	ActivityMgr.GetAllActivities(typeId)
end

function ActivityMgr.LoadActivitiesByTitle(activityTitle)
	ActivityMgr.operationQueue[#ActivityMgr.operationQueue + 1] = function() ActivityMgr.CheckShowByTitle(activityTitle) end
	ActivityMgr.dataMgr:LoadActivies()
end

function ActivityMgr.ChangeActivity( idx )
	local data = ActivityMgr.dataMgr:GetDataByIdx(idx)
	if 5 ~= data.typeId and 6 ~= data.typeId and data.typeId == ActivityMgr.cur_type then
		return
	end

	if ActivityMgr.cur_control then
		ActivityMgr.cur_control:Over()
	end
	ActivityMgr.cur_control = nil
	
	ActivityMgr.view:SetActivityTitle(data.activityTitle)
	local file = ActivityMgr.constant.GetActivityFileName(data.typeId)
	if not file then
		MessageInfo.ShowMsgError("没有该活动，活动id为:"..data.typeId)
		return
	end

	ActivityMgr.dataMgr:SetPseudoRed(idx,false)

	ActivityMgr.cur_control = require (file).new(idx)
	ActivityMgr.cur_type = data.typeId
end


function ActivityMgr.SetTime( time )
	ActivityMgr.view:SetActivityTimer(time)
end

function ActivityMgr.TimeOver( )
	PageMgr.CloseMgr()
end

function ActivityMgr.RefrshRD( sign )

	if ActivityMgr.view then
		ActivityMgr.view:RefrshRD(sign)
	end
end

function ActivityMgr.CheckPseudoRed( )
	local datas = ActivityMgr.dataMgr:GetDatas() or {}
	local isShowPseudoRed = false
	for i=1,#datas do
		local data = datas[i]
		if data.isShowPseudoRed then
			isShowPseudoRed = true
			break
		end
	end
	PlayerData.SetPseudoRed(isShowPseudoRed)
end
--[[
	+state [4]
+data+leftMilsec [135623741]
     +activityId [20]
     +isShowPseudoRed [true]
     +activityType [period]  
]]
function ActivityMgr.CheckUpDateAcitityList( push_info )
	if not ActivityMgr.view then
		return
	end
	local act_id = push_info.activityId
	local datas = ActivityMgr.dataMgr:GetDatas()
	local isUpdate = false

	for i=1,#datas do
		local data = datas[i]
		if data.activityId == act_id then
			isUpdate = true
			break
		end
	end

	if isUpdate then
		if ActivityMgr.cur_control then
			ActivityMgr.cur_control:Over()
			ActivityMgr.cur_control = nil
		end
		ActivityMgr.LoadActivities(ActivityMgr.cur_type,true)
		ActivityMgr.cur_type = nil
	end
end

function ActivityMgr.NetWorkDidOver()
	if ActivityMgr.operationQueue[1] then
		local cal = ActivityMgr.operationQueue[1]
		cal()
		table.remove(ActivityMgr.operationQueue,1)
	end 
end
