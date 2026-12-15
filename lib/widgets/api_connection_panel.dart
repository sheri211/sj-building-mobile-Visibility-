import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../services/sj_api_client.dart';

const bg = Color(0xFF0B0C0D);
const panel = Color(0xFF15191C);
const raised = Color(0xFF202529);
const line = Color(0xFF2B3135);
const muted = Color(0xFF9BA3A9);
const white = Color(0xFFE9EAEB);
const silver = Color(0xFFC5CBD0);

class ApiConnectionPanel extends StatefulWidget {
  const ApiConnectionPanel({super.key});
  @override
  State<ApiConnectionPanel> createState() => _ApiConnectionPanelState();
}

class _ApiConnectionPanelState extends State<ApiConnectionPanel> {
  final base = TextEditingController();
  final user = TextEditingController();
  final password = TextEditingController();
  final organization = TextEditingController();
  bool busy = false;
  bool connected = false;
  String status = 'برای اتصال، نشانی HTTPS سرور و اطلاعات حساب را وارد کنید.';
  String role = '';

  @override
  void initState() {
    super.initState();
    SjApiClient.instance.sessionState.addListener(_onSessionChanged);
    _load();
  }

  void _onSessionChanged() {
    final session = SjApiClient.instance.sessionState.value;
    if (!mounted) return;
    setState(() {
      connected = session != null;
      role = session?.role ?? '';
      if (session != null) {
        base.text = session.baseUrl;
        organization.text = session.organizationId;
        status = 'حساب کاربری فعال است؛ دسترسی‌ها توسط سرور کنترل می‌شوند.';
      }
    });
  }

  Future<void> _load() async {
    try {
      final saved = await SjApiClient.instance.savedBaseUrl();
      var session = await SjApiClient.instance.session();
      var validationMessage = '';
      if (session != null) {
        try {
          await SjApiClient.instance.validateSession();
          validationMessage = 'نشست ذخیره‌شده توسط سرور تأیید شد.';
        } catch (_) {
          session = null;
          validationMessage = 'نشست قبلی قابل اعتبارسنجی نیست؛ دوباره وارد شوید یا اتصال سرور را بررسی کنید.';
        }
      }
      if (!mounted) return;
      setState(() {
        if (saved != null) base.text = saved;
        if (session != null) {
          connected = true;
          organization.text = session.organizationId;
          role = session.role;
          status = validationMessage;
        } else {
          connected = false;
          role = '';
          status = validationMessage.isEmpty ? status : validationMessage;
        }
      });
    } catch (_) {
      if (mounted) setState(() => status = 'ذخیره‌ساز امن دستگاه در دسترس نیست.');
    }
  }

