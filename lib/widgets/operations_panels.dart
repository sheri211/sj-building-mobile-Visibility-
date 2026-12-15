import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../services/sj_api_client.dart';

const _pPanel = Color(0xFF15191C);
const _pRaised = Color(0xFF202529);
const _pLine = Color(0xFF2B3135);
const _pMuted = Color(0xFF9BA3A9);
const _pWhite = Color(0xFFE9EAEB);
const _pSilver = Color(0xFFC5CBD0);

Widget _panelCard(String title, String subtitle, IconData icon, Widget child) => Container(
  margin: const EdgeInsets.only(top: 14),
  padding: const EdgeInsets.all(15),
  decoration: BoxDecoration(color: _pPanel, borderRadius: BorderRadius.circular(17), border: Border.all(color: _pLine)),
  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Icon(icon, color: _pSilver, size: 20), const SizedBox(width: 9), Expanded(child: Text(title, style: const TextStyle(color: _pWhite, fontWeight: FontWeight.w700, fontSize: 13)))]),
    const SizedBox(height: 5),
    Text(subtitle, style: const TextStyle(color: _pMuted, fontSize: 10, height: 1.7)),
    const SizedBox(height: 12),
    child,
  ]),
);


class RoleGate extends StatelessWidget {
 const RoleGate({super.key, required this.allowedRoles, required this.child});
 final Set<String> allowedRoles;
 final Widget child;
 @override
 Widget build(BuildContext context) => ValueListenableBuilder<SjApiSession?>(
  valueListenable: SjApiClient.instance.sessionState,
  builder: (context, session, _) {
   if (session == null || !allowedRoles.contains(session.role)) return const SizedBox.shrink();
   return child;
  },
 );
}
const _buildingStaffRoles = <String>{'Manager','CompanyAdmin','SJ.SuperAdmin'};
const _facilityStaffRoles = <String>{'Manager','Facilities','CompanyAdmin','SJ.SuperAdmin'};
const _financeStaffRoles = <String>{'Manager','Accountant','CompanyAdmin','SJ.SuperAdmin'};

Widget _field(TextEditingController c, String label, {String? hint, TextInputType? keyboard, int maxLines = 1}) => Padding(
  padding: const EdgeInsets.only(bottom: 9),
  child: TextField(
    controller: c,
    keyboardType: keyboard,
    maxLines: maxLines,
    style: const TextStyle(color: _pWhite, fontSize: 12),
    decoration: InputDecoration(
      labelText: label, hintText: hint,
      labelStyle: const TextStyle(color: _pMuted, fontSize: 11),
      hintStyle: const TextStyle(color: _pMuted, fontSize: 10),
      filled: true, fillColor: _pRaised,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: _pLine)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: _pLine)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: _pSilver)),
    ),
  ),
);

String _apiMessage(Object error) => error is SjApiException ? error.message : 'عملیات انجام نشد؛ اتصال سرور را بررسی کنید.';
String? _idOf(dynamic value) => value is Map ? value['id']?.toString() : null;

