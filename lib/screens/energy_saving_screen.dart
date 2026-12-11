import 'package:flutter/material.dart';

import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../ui/motion.dart';

class EnergySavingScreen extends StatelessWidget {
  const EnergySavingScreen({super.key});

  static const tips = [
    (
      "١- زائد لائٹوں کا بندکرنا",
      "زائد لائٹوں کا جلنا بجلی کے بل میں اضافے کا سب سے بڑا‎باعث‎ہ ہے- بے جا لائٹوں کا جلتے رہنا بجلی کے بل میں اضافے کا بیس ہے ور اس چیزجائے‎ی ضررورت ہے ک جب لائٹس کی ضرورت نہ ہو تو انھیں بند کردیا جے",
    ),
    (
      "٢- قدرتی روشنی کا استعمال",
      "قدرتی روشنی کا استعمال بھی بجلی کا بل جائے‎ کرنے کا ایک ذریعہ ہے - گھروں کی تعمیر کے دوران یہ کوشش کی جے ک ککہکیوں کا رخ اس طرف ہو جہاں سے زیادہ سے زیادہ عرصے کے لیے سورج کی روشنی گھر میں آ سکے تا ک بجلی کی جائے‎ئٹس جلانے کی ضرورت نہ پڑے",
    ),
    (
      "٣- پانی کا کم استعمال",
      "پانی کا زیادہ استعمال بھی بجلی کے بل میں اضافے کا ایک باعث‎ ہے- پانی جتنا زیادہ استعمال ہوگا اتنی ہی زیادہ پانی کی موٹر چلےگی ور نتیجتن اتنا ہی بجلی کا استعمال زیادہ ہوگا جو کے زیادہ بل کی صورت میں صارف کو بھرنا ہوتا ہے",
    ),
    (
      "٤- بجلی کی اشیا کا پلگ نکل دیں",
      "اکثر اوقات بجلی کی اشیا ک پلگ ساکٹ میں لگے رہ جاتے ہیں جو بےدھیانی کے باعث‎ اکثر ان رہ جاتے ہیں جسکی وجہ سے بجلیکے بل میں اضافہ ہو سکتا ہے - لہٰذا جب اشیا استعمال نہ ہو رہی ہوں تو انکے پلگ نکل دیں.",
    ),
    (
      "٥- بجلی والے Geysen کا استعمال",
      "بجلی کا geysen بھی بجلی کے بل میں اضافے کا بڑا باعث‎ ہے - بجلی کے geysen کا تھرموستات ایسے سیٹ کیا جے کے اسکا استعمال کم سے کم ہو ور بجلی کا خرچ بھی نتیجتن کم ہو",
    ),
    (
      "٦- کپڑے دھونے کے لیے ٹھنڈے پانی کا استعمال",
      "کپڑے دھونے کے لیے گرم پانی کا استعمال بھی بجلی کے بل میں اضافے کا باعث‎ بن سکتا ہے - اگر آپ پانی گرم کرنے کے لیے بجلی کا گےسر استعمال کرتے ہیں تو دھونے میں ٹھنڈا پانی استعمال کرنے سے آپ یہ خرچ بچا سکتے ہیں",
    ),
    (
      "٧- فریج کا استعمال",
      "فر یجا کے تھرموسٹائٹ کو اس ترہان سے ایڈجسٹ کیا جے کے عمومی درجے کے درجہ حرارت تک کولنگ رہے- اسطرح فریج کم بجلی استعمال کرےگا ور بل میں بچت ہوگی",
    ),
    (
      "٩- مائکروویو کا استعمال",
      "مائکروویو کا استعمال بھی گھر میں کم سے کم کیا جاے- کوشش یہ کی جاے کے خانہ اس وقت بنایا جاے جب خانے کا وقت ہو- اسطرح بجا مائکروویو کے استعمال سے بچا جا سکتا ہے",
    ),
    (
      "١٠- لیپ ٹاپ استعمال کریں",
      "پرانے کمپیوٹر جو زیادہ بجلی کھاتے ہیں انکے مکبلے میں لیپ ٹاپ کا استعمال بجلی کے بل میں کمی کا باعث‎ بن سکتا ہے",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Energy Saving Tips')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
        children: [
          const FadeSlideIn(
            child: Eyebrow('Save energy', color: AppColors.deepForest),
          ),
          const SizedBox(height: 10),
          const FadeSlideIn(
            delay: Duration(milliseconds: 60),
            child: DisplayHeading(
              lines: [
                DisplayLine('CUT THE', color: AppColors.ink),
                // primaryText instead of primary (2.2:1 on background).
                DisplayLine('WASTE.', color: AppColors.primaryText),
              ],
              size: 34,
            ),
          ),
          const SizedBox(height: 10),
          FadeSlideIn(
            delay: const Duration(milliseconds: 120),
            child: Text(
              "دنیا بھر میں توانائی کا بحران اس وقت سب سے بڑا‎ مسلئہ‎ ہے- دنیا کے‎ تمام ممالک اس کوشش میں ہیں کے‎ کسی طریقے‎ سے توانائی کا استعمال کم سے کم کیا جائے‎ تاکہ‎ اس مسئلے‎ پر جلد از جلد قابو‎ پایا جا سکے- توانائی کے‎ اس بحران میں سب سے بڑا‎ مسلئہ‎ بجلی کا بڑھتا ہوا استعمال ہے - بجلی کا بے دریغ استعمال نہ صرف توانائی کے‎ بحران کا باعث‎ بنتا ہے بلکے جیب پر بھی بھاری‎ ثابت ہوتاہے- اس عمل کی اشد ضرورت ہے کے‎ صارفین بجلی کا استعمال ایسے کریں کے‎ اسکا بل کم سے کم کیا جا سکے. مندرجہ ذیل‎ لائنوں میں بجلی کا بل کم کرنے کے‎ چند طریقے‎ پیش کیے‎ جاتے ہیں-",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 20),
          for (var index = 0; index < tips.length; index++)
            FadeSlideIn(
              delay: Duration(milliseconds: 150 + 50 * (index > 8 ? 8 : index)),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _TipCard(index: index, tip: tips[index]),
              ),
            ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.index, required this.tip});

  final int index;
  final (String, String) tip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: index.isEven ? AppColors.surface : AppColors.pale,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.ink,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tip.$1, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(tip.$2, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