  Future<void> _login() async {
    if (busy) return;
    setState(() { busy = true; status = 'در حال برقراری ارتباط امن...'; });
    try {
      await SjApiClient.instance.login(
        baseUrl: base.text,
        userName: user.text,
        password: password.text,
        organizationId: organization.text,
      );
      final session = await SjApiClient.instance.session();
      if (!mounted) return;
      setState(() {
        connected = true;
        role = session?.role ?? '';
        status = 'ورود موفق بود. توکن دسترسی به‌صورت امن روی دستگاه ذخیره شد.';
        password.clear();
      });
    } on SjApiException catch (e) {
      if (mounted) setState(() { connected = false; status = e.message; });
    } catch (_) {
      if (mounted) setState(() { connected = false; status = 'خطای غیرمنتظره در اتصال رخ داد.'; });
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _logout() async {
    await SjApiClient.instance.logout();
    if (!mounted) return;
    setState(() {
      connected = false;
      role = '';
      status = 'از حساب کاربری خارج شدید.';
    });
  }

  @override
  void dispose() {
    SjApiClient.instance.sessionState.removeListener(_onSessionChanged);
    base.dispose();
    user.dispose();
    password.dispose();
    organization.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: line)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.cloud_done_outlined, color: silver, size: 21),
        const SizedBox(width: 9),
        const Expanded(child: Text('اتصال امن به سرور SJ', style: TextStyle(color: white, fontSize: 14, fontWeight: FontWeight.w700))),
        if (connected) const Text('متصل', style: TextStyle(color: silver, fontSize: 10, fontWeight: FontWeight.w700)),
      ]),
      const SizedBox(height: 8),
      const Text('آدرس سرور باید HTTPS باشد. اطلاعات ورود و توکن در حافظه امن اندروید نگهداری می‌شوند.', style: TextStyle(color: muted, fontSize: 10, height: 1.8)),
      const SizedBox(height: 14),
      _field(base, 'نشانی سرور', hint: 'https://api.example.com', keyboard: TextInputType.url),
      const SizedBox(height: 9),
      _field(organization, 'شناسه سازمان (Organization ID)', hint: 'UUID سازمان'),
      const SizedBox(height: 9),
      _field(user, 'نام کاربری یا ایمیل', hint: 'نام کاربری'),
      const SizedBox(height: 9),
      if (!connected) _field(password, 'رمز عبور', hint: 'رمز عبور حساب', obscure: true),
      const SizedBox(height: 12),
      if (connected)
        Row(children: [
          Expanded(child: Text('نقش فعال: $role', style: const TextStyle(color: silver, fontSize: 11))),
          OutlinedButton(onPressed: busy ? null : _logout, child: const Text('خروج امن')),
        ])
      else
        SizedBox(width: double.infinity, child: FilledButton(
          onPressed: busy ? null : _login,
          child: Text(busy ? 'در حال اتصال...' : 'ورود امن'),
        )),
      const SizedBox(height: 10),
      Text(status, style: const TextStyle(color: muted, fontSize: 10, height: 1.8)),
    ]),
  );

  Widget _field(TextEditingController controller, String label, {String? hint, bool obscure = false, TextInputType? keyboard}) => TextField(
    controller: controller,
    obscureText: obscure,
    keyboardType: keyboard,
    autocorrect: false,
    enableSuggestions: !obscure,
    style: const TextStyle(color: white, fontSize: 12),
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: muted, fontSize: 11),
      hintStyle: const TextStyle(color: muted, fontSize: 10),
      filled: true,
      fillColor: raised,
      border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide(color: line)),
      enabledBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide(color: line)),
      focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide(color: silver)),
    ),
  );
}


class UserInvitationPanel extends StatefulWidget {
 const UserInvitationPanel({super.key});
 @override
 State<UserInvitationPanel> createState()=>_UserInvitationPanelState();
}
class _UserInvitationPanelState extends State<UserInvitationPanel> {
 final email=TextEditingController();
 String role='Resident';
 bool busy=false;
 String message='دعوت‌نامه یک‌بارمصرف ۲۴ ساعته برای کاربر صادر می‌شود.';
 String? token;
 Future<void> create() async {
  if(busy)return;
  setState(()=>busy=true);
  try {
   final result=await SjApiClient.instance.postJson('/api/v1/auth/invitations',{'email':email.text.trim(),'role':role});
   if(mounted)setState(()=>token=result['invitationToken']?.toString());
   if(mounted)setState(()=>message='دعوت‌نامه ایجاد شد. توکن فقط همین‌بار نمایش داده می‌شود؛ آن را از مسیر امن به کاربر بدهید.');
   email.clear();
  } catch(e) {
   if(mounted)setState(()=>message=e is SjApiException?e.message:'صدور دعوت‌نامه انجام نشد.');
  } finally { if(mounted)setState(()=>busy=false); }
 }
 @override void dispose(){email.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>ValueListenableBuilder<SjApiSession?>(
  valueListenable:SjApiClient.instance.sessionState,
  builder:(context,session,_) {
   final isSuperAdmin=session?.role=='SJ.SuperAdmin';
   final allowed=isSuperAdmin||session?.role=='CompanyAdmin';
   if(!allowed)return const SizedBox.shrink();
   final roles=<String>['Resident','Tenant','Manager','Accountant','Facilities','Guard','BoardMember'];
   if(isSuperAdmin)roles.add('CompanyAdmin');
   if(!roles.contains(role))role='Resident';
   return Container(
    margin:const EdgeInsets.only(top:14),padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(17),border:Border.all(color:line)),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     const Text('مدیریت اعضا و دعوت‌نامه',style:TextStyle(color:white,fontSize:13,fontWeight:FontWeight.w700)),
     const SizedBox(height:6),
     const Text('دعوت کاربر با نقش مشخص؛ دسترسی نهایی در سرور کنترل می‌شود.',style:TextStyle(color:muted,fontSize:10,height:1.7)),
     const SizedBox(height:12),
     TextField(controller:email,keyboardType:TextInputType.emailAddress,style:const TextStyle(color:white,fontSize:12),decoration:InputDecoration(labelText:'ایمیل کاربر',labelStyle:const TextStyle(color:muted,fontSize:11),filled:true,fillColor:raised,border:OutlineInputBorder(borderRadius:BorderRadius.circular(11)))),
     const SizedBox(height:9),
     DropdownButtonFormField<String>(initialValue:role,dropdownColor:raised,decoration:const InputDecoration(labelText:'نقش کاربر',labelStyle:TextStyle(color:muted,fontSize:11)),items:roles.map((r)=>DropdownMenuItem(value:r,child:Text(r))).toList(),onChanged:(v)=>setState(()=>role=v??'Resident')),
     const SizedBox(height:10),
     SizedBox(width:double.infinity,child:FilledButton(onPressed:busy?null:create,child:Text(busy?'در حال صدور...':'صدور دعوت‌نامه'))),
     const SizedBox(height:8),Text(message,style:const TextStyle(color:muted,fontSize:10,height:1.7)),
     if(token!=null)Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:raised,borderRadius:BorderRadius.circular(10)),child:Row(children:[Expanded(child:SelectableText(token!,style:const TextStyle(color:silver,fontSize:10))),IconButton(onPressed:()=>Clipboard.setData(ClipboardData(text:token!)),icon:const Icon(Icons.copy,color:silver))])),
    ]),
   );
  },
 );
}

