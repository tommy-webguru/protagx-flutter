import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:vhp/organization.dart';

import 'calendar_date.dart';
import 'address.dart';
import 'application.dart';
import 'booking_file.dart';
import 'content.dart';
import 'scenario.dart';
import 'location.dart';
import 'mime_type_service.dart';
import 'product.dart';
import 'process_status.dart';
import 'update_booking.dart';
import 'user.dart';
import 'version.dart';

class HttpClientService {
  static const apiKey = "5f0c7127-3be9-4488-b801-c7b6415b45e9";

  Future<List<CalendarDate>> fetchCalendarDate(DateTime dateTime) async {
    final response = await http.get(
      Uri.parse("https://api2.fair-urban-space.de/api/v2/calendar/${dateTime.year}/${dateTime.month}"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
        'X-API-Key': apiKey
      },
    );

    if (response.statusCode == 200) {
      return (jsonDecode(utf8.decode(response.bodyBytes)) as List)
          .map((mappedData) => CalendarDate.fromJson(mappedData))
          .toList();
    } else {
      throw Exception('[${response.statusCode}] Failed to fetch calendar dates.');
    }
  }

  Future<List<Application>> fetchBookings(User user) async {
    final response = await http.get(
      Uri.parse("https://api2.fair-urban-space.de/api/v2/bookings/${user.uuid}"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
        'X-API-Key': apiKey
      },
    );

    if (response.statusCode == 200) {
      return (jsonDecode(utf8.decode(response.bodyBytes)) as List)
          .map((mappedData) => Application.fromJson(mappedData))
          .toList();
    } else {
      throw Exception('[${response.statusCode}] Failed to fetch bookings.');
    }
  }

  Future<List<Application>> fetchAllBookings(ProcessingStatus status, int skip, int limit) async {
    final response = await http.get(
      Uri.parse("https://api2.fair-urban-space.de/api/v2/bookings/?status=${status.value}&skip=$skip&limit=$limit"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
        'X-API-Key': apiKey
      },
    );

    if (response.statusCode == 200) {
      return (jsonDecode(utf8.decode(response.bodyBytes)) as List)
          .map((mappedData) => Application.fromJson(mappedData))
          .toList();
    } else {
      throw Exception('[${response.statusCode}] Failed to fetch bookings.');
    }
  }

  Future<List<Application>> storeBookings(Application booking) async {
    final response = await http.post(
        Uri.parse("https://api2.fair-urban-space.de/api/v2/bookings/"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
          'X-API-Key': apiKey
        },
        body: json.encode(booking.toJson())
    );

    print("######### storeBookings ${booking.uuid} ${booking.userId}");

    if (response.statusCode == 200) {
      print("######### storeBookings response ${response.body}");
      return [Application.fromJson(jsonDecode(utf8.decode(response.bodyBytes)))];
    } else {
      print(json.encode(booking.toJson()));
      throw Exception('[${response.statusCode}] Failed to store booking.');
    }
  }

  Future<Map> updateBookings(String uuid, UpdateBooking updateBooking) async {
    final response = await http.put(
        Uri.parse("https://api2.fair-urban-space.de/api/v2/bookings/$uuid"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
          'X-API-Key': apiKey
        },
        body: json.encode(updateBooking.toJson())
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('[${response.statusCode}] Failed to update booking.');
    }
  }

  Future<Map> updateOrganization(Organization organization) async {
    final String uuid = organization.id;
    final response = await http.put(
        Uri.parse("https://api2.fair-urban-space.de/api/v2/organizations/$uuid"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
          'X-API-Key': apiKey
        },
        body: json.encode(organization.toJson())
    );

    if (response.statusCode == 200) {
      print("############## updateOrganization");
      print("${organization.toJson()}");
      return jsonDecode(response.body);
    } else {
      print("############## updateOrganization");
      print(jsonEncode(organization.toJson()));
      throw Exception('[${response.statusCode}] Failed to update organization.');
    }
  }

  Future<List<Organization>> fetchOrganization(String uuid) async {
    try {
      final response = await http.get(
        Uri.parse("https://api2.fair-urban-space.de/api/v2/organizations/$uuid"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
          'X-API-Key': apiKey
        },
      );

      if (response.statusCode == 200) {
        return [Organization.fromJSON(jsonDecode(utf8.decode(response.bodyBytes)))];
      }
    } catch (e) {
      // Error handling possible
      print("############## error fetchOrganization user $uuid");
      print("fetchOrganization error: $e");
    }

    return []; // Fallback: empty list
  }

