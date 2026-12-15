local script = {
    customCommandPerformer = "src.app.battleMacro.specificBattle.storyBattle.scripts.Script1CustomCommandPerformer",
    battleInfo =
    {
        terrain = 1,
        cityName = "",
        attackers =
        {
            {
                side = BattleConstants.Side.ATT,
                id = 1,
                troopName = "story_battle_troop_guanyu",
                heroPic = "guanyu",
                soldierId = BattleConstants.TroopType.QING_QI_BING,
                soldierPic = "qingqibing",
                forceId = 6,
                hp = 10000
            },
            {
                side = BattleConstants.Side.ATT,
                id = 2,
                troopName = "story_battle_troop_zhangfei",
                heroPic = "zhangfei",
                soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                soldierPic = "daodunbing",
                forceId = 6,
                hp = 10000
            },
            {
                side = BattleConstants.Side.ATT,
                id = 3,
                troopName = "story_battle_troop_lvbu",
                heroPic = "lvbu",
                soldierId = BattleConstants.TroopType.GONG_JIAN_BING,
                soldierPic = "gongjianbing",
                forceId = 6,
                hp = 10000
            },
            {
                side = BattleConstants.Side.ATT,
                id = 4,
                troopName = "story_battle_troop_jiaxu",
                heroPic = "jiaxu",
                soldierId = BattleConstants.TroopType.TOU_SHI_CHE,
                soldierPic = "toushiche",
                forceId = 6,
                hp = 10000
            },
            {
                side = BattleConstants.Side.ATT,
                id = 5,
                troopName = "story_battle_troop_yanliang",
                heroPic = "yanliang",
                soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                soldierPic = "daodunbing",
                forceId = 6,
                hp = 10000
            },
            {
                side = BattleConstants.Side.ATT,
                id = 6,
                troopName = "story_battle_troop_caiwenji",
                heroPic = "caiwenji",
                soldierId = BattleConstants.TroopType.WU_NV,
                soldierPic = "wunv",
                forceId = 6,
                hp = 10000
            },
            {
                side = BattleConstants.Side.ATT,
                id = 9,
                troopName = "story_battle_troop_zhurong",
                heroPic = "zhurong",
                soldierId = BattleConstants.TroopType.WU_NV,
                soldierPic = "gongjianbing",
                forceId = 6,
                hp = 10000
            },
            {
                side = BattleConstants.Side.ATT,
                id = 7,
                troopName = "story_battle_troop_huanggai",
                heroPic = "huanggai",
                soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                soldierPic = "daodunbing",
                forceId = 6,
                hp = 10000
            },
            {
                side = BattleConstants.Side.ATT,
                id = 10,
                troopName = "story_battle_troop_dianwei",
                heroPic = "dianwei",
                soldierId = BattleConstants.TroopType.GONG_JIAN_BING,
                soldierPic = "gongjianbing",
                forceId = 6,
                hp = 10000
            },
            {
                side = BattleConstants.Side.ATT,
                id = 8,
                troopName = "story_battle_troop_ganning",
                heroPic = "ganning",
                soldierId = BattleConstants.TroopType.GONG_JIAN_BING,
                soldierPic = "gongjianbing",
                forceId = 6,
                hp = 10000
            }
        },
        defenders =
        {
            {
                side = BattleConstants.Side.DEF,
                id = 101,
                troopName = "story_battle_troop_liubao",
                heroPic = "huaxiong",
                soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                soldierPic = "daodunbing",
                forceId = 4,
                hp = 99999
            },
            {
                side = BattleConstants.Side.DEF,
                id = 102,
                troopName = "story_battle_troop_xiongnu",
                heroPic = "wenchou",
                soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                soldierPic = "daodunbing",
                forceId = 4,
                hp = 99999
            },
            {
                side = BattleConstants.Side.DEF,
                id = 103,
                troopName = "story_battle_troop_xiongnu",
                heroPic = "wenchou",
                soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                soldierPic = "daodunbing",
                forceId = 4,
                hp = 99999
            },
            {
                side = BattleConstants.Side.DEF,
                id = 104,
                troopName = "story_battle_troop_xiongnu",
                heroPic = "wenchou",
                soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                soldierPic = "daodunbing",
                forceId = 4,
                hp = 99999
            },
            {
                side = BattleConstants.Side.DEF,
                id = 105,
                troopName = "story_battle_troop_xiongnu",
                heroPic = "wenchou",
                soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                soldierPic = "daodunbing",
                forceId = 4,
                hp = 99999
            },
            {
                side = BattleConstants.Side.DEF,
                id = 106,
                troopName = "story_battle_troop_xiongnu",
                heroPic = "wenchou",
                soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                soldierPic = "daodunbing",
                forceId = 4,
                hp = 99999
            },
            {
                side = BattleConstants.Side.DEF,
                id = 107,
                troopName = "story_battle_troop_xiongnu",
                heroPic = "wenchou",
                soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                soldierPic = "daodunbing",
                forceId = 4,
                hp = 99999
            },
            {
                side = BattleConstants.Side.DEF,
                id = 108,
                troopName = "story_battle_troop_xiongnu",
                heroPic = "wenchou",
                soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                soldierPic = "daodunbing",
                forceId = 4,
                hp = 99999
            },
            {
                side = BattleConstants.Side.DEF,
                id = 109,
                troopName = "story_battle_troop_xiongnu",
                heroPic = "wenchou",
                soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                soldierPic = "daodunbing",
                forceId = 4,
                hp = 99999
            },
            {
                side = BattleConstants.Side.DEF,
                id = 110,
                troopName = "story_battle_troop_xiongnu",
                heroPic = "wenchou",
                soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                soldierPic = "daodunbing",
                forceId = 4,
                hp = 99999
            }
        }
    },

    -- 战斗开始
    script1 =
    {
        {
            0.5,"CREATE_FIGHT",
            {
                battleId = "battle1",
            }
        },
        {
            0.5,"TROOP_FIGHT",
            {
                battleId = "battle1",
                id = 101,
                side = BattleConstants.Side.DEF
            }
        },
        {
            0.5,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.DEF,
                    id = 111,
                    troopName = "story_battle_troop_xiongnu",
                    heroPic = "wenchou",
                    soldierId = BattleConstants.TroopType.GONG_JIAN_BING,
                    soldierPic = "daodunbing",
                    forceId = 4,
                    hp = 10000
                },
                side = BattleConstants.Side.DEF
            }
        },
        {
            1.5,"SHOW_STORY",
            {
                storyId = 10522
            }
        },
        { 1.5, "SHOW_HERO_OPERATIONS" },
    },

    -- 吕布上阵
    script2_1 =
    {
        { 0, "MARK_STORY_BRANCH", { key = "LVBU_FIGHT" } },
        {
            0,"TROOP_FIGHT",
            {
                battleId = "battle1",
                id = 3,
                side = BattleConstants.Side.ATT
            }
        },
        {
            0.3,"TROOP_HURT",
            {
                battleId = "battle1",
                attId = 3,
                attHP = 9990
            }
        },
        {
            0.6,"TROOP_HURT",
            {
                battleId = "battle1",
                defId = 101,
                defHP = 0
            }
        },
        {
            1.2,"HERO_DIALOG",
            {
                id = 3,
                dialog = "story_battle_dialog_1_1"
            }
        },
        {
            2,"SOUND",
            {
                file = "world-dart"
            }
        },
        {
            4,"RUN",
            {
                name = "script4_1"
            }
        }
    },

    -- 关羽上阵
    script2_2 =
    {
        { 0, "MARK_STORY_BRANCH", { key = "GUANYU_FIGHT" } },
        {
            0,"TROOP_FIGHT",
            {
                battleId = "battle1",
                id = 1,
                side = BattleConstants.Side.ATT
            }
        },
        {
            0.3,"TROOP_HURT",
            {
                battleId = "battle1",
                attId = 1,
                attHP = 9990,
            }
        },
        {
            0.6,"TROOP_HURT",
            {
                battleId = "battle1",
                defId = 101,
                defHP = 0
            }
        },
        {
            1.2,"HERO_DIALOG",
            {
                id = 1,
                dialog = "story_battle_dialog_1_15"
            }
        },
        {
            2,"SOUND",
            {
                file = "world-dart"
            }
        },
        {
            4,"RUN",
            {
                name = "script4_2"
            }
        }

        --        {2, "LVBU_TROOP_SHOOT_GUANYU"},
        --        {6, "RUN", {
        --            name = "script4"
        --        }},
    },

    -- 单挑匈奴
    script4_1 =
    {
        {
            0,"RUN",
            {
                name = "script4_3"
            }
        },

        {
            0.3,"DUEL",
            {
                dueler =
                {
                    id = 1
                },
                accepter =
                {
                    id = 106
                },
                showUI = true
            }
        },
        {
            4.3,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.ATT,
                    id = 1,
                    troopName = "story_battle_troop_guanyu",
                    heroPic = "guanyu",
                    soldierId = BattleConstants.TroopType.QING_QI_BING,
                    soldierPic = "qingqibing",
                    forceId = 6,
                    hp = 10000
                },
                side = BattleConstants.Side.ATT
            }
        }
    },

    script4_2 =
    {
        {
            0,"RUN",
            {
                name = "script4_3"
            }
        },

        {
            0.3,"DUEL",
            {
                dueler =
                {
                    id = 3
                },
                accepter =
                {
                    id = 106
                },
                showUI = true
            }
        },
        {
            4.3,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.ATT,
                    id = 3,
                    troopName = "story_battle_troop_lvbu",
                    heroPic = "lvbu",
                    soldierId = BattleConstants.TroopType.GONG_JIAN_BING,
                    soldierPic = "gongjianbing",
                    forceId = 6,
                    hp = 10000
                },
                side = BattleConstants.Side.ATT
            }
        }
    },

    script4_3 =
    {
        {
            0,"DUEL",
            {
                dueler =
                {
                    id = 2
                },
                accepter =
                {
                    id = 102
                },
                showUI = true
            }
        },
        {
            0.1,"DUEL",
            {
                dueler =
                {
                    id = 4
                },
                accepter =
                {
                    id = 103
                },
                showUI = true
            }
        },
        {
            0.5,"DUEL",
            {
                dueler =
                {
                    id = 5
                },
                accepter =
                {
                    id = 104
                },
                showUI = true
            }
        },
        {
            0.7,"DUEL",
            {
                dueler =
                {
                    id = 7
                },
                accepter =
                {
                    id = 105
                },
                showUI = true
            }
        },
        {
            4.0,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.ATT,
                    id = 2,
                    troopName = "story_battle_troop_zhangfei",
                    heroPic = "zhangfei",
                    soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                    soldierPic = "daodunbing",
                    forceId = 6,
                    hp = 10000
                },
                side = BattleConstants.Side.ATT
            }
        },
        {
            4.9,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.ATT,
                    id = 7,
                    troopName = "story_battle_troop_huanggai",
                    heroPic = "huanggai",
                    soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                    soldierPic = "daodunbing",
                    forceId = 6,
                    hp = 10000
                },
                side = BattleConstants.Side.ATT
            }
        },

        --        {3, "DUEL", {
        --            dueler = {
        --                id = 7
        --            },
        --            accepter = {
        --                id = 106
        --            }
        --        }},
        {
            4.6,"DUEL",
            {
                dueler =
                {
                    id = 8
                },
                accepter =
                {
                    id = 107
                },
                showUI = true
            }
        },
        {
            4.9,"DUEL",
            {
                dueler =
                {
                    id = 9
                },
                accepter =
                {
                    id = 108
                },
                showUI = true
            }
        },


        {
            5.2,"DUEL",
            {
                dueler =
                {
                    id = 10
                },
                accepter =
                {
                    id = 109
                },
                showUI = true
            }
        },
        {
            5.5,"DUEL",
            {
                dueler =
                {
                    id = 2
                },
                accepter =
                {
                    id = 110
                },
                showUI = true
            }
        },
        {
            5.5,"DUEL",
            {
                dueler =
                {
                    id = 6
                },
                accepter =
                {
                    id = 111
                },
                showUI = true
            }
        },


        --        {5, "TROOP_IN", {
        --            battleId = "battle1",
        --            troop = {
        --                side = BattleConstants.Side.ATT,
        --                id = 7,
        --                troopName = "story_battle_troop_huanggai",
        --                heroPic = "huanggai",
        --                soldierId = BattleConstants.TroopType.DAO_DUN_BING,
        --                soldierPic = "daodunbing",
        --                hp = 10000
        --            },
        --            side = BattleConstants.Side.DEF
        --        }},
        {
            8.6,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.ATT,
                    id = 8,
                    troopName = "story_battle_troop_ganning",
                    heroPic = "ganning",
                    soldierId = BattleConstants.TroopType.GONG_JIAN_BING,
                    soldierPic = "gongjianbing",
                    forceId = 6,
                    hp = 10000
                },
                side = BattleConstants.Side.DEF
            }
        },

        {
            9.2,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.ATT,
                    id = 10,
                    troopName = "story_battle_troop_dianwei",
                    heroPic = "dianwei",
                    soldierId = BattleConstants.TroopType.GONG_JIAN_BING,
                    soldierPic = "gongjianbing",
                    forceId = 6,
                    hp = 10000
                },
                side = BattleConstants.Side.DEF
            }
        },

        {
            9.5,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.ATT,
                    id = 2,
                    troopName = "story_battle_troop_zhangfei",
                    heroPic = "zhangfei",
                    soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                    soldierPic = "daodunbing",
                    forceId = 6,
                    hp = 10000
                },
                side = BattleConstants.Side.DEF
            }
        },
        {
            9.5,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.ATT,
                    id = 6,
                    troopName = "story_battle_troop_caiwenji",
                    heroPic = "caiwenji",
                    soldierId = BattleConstants.TroopType.WU_NV,
                    soldierPic = "wunv",
                    forceId = 6,
                    hp = 10000
                },
                side = BattleConstants.Side.DEF
            }
        },

        {
            10.5,"SHOW_STORY",
            {
                storyId = 11043
            }
        },
        { 10.5, "LVBU_BETRAY" }
    },

    script5_1 =
    {
        {
            0,"HERO_DIALOG",
            {
                id = 3,
                dialog = "story_battle_dialog_1_2"
            }
        },
        { 1.8, "LVBU_ATTACK_GUANYU" },
        {
            4.5,"HERO_DIALOG",
            {
                id = 1,
                dialog = "story_battle_dialog_1_3"
            }
        },
        {
            6.5,"RUN",
            {
                name = "script6"
            }
        },
    },

    script5_2 =
    {
        {
            0,"HERO_DIALOG",
            {
                id = 3,
                dialog = "story_battle_dialog_1_2"
            }
        },
        { 1.8, "LVBU_TROOP_SHOOT_GUANYU" },
        {
            4.5,"HERO_DIALOG",
            {
                id = 1,
                dialog = "story_battle_dialog_1_3"
            }
        },
        {
            6.5,"RUN",
            {
                name = "script6"
            }
        },
    },

    -- 关羽死亡
    script6 =
    {
        {
            0,"SHOW_STORY",
            {
                storyId = 10524
            }
        },
        { 0, "GUANYU_DIE" },
        { 3, "LVBU_LEAVE" },
        {
            3.2,"REARRANGE_TROOP_LOCS",
            {
                side = BattleConstants.Side.ATT
            }
        },
        {
            3.2,"RUN",
            {
                name = "script8"
            }
        },
        {
            3.2,"RUN",
            {
                name = "script7"
            }
        }
    },

    script7 =
    {
        {
            0,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.DEF,
                    id = 201,
                    troopName = "story_battle_troop_simayi",
                    heroPic = "simayi",
                    soldierId = BattleConstants.TroopType.GONG_JIAN_BING,
                    soldierPic = "gongjianbing",
                    forceId = 0,
                    hp = 10000
                },
                side = BattleConstants.Side.DEF
            }
        },
        {
            0,"TROOP_FIGHT",
            {
                battleId = "battle1",
                id = 201,
                side = BattleConstants.Side.DEF
            }
        },
        {
            1,"SHOW_STORY",
            {
                storyId = 11045
            }
        },
        {
            2,"HERO_DIALOG",
            {
                id = 201,
                dialog = "story_battle_dialog_1_4"
            }
        },

        {
            3,"FROZEN",
            {
                cast =
                {
                    hero =
                    {
                        upper =
                        {
                            {
                                type = "dragonBones",
                                file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml",
                                res = "jianzong/shifajian",
                                delay = 0.2,
                                bind = true,
                                toEnvi = true,
                                operations =
                                {
                                    { type = "sound", file = "skill/YinYangMieHun" }
                                }
                            }
                        },
                        lower =
                        {
                            { type = "dragonBones", file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml", res = "shifa/shifa", bind = true, toEnvi = true }
                        }
                    },
                },
                hook =
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml",
                    res = "wuqi-1/wuqi-1",
                    operations =
                    {
                        { type = "playFrozen", delay = 0.1, duration = 99999 }
                    }
                },
                troopFrozen =
                {
                    troop =
                    {
                        upper =
                        {
                            { type = "dragonBones", file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml", res = "shouji/shouji", bind = false },
                            {
                                type = "dragonBones",
                                file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml",
                                res = "jian/jian",
                                bind = false,
                                attFlipX = true,
                                operations =
                                {
                                    -- {type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.1}
                                }
                            }
                        },
                        lower =
                        {
                            { type = "dragonBones", file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml", res = "dilie/dilie", delay = 0.1 }
                        }
                    }
                }
            }
        },

        {
            5,"HERO_DIALOG",
            {
                id = 6,
                dialog = "story_battle_dialog_1_5"
            }
        },
        {
            7,"HERO_DIALOG",
            {
                id = 201,
                dialog = "story_battle_dialog_1_6"
            }
        },
        {
            9,"HERO_DIALOG",
            {
                id = 6,
                dialog = "story_battle_dialog_1_7"
            }
        },
        {
            10,"HERO_DIALOG",
            {
                id = 10,
                dialog = "story_battle_dialog_1_8"
            }
        },
        {
            13,"HERO_DIALOG",
            {
                id = 201,
                dialog = "story_battle_dialog_1_9"
            }
        },

        {
            14,"RUN",
            {
                name = "script9"
            }
        }
    },

    script8 =
    {
        {
            0,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.DEF,
                    id = 301,
                    troopName = "story_battle_troop_zhanghe",
                    heroPic = "zhanghe",
                    soldierId = BattleConstants.TroopType.GONG_JIAN_BING,
                    soldierPic = "gongjianbing",
                    forceId = 0,
                    hp = 10000
                },
                side = BattleConstants.Side.DEF
            }
        },

        {
            0,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.DEF,
                    id = 302,
                    troopName = "story_battle_troop_zhurong",
                    heroPic = "zhurong",
                    soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                    soldierPic = "daodunbing",
                    forceId = 0,
                    hp = 10000
                },
                side = BattleConstants.Side.DEF
            }
        },
        {
            0.5,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.DEF,
                    id = 303,
                    troopName = "story_battle_troop_jiaxu",
                    heroPic = "jiaxu",
                    soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                    soldierPic = "daodunbing",
                    forceId = 0,
                    hp = 10000
                },
                side = BattleConstants.Side.DEF
            }
        },

        {
            0.5,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.DEF,
                    id = 304,
                    troopName = "story_battle_troop_yanliang",
                    heroPic = "yanliang",
                    soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                    soldierPic = "daodunbing",
                    forceId = 0,
                    hp = 10000
                },
                side = BattleConstants.Side.DEF
            }
        },
        {
            0.8,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.DEF,
                    id = 305,
                    troopName = "story_battle_troop_lvlingqi",
                    heroPic = "lvlingqi",
                    soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                    soldierPic = "daodunbing",
                    forceId = 0,
                    hp = 10000
                },
                side = BattleConstants.Side.DEF
            }
        },
        {
            1,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.DEF,
                    id = 306,
                    troopName = "story_battle_troop_machao",
                    heroPic = "machao",
                    soldierId = BattleConstants.TroopType.QING_QI_BING,
                    soldierPic = "qingqibing",
                    forceId = 0,
                    hp = 10000
                },
                side = BattleConstants.Side.DEF
            }
        },
        {
            1.3,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.DEF,
                    id = 307,
                    troopName = "story_battle_troop_diaochan",
                    heroPic = "diaochan",
                    soldierId = BattleConstants.TroopType.WU_NV,
                    soldierPic = "wunv",
                    forceId = 0,
                    hp = 10000
                },
                side = BattleConstants.Side.DEF
            }
        },
        {
            1.3,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.DEF,
                    id = 308,
                    troopName = "story_battle_troop_lvmeng",
                    heroPic = "lvmeng",
                    soldierId = BattleConstants.TroopType.QING_QI_BING,
                    soldierPic = "qingqibing",
                    forceId = 0,
                    hp = 10000
                },
                side = BattleConstants.Side.DEF
            }
        },
        {
            1.6,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.DEF,
                    id = 309,
                    troopName = "story_battle_troop_wenchou",
                    heroPic = "wenchou",
                    soldierId = BattleConstants.TroopType.DAO_DUN_BING,
                    soldierPic = "daodunbing",
                    forceId = 0,
                    hp = 10000
                },
                side = BattleConstants.Side.DEF
            }
        },
        {
            1.6,"TROOP_IN",
            {
                battleId = "battle1",
                troop =
                {
                    side = BattleConstants.Side.DEF,
                    id = 310,
                    troopName = "story_battle_troop_bulianshi",
                    heroPic = "bulianshi",
                    soldierId = BattleConstants.TroopType.GONG_JIAN_BING,
                    soldierPic = "gongjianbing",
                    forceId = 0,
                    hp = 10000
                },
                side = BattleConstants.Side.DEF
            }
        },
    },

    script9 =
    {
        { 0, "CHANGE_MAX_FIGHT_NUM" },

        {
            0,"CREATE_FIGHT",
            {
                battleId = "battle2",
            }
        },
        {
            0,"TROOP_FIGHT",
            {
                battleId = "battle2",
                id = 8,
                side = BattleConstants.Side.ATT
            }
        },
        {
            0,"TROOP_FIGHT",
            {
                battleId = "battle2",
                id = 301,
                side = BattleConstants.Side.DEF
            }
        },

        {
            0.5,"CREATE_FIGHT",
            {
                battleId = "battle3",
            }
        },
        {
            0.5,"TROOP_FIGHT",
            {
                battleId = "battle3",
                id = 2,
                side = BattleConstants.Side.ATT
            }
        },
        {
            0.5,"TROOP_FIGHT",
            {
                battleId = "battle3",
                id = 302,
                side = BattleConstants.Side.DEF
            }
        },

        {
            0.8,"CREATE_FIGHT",
            {
                battleId = "battle4",
            }
        },
        {
            0.8,"TROOP_FIGHT",
            {
                battleId = "battle4",
                id = 7,
                side = BattleConstants.Side.ATT
            }
        },
        {
            0.8,"TROOP_FIGHT",
            {
                battleId = "battle4",
                id = 303,
                side = BattleConstants.Side.DEF
            }
        },

        {
            1,"CREATE_FIGHT",
            {
                battleId = "battle5",
            }
        },
        {
            1,"TROOP_FIGHT",
            {
                battleId = "battle5",
                id = 10,
                side = BattleConstants.Side.ATT
            }
        },
        {
            1,"TROOP_FIGHT",
            {
                battleId = "battle5",
                id = 304,
                side = BattleConstants.Side.DEF
            }
        },

        { 2, "SHOW_WATCH_BATTLE" },

        {
            2,"RUN",
            {
                name = "script10"
            }
        }
    },

    script10 =
    {
        {
            2,"HERO_DIALOG",
            {
                id = 301,
                dialog = "story_battle_dialog_1_10"
            }
        },
        {
            5,"HERO_DIALOG",
            {
                id = 2,
                dialog = "story_battle_dialog_1_11"
            }
        },
        {
            7,"HERO_DIALOG",
            {
                id = 308,
                dialog = "story_battle_dialog_1_12"
            }
        },
        {
            10,"HERO_DIALOG",
            {
                id = 10,
                dialog = "story_battle_dialog_1_13"
            }
        },

        {
            13,"RUN",
            {
                name = "script10"
            }
        }
    }
}

return script