class BuildingSetupPanel extends StatefulWidget {
 const BuildingSetupPanel({super.key});
 @override
 State<BuildingSetupPanel> createState()=>_BuildingSetupPanelState();
}
class _BuildingSetupPanelState extends State<BuildingSetupPanel>{
 final name=TextEditingController(),address=TextEditingController(),block=TextEditingController(text:'بلوک A'),floor=TextEditingController(text:'طبقه همکف'),floorNo=TextEditingController(text:'0'),unit=TextEditingController(),area=TextEditingController(),people=TextEditingController(text:'1');
 bool busy=false;String message='ساختمان، بلوک، طبقه و اولین واحد را به‌ترتیب در سرور ثبت می‌کند.';
 Future<void> create()async{
  if(busy)return;setState(()=>busy=true);
  try{
   final b=await SjApiClient.instance.postJson('/api/v1/buildings',{'name':name.text.trim(),'address':address.text.trim(),'timeZone':'Asia/Tehran'});
   final buildingId=_idOf(b);if(buildingId==null)throw const SjApiException('سرور شناسه ساختمان را برنگرداند.');
   final blockResult=await SjApiClient.instance.postJson('/api/v1/buildings/$buildingId/blocks',{'name':block.text.trim(),'sortOrder':0});
   final blockId=_idOf(blockResult);
   final floorResult=await SjApiClient.instance.postJson('/api/v1/buildings/$buildingId/floors',{'name':floor.text.trim(),'floorNumber':int.parse(floorNo.text),'blockId':blockId});
   final floorId=_idOf(floorResult);if(floorId==null)throw const SjApiException('طبقه ثبت شد اما شناسه آن دریافت نشد.');
   final unitResult=await SjApiClient.instance.postJson('/api/v1/buildings/$buildingId/floors/$floorId/units',{'unitNumber':unit.text.trim(),'areaSquareMeters':double.parse(area.text),'occupantCount':int.parse(people.text)});
   final unitId=_idOf(unitResult);
   if(mounted)setState(()=>message='ساختمان و ساختار اولیه ثبت شد. شناسه ساختمان: $buildingId | شناسه واحد: $unitId');
  }catch(e){if(mounted)setState(()=>message=_apiMessage(e));}
  finally{if(mounted)setState(()=>busy=false);}
 }
 @override void dispose(){for(final c in [name,address,block,floor,floorNo,unit,area,people]){c.dispose();}super.dispose();}
 @override Widget build(BuildContext context)=>RoleGate(
  allowedRoles: _buildingStaffRoles,
  child: _panelCard('ساختار ساختمان','ثبت پیاپی ساختمان، بلوک، طبقه و واحد در سرور',Icons.apartment_outlined,Column(children:[
   _field(name,'نام ساختمان'),_field(address,'نشانی کامل'),_field(block,'نام بلوک'),_field(floor,'عنوان طبقه'),_field(floorNo,'شماره طبقه',keyboard:TextInputType.number),_field(unit,'شماره واحد'),_field(area,'متراژ (مترمربع)',keyboard:const TextInputType.numberWithOptions(decimal:true)),_field(people,'تعداد ساکنان',keyboard:TextInputType.number),
   SizedBox(width:double.infinity,child:FilledButton(onPressed:busy?null:create,child:Text(busy?'در حال ثبت...':'ثبت ساختار ساختمان'))),
   const SizedBox(height:8),Text(message,style:const TextStyle(color:_pMuted,fontSize:10,height:1.7)),
  ])));
}

class MaintenanceRequestPanel extends StatefulWidget {
 const MaintenanceRequestPanel({super.key});
 @override
 State<MaintenanceRequestPanel> createState()=>_MaintenanceRequestPanelState();
}
class _MaintenanceRequestPanelState extends State<MaintenanceRequestPanel>{
 final building=TextEditingController(),unit=TextEditingController(),title=TextEditingController(),description=TextEditingController();
 String priority='Normal',message='درخواست به سرور ارسال می‌شود و در سوابق قابل پیگیری خواهد بود.';
 bool busy=false;
 List<Map<String,dynamic>> requests=[];
 List<Map<String,dynamic>> staff=[];
 final Map<String,String> statuses={};
 final Map<String,String?> assignees={};

 bool get canManage=>_facilityStaffRoles.contains(SjApiClient.instance.sessionState.value?.role);

 Future<void> submit()async{
  if(busy)return;
  setState(()=>busy=true);
  try{
   await SjApiClient.instance.postJson('/api/v1/maintenance-requests',{
    'buildingId':building.text.trim(),
    'unitId':unit.text.trim().isEmpty?null:unit.text.trim(),
    'title':title.text.trim(),'description':description.text.trim(),'priority':priority
   });
   if(mounted)setState(()=>message='درخواست تعمیرات با موفقیت در سرور ثبت شد.');
   await load();
  }catch(e){if(mounted)setState(()=>message=_apiMessage(e));}
  finally{if(mounted)setState(()=>busy=false);}
 }

 Future<void> load()async{
  setState(()=>busy=true);
  try{
   final result=await SjApiClient.instance.getJson('/api/v1/maintenance-requests');
   final raw=result is Map?result['items']:result;
   final loaded=raw is List?raw.whereType<Map>().map((x)=>Map<String,dynamic>.from(x)).toList():<Map<String,dynamic>>[];
   List<Map<String,dynamic>> loadedStaff=[];
   if(canManage){
    final directory=await SjApiClient.instance.getJson('/api/v1/organization/members');
    final members=directory is Map?directory['items']:directory;
    if(members is List)loadedStaff=members.whereType<Map>().map((x)=>Map<String,dynamic>.from(x)).where((x)=>x['role']=='Manager'||x['role']=='Facilities').toList();
   }
   if(mounted){
    setState((){
     requests=loaded;staff=loadedStaff;
     for(final item in requests){
      final id=item['id']?.toString()??'';
      statuses.putIfAbsent(id,()=>item['status']?.toString()??'Open');
      assignees.putIfAbsent(id,()=>item['assignedToUserId']?.toString());
     }
     message='${requests.length} درخواست قابل مشاهده دریافت شد.';
    });
   }
  }catch(e){if(mounted)setState(()=>message=_apiMessage(e));}
  finally{if(mounted)setState(()=>busy=false);}
 }

