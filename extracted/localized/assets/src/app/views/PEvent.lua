PEvent = PEvent or {}

--页面监听事件
PEvent.ON_UPLV_PAGE_STT = 1 --升级界面			打开事件
PEvent.ON_UPLV_PAGE_END = 2 --升级界面			关闭事件
PEvent.ON_NAUP_PAGE_STT = 3 --角色升级页面		打开事件
PEvent.ON_NAUP_PAGE_END = 4 --角色升级页面		关闭事件
PEvent.ON_NATB_PAGE_STT = 5 --国家任务开始页面	打开事件
PEvent.ON_NATB_PAGE_END = 6 --国家任务开始页面	关闭事件
PEvent.ON_NATE_PAGE_STT = 7 --国家任务结束页面	打开事件
PEvent.ON_NATE_PAGE_END = 8 --国家任务结束页面	关闭事件
PEvent.ON_NAUV_PAGE_STT = 9 --国家联盟页面      打开事件
PEvent.ON_NAUV_PAGE_END = 10--国家联盟页面      关闭事件

PEvent.ON_ADDI_PAGE_STT     = 11--防成谜提示页面    打开事件
PEvent.ON_ADDI_PAGE_END     = 12--防成谜提示页面    关闭事件
PEvent.ON_ACTIVE_PAGE_STT   = 13--广告展示界面      打开事件
PEvent.ON_ACTIVE_PAGE_END   = 14--广告展示界面      关闭事件

PEvent.Regards = {
    --1.角色升级页面
    ["UpgradeView"] = {
        ["STT"] = PEvent.ON_UPLV_PAGE_STT,
        ["END"] = PEvent.ON_UPLV_PAGE_END,
    },
    --2.国家升级页面
    ["NationUpgradeView"] = {
        ["STT"] = PEvent.ON_NAUP_PAGE_STT,
        ["END"] = PEvent.ON_NAUP_PAGE_END,
    },
    --3.国家任务开始页面
    ["NationTaskBegin"] = {
        ["STT"] = PEvent.ON_NATB_PAGE_STT,
        ["END"] = PEvent.ON_NATB_PAGE_END,
    },
    --4.国家任务结束页面
    ["NationTaskEnd"] = {
        ["STT"] = PEvent.ON_NATE_PAGE_STT,
        ["END"] = PEvent.ON_NATE_PAGE_END,
    },
    --5.国家联盟页面
    ["NationUnionView"] = {
        ["STT"] = PEvent.ON_NAUV_PAGE_STT,
        ["END"] = PEvent.ON_NAUV_PAGE_END,
    },
    --6.防成谜提示页面
    ["addictionPopupView"] = {
        ["STT"] = PEvent.ON_ADDI_PAGE_STT,
        ["END"] = PEvent.ON_ADDI_PAGE_END,
    },
    --7.广告展示界面
    ["UIActiveView"] = {
        ["STT"] = PEvent.ON_ACTIVE_PAGE_STT,
        ["END"] = PEvent.ON_ACTIVE_PAGE_END,
    },
    --8.季节界面
    ["WJjbhView"] = {
        ["STT"] = PEvent.ON_ACTIVE_PAGE_STT,
        ["END"] = PEvent.ON_ACTIVE_PAGE_END,
    },
    --8.评价
    ["CommentView"] = {
        ["STT"] = PEvent.ON_ACTIVE_PAGE_STT,
        ["END"] = PEvent.ON_ACTIVE_PAGE_END,
    },
}

