import 'dart:convert';
import 'package:conduit_core/conduit_core.dart';
import 'package:http/http.dart' as http;
import 'package:dog_life_backend/model/pet.dart';

class PetsController extends ResourceController {
  final http.Client client;
  final String projectId;

  PetsController(this.client, this.projectId);

  // URL Base para acessar a coleção "pets" no Firestore via REST API
  String get firestoreUrl => 
    "https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents/pets";

  // Operação para buscar TODOS os pets (ex: GET /pets)
  @Operation.get()
  Future<Response> getAllPets() async {
    return _fetchPetsFromFirebase(null);
  }

  // Operação para buscar um pet específico por ID (ex: GET /pets/123)
  @Operation.get('id')
  Future<Response> getPetById(@Bind.path('id') String id) async {
    return _fetchPetsFromFirebase(id);
  }

  // Função interna que centraliza a comunicação com o Firebase REST
  Future<Response> _fetchPetsFromFirebase(String? id) async {
    try {
      if (id != null) {
        // Buscar um pet específico por ID no Firebase
        final response = await client.get(Uri.parse("$firestoreUrl/$id"));
        if (response.statusCode == 200) {
          return Response.ok(jsonDecode(response.body));
        }
        return Response.notFound(body: {"error": "Pet não encontrado"});
      } else {
        // Buscar a lista de todos os pets cadastrados no Firebase
        final response = await client.get(Uri.parse(firestoreUrl));
        if (response.statusCode == 200) {
          return Response.ok(jsonDecode(response.body));
        }
        return Response.badRequest(body: {"error": "Erro ao buscar dados do Firebase"});
      }
    } catch (e) {
      return Response.serverError(body: {"message": e.toString()});
    }
  }

  // Operação para cadastrar um novo pet (ex: POST /pets)
  @Operation.post()
  Future<Response> createPet() async {
    try {
      final Map<String, dynamic> body = await request!.body.decode();
      
      // Mapeia os dados simples vindos do Flutter para o modelo estruturado do Firebase
      final pet = Pet(
        nome: body["nome"],
        idade: body["idade"],
        especie: body["especie"],
        raca: body["raca"],
        fotoUrl: body["fotoUrl"],
      );

      final response = await client.post(
        Uri.parse(firestoreUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(pet.toFirebaseJson()),
      );

      if (response.statusCode == 200) {
        return Response.ok(jsonDecode(response.body));
      }
      
      return Response.badRequest(body: jsonDecode(response.body));
    } catch (e) {
      return Response.serverError(body: {"message": e.toString()});
    }
  }
}