 Future<void> updateRequest(Map<String,dynamic> request)async{
  final id=request['id']?.toString();
  if(id==null||id.isEmpty||busy)return;
  setState(()=>busy=true);
  try{
   await SjApiClient.instance.patchJson('/api/v1/maintenance-requests/$id',{
    'status':statuses[id]??request['status']??'Open',
    'assignedToUserId':assignees[id],
    'dueAt':request['dueAt'],
   });
   if(mounted)setState(()=>message='وضعیت و مسئول درخواست به‌روزرسانی شد.');
   await load();
  }catch(e){if(mounted)setState(()=>message=_apiMessage(e));}
  finally{if(mounted)setState(()=>busy=false);}
 }

 @override void dispose(){for(final c in [building,unit,title,description]){c.dispose();}super.dispose();}

 Widget _requestCard(Map<String,dynamic> request){
  final id=request['id']?.toString()??'';
  final currentStatus=statuses[id]??request['status']?.toString()??'Open';
  final currentAssignee=assignees[id];
  final validAssignee=staff.any((m)=>m['userId']?.toString()==currentAssignee)?currentAssignee:null;
  return Container(
   margin:const EdgeInsets.only(top:9),padding:const EdgeInsets.all(12),
   decoration:BoxDecoration(color:_pRaised,borderRadius:BorderRadius.circular(12),border:Border.all(color:_pLine)),
   child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(request['title']?.toString()??'درخواست',style:const TextStyle(color:_pWhite,fontSize:11,fontWeight:FontWeight.w700)),
    const SizedBox(height:4),
    Text('وضعیت: ${request['status']??'—'} | اولویت: ${request['priority']??'—'}',style:const TextStyle(color:_pMuted,fontSize:10)),
    if(canManage)...[
     const SizedBox(height:9),
     DropdownButtonFormField<String>(
      initialValue:currentStatus,dropdownColor:_pPanel,
      decoration:const InputDecoration(labelText:'وضعیت جدید',labelStyle:TextStyle(color:_pMuted,fontSize:10)),
      items:const [
       DropdownMenuItem(value:'Open',child:Text('باز')),
       DropdownMenuItem(value:'Assigned',child:Text('تخصیص‌یافته')),
       DropdownMenuItem(value:'InProgress',child:Text('در حال انجام')),
       DropdownMenuItem(value:'Waiting',child:Text('در انتظار')),
       DropdownMenuItem(value:'Resolved',child:Text('رفع‌شده')),
       DropdownMenuItem(value:'Closed',child:Text('بسته')),
       DropdownMenuItem(value:'Cancelled',child:Text('لغوشده')),
      ],
      onChanged:(v)=>setState(()=>statuses[id]=v??currentStatus),
     ),
     const SizedBox(height:8),
     DropdownButtonFormField<String?>(
      initialValue:validAssignee,dropdownColor:_pPanel,
      decoration:const InputDecoration(labelText:'مسئول اجرا',labelStyle:TextStyle(color:_pMuted,fontSize:10)),
      items:[
       const DropdownMenuItem<String?>(value:null,child:Text('بدون مسئول')),
       ...staff.map((m)=>DropdownMenuItem<String?>(value:m['userId']?.toString(),child:Text(m['displayName']?.toString()??m['userName']?.toString()??'کاربر'))),
      ],
      onChanged:(v)=>setState(()=>assignees[id]=v),
     ),
     const SizedBox(height:8),
     SizedBox(width:double.infinity,child:OutlinedButton(onPressed:busy?null:()=>updateRequest(request),child:const Text('ذخیره تغییرات درخواست'))),
    ],
   ]),
  );
 }

 @override Widget build(BuildContext context)=>_panelCard('درخواست تعمیرات','ثبت خرابی، مشاهده سوابق و مدیریت وضعیت/مسئول برای نقش‌های مجاز',Icons.home_repair_service_outlined,Column(children:[
  _field(building,'شناسه ساختمان (UUID)'),_field(unit,'شناسه واحد (اختیاری)'),_field(title,'عنوان خرابی'),_field(description,'شرح کامل خرابی',maxLines:3),
  DropdownButtonFormField<String>(initialValue:priority,dropdownColor:_pRaised,decoration:const InputDecoration(labelText:'اولویت',labelStyle:TextStyle(color:_pMuted,fontSize:11)),items:const [DropdownMenuItem(value:'Low',child:Text('کم')),DropdownMenuItem(value:'Normal',child:Text('عادی')),DropdownMenuItem(value:'High',child:Text('زیاد')),DropdownMenuItem(value:'Urgent',child:Text('فوری'))],onChanged:(v)=>setState(()=>priority=v??'Normal')),
  const SizedBox(height:10),Row(children:[Expanded(child:FilledButton(onPressed:busy?null:submit,child:Text(busy?'در حال ارسال...':'ثبت درخواست'))),const SizedBox(width:8),OutlinedButton(onPressed:busy?null:load,child:const Text('بارگذاری سوابق'))]),
  const SizedBox(height:8),Text(message,style:const TextStyle(color:_pMuted,fontSize:10,height:1.7)),
  for(final request in requests.take(8))_requestCard(request),
 ]));
}

