import 'package:dog_life_backend/dog_life_backend.dart';

class SimpleController extends Controller {
  SimpleController();

  @override
  Future<RequestOrResponse> handle(Request request) async {
    return Response.ok({"key": "value"});
  }
}