class AcceptInvitationPanel extends StatefulWidget {
 const AcceptInvitationPanel({super.key});
 @override
 State<AcceptInvitationPanel> createState()=>_AcceptInvitationPanelState();
}
class _AcceptInvitationPanelState extends State<AcceptInvitationPanel> {
 final base=TextEditingController(),token=TextEditingController(),user=TextEditingController(),display=TextEditingController(),password=TextEditingController();
 bool busy=false;
 String message='اگر دعوت‌نامه دریافت کرده‌اید، اطلاعات آن را وارد کنید تا حساب ساخته و وارد شوید.';
 Future<void> accept() async {
  if(busy)return;
  setState(()=>busy=true);
  try {
   await SjApiClient.instance.acceptInvitation(baseUrl:base.text,token:token.text,userName:user.text,displayName:display.text,password:password.text);
   if(mounted)setState(()=>message='ثبت‌نام انجام شد و ورود شما برقرار است. ایمیل هنوز باید از مسیر تأیید ایمیل سرور تأیید شود.');
   password.clear();token.clear();
  } catch(e) {
   if(mounted)setState(()=>message=e is SjApiException?e.message:'پذیرش دعوت‌نامه انجام نشد.');
  } finally { if(mounted)setState(()=>busy=false); }
 }
 @override void dispose(){for(final c in [base,token,user,display,password]){c.dispose();}super.dispose();}
 Widget field(TextEditingController c,String label,{bool secret=false,TextInputType? keyboard})=>Padding(padding:const EdgeInsets.only(bottom:8),child:TextField(controller:c,obscureText:secret,keyboardType:keyboard,autocorrect:false,style:const TextStyle(color:white,fontSize:12),decoration:InputDecoration(labelText:label,labelStyle:const TextStyle(color:muted,fontSize:11),filled:true,fillColor:raised,border:OutlineInputBorder(borderRadius:BorderRadius.circular(11)))));
 @override Widget build(BuildContext context)=>Container(
  margin:const EdgeInsets.only(top:14),padding:const EdgeInsets.all(15),
  decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(17),border:Border.all(color:line)),
  child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const Text('پذیرش دعوت‌نامه و ساخت حساب',style:TextStyle(color:white,fontSize:13,fontWeight:FontWeight.w700)),
   const SizedBox(height:6),const Text('ثبت‌نام فقط با توکن معتبر دعوت‌نامه انجام می‌شود.',style:TextStyle(color:muted,fontSize:10)),
   const SizedBox(height:12),
   field(base,'نشانی HTTPS سرور',keyboard:TextInputType.url),field(token,'توکن دعوت‌نامه'),field(user,'نام کاربری'),field(display,'نام نمایشی'),field(password,'رمز عبور',secret:true),
   SizedBox(width:double.infinity,child:FilledButton(onPressed:busy?null:accept,child:Text(busy?'در حال ثبت‌نام...':'پذیرش دعوت‌نامه'))),
   const SizedBox(height:8),Text(message,style:const TextStyle(color:muted,fontSize:10,height:1.7)),
  ]),
 );
}