class FinanceOperationsPanel extends StatefulWidget {
 const FinanceOperationsPanel({super.key});
 @override
 State<FinanceOperationsPanel> createState()=>_FinanceOperationsPanelState();
}
class _FinanceOperationsPanelState extends State<FinanceOperationsPanel>{
 final building=TextEditingController(),title=TextEditingController(text:'شارژ ماهانه'),fixed=TextEditingController(text:'0'),area=TextEditingController(text:'0'),occupants=TextEditingController(text:'0'),equal=TextEditingController(text:'0'),period=TextEditingController(text:DateTime(DateTime.now().year,DateTime.now().month).toIso8601String().substring(0,10)),unit=TextEditingController();
 bool busy=false;String message='ابتدا قاعده شارژ را ثبت کنید؛ سپس صدور شارژ برای همان دوره را اجرا کنید.';
 Future<void> saveRule()async{
  await _run(()=>SjApiClient.instance.postJson('/api/v1/buildings/${building.text.trim()}/charge-rules',{'title':title.text.trim(),'fixedPerUnit':double.parse(fixed.text),'perSquareMeter':double.parse(area.text),'perOccupant':double.parse(occupants.text),'equalBuildingShare':double.parse(equal.text),'effectiveFrom':period.text.trim()}),'قاعده شارژ ثبت شد.');
 }
 Future<void> runCharge()async{
  await _run(()=>SjApiClient.instance.postJson('/api/v1/buildings/${building.text.trim()}/charge-runs',{'period':period.text.trim()}),'شارژ دوره صادر شد.');
 }
 Future<void> _run(Future<dynamic> Function() action,String success)async{
  if(busy)return;setState(()=>busy=true);
  try{final result=await action();if(mounted)setState(()=>message=result is Map?'$success مبلغ کل: ${result['total']??'ثبت شد'}':success);}
  catch(e){if(mounted)setState(()=>message=_apiMessage(e));}
  finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> statement()async{
  await _run(()=>SjApiClient.instance.getJson('/api/v1/buildings/${building.text.trim()}/units/${unit.text.trim()}/statement'),'صورت‌حساب دریافت شد.');
 }
 @override void dispose(){for(final c in [building,title,fixed,area,occupants,equal,period,unit]){c.dispose();}super.dispose();}
 @override Widget build(BuildContext context)=>ValueListenableBuilder<SjApiSession?>(
  valueListenable: SjApiClient.instance.sessionState,
  builder: (context, session, _) {
   final canManage = _financeStaffRoles.contains(session?.role);
   return _panelCard('موتور مالی و شارژ','تعریف قاعده ترکیبی، صدور شارژ دوره و مشاهده مانده واحد',Icons.account_balance_wallet_outlined,Column(children:[
    _field(building,'شناسه ساختمان (UUID)'),
    if(canManage)...[
     _field(title,'عنوان قاعده'),_field(fixed,'مبلغ ثابت هر واحد',keyboard:const TextInputType.numberWithOptions(decimal:true)),_field(area,'مبلغ هر مترمربع',keyboard:const TextInputType.numberWithOptions(decimal:true)),_field(occupants,'مبلغ هر نفر',keyboard:const TextInputType.numberWithOptions(decimal:true)),_field(equal,'سهم مساوی کل ساختمان',keyboard:const TextInputType.numberWithOptions(decimal:true)),_field(period,'تاریخ شروع/دوره (YYYY-MM-DD)'),
     Row(children:[Expanded(child:OutlinedButton(onPressed:busy?null:saveRule,child:const Text('ثبت قاعده شارژ'))),const SizedBox(width:8),Expanded(child:FilledButton(onPressed:busy?null:runCharge,child:const Text('صدور شارژ')))]),
     const Divider(color:_pLine,height:24),
    ],
    _field(unit,'شناسه واحد برای صورت‌حساب'),
    SizedBox(width:double.infinity,child:OutlinedButton(onPressed:busy?null:statement,child:const Text('دریافت صورت‌حساب واحد'))),
    const SizedBox(height:8),Text(canManage?message:'ثبت قاعده و صدور شارژ فقط برای نقش‌های مالی مجاز است؛ دسترسی صورت‌حساب با عضویت واحد کنترل می‌شود.',style:const TextStyle(color:_pMuted,fontSize:10,height:1.7)),
   ]));
  },
 );
}

class SmartDevicePanel extends StatefulWidget {
 const SmartDevicePanel({super.key});
 @override
 State<SmartDevicePanel> createState()=>_SmartDevicePanelState();
}
class _SmartDevicePanelState extends State<SmartDevicePanel>{
 final building=TextEditingController(),name=TextEditingController(),type=TextEditingController(text:'WaterLeakSensor'),external=TextEditingController();
 bool busy=false;String message='پس از ثبت دستگاه، کلید محرمانه فقط یک‌بار نمایش داده می‌شود.';
 String? secret;
 Future<void> register()async{
  if(busy)return;setState(()=>busy=true);
  try{final result=await SjApiClient.instance.postJson('/api/v1/devices',{'buildingId':building.text.trim(),'name':name.text.trim(),'deviceType':type.text.trim(),'externalDeviceId':external.text.trim()});if(mounted)setState(()=>secret=result['deviceSecret']?.toString());if(mounted)setState(()=>message='دستگاه ثبت شد. کلید را همین حالا کپی و در تنظیمات امن Firmware ذخیره کنید.');}
  catch(e){if(mounted)setState(()=>message=_apiMessage(e));}
  finally{if(mounted)setState(()=>busy=false);}
 }
 @override void dispose(){for(final c in [building,name,type,external]){c.dispose();}super.dispose();}
 @override Widget build(BuildContext context)=>RoleGate(
  allowedRoles: _facilityStaffRoles,
  child: _panelCard('ثبت دستگاه هوشمند','ثبت سنسور و صدور کلید اختصاصی برای ارسال امن داده',Icons.sensors_outlined,Column(children:[
   _field(building,'شناسه ساختمان (UUID)'),_field(name,'نام دستگاه'),_field(type,'نوع دستگاه'),_field(external,'شناسه سخت‌افزاری دستگاه'),
   SizedBox(width:double.infinity,child:FilledButton(onPressed:busy?null:register,child:Text(busy?'در حال ثبت...':'ثبت دستگاه'))),
   const SizedBox(height:8),Text(message,style:const TextStyle(color:_pMuted,fontSize:10,height:1.7)),
   if(secret!=null)Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:_pRaised,borderRadius:BorderRadius.circular(10)),child:Row(children:[Expanded(child:SelectableText(secret!,style:const TextStyle(color:_pSilver,fontSize:10))),IconButton(onPressed:()=>Clipboard.setData(ClipboardData(text:secret!)),icon:const Icon(Icons.copy,color:_pSilver))])),
  ])));
}

