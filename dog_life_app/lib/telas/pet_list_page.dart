import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../model/pet.dart';

class PetListPage extends StatefulWidget {
  const PetListPage({super.key});

  @override
  State<PetListPage> createState() => _PetListPageState();
}

class _PetListPageState extends State<PetListPage> {
  String filtro = "";
  bool jaBuscou = false;

  Future<List<Pet>> buscarPets(String filtro) async {
    final url = Uri.parse('http://localhost:8888/pets');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> documents = data['documents'] ?? [];
        
        final todosOsPets = documents.map((doc) {
          String docName = doc['name'] ?? '';
          String id = docName.split('/').last;
          return Pet.fromFirebaseJson(doc, id);
        }).toList();

        if (filtro.isEmpty) return todosOsPets;
        
        // Filtra a lista com base no texto inserido pelo usuário
        return todosOsPets.where((pet) => 
          (pet.especie ?? '').toLowerCase().contains(filtro.toLowerCase())
        ).toList();
      } else {
        throw Exception('Erro ao carregar pets');
      }
    } catch (e) {
      throw Exception('Falha na conexão: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column( 
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            decoration: InputDecoration(
              labelText: 'Filtrar por espécie (Ex: Gato, Cachorro)',
              prefixIcon: const Icon(Icons.search, color: Colors.orange),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onChanged: (valor) {
              setState(() {
                filtro = valor.trim();
                jaBuscou = filtro.isNotEmpty;
              });
            },
          ),
        ),
        Navigator.canPop(context) ? const SizedBox() : Expanded(
          child: !jaBuscou 
            ? _buildTelaInicialFofa() 
            : FutureBuilder<List<Pet>>(
                future: buscarPets(filtro),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text("Erro: ${snapshot.error}"));
                  }

                  final docsFiltrados = snapshot.data ?? [];

                  if (docsFiltrados.isEmpty) {
                    return const Center(child: Text("Nenhum animal encontrado."));
                  }

                  return ListView.builder(
                    itemCount: docsFiltrados.length,
                    itemBuilder: (context, index) {
                      final pet = docsFiltrados[index];
                      String imgPet = 'home_pets.png';

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: Image.asset(
                              'assets/images/$imgPet',
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (context, e, s) => const Icon(Icons.pets, color: Colors.orange),
                            ),
                          ),
                          title: Text(pet.nome ?? 'Sem nome', style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text("${pet.especie ?? ''} - ${pet.raca ?? ''}"),
                        ),
                      );
                    },
                  );
                },
              ),
        ),
      ],
    );
  }

  Widget _buildTelaInicialFofa() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              'assets/images/home_pets.png', 
              width: 200,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.image_not_supported, size: 80, color: Colors.grey);
              },
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "O que vamos encontrar hoje?",
            style: TextStyle(fontSize: 20, color: Colors.orange, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            "Busque por espécie (ex: Gato, Cachorro)",
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}