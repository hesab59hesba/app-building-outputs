import 'package:flutter/material.dart';

import 'models.dart';

const List<ExerciseCategory> categories = [
  ExerciseCategory(
    id: 'chest_back',
    name: 'الصدر والظهر',
    emoji: '🏋️',
    color: Color(0xFF00695C),
    exercises: [
      Exercise(
        id: 'pushup',
        name: 'الضغط الأرضي',
        emoji: '💪',
        target: 'الصدر والذراعان',
        description:
            'استلقه على يديك وقدميك مع إبقاء جسمك مستقيمًا، أنزل صدرك حتى يقترب '
            'من الأرض ثم ادفع لأعلى ببطء وتنفس بانتظام.',
        defaultSeconds: 30,
        kcalPerMinute: 8,
      ),
      Exercise(
        id: 'wallpush',
        name: 'الضغط على الحائط',
        emoji: '🧱',
        target: 'الصدر',
        description:
            'قف أمام الحائط وأمسكه بيديك على مستوى الكتف، اثنِ مرفقيك لاقتراب '
            'جسمك من الحائط ثم ارجع للخلف مع شد عضلات الصدر.',
        defaultSeconds: 40,
        kcalPerMinute: 4,
      ),
      Exercise(
        id: 'superman',
        name: 'تمرين السوبرمان',
        emoji: '🦸',
        target: 'الظهر وأسطوانة الجسم',
        description:
            'استلقِ على بطنك ومدّ ذراعيك للأمام، ارفع صدرك وساقيك معًا ببطء، '
            'اثبت ثانيتين ثم انزل، لتنشيط عضلات الظهر السفلية.',
        defaultSeconds: 30,
        kcalPerMinute: 5,
      ),
    ],
  ),
  ExerciseCategory(
    id: 'abs',
    name: 'البطن والجذع',
    emoji: '🧎',
    color: Color(0xFFEF6C00),
    exercises: [
      Exercise(
        id: 'crunch',
        name: 'تمرين الكرنش',
        emoji: '🌀',
        target: 'عضلات البطن',
        description:
            'استلقِ على ظهرك مع ثني ركبتيك ويداك خلف رأسك، ارفع كتفيك عن '
            'الأرض باستخدام عضلات البطن ثم انزل ببطء دون شد الرقبة.',
        defaultSeconds: 30,
        kcalPerMinute: 7,
      ),
      Exercise(
        id: 'plank',
        name: 'البلانك',
        emoji: '🧘',
        target: 'الجذع كاملًا',
        description:
            'اثبت على ساعديك وأطراف قدميك مع إبقاء جسمك خطًا مستقيمًا، '
            'اشد عضلات بطنك ومؤخرتك وتنفس بثبات حتى نهاية المدة.',
        defaultSeconds: 30,
        kcalPerMinute: 5,
      ),
      Exercise(
        id: 'legraise',
        name: 'رفع الأرجل مستلقيًا',
        emoji: '🤸',
        target: 'أسفل البطن',
        description:
            'استلقِ على ظهرك وضع يديك أسفل ظهرك، ارفع ساقيك مستقيمتين لأعلى '
            'ثم أنزلهما ببطء دون لمس الأرض لتسخير أسفل البطن.',
        defaultSeconds: 30,
        kcalPerMinute: 7,
      ),
    ],
  ),
  ExerciseCategory(
    id: 'legs',
    name: 'الأرجل والمؤخرة',
    emoji: '🦵',
    color: Color(0xFF3949AB),
    exercises: [
      Exercise(
        id: 'squat',
        name: 'تمرين السكوات',
        emoji: '🏋️',
        target: 'الفخذ والمؤخرة',
        description:
            'قف بقدميك بموضع عرض الحوض، أنزل وركيك للخلف والأسفل كأنك تجلس '
            'على كرسي مع إبقاء صدرك مرفوعًا ثم ارجع للوقوف.',
        defaultSeconds: 40,
        kcalPerMinute: 8,
      ),
      Exercise(
        id: 'lunge',
        name: 'الطعنات الأمامية',
        emoji: '🚶',
        target: 'الفخذ الأمامي',
        description:
            'اخطُ خطوة للأمام واثنِ ركبتك حتى تقترب من الأرض مع بقاء الركبة '
            'الأخرى مرفوعة، ارجع وبدّل الساقين بإيقاع ثابت.',
        defaultSeconds: 40,
        kcalPerMinute: 8,
      ),
      Exercise(
        id: 'calf',
        name: 'رفع السمانة',
        emoji: '🦶',
        target: 'السمانة',
        description:
            'قف مستقيمًا وارفع كعبيك لأعلى قدر الإمكان متوازنًا على أصابعك، '
            'اثبت لحظة في الأعلى ثم انزل ببطء لتقوية السمانة.',
        defaultSeconds: 30,
        kcalPerMinute: 4,
      ),
    ],
  ),
  ExerciseCategory(
    id: 'arms',
    name: 'الذراعان والكتفان',
    emoji: '💪',
    color: Color(0xFFC2185B),
    exercises: [
      Exercise(
        id: 'chairdips',
        name: 'ديبس على الكرسي',
        emoji: '🪑',
        target: 'الترايسبس',
        description:
            'اجلس على حافة كرسي ثابت وضع كفيك بجانب وركيك، انزل جسمك أمام '
            'الكرسي بثني المرفقيين ثم ادفع لأعلى بشدة الترايسبس.',
        defaultSeconds: 30,
        kcalPerMinute: 7,
      ),
      Exercise(
        id: 'bottlecurl',
        name: 'ثني البايسبس بزجاجتي ماء',
        emoji: '🍶',
        target: 'البايسبس',
        description:
            'قف ممسكًا زجاجتي ماء في كل يد، اثنِ مرفقيك وارفع الزجاجتين نحو '
            'كتفيك ببطء ثم انزل بتحكم كامل دون تأرجح الجسم.',
        defaultSeconds: 40,
        kcalPerMinute: 5,
      ),
      Exercise(
        id: 'punch',
        name: 'الملاكمة في الهواء',
        emoji: '🥊',
        target: 'الكتف والذراع',
        description:
            'قف بثني ركبتيك قليلًا وارمِ لكّين بالتناوب أمامك بسرعة متوسطة '
            'مع شد عضلات البطن، تمرين رائع للكتفين وحرق السعرات.',
        defaultSeconds: 40,
        kcalPerMinute: 8,
      ),
    ],
  ),
  ExerciseCategory(
    id: 'cardio',
    name: 'الكارديو',
    emoji: '🏃',
    color: Color(0xFFE64A19),
    exercises: [
      Exercise(
        id: 'run',
        name: 'الجري في المكان',
        emoji: '🏃',
        target: 'القلب والدورة الدموية',
        description:
            'اجرِ في مكانك برفع الركبتين عاليًا وحرّك ذراعيك بسرعة، حافظ على '
            'إيقاع ثابت وتنفس من الأنف لتحسين لياقتك القلبية.',
        defaultSeconds: 45,
        kcalPerMinute: 10,
      ),
      Exercise(
        id: 'jack',
        name: 'قفزات النجمة',
        emoji: '🌟',
        target: 'كامل الجسم',
        description:
            'قف وقدميك معًا ويداك بجانبك، اقفز مع فتح الساقين ورفع اليدين فوق '
            'الرأس ثم اقفز للعودة، من أفضل تمارين حرق الدهون.',
        defaultSeconds: 40,
        kcalPerMinute: 9,
      ),
      Exercise(
        id: 'climber',
        name: 'تسلق الجبل',
        emoji: '⛰️',
        target: 'البطن والقلب',
        description:
            'ابدأ بوضعية البلانك العالي، اسحب ركبة واحدة نحو صدرك بالتناوب '
            'بسرعة كأنك تجري وأنت في وضعية ميل الجبل.',
        defaultSeconds: 35,
        kcalPerMinute: 9,
      ),
    ],
  ),
  ExerciseCategory(
    id: 'stretch',
    name: 'الإطالة والاسترخاء',
    emoji: '🧘',
    color: Color(0xFF2E7D32),
    exercises: [
      Exercise(
        id: 'neck',
        name: 'إطالة الرقبة',
        emoji: '🙆',
        target: 'الرقبة والكتفان',
        description:
            'أمِل رأسك ببطء نحو الكتف الأيمن واثبت 15 ثانية ثم للآخر، وبعدها '
            'للأمام، بتمارين لطيفة تذيب توتر اليوم المتراكم.',
        defaultSeconds: 30,
        kcalPerMinute: 2,
      ),
      Exercise(
        id: 'hamstring',
        name: 'إطالة أوتار الركبة',
        emoji: '🪷',
        target: 'خلف الفخذ',
        description:
            'اجلس ومدّ ساقيك أمامك، انحنِ بظهر مستقيم نحو أصابع قدميك حتى '
            'تشعر بشد لطيف خلف الفخذ واثبت مع تنفس عميق.',
        defaultSeconds: 35,
        kcalPerMinute: 2,
      ),
      Exercise(
        id: 'childpose',
        name: 'وضعية الطفل',
        emoji: '🤲',
        target: 'الظهر والكتفان',
        description:
            'اجلس على كعبيك وامتد بجسمك للأمام حتى تلمس جبهتك الأرض ومدّ '
            'يديك للأمام، وضعية مثالية للاسترخاء وإطالة الظهر.',
        defaultSeconds: 40,
        kcalPerMinute: 2,
      ),
    ],
  ),
];

