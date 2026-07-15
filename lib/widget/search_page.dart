// search_page.dart
// import 'package:flutter/material.dart';

// class SearchPage extends StatelessWidget {
//   const SearchPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('بحث', style: TextStyle(color: Colors.white)),
//         // backgroundColor: Color(0xFF2A2F4F),
//         iconTheme: IconThemeData(color: Colors.white),
//       ),
//       // backgroundColor: Colors.white,
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: TextField(
//           decoration: InputDecoration(
//             hintText: 'ابحث هنا...',
//             border: OutlineInputBorder(),
//             prefixIcon: Icon(Icons.search),
//           ),
//           onChanged: (value) {
//             // هنا تقدر تضيف فلترة أو بحث ديناميكي
//           },
//         ),
//       ),
//     );
//   }
// }


// searchable_list_page.dart

// import 'package:flutter/material.dart';
// import 'custom_app_bar.dart';

// class SearchableListPage extends StatefulWidget {
//   @override
//   _SearchableListPageState createState() => _SearchableListPageState();
// }

// class _SearchableListPageState extends State<SearchableListPage> {
//   // القائمة الأصلية التي لا تتغير
//   final List<String> _allItems = [
//     'Ahmed Ali', 'Mohammed Saleh', 'Fatima Abdullah', 'Zainab Omar',
//     'Yusuf Ibrahim', 'Hassan Mahmoud', 'Ali Hassan', 'Sara Adel',
//     'Nour Khalid', 'Omar Sharif', 'Salma Jamal', 'Khalid Mansour'
//   ];

//   // القائمة التي سيتم عرضها، والتي تتغير بناءً on البحث
//   List<String> _filteredItems = [];
  
//   String _searchQuery = '';

//   @override
//   void initState() {
//     super.initState();
//     // في البداية، القائمة المفلترة تحتوي على كل العناصر
//     _filteredItems = _allItems;
//   }

//   // 1. الدالة المسؤولة عن منطق الفلترة
//   void _performSearch(String query) {
//     setState(() {
//       _searchQuery = query;
//       if (query.isEmpty) {
//         // إذا كان البحث فارغًا، اعرض كل العناصر
//         _filteredItems = _allItems;
//       } else {
//         // فلتر العناصر بناءً on النص
//         _filteredItems = _allItems
//             .where((item) => item.toLowerCase().contains(query.toLowerCase()))
//             .toList();
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       // 2. استخدام الـ AppBar المخصص وتمرير الدالة
//       appBar: CustomAppBar(
//         // title: 'Contacts',
//         onSearch: _performSearch,
//       ),
//       body: _filteredItems.isEmpty
//           ? Center(child: Text('No results found for "$_searchQuery"'))
//           : ListView.builder(
//               itemCount: _filteredItems.length,
//               itemBuilder: (context, index) {
//                 return ListTile(
//                   title: Text(_filteredItems[index]),
//                   leading: Icon(Icons.person),
//                 );
//               },
//             ),
//     );
//   }
// }



