import { ClueDef, SceneDef, EventDef, EndingDef, JudgmentOption } from '../models/GameModels';

export const STORY_CASE_ID: string = 'mist_archive_case_01';
export const STORY_VERSION: number = 1;
export const STORY_TITLE: string = '雾隐档案';
export const STORY_SUBTITLE: string = '校史馆的十七分钟';

export const CLUES: ClueDef[] = [
  {
    id: 'c01',
    name: '展柜检修单',
    tag: '物证',
    icon: '🧾',
    summary: '锁芯在闭馆前被报修，代签人一栏写着苏禾。',
    detail: '检修事由：展柜锁芯发涩，需更换备用锁芯。报修时间 19:50，代签人：苏禾。纸页背面还有一枚暗房取件章。',
    source: '校史馆展厅 · 展柜底座'
  },
  {
    id: 'c02',
    name: '监控黑屏日志',
    tag: '时间',
    icon: '🕳',
    summary: '20:40 至 20:57，停止录制指令来自摄影社网段。',
    detail: '录像在 20:40 整黑屏，20:57 自动恢复。后台日志显示，停止录制指令来自内网终端 10.21.7.36，登记使用人是摄影社的苏禾。',
    source: '校史馆值班室 · 监控主机'
  },
  {
    id: 'c03',
    name: '1987年校报复印',
    tag: '文献',
    icon: '📰',
    summary: '1987年的校庆特刊记载：展柜里的徽章是复刻件。',
    detail: '头版照片中的原件编号为 1956-01，展柜里的徽章编号却是 1987-02。说明写着：为防原件氧化，特制复刻徽章一枚用于日常展陈。',
    source: '图书馆旧报刊室 · 闭架特刊'
  },
  {
    id: 'c04',
    name: '借阅登记',
    tag: '时间',
    icon: '📘',
    summary: '案发当天17:42，苏禾借走了1987年校庆特刊。',
    detail: '借阅人：苏禾。时间：案发当天 17:42。资料：《1987年校庆特刊》《校史馆展陈变更记录》。归还日期一栏为空白。',
    source: '图书馆旧报刊室 · 借阅台'
  },
  {
    id: 'c05',
    name: '47秒录音',
    tag: '证言',
    icon: '🎙',
    summary: '她说：如果展出的从一开始就是复制品，我们在庆祝什么？',
    detail: '录音中，苏禾的声音很轻：『如果展出的从一开始就是复制品，我们到底在庆祝什么？』背景是暗房定时器的滴答声。她还说，明天预展要把真正的编号拍下来。',
    source: '校史馆维修间 · 工具柜'
  },
  {
    id: 'c06',
    name: '暗房木盒',
    tag: '物证',
    icon: '📦',
    summary: '启明徽章藏在木盒里，背面编号为1956-01。',
    detail: '盒中是启明徽章，背面刻着 1956-01，夹层里压着一张 1987 年的复刻说明。盒盖内侧贴有便签：『请把它交给能分清复制品与谎言的人。』',
    source: '旧实验楼暗房 · 定时器暗格'
  }
];

export const SCENES: SceneDef[] = [
  {
    id: 's_hall',
    name: '校史馆',
    subtitle: '第一现场 · 闭馆后的展厅',
    icon: '🏛',
    accent: '#E7B567',
    description: '玻璃展柜、值班室与维修间，构成了二十点四十分之后的全部静止画面。',
    unlockHint: '',
    requiresEvents: [],
    requiresClues: [],
    requiresFlags: []
  },
  {
    id: 's_library',
    name: '图书馆',
    subtitle: '旧报刊室 · 纸页里的1987',
    icon: '📚',
    accent: '#73C9C2',
    description: '1987年的校庆特刊锁在闭架柜里，纸页比人更愿意说出细节。',
    unlockHint: '完成校史馆「展柜上的指纹」调查后解锁',
    requiresEvents: ['e02'],
    requiresClues: [],
    requiresFlags: []
  },
  {
    id: 's_lab',
    name: '旧实验楼',
    subtitle: '摄影社暗房 · 红灯下的47秒',
    icon: '🎞',
    accent: '#D99383',
    description: '红灯、定影液与一段录音，记录着另一个版本的故事。',
    unlockHint: '取得线索「借阅登记」后解锁',
    requiresEvents: [],
    requiresClues: ['c04'],
    requiresFlags: []
  }
];