const List<WorkoutPlan> plans = [
  WorkoutPlan(
    id: 'beginner',
    title: 'خطة البداية القوية',
    emoji: '🌱',
    level: 'مبتدئ',
    description:
        'ثلاثة أيام لطيفة لتأسيس لياقتك خطوة بخطوة، مناسبة لمن يبدأ الرياضة '
        'لأول مرة أو يعود بعد انقطاع طويل.',
    days: [
      PlanDay('الإحماء والكارديو الخفيف', [
        PlanItem('run', 60),
        PlanItem('jack', 45),
        PlanItem('wallpush', 40),
        PlanItem('childpose', 40),
      ]),
      PlanDay('القوة الأساسية', [
        PlanItem('squat', 40),
        PlanItem('pushup', 30),
        PlanItem('plank', 30),
        PlanItem('hamstring', 35),
      ]),
      PlanDay('دائرة كامل الجسم', [
        PlanItem('jack', 40),
        PlanItem('squat', 40),
        PlanItem('pushup', 30),
        PlanItem('crunch', 30),
        PlanItem('neck', 30),
      ]),
    ],
  ),
  WorkoutPlan(
    id: 'burn',
    title: 'خطة حرق الدهون',
    emoji: '🔥',
    level: 'متوسط',
    description:
        'أربعة أيام عالية النشاط تركز على الكارديو وحرق السعرات مع لمسات '
        'قوة، لنتائج ملحوظة خلال أسابيع.',
    days: [
      PlanDay('كارديو صباحي مشتعل', [
        PlanItem('run', 60),
        PlanItem('jack', 45),
        PlanItem('climber', 35),
        PlanItem('run', 60),
      ]),
      PlanDay('بطن وأرجل', [
        PlanItem('squat', 45),
        PlanItem('lunge', 45),
        PlanItem('crunch', 35),
        PlanItem('plank', 40),
      ]),
      PlanDay('كارديو وقوة', [
        PlanItem('jack', 45),
        PlanItem('pushup', 35),
        PlanItem('climber', 35),
        PlanItem('chairdips', 30),
      ]),
      PlanDay('تنشيط خفيف', [
        PlanItem('run', 45),
        PlanItem('bottlecurl', 40),
        PlanItem('punch', 40),
        PlanItem('childpose', 40),
      ]),
    ],
  ),
  WorkoutPlan(
    id: 'muscle',
    title: 'خطة بناء العضلات',
    emoji: '💪',
    level: 'متقدم',
    description:
        'أربعة أيام مقسومة حسب مجموعات العضلات لمن يريد قوة وشكلًا عضليًا '
        'باستخدام وزن الجسم وأدوات منزلية بسيطة.',
    days: [
      PlanDay('صدر وظهر', [
        PlanItem('pushup', 40),
        PlanItem('superman', 35),
        PlanItem('wallpush', 45),
        PlanItem('pushup', 40),
      ]),
      PlanDay('ذراعان وكتفان', [
        PlanItem('chairdips', 35),
        PlanItem('bottlecurl', 45),
        PlanItem('punch', 45),
        PlanItem('chairdips', 35),
      ]),
      PlanDay('أرجل قوية', [
        PlanItem('squat', 50),
        PlanItem('lunge', 45),
        PlanItem('calf', 40),
        PlanItem('squat', 50),
      ]),
      PlanDay('جذع ومقاومة', [
        PlanItem('plank', 45),
        PlanItem('crunch', 40),
        PlanItem('legraise', 35),
        PlanItem('superman', 35),
      ]),
    ],
  ),
  WorkoutPlan(
    id: 'stretch',
    title: 'خطة الاسترخاء اليومي',
    emoji: '🧘',
    level: 'للجميع',
    description:
        'إطالات لطيفة يمكن أداؤها صباحًا أو مساءً، تقلل آلام الجلوس الطويل '
        'وتحسّن مرونتك ونومك.',
    days: [
      PlanDay('إطالة شاملة', [
        PlanItem('neck', 35),
        PlanItem('hamstring', 40),
        PlanItem('childpose', 45),
        PlanItem('superman', 30),
      ]),
      PlanDay('تهدئة مسائية', [
        PlanItem('childpose', 45),
        PlanItem('neck', 35),
        PlanItem('hamstring', 40),
      ]),
      PlanDay('تنشيط صباحي', [
        PlanItem('jack', 40),
        PlanItem('neck', 30),
        PlanItem('hamstring', 35),
      ]),
    ],
  ),
];

final Map<String, Exercise> exerciseById = {
  for (final category in categories)
    for (final exercise in category.exercises) exercise.id: exercise,
};
