require "src.app.redpoint.RedPointCfgNew"
require "src.app.redpoint.RedPointModel"
require "src.app.redpoint.RedPointPool"

--红点管理
RedPointMgr = RedPointMgr or {}
---------------------------------------------------------------

function RedPointMgr.Init()
	RedPointPool.Init()
	RedPointMgr.RemoveAllEvent()
	RedPointMgr.actEvents = {}
	RedPointMgr.InitRedTree()
    --
	-- --红点日志
	-- RedPointMgr.loglist  = {}
	-- --初始化日志
	-- RedPointMgr.initlog  = {}
end

function RedPointMgr.Free()
	RedPointPool.Free()
	RedPointMgr.ClearTree()
 --    --
	-- RedPointMgr.loglist  = nil
	-- RedPointMgr.initlog  = nil
end

function RedPointMgr.Start()
end

function RedPointMgr.Over()
end

function RedPointMgr.ReLogin()
	RedPointMgr.Free()
	RedPointMgr.Init()
end

-------------------------------------------Tree---------------------------------------------
function RedPointMgr.GetRedTreeInstance(  )
	if not RedPointMgr.tree then
		RedPointMgr.InitRedTree()
	end
	return RedPointMgr.tree
end

function RedPointMgr.InitRedTree( )
	if RedPointMgr.tree then
		return
	end
	RedPointMgr.tree = require("src.app.redpoint.RedPointTree").new()
	RedPointMgr.tree:InitNodes()
end

function RedPointMgr.ClearTree( )
	RedPointMgr.tree:ClearNodeDatas()
end
-------------------------------------------Private-------------------------------------------


-------------------------------------------Public-------------------------------------------
--初始化红点数据
function RedPointMgr.InitList(datalist)
 	RedPointMgr.tree:InitNodeDatas(datalist)
end

--重連(只操作数据)
function RedPointMgr.ReloadList(datalist)
	print("reconnect rp")	
	if datalist == nil then
		print("service rp = nil")
		return 
	end
    
	--1.销毁旧数据
    RedPointMgr.Free()
	RedPointMgr.Init()

	--2.重新构建数据
	RedPointMgr.InitList(datalist)	

	-- --3.同步PageList
	-- local page = PageMgr.GetCurMgrName()
	-- if page == "HeroMgr" then
	-- 	HeroMgr.UpdateHeroRp()
	-- elseif page == "EquipmentMgr" then
	-- 	EquipmentMgr.UpdateHeroRp()
	-- else 
	-- 	RedPointMgr.UpdatePageRp(page)
	-- end

	--4.更新当前所在页面
	MainUI.CheckHornorGuideTips()
end

--推送
function RedPointMgr.ItemPush(pushdata)	
	-- RedPointMgr.RecordLog(pushdata, "Push")
	-- RedPointMgr.Log("服务器推送数据", pushdata)
	print("服务器推送红点数据")
	print(pushdata)
	RedPointMgr.tree:UpdateNodeData(pushdata)
	RedPointMgr.ActEvents()
end

function RedPointMgr.GetStateByType(type,args)
	return RedPointMgr.tree:IsRed(type,args)
end

-------------------------------------------Event-------------------------------------------
function RedPointMgr.ActEvent( tp,args )
	local event = RedPointMgr.GetEvent(tp,args)
	event:Refresh()
end

function RedPointMgr.ActEvents()
	for i=1,#RedPointMgr.actEvents do
		local event = RedPointMgr.actEvents[i]
		event:Refresh()
	end
	RedPointMgr.GetEvent()
end

function RedPointMgr.GetEvent( type, args )
	local event = nil
	for i=1,#RedPointMgr.actEvents do
		event = RedPointMgr.actEvents[i]
		if event.type == type and event:IsCompareArgs(args) then
			break
		end
		event = nil
	end
	return event
end

function RedPointMgr.RemoveOneEvent( tp,args )
	for i=1,#RedPointMgr.actEvents do
		local event = RedPointMgr.actEvents[i]
		if event.type == tp and event:IsCompareArgs(args) then
			table.remove(RedPointMgr.actEvents,i)
			event:Over()
			break
		end
	end
end

function RedPointMgr.RemoveAllEvent( )
	if not RedPointMgr.actEvents or #RedPointMgr.actEvents < 1 then
		return
	end
	for i=1,#RedPointMgr.actEvents do
		local event = RedPointMgr.actEvents[i]
		event:Over()
		event = nil
	end
	RedPointMgr.actEvents = {}
end

