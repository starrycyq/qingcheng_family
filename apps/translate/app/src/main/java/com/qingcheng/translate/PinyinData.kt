package com.qingcheng.translate

// 拼音到汉字的映射表（常用词优先）
val pinyinDict = mapOf(
    // ===== 常用问候 =====
    "nihao" to listOf("你好", "尼好"),
    "zao" to listOf("早", "造", "糟"),
    "zaoan" to listOf("早安", "早安"),
    "wanan" to listOf("晚安", "晚按"),
    "xiexie" to listOf("谢谢", "卸卸"),
    "duibuqi" to listOf("对不起", "对不气"),
    "meiguanxi" to listOf("没关系", "美关系"),
    "zaishua" to listOf("再见", "在见"),
    
    // ===== 常用短语 =====
    "wo" to listOf("我", "窝", "喔"),
    "ni" to listOf("你", "尼", "呢"),
    "ta" to listOf("他", "她", "它", "塔"),
    "women" to listOf("我们", "我闷"),
    "nimen" to listOf("你们", "尼们"),
    "tamen" to listOf("他们", "她们", "它们"),
    "dajia" to listOf("大家", "大加"),
    "shui" to listOf("谁", "水", "睡"),
    "shenme" to listOf("什么", "神么"),
    "zenme" to listOf("怎么", "真么"),
    "weileishenme" to listOf("为什么", "为神么"),
    "weile" to listOf("为了", "为了"),
    
    // ===== 常用动词 =====
    "shi" to listOf("是", "事", "时", "十", "实", "式"),
    "you" to listOf("有", "又", "右", "油", "友"),
    "zai" to listOf("在", "再", "载", "栽"),
    "qu" to listOf("去", "区", "取", "曲"),
    "lai" to listOf("来", "莱", "赖"),
    "kan" to listOf("看", "刊", "砍"),
    "ting" to listOf("听", "停", "挺"),
    "shuo" to listOf("说", "硕", "烁"),
    "xie" to listOf("写", "谢", "些", "鞋", "歇"),
    "chi" to listOf("吃", "迟", "持", "池"),
    "he" to listOf("喝", "和", "河", "何", "合"),
    "wan" to listOf("玩", "完", "晚", "碗", "万"),
    "shuijiao" to listOf("睡觉", "水饺"),
    "chifan" to listOf("吃饭", "痴饭"),
    "gongzuo" to listOf("工作", "工做"),
    "xuexi" to listOf("学习", "学洗"),
    "xiuxi" to listOf("休息", "修息"),
    
    // ===== 常用形容词 =====
    "hao" to listOf("好", "号", "豪", "浩"),
    "buhao" to listOf("不好", "布好"),
    "henhao" to listOf("很好", "狠好"),
    "taihao" to listOf("太好", "太好"),
    "bu" to listOf("不", "步", "部", "布"),
    "hen" to listOf("很", "狠", "痕"),
    "tai" to listOf("太", "台", "抬", "泰"),
    "duo" to listOf("多", "夺", "朵"),
    "shao" to listOf("少", "绍", "烧"),
    "da" to listOf("大", "打", "达", "答"),
    "xiao" to listOf("小", "笑", "晓", "肖"),
    "kuai" to listOf("快", "块", "筷"),
    "man" to listOf("慢", "满", "漫"),
    "gao" to listOf("高", "告", "搞", "糕"),
    "di" to listOf("低", "地", "底", "第", "弟"),
    "chang" to listOf("长", "常", "场", "唱", "厂"),
    "duan" to listOf("短", "段", "断"),
    "xin" to listOf("新", "心", "信", "辛", "薪"),
    "jiu" to listOf("旧", "就", "酒", "九", "久"),
    "nan" to listOf("难", "南", "男", "南"),
    "rongyi" to listOf("容易", "荣易"),
    "jiandan" to listOf("简单", "简蛋"),
    "fuzai" to listOf("复杂", "富杂"),
    
    // ===== 时间 =====
    "jintian" to listOf("今天", "金天"),
    "mingtian" to listOf("明天", "名天"),
    "zuotian" to listOf("昨天", "作天"),
    "qiantian" to listOf("前天", "钱天"),
    "houtian" to listOf("后天", "厚天"),
    "shangwu" to listOf("上午", "尚午"),
    "xiawu" to listOf("下午", "夏午"),
    "wanshang" to listOf("晚上", "晚尚"),
    "zaoshang" to listOf("早上", "早尚"),
    "zhongwu" to listOf("中午", "中舞"),
    "yue" to listOf("月", "约", "越", "乐", "跃"),
    "nian" to listOf("年", "念", "粘"),
    "tian" to listOf("天", "田", "甜", "添"),
    "shi" to listOf("时", "十", "实", "事", "是"),
    "fen" to listOf("分", "份", "粉", "奋"),
    "miao" to listOf("秒", "妙", "庙"),
    "zhou" to listOf("周", "州", "舟", "粥"),
    "xingqi" to listOf("星期", "性期"),
    
    // ===== 数字 =====
    "yi" to listOf("一", "衣", "医", "依", "移"),
    "er" to listOf("二", "儿", "而", "耳"),
    "san" to listOf("三", "散", "伞"),
    "si" to listOf("四", "死", "思", "斯", "丝"),
    "wu" to listOf("五", "无", "舞", "武", "午", "物"),
    "liu" to listOf("六", "流", "留", "刘", "柳"),
    "qi" to listOf("七", "气", "起", "期", "其", "奇"),
    "ba" to listOf("八", "吧", "把", "爸", "拔"),
    "jiu" to listOf("九", "酒", "久", "就", "旧"),
    "shi" to listOf("十", "时", "实", "事", "是", "式"),
    "bai" to listOf("百", "白", "摆", "败"),
    "qian" to listOf("千", "前", "钱", "签"),
    "wan" to listOf("万", "晚", "完", "玩", "碗"),
    "yi" to listOf("亿", "一", "义", "艺", "议"),
    
    // ===== 方位 =====
    "shang" to listOf("上", "伤", "商", "尚"),
    "xia" to listOf("下", "夏", "吓", "虾"),
    "zuo" to listOf("左", "做", "作", "坐", "座"),
    "you" to listOf("右", "有", "又", "友", "油"),
    "qian" to listOf("前", "钱", "千", "签"),
    "hou" to listOf("后", "厚", "候", "猴"),
    "li" to listOf("里", "理", "力", "利", "立"),
    "wai" to listOf("外", "歪"),
    "zhong" to listOf("中", "种", "重", "钟", "终"),
    "nei" to listOf("内", "类", "累"),
    
    // ===== 日常名词 =====
    "ren" to listOf("人", "认", "任", "仁"),
    "jia" to listOf("家", "加", "价", "假", "甲"),
    "fangzi" to listOf("房子", "方子"),
    "che" to listOf("车", "扯", "撤"),
    "qiche" to listOf("汽车", "奇车"),
    "shouji" to listOf("手机", "手鸡"),
    "dianhua" to listOf("电话", "店话"),
    "dianshi" to listOf("电视", "店视"),
    "dianying" to listOf("电影", "点影"),
    "yinle" to listOf("音乐", "因乐"),
    "shu" to listOf("书", "树", "数", "叔", "输"),
    "qian" to listOf("钱", "前", "千", "签"),
    "mian" to listOf("面", "棉", "免", "眠"),
    "fan" to listOf("饭", "反", "犯", "范", "翻"),
    "shui" to listOf("水", "睡", "谁", "税"),
    "huo" to listOf("火", "活", "货", "或", "获"),
    "bing" to listOf("病", "冰", "兵", "并"),
    "yao" to listOf("药", "要", "咬", "耀", "摇"),
    
    // ===== 情感表达 =====
    "ai" to listOf("爱", "艾", "矮", "挨"),
    "woaini" to listOf("我爱你", "窝爱你"),
    "aini" to listOf("爱你", "矮你"),
    "xiang" to listOf("想", "向", "像", "相", "象"),
    "xiangni" to listOf("想你", "向尼"),
    "nian" to listOf("念", "年", "粘"),
    "niani" to listOf("念你", "年尼"),
    "haoxiang" to listOf("好像", "好想", "好向"),
    "xihuang" to listOf("喜欢", "细欢"),
    "xianni" to listOf("喜欢你", "细欢你"),
    "taoyan" to listOf("讨厌", "套厌"),
    "shengqi" to listOf("生气", "生汽"),
    "kaixin" to listOf("开心", "开新"),
    "nanguo" to listOf("难过", "南过"),
    "gaoxing" to listOf("高兴", "搞新"),
    "shangxin" to listOf("伤心", "上新"),
    "daxin" to listOf("担心", "大心"),
    
    // ===== 常用句子 =====
    "woxiangni" to listOf("我想你", "窝想你"),
    "woainima" to listOf("我爱你吗", "我爱你嘛"),
    "nizaiganma" to listOf("你在干嘛", "尼在干嘛"),
    "zennmeyang" to listOf("怎么样", "真么样"),
    "buxing" to listOf("不行", "步行"),
    "keyi" to listOf("可以", "客以"),
    "meiyou" to listOf("没有", "美油"),
    "buzhidao" to listOf("不知道", "布知道"),
    "zhidao" to listOf("知道", "只到"),
    "mingbai" to listOf("明白", "名白"),
    "dong" to listOf("懂", "东", "动", "冻"),
    "dongle" to listOf("懂了", "动了"),
    "bodong" to listOf("不懂", "布懂"),
    "haishi" to listOf("还是", "海是"),
    "yeshi" to listOf("也是", "野是"),
    "jiushi" to listOf("就是", "旧是"),
    "bushi" to listOf("不是", "布是"),
    "dangran" to listOf("当然", "党然"),
    "yiding" to listOf("一定", "已定"),
    "yinggai" to listOf("应该", "英改"),
    "bixu" to listOf("必须", "必虚"),
    "neng" to listOf("能", "嗯", "恩"),
    "buneng" to listOf("不能", "布能"),
    
    // ===== 网络用语 =====
    "zhuangb" to listOf("装逼", "装B"),
    "sha" to listOf("傻", "杀", "沙", "厦"),
    "shabi" to listOf("傻逼", "傻B"),
    "erbi" to listOf("二逼", "二B"),
    "niubi" to listOf("牛逼", "牛B"),
    "diay" to listOf("吊", "掉", "调"),
    "niub" to listOf("牛", "纽", "扭"),
    "caonima" to listOf("草泥马", "操你妈"),
    "wocao" to listOf("卧槽", "我操", "我草"),
    "woqu" to listOf("我去", "我趣"),
    "lese" to listOf("垃圾", "乐色"),
    "dosi" to listOf("逗死", "都死"),
    "haha" to listOf("哈哈", "哈哈哈"),
    "xixi" to listOf("嘻嘻", "西西"),
    "heihei" to listOf("嘿嘿", "黑黑"),
    "ehe" to listOf("呵呵", "恶和"),
    "ong" to listOf("哦", "噢", "喔"),
    "aha" to listOf("啊哈", "阿哈"),
    "baobao" to listOf("宝宝", "抱抱"),
    "qinaide" to listOf("亲爱的", "亲爱得"),
    "guigun" to listOf("乖", "怪", "拐"),
    "guai" to listOf("乖", "怪", "拐"),
    
    // ===== 问候短语 =====
    "chifanlema" to listOf("吃饭了吗", "吃饭了嘛"),
    "zaiganma" to listOf("在干嘛", "在干吗"),
    "chumenguang" to listOf("出去玩", "出去玩光"),
    "yiaiyong" to listOf("哎哟", "哎呦"),
    "tianya" to listOf("天哪", "天呀"),
    
    // ===== 程度副词 =====
    "feichang" to listOf("非常", "飞常"),
    "tingbucuo" to listOf("挺不错", "听不错"),
    "haixing" to listOf("还行", "还行"),
    "chabuduo" to listOf("差不多", "插不多"),
    "yidian" to listOf("一点", "已点"),
    "youyidian" to listOf("有一点", "有一点"),
    
    // ===== 助词 =====
    "de" to listOf("的", "得", "地", "德"),
    "le" to listOf("了", "乐", "勒"),
    "ma" to listOf("吗", "妈", "马", "麻"),
    "ne" to listOf("呢", "那", "内"),
    "a" to listOf("啊", "阿", "啊"),
    "ba" to listOf("吧", "把", "爸", "八"),
    "ya" to listOf("呀", "压", "牙", "鸭"),
    "wa" to listOf("哇", "挖", "蛙", "娃"),
    "ou" to listOf("哦", "噢", "偶", "藕"),
    "en" to listOf("嗯", "恩", "摁"),
    "eng" to listOf("嗯", "恩"),
    "ha" to listOf("哈", "蛤", "虾"),
    
    // ===== 称呼 =====
    "baba" to listOf("爸爸", "粑粑"),
    "mama" to listOf("妈妈", "妈嘛"),
    "gege" to listOf("哥哥", "歌歌"),
    "jiejie" to listOf("姐姐", "节节"),
    "didi" to listOf("弟弟", "底底"),
    "meimei" to listOf("妹妹", "美眉"),
    "yeye" to listOf("爷爷", "叶叶"),
    "nainai" to listOf("奶奶", "奈奈"),
    "shushu" to listOf("叔叔", "书书"),
    "ayi" to listOf("阿姨", "阿仪"),
    "laoshi" to listOf("老师", "老实"),
    "tongxue" to listOf("同学", "通学"),
    "pengyou" to listOf("朋友", "朋有"),
    "laoban" to listOf("老板", "老版"),
    
    // ===== 常见地名 =====
    "beijing" to listOf("北京", "被京"),
    "shanghai" to listOf("上海", "尚海"),
    "guangzhou" to listOf("广州", "光州"),
    "shenzheng" to listOf("深圳", "深证"),
    "hangzhou" to listOf("杭州", "航州"),
    "nanjing" to listOf("南京", "南金"),
    "chengdu" to listOf("成都", "成度"),
    "wuhan" to listOf("武汉", "无汉"),
    "xian" to listOf("西安", "仙", "线", "现"),
    "chongqing" to listOf("重庆", "重青"),
    
    // ===== 其他常用 =====
    "zhengzai" to listOf("正在", "证在"),
    "yijing" to listOf("已经", "以经"),
    "ganggang" to listOf("刚刚", "钢钢"),
    "yihuir" to listOf("一会儿", "一会尔"),
    "mashang" to listOf("马上", "马尚"),
    "xianzai" to listOf("现在", "现再"),
    "yiqian" to listOf("以前", "以钱"),
    "yihou" to listOf("以后", "以厚"),
    "biantai" to listOf("变态", "变太"),
    "xuyaao" to listOf("需要", "须要"),
    "zhongyao" to listOf("重要", "重药"),
    "zhuyao" to listOf("主要", "主药"),
    "biyao" to listOf("必要", "避药"),
    "difang" to listOf("地方", "地放"),
    "weni" to listOf("问题", "问替"),
    "fangan" to listOf("方案", "方按"),
    "yiyang" to listOf("一样", "异样"),
    "buyiyang" to listOf("不一样", "布一样"),
    "tinghao" to listOf("挺好", "听好"),
    "haowan" to listOf("好玩", "好晚"),
    "youyi" to listOf("意思", "有意"),
    "meiyouyi" to listOf("没有意思", "美有意思"),
    "youyis" to listOf("有意思", "有意死"),
    "teyi" to listOf("特意", "特异"),
    "gongyi" to listOf("故意", "工意"),
    "yijing" to listOf("已经", "以经"),
    "rugu" to listOf("如果", "入果"),
    "yaoshi" to listOf("要是", "钥匙"),
    "zhiyou" to listOf("只有", "直邮"),
    "zhiyao" to listOf("只要", "制要"),
    "jiyao" to listOf("既要", "即要"),
    "suoyi" to listOf("所以", "锁以"),
    "yinswei" to listOf("因为", "音位"),
    "danshi" to listOf("但是", "蛋是"),
    "keshi" to listOf("可是", "客是"),
    "buguo" to listOf("不过", "不国"),
    "erqie" to listOf("而且", "而切"),
    "huozhe" to listOf("或者", "或着"),
    "haishi" to listOf("还是", "海是"),
    "yiji" to listOf("以及", "已极"),
    "lingwai" to listOf("另外", "另歪"),
    
    // ===== 疑问词 =====
    "shei" to listOf("谁", "水"),
    "shenma" to listOf("什么", "神马"),
    "na" to listOf("哪", "那", "拿", "纳"),
    "nali" to listOf("哪里", "那力"),
    "nawen" to listOf("那儿", "那儿"),
    "zenmeyang" to listOf("怎么样", "真么样"),
    "duoshaoren" to listOf("多少人", "多少忍"),
    "jidian" to listOf("几点", "机点"),
    "ji" to listOf("几", "机", "鸡", "极", "即"),
    
    // ===== 其他高频 =====
    "zhi" to listOf("之", "知", "只", "指", "纸", "支"),
    "dao" to listOf("到", "道", "刀", "导", "岛"),
    "gei" to listOf("给", "跟"),
    "gen" to listOf("跟", "根", "更"),
    "rang" to listOf("让", "嚷", "壤"),
    "jiao" to listOf("叫", "教", "交", "脚", "角", "觉"),
    "shou" to listOf("手", "首", "受", "售", "瘦"),
    "tou" to listOf("头", "投", "偷", "透"),
    "jiao" to listOf("脚", "角", "交", "教", "叫"),
    "yan" to listOf("眼", "言", "颜", "烟", "盐", "演"),
    "jing" to listOf("经", "静", "净", "境", "敬", "镜"),
    "dong" to listOf("动", "东", "懂", "冻", "洞"),
    "xi" to listOf("西", "系", "洗", "细", "喜", "戏"),
    "nang" to listOf("南", "难", "男"),
    "bei" to listOf("北", "被", "背", "杯", "倍"),
    "huang" to listOf("黄", "皇", "慌", "煌"),
    "heinan" to listOf("黑", "嘿"),
    "baise" to listOf("白", "百"),
    "hongse" to listOf("红", "洪", "宏"),
    "lvse" to listOf("绿", "律", "虑"),
    "lanse" to listOf("蓝", "篮", "兰"),
    "chengse" to listOf("橙", "成", "城"),
    "zise" to listOf("紫", "子", "字"),
    "huise" to listOf("灰", "会", "回", "汇"),
    "fense" to listOf("粉", "分", "份", "奋"),
    "jinse" to listOf("金", "今", "近", "进", "紧"),
    "yinse" to listOf("银", "音", "因", "引", "印"),
    "tong" to listOf("同", "通", "童", "铜", "痛"),
    "tie" to listOf("铁", "贴", "帖"),
    "mu" to listOf("木", "目", "母", "亩", "幕"),
    "shui" to listOf("水", "税", "谁", "睡"),
    "huo" to listOf("火", "活", "货", "或", "获", "伙"),
    "tu" to listOf("土", "图", "途", "吐", "兔")
)

// 最长匹配算法：拼音转汉字
fun pinyinToHanzi(pinyin: String): List<String> {
    if (pinyin.isBlank()) return emptyList()
    
    val input = pinyin.lowercase().trim()
    
    // 直接匹配
    pinyinDict[input]?.let { return it }
    
    // 尝试分词匹配
    val results = mutableListOf<String>()
    var i = 0
    while (i < input.length) {
        var matched = false
        // 从最长开始匹配（最长6个字符）
        for (len in minOf(6, input.length - i) downTo 1) {
            val sub = input.substring(i, i + len)
            val found = pinyinDict[sub]
            if (found != null) {
                results.add(found[0]) // 取第一个（最常用的）
                i += len
                matched = true
                break
            }
        }
        if (!matched) {
            // 没匹配到，保留原字符
            results.add(input[i].toString())
            i++
        }
    }
    
    return if (results.isNotEmpty()) listOf(results.joinToString("")) else emptyList()
}