export const EVENTS: EventDef[] = [
  {
    id: 'e01',
    sceneId: 's_hall',
    sequence: 1,
    title: '林老师的委托',
    kicker: '22:04 · 校史馆值班室',
    icon: '🗝',
    body: '晚上十点，校史馆只剩走廊尽头的一盏灯。林老师把一枚临时调查证推到你面前：『启明徽章不见了。闭馆后的十七分钟里，监控黑屏，展柜却没有被破坏。明天的预展不能开天窗，但我更不想要一个替罪羊。』',
    bodyVariants: [],
    lockHint: '',
    requiresEvents: [],
    requiresClues: [],
    requiresFlags: [],
    minClues: 0,
    choices: [
      {
        id: 'ask_scope',
        label: '先问清调查范围',
        result: '『只看事实。』林老师把三张门禁卡排开，『校史馆、图书馆、旧实验楼，天亮前给我一个能自圆其说的答案。』',
        addClueId: '',
        setFlags: ['scope_clear'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: false
      },
      {
        id: 'accept',
        label: '接过调查证',
        result: '你接过临时调查证和校史馆的备用钥匙。林老师把三张门禁卡推过来：『校史馆、旧报刊室、旧实验楼，都去看看。天亮前，我要知道这十七分钟里发生了什么。』',
        addClueId: '',
        setFlags: ['accepted'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: true
      }
    ]
  },
  {
    id: 'e02',
    sceneId: 's_hall',
    sequence: 2,
    title: '展柜上的指纹',
    kicker: '22:09 · 校史馆展厅',
    icon: '🔍',
    body: '展柜的玻璃没有裂纹，电子锁也完好，只有锁孔边缘有几道新鲜的银白色划痕。林老师反复确认：闭馆时，徽章还在。',
    bodyVariants: [],
    lockHint: '先完成「林老师的委托」',
    requiresEvents: ['e01'],
    requiresClues: [],
    requiresFlags: [],
    minClues: 0,
    choices: [
      {
        id: 'walk_around',
        label: '沿着展柜走一圈',
        result: '你在展柜侧面发现半枚鞋印，尺寸不大，鞋底有细密的菱形纹。旁边没有拖拽痕迹，徽章是被人从容取走的。',
        addClueId: '',
        setFlags: ['display_walked'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: false
      },
      {
        id: 'inspect_lock',
        label: '检查锁芯和缝隙',
        result: '锁芯没有被暴力破坏，更像是有人用备用钥匙打开了它。你在展柜底座摸到一张折起来的检修单：报修人是维修间，代签人却是苏禾。',
        addClueId: 'c01',
        setFlags: ['lock_studied'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: true
      }
    ]
  },
  {
    id: 'e03',
    sceneId: 's_hall',
    sequence: 3,
    title: '值班室的监控',
    kicker: '22:16 · 校史馆值班室',
    icon: '📹',
    body: '值班室的台灯下，顾师傅正反复擦着保温杯。他听见『监控』两个字，手停了一下。',
    bodyVariants: [],
    lockHint: '先完成「展柜上的指纹」',
    requiresEvents: ['e02'],
    requiresClues: [],
    requiresFlags: [],
    minClues: 0,
    choices: [
      {
        id: 'chat_guard',
        label: '先和顾师傅聊聊昨晚的情况',
        result: '顾师傅叹了口气：『闭馆前摄影社的小苏来拍展品，走的时候手里多了个黑色器材包。我以为那是相机。』他的语气松了下来。',
        addClueId: '',
        setFlags: ['guard_calm'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: false
      },
      {
        id: 'check_monitor',
        label: '调取20:40到20:57的监控日志',
        result: '录像在 20:40 整黑屏，20:57 自动恢复。后台日志里，一条停止录制的指令来自摄影社网段的终端，登记使用人是苏禾。',
        addClueId: 'c02',
        setFlags: ['guard_pressed'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: true
      }
    ]
  },
  {
    id: 'e04',
    sceneId: 's_hall',
    sequence: 4,
    title: '维修间的录音笔',
    kicker: '22:24 · 校史馆维修间',
    icon: '🎚',
    body: '维修间弥漫着机油味。工具柜最下层压着一支录音笔，旁边是一张写得密密麻麻的维修登记簿。顾师傅抱着胳膊站在门口：『维修重地，你确定要翻？』',
    bodyVariants: [
      {
        requiresClues: [],
        requiresFlags: ['guard_calm'],
        forbiddenFlags: [],
        text: '维修间弥漫着机油味。顾师傅主动打开工具柜：『小苏下午来借过备用锁芯，登记本上没写。你听听这个，她当时落下的。』'
      }
    ],
    lockHint: '先完成「值班室的监控」',
    requiresEvents: ['e03'],
    requiresClues: [],
    requiresFlags: [],
    minClues: 0,
    choices: [
      {
        id: 'apologize_guard',
        label: '向顾师傅解释来意并道歉',
        result: '你把调查证和展柜锁孔的划痕照片递过去。顾师傅沉默了一会儿，侧身让开了工具柜：『看吧。别把年轻人一棍子打死。』',
        addClueId: '',
        setFlags: ['guard_calm'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: ['guard_calm'],
        completesEvent: false
      },
      {
        id: 'browse_register',
        label: '翻看维修登记簿',
        result: '登记簿上，展柜锁芯在 19:50 被报修，维修材料一栏写着『备用锁芯×1』，领取人签名却是苏禾。',
        addClueId: '',
        setFlags: ['register_seen'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: false
      },
      {
        id: 'check_toolbox',
        label: '打开工具柜检查',
        result: '工具柜里，录音笔的指示灯还在闪。47秒的录音里，苏禾的声音很轻：『如果展出的从一开始就是复制品，我们到底在庆祝什么？』背景里有暗房定时器的滴答声。',
        addClueId: 'c05',
        setFlags: ['recording_found'],
        requiresClues: [],
        requiresFlags: ['guard_calm'],
        forbiddenFlags: [],
        completesEvent: true
      }
    ]
  },
  {
    id: 'e05',
    sceneId: 's_library',
    sequence: 5,
    title: '旧报刊室的灰尘',
    kicker: '22:31 · 图书馆旧报刊室',
    icon: '📖',
    body: '图书馆的旧报刊室在闭馆后只开一盏应急灯。管理员周老师正把一摞发黄的合订本搬上书架，看见你，先指了指门口的登记台。',
    bodyVariants: [],
    lockHint: '完成校史馆「展柜上的指纹」后解锁',
    requiresEvents: ['e02'],
    requiresClues: [],
    requiresFlags: [],
    minClues: 0,
    choices: [
      {
        id: 'show_badge',
        label: '出示调查证，说明来意',
        result: '周老师核对了调查证，把开架区的钥匙推给你：『1987年以前的都在里面。闭架柜的钥匙我来管。』',
        addClueId: '',
        setFlags: ['library_access'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: true
      },
      {
        id: 'help_shelf',
        label: '先帮周老师搬完合订本',
        result: '你搬完最后一摞合订本，周老师把闭架柜钥匙递过来：『难得有学生愿意碰这些旧纸。你要找什么，我帮你翻。』',
        addClueId: '',
        setFlags: ['library_access', 'librarian_trust'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: true
      }
    ]
  },
  {
    id: 'e06',
    sceneId: 's_library',
    sequence: 6,
    title: '借阅登记',
    kicker: '22:36 · 旧报刊室借阅台',
    icon: '📋',
    body: '借阅登记台摊着一本蓝皮册子，最后一条记录停在案发当天傍晚。周老师把老花镜推到额头上，等你开口。',
    bodyVariants: [
      {
        requiresClues: [],
        requiresFlags: ['librarian_trust'],
        forbiddenFlags: [],
        text: '周老师把借阅登记和闭架柜钥匙一起推到你面前：『先看这个，1987年的特刊我替你留着。』'
      }
    ],
    lockHint: '先完成「旧报刊室的灰尘」',
    requiresEvents: ['e05'],
    requiresClues: [],
    requiresFlags: [],
    minClues: 0,
    choices: [
      {
        id: 'help_again',
        label: '帮周老师把剩下的合订本搬上书架',
        result: '周老师把闭架柜的钥匙在掌心掂了掂：『你要找1987年的特刊？我帮你调。』',
        addClueId: '',
        setFlags: ['librarian_trust'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: ['librarian_trust'],
        completesEvent: false
      },
      {
        id: 'chat_zhou',
        label: '问周老师对苏禾的印象',
        result: '『那孩子最近总泡在旧报刊里。』周老师说，『她问我1987年校庆特刊有没有电子版，我说只有纸的。』',
        addClueId: '',
        setFlags: ['zhou_view'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: false
      },
      {
        id: 'check_register',
        label: '核对借阅登记',
        result: '借阅人一栏写着苏禾，时间是案发当天 17:42，资料为《1987年校庆特刊》与《校史馆展陈变更记录》——归还日期空白。',
        addClueId: 'c04',
        setFlags: ['register_read'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: true
      }
    ]
  },
  {
    id: 'e07',
    sceneId: 's_library',
    sequence: 7,
    title: '1987年的头版',
    kicker: '22:43 · 旧报刊室闭架区',
    icon: '🗞',
    body: '1987年的校庆特刊被放在闭架柜最上层，封面是一张褪色的礼堂照片。柜门锁着，钥匙在周老师手里。',
    bodyVariants: [
      {
        requiresClues: [],
        requiresFlags: ['librarian_trust'],
        forbiddenFlags: [],
        text: '周老师已经替你打开了闭架柜。1987年的校庆特刊摆在最上层，封面是一张褪色的礼堂照片。'
      }
    ],
    lockHint: '先取得线索「借阅登记」',
    requiresEvents: [],
    requiresClues: ['c04'],
    requiresFlags: [],
    minClues: 0,
    choices: [
      {
        id: 'find_alone',
        label: '自己去找1987年特刊',
        result: '开架区只有1986年以前的期刊。1987年的特刊被锁在闭架柜里，需要管理员授权。',
        addClueId: '',
        setFlags: [],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: false
      },
      {
        id: 'help_again_lib',
        label: '先帮周老师整理闭架柜',
        result: '周老师看了看你挽起的袖子，把闭架柜钥匙递给你：『行，先帮我把这两层理出来。』',
        addClueId: '',
        setFlags: ['librarian_trust'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: ['librarian_trust'],
        completesEvent: false
      },
      {
        id: 'pull_special',
        label: '请周老师调出1987年特刊',
        result: '头版的照片里，启明徽章的背面编号是 1956-01；而展柜里的那一枚，背面印着 1987-02。头版说明写着：『为防原件氧化，特制复刻徽章用于日常展陈。』',
        addClueId: 'c03',
        setFlags: ['special_viewed'],
        requiresClues: [],
        requiresFlags: ['librarian_trust'],
        forbiddenFlags: [],
        completesEvent: true
      }
    ]
  },
  {
    id: 'e08',
    sceneId: 's_lab',
    sequence: 8,
    title: '暗房的红灯',
    kicker: '22:52 · 旧实验楼摄影社暗房',
    icon: '🔴',
    body: '旧实验楼三层的摄影社暗房只亮着一盏红灯。绳上挂着一排刚定影的照片，左下角是校史馆展柜的局部特写。',
    bodyVariants: [],
    lockHint: '先取得线索「借阅登记」',
    requiresEvents: [],
    requiresClues: ['c04'],
    requiresFlags: [],
    minClues: 0,
    choices: [
      {
        id: 'look_photos',
        label: '先看绳上的照片',
        result: '照片一张张拍的是徽章背面的编号：1956-01、1987-02，还有一张对比图。最后一张背面写着：『明天之前，必须让人看见。』',
        addClueId: '',
        setFlags: ['suhe_photos'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: true
      },
      {
        id: 'check_note',
        label: '翻看工作台上的留言本',
        result: '留言本停在最新一页，苏禾写了一半：『如果我把它拿走，是不是就变成了我最讨厌的那种人？』墨迹还没有干透。',
        addClueId: '',
        setFlags: ['suhe_note_hint'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: true
      }
    ]
  },
  {
    id: 'e09',
    sceneId: 's_lab',
    sequence: 9,
    title: '定时器下的木盒',
    kicker: '23:01 · 暗房定时器旁',
    icon: '⏱',
    body: '你把录音里的滴答声与暗房定时器对在一起。红灯下，定时器底座露出一截木盒的边角。',
    bodyVariants: [],
    lockHint: '需先取得「47秒录音」「1987年校报复印」「借阅登记」三条线索',
    requiresEvents: ['e08'],
    requiresClues: ['c03', 'c04', 'c05'],
    requiresFlags: [],
    minClues: 0,
    choices: [
      {
        id: 'look_sink',
        label: '先看看显影池',
        result: '显影池里泡着最后一张相纸，画面是展柜里的徽章。药水已经发黑，影像正一点点浮现。',
        addClueId: '',
        setFlags: ['sink_seen'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: false
      },
      {
        id: 'check_box',
        label: '检查定时器下的暗格',
        result: '暗格里是一只无漆木盒。启明徽章静静躺在绒布上，背面编号 1956-01。盒盖内侧的黄纸上写着一行小字：『请把它交给能分清复制品与谎言的人。』',
        addClueId: 'c06',
        setFlags: ['box_found'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: true
      }
    ]
  },
  {
    id: 'e10',
    sceneId: 's_lab',
    sequence: 10,
    title: '留言本的最后一页',
    kicker: '22:58 · 暗房工作台',
    icon: '📓',
    body: '工作台上的留言本被风吹到最后一页。纸页边缘有反复摩挲留下的毛边。',
    bodyVariants: [
      {
        requiresClues: [],
        requiresFlags: ['suhe_note_hint'],
        forbiddenFlags: [],
        text: '你刚才看到的那半句话，现在有了后半句。工作台上的留言本被风吹到最后一页，纸页边缘留下反复摩挲的毛边。'
      }
    ],
    lockHint: '先完成「暗房的红灯」',
    requiresEvents: ['e08'],
    requiresClues: [],
    requiresFlags: [],
    minClues: 0,
    choices: [
      {
        id: 'read_last',
        label: '读完最后一页',
        result: '『我没有想把徽章据为己有。可如果连编号都是假的，校庆在庆祝什么？明天预展，我会把它放回去，然后当着所有人的面，问出那个问题。』',
        addClueId: '',
        setFlags: ['message_read'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: true
      },
      {
        id: 'leave_it',
        label: '合上留言本',
        result: '你合上本子。纸页间掉出一张暗房取件单，日期停在三天前。',
        addClueId: '',
        setFlags: [],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: false
      }
    ]
  },
  {
    id: 'e11',
    sceneId: 's_lab',
    sequence: 11,
    title: '天台上的对质',
    kicker: '23:08 · 旧实验楼天台',
    icon: '🌫',
    body: '天台的风把晾晒的照片吹得哗哗响。苏禾背对你站在栏杆边，手里攥着一张没有寄出的明信片。',
    bodyVariants: [
      {
        requiresClues: ['c06'],
        requiresFlags: [],
        forbiddenFlags: [],
        text: '天台的风把晾晒的照片吹得哗哗响。苏禾背对你站在栏杆边，脚边放着一只黑色器材包。'
      }
    ],
    lockHint: '需先取得「47秒录音」并完成暗房调查',
    requiresEvents: ['e08'],
    requiresClues: ['c05'],
    requiresFlags: [],
    minClues: 0,
    choices: [
      {
        id: 'ask_recording',
        label: '直接问她那段47秒录音',
        result: '『是我录的。』苏禾没有回头，『我本来只想问清楚，为什么展品说明要写错。后来我发现，不是写错，是没人愿意改。』',
        addClueId: '',
        setFlags: ['direct_question', 'motive_known'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: true
      },
      {
        id: 'show_box',
        label: '把木盒放到她面前',
        result: '苏禾看见木盒，沉默了很久。『你找到它了。』她说，『1987年的特刊里写得很清楚，展柜里那枚是复刻件。可校史馆的介绍里，还把它写成1956年的原件。』',
        addClueId: '',
        setFlags: ['confession', 'motive_known'],
        requiresClues: ['c06'],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: true
      }
    ]
  },
  {
    id: 'e12',
    sceneId: 's_hall',
    sequence: 12,
    title: '把线索排成时间线',
    kicker: '23:18 · 校史馆展厅',
    icon: '🧩',
    body: '你在展柜前把现有的线索排开。拼图仍缺着角，贸然下结论，可能会让真正的答案沉进雾里。',
    bodyVariants: [
      {
        requiresClues: ['c01', 'c02', 'c03', 'c04', 'c05', 'c06'],
        requiresFlags: [],
        forbiddenFlags: [],
        text: '六条线索在展柜前铺开，时间、动机与物证终于互相咬合。证据链完整，只差最后一步判断。'
      }
    ],
    lockHint: '需完成天台对话，并至少收集 4 条线索',
    requiresEvents: ['e11'],
    requiresClues: [],
    requiresFlags: [],
    minClues: 4,
    choices: [
      {
        id: 'recheck_lock',
        label: '再检查一次展柜锁孔',
        result: '锁孔里的银白划痕与检修单上的日期对上了，但你还需要更多证据来完整地解释这十七分钟。',
        addClueId: '',
        setFlags: [],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: false
      },
      {
        id: 'build_timeline',
        label: '完成时间线复盘',
        result: '你把展柜、监控、旧报纸和录音按时间顺序排在一起。林老师打来电话：『预展还有一个小时，你决定怎么做了吗？』',
        addClueId: '',
        setFlags: ['final_ready'],
        requiresClues: [],
        requiresFlags: [],
        forbiddenFlags: [],
        completesEvent: true
      }
    ]
  }
];

export const ENDINGS: EndingDef[] = [
  {
    id: 'dawn',
    code: 'ENDING A',
    label: '真相结局',
    title: '晨雾散去',
    subtitle: '第 17 分钟之后，有人终于把灯打开了。',
    narrative: '你把六条线索按时间顺序摆在展柜前：19:50 的检修单、20:40 的黑屏、20:57 恢复的录像、1987 年校报上的复刻说明，以及暗房里那段 47 秒录音。林老师沉默了很久，最终拨通了校庆筹备组的电话。\n\n预展没有取消，而是多了一块新的说明牌：『展柜中的启明徽章为1987年复刻件；原件已在本次调查中重新登记。』苏禾站在人群后面，没有为自己辩解。她说，她原本只想要一个公开的解释，却在拿走徽章的那一刻，也拿走了别人查清事实的机会。\n\n学校成立了展陈复核小组，对校史馆的藏品说明逐一核对；苏禾因擅自取走展品接受了相应处理，但她在调查中主动交出了全部照片和录音。林老师把那枚编号 1956-01 的徽章放回展柜，换了新的说明牌。\n\n你合上调查记录。雾没有立刻散尽，但至少，十七分钟里的每一分钟，都开始有了名字。',
    closing: '六条线索全部找到，并提交了与证据链一致的最终判断。'
  },
  {
    id: 'fog',
    code: 'ENDING B',
    label: '迷雾结局',
    title: '雾锁钟楼',
    subtitle: '有些问题没有答案，有些答案没有被人听见。',
    narrative: '预展的灯准时亮起。展柜里摆着一枚徽章，说明牌上仍写着『1956年原件』。你提交的调查记录被归入案卷，卷宗编号贴在抽屉外侧，很快落了灰。\n\n也许证据链还缺着关键的一角，也许最后的判断偏离了事实，又或者你明明看见了全部真相，却选择了更安静的处理方式。无论哪一种，那十七分钟都没有被完整地解释。苏禾在预展开始前交还了徽章，校史馆没有复核说明牌，旧校报上的那行字继续躺在闭架柜里。\n\n三个月后，校庆特刊印了出来。照片里的徽章依然闪光，只是背面编号被角度遮住了。你偶尔会想起暗房里的红灯，以及那张没有冲洗完的相纸——如果当时再多查一步，故事会不会不同？',
    closing: '证据链未闭合、判断偏离事实，或最终处置方式未能指向公开复核。'
  }
];

export const SUSPECT_OPTIONS: JudgmentOption[] = [
  { id: 'suhe', label: '苏禾', hint: '校史馆学生助理 · 摄影社成员' },
  { id: 'cheng', label: '程野', hint: '摄影社社长' },
  { id: 'gu', label: '顾闻', hint: '校史馆值班保安' },
  { id: 'lin', label: '林老师', hint: '校史馆管理员' }
];

export const MOTIVE_OPTIONS: JudgmentOption[] = [
  { id: 'expose', label: '揭露复刻品真相', hint: '希望校庆前公开展陈说明中的错误' },
  { id: 'sell', label: '变卖徽章', hint: '因经济原因取走展品' },
  { id: 'grudge', label: '报复校史馆', hint: '因工作或评优纠纷心怀不满' },
  { id: 'mistake', label: '误拿未还', hint: '拍摄结束后忘记将徽章放回' }
];

export const ACTION_OPTIONS: JudgmentOption[] = [
  { id: 'open', label: '公开全部证据，推动复核', hint: '将线索交给校庆筹备组并启动展陈复核' },
  { id: 'private', label: '私下归还，内部处理', hint: '不公开细节，由校史馆内部消化' },
  { id: 'hide', label: '封存记录，不再追查', hint: '停止调查，将记录归档' }
];

export const ALL_CLUE_IDS: string[] = ['c01', 'c02', 'c03', 'c04', 'c05', 'c06'];
export const DAWN_SUSPECT: string = 'suhe';
export const DAWN_MOTIVE: string = 'expose';
export const DAWN_ACTION: string = 'open';
export const TOTAL_CLUES: number = 6;
export const TOTAL_EVENTS: number = 12;
export const TOTAL_SCENES: number = 3;
export const TOTAL_ENDINGS: number = 2;
