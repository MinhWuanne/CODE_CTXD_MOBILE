--引导的策划的资源配置

--引导的目标
--[xx](任务索引)
--task(完成状态)
--conf(开启条件)
--preg(前置引导)
--item(引导内容):
    --单项引导元素:
    -- 1.resc          页面资源    (resc:引导目标(1:(1:layout 2:模板 3:自定义) 2.(目标布局文件) 3.引导的目标按钮))
    -- 2.dirc_tips     提示气泡方向(默认1。  0，左上；1，右上；2，左下；3，右下)
    --   offset_tips   气泡的偏移  (默认cc.p(80,20)  )
    --   dirc_hand     手指方向    (默认3。  0，左上；1，右上；2，左下；3，右下)
    -- 3.force         是否强制    (废弃) 
    -- 4.ctn           内容,
    -- 5.tid           bone的id,
    -- 6.bone          关键点 
    -- 6.binds         绑定节点  
    -- 7.key           借宿节点 
    -- 8.pre           标志前置引导
    -- 9.update        是否刷新圈中位置
    -- 10.battle       是否引导进入战斗
    -- 11.hide         不显示引导动画
    -- 12.sound        引导配音    ("begin1V1" or "buff/attIncrease")

--备注:关于ctn的中文,策划会配置在zn表中

