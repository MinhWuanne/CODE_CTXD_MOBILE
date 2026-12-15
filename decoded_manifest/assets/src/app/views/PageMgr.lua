--页面管理API
require "src.app.views.PEvent"
require "src.app.views.PCore"
require "src.app.views.PResc"
PageMgr =  PageMgr or {}

--页面显销属性(Mgr和View)(每个Mgr都会配置,由写Mgr的人员配置,View默认HOLD)
--当AMgr->BMgr,AMgr的活动状态由自身的ACTIVE控制
PageMgr.ACTIVE = {
    NONE = 1, --无属  (外在可影响)
    HIDE = 2, --隐藏  (外在不可影响,一定是隐藏)
    OVER = 3, --销毁  (外在不可影响,一定是销毁)
    HOLD = 4, --保持  (外在不可影响,不隐藏不销毁)
}

function PageMgr.Init()
	PCore.Init()
end

function PageMgr.Free()
	PCore.Free()
end

function PageMgr.Update(delta)
	PResc.Update(delta)
end

--进入场景
--name:场景name
--args:参数
--new :当前场景是TopScene,new=true重新创建该场景(战斗场景比较特殊不做处理)
function PageMgr.EnterScene(scenename,startargs,enterback,restart)
	PCore.EnterScene(scenename,startargs,enterback,restart)
	RedPointMgr.CheckCaptialRp()
end

--返回场景
function PageMgr.BackScene(recoverypage)
	PCore.BackScene(recoverypage)
end

--打开场景主Mgr
function PageMgr.OpenMainMgr(mgrname)
	PCore.OpenMainMgr(mgrname)
	--
	EventMgr.Dispatch(Evt.Evt_Scene_Show, PageMgr.GetCurSceneName())
end

--关闭场景主Mgr
function PageMgr.CloseMainMgr()
	print("PageMgr.CloseMainMgr")
	return PCore.CloseMainMgr()
end

function PageMgr.SetTitleMode(mode)
	PCore.SetTitleMode(mode)
end

--打开View
function PageMgr.OpenView(pagepath,startargs,ctorargs,closelast)
	PCore.OpenView(pagepath,startargs,ctorargs,closelast)
end

--关闭View
function PageMgr.CloseView(closeType,showlast)
	PCore.CloseView(closeType,showlast)
end

--打开Mgr
function PageMgr.OpenMgr(mgrname,startargs)
	PCore.OpenMgr(mgrname,startargs)
end

--关闭Mgr
function PageMgr.CloseMgr()
	PCore.CloseMgr()
end

--获取当前页面
function PageMgr.GetCurView()
	return PCore.GetCurView()
end

--获取当前的Mgr
function PageMgr.GetCurMgr()
	return PCore.GetCurMgr()
end

function PageMgr.GetSceneMgrName()
	return PCore.GetSceneMgrName()
end

--跳转到指定的Mgr|Scene
function PageMgr.GoTo(name,sargs)
	return PCore.GoTo(name,sargs)
end

--获取当前的Mgr的名字
function PageMgr.GetCurMgrName()
	return PCore.GetCurMgrName()
end

--获取当前的View的name
function PageMgr.GetCurViewName()
	return PCore.GetCurViewName()
end

--获取当前Sceen的name
function PageMgr.GetCurSceneName()
	return PCore.GetCurSceneName()
end

--获取当前的页面(可能是Mgr可能是View)
function PageMgr.GetCurPage()
	return PCore.GetCurPage()
end

--获取当前的页面的名字(可能是Mgr可能是View)
function PageMgr.GetCurPageName()
	return PCore.GetCurPageName()
end

--修改指定页面的参数(1.table页签切换参数改变)
--name:View 名称
--sargs:View Start的参数
function PageMgr.SetViewStartArags(name,sargs)
	PCore.SetViewStartArags(name,sargs)
end

--修改指定页面的参数
--name:Mgr 名称
--sargs:Mgr Start的参数
function PageMgr.SetMgrStartArags(name,sargs)
	PCore.SetMgrStartArags(name,sargs)
end

--设置mgr是否经历OnPause和OnResume
function PageMgr.SetMgrBackGround(mgrname,background)
	PCore.SetMgrBackGround(mgrname,background)
end

--关闭当前栈中的View
function PageMgr.CloseStackView(name)
    if PCore.curMgr then
       PCore.curMgr:CloseStackView(name)
    end
end

--关闭当前栈中的所有的View
function PageMgr.CloseStackViews()
    if PCore.curMgr then
       PCore.curMgr:CloseViews()
    end
