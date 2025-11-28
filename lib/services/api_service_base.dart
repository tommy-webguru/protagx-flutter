abstract class ApiServiceBase {
  static const apiKey = "5f0c7127-3be9-4488-b801-c7b6415b45e9";

  ApiServiceBase();

  Map<String, String> get defaultHeaders => {
    'Content-Type': 'application/json; charset=UTF-8',
    'Accept': 'application/json',
    'X-API-Key': apiKey,
  };
}