class CompanyPortfolioPanel extends StatefulWidget {
 const CompanyPortfolioPanel({super.key});
 @override
 State<CompanyPortfolioPanel> createState()=>_CompanyPortfolioPanelState();
}
class _CompanyPortfolioPanelState extends State<CompanyPortfolioPanel>{
 bool busy=false;String message='اطلاعات مدیریتی فقط برای نقش‌های مجاز سرور نمایش داده می‌شود.';
 Map<String,dynamic>? portfolio,platform;
 Future<void> load()async{
  if(busy)return;setState(()=>busy=true);
  try{
   final a=await SjApiClient.instance.getJson('/api/v1/company/portfolio');
   if(mounted)setState(()=>portfolio=Map<String,dynamic>.from(a as Map));
   try{final b=await SjApiClient.instance.getJson('/api/v1/sj/overview');if(mounted)setState(()=>platform=Map<String,dynamic>.from(b as Map));}catch(_){platform=null;}
   if(mounted)setState(()=>message='گزارش از سرور دریافت شد.');
  }catch(e){if(mounted)setState(()=>message=_apiMessage(e));}
  finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>RoleGate(
  allowedRoles: const {'CompanyAdmin','SJ.SuperAdmin'},
  child: _panelCard('پنل مدیریت شرکت و SJ','خلاصه عملکرد سازمان و در صورت دسترسی، شاخص‌های کل پلتفرم',Icons.admin_panel_settings_outlined,Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   SizedBox(width:double.infinity,child:FilledButton(onPressed:busy?null:load,child:Text(busy?'در حال دریافت...':'دریافت گزارش مدیریتی'))),
   if(portfolio!=null)Wrap(spacing:8,runSpacing:8,children:[
    _metric('ساختمان‌ها',portfolio!['buildings']),_metric('واحدها',portfolio!['units']),_metric('درخواست باز',portfolio!['openMaintenanceRequests']),_metric('مانده مطالبات',portfolio!['receivableBalance']),
   ]),
   if(platform!=null)Wrap(spacing:8,runSpacing:8,children:[
    _metric('سازمان‌های فعال',platform!['activeOrganizations']),_metric('ساختمان‌های کل',platform!['activeBuildings']),_metric('اعضای فعال',platform!['activeMemberships']),
   ]),
   const SizedBox(height:8),Text(message,style:const TextStyle(color:_pMuted,fontSize:10,height:1.7)),
  ])));
 Widget _metric(String label,dynamic value)=>Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:_pRaised,borderRadius:BorderRadius.circular(10)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value?.toString()??'—',style:const TextStyle(color:_pWhite,fontSize:15,fontWeight:FontWeight.w700)),Text(label,style:const TextStyle(color:_pMuted,fontSize:9))]));
}


