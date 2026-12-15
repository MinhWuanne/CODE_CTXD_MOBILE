
Evt = Evt or {}

local evt_count = 10000
local function Evt_Count()
    evt_count = evt_count+1
    return evt_count
end

Evt.Evt_san_slg_san_slg                     = Evt_Count()

Evt.Evt_UpgradeView_Start				    = Evt_Count()   -- 升级界面显示
Evt.Evt_UpgradeView_Over				    = Evt_Count()   -- 升级界面完全关闭
Evt.Evt_Scene_Show						    = Evt_Count()   -- 升级界面完全关闭

Evt.Evt_Kingdom_Battle_Report               = Evt_Count()   -- 三国争霸战报
Evt.Evt_Kingdom_Battle_Report_Item          = Evt_Count()   -- 三国争霸战报每一条
Evt.Evt_Kingdom_Battle_Rank                 = Evt_Count()   -- 三国争霸排名
Evt.Evt_Kingdom_Battle_Rank_Item            = Evt_Count()   -- 三国争霸排名每一条

Evt.Evt_Chapter_Section_Info                = Evt_Count()   -- 获得副本某个章节信息
Evt.Evt_Chapter_Level_Info                  = Evt_Count()   -- 获得副本某个关卡信息

Evt.Evt_BagView_Info                        = Evt_Count()   -- 获得背包信息
Evt.Evt_BagView_ItemInfo                    = Evt_Count()   -- 获得背包物品信息

Evt.Evt_Draw_Card_Get_Info                  = Evt_Count()   -- 获得抽卡信息
Evt.Evt_Draw_Card_Draw_X1                   = Evt_Count()   -- 抽卡1次
Evt.Evt_Draw_Card_Draw_X10                  = Evt_Count()   -- 抽卡10次
Evt.Evt_Draw_Card_Tavern_Get_Info           = Evt_Count()   -- 获得酒馆信息

Evt.Evt_Heros_List           				= Evt_Count()   -- 英雄列表
Evt.Evt_Heros_Lv_Info     					= Evt_Count()   -- 英雄等级信息
Evt.Evt_Heros_Quality_Info     				= Evt_Count()   -- 英雄品质信息
Evt.Evt_Heros_Fate_Info     				= Evt_Count()   -- 英雄缘分信息
Evt.Evt_Heros_Star_Info     				= Evt_Count()   -- 英雄星级信息
Evt.Evt_Heros_Skill_Info     				= Evt_Count()   -- 英雄技能信息
Evt.Evt_Heros_Official_Info    				= Evt_Count()   -- 英雄官职信息
Evt.Evt_Heros_Awake_Info    				= Evt_Count()   -- 英雄觉醒信息
Evt.Evt_Equips_List		     				= Evt_Count()   -- 英雄装备列表
Evt.Evt_Treasure_Info	     				= Evt_Count()   -- 宝物信息
Evt.Evt_Treasure_Casting	     			= Evt_Count()   -- 宝物锻造信息

Evt.Evt_SysMails_List		    			= Evt_Count()   -- 系统邮件列表
Evt.Evt_PriyMails_List		    			= Evt_Count()   -- 私信列表
Evt.Evt_ChargeMails_List	    			= Evt_Count()   -- 充值邮件列表
Evt.Evt_Mail_Info			    			= Evt_Count()   -- 邮件信息
Evt.Evt_Mail_Privy_Info		    			= Evt_Count()   -- 邮件信息

Evt.Evt_Technology_List 		    		= Evt_Count()   -- 科技列表

Evt.Evt_Equip_Strength_Info		    		= Evt_Count()   -- 装备强化信息
Evt.Evt_Equip_Awake_Info 		    		= Evt_Count()   -- 装备觉醒信息
Evt.Evt_Equip_Merge_Info 		    		= Evt_Count()   -- 装备合成信息