  Future<Map> sendEmail(String uuid, ProcessingStatus status) async {
    final response = await http.post(
      Uri.parse("https://api2.fair-urban-space.de/api/v2/bookings/$uuid/email?status=${status.value}"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
        'X-API-Key': apiKey
      },
    );

    print("######### sendEmail $uuid ${status.name}");
    if (response.statusCode == 200) {
      print("######### sendEmail response ${response.body}");
      return jsonDecode(response.body);
    } else {
      throw Exception('[${response.statusCode}] Failed to send email.');
    }
  }

  Future<List<Product>> fetchAssets(int id) async {
    final response = await http.get(
      Uri.parse("https://api2.fair-urban-space.de/api/v2/kits/scenarios/$id/products"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
        'X-API-Key': apiKey
      },
    );

    if (response.statusCode == 200) {
      return (jsonDecode(utf8.decode(response.bodyBytes)) as List)
          .map((mappedData) => Product.fromJson(mappedData))
          .toList();
    } else {
      throw Exception('[${response.statusCode}] Failed to fetch assets.');
    }
  }

  Future<List<Scenario>> fetchScenarios(Location location) async {
    print("https://api2.fair-urban-space.de/api/v2/kits/locations/${location.id}/scenarios");

    final response = await http.get(
      Uri.parse("https://api2.fair-urban-space.de/api/v2/kits/locations/${location.id}/scenarios"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
        'X-API-Key': apiKey
      },
    );

    if (response.statusCode == 200) {
      return (jsonDecode(utf8.decode(response.bodyBytes)) as List)
          .map((mappedData) => Scenario.fromJson(mappedData))
          .toList();
    } else {
      throw Exception('[${response.statusCode}] Failed to fetch scenario for location ${location.id}.');
    }
  }

  Future<List<Location>> fetchLocations() async {
    print("https://api2.fair-urban-space.de/api/v2/kits/locations");

    final response = await http.get(
      Uri.parse("https://api2.fair-urban-space.de/api/v2/kits/locations"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
        'X-API-Key': apiKey
      },
    );

    if (response.statusCode == 200) {
      return (jsonDecode(utf8.decode(response.bodyBytes)) as List)
          .map((mappedData) => Location.fromJson(mappedData))
          .toList();
    } else {
      throw Exception('[${response.statusCode}] Failed to fetch locations.');
    }
  }

  Future<List<User>> fetchUser(String uuid) async {
    try {
      final response = await http.get(
        Uri.parse("https://api2.fair-urban-space.de/api/v2/users/$uuid"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
          'X-API-Key': apiKey
        },
      );
      print("############## fetchUser user $uuid");
      print(jsonDecode(utf8.decode(response.bodyBytes)));
      if (response.statusCode == 200) {
        return [User.fromJSON(jsonDecode(utf8.decode(response.bodyBytes)))];
      }
    } catch (e) {
      // Error handling possible
      print("############## error fetchUser user $uuid");
      print("fetchUser error: $e");
    }

    return []; // Fallback: empty list
  }

  Future<List<User>> storeUser(User user) async {
    final response = await http.post(
        Uri.parse("https://api2.fair-urban-space.de/api/v2/users/"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
          'X-API-Key': apiKey
        },
        body: jsonEncode(user.toJson())
    );

    if (response.statusCode == 200) {
      return [User.fromJSON(jsonDecode(utf8.decode(response.bodyBytes)))];
    } else {
      print("############## error storeUser user");
      print(json.encode(user.toJson()));
      throw Exception('[${response.statusCode}] Failed to store user.');
    }
  }

