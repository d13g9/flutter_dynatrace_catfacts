import 'dart:convert';
import 'package:dynatrace_flutter_plugin/dynatrace_flutter_plugin.dart';
import  'package:material_ui/material_ui.dart';
import 'package:dio/dio.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
final transaction = Sentry.startTransaction('processOrderBatch()', 'task');

Future<void> main() async {
  
  await SentryFlutter.init(
    (options) {
      options.dsn =
          'https://34e701ee0c42d022da81fc756e927f6b@o4507113250422784.ingest.us.sentry.io/4507113252323328';
      // Set tracesSampleRate to 1.0 to capture 100% of transactions for performance monitoring.
      // We recommend adjusting this value in production.
      options.tracesSampleRate = 1.0;
    },
   
    appRunner: () => Dynatrace().start(MyApp()),
  );

}



class MyApp extends StatefulWidget  {
  // This widget is the root of your application.
  
  @override
  State<MyApp> createState()  => _MyApp();
}

class _MyApp extends State<MyApp> {


  
   static const title = 'Basi List';
   final dio = Dio(
BaseOptions(
  connectTimeout: const Duration(seconds: 10),
  receiveTimeout: const Duration(seconds: 10),
    ));

   List<Map<String,dynamic>> dataList = [];

   @override
  void initState() {

  Dynatrace().applyUserPrivacyOptions(
    UserPrivacyOptions(DataCollectionLevel.UserBehavior, true),
  );
    // TODO: implement initState
    super.initState();
    fetchCatFacts();
  }

  Future<void> fetchCatFacts() async{
    // Create Dynatrace user action
    DynatraceRootAction action = Dynatrace().enterAction("Loading data");

    try {
          //Register the ti,e for first call to api
          WebRequestTiming timing = await action.createWebRequestTiming("https://catfact.ninja/fact");
          
            print("timing get request tag: ${timing.getRequestTag()}");
           if(timing.getRequestTag() != ""){

                print("Passei dentro do if");
                //Set the request headers
                dio.options.headers['${timing.getRequestTagHeader()}'] = '${timing.getRequestTag()}';
            }
              // Add headers to the request
             
              timing.startWebRequestTiming();
              final res = await dio.get("https://catfact.ninja/fact",options: Options(responseType: ResponseType.plain,));
                 
              //get the end time of the request
              timing.stopWebRequestTiming(res.statusCode ?? 0, res.statusMessage ?? "");
              print(res);

              final Map<String, dynamic> data = jsonDecode(res.data);
              print("Decoded data: $data");

          setState(() {
            dataList.add({
            'fact': data['fact'],
           'length':data['length'],
            });
            print("Update dataList: $dataList");
          });
          

         action.leaveAction();
          
      
    } catch (e) {
      print("Error fetching cat fact: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'List Cat facts',
       home:Scaffold(
        appBar: AppBar(title:const Text(title)),
         body: dataList.isEmpty ? CircularProgressIndicator() : Expanded(child: Container(
          child: ListView.builder(
            itemCount: dataList.length,
            itemBuilder: (context,index){
              return Card(
                  elevation: 2,
                  child: ListTile(
                      title: Text('${dataList[index]['fact'] ?? 'No fact available'}'),
                  ),
              );
            })
        )),
       )
    );
  }

}