Evt.Evt_Recycle_Treasure_List 	    		= Evt_Count()   -- 重生宝物列表
Evt.Evt_Recycle_Hero_List 		    		= Evt_Count()   -- 重生武将列表
Evt.Evt_Recycle_Rein_List 		    		= Evt_Count()   -- 轮回武将列表
Evt.Evt_Recycle_Soul_List 		    		= Evt_Count()   -- 重生将魂列表
Evt.Evt_Recycle_Awake_List 		    		= Evt_Count()   -- 重生将魂列表
Evt.Evt_Recycle_Equip_List 		    		= Evt_Count()   -- 装备分解列表
Evt.Evt_Recycle_Item_List 		    		= Evt_Count()   -- 道具分解列表
Evt.Evt_Recycle_Treasure		    		= Evt_Count()   -- 宝物分解列表
Evt.Evt_Recycle_Preview			    		= Evt_Count()   -- 重生预览
Evt.Evt_Chariot_List 		    			= Evt_Count()   -- 战车列表
Evt.Evt_Recycle_HeroStar	 		    	= Evt_Count()   -- 将灵分解列表
Evt.Evt_Recycle_Deco_Chip                   = Evt_Count()   -- 饰品分解列表
Evt.Evt_Recycle_Deco_Reborn                 = Evt_Count()   -- 饰品重生列表

Evt.Evt_PowerAccess_List		    		= Evt_Count()   -- 我要变强

Evt.Evt_Share_Result                        = Evt_Count()   -- 分享结果
Evt.Evt_Share_Activity_Update               = Evt_Count()   -- 分享活动

Evt.Evt_Arena_Info				            = Evt_Count()   -- 擂台
Evt.Evt_Arena_Final_Info				    = Evt_Count()   -- 跨服擂台决赛
Evt.Evt_Arena_Final_Stake_Info			    = Evt_Count()   -- 玩家押注列表

Evt.Evt_Treasure_Hall_Info			    	= Evt_Count()   -- 聚宝阁

Evt.Evt_CrossFight_Rule                     = Evt_Count()   -- 跨服国战规则说明
Evt.Evt_CrossFight_Season_Reward            = Evt_Count()   -- 跨服国战赛季积分奖励
Evt.Evt_CrossFight_Div_Reward               = Evt_Count()   -- 跨服国战段位奖励
Evt.Evt_CrossFight_Group                    = Evt_Count()   -- 跨服国战分组
Evt.Evt_CrossFight_Rank                     = Evt_Count()   -- 跨服国战积分排名

Evt.Evt_HeroStar_List				    	= Evt_Count()   -- 将星录列表
Evt.Evt_HeroStar_Detail				    	= Evt_Count()   -- 将星录详情
Evt.Evt_HeroStar_Composite				    = Evt_Count()   -- 将星组合
Evt.Evt_HeroStar_pray					    = Evt_Count()   -- 将星祭祀

Evt.Evt_Congratulate_List                   = Evt_Count()   -- 红将恭贺列表
Evt.Evt_Congratulate_Info                   = Evt_Count()   -- 红将恭贺详情

Evt.Evt_Cross_Arena_Sixteen                 = Evt_Count()   -- 跨服擂台十六强名单
Evt.Evt_Cross_Arena_Celebrate               = Evt_Count()   -- 跨服擂台庆功详情
Evt.Evt_Cross_Arena_Buzz_Reward             = Evt_Count()   -- 跨服擂台人气奖励

Evt.Evt_Suits_Deco_List                     = Evt_Count()   -- 获得指定武将装备的饰品信息
Evt.Evt_Suits_Deco_Info                     = Evt_Count()   -- 获得指定饰品的信息

Evt.Evt_Gem_Equip_List                      = Evt_Count()   -- 获得可镶嵌宝石的装备列表
Evt.Evt_Equip_Gem_List                      = Evt_Count()   -- 获得指定装备的宝石列表
Evt.Evt_Equip_Gem_Info                      = Evt_Count()   -- 获得指定宝石的详细信息