class AssetRegistryPanel extends StatefulWidget {
 const AssetRegistryPanel({super.key});
 @override
 State<AssetRegistryPanel> createState()=>_AssetRegistryPanelState();
}
class _AssetRegistryPanelState extends State<AssetRegistryPanel> {
 final building=TextEditingController(),name=TextEditingController(),category=TextEditingController(),serial=TextEditingController(),warranty=TextEditingController(),service=TextEditingController();
 bool busy=false;
 String message='ثبت و مشاهده تجهیزات ساختمان؛ تاریخ‌ها با قالب YYYY-MM-DD وارد شوند.';
 List<Map<String,dynamic>> assets=[];
 Future<void> create() async {
  if(busy)return;
  setState(()=>busy=true);
  try {
   await SjApiClient.instance.postJson('/api/v1/assets',{
    'buildingId':building.text.trim(),'name':name.text.trim(),'category':category.text.trim(),
    'serialNumber':serial.text.trim().isEmpty?null:serial.text.trim(),
    'warrantyUntil':warranty.text.trim().isEmpty?null:warranty.text.trim(),
    'nextServiceOn':service.text.trim().isEmpty?null:service.text.trim(),
   });
   if(mounted)setState(()=>message='تجهیز در سرور ثبت شد.');
   await load();
  } catch(e) { if(mounted)setState(()=>message=_apiMessage(e)); }
  finally { if(mounted)setState(()=>busy=false); }
 }
 Future<void> load() async {
  if(building.text.trim().isEmpty){setState(()=>message='شناسه ساختمان را وارد کنید.');return;}
  try {
   final result=await SjApiClient.instance.getJson('/api/v1/buildings/${building.text.trim()}/assets');
   final raw=result is Map?result['items']:result;
   if(mounted)setState(()=>assets=raw is List?raw.whereType<Map>().map((x)=>Map<String,dynamic>.from(x)).toList():[]);
  } catch(e) { if(mounted)setState(()=>message=_apiMessage(e)); }
 }
 @override void dispose(){for(final c in [building,name,category,serial,warranty,service]){c.dispose();}super.dispose();}
 @override Widget build(BuildContext context)=>RoleGate(
  allowedRoles:_facilityStaffRoles,
  child:_panelCard('شناسنامه تجهیزات','ثبت دارایی، شماره سریال، گارانتی و موعد سرویس دوره‌ای',Icons.precision_manufacturing_outlined,Column(children:[
   _field(building,'شناسه ساختمان (UUID)'),_field(name,'نام تجهیز'),_field(category,'دسته‌بندی'),_field(serial,'شماره سریال (اختیاری)'),_field(warranty,'پایان گارانتی (YYYY-MM-DD)'),_field(service,'سرویس بعدی (YYYY-MM-DD)'),
   Row(children:[Expanded(child:FilledButton(onPressed:busy?null:create,child:Text(busy?'در حال ثبت...':'ثبت تجهیز'))),const SizedBox(width:8),OutlinedButton(onPressed:busy?null:load,child:const Text('بارگذاری'))]),
   const SizedBox(height:8),Text(message,style:const TextStyle(color:_pMuted,fontSize:10,height:1.7)),
   for(final a in assets.take(12))ListTile(dense:true,contentPadding:EdgeInsets.zero,title:Text(a['name']?.toString()??'تجهیز',style:const TextStyle(color:_pWhite,fontSize:11)),subtitle:Text('سرویس بعدی: ${a['nextServiceOn']??'ثبت نشده'}',style:const TextStyle(color:_pMuted,fontSize:10))),
  ])));
}

