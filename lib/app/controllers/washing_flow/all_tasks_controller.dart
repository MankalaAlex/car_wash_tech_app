import 'package:get/get.dart';

class AllTasksController extends GetxController {
  /// Demo task list. Only the values that come from the backend in the real
  /// flow (status + action label) are kept as translation keys so they can be
  /// rendered in the technician's selected language.
  var tasks = <Map<String, dynamic>>[
    {
      "time": "10:00 AM - 11:30 AM",
      "status": "IN_PROGRESS",
      "name": "John Doe",
      "subtitle": "Tesla Model 3 · Grey",
      "service": "demo_service_premium_interior_detail",
      "address": "4582 Elm Street, CA",
      "btn": "open_job",
      "btn_color": 0xFF2ECC71,
      "image": "https://i.imgur.com/51XWQDU.png",
    },
    {
      "time": "01:00 PM",
      "status": "PENDING",
      "name": "Sarah Smith",
      "subtitle": "BMW X5 · Black",
      "service": "demo_service_exterior_wash",
      "address": "102 Ocean Dr, Miami",
      "btn": "start_travel",
      "btn_color": 0xFF2980B9,
      "image": "https://i.imgur.com/Wv2Qz4g.png",
    },
    {
      "time": "09:00 AM",
      "status": "SCHEDULED",
      "name": "Mike Johnson",
      "subtitle": "Ford F–150 · White",
      "service": "demo_service_full_detail",
      "address": "88 Sunset Blvd",
      "btn": "view_details",
      "btn_color": 0xFF8E44AD,
      "image": "https://i.imgur.com/ZIYkM5r.png",
    },
  ].obs;
}
