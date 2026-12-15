--触发时机整理
--顺序:
--升级   Update
--新功能 Func
--剧情   Story
--引导   Guide

OrderMgr = OrderMgr or {}

OrderMgr.First = true
OrderMgr.NFUNC = 1 --功能
OrderMgr.STORY = 2 --剧情
OrderMgr.GUIDE = 3 --引导

function OrderMgr.Init() 
end

function OrderMgr.Free() 
    OrderMgr.First = true
end

function OrderMgr.Start() 
end

function OrderMgr.Over() 
end

--添加任务
function OrderMgr.AddTask()
end

--删除任务
function OrderMgr.DelTask()

end
--清空任务
function OrderMgr.ClearTask()

end
--执行任务
function OrderMgr.HandleTask()

end

--进入世界显示顺序
--1.结盟 
--2.对话
--3.引导
function OrderMgr.OrderShow()
    if OrderMgr.First then
        OrderMgr.First = false
        NationMgr.ShowUnionTip()
    else
        GuideMgr.CheckShow()
    end
end