--添加红点监听(如果界面管理者能及时的监听界面跳转，界面刷新,name完全可以不必要)
function RedPointMgr.AddRdEvent(name, type, args, parent,immediately)
	local event = RedPointMgr.GetEvent(type,args)
	if event then
		event:Refresh()
	else
		local node = RedPointMgr.tree:GetNodeByType(type)
		event = require("src.app.redpoint.RedPointEvent").new(type,node)
		event:SetData(args)
		event:SetViewParent(parent)
		RedPointMgr.actEvents[#RedPointMgr.actEvents + 1] = event
	end
	if immediately then
		event:Refresh()
	end
end

--更新指定页面红点
function RedPointMgr.UpdatePageRp(name, id, heroVid, bagId, chariotVid)
	RedPointMgr.ActEvents()
end

--切换界面
function RedPointMgr.ClearPageRp(name)
	
	if name == "HeroLvUpgradeView"    then return end
	if name == "ConvertHeroPieceView" then return end
	RedPointMgr.RemoveAllEvent()
end

--获取活动状态列表
function RedPointMgr.GetActiveStateByType(type,args)
	return RedPointMgr.GetStateByType(type,args)
end



--获取活动状态
function RedPointMgr.GetActiveState()
	local carefx = SdkMgr.CallGetShareEnable()
	local state = RedPointMgr.GetStateByType(RedPointType.HuoDong)
	return state
end

--获取英雄宿命红点
function RedPointMgr.GetHeroFriendShipRp(heroid)
	local state = RedPointMgr.GetStateByType(RedPointType.YingXiongSuMingTab,{heroVid = heroid})
	return state
end

---------------------------------------------------------------

--养成模块
--更新页面后更新当前选中项(刷新英雄升级)
function RedPointMgr.UpdateSelect(tp, id)

end

--在HeroLv中英雄切换
function RedPointMgr.SelectHeroLv(heroVid)
	RedPointMgr.ActEvents()
end

--在EquipmentView中装备切换
function RedPointMgr.ClearEquipRp()
	RedPointMgr.RemoveAllEvent()
end

--在EquipmentView中英雄切换
function RedPointMgr.ClearHeroRp()
	RedPointMgr.RemoveAllEvent()
end

--英雄列表中boxhide归还红点
function RedPointMgr.ReturnHeroRpById(tp, heroVid)
	RedPointMgr.RemoveOneEvent(tp,{["heroVid"] = heroVid})
end

--战车列表中boxhide归还红点
function RedPointMgr.ReturnChitRpById(tp, chitId)
	RedPointMgr.RemoveOneEvent(tp,{["chariotVid"] = chitId})
end

--清理英雄列表所有的红点
function RedPointMgr.ReturnAllHeroRp(tp, heros_array)
	for i=1,#heros_array do
		RedPointMgr.RemoveOneEvent(tp,{["heroVid"] = heros_array[i].heroVid})
	end
	-- RedPointMgr.RemoveOneEvent(tp)
end

---------------------------------------------------------------

--检查主城入口的红点
function RedPointMgr.CheckCaptialRp()
	MainUI.SetMainBtnRed()
end

--获取主城的红点
function RedPointMgr.GetCaptialState()
	if PlayerData.player_lv < 2 then return false end
	for k,buildId in pairs(RedPointZhuCheng) do
        if RedPointMgr.GetBuildState(buildId) then
        	return true
        end
    end
    return false
end

--获取主城建筑红点状态
function RedPointMgr.GetBuildState(buildId)
	local tp = nil
	for k,v in pairs(RedPointZhuCheng) do
		if v == buildId then
			tp = k
			break
		end
	end
	local result = RedPointMgr.GetStateByType(tp)
	return result
end

--设置祭祀建筑的状态(不允许外部修改红点状态)
-- function RedPointMgr.SetBuildState(buildId,state)
-- 	RedPointMgr.hmlist[buildId] = state
-- end

--获取商店的状态
function RedPointMgr.GetStoreState(storeId)
	return RedPointMgr.GetStateByType(tp)
end

--获取功能红点状态(非养成)
function RedPointMgr.GetFuncState(tp)
	return RedPointMgr.GetStateByType(tp)
end

---------------------------------------------------------------

function RedPointMgr.RecordLog(pushdata,cmd)

end

function RedPointMgr.UploadLog()

end

function RedPointMgr.LogCfgList()

end

function RedPointMgr.Log(tag,args1,args2,args3,args4,args5)

end

function RedPointMgr.Log1(msg)

end

function RedPointMgr.LogModel(tag,model,goal)

end

function RedPointMgr.Test()

end

