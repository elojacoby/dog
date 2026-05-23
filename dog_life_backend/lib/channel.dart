import 'package:conduit_core/conduit_core.dart';
import 'package:dog_life_backend/controller/pets_controller.dart';
import 'package:http/http.dart' as http;

class DogLifeBackendChannel extends ApplicationChannel {
  // Criamos um cliente HTTP que será compartilhado pelos controllers
  late final http.Client httpClient;
  
  // Substitua pelo ID do seu projeto Firebase
  final String firebaseProjectId = "dog-life-4b012"; 

  @override
  Future prepare() async {
    Logger.root.onRecord.listen((rec) => print("$rec ${rec.error ?? ""} ${rec.stackTrace ?? ""}"));
    
    // Inicializa o cliente HTTP no arranque do servidor
    httpClient = http.Client();
  }

  @override
  Controller get entryPoint {
    final router = Router();

    // Passamos o cliente HTTP e o ID do projeto para o Controller
    router
      .route("/pets/[:id]") 
      .link(() => PetsController(httpClient, firebaseProjectId));

    return router;
  }
  
  @override
  Future close() async {
    httpClient.close();
    await super.close();
  }
}