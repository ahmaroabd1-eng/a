import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

const gold = Color(0xFFD6B36A);
const bg = Color(0xFF090B0A);
const panel = Color(0xFF151916);

void main() => runApp(const QiyadaApp());

class QiyadaApp extends StatelessWidget {
  const QiyadaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'القيادة عبدو',
    theme: ThemeData.dark().copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(primary: gold, secondary: gold, surface: panel),
      appBarTheme: const AppBarTheme(backgroundColor: bg, foregroundColor: gold, elevation: 0),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: const Color(0xFF202620),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: gold)),
        labelStyle: const TextStyle(color: Colors.white60),
      ),
    ),
    home: const Directionality(textDirection: TextDirection.rtl, child: HomeScreen()),
  );
}

class CaseRecord {
  String id, phone, reason, details, date;
  List<String> evidence;
  CaseRecord({required this.id, required this.phone, required this.reason, required this.details, required this.date, this.evidence = const []});
  Map<String, dynamic> toJson() => {'id':id,'phone':phone,'reason':reason,'details':details,'date':date,'evidence':evidence};
  factory CaseRecord.fromJson(Map<String,dynamic> j) => CaseRecord(id:j['id'], phone:j['phone'], reason:j['reason'], details:j['details'], date:j['date'], evidence:List<String>.from(j['evidence'] ?? []));
}