  Future<Map> deleteUser(User user) async {
    final response = await http.delete(
      Uri.parse("https://api2.fair-urban-space.de/api/v2/users/${user.uuid}"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
        'X-API-Key': apiKey
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('[${response.statusCode}] Failed to delete user.');
    }
  }

  Future<Map> deleteKeycloak(User user) async {
    final response = await http.delete(
      Uri.parse("https://api2.fair-urban-space.de/api/v2/users/keycloak/${user.uuid}"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
        'X-API-Key': apiKey
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('[${response.statusCode}] Failed to delete keycloak registration.');
    }
  }

  Future<Map> updateUser(User user) async {
    final response = await http.put(
        Uri.parse("https://api2.fair-urban-space.de/api/v2/users/${user.uuid}"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
          'X-API-Key': apiKey
        },
        body: json.encode(user.toJson())
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      print("############## updateUser user");
      print(jsonEncode(user.toJson()));
      throw Exception('[${response.statusCode}] Failed to update user.');
    }
  }

  Future<void> updateAddress(Address address) async {
    if (address.uuid.isNotEmpty) {
      final response = await http.put(
          Uri.parse(
              "https://api2.fair-urban-space.de/api/v2/users/address/${address
                  .uuid}"),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
            'Accept': 'application/json',
            'X-API-Key': apiKey
          },
          body: json.encode(address.toJson())
      );

      if (response.statusCode == 200) {
        print("############## updateAddress user");
        print(jsonDecode(response.body));
      } else {
        print("############## updateAddress user");
        print(jsonEncode(address.toJson()));
        print('[${response.statusCode}] Failed to update address.');
      }
    }
  }

  Future<Map> updateProfileImage(String uuid, Uint8List src) async {
    final String url = "https://api2.fair-urban-space.de/api/v2/users/$uuid/picture";

    var request = http.MultipartRequest("POST", Uri.parse(url));
    request.headers.addAll({
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
      'X-API-Key': apiKey,
    });

    Uint8List imageBytes;

    try {
      final Uint8List compressed = await FlutterImageCompress.compressWithList(
        src,
        quality: 80,
        format: CompressFormat.jpeg,
      );

      if (compressed.isEmpty) {
        imageBytes = src;
      } else {
        imageBytes = compressed;
      }
    } catch (e, stack) {
      print(stack);
      imageBytes = src; // Fallback to original version
    }

    final multipartFile = http.MultipartFile.fromBytes(
      "file",
      imageBytes,
      filename: "$uuid.jpg",
      contentType: MediaType("image", "jpeg"),
    );

    request.files.add(multipartFile);

    final sendRequest = await request.send();
    final response = await http.Response.fromStream(sendRequest);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('[${response.statusCode}] Failed to update profile image.');
    }
  }

  Future<Uint8List> fetchProfileImage(String uuid) async {
    final response = await http.get(
      Uri.parse("https://api2.fair-urban-space.de/api/v2/users/$uuid/picture"),
      headers: <String, String> {
        'X-API-Key': apiKey
      },
    );

    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else {
      throw Exception('[${response.statusCode}] Failed to fetch profile image.');
    }
  }

  Future<Map> uploadDocuments(String uuid, List<BookingFile> attachments) async {
    final String url = "https://api2.fair-urban-space.de/api/v2/bookings/$uuid/documents";
    var request = http.MultipartRequest("POST", Uri.parse(url));
    request.headers.addAll(
        {
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
          'X-API-Key': apiKey
        }
    );

    for (var attachment in attachments) {
      String name = attachment.name;
      String? extension = p.extension(name).replaceAll(".", "");
      String mimeType = "";

      if (extension.isNotEmpty) {
        mimeType = await MimeTypeService().getMimeFromExtension(extension);
      }

      var field = "files";
      final fileReadStream = attachment.getReadStream();
      if (fileReadStream == null) {
        throw Exception('Cannot read file from null stream of "$name"');
      }
      final stream = http.ByteStream(fileReadStream);
      var mediaType = MediaType.parse(mimeType);
      var size = attachment.size;
      var multipartFile = http.MultipartFile(field, stream, size, filename: name, contentType: mediaType);

      request.files.add(multipartFile);
    }

    var sendRequest = await request.send();
    var response = await http.Response.fromStream(sendRequest);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('[${response.statusCode}] Failed to upload documents.');
    }
  }

  Future<Content> fetchContent(String query, tenantId) async {
    final response = await http.get(
      Uri.parse("https://api2.fair-urban-space.de/api/v2/contents/$query?tenant_id=$tenantId"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
        'X-API-Key': apiKey
      },
    );

    if (response.statusCode == 200) {
      return Content.fromJSON(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to load content');
    }
  }

  Future<List<Content>> fetchUpcomingEvents() async {
    final response = await http.get(
      Uri.parse("https://api2.fair-urban-space.de/api/v2/contents/events"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
        'X-API-Key': apiKey
      },
    );

    if (response.statusCode == 200) {
      return (jsonDecode(utf8.decode(response.bodyBytes)) as List)
          .map((mappedData) => Content.fromJSON(mappedData))
          .toList();
    } else {
      throw Exception('[${response.statusCode}] Failed to fetch upcoming events.');
    }
  }

  Future<Version> fetchVersion() async {
    final response = await http.get(
      Uri.parse("https://api2.fair-urban-space.de/api/v2/webapp/version"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
        'X-API-Key': apiKey
      },
    );

    if (response.statusCode == 200) {
      return Version.fromJSON(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to load version');
    }
  }
}