Evt.Evt_Kfyz_Task_Info                      = Evt_Count()   -- 跨服远征任务信息
Evt.Evt_Kfyz_State_Info                  	= Evt_Count()   -- 跨服远征入口信息

Evt.Evt_Team_List                      		= Evt_Count()   -- 可申请加入的队伍列表

Evt.Evt_Player_Army_Info                    = Evt_Count()   -- 玩家队伍信息

Evt.Evt_Deco_Sets_Info                    	= Evt_Count()   -- 命格管理集合信息

Evt.Evt_SecretArena_Info                   	= Evt_Count()   -- 竞技场信息
Evt.Evt_SecretArenaFormation_Info           = Evt_Count()   -- 竞技场布阵信息
Evt.Evt_SecretArenaRank_Info           		= Evt_Count()   -- 竞技场排名信息

Evt.Evt_Event_san_slg                       = Evt_Count()

--

UserDefine = UserDefine or {}

UserDefine.MsgRecvOK = 1

SanNation = SanNation or {}
SanNation.NONE  = -1
SanNation.ALL   = 0
SanNation.WEI   = 1
SanNation.SHU   = 2
SanNation.WU    = 3
SanNation.OTHER = 4
SanNation.Huang = 5

SanItemType = SanItemType or {}
SanItemType.TYPE_NONE       		= -1
SanItemType.TYPE_ALL        		= 0
SanItemType.TYPE_COPPER        		= 2
SanItemType.TYPE_HERO       		= 9
SanItemType.TYPE_EQUIPMENT  		= 100
SanItemType.TYPE_MATERIAL   		= 101
SanItemType.TYPE_CHIP       		= 102
SanItemType.TYPE_CONSUMABLE 		= 103
SanItemType.TYPE_TREASURE   		= 104
SanItemType.TYPE_CHEST				= 105
SanItemType.TYPE_TREASURE_CHIP		= 106
SanItemType.TYPE_EQUIPMENT_MATERIAL = 107
SanItemType.TYPE_CHIP_CHARIOT   	= 109  -- 战车碎片
SanItemType.TYPE_CHIP_HEROSTAR   	= 113  -- 将星碎片
SanItemType.TYPE_CHARIOT   			= 111  -- 战车
SanItemType.TYPE_HEROSTAR           = 112  -- 将星
SanItemType.TYPE_SUIT               = 114  -- 命格
SanItemType.TYPE_EXP_SUIT           = 115  -- 经验命格
SanItemType.TYPE_VIPCARD            = 116  -- vip点卡
SanItemType.TYPE_PHANTOM            = 117  -- 幻影道具
SanItemType.TYPE_DECO_ESSENCE       = 118  -- 命格精华
SanItemType.TYPE_DECO_CHIP          = 119  -- 命格碎片
SanItemType.TYPE_DYN_CHEST          = 120  -- 动态宝箱
SanItemType.TYPE_VIP_CHEST          = 121  -- 等级宝箱
SanItemType.TYPE_GEM				= 204  -- 宝石
SanItemType.TYPE_DYN_RANDOM_CHEST  	= 122 -- 动态宝箱

SanTerrain = SanTerrain or {}
SanTerrain.NONE  = 0
SanTerrain.CITY  = 1
SanTerrain.HILL  = 2
SanTerrain.WATER = 3
SanTerrain.PLAIN = 4

SanHeroRole = SanHeroRole or {}
SanHeroRole.ATT = 1
SanHeroRole.DEF = 2
SanHeroRole.SUP = 3

SanMoneyRatio = 10
SanChariotStarLimit = 10

-- 获得当前的平台
local function GetTargetPlatform()
    local application = cc.Application:getInstance()
    if nil == application then
        -- cc.PLATFORM_OS_WINDOWS = 0
        return 0
    else
        return application:getTargetPlatform()
    end
end

TargetPlatform = GetTargetPlatform()