local GuideCfg= {
    --1.战斗引导
    btl  = {
        --释放技能
        ["BTL_SKILL"]   = {resc = GuideRes.pathlist["BTL_SKILL"],ctn = "guide_ctn_use_skill",force = true,sound = "guide/bishaji",
                            dirc_tips = 0,offset_tips = cc.p(-80, 20), dirc_hand = 1, evt = 1100},
        --剧情观战
        ["STORY_WATCH"] = {resc = GuideRes.pathlist["STORY_WATCH"],ctn = "guide_ctn_use_skill",force = true},
    },

    --2.前置引导
    fmto = {
        --去主城
        [GuideRes.ToCaptl] = {resc = GuideRes.pathlist["W_Captial"],ctn = "guide_ctn_to_captial",dirc_hand= 0,
            pg = true,tid = -1,bone = false,binds = {},key = false,pre = true,to = "CapitalMgr",act = 9,update = true,
        },
        --去世界
        [GuideRes.ToWorld] = {resc = GuideRes.pathlist["W_World"],ctn = "guide_ctn_to_world",dirc_hand= 0,
            pg = true,tid = -1,bone = false,binds = {},key = false,pre = true,to = "WorldMgr",update = true,
        },
    },

    --3.正常引导
    list = {
        [10] = {--引导第一个迷雾
            norm = {"WorldMgr"},
            --正式引导
            item = {
                --左上角任务
                [1] = {resc = GuideRes.pathlist["W_MissionBar"],ctn = "guide_ctn_010_01",
                       tid = -1,bone = false,binds = {},key = false,story = 11478,update = true,
                },
                --点击迷雾
                [2] = {resc = GuideRes.pathlist["W_FogAtkBtn"],ctn = "guide_ctn_010_02",
                       tid = -1,bone = false,binds = {},key = false,evt = 1090
                },
                --出击
                [3] = {resc = GuideRes.pathlist["BT_BattleBegin"],battle = true,dirc_hand= 0,
                       tid = 1010,bone = true,binds = {1,2,3},key = false,ofs = cc.p(0,-40),cover = false,
                },
                --左上角任务
                [4] = {resc = GuideRes.pathlist["W_MissionBar"],ctn = "guide_ctn_010_04",
                       tid = 1020,bone = true,binds = {},key = false,update = true, evt = 1110
                },
                --点击恭喜获得
                [5] = {resc = GuideRes.pathlist["CC_GXHD"],hide = true,
                       tid = -1,bone = false,binds = {},key = false,
                },
                --点击等级升级
                [6] = {resc = GuideRes.pathlist["CC_DJSJ"],hide = true,
                       tid = -1,bone = false,binds = {},key = false,
                },
            }
        },

        
        [20] = {--元宝抽卡一次
            --标准页面
            norm = {"CapitalMgr"},
            --前置引导编号
            pid = GuideRes.ToCaptl,
            --正式引导
            item = {
                --酒馆解锁
                [1] = {resc = GuideRes.pathlist["CP_TLock"] ,ctn = "guide_ctn_020_01",
                       tid = 2010,bone = true,binds = {1},key = false,act = 2,update = true,
                },
                --点击酒馆
                [2] = {resc = GuideRes.pathlist["CP_Tavern"] ,ctn = "guide_ctn_020_02",
                       tid = -1,bone = false,binds = {},key = false,act = 2,
                },
                --抽卡一次
                [3] = {resc = GuideRes.pathlist["TN_Recruit"],
                       tid = 2020,bone = true,binds = {},key = false,evt = 1130
                },
                --点击获得武将
                [4] = {resc = GuideRes.pathlist["CC_HDWJ"],hide = true,
                       tid = -1,bone = false,binds = {},key = false,
                },
                --确定按钮
                [5] = {resc = GuideRes.pathlist["TN_ResultOK"] ,
                       tid = -1,bone = false,binds = {},key = false,force = true
                },
                --返回
                [6] = {resc = GuideRes.pathlist["TN_RtBkBtn"] ,dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(30,10)
                },
            }
        },
        
        [30] = {--上阵三个武将
            --标准页面
            norm = {"CapitalMgr","WorldMgr"},
            --正式引导
            item = {
                --队伍
                [1] = {resc = GuideRes.pathlist["W_DuiWuBtn"],act = 3,dirc_hand= 0,
                       tid = -1,bone = false,binds = {},key = false,story = 11060,update = true,
                },
                --布阵
                [2] = {resc = GuideRes.pathlist["HM_Formation"],ctn = "guide_ctn_030_02",
                       tid = -1,bone = false,binds = {},key = false,sound = "guide/buzhen",
                },
                --拖动英雄上阵
                [3] = {resc = GuideRes.pathlist["HM_DragHero"],ctn = "guide_ctn_030_03",
                       tid = 3010,bone = true,binds = {},key = false,isdrag = true,dragto = cc.p(881, -260),evt = 1140
                },
                --返回      
                [4] = {resc = GuideRes.pathlist["HFM_BackBtn"],ctn = "guide_ctn_030_04",dirc_hand= 2,
                       tid =-1,bone = false,binds = {},key = false,ofs = cc.p(30,10)
                },
                --返回
                [5] = {resc = GuideRes.pathlist["HCM_BackBtn"],ctn = "guide_ctn_030_05",dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(30,10),story = 10243,
                },
            }
        },

        [40] = {--引导第二个迷雾 
            --标准页面
            norm = {"CapitalMgr","WorldMgr"},
            --前置引导编号
            pid = GuideRes.ToWorld,
            --正式引导
            item = {
                --左上角任务
                [1] = {resc = GuideRes.pathlist["W_MissionBar"],ctn = "guide_ctn_040_01",
                       tid = -1,bone = false,binds = {},key = false,story = 10041,update = true,
                },
                --点击迷雾
                [2] = {resc = GuideRes.pathlist["W_FogAtkBtn"],ctn = "guide_ctn_040_02",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --出击
                [3] = {resc = GuideRes.pathlist["BT_BattleBegin"],battle = true,dirc_hand= 0,
                       tid = 4010,bone = true,binds = {1,2,3},key = false,ofs = cc.p(0,-40),cover = false,
                },
                --左上角任务
                [4] = {resc =  GuideRes.pathlist["W_MissionBar"],ctn = "guide_ctn_040_04",
                       tid = 4020,bone = true,binds = {},key = false,update = true,
                },
                --点击恭喜获得
                [5] = {resc = GuideRes.pathlist["CC_GXHD"],hide = true,
                       tid = -1,bone = false,binds = {},key = false,
                },
                --点击等级升级
                [6] = {resc = GuideRes.pathlist["CC_DJSJ"],hide = true,
                       tid = -1,bone = false,binds = {},key = false,
                },
            }
        },

        [50] = {--一个武将升到2级
            --标准页面
            norm = {"CapitalMgr","WorldMgr"},
            --正式引导
            item = {
                --队伍
                [1] = {resc = GuideRes.pathlist["W_DuiWuBtn"],ctn = "guide_ctn_050_01",dirc_hand= 0,
                       tid = -1,bone = false,binds = {},key = false,story = 10056,act = 3,update = true,
                },
                --关平
                [2] = {resc = GuideRes.pathlist["HM_ChoiceGP"],ctn = "guide_ctn_050_02",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --升级
                [3] = {resc = GuideRes.pathlist["HM_UpGradeT"],
                       tid = -1,bone = false,binds = {},key = false,souun ="guide/chongsheng",
                },
                --升级
                [4] = {resc = GuideRes.pathlist["HM_UpGrade"],ctn = "guide_ctn_050_04",
                       tid = 5010,bone = true,binds = {},key = false,evt = 1150
                },
                --关闭
                [5] = {resc = GuideRes.pathlist["HM_UGBack"],dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,
                },
                --返回
                [6] = {resc = GuideRes.pathlist["HM_BackBtn"],dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(30,10)
                },
                --返回
                [7] = {resc = GuideRes.pathlist["HCM_BackBtn"],dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(30,10)
                },
            }
        },
        [60] = {--引导第三个迷雾
            --标准页面（WorldMgr,CapitalMgr）
            norm = {"CapitalMgr","WorldMgr"},
            --正式引导
            item = {
                --左上角任务

                [1] = {resc = GuideRes.pathlist["W_MissionBar"],ctn = "guide_ctn_060_01",
                       tid = -1,bone = false,binds = {},key = false,update = true,
                },
                --点击迷雾
                [2] = {resc = GuideRes.pathlist["W_FogAtkBtn"],
                       tid = -1,bone = false,binds = {},key = false,
                },
                --出击
                [3] = {resc = GuideRes.pathlist["BT_BattleBegin"],battle = true,dirc_hand= 0,
                       tid = 6010,bone = true,binds = {1,2,3},key = false,ofs = cc.p(0,-40),cover = false,
                },
                --左上角任务
                [4] = {resc = GuideRes.pathlist["W_MissionBar"],ctn = "guide_ctn_060_04",
                       tid = 6020,bone = true,binds = {},key = false,update = true,
                },
                --点击恭喜获得
                [5] = {resc = GuideRes.pathlist["CC_GXHD"],hide = true,
                       tid = -1,bone = false,binds = {},key = false,
                },
                --点击等级升级
                [6] = {resc = GuideRes.pathlist["CC_DJSJ"],hide = true,
                       tid = -1,bone = false,binds = {},key = false,
                },
            }
        },
        [70] = {--一个武将突破到绿色
            --标准页面
            norm = {"WorldMgr,CapitalMgr"},
            --正式引导
            item = {
                --队伍
                [1] = {resc = GuideRes.pathlist["W_DuiWuBtn"],ctn = "guide_ctn_070_01",dirc_hand= 0,
                       tid = -1,bone = false,binds = {},key = false,story = 10049,act = 3,update = true,
                },
                --关平
                [2] = {resc = GuideRes.pathlist["HM_ChoiceGP"],ctn = "guide_ctn_070_02",
                       tid = -1,bone = false,binds = {},key = false,souun ="guide/chongsheng",
                },
                --升品
                [3] = {resc = GuideRes.pathlist["HM_UpQual"] ,dirc_tips = 0,ctn = "guide_ctn_070_03",
                       tid = 7010,bone = true,binds = {},key = false,offset_tips = cc.p(-80,20),evt = 1160, update = true,
                },
                --升品关闭
                [4] = {resc = GuideRes.pathlist["HM_UQBack"] ,dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,
                },
                --返回
                [5] = {resc = GuideRes.pathlist["HM_BackBtn"] ,dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(30,10)
                },
                --返回
                [6] = {resc = GuideRes.pathlist["HCM_BackBtn"] ,ctn = "guide_ctn_070_06",dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(30,10)
                },
            }
        },

        [80] = {--引导第四个迷雾
            --标准页面（WorldMgr,CapitalMgr）
            norm = {"CapitalMgr","WorldMgr"},
            --前置引导
            pid = GuideRes.ToWorld,
            --正式引导
            item = {
                --左上角任务
                [1] = {resc = GuideRes.pathlist["W_MissionBar"],ctn = "guide_ctn_080_01",
                       tid = -1,bone = false,binds = {},key = false,update = true,
                },
                --点击迷雾
                [2] = {resc = GuideRes.pathlist["W_FogAtkBtn"],
                       tid = -1,bone = false,binds = {},key = false,
                },
                --出击
                [3] = {resc = GuideRes.pathlist["BT_BattleBegin"],battle = true,dirc_hand= 0,
                       tid = 8010,bone = true,binds = {1,2,3},key = false,ofs = cc.p(0,-40),cover = false,
                },
                --左上角任务
                [4] = {resc =  GuideRes.pathlist["W_MissionBar"],ctn = "guide_ctn_080_04",
                       tid = 8020,bone = true,binds = {},key = false,update = true,evt = 1220
                },
                --点击恭喜获得
                [5] = {resc = GuideRes.pathlist["CC_GXHD"],hide = true,
                       tid = -1,bone = false,binds = {},key = false,cover = false,
                },
            }
        },
        -- [81] = {--引导第五个迷雾（判断条件是:达到五级：客户端自己判断）
            -- --标准页面（WorldMgr,CapitalMgr）
            -- norm = {"CapitalMgr","WorldMgr"},
            -- --前置引导
            -- pid = GuideRes.ToWorld,
            -- --正式引导
            -- item = {
                -- --左上角任务
                -- [1] = {resc = GuideRes.pathlist["W_MissionBar"],ctn = "guide_ctn_081_01",
                       -- tid = -1,bone = false,binds = {},key = false,update = true,
                -- },
                -- --点击迷雾
                -- [2] = {resc = GuideRes.pathlist["W_FogAtkBtn"],
                       -- tid = -1,bone = false,binds = {},key = false,
                -- },
        
        [90] = {--一件装备升到6级
            --标准页面
            norm = {"CapitalMgr","WorldMgr"},
            --正式引导
            item = {
                --队伍
                [1] = {resc = GuideRes.pathlist["W_DuiWuBtn"],ctn = "guide_ctn_090_01",dirc_hand= 0,
                       tid = -1,bone = false,binds = {},key = false,story = 10057,act = 3,update = true,
                },
                --第一个武将
                [2] = {resc = GuideRes.pathlist["HM_ChoiceGP"],ctn = "guide_ctn_090_02",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --小剑
                [3] = {resc = GuideRes.pathlist["HM_Equip1"],ctn = "guide_ctn_090_03",
                       tid = -1,bone = false,binds = {},key = false,force = true
                },
                --强化5次
                [4] = {resc = GuideRes.pathlist["HM_Stren5"],ctn = "guide_ctn_090_04",dirc_hand= 0,
                       tid = 9010,bone = true,binds = {},key = false,souund ="guide/qinghuadashi",evt = 1170
                },
                --返回
                [5] = {resc = GuideRes.pathlist["CG_BackBtn"] ,dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(30,10)
                },
                --返回
                [6] = {resc = GuideRes.pathlist["HM_BackBtn"] ,dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(30,10)
                },
                --返回
                [7] = {resc = GuideRes.pathlist["HCM_BackBtn"] ,dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(30,10),cover = false,
                },
            }
        },

        [100] = {--解锁收获升级民居
            --标准页面
            norm = {"CapitalMgr"},
            --前置引导
            pid = GuideRes.ToCaptl,
            --正式引导
            item = {
                --主城升级
                [1] = {resc = GuideRes.pathlist["CP_ZCSJ"],story = 10193,ctn = "guide_ctn_100_01",
                       tid = -1,bone = false,binds = {},key = false,act = 1,update = true,
                },
                --主城立即升级
                [2] = {resc = GuideRes.pathlist["CP_ZCLJSJ"],dirc_hand= 0,sound = "guide/zhucheng",
                       tid = 10010,bone = true,binds = {1,2,3},key = false,evt = 1200
                },
                --点击返回
                [3] = {resc = GuideRes.pathlist["CP_BACK"],ctn = "guide_ctn_100_03",dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(30,10)
                },
                --解锁民居
                [4] = {resc = GuideRes.pathlist["CP_JSMJ"],ctn = "guide_ctn_100_04",                
                       tid = 10020,bone = true,binds = {4},key = false,act = 4,update = true,
                },
                --收获民居
                [5] = {resc = GuideRes.pathlist["CP_SHMJ"],ctn = "guide_ctn_100_05",
                       tid = 10030,bone = true,binds = {5},key = false,act = 4,
                },
                --民居升级
                [6] = {resc = GuideRes.pathlist["CP_ZCSJ"],act = 5,update = true,
                       tid = -1,bone = false,binds = {},key = false,evt = 1210
                },
                --民居立即升级
                [7] = {resc = GuideRes.pathlist["CP_ZCLJSJ"],ctn = "guide_ctn_100_07",dirc_hand= 0,
                       tid = 10040,bone = true,binds = {},key = false,story = 10194,sound = "guide/mingjushengji",
                },
                --返回
                [8] = {resc = GuideRes.pathlist["CP_BackBtn"] ,dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(30,10),
                },
                --左上角任务
                [9] = {resc = GuideRes.pathlist["W_MissionBar"],
                       tid = -1,bone = false,binds = {},key = false,story = 10041,update = true,cover = false,
                },
            }
        },

        [110] = {--引导攻打皇城
            --标准页面
            norm = {"CapitalMgr","WorldMgr"},
            --正式引导
            item = {
                --点击征战
                [1] = {resc = GuideRes.pathlist["W_ZhengZhanBtn"],fog = 10060,ctn = "guide_ctn_110_01",dirc_hand= 0,
                       tid = -1,bone =false,binds = {},key = false,act = 3,story = 10245,update = true,
                },
                --点击皇城
                [2] = {resc = GuideRes.pathlist["ZZ_HC"],ctn = "guide_ctn_110_02",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --点击九品官位
                [3] = {resc = GuideRes.pathlist["HC_DJJPGW"],ctn = "guide_ctn_110_03",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --点击武将1
                [4] = {resc = GuideRes.pathlist["HC_DJWJ1"],ctn = "guide_ctn_110_04",
                       tid =-1,bone = false,binds = {},key = false,dly = 0.5,ofs = cc.p(20,-20)
                },
                --点击出击
                [5] = {resc = GuideRes.pathlist["BT_BattleBegin"],ofs = cc.p(0,-40),battle = true,dirc_hand= 0,
                       tid = 11010,bone = true,binds = {},key = false,sound = "guide/huangcheng",cover = false,
                },
                --返回
                [6] = {resc = GuideRes.pathlist["HC_BackBtn"] ,ctn = "guide_ctn_070_06",dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(30,10),cover = false,
                },
            }
        },

        [120] = {--引导搜寻攻打敌城(判断条件是:拖动到指定城市：客户端自己判断)
            --标准页面
            norm = {"WorldMgr"},
            --正式引导
            item = {
                --点击前往
                [1] = {resc = GuideRes.pathlist["W_QW"],story = 10240,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(0,0),update = true,cover = false,sound = "guide/shadi",
                },   
                --点击搜寻敌城
                [2] = {resc = GuideRes.pathlist["W_SC"],
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(0,0),update = true,cover = false,sound = "guide/sousuodicheng",
                },
                --拖动武将到此城池（移动过程中玩家不可做其他操作）
                [3] = {resc = GuideRes.pathlist["DRAG_ARMY"],dirc_tips = 1,ctn = "guide_ctn_120_03",sound = "guide/yidong",
                        tid = 12010,bone = true,binds = {},key = false,isdrag = true,dragto = {0,0},cover = false,world = true,
                },
            }
        },

        [130] = {--引导领取任务
            --标准页面（WorldMgr,CapitalMgr）
            norm = {"CapitalMgr","WorldMgr"},
            --正式引导
            item = {
                --任务
                [1] = {resc = GuideRes.pathlist["W_RenWu"],dirc_hand= 0,
                       tid = -1,bone = false,binds = {},key = false,act = 3,update = true,
                },
                --任务领取
                [2] = {resc = GuideRes.pathlist["TK_SPLQ"],ctn = "guide_ctn_130_02",
                       tid = 13010,bone = true,binds = {},key = false,act = 10,dly = 0.3
                },
                --返回
                [3] = {resc = GuideRes.pathlist["TK_RtBkBtn"] ,dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(30,10)
                },
            }
        },

        [140] = {--元宝抽卡2,3次
            --标准页面
            norm = {"CapitalMgr"},
            --前置引导编号
            pid = GuideRes.ToCaptl,
            --正式引导
            item = {
                --点击酒馆
                [1] = {resc = GuideRes.pathlist["CP_Tavern"] ,ctn = "guide_ctn_140_01",
                       tid = -1,bone = false,binds = {},key = false,act = 2,story = 10046,update = true,
                },
                --元宝抽卡一次
                [2] = {resc = GuideRes.pathlist["TN_Recruit"],
                       tid = 14010,bone = true,binds = {2,3},key = false,cover = false,
                },
                --确定
                [3] = {resc = GuideRes.pathlist["TN_ResultOK"] ,
                       tid = -1,bone = false,binds = {},key = false,force = true
                },
                --元宝抽卡一次
                [4] = {resc = GuideRes.pathlist["TN_Recruit"],
                       tid = 14020,bone = true,binds = {},key = false,cover = false,
                },
                --确定
                [5] = {resc = GuideRes.pathlist["TN_ResultOK"] ,
                       tid = -1,bone = false,binds = {},key = false,force = true
                },
                --返回
                [6] = {resc = GuideRes.pathlist["TN_RtBkBtn"] ,dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(30,10)
                },
                
            }
        },
        [150] = {--上阵第二队武将
            --标准页面
            norm = {"CapitalMgr","WorldMgr"},
            --正式引导
            item = {
                --队伍
                [1] = {resc = GuideRes.pathlist["W_DuiWuBtn"],act = 3,dirc_hand= 0,
                       tid = -1,bone = false,binds = {},key = false,update = true,
                },
                --布阵
                [2] = {resc = GuideRes.pathlist["HM_Formation"],ctn = "guide_ctn_150_02",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --队伍2
                [3] = {resc = GuideRes.pathlist["HM_DW2"],ctn = "guide_ctn_150_03",
                       tid = -1,bone = false,binds = {},key = false,dirc_tips= 2,offset_tips=cc.p(-80, -20),
                },
                --拖动武将1（位置）上阵 
                [4] = {resc = GuideRes.pathlist["HM_DragHero"],ctn = "guide_ctn_150_04",
                       tid = 15010,bone = true,binds = {4},key = false,isdrag = true,dragto = cc.p(600, -100),
                },
                --拖动武将2（位置）上阵
                [5] = {resc = GuideRes.pathlist["HM_DragHero"],ctn = "guide_ctn_150_05",
                       tid = 15020,bone = true,binds = {},key = false,isdrag = true,dragto = cc.p(900, -100),
                },
                --返回
                [6] = {resc = GuideRes.pathlist["HFM_BackBtn"] ,dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(30,10),
                },
                --返回
                [7] = {resc = GuideRes.pathlist["HCM_BackBtn"] ,dirc_hand= 2, call_back = 1,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(30,10),cover = false,
                },
            }
        },
        [160] = {--安装一个宝物
            --标准页面
            norm = {"CapitalMgr","WorldMgr"},
            --正式引导
            item = {
               --队伍
                [1] = {resc = GuideRes.pathlist["W_DuiWuBtn"],fog = 10060,dirc_hand= 0,ctn = "guide_ctn_160_01",
                       tid = -1,bone = false,binds = {},key = false,act = 3,update = true,
                },
                --第一个上阵英雄
                [2] = {resc = GuideRes.pathlist["HM_DYYX"],ctn = "guide_ctn_160_02",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --攻击宝物的"+"号
                [3] = {resc = GuideRes.pathlist["HM_TreasureAdd"],
                       tid = -1,bone = false,binds = {},key = false,dirc_tips= 2,offset_tips=cc.p(-80, -20)
                },
                --第一个宝物
                [4] = {resc = GuideRes.pathlist["HM_TreasureSelect"],ctn = "guide_ctn_160_04",
                       tid = -1,bone = false,binds = {},key = false,update = true,
                },
                --装备按钮
                [5] = {resc = GuideRes.pathlist["HM_TreasureUse"],
                       tid = 16010,bone = true,binds = {3,4,5},key = false,
                },
                 --第一个宝物
                [6] = {resc = GuideRes.pathlist["HM_Treasure1"],ctn = "guide_ctn_160_06",
                       tid = -1,bone = false,binds = {},key = false,act = 15,
                },
                --强化页签
                [7] = {resc = GuideRes.pathlist["CG_TreasureT"],
                       tid = -1,bone = false,binds = {},key = false,
                },
                --自动添加
                [8] = {resc = GuideRes.pathlist["CG_TreasureA"],ctn = "guide_ctn_160_08",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --强化按钮
                [9] = {resc = GuideRes.pathlist["CG_TreasureC"],ctn = "guide_ctn_160_09",
                       tid = 16020,bone = true,binds = {},key = false,cover = false,
                },
            }
        },
        
        -- [160] = {--领取日常任务
            -- 标准页面
            -- norm = {"CapitalMgr","WorldMgr"},
            -- 正式引导
            -- item = {
                -- 任务
                -- [1] = {resc = GuideRes.pathlist["W_RenWu"],dirc_hand= 0,
                       -- tid = -1,bone = false,binds = {},key = false,act = 3,update = true,
                 -- },
                -- 任务领取
                -- [2] = {resc = GuideRes.pathlist["TK_SPLQ"],ctn = "领取日常任务奖励",dirc_hand= 0,
                       -- tid = 16010,bone = true,binds = {},key = false,act = 8,dly = 0.3,cover = false,
                -- },
            -- }
        -- },

        [170] = {--攻打主线副本
            --标准页面
            norm = {"CapitalMgr","WorldMgr"},
            --正式引导
            item = {
                --征战
                [1] = {resc = GuideRes.pathlist["W_ZhengZhanBtn"],fog = 10060,story = 11173,dirc_hand= 0,
                       tid = -1,bone = false,binds = {},key = false,act = 3,update = true,
                },
                --主线副本
                [2] = {resc = GuideRes.pathlist["ZZ_ZXFB"],story = 11182,
                       tid = -1,bone = false,binds = {},key = false,
                },
                --第一关
                [3] = {resc = GuideRes.pathlist["ZZ_ZXGQ1"],
                       tid = -1,bone = false,binds = {},key = false,
                },
                --挑战
                [4] = {resc = GuideRes.pathlist["ZZ_ZXTZ"],battle = true,dirc_hand= 0,
                       tid = -1,bone = false,binds = {},key = false,
                },
                --开战
                [5] = {resc = GuideRes.pathlist["BT_BattleBegin"],battle = true,dirc_hand= 0,
                       tid = 17010,bone = true,binds = {},key = false,ofs = cc.p(0,-40),cover = false,
                },
            }
        },

        [180] = {--升级一次科技
            --标准页面
            norm = {"CapitalMgr"},
            --前置引导编号
            pid = GuideRes.ToCaptl,
            --正式引导
            item = {
                --解锁科技馆
                [1] = {resc = GuideRes.pathlist["CP_JSKJ"] ,ctn = "guide_ctn_180_01",
                       tid = 18010,bone = true,binds = {1},key = false,act = 7,update = true,
                },
                --科技
                [2] = {resc = GuideRes.pathlist["CP_ANKJ"],
                       tid = -1,bone = false,binds = {},key = false,act = 7,
                },
                --科技一（行军结阵）
                [3] = {resc = GuideRes.pathlist["CP_XJJZ"] ,
                       tid = -1,bone = false,binds = {},key = false,sound = "guide/keji",
                },
                --研究
                [4] = {resc = GuideRes.pathlist["CP_KJYJ"] ,ctn = "guide_ctn_180_04",
                       tid = 18020,bone = false,binds = {},key = false,
                },
                --获得 ----TBD
                [5] = {resc = GuideRes.pathlist["CP_KJYJ"] ,ctn = "guide_ctn_180_05",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --前往
                [6] = {resc = GuideRes.pathlist["CP_ZXFB"] ,ctn = "guide_ctn_180_06",
                       tid = -1,bone = false,binds = {},key = false,cover = false,dirc_tips = 0,offset_tips = cc.p(-80,20)
                },
                
            }
        },


        [190] = {--进行一次祭祀
            --标准页面
            norm = {"CapitalMgr"},
            --前置引导编号
            pid = GuideRes.ToCaptl,
            --正式引导
            item = {
                --建造祭坛
                [1] = {resc = GuideRes.pathlist["CP_JISI"] ,ctn = "guide_ctn_190_01",
                       tid = 19010,bone = true,binds = {1},key = false,act = 14,update = true,
                },
                --点击祭坛
                [2] = {resc = GuideRes.pathlist["CP_DJJISI"] ,ctn = "guide_ctn_190_02",
                       tid = -1,bone = false,binds = {},key = false,act = 14,story = 11321,
                },
                --祭祀一次
                [3] = {resc = GuideRes.pathlist["JS_OK"],
                       tid = -1,bone = false,binds = {},key = false,
                },
                --确定
                [4] = {resc = GuideRes.pathlist["JS_BUY"],
                       tid = 19020,bone = true,binds = {},key = false,cover = false,
                },
            }
        },


        [200] = {--通关兵器冢第一层
            --标准页面
            norm = {"CapitalMgr","WorldMgr"},
            --正式引导
            item = {
                --征战
                [1] = {resc = GuideRes.pathlist["W_ZhengZhanBtn"],ctn = "guide_ctn_200_01",dirc_hand= 0,
                       tid = -1,bone = false,binds = {},key = false,fog = 10058,act = 3,update = true,
                },
                --兵器冢
                [2] = {resc = GuideRes.pathlist["ZZ_BQZ"],ctn = "guide_ctn_200_02",
                       tid = -1,bone = false,binds = {},key = false,battle = true,
                },
                --挑战
                [3] = {resc = GuideRes.pathlist["CG_Chlg"],ctn = "guide_ctn_200_03",dirc_hand= 0,
                       tid = -1,bone = false,binds = {},key = false,
                },
                --出击
                [4] = {resc = GuideRes.pathlist["BT_BattleBegin"],battle = true,dirc_hand= 0,
                       tid = 20010,bone = true,binds = {},key = false,ofs = cc.p(0,-40),cover = false,
                },
                
            }
        },


        [210] = {--一件武器升到绿色
            --标准页面
            norm = {"CapitalMgr","WorldMgr"},
            --正式引导
            item = {
                --队伍
                [1] = {resc = GuideRes.pathlist["W_DuiWuBtn"],fog = 10060,dirc_hand= 0,
                       tid = -1,bone = false,binds = {},key = false,act = 3,update = true,
                },
                --第一个上阵英雄
                [2] = {resc = GuideRes.pathlist["HM_DYYX"],ctn = "guide_ctn_210_02",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --小剑
                [3] = {resc = GuideRes.pathlist["HM_Equip1"],ctn = "guide_ctn_210_03",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --合成
                [4] = {resc = GuideRes.pathlist["CG_CompsT"],
                       tid = -1,bone = false,binds = {},key = false,
                },
                --合成
                [5] = {resc = GuideRes.pathlist["CG_Comps"],dirc_tips = 1,ctn = "guide_ctn_210_05",
                       tid = 21010,bone = true,binds = {},key = false,cover = false,offset_tips = cc.p(-80,20),dirc_tips= 0,
                },
            }
        },
        
        [220] = {--引导装备商店
            --标准页面
            norm = {"CapitalMgr"},
            --前置引导
            pid = GuideRes.ToCaptl,
            --正式引导
            item = {
                --解锁装备商店
                [1] = {resc = GuideRes.pathlist["CP_JSZBSD"],ctn = "guide_ctn_220_01",
                       tid = 22010,bone =true,binds = {1},key = false,act = 12,story = 11313,update = true,
                },
                --点击装备商店
                [2] = {resc = GuideRes.pathlist["CP_DJZBSD"],ctn = "guide_ctn_220_02",
                       tid = -1,bone = false,binds = {},key = false,cover = false,
                },
            }
        },
        [230] = {--引导神秘商店
            --标准页面
            norm = {"CapitalMgr"},
            --前置引导
            pid = GuideRes.ToCaptl,
            --正式引导
            item = {
                --解锁神秘商店
                [1] = {resc = GuideRes.pathlist["CP_JSSMSD"],ctn = "guide_ctn_230_01",
                       tid = 23010,bone =true,binds = {1},key = false,act = 11,story = 11314,update = true,
                },
                --点击神秘商店
                [2] = {resc = GuideRes.pathlist["CP_DJSMSD"],ctn = "guide_ctn_230_02",
                       tid = -1,bone = false,binds = {},key = false,cover = false,sound = "guide/shenmishangdian",
                },
            }
        },
        
        [240] = {--攻打乱世英杰
            --标准页面
            norm = {"CapitalMgr","WorldMgr"},
            --正式引导
            item = {
                --征战
                [1] = {resc = GuideRes.pathlist["W_ZhengZhanBtn"],ctn = "guide_ctn_240_01",dirc_hand= 0,
                       tid = -1,bone = false,binds = {},key = false,act = 3,update = true,
                },
                --乱世英杰
                [2] = {resc = GuideRes.pathlist["ZZ_LLYJ"],ctn = "guide_ctn_240_02",
                       tid = -1,bone = false,binds = {},key = false,act = 13,update = true,
                },
                --第一章
                [3] = {resc = GuideRes.pathlist["ZZ_LLYJ_C"],ctn = "guide_ctn_240_03",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --第一关
                [4] = {resc = GuideRes.pathlist["ZZ_LLYJ_L"],ctn = "guide_ctn_240_04",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --开始挑战
                [5] = {resc = GuideRes.pathlist["ZZ_LLYJ_B"],dirc_hand= 0,
                       tid = -1,bone = false,binds = {},key = false,
                },
                --拖动第一个援军上阵
                [6] = {resc = GuideRes.pathlist["ZZ_LLYJ_D"],ctn = "guide_ctn_240_06",
                       tid = 24010,bone = true,binds = {6},key = false,isdrag = true,dragto = cc.p(470, 250),dragdt = 0.3,
                },
                --挑战
                [7] = {resc = GuideRes.pathlist["BT_LSYJBegin"],battle = true,ctn = "guide_ctn_240_07",
                       tid = 24020,bone = true,binds = {},key = false,ofs = cc.p(0,-40),cover = false,
                },
            }
        },
        [250] = {--一件武器精炼到1级
            --标准页面
            norm = {"CapitalMgr","WorldMgr"},
            --正式引导
            item = {
                --队伍
                [1] = {resc = GuideRes.pathlist["W_DuiWuBtn"],fog = 10060,dirc_hand= 0,
                       tid = -1,bone = false,binds = {},key = false,act = 3,update = true,
                },
                --第一个上阵英雄
                [2] = {resc = GuideRes.pathlist["HM_DYYX"],ctn = "guide_ctn_250_02",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --小剑
                [3] = {resc = GuideRes.pathlist["HM_Equip1"],ctn = "guide_ctn_250_03",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --精炼
                [4] = {resc = GuideRes.pathlist["CG_JingT"],
                       tid = -1,bone = false,binds = {},key = false,
                },
                --提升1阶
                [5] = {resc = GuideRes.pathlist["CG_Jing"],dirc_tips = 1,ctn = "guide_ctn_250_05",
                       tid = 25010,bone = true,binds = {},key = false,cover = false,offset_tips = cc.p(-80,20),dirc_tips= 0,
                },
            }
        },
        [260] = {--一个宝物精练到1阶
            --标准页面
            norm = {"CapitalMgr","WorldMgr"},
            --正式引导
            item = {
               --队伍
                [1] = {resc = GuideRes.pathlist["W_DuiWuBtn"],fog = 10060,dirc_hand= 0,ctn = "guide_ctn_260_01",
                       tid = -1,bone = false,binds = {},key = false,act = 3,update = true,
                },
                --第一个上阵英雄
                [2] = {resc = GuideRes.pathlist["HM_DYYX"],ctn = "guide_ctn_260_02",
                       tid = -1,bone = false,binds = {},key = false,
                },
                 --第一个宝物 -- 自动安装宝物 --
                [3] = {resc = GuideRes.pathlist["HM_Treasure1"],ctn = "guide_ctn_260_03",
                       tid = -1,bone = false,binds = {},key = false,act = 15,
                },
                --精炼页签
                [4] = {resc = GuideRes.pathlist["CG_TreasureJT"],
                       tid = -1,bone = false,binds = {},key = false,
                },
                --精炼
                [5] = {resc = GuideRes.pathlist["CG_TreasureJL"],ctn = "guide_ctn_260_05",
                       tid = 26010,bone = true,binds = {},key = false,cover = false,
                },
            }
        },
        [270] = {--一个武将觉醒一次
            --标准页面
            norm = {"WorldMgr,CapitalMgr"},
            --正式引导
            item = {
                --队伍
                [1] = {resc = GuideRes.pathlist["W_DuiWuBtn"],ctn = "guide_ctn_270_01",dirc_hand= 0,
                       tid = -1,bone = false,binds = {},key = false,act = 3,update = true,
                },
                --第一个橙色英雄
                [2] = {resc = GuideRes.pathlist["HM_DYCSYX"],ctn = "guide_ctn_270_02",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --觉醒页签
                [3] = {resc = GuideRes.pathlist["HM_UpAwakeT"] ,dirc_tips = 0,
                       tid = 27010,bone = true,binds = {},key = false,offset_tips = cc.p(-80,20)
                },
                --升级
                [4] = {resc = GuideRes.pathlist["HM_UpAwake"] ,dirc_hand= 2,ctn = "guide_ctn_270_04",
                       tid = -1,bone = false,binds = {},key = false,cover = false,
                },
            }
        },
        [280] = {--一个武将晋升一次
            --标准页面
            norm = {"WorldMgr,CapitalMgr"},
            --正式引导
            item = {
                --队伍
                [1] = {resc = GuideRes.pathlist["W_DuiWuBtn"],ctn = "guide_ctn_280_01",dirc_hand= 0,
                       tid = -1,bone = false,binds = {},key = false,act = 3,update = true,
                },
                --第一个上阵英雄
                [2] = {resc = GuideRes.pathlist["HM_DYYX"],ctn = "guide_ctn_280_02",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --晋升页签
                [3] = {resc = GuideRes.pathlist["HM_UpOfficialT"] ,dirc_tips = 0,
                       tid = 28010,bone = true,binds = {},key = false,offset_tips = cc.p(-80,20)
                },
                --军功册
                [4] = {resc = GuideRes.pathlist["HM_UpOfficial"] ,dirc_tips = 0,ctn = "guide_ctn_280_04",
                       tid = -1,bone = false,binds = {},key = false,cover = false,offset_tips = cc.p(-80,20)
                },
            }
        },
        [290] = {--引导战车
            --标准页面
            norm = {"CapitalMgr"},
            --前置引导编号
            pid = GuideRes.ToCaptl,
            --正式引导
            item = {
                --解锁战车工坊
                [1] = {resc = GuideRes.pathlist["CP_JSZCGF"] ,ctn = "guide_ctn_290_01",
                       tid = 29010,bone = true,binds = {1},key = false,act = 16,update = true,
                },
                --点击战车工坊
                [2] = {resc = GuideRes.pathlist["CP_DJZCGF"],
                       tid = -1,bone = false,binds = {},key = false,act = 16,
                },
                --点击铸造战车一次
                [3] = {resc = GuideRes.pathlist["ZC_ZZYC"] ,ctn = "guide_ctn_290_02",
                       tid =29020,bone = true,binds = {2,3,4,5},key = false,
                },
                --点击确定
                [4] = {resc = GuideRes.pathlist["ZC_LQZC"] ,
                       tid = -1,bone = false,binds = {},key = false,
                },
                --点击返回
                [5] = {resc = GuideRes.pathlist["ZC_BackBtn"] ,dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,ofs = cc.p(30,10)
                },
                --点击队伍
                [6] = {resc = GuideRes.pathlist["W_DuiWuBtn"],ctn = "guide_ctn_290_03",dirc_hand= 0,
                       tid = -1,bone = false,binds = {},key = false,act = 3,update = true,
                },
                --布阵
                [7] = {resc = GuideRes.pathlist["HM_Formation"],ctn = "guide_ctn_290_04",
                       tid = -1,bone = false,binds = {},key = false,
                },
                --战车"+"
                [8] = {resc = GuideRes.pathlist["HM_CarAdd"] ,dirc_hand= 2,
                       tid = -1,bone = false,binds = {},key = false,
                },
                --装备
                [9] = {resc = GuideRes.pathlist["HM_CarUse"] ,dirc_hand= 2,ctn = "guide_ctn_290_05",
                       tid = 29030,bone = true,binds = {},key = false,cover = false,
                },
            }
        },
    }
}

return GuideCfg
