import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../model/pet.dart';

class PetFeedPage extends StatelessWidget {
  const PetFeedPage({super.key});

  Future<List<Pet>> buscarTodosOsPets() async {
    final url = Uri.parse('http://localhost:8888/pets'); 
    final response = await http.get(url);
    
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic> documents = data['documents'] ?? [];
      
      return documents.map((doc) {
        String docName = doc['name'] ?? '';
        String id = docName.split('/').last; // Extrai o ID gerado pelo Firebase do final do caminho
        return Pet.fromFirebaseJson(doc, id);
      }).toList();
    }
    throw Exception('Erro ao carregar feed');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Pet>>(
      future: buscarTodosOsPets(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text("Erro: ${snapshot.error}"));
        }

        final pets = snapshot.data ?? [];

        if (pets.isEmpty) {
          return const Center(child: Text("Nenhum pet cadastrado no momento."));
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
          itemCount: pets.length,
          itemBuilder: (context, index) {
            final pet = pets[index];
            String nomeImagem = 'home_pets.png'; 

            return Card(
              margin: const EdgeInsets.only(bottom: 20),
              elevation: 5,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                    child: Image.asset(
                      'assets/images/$nomeImagem',
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 200,
                          color: Colors.grey[200],
                          child: const Icon(Icons.pets, size: 50, color: Colors.orange),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pet.nome ?? 'Sem nome',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "${pet.especie ?? ''} • ${pet.raca ?? ''}",
                          style: TextStyle(color: Colors.grey[700], fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}