class HomeScreen extends StatefulWidget { const HomeScreen({super.key}); @override State<HomeScreen> createState()=>_HomeScreenState(); }
class _HomeScreenState extends State<HomeScreen> {
  int tab=0; List<CaseRecord> cases=[]; bool loading=true;
  @override void initState(){super.initState(); _load();}
  Future<void> _load() async { final p=await SharedPreferences.getInstance(); final raw=p.getString('cases') ?? '[]'; setState((){cases=(jsonDecode(raw) as List).map((e)=>CaseRecord.fromJson(e)).toList();loading=false;}); }
  Future<void> _save() async { final p=await SharedPreferences.getInstance(); await p.setString('cases',jsonEncode(cases.map((e)=>e.toJson()).toList())); }
  void _add(CaseRecord c){setState(()=>cases.insert(0,c));_save();}
  void _delete(CaseRecord c){setState(()=>cases.removeWhere((e)=>e.id==c.id));_save();}
  @override Widget build(BuildContext context){
    final pages=[_dashboard(), _casesPage(), _guidePage(), _aboutPage()];
    return Scaffold(body: SafeArea(child: loading?const Center(child:CircularProgressIndicator(color:gold)):pages[tab]),
      floatingActionButton: tab<2?FloatingActionButton.extended(backgroundColor:gold,foregroundColor:bg,onPressed:()=>_showAdd(),icon:const Icon(Icons.add),label:const Text('إضافة رقم',style:TextStyle(fontWeight:FontWeight.bold))):null,
      bottomNavigationBar: NavigationBar(backgroundColor:panel,indicatorColor:gold.withOpacity(.18),selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [
        NavigationDestination(icon:Icon(Icons.dashboard_outlined),selectedIcon:Icon(Icons.dashboard,color:gold),label:'الرئيسية'),
        NavigationDestination(icon:Icon(Icons.shield_outlined),selectedIcon:Icon(Icons.shield,color:gold),label:'السجلات'),
        NavigationDestination(icon:Icon(Icons.fact_check_outlined),selectedIcon:Icon(Icons.fact_check,color:gold),label:'دليل البلاغ'),
        NavigationDestination(icon:Icon(Icons.info_outline),selectedIcon:Icon(Icons.info,color:gold),label:'عن التطبيق'),
      ]));
  }
  Widget _header({String subtitle='حماية وتوثيق البلاغات'})=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[Container(width:48,height:48,decoration:BoxDecoration(color:gold.withOpacity(.13),borderRadius:BorderRadius.circular(15),border:Border.all(color:gold.withOpacity(.55))),child:const Icon(Icons.shield_moon_outlined,color:gold,size:28)),const SizedBox(width:12),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('القيادة عبدو',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:gold)),Text('WHATSAPP DEFENDER',style:TextStyle(fontSize:9,letterSpacing:2,color:Colors.white54))]),),const Icon(Icons.verified_user_outlined,color:gold)],),
    const SizedBox(height:9),Text(subtitle,style:const TextStyle(color:Colors.white54,fontSize:13)),const SizedBox(height:22)]);
  Widget _dashboard()=>ListView(padding:const EdgeInsets.fromLTRB(18,16,18,90),children:[_header(subtitle:'مساحتك الآمنة لإدارة البلاغات والأدلة'),
    Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:const LinearGradient(colors:[Color(0xFF283329),Color(0xFF111713)]),border:Border.all(color:gold.withOpacity(.45))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('خليك مسيطر.. ووثّق حقك',style:TextStyle(fontSize:21,fontWeight:FontWeight.bold)),const SizedBox(height:8),const Text('نظّم الأرقام المزعجة واحفظ الأدلة وجهّز بلاغًا واضحًا عند الحاجة.',style:TextStyle(color:Colors.white70,height:1.6)),const SizedBox(height:18),Row(children:[Expanded(child:_stat('إجمالي السجلات','${cases.length}',Icons.folder_copy_outlined)),const SizedBox(width:10),Expanded(child:_stat('أدلة محفوظة','${cases.fold<int>(0,(s,c)=>s+c.evidence.length)}',Icons.photo_library_outlined))])])),
    const SizedBox(height:24),_sectionTitle('اختصارات سريعة'),const SizedBox(height:12),Row(children:[Expanded(child:_quick('إضافة رقم',Icons.person_add_alt_1,()=>_showAdd())),const SizedBox(width:10),Expanded(child:_quick('دليل الإبلاغ',Icons.assignment_outlined,()=>setState(()=>tab=2)))]),const SizedBox(height:24),_sectionTitle('أحدث السجلات'),const SizedBox(height:10),
    if(cases.isEmpty)_empty('لسه مفيش أرقام مسجلة','اضغط «إضافة رقم» لبدء توثيق حالة حقيقية.') else ...cases.take(3).map(_caseTile),
    const SizedBox(height:18),const Text('تنبيه: التطبيق مستقل وغير تابع لواتساب. لا يرسل بلاغات تلقائية أو جماعية؛ استخدم الإبلاغ الرسمي للحالات الحقيقية فقط.',style:TextStyle(color:Colors.white38,fontSize:11,height:1.6))]);
  Widget _stat(String label,String value,IconData icon)=>Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:Colors.black26,borderRadius:BorderRadius.circular(15)),child:Row(children:[Icon(icon,color:gold),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value,style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold,color:gold)),Text(label,style:const TextStyle(fontSize:11,color:Colors.white60))]))]));
  Widget _sectionTitle(String t)=>Text(t,style:const TextStyle(fontSize:17,fontWeight:FontWeight.bold));
  Widget _quick(String t,IconData i,VoidCallback f)=>InkWell(onTap:f,borderRadius:BorderRadius.circular(16),child:Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(16),border:Border.all(color:gold.withOpacity(.2))),child:Column(children:[Icon(i,color:gold,size:27),const SizedBox(height:9),Text(t,style:const TextStyle(fontWeight:FontWeight.bold))])));
  Widget _casesPage()=>ListView(padding:const EdgeInsets.fromLTRB(18,16,18,90),children:[_header(subtitle:'كل الحالات التي وثّقتها في مكان واحد'),_sectionTitle('سجل الأرقام (${cases.length})'),const SizedBox(height:12),if(cases.isEmpty)_empty('السجل فارغ','أضف رقمًا لتسجيل تفاصيل الحالة والأدلة.') else ...cases.map(_caseTile)]);
  Widget _caseTile(CaseRecord c)=>Card(color:panel,margin:const EdgeInsets.only(bottom:10),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),side:BorderSide(color:gold.withOpacity(.13))),child:ListTile(contentPadding:const EdgeInsets.symmetric(horizontal:15,vertical:7),leading:CircleAvatar(backgroundColor:gold.withOpacity(.13),child:const Icon(Icons.phone_android,color:gold)),title:Text(c.phone,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('${c.reason} • ${c.date}\n${c.evidence.length} مرفق',style:const TextStyle(color:Colors.white54,height:1.6)),isThreeLine:true,trailing:PopupMenuButton<String>(icon:const Icon(Icons.more_vert,color:gold),onSelected:(v){if(v=='delete')_confirmDelete(c);if(v=='report')_prepareReport(c);if(v=='pdf')_exportPdf(c);},itemBuilder:(_)=>const [PopupMenuItem(value:'report',child:Text('تجهيز نص البلاغ')),PopupMenuItem(value:'pdf',child:Text('تصدير PDF')),PopupMenuItem(value:'delete',child:Text('حذف السجل'))])));
  Widget _guidePage()=>ListView(padding:const EdgeInsets.fromLTRB(18,16,18,90),children:[_header(subtitle:'خطوات عملية للإبلاغ عن الإساءة'),_guideCard('1','احتفظ بالدليل','صوّر الرسائل أو سجل المكالمات، واحتفظ بالتاريخ والسياق كاملين.'),_guideCard('2','استخدم أدوات واتساب','افتح المحادثة ثم اضغط اسم جهة الاتصال، واختر «إبلاغ» أو «حظر» حسب الحالة.'),_guideCard('3','قدّم بلاغًا دقيقًا','اذكر ما حدث بوضوح، ولا تضف ادعاءات أو معلومات غير متأكد منها.'),_guideCard('4','تابع سلامتك','لا تدخل في جدال مع المرسل، ولا تشارك بياناتك أو رموز التحقق.'),const SizedBox(height:12),Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:gold.withOpacity(.09),borderRadius:BorderRadius.circular(15),border:Border.all(color:gold.withOpacity(.25))),child:const Text('مهم: البلاغات الكيدية أو المتكررة دون سبب حقيقي قد تضر الآخرين وتضعف البلاغات الجادة. هذا التطبيق لا يتواصل مع واتساب نيابةً عنك.',style:TextStyle(color:gold,height:1.7)))]);
  Widget _guideCard(String n,String title,String body)=>Container(margin:const EdgeInsets.only(bottom:11),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(17)),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[CircleAvatar(backgroundColor:gold.withOpacity(.16),child:Text(n,style:const TextStyle(color:gold,fontWeight:FontWeight.bold))),const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:15)),const SizedBox(height:6),Text(body,style:const TextStyle(color:Colors.white60,height:1.6))]))]));
  Widget _aboutPage()=>ListView(padding:const EdgeInsets.all(18),children:[_header(subtitle:'هوية التطبيق ومعلوماته'),const SizedBox(height:20),const Icon(Icons.shield_moon_outlined,color:gold,size:80),const SizedBox(height:14),const Center(child:Text('القيادة عبدو',style:TextStyle(color:gold,fontSize:25,fontWeight:FontWeight.w900))),const Center(child:Text('WhatsApp Number Defender',style:TextStyle(color:Colors.white54,letterSpacing:1))),const SizedBox(height:25),_guideCard('✓','خصوصيتك أولًا','بيانات السجلات محفوظة محليًا على جهازك في هذه النسخة.'),_guideCard('✓','أداة مستقلة','التطبيق غير تابع أو معتمد من WhatsApp أو Meta.'),_guideCard('✓','استخدام مسؤول','مخصص لتوثيق الإساءة الحقيقية وتجهيز البلاغات الرسمية.')]);
  Widget _empty(String title,String body)=>Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(18)),child:Column(children:[const Icon(Icons.shield_outlined,color:gold,size:42),const SizedBox(height:10),Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:5),Text(body,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white54))]));
  Future<void> _showAdd() async {final phone=TextEditingController(),reason=TextEditingController(text:'رسائل مزعجة'),details=TextEditingController();final paths=<String>[];final picker=ImagePicker();
    await showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:panel,shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(24))),builder:(ctx)=>StatefulBuilder(builder:(ctx,setModal)=>Padding(padding:EdgeInsets.fromLTRB(18,20,18,MediaQuery.of(ctx).viewInsets.bottom+20),child:SingleChildScrollView(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[const Text('تسجيل حالة جديدة',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold,color:gold)),const SizedBox(height:16),TextField(controller:phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'رقم الهاتف مع مفتاح الدولة')),const SizedBox(height:10),TextField(controller:reason,decoration:const InputDecoration(labelText:'نوع الإساءة أو سبب البلاغ')),const SizedBox(height:10),TextField(controller:details,maxLines:4,decoration:const InputDecoration(labelText:'تفاصيل الواقعة والتاريخ (اختياري)')),const SizedBox(height:12),OutlinedButton.icon(onPressed:()async{final x=await picker.pickImage(source:ImageSource.gallery,imageQuality:80);if(x!=null){final dir=await getApplicationDocumentsDirectory();final name='evidence_${DateTime.now().microsecondsSinceEpoch}${x.path.substring(x.path.lastIndexOf('.'))}';final f=await File(x.path).copy('${dir.path}/$name');setModal(()=>paths.add(f.path));}},icon:const Icon(Icons.add_photo_alternate_outlined),label:Text('إرفاق صورة دليل (${paths.length})')),if(paths.isNotEmpty)Text('${paths.length} صورة مرفقة',style:const TextStyle(color:gold)),const SizedBox(height:15),ElevatedButton(onPressed:(){if(phone.text.trim().isEmpty)return;_add(CaseRecord(id:DateTime.now().microsecondsSinceEpoch.toString(),phone:phone.text.trim(),reason:reason.text.trim().isEmpty?'غير محدد':reason.text.trim(),details:details.text.trim(),date:DateTime.now().toString().substring(0,16),evidence:List.of(paths)));Navigator.pop(ctx);},style:ElevatedButton.styleFrom(backgroundColor:gold,foregroundColor:bg,padding:const EdgeInsets.all(15)),child:const Text('حفظ الحالة',style:TextStyle(fontWeight:FontWeight.bold)))]))));
  }
  void _confirmDelete(CaseRecord c)=>showDialog(context:context,builder:(ctx)=>AlertDialog(backgroundColor:panel,title:const Text('حذف السجل؟'),content:const Text('سيتم حذف بيانات الحالة من التطبيق.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('إلغاء')),TextButton(onPressed:(){_delete(c);Navigator.pop(ctx);},child:const Text('حذف',style:TextStyle(color:Colors.redAccent)))]));
  String _reportText(CaseRecord c)=>'بلاغ عن رقم: ${c.phone}\nنوع الإساءة: ${c.reason}\nالتاريخ: ${c.date}\nالتفاصيل: ${c.details}\n\nأرجو مراجعة الواقعة واتخاذ الإجراء المناسب وفق سياسات الخدمة. أرفقت الأدلة المتاحة.';
  void _prepareReport(CaseRecord c)=>showDialog(context:context,builder:(ctx)=>AlertDialog(backgroundColor:panel,title:const Text('نص بلاغ مقترح'),content:SingleChildScrollView(child:SelectableText(_reportText(c))),actions:[TextButton(onPressed:(){Clipboard.setData(ClipboardData(text:_reportText(c)));Navigator.pop(ctx);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم نسخ نص البلاغ')));},child:const Text('نسخ')),TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('إغلاق'))]));
  Future<void> _exportPdf(CaseRecord c) async {final doc=pw.Document();doc.addPage(pw.Page(build:(ctx)=>pw.Column(crossAxisAlignment:pw.CrossAxisAlignment.start,children:[pw.Text('AlQiyada Abdo - Case Record',style:pw.TextStyle(fontSize:20,fontWeight:pw.FontWeight.bold)),pw.SizedBox(height:20),pw.Text('Phone: ${c.phone}'),pw.Text('Category: ${c.reason}'),pw.Text('Date: ${c.date}'),pw.SizedBox(height:12),pw.Text('Details: ${c.details}'),pw.SizedBox(height:12),pw.Text('Evidence files attached in app: ${c.evidence.length}'),pw.SizedBox(height:20),pw.Text('Prepared by the user. This document is not an official WhatsApp report.')])));final dir=await getTemporaryDirectory();final file=File('${dir.path}/case_${c.id}.pdf');await file.writeAsBytes(await doc.save());await Share.shareXFiles([XFile(file.path)],text:'سجل الحالة - ${c.phone}');}
}
