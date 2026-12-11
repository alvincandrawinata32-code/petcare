import 'package:flutter/material.dart';

Future<void> tampilkanHapus({
  required BuildContext context,
  required String title,
  required String content,
  required VoidCallback onConfirm,
}){
  return showDialog(
    context: context,
    builder: (BuildContext context){
      return AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: (){
            Navigator.of(context).pop();
            onConfirm();
          },
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: (){
            Navigator.of(context).pop();
            onConfirm();
          },
          child: const Text('Hapus'),
        ),
      ],
      );
    },
  );
}