class LiveDashboardPanel extends StatefulWidget {
 const LiveDashboardPanel({super.key});
 @override
 State<LiveDashboardPanel> createState()=>_LiveDashboardPanelState();
}
class _LiveDashboardPanelState extends State<LiveDashboardPanel> {
 Map<String,dynamic>? summary;
 bool loading=false;
 String message='برای مشاهده آمار واقعی، ابتدا به سرور SJ وارد شوید.';
 @override
 void initState(){
  super.initState();
  SjApiClient.instance.sessionState.addListener(_onSessionChanged);
  if(SjApiClient.instance.sessionState.value!=null)_load();
 }
 void _onSessionChanged(){
  if(SjApiClient.instance.sessionState.value==null){
   if(mounted)setState(()=>summary=null);
  } else { _load(); }
 }
 Future<void> _load() async {
  if(SjApiClient.instance.sessionState.value==null)return;
  setState(()=>loading=true);
  try{
   final result=await SjApiClient.instance.getJson('/api/v1/dashboard/summary');
   if(mounted)setState(()=>summary=Map<String,dynamic>.from(result as Map));
   if(mounted)setState(()=>message='آمار از سرور دریافت شد.');
  }catch(e){if(mounted)setState(()=>message=_apiMessage(e));}
  finally{if(mounted)setState(()=>loading=false);}
 }
 @override
 void dispose(){SjApiClient.instance.sessionState.removeListener(_onSessionChanged);super.dispose();}
 Widget _metric(String label,dynamic value)=>Container(
  padding:const EdgeInsets.all(13),
  decoration:BoxDecoration(color:_pPanel,borderRadius:BorderRadius.circular(14),border:Border.all(color:_pLine)),
  child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Text(value?.toString()??'—',style:const TextStyle(color:_pWhite,fontSize:19,fontWeight:FontWeight.w700)),
   const SizedBox(height:4),Text(label,style:const TextStyle(color:_pMuted,fontSize:10)),
  ]),
 );
 @override
 Widget build(BuildContext context)=>Container(
  margin:const EdgeInsets.only(top:18),
  padding:const EdgeInsets.all(15),
  decoration:BoxDecoration(color:_pPanel,borderRadius:BorderRadius.circular(18),border:Border.all(color:_pLine)),
  child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Row(children:[
    const Expanded(child:Text('وضعیت زنده سامانه',style:TextStyle(color:_pWhite,fontSize:13,fontWeight:FontWeight.w700))),
    IconButton(onPressed:loading?null:_load,icon:const Icon(Icons.refresh,color:_pSilver,size:19)),
   ]),
   if(loading)const LinearProgressIndicator(),
   if(summary!=null)GridView.count(
    crossAxisCount:2,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),
    crossAxisSpacing:8,mainAxisSpacing:8,childAspectRatio:2.1,
    children:[
     _metric('ساختمان‌ها',summary!['buildingCount']),
     _metric('واحدهای مجاز',summary!['unitCount']),
     _metric('درخواست‌های باز',summary!['openMaintenanceRequests']),
     _metric('مانده مالی',summary!['receivableBalance']),
    ],
   ),
   const SizedBox(height:6),
   Text(message,style:const TextStyle(color:_pMuted,fontSize:10,height:1.7)),
  ]),
 );
}



