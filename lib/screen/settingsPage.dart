// import 'package:flutter/material.dart';

// class SettingsPage extends StatefulWidget {
//   @override
//   _SettingsPageState createState() => _SettingsPageState();
// }

// class _SettingsPageState extends State<SettingsPage> {
//   Locale _locale = Locale('ar'); // default language is Arabic

//   void _changeLanguage(Locale locale) {
//     setState(() {
//       _locale = locale;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Settings'),
//       ),
//       body: Column(
//         children: [
//           ListTile(
//             title: Text('Language'),
//             trailing: DropdownButton(
//               value: _locale,
//               onChanged: (Locale? locale) {
//                 _changeLanguage(locale!);
//               },
//               items: [
//                 DropdownMenuItem(
//                   child: Text('Arabic'),
//                   value: Locale('ar'),
//                 ),
//                 DropdownMenuItem(
//                   child: Text('English'),
//                   value: Locale('en'),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../main.dart'; // للتأكد من استدعاء LocaleController

class SettingsPage extends StatelessWidget {
  //  void _changeLanguage(Locale locale) {
  //   setState(() {
  //     _locale = locale;
  //   });
  // }
  @override
  Widget build(BuildContext context) {
    final LocaleController localeController = Get.find();

    return Scaffold(
      appBar: AppBar(
        title: Text('Setting'.tr),
      ),
      body: Column(
        children: [
          Card(
            elevation: 5,
            child: ListTile(
              title: Text('language'.tr),
              trailing: DropdownButton<String>(
                borderRadius: BorderRadius.all(Radius.circular(20)),
                value: Get.locale?.languageCode ?? 'ar',
                onChanged: (String? langCode) {
                  if (langCode != null) {
                    localeController.changeLang(langCode);
                  }
                },
                items: const [
                  DropdownMenuItem(
                    child: Text('العربية'),
                    value: 'ar',
                  ),
                  DropdownMenuItem(
                    child: Text('English'),
                    value: 'en',
                  ),
                ],
              ),
            ),
          ),
          
        ],
      ),
    );
  }
}
