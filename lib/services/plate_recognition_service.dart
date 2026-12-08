/// ============================================================
/// 车牌 OCR 识别服务（Google ML Kit 离线文字识别）
/// 流程：拍照/选图 -> 识别图中文字 -> 正则筛出中国车牌号 -> 返回
/// 说明：识别结果可能与真实车牌有出入，界面上允许手动修改兜底
/// ============================================================
import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class PlateRecognitionService {
  final TextRecognizer _recognizer = TextRecognizer(script: TextRecognitionScript.chinese);

  /// 识别图片中的车牌号，识别不到返回 null
  Future<String?> recognize(String imagePath) async {
    final inputImage = InputImage.fromFile(File(imagePath));
    final recognizedText = await _recognizer.processImage(inputImage);

    // 把所有识别到的文字拼起来，去掉空格和换行，方便匹配
    final cleaned = recognizedText.text.replaceAll(RegExp(r'\s'), '');

    // 中国车牌正则：省份汉字 + 字母 + 5~6 位字母数字（含新能源）
    final regex = RegExp(
      r'[\u4e00-\u9fa5][A-Z][A-Z0-9]{5,6}',
      caseSensitive: false,
    );
    final match = regex.firstMatch(cleaned);
    if (match != null) {
      return match.group(0)!.toUpperCase();
    }

    // 兜底：有些识别结果把「·」或「-」混进来，先清洗再试一次
    final cleaned2 = cleaned.replaceAll(RegExp(r'[·•\-_]'), '');
    final match2 = regex.firstMatch(cleaned2);
    return match2?.group(0)?.toUpperCase();
  }

  void dispose() {
    _recognizer.close();
  }
}