class UnitMemberAssignmentPanel extends StatefulWidget {
 const UnitMemberAssignmentPanel({super.key});
 @override
 State<UnitMemberAssignmentPanel> createState()=>_UnitMemberAssignmentPanelState();
}
class _UnitMemberAssignmentPanelState extends State<UnitMemberAssignmentPanel> {
 final building=TextEditingController();
 List<Map<String,dynamic>> units=[];
 List<Map<String,dynamic>> members=[];
 String? selectedUnitId,selectedUserId;
 String occupancyRole='Owner';
 bool primary=true,busy=false;
 String message='واحد و عضو سازمان را بارگذاری کنید؛ فقط کاربران دارای نقش ساکن یا مستأجر قابل انتساب هستند.';
 Future<void> load() async {
  if(building.text.trim().isEmpty){setState(()=>message='شناسه ساختمان را وارد کنید.');return;}
  setState(()=>busy=true);
  try {
   final results=await Future.wait([
    SjApiClient.instance.getJson('/api/v1/buildings/${building.text.trim()}/structure'),
    SjApiClient.instance.getJson('/api/v1/organization/members'),
   ]);
   final structure=results[0] as Map;
   final rawUnits=structure['units'];
   final rawMembers=results[1];
   final nextUnits=rawUnits is List?rawUnits.whereType<Map>().map((x)=>Map<String,dynamic>.from(x)).toList():<Map<String,dynamic>>[];
   final nextMembers=rawMembers is List?rawMembers.whereType<Map>().map((x)=>Map<String,dynamic>.from(x)).where((x)=>x['role']=='Resident'||x['role']=='Tenant').toList():<Map<String,dynamic>>[];
   if(mounted){
    setState((){
     units=nextUnits;members=nextMembers;
     selectedUnitId=units.any((x)=>x['id']?.toString()==selectedUnitId)?selectedUnitId:(units.isEmpty?null:units.first['id']?.toString());
     selectedUserId=members.any((x)=>x['userId']?.toString()==selectedUserId)?selectedUserId:(members.isEmpty?null:members.first['userId']?.toString());
     message='${units.length} واحد و ${members.length} عضو ساکن/مستأجر مجاز دریافت شد.';
    });
   }
  } catch(e) {if(mounted)setState(()=>message=_apiMessage(e));}
  finally {if(mounted)setState(()=>busy=false);}
 }
 Future<void> assign() async {
  if(busy)return;
  if(selectedUnitId==null||selectedUserId==null){setState(()=>message='ابتدا یک واحد و یک عضو ساکن/مستأجر انتخاب کنید.');return;}
  setState(()=>busy=true);
  try {
   await SjApiClient.instance.postJson('/api/v1/units/$selectedUnitId/members',{
    'userId':selectedUserId,'occupancyRole':occupancyRole,'isPrimary':primary,
    'startDate':DateTime.now().toIso8601String().substring(0,10),
   });
   if(mounted)setState(()=>message='عضویت کاربر در واحد با موفقیت ثبت شد.');
  } catch(e) {if(mounted)setState(()=>message=_apiMessage(e));}
  finally {if(mounted)setState(()=>busy=false);}
 }
 @override void dispose(){building.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>RoleGate(
  allowedRoles:_buildingStaffRoles,
  child:_panelCard('تخصیص ساکن به واحد','اتصال حساب کاربر به واحد برای محدودسازی صورت‌حساب و درخواست‌های شخصی',Icons.person_pin_circle_outlined,Column(children:[
   _field(building,'شناسه ساختمان (UUID)'),
   SizedBox(width:double.infinity,child:OutlinedButton(onPressed:busy?null:load,child:const Text('بارگذاری واحدها و اعضا'))),
   if(units.isNotEmpty)DropdownButtonFormField<String>(
    initialValue:selectedUnitId,dropdownColor:_pRaised,
    decoration:const InputDecoration(labelText:'واحد',labelStyle:TextStyle(color:_pMuted,fontSize:11)),
    items:units.map((u)=>DropdownMenuItem(value:u['id']?.toString(),child:Text('واحد ${u['unitNumber']??'—'}'))).toList(),
    onChanged:(v)=>setState(()=>selectedUnitId=v),
   ),
   if(members.isNotEmpty)DropdownButtonFormField<String>(
    initialValue:selectedUserId,dropdownColor:_pRaised,
    decoration:const InputDecoration(labelText:'عضو سازمان',labelStyle:TextStyle(color:_pMuted,fontSize:11)),
    items:members.map((m)=>DropdownMenuItem(value:m['userId']?.toString(),child:Text('${m['displayName']??m['userName']??'کاربر'} — ${m['role']}'))).toList(),
    onChanged:(v)=>setState(()=>selectedUserId=v),
   ),
   if(members.isEmpty&&units.isNotEmpty)const Padding(padding:EdgeInsets.all(8),child:Text('هنوز کاربری با نقش ساکن یا مستأجر در این سازمان عضو نشده است.',style:TextStyle(color:_pMuted,fontSize:10))),
   DropdownButtonFormField<String>(
    initialValue:occupancyRole,dropdownColor:_pRaised,
    decoration:const InputDecoration(labelText:'نوع سکونت',labelStyle:TextStyle(color:_pMuted,fontSize:11)),
    items:const [DropdownMenuItem(value:'Owner',child:Text('مالک')),DropdownMenuItem(value:'Tenant',child:Text('مستأجر'))],
    onChanged:(v)=>setState(()=>occupancyRole=v??'Owner'),
   ),
   CheckboxListTile(value:primary,onChanged:(v)=>setState(()=>primary=v??false),title:const Text('واحد اصلی کاربر',style:TextStyle(color:_pWhite,fontSize:11)),contentPadding:EdgeInsets.zero,activeColor:_pSilver,checkColor:_pPanel),
   SizedBox(width:double.infinity,child:FilledButton(onPressed:busy||selectedUnitId==null||selectedUserId==null?null:assign,child:Text(busy?'در حال انجام...':'ثبت عضویت در واحد'))),
   const SizedBox(height:8),Text(message,style:const TextStyle(color:_pMuted,fontSize:10,height:1.7)),
  ])));
}
