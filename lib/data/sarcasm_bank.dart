import 'dart:math';
import '../models/currency.dart';
import '../models/stage_data.dart';

class SarcasmBank {
  static final _rng = Random();

  static const List<String> minorLines = [
    'قريبة أوي! بس غلطة صغيرة تفرق مع السواق 😂',
    'إنت كنت ماشي صح ووقعت في الآخر!',
    'واضح إنك ناسي تشرب شاي الصبح.',
    'حسابك حلو… ناقصه بس شوية تركيز.',
    'على مهلك يا باشا، الفكة بتطير منك!',
    'الرقم كان على طرف لسانك بس هرب 😅',
    'الركاب بيقولولك: راجعها تاني يا نجم!',
  ];

  static const List<String> bigLines = [
    'شكلك كنت ادبي',
    'إنت بتحسبها بالقرش ولا بالبركة؟ 😅',
    'يا سيدي دول كراسي مش أسهم في البورصة!',
    'الآلة الحاسبة بتبكي في الزاوية دلوقتي.',
    'المفروض نقعدك ورا ونعدّ إحنا!',
    'الحساب ده محتاج لجنة تحقيق!',
    'لو ده حسابك يبقى كلنا هنتخانق في الموقف 😂',
  ];

  static const List<String> negativeLines = [
    'ده انت ملكش فيها خالص😅',
    'باقي بالسالب؟ إنت بتاخد من الراجل مرتين؟! 🤣',
    'إيه ده؟ الراجل دافعلك فلوس وانت بتطالبه كمان!',
    'ده لو السواق شاف الحساب ده هينزلنا كلنا!',
    'دي رياضيات من كوكب تاني يا معلم 😅',
  ];

  static const List<String> shortDriverLines = [
    'ده انت ملكش فيها خالص😅',
    'السواق بيقولك: فين بقية الأجرة يا أستاذ؟!',
    'إنت كده بتدّي السواق تبرعات ولا إيه؟ 😂',
    'انزل عند أول مطب، الأجرة ناقصة!',
    'يا أسطى… ده ناقص منه حتة محترمة!',
  ];

  static const List<String> hugeFailLines = [
    'الورقة الكبيرة لخبطتك خالص يا بطل! 😅',
    'أول ما الورقة الضخمة طلعت نسيت جدول الضرب!',
    'الراجل ده معاك في العربية مش جاي يشتريها!',
    'شكلك كنت ادبي… وخصوصاً مع الورقة الكبيرة!',
    'الورقة دي وقّعت أعصاب الكرسي الأمامي كله!',
  ];

  static const List<String> timeoutLines = [
    'ده انت ملكش فيها خالص😅',
    'الركاب صبرهم خلص… نزلوا ومشوا!',
    'إحنا وصلنا آخر الخط وانت لسه بتجمع! 😂',
    'السواق لف ورجع وإنت لسه ماسك الفكة!',
  ];

  static const String stage60VictoryMessage =
      'عاش يا بطل، دلوقتي اقدر اسيبك تكمل🫡';

  static String pickFor(
    ErrorCategory category, {
    required ArabCurrency currency,
    HandPayment? highlightedHand,
  }) {
    if (category == ErrorCategory.perfect) {
      if (highlightedHand != null && highlightedHand.paidAmount > highlightedHand.fareDue) {
        return 'عاش عليك ${fmtAmount(highlightedHand.fareDue)} من '
            '${fmtAmount(highlightedHand.paidAmount)} الباقي '
            '${fmtAmount(highlightedHand.expectedChange)} ${currency.unit} عاش بجد.';
      }
      const generic = [
        'دماغك شغالة أسرع من السواق نفسه! 🫡',
        'أستاذ كرسي أمامي معتمد! 100% صح.',
        'مفيش ولا غلطة… المايكروباص كله بيسقفلك!',
      ];
      return generic[_rng.nextInt(generic.length)];
    }

    final list = switch (category) {
      ErrorCategory.minor => minorLines,
      ErrorCategory.big => bigLines,
      ErrorCategory.negative => negativeLines,
      ErrorCategory.shortDriver => shortDriverLines,
      ErrorCategory.hugeFail => hugeFailLines,
      ErrorCategory.timedOut => timeoutLines,
      ErrorCategory.perfect => minorLines,
    };
    return list[_rng.nextInt(list.length)];
  }
}