end

--关闭指定Mgr下的View
function PageMgr.CloseMgrViews(mgrname)
    PCore.CloseMgrViews(mgrname)
end

--关闭当前栈中的Mgr
function PageMgr.CloseStackMgr(name)
    PCore.CloseStackMgr(name)
end

--获取View是否在栈中打开
function PageMgr.IsViewOpened(name)
	return PCore.IsViewOpened(name)
end

--获取Mgr是否在当前栈中打开
function PageMgr.IsMgrOpened(name)
	return PCore.IsMgrOpened(name)
end

--返回到已经打开的mgr下
function PageMgr.BackToMgr(name,args)
	return PCore.BackToMgr(name,args)
end

--获取当前场景该Mgr所在的栈层
function PageMgr.GetMgrCell(name)
	return PCore.GetMgrCell(name)
end

--添加事件(Add-Rmv 成对出现)
function PageMgr.AddPageEvt(evttp, func)
   PCore.AddPageEvt(evttp, func)
end

--删除事件
function PageMgr.RmvPageEvt(evttp)
   PCore.RmvPageEvt(evttp)
end

--游戏网络断开登出 or 重新登录
function PageMgr.ReLogin()
	PCore.ClearEvt()
	GuideMgr.ReLogin() 
	StoryMgr.Close()
	RedPointMgr.ReLogin()
    PCore.ReLogin()
end

--按照栈的顺序关闭View,Mgr,Scene
--(限制:仅供UiTitle的BackBtn使用)
function PageMgr.Back()
	PCore.Back()
end

--当前是否在世界场景
function PageMgr.IsInWorldScene()
	return PageMgr.GetCurSceneName() == "WorldScene"
end

--当前是否在世界场景
function PageMgr.IsInCrossScene()
	return PageMgr.GetCurSceneName() == "CrossScene"
end

--当前是否在远征场景
function PageMgr.IsInEptScene()
	return PageMgr.GetCurSceneName() == "EptScene"
end

--当前是否在1v1场景
function PageMgr.IsInCFTScene()
	return PageMgr.GetCurSceneName() == "CFTScene"
end

--当前是否在全明星场景
function PageMgr.IsInQMXScene()
	return PageMgr.GetCurSceneName() == "QMXScene"
end

--当前是否在主城场景
function PageMgr.IsInCapitalScene()
	return PageMgr.GetCurSceneName() == "CapitalScene"
end

--当前是否在战斗场景
function PageMgr.IsInBattleScene()
	return PageMgr.GetCurSceneName() == "BattleScene"
end

--当前是否在战役
function PageMgr.IsInPreWarScene()
	return PageMgr.GetCurSceneName() == "PreWarScene"
end

--当前是否在战役Mgr
function PageMgr.IsInPreWar()
	return PageMgr.GetCurMgrName() == "PreWarMgr"
end

--当前是否在世界mgr
function PageMgr.IsInWorldMgr()
	return PageMgr.GetCurMgrName() == "WorldMgr"
end

--当前是否在跨服mgr
function PageMgr.IsInCrossMgr()
	return PageMgr.GetCurMgrName() == "CrossMgr"
end

--当前是否在跨服1v1mgr
function PageMgr.IsInCFTMgr()
	return PageMgr.GetCurMgrName() == "CFTMgr"
end

--当前是否在全明星mgr
function PageMgr.IsInQMXMgr()
	return PageMgr.GetCurMgrName() == "QMXMgr"
end

--当前是否在世界mgr或者跨服国战mgr
function PageMgr.IsInWldOrCrsMgr()
	local mgrname = PageMgr.GetCurMgrName()
	return mgrname == "WorldMgr" or mgrname == "CrossMgr" or mgrname == "EptMgr" or mgrname == "CFTMgr" or mgrname == "QMXMgr"
end

--当前是否在攻城战
function PageMgr.IsInBtlMacro()
	return PageMgr.GetCurMgrName() == "BattleMacroMgr" or (not PageMgr.IsInBattleScene() and PageMgr.GetCurMgrName() == "BattleMgr")
end

--当前是否在攻城战
function PageMgr.IsInBattleMgr()
	return PageMgr.GetCurMgrName() == "BattleMgr"
end

--当前是否在主城
function PageMgr.IsInCaptical()
	return PageMgr.GetCurMgrName() == "CapitalMgr"
end

--当前是
function PageMgr.IsInWorldPveMgr()
	return PageMgr.GetCurMgrName() == "WorldPveMgr"
end

