import 'dart:io';

String removeEncryption(String content) {
  content = content.replaceAll(RegExp(r"^.*encryption_service\.dart.*$\r?\n", multiLine: true), '');
  
  while(content.contains('EncryptionService.encryptData(')) {
    int start = content.indexOf('EncryptionService.encryptData(');
    int contentStart = start + 'EncryptionService.encryptData('.length;
    int parens = 1;
    int end = contentStart;
    while(parens > 0 && end < content.length) {
      if (content[end] == '(') parens++;
      if (content[end] == ')') parens--;
      end++;
    }
    String inside = content.substring(contentStart, end - 1);
    content = content.substring(0, start) + inside + content.substring(end);
  }
  
  while(content.contains('EncryptionService.decryptData(')) {
    int start = content.indexOf('EncryptionService.decryptData(');
    int contentStart = start + 'EncryptionService.decryptData('.length;
    int parens = 1;
    int end = contentStart;
    while(parens > 0 && end < content.length) {
      if (content[end] == '(') parens++;
      if (content[end] == ')') parens--;
      end++;
    }
    String inside = content.substring(contentStart, end - 1);
    content = content.substring(0, start) + inside + content.substring(end);
  }
  return content;
}

void main() {
  final directory = Directory('d:/App_Flutter/level3/health_care_ai/lib/features/models');
  if (!directory.existsSync()) {
      print('Directory not found');
      return;
  }
  final files = directory.listSync().whereType<File>().where((f) => f.path.endsWith('.dart')).toList();
  
  for (var file in files) {
    String content = file.readAsStringSync();
    String newContent = removeEncryption(content);
    if (content != newContent) {
      file.writeAsStringSync(newContent);
      print('Processed ${file.path}');
    }